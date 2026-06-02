# ENTIDADES Y ATRIBUTOS

## Gestión de Clientes y Contratos

### Cliente (Tabla padre que guarda todos los datos del usuario)

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_cliente | VARCHAR(20) | PK |
| nombre | VARCHAR(100) | |
| ubicacion | VARCHAR(200) | |
| correo | VARCHAR(100) | |
| tipo_cliente | | |

---

### Persona_Natural (Tabla hija que guarda los datos de usuarios que no pertenecen a ninguna empresa)

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_cliente | VARCHAR(20) | PK — FK → Cliente |
| CI | VARCHAR(15) | |
| ci_expedido | VARCHAR(20) | |
| fecha_nacimiento | DATE | |
| sexo | VARCHAR(10) | |
| tipo_usuario | VARCHAR(20) | valores: ninguna, especial |

---

### Cliente_Juridico (Tabla hija que guarda el nombre de las empresas)

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_cliente | VARCHAR(20) | PK — FK → Cliente |
| NIT | VARCHAR(20) | |
| contactos_referencia | VARCHAR(200) | |

---

### Contrato

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_contrato | VARCHAR(20) | PK |
| id_cliente | | FK → Cliente |
| documento_contrato | VARCHAR(200) | |
| numero_contrato | VARCHAR(20) | (ENT. 53629-6) |
| fecha_suscripcion | DATE | |
| lugar_suscripcion | VARCHAR(20) | |
| vigencia (indefinida) | DATE | |
| estado_contrato | | (activo, suspendido, resuelto) |

---

### Contrato_Servicios (Tabla relación muchos a muchos)

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_contrato_servicios | VARCHAR(20) | PK |
| id_contrato | | FK → Contrato |
| id_servicio | | FK → Servicio |
| fecha_alta | DATE | |
| fecha_baja | DATE | |

---

## Líneas, Chips y Dispositivos

### Linea_Movil

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_linea | VARCHAR(20) | PK |
| numero_telefono | INTEGER | |
| fecha_activacion | DATE | |
| estado_linea | VARCHAR(20) | valores: Activa, Suspendida, Reciclada, Corte_Temporal |
| fecha_registro | DATE | |
| id_cliente | | FK → Cliente |
| id_modalidad | | FK → Modalidad Servicio |

---

### Chip (Registra todos los datos del chip)

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_chip | VARCHAR(20) | PK |
| id_dispositivo | | FK → Dispositivo |
| IMSI | INT | |
| estado | | (habilitado, deshabilitado) |
| tipo_sim | | (esim, usim, nanosim, microsim) |
| pin | INT | |
| puk | INT | |

---

### Historial Chip / Portabilidad (Registra fechas y horas de cambios de empresa)

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| chip_histórico_id | VARCHAR(20) | PK |
| timestamp_creacion_historial | | (fecha cuando se creó este registro) |
| timmestamp_actualizacion | | (no debería haber actualización, entonces es null) |
| timestamp_habilitado | | (fecha cuando un chip se activa para que pueda usarse en Entel) |
| timestamp_deshabilitado | | (fecha cuando un chip se desactiva para que se vaya a otra empresa) |

---

### Dispositivo

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_dispositivo | VARCHAR(20) | PK |
| IMEI | BIGINT | |
| marca | VARCHAR(20) | |
| modelo | VARCHAR(20) | |
| esCompatible | BOOLEAN | |

---

### Numeros_Amigos

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_amigo | VARCHAR(20) | PK |
| estado | VARCHAR(20) | |

---

### Linea_Numero_Amigos (Tabla intermedia de relación muchos a muchos)

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_amigo | | FK → Numeros_Amigos |
| id_linea | | FK → Linea_Movil |
| fecha_registro | DATE | |
| fecha_eliminacion | DATE | |

---

## Servicios y Planes

### Servicios

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_servicios | VARCHAR(20) | PK |
| nombre_servicio | VARCHAR(100) | (Línea fija, Línea móvil postpago, Internet, Transmisión de datos, Circuitos, TV satelital, Línea satelital, Voz IP, Roaming, Otros) |
| id_modalidad_servicio | | FK → Modalidad_Servicio |

---

### Modalidad_Servicio

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_modalidad | VARCHAR(20) | PK |
| nombre_modalidad | VARCHAR(50) | valores: Prepago, Postpago, Hibrida |

---

### Tipo_Plan

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_tipo_plan | VARCHAR(20) | PK |
| nombre_tipo_plan | VARCHAR(50) | (Movil Postpago Simple ilimitado, Movil postpago simple, Conectate, Internet movil, Navega sin cortes, Giga plan) |
| id_modalidad_servicio | | FK → Modalidad_Servicio |

---

### Plan

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_plan | VARCHAR(20) | PK |
| id_tipo_plan | | FK → Tipo_Plan |
| nom_plan | VARCHAR(100) | (GIGAPLAN 105, GIGAPLAN 145, GIGAPLAN 180, GIGAPLAN 250, GIGAPLAN 300, GIGAPLAN 500, SIMPLE 30, SIMPLE 50, SIMPLE 100, SIMPLE 150, SIMPLE 200, SIMPLE 250, SIMPLE 350, SIMPLE 500, SIMPLE 750, Xxsmall, Xsmall, Xxsmallplus, Small, Smallplus, Medium, Large, Xlarge, Xxlarge, Datos Inicial, Datos Básico, Datos Estándar, Datos Avanzado, Datos Premium, Datos Ultra, Datos Maestro) |
| tarifa_mensual | DECIMAL(10,2) | |
| nro_gigabytes | DECIMAL(10,2) | |
| minutos | INT | |
| limite_nro_favoritos | INT | |
| whatsapp_ilimitado | BOOLEAN | |
| datos_acumulados | BOOLEAN | |
| minutos_acumulados | BOOLEAN | |
| estado_plan | BOOLEAN | |
| limite_de_trafico | DECIMAL(10,2) | |
| costo_plan | DECIMAL(10,2) | |
| tecnologia_compatible | VARCHAR(20) | valores: 4G_LTE, 5G, Ambas |

---

## Bolsillo, Transacciones y Consumo

### Bolsillo

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_bolsillo | VARCHAR(20) | PK |
| Credito regular | DECIMAL(10, 2) | |
| Credito Promo | DECIMAL(10, 2) | |
| Fecha_actualizacion | DATE | |
| Megas | DECIMAL(10, 2) | |
| SMS | INTEGER | |
| Minutos | DECIMAL(10,2) | |
| saldo_suficiente | | |
| estado_doble_carga | BOOLEAN | |

---

### Consumo

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_consumo | VARCHAR(20) | PK |
| id_linea | | |
| id_linea_destino | | |
| tipo_consumo | | |
| cantidad | | |
| fecha_hora_inicio | DATE | |
| fecha_hora_fin | DATE | |
| fecha_creacion | DATE | |
| fecha_actualizacion | DATE | |

---

### Tarifario

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_tarifa | VARCHAR(20) | PK |
| tipo_horario | | |
| unidad_medida | | |
| monto | | |

---

### Transferencia_Credito

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_transferencia | VARCHAR(20) | PK |
| linea_origen | INTEGER | (FK -> Linea_Movil) |
| linea_destino | INTEGER | (FK -> Linea_Movil) |
| monto | INTEGER | (Check: monto >= 1 AND monto <= 30) |
| tipo_operacion | VARCHAR(10) | (Doy, Dame) |
| fecha | TIMESTAMP | |
| vigencia | DATE | |
| estado | VARCHAR(20) | |
| uso_limite | | |

---

## Recargas y Préstamos

### Tipo Recarga

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_tipo_recarga | VARCHAR(20) | PK |
| nombre_tipo | | |
| porcentaje_abonado | | |
| hora_finalizacion | | |

---

### Medio_Recarga

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_medio_recarga | VARCHAR(20) | PK |
| nombre_medio | VARCHAR(20) | |
| genera_factura | | |

---

### Recarga

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_recarga | VARCHAR(20) | PK |
| fecha_recarga | DATE | |
| fecha_vencimiento | DATE | |

---

### Recarga_Internacional

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_rescate | VARCHAR(20) | PK |
| numero_destino | INTEGER | |
| plataforma_origen | DECIMAL(10,2) | |
| pais_origen | DECIMAL(10,2) | |
| monto | INTEGER | |
| moneda_origen | VARCHAR(20) | |
| monto_convertido | DECIMAL(10,2) | |
| tipo_cambio | DECIMAL(10,2) | |
| estado | BOOLEAN | |
| limite_usos | INTEGER | |

---

### Prestamo

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_prestamo | VARCHAR(20) | PK |
| fecha_prestamo | DATE | |
| cantidad prestada | INTEGER | |
| id_linea_prestamo | VARCHAR(20) | |
| interes | DECIMAL(10,2) | |
| estado | VARCHAR(20) | valores: Pendiente, Cancelado |
| tipo_prestamo | VARCHAR(50) | |
| monto_minimo | INTEGER | |
| monto_maximo | INTEGER | |
| cantidad_pagar | INTEGER | |
| fecha_pago | DATE | |
| prestamos_solicitados | INTEGER | |
| limite_prestamo | INTEGER | |

---

## Catálogo de Paquetes

### Tipo_Paquete

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id tipo paquete | VARCHAR(20) | PK |
| nombre_tipo_paquete | | (Paquete diario, semanal, mensual, paquete nocturno, combo navegador, PAQUETEDESVELES ILIMITADO) |
| tipo | | |

---

### Paquete

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_paquete | VARCHAR(20) | PK |
| nombre paquete | | (Diario: 200MB x2bs ; 350MB +Wpp x3bs ;500MB +Wpp x4bs ;1GB + Wpp x7bs; 2.5GB +Wpp x15bs ;600MB +Wpp x3bs (RACHA); 1000MB +Wpp x4Bs(RACHA) Semanal: 2.800 MB + Wpp x20bs ; 6.000MB +Wpp x40bs Mensual: 1.000 MB x Bs.10 ; 2.200 MB X Bs.20 ;6.000 MB x Bs.50 ; 11.000 MB x Bs.80 ;15.000 MB x Bs.100) |
| detalle_paquete | | |
| precio_paquete | | |
| megas | | |
| SMS | | |
| minutos | INTEGER | |
| racha | BOOLEAN | |
| vigencia | INTEGER | (horas) |
| fecha_inicio | DATE | |
| duracion_horas | INTEGER | |
| limite_trafico | | |
| combos | | |
| excedente | DECIMAL(10,2) | |
| tecnologia_compatible | VARCHAR(20) | |
| velocidad_reducida | BOOLEAN | |
| estado | VARCHAR(20) | |
| genera_ticket_sorteo | BOOLEAN | |
---

### Plan_Contenido_App
. id_contenido (UUID)
Por qué: Se usa un UUID (Identificador Único Universal) en lugar de un simple entero (1, 2, 3...) para evitar colisiones de datos si en el futuro decides sincronizar varias bases de datos o migrar información. Además, hace que los identificadores sean impredecibles, lo cual es una buena práctica de seguridad.

2. id_plan (UUID)
Por qué: Es la Llave Foránea (FK). Su función es crear el "puente" con la tabla PLAN. Sin este atributo, no sabríamos a qué oferta comercial pertenece el beneficio de la aplicación. Al usar ON DELETE CASCADE, si borras un plan, sus beneficios de aplicaciones se borran automáticamente, manteniendo la base de datos limpia.

3. nombre_app (VARCHAR)
Por qué: Es la etiqueta descriptiva (ej. 'TikTok', 'Spotify', 'Free Fire').

Estrategia: Al ser un texto, te da flexibilidad total. Si mañana sale una red social nueva, no tienes que modificar la estructura de la tabla; simplemente insertas un nuevo registro con el nombre de la nueva app.

4. tipo_acceso (VARCHAR)
Por qué: No todas las aplicaciones se incluyen de la misma forma.

Ejemplo: Un plan puede incluir "Solo Chat" para WhatsApp, mientras que otro incluye "Llamadas y Video". Este atributo permite al sistema (o al App móvil del cliente) mostrar qué incluye exactamente el beneficio sin ambigüedades.

5. es_ilimitado (BOOLEAN)
Por qué: Es una regla de negocio crítica.

Si es TRUE, el consumo de esa app no descuenta megas de la bolsa principal (nro_gigabytes de la tabla PLAN).

Si es FALSE, significa que el plan quizás regala una "bolsa extra" (ej. 2GB para YouTube), pero una vez agotados, se detiene o empieza a consumir del plan general.

6. identificador_red (VARCHAR)
Por qué (El más técnico): Las operadoras identifican el tráfico de aplicaciones mediante IPs, dominios o SNIs (Server Name Indication).

Este campo sirve para que los ingenieros de red o el sistema de facturación sepan técnicamente qué tráfico "marcar" como gratuito. Por ejemplo, aquí podrías guardar una cadena técnica como *.facebook.com;*.fbcdn.net.
---

### Paquete_Contenido_App

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_contenido | VARCHAR(20) | PK |
| nombre_app | VARCHAR(50) | |
| tipo_acceso | VARCHAR(50) | |
| es_ilimitado | BOOLEAN | |
| funcionalidad | VARCHAR(100) | |
| restricciones | TEXT | |

---

## Facturación

### Factura

**Atributos:**

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| id_factura | VARCHAR(20) | PK |
| id_linea | | FK → linea_movil |
| nombre o razon social | VARCHAR(100) | |
| ci o nit | VARCHAR(20) | |
| detalle | VARCHAR(50) | |
| monto | INTEGER | |
| tipo_factura | VARCHAR(20) | |
| fecha_emision | DATE | |
| fecha_limite | DATE | |
| factura_diferida | BOOLEAN | |
| meses_retraso | INTEGER | |
| intereses | DECIMAL(10, 2) | |
