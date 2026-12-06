# Plan de pruebas
## 1. Control del documento

| Versión | Iteración | Contenido incorporado | Estado |
|---|---|---|---|
| 1.0 | Sprint 1 — Base técnica | Entorno, API, inicio de sesión, autorización y acceso por roles | Plan |
| 1.1 | Sprint 2 — POS y FEFO | Búsqueda, carrito, descuentos, ventas, stock y alertas | Plan |
| 1.2 | Sprint 3 — Fiados y Telegram | Clientes, crédito, abonos, saldos, historial y notificaciones | Plan |
| 1.3 | Sprint 4 — Inventario y cierre | Productos, proveedores, recepciones, importación, PWA y regresión | Plan |
| 1.4 | Cierre | Consolidación de resultados, defectos y evidencias de todos los Sprints | Pendiente |

Cada Sprint debe ejecutar sus casos nuevos y una regresión de los casos aprobados en los Sprints anteriores. Al cierre de cada Sprint, actualizar este archivo con la versión, fecha, responsable, resultado real y rutas de evidencia.

## 2. Objetivo y alcance

Verificar que BarrioStock cumpla sus criterios de aceptación mediante pruebas repetibles de interfaz, API e integración. El alcance corresponde al MVP definido en las historias HU01–HU19:

- Inicio de sesión, validación de credenciales, token y permisos.
- POS, lector USB, carrito, pagos, stock y reglas FEFO.
- Clientes, límites de crédito, ventas fiadas, abonos e historial.
- Notificaciones por Telegram.
- Administración de productos y proveedores, recepción e importación.
- Catálogo público PWA, interfaz adaptable y ejecución local.

No se consideran evidencias de rendimiento o carga masiva como si ya se hubieran ejecutado. Las pruebas de carga con JMeter, k6 o Locust quedan fuera de este plan funcional hasta que se acuerden y ejecuten por separado.

### 2.1 Trabajo realizado y resultados históricos por Sprint

El siguiente resumen refleja lo registrado en el Product Backlog y las retrospectivas. El estado **Completado según retrospectiva** resume los resultados del Sprint; no significa que exista una captura individual para cada caso de prueba.

| Sprint | Trabajo realizado | Resultado registrado |
|---|---|---|
| 1 — Base técnica | Separación de React y FastAPI, arquitectura inicial, Oracle, Docker Compose, contrato de API, login y autenticación Bearer. | Arquitectura estable, base inicial creada y entorno local reproducible; integración frontend/backend preparada. |
| 2 — POS y FEFO | Búsqueda y escaneo, carrito, servicio FEFO, descuentos por vencimiento, alertas y ventas. | POS operativo; retrospectiva registra validación de descuentos 50%, 30%, 15% y 0%, y ventas en efectivo, tarjeta y fiado. |
| 3 — Fiados y Telegram | Clientes, límites de crédito, ventas fiadas, abonos, saldos, historial y recordatorios. | Cuaderno digital e historial individual operativos; Telegram probado en sandbox y con API real. Se registró como mejora explicar el requisito de Chat ID. |
| 4 — Inventario y cierre | Productos, recepción de lotes, importación CSV/`.xlsx`, catálogo PWA, ajustes responsive, pruebas automatizadas y documentación. | Retrospectiva registra 118 pruebas automatizadas aprobadas, frontend compilado y ESLint aprobado; MVP documentado. |

#### Resultado automatizado histórico

Los documentos de cierre (`07_RETROSPECTIVAS.md` y `08_PLAN_PRUEBAS.md`) registran, al cierre del Sprint 4:

- Backend: **77 pruebas aprobadas**.
- Frontend: **41 pruebas aprobadas**.
- Total informado: **118 pruebas aprobadas**.

Este resultado histórico se puede presentar como el cierre documentado del Sprint 4. No representa una nueva ejecución ni evidencia que todos los casos manuales de este plan se hayan ejecutado individualmente.

## 3. Estrategia de prueba por Sprint

El equipo trabaja de forma incremental con Scrum. Por lo tanto, el plan se actualiza **en cada Sprint**; no se espera a terminar el producto para probarlo.

1. Revisar las historias y criterios de aceptación del Sprint.
2. Preparar un entorno local aislado y datos de prueba.
3. Ejecutar los casos manuales y automatizados del Sprint.
4. Registrar resultado real, defectos y evidencia.
5. Corregir y volver a probar los casos fallidos.
6. Ejecutar regresión de lo aprobado anteriormente.
7. Adjuntar el resumen y las evidencias a la retrospectiva/entrega del Sprint.

### Tipos de prueba

| Tipo | Aplicación |
|---|---|
| Funcional manual | Comprobar los flujos desde la interfaz, con datos controlados. |
| API / integración | Verificar respuestas, validaciones, autenticación e integración con Oracle o mocks. |
| Regresión | Confirmar que un cambio no rompa flujos ya aprobados. |
| Responsive / PWA | Revisar presentación móvil, navegación pública y experiencia instalable. |
| Automatizada | Ejecutar las suites Pytest y Vitest, además de build y lint del frontend. |

## 4. Roles

| Rol | Responsable |
|---|---|
| Referente de frontend y experiencia de usuario | Maite Miranda |
| Referente de backend, API y persistencia | Karen Fernández |
| Ejecución y revisión cruzada | Equipo del Sprint; registrar quién ejecuta cada caso |

El rol de referente no limita que la otra integrante ejecute o revise un caso. Siempre que sea posible, otra integrante debe revisar los casos críticos antes de cerrar el Sprint.

## 5. Entorno y datos de prueba

### Entorno recomendado

- Ejecutar la validación principal en el entorno local con Docker Compose.
- Aplicación: `http://localhost:5173`.
- Documentación de API: `http://localhost:8000/docs`.
- Estado de API: `http://localhost:8000/health`.
- Para pruebas de integración, confirmar que Oracle está disponible o anotar explícitamente si se está usando el modo mock.
- Railway puede utilizarse para una comprobación de humo del despliegue, no para realizar pruebas destructivas ni cargar datos reales.

Comandos de referencia desde la raíz del proyecto:

```powershell
docker compose up --build -d
docker compose ps
```

Al finalizar:

```powershell
docker compose down
```

No ejecutar `docker compose down -v` salvo que se haya autorizado borrar la base de datos local y se hayan respaldado los datos que deban conservarse.

### Preparación de datos

- Utilizar solamente datos de prueba en una base local o de pruebas.
- Para autenticación, usar usuarios de prueba disponibles en el seed y mantener sus contraseñas fuera de capturas y documentos.
- Crear productos y lotes identificables como datos de prueba; no usar información real de clientes.
- Antes de probar FEFO, preparar lotes con fechas calculadas respecto del día de ejecución. No depender de fechas antiguas fijas del seed.
- Registrar los datos necesarios para repetir el caso (producto de prueba, stock inicial, vencimiento relativo y forma de pago), sin incluir contraseñas, tokens ni datos personales reales.
- Para Telegram real, utilizar un bot y un Chat ID de prueba con autorización. Si no están configurados, registrar el resultado como sandbox/no configurado; no afirmar que se entregó un mensaje real.

## 6. Registro de resultados

Estados permitidos:

- **Pendiente:** aún no ejecutado.
- **Aprobado:** resultado observado coincide con el esperado y existe evidencia.
- **Fallido:** resultado observado no cumple lo esperado; registrar defecto.
- **Bloqueado:** no fue posible probarlo; explicar el impedimento y cómo retomarlo.
- **No aplica:** justificar por qué el caso no corresponde al entorno o alcance del Sprint.

### Plantilla de ejecución por caso

Completar una fila por caso ejecutado. No marcarlo como Aprobado sin resultado observado y evidencia revisable.

| ID del caso | Fecha / build | Ejecutado por | Resultado observado | Estado | Evidencia | Defecto / observación |
|---|---|---|---|---|---|---|
| `S1-AUTH-01` | `AAAA-MM-DD / commit` | `Nombre` | `Descripción breve` | `Pendiente` | `ruta/archivo.png` | `Ninguno o ID del issue` |

## 7. Casos de prueba por Sprint

### Sprint 1 — Base técnica, API y autenticación

**Versión del plan:** 1.0
**Historias relacionadas:** HU01 y criterios de base técnica del Product Backlog.

| ID | Caso y pasos | Resultado esperado | Estado / evidencia |
|---|---|---|---|
| S1-ENV-01 | Ejecutar `docker compose up --build -d` y revisar `docker compose ps`. | Frontend, backend y Oracle inician; registrar cualquier servicio que no llegue a estado saludable. | Pendiente · `S1-ENV-01.png` |
| S1-API-01 | Abrir `http://localhost:8000/health` y consultar Swagger en `/docs`. | La API responde y Swagger presenta las rutas disponibles. Registrar el estado de conexión a DB informado por el health check. | Pendiente · `S1-API-01.png` |
| S1-AUTH-01 | Iniciar sesión desde la interfaz con un usuario de prueba válido. | La sesión se inicia, el usuario llega a la pantalla permitida y las solicitudes protegidas utilizan autenticación. | Pendiente · `S1-AUTH-01.png` |
| S1-AUTH-02 | Intentar iniciar sesión con contraseña incorrecta, contraseña vacía y RUT inválido, en intentos separados. | Cada intento inválido es rechazado; se muestra una validación comprensible en español y no se inicia sesión. | Pendiente · `S1-AUTH-02.png` |
| S1-AUTH-03 | Consultar una ruta protegida sin token y repetir con un usuario sin rol ADMIN en una ruta administrativa. | Sin token se deniega el acceso; un rol no autorizado no puede operar funciones administrativas. Registrar códigos HTTP observados. | Pendiente · `S1-AUTH-03.png` |
| S1-UI-01 | Abrir login y navegación en una ventana de escritorio y otra de ancho móvil. | La pantalla se presenta y permite utilizar sus controles sin desbordamientos que impidan el flujo. | Pendiente · `S1-UI-01-desktop.png`, `S1-UI-01-movil.png` |

**Criterio de salida del Sprint 1:** entorno reproducible, API accesible, login válido e inválido comprobados, y autorización verificada para rutas protegidas.

### Sprint 2 — Punto de venta y FEFO

**Versión del plan:** 1.1
**Historias relacionadas:** HU02–HU07, HU14.

| ID | Caso y pasos | Resultado esperado | Estado / evidencia |
|---|---|---|---|
| S2-POS-01 | En POS, buscar un producto existente por código y por nombre; probar también un código inexistente. | El producto existente aparece con información del lote disponible; el código inexistente produce un mensaje claro y no agrega un producto incorrecto. | Pendiente · `S2-POS-01.png` |
| S2-POS-02 | Conectar un lector USB, enfocar la búsqueda y escanear un código válido. Repetir escribiendo el código manualmente. | El lector envía el código como teclado y el Enter inicia la búsqueda; la entrada manual también funciona. La cámara no forma parte de este caso. | Pendiente · `S2-POS-02.png` |
| S2-FEFO-01 | Preparar lotes de prueba con vencimiento: vencido, hoy, en 1, 3, 4, 7 y 8 días. Consultar cada producto desde POS/API. | Vencido o 0 días: 50%; 1–3 días: 30%; 4–7 días: 15%; más de 7 días: 0%. Se selecciona primero el lote disponible que vence antes. | Pendiente · `S2-FEFO-01-matriz.png` |
| S2-FEFO-02 | Comparar precio base, descuento mostrado y precio final para cada tramo FEFO. | El precio final corresponde al descuento de la regla; registrar precio base y resultado observado para poder repetir el cálculo. | Pendiente · `S2-FEFO-02.png` |
| S2-POS-03 | Agregar productos al carrito, aumentar y disminuir cantidades, eliminar un producto y vaciar el carrito. | El total y cantidades se actualizan correctamente; los elementos eliminados no permanecen en la venta. | Pendiente · `S2-POS-03.png` |
| S2-POS-04 | Intentar confirmar una venta con carrito vacío y luego una venta con cantidad superior al stock disponible. | La venta vacía no se procesa; el sistema no permite vender más unidades que el stock y muestra un mensaje comprensible. | Pendiente · `S2-POS-04.png` |
| S2-POS-05 | Confirmar una venta de prueba en efectivo y otra con tarjeta; comparar stock antes y después. | Cada venta válida queda registrada con su forma de pago y descuenta las unidades vendidas del lote correspondiente. | Pendiente · `S2-POS-05.png` |
| S2-POS-06 | Abrir las alertas FEFO y revisar un lote de prueba próximo a vencer. | La alerta muestra el producto/lote correspondiente y el descuento esperado según los días restantes. | Pendiente · `S2-POS-06.png` |

**Criterio de salida del Sprint 2:** búsqueda, carrito, reglas FEFO en sus límites, venta y actualización de inventario verificadas. Repetir la matriz FEFO con fechas relativas al día de la ejecución.

### Sprint 3 — Fiados, clientes, abonos y Telegram

**Versión del plan:** 1.2
**Historias relacionadas:** HU08–HU10 y HU16.

| ID | Caso y pasos | Resultado esperado | Estado / evidencia |
|---|---|---|---|
| S3-FIA-01 | Crear un cliente de prueba con datos válidos. Intentar registrar el mismo RUT y luego un RUT inválido. | El cliente válido queda disponible; el duplicado y el RUT inválido se rechazan con una explicación en español. | Pendiente · `S3-FIA-01.png` |
| S3-FIA-02 | Consultar o editar el límite de crédito con un valor no negativo; intentar guardar un límite inferior a una deuda existente. | Se aceptan valores válidos; no se permite dejar un límite por debajo de la deuda actual. | Pendiente · `S3-FIA-02.png` |
| S3-FIA-03 | Registrar una venta fiada válida a un cliente y revisar su saldo. Repetir con un total que exceda el crédito disponible y sin seleccionar cliente. | La venta permitida incrementa la deuda; los casos que superan el límite o carecen de cliente son rechazados sin crear una venta incorrecta. | Pendiente · `S3-FIA-03.png` |
| S3-FIA-04 | Registrar un abono positivo menor que la deuda y volver a consultar el saldo. | El abono se registra y el saldo disminuye por el monto abonado. | Pendiente · `S3-FIA-04.png` |
| S3-FIA-05 | Intentar registrar un abono igual a cero, negativo o superior a la deuda. | Los montos inválidos y el pago superior al saldo se rechazan; no se altera la deuda si la operación falla. | Pendiente · `S3-FIA-05.png` |
| S3-FIA-06 | Abrir el historial individual del cliente después de una venta fiada y un abono. | El historial permite reconocer los cargos y abonos registrados y el saldo actualizado. | Pendiente · `S3-FIA-06.png` |
| S3-TG-01 | Probar el flujo con Telegram sin Chat ID configurado; después, si hay credenciales de prueba, enviar un mensaje a un chat autorizado. | Sin Chat ID se comunica el requisito y no se afirma un envío real. Con configuración de prueba, se registra la respuesta real del servicio. No incluir token ni Chat ID en la captura. | Pendiente · `S3-TG-01.png` |

**Criterio de salida del Sprint 3:** integridad de saldos, restricciones de crédito y abonos verificadas; Telegram se clasifica claramente como sandbox, no configurado o envío real confirmado.

### Sprint 4 — Inventario, importación, PWA y cierre

**Versión del plan:** 1.3
**Historias relacionadas:** HU11–HU13 y HU17–HU19.

| ID | Caso y pasos | Resultado esperado | Estado / evidencia |
|---|---|---|---|
| S4-INV-01 | Con rol ADMIN, crear y editar un producto de prueba; repetir con un código de barras duplicado. | Los datos válidos se guardan; el código duplicado se rechaza sin reemplazar otro producto. | Pendiente · `S4-INV-01.png` |
| S4-INV-02 | Crear un proveedor y recibir un lote válido con cantidad y vencimiento; consultar inventario y alertas. | La recepción queda registrada, incrementa el stock y deja trazabilidad del lote y proveedor. | Pendiente · `S4-INV-02.png` |
| S4-INV-03 | Intentar recibir cantidad cero o un producto inexistente. | La recepción inválida se rechaza y no crea stock o movimiento incorrecto. | Pendiente · `S4-INV-03.png` |
| S4-IMP-01 | Importar un archivo CSV UTF-8 válido con los encabezados documentados y revisar los productos creados. | El formato reconocido importa los datos válidos y reporta el resultado de la operación. | Pendiente · `S4-IMP-01.png` |
| S4-IMP-02 | Importar CSV sin encabezados requeridos, archivo vacío y formato no admitido. | Cada archivo inválido se rechaza con un mensaje que permita identificar el problema; guardar la respuesta real aunque el texto difiera del esperado. | Pendiente · `S4-IMP-02.png` |
| S4-IMP-03 | Importar un `.xlsx` válido y repetir con un libro vacío o columnas requeridas ausentes. | El archivo válido se procesa; los archivos o columnas inválidos se informan y no se presentan como una importación correcta. | Pendiente · `S4-IMP-03.png` |
| S4-PWA-01 | Abrir `/pwa/dontito` sin iniciar sesión y revisar ofertas; probar también desde un teléfono o emulador móvil. | El catálogo público se muestra sin login, con productos/ofertas disponibles y una presentación adecuada para móvil. | Pendiente · `S4-PWA-01.png` |
| S4-PWA-02 | Revisar el QR o enlace público desde el panel y comprobar que lleva al catálogo esperado. | El enlace abre el catálogo público del entorno probado. Ocultar dominios internos si la captura no es pública. | Pendiente · `S4-PWA-02.png` |
| S4-REL-01 | Ejecutar build, lint, suites automatizadas y una pasada de regresión de S1–S3. Probar Railway como smoke test si está disponible. | Registrar cada comando, conteos y fallos reales. La demo debe cargar y permitir el flujo verificado; no declarar aprobado un módulo que no se haya probado. | Pendiente · `S4-REL-01.txt`, capturas de regresión |

**Criterio de salida del Sprint 4:** flujos administrativos e importaciones comprobados, PWA revisada, regresión ejecutada y reporte final actualizado con defectos pendientes y evidencias.

## 8. Ejecución de pruebas automatizadas

Ejecutar desde la raíz del repositorio o cambiar a la carpeta indicada:

```powershell
# Backend
Set-Location backend
python -m pytest -q
Set-Location ..

# Frontend
Set-Location frontend
npm test -- --reporter=dot
npm run lint
npm run build
Set-Location ..

# Configuración de Compose
docker compose config -q
```

Guardar la salida de consola como evidencia de texto, incluyendo fecha, commit/versión y código de salida. Si una suite falla, registrar el nombre exacto de la prueba, lo esperado y lo observado; no contabilizar esa ejecución como una suite completamente aprobada.

### Revalidación automatizada posterior

**Fecha de ejecución: 2026-12-05.** Esta revalidación se hizo sobre el estado actual del repositorio y es posterior al resultado histórico de 118 pruebas:

| Validación | Resultado observado |
|---|---|
| Backend — Pytest | 78 casos ejecutados: 77 aprobados y 1 fallido. Falló `tests/test_extended_api.py::test_importacion_csv_sin_columna_requerida`: la prueba espera el texto `"Columnas requeridas"` y la respuesta actual comienza con `"Faltan columnas requeridas"`. Volver a ejecutar tras acordar o corregir el contrato del mensaje. |
| Frontend — Vitest | 48 pruebas aprobadas en 7 archivos. |
| Frontend — build | `npm run build` finalizó correctamente. |
| Docker Compose | `docker compose config -q` finalizó correctamente. |
| Evidencia manual de interfaz | No se recopilaron capturas durante esta ejecución; todos los casos manuales de este plan parten como Pendientes. |
| Pruebas de carga | No ejecutadas. |

La revalidación actual no queda totalmente aprobada hasta resolver o actualizar de forma justificada el contrato del mensaje y volver a ejecutar backend. Mantener el resultado histórico y esta revalidación como registros separados; no presentar el resultado histórico como si fuera el estado actual del repositorio.


## 10. Criterios de aceptación y cierre

Un caso puede marcarse **Aprobado** cuando:

1. Se ejecutó en un entorno identificado y con datos controlados.
2. El resultado observado coincide con el esperado.
3. La evidencia está guardada y se puede relacionar con el ID del caso.
4. No queda un defecto crítico abierto que invalide ese flujo.

El Sprint se cierra cuando los casos de aceptación críticos fueron ejecutados, los fallidos tienen defecto registrado, los bloqueados tienen motivo y plan de resolución, se ejecutó regresión y el resumen del Sprint fue revisado por el equipo.