# Objetivos del Modelo de Datos
---
## GENERAL
---
• Desarrollar un sistema informático que permita gestionar de manera eficiente la información relacionada con sus clientes, los servicios que ofrecen y los procesos asociados a recargas.<br>
## ESPECÍFICOS
---
1. **Integridad y Unicidad (Single Source of Truth):** Mantener un registro único de clientes y servicios , evitando la duplicidad de datos entre los mundos Prepago y Postpago.
2. **Rendimiento (Performance):** Optimizar las consultas transaccionales de alta concurrencia (OLTP), específicamente las consultas de saldo y recargas.
3. **Flexibilidad del Catálogo:** Diseñar un modelo o un esquema fuertemente tipado pero flexible para las tarifas, permitiendo al área comercial lanzar nuevos planes (como los de tecnología 5G) sin alterar el esquema (DDL) de la base de datos.
4. **Trazabilidad y Auditoría:** Registrar todos los eventos críticos (cambios de PIN, transferencias de saldo, cambios de plan).
