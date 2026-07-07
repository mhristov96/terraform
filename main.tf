resource "azurerm_resource_group" "app_resource_group" {
  name     = local.resource_group.name
  location = local.resource_location
}


resource "azurerm_resource_group" "appgrp" {
  name     = "app-grp"
  location = local.resource_location
}


resource "azurerm_virtual_network" "app_vnet" {
  name                = var.app_environment["production"].virtualnetworkname
  location            = azurerm_resource_group.appgrp.location
  resource_group_name = azurerm_resource_group.appgrp.name
  address_space       = [var.app_environment["production"].virtualnetworkcidrblock]


}

resource "azurerm_subnet" "web_subnet01" {
  for_each = var.app_environment["production"].subnets
  name                 = each.key
  resource_group_name  = azurerm_resource_group.appgrp.name
  virtual_network_name = azurerm_virtual_network.app_vnet.name
  address_prefixes     = [each.value.cidrblock]
  depends_on = [azurerm_virtual_network.app_vnet]
}



resource "azurerm_network_interface" "app_nic" {
  name                = var.app_environment["production"].networkinterfacename
  location            = azurerm_resource_group.appgrp.location
  resource_group_name = azurerm_resource_group.appgrp.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.web_subnet01["websubnet"].id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.web_pip01.id
  }
}

  

resource "azurerm_public_ip" "web_pip01" {
  name                = var.app_environment["production"].publicipaddressname
  resource_group_name = azurerm_resource_group.appgrp.name
  location            = azurerm_resource_group.appgrp.location
  allocation_method   = "Static"
  

  tags = {
    environment = "Production"
  }
}
resource "azurerm_network_security_group" "app_nsg" {
  name                = "app_nsg"
  location            = azurerm_resource_group.appgrp.location
  resource_group_name = azurerm_resource_group.appgrp.name
  dynamic "security_rule" {
    for_each = local.network_security_group_rules
    content {
      name                       = "Allow-${security_rule.value.destination_port_range}"
      priority                   = security_rule.value.priority
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = security_rule.value.destination_port_range
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    }
  }

}
resource "azurerm_subnet_network_security_group_association" "websubnet01_app_nsg" {
  for_each = azurerm_subnet.web_subnet01
  subnet_id                 = azurerm_subnet.web_subnet01[each.key].id
  network_security_group_id = azurerm_network_security_group.app_nsg.id
}

resource "azurerm_linux_virtual_machine" "webvm01" {
  name                = "webvm01"
  resource_group_name = azurerm_resource_group.appgrp.name
  location            = azurerm_resource_group.appgrp.location
  size                = var.app_environment["production"].machine_size
  admin_username      = local.admin_username
  admin_password      = azurerm_key_vault_secret.appsecret.value
  disable_password_authentication = false
  custom_data        = data.local_file.cloudinit.content_base64
  network_interface_ids = [
    azurerm_network_interface.app_nic.id
  ]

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
}
data "local_file" "cloudinit" {
  filename = "cloudinit"
}



resource "azurerm_managed_disk" "datadisk01" {
  name                 = "datadisk01"
  location             = azurerm_resource_group.appgrp.location
  resource_group_name  = azurerm_resource_group.appgrp.name
  storage_account_type = "Standard_LRS"
  create_option        = "Empty"
  disk_size_gb         = "4"
}
resource "azurerm_virtual_machine_data_disk_attachment" "datadisk01_webvm01" {
  managed_disk_id    = azurerm_managed_disk.datadisk01.id
  virtual_machine_id = azurerm_linux_virtual_machine.webvm01.id
  lun                = "1"
  caching            = "ReadWrite"
}


output "vm_info" {
  value = {
    vm_name = azurerm_linux_virtual_machine.webvm01.name
    private_ip = azurerm_network_interface.app_nic.private_ip_address
    public_ip = azurerm_public_ip.web_pip01.ip_address
  }
}