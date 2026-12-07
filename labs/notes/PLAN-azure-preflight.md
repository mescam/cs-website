# Plan naprawy — Azure 1 po pierwszych zajęciach (07.12.2026)

Dokument decyzyjny. Nie jest materiałem studenckim.

## Co faktycznie zawiodło

Zajęcia zatrzymały się na kaskadzie czterech barier, których skrypt nie przewidywał.
Każda została odtworzona w subskrypcji studenckiej (`2bdf2393-…`, tenant `put.poznan.pl`).

| Bariera | Co pokazał pomiar | Skutek na zajęciach |
|---|---|---|
| Polityka regionów | Przypisanie `sys.regionrestriction` („Allowed resource deployment regions") dopuszcza **germanywestcentral, austriaeast, italynorth, denmarkeast, norwayeast**. Skrypt kazał użyć `westeurope`. | Wdrożenia odrzucane; studenci nie wiedzieli, gdzie szukać listy. |
| `list-locations` mylące | `az account list-locations` zwraca **111 regionów**, w tym `westeurope`, którego polityka zabrania. | Region „widoczny" nie znaczy „dozwolony". |
| Niezarejestrowane providery | `Microsoft.Compute`, `.Storage`, `.Network`, `.DBforPostgreSQL` były `NotRegistered`; `az vm list-usage` zwracało **puste wyjście**, nie błąd. | Quoty wyglądały jak zero; rejestracja trwała ~90 s. |
| Brak SKU i quot | `germanywestcentral`, `italynorth`, `norwayeast`: **zero rozmiarów rodziny B**. `austriaeast`: rozmiary B istnieją, ale **wszystkie** z restrykcją `NotAvailableForSubscription`. Dopiero `denmarkeast`: `B1s` bez restrykcji, quota `BS Family` = 4 vCPU. | Trzeba było ręcznie szukać regionu i rozmiaru. |
| PostgreSQL | `Standard_B1ms` **nie występuje** w `germanywestcentral` i `norwayeast`; jest w `austriaeast`, `italynorth`, `denmarkeast`. | Baza nie powstałaby w większości regionów. |

Dodatkowo ustalono:

- **Grupa zasobów nie podlega polityce regionów** — `az group create --location westeurope` przechodzi. Polityka działa dopiero na zasobach. To tłumaczy wrażenie „raz działa, raz nie".
- `NotAvailableForSubscription` o typie **`Zone`** nie blokuje wdrożenia **bez strefy** (dlatego `B1s` działał mimo restrykcji stref 1/3).
- Odrzucenie polityki w `az vm create` kończy się **tracebackiem** `The content for this response was already consumed` — CLI gubi właściwy komunikat.
- `az postgres flexible-server list-skus` zwraca **dwa różne kształty**: płaską listę SKU albo obiekt `FlexibleServerCapabilities` z zagnieżdżeniem `supportedServerEditions[].supportedServerSkus[]`.
- Dostępność **różni się per subskrypcja**: u prowadzącego brak `polandcentral`, u części studentów ono jest.

## Wniosek projektowy

Nie wolno wpisywać w materiał żadnego regionu ani rozmiaru na stałe. Wszystko, co zależy
od subskrypcji, musi być **wykrywane jednym poleceniem** przed pierwszym wdrożeniem.
Stąd `azure-preflight.sh` — skrypt, który studenci uruchamiają na początku każdych zajęć
z Azure, a nie tylko pierwszych.

## Automatyzacja: `azure-preflight.sh`

Plik: `labs/draft/materialy/azure/preflight/azure-preflight.sh`, dołączany do ZIP-a
`azure-materialy.zip`. Kolejność kroków jest istotna:

1. **Konto** — subskrypcja, `subscription ID`, `tenant ID`, domena dzierżawy.
2. **Providery** — sprawdzenie `registrationState` dla Compute, Storage, Network, DBforPostgreSQL;
   brakujące rejestruje i czeka do `Registered` (pętla 40 × 10 s). Bez tego kroku
   zapytania o quoty zwracają pusto.
3. **Regiony** — czyta `parameters.listOfAllowedLocations.value` z przypisania polityki
   (szuka po `displayName`), a nie z `list-locations`. Brak polityki → fallback na listę
   dostawcy z ostrzeżeniem.
4. **Dostępność per region** — dla każdego dozwolonego regionu:
   - quoty z `az vm list-usage` mapowane po `name.value` (`standardBSFamily` itd.),
   - rozmiary z `az vm list-skus` filtrowane po `family`, `capabilities[vCPUs]` i typie
     restrykcji (`Zone` przepuszczane, `Location` odrzucane),
   - `Standard_B1ms` w PostgreSQL (oba kształty odpowiedzi).
5. **Ranking** — wygrywa preferowany rozmiar (`B1s`, potem `B2ats_v2`, …), a przy remisie
   kolejność regionów. Dzięki temu wybór jest tani, a nie „pierwszy z brzegu".
6. **Walidacja `--validate`** (opcjonalnie) — darmowy test ARM: tworzy tymczasową grupę,
   sprawdza politykę + quotę + obraz, grupę usuwa.
7. **Wynik** — gotowe `export ZSR_REGION=… ZSR_VM_SIZE=…`, a z `--tfvars` fragment
   `terraform.tfvars` na kolejne spotkania.

Zmierzony przebieg na subskrypcji studenckiej:

```
germanywestcentral  vCPU wolne: 6  VM: brak              PostgreSQL Standard_B1ms: nie
austriaeast         vCPU wolne: 6  VM: Standard_B2ats_v2  PostgreSQL Standard_B1ms: tak
italynorth          vCPU wolne: 6  VM: brak              PostgreSQL Standard_B1ms: tak
denmarkeast         vCPU wolne: 6  VM: Standard_B1s      PostgreSQL Standard_B1ms: tak
norwayeast          vCPU wolne: 6  VM: brak              PostgreSQL Standard_B1ms: nie

export ZSR_REGION=denmarkeast
export ZSR_VM_SIZE=Standard_B1s
export ZSR_PG_SKU=Standard_B1ms
```

## Założenie: każda subskrypcja jest inna

Lista regionów pochodzi z polityki przypisanej do **konkretnej subskrypcji**, więc:

- każda subskrypcja otrzymuje własny zestaw dozwolonych regionów, własne limity
  vCPU i własny katalog SKU — wartości mogą się różnić między subskrypcjami;
- ten sam region może mieć inną quotę i inne SKU;
- `polandcentral` u jednego studenta nie oznacza `polandcentral` u drugiego.

Dlatego w materiale nie ma ani jednej nazwy regionu, a skrypt:

- nigdy nie wpisuje regionu na stałe i wypisuje ostrzeżenie, że wynik dotyczy tylko tej subskrypcji;
- ma tryb `--all` z listą **wszystkich** działających kombinacji (region | rozmiar | baza), gdyby pierwszy wybór odrzuciło wdrożenie;
- podstawia większy wariant Burstable (`B2s`, `B2ms`), gdy w całej dozwolonej liście nie ma `B1ms`, i ostrzega, że wychodzi to poza darmową kwotę.

## Poprawki w skrypcie `azure-1.typ`

1. **Usunąć `westeurope` z materiału.** Zmienne `ZSR_REGION` i `ZSR_VM_SIZE` pochodzą
   z preflightu, nie z tekstu.
2. **Nowe zadanie A: preflight.** Zamiast samej orientacji — uruchomienie skryptu,
   odczytanie tabeli i wyjaśnienie każdej kolumny (provider, polityka, quota, SKU).
3. **Rejestracja providerów jako jawny krok** z komendą sprawdzającą i oczekiwaniem.
4. **Polityka regionów jako osobny akapit** z rozróżnieniem `list-locations` vs
   `listOfAllowedLocations` i ostrzeżeniem, że grupa zasobów przejdzie wszędzie.
5. **Zadanie D** używa `$ZSR_VM_SIZE`; znika zdanie o `Standard_B1s` jako jedynym słusznym.
6. **Zadanie E** sprawdza `Standard_B1ms` w wybranym regionie przed tworzeniem serwera;
   przy braku — komunikat, co zrobić (inny region z tabeli preflightu).
7. **Koszty** — dopisać, że ceny zależą od regionu, a tabela dotyczy regionu wybranego
   przez preflight (cennik detaliczny nie jest per student).
8. **Diagnostyka** — nowe wpisy: puste `list-usage` = brak providera; `SkuNotAvailable`
   = region/rodzina; traceback przy odmowie polityki; dwa kształty `list-skus`.
9. **Materiały** — ZIP z `azure-preflight.sh`; flake buduje `azure-materialy.zip`.

## Kolejne spotkania z Azure

Ten sam preflight jest punktem wejścia dla każdego kolejnego tematu, bez zmian w kodzie:

| Spotkanie | Co dostaje z preflightu | Uwagi |
|---|---|---|
| Terraform (A1–A4) | `location`, `vm_size` do `terraform.tfvars` (`--tfvars`) | eliminuje „plan odrzucony przez politykę" |
| AKS | region, w którym Compute ma quotę | AKS wymaga dodatkowej quoty `Total Regional vCPUs` |
| Bazy i storage | region z `Standard_B1ms` | ta sama logika co w E |

Warto rozważyć wspólny `doctor` także dla Terraforma: przed `apply` uruchamiać
`terraform plan` z regionem z preflightu, a nie z wartością wpisaną w `variables.tf`.

## Kryteria odbioru

- [x] `azure-preflight.sh` uruchomiony na subskrypcji studenckiej: wykrywa politykę,
      rejestruje providery, wybiera `denmarkeast`/`B1s`.
- [x] `--validate` przechodzi dla wybranego zestawu, grupa tymczasowa usunięta.
- [x] Po teście w subskrypcji nie ma żadnej grupy zasobów (`az group list` puste).
- [ ] `azure-1.typ` bez `westeurope`; zadania D i E korzystają ze zmiennych z preflightu.
- [ ] PDF buduje się bez ostrzeżeń; każda `*Weryfikacja:*` potwierdzona.
- [ ] ZIP `azure-materialy.zip` zawiera skrypt preflight.
