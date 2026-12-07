# Draft. Zakresy wersji wymagają zawężenia po testach i zachowania lockfile.
terraform {
  required_version = ">= 1.6, < 2.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
  backend "azurerm" {}
}

provider "azurerm" {
  features {}
  # Provider nie rejestruje automatycznie niepotrzebnych usług.
  # W kolejnych etapach rejestrujemy wymagane namespaces świadomie.
  resource_provider_registrations = "none"
}

variable "student_code" {
  description = "Krótki pseudonim studenta, bez danych osobowych."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9]{3,12}$", var.student_code))
    error_message = "Użyj 3–12 małych liter lub cyfr."
  }
}

variable "location" {
  description = "Region zweryfikowany dla subskrypcji studenckiej."
  type        = string
}

resource "azurerm_resource_group" "lab" {
  name     = "rg-zsr-${var.student_code}-a1"
  location = var.location
  tags = {
    course = "zsr"
    owner  = var.student_code
    lab    = "a1"
  }
}

output "resource_group_name" {
  value = azurerm_resource_group.lab.name
}
