variable "name" {}
variable "loadbalancer_id" {}
variable "frontend_ip_configuration_name" {}
variable "backend_address_pool_ids" {}
variable "probe_id" {}

resource "azurerm_lb_rule" "jeena_ilb_http_rule" {
  name                           = var.name
  loadbalancer_id                = var.loadbalancer_id
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = 80
  frontend_ip_configuration_name = var.frontend_ip_configuration_name
  backend_address_pool_ids       = var.backend_address_pool_ids
  probe_id                       = var.probe_id
}