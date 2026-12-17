#####################
# CloudData
#####################

Plataforma que permite a una empresa centralizar información procedente de distintas fuentes, procesarla automáticamente, almacenarla y consultar indicadores de negocio desde Power BI.

CloudData integra datos de varias fuentes en Microsoft Azure, los procesa con dos micro servicios, los guarda en una capa de persistencia y los publica en Power BI. Este repositorio contiene la primera fase del proyecto: diseño de la arquitectura, justificación teórica según el NIST y entorno de gestión en GitHub.

--------------------------------------------------------------------
 Autor  Andres Leonardo Espitia Ramírez 
 Asignatura  Cloud Computing 
 Fase actual  Hito 1 – Diseño y gestión 
 Nube  Microsoft Azure (cuenta Azure for Students) 
--------------------------------------------------------------------
## Contenido

1. Bases del proyecto(#1-bases-del-proyecto)
2. Descripción del dominio(#2-descripción-del-dominio)
3. Justificación NIST SP 800-145(#3-justificación-nist-sp-800-145)
4. Mapeo de actores NIST SP 500-292(#4-mapeo-de-actores-nist-sp-500-292)
5. Diagrama de arquitectura(#5-diagrama-de-arquitectura)
6. Especificación de la API REST(#6-especificación-de-la-api-rest)
7. Entorno de ingeniería de software en GitHub(#7-entorno-de-ingeniería-de-software-en-github)
8. Estructura del repositorio(#8-estructura-del-repositorio)
9. Ejecución local(#9-ejecución-local)
10. Hito 3 - Infraestructura como codigo con Terraform y patron Reconciler (AZURE)
11. Hito 4 · Despliegue continuo, auditoria de drift, secretos, IAM y RGPD
   
--------------------------------------------------------------------
## 1. Bases del proyecto
--------------------------------------------------------------------
Nombre: CloudData – Plataforma de integración y análisis de datos en Azure.

Objetivo general: diseñar una plataforma en la nube de Microsoft Azure que integre datos de varias fuentes, los procese mediante dos microservicios desacoplados y los presente en Power BI para apoyar decisiones de ventas e inventario.

Objetivos específicos:

1. Definir una problemática de negocio real que justifique la adopción de la nube.
2. Diseñar una arquitectura desacoplada con dos microservicios y una capa de persistencia.
3. Configurar el entorno de gestión de ingeniería de software en GitHub.
4. Fundamentar el sistema según la definición de computación en la nube del NIST SP 800-145 y la arquitectura de referencia del NIST SP 500-292.

Alcance: el proyecto soluciona una problemática de carga y consolidación de datos mediante servicios en la nube y dos microservicios que procesan los datos para que luego los resultados se consulten como indicadores de negocio. Se prioriza una solución funcional, económica y fácil de mantener.

Tecnologías:

 Capa  Tecnología 

 Fuentes  Archivos CSV, Excel o XML; base Azure SQL de ventas 
 Ingesta  Endpoint `POST /upload` del Microservicio 1 
 Microservicio 1  Carga y limpieza – Python + pandas + FastAPI 
 Microservicio 2  Reportes (KPI) – Python + FastAPI 
 Almacenamiento de archivos  Azure Blob Storage (`raw/`, `processed/`) 
 Datos consolidados  Azure SQL Database 
 Ejecución  Azure Container Apps 
 Visualización  Power BI 
 Gestión del proyecto  GitHub (repositorio, Issues, Projects y Actions) 

--------------------------------------------------------------------
## 2. Descripción del dominio
--------------------------------------------------------------------
### 2.1 Problemática de negocio

La empresa es una cadena de tiendas de tecnología que tarda entre 2 y 3 días en obtener un reporte consolidado de ventas e inventario, lo que retrasa la reposición de productos.

Situación actual:

- Las ventas se registran en un ERP sobre Oracle y el inventario en SQL Server on-premises.
- Los proveedores envían catálogos y despachos en CSV y Excel por correo.
- La tienda online entrega los pedidos mediante una API REST.
- Los reportes se consolidan a mano en Excel cada semana, con registros duplicados y errores de digitación.
- El servidor local se satura en los cierres de mes.

Consecuencias: decisiones tomadas con datos desactualizados, quiebres de stock en productos de alta rotación y horas de trabajo manual en tareas repetitivas.

### 2.2 Solución: una aplicación nativa de la nube

CloudData reemplaza el proceso manual por un flujo automático:

1. Cada tienda o área sube su archivo de ventas al Microservicio 1.
2. El Microservicio 1 – Carga y limpieza valida, normaliza y elimina duplicados, y guarda los datos en la capa de persistencia.
3. El Microservicio 2 – Reportes calcula indicadores de ventas e inventario.
4. Power BI muestra los indicadores a la gerencia desde la web o el celular.

En este proyecto, las fuentes de la empresa (Oracle, SQL Server, archivos de proveedores y la API de la tienda online) se simulan con archivos CSV, Excel o XML y una base Azure SQL de ventas.

Indicadores de éxito esperados: reporte disponible pocas horas después de cada carga, 0 registros duplicados en la capa consolidada y un tablero único de ventas e inventario.

### 2.3 Por qué no es un sistema CRUD

Un sistema CRUD solo crea, lee, actualiza y borra registros tal como llegan. CloudData transforma los datos con reglas de negocio y genera indicadores a partir de ellos.

### 2.4 Casos de uso principales

 ID  Caso de uso  Actor  Microservicio 
 
 CU-01  Subir el archivo de ventas  Encargado de tienda  Carga y limpieza 
 CU-02  Consultar el informe de calidad de una carga  Encargado de tienda  Carga y limpieza 
 CU-03  Consultar el resumen de ventas de la cadena  Gerente comercial  Reportes 
 CU-04  Comparar las ventas entre tiendas  Gerente comercial  Reportes 
 CU-05  Identificar los productos más vendidos  Jefe de compras  Reportes 
 CU-06  Detectar productos con inventario bajo  Jefe de compras  Reportes 
 CU-07  Visualizar los indicadores en un tablero  Gerencia  Power BI (consume Reportes) 

### 2.5 Justificación del uso de la nube

 Necesidad del negocio  
  
 Unificar archivos y bases de datos heterogéneos  El Microservicio 1 recibe CSV, Excel o XML y los lleva a un formato común en Azure SQL 
 Datos confiables  
 El Microservicio 1 valida, normaliza y elimina duplicados antes de consolidar. Información disponible para la gerencia  
 El Microservicio 2 calcula indicadores y Power BI los muestra en tableros web 
 Crecer sin rehacer el sistema  La arquitectura por microservicios permite sumar fuentes y servicios 
 
--------------------------------------------------------------------
## 3. Justificación NIST SP 800-145
--------------------------------------------------------------------

El NIST SP 800-145 define la computación en la nube como un modelo que permite acceso ubicuo, conveniente y bajo demanda, a través de la red, a un conjunto compartido de recursos configurables que se aprovisionan y liberan rápidamente con un mínimo esfuerzo de gestión. La definición se compone de 5 características esenciales, 3 modelos de servicio y 4 modelos de despliegue.

CloudData cumple las cinco características esenciales, usa los modelos PaaS y SaaS y se despliega en nube pública.

### 3.1 Las 5 características esenciales

 Característica	Aplicación en CloudData
**Autoservicio bajo demanda** -->	El equipo crea Blob Storage, Azure SQL y Container Apps desde el portal o Azure CLI, sin intervención del proveedor.
**Amplio acceso a la red** -->	Las APIs de los microservicios y los tableros de Power BI se consumen por HTTPS desde navegador.
**Agrupación de recursos** -->	Azure atiende a muchos clientes sobre la misma infraestructura (multi-tenant); ambos microservicios comparten un mismo entorno de Container Apps.
**Elasticidad rápida** -->	Cada microservicio escala de 0 a 3 réplicas según la carga; Azure SQL serverless ajusta su capacidad y se pausa sin uso.
**Servicio medido** -->	El consumo se mide y factura por uso; Azure Monitor y Cost Management muestran métricas y costos, como tambien con la implementacion de alertas de consumo mediante el panel de alertas.


### 3.2 Modelos de servicio

 IaaS  No se usa 
 PaaS  Azure Blob Storage, Azure SQL Database, Azure Container Apps 
 SaaS  Power BI, GitHub 

### 3.3 Modelo de despliegue

Nube pública: todos los servicios corren en Microsoft Azure; las demás fuentes se simulan con archivos. Si en el futuro se conectaran directamente las bases Oracle y SQL Server de la empresa, el modelo podria pasar a ser nube híbrida.

### 3.4 Responsabilidad compartida

En PaaS, Microsoft administra el hardware, la red, el sistema operativo y los parches. El equipo de desarrollo es responsable del código de los microservicios, los datos, la configuración de accesos y la protección de credenciales y tokens.


## 4. Mapeo de actores NIST SP 500-292

La arquitectura de referencia NIST SP 500-292 define cinco actores que participan en todo sistema en la nube. En CloudData se identifican así:

| Actor NIST | Quién cumple el rol | Responsabilidades en el proyecto | Impacto económico |

| **Consumidor** (*Cloud Consumer*) | La cadena de tiendas de tecnología: encargados de tienda, gerencia y jefe de compras | Usa la aplicación, carga los datos y consume los reportes | Paga solo por uso (gasto operativo, OpEx). Elimina la compra de servidores (gasto de capital, CapEx) y reduce horas de trabajo manual. |
| **Proveedor** (*Cloud Provider*) | Microsoft Azure | Opera los centros de datos, Container Apps, Azure SQL y Blob Storage; garantiza disponibilidad y seguridad física | Recupera su inversión por economías de escala al compartir infraestructura entre millones de clientes; ofrece cuotas gratuitas que reducen el costo de entrada. |
| **Intermediario** (*Cloud Broker*) | El equipo de desarrollo de CloudData | Agrega e integra varios servicios de Azure y Power BI en una sola solución para el consumidor | Le ahorra a la empresa el costo de integrar los servicios por su cuenta. |
| **Auditor** (*Cloud Auditor*) | Auditores independientes que certifican a Azure (ISO/IEC 27001, SOC 1/2/3), con informes publicados en el Microsoft Service Trust Portal | Evalúan de forma independiente la seguridad, privacidad y rendimiento del proveedor | La empresa no paga auditorías propias de infraestructura: hereda las certificaciones del proveedor. |
| **Operador** (*Cloud Carrier*) | Los proveedores de internet de las tiendas y la red global de Microsoft | Transportan los datos entre tiendas, Azure y los usuarios de Power BI | Costo de conectividad que la empresa ya paga. La entrada de datos a Azure es gratuita y los primeros 100 GB mensuales de salida no se cobran. |

### 4.1 Análisis del impacto económico

| Concepto | Servidor propio | CloudData en la nube |

| Inversión inicial | Compra de servidor, licencias y espacio físico (CapEx) | Ninguna; la infraestructura se crea bajo demanda |
| Costo mensual | Fijo, aunque el servidor esté ocioso | Variable y proporcional al uso; cómputo en cero sin peticiones |
| Picos de fin de mes | Se compra capacidad para el peor caso y se desperdicia el resto del mes | La elasticidad agrega réplicas solo durante el pico |
| Mantenimiento | Personal propio para parches, respaldos y hardware | Incluido en el servicio PaaS |
| Riesgo financiero | Alto: el hardware se deprecia aunque el proyecto cambie | Bajo: al eliminar el grupo de recursos, el gasto se detiene |

| Servicio | Base del cobro | Costo mensual estimado |
| --- | --- | --- |
| Azure Container Apps | Concesión gratuita mensual: 180.000 vCPU-segundos, 360.000 GiB-segundos y 2 millones de peticiones | 0 USD dentro de la concesión |
| Azure SQL Database | Oferta gratuita: 100.000 vCore-segundos y 32 GB por base de datos al mes, o serverless con autopausa | 0 USD con la oferta gratuita; pocos USD en serverless |
| Azure Blob Storage | Por GB almacenado y operación | Menos de 1 USD para pocos GB |
| Power BI Desktop y GitHub | Gratuitos para este uso | 0 USD |

El proyecto se ejecutara dentro del crédito de Azure for Students (100 USD), con un presupuesto de 20 USD y alerta al 80 % en Cost Management.
--------------------------------------------------------------------
## 5. Diagrama de arquitectura
--------------------------------------------------------------------

El sistema tiene dos microservicios en Python con responsabilidades separadas. No se llaman entre sí: se comunican a través de la capa de persistencia (Blob Storage y Azure SQL).

### 5.1 Componentes y protocolos

![Estructura del repositorio](<Doc/AC.png>)

### 5.2 Vista general

![Arquitectura](Doc/Arquitectura.png)

### 5.3 Flujo de datos

1. El usuario sube un archivo CSV, Excel o XML al endpoint `POST /upload` del Microservicio 1; la base Azure SQL de ventas se lee directamente.
2. El Microservicio 1 guarda el archivo original en `raw/` de Blob Storage.
3. Lo valida, normaliza y elimina duplicados con pandas; guarda el resultado en `processed/` y lo carga en Azure SQL.
4. El Microservicio 2 consulta Azure SQL y expone indicadores por API REST.
5. Power BI lee Azure SQL (DirectQuery) y, opcionalmente, los indicadores de la API.

### 5.4 Los dos microservicios

 **Microservicio 1: Carga y limpieza**

 Recibir archivos, validar, normalizar y eliminar duplicados 
 Python + FastAPI + pandas 
 Archivos CSV, Excel o XML; base Azure SQL de ventas 
 `raw/` y `processed/` en Blob Storage; tablas en Azure SQL 
 `POST /upload`, `GET /health` 
 Container App propia, de 0 a 3 réplicas 

 **Microservicio 2: Reportes (KPI)**
 Calcular indicadores de ventas e inventario
 Python + FastAPI
 Tablas consolidadas en Azure SQL 
 API REST para reportes
 `GET /kpi/ventas`, `GET /kpi/top-productos`, `GET /health`
 Container App propia, de 0 a 3 réplicas
 

### 5.5 Capa de persistencia

| Componente | Qué guarda | Para qué |
| --- | --- | --- |
| Azure Blob Storage | `raw/`: archivo original tal como llegó. `processed/`: archivo depurado | Trazabilidad: cualquier dato del reporte se puede rastrear hasta su archivo de origen |
| Azure SQL Database | Ventas e inventario consolidados | Consultas rápidas y consistentes del Microservicio 2 y de Power BI |


### 5.6 Protocolos de comunicación

| Origen → Destino | Protocolo | Formato |

| Usuario → Microservicio 1 | HTTPS (TLS) | `multipart/form-data` → respuesta JSON |
| Microservicio 1 → Blob Storage | HTTPS, API REST de Blob mediante el SDK de Azure | Archivo |
| Microservicio 1 → Azure SQL | TDS (protocolo de SQL Server), cifrado, puerto 1433 | Filas SQL |
| Microservicio 2 → Azure SQL | TDS cifrado, puerto 1433, solo lectura | Consultas SQL |
| Power BI → Microservicio 2 | HTTPS (TLS) | JSON |
| Power BI → Azure SQL | TDS (DirectQuery), solo lectura | Consultas SQL |

### 5.7 Por qué la arquitectura es desacoplada

- Sin llamadas directas entre microservicios: el Microservicio 1 escribe en la capa de persistencia y el Microservicio 2 solo lee de ella.
- Despliegue independiente: cada uno tiene su propio código, imagen Docker, workflow de GitHub Actions y Container App.
- Escalado independiente: el de carga crece en los cierres de mes y el de reportes cuando la gerencia consulta.
- Tolerancia a fallos: si el Microservicio 1 falla, los reportes siguen disponibles con los datos ya consolidados.
  
----------------------------------------------------------
## 6. Especificación de la API REST
----------------------------------------------------------

Por ahora la aplicación se ejecuta **en local**: cada microservicio corre en el computador del desarrollador con FastAPI y uvicorn, y el código se gestiona en GitHub. El despliegue en Azure queda como etapa posterior; los endpoints no cambian al pasar a la nube, solo cambia la URL base.

### 6.1 Entorno de ejecución local

| Microservicio | Carpeta | Comando para iniciarlo | URL base local | Documentación interactiva |
| --- | --- | --- | --- | --- |
| Carga y limpieza | `services/carga-limpieza` | `uvicorn app.main:app --reload --port 8000` | `http://localhost:8000` | `http://localhost:8000/docs` |
| Reportes | `services/reportes` | `uvicorn app.main:app --reload --port 8001` | `http://localhost:8001` | `http://localhost:8001/docs` |

Cada servicio usa un **puerto distinto** porque son procesos independientes, igual que serían dos contenedores separados en la nube.

**Persistencia:** los dos microservicios comparten la carpeta de datos (`DATA_DIR`). El Microservicio 1 guarda el archivo original en `raw/`, el depurado en `processed/` y las ventas en la base SQLite `clouddata.db`; el Microservicio 2 lee esa misma base en modo solo lectura. Con Docker Compose la carpeta es el volumen `datos`; sin Docker es la carpeta `data/` en la raíz del repositorio.

### 6.2 Convenciones

- **Formato:** JSON en UTF-8. Fechas en ISO 8601 (`AAAA-MM-DD`). Montos en pesos, sin separadores de miles.
- **Errores:** código HTTP adecuado y cuerpo `{"detail": "mensaje"}`.
- **Documentación interactiva:** FastAPI genera la especificación OpenAPI en `/docs`, donde cada endpoint se puede probar desde el navegador con **Try it out → Execute**.

### 6.3 Resumen de endpoints

| Servicio | Verbo | Ruta | Descripción | Respuesta | Estado |
| --- | --- | --- | --- | --- | --- |
| Carga y limpieza (`:8000`) | `POST` | `/upload` | Sube y procesa un archivo de ventas | `201 Created` | Implementado |
| Carga y limpieza (`:8000`) | `GET` | `/cargas/{id_carga}` | Informe de calidad de una carga | `200 OK` | Implementado |
| Carga y limpieza (`:8000`) | `GET` | `/health` | Estado del servicio | `200 OK` | Implementado |
| Reportes (`:8001`) | `GET` | `/kpi/ventas` | Ventas totales, número de ventas y ticket promedio | `200 OK` | Implementado |
| Reportes (`:8001`) | `GET` | `/kpi/ventas-por-tienda` | Total vendido por tienda, de mayor a menor | `200 OK` | Implementado |
| Reportes (`:8001`) | `GET` | `/kpi/top-productos?limite=5` | Productos más vendidos por unidades | `200 OK` | Implementado |
| Reportes (`:8001`) | `GET` | `/kpi/ventas-por-dia?desde=&hasta=` | Tendencia diaria de ventas | `200 OK` | Implementado |
| Reportes (`:8001`) | `GET` | `/kpi/inventario-bajo-stock?minimo=10` | Productos con inventario bajo | `200 OK` | Planificado |
| Reportes (`:8001`) | `GET` | `/health` | Estado del servicio | `200 OK` | Implementado |

### 6.4 Microservicio 1 – Carga y limpieza

#### `POST /upload`

Sube un archivo de ventas (CSV, XLSX o XML) y aplica las reglas de calidad. Columnas obligatorias: `id_venta`, `fecha`, `tienda`, `producto`, `cantidad`, `precio`.

**Petición** (`multipart/form-data`), desde la raíz del repositorio:

```bash
curl -X POST "http://localhost:8000/upload" \
     -F "archivo=@data-samples/ventas.csv"
```

**Respuesta `201 Created`:**

```json
{
  "id_carga": "c-20261020205350-a763a1",
  "archivo": "ventas.csv",
  "estado": "procesado",
  "recibidas": 7,
  "cargadas": 4,
  "descartadas": {
    "sin_id": 1,
    "cantidad_invalida": 1,
    "fecha_invalida": 0,
    "duplicadas": 1,
    "ya_registradas": 0
  }
}
```

**Errores:**

| Código | Causa | Cuerpo |
| --- | --- | --- |
| `415` | Formato no soportado | `{"detail": "Formato no soportado. Use CSV, XLSX o XML."}` |
| `422` | Faltan columnas obligatorias | `{"detail": "Faltan columnas obligatorias: ['precio']"}` |


```markdown
`ya_registradas` cuenta las ventas que ya estaban en la base por una carga anterior: no se vuelven a insertar.

#### `GET /cargas/{id_carga}`

Devuelve el informe de calidad de una carga anterior, con la misma estructura de la respuesta de `POST /upload`.

    curl http://localhost:8000/cargas/c-20261020205350-a763a1

| Código | Causa | Cuerpo |
| --- | --- | --- |
| `404` | La carga no existe | `{"detail": "La carga no existe."}` |
```

#### `GET /health`

```bash
curl http://localhost:8000/health
```

```json
{ "estado": "ok", "servicio": "carga-limpieza" }
```

### 6.5 Microservicio 2 – Reportes

Como son peticiones `GET`, también se pueden abrir directamente en el navegador.

#### `GET /kpi/ventas`

```bash
curl http://localhost:8001/kpi/ventas
```

```json
{ "ventas_totales": 548000.0, "numero_ventas": 4, "ticket_promedio": 137000.0 }
```

#### `GET /kpi/ventas-por-tienda`

```bash
curl http://localhost:8001/kpi/ventas-por-tienda
```

```json
[
  { "tienda": "Norte", "total": 368000.0 },
  { "tienda": "Centro", "total": 180000.0 }
]
```

#### `GET /kpi/top-productos`

| Parámetro | Tipo | Obligatorio | Descripción |
| --- | --- | --- | --- |
| `limite` | entero de 1 a 50 | No (por defecto 5) | Número de productos a devolver |

```bash
curl "http://localhost:8001/kpi/top-productos?limite=2"
```

```json
[
  { "producto": "Mouse inalámbrico", "unidades": 4, "total": 180000.0 },
  { "producto": "Cable HDMI", "unidades": 4, "total": 128000.0 }
]
```

#### `GET /kpi/ventas-por-dia`

| Parámetro | Tipo | Obligatorio | Descripción |
| --- | --- | --- | --- |
| `desde` | fecha ISO | No | Fecha inicial incluida |
| `hasta` | fecha ISO | No | Fecha final incluida |

```bash
curl "http://localhost:8001/kpi/ventas-por-dia?desde=2026-10-02&hasta=2026-10-03"
```

```json
[
  { "fecha": "2026-10-02", "total": 45000.0 },
  { "fecha": "2026-10-03", "total": 128000.0 }
]
```

#### `GET /health`

```bash
curl http://localhost:8001/health
```

```json
{ "estado": "ok", "servicio": "reportes" }
```

### 6.6 Consumo desde Power BI en local

Power BI Desktop puede leer los indicadores del Microservicio 2 mientras este se ejecuta en el mismo computador: Obtener datos → Web y se escribe, por ejemplo, `http://localhost:8001/kpi/ventas-por-tienda`.

----------------------------------------------------------
## 7. Entorno de ingeniería de software en GitHub
----------------------------------------------------------

### 7.1 Repositorio y `.gitignore`

Repositorio individual con un `.gitignore`.gitignore adaptado al stack: Python (entornos virtuales, caché, pruebas), secretos (`.env`, claves), Azure, Docker, Power BI y archivos del sistema operativo.

### 7.2 Estrategia de ramas

- `main`: versión estable, protegida. Solo recibe cambios por Pull Request con las pruebas en verde.
- `feature/<id>-<tema>`, `fix/<id>-<tema>`, `docs/<tema>`: una rama por historia de usuario, integrada a `main` mediante Pull Request.

### 7.3 Commits semánticos

| Tipo | Uso | Ejemplo |
| --- | --- | --- |
| `feat:` | Nueva funcionalidad | `feat(carga): agrega endpoint POST /upload` |
| `fix:` | Corrección de un error | `fix(carga): acepta fechas dd/mm/aaaa` |
| `docs:` | Documentación | `docs: agrega mapeo de actores NIST SP 500-292` |
| `refactor:` | Mejora interna sin cambiar el comportamiento | `refactor(reportes): separa el cálculo de KPI` |

El workflow `pr-title.yml` valida que el título de cada Pull Request siga esta convención. El detalle está en [CONTRIBUTING.md](CONTRIBUTING.md).


### 7.4 Plantillas

| Archivo | Uso |
| --- | --- |
| [`.github/ISSUE_TEMPLATE/user_story.md`](.github/ISSUE_TEMPLATE/user_story.md) | Crear historias de usuario estandarizadas |
| [`.github/PULL_REQUEST_TEMPLATE.md`](.github/PULL_REQUEST_TEMPLATE.md) | Formalizar entregas y revisiones de código |

### 7.5 Integración continua

| Workflow | Qué verifica |
| --- | --- |
| `ci-carga-limpieza.yml` | Pruebas e imagen Docker del Microservicio 1 (solo cuando cambia su carpeta) |
| `ci-reportes.yml` | Pruebas e imagen Docker del Microservicio 2 (solo cuando cambia su carpeta) |
| `compose.yml` | Levanta todo con `docker compose`, sube un archivo y comprueba que los reportes lo reflejan |
| `pr-title.yml` | Que el título de cada Pull Request siga los commits semánticos |
```

## 8. Estructura del repositorio

```
CloudData/
├── README.md
├── CONTRIBUTING.md                 
├── compose.yaml                   
├── .env.example                    
├── ruff.toml                       
├── .gitignore
├── .github/
│   ├── ISSUE_TEMPLATE/
│   │   ├── config.yml
│   │   └── user_story.md           
│   ├── PULL_REQUEST_TEMPLATE.md
│   └── workflows/
│       ├── ci.yml                  
│       └── pr-title.yml            
├── Doc/
│   ├── AC.png                      
│   └── Arquitectura.png            
├── data-samples/                   
│   ├── ventas.csv
│   ├── ventas_tienda_sur.xlsx
│   └── ventas_tienda_online.xml
├── services/
│   ├── carga-limpieza/             
│   │   ├── app/                   
│   │   ├── tests/                 
│   │   ├── Dockerfile             
│   │   ├── .dockerignore
│   │   ├── pytest.ini
│   │   ├── requirements.txt        
│   │   └── requirements-dev.txt    
│   └── reportes/                   
│       ├── app/                    
│       ├── tests/                  
│       ├── Dockerfile              
│       ├── .dockerignore
│       ├── pytest.ini
│       ├── requirements.txt
│       └── requirements-dev.txt
├── tests/
│   └── integracion/
│       └── test_flujo_completo.py  
├── powerbi/                        
└── scripts/
    ├── setup_github.sh             
    └── backlog/                    
```
## 9. Hito 2 · Contenedores, entorno local e integracion continua

### 9.1 Contenedores

| Contenedor | Imagen | Funcion | Puerto | Redes |
| --- | --- | --- | --- | --- |
| `db` | `postgres:17-alpine` | Ventas consolidadas e informes de carga | Ninguno (solo red interna) | `backend` |
| `carga-limpieza` | `services/carga-limpieza/Dockerfile` | Microservicio 1: carga y limpieza | `8000` | `frontend`, `backend` |
| `reportes` | `services/reportes/Dockerfile` | Microservicio 2: indicadores (KPI) | `8001` | `frontend`, `backend` |

- **Redes:** `backend` es interna (`internal: true`): solo los contenedores llegan a PostgreSQL, y no tiene salida a internet. `frontend` publica los puertos de los microservicios.
- **Volumenes:** `pgdata` (datos de PostgreSQL) y `archivos` (`raw/` y `processed/`). Sobreviven a `docker compose down` y a los reinicios. Solo `docker compose down -v` los borra.
- **Variables de entorno:** se definen en `.env`, a partir de `.env.example`, que no contiene credenciales reales.

### 9.2 Dockerfiles de produccion

| Practica | Como se aplica |
| --- | --- |
| Construccion multietapa | La etapa `builder` instala las dependencias en `/opt/venv`. La etapa `runtime` copia solo ese entorno y el codigo, sin pip, sin cache y sin herramientas de compilacion. |
| Imagen base minimalista | `python:3.12-slim-bookworm` (Debian reducida). Se descarto Alpine porque usa musl: pandas, numpy, lxml y psycopg publican sus paquetes precompilados para glibc y en Alpine habria que compilarlos. Para PostgreSQL se usa la imagen oficial `postgres:17-alpine`. |
| Minimo privilegio | Usuario `app` (UID 10001) sin shell, activado con `USER app`. El codigo pertenece a root y es de solo lectura. En `compose.yaml` se añaden `read_only`, `cap_drop: ALL` y `no-new-privileges`. |
| Cache de capas | `requirements.txt` se copia e instala antes que el codigo: si solo cambia el codigo, Docker reutiliza la capa de dependencias. |
| Puertos y salud | `EXPOSE 8000` y `HEALTHCHECK` contra `/health`. |

### 9.3 Ejecucion

    git clone https://github.com/andrespitia/CloudData.git
    cd CloudData
    cp .env.example .env
    docker compose up -d --build --wait
    docker compose ps

| Que | Direccion |
| --- | --- |
| Microservicio 1 (documentacion interactiva) | http://localhost:8000/docs |
| Microservicio 2 (documentacion interactiva) | http://localhost:8001/docs |
| Indicadores | http://localhost:8001/kpi/ventas |

Con los datos de ejemplo, `/kpi/ventas` devuelve 9 ventas por un total de 1.762.000.

### 9.4 Integracion continua (`.github/workflows/ci.yml`)

Se ejecuta en cada `push` y `pull_request` a `main`.

| Job | Que hace |
| --- | --- |
| `lint` | `ruff` (Python), `hadolint` (los dos Dockerfiles) y validacion de `compose.yaml` |
| `unitarias` | `pytest` de cada microservicio (matriz) |
| `integracion` | Levanta los 3 contenedores y ejecuta `tests/integracion`. Comprueba ademas que los datos sobreviven a un reinicio y que los servicios no corren como root |
| `publicar` | Publica las imagenes en GitHub Container Registry (solo en `push`) |

| Evento | Etiquetas de la imagen |
| --- | --- |
| Commit en `main` | `sha-<hash corto>` y `latest` |
| Etiqueta `vX.Y.Z` | `X.Y.Z`, `X.Y` y `sha-<hash corto>` |

Imagenes publicadas:
- `ghcr.io/andrespitia/clouddata-carga-limpieza`
- `ghcr.io/andrespitia/clouddata-reportes`

### 9.5 Entorno de pruebas

El proyecto se ejecuta y prueba en una maquina virtual Linux en Microsoft Azure con Docker Engine y Docker Compose, administrada por SSH desde MobaXterm, porque mi equipo local no permitia ejecutar Docker. En ella se verifico: los 3 contenedores en estado `healthy`, la persistencia de los datos tras `docker compose down` y `up`, el usuario no root (`uid=10001`), el sistema de archivos de solo lectura, el aislamiento de la red `backend` y las pruebas de integracion (`3 passed`).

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

## 11. Hito 4 · Despliegue continuo, auditoria de drift, secretos, IAM y RGPD

Cada cambio que llega a `main` y pasa el CI se despliega solo en Azure, pero antes se audita la infraestructura: si la nube no coincide con el codigo, el despliegue se detiene.

### 11.1 Flujo completo

```
push / merge a main
        │
        ▼
 ci.yml   lint → unitarias → integracion → publicar imagenes en GHCR (sha-xxxxxxx)
        │  (solo si termina con exito)
        ▼
 cd.yml   ① auditoria    terraform plan -detailed-exitcode
          │               0 → sigue      2 → drift: SE DETIENE      1 → error
          ② reconciliar  solo manual (workflow_dispatch con reconciliar=true): terraform apply
          ③ desplegar    Azure Run Command ejecuta deploy/desplegar.sh sha-xxxxxxx en la VM
          ④ verificar    2 contenedores healthy con la etiqueta nueva
```

| Archivo | Funcion |
| --- | --- |
| `.github/workflows/cd.yml` | Pipeline de CD: disparo, auditoria, reconciliacion, despliegue y verificacion |
| `deploy/desplegar.sh` | Script que se ejecuta dentro de la VM: reemplazo inmutable uno a uno con rollback |
| `.gitattributes` | Fuerza finales de linea LF en `.sh`, `.tf`, `.yaml` y `.yml` |
| `infra/variables.tf` | Validacion de region UE (RGPD) y clave SSH recibida como texto (`ssh_clave_publica`) |

### 11.2 Disparo y auditoria de drift

- **Disparo:** `on: workflow_run` del workflow `ci`, tipo `completed`, rama `main`, y condicion `conclusion == 'success'`. Si el CI falla, el CD no se ejecuta.
- **Auditoria:** el job `auditoria` ejecuta `terraform plan -detailed-exitcode` contra el estado remoto (con `-lock-timeout` para respetar el bloqueo). `terraform_wrapper: false` para leer el codigo de salida real.
- **Politica ante drift:** el pipeline se detiene y escribe el plan en el Summary del run. La correccion nunca es automatica: alguien revisa el plan y lanza el CD a mano con `reconciliar=true`. Ese job aplica el codigo y repite el `plan` para comprobar que ya no queda drift.
- **Concurrencia:** `concurrency: cd-azure` impide dos despliegues simultaneos sobre la misma VM.

### 11.3 Despliegue inmutable

| Decision | Motivo |
| --- | --- |
| Etiqueta `sha-` + 7 caracteres del commit, nunca `latest` | Cada despliegue apunta a una imagen inmutable y trazable al commit que paso el CI |
| Azure Run Command (`az vm run-command invoke`) en lugar de SSH | Las IP de los runners de GitHub cambian y el NSG solo admite la IP del administrador. No hay que abrir el puerto 22 ni guardar la clave privada en GitHub |
| Reemplazo uno a uno (`carga-limpieza` y despues `reportes`) | Cada contenedor nuevo debe quedar `healthy` antes de pasar al siguiente |
| Rollback automatico | Si el `pull` falla o un contenedor no queda sano en 120 s, se restaura la etiqueta anterior y se imprime `DESPLIEGUE_FALLIDO` |
| Comprobacion de exito por la linea `DESPLIEGUE_OK` | Run Command responde "ok" aunque el script falle; solo esa linea confirma el despliegue |
| Espera a `cloud-init status --wait` | Si la VM es nueva (por ejemplo tras reconciliar), Docker aun se esta instalando |

### 11.4 Gestion de secretos

Ninguna credencial esta en el codigo. Todas viven en GitHub Secrets y GitHub las enmascara (`***`) en los logs, que son publicos porque el repositorio lo es.

| Secret / variable | Uso |
| --- | --- |
| `ARM_CLIENT_ID`, `ARM_CLIENT_SECRET`, `ARM_TENANT_ID`, `ARM_SUBSCRIPTION_ID` | Identidad del robot `gh-clouddata-cd` (Terraform y `azure/login`) |
| `TF_VAR_DB_ADMIN_PASSWORD` | Contrasena del administrador de PostgreSQL |
| `TF_VAR_IP_PERMITIDA` | IP del administrador (`/32`) para el NSG |
| `TF_VAR_SSH_CLAVE_PUBLICA` | Clave publica SSH de la VM |
| Variable `TF_VAR_SUFIJO_UNICO` | Sufijo del nombre de PostgreSQL (no es secreto) |

GitHub guarda los nombres en mayusculas y Terraform distingue mayusculas, por eso `cd.yml` los mapea explicitamente (`TF_VAR_db_admin_password: ${{ secrets.TF_VAR_DB_ADMIN_PASSWORD }}`). Cada job recibe solo los secrets que necesita y el token de GitHub tiene `permissions: contents: read`. La clave SSH privada no se guarda en ningun sitio fuera del equipo del administrador.

![Secrets del repositorio](Doc/hito4/secrets.png)

### 11.5 IAM con minimo privilegio

Se separan dos identidades:

| Identidad | Rol | Para que |
| --- | --- | --- |
| `cc-terraform` (administrador) | Contributor | Trabajo local |
| `gh-clouddata-cd` (GitHub Actions) | Rol propio CloudData CD Deployer | Solo lo que necesita el CD |

Acciones del rol CloudData CD Deployer:

```
Microsoft.Resources/subscriptions/read
Microsoft.Resources/subscriptions/resourceGroups/*
Microsoft.Network/*
Microsoft.Compute/*
Microsoft.DBforPostgreSQL/*
```

Ademas, sobre el estado remoto solo tiene Storage Blob Data Contributor en el contenedor `tfstate` y **Reader** en la cuenta: el backend usa `use_azuread_auth = true`, asi que el robot entra con su identidad de Entra ID y nunca con las claves de la cuenta de almacenamiento.

Pruebas realizadas con la identidad del robot:

| Accion | Resultado |
| --- | --- |
| `az group list` | Permitido |
| Asignarse el rol Owner (`roleAssignments/write`) | `AuthorizationFailed` |
| Leer las claves de la cuenta de estado (`listKeys`) | `AuthorizationFailed` |

![Pruebas de minimo privilegio](Doc/hito4/iam_pruebas.png)

### 11.6 RGPD: residencia de datos en la UE

| Medida | Donde |
| --- | --- |
| Region `denmarkeast` (Dinamarca, UE) para todos los recursos | `infra/variables.tf` |
| Validacion: Terraform rechaza cualquier region fuera de una lista de regiones de la UE | `variable "region"` → `validation` |
| Copias de seguridad de PostgreSQL sin replica geografica (`geo_redundant_backup_enabled = false`), 7 dias de retencion | `modules/persistencia` |
| Estado de Terraform en una cuenta de almacenamiento de la misma region | Backend `cloudterraformandrespi` |
| PostgreSQL sin acceso publico y con `sslmode=require` | `modules/persistencia` |

Prueba: intentar desplegar fuera de la UE falla antes de crear nada.

```
$ terraform plan -var="region=eastus"
Error: Invalid value for variable
  RGPD: la region debe estar en la Union Europea.
```

![Validacion RGPD](Doc/hito4/rgpd_eastus.png)

### 11.7 Modelo de responsabilidad compartida

| Capa | VM (IaaS) | PostgreSQL Flexible (PaaS) | GitHub Actions / GHCR (SaaS) |
| --- | --- | --- | --- |
| Datos y su clasificacion (RGPD) | Yo | Yo | Yo |
| Identidades, roles y secretos | Yo | Yo | Yo |
| Aplicacion y contenedores | Yo | — | Yo (workflows) |
| Sistema operativo y parches | Yo | Azure | GitHub |
| Red virtual y reglas NSG | Yo | Yo (subred y DNS privados) | — |
| Motor de base de datos, alta disponibilidad, backups | — | Azure (yo elijo retencion y region) | — |
| Hipervisor, hardware y centro de datos | Azure | Azure | GitHub |

### 11.8 Demostracion

**1. CD automatico tras el CI.** El merge del PR #20 lanzo `ci` en `main` y, al terminar con exito, `cd` se disparo solo (`workflow_run`).

![CI seguido de CD](Doc/hito4/ci_cd_encadenados.png)

**2. Drift detectado: despliegue detenido.** La auditoria devolvio el codigo `2` y el pipeline se detuvo sin tocar nada:

```
  ~ custom_data = (sensitive value) # forces replacement
Plan: 1 to add, 0 to change, 1 to destroy.
Codigo de salida de terraform plan: 2
Error: Drift detectado. Despliegue DETENIDO.
```

![Drift detectado](Doc/hito4/cd_drift_detenido.png)

La causa era real: la VM se habia creado desde Windows con `cloud-init.yaml` en finales de linea **CRLF**, mientras que el codigo de `main` (normalizado por `.gitattributes`) esta en **LF**. La infraestructura desplegada no coincidia con el codigo. Tras normalizar la copia local, el mismo `plan` en el equipo del administrador reprodujo exactamente el drift.

**3. Reconciliacion manual.** CD lanzado a mano con `reconciliar=true`: `auditoria` → `reconciliar` (recrea la VM y el plan vuelve a `No changes`) → `desplegar` (`DESPLIEGUE_OK sha-686856b`) → `verificar` (2 contenedores healthy).

![Reconciliacion](Doc/hito4/cd_reconciliacion.png)

![Summary de la reconciliacion](Doc/hito4/cd_summary.png)

**4. Despliegue automatico sin drift.** Con la nube ya alineada, el siguiente merge recorrio CI → CD de principio a fin en verde.

![CD verde](Doc/hito4/cd_verde.png)

**5. Comprobacion final.** La API responde con los datos de PostgreSQL y el `plan` local da `No changes` (codigo `0`).

### 11.9 Lecciones aprendidas

- **Finales de linea como fuente de drift:** un mismo archivo con CRLF (Windows) y LF (Linux) genera un `custom_data` distinto y obliga a recrear la VM. `.gitattributes` debe existir desde el primer commit.
- **`pull_request_target` bloqueado en repositorios publicos:** GitHub cambio su politica por defecto. El workflow `pr-title` paso a `pull_request`, que solo necesita permisos de lectura y es mas seguro.
- **IPv4 frente a IPv6:** la IP permitida en el NSG debe ser la IPv4 publica (`curl -4 ifconfig.me`), porque la VM solo tiene IPv4.
- **Secrets que no se pueden leer:** un error al escribir el comando guardo un secret vacio. Siempre hay que comprobar el valor antes de `gh secret set`.
- **Disponibilidad:** con una sola VM, reconciliar un cambio que recrea la VM implica unos minutos sin servicio. En produccion se usarian dos instancias detras de un balanceador; aqui se prioriza el coste.

### 11.10 Apagado

```bash
cd infra
terraform destroy
az group exists --name rg-clouddata-dev
```

```
Destroy complete! Resources: 17 destroyed.
```

