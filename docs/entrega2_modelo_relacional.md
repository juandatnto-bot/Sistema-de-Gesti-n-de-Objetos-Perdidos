# Entrega 2 — Informe del Modelo Relacional

**Proyecto:** Sistema de Gestión de Objetos Perdidos — Universidad Tecnológica de Pereira
**Curso:** Bases de Datos (TS4B4) · **Profesor:** José Luis Tangarife
**Fecha de entrega:** 5 de diciembre de 2026
**Motor destino:** MySQL 8.0.16 o superior (desde esa versión se aplican los CHECK)

---

## 1. Método

El modelo relacional se obtuvo del modelo ER/EER de la Entrega 1 aplicando las
reglas de conversión de la **Unidad 4**:

| Código | Regla de conversión (Unidad 4) |
|---|---|
| **C1** | Entidad fuerte → una tabla; su identificador es la PK. |
| **C2** | Relación 1:N → la PK del lado 1 pasa como FK al lado N. |
| **C3** | Relación N:M → tabla asociativa con PK compuesta por las PK de ambas entidades, más los atributos propios de la relación. |
| **C4** | Relación 1:1 → FK con UNIQUE en el lado de participación total. |
| **C5** | Entidad débil → PK = PK de la propietaria + clave parcial; la PK de la propietaria es también FK. |
| **C6** | Atributo multivalorado → tabla aparte. |
| **C7** | Superclase/subclase → una tabla por cada una; la PK de la subclase es también FK a la superclase. |
| **C8** | Atributo compuesto → se descompone en sus atributos simples. |
| **C9** | Atributo derivado → no se almacena; se calcula en consulta o vista. |

Después se verificaron las **dependencias funcionales** de cada tabla y su forma
normal (1FN, 2FN, 3FN y BCNF), y se escogió la política de cada FK con la
pregunta vista en clase: **"¿puede el hijo existir sin el padre?"**

Convenciones: nombres en español, `snake_case`, sin tildes. Las PK subrogadas son
`INT UNSIGNED AUTO_INCREMENT`; los catálogos de estado usan `TINYINT UNSIGNED`
con valores fijos. Toda FK tiene **exactamente el mismo tipo** que la PK a la que
apunta.

---

## 2. Esquema relacional (notación textual)

Notación: `columna→tabla` indica una FK y su tabla destino. La PK de cada tabla
se detalla en el §3 y en el §4.

```
persona(id_persona, tipo_documento, numero_documento, nombres, apellidos, correo, telefono)
funcionario(id_persona→persona, cargo, dependencia, fecha_vinculacion, activo)
solicitante(id_persona→persona, codigo_institucional, programa, vinculo)
tipo_objeto(id_tipo, nombre, plazo_disposicion_dias)
lugar(id_lugar, nombre, edificio)
estado_objeto(id_estado, codigo, descripcion)
estado_reclamacion(id_estado, codigo, descripcion)
estado_reporte(id_estado, codigo, descripcion)
objeto(id_objeto, id_tipo→tipo_objeto, id_lugar→lugar, id_estado→estado_objeto,
       id_funcionario_registro→funcionario, descripcion_publica, descripcion_interna,
       fecha_hallazgo, fecha_registro, foto_url, observaciones)
rasgo_oculto(id_objeto→objeto, numero_rasgo, pregunta, respuesta_secreta)
historial_estado(id_objeto→objeto, numero_secuencia, id_estado→estado_objeto,
                 id_funcionario→funcionario, fecha_cambio, motivo)
reclamacion(id_reclamacion, id_objeto→objeto, id_persona→persona, id_estado→estado_reclamacion,
            id_funcionario_verifica→funcionario, fecha_solicitud, informacion_verificacion,
            observaciones, fecha_resolucion, aprobada_objeto*)
respuesta_rasgo(id_reclamacion, numero_rasgo, id_objeto, respuesta_dada, coincide)
            (id_reclamacion, id_objeto)→reclamacion ; (id_objeto, numero_rasgo)→rasgo_oculto
entrega(id_entrega, id_objeto→objeto, id_reclamacion, id_funcionario_entrega→funcionario,
        id_persona_recibe→persona, fecha_entrega, observaciones)
            (id_reclamacion, id_objeto)→reclamacion
reporte_perdida(id_reporte, id_persona→persona, id_tipo→tipo_objeto, id_lugar→lugar,
                id_estado→estado_reporte, descripcion, fecha_perdida, fecha_reporte)
coincidencia(id_reporte→reporte_perdida, id_objeto→objeto, id_funcionario→funcionario,
             fecha_cruce, resultado, observaciones)
disposicion_final(id_disposicion, id_objeto→objeto, id_funcionario_autoriza→funcionario,
                  tipo_disposicion, fecha_disposicion, observaciones)
donacion(id_disposicion→disposicion_final, entidad_beneficiaria, nit_beneficiaria)
destruccion(id_disposicion→disposicion_final, metodo, numero_acta)
entrega_autoridad(id_disposicion→disposicion_final, autoridad, numero_oficio)
```

\* `aprobada_objeto` es una columna generada (ver §3.12 y §8).

Además se define la vista **`v_catalogo_publico`** (RN-30) con las columnas
públicas de los objetos en estado DISPONIBLE o EN_VERIFICACION: id_objeto, tipo,
descripcion_publica, fecha_hallazgo, lugar, edificio, foto_url y estado.

**Orden de creación** (padres antes que hijas): persona → funcionario →
solicitante → tipo_objeto → lugar → estado_objeto → estado_reclamacion →
estado_reporte → objeto → rasgo_oculto → historial_estado → reclamacion →
respuesta_rasgo → entrega → reporte_perdida → coincidencia → disposicion_final →
donacion → destruccion → entrega_autoridad.

### 2.1 Diagrama del esquema relacional

![Esquema relacional con sus restricciones de integridad referencial](diagramas/modelo_relacional.svg)

Archivos: [`diagramas/modelo_relacional.svg`](diagramas/modelo_relacional.svg)
(vectorial) y [`diagramas/modelo_relacional.png`](diagramas/modelo_relacional.png)
(imagen para insertar en Word o PDF).

Cada relación aparece como una fila de celdas, en el orden de creación. La
clave primaria va subrayada y sombreada. Cada flecha sale de una clave foránea
y llega a la clave que referencia; el color identifica la tabla referenciada.
Las claves foráneas compuestas, `(id_reclamacion, id_objeto)` y
`(id_objeto, numero_rasgo)`, se marcan con una barra que une sus columnas.

---

## 3. Tablas: atributos, claves y regla de conversión

### 3.1 `persona` — C1 (entidad fuerte) + C8 (compuestos)

| Columna | Tipo | Nulo | Clave / restricción |
|---|---|---|---|
| id_persona | INT UNSIGNED AUTO_INCREMENT | NO | **PK** |
| tipo_documento | CHAR(2) | NO | CHECK IN ('CC','TI','CE','PA') · UNIQUE con numero_documento |
| numero_documento | VARCHAR(20) | NO | UNIQUE con tipo_documento (RN-29) |
| nombres | VARCHAR(60) | NO | |
| apellidos | VARCHAR(60) | NO | |
| correo | VARCHAR(120) | NO | UNIQUE (RN-29) · CHECK LIKE '%_@_%._%' |
| telefono | VARCHAR(20) | SÍ | |

Los atributos compuestos *documento* y *nombre* se descomponen en sus partes
simples (C8).

### 3.2 `funcionario` — C7 (subclase de persona, parcial y solapada)

| Columna | Tipo | Nulo | Clave / restricción |
|---|---|---|---|
| id_persona | INT UNSIGNED | NO | **PK** y FK → persona |
| cargo | VARCHAR(60) | NO | |
| dependencia | VARCHAR(80) | NO | |
| fecha_vinculacion | DATE | NO | |
| activo | TINYINT(1) | NO | DEFAULT 1 · CHECK IN (0,1) |

### 3.3 `solicitante` — C7 (subclase de persona, parcial y solapada)

| Columna | Tipo | Nulo | Clave / restricción |
|---|---|---|---|
| id_persona | INT UNSIGNED | NO | **PK** y FK → persona |
| codigo_institucional | VARCHAR(15) | SÍ | UNIQUE (los externos no tienen código; MySQL permite varios NULL en UNIQUE) |
| programa | VARCHAR(100) | SÍ | |
| vinculo | VARCHAR(15) | NO | CHECK IN ('ESTUDIANTE','DOCENTE','ADMINISTRATIVO','EXTERNO') |

El solapamiento se obtiene porque nada impide que un mismo `id_persona` esté a
la vez en `funcionario` y en `solicitante`. La especialización es parcial porque
nada obliga a que una persona esté en alguna de las dos.

### 3.4 `tipo_objeto` — C1

| Columna | Tipo | Nulo | Clave / restricción |
|---|---|---|---|
| id_tipo | INT UNSIGNED AUTO_INCREMENT | NO | **PK** |
| nombre | VARCHAR(50) | NO | UNIQUE |
| plazo_disposicion_dias | SMALLINT UNSIGNED | NO | CHECK > 0 (RN-28) |

### 3.5 `lugar` — C1

| Columna | Tipo | Nulo | Clave / restricción |
|---|---|---|---|
| id_lugar | INT UNSIGNED AUTO_INCREMENT | NO | **PK** |
| nombre | VARCHAR(100) | NO | UNIQUE con edificio |
| edificio | VARCHAR(60) | NO | UNIQUE con nombre |

### 3.6 `estado_objeto`, `estado_reclamacion`, `estado_reporte` — C1 (catálogos)

| Columna | Tipo | Nulo | Clave / restricción |
|---|---|---|---|
| id_estado | TINYINT UNSIGNED | NO | **PK** (valor fijo, sin AUTO_INCREMENT) |
| codigo | VARCHAR(20) | NO | UNIQUE |
| descripcion | VARCHAR(200) | NO | |

Valores fijos, que se cargan en `01_schema.sql` porque los CHECK y los triggers
los usan:

| Tabla | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| estado_objeto | DISPONIBLE | EN_VERIFICACION | ENTREGADO | DISPUESTO | — |
| estado_reclamacion | PENDIENTE | EN_VERIFICACION | APROBADA | RECHAZADA | CANCELADA |
| estado_reporte | ABIERTO | CON_COINCIDENCIA | CERRADO | — | — |

### 3.7 `objeto` — C1 + C2 (R1 clasifica, R2 encontrado_en, R3 tiene_estado, R4 registra) + C9

| Columna | Tipo | Nulo | Clave / restricción |
|---|---|---|---|
| id_objeto | INT UNSIGNED AUTO_INCREMENT | NO | **PK** (RN-01) |
| id_tipo | INT UNSIGNED | NO | FK → tipo_objeto |
| id_lugar | INT UNSIGNED | NO | FK → lugar |
| id_estado | TINYINT UNSIGNED | NO | FK → estado_objeto · DEFAULT 1 (DISPONIBLE) |
| id_funcionario_registro | INT UNSIGNED | NO | FK → funcionario (RN-10) |
| descripcion_publica | VARCHAR(200) | NO | |
| descripcion_interna | TEXT | NO | |
| fecha_hallazgo | DATETIME | NO | CHECK `chk_objeto_fechas`: fecha_hallazgo ≤ fecha_registro (RN-09) · no futura: trigger (RN-08) |
| fecha_registro | DATETIME | NO | DEFAULT CURRENT_TIMESTAMP (RN-01) |
| foto_url | VARCHAR(255) | SÍ | |
| observaciones | TEXT | SÍ | |

El atributo derivado `dias_sin_reclamar` **no** se almacena (C9). Se calcula con
`DATEDIFF(COALESCE(entrega.fecha_entrega, NOW()), objeto.fecha_hallazgo)`.

### 3.8 `rasgo_oculto` — C5 (entidad débil, propietaria objeto)

| Columna | Tipo | Nulo | Clave / restricción |
|---|---|---|---|
| id_objeto | INT UNSIGNED | NO | **PK** (1/2) y FK → objeto |
| numero_rasgo | TINYINT UNSIGNED | NO | **PK** (2/2), clave parcial · CHECK > 0 |
| pregunta | VARCHAR(200) | NO | |
| respuesta_secreta | VARCHAR(150) | NO | |

### 3.9 `historial_estado` — C5 (entidad débil, propietaria objeto) + C2 (R7, R8)

| Columna | Tipo | Nulo | Clave / restricción |
|---|---|---|---|
| id_objeto | INT UNSIGNED | NO | **PK** (1/2) y FK → objeto |
| numero_secuencia | SMALLINT UNSIGNED | NO | **PK** (2/2), clave parcial · CHECK > 0 |
| id_estado | TINYINT UNSIGNED | NO | FK → estado_objeto (estado al que pasó) |
| id_funcionario | INT UNSIGNED | NO | FK → funcionario (RN-21) |
| fecha_cambio | DATETIME | NO | DEFAULT CURRENT_TIMESTAMP |
| motivo | VARCHAR(200) | NO | |

No se guarda el "estado anterior": es el `id_estado` de la fila con
`numero_secuencia - 1`, y guardarlo duplicaría un dato.

### 3.10 `reclamacion` — C1 + C2 (R9 recibe, R10 presenta, R11 verifica, R12 tiene_estado_rec)

| Columna | Tipo | Nulo | Clave / restricción |
|---|---|---|---|
| id_reclamacion | INT UNSIGNED AUTO_INCREMENT | NO | **PK** |
| id_objeto | INT UNSIGNED | NO | FK → objeto (RN-02) |
| id_persona | INT UNSIGNED | NO | FK → persona (RN-02) |
| id_estado | TINYINT UNSIGNED | NO | FK → estado_reclamacion · DEFAULT 1 (PENDIENTE) |
| id_funcionario_verifica | INT UNSIGNED | SÍ | FK → funcionario (NULL mientras está PENDIENTE) |
| fecha_solicitud | DATETIME | NO | DEFAULT CURRENT_TIMESTAMP |
| informacion_verificacion | TEXT | NO | Datos que aporta el reclamante para probar la propiedad |
| observaciones | TEXT | SÍ | |
| fecha_resolucion | DATETIME | SÍ | CHECK `chk_reclamacion_fechas`: NULL o ≥ fecha_solicitud (RN-17) |
| aprobada_objeto | INT UNSIGNED, GENERATED ALWAYS AS (IF(id_estado = 3, id_objeto, NULL)) STORED | SÍ | UNIQUE (RN-12) |

Restricciones adicionales:

- **UNIQUE (id_reclamacion, id_objeto)** (`uq_reclamacion_objeto`). Es una
  superclave, no una candidata, porque id_reclamacion ya es única. MySQL la
  exige como destino de las FK compuestas de `respuesta_rasgo` y `entrega`.
- **CHECK `chk_reclamacion_resuelta`** (RN-16): si id_estado ∈ {3 APROBADA,
  4 RECHAZADA}, entonces id_funcionario_verifica y fecha_resolucion NO son NULL.
- **RN-12 de forma declarativa:** `aprobada_objeto` vale id_objeto solo cuando la
  reclamación está APROBADA y NULL en otro caso. Como UNIQUE admite varios NULL
  pero no dos valores iguales, no puede haber dos reclamaciones aprobadas del
  mismo objeto.

### 3.11 `respuesta_rasgo` — C3 (relación N:M R13 *responde* entre reclamacion y rasgo_oculto)

| Columna | Tipo | Nulo | Clave / restricción |
|---|---|---|---|
| id_reclamacion | INT UNSIGNED | NO | **PK** (1/2) · FK compuesta (id_reclamacion, id_objeto) → reclamacion |
| numero_rasgo | TINYINT UNSIGNED | NO | **PK** (2/2) · FK compuesta (id_objeto, numero_rasgo) → rasgo_oculto |
| id_objeto | INT UNSIGNED | NO | Parte de ambas FK compuestas (RN-19) |
| respuesta_dada | VARCHAR(150) | NO | Atributo propio de la relación |
| coincide | TINYINT(1) | SÍ | Atributo propio · NULL = sin evaluar · CHECK IN (0,1) |

**Sobre la regla C3:** la PK de `rasgo_oculto` es (id_objeto, numero_rasgo), así
que la PK "natural" de la asociativa sería (id_reclamacion, id_objeto,
numero_rasgo). Como id_reclamacion ya determina id_objeto, la clave mínima
(candidata) es (id_reclamacion, numero_rasgo), y esa se toma como PK. El
`id_objeto` se conserva como columna para que las **dos FK compuestas**
garanticen RN-19: el rasgo respondido pertenece al mismo objeto de la
reclamación. Esta redundancia controlada se justifica en §8.

`coincide` **no** es derivado: no se calcula comparando cadenas, sino que el
funcionario lo decide (una respuesta "perro labrador" coincide con "un labrador
dorado" aunque el texto sea distinto).

### 3.12 `entrega` — C1 + C4 (R14 y R15, ambas 1:1) + C2 (R16, R17)

| Columna | Tipo | Nulo | Clave / restricción |
|---|---|---|---|
| id_entrega | INT UNSIGNED AUTO_INCREMENT | NO | **PK** |
| id_objeto | INT UNSIGNED | NO | FK → objeto · **UNIQUE** (C4, RN-03) |
| id_reclamacion | INT UNSIGNED | NO | **UNIQUE** (C4) · FK compuesta (id_reclamacion, id_objeto) → reclamacion (RN-13) |
| id_funcionario_entrega | INT UNSIGNED | NO | FK → funcionario (RN-07, RN-10) |
| id_persona_recibe | INT UNSIGNED | NO | FK → persona (RN-07) |
| fecha_entrega | DATETIME | NO | DEFAULT CURRENT_TIMESTAMP · ≥ objeto.fecha_registro: trigger (RN-05) |
| observaciones | TEXT | SÍ | |

**Regla C4:** las relaciones 1:1 objeto–entrega y reclamación–entrega tienen
participación total del lado de `entrega` (toda entrega es de un objeto y sale
de una reclamación), por eso las FK con UNIQUE van en `entrega`. El UNIQUE sobre
`id_objeto` hace que RN-03 (*no entregar dos veces*) sea **declarativa**: un
segundo INSERT del mismo objeto falla con error de clave duplicada, sin
necesidad de trigger.

`id_persona_recibe` no se deriva de `reclamacion.id_persona`, porque quien
recibe puede ser un tercero autorizado por el dueño.

### 3.13 `reporte_perdida` — C1 + C2 (R18, R19, R20, R21)

| Columna | Tipo | Nulo | Clave / restricción |
|---|---|---|---|
| id_reporte | INT UNSIGNED AUTO_INCREMENT | NO | **PK** |
| id_persona | INT UNSIGNED | NO | FK → persona (RN-23) |
| id_tipo | INT UNSIGNED | NO | FK → tipo_objeto |
| id_lugar | INT UNSIGNED | SÍ | FK → lugar (opcional: participación parcial en R20) |
| id_estado | TINYINT UNSIGNED | NO | FK → estado_reporte · DEFAULT 1 (ABIERTO) |
| descripcion | TEXT | NO | |
| fecha_perdida | DATE | NO | CHECK `chk_reporte_fechas`: fecha_perdida ≤ fecha_reporte (RN-23) |
| fecha_reporte | DATETIME | NO | DEFAULT CURRENT_TIMESTAMP |

### 3.14 `coincidencia` — C3 (relación N:M R22 *coincide_con* entre reporte_perdida y objeto) + C2 (R23)

| Columna | Tipo | Nulo | Clave / restricción |
|---|---|---|---|
| id_reporte | INT UNSIGNED | NO | **PK** (1/2) y FK → reporte_perdida |
| id_objeto | INT UNSIGNED | NO | **PK** (2/2) y FK → objeto (RN-24) |
| id_funcionario | INT UNSIGNED | NO | FK → funcionario (quién cruzó) |
| fecha_cruce | DATETIME | NO | DEFAULT CURRENT_TIMESTAMP |
| resultado | VARCHAR(12) | NO | DEFAULT 'POSIBLE' · CHECK IN ('POSIBLE','CONFIRMADA','DESCARTADA') |
| observaciones | TEXT | SÍ | |

`resultado` usa CHECK y no un catálogo porque no es un estado del ciclo de vida
con transiciones: es una calificación del cruce con tres valores fijos.

### 3.15 `disposicion_final` — C1 + C4 (R24, 1:1 con objeto) + C2 (R25) + C7 (superclase)

| Columna | Tipo | Nulo | Clave / restricción |
|---|---|---|---|
| id_disposicion | INT UNSIGNED AUTO_INCREMENT | NO | **PK** |
| id_objeto | INT UNSIGNED | NO | FK → objeto · **UNIQUE** (C4, RN-26) |
| id_funcionario_autoriza | INT UNSIGNED | NO | FK → funcionario (RN-10) |
| tipo_disposicion | VARCHAR(20) | NO | Discriminador · CHECK IN ('DONACION','DESTRUCCION','ENTREGA_AUTORIDAD') |
| fecha_disposicion | DATETIME | NO | DEFAULT CURRENT_TIMESTAMP · plazo vencido: trigger (RN-25) |
| observaciones | TEXT | SÍ | |

### 3.16 `donacion`, `destruccion`, `entrega_autoridad` — C7 (subclases, total y disyunta)

| Tabla | Columna | Tipo | Nulo | Clave / restricción |
|---|---|---|---|---|
| donacion | id_disposicion | INT UNSIGNED | NO | **PK** y FK → disposicion_final |
| | entidad_beneficiaria | VARCHAR(120) | NO | |
| | nit_beneficiaria | VARCHAR(20) | NO | |
| destruccion | id_disposicion | INT UNSIGNED | NO | **PK** y FK → disposicion_final |
| | metodo | VARCHAR(80) | NO | |
| | numero_acta | VARCHAR(30) | NO | UNIQUE |
| entrega_autoridad | id_disposicion | INT UNSIGNED | NO | **PK** y FK → disposicion_final |
| | autoridad | VARCHAR(120) | NO | |
| | numero_oficio | VARCHAR(30) | NO | UNIQUE |

La disyunción (la subclase coincide con `tipo_disposicion`) se valida con un
trigger en cada subclase. La totalidad (toda disposición tiene su fila de
subclase) se garantiza al insertar ambas filas en la misma transacción (RN-27).

### 3.17 Resumen de conversión

| Elemento del ER/EER | Regla | Resultado |
|---|---|---|
| PERSONA, TIPO_OBJETO, LUGAR, ESTADO_*, OBJETO, RECLAMACION, ENTREGA, REPORTE_PERDIDA, DISPOSICION_FINAL | C1 | Una tabla cada una |
| documento, nombre (compuestos) | C8 | tipo_documento + numero_documento; nombres + apellidos |
| dias_sin_reclamar (derivado) | C9 | No se almacena |
| FUNCIONARIO, SOLICITANTE | C7 | Tabla con PK = FK → persona |
| DONACION, DESTRUCCION, ENTREGA_AUTORIDAD | C7 | Tabla con PK = FK → disposicion_final |
| RASGO_OCULTO, HISTORIAL_ESTADO (débiles) | C5 | PK (id_objeto, clave parcial) |
| R1–R4, R7–R12, R16–R21, R23, R25 (1:N) | C2 | FK en el lado N |
| R14, R15, R24 (1:1) | C4 | FK + UNIQUE en entrega / disposicion_final |
| R13 responde, R22 coincide_con (N:M) | C3 | respuesta_rasgo, coincidencia |
| Multivalorados | C6 | No hay en el modelo (ver Entrega 1, §3.4) |

---

## 4. Claves: superclaves, candidatas, primaria y alternas

En clase: una **superclave** es cualquier conjunto de atributos que identifica
una fila; una **clave candidata** es una superclave mínima; de las candidatas se
elige una como **PK** y las demás quedan como **claves alternas** (UNIQUE).

| Tabla | Claves candidatas | PK elegida | Alternas (UNIQUE) | Por qué esa PK |
|---|---|---|---|---|
| persona | {id_persona}, {tipo_documento, numero_documento}, {correo} | id_persona | (tipo_documento, numero_documento); correo | Subrogada: el documento puede cambiar (TI → CC al cumplir 18) y el correo también. |
| funcionario | {id_persona} | id_persona | — | Hereda la de la superclase (C7). |
| solicitante | {id_persona}, {codigo_institucional}\* | id_persona | codigo_institucional | \* Candidata solo entre los no nulos; los externos no tienen código. |
| tipo_objeto | {id_tipo}, {nombre} | id_tipo | nombre | Subrogada y corta para usar en FK. |
| lugar | {id_lugar}, {nombre, edificio} | id_lugar | (nombre, edificio) | Evita una FK compuesta de dos VARCHAR. |
| estado_* | {id_estado}, {codigo} | id_estado | codigo | Entero fijo, usado en CHECK y triggers. |
| objeto | {id_objeto} | id_objeto | — | No hay otra combinación que identifique un objeto: dos celulares negros pueden hallarse en el mismo lugar a la misma hora. |
| rasgo_oculto | {id_objeto, numero_rasgo} | (id_objeto, numero_rasgo) | — | Entidad débil (C5). |
| historial_estado | {id_objeto, numero_secuencia} | (id_objeto, numero_secuencia) | — | Entidad débil (C5). |
| reclamacion | {id_reclamacion} | id_reclamacion | aprobada_objeto (solo valores no nulos) | {id_objeto, id_persona} **no** es candidata: una persona puede volver a reclamar tras un rechazo. |
| respuesta_rasgo | {id_reclamacion, numero_rasgo} | (id_reclamacion, numero_rasgo) | — | {id_reclamacion, id_objeto, numero_rasgo} es superclave pero no mínima. |
| entrega | {id_entrega}, {id_objeto}, {id_reclamacion} | id_entrega | id_objeto; id_reclamacion | Las tres son candidatas por las 1:1; se usa una subrogada para que la entrega tenga su propio número de acta. |
| reporte_perdida | {id_reporte} | id_reporte | — | |
| coincidencia | {id_reporte, id_objeto} | (id_reporte, id_objeto) | — | Asociativa N:M (C3). |
| disposicion_final | {id_disposicion}, {id_objeto} | id_disposicion | id_objeto | Igual criterio que entrega. |
| donacion | {id_disposicion} | id_disposicion | — | C7. |
| destruccion | {id_disposicion}, {numero_acta} | id_disposicion | numero_acta | C7. |
| entrega_autoridad | {id_disposicion}, {numero_oficio} | id_disposicion | numero_oficio | C7. |

---

## 5. Políticas de las claves foráneas

Criterio de la clase, aplicado a cada FK:

- **¿Puede el hijo existir sin el padre?**
  - **No, y el hijo es parte del padre** (entidad débil o subclase) → `ON DELETE CASCADE`.
  - **No, y el hijo es historia que se debe conservar** → `ON DELETE RESTRICT`
    (no se puede borrar el padre mientras tenga hijos).
  - **Sí** (la relación es opcional) → `ON DELETE SET NULL`.
- **ON UPDATE:** todas las PK son subrogadas y nunca cambian, así que se usa
  `ON UPDATE CASCADE` donde el borrado es CASCADE y `ON UPDATE RESTRICT` en el
  resto.

Restricción del motor: MySQL no permite acciones referenciales (CASCADE o
SET NULL) sobre columnas que se usan en un CHECK o en una columna generada. Por
eso las FK de `reclamacion.id_estado`, `reclamacion.id_objeto` y
`reclamacion.id_funcionario_verifica` son RESTRICT, que además es lo que pide
RN-11.

| Tabla hija | FK | → Padre | ON DELETE | ON UPDATE | Justificación |
|---|---|---|---|---|---|
| funcionario | id_persona | persona | CASCADE | CASCADE | La subclase es parte de la persona (C7). En la práctica el borrado lo frenan las RESTRICT de las tablas que referencian a funcionario. |
| solicitante | id_persona | persona | CASCADE | CASCADE | Igual. |
| objeto | id_tipo | tipo_objeto | RESTRICT | RESTRICT | No se borra un tipo en uso. |
| objeto | id_lugar | lugar | RESTRICT | RESTRICT | El lugar del hallazgo es obligatorio. |
| objeto | id_estado | estado_objeto | RESTRICT | RESTRICT | Catálogo fijo. |
| objeto | id_funcionario_registro | funcionario | RESTRICT | RESTRICT | Se debe conservar quién registró. |
| rasgo_oculto | id_objeto | objeto | CASCADE | CASCADE | Entidad débil (C5). |
| historial_estado | id_objeto | objeto | CASCADE | CASCADE | Entidad débil (C5). |
| historial_estado | id_estado | estado_objeto | RESTRICT | RESTRICT | Catálogo. |
| historial_estado | id_funcionario | funcionario | RESTRICT | RESTRICT | Trazabilidad (RN-21). |
| reclamacion | id_objeto | objeto | RESTRICT | RESTRICT | Historial de reclamaciones (RN-11). |
| reclamacion | id_persona | persona | RESTRICT | RESTRICT | RN-02, RN-11. |
| reclamacion | id_estado | estado_reclamacion | RESTRICT | RESTRICT | Catálogo; columna usada en CHECK y en columna generada. |
| reclamacion | id_funcionario_verifica | funcionario | RESTRICT | RESTRICT | Quién resolvió (RN-16); columna usada en CHECK. |
| respuesta_rasgo | (id_reclamacion, id_objeto) | reclamacion | CASCADE | CASCADE | La respuesta es parte de la reclamación. |
| respuesta_rasgo | (id_objeto, numero_rasgo) | rasgo_oculto | CASCADE | CASCADE | Sin rasgo no hay respuesta. |
| entrega | id_objeto | objeto | RESTRICT | RESTRICT | Historia de la entrega. |
| entrega | (id_reclamacion, id_objeto) | reclamacion | RESTRICT | RESTRICT | Cuál reclamación fue aprobada (RN-11, RN-13). |
| entrega | id_funcionario_entrega | funcionario | RESTRICT | RESTRICT | RN-07. |
| entrega | id_persona_recibe | persona | RESTRICT | RESTRICT | RN-07. |
| reporte_perdida | id_persona | persona | RESTRICT | RESTRICT | RN-23. |
| reporte_perdida | id_tipo | tipo_objeto | RESTRICT | RESTRICT | |
| reporte_perdida | id_lugar | lugar | **SET NULL** | RESTRICT | El reporte puede existir sin lugar (participación parcial en R20). |
| reporte_perdida | id_estado | estado_reporte | RESTRICT | RESTRICT | Catálogo. |
| coincidencia | id_reporte | reporte_perdida | CASCADE | CASCADE | El cruce no existe sin el reporte. |
| coincidencia | id_objeto | objeto | CASCADE | CASCADE | El cruce no existe sin el objeto. |
| coincidencia | id_funcionario | funcionario | RESTRICT | RESTRICT | Quién cruzó. |
| disposicion_final | id_objeto | objeto | RESTRICT | RESTRICT | Acta legal de la disposición. |
| disposicion_final | id_funcionario_autoriza | funcionario | RESTRICT | RESTRICT | RN-10. |
| donacion / destruccion / entrega_autoridad | id_disposicion | disposicion_final | CASCADE | CASCADE | Subclase (C7). |

---

## 6. Dependencias funcionales

Notación X → Y: "X determina funcionalmente a Y". Solo se listan las DF no
triviales. Tipos vistos en clase:

- **Completa:** Y depende de toda la clave X.
- **Parcial:** Y depende de una parte de una clave compuesta (viola 2FN).
- **Transitiva:** X → Z → Y, con Z no clave (viola 3FN).

| Tabla | Dependencias funcionales | Tipo | Forma normal |
|---|---|---|---|
| persona | id_persona → tipo_documento, numero_documento, nombres, apellidos, correo, telefono · (tipo_documento, numero_documento) → id_persona, … · correo → id_persona, … | Completas; todos los determinantes son claves candidatas | BCNF |
| funcionario | id_persona → cargo, dependencia, fecha_vinculacion, activo | Completa | BCNF |
| solicitante | id_persona → codigo_institucional, programa, vinculo · codigo_institucional → id_persona, … | Completas | BCNF |
| tipo_objeto | id_tipo → nombre, plazo_disposicion_dias · nombre → id_tipo, plazo_disposicion_dias | Completas | BCNF |
| lugar | id_lugar → nombre, edificio · (nombre, edificio) → id_lugar | Completas | BCNF |
| estado_* | id_estado → codigo, descripcion · codigo → id_estado, descripcion | Completas | BCNF |
| objeto | id_objeto → id_tipo, id_lugar, id_estado, id_funcionario_registro, descripcion_publica, descripcion_interna, fecha_hallazgo, fecha_registro, foto_url, observaciones | Completa. No hay transitivas: el edificio y el plazo están en sus propias tablas. | BCNF |
| rasgo_oculto | (id_objeto, numero_rasgo) → pregunta, respuesta_secreta | Completa: la pregunta depende del objeto **y** del número | BCNF |
| historial_estado | (id_objeto, numero_secuencia) → id_estado, id_funcionario, fecha_cambio, motivo | Completa | BCNF |
| reclamacion | id_reclamacion → id_objeto, id_persona, id_estado, id_funcionario_verifica, fecha_solicitud, informacion_verificacion, observaciones, fecha_resolucion · (id_estado, id_objeto) → aprobada_objeto | La segunda es transitiva, pero sobre una columna **generada** por el motor (ver §8) | 3FN en las columnas almacenadas por el usuario |
| respuesta_rasgo | (id_reclamacion, numero_rasgo) → respuesta_dada, coincide · id_reclamacion → id_objeto | La segunda es **parcial** (ver §8) | 1FN formal; redundancia controlada |
| entrega | id_entrega → todo · id_objeto → todo · id_reclamacion → todo | Completas; los tres determinantes son candidatos | BCNF |
| reporte_perdida | id_reporte → id_persona, id_tipo, id_lugar, id_estado, descripcion, fecha_perdida, fecha_reporte | Completa | BCNF |
| coincidencia | (id_reporte, id_objeto) → id_funcionario, fecha_cruce, resultado, observaciones | Completa | BCNF |
| disposicion_final | id_disposicion → todo · id_objeto → todo | Completas | BCNF |
| donacion | id_disposicion → entidad_beneficiaria, nit_beneficiaria | Completa | BCNF |
| destruccion | id_disposicion → metodo, numero_acta · numero_acta → id_disposicion, metodo | Completas | BCNF |
| entrega_autoridad | id_disposicion → autoridad, numero_oficio · numero_oficio → id_disposicion, autoridad | Completas | BCNF |

**¿Por qué `nit_beneficiaria → entidad_beneficiaria` no rompe 3FN en `donacion`?**
Si una misma entidad recibiera muchas donaciones, su nombre se repetiría y sí
habría una dependencia transitiva. Con el volumen esperado (pocas donaciones al
año), el grupo decidió **no** crear una tabla `entidad_beneficiaria`. Esta
decisión se declara como desnormalización en §8.

---

## 7. Ejemplo de normalización: de la planilla en papel a BCNF

### 7.1 La planilla de la oficina (forma no normalizada, 0FN)

Así lleva hoy la oficina el control en una hoja de cálculo. Cada fila es un
objeto; las reclamaciones y los rasgos se apilan en la misma celda.

| N° | Tipo | Plazo (días) | Descripción | Hallazgo | Lugar | Edificio | Registró | Cargo registró | Estado | Preguntas / respuestas | Reclamantes | Entregado a | Entregó | Fecha entrega |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 15 | Celular | 90 | Celular negro, Samsung A54, funda azul | 03/11/2026 10:00 | Biblioteca Sala 2 | Edificio 3 | Laura Gómez | Auxiliar | Entregado | ¿Fondo de pantalla? → perro; ¿Calcomanía? → UTP | Ana Ruiz (CC 1088, ana@utp.edu.co, 04/11, Rechazada); Pedro Díaz (CC 1093, pedro@utp.edu.co, 05/11, Aprobada) | Pedro Díaz | Laura Gómez | 06/11/2026 |
| 16 | Celular | 90 | iPhone 13 blanco | 04/11/2026 15:30 | Cafetería central | Edificio 1 | Laura Gómez | Auxiliar | Disponible | ¿Funda? → ninguna | Ana Ruiz (CC 1088, ana@utp.edu.co, 07/11, Pendiente) | | | |

**Anomalías que produce esta planilla:**

- **De inserción:** no se puede registrar el lugar "Coliseo" ni el plazo del tipo
  "Paraguas" hasta que se encuentre un objeto allí o de ese tipo.
- **De actualización:** si Ana Ruiz cambia su correo, hay que buscarlo y
  corregirlo en cada celda donde aparece (filas 15 y 16). Si se olvida una, la
  base queda inconsistente. Lo mismo ocurre si cambia el plazo de "Celular".
- **De eliminación:** si se borra el objeto 16, se pierde que la Cafetería central
  está en el Edificio 1 y, si era su única reclamación, todos los datos de
  contacto de Ana.
- **De consulta:** "¿cuántas reclamaciones pendientes hay?" obliga a partir el
  texto de una celda.

### 7.2 Primera forma normal (1FN)

**Regla:** todos los valores son atómicos y no hay grupos repetidos.

Se separan los grupos repetidos (reclamantes, preguntas) en sus propias
relaciones, y los valores compuestos (nombre, documento) en atributos simples:

```
OBJETO_1FN(n_objeto, tipo, plazo, descripcion, fecha_hallazgo, lugar, edificio,
           doc_registro, nombre_registro, cargo_registro, estado,
           doc_recibe, nombre_recibe, doc_entrega, nombre_entrega, fecha_entrega)

RASGO_1FN(n_objeto, n_rasgo, pregunta, respuesta)

RECLAMACION_1FN(n_objeto, doc_reclamante, fecha_solicitud, nombres, apellidos, correo,
                descripcion_objeto, tipo, estado_reclamacion)
```

`RECLAMACION_1FN` queda con clave compuesta (n_objeto, doc_reclamante,
fecha_solicitud) y todavía arrastra datos del objeto.

### 7.3 Segunda forma normal (2FN)

**Regla:** 1FN y ningún atributo no clave depende de **una parte** de la clave.

En `RECLAMACION_1FN`, con clave (n_objeto, doc_reclamante, fecha_solicitud), hay
dependencias **parciales**:

- doc_reclamante → nombres, apellidos, correo
- n_objeto → descripcion_objeto, tipo

Se extraen esas dependencias:

```
PERSONA_2FN(doc, nombres, apellidos, correo)
RECLAMACION_2FN(id_reclamacion, n_objeto, doc_reclamante, fecha_solicitud, estado_reclamacion)
```

`descripcion_objeto` y `tipo` ya están en OBJETO. Se introduce `id_reclamacion`
porque la clave natural no siempre es mínima ni estable (la misma persona puede
reclamar dos veces el mismo día tras un rechazo).

`RASGO_1FN` ya está en 2FN: pregunta y respuesta dependen de la clave completa
(n_objeto, n_rasgo).

### 7.4 Tercera forma normal (3FN)

**Regla:** 2FN y ningún atributo no clave depende de otro atributo no clave
(sin dependencias **transitivas**).

En `OBJETO_1FN`, con clave n_objeto:

| Dependencia transitiva | Cadena | Se extrae a |
|---|---|---|
| plazo | n_objeto → tipo → plazo | `tipo_objeto(id_tipo, nombre, plazo_disposicion_dias)` |
| edificio | n_objeto → lugar → edificio | `lugar(id_lugar, nombre, edificio)` |
| nombre_registro, cargo_registro | n_objeto → doc_registro → nombre, cargo | `persona` + `funcionario` |
| nombre_recibe, nombre_entrega | n_objeto → doc_recibe → nombre | `persona` |
| doc_recibe, doc_entrega, fecha_entrega | Solo existen si el objeto se entregó; dependen del hecho "entrega", no del objeto | `entrega(id_entrega, id_objeto, id_reclamacion, id_funcionario_entrega, id_persona_recibe, fecha_entrega)` |
| estado (texto) | n_objeto → estado → descripción del estado | `estado_objeto(id_estado, codigo, descripcion)` |

Resultado en 3FN: `persona`, `funcionario`, `tipo_objeto`, `lugar`,
`estado_objeto`, `objeto`, `rasgo_oculto`, `reclamacion`, `estado_reclamacion` y
`entrega`, que son exactamente las tablas del §3.

### 7.5 Forma normal de Boyce-Codd (BCNF)

**Regla:** para toda DF no trivial X → Y, X es superclave.

Se revisan las tablas con más de una clave candidata, que es donde 3FN y BCNF
pueden diferir:

- `persona`: los determinantes id_persona, (tipo_documento, numero_documento) y
  correo son todos claves candidatas → **BCNF**.
- `entrega`: id_entrega, id_objeto e id_reclamacion son claves candidatas →
  **BCNF**.
- `lugar`: id_lugar y (nombre, edificio) son candidatas → **BCNF**.

Ninguna tabla tiene un determinante que no sea clave, salvo las dos
redundancias controladas que se justifican en §8.

### 7.6 Anomalías eliminadas

| Anomalía en la planilla | Cómo la elimina el esquema |
|---|---|
| No se puede crear un lugar o un tipo sin objetos | `lugar` y `tipo_objeto` son tablas independientes. |
| Cambiar el correo de una persona exige editar muchas celdas | El correo se guarda una sola vez en `persona`. |
| Cambiar el plazo de un tipo exige editar todos sus objetos | El plazo se guarda una sola vez en `tipo_objeto`. |
| Borrar un objeto borra los datos del reclamante y del lugar | Persona y lugar viven en sus tablas; además, las FK RESTRICT impiden borrar objetos con historia. |
| Contar reclamaciones pendientes exige partir texto | Cada reclamación es una fila de `reclamacion` con su `id_estado`. |
| Se puede escribir "Entregado" en un objeto sin datos de entrega | El estado ENTREGADO solo se asigna en la transacción que inserta en `entrega` (RN-06, RN-31). |

---

## 8. Desnormalizaciones y redundancias controladas (justificación)

El esquema está en 3FN/BCNF salvo los cuatro puntos siguientes. Cada uno es
deliberado y su consistencia está garantizada por el motor, no por el
programador.

| # | Dónde | Redundancia | Por qué se acepta | Cómo se evita la inconsistencia |
|---|---|---|---|---|
| D1 | `objeto.id_estado` | El estado actual también se puede obtener de la última fila de `historial_estado`. | Lo usan todas las consultas del catálogo, el CHECK de transiciones y el filtro de "disponibles". Sacarlo del historial exigiría una subconsulta MAX() por fila. | Toda operación que cambia el estado lo hace en una transacción que actualiza `objeto` e inserta en `historial_estado` (RN-21, RN-31). |
| D2 | `respuesta_rasgo.id_objeto` | Depende parcialmente de la clave (id_reclamacion → id_objeto). Formalmente viola 2FN. | Permite que RN-19 (*la respuesta es a un rasgo del mismo objeto*) sea **declarativa** con dos FK compuestas, en vez de un trigger. | Las dos FK compuestas obligan a que id_objeto sea a la vez el de la reclamación y el del rasgo. No puede divergir, así que no hay anomalía de actualización. |
| D3 | `reclamacion.aprobada_objeto` | Columna derivada de (id_estado, id_objeto): dependencia transitiva. | Permite que RN-12 (*máximo una aprobada por objeto*) sea **declarativa** con UNIQUE. | Es `GENERATED ALWAYS … STORED`: el motor la calcula y nadie puede escribirla. |
| D4 | `donacion.nit_beneficiaria → entidad_beneficiaria` | Si una entidad recibe varias donaciones, su nombre se repite. | Volumen muy bajo (pocas donaciones al año). Una tabla extra no aporta a las consultas pedidas. | Riesgo aceptado y documentado. Si el volumen creciera, se extraería `entidad_beneficiaria(nit, nombre)`. |

---

## 9. Restricciones nombradas (resumen para el DDL)

| Nombre | Tabla | Expresión | RN |
|---|---|---|---|
| chk_persona_tipo_doc | persona | tipo_documento IN ('CC','TI','CE','PA') | RN-29 |
| chk_persona_correo | persona | correo LIKE '%_@_%._%' | RN-29 |
| uq_persona_documento | persona | UNIQUE (tipo_documento, numero_documento) | RN-29 |
| uq_persona_correo | persona | UNIQUE (correo) | RN-29 |
| chk_funcionario_activo | funcionario | activo IN (0,1) | RN-10 |
| chk_solicitante_vinculo | solicitante | vinculo IN ('ESTUDIANTE','DOCENTE','ADMINISTRATIVO','EXTERNO') | — |
| chk_tipo_plazo | tipo_objeto | plazo_disposicion_dias > 0 | RN-28 |
| chk_objeto_fechas | objeto | fecha_hallazgo <= fecha_registro | RN-09 |
| chk_rasgo_numero | rasgo_oculto | numero_rasgo > 0 | — |
| chk_historial_secuencia | historial_estado | numero_secuencia > 0 | RN-21 |
| chk_reclamacion_fechas | reclamacion | fecha_resolucion IS NULL OR fecha_resolucion >= fecha_solicitud | RN-17 |
| chk_reclamacion_resuelta | reclamacion | id_estado NOT IN (3,4) OR (id_funcionario_verifica IS NOT NULL AND fecha_resolucion IS NOT NULL) | RN-16 |
| uq_reclamacion_aprobada | reclamacion | UNIQUE (aprobada_objeto) | RN-12 |
| uq_reclamacion_objeto | reclamacion | UNIQUE (id_reclamacion, id_objeto) | RN-13, RN-19 |
| chk_respuesta_coincide | respuesta_rasgo | coincide IS NULL OR coincide IN (0,1) | RN-18 |
| uq_entrega_objeto | entrega | UNIQUE (id_objeto) | RN-03 |
| uq_entrega_reclamacion | entrega | UNIQUE (id_reclamacion) | RN-13 |
| chk_reporte_fechas | reporte_perdida | fecha_perdida <= fecha_reporte | RN-23 |
| chk_coincidencia_resultado | coincidencia | resultado IN ('POSIBLE','CONFIRMADA','DESCARTADA') | RN-24 |
| chk_disposicion_tipo | disposicion_final | tipo_disposicion IN ('DONACION','DESTRUCCION','ENTREGA_AUTORIDAD') | RN-27 |
| uq_disposicion_objeto | disposicion_final | UNIQUE (id_objeto) | RN-26 |

Reglas que **no** pueden ser declarativas y van a triggers (`db/02_triggers.sql`):
RN-04, RN-05, RN-08, RN-10 (funcionario activo), RN-13 (estado APROBADA), RN-14,
RN-15, RN-18, RN-22, RN-25 y RN-27 (disyunción). En todas, la regla cruza tablas
o necesita la fecha actual, que MySQL no admite dentro de un CHECK.

Reglas que van en transacciones: RN-06, RN-20, RN-21, RN-27 (totalidad) y RN-31.
