## 10. Hito 3 · Infraestructura como codigo con Terraform y patron Reconciler

![Arquitectura del Hito 3](Doc/hito3/arquitectura_hito3.png)

### 10.1 Decisiones

| Decision | Valor | Motivo |
| --- | --- | --- |
| Proveedor | Microsoft Azure (Azure for Students) | Credito de estudiante y capa gratuita de 12 meses |
| Region | `denmarkeast` | Permitida por la politica de la suscripcion, con cuota para VM y PostgreSQL, y dentro de la UE (RGPD) |
| Autenticacion | Service Principal `cc-terraform` con rol *Contributor* solo en la suscripcion | La universidad bloquea el inicio de sesion personal de Azure CLI desde el equipo local; ademas es la identidad que usara la CI/CD |
| Computo | VM `Standard_B2ats_v2` (Ubuntu 24.04) con Docker | 750 h/mes gratuitas; ejecuta las imagenes publicadas en GHCR en el Hito 2 |
| Persistencia | Azure Database for PostgreSQL Flexible `B_Standard_B1ms` | Base de datos gestionada (PaaS), 750 h/mes gratuitas, 32 GB |

### 10.2 Estructura del codigo

```
infra/
├── bootstrap/CC-TT-backend.sh   # crea una sola vez el backend remoto del estado
├── providers.tf                 # version de Terraform, provider azurerm y backend remoto
├── variables.tf                 # variables declaradas (region, nombres, IP permitida, secretos)
├── main.tf                      # grupo de recursos y llamada a los 3 modulos
├── outputs.tf                   # IP publica, URLs, FQDN de la base de datos
├── terraform.tfvars.example     # plantilla de valores (sin secretos)
└── modules/
    ├── red/                     # VNet, subred publica y privada, NSG y tabla de rutas
    ├── persistencia/            # PostgreSQL Flexible privado, zona DNS privada y base de datos
    └── computo/                 # IP publica, NIC y VM con cloud-init (Docker + microservicios)
```

| Capa | Modulo | Recursos |
| --- | --- | --- |
| Red | `modules/red` | `azurerm_virtual_network`, 2 `azurerm_subnet` (publica y privada delegada a PostgreSQL), 2 `azurerm_network_security_group`, `azurerm_route_table` y 3 asociaciones |
| Persistencia | `modules/persistencia` | `azurerm_private_dns_zone`, enlace con la VNet, `azurerm_postgresql_flexible_server` (sin acceso publico) y `azurerm_postgresql_flexible_server_database` |
| Computo | `modules/computo` | `azurerm_public_ip`, `azurerm_network_interface` y `azurerm_linux_virtual_machine` |

Total: 17 recursos, incluido el grupo de recursos `rg-clouddata-dev`.

### 10.3 Seguridad y minimo privilegio

| Elemento | Regla |
| --- | --- |
| NSG de la subred publica | Solo la IP del administrador (`/32`) puede entrar al puerto 22 (SSH) y a los puertos 8000 y 8001 (API). El resto de internet lo bloquea la regla por defecto `DenyAllInBound` |
| NSG de la subred privada | Solo el puerto 5432 desde la subred publica. El resto de la VNet se deniega con la regla `denegar-resto-de-la-vnet` (prioridad 4000) |
| PostgreSQL | `public_network_access_enabled = false`: solo tiene IP privada en la subred delegada; conexion con `sslmode=require` |
| VM | Acceso unicamente con clave SSH (`disable_password_authentication = true`) |
| Tabla de rutas | Ruta explicita `0.0.0.0/0 -> Internet` asociada a la subred publica |

### 10.4 Estado remoto y secretos

- **Backend remoto:** el estado se guarda en Azure Storage (`H3-CC-TT-terraform` / `cloudterraformandrespi` / contenedor `tfstate` / `clouddata.tfstate`), creado por `infra/bootstrap/CC-TT-backend.sh`. La cuenta es privada, solo HTTPS con TLS 1.2 y tiene versionado activado.
- **Bloqueo:** Azure pone un *lease* sobre el archivo de estado mientras Terraform trabaja (`Acquiring state lock` / `Releasing state lock`), evitando ejecuciones simultaneas y la corrupcion del estado.
- **Credenciales de Azure:** variables de entorno `ARM_CLIENT_ID`, `ARM_CLIENT_SECRET`, `ARM_TENANT_ID` y `ARM_SUBSCRIPTION_ID` en un archivo fuera del repositorio. No hay credenciales en ningun `.tf`.
- **Secretos de la aplicacion:** la contrasena de PostgreSQL es una variable `sensitive` sin valor por defecto; su valor solo esta en `terraform.tfvars`, excluido por `.gitignore` (`*.tfvars`, `*.tfstate`, `.terraform/`). En el repositorio solo esta `terraform.tfvars.example`.

### 10.5 Ejecucion

```bash
# Una sola vez: backend remoto
bash infra/bootstrap/CC-TT-backend.sh <nombre-storage-account>

# Cada sesion
source ~/.clouddata-azure.env          
cd infra
cp terraform.tfvars.example terraform.tfvars   
terraform init
terraform plan
terraform apply
terraform output url_reportes          
```

Tras el `apply`, cloud-init instala Docker en la VM y arranca los dos microservicios con las imagenes `ghcr.io/andrespitia/clouddata-*:0.2.0`, conectados a PostgreSQL gestionado. `/kpi/ventas` devuelve las 9 ventas de ejemplo (1.762.000).

![Aplicacion en Azure](Doc/hito3/app_azure.png)

### 10.6 Experimento del patron Reconciler

Recurso elegido: la regla `permitir-ssh-admin` del NSG `nsg-clouddata-dev-publica`. El drift simula un error de seguridad habitual: abrir SSH a todo internet.

**1. Estado deseado.** Tras `terraform apply`, `terraform plan` confirma que el codigo y la nube coinciden.

```
No changes. Your infrastructure matches the configuration.
```

![Fase 1](Doc/hito3/fase1_portal_nsg.png)

**2. Induccion de drift.** En el portal se cambia el origen de la regla `permitir-ssh-admin` de la IP del administrador a `Any`.


**3. Observacion.** `terraform plan -detailed-exitcode` detecta la diferencia exacta entre el estado deseado y el real, y devuelve el codigo de salida `2`.

```
  # module.red.azurerm_network_security_group.publica will be updated in-place
  ~ resource "azurerm_network_security_group" "publica" {
      ~ security_rule = [
          - {
              - name                  = "permitir-ssh-admin"
              - source_address_prefix = "*"
            },
          + {
              + name                  = "permitir-ssh-admin"
              + source_address_prefix = "X.X.X.X/32"
            },
        ]
    }

Plan: 0 to add, 1 to change, 0 to destroy.
```

![Fase 3](Doc/hito3/fase3_plan.png) 

**4. Reconciliacion.** `terraform apply` devuelve la regla a la IP del administrador; un nuevo `plan` vuelve a indicar `No changes` (codigo de salida `0`).

```
Apply complete! Resources: 0 added, 1 changed, 0 destroyed.
```

![Fase 4](Doc/hito3/fase4_portal.png)


**Hallazgo adicional: drift introducido por el proveedor.** Al crear PostgreSQL Flexible, Azure anadio automaticamente el *service endpoint* `Microsoft.Storage` a la subred delegada. El siguiente `terraform plan` lo detecto como diferencia e intento revertirlo. Como el cambio era legitimo (PostgreSQL lo usa para sus copias de seguridad), se incorporo al codigo (`service_endpoints = ["Microsoft.Storage"]`). El drift admite dos respuestas: revertir la nube cuando el cambio no esta autorizado, o actualizar el codigo cuando el cambio es correcto.

### 10.7 Verificacion de apagado

```bash
terraform destroy
terraform state list                       
az group exists --name rg-clouddata-dev    
```

```
Destroy complete! Resources: 17 destroyed.
```

![Verificacion de apagado](Doc/hito3/destroy_verificacion.png)
