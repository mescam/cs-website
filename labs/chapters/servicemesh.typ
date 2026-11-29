#pagebreak()

= Część V. Service Mesh z Istio

Service Mesh jest warstwą infrastruktury, która zarządza komunikacją między mikroserwisami. Istio implementuje ją jako *sidecar*: do każdego Poda włącza kontroler dodatkowy kontener z proxy Envoy, które przejęcie ruchu wchodzi i wychodzącego z aplikacji. Kontrola ruchu (routing, fault injection), bezpieczeństwo (mTLS między usługami) i telemetria (metryki, ślady, logi) dzieją się w proxy, bez modyfikacji kodu aplikacji.

Część korzysta z aplikacji #emph[Bookinfo] — czterech mikroserwisów (`productpage`, `details`, `reviews`, `ratings`) z oficjalnej dokumentacji Istio. Obrazy są publiczne (`docker.io/istio/examples-bookinfo-*:1.20.3`), więc nie trzeba ich budować.

== Punkt startowy

Część V wymaga działającego Minikube z Kubernetes 1.33–1.37 (Istio 1.32 wspiera ten zakres) oraz narzędzi `kubectl`, `helm` i `istioctl`. Istio instaluje się z profilu `demo`, który uruchamia również Kiali, Grafanę i Prometheus w namespace `istio-system` — dzięki temu w ramach jednej części student widzi telemetrię i routing.

Wymagania dla klastra:

- 4 CPU i 8 GiB RAM (profil demo uruchamia istiod, bramki, Kiali, Grafanę i Prometheusa).
- Dostęp do Internetu (pobieranie obrazów).
- Porty 8080 i 15021 (brama HTTP) oraz 20001 (Kiali) dostępne na hoście.

== Plan pracy

#table(
  columns: (auto, 1fr, 1fr), inset: 6pt, stroke: 0.4pt,
  table.header([*Zadanie*], [*Zakres*], [*Efekt*]),
  [A], [Instalacja Istio 1.32 z profilem demo], [istiod, ingress/egress gateway, Kiali i Grafana gotowe],
  [B], [Wdrożenie Bookinfo i eksponowanie przez bramkę], [strona /productpage z recenzjami w przeglądarce],
  [C], [Routing ruchu: DestinationRule i VirtualService], [ważenie 50/50, routing po nagłówku],
  [D], [Fault injection: delay i abort], [strona ładuje się 7 s wolniej, część żądań z 500],
  [E], [Circuit breaking i telemetria w Kiali/Grafanie], [błędy 503 pod obciążeniem, wykresy ruch],
  [F], [Zadanie samodzielne: routing i wstrzyknięcie błędów], [własny scenariusz z pomiarem],
)

== A. Instalacja Istio z profilem demo

Profil `demo` włącza wstrzykiwanie sidecarów do namespace'u z etykietą `istio-injection=enabled`, uruchamia bramki (egress i ingress) oraz narzędzia obserwacyjności (Kiali, Grafana, Prometheus).

Na stanowisku należy pobrać istioctl 1.32.0 i zainstalować Istio:

```bash
# pobranie istioctl (wersja 1.32.0 wspiera Kubernetes 1.33–1.37)
curl -L https://github.com/istio/istio/releases/download/1.32.0/istioctl-1.32.0-linux-amd64.tar.gz -o istioctl-1.32.0.tar.gz
tar -xzf istioctl-1.32.0.tar.gz
export PATH="$PWD/istioctl:$PATH"
istioctl version

# instalacja z profilem demo
istioctl install --set profile=demo -y
```

`istioctl install` tworzy namespace `istio-system`, Deployment `istiod`, bramki (Deploy `istio-ingressgateway` i `istio-egressgateway`) oraz narzędzia. Zamiast profilu demo można użyć `default` (tylko istiod i bramki) albo zainstalować przez Helm: `helm install istio istio/istio -n istio-system --create-namespace --version 1.32.0 --set profile=demo`.

*Weryfikacja:* `kubectl get pods -n istio-system` pokazuje co najmniej `istiod`, `istio-ingressgateway` i `istio-egressgateway` w stanie `Running`. `istioctl version --remote` zwraca `1.32.0`.

== B. Wdrożenie aplikacji Bookinfo

Bookinfo to cztery mikroserwisy: `productpage` (frontend), `details` (opis książki), `reviews` (recenzje, trzy wersje) i `ratings` (oceny). Wersje `reviews` różnią się wyglądem: v1 bez gwiazdek, v2 z liczbą, v3 z gwiazdkami.

Materiały do części V są w katalogu `materialy/istio` (w `docker-materialy.zip` w sekcji `istio`). Rozpakuj je:

```bash
cd materialy/istio
kubectl apply -f bookinfo/bookinfo.yaml
kubectl get pods
```

Pody są w namespace `default`. Bez etykiety `istio-injection=enabled` kontroler Istio nie wstrzykuje sidecarów Envoy. Należy oznaczyć namespace:

```bash
kubectl label namespace default istio-injection=enabled
```

Pody utworzone *przed* oznaczeniem nie mają sidecarów. Trzeba je usunąć i odtworzyć:

```bash
kubectl delete pods -l app=productpage
kubectl delete pods -l app=reviews
kubectl delete pods -l app=details
kubectl delete pods -l app=ratings
kubectl get pods -o wide
```

Po odtworzeniu każdy Pod ma dwa kontenery: aplikację i `istio-proxy` (Envoy). `kubectl describe pod <nazwa>` pokazuje wstrzyknięty kontener i jego zmienne środowiskowe (`ISTIO_META_*`).

Aby aplikacja była dostępna spoza klastra, należy ją podłączyć do bramki Istio:

```bash
kubectl apply -f bookinfo/bookinfo-gateway.yaml
```

Plik zawiera obiekt `Gateway` (nasłuchuje na porcie 8080) i `VirtualService` (kieruje `/productpage`, `/static`, `/login`, `/logout`, `/api/v1/products` do usługi `productpage`).

Adres bramki:

```bash
kubectl get svc istio-ingressgateway -n istio-system
```

W Minikube typ `LoadBalancer` pokazuje `<pending>`; ruch trafia do bramki przez NodePort (32745 na 80). Adres to IP węzła Minikube:

```bash
minikube ip
```

W przeglądarce: `http://<IP>:32745/productpage`. Należy zobaczyć stronę z opisem książki i recenzjami.

*Weryfikacja:* strona `/productpage` odpowiada. `kubectl get pods -n default` pokazuje cztery Pody z `istio-proxy`. `kubectl describe pod productpage-v1-* | grep -i container` pokazuje dwa kontenery.

== C. Routing ruchu: DestinationRule i VirtualService

`DestinationRule` opisuje, jak łączyć się z usługą (subzestawy = wersje). `VirtualService` opisuje, jak kierować ruch (do których subzestawów, z jakim ważeniem).

```bash
# DestinationRule — definiuje subzestawy v1/v2/v3 dla reviews i v1 dla reszty
kubectl apply -f manifests/destination-rule-all.yaml

# VirtualService — kieruje 100% ruchu do v1
kubectl apply -f manifests/virtual-service-all-v1.yaml

# sprawdź
kubectl get destinationrule, virtualservice
```

Odświeżanie strony `/productpage` powinno pokazywać recenzje #emph[bez gwiazdek] (reviews v1).

*Ważenie 50/50:* należy zastąpić wirtualny serwer `reviews` regułą kierującą połowę ruchu na v1, połowę na v2:

```bash
kubectl apply -f manifests/virtual-service-reviews-v1-v2.yaml
```

Odświeżanie strony pokazuje raz recenzje bez gwiazdek (v1), raz z liczbą ocen (v2).

*Routing po nagłówku:* v3 ma gwiazdki. Ruch użytkownika `test-user` kieruje się na v3, reszta na v1:

```bash
kubectl apply -f manifests/virtual-service-reviews-v3.yaml
```

Weryfikacja:

```bash
# z nagłówkiem end-user: test-user — v3 (gwiazdki)
curl -s -H "end-user: test-user" http://<IP>:32745/productpage | grep -o 'stars\|book_info'

# bez nagłówka — v1 (bez gwiazdek)
curl -s http://<IP>:32745/productpage | grep -o 'stars\|book_info'
```

*Weryfikacja:* każdy wariant routingowy daje inny wygląd recenzji; `kubectl get virtualservice -o yaml reviews` pokazuje aktualną regułę; Kiali (zadanie E) pokazuje przepływ między subzestawami.

== D. Fault Injection: delay i abort

Istio wstrzykuje wady *w ruchu*, nie w kodzie. Wirtualny serwer `reviews` może opóźnić żądanie o 7 s albo zwrócić 500.

*Opóźnienie:*

```bash
kubectl apply -f manifests/virtual-service-reviews-delay.yaml
```

Odświeżenie strony `/productpage` trwa ~7 s dłużej niż przed. Strona się ładuje, ale recenzje pojawiają się z opóźnieniem (timeout `productpage` domyślnie 10 s).

*Błąd HTTP 500 dla 50% żądań:*

```bash
kubectl apply -f manifests/virtual-service-reviews-abort.yaml
```

Co drugie odświeżenie strony pokazuje w sekcji recenzji komunikat „nie udało się pobrać recenzji" (500). Zapisz w przeglądarce wynik `F12` → *Network* → odpowiedź z `reviews`: część to 200, część 500.

*Weryfikacja:* delay — czas ładowania rośnie do ~7 s; abort — część żądań z kodem 500. Po usunięciu reguł (`kubectl delete virtualservice reviews` i ponowny `apply -f manifests/virtual-service-all-v1.yaml`) strona wraca do stanu v1.

== E. Circuit breaking i telemetria

*Circuit breaking* ogranicza liczbę równoległych połączeń do usługi. W `DestinationRule` dla `reviews` można ustawić `connectionPool.http.http1MaxPendingRequests: 2` i `maxRequestsPerConnection: 1`:

```bash
kubectl apply -f manifests/destination-rule-reviews-cb.yaml
```

Pod obciążeniem (np. `ab -n 100 -c 5 http://<IP>:32745/productpage` albo `fortio -c 5 -t 10s <adres>`) niektóre żądania kończą się 503 — proxy odrzuca nadmiarowy ruch.

*Weryfikacja:* pod obciążeniem pojawiają się błędy 503; `kubectl get virtualservice` pokazuje aktywną regułę; w Kiali (zadanie E) widoczny jest wzrost `5xx` dla `reviews`.

*Telemetria w Kiali i Grafanie:*

```bash
kubectl -n istio-system port-forward svc/kiali 20001:20001
```

Kiali: `http://localhost:20001` (login: `admin` / hasło z `kubectl -n istio-system get secret kiali -o jsonpath='{.data.adminPassword}' | base64 -d`). Wykres pokazuje Pody i strzałki między nimi; etykieta `5xx` rośnie po wstrzyknięciu błędów.

```bash
kubectl -n istio-system port-forward svc/grafana 3001:3000
```

Grafana: `http://localhost:3001` (login: `admin` / `admin`). Dashboard *Istio* pokazuje RPS, latencję p95 i błędy dla usług Bookinfo.

*Weryfikacja:* wykres Kiali pokazuje przepływ ruchu; dashboard Grafana ma serie `istio_requests_total` dla `productpage` i `reviews`.

== F. Zadanie samodzielne

Należy zaprojektować i zrealizować scenariusz z routingiem i wstrzyknięciem wad:

1. Skonfiguruj routing tak, aby 50% ruchu do `reviews` szło na v2, 30% na v3, 20% na v1 (trzy reguły w jednym wirtualnym serwerze).
2. Wstrzyknij 3-s opóźnienie dla 10% żądań do `ratings` (fault delay).
3. Ogranicz liczbę równoległych połączeń do `details` do 3 (circuit breaking).
4. Wygeneruj obciążenie i sprawdź wyniki w Kiali i Grafanie.

Kryteria odbioru: `kubectl get destinationrule,virtualservice` pokazuje wszystkie reguły; strona odpowiada; Kiali i Grafana pokazują wzrost 5xx i p95.

== Diagnostyka

| Objaw | Przyczyna | Reguła |
|---|---|---|
| Pod nie ma `istio-proxy` | brak etykiety na namespace *przed* utworzeniem Poda | `kubectl label namespace default istio-injection=enabled` i usunięcie Poda |
| `istioctl install` kończy się `Istio is not present` | kontrola na świeżym klastrze | instalacja jest idempotentna; sprawdź `kubectl get pods -n istio-system` |
| Brak Kiali/Grafany | użyto profilu `default` zamiast `demo` | reinstalacja: `istioctl uninstall -y` i `istioctl install --set profile=demo` |
| Adres bramki `<pending>` | Minikube nie ma LoadBalancer | użyj NodePort (32745 na 80) i `minikube ip` |
| Strona ładuje się z opóźnieniem | aktywna reguła fault delay | usuń wirtualny serwer i przywróć `virtual-service-all-v1.yaml` |
| Część żądań 500 | aktywna reguła fault abort | jak wyżej |
| `5xx` rośnie pod obciążeniem | aktywny circuit breaking | usuń `destination-rule-reviews-cb.yaml` |
| Kiali nie pokazuje przepływu | brak ruchu albo namespace poza mesh | wygeneruj ruch; sprawdź etykietę `istio-injection=enabled` |

== Pytania końcowe i źródła

1. Gdzie w Podzie Bookinfo jest proxy Envoy? Jak go rozpoznać?
2. Czym `DestinationRule` różni się od `VirtualService`? Który opisuje *co*, a który *jak*?
3. Co się stanie, gdy wstrzykniesz delay 7 s dla `reviews` a timeout `productpage` to 5 s?
4. Dlaczego fault injection w Istio nie wymaga zmiany kodu aplikacji?

#link("https://istio.io/latest/docs/setup/install/istioctl/")[Instalacja Istioctl] · #link("https://istio.io/latest/docs/examples/bookinfo/")[Aplikacja Bookinfo] · #link("https://istio.io/latest/docs/tasks/traffic-management/request-routing/")[Request Routing] · #link("https://istio.io/latest/docs/tasks/traffic-management/fault-injection/")[Fault Injection] · #link("https://istio.io/latest/docs/tasks/traffic-management/circuit-breaking/")[Circuit Breaking] · #link("https://istio.io/latest/docs/ops/diagnostic-tools/istioctl/")[Istioctl] · #link("https://istio.io/latest/docs/ops/integrations/kiali/")[Kiali] · #link("https://istio.io/latest/docs/ops/integrations/grafana/")[Grafana] · #link("https://github.com/istio/istio/releases/tag/1.32.0")[Istio 1.32.0 release]
