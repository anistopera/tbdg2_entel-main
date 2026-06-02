#  IDENTIFICACIÓN DE REQUERIMIENTOS DE ALMACENAMIENTO

El sistema debe proveer la capacidad de persistencia de datos para los siguientes módulos funcionales:

---

##  Requerimientos Funcionales

| # | Requerimiento | Descripción |
|---|---------------|-------------|
| 1 | **Gestión de Clientes** | Almacenar datos unificados de clientes, con capacidad de diferenciar atributos específicos para Personas Naturales y Clientes Jurídicos . |
| 2 | **Gestión de Líneas y Equipos** | Registrar líneas móviles vinculadas a un único Chip. Se debe guardar la trazabilidad de los estados del chip para auditorías de portabilidad. Además, asociar los dispositivos físicos . |
| 3 | **Contratos y Servicios** | Guardar el registro de contratos y los servicios que éstos amparan. |
| 4 | **Estructura Comercial** | Almacenar la jerarquía comercial que va desde la Modalidad de Servicio, pasando por los Tipos de Plan, hasta el Plan específico y sus características. |
| 5 | **Administración de Saldos** | Mantener el estado en tiempo real de los recursos del usuario en un "Bolsillo" asociado a la línea. |
| 6 | **Catálogo Transaccional** | Almacenar el catálogo estático de Tipos de Paquetes y Paquetes , así como las Aplicaciones que estos activan y sus restricciones. |
| 7 | **Historial Transaccional** | El sistema debe registrar obligatoriamente cada evento financiero y de red: <br> - Historial de Compras de Paquetes. <br> - Historial de Recargas y su medio/Tipo. <br> - Historial de Transferencias de Crédito entre líneas. <br> - Historial de Préstamos con sus intereses y estados de pago. |
| 8 | **Facturación** | Almacenar las facturas generadas por el consumo o servicios de las líneas, incluyendo montos, intereses por mora y detalle. |

---
##  TRIGGERS

| ID | Trigger | Descripción |
|----|---------|--------------|
| T1 | **RECUPERACIÓN AUTOMÁTICA DE PRÉSTAMOS** | Al registrarse una recarga, el trigger busca en la tabla de préstamos si la línea tiene deudas pendientes. Si encuentra una, descuenta automáticamente el monto de la deuda del saldo recién cargado y actualiza el estado del préstamo a "Cancelado". |
| T2 | **CÁLCULO DE VIGENCIA DE PAQUETES** |Cuando se inserta un registro en la tabla Consumo con el tipo_consumo = 'Compra_Paquete', el trigger toma la fecha_creacion, busca en la tabla Paquete la duracion_horas de ese paquete en específico, suma ambas y almacena el resultado final en la columna fecha_vencimiento_compra del registro. Esto asegura que la fecha de caducidad quede fijada y no necesite recalcularse en cada consulta, optimizando el rendimiento |
| T3 | **CONTROL DE SALDO Y VALIDACIÓN** | Verifica que el saldo disponible de la línea sea mayor o igual al costo de la transacción. Si el saldo es insuficiente, el trigger lanza un error, impidiendo que la base de datos registre una transacción que dejaría la cuenta en negativo. |
| T4 | **BONIFICACIÓN POR PROMOCIONES** | El trigger consulta las promociones vigentes, si la fecha actual y el monto de la recarga coinciden con una promoción activa, el trigger inserta automáticamente el monto adicional en una tabla de Saldo_Promocional o Bonos. |
| T5 | **AUDITORÍA DE ESTADO DE LÍNEA** | Si el campo estado cambia, el trigger inserta una fila en una tabla de Historial_Estados con la fecha, el motivo y el estado anterior. |
| T6 | **ACUMULACIÓN DE RECURSOS** | Si el usuario compra un paquete de megas y ya tiene uno activo, el trigger puede verificar si las reglas permiten la acumulación. Si es así, suma los megas restantes al nuevo paquete y actualiza la vigencia a la más lejana. |
| T7 | **PRIORIZACIÓN DE CONSUMO** | Antes de registrar un consumo de internet o llamadas, el trigger analiza las "bolsas" activas del usuario. Sigue un orden jerárquico: primero descuenta de Bonos Promocionales, luego de Paquetes Comprados, y solo si no hay recursos disponibles, descuenta del Saldo Principal en dinero. |
| T8 | **VALIDACIÓN DE REQUISITOS PARA PRÉSTAMO** | El trigger valida tres condiciones críticas antes de permitir la inserción para permitir el caso “te rescato”: 1) Que la línea tenga una antigüedad mínima de 3 meses, 2) Que el saldo disponible sea menor o igual a 0.50 Bs, y 3) Que no existan deudas pendientes de préstamos anteriores. |
| T9 | **BONO POR "PRIMERA RECARGA"** | Al registrarse una recarga, el trigger verifica si la línea pertenece a un usuario recién portado y si esta es su primera transacción de crédito. Si el monto recargado es mayor o igual a 10 Bs, el trigger inserta automáticamente el bono de 14,000 MB con vigencia de 10 días . |
| T10 | **INTEGRIDAD DE SALDO (SINCRONIZACIÓN)** | Cada vez que se inserta un registro que afecte el balance de la línea, el trigger actualiza automáticamente las columna de credito_regular o credito_promo dentro de la tabla bolsillo. |

---

