# Docker y Docker Compose

## 2. Arquitectura de contenedores

```mermaid
flowchart LR
    Browser["Navegador<br/>localhost:5173"]

    subgraph Compose["Red privada de Docker Compose"]
        Front["frontend<br/>Nginx + React build<br/>puerto interno 80"]
        API["backend<br/>FastAPI/Uvicorn<br/>puerto interno 8000"]
        Oracle[("oracle-db<br/>Oracle Free 23c<br/>puerto interno 1521")]
        Volume[("oracle_data<br/>volumen persistente")]
    end

    Telegram["Telegram Bot API<br/>(opcional)"]

    Browser -->|"HTTP :5173"| Front
    Front -->|"archivos SPA"| Browser
    Front -->|"/api/* → backend:8000"| API
    API -->|"DB_HOST=oracle-db<br/>DB_PORT=1521"| Oracle
    Oracle --- Volume
    API -. "HTTPS opcional" .-> Telegram
    Browser -. "localhost:8000" .-> API
    Browser -. "127.0.0.1:1522" .-> Oracle
```

El frontend sirve la aplicación React mediante Nginx. Las llamadas `/api/` se reenvían al servicio `backend` dentro de la red Compose. FastAPI accede a Oracle por el nombre interno `oracle-db`. El volumen `oracle_data` conserva archivos de datos al reiniciar o detener contenedores.

## 3. Servicios, puertos y dependencias

| Servicio Compose | Imagen / build | Puerto del contenedor | Puerto del equipo | Dependencia |
|---|---|---:|---:|---|
| `oracle-db` | `gvenzl/oracle-free:23-slim` | 1521 | `127.0.0.1:${ORACLE_PORT:-1522}` | Ninguna |
| `backend` | `backend/Dockerfile` | 8000 | `${BACKEND_PORT:-8000}` | Espera health check de Oracle |
| `frontend` | `frontend/Dockerfile` | 80 | `${FRONTEND_PORT:-5173}` | Espera health check del backend |

Accesos habituales:

- Frontend: `http://localhost:5173`
- API: `http://localhost:8000`
- Swagger: `http://localhost:8000/docs`
- Health: `http://localhost:8000/health`
- Oracle desde el equipo: `localhost:1522`
- Oracle desde el backend: `oracle-db:1521/FREEPDB1`

El puerto Oracle se publica solo en loopback en la configuración actual. El backend se publica en el host para permitir diagnóstico local; no exponerlo a Internet sin una configuración de producción apropiada.

## 4. Requisitos

- Git para obtener el repositorio.
- Docker Desktop con Compose en Windows/macOS, o Docker Engine y Compose plugin en Linux.
- Recursos suficientes para Oracle Database Free. Revisar la memoria asignada a Docker si Oracle se reinicia o no llega a estado saludable.

## 5. Configurar variables

Desde la raíz del repositorio:

```powershell
Copy-Item .env.example .env
notepad .env
```

En macOS/Linux:

```bash
cp .env.example .env
```

Antes de iniciar, cambiar los valores de ejemplo de:

- `SECRET_KEY`
- `ORACLE_PASSWORD`
- `DB_PASSWORD`

La contraseña administrativa de Oracle y la contraseña de `APP_USER` son variables distintas. `DB_USER`/`DB_PASSWORD` deben coincidir con el usuario de aplicación configurado para Oracle. No versionar el `.env` ni colocar credenciales reales en documentación o capturas.

### Variables usadas por Compose

| Variable | Valor predeterminado | Servicio / función |
|---|---|---|
| `PROJECT_NAME` | `BarrioStock API` | Nombre mostrado por la API |
| `API_V1_STR` | `/api/v1` | Prefijo versionado de la API |
| `SECRET_KEY` | Valor de desarrollo no seguro | Clave de aplicación; reemplazar antes de uso |
| `ORACLE_PASSWORD` | Placeholder local | Contraseña administrativa Oracle |
| `DB_USER` | `barriostock_user` | Usuario Oracle de la aplicación |
| `DB_PASSWORD` | Placeholder local | Contraseña del usuario de aplicación |
| `DB_SERVICE` | `FREEPDB1` | Servicio Oracle |
| `ORACLE_PORT` | `1522` | Puerto Oracle en loopback del host |
| `BACKEND_PORT` | `8000` | Puerto de API publicado en el host |
| `FRONTEND_PORT` | `5173` | Puerto del frontend publicado en el host |
| `TELEGRAM_BOT_TOKEN` | Token mock | Integración opcional |
| `TELEGRAM_DEFAULT_CHAT_ID` | Vacío | Chat predeterminado opcional |

En Compose, el frontend se construye con `VITE_API_URL=/api/v1`; Nginx reenvía esa ruta al backend. El `.env` raíz no configura automáticamente el entorno de desarrollo Vite si se ejecuta `npm run dev` fuera de Docker.

## 6. Construir e iniciar

Desde la raíz:

```powershell
docker compose up --build -d
```

Verificar servicios:

```powershell
docker compose ps
docker compose logs --tail=100 oracle-db
docker compose logs --tail=100 backend
docker compose logs --tail=100 frontend
```

La primera creación de Oracle puede tardar varios minutos. El health check de Oracle tiene un periodo de inicio extendido; el backend espera que Oracle esté saludable y el frontend espera que el backend responda en `/health`.

Comprobaciones rápidas en PowerShell:

```powershell
Invoke-WebRequest http://localhost:8000/health
Invoke-WebRequest http://localhost:5173/
```

Luego abrir:

- `http://localhost:5173` — interfaz.
- `http://localhost:8000/docs` — Swagger.
- `http://localhost:8000/health` — estado del backend.
- `http://localhost:5173/pwa/dontito` — catálogo público.

## 7. Nginx y comunicación interna

El Dockerfile frontend utiliza una etapa de build Node para generar los archivos estáticos y una imagen Nginx para servirlos. `frontend/nginx.conf`:

- Usa fallback a `index.html` para navegación SPA.
- Reenvía las rutas `/api/` a `http://backend:8000`.
- Mantiene frontend y backend en una misma red privada Compose.

La ruta del upstream `backend` solo se resuelve dentro de esa red. No usar `proxy_pass http://backend:8000` fuera de Compose, por ejemplo en una configuración de Railway que no comparta esa red. En un despliegue con frontend y API separados se debe configurar la URL pública correspondiente en el build del frontend y permitir el origen exacto en CORS.

Swagger y health checks no están publicados a través de la configuración Nginx actual: se consultan en el puerto backend del host.

## 8. Inicialización y almacenamiento

Oracle monta:

```text
database/01_init.sql → /container-entrypoint-initdb.d/01_init.sql
database/02_seed.sql → /container-entrypoint-initdb.d/02_seed.sql
```

Los scripts se ejecutan al inicializar un volumen de Oracle nuevo. Los reinicios posteriores reutilizan el volumen y no vuelven a aplicar el seed.

El volumen con nombre `oracle_data` almacena los datos en Docker. `docker compose down` detiene y elimina los contenedores, pero conserva el volumen. El volumen **no es un respaldo**: no protege frente a borrado accidental, corrupción o pérdida del equipo.

### Reinicializar la base local

> **Destructivo:** elimina todos los datos contenidos en el volumen local.

```powershell
docker compose down -v
docker compose up --build -d
```

Usar solo en desarrollo cuando se quiera crear una base limpia y se acepte perder los datos locales. No ejecutar en un entorno con datos que deban conservarse.

## 9. Comandos de ciclo de vida

```powershell
# Ver estado y health checks
docker compose ps

# Seguir todos los logs
docker compose logs -f

# Logs de un servicio
docker compose logs -f backend

# Reconstruir imágenes y recrear servicios
docker compose up --build -d

# Detener servicios y conservar datos
docker compose down

# Ver configuración interpolada de Compose
docker compose config

# Validar configuración sin imprimirla
docker compose config -q
```

Si se modifican archivos del frontend o backend que se copian a la imagen, reconstruir con `docker compose up --build -d`.

## 10. Ejecución parcial para desarrollo

Para iniciar únicamente Oracle desde Compose:

```powershell
docker compose up -d oracle-db
```

Ejecutar el backend local con su archivo `backend/.env`, las mismas credenciales del `.env` raíz y `DB_HOST=localhost`, `DB_PORT=1522`. Ejecutar el frontend con un archivo `frontend/.env.local`:

```env
VITE_API_URL=http://localhost:8000/api/v1
```

En desarrollo directo, Nginx no participa; el navegador llama a FastAPI en el puerto 8000 y aplica la configuración CORS del backend.

## 11. Salud y observabilidad

- `oracle-db` usa el health check de su imagen.
- `backend` verifica `http://localhost:8000/health`.
- `frontend` espera a que el backend esté saludable antes de iniciar.
- FastAPI expone `/health` y `/api/v1/health`.

Un contenedor iniciado no demuestra por sí solo que una venta haya persistido correctamente. Revisar health checks, conexión Oracle y logs; confirmar persistencia en la base cuando la prueba lo requiera. Si el backend utiliza modo mock, anotarlo explícitamente en la evidencia.

## 12. Problemas frecuentes

| Problema | Qué revisar |
|---|---|
| `oracle-db` no queda saludable | Esperar inicialización inicial, revisar logs y memoria asignada a Docker. |
| Backend no inicia | Revisar logs, puerto 8000, variables de DB y health check Oracle. |
| Oracle funciona en Compose pero no desde el backend local | En Compose usar `oracle-db:1521`; en backend local usar `localhost:1522`. |
| `address already in use` | Cambiar `ORACLE_PORT`, `BACKEND_PORT` o `FRONTEND_PORT` en `.env` y volver a iniciar. |
| Frontend abre, pero falla `/api` | Verificar que backend esté saludable y que Nginx mantenga el proxy `/api/` a `backend:8000`. |
| SPA devuelve 404 en una ruta directa | Confirmar que Nginx conserva `try_files $uri $uri/ /index.html`. |
| Oracle se reinicia o queda `CRASHED` | Revisar memoria, logs y volumen; no borrar el volumen como primer paso. |
| Datos seed no aparecen tras reiniciar | Los scripts se ejecutan en la primera inicialización; revisar si el volumen ya existía. |

