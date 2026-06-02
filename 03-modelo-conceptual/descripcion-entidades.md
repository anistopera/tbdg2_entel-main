**Descripcion-Entidades**

**Usuario** (entidad padre): Entidad general que agrupa los atributos comunes de quienes contratan servicios con Entel. Sirve como superclase para aplicar herencia.

**Persona Natural** (hija de Usuario):Cliente individual. Guarda datos personales como CI, nombres, apellidos, fecha de nacimiento, etc.

**Cliente Jurídico** (hija de Usuario): Cliente empresa u organización. Guarda NIT, razón social, representante legal, rubro, etc.

**Servicio**: Catálogo de servicios que ofrece Entel: Línea fija, Línea móvil, Internet, Transmisión de datos, Circuitos, TV satelital, Línea satelital, Voz IP, Roaming, etc.

**Modalidad de Servicio**: Define el esquema de pago: Prepago, Postpago, Híbrido. El híbrido permite que un cliente postpago acceda a prepago cuando se agota su plan, sin dejar de ser postpago.

**Tipo de Plan**: Catálogo con los nombres generales de los planes (por ejemplo: Plan Familiar, Plan Joven, Plan Empresarial).

**Plan**: Detalle de cada subtipo dentro de un Tipo de Plan: incluye minutos, GB, SMS, precio, vigencia, beneficios, etc.

**Contrato**: Vincula al cliente con un servicio y un plan específico. Registra fecha de inicio, fecha de fin, estado del contrato, condiciones, etc.

**Línea Móvil**(Entidad central): representa el número telefónico asignado al cliente. Se relaciona con contrato, chip, dispositivo, bolsillo, consumos, etc.

**Chip (SIM)**: Guarda IMSI, ICCID, estado (activo/bloqueado/baja), tipo de SIM (nano, micro, eSIM), fecha de activación, etc.

**Historial Chip / Portabilidad**: Registra los movimientos del chip: cambios de empresa (portabilidad entrante o saliente), fecha y hora del cambio, empresa origen/destino, motivo.

**Dispositivo**: Información del equipo del cliente: IMEI, marca, modelo, compatibilidad (3G/4G/5G), estado. Sirve para validar compatibilidad con la red.

**Números Amigos**: Catálogo de números a los que la línea puede llamar gratis según el plan.

**Línea – Números Amigos**(tabla intermedia M:N):Resuelve la relación muchos-a-muchos entre Línea Móvil y Números Amigos. Guarda el registro de la llamada entre ambos nuemros

**Tipo de Recarga**: Clases o promociones de recarga: recarga normal, doble carga, carguita feliz, etc.

**Medio de Recarga**: Canales físicos o digitales donde se realiza la recarga: app Entel, banca móvil, puntos autorizados, cajeros, etc.

**Recarga**: Registro de cada recarga realizada: monto, fecha, línea beneficiada, tipo de recarga aplicada, medio usado./entrada de saldo al bolsillo.

**Recarga Internacional**: Registro de recargas hechas desde el exterior hacia una línea nacional. Guarda país origen, monto en moneda origen, monto convertido, remitente, etc.

**Factura**: Tabla que genera un comprobante fiscal/tributario asociado a una transacción (puede ser de una recarga, de un paquete o del pago de una factura postpago).

**Bolsillo**: Almacena y gestiona los recursos disponibles de la línea: crédito, MB, minutos, SMS, etc. Se actualiza con recargas, paquetes, consumos y transferencias.Transferencia de Crédito: Registro de solicitudes de transferencia de saldo entre líneas. El bolsillo valida si hay saldo suficiente antes de ejecutarla.

**Préstamo**: Registro de préstamos de saldo o megas solicitados por la línea móvil, con fecha, monto, estado (pendiente/pagado) y fecha de devolución.

**Consumo**: Registro de todos los consumos de la línea: llamadas, SMS, datos, uso de crédito, etc. Guarda fecha, hora, duración/cantidad, servicio usado, costo aplicado.

**Tarifario**: Tabla controladora con los precios de cada servicio según franja horaria (hora pico, hora valle, nocturna, etc.).

**Tipo de Paquete**: Catálogo de categorías de paquetes: diario, semanal, quincenal, mensual.

Paquete: Subtipos concretos dentro de cada Tipo de Paquete. Por ejemplo dentro de "Diario": 200MB x2Bs, 350MB+Wpp x3Bs, 1GB+Wpp x7Bs, paquetes RACHA, etc. Guarda contenido (MB, minutos, apps incluidas), precio, duración.

Paquete – Contenido App: Registro de las aplicaciones con navegación ilimitada incluidas en cada paquete (WhatsApp, Facebook, TikTok, etc.). Relación M:N entre Paquete y una entidad Aplicación.
