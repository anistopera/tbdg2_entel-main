-- =====================================================================
-- 06 - INSERTS DE CATÁLOGOS
-- Proyecto: ENTEL
-- =====================================================================
-- Este archivo carga los datos maestros (catálogos) del sistema:
--   modalidades, servicios, tipos de plan, planes, tipos de paquete,
--   paquetes, tipos de recarga, medios de recarga, horarios, tarifario
--   y condiciones de recarga/préstamo.
--
-- ORDEN DE EJECUCIÓN: este script debe correr DESPUÉS de los triggers
-- (11-triggers.sql) porque varias tablas dependen de la generación
-- automática de PK y del trigger fn_validar_condicion_recarga.
--
-- NOTA SOBRE UUIDs: PostgreSQL exige que los UUIDs usen únicamente
-- caracteres hexadecimales [0-9a-f]. Por eso los planes que antes
-- empezaban con 'v', 'g', 's', 'c', 'i', 'p' se reescribieron con
-- 'a', 'b', 'd', 'c', 'e', 'f' (todos válidos en hex), conservando
-- el patrón visual del prefijo.
-- =====================================================================


-- =====================================================================
-- 1. LIMPIEZA DE DATOS PREVIOS (evitar duplicados al re-ejecutar)
-- =====================================================================
DELETE FROM condicion_prestamo;
DELETE FROM condicion_recarga_paquete;
DELETE FROM tarifario;
DELETE FROM paquete;
DELETE FROM tipo_paquete;
DELETE FROM plan;
DELETE FROM tipo_plan;
DELETE FROM servicios;
DELETE FROM modalidad_servicio;
DELETE FROM horario;
DELETE FROM medio_recarga;
DELETE FROM tipo_recarga;


-- =====================================================================
-- 2. MODALIDAD DE SERVICIO
-- El CHECK de la tabla solo permite: 'Prepago', 'Postpago', 'Híbrido'.
-- =====================================================================
INSERT INTO modalidad_servicio (id_modalidad_servicio, nombre_modalidad) VALUES
('MOD-SER-01', 'Prepago'),
('MOD-SER-02', 'Postpago'),
('MOD-SER-03', 'Híbrido');


-- =====================================================================
-- 3. SERVICIOS (catálogo general de Entel)
-- =====================================================================
INSERT INTO servicios (id_servicio, id_modalidad_servicio, nombre_servicio, descripcion) VALUES
('SER-0001', 'MOD-SER-02', 'Provision de servicios mediante lineas Fijas',
 'Servicio de telefonia fija para comunicacion local, nacional e internacional mediante red cableada.'),
('SER-0002', 'MOD-SER-02', 'Provision de servicios mediante lineas Moviles modalidad postpago',
 'Servicio movil celular con facturacion mensual para llamadas, SMS y navegacion de datos.'),
('SER-0003', 'MOD-SER-01', 'Prestacion del servicio Acceso a Internet',
 'Servicio de acceso a internet fijo o movil para navegacion, correo electronico, streaming y servicios digitales.'),
('SER-0004', 'MOD-SER-02', 'Prestacion del servicio Portadores - Transmision de Datos',
 'Servicio de transporte y transmision de datos para empresas e instituciones mediante enlaces dedicados.'),
('SER-0005', 'MOD-SER-02', 'Prestacion del servicio Portadores - Alquiler de Circuitos',
 'Servicio de alquiler de circuitos de telecomunicacion dedicados para transmision privada de voz y datos.'),
('SER-0006', 'MOD-SER-02', 'Prestacion del servicio de Television Satelital DTH',
 'Servicio de television satelital Direct To Home (DTH) con acceso a canales nacionales e internacionales.'),
('SER-0007', 'MOD-SER-02', 'Provision de servicio mediante linea movil satelital',
 'Servicio de comunicacion movil satelital para cobertura en areas remotas sin senal terrestre.'),
('SER-0008', 'MOD-SER-02', 'Provision de servicios mediante vozip de Entel modalidad postpago',
 'Servicio de telefonia IP para llamadas de voz mediante conexion a internet bajo modalidad postpago.'),
('SER-0009', 'MOD-SER-02', 'Activacion Roaming Internacional',
 'Servicio que permite el uso de telefonia movil y datos fuera del pais mediante operadores asociados.'),
('SER-0010', 'MOD-SER-03', 'Otros',
 'Servicios complementarios, paquetes promocionales o servicios especiales ofrecidos por la operadora.');


-- =====================================================================
-- 4. TIPO DE PLAN (categorías de la oferta comercial de Entel)
-- =====================================================================
INSERT INTO tipo_plan (id_tipo_plan, id_modalidad_servicio, nombre_tipo_plan) VALUES
('TPL-VIBRA', 'MOD-SER-02', 'Planes Vibra Postpago'),
('TPL-GIGA',  'MOD-SER-02', 'Planes GigaPlan'),
('TPL-SIM-I', 'MOD-SER-02', 'Planes Simple Ilimitado'),
('TPL-SIM-C', 'MOD-SER-02', 'Planes Simple Credito Mensual'),
('TPL-CONEC', 'MOD-SER-03', 'Planes Conectate (Internet Movil)'),
('TPL-PREPA', 'MOD-SER-01', 'Planes Prepago Base');


-- =====================================================================
-- 5. PLAN (planes reales de Entel Bolivia)
-- Los UUIDs solo usan caracteres hexadecimales [0-9a-f].
-- =====================================================================
INSERT INTO plan (id_plan, id_tipo_plan, nom_plan, tarifa_mensual,
                  nro_gigabytes, minutos, limite_nro_favoritos,
                  whatsapp_ilimitado, datos_acumulados, minutos_acumulados,
                  estado_plan, limite_de_trafico, costo_plan, tecnologia_compatible) VALUES

-- Planes Vibra (prefijo visual 'a' = vibra)
('a1111111-1111-1111-1111-111111111111', 'TPL-VIBRA', 'Vibra Mini',   90.00,  13.0,  20, 10, TRUE,  FALSE, FALSE, 'vigente',  13.0,  90.00, '4G/5G'),
('a2222222-2222-2222-2222-222222222222', 'TPL-VIBRA', 'Vibra Super', 145.00, 999.0,  50, 99, TRUE,  FALSE, FALSE, 'vigente', 999.0, 145.00, '4G/5G'),
('a3333333-3333-3333-3333-333333333333', 'TPL-VIBRA', 'Vibra Ultra', 180.00,  40.0, 100, 99, TRUE,  TRUE,  TRUE,  'vigente',  40.0, 180.00, '4G/5G'),
('a4444444-4444-4444-4444-444444444444', 'TPL-VIBRA', 'Vibra Pro',   200.00,  80.0, 100, 99, TRUE,  TRUE,  TRUE,  'vigente',  80.0, 200.00, '4G/5G'),

-- Planes GigaPlan (prefijo visual 'b' = giga)
('b1111111-1111-1111-1111-111111111111', 'TPL-GIGA',  'GigaPlan 105', 105.00,  12.0,  50, 10, TRUE, TRUE,  TRUE, 'vigente',  12.0, 105.00, '4G/5G'),
('b2222222-2222-2222-2222-222222222222', 'TPL-GIGA',  'GigaPlan 145', 145.00,  17.0,  60, 10, TRUE, TRUE,  TRUE, 'vigente',  17.0, 145.00, '4G/5G'),
('b3333333-3333-3333-3333-333333333333', 'TPL-GIGA',  'GigaPlan 180', 180.00, 999.0, 100, 20, TRUE, FALSE, TRUE, 'vigente', 999.0, 180.00, '4G/5G'),
('b4444444-4444-4444-4444-444444444444', 'TPL-GIGA',  'GigaPlan 250', 250.00, 999.0, 120, 99, TRUE, FALSE, TRUE, 'vigente', 999.0, 250.00, '4G/5G'),
('b5555555-5555-5555-5555-555555555555', 'TPL-GIGA',  'GigaPlan 500', 500.00, 999.0, 300, 99, TRUE, FALSE, TRUE, 'vigente', 999.0, 500.00, '4G/5G'),

-- Planes Simple Ilimitado (prefijo visual 'd' = simple)
('d1111111-1111-1111-1111-111111111111', 'TPL-SIM-I', 'Simple 30',   30.00,  0.6,    20,  2, TRUE, FALSE, FALSE, 'vigente',  0.6,  30.00, '4G/5G'),
('d2222222-2222-2222-2222-222222222222', 'TPL-SIM-I', 'Simple 100', 100.00,  3.0,    70,  3, TRUE, FALSE, FALSE, 'vigente',  3.0, 100.00, '4G/5G'),
('d3333333-3333-3333-3333-333333333333', 'TPL-SIM-I', 'Simple 500', 500.00, 18.0,   520,  5, TRUE, FALSE, FALSE, 'vigente', 18.0, 500.00, '4G/5G'),
('d4444444-4444-4444-4444-444444444444', 'TPL-SIM-I', 'Simple 750', 750.00, 25.0,  9999, 99, TRUE, FALSE, FALSE, 'vigente', 25.0, 750.00, '4G/5G'),

-- Planes Simple Crédito (prefijo visual 'c' = credito)
('c1111111-1111-1111-1111-111111111111', 'TPL-SIM-C', 'Xxsmall',  30.00, 0.0, 0, 0, FALSE, FALSE, FALSE, 'vigente', 0.0,  30.00, '4G/5G'),
('c2222222-2222-2222-2222-222222222222', 'TPL-SIM-C', 'Medium',  250.00, 0.0, 0, 0, FALSE, FALSE, FALSE, 'vigente', 0.0, 250.00, '4G/5G'),

-- Planes Conéctate / Internet Móvil (prefijo visual 'e' = internet)
('e1111111-1111-1111-1111-111111111111', 'TPL-CONEC', 'Datos Inicial',   150.00,  25.0, 0, 0, FALSE, FALSE, FALSE, 'vigente',  25.0,  150.00, '4G/5G'),
('e2222222-2222-2222-2222-222222222222', 'TPL-CONEC', 'Datos Avanzado',  730.00, 100.0, 0, 0, FALSE, FALSE, FALSE, 'vigente', 100.0,  730.00, '4G/5G'),
('e3333333-3333-3333-3333-333333333333', 'TPL-CONEC', 'Datos Maestro', 3000.00, 440.0, 0, 0, FALSE, FALSE, FALSE, 'vigente', 440.0, 3000.00, '4G/5G'),

-- Plan Base Prepago (prefijo visual 'f' = prepago)
('f1111111-1111-1111-1111-111111111111', 'TPL-PREPA', 'Prepago Tarifa Basica', 0.00, 0.0, 0, 0, FALSE, FALSE, FALSE, 'vigente', 0.0, 0.00, '4G/5G');


-- =====================================================================
-- 6. TIPO DE PAQUETE
-- El CHECK acepta: 'diario','mensual','semanal','ilimitado',
-- 'redessociales','ldi','promocional'.
-- =====================================================================
INSERT INTO tipo_paquete (id_tipo_paquete, nombre_tipo_paquete, tipo) VALUES
('TPQ-DIAR', 'Paquetes Diarios de Internet',                'diario'),
('TPQ-SEMA', 'Paquetes Semanales',                          'semanal'),
('TPQ-MENS', 'Paquetes Mensuales de Internet',              'mensual'),
('TPQ-ILIM', 'Paquetes Ilimitados (Noches/Fines)',          'ilimitado'),
('TPQ-RRSS', 'Paquetes Redes Sociales',                     'redessociales'),
('TPQ-LDII', 'Paquetes Larga Distancia Internacional',      'ldi'),
('TPQ-PROM', 'Paquetes Promocionales (Carga Feliz)',        'promocional');


-- =====================================================================
-- 7. PAQUETE (la PK id_paquete la genera uuid_generate_v4 por defecto)
-- =====================================================================
INSERT INTO paquete (id_tipo_paquete, nombre_paquete, detalle_paquete,
                     precio_paquete, megas, sms, minutos, vigencia,
                     duracion_horas, limite_trafico, combos, excedente,
                     tecnologia_compatible, velocidad_reducida,
                     estado, genera_ticket_sorteo) VALUES

-- Paquetes Diarios
('TPQ-DIAR', 'Paquete Diario 2Bs',  'Bolsa diaria de megas de navegacion libre',
  2.00,   200.00,   0,   0, 1,  24,   200.00, 'Solo Megas',              0.0000, '4G/5G', 'no', 'disponible', FALSE),

('TPQ-DIAR', 'Paquete Diario 5Bs',  'Bolsa diaria con megas y minutos para llamadas',
  5.00,   600.00,  10,  15, 1,  24,   600.00, 'Megas + Minutos + SMS',   0.0000, '4G/5G', 'no', 'disponible', FALSE),

-- Paquetes Semanales
('TPQ-SEMA', 'Paquete Semanal 15Bs', 'Navegacion intermedia para mensajeria y redes',
 15.00,  1800.00,   0,   0, 7, 168,  1800.00, 'Solo Megas',              0.0000, '4G/5G', 'no', 'disponible', FALSE),

('TPQ-SEMA', 'Combo Semanal 30Bs',   'Paquete completo con minutos para cualquier operador',
 30.00,  3500.00,  50,  45, 7, 168,  3500.00, 'Megas + Minutos',         0.0000, '4G/5G', 'no', 'disponible', FALSE),

-- Paquetes Mensuales
('TPQ-MENS', 'Paquete Mensual 90Bs',  'Bolsa mensual de gran capacidad',
 90.00, 12000.00, 100,   0, 30, 720, 12000.00, 'Megas + SMS',             0.0000, '4G/5G', 'no', 'disponible', FALSE),

('TPQ-MENS', 'Paquete Mensual 150Bs', 'Uso intensivo de datos mensual',
150.00, 25000.00, 200, 100, 30, 720, 25000.00, 'Megas + Minutos + SMS',   0.0000, '4G/5G', 'no', 'disponible', FALSE),

-- Paquetes Ilimitados
('TPQ-ILIM', 'Paquete Trasnochador Ilimitado', 'Internet ilimitado de 00:00 a 06:00 AM',
  5.00, 999999.99,  0,   0, 1,   6, 999999.99, 'Solo Megas',              0.0000, '4G/5G', 'si', 'disponible', FALSE),

('TPQ-ILIM', 'Bolsa 2 Horas SIN LIMITE', 'Internet sin limite por dos horas continuas',
  7.00, 999999.99,  0,   0, 1,   2, 999999.99, 'Solo Megas',              0.0000, '4G/5G', 'si', 'disponible', FALSE),

-- Paquetes Redes Sociales
('TPQ-RRSS', 'Paquete TikTok + WhatsApp Diario', 'Navegacion exclusiva en apps seleccionadas',
  4.00,  1500.00,   0,   0, 1,  24,  1500.00, 'Redes Sociales',          0.0500, '4G/5G', 'no', 'disponible', FALSE),

-- Paquetes Larga Distancia Internacional
('TPQ-LDII', 'Paquete LDI America', 'Minutos para llamadas a paises vecinos',
 20.00,     0.00,   0,  15, 5, 120,     0.00, 'Solo Minutos LDI',        1.2000, 'GSM/4G', 'no', 'disponible', FALSE),

-- Paquete Promocional (genera ticket de sorteo)
('TPQ-PROM', 'Bolsa Carga Feliz Duplica', 'Promocional con derecho a sorteos',
 10.00,  1000.00,  20,  10, 2,  48,  1000.00, 'Megas + Minutos (Doble)', 0.0000, '4G/5G', 'no', 'disponible', TRUE);


-- =====================================================================
-- 8. TIPO DE RECARGA (incluye Carguita Feliz para la condición de abajo)
-- =====================================================================
INSERT INTO tipo_recarga (id_tipo_recarga, nombre_tipo_recarga,
                          porcentaje_abonado, hora_finalizacion, es_doble_carga) VALUES
('TR-NORMAL', 'Recarga Estandar',           100.00, NULL,       FALSE),
('TR-DIAENT', 'Dia Entel (Doble Carga)',    200.00, '23:59:00', TRUE),
('TR-RESCAT', 'Oferta Te Rescato',          100.00, NULL,       FALSE),
('TR-YAPA',   'Recarga con Yapa Entel',     110.00, NULL,       FALSE),
('TR-MEGRCH', 'Recarga Promo Megaracha',    100.00, '23:59:00', FALSE),
('TR-CARG',   'Carguita Feliz',             100.00, NULL,       FALSE);


-- =====================================================================
-- 9. MEDIO DE RECARGA
-- =====================================================================
INSERT INTO medio_recarga (id_medio_recarga, nombre_medio, genera_factura) VALUES
('MR-TARJ',  'Tarjeta Prepago Fisica',                FALSE),
('MR-ALPAS', 'Recarga al Paso',                       TRUE),
('MR-APP',   'App Mi Entel / Web',                    TRUE),
('MR-BANCA', 'Banca Movil / Entidades Financieras',   TRUE),
('MR-BILLT', 'Billetera Movil',                       TRUE);


-- =====================================================================
-- 10. HORARIO
-- =====================================================================
INSERT INTO horario (id_horario, nombre_horario, hora_inicio, hora_fin) VALUES
('H-NORM', 'Horario Normal',   '05:00:00', '23:59:59'),
('H-REDU', 'Horario Reducido', '00:00:00', '04:59:59'),
('H-NOCT', 'Horario Nocturno', '00:00:00', '05:59:59'),
('H-DESV', 'Horario Desveles', '22:30:00', '05:59:59');


-- =====================================================================
-- 11. TARIFARIO (precios reales Entel Bolivia Móvil)
-- =====================================================================
INSERT INTO tarifario (id_tarifa, id_plan, id_horario, monto, unidad_medida) VALUES

-- Tarifas para Plan VIBRA Mini
('TAR-0001', 'a1111111-1111-1111-1111-111111111111', 'H-NORM', 0.60, 'minuto'),
('TAR-0002', 'a1111111-1111-1111-1111-111111111111', 'H-REDU', 0.50, 'minuto'),

-- Tarifas para Plan VIBRA Super
('TAR-0003', 'a2222222-2222-2222-2222-222222222222', 'H-NORM', 0.60, 'minuto'),
('TAR-0004', 'a2222222-2222-2222-2222-222222222222', 'H-REDU', 0.50, 'minuto'),

-- Tarifas para GIGAPLAN 105 (mas caro)
('TAR-0005', 'b1111111-1111-1111-1111-111111111111', 'H-NORM', 0.70, 'minuto'),
('TAR-0006', 'b1111111-1111-1111-1111-111111111111', 'H-REDU', 0.50, 'minuto'),

-- Tarifas para GIGAPLAN 145
('TAR-0007', 'b2222222-2222-2222-2222-222222222222', 'H-NORM', 0.65, 'minuto'),
('TAR-0008', 'b2222222-2222-2222-2222-222222222222', 'H-REDU', 0.50, 'minuto'),

-- Tarifas para GIGAPLAN 500 (mas barato)
('TAR-0009', 'b5555555-5555-5555-5555-555555555555', 'H-NORM', 0.50, 'minuto'),
('TAR-0010', 'b5555555-5555-5555-5555-555555555555', 'H-REDU', 0.50, 'minuto'),

-- Tarifas para SIMPLE CREDITO Xxsmall
('TAR-0011', 'c1111111-1111-1111-1111-111111111111', 'H-NORM', 1.20, 'minuto'),
('TAR-0012', 'c1111111-1111-1111-1111-111111111111', 'H-REDU', 0.66, 'minuto'),

-- Tarifas para SIMPLE CREDITO Medium
('TAR-0013', 'c2222222-2222-2222-2222-222222222222', 'H-NORM', 0.80, 'minuto'),
('TAR-0014', 'c2222222-2222-2222-2222-222222222222', 'H-REDU', 0.66, 'minuto'),

-- Tarifa default para Plan Prepago Basico
('TAR-0015', 'f1111111-1111-1111-1111-111111111111', 'H-NORM', 1.20, 'minuto'),
('TAR-0016', 'f1111111-1111-1111-1111-111111111111', 'H-REDU', 0.80, 'minuto');


-- =====================================================================
-- 12. CONDICION_RECARGA_PAQUETE (Carguita Feliz)
-- Aplica al tipo de recarga TR-CARG creado arriba.
-- =====================================================================
INSERT INTO condicion_recarga_paquete
    (id_tipo_recarga, descripcion, montos_permitidos, antiguedad_minima_meses)
VALUES (
    'TR-CARG',
    'Carguita Feliz: montos exactos Bs 10/30/50/100 y 6 meses de antiguedad',
    ARRAY[10.00, 30.00, 50.00, 100.00]::DECIMAL(10,2)[],
    6
);


-- =====================================================================
-- 13. CONDICION_PRESTAMO
-- =====================================================================
INSERT INTO condicion_prestamo
    (monto_prestamo, tipo_prestamo, descripcion,
     antiguedad_minima_meses, trafico_minimo_mes_anterior, limite_solicitudes_mes)
VALUES
    ( 2.00, 'CREDITO',     'Prestamo Bs 2  - 3 meses antiguedad, trafico mes ant. >= Bs 5',  3,  5.00, 3),
    ( 5.00, 'CREDITO',     'Prestamo Bs 5  - 6 meses antiguedad, trafico mes ant. >= Bs 10', 6, 10.00, 3),
    (10.00, 'CREDITO',     'Prestamo Bs 10 - 6 meses antiguedad, trafico mes ant. >= Bs 20', 6, 20.00, 3),
    ( 1.00, '5_SMS_POR_1', 'Prestamo 5 SMS por Bs 1 - 3 meses antiguedad, sin trafico',      3,  0.00, 5);


-- =====================================================================
-- FIN DEL SCRIPT DE CATÁLOGOS
-- =====================================================================
