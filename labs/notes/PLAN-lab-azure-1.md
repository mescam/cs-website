# Plan redakcyjny — Azure 1: pierwsze zasoby (spotkanie 1 bloku Azure)

Dokument decyzyjny dla skryptu `labs/azure-1.typ`. Nie jest materiałem studenckim.

## Miejsce w kursie

Blok „Kontenery aplikacyjne" (Docker/Kubernetes/GitOps/Istio) jest zamknięty.
Spotkanie otwiera nowy blok Azure i jest **świadomie bez IaC**: student poznaje
dzierżawę, subskrypcję, grupę zasobów, portal, Cloud Shell i Azure CLI, a dopiero
kolejne spotkania przechodzą na Terraform (draft `labs/draft/03-azure.md`,
projekty A1–A4).

## Założenia

- Student ma już aktywną subskrypcję **Azure for Students** (zakładanie konta
  nie jest częścią zajęć).
- Narzędziem jest **Cloud Shell w trybie Bash** (efemeryczny) — brak wymagań
  lokalnych poza przeglądarką; `psql` i `git` są tam preinstalowane.
- Region: **westeurope** (sprawdzony w subskrypcji testowej; student sprawdza
  własne ograniczenia). Polska Centralna odpada dla tej subskrypcji i tak:
  Burstable dla PostgreSQL tam nie występuje.
- Wszystkie polecenia wykonane od zera w subskrypcji testowej (grupa
  `rg-zsrtest-azure1`, usunięta po teście). Koszt testu < 0,05 USD.

## Weryfikacje z subskrypcji (az 2.91.0, 07.12.2026)

| Twierdzenie | Wynik pomiaru |
|---|---|
| Grupa zasobów + tagi | `az group create` → Succeeded |
| Storage: konto, kontener, blob | konto i kontener tworzy rola Owner; **bloby wymagają roli `Storage Blob Data Contributor`**; propagacja uprawnienia ≈ 60–75 s (5. próba co 15 s) |
| VM `Standard_B1s` + Ubuntu2404 | `az vm create` zakończone powodzeniem mimo restrykcji stref 1/3; domyślny dysk **Premium_LRS klasy P4 (30 GiB)**, publiczne IP **Standard** |
| VM `Standard_B2ats_v2` | odrzucone: limit rodziny Basv2 = 0 w subskrypcji; CLI zamiast komunikatu kończy się tracebackem (`The content for this response was already consumed`) — objaw do diagnostyki |
| Limity vCPU subskrypcji | Total Regional 10, rodzina BS 10, rodziny B-v2 **0** |
| Grupy zarządzania | `az account management-group list` → `AuthorizationFailed` w sub studenckiej (bez podniesienia uprawnień) — potwierdzone jako normalny objaw |
| nginx na porcie 80 | `az vm open-port --port 80 --priority 1005` → reguła `open-port-80` w NSG `vm-zsrtestNSG`; HTTP 200 z zewnątrz |
| PostgreSQL Flexible | Burstable B1ms dostępny w westeurope (`list-skus`); CLI ostrzega *„Paid Tier"*; tworzenie trwało **25 minut**; reguła zapory z `--public-access` ma automatyczną nazwę `FirewallIPAddress_...` |
| Połączenie z bazą | `psql` z VM: CREATE/INSERT/SELECT działa; po dodaniu reguły dla drugiego adresu (`firewall-rule create`) połączenie działa też z tego miejsca; `az postgres flexible-server connect` nie istnieje bez rozszerzenia |
| Metryki pod obciążeniem | `yes > /dev/null` przez 90 s: Percentage CPU (Maximum) 0,63% → **99,79%** |
| Ceny PAYG (Retail Prices API, westeurope) | B1s Linux **0,012 USD/h**; PG B1MS compute **0,0199 USD/h**; PG storage **0,1369 USD/GB/mies.** (32 GiB ≈ 4,38 USD/mies.); dysk P4 **5,81 USD/mies.**; IP Standard **0,005 USD/h** |

Koszt 2-godzinnego spotkania (PAYG, bez darmowych kwot): ~**0,09 USD**;
pozostawione na tydzień ~3–5 USD — dlatego sprzątanie jest zadaniem ocenianym.

## Szkielet zadań

| Zadanie | Treść | Kryterium |
|---|---|---|
| A | Orientacja: portal, Cloud Shell, subskrypcja, dzierżawa, limity i regiony | wskazane identyfikatory; lista regionów |
| B | Pierwsza grupa zasobów z tagami | `az group show` + grupa widoczna w portalu |
| C | Storage Account: konto, kontener, rola danych, blob w obie strony | roundtrip pliku + rola w IAM |
| D | VM + nginx wystawiony na świat | HTTP 200 z poza chmury, tabela reguł NSG |
| E | PostgreSQL Flexible + połączenie z VM | `SELECT` zwraca wiersz wstawiony z VM |
| F | Obserwacja: Activity Log, metryki, koszty, Resource Graph | wykres CPU, widok kosztów, wynik zapytania |
| G | Sprzątanie i potwierdzenie usunięcia | `az group exists` → False |

Bonusy (gdy zostanie czas): `psql` z Cloud Shell (reguła zapory dla IP
wyjściowego), zatrzymanie/deallocate VM i obserwacja kosztów, budżet w portalu.

## Pułapki (sprawdzone)

| Pułapka | Objaw | Rozwiązanie w materiale |
|---|---|---|
| Region niedozwolony | `NotAvailableForSubscription`, odmowa utworzenia zasobu | subskrypcje Azure for Students mogą mieć politykę „Allowed resource deployment regions" (~5 regionów); opis sprawdzenia + wybór z listy |
| Limity rodzin VM | B-v2 = 0 vCPU w subskrypcji | `az vm list-skus --size ... --output table` przed tworzeniem; w wariancie podstawowym `Standard_B1s` |
| Bug CLI przy odrzuceniu wdrożenia | traceback `The content for this response was already consumed` | prawdziwa przyczyna w restrykcjach/limitach, nie w CLI; wpis w diagnostyce |
| Blob 403 mimo Owner | `This request is not authorized to perform this operation` | płaszczyzna danych wymaga `Storage Blob Data Contributor`; przypisanie na konto storage, propagacja ~1 min |
| Nazwa konta storage | `StorageAccountAlreadyTaken` | nazwa globalna, 3–24 znaki, małe litery i cyfry |
| Tworzenie PG | minutami brak postępu w CLI | Flexible Server tworzy się 5–20 min; ostrzeżenie „Paid Tier" jest oczekiwane |
| Klucz SSH zniknął | `Permission denied (publickey)` po nowej sesji Cloud Shell | sesja efemeryczna usuwa `~/.ssh`; `az vm user update --ssh-key-values` wgrywa nowy klucz |
| Cloud Shell nie startuje | brak terminala po wyborze subskrypcji | wymaga zarejestrowania `Microsoft.CloudShell`; kroki w diagnostyce |
| Grupy zarządzania | `AuthorizationFailed` przy `az account management-group list` | w sub studenckiej wymagane podniesienie uprawnień; objaw opisany w teorii |

## Wejście (co już umieją)

- Lab Docker/Kubernetes: kontener, obraz, port, klient bazy po nazwie hosta.
- Podstawy terminala i SSH (lab Ansible).

## Wyjście (świadomie odraczamy)

| Temat | Gdzie należy |
|---|---|
| Terraform, stan zdalny | kolejne spotkania bloku Azure (projekty A1+) |
| Sieć prywatna, vnet integration, private endpoint | rozszerzenie poza 2 h |
| AKS | ostatnie spotkanie bloku |
| Entra ID w głębi (RBAC własne definicje, PIM) | wykład o bezpieczeństwie |

## Kryteria odbioru

- `nix build path:.#azure-student` przechodzi; PDF bez ostrzeżeń i przepełnień.
- Każda `*Weryfikacja:*` potwierdzona pomiarem w subskrypcji testowej.
- Wszystkie linki 200; polecenia przepisane dokładnie tak, jak w materiale.
- Grupa testowa usunięta po zakończeniu testów (`az group exists` → False).
