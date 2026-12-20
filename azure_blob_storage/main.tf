terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.16.0"
    }
  }
}

provider "azurerm" {
  features {
    
  }
}

resource "azurerm_resource_group" "example" {
  name     = "rg-state"
  location = "East Asia"
}

resource "azurerm_storage_account" "example" {
  name                     = "tfstatestorage2404"
  resource_group_name      = azurerm_resource_group.example.name
  location                 = azurerm_resource_group.example.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

resource "azurerm_storage_container" "example" {
  name                  = "tfstatecontainer"
  storage_account_id    = azurerm_storage_account.example.id
  container_access_type = "private"
}

# resource "azurerm_storage_blob" "example" {
#   name                 = "my-awesome-content.zip"
#   storage_container_id = azurerm_storage_container.example.id
#   type                 = "Block"
#   source               = "some-local-file.zip"
# }
