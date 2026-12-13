# Plan redakcyjny — ZSR 09 „Infrastructure as Code: deklaracja, plan i stan"

> **Uwaga (13.12.2026):** wersja wdrożona powstała według [PLAN-zsr-w09-narracja.md](PLAN-zsr-w09-narracja.md). Ten dokument opisuje poprzednią wersję (19 slajdów) i zostaje jako zapis decyzji z 06.12.2026.

Dokument decyzyjny dla przepisania `zsr-w09.typ` i `notes/zsr-w09.md`. Zapisuje, **co** ma być na slajdach, **dlaczego** i **czym różni się od wersji z 26.09.2026**. Nie jest slajdami dla studentów.

## 1. Umiejscowienie w kursie

**Uwaga po decyzji prowadzącego (06.12.2026):** lektury obowiązkowe na W10 nie zadajemy. Pytanie otwierające W09 nadal dotyczy odpowiedzi na problem W08 — jest to część narracji kursu, a nie obowiązkowe przygotowanie czytelnicze.

W09 jest dziewiątym spotkaniem i pierwszym, w którym infrastruktura przestaje być czynnością, a staje się artefaktem. Odpowiada na pytanie otwarte na końcu W08: „co odtworzy kolejkę orders po awarii środowiska i skąd będziesz wiedział, że wyszła identyczna jak przed awarią?". Odpowiedź W09: **nic, dopóki kolejka nie ma deklaracji i stanu, które można porównać**. W08 pokazał, gdzie usługa działa i kto za co odpowiada; W09 pokazuje, jak tę granicę zapisać, przejrzeć i odtworzyć. Otwiera blok narzędziowy zamknięty w W10 (moduły, podział stanu, backend, blokady, dryf, sekrety).

**Wejście (co już wiedzą):**

| Wykład | Co wnosi do W09 |
|---|---|
| W01 | system zamówień (`orders-api`, `orders-worker`, kolejka `orders`, baza); mała zmiana i idempotencja jako pojęcia |
| W02–W04 | obiekt deklarowany w YAML i rekonsylowany przez kontroler — analogia do planu i stanu, ale w klastrze |
| W05 | metryki DLQ i głębokość kolejki — język, w którym oceniamy skutek zmiany |
| W06 | stan oczekiwany w Git i promocja artefaktu; plan to kolejny przedmiot przeglądu |
| W07 | tożsamość i granice uprawnień — dlaczego rozszerzenie zakresu roli jest zmianą |
| W08 | region, strefa, control plane i data plane; **jawne pytanie otwierające o odtworzenie kolejki** |

**Wyjście (co odraczamy świadomie):**

| Temat | Gdzie należy |
|---|---|
| Moduły, podział stanu, zdalny backend, blokady, dryf, sekrety w stanie | W10 |
| Pipeline IaC w CI, polityki jako bramka, środowiska i promocja | W06 (mechanizm) + W10 (organizacja) |
| Ansible jako narzędzie konfiguracji | laboratorium 1; w W10 tylko różnica odpowiedzialności |
| Koszt zasobów tworzonych przez IaC | W13 |
| Odtworzenie danych i RTO/RPO | W12 |

## 2. Kontrakt dydaktyczny

- **Budżet bazowy:** 5 min problem + 1 min agenda + 30 min pojęcia i mechanizmy + 3 min warianty chmurowe + 3 min przypadek + 3 min podsumowanie i dokumentacja = 45 min (szczegóły w sekcji 6).
- **Otwarcie:** ciąg dalszy incydentu z W08 — środowisko odtworzone w drugim regionie, kolejka utworzona ręcznie z runbooka, audyt znajduje trzy różnice.
- **Ostatni slajd merytoryczny:** wnioski + pytanie sprawdzające.
- **Przykład przewodni:** system zamówień, ten sam co w W01–W08. Żadnego drugiego przykładu.
- **Decyzja:** przegląd planu z czterema zmianami — które zatwierdzić, które wymagają migracji, które odrzucić; kryterium stanowią wiadomości i zakres roli.
- **Kontekst chmurowy:** dwie decyzje, których nie ma w Terraformie — **czym jest plan dostawcy** (ARM what-if ≠ plan) i **kto wykonuje apply** (tożsamość federacyjna zamiast komputera inżyniera). Wchodzą w budżet.
- **Emoji:** wyłącznie `#cloud` z modułu `emoji`. Zero surowych znaków Unicode.
- **Źródła:** dokumentacja pierwotna Terraform i Microsoft przy każdym twierdzeniu zależnym od wersji, z datą sprawdzenia.

## 3. Zmiany względem wersji z 26.09.2026

### Korekta z 06.12.2026 — lektura obowiązkowa usunięta

Na prośbę prowadzącego W09 nie zadaje lektury obowiązkowej ani pytania przygotowawczego na W10. Ostatni slajd zawiera bibliografię i opcjonalne dalsze lektury.

### Przegląd dydaktyczny z 06.12.2026 — tytuły i tok opowieści

Wiele tytułów brzmiało jak zgrabne, lecz ogólnikowe hasła redakcyjne. Zastępujemy je nazwami czynności i skutków z konkretnego przykładu. Tok wykładu ma być opowiadany jako jedna historia: kolejka odtworzona z błędnymi wartościami → deklaracja → porównanie przez core → operacje providera → plan → decyzja o migracji wiadomości.

W notatkach dodano proponowaną mowę prowadzącego i ocenę wykonalności. Wykład ma 19 slajdów; gęste mechanizmy mieszczą się między 11. a 21. minutą, a przypadek ma 3 minuty. To wymaga próby ustnej. Plan zawiera proste cięcia (ewolucja i lista typów what-if), ale nie skraca kluczowej decyzji.


Obecny `zsr-w09.typ` (14 stron) jest poprawny technicznie, ale jest **katalogiem składni Terraform** — brakuje w nim problemu, decyzji i wniosków:

| # | Problem w wersji obecnej | Korekta w nowej wersji |
|---|---|---|
| 1 | Pierwszy slajd to tabela „Konfiguracja / state / API" — brak problemu, brak odpowiedzi na pytanie z W08 | Slajd problemu: odtworzenie po awarii strefy, trzy różnice w kolejce, tabela atrybutów i skutków |
| 2 | Brak „Plan wykładu" | Agenda, 7 punktów, w tym `#cloud` |
| 3 | Brak definicji IaC — student dostaje narzędzie bez pojęcia | `#defblock` definicji (Kief Morris, rozdz. 1) + tabela „skrypt vs deklaracja" jako pierwszy wariant |
| 4 | Brak odsłony „kontekst/ewolucja" | Slajd „Plan jest kolejnym etapem ewolucji" — tabela ręcznie → skrypt → deklaracja → plan w przeglądzie (bez wymyślonych dat) |
| 5 | Slajdy `terraform init`, `fmt`, `validate`, `plan -out`, `show` to lista poleceń bez decyzji | Polecenia w jednym `#codebox` z komentarzem, co każde rozstrzyga; akcent na `plan -out` + `show` jako przedmiot przeglądu |
| 6 | „Plan: zmiana właściwości" i „Zmiana nazwy" to dwa osobne, wąskie przypadki | Jeden slajd „Znaki planu pokazują, co stanie się z zasobem" z czterema znakami (`+`, `~`, `-/+`, `-`); podsumowanie liczy `replace` jako `add + destroy` |
| 7 | Brak slajdu o danych, których plan nie widzi | Nowy slajd: `name` wymusza zastąpienie; wiadomości w kolejce nie są w stanie — 4 200 wiadomości i 6 konsumentów poza planem |
| 8 | Tytuły brzmią jak hasła redakcyjne („Plan jest kolejnym etapem ewolucji", „Trzy źródła informacji, jedna decyzja", „Stan wiąże adres z obiektem") | Zmiana na opis sytuacji albo czynności: „Plan pozwala przejrzeć zmianę przed wykonaniem", „Core porównuje konfigurację, stan i odczyt API", „Stan przypisuje adres Terraform do zasobu" |
| 9 | `#cloud` tylko jako dwa wąskie przykłady (rola, częściowy apply) | Dwie decyzje chmurowe: what-if ≠ plan oraz tożsamość federacyjna jako wykonawca apply; częściowy apply zostaje jako mechanizm na slajdzie ogólnym |
| 10 | Brak wniosków i pytania sprawdzającego | Slajd „Co zapamiętać przed następną zmianą" oraz zwykła dokumentacja do dalszej lektury; bez zadania lektury na W10 |
| 11 | Przypadek porównuje dwa warianty zmiany nazwy — za mało danych, zero liczb | Cztery zmiany w jednym planie, dane: 4 200 wiadomości, 1,8% przekracza 5 prób, 6 konsumentów, okno 22:00 |
| 12 | Notatki: przebieg 0–45 bez odpowiedzi do decyzji, bez pytań kontrolnych, bez ustaleń | Przebudowane: ciągły przebieg 0–45, rozwiązanie przypadku z rachunkiem, 3 pytania kontrolne, ustalenia z datą 01.12.2026 |

### Korekta stylu — 01.12.2026: koniec rytmu „X, nie Y"

Prowadzący zgłosił, że powtarzalna figura „X, nie Y" brzmi jak szablon. Dotyczyło to trzech tytułów („Stan to mapa, nie kopia", „moved przenosi adres, nie dane", „What-if jest prognozą, nie planem", „Apply wykonuje tożsamość, nie laptop") oraz kilku puent w treści („ograniczenie, nie wybór wersji", „artefakty, nie pliki do repozytorium", „dane, nie liczba linii planu").

Korekta: tytuły mówią teraz, co się dzieje, bez przeciwstawienia — „Stan wiąże adres z obiektem", „Adres można zmienić bez odtwarzania", „What-if odpowiada na inne pytanie", „Apply wykonuje tożsamość federacyjna". Puenty w treści przeredagowano na zdania twierdzące („`~> 4.0` wyznacza zakres wersji…", „O koszcie zmiany decydują dane poza planem."). Zwykłe przeczenia techniczne, które niosą informację („kolejność w pliku nic nie znaczy", „apply z pliku nie planuje ponownie"), zostały — zakaz dotyczy figury retorycznej, nie każdego „nie".

Reguła dopisana do skilla `lecture-slides` (sekcja „Tytuły slajdów" i checklista anty-wzorców), żeby nie wróciła w kolejnych wykładach. W przeglądzie z 06.12.2026 tytuły ponownie uproszczono — patrz sekcja „Przegląd dydaktyczny z 06.12.2026".

### Uzupełnienie — 06.12.2026: architektura core i provider

Prowadzący opowiada, że Terraform „nic nie wie": zarządza stanem i grafem, a pracę wykonują providery, które dla każdego typu zasobu implementują zestaw operacji. W wykładzie brakowało slajdu, który to pokazuje, więc po slajdzie o grafie zależności doszedł slajd 8 „Provider wykonuje operacje wywołane przez core" (pierwotnie „Core porównuje stan, provider tworzy zasób"):

- `#flow` Terraform core (graf i plan) → provider (operacje CRUD) → API dostawcy;
- tabela czterech operacji (Create, Read, Update, Delete) z kolumną „kiedy core ją zleca", powiązaną ze znakami planu;
- dwie tezy: core nie wie, jak utworzyć kolejkę — porównuje konfigurację ze stanem i planuje; schemat zasobu i wywołania API są w providerze, stąd jego osobny cykl wersji i ryzyko zmiany planu po aktualizacji.

Źródło: Terraform — *How Terraform works with plugins* (podział core/plugins; obowiązki core: konfiguracja, stan, graf, wykonanie planu, RPC; obowiązki providera: uwierzytelnienie, zasoby i data sources). Slajd wydłuża wykład do 19 stron; budżet przebudowano w sekcjach 5–6, a szczegóły operacji Read opisano w notatkach.

## 4. Ustalenia z dokumentacji — sprawdzone 01.12.2026 i 06.12.2026

### Terraform Core i provider

Terraform Core odczytuje i interpoluje konfigurację, zarządza stanem, buduje graf, wykonuje plan i komunikuje się z pluginami przez RPC. Provider działa jako plugin; odpowiada za uwierzytelnienie oraz implementację zasobów i data sources dla konkretnego API. Dokumentacja SDKv2 opisuje cykl zasobu operacjami create, read, update, delete. To weryfikuje główną analogię prowadzącego, ale ogranicza skrót „Terraform nic nie wie”: core zna deklarację, stan, zależności i plan, nie specyfikę każdego zasobu. Slajd pokazuje granicę odpowiedzialności, bez omawiania protokołu RPC.

Źródło: [How Terraform works with plugins](https://developer.hashicorp.com/terraform/plugin/how-terraform-works) oraz [SDKv2 Resources](https://developer.hashicorp.com/terraform/plugin/sdkv2/resources).


| # | Ustalenie | Wpływ na wykład |
|---|---|---|
| 1 | Terraform — *Purpose of state*: stan pełni trzy funkcje — mapowanie konfiguracji na obiekty zdalne, metadane (m.in. zależności potrzebne przy usuwaniu) i cache atrybutów dla wydajności; bez stanu trzeba by przenieść tę złożoność w inne miejsce | Slajd „Stan przypisuje adres Terraform do zasobu": trzy funkcje w jednym zdaniu każda, morał o utracie stanu |
| 2 | Terraform — `plan`: `-out=FILE` zapisuje plan; zapisane plany traktować jako „potentially-sensitive artifacts" — mogą zawierać wartości wrażliwe mimo zamaskowania w terminalu | Wiersz w tabeli „trzy źródła" i pułapka na slajdzie stanu: plan w repozytorium lub w artefacts CI |
| 3 | Terraform — `apply`: „Terraform does not automatically roll back a partially-completed apply"; po błędzie stan zdalny może być częściowo zmieniony, stan pliku zostaje zaktualizowany o wykonane zmiany | Slajd „Po błędzie apply część zmian może już działać" — cytat i procedura: popraw, nowy plan, apply |
| 4 | Terraform — `plan -detailed-exitcode`: 0 = brak różnic, 1 = błąd, 2 = różnice obecne | Notatki (bramka w pipeline); na slajdzie tylko wzmianka, że plan jest sygnałem dla CI |
| 5 | Terraform — `moved`: `from`/`to`, Terraform sprawdza stan pod starym adresem, przenosi obiekt pod nowy i planuje bez niszczenia; `validate` sprawdza składnię i spójność konfiguracji, nie usługi zdalne ani stan | Slajd „Blok moved zmienia adres zasobu w state" + rozróżnienie `validate` vs `plan` |
| 6 | AzureRM — `azurerm_servicebus_queue`: zmiana `name` oraz `namespace_id` „forces a new resource to be created"; `max_delivery_count` steruje momentem automatycznego przeniesienia do DLQ, domyślnie 10 | Slajd zastąpienia i przypadek: zmiana `name` tworzy nową kolejkę |
| 7 | Microsoft — what-if: przewiduje zmiany i nie modyfikuje istniejących zasobów; typy zmian Create/Modify/Delete/NoChange/Deploy/Ignore; `Delete` tylko w trybie complete; `reference()` zgłasza zmianę, bo wartość jest nierozstrzygnięta; uprawnienia takie jak do wdrożenia | Slajd `#cloud`: ARM what-if pokazuje przewidywane zmiany, w tym ograniczenie `reference()` |
| 8 | Microsoft — logowanie z GitHub Actions przez OIDC: federacyjne poświadczenie tożsamości na aplikacji Entra (lub tożsamości zarządzanej) ufa tokenom GitHub Actions; workflow potrzebuje `id-token: write`, a konfiguracja używa `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID` bez przechowywanego sekretu | Slajd `#cloud` o wykonawcy apply; wniosek: tożsamość zamiast sekretu, ślad w logu aktywności |
| 9 | Kief Morris, *Infrastructure as Code*, 3. wyd. — spis treści: cz. I rozdz. „What Is Infrastructure as Code?", cz. II m.in. „Designing Deployable Infrastructure Stacks", „Designing Infrastructure Code Libraries", cz. III „Changing Existing Infrastructure" | Definicja na slajdzie 4; książka w bibliografii jako opcjonalna lektura uzupełniająca (bez zadawania przed W10) |
| 10 | Terraform — *How Terraform works with plugins*: Terraform dzieli się na core i pluginy; core odpowiada za odczyt i interpolację konfiguracji, zarządzanie stanem, budowę grafu zasobów, wykonanie planu i komunikację z pluginami po RPC; pluginy działają jako osobne procesy, a provider odpowiada za inicjalizację bibliotek API, uwierzytelnienie, definicję zasobów i data sources oraz funkcje. SDKv2: zasób definiuje operacje create, read, update i delete mapowane na cykl życia Terraform | Slajd 8: `#flow` core → provider → API, tabela CRUD z kolumną „kiedy core ją zleca”, teza o osobnym cyklu wersji providera |

## 5. Szkielet slajdów

Tytuły mają opisywać konkretny krok tej historii; unikamy haseł-redakcyjnych.

| # | Slajd | Min | Rola | Treść i źródło |
|---|---|---|---|---|
| 1 | *(tytuł)* | — | — | „Infrastructure as Code"; podtytuł: „Deklaracja, plan i stan — jak odtworzyć kolejkę identycznie" |
| 2 | Po odtworzeniu kolejka ma inne ustawienia | 0–5 | Problem | `#alertblock` Sygnał: środowisko po awarii strefy odtworzone w drugim regionie, kolejka z runbooka ręcznie; tabela atrybut / przed / po / skutek (3 wiersze); `#cols` „Co wiemy" / „Czego jeszcze nie wiemy" |
| 3 | Plan wykładu | 5–6 | Agenda | 7 punktów, w tym `#cloud` |
| 4 | Zapisujemy stan docelowy zamiast listy kroków | 6–9 | Pojęcie | `#defblock` definicja (Morris, rozdz. 1); tabela skrypt vs deklaracja; `#src` Morris |
| 5 | Plan pozwala przejrzeć zmianę przed wykonaniem | 9–11 | Kontekst | Tabela sygnał → rozwiązanie → co zostaje zespołowi (ręcznie / skrypt / deklaracja / plan w przeglądzie); bez dat |
| 6 | Core porównuje konfigurację, stan i odczyt API | 11–14 | Mechanizm | Tabela konfiguracja / stan / odczyt API; `#flow` konfiguracja + stan + odczyt → plan → apply; `#src` state purpose |
| 7 | Odwołania do zasobów tworzą graf zależności | 14–16 | Mechanizm | `#flow` grupa → namespace → kolejka → rola; odwołanie tworzy zależność, kolejność w pliku nie; równoległość; cykl = błąd |
| 8 | Provider wykonuje operacje wywołane przez core | 16–18 | Mechanizm | `#flow` core → provider (CRUD) → API dostawcy; tabela operacja / co robi provider / kiedy core ją zleca; teza: core nie wie, jak utworzyć kolejkę — zna konfigurację, stan i graf; `#src` How Terraform works with plugins |
| 9 | Lock przypina wersję providera | 18–21 | Mechanizm | `#codebox` `required_providers` + `~> 4.0`; lock wybiera wersję i hash; `init -upgrade` to zmiana z planem; `#src` dependency lock |
| 10 | Znaki planu pokazują, co stanie się z zasobem | 21–25 | Mechanizm | `#codebox` skrót planu z `+`, `~`, `-/+`, `-` i podsumowaniem; `plan -out` + `show` jako przedmiot przeglądu; `replace` = `add + destroy`; `#src` plan |
| 11 | Zastąpienie kolejki wymaga migracji wiadomości | 25–28 | Implikacja | `name` wymusza nowe zasoby; wiadomości i konfiguracje konsumentów poza planem; `create_before_destroy` nie przenosi wiadomości; `#src` AzureRM queue |
| 12 | Stan przypisuje adres Terraform do zasobu | 28–32 | Mechanizm | `#codebox` adres → zdalne ID; trzy funkcje stanu; utrata mapowania → konflikt tworzenia; import i `moved` odtwarzają mapowanie; plan jako artefakt wrażliwy; `#src` state purpose + plan |
| 13 | Blok moved zmienia adres zasobu w state | 32–34 | Mechanizm | `#codebox` `moved` from/to; brak destroy; właściwości nadal muszą się zgadzać; zdalna nazwa bez zmian; `#src` moved |
| 14 | Po błędzie apply część zmian może już działać | 34–36 | Implikacja | `#flow` kolejka utworzona → rola: błąd → apply przerwany; cytat „does not automatically roll back"; procedura: popraw, nowy plan; `#src` apply |
| 15 | `#cloud` ARM what-if pokazuje przewidywane zmiany | 36–38 | Chmura | Tabela pytanie / `terraform plan` / ARM what-if; typy zmian; `reference()` nierozwiązane → fałszywe „zmieni się"; `#src` MS what-if |
| 16 | `#cloud` GitHub Actions uzyskuje dostęp przez OIDC | 38–39 | Chmura | `#flow` token OIDC → poświadczenie federacyjne → rola → apply; `id-token: write`, brak sekretu; ślad w logu aktywności; `#src` MS OIDC |
| 17 | Przypadek: które linie zatrzymują wdrożenie? | 39–42 | Decyzja | `#defblock` założenia (4 zmiany, 4 200 wiadomości, 1,8% ponad 5 prób, 6 konsumentów, okno 22:00); `#alertblock` Decyzja z trzema pytaniami |
| 18 | Co zapamiętać przed następną zmianą | 42–44 | Domknięcie | 5 wniosków (w tym chmurowy o tożsamości wykonującej apply) + pytanie sprawdzające |
| 19 | Dokumentacja i dalsza lektura | 44–45 | — | Dokumentacja wykorzystana w wykładzie oraz opcjonalne pozycje uzupełniające; bez zadanej lektury na W10 |

Budżet pokrywa ciągły przedział 0–45 minut.

## 6. Rozkład budżetu

Budżet wymaga sprawdzenia próbą ustną; planowane cięcia obejmują krótkie dygresje, nie decyzję operacyjną.

| Blok | Minuty | Zawartość |
|---|---|---|
| Problem | 5 | Slajd 2 i hipotezy studentów (runbook? region? uprawnienia?) |
| Agenda | 1 | Slajd 3 |
| Pojęcia i mechanizmy | 30 | Slajdy 4–14 |
| Warianty chmurowe | 3 | Slajdy 15–16 |
| Przypadek | 3 | Slajd 17 |
| Podsumowanie i dokumentacja | 3 | Slajdy 18–19 |

**Kontrola czasu:** cięcie w kolejności: (a) tabela ewolucji do trzech wierszy, (b) lista poleceń w slajdzie 10 do trzech, (c) omówienie wszystkich typów zmian what-if. Nie skracamy: slajdu 8 (architektura core/provider), slajdu 10 (cztery znaki planu), slajdu 11 (dane poza planem) ani przypadku.

## 7. Rozwiązanie przypadku (tylko do notatek)

- **A — `moved` (etykieta `orders` → `incoming`, zdalna nazwa bez zmian):** zatwierdzić. Sam adres się zmienia; plan nie powinien zawierać `destroy`. Warunek: żadnej innej zmiany właściwości w tej samej porcji.
- **B — `max_delivery_count` 10 → 5:** zmiana w miejscu, odwracalna, ale zmienia zachowanie DLQ: 1,8% z 4 200 wiadomości ≈ 76 wiadomości miesięcznie trafi do DLQ po piątej próbie zamiast dziesiątej. Zatwierdzić **po** dodaniu alertu na przyrost DLQ i po ustaleniu, kto czyta DLQ; nie w tym samym oknie co C.
- **C — `name` `orders` → `orders-v2` (`forces replacement`):** zatrzymać. Plan pokaże `1 to add, 1 to destroy`, ale nie pokaże 4 200 wiadomości w kolejce ani 6 konsumentów do przełączenia. Wymaga migracji: nowa kolejka, podwójna wysyłka, opróżnienie starej, przełączenie konsumentów, usunięcie starej po oknie.
- **D — zakres roli `kolejka` → `namespace`:** odrzucić. To rozszerzenie uprawnień: worker zyska prawo do usuwania innych kolejek. Sprzeczne z W07; poprawka to rola na konkretnej kolejce.

Kryterium porządkujące: **liczba wiadomości i zakres uprawnień.** Plan z jedną linią `-/+` jest groźniejszy niż plan z dziesięcioma `~`.

## 8. Kryteria odbioru

- [x] W09 nie zadaje lektury obowiązkowej ani pytania przygotowawczego na W10; bibliografia wskazuje źródła i opcjonalne dalsze czytanie.
- [x] Tytuły mówią o konkretnych operacjach albo skutkach z przykładu.
- [x] Notatki rozpisują 45-minutowy przebieg i wskazują ryzyko przeciążenia mechanizmami.
- [x] `nix build path:.` kończy się sukcesem; `result/zsr-w09.pdf` istnieje.
- [x] Liczba stron PDF zgodna z deklaracją w README i nie większa niż liczba slajdów.
- [x] Budżet w notatkach pokrywa ciągły przedział 0–45 min i ma odpowiedzi do przypadku.
- [x] Przegląd wszystkich stron (tekstowo `pdftotext`); brak przepełnień potwierdzony liczbą stron równą liczbie slajdów.
- [x] Brak surowych emoji Unicode w `.typ`.
- [x] Każde istotne twierdzenie ma `#src` lub kryterium; linki ze slajdów zwracają HTTP 200.
- [x] Spójność nazw: `orders-api`, `orders-worker`, kolejka `orders`; liczby spójne między slajdami i notatkami (4 200; 1,8%; ≈76; 6 konsumentów).
- [x] Notatki: 3 pytania kontrolne z odpowiedziami i omówienie odpowiedzi na pytanie otwierające z W08.
- [x] README zaktualizowany (wiersz W09 i sekcja o planie).

Sprawdzenie wykonano 06.12.2026 (rewizja: usunięcie lektury obowiązkowej, korekta tytułów, przegląd wykonalności): `nix build path:.` zbudował 15 PDF-ów, `pdfinfo` dał 19 stron przy 19 slajdach (brak kontynuacji), przegląd tekstowy wszystkich stron przez `pdftotext` potwierdził nowe tytuły i brak przepełnień, skan surowych emoji w `.typ` — brak, 13 unikalnych linków ze slajdów zwróciło HTTP 200. Budżet notatek pokrywa ciągły przedział 0–45 minut i zawiera rozwiązanie przypadku. Nie przeprowadzono próby wygłoszenia wykładu.

Nie wykonano próby ustnej; ocena, że 3 minuty przypadku mogą nie wystarczyć, pozostaje do sprawdzenia przed użyciem wykładu.

## 9. Ryzyka

| Ryzyko | Reakcja |
|---|---|
| Wykład zmieni się w kurs Terraform CLI | Oś: plan jako przedmiot decyzji i dane poza planem. Polecenia tylko jako kontekst |
| Slajd o architekturze urośnie w wykład o plugin protocol | Jedna tabela CRUD, jeden `#flow`, dwie tezy; szczegóły protokołu poza wykładem |
| Nakładka z W10 (backend, lock, dryf, sekrety) | W09 mówi o stanie lokalnym i mapowaniu; zdalny backend, blokady i dryf jawnie odesłane do W10 |
| Nakładka z W02–W04 (deklaracja i rekonsyliacja w Kubernetes) | Jedno zdanie analogii na slajdzie 6; nie powtarzamy rekonsyliacji |
| Student zna Terraform z tutoriala i nudzi się | Punkt ciężkości przeniesiony na to, czego tutorial nie pokazuje: dane poza planem, brak transakcji, what-if ≠ plan, podział core/provider |
| Dane przypadku wyglądają jak realny incydent | Oznaczone jako dane dydaktyczne; mechanizm (replace, DLQ, zakres roli) jest z dokumentacji |
| Wersje providera i CLI starzeją się | Na slajdach `~> 4.0` jako przykład zakresu wersji; data sprawdzenia w stopce źródeł |
