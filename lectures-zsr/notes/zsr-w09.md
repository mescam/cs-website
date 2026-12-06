# ZSR 09 — Infrastructure as Code

Budżet: 45 minut, w tym dyskusja. Jest to plan prowadzenia; nie zmierzono go próbą czasową. Tytuł i bibliografia bez osobnych bloków czasowych. Wszystkie dane liczbowe przypadku są dydaktyczne. Fragmenty kodu na slajdach służą analizie; pominięcia opisano przy przykładach.

## Przebieg

### Jak opowiedzieć ten wykład

Utrzymaj jeden łańcuch przyczynowy i wracaj do tej samej kolejki `orders`: po awarii ręczny runbook odtwarza kolejkę z innymi parametrami; deklaracja zapisuje wartości; core porównuje je ze stanem i odczytem API; provider realizuje operacje CRUD; plan ujawnia, że zmiana nazwy oznacza utworzenie i usunięcie zasobu; decyzja o migracji wynika z wiadomości i konsumentów. Nie prowadź wykładu jako przeglądu poleceń Terraform. Polecenia są jedynie sposobem zobaczenia tej sekwencji.

Przy przejściu od core do providera można użyć krótkiej formuły: „Core nie wie, jak utworzyć kolejkę. Wie, jaki stan chcemy osiągnąć i co ma w state; provider zna Service Bus i wywołuje jego API”. Doprecyzuj, że core również buduje graf, plan i komunikuje się z providerem przez protokół pluginów — skrót „Terraform nic nie wie” oznacza, że core nie implementuje semantyki każdego zasobu.


| Minuty | Slajdy / temat i sposób prowadzenia |
|---|---|
| 0–2 | Domknięcie W08. Wykład 8 zakończył się pytaniem: co odtworzy kolejkę orders po awarii środowiska i skąd będziemy wiedzieć, że wyszła identyczna? Odpowiedź z sali jest zwykle jedna z dwóch: „backup" albo „ten sam skrypt". Obie są częściowe — backup przywraca dane, a konfiguracja zostaje w głowie autora; skrypt odtwarza wyłącznie to, co w nim zapisano. W09 pokazuje, czego brakowało: deklaracji i stanu, z którymi można porównać rzeczywistość. |
| 2–5 | Problem: środowisko po awarii strefy odtworzone w drugim regionie, kolejka utworzona ręcznie z runbooka. Tabela trzech różnic (max_delivery_count, TTL, zakres roli) i ich skutków. Hipotezy studentów zapisujemy na tablicy i nie rozstrzygamy — wrócą przy planie i przy stanie. Podkreślić: runbook podaje kroki, a wartości parametrów zostały w głowie autora, więc nie ma czego porównać. |
| 5–6 | Agenda. |
| 6–9 | Definicja IaC (Morris, rozdz. 1) i tabela „skrypt vs deklaracja". Ważne zdanie: deklaracja nie opisuje ścieżki dojścia, opisuje stan docelowy. Zapytać, czy `kubectl apply -f` z W03 jest deklaracją — tak, i to jest pomost do planu: w klastrze rekonsyliację robi kontroler, poza klastrem trzeba ją policzyć. |
| 9–11 | Ewolucja: ręcznie → skrypt → deklaracja i stan → plan w przeglądzie. Bez dat. Morał: każdy etap usuwa inną klasę błędów; runbook nie umiera, zmienia rolę na procedurę awaryjną. |
| 11–14 | Trzy źródła informacji: konfiguracja, stan, odczyt API; przepływ do planu i apply. Tu rozstrzygamy pierwszą hipotezę z tablicy: brakowało stanu, więc nie było czym porównać. Wspomnieć, że rozjazd stanu i odczytu to dryf — W10. |
| 14–16 | Graf zależności: odwołanie do `.id` tworzy krawędź; kolejność w pliku nie ma znaczenia; zasoby bez wspólnej krawędzi powstają równolegle. Pułapka: kolejka istnieje, ale rola jeszcze się propaguje — zasób gotowy nie znaczy usługa gotowa. |
| 16–18 | Przejście od grafu do wykonania: Terraform Core liczy plan i zleca operacje; provider implementuje odczyt i zmiany w konkretnym API. Użyj krótkiej formuły „Core nie wie, jak utworzyć kolejkę — provider zna Service Bus”. Potem pokaż CRUD. `Read` zasila porównanie wartości; zmiana wersji providera może zmienić wynik planu, więc sprawdzamy ją osobno. |
| 18–21 | Provider: `~> 4.0` wyznacza zakres wersji; lock pinuje wersję i hash; `init -upgrade` to zmiana z planem. Krótko: provider to zależność jak biblioteka, tylko z uprawnieniami do chmury. |
| 21–25 | Plan: cztery znaki `+`, `~`, `-/+`, `-`; podsumowanie liczy replace jako add + destroy. `plan -out` i `show` jako przedmiot przeglądu; `apply` z pliku nie planuje ponownie. Zapowiedzieć `validate` (sprawdza składnię, nie usługi zdalne) — szczegóły w ustaleniach. |
| 25–28 | Zastąpienie: zmiana `name` i `namespace_id` wymusza nową kolejkę. Plan nie widzi wiadomości ani konfiguracji konsumentów. `create_before_destroy` nie przenosi danych. Bezpieczna droga w czterech krokach. |
| 28–32 | Stan: mapowanie, metadane zależności, cache. Utrata stanu nie usuwa zasobu — po prostu przestajemy wiedzieć, że istnieje. `import` i `moved` odtwarzają mapowanie; dane wracają tylko z backupu. Stan i zapisany plan jako artefakty wrażliwe. |
| 32–34 | `moved`: przenosi adres, a zasób zostaje; plan bez `destroy`; właściwości nadal muszą się zgadzać. To odpowiedź na zmianę A z przypadku — studenci zwykle widzą ją pierwszy raz. |
| 34–36 | Apply nie jest transakcją: przepływ częściowy, cytat z dokumentacji, procedura „popraw, nowy plan, apply". Odnieść do W06: to ta sama zasada, co przy nieudanym wdrożeniu w klastrze. |
| 36–38 | Chmura: what-if jako prognoza; typy zmian; `reference()` nierozwiązane, więc fałszywe „zmieni się"; uprawnienia jak przy wdrożeniu. |
| 38–39 | Chmura: tożsamość federacyjna. `id-token: write`, poświadczenie ufa repozytorium i gałęzi, rola ograniczona, ślad w logu aktywności. W07–W08 mówiły o granicach uprawnień; tu widzimy, kto je wykonuje. |
| 39–42 | Przypadek: cztery zmiany w planie. Decyzja po dyskusji, rozwiązanie z sekcji niżej. |
| 42–44 | Pięć wniosków (w tym chmurowy) i pytanie kontrolne. |
| 44–45 | Dokumentacja użyta w wykładzie; wskaż opcjonalne dalsze lektury, ale nie zadajemy przygotowania na W10. |

Blok pokrywa ciągły przedział 0–45. Budżet bazowy przedmiotu (5 min problemu, 1 min agendy, 30 min pojęć i mechanizmów, 3 min wariantów chmurowych, 3 min przypadku, 3 min podsumowania i dokumentacji) traktujemy jako proporcję: dyskusja przeplata się przez cały wykład.

## Objaśnienia i założenia

- Core i provider: Terraform core zna konfigurację, stan, graf zależności i plan, ale nie implementuje semantyki każdego typu zasobu; provider implementuje go i rozmawia z API dostawcy. `Read` odczytuje bieżące właściwości, które core może porównać. Szczegóły protokołu RPC są poza zakresem wykładu. Aktualizacja providera może zmienić wynik planu, dlatego wersja providera też podlega przeglądowi.

- Incydent otwarcia jest dydaktyczny, mechanizm — z dokumentacji. Runbook odtworzył kolejkę „podobną", bo wartości parametrów były w głowie autora, a nie w pliku. Trzy różnice wybrano tak, żeby każda miała inny skutek: `max_delivery_count` zmienia zachowanie DLQ (widoczne w metrykach z W05), TTL zmienia trwałość danych (widoczne przy odtwarzaniu), zakres roli zmienia bezpieczeństwo (widoczne w W07).
- Kolejka `orders` zostaje tą samą kolejką: nazwy `orders-api`, `orders-worker`, `orders` i `namespace shop` nie zmieniają się między wykładami.
- Wszystkie fragmenty HCL są fragmentami. Namespace, grupa zasobów i tożsamość nie są tworzone na sali. Provider `~> 4.0` to przykład zakresu wersji; nie jest rekomendacją konkretnego wydania.
- Skrót planu jest zgodny z konwencją Terraform: `+` create, `~` update in place, `-/+` replace, `-` destroy; podsumowanie liczy replace jako add + destroy, więc „2 to add, 1 to change, 2 to destroy" odpowiada czterem blokom (audit, orders, legacy, tmp).
- Rachunek w przypadku jest dydaktyczny: 1,8% z 4 200 wiadomości ≈ 76 wiadomości miesięcznie przekracza 5 prób dostarczenia. To rząd wielkości; wartość zależy od profilu błędów.
- `moved` nie działa „wstecz": jeśli zasób zdalny ma inną nazwę niż deklaracja, przeniesienie adresu nie zmieni nazwy zdalnej — to osobna zmiana, która wymusi zastąpienie.

## Rozwiązanie przypadku

- **A — `moved` (etykieta `orders` → `incoming`):** zatwierdzić. Plan nie powinien zawierać `destroy`; zmienia się adres w konfiguracji, a zasób zostaje. Warunek: w tej samej porcji nie ma innych zmian właściwości.
- **B — `max_delivery_count` 10 → 5:** zmiana w miejscu i odwracalna, ale przenosi do DLQ ok. 76 wiadomości miesięcznie wcześniej. Zatwierdzić po dodaniu alertu na przyrost DLQ i po ustaleniu, kto czyta DLQ. Nie w tym samym oknie co C, bo wtedy nie wiadomo, która zmiana wywołała efekt.
- **C — `name` `orders` → `orders-v2`:** zatrzymać. Plan pokaże `1 to add, 1 to destroy`, ale nie pokaże 4 200 wiadomości ani 6 konsumentów. Potrzebna migracja: nowa kolejka, podwójna wysyłka, opróżnienie starej, przełączenie konsumentów, usunięcie starej po oknie.
- **D — zakres roli `kolejka` → `namespace`:** odrzucić. To rozszerzenie uprawnień: worker zyska prawo do usuwania innych kolejek. Poprawka: rola na konkretnej kolejce.

Kryterium porządkujące: **liczba wiadomości i zakres uprawnień**. Plan z jedną linią `-/+` jest groźniejszy niż plan z dziesięcioma `~`.

## Ustalenia z dokumentacji — sprawdzone 01.12.2026 i 06.12.2026

Te fakty są zależne od wersji narzędzi, dlatego nie wszystkie wchodzą na slajdy. Przed kolejnym semestrem sprawdzić ponownie.

**Podział Terraform core / provider** (HashiCorp, *How Terraform works with plugins*): Terraform Core czyta konfigurację, zarządza state, buduje graf zasobów, wykonuje plan i komunikuje się z pluginami przez RPC. Provider działa jako plugin i odpowiada za uwierzytelnienie oraz implementację zasobów i data sources dla konkretnego API. W dokumentacji SDKv2 standardowy cykl zasobu opisuje operacje create, read, update i delete. Źródło: [How Terraform works with plugins](https://developer.hashicorp.com/terraform/plugin/how-terraform-works).

**Terraform — Purpose of state:** stan pełni trzy funkcje: mapuje adresy konfiguracji na identyfikatory obiektów zdalnych, przechowuje metadane (m.in. zależności potrzebne przy usuwaniu, gdy konfiguracja już nie istnieje) i cache atrybutów dla wydajności; przy każdym planie i apply stan jest domyślnie odświeżany. Jeden obiekt zdalny nie może być przypisany do dwóch adresów — przy imporcie trzeba pilnować unikalności.

**Terraform — plan:** `-out=FILE` zapisuje plan; zapisane plany to „potentially-sensitive artifacts" — mogą zawierać wartości wrażliwe nawet wtedy, gdy w terminalu są zamaskowane. `-detailed-exitcode` zmienia kody wyjścia: 0 = brak różnic, 1 = błąd, 2 = różnice obecne (bramka w pipeline).

**Terraform — apply:** po błędzie „Terraform does not automatically roll back a partially-completed apply"; stan zostaje zaktualizowany o wykonane operacje, a infrastruktura może być w stanie niezgodnym z konfiguracją. Apply z zapisanym planem nie planuje ponownie i nie pyta o zatwierdzenie — plik traktowany jest jako zgoda.

**Terraform — validate:** sprawdza składnię i spójność konfiguracji (nazwy atrybutów, typy), nie sprawdza usług zdalnych, stanu ani API providerów.

**Terraform — moved:** `from` i `to`; Terraform sprawdza stan pod starym adresem, przenosi obiekt pod nowy i planuje bez niszczenia. Parametry innych właściwości nadal muszą się zgadzać z konfiguracją.

**AzureRM — azurerm_servicebus_queue:** zmiana `name` oraz `namespace_id` „forces a new resource to be created". `max_delivery_count` steruje momentem automatycznego przeniesienia do DLQ, domyślnie 10. `requires_duplicate_detection`, `requires_session` i `partitioning_enabled` również wymuszają nowy zasób.

**Microsoft — what-if:** przewiduje zmiany i nie modyfikuje istniejących zasobów; typy zmian: Create, Modify, Delete (tylko w trybie complete), NoChange, Deploy, Ignore. What-if nie rozwiązuje funkcji `reference()` — za każdym razem zgłasza zmianę. Wymaga tych samych uprawnień co wdrożenie. `ValidationLevel` (Azure CLI 2.76.0+, PowerShell 13.4.0+) określa głębokość walidacji.

**Microsoft — OIDC z GitHub Actions:** poświadczenie federacyjne na aplikacji Entra lub tożsamości zarządzanej ufa tokenom GitHub Actions; workflow potrzebuje `id-token: write` i sekretów `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`; nie przechowuje się sekretu klienta. W publicznych repozytoriach zalecane sekrety środowiska z zatwierdzeniem.

**Kief Morris, _Infrastructure as Code_, 3. wyd.:** spis treści — cz. I „What Is Infrastructure as Code?" (rozdz. 1), cz. II m.in. „Designing Deployable Infrastructure Stacks" i „Designing Infrastructure Code Libraries", cz. III „Changing Existing Infrastructure". Strona książki podaje tytuły rozdziałów bez numeracji; w bibliografii cytujemy samą książkę jako opcjonalną lekturę uzupełniającą.

## Pytania kontrolne

1. **Dlaczego zmiana nazwy kolejki kończy się w planie jako `add` + `destroy`, a nie `change`?** — Provider deklaruje, że `name` wymusza nowy zasób. Terraform nie umie zmienić nazwy istniejącej kolejki, więc tworzy nową i usuwa starą; plan pokazuje `-/+`, a podsumowanie liczy to jako jedną pozycję `add` i jedną `destroy`. Wniosek: nazwa zasobu jest tożsamością; zmiana nazwy tworzy nowy zasób.
2. **Apply przerwał się po utworzeniu kolejki, na nadawaniu roli. Co jest w stanie, a co w chmurze?** — Kolejka istnieje, rola nie została nadana; stan zawiera zaktualizowane informacje o utworzonym zasobie. Terraform nie cofa operacji. Kolejny krok: usunąć przyczynę (uprawnienia), wygenerować nowy plan, przeczytać go i zastosować. Plan pokaże tylko brakującą rolę.
3. **Dwaj inżynierowie uruchamiają apply na tym samym stanie lokalnym. Co się psuje i co to zmienia w projekcie?** — Oba procesy czytają ten sam stan, oba mogą utworzyć lub zmienić ten sam zasób; jeden nadpisze stan drugiego, więc mapa przestaje odpowiadać rzeczywistości. Rozwiązanie: stan zdalny z blokadą — temat W10.

## Czy da się to wygłosić w 45 minut?

W tej wersji — pod warunkiem, że nie omawia się każdego bulletu osobno. Jest 19 slajdów, z czego 10–14 to pięć gęstych slajdów mechanizmu; największe ryzyko nie leży w liczbie stron, tylko w skokach między HCL, planem, state, OIDC i ARM what-if. Trzy minuty na przypadek to mało, jeśli cała grupa ma uzasadnić cztery decyzje. Przy próbie ustnej warto zmierzyć szczególnie bloki 11–21 i 39–42.

Proponowana narracja do prowadzenia:

1. Otwórz pytaniem z W08. Zamiast prezentować od razu definicję IaC, poproś o diagnozę: dlaczego runbook utworzył kolejkę o innych ustawieniach? Utrzymaj trzy różnice na widoku.
2. Po definicji i krótkiej ewolucji przejdź do trzech źródeł: konfiguracja, state, odczyt API. To właściwy moment na „core nie zna Service Bus” — core organizuje porównanie i plan.
3. Narysuj ciąg: odwołania w HCL → graf Core → plan → operacje providera → API. Zatrzymaj się przy `Read`: co provider odczyta, to Terraform może porównać. Nie ucz detali protokołu RPC.
4. Zrób jedno przejście przez plan i przypnij znaki `+`, `~`, `-/+`, `-` do zasobów z przykładu. Przy `-/+` dopytaj, gdzie są wiadomości — to prowadzi do migracji i decyzji.
5. Pokaż state i `moved` jako dwie różne rzeczy: state wiąże adres z ID; `moved` zmienia adres tej samej kolejki. Nie wchodź w backendy i blokady — są tematem W10.
6. Zamknij mechanizm awarią w połowie apply: odczytaj slajd, zapytaj „co już się zmieniło?” i poproś o nowy plan. Dopiero potem pokaż what-if oraz tożsamość w chmurze jako zastosowanie tych samych pytań.
7. Zostaw pełne 5 minut na przypadek, skracając w razie potrzeby tabelę ewolucji i listę typów ARM what-if. Nie skracaj dyskusji decyzji A–D.

Wniosek redakcyjny: wykład ma spójny przykład i sensowną oś, ale 19 slajdów to górna granica dla tej liczby nowych pojęć. Próba ustna powinna rozstrzygnąć, czy skrócić historyczny slajd 5 albo wydzielić ARM what-if do krótkiej wzmianki. Na razie pozostawiono oba elementy, bo wspierają kontekst i obowiązkowy wątek chmurowy.

## Kontrola czasu

Przy opóźnieniu cięcie w kolejności: (1) tabela ewolucji do trzech wierszy, (2) lista poleceń na slajdzie planu do `plan -out` i `apply`, (3) omówienie wszystkich typów zmian what-if — zostawić `reference()`. Nie skracamy: slajdu z czterema znakami planu (rozstrzyga przypadek), slajdu o danych poza planem i samego przypadku. Otwarcie (0–2) można ścisnąć do jednej minuty, ale nie usuwać — spina pytanie z W08.
