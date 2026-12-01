#pagebreak()

= Część V. Service Mesh z Istio

Service Mesh jest warstwą infrastruktury, która zarządza komunikacją między mikroserwisami. Istio implementuje ją jako *sidecar*: do każdego Poda kontroler wstrzykuje dodatkowy kontener z proxy Envoy, które przejmuje ruch wychodzący i wchodzący do aplikacji. Routing, wstrzykiwanie wad, mTLS i telemetria dzieją się w proxy, bez zmian w kodzie aplikacji.

Część korzysta z aplikacji #emph[Bookinfo] — czterech mikroserwisów (`productpage`, `details`, `reviews`, `ratings`) z oficjalnej dokumentacji Istio. Obrazy są publiczne (`docker.io/istio/examples-bookinfo-*:1.20.3`), więc nie trzeba ich budować.

== Punkt startowy

Część V jest samodzielna: student zaczyna od pustego klastra. Wymagania:

- Minikube z Kubernetes 1.33–1.37 (Istio 1.32 wspiera ten zakres).
- 4 CPU i 8 GiB RAM: istiod, dwie bramki oraz Prometheus, Grafana i Kiali.
- `kubectl` i `helm` na stanowisku.
- Dostęp do Internetu (obrazy Istio i Bookinfo).
- Wolne porty lokalne 20001 (Kiali), 3000 (Grafana), 9090 (Prometheus).

Potrzebny jest *pełny* katalog release `istio-1.32.0` z podkatalogiem `samples/`. Zawiera on manifesty Bookinfo (`samples/bookinfo`) oraz dodatki obserwacyjne (`samples/addons`). Sam plik `istioctl` nie wystarczy.

== Plan pracy

#table(
  columns: (auto, 1fr, 1fr), inset: 6pt, stroke: 0.4pt,
  table.header([*Zadanie*], [*Zakres*], [*Efekt*]),
  [A], [Instalacja Istio 1.32 i dodatków: Prometheus, Grafana, Kiali], [istiod, bramki i trzy narzędzia w stanie Running],
  [B], [Bookinfo, wstrzykiwanie sidecarów, bramka], [strona /productpage w przeglądarce],
  [B1], [Pierwsze spojrzenie w Kiali], [graf z czterema usługami i trzema wersjami `reviews`],
  [C], [DestinationRule i VirtualService: wersja v1 oraz ważenie 50/50], [ruch rozdzielony między wersje, widoczny w przeglądarce i Kiali],
  [D], [Routing po tożsamości użytkownika: jason na v3], [zalogowany użytkownik widzi inne recenzje],
  [E], [Fault injection: opóźnienie i błąd 500], [strona wolniejsza lub z błędem, wzrost p95 albo 5xx w Kiali],
  [F], [Circuit breaking z klientem fortio], [błędy 503 rosnące ze współbieżnością],
  [G], [Metryki w Grafanie i Prometheusie], [wykres błędów i zapytanie PromQL],
  [H], [Zadanie samodzielne: ważenie 50/30/20 i limity], [własna konfiguracja z pomiarem i obserwacją],
)

== A. Instalacja Istio i dodatków obserwacyjnych

Instalator pobiera pełny release, w tym `samples/`. Wersję trzeba podać jawnie, inaczej pobrany zostanie najnowszy wydany release:

```bash
curl -L https://istio.io/downloadIstio | ISTIO_VERSION=1.32.0 sh -
cd istio-1.32.0
export PATH="$PWD/bin:$PATH"
istioctl version --client
```

Instalacja z profilem `demo`:

```bash
istioctl install --set profile=demo -y
kubectl get pods -n istio-system
```

Profil `demo` opisuje dokumentacja jako konfigurację do prezentacji funkcji Istio o umiarkowanych wymaganiach, odpowiednią dla Bookinfo; ostrzega przy tym, że włącza duży wolumen śledzenia i logów dostępu, więc nie służy do testów wydajności. Instaluje *tylko* płaszczyznę sterowania i bramki:

#table(
  columns: (1fr, auto), inset: 6pt, stroke: 0.4pt,
  table.header([*Składnik*], [*Profil demo*]),
  [`istiod`], [tak],
  [`istio-ingressgateway`], [tak],
  [`istio-egressgateway`], [tak],
  [Kiali, Prometheus, Grafana, Jaeger], [*nie*],
)

*Profil `demo` nie zawiera Kiali, Prometheusa ani Grafany.* Bez tych dodatków nie ma ani grafu w Kiali, ani metryk Istio, ani dashboardów Grafany. Oficjalna instrukcja Getting Started każe po instalacji Istio wdrożyć je z katalogu `samples/addons`.

Instalacja trzech potrzebnych dodatków (z katalogu `istio-1.32.0`):

```bash
kubectl apply -f samples/addons/prometheus.yaml
kubectl apply -f samples/addons/grafana.yaml
kubectl apply -f samples/addons/kiali.yaml

kubectl rollout status deployment/prometheus -n istio-system --timeout=300s
kubectl rollout status deployment/grafana -n istio-system --timeout=300s
kubectl rollout status deployment/kiali -n istio-system --timeout=300s
kubectl get pods -n istio-system
```

Katalog zawiera też `jaeger.yaml` i `loki.yaml`. Na stanowisku z 8 GiB RAM nie są potrzebne do ćwiczenia; można je dodać później (`kubectl apply -f samples/addons`).

*`metrics-server` nie jest składnikiem Istio* i nie jest potrzebny, by Kiali, Prometheus ani Grafana działały. Jest potrzebny tylko do `kubectl top` i do HPA. W Minikube włącza się go osobną komendą: `minikube addons enable metrics-server`.

Dostęp do narzędzi — najprościej przez wbudowaną komendę:

```bash
istioctl dashboard kiali      # http://localhost:20001/kiali/
istioctl dashboard grafana    # http://localhost:3000
istioctl dashboard prometheus # http://localhost:9090
```

Kiali w tym dodatku jest serwowany pod `/kiali/`, a nie pod `/`; adres `http://localhost:20001` bez końcówki nie pokaże interfejsu. Kiali ma włączone uwierzytelnianie `anonymous` — nie trzeba się logować. Grafana ma wyłączone logowanie podstawowe (`GF_AUTH_ANONYMOUS_ENABLED=true`, rola Admin). Jeżeli `istioctl dashboard` nie uruchomi się w środowisku bez przeglądarki, równoważne jest przekierowanie portu:

```bash
kubectl -n istio-system port-forward svc/kiali 20001:20001
```

*Weryfikacja:* `kubectl get pods -n istio-system` pokazuje `istiod`, `istio-ingressgateway`, `istio-egressgateway`, `prometheus`, `grafana` i `kiali` w stanie `Running`. Przy włączonym przekierowaniu `curl -s -o /dev/null -w "%{http_code}" http://localhost:20001/kiali/api/status` zwraca `200`, a treść odpowiedzi zawiera wpisy `Prometheus` i `Grafana` z numerami wersji — Kiali widzi oba systemy.

== B. Bookinfo, sidecary i bramka

Etykietę na namespace należy założyć przed wdrożeniem Podów. Pody utworzone przed oznaczeniem namespace nie mają sidecara.

```bash
kubectl label namespace default istio-injection=enabled --overwrite
kubectl apply -f samples/bookinfo/platform/kube/bookinfo.yaml
kubectl get pods
```

Obrazy `reviews` startują dłużej niż `productpage` (kilkadziesiąt sekund). Przed testami routingu należy poczekać na gotowość wszystkich Podów; do tego czasu strona odpowiada, ale zamiast recenzji pokazuje `Sorry, product reviews are currently unavailable for this book.`. Gotowość sprawdza się poleceniem:

```bash
for a in productpage details reviews ratings; do
  kubectl wait --for=condition=ready pod -l app=$a --timeout=300s
done
```

Po chwili każdy z sześciu Podów ma dwa kontenery (`2/2`): aplikację i `istio-proxy`. Sprawdzenie:

```bash
kubectl get pod -l app=productpage -o jsonpath='{.items[0].spec.containers[*].name}'
istioctl proxy-status
```

Bramka i trasa do `productpage`:

```bash
kubectl apply -f samples/bookinfo/networking/bookinfo-gateway.yaml
kubectl get svc istio-ingressgateway -n istio-system
```

W Minikube usługa bramki ma typ `LoadBalancer`, ale pozostaje w stanie `pending`. Ruch wchodzi przez NodePort przypisany do portu 80:

```bash
export INGRESS_PORT=$(kubectl -n istio-system get service istio-ingressgateway \
  -o jsonpath='{.spec.ports[?(@.name=="http2")].nodePort}')
export INGRESS_HOST=$(minikube ip -p zsr)
echo "http://$INGRESS_HOST:$INGRESS_PORT/productpage"
```

Adres należy otworzyć w przeglądarce. Strona pokazuje opis książki i recenzje. Na tym etapie nie ma jeszcze reguł routingu, więc usługa `reviews` rozdziela ruch na trzy wersje losowo: przy kolejnych odświeżeniach gwiazdki pojawiają się i znikają.

Wersję widać po wyglądzie recenzji, bez zaglądania do HTML:

#table(
  columns: (auto, 1fr), inset: 6pt, stroke: 0.4pt,
  table.header([*Wersja*], [*Wygląd recenzji*]),
  [`reviews-v1`], [brak gwiazdek],
  [`reviews-v2`], [czarne gwiazdki],
  [`reviews-v3`], [czerwone gwiazdki],
)

== B1. Pierwsze spojrzenie w Kiali

Kiali uruchamia się poleceniem z zadania A. W przeglądarce pod adresem `http://localhost:20001/kiali/` należy:

1. Wybrać *Graph* i w polu *Namespace* ustawić `default`. Graf pokazuje `productpage`, `details`, `reviews` i `ratings`.
2. Włączyć widok wersji: *Display* → *Versioned App Graph*. Wtedy `reviews-v1`, `reviews-v2` i `reviews-v3` są osobnymi węzłami.
3. Wygenerować ruch (polecenie niżej) i wrócić do grafu. Na strzałkach pojawia się ruch, a przy węzłach — liczba żądań na sekundę i odsetek błędów.
4. Kliknąć węzeł `reviews` i wybrać *Workloads* → `reviews-v3`: widoczne są metryki i logi tej wersji.

Ruch generuje się `curl`em, bo działa na każdym stanowisku bez instalowania dodatkowych narzędzi:

```bash
# 50 żądań przez bramkę
for i in $(seq 50); do
  curl -s -o /dev/null http://$INGRESS_HOST:$INGRESS_PORT/productpage
done
```

Ruch ciągły podczas obserwacji grafu (przerwać klawiszami Ctrl+C):

```bash
while true; do
  curl -s -o /dev/null http://$INGRESS_HOST:$INGRESS_PORT/productpage
  sleep 0.2
done
```

Narzędzie `ab` nie nadaje się do bramki Istio: wysyła żądania protokołem HTTP/1.0, a bramka odpowiada `426 Upgrade Required`. Można go użyć tylko przez przekierowanie portu do Poda (np. `kubectl port-forward svc/productpage 9080:9080`), ale wtedy ruch omija bramkę i graf pokazuje inne źródło. Do obciążania usług w mesh służy `fortio` z zadania F.

Graf pokazuje ruch z wybranego okna czasu (domyślnie kilka minut). Zmiany reguł widać po odświeżeniu strony i odczekaniu kilkudziesięciu sekund.

*Weryfikacja:* `curl -s -o /dev/null -w "%{http_code}" http://$INGRESS_HOST:$INGRESS_PORT/productpage` zwraca `200`. Wszystkie Pody mają `2/2`. `istioctl proxy-status` wymienia sześć Podów i wersję `1.32.0`. Po wygenerowaniu ruchu w Kiali graf ma cztery usługi, a w widoku wersji trzy węzły `reviews` z niezerowym ruchem.

== C. Wersje i ważenie ruchu

`DestinationRule` definiuje subzestawy (wersje) na podstawie etykiet Podów. `VirtualService` decyduje, do którego subzestawu trafi żądanie.

```bash
kubectl apply -f samples/bookinfo/networking/destination-rule-all.yaml
kubectl apply -f samples/bookinfo/networking/virtual-service-all-v1.yaml
kubectl get destinationrule,virtualservice
```

Cały ruch do `reviews` idzie teraz do wersji v1. W przeglądarce każde odświeżenie pokazuje recenzje bez gwiazdek. W Kiali po kilkudziesięciu sekundach cały ruch do `reviews` idzie do węzła `reviews-v1`.

Ważenie 50/50 między v1 i v3:

```bash
kubectl apply -f samples/bookinfo/networking/virtual-service-reviews-50-v3.yaml
```

Po odświeżeniu strony kilka razy widać na przemian recenzje bez gwiazdek (v1) i z czerwonymi gwiazdkami (v3). W Kiali w widoku wersji ruch rozkłada się na dwa węzły: `reviews-v1` i `reviews-v3`.

Sprawdzenie w terminalu, jeśli wynik ma być policzony:

```bash
for i in 1 2 3 4 5 6; do
  curl -s http://$INGRESS_HOST:$INGRESS_PORT/productpage | grep -o 'reviews-v[0-9]' | head -1
done
```

*Weryfikacja:* w przeglądarce występują na przemian oba wyglądy recenzji; w kilku żądaniach z terminala występują `reviews-v1` i `reviews-v3`; w Kiali oba węzły mają ruch. Po przywróceniu `virtual-service-all-v1.yaml` wynikiem jest wyłącznie `reviews-v1`.

== D. Routing po tożsamości użytkownika

Nagłówek `end-user` dodaje *samo `productpage`* do swoich wywołań `reviews` i bierze go z sesji użytkownika. Nagłówek dołożony do żądania przeglądarki nie jest przekazywany dalej, więc reguła dopasowująca `end-user` nie zadziała.

`productpage` buduje nagłówek `end-user` z ciasteczka sesji (`session`), a nie z nagłówka przychodzącego żądania. Bez zalogowania nie ma sesji, więc nie ma nagłówka. To nie błąd Istio — to sposób działania aplikacji Bookinfo.

Reguła: użytkownik `jason` ma trafiać na `reviews` v3, cała reszta na v1.

```bash
kubectl apply -f materialy/istio/manifests/virtual-service-reviews-jason-v3.yaml
```

Plik z materiałów ustawia `jason` na subzestaw `v3`. Odpowiednik z dokumentacji (`samples/bookinfo/networking/virtual-service-reviews-test-v2.yaml`) kieruje tego użytkownika na `v2` — różnica jest tylko w numerze subzestawu. Oba warianty dają gwiazdki, ale v3 ma gwiazdki czerwone, a v2 czarne.

Test w przeglądarce: otwórz `/productpage`, kliknij *Sign in*, zaloguj się jako `jason` z pustym hasłem, odśwież stronę. Pojawiają się czerwone gwiazdki (v3). Wyloguj się — gwiazdki znikają. W Kiali (widok wersji) ruch od `productpage` do `reviews` idzie wtedy do węzła `reviews-v3`.

Ten sam test w terminalu, bez przeglądarki:

```bash
# logowanie użytkownika jason; hasło jest puste
curl -s -c /tmp/cookies.txt -o /dev/null -X POST -d "username=jason&password=" \
  http://$INGRESS_HOST:$INGRESS_PORT/login

# żądanie z ciasteczkiem sesji
curl -s -b /tmp/cookies.txt http://$INGRESS_HOST:$INGRESS_PORT/productpage \
  | grep -o 'reviews-v[0-9]' | head -1

# żądanie bez ciasteczka
curl -s http://$INGRESS_HOST:$INGRESS_PORT/productpage \
  | grep -o 'reviews-v[0-9]' | head -1
```

*Weryfikacja:* w przeglądarce po zalogowaniu jako `jason` są czerwone gwiazdki, a po wylogowaniu nie ma gwiazdek. W terminalu pierwsze żądanie zwraca `reviews-v3`, drugie `reviews-v1`. W Kiali węzeł `reviews-v3` ma ruch, a pozostałe wersje nie. Jeżeli oba żądania zwracają to samo, należy sprawdzić, czy `curl` zapisał ciasteczko (`cat /tmp/cookies.txt`) i czy reguła została zastosowana (`kubectl get virtualservice reviews -o yaml`).

== E. Fault injection

Wady wstrzykuje się w ruch, nie w kod. Manifesty z dokumentacji wstrzykują wadę w wywołania `ratings`, ale *tylko dla użytkownika `jason`*. To wynika z tego samego mechanizmu co w zadaniu D: nagłówek `end-user` tworzy `productpage` na podstawie sesji.

Warunek wstępny: `jason` musi trafiać na wersję `reviews`, która w ogóle woła `ratings`. Wersja v1 nie woła — nie ma gwiazdek, więc i nie ma wywołania. Dlatego przed testem wad trzeba zastosować regułę z zadania D (jason → v2 albo v3):

```bash
kubectl apply -f samples/bookinfo/networking/virtual-service-reviews-test-v2.yaml
```

Opóźnienie 7 s:

```bash
kubectl apply -f samples/bookinfo/networking/virtual-service-ratings-test-delay.yaml
```

```bash
# zalogowanie jasona (ciasteczko sesji)
curl -s -c /tmp/cookies.txt -o /dev/null -X POST -d "username=jason&password=" \
  http://$INGRESS_HOST:$INGRESS_PORT/login

# pomiar czasu dla jasona i dla użytkownika anonimowego
curl -s -b /tmp/cookies.txt -o /dev/null -w 'jason: %{time_total} s\n' http://$INGRESS_HOST:$INGRESS_PORT/productpage
curl -s -o /dev/null -w 'anonim: %{time_total} s\n' http://$INGRESS_HOST:$INGRESS_PORT/productpage
```

Strona dla `jason` ładuje się około 6 s i pokazuje komunikat `Sorry, product reviews are currently unavailable for this book.` — opóźnienie 7 s przekracza limit czasu, jakiego `productpage` używa na wywołanie `reviews`. Użytkownik anonimowy nie czeka, bo jego ruch omija regułę z wadą.

W Kiali opóźnienie widać jako wzrost czasu odpowiedzi (p50/p95) dla `ratings` i `reviews` w widoku metryk węzła; wartości pojawiają się po kilkudziesięciu sekundach od wygenerowania ruchu.

Błąd HTTP 500:

```bash
kubectl apply -f samples/bookinfo/networking/virtual-service-ratings-test-abort.yaml
curl -s -b /tmp/cookies.txt http://$INGRESS_HOST:$INGRESS_PORT/productpage | grep -o 'Ratings service is currently unavailable'
```

Strona `jason` pokazuje `Ratings service is currently unavailable`, a gwiazdki znikają. Dla użytkownika anonimowego strona działa normalnie. W Kiali rośnie odsetek odpowiedzi 5xx na węźle `ratings`, a `reviews` pokazuje błędy przekazane dalej.

*Weryfikacja:* czas żądania dla `jason` wynosi około 6–7 s, a dla anonimowego poniżej 0,1 s; po przełączeniu na abort na stronie `jason` pojawia się `Ratings service is currently unavailable`; w Kiali widać wzrost p95 (delay) albo 5xx (abort). Po `kubectl delete virtualservice ratings` i ponownym `kubectl apply -f samples/bookinfo/networking/virtual-service-all-v1.yaml` zachowanie wraca do normy.

== F. Circuit breaking

Do uzyskania odpowiedzi 503 potrzebne są trzy ustawienia:

1. W `DestinationRule` musi być `tcp.maxConnections`. Samo `http1MaxPendingRequests` nie wystarcza: bez limitu połączeń Envoy otwiera nowe połączenia i nie kolejkuje żądań, więc nie odrzuca nadmiaru.
2. Ruch musi iść bezpośrednio do usługi objętej regułą. `productpage` wykonuje wywołania do `reviews` po kolei, więc przy obciążeniu przez bramkę limit połączeń nie zostaje przekroczony.
3. Klient musi mieć sidecara, ponieważ reguła działa na proxy klienta. Proces bez sidecara nie stosuje `DestinationRule`.

Reguła (materiały: `materialy/istio/manifests/destination-rule-reviews-cb.yaml`):

```yaml
apiVersion: networking.istio.io/v1
kind: DestinationRule
metadata:
  name: reviews
spec:
  host: reviews
  trafficPolicy:
    connectionPool:
      tcp:
        maxConnections: 1
      http:
        http1MaxPendingRequests: 1
        maxRequestsPerConnection: 1
  subsets:
  - name: v1
    labels: {version: v1}
  - name: v2
    labels: {version: v2}
  - name: v3
    labels: {version: v3}
```

Klient obciążeniowy: oficjalny `fortio` z katalogu `samples`, wdrożony w namespace z wstrzykiwaniem:

```bash
kubectl apply -f samples/httpbin/sample-client/fortio-deploy.yaml
kubectl rollout status deployment/fortio-deploy --timeout=180s
export FORTIO_POD=$(kubectl get pod -l app=fortio -o jsonpath='{.items[0].metadata.name}')

# kontrola: Pod powinien mieć dwa kontenery
kubectl get pod "$FORTIO_POD" -o jsonpath='{.spec.containers[*].name}'
```

Test rosnącej współbieżności. `-qps 0` oznacza brak limitu tempa, `-n` liczbę żądań:

```bash
for c in 1 2 4 8; do
  echo "=== -c $c ==="
  kubectl exec "$FORTIO_POD" -c fortio -- /usr/bin/fortio load \
    -c $c -qps 0 -n 100 -loglevel Warning http://reviews:9080/reviews/0 \
    2>&1 | grep -E 'Code 200|Code 503'
done
```

Wynik zależy od czasu odpowiedzi usługi, więc podane są zakresy z dwóch przebiegów po 100 żądań:

#table(
  columns: (auto, 1fr, 1fr), inset: 6pt, stroke: 0.4pt,
  table.header([*`-c`*], [*503*], [*Interpretacja*]),
  [1], [0%], [jedno żądanie mieści się w limicie],
  [2], [20–40%], [jedno w toku, jedno czeka, trzecie odrzucone],
  [4], [75–85%], [kolejka szybko się przepełnia],
  [8], [85–95%], [prawie wszystko odrzucone],
)

Liczby nie są dokładnie stałe — zależą od czasu odpowiedzi usługi — ale kierunek jest zawsze ten sam: im większa współbieżność, tym więcej 503.

Dowód, że to kolejka, a nie błąd aplikacji — licznik Envoya po stronie klienta:

```bash
kubectl exec "$FORTIO_POD" -c istio-proxy -- curl -s localhost:15000/stats \
  | grep 'reviews' | grep -E 'pending_overflow|upstream_rq_503'
```

Licznik `upstream_rq_pending_overflow` jest równy liczbie odpowiedzi 503. To jest dokładnie mechanizm circuit breakingu: przekroczenie puli połączeń kończy się odrzuceniem, a nie kolejką bez końca.

Wariant rozszerzony — `outlierDetection` (`materialy/istio/manifests/destination-rule-reviews-cb-outlier.yaml`). Po pierwszych błędach endpointy są wyrzucane z puli na 3 minuty, więc odsetek 503 rośnie do blisko 100% i wynik przestaje zależeć od współbieżności. To pokazuje różnicę między limitem połączeń a wykrywaniem awarii.

Test musi trwać dość długo, by kolejka się przepełniła: co najmniej 100 żądań na próbę i kilka poziomów współbieżności. Przy bardzo krótkim obciążeniu albo obciążeniu przez `productpage` wynikiem jest 100% kodu 200.

W Kiali po teście węzeł `reviews` pokazuje odpowiedzi 5xx. Ruch z Poda `fortio` jest widoczny jako osobne źródło żądań.

*Weryfikacja:* tabela wyników rośnie monotonicznie wraz z `-c`; licznik `upstream_rq_pending_overflow` jest dodatni i równy liczbie 503; w Kiali węzeł `reviews` ma niezerowy odsetek 5xx. Po `kubectl apply -f samples/bookinfo/networking/destination-rule-all.yaml` test wraca do 100% kodu 200.

== G. Metryki w Grafanie i Prometheusie

Kiali jest używany na bieżąco od zadania B1. Grafana i Prometheus pokazują te same dane jako wykresy i zapytania; przydają się, gdy trzeba porównać dłuższy okres albo zapisać wynik.

Grafana:

```bash
istioctl dashboard grafana
# http://localhost:3000, bez logowania
```

Dashboard *Istio Service Dashboard* (folder *Istio*) pokazuje RPS, odsetek błędów i percentyle czasu odpowiedzi dla wybranej usługi. Po teście circuit breakingu linia błędów 5xx rośnie.

Prometheus:

```bash
istioctl dashboard prometheus
```

Zapytanie o błędy `reviews`:

```promql
sum(rate(istio_requests_total{reporter="destination",destination_workload="reviews-v1",response_code="503"}[2m]))
```

Walidację reguł pokazuje też *Istio Config* w Kiali: obok obiektów widoczne są ostrzeżenia i błędy konfiguracji.

*Weryfikacja:* w Grafanie seria błędów rośnie po teście z zadania F, a zapytanie w Prometheusie zwraca niezerową wartość po teście i zero po przywróceniu reguły. W *Istio Config* nie ma błędów dla zastosowanych reguł.

== H. Zadanie samodzielne

1. Skonfiguruj ważenie ruchu `reviews`: 50% v1, 30% v2, 20% v3. Sprawdź rozkład co najmniej 30 żądaniami, zliczając `reviews-v1`, `reviews-v2`, `reviews-v3`, i porównaj z grafem w Kiali.
2. Wstrzyknij 3-sekundowe opóźnienie dla 10% żądań do `ratings`, ale tylko dla `jason` (warunek: `jason` na wersję `reviews` z gwiazdkami). Obserwuj p95 w Kiali.
3. Ogranicz pulę połączeń do `details` do trzech połączeń i sprawdź, przy jakiej współbieżności pojawiają się 503.
4. Wygeneruj obciążenie i wskaż w Kiali oraz Grafanie moment, w którym rosną błędy.

Kryteria odbioru: `kubectl get destinationrule,virtualservice` pokazuje wszystkie reguły; strona odpowiada; student pokazuje graf w Kiali i wykres błędów w Grafanie oraz podaje liczby z testu obciążeniowego.

== Diagnostyka

#table(
  columns: (1.15fr, 0.95fr, 1.6fr), inset: 5pt, stroke: 0.4pt,
  table.header([*Objaw*], [*Przyczyna*], [*Rozwiązanie*]),
  [Brak Kiali, Grafany, Prometheusa], [profil `demo` ich nie zawiera], [wdroż dodatki z katalogu `samples/addons`],
  [Kiali nie rysuje grafu], [brak Prometheusa lub brak ruchu], [wdroż Prometheusa; wygeneruj ruch],
  [`http://localhost:20001` puste], [Kiali jest pod ścieżką `/kiali/`], [otwórz `http://localhost:20001/kiali/`],
  [Pod ma `1/1`, brak sidecara], [etykieta namespace po wdrożeniu], [usuń Pody po oznaczeniu namespace],
  [`Sorry, product reviews…` bez wstrzykniętej wady], [Pody `reviews` nie są jeszcze gotowe], [poczekaj: `kubectl wait` dla `productpage`, `details`, `reviews`, `ratings`],
  [`curl -H "end-user: jason"` bez efektu], [`productpage` bierze nagłówek z sesji], [zaloguj się jako `jason` lub użyj ciasteczka],
  [Delay i abort bez efektu], [brak sesji `jason` albo `reviews` v1 nie woła `ratings`], [zaloguj `jasona`; ustaw `jason` na v2 lub v3],
  [Brak 503 w teście CB], [brak `tcp.maxConnections`], [dodaj limit połączeń do `DestinationRule`],
  [Brak 503 przy `-c 8`], [ruch idzie przez `productpage`], [obciążaj `reviews` bezpośrednio z Poda z sidecarem],
  [503 od razu około 100%], [działa `outlierDetection`], [usuń `outlierDetection`, zostań przy `connectionPool`],
  [Adres bramki `<pending>`], [Minikube nie ma LoadBalancera], [użyj NodePort i `minikube ip -p zsr`],
  [`ab` zwraca `426 Upgrade Required`], [`ab` wysyła HTTP/1.0, bramka wymaga HTTP/1.1], [użyj `curl` albo `fortio`],
  [`kubectl top` nie działa], [`metrics-server` wyłączony], [`minikube addons enable metrics-server`],
)

== Pytania końcowe i źródła

1. Gdzie w Podzie Bookinfo działa proxy Envoy i jak to sprawdzić?
2. Czym różni się `DestinationRule` od `VirtualService`?
3. Dlaczego nagłówek `end-user` trzeba „wytworzyć” logowaniem, a nie da się go po prostu dopisać do żądania?
4. Które pole `DestinationRule` odpowiada za odrzucanie żądań przy circuit breakingu i dlaczego samo `http1MaxPendingRequests` nie wystarcza?
5. Co się dzieje z ruchem, gdy `outlierDetection` wyrzuci wszystkie endpointy?

#link("https://istio.io/latest/docs/setup/getting-started/")[Getting Started] · #link("https://istio.io/latest/docs/setup/additional-setup/config-profiles/")[Profile instalacji] · #link("https://istio.io/latest/docs/examples/bookinfo/")[Bookinfo] · #link("https://istio.io/latest/docs/tasks/traffic-management/request-routing/")[Request Routing] · #link("https://istio.io/latest/docs/tasks/traffic-management/fault-injection/")[Fault Injection] · #link("https://istio.io/latest/docs/tasks/traffic-management/circuit-breaking/")[Circuit Breaking] · #link("https://istio.io/latest/docs/ops/integrations/kiali/")[Kiali] · #link("https://istio.io/latest/docs/ops/integrations/grafana/")[Grafana] · #link("https://istio.io/latest/docs/ops/diagnostic-tools/istioctl-analyze/")[Istioctl Analyze]
