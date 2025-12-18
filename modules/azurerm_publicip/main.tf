variable "name" {}
variable "resource_group_name" {}
variable "location" {}

resource "azurerm_public_ip" "jeenapip" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
}