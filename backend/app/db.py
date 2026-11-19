"""Conexión a MySQL sin ORM.

El esquema lo definen solo los scripts de db/. Aquí únicamente se abren
conexiones y se ejecutan consultas escritas a mano, siempre parametrizadas con
%s (el conector escapa los valores; nunca se concatena texto en el SQL).
"""

import os

import mysql.connector
from dotenv import load_dotenv
from fastapi import HTTPException

load_dotenv()


def get_connection():
    """Abre una conexión nueva con las credenciales del archivo .env."""
    return mysql.connector.connect(
        host=os.getenv("DB_HOST", "127.0.0.1"),
        port=int(os.getenv("DB_PORT", "3306")),
        database=os.getenv("DB_NAME", "objetos_perdidos"),
        user=os.getenv("DB_USER", ""),
        password=os.getenv("DB_PASSWORD", ""),
        autocommit=True,
        charset="utf8mb4",
    )


def fetch_all(sql: str, params: tuple = ()) -> list[dict]:
    """Ejecuta un SELECT parametrizado y devuelve las filas como diccionarios."""
    conn = get_connection()
    try:
        cur = conn.cursor(dictionary=True)
        cur.execute(sql, params)
        return cur.fetchall()
    except mysql.connector.Error as err:
        raise to_http_error(err) from err
    finally:
        conn.close()


def to_http_error(err: mysql.connector.Error) -> HTTPException:
    """Traduce los errores del motor a respuestas HTTP con el mensaje de la regla.

    1644: SIGNAL de un trigger (mensaje "RN-xx: ...")  -> 409 Conflict
    1062: violación de UNIQUE / PK                       -> 409 Conflict
    1452: FK hacia una fila que no existe                -> 422
    3819: violación de un CHECK                          -> 422
    """
    if err.errno in (1644, 1062):
        return HTTPException(status_code=409, detail=err.msg)
    if err.errno in (1452, 3819):
        return HTTPException(status_code=422, detail=err.msg)
    return HTTPException(status_code=500, detail=f"Error de base de datos ({err.errno})")
