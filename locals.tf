locals {
  resource_location = "westeurope"
  resource_group = {
    name = "new-rg1"
  }
  subnet1 = {
    name            = "websubnet"
    address_prefixes = "10.0.1.0/24"
  }
  subnet2 = {
    name            = "appsubnet"
    address_prefixes = "10.0.2.0/24"
  }
virtual_network = {
    name          = "app-vnet"
    address_space = ["10.0.0.0/16"]
}


network_security_group_rules = [
  {
    priority                   = 300
    destination_port_range       = "80"
  },
  {
    priority                   = 310
    destination_port_range       = "3389"
   },
   {
    priority                   = 320
    destination_port_range       = "22"
   }
 
]

admin_username = "miro0o"
}