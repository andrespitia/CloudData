#logs estructurados JSON

#entrega de log estructurados para que sea facil la lectura 

import json
import logging
import os
import sys
import time
import uuid
from datetime import UTC, datetime

from fastapi import FastAPI, Request

#Campos estandar de LogRecord sin repetir la salida
_INTERNOS = set(vars(logging.makeLogRecord({}))) | {"color_message", "message", "asctime"}


class FormatoJSON(logging.Formatter):
    #convierte cada salida en una linea JSON

    def __init__(self, servicio: str):
        super().__init__()
        self.servicio = servicio

    def format(self, record: logging.LogRecord) -> str:
        datos = {
            "timestamp": datetime.fromtimestamp(record.created, UTC).isoformat(timespec="milliseconds"),
            "nivel": record.levelname,
            "servicio": self.servicio,
            "logger": record.name,
            "mensaje": record.getMessage(),
        }
        #Campos extra
        for clave, valor in vars(record).items():
            if clave not in _INTERNOS and clave not in datos and not clave.startswith("_"):
                datos[clave] = valor
        if record.exc_info:
            datos["excepcion"] = self.formatException(record.exc_info)
        return json.dumps(datos, ensure_ascii=False, default=str)


def configurar(servicio: str) -> logging.Logger:
    #envia todos los logs
    
    nivel = os.getenv("LOG_LEVEL", "INFO").upper()
    manejador = logging.StreamHandler(sys.stdout)
    manejador.setFormatter(FormatoJSON(servicio))

    raiz = logging.getLogger()
    raiz.handlers = [manejador]
    raiz.setLevel(nivel)

    #uvicorn trae su propio formato de texto
    for nombre in ("uvicorn", "uvicorn.error"):
        registro = logging.getLogger(nombre)
        registro.handlers = []
        registro.propagate = True
    #El acceso lo registra nuestro middleware, con mas datos y en JSON
    logging.getLogger("uvicorn.access").disabled = True

    return logging.getLogger(servicio)


def instrumentar(app: FastAPI, log: logging.Logger) -> None:
    #registra cada peticion HTTP con sus caracteristicas
    

    @app.middleware("http")
    async def registrar_peticion(request: Request, call_next):
        id_peticion = request.headers.get("x-request-id") or uuid.uuid4().hex[:12]
        inicio = time.perf_counter()
        campos = {"id_peticion": id_peticion, "metodo": request.method, "ruta": request.url.path}
        try:
            respuesta = await call_next(request)
        except Exception:
            campos["estado"] = 500
            campos["duracion_ms"] = round((time.perf_counter() - inicio) * 1000, 2)
            log.exception("peticion con error", extra=campos)
            raise

        campos["estado"] = respuesta.status_code
        campos["duracion_ms"] = round((time.perf_counter() - inicio) * 1000, 2)
        respuesta.headers["X-Request-ID"] = id_peticion
        log.log(nivel_para(request.url.path, respuesta.status_code), "peticion", extra=campos)
        return respuesta


def nivel_para(ruta: str, estado: int) -> int:
    #erroor, warning, debug , resto de la info
    if estado >= 500:
        return logging.ERROR
    if estado >= 400:
        return logging.WARNING
    if ruta == "/health":
        return logging.DEBUG
    return logging.INFO