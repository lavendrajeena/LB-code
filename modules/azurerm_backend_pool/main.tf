variable "loadbalancer_id" {}

resource "azurerm_lb_backend_address_pool" "jeena_lb_pool" {
  name            = "InternalBackendPool"
  loadbalancer_id = var.loadbalancer_id
}