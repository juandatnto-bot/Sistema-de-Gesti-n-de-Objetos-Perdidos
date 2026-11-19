"""Operaciones que modifican datos. Un endpoint por operación.

Toda operación de varios pasos corre en una transacción explícita
(START TRANSACTION … COMMIT / ROLLBACK, RN-31). Si cualquier paso falla, por
ejemplo porque un trigger lanza SIGNAL con una regla RN-xx, se hace ROLLBACK y
la base queda como estaba.

Las validaciones de negocio las hace la base de datos (restricciones y
triggers). Aquí solo se ordenan los pasos y se traducen los errores.
"""

import mysql.connector
from fastapi import APIRouter, HTTPException

from .db import get_connection, to_http_error
from .schemas import (
    AccionFuncionario,
    CoincidenciaNueva,
    DisposicionNueva,
    EntregaNueva,
    EvaluacionRespuestas,
    ObjetoNuevo,
    ReclamacionNueva,
    ReporteNuevo,
)

router = APIRouter(tags=["Operaciones"])

# Estados (valores fijos de los catálogos, ver db/01_schema.sql)
OBJ_DISPONIBLE, OBJ_EN_VERIFICACION, OBJ_ENTREGADO, OBJ_DISPUESTO = 1, 2, 3, 4
REC_PENDIENTE, REC_EN_VERIFICACION, REC_APROBADA, REC_RECHAZADA, REC_CANCELADA = 1, 2, 3, 4, 5


def _transaccion(trabajo):
    """Ejecuta trabajo(cursor) entre START TRANSACTION y COMMIT; ROLLBACK si falla."""
    conn = get_connection()
    try:
        conn.start_transaction()
        cur = conn.cursor(dictionary=True)
        resultado = trabajo(cur)
        conn.commit()
        return resultado
    except mysql.connector.Error as err:
        conn.rollback()
        raise to_http_error(err) from err
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()


def _cambiar_estado(cur, id_objeto: int, id_estado: int, id_funcionario: int, motivo: str):
    """Cambia el estado del objeto y deja la fila en su historial (RN-14, RN-21)."""
    cur.execute("UPDATE objeto SET id_estado = %s WHERE id_objeto = %s", (id_estado, id_objeto))
    cur.execute(
        "SELECT COALESCE(MAX(numero_secuencia), 0) + 1 AS siguiente "
        "FROM historial_estado WHERE id_objeto = %s",
        (id_objeto,),
    )
    siguiente = cur.fetchone()["siguiente"]
    cur.execute(
        "INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, motivo) "
        "VALUES (%s, %s, %s, %s, %s)",
        (id_objeto, siguiente, id_estado, id_funcionario, motivo),
    )


def _reclamacion_bloqueada(cur, id_reclamacion: int) -> dict:
    """Lee la reclamación y bloquea su objeto (SELECT … FOR UPDATE) durante la transacción."""
    cur.execute(
        "SELECT r.id_reclamacion, r.id_objeto, r.id_estado "
        "FROM reclamacion r JOIN objeto o ON o.id_objeto = r.id_objeto "
        "WHERE r.id_reclamacion = %s FOR UPDATE",
        (id_reclamacion,),
    )
    fila = cur.fetchone()
    if fila is None:
        raise HTTPException(status_code=404, detail="La reclamación no existe")
    return fila


# --------------------------------------------------------------------------
# Registrar un objeto encontrado: objeto + rasgos ocultos + historial
# --------------------------------------------------------------------------
@router.post("/objetos", status_code=201, summary="Registrar un objeto encontrado")
def registrar_objeto(datos: ObjetoNuevo):
    def trabajo(cur):
        cur.execute(
            "INSERT INTO objeto (id_tipo, id_lugar, id_funcionario_registro, descripcion_publica, "
            "descripcion_interna, fecha_hallazgo, foto_url, observaciones) "
            "VALUES (%s, %s, %s, %s, %s, %s, %s, %s)",
            (datos.id_tipo, datos.id_lugar, datos.id_funcionario_registro, datos.descripcion_publica,
             datos.descripcion_interna, datos.fecha_hallazgo, datos.foto_url, datos.observaciones),
        )
        id_objeto = cur.lastrowid
        cur.executemany(
            "INSERT INTO rasgo_oculto (id_objeto, numero_rasgo, pregunta, respuesta_secreta) "
            "VALUES (%s, %s, %s, %s)",
            [(id_objeto, n, r.pregunta, r.respuesta_secreta) for n, r in enumerate(datos.rasgos, start=1)],
        )
        cur.execute(
            "INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, motivo) "
            "VALUES (%s, 1, %s, %s, 'Registro del objeto')",
            (id_objeto, OBJ_DISPONIBLE, datos.id_funcionario_registro),
        )
        return {"id_objeto": id_objeto}

    return _transaccion(trabajo)


# --------------------------------------------------------------------------
# Presentar una reclamación con las respuestas a los rasgos ocultos
# --------------------------------------------------------------------------
@router.post("/reclamaciones", status_code=201, summary="Presentar una reclamación")
def crear_reclamacion(datos: ReclamacionNueva):
    def trabajo(cur):
        cur.execute(
            "SELECT id_persona FROM persona WHERE tipo_documento = %s AND numero_documento = %s",
            (datos.tipo_documento, datos.numero_documento),
        )
        persona = cur.fetchone()
        if persona is None:
            raise HTTPException(status_code=404, detail="RN-02: la persona no está registrada")
        cur.execute(
            "INSERT INTO reclamacion (id_objeto, id_persona, informacion_verificacion) "
            "VALUES (%s, %s, %s)",
            (datos.id_objeto, persona["id_persona"], datos.informacion_verificacion),
        )
        id_reclamacion = cur.lastrowid
        if datos.respuestas:
            cur.executemany(
                "INSERT INTO respuesta_rasgo (id_reclamacion, numero_rasgo, id_objeto, respuesta_dada) "
                "VALUES (%s, %s, %s, %s)",
                [(id_reclamacion, r.numero_rasgo, datos.id_objeto, r.respuesta_dada) for r in datos.respuestas],
            )
        return {"id_reclamacion": id_reclamacion}

    return _transaccion(trabajo)


# --------------------------------------------------------------------------
# Iniciar la verificación: reclamación y objeto pasan a EN_VERIFICACION
# --------------------------------------------------------------------------
@router.post("/reclamaciones/{id_reclamacion}/iniciar-verificacion", summary="Iniciar verificación")
def iniciar_verificacion(id_reclamacion: int, datos: AccionFuncionario):
    def trabajo(cur):
        rec = _reclamacion_bloqueada(cur, id_reclamacion)
        cur.execute(
            "UPDATE reclamacion SET id_estado = %s, id_funcionario_verifica = %s WHERE id_reclamacion = %s",
            (REC_EN_VERIFICACION, datos.id_funcionario, id_reclamacion),
        )
        _cambiar_estado(cur, rec["id_objeto"], OBJ_EN_VERIFICACION, datos.id_funcionario,
                        f"Inicia verificacion de la reclamacion {id_reclamacion}")
        return {"id_reclamacion": id_reclamacion, "estado": "EN_VERIFICACION"}

    return _transaccion(trabajo)


# --------------------------------------------------------------------------
# Evaluar las respuestas a los rasgos ocultos (coincide sí / no)
# --------------------------------------------------------------------------
@router.put("/reclamaciones/{id_reclamacion}/evaluacion", summary="Evaluar respuestas a rasgos ocultos")
def evaluar_respuestas(id_reclamacion: int, datos: EvaluacionRespuestas):
    def trabajo(cur):
        _reclamacion_bloqueada(cur, id_reclamacion)
        actualizadas = 0
        for ev in datos.evaluaciones:
            cur.execute(
                "UPDATE respuesta_rasgo SET coincide = %s WHERE id_reclamacion = %s AND numero_rasgo = %s",
                (1 if ev.coincide else 0, id_reclamacion, ev.numero_rasgo),
            )
            actualizadas += cur.rowcount
        return {"id_reclamacion": id_reclamacion, "respuestas_evaluadas": actualizadas}

    return _transaccion(trabajo)


# --------------------------------------------------------------------------
# Aprobar (RN-16, RN-18: el trigger exige que todas las respuestas coincidan)
# --------------------------------------------------------------------------
@router.post("/reclamaciones/{id_reclamacion}/aprobar", summary="Aprobar una reclamación")
def aprobar_reclamacion(id_reclamacion: int, datos: AccionFuncionario):
    def trabajo(cur):
        _reclamacion_bloqueada(cur, id_reclamacion)
        cur.execute(
            "UPDATE reclamacion SET id_estado = %s, id_funcionario_verifica = %s, "
            "fecha_resolucion = NOW(), observaciones = %s WHERE id_reclamacion = %s",
            (REC_APROBADA, datos.id_funcionario, datos.observaciones, id_reclamacion),
        )
        return {"id_reclamacion": id_reclamacion, "estado": "APROBADA"}

    return _transaccion(trabajo)


def _cerrar_sin_entrega(id_reclamacion: int, datos: AccionFuncionario, nuevo_estado: int, etiqueta: str):
    """Rechaza o cancela; si estaba en verificación, el objeto vuelve a DISPONIBLE."""
    def trabajo(cur):
        rec = _reclamacion_bloqueada(cur, id_reclamacion)
        cur.execute(
            "UPDATE reclamacion SET id_estado = %s, id_funcionario_verifica = %s, "
            "fecha_resolucion = NOW(), observaciones = %s WHERE id_reclamacion = %s",
            (nuevo_estado, datos.id_funcionario, datos.observaciones, id_reclamacion),
        )
        if rec["id_estado"] == REC_EN_VERIFICACION:
            _cambiar_estado(cur, rec["id_objeto"], OBJ_DISPONIBLE, datos.id_funcionario,
                            f"Reclamacion {id_reclamacion} {etiqueta.lower()}; vuelve a disponible")
        return {"id_reclamacion": id_reclamacion, "estado": etiqueta}

    return _transaccion(trabajo)


@router.post("/reclamaciones/{id_reclamacion}/rechazar", summary="Rechazar una reclamación")
def rechazar_reclamacion(id_reclamacion: int, datos: AccionFuncionario):
    return _cerrar_sin_entrega(id_reclamacion, datos, REC_RECHAZADA, "RECHAZADA")


@router.post("/reclamaciones/{id_reclamacion}/cancelar", summary="Registrar que el reclamante desiste")
def cancelar_reclamacion(id_reclamacion: int, datos: AccionFuncionario):
    return _cerrar_sin_entrega(id_reclamacion, datos, REC_CANCELADA, "CANCELADA")


# --------------------------------------------------------------------------
# Entregar: INSERT entrega + objeto ENTREGADO + historial + rechazar las demás
# reclamaciones pendientes del mismo objeto (RN-03, RN-05, RN-06, RN-07, RN-13)
# --------------------------------------------------------------------------
@router.post("/entregas", status_code=201, summary="Entregar un objeto")
def entregar_objeto(datos: EntregaNueva):
    def trabajo(cur):
        rec = _reclamacion_bloqueada(cur, datos.id_reclamacion)
        cur.execute(
            "INSERT INTO entrega (id_objeto, id_reclamacion, id_funcionario_entrega, id_persona_recibe, observaciones) "
            "VALUES (%s, %s, %s, %s, %s)",
            (rec["id_objeto"], datos.id_reclamacion, datos.id_funcionario_entrega,
             datos.id_persona_recibe, datos.observaciones),
        )
        id_entrega = cur.lastrowid
        _cambiar_estado(cur, rec["id_objeto"], OBJ_ENTREGADO, datos.id_funcionario_entrega,
                        f"Entregado por la reclamacion {datos.id_reclamacion}")
        cur.execute(
            "UPDATE reclamacion SET id_estado = %s, id_funcionario_verifica = %s, fecha_resolucion = NOW(), "
            "observaciones = 'Objeto entregado a otro reclamante con propiedad verificada' "
            "WHERE id_objeto = %s AND id_estado = %s",
            (REC_RECHAZADA, datos.id_funcionario_entrega, rec["id_objeto"], REC_PENDIENTE),
        )
        return {"id_entrega": id_entrega, "id_objeto": rec["id_objeto"], "pendientes_rechazadas": cur.rowcount}

    return _transaccion(trabajo)


# --------------------------------------------------------------------------
# Extensión A: reporte de pérdida y cruce con objetos
# --------------------------------------------------------------------------
@router.post("/reportes", status_code=201, summary="Registrar un reporte de pérdida")
def registrar_reporte(datos: ReporteNuevo):
    def trabajo(cur):
        cur.execute(
            "INSERT INTO reporte_perdida (id_persona, id_tipo, id_lugar, descripcion, fecha_perdida) "
            "VALUES (%s, %s, %s, %s, %s)",
            (datos.id_persona, datos.id_tipo, datos.id_lugar, datos.descripcion, datos.fecha_perdida),
        )
        return {"id_reporte": cur.lastrowid}

    return _transaccion(trabajo)


@router.post("/coincidencias", status_code=201, summary="Cruzar un reporte con un objeto")
def registrar_coincidencia(datos: CoincidenciaNueva):
    def trabajo(cur):
        cur.execute(
            "INSERT INTO coincidencia (id_reporte, id_objeto, id_funcionario, resultado, observaciones) "
            "VALUES (%s, %s, %s, %s, %s)",
            (datos.id_reporte, datos.id_objeto, datos.id_funcionario, datos.resultado, datos.observaciones),
        )
        if datos.resultado != "DESCARTADA":
            cur.execute(
                "UPDATE reporte_perdida SET id_estado = 2 WHERE id_reporte = %s AND id_estado = 1",
                (datos.id_reporte,),
            )
        return {"id_reporte": datos.id_reporte, "id_objeto": datos.id_objeto, "resultado": datos.resultado}

    return _transaccion(trabajo)


# --------------------------------------------------------------------------
# Extensión C: disposición final = superclase + subclase + estado + historial
# (RN-25, RN-26, RN-27)
# --------------------------------------------------------------------------
@router.post("/disposiciones", status_code=201, summary="Registrar la disposición final de un objeto")
def disponer_objeto(datos: DisposicionNueva):
    requeridos = {
        "DONACION": ("entidad_beneficiaria", "nit_beneficiaria"),
        "DESTRUCCION": ("metodo", "numero_acta"),
        "ENTREGA_AUTORIDAD": ("autoridad", "numero_oficio"),
    }[datos.tipo_disposicion]
    faltan = [campo for campo in requeridos if not getattr(datos, campo)]
    if faltan:
        raise HTTPException(status_code=422, detail=f"RN-27: faltan los campos {', '.join(faltan)}")

    def trabajo(cur):
        cur.execute(
            "INSERT INTO disposicion_final (id_objeto, id_funcionario_autoriza, tipo_disposicion, observaciones) "
            "VALUES (%s, %s, %s, %s)",
            (datos.id_objeto, datos.id_funcionario_autoriza, datos.tipo_disposicion, datos.observaciones),
        )
        id_disposicion = cur.lastrowid
        if datos.tipo_disposicion == "DONACION":
            cur.execute(
                "INSERT INTO donacion (id_disposicion, entidad_beneficiaria, nit_beneficiaria) VALUES (%s, %s, %s)",
                (id_disposicion, datos.entidad_beneficiaria, datos.nit_beneficiaria),
            )
        elif datos.tipo_disposicion == "DESTRUCCION":
            cur.execute(
                "INSERT INTO destruccion (id_disposicion, metodo, numero_acta) VALUES (%s, %s, %s)",
                (id_disposicion, datos.metodo, datos.numero_acta),
            )
        else:
            cur.execute(
                "INSERT INTO entrega_autoridad (id_disposicion, autoridad, numero_oficio) VALUES (%s, %s, %s)",
                (id_disposicion, datos.autoridad, datos.numero_oficio),
            )
        _cambiar_estado(cur, datos.id_objeto, OBJ_DISPUESTO, datos.id_funcionario_autoriza,
                        f"Plazo vencido sin reclamar: {datos.tipo_disposicion.lower()}")
        return {"id_disposicion": id_disposicion}

    return _transaccion(trabajo)
