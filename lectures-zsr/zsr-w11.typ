#import "@preview/typslides:1.3.2": *
#import "zsr-theme.typ": *
#import emoji: cloud

#show: typslides.with(
  ratio: "16-9", theme: kolor-pp, font: "DejaVu Sans", font-size: 20pt,
  show-progress: true, show-page-numbers: true,
)
#set text(lang: "pl")

#front-slide(
  title: "SRE i incydenty",
  subtitle: [Pomiar niezawodności, budżet błędów i decyzje],
  authors: "mgr inż. Jakub Woźniak",
  info: [Zarządzanie Systemami Rozproszonymi · Semestr zimowy 2026/27],
)

// 1 — Otwarcie: problem
#slide(title: [Alert się uruchamia, a klienci zgłaszają, że zamówienia nie zostały zapisane])[
  #alertblock[Sygnał][
    O 10:00 operator zmienił regułę sieciową. O 10:02 alert o błędach
    połączeń wzywa dyżurnego, a klienci zgłaszają, że złożyli zamówienia
    przez stronę, ale nie wszystkie zostały zapisane.
  ]

  #cols[
    #exblock[Co wiemy][
      Alert się uruchamia; API zgłasza 30% nieudanych żądań; od 10:00 obowiązuje nowa
      reguła sieciowa.
    ]
  ][
    #alertblock[Czego jeszcze nie wiemy][
      Czy klienci odczuwają przerwę w działaniu usługi; ile zamówień utknęło w kolejce; które
      żądania nie dotarły do API.
    ]
  ]

  - Zanim zaczniemy naprawę, musimy umieć określić, co znaczy „działa”.

  #sm[Dane dydaktyczne.]
]

// 2 — SLI: etap × ryzyko
#slide(title: [SLI mierzymy tam, gdzie ryzyko jest największe])[
  #data-table(3,
    [Etap], [Możliwy SLI], [Pominięte ryzyko],
    [API], [Udział poprawnie przyjętych żądań], [Zamówienie utknęło później],
    [Realizacja], [Udział przyjętych zamówień ukończonych do 60 s],
    [Problemy przed przyjęciem],
    [Poprawność], [Udział realizacji bez błędnego skutku],
    [Wymaga weryfikacji biznesowej],
  )

  - Jeden wskaźnik nie opisuje całej jakości usługi.

  #src[#link("https://sre.google/workbook/implementing-slos/")[Google SRE Workbook — Implementing SLOs, r. 2]]
]

// 3 — Plan wykładu
#slide(title: [Plan wykładu])[
  - Co mierzymy: SLI, SLO i budżet błędów.
  - Burn rate: jak szybko zużywamy budżet.
  - Kiedy alert ma powiadomić dyżurnego, a kiedy wystarczy zarejestrować zgłoszenie.
  - Kto decyduje o zmianach, gdy budżet się wyczerpuje.
  - Kiedy to incydent, kto kieruje i co zapisujemy.
  - #cloud SLA dostawcy, status i komunikat przy niepewnej przyczynie.
  - Postmortem: działanie, które da się sprawdzić.
]

// 4 — Definicje SLI, SLO, SLA i budżet błędów
#slide(title: [SLI, SLO i SLA to trzy różne rzeczy])[
  #defblock[SLI — wskaźnik (ang. *service level indicator*)][
    Mierzalna miara jakości usługi: tu udział przyjętych zamówień ukończonych
    poprawnie do 60 s. Kohorta wg czasu przyjęcia; nieukończone zamówienie
    zostaje w mianowniku.
  ]

  #defblock[SLO — cel (ang. *service level objective*)][
    Wartość progowa SLI w oknie: 99,9% w 30 dniach. Budżet błędów
    (ang. *error budget*) to 1 − SLO: 0,1% z 1 000 000 zamówień =
    *1000* dopuszczalnych złych zdarzeń. Po 600 złych: SLI = 999 400 /
    1 000 000 = *99,94%*, zużyto 60% budżetu.
  ]

  #defblock[SLA — umowa (ang. *service level agreement*)][
    Zobowiązanie z konsekwencją: kredyt, kara. Test: co się dzieje, gdy SLO
    nie jest spełnione? Brak konsekwencji ⇒ to SLO, nie SLA.
  ]

  #src[#link("https://sre.google/workbook/implementing-slos/")[Google SRE Workbook — Implementing SLOs, r. 2] · #link("https://sre.google/sre-book/service-level-objectives/")[Google SRE Book — Service Level Objectives, r. 4]]
]

// 5 — Burn rate
#slide(title: [Burn rate równy 20 wyczerpie miesięczny budżet w 1,5 dnia])[
  #defblock[Burn rate — tempo zużywania budżetu][
    Udział złych zdarzeń w oknie / dopuszczalny udział złych zdarzeń.
  ]

  - SLO 99,9%; w ostatniej godzinie 2% złych zdarzeń.
  - Burn rate = 0,02 / 0,001 = *20×*.
  - 30 dni / 20 = 1,5 dnia: w takim tempie pełny budżet wyczerpie się w 36 h.

  #sm[Prognoza wymaga założeń o przyszłym ruchu i błędach.]

  #src[#link("https://sre.google/workbook/alerting-on-slos/")[Google SRE Workbook — Alerting on SLOs, r. 5]]
]

// 6 — Dwa okna + ticket
#slide(title: [Dwa okna oddzielają sygnał od szumu])[
  #data-table(3,
    [Pomiar burn rate], [Ostatnia godzina], [Ostatnie 5 min],
    [Incydent aktywny], [20], [22],
    [Incydent już ustąpił], [20], [0,5],
  )

  - Dłuższe okno: wpływ istotny; krótsze: problem trwa.
  - Powiadomienie dyżurnego: 1 h + 5 min przy 14,4× (2% budżetu); 6 h + 30 min przy 6× (5%).
  - Zgłoszenie: 3 dni + 6 h przy 1× (10%) — dyspozytor rejestruje zgłoszenie,
    a dyżurny reaguje rano.

  #src[#link("https://sre.google/workbook/alerting-on-slos/")[Google SRE Workbook — Alerting on SLOs, Table 5-8]]
]

// 7 — Budżet zdarzeń vs budżet czasu
#slide(title: [Ten sam budżet ma różną wagę w szczycie i nocą])[
  #data-table(3,
    [Definicja SLO], [99,9% w 30 dniach], [Pułapka],
    [Czasowa dostępność], [43,2 min niedostępności], [Każda minuta ma równą wagę],
    [Dobre zdarzenia], [0,1% ocenianych zdarzeń], [Waga okresu zależy od ruchu],
  )

  - 30 × 24 × 60 × 0,001 = 43,2 min.
  - Awaria w szczycie może zużyć dużo budżetu zdarzeń w krótkim czasie.
  - Nie zamieniać automatycznie liczby błędów na minuty.

  #src[#link("https://sre.google/workbook/implementing-slos/")[Google SRE Workbook — Implementing SLOs, r. 2]]
]

// 8 — Polityka budżetu + próg 20%
#slide(title: [Wyczerpany budżet wstrzymuje zmiany funkcji])[
  #data-table(2,
    [Stan], [Przykładowa decyzja zespołu],
    [Budżet dostępny, stabilne pomiary], [Standardowy rytm zmian],
    [Szybkie zużywanie budżetu], [Wstrzymanie ryzykownej promocji],
    [Budżet wyczerpany], [Priorytet napraw i ograniczenia wpływu],
  )

  - Polityka uzgodniona z właścicielem usługi.
  - Poprawka incydentu i pilna poprawka bezpieczeństwa nie są zwykłym wydaniem funkcji.
  - Pojedynczy incydent > 20% budżetu ⇒ postmortem z co najmniej jednym P0.

  #src[#link("https://sre.google/workbook/error-budget-policy/")[Google SRE Workbook — Example Error Budget Policy, App. B]]
]

// 9 — Deklaracja incydentu + ważność
#slide(title: [Incydent, gdy widzi go klient lub analiza trwa godzinę])[
  #defblock[Kryteria deklaracji (SRE Book r. 14, wytyczne zespołu Google)][
    Zdarzenie jest incydentem, jeżeli spełnione jest którekolwiek: potrzebny
    drugi zespół; przestój widzi klient; problem trwa nierozwiązany po
    godzinie skupionej analizy — godzinie prób, które nie przybliżyły
    rozwiązania.
  ]

  - Lepiej zadeklarować za wcześnie i zamknąć po pięciu minutach niż za późno.
  - Ważność wynika z wpływu na klienta: widoczny przestój, degradacja albo
    cicha awaria; 30% nieudanych żądań API ma większy wpływ niż wolny
    dashboard.

  #src[#link("https://sre.google/sre-book/managing-incidents/")[Google SRE Book — Managing Incidents, Andrew Stribblehill, r. 14]]
]

// 10 — Role
#slide(title: [Koordynator, operator i osoba odpowiedzialna za dokumentację])[
  #data-table(3,
    [Rola], [Zadanie], [Ryzyko bez podziału],
    [Koordynator], [Priorytety i decyzje], [Kilka sprzecznych zmian naraz],
    [Operator], [Wykonanie i weryfikacja zmian], [Brak kontroli skutków],
    [Komunikacja / zapis], [Wpływ, oś czasu, aktualizacje], [Utrata ustaleń],
  )

  - Najpierw ogranicz skutki, przywróć usługę, zachowaj dowody.
  - W małym zespole role można łączyć; odpowiedzialności nadal jawne.

  #sm[Pełny model obejmuje czwartą rolę — planowanie: koordynację zmian, posiłków i przekazania dyżuru.]
  #src[#link("https://sre.google/sre-book/managing-incidents/")[Google SRE Book — Managing Incidents, r. 14]]
]

// 11 — Oś incydentu
#slide(title: [Ograniczenie wpływu wyprzedza analizę przyczyny])[
  #data-table(2,
    [Czas], [Fakt / działanie],
    [10:00], [Zmiana reguły sieciowej],
    [10:02], [API: błędy połączeń; 30% żądań nieudanych],
    [10:04], [Koordynator; wstrzymanie kolejnych zmian],
    [10:06], [Przywrócenie poprzedniej reguły],
    [10:08], [Spadek błędów; sprawdzanie zaległych operacji],
  )

  - Nie zamykać incydentu wyłącznie dlatego, że polecenie zakończyło się powodzeniem.

  #src[#link("https://sre.google/sre-book/managing-incidents/")[Google SRE Book — Managing Incidents, r. 14] · Dane dydaktyczne.]
]

// 12 — #cloud SLA vs SLO
#slide(title: [#cloud SLA dostawcy i SLO aplikacji])[
  #data-table(3,
    [Kto mierzy], [Co mierzy], [Co się dzieje przy naruszeniu],
    [Dostawca (SLA)], [swoją usługę: VM, bazę], [kredyt na fakturze],
    [Zespół (SLO)], [operację klienta: API, zamówienia], [wydanie wstrzymane],
  )

  - Przykład Azure VM: 99,99% dla ≥2 instancji w ≥2 strefach; pojedyncza
    instancja ma niższy cel.
  - Dostawca nie naruszył SLA (jego VM działa), a nasze SLO jest złamane:
    błędna reguła sieciowa odcięła API od bazy.
  - SLA nie dziedziczy się z zasobu na naszą usługę: chroni klienta
    dostawcy, nie klienta aplikacji.

  #src[#link("https://sre.google/sre-book/service-level-objectives/")[Google SRE Book — Service Level Objectives, r. 4] · #link("https://www.microsoft.com/licensing/docs/view/Service-Level-Agreements-SLA-for-Online-Services")[Microsoft — SLA for Online Services]]
]

// 13 — #cloud komunikat + Service Health
#slide(title: [#cloud Komunikat oddziela fakty, hipotezy i czas])[
  #exblock[Przykład komunikatu][
    Od 10:02 część żądań zamówień kończy się błędem. Przywracamy poprzednią
    konfigurację połączeń. Trwa weryfikacja wpływu na zapisane zamówienia.
    Następna aktualizacja o 10:15.
  ]

  - Status dostawcy to jedno źródło informacji; przyczyny szukamy we własnym
    incydencie.
  - Service Health: widok subskrypcji z alertami i analizą przyczyn źródłowych; publiczna strona
    statusu pokazuje tylko szerokie awarie.
  - Oddzielać fakty, hipotezy i przewidywany czas kolejnej informacji.

  #src[#link("https://learn.microsoft.com/en-us/azure/reliability/incident-response")[Microsoft Learn — What to do during an Azure service disruption]]
]

// 14 — Postmortem
#slide(title: [Postmortem kończy się sprawdzalnym działaniem])[
  #data-table(3,
    [Obserwacja], [Działanie], [Dowód wykonania],
    [Reguła odcięła API od DB], [Test łączności przed promocją],
    [Test wykrywa celowo złą regułę],
    [Alarm zauważono po 2 min], [Przegląd opóźnienia alertu],
    [Pomiar na ćwiczeniu],
    [Nieznany zakres utraty], [Korelacja przyjęcia i zapisu],
    [Raport zgodności zamówień],
  )

  - Każde działanie ma przypisaną osobę odpowiedzialną, priorytet i termin;
    bez numeru w systemie śledzenia zadań łatwo o nim zapomnieć.
  - „Poprawić” i „ulepszyć” nie są działaniem.

  #src[#link("https://sre.google/workbook/postmortem-culture/")[Google SRE Workbook — Postmortem Culture, r. 10]]
]

// 15 — Zadanie
#slide(title: [Zadanie: budżet po kolejnym incydencie])[
  #defblock[Dane][
    Przed incydentem: 600 złych zdarzeń. Incydent: 15 min, 100 zamówień/min,
    20% złych. Prognoza miesiąca: 1 000 000 zamówień, SLO 99,9%.
  ]

  - Ile zdarzeń dodał incydent? Ile budżetu pozostało w prognozie?
  - Czy ten incydent przekracza próg 20%? Co polityka nakazuje?
  - Czy sam pozostały budżet uzasadnia natychmiastowe wznowienie zmian?

  #src[Dane dydaktyczne. Próg 20%: #link("https://sre.google/workbook/error-budget-policy/")[Google SRE Workbook — Example Error Budget Policy, App. B]]
]

// 16 — Wnioski + pytanie
#slide(title: [Co zapamiętać przed następnym incydentem])[
  - SLI mierzymy na etapie, na którym ryzyko jest największe: przyjęcie i
    realizacja to dwa różne wskaźniki.
  - Budżet błędów to zgoda na ryzyko; burn rate mówi, jak szybko je zużywamy.
  - Dwa okna oddzielają sygnał od szumu: 14,4× w ciągu godziny wzywa dyżurnego, a 1× w ciągu trzech dni tworzy zgłoszenie.
  - Wyczerpany budżet wstrzymuje zmiany; incydent > 20% wymusza postmortem z P0.
  - W incydencie najpierw ograniczamy wpływ; #cloud SLA dostawcy nie pokrywa naszego SLO.

  #alertblock[Pytanie na koniec][
    Alert uruchomił się przy 14,4× w ciągu godziny, a po 5 minutach burn rate spadł do 0,5×. Co robisz z powiadomieniem dyżurnego?
  ]
]

// 17 — Źródła
#slide(title: [Dokumentacja i dalsza lektura])[
  #text(size: 16pt)[
    - #link("https://sre.google/sre-book/embracing-risk/")[Google SRE Book — Embracing Risk]
    - #link("https://sre.google/sre-book/service-level-objectives/")[Google SRE Book — Service Level Objectives]
    - #link("https://sre.google/sre-book/managing-incidents/")[Google SRE Book — Managing Incidents]
    - #link("https://sre.google/workbook/implementing-slos/")[Google SRE Workbook — Implementing SLOs]
    - #link("https://sre.google/workbook/alerting-on-slos/")[Google SRE Workbook — Alerting on SLOs]
    - #link("https://sre.google/workbook/error-budget-policy/")[Google SRE Workbook — Example Error Budget Policy]
    - #link("https://sre.google/workbook/postmortem-culture/")[Google SRE Workbook — Postmortem Culture]
    - #link("https://learn.microsoft.com/en-us/azure/reliability/incident-response")[Microsoft Learn — Azure service disruption]
    - #link("https://www.microsoft.com/licensing/docs/view/Service-Level-Agreements-SLA-for-Online-Services")[Microsoft — SLA for Online Services]
  ]

  #src[Dokumentacja sprawdzona: 20.12.2026. Dane przypadków: przykłady dydaktyczne.]
]
