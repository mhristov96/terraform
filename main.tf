resource "azurerm_resource_group" "appgrp" {
  name     = "app-grp"
  location = local.resource_location
}

locals {
  _prod = jsondecode(file("${path.module}/prod.json"))
  app_environment = local._prod["app_environment"]
}

data "local_file" "cloudinit" {
  filename = "cloudinit"
}

module "network" {
  source = "./modules/network"

  resource_group_name = azurerm_resource_group.appgrp.name
  location            = local.resource_location
  vnet_name           = local.app_environment["production"].virtualnetworkname
  address_space       = [local.app_environment["production"].virtualnetworkcidrblock]
  subnets             = local.app_environment["production"].subnets
  public_ip_name      = local.app_environment["production"].publicipaddressname
  nsg_rules           = local.network_security_group_rules
}

module "security" {
  source = "./modules/security"

  key_vault_name           = "miro070896"
  key_vault_resource_group = azurerm_resource_group.appgrp.name
  location                 = local.resource_location
  secret_name              = "appsecret"
  secret_value             = "Password123!"
}

module "compute" {
  source = "./modules/compute"

  resource_group_name = azurerm_resource_group.appgrp.name
  location            = local.resource_location
  network_interface_name = local.app_environment["production"].networkinterfacename
  subnet_id           = module.network.subnet_ids["websubnet"]
  public_ip_id        = module.network.public_ip_id
  machine_size        = local.app_environment["production"].machine_size
  admin_username      = local.admin_username
  admin_password      = module.security.secret_value
  cloudinit_content_base64 = data.local_file.cloudinit.content_base64
  vm_name             = local.app_environment["production"].virtualmachinename
  disk_size_gb        = 4
}

output "vm_info" {
  value = {
    vm_name    = module.compute.vm_name
    private_ip = module.compute.private_ip
    public_ip  = module.compute.public_ip_id
  }
}