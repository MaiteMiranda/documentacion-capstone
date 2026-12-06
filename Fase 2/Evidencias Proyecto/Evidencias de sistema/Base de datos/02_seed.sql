-- DATOS DE PRUEBA INICIALES - BARRIOSTOCK

-- USUARIOS
INSERT INTO usuarios (rut, nombre, rol, password_hash) 
VALUES ('20.000.000-5', 'Karen Fernández', 'ADMIN', 'pbkdf2:sha256:100000$235b1d1f813812ac3ce4caa9264956e1$730f6ca21484d120e0bc776702b44ac7c3200357e4f4cc4c0f04f6ca0840782e');
INSERT INTO usuarios (rut, nombre, rol, password_hash) 
VALUES ('19.579.696-3', 'Maite Miranda', 'ADMIN', 'pbkdf2:sha256:100000$80b8741a43d73d0410956a8f6f79779d$b3b452e66848490727330b468afa4d4daf80b7a0f975ec4a9a2c77c0ac71f697');
INSERT INTO usuarios (rut, nombre, rol, password_hash)
VALUES ('15.000.000-9', 'Almacenero Don Tito', 'CAJERO', 'pbkdf2:sha256:100000$235b1d1f813812ac3ce4caa9264956e1$730f6ca21484d120e0bc776702b44ac7c3200357e4f4cc4c0f04f6ca0840782e');

-- CLIENTES (FIADOS)
INSERT INTO clientes (rut, nombre, telefono, telegram_chat_id, limite_credito, saldo_deuda)
VALUES ('12.345.678-5', 'Juan Pérez', '+56912345678', NULL, 50000, 12500);
INSERT INTO clientes (rut, nombre, telefono, telegram_chat_id, limite_credito, saldo_deuda)
VALUES ('15.234.567-6', 'María González', '+56987654321', NULL, 40000, 8000);
INSERT INTO clientes (rut, nombre, telefono, telegram_chat_id, limite_credito, saldo_deuda)
VALUES ('10.987.654-5', 'Pedro Soto', '+56965432109', NULL, 50000, 24500);

-- Los chat_id se registran cuando cada cliente inicia el bot y autoriza el contacto.
-- No se debe usar el teléfono como chat_id ni cargar identificadores reales en el seed.

-- PRODUCTOS
INSERT INTO productos (codigo_barras, nombre, categoria, precio_base, unidad_medida) 
VALUES ('7801234567890', 'Pan Hallulla 1Kg', 'Panadería', 1800, 'KG');
INSERT INTO productos (codigo_barras, nombre, categoria, precio_base, unidad_medida) 
VALUES ('7809876543210', 'Coca-Cola 2L', 'Bebidas', 2000, 'UNIDAD');
INSERT INTO productos (codigo_barras, nombre, categoria, precio_base, unidad_medida) 
VALUES ('7804567890123', 'Yogurt Batido Frutilla', 'Lácteos', 450, 'UNIDAD');
INSERT INTO productos (codigo_barras, nombre, categoria, precio_base, unidad_medida) 
VALUES ('7806543210987', 'Leche Entera 1L', 'Lácteos', 1190, 'UNIDAD');

-- LOTES CON FECHAS RELATIVAS PARA PRUEBAS FEFO
INSERT INTO lotes (producto_id, codigo_lote, fecha_vencimiento, cantidad_inicial, cantidad_actual, porcentaje_descuento_fefo) 
VALUES (3, 'L-OCT-01', SYSDATE + 2, 20, 15, 30); -- Yogurt vence en 2 días (30% OFF)

INSERT INTO lotes (producto_id, codigo_lote, fecha_vencimiento, cantidad_inicial, cantidad_actual, porcentaje_descuento_fefo) 
VALUES (4, 'L-OCT-02', SYSDATE + 3, 10, 8, 30); -- Leche vence en 3 días (30% OFF)

INSERT INTO lotes (producto_id, codigo_lote, fecha_vencimiento, cantidad_inicial, cantidad_actual, porcentaje_descuento_fefo) 
VALUES (2, 'L-OCT-99', SYSDATE + 90, 50, 45, 0); -- Coca-Cola vence en 3 meses (sin descuento)

COMMIT;