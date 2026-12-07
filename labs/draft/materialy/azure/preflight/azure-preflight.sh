#!/usr/bin/env bash
# azure-preflight.sh — ustala, co subskrypcja Azure faktycznie dopuszcza.
#
# Problem, który rozwiązuje: w subskrypcji studenckiej regiony ogranicza polityka,
# dostawcy zasobów bywają niezarejestrowani, a limity vCPU i dostępność rozmiarów
# różnią się między regionami i kontami. Ręczne szukanie trwa długo i kończy się
# błędami, których CLI nie umie pokazać.
#
# Użycie:
#   bash azure-preflight.sh              # raport + gotowe polecenia export
#   bash azure-preflight.sh --validate   # dodatkowo darmowy test wdrożenia
#   bash azure-preflight.sh --tfvars     # fragment terraform.tfvars na kolejne zajęcia
#
# Skrypt niczego nie tworzy trwale. W trybie --validate zakłada własną, tymczasową
# grupę zasobów i usuwa ją przed zakończeniem.

set -uo pipefail

PROVIDERS=(
  Microsoft.Compute
  Microsoft.Storage
  Microsoft.Network
  Microsoft.DBforPostgreSQL
  Microsoft.Quota
)
# Baza: B1ms mieści się w darmowych kwotach; pozostałe to plan B, gdy region
# oferuje tylko większe warianty Burstable.
PG_PREFERRED=(Standard_B1ms Standard_B2s Standard_B2ms)
VM_PREFERRED=(Standard_B1s Standard_B2ats_v2 Standard_B2s Standard_B2als_v2 Standard_B2as_v2 Standard_B4ms)

MODE_VALIDATE=0
MODE_TFVARS=0
MODE_ALL=0
for arg in "$@"; do
  case "$arg" in
    --validate) MODE_VALIDATE=1 ;;
    --tfvars)   MODE_TFVARS=1 ;;
    --all)      MODE_ALL=1 ;;
    -h|--help)  sed -n '2,16p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Nieznany argument: $arg" >&2; exit 2 ;;
  esac
done

ok()   { printf '  \033[32mOK\033[0m   %s\n' "$*"; }
warn() { printf '  \033[33mUWAGA\033[0m %s\n' "$*"; }
bad()  { printf '  \033[31mBRAK\033[0m %s\n' "$*"; }
title() { printf '\n\033[1m%s\033[0m\n' "$*"; }

command -v az >/dev/null 2>&1 || { echo "Brak polecenia az. Uruchom skrypt w Cloud Shell (Bash)." >&2; exit 1; }

# ---------------------------------------------------------------- 1. konto
title "1. Konto i subskrypcja"
SUB_ID=$(az account show --query id --output tsv 2>/dev/null) || {
  echo "Nie jesteś zalogowany. W Cloud Shell zaloguj się ponownie." >&2; exit 1; }
SUB_NAME=$(az account show --query name --output tsv)
TENANT_ID=$(az account show --query tenantId --output tsv)
TENANT_DOMAIN=$(az account show --query tenantDefaultDomain --output tsv)
ok "subskrypcja: $SUB_NAME"
ok "subscription ID: $SUB_ID"
ok "tenant ID / domena: $TENANT_ID / $TENANT_DOMAIN"

# ------------------------------------------------------------ 2. providery
title "2. Dostawcy zasobów (resource providers)"
# Niezarejestrowany dostawca powoduje puste wyniki zapytań o limity i SKU.
# Pierwsza rejestracja trwa zwykle 30-120 s.
NEED_REG=0
for ns in "${PROVIDERS[@]}"; do
  st=$(az provider show --namespace "$ns" --query registrationState --output tsv 2>/dev/null)
  if [ "$st" = "Registered" ]; then
    ok "$ns: Registered"
  else
    warn "$ns: ${st:-brak odpowiedzi} — rejestruję"
    az provider register --namespace "$ns" --output none >/dev/null 2>&1
    NEED_REG=1
  fi
done
if [ "$NEED_REG" = "1" ]; then
  printf '  czekam na propagację rejestracji'
  for _ in $(seq 1 40); do
    all=1
    for ns in "${PROVIDERS[@]}"; do
      [ "$(az provider show --namespace "$ns" --query registrationState --output tsv 2>/dev/null)" = "Registered" ] || all=0
    done
    [ "$all" = "1" ] && break
    printf '.'; sleep 10
  done
  printf '\n'
  for ns in "${PROVIDERS[@]}"; do
    st=$(az provider show --namespace "$ns" --query registrationState --output tsv 2>/dev/null)
    [ "$st" = "Registered" ] && ok "$ns: Registered" || bad "$ns: $st (dokończ rejestrację i uruchom ponownie)"
  done
fi

# --------------------------------------------------------- 3. wolne regiony
title "3. Regiony dozwolone przez politykę subskrypcji"
# Uwaga: az account list-locations zwraca WSZYSTKIE regiony świata i nie
# odzwierciedla polityki. Wiążąca jest wartość listOfAllowedLocations.
POLICY_NAME=$(az policy assignment list --query "[?displayName=='Allowed resource deployment regions'].name | [0]" --output tsv 2>/dev/null)
ALLOWED=()
if [ -n "$POLICY_NAME" ] && [ "$POLICY_NAME" != "None" ]; then
  ok "polityka: $POLICY_NAME"
  mapfile -t ALLOWED < <(az policy assignment show --name "$POLICY_NAME" \
      --query "parameters.listOfAllowedLocations.value" --output tsv 2>/dev/null | sed '/^$/d')
  if [ "${#ALLOWED[@]}" -eq 0 ]; then
    warn "polityka istnieje, ale nie udało się odczytać listy regionów (brak uprawnień?)"
  fi
else
  warn "brak polityki ograniczającej regiony — sprawdzam dostępność empirycznie"
fi
if [ "${#ALLOWED[@]}" -eq 0 ]; then
  # Fallback: regiony z listy dostawcy, ale i tak weryfikowane dalej.
  mapfile -t ALLOWED < <(az account list-locations --query "[?metadata.regionType=='Physical'].name" --output tsv 2>/dev/null | head -12)
fi
for r in "${ALLOWED[@]}"; do printf '  - %s\n' "$r"; done

# ------------------------------------------- 4. quota + rozmiary + baza
title "4. Dostępność per region (vCPU, rozmiar maszyny, PostgreSQL)"
declare -A R_VM R_PG
BEST_REGION=""; BEST_SIZE=""; BEST_PG_SKU=""; BEST_SCORE=9999
ALL_VIABLE=()

for r in "${ALLOWED[@]}"; do
  # mapowanie rodzina -> limit i zużycie vCPU
  declare -A QLIM=() QUSED=()
  while IFS=$'\t' read -r fam lim cur; do
    [ -n "${fam:-}" ] || continue
    QLIM["$fam"]="$lim"; QUSED["$fam"]="$cur"
  done < <(az vm list-usage --location "$r" --query "[].[name.value, limit, currentValue]" --output tsv 2>/dev/null)
  total_lim=${QLIM["cores"]:-0}

  # dostępne rozmiary rodziny B: rodzina, vCPU, typy restrykcji
  declare -A SKU_FAM=() SKU_CPU=() SKU_REST=()
  while IFS=$'\t' read -r name family vcpu rest; do
    [ -n "${name:-}" ] || continue
    [ -n "${vcpu:-}" ] || continue
    case ";$rest;" in *";Location;"*) continue ;; esac   # Zone nie blokuje wdrożenia bez strefy
    lim=${QLIM["$family"]:-0}; cur=${QUSED["$family"]:-0}
    free=$(( ${lim%.*} - ${cur%.*} ))
    [ "$free" -ge "${vcpu%.*}" ] || continue
    [ "${total_lim%.*}" -ge "${vcpu%.*}" ] || continue
    SKU_FAM["$name"]="$family"; SKU_CPU["$name"]="$vcpu"; SKU_REST["$name"]="$rest"
  done < <(az vm list-skus --location "$r" --resource-type virtualMachines \
             --query "[?contains(name,'Standard_B')].[name, family, capabilities[?name=='vCPUs']|[0].value, join(';',restrictions[].type)]" \
             --output tsv 2>/dev/null)

  # wybór maszyny: najpierw rozmiary preferowane, potem najmniejszy dostępny
  BEST_HERE=""
  VM_RANK=${#VM_PREFERRED[@]}
  for i in "${!VM_PREFERRED[@]}"; do
    cand=${VM_PREFERRED[$i]}
    if [ -n "${SKU_CPU[$cand]:-}" ]; then BEST_HERE="$cand"; VM_RANK=$i; break; fi
  done
  n_sku=${#SKU_CPU[@]}
  if [ -z "$BEST_HERE" ] && [ "$n_sku" -gt 0 ]; then
    BEST_HERE=$(for n in "${!SKU_CPU[@]}"; do printf '%s\t%s\n' "${SKU_CPU[$n]}" "$n"; done | sort -n | head -1 | cut -f2)
    VM_RANK=$(( ${#VM_PREFERRED[@]} + 1 ))
  fi

  # PostgreSQL: kształt odpowiedzi bywa płaski (lista SKU) albo zagnieżdżony (capabilities).
  # Preferencja: B1ms (miesci sie w darmowych kwotach), potem wieksze Burstable.
  pg_names=$(
    { az postgres flexible-server list-skus --location "$r" \
        --query "[].supportedServerEditions[].supportedServerSkus[].name" --output tsv 2>/dev/null
      az postgres flexible-server list-skus --location "$r" \
        --query "[].name" --output tsv 2>/dev/null
    } | sed '/^$/d' | sort -u
  )
  PG_HERE=""; PG_RANK=${#PG_PREFERRED[@]}
  for i in "${!PG_PREFERRED[@]}"; do
    cand=${PG_PREFERRED[$i]}
    if printf '%s\n' "$pg_names" | grep -qx "$cand"; then PG_HERE="$cand"; PG_RANK=$i; break; fi
  done

  R_VM["$r"]="${BEST_HERE:-}"
  R_PG["$r"]="${PG_HERE:-}"
  printf '  %-22s vCPU wolne: %-3s  VM: %-20s  PostgreSQL: %s\n' \
    "$r" "${total_lim}" "${BEST_HERE:-brak}" "${PG_HERE:-brak}"

  if [ -n "$BEST_HERE" ] && [ -n "$PG_HERE" ]; then
    ALL_VIABLE+=("$r|$BEST_HERE|$PG_HERE")
    # wynik łączony: preferowany rozmiar maszyny jest ważniejszy niż wariant bazy
    score=$(( VM_RANK * 10 + PG_RANK ))
    if [ "$score" -lt "$BEST_SCORE" ]; then
      BEST_SCORE=$score; BEST_REGION="$r"; BEST_SIZE="$BEST_HERE"; BEST_PG_SKU="$PG_HERE"
    fi
  fi
done

# ---------------------------------------------- 5. darmowy test wdrożenia
if [ "$MODE_VALIDATE" = "1" ] && [ -n "$BEST_REGION" ]; then
  title "5. Test wdrożenia (walidacja ARM, bez tworzenia zasobów)"
  TMP_RG="rg-zsr-preflight-$RANDOM"
  if az group create --name "$TMP_RG" --location "$BEST_REGION" --output none 2>/dev/null; then
    if az vm create --resource-group "$TMP_RG" --name vm-preflight \
         --image Ubuntu2404 --size "$BEST_SIZE" --admin-username zsradmin \
         --generate-ssh-keys --location "$BEST_REGION" --validate --output none 2>/dev/null; then
      ok "walidacja przeszła: $BEST_SIZE w $BEST_REGION"
    else
      bad "walidacja nie przeszła — sprawdź komunikaty i wybierz inny region"
    fi
    az group delete --name "$TMP_RG" --yes --output none 2>/dev/null &
    ok "usuwam tymczasową grupę $TMP_RG"
  else
    bad "nie udało się utworzyć tymczasowej grupy zasobów"
  fi
fi

# ------------------------------------------------------------- 6. wynik
title "6. Wynik"
if [ -z "$BEST_REGION" ]; then
  bad "nie znaleziono regionu z jednocześnie dostępną maszyną i bazą PostgreSQL"
  echo "  Sprawdź listę regionów w punkcie 3 i limity w portalu (Subscriptions -> Usage + quotas)." >&2
  exit 1
fi
echo
echo "  Ustaw w sesji Cloud Shell:"
echo
echo "    export ZSR_REGION=$BEST_REGION"
echo "    export ZSR_VM_SIZE=$BEST_SIZE"
echo "    export ZSR_PG_SKU=$BEST_PG_SKU"
echo
warn "ten zestaw dotyczy wyłącznie Twojej subskrypcji — u innej osoby lista"
warn "regionów, quoty i dostępne SKU są inne; nie przepisuj stąd wartości"
if [ "$MODE_ALL" = "1" ]; then
  echo
  echo "  Wszystkie działające kombinacje (region | rozmiar | baza):"
  for v in "${ALL_VIABLE[@]}"; do
    printf '    %s\n' "$v"
  done
fi
if [ "$BEST_PG_SKU" != "${PG_PREFERRED[0]}" ]; then
  echo
  warn "w tym regionie nie ma ${PG_PREFERRED[0]}; wybrano $BEST_PG_SKU."
  warn "Darmowa kwota B1MS może nie obejmować tego wariantu — sprawdź koszty."
fi
if [ "$MODE_TFVARS" = "1" ]; then
  echo
  echo "  Fragment terraform.tfvars (kolejne spotkania):"
  echo
  echo "    location = \"$BEST_REGION\""
  echo "    vm_size  = \"$BEST_SIZE\""
  echo "    pg_sku   = \"$BEST_PG_SKU\""
  echo
fi
