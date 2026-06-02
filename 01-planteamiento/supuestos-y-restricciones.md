# Supuestos y Restricciones Técnicas

**Restricciones:**
* **Regulatorias:** El modelo debe cumplir con la Ley General de Telecomunicaciones. Toda modificación en los términos debe ser auditable.

* **Disponibilidad:** Dado que servicios como "Recarga al Paso" o "Te Rescato" operan 24/7, el modelo debe soportar esquemas de Alta Disponibilidad (Clúster Activo-Activo) sin bloqueos severos en tablas principales.

**Supuestos:**
* Un cliente (titular) puede tener de 1 a N líneas o servicios (VOZip, Satelital, Móvil).
* Las tarifas varían según la franja horaria (Normal, Reducido, Súper Reducido), por lo que la tasación de las llamadas dependerá de tablas de tiempo dinámicas.
* Los consumos no facturados o excedentes (en planes de consumo controlado) pasan al modelo Prepago una vez agotado el límite mensual.
