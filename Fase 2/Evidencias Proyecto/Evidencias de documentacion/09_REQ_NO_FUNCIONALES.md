# 0Requisitos no funcionales

## Requisitos no funcionales

### 3.1 Seguridad

| ID | Requisito | Criterio de aceptación / verificación | Estado |
|---|---|---|---|
| RNF-SEG-01 | Las contraseñas no deben almacenarse en texto plano. | Revisar el mecanismo de almacenamiento y comprobar con pruebas que se utiliza hash con salt; una contraseña incorrecta no autentica. | Hash PBKDF2 documentado y probado; volver a verificar en cada cambio de autenticación. |
| RNF-SEG-02 | Las rutas protegidas deben requerir autenticación y validar permisos por rol. | Solicitar una ruta protegida sin token y con un rol sin autorización; el servidor debe denegar el acceso. | Bearer y control ADMIN documentados; mantener pruebas de regresión. |
| RNF-SEG-03 | Las claves, contraseñas y tokens deben configurarse fuera del código fuente. | Revisar archivos versionados y configuración del entorno; no debe haber valores secretos reales en Git, logs ni capturas. | `.env.example` existe; revisar variables reales antes de cada despliegue. |
| RNF-SEG-04 | Las comunicaciones de la aplicación desplegada deben utilizar HTTPS. | Abrir la demo y verificar certificado válido; comprobar que no se transmiten credenciales o tokens por HTTP sin cifrar. | La demo usa dominio Railway; validar HTTPS en cada dominio/servicio publicado. |
| RNF-SEG-05 | La API debe validar entradas y proteger datos persistidos contra inyección. | Probar entradas inválidas y revisar que las consultas a Oracle sean parametrizadas. | Validaciones y consultas parametrizadas documentadas; mantener pruebas. |
| RNF-SEG-06 | CORS debe permitir únicamente los orígenes aprobados para cada entorno. | Revisar configuración de producción y probar que un origen no autorizado no puede leer respuestas de la API. | Configurable por entorno; validar expresamente la configuración usada en Railway. |
| RNF-SEG-07 | Las evidencias de prueba deben evitar datos personales y secretos. | Revisar capturas, logs y archivos antes de compartirlos; ocultar credenciales, tokens, Chat IDs y datos reales de clientes. | Requisito operativo para el equipo. |

### 3.2 Rendimiento

Los siguientes valores son **objetivos propuestos para un entorno de prueba**, no resultados medidos ni garantías del despliegue actual.

| ID | Requisito | Objetivo propuesto / verificación | Estado |
|---|---|---|---|
| RNF-PER-01 | La búsqueda de un producto en el POS debe responder en un tiempo adecuado para la atención de una venta. | Con datos de prueba y 20 usuarios concurrentes, medir p95 de búsqueda ≤ 2 s durante una ejecución de carga acordada. | Pendiente de prueba de carga; no se ha documentado una ejecución JMeter/k6. |
| RNF-PER-02 | La confirmación de una venta válida debe finalizar oportunamente y conservar la consistencia del stock. | Con el mismo entorno de prueba, medir p95 de confirmación ≤ 3 s y comprobar que la operación completa no deja stock o saldo parcial. | Pendiente de medición. |
| RNF-PER-03 | Las mediciones deben ser reproducibles y representativas. | Registrar commit, recursos asignados, tamaño de datos, concurrencia, duración, percentiles y errores. | Requisito para futuras pruebas de carga. |

El equipo debe revisar estos límites cuando conozca los recursos de producción y el volumen real de operación. No utilizar estos objetivos como evidencia de rendimiento hasta haber ejecutado y guardado la medición.

### 3.3 Escalabilidad

| ID | Requisito | Criterio de aceptación / verificación | Estado |
|---|---|---|---|
| RNF-ESC-01 | La separación entre frontend, API y base de datos debe permitir mantener y evolucionar cada componente sin acoplar la interfaz directamente a Oracle. | Verificar que el frontend se comunica con la API REST y que la persistencia se gestiona desde el backend. | Arquitectura separada y Docker Compose documentados. |
| RNF-ESC-02 | El sistema debe permitir aumentar recursos de los servicios ante un aumento de uso sin perder datos. | Ejecutar una prueba de concurrencia acordada y comparar latencia, tasa de errores y recursos antes/después de escalar. | Escalado horizontal y límites de capacidad no demostrados; requieren evaluación en Railway/producción. |
| RNF-ESC-03 | Las importaciones deben manejar archivos grandes de forma controlada. | Definir un tamaño y número máximo de filas permitido, probarlo y comunicar claramente el rechazo de archivos que superen el límite. | Límite operativo por definir; no afirmar soporte de cargas masivas sin prueba. |

### 3.4 Disponibilidad y recuperación

| ID | Requisito | Criterio de aceptación / verificación | Estado |
|---|---|---|---|
| RNF-DIS-01 | Los servicios deben ofrecer una forma de comprobar su estado. | Consultar el health check de FastAPI y verificar su resultado junto con la conexión a la base de datos. | Endpoint `/health` y health checks de Docker documentados. |
| RNF-DIS-02 | La disponibilidad de producción debe medirse y reportarse. | **Objetivo propuesto:** 99% mensual para el piloto, excluyendo mantenimientos planificados; registrar interrupciones y periodo de medición. | No hay SLA ni monitoreo mensual documentado; objetivo por aprobar. |
| RNF-DIS-03 | Una falla de Telegram no debe impedir las operaciones centrales de venta e inventario. | Desconectar o invalidar la integración de prueba y comprobar que POS e inventario siguen disponibles; notificar el fallo de Telegram sin reportar un envío exitoso. | Integración opcional; aislamiento ante fallas por verificar. |
| RNF-DIS-04 | Debe existir un procedimiento probado de respaldo y recuperación de Oracle. | **Objetivos propuestos:** RPO ≤ 24 h y RTO ≤ 4 h para el piloto. Hacer un respaldo y restaurarlo en un entorno aislado, registrando tiempos y resultado. | El volumen Docker conserva datos localmente, pero no equivale a un respaldo; política y restauración están pendientes. |

La disponibilidad de Railway, Oracle y Telegram depende de servicios y configuración externos. La documentación no debe presentar como garantizado un SLA que el equipo no controle.

### 3.5 Portabilidad y despliegue

| ID | Requisito | Criterio de aceptación / verificación | Estado |
|---|---|---|---|
| RNF-POR-01 | El entorno local debe poder iniciarse con Docker Compose sin instalar manualmente cada servicio de aplicación. | En una máquina con Docker y Compose, ejecutar `docker compose up --build -d` y verificar frontend, backend y Oracle. | Dockerfiles y Compose disponibles; validar en las plataformas que el equipo soporte. |
| RNF-POR-02 | La configuración debe separarse de las imágenes y del código. | Cambiar puertos y credenciales mediante variables de entorno sin modificar el código; usar valores de ejemplo solo en desarrollo. | Variables de entorno documentadas; revisar que cada variable requerida llegue al servicio correcto. |
| RNF-POR-03 | Los datos persistentes deben sobrevivir al reinicio normal de los contenedores. | Crear datos de prueba, ejecutar `docker compose down` y volver a iniciar; verificar que los datos siguen presentes. | Volumen `oracle_data` configurado; realizar la prueba y registrar evidencia. |
| RNF-POR-04 | La configuración local no debe exponer Oracle innecesariamente a la red pública. | Confirmar que el puerto de Oracle se publica solo en loopback o se mantiene en la red privada requerida. | Compose local publica Oracle en `127.0.0.1`; conservar esta restricción. |

### 3.6 Usabilidad, idioma y accesibilidad

| ID | Requisito | Criterio de aceptación / verificación | Estado |
|---|---|---|---|
| RNF-USA-01 | Los mensajes de validación y error visibles al usuario deben estar en español y explicar cómo continuar. | Probar credenciales inválidas, código inexistente, límites de crédito, abonos e importaciones inválidas. | Mensajes en español definidos en los criterios; validar los flujos en interfaz. |
| RNF-USA-02 | El POS debe ser operable con teclado y lector USB que actúe como teclado. | Buscar un producto, agregarlo al carrito y completar el flujo de prueba sin depender de un escáner por cámara. | Lector USB documentado; verificar manualmente con el dispositivo disponible. |
| RNF-USA-03 | La interfaz debe adaptarse a los tamaños de pantalla objetivo. | Revisar login, navegación, POS, inventario, fiados y catálogo en escritorio y móvil; no debe haber controles esenciales inaccesibles por desbordamiento. | Diseño responsive documentado; completar pruebas en navegadores/dispositivos acordados. |
| RNF-USA-04 | Los controles esenciales deben poder identificarse y utilizarse con teclado. | Revisar orden de foco, foco visible, etiquetas de campos y operación de modales con teclado. | Auditoría de accesibilidad pendiente. |
| RNF-USA-05 | La interfaz debe mantener legibilidad y contraste suficiente. | Revisar contraste de texto/controles y tamaño de texto con una herramienta de accesibilidad antes del cierre. | No hay auditoría WCAG documentada; objetivo de referencia: WCAG 2.1 AA. |

### 3.7 Compatibilidad e interoperabilidad

| ID | Requisito | Criterio de aceptación / verificación | Estado |
|---|---|---|---|
| RNF-COM-01 | La API debe mantener un contrato REST versionado y utilizar JSON para las operaciones que correspondan. | Verificar rutas bajo `/api/v1`, códigos HTTP y estructuras descritas en `API_CONTRACT.md`. | Contrato API existente; actualizarlo al cambiar endpoints. |
| RNF-COM-02 | La aplicación debe funcionar en navegadores modernos de escritorio y móvil definidos por el equipo. | **Alcance propuesto:** últimas dos versiones estables de Chrome, Edge y Firefox; probar Safari móvil si se declara como navegador soportado. | Matriz oficial de navegadores pendiente de acordar y probar. |
| RNF-COM-03 | La integración Telegram debe ser opcional y sus fallas deben comunicarse claramente. | Probar configuración ausente, Chat ID ausente, sandbox y envío real autorizado; diferenciar el resultado de cada escenario. | Integración documentada; confirmar comportamiento extremo a extremo por entorno. |
| RNF-COM-04 | El catálogo PWA debe distinguir entre recursos de interfaz almacenados en caché y datos que requieren conexión. | Con el dispositivo sin red, comprobar el comportamiento de la interfaz y documentar que las ofertas necesitan conexión con la API para actualizarse. | La PWA almacena recursos del frontend; no se promete operación offline del POS ni datos actualizados sin red. |

### 3.8 Integridad y persistencia de datos

| ID | Requisito | Criterio de aceptación / verificación | Estado |
|---|---|---|---|
| RNF-DAT-01 | Las ventas y recepciones deben mantener consistencia entre detalle, stock y movimientos. | Ejecutar operaciones válidas e inválidas y comprobar que una operación rechazada no produce cambios parciales. | Integridad requerida por los flujos; ampliar pruebas de transacción con Oracle real. |
| RNF-DAT-02 | La cuenta corriente debe mantener coherencia entre cargos, abonos y saldo del cliente. | Comparar saldo antes/después de venta fiada y abono; rechazar abonos superiores a la deuda y ventas superiores al crédito. | Reglas funcionales documentadas y probadas; conservar regresión. |
| RNF-DAT-03 | La selección FEFO debe basarse en fechas y stock disponibles del lote. | Preparar lotes de prueba con vencimientos relativos al día de la ejecución y verificar cuál se utiliza primero. | Reglas FEFO documentadas; usar datos dinámicos para evitar fechas seed obsoletas. |
| RNF-DAT-04 | Los datos de negocio deben conservarse al reiniciar servicios y contar con respaldo recuperable. | Verificar persistencia del volumen y ejecutar una restauración de respaldo según RNF-DIS-04. | Persistencia local configurada; respaldo y recuperación pendientes de demostrar. |

### 3.9 Mantenibilidad, pruebas y documentación

| ID | Requisito | Criterio de aceptación / verificación | Estado |
|---|---|---|---|
| RNF-MAN-01 | Los cambios deben poder verificarse mediante pruebas automatizadas y una compilación reproducible. | Ejecutar `python -m pytest`, `npm test`, `npm run lint` y `npm run build`; guardar la salida con fecha y commit. | Suites disponibles; registrar resultados actuales, incluidos fallos. |
| RNF-MAN-02 | Las reglas críticas de negocio deben permanecer en el backend y tener casos de regresión. | Revisar FEFO, validación de crédito, abonos, autorización e importación; verificar comportamiento al cambiar código. | Arquitectura por capas y suites documentadas; ampliar cobertura según defectos. |
| RNF-MAN-03 | La documentación debe reflejar la configuración real del repositorio. | Comprobar comandos, variables, rutas, puertos y capturas contra la versión desplegada/local probada. | README, backlog y plan de pruebas separados; mantenerlos al día por Sprint. |
| RNF-MAN-04 | Los fallos deben quedar registrados con suficiente contexto para reproducirlos. | Incluir caso, entorno, versión, pasos, esperado, observado y evidencia; no guardar secretos en el reporte. | Proceso propuesto para cada Sprint. |

