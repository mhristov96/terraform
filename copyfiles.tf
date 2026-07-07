resource "null_resource" "addfiles" {
  provisioner "file" {
    source      = "default.html"
    destination = "/home/miro0o/default.html"

    connection {
      type     = "ssh"
      host     = module.network.public_ip_address
      user     = local.admin_username
      password = module.security.secret_value
    }
  }

  provisioner "remote-exec" {
    inline = [
      "sudo -n mkdir -p /var/www/html && sudo -n mv /home/miro0o/default.html /var/www/html/default.html",
    ]

    connection {
      type     = "ssh"
      host     = module.network.public_ip_address
      user     = local.admin_username
      password = module.security.secret_value
    }
  }

  depends_on = [module.compute, module.network, module.security]
}