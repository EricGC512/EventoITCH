-- =====================================================================
-- EventoITCH - Cambios en la base de datos tspproyecto (13/11/2026)
-- Antes de correrlo se saco el respaldo tspproyecto_respaldo_2026-11-13.sql
-- =====================================================================
USE tspproyecto;

-- 1) Agenda: la columna "fecha" se cambia por "fechaInicio" y "fechaFin".
--    Los horarios que ya existian quedan de un solo dia (inicio y fin el mismo dia)
ALTER TABLE agenda ADD COLUMN fechaInicio DATE NULL AFTER idEspacio;
ALTER TABLE agenda ADD COLUMN fechaFin DATE NULL AFTER fechaInicio;
UPDATE agenda SET fechaInicio = fecha, fechaFin = fecha;
ALTER TABLE agenda DROP COLUMN fecha;

-- 2) Ahora cada evento tiene UN solo horario. Los eventos 2, 3 y 4 tenian dos;
--    se quitan los horarios viejos (de fechas que ya pasaron) y se queda el mas reciente
DELETE FROM agenda WHERE id IN (1, 2, 3);

-- 3) Usuarios de prueba para inscribir (todavia no hay CRUD de usuarios)
INSERT INTO usuario (nombre, apellidos, numeroControl, email, telefono, fotografia, tipoUsuario, estatus) VALUES
('Laura',  'Mendoza Ruiz',     '23520104',      'laura.mendoza@ejemplo.com',  '7471000004', 'noImagen.jpg', 'ESTUDIANTE', 1),
('Jorge',  'Ramirez Castillo', '23520105',      'jorge.ramirez@ejemplo.com',  '7471000005', 'noImagen.jpg', 'ESTUDIANTE', 1),
('Sofia',  'Morales Diaz',     'MODS800101AB2', 'sofia.morales@ejemplo.com',  '7471000006', 'noImagen.jpg', 'DOCENTE',    1),
('Pedro',  'Navarro Ortiz',    'NAOP900215XY3', 'pedro.navarro@ejemplo.com',  '7471000007', 'noImagen.jpg', 'INVITADO',   1);

-- Las tablas nuevas (inscripcion, asistencia, codigoqr, constancia y notificacion)
-- las crea Hibernate solo al arrancar el proyecto (spring.jpa.hibernate.ddl-auto=update)
