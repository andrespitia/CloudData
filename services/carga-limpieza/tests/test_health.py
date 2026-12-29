from fastapi.testclient import TestClient

from app import almacenamiento
from app.main import app

cliente = TestClient(app)


def test_health_ok_con_sqlite(tmp_path, monkeypatch):
    monkeypatch.setenv("DATA_DIR", str(tmp_path))

    respuesta = cliente.get("/health")

    assert respuesta.status_code == 200
    cuerpo = respuesta.json()
    assert cuerpo["estado"] == "ok"
    assert cuerpo["comprobaciones"]["base_datos"]["estado"] == "ok"
    assert cuerpo["comprobaciones"]["base_datos"]["motor"] == "sqlite"
    assert cuerpo["comprobaciones"]["almacenamiento"]["estado"] == "ok"


def test_health_503_si_la_base_no_responde(tmp_path, monkeypatch):
    monkeypatch.setenv("DATA_DIR", str(tmp_path))
    #Puerto 1: no hay ningun PostgreSQL escuchando
    monkeypatch.setenv("DATABASE_URL", "postgresql://usuario:secreta@127.0.0.1:1/nada")

    respuesta = cliente.get("/health")

    assert respuesta.status_code == 503
    cuerpo = respuesta.json()
    assert cuerpo["estado"] == "error"
    assert cuerpo["comprobaciones"]["base_datos"]["estado"] == "error"
    #Nunca se devuelven credenciales en la respuesta
    assert "secreta" not in respuesta.text


def test_directorio_inexistente_es_un_fallo(tmp_path, monkeypatch):
    monkeypatch.setenv("DATA_DIR", str(tmp_path / "no-existe"))

    assert almacenamiento.comprobar_directorio() == {"estado": "error"}
