# Plan narracji — ZSR 10 „IaC w zespole"

Dokument decyzyjny na przyszłe przepisanie `zsr-w10.typ`. **Slajdów nie zmienia.** Diagnozuje wersję wdrożoną 07.12.2026 (14 stron, plan w `PLAN-zsr-w10.md`) i proponuje inny przebieg tej samej tezy: kto jest właścicielem zasobu i kiedy wolno go zmienić.

`PLAN-zsr-w10.md` zostaje zapisem wersji obecnej. Ten plik go nie zastępuje, dopóki prowadzący nie przyjmie przepisywania.

Ustalenia dokumentacyjne z 07.12.2026 obowiązują bez ponownego researchu. Nowe twierdzenie na slajd wymaga sprawdzenia przed zapisem `.typ`.

## 1. Co jest nie tak z flow, mimo łańcucha przejść

Wersja z 07.12.2026 nie jest katalogiem. Ma otwarcie, trzy akty i zdania przejścia w notatkach. Na sali i tak słychać zestaw mechanizmów, bo **przejścia są dopisane do slajdów, a nie wynikają z jednej osi czasu**. Test: slajd da się opowiedzieć bez Anny, Bartka i TTL. Jeśli tak — nie jest ogniwem tej historii.

### 1.1. Otwarcie zadaje trzy pytania i odpowiada nie po kolei

Slajd „Obie zmiany przeszły, a TTL wrócił" zostawia:

- kto jest właścicielem namespace — odpowiedź około 13–17 min, ale **przyczyna nie jest na slajdzie**;
- dlaczego lock nie zadziałał — naturalna hipoteza po W09, odpowiedź dopiero na slajdzie locka;
- czy P30D było potrzebne — **nigdy nie wraca**.

W09 kończy się obietnicą, że dwóch inżynierów na jednym stanie rozstrzyga zdalny stan z blokadą (pytanie kontrolne 3 w `notes/zsr-w09.md`; dryf też odesłany do W10). Student wchodzi po lock. Wykład każe mu czekać 17 minut na zdanie, które jest odpowiedzią od razu: były dwa stany, więc nie było wspólnej blokady.

Przyczyna nadpisania TTL jest tylko w notatkach: moduł Bartka też deklaruje namespace, refresh traktuje P30D jako dryf i planuje powrót do P14D. Tabela pokazuje skutek (`TTL P30D → P14D` w kolumnie Bartka) bez mechanizmu. Prowadzący musi dopowiedzieć rzecz, bez której slajd jest niezrozumiały.

### 1.2. Moduł jest rozwiązaniem pokazanym przed decyzją

Slajd 5 pokazuje `namespace_id` z data source — wzorzec **po** podziale — zanim slajd 6 w ogóle decyduje o podziale. Zdanie „granicę wyraża moduł" jest fałszywe przyczynowo. Granicę wyraża root module i backend. Moduł mówi tylko tyle, że konfiguracja kolejki **nie deklaruje** namespace.

`ref=v1.4.0` i walidacja wejść nie odpowiadają na żadne pytanie z poniedziałku. To skrócony punkt katalogu.

### 1.3. Cztery osie czasu

| Gdzie | Kto | O co chodzi |
|---|---|---|
| Slajd 2 | Anna, Bartek | TTL namespace, 09:40–10:10 |
| Slajd 8 | anonimowy plan, apply B | serial 17 → 18, tag |
| Slajd 9 | operator | `ReceiveDisabled` |
| Slajd 12 | A, B | `max_delivery_count` 10 → 5, portal 10 → 3, serial 17 → 18 |

Slajdy 8 i 12 opowiadają prawie to samo. Student słyszy mechanizm, a potem „przypadek", który mechanizm powtarza. Decyzja nie jest punktem dojścia — jest drugą wersją slajdu, który już był.

### 1.4. „Nośnik" nie jest aktem

Przejście „zostaje sam plik stanu" jest zapowiedzią rozdziału, nie pytaniem zostawionym przez dryf. Sekrety i niedostępność backendu nie wynikają z TTL.

Jedyny fakt chmurowy, który należy do historii — lock w `azurerm` jest dzierżawą blobu — pojawia się cztery slajdy po locku, po tym jak `force-unlock` padło już dwa razy bez desygnatu. Student słyszy nazwę narzędzia, zanim wie, co ono odblokowuje.

### 1.5. Przypadek nie domyka otwarcia

Przypadek zakłada „po podziale orders-prod ma tylko kolejkę", ale żaden slajd nie pokazuje poprawionego poniedziałku. Teza jest podwójna: kto jest właścicielem **i** kiedy wolno zmienić. Przypadek testuje tylko „kiedy". Własność jest ogłoszona jako rozwiązana i nie wraca na stół.

### 1.6. Agenda jest listą tematów

Siedem etykiet: incydent, właściciel, podział, zegar, dryf, nośnik, przypadek. Trzy akty żyją w notatkach. Na slajdzie zegar, dryf i nośnik są osobnymi punktami, więc student spodziewa się katalogu.

### 1.7. Czego brakuje względem łuku wykładu

Jest problem, definicja i mechanizmy. Nie ma:

- **ewolucji** — jak zespół dochodzi do dwóch stanów na jednym obiekcie (jedna osoba, jeden stan, lock by wystarczył → dwa zespoły, skopiowany blok);
- **wariantów** — jeden stan (lock działa, promień rażenia to cały shop) albo podział (konflikt zapisu znika, kolejność zmian jest wasza). Dziś to zasada, nie wybór;
- **domknięcia tej samej tabeli** — po podziale wiersz TTL znika z planu Bartka.

Cytowanie Workspaces przy slajdzie podziału jest miną narracyjną: strona mówi „nie używajcie workspace'ów do dekompozycji", slajd tego nie mówi. Student, który kliknie źródło, zmienia temat.

## 2. Jedna historia

**Jeden poniedziałek, dwie osoby, jedna kolejka. Pytanie się zmienia, obsada nie.**

Zdanie otwierające, powiedziane zanim padnie definicja:

> W zeszłym tygodniu odpowiedź brzmiała: stan zdalny i blokada. Dziś oba pipeline'y miały stan zdalny. Blokada nie zadziałała. Dlaczego?

To jest most z W09. Nie nowa zagadka.

Potem sześć ruchów, w tej kolejności. Żadnego nie wolno przestawić.

1. **Blokada nie miała czego widzieć.** Dwa stany, jeden obiekt, ostatni zapis wygrywa. Odpowiedź na hipotezę z W09 pada od razu, nie w 17. minucie.
2. **Skąd się to bierze.** Jeden zespół, jeden stan — lock by wystarczył. Dwa zespoły i skopiowany blok namespace — mapowanie się rozpada. Terraform oczekuje jednego resource instance na obiekt zdalny i nie sprawdza tego między stanami.
3. **Wybór, nie zasada.** Jeden stan albo podział. Cena jest jawna: promień rażenia albo kolejność, której narzędzie nie pilnuje.
4. **Domknięcie pierwszego poniedziałku.** Ta sama tabela. Moduł kolejki bierze `namespace_id`. Wiersz TTL znika z planu Bartka. P30D Anny zostaje. Dopiero tu jest kod modułu — jako pointa, nie jako rozdział.
5. **Ten sam poniedziałek, tydzień później, wewnątrz jednego stanu.** Plan Bartka (10 → 5) czeka na przegląd. Lock nie trzyma tego oczekiwania. Drugi apply w `orders-prod` podnosi serial. Ktoś w portalu ustawia 3. Trzy decyzje dotyczą tej liczby, nie nowego przykładu.
6. **Chmura jest mechanizmem locka, nie trzecim aktem.** Dzierżawa blobu to lock, o którym właśnie mówiliśmy. Wersjonowanie odtwarza plik, nie kolejkę i nie TTL. Backend niedostępny: kolejka działa, apply stoi.

Sekrety nie dostają slajdu. Jedno zdanie przy zapisanym planie: plik `-out` leży w CI przez czas przeglądu i jest sekretem w cleartext. `ephemeral` / `write-only` zostają w notatkach.

„Nośnik" wypada z osi. Nie jest historią. Jest szufladą.

## 3. Łańcuch pytań

Każdy slajd odpowiada na pytanie poprzedniego i zostawia następne. Zdanie przejścia ma pasować tylko do tej pary. Jeśli pasuje po przestawieniu slajdu — slajd jest z katalogu.

| # | Slajd | Odpowiada na | Zostawia | Zdanie przejścia |
|---|---|---|---|---|
| 2 | Oba apply przeszły, a blokada nie zadziałała | Dlaczego lock z W09 tu nie pomógł? | Czyja konfiguracja wolno nazwać ten namespace? | „Blokada nie zawiodła. Nie miała wspólnego stanu, na którym mogłaby zadziałać. Zostaje pytanie, którego nie ma w żadnym planie: kto wolno deklarować namespace." |
| 3 | Plan wykładu | Jak poprowadzimy ten poniedziałek? | — | „Najpierw własność, na tej samej tabeli. Potem, gdy TTL już nie wraca, zobaczymy, co psuje się w czasie przeglądu." |
| 4 | Dwa stany nie mają wspólnej blokady | Dlaczego w ogóle doszło do dwóch zapisów? | Co narzędzie zakłada o obiekcie zdalnym? | „Dopóki Anna i Bartek byli jednym zespołem, lock by ich ustawił w kolejce. Przestali być." |
| 5 | Dwa stany na jednym namespace: wygrywa ostatni zapis | Dlaczego oba apply mogły się udać? | Zostawiamy jeden stan czy dzielimy? | „Narzędzie tego nie wyłapie. Wyłapuje to tylko decyzja, gdzie postawić granicę." |
| 6 | Podział stanów usuwa kolizję i dodaje kolejność | Jaką cenę płacimy za każdy układ? | Jak wygląda plan Bartka po podziale? | „Wybieramy podział. Wracamy do tabeli z 9:40 i patrzymy, który wiersz znika." |
| 7 | Po podziale plan Bartka nie dotyka TTL | Jak kod przestaje deklarować namespace? | Co lock pokrywa, gdy plan czeka na przegląd? | „TTL jest zamknięty. Bartek nadal chce zejść z 10 do 5 prób, a plan musi poczekać na przegląd." |
| 8 | Przegląd planu odbywa się poza lockiem | Co lock serializuje w jednym stanie? | Co z planem, który czekał, a serial się zmienił? | „Lock puścił zapis i się skończył. Plan Bartka nadal leży w przeglądzie." |
| 9 | Zapisany plan pasuje do serialu, przy którym powstał | Dlaczego apply zapisanego planu pada? | Co z liczbą, którą ktoś zmienił w portalu? | „To nie jest osierocona dzierżawa. A w międzyczasie ktoś wszedł do portalu." |
| 10 | Po zmianie w portalu zostają trzy decyzje | Którą z trzech decyzji wybrać? | Czym właściwie jest lock, na którym właśnie polegaliśmy? | „Mamy decyzję o liczbie. Zostaje pytanie, na czym ta blokada fizycznie wisi." |
| 11 | Lock w Azure to dzierżawa blobu | Co utrzymuje platforma, a co zespół? | Jak rozstrzygniemy ten poniedziałek? | „Wracamy do osi czasu. Wszystkie fakty już są na tablicy." |
| 12 | Ten sam poniedziałek, trzy pytania | force-unlock, stary plan, 3 czy 5? | Co zapamiętać z obu poniedziałków? | „Szukamy układu, w którym następny przegląd nie powtórzy ani TTL, ani serialu." |

Test: slajd 7 bez tabeli z slajdu 2 jest niezrozumiały. Slajd 12 bez slajdów 8–11 nie ma o co pytać. Slajd 5 (modułu) z wersji obecnej da się przenieść w dowolne miejsce — dlatego wypada jako rozdział.

## 4. Szkielet — 14 slajdów, ten sam budżet

Obsada stała: Anna (`network-prod`, platforma), Bartek (`orders-prod`, zespół orders), operator w portalu. Żadnych A/B. Żadnego `ReceiveDisabled`. Żadnego drugiego atrybutu „dla przykładu" — TTL domyka własność, `max_delivery_count` domyka zegar. Oba atrybuty zmieniają się w miejscu (ustalenie 10 z 07.12.2026).

| # | Slajd | Min | Rola | Co jest na slajdzie |
|---|---|---|---|---|
| 1 | IaC w zespole | — | tytuł | Podtytuł bez zmian: kto jest właścicielem zasobu i kiedy wolno go zmienić |
| 2 | Oba apply przeszły, a blokada nie zadziałała | 0–5 | problem | Ta sama tabela czasu. Nad nią jedno zdanie przyczyny: konfiguracja Bartka też deklaruje namespace `shop`, więc plan traktuje P30D jako dryf. `#cols`: wiemy, że oba apply się udały i że lock nie miał wspólnego stanu; nie wiemy, czyja deklaracja namespace jest dozwolona. P30D schodzi z listy niewiadomych — wróci jako ta sama figura przy liczbie 3 |
| 3 | Plan wykładu | 5–6 | agenda | 6 punktów-zdań, nie etykiet: dlaczego blokada nie widziała obu apply; skąd dwa stany na jednym obiekcie; jeden stan albo podział; co zostaje z poniedziałku po podziale; co psuje się, gdy plan czeka; `#cloud` dzierżawa i plik stanu. Przypadek nie jest punktem agendy — jest domknięciem osi czasu |
| 4 | Dwa stany nie mają wspólnej blokady | 6–9 | ewolucja | Dwa wiersze, bez dat: jeden zespół / jeden stan / lock ustawia zapis w kolejce; dwa zespoły / skopiowany blok / ostatni apply wygrywa. Zdanie: zmiana jest w organizacji — dwa zespoły, dwa stany. Dane dydaktyczne. |
| 5 | Dwa stany na jednym namespace: wygrywa ostatni zapis | 9–13 | definicja | Jedno zdanie: granica state (ang. *state boundary*, termin roboczy) — zbiór zasobów, które jeden zespół planuje i wykonuje razem. Cytat z Purpose of state o jednym obiekcie i jednym resource instance. Duplikat namespace w tabeli, nie w abstrakcyjnym diagramie |
| 6 | Podział stanów usuwa kolizję i dodaje kolejność | 13–17 | warianty | `#cols`. Lewa: jeden stan `shop` — lock działa, jeden plan obejmuje namespace, sieć i kolejkę, jedne poświadczenia. Prawa: `network-prod` / `orders-prod` — konflikt zapisu znika, po apply platformy orders musi przeplanować, Terraform nie pilnuje tej kolejności. Jedno zdanie: workspace tego podziału nie zrobi (osobne root module i backendy). Źródło: Workspaces, jako odmowa, nie jako metoda |
| 7 | Po podziale plan Bartka nie dotyka TTL | 17–21 | domknięcie aktu I | Po lewej skrócony codebox: `namespace_id` z data source, bez deklaracji namespace. Po prawej ta sama tabela z slajdu 2 z przekreślonym wierszem TTL u Bartka. Trzy punkty, nie tutorial: data source jest zależnością, nie współwłasnością; wersja modułu zostaje w notatkach; walidacja zostaje w notatkach |
| 8 | Przegląd planu odbywa się poza lockiem | 21–25 | mechanizm | Jedna oś, ci sami ludzie, tydzień po podziale. Bartek: `plan -out` przy serialu 17, 10 → 5, idzie na przegląd. Tabela dwóch sytuacji, nie trzech: ten sam stan — drugi zapis czeka; portal — lock go nie widzi. Jedno zdanie: w Azure lock jest dzierżawą blobu; `force-unlock` przerywa dzierżawę i tylko wtedy, gdy właściciel nie działa. Nie rozwijać backendu — to slajd 11 |
| 9 | Zapisany plan pasuje do serialu, przy którym powstał | 25–29 | mechanizm | Ta sama oś: 10:07 apply tagu w `orders-prod` podnosi serial do 18; 10:10 apply planu Bartka → `Saved plan is stale`. Trzy punkty: plan trzyma lineage i serial; po zmianie serialu trzeba przeplanować; `force-unlock` nic nie da, bo dzierżawy nie ma. Jedno zdanie o sekrecie: plik `-out` jest cleartext i leży w CI przez czas przeglądu. `ephemeral` / `write-only` — notatki. Adnotacja prowadzącego: komunikat potwierdzony w kodzie, nie w podręczniku CLI (issue #2827) — nie cytować jako dokumentacji CLI |
| 10 | Po zmianie w portalu zostają trzy decyzje | 29–33 | implikacja | Na tej samej osi, 10:05, operator ustawia 3. Trzy wiersze: przywróć 5, przyjmij 3 do kodu, `plan -refresh-only` i dopiero decyzja. Zdanie-most: „czy P30D było potrzebne?" z otwarcia jest tym samym pytaniem, tylko o liczbę, którą teraz widzimy. Żadnego `ReceiveDisabled` |
| 11 | #cloud Lock w Azure to dzierżawa blobu | 33–36 | chmura | Każdy punkt odpowiada na pytanie już zadane. Dzierżawa, na którą Bartek by czekał, jest lease blobu. Wersjonowanie przywraca plik stanu, nie kolejkę i nie TTL Anny. Backend niedostępny: kolejka dostarcza, apply stoi. Właściciel backendu to platforma — ten sam język co na slajdzie 6. Krótki codebox `azurerm` + `use_azuread_auth`, albo trzy punkty bez kodu, jeśli slajd się nie mieści. Kod jest tu uzupełnieniem |
| 12 | Ten sam poniedziałek, trzy pytania | 36–42 | decyzja | Oś już znana, bez nowej obsady. Pytania: czy `force-unlock` i apply zapisanego planu; czy apply tagu jest winny; czy nowy plan 3 → 5 zatwierdzić. Drzewo decyzji zostaje w notatkach, nie na slajdzie |
| 13 | Co zapamiętać przed następną zmianą | 42–44 | synteza | Pięć punktów: dwa stany i ostatni zapis; podział usuwa kolizję i dodaje kolejność; moduł bierze `namespace_id` jako wejście; plan unieważnia się po zmianie serialu; zmianę z portalu przyjmuje się do kodu, przywraca albo odświeża state. Pytanie transferowe testuje obie osie: trzeci stan `orders-staging` — kto jest właścicielem, który pipeline wykonuje apply, co dzieje się z planem zapisanym przed zmianą `network-prod` |
| 14 | Dokumentacja i dalsza lektura | 44–45 | — | Te same źródła co 07.12.2026. Workspaces zostaje, ale w notatkach jest opisany jako źródło odmowy. Bez lektury obowiązkowej na W11 |

**Rytm:** slajd 2 tabela, 4 dwa wiersze, 5 definicja + tabela, 6 kolumny, 7 kod + ta sama tabela, 8–10 jedna oś czasu, 11 chmura, 12 decyzja. Student widzi tabelę z 9:40 trzy razy: jako zagadkę, jako wybór, jako rozwiązanie. To jest flow. Nowa tabela pojawia się dopiero wtedy, gdy stara jest domknięta.

### Budżet

| Blok | Min | Slajdy |
|---|---|---|
| Problem i most z W09 | 5 | 2 |
| Agenda | 1 | 3 |
| Własność: ewolucja, mechanizm, wybór, domknięcie | 15 | 4–7 |
| Zegar na tej samej osi | 12 | 8–10 |
| Chmura przy locku | 3 | 11 |
| Decyzja | 6 | 12 |
| Domknięcie | 3 | 13–14 |

Cięcia, w tej kolejności: (a) slajd 4 do dwóch zdań mówionych, jeśli sala już pamięta W09, (b) codebox backendu, (c) zdanie o cleartext. Nie skracać: zdania przyczyny na slajdzie 2, powrotu tabeli na slajdzie 7, różnicy lock / stale plan, trzech pytań przypadku.

## 5. Co umiera, co się przesuwa

| Element wersji 07.12.2026 | Los |
|---|---|
| Trzy niewiadome na otwarciu | Zostaje jedna: czyja deklaracja namespace jest dozwolona. Lock jest rozstrzygnięty na tym samym slajdzie. P30D wraca przy liczbie 3 |
| Slajd modułu jako rozdział | Pointa slajdu 7. Zostaje wywołanie z `namespace_id`. `ref` i walidacja — notatki |
| „Podział idzie za odpowiedzialnością" jako zasada | Slajd wariantów. Zasada jest wnioskiem z wyboru, nie tytułem |
| Trzy wiersze locka (dwa stany / ten sam stan / portal) | Dwa stany są już zamknięte w akcie I. Na slajdzie locka zostają: ten sam stan i portal |
| Anonimowy timeline serialu 17 | Wpada w oś Bartka. Nie ma drugiego incydentu |
| `ReceiveDisabled` | Wypada. Trzy decyzje dotyczą liczby 3 |
| Slajd sekretów | Jedno zdanie na slajdzie zapisanego planu. Reszta w notatkach |
| Akt „nośnik" | Wypada z osi. Backend zostaje, ale jako mechanizm locka |
| Przypadek z obsadą A/B | Ta sama obsada. Założenie „po podziale" jest pokazane na slajdzie 7, nie dopowiedziane |
| Agenda z siedmioma etykietami | Sześć zdań |

Nie dodawać: polityk (W14), `state rm` / `import` (notatki, przy pytaniu transferowym), RTO backendu jako liczby (W12), porównania Terraform / Pulumi / Bicep / Ansible.

## 6. Rejestr — tylko tam, gdzie flow go potrzebuje

Slajdy zostają zwięzłe. Rytuał definicji jest na sali, nie jako ściana tekstu.

- Slajd 5: termin po polsku i raz po angielsku („granica state", *state boundary*), zdanie, że to termin roboczy, nie pojęcie z dokumentacji. Aspekt: mapowanie. Przykład: namespace z tabeli. Kompromis jest na slajdzie 6, nie w definicji.
- Tytuły mówią, co się dzieje. Bez figury „X, nie Y". Dlatego nie „Lock trzyma zapis, nie przegląd", tylko „Przegląd planu odbywa się poza lockiem". Nie „wersja blobu to nie kolejka" jako figura — tytuł slajdu 11 niesie różnicę, bo sam mechanizm jest różnicą (lease cofa zapis pliku, nie zasób); przy przepisywaniu sprawdzić, czy mieści się w jednym zdaniu mówionym. Jeśli nie, rozdzielić: tytuł o dzierżawie, wersjonowanie jako punkt.
- Rejestr notatek: „my" plus bezosobowość w definicji. Bez „Państwo" i bez „ja".
- Hedging przy workspace'ach, `force-unlock` i refresh-only: warunki są treścią, nie ozdobą.

Komentarz do przyszłych notatek, 120–200 słów na slajd, nie może powtarzać tabeli. Ma dodać mechanizm i cenę. Przebieg 0–45 przepisuje się dopiero razem ze slajdami; obecne `notes/zsr-w10.md` opisują wersję wdrożoną i zostają, dopóki slajdy się nie zmienią.

## 7. Kryteria, zanim ktokolwiek ruszy `.typ`

- [ ] Jedna obsada od slajdu 2 do 12. Zero A/B, zero `ReceiveDisabled`.
- [ ] Przyczyna TTL jest na slajdzie 2, nie tylko w notatkach.
- [ ] Odpowiedź „dlaczego lock nie zadziałał" pada przed definicją granicy.
- [ ] Slajd 7 pokazuje tę samą tabelę bez wiersza TTL u Bartka. Bez tego slajdu akt I nie jest domknięty.
- [ ] Moduł nie jest rozdziałem. Kod ma najwyżej jedno wywołanie i służy zniknięciu wiersza.
- [ ] Slajdy 8–12 da się opowiedzieć jako ciąg dalszy, bez zwrotu „a teraz inny incydent".
- [ ] `force-unlock` pada pierwszy raz dopiero wtedy, gdy dzierżawa jest już nazwana.
- [ ] Sekrety nie mają własnego slajdu. Backend odpowiada na pytanie o lock, nie otwiera nowego tematu.
- [ ] Test przestawienia: żaden slajd 5–12 nie daje się przenieść bez złamania zdania przejścia.
- [ ] Pytanie końcowe pyta i o właściciela, i o plan zapisany przed cudzą zmianą.
- [ ] Żadne nowe twierdzenie zależne od wersji nie wchodzi na slajd bez sprawdzenia. Ustalenia z 07.12.2026 wystarczają do tego szkieletu.
- [ ] Po przyszłym przepisaniu: notatki z przebiegiem 0–45, drzewem decyzji i trzema pytaniami kontrolnymi; README; `nix build`. Tego planu sam build nie wymaga.

## 8. Ryzyka

| Ryzyko | Reakcja |
|---|---|
| Slajd 4 brzmi jak historia firmy | Dwa wiersze, podpis „układ dydaktyczny". Żadnych dat i nazw organizacji |
| Powrót tabeli na slajdzie 7 wygląda jak powtórka | Przekreślony wiersz jest pointą. Jeśli sala już widzi, nie czytać tabeli od nowa — pokazać tylko różnicę |
| Slajd wariantów obiecuje, że jeden stan jest zły | Nie. Jeden stan jest właściwy, dopóki promień rażenia jest do przyjęcia. Podział jest wyborem tego zespołu, nie prawem Terraform |
| Chmura nadal odpada od historii | Każdy punkt slajdu 11 musi dać się poprzedzić „właśnie dlatego". Jeśli zdanie nie wstaje, punkt wypada |
| 15 minut na własność zjada zegar | Cięcie slajdu 4, nie slajdu 7. Domknięcie tabeli jest droższe niż ewolucja |
| Student znający Terraform czeka na składnię modułu | Powiedzieć w 9. minucie, że składni nie będzie. Będzie decyzja, czyj plik wolno nazwać namespace |
| Nakładka z W09 | W09: co plan pokazuje. W10, pierwsze zdanie: plan przeszedł przegląd i był za mało. Nie powtarzać `moved`, znaków planu, CRUD |

## 9. Status

Wdrożone 13.12.2026. `zsr-w10.typ` przepisany, `notes/zsr-w10.md` przepisane, README zaktualizowane, PDF ma 14 stron przy 14 slajdach.

### Korekta przy wdrożeniu

- **Zdanie przyczyny weszło do bloku „Sygnał", nie pod tabelę.** Wersja ze zdaniem o module Bartka osobno po tabeli przepełniała slajd o stronę; w bloku sygnału jest krótsze i nie konkuruje z tabelą.
- **Tytuły jednoliniowe.** Slajd 5: „Dwa stany na jednym namespace: wygrywa zapis"; slajd 9: „Zapisany plan pasuje do jednego serialu" (dłuższe wersje nachodziły na pasek nagłówka).
- **Slajd 11 stracił z tytułu wersjonowanie.** Tytuł mówi tylko o dzierżawie; wersjonowanie blobu zostało w punktach, żeby slajd miał jedną tezę.
- **Druga korekta — 13.12.2026: koniec aforyzmów.** Usunięto zdania w stylu „liczba z portalu jest decyzją właściciela, a backend jest usługą", „nie narzędzie, organizacja", „nikt tego nie zabezpieczył ustawieniem". Wnioski i tytuły mówią teraz, co dzieje się z kolejką i stanem (`Dwa stany nie mają wspólnej blokady`, `Po zmianie w portalu zostają trzy decyzje`). Zniknęła też figura „promień rażenia" z tytułu; trade-off jest w kolumnach.
