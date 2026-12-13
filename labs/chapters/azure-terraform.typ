#pagebreak()

= Część II. Pierwsza infrastruktura z Terraformem

== Wprowadzenie

Na poprzednich zajęciach grupa zasobów i maszyna wirtualna powstały w portalu i za pomocą Azure CLI. Tym razem te elementy zostaną opisane w języku Terraform. Powstaną sieć, maszyna Ubuntu i serwer nginx. Terraform porównuje konfigurację ze stanem zasobów, pokazuje plan zmian i realizuje go po zatwierdzeniu.

== Przygotowanie

Wymagana jest aktywna subskrypcja Azure for Students oraz znajomość Bash i SSH. Ćwiczenie trwa około dwóch godzin. Polecenia wykonuje się w Cloud Shell w trybie Bash, a wyniki można oglądać w portalu Azure. Terraform i Azure CLI są w nim już zainstalowane. Do edycji plików służy na przykład `nano` lub polecenie `code .`.

Cloud Shell należy uruchomić z trwałym magazynem Azure Files, dzięki czemu katalog domowy i plik stanu przetrwają zamknięcie sesji. Jeśli poprzednio wybrano sesję efemeryczną, w ustawieniach Cloud Shell należy wybrać *Reset User Settings*, a następnie *Mount storage account*. Konto storage ma własny cykl życia i może generować koszt. Plik `terraform.tfstate` zawiera dane infrastruktury, dlatego nie należy umieszczać go w publicznym repozytorium.

== A. Konto i środowisko

Należy wybrać po identyfikatorze subskrypcję Azure for Students, ustawić jej ID dla providera Terraform oraz przygotować katalog i klucz SSH. Jeśli klucz istnieje, należy użyć go ponownie.

```bash
terraform version
az account list --output table
az account set --subscription ID_SUBSKRYPCJI
az account show --query '{name:name,id:id,tenantId:tenantId}' --output table
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
mkdir -p ~/zsr-terraform
cd ~/zsr-terraform
ssh-keygen -t ed25519 -f ~/.ssh/zsr-terraform -N ''
```


Należy uruchomić skrypt preflight z poprzednich zajęć, dostępny w #link("https://www.cs.put.poznan.pl/jwozniak/labs/azure-materialy.zip")[azure-materialy.zip]. Po pobraniu i rozpakowaniu archiwum w katalogu domowym należy wykonać poniższe polecenie. Skrypt sprawdza politykę regionów, rejestrację providerów, limity vCPU i dostępne rozmiary VM oraz warianty PostgreSQL. Opcja `--all` wypisuje alternatywne pary regionu i rozmiaru. Należy przepisać wybrany region i rozmiar do pliku zmiennych w zadaniu B.

```bash
cd ~
curl -fsSLo azure-materialy.zip https://www.cs.put.poznan.pl/jwozniak/labs/azure-materialy.zip
unzip -o azure-materialy.zip
bash ~/materialy/azure/preflight/azure-preflight.sh --all
cd ~/zsr-terraform
```


*Weryfikacja:* `az account show` pokazuje właściwą subskrypcję, a polecenie `terraform version` wypisuje wersję narzędzia.

== B. Pierwsza grupa zasobów

W katalogu `~/zsr-terraform` należy zapisać poniższy plik `main.tf`. Blok `provider` łączy Terraform z Azure poprzez zalogowane Azure CLI. Blok `resource` opisuje grupę zasobów, a `var.name` odwołuje się do zmiennej wejściowej.

```hcl
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}
provider "azurerm" {
  features {}
  resource_provider_registrations = "none"
}
variable "name" { type = string }
variable "location" { type = string }
variable "vm_size" { type = string }
variable "public_key_path" { type = string }
variable "rules" {
  type = map(object({
    port     = number
    priority = number
    source   = string
  }))
}
resource "azurerm_resource_group" "lab" {
  name     = "rg-${var.name}"
  location = var.location
  tags     = { course = "zsr", stage = "terraform" }
}
```


Należy utworzyć plik `terraform.tfvars` i uzupełnić własny identyfikator, dopuszczony region oraz rozmiar VM. W polu `source` należy wpisać publiczny adres IPv4 wyjścia Cloud Shell z maską `/32`. Adres można odczytać za pomocą `curl -4 https://api.ipify.org`. Ścieżkę klucza publicznego wypisuje `echo "$HOME/.ssh/zsr-terraform.pub"`.

```hcl
name            = "zsr-KOD"
location        = "WYBRANY_REGION"
vm_size         = "Standard_B1s"
public_key_path = "/home/UZYTKOWNIK/.ssh/zsr-terraform.pub"
rules = {
  ssh = { port = 22, priority = 1001, source = "ADRES_IP/32" }
}
```


`init` pobiera provider, `fmt` formatuje pliki, `validate` sprawdza konfigurację, `plan` pokazuje proponowane zmiany, a `apply` wykonuje je po zatwierdzeniu.

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
terraform state list
terraform plan
```


Należy zmienić tag `stage` w `main.tf`, obejrzeć nowy plan i zatwierdzić zmianę poleceniem `terraform apply`. Należy porównać tag w portalu i konfiguracji.

*Weryfikacja:* pierwszy plan zawiera utworzenie grupy, a zmiana tagu daje aktualizację istniejącego zasobu. Kolejny plan po wdrożeniu zgłasza brak zmian.

== C. Sieć i maszyna

Należy dopisać do `main.tf` poniższe bloki. Sieć składa się z VNet, podsieci, publicznego IP, karty sieciowej i NSG. Referencje takie jak `azurerm_subnet.lab.id` przekazują identyfikator zasobu i tworzą zależności. Terraform ustala na ich podstawie kolejność operacji.

```hcl
resource "azurerm_virtual_network" "lab" {
  name                = "vnet-${var.name}"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  address_space       = ["10.10.0.0/16"]
}
resource "azurerm_subnet" "lab" {
  name                 = "subnet-lab"
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.lab.name
  address_prefixes     = ["10.10.1.0/24"]
}
resource "azurerm_public_ip" "lab" {
  name                = "ip-${var.name}"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  allocation_method   = "Static"
  sku                 = "Standard"
}
resource "azurerm_network_security_group" "lab" {
  name                = "nsg-${var.name}"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
}
resource "azurerm_network_security_rule" "lab" {
  for_each                    = var.rules
  name                        = each.key
  priority                    = each.value.priority
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = tostring(each.value.port)
  source_address_prefix       = each.value.source
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.lab.name
  network_security_group_name = azurerm_network_security_group.lab.name
}
resource "azurerm_network_interface" "lab" {
  name                = "nic-${var.name}"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.lab.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.lab.id
  }
}
resource "azurerm_network_interface_security_group_association" "lab" {
  network_interface_id      = azurerm_network_interface.lab.id
  network_security_group_id = azurerm_network_security_group.lab.id
}
resource "azurerm_linux_virtual_machine" "lab" {
  name                  = "vm-${var.name}"
  location              = azurerm_resource_group.lab.location
  resource_group_name   = azurerm_resource_group.lab.name
  size                  = var.vm_size
  admin_username        = "zsradmin"
  network_interface_ids = [azurerm_network_interface.lab.id]
  admin_ssh_key {
    username   = "zsradmin"
    public_key = file(var.public_key_path)
  }
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }
  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
  custom_data = base64encode(file("${path.module}/cloud-init.yaml"))
}
output "public_ip" { value = azurerm_public_ip.lab.ip_address }
output "ports" {
  value = {
    for name, rule in azurerm_network_security_rule.lab :
    name => rule.destination_port_range
  }
}
```


Należy utworzyć plik `cloud-init.yaml`. Cloud-init zainstaluje nginx przy pierwszym uruchomieniu maszyny.

```yaml
#cloud-config
package_update: true
packages:
  - nginx
runcmd:
  - systemctl enable --now nginx
```


Należy sprawdzić plan i zastosować konfigurację. Tworzenie maszyny oraz instalacja pakietów trwają kilka minut.

```bash
terraform fmt
terraform validate
terraform plan
terraform apply
terraform output public_ip
ssh -i ~/.ssh/zsr-terraform zsradmin@ADRES_IP
```


Na maszynie należy poczekać na cloud-init i sprawdzić nginx, po czym wrócić do Cloud Shell.

```bash
cloud-init status --wait
curl -I http://localhost
exit
```


*Weryfikacja:* VM i jej sieć są widoczne w portalu, połączenie SSH działa, a nginx odpowiada HTTP 200. W planie przed wdrożeniem adres publiczny był oznaczony jako `(known after apply)`.

== D. Reguły sieciowe

Reguły NSG opisuje mapa `rules`. `for_each` tworzy instancję zasobu dla każdego wpisu mapy. `each.key` to nazwa reguły, a `each.value` zawiera port, priorytet i adres źródłowy. Wyrażenie `for` w wyniku `ports` tworzy mapę nazw reguł i portów.

Należy dopisać do mapy `rules` w `terraform.tfvars` poniższy wpis, pozostawiając regułę `ssh`.

```hcl
http = { port = 80, priority = 1002, source = "*" }
```


Należy obejrzeć plan, zatwierdzić zmianę, odczytać `terraform output ports` i wykonać `curl -I http://ADRES_IP` w Cloud Shell. Następnie należy usunąć wpis `http`, obejrzeć plan i wykonać `terraform apply`.

*Weryfikacja:* plan dodaje, a następnie usuwa regułę HTTP bez wymiany VM. Po dodaniu reguły nginx odpowiada HTTP 200, a po usunięciu pozostaje reguła SSH.

== E. Zadanie samodzielne — osobny PostgreSQL

Należy rozbudować projekt Terraform o zarządzany serwer *Azure Database for PostgreSQL Flexible Server*, podobny do utworzonego podczas pierwszego spotkania Azure. Wykorzystać zasoby `azurerm_postgresql_flexible_server`, `azurerm_postgresql_flexible_server_database` oraz `azurerm_postgresql_flexible_server_firewall_rule`. Serwer należy umieścić w istniejącej grupie i regionie, korzystając z referencji do `azurerm_resource_group.lab`. Należy wybrać wersję PostgreSQL 17, dysk 32 GiB oraz wariant Burstable wskazany przez preflight. W Terraformie nazwa SKU ma postać np. `B_Standard_B1ms`. Baza danych wewnątrz serwera ma nazwę `directus` i korzysta z identyfikatora serwera przez `server_id`.

Nazwa serwera musi być globalnie unikatowa. Reguła zapory ma dopuszczać tylko publiczny adres IP utworzonej maszyny. Jej początkowy i końcowy adres należy pobrać przez referencję `azurerm_public_ip.lab.ip_address`. Jako wynik `output` należy udostępnić nazwę DNS serwera, odwołując się do jego atrybutu `fqdn`.

Hasło administratora należy przekazać do Terraform przez zmienną wejściową oznaczoną `sensitive = true` i zmienną środowiskową `TF_VAR_pg_password`. Hasło trzeba ustawić w bieżącej sesji bez zapisywania w pliku `terraform.tfvars`. Oznaczenie `sensitive` ukrywa wartość w standardowym wyjściu, ale hasło nadal może znaleźć się w pliku stanu. Należy przechowywać stan w trwałym katalogu Cloud Shell i ograniczyć dostęp do niego.

```bash
read -rs -p 'Hasło PostgreSQL: ' TF_VAR_pg_password
echo
export TF_VAR_pg_password
```

Przed wdrożeniem należy sprawdzić wynik `terraform plan`, a następnie wykonać `terraform apply`. Utworzenie serwera może potrwać kilkadziesiąt minut, a jego działanie i dysk zużywają środki subskrypcji. Po wdrożeniu należy połączyć się z VM przez SSH, zainstalować klienta `postgresql-client` i wykonać zapytanie `SELECT version();` na serwerze, używając jego nazwy DNS i `sslmode=require`, jak w części I. Szczegóły argumentów zasobów należy sprawdzić w #link("https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/postgresql_flexible_server")[dokumentacji serwera] i #link("https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/postgresql_flexible_server_firewall_rule")[dokumentacji reguły zapory].

*Weryfikacja:* `terraform output` pokazuje nazwę DNS serwera, `SELECT version()` wykonane z VM zwraca wersję PostgreSQL, a w portalu reguła zapory wskazuje publiczny adres tej VM. Kolejny `terraform plan` pokazuje brak zmian.

== F. Zadanie samodzielne — Directus i PostgreSQL

Directus to aplikacja do zarządzania treścią, która przechowuje dane w PostgreSQL. Należy uruchomić ją na VM z zadania C i połączyć z bazą `directus` na serwerze z zadania E. W odróżnieniu od maszyny baza jest osobną usługą zarządzaną przez Azure.

1. W projekcie Terraform należy dodać do mapy `rules` regułę TCP dla portu `8055` z wolnym priorytetem. Należy ograniczyć źródło do publicznego adresu komputera, na którym będzie otwarta przeglądarka, z maską `/32`. W Cloud Shell wykonać `terraform plan` i `terraform apply`.
2. Na VM przez SSH należy zainstalować Docker i klienta PostgreSQL: `sudo apt-get update` oraz `sudo apt-get install -y docker.io postgresql-client`. Sprawdzić połączenie do bazy `directus` przez `psql` i `sslmode=require`. Hasło bazy jest takie samo jak przy tworzeniu serwera.
3. Na VM przygotować plik `directus.env` i ograniczyć dostęp poleceniem `chmod 600 directus.env`. Należy wypełnić poniższe wartości: adres DNS z `terraform output`, hasło administratora PostgreSQL oraz własne hasło administratora Directusa. `SECRET` powinien być losowym ciągiem, który można wygenerować na VM poleceniem `openssl rand -hex 32`.

```text
DB_CLIENT=pg
DB_HOST=NAZWA_SERWERA.postgres.database.azure.com
DB_PORT=5432
DB_DATABASE=directus
DB_USER=zsradmin
DB_PASSWORD=HASLO_POSTGRESQL
DB_SSL=true
SECRET=LOSOWY_CIAG
ADMIN_EMAIL=admin@example.com
ADMIN_PASSWORD=HASLO_DIRECTUS
PUBLIC_URL=http://ADRES_PUBLICZNY_VM:8055
```

4. Na VM należy uruchomić kontener i sprawdzić logi. Inicjalizacja tworzy tabele aplikacji w osobnej bazie, co może potrwać kilka minut.

```bash
sudo docker run -d --name directus --env-file directus.env \
  -p 8055:8055 directus/directus:11.17.0
sudo docker logs -f directus
```

5. W przeglądarce należy otworzyć `http://ADRES_PUBLICZNY_VM:8055`, zalogować się danymi z pliku i utworzyć kolekcję z polem tekstowym oraz jednym rekordem. Następnie zrestartować kontener poleceniem `sudo docker restart directus` i ponownie odczytać rekord.

*Weryfikacja:* interfejs Directusa jest dostępny z przeglądarki, a dodany rekord przetrwał restart kontenera. Zapytanie przez `psql` w bazie `directus` pokazuje tabelę utworzonej kolekcji. W portalu widoczne są oddzielnie VM i Flexible Server.

== G. Sprzątanie

Należy sprawdzić plan usunięcia i zatwierdzić usuwanie przez wpisanie `yes`. W nazwie grupy trzeba podstawić własny identyfikator.

```bash
terraform plan -destroy
terraform destroy
terraform state list
az group exists --name rg-zsr-KOD
```


*Weryfikacja:* lista stanu jest pusta, a `az group exists` zwraca `false`. Konto storage Cloud Shell pozostaje oddzielnym zasobem.

== Diagnostyka

- W przypadku błędu subskrypcji należy sprawdzić `az account show` i ponownie ustawić `ARM_SUBSCRIPTION_ID`.
- Błąd polityki regionów lub limitu vCPU wymaga wyboru innej dostępnej pary regionu i rozmiaru VM oraz ponownego sprawdzenia planu. `SkuNotAvailable` może oznaczać chwilowy brak pojemności mimo dodatniego limitu i wyniku preflightu. Wtedy należy wybrać inną parę z wyniku `--all`, uwzględniając koszt większej VM. Zmiana regionu grupy może wymagać odtworzenia zasobów, co pokaże plan Terraform.
- Przy błędzie `SkuNotAvailable` serwera PostgreSQL należy sprawdzić inne rozmiary i regiony dostępne w preflightcie. Podczas testu w Austria East B1ms był w katalogu, ale jego utworzenie zostało odrzucone. W Denmark East ta sama konfiguracja została wdrożona.
- Jeśli plan chce zmienić automatycznie przydzieloną strefę PostgreSQL, a Azure odrzuca tę zmianę, można dodać w zasobie serwera `lifecycle { ignore_changes = [zone] }`. Azure wybiera wtedy strefę, a Terraform nie próbuje jej później zmieniać.
- Przy problemie z SSH należy sprawdzić klucz, publiczny adres VM i adres źródłowy reguły. Adres wyjściowy Cloud Shell może zmienić się po ponownym uruchomieniu sesji.
- Stan instalacji nginx można sprawdzić po SSH przez `cloud-init status --wait` oraz w pliku `/var/log/cloud-init-output.log`.
- W razie utraty stanu sesji efemerycznej należy odszukać i usunąć własną grupę zasobów w portalu przed rozpoczęciem projektu od nowa.

== Źródła

- #link("https://learn.microsoft.com/en-us/azure/developer/terraform/authenticate-to-azure")[Uwierzytelnianie Terraform w Azure].
- #link("https://developer.hashicorp.com/terraform/language/expressions/references")[Referencje i zależności Terraform].
- #link("https://developer.hashicorp.com/terraform/language/meta-arguments/for_each")[Terraform for_each].
- #link("https://learn.microsoft.com/en-us/azure/cloud-shell/persisting-shell-storage")[Trwałość plików Cloud Shell].
- #link("https://directus.com/docs/self-hosting/deploying")[Wdrażanie Directusa].
- #link("https://directus.com/docs/configuration/database")[Konfiguracja połączenia Directusa z bazą].
