#import "@preview/typslides:1.3.2": *
#import "zsr-theme.typ": *
#import emoji: cloud

#show: typslides.with(
  ratio: "16-9", theme: kolor-pp, font: "DejaVu Sans", font-size: 20pt,
  show-progress: true, show-page-numbers: true,
)
#set text(lang: "pl")

#front-slide(
  title: "Infrastructure as Code",
  subtitle: [Jak Terraform porównuje konfigurację ze stanem i zmienia infrastrukturę],
  authors: "mgr inż. Jakub Woźniak",
  info: [Zarządzanie Systemami Rozproszonymi · Semestr zimowy 2026/27],
)

#slide(title: [Po odtworzeniu kolejka ma inne ustawienia])[
  #alertblock[Sygnał][
    Po awarii strefy środowisko odtworzono w drugim regionie. Kolejkę orders
    utworzono ręcznie z runbooka — deklaracji nie było. Audyt z 27.11 porównał
    ją z ustawieniami sprzed migracji.
  ]

  #data-table(4,
    [Atrybut], [Przed migracją], [Po odtworzeniu], [Skutek],
    [max_delivery_count], [10], [3], [DLQ po trzeciej próbie],
    [default_message_ttl], [P14D], [P7D], [wiadomości wygasają],
    [Zakres roli], [kolejka], [namespace], [uprawnienia szersze],
  )

  #cols[
    #exblock[Co wiemy][Runbook podaje kroki, a wartości zostały w głowie autora.]
  ][
    #alertblock[Czego nie wiemy][Czym odtworzyć kolejkę identycznie.]
  ]
]

#slide(title: [Plan wykładu])[
  - Definicja: infrastruktura jako tekst do przeglądu.
  - Trzy źródła informacji: konfiguracja, stan, odczyt API.
  - Odwołania i graf zależności.
  - Core, provider i operacje na zasobach.
  - Cztery rodzaje działań w planie i dane poza planem.
  - #cloud Kto liczy plan i kto wykonuje apply.
  - Przypadek: które linie planu zatrzymują wdrożenie.
]

#slide(title: [Zapisujemy stan docelowy zamiast listy kroków])[
  #defblock[Definicja][
    Infrastructure as Code to praktyka opisywania infrastruktury w plikach
    tekstowych, które są wersjonowane, przeglądane i wykonywane przez
    narzędzie — zamiast tworzenia zasobów ręcznie w portalu.
  ]

  #data-table(3,
    [Pytanie], [Skrypt], [Deklaracja],
    [Drugie uruchomienie], [powtarza kroki], [dąży do stanu],
    [Co się zmieni?], [wiadomo z kodu], [widać w planie],
    [Zmiana ręczna w portalu], [nadpisze albo pominie], [plan pokaże różnicę],
  )

  - Deklaracja nie opisuje ścieżki dojścia — opisuje stan, do którego
    narzędzie ma doprowadzić.

  #src[#link("https://infrastructure-as-code.com/book/")[Kief Morris, _Infrastructure as Code_, 3. wyd., rozdz. 1 „What Is Infrastructure as Code?"]]
]

#slide(title: [Plan pozwala przejrzeć zmianę przed wykonaniem])[
  #data-table(3,
    [Sygnał], [Rozwiązanie], [Co zostaje zespołowi],
    [Wiedza w jednej głowie], [Runbook i uprawnienia], [Aktualność procedury],
    [Runbook rośnie i rozjeżdża się], [Skrypt z poleceniami], [Kolejność i warunki w kodzie],
    [Skrypt uruchomiony dwa razy], [Deklaracja i stan], [Utrzymanie mapowania],
    [Dwie zmiany naraz], [Plan w przeglądzie], [Decyzja o zatwierdzeniu],
  )

  - Każdy etap usuwa inną klasę błędów; żaden nie usuwa odpowiedzialności
    za wynik wdrożenia.

  #src[#link("https://infrastructure-as-code.com/book/")[Kief Morris, _Infrastructure as Code_, 3. wyd., cz. III „Changing Existing Infrastructure"]]
]

#slide(title: [Core porównuje konfigurację, stan i odczyt API])[
  #data-table(3,
    [Źródło], [Przykład], [Rola],
    [Konfiguracja], [`name = "orders"`], [intencja zespołu],
    [Stan], [adres zasobu → zdalne ID], [powiązanie z obiektem],
    [Odczyt API], [bieżąca kolejka i właściwości], [rzeczywistość widziana przez providera],
  )

  #flow[Konfiguracja + stan + odczyt API][Plan][Apply]

  - Plan porównuje trzy źródła; rozjazd stanu i odczytu to dryf — W10.
  - Bez stanu narzędzie nie wie, co już istnieje, i proponuje utworzenie
    drugiej kolejki.

  #src[#link("https://developer.hashicorp.com/terraform/language/state/purpose")[Terraform — Purpose of state]]
]

#slide(title: [Odwołania do zasobów tworzą graf zależności])[
  #flow[Grupa zasobów][Namespace][Kolejka orders][Rola odbiorcy]

  - Odwołanie do `.id` tworzy krawędź grafu; kolejność w pliku nic nie znaczy.
  - Zasoby bez wspólnej krawędzi powstają równolegle.
  - Kolejka istnieje, ale aplikacja nie jest gotowa: brakuje roli, propagacji
    uprawnień i konfiguracji konsumenta.
  - Cykl odwołań zatrzymuje plan na etapie walidacji.

  #src[#link("https://developer.hashicorp.com/terraform/language/expressions/references#named-values-and-dependencies")[Terraform — Resource dependencies]]
]

#slide(title: [Provider wykonuje operacje wywołane przez core])[
  #flow[Terraform core: graf i plan][Provider: operacje CRUD][API dostawcy]

  #data-table(3,
    [Operacja], [Co robi provider], [Kiedy core ją zleca],
    [Create], [wywołuje API i zapisuje ID], [plan ma `+` lub `-/+`],
    [Read], [odczytuje bieżące właściwości], [każdy plan i apply],
    [Update], [zmienia właściwości w miejscu], [plan ma `~`],
    [Delete], [usuwa zasób zdalny], [plan ma `-`],
  )

  - Core nie wie, jak utworzyć kolejkę; wie tylko, że konfiguracja i stan się różnią.
  - Schemat zasobu i wywołania API są w providerze, stąd jego osobny cykl wersji.

  #src[#link("https://developer.hashicorp.com/terraform/plugin/how-terraform-works")[Terraform — How Terraform works with plugins]]
]

#slide(title: [Lock przypina wersję providera])[
  #codebox[
    ```hcl
    terraform {
      required_providers {
        azurerm = { source = "hashicorp/azurerm", version = "~> 4.0" }
      }
    }
    provider "azurerm" { features {} }
    ```
  ]

  - `~> 4.0` wyznacza zakres wersji; konkretną wersję i hash wskazuje `.terraform.lock.hcl`.
  - `init -upgrade` przelicza lock, więc jest zmianą z planem.

  #src[#link("https://developer.hashicorp.com/terraform/language/files/dependency-lock")[Terraform — Dependency lock file]]
]

#slide(title: [Znaki planu pokazują, co stanie się z zasobem])[
  #codebox[
    ```text
    # terraform plan, skrót
     + resource "azurerm_servicebus_queue" "audit" {
         name = "audit" }
     ~ resource "azurerm_servicebus_queue" "orders" {
       ~ max_delivery_count = 10 -> 5 }
     -/+ resource "azurerm_servicebus_queue" "legacy" {
       ~ name = "legacy" -> "legacy-v2" # forces replacement }
     - resource "azurerm_servicebus_queue" "tmp" {
         name = "tmp" }
    Plan: 2 to add, 1 to change, 2 to destroy.
    ```
  ]

  - `+` tworzy, `~` zmienia w miejscu, `-/+` niszczy i tworzy, `-` usuwa.
  - `-/+` liczy się jako `add` i `destroy`; pozycji „replace" w podsumowaniu nie ma.
  - `plan -out` i `show` dają przedmiot przeglądu; `apply` z pliku nie planuje ponownie.

  #src[#link("https://developer.hashicorp.com/terraform/cli/commands/plan")[Terraform — plan]]
]

#slide(title: [Zastąpienie kolejki wymaga migracji wiadomości])[
  #defblock[Zasada][
    Plan opisuje zasoby. Wiadomości w kolejce i konfiguracja odbiorców żyją
    poza planem, więc zastąpienie jest zmianą danych.
  ]

  - Zmiana `name` i `namespace_id` wymusza utworzenie nowej kolejki; starej
    nie ma już w konfiguracji.
  - Plan nie policzy 4 200 wiadomości ani 6 konfiguracji konsumentów — nie
    są w stanie.
  - `create_before_destroy` tworzy zasób równolegle; nie przenosi wiadomości
    ani subskrypcji.
  - Bezpieczna droga: druga kolejka, podwójna wysyłka, opróżnienie,
    przełączenie odbiorców, usunięcie starej.

  #src[#link("https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/servicebus_queue")[AzureRM — Service Bus Queue] · #link("https://developer.hashicorp.com/terraform/language/meta-arguments/lifecycle")[Terraform — lifecycle]]
]

#slide(title: [Stan przypisuje adres Terraform do zasobu])[
  #codebox[
    ```text
    azurerm_servicebus_queue.orders
      -> /subscriptions/…/namespaces/shop/queues/orders
    ```
  ]

  - Trzy funkcje: mapowanie adresu na obiekt, metadane zależności, cache
    atrybutów.
  - Utrata stanu nie usuwa kolejki — narzędzie po prostu nie wie, że ona jest,
    i proponuje utworzenie nowej.
  - `import` i `moved` odtwarzają mapowanie; wiadomości wracają tylko z backupu.
  - Stan i zapisany plan bywają wrażliwe — trzymaj je poza repozytorium.

  #src[#link("https://developer.hashicorp.com/terraform/language/state/purpose")[Terraform — Purpose of state] · #link("https://developer.hashicorp.com/terraform/cli/commands/plan")[Terraform — plan]]
]

#slide(title: [Blok moved zmienia adres zasobu w state])[
  #codebox[
    ```hcl
    resource "azurerm_servicebus_queue" "incoming" {
      name         = "orders"
      namespace_id = azurerm_servicebus_namespace.main.id
    }

    moved {
      from = azurerm_servicebus_queue.orders
      to   = azurerm_servicebus_queue.incoming
    }
    ```
  ]

  - Zdalna nazwa zostaje `orders`; zmienia się tylko adres w konfiguracji.
  - Plan nie zawiera `destroy`, a obiekt zachowuje identyfikator.
  - Pozostałe właściwości nadal muszą się zgadzać — inaczej plan pokaże zmianę.

  #src[#link("https://developer.hashicorp.com/terraform/language/block/moved")[Terraform — moved block]]
]

#slide(title: [Po błędzie apply część zmian może już działać])[
  #flow[Kolejka: utworzona][Rola: błąd uprawnień][Apply przerwany]
  #v(6pt)

  #alertblock[Cytat z dokumentacji][
    „Terraform does not automatically roll back a partially-completed apply."
  ]

  - Stan zdalny jest częściowo zmieniony, a plik stanu zapisuje wykonane operacje.
  - Kolejny krok: usunąć przyczynę, wygenerować nowy plan i przeczytać go od nowa.
  - `apply` bez planu to zmiana bez przeglądu.

  #src[#link("https://developer.hashicorp.com/terraform/cli/commands/apply")[Terraform — apply]]
]

#slide(title: [#cloud ARM what-if pokazuje przewidywane zmiany])[
  #data-table(3,
    [Pytanie], [terraform plan], [ARM what-if],
    [Skąd różnica], [stan i odczyt dostawcy], [porównanie z bieżącymi zasobami],
    [Co pokazuje], [działania i wartości], [typ zmiany i właściwości],
    [Czego nie rozstrzyga], [—], [`reference()` zawsze „zmieni się”],
    [Czy zmienia zasoby], [nie], [nie],
  )

  - Typy zmian: Create, Modify, Delete (tylko w trybie complete), NoChange,
    Deploy, Ignore.
  - Uprawnienia do what-if są takie jak do wdrożenia.

  #src[#link("https://learn.microsoft.com/azure/azure-resource-manager/templates/deploy-what-if")[Microsoft — ARM template deployment what-if]]
]

#slide(title: [#cloud GitHub Actions uzyskuje dostęp przez OIDC])[
  #flow[Token OIDC][Poświadczenie federacyjne][Rola w subskrypcji][Apply]

  - Workflow deklaruje `id-token: write`; nie przechowujemy sekretu klienta.
  - Poświadczenie ufa konkretnemu repozytorium i gałęzi — inny fork nie dostanie
    tokenu.
  - Rola ograniczona do grupy zasobów; w logu aktywności widać tożsamość
    wykonawcy.

  #src[#link("https://learn.microsoft.com/azure/developer/github/connect-from-azure-openid-connect")[Microsoft — Connect from Azure with OpenID Connect]]
]

#slide(title: [Przypadek: które linie zatrzymują wdrożenie?])[
  #defblock[Założenia][
    Jedna porcja zmian w planie. Kolejka orders: 4 200 wiadomości i 6
    konsumentów. 1,8% wiadomości przekracza 5 prób dostarczenia. Okno
    wdrożenia: 22:00.
  ]

  #data-table(2,
    [Zmiana], [Co obejmuje],
    [A], [`moved`: etykieta orders → incoming],
    [B], [`max_delivery_count` 10 → 5],
    [C], [`name` orders → orders-v2],
    [D], [zakres roli: kolejka → namespace],
  )

  #alertblock[Decyzja][
    Które zatwierdzasz teraz, które wymagają migracji, a które odrzucasz?
    Co musi być prawdą, żeby B było bezpieczne w tym oknie?
  ]
]

#slide(title: [Co zapamiętać przed następną zmianą])[
  - Core porównuje konfigurację ze stanem i układa plan zmiany.
  - Provider odczytuje i zmienia zasób przez API dostawcy.
  - Uprawnienia i tożsamość wykonująca apply są częścią zmiany.
  - `-/+` oznacza utworzenie nowego zasobu i usunięcie starego; danych nie przenosi.
  - Po nieudanym apply część operacji może być już wykonana.

  #alertblock[Pytanie sprawdzające][
    Plan pokazuje `-/+` dla kolejki orders. Co trzeba sprawdzić, zanim go zatwierdzisz?
  ]
]

#slide(title: [Dokumentacja i dalsza lektura])[
  #text(size: 16pt)[
    - #link("https://developer.hashicorp.com/terraform/language/state/purpose")[Purpose of state]
    - #link("https://developer.hashicorp.com/terraform/cli/commands/plan")[plan] · #link("https://developer.hashicorp.com/terraform/cli/commands/apply")[apply] · #link("https://developer.hashicorp.com/terraform/cli/commands/validate")[validate]
    - #link("https://developer.hashicorp.com/terraform/language/block/moved")[moved block] · #link("https://developer.hashicorp.com/terraform/language/files/dependency-lock")[Dependency lock]
    - #link("https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/servicebus_queue")[AzureRM — Service Bus Queue]
    - #link("https://learn.microsoft.com/azure/azure-resource-manager/templates/deploy-what-if")[Microsoft — what-if] · #link("https://learn.microsoft.com/azure/developer/github/connect-from-azure-openid-connect")[Microsoft — OIDC z GitHub Actions]
    - #link("https://infrastructure-as-code.com/book/")[Kief Morris, _Infrastructure as Code_, 3. wyd.]
  ]

  #src[Dokumentacja sprawdzona: 01.12.2026. Dane przypadku: przykład dydaktyczny.]
]
