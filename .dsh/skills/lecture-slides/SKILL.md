---
name: lecture-slides
description: Ujednolicanie i tworzenie slajdów wykładów ZSR/PSR (Typst) — łuk narracji problem → mechanizm → warianty → implikacje, konwencje bloków, tabel, #cloud i źródeł oraz obieg plan → typ → notes → build → check.
---

# Uspójnianie slajdów wykładów (ZSR / PSR)

Slajdy prowadzącego mają jeden łuk narracji: **konkretny problem → definicja i mechanizm → kontekst/ewolucja → warianty rozwiązania → ich implikacje → synteza z decyzją**. Skill koduje ten łuk i konwencje repozytorium, aby każdy nowy lub przeredagowany wykład był spójny z resztą kursu — niezależnie od tego, czy powstaje od zera, czy migrates ze starego Beamera.

## Kiedy stosować

- Nowy wykład: `lectures-zsr/zsr-wNN.typ` albo `lectures-psr/psr-wNN.typ`.
- Przegląd lub przepisanie istniejącego wykładu Typst.
- Migracja ze starego Beamera (`lectures-src/*.tex`) do Typst.
- Retusz stylu pojedynczych slajdów (tytuły, gęstość, bloki, źródła).

## Mapa repozytorium

| Katalog | Status | Motyw | Font | Uwagi |
|---|---|---|---|---|
| `lectures-zsr/` | aktualne ZSR (zimowy 2026/27), 15 wykładów | `zsr-theme.typ` | DejaVu Sans | plus `notes/` (przebieg + plany redakcyjne) i README z tabelą stron |
| `lectures-psr/` | aktualne PSR (letni 2025/26) | `psr-theme.typ` | Arial | budowanie z `flake.nix` |
| `lectures-src/` | stary Beamer (`.tex`) | — | — | tylko źródło treści do migracji; nie rozwijać nowych wykładów tutaj |

Oba aktywne katalogi buduje Nix: `cd lectures-zsr && nix build path:.` (analogicznie `lectures-psr`). CI kompiluje `zsr-w*.typ` i `psr-w*.typ` w `.github/workflows/hugo.yml`.

## Łuk narracji — 6 odsłon

Każdy wykład przechodzi te fazy w tej kolejności (rozkład na slajdy płynny):

1. **Problem** — pierwszy slajd merytoryczny, z życia usługi, nie z definicji.
   Wzorce z kursu: „Awaria o 10:05", „Ten sam kod, dwa różne wyniki", „Objaw: wolne przyjmowanie zamówień".
   Kompozycja: `#alertblock[Sygnał]` + kolumny „Co wiemy" / „Czego jeszcze nie wiemy".
2. **Definicja i mechanizm** — co to jest i jak działa pod spodem.
   `#defblock[Definicja]` + `#src[……]` (np. Tanenbaum; „Kontener jest izolowanym procesem"; „Rekonsyliacja: od brakującego Poda do procesu").
3. **Kontekst / ewolucja** — skąd się to wzięło: os czasu, etapy wzrostu, wersje.
   Zamiast ścian dat: tabela „sygnał → rozwiązanie", etapy numerowane („Ewolucja architektury (A. Xu)"), kolumny er.
4. **Warianty rozwiązania** — opcje zestawione obok siebie z konsekwencjami.
   `#cols` z dwoma blokami („Scale Up vs Scale Out", „Monitoring a obserwowalność", „Dostawca usługi vs zespół aplikacji") albo tabela trade-offów.
5. **Implikacje i pułapki** — co się psuje, ile kosztuje, kiedy wybór jest zły.
   `#alertblock[Pułapka]`/`[Pamiętaj]`; koszt, niezgodność danych, drift, cold start.
6. **Synteza z decyzją** — `Decyzja operacyjna` / `Przypadek: …` (dane + pytanie), opcjonalne `Omówienie: …`, potem wnioski i źródła.

## Kontrakt dydaktyczny (45 minut)

- **Budżet bazowy:** ~5 min problem + ~20–25 min pojęcia i mechanizmy + ~10 min przykład/decyzja + ~5 min dyskusja i podsumowanie.
- **Objętość:** 13–19 stron PDF (typowe ZSR: 13–18; W1 z wprowadzeniem do kursu może mieć więcej).
- **Przynajmniej jedna decyzja** podejmowana na podstawie danych — wykład nie jest katalogiem narzędzi.
- **Przykład przewodni:** w ZSR wyłącznie system zamówień (`orders-api`, `orders-worker`, kolejka `orders`, baza) — te same nazwy w całym kursie; nie wymyślaj drugiego przykładu, gdy przewodni pasuje. W PSR przykład wybiera się raz i trzyma przez wykład (np. system powiadomień push).
- **Dane dydaktyczne** (kwoty, incydenty, obciążenia) oznaczaj jako „dane dydaktyczne"; żadnych fikcyjnych historii firm ani nieudokumentowanych statystyk.
- **Ostatni slajd merytoryczny:** 3–5 wniosków + krótkie pytanie sprawdzające (`#defblock[Pytanie na koniec]`).
- Slajdy z efektami kształcenia: nie używać (żaden wykład ZSR ich nie ma).

## Wymagana kolejność slajdów

1. `#front-slide` (tytuł, podtytuł jako dopowiedzenie, autor, semestr).
2. Tylko W1 ZSR: o kursie, prowadzący, wspólny przykład kursu (`#flow`).
3. `Plan wykładu` — 5–7 punktów, w tym jeden chmurowy (`#cloud …` w ZSR).
4. Slajd problemu (patrz odsłona 1).
5. Treść wg łuku narracji; sekcje tematyczne grupuj slajdami-działami (`#title-slide[ … ]` w PSR).
6. `Decyzja operacyjna` albo `Przypadek: …` — dane + jawne pytanie.
7. Opcjonalnie `Omówienie: …` — uzasadnienie i kryteria.
8. `Wnioski` / `Kluczowe wnioski` — 3–5 punktów + pytanie na koniec.
9. `Źródła i lektury` (może też „Dokumentacja i dalsza lektura") — zawsze ostatni slajd treściowy; zwykła bibliografia bez zadawanej lektury (patrz „Lektura przed wykładem").
10. Opcjonalnie `Następny wykład` (`#defblock` z tytułem i 2–3 hasłami).

## Tytuły slajdów

- Domyślnie **zdanie-twierdzenie**, które student zapamięta: „Kontener jest izolowanym procesem", „Timeout nie oznacza, że operacja się nie wydarzyła", „Sygnały muszą obejmować cały przepływ". Tytuł ma opisywać konkretną czynność albo skutek z przykładu; test: da się nim naturalnie poprowadzić opowieść na sali.
- Stałe tytuły ról: `Plan wykładu`, `Wnioski`/`Kluczowe wnioski`, `Źródła i lektury`, `Przypadek: …`, `Decyzja operacyjna`, `Omówienie: …`.
- Zakazane: nagłówki rzeczownikowe bez tezy („Wprowadzenie do X" w środku wykładu), `(kontynuacja)` oraz figura „X, nie Y" („Stan to mapa, nie kopia", „Apply wykonuje tożsamość, nie laptop") — jedna myśl na slajd; jeżeli się nie mieści, zredukuj treść albo rozdziel sensownie. Tytuł ma powiedzieć, co się dzieje, a nie czym rzecz nie jest; przeciwstawienie jest dobre tylko wtedy, gdy sam mechanizm jest różnicą.

## Gęstość i kompozycja

- Jedna teza na slajd; 3–6 punktów maksymalnie; pełne zdania w blokach, hasła w listach.
- Porównania zawsze przez `#cols[ … ][ … ]` z blokami w obu kolumnach.
- Kod w `#codebox` (ZSR) z oznaczonymi pominięciami (`# …`); nigdy kompletny plik na slajd.
- Diagramy: `#flow[A][B][C]` albo łańcuch `#box(stroke: 1pt + kolor-pp, inset: 10pt)[ … ]` z `#sym.arrow.r`; element zły/utracony — obwódka `orange-pp`.
- Tabele wg stałego snippetu (patrz niżej), liczbówki i rachunki zawsze z założeniami.

```typst
#table(
  columns: (1fr, 2fr), stroke: 0.5pt + ibm-gray-30,
  fill: (x, y) => if y == 0 { ibm-blue-80 } else if calc.rem(y, 2) == 0 { ibm-blue-10 } else { white },
  table.header([#text(fill: white, weight: "bold")[Nagłówek A]], [#text(fill: white, weight: "bold")[Nagłówek B]]),
  [Wiersz], [Wartość],
)
```

## Bloki semantyczne

| Blok | Znaczenie | Przykładowe tytuły |
|---|---|---|
| `#defblock` (niebieski) | definicja, mechanizm, kluczowa zasada | „Definicja", „Klucz idempotencji", „Zasada nr 1 skalowania" |
| `#exblock` (zielony) | przykład, dobra praktyka, dane wejściowe | „Dane wejściowe", „Pytania na start", „Zmiana kontrolowana" |
| `#alertblock` (pomarańczowy) | problem, pułapka, pytanie, czego nie wiemy | „Sygnał", „Pułapka", „Pytanie", „Czego jeszcze nie wiemy" |

Każde cudze twierdzenie kończy `#src[autor, dzieło, rok, rozdz.]` na tym samym slajdzie.

## Wątek chmurowy (#cloud)

Każdy wykład ma jawną sekcję „ten temat w chmurze":

- punkt w `Planie wykładu` (ZSR: `#cloud …`, PSR: `#emoji.cloud`);
- 1–3 slajdy o zarządzanych odpowiednikach tematu (podział odpowiedzialności, cena, granice usługi);
- wniosek chmurowy w „Wnioskach"/„Kluczowych wnioskach";
- co najmniej jedno chmurowe źródło w „Źródłach i lekturach".

Slajdy chmurowe wchodzą w budżet 45 minut — nie są dodatkiem.

## Lektura przed wykładem

Decyzja prowadzącego (06.12.2026): **slajdy nie zadają lektury obowiązkowej na następne spotkanie.** Ostatni slajd to zwykła bibliografia: dokumentacja wykorzystana w wykładzie i opcjonalne pozycje uzupełniające.

- Nie dodawaj bloku „Lektura obowiązkowa na wykład N+1" ani pytania przygotowawczego; tytuł ostatniego slajdu może brzmieć „Dokumentacja i dalsza lektura" zamiast „Źródła i lektury".
- Pytanie otwierające jest dozwolone tylko jako mostek narracyjny w notatkach (pytanie zakończające poprzedni wykład omawiamy ustnie na otwarciu), bez sugerowania obowiązkowego przygotowania czytelniczego.
- Jeżeli prowadzący kiedyś poprosi o lekturę obowiązkową, dodaj dokładnie jedną pozycję (rozdział albo paper) i jedno pytanie otwierające — wtedy wraca stary wzór MIT 6.5840; domyślnie go nie stosuj.

## Emoji — nigdy surowy Unicode

Fonty slajdów (DejaVu Sans, Arial) nie mają glyphów emoji; surowy znak łamie kompilację lub render. Wyłącznie moduł Typst:

```typst
#import emoji: cloud, checkmark, crossmark, warning
```

`#cloud` na tytułach chmurowych, `#emoji.cloud` w PSR, `#emoji.checkmark.box` / `#emoji.crossmark` w listach plusów i minusów.

## Źródła i weryfikacja twierdzeń

- „Źródła i lektury": autor — tytuł, wydanie, rok, rozdział; link do dokumentacji pierwotnej (specyfikacje, oficjalne dokumentacje narzędzi), nie blogi marketingowe.
- Twierdzenia zależne od wersji (flagi, limity, ceny, zachowanie narzędzia) sprawdź z bieżącą dokumentacją przed wejściem na slajd; zapisz ustalenia w planie redakcyjnym.
- Przy porównaniu słuchaj własnego slajdu: jeśli teza nie ma źródła albo kryterium — usuń ją lub zamień na pytanie.

## Obieg pracy: plan → typ → notes → README → build → check

1. **Plan redakcyjny** (przy nowym wykładzie lub przepisaniu): `notes/PLAN-zsr-wNN.md` — umiejscowienie w kursie (wejście: co wiedzą z W…; wyjście: co świadomie odraczamy i gdzie), kontrakt dydaktyczny, lista korekt względem wersji obecnej, szkielet slajdów z przypisaniem minut, kryteria odbioru. Ustalenia z weryfikacji dokumentacji dopisuj do planu z datą.
2. **Typ:** zapis pliku wg szkieletu z planu.
3. **Notes:** `notes/zsr-wNN.md` — przebieg 0–45 min (ciągły przedział), założenia przykładów, odpowiedzi do decyzji i przypadków, wskazówki skrócenia dyskusji oraz **2–3 pytania kontrolne z odpowiedziami** — po jednym na kluczową część wykładu (wzór: quizy „Pytania" z wazniak.mimuw). Jeśli poprzedni wykład zadał pytanie otwierające, pierwsze minuty przebiegu to omówienie odpowiedzi na nie. (PSR nie ma notesów; przy przepisywaniu PSR plan zapisuj obok jako `PLAN-psr-wNN.md`.)
4. **README:** zaktualizuj wiersz tabeli w `lectures-zsr/README.md` (link Typst, liczba stron PDF, link notes).
5. **Build:** `cd lectures-zsr && nix build path:.` — `path:.` uwzględnia nowe pliki przed dodaniem do Git.
6. **Check przed oddaniem:** kompilacja bez błędów; liczba stron zgodna z deklaracją w README; granice tekstu (brak overflow na 16:9); przegląd wizualny stron z kodem i diagramami; składnia fragmentów YAML/HCL (bez wykonywania); wszystkie twierdzenia mają `#src` lub kryterium.

## Migracja z Beamera (lectures-src)

- Czytaj `.tex` jako źródło treści i kolejności sekcji, ale nie przenoś 1:1.
- Ściany statystyk bez `#src` — usuń albo zastąp jednym udokumentowanym liczbem z założeniami.
- Slajdy „(kontynuacja)" rozbij na osobne tezy z tytułami-twierdzeniami.
- Zachowaj łuk narracji: w starych wykładach problem i kontekst historyczny zwykle są; dobierz do nich warianty i implikacje jawnie.
- Nowy plik: `zsr-wNN.typ` w `lectures-zsr/`, potem pełny obieg pracy z pkt 3.

## Anty-wzorce — checklista przed oddaniem

- [ ] Tytuły-nagłówki rzeczownikowe, `(kontynuacja)`, dwie tezy na slajd.
- [ ] Tytuł-hasło redakcyjne, którego nie da się naturalnie wypowiedzieć jako zdania przejściowego („Plan jest kolejnym etapem ewolucji").
- [ ] Rytm „X, nie Y" w tytule albo w puencie („… to nie …", „… , nie …") jako figura retoryczna.
- [ ] Surowy znak emoji w pliku `.typ` (musi być `#emoji.*`).
- [ ] Statystyka albo historia firmy bez `#src`.
- [ ] Drugi przykład kursu zamiast przewodniego (ZSR: system zamówień).
- [ ] Wykład bez decyzji operacyjnej / przypadku do dyskusji.
- [ ] Brak punktu chmurowego w planie, wnioskach lub źródłach.
- [ ] Brak `#src` przy definicjach i mechanizmach.
- [ ] Blok „Lektura obowiązkowa na wykład N+1" albo pytanie przygotowawcze (zdeprecjonowane 06.12.2026 — ostatni slajd to zwykła bibliografia).
- [ ] Notes bez pytań kontrolnych albo bez omówienia odpowiedzi na poprzednie pytanie otwierające.
- [ ] PDF nieprzebudowany po zmianie źródeł; README z błędną liczbą stron.
