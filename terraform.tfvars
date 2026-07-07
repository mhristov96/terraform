app_environment = {
  "production" = {
    virtualnetworkname = "app-vnet"
    subnet_name = "appsubnet"
    virtualnetworkcidrblock = "10.0.0.0/16"
    subnets = {
      websubnet = {cidrblock = "10.0.1.0/24"}
      appsubnet = {cidrblock = "10.0.2.0/24"}

      
    }
    networkinterfacename = "app-nic"
    publicipaddressname = "app-pip"
    virtualmachinename = "app-vm"
    machine_size = "Standard_D2as_v6"
  }
}