"""API del Sistema de Gestión de Objetos Perdidos (FastAPI, sin ORM).

Ejecutar desde la carpeta backend/:
    fastapi dev app/main.py
Documentación interactiva: http://127.0.0.1:8000/docs
"""

import os

from dotenv import load_dotenv
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from . import consultas, operaciones

load_dotenv()

app = FastAPI(
    title="Sistema de Gestión de Objetos Perdidos — UTP",
    description="Backend del proyecto de Bases de Datos (TS4B4). SQL escrito a mano y parametrizado; sin ORM.",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=[os.getenv("FRONTEND_ORIGIN", "http://localhost:5173")],
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(consultas.publico)
app.include_router(consultas.catalogos)
app.include_router(operaciones.router)
app.include_router(consultas.interno)
