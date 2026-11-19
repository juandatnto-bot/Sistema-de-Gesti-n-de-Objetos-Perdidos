# Sistema de Gestión de Objetos Perdidos

Proyecto final de Bases de Datos (UTP, TS4B4). Base de datos MySQL con backend FastAPI (sin ORM) y frontend React + Vite + TypeScript.

## Estructura

| Carpeta | Contenido |
|---|---|
| `docs/` | Reglas de negocio, modelo ER (Entrega 1) y modelo relacional (Entrega 2) |
| `db/` | Scripts SQL, `dump_final.sql` y su [README](db/README.md) (Entregas 3 y 4) |
| `backend/` | API FastAPI con consultas SQL parametrizadas |
| `frontend/` | Interfaz web: catálogo, reclamación y panel del funcionario |
| `.vscode/` | Tareas para instalar, importar y levantar el sistema |

## Cómo desplegarlo en un equipo nuevo

### 1. Instalar los programas (una sola vez)

- **MySQL Server 8.4** (sirve cualquiera desde 8.0.16). Durante la configuración elegir una contraseña de root y apuntarla.
- **Python 3.12** (o 3.10 o más reciente), marcando *Add python.exe to PATH*.
- **Node.js 22 LTS** o más reciente (Vite 8 no funciona con versiones viejas).
- **VS Code**.

### 2. Clonar y abrir el proyecto

```bash
git clone https://github.com/juandatnto-bot/Sistema-de-Gesti-n-de-Objetos-Perdidos.git
```

En VS Code: *File → Open Folder* → la carpeta clonada (la que contiene `.vscode/`).

### 3. Instalar las dependencias

*Ctrl+Shift+P → Tasks: Run Task → **Instalar dependencias (equipo nuevo)***. Crea `backend/.venv` e instala `node_modules`.

### 4. Crear el `.env` del backend

Copiar `backend/.env.example` como `backend/.env` y llenarlo con la contraseña de MySQL de ese equipo:

```
DB_HOST=127.0.0.1
DB_PORT=3306
DB_NAME=objetos_perdidos
DB_USER=root
DB_PASSWORD=<tu contraseña>
FRONTEND_ORIGIN=http://localhost:5173
```

El `.env` está en `.gitignore`: **nunca se sube al repositorio**.

### 5. Importar la base de datos

*Tasks: Run Task → **Importar dump en MySQL***. Pide la contraseña de root en la terminal.

La tarea busca `mysql.exe` en `C:\Program Files\MySQL\MySQL Server 8.4\bin\`. Con otra versión de MySQL, cambiar esa ruta en `.vscode/tasks.json`, o importar `db/dump_final.sql` desde MySQL Workbench (*Server → Data Import*).

### 6. Levantar el sistema

**Ctrl+Shift+B** y abrir `http://localhost:5173`. Si todo salió bien, el catálogo muestra **16 objetos**. La documentación de la API queda en `http://127.0.0.1:8000/docs`.

## Problemas frecuentes

- **"Access denied" en el backend:** la contraseña del `.env` no coincide con la de MySQL. Corregirla y reiniciar la tarea del backend.
- **El backend no arranca:** verificar que el servicio de MySQL esté corriendo (en Windows, *MySQL84* en `services.msc`).
- **Puerto 8000 o 5173 ocupado:** ya hay una instancia corriendo; cerrar las terminales de las tareas y volver a pulsar Ctrl+Shift+B.

## Trabajo en equipo

Cada integrante trabaja con su propia base local: los datos que uno agregue o pruebe no llegan a la base del otro. Si alguien modifica los scripts de `db/` y regenera el dump, los demás deben volver a importar `dump_final.sql` después de hacer `git pull`.
