#import "@preview/typslides:1.3.2": *
#import "zsr-theme.typ": *
#import emoji: cloud

#show: typslides.with(
  ratio: "16-9", theme: kolor-pp, font: "DejaVu Sans", font-size: 20pt,
  show-progress: true, show-page-numbers: true,
)
#set text(lang: "pl")

#front-slide(
  title: "Chmura dla operatora",
  subtitle: [Granice odpowiedzialności, domeny awarii i jednostki kosztu],
  authors: "mgr inż. Jakub Woźniak",
  info: [Zarządzanie Systemami Rozproszonymi · Semestr zimowy 2026/27],
)

#slide(title: [Dwie instancje nie są redundancją strefową])[
  #alertblock[Sygnał][
    Trzy tygodnie temu system zamówień przeniesiono z serwerowni na VM
    w chmurze. Czwartek, 21:05: awaria jednej strefy regionu — orders-api
    nie przyjmuje żądań; kolejka i baza, usługi dostawcy, działają.
  ]

  #data-table(3,
    [Pomiar], [21:04], [21:14],
    [Żądania orders-api], [2 100/min], [0],
    [Instancje orders-api], [2/2, strefa 1], [0/2],
  )

  #cols[
    #exblock[Co wiemy][
      - VM utworzono bez wskazania strefy — rozmieścił je dostawca.
      - SLA usług nie naruszone.
    ]
  ][
    #alertblock[Czego jeszcze nie wiemy][
      - Gdzie biegnie granica odpowiedzialności.
      - Jak opisać rozmieszczenie w deklaracji i ile to kosztuje.
    ]
  ]
]

#slide(title: [Plan wykładu])[
  - Definicja chmury i linia odpowiedzialności w modelach usług.
  - Rys historyczny: od EC2 do usług zarządzanych.
  - Strefy dostępności i trzy tryby rozmieszczenia.
  - Control plane, data plane i tożsamość.
  - Jednostki kosztu i plany zakupu.
  - #cloud Gdzie uruchomić workera i jak wybrać region.
  - Przypadek: tańsza instancja czy mniej transferu.
]

#slide(title: [Chmura to umowa o dostęp na żądanie])[
  #defblock[Definicja][
    Chmura to model sieciowego dostępu na żądanie do wspólnej puli
    konfigurowalnych zasobów, szybko udostępnianych i zwalnianych
    przy minimalnym wysiłku zarządzania.
  ]
  #data-table(3,
    [Cecha], [Obietnica], [Skutek operacyjny],
    [Self-service na żądanie], [Zasób w minuty], [Zmiana i koszt po stronie zespołu],
    [Współdzielenie zasobów], [Wielu klientów na fizyce], [Brak kontroli nad miejscem zasobu],
    [Szybka elastyczność], [Skalowanie bez zakupów], [Skalowanie w dół to decyzja],
    [Usługa mierzalna], [Płacisz za użycie], [Każdy zasób jest licznikiem],
  )

  - Szeroki dostęp sieciowy: ostatnim filtrem jest uwierzytelnienie.

  #src[#link("https://csrc.nist.gov/pubs/sp/800/145/final")[NIST SP 800-145 — The NIST Definition of Cloud Computing]]
]

#slide(title: [Model usługi przesuwa granicę odpowiedzialności])[
  #data-table(3,
    [Model], [Przykład], [Co zostaje zespołowi],
    [IaaS], [Azure Virtual Machines], [OS, runtime, aplikacja i dane],
    [PaaS], [Zarządzana baza PostgreSQL], [Schemat, zapytania, dostęp, konfiguracja],
    [SaaS], [Gotowa usługa pocztowa], [Konta, ustawienia, sposób użycia danych],
  )

  #defblock[Zawsze po stronie zespołu][
    Niezależnie od modelu usługi zespół odpowiada za dane, tożsamości
    i konta, konfigurację oraz zarządzanie dostępem.
  ]

  - Granice zależą od konkretnej usługi i umowy — model wskazuje, co
    sprawdzić, a przesądza umowa.

  #src[#link("https://csrc.nist.gov/pubs/sp/800/145/final")[NIST SP 800-145] · #link("https://learn.microsoft.com/azure/security/fundamentals/shared-responsibility")[Microsoft — Shared responsibility]]
]

#slide(title: [Usługa przejmuje mechanizm, decyzja zostaje])[
  #data-table(3,
    [Zadanie], [PostgreSQL na VM], [Zarządzany PostgreSQL],
    [Aktualizacja OS], [Zespół], [Dostawca platformy],
    [Indeksy i zapytania], [Zespół], [Zespół],
    [Backup], [Projekt i utrzymanie], [Konfiguracja usługi i sprawdzenie restore],
    [Uprawnienia danych], [Zespół], [Zespół],
  )

  - Dostawca wykonuje backup; retencja i test odtworzenia pozostają
    decyzją zespołu.
  - Czas odtworzenia zależy od planu zespołu, nie tylko od SLA usługi.

  #src[#link("https://learn.microsoft.com/azure/security/fundamentals/shared-responsibility")[Microsoft — Shared responsibility]]
]

#slide(title: [Każde uproszczenie przenosi pracę wyżej])[
  #data-table(3,
    [Sygnał z eksploatacji], [Rozwiązanie], [Co zostaje zespołowi],
    [Kapitał i cykl zakupu], [IaaS: instancje], [Patchowanie OS i HA],
    [Ten sam runtime], [PaaS: platforma], [Zgodność z modelem],
    [Rezerwacja pod szczyt], [FaaS: na żądanie], [Cold start, brak stanu],
    [Własny klaster], [Kubernetes zarządzany], [Workloady i pojemność],
  )

  #exblock[Kamienie milowe][
    2006: EC2 · 2008: App Engine · 2014: Lambda · 2015: Kubernetes 1.0 ·
    2018: AKS GA. Diagnoza AWS z 2006: za duży plan — sprzęt leży,
    za mały — „site too busy”.
  ]

  - Warstwa szła do dostawcy, gdy utrzymanie było powtarzalne — decyzje nigdy.

  #src[#link("https://aws.amazon.com/blogs/aws/amazon_ec2_beta/")[AWS — EC2 beta (2006)]; daty: źródła na końcu]
]

#slide(title: [Strefa to domena awarii])[
  #defblock[Definicja][
    Strefa dostępności to wydzielona grupa datacenter w regionie,
    z niezależnym zasilaniem, chłodzeniem i siecią.
  ]
  #flow[Strefa 1: orders-api][Strefa 2: orders-api][Strefa 3: replika bazy]
  #data-table(3,
    [Tryb], [Kto rozmieszcza], [Awaria jednej strefy],
    [Zonal], [Zespół wskazuje strefę], [Zasób pada z nią; failover: zespół],
    [Zone-redundant], [Usługa, w co najmniej 2 strefach], [Dostawca przełącza automatycznie],
    [Nonzonal], [Dostawca, dowolnie w regionie], [Może paść razem ze strefą],
  )

  - Wsparcie stref zależy od usługi, regionu i SKU — nie zakładaj z góry.
  - Strefy nie chronią przed awarią regionu — plan regionalny: W12.

  #src[#link("https://learn.microsoft.com/azure/reliability/availability-zones-overview")[Microsoft — What are availability zones?]]
]

#slide(title: [Odporność ogranicza najsłabsza zależność])[
  #data-table(3,
    [Komponent], [Przykładowa konfiguracja], [Pozostałe ryzyko],
    [orders-api], [Repliki w strefach 1 i 2], [Wspólny błąd wersji],
    [Kolejka orders], [Usługa strefowo redundantna], [Błędne uprawnienia lub usunięcie],
    [Baza orders], [Replikacja między strefami], [Powielenie błędnego zapisu],
  )

  - Usługa jest tak odporna, jak jej zależność krytyczna.
  - Dostępność konkretnej opcji zależy od usługi, regionu i SKU —
    weryfikuj każdą z osobna.

  #src[#link("https://learn.microsoft.com/azure/reliability/availability-zones-overview")[Microsoft — What are availability zones?]]
]

#slide(title: [Control plane i data plane awaryzują osobno])[
  #defblock[Definicja][
    Control plane zarządza zasobami: tworzenie, uprawnienia, polityki.
    Data plane obsługuje samą instancję: odbiór wiadomości, zapytania,
    odczyt.
  ]
  #data-table(3,
    [Operacja], [Płaszczyzna], [Skutek awarii],
    [Utworzenie kolejki orders], [Control plane], [Nie wdrożysz nowej infrastruktury],
    [Odbiór wiadomości przez workera], [Data plane], [Worker nie przetworzy zadania],
    [Zmiana roli odbiorcy], [Control plane], [Nie naprawisz uprawnień nową rolą],
  )

  - Data plane bywa dostępny, gdy control plane jest niedostępny: worker
    dalej odbiera z istniejącej kolejki.
  - Lock na zasobie nie chroni danych: usunięcie rekordu zapytaniem idzie
    przez data plane.

  #src[#link("https://learn.microsoft.com/azure/azure-resource-manager/management/control-plane-and-data-plane")[Azure Resource Manager — Control plane and data plane]]
]

#slide(title: [O dostępie decyduje tożsamość])[
  #flow[Worker: tożsamość][Polityka dostępu][Kolejka orders]

  - Sieć: którędy można się połączyć?
  - Tożsamość: kto wykonuje operację?
  - Uprawnienie: jakie działania i na jakim zasobie?
  - Prywatny endpoint nie naprawia nadmiernej roli ani wycieku tokenu.

  #src[#link("https://csrc.nist.gov/pubs/sp/800/207/final")[NIST SP 800-207 — Zero Trust Architecture]]
]

#slide(title: [Koszt składa się z jednostek pomiaru])[
  #data-table(3,
    [Składnik], [Jednostka], [Rachunek],
    [Obliczenia], [Godziny instancji], [Liczba × czas × stawka],
    [Magazyn], [GB-miesiąc], [Średni zajęty rozmiar × stawka],
    [Transfer], [GB rozliczanego ruchu], [Wolumen × stawka danej trasy],
    [Żądania], [Liczba operacji], [Operacje × stawka, ceny za 10 000],
  )

  #exblock[Plany zakupu][
    - Pay-as-you-go: stawka bazowa, zero zobowiązania.
    - Rezerwacja 1–3 lata: do 72% taniej za obliczenia; magazyn i transfer poza nią.
    - Spot: pojemność bez SLA; wywłaszczenie z 30 s zapowiedzi.
  ]

  - Cennik Azure, Europa (XI 2026): pierwsze 100 GB egressu internetowego
    miesięcznie bezpłatnie; kolejne 0,087 USD/GB.

  #src[#link("https://azure.microsoft.com/pricing/details/bandwidth/")[Azure — Bandwidth pricing] · #link("https://learn.microsoft.com/azure/cost-management-billing/reservations/save-compute-costs-reservations")[Azure Reservations] · #link("https://learn.microsoft.com/azure/virtual-machines/spot-vms")[Azure Spot VMs]]
]

#slide(title: [Rachunek jest tak dobry, jak jego założenia])[
  #data-table(3,
    [Składnik], [Założenie], [Koszt],
    [2 instancje], [2 × 720 h × 0,10 EUR/h], [144 EUR],
    [Magazyn], [200 GB × 0,08 EUR/GB-mies.], [16 EUR],
    [Rozliczany transfer], [500 GB × 0,06 EUR/GB], [30 EUR],
    [Razem], [Tylko wskazane składniki], [190 EUR],
  )

  - „Stały” koszt obowiązuje przy danych założeniach obciążenia i zakupu.
  - Rezerwacja obniży wiersz obliczeń, ale nie magazyn ani transfer.
  - Próg bezpłatnego egressu z cennika celowo pominięto — rachunek
    ma pokazać strukturę kosztów.

  #src[Stawki umowne do obliczenia; nie cennik Azure. Pominięte podatki, rabaty, backup i telemetria.]
]

#slide(title: [#cloud Gdzie uruchomić workera])[
  #data-table(3,
    [Wariant], [Zespół zarządza], [Istotne ograniczenie],
    [VM], [OS i procesem], [Restart, patchowanie, skalowanie],
    [AKS], [Workloadem i politykami klastra], [Pojemność oraz kompetencje operacyjne],
    [Container Apps], [Aplikacją i konfiguracją platformy], [Model wykonania, limity i integracje],
  )

  - Container Apps skalują do zera (poza CPU i pamięcią) — worker
    zdarzeniowy przestaje płacić w bezczynności.
  - Wybór według czasu pracy, protokołów, skalowania i wymaganej kontroli.

  #src[#link("https://learn.microsoft.com/azure/container-apps/overview")[Microsoft — Azure Container Apps overview]]
]

#slide(title: [#cloud Region wybiera się pod wymagania])[
  #data-table(2,
    [Warunek], [Co sprawdzić przed wdrożeniem],
    [Użytkownicy w Polsce], [Pomiary opóźnień z ich sieci; Poland Central ma 3 strefy],
    [Odporność na utratę strefy], [Tryby i SKU wszystkich zależności],
    [Wymagania dotyczące danych], [Lokalizacja danych, kopii i telemetrii],
    [Odtworzenie po awarii], [Czas, dostępność kopii i procedura],
  )
  #sm[RTO: docelowy czas przywrócenia. RPO: dopuszczalna utrata danych wyrażona czasem. Obliczenia: wykład 12.]

  #src[#link("https://learn.microsoft.com/azure/reliability/availability-zones-overview")[Microsoft — What are availability zones?]]
]

#slide(title: [Przypadek: tańsza instancja czy mniej transferu?])[
  #defblock[Założenie][
    Koszt bazowy: 190 EUR/mies. Wariant A: obliczenia tańsze o 20%.
    Wariant B: transfer mniejszy o 50%. Koszty wdrożenia pominięte.
  ]

  #alertblock[Decyzja][
    Który wariant daje większą oszczędność i o ile? Jakie pogorszenie
    działania może towarzyszyć mniejszej instancji? Co zmieni wynik po
    wzroście transferu dziesięciokrotnie?
  ]
]

#slide(title: [Kluczowe wnioski])[
  - Model usługi przesuwa granicę odpowiedzialności; dane, tożsamości
    i dostęp zostają zawsze zespołu.
  - Redundancja bez trybu rozmieszczenia to obietnica bez pokrycia —
    sprawdź SKU.
  - Płaszczyzny awaryzują osobno — procedury muszą obejmować obie.
  - #cloud Usługa zarządzana przejmuje pracę operacyjną; decyzje
    o formie workera i regionie zostają przy zespole.
  - Koszt to jednostki × stawki planu zakupu — rachunek z założeniami.

  #alertblock[Pytanie sprawdzające][
    orders-worker pracuje 24/7, a udział transferu w fakturze rośnie.
    Który plan obniży rachunek i dlaczego rezerwacja nie załatwi całości?
  ]
]

#slide(title: [Źródła i lektury])[
  #text(size: 16pt)[
    - #link("https://csrc.nist.gov/pubs/sp/800/145/final")[NIST SP 800-145] · #link("https://csrc.nist.gov/pubs/sp/800/207/final")[NIST SP 800-207 — Zero Trust]
    - #link("https://learn.microsoft.com/azure/security/fundamentals/shared-responsibility")[Microsoft — Shared responsibility in the cloud]
    - #link("https://learn.microsoft.com/azure/reliability/availability-zones-overview")[Microsoft — What are availability zones?]
    - #link("https://learn.microsoft.com/azure/azure-resource-manager/management/control-plane-and-data-plane")[ARM — Control plane and data plane]
    - #link("https://azure.microsoft.com/pricing/details/bandwidth/")[Azure — Bandwidth pricing] · #link("https://learn.microsoft.com/azure/cost-management-billing/reservations/save-compute-costs-reservations")[Azure Reservations]
    - #link("https://learn.microsoft.com/azure/virtual-machines/spot-vms")[Azure Spot Virtual Machines] · #link("https://learn.microsoft.com/azure/container-apps/overview")[Azure Container Apps overview]
    - #link("https://aws.amazon.com/blogs/aws/amazon_ec2_beta/")[AWS — EC2 beta (2006)] · #link("https://cloudplatform.googleblog.com/2008/04/introducing-google-app-engine-our-new.html")[Google — App Engine (2008)]
    - #link("https://aws.amazon.com/blogs/aws/run-code-cloud/")[AWS — Lambda (2014)] · #link("https://azure.microsoft.com/blog/azure-kubernetes-service-aks-ga-new-regions-new-features-new-productivity/")[Microsoft — AKS GA (2018)]
  ]

  #defblock[Lektura obowiązkowa na wykład 9][
    Kief Morris, _Infrastructure as Code_, 3. wyd., O'Reilly, rozdz. 1
    „What Is Infrastructure as Code?":
    #link("https://infrastructure-as-code.com/book/")[infrastructure-as-code.com].
    Pytanie otwierające: co odtworzy kolejkę orders po awarii środowiska
    i skąd będziesz wiedział, że wyszła identyczna jak przed awarią?
  ]

  #src[Dokumentacja i cenniki sprawdzone: 29.11.2026. Dane przypadku: przykład dydaktyczny.]
]
