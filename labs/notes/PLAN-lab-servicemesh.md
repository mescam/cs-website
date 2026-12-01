# Plan redakcyjny — Service Mesh z Istio (Część V)

Dokument decyzyjny dla części V skryptu `1-docker.typ`. Nie jest materiałem studenckim.

## Miejsce w kursie

Część V idzie po GitOps (Część IV) i przed Cert-Manager (Część VI). Student zaczyna od pustego klastra. Celem jest poznanie service mesh: routing ruchu, wstrzykiwanie wad, circuit breaking i telemetria.

## Wersja 2 — poprawki po zajęciach (30.11.2026)

Pierwsza wersja materiału nie zadziałała na zajęciach. Trzy przyczyny zostały odtworzone na klastrze i usunięte.

### Przyczyna 1: Kiali, Grafana i Prometheus nie instalują się z profilem `demo`

| Co napisał materiał | Jak jest |
|---|---|
| `istioctl install --set profile=demo` uruchamia Kiali, Grafanę i Prometheusa | profil `demo` uruchamia tylko `istiod` i dwie bramki |
| dostęp do Kiali wymaga hasła `admin` | dodatek ma `auth.strategy: anonymous`; nie ma logowania |
| adres Kiali to `http://localhost:20001` | Kiali jest pod `http://localhost:20001/kiali/` |

Dokumentacja: profil `demo` to „configuration designed to showcase Istio functionality with modest resource requirements… suitable to run the Bookinfo application and associated tasks”. Tabela składników pokazuje `istiod`, `istio-ingressgateway`, `istio-egressgateway`. Getting Started każe dodatki wdrożyć osobno z `samples/addons`.

Weryfikacja: po `profile=demo` w `istio-system` były tylko trzy Pody. Po `kubectl apply -f samples/addons/{prometheus,grafana,kiali}.yaml` doszły trzy kolejne, a `curl http://localhost:20001/kiali/api/status` zwrócił `200` i wpisy `Prometheus 3.10.0`, `Grafana 12.0.1`.

Dodatkowo: `metrics-server` nie jest częścią Istio. Jest potrzebny tylko do `kubectl top` i HPA (`minikube addons enable metrics-server`).

### Przyczyna 2: routing po nagłówku `end-user` testowany ręcznym nagłówkiem

| Co napisał materiał | Jak jest |
|---|---|
| `curl -H "end-user: test-user"` pokaże wersję v3 | nagłówek jest ignorowany; `productpage` tworzy go z ciasteczka sesji |
| użytkownik testowy `test-user` | dokumentacja używa `jason` i logowania w interfejsie |

Dokumentacja: „the `productpage` service adds a custom `end-user` header to all outbound HTTP requests to the reviews service”, a test polega na zalogowaniu się jako `jason` na `/productpage`.

Pomiar: `POST /login` z `username=jason&password=` ustawia ciasteczko `session`; żądanie z ciasteczkiem zwraca `reviews-v3`, bez ciasteczka `reviews-v1`, a z `-H "end-user: jason"` także `reviews-v1`. Przyczyna jest więc w aplikacji Bookinfo, nie w Istio.

### Przyczyna 3: circuit breaking bez `tcp.maxConnections` i przez `productpage`

| Co napisał materiał | Jak jest |
|---|---|
| `http1MaxPendingRequests: 2`, `maxRequestsPerConnection: 1` | bez `tcp.maxConnections` Envoy nie ma czego kolejkować: 100% kodu 200 |
| `ab -n 100 -c 5` przez bramkę | `productpage` wywołuje `reviews` po kolei, więc limit nigdy nie zostaje przekroczony |
| brak klienta z sidecarem | reguła działa na proxy klienta |

Pomiary po poprawce (`fortio`, `-n 100`, bezpośrednio `http://reviews:9080/reviews/0`):

| `-c` | 200 | 503 |
|---|---|---|
| 1 | 100 | 0 |
| 2 | 64 | 36 |
| 4 | 20 | 80 |
| 8 | 8 | 92 |

Licznik `upstream_rq_pending_overflow` = 208 = liczba odpowiedzi 503, co potwierdza mechanizm kolejki. Wariant z `outlierDetection` daje ~100% 503 już przy `-c 2` (ejection cascade) — dlatego w ćwiczeniu podstawowym jest tylko `connectionPool`.

### Dodatkowo znalezione: fault injection wymaga wersji z gwiazdkami

Manifesty `virtual-service-ratings-test-{delay,abort}.yaml` działają tylko dla `jason` i tylko wtedy, gdy `jason` trafia na `reviews` v2/v3. Przy `all-v1` wersja v1 nie wywołuje `ratings`, więc wada nie ma jak zadziałać. Pomiar po poprawce: jason 6,0 s i `Sorry, product reviews are currently unavailable for this book.`; anonim 0,02 s.

### Dodatkowo znalezione: gotowość Podów `reviews`

Przy pierwszym przebiegu testów na świeżym klastrze strona zwracała `Sorry, product reviews are currently unavailable` mimo braku wstrzykniętej wady. Przyczyna: Pody `reviews` (Java) startują kilkadziesiąt sekund dłużej niż `productpage`; `kubectl wait` obejmował tylko `productpage`. W materiale jest teraz pętla `kubectl wait` dla wszystkich czterech usług, a objaw trafił do diagnostyki.

## Przebieg kontrolny od zera (30.11.2026)

Świeży klaster (`minikube delete`, `minikube start --cpus=4 --memory=8192 --kubernetes-version=v1.35.0`), instalacja przez `downloadIstio`, dodatki z `samples/addons`, Bookinfo, wszystkie zadania A–G:

| Sprawdzenie | Wynik |
|---|---|
| Pody `istio-system` | istiod, ingress, egress, prometheus, grafana, kiali — Running |
| `kiali/api/status` | `200`; Prometheus 3.10.0, Grafana 12.0.1 |
| `all-v1` | `reviews-v1` × 3 |
| `jason` (cookie) → v3 | `reviews-v3`; anonim `reviews-v1`; `-H end-user` `reviews-v1` |
| delay dla `jason` (v2) | 6,01 s + komunikat o niedostępnych recenzjach; anonim 0,01 s |
| abort dla `jason` | `Ratings service is currently unavailable` |
| CB `-c 2` / `4` / `8` | 23% / 83% / 87% kodu 503 |
| licznik Envoya | `upstream_rq_pending_overflow` = 193 = liczba 503 |
| graf Kiali | węzły w namespace `default` obecne |

## Wejście (co już umieją)

| Źródło | Co wnosi |
|---|---|
| Lab 2 (Kubernetes) | Minikube, Deployment, Service, `kubectl`, sondy |
| Lab 3 (Monitoring) | Prometheus, Grafana, podstawy telemetrii |
| Wykład 07 | podstawy bezpieczeństwa (mTLS jako kontekst) |

## Wyjście (świadomie odraczamy)

| Temat | Gdzie należy |
|---|---|
| Ambient mode (waypoint) | poza zakresem — sidecar jest standardem |
| Istio mTLS między namespace'ami | rozszerzenie |
| Jaeger i Loki z `samples/addons` | rozszerzenie (pamięć) |
| Istio + ArgoCD (GitOps dla mesh) | rozszerzenie |

## Szkielet zadań

| Zadanie | Treść | Kryterium |
|---|---|---|
| A | Instalacja Istio 1.32 (pełny release) + dodatki | istiod, bramki, prometheus, grafana, kiali Running |
| B | Bookinfo (etykieta przed wdrożeniem) + bramka + tabela wyglądu wersji | 6 Podów 2/2, strona 200, losowe gwiazdki bez reguł |
| B1 | Pierwsze spojrzenie w Kiali: Graph, namespace `default`, Versioned App Graph, Workloads | graf z czterema usługami i trzema węzłami `reviews` |
| C | DestinationRule + VirtualService: all-v1, 50/50 v1-v3 | naprzemiennie oba wyglądy w przeglądarce, dwa węzły w Kiali |
| D | Routing po tożsamości: `jason` → v3 przez logowanie | czerwone gwiazdki po zalogowaniu, w Kiali ruch do `reviews-v3` |
| E | Fault injection: delay 7 s i abort 500 dla `jason` | 6 s i komunikat błędu, wzrost p95 albo 5xx w Kiali |
| F | Circuit breaking (`fortio`, bezpośrednio `reviews`) | 503 rosnące z `-c`, licznik overflow, 5xx na węźle `reviews` |
| G | Grafana i Prometheus | wykres błędów i zapytanie PromQL |
| H | Zadanie samodzielne (50/30/20, limity) | własne liczby i obserwacja w Kiali |

### Kolejność obserwacji (wersja 3, 01.12.2026)

Kiali i przeglądarka są używane od zadania B, a nie dopiero na końcu:

- B kończy się tabelą „wersja → wygląd recenzji”, żeby student rozpoznawał wersję bez zaglądania do HTML;
- B1 wprowadza Kiali przed pierwszymi regułami routingu, więc każda kolejna zmiana jest widoczna na grafie;
- C, D, E i F mają kryteria obserwacji w przeglądarce i w Kiali obok pomiarów w terminalu;
- G zostało zawężone do Grafany i Prometheusa, bo Kiali jest już używany na bieżąco.

## Wersje

- Istio `1.32.0` (pełny release: `curl -L https://istio.io/downloadIstio | ISTIO_VERSION=1.32.0 sh -`).
- Kubernetes `1.35.0` (Minikube, 4 CPU / 8 GiB).
- Obrazy Bookinfo: `docker.io/istio/examples-bookinfo-*-v{1,2,3}:1.20.3`.
- Klient obciążeniowy: `samples/httpbin/sample-client/fortio-deploy.yaml` (obraz `fortio/fortio`).

## Pułapki

| Pułapka | Objaw | Rozwiązanie |
|---|---|---|
| Profil `demo` bez dodatków | brak Kiali, Grafany, Prometheusa | `kubectl apply -f samples/addons/*.yaml` |
| Zły adres Kiali | pusta strona pod `/` | `http://localhost:20001/kiali/` |
| Etykieta namespace po wdrożeniu | Pody `1/1` | usuń Pody po oznaczeniu namespace |
| Ręczny nagłówek `end-user` | brak efektu | logowanie `jason` / ciasteczko sesji |
| Brak `tcp.maxConnections` | 100% kodu 200 w CB | dodaj limit połączeń |
| Obciążenie przez `productpage` | brak 503 nawet przy `-c 16` | obciążaj `reviews` bezpośrednio |
| `outlierDetection` w ćwiczeniu podstawowym | 503 ~100% od razu | zostaw tylko `connectionPool` |
| Fault injection przy `all-v1` | brak efektu | ustaw `jason` na v2/v3 |
| `metrics-server` mylony z Istio | `kubectl top` nie działa | `minikube addons enable metrics-server` |

## Kryteria odbioru

- `nix build path:.#docker-student` przechodzi; PDF bez ostrzeżeń.
- Cały rozdział wykonany od zera na świeżym klastrze (skrypt `/tmp/verify-istio.sh`).
- Każda `*Weryfikacja:*` potwierdzona pomiarem.
- Materiały w ZIP-ie: `materialy/istio/` (bookinfo, manifesty, fortio).
