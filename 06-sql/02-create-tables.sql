
-- Extensión necesaria para uuid_generate_v4()
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ---------------------------------------------------------------------
-- Limpieza (permite re-ejecutar el script durante el desarrollo)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS condicion_prestamo CASCADE;
DROP TABLE IF EXISTS condicion_recarga_paquete CASCADE;
DROP TABLE IF EXISTS tipo_paquete_condicion CASCADE;
DROP TABLE IF EXISTS condicion             CASCADE;
DROP TABLE IF EXISTS recarga_internacional CASCADE;
DROP TABLE IF EXISTS recarga               CASCADE;
DROP TABLE IF EXISTS paquete_contenido_app CASCADE;
DROP TABLE IF EXISTS plan_contenido_app    CASCADE;
DROP TABLE IF EXISTS paquete_compra        CASCADE;
DROP TABLE IF EXISTS compra                CASCADE;
DROP TABLE IF EXISTS factura               CASCADE;
DROP TABLE IF EXISTS prestamo              CASCADE;
DROP TABLE IF EXISTS consumo               CASCADE;
DROP TABLE IF EXISTS transferencia_credito CASCADE;
DROP TABLE IF EXISTS bolsillo              CASCADE;
DROP TABLE IF EXISTS linea_numero_amigos   CASCADE;
DROP TABLE IF EXISTS numeros_amigos        CASCADE;
DROP TABLE IF EXISTS dispositivo           CASCADE;
DROP TABLE IF EXISTS linea_movil           CASCADE;
DROP TABLE IF EXISTS historial_chip        CASCADE;
DROP TABLE IF EXISTS chip                  CASCADE;
DROP TABLE IF EXISTS contrato_servicios    CASCADE;
DROP TABLE IF EXISTS contrato              CASCADE;
DROP TABLE IF EXISTS cliente_juridico      CASCADE;
DROP TABLE IF EXISTS persona_natural       CASCADE;
DROP TABLE IF EXISTS cliente               CASCADE;
DROP TABLE IF EXISTS tarifario             CASCADE;
DROP TABLE IF EXISTS horario               CASCADE;
DROP TABLE IF EXISTS medio_recarga         CASCADE;
DROP TABLE IF EXISTS tipo_recarga          CASCADE;
DROP TABLE IF EXISTS paquete               CASCADE;
DROP TABLE IF EXISTS tipo_paquete          CASCADE;
DROP TABLE IF EXISTS plan                  CASCADE;
DROP TABLE IF EXISTS tipo_plan             CASCADE;
DROP TABLE IF EXISTS servicios             CASCADE;
DROP TABLE IF EXISTS modalidad_servicio    CASCADE;

-- =====================================================================
-- TABLAS CATÁLOGO (sin dependencias)
-- =====================================================================

-- Tabla: MODALIDAD_SERVICIO
CREATE TABLE modalidad_servicio (
    id_modalidad_servicio VARCHAR(10) PRIMARY KEY,
    nombre_modalidad      VARCHAR(30) NOT NULL UNIQUE,
    CONSTRAINT chk_modalidades_validas
        CHECK (nombre_modalidad IN ('Prepago', 'Postpago', 'Híbrido'))
);

-- Tabla: SERVICIOS
CREATE TABLE servicios (
    id_servicio           VARCHAR(10) PRIMARY KEY,
    id_modalidad_servicio VARCHAR(10) NOT NULL,
    nombre_servicio       VARCHAR(150) NOT NULL,
    descripcion           TEXT,
    CONSTRAINT fk_servicios_modalidad
        FOREIGN KEY (id_modalidad_servicio)
        REFERENCES modalidad_servicio(id_modalidad_servicio)
);

-- Tabla: TIPO_PLAN
CREATE TABLE tipo_plan (
    id_tipo_plan          VARCHAR(10) PRIMARY KEY,
    id_modalidad_servicio VARCHAR(10) NOT NULL,
    nombre_tipo_plan      VARCHAR(50) NOT NULL,
    CONSTRAINT fk_tipoplan_modalidad
        FOREIGN KEY (id_modalidad_servicio)
        REFERENCES modalidad_servicio(id_modalidad_servicio)
);

-- Tabla: PLAN
CREATE TABLE plan (
    id_plan               UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    id_tipo_plan          VARCHAR(10) NOT NULL,
    nom_plan              VARCHAR(50) NOT NULL,
    tarifa_mensual        DECIMAL(10,2) NOT NULL
        CONSTRAINT chk_tarifa_positiva CHECK (tarifa_mensual >= 0),
    nro_gigabytes         DECIMAL(10,2),
    minutos               INT,
    limite_nro_favoritos  INT DEFAULT 0,
    whatsapp_ilimitado    BOOLEAN DEFAULT FALSE,
    datos_acumulados      BOOLEAN DEFAULT FALSE,
    minutos_acumulados    BOOLEAN DEFAULT FALSE,
    estado_plan           VARCHAR(20) DEFAULT 'vigente'
        CONSTRAINT chk_estado_plan CHECK (estado_plan IN ('vigente','descontinuado')),
    limite_de_trafico     DECIMAL(10,2),
    costo_plan            DECIMAL(10,2),
    tecnologia_compatible VARCHAR(20),
    CONSTRAINT fk_plan_tipoplan
        FOREIGN KEY (id_tipo_plan) REFERENCES tipo_plan(id_tipo_plan)
);

-- Tabla: TIPO_PAQUETE
CREATE TABLE tipo_paquete (
    id_tipo_paquete     VARCHAR(10) PRIMARY KEY,
    nombre_tipo_paquete VARCHAR(50) NOT NULL,
    tipo                VARCHAR(30)
        CONSTRAINT chk_tipos_paquete_validos
        CHECK (tipo IN ('diario','mensual','semanal','ilimitado',
                        'redessociales','ldi','promocional'))
);

-- Tabla: PAQUETE
CREATE TABLE paquete (
    id_paquete            UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    id_tipo_paquete       VARCHAR(10) NOT NULL,
    nombre_paquete        VARCHAR(50) NOT NULL,
    detalle_paquete       TEXT,
    precio_paquete        DECIMAL(10,2) NOT NULL
        CONSTRAINT chk_precio_paquete CHECK (precio_paquete >= 0),
    megas                 DECIMAL(10,2) DEFAULT 0,
    sms                   INT DEFAULT 0,
    minutos               INT DEFAULT 0,
    vigencia              INT,            -- días
    duracion_horas        INT,
    limite_trafico        DECIMAL(10,2),
    combos                TEXT,
    excedente             DECIMAL(10,4),
    tecnologia_compatible VARCHAR(20),
    velocidad_reducida    VARCHAR(20),
    estado                VARCHAR(20) DEFAULT 'disponible'
        CONSTRAINT chk_estado_paquete CHECK (estado IN ('disponible','no_disponible')),
    genera_ticket_sorteo  BOOLEAN DEFAULT FALSE,
    CONSTRAINT fk_paquete_tipopaquete
        FOREIGN KEY (id_tipo_paquete) REFERENCES tipo_paquete(id_tipo_paquete)
);

-- Tabla: TIPO_RECARGA
CREATE TABLE tipo_recarga (
    id_tipo_recarga      VARCHAR(10) PRIMARY KEY,
    nombre_tipo_recarga  VARCHAR(50) NOT NULL,
    porcentaje_abonado   DECIMAL(5,2) DEFAULT 100.00,
    hora_finalizacion    TIME,
    es_doble_carga       BOOLEAN DEFAULT FALSE
);

-- Tabla: MEDIO_RECARGA
CREATE TABLE medio_recarga (
    id_medio_recarga     VARCHAR(10) PRIMARY KEY,
    nombre_medio         VARCHAR(50) NOT NULL,
    genera_factura       BOOLEAN DEFAULT FALSE
);

-- Tabla: HORARIO
CREATE TABLE horario (
    id_horario     VARCHAR(10) PRIMARY KEY,
    nombre_horario VARCHAR(50),
    hora_inicio    TIME,
    hora_fin       TIME
);

-- Tabla: TARIFARIO
-- (no tiene columna de "nombre", por eso su PK se asigna manualmente
--  en el script de inserts, no por trigger)
CREATE TABLE tarifario (
    id_tarifa     VARCHAR(10) PRIMARY KEY,
    id_plan       UUID,
    id_horario    VARCHAR(10),
    monto         DECIMAL(10,4),
    unidad_medida VARCHAR(20),
    CONSTRAINT fk_tarifario_plan
        FOREIGN KEY (id_plan) REFERENCES plan(id_plan),
    CONSTRAINT fk_tarifario_horario
        FOREIGN KEY (id_horario) REFERENCES horario(id_horario)
);

-- =====================================================================
-- TABLAS PRINCIPALES (con dependencias)
-- =====================================================================

-- Tabla: CLIENTE (padre - superclase)
CREATE TABLE cliente (
    id_cliente       UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nombres          VARCHAR(30) NOT NULL,
    apellido_paterno VARCHAR(30),
    apellido_materno VARCHAR(30),
    correo           VARCHAR(100),
    direccion        VARCHAR(200),
    ciudad           VARCHAR(50),
    fecha_registro   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    tipo_cliente     CHAR(1) NOT NULL CHECK (tipo_cliente IN ('N','J')),
    CONSTRAINT uq_cliente_correo UNIQUE (correo)
);

-- Tabla: PERSONA_NATURAL (subclase de Cliente)
CREATE TABLE persona_natural (
    id_cliente       UUID PRIMARY KEY,
    ci               VARCHAR(15) NOT NULL UNIQUE,
    ci_expedido      VARCHAR(10) NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    sexo             CHAR(1) NOT NULL CHECK (sexo IN ('M','F')),
    CONSTRAINT fk_pnatural_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente(id_cliente) ON DELETE CASCADE
);

-- Tabla: CLIENTE_JURIDICO (subclase de Cliente)
CREATE TABLE cliente_juridico (
    id_cliente           UUID PRIMARY KEY,
    cargo_representante  VARCHAR(50),
    nom_empresa          VARCHAR(150) NOT NULL,
    nit                  VARCHAR(20) NOT NULL UNIQUE,
    contactos_referencia VARCHAR(50),
    CONSTRAINT fk_cjuridico_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente(id_cliente) ON DELETE CASCADE
);

-- Tabla: CONTRATO
CREATE TABLE contrato (
    id_contrato        UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    id_cliente         UUID NOT NULL,
    numero_contrato    VARCHAR(30) UNIQUE NOT NULL,
    fecha_suscripcion  TIMESTAMP NOT NULL,
    lugar_suscripcion  VARCHAR(100),
    vigencia_contrato  INT NOT NULL CHECK (vigencia_contrato > 0),
    fecha_expiracion   DATE,
    estado_contrato    VARCHAR(20) DEFAULT 'vigente'
        CHECK (estado_contrato IN ('vigente','vencido','cancelado')),
    documento_contrato VARCHAR(255),
    CONSTRAINT fk_contrato_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente(id_cliente)
);

-- Tabla: CONTRATO_SERVICIOS (intermedia N:M)
CREATE TABLE contrato_servicios (
    id_contrato_servicio UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    id_contrato          UUID NOT NULL,
    id_servicio          VARCHAR(10) NOT NULL,
    vigencia_servicio    INT NOT NULL CHECK (vigencia_servicio > 0),
    fecha_alta           TIMESTAMP NOT NULL,
    fecha_expiracion     DATE,
    fecha_baja           TIMESTAMP,
    estado_servicio      VARCHAR(20) DEFAULT 'activo'
        CHECK (estado_servicio IN ('activo','vencido','cancelado')),
    CONSTRAINT fk_cservicio_contrato FOREIGN KEY (id_contrato)
        REFERENCES contrato(id_contrato),
    CONSTRAINT fk_cservicio_servicio FOREIGN KEY (id_servicio)
        REFERENCES servicios(id_servicio)
);

-- Tabla: CHIP
CREATE TABLE chip (
    id_chip   UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    imsi      VARCHAR(15) UNIQUE NOT NULL,
    iccid     VARCHAR(20) UNIQUE NOT NULL,
    estado    VARCHAR(20) DEFAULT 'activo'
        CHECK (estado IN ('activo','bloqueado','de_baja')),
    tipo_sim  VARCHAR(20) NOT NULL
        CHECK (tipo_sim IN ('Nano','Micro','Estandar','eSIM')),
    pin       CHAR(4),
    puk       CHAR(8)
);

-- Tabla: HISTORIAL_CHIP
CREATE TABLE historial_chip (
    chip_historico_id            UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    id_chip                      UUID NOT NULL,
    motivo_cambio                VARCHAR(100),
    timestamp_creacion_historial TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    timestamp_actualizacion      TIMESTAMP,
    timestamp_habilitado         TIMESTAMP,
    timestamp_deshabilitado      TIMESTAMP,
    CONSTRAINT fk_historial_chip FOREIGN KEY (id_chip)
        REFERENCES chip(id_chip)
);

-- Tabla: LINEA_MOVIL
CREATE TABLE linea_movil (
    id_linea         UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    numero_telefono  VARCHAR(15) UNIQUE NOT NULL,
    fecha_activacion TIMESTAMP NOT NULL,
    estado_linea     VARCHAR(20) DEFAULT 'activa'
        CHECK (estado_linea IN ('activa','suspendida','cancelada')),
    id_cliente       UUID NOT NULL,
    id_chip          UUID NOT NULL UNIQUE,
    id_plan          UUID NOT NULL,
    id_modalidad     VARCHAR(10) NOT NULL,
    CONSTRAINT fk_linea_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente(id_cliente),
    CONSTRAINT fk_linea_chip FOREIGN KEY (id_chip)
        REFERENCES chip(id_chip),
    CONSTRAINT fk_linea_plan FOREIGN KEY (id_plan)
        REFERENCES plan(id_plan),
    CONSTRAINT fk_linea_modalidad FOREIGN KEY (id_modalidad)
        REFERENCES modalidad_servicio(id_modalidad_servicio)
);

-- Tabla: DISPOSITIVO
CREATE TABLE dispositivo (
    id_dispositivo UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    id_chip        UUID NOT NULL,
    imei           VARCHAR(20) UNIQUE NOT NULL,
    marca          VARCHAR(50) NOT NULL,
    modelo         VARCHAR(50) NOT NULL,
    es_compatible  BOOLEAN DEFAULT TRUE,
    CONSTRAINT fk_dispositivo_chip FOREIGN KEY (id_chip)
        REFERENCES chip(id_chip)
);

-- Tabla: NUMEROS_AMIGOS (titulares del beneficio)
CREATE TABLE numeros_amigos (
    id_amigo   UUID PRIMARY KEY,
    estado     VARCHAR(20) DEFAULT 'activo'
        CHECK (estado IN ('activo','suspendido')),
    nro_amigos INT DEFAULT 0,
    CONSTRAINT fk_amigo_linea FOREIGN KEY (id_amigo)
        REFERENCES linea_movil(id_linea)
);

-- Tabla: LINEA_NUMERO_AMIGOS (intermedia)
CREATE TABLE linea_numero_amigos (
    id_amigo           UUID NOT NULL,
    id_linea_designada UUID NOT NULL,
    fecha_registro     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_eliminacion  TIMESTAMP,
    PRIMARY KEY (id_amigo, id_linea_designada),
    CONSTRAINT fk_lna_amigo FOREIGN KEY (id_amigo)
        REFERENCES numeros_amigos(id_amigo),
    CONSTRAINT fk_lna_linea FOREIGN KEY (id_linea_designada)
        REFERENCES linea_movil(id_linea),
    CONSTRAINT chk_no_autoamistad CHECK (id_amigo != id_linea_designada)
);

-- Tabla: BOLSILLO
CREATE TABLE bolsillo (
    id_bolsillo         UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    id_linea            UUID NOT NULL UNIQUE,
    credito_regular     DECIMAL(10,2) DEFAULT 0.00,
    credito_promo       DECIMAL(10,2) DEFAULT 0.00,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    megas               DECIMAL(10,2) DEFAULT 0.00,
    sms                 INT DEFAULT 0,
    minutos             INT DEFAULT 0,
    saldo_suficiente    BOOLEAN DEFAULT TRUE,
    estado_doble_carga  VARCHAR(20) DEFAULT 'no_disponible'
        CHECK (estado_doble_carga IN ('disponible','activo','no_disponible')),
    usar_credito        BOOLEAN DEFAULT TRUE,
    CONSTRAINT fk_bolsillo_linea FOREIGN KEY (id_linea)  
        REFERENCES linea_movil(id_linea)
);

-- Tabla: TRANSFERENCIA_CREDITO
CREATE TABLE transferencia_credito (
    id_transferencia   UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    id_bolsillo_origen UUID NOT NULL,
    linea_origen       UUID NOT NULL,
    linea_destino      UUID NOT NULL,
    monto              DECIMAL(10,2) NOT NULL CHECK (monto > 0),
    tipo_operacion     VARCHAR(20) CHECK (tipo_operacion IN ('envio','solicitud')),
    fecha              TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    vigencia           INT,
    estado             VARCHAR(20) DEFAULT 'pendiente'
        CHECK (estado IN ('pendiente','completada','cancelada')),
    uso_limite         INT,
    CONSTRAINT fk_transf_bolsillo FOREIGN KEY (id_bolsillo_origen)
        REFERENCES bolsillo(id_bolsillo),
    CONSTRAINT fk_transf_origen FOREIGN KEY (linea_origen)
        REFERENCES linea_movil(id_linea),
    CONSTRAINT fk_transf_destino FOREIGN KEY (linea_destino)
        REFERENCES linea_movil(id_linea)
);

-- Tabla: CONSUMO
CREATE TABLE consumo (
    id_consumo          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    id_bolsillo         UUID NOT NULL,
    id_linea            UUID NOT NULL,
    id_linea_destino    UUID,
    id_tarifa           VARCHAR(10) NOT NULL,
    tipo_consumo        VARCHAR(20) NOT NULL
        CHECK (tipo_consumo IN ('llamada','sms','datos')),
    cantidad_minutos    DECIMAL(10,2) DEFAULT 0,
    cantidad_sms        INT DEFAULT 0,
    cantidad_megas      DECIMAL(10,2) DEFAULT 0,
    monto_cobrado       DECIMAL(10,2) DEFAULT 0,
    fecha_hora_inicio   TIMESTAMP NOT NULL,
    fecha_hora_fin      TIMESTAMP,
    fecha_creacion      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP,
    CONSTRAINT fk_consumo_bolsillo FOREIGN KEY (id_bolsillo)
        REFERENCES bolsillo(id_bolsillo),
    CONSTRAINT fk_consumo_linea FOREIGN KEY (id_linea)
        REFERENCES linea_movil(id_linea),
    CONSTRAINT fk_consumo_linea_destino FOREIGN KEY (id_linea_destino)
        REFERENCES linea_movil(id_linea),
    CONSTRAINT fk_consumo_tarifa FOREIGN KEY (id_tarifa)
        REFERENCES tarifario(id_tarifa)
);

-- Tabla: FACTURA
CREATE TABLE factura (
    id_factura          VARCHAR(15) PRIMARY KEY,
    id_linea            UUID NOT NULL,
    nombre_razon_social VARCHAR(150) NOT NULL,
    ci_nit              VARCHAR(20) NOT NULL,
    detalle             TEXT,
    monto               DECIMAL(10,2) NOT NULL CHECK (monto >= 0),
    tipo_factura        VARCHAR(20) CHECK (tipo_factura IN ('Electronica','Manual')),
    fecha_emision       DATE NOT NULL,
    fecha_limite        DATE NOT NULL,
    factura_diferida    BOOLEAN DEFAULT FALSE,
    meses_retraso       INT DEFAULT 0,
    intereses           DECIMAL(10,2) DEFAULT 0.00,
    CONSTRAINT fk_factura_linea FOREIGN KEY (id_linea)
        REFERENCES linea_movil(id_linea)
);

-- Tabla: PRESTAMO
CREATE TABLE prestamo (
    id_prestamo           UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    id_linea              UUID NOT NULL,
    fecha_prestamo        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    cantidad_prestada     DECIMAL(10,2) NOT NULL CHECK (cantidad_prestada > 0),
    interes               DECIMAL(5,2) DEFAULT 0.00,
    estado                VARCHAR(20) DEFAULT 'pendiente'
        CHECK (estado IN ('pendiente','pagado','vencido')),
    tipo_prestamo         VARCHAR(30),
    monto_minimo          DECIMAL(10,2),
    monto_maximo          DECIMAL(10,2),
    cantidad_pagar        DECIMAL(10,2),
    fecha_pago            TIMESTAMP,
    prestamos_solicitados INT DEFAULT 0,
    limite_prestamo       INT,
    CONSTRAINT fk_prestamo_linea FOREIGN KEY (id_linea)
        REFERENCES linea_movil(id_linea)
);

-- Tabla: COMPRA
CREATE TABLE compra (
    id_compra    UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    id_bolsillo  UUID NOT NULL,
    fecha_compra TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    canal        VARCHAR(50),
    total        DECIMAL(10,2) NOT NULL CHECK (total >= 0),
    CONSTRAINT fk_compra_bolsillo FOREIGN KEY (id_bolsillo)
        REFERENCES bolsillo(id_bolsillo)
);

-- Tabla: PAQUETE_COMPRA
CREATE TABLE paquete_compra (
    id_paquete_compra UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    id_compra         UUID NOT NULL,
    id_linea          UUID NOT NULL,
    id_paquete        UUID NOT NULL,
    fecha_inicio      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    duracion_horas    INT,
    fecha_vencimiento TIMESTAMP,
    estado            VARCHAR(20) DEFAULT 'activo'
        CHECK (estado IN ('activo','vencido','cancelado')),
    CONSTRAINT fk_paqcompra_compra FOREIGN KEY (id_compra)
        REFERENCES compra(id_compra),
    CONSTRAINT fk_paqcompra_linea FOREIGN KEY (id_linea)
        REFERENCES linea_movil(id_linea),
    CONSTRAINT fk_paqcompra_paquete FOREIGN KEY (id_paquete)
        REFERENCES paquete(id_paquete)
);

-- Tabla: PLAN_CONTENIDO_APP
CREATE TABLE plan_contenido_app (
    id_contenido      UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    id_plan           UUID NOT NULL,
    nombre_app        VARCHAR(50) NOT NULL,
    tipo_acceso       VARCHAR(30),  -- 'Full', 'Solo chat', 'Navegación', 'Llamadas'
    es_ilimitado      BOOLEAN DEFAULT FALSE,
    identificador_red VARCHAR(100),
    CONSTRAINT fk_contenido_plan FOREIGN KEY (id_plan)
        REFERENCES plan(id_plan) ON DELETE CASCADE
);

-- Tabla: PAQUETE_CONTENIDO_APP
CREATE TABLE paquete_contenido_app (
    id_contenido      UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    id_paquete        UUID NOT NULL,
    nombre_app        VARCHAR(50) NOT NULL,
    tipo_acceso       VARCHAR(30),
    es_ilimitado      BOOLEAN DEFAULT FALSE,
    identificador_red VARCHAR(100),
    CONSTRAINT fk_contenido_paquete FOREIGN KEY (id_paquete)
        REFERENCES paquete(id_paquete)
);

-- Tabla: RECARGA
CREATE TABLE recarga (
    id_recarga        UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    id_bolsillo       UUID NOT NULL,
    id_tipo_recarga   VARCHAR(10) NOT NULL,
    id_medio_recarga  VARCHAR(10) NOT NULL,
    fecha_recarga     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_vencimiento TIMESTAMP,
    monto             DECIMAL(10,2) NOT NULL CHECK (monto > 0),
    CONSTRAINT fk_recarga_bolsillo FOREIGN KEY (id_bolsillo)
        REFERENCES bolsillo(id_bolsillo),
    CONSTRAINT fk_recarga_tiporecarga FOREIGN KEY (id_tipo_recarga)
        REFERENCES tipo_recarga(id_tipo_recarga),
    CONSTRAINT fk_recarga_medio FOREIGN KEY (id_medio_recarga)
        REFERENCES medio_recarga(id_medio_recarga)
);

-- Tabla: RECARGA_INTERNACIONAL
CREATE TABLE recarga_internacional (
    id_rescate        UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    id_medio_recarga  VARCHAR(10) NOT NULL,
    numero_destino    VARCHAR(15) NOT NULL,
    plataforma_origen VARCHAR(50),
    pais_origen       VARCHAR(50),
    monto             DECIMAL(10,2) NOT NULL CHECK (monto > 0),
    moneda_origen     CHAR(3),
    monto_convertido  DECIMAL(10,2),
    tipo_cambio       DECIMAL(10,4),
    estado            VARCHAR(20) DEFAULT 'pendiente'
        CHECK (estado IN ('pendiente','procesado','rechazado')),
    limite_usos       INT,
    CONSTRAINT fk_recargaint_medio FOREIGN KEY (id_medio_recarga)
        REFERENCES medio_recarga(id_medio_recarga)
);

-- Tabla: CONDICION_USUARIOS
CREATE TABLE condicion (
    id_condicion UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    id_cliente   UUID NOT NULL,
    nombre       VARCHAR(50) NOT NULL,
    tipo         VARCHAR(30)
        CHECK (tipo IN ('edad','antiguedad','consumo_megas','discapacidad')),
    CONSTRAINT fk_condicion_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente(id_cliente)
);

-- Tabla: TIPO_PAQUETE_CONDICION_INTERMEDIA
CREATE TABLE tipo_paquete_condicion (
    id_tipo_paquete VARCHAR(10) NOT NULL,
    id_condicion    UUID NOT NULL,
    id_paquete      UUID NOT NULL,
    PRIMARY KEY (id_tipo_paquete, id_condicion, id_paquete),
    CONSTRAINT fk_tpc_tipopaquete FOREIGN KEY (id_tipo_paquete)
        REFERENCES tipo_paquete(id_tipo_paquete),
    CONSTRAINT fk_tpc_condicion FOREIGN KEY (id_condicion)
        REFERENCES condicion(id_condicion),
    CONSTRAINT fk_tpc_paquete FOREIGN KEY (id_paquete)
        REFERENCES paquete(id_paquete)
);

--tabla condiciones de recarga o paquete
CREATE TABLE condicion_recarga_paquete (
    id_condicion_rp          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    id_tipo_recarga          VARCHAR(10),
    id_paquete               UUID,
    descripcion              VARCHAR(150),
    montos_permitidos        DECIMAL(10,2)[],
    antiguedad_minima_meses  INT DEFAULT 0,
    activa                   BOOLEAN DEFAULT TRUE,
    fecha_creacion           TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_crp_tiporecarga FOREIGN KEY (id_tipo_recarga)
        REFERENCES tipo_recarga(id_tipo_recarga),
    CONSTRAINT fk_crp_paquete FOREIGN KEY (id_paquete)
        REFERENCES paquete(id_paquete),
    CONSTRAINT chk_crp_target CHECK (
        id_tipo_recarga IS NOT NULL OR id_paquete IS NOT NULL
    )
);


--TABLA CONDICIONES DE PRÉSTAMO
CREATE TABLE condicion_prestamo (
    id_condicion_prestamo        UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    monto_prestamo               DECIMAL(10,2),
    tipo_prestamo                VARCHAR(30) DEFAULT 'CREDITO',
    descripcion                  VARCHAR(150),
    antiguedad_minima_meses      INT DEFAULT 0,
    trafico_minimo_mes_anterior  DECIMAL(10,2) DEFAULT 0,
    limite_solicitudes_mes       INT DEFAULT 3,
    activa                       BOOLEAN DEFAULT TRUE,
    fecha_creacion               TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_cp_target CHECK (
        monto_prestamo IS NOT NULL OR tipo_prestamo IS NOT NULL
    )
);
-- =====================================================================
-- FIN DEL SCRIPT DE TABLAS
-- =====================================================================

-- Rol de la aplicación (no de PostgreSQL) Roles del negocio (ADMIN, CLIENTE...)
CREATE TABLE rol_app (
    id_rol      SERIAL PRIMARY KEY,
    nombre_rol  VARCHAR(50) NOT NULL UNIQUE,
    descripcion TEXT
);

-- Usuario del sistema (quien se loguea en la app web/móvil)
CREATE TABLE usuario_sistema (
    id_usuario  UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    id_cliente  UUID REFERENCES cliente(id_cliente),
    username    VARCHAR(100) NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,     -- NUNCA guardar en claro
    id_rol      INT REFERENCES rol_app(id_rol),
    activo      BOOLEAN DEFAULT TRUE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Datos de ejemplo
INSERT INTO rol_app (nombre_rol, descripcion) VALUES
('ADMIN',           'Acceso total al sistema'),
('AGENTE_VENTAS',   'Gestión de clientes y contratos'),
('TECNICO_SOPORTE', 'Consulta de líneas y consumos'),
('CLIENTE',         'Solo ve sus propios datos');

