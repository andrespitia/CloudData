#resuelve el nombre del servidor dentro de la VNet
resource "azurerm_private_dns_zone" "postgres" {
  name                = "${var.nombre_base}.private.postgres.database.azure.com"
  resource_group_name = var.grupo_recursos
  tags                = var.etiquetas
}

#enlace de la zona DNS con la VNet
resource "azurerm_private_dns_zone_virtual_network_link" "postgres" {
  name                  = "enlace-${var.nombre_base}"
  private_dns_zone_name = azurerm_private_dns_zone.postgres.name
  virtual_network_id    = var.vnet_id
  resource_group_name   = var.grupo_recursos
  tags                  = var.etiquetas
}

#servidor PostgreSQL gestionado PaaS
resource "azurerm_postgresql_flexible_server" "principal" {
  name                = "psql-${var.nombre_base}-${var.sufijo_unico}"
  resource_group_name = var.grupo_recursos
  location            = var.region
  version             = "16"


  sku_name   = "B_Standard_B1ms"
  storage_mb = 32768

  #subred delegada y sin acceso publico
  delegated_subnet_id           = var.subred_privada_id
  private_dns_zone_id           = azurerm_private_dns_zone.postgres.id
  public_network_access_enabled = false

  administrator_login    = var.db_admin_usuario
  administrator_password = var.db_admin_password

  backup_retention_days = 7
  tags                  = var.etiquetas
  #las copias de seguridad se quedan en la misma region
  geo_redundant_backup_enabled = false

  depends_on = [azurerm_private_dns_zone_virtual_network_link.postgres]

  lifecycle {

    ignore_changes = [zone]
  }
}


resource "azurerm_postgresql_flexible_server_database" "app" {
  name      = var.db_nombre
  server_id = azurerm_postgresql_flexible_server.principal.id
  charset   = "UTF8"
  collation = "en_US.utf8"
}