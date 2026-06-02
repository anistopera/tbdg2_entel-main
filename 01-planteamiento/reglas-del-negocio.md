**RN-01 DOBLE CARGA:**
Una línea puede activar la promoción de doble carga solo si su antigüedad es mayor o igual a 6 meses, si el día actual coincide con el día disponible definido en la oferta,
y si el contador de usos en el mes actual es menor al límite permitido. Al activarse el contador se incrementa en 1.

**RN-02 PRÉSTAMO NORMAL:**
El monto del préstamo al que puede acceder una línea depende del tráfico del mes anterior y la antigüedad. Para préstamo de Bs2 se requiere tráfico mayor o igual a Bs5 y 
antigüedad mayor o igual a 3 meses. Para préstamo de Bs5 se requiere tráfico mayor o igual a Bs10 y antigüedad mayor o igual a 6 meses. Para préstamo de Bs10 se requiere 
tráfico mayor o igual a Bs20 y antigüedad mayor o igual a 6 meses. Solo se puede solicitar un préstamo por cada recarga realizada.

**RN-03 PRÉSTAMO CARGO A FACTURA:**
Solo disponible para líneas postpago con antigüedad mayor o igual a 3 meses. La línea debe tener máximo una factura pendiente de pago. El límite mensual es de Bs50 por 
línea. Los montos disponibles son Bs5, Bs10, Bs20

**R0N-04 PRÉSTAMO BLOQUEADO POR DEUDA:**
Una línea no puede solicitar un nuevo préstamo si existe un registro en la tabla Prestamo con su id_linea y estado igual a Pendiente. Solo cuando el estado cambia 
a Cancelado se habilita un nuevo préstamo.

**RN-05 FACTURACIÓN:**
Solo se genera factura cuando hay conversión de dinero real a crédito. Las recargas con tarjeta prepago, App Entel, entidades financieras y Multicentros generan factura.
Las transferencias de crédito entre líneas mediante Doy y Dame no generan factura porque no hay dinero nuevo entrando al sistema.

**RN-06 VIGENCIA DEL CRÉDITO POR MONTO:**
Si el monto recargado está entre Bs0.50 y Bs49 la vigencia generada es de 60 días. Si el monto está entre Bs50 y Bs99 la vigencia es de 90 días. Si el monto es Bs100 o 
más la vigencia es de 150 días.

**RN-07 TRANSFERENCIA DOY:**
Solo se puede realizar una vez por día. Requiere antigüedad mayor o igual a 3 meses. El monto debe ser un número entero sin decimales entre Bs1 y Bs30. No está disponible 
para los planes Chalequero, Punto Móvil, Celu Rent, Celu Full, Corporativo Exacto, Institución Pública y Plan Agrupación.

**RN-08 TRANSFERENCIA DAME:**
Solo se puede realizar una vez por día. El monto es de Bs1 a Bs30. El crédito transferido tiene una vigencia de 60 días desde que se recibe.

**RN-09 RESCATE INTERNACIONAL:**
Solo se puede solicitar una vez por semana. El monto es de 1 a 100 dólares o euros según el país de envío. Se debe registrar obligatoriamente la plataforma de origen y 
el país de origen.

**RN-10 POSTPAGO AGOTADO:**
Cuando una línea postpago agota los recursos de su plan actúa como prepago. La línea puede entonces recargar crédito y comprar paquetes igual que una línea prepago. El 
exceso se descuenta del crédito disponible de la línea o se carga a la factura postpago del mes.

**RN-11 NÚMERO AMIGO:**
Solo pueden registrarse números móvil de Entel como número amigo. El usuario puede cambiar sus números amigos únicamente si han transcurrido 3 meses o más desde la fecha 
registrada. Las llamadas a números amigos no tienen costo durante la vigencia del plan o paquete.

**RN-12 LÍMITE DE TRÁFICO EN PAQUETES ILIMITADOS:**
Los paquetes ilimitados, pueden tener límite de MB definido. Una vez superado ese límite el sistema aplica una reducción de velocidad  en el paquete. Por ejemplo un paquete 
eMóvil Ilimitado tiene límite de 2048 MB a 2 Mbps antes de reducir la velocidad a 700 Kbps.

**RN-13 CONTENIDO APP EN PAQUETES:**
Los paquetes que incluyen apps específicas como Full Redes Sociales no incluyen llamadas ni videollamadas por esas apps aunque el acceso sea ilimitado. Cada app tiene sus 
propias restricciones.

**RN-14 CHIP Y PORTABILIDAD:**
Cuando un chip cambia de empresa la empresa anterior registra la deshabilitación del CHIP  y la nueva empresa registra la habilitación del CHIP. Un chip puede estar habilitado 
para una sola empresa a la vez. 

**RN-15 TARIFARIO CON HISTORIAL:**
Cuando Entel actualiza las tarifas no se eliminan los registros anteriores. Se insertan nuevas filas con nuevas fechas vigentes y los registros anteriores quedan desactivados. 
Esto permite calcular el costo correcto de consumos históricos usando la tarifa que estaba vigente en el momento del consumo.

**RN-16 PAQUETES NO COMPRABLES CON CRÉDITO BONIFICADO:**
Los paquetes que no se pueden comprar con crédito bonificados, como los paquetes MEGA RACHA solo pueden comprarse con crédito recargado por el usuario, no con crédito regalo o promo.

**RN-17 ACUMULACIÓN DE MEGAS:**
Los paquetes con acumula_megas igual a verdadero conservan los MB no consumidos hasta la cantidad de días definida en dias_acumulacion. Los megas acumulados solo se activan 
nuevamente si el usuario compra un paquete del mismo tipo dentro del período de acumulación.
