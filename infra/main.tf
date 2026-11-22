locals {
  nombre_base = "${var.proyecto}-${var.entorno}"
}

#Grupo de recursos de la aplicacion.
resource "azurerm_resource_group" "principal" {
  name     = "rg-${local.nombre_base}"
  location = var.region
  tags     = var.etiquetas
}

#AGRESO LA CAPA DE RED AL MODULO MAIN 
module "red" {
  source = "./modules/red"

  nombre_base    = local.nombre_base
  region         = var.region
  grupo_recursos = azurerm_resource_group.principal.name
  etiquetas      = var.etiquetas
  ip_permitida   = var.ip_permitida
}

#CAPA DE PERSISTENCIA
module "persistencia" {
  source = "./modules/persistencia"

  nombre_base       = local.nombre_base
  sufijo_unico      = var.sufijo_unico
  region            = var.region
  grupo_recursos    = azurerm_resource_group.principal.name
  etiquetas         = var.etiquetas
  vnet_id           = module.red.vnet_id
  subred_privada_id = module.red.subred_privada_id
  db_admin_usuario  = var.db_admin_usuario
  db_admin_password = var.db_admin_password
}