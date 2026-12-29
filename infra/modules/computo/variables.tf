variable "nombre_base" {
  type = string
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

variable "subred_publica_id" {
  description = "Subred donde se conecta la VM."
  type        = string
}

variable "tamano_vm" {
  description = "Tamano de la VM "
  type        = string
  default     = "Standard_B2ats_v2"
}

variable "usuario_admin" {
  type    = string
  default = "azureuser"
}

variable "ssh_clave_publica" {
  description = "Contenido de la clave publica SSH."
  type        = string
}

variable "database_url" {
  description = "Cadena de conexion a PostgreSQL para los microservicios."
  type        = string
  sensitive   = true
}

variable "imagen_tag" {
  description = "Version de las imagenes publicadas en GHCR."
  type        = string
  default     = "0.2.0"
}

variable "etiqueta_dns" {
  description = "Etiqueta DNS de la IP publica."
  type        = string
}