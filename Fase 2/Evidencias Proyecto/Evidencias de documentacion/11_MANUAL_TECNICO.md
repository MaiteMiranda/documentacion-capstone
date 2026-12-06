# 11 — Manual técnico de BarrioStock

## 2. Alcance y arquitectura

BarrioStock está dirigido a almacenes y minimarkets. Integra un punto de venta, inventario por lote, reglas FEFO, cuentas fiadas, administración y un catálogo público PWA.

| Componente | Tecnología | Responsabilidad |
|---|---|---|
| Frontend | React, Vite, Tailwind CSS | POS, panel administrativo y catálogo público |
| API | Python 3.11, FastAPI, Pydantic | Autenticación, validaciones y lógica de negocio |
| Base de datos | Oracle Database 23c Free | Productos, lotes, ventas, clientes y movimientos |
| Servidor web local | Nginx | Servir el frontend y reenviar `/api/` al backend en Docker |
| Integración opcional | Telegram Bot API | Recordatorios de cobranza |
| Desarrollo local | Docker Compose | Ejecutar Oracle, API y frontend |

```mermaid
flowchart LR
    U[Almacenero / Administrador] --> B["Navegador<br/>localhost:5173"]
    C[Vecino] --> P["Catálogo PWA"]
    B --> N["Nginx<br/>React estático"]
    P --> N
    N -->|"/api/*"| API["FastAPI<br/>backend:8000"]
    API --> DB[("Oracle 23c<br/>oracle-db:1521")]
    API -. "opcional" .-> TG["Telegram Bot API"]
```

En Docker Compose, el frontend usa `/api/v1` como URL relativa y Nginx reenvía `/api/` al servicio `backend`. La documentación Swagger se consulta directamente en el puerto del backend, no en el frontend.

## 3. Requisitos previos

### Ejecución completa con Docker

- Git.
- Docker Desktop con Docker Compose habilitado (Windows/macOS) o Docker Engine y Compose plugin (Linux).
- Recursos suficientes para iniciar Oracle Database Free; el consumo exacto depende de la versión y configuración del contenedor.

### Desarrollo directo de frontend/backend

- Python 3.11, recomendado para coincidir con `backend/Dockerfile`.
- Node.js 20 y npm, coincidentes con la imagen de build del frontend.
- Oracle local o el contenedor `oracle-db` iniciado desde Docker Compose.

## 4. Obtener el código y configurar el entorno

Desde PowerShell:

```powershell
git clone https://github.com/MaiteMiranda/BarrioStock-Capstone.git
Set-Location BarrioStock-Capstone
Copy-Item .env.example .env
notepad .env
```

Desde macOS/Linux:

```bash
git clone https://github.com/MaiteMiranda/BarrioStock-Capstone.git
cd BarrioStock-Capstone
cp .env.example .env
```

Antes de iniciar Docker, reemplazar los valores de ejemplo de `SECRET_KEY`, `ORACLE_PASSWORD` y `DB_PASSWORD`. Mantener `DB_PASSWORD` igual a la contraseña de `APP_USER_PASSWORD` esperada por Oracle. No subir `.env` ni compartirlo en capturas.

### Variables principales del `.env` raíz

| Variable | Uso |
|---|---|
| `PROJECT_NAME`, `API_V1_STR`, `SECRET_KEY` | Nombre, prefijo API y clave de aplicación |
| `ORACLE_PASSWORD` | Contraseña administrativa de Oracle |
| `DB_USER`, `DB_PASSWORD`, `DB_SERVICE` | Usuario de aplicación y servicio Oracle |
| `ORACLE_PORT` | Puerto Oracle publicado en el equipo, por defecto `1522` |
| `BACKEND_PORT` | Puerto API publicado en el equipo, por defecto `8000` |
| `FRONTEND_PORT` | Puerto web publicado en el equipo, por defecto `5173` |
| `TELEGRAM_BOT_TOKEN`, `TELEGRAM_DEFAULT_CHAT_ID` | Integración opcional con Telegram |

Docker Compose usa `/api/v1` como `VITE_API_URL` de build y Nginx resuelve el proxy interno. Para `npm run dev`, Vite no lee el `.env` de la raíz del repositorio: crear `frontend/.env.local` con:

```env
VITE_API_URL=http://localhost:8000/api/v1
```

La API local permite `localhost:5173` mediante sus orígenes CORS predeterminados. En otros dominios, configurar el origen permitido en el entorno del backend y verificarlo explícitamente.

## 5. Iniciar y verificar la aplicación

Para iniciar todos los servicios:

```powershell
docker compose up --build -d
docker compose ps
```

La primera inicialización de Oracle puede tardar varios minutos. Revisar los logs si un servicio aún no está saludable:

```powershell
docker compose logs -f oracle-db
docker compose logs -f backend
docker compose logs -f frontend
```

Abrir los accesos locales:

| Recurso | Dirección | Descripción |
|---|---|---|
| Aplicación | [http://localhost:5173](http://localhost:5173) | Frontend, panel y catálogo |
| Swagger | [http://localhost:8000/docs](http://localhost:8000/docs) | Documentación interactiva de FastAPI |
| Health check | [http://localhost:8000/health](http://localhost:8000/health) | Estado del backend y conexión a DB |
| Health API versionada | `http://localhost:8000/api/v1/health` | Health check bajo el prefijo API |
| Oracle | `localhost:1522` | Acceso local; publicado en loopback |

El catálogo público se encuentra en `/pwa/dontito`. Las rutas de API desde la aplicación utilizan `/api/v1`.

## 6. Inicialización y persistencia de Oracle

El servicio `oracle-db` monta estos scripts de solo lectura:

- `database/01_init.sql`: esquema inicial.
- `database/02_seed.sql`: datos de prueba iniciales.

Los scripts de inicialización se ejecutan cuando Oracle crea una base nueva. Si el volumen `oracle_data` ya existe, volver a iniciar Compose no vuelve a cargar automáticamente los datos seed.

El volumen persiste al ejecutar `docker compose down`. Eliminarlo con `docker compose down -v` borra la base local. Este volumen **no es un respaldo**: preparar y probar un procedimiento de backup antes de usar datos que deban conservarse.

Si Oracle no está disponible, algunas rutas pueden operar con datos mock de contingencia. El modo mock no equivale a una conexión persistente y no debe usarse como evidencia de integridad de la base.

## 7. Desarrollo con frontend y backend locales

Dejar Oracle en Docker e iniciar solo el servicio de base:

```powershell
docker compose up -d oracle-db
```

Copiar `backend/.env.example` a `backend/.env` y configurar credenciales iguales a las de `.env` raíz, con:

```env
DB_HOST=localhost
DB_PORT=1522
DB_SERVICE=FREEPDB1
```

### Backend — PowerShell

```powershell
Set-Location backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```

### Backend — macOS/Linux

```bash
cd backend
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```

En otra terminal, crear `frontend/.env.local` con:

```powershell
Set-Content -Path frontend\.env.local -Value 'VITE_API_URL=http://localhost:8000/api/v1'
Set-Location frontend
npm ci
npm run dev
```

En macOS/Linux:

```bash
printf 'VITE_API_URL=http://localhost:8000/api/v1\n' > frontend/.env.local
cd frontend
npm ci
npm run dev
```

La base de datos debe estar disponible en `localhost:1522`; el backend se inicia desde `backend/` para que cargue su `.env` local. El frontend se abre en `http://localhost:5173`.

## 8. Flujos funcionales principales

### 8.1 Inicio de sesión

El usuario inicia sesión con RUT y contraseña. La API entrega un token Bearer para las rutas protegidas. Los roles controlan el acceso a funciones administrativas. No guardar tokens o contraseñas en capturas.

### 8.2 POS y FEFO

El POS busca productos por nombre o código. Un lector USB puede actuar como teclado: enfocar el campo, escanear y confirmar con Enter. El producto y los lotes disponibles se consultan en la API.

Las reglas de descuento documentadas son:

| Días al vencimiento | Descuento |
|---|---:|
| Vencido o 0 días | 50% |
| 1–3 días | 30% |
| 4–7 días | 15% |
| Más de 7 días | 0% |

Probar con fechas relativas al día de ejecución; las fechas estáticas del seed pueden haber vencido. El POS admite ventas en efectivo, tarjeta y fiado. Una venta válida actualiza el lote/stock; la venta fiada también está sujeta al límite del cliente.

### 8.3 Clientes y fiados

El módulo permite gestionar clientes, límites de crédito, ventas fiadas, abonos e historial. Los abonos deben ser positivos y no superar la deuda. Un límite de crédito no debe quedar bajo la deuda existente.

### 8.4 Inventario e importación

Las funciones administrativas permiten gestionar productos y proveedores, recibir lotes y cargar el catálogo desde CSV UTF-8 o Excel `.xlsx`. La recepción de lotes es el flujo que registra el stock real; importar productos al catálogo no equivale a recibir existencias.

Encabezados de importación de catálogo:

```text
codigo_barras,nombre,categoria,precio_base,unidad_medida,stock_minimo
```

### 8.5 Catálogo PWA

El catálogo público se sirve en `/pwa/dontito` y consulta ofertas mediante `GET /api/v1/catalog/ofertas-express`. El service worker almacena recursos de interfaz; las ofertas actualizadas necesitan conexión con la API. La aplicación no implementa lectura de códigos de barras por cámara ni operación POS offline.

## 9. Telegram

Telegram es opcional. Para enviar mensajes reales se necesita un bot configurado y un Chat ID de prueba autorizado. Si el bot no está configurado, la respuesta puede corresponder al sandbox y no debe presentarse como un mensaje real entregado.

Variables:

```env
TELEGRAM_BOT_TOKEN=
TELEGRAM_DEFAULT_CHAT_ID=
```

Guardar el token como variable secreta en el entorno de despliegue. No incluirlo en código, capturas, URLs compartidas ni registros de evidencia. Antes de probar en producción, confirmar el destinatario y obtener autorización.

## 10. Pruebas y estado conocido

Comandos desde la raíz:

```powershell
Set-Location backend
python -m pytest -q

Set-Location ..\frontend
npm test -- --reporter=dot
npm run lint
npm run build

Set-Location ..
docker compose config -q
```

Registrar fecha, commit, entorno y resultado completo. No presentar una suite como aprobada si la ejecución actual contiene fallos.

### Resultados históricos y revalidación

- Los documentos de cierre de Sprint informan históricamente **77 pruebas backend y 41 frontend aprobadas (118 en total)**.
- En una revalidación posterior del repositorio el **2026-12-05**, Pytest ejecutó 78 casos: 77 pasaron y falló `test_importacion_csv_sin_columna_requerida` porque el test espera `"Columnas requeridas"` y la respuesta actual comienza con `"Faltan columnas requeridas"`.
- En esa misma revalidación, Vitest informó 48 pruebas aprobadas y `npm run build` finalizó correctamente.
- `docker compose config -q` también finalizó correctamente.
- No se debe mezclar el resultado histórico con el estado de la revalidación posterior.

Consultar [PLAN_PRUEBAS_Y_EVIDENCIAS.md](./PLAN_PRUEBAS_Y_EVIDENCIAS.md) para el detalle por Sprint. Las pruebas de carga masiva no están acreditadas.

## 11. Despliegue en Railway

La demo pública compartida por el equipo es [https://barriostock.up.railway.app/](https://barriostock.up.railway.app/).

El repositorio no incluye un manifiesto de Railway ni la configuración de servicios y variables almacenadas en el panel. Por ello, confirmar en Railway antes de modificar el despliegue:

1. Qué servicio publica el frontend y cuál ejecuta la API.
2. Dónde se aloja la base de datos y su accesibilidad desde el backend.
3. Qué `VITE_API_URL` se inyecta durante el build del frontend.
4. Qué origen se permite en CORS si frontend y API usan dominios distintos.
5. Que secretos se guardan en variables protegidas y no en el repositorio.
6. Que health checks y logs corresponden a los servicios reales.

La configuración Nginx `proxy_pass http://backend:8000` pertenece a la red interna de Docker Compose. No copiarla a Railway sin confirmar que exista un servicio accesible con ese nombre.

## 12. Seguridad y operación

- Cambiar los valores de ejemplo de secretos y contraseñas antes de desplegar.
- Mantener `.env` fuera de Git.
- No exponer Oracle a Internet; el Compose local lo publica en `127.0.0.1`.
- Configurar CORS con los orígenes exactos del entorno.
- Usar datos ficticios en las pruebas y ocultar información sensible en evidencias.
- No usar la base mock como sustituto de una verificación de persistencia Oracle.
- Mantener backup y restauración de Oracle como tareas separadas; el volumen Docker no es backup.

## 13. Problemas frecuentes

| Síntoma | Comprobación / acción |
|---|---|
| Oracle aún no está saludable | Esperar la inicialización, revisar `docker compose logs -f oracle-db` y la memoria disponible en Docker. |
| Backend no conecta a Oracle en Compose | Confirmar `DB_HOST=oracle-db`, `DB_PORT=1521`, usuario, contraseña y `DB_SERVICE`. |
| Backend local no conecta a Oracle | Confirmar que `oracle-db` está iniciado y usar `DB_HOST=localhost`, `DB_PORT=1522`. |
| Frontend local no llega a API | Revisar `frontend/.env.local`, `VITE_API_URL=http://localhost:8000/api/v1` y configuración CORS del backend. |
| API no carga desde Docker frontend | Revisar que backend esté saludable y que Nginx tenga la ruta `/api/` al servicio Compose `backend:8000`. |
| Swagger muestra 404 en el frontend | Abrir `http://localhost:8000/docs`; Swagger no se sirve en el puerto 5173. |
| Telegram responde en sandbox | Confirmar que el token real está configurado en el backend y probar solo con un Chat ID autorizado. |
| Importación es rechazada | Verificar extensión, UTF-8, encabezados, valores y respuesta exacta reportada por la API. |
