# ZSR 10 — IaC w zespole

Budżet: 45 minut, w tym dyskusja. Plan prowadzenia, nie wynik próby czasowej. Tytuł i bibliografia bez osobnych bloków czasowych. Wszystkie dane liczbowe przypadków są dydaktyczne. Fragmenty HCL służą analizie; nie są kompletnymi instrukcjami wdrożenia.

## Jak opowiedzieć ten wykład

Trzymaj jedną historię i jedną obsadę: Anna zmienia TTL w `network-prod`, Bartek planuje kolejkę w `orders-prod`, a jego moduł też deklaruje namespace. Nie zaczynaj od modułów. Na otwarciu rozstrzygnij od razu hipotezę z W09: blokada nie zadziałała, bo nie było wspólnego stanu — i zostaw jedno pytanie: czyja konfiguracja wolno deklarować namespace.

Potem cały wykład to ta sama tabela: najpierw jako zagadka, potem jako wybór (jeden stan albo podział), potem jako domknięcie (wiersz TTL znika z planu Bartka). Slajdy 8–10 to ten sam poniedziałek tydzień później, wewnątrz jednego stanu. Przypadek nie wprowadza nowych nazw: pyta o fakty już na tablicy.

## Przebieg

| Minuty | Slajd | Sposób prowadzenia |
|---|---|---|
| 0–5 | Oba apply przeszły, a blokada nie zadziałała | Pokaż tabelę. Zapytaj: „Co tu się nie zgadza?" Podkreśl: oba apply się udały. Przeczytaj zdanie o module Bartka — to przyczyna, nie anegdota. Rozstrzygnij hipotezę z W09: lock nie miał wspólnego stanu. Zostaw pytanie o własność namespace. |
| 5–6 | Plan wykładu | Zapowiedz rytm: własność na tej tabeli, potem zegar na tej samej osi. |
| 6–9 | Dwa stany nie mają wspólnej blokady | Dwa wiersze. Zapytaj: „Co zmieniło się między jednym a dwoma zespołami?" Zmiana jest w organizacji: dwa zespoły, dwa stany. Skutek: dwie operacje na tym samym obiekcie nie czekają na siebie. |
| 9–13 | Dwa stany na jednym namespace: wygrywa zapis | Definicja granicy state. Pokaż duplikat namespace w `orders-prod`. Cytat: jeden obiekt → jedno resource instance. Zapytaj: „Kto jest właścicielem namespace?" (platforma). |
| 13–17 | Podział stanów usuwa kolizję i dodaje kolejność | Dwie kolumny. Lewa: lock działa, jeden plan obejmuje namespace, sieć i kolejkę. Prawa: brak wspólnej blokady, kolejność zmian ustala zespół. Zapytaj: „Kto ponosi większe ryzyko zmiany?" Workspace nie zrobi podziału — osobne root moduły i backendy (dokumentacja wprost). |
| 17–21 | Po podziale plan Bartka nie dotyka TTL | Wróć do tabeli z 9:40. Wskaż, że w planie Bartka zostaje kolejka, a namespace i TTL wypadają. `namespace_id` jest wejściem; data source to zależność, nie współwłasność. |
| 21–25 | Przegląd planu odbywa się poza lockiem | Tydzień później, ten sam stan. Lock trzyma zapis, nie przegląd. W Azure to dzierżawa blobu. `force-unlock` dopiero gdy właściciel nie działa — i to jest pytanie o dzierżawę, nie o plan. |
| 25–29 | Zapisany plan pasuje do jednego serialu | Oś: plan przy serialu 17, apply tagu → 18, apply planu → `Saved plan is stale`. Zapytaj: „Co zrobi force-unlock z tym błędem?" (nic). Dopowiedz o pliku `-out` jako sekrecie w CI. |
| 29–33 | Po zmianie w portalu zostają trzy decyzje | Operator ustawił 3; state mówi 10. Trzy decyzje. Zapytaj: „To samo co P30D z otwarcia?" (tak, to pytanie o wartość). |
| 33–36 | Lock w Azure to dzierżawa blobu | Backend jako usługa. Lease = lock, o którym była mowa wcześniej. Wersjonowanie przywraca plik; nie przywraca kolejki ani TTL. Backend down: kolejka dostarcza, apply stoi. |
| 36–41 | Ten sam poniedziałek, trzy pytania | Czytaj oś. Zbierz odpowiedzi. Klucz: A ma stary plan, nie błąd locka; B nie jest winny; nowy plan 3 → 5 wymaga decyzji. Drzewo w sekcji niżej. |
| 41–43 | Co zapamiętać przed następną zmianą | Pięć punktów, bez czytania slajdów. Pytanie transferowe: trzeci stan `orders-staging`. |
| 43–45 | Dokumentacja i dalsza lektura | Wskaż źródła; nie zadawaj lektury na W11. |

## Objaśnienia i założenia

- **Incydent otwarcia.** Anna: `network-prod`, TTL P14D → P30D, apply 09:40. Bartek: `orders-prod`, plan 10 → 5, a jego moduł zawiera też namespace — plan odświeża stan, widzi P30D jako dryf i planuje powrót do P14D. Apply 10:10 zapisuje 5 i P14D. Oba pipeline'y zielone. Dane dydaktyczne; mechanizm z dokumentacji.
- **Atrybuty.** `max_delivery_count` i `default_message_ttl` zmieniają się w miejscu; `name` i `namespace_id` wymuszają nowy zasób. Domyślny `max_delivery_count` to 10. TTL w ISO 8601, np. `P14D`.
- **Granica state.** Termin roboczy wykładu. Dokumentacja mówi o mapowaniu konfiguracji na obiekty zdalne i oczekuje jednego resource instance na obiekt; przy dwóch wystąpieniach mapowanie jest niejednoznaczne. Nie ma globalnego rejestru, który by to pilnował.
- **Moduł.** Przykład zakłada `data.azurerm_servicebus_namespace.shop` poza slajdem. `ref=v1.4.0` jest przykładowy. Walidacja wejść i wersjonowanie modułu są w laboratorium.
- **Podział stanów.** Osobne root moduły i backendy, nie workspaces. Podział usuwa konflikt zapisu, ale wprowadza kolejność zmian, której Terraform nie pilnuje. Cena jest jawna, nie ukryta.
- **Lock.** Per state/backend. W `azurerm` dzierżawa blobu; osierocona wymaga przerwania. `force-unlock` wymaga ID i nie naprawia starego planu. Lock nie widzi portalu.
- **Stary plan.** Plan zapisuje lineage i serial; apply porównuje je z bieżącym stanem. `Saved plan is stale` znaczy, że stan zmienił się po planie. Mechanizm potwierdzony w kodzie `backend/local/backend_local.go`; dokumentacja CLI nie opisuje go wprost (zgłoszenie #2827). W notatkach oznaczać jako mechanizm z kodu, nie cytat z podręcznika.
- **Dryf.** `plan -refresh-only` aktualizuje state i outputy do zmian poza Terraformem, nie zmienia zasobów. Po nim nadal decyzja o wartości w kodzie.
- **Backend.** `azurerm` używa Entra ID (`use_azuread_auth`) i natywnych mechanizmów Blob Storage; wersjonowanie blobu odtwarza plik, nie zasoby.

## Rozwiązanie przypadku

**Fakty:** plan A przy serialu 17; operator 10 → 3 o 10:05; apply B (tag) → serial 18; apply A → `Saved plan is stale`; propozycja `force-unlock`.

**Co jest błędem, a co nie:**

- B nie jest winny: jego apply poprawnie zapisał serial 18. A musi przeplanować.
- A nie może zastosować starego planu; to nie błąd locka.
- `force-unlock` nie dotyczy tej sytuacji: nie ma osieroconej dzierżawy.
- Lock nie chronił zmiany z portalu: chroni zapis stanu, nie zasób.

**Decyzja o 3 vs 10:**

| Sytuacja | Co zrobić | Co się zmienia |
|---|---|---|
| 3 było świadomą decyzją incydentu | zaktualizować kod do 3, przejrzeć nowy plan, apply | kod i state doganiają rzeczywistość; zasób bez zmian |
| 3 było improwizacją | przywrócić 10 po akceptacji właściciela incydentu | zasób wraca do konfiguracji |
| nie wiadomo, czy 3 jest potrzebne | `plan -refresh-only`, potem decyzja z właścicielem | state przyjmuje rzeczywistość, zasób bez zmian |

**Proces na przyszłość:**

- Tylko pipeline zapisuje produkcję; portal jako break-glass ze zgłoszeniem.
- Zmianę z portalu wpisać do osi incydentu; nie zostawiać rozjazdu kod / state / zasób.
- Alert na zmiany poza Terraformem; plan i apply blisko siebie; po approvalu świeży plan.
- `-lock-timeout` dla kontencji w CI; nie naprawia zmian w portalu.
- Przy prawdziwym błędzie locka: sprawdzić właściciela i Activity Log, potem przerwać dzierżawę.

## Pytania kontrolne

1. **Czym różni się lock od `Saved plan is stale`?**
   Lock serializuje zapis w jednym stanie. Stale plan znaczy, że stan zmienił się po wygenerowaniu planu. To nie błąd blokady; `force-unlock` nic nie da, trzeba przeplanować.

2. **Kiedy wybrać `plan -refresh-only`?**
   Gdy zmiana poza Terraformem była świadoma i chcemy przyjąć ją do state bez zmiany zasobu. Nie wtedy, gdy chcemy przywrócić konfigurację. Po refresh-only nadal decydujemy o wartości w kodzie.

3. **Dlaczego moduł nie może tworzyć namespace?**
   Bo namespace ma jednego właściciela (platformę). Dwa stany na tym samym obiekcie łamią mapowanie i kończą się ostatnim zapisem; moduł bierze `namespace_id` jako wejście.

## Kontrola czasu

- Cięcie w kolejności: (a) slajd ewolucji do dwóch zdań, (b) codebox backendu, (c) zdanie o pliku `-out`.
- Nie skracaj: zdania przyczyny na otwarciu, powrotu tabeli po podziale, różnicy lock / stale plan, trzech pytań przypadku.
- Jeśli przypadek się przeciąga: zostaw pytania 1–2, pytanie o 3 przenieś do dyskusji po zajęciach.

## Źródła i ustalenia

Sprawdzone 07.12.2026.

- [Terraform — Purpose of state](https://developer.hashicorp.com/terraform/language/state/purpose): jeden obiekt → jedno resource instance.
- [Terraform — State locking](https://developer.hashicorp.com/terraform/language/state/locking): lock automatyczny; `force-unlock` tylko dla osieroconej blokady.
- [Terraform — plan](https://developer.hashicorp.com/terraform/cli/commands/plan): `-out`, tryby planowania, `-refresh-only`.
- [Terraform — apply](https://developer.hashicorp.com/terraform/cli/commands/apply): zapisany plan.
- [Terraform — Manage sensitive data](https://developer.hashicorp.com/terraform/language/manage-sensitive-data): `sensitive`, `ephemeral`, `write-only`.
- [Terraform — azurerm backend](https://developer.hashicorp.com/terraform/language/backend/azurerm): Blob Storage, dzierżawa, `use_azuread_auth`.
- [Terraform — Creating modules](https://developer.hashicorp.com/terraform/language/modules/develop): wejścia, wyjścia, wersja.
- [Terraform — Workspaces](https://developer.hashicorp.com/terraform/language/state/workspaces): nie do dekompozycji i rozdziału poświadczeń.
- [Microsoft — Blob versioning](https://learn.microsoft.com/en-us/azure/storage/blobs/versioning-overview): wersja przy zapisie; promowanie poprzedniej.
- `Saved plan is stale`: `backend/local/backend_local.go`; dokumentacja CLI nie opisuje — [issue #2827](https://github.com/hashicorp/web-unified-docs/issues/2827).
- [AzureRM — Service Bus queue](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/servicebus_queue).
