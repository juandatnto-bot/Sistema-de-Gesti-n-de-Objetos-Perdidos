-- =============================================================================
-- Sistema de Gestión de Objetos Perdidos — UTP · Bases de Datos TS4B4
-- 02_triggers.sql — Reglas de negocio que NO se pueden expresar de forma
--                   declarativa (cruzan tablas o usan la fecha actual, que
--                   MySQL no admite dentro de un CHECK).
--
-- *** PENDIENTE DE APROBACIÓN DEL PROFESOR ***
-- Cada trigger indica qué RN cumple (ver docs/reglas_negocio.md).
-- Los errores se lanzan con SIGNAL SQLSTATE '45000' y el mensaje empieza por el
-- código de la regla, para que se vea cuál se violó.
--
-- Se usa un solo trigger por tabla y evento (BEFORE INSERT / BEFORE UPDATE)
-- para que el orden de las validaciones sea explícito.
-- =============================================================================

USE objetos_perdidos;

DELIMITER $$

-- -----------------------------------------------------------------------------
-- objeto · BEFORE INSERT
--   RN-08  La fecha de hallazgo no puede ser futura.
--   RN-10  Solo un funcionario activo registra objetos.
--   RN-14  Todo objeto nace en estado DISPONIBLE.
-- -----------------------------------------------------------------------------
CREATE TRIGGER trg_objeto_bi
BEFORE INSERT ON objeto
FOR EACH ROW
BEGIN
  DECLARE v_activo TINYINT DEFAULT NULL;

  IF NEW.fecha_hallazgo > NOW() THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-08: la fecha de hallazgo no puede ser futura';
  END IF;

  SELECT activo INTO v_activo
    FROM funcionario WHERE id_persona = NEW.id_funcionario_registro;
  IF IFNULL(v_activo, 0) = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-10: quien registra debe ser un funcionario activo';
  END IF;

  IF NEW.id_estado <> 1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-14: un objeto se registra siempre en estado DISPONIBLE';
  END IF;
END$$

-- -----------------------------------------------------------------------------
-- objeto · BEFORE UPDATE
--   RN-08  La fecha de hallazgo no puede ser futura.
--   RN-14  Transiciones válidas del objeto:
--            1 DISPONIBLE      -> 2 EN_VERIFICACION (hay una reclamación en verificación)
--            2 EN_VERIFICACION -> 1 DISPONIBLE      (ya no hay reclamación en verificación)
--            2 EN_VERIFICACION -> 3 ENTREGADO       (existe la fila en entrega)
--            1 DISPONIBLE      -> 4 DISPUESTO       (existe la fila en disposicion_final)
--          ENTREGADO y DISPUESTO son finales.
--   RN-06  El objeto solo pasa a ENTREGADO si su entrega quedó registrada, y
--          con eso sale de v_catalogo_publico.
-- -----------------------------------------------------------------------------
CREATE TRIGGER trg_objeto_bu
BEFORE UPDATE ON objeto
FOR EACH ROW
BEGIN
  DECLARE v_n INT DEFAULT 0;

  IF NEW.fecha_hallazgo <> OLD.fecha_hallazgo AND NEW.fecha_hallazgo > NOW() THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-08: la fecha de hallazgo no puede ser futura';
  END IF;

  IF NEW.id_estado <> OLD.id_estado THEN
    IF OLD.id_estado IN (3, 4) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-14: ENTREGADO y DISPUESTO son estados finales';
    END IF;

    IF NOT ((OLD.id_estado = 1 AND NEW.id_estado = 2)
         OR (OLD.id_estado = 2 AND NEW.id_estado = 1)
         OR (OLD.id_estado = 2 AND NEW.id_estado = 3)
         OR (OLD.id_estado = 1 AND NEW.id_estado = 4)) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-14: transicion de estado del objeto no permitida';
    END IF;

    IF NEW.id_estado = 2 THEN
      SELECT COUNT(*) INTO v_n FROM reclamacion
       WHERE id_objeto = NEW.id_objeto AND id_estado = 2;
      IF v_n = 0 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'RN-14: no hay una reclamacion EN_VERIFICACION para este objeto';
      END IF;
    END IF;

    IF NEW.id_estado = 1 THEN
      SELECT COUNT(*) INTO v_n FROM reclamacion
       WHERE id_objeto = NEW.id_objeto AND id_estado IN (2, 3);
      IF v_n > 0 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'RN-14: el objeto aun tiene una reclamacion en verificacion o aprobada';
      END IF;
    END IF;

    IF NEW.id_estado = 3 THEN
      SELECT COUNT(*) INTO v_n FROM entrega WHERE id_objeto = NEW.id_objeto;
      IF v_n = 0 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'RN-06: no se puede marcar ENTREGADO sin registrar la entrega';
      END IF;
    END IF;

    IF NEW.id_estado = 4 THEN
      SELECT COUNT(*) INTO v_n FROM disposicion_final WHERE id_objeto = NEW.id_objeto;
      IF v_n = 0 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'RN-14: no se puede marcar DISPUESTO sin registrar la disposicion';
      END IF;
    END IF;
  END IF;
END$$

-- -----------------------------------------------------------------------------
-- historial_estado · BEFORE INSERT
--   RN-10  Solo un funcionario activo cambia estados.
--   RN-21  La fila del historial debe registrar el estado actual del objeto
--          (mantiene consistente la redundancia D1 objeto.id_estado).
-- -----------------------------------------------------------------------------
CREATE TRIGGER trg_historial_bi
BEFORE INSERT ON historial_estado
FOR EACH ROW
BEGIN
  DECLARE v_activo TINYINT DEFAULT NULL;
  DECLARE v_estado TINYINT UNSIGNED DEFAULT NULL;

  SELECT activo INTO v_activo
    FROM funcionario WHERE id_persona = NEW.id_funcionario;
  IF IFNULL(v_activo, 0) = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-10: el cambio de estado debe hacerlo un funcionario activo';
  END IF;

  SELECT id_estado INTO v_estado FROM objeto WHERE id_objeto = NEW.id_objeto;
  IF v_estado IS NOT NULL AND v_estado <> NEW.id_estado THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-21: el historial debe registrar el estado actual del objeto';
  END IF;
END$$

-- -----------------------------------------------------------------------------
-- reclamacion · BEFORE INSERT
--   RN-04  No se aceptan reclamaciones sobre objetos ENTREGADOS o DISPUESTOS.
--   RN-15  Toda reclamación nace PENDIENTE.
--   RN-22  La fecha de solicitud no es anterior al registro del objeto.
--   (RN-02: si el objeto no existe, la FK fk_reclamacion_objeto rechaza la fila.)
-- -----------------------------------------------------------------------------
CREATE TRIGGER trg_reclamacion_bi
BEFORE INSERT ON reclamacion
FOR EACH ROW
BEGIN
  DECLARE v_estado    TINYINT UNSIGNED DEFAULT NULL;
  DECLARE v_registro  DATETIME DEFAULT NULL;

  SELECT id_estado, fecha_registro INTO v_estado, v_registro
    FROM objeto WHERE id_objeto = NEW.id_objeto;

  IF v_estado IN (3, 4) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-04: no se aceptan reclamaciones sobre un objeto entregado o dispuesto';
  END IF;

  IF NEW.id_estado <> 1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-15: una reclamacion se registra siempre en estado PENDIENTE';
  END IF;

  IF v_registro IS NOT NULL AND NEW.fecha_solicitud < v_registro THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-22: la solicitud no puede ser anterior al registro del objeto';
  END IF;
END$$

-- -----------------------------------------------------------------------------
-- reclamacion · BEFORE UPDATE
--   RN-19  El objeto y la persona de una reclamación no cambian (mantiene
--          consistentes las FK compuestas, redundancia D2).
--   RN-15  Transiciones válidas de la reclamación:
--            1 PENDIENTE       -> 2 EN_VERIFICACION | 4 RECHAZADA | 5 CANCELADA
--            2 EN_VERIFICACION -> 3 APROBADA | 4 RECHAZADA | 5 CANCELADA
--          Solo puede haber una reclamación en verificación por objeto, y el
--          objeto debe estar DISPONIBLE para empezar a verificar.
--   RN-10  Quien verifica es un funcionario activo.
--   RN-18  Para aprobar: todos los rasgos del objeto respondidos y evaluados
--          como coincidentes.
-- -----------------------------------------------------------------------------
CREATE TRIGGER trg_reclamacion_bu
BEFORE UPDATE ON reclamacion
FOR EACH ROW
BEGIN
  DECLARE v_activo       TINYINT DEFAULT NULL;
  DECLARE v_estado_obj   TINYINT UNSIGNED DEFAULT NULL;
  DECLARE v_rasgos       INT DEFAULT 0;
  DECLARE v_coinciden    INT DEFAULT 0;

  IF NEW.id_objeto <> OLD.id_objeto OR NEW.id_persona <> OLD.id_persona THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-19: no se puede cambiar el objeto ni la persona de una reclamacion';
  END IF;

  IF NEW.id_estado <> OLD.id_estado THEN
    IF NOT ((OLD.id_estado = 1 AND NEW.id_estado IN (2, 4, 5))
         OR (OLD.id_estado = 2 AND NEW.id_estado IN (3, 4, 5))) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-15: transicion de estado de la reclamacion no permitida';
    END IF;

    IF NEW.id_estado = 2 THEN
      SELECT id_estado INTO v_estado_obj FROM objeto WHERE id_objeto = NEW.id_objeto;
      IF v_estado_obj <> 1 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'RN-15: solo se verifica una reclamacion a la vez y con el objeto DISPONIBLE';
      END IF;
    END IF;

    IF NEW.id_estado = 3 THEN
      SELECT COUNT(*) INTO v_rasgos
        FROM rasgo_oculto WHERE id_objeto = NEW.id_objeto;
      SELECT COUNT(*) INTO v_coinciden
        FROM respuesta_rasgo
       WHERE id_reclamacion = NEW.id_reclamacion AND coincide = 1;
      IF v_coinciden < v_rasgos THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'RN-18: para aprobar, todas las respuestas a los rasgos ocultos deben coincidir';
      END IF;
    END IF;
  END IF;

  IF NEW.id_funcionario_verifica IS NOT NULL
     AND NOT (NEW.id_funcionario_verifica <=> OLD.id_funcionario_verifica) THEN
    SELECT activo INTO v_activo
      FROM funcionario WHERE id_persona = NEW.id_funcionario_verifica;
    IF IFNULL(v_activo, 0) = 0 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-10: quien verifica debe ser un funcionario activo';
    END IF;
  END IF;
END$$

-- -----------------------------------------------------------------------------
-- entrega · BEFORE INSERT
--   RN-03  El objeto debe estar EN_VERIFICACION (ni entregado ni dispuesto).
--          El UNIQUE uq_entrega_objeto ya impide la segunda entrega.
--   RN-13  La reclamación debe estar APROBADA.
--   RN-05  La fecha de entrega no puede ser anterior al registro del objeto.
--   RN-10  Quien entrega es un funcionario activo.
-- -----------------------------------------------------------------------------
CREATE TRIGGER trg_entrega_bi
BEFORE INSERT ON entrega
FOR EACH ROW
BEGIN
  DECLARE v_estado_obj  TINYINT UNSIGNED DEFAULT NULL;
  DECLARE v_registro    DATETIME DEFAULT NULL;
  DECLARE v_estado_rec  TINYINT UNSIGNED DEFAULT NULL;
  DECLARE v_activo      TINYINT DEFAULT NULL;

  SELECT id_estado, fecha_registro INTO v_estado_obj, v_registro
    FROM objeto WHERE id_objeto = NEW.id_objeto;

  IF v_estado_obj IN (3, 4) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-03: el objeto ya fue entregado o dispuesto';
  END IF;
  IF v_estado_obj <> 2 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-03: solo se entrega un objeto EN_VERIFICACION';
  END IF;

  SELECT id_estado INTO v_estado_rec
    FROM reclamacion WHERE id_reclamacion = NEW.id_reclamacion;
  IF IFNULL(v_estado_rec, 0) <> 3 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-13: solo se entrega con una reclamacion APROBADA';
  END IF;

  IF NEW.fecha_entrega < v_registro THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-05: la fecha de entrega no puede ser anterior a la de registro';
  END IF;

  SELECT activo INTO v_activo
    FROM funcionario WHERE id_persona = NEW.id_funcionario_entrega;
  IF IFNULL(v_activo, 0) = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-10: quien entrega debe ser un funcionario activo';
  END IF;
END$$

-- -----------------------------------------------------------------------------
-- coincidencia · BEFORE INSERT
--   RN-10  Solo un funcionario activo cruza reportes con objetos.
-- -----------------------------------------------------------------------------
CREATE TRIGGER trg_coincidencia_bi
BEFORE INSERT ON coincidencia
FOR EACH ROW
BEGIN
  DECLARE v_activo TINYINT DEFAULT NULL;

  SELECT activo INTO v_activo
    FROM funcionario WHERE id_persona = NEW.id_funcionario;
  IF IFNULL(v_activo, 0) = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-10: el cruce debe hacerlo un funcionario activo';
  END IF;
END$$

-- -----------------------------------------------------------------------------
-- disposicion_final · BEFORE INSERT
--   RN-25  Solo se dispone un objeto DISPONIBLE cuyo plazo venció:
--          fecha_hallazgo + plazo_disposicion_dias del tipo <= fecha_disposicion.
--   RN-10  Quien autoriza es un funcionario activo.
-- -----------------------------------------------------------------------------
CREATE TRIGGER trg_disposicion_bi
BEFORE INSERT ON disposicion_final
FOR EACH ROW
BEGIN
  DECLARE v_estado_obj  TINYINT UNSIGNED DEFAULT NULL;
  DECLARE v_hallazgo    DATETIME DEFAULT NULL;
  DECLARE v_plazo       SMALLINT UNSIGNED DEFAULT NULL;
  DECLARE v_activo      TINYINT DEFAULT NULL;

  SELECT o.id_estado, o.fecha_hallazgo, t.plazo_disposicion_dias
    INTO v_estado_obj, v_hallazgo, v_plazo
    FROM objeto o JOIN tipo_objeto t ON t.id_tipo = o.id_tipo
   WHERE o.id_objeto = NEW.id_objeto;

  IF v_estado_obj <> 1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-25: solo se dispone un objeto DISPONIBLE';
  END IF;

  IF DATE_ADD(v_hallazgo, INTERVAL v_plazo DAY) > NEW.fecha_disposicion THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-25: el plazo de permanencia del tipo de objeto no ha vencido';
  END IF;

  SELECT activo INTO v_activo
    FROM funcionario WHERE id_persona = NEW.id_funcionario_autoriza;
  IF IFNULL(v_activo, 0) = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-10: quien autoriza debe ser un funcionario activo';
  END IF;
END$$

-- -----------------------------------------------------------------------------
-- donacion / destruccion / entrega_autoridad · BEFORE INSERT
--   RN-27  Especialización disyunta: la subclase debe coincidir con el
--          discriminador tipo_disposicion de la superclase.
-- -----------------------------------------------------------------------------
CREATE TRIGGER trg_donacion_bi
BEFORE INSERT ON donacion
FOR EACH ROW
BEGIN
  IF NOT EXISTS (SELECT 1 FROM disposicion_final
                  WHERE id_disposicion = NEW.id_disposicion
                    AND tipo_disposicion = 'DONACION') THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-27: la disposicion no es de tipo DONACION';
  END IF;
END$$

CREATE TRIGGER trg_destruccion_bi
BEFORE INSERT ON destruccion
FOR EACH ROW
BEGIN
  IF NOT EXISTS (SELECT 1 FROM disposicion_final
                  WHERE id_disposicion = NEW.id_disposicion
                    AND tipo_disposicion = 'DESTRUCCION') THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-27: la disposicion no es de tipo DESTRUCCION';
  END IF;
END$$

CREATE TRIGGER trg_entrega_autoridad_bi
BEFORE INSERT ON entrega_autoridad
FOR EACH ROW
BEGIN
  IF NOT EXISTS (SELECT 1 FROM disposicion_final
                  WHERE id_disposicion = NEW.id_disposicion
                    AND tipo_disposicion = 'ENTREGA_AUTORIDAD') THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-27: la disposicion no es de tipo ENTREGA_AUTORIDAD';
  END IF;
END$$

DELIMITER ;
