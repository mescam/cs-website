# ZSR 08 — Chmura dla operatora

Budżet: 45 minut, w tym dyskusja. Plan prowadzenia, nie wynik próby czasowej. Tytuł i bibliografia bez osobnych bloków czasowych. Wszystkie dane liczbowe przypadku są dydaktyczne. Fragmenty kodu na slajdach służą analizie; pominięcia opisano przy przykładach.

## Przebieg

| Minuty | Slajdy / temat i sposób prowadzenia |
|---|---|
| 0–2 | Nawiązanie do wykładu 7. W07 (rewizja z 26.09.2026) nie zadał pytania otwierającego — konwencja lektur obowiązkowych jest nowsza niż tamta rewizja — więc otwieramy jednym zdaniem powrotu do przypadku W7: obraz podpisany, ale obcy, odrzucony przez politykę. Pytanie pomostowe: kontrolowaliśmy pochodzenie artefaktu — a ktoś kontroluje infrastrukturę, na której on działa? |
| 2–5 | Incydent strefy: Sygnał z kontekstem (migracja z serwerowni na VM 3 tygodnie wcześniej), tabela pomiarów 21:04/21:14. Dwie instancje, obie w strefie 1, usługa stoi, choć SLA nie naruszone. Hipotezy studentów (umowa? rozmieszczenie? SKU?) zapisujemy na tablicy i nie rozstrzygamy — wróci do nich slajd o trybach stref. Kontekst migracji spina otwarcie z rys historycznym: pierwszy wiersz tabeli ewolucji („kapitał i cykl zakupu") to dokładnie powód tej przeprowadzki. |
| 5–7 | Agenda. |
| 7–10 | Definicja NIST i pięć cech: obietnica × skutek operacyjny. Zwrócić uwagę, że incydent z otwarcia to wprost cecha „współdzielenie zasobów" — lokalizacja zasobu jest poza kontrolą zespołu, dopóki jej jawnie nie wybierzemy. |
| 10–13 | Linia odpowiedzialności: tabela modeli + blok „zawsze po stronie zespołu". W01 pokazało to intuicyjnie na kolejce; dziś formalizujemy. |
| 13–15 | Ta sama baza na VM i jako usługa: mechanizm przechodzi do dostawcy, decyzja o danych zostaje. Tu warto zapytać, kto w zespole testuje restore. |
| 15–18 | Rys historyczny: tabela sygnał → rozwiązanie → co zostaje zespołowi; kamienie milowe 2006–2018. Cytat „site too busy" tylko jako tło, bez wykładu o historii firm. |
| 18–22 | Strefy: definicja regionu i strefy, trzy tryby rozmieszczenia (zonal, zone-redundant, nonzonal). Tu rozstrzygamy incydent z otwarcia: VM utworzone bez wskazania strefy to nonzonal — dostawca rozmieścił obie w jednej strefie i miał do tego prawo. |
| 22–25 | Rozmieszczenie zależności: usługa tak odporna, jak jej zależność krytyczna; weryfikacja SKU każdej zależności z osobna. |
| 25–28 | Płaszczyzny: control plane i data plane; przykłady operacji z systemu zamówień; data plane działa mimo awarii control plane; lock nie chroni danych. |
| 28–30 | Tożsamość i sieć: zero trust jako granica dostępu do obu płaszczyzn; nawiązanie do ról z W07. |
| 30–33 | Jednostki pomiaru i plany zakupu: pay-as-you-go, rezerwacja (do 72%, tylko obliczenia), spot (bez SLA, 30 s); fakt z cennika: 100 GB egressu bezpłatnie, potem 0,087 USD/GB (Europa, XI 2026). |
| 33–35 | Rachunek 190 EUR z założeniami; wprost powiedzieć, że celowo pomijamy próg bezpłatny — rachunek ma pokazać strukturę. |
| 35–37 | Chmura: wybór formy workera (VM, AKS, Container Apps); skalowanie do zera; kryteria wyboru. |
| 37–38 | Chmura: wybór regionu; Poland Central ma 3 strefy; RTO/RPO odkładamy do W12. |
| 38–42 | Przypadek: tańsza instancja czy mniej transferu. Decyzja po dyskusji, potem rozwiązanie z notatek. |
| 42–45 | Wnioski i pytanie sprawdzające; lektura obowiązkowa na W09 (Kief Morris, rozdz. 1) i pytanie otwierające. |

Blok pokrywa ciągły przedział 0–45. Budżet bazowy przedmiotu (5 min problemu, 21 min pojęć i mechanizmów, 5 min kosztów, 2 min wariantów chmurowych, 5 min przypadku, 3 min podsumowania) traktujemy jako proporcję: dyskusja przeplata się przez cały wykład.

## Objaśnienia i założenia

- Incydent otwarcia: dane dydaktyczne. Mechanizm jest jednak dokładny: zasoby nonzonal są rozmieszczane przez dostawcę dowolnie w regionie i nie ma gwarancji, że dwie VM trafią do różnych stref. „Redundancja" bez wskazania trybu rozmieszczenia nie jest redundancją strefową. Kontekst migracji z serwerowni (trzy tygodnie na VM) jest założeniem scenariusza — pełni rolę narracyjną: wykład zaczyna się w chwili, gdy zespół dopiero uczy się nowej granicy odpowiedzialności; studenci znają ten układ z W01–W07, więc jedna linia Sygnału wystarcza za wprowadzenie.
- Rachunek 190 EUR: stawki (0,10 EUR/h, 0,08 EUR/GB-mies., 0,06 EUR/GB) i 720 godzin są założeniami do obliczenia, nie bieżącym cennikiem. Model pomija rabaty, opłaty minimalne, koszt zespołu i telemetrii. Nie stwierdzaj, że wszystkie trasy transferu są płatne; slajd mówi o rozliczanym transferze, a fakt o progu 100 GB podany jest osobno z datą.
- Stawki i progi z cennika realnego (100 GB egressu, 0,087 USD/GB) sprawdzone 29.11.2026 — cenniki są zmienne, przed kolejnym semestrem zweryfikować ponownie.
- Strefa to domena awarii, nie obowiązkowo pojedynczy budynek: to grupa co najmniej jednego fizycznie wydzielonego datacentra. Opóźnienie RTT między strefami w regionie: zwykle poniżej 2 ms; transfer między strefami w regionie i między usługami tego samego regionu jest bezpłatny.
- Historia chmury (EC2 2006, App Engine 2008, Lambda 2014, Kubernetes 1.0 2015, AKS GA 2018) ilustruje mechanizm przenoszenia warstw do dostawcy — to nie porównanie produktów. Kurs używa Azure w przykładach i na laboratoriach, ale definicje pochodzą z NIST, a fakty mają być przenośne.
- W PaaS dostawca obsługuje mechanizm backupu, ale zespół odpowiada za dobranie retencji i przetestowanie odtworzenia do swoich potrzeb.
- Płaszczyzny: „control plane leży, data plane działa" to stan typowy, nie reguła — kierunek zależności zależy od usługi. Morał: procedury awaryjne muszą określać, której płaszczyzny wymaga każda operacja ratunkowa.

## Rozwiązanie przypadku i dyskusja

Wariant A (obliczenia −20%): oszczędność 0,2 × 144 = 28,80 EUR/mies. Wariant B (transfer −50%): oszczędność 0,5 × 30 = 15 EUR/mies. A daje większą oszczędność — to zaskakuje część studentów, bo „transfer" brzmi jak duży składnik, a w tym profilu obciążenia jest najmniejszy.

Po wzroście transferu dziesięciokrotnie (500 GB → 5 000 GB): transfer = 300 EUR, koszty bazowe 460 EUR. Wtedy B oszczędza 150 EUR i przewyższa A (28,80 EUR). Morał: o wartości optymalizacji decyduje udział składników w fakturze, nie ich nazwa — rachunek, nie intuicja.

Mniejsza instancja wymaga pomiaru p95, CPU, pamięci i zapasu na failover: przy awarii strefy pozostałe instancje muszą udźwignąć ruch (nawiązanie do incydentu z otwarcia). Jeśli A oznacza rezygnację z zapasu pojemności, oszczędność jeść nie może — wartość 28,80 EUR/mies. to mniej niż koszt jednej nadmiarowej instancji w drugiej strefie; jeśli to jest bariera, to i tak decyzja świadoma, nie przeoczona.

Zamknięcie dyskusji: „co-finansować z oszczędności" (trzecia strefa, rezerwacja) jest świadomie poza rachunkiem — łączy W08 z W12 (odporność) i W13 (koszt złożoności).

## Ustalenia z dokumentacji — sprawdzone 29.11.2026

Te fakty są zależne od wersji i cenników, dlatego nie wszystkie wchodzą na slajdy w całości. Przed kolejnym semestrem sprawdzić ponownie.

**NIST SP 800-145** (wrzesień 2011, Mell i Grance): definicja chmury jako modelu „ubiquitous, convenient, on-demand network access to a shared pool of configurable computing resources", pięć cech (on-demand self-service, broad network access, resource pooling, rapid elasticity, measured service), trzy modele usług, cztery modele wdrożenia. Na slajdzie parafraza; pięć cech jako obietnica × skutek operacyjny.

**Shared responsibility** (aktualizacja 24.08.2026): macierz podziału — dane, konfiguracje i tożsamości zawsze po stronie klienta; OS — klient w IaaS, Microsoft w PaaS/SaaS; fizyka — zawsze Microsoft. Odpowiedzialności zatrzymywane zawsze: dane, punkty końcowe (urządzenia klienckie), konta, zarządzanie dostępem. To źródło bloku „zawsze po stronie zespołu" i tabeli modeli.

**Availability zones** (aktualizacja 26.11.2026): trzy tryby — zonal (klient wskazuje strefę, sam zarządza replikacją, routingiem i failoverem), zone-redundant (usługa dystrybuje w ≥2 strefach, Microsoft zarządza przełączeniem; odporność wymaga dwóch lub więcej stref), nonzonal/regional (Azure rozmieszcza dowolnie; zasób może trafić do strefy objętej awarią). Wprost: „Don't assume that all tiers or SKUs support availability zones" — wsparcie zależy od usługi, regionu i SKU. Strefy nie chronią przed awarią całego regionu. Poland Central: 3 strefy. RTT między strefami < 2 ms; transfer między strefami w regionie bezpłatny.

**Control plane i data plane** (Azure Resource Manager): control plane = zarządzanie zasobami (management.azure.com; RBAC, Policy, Locks, Activity Log), data plane = używanie instancji przez jej endpoint. Wprost: data plane bywa dostępny mimo niedostępności control plane (przykład ze strony: dostęp do konta magazynu, gdy ARM niedostępny). Governance (lock) nie działa na operacje data plane: „a lock that prevents users from deleting a database doesn't prevent users from deleting data through queries".

**Bandwidth pricing** (październik 2026): egress internetowy z Europy: pierwsze 100 GB/mies. bezpłatnie, kolejne 0,087 USD/GB do 10 TB (Microsoft Premium network; przez ISP 0,08). Transfer przychodzący bezpłatny. Transfer między usługami w tym samym regionie i między strefami — bezpłatny. Między regionami Europy: 0,02 USD/GB. Cennik zmienny — na slajdach tylko fakt z datą, rachunek na stawkach umownych.

**Azure Reservations**: rabat „up to 72%" od cen pay-as-you-go przy zobowiązaniu 1 lub 3 lata; rezerwacja pokrywa compute VM (nie software, storage, networking — te płatne normalnie); „use-it-or-lose-it" — niewykorzystane godziny przepadają; brak rezerwacji dla Spot VM. Zatrzymana VM (zdealokowana) przestaje zużywać rezerwację; zatrzymana bez dealokacji — nadal zużywa.

**Spot VMs** (aktualizacja 6.11.2026): brak SLA i gwarancji HA; wywłaszczenie do 30 s zapowiedzi; polityka Deallocate (domyślna) lub Delete; max price −1 = brak wywłaszczenia cenowego, cena = aktualna spot, nie wyżej niż standardowa. Nie podajemy procentu oszczędności — dokumentacja go nie określa (ceny zmienne per region/SKU).

**Container Apps** (aktualizacja 7.07.2026): platforma serverless dla kontenerów; przypadki: API, przetwarzanie w tle, zdarzeniowe, mikrousługi; skalowanie po KEDA (HTTP, zdarzenia, CPU/mem i inne triggery); większość aplikacji skala do zera — aplikacje skalowane po CPU/mem nie. Jobs, Dapr, revision management (blue-green, A/B).

**Lektura na W09.** Kief Morris, _Infrastructure as Code_: dostępne jest już 3. wydanie (O'Reilly; strona książki podaje spis treści — rozdz. 1 nadal „What Is Infrastructure as Code?"). Link na slajdzie prowadzi do strony książki (infrastructure-as-code.com, HTTP 200), bo platforma O'Reilly odrzuca żądania automatyczne (403, ochrona przed botami); studentowi w przeglądarce pełny tekst otworzy się przez subskrypcję O'Reilly lub wydanie drukowane/e-book (m.in. Amazon).

**Historia (daty z ogłoszeń dostawców):** EC2 beta — 25.08.2006 (0,10 USD/h, Xen; diagnoza ery przedchmurowej: „If you are too generous with your planning, hardware sits idle. Too frugal... site too busy"); App Engine — 7.04.2008 („we run web applications… we're not a VM provider… you hand it off to us and we serve it"); Lambda — 13.11.2014 (płacisz za obsłużone żądania i czas obliczeń, rozliczenie po 100 ms); Kubernetes 1.0 — 21.07.2015, razem z powstaniem CNCF; AKS GA — 13.06.2018 (bezpłatny control plane).

**Materiał na przyszłość.** Compute decision tree („Choose an Azure compute service") — świadomie poza wykładem; odpowiedź jednym zdaniem, gdy student zapyta. Region pairs i geo-dr — wchodzą na W12. Pricing calculator jako narzędzie — laboratoria.

## Pytania kontrolne

1. **Dlaczego dwie VM w regionie ze strefami nie są redundancją strefową?** — Bez jawnego wyboru trybu zasób jest nonzonal: dostawca rozmieszcza go dowolnie w regionie i obie instancje mogą trafić do tej samej strefy. Redundancja strefowa wymaga jawnie: dwóch lub więcej zasobów zonal w różnych strefach (failover po stronie zespołu) albo usługi zone-redundant (failover po stronie dostawcy). Do tego trzeba sprawdzić, czy dane SKU w ogóle wspiera strefy.
2. **Control plane dostawcy jest niedostępny. Które operacje wciąż działają i dlaczego lock na bazie nie ochroni danych?** — Data plane bywa dostępny: worker odbiera wiadomości z istniejącej kolejki, aplikacja wykonuje zapytania. Lock to mechanizm control plane — chroni zasób przed usunięciem przez API zarządzania, ale usuwanie rekordów zapytaniem idzie przez data plane i lock go nie obowiązuje. Stąd procedury awaryjne muszą określać, której płaszczyzny wymaga każda operacja.
3. **Worker działa 24/7 przez cały rok, a udział magazynu i transferu w fakturze rośnie. Dlaczego rezerwacja nie obniży całej faktury?** — Rezerwacja daje rabat (do 72% wg dostawcy) tylko na obliczenia; magazyn i transfer rozliczane są wg pomiaru i planu pay-as-you-go. Niewykorzystane godziny rezerwacji przepadają („use-it-or-lose-it"), więc rezerwować warto stabilne, przewidywalne obciążenie — takie jak worker 24/7, ale nie szczyty rotacyjne.

## Kontrola czasu

Przy opóźnieniu cięcie w kolejności: (1) dygresja o FaaS po 2014 i pochodnych serverless, (2) czytanie wszystkich wierszy tabeli jednostek — zostawić jednostki i plany zakupu, (3) przykład spot po pytaniu sprawdzającym. Nie skracać: slajdu trybów stref (rozstrzyga incydent z otwarcia), rachunku 190 EUR i przypadku. Otwarcie (0–2) można ścisnąć do jednej minuty, ale nie usuwać — spina W07 z W08.
