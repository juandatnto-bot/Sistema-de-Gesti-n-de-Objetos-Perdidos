"""Consultas de solo lectura. Un endpoint por consulta de db/04_consultas.sql.

El SQL es el mismo del archivo de consultas; las variables @... se cambiaron
por parámetros %s. El código de cada consulta (Q01, QA1, …) está en el
resumen del endpoint para poder ubicarla en 04_consultas.sql.
"""

from datetime import date

from fastapi import APIRouter, HTTPException

from .db import fetch_all

publico = APIRouter(tags=["Catálogo público"])
interno = APIRouter(prefix="/consultas", tags=["Consultas internas"])
catalogos = APIRouter(tags=["Catálogos"])


# ==========================================================================
# Catálogo público (RN-30): solo columnas públicas, vía v_catalogo_publico
# ==========================================================================
@publico.get("/catalogo", summary="Q09 · Buscar en el catálogo público")
def buscar_catalogo(
    fecha_desde: date | None = None,
    fecha_hasta: date | None = None,
    tipo: str | None = None,
    texto: str | None = None,
    lugar: str | None = None,
    estado: str | None = None,
):
    # Cada filtro es opcional: (%s IS NULL OR condición). El SQL es fijo y
    # los valores van siempre como parámetros.
    patron = f"%{texto}%" if texto else None
    return fetch_all(
        """
        SELECT id_objeto, tipo, descripcion_publica, fecha_hallazgo, lugar, edificio, foto_url, estado
        FROM v_catalogo_publico
        WHERE (%s IS NULL OR fecha_hallazgo >= %s)
          AND (%s IS NULL OR fecha_hallazgo < DATE_ADD(%s, INTERVAL 1 DAY))
          AND (%s IS NULL OR tipo = %s)
          AND (%s IS NULL OR descripcion_publica LIKE %s)
          AND (%s IS NULL OR lugar = %s)
          AND (%s IS NULL OR estado = %s)
        ORDER BY fecha_hallazgo DESC
        """,
        (fecha_desde, fecha_desde, fecha_hasta, fecha_hasta, tipo, tipo,
         patron, patron, lugar, lugar, estado, estado),
    )


@publico.get("/catalogo/{id_objeto}/preguntas", summary="Preguntas de rasgos ocultos (sin respuestas)")
def preguntas_objeto(id_objeto: int):
    filas = fetch_all(
        """
        SELECT ro.numero_rasgo, ro.pregunta
        FROM rasgo_oculto ro
        JOIN objeto o ON o.id_objeto = ro.id_objeto
        WHERE ro.id_objeto = %s AND o.id_estado IN (1, 2)
        ORDER BY ro.numero_rasgo
        """,
        (id_objeto,),
    )
    if not filas:
        raise HTTPException(status_code=404, detail="El objeto no existe o ya no está en custodia")
    return filas


# ==========================================================================
# Catálogos de apoyo para los formularios
# ==========================================================================
@catalogos.get("/tipos", summary="Tipos de objeto")
def listar_tipos():
    return fetch_all("SELECT id_tipo, nombre, plazo_disposicion_dias FROM tipo_objeto ORDER BY nombre")


@catalogos.get("/lugares", summary="Lugares del campus")
def listar_lugares():
    return fetch_all("SELECT id_lugar, nombre, edificio FROM lugar ORDER BY nombre")


@catalogos.get("/funcionarios", summary="Funcionarios activos")
def listar_funcionarios():
    return fetch_all(
        """
        SELECT f.id_persona, p.nombres, p.apellidos, f.cargo
        FROM funcionario f JOIN persona p ON p.id_persona = f.id_persona
        WHERE f.activo = 1
        ORDER BY p.nombres
        """
    )


@catalogos.get("/personas", summary="Personas registradas (uso interno)")
def listar_personas():
    return fetch_all(
        "SELECT id_persona, tipo_documento, numero_documento, nombres, apellidos, correo, telefono "
        "FROM persona ORDER BY apellidos, nombres"
    )


# ==========================================================================
# Consultas obligatorias del enunciado
# ==========================================================================
@interno.get("/disponibles", summary="Q01 · Objetos disponibles")
def objetos_disponibles():
    return fetch_all(
        """
        SELECT o.id_objeto, t.nombre AS tipo, o.descripcion_publica, o.fecha_hallazgo,
               l.nombre AS lugar, l.edificio
        FROM objeto o
        JOIN tipo_objeto t ON t.id_tipo  = o.id_tipo
        JOIN lugar       l ON l.id_lugar = o.id_lugar
        WHERE o.id_estado = 1
        ORDER BY o.fecha_hallazgo DESC
        """
    )


@interno.get("/registrados", summary="Q02 · Objetos registrados en una fecha")
def registrados_en_fecha(fecha: date):
    return fetch_all(
        """
        SELECT o.id_objeto, t.nombre AS tipo, o.descripcion_publica, o.fecha_registro,
               CONCAT(p.nombres, ' ', p.apellidos) AS registrado_por
        FROM objeto o
        JOIN tipo_objeto t ON t.id_tipo    = o.id_tipo
        JOIN persona     p ON p.id_persona = o.id_funcionario_registro
        WHERE o.fecha_registro BETWEEN CONCAT(%s, ' 00:00:00') AND CONCAT(%s, ' 23:59:59')
        ORDER BY o.fecha_registro
        """,
        (fecha, fecha),
    )


@interno.get("/por-tipo", summary="Q03 · Objetos de un tipo")
def objetos_por_tipo(tipo: str):
    return fetch_all(
        """
        SELECT o.id_objeto, o.descripcion_publica, o.fecha_hallazgo, e.codigo AS estado
        FROM objeto o
        JOIN tipo_objeto   t ON t.id_tipo   = o.id_tipo
        JOIN estado_objeto e ON e.id_estado = o.id_estado
        WHERE t.nombre = %s
        ORDER BY o.fecha_hallazgo
        """,
        (tipo,),
    )


@interno.get("/resumen-tipo-estado", summary="Q03b · Cantidad por tipo y estado")
def resumen_tipo_estado():
    return fetch_all(
        """
        SELECT t.nombre AS tipo, e.codigo AS estado, COUNT(*) AS cantidad
        FROM objeto o
        JOIN tipo_objeto   t ON t.id_tipo   = o.id_tipo
        JOIN estado_objeto e ON e.id_estado = o.id_estado
        GROUP BY t.nombre, e.codigo
        ORDER BY t.nombre, e.codigo
        """
    )


@interno.get("/entregados", summary="Q04 · Objetos entregados")
def objetos_entregados():
    return fetch_all(
        """
        SELECT o.id_objeto, t.nombre AS tipo, o.descripcion_publica,
               en.id_reclamacion AS reclamacion_aprobada,
               CONCAT(pr.nombres, ' ', pr.apellidos) AS reclamante,
               CONCAT(pe.nombres, ' ', pe.apellidos) AS recibio,
               CONCAT(pf.nombres, ' ', pf.apellidos) AS entrego,
               en.fecha_entrega
        FROM entrega en
        JOIN objeto      o  ON o.id_objeto      = en.id_objeto
        JOIN tipo_objeto t  ON t.id_tipo        = o.id_tipo
        JOIN reclamacion r  ON r.id_reclamacion = en.id_reclamacion
        JOIN persona     pr ON pr.id_persona    = r.id_persona
        JOIN persona     pe ON pe.id_persona    = en.id_persona_recibe
        JOIN persona     pf ON pf.id_persona    = en.id_funcionario_entrega
        ORDER BY en.fecha_entrega
        """
    )


@interno.get("/reclamaciones-pendientes", summary="Q05 · Reclamaciones pendientes")
def reclamaciones_pendientes():
    return fetch_all(
        """
        SELECT r.id_reclamacion, r.id_objeto, o.descripcion_publica AS objeto,
               CONCAT(p.nombres, ' ', p.apellidos) AS reclamante,
               r.fecha_solicitud, DATEDIFF(NOW(), r.fecha_solicitud) AS dias_esperando
        FROM reclamacion r
        JOIN persona p ON p.id_persona = r.id_persona
        JOIN objeto  o ON o.id_objeto  = r.id_objeto
        WHERE r.id_estado = 1
        ORDER BY r.fecha_solicitud
        """
    )


@interno.get("/reclamaciones-abiertas", summary="Q05b · Reclamaciones abiertas (bandeja del funcionario)")
def reclamaciones_abiertas():
    return fetch_all(
        """
        SELECT r.id_reclamacion, r.id_objeto, o.descripcion_publica AS objeto, e.codigo AS estado,
               CONCAT(p.nombres, ' ', p.apellidos) AS reclamante, r.id_persona, r.fecha_solicitud
        FROM reclamacion r
        JOIN estado_reclamacion e ON e.id_estado  = r.id_estado
        JOIN persona            p ON p.id_persona = r.id_persona
        JOIN objeto             o ON o.id_objeto  = r.id_objeto
        WHERE r.id_estado IN (1, 2)
           OR (r.id_estado = 3
               AND NOT EXISTS (SELECT 1 FROM entrega en WHERE en.id_reclamacion = r.id_reclamacion))
        ORDER BY r.id_estado DESC, r.fecha_solicitud
        """
    )


@interno.get("/tiempo-sin-reclamar", summary="Q06 · Tiempo que cada objeto permaneció sin reclamar")
def tiempo_sin_reclamar():
    return fetch_all(
        """
        SELECT o.id_objeto, t.nombre AS tipo, e.codigo AS estado, o.fecha_hallazgo,
               pr.primera_reclamacion,
               DATEDIFF(COALESCE(pr.primera_reclamacion, d.fecha_disposicion, NOW()),
                        o.fecha_hallazgo) AS dias_sin_reclamar,
               IF(pr.primera_reclamacion IS NULL, 'NUNCA RECLAMADO', 'RECLAMADO') AS situacion
        FROM objeto o
        JOIN tipo_objeto   t ON t.id_tipo   = o.id_tipo
        JOIN estado_objeto e ON e.id_estado = o.id_estado
        LEFT JOIN (SELECT id_objeto, MIN(fecha_solicitud) AS primera_reclamacion
                     FROM reclamacion GROUP BY id_objeto) pr ON pr.id_objeto = o.id_objeto
        LEFT JOIN disposicion_final d ON d.id_objeto = o.id_objeto
        ORDER BY dias_sin_reclamar DESC
        """
    )


@interno.get("/promedio-hasta-entrega", summary="Q06b · Días promedio hasta la entrega, por tipo")
def promedio_hasta_entrega():
    return fetch_all(
        """
        SELECT t.nombre AS tipo, COUNT(*) AS entregados,
               ROUND(AVG(TIMESTAMPDIFF(HOUR, o.fecha_hallazgo, en.fecha_entrega)) / 24, 1)
                 AS dias_promedio_hasta_entrega
        FROM objeto o
        JOIN entrega     en ON en.id_objeto = o.id_objeto
        JOIN tipo_objeto t  ON t.id_tipo    = o.id_tipo
        GROUP BY t.nombre
        ORDER BY dias_promedio_hasta_entrega DESC
        """
    )


@interno.get("/tipos-frecuentes", summary="Q07 · Objetos que se pierden con mayor frecuencia")
def tipos_frecuentes():
    return fetch_all(
        """
        SELECT t.nombre AS tipo, COUNT(*) AS veces_encontrado
        FROM objeto o JOIN tipo_objeto t ON t.id_tipo = o.id_tipo
        GROUP BY t.nombre
        ORDER BY veces_encontrado DESC, t.nombre
        """
    )


@interno.get("/lugares-frecuentes", summary="Q07b · Lugares donde más se encuentran objetos")
def lugares_frecuentes():
    return fetch_all(
        """
        SELECT l.nombre AS lugar, l.edificio, COUNT(*) AS objetos_hallados
        FROM objeto o JOIN lugar l ON l.id_lugar = o.id_lugar
        GROUP BY l.id_lugar, l.nombre, l.edificio
        ORDER BY objetos_hallados DESC, l.nombre
        """
    )


@interno.get("/recuperados", summary="Q08 · Cuántos objetos se recuperaron")
def objetos_recuperados():
    return fetch_all(
        """
        SELECT (SELECT COUNT(*) FROM entrega) AS recuperados,
               (SELECT COUNT(*) FROM objeto)  AS registrados,
               ROUND(100 * (SELECT COUNT(*) FROM entrega) / (SELECT COUNT(*) FROM objeto), 1)
                 AS porcentaje_recuperacion
        """
    )[0]


# ==========================================================================
# Consultas de apoyo
# ==========================================================================
@interno.get("/objetos/{id_objeto}/reclamaciones", summary="Q10 · Historial de reclamaciones de un objeto")
def historial_reclamaciones(id_objeto: int):
    return fetch_all(
        """
        SELECT r.id_reclamacion, CONCAT(p.nombres, ' ', p.apellidos) AS reclamante,
               e.codigo AS estado, r.fecha_solicitud,
               CONCAT(f.nombres, ' ', f.apellidos) AS resuelta_por,
               r.fecha_resolucion, en.fecha_entrega
        FROM reclamacion r
        JOIN persona            p  ON p.id_persona      = r.id_persona
        JOIN estado_reclamacion e  ON e.id_estado       = r.id_estado
        LEFT JOIN persona       f  ON f.id_persona      = r.id_funcionario_verifica
        LEFT JOIN entrega       en ON en.id_reclamacion = r.id_reclamacion
        WHERE r.id_objeto = %s
        ORDER BY r.fecha_solicitud
        """,
        (id_objeto,),
    )


@interno.get("/objetos/{id_objeto}/historial", summary="Q11 · Historial de estados de un objeto")
def historial_estados(id_objeto: int):
    return fetch_all(
        """
        SELECT h.numero_secuencia, e.codigo AS estado,
               CONCAT(p.nombres, ' ', p.apellidos) AS funcionario, h.fecha_cambio, h.motivo
        FROM historial_estado h
        JOIN estado_objeto e ON e.id_estado  = h.id_estado
        JOIN persona       p ON p.id_persona = h.id_funcionario
        WHERE h.id_objeto = %s
        ORDER BY h.numero_secuencia
        """,
        (id_objeto,),
    )


@interno.get("/nunca-reclamados", summary="Q12 · Objetos nunca reclamados (diferencia)")
def nunca_reclamados():
    return fetch_all(
        """
        SELECT o.id_objeto, o.descripcion_publica, o.fecha_hallazgo
        FROM objeto o
        WHERE o.id_objeto NOT IN (SELECT r.id_objeto FROM reclamacion r)
        ORDER BY o.fecha_hallazgo
        """
    )


@interno.get("/personas-con-actividad", summary="Q13 · Personas que reclamaron o reportaron (unión)")
def personas_con_actividad():
    return fetch_all(
        """
        SELECT DISTINCT u.id_persona, CONCAT(p.nombres, ' ', p.apellidos) AS persona
        FROM (SELECT id_persona FROM reclamacion
              UNION
              SELECT id_persona FROM reporte_perdida) u
        JOIN persona p ON p.id_persona = u.id_persona
        ORDER BY u.id_persona
        """
    )


@interno.get("/funcionarios-solicitantes", summary="Q14 · Funcionarios que también son solicitantes")
def funcionarios_solicitantes():
    return fetch_all(
        """
        SELECT p.id_persona, CONCAT(p.nombres, ' ', p.apellidos) AS persona, f.cargo, s.programa
        FROM funcionario f
        JOIN solicitante s ON s.id_persona = f.id_persona
        JOIN persona     p ON p.id_persona = f.id_persona
        """
    )


# ==========================================================================
# Extensión A — reportes de pérdida
# ==========================================================================
@interno.get("/reportes-candidatos", summary="QA1 · Reportes abiertos con objetos candidatos sin cruzar")
def reportes_candidatos():
    return fetch_all(
        """
        SELECT rp.id_reporte, CONCAT(p.nombres, ' ', p.apellidos) AS reportado_por,
               rp.descripcion AS lo_que_perdio, rp.fecha_perdida,
               o.id_objeto AS objeto_candidato, o.descripcion_interna AS descripcion_objeto,
               o.fecha_hallazgo
        FROM reporte_perdida rp
        JOIN persona p ON p.id_persona = rp.id_persona
        JOIN objeto  o ON o.id_tipo    = rp.id_tipo
        WHERE rp.id_estado = 1
          AND o.id_estado IN (1, 2)
          AND o.fecha_hallazgo >= rp.fecha_perdida
          AND (rp.id_lugar IS NULL OR rp.id_lugar = o.id_lugar)
          AND NOT EXISTS (SELECT 1 FROM coincidencia c
                           WHERE c.id_reporte = rp.id_reporte AND c.id_objeto = o.id_objeto)
        ORDER BY rp.id_reporte, o.fecha_hallazgo
        """
    )


@interno.get("/cruces", summary="QA2 · Cruces entre reportes y objetos")
def cruces():
    return fetch_all(
        """
        SELECT c.id_reporte, er.codigo AS estado_reporte, c.id_objeto, eo.codigo AS estado_objeto,
               c.resultado, CONCAT(f.nombres, ' ', f.apellidos) AS cruzado_por, c.fecha_cruce
        FROM coincidencia c
        JOIN reporte_perdida rp ON rp.id_reporte = c.id_reporte
        JOIN estado_reporte  er ON er.id_estado  = rp.id_estado
        JOIN objeto          o  ON o.id_objeto   = c.id_objeto
        JOIN estado_objeto   eo ON eo.id_estado  = o.id_estado
        JOIN persona         f  ON f.id_persona  = c.id_funcionario
        ORDER BY c.id_reporte, c.id_objeto
        """
    )


@interno.get("/reportes-por-estado", summary="QA3 · Reportes por estado")
def reportes_por_estado():
    return fetch_all(
        """
        SELECT e.codigo AS estado, COUNT(r.id_reporte) AS reportes
        FROM estado_reporte e
        LEFT JOIN reporte_perdida r ON r.id_estado = e.id_estado
        GROUP BY e.id_estado, e.codigo
        ORDER BY e.id_estado
        """
    )


# ==========================================================================
# Extensión B — verificación con rasgos ocultos
# ==========================================================================
@interno.get("/reclamaciones/{id_reclamacion}/verificacion", summary="QB1 · Hoja de verificación (interna)")
def hoja_verificacion(id_reclamacion: int):
    return fetch_all(
        """
        SELECT ro.numero_rasgo, ro.pregunta, ro.respuesta_secreta, rr.respuesta_dada, rr.coincide
        FROM reclamacion r
        JOIN rasgo_oculto ro ON ro.id_objeto = r.id_objeto
        LEFT JOIN respuesta_rasgo rr ON rr.id_reclamacion = r.id_reclamacion
                                    AND rr.numero_rasgo   = ro.numero_rasgo
        WHERE r.id_reclamacion = %s
        ORDER BY ro.numero_rasgo
        """,
        (id_reclamacion,),
    )


@interno.get("/avance-verificacion", summary="QB2 · Avance de la verificación por reclamación")
def avance_verificacion():
    return fetch_all(
        """
        SELECT r.id_reclamacion, r.id_objeto, e.codigo AS estado,
               COUNT(ro.numero_rasgo) AS rasgos,
               SUM(rr.coincide = 1) AS coinciden,
               SUM(rr.coincide = 0) AS no_coinciden,
               SUM(rr.id_reclamacion IS NOT NULL AND rr.coincide IS NULL) AS sin_evaluar
        FROM reclamacion r
        JOIN estado_reclamacion e  ON e.id_estado  = r.id_estado
        JOIN rasgo_oculto       ro ON ro.id_objeto = r.id_objeto
        LEFT JOIN respuesta_rasgo rr ON rr.id_reclamacion = r.id_reclamacion
                                    AND rr.numero_rasgo   = ro.numero_rasgo
        GROUP BY r.id_reclamacion, r.id_objeto, e.codigo
        ORDER BY r.id_reclamacion
        """
    )


# ==========================================================================
# Extensión C — disposición final
# ==========================================================================
@interno.get("/plazo-vencido", summary="QC1 · Objetos con plazo vencido (candidatos a disposición)")
def plazo_vencido():
    return fetch_all(
        """
        SELECT o.id_objeto, t.nombre AS tipo, o.descripcion_publica, o.fecha_hallazgo,
               t.plazo_disposicion_dias AS plazo_dias,
               DATE_ADD(o.fecha_hallazgo, INTERVAL t.plazo_disposicion_dias DAY) AS fecha_limite,
               DATEDIFF(NOW(), DATE_ADD(o.fecha_hallazgo, INTERVAL t.plazo_disposicion_dias DAY))
                 AS dias_vencido
        FROM objeto o
        JOIN tipo_objeto t ON t.id_tipo = o.id_tipo
        WHERE o.id_estado = 1
          AND DATE_ADD(o.fecha_hallazgo, INTERVAL t.plazo_disposicion_dias DAY) <= NOW()
        ORDER BY dias_vencido DESC
        """
    )


@interno.get("/disposiciones", summary="QC2 · Disposiciones con el detalle de su subclase")
def disposiciones():
    return fetch_all(
        """
        SELECT d.id_disposicion, d.id_objeto, o.descripcion_publica, d.tipo_disposicion,
               d.fecha_disposicion, CONCAT(f.nombres, ' ', f.apellidos) AS autorizado_por,
               COALESCE(dn.entidad_beneficiaria, ea.autoridad, ds.metodo) AS destino_o_metodo,
               COALESCE(dn.nit_beneficiaria, ea.numero_oficio, ds.numero_acta) AS soporte
        FROM disposicion_final d
        JOIN objeto  o ON o.id_objeto  = d.id_objeto
        JOIN persona f ON f.id_persona = d.id_funcionario_autoriza
        LEFT JOIN donacion          dn ON dn.id_disposicion = d.id_disposicion
        LEFT JOIN destruccion       ds ON ds.id_disposicion = d.id_disposicion
        LEFT JOIN entrega_autoridad ea ON ea.id_disposicion = d.id_disposicion
        ORDER BY d.fecha_disposicion
        """
    )


@interno.get("/disposiciones-por-tipo", summary="QC3 · Plazo y disposiciones por tipo de objeto")
def disposiciones_por_tipo():
    return fetch_all(
        """
        SELECT t.nombre AS tipo, t.plazo_disposicion_dias AS plazo_dias,
               COUNT(d.id_disposicion) AS dispuestos
        FROM tipo_objeto t
        LEFT JOIN objeto            o ON o.id_tipo   = t.id_tipo
        LEFT JOIN disposicion_final d ON d.id_objeto = o.id_objeto
        GROUP BY t.id_tipo, t.nombre, t.plazo_disposicion_dias
        ORDER BY dispuestos DESC, t.nombre
        """
    )
