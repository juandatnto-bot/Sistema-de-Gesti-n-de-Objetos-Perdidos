-- =============================================================================
-- Sistema de Gestión de Objetos Perdidos — UTP · Bases de Datos TS4B4
-- 04_consultas.sql — Consultas obligatorias del enunciado y de las extensiones.
--
-- Cada consulta tiene:
--   * Qué pregunta responde.
--   * Su expresión en álgebra relacional (Unidad 5), cuando aplica.
--   * El SQL comentado.
--
-- Notación del álgebra relacional:
--   σ selección · π proyección · ⋈ reunión natural/theta · ⟕ reunión externa izq.
--   ∪ unión · − diferencia · × producto cartesiano · ρ renombrar
--   γ agrupación con agregación (extensión del álgebra: γ atributos; función)
--
-- Los parámetros se fijan con variables de sesión (SET @...) para que el
-- profesor pueda cambiarlos y volver a ejecutar.
-- Cada bloque empieza con una etiqueta "-- [Qxx]" y es independiente.
-- =============================================================================

USE objetos_perdidos;

-- =============================================================================
-- PARTE 1 — CONSULTAS OBLIGATORIAS DEL ENUNCIADO
-- =============================================================================

-- [Q01] Objetos disponibles
-- Objetos en estado DISPONIBLE (id_estado = 1), con su información pública.
-- Álgebra:
--   π id_objeto, tipo, descripcion_publica, fecha_hallazgo, lugar, edificio (
--     σ id_estado = 1 ( objeto ⋈ tipo_objeto ⋈ lugar ) )
SELECT o.id_objeto,
       t.nombre            AS tipo,
       o.descripcion_publica,
       o.fecha_hallazgo,
       l.nombre            AS lugar,
       l.edificio
FROM objeto o
JOIN tipo_objeto t ON t.id_tipo  = o.id_tipo
JOIN lugar       l ON l.id_lugar = o.id_lugar
WHERE o.id_estado = 1                       -- DISPONIBLE
ORDER BY o.fecha_hallazgo DESC;

-- [Q02] Objetos registrados en una fecha
-- Se usa BETWEEN sobre el día completo, en lugar de DATE(fecha_registro), para
-- que la condición pueda aprovechar un índice sobre la columna.
-- Álgebra:
--   π id_objeto, tipo, descripcion_publica, fecha_registro, registrado_por (
--     σ fecha_registro ≥ '2026-11-05 00:00:00' ∧ fecha_registro ≤ '2026-11-05 23:59:59' (
--       objeto ⋈ tipo_objeto ⋈ (objeto.id_funcionario_registro = persona.id_persona) persona ) )
SET @fecha := '2026-11-05';
SELECT o.id_objeto,
       t.nombre                                  AS tipo,
       o.descripcion_publica,
       o.fecha_registro,
       CONCAT(p.nombres, ' ', p.apellidos)       AS registrado_por
FROM objeto o
JOIN tipo_objeto t ON t.id_tipo     = o.id_tipo
JOIN persona     p ON p.id_persona  = o.id_funcionario_registro
WHERE o.fecha_registro BETWEEN CONCAT(@fecha, ' 00:00:00') AND CONCAT(@fecha, ' 23:59:59')
ORDER BY o.fecha_registro;

-- [Q03] Objetos por tipo
-- Todos los objetos de un tipo dado, en cualquier estado (vista interna).
-- Álgebra:
--   π id_objeto, descripcion_publica, fecha_hallazgo, estado (
--     σ tipo_objeto.nombre = 'Celular' ( objeto ⋈ tipo_objeto ⋈ estado_objeto ) )
SET @tipo := 'Celular';
SELECT o.id_objeto,
       o.descripcion_publica,
       o.fecha_hallazgo,
       e.codigo AS estado
FROM objeto o
JOIN tipo_objeto   t ON t.id_tipo   = o.id_tipo
JOIN estado_objeto e ON e.id_estado = o.id_estado
WHERE t.nombre = @tipo
ORDER BY o.fecha_hallazgo;

-- [Q03b] Cantidad de objetos por tipo y estado (resumen)
-- Álgebra:  γ tipo, estado; COUNT(id_objeto) ( objeto ⋈ tipo_objeto ⋈ estado_objeto )
SELECT t.nombre       AS tipo,
       e.codigo       AS estado,
       COUNT(*)       AS cantidad
FROM objeto o
JOIN tipo_objeto   t ON t.id_tipo   = o.id_tipo
JOIN estado_objeto e ON e.id_estado = o.id_estado
GROUP BY t.nombre, e.codigo
ORDER BY t.nombre, e.codigo;

-- [Q04] Objetos entregados
-- Con la reclamación aprobada, quién entregó, quién recibió y en qué fecha
-- (reglas "se conserva quién entregó y quién recibió").
-- Álgebra:
--   π id_objeto, tipo, id_reclamacion, reclamante, recibio, entrego, fecha_entrega (
--     entrega ⋈ objeto ⋈ tipo_objeto ⋈ reclamacion
--             ⋈ ρ pr(persona) ⋈ ρ pe(persona) ⋈ ρ pf(persona) )
SELECT o.id_objeto,
       t.nombre                                   AS tipo,
       o.descripcion_publica,
       en.id_reclamacion                          AS reclamacion_aprobada,
       CONCAT(pr.nombres, ' ', pr.apellidos)      AS reclamante,
       CONCAT(pe.nombres, ' ', pe.apellidos)      AS recibio,
       CONCAT(pf.nombres, ' ', pf.apellidos)      AS entrego,
       en.fecha_entrega
FROM entrega en
JOIN objeto      o  ON o.id_objeto       = en.id_objeto
JOIN tipo_objeto t  ON t.id_tipo         = o.id_tipo
JOIN reclamacion r  ON r.id_reclamacion  = en.id_reclamacion
JOIN persona     pr ON pr.id_persona     = r.id_persona
JOIN persona     pe ON pe.id_persona     = en.id_persona_recibe
JOIN persona     pf ON pf.id_persona     = en.id_funcionario_entrega
ORDER BY en.fecha_entrega;

-- [Q05] Reclamaciones pendientes
-- Reclamaciones en estado PENDIENTE: nadie las ha revisado todavía.
-- Álgebra:
--   π id_reclamacion, id_objeto, reclamante, fecha_solicitud (
--     σ id_estado = 1 ( reclamacion ⋈ persona ⋈ objeto ) )
SELECT r.id_reclamacion,
       r.id_objeto,
       o.descripcion_publica                      AS objeto,
       CONCAT(p.nombres, ' ', p.apellidos)        AS reclamante,
       r.fecha_solicitud,
       DATEDIFF(NOW(), r.fecha_solicitud)         AS dias_esperando
FROM reclamacion r
JOIN persona p ON p.id_persona = r.id_persona
JOIN objeto  o ON o.id_objeto  = r.id_objeto
WHERE r.id_estado = 1                        -- PENDIENTE
ORDER BY r.fecha_solicitud;

-- [Q05b] Reclamaciones abiertas: PENDIENTE, EN_VERIFICACION o APROBADA sin entrega
-- Es la bandeja de trabajo del funcionario (verificar y entregar).
-- Álgebra:
--   A ← σ id_estado ∈ {1,2} ( reclamacion )
--   B ← π atributos(reclamacion) ( σ id_estado = 3 ( reclamacion ) )
--       − π atributos(reclamacion) ( reclamacion ⋈ entrega )
--   π id_reclamacion, id_objeto, estado, reclamante, fecha_solicitud (
--     (A ∪ B) ⋈ estado_reclamacion ⋈ persona ⋈ objeto )
SELECT r.id_reclamacion,
       r.id_objeto,
       o.descripcion_publica                      AS objeto,
       e.codigo                                   AS estado,
       CONCAT(p.nombres, ' ', p.apellidos)        AS reclamante,
       r.id_persona,
       r.fecha_solicitud
FROM reclamacion r
JOIN estado_reclamacion e ON e.id_estado  = r.id_estado
JOIN persona            p ON p.id_persona = r.id_persona
JOIN objeto             o ON o.id_objeto  = r.id_objeto
WHERE r.id_estado IN (1, 2)
   OR (r.id_estado = 3
       AND NOT EXISTS (SELECT 1 FROM entrega en WHERE en.id_reclamacion = r.id_reclamacion))
ORDER BY r.id_estado DESC, r.fecha_solicitud;

-- [Q06] Tiempo que cada objeto permaneció sin reclamar
-- Días desde el hallazgo hasta la PRIMERA reclamación. Si nunca se reclamó,
-- hasta la disposición final o, si sigue en custodia, hasta hoy.
-- dias_sin_reclamar es el atributo DERIVADO del modelo ER (no se almacena).
-- Álgebra:
--   R ← γ id_objeto; MIN(fecha_solicitud)→primera ( reclamacion )
--   π id_objeto, tipo, estado, dias_sin_reclamar (
--     objeto ⋈ tipo_objeto ⋈ estado_objeto ⟕ R ⟕ disposicion_final )
SELECT o.id_objeto,
       t.nombre                                            AS tipo,
       e.codigo                                            AS estado,
       o.fecha_hallazgo,
       pr.primera_reclamacion,
       DATEDIFF(COALESCE(pr.primera_reclamacion, d.fecha_disposicion, NOW()),
                o.fecha_hallazgo)                          AS dias_sin_reclamar,
       IF(pr.primera_reclamacion IS NULL, 'NUNCA RECLAMADO', 'RECLAMADO') AS situacion
FROM objeto o
JOIN tipo_objeto   t ON t.id_tipo   = o.id_tipo
JOIN estado_objeto e ON e.id_estado = o.id_estado
LEFT JOIN (SELECT id_objeto, MIN(fecha_solicitud) AS primera_reclamacion
             FROM reclamacion
            GROUP BY id_objeto) pr ON pr.id_objeto = o.id_objeto
LEFT JOIN disposicion_final d ON d.id_objeto = o.id_objeto
ORDER BY dias_sin_reclamar DESC;

-- [Q06b] Tiempo promedio en custodia hasta la entrega, por tipo
-- Álgebra:  γ tipo; AVG(fecha_entrega − fecha_hallazgo) ( objeto ⋈ entrega ⋈ tipo_objeto )
SELECT t.nombre                                                  AS tipo,
       COUNT(*)                                                  AS entregados,
       ROUND(AVG(TIMESTAMPDIFF(HOUR, o.fecha_hallazgo, en.fecha_entrega)) / 24, 1)
                                                                 AS dias_promedio_hasta_entrega
FROM objeto o
JOIN entrega     en ON en.id_objeto = o.id_objeto
JOIN tipo_objeto t  ON t.id_tipo    = o.id_tipo
GROUP BY t.nombre
ORDER BY dias_promedio_hasta_entrega DESC;

-- [Q07] Objetos que se pierden con mayor frecuencia
-- Tipos ordenados por cantidad de objetos hallados (todos los estados).
-- Álgebra:  γ tipo; COUNT(id_objeto)→cantidad ( objeto ⋈ tipo_objeto )
SELECT t.nombre    AS tipo,
       COUNT(*)    AS veces_encontrado
FROM objeto o
JOIN tipo_objeto t ON t.id_tipo = o.id_tipo
GROUP BY t.nombre
ORDER BY veces_encontrado DESC, t.nombre;

-- [Q07b] Lugares donde más se encuentran objetos
-- Álgebra:  γ lugar, edificio; COUNT(id_objeto) ( objeto ⋈ lugar )
SELECT l.nombre AS lugar,
       l.edificio,
       COUNT(*) AS objetos_hallados
FROM objeto o
JOIN lugar l ON l.id_lugar = o.id_lugar
GROUP BY l.id_lugar, l.nombre, l.edificio
ORDER BY objetos_hallados DESC, l.nombre;

-- [Q08] Cuántos objetos se recuperaron
-- Recuperado = entregado a su dueño (tiene fila en entrega).
-- Álgebra:  γ ; COUNT(id_objeto) ( entrega )   frente a   γ ; COUNT(id_objeto) ( objeto )
SELECT (SELECT COUNT(*) FROM entrega)                               AS recuperados,
       (SELECT COUNT(*) FROM objeto)                                AS registrados,
       ROUND(100 * (SELECT COUNT(*) FROM entrega)
                 / (SELECT COUNT(*) FROM objeto), 1)                AS porcentaje_recuperacion;

-- =============================================================================
-- PARTE 2 — CONSULTAS DE APOYO AL ENUNCIADO
-- =============================================================================

-- [Q09] Búsqueda pública en el catálogo (solo información pública, RN-30)
-- Filtros del enunciado: fecha aproximada, tipo, descripción, lugar y estado.
-- Sobre la vista v_catalogo_publico, que ya excluye ENTREGADO y DISPUESTO.
-- Álgebra:
--   σ fecha_hallazgo ∈ [@desde, @hasta] ∧ tipo ∈ {@tipos} ∧ descripcion_publica LIKE @texto
--     ( v_catalogo_publico )
SET @desde := '2026-10-01', @hasta := '2026-11-30', @texto := '%negr%';
SELECT id_objeto, tipo, descripcion_publica, fecha_hallazgo, lugar, edificio, estado
FROM v_catalogo_publico
WHERE fecha_hallazgo BETWEEN @desde AND CONCAT(@hasta, ' 23:59:59')
  AND tipo IN ('Celular', 'Billetera', 'Audifonos')
  AND descripcion_publica LIKE @texto
ORDER BY fecha_hallazgo DESC;

-- [Q10] Historial de reclamaciones de un objeto
-- Enunciado: "varias por objeto, cuál fue aprobada, quién autorizó la entrega y
-- en qué fecha". El objeto 1 tuvo una reclamación rechazada y una aprobada.
-- Álgebra:
--   π id_reclamacion, reclamante, estado, verificador, fecha_resolucion, fecha_entrega (
--     σ id_objeto = 1 ( reclamacion ⋈ persona ⋈ estado_reclamacion
--                       ⟕ ρ f(persona) ⟕ entrega ) )
SET @objeto := 1;
SELECT r.id_reclamacion,
       CONCAT(p.nombres, ' ', p.apellidos)        AS reclamante,
       e.codigo                                   AS estado,
       r.fecha_solicitud,
       CONCAT(f.nombres, ' ', f.apellidos)        AS resuelta_por,
       r.fecha_resolucion,
       en.fecha_entrega
FROM reclamacion r
JOIN persona            p  ON p.id_persona      = r.id_persona
JOIN estado_reclamacion e  ON e.id_estado       = r.id_estado
LEFT JOIN persona       f  ON f.id_persona      = r.id_funcionario_verifica
LEFT JOIN entrega       en ON en.id_reclamacion = r.id_reclamacion
WHERE r.id_objeto = @objeto
ORDER BY r.fecha_solicitud;

-- [Q11] Historial de estados de un objeto (entidad débil historial_estado)
-- Álgebra:  π numero_secuencia, estado, funcionario, fecha_cambio, motivo (
--             σ id_objeto = 1 ( historial_estado ⋈ estado_objeto ⋈ persona ) )
SET @objeto := 1;
SELECT h.numero_secuencia,
       e.codigo                                   AS estado,
       CONCAT(p.nombres, ' ', p.apellidos)        AS funcionario,
       h.fecha_cambio,
       h.motivo
FROM historial_estado h
JOIN estado_objeto e ON e.id_estado  = h.id_estado
JOIN persona       p ON p.id_persona = h.id_funcionario
WHERE h.id_objeto = @objeto
ORDER BY h.numero_secuencia;

-- [Q12] Objetos que nunca han sido reclamados (DIFERENCIA)
-- Álgebra:  π id_objeto ( objeto ) − π id_objeto ( reclamacion )
SELECT o.id_objeto, o.descripcion_publica, o.fecha_hallazgo
FROM objeto o
WHERE o.id_objeto NOT IN (SELECT r.id_objeto FROM reclamacion r)
ORDER BY o.fecha_hallazgo;

-- [Q13] Personas que han reclamado algo o reportado una pérdida (UNIÓN)
-- Álgebra:  π id_persona ( reclamacion ) ∪ π id_persona ( reporte_perdida )
SELECT DISTINCT u.id_persona, CONCAT(p.nombres, ' ', p.apellidos) AS persona
FROM (SELECT id_persona FROM reclamacion
      UNION
      SELECT id_persona FROM reporte_perdida) u
JOIN persona p ON p.id_persona = u.id_persona
ORDER BY u.id_persona;

-- [Q14] Personas que son a la vez funcionario y solicitante (solapamiento EER)
-- Álgebra:  π id_persona ( funcionario ) ∩ π id_persona ( solicitante )
--           ≡ π id_persona ( funcionario ⋈ solicitante )
SELECT p.id_persona, CONCAT(p.nombres, ' ', p.apellidos) AS persona,
       f.cargo, s.programa
FROM funcionario f
JOIN solicitante s ON s.id_persona = f.id_persona
JOIN persona     p ON p.id_persona = f.id_persona;

-- =============================================================================
-- PARTE 3 — EXTENSIÓN A: REPORTES DE PÉRDIDA
-- =============================================================================

-- [QA1] Reportes abiertos con objetos candidatos aún no cruzados
-- Un objeto es candidato si es del mismo tipo, se halló en la fecha de pérdida o
-- después, sigue en custodia y, si el reporte indica lugar, es el mismo lugar.
-- Álgebra:
--   C ← σ rp.id_estado = 1 ∧ o.id_estado ∈ {1,2} ∧ o.fecha_hallazgo ≥ rp.fecha_perdida
--          ∧ (rp.id_lugar IS NULL ∨ rp.id_lugar = o.id_lugar)
--          ( reporte_perdida rp ⋈ (rp.id_tipo = o.id_tipo) objeto o )
--   π id_reporte, id_objeto ( C ) − π id_reporte, id_objeto ( coincidencia )
SELECT rp.id_reporte,
       CONCAT(p.nombres, ' ', p.apellidos)   AS reportado_por,
       rp.descripcion                        AS lo_que_perdio,
       rp.fecha_perdida,
       o.id_objeto                           AS objeto_candidato,
       o.descripcion_interna                 AS descripcion_objeto,
       o.fecha_hallazgo
FROM reporte_perdida rp
JOIN persona p ON p.id_persona = rp.id_persona
JOIN objeto  o ON o.id_tipo    = rp.id_tipo
WHERE rp.id_estado = 1                                  -- ABIERTO
  AND o.id_estado IN (1, 2)                             -- en custodia
  AND o.fecha_hallazgo >= rp.fecha_perdida
  AND (rp.id_lugar IS NULL OR rp.id_lugar = o.id_lugar)
  AND NOT EXISTS (SELECT 1 FROM coincidencia c
                   WHERE c.id_reporte = rp.id_reporte AND c.id_objeto = o.id_objeto)
ORDER BY rp.id_reporte, o.fecha_hallazgo;

-- [QA2] Cruces registrados entre reportes y objetos
-- Álgebra:  π id_reporte, id_objeto, resultado, funcionario, fecha_cruce (
--             coincidencia ⋈ reporte_perdida ⋈ objeto ⋈ persona )
SELECT c.id_reporte,
       er.codigo                              AS estado_reporte,
       c.id_objeto,
       eo.codigo                              AS estado_objeto,
       c.resultado,
       CONCAT(f.nombres, ' ', f.apellidos)    AS cruzado_por,
       c.fecha_cruce
FROM coincidencia c
JOIN reporte_perdida rp ON rp.id_reporte = c.id_reporte
JOIN estado_reporte  er ON er.id_estado  = rp.id_estado
JOIN objeto          o  ON o.id_objeto   = c.id_objeto
JOIN estado_objeto   eo ON eo.id_estado  = o.id_estado
JOIN persona         f  ON f.id_persona  = c.id_funcionario
ORDER BY c.id_reporte, c.id_objeto;

-- [QA3] Reportes por estado
-- Álgebra:  γ estado; COUNT(id_reporte) ( reporte_perdida ⋈ estado_reporte )
SELECT e.codigo AS estado, COUNT(r.id_reporte) AS reportes
FROM estado_reporte e
LEFT JOIN reporte_perdida r ON r.id_estado = e.id_estado
GROUP BY e.id_estado, e.codigo
ORDER BY e.id_estado;

-- =============================================================================
-- PARTE 4 — EXTENSIÓN B: VERIFICACIÓN CON RASGOS OCULTOS
-- =============================================================================

-- [QB1] Hoja de verificación de una reclamación (uso INTERNO del funcionario)
-- Muestra cada pregunta, la respuesta secreta y lo que respondió el reclamante.
-- Álgebra:
--   π numero_rasgo, pregunta, respuesta_secreta, respuesta_dada, coincide (
--     σ id_reclamacion = 11 ( reclamacion ⋈ rasgo_oculto ⟕ respuesta_rasgo ) )
SET @reclamacion := 11;
SELECT ro.numero_rasgo,
       ro.pregunta,
       ro.respuesta_secreta,
       rr.respuesta_dada,
       CASE rr.coincide WHEN 1 THEN 'SI' WHEN 0 THEN 'NO' ELSE 'SIN EVALUAR' END AS coincide
FROM reclamacion r
JOIN rasgo_oculto ro       ON ro.id_objeto = r.id_objeto
LEFT JOIN respuesta_rasgo rr ON rr.id_reclamacion = r.id_reclamacion
                            AND rr.numero_rasgo   = ro.numero_rasgo
WHERE r.id_reclamacion = @reclamacion
ORDER BY ro.numero_rasgo;

-- [QB2] Avance de la verificación por reclamación
-- Por cada reclamación: rasgos del objeto, respuestas coincidentes, no
-- coincidentes y sin evaluar. Para aprobar, coincidentes = rasgos (RN-18).
-- Álgebra:
--   γ id_reclamacion; COUNT(numero_rasgo), SUM(coincide = 1), SUM(coincide = 0),
--     SUM(coincide IS NULL) ( reclamacion ⋈ rasgo_oculto ⟕ respuesta_rasgo )
SELECT r.id_reclamacion,
       r.id_objeto,
       e.codigo                                        AS estado,
       COUNT(ro.numero_rasgo)                          AS rasgos,
       SUM(rr.coincide = 1)                            AS coinciden,
       SUM(rr.coincide = 0)                            AS no_coinciden,
       SUM(rr.id_reclamacion IS NOT NULL AND rr.coincide IS NULL) AS sin_evaluar
FROM reclamacion r
JOIN estado_reclamacion e  ON e.id_estado  = r.id_estado
JOIN rasgo_oculto       ro ON ro.id_objeto = r.id_objeto
LEFT JOIN respuesta_rasgo rr ON rr.id_reclamacion = r.id_reclamacion
                            AND rr.numero_rasgo   = ro.numero_rasgo
GROUP BY r.id_reclamacion, r.id_objeto, e.codigo
ORDER BY r.id_reclamacion;

-- =============================================================================
-- PARTE 5 — EXTENSIÓN C: DISPOSICIÓN FINAL
-- =============================================================================

-- [QC1] Objetos con plazo vencido, candidatos a disposición final
-- DISPONIBLE y fecha_hallazgo + plazo del tipo ≤ hoy (misma condición de RN-25).
-- Álgebra:
--   π id_objeto, tipo, fecha_hallazgo, plazo, fecha_limite (
--     σ id_estado = 1 ∧ fecha_hallazgo + plazo_disposicion_dias ≤ hoy ( objeto ⋈ tipo_objeto ) )
SELECT o.id_objeto,
       t.nombre                                                       AS tipo,
       o.descripcion_publica,
       o.fecha_hallazgo,
       t.plazo_disposicion_dias                                       AS plazo_dias,
       DATE_ADD(o.fecha_hallazgo, INTERVAL t.plazo_disposicion_dias DAY) AS fecha_limite,
       DATEDIFF(NOW(), DATE_ADD(o.fecha_hallazgo, INTERVAL t.plazo_disposicion_dias DAY))
                                                                      AS dias_vencido
FROM objeto o
JOIN tipo_objeto t ON t.id_tipo = o.id_tipo
WHERE o.id_estado = 1
  AND DATE_ADD(o.fecha_hallazgo, INTERVAL t.plazo_disposicion_dias DAY) <= NOW()
ORDER BY dias_vencido DESC;

-- [QC2] Disposiciones realizadas con el detalle de su subclase (EER total y disyunta)
-- Cada disposición tiene exactamente una fila en una de las tres subclases.
-- Álgebra:
--   disposicion_final ⋈ objeto ⋈ persona ⟕ donacion ⟕ destruccion ⟕ entrega_autoridad
SELECT d.id_disposicion,
       d.id_objeto,
       o.descripcion_publica,
       d.tipo_disposicion,
       d.fecha_disposicion,
       CONCAT(f.nombres, ' ', f.apellidos)                   AS autorizado_por,
       COALESCE(dn.entidad_beneficiaria, ea.autoridad, ds.metodo)   AS destino_o_metodo,
       COALESCE(dn.nit_beneficiaria, ea.numero_oficio, ds.numero_acta) AS soporte
FROM disposicion_final d
JOIN objeto  o ON o.id_objeto  = d.id_objeto
JOIN persona f ON f.id_persona = d.id_funcionario_autoriza
LEFT JOIN donacion          dn ON dn.id_disposicion = d.id_disposicion
LEFT JOIN destruccion       ds ON ds.id_disposicion = d.id_disposicion
LEFT JOIN entrega_autoridad ea ON ea.id_disposicion = d.id_disposicion
ORDER BY d.fecha_disposicion;

-- [QC3] Plazo de disposición por tipo y cuántos objetos de cada tipo se han dispuesto
-- Álgebra:  γ tipo, plazo; COUNT(id_disposicion) ( tipo_objeto ⟕ objeto ⟕ disposicion_final )
SELECT t.nombre                  AS tipo,
       t.plazo_disposicion_dias  AS plazo_dias,
       COUNT(d.id_disposicion)   AS dispuestos
FROM tipo_objeto t
LEFT JOIN objeto            o ON o.id_tipo   = t.id_tipo
LEFT JOIN disposicion_final d ON d.id_objeto = o.id_objeto
GROUP BY t.id_tipo, t.nombre, t.plazo_disposicion_dias
ORDER BY dispuestos DESC, t.nombre;
