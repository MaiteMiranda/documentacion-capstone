<div align="center">

# 🏪 BarrioStock
### Tecnología útil para el almacén de tu barrio

**Gestiona ventas, inventario y productos próximos a vencer desde una sola plataforma.**

[![Demo en Railway](https://img.shields.io/badge/Demo-Railway-8A2BE2?logo=railway&logoColor=white)](https://barriostock.up.railway.app/)
[![Python](https://img.shields.io/badge/Python-3.11-3776AB?logo=python&logoColor=white)](https://www.python.org/)
[![FastAPI](https://img.shields.io/badge/API-FastAPI-009688?logo=fastapi&logoColor=white)](https://fastapi.tiangolo.com/)
[![React](https://img.shields.io/badge/Frontend-React-149ECA?logo=react&logoColor=white)](https://react.dev/)
[![Oracle](https://img.shields.io/badge/Database-Oracle_23c-F80000?logo=oracle&logoColor=white)](https://www.oracle.com/database/free/)
[![Docker](https://img.shields.io/badge/Local-Docker_Compose-2496ED?logo=docker&logoColor=white)](https://docs.docker.com/compose/)

[Abrir demo](https://barriostock.up.railway.app/) · [Ver contrato de API](./API_CONTRACT.md) · [Ir a instalación](#-ejecutar-localmente-con-docker)

</div>

---

## 🧭 Contenido

- [Acerca del proyecto](#-acerca-del-proyecto)
- [Qué puedes hacer](#-qué-puedes-hacer)
- [Tecnologías](#-tecnologías)
- [Arquitectura](#-arquitectura)
- [Demo desplegada](#-demo-desplegada-en-railway)
- [Ejecutar localmente con Docker](#-ejecutar-localmente-con-docker)
- [Desarrollo sin Docker Compose](#-desarrollo-sin-docker-compose-completo)
- [Pruebas y calidad](#-pruebas-y-calidad)
- [Equipo y metodología](#-equipo-y-metodología)
- [Seguridad y datos](#-seguridad-y-datos)

## 💡 Acerca del proyecto

**BarrioStock** es una plataforma web para almacenes, minimarkets y pequeños comercios de barrio, desarrollada en el contexto de un proyecto Capstone de Ingeniería Informática en Duoc UC.

Su objetivo es ayudar a los negocios a dejar atrás el control disperso en papel y planillas: centraliza las ventas, el inventario por lote y las cuentas de clientes. Su lógica **FEFO** (*First Expired, First Out*) identifica los lotes que vencen primero y puede aplicar descuentos para ayudar a reducir mermas y recuperar ventas.

### El problema y nuestra respuesta

| Desafío del comercio | Respuesta de BarrioStock |
|---|---|
| Inventario y vencimientos difíciles de seguir | Control por producto y lote, alertas y selección FEFO |
| Ventas lentas o registradas manualmente | Punto de venta con búsqueda y lectura de código de barras |
| Fiados anotados en cuadernos | Cuentas por cliente, límites de crédito, historial y abonos |
| Ofertas difíciles de difundir | Catálogo público adaptable a móviles e instalable como PWA |

## ✨ Qué puedes hacer

- **Vender en el POS:** buscar productos por código de barras o seleccionarlos desde el catálogo de productos frecuentes.
- **Aplicar FEFO:** consultar lotes disponibles y descuentos por proximidad de vencimiento durante el flujo de venta.
- **Administrar inventario:** gestionar productos, proveedores y recepciones por lote; importar el catálogo desde CSV o Excel.
- **Llevar cuentas de clientes:** registrar ventas fiadas, revisar saldos e historial, y anotar abonos.
- **Publicar ofertas:** compartir un catálogo móvil con ofertas express y acceso mediante QR.
- **Consultar el negocio:** revisar ventas, ingresos, productos destacados y operaciones recientes.
- **Enviar recordatorios:** integración opcional de notificaciones de cobranza con Telegram Bot API.


## 🧰 Tecnologías

| Área | Tecnologías |
|---|---|
| Interfaz web / PWA | JavaScript, React, Vite, Tailwind CSS, Axios |
| API y reglas de negocio | Python 3.11, FastAPI, Pydantic, Uvicorn |
| Persistencia | Oracle Database 23c Free, SQL |
| Contenedores locales | Docker, Docker Compose, Nginx |
| Despliegue de la demo | Railway |
| Integración externa | Telegram Bot API (opcional) |
| Pruebas | Pytest, Vitest, Testing Library |
| Colaboración | Git, GitHub, Trello |

## 🏗️ Arquitectura

La aplicación separa la experiencia de usuario, la API y la persistencia. El frontend consume endpoints REST en JSON; el backend aplica reglas de negocio y trabaja con Oracle. Las notificaciones de Telegram son una integración externa opcional.

```mermaid
flowchart LR
    subgraph Usuarios
        A[Almacenero / Administrador]
        C[Cliente del almacén]
    end

    subgraph Aplicacion["Aplicación web"]
        UI["Frontend React<br/>POS · Inventario · Fiados"]
        PWA["Catálogo público<br/>PWA móvil"]
    end

    subgraph Backend["Servicios de aplicación"]
        N["Nginx<br/>servir frontend y enrutar /api"]
        API["API REST<br/>FastAPI"]
        FEFO["Reglas de negocio<br/>ventas · FEFO · cuentas"]
    end

    DB[("Oracle Database 23c<br/>productos · lotes · ventas")]
    TG["Telegram Bot API<br/>(opcional)"]

    A --> UI
    C --> PWA
    UI --> N
    PWA --> N
    N -->|"/api/v1 · HTTP/JSON"| API
    API --> FEFO
    FEFO --> DB
    API -. "recordatorios opcionales" .-> TG
```

### Flujo FEFO en una venta

```mermaid
sequenceDiagram
    actor Cajero
    participant POS as POS React
    participant API as FastAPI
    participant DB as Oracle

    Cajero->>POS: Escanea o busca un producto
    POS->>API: Consulta producto y disponibilidad
    API->>DB: Busca lotes con stock
    DB-->>API: Lotes ordenados por vencimiento
    API-->>POS: Producto, lote elegido y precio FEFO
    Cajero->>POS: Confirma la venta
    POS->>API: Registra venta
    API->>DB: Guarda operación y actualiza stock
    DB-->>API: Confirmación
    API-->>POS: Resultado de la venta
```

En local, Docker Compose ejecuta Oracle, FastAPI y Nginx en una red privada de servicios. El navegador entra por el frontend; Nginx entrega la SPA y reenvía las rutas `/api/` al backend. El volumen `oracle_data` conserva la base al detener los contenedores.

## 🚀 Demo desplegada en Railway

La demo pública de BarrioStock está desplegada en **Railway**:

### [barriostock.up.railway.app →](https://barriostock.up.railway.app/)


## 🐳 Ejecutar localmente con Docker

### Requisitos

- Git
- Docker Desktop con Docker Compose habilitado

### 1. Clonar el repositorio y preparar variables

```bash
git clone https://github.com/MaiteMiranda/BarrioStock-Capstone.git
cd BarrioStock-Capstone
```

En **Windows PowerShell**:

```powershell
Copy-Item .env.example .env
notepad .env
```

En **macOS / Linux**:

```bash
cp .env.example .env
nano .env
```

Antes de iniciar, cambia los valores de ejemplo de `SECRET_KEY`, `ORACLE_PASSWORD` y `DB_PASSWORD`. Mantén las credenciales de Oracle y de la aplicación sincronizadas entre las variables del archivo.

### 2. Construir e iniciar los servicios

Desde la carpeta raíz del proyecto:

```bash
docker compose up --build -d
```

La primera inicialización de Oracle puede tardar varios minutos. Los scripts `database/01_init.sql` y `database/02_seed.sql` se ejecutan al crear por primera vez el volumen de datos.

### 3. Abrir la aplicación

| Servicio | Dirección local | Uso |
|---|---|---|
| Aplicación web | [http://localhost:5173](http://localhost:5173) | POS, panel y catálogo PWA |
| Documentación de API | [http://localhost:8000/docs](http://localhost:8000/docs) | Swagger / OpenAPI |
| Salud de API | [http://localhost:8000/health](http://localhost:8000/health) | Estado del backend y conexión a DB |
| Oracle | `localhost:1522` | Puerto local de desarrollo |


### Comandos útiles

```bash
# Estado de servicios y health checks
docker compose ps

# Seguir los logs de todos los servicios
docker compose logs -f

# Ver logs de un servicio específico
docker compose logs -f backend

# Reconstruir e iniciar después de cambios
docker compose up --build -d

# Detener servicios y conservar los datos
docker compose down
```

> ⚠️ `docker compose down -v` elimina también el volumen `oracle_data` y, con él, los datos locales de la base. Úsalo solo si quieres reinicializarla desde cero.

### Variables de entorno

Consulta [.env.example](./.env.example). Las principales variables son:

| Variable | Propósito |
|---|---|
| `SECRET_KEY` | Clave de aplicación; reemplaza el valor de ejemplo por una segura |
| `ORACLE_PASSWORD` | Contraseña administrativa de Oracle |
| `DB_USER`, `DB_PASSWORD`, `DB_SERVICE` | Usuario y conexión de la aplicación a Oracle |
| `ORACLE_PORT`, `BACKEND_PORT`, `FRONTEND_PORT` | Puertos publicados en el equipo local |
| `TELEGRAM_BOT_TOKEN`, `TELEGRAM_DEFAULT_CHAT_ID` | Configuración opcional de Telegram |

## 🧑‍💻 Desarrollo sin Docker Compose completo

Esta alternativa ejecuta el frontend y el backend en el equipo, y Oracle en un contenedor. Primero configura el `.env` de la raíz como en la sección anterior y levanta la base:

```bash
docker compose up -d oracle-db
```

En `backend/.env`, configura las credenciales iguales a las del `.env` raíz y usa `DB_HOST=localhost` y `DB_PORT=1522`.

**Windows PowerShell:**

```powershell
Copy-Item backend\.env.example backend\.env
Set-Location backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```

**macOS / Linux:**

```bash
cp backend/.env.example backend/.env
cd backend
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```

En otra terminal, crea `frontend/.env.local` con `VITE_API_URL=http://localhost:8000/api/v1` y ejecuta:

```bash
cd frontend
npm ci
npm run dev
```

Abre la URL que Vite indique en la terminal (por defecto, `http://localhost:5173`). La API permite este origen local mediante su configuración CORS predeterminada.

## ✅ Pruebas y calidad

Ejecuta los comandos desde las carpetas indicadas:

```bash
# Backend — desde backend/
python -m pytest
```

```bash
# Frontend — desde frontend/
npm ci
npm test
npm run lint
npm run build
```

## 👥 Equipo y metodología

| Integrante | Rol | Aporte principal |
|---|---|---|
| **Maite Miranda** | Desarrollo frontend | Interfaz React, POS, PWA, componentes responsivos e integración con la API. |
| **Karen Fernández** | Desarrollo backend | API FastAPI, lógica FEFO, persistencia Oracle y notificaciones con Telegram. |

El equipo trabaja con **Scrum**, organizando el desarrollo en entregas incrementales y gestionando las tareas en un tablero compartido. **Git y GitHub** se utilizan para el control de versiones y **Trello** para dar seguimiento al trabajo.

📌 [Tablero Scrum de BarrioStock en Trello](https://trello.com/b/FCKShWlK/barrio-stock)


<div align="center">

Desarrollado como proyecto Capstone de Ingeniería Informática · Duoc UC

</div>
