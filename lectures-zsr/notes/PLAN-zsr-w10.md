# Plan redakcyjny — ZSR 10 „IaC w zespole: właściciel i zegar"

> **Uwaga (13.12.2026):** wersja wdrożona powstała według [PLAN-zsr-w10-narracja.md](PLAN-zsr-w10-narracja.md). Ten dokument opisuje poprzednią wersję (14 slajdów, 07.12.2026) i zostaje jako zapis decyzji.

Dokument decyzyjny dla przepisania `zsr-w10.typ` i `notes/zsr-w10.md`. Zapisuje, **co** ma być na slajdach, **dlaczego** i **jakim łańcuchem pytań** prowadzi się wykład. Nie jest slajdami dla studentów.

**Zakres:** wyłącznie W10. W09 pozostaje bez zmian — jego gęstość jest punktem odniesienia, nie przedmiotem korekty.

**Założenie:** następnym wykładem po W09 „Infrastructure as Code" jest W10 „IaC w zespole". Jeśli chodziło o W11, ten plan trzeba przenieść na inny temat.

## 1. Umiejscowienie w kursie

W09 pokazał, **co** plan pokazuje i **jak** Terraform wiąże konfigurację ze stanem. W10 odpowiada na dwa pytania, których W09 nie rozstrzyga:

- **kto** jest właścicielem zasobu — granica state, kontrakt modułu, podział stanów;
- **kiedy** wolno go zmienić — lock, zapisany plan, dryf.

To jest cała oś wykładu. Nie „moduły, backend i locking", tylko **właściciel i zegar**.

**Wejście (co już wiedzą):**

| Wykład | Co wnosi do W10 |
|---|---|
| W01 | system zamówień (`orders-api`, `orders-worker`, kolejka `orders`, baza); idempotencja jako pojęcie |
| W02–W04 | deklaracja i rekonsyliacja w klastrze; granica kontrolera jako analogia granicy state |
| W05 | DLQ i głębokość kolejki — język, w którym oceniamy skutek zmiany |
| W06 | GitOps, plan jako artefakt CI, promocja i przegląd zmiany |
| W07 | tożsamość, zakres roli, least privilege — dlaczego rozszerzenie uprawnień jest zmianą |
| W08 | region, strefa, control plane i data plane; backend jako usługa |
| W09 | state, plan, `moved`, zastąpienie, częściowy apply; jawne odesłanie modułów, backendu, locka i dryfu do W10 |

**Wyjście (co świadomie odraczamy):**

| Temat | Gdzie należy |
|---|---|
| Polityki jako bramka (OPA, Sentinel) | W14; w W10 tylko wzmianka w wnioskach |
| Migracja zasobu między stanami (`state rm`, `import`) | notatki i odpowiedź na pytanie; nie slajd |
| RTO/RPO, backup i odtwarzanie danych | W12 |
| Koszt zasobów i zespołu | W13 |
| Ansible i różnica odpowiedzialności | laboratorium 1 |
| Szczegóły providera, CRUD i protokół pluginów | W09 |

**Kontynuacja narracji:** W09 kończy się planem jako przedmiotem przeglądu. W10 zaczyna się od poranka, w którym dwa plany przeszły, a jedna zmiana zniknęła. To pokazuje, że przegląd planu jest konieczny, ale nie wystarcza, gdy granica własności jest źle postawiona.

## 2. Kontrakt dydaktyczny

- **Budżet bazowy:** 5 min problem + 1 min agenda + 29 min pojęcia i mechanizmy + 6 min przypadek + 3 min wnioski + 1 min źródła = 45 min.
- **Otwarcie:** poniedziałek, dwa pipeline'y, dwa plany, jeden TTL. Oba apply kończą się sukcesem, a TTL wraca do wartości sprzed zmiany.
- **Przykład przewodni:** wyłącznie system zamówień — namespace `shop`, kolejka `orders`, stany `network-prod`, `orders-prod`, `orders-test`. Żadnego drugiego przykładu.
- **Decyzja:** przypadek „plan A czeka na przegląd, operator zmienia kolejkę w portalu, pipeline B podnosi serial". Student ma rozstrzygnąć, co zrobić z planem A, z propozycją `force-unlock` i z wartością z portalu.
- **Kontekst chmurowy:** jeden slajd `#cloud` — backend stanu (Azure Blob) jako usługa platformy: tożsamość, dzierżawa blobu, wersjonowanie, niedostępność. Wchodzi w budżet.
- **Emoji:** wyłącznie `#cloud` z modułu `emoji`. Zero surowych znaków Unicode.
- **Źródła:** dokumentacja pierwotna Terraform, AzureRM i Microsoft przy każdym twierdzeniu zależnym od wersji, z datą sprawdzenia.
- **Ostatni slajd treściowy:** 5 wniosków + pytanie transferowe. Potem zwykła bibliografia; żadnej lektury obowiązkowej na W11.

## 3. Diagnoza obecnej W10 (13 slajdów)

Obecna wersja jest zestawem mechanizmów obok siebie: moduł, walidacja, podział state, backend, lock, stary plan, dryf, sekrety, dostępność backendu, przypadek. Każdy element jest poprawny, ale **żaden nie wynika z poprzedniego**. Prowadzenie takiego wykładu polega na zapowiadaniu kolejnych tematów, a nie na opowiadaniu jednej historii.

W09 miał w notatkach sekcję „Jak opowiedzieć ten wykład", ale na slajdach nie było widać przejść; prowadzący musiał odtwarzać je w głowie. W10 zapisuje przejścia jako gotowe zdania i przypisuje je do slajdów, więc na sali nie trzeba ich wymyślać.

W09 miał 19 slajdów i kilkanaście mechanizmów; przy 45 minutach wypadało po około 2 minuty na pojęcie. W10 schodzi do **14 slajdów i 8 pojęć**, po 3–4 minuty każde, z przypisaniem do aktów.

| # | Problem w wersji obecnej | Korekta w nowej wersji |
|---|---|---|
| 1 | Otwarcie „Dwie zmiany tego samego środowiska" nie pokazuje, jak doszło do nadpisania; brak czasu, liczb i finału | Otwarcie: konkretny poniedziałek, dwa plany, końcowy TTL; tabela czasu i `#cols` „Co wiemy / Czego nie wiemy" |
| 2 | Brak tezy; 13 slajdów to lista mechanizmów | Oś „właściciel i zegar"; trzy akty: właściciel, zegar, nośnik; każde pojęcie odpowiada na pytanie poprzedniego slajdu |
| 3 | Moduł i walidacja to składnia bez pytania o własność | Moduł jako kontrakt: wejścia, wyjścia, wersja; walidacja schodzi do notatek |
| 4 | Podział state pojawia się, zanim wiadomo, po co dzielić | Podział po granicy i incydencie; tabela właścicieli oraz jawny koszt kolejności zmian |
| 5 | Lock, stary plan i dryf są obok siebie, bez rozróżnienia | Każdy rozwiązuje inny failure; przypadek wymusza odróżnienie locka od starego planu |
| 6 | Dwa slajdy chmurowe (backend, DR) nie łączą się z resztą | Jeden `#cloud`: backend jako usługa, powiązany z sekretami i dostępnością |
| 7 | Brak slajdu wniosków; po przypadku od razu źródła | Wnioski + pytanie transferowe, potem źródła |
| 8 | Tytuły rzeczownikowe („Moduł: interfejs dla użytkownika", „Zakres blokady state") | Tytuły-twiedzenia z konkretnej sytuacji |
| 9 | Przypadek ma 3 minuty i tylko lock; nie używa starego planu ani dryfu | 6 minut, trzy pytania, decyzja o planie, portalu i kodzie |
| 10 | Notatki mają 26 linii: brak przebiegu 0–45, brak pytań kontrolnych | Notatki z przebiegiem, drzewem decyzji, 3 pytaniami i cięciami |

## 4. Oś wykładu — trzy akty

1. **Właściciel** (slajdy 4–6): granica state, kontrakt modułu, podział stanów. Odpowiedź na incydent z otwarcia.
2. **Zegar** (slajdy 7–9): lock, zapisany plan, dryf. Co się dzieje, gdy zmiana trwa, a stan się zmienia.
3. **Nośnik** (slajdy 10–11): sekrety w state i planie, backend jako usługa. Co jeszcze może pójść źle z samym plikiem.

Przypadek (slajd 12) testuje akt drugi i trzeci: stary plan, portal i propozycja `force-unlock` w jednej minucie.

**Czego ten wykład nie jest:**

- nie jest kursem składni modułów Terraform;
- nie jest porównaniem Terraform, Ansible, Pulumi i Bicep;
- nie jest katalogiem backendów;
- nie jest lekcją o politykach jako kodzie — to W14;
- nie powtarza `moved`, znaków planu ani CRUD providera z W09.

## 5. Łańcuch pytań i przejść (kontrakt flow)

Każdy slajd odpowiada na pytanie, które zostawił poprzedni, i zostawia następne. Zdania przejścia są zapisane dosłownie — to one decydują, czy wykład się klei.

| # | Slajd | Pytanie, na które odpowiada | Pytanie, które zostawia | Zdanie przejścia |
|---|---|---|---|---|
| 2 | Obie zmiany przeszły, a TTL wrócił | Co się stało w poniedziałek? | Kto był właścicielem namespace? | „Zacznijmy od pytania, którego nie ma w żadnym z tych planów: kto jest właścicielem tego zasobu?" |
| 3 | Plan wykładu | Jak będzie prowadzona historia? | — | „Ta historia ma trzy akty: właściciel, zegar i nośnik. Zaczynamy od właściciela." |
| 4 | Granica state wyznacza zasięg planu i uprawnień | Dlaczego dwa stany mogły zmienić ten sam zasób? | Jak zapisać granicę w kodzie? | „Granicę trzeba wyrazić w kodzie. Najprostszym nośnikiem jest moduł." |
| 5 | Moduł wystawia kontrakt: wejścia, wyjścia i wersję | Jak platforma daje namespace, nie oddając go? | Kto utrzymuje który state? | „Moduł mówi, co wolno wziąć. Podział stanów mówi, kto to utrzymuje." |
| 6 | Podział state idzie za odpowiedzialnością zespołu | Jak wyglądają stany i kto za nie odpowiada? | Co, jeśli dwie osoby sięgną do jednego stanu? | „Nawet w jednym stanie dwie zmiany mogą się zderzyć. Tu wchodzi lock." |
| 7 | Lock serializuje zapis w obrębie jednego state | Co lock serializuje, a czego nie widzi? | Co, jeśli plan czekał na przegląd? | „Lock trzyma zapis, ale nie trzyma planu przez cały czas przeglądu." |
| 8 | Zapisany plan pasuje tylko do jednego serialu stanu | Dlaczego zapisany plan przestaje pasować? | Co, jeśli zmiana przyszła z portalu? | „A co, jeśli nikt nie uruchomił pipeline'u, tylko ktoś kliknął w portalu?" |
| 9 | Ręczna zmiana zostawia trzy decyzje | Jakie decyzje zostawia ręczna zmiana? | Co, jeśli state wycieknie albo backend padnie? | „Zostaje sam plik stanu: co w nim leży i od czego zależy." |
| 10 | State i plan zawierają dane wrażliwe | Dlaczego state i plan są danymi chronionymi? | Kto utrzymuje backend? | „Ten plik leży w usłudze, która też ma swoje okno serwisowe." |
| 11 | #cloud Backend stanu jest usługą platformy | Co się dzieje, gdy backend jest niedostępny? | Co zrobimy z porannym incydentem? | „Wróćmy do porannej zmiany. Mamy wszystkie pojęcia, żeby podjąć decyzję." |
| 12 | Przypadek: blokada, portal i plan sprzed zmiany | Jak naprawić i zabezpieczyć? | Co zapamiętać? | „Szukamy układu, w którym następna zmiana nie powtórzy tego scenariusza." |

**Test flow:** jeśli slajd można przenieść w inne miejsce bez zmiany zdania przejścia, to jest elementem katalogu, a nie ogniwem historii. Przy każdej korekcie sprawdzić to najpierw.

## 6. Szkielet slajdów

| # | Slajd | Min | Rola | Treść i źródło |
|---|---|---|---|---|
| 1 | *(tytuł)* | — | — | „IaC w zespole"; podtytuł: „Kto jest właścicielem zasobu i kiedy wolno go zmienić" |
| 2 | Obie zmiany przeszły, a TTL wrócił | 0–5 | Problem | `#alertblock` Sygnał; tabela czasu: Anna plan+apply TTL P14D→P30D (09:40), Bartek plan kolejki 10→5 i TTL P30D→P14D (09:45; jego moduł zawiera też namespace), Bartek apply (10:10), audyt TTL P14D (10:20); `#cols` „Co wiemy" (oba apply się udały, queue 5, TTL P14D) / „Czego nie wiemy" (kto jest właścicielem namespace, dlaczego lock nie zadziałał, czy P30D było potrzebne) |
| 3 | Plan wykładu | 5–6 | Agenda | 7 punktów: incydent, właściciel, podział, zegar, dryf, `#cloud` nośnik, przypadek |
| 4 | Granica state wyznacza zasięg planu i uprawnień | 6–9 | Pojęcie | `#defblock` definicja robocza: zbiór zasobów, które jeden zespół planuje i wykonuje razem, w jednym pliku state i jednej ścieżce apply; cytat z dokumentacji o mapowaniu jeden obiekt → jedno resource instance; `#flow` dwa stany na tym samym namespace; `#src` Purpose of state |
| 5 | Moduł wystawia kontrakt: wejścia, wyjścia i wersję | 9–13 | Mechanizm | `#codebox` wywołanie modułu `queue` z `namespace_id` z data source, `ref=v1.4.0`; 3 punkty: namespace jest wejściem, nie zasobem; wersja modułu jest częścią kontraktu; walidacja wejść zostaje w module, zachowanie sprawdza plan; `#src` Modules |
| 6 | Podział state idzie za odpowiedzialnością zespołu | 13–17 | Mechanizm | `#data-table` 3 stany: `network-prod` (platforma, namespace, sieć), `orders-prod` (zespół orders, kolejka, subskrypcje), `orders-test` (zespół orders); `#defblock` zasada: jeden state, jeden właściciel, jedna ścieżka apply; `#alertblock` koszt: rozdzielenie usuwa konflikt zapisu, ale wprowadza kolejność zmian, której Terraform nie pilnuje między stanami; `#src` Workspaces |
| 7 | Lock serializuje zapis w obrębie jednego state | 17–21 | Mechanizm | `#data-table` 3 sytuacje: ten sam state → Bartek czeka; dwa stany na tym samym zasobie → brak wspólnej blokady; ten sam state i portal → lock nie widzi portalu; `#alertblock` lock chroni zapis stanu, nie własność zasobu; `force-unlock` tylko z ID i po potwierdzeniu osierocenia; `#src` State locking |
| 8 | Zapisany plan pasuje tylko do jednego serialu stanu | 21–25 | Mechanizm | `#codebox` timeline: plan `-out` przy serial 17, apply B → serial 18, apply planu → `Error: Saved plan is stale`; 3 punkty: plan zapisuje lineage i serial, apply porównuje, po zmianie stanu trzeba przeplanować; `#alertblock` to nie błąd locka — `force-unlock` nic nie da; `#src` plan/apply + kod źródłowy |
| 9 | Ręczna zmiana zostawia trzy decyzje | 25–29 | Implikacja | `#data-table` 3 decyzje: przywróć konfigurację (zmiana była błędem), przyjmij zmianę do kodu (była potrzebna), odśwież state (`plan -refresh-only`); przykład: operator wyłączył odbiór w portalu podczas incydentu; `#src` plan modes |
| 10 | State i plan zawierają dane wrażliwe | 29–32 | Implikacja | `#defblock[sensitive]` redaguje wyjście, ale wartość zostaje w state i planie; 3 punkty: plan `-out` zawiera pełną konfigurację i sekrety w cleartext, ograniczyć dostęp do state i artefaktów, `ephemeral`/`write-only` jako opcje nowszych wersji; `#src` Manage sensitive data + plan `-out` |
| 11 | #cloud Backend stanu jest usługą platformy | 32–35 | Chmura | `#codebox` backend `azurerm` z `use_azuread_auth = true`; 3 punkty: Entra ID zamiast klucza, dzierżawa blobu jako lock, wersjonowanie blobu odtwarza plik, nie zasoby; `#alertblock` backend niedostępny: infrastruktura działa, apply stoi; `#src` azurerm backend + Azure Blob versioning |
| 12 | Przypadek: blokada, portal i plan sprzed zmiany | 35–41 | Decyzja | `#defblock` założenia: po podziale stanów `orders-prod` ma tylko kolejkę; `#data-table` os czasu: 10:00 plan A `-out` (serial 17), 10:05 operator w portalu 10→3, 10:07 apply B (tag, serial 18), 10:10 apply A → `Saved plan is stale`, 10:12 propozycja `force-unlock`; `#alertblock` 3 pytania: co z planem A i force-unlock, czy nowy plan 3→5 zatwierdzić, co zmienić w procesie |
| 13 | Co zapamiętać przed następną zmianą | 41–44 | Domknięcie | 5 wniosków: granica state wyznacza właściciela i zasięg; moduł jest kontraktem; lock serializuje zapis w jednym stanie; zapisany plan pasuje do jednego serialu; ręczna zmiana wymaga decyzji, a backend jest usługą; pytanie transferowe: „Zespół chce dodać trzeci stan `orders-staging`. Jakie pytania zadać, zanim powstanie?" |
| 14 | Dokumentacja i dalsza lektura | 44–45 | — | 7–8 linków: state purpose, locking, plan, sensitive data, azurerm backend, modules, workspaces, Azure Blob versioning; data sprawdzenia 07.12.2026 |

**Rytm wizualny:** jeden dominujący element na slajd; kod maksymalnie 10 linii; nie łączyć dwóch dużych tabel na jednym slajdzie; po tabeli idzie diagram albo kod, po kodzie tabela albo lista. Slajdy 2, 6, 7, 9, 12 to tabele; 4 to diagram; 5, 8, 11 to kod; 10 to definicja; 13 to lista. Dzięki temu prowadzący zmienia typ uwagi co 2–4 minuty i nie walczy z dwoma konkurującymi elementami.

## 7. Budżet i cięcia

| Blok | Minuty | Slajdy |
|---|---|---|
| Problem | 5 | 2 |
| Agenda | 1 | 3 |
| Akt I: właściciel | 11 | 4–6 (3 + 4 + 4) |
| Akt II: zegar | 12 | 7–9 (4 + 4 + 4) |
| Akt III: nośnik | 6 | 10–11 (3 + 3) |
| Przypadek | 6 | 12 |
| Domknięcie | 4 | 13–14 (3 + 1) |

**Kontrola czasu:** cięcie w kolejności: (a) szczegóły `ephemeral`/`write-only` do jednego zdania, (b) `#codebox` backendu do trzech punktów, (c) trzeci wiersz dryfu omówiony ustnie. Nie skracamy: otwarcia, granicy state, różnicy lock vs stary plan, przypadku.

## 8. Rozwiązanie przypadku (tylko do notatek)

**Fakty:** plan A jest zapisany przy serialu 17; apply B podniósł serial do 18; apply A dostaje `Saved plan is stale`. To nie jest błąd locka — blokada nie jest w ogóle przyczyną. `force-unlock` jest narzędziem do osieroconej blokady, a nie do starego planu.

**Decyzja:**

| Sytuacja | Co zrobić | Co się zmienia |
|---|---|---|
| 3 było świadomą decyzją incydentu | zaktualizować kod do 3, przejrzeć nowy plan, apply | kod i state doganiają rzeczywistość; zasób bez zmian |
| 3 było przypadkiem albo improwizacją | przywrócić 5 po akceptacji właściciela incydentu | zasób wraca do konfiguracji |
| nie wiadomo, czy 3 jest potrzebne | `plan -refresh-only`, potem decyzja z właścicielem | state przyjmuje rzeczywistość, zasób bez zmian |

**Dodatkowo:**

- B nie jest winny: jego apply poprawnie zapisał serial 18. A musi przeplanować.
- Bartek nie jest nieuważny: jego moduł zawiera namespace, więc plan wyglądał na doprowadzenie do konfiguracji; struktura pozwoliła na duplikat.
- Zmianę z portalu wpisać do osi czasu incydentu; nie zostawiać rozjazdu kod / state / zasób.
- Bramka na przyszłość: tylko pipeline ma prawo zapisu do produkcji; portal jako break-glass z zgłoszeniem; alert na zmiany poza Terraformem; plan i apply blisko siebie; po approvalu świeży plan i diff.
- `force-unlock` tylko wtedy, gdy jest błąd locka i potwierdzone, że właściciel nie działa.

**3 pytania kontrolne do notatek:**

1. Czym różni się lock od komunikatu `Saved plan is stale`? — Lock serializuje zapis w jednym stanie; stale plan oznacza, że stan zmienił się po wygenerowaniu planu. To nie jest błąd blokady.
2. Kiedy wybrać `plan -refresh-only`? — Gdy zmiana poza Terraformem była świadoma i chcemy przyjąć ją do state bez zmiany zasobu; nie wtedy, gdy chcemy przywrócić konfigurację.
3. Dlaczego moduł nie może tworzyć namespace? — Bo namespace ma jednego właściciela (platformę); dwa stany na tym samym obiekcie łamią mapowanie i prowadzą do ostatniego zapisu.

## 9. Ustalenia z dokumentacji — sprawdzone 07.12.2026

| # | Ustalenie | Wpływ na wykład |
|---|---|---|
| 1 | Terraform oczekuje, że każdy obiekt zdalny jest przypisany do jednego resource instance; przy dwóch wystąpieniach mapowanie staje się niejednoznaczne | Otwarcie i slajd granicy: dwa stany na namespace to nie „dwa widoki", tylko złamanie mapowania |
| 2 | Workspaces nie służą do dekompozycji systemu ani do rozdziału poświadczeń; każdy podsystem powinien mieć osobną konfigurację i backend | Slajd podziału: osobne root moduły i backendy, nie workspaces |
| 3 | Moduł to kontener zasobów; wejścia przyjmują wartości, wyjścia zwracają wyniki; wersję można ograniczać dla źródeł registry/git | Slajd modułu: kontrakt, nie kopia zasobów |
| 4 | Lock jest automatyczny dla operacji zapisujących state, jeśli backend go wspiera; `force-unlock` wymaga ID i służy do osieroconej blokady | Slajd locka i przypadek: force-unlock to nie naprawa starego planu |
| 5 | Backend `azurerm` trzyma state w blobie i używa natywnych mechanizmów Blob Storage do blokady; blokada jest dzierżawą blobu (lease), a osierocona dzierżawa wymaga przerwania; rekomendowane uwierzytelnienie to Entra ID (`use_azuread_auth`) | Slajd `#cloud`: tożsamość, dzierżawa, wersjonowanie |
| 6 | Zapisany plan zawiera lineage i serial stanu; apply porównuje je z bieżącym stanem i odrzuca plan komunikatem `Saved plan is stale` | Slajd starego planu; dokumentacja CLI nie opisuje tego wprost — mechanizm potwierdzony w kodzie i dyskusji HashiCorp, zgłoszenie dokumentacyjne #2827 |
| 7 | `-refresh-only` tworzy plan, którego celem jest tylko aktualizacja state i outputów do zmian wykonanych poza Terraformem; nie zmienia zasobów zdalnych | Slajd dryfu: trzy decyzje |
| 8 | `sensitive` powoduje redakcję w wyjściu, ale wartości trafiają do state i planu; `ephemeral` (1.10+) i `write-only` (1.11+) pozwalają część wartości pominąć | Slajd sekretów: nie ma jednego przełącznika „usuń z state" |
| 9 | Plan `-out` zawiera pełną konfigurację i wartości wrażliwe w cleartext, nawet jeśli w terminalu były zamaskowane | Slajd sekretów: plan jako artefakt CI do ograniczenia dostępu |
| 10 | `azurerm_servicebus_queue`: `name` i `namespace_id` wymuszają nowy zasób; `default_message_ttl` i `max_delivery_count` zmieniają się w miejscu; domyślny `max_delivery_count` to 10 | Otwarcie i przypadek: TTL oraz licznik prób to zmiany w miejscu, nie zastąpienie |
| 11 | Wersjonowanie blobu tworzy nową wersję przy każdym zapisie lub usunięciu i pozwala promować poprzednią wersję | Slajd `#cloud`: historia wersji odtwarza plik, nie cofa zasobów w chmurze |

**Cytaty do wykorzystania w planie i notatkach:**

> Terraform expects that each remote object is bound to only one resource instance in the configuration. If a remote object is bound to multiple resource instances, the mapping from configuration to the remote object in the state becomes ambiguous, and Terraform may behave unexpectedly.

> Workspaces are not appropriate for system decomposition or deployments requiring separate credentials and access controls.

> Terraform stores values with the `sensitive` argument in both state and plan files.

> If your plan includes any sort of sensitive data, even if obscured in Terraform's terminal output, it will be saved in cleartext in the plan file.

> Refresh-only mode creates a plan whose goal is only to update the Terraform state and any root module output values to match changes made to remote objects outside of Terraform.

**Źródła ustaleń:** [Purpose of state](https://developer.hashicorp.com/terraform/language/state/purpose) · [State locking](https://developer.hashicorp.com/terraform/language/state/locking) · [plan](https://developer.hashicorp.com/terraform/cli/commands/plan) · [apply](https://developer.hashicorp.com/terraform/cli/commands/apply) · [Manage sensitive data](https://developer.hashicorp.com/terraform/language/manage-sensitive-data) · [azurerm backend](https://developer.hashicorp.com/terraform/language/backend/azurerm) · [Modules](https://developer.hashicorp.com/terraform/language/modules/develop) · [Module syntax](https://developer.hashicorp.com/terraform/language/modules/syntax) · [Workspaces](https://developer.hashicorp.com/terraform/language/state/workspaces) · [CLI workspaces](https://developer.hashicorp.com/terraform/cli/workspaces) · [Azure Blob versioning](https://learn.microsoft.com/en-us/azure/storage/blobs/versioning-overview) · [Microsoft — Troubleshoot Terraform on Azure](https://learn.microsoft.com/en-us/azure/developer/terraform/troubleshoot) · [Saved plan issue #2827](https://github.com/hashicorp/web-unified-docs/issues/2827)

**Luki dokumentacyjne:** zachowanie `Saved plan is stale` nie jest opisane w stronach CLI `plan` i `apply`; jest w kodzie `backend/local/backend_local.go` i w dyskusjach HashiCorp. W notatkach oznaczyć jako „mechanizm potwierdzony w kodzie, nie w podręczniku"; nie cytować jako dokumentacji CLI.

## 10. Kryteria odbioru

- [x] 14 slajdów; PDF nie większy niż 14 stron; budżet pokrywa ciągły przedział 0–45 min.
- [x] Test flow: każde zdanie przejścia pasuje do sąsiednich slajdów; żadnego slajdu nie można przenieść bez zmiany przejścia.
- [x] Tytuły są twierdzeniami z przykładu; brak figurek „X, nie Y" i nagłówków rzeczownikowych.
- [x] Przypadek ma 6 minut, trzy pytania i drzewo decyzji w notatkach; nie kończy się przed źródłami.
- [x] Każde twierdzenie zależne od wersji ma `#src` i datę; linki ze slajdów zwracają HTTP 200.
- [x] Jeden przykład (`orders`), jeden wątek chmurowy, brak surowych emoji.
- [x] Notatki: przebieg 0–45, odpowiedź na otwarcie, drzewo decyzji, 3 pytania kontrolne, cięcia.
- [x] README zaktualizowany po przebudowie (wiersz W10 i sekcja o planie).
- [x] W09 nietknięty.

Sprawdzenie wykonano 07.12.2026: `nix build path:.` zakończył się sukcesem, `pdfinfo` dał 14 stron przy 14 slajdach, przegląd wizualny wszystkich stron nie wykazał przepełnień, linki ze slajdów zwróciły HTTP 200, skan surowych emoji w `.typ` — brak. Nie przeprowadzono próby ustnej wykładu.

## 11. Ryzyka

| Ryzyko | Reakcja |
|---|---|
| Slajd granicy jest zbyt abstrakcyjny | Otwarcie i tabela incydentu są konkretem; definicja pojawia się dopiero po pytaniu „kto jest właścicielem?" |
| Slajd modułu zamienia się w tutorial składni | Jedno wywołanie modułu, trzy punkty, walidacja w notatkach |
| Lock, stary plan i dryf zlewają się w jedno | Każdy slajd ma inny failure i inne pytanie; przypadek wymusza odróżnienie |
| Przypadek jest za duży na 6 minut | Trzy pytania, drzewo decyzji; cięcia: sekrety i backend do jednego zdania |
| Podział stanów obiecuje więcej, niż daje | `#alertblock` o kolejności zmian między stanami; brak wymyślonego mechanizmu „locka między stanami" |
| Wersje providerów i CLI się starzeją | Data 07.12.2026; w W10 nie pinujemy wersji providera; moduł przez `ref` |
| Student zna Terraform z tutoriala i nudzi się | Punkt ciężkości na awariach zespołowych: własność, serial, portal, backend |
| Nakładka z W09 | W09 mówi „co plan pokazuje"; W10 „kto i kiedy może go wykonać"; jawne odesłanie, bez powtarzania `moved` i znaków planu |

## 12. Status wdrożenia

1. Oś „właściciel i zegar" i łańcuch przejść — przyjęte do wdrożenia.
2. `zsr-w10.typ` — zapisany; 14 slajdów.
3. `notes/zsr-w10.md` — przebudowane: „Jak opowiedzieć", przebieg 0–45, drzewo decyzji, 3 pytania kontrolne, cięcia.
4. `nix build path:.` — PDF ma 14 stron; README zaktualizowany.
5. Próba ustna 45 minut — pozostaje przed użyciem wykładu.
