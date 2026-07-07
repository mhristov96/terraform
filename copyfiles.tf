resource "null_resource" "addfiles" {
  provisioner "file" {
    source = "default.html"
    destination = "/home/miro0o/default.html"

    connection {
      type        = "ssh"
      host        = azurerm_public_ip.web_pip01.ip_address
      user        = local.admin_username
      password    = azurerm_key_vault_secret.appsecret.value
    }
  }

  provisioner "remote-exec" {
    inline = [
      "sudo mv /home/miro0o/default.html /var/www/html/default.html",
    ]

    connection {
      type        = "ssh"
      host        = azurerm_public_ip.web_pip01.ip_address
      user        = local.admin_username
      password    = azurerm_key_vault_secret.appsecret.value
    }
  }
  depends_on = [azurerm_network_security_group.app_nsg]
}