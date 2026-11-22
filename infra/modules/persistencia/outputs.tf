output "servidor_fqdn" {
  description = "Nombre completo del servidor."
  value       = azurerm_postgresql_flexible_server.principal.fqdn
}

output "servidor_nombre" {
  value = azurerm_postgresql_flexible_server.principal.name
}

output "db_nombre" {
  value = azurerm_postgresql_flexible_server_database.app.name
}

output "db_admin_usuario" {
  value = azurerm_postgresql_flexible_server.principal.administrator_login
}