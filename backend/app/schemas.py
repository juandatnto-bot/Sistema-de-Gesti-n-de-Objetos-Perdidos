"""Cuerpos de las peticiones (validación de entrada con Pydantic).

No son modelos de base de datos: solo describen el JSON que recibe cada
operación. Los nombres de los campos son los de las columnas de la base.
"""

from datetime import date, datetime
from typing import Literal

from pydantic import BaseModel, Field


class RasgoNuevo(BaseModel):
    pregunta: str = Field(max_length=200)
    respuesta_secreta: str = Field(max_length=150)


class ObjetoNuevo(BaseModel):
    id_tipo: int
    id_lugar: int
    id_funcionario_registro: int
    descripcion_publica: str = Field(max_length=200)
    descripcion_interna: str
    fecha_hallazgo: datetime
    foto_url: str | None = Field(default=None, max_length=255)
    observaciones: str | None = None
    rasgos: list[RasgoNuevo] = Field(min_length=1)  # RN-20


class RespuestaNueva(BaseModel):
    numero_rasgo: int
    respuesta_dada: str = Field(max_length=150)


class ReclamacionNueva(BaseModel):
    id_objeto: int
    tipo_documento: Literal["CC", "TI", "CE", "PA"]
    numero_documento: str = Field(max_length=20)
    informacion_verificacion: str
    respuestas: list[RespuestaNueva]


class AccionFuncionario(BaseModel):
    id_funcionario: int
    observaciones: str | None = None


class Evaluacion(BaseModel):
    numero_rasgo: int
    coincide: bool


class EvaluacionRespuestas(BaseModel):
    evaluaciones: list[Evaluacion] = Field(min_length=1)


class EntregaNueva(BaseModel):
    id_reclamacion: int
    id_funcionario_entrega: int
    id_persona_recibe: int
    observaciones: str | None = None


class ReporteNuevo(BaseModel):
    id_persona: int
    id_tipo: int
    id_lugar: int | None = None
    descripcion: str
    fecha_perdida: date


class CoincidenciaNueva(BaseModel):
    id_reporte: int
    id_objeto: int
    id_funcionario: int
    resultado: Literal["POSIBLE", "CONFIRMADA", "DESCARTADA"] = "POSIBLE"
    observaciones: str | None = None


class DisposicionNueva(BaseModel):
    id_objeto: int
    id_funcionario_autoriza: int
    tipo_disposicion: Literal["DONACION", "DESTRUCCION", "ENTREGA_AUTORIDAD"]
    observaciones: str | None = None
    # DONACION
    entidad_beneficiaria: str | None = Field(default=None, max_length=120)
    nit_beneficiaria: str | None = Field(default=None, max_length=20)
    # DESTRUCCION
    metodo: str | None = Field(default=None, max_length=80)
    numero_acta: str | None = Field(default=None, max_length=30)
    # ENTREGA_AUTORIDAD
    autoridad: str | None = Field(default=None, max_length=120)
    numero_oficio: str | None = Field(default=None, max_length=30)
