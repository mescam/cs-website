# Materiały do Części V (Service Mesh z Istio)

Rozdział korzysta przede wszystkim z manifestów z pełnego release Istio
(`samples/bookinfo`, `samples/addons`, `samples/httpbin/sample-client`).
Pliki w tym katalogu są uzupełnieniem tam, gdzie potrzebna jest własna wersja.

| Plik | Gdzie użyty | Uwaga |
|---|---|---|
| `manifests/virtual-service-reviews-jason-v3.yaml` | zadanie D | `jason` → `reviews` v3 (wersja z dokumentacji kieruje na v2) |
| `manifests/destination-rule-reviews-cb.yaml` | zadanie F | circuit breaking: `tcp.maxConnections: 1` + pula HTTP |
| `manifests/destination-rule-reviews-cb-outlier.yaml` | zadanie F (rozszerzenie) | dodatkowo `outlierDetection`; wynik ~100% 503 |
| `manifests/fortio-deploy.yaml` | zadanie F | kopia `samples/httpbin/sample-client/fortio-deploy.yaml` |
| `manifests/destination-rule-all.yaml` | zadania C–E | kopia z `samples/bookinfo/networking` |
| `manifests/virtual-service-all-v1.yaml` | zadania C–E | kopia z `samples/bookinfo/networking` |
| `manifests/virtual-service-reviews-v1-v2.yaml` | zadanie H (przykład) | ważenie 50/50 v1/v2 |
| `bookinfo/` | awaryjnie | kopia manifestów Bookinfo, gdy brak katalogu `samples` |

Zasada: `jason` loguje się na `/productpage`; nagłówek `end-user` tworzy
`productpage` z ciasteczka sesji, więc `curl -H "end-user: jason"` nie działa.
Circuit breaking testuje się bezpośrednio na `reviews` (nie przez `productpage`).
