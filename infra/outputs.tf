output "grupo_recursos" {
  description = "Grupo de recursos de la aplicacion."
  value       = azurerm_resource_group.principal.name
}

output "region" {
  description = "Region de despliegue."
  value       = azurerm_resource_group.principal.location
}

output "vnet" {
  value = module.red.vnet_nombre
}

output "nsg_publica" {
  value = module.red.nsg_publica_nombre
}

output "postgres_fqdn" {
  value = module.persistencia.servidor_fqdn
}

output "postgres_db" {
  value = module.persistencia.db_nombre
}

output "vm_ip_publica" {
  value = module.computo.ip_publica
}

output "ssh" {
  value = "ssh -i ~/.ssh/clouddata_azure ${module.computo.usuario_admin}@${module.computo.ip_publica}"
}

output "url_reportes" {
  value = "http://${module.computo.ip_publica}:8001/kpi/ventas"
}

output "url_carga" {
  value = "http://${module.computo.ip_publica}:8000/docs"
}

output "url_publica" {
  description = "Enlace en vivo."
  value       = "http://${module.computo.fqdn}:8001/docs"
}

output "url_health" {
  value = "http://${module.computo.fqdn}:8001/health"
}