import os
import sqlite3
import time
from pathlib import Path

import pandas as pd

COLUMNAS = ["id_venta", "fecha", "tienda", "producto", "cantidad", "precio", "total"]
CONSULTA = f"SELECT {', '.join(COLUMNAS)} FROM ventas"


def _directorio_por_defecto() -> Path:
    padres = Path(__file__).resolve().parents
    return padres[3] / "data" if len(padres) > 3 else Path("/data")


def database_url() -> str:
    return os.getenv("DATABASE_URL", "")


def usa_postgres() -> bool:
    return database_url().startswith(("postgresql://", "postgres://"))


def ruta_db() -> Path:
    return Path(os.getenv("DATA_DIR") or _directorio_por_defecto()) / "clouddata.db"


def _vacio() -> pd.DataFrame:
    return pd.DataFrame(columns=COLUMNAS)


def _leer_postgres() -> pd.DataFrame:
    import psycopg

    with psycopg.connect(database_url(), connect_timeout=5) as con:
        # Solo lectura: el Microservicio 2 nunca modifica los datos.
        con.read_only = True
        cur = con.cursor()
        cur.execute("SELECT to_regclass('public.ventas')")
        if cur.fetchone()[0] is None:
            return _vacio()
        cur.execute(CONSULTA)
        return pd.DataFrame(cur.fetchall(), columns=COLUMNAS)


def _leer_sqlite() -> pd.DataFrame:
    ruta = ruta_db()
    if not ruta.exists():
        return _vacio()
    # Modo solo lectura: el Microservicio 2 nunca modifica los datos.
    con = sqlite3.connect(f"file:{ruta}?mode=ro", uri=True, timeout=30)
    try:
        tablas = {f[0] for f in con.execute("SELECT name FROM sqlite_master WHERE type='table'")}
        if "ventas" not in tablas:
            return _vacio()
        return pd.DataFrame(con.execute(CONSULTA).fetchall(), columns=COLUMNAS)
    finally:
        con.close()


def obtener_ventas() -> pd.DataFrame:
    return _leer_postgres() if usa_postgres() else _leer_sqlite()

def motor() -> str:
    return "postgresql" if usa_postgres() else "sqlite"


def _ping_postgres() -> None:
    import psycopg

    with psycopg.connect(database_url(), connect_timeout=3) as con:
        con.read_only = True
        con.execute("SELECT 1").fetchone()


def _ping_sqlite() -> None:
    ruta = ruta_db()
    if not ruta.exists():
        #Aun no hay datos
        return
    con = sqlite3.connect(f"file:{ruta}?mode=ro", uri=True, timeout=3)
    try:
        con.execute("SELECT 1").fetchone()
    finally:
        con.close()


def comprobar_base_datos() -> dict:
    #ejecuto un select para saber si la base de datos responde y en que tiempo
    inicio = time.perf_counter()
    try:
        if usa_postgres():
            _ping_postgres()
        else:
            _ping_sqlite()
    except Exception as error:
        #Solo el tipo de error
        return {"estado": "error", "motor": motor(), "detalle": type(error).__name__}
    return {"estado": "ok", "motor": motor(), "latencia_ms": round((time.perf_counter() - inicio) * 1000, 2)}
