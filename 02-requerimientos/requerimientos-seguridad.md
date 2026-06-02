# Requerimientos de Seguridad de la Base de Datos

Este documento define las políticas y mecanismos técnicos implementados en el modelo de datos para garantizar la **Confidencialidad, Integridad y Disponibilidad** de la información de la empresa y sus clientes, respondiendo a las necesidades de protección de datos sensibles identificadas en el análisis del sistema.

---

### 1. Clasificación de Datos Sensibles
Se han identificado atributos críticos que requieren niveles de acceso restringido para evitar fugas de información hacia la competencia o vulneraciones a la privacidad del usuario:

* **Datos de Identidad Corporativa/Personal:** `CI`, `NIT`, `nombre_empresa`, `contactos_referencia`.
* **Seguridad Física y de Red:** `PIN`, `PUK` e `IMSI` de la tabla **Chip**.
* **Privacidad de Comunicaciones:** `id_linea_destino` en la tabla **Consumo** (Historial de llamadas y SMS).
* **Información Financiera:** `credito_regular` y `credito_promo` en la tabla **Bolsillo**.

---

### 2. Mecanismos de Protección (Confidencialidad)
Para garantizar que la información solo sea accesible por personal autorizado, se establecen las siguientes estrategias:

* **Uso de Vistas (Database Views):**
    * Se prohíbe el acceso directo de las aplicaciones de nivel operativo a las tablas maestras como `Cliente_Juridico` y `Persona_Natural`.
    * Se utilizarán vistas que ofusquen (oculten) parte del `NIT` o `CI` para operadores de call center, permitiendo la validación de identidad mediante coincidencias parciales sin mostrar el dato completo.
* **Encriptación de Credenciales:**
    * Los atributos `PIN` y `PUK` de la tabla **Chip** no se almacenarán en texto plano. Se utilizarán algoritmos de Hash (ej. SHA-256) para asegurar que ni siquiera los administradores de la base de datos puedan visualizar estas claves maestras.

---

### 3. Integridad y Auditoría (Trazabilidad)
Para asegurar que los datos no sean alterados de forma fraudulenta o accidental sin dejar rastro, el sistema utiliza disparadores automáticos:

* **Trigger T5 (Auditoría de Estado de Línea):** Cualquier cambio en el `estado_linea` (ej. de 'Activa' a 'Suspendida') dispara una inserción automática en la tabla `Historial_Chip`, registrando el estado anterior, el nuevo estado, la fecha exacta y el motivo. Esto garantiza la trazabilidad para procesos de auditoría de portabilidad o denuncias de robo.
* **Integridad Referencial:** El uso estricto de llaves foráneas (`FK`) y restricciones de integridad impide la existencia de "registros huérfanos", asegurando que cada factura, consumo o préstamo esté vinculado legalmente a una línea móvil existente.

---

### 4. Control de Acceso basado en Roles (RBAC)
Se definen niveles de privilegios diferenciados para interactuar con el motor de base de datos:

1.  **Rol Administrador (DBA):** Acceso total a la estructura y datos para tareas de mantenimiento, optimización y respaldo.
2.  **Rol Operador Comercial:** Acceso de lectura a catálogos de planes y paquetes; permisos de escritura limitados en `Cliente` y `Linea_Movil`. Este rol tiene restringido el acceso a los detalles de tráfico privado (`id_linea_destino`).
3.  **Rol Sistema Automático:** Cuenta de servicio con permisos exclusivos para ejecutar procedimientos almacenados y Triggers de tasación de consumo y recargas, evitando que usuarios finales manipulen sus balances de forma externa.

---

### 5. Prevención de Fraude en Transacciones
* **Validación de Saldo (Trigger T3):** Antes de cualquier operación de compra de paquetes o transferencia de crédito, la base de datos valida en tiempo real que el `Bolsillo` cuente con los recursos suficientes. Si el saldo es insuficiente, la transacción se aborta automáticamente a nivel de motor, impidiendo saldos negativos.
* **Límites Físicos (RN-07 / RN-08):** Configuración de restricciones de rango en la tabla `Transferencia_Credito` para que los montos no excedan los 30 Bs y se limite a una operación diaria, mitigando el impacto financiero en caso de compromiso de la cuenta del usuario.
