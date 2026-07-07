variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "vnet_name" { type = string }
variable "address_space" { type = list(string) }
variable "subnets" { type = map(object({ cidrblock = string })) }
variable "public_ip_name" { type = string }
variable "nsg_rules" { type = list(object({ priority = number, destination_port_range = string })) }
