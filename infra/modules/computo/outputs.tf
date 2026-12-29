output "ip_publica" {
  value = azurerm_public_ip.app.ip_address
}

output "vm_nombre" {
  value = azurerm_linux_virtual_machine.app.name
}

output "usuario_admin" {
  value = var.usuario_admin
}

#FQDN significa nombre de dominio completo
output "fqdn" {
  value = azurerm_public_ip.app.fqdn
}