"""Microservicio 1 - Carga y limpieza."""

import os
from contextlib import asynccontextmanager

from fastapi import FastAPI, HTTPException, Response, UploadFile

from app import almacenamiento, registro
from app.procesamiento import FormatoNoSoportado, carga_inicial, procesar_archivo

#de aqui va al registro de log
log = registro.configurar("carga-limpieza")


@asynccontextmanager
async def ciclo_de_vida(_app: FastAPI):
    almacenamiento.inicializar()

    carga_inicial(os.getenv("CARGA_INICIAL_DIR"))
    yield


app = FastAPI(title="CloudData - Carga y limpieza", version="1.0.0", lifespan=ciclo_de_vida)
registro.instrumentar(app, log)

@app.get("/health")
def health(respuesta: Response):
    #solo si la base de datos responde y la carpeta de archivos es escribible
    comprobaciones = {
        "base_datos": almacenamiento.comprobar_base_datos(),
        "almacenamiento": almacenamiento.comprobar_directorio(),
    }
    sano = all(c["estado"] == "ok" for c in comprobaciones.values())
    if not sano:
        respuesta.status_code = 503
        #los fallos quedan registrados aqui es decir los log
        log.warning("health con fallos", extra={"comprobaciones": comprobaciones})
    return {
        "estado": "ok" if sano else "error",
        "servicio": "carga-limpieza",
        "version": app.version,
        "comprobaciones": comprobaciones,
    }


@app.post("/upload", status_code=201)
async def upload(archivo: UploadFile):
    contenido = await archivo.read()
    try:
        return procesar_archivo(archivo.filename or "archivo", contenido)
    except FormatoNoSoportado as error:
        raise HTTPException(status_code=415, detail=str(error)) from error
    except ValueError as error:
        raise HTTPException(status_code=422, detail=str(error)) from error


@app.get("/cargas/{id_carga}")
def obtener_carga(id_carga: str):
    resumen = almacenamiento.obtener_carga(id_carga)
    if resumen is None:
        raise HTTPException(status_code=404, detail="La carga no existe.")
    return resumen
