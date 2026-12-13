# Plan narracji — ZSR 09 „Infrastructure as Code"

Dokument na przyszłe przepisanie `zsr-w09.typ`. **Slajdów nie zmienia.** Diagnozuje wersję z 06.12.2026 (19 stron, plan w `PLAN-zsr-w09.md`) i układa wykład w kolejności, której brakowało na sali: clickops, IaC, zalety, wady, pejzaż narzędzi, Terraform / OpenTofu, potem jeden rosnący plik.

`PLAN-zsr-w09.md` zostaje zapisem wersji obecnej. Ten plik go nie zastępuje, dopóki prowadzący nie przyjmie przepisywania.

## 1. Dlaczego wykład jest sztywny i dlaczego się go nie kończy

Wersja obecna jest poprawna technicznie i ma incydent, definicję i przypadek. Na sali słychać katalog mechanizmów Terraformu, bo **wykład wybiera narzędzie w podtytule, zanim student usłyszy problem**. Podtytuł brzmi „jak Terraform porównuje konfigurację ze stanem". Agenda od razu wymienia trzy źródła, graf, core, znaki planu. Student, który przyszedł po pytaniu z W08 („czym odtworzyć kolejkę identycznie"), dostaje wnętrzności jednego programu.

Stąd sztywność i urwany przebieg:

| Co jest na slajdach | Czego student potrzebuje, żeby ruszyć dalej |
|---|---|
| Audyt trzech atrybutów po ręcznym odtworzeniu | Nazwania tego, co się stało: clickops. Wartości zostały w głowie, bo nikt ich nie zapisał |
| Definicja i tabela „skrypt vs deklaracja" | Jednego zdania, że plik jest odpowiedzią na ten incydent, nie na „temat wykładu" |
| Od 11. minuty: core, CRUD, lock providera, znaki `+ ~ -/+ -`, zastąpienie, stan, `moved`, częściowy apply | Pliku, w którym te trzy wartości z audytu stoją napisane. Tego pliku nie ma |
| `#cloud`: ARM what-if i OIDC | Odpowiedzi, czemu nie CloudFormation, nie Bicep i co Google ma zamiast własnego języka |
| Przypadek na slajdzie 17, wnioski na 18 | Lądowania, które da się osiągnąć, gdy czas się skończy w połowie |

19 slajdów, z czego slajdy 6–14 to nowe pojęcie co dwie minuty. Jeśli wykład urywa się około znaków planu albo `moved`, student wychodzi bez definicji, bez wyboru narzędzia i bez pliku. Przypadek wymaga `moved`, zastąpienia i zakresu roli — czyli slajdów, do których się nie doszło. **Lądowanie jest za katalogiem.** Dlatego wykładu nie da się skończyć w krótszej sali.

Incydent otwarcia jest dobry i zostaje. Trzy różnice (`max_delivery_count` 10 → 3, TTL P14D → P7D, rola z kolejki na namespace) są rachunkiem za clickops. Dziś są zagadką, którą wykład nie domyka kodem. W nowej wersji ta sama tabela wraca jako `resource`, w którym wartości sprzed migracji są napisane.

Czego ten wykład nie jest, także po zmianie kolejności:

- nie jest kursem poleceń `init`, `fmt`, `validate`, `plan`, `apply`;
- nie jest tabelą CRUD ani gramatyką znaków planu;
- nie jest slajdem o `moved`, OIDC ani what-if;
- nie jest wprowadzeniem do modułów, backendu i locka — to laboratorium i W10;
- nie jest porównaniem Pulumi i Ansible.

## 2. Kolejność, o którą chodzi

Jedna kolejka `orders`, jeden poniedziałek po awarii strefy z W08. Pytanie się zmienia, przykład nie.

1. **Problem: clickops.** Ktoś odtworzył kolejkę w portalu. Runbook miał kroki, wartości zostały w głowie. Audyt pokazuje trzy inne liczby.
2. **Rozwiązanie: IaC.** Plik opisuje stan, do którego narzędzie ma doprowadzić. Drugie uruchomienie nie klika od nowa.
3. **Zalety.** Na tej kolejce, nie z listy „korzyści IaC": przegląd zanim ktokolwiek kliknie, te same trzy wartości przy odtworzeniu, pamięć autora przestaje być magazynem.
4. **Wady.** Na tej samej kolejce: zmiana nazwy w pliku może usunąć kolejkę, wiadomości nie są w pliku, stan jest drugą prawdą, przerwany apply nie cofa tego, co już zrobił.
5. **Pejzaż.** CloudFormation, ARM, Bicep, oraz to, co Google miało i ma teraz. Jedna kolumna decyduje: kto trzyma mapowanie „adres w pliku → obiekt w chmurze".
6. **Odpowiedź.** Na zajęciach piszemy Terraform albo czytamy ten sam kształt pliku w OpenTofu. Bicep jest drugą obroną, gdy zespół jest tylko w Azure i nie chce pliku stanu. Wybór jest jawny, nie założony w tytule.
7. **Plik, w kolejności bloków.** `terraform`, provider, `resource`, `data`, odwołanie HCL, stan. Każdy slajd dokłada kawałek do tego samego pliku. Po `resource` incydent jest już domknięty — dalsze slajdy są potrzebne, ale urwanie wykładu nie zostawia studenta bez odpowiedzi.

## 3. Łańcuch pytań

| # | Slajd | Odpowiada na | Zostawia | Zdanie przejścia |
|---|---|---|---|---|
| 2 | Runbook odtworzył kolejkę z innymi wartościami | Czym skończyło się odtworzenie z W08? | Gdzie te trzy wartości mają mieszkać, skoro nie ma ich w runbooku? | „To nie jest pomyłka regionu. To clickops: zasób powstał, deklaracji nie ma." |
| 3 | Plan wykładu | Jak dojdziemy do pliku? | — | „Najpierw po co plik, potem jaką cenę płaci, potem które narzędzie, na końcu sam plik." |
| 4 | Plik opisuje kolejkę, do której narzędzie ma doprowadzić | Czym IaC różni się od runbooka i od skryptu? | Co taki plik daje przy następnym odtworzeniu? | „Deklaracja nie klika. Mówi, jaka kolejka ma być." |
| 5 | Drugie odtworzenie nie zgaduje TTL | Które z trzech różnic plik by złapał? | Co plik potrafi zepsuć? | „Zaleta jest konkretna: 10, P14D i rola na kolejkę byłyby diffem, nie wspomnieniem. Zostaje cena." |
| 6 | Zmiana nazwy w pliku może usunąć kolejkę z wiadomościami | Jaką cenę płaci deklaracja? | Kto tę cenę płaci inaczej? | „Stan i ryzyko usunięcia nie są cechą «IaC». Są cechą narzędzia, które trzyma własną mapę. Nie każde narzędzie ją trzyma." |
| 7 | CFN, ARM i Bicep trzymają mapę u dostawcy; Google wykonuje Terraform | Czym różnią się języki, które student spotka w pracy? | Który język piszemy na zajęciach i dlaczego nie Bicep? | „Bicep jest uczciwą odpowiedzią, gdy prawda ma zostać w Azure. Nasze zajęcia idą dalej niż jedna chmura i dalej niż jeden plik bez mapy." |
| 8 | Na zajęciach pinujemy Terraform; OpenTofu czyta ten sam kształt pliku | Dlaczego to, a nie Bicep albo CloudFormation? | Jak wygląda nagłówek pliku? | „Wybór jest zrobiony. Otwieramy plik od bloku, który mówi, którego narzędzia użyć." |
| 9 | Blok terraform wskazuje narzędzie i plugin | Co musi być prawdą, zanim powstanie kolejka? | Kto rozmawia z API Azure? | „Blok nie tworzy kolejki. Mówi, który program i który plugin wolno uruchomić." |
| 10 | Provider rozmawia z API; core tylko układa plan | Dlaczego sam plik nie «wie», jak utworzyć Service Bus? | Gdzie w pliku stoją 10 i P14D? | „Plugin wykonuje. Wartości, których brakowało w portalu, stoją w resource." |
| 11 | Resource zapisuje kolejkę, którą ktoś kliknął | Jak domknąć audyt z otwarcia? | Skąd resource weźmie namespace, którego ten plik nie tworzy? | „Trzy wartości z audytu są w pliku. Namespace już jest — ktoś inny go utworzył." |
| 12 | Data source czyta to, czego ten plik nie tworzy | Czym różni się odczyt od deklaracji? | Jak resource dostaje identyfikator namespace? | „Data nie tworzy. Oddaje wartość, do której resource się odwołuje." |
| 13 | Odwołanie do `.id` ustawia kolejność, nie miejsce w pliku | Jak HCL wyraża zależność? | Skąd narzędzie wie, że ta deklaracja to ta kolejka w Azure, a nie druga? | „Odwołanie łączy bloki. Nie mówi jeszcze, który obiekt w subskrypcji już jest tą kolejką." |
| 14 | Stan wiąże adres w pliku z kolejką w Azure | Po co jest plik stanu? | Co zrobimy z trzema poprawkami do tego pliku? | „Bez stanu następne uruchomienie chce utworzyć drugą kolejkę. Z stanem widać, co plik już posiada." |
| 15 | Trzy poprawki do pliku, jedna wraca do clickops | Którą zmianę wpuszczamy dziś? | Co zapamiętać? | „Szukamy poprawki, która nie wymazuje wiadomości i nie oddaje własności kolejki." |

Test: slajd 11 bez tabeli z slajdu 2 jest pusty. Slajd 7 da się opowiedzieć bez Terraformu — i tak ma być, bo wybór narzędzia jeszcze nie zapadł. Slajd o znakach planu z wersji obecnej da się wstawić w dowolne miejsce; dlatego wypada.

## 4. Szkielet — 16 slajdów

Cel: da się skończyć. Po slajdzie 11 (resource) otwarcie jest domknięte. Slajdy 12–14 są resztą pliku, nie nowym rozdziałem. Jeśli sala jest wolna, ciąć 6 i 10, nie 11.

| # | Slajd | Min | Rola | Treść |
|---|---|---|---|---|
| 1 | Infrastructure as Code | — | tytuł | Podtytuł: „Od kliknięcia w portalu do pliku, który da się odtworzyć". Nie obiecywać wnętrza Terraformu |
| 2 | Runbook odtworzył kolejkę z innymi wartościami | 0–5 | problem | Most z W08, jedno zdanie. Potem clickops: kolejka `orders` utworzona w portalu z runbooka. Tabela trzech różnic zostaje (10/3, P14D/P7D, rola). `#cols`: wiemy, że kroków nie da się powtórzyć z tymi samymi wartościami; nie wiemy jeszcze, w jakim pliku te wartości zapisać |
| 3 | Plan wykładu | 5–6 | agenda | Sześć zdań, nie etykiet: clickops; plik jako stan docelowy; co daje i co psuje; CFN, ARM, Bicep i Google; dlaczego Terraform / OpenTofu; jeden plik od bloku `terraform` do stanu |
| 4 | Plik opisuje kolejkę, do której narzędzie ma doprowadzić | 6–9 | definicja | `#defblock` za Morrisem, rozdz. 1: praktyka opisywania infrastruktury w plikach, które są wersjonowane, przeglądane i wykonywane. Trzy wiersze mówione, nie osobny slajd ewolucji: klik (wartość w głowie), skrypt (kroki, drugie uruchomienie powtarza), deklaracja (stan docelowy). Jedno zdanie: deklaracja nie opisuje ścieżki |
| 5 | Drugie odtworzenie nie zgaduje TTL | 9–12 | zalety | Trzy punkty przywiązane do audytu. Przegląd widzi 3 → 10, zanim apply. Drugi przebieg dąży do P14D, nie do pamięci autora. Plik wchodzi w przegląd jak kod z W06. Żadnej listy „szybkość, powtarzalność, dokumentacja" |
| 6 | Zmiana nazwy w pliku może usunąć kolejkę z wiadomościami | 12–16 | wady | Cztery ceny, każda na `orders`. Zmiana `name` wymusza nowy zasób; 4 200 wiadomości i 6 konsumentów nie są w pliku. Stan jest drugą mapą: portal może się rozjechać (dryf — W10). Przerwany apply nie cofa tego, co już powstało; cytat z dokumentacji apply zostaje, bez osobnego slajdu. Pusta deklaracja nie znaczy „jak w portalu": domyślne wartości portalu w pliku nie stoją. `create_before_destroy` i znaki `-/+` — nie na slajdzie; jedno zdanie w notatkach |
| 7 | CFN, ARM i Bicep trzymają mapę u dostawcy; Google wykonuje Terraform | 16–21 | warianty | Jedna tabela, pięć wierszy, cztery kolumny: narzędzie, chmura, język, kto trzyma mapowanie. CloudFormation — stos AWS. ARM — wdrożenie w Azure, JSON. Bicep — język kompilowany do ARM, bez pliku stanu po naszej stronie (Azure jest źródłem prawdy; to nie znaczy, że zasób nie ma stanu). Deployment Manager — YAML i Jinja, wsparcie zakończone 1.04.2026, usługa do 30.06.2027. Infra Manager — wykonuje konfigurację Terraform, stan w Cloud Storage. Pointa tabeli jest w ostatniej kolumnie, nie w nazwach produktów. Nie wstawiać listy wersji Terraform obsługiwanych przez Infra Manager |
| 8 | Na zajęciach pinujemy Terraform; OpenTofu czyta ten sam kształt pliku | 21–25 | decyzja | Dwie obrony obok siebie. Bicep: zespół tylko w Azure, nie chcemy pliku stanu do przechowywania i naprawy. Terraform: laboratoria i W10 żyją przy pliku stanu; ten sam kształt pliku czyta Infra Manager; CloudFormation nie opisze kolejki w Azure. OpenTofu: bloki, które dziś piszemy, są wspólnym językiem. Nie mówić, że OpenTofu czyta stan z laboratorium — laboratorium pinuje Terraform `>= 1.6`, a FAQ OpenTofu mówi o stanie do plików z Terraform 1.5.x. Na slajdzie: pinujemy jedno narzędzie; dalsze funkcje się rozjeżdżają |
| 9 | Blok terraform wskazuje narzędzie i plugin | 25–28 | plik | `#codebox` tylko `terraform { required_version, required_providers }`. Bez backendu — backend jest W10 i laboratorium. `~> 4.0` jako zakres; lockfile jednym zdaniem, bez slajdu |
| 10 | Provider rozmawia z API; core układa plan | 28–30 | plik | `provider "azurerm" { features {} }`. Jedno zdanie zamiast tabeli CRUD: core czyta plik, stan i graf; provider tworzy, czyta, zmienia i usuwa przez API. Źródło: How Terraform works with plugins. Nie rozwijać RPC |
| 11 | Resource zapisuje kolejkę, którą ktoś kliknął | 30–34 | domknięcie otwarcia | `resource "azurerm_servicebus_queue" "orders"` z `max_delivery_count = 10` i TTL `P14D`. Rola nie wchodzi do tego bloku — to inny zasób; jedno zdanie, że zakres roli z audytu też musiałby być w pliku, inaczej wraca clickops. Obok skrócona tabela z slajdu 2: kolumna „po odtworzeniu" przestaje być jedyną pamięcią |
| 12 | Data source czyta to, czego ten plik nie tworzy | 34–36 | plik | `data "azurerm_servicebus_namespace" "shop"`. Data czyta, resource deklaruje. Namespace należy do kogoś, kto go już utworzył — most do W10, bez wykładu o podziale stanu |
| 13 | Odwołanie do `.id` ustawia kolejność, nie miejsce w pliku | 36–39 | składnia | Jedna linia: `namespace_id = data.azurerm_servicebus_namespace.shop.id`. Kolejność bloków w pliku nie tworzy krawędzi. Cykl odwołań zatrzymuje plan — jedno zdanie. Nie rysować czterech pudełek grupa → namespace → kolejka → rola |
| 14 | Stan wiąże adres w pliku z kolejką w Azure | 39–42 | mechanizm | Adres `azurerm_servicebus_queue.orders` → identyfikator w subskrypcji. Trzy funkcje jednym zdaniem: mapowanie, metadane zależności, cache. Utrata pliku stanu nie usuwa kolejki; następny plan chce utworzyć drugą. Plik bywa wrażliwy. Lock, backend, dryf, sekrety — W10, zapowiedziane jednym zdaniem |
| 15 | Trzy poprawki do pliku, jedna wraca do clickops | 42–44 | decyzja | Tylko fakty z pliku, który właśnie powstał. A: `name` z `orders` na `orders-v2`. B: zamiana resource kolejki na data source. C: zostawić 10 i P14D, rolę opisać osobnym resource, nie rozszerzać jej na namespace. Pytanie: którą wpuszczamy dziś, którą odkładamy, która oddaje własność |
| 16 | Dokumentacja i dalsza lektura | 44–45 | — | Morris; Terraform: settings, providers, resources, data sources, references, state; Microsoft Bicep overview; Google: deprecation Deployment Manager, Infra Manager; OpenTofu FAQ w notatkach, nie jako lektura obowiązkowa. Bez zadania na W10 |

### Budżet

| Blok | Min | Slajdy |
|---|---|---|
| Clickops | 5 | 2 |
| Agenda | 1 | 3 |
| IaC, zalety, wady | 10 | 4–6 |
| Pejzaż i wybór narzędzia | 9 | 7–8 |
| Jeden plik | 14 | 9–14 |
| Decyzja i źródła | 6 | 15–16 |

Slajd 15 ma 2 minuty w tym szkicu i jest ciasny. Jeśli pejzaż zje czas, decyzja schodzi do pytania na slajdzie wniosków, a slajd 15 wypada — **pod warunkiem że slajd 11 został pokazany**. Bez resource wykład jest znowu niedomknięty.

Cięcia, w tej kolejności: (a) slajd 10 do jednego zdania przy bloku `terraform`, (b) wady do trzech punktów, bez cytatu o rollbacku, (c) wiersz Deployment Manager mówiony, nie czytany. Nie skracać: tabeli clickops, powrotu tej tabeli w resource, kolumny „kto trzyma mapę", zdania o OpenTofu i stanie laboratorium.

## 5. Co umiera, co zostaje

| Element wersji 06.12.2026 | Los |
|---|---|
| Podtytuł o porównywaniu konfiguracji ze stanem | Wypada. To jest slajd 14, nie obietnica całego wykładu |
| Tabela ewolucji na osobnym slajdzie | Trzy zdania na slajdzie definicji |
| Slajd „trzy źródła" jako osobne pojęcie | Wraca przy stanie, już na napisanym pliku: konfiguracja to resource, odczyt to data i provider, stan to mapa |
| Graf z czterech pudełek | Jedna linia `.id` |
| Tabela CRUD | Jedno zdanie przy providerze |
| Slajd lockfile i `~> 4.0` | Jedna linia w bloku `terraform` |
| Znaki planu `+ ~ -/+ -` | Nie na slajdzie. W notatkach, przy wadzie o zmianie nazwy |
| Slajd zastąpienia i migracji wiadomości | Wada na slajdzie 6, jedno zdanie. Procedura podwójnej wysyłki — notatki, nie wykład |
| Slajd `moved` | Wypada. Adres w stanie jest tematem W10, gdy ktoś zapyta |
| Slajd częściowego apply | Cytat zostaje jako jedna wada. Procedura „popraw, nowy plan" — notatki |
| ARM what-if | Jedno zdanie przy Bicep: podgląd jest, pliku stanu nie ma. Tabela typów zmian wypada |
| OIDC | Wypada. Tożsamość wykonawcy była w W07; tu nie domyka clickops |
| Przypadek A–D z `moved` i 1,8% | Zastąpiony trzema poprawkami do pliku. Liczba 4 200 zostaje jako wada, nie jako rachunek na koniec |
| Trzy różnice w kolejce | Zostają. Są osią |

## 6. Ustalenia do slajdów — sprawdzone 13.12.2026

Na slajd wolno wziąć tylko to, co da się powiedzieć jednym zdaniem i ma źródło. Reszta zostaje w tym planie.

| Fakt | Źródło | Na slajdzie |
|---|---|---|
| Deployment Manager: wsparcie zakończone 1.04.2026; usługa działa do 30.06.2027; nowi użytkownicy blokowani od 30.06.2026; następca to Infra Manager | [Deployment Manager deprecation](https://docs.cloud.google.com/deployment-manager/docs/deprecations), aktualizacja 2026-12-10 | Tak: wygaszenie i nazwa następcy. Nie: procedura migracji DM Convert, tabela feature comparison |
| Infra Manager wykonuje konfigurację Terraform; stan trzyma w Cloud Storage; podgląd to preview planu | [Terraform and Infrastructure Manager](https://cloud.google.com/infrastructure-manager/docs/overview) | Tak: „wykonuje Terraform". Nie: lista wersji 1.2.3–1.5.7. Wygląda na nieaktualną wobec laboratorium (`>= 1.6`) i zestarzeje slajd |
| Bicep kompiluje się do szablonu ARM; Azure jest źródłem prawdy; nie ma pliku stanu do przechowywania i naprawy; what-if pokazuje zmiany przed wdrożeniem | [What is Bicep?](https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/overview), aktualizacja 2026-12-08 | Tak, z dopowiedzeniem: brak pliku stanu nie znaczy, że zasób nie ma stanu. Nie: składnia Bicep obok HCL |
| OpenTofu czyta istniejący stan utworzony Terraformem do wersji 1.5.x. Język dalej się rozjeżdża (`language`, pliki `.tofu`) | [OpenTofu FAQ](https://opentofu.org/faq/), [Language and Compatibility Settings](https://opentofu.org/docs/language/settings/) | Na slajdzie tylko: pinujemy jedno narzędzie; kształt pliku z dzisiejszego wykładu jest wspólny. Zgodności stanu z laboratorium nie obiecywać |
| Terraform: blok `terraform`, provider, resource, data source, odwołania jako krawędź grafu, trzy funkcje stanu, brak rollbacku częściowego apply | Dokumentacja już cytowana w `PLAN-zsr-w09.md` (01.12 i 06.12.2026) | Tak, w zakresie szkieletu. Przed zapisem `.typ` sprawdzić jeszcze raz strony language, jeśli składnia bloku się zmieni |

CloudFormation na slajdzie: stos jest mapą po stronie AWS, język to JSON albo YAML, narzędzie nie opisze kolejki w Azure. Przed slajdem sprawdzić stronę „What is AWS CloudFormation" i nie dopisywać change setów — to odpowiednik planu, a wykład już nie uczy znaków planu.

## 7. Most do laboratorium i do W10

Laboratorium (`labs/8-terraform.tex`, szkic `main.tf`) zaczyna od modułu, zmiennych i zdalnego stanu. Wykład tego nie powtarza. Student ma wyjść umiejąc przeczytać nagłówek, resource i odwołanie. `variable`, `output`, `module`, `backend` — laboratorium. Jedno zdanie na slajdzie 9: backend w pliku laboratoryjnym jest, na wykładzie go nie otwieramy.

W10 zostaje wykładem o właścicielu i zegarze. Dostaje z W09: plik, resource, data, stan jako mapę, zapowiedź dryfu i locka. Nie dostaje: znaków planu, `moved`, serialu. Plan narracji W10 (`PLAN-zsr-w10-narracja.md`) mówi, żeby nie robić tam porównania z Bicep. Słusznie — to porównanie należy tutaj, zanim wybór narzędzia zostanie założony.

## 8. Rejestr

- Clickops raz po angielsku, dalej „klikanie w portalu" albo „clickops", konsekwentnie jedno.
- Definicja IaC: Morris, jedno zdanie, potem przykład kolejki, potem cena na slajdzie 6. Nie mieszać zalet z definicją.
- Tytuły mówią, co dzieje się z kolejką. „Zalety" i „wady" są rolą slajdu, nie tytułem.
- Bez figury „X, nie Y". Dlatego nie „Bicep nie ma stanu", tylko „Bicep nie trzyma osobnego pliku mapy; prawdę trzyma Azure".
- Rejestr notatek, gdy powstaną: „my" i bezosobowość w definicji.

## 9. Kryteria, zanim ktokolwiek ruszy `.typ`

- [ ] Podtytuł nie zakłada Terraformu.
- [ ] Słowo clickops pada na slajdzie problemu, przy portalu, nie przy definicji narzędzia.
- [ ] Slajd resource pokazuje 10 i P14D z tabeli otwarcia. Bez tego wykładu nie da się skończyć w połowie.
- [ ] Zalety i wady są o tej kolejce. Zero listy haseł.
- [ ] Pejzaż to jedna tabela. Pointa jest w kolumnie „kto trzyma mapę".
- [ ] Bicep jest nazwane jako druga obrona, nie jako gorszy produkt.
- [ ] OpenTofu nie jest obiecany jako czytnik stanu z laboratorium.
- [ ] Lista wersji Infra Manager nie wchodzi na slajd.
- [ ] Jeden plik rośnie od slajdu 9 do 14. Żaden z tych slajdów nie wprowadza drugiej kolejki ani drugiego narzędzia.
- [ ] `moved`, znaki planu, CRUD, what-if i OIDC nie mają własnych slajdów.
- [ ] Przypadek da się rozstrzygnąć bez slajdu, którego student nie widział.
- [ ] W10 i laboratorium nie są powtórzone.
- [ ] Po przyszłym przepisaniu: notatki 0–45, trzy pytania kontrolne, README, `nix build`. Ten plan sam buildu nie wymaga.

## 10. Ryzyka

| Ryzyko | Reakcja |
|---|---|
| Pejzaż zamienia się w katalog produktów | Czytać tylko ostatnią kolumnę. Nazwa narzędzia jest etykietą wiersza |
| Student chce zobaczyć `terraform plan` | Jedno zdanie: plan jest podglądem różnicy, zanim apply. Znaki — laboratorium, jeśli w ogóle |
| Slajd wad brzmi jak zniechęcenie do IaC | Wada jest ceną wyboru z slajdu 8, nie puentą wykładu. Po wadach idzie pejzaż, nie rezygnacja |
| OpenTofu zjada dyskusję o licencji | Licencja BUSL nie jest tematem tego wykładu. Jedno zdanie w notatkach, zero na slajdzie, dopóki prowadzący nie poprosi |
| 16 slajdów znowu się nie kończy | Lądowanie jest na slajdzie 11. Slajdy 12–14 to ten sam plik, nie nowy akt. Przy poślizgu ciąć 10 i 15, nie 11 |
| Nakładka z W10 | Suchy stan jako mapa — tutaj. Kto wolno go zapisać i co z portalem — W10 |

## 11. Status

Wdrożone 13.12.2026. `zsr-w09.typ` przepisany, `notes/zsr-w09.md` przepisane, README zaktualizowane, PDF ma 17 stron przy 17 slajdach.

### Korekta przy wdrożeniu

- **17 slajdów, nie 16.** Doszedł slajd „Co zapamiętać przed następną zmianą" przed bibliografią — konwencja kursu wymaga wniosków i pytania sprawdzającego. Przypadek przeniesiono na 41–43 min, wnioski na 43–44, źródła na 44–45.
- **Tytuły skrócone do jednej linii (ok. 50 znaków).** Dłuższe wchodziły na pasek nagłówka `typslides` i nachodziły na tło. Zmienione: slajd 2 („Runbook odtworzył kolejkę z innymi wartościami"), 4 („Plik opisuje kolejkę docelową"), 6 („Plik może wymienić kolejkę z wiadomościami"), 7 („Mapę trzyma dostawca albo plik stanu"), 8 („Na zajęciach pinujemy Terraform"), 13 („Odwołanie do `.id` ustawia kolejność wykonania").
- **Druga korekta — 13.12.2026: koniec aforyzmów.** Usunięto puenty i figury w stylu „X, nie Y" oraz zdania filozoficzne („liczba z portalu jest decyzją właściciela, a backend jest usługą", „czego nie ma w pliku, tego nie ma w diffie", „mapę trzyma dostawca albo wasz plik stanu"). Zastąpione twierdzeniami technicznymi z przykładu. Wnioski to lista faktów, nie sentencji.
- **Slajd 13 bez figury „X, nie Y".** Zamiast „ustawia kolejność, nie miejsce w pliku" — „ustawia kolejność wykonania"; przeciwstawienie zostało w punktach.
- **Slajd 2 wymagał skrócenia** (przepełnienie o jedną stronę): krótszy sygnał, nagłówek „Przed" zamiast „Przed migracją", krótsze bloki „Co wiemy / Czego nie wiemy".
