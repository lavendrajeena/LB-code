variable "name" {}
variable "rg_name" {}
variable "vnet_name" {}
variable "prefixes" {}


resource "azurerm_subnet" "subnet" {
  name                 = var.name
  resource_group_name  = var.rg_name
  virtual_network_name = var.vnet_name
  address_prefixes     = var.prefixes
  }