import sqlite3

from fastapi.testclient import TestClient

from app.main import app

cliente = TestClient(app)


def test_health_ok_sin_datos_todavia(tmp_path, monkeypatch):
    monkeypatch.setenv("DATA_DIR", str(tmp_path))

    respuesta = cliente.get("/health")

    assert respuesta.status_code == 200
    assert respuesta.json()["estado"] == "ok"


def test_health_ok_con_base_sqlite(tmp_path, monkeypatch):
    monkeypatch.setenv("DATA_DIR", str(tmp_path))
    sqlite3.connect(tmp_path / "clouddata.db").close()

    cuerpo = cliente.get("/health").json()

    assert cuerpo["estado"] == "ok"
    assert cuerpo["comprobaciones"]["base_datos"]["motor"] == "sqlite"
    assert "latencia_ms" in cuerpo["comprobaciones"]["base_datos"]


def test_health_503_si_la_base_no_responde(monkeypatch):
    monkeypatch.setenv("DATABASE_URL", "postgresql://usuario:secreta@127.0.0.1:1/nada")

    respuesta = cliente.get("/health")

    assert respuesta.status_code == 503
    assert respuesta.json()["comprobaciones"]["base_datos"]["estado"] == "error"
    assert "secreta" not in respuesta.text
