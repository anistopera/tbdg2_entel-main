-- =====================================================================
-- ÍNDICES PARA MEJORAR EL RENDIMIENTO
-- =====================================================================

CREATE INDEX idx_cliente_tipo ON cliente(tipo_cliente);
CREATE INDEX idx_linea_cliente ON linea_movil(id_cliente);
CREATE INDEX idx_linea_estado ON linea_movil(estado_linea);
CREATE INDEX idx_contrato_cliente ON contrato(id_cliente);
CREATE INDEX idx_factura_linea ON factura(id_linea);
CREATE INDEX idx_consumo_linea ON consumo(id_linea);
CREATE INDEX idx_consumo_fecha ON consumo(fecha_hora_inicio);
CREATE INDEX idx_recarga_bolsillo ON recarga(id_bolsillo);
CREATE INDEX idx_prestamo_linea ON prestamo(id_linea);
CREATE INDEX idx_crp_tiporecarga ON condicion_recarga_paquete(id_tipo_recarga);
CREATE INDEX idx_crp_paquete     ON condicion_recarga_paquete(id_paquete);
CREATE INDEX idx_cp_monto ON condicion_prestamo(monto_prestamo);
CREATE INDEX idx_cp_tipo  ON condicion_prestamo(tipo_prestamo);

-- =====================================================================
-- FIN DEL SCRIPT DE ÍNDICES de las tablas principales
-- =====================================================================

