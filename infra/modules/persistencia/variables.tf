variable "nombre_base" {
  type = string
}

variable "sufijo_unico" {
  description = "Sufijo para que el nombre del servidor sea unico en todo Azure."
  type        = string
}

variable "region" {
  type = string
}

variable "grupo_recursos" {
  type = string
}

variable "etiquetas" {
  type = map(string)
}

variable "vnet_id" {
  description = "Red virtual donde se enlaza la zona DNS privada."
  type        = string
}

variable "subred_privada_id" {
  description = "Subred delegada donde vive el servidor."
  type        = string
}

variable "db_admin_usuario" {
  type = string
}

variable "db_admin_password" {
  type      = string
  sensitive = true
}

variable "db_nombre" {
  type    = string
  default = "clouddata"
}