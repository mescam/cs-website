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
  subtitle: [Od kliknięcia w portalu do pliku, który da się odtworzyć],
  authors: "mgr inż. Jakub Woźniak",
  info: [Zarządzanie Systemami Rozproszonymi · Semestr zimowy 2026/27],
)

#slide(title: [Runbook odtworzył kolejkę z innymi wartościami])[
  #alertblock[Sygnał][
    Po awarii strefy środowisko odtworzono w drugim regionie. Kolejkę orders
    utworzono ręcznie z runbooka; audyt z 27.11 porównał ją z ustawieniami
    sprzed migracji.
  ]

  #data-table(4,
    [Atrybut], [Przed], [Po odtworzeniu], [Skutek],
    [max_delivery_count], [10], [3], [DLQ po trzeciej próbie],
    [default_message_ttl], [P14D], [P7D], [wiadomości wygasają],
    [Zakres roli], [kolejka], [namespace], [uprawnienia szersze],
  )

  #cols[
    #exblock[Co wiemy][
      Runbook podaje kroki; wartości zostały w głowie autora.
    ]
  ][
    #alertblock[Czego nie wiemy][
      W jakim pliku zapisać te trzy wartości.
    ]
  ]
]

#slide(title: [Plan wykładu])[
  - Clickops: klikanie w portalu zamiast pliku.
  - Plik opisuje stan docelowy.
  - Zalety i wady na kolejce orders.
  - #cloud CloudFormation, ARM, Bicep i to, co Google ma teraz.
  - Dlaczego Terraform, a nie tylko Bicep; OpenTofu.
  - Jeden plik: terraform, provider, resource, data, odwołanie, stan.
]

#slide(title: [Plik opisuje kolejkę docelową])[
  #defblock[Definicja][
    Infrastructure as Code to praktyka opisywania infrastruktury w plikach
    tekstowych, które są wersjonowane, przeglądane i wykonywane przez
    narzędzie — zamiast tworzenia zasobów ręcznie w portalu.
  ]

  #data-table(3,
    [Podejście], [Co zostaje poza plikiem], [Drugie uruchomienie],
    [Kliknięcie w portalu], [wartości i kroki w głowie autora],
    [ktoś odtwarza je z pamięci],
    [Skrypt], [kroki, ale nie stan], [powtarza kroki, także już wykonane],
    [Deklaracja], [stan docelowy], [dąży do stanu, nie do historii],
  )

  - Deklaracja nie opisuje ścieżki dojścia — opisuje stan, do którego
    narzędzie ma doprowadzić.

  #src[#link("https://infrastructure-as-code.com/book/")[Kief Morris, _Infrastructure as Code_, 3. wyd., rozdz. 1 „What Is Infrastructure as Code?”]]
]

#slide(title: [Drugie odtworzenie nie zgaduje TTL])[
  #data-table(2,
    [Różnica z audytu], [Co robi plik],
    [`max_delivery_count` 10 vs 3], [wartość stoi w pliku],
    [TTL `P14D` vs `P7D`], [drugi przebieg dąży do P14D],
    [rola: namespace zamiast kolejki], [zakres widać w planie przed apply],
  )

  - Przegląd zmiany działa jak przegląd kodu z W06: zmianę 3 → 10 widać
    w pliku, zanim ktokolwiek kliknie.
  - Wartość spoza pliku nie pojawi się w planie.

  #src[#link("https://infrastructure-as-code.com/book/")[Kief Morris, _Infrastructure as Code_, 3. wyd.]]
]

#slide(title: [Plik może wymienić kolejkę z wiadomościami])[
  - Zmiana `name` wymusza utworzenie nowej kolejki; starej nie ma już
    w konfiguracji.
  - Plan nie widzi 4 200 wiadomości ani 6 konfiguracji konsumentów.
  - Stan jest osobnym plikiem: zmiana w portalu nie trafia do niego
    (dryf — W10).

  #alertblock[Pułapka][
    „Terraform does not automatically roll back a partially-completed apply.”
  ]

  #sm[Domyślne wartości portalu nie są deklaracją: jeśli nie ma ich w pliku,
  plan ich nie pokaże.]

  #src[#link("https://developer.hashicorp.com/terraform/cli/commands/apply")[Terraform — apply] · #link("https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/servicebus_queue")[AzureRM — Service Bus Queue]]
]

#slide(title: [Mapę trzyma dostawca albo plik stanu])[
  #data-table(4,
    [Narzędzie], [Chmura], [Język], [Kto trzyma mapę],
    [CloudFormation], [AWS], [JSON/YAML], [stos w AWS],
    [ARM], [Azure], [JSON], [Azure Resource Manager],
    [Bicep], [Azure], [Bicep → ARM], [Azure, bez pliku stanu],
    [Deployment Manager], [Google], [YAML i Jinja], [wygaszona usługa],
    [Infra Manager], [Google], [Terraform], [Cloud Storage],
  )

  - Google zakończyło wsparcie Deployment Managera 1.04.2026; następca
    wykonuje konfigurację Terraform i trzyma stan w Cloud Storage.
  - Od 30.06.2026 nowi użytkownicy nie mogą włączyć Deployment Managera;
    usługa działa do 30.06.2027.

  #src[#link("https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/overview")[Microsoft — What is Bicep?] · #link("https://docs.cloud.google.com/deployment-manager/docs/deprecations")[Google — Deployment Manager deprecation] · #link("https://cloud.google.com/infrastructure-manager/docs/overview")[Google — Terraform and Infra Manager]]
]

#slide(title: [Na zajęciach pinujemy Terraform])[
  #cols[
    #defblock[Na zajęciach: Terraform][
      Laboratoria i W10 pracują na pliku stanu, więc uczymy się go czytać.
      Tę samą konfigurację wykonuje Infra Manager.
    ]
  ][
    #exblock[Bicep, gdy stan trzyma Azure][
      Zespół pracuje w jednej chmurze i nie chce utrzymywać pliku stanu.
      Podgląd zmian jest dostępny; mapę trzyma Azure.
    ]
  ]

  - CloudFormation nie opisze kolejki w Azure.
  - OpenTofu czyta te same pliki; pinujemy jedno narzędzie, bo dalsze funkcje
    się rozjeżdżają.

  #src[#link("https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/overview")[Microsoft — What is Bicep?] · #link("https://opentofu.org/faq/")[OpenTofu — FAQ]]
]

#slide(title: [Blok terraform wybiera wersję i providera])[
  #codebox[
    ```hcl
    terraform {
      required_version = ">= 1.6, < 2.0"
      required_providers {
        azurerm = {
          source  = "hashicorp/azurerm"
          version = "~> 4.0"
        }
      }
    }
    ```
  ]

  - `~> 4.0` wyznacza zakres wersji; konkretną wersję i hash wskazuje
    `.terraform.lock.hcl` z laboratorium.
  - Blok `backend` i jego utrzymanie są tematem W10.

  #src[#link("https://developer.hashicorp.com/terraform/language/block/terraform")[Terraform — Settings] · #link("https://developer.hashicorp.com/terraform/language/files/dependency-lock")[Terraform — Dependency lock]]
]

#slide(title: [Provider rozmawia z API; core układa plan])[
  #codebox[
    ```hcl
    provider "azurerm" { features {} }
    ```
  ]

  #flow[Terraform core: plik, stan, graf][Provider: operacje][API Azure]
  #v(4pt)

  - Core porównuje konfigurację ze stanem i odczytem API; nie wie, jak
    utworzyć kolejkę.
  - Provider tworzy, czyta, zmienia i usuwa zasób przez API dostawcy.
  - Schemat zasobu siedzi w providerze, stąd jego osobny cykl wersji.

  #src[#link("https://developer.hashicorp.com/terraform/plugin/how-terraform-works")[Terraform — How Terraform works with plugins]]
]

#slide(title: [Resource zapisuje kolejkę, którą ktoś kliknął])[
  #codebox[
    ```hcl
    resource "azurerm_servicebus_queue" "orders" {
      name                = "orders"
      namespace_id        = data.azurerm_servicebus_namespace.shop.id
      max_delivery_count  = 10
      default_message_ttl = "P14D"
    }
    ```
  ]

  - 10 i `P14D` to wartości sprzed migracji; teraz stoją w pliku.
  - `name` i `namespace_id` wymuszają nowy zasób: plan pokaże wymianę.
  - Zakres roli to inny zasób; bez niego w pliku wraca clickops.

  #src[#link("https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/servicebus_queue")[AzureRM — Service Bus Queue]]
]

#slide(title: [Data source czyta to, czego ten plik nie tworzy])[
  #codebox[
    ```hcl
    data "azurerm_servicebus_namespace" "shop" {
      name                = "shop"
      resource_group_name = "rg-shop"
    }
    ```
  ]

  - Data nie tworzy zasobu; oddaje wartości, między innymi `id`.
  - Namespace istnieje, bo ktoś go utworzył; kto nim zarządza, rozstrzyga W10.

  #src[#link("https://developer.hashicorp.com/terraform/language/data-sources")[Terraform — Data sources]]
]

#slide(title: [Odwołanie do `.id` ustawia kolejność wykonania])[
  #codebox[
    ```hcl
    namespace_id = data.azurerm_servicebus_namespace.shop.id
    ```
  ]

  - Odwołanie tworzy krawędź grafu; o kolejności wykonania nie decyduje
    układ bloków w pliku.
  - Zasoby bez wspólnej krawędzi powstają równolegle.
  - Cykl odwołań zatrzymuje plan na etapie walidacji.

  #src[#link("https://developer.hashicorp.com/terraform/language/expressions/references#named-values-and-dependencies")[Terraform — Resource dependencies]]
]

#slide(title: [Stan wiąże adres w pliku z kolejką w Azure])[
  #codebox[
    ```text
    azurerm_servicebus_queue.orders
      -> /subscriptions/…/namespaces/shop/queues/orders
    ```
  ]

  - Trzy funkcje: mapowanie adresu na obiekt, metadane zależności, pamięć
    podręczna atrybutów.
  - Utrata stanu nie usuwa kolejki — następny plan chce utworzyć drugą.
  - Plik stanu bywa wrażliwy; backend, lock i dryf są tematem W10.

  #src[#link("https://developer.hashicorp.com/terraform/language/state/purpose")[Terraform — Purpose of state]]
]

#slide(title: [Trzy poprawki do pliku, jedna wraca do clickops])[
  #defblock[Założenia][
    Plik jest w repozytorium i przechodzi przegląd. Kolejka orders ma
    4 200 wiadomości i 6 konsumentów.
  ]

  #data-table(2,
    [Poprawka], [Co obejmuje],
    [A], [`name`: `orders` → `orders-v2`],
    [B], [zamiana resource kolejki na data source],
    [C], [10 i `P14D` zostają; rola osobnym resource, bez rozszerzania na namespace],
  )

  #alertblock[Decyzja][
    Którą poprawkę zatwierdzasz, którą odkładasz na migrację, a która
    przestaje deklarować kolejkę?
  ]
]

#slide(title: [Co zapamiętać przed następną zmianą])[
  - Plik zapisuje wartości parametrów i zakres roli; runbook zostaje
    procedurą awaryjną.
  - Zmiana `name` wymusza nową kolejkę; wiadomości i konfiguracje konsumentów
    są poza plikiem.
  - Data source czyta istniejący zasób; resource deklaruje zasób w tym pliku.
  - Bez stanu następny plan proponuje utworzenie drugiej kolejki.
  - Bicep trzyma stan w Azure; Terraform i OpenTofu w pliku.

  #alertblock[Pytanie sprawdzające][
    Plan proponuje nowy zasób dla kolejki z 4 200 wiadomościami. Co
    sprawdzasz przed apply i co musi się stać z wiadomościami?
  ]
]

#slide(title: [Dokumentacja i dalsza lektura])[
  #text(size: 16pt)[
    - #link("https://infrastructure-as-code.com/book/")[Kief Morris, _Infrastructure as Code_, 3. wyd.]
    - #link("https://developer.hashicorp.com/terraform/language/block/terraform")[Settings] · #link("https://developer.hashicorp.com/terraform/language/providers")[Providers] · #link("https://developer.hashicorp.com/terraform/language/state/purpose")[Purpose of state]
    - #link("https://developer.hashicorp.com/terraform/language/resources")[Resources] · #link("https://developer.hashicorp.com/terraform/language/data-sources")[Data sources] · #link("https://developer.hashicorp.com/terraform/language/expressions/references")[References]
    - #link("https://developer.hashicorp.com/terraform/cli/commands/apply")[apply] · #link("https://developer.hashicorp.com/terraform/language/files/dependency-lock")[Dependency lock]
    - #link("https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/overview")[Microsoft — What is Bicep?]
    - #link("https://docs.cloud.google.com/deployment-manager/docs/deprecations")[Google — Deployment Manager deprecation] · #link("https://cloud.google.com/infrastructure-manager/docs/overview")[Google — Infra Manager]
    - #link("https://opentofu.org/faq/")[OpenTofu — FAQ] · #link("https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/servicebus_queue")[AzureRM — Service Bus Queue]
  ]

  #src[Dokumentacja sprawdzona: 13.12.2026. Dane przypadku: przykład dydaktyczny.]
]
