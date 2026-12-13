# ZSR 09 — Infrastructure as Code

Budżet: 45 minut, w tym dyskusja. To plan prowadzenia, nie wynik próby czasowej. Tytuł i bibliografia bez osobnych bloków czasowych. Dane liczbowe są dydaktyczne. Fragmenty HCL służą analizie; nie są kompletnymi instrukcjami wdrożenia.

## Jak opowiedzieć ten wykład

Nie zaczynaj od Terraformu. Zacznij od poniedziałkowego poranka, w którym ktoś odtworzył kolejkę w portalu, a audyt znalazł trzy inne wartości. Kolejność jest kontraktem: clickops → plik jako stan docelowy → co daje → co psuje → które narzędzie → jeden plik od `terraform` do `states`. Dopiero na slajdzie 11 student widzi `resource` z 10 i `P14D` z audytu. To jest domknięcie otwarcia; jeśli czas się kończy, kończ tam, a nie na źródłach.

Slajdy 12–14 są tym samym plikiem, nie nowym rozdziałem: `data` tłumaczy, skąd `resource` bierze namespace; odwołanie tłumaczy kolejność; stan tłumaczy, dlaczego następny plan nie utworzy drugiej kolejki.

## Przebieg

| Minuty | Slajd | Sposób prowadzenia |
|---|---|---|
| 0–5 | Runbook odtworzył kolejkę z innymi wartościami | Most z W08: „co odtworzy kolejkę po awarii?" Odpowiedź z sali zwykle: backup albo runbook. Pokaż tabelę. Zapytaj: „Co tu się nie zgadza?" Zbierz hipotezy (region? uprawnienia? kolejność?). Nie rozstrzygaj. Podkreśl: kroki się powtórzyły, wartości nie. Nazwij to: clickops. |
| 5–6 | Plan wykładu | Zapowiedz kolejność i jedno zdanie: „najpierw po co plik, potem cena, potem narzędzie, na końcu sam plik". |
| 6–9 | Plik opisuje kolejkę docelową | Definicja za Morrisem. Tabela klik / skrypt / deklaracja. Ważne zdanie: deklaracja nie opisuje ścieżki, opisuje stan docelowy. Nie rozwijaj historii IaC. |
| 9–12 | Drugie odtworzenie nie zgaduje TTL | Tabela: każda różnica z audytu → co robi plik. Przegląd widzi 3 → 10 przed apply. Zapytaj: „Którą z trzech różnic złapałby sam runbook?" (żadną). |
| 12–16 | Plik może wymienić kolejkę z wiadomościami | Cztery ceny, każda na `orders`: `name` wymusza nową kolejkę; 4 200 wiadomości i 6 konsumentów poza plikiem; stan w osobnym pliku (dryf — W10); przerwany apply bez rollbacku (cytat). Wniosek: wartości spoza pliku nie widać w planie. |
| 16–21 | Mapę trzyma dostawca albo plik stanu | Czytaj tylko ostatnią kolumnę. CFN — stos w AWS; ARM/Bicep — Azure; DM — wygaszona; Infra Manager — Cloud Storage. Zapytaj: „Które z nich nie ma pliku stanu po naszej stronie?" (Bicep). Podkreśl: brak pliku stanu nie znaczy, że zasób nie ma stanu. |
| 21–25 | Na zajęciach pinujemy Terraform | Dwie obrony: Terraform, bo laboratoria i W10 żyją przy pliku stanu; Bicep, gdy prawda zostaje w Azure. CloudFormation nie opisze kolejki w Azure. OpenTofu: ten sam kształt pliku, ale pinujemy jedno narzędzie. Nie obiecuj czytania stanu z laboratorium (Terraform `>= 1.6`, FAQ OpenTofu mówi o 1.5.x). |
| 25–28 | Blok terraform wskazuje narzędzie i plugin | Codebox. `~> 4.0` jako zakres; lockfile w laboratorium. Backend pomijamy — W10. |
| 28–30 | Provider rozmawia z API; core układa plan | Codebox provider + flow. Jedno zdanie zamiast tabeli CRUD: core czyta plik, stan i graf; provider tworzy, czyta, zmienia i usuwa. Nie wchodź w RPC. |
| 30–34 | Resource zapisuje kolejkę, którą ktoś kliknął | **Slajd domknięcia.** Wskaż 10 i `P14D`: to wartości sprzed migracji. `namespace_id` z data source pojawi się za chwilę. Rola to inny zasób — bez niego w pliku wraca clickops. Zapytaj: „Co jeszcze z audytu nie jest w tym pliku?" (rola). |
| 34–36 | Data source czyta to, czego ten plik nie tworzy | Data nie tworzy; oddaje `id`. Namespace ma właściciela — kogo, to W10. |
| 36–39 | Odwołanie do `.id` ustawia kolejność wykonania | Jedna linia. Odwołanie tworzy krawędź; kolejność bloków nic nie znaczy; bez krawędzi równolegle; cykl zatrzymuje plan. |
| 39–41 | Stan wiąże adres w pliku z kolejką w Azure | Trzy funkcje jednym zdaniem każda. Utrata stanu nie usuwa kolejki, ale następny plan chce drugiej. Backend, lock, dryf — W10. |
| 41–43 | Trzy poprawki do pliku, jedna wraca do clickops | Zbierz odpowiedzi: A (name → orders-v2) wymaga migracji, B (resource → data) oddaje własność, C jest do przyjęcia. Nie zdradzaj przed dyskusją. |
| 43–44 | Co zapamiętać przed następną zmianą | Pięć zdań. Pytanie sprawdzające: co sprawdzasz przed apply i co z wiadomościami. |
| 44–45 | Dokumentacja i dalsza lektura | Wskaż źródła; nie zadawaj lektury na W10. |

## Objaśnienia i założenia

- **Incydent otwarcia.** Środowisko po awarii strefy odtworzone w drugim regionie; kolejkę `orders` utworzono w portalu z runbooka. Runbook podawał kroki, nie wartości. Audyt z 27.11 porównał trzy atrybuty. Dane dydaktyczne; mechanizm z dokumentacji.
- **Wartości.** `max_delivery_count` 10 → 3 steruje momentem przeniesienia do DLQ; `default_message_ttl` P14D → P7D skraca życie wiadomości; rola z kolejki na namespace rozszerza uprawnienia (W07). Wszystkie trzy zmieniają się bez zastąpienia zasobu.
- **Definicja.** Morris, *Infrastructure as Code*, 3. wyd., rozdz. 1. Definicja robocza na potrzeby wykładu.
- **Klik / skrypt / deklaracja.** Skrypt powtarza kroki, także już wykonane; deklaracja dąży do stanu. To rozróżnienie, nie historia narzędzi.
- **Pejzaż.** CloudFormation trzyma stos w AWS. ARM to szablon JSON wdrażany przez Azure Resource Manager. Bicep kompiluje się do ARM; Azure jest źródłem prawdy i nie ma pliku stanu po naszej stronie. Deployment Manager: wsparcie zakończone 1.04.2026, usługa do 30.06.2027. Infra Manager wykonuje konfigurację Terraform i trzyma stan w Cloud Storage. Nie podawać listy wersji Terraform z dokumentacji Infra Managera — jest nieaktualna wobec laboratorium.
- **OpenTofu.** Czyta istniejący stan utworzony Terraformem do 1.5.x; język dalej się rozjeżdża. Na slajdzie tylko kształt pliku. Licencja nie jest tematem.
- **Składnia.** Blok `terraform` bez `backend`; provider `azurerm` z `features {}`; `resource` kolejki; `data` namespace; odwołanie `data.…id`. Fragmenty są celowo niekompletne: brak grupy zasobów, subskrypcji i roli.
- **Stan.** Trzy funkcje: mapowanie adresu na obiekt, metadane zależności, cache atrybutów. plik `.tfstate` bywa wrażliwy.

## Rozwiązanie przypadku

- **A — `name`: `orders` → `orders-v2`.** Plan pokaże nowy zasób i usunięcie starego. Zatrzymać: 4 200 wiadomości i 6 konsumentów nie są w pliku. Migracja: nowa kolejka, podwójna wysyłka, opróżnienie, przełączenie konsumentów, usunięcie starej po oknie.
- **B — resource kolejki zamieniony na data source.** Odrzucić: plik przestaje deklarować kolejkę, więc wraca clickops i nikt nie odpowiada za jej stan. Data source jest dla zasobów, których ten plik nie tworzy.
- **C — 10 i `P14D` zostają; rola osobnym resource, bez rozszerzania na namespace.** Przyjąć: wartości zgodne z audytem sprzed migracji, uprawnienia pozostają na kolejce (W07).

Kryterium porządkujące: czy plik nadal deklaruje zasób, którego dotyczy, i czy zmiana nie wymaga przeniesienia danych.

## Pytania kontrolne

1. **Co robi plik, czego nie zrobił runbook?**
   Zapisuje wartości parametrów i zakres roli, więc drugi przebieg dąży do nich, a nie do pamięci autora. Runbook nadal przydaje się jako procedura awaryjna, ale nie jest źródłem konfiguracji.

2. **Kto trzyma mapowanie adresu na obiekt w każdym narzędziu?**
   CloudFormation — stos w AWS; ARM i Bicep — Azure Resource Manager (Bicep bez pliku stanu po naszej stronie); Terraform i OpenTofu — plik stanu; Infra Manager — Cloud Storage. O wyborze decyduje ta kolumna, nie nazwa.

3. **Dlaczego data source nie jest własnością?**
   Bo czyta istniejący namespace i oddaje jego identyfikator; nie tworzy go i nie odpowiada za jego zmiany. Własność zostaje po stronie tego, kto namespace utworzył — w W10 okaże się, że to platforma.

## Kontrola czasu

- Cięcie w kolejności: (a) pejzaż do trzech wierszy mówionych, (b) wady do trzech punktów bez cytatu, (c) blok `terraform` i provider w jednym oddechu.
- Nie skracaj: tabeli z audytu, powrotu tych wartości w `resource`, kolumny „kto trzyma mapę", zdania o OpenTofu.
- Jeśli czas się kończy po slajdzie 11 — kończ tam. Slajdy 12–14 są uzupełnieniem pliku, nie warunkiem zrozumienia otwarcia.

## Źródła i ustalenia

Sprawdzone 13.12.2026 (Terraform: 01.12 i 06.12.2026).

- [Kief Morris, Infrastructure as Code](https://infrastructure-as-code.com/book/), 3. wyd., rozdz. 1 — definicja.
- [Terraform — Settings](https://developer.hashicorp.com/terraform/language/block/terraform), [Providers](https://developer.hashicorp.com/terraform/language/providers), [Resources](https://developer.hashicorp.com/terraform/language/resources), [Data sources](https://developer.hashicorp.com/terraform/language/data-sources), [References](https://developer.hashicorp.com/terraform/language/expressions/references), [Purpose of state](https://developer.hashicorp.com/terraform/language/state/purpose).
- [Terraform — How Terraform works with plugins](https://developer.hashicorp.com/terraform/plugin/how-terraform-works) — core i provider.
- [Terraform — apply](https://developer.hashicorp.com/terraform/cli/commands/apply) — brak automatycznego rollbacku.
- [Terraform — Dependency lock](https://developer.hashicorp.com/terraform/language/files/dependency-lock).
- [Microsoft — What is Bicep?](https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/overview) — Bicep → ARM, brak pliku stanu.
- [Google — Deployment Manager deprecation](https://docs.cloud.google.com/deployment-manager/docs/deprecations) — wsparcie do 1.04.2026, usługa do 30.06.2027.
- [Google — Terraform and Infrastructure Manager](https://cloud.google.com/infrastructure-manager/docs/overview) — Infra Manager wykonuje Terraform, stan w Cloud Storage.
- [OpenTofu — FAQ](https://opentofu.org/faq/) — zgodność stanu do Terraform 1.5.x.
- [AzureRM — Service Bus queue](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/servicebus_queue) — `name` i `namespace_id` wymuszają nowy zasób.
