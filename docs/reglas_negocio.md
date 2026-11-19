# Reglas de negocio — Sistema de Gestión de Objetos Perdidos

Curso TS4B4 · Bases de Datos · Prof. José Luis Tangarife · UTP

Este archivo es la lista canónica de reglas de negocio (RN). Los informes de las
Entregas 1 y 2, los scripts SQL y el backend se refieren a ellas por su código.

**Mecanismo** indica dónde se hace cumplir la regla:

- **DDL**: restricción declarativa (PRIMARY KEY, FOREIGN KEY, NOT NULL, UNIQUE, CHECK).
  Es la opción preferida siempre que la regla involucre una sola tabla o pueda
  expresarse con claves.
- **Trigger**: la regla cruza tablas o usa la fecha actual (MySQL no permite
  `NOW()` dentro de un CHECK). Están en `db/02_triggers.sql`.
- **Transacción**: la regla exige varios pasos que deben ocurrir juntos o no
  ocurrir (`START TRANSACTION … COMMIT / ROLLBACK`).

| Código | Regla | Origen | Mecanismo |
|---|---|---|---|
| RN-01 | Todo objeto está identificado y tiene fecha de registro. | Enunciado | DDL: `objeto.id_objeto` PK AUTO_INCREMENT; `fecha_registro` NOT NULL DEFAULT CURRENT_TIMESTAMP |
| RN-02 | Toda reclamación corresponde a un objeto existente y a una persona identificada. | Enunciado | DDL: `reclamacion.id_objeto` y `reclamacion.id_persona` FK NOT NULL |
| RN-03 | Un objeto no se puede entregar dos veces. | Enunciado | DDL: UNIQUE(`entrega.id_objeto`) + trigger que exige estado EN_VERIFICACION |
| RN-04 | No se aceptan reclamaciones sobre un objeto ENTREGADO o DISPUESTO. | Enunciado | Trigger `BEFORE INSERT` en `reclamacion` |
| RN-05 | La fecha de entrega no puede ser anterior a la fecha de registro del objeto. | Enunciado | Trigger `BEFORE INSERT` en `entrega` |
| RN-06 | Un objeto entregado deja de aparecer como disponible. | Enunciado | Transacción de entrega (cambia el estado a ENTREGADO) + vista `v_catalogo_publico` que solo muestra DISPONIBLE y EN_VERIFICACION |
| RN-07 | Se conserva quién entregó y quién recibió el objeto. | Enunciado | DDL: `entrega.id_funcionario_entrega` y `entrega.id_persona_recibe` FK NOT NULL |
| RN-08 | La fecha de hallazgo no puede ser futura. | Integridad | Trigger `BEFORE INSERT/UPDATE` en `objeto` |
| RN-09 | La fecha de hallazgo no puede ser posterior a la fecha de registro. | Integridad | DDL: CHECK `chk_objeto_fechas` |
| RN-10 | Solo un funcionario **activo** registra objetos, verifica reclamaciones, entrega, cruza reportes y autoriza disposiciones. | Enunciado ("persona autorizada") | DDL: FK a `funcionario` (no a `persona`) + trigger que exige `activo = 1` |
| RN-11 | Se conserva el historial de reclamaciones de cada objeto (varias por objeto, cuál se aprobó y quién la resolvió). | Enunciado | DDL: FK con `ON DELETE RESTRICT`; el backend no expone DELETE |
| RN-12 | Un objeto tiene como máximo una reclamación APROBADA. | Enunciado (implícita en "no entregar dos veces") | DDL: UNIQUE sobre la columna generada `reclamacion.aprobada_objeto` |
| RN-13 | Solo se entrega un objeto con una reclamación APROBADA de ese mismo objeto. | Enunciado | DDL: FK compuesta (`id_reclamacion`, `id_objeto`) + trigger que exige estado APROBADA |
| RN-14 | Las transiciones de estado del objeto son solo: DISPONIBLE→EN_VERIFICACION, EN_VERIFICACION→DISPONIBLE, EN_VERIFICACION→ENTREGADO, DISPONIBLE→DISPUESTO. ENTREGADO y DISPUESTO son finales. | Análisis de estados | Trigger `BEFORE UPDATE` en `objeto` |
| RN-15 | Las transiciones de estado de la reclamación son solo: PENDIENTE→EN_VERIFICACION, PENDIENTE→RECHAZADA, PENDIENTE→CANCELADA, EN_VERIFICACION→APROBADA, EN_VERIFICACION→RECHAZADA, EN_VERIFICACION→CANCELADA. | Análisis de estados | Trigger `BEFORE UPDATE` en `reclamacion` |
| RN-16 | Una reclamación APROBADA o RECHAZADA registra quién la resolvió y cuándo. | Enunciado ("quién autorizó") | DDL: CHECK `chk_reclamacion_resuelta` |
| RN-17 | La fecha de resolución no puede ser anterior a la fecha de solicitud. | Integridad | DDL: CHECK `chk_reclamacion_fechas` |
| RN-18 | Para aprobar una reclamación, el reclamante debe haber respondido todos los rasgos ocultos del objeto y todas sus respuestas deben estar evaluadas como coincidentes. | Extensión B | Trigger `BEFORE UPDATE` en `reclamacion` |
| RN-19 | Cada respuesta corresponde a un rasgo oculto del mismo objeto que se reclama. | Extensión B | DDL: FK compuestas en `respuesta_rasgo` |
| RN-20 | Todo objeto se registra con al menos un rasgo oculto. | Extensión B | Transacción de registro de objeto |
| RN-21 | Todo cambio de estado de un objeto queda en su historial con fecha y funcionario responsable. | Enunciado (trazabilidad) | Transacción de cada operación + DDL: entidad débil `historial_estado` |
| RN-22 | Una reclamación no puede tener fecha de solicitud anterior al registro del objeto. | Integridad | Trigger `BEFORE INSERT` en `reclamacion` |
| RN-23 | Todo reporte de pérdida pertenece a una persona identificada y su fecha de pérdida no es posterior a la fecha del reporte. | Extensión A | DDL: FK NOT NULL + CHECK `chk_reporte_fechas` |
| RN-24 | Un mismo reporte solo se cruza una vez con un mismo objeto. | Extensión A | DDL: PK compuesta (`id_reporte`, `id_objeto`) en `coincidencia` |
| RN-25 | Solo se dispone un objeto que está DISPONIBLE y cuyo plazo de permanencia ya venció (`fecha_hallazgo` + `plazo_disposicion_dias` del tipo ≤ fecha de disposición). | Extensión C | Trigger `BEFORE INSERT` en `disposicion_final` |
| RN-26 | Un objeto tiene como máximo una disposición final. | Extensión C | DDL: UNIQUE(`disposicion_final.id_objeto`) |
| RN-27 | La especialización de la disposición es **disyunta** (la fila de la subclase coincide con `tipo_disposicion`) y **total** (toda disposición tiene su fila de subclase). | Extensión C (EER) | Disyunta: trigger en cada subclase. Total: transacción de disposición |
| RN-28 | El plazo de disposición de cada tipo de objeto es mayor que cero. | Extensión C | DDL: CHECK `chk_tipo_plazo` |
| RN-29 | No hay dos personas con el mismo documento ni con el mismo correo. | Integridad | DDL: UNIQUE(`tipo_documento`, `numero_documento`) y UNIQUE(`correo`) |
| RN-30 | El público solo ve tipo, descripción pública, fecha de hallazgo, lugar, foto y estado; el resto es interno. | Enunciado | Vista `v_catalogo_publico` (+ usuario de solo lectura sobre la vista, documentado en `db/README.md`) |
| RN-31 | Las operaciones de varios pasos (registrar, iniciar verificación, resolver, entregar, disponer) son atómicas. | Restricción técnica | Transacción |

## Separación de información pública e interna (RN-30)

| Pública (catálogo) | Interna (solo funcionarios) |
|---|---|
| Tipo de objeto | Descripción interna (marcas, contenido, números de serie) |
| Descripción pública (genérica) | Rasgos ocultos (preguntas y respuestas) |
| Fecha y hora aproximada de hallazgo | Observaciones internas |
| Lugar del hallazgo | Quién registró el objeto |
| Fotografía | Reclamaciones, respuestas y verificación |
| Estado (DISPONIBLE / EN_VERIFICACION) | Entregas, reportes de pérdida, cruces y disposiciones |

La descripción se separa en dos atributos porque publicar la descripción
detallada permitiría que cualquiera reclame el objeto repitiendo lo que leyó.
