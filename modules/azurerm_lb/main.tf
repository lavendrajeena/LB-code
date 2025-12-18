variable "name" {}
variable "resource_group_name" {}
variable "location" {}
variable "subnet_id" {}

resource "azurerm_lb" "jeena_lb" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Standard"

  frontend_ip_configuration {
    name                 = "InternalFrontend"
    subnet_id            = var.subnet_id
    private_ip_address_allocation = "Dynamic"
  }
}