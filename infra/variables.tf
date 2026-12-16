variable "region" {
  description = "Region de Azure donde se crean los recursos esta es la permitida en Azure for Students y dentro de la UE."
  type        = string
  default     = "denmarkeast"

  #RGPD: solo se permiten regiones de la Union Europea
  validation {
    condition = contains([
      "denmarkeast", "westeurope", "northeurope", "swedencentral", "francecentral",
      "germanywestcentral", "italynorth", "spaincentral", "polandcentral", "austriaeast"
    ], var.region)
    error_message = "RGPD: la region debe estar en la Union Europea."
  }
}

#nombre del grupo de recursos
variable "proyecto" {
  description = "Prefijo para nombrar los recursos."
  type        = string
  default     = "clouddata"
}

#entorno de desarrollo nombre dev del grupo
variable "entorno" {
  description = "Entorno de despliegue."
  type        = string
  default     = "dev"
}

variable "etiquetas" {
  description = "Etiquetas comunes para todos los recursos."
  type        = map(string)
  default = {
    proyecto   = "CloudData"
    hito       = "3"
    gestionado = "terraform"
  }
}

variable "ip_permitida" {
  description = "IP publica del administrador en formato cidr en este caso mi ip."
  type        = string
}

variable "sufijo_unico" {
  description = "Sufijo para nombres unicos en Azure"
  type        = string
}

variable "db_admin_usuario" {
  type    = string
  default = "clouddataadmin"
}

variable "db_admin_password" {
  description = "Contrasena del administrador de PostgreSQL"
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.db_admin_password) >= 12
    error_message = "al menos 12 caracteres."
  }
}

#Contenido de la clave publica SSH (ssh-ed25519 AAAA...). En CI llega desde GitHub Secrets.
variable "ssh_clave_publica" {
  description = "Contenido de la clave publica SSH para entrar a la VM."
  type        = string
}