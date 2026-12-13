#import "@preview/typslides:1.3.2": *
#import "zsr-theme.typ": *
#import emoji: cloud

#show: typslides.with(
  ratio: "16-9", theme: kolor-pp, font: "DejaVu Sans", font-size: 20pt,
  show-progress: true, show-page-numbers: true,
)
#set text(lang: "pl")

#front-slide(
  title: "IaC w zespole",
  subtitle: [Kto jest właścicielem zasobu i kiedy wolno go zmienić],
  authors: "mgr inż. Jakub Woźniak",
  info: [Zarządzanie Systemami Rozproszonymi · Semestr zimowy 2026/27],
)

#slide(title: [Oba apply przeszły, a blokada nie zadziałała])[
  #alertblock[Sygnał][
    W poniedziałek dwa pipeline'y zakończyły się sukcesem. We wtorek TTL wrócił
    do P14D: plan Bartka odświeżył stan, zobaczył P30D jako dryf i zaplanował
    powrót, bo jego moduł też deklaruje namespace `shop`.
  ]

  #data-table(4,
    [Czas], [Anna: network-prod], [Bartek: orders-prod], [TTL w Azure],
    [09:40], [plan i apply: P14D → P30D], [—], [P30D],
    [09:45], [—], [plan: 10 → 5; TTL P30D → P14D], [P30D],
    [10:10], [—], [apply: 5; TTL P14D], [P14D],
  )

  #cols[
    #exblock[Co wiemy][
      Oba apply się udały; lock nie miał wspólnego stanu.
    ]
  ][
    #alertblock[Czego nie wiemy][
      Który zespół ma prawo deklarować namespace `shop`.
    ]
  ]
]

#slide(title: [Plan wykładu])[
  - Dlaczego blokada nie widziała obu apply.
  - Skąd dwa stany na jednym obiekcie.
  - Jeden stan albo podział.
  - Plan Bartka po podziale: kolejka bez TTL.
  - Co psuje się, gdy plan czeka na przegląd.
  - #cloud Dzierżawa blobu i plik stanu.
]

#slide(title: [Dwa stany nie mają wspólnej blokady])[
  #data-table(3,
    [Układ], [Co widzi lock], [Kto wygrywa],
    [Jeden zespół, jeden stan], [wspólną blokadę], [drugi zapis czeka],
    [Dwa zespoły, dwa stany], [nic wspólnego], [ostatni zapis],
  )

  - Dopóki Anna i Bartek pracowali na jednym stanie, lock ustawiał ich zapisy
    w kolejce.
  - Po rozdzieleniu zespołów blok namespace jest w dwóch stanach i nie ma
    wspólnej blokady.

  #alertblock[Skutek][
    Dwie operacje na tym samym obiekcie nie czekają na siebie.
  ]

  #sm[Dane dydaktyczne.]
]

#slide(title: [Dwa stany na jednym namespace: wygrywa zapis])[
  #defblock[Definicja robocza][
    Granica state (ang. *state boundary*) to zbiór zasobów, które jeden zespół
    planuje i wykonuje razem — w jednym pliku state i jednej ścieżce apply.
  ]

  #data-table(3,
    [State], [Zasoby], [Właściciel],
    [network-prod], [namespace shop, sieć], [platforma],
    [orders-prod],
    [
      #text(fill: orange-pp)[namespace shop (duplikat)],
      kolejka orders
    ],
    [zespół orders],
  )

  - Terraform oczekuje, że każdy obiekt zdalny ma jedno resource instance.
  - Dwa stany na tym samym obiekcie łamią to mapowanie; nic tego nie sprawdza
    między stanami.

  #src[#link("https://developer.hashicorp.com/terraform/language/state/purpose")[Terraform — Purpose of state]]
]

#slide(title: [Podział stanów usuwa kolizję i dodaje kolejność zmian])[
  #cols[
    #defblock[Jeden stan `shop`][
      Lock działa. Jeden plan obejmuje namespace, sieć i kolejkę.
      Jedne poświadczenia dla wszystkich zmian.
    ]
  ][
    #exblock[Dwa stany: `network-prod` i `orders-prod`][
      Brak wspólnej blokady. Po apply platformy zespół orders musi
      przeplanować; Terraform nie pilnuje kolejności między stanami.
    ]
  ]

  - Osobny zakres uprawnień i osobny pipeline dla każdego stanu.
  - Workspace nie dzieli systemu: potrzebne są osobne moduły główne i backendy.

  #src[#link("https://developer.hashicorp.com/terraform/language/state/workspaces")[Terraform — Workspaces]]
]

#slide(title: [Po podziale plan Bartka nie dotyka TTL])[
  #codebox[
    ```hcl
    module "orders_queue" {
      source             = "git::…/queue.git?ref=v1.4.0"
      namespace_id       = data.azurerm_servicebus_namespace.shop.id
      name               = "orders"
      max_delivery_count = 10
    }
    ```
  ]

  #data-table(2,
    [W planie Bartka], [Poza planem Bartka],
    [kolejka orders: 10 → 5], [namespace shop i jego TTL P30D],
    [subskrypcje kolejki], [rola i uprawnienia],
  )

  - `namespace_id` jest wejściem; moduł nie tworzy namespace.
  - Data source to zależność: nie daje prawa do zmiany namespace.

  #src[#link("https://developer.hashicorp.com/terraform/language/modules/develop")[Terraform — Creating modules]]
]

#slide(title: [Przegląd planu odbywa się poza lockiem])[
  #data-table(2,
    [Sytuacja], [Co robi lock],
    [Ten sam stan, drugi zapis], [czeka na zwolnienie],
    [Zmiana w portalu], [lock jej nie widzi],
  )

  - Lock działa w obrębie jednego pliku state i obejmuje operacje zapisujące
    ten plik.
  - W Azure lock to dzierżawa blobu; osieroconą dzierżawę przerywa się po
    sprawdzeniu, że nikt nie pracuje.
  - `force-unlock` wymaga ID i dotyczy tylko blokady.

  #src[#link("https://developer.hashicorp.com/terraform/language/state/locking")[Terraform — State locking]]
]

#slide(title: [Zapisany plan pasuje do jednego serialu])[
  #codebox[
    ```text
    10:00  terraform plan -out=tfplan   prior state serial 17
    10:07  apply B (tag)                state serial 18
    10:10  terraform apply tfplan       Error: Saved plan is stale
    ```
  ]

  - Plan zapisuje rodowód (lineage) i serial; apply porównuje je z bieżącym
    stanem.
  - Po zmianie stanu trzeba wygenerować nowy plan.
  - `force-unlock` nic nie da: dzierżawy już nie ma.

  #alertblock[Pułapka][
    `Saved plan is stale` nie jest błędem locka. Plik `-out` jest też sekretem
    w postaci jawnej i leży w CI przez cały czas przeglądu.
  ]

  #src[#link("https://developer.hashicorp.com/terraform/cli/commands/apply")[Terraform — apply]]
]

#slide(title: [Po zmianie w portalu zostają trzy decyzje])[
  #data-table(3,
    [Decyzja], [Kiedy], [Co się zmienia],
    [Przywróć konfigurację], [3 było improwizacją], [plan przywraca zasób],
    [Przyjmij 3 do kodu], [3 było świadomą decyzją incydentu],
    [kod dogania rzeczywistość],
    [Odśwież state], [nie wiadomo, czy 3 jest potrzebne],
    [`plan -refresh-only` zapisuje obserwację],
  )

  - Operator ustawił 3 w portalu; state nadal ma 10.
  - `-refresh-only` zapisuje 3 do state; nie zmienia zasobu ani kodu.

  #sm[P30D z porannej zmiany to ta sama decyzja o wartości.]

  #src[#link("https://developer.hashicorp.com/terraform/cli/commands/plan")[Terraform — plan, tryby planowania]]
]

#slide(title: [#cloud Lock w Azure to dzierżawa blobu])[
  #codebox[
    ```hcl
    terraform {
      backend "azurerm" {
        storage_account_name = "zsrstateexample"
        container_name       = "tfstate"
        key                  = "orders/prod.tfstate"
        use_azuread_auth     = true
      }
    }
    ```
  ]

  - Entra ID zamiast klucza magazynu; lock jest dzierżawą blobu.
  - Wersjonowanie blobu przywraca plik, nie kolejkę ani TTL.
  - Backend niedostępny: kolejka dostarcza, apply stoi.

  #alertblock[Utrzymanie][
    Backend i namespace utrzymuje platforma.
  ]

  #src[#link("https://developer.hashicorp.com/terraform/language/backend/azurerm")[Terraform — azurerm backend] · #link("https://learn.microsoft.com/en-us/azure/storage/blobs/versioning-overview")[Microsoft — Blob versioning]]
]

#slide(title: [Ten sam poniedziałek, trzy pytania])[
  #defblock[Założenia][
    Po podziale stanów orders-prod ma tylko kolejkę. A przygotowuje
    `max_delivery_count` 10 → 5. Poniedziałek, 10:00.
  ]

  #data-table(3,
    [Czas], [Zdarzenie], [Stan],
    [10:00], [A: `plan -out=tfplan`], [serial 17],
    [10:05], [operator w portalu: 10 → 3], [zasób 3],
    [10:07], [B: apply tag], [serial 18],
    [10:10], [A: `apply tfplan`], [`Saved plan is stale`],
  )

  #alertblock[Decyzja][
    Czy `force-unlock` i apply zapisanego planu? Czy błąd wynika z apply tagu?
    Czy nowy plan 3 → 5 zatwierdzić?
  ]
]

#slide(title: [Co zapamiętać przed następną zmianą])[
  - Dwa stany na jednym obiekcie: ostatni zapis wygrywa, lock nie ma wspólnej
    blokady.
  - Podział stanów usuwa kolizję zapisu; kolejność zmian między stanami ustala
    zespół.
  - Moduł dostaje `namespace_id` jako wejście i nie deklaruje namespace.
  - Zapisany plan unieważnia się po zmianie serialu; trzeba przeplanować.
  - Zmianę z portalu przyjmujemy do kodu, przywracamy konfigurację albo
    odświeżamy state.

  #alertblock[Pytanie sprawdzające][
    Zespół chce trzeci stan `orders-staging`. Kto jest jego właścicielem,
    który pipeline wykonuje apply i co się dzieje z planem zapisanym przed
    zmianą `network-prod`?
  ]
]

#slide(title: [Dokumentacja i dalsza lektura])[
  #text(size: 16pt)[
    - #link("https://developer.hashicorp.com/terraform/language/state/purpose")[Purpose of state]
    - #link("https://developer.hashicorp.com/terraform/language/state/locking")[State locking]
    - #link("https://developer.hashicorp.com/terraform/cli/commands/plan")[plan] · #link("https://developer.hashicorp.com/terraform/cli/commands/apply")[apply]
    - #link("https://developer.hashicorp.com/terraform/language/manage-sensitive-data")[Manage sensitive data]
    - #link("https://developer.hashicorp.com/terraform/language/backend/azurerm")[azurerm backend]
    - #link("https://developer.hashicorp.com/terraform/language/modules/develop")[Modules]
    - #link("https://developer.hashicorp.com/terraform/language/state/workspaces")[Workspaces]
    - #link("https://learn.microsoft.com/en-us/azure/storage/blobs/versioning-overview")[Microsoft — Blob versioning]
  ]

  #src[Dokumentacja sprawdzona: 07.12.2026. Dane przypadków: przykłady dydaktyczne.]
]
