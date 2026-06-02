UPDATE cliente_juridico
SET contactos_referencia = REGEXP_REPLACE(contactos_referencia, '[^0-9]', '', 'g');