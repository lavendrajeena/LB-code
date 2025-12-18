variable "name" {}
variable "address_space" {
  type = list(string)
}
variable "resource_group_name" {}
variable "location" {}

resource "azurerm_virtual_network" "vnet" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.address_space
}

