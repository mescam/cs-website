# Plan redakcyjny — Cert-Manager (Część VI, opcjonalna)

Dokument decyzyjny dla nowej części skryptu `1-docker.typ`. Nie jest materiałem studenckim.

## Status: część opcjonalna

Część VI nie jest wymagana do odbioru części I–V ani do zaliczenia laboratorium. Powody: ACME wymaga publicznej domeny laboratoryjnej i działającego ingress-nginx, więc zależy od stanowiska i sieci. Część zostaje w skrypcie jako rozszerzenie do wykonania na dodatkowych zajęciach lub w domu.

Konsekwencje dla materiału:

- tytuł rozdziału oznaczony jako opcjonalny, z jawnym zdaniem, że nie jest warunkiem zaliczenia;
- zadanie C (ACME) opisane jako wymagające publicznej domeny; bez niej student wykonuje A, B, D, E;
- strona laboratoriów oznacza część jako opcjonalną;
- CI nadal buduje PDF z tą częścią — mechanizm publikacji się nie zmienia.

## Miejsce w kursie

Część VI idzie po Service Mesh (Część V) i domyka skrypt. Student zaczyna od pustego klastra. Celem jest automatyczne zarządzanie certyfikatami TLS: własna PKI (SelfSigned + CA + certyfikat liściowy) i ACME (Let's Encrypt staging).

## Wejście (co już umieją)

| Źródło | Co wnosi |
|---|---|
| Lab 2 (Kubernetes) | Minikube, Deployment, Service, `kubectl` |
| Część V (Istio) | istio-system, bramki, Kiali/Grafana |
| Wykład 07 | podstawy bezpieczeństwa (TLS jako kontekst) |

## Wyjście (świadomie odraczamy)

| Temat | Gdzie należy |
|---|---|
| ACME DNS-01 | rozszerzenie |
| Wildcard certyfikaty | rozszerzenie |
| Istio + cert-manager (mTLS między serwisami) | rozszerzenie |
| Let's Encrypt production | wymaga własnej domeny |

## Zmiany względem starego skryptu (`5b-certbot.typ`)

| Problem w wersji starej | Korekta |
|---|---|
| `cert-manager:latest` | `v1.21.3` (pin, chart OCI z `quay.io/jetstack/charts/cert-manager`) |
| Let's Encrypt jako jedyna ścieżka | **SelfSigned + CA + certyfikat liściowy** jako ścieżka główna (deterministyczna, offline) |
| ACME jako obowiązkowe | ACME jako rozszerzenie (wymaga publicznej domeny) |
| brak `*Weryfikacja:*` | każde zadanie ma `*Weryfikacja:*` |
| brak diagnostyki | katalog pułapek |
| `example.com` jako host testowy | **Let's Encrypt odrzuca domeny testowe** (policy) — student używa publicznej domeny laboratoryjnej wykrytej przez `hostname -f` (zmienna `LAB_HOST`; placeholder `lab-sec-1.cs.put.poznan.pl` w `ingress-zsr-test.yaml`) |

## Szkielet zadań

| Zadanie | Treść | Kryterium |
|---|---|---|
| A | Instalacja cert-manager z chartu OCI | 3 Pody gotowe, CRD utworzone |
| B | SelfSigned + CA + certyfikat liściowy | Secret z certyfikatem i kluczem |
| C | ACME: ClusterIssuer Let's Encrypt staging + Ingress | Order aktywowany (dla własnej domeny) |
| D | Certyfikat dla aplikacji + odnowienie | Certyfikat w Secret, renewBefore działa |
| E | Diagnoza: co idzie nie tak (order/challenge) | Student wskazuje przyczynę (DNS, ingress-nginx, rate limit, czarna lista) |

## Wersje

- cert-manager `v1.21.3` (chart OCI z `quay.io/jetstack/charts/cert-manager`).
- Kubernetes `1.35.0` (Minikube).
- ingress-nginx chart `4.15.1` / app `1.15.1` (dla ACME HTTP-01).
- Let's Encrypt: `acme-staging-v02.api.letsencrypt.org` (staging).
- Publiczna domena laboratoryjna: `lab-sec-<nr>.cs.put.poznan.pl` albo `lab-net-<nr>.cs.put.poznan.pl` (nr = 1–16). Student wykrywa ją przez `hostname -f` (zmienna `LAB_HOST`).

## Pułapki

| Pułapka | Objaw | Rozwiązanie |
|---|---|---|
| `crds` nie włączone | brak CRD | `--set crds.enabled=true` |
| Pody `CrashLoopBackOff` | webhook nie gotowy | sprawdź `kubectl get crd | grep cert-manager.io` |
| Let's Encrypt odrzuca domeny testowe | Order `errored`, `rejectedIdentifier` | użyj publicznej domeny laboratoryjnej `lab-sec-<nr>.cs.put.poznan.pl` |
| Challenge `pending` / `errored` | brak publicznego DNS albo ingress-nginx nie nasłuchuje | sprawdź `curl -v http://$LAB_HOST/.well-known/acme-challenge/test` z zewnątrz |
| Challenge `pending` | brak ingress-nginx albo `ingressClassName` nie pasuje | zainstaluj ingress-nginx; sprawdź `ingressClassName: nginx` |
| Certyfikat nie jest odnawiany | `renewBefore` za daleko w przeszłości | ustaw `renewBefore` na min. 30% `duration` |
| Secret nie istnieje | certyfikat nie został wystawiony | sprawdź `kubectl get certificates`; poczekaj na `READY=True` |

## Kryteria odbioru

- `nix build path:.#docker-student` przechodzi.
- PDF kompiluje się bez ostrzeżeń.
- Polecenia A–E wykonane na czystym klastrze Minikube 1.35.0.
- Każda `*Weryfikacja:*` potwierdzona pomiarem.
- `kubeconform -strict` (CRD cert-manager pomijane) przechodzi dla manifestów.
- Materiały w ZIP-ie: `materialy/certbot/`.
