import json
import logging

from fastapi.testclient import TestClient

from app.main import app
from app.registro import FormatoJSON, nivel_para


def test_formato_json_con_campos_extra():
    registro = logging.makeLogRecord(
        {
            "name": "prueba",
            "levelname": "INFO",
            "levelno": 20,
            "msg": "Prueba de log para %s",
            "args": ("hito5 Cloud Computing 26-27",),
            "ruta": "/kpi/ventas",
            "estado": 200,
        }
    )

    linea = json.loads(FormatoJSON("carga-limpieza").format(registro))

    assert linea["mensaje"] == "Prueba de log para hito5 Cloud Computing 26-27"
    assert linea["servicio"] == "carga-limpieza"
    assert linea["nivel"] == "INFO"
    assert linea["ruta"] == "/kpi/ventas"
    assert linea["estado"] == 200
    assert "timestamp" in linea
    assert "args" not in linea


def test_niveles_segun_el_estado():
    assert nivel_para("/upload", 500) == logging.ERROR
    assert nivel_para("/upload", 415) == logging.WARNING
    assert nivel_para("/health", 200) == logging.DEBUG
    assert nivel_para("/cargas/x", 200) == logging.INFO


def test_cada_peticion_queda_registrada(caplog):
    with caplog.at_level(logging.INFO):
        respuesta = TestClient(app).get("/ruta-que-no-existe")

    peticiones = [r for r in caplog.records if r.getMessage() == "peticion"]
    assert peticiones, "el middleware no registro la peticion"
    ultima = peticiones[-1]
    assert ultima.ruta == "/ruta-que-no-existe"
    assert ultima.estado == 404
    assert ultima.levelno == logging.WARNING
    assert "duracion_ms" in vars(ultima)
    assert respuesta.headers["X-Request-ID"] == ultima.id_peticion
