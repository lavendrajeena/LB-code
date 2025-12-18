variable "name" {}
variable "resource_group_name" {}
variable "location" {}
variable "network_interface_ids" {
  description = "List of NIC IDs to attach to the VM"
  type        = list(string)
}
variable "admin_username" {}
variable "admin_password" {
  type        = string
  sensitive   = true
}

variable "custom_data" {
  type      = string
  default   = null
  sensitive = true
}

resource "azurerm_linux_virtual_machine" "vm" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  size                = "Standard_B1s"

  admin_username = var.admin_username
  admin_password = var.admin_password
  disable_password_authentication = false

  network_interface_ids = var.network_interface_ids

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
    custom_data = var.custom_data
}

