# Base de datos — Sistema de Gestión de Objetos Perdidos

UTP · Bases de Datos (TS4B4) · Prof. José Luis Tangarife

## Motor y versión

| Dato | Valor |
|---|---|
| Motor | MySQL Community Server — GPL |
| Versión exacta con la que se generó y probó el dump | **8.4.9** (Windows x64) |
| Versión mínima requerida | **8.0.16** (antes de esa versión MySQL ignora los `CHECK`) |
| Nombre de la base | `objetos_perdidos` |
| Juego de caracteres | `utf8mb4` / `utf8mb4_0900_ai_ci` |

> El dump solo se probó en MySQL 8.4.9. Debería funcionar en cualquier 8.0.16+
> porque usa sintaxis estándar de MySQL 8, pero no se verificó en otra versión.

## Archivos

| Archivo | Contenido |
|---|---|
| `01_schema.sql` | `DROP/CREATE DATABASE`, `USE`, 20 tablas con PK, FK, UNIQUE, NOT NULL y CHECK nombrados, catálogos de estados fijos y la vista pública `v_catalogo_publico`. |
| `02_triggers.sql` | 11 triggers para las reglas que cruzan tablas o usan la fecha actual. **Pendientes de aprobación del profesor** (ver más abajo). |
| `03_datos_prueba.sql` | Datos ficticios realistas en todos los estados. Las operaciones de varios pasos van en `START TRANSACTION … COMMIT`. |
| `04_consultas.sql` | Las 8 consultas obligatorias y las de las extensiones, con su álgebra relacional y su SQL comentado. |
| `dump_final.sql` | Dump completo generado con `mysqldump --routines --triggers`: base, tablas, datos, vista y triggers. **Es el archivo de la Entrega 3.** |

## Cómo importar

> **Atención:** el dump hace `DROP DATABASE IF EXISTS objetos_perdidos` antes de
> crearla. Si ya existe una base con ese nombre, se reemplaza.

### Opción 1 — Línea de comandos (recomendada)

Desde la carpeta `db/`:

```bash
mysql -u root -p --default-character-set=utf8mb4 < dump_final.sql
```

En PowerShell de Windows, el operador `<` no existe. Use en su lugar:

```bash
mysql -u root -p --default-character-set=utf8mb4 -e "source dump_final.sql"
```

### Opción 2 — MySQL Workbench

1. *Server → Data Import*.
2. *Import from Self-Contained File* → seleccionar `dump_final.sql`.
3. Dejar *Default Target Schema* vacío (el dump ya trae `CREATE DATABASE` y `USE`).
4. *Start Import*.

### Opción 3 — Reconstruir desde los scripts por partes

```bash
mysql -u root -p --default-character-set=utf8mb4 -e "source 01_schema.sql"
mysql -u root -p --default-character-set=utf8mb4 -e "source 02_triggers.sql"
mysql -u root -p --default-character-set=utf8mb4 -e "source 03_datos_prueba.sql"
```

El orden importa: el esquema primero, los triggers después y los datos al final.
Los datos de prueba están escritos para pasar por los triggers.

## Verificación rápida después de importar

```sql
USE objetos_perdidos;

SELECT COUNT(*) AS triggers FROM information_schema.triggers
 WHERE trigger_schema = 'objetos_perdidos';                    -- 11

SELECT e.codigo, COUNT(*) FROM objeto o
  JOIN estado_objeto e USING (id_estado) GROUP BY e.codigo;    -- 14 / 2 / 9 / 3
```

Resultado esperado: 20 tablas, 1 vista, 11 triggers, 14 CHECK, 32 FK, 28 objetos,
19 reclamaciones, 9 entregas y 55 filas de historial.

Para ejecutar todas las consultas:

```bash
mysql -u root -p --default-character-set=utf8mb4 -t -e "source 04_consultas.sql"
```

## Pruebas negativas (deben fallar)

```sql
-- 1. Segunda entrega del mismo objeto (RN-03)
INSERT INTO entrega (id_objeto, id_reclamacion, id_funcionario_entrega, id_persona_recibe)
VALUES (1, 2, 2, 7);
-- ERROR 1644 (45000): RN-03: el objeto ya fue entregado o dispuesto
-- Sin el trigger, el UNIQUE uq_entrega_objeto también lo impide (ERROR 1062).

-- 2. Fecha de hallazgo futura (RN-08)
INSERT INTO objeto (id_tipo, id_lugar, id_funcionario_registro, descripcion_publica,
                    descripcion_interna, fecha_hallazgo, fecha_registro)
VALUES (1, 1, 1, 'x', 'x', '2027-01-15 10:00:00', '2027-01-15 11:00:00');
-- ERROR 1644 (45000): RN-08: la fecha de hallazgo no puede ser futura

-- 3. Reclamación sobre un objeto inexistente (RN-02)
INSERT INTO reclamacion (id_objeto, id_persona, informacion_verificacion)
VALUES (9999, 6, 'x');
-- ERROR 1452 (23000): ... CONSTRAINT `fk_reclamacion_objeto` FOREIGN KEY ...
```

## Triggers — pendientes de aprobación del profesor

Todo lo que se pudo hacer de forma declarativa (PK, FK, UNIQUE, NOT NULL, CHECK)
se hizo así. Los triggers de `02_triggers.sql` cubren solo reglas que:

- cruzan tablas (por ejemplo, la fecha de entrega frente a la fecha de registro
  del objeto), o
- usan la fecha actual, porque MySQL no admite `NOW()` dentro de un `CHECK`.

Cada trigger indica en su comentario qué regla (RN-xx) cumple. La lista completa
de reglas está en `../docs/reglas_negocio.md`.

| Trigger | Tabla · evento | Reglas |
|---|---|---|
| trg_objeto_bi | objeto · BEFORE INSERT | RN-08, RN-10, RN-14 |
| trg_objeto_bu | objeto · BEFORE UPDATE | RN-06, RN-08, RN-14 |
| trg_historial_bi | historial_estado · BEFORE INSERT | RN-10, RN-21 |
| trg_reclamacion_bi | reclamacion · BEFORE INSERT | RN-04, RN-15, RN-22 |
| trg_reclamacion_bu | reclamacion · BEFORE UPDATE | RN-10, RN-15, RN-18, RN-19 |
| trg_entrega_bi | entrega · BEFORE INSERT | RN-03, RN-05, RN-10, RN-13 |
| trg_coincidencia_bi | coincidencia · BEFORE INSERT | RN-10 |
| trg_disposicion_bi | disposicion_final · BEFORE INSERT | RN-10, RN-25 |
| trg_donacion_bi / trg_destruccion_bi / trg_entrega_autoridad_bi | subclases · BEFORE INSERT | RN-27 |

Si el profesor no aprueba los triggers, la base sigue funcionando sin ellos:
todas las reglas declarativas se mantienen (incluida la de no entregar dos veces,
por el `UNIQUE` sobre `entrega.id_objeto`). Las reglas que hoy cubren los
triggers tendrían que validarse en la aplicación.

## Cómo se generó el dump

```bash
mysqldump -u root --databases objetos_perdidos --add-drop-database --routines --triggers --events --single-transaction --default-character-set=utf8mb4 --skip-dump-date --result-file=dump_final.sql
```

Después se quitaron las cláusulas `DEFINER=` de los triggers y la vista, para
que el dump se pueda importar con cualquier usuario, no solo con
`root@localhost`. Se verificó importándolo en un servidor MySQL 8.4.9 recién
inicializado (sin ninguna base de usuario): 0 errores, los mismos conteos, las
26 consultas de `04_consultas.sql` con filas y las 3 pruebas negativas fallando.

## Información pública e interna (RN-30)

La vista `v_catalogo_publico` expone solo las columnas públicas de los objetos
en custodia. Para que la separación también quede en los permisos, se puede
crear un usuario de solo lectura sobre la vista. Esto es opcional y no está en
el dump, porque crear usuarios exige privilegios de administrador en el equipo
donde se importa:

```sql
CREATE USER 'catalogo_publico'@'localhost' IDENTIFIED BY '<elija_una_contraseña>';
GRANT SELECT ON objetos_perdidos.v_catalogo_publico TO 'catalogo_publico'@'localhost';
```

## Credenciales

Ningún archivo de esta carpeta contiene credenciales. Los datos de personas son
ficticios.
