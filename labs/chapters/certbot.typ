#pagebreak()

= Część VI (opcjonalna). Cert-Manager — automatyczne certyfikaty TLS

Cert-Manager to kontroler Kubernetes, który automatycznie wystawia i odnawia certyfikaty X.509. W ćwiczeniu student tworzy własną PKI (SelfSigned + CA + certyfikat liściowy), a następnie podłącza Let's Encrypt (ACME) do bramki HTTP. Certyfikaty trafiają do `Secret` typ `kubernetes.io/tls`, który bramka (ingress-nginx) montuje jako certyfikat TLS dla hosta.

*Ta część jest opcjonalna.* Nie jest potrzebna do odbioru części I–V i nie jest warunkiem zaliczenia laboratorium. Można ją wykonać na dodatkowych zajęciach, w domu albo pominąć. Zadanie C (ACME) wymaga publicznej domeny laboratoryjnej; bez niej należy wykonać zadania A, B, D i E, a ACME potraktować jako lekturę.

Część VI wymaga: działającego Minikube (z Częścią V lub z pustym klasterem), `kubectl`, `helm` oraz ingress-nginx (dla ACME HTTP-01).

== Punkt startowy

Część VI jest samodzielna: student zaczyna od pustego klastra. Wymagania:

- Minikube z Kubernetes 1.33–1.37 (cert-manager 1.21 wspiera ten zakres).
- 4 CPU i 8 GiB RAM (cert-manager + cainjector + webhook + ingress-nginx).
- `kubectl` i `helm` na stanowisku.
- Dostęp do Internetu (pobieranie obrazów).
- #emph[Publiczna domena laboratoryjna]: `lab-sec-<nr>.cs.put.poznan.pl` (nr = numer stanowiska, 1–16). DNS A wskazuje na publiczne IP maszyny (150.254.32.66–81). Let's Encrypt staging może pobrać challenge HTTP-01 z tej domeny, bo maszynę jest publicznie osiągalna.
- ingress-nginx (chart 4.15.1 / app 1.15.1) jako solver dla HTTP-01.

W kolejnych zadaniach używana jest zmienna `LAB_HOST` — student odczytuje własną domenę z `hostname` (niezależnie od tego, czy maszyna jest w `lab-net` czy `lab-sec`):

```bash
# pełna nazwa hosta (np. lab-sec-3.cs.put.poznan.pl)
LAB_HOST=$(hostname -f)
echo "$LAB_HOST"

# jeśli hostname -f nie zwraca domeny .cs.put.poznan.pl,
# użyj skróconej nazwy (np. lab-sec-3) i dodaj domenę ręcznie:
SHORT_HOST=$(hostname -s)
echo "$SHORT_HOST"
# LAB_HOST="${SHORT_HOST}.cs.put.poznan.pl"
```

W kolejnych zadaniach podstawać `$LAB_HOST` (nie `lab-sec-1.cs.put.poznan.pl`).

== Plan pracy

#table(
  columns: (auto, 1fr, 1fr), inset: 6pt, stroke: 0.4pt,
  table.header([*Zadanie*], [*Zakres*], [*Efekt*]),
  [A], [Instalacja cert-manager z chartu OCI], [3 Pody gotowe, CRD utworzone],
  [B], [SelfSigned + CA + certyfikat liściowy (własna PKI)], [Secret z certyfikatem i kluczem],
  [C], [ACME: ClusterIssuer Let's Encrypt staging + Ingress (wymaga publicznej domeny)], [Order aktywowany, Challenge HTTP-01],
  [D], [Certyfikat dla aplikacji (zsr-app) + odnowienie], [Certyfikat w Secret, renewBefore działa],
  [E], [Diagnoza: dlaczego Let's Encrypt odrzuca example.com], [Order `errored`, rozumienie policy],
)

== A. Instalacja cert-manager z chartu OCI

Cert-Manager jest publikowany jako chart OCI pod `quay.io/jetstack/charts/cert-manager`. Najnowsza wersja: `v1.21.3`.

```bash
# instalacja z chartu OCI (włącza CRD)
helm install cert-manager oci://quay.io/jetstack/charts/cert-manager \
  --version v1.21.3 \
  --namespace cert-manager \
  --create-namespace \
  --set crds.enabled=true

# czekanie na gotowość
kubectl wait --for=condition=ready pod \
  -l app.kubernetes.io/instance=cert-manager \
  -n cert-manager --timeout=300s

kubectl get pods -n cert-manager
kubectl get crd | grep cert-manager.io
```

Po instalacji powinny istnieć trzy Pody: `cert-manager`, `cert-manager-cainjector`, `cert-manager-webhook`. CRD obejmują: `certificates.cert-manager.io`, `issuers.cert-manager.io`, `clusterissuers.cert-manager.io`, `certificaterequests.cert-manager.io`, `orders.cert-manager.io`, `challenges.cert-manager.io`.

*Weryfikacja:* `kubectl get pods -n cert-manager` pokazuje trzy Pody w stanie `Running`; `kubectl get crd | grep cert-manager.io` pokazuje co najmniej 6 CRD.

== B. Własna PKI: SelfSigned, CA i certyfikat liściowy

Cert-Manager obsługuje trzy typy `Issuer` / `ClusterIssuer`: `selfSigned` (bootstrapping), `ca` (własna PKI) i `acme` (Let's Encrypt i inne). W ćwiczeniu student buduje łańcuch: SelfSigned wydaje certyfikat korzenia CA, CA wydaje certyfikat liściowy.

Utwórz namespace i SelfSigned Issuer:

```bash
kubectl create namespace zsr-certbot
kubectl apply -f materialy/certbot/issuer-selfsigned.yaml
kubectl get issuers -n zsr-certbot
```

Wystaw certyfikat korzenia CA (isCA: true, duration: 90 dni):

```bash
kubectl apply -f materialy/certbot/cert-root-ca.yaml
sleep 15
kubectl get certificates -n zsr-certbot
```

Utwórz CA Issuer korzystający z certyfikatu korzenia:

```bash
kubectl apply -f materialy/certbot/issuer-ca.yaml
kubectl get issuers -n zsr-certbot
```

Wystaw certyfikat liściowy dla `zsr-app.zsr-internal`:

```bash
kubectl apply -f materialy/certbot/cert-leaf.yaml
sleep 15
kubectl get certificates -n zsr-certbot
```

Sprawdź Secret z certyfikatem:

```bash
kubectl get secret zsr-app-cert-tls -n zsr-certbot -o jsonpath='{.data.tls\.crt}' | base64 -d | openssl x509 -noout -subject -issuer -dates
```

Wyjście powinno pokazać: `subject=CN = zsr-app.zsr-internal`, `issuer=CN = zsr-root-ca`, daty ważności (do ~30 dni od wystawienia).

*Weryfikacja:* wszystkie trzy certyfikaty (`zsr-root-ca`, `zsr-app-cert`) mają `READY=True`; `openssl x509 -subject -issuer` pokazuje łańcuch; Secret `zsr-app-cert-tls` zawiera `tls.crt` i `tls.key`.

== C. ACME: ClusterIssuer Let's Encrypt i Ingress

ACME (Automated Certificate Management Environment) to protokół do automatycznego wystawiania certyfikatów przez publiczne CA (Let's Encrypt). Cert-Manager obsługuje dwa typy wyzwań: `http01` (serwer CA pobiera token przez HTTP) i `dns01` (rekord TXT w DNS).

Utwórz ClusterIssuer dla Let's Encrypt *staging* (certyfikaty niezaufane — przeglądanie wymaga akceptacji ostrzeżenia):

```bash
kubectl apply -f materialy/certbot/clusterissuer-acme-staging.yaml
kubectl get clusterissuers
```

Zainstaluj ingress-nginx (solver dla HTTP-01):

```bash
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm install ingress-nginx ingress-nginx/ingress-nginx \
  --namespace ingress-nginx \
  --create-namespace \
  --version 4.15.1 \
  --set controller.image.tag=v1.15.1 \
  --set controller.service.type=NodePort \
  --set controller.nodePorts.http=30080 \
  --set controller.nodePorts.https=30443

kubectl get pods -n ingress-nginx
```

Utwórz Ingress z adnotacją `cert-manager.io/cluster-issuer` dla hosta `$LAB_HOST` (publiczna domena laboratoryjna):

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: zsr-test
  namespace: zsr-certbot
  annotations:
    cert-manager.io/cluster-issuer: letsencrypt-staging
spec:
  ingressClassName: nginx
  tls:
    - hosts:
        - $LAB_HOST   # podstawić własną domenę (hostname -f)
      secretName: zsr-test-tls
  rules:
    - host: $LAB_HOST # podstawić własną domenę (hostname -f)
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: productpage
                port:
                  number: 9080
```

Zastąp `$LAB_HOST` w pliku `materialy/certbot/ingress-zsr-test.yaml` własną domeną (np. przez `sed` albo edytor) i zastosuj:

```bash
# podstawa własnej domeny w pliku
sed "s/lab-sec-1.cs.put.poznan.pl/$LAB_HOST/g" \
  materialy/certbot/ingress-zsr-test.yaml | kubectl apply -f -

kubectl get ingress zsr-test -n zsr-certbot
```

Cert-Manager automatycznie tworzy `Certificate` (`zsr-test-tls`), `Order` i `Challenge`. Dla publicznej domeny laboratoryjnej (`lab-sec-<nr>.cs.put.poznan.pl`) order przechodzi w stan `valid`, challenge `ready`, a certyfikat trafia do Secret. Let's Encrypt pobiera challenge przez `http://$LAB_HOST/.well-known/acme-challenge/<token>` — ingress-nginx go obsługuje.

*Weryfikacja:* `kubectl get orders -n zsr-certbot` pokazuje order w stanie `valid`; `kubectl get challenges -n zsr-certbot` pokazuje wyzwanie `ready` (HTTP-01); `kubectl get certificate zsr-test-tls -n zsr-certbot` pokazuje `READY=True`.

== D. Certyfikat dla aplikacji i odnowienie

Wróć do certyfikatu liściowego `zsr-app-cert`. Cert-Manager odnawia go automatycznie przed `renewBefore` (w przykładzie: 120 h przed końcem ważności).

Sprawdź, kiedy cert-Manager planuje odnowienie:

```bash
kubectl get certificate zsr-app-cert -n zsr-certbot -o jsonpath='{.status.renewalTime}'
```

Wymuś odnowienie ręcznie (usuń Secret z certyfikatem i poczekaj, aż cert-Manager go odtworzy):

```bash
kubectl delete secret zsr-app-cert-tls -n zsr-certbot
sleep 20
kubectl get secret zsr-app-cert-tls -n zsr-certbot
kubectl get certificates -n zsr-certbot
```

*Weryfikacja:* certyfikat wraca do `READY=True`; Secret jest odtworzony; `renewalTime` jest w przyszłości.

== E. Diagnoza: co idzie nie tak

Wróć do ordera `zsr-test-tls` (z hostem `$LAB_HOST`). Odczytaj stan:

```bash
kubectl describe order -n zsr-certbot <nazwa-ordera>
kubectl describe challenge -n zsr-certbot <nazwa-challenge>
```

Możliwe stany:

- `valid` / `ready` — order aktywowany, challenge pomyślnie pobrany przez Let's Encrypt, certyfikat w Secret.
- `pending` — challenge jeszcze nie pobrany (ingress-nginx nie gotowy albo DNS nie propagował się). Poczekaj min. 1 minutę i odśwież.
- `errored` / `failed` — order nie przeszedł. Typowe przyczyny:
  - `urn:ietf:params:acme:error:connection` — Let's Encrypt nie mógł pobrać challenge (brak publicznego DNS, albo ingress-nginx nie nasłuchuje na porcie 80).
  - `urn:ietf:params:acme:error:unauthorized` — challenge nie był właściwy (inna maszyna obsłużyła request).
  - `urn:ietf:params:acme:error:rateLimited` — za dużo zamówień z tej domeny w oknie czasowym (Let's Encrypt ma limity).
  - `urn:ietf:params:acme:error:rejectedIdentifier` — domena jest na czarnej liście CA (np. `example.com`, `localhost`, `*.internal`).

Sprawdź, czy publiczna domena jest osiągalna z zewnątrz (z innej maszyny niż laboratorium):

```bash
# z innej maszyny (np. laptopa):
curl -v http://$LAB_HOST/.well-known/acme-challenge/test
```

Jeśli zwraca `404` — ingress-nginx działa, ale challenge jeszcze nie jest pobrany. Jeśli timeout — DNS nie wskazuje na publiczne IP albo maszynę nie ma otwartego portu 80.

*Weryfikacja:* `kubectl describe order` i `kubectl describe challenge` pokazują aktualny stan; student wskazuje przyczynę ewentualnego błędu (DNS, ingress-nginx, limit rate, czarna lista) i podaje, co trzeba poprawić.

== Diagnostyka

| Objaw | Przyczyna | Reguła |
|---|---|---|
| `helm install` kończy się `crds already exist` | CRD utworzone przy poprzedniej instalacji | `--set crds.enabled=true` idempotentnie; usuń ręcznie tylko w ostateczności |
| Pody `CrashLoopBackOff` | brak webhooka albo CRD | sprawdź `kubectl get crd | grep cert-manager.io`; zrestartuj webhook |
| Certyfikat `READY=False` | `OrderFailed` albo `ChallengeFailed` | `kubectl describe certificate` i `kubectl describe order` |
| Let's Encrypt odrzuca domeny testowe | polityka CA (`rejectedIdentifier`) | użyj publicznej domeny laboratoryjnej `lab-sec-<nr>.cs.put.poznan.pl` |
| Challenge `pending` / `errored` | brak publicznego DNS albo ingress-nginx nie nasłuchuje | sprawdź `curl -v http://$LAB_HOST/.well-known/acme-challenge/test` z zewnątrz |
| Challenge `pending` | brak ingress-nginx albo `ingressClassName` nie pasuje | zainstaluj ingress-nginx; sprawdź `ingressClassName: nginx` |
| Certyfikat nie jest odnawiany | `renewBefore` za daleko w przeszłości | ustaw `renewBefore` na min. 30% `duration` |
| Secret `zsr-app-cert-tls` nie istnieje | certyfikat nie został wystawiony | sprawdź `kubectl get certificates`; poczekaj na `READY=True` |

== Pytania końcowe i źródła

1. Jaka jest różnica między `Issuer` a `ClusterIssuer`?
2. Czym `selfSigned` różni się od `ca`? Kiedy stosuje się każdy z nich?
3. Co oznacza `renewBefore` i dlaczego nie powinno być zbyt krótkie?
4. Co musi być spełnione, żeby Let's Encrypt pomyślnie pobrał challenge HTTP-01 z `$LAB_HOST`?
5. Jakie są limity rate Let's Encrypt i co zrobić po przekroczeniu?

#link("https://cert-manager.io/docs/installation/helm/")[Instalacja z Helm] · #link("https://cert-manager.io/docs/configuration/selfsigned/")[SelfSigned] · #link("https://cert-manager.io/docs/configuration/ca/")[CA Issuer] · #link("https://cert-manager.io/docs/configuration/acme/")[ACME] · #link("https://cert-manager.io/docs/usage/ingress/")[Ingress shim] · #link("https://quay.io/repository/jetstack/charts/cert-manager")[Chart OCI] · #link("https://kubernetes.github.io/ingress-nginx/")[ingress-nginx]
