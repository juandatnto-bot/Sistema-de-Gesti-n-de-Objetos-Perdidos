# Entrega 1 — Informe del Modelo Entidad-Relación

**Proyecto:** Sistema de Gestión de Objetos Perdidos — Universidad Tecnológica de Pereira
**Curso:** Bases de Datos (TS4B4) · **Profesor:** José Luis Tangarife
**Fecha de entrega:** 5 de diciembre de 2026

---

## 1. Alcance y método

El sistema registra los objetos que se encuentran en el campus, los publica en un
catálogo de consulta y gestiona las reclamaciones de quienes dicen ser sus dueños
hasta la entrega. El grupo añadió tres extensiones:

- **A. Reportes de pérdida:** el dueño reporta lo que perdió antes de que alguien
  lo encuentre, y un funcionario cruza esos reportes con los objetos registrados.
- **B. Verificación con rasgos ocultos:** al registrar un objeto se guardan
  preguntas y respuestas secretas, que el reclamante debe responder.
- **C. Disposición final:** los objetos no reclamados tras un plazo, definido por
  tipo de objeto, se donan, se destruyen o se entregan a una autoridad.

Para construir el modelo se siguió la secuencia vista en clase:

1. **Modelo conceptual (Unidad 2):** identificar entidades, atributos y relaciones
   a partir del enunciado, sin pensar todavía en tablas. Este informe es ese modelo.
2. **Clasificación de atributos (Unidad 2):** simple, compuesto, multivalorado,
   derivado e identificador.
3. **Diagrama ER (Unidad 3):** cardinalidades en notación (mín, máx) y
   participación total (mín = 1) o parcial (mín = 0).
4. **Entidades débiles (Unidad 3):** clave parcial y relación identificadora.
5. **EER (Unidad 3):** superclase/subclase, solo cuando las subclases tienen
   atributos o relaciones propias, con su restricción (total/parcial,
   disyunta/solapada).

El modelo lógico (tablas) y el físico (tipos de MySQL) se presentan en la
Entrega 2.

---

## 2. Análisis y justificación de los estados

El profesor propone como ejemplo el ciclo *encontrado → disponible → en
verificación → entregado*, y menciona que un objeto puede quedar mucho tiempo sin
reclamar. Para decidir qué estados son realmente necesarios, el grupo usó este
criterio: **un estado se guarda solo si cambia lo que se puede hacer con el objeto
y no se puede deducir de otros datos.**

### 2.1 Estados del objeto (4)

| Estado | Qué permite / impide | ¿Por qué se guarda? |
|---|---|---|
| **DISPONIBLE** | Aparece en el catálogo; admite reclamaciones; puede pasar a disposición final si vence el plazo. | Es el estado de trabajo normal. |
| **EN_VERIFICACION** | Sigue visible en el catálogo, pero marcado "en verificación"; bloquea la disposición final. | Hay un funcionario revisando una reclamación; no se puede deducir de otra columna sin recorrer las reclamaciones. |
| **ENTREGADO** | Estado final. Sale del catálogo; rechaza nuevas reclamaciones (RN-04). | Cierra el ciclo con una entrega. |
| **DISPUESTO** | Estado final. Sale del catálogo; rechaza nuevas reclamaciones (RN-04). | Cierra el ciclo con una disposición final (extensión C). |

**Estados descartados:**

- **ENCONTRADO.** Es un *evento*, no un estado. En el momento en que el funcionario
  registra el objeto, este ya está disponible para el público. El hallazgo ya
  queda guardado en el atributo `fecha_hallazgo`. Un estado ENCONTRADO separado
  no habilitaría ni impediría ninguna operación.
- **SIN_RECLAMAR / VENCIDO.** Es un dato **derivado**: se obtiene comparando los
  días transcurridos desde `fecha_hallazgo` con el plazo del tipo de objeto.
  Guardarlo como estado obligaría a actualizarlo todos los días y crearía una
  dependencia transitiva (estado → depende de fecha y plazo), con riesgo de
  inconsistencia. Se calcula en una consulta (Entrega 4).

```
                 ┌──────────────── (reclamación rechazada/cancelada) ───────────────┐
                 ▼                                                                  │
 [registro] → DISPONIBLE ──(inicia verificación)──→ EN_VERIFICACION ──(entrega)──→ ENTREGADO
                 │
                 └──(plazo vencido + disposición)──→ DISPUESTO
```

### 2.2 Estados de la reclamación (5)

| Estado | Significado |
|---|---|
| **PENDIENTE** | Recién presentada, nadie la ha revisado. Un objeto DISPONIBLE puede tener varias. |
| **EN_VERIFICACION** | Un funcionario revisa las respuestas a los rasgos ocultos. |
| **APROBADA** | El funcionario confirmó la propiedad. Habilita la entrega. Máximo una por objeto (RN-12). |
| **RECHAZADA** | Las respuestas no coinciden o falta información. Queda en el historial. |
| **CANCELADA** | El reclamante desiste. Se distingue de RECHAZADA porque no es una decisión del funcionario. |

### 2.3 Estados del reporte de pérdida (3)

| Estado | Significado |
|---|---|
| **ABIERTO** | El dueño reportó la pérdida y aún no hay cruce. |
| **CON_COINCIDENCIA** | Un funcionario encontró al menos un objeto que podría corresponder. |
| **CERRADO** | El objeto fue recuperado o el dueño cerró el reporte. |

Los estados se modelan como **entidades catálogo** (`estado_objeto`,
`estado_reclamacion`, `estado_reporte`) en lugar de valores sueltos. Así cada
estado tiene su descripción documentada en la base de datos, y la regla de
integridad referencial impide usar un estado inexistente.

---

## 3. Entidades y clasificación de atributos

Convenciones: **S** simple · **C** compuesto · **M** multivalorado · **D** derivado ·
**ID** identificador (clave) · **ID-P** clave parcial de entidad débil.

### 3.1 Entidades fuertes

**PERSONA** (superclase) — cualquier persona que interactúa con el sistema.

| Atributo | Clase | Descripción |
|---|---|---|
| id_persona | ID | Identificador interno |
| documento | C | Compuesto por `tipo_documento` (CC, TI, CE, PA) + `numero_documento`. Es identificador alterno. |
| nombre | C | Compuesto por `nombres` + `apellidos` |
| correo | S | Correo electrónico, único |
| telefono | S | Opcional |

**TIPO_OBJETO** — catálogo de tipos (celular, cuaderno, llaves…).

| Atributo | Clase | Descripción |
|---|---|---|
| id_tipo | ID | |
| nombre | S | Único |
| plazo_disposicion_dias | S | Días que el objeto permanece guardado antes de poder disponerse (extensión C) |

**LUGAR** — sitios del campus.

| Atributo | Clase | Descripción |
|---|---|---|
| id_lugar | ID | |
| nombre | S | Ej.: "Biblioteca Jorge Roa Martínez — Sala 2" |
| edificio | S | Ej.: "Edificio 3" |

**ESTADO_OBJETO, ESTADO_RECLAMACION, ESTADO_REPORTE** — catálogos.

| Atributo | Clase |
|---|---|
| id_estado | ID |
| codigo | S (único) |
| descripcion | S |

**OBJETO** — objeto encontrado y registrado.

| Atributo | Clase | Público / Interno | Descripción |
|---|---|---|---|
| id_objeto | ID | Público | Identificador del objeto (RN-01) |
| descripcion_publica | S | Público | Descripción genérica ("Celular de color negro") |
| descripcion_interna | S | Interno | Descripción detallada (marca, modelo, contenido, marcas visibles) |
| fecha_hallazgo | S | Público | Fecha y hora aproximada del hallazgo |
| fecha_registro | S | Interno | Momento en que se registró en el sistema (RN-01) |
| foto_url | S | Público | Ruta de la fotografía |
| observaciones | S | Interno | Notas del funcionario |
| dias_sin_reclamar | **D** | Interno | Días transcurridos desde el hallazgo hasta la entrega (o hasta hoy). No se almacena. |

**RECLAMACION** — solicitud de una persona sobre un objeto.

| Atributo | Clase | Descripción |
|---|---|---|
| id_reclamacion | ID | |
| fecha_solicitud | S | |
| informacion_verificacion | S | Lo que el reclamante declara para demostrar la propiedad (dónde lo perdió, señas) |
| observaciones | S | Notas del funcionario al resolver |
| fecha_resolucion | S | Cuándo se aprobó o rechazó |

**ENTREGA** — acto de devolver el objeto a su dueño.

| Atributo | Clase | Descripción |
|---|---|---|
| id_entrega | ID | |
| fecha_entrega | S | |
| observaciones | S | Ej.: "Recibe la madre, autorizada por escrito" |

**REPORTE_PERDIDA** (extensión A)

| Atributo | Clase | Descripción |
|---|---|---|
| id_reporte | ID | |
| descripcion | S | Lo que el dueño dice haber perdido |
| fecha_perdida | S | Fecha aproximada de la pérdida |
| fecha_reporte | S | Cuándo se creó el reporte |

**DISPOSICION_FINAL** (superclase, extensión C)

| Atributo | Clase | Descripción |
|---|---|---|
| id_disposicion | ID | |
| tipo_disposicion | S | Discriminador: DONACION, DESTRUCCION, ENTREGA_AUTORIDAD |
| fecha_disposicion | S | |
| observaciones | S | |

### 3.2 Subclases

| Subclase | Superclase | Atributos propios | Relaciones propias |
|---|---|---|---|
| **FUNCIONARIO** | PERSONA | cargo, dependencia, fecha_vinculacion, activo | registra objeto, verifica reclamación, entrega objeto, cruza reporte, autoriza disposición, cambia estado (historial) |
| **SOLICITANTE** | PERSONA | codigo_institucional, programa, vinculo (ESTUDIANTE, DOCENTE, ADMINISTRATIVO, EXTERNO) | — (reclama y reporta a través de PERSONA) |
| **DONACION** | DISPOSICION_FINAL | entidad_beneficiaria, nit_beneficiaria | — |
| **DESTRUCCION** | DISPOSICION_FINAL | metodo, numero_acta | — |
| **ENTREGA_AUTORIDAD** | DISPOSICION_FINAL | autoridad, numero_oficio | — |

### 3.3 Entidades débiles

**RASGO_OCULTO** (extensión B) — propietaria: OBJETO.

| Atributo | Clase | Descripción |
|---|---|---|
| numero_rasgo | **ID-P** | 1, 2, 3… dentro de cada objeto |
| pregunta | S | Ej.: "¿Qué foto tiene de fondo de pantalla?" |
| respuesta_secreta | S | Ej.: "Un perro labrador" |

**HISTORIAL_ESTADO** — propietaria: OBJETO.

| Atributo | Clase | Descripción |
|---|---|---|
| numero_secuencia | **ID-P** | 1, 2, 3… dentro de cada objeto |
| fecha_cambio | S | |
| motivo | S | Ej.: "Inicia verificación de la reclamación 7" |

### 3.4 Atributo multivalorado

No se identificaron atributos multivalorados en las entidades del dominio.
`telefono` se dejó como atributo simple y opcional porque el enunciado no pide
varios números por persona. Los rasgos ocultos podrían verse como un atributo
multivalorado de OBJETO. Se modelaron como entidad débil porque cada uno es un
par (pregunta, respuesta) que además se relaciona con las respuestas del
reclamante, y un atributo no puede participar en relaciones.

---

## 4. Relaciones y cardinalidades (mín, máx)

Lectura: la pareja (mín, máx) junto a una entidad indica **en cuántas instancias
de la relación participa cada instancia de esa entidad**. mín = 1 es
participación **total**; mín = 0 es **parcial**.

| # | Relación | Entidad A (mín, máx) | Entidad B (mín, máx) | Tipo | Atributos de la relación | Justificación |
|---|---|---|---|---|---|---|
| R1 | clasifica | TIPO_OBJETO (0,N) | OBJETO (1,1) | 1:N | — | Todo objeto tiene un tipo; un tipo puede no tener objetos aún. |
| R2 | encontrado_en | LUGAR (0,N) | OBJETO (1,1) | 1:N | — | El enunciado exige el lugar del hallazgo. |
| R3 | tiene_estado | ESTADO_OBJETO (0,N) | OBJETO (1,1) | 1:N | — | Todo objeto está en exactamente un estado. |
| R4 | registra | FUNCIONARIO (0,N) | OBJETO (1,1) | 1:N | — | "Quién lo registró" (RN-10). |
| R5 | **posee_rasgo** (identificadora) | OBJETO (0,N) | RASGO_OCULTO (1,1) | 1:N | — | Débil: total del lado del rasgo. RN-20 exige ≥1 rasgo, pero se controla con transacción, por eso en el ER el mínimo del objeto se deja en 0. |
| R6 | **tiene_historial** (identificadora) | OBJETO (1,N) | HISTORIAL_ESTADO (1,1) | 1:N | — | Débil. Todo objeto tiene al menos la fila de su registro (RN-21). |
| R7 | registrado_por | FUNCIONARIO (0,N) | HISTORIAL_ESTADO (1,1) | 1:N | — | Quién hizo cada cambio de estado. |
| R8 | estado_nuevo | ESTADO_OBJETO (0,N) | HISTORIAL_ESTADO (1,1) | 1:N | — | Estado al que pasó el objeto. |
| R9 | recibe | OBJETO (0,N) | RECLAMACION (1,1) | 1:N | — | Un objeto puede tener varias reclamaciones (historial, RN-11). |
| R10 | presenta | PERSONA (0,N) | RECLAMACION (1,1) | 1:N | — | "Persona identificada" (RN-02). |
| R11 | verifica | FUNCIONARIO (0,N) | RECLAMACION (0,1) | 1:N | — | Parcial: una reclamación PENDIENTE aún no tiene verificador. |
| R12 | tiene_estado_rec | ESTADO_RECLAMACION (0,N) | RECLAMACION (1,1) | 1:N | — | |
| R13 | **responde** | RECLAMACION (0,N) | RASGO_OCULTO (0,N) | N:M | respuesta_dada, coincide | El reclamante responde los rasgos del objeto; el funcionario marca si coincide (RN-18, RN-19). |
| R14 | se_concreta_en | RECLAMACION (0,1) | ENTREGA (1,1) | 1:1 | — | Toda entrega sale de una reclamación aprobada (RN-13); la mayoría de reclamaciones no terminan en entrega. |
| R15 | se_entrega | OBJETO (0,1) | ENTREGA (1,1) | 1:1 | — | Máximo una entrega por objeto (RN-03). |
| R16 | entrega_funcionario | FUNCIONARIO (0,N) | ENTREGA (1,1) | 1:N | — | Quién entregó (RN-07). |
| R17 | recibe_persona | PERSONA (0,N) | ENTREGA (1,1) | 1:N | — | Quién recibió (RN-07). Puede ser distinto del reclamante (persona autorizada). |
| R18 | reporta | PERSONA (0,N) | REPORTE_PERDIDA (1,1) | 1:N | — | Extensión A (RN-23). |
| R19 | del_tipo | TIPO_OBJETO (0,N) | REPORTE_PERDIDA (1,1) | 1:N | — | Permite cruzar por tipo. |
| R20 | perdido_en | LUGAR (0,N) | REPORTE_PERDIDA (0,1) | 1:N | — | Parcial: el dueño puede no saber dónde lo perdió. |
| R21 | tiene_estado_rep | ESTADO_REPORTE (0,N) | REPORTE_PERDIDA (1,1) | 1:N | — | |
| R22 | **coincide_con** | REPORTE_PERDIDA (0,N) | OBJETO (0,N) | N:M | fecha_cruce, resultado, observaciones | Extensión A: un funcionario cruza reportes y objetos (RN-24). |
| R23 | cruza | FUNCIONARIO (0,N) | coincide_con (1,1) | 1:N | — | Quién hizo el cruce. Se modela como entidad asociativa COINCIDENCIA para poder relacionarla con FUNCIONARIO. |
| R24 | se_dispone | OBJETO (0,1) | DISPOSICION_FINAL (1,1) | 1:1 | — | Máximo una disposición por objeto (RN-26). |
| R25 | autoriza | FUNCIONARIO (0,N) | DISPOSICION_FINAL (1,1) | 1:N | — | Extensión C (RN-10). |

---

## 5. Especializaciones (EER)

En clase se estableció que una especialización se justifica **solo si las
subclases tienen atributos o relaciones propias**, nunca por un simple valor de
estado. Por esa razón, por ejemplo, *no* se crearon subclases
"ObjetoDisponible" u "ObjetoEntregado": solo difieren en un valor, y eso es un
atributo de estado.

### 5.1 PERSONA → {FUNCIONARIO, SOLICITANTE}

- **Restricción:** **parcial y solapada** (notación: línea simple, círculo con "o").
- **Parcial:** puede haber personas que no pertenecen a ninguna subclase. Ejemplo:
  la persona que recibe un objeto en nombre del dueño (un familiar) queda
  identificada como PERSONA para cumplir RN-07, pero no es solicitante ni
  funcionario.
- **Solapada:** un estudiante (SOLICITANTE) puede ser al mismo tiempo monitor de
  la oficina de objetos perdidos (FUNCIONARIO).
- **Justificación:** FUNCIONARIO tiene atributos propios (cargo, dependencia,
  fecha_vinculacion, activo) y **relaciones propias**: solo él registra, verifica,
  entrega, cruza y autoriza (R4, R7, R11, R16, R23, R25). SOLICITANTE tiene
  atributos propios (codigo_institucional, programa, vinculo). Si se usara una
  sola entidad con un campo "rol", habría muchos atributos nulos y no se podría
  exigir, mediante la clave foránea, que quien registra un objeto sea funcionario.
- **Herencia:** ambas subclases heredan id_persona, documento, nombre, correo y
  telefono, y las relaciones de PERSONA (presenta, recibe_persona, reporta).

### 5.2 DISPOSICION_FINAL → {DONACION, DESTRUCCION, ENTREGA_AUTORIDAD}

- **Restricción:** **total y disyunta** (notación: doble línea, círculo con "d").
  Atributo discriminador: `tipo_disposicion`.
- **Total:** toda disposición es de uno de los tres tipos; el enunciado de la
  extensión C no contempla otra forma.
- **Disyunta:** un objeto no puede ser a la vez donado y destruido.
- **Justificación:** cada subclase tiene atributos propios que no aplican a las
  otras. DONACION tiene entidad beneficiaria y NIT. DESTRUCCION tiene método y
  número de acta. ENTREGA_AUTORIDAD tiene autoridad y número de oficio. Con una
  sola entidad, cuatro de esos seis atributos quedarían siempre vacíos.
- **Cumplimiento:** RN-27 (la disyunción se controla con trigger y la totalidad
  con transacción).

---

## 6. Entidades débiles

En clase se definió entidad débil como la que **no tiene un atributo clave
propio**: se identifica por la clave de su entidad propietaria más una **clave
parcial**, a través de una **relación identificadora** con participación total.

### 6.1 RASGO_OCULTO

- **Propietaria:** OBJETO. **Relación identificadora:** posee_rasgo (R5).
- **Clave parcial:** numero_rasgo. La identificación completa es
  (id_objeto, numero_rasgo): "el rasgo 2 del objeto 15".
- **Justificación:** un rasgo oculto no tiene sentido sin su objeto ("¿qué
  calcomanía tiene?" no identifica nada por sí sola). Participa en total en la
  relación identificadora, y numero_rasgo solo es único dentro de cada objeto.

### 6.2 HISTORIAL_ESTADO

- **Propietaria:** OBJETO. **Relación identificadora:** tiene_historial (R6).
- **Clave parcial:** numero_secuencia. La identificación completa es
  (id_objeto, numero_secuencia): "el tercer cambio de estado del objeto 15".
- **Justificación:** un cambio de estado solo existe como parte de la vida de un
  objeto concreto, y el orden de los cambios se cuenta dentro de cada objeto.

---

## 7. Reglas de negocio

La lista completa, con el mecanismo de cumplimiento de cada regla (DDL, trigger
o transacción), está en [`reglas_negocio.md`](reglas_negocio.md) (RN-01 a RN-31).

Resumen por origen:

| Origen | Reglas |
|---|---|
| Reglas obligatorias del enunciado | RN-01 a RN-07, RN-10, RN-11, RN-13, RN-30 |
| Derivadas del análisis de estados | RN-12, RN-14, RN-15, RN-16 |
| Integridad de fechas y datos | RN-08, RN-09, RN-17, RN-22, RN-29 |
| Extensión A (reportes de pérdida) | RN-23, RN-24 |
| Extensión B (rasgos ocultos) | RN-18, RN-19, RN-20 |
| Extensión C (disposición final) | RN-25 a RN-28 |
| Transversales | RN-21 (historial), RN-31 (atomicidad) |

---

## 8. Separación de información pública e interna

El enunciado pide distinguir qué ve un estudiante que busca su objeto y qué ve
solo el personal autorizado (RN-30).

| Pública (catálogo de búsqueda) | Interna (solo funcionarios) |
|---|---|
| Tipo de objeto | Descripción interna (detalles que identifican al dueño) |
| Descripción pública | Rasgos ocultos y sus respuestas |
| Fecha y hora aproximada de hallazgo | Observaciones internas |
| Lugar | Quién registró el objeto y su historial de estados |
| Fotografía | Reclamaciones, verificaciones y entregas |
| Estado (solo DISPONIBLE o EN_VERIFICACION) | Reportes de pérdida, cruces y disposiciones |

La búsqueda pública por fecha, tipo, descripción, lugar o estado opera solo
sobre las columnas de la izquierda. En el modelo físico esto se implementa con
una vista (`v_catalogo_publico`).

---

## 9. Diagrama ER

### 9.1 Diagrama EER en la notación de clase

![Diagrama EER del Sistema de Gestión de Objetos Perdidos](diagramas/modelo_er.svg)

Archivos: [`diagramas/modelo_er.svg`](diagramas/modelo_er.svg) (vectorial) y
[`diagramas/modelo_er.png`](diagramas/modelo_er.png) (imagen para insertar en
Word o PDF).

Convenciones del diagrama:

| Símbolo | Significado |
|---|---|
| Rectángulo | Entidad fuerte |
| Doble rectángulo | Entidad débil (RASGO_OCULTO, HISTORIAL_ESTADO) |
| Rombo | Relación |
| Doble rombo | Relación identificadora (posee_rasgo, tiene_historial) |
| Rectángulo con rombo dentro | Entidad asociativa (COINCIDENCIA, la relación coincide_con) |
| Óvalo | Atributo; subrayado = clave; subrayado punteado = clave parcial |
| Óvalo punteado | Atributo derivado (dias_sin_reclamar) |
| Óvalos colgando de otro óvalo | Atributo compuesto (documento, nombre) |
| Círculo "o" / "d" | Especialización solapada / disyunta; el símbolo ⊂ en la línea apunta a la subclase |
| Línea doble | Participación total (mínimo 1) |
| (mín, máx) | Cardinalidad, escrita junto a la entidad a la que se refiere (§4) |

Las relaciones registrado_por y autoriza unen FUNCIONARIO con HISTORIAL_ESTADO y
DISPOSICION_FINAL. Sus líneas rodean el diagrama por el borde izquierdo para no
cruzar el resto.

### 9.2 Versión textual en Mermaid

> Misma estructura escrita como código, útil para editarla rápido.
>
> Limitaciones de Mermaid: no tiene símbolos para entidades débiles ni
> especializaciones. Las relaciones identificadoras se señalan con línea
> continua (`||--|{`) y las especializaciones con la etiqueta `es_un`. En
> Mermaid, `|o` = (0,1), `||` = (1,1), `o{` = (0,N), `|{` = (1,N).

```mermaid
erDiagram
    PERSONA {
        int id_persona PK
        string tipo_documento "compuesto: documento"
        string numero_documento "compuesto: documento"
        string nombres "compuesto: nombre"
        string apellidos "compuesto: nombre"
        string correo
        string telefono
    }
    FUNCIONARIO {
        string cargo
        string dependencia
        date fecha_vinculacion
        bool activo
    }
    SOLICITANTE {
        string codigo_institucional
        string programa
        string vinculo
    }
    TIPO_OBJETO {
        int id_tipo PK
        string nombre
        int plazo_disposicion_dias
    }
    LUGAR {
        int id_lugar PK
        string nombre
        string edificio
    }
    ESTADO_OBJETO {
        int id_estado PK
        string codigo
    }
    ESTADO_RECLAMACION {
        int id_estado PK
        string codigo
    }
    ESTADO_REPORTE {
        int id_estado PK
        string codigo
    }
    OBJETO {
        int id_objeto PK
        string descripcion_publica
        string descripcion_interna
        datetime fecha_hallazgo
        datetime fecha_registro
        string foto_url
        string observaciones
        int dias_sin_reclamar "derivado"
    }
    RASGO_OCULTO {
        int numero_rasgo PK "clave parcial (debil)"
        string pregunta
        string respuesta_secreta
    }
    HISTORIAL_ESTADO {
        int numero_secuencia PK "clave parcial (debil)"
        datetime fecha_cambio
        string motivo
    }
    RECLAMACION {
        int id_reclamacion PK
        datetime fecha_solicitud
        string informacion_verificacion
        string observaciones
        datetime fecha_resolucion
    }
    RESPONDE {
        string respuesta_dada
        bool coincide
    }
    ENTREGA {
        int id_entrega PK
        datetime fecha_entrega
        string observaciones
    }
    REPORTE_PERDIDA {
        int id_reporte PK
        string descripcion
        datetime fecha_perdida
        datetime fecha_reporte
    }
    COINCIDENCIA {
        datetime fecha_cruce
        string resultado
        string observaciones
    }
    DISPOSICION_FINAL {
        int id_disposicion PK
        string tipo_disposicion "discriminador"
        datetime fecha_disposicion
        string observaciones
    }
    DONACION {
        string entidad_beneficiaria
        string nit_beneficiaria
    }
    DESTRUCCION {
        string metodo
        string numero_acta
    }
    ENTREGA_AUTORIDAD {
        string autoridad
        string numero_oficio
    }

    PERSONA ||--o| FUNCIONARIO : "es_un (parcial, solapada)"
    PERSONA ||--o| SOLICITANTE : "es_un (parcial, solapada)"
    DISPOSICION_FINAL ||--o| DONACION : "es_un (total, disyunta)"
    DISPOSICION_FINAL ||--o| DESTRUCCION : "es_un (total, disyunta)"
    DISPOSICION_FINAL ||--o| ENTREGA_AUTORIDAD : "es_un (total, disyunta)"

    TIPO_OBJETO ||--o{ OBJETO : clasifica
    LUGAR ||--o{ OBJETO : encontrado_en
    ESTADO_OBJETO ||--o{ OBJETO : tiene_estado
    FUNCIONARIO ||--o{ OBJETO : registra

    OBJETO ||--o{ RASGO_OCULTO : "posee_rasgo (identificadora)"
    OBJETO ||--|{ HISTORIAL_ESTADO : "tiene_historial (identificadora)"
    FUNCIONARIO ||--o{ HISTORIAL_ESTADO : registrado_por
    ESTADO_OBJETO ||--o{ HISTORIAL_ESTADO : estado_nuevo

    OBJETO ||--o{ RECLAMACION : recibe
    PERSONA ||--o{ RECLAMACION : presenta
    FUNCIONARIO |o--o{ RECLAMACION : verifica
    ESTADO_RECLAMACION ||--o{ RECLAMACION : tiene_estado_rec

    RECLAMACION ||--o{ RESPONDE : responde
    RASGO_OCULTO ||--o{ RESPONDE : respondido_en

    RECLAMACION ||--o| ENTREGA : se_concreta_en
    OBJETO ||--o| ENTREGA : se_entrega
    FUNCIONARIO ||--o{ ENTREGA : entrega_funcionario
    PERSONA ||--o{ ENTREGA : recibe_persona

    PERSONA ||--o{ REPORTE_PERDIDA : reporta
    TIPO_OBJETO ||--o{ REPORTE_PERDIDA : del_tipo
    LUGAR |o--o{ REPORTE_PERDIDA : perdido_en
    ESTADO_REPORTE ||--o{ REPORTE_PERDIDA : tiene_estado_rep

    REPORTE_PERDIDA ||--o{ COINCIDENCIA : coincide_con
    OBJETO ||--o{ COINCIDENCIA : coincide_con
    FUNCIONARIO ||--o{ COINCIDENCIA : cruza

    OBJETO ||--o| DISPOSICION_FINAL : se_dispone
    FUNCIONARIO ||--o{ DISPOSICION_FINAL : autoriza
```

Las relaciones N:M con atributos (**RESPONDE**, **COINCIDENCIA**) aparecen como
cajas porque Mermaid no permite atributos en las relaciones. En la notación de
clase son rombos con sus atributos colgando.
