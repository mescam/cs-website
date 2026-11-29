# Plan redakcyjny — Service Mesh z Istio (Część V)

Dokument decyzyjny dla nowej części skryptu `1-docker.typ`. Nie jest materiałem studenckim.

## Miejsce w kursie

Część V idzie po GitOps (Część IV) i przed Cert-Manager (Część VI). Student zaczyna od pustego klastra (nie wymaga stanu z Części I–IV). Celem jest poznanie service mesh: routing ruchu, wstrzykiwanie wad, circuit breaking i telemetria.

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
| Kiali + Grafana jako osobny stos | w Części V jako część demo |
| Istio + ArgoCD (GitOps dla mesh) | rozszerzenie |

## Zmiany względem starego skryptu (`6-servicemesh.tex`)

| Problem w wersji starej | Korekta |
|---|---|
| `istio:latest` | `istioctl 1.32.0` (pin) |
| brak wersji K8s | `--kubernetes-version=v1.35.0` |
| Kiali jako osobny chart | profil `demo` (Kiali + Grafana + Prometheus w istio-system) |
| brak `*Weryfikacja:*` | każde zadanie ma `*Weryfikacja:*` |
| obrazy `docker.io/istio/examples-bookinfo-*:1.20.3` (publiczne) | bez zmiany — pinowane |
| routing po nagłówku przez bramkę | **nie działa** (nagłówek jest dla ruchu między serwisami); test przez `istioctl analyze` + port-forward |
| brak diagnostyki | katalog pułapek |

## Szkielet zadań

| Zadanie | Treść | Kryterium |
|---|---|---|
| A | Instalacja Istio 1.32 z profilem demo | istiod, bramki, Kiali/Grafana gotowe |
| B | Wdrożenie Bookinfo + etykieta na namespace + bramka | strona /productpage z recenzjami |
| C | Routing: DestinationRule + VirtualService (all-v1, 50/50, po nagłówku) | każdy wariant daje inny wygląd |
| D | Fault injection: delay 7 s + abort 50% | strona ładuje się 7 s wolniej / część 500 |
| E | Circuit breaking + telemetria Kiali/Grafana | 5xx pod obciążeniem; wykresy |
| F | Zadanie samodzielne (routing + wstrzyknięcie + obciążenie) | `kubectl get` pokazuje reguły |

## Wersje

- Istio `1.32.0` (istioctl + profile demo).
- Kubernetes `1.35.0` (Minikube, w zakresie wsparcia Istio 1.32).
- Obrazy Bookinfo: `docker.io/istio/examples-bookinfo-{productpage,details,reviews,ratings}-v{1,2,3}:1.20.3` (publiczne).
- Minikube: 4 CPU / 8 GiB RAM (profil demo uruchamia Kiali + Grafana + Prometheus).

## Pułapki

| Pułapka | Objaw | Rozwiązanie |
|---|---|---|
| Namespace bez etykiety | brak sidecarów | `kubectl label namespace default istio-injection=enabled` + usunięcie Poda |
| Profil `default` zamiast `demo` | brak Kiali/Grafany | `istioctl uninstall -y` i `istioctl install --set profile=demo` |
| Brak LoadBalancer w Minikube | adres bramki `<pending>` | NodePort (32745 na 80) + `minikube ip` |
| Routing po nagłówku przez bramkę | brak różnicy | test przez port-forward + `istioctl analyze` |
| Delay 7 s + timeout 10 s | opóźnienie | zmniejsz timeout albo delay |
| Kiali nie pokazuje przepływu | brak ruchu | wygeneruj ruch; sprawdź etykietę |

## Kryteria odbioru

- `nix build path:.#docker-student` przechodzi.
- PDF kompiluje się bez ostrzeżeń.
- Polecenia A–F wykonane na czystym klastrze Minikube 1.35.0.
- Każda `*Weryfikacja:*` potwierdzona pomiarem.
- `kubeconform -strict` (CRD Istio pomijane) przechodzi dla manifestów.
- Materiały w ZIP-ie: `materialy/istio/`.
