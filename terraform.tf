terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "=4.73.0"
    }
  }
}
provider "azurerm" {
  features {}
  client_id     = "ec71be07-7744-4871-9e0c-46262a5e2163"
  client_secret = "qEM8Q~Qbn5CFWmTgn1zK4dAdhzc_uM65doz63biT"
  tenant_id     = "23f47d2b-aad1-4693-bf0b-9fea37a2d833"

  subscription_id = "38dbea5b-ca42-4afd-b8ef-eb33177c3a1e"
}