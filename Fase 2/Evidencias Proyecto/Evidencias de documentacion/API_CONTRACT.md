# 📄 Contrato de API REST - BarrioStock v1.0

Este documento define la interfaz de comunicación entre el **Backend (FastAPI)** y el **Frontend (React / Vite)** de BarrioStock. Las operaciones usan JSON (`Content-Type: application/json`), salvo la importación de archivos, que usa `multipart/form-data`. Las respuestas son JSON, excepto las operaciones que responden `204 No Content`.

POS, Fiados, Notificaciones, Dashboard y Administración de inventario requieren `Authorization: Bearer <access_token>`. Las rutas de inventario requieren además el rol `ADMIN`.
El token se obtiene mediante `POST /api/v1/auth/login`. El catálogo PWA y los health checks son públicos. El prefijo `/api/v1` corresponde al valor predeterminado de `API_V1_STR`.

---

## 🔍 Resumen de Endpoints

| # | Módulo | Método | Endpoint | Descripción |
|---|---|---|---|---|
| 0 | Health | `GET` | `/health`, `/api/v1/health` | Estado de la API y disponibilidad del esquema de base de datos |
| 1 | Auth | `POST` | `/api/v1/auth/login` | Valida credenciales y entrega un token bearer |
| 2 | POS | `GET` | `/api/v1/pos/productos/escaneo/{codigo_barras}` | Escanea código de barras y aplica motor FEFO |
| 3 | POS | `GET` | `/api/v1/pos/productos/frecuentes` | Obtiene productos frecuentes; admite filtro por categoría |
| 4 | POS | `GET` | `/api/v1/pos/alertas-fefo` | Lista lotes próximos a vencer y su descuento |
| 5 | POS | `POST` | `/api/v1/pos/ventas` | Registra una venta en efectivo, tarjeta o fiado |
| 6 | Fiados | `GET` | `/api/v1/fiados/clientes` | Lista clientes, saldos y límites de crédito |
| 7 | Fiados | `POST` | `/api/v1/fiados/clientes` | Crea un cliente de cuenta corriente |
| 8 | Fiados | `PATCH` | `/api/v1/fiados/clientes/{cliente_id}` | Actualiza nombre, teléfono, Chat ID y límite de crédito |
| 9 | Fiados | `DELETE` | `/api/v1/fiados/clientes/{cliente_id}` | Elimina un cliente; responde sin contenido |
| 10 | Fiados | `GET` | `/api/v1/fiados/clientes/{cliente_id}/historial` | Muestra movimientos, compras y productos frecuentes |
| 11 | Fiados | `POST` | `/api/v1/fiados/abonos` | Registra un abono a la deuda de un cliente |
| 12 | Dashboard | `GET` | `/api/v1/dashboard/resumen` | Métricas del panel principal |
| 13 | Dashboard | `GET` | `/api/v1/dashboard/historial` | Resumen de ventas, productos más vendidos y ventas recientes |
| 14 | Notificaciones | `POST` | `/api/v1/notificaciones/telegram`, `/api/v1/notificaciones/telegram/cobro` | Envía o simula un recordatorio de cobro vía Telegram |
| 15 | Catálogo | `GET` | `/api/v1/catalog/ofertas-express`, `/api/v1/pwa/ofertas-express` | Consulta pública de ofertas FEFO para la PWA |
| 16 | Inventario ADMIN | `GET` | `/api/v1/admin/inventario/productos` | Lista productos de inventario |
| 17 | Inventario ADMIN | `POST` | `/api/v1/admin/inventario/productos` | Crea un producto |
| 18 | Inventario ADMIN | `PATCH` | `/api/v1/admin/inventario/productos/{product_id}` | Actualiza los datos de un producto |
| 19 | Inventario ADMIN | `POST` | `/api/v1/admin/inventario/productos/importar` | Importa productos desde CSV UTF-8 o Excel `.xlsx` |
| 20 | Inventario ADMIN | `POST` | `/api/v1/admin/inventario/recepciones` | Crea lotes y registra entradas de stock |
| 21 | Inventario ADMIN | `GET` | `/api/v1/admin/inventario/proveedores` | Lista proveedores |
| 22 | Inventario ADMIN | `POST` | `/api/v1/admin/inventario/proveedores` | Crea un proveedor |
| 23 | Inventario ADMIN | `GET` | `/api/v1/admin/inventario/movimientos` | Lista movimientos de inventario |

---

## 📐 Especificación Detallada de Endpoints

### 0. Iniciar sesión

* **Método:** `POST`
* **URL:** `/api/v1/auth/login`
* **Autenticación:** Pública.
* **Cuerpo (`application/json`):**

```json
{
  "rut": "20.000.000-5",
  "password": "contraseña"
}
```

El RUT debe ser válido y la contraseña debe tener entre 1 y 128 caracteres.

* **Respuesta exitosa (`200 OK`):**

```json
{
  "access_token": "<token>",
  "token_type": "bearer",
  "usuario": {
    "id": 1,
    "rut": "20.000.000-5",
    "nombre": "Usuario de ejemplo",
    "rol": "ADMIN"
  }
}
```

* **Credenciales incorrectas (`401 Unauthorized`):**

```json
{
  "detail": "RUT o contraseña incorrectos."
}
```

Incluye el token en las rutas protegidas como `Authorization: Bearer <access_token>`.

### 1. Escanear Producto por Código de Barras
Obtiene la información del producto e identifica automáticamente si el lote activo requiere aplicar un descuento dinámico por proximidad de vencimiento (Algoritmo FEFO).

* **Método:** `GET`
* **URL:** `/api/v1/pos/productos/escaneo/{codigo_barras}`
* **Parámetros de Ruta:** `codigo_barras` (string, ej: `7804567890123`)
* **Respuesta Exitosa (`200 OK`):**

Las fechas y días para vencer de este ejemplo son ilustrativos; la API los calcula respecto a la fecha actual.

```json
{
  "id": 3,
  "codigo_barras": "7804567890123",
  "nombre": "Yogurt Batido Frutilla 120g",
  "categoria": "Lácteos",
  "precio_base": 450,
  "lote": {
    "id": 1,
    "codigo_lote": "L-OCT-01",
    "fecha_vencimiento": "2026-10-14",
    "dias_para_vencer": 2,
    "cantidad_disponible": 15
  },
  "fefo": {
    "aplica_descuento": true,
    "porcentaje_descuento": 30,
    "precio_final": 315,
    "mensaje_ui": "Aplica Dscto. por Vencimiento -30%"
  }
}

```

* **Respuesta de Error (`404 Not Found`):**

```json
{
  "detail": "El código de barras ingresado no existe en el catálogo."
}

```

---

### 2. Listar Productos Frecuentes

Obtiene los productos destacados ordenados por categoría para desplegar en la grilla rápida del POS.

* **Método:** `GET`
* **URL:** `/api/v1/pos/productos/frecuentes`
* **Parámetros de Consulta (Opcional):** `categoria` (string, ej: `Lácteos`)
* **Respuesta Exitosa (`200 OK`):**

```json
{
  "total": 4,
  "productos": [
    {
      "id": 1,
      "codigo_barras": "7801234567890",
      "nombre": "Pan Hallulla 1Kg",
      "categoria": "Panadería",
      "precio_base": 1800,
      "tiene_fefo_activo": false
    },
    {
      "id": 3,
      "codigo_barras": "7804567890123",
      "nombre": "Yogurt Batido Frutilla",
      "categoria": "Lácteos",
      "precio_base": 450,
      "tiene_fefo_activo": true,
      "porcentaje_fefo": 30
    }
  ]
}

```

---

### 3. Registrar Venta (Efectivo / Tarjeta / Fiado)

Procesa la transacción de compra, actualiza el stock del lote consumido y, si el tipo de pago es `FIADO`, incrementa el saldo deudor del cliente.

* **Método:** `POST`
* **URL:** `/api/v1/pos/ventas`
* **Cuerpo de la Petición (`Request Body`):**

```json
{
  "usuario_id": 1,
  "cliente_id": 1,
  "tipo_pago": "FIADO",
  "total_bruto": 3350,
  "total_descuento": 405,
  "total_neto": 2945,
  "detalles": [
    {
      "producto_id": 2,
      "lote_id": 3,
      "cantidad": 1,
      "precio_unitario": 2000,
      "descuento_aplicado": 0,
      "subtotal": 2000
    },
    {
      "producto_id": 3,
      "lote_id": 1,
      "cantidad": 3,
      "precio_unitario": 450,
      "descuento_aplicado": 405,
      "subtotal": 945
    }
  ]
}

```

* **Respuesta Exitosa (`201 Created`):**

```json
{
  "id_venta": 102,
  "fecha_transaccion": "2026-10-12T12:35:00Z",
  "estado": "PROCESADA",
  "tipo_pago": "FIADO",
  "total_neto": 2945,
  "cliente": {
    "id": 1,
    "nombre": "Juan Pérez",
    "nuevo_saldo_deuda": 15445,
    "credito_disponible": 34555
  }
}

```

* **Respuesta de Error (`400 Bad Request` - Exceso de Límite):**

```json
{
  "detail": "La compra supera el límite de crédito permitido para este cliente."
}

```

---

### 4. Listar Clientes y Estado de Fiados

Obtiene el listado completo de clientes registrados en el "Cuaderno Digital" con sus saldos de deuda y créditos disponibles.

* **Método:** `GET`
* **URL:** `/api/v1/fiados/clientes`
* **Respuesta Exitosa (`200 OK`):**

```json
{
  "resumen_general": {
    "total_clientes": 5,
    "saldo_total_pendiente": 50000,
    "credito_disponible_global": 130000
  },
  "clientes": [
    {
      "id": 1,
      "rut": "12.345.678-5",
      "nombre": "Juan Pérez",
      "telefono": "+56912345678",
      "telegram_chat_id": null,
      "limite_credito": 50000,
      "saldo_deuda": 12500,
      "estado_cuenta": "MOROSO"
    },
    {
      "id": 2,
      "rut": "15.234.567-6",
      "nombre": "María González",
      "telefono": "+56987654321",
      "telegram_chat_id": null,
      "limite_credito": 40000,
      "saldo_deuda": 8000,
      "estado_cuenta": "AL_DIA"
    }
  ]
}

```

---

### 4a. Crear, actualizar y eliminar clientes

Estas rutas requieren autenticación Bearer. El `telegram_chat_id` es opcional, debe ser numérico positivo y no se debe sustituir por el teléfono.

* **Crear:** `POST /api/v1/fiados/clientes` — responde `201 Created` con un objeto `ClienteFiadoItem`.
* **Actualizar:** `PATCH /api/v1/fiados/clientes/{cliente_id}` — requiere el cuerpo de actualización completo y responde `200 OK` con `ClienteFiadoItem`.
* **Eliminar:** `DELETE /api/v1/fiados/clientes/{cliente_id}` — responde `204 No Content`; puede rechazarse si el cliente tiene deuda o historial.

Ejemplo de cuerpo para crear:

```json
{
  "rut": "12.345.678-5",
  "nombre": "Cliente de ejemplo",
  "telefono": "+56912345678",
  "telegram_chat_id": null,
  "limite_credito": 50000
}
```

El cuerpo de actualización contiene `nombre`, `telefono`, `telegram_chat_id` y `limite_credito`; no incluye el RUT.

---

### 5. Historial de Cuenta Corriente del Cliente

Consulta el detalle histórico de compras a fiado y abonos realizados por un cliente en específico.

* **Método:** `GET`
* **URL:** `/api/v1/fiados/clientes/{cliente_id}/historial`
* **Parámetros de Ruta:** `cliente_id` (integer, ej: `1`)
* **Respuesta Exitosa (`200 OK`):**

```json
{
  "cliente_id": 1,
  "nombre": "Juan Pérez",
  "saldo_actual": 12500,
  "movimientos": [
    {
      "id": 102,
      "tipo": "CARGO_COMPRA",
      "fecha": "2026-10-12T12:35:00Z",
      "monto": 2945,
      "medio": "FIADO"
    },
    {
      "id": 45,
      "tipo": "ABONO_PAGO",
      "fecha": "2026-10-05T18:10:00Z",
      "monto": -5000,
      "medio": "EFECTIVO"
    }
  ]
}

```

---

### 6. Registrar Abono a Deuda (Pago de Fiado)

Registra un abono en dinero de un vecino, reduciendo su saldo deudor acumulado en el sistema.

* **Método:** `POST`
* **URL:** `/api/v1/fiados/abonos`
* **Cuerpo de la Petición (`Request Body`):**

```json
{
  "cliente_id": 1,
  "monto_abonado": 5000,
  "medio_pago": "EFECTIVO"
}

```

* **Respuesta Exitosa (`201 Created`):**

```json
{
  "id_abono": 46,
  "fecha_abono": "2026-10-12T11:47:00Z",
  "monto_abonado": 5000,
  "saldo_anterior": 12500,
  "nuevo_saldo_deuda": 7500,
  "mensaje": "Abono registrado exitosamente."
}

```

---

### 7. Enviar Recordatorio de Cobro por Telegram

Dispara el envío al `telegram_chat_id` privado guardado en la ficha del cliente. El teléfono no se usa como destino y no hay Chat ID global alternativo. Sin Chat ID válido la API responde `400`; sin token real el sandbox responde `SIMULADO` y no envía mensajes. El historial de envíos no se persiste.

* **Método:** `POST`
* **URLs:** `/api/v1/notificaciones/telegram` y `/api/v1/notificaciones/telegram/cobro`
* **Autenticación:** Bearer.
* **Cuerpo de la Petición (`Request Body`):**

```json
{
  "cliente_id": 1
}

```

* **Respuesta Exitosa (`200 OK`):**

```json
{
  "status": "SIMULADO",
  "proveedor": "TELEGRAM_BOT_SANDBOX",
  "chat_id_destino": "123456789",
  "mensaje_enviado": "Hola Juan Pérez, te recordamos que tu saldo pendiente en Almacén Don Tito es de $12.500. ¡Gracias por tu preferencia!",
  "fecha_envio": "2026-10-12T11:47:00Z"
}

```

---

### 8. Catálogo Público de Ofertas Express (PWA Vecinos)

Punto de acceso público para que los vecinos vean desde sus celulares los productos con rebaja por vencimiento FEFO.

* **Método:** `GET`
* **URL:** `/api/v1/catalog/ofertas-express`
* **URL alternativa:** `/api/v1/pwa/ofertas-express`
* **Autenticación:** Pública.
* **Respuesta Exitosa (`200 OK`):**

```json
{
  "almacen": "Almacén Don Tito",
  "total_ofertas": 2,
  "ofertas": [
    {
      "producto_id": 3,
      "nombre": "Yogurt Batido Frutilla 120g",
      "categoria": "Lácteos",
      "dias_para_vencer": 2,
      "precio_normal": 450,
      "precio_oferta": 315,
      "descuento_porcentaje": 30,
      "etiqueta": "⏳ Vence en 2 días"
    },
    {
      "producto_id": 4,
      "nombre": "Leche Entera 1L",
      "categoria": "Lácteos",
      "dias_para_vencer": 3,
      "precio_normal": 1190,
      "precio_oferta": 833,
      "descuento_porcentaje": 30,
      "etiqueta": "⏳ Vence en 3 días"
    }
  ]
}

```

---

### 9. Dashboard

Ambos endpoints requieren autenticación Bearer.

* `GET /api/v1/dashboard/resumen` responde `200 OK` con `ventas_del_dia`, `total_fiado`, `lotes_fefo` y `alertas`.
* `GET /api/v1/dashboard/historial` responde `200 OK` con `resumen`, `productos_mas_vendidos` y `ventas_recientes`.

---

### 10. Administración de inventario

Todas estas rutas requieren autenticación Bearer y rol `ADMIN`.

| Método y URL | Respuesta |
|---|---|
| `GET /api/v1/admin/inventario/productos` | `200 OK`, lista de productos |
| `POST /api/v1/admin/inventario/productos` | `201 Created`, producto creado |
| `PATCH /api/v1/admin/inventario/productos/{product_id}` | `200 OK`, producto actualizado; requiere el modelo completo `ProductCreate` |
| `POST /api/v1/admin/inventario/productos/importar` | `200 OK`, resultado de importación |
| `POST /api/v1/admin/inventario/recepciones` | `200 OK`, recepción y movimientos registrados |
| `GET /api/v1/admin/inventario/proveedores` | `200 OK`, lista de proveedores |
| `POST /api/v1/admin/inventario/proveedores` | `201 Created`, proveedor creado |
| `GET /api/v1/admin/inventario/movimientos` | `200 OK`, lista de movimientos |

Las operaciones JSON de productos, proveedores y recepciones usan `application/json`. Los productos aceptan `codigo_barras`, `nombre`, `categoria` y `precio_base`; `unidad_medida`, `stock_minimo` y `controla_vencimiento` tienen valores predeterminados.

#### Importar productos

La ruta de importación recibe el campo `file` como `multipart/form-data`. Acepta `.csv` codificado en UTF-8 o `.xlsx`. El archivo debe incluir las columnas `codigo_barras`, `nombre`, `categoria`, `precio_base`, `cantidad_inicial`, `codigo_lote` y `fecha_vencimiento`; también puede incluir `unidad_medida` y `stock_minimo`. La columna `fecha_vencimiento` es obligatoria, pero su celda puede quedar vacía si el producto no vence.

Respuesta (`200 OK`):

```json
{
  "creados": 1,
  "actualizados": 0,
  "errores": []
}
```

#### Registrar recepción

Ejemplo de cuerpo (`application/json`):

```json
{
  "proveedor": "Proveedor de ejemplo",
  "numero_documento": "FAC-001",
  "items": [
    {
      "codigo_barras": "7801234567890",
      "cantidad": 10,
      "codigo_lote": "LOTE-001",
      "fecha_vencimiento": "2027-12-31",
      "precio_costo": 500
    }
  ]
}
```

La respuesta contiene `proveedor`, `numero_documento` y `items`, con los movimientos creados.

---

### 11. Health checks

`GET /health` y `GET /api/v1/health` son públicos y responden `200 OK` con:

```json
{
  "status": "online",
  "system": "BarrioStock API",
  "database": "connected",
  "version": "1.0.0"
}
```

`database` puede ser `connected` o `mock_standby`, según la disponibilidad del esquema esperado.

---

## 🛠️ Estructura Genérica de Errores (HTTP 4xx / 5xx)

Los errores siguen el formato de FastAPI `{"detail": ...}`. Para errores de validación, `detail` es una cadena con el mensaje; para credenciales incorrectas y errores de negocio también contiene una cadena. Los códigos dependen de la ruta: entre otros, `400`, `401`, `403`, `404`, `415`, `422` y `502`.

```json
{
  "detail": "Descripción del error para la interfaz de usuario."
}

```
---
