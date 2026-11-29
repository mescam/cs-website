# Plan redakcyjny — ZSR 08 „Chmura dla operatora: granica odpowiedzialności, domeny awarii i jednostki kosztu"

Dokument decyzyjny dla przepisania `zsr-w08.typ` i `notes/zsr-w08.md`. Zapisuje, **co** ma być na slajdach, **dlaczego** i **czym różni się od wersji z 26.09.2026**. Nie jest slajdami dla studentów.

## 1. Umiejscowienie w kursie

W08 jest ósmym spotkaniem i pierwszym, które odpowiada na pytanie „gdzie fizycznie działa nasza usługa i kto za co odpowiada". Zamyka blok narzędziowo-mechanistyczny (W02–W07), pokazując, że kontener, klaster, pipeline i podpis są osadzone w infrastrukturze, którą ktoś musi utrzymywać — i że „ktoś" jest zmienną projektową. Otwiera blok infrastrukturalny (W09–W10): wybór modelu usługi i regionu jest pierwszą decyzją, którą IaC będzie potem wersjonować.

**Wejście (co już wiedzą):**

| Wykład | Co wnosi do W08 |
|---|---|
| W01 | system zamówień (`orders-api`, `orders-worker`, kolejka `orders`, baza); usługa zarządzana a odpowiedzialność zespołu (intuicja) |
| W03/W04 | Deployment, skalowanie, sondy — operator zna koszt utrzymania Poda |
| W05 | metryki, sygnały z całego przepływu — język, w którym opisujemy incydent strefy |
| W06 | stan oczekiwany w Git, promocja digestem — usługi chmurowe będą kolejnym „stanem oczekiwanym" |
| W07 | tożsamości, rola, granice zaufania; przypadek obcego buildera — W08 rozpoczyna się od domknięcia jego morału |

**Wyjście (co odraczamy świadomie):**

| Temat | Gdzie należy |
|---|---|
| SLA usług i umowna dostępność, error budget | W11 |
| RTO/RPO, backup, PITR, procedury odtworzenia | W12 |
| FinOps, koszty złożoności, tagowanie | W13 |
| Compliance, lokalizacja danych jako wymóg prawny (ISO/IEC 27001) | W14 |
| IaC: deklaracja, plan, state, drift | W09–W10 |
| Migration do chmury (strategie 6R itp.) | poza kursem ZSR (PSR: chmury i modele usług) |

## 2. Kontrakt dydaktyczny

- **Budżet bazowy:** 5 min problem + 21 min pojęcia i mechanizmy (w tym rys historyczny) + 5 min koszty + 2 min warianty chmurowe + 5 min przypadek + 3 min wnioski i lektura = 45 min (szczegóły w sekcji 5).
- **Otwarcie:** incydent z życia usługi — „dwie instancje API, awaria jednej strefy, usługa stoi".
- **Ostatni slajd merytoryczny:** wnioski + pytanie sprawdzające.
- **Przykład przewodni:** system zamówień. Bez drugiego przykładu.
- **Co najmniej jedna decyzja** do podjęcia na podstawie danych (przypadek: tańsza instancja czy mniej transferu).
- **Kontekst chmurowy:** W08 jest z natury wykładem o chmurze; wątkiem `#cloud` jest **wybór formy uruchomienia workera** (VM / AKS / Container Apps) i **wybór regionu** — decyzje, które w W01–W07 były ukryte, a tu stają się jawne.
- **Emoji:** wyłącznie `#emoji.cloud` (`#cloud`). Zero surowych znaków Unicode.
- **Źródła:** dokumentacja pierwotna przy każdym twierdzeniu zależnym od wersji; ceny i progi z cennika z datą sprawdzenia.

## 3. Zmiany względem wersji z 26.09.2026

Obecny `zsr-w08.typ` (13 stron) jest poprawny merytorycznie, ale:

| # | Problem w wersji obecnej | Korekta w nowej wersji |
|---|---|---|
| 1 | Pierwszy slajd merytoryczny to tabela „IaaS, PaaS i SaaS" — brak problemu | Slajd problemu: incydent strefy, obie instancje `orders-api` w jednym miejscu awarii; tabela pomiarów + „Co wiemy / Czego jeszcze nie wiemy" |
| 2 | Brak „Plan wykładu" | Agenda, 7 punktów, w tym `#cloud` |
| 3 | Brak definicji chmury jako takiej — modele usług bez fundamentu | Nowy slajd: definicja NIST SP 800-145 + tabela pięciu cech (obietnica × skutek operacyjny) |
| 4 | Brak odsłony „kontekst/ewolucja" (rys historyczny) | Nowy slajd: tabela „sygnał → rozwiązanie → co przeniósł na zespół" + kamienie milowe (EC2 2006, App Engine 2008, Lambda 2014, Kubernetes 1.0 2015, AKS GA 2018) |
| 5 | „Region i strefy dostępności" nie rozróżnia trybów rozmieszczenia | Slajd o trzech trybach z dokumentacji: zonal / zone-redundant / nonzonal — kto rozmieszcza, kto robi failover, co się dzieje przy awarii strefy |
| 6 | „Control plane i data plane" bez `#src` i bez konsekwencji | `#src` Azure Resource Manager; tezy: data plane bywa dostępny przy niedziałającym control plane; lock nie chroni danych przed zapytaniem |
| 7 | „Model kosztów: jednostka × ilość" bez planów zakupu i bez progu egress | exblock „plany zakupu" (pay-as-you-go / rezerwacja / spot) + fakt z cennika: pierwsze 100 GB egressu internetowego miesięcznie bezpłatnie |
| 8 | Tytuły rzeczownikowe („Tożsamość i sieć", „Rozmieszczenie zależności") | Tytuły-twierdzenia: „O dostępie decyduje tożsamość", „Odporność ogranicza najsłabsza zależność" |
| 9 | Brak slajdu „Kluczowe wnioski" i pytania sprawdzającego | Dodany, z wnioskiem chmurowym |
| 10 | Brak lektury obowiązkowej na W09 i pytania otwierającego | Kief Morris, _Infrastructure as Code_, 3. wyd., rozdz. 1 + pytanie o źródło prawdy i odtwarzanie kolejki |
| 11 | Slajd „Tożsamość i sieć" z NIST 800-207 bez powiązania z resztą | Wpleciona w sekwencję „płaszczyzny → tożsamość" jako granica dostępu do obu płaszczyzn |
| 12 | Notatki bez pytań kontrolnych i bez ustaleń z dokumentacji | Przebudowane: przebieg 0–45 ciągły, 3 pytania kontrolne, ustalenia z datą 29.11.2026 |

### Korekty po przeglądzie wstępnym — 29.11.2026

| # | Uwaga z przeglądu | Korekta |
|---|---|---|
| 13 | Pierwszy slajd problemu nie miał kontekstu — nie wiadomo, skąd incydent i na czym działa usługa | Blok `#alertblock[Sygnał]` z kontekstem: migracja z serwerowni na VM trzy tygodnie wcześniej (spina z rys historycznym), moment awarii (czwartek 21:05), informacja co działa; tabela pomiarów zredukowana do dwóch wierszy |
| 14 | Długie tytuły łamały się na dwie linie w nagłówku („…awarię strefy", „…decyzję o danych") | Wszystkie tytuły skrócone do jednolinijkowych (≤ ok. 44 znaków); „trzy tryby", warianty workera i liczby zostały w treści slajdów, nie w tytułach |
| 15 | Rytm przeciwstawienia „X, nie Y" („umowa o dostęp, nie miejsce", „pracę, nie decyzje") brzmiał sztucznie, jak generyczny wzorzec | Przeredagowano na naturalne sformułowania: „Chmura to umowa o dostęp na żądanie", „Usługa przejmuje mechanizm, decyzja zostaje", „O dostępie decyduje tożsamość", „Region wybiera się pod wymagania", wniosek chmurowy jako „przejmuje pracę operacyjną; decyzje… zostają przy zespole"; zwykłe przeczenia i „nie tylko" pozostają |

### Research z wyszukiwaniem internetowym — 29.11.2026

Po uruchomieniu `web_search`/`web_fetch` (provider Exa) zweryfikowano twierdzenia zależne od wersji. Ustalenia i wpływ:

| # | Ustalenie | Wpływ na wykład |
|---|---|---|
| 1 | NIST SP 800-145 (wrzesień 2011, Mell i Grance): definicja chmury to model „dostępu sieciowego na żądanie do współdzielonej puli konfigurowalnych zasobów, szybko udostępnianych i zwalnianych przy minimalnym wysiłku zarządzania"; pięć cech: on-demand self-service, broad network access, resource pooling, rapid elasticity, measured service | Slajd definicji: parafraza w `#defblock`, tabela pięciu cech jako obietnica × skutek |
| 2 | Microsoft — Shared responsibility (aktualizacja 24.08.2026): dane, konfiguracje i tożsamości są zawsze po stronie klienta; OS — klient w IaaS, Microsoft w PaaS/SaaS; fizyka — zawsze Microsoft; „zawsze zatrzymujesz": dane, punkty końcowe, konta, zarządzanie dostępem | Slajd „linia odpowiedzialności": tabela modeli + `#defblock` „zawsze twoje"; slajd bazy VM/PaaS dostaje twarde źródło |
| 3 | Azure — Availability zones (aktualizacja 26.11.2026): trzy tryby — zonal (klient wskazuje strefę, sam zarządza replikacją i failoverem), zone-redundant (usługa dystrybuje ≥2 strefy, Microsoft zarządza przełączeniem), nonzonal/regional (Azure rozmieszcza dowolnie; może trafić do strefy objętej awarią); wsparcie zależy od usługi, regionu i SKU — „nie zakładaj, że wszystkie tiery wspierają"; AZ nie chroni przed awarią całego regionu; Poland Central ma 3 strefy; RTT między strefami < 2 ms; transfer między strefami w regionie bezpłatny | Problem incydentu (VM nonzonal w jednej strefie) + nowy slajd trybów; przypis do W12 przy awarii regionu |
| 4 | Azure Resource Manager — Control plane and data plane (control plane = zarządzanie zasobami przez `management.azure.com`, RBAC/Policy/Locks/Activity Log; data plane = używanie instancji przez jej endpoint); wprost: data plane bywa dostępny mimo niedostępności control plane; lock na bazie nie chroni danych usuniętych zapytaniem | Slajd płaszczyzn: `#src` ARM i dwie tezy zamiast samych przykładów |
| 5 | Azure — Bandwidth pricing (X 2026): egress internetowy z Europy — pierwsze 100 GB/mies. bezpłatnie, kolejne 0,087 USD/GB (do 10 TB); transfer przychodzący bezpłatny; transfer między usługami w tym samym regionie i między strefami bez opłat; między regionami Europy 0,02 USD/GB | Fakt o progu i kierunkach na slajdzie kosztów (z datą); rachunek dydaktyczny pozostaje na stawkach umownych z wyraźnym zastrzeżeniem |
| 6 | Azure Reservations: rabat do 72% od pay-as-you-go przy zobowiązaniu 1 lub 3 lata; rezerwacja pokrywa koszty compute VM, nie magazynu ani sieci; „use-it-or-lose-it" (niewykorzystane godziny przepadają); brak rezerwacji dla Spot | exblock „plany zakupu"; pytanie sprawdzające o fakturę, której rezerwacja nie obniży |
| 7 | Azure Spot VM (aktualizacja 6.11.2026): brak SLA, brak gwarancji HA; wywłaszczenie z 30-sekundową zapowiedzią; polityka Deallocate lub Delete; `max price = -1` — brak wywłaszczenia cenowego, cena = min(spot, standard) | Trzeci wiersz exblocku „plany zakupu" — bez procentu oszczędności (dokumentacja go nie podaje) |
| 8 | Historia (źródła pierwotne, blogi dostawców): EC2 beta 25.08.2006 („pay just 10 cents per clock hour", Xen; diagnoza ery przedchmurowej: „za duży plan — sprzęt leży; za mały — site too busy"); App Engine 7.04.2008 („we run web applications… not a VM provider… you hand it off to us and we serve it"); Lambda 13.11.2014 (płacisz za obsłużone żądania i czas obliczeń); Kubernetes 1.0 — 21.07.2015, razem z powstaniem CNCF; AKS GA 13.06.2018 (bezpłatny control plane) | Slajd ewolucji: tabela sygnał→rozwiązanie→koszt + `#exblock` kamieni milowych; diagnoza „sprzęt leży / site too busy" jako cytat otwierający ewolucję |
| 9 | Azure Container Apps (aktualizacja 7.07.2026): platforma serverless dla kontenerów; przypadki: API, przetwarzanie w tle, zdarzeniowe, mikrousługi; skalowanie po KEDA (HTTP, zdarzenia, CPU/mem), większość aplikacji skala do zera (nie te na CPU/mem); jobs; Dapr | Slajd `#cloud` o formie workera: konkrety o skalowaniu do zera zamiast ogólnika |
| 10 | Kief Morris, _Infrastructure as Code_, wyd. 3 (O'Reilly; rozdz. 1 nadal „What Is Infrastructure as Code?") — strona książki infrastructure-as-code.com HTTP 200; oreilly.com odrzuca automatyczne żądania (403, ochrona przed botami) | Lektura obowiązkowa na W09 wskazuje 3. wydanie i linkuje stronę książki zamiast platformy O'Reilly |
| 11 | Model zakupu „stała vs zmienna" w wersji obecnej sugeruje, że transfer jest „niestały" — cennik potwierdza progi i trasy, ale nie zmienia zasady: koszt jest funkcją jednostek, nie „stałej opłaty" | Slajd kosztów: jednostka × ilość × stawka planu; „stały" tylko przy danych założeniach |

Cennik i progi (poz. 5) są zmienne — przed kolejnym semestrem sprawdzić ponownie; zapisane w notatkach W08 z datą.

## 4. Szkielet slajdów

| # | Slajd | Min | Rola | Treść i źródło |
|---|---|---|---|---|
| 1 | *(tytuł)* | — | — | „Chmura dla operatora"; podtytuł: „Granice odpowiedzialności, domeny awarii i jednostki kosztu" |
| 2 | Dwie instancje nie są redundancją strefową | 0–5 | Problem | `#alertblock` Sygnał: migracja z serwerowni na VM 3 tygodnie wcześniej, czwartek 21:05, awaria jednej strefy, kolejka i baza działają; tabela pomiarów 21:04/21:14 (żądania 2 100/min → 0, instancje 2/2 → 0/2); `#cols` „Co wiemy" / „Czego jeszcze nie wiemy" |
| 3 | Plan wykładu | 5–7 | Agenda | 7 punktów, w tym `#cloud` |
| 4 | Chmura to umowa o dostęp na żądanie | 7–10 | Pojęcie | `#defblock` definicja NIST; tabela pięciu cech × obietnica × skutek operacyjny; `#src` NIST |
| 5 | Model usługi przesuwa granicę odpowiedzialności | 10–13 | Pojęcie | Tabela IaaS/PaaS/SaaS; `#defblock` „zawsze twoje" (dane, konta, konfiguracja, dostęp); `#src` NIST + MS |
| 6 | Usługa przejmuje mechanizm, decyzja zostaje | 13–15 | Mechanizm | Tabela: ta sama baza na VM i jako usługa; `#src` MS Shared responsibility |
| 7 | Każde uproszczenie przenosi pracę wyżej | 15–18 | Kontekst | Tabela sygnał → rozwiązanie → co zostaje zespołowi; `#exblock` kamienie milowe 2006–2018; `#src` blogi dostawców |
| 8 | Strefa to domena awarii | 18–22 | Mechanizm | `#defblock` definicja strefy; `#flow` trzech stref; tabela zonal / zone-redundant / nonzonal; pułapka SKU; AZ ≠ ochrona regionu (W12); `#src` MS AZ |
| 9 | Odporność ogranicza najsłabsza zależność | 22–25 | Mechanizm | Tabela komponent/konfiguracja/pozostałe ryzyko; `#src` MS AZ |
| 10 | Control plane i data plane awaryzują osobno | 25–28 | Mechanizm | Tabela operacji × płaszczyzna × skutek; data plane działa mimo awarii control plane; lock nie chroni danych; `#src` ARM |
| 11 | O dostępie decyduje tożsamość | 28–30 | Pojęcie | `#flow` worker → polityka → kolejka; pytania sieci/tożsamość/uprawnienie; `#src` NIST 800-207 |
| 12 | Koszt składa się z jednostek pomiaru | 30–33 | Mechanizm | Tabela jednostek (h, GB-mies., GB transferu, operacje); `#exblock` plany zakupu (PAYG/rezerwacja/spot); fakt progu 100 GB; `#src` bandwidth + reservations + spot |
| 13 | Rachunek jest tak dobry, jak jego założenia | 33–35 | Umiejętność | Tabela 2×720 h×0,10 + 200 GB + 500 GB; zastrzeżenia; co pokrywa rezerwacja |
| 14 | `#cloud` Gdzie uruchomić workera | 35–37 | Chmura | Tabela wariant × co zarządza zespół × ograniczenie (VM / AKS / Container Apps); Container Apps: skalowanie do zera; `#src` Container Apps |
| 15 | `#cloud` Region wybiera się pod wymagania | 37–38 | Chmura | Tabela warunek → co sprawdzić; przykład Poland Central (3 strefy); RTO/RPO → W12; `#src` MS AZ |
| 16 | Przypadek: tańsza instancja czy mniej transferu? | 38–42 | Decyzja | `#defblock` założenia (190 EUR, A: −20% obliczeń, B: −50% transferu); pytania: co daje większą oszczędność, koszt mniejszej instancji, wynik przy transferze ×10 |
| 17 | Kluczowe wnioski | 42–44 | Domknięcie | 5 wniosków (w tym chmurowy) + pytanie sprawdzające o rezerwację i fakturę |
| 18 | Źródła i lektury | 44–45 | — | 13 pozycji; `#defblock` lektura obowiązkowa (Kief Morris, rozdz. 1) + pytanie otwierające na W09 |

Budżet pokrywa ciągły przedział 0–45 minut.

## 5. Rozkład budżetu

| Blok | Minuty | Zawartość |
|---|---|---|
| Problem | 5 | Slajd 2 i hipotezy studentów (umowa? SKU? rozmieszczenie?) |
| Pojęcia i mechanizmy | 21 | Slajdy 4–11 (definicja, granica, baza, ewolucja, strefy, zależności, płaszczyzny, tożsamość) |
| Koszty | 5 | Slajdy 12–13 (jednostki, plany zakupu, rachunek) |
| Warianty chmurowe | 2 | Slajdy 14–15 (forma workera, region) |
| Przypadek | 5 | Slajd 16 |
| Podsumowanie | 3 | Slajdy 17–18 |

**Kontrola czasu:** cięcie w kolejności: (a) dygresja o historii FaaS po 2014, (b) czytanie wszystkich wierszy tabeli jednostek, (c) przykład spot po pytaniu sprawdzającym. Nie skracamy: slajdu trybów stref (rozstrzyga incydent z otwarcia) ani przypadku.

## 6. Rozwiązanie przypadku (do notatek, nie na slajd)

Koszt bazowy 190 EUR: obliczenia 144, magazyn 16, transfer 30 (stawki umowne). Wariant A (obliczenia −20%): oszczędność 28,80 EUR/mies. Wariant B (transfer −50%): oszczędność 15 EUR/mies. **A daje większą oszczędność** — surprising dla części studentów, bo „transfer" brzmi jak duży składnik, a jest najmniejszy.

Po wzroście transferu dziesięciokrotnie (500 GB → 5 000 GB): transfer = 300 EUR, suma 460 EUR; wtedy B oszczędza 150 EUR i przewyższa A (28,80 EUR). Morał: **udział składników decyduje o wartości optymalizacji** — rachunek, nie intuicja.

Mniejsza instancja (ścieżka A): wymiar p95, CPU, pamięci i zapasu na failover (jedna instancja mniej przy awarii strefy → reszta musi udźwignąć ruch; nawiązanie do incydentu z otwarcia). Oszczędność nie może zjeść odporności: jeśli A oznacza przejście z 2×2 instancje na 2×1, trzecia strefa i rezerwacja są wartymi rozważenia inwestycjami z tej oszczędności.

## 7. Kryteria odbioru

- [x] `nix build path:.` kończy się sukcesem; `result/zsr-w08.pdf` istnieje.
- [x] Liczba stron PDF zgodna z deklaracją w README (18 stron).
- [x] Budżet w notatkach pokrywa ciągły przedział 0–45 min i ma odpowiedzi do przypadku.
- [x] Przegląd wszystkich stron — tekstowo przez `pdftotext` (strona po stronie), bo model redakcji nie ma wejścia obrazowego; brak przepełnień potwierdzony dodatkowo tym, że 18 slajdów daje dokładnie 18 stron (kontynuacje zniknęły po cięciach).
- [x] Brak surowych emoji Unicode w `.typ`; brak przepełnień (25 → 21 → 19 → 18 stron po trzech rundach cięcia: tabela problemu i bullety, tabela cech i tytuł historyczny, komórki tabeli ewolucji).
- [x] Każde istotne twierdzenie ma `#src` lub kryterium; wszystkie linki ze slajdów HTTP 200 (13 przez curl; strona książki Kiefa Morrisa przez wyszukiwarkę — platforma O'Reilly odrzuca żądania automatyczne, dlatego nie jest linkiem głównym).
- [x] Spójność nazw: `orders-api`, `orders-worker`, kolejka `orders`; liczby spójne między slajdami i notatkami (190 = 144 + 16 + 30; oszczędności A 28,80 / B 15).
- [x] Notatki: 3 pytania kontrolne z odpowiedziami; omówienie przejścia z W07 (który nie zadał pytania otwierającego — konwencja nowsza niż ta rewizja).
- [x] README zaktualizowany (wiersz W08: 18 stron + sekcja o planie).

Sprawdzenie wykonano 29.11.2026: kompilacja 15 PDF-ów przez `nix build path:.`, zgodność liczby stron W08 z deklaracją, kontrola braku surowych emoji, ciągłości budżetu 0–45 i pełny odczyt tekstowy wszystkich 18 stron. Przepełnienia wykrywano po liczbie stron względem slajdów i zawartości stron kontynuacji (`pdftotext`), po czym cięto treść do złożenia 18/18. Nie przeprowadzono próby wygłoszenia wykładu — to pozostaje osobnym etapem.

## 8. Ryzyka

| Ryzyko | Reakcja |
|---|---|
| Wykład „o chmurze" zrobi się katalogiem usług Azure | Oś jest jedna: granica odpowiedzialności i jej koszt. Azure ilustruje mechanizmy (kurs używa go na laboratoriach), definicje są z NIST |
| Student już „zna" IaaS/PaaS/SaaS z innych przedmiotów | Nie powtarzamy klasyfikacji — pytamy o to, co **zostaje zespołowi** i co się włącza w incydencie |
| Dwie płaszczyzny + tożsamość = trzy abstrakcje w 5 minut | Każda płaszczyzna ma przykład operacyjny z systemu zamówień (utworzenie kolejki vs odbiór wiadomości) |
| Cennik się zestarzeje przed kolejnym semestrem | Progi i stawki oznaczone datą na slajdzie i w notatkach; rachunek na stawkach umownych |
| Nakładka z W12 (RTO/RPO, awaria regionu) | Jawny odsyłacz na slajdach stref i regionu; W08 nie liczy RTO/RPO |
| Nakładka z W13 (koszty) | W08 liczy rachunek jednorazowy; zarządzanie kosztami i FinOps zostają w W13 |
