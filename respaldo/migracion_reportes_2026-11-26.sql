-- =====================================================================
-- EventoITCH - Migracion de Reportes (consultas JPA, filtros, grafica y vista previa del PDF)
-- Fecha: 26/11/2026
-- Respaldos previos: respaldo/tspproyecto_respaldo_2026-11-26_antes_reportes.sql
--                    respaldo/tspproyecto_doc_respaldo_2026-11-26_antes_reportes.sql
--
-- Antes, cada reporte guardaba su tabla como texto en la columna reporte.datosResumen.
-- Ahora cada renglon se guarda en la tabla reportedetalle (un reporte tiene muchos renglones).
-- La tabla reportedetalle y las columnas nuevas de reporte (fechaDesde, fechaHasta, filtroEvento,
-- filtroCategoria, filtroOrganizador y personasDistintas) las crea Hibernate al arrancar (ddl-auto=update).
-- Se corre UNA sola vez, antes o despues de arrancar la nueva version.
-- =====================================================================

-- Los reportes viejos eran de prueba y no tienen renglones en reportedetalle, asi que se borran
DELETE FROM reporte;

-- La columna de texto ya no se usa
ALTER TABLE reporte DROP COLUMN datosResumen;
