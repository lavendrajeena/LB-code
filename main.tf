locals {
  public_ip_enabled = [false, false, true]
}

# Resource Group
module "rg" {
  source   = "./modules/azurerm_resource_group/"
  name     = "jeena-rg"
  location = "eastus"
}

# Virtual Network
module "vnet" {
  source              = "./modules/azurerm_vnet/"
  name                = "jeena-vnet"
  address_space       = ["10.0.0.0/16"]
  resource_group_name = module.rg.name
  location            = module.rg.location
}

# Subnets
module "subnet" {
  source    = "./modules/azurerm_subnet/"
  count     = 3
  name      = "jeena-subnet-${count.index + 1}"
  rg_name   = module.rg.name
  vnet_name = module.vnet.name
  prefixes  = ["10.0.${count.index + 1}.0/24"]
}

# NSG for private VMs (VM1 & VM2)
module "private_nsg" {
  source              = "./modules/azurerm_nsg/"
  name                = "private-nsg"
  resource_group_name = module.rg.name
  location            = module.rg.location
}

module "jump_nsg" {
  source              = "./modules/azurerm_nsg/"
  name                = "jump-nsg"
  resource_group_name = module.rg.name
  location            = module.rg.location
}

# Public IP for VM3 only
module "pip" {
  source              = "./modules/azurerm_publicip/"
  count               = 1
  name                = "jeena-pip-3"
  resource_group_name = module.rg.name
  location            = module.rg.location
}

# NICs
module "nic" {
  source              = "./modules/azurerm_nic/"
  count               = 3
  name                = "jeena-nic-${count.index + 1}"
  subnet_id           = module.subnet[count.index].id
  pip_id              = local.public_ip_enabled[count.index] ? module.pip[0].id : null
  resource_group_name = module.rg.name
  location            = module.rg.location
}

# Attach NSG to jump server NIC
resource "azurerm_network_interface_security_group_association" "jump_nic_assoc" {
  network_interface_id      = module.nic[2].id
  network_security_group_id = module.jump_nsg.id
}

# Attach NSG to private VMs NICs
resource "azurerm_network_interface_security_group_association" "private_nics_assoc" {
  count                     = 2
  network_interface_id      = module.nic[count.index].id
  network_security_group_id = module.private_nsg.id
}

# Linux VMs
module "vm" {
  source                = "./modules/azurerm_vm/"
  count                 = 3
  name                  = "jeenavm-${count.index + 1}"
  admin_username        = "jeenauser"
  admin_password        = "Lavendra@777"
  network_interface_ids = [module.nic[count.index].id]
  resource_group_name   = module.rg.name
  location              = module.rg.location

  # Only for private VMs (VM1 & VM2)
  custom_data = local.public_ip_enabled[count.index] ? null : base64encode(<<-EOT
    #!/bin/bash
    apt-get update -y
    apt-get install -y nginx
    cat <<EOF > /var/www/html/index.html
    ${file("${path.module}/index-${count.index + 1}.html")}
    EOF
    systemctl enable nginx
    systemctl start nginx
  EOT
  )
}

# Internal Load Balancer
module "lb" {
  source              = "./modules/azurerm_lb/"
  name                = "jeena-lb"
  resource_group_name = module.rg.name
  location            = module.rg.location
  subnet_id           = module.subnet[2].id # Same subnet as VM3 (jump server)
}

# Backend Pool
module "bepool" {
  source          = "./modules/azurerm_backend_pool/"
  loadbalancer_id = module.lb.id
}

# Associate backend pool with VM1 & VM2 NICs
module "bepool_nic_assoc" {
  source                  = "./modules/azurerm_bepool_nic_association/"
  count                   = 2
  network_interface_id    = module.nic[count.index].id
  backend_address_pool_id = module.bepool.id
}

# LB Probe
module "lb_probe" {
  source          = "./modules/azurerm_lb_probe/"
  name            = "http-probe"
  loadbalancer_id = module.lb.id
}

# LB Rule
module "lb_rule" {
  source                         = "./modules/azurerm_lb_rule/"
  name                           = "http-rule"
  loadbalancer_id                = module.lb.id
  frontend_ip_configuration_name = "InternalFrontend"
  backend_address_pool_ids       = [module.bepool.id]
  probe_id                       = module.lb_probe.id
}
