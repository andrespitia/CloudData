#Microservicio 2 - Reportes / KPI

from fastapi import FastAPI, Query, Response

from app import kpi, registro
from app.datos import obtener_ventas, comprobar_base_datos

#log de los reportes
log = registro.configurar("reportes")

app = FastAPI(title="CloudData - Reportes", version="1.0.0")
registro.instrumentar(app, log)

@app.get("/health")
def health(respuesta: Response):
    #solo si la base de datos responde
    base_datos = comprobar_base_datos()
    sano = base_datos["estado"] == "ok"
    if not sano:
        respuesta.status_code = 503
        #guarda la informacion de los log 
        log.warning("health con fallos", extra={"base_datos": base_datos})
    return {
        "estado": "ok" if sano else "error",
        "servicio": "reportes",
        "version": app.version,
        "comprobaciones": {"base_datos": base_datos},
    }


@app.get("/kpi/ventas")
def kpi_ventas():
    return kpi.resumen(obtener_ventas())


@app.get("/kpi/ventas-por-tienda")
def kpi_ventas_por_tienda():
    return kpi.ventas_por_tienda(obtener_ventas())


@app.get("/kpi/top-productos")
def kpi_top_productos(limite: int = Query(5, ge=1, le=50)):
    return kpi.top_productos(obtener_ventas(), limite)


@app.get("/kpi/ventas-por-dia")
def kpi_ventas_por_dia(desde: str | None = None, hasta: str | None = None):
    return kpi.ventas_por_dia(obtener_ventas(), desde, hasta)
