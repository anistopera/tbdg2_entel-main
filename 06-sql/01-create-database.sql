-- =====================================================================
-- 01 - CREACIÓN DE LA BASE DE DATOS
-- Proyecto: ENTEL
-- =====================================================================
-- Este archivo debe ejecutarse conectado a OTRA base (ej. 'postgres'),
-- ya que CREATE DATABASE no puede correr dentro de la propia base.
--
-- ORDEN DE EJECUCIÓN CORRECTO (importante):
--   1) 01-create-database.sql      -> crea la BD          (conectado a 'postgres')
--      \c entel                    -> conectarse a la BD nueva
--   2) 02-create-tables.sql        -> extensión + tablas
--   3) 10-procedimientos.sql       -> todas las funciones
--   4) 11-triggers.sql             -> todos los triggers
--   5) 06-inserts-catalogos.sql    -> datos de catálogo
--
-- NOTA: los inserts de catálogo (06) DEPENDEN de los triggers (11),
-- por eso 10 y 11 se ejecutan ANTES que 06.
-- =====================================================================

-- DROP DATABASE IF EXISTS entel;   -- descomentar solo si quiere recrear desde cero
CREATE DATABASE entel;

-- Después de crear la BD, conéctese a ella:
-- \c entel
