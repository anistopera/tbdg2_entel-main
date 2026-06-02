# DESCRIPCIÓN DE RELACIONES

**Relación "tiene" (Cliente - Linea Movil)**

Cliente PRIMARY KEY id_cliente(1, n) tiene(N:1) Linea Movil PRIMARY KEY id_linea(1, 1)

**Relación "tiene" (Cliente - Contrato)**

Cliente PRIMARY KEY id_cliente(1, n) tiene(N:1) Contrato PRIMARY KEY id_contrato(1, 1)

**Relación "adquiere" (Contrato - Servicios)**

Contrato PRIMARY KEY id_contrato(1, n) adquiere(N:1) Servicios PRIMARY KEY id_serivicios(1, 1)

**Relación "tiene" (Servicios - Modalidad_Servicio)**

Servicios PRIMARY KEY(1, 1) tiene(1:N) Modalidad_Servicio PRIMARY KEY id_modalidad(1, n)

**Relación "tiene" (Modalidad_Servicio - Tipo_Plan)**

Modalidad_Servicio PRIMARY KEY id_modalidad(1, n) tiene(N:1) Tipo_Plan PRIMARY KEY id_tipo_plan(1, 1)

**Relación "tiene" (Tipo_Plan - Plan)**

Tipo_Plan PRIMARY KEY id_tipo_plan(1, n) tiene(N:1) Plan PRIMARY KEY id_plan(1, 1)

**Relación "genera" (Linea Movil - Factura)**

Linea Movil PRIMARY KEY id_linea(1, n) tiene(N:1) Factura PRIMARY KEY id_factura(1, 1)

**Relación "tiene" (Linea Movil - Chip)**

Linea Movil PRIMARY KEY id_linea (1, 1) tiene(1:1) Chip PRIMARY KEY id_chip(0, 1)

**Relación "asociado" (Chip - Dispositivo)**

Chip PRIMARY KEY id_chip(1, 1) asociado(1:N) Dispositivo PRIMARY KEY id_dispositivo(1, n)

**Relación "genera" (Chip - Historial chip)**

Chip PRIMARY KEY id_chip(1, n) genera(N:1) Historial chip PRIMARY KEY chip_historico_id(1, 1)

**Relación "registra" (Linea Movil - numero_amigo)**

Linea Movil PRIMARY KEY id_linea(1, n) registra(N:N) numero_amigo PRIMARY KEY id_amigo(1, n)

**Relación "tiene" (Linea Movil - Modalidad_Servicio)**

Linea Movil PRIMARY KEY id_linea (1, 1) tiene(1:n) Modalidad_Servicio PRIMARY KEY id_modalidad(1, n)

**Relación "tiene" (Linea Movil - Bolsillo)**

Linea Movil PRIMARY KEY id_linea(1, 1) tiene(1:1) Bolsillo PRIMARY KEY id_bolsillo(1, 1)

**Relación "verifica" (Bolsillo - Transferencia_Credito)**
Bolsillo PRIMARY KEY id_bolsillo(0, 1) verifica(1:N) Transferencia_Credito PRIMARY KEY id_transferencia(1, n)

**Relación "hace" (Bolsillo - Tipo Recarga)**

Bolsillo PRIMARY KEY id_bolsillo(1, 1) hace(1:N) Tipo Recarga PRIMARY KEY id_tipo_recarga(1, n)

**Relación "tiene" (Tipo Recarga - Recarga)**

Tipo Recarga PRIMARY KEY id_tipo_recarga(1, n) tiene(N:1) Recarga PRIMARY KEY id_recarga(1, 1)

**Relación "usa" (Recarga - Medio Recarga)**

Recarga PRIMARY KEY id_recarga(n, 1) usa(N:1) Medio Recarga PRIMARY KEY id_medio_recarga(1, 1)

**Relación "usa" (Medio Recarga - Recarga Internacional)**

Medio Recarga PRIMARY KEY id_medio_recarga(0, 1) usa(1:1) Recarga Internacional PRIMARY KEY id_rescate(1, 1)

**Relación "solicita" (Bolsillo - Prestamo)**

Bolsillo PRIMARY KEY id_bolsillo(0, 1) solicita(1:N) Prestamo PRIMARY KEY id_prestamo(1, n)

**Relación "genera" (Bolsillo - Consumo)**

Bolsillo PRIMARY KEY id_bolsillo(1, n) genera(N:1) Consumo PRIMARY KEY id_consumo(1, 1)

**Relación "usa" (Consumo - Tarifario)**

Consumo PRIMARY KEY id_consumo(n, 1) usa(N:1) Tarifario PRIMARY KEY id_tarifario(1, 1)

**Relación "compra" (Bolsillo - Tipo Paquete)**

Bolsillo PRIMARY KEY id_bolsillo(1, n) compra(N:1) Tipo Paquete PRIMARY KEY id_tipo_paquete(1, 1)

**Relación "provee" (Tipo Paquete - Paquete)**

Tipo Paquete PRIMARY KEY id_tipo_paquete(1, n) provee(N:1) Paquete PRIMARY KEY id_paquete(1, 1)

**Relación "activa" (Paquete - Paquete_contenido_APP)**

Paquete PRIMARY KEY id_paquete(1 , n) activa (N:1) Paquete_contenido_APP PRIMARY KEY id_contenido(1 , 1)

---

# DESCRIPCIÓN DE RELACIONES 

### 1. Relación "tiene" (Cliente - Línea Móvil) [N:1]
**Descripción:** Un Cliente puede ser titular de una o varias Líneas Móviles (por ejemplo, un cliente corporativo o una persona con un celular y una tablet). Sin embargo, cada Línea Móvil está registrada a nombre de un único Cliente.

### 2. Relación "tiene" (Cliente - Contrato) [N:1]
**Descripción:** Un Cliente puede suscribir uno o varios Contratos a lo largo del tiempo. No obstante, cada Contrato específico emitido por la empresa pertenece a un solo Cliente.

### 3. Relación "adquiere" (Contrato - Servicios) [N:1]
**Descripción:** Un Contrato puede adquirir uno o varios Servicios simultáneamente (ej. telefonía móvil e internet). Sin embargo, cada registro de Servicio adquirido está vinculado a un único Contrato.

### 4. Relación "tiene" (Servicios - Modalidad_Servicio) [1:N]
**Descripción:** Un Servicio específico se rige bajo una única Modalidad de Servicio. A su vez, una Modalidad de Servicio (ej. Postpago) puede ser aplicada a múltiples Servicios.

### 5. Relación "tiene" (Modalidad_Servicio - Tipo_Plan) [1:N]
**Descripción:** Una Modalidad de Servicio agrupa en su catálogo a varios Tipos de Plan. Pero cada Tipo de Plan (ej. Planes Giga) pertenece estrictamente a una sola Modalidad.

### 6. Relación "tiene" (Tipo_Plan - Plan) [N:1]
**Descripción:** Un Tipo de Plan clasifica a uno o varios Planes comerciales específicos. Por su parte, cada Plan individual pertenece a un solo Tipo de Plan.

### 7. Relación "genera" (Línea Móvil - Factura) [N:1]
**Descripción:** Una Línea Móvil genera una o varias Facturas a lo largo de su ciclo de vida (mensualmente). Sin embargo, cada Factura emitida corresponde al cobro de una única Línea Móvil.

### 8. Relación "tiene" (Línea Móvil - Chip) [1:1]
**Descripción:** Una Línea Móvil tiene asignado un único Chip (SIM) activo en un momento dado. De igual forma, un Chip físico está asociado operativamente a una sola Línea Móvil.

### 9. Relación "asociado" (Chip - Dispositivo) [1:N]
**Descripción:** Un Chip puede ser insertado y asociado a múltiples Dispositivos a lo largo de su vida útil (si el cliente cambia de celular). Pero, en este contexto de registro, cada Dispositivo se asocia a un único Chip.

### 10. Relación "genera" (Chip - Historial chip) [N:1]
**Descripción:** Un Chip genera múltiples registros en el Historial (por ejemplo, cambios de estado, portabilidad o fechas de habilitación). Cada registro histórico pertenece exclusivamente a un solo Chip.

### 11. Relación "registra" (Línea Móvil - numero_amigo) [N:M]
**Descripción:** Una Línea Móvil puede registrar múltiples Números Amigos para obtener tarifas preferenciales. A la inversa, un mismo Número Amigo puede ser registrado por diferentes Líneas Móviles (lo que genera una tabla intermedia).

### 12. Relación "tiene" (Línea Móvil - Modalidad_Servicio) [1:N]
**Descripción:** Una Línea Móvil opera bajo una única Modalidad de Servicio (ej. Prepago). Por otro lado, una misma Modalidad de Servicio agrupa a miles de Líneas Móviles.

### 13. Relación "tiene" (Línea Móvil - Bolsillo) [1:1]
**Descripción:** Cada Línea Móvil tiene asignado un único Bolsillo donde administra su saldo, megas y minutos. Asimismo, un Bolsillo pertenece de forma exclusiva a una sola Línea Móvil.

### 14. Relación "verifica" (Bolsillo - Transferencia_Credito) [1:N]
**Descripción:** Un Bolsillo puede verificar, enviar o recibir múltiples Transferencias de Crédito durante su existencia. Cada operación de transferencia está registrada a un único Bolsillo de origen.

### 15. Relación "hace" (Bolsillo - Tipo Recarga) [1:N]
**Descripción:** Un Bolsillo puede realizar múltiples operaciones categorizadas hacia un Tipo de Recarga. Cada registro de esta operación se vincula a un solo Bolsillo.

### 16. Relación "tiene" (Tipo Recarga - Recarga) [N:1]
**Descripción:** Un Tipo de Recarga clasifica a múltiples transacciones de Recarga. Pero cada transacción de Recarga individual pertenece a un solo Tipo de Recarga.

### 17. Relación "usa" (Recarga - Medio Recarga) [N:1]
**Descripción:** Múltiples Recargas pueden utilizar el mismo Medio de Recarga (ej. Aplicación Móvil). Sin embargo, cada transacción de Recarga individual utiliza un único Medio de Recarga.

### 18. Relación "usa" (Medio Recarga - Recarga Internacional) [1:1]
**Descripción:** Un Medio de Recarga específico puede estar destinado de manera exclusiva a operar una Recarga Internacional.

### 19. Relación "solicita" (Bolsillo - Prestamo) [1:N]
**Descripción:** Un Bolsillo puede solicitar múltiples Préstamos de saldo a lo largo del tiempo (siempre y cuando cumpla las condiciones). Cada Préstamo otorgado se asigna a un único Bolsillo.

### 20. Relación "genera" (Bolsillo - Consumo) [N:1]
**Descripción:** Un Bolsillo genera múltiples registros de Consumo (cada vez que el usuario navega o llama). Cada registro de Consumo individual descuenta saldo de un único Bolsillo.

### 21. Relación "usa" (Consumo - Tarifario) [N:1]
**Descripción:** Muchos eventos de Consumo pueden tasarse utilizando una misma regla del Tarifario. Sin embargo, un registro de Consumo específico se calcula usando una sola tarifa del Tarifario.

### 22. Relación "compra" (Bolsillo - Tipo Paquete) [N:1]
**Descripción:** Un Bolsillo puede realizar compras de múltiples Tipos de Paquetes. Cada registro de esta compra está asociado a un único Bolsillo.

### 23. Relación "provee" (Tipo Paquete - Paquete) [N:1]
**Descripción:** Un Tipo de Paquete (ej. Mensual) agrupa y provee múltiples Paquetes específicos en el catálogo. Cada Paquete comercial pertenece a un único Tipo de Paquete.

### 24. Relación "activa" (Paquete - Paquete_contenido_APP) [N:1]
**Descripción:** Un Paquete (ej. Mega Racha) activa o incluye uno o múltiples contenidos de aplicaciones (WhatsApp, Facebook). Cada beneficio de aplicación configurado pertenece a un único Paquete.
