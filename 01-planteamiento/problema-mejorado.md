# Problema Refinado

La empresa de telecomunicaciones  ENTEL opera un ecosistema de servicios altamente fragmentado y dinámico. Actualmente, ofrece servicios a través de múltiples tecnologías (GSM, 4G, 5G, Satelital, VOZip, Frame Relay/VPN) y bajo diferentes modalidades comerciales (Prepago, Postpago, Corporativo, Solidario). 

**El problema central** radica en diseñar un modelo de base de datos relacional centralizado, escalable y de alto rendimiento que permita:
1. Gestionar un catálogo de productos flexible donde los planes y promociones cambian constantemente.
2. Controlar en tiempo real los saldos, vigencias y consumos (Min, SMS, Datos) de millones de usuarios, aplicando reglas de negocio complejas (ej. consumo controlado, préstamos "Te Rescato", acumulación de MBs).
3. Evitar anomalías de datos e inconsistencias en la facturación y provisión de servicios, garantizando el cumplimiento de la Ley General de Telecomunicaciones de Bolivia.
