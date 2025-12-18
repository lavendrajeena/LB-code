variable "name" {}
variable "loadbalancer_id" {}

resource "azurerm_lb_probe" "jeena_lb_http_probe" {
  name                = "http-probe"
  loadbalancer_id     = var.loadbalancer_id
   protocol            = "Http"
   port                = 80
   request_path        = "/"          # change to "/health" if you have a custom health endpoint
   interval_in_seconds = 15
   number_of_probes    = 2
}