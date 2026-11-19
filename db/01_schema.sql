-- =============================================================================
-- Sistema de Gestión de Objetos Perdidos — UTP · Bases de Datos TS4B4
-- 01_schema.sql — DDL: base de datos, tablas, claves, restricciones, catálogos
--                 fijos y vista pública.
-- Motor: MySQL 8.0.16 o superior (antes de 8.0.16 los CHECK se ignoran).
--
-- Orden: padres antes que hijas (Unidad 5). Toda FK tiene el mismo tipo que la
-- PK a la que apunta. Cada restricción tiene nombre (CONSTRAINT ...) y se indica
-- la regla de negocio (RN-xx, ver docs/reglas_negocio.md) que cumple.
-- =============================================================================

-- ATENCIÓN: borra la base si ya existe, para que el script sea reconstruible.
DROP DATABASE IF EXISTS objetos_perdidos;
CREATE DATABASE objetos_perdidos
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
USE objetos_perdidos;

-- -----------------------------------------------------------------------------
-- 1. persona — Entidad fuerte (C1), superclase de funcionario y solicitante.
--    Atributos compuestos documento y nombre descompuestos (C8).
-- -----------------------------------------------------------------------------
CREATE TABLE persona (
  id_persona        INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  tipo_documento    CHAR(2)       NOT NULL,
  numero_documento  VARCHAR(20)   NOT NULL,
  nombres           VARCHAR(60)   NOT NULL,
  apellidos         VARCHAR(60)   NOT NULL,
  correo            VARCHAR(120)  NOT NULL,
  telefono          VARCHAR(20)   NULL,
  CONSTRAINT pk_persona PRIMARY KEY (id_persona),
  CONSTRAINT uq_persona_documento UNIQUE (tipo_documento, numero_documento), -- RN-29
  CONSTRAINT uq_persona_correo UNIQUE (correo),                              -- RN-29
  CONSTRAINT chk_persona_tipo_doc CHECK (tipo_documento IN ('CC','TI','CE','PA')),
  CONSTRAINT chk_persona_correo CHECK (correo LIKE '%_@_%._%')
) ENGINE = InnoDB;

-- -----------------------------------------------------------------------------
-- 2. funcionario — Subclase de persona (C7). Especialización parcial y solapada.
--    PK = FK a persona. Solo un funcionario registra, verifica, entrega,
--    cruza y autoriza (RN-10).
-- -----------------------------------------------------------------------------
CREATE TABLE funcionario (
  id_persona         INT UNSIGNED NOT NULL,
  cargo              VARCHAR(60)  NOT NULL,
  dependencia        VARCHAR(80)  NOT NULL,
  fecha_vinculacion  DATE         NOT NULL,
  activo             TINYINT(1)   NOT NULL DEFAULT 1,
  CONSTRAINT pk_funcionario PRIMARY KEY (id_persona),
  CONSTRAINT fk_funcionario_persona FOREIGN KEY (id_persona)
    REFERENCES persona (id_persona) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT chk_funcionario_activo CHECK (activo IN (0,1))
) ENGINE = InnoDB;

-- -----------------------------------------------------------------------------
-- 3. solicitante — Subclase de persona (C7). Especialización parcial y solapada.
-- -----------------------------------------------------------------------------
CREATE TABLE solicitante (
  id_persona            INT UNSIGNED NOT NULL,
  codigo_institucional  VARCHAR(15)  NULL,
  programa              VARCHAR(100) NULL,
  vinculo               VARCHAR(15)  NOT NULL,
  CONSTRAINT pk_solicitante PRIMARY KEY (id_persona),
  CONSTRAINT uq_solicitante_codigo UNIQUE (codigo_institucional),
  CONSTRAINT fk_solicitante_persona FOREIGN KEY (id_persona)
    REFERENCES persona (id_persona) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT chk_solicitante_vinculo
    CHECK (vinculo IN ('ESTUDIANTE','DOCENTE','ADMINISTRATIVO','EXTERNO'))
) ENGINE = InnoDB;

-- -----------------------------------------------------------------------------
-- 4. tipo_objeto — Entidad fuerte (C1). Plazo de disposición por tipo (ext. C).
-- -----------------------------------------------------------------------------
CREATE TABLE tipo_objeto (
  id_tipo                 INT UNSIGNED      NOT NULL AUTO_INCREMENT,
  nombre                  VARCHAR(50)       NOT NULL,
  plazo_disposicion_dias  SMALLINT UNSIGNED NOT NULL,
  CONSTRAINT pk_tipo_objeto PRIMARY KEY (id_tipo),
  CONSTRAINT uq_tipo_objeto_nombre UNIQUE (nombre),
  CONSTRAINT chk_tipo_plazo CHECK (plazo_disposicion_dias > 0)            -- RN-28
) ENGINE = InnoDB;

-- -----------------------------------------------------------------------------
-- 5. lugar — Entidad fuerte (C1).
-- -----------------------------------------------------------------------------
CREATE TABLE lugar (
  id_lugar  INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre    VARCHAR(100) NOT NULL,
  edificio  VARCHAR(60)  NOT NULL,
  CONSTRAINT pk_lugar PRIMARY KEY (id_lugar),
  CONSTRAINT uq_lugar_nombre_edificio UNIQUE (nombre, edificio)
) ENGINE = InnoDB;

-- -----------------------------------------------------------------------------
-- 6-8. Catálogos de estado (C1). Valores fijos: los usan los CHECK y triggers.
-- -----------------------------------------------------------------------------
CREATE TABLE estado_objeto (
  id_estado    TINYINT UNSIGNED NOT NULL,
  codigo       VARCHAR(20)      NOT NULL,
  descripcion  VARCHAR(200)     NOT NULL,
  CONSTRAINT pk_estado_objeto PRIMARY KEY (id_estado),
  CONSTRAINT uq_estado_objeto_codigo UNIQUE (codigo)
) ENGINE = InnoDB;

CREATE TABLE estado_reclamacion (
  id_estado    TINYINT UNSIGNED NOT NULL,
  codigo       VARCHAR(20)      NOT NULL,
  descripcion  VARCHAR(200)     NOT NULL,
  CONSTRAINT pk_estado_reclamacion PRIMARY KEY (id_estado),
  CONSTRAINT uq_estado_reclamacion_codigo UNIQUE (codigo)
) ENGINE = InnoDB;

CREATE TABLE estado_reporte (
  id_estado    TINYINT UNSIGNED NOT NULL,
  codigo       VARCHAR(20)      NOT NULL,
  descripcion  VARCHAR(200)     NOT NULL,
  CONSTRAINT pk_estado_reporte PRIMARY KEY (id_estado),
  CONSTRAINT uq_estado_reporte_codigo UNIQUE (codigo)
) ENGINE = InnoDB;

INSERT INTO estado_objeto (id_estado, codigo, descripcion) VALUES
  (1, 'DISPONIBLE',      'Registrado, visible en el catálogo y reclamable'),
  (2, 'EN_VERIFICACION', 'Un funcionario revisa una reclamación; visible pero no disponible para disposición'),
  (3, 'ENTREGADO',       'Estado final: entregado a su dueño'),
  (4, 'DISPUESTO',       'Estado final: donado, destruido o entregado a una autoridad');

INSERT INTO estado_reclamacion (id_estado, codigo, descripcion) VALUES
  (1, 'PENDIENTE',       'Presentada, sin revisar'),
  (2, 'EN_VERIFICACION', 'Un funcionario revisa las respuestas a los rasgos ocultos'),
  (3, 'APROBADA',        'Propiedad confirmada; habilita la entrega'),
  (4, 'RECHAZADA',       'Propiedad no demostrada'),
  (5, 'CANCELADA',       'El reclamante desistió');

INSERT INTO estado_reporte (id_estado, codigo, descripcion) VALUES
  (1, 'ABIERTO',          'Pérdida reportada, sin cruces'),
  (2, 'CON_COINCIDENCIA', 'Se encontró al menos un objeto posible'),
  (3, 'CERRADO',          'Objeto recuperado o reporte cerrado por el dueño');

-- -----------------------------------------------------------------------------
-- 9. objeto — Entidad fuerte (C1); FK de las 1:N clasifica, encontrado_en,
--    tiene_estado y registra (C2). dias_sin_reclamar es derivado (C9): no se
--    almacena.
-- -----------------------------------------------------------------------------
CREATE TABLE objeto (
  id_objeto                INT UNSIGNED     NOT NULL AUTO_INCREMENT,       -- RN-01
  id_tipo                  INT UNSIGNED     NOT NULL,
  id_lugar                 INT UNSIGNED     NOT NULL,
  id_estado                TINYINT UNSIGNED NOT NULL DEFAULT 1,
  id_funcionario_registro  INT UNSIGNED     NOT NULL,                      -- RN-10
  descripcion_publica      VARCHAR(200)     NOT NULL,                      -- RN-30
  descripcion_interna      TEXT             NOT NULL,                      -- RN-30
  fecha_hallazgo           DATETIME         NOT NULL,
  fecha_registro           DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP, -- RN-01
  foto_url                 VARCHAR(255)     NULL,
  observaciones            TEXT             NULL,
  CONSTRAINT pk_objeto PRIMARY KEY (id_objeto),
  CONSTRAINT fk_objeto_tipo FOREIGN KEY (id_tipo)
    REFERENCES tipo_objeto (id_tipo) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_objeto_lugar FOREIGN KEY (id_lugar)
    REFERENCES lugar (id_lugar) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_objeto_estado FOREIGN KEY (id_estado)
    REFERENCES estado_objeto (id_estado) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_objeto_funcionario FOREIGN KEY (id_funcionario_registro)
    REFERENCES funcionario (id_persona) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_objeto_fechas CHECK (fecha_hallazgo <= fecha_registro)  -- RN-09
) ENGINE = InnoDB;

-- -----------------------------------------------------------------------------
-- 10. rasgo_oculto — Entidad débil de objeto (C5). PK = id_objeto + clave
--     parcial numero_rasgo. Extensión B.
-- -----------------------------------------------------------------------------
CREATE TABLE rasgo_oculto (
  id_objeto          INT UNSIGNED     NOT NULL,
  numero_rasgo       TINYINT UNSIGNED NOT NULL,
  pregunta           VARCHAR(200)     NOT NULL,
  respuesta_secreta  VARCHAR(150)     NOT NULL,
  CONSTRAINT pk_rasgo_oculto PRIMARY KEY (id_objeto, numero_rasgo),
  CONSTRAINT fk_rasgo_objeto FOREIGN KEY (id_objeto)
    REFERENCES objeto (id_objeto) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT chk_rasgo_numero CHECK (numero_rasgo > 0)
) ENGINE = InnoDB;

-- -----------------------------------------------------------------------------
-- 11. historial_estado — Entidad débil de objeto (C5). PK = id_objeto + clave
--     parcial numero_secuencia (RN-21).
-- -----------------------------------------------------------------------------
CREATE TABLE historial_estado (
  id_objeto         INT UNSIGNED      NOT NULL,
  numero_secuencia  SMALLINT UNSIGNED NOT NULL,
  id_estado         TINYINT UNSIGNED  NOT NULL,
  id_funcionario    INT UNSIGNED      NOT NULL,
  fecha_cambio      DATETIME          NOT NULL DEFAULT CURRENT_TIMESTAMP,
  motivo            VARCHAR(200)      NOT NULL,
  CONSTRAINT pk_historial_estado PRIMARY KEY (id_objeto, numero_secuencia),
  CONSTRAINT fk_historial_objeto FOREIGN KEY (id_objeto)
    REFERENCES objeto (id_objeto) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_historial_estado FOREIGN KEY (id_estado)
    REFERENCES estado_objeto (id_estado) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_historial_funcionario FOREIGN KEY (id_funcionario)
    REFERENCES funcionario (id_persona) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_historial_secuencia CHECK (numero_secuencia > 0)
) ENGINE = InnoDB;

-- -----------------------------------------------------------------------------
-- 12. reclamacion — Entidad fuerte (C1); FK de recibe, presenta, verifica y
--     tiene_estado_rec (C2).
--     aprobada_objeto: columna generada; su UNIQUE impide dos reclamaciones
--     APROBADAS del mismo objeto (RN-12, redundancia D3).
--     uq_reclamacion_objeto: superclave destino de las FK compuestas.
-- -----------------------------------------------------------------------------
CREATE TABLE reclamacion (
  id_reclamacion            INT UNSIGNED     NOT NULL AUTO_INCREMENT,
  id_objeto                 INT UNSIGNED     NOT NULL,                     -- RN-02
  id_persona                INT UNSIGNED     NOT NULL,                     -- RN-02
  id_estado                 TINYINT UNSIGNED NOT NULL DEFAULT 1,
  id_funcionario_verifica   INT UNSIGNED     NULL,
  fecha_solicitud           DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
  informacion_verificacion  TEXT             NOT NULL,
  observaciones             TEXT             NULL,
  fecha_resolucion          DATETIME         NULL,
  aprobada_objeto           INT UNSIGNED
    GENERATED ALWAYS AS (IF(id_estado = 3, id_objeto, NULL)) STORED,
  CONSTRAINT pk_reclamacion PRIMARY KEY (id_reclamacion),
  CONSTRAINT uq_reclamacion_objeto UNIQUE (id_reclamacion, id_objeto),
  CONSTRAINT uq_reclamacion_aprobada UNIQUE (aprobada_objeto),             -- RN-12
  CONSTRAINT fk_reclamacion_objeto FOREIGN KEY (id_objeto)
    REFERENCES objeto (id_objeto) ON DELETE RESTRICT ON UPDATE RESTRICT,   -- RN-11
  CONSTRAINT fk_reclamacion_persona FOREIGN KEY (id_persona)
    REFERENCES persona (id_persona) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_reclamacion_estado FOREIGN KEY (id_estado)
    REFERENCES estado_reclamacion (id_estado) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_reclamacion_funcionario FOREIGN KEY (id_funcionario_verifica)
    REFERENCES funcionario (id_persona) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_reclamacion_fechas                                         -- RN-17
    CHECK (fecha_resolucion IS NULL OR fecha_resolucion >= fecha_solicitud),
  CONSTRAINT chk_reclamacion_resuelta                                       -- RN-16
    CHECK (id_estado NOT IN (3,4)
           OR (id_funcionario_verifica IS NOT NULL AND fecha_resolucion IS NOT NULL))
) ENGINE = InnoDB;

-- -----------------------------------------------------------------------------
-- 13. respuesta_rasgo — Asociativa N:M reclamacion–rasgo_oculto (C3).
--     id_objeto forma parte de ambas FK compuestas: el rasgo respondido es del
--     mismo objeto que se reclama (RN-19, redundancia D2).
-- -----------------------------------------------------------------------------
CREATE TABLE respuesta_rasgo (
  id_reclamacion  INT UNSIGNED     NOT NULL,
  numero_rasgo    TINYINT UNSIGNED NOT NULL,
  id_objeto       INT UNSIGNED     NOT NULL,
  respuesta_dada  VARCHAR(150)     NOT NULL,
  coincide        TINYINT(1)       NULL,         -- NULL = aún sin evaluar
  CONSTRAINT pk_respuesta_rasgo PRIMARY KEY (id_reclamacion, numero_rasgo),
  CONSTRAINT fk_respuesta_reclamacion FOREIGN KEY (id_reclamacion, id_objeto)
    REFERENCES reclamacion (id_reclamacion, id_objeto)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_respuesta_rasgo FOREIGN KEY (id_objeto, numero_rasgo)
    REFERENCES rasgo_oculto (id_objeto, numero_rasgo)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT chk_respuesta_coincide CHECK (coincide IS NULL OR coincide IN (0,1))
) ENGINE = InnoDB;

-- -----------------------------------------------------------------------------
-- 14. entrega — Entidad fuerte (C1); 1:1 con objeto y con reclamacion (C4:
--     FK + UNIQUE en el lado de participación total).
--     uq_entrega_objeto hace declarativa la regla "no entregar dos veces".
-- -----------------------------------------------------------------------------
CREATE TABLE entrega (
  id_entrega              INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_objeto               INT UNSIGNED NOT NULL,
  id_reclamacion          INT UNSIGNED NOT NULL,
  id_funcionario_entrega  INT UNSIGNED NOT NULL,                           -- RN-07
  id_persona_recibe       INT UNSIGNED NOT NULL,                           -- RN-07
  fecha_entrega           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  observaciones           TEXT         NULL,
  CONSTRAINT pk_entrega PRIMARY KEY (id_entrega),
  CONSTRAINT uq_entrega_objeto UNIQUE (id_objeto),                         -- RN-03
  CONSTRAINT uq_entrega_reclamacion UNIQUE (id_reclamacion),
  CONSTRAINT fk_entrega_objeto FOREIGN KEY (id_objeto)
    REFERENCES objeto (id_objeto) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_entrega_reclamacion FOREIGN KEY (id_reclamacion, id_objeto) -- RN-13
    REFERENCES reclamacion (id_reclamacion, id_objeto)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_entrega_funcionario FOREIGN KEY (id_funcionario_entrega)
    REFERENCES funcionario (id_persona) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_entrega_persona FOREIGN KEY (id_persona_recibe)
    REFERENCES persona (id_persona) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB;

-- -----------------------------------------------------------------------------
-- 15. reporte_perdida — Entidad fuerte (C1), extensión A.
--     id_lugar opcional: SET NULL (el reporte puede existir sin lugar).
-- -----------------------------------------------------------------------------
CREATE TABLE reporte_perdida (
  id_reporte     INT UNSIGNED     NOT NULL AUTO_INCREMENT,
  id_persona     INT UNSIGNED     NOT NULL,                                -- RN-23
  id_tipo        INT UNSIGNED     NOT NULL,
  id_lugar       INT UNSIGNED     NULL,
  id_estado      TINYINT UNSIGNED NOT NULL DEFAULT 1,
  descripcion    TEXT             NOT NULL,
  fecha_perdida  DATE             NOT NULL,
  fecha_reporte  DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_reporte_perdida PRIMARY KEY (id_reporte),
  CONSTRAINT fk_reporte_persona FOREIGN KEY (id_persona)
    REFERENCES persona (id_persona) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_reporte_tipo FOREIGN KEY (id_tipo)
    REFERENCES tipo_objeto (id_tipo) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_reporte_lugar FOREIGN KEY (id_lugar)
    REFERENCES lugar (id_lugar) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT fk_reporte_estado FOREIGN KEY (id_estado)
    REFERENCES estado_reporte (id_estado) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_reporte_fechas CHECK (fecha_perdida <= fecha_reporte)     -- RN-23
) ENGINE = InnoDB;

-- -----------------------------------------------------------------------------
-- 16. coincidencia — Asociativa N:M reporte_perdida–objeto (C3), extensión A.
--     PK compuesta: un reporte se cruza una sola vez con un objeto (RN-24).
-- -----------------------------------------------------------------------------
CREATE TABLE coincidencia (
  id_reporte      INT UNSIGNED NOT NULL,
  id_objeto       INT UNSIGNED NOT NULL,
  id_funcionario  INT UNSIGNED NOT NULL,
  fecha_cruce     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  resultado       VARCHAR(12)  NOT NULL DEFAULT 'POSIBLE',
  observaciones   TEXT         NULL,
  CONSTRAINT pk_coincidencia PRIMARY KEY (id_reporte, id_objeto),          -- RN-24
  CONSTRAINT fk_coincidencia_reporte FOREIGN KEY (id_reporte)
    REFERENCES reporte_perdida (id_reporte) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_coincidencia_objeto FOREIGN KEY (id_objeto)
    REFERENCES objeto (id_objeto) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_coincidencia_funcionario FOREIGN KEY (id_funcionario)
    REFERENCES funcionario (id_persona) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_coincidencia_resultado
    CHECK (resultado IN ('POSIBLE','CONFIRMADA','DESCARTADA'))
) ENGINE = InnoDB;

-- -----------------------------------------------------------------------------
-- 17. disposicion_final — Entidad fuerte (C1), superclase (C7), 1:1 con
--     objeto (C4). Extensión C. tipo_disposicion es el discriminador.
-- -----------------------------------------------------------------------------
CREATE TABLE disposicion_final (
  id_disposicion           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_objeto                INT UNSIGNED NOT NULL,
  id_funcionario_autoriza  INT UNSIGNED NOT NULL,                          -- RN-10
  tipo_disposicion         VARCHAR(20)  NOT NULL,
  fecha_disposicion        DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  observaciones            TEXT         NULL,
  CONSTRAINT pk_disposicion_final PRIMARY KEY (id_disposicion),
  CONSTRAINT uq_disposicion_objeto UNIQUE (id_objeto),                     -- RN-26
  CONSTRAINT fk_disposicion_objeto FOREIGN KEY (id_objeto)
    REFERENCES objeto (id_objeto) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_disposicion_funcionario FOREIGN KEY (id_funcionario_autoriza)
    REFERENCES funcionario (id_persona) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_disposicion_tipo                                          -- RN-27
    CHECK (tipo_disposicion IN ('DONACION','DESTRUCCION','ENTREGA_AUTORIDAD'))
) ENGINE = InnoDB;

-- -----------------------------------------------------------------------------
-- 18-20. Subclases de disposicion_final (C7). Especialización total y disyunta.
-- -----------------------------------------------------------------------------
CREATE TABLE donacion (
  id_disposicion        INT UNSIGNED NOT NULL,
  entidad_beneficiaria  VARCHAR(120) NOT NULL,
  nit_beneficiaria      VARCHAR(20)  NOT NULL,
  CONSTRAINT pk_donacion PRIMARY KEY (id_disposicion),
  CONSTRAINT fk_donacion_disposicion FOREIGN KEY (id_disposicion)
    REFERENCES disposicion_final (id_disposicion) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE TABLE destruccion (
  id_disposicion  INT UNSIGNED NOT NULL,
  metodo          VARCHAR(80)  NOT NULL,
  numero_acta     VARCHAR(30)  NOT NULL,
  CONSTRAINT pk_destruccion PRIMARY KEY (id_disposicion),
  CONSTRAINT uq_destruccion_acta UNIQUE (numero_acta),
  CONSTRAINT fk_destruccion_disposicion FOREIGN KEY (id_disposicion)
    REFERENCES disposicion_final (id_disposicion) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE TABLE entrega_autoridad (
  id_disposicion  INT UNSIGNED NOT NULL,
  autoridad       VARCHAR(120) NOT NULL,
  numero_oficio   VARCHAR(30)  NOT NULL,
  CONSTRAINT pk_entrega_autoridad PRIMARY KEY (id_disposicion),
  CONSTRAINT uq_entrega_autoridad_oficio UNIQUE (numero_oficio),
  CONSTRAINT fk_entrega_autoridad_disposicion FOREIGN KEY (id_disposicion)
    REFERENCES disposicion_final (id_disposicion) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

-- -----------------------------------------------------------------------------
-- Vista pública (RN-06, RN-30): solo columnas públicas y solo objetos que
-- siguen en custodia (DISPONIBLE o EN_VERIFICACION). Un objeto ENTREGADO o
-- DISPUESTO deja de aparecer.
-- -----------------------------------------------------------------------------
CREATE VIEW v_catalogo_publico AS
SELECT o.id_objeto,
       t.nombre              AS tipo,
       o.descripcion_publica,
       o.fecha_hallazgo,
       l.nombre              AS lugar,
       l.edificio,
       o.foto_url,
       e.codigo              AS estado
FROM objeto o
JOIN tipo_objeto   t ON t.id_tipo   = o.id_tipo
JOIN lugar         l ON l.id_lugar  = o.id_lugar
JOIN estado_objeto e ON e.id_estado = o.id_estado
WHERE o.id_estado IN (1, 2);
