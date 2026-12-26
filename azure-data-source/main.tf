terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.16.0"
    }
  }
}

provider "azurerm" {
  # Configuration options
  features {

  }
}

data "azurerm_resource_group" "existing-rg" {
  name = "rg-data-source"
}

resource "azurerm_storage_account" "example" {
  name                     = "tfstatestorage24042000"
  resource_group_name      = data.azurerm_resource_group.existing-rg.name
  location                 = data.azurerm_resource_group.existing-rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}