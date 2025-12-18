variable "network_interface_id" {}
variable "backend_address_pool_id" {}

resource "azurerm_network_interface_backend_address_pool_association" "jeena_vm1_assoc" {
  network_interface_id    = var.network_interface_id   # VM1 NIC
  ip_configuration_name   = "internal"        # Must match NIC config name in your nic module
  backend_address_pool_id = var.backend_address_pool_id 
}
