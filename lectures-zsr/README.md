# Wykłady ZSR 2026/27

Cykl 15 spotkań po maksymalnie 45 minut. Źródła Typst korzystają z lokalnego motywu Politechniki Poznańskiej i `typslides` 1.3.2. Wykłady obejmują mechanizmy, analizę fragmentów konfiguracji, obliczenia i przypadki do dyskusji.

## Materiały

| Nr | Wykład | Strony PDF | Notatki prowadzącego |
|---|---|---|---|
| 01 | [DevOps i automatyzacja](result/zsr-w01.pdf) · [Typst](zsr-w01.typ) | 17 | [45 minut i rozwiązania](notes/zsr-w01.md) |
| 02 | [Kontenery w eksploatacji](result/zsr-w02.pdf) · [Typst](zsr-w02.typ) | 14 | [45 minut i rozwiązania](notes/zsr-w02.md) |
| 03 | [Kubernetes: model działania](result/zsr-w03.pdf) · [Typst](zsr-w03.typ) | 19 | [45 minut i rozwiązania](notes/zsr-w03.md) |
| 04 | [Kubernetes w eksploatacji](result/zsr-w04.pdf) · [Typst](zsr-w04.typ) | 13 | [45 minut i rozwiązania](notes/zsr-w04.md) |
| 05 | [Obserwowalność](result/zsr-w05.pdf) · [Typst](zsr-w05.typ) | 18 | [45 minut i rozwiązania](notes/zsr-w05.md) |
| 06 | [CI/CD i GitOps](result/zsr-w06.pdf) · [Typst](zsr-w06.typ) | 18 | [45 minut i rozwiązania](notes/zsr-w06.md) |
| 07 | [Bezpieczeństwo operacyjne](result/zsr-w07.pdf) · [Typst](zsr-w07.typ) | 14 | [45 minut i rozwiązania](notes/zsr-w07.md) |
| 08 | [Chmura dla operatora](result/zsr-w08.pdf) · [Typst](zsr-w08.typ) | 18 | [45 minut i rozwiązania](notes/zsr-w08.md) |
| 09 | [Infrastructure as Code](result/zsr-w09.pdf) · [Typst](zsr-w09.typ) | 17 | [45 minut i rozwiązania](notes/zsr-w09.md) |
| 10 | [IaC w zespole](result/zsr-w10.pdf) · [Typst](zsr-w10.typ) | 14 | [45 minut i rozwiązania](notes/zsr-w10.md) |
| 11 | [SRE i incydenty](result/zsr-w11.pdf) · [Typst](zsr-w11.typ) | 18 | [45 minut i rozwiązania](notes/zsr-w11.md) |
| 12 | [HA, backup i disaster recovery](result/zsr-w12.pdf) · [Typst](zsr-w12.typ) | 14 | [45 minut i rozwiązania](notes/zsr-w12.md) |
| 13 | [Koszt i złożoność operacyjna](result/zsr-w13.pdf) · [Typst](zsr-w13.typ) | 13 | [45 minut i rozwiązania](notes/zsr-w13.md) |
| 14 | [Compliance i ISO/IEC 27001](result/zsr-w14.pdf) · [Typst](zsr-w14.typ) | 13 | [45 minut i rozwiązania](notes/zsr-w14.md) |
| 15 | [Przypadek przekrojowy](result/zsr-w15.pdf) · [Typst](zsr-w15.typ) | 15 | [45 minut i rozwiązania](notes/zsr-w15.md) |

Liczba stron obejmuje tytuł i bibliografię. W1 zawiera wprowadzenie do przedmiotu oraz przedstawienie prowadzącego. Nix znajduje się w W2, przy odtwarzalności budowania. W15 jest przypadkiem z kolejnymi porcjami dowodów; wskazówki dotyczące kolejności ich ujawniania są w notatkach.

## Plan redakcyjny W05

Wykład 05 został przepisany na podstawie planu redakcyjnego w [notes/PLAN-zsr-w05.md](notes/PLAN-zsr-w05.md). Dokument opisuje umiejscowienie w kursie, kontrakt dydaktyczny, listę korekt względem wersji z 26.09.2026, szkielet slajdów z przypisaniem do minut, rozkład budżetu, rozwiązanie przypadku, kryteria odbioru i ryzyka. W05 rozszerzono z 14 do 18 stron, dodając agendę, rozróżnienie monitoringu i obserwowalności, regułę wyboru sygnału, slajd o OpenTelemetry (czym jest i po co powstał), exemplars, wniosek o propagacji kontekstu w śladzie oraz slajd „Kluczowe wnioski”. Slajd z efektami kształcenia usunięto — żaden inny wykład ZSR go nie ma.

## Plan redakcyjny W06

Wykład 06 został przepisany na podstawie planu redakcyjnego w [notes/PLAN-zsr-w06.md](notes/PLAN-zsr-w06.md). W06 rozszerzono z 14 do 18 stron: doszły slajd problemu (zielony pipeline i tag użyty dwa razy), agenda, definicja GitOps z czterema zasadami OpenGitOps, przykład „liczba replik to nie procent ruchu" z dokumentacji Argo Rollouts, slajd „Kluczowe wnioski" z pytaniem sprawdzającym oraz lektura obowiązkowa na wykład 7 (SLSA Provenance) z pytaniem otwierającym. Teza, że przy włączonej synchronizacji automatycznej Argo CD nie wykonuje rollbacku, pochodzi wprost z dokumentacji (sprawdzone 22.11.2026). Wątek chmurowy zredukowano na decyzję prowadzącego do jednego slajdu (token OIDC i zarządzana bramka środowiska); slajd o retencji artefaktów pozostał treścią regularną, a cykl życia rozszerzeń GitOps zarządzanych opisano w notatkach.

## Plan redakcyjny W08

Wykład 08 został przepisany na podstawie planu redakcyjnego w [notes/PLAN-zsr-w08.md](notes/PLAN-zsr-w08.md). W08 rozszerzono z 13 do 18 stron: doszły slajd problemu (dwie instancje `orders-api` w jednej strefie po jej awarii), agenda, definicja chmury wg NIST SP 800-145 z tabelą pięciu cech jako „obietnica × skutek operacyjny", rys historyczny (tabela „sygnał → rozwiązanie → co zostaje zespołowi" z kamieniami milowymi 2006–2018 wg ogłoszeń dostawców), trzy tryby rozmieszczenia stref (zonal, zone-redundant, nonzonal), plany zakupu (pay-as-you-go, rezerwacja do 72%, spot) z progiem egressu z cennika, slajd „Kluczowe wnioski" z pytaniem sprawdzającym oraz lektura obowiązkowa na wykład 9 (Kief Morris, _Infrastructure as Code_, 3. wyd., rozdz. 1) z pytaniem otwierającym. Twierdzenia zależne od wersji (tryby stref, progi i stawki, plany zakupu) zweryfikowano w bieżącej dokumentacji 29.11.2026; wszystkie linki ze slajdów zwróciły HTTP 200. Zestawienie korekt względem wersji z 26.09.2026, szkielet slajdów z budżetem i kryteria odbioru opisuje plan redakcyjny.

## Plan redakcyjny W09

Wykład 09 został przepisany 13.12.2026 na podstawie planu narracji w [notes/PLAN-zsr-w09-narracja.md](notes/PLAN-zsr-w09-narracja.md). Wersja z 06.12.2026 zaczynała się od podtytułu o Terraformie i od 11. minuty biegła przez core, CRUD, znaki planu, `moved`, what-if i OIDC — katalog mechanizmów, którego nie dało się domknąć w krótszej sali. Nowa kolejność: clickops (kolejka odtworzona w portalu z runbooka), plik jako stan docelowy, zalety i wady na tej samej kolejce, pejzaż narzędzi (CloudFormation, ARM, Bicep, Deployment Manager i Infra Manager), jawny wybór Terraform / OpenTofu, a potem jeden rosnący plik: `terraform`, provider, `resource`, `data`, odwołanie i stan. Slajd `resource` domyka tabelę z otwarcia — 10, `P14D` i rola wracają do pliku — więc wykład kończy się sensownie także po 11. slajdzie. Osobne slajdy o `moved`, znakach planu, CRUD, what-if i OIDC usunięto; ich treść jest w notatkach albo należy do W10. PDF ma 17 stron przy 17 slajdach. Twierdzenia zależne od wersji sprawdzono 13.12.2026 (Terraform 01.12 i 06.12.2026): wygaszenie Deployment Managera, Infra Manager wykonujący Terraform, Bicep bez pliku stanu, zgodność stanu w OpenTofu do Terraform 1.5.x.

## Plan redakcyjny W10

Wykład 10 został przepisany 13.12.2026 na podstawie planu narracji w [notes/PLAN-zsr-w10-narracja.md](notes/PLAN-zsr-w10-narracja.md). Wersja z 07.12.2026 miała otwarcie i trzy akty, ale przejścia były dopisane do slajdów, a nie wynikały z jednej osi czasu: moduł stał przed decyzją o podziale, „nośnik" był osobnym aktem, a przypadek wprowadzał nową obsadę A/B. Nowa wersja trzyma jedną obsadę (Anna, Bartek, operator) i jedną tabelę z 9:40, która wraca trzy razy: jako zagadka, jako wybór „jeden stan albo podział" i jako domknięcie — w planie Bartka po podziale wiersz TTL znika. Odpowiedź na hipotezę z W09 (dlaczego lock nie zadziałał) pada na pierwszym slajdzie; `force-unlock` pojawia się dopiero przy nazwanej dzierżawie blobu. Slajdy o sekretach i dryfie zredukowano: sekrety do jednego zdania przy zapisanym planie, dryf do trzech decyzji o liczbie 3. PDF ma 14 stron przy 14 slajdach. Notatki mają przebieg 0–45, drzewo decyzji, trzy pytania kontrolne i cięcia.

## Plan redakcyjny W11

Wykład 11 został przepisany 20.12.2026 na podstawie planu narracji w [notes/PLAN-zsr-w11-narracja.md](notes/PLAN-zsr-w11-narracja.md). Wersja z 26.09.2026 zaczynała się od tabeli SLI i była spójna rachunkowo, ale nie miała planu wykładu, otwarcia-problemu, wniosków z pytaniem, części `#src` ani pytań kontrolnych w notatkach. Nowa wersja otwiera się sygnałem (10:02 alert, klienci piszą, że zamówienia przeszły), biegnie przez cztery akty — pomiar, alert, reakcja, nauka — i domyka zadaniem z progiem 20% budżetu. Doszły: kryteria deklaracji incydentu i ważność wg wpływu (SRE Book r. 14), poziom ticket w tabeli okien (3 dni/6 h @1×), próg 20% ⇒ postmortem z P0 (Workbook App. B) oraz `#cloud` Service Health vs status. Slajdy stykowe SLI i budżetu scalono w jeden, żeby PDF mieścił się w 18 stronach. Notatki mają przebieg 0–45, cztery pytania kontrolne i rozwiązanie zadania. Twierdzenia sprawdzono 20.12.2026.

## Prowadzenie

Każdy plik w `notes/` zawiera przebieg od 0 do 45 min, założenia przykładów, odpowiedzi i wskazówki skrócenia dyskusji. Budżety są planem prowadzenia, nie wynikiem próby czasowej.

Dane incydentów, obciążenia i kwoty są dydaktyczne, a nie opisem konkretnego klienta ani ofertą dostawcy. Fragmenty YAML, HCL i potoków mają oznaczone pominięcia. Nie są kompletnymi instrukcjami wdrożenia. Rachunki należy omawiać wraz z założeniami i ograniczeniami.

## Budowanie

Z katalogu `lectures-zsr/`:

```sh
nix build path:.
```

PDF-y `zsr-w01.pdf`–`zsr-w15.pdf` znajdują się w `result/`. Użycie `path:.` uwzględnia także nowe pliki przed dodaniem ich do Git. Nix dostarcza Typst, pakiet slajdów i fonty DejaVu; `flake.lock` przypina wejścia.

Po każdej zmianie źródeł należy przebudować PDF-y. CI kompiluje `zsr-w*.typ`; same notatki prowadzącego nie są slajdami.

## Redakcja i sprawdzenie — 26.09.2026

- W1: jawny przepływ z outbox, idempotencja i ostrożniejsza interpretacja incydentu.
- W2–W4: Dockerfile, cache, wolumen, Nix, model Kubernetes, selektory, sondy, HPA i OOM.
- W5–W7: PromQL, histogram, trace i log; promocja obrazu, GitOps, zgodność danych, podpis i provenance.
- W8–W10: modele usług i kosztów, HCL, plan, `resource`, `data`, stan, moduły, backend, blokada i dryf.
- W11–W14: rachunki SLO i RTO/RPO, PITR, koszty i analiza dowodów kontroli.
- W15: niezgodność formatów, brak obrazu, DLQ, dodatkowe usunięcie danych i plan odzyskania.

Sprawdzenie obejmuje kompilację 15 PDF-ów, liczbę stron względem deklaracji slajdów, granice tekstu, przegląd wizualny wszystkich stron w zestawieniach oraz powiększone strony z kodem i diagramami. Budżety wszystkich notatek obejmują ciągły przedział 0–45 min. Sprawdzono również składnię 8 fragmentów YAML, 1 JSON i 4 fragmentów powłoki (bez wykonywania poleceń). Referencje prowadzą do dokumentacji autorów narzędzi, standardów i literatury; przy SoA odróżniono normę od noty edukacyjnej APG.

Nie przeprowadzono próby wygłoszenia wykładów ani uruchomienia fragmentów na rzeczywistej infrastrukturze. To pozostaje osobnym etapem przed demonstracją na żywo.
