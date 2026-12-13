#let blue = rgb("#006288")
#let orange = rgb("#bf5327")
#let pale = rgb("#e8f1f5")

#set document(title: "Chmura publiczna na przykładzie Microsoft Azure", author: "mgr inż. Jakub Woźniak")
#set page(paper: "a4", margin: (top: 2cm, bottom: 2cm, left: 2.15cm, right: 2.15cm), numbering: "1")
#set text(font: "DejaVu Sans", size: 10pt, lang: "pl")
#set par(justify: false, leading: 0.7em, spacing: 0.8em)
#set heading(numbering: none)
#set table(inset: 5.5pt, stroke: 0.4pt + rgb("#c6c6c6"))
#show heading.where(level: 1): it => block(above: 19pt, below: 8pt, sticky: true)[
  #set text(font: "DejaVu Sans", fill: blue, size: 15pt, weight: "bold")
  #it.body
  #v(4pt)
  #line(length: 100%, stroke: 0.7pt + blue)
]
#show heading.where(level: 2): it => block(above: 12pt, below: 5pt, sticky: true)[
  #set text(font: "DejaVu Sans", fill: blue, size: 11.5pt, weight: "bold")
  #it.body
]
#show heading.where(level: 3): it => block(above: 9pt, below: 4pt, sticky: true)[
  #set text(font: "DejaVu Sans", fill: orange, size: 10.5pt, weight: "bold")
  #it.body
]
#show raw: set text(font: "DejaVu Sans Mono", size: 8pt)
#show raw.where(block: true): it => block(width: 100%, inset: 8pt, fill: pale, breakable: true, it)
#show strong: set text(font: "DejaVu Sans", weight: "bold")
#show link: set text(fill: blue)

#align(center)[
  #v(30pt)
  #text(font: "DejaVu Sans", size: 11pt, fill: blue)[ZARZĄDZANIE SYSTEMAMI ROZPROSZONYMI]
  #v(20pt)
  #text(font: "DejaVu Sans", size: 22pt, weight: "bold", fill: blue)[Chmura publiczna na przykładzie Microsoft Azure]
  #v(7pt)
  #text(font: "DejaVu Sans", size: 16pt)[Pierwsze zasoby w chmurze i Terraform]
  #v(14pt)
  #text(size: 10pt)[Tenant · subskrypcja · grupy zasobów · Storage · maszyna wirtualna · PostgreSQL · koszty]
  #v(22pt)
  mgr inż. Jakub Woźniak · Politechnika Poznańska
]

= Wprowadzenie

Laboratorium przenosi pracę z lokalnego klastra do chmury publicznej. W jednym spotkaniu powstaje kompletny zestaw zasobów: grupa zasobów (*resource group*), konto storage, maszyna wirtualna (*virtual machine*) z nginxem oraz zarządzana baza PostgreSQL; na końcu cały zestaw jest usuwany, aby nie zużywać kredytu subskrypcji. Narzędziem jest przeglądarka: portal Azure oraz Cloud Shell z Azure CLI. Infrastruktura jako kod (Terraform) pojawi się na kolejnym spotkaniu; dziś każdy zasób tworzy się na dwa sposoby — w portalu oraz poleceniem w Cloud Shell — dzięki czemu widać, co dokładnie platforma robi za operacjami wykonywanymi w interfejsie i w wierszu poleceń, i jak wygląda model odpowiedzialności, rozliczeń i uprawnień.

Spotkanie trwa dwie godziny i składa się z zadań A--G. Zadania A--C porządkują pojęcia i zakładają fundament, D i E tworzą aplikację z bazą, F pokazuje obserwację i koszty, a G kasuje wszystko. Bonusy przy zadaniach E i F są przeznaczone na szybsze zespoły.

= Cel ćwiczenia

Celem ćwiczenia jest poznanie hierarchii zasobów platformy Azure: dzierżawy (*tenant*), grup zarządzania (*management groups*), subskrypcji (*subscription*), grup zasobów (*resource groups*) i samych zasobów (*resources*). Na tej hierarchii należy utworzyć pierwszą grupę zasobów, konto storage z kontenerem i plikiem, maszynę wirtualną z nginxem dostępnym z internetu oraz serwer PostgreSQL, a następnie połączyć się z maszyną przez SSH i z maszyny do bazy.

Po wykonaniu ćwiczenia należy umieć wskazać identyfikator subskrypcji i dzierżawy, rozróżnić płaszczyznę zarządzania od płaszczyzny danych, odczytać reguły sieciowej grupy zabezpieczeń (*network security group*, NSG), połączyć się z zarządzaną bazą z maszyny wirtualnej oraz usunąć całą grupę zasobów i potwierdzić usunięcie.

= Przygotowanie

Wymagana jest aktywna subskrypcja *Azure for Students* (zakładana wcześniej, poza zajęciami) oraz umiejętność pracy w Bash i z SSH z wcześniejszych laboratoriów. Należy pobrać #link("https://www.cs.put.poznan.pl/jwozniak/labs/azure-materialy.zip")[azure-materialy.zip] i rozpakować paczkę; zawiera skrypt preflight omówiony w zadaniu A. Pracuje się na dwa sposoby równolegle: w **portalu Azure** (#link("https://portal.azure.com")) oraz poleceniami **Azure CLI** w *Cloud Shell* w trybie Bash, dostępnym w portalu; lokalna instalacja Azure CLI nie jest potrzebna. Każde zadanie pokazuje obie ścieżki — portal uwidacznia, co się dzieje, a CLI zapisuje te same operacje jako powtarzalne polecenia.

== Cloud Shell

Cloud Shell uruchamia się ikoną terminala w górnym pasku portalu. Przy pierwszym startie należy wybrać powłokę *Bash*, a następnie opcję *No storage account required* (sesja efemeryczna): nie wymaga żadnego konta storage i startuje najszybciej. Sesja efemeryczna ma dwie istotne cechy:

- pliki zapisane w sesji, w tym wygenerowane klucze SSH, *nie przetrwają* jej zamknięcia ani wygaśnięcia z powodu bezczynności.
- terminal jest już zalogowany do konta i nie wymaga polecenia `az login`.

W tej ofercie Cloud Shell ma preinstalowane Azure CLI, klienta `psql`, `git` i inne narzędzia. Stan sesji odtwarza się przez ponowne ustawienie zmiennych środowiskowych, dlatego każde zadanie zaczyna się od przypomnienia, co musi już istnieć.== Zmienne laboratorium

Na początku sesji należy ustawić dwie zmienne i zapisać je w notatniku:

```bash
ZSR_KOD=twojkod        # krótki pseudonim: male litery i cyfry, nie numer stanowiska
ZSR_RG="rg-zsr-${ZSR_KOD}-a1"
```

Wartość `ZSR_KOD` jest częścią nazw zasobów, więc nie może zawierać wielkich liter, spacji ani znaków diakrytycznych. Regionu (`ZSR_REGION`) i rozmiaru maszyny (`ZSR_VM_SIZE`) **nie wpisuje się z góry**: obie wartości wyznacza zadanie A na podstawie tego, co subskrypcja faktycznie dopuszcza.

== Subskrypcja i koszty

Subskrypcja Azure for Students daje 100 USD kredytu na 12 miesięcy, bez karty płatniczej, z możliwością rocznego odnowienia na czas studiów. Trzeba wiedzieć o trzech ograniczeniach:

- limitów (kwot) nie podnosi się w tej ofercie — jedyną drogą jest przejście na subskrypcję pay-as-you-go.
- każda subskrypcja ma politykę *Allowed resource deployment regions*, która dopuszcza tworzenie zasobów tylko w kilku regionach; lista bywa inna dla każdego konta (zadanie A).
- po 90 dniach bez logowania platforma może usunąć zasoby obliczeniowe subskrypcji.

Nowi klienci Azure mogą dodatkowo otrzymać darmowe kwoty miesięczne (750 godzin maszyny B1s, 750 godzin bazy PostgreSQL B1MS z 32 GB), zależnie od konta i oferty; obecny stan korzyści widać w portalu w sekcji *Cost Management + Billing*. Ćwiczenie nie opiera się na założeniu, że te kwoty obowiązują — poniższa tabela podaje stawki płatne (pay-as-you-go, cennik detaliczny). Stawki różnią się między regionami, a region wybiera zadanie A; podane wartości są rzędu wielkości i wystarczają do oszacowania kosztu spotkania.

#table(
  columns: (1.6fr, 1.2fr, 1.2fr, 1fr),
  [Zasób], [Rozliczenie], [Stawka], [Koszt 2 h],
  [Maszyna wirtualna B1s (Linux)], [za godzinę], [0,012 USD], [0,024 USD],
  [Serwer PostgreSQL B1MS], [za godzinę], [0,0199 USD], [0,040 USD],
  [Magazyn serwera PostgreSQL (32 GiB)], [za miesiąc], [4,38 USD], [poniżej 0,01 USD],
  [Dysk maszyny Premium P4 (30 GiB)], [za miesiąc], [5,81 USD], [poniżej 0,01 USD],
  [Publiczny adres IP Standard], [za godzinę], [0,005 USD], [0,010 USD],
  [Konto storage z plikami ćwiczenia], [za bajt], [pomijalne przy plikach o rozmiarze KiB], [---],
)

Koszt samego spotkania to poniżej 0,10 USD, jednak pozostawienie zasobów na tydzień kosztuje kilka USD, a na miesiąc kilkanaście. Dlatego *usuwanie zasobów jest pełnoprawnym zadaniem ćwiczenia* (zadanie G) i podlega odbiorowi.

= A. Orientacja w koncie i preflight

Zasoby Azure układają się w hierarchię. *Dzierżawa* (*tenant*, katalog Microsoft Entra ID) zawiera tożsamości: użytkowników, grupy i aplikacje; subskrypcja jest przypisana dokładnie do jednej dzierżawy. *Grupy zarządzania* (*management groups*) grupują subskrypcje i pozwalają narzucać im polityki i uprawnienia, ale w subskrypcji studenckiej, gdzie dzierżawa ma jedną subskrypcję, hierarchia sprowadza się do korzenia. *Subskrypcja* (*subscription*) określa rozliczenia, limity i dozwolone regiony. *Grupa zasobów* (*resource group*, RG) jest kontenerem cyklu życia: zasoby umieszczone w grupie można usunąć jednym poleceniem. *Zasób* (*resource*) to zarządzany element — maszyna, konto storage, baza. Region to fizyczna lokalizacja centrum danych, w której działa zasób.

Te same pojęcia widać w portalu: po zalogowaniu na #link("https://portal.azure.com") wybranie własnego konta (prawy górny róg) pokazuje aktualną dzierżawę i katalog, a pozycja *Subscriptions* w menu — listę subskrypcji. Hierarchię „dzierżawa → subskrypcja → grupa zasobów → zasób" warto zobaczyć na żywo, zanim przejdzie się do poleceń.

Należy uruchomić Cloud Shell (Bash) i odczytać identyfikatory konta:

```bash
az version
az account show --query '{name:name, id:id, tenantId:tenantId}' --output table
az account list --output table
az ad signed-in-user show --query '{login:userPrincipalName, objectId:id}' --output table
```

Identyfikator subskrypcji (`id`, *subscription ID*) i dzierżawy (`tenantId`, *tenant ID*) należy zanotować; posłużą do odbioru. Warto też zwrócić uwagę na to, że to samo konto uczelniane może widzieć kilka subskrypcji — wtedy poleceniem `az account set --subscription IDENTYFIKATOR` wybiera się właściwą. W portalu te same identyfikatory są widoczne po otwarciu subskrypcji w pozycji *Subscriptions* (zakładka *Overview*).

Dostępne regiony i restrykcje subskrypcji sprawdza się poleceniami:

== Region i rozmiar: preflight

Regionu nie wybiera się „na oko". W subskrypcji studenckiej nakładają się cztery ograniczenia, a każde z nich potrafi zatrzymać wdrożenie w innym miejscu:

1. **Polityka regionów** (*Allowed resource deployment regions*) dopuszcza tylko kilka regionów. Każda subskrypcja Azure for Students otrzymuje własny zestaw dozwolonych regionów, a wraz z nim własne limity vCPU i katalog dostępnych SKU — te wartości różnią się między subskrypcjami i nie muszą odpowiadać przykładem z tego skryptu. Polecenie `az account list-locations` wypisuje natomiast wszystkie regiony świata (ponad sto), więc **nie jest** źródłem prawdy o tym, co wolno.
2. **Providery zasobów** (`Microsoft.Compute`, `Microsoft.Storage`, `Microsoft.Network`, `Microsoft.DBforPostgreSQL`, `Microsoft.Quota`) w świeżej subskrypcji mają stan `NotRegistered`. Dopóki nie zostaną zarejestrowane, zapytania o limity zwracają **puste wyjście** — wygląda to jak brak quoty, choć to brak rejestracji.
3. **Quoty vCPU** są liczone per rodzina rozmiarów i per region; jedna rodzina może mieć zero, a inna dziesięć. Także ten podział różni się między subskrypcjami.
4. **Dostępność rozmiaru i SKU bazy** różni się między regionami: jedne nie mają w ogóle rodziny B, w innych wszystkie rozmiary mają restrykcję `NotAvailableForSubscription`, a `Standard_B1ms` dla PostgreSQL występuje tylko w części regionów.

Zamiast sprawdzać to ręcznie, należy pobrać skrypt preflight z materiałów (`materialy/azure/preflight/azure-preflight.sh`) i uruchomić go w Cloud Shell:

```bash
bash materialy/azure/preflight/azure-preflight.sh
```

Skrypt wykonuje kolejno: odczyt konta, rejestrację brakujących providerów (z oczekiwaniem na `Registered`), odczyt regionów **z parametru polityki** `listOfAllowedLocations`, a następnie tabelę dostępności — dla każdego dozwolonego regionu liczbę wolnych vCPU, pierwszy mieszczący się rozmiar maszyny i dostępny wariant PostgreSQL (`Standard_B1ms`, a gdy go nie ma — większy Burstable). Na końcu wypisuje gotowe przypisania do wklejenia:

```bash
export ZSR_REGION=...
export ZSR_VM_SIZE=...
export ZSR_PG_SKU=Standard_B1ms
```

Opcja `--validate` dodaje darmowy test wdrożenia (walidacja ARM bez tworzenia zasobów: skrypt zakłada tymczasową grupę zasobów, sprawdza politykę, quotę i obraz, po czym grupę usuwa). Opcja `--all` wypisuje wszystkie działające kombinacje regionu, rozmiaru i bazy — przydaje się, gdy pierwszy wybór zostanie odrzucony przy wdrożeniu.

Do ręcznej diagnozy, gdy skrypt wskaże brak dostępności, służą polecenia:

```bash
az provider show --namespace Microsoft.Compute --query registrationState --output tsv
az policy assignment show --name sys.regionrestriction \
  --query "parameters.listOfAllowedLocations.value" --output tsv
az vm list-usage --location "$ZSR_REGION" --query "[].[name.value, limit, currentValue]" --output table
az vm list-skus --location "$ZSR_REGION" --resource-type virtualMachines \
  --query "[?contains(name,'Standard_B')].[name, family, capabilities[?name=='vCPUs']|[0].value, join(';',restrictions[].type)]" \
  --output table
```

Warto zwrócić uwagę na dwie pułapki. Restrykcja o typie `Zone` nie blokuje wdrożenia **bez strefy** — dlatego rozmiar z taką restrykcją nadal działa, o ile quota rodziny na to pozwala. Natomiast **grupa zasobów nie podlega polityce regionów**: `az group create --location` w niedozwolonym regionie przejdzie, a dopiero zasób w tej grupie zostanie odrzucony. Ten objaw bywa mylący.

*Weryfikacja:* tabela preflightu ma kolumny z polityki, a nie z `list-locations`; dla co najmniej jednego regionu wskazany jest rozmiar maszyny i wariant PostgreSQL; zmienne `ZSR_REGION`, `ZSR_VM_SIZE` i `ZSR_PG_SKU` są ustawione w sesji. Należy zanotować, który identyfikator opisuje subskrypcję, a który dzierżawę (*subscription ID* i *tenant ID* to dwie różne wartości), oraz ustalić, że lista regionów wynika z przypisania polityki do tej subskrypcji — w innych subskrypcjach bywa inna.

*Weryfikacja całości zadania:* polecenia z pierwszej części wypisują nazwę i identyfikator subskrypcji, identyfikator dzierżawy oraz identyfikator użytkownika; po preflightcie zmienne `ZSR_REGION` i `ZSR_VM_SIZE` wskazują region i rozmiar, które subskrypcja rzeczywiście dopuszcza.

= B. Pierwsza grupa zasobów

Grupa zasobów (*resource group*) jest kontenerem cyklu życia: powstaje w regionie (metadane), nic nie kosztuje sama w sobie, a jej usunięcie usuwa wszystkie zawarte zasoby. Tworzy się ją poleceniem:

```bash
az group create --name "$ZSR_RG" --location "$ZSR_REGION" \
  --tags course=zsr owner="$ZSR_KOD" lab=a1
az group list --query "[].{name:name, location:location}" --output table
az group show --name "$ZSR_RG" --query '{name:name, location:location, tags:tags}' --output json
```

Ten sam efekt daje portal: w polu wyszukiwania u góry należy wpisać *Resource groups*, wybrać *Create* i wypełnić formularz — nazwę `rg-zsr-KOD-a1`, region `ZSR_REGION` oraz zakładkę *Tags* z trzema parami `course=zsr`, `owner=KOD`, `lab=a1`; na końcu *Review + create* → *Create*. Po utworzeniu grupa jest widoczna na liście.

Etykiety (`--tags`, w portalu *Tags*) służą organizacji i rozliczaniu; tu oznaczają zasoby laboratorium. W portalu warto otworzyć utworzoną grupę i obejrzeć zakładki: *Overview*, *Tags*, *Access control (IAM)* i *Activity log*; te dwie ostatnie wrócą w zadaniach C i F.

W subskrypcji może istnieć grupa `NetworkWatcherRG` utworzona automatycznie przez platformę — nie jest częścią ćwiczenia i nie należy jej usuwać.

*Weryfikacja:* polecenie `show` zwraca grupę z trzema etykietami, a grupa jest widoczna w portalu. Każdy zasób utworzony w dalszych zadaniach będzie należał do tej grupy, dlatego zapora nazw w poleceniach używa `$ZSR_RG`.

= C. Storage Account: kontener i pliki

Konto storage (*storage account*) jest globalnie unikalnym zasobem: jego nazwa staje się częścią DNS, więc musi mieć 3--24 znaki, małe litery i cyfry. To pierwsza różnica względem maszyny wirtualnej, której nazwa jest unikalna tylko w obrębie grupy zasobów. Konto i kontener tworzy się poleceniami:

```bash
ZSR_STORAGE="st${ZSR_KOD}a1"
az storage account create --name "$ZSR_STORAGE" --resource-group "$ZSR_RG" \
  --location "$ZSR_REGION" --sku Standard_LRS --kind StorageV2 \
  --allow-blob-public-access false --min-tls-version TLS1_2
az storage container create --name zsr-kontener --account-name "$ZSR_STORAGE" --auth-mode login
```

Ten sam efekt daje portal: w wyszukiwarce należy wpisać *Storage accounts*, wybrać *Create*, uzupełnić nazwę konta, grupę zasobów `$ZSR_RG` i region, a pozostałe ustawienia zostawić domyślne (wydajność *Standard*, nadmiarowość *Locally-redundant storage (LRS)*). Po utworzeniu konta wewnątrz niego należy otworzyć *Containers* → *+ Container* i utworzyć kontener `zsr-kontener`. Nazwa konta musi być globalnie unikalna, więc formularz odrzuci nazwę zajętą przez kogokolwiek na świecie.

Opcja `--auth-mode login` wymusza logowanie przez Microsoft Entra ID zamiast klucza konta. Następnie należy spróbować zapisać plik do kontenera:

```bash
printf 'ZSR Azure: pierwszy plik w chmurze\n' > proba.txt
az storage blob upload --account-name "$ZSR_STORAGE" --container-name zsr-kontener \
  --name proba.txt --file proba.txt --auth-mode login --overwrite
```

To polecenie *zakończy się odmową* (`This request is not authorized to perform this operation`). Nie jest to błąd konfiguracji: utworzenie konta i konteneru to operacje *płaszczyzny zarządzania* (*management plane*), na które wystarcza rola Owner subskrypcji, natomiast zapis pliku jest operacją *płaszczyzny danych* (*data plane*) i wymaga dedykowanej roli. Właśnie dlatego konto i kontener powstały, a zapis bloba nie. Brakującą rolę nadaje się na zakresie konta storage:

```bash
ZSR_OBJECT_ID=$(az ad signed-in-user show --query id --output tsv)
ZSR_STORAGE_ID=$(az storage account show --name "$ZSR_STORAGE" \
  --resource-group "$ZSR_RG" --query id --output tsv)
az role assignment create --assignee-object-id "$ZSR_OBJECT_ID" \
  --assignee-principal-type User --role "Storage Blob Data Contributor" \
  --scope "$ZSR_STORAGE_ID" --output json
```

Przypisanie roli propaguje się około minuty, więc odmowa może się powtórzyć zaraz po nadaniu; wtedy należy chwilę odczekać i powtórzyć `az storage blob upload`. Tę samą rolę nadaje się w portalu: w koncie storage zakładka *Access control (IAM)* → *Add* → *Add role assignment*, rola *Storage Blob Data Contributor*, w polu *Members* własne konto, na koniec *Review + assign*.

Po udanym zapisie należy odczytać listę obiektów i pobrać plik z powrotem:

```bash
az storage blob list --account-name "$ZSR_STORAGE" --container-name zsr-kontener \
  --auth-mode login --output table
az storage blob download --account-name "$ZSR_STORAGE" --container-name zsr-kontener \
  --name proba.txt --file proba-pobrane.txt --auth-mode login --overwrite
cat proba-pobrane.txt
```

W portalu plik widać po otwarciu konta storage i wybraniu *Storage Browser* → *Blob containers* → `zsr-kontener` (tam można plik także przesłać przyciskiem *Upload* z pominięciem CLI), a nadaną rolę w zakładce *Access control (IAM)* konta pod pozycją *Role assignments*.

*Weryfikacja:* pobrana treść jest identyczna z wysłaną, blob jest widoczny na liście i w Storage Browser, a w IAM konta widnieje rola *Storage Blob Data Contributor* nadana kontu logującemu. Należy umieć wskazać, które polecenia z tego zadania należały do płaszczyzny zarządzania, a które do płaszczyzny danych.

#pagebreak()

= D. Maszyna wirtualna i nginx

Punktem startowym jest grupa zasobów z zadania B oraz zmienne `ZSR_REGION` i `ZSR_VM_SIZE` z zadania A. Maszyna wirtualna (*virtual machine*, VM) jest zasobem regionalnym; rozmiar wskazany przez preflight należy do serii *burstable* — taniego wariantu o małej liczbie rdzeni, który pracuje w kredyty CPU i wystarcza do obciążeń krótkich, takich jak laboratorium. Wartość `ZSR_VM_SIZE` wynika z quoty rodziny vCPU w wybranym regionie, dlatego może się różnić od rozmiarów używanych w innych subskrypcjach.

Maszynę tworzy się jednym poleceniem:

```bash
az vm create --resource-group "$ZSR_RG" --name "vm-$ZSR_KOD" \
  --image Ubuntu2404 --size "$ZSR_VM_SIZE" --admin-username zsradmin \
  --generate-ssh-keys
```

Obraz `Ubuntu2404` to skrót URI marketplace (`Canonical:ubuntu-24_04-lts:server:latest`). Opcja `--generate-ssh-keys` używa istniejącego klucza `~/.ssh/id_rsa` w sesji lub tworzy nowy parą kluczy i umieszcza klucz publiczny na maszynie. Ponieważ sesja Cloud Shell jest efemeryczna, klucz istnieje tylko w bieżącej sesji — po jej wygaśnięciu nowe klucze trzeba będzie wgrać na maszynę (sposób jest w diagnostyce). Polecenie tworzy obok maszyny także: dysk systemowy Premium SSD klasy P4 (30 GiB), publiczny adres IP (Standard), kartę sieciową (*network interface*) i sieciową grupę zabezpieczeń (*network security group*, NSG) z regułą SSH. Adres maszyny odczytuje się poleceniem:

```bash
ZSR_VM_IP=$(az vm show --resource-group "$ZSR_RG" --name "vm-$ZSR_KOD" \
  --show-details --query publicIps --output tsv)
echo "$ZSR_VM_IP"
```

Ten sam zestaw tworzy portal przy *Virtual machines* → *Create* → *Azure virtual machine*: grupa `$ZSR_RG`, nazwa `vm-KOD`, region `ZSR_REGION`, obraz *Ubuntu Server 24.04 LTS*, rozmiar wskazany w `ZSR_VM_SIZE` (najpierw *See all sizes*), metoda uwierzytelnienia *SSH public key*, nowa para kluczy pobrana przy tworzeniu; resztę zostawia się domyślną. Po *Review + create* portal pokaże zasoby, które powstają obok maszyny — te same, które wymieniono przy CLI.

Na maszynę loguje się po SSH z Cloud Shell (klient `ssh` jest dostępny w sesji):

```bash
ssh zsradmin@"$ZSR_VM_IP"
```

*Na maszynie* należy zainstalować nginx i sprawdzić, że nasłuchuje lokalnie:

```bash
sudo apt-get update
sudo apt-get install -y nginx
systemctl status nginx --no-pager
curl -s -o /dev/null -w '%{http_code}\n' http://localhost
```

Opcjonalnie można podmienić stronę startową na własną, aby w przeglądarce widać było efekt pracy:

```bash
echo "<h1>ZSR $(hostname) dziala w Azure</h1>" | sudo tee /var/www/html/index.nginx-debian.html
```

Po zakończeniu pracy na maszynie (`exit`) wraca się do Cloud Shell. Serwer działa na maszynie, ale z zewnątrz jest niedostępny: ruch przychodzący filtruje sieciowa grupa zabezpieczeń (NSG) maszyny, która domyślnie przepuszcza tylko SSH (reguła `default-allow-ssh` o priorytecie 1000, utworzona razem z maszyną). Otwarcie portu 80 wymaga reguły:

```bash
az vm open-port --resource-group "$ZSR_RG" --name "vm-$ZSR_KOD" --port 80 --priority 1005
```

W portalu ten sam rezultat daje ścieżka: maszyna → *Networking* → *Add inbound port rule*, port docelowy `80`, priorytet `1005`, dostęp *Allow*; po zapisaniu reguła pojawia się obok istniejącej reguły SSH.

Stan reguł odczytuje się z grupy zabezpieczeń, której nazwę (tu: nazwa maszyny z sufiksem `NSG`) najpewniej wypisze samo polecenie listujące:

```bash
ZSR_NSG=$(az network nsg list --resource-group "$ZSR_RG" --query "[].name" --output tsv)
az network nsg rule list --resource-group "$ZSR_RG" --nsg-name "$ZSR_NSG" \
  --query "[].{name:name, priority:priority, port:destinationPortRange, access:access}" \
  --output table
```

Należy sprawdzić serwis z zewnątrz: w przeglądarce na własnym komputerze pod adresem `http://ADRES_IP`, a w Cloud Shell:

```bash
curl -s -o /dev/null -w '%{http_code}\n' "http://$ZSR_VM_IP"
curl -s "http://$ZSR_VM_IP" | grep -o '<title>.*</title>'
```

*Weryfikacja:* z zewnątrz odpowiedź ma kod 200 i wypisuje tytuł strony nginx (lub własną stronę), a lista reguł zawiera dwie pozycje: `default-allow-ssh` (port 22, priorytet 1000) i `open-port-80` (port 80, priorytet 1005). Należy umieć wyjaśnić, dlaczego SSH działało od utworzenia maszyny, a nginx dopiero po dodaniu reguły, oraz wskazać, że adres IP jest osobnym zasobem, który będzie rozliczany dopóki grupa zasobów istnieje.

= E. Serwer PostgreSQL i połączenie z maszyny

Punktem startowym jest działająca maszyna z zadania D oraz region i wariant bazy wybrane w zadaniu A (`ZSR_REGION`, `ZSR_PG_SKU`). *Azure Database for PostgreSQL Flexible Server* to zarządzana baza: platforma utrzymuje serwer, poprawki i kopie, a użytkownik wybiera warstwę, rozmiar i dostęp sieciowy. Wariant ćwiczenia używa warstwy *Burstable* z rozmiarem `Standard_B1ms` (1 vCPU, 2 GiB RAM) i dyskiem 32 GiB — jest to najtańsza konfiguracja i jedyna objęta darmowymi kwotami dla nowych klientów (750 godzin B1MS miesięcznie). Jeżeli w Twoim regionie tego wariantu nie ma, preflight podstawił większy Burstable; wtedy baza nadal działa, ale wychodzi poza darmową kwotę, o czym skrypt ostrzega.

Hasło administratora musi być silne (małe i wielkie litery, cyfra oraz znak niealfanumeryczny, co najmniej 8 znaków) i nie może zawierać fragmentu nazwy serwera; przykładowy generator dostępny jest w Cloud Shell jako `openssl rand -base64 18` (wynik trzeba uzupełnić o znak specjalny, np. `!`).

Dostęp sieciowy serwera jest domyślnie zamknięty. Parametr `--public-access` przy tworzeniu przyjmuje listę adresów IP uprawnionych do połączenia; jako tę listę podaje się publiczny adres IP maszyny z zadania D, dzięki czemu łączyć się będzie mogła tylko ona:

```bash
ZSR_PG="pg-$ZSR_KOD-a1"
az postgres flexible-server create --resource-group "$ZSR_RG" \
  --name "$ZSR_PG" --location "$ZSR_REGION" \
  --tier Burstable --sku-name "$ZSR_PG_SKU" --storage-size 32 --version 17 \
  --admin-user zsradmin --admin-password 'WLASNE_MOCNE_HASLO' \
  --public-access "$ZSR_VM_IP" --yes
```

Ten sam serwer tworzy się w portalu przy *Azure Database for PostgreSQL flexible servers* → *Create*: grupa `$ZSR_RG`, nazwa serwera, region `ZSR_REGION`, wersja 17, a w zakładkach *Compute + storage* warstwa *Burstable*, rozmiar `ZSR_PG_SKU` i magazyn 32 GiB; w zakładce *Networking* *Public access* z regułą dla adresu maszyny. Wypełnienie formularza tworzy dokładnie te zasoby, które potem widać w CLI — dlatego warto porównać obie ścieżki na tym samym serwerze.

Uwagi do tworzenia:

- tworzenie serwera trwa zwykle od kilku do ponad dwudziestu minut (w subskrypcji testowej: 25 minut) i *zajmuje terminal*, dlatego w tym czasie należy wykonać zadanie F (obserwacja w portalu) i wrócić tutaj.
- CLI ostrzeże, że wybrany rozmiar należy do warstwy płatnej (*Paid Tier*) — dla subskrypcji studenckiej to oczekiwana informacja, koszty liczone są według tabeli w sekcji *Przygotowanie*.
- nazwa serwera jest globalnie unikalna (staje się częścią DNS), a w razie konfliktu należy ją zmienić, np. dodać cyfry.

Po zakończeniu tworzenia należy odczytać stan serwera i jego reguły zapory:

```bash
az postgres flexible-server show --resource-group "$ZSR_RG" --name "$ZSR_PG" \
  --query '{name:name, state:state, fqdn:fullyQualifiedDomainName, sku:sku.name}' --output json
az postgres flexible-server firewall-rule list --resource-group "$ZSR_RG" \
  --server-name "$ZSR_PG" --output table
```

Na liście reguł jest jedna pozycja o automatycznej nazwie postaci `FirewallIPAddress_...`, obejmująca adres maszyny. Tę samą listę widać w portalu w serwerze pod *Networking* → *Firewall rules*; regułę dla nowego adresu dodaje tam przycisk *Add firewall rule*. Połączenie wykonuje się *z maszyny wirtualnej*, na której klienta bazy trzeba doinstalować (w Cloud Shell `psql` już jest, ale serwer widzi tylko adres z zapory):

```bash
ssh zsradmin@"$ZSR_VM_IP"
sudo apt-get install -y postgresql-client
```

Następnie *na maszynie* łączy się z bazą i zapisuje dane ćwiczenia (hasło podaje się w zmiennej środowiskowej lub pozwala psql o nie zapytać). Zmienna `ZSR_PG` istnieje w sesji Cloud Shell, ale nie na maszynie, dlatego nazwę serwera wpisuje się jawnie:

```bash
PGPASSWORD='WLASNE_MOCNE_HASLO' psql \
  "host=pg-twojkod-a1.postgres.database.azure.com user=zsradmin dbname=postgres sslmode=require" \
  -c "CREATE TABLE zsr_proba (id serial PRIMARY KEY, wpis text, wpisano timestamptz DEFAULT now());" \
  -c "INSERT INTO zsr_proba (wpis) VALUES ('pierwszy wiersz z maszyny');" \
  -c "SELECT * FROM zsr_proba;"
```

Połączenie wymaga `sslmode=require`: platforma wystawia certyfikat serwera, a psql odmawia wysyłania danych bez TLS.

*Weryfikacja:* polecenie `SELECT` zwraca jeden wiersz z tekstem `pierwszy wiersz z maszyny`. Należy umieć wskazać, dlaczego połączenie działa z maszyny, a z Cloud Shell odmówiłoby (reguła zapory obejmuje tylko adres maszyny) — oraz że baza jest zasobem platformy: po stronie studenta nie instaluje się żadnego serwera PostgreSQL.

== Bonus: połączenie z Cloud Shell

Każde dodatkowe miejsce, z którego ma działać połączenie, wymaga reguły zapory. Cloud Shell ma inny adres wyjściowy niż maszyna; można go odczytać i dopisać regułę:

```bash
ZSR_EGRESS=$(curl -s https://ifconfig.me)
az postgres flexible-server firewall-rule create --resource-group "$ZSR_RG" \
  --server-name "$ZSR_PG" --name allow-cloudshell \
  --start-ip-address "$ZSR_EGRESS" --end-ip-address "$ZSR_EGRESS"
psql "host=${ZSR_PG}.postgres.database.azure.com user=zsradmin dbname=postgres sslmode=require"
```

Tym samym poleceniem dodaje się własny adres domowy; po ćwiczeniu cała zapora znika razem z grupą zasobów.

#pagebreak()

= F. Obserwacja: log, metryki i koszty

Zadanie wykonuje się *podczas tworzenia bazy* z zadania E. Platforma rejestruje każdą operację i pomiar, więc bez dodatkowych narzędzi można odczytać, co działo się z zasobami.

*Log aktywności* (*activity log*) wypisuje operacje na grupie zasobów; widać w nim tworzenie maszyny, reguły NSG i zapisy serwera bazy:

```bash
az monitor activity-log list --resource-group "$ZSR_RG" --offset 1h \
  --query "[].{operacja:operationName.value, status:status.value, czas:eventTimestamp}" \
  --output table
```

Ten sam log jest w portalu w grupie zasobów pod zakładką *Activity log*.

*Metryki* maszyny odczytuje się w portalu (maszyna → *Metrics*, metryka *Percentage CPU*), gdzie wykres powstaje bez wpisywania zapytań. Aby wykres pokazał obciążenie, *na maszynie* należy uruchomić na minutę obciążenie rdzenia i wyjść z niej:

```bash
timeout 60 sh -c 'yes > /dev/null' &
exit
```

Wartość można też odczytać z CLI po zakończeniu obciążenia:

```bash
ZSR_VM_ID=$(az vm show --resource-group "$ZSR_RG" --name "vm-$ZSR_KOD" --query id --output tsv)
az monitor metrics list --resource "$ZSR_VM_ID" --metric "Percentage CPU" \
  --offset 5m --aggregation Maximum --output table
```

*Koszty* widać w portalu pod *Cost Management + Billing*: widok *Cost analysis* sumuje zużycie subskrypcji i pozwala rozgrupować po nazwie zasobu lub etykiecie (grupa ma etykietę `course=zsr`, więc jej koszty da się odseparować). W tym samym miejscu widać stan kredytu i usługi objęte darmowymi kwotami. Logowanie do portalu raz na jakiś czas jest dodatkowo potrzebne, aby subskrypcja nie była uznana za nieaktywną.

== Bonus: Resource Graph

*Azure Resource Graph* odpowiada na pytania o wszystkie zasoby subskrypcji jednym zapytaniem, szybciej niż iterowanie po grupach. W Cloud Shell polecenie może przy pierwszym użyciu poprosić o instalację rozszerzenia — należy wyrazić zgodę:

```bash
az graph query --graph-query \
  "Resources | where resourceGroup =~ '$ZSR_RG' | project name, type, location | order by name asc" \
  --output table
```

*Weryfikacja:* log z ostatniej godziny zawiera operacje `Microsoft.Compute/virtualMachines/write` i `Microsoft.Network/networkSecurityGroups/securityRules/write`, wykres CPU pokazał wzrost podczas obciążenia, a zapytanie Resource Graph zwróciło wszystkie zasoby utworzone na zajęciach wraz z ich regionem.

= G. Sprzątanie i potwierdzenie

Na koniec spotkania cała grupa zasobów jest usuwana jednym poleceniem — to najsolidniejszy sposób na zatrzymanie rozliczeń, bo kasuje maszynę, dysk, adres IP, konto storage *oraz serwer bazy wraz z danymi ćwiczenia*:

```bash
az group delete --name "$ZSR_RG" --yes --no-wait
az group exists --name "$ZSR_RG"
```

Ten sam efekt daje portal: *Resource groups* → otwarcie grupy `$ZSR_RG` → *Delete resource group*, wpisanie nazwy grupy w polu potwierdzenia i *Delete*. Usunięcie jest nieodwracalne, więc portal przed potwierdzeniem pokazuje listę zasobów, które znikną.

Opcja `--no-wait` oddaje terminal od razu, a usunięcie trwa kilka minut; polecenie `az group exists` zwraca `false` dopiero po zakończeniu, więc jeżeli zwróci `true`, należy je powtórzyć po chwili. Zasoby spoza grupy (na przykład automatyczna `NetworkWatcherRG`) pozostają nienaruszone.

Usunięcie grupy jest nieodwracalne: danych z bazy i plików z konta storage nie da się odzyskać, dlatego *Weryfikacja* zadania E wykonuje się przed sprzątaniem. Wynik `az group list` powinien pokazywać po zakończeniu tylko grupy, które istniały przed zajęciami.

*Weryfikacja:* polecenie `az group exists` zwraca `false`, a w portalu grupa zniknęła. Należy umieć wyjaśnić, dlaczego zatrzymanie maszyny (`az vm deallocate`) zatrzymujełoby tylko część kosztów (dysk i adres IP rozliczane są dalej), a usunięcie grupy zatrzymuje wszystkie.

= Odbiór i zakończenie

Do odbioru należy przedstawić:

1. notatkę z identyfikatorami: subskrypcja, dzierżawa, region i pseudonim `ZSR_KOD`;
2. wynik `az group show` z etykietami oraz potwierdzenie roundtripu bloba (`cat proba-pobrane.txt`);
3. odpowiedź HTTP z zewnątrz (`curl` o kodzie 200) i listę reguł NSG;
4. wynik `SELECT` z wierszem zapisanym z maszyny;
5. potwierdzenie sprzątania: `az group exists` zwracające `false`;
6. plik z poleceniami wykonanymi na zajęciach (notatnik), uporządkowany jak skrypt.

Plik z poleceniami warto zachować w repozytorium: na kolejnym spotkaniu te same zasoby powstaną deklaratywnie w Terraformie, a dziś zebrane polecenia będą punktem odniesienia. Nie należy zapisywać w nim haseł ani kluczy.

= Diagnostyka problemów

- Tworzenie zasobu w regionie kończy się odmową lub `NotAvailableForSubscription`: subskrypcja studencka ma politykę *Allowed resource deployment regions*. Regiony należy czytać z `parameters.listOfAllowedLocations` przypisania polityki, a nie z `az account list-locations`, które wypisuje wszystkie regiony świata. Pomocniczo działa preflight z zadania A.
- `az vm list-usage` zwraca **pusty wynik** zamiast liczb: dostawca `Microsoft.Compute` nie jest zarejestrowany. Należy sprawdzić `az provider show --namespace Microsoft.Compute --query registrationState`, zarejestrować brakujące providery (`Storage`, `Compute`, `Network`, `DBforPostgreSQL`, `Quota`) i odczekać do stanu `Registered` (zwykle półtorej minuty).
- `az group create` w niedozwolonym regionie **przechodzi**, a zasób w tej grupie zostaje odrzucony: polityka dotyczy zasobów, nie grup zasobów. Nie należy wnioskować o dozwolonym regionie na podstawie tego, że grupa powstała.
- `SkuNotAvailable` przy tworzeniu serwera PostgreSQL: wybrany wariant bazy nie występuje w tym regionie (dotyczy zwłaszcza `Standard_B1ms`, którego nie ma w każdym regionie i nie w każdej subskrypcji). Należy uruchomić preflight dla własnej subskrypcji i użyć regionu oraz `ZSR_PG_SKU`, które wypisał.
- `az postgres flexible-server list-skus` zwraca dwa różne kształty odpowiedzi: płaską listę SKU albo obiekt `FlexibleServerCapabilities` z zagnieżdżeniem `supportedServerEditions[].supportedServerSkus[]`. Zapytanie o SKU musi obsługiwać oba; preflight robi to za użytkownika.
- `az vm create` kończy się śladem stosu z `The content for this response was already consumed`: to znany błąd CLI przy odrzuceniu wdrożenia (m.in. przez politykę regionów); prawdziwa przyczyna jest ukryta. Należy sprawdzić region względem `parameters.listOfAllowedLocations`, rozmiar względem quoty rodziny (`az vm list-usage`) i powtórzyć preflight. Wdrożenie w niedozwolonym regionie odrzuca polityka, a nie CLI.
- `az vm create` kończy się śladem stosu z `The content for this response was already consumed`: to znany błąd CLI przy odrzuceniu wdrożenia (m.in. przez politykę regionów); prawdziwa przyczyna jest ukryta. Należy sprawdzić region względem `parameters.listOfAllowedLocations`, rozmiar względem quoty rodziny (`az vm list-usage`) i powtórzyć preflight. Wdrożenie w niedozwolonym regionie odrzuca polityka, a nie CLI.
- Blob 403 `This request is not authorized to perform this operation`: brak roli płaszczyzny danych. Należy nadać `Storage Blob Data Contributor` na konto storage (zadanie C) i odczekać około minuty na propagację.
- `StorageAccountAlreadyTaken` lub konflikt nazwy serwera: nazwy obu zasobów są globalne; wystarczy dodać do nazwy cyfry.
- SSH `Permission denied (publickey)` po wygaśnięciu sesji Cloud Shell: klucz z sesji efemerycznej przepadł. Nowy klucz z aktualnej sesji wgrywa `az vm user update --resource-group "$ZSR_RG" --name "vm-$ZSR_KOD" --username zsradmin --ssh-key-value "$(cat ~/.ssh/id_rsa.pub)"`.
- `psql: command not found` na maszynie: klienta trzeba doinstalować (`sudo apt-get install -y postgresql-client`); w Cloud Shell jest już dostępny.
- Tworzenie serwera trwa bardzo długo: stan odczytuje `az postgres flexible-server show --query state`; `Provisioning` przez kilkanaście minut jest normalne. Terminal zajęty tworzeniem można przerwać skrótem Ctrl+C i sprawdzić stan w portalu; sam serwer tworzy się dalej.
- Połączenie z bazą odmawia: należy sprawdzić reguły zapory (`az postgres flexible-server firewall-rule list`), pełną nazwę hosta (`.postgres.database.azure.com`) i `sslmode=require`.
- Polecenie `az postgres flexible-server connect`, o którym wspomina komunikat CLI, wymaga osobnego rozszerzenia; na zajęciach zamiast niego używa się klienta `psql`.
- Cloud Shell nie startuje: wymaga zarejestrowanego dostawcy `Microsoft.CloudShell` w subskrypcji (Portal → *Subscriptions* → *Resource providers*) i działa bez konta storage tylko w trybie efemerycznym.

= Pytania końcowe i źródła

1. Czym różni się dzierżawa od subskrypcji i do której z nich przypisuje się grupę zasobów?
2. Dlaczego nazwa konta storage musi być globalnie unikalna, a nazwa maszyny już nie?
3. Dlaczego rola Owner subskrypcji nie wystarczyła do zapisania bloba i jaka rola została dodana?
4. Dlaczego SSH do maszyny działało od razu po utworzeniu, a nginx dopiero po poleceniu `az vm open-port`?
5. Dlaczego połączenie z bazą działało z maszyny, a z Cloud Shell dopiero po dodaniu reguły zapory?
6. Co przestaje być rozliczane po `az group delete`, czego nie osiągnęłoby samo `az vm deallocate`?

#link("https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/overview")[Hierarchia zasobów i ARM] · #link("https://learn.microsoft.com/en-us/azure/governance/management-groups/overview")[Grupy zarządzania] · #link("https://learn.microsoft.com/en-us/azure/cloud-shell/features")[Cloud Shell: narzędzia] · #link("https://learn.microsoft.com/en-us/azure/cloud-shell/get-started/ephemeral")[Cloud Shell: sesja efemeryczna] · #link("https://learn.microsoft.com/en-us/azure/virtual-machines/sizes")[Rozmiary maszyn wirtualnych] · #link("https://learn.microsoft.com/en-us/azure/virtual-machines/quotas")[Limity vCPU] · #link("https://learn.microsoft.com/en-us/azure/storage/blobs/authorize-data-operations-cli")[RBAC dla danych blob] · #link("https://learn.microsoft.com/en-us/cli/azure/postgres/flexible-server")[az postgres flexible-server] · #link("https://learn.microsoft.com/en-us/azure/postgresql/flexible-server/how-to-manage-firewall-cli")[Zapora serwera PostgreSQL] · #link("https://learn.microsoft.com/en-us/azure/governance/resource-graph/first-query-azurecli")[Azure Resource Graph] · #link("https://azure.microsoft.com/en-us/free/students")[Azure for Students] · #link("https://azure.microsoft.com/en-us/pricing/offers/ms-azr-0170p")[Szczegóły oferty studenckiej] · #link("https://learn.microsoft.com/en-us/rest/api/cost-management/retail-prices/azure-retail-prices")[Cennik detaliczny (API)]

#include "chapters/azure-terraform.typ"
