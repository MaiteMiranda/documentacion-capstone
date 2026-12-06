# Sprint Backlog de BarrioStock


## Sprint 1 - Base técnica

### Objetivo

Dejar una base ejecutable e integrada para desarrollar BarrioStock: frontend, API, persistencia y autenticación.

### ¿Qué se desarrolló?

- Estructura inicial del frontend con React y Vite.
- API backend con FastAPI y conexión a Oracle Database.
- Modelo inicial de datos y datos de prueba.
- Entorno local con Docker Compose y configuración mediante variables de entorno.
- Inicio de sesión con RUT y contraseña, autenticación Bearer y control de acceso por rol.
- Contrato API para coordinar la integración entre frontend y backend.

### Historias y trabajo

| ID | Historia / trabajo | Estado registrado |
|---|---|---|
| HU01 | Iniciar sesión con RUT y contraseña. | Implementada |
| Técnico | Configurar React/Vite, FastAPI, Oracle y Docker Compose. | Completado según retrospectiva |
| Técnico | Definir modelo inicial de datos, variables de entorno y contrato API. | Completado según retrospectiva |
| Técnico | Implementar token Bearer, protección de rutas y autorización por rol. | Implementado según backlog |
| Técnico | Crear datos de prueba para desarrollo. | Completado según backlog |

### Criterios de aceptación

- Los servicios principales pueden iniciarse en el entorno local documentado.
- Las credenciales válidas permiten iniciar sesión.
- Credenciales inválidas, RUT inválido o contraseña vacía se rechazan.
- Las rutas protegidas requieren autenticación.
- Las acciones administrativas están restringidas al rol correspondiente.

### Resultado registrado

La retrospectiva informa que React y FastAPI quedaron separados, se definió la arquitectura, se inicializó Oracle y Docker Compose permitió probar los servicios juntos. El contrato de API se utilizó para preparar la integración. Como mejoras se anotaron normalizar variables de entorno, crear `.env.example`, configurar CORS y validar Oracle antes de completar la interfaz.

## Sprint 2 - POS y FEFO

### Objetivo

Completar el flujo central de venta e integrar la priorización de lotes por vencimiento.

### ¿Qué se desarrolló?

- Pantalla POS con búsqueda por código de barras o nombre, selección de productos y lector USB.
- Carrito para agregar productos, modificar cantidades y quitar artículos.
- Servicio FEFO que selecciona lotes por fecha de vencimiento y calcula los descuentos de 50%, 30%, 15% o 0%.
- Flujo de registro de ventas en efectivo, tarjeta y fiado, con actualización del stock.
- Alertas para productos y lotes próximos a vencer.
- Validaciones para códigos no encontrados y carritos vacíos.

### Historias y trabajo

| ID | Historia / trabajo | Estado registrado |
|---|---|---|
| HU02 | Buscar o escanear productos desde el POS. | Implementada |
| HU03 | Aplicar reglas FEFO durante la consulta/venta. | Implementada |
| HU04 | Modificar cantidades del carrito. | Implementada |
| HU05 | Registrar ventas en efectivo. | Implementada |
| HU06 | Registrar ventas con tarjeta. | Implementada |
| HU07 | Registrar ventas fiadas. | Implementada |
| HU14 | Consultar alertas FEFO. | Implementada |
| Técnico | Actualizar stock según la venta y validar producto inexistente o carrito vacío. | Implementado según backlog |

### Criterios de aceptación

- La búsqueda encuentra productos existentes y comunica cuando un código no existe.
- El lector USB funciona como teclado y envía la consulta.
- El carrito permite cambiar cantidades y eliminar productos.
- La venta válida actualiza el stock; un carrito vacío no se procesa.
- La regla de descuento se aplica según los días al vencimiento:

| Días al vencimiento | Descuento |
|---|---:|
| Vencido o 0 días | 50% |
| 1–3 días | 30% |
| 4–7 días | 15% |
| Más de 7 días | 0% |

### Resultado registrado

La retrospectiva informa que el POS quedó operativo y FEFO se centralizó en un servicio. Registra validación de los tramos 50%, 30%, 15% y 0%, además de ventas en efectivo, tarjeta y fiado. Como mejoras se anotaron aumentar los escenarios límite, usar fechas mock coherentes y aclarar los mensajes para códigos no encontrados.

## Sprint 3 - Fiados, abonos y Telegram

### Objetivo

Digitalizar las cuentas por cliente, controlar el crédito y habilitar recordatorios de cobranza.

### ¿Qué se desarrolló?

- Registro de clientes y validación de RUT, incluyendo control de duplicados.
- Límites de crédito y validación de ventas fiadas según el saldo disponible.
- Registro de abonos y actualización del saldo del cliente.
- Historial individual de cargos, abonos y actividad del cliente.
- Notificaciones de cobranza mediante Telegram Bot API y soporte para Chat ID.

### Historias y trabajo

| ID | Historia / trabajo | Estado registrado |
|---|---|---|
| HU08 | Registrar clientes. | Implementada |
| HU09 | Definir y controlar límites de crédito. | Implementada |
| HU10 | Registrar abonos y actualizar saldos. | Implementada |
| HU15 | Consultar historial individual relacionado con clientes y movimientos. | Implementada |
| HU16 | Enviar recordatorios por Telegram. | Implementada |
| Técnico | Validar RUT, clientes duplicados, abonos y ventas que exceden el crédito. | Implementado según backlog |

### Criterios de aceptación

- Un RUT inválido o duplicado se rechaza.
- Una venta fiada no excede el crédito disponible y queda asociada al cliente.
- El límite no se reduce por debajo de la deuda vigente.
- Un abono válido actualiza el saldo; uno que excede la deuda se rechaza.
- El historial muestra los movimientos del cliente.
- Telegram informa claramente cuándo falta el Chat ID; un envío real requiere credenciales y un chat de prueba configurados.

### Resultado registrado

La retrospectiva informa que el cuaderno digital, los abonos, el control de límites y el historial individual quedaron integrados. También registra que Telegram reemplazó WhatsApp y fue probado en sandbox y mediante la API real. Se identificaron como mejoras documentar el Chat ID, automatizar su vinculación y aclarar mensajes.

## Sprint 4 - Inventario, PWA y cierre

### Objetivo

Completar la administración de inventario, ofrecer el catálogo público móvil y preparar el cierre del MVP.

### ¿Qué se desarrolló?

- Administración de productos y proveedores.
- Recepción de inventario por lote, con cantidad, costo y fecha de vencimiento.
- Importación de productos desde CSV UTF-8 y archivos Excel `.xlsx`.
- Catálogo público de ofertas express como PWA, con acceso desde un enlace o código QR.
- Indicadores del negocio y ajustes de interfaz para pantallas móviles.
- Pruebas de cierre, compilación del frontend, lint y documentación del despliegue.

### Historias y trabajo

| ID | Historia / trabajo | Estado registrado |
|---|---|---|
| HU11 | Gestionar productos. | Implementada |
| HU12 | Recibir inventario por lote. | Implementada |
| HU13 | Importar catálogo desde CSV o `.xlsx`. | Implementada |
| HU17 | Consultar ofertas en el catálogo público. | Implementada |
| HU18 | Visualizar indicadores del negocio. | Implementada |
| HU19 | Utilizar la aplicación desde móvil mediante PWA / diseño responsive. | Implementada |
| Técnico | Gestionar proveedores, lotes y movimientos de inventario. | Implementado según backlog |
| Técnico | Ejecutar pruebas de cierre, build, lint y documentar despliegue. | Registrado como trabajo de cierre |

### Criterios de aceptación

- El administrador puede gestionar productos, proveedores y recepciones.
- Una recepción válida incrementa stock y conserva la información del lote.
- CSV UTF-8 y `.xlsx` válidos pueden importarse; archivos o columnas inválidos se rechazan.
- El catálogo PWA público muestra ofertas sin requerir inicio de sesión.
- La interfaz y el header se pueden utilizar en computador y móvil.
- Se ejecutan las suites automatizadas, build y lint; los resultados y fallos se registran.

### Resultado registrado

La retrospectiva informa que se incorporaron recepciones por lote, importación CSV/`.xlsx`, ajustes responsive y pruebas frontend; también registra la eliminación de la funcionalidad de caja. El cierre histórico reporta 118 pruebas automatizadas aprobadas, frontend compilado y ESLint aprobado. El detalle de esa evidencia se encuentra en el plan de pruebas y en la retrospectiva del Sprint.

## Definición de terminado

Una historia se considera terminada cuando:

1. Está implementada e integrada.
2. Cumple sus criterios de aceptación.
3. Las entradas inválidas se manejan con mensajes comprensibles.
4. Mantiene consistencia de stock, ventas y saldos.
5. Se ejecutan las pruebas correspondientes y se registra su resultado real.
6. La evidencia disponible se identifica con Sprint, caso y versión.
7. La documentación directamente relacionada está actualizada.
