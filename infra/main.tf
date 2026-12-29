locals {
  nombre_base = "${var.proyecto}-${var.entorno}"

  #Cadena de conexion para los microservicios
  database_url = "postgresql://${var.db_admin_usuario}:${var.db_admin_password}@${module.persistencia.servidor_fqdn}:5432/${module.persistencia.db_nombre}?sslmode=require"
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

#capa de computo
module "computo" {
  source = "./modules/computo"

  nombre_base       = local.nombre_base
  region            = var.region
  grupo_recursos    = azurerm_resource_group.principal.name
  etiquetas         = var.etiquetas
  subred_publica_id = module.red.subred_publica_id
  ssh_clave_publica = var.ssh_clave_publica
  #ssh_clave_publica = file(pathexpand(var.ssh_clave_publica_ruta))
  database_url = local.database_url
  etiqueta_dns = "${var.proyecto}-${var.sufijo_unico}"
}