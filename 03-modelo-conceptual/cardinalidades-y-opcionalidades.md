# Cardinalidades y opciones
---
**Relación “tiene” (Cliente - Linea Movil)**<br>
Cliente PRIMARY KEY id_cliente(1, n) tiene(N:1) Linea Movil PRIMARY KEY id_linea(1, 1)<br>
**Relación “tiene” (Cliente - Contrato)**<br>
Cliente PRIMARY KEY id_cliente(1, n) tiene(N:1) Contrato PRIMARY KEY id_contrato(1, 1)<br>
**Relación “adquiere” (Contrato - Servicios)**<br>
Contrato PRIMARY KEY id_contrato(1, n) adquiere(N:1) Servicios PRIMARY KEY id_serivicios(1, 1)<br>
**Relación “tiene” (Servicios - Modalidad_Servicio)**<br>
Servicios PRIMARY KEY(1, 1) tiene(1:N) Modalidad_Servicio PRIMARY KEY id_modalidad(1, n)<br>
**Relación “tiene” (Modalidad_Servicio - Tipo_Plan)**<br>
Modalidad_Servicio PRIMARY KEY id_modalidad(1, n) tiene(N:1) Tipo_Plan PRIMARY KEY id_tipo_plan(1, 1)<br>
**Relación “tiene” (Tipo_Plan - Plan)**<br>
Tipo_Plan PRIMARY KEY id_tipo_plan(1, n) tiene(N:1) Plan PRIMARY KEY id_plan(1, 1)<br>
**Relación “genera” (Linea Movil - Factura)**<br>
Linea Movil PRIMARY KEY id_linea(1, n) tiene(N:1) Factura PRIMARY KEY id_factura(1, 1)<br>
**Relación “tiene” (Linea Movil - Chip)**<br>
Linea Movil PRIMARY KEY id_linea (1, 1) tiene(1:1) Chip PRIMARY KEY id_chip(0, 1)<br>
**Relación “asociado” (Chip - Dispositivo)**<br>
Chip PRIMARY KEY id_chip(1, 1) asociado(1:N) Dispositivo PRIMARY KEY id_dispositivo(1, n)<br>
**Relación “genera” (Chip - Historial chip)**<br>
Chip PRIMARY KEY id_chip(1, n) genera(N:1) Historial chip PRIMARY KEY chip_historico_id(1, 1)<br>
**Relación “registra” (Linea Movil - numero_amigo)**<br>
Linea Movil PRIMARY KEY id_linea(1, n) registra(N:N) numero_amigo PRIMARY KEY id_amigo(1, n)<br>
**Relación “tiene” (Linea Movil - Modalidad_Servicio)**<br>
Linea Movil PRIMARY KEY id_linea (1, 1) tiene(1:n) Modalidad_Servicio PRIMARY KEY id_modalidad(1, n)<br>
**Relación “tiene” (Linea Movil - Bolsillo)**<br>
Linea Movil PRIMARY KEY id_linea(1, 1) tiene(1:1) Bolsillo PRIMARY KEY id_bolsillo(1, 1)<br>
**Relación “verifica”(Bolsillo - Transferencia_Credito)**<br>
Bolsillo PRIMARY KEY id_bolsillo(0, 1) verifica(1:N) Transferencia_Credito PRIMARY KEY id_transferencia(1, n)<br>
**Relación “hace” (Bolsillo - Tipo Recarga)**<br>
Bolsillo PRIMARY KEY id_bolsillo(1, 1) hace(1:N) Tipo Recarga PRIMARY KEY id_tipo_recarga(1, n)<br>
**Relación “tiene” (Tipo Recarga - Recarga)**<br>
Tipo Recarga PRIMARY KEY id_tipo_recarga(1, n) tiene(N:1) Recarga PRIMARY KEY id_recarga(1, 1)<br>
**Relación “usa”(Recarga - Medio Recarga)**<br>
Recarga PRIMARY KEY id_recarga(n, 1) usa(N:1) Medio Recarga PRIMARY KEY id_medio_recarga(1, 1)<br>
**Relación “usa” (Medio Recarga - Recarga Internacional)**<br>
Medio Recarga PRIMARY KEY id_medio_recarga(0, 1) usa(1:1) Recarga Internacional PRIMARY KEY id_rescate(1, 1)<br>
**Relación “solicita”(Bolsillo - Prestamo)**<br>
Bolsillo PRIMARY KEY id_bolsillo(0, 1) solicita(1:N) Prestamo PRIMARY KEY id_prestamo(1, n)<br>
**Relación “genera” (Bolsillo - Consumo)**<br>
Bolsillo PRIMARY KEY id_bolsillo(1, n) genera(N:1) Consumo PRIMARY KEY id_consumo(1, 1)<br>
**Relación “usa” (Consumo - Tarifario)**<br>
Consumo PRIMARY KEY id_consumo(n, 1) usa(N:1) Tarifario PRIMARY KEY id_tarifario(1, 1)<br>
**Relación “compra” (Bolsillo - Tipo Paquete)**<br>
Bolsillo PRIMARY KEY id_bolsillo(1, n) compra(N:1) Tipo Paquete PRIMARY KEY id_tipo_paquete(1, 1)<br>
**Relación “provee” (Tipo Paquete - Paquete)**<br>
Tipo Paquete PRIMARY KEY id_tipo_paquete(1, n) provee(N:1) Paquete PRIMARY KEY id_paquete(1, 1)<br>
**Relación “activa” (Paquete - Paquete_contenido_APP)**<br>
Paquete PRIMARY KEY id_paquete(1 , n) activa (N:1) Paquete_contenido_APP PRIMARY KEY id_contenido(1 , 1)<br>
