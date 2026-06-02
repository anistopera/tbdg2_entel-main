-- =====================================================================
-- 07 - DATOS DE PRUEBA (INSERTS DE PRUEBA)
-- Proyecto: ENTEL
-- =====================================================================
-- Objetivo: Probar que todo el modelo funciona correctamente:
--   * Catálogos cargados en 06 (modalidad, servicios, plan, tipo_recarga,
--     medio_recarga, horario, tarifario, condiciones).
--   * Triggers automáticos (creación de bolsillo, cálculo de fechas,
--     acreditación de recargas, descuento de consumos, validación de
--     préstamos y carguita feliz, contador de números amigos, etc).
--
-- ORDEN DE EJECUCIÓN: este script debe correr DESPUÉS de:
--   01-create-database.sql -> 02-create-tables.sql -> 10-procedimientos.sql
--   -> 11-triggers.sql -> 06-inserts-catalogos.sql -> 04-indexes.sql -> 05-views.sql
--
-- IMPORTANTE: NO se insertan bolsillos manualmente; el trigger
-- trg_linea_after_insert los crea automáticamente al insertar una línea.
-- =====================================================================

-- =====================================================================
-- 0. LIMPIEZA (para permitir re-ejecutar el script)
-- =====================================================================
DELETE FROM consumo;
DELETE FROM paquete_compra;
DELETE FROM compra;
DELETE FROM recarga;
DELETE FROM prestamo;
DELETE FROM factura;
DELETE FROM transferencia_credito;
DELETE FROM linea_numero_amigos;
DELETE FROM numeros_amigos;
DELETE FROM bolsillo;
DELETE FROM dispositivo;
DELETE FROM linea_movil;
DELETE FROM historial_chip;
DELETE FROM chip;
DELETE FROM contrato_servicios;
DELETE FROM contrato;
DELETE FROM condicion;
DELETE FROM persona_natural;
DELETE FROM cliente_juridico;
DELETE FROM cliente;


-- =====================================================================
-- 1. CLIENTES (CON FECHAS DE REGISTRO ANTIGUAS PARA VALIDAR ANTIGÜEDAD)
-- =====================================================================
-- Para que el cliente tenga 6+ meses de antigüedad (requerido por
-- Carguita Feliz y por algunos préstamos), fijamos fechas pasadas.
-- =====================================================================

-- 1.1 Personas naturales -----------------------------------------------
INSERT INTO cliente (id_cliente, nombres, apellido_paterno, apellido_materno,
                     correo, direccion, ciudad, fecha_registro, tipo_cliente) VALUES
('a0000001-0000-0000-0000-000000000001', 'Juan',    'Perez',   'Lopez',
 'juan.perez@mail.com',    'Av. Heroinas 123',   'Cochabamba', '2023-01-15 09:00:00', 'N'),
('a0000001-0000-0000-0000-000000000002', 'Maria',   'Gomez',   'Rojas',
 'maria.gomez@mail.com',   'Calle Sucre 456',    'La Paz',     '2023-06-20 10:30:00', 'N'),
('a0000001-0000-0000-0000-000000000003', 'Carlos',  'Mamani',  'Quispe',
 'carlos.mamani@mail.com', 'Av. Ayacucho 789',   'El Alto',    '2024-03-10 14:15:00', 'N'),
('a0000001-0000-0000-0000-000000000004', 'Lucia',   'Vargas',  'Torrico',
 'lucia.vargas@mail.com',  'Calle Bolivar 321',  'Santa Cruz', '2025-11-01 08:00:00', 'N'),
('a0000001-0000-0000-0000-000000000005', 'Pedro',   'Flores',  'Choque',
 'pedro.flores@mail.com',  'Av. America 555',    'Cochabamba', '2022-08-25 11:45:00', 'N');

INSERT INTO persona_natural (id_cliente, ci, ci_expedido, fecha_nacimiento, sexo) VALUES
('a0000001-0000-0000-0000-000000000001', '7654321',  'CB', '1990-05-10', 'M'),
('a0000001-0000-0000-0000-000000000002', '8765432',  'LP', '1988-11-22', 'F'),
('a0000001-0000-0000-0000-000000000003', '9876543',  'LP', '1995-03-08', 'M'),
('a0000001-0000-0000-0000-000000000004', '6543210',  'SC', '2000-07-15', 'F'),
('a0000001-0000-0000-0000-000000000005', '5432109',  'CB', '1985-12-30', 'M');

-- 1.2 Clientes jurídicos -----------------------------------------------
INSERT INTO cliente (id_cliente, nombres, apellido_paterno, apellido_materno,
                     correo, direccion, ciudad, fecha_registro, tipo_cliente) VALUES
('b0000002-0000-0000-0000-000000000001', 'Empresa Andes SRL', NULL, NULL,
 'contacto@andes.com.bo',   'Av. Ballivian 1500', 'La Paz',     '2022-04-12 09:00:00', 'J'),
('b0000002-0000-0000-0000-000000000002', 'Tech Bolivia SA',   NULL, NULL,
 'info@techbolivia.com',    'Av. Libertador 800', 'Cochabamba', '2024-09-01 10:00:00', 'J');

INSERT INTO cliente_juridico (id_cliente, cargo_representante, nom_empresa, nit,
                              contactos_referencia) VALUES
('b0000002-0000-0000-0000-000000000001', 'Gerente General', 'Empresa Andes SRL',
 '1023456789', '70011223'),
('b0000002-0000-0000-0000-000000000002', 'Director TI',      'Tech Bolivia SA',
 '2034567890', '70044556');


-- =====================================================================
-- 2. CHIPS (físicos / eSIM)
-- =====================================================================
INSERT INTO chip (id_chip, imsi, iccid, estado, tipo_sim, pin, puk) VALUES
('c1000000-0000-0000-0000-000000000001', '736020000000001', '8959102000000000001', 'activo', 'Nano',     '1234', '12345678'),
('c1000000-0000-0000-0000-000000000002', '736020000000002', '8959102000000000002', 'activo', 'Micro',    '2345', '23456789'),
('c1000000-0000-0000-0000-000000000003', '736020000000003', '8959102000000000003', 'activo', 'Nano',     '3456', '34567890'),
('c1000000-0000-0000-0000-000000000004', '736020000000004', '8959102000000000004', 'activo', 'eSIM',     '4567', '45678901'),
('c1000000-0000-0000-0000-000000000005', '736020000000005', '8959102000000000005', 'activo', 'Nano',     '5678', '56789012'),
('c1000000-0000-0000-0000-000000000006', '736020000000006', '8959102000000000006', 'activo', 'Estandar', '6789', '67890123'),
('c1000000-0000-0000-0000-000000000007', '736020000000007', '8959102000000000007', 'activo', 'Nano',     '7890', '78901234');


-- =====================================================================
-- 3. CONTRATOS (la fecha_expiracion la calcula el trigger)
-- =====================================================================
INSERT INTO contrato (id_contrato, id_cliente, numero_contrato,
                      fecha_suscripcion, lugar_suscripcion,
                      vigencia_contrato, documento_contrato) VALUES
('d0000003-0000-0000-0000-000000000001', 'a0000001-0000-0000-0000-000000000001',
 'CTR-2023-0001', '2023-01-15 09:30:00', 'Sucursal Cochabamba', 24, 'contrato_juan.pdf'),

('d0000003-0000-0000-0000-000000000002', 'a0000001-0000-0000-0000-000000000002',
 'CTR-2023-0002', '2023-06-20 11:00:00', 'Sucursal La Paz',     24, 'contrato_maria.pdf'),

('d0000003-0000-0000-0000-000000000003', 'a0000001-0000-0000-0000-000000000005',
 'CTR-2022-0001', '2022-08-25 12:00:00', 'Sucursal Cochabamba', 36, 'contrato_pedro.pdf'),

('d0000003-0000-0000-0000-000000000004', 'b0000002-0000-0000-0000-000000000001',
 'CTR-2022-0002', '2022-04-12 09:30:00', 'Sucursal La Paz',     48, 'contrato_andes.pdf'),

('d0000003-0000-0000-0000-000000000005', 'b0000002-0000-0000-0000-000000000002',
 'CTR-2024-0001', '2024-09-01 10:30:00', 'Sucursal Cochabamba', 36, 'contrato_tech.pdf');


-- =====================================================================
-- 4. CONTRATO_SERVICIOS (la vigencia debe ser <= a la del contrato)
-- =====================================================================
INSERT INTO contrato_servicios (id_contrato, id_servicio,
                                vigencia_servicio, fecha_alta) VALUES
('d0000003-0000-0000-0000-000000000001', 'SER-0002', 24, '2023-01-15 09:35:00'),
('d0000003-0000-0000-0000-000000000002', 'SER-0002', 24, '2023-06-20 11:05:00'),
('d0000003-0000-0000-0000-000000000003', 'SER-0002', 36, '2022-08-25 12:05:00'),
('d0000003-0000-0000-0000-000000000003', 'SER-0003', 12, '2024-01-10 09:00:00'),
('d0000003-0000-0000-0000-000000000004', 'SER-0002', 48, '2022-04-12 09:35:00'),
('d0000003-0000-0000-0000-000000000004', 'SER-0004', 36, '2022-04-12 09:40:00'),
('d0000003-0000-0000-0000-000000000005', 'SER-0002', 36, '2024-09-01 10:35:00');


-- =====================================================================
-- 5. LINEAS MOVILES
--    NOTA: el trigger trg_linea_after_insert crea el bolsillo
--    automáticamente. NO insertamos bolsillos manualmente.
-- =====================================================================
INSERT INTO linea_movil (id_linea, numero_telefono, fecha_activacion,
                         estado_linea, id_cliente, id_chip, id_plan, id_modalidad) VALUES

-- Línea 1: Juan (postpago - Plan Vibra Super)
('e0000004-0000-0000-0000-000000000001', '70011001', '2023-01-15 10:00:00', 'activa',
 'a0000001-0000-0000-0000-000000000001',
 'c1000000-0000-0000-0000-000000000001',
 'a2222222-2222-2222-2222-222222222222', 'MOD-SER-02'),

-- Línea 2: Maria (postpago - GigaPlan 145)
('e0000004-0000-0000-0000-000000000002', '70022002', '2023-06-20 11:30:00', 'activa',
 'a0000001-0000-0000-0000-000000000002',
 'c1000000-0000-0000-0000-000000000002',
 'b2222222-2222-2222-2222-222222222222', 'MOD-SER-02'),

-- Línea 3: Carlos (prepago - Tarifa Básica)
('e0000004-0000-0000-0000-000000000003', '70033003', '2024-03-10 14:30:00', 'activa',
 'a0000001-0000-0000-0000-000000000003',
 'c1000000-0000-0000-0000-000000000003',
 'f1111111-1111-1111-1111-111111111111', 'MOD-SER-01'),

-- Línea 4: Lucia (prepago - Tarifa Básica). Cliente nuevo (sin antigüedad).
('e0000004-0000-0000-0000-000000000004', '70044004', '2025-11-01 08:30:00', 'activa',
 'a0000001-0000-0000-0000-000000000004',
 'c1000000-0000-0000-0000-000000000004',
 'f1111111-1111-1111-1111-111111111111', 'MOD-SER-01'),

-- Línea 5: Pedro (postpago - GigaPlan 500) - cliente muy antiguo
('e0000004-0000-0000-0000-000000000005', '70055005', '2022-08-25 12:30:00', 'activa',
 'a0000001-0000-0000-0000-000000000005',
 'c1000000-0000-0000-0000-000000000005',
 'b5555555-5555-5555-5555-555555555555', 'MOD-SER-02'),

-- Línea 6: Empresa Andes (postpago - Plan Vibra Pro) - jurídico antiguo
('e0000004-0000-0000-0000-000000000006', '70066006', '2022-04-12 10:00:00', 'activa',
 'b0000002-0000-0000-0000-000000000001',
 'c1000000-0000-0000-0000-000000000006',
 'a4444444-4444-4444-4444-444444444444', 'MOD-SER-02'),

-- Línea 7: Tech Bolivia (postpago - GigaPlan 250)
('e0000004-0000-0000-0000-000000000007', '70077007', '2024-09-01 11:00:00', 'activa',
 'b0000002-0000-0000-0000-000000000002',
 'c1000000-0000-0000-0000-000000000007',
 'b4444444-4444-4444-4444-444444444444', 'MOD-SER-02');


-- =====================================================================
-- 6. DISPOSITIVOS
-- =====================================================================
INSERT INTO dispositivo (id_chip, imei, marca, modelo, es_compatible) VALUES
('c1000000-0000-0000-0000-000000000001', '350123456789011', 'Samsung', 'Galaxy A54',  TRUE),
('c1000000-0000-0000-0000-000000000002', '350123456789022', 'Apple',   'iPhone 14',   TRUE),
('c1000000-0000-0000-0000-000000000003', '350123456789033', 'Xiaomi',  'Redmi Note 12', TRUE),
('c1000000-0000-0000-0000-000000000004', '350123456789044', 'Apple',   'iPhone 15 Pro', TRUE),
('c1000000-0000-0000-0000-000000000005', '350123456789055', 'Samsung', 'Galaxy S23',  TRUE),
('c1000000-0000-0000-0000-000000000006', '350123456789066', 'Motorola','Moto G84',    TRUE),
('c1000000-0000-0000-0000-000000000007', '350123456789077', 'Huawei',  'Nova 11',     TRUE);


-- =====================================================================
-- 7. NUMEROS_AMIGOS (titulares del beneficio) y AMISTADES
--    El trigger valida el límite y mantiene el contador nro_amigos.
-- =====================================================================
-- Juan tiene plan Vibra Super (limite_nro_favoritos = 99)
-- Maria tiene GigaPlan 145 (limite_nro_favoritos = 10)
INSERT INTO numeros_amigos (id_amigo, estado, nro_amigos) VALUES
('e0000004-0000-0000-0000-000000000001', 'activo', 0),
('e0000004-0000-0000-0000-000000000002', 'activo', 0);

INSERT INTO linea_numero_amigos (id_amigo, id_linea_designada) VALUES
-- Juan agrega como amigos a Maria, Carlos y Pedro
('e0000004-0000-0000-0000-000000000001', 'e0000004-0000-0000-0000-000000000002'),
('e0000004-0000-0000-0000-000000000001', 'e0000004-0000-0000-0000-000000000003'),
('e0000004-0000-0000-0000-000000000001', 'e0000004-0000-0000-0000-000000000005'),
-- Maria agrega como amigo a Juan
('e0000004-0000-0000-0000-000000000002', 'e0000004-0000-0000-0000-000000000001');


-- =====================================================================
-- 8. RECARGAS
--    El trigger fn_recarga_procesar_bolsillo acredita automáticamente
--    al bolsillo respetando el porcentaje y la regla de Carguita Feliz.
-- =====================================================================

-- 8.1 Recarga estándar para Carlos (Bs 20)
INSERT INTO recarga (id_bolsillo, id_tipo_recarga, id_medio_recarga,
                     fecha_recarga, monto)
SELECT id_bolsillo, 'TR-NORMAL', 'MR-ALPAS',
       '2026-05-10 10:00:00', 20.00
FROM bolsillo
WHERE id_linea = 'e0000004-0000-0000-0000-000000000003';

-- 8.2 Recarga con Yapa (110% acreditado: 10 reales + 1 promo) para Carlos
INSERT INTO recarga (id_bolsillo, id_tipo_recarga, id_medio_recarga,
                     fecha_recarga, monto)
SELECT id_bolsillo, 'TR-YAPA', 'MR-APP',
       '2026-05-12 15:00:00', 10.00
FROM bolsillo
WHERE id_linea = 'e0000004-0000-0000-0000-000000000003';

-- 8.3 Recarga Día Entel (doble carga, 200%) para Pedro
INSERT INTO recarga (id_bolsillo, id_tipo_recarga, id_medio_recarga,
                     fecha_recarga, monto)
SELECT id_bolsillo, 'TR-DIAENT', 'MR-BILLT',
       '2026-05-15 18:00:00', 50.00
FROM bolsillo
WHERE id_linea = 'e0000004-0000-0000-0000-000000000005';

-- 8.4 Recarga estándar para Lucia (Bs 30)
INSERT INTO recarga (id_bolsillo, id_tipo_recarga, id_medio_recarga,
                     fecha_recarga, monto)
SELECT id_bolsillo, 'TR-NORMAL', 'MR-TARJ',
       '2026-05-18 09:00:00', 30.00
FROM bolsillo
WHERE id_linea = 'e0000004-0000-0000-0000-000000000004';


-- =====================================================================
-- 9. PRESTAMOS
--    El trigger valida condiciones de antigüedad / tráfico / límites,
--    calcula cantidad_pagar y acredita el bolsillo.
-- =====================================================================
-- Necesitamos asegurar que la línea tenga consumo del mes anterior
-- para cumplir el "trafico_minimo_mes_anterior" de las condiciones.
-- Para los préstamos de prueba, usamos Pedro (cliente muy antiguo, +40
-- meses) y le insertaremos consumo del mes anterior abajo. Aquí solo
-- dejamos un préstamo que NO requiera tráfico mínimo: el "5_SMS_POR_1".
-- =====================================================================

-- 9.1 Préstamo "5 SMS por Bs 1" para Carlos (Bs 1, sin requisito de tráfico)
--     Carlos tiene > 3 meses de antigüedad (registrado en marzo 2024).
INSERT INTO prestamo (id_linea, cantidad_prestada, interes,
                      tipo_prestamo, estado) VALUES
('e0000004-0000-0000-0000-000000000003', 1.00, 0.00, '5_SMS_POR_1', 'pendiente');


-- =====================================================================
-- 10. CONSUMOS (descuentan automáticamente del bolsillo)
--     Para que el préstamo de "Bs 5" de Pedro se valide, dejamos
--     consumo del mes anterior >= Bs 10.
-- =====================================================================

-- 10.1 Consumo de llamadas para Pedro en el mes ANTERIOR (mes pasado)
-- Usamos la fecha de hace 30 días para que caiga en mes anterior real.
INSERT INTO consumo (id_bolsillo, id_linea, id_tarifa, tipo_consumo,
                     cantidad_minutos, monto_cobrado,
                     fecha_hora_inicio, fecha_hora_fin)
SELECT b.id_bolsillo,
       'e0000004-0000-0000-0000-000000000005',
       'TAR-0009',
       'llamada',
       20.00,
       10.00,
       (CURRENT_DATE - INTERVAL '35 days')::TIMESTAMP + TIME '10:00:00',
       (CURRENT_DATE - INTERVAL '35 days')::TIMESTAMP + TIME '10:20:00'
FROM bolsillo b
WHERE b.id_linea = 'e0000004-0000-0000-0000-000000000005';

-- 10.2 Consumo de SMS para Maria (mes actual)
INSERT INTO consumo (id_bolsillo, id_linea, id_tarifa, tipo_consumo,
                     cantidad_sms, monto_cobrado,
                     fecha_hora_inicio)
SELECT b.id_bolsillo,
       'e0000004-0000-0000-0000-000000000002',
       'TAR-0001',
       'sms',
       5,
       1.50,
       CURRENT_TIMESTAMP - INTERVAL '2 days'
FROM bolsillo b
WHERE b.id_linea = 'e0000004-0000-0000-0000-000000000002';

-- 10.3 Consumo de datos para Juan (mes actual)
INSERT INTO consumo (id_bolsillo, id_linea, id_tarifa, tipo_consumo,
                     cantidad_megas, monto_cobrado,
                     fecha_hora_inicio)
SELECT b.id_bolsillo,
       'e0000004-0000-0000-0000-000000000001',
       'TAR-0001',
       'datos',
       150.00,
       0.00,
       CURRENT_TIMESTAMP - INTERVAL '1 day'
FROM bolsillo b
WHERE b.id_linea = 'e0000004-0000-0000-0000-000000000001';

-- 10.4 Llamada entre Carlos -> Pedro (con tarifa de prepago)
--     Asume que el bolsillo tiene saldo; el trigger descuenta.
INSERT INTO consumo (id_bolsillo, id_linea, id_linea_destino, id_tarifa,
                     tipo_consumo, cantidad_minutos, monto_cobrado,
                     fecha_hora_inicio, fecha_hora_fin)
SELECT b.id_bolsillo,
       'e0000004-0000-0000-0000-000000000003',
       'e0000004-0000-0000-0000-000000000005',
       'TAR-0001',
       'llamada',
       3.00,
       1.80,
       CURRENT_TIMESTAMP - INTERVAL '3 hours',
       CURRENT_TIMESTAMP - INTERVAL '2 hours 57 minutes'
FROM bolsillo b
WHERE b.id_linea = 'e0000004-0000-0000-0000-000000000003';


-- =====================================================================
-- 11. FACTURAS
--     El trigger trg_factura_before_insert calcula meses_retraso e
--     intereses automáticamente, y tr_pk_factura genera la PK.
--     Como factura no tiene columna "nom%", podemos darle PK manual
--     (más confiable que el generador).
-- =====================================================================

-- 11.1 Factura vigente (recién emitida) para Juan
INSERT INTO factura (id_factura, id_linea, nombre_razon_social, ci_nit,
                     detalle, monto, tipo_factura,
                     fecha_emision, fecha_limite, factura_diferida) VALUES
('FACT-0000001', 'e0000004-0000-0000-0000-000000000001',
 'Juan Perez Lopez', '7654321',
 'Plan Vibra Super - mes mayo 2026', 145.00, 'Electronica',
 CURRENT_DATE - 5, CURRENT_DATE + 25, FALSE);

-- 11.2 Factura VENCIDA para Maria (4 meses de retraso)
INSERT INTO factura (id_factura, id_linea, nombre_razon_social, ci_nit,
                     detalle, monto, tipo_factura,
                     fecha_emision, fecha_limite, factura_diferida) VALUES
('FACT-0000002', 'e0000004-0000-0000-0000-000000000002',
 'Maria Gomez Rojas', '8765432',
 'GigaPlan 145 - mes enero 2026', 145.00, 'Electronica',
 '2026-01-05', '2026-01-25', FALSE);

-- 11.3 Factura pagada (diferida = TRUE significa "Pagada" en la vista)
INSERT INTO factura (id_factura, id_linea, nombre_razon_social, ci_nit,
                     detalle, monto, tipo_factura,
                     fecha_emision, fecha_limite, factura_diferida) VALUES
('FACT-0000003', 'e0000004-0000-0000-0000-000000000005',
 'Pedro Flores Choque', '5432109',
 'GigaPlan 500 - mes abril 2026', 500.00, 'Electronica',
 '2026-04-01', '2026-04-25', TRUE);

-- 11.4 Factura jurídica para Empresa Andes (vigente)
INSERT INTO factura (id_factura, id_linea, nombre_razon_social, ci_nit,
                     detalle, monto, tipo_factura,
                     fecha_emision, fecha_limite, factura_diferida) VALUES
('FACT-0000004', 'e0000004-0000-0000-0000-000000000006',
 'Empresa Andes SRL', '1023456789',
 'Plan Vibra Pro - mes mayo 2026', 200.00, 'Electronica',
 CURRENT_DATE - 3, CURRENT_DATE + 27, FALSE);


-- =====================================================================
-- 12. COMPRAS Y PAQUETES (la compra agrupa los paquetes adquiridos)
--     El trigger paqcompra_sumar_recursos suma megas/sms/minutos al
--     bolsillo automáticamente.
-- =====================================================================

-- 12.1 Carlos compra un paquete diario de Bs 5
WITH bol AS (
    SELECT id_bolsillo FROM bolsillo
    WHERE id_linea = 'e0000004-0000-0000-0000-000000000003'
),
paq AS (
    SELECT id_paquete FROM paquete
    WHERE nombre_paquete = 'Paquete Diario 5Bs' LIMIT 1
),
nueva_compra AS (
    INSERT INTO compra (id_bolsillo, canal, total)
    SELECT id_bolsillo, 'App Mi Entel', 5.00 FROM bol
    RETURNING id_compra
)
INSERT INTO paquete_compra (id_compra, id_linea, id_paquete, fecha_inicio)
SELECT nc.id_compra,
       'e0000004-0000-0000-0000-000000000003',
       p.id_paquete,
       CURRENT_TIMESTAMP
FROM nueva_compra nc, paq p;

-- 12.2 Pedro compra el paquete mensual de Bs 90
WITH bol AS (
    SELECT id_bolsillo FROM bolsillo
    WHERE id_linea = 'e0000004-0000-0000-0000-000000000005'
),
paq AS (
    SELECT id_paquete FROM paquete
    WHERE nombre_paquete = 'Paquete Mensual 90Bs' LIMIT 1
),
nueva_compra AS (
    INSERT INTO compra (id_bolsillo, canal, total)
    SELECT id_bolsillo, 'Billetera Movil', 90.00 FROM bol
    RETURNING id_compra
)
INSERT INTO paquete_compra (id_compra, id_linea, id_paquete, fecha_inicio)
SELECT nc.id_compra,
       'e0000004-0000-0000-0000-000000000005',
       p.id_paquete,
       CURRENT_TIMESTAMP
FROM nueva_compra nc, paq p;


-- =====================================================================
-- 13. TRANSFERENCIA DE CREDITO
--     Insertamos como 'completada' para que el trigger mueva el saldo.
--     IMPORTANTE: la línea origen debe tener saldo suficiente.
--     Pedro tiene ~Bs 50 de la recarga TRC-NORMAL... NO, Pedro hizo
--     TRC-DIAENTEL con 50 (200%: 50 reg + 50 promo).
--     Transferimos Bs 10 de Pedro a Carlos.
-- =====================================================================
INSERT INTO transferencia_credito (id_bolsillo_origen, linea_origen,
                                   linea_destino, monto, tipo_operacion,
                                   estado, vigencia)
SELECT b.id_bolsillo,
       'e0000004-0000-0000-0000-000000000005',
       'e0000004-0000-0000-0000-000000000003',
       10.00, 'envio', 'completada', 30
FROM bolsillo b
WHERE b.id_linea = 'e0000004-0000-0000-0000-000000000005';


-- =====================================================================
-- 14. CAMBIO DE ESTADO DE CHIP (para probar el historial automático)
-- =====================================================================
UPDATE chip
SET estado = 'bloqueado'
WHERE id_chip = 'c1000000-0000-0000-0000-000000000004';

UPDATE chip
SET estado = 'activo'
WHERE id_chip = 'c1000000-0000-0000-0000-000000000004';


-- =====================================================================
-- 15. CONDICIONES DE USUARIO (edad, antigüedad, discapacidad, etc.)
-- =====================================================================
INSERT INTO condicion (id_cliente, nombre, tipo) VALUES
('a0000001-0000-0000-0000-000000000005', 'Adulto Mayor',          'edad'),
('a0000001-0000-0000-0000-000000000001', 'Cliente Antiguo 3+ años', 'antiguedad'),
('a0000001-0000-0000-0000-000000000004', 'Bajo consumo',           'consumo_megas');

