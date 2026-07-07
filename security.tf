data "azurerm_key_vault" "miro070896" {
  name                = "miro070896"
  resource_group_name = "secret"
}

resource "azurerm_key_vault_secret" "appsecret" {
  name         = "appsecret"
    value        = "Password123!"
  key_vault_id = data.azurerm_key_vault.miro070896.id
}


