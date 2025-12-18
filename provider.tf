terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "4.35.0"
    }
  }
}

provider "azurerm" {
  subscription_id = "855e86f3-67f8-46b5-b7ab-9a60a96e8dfd"
  features {}
}
