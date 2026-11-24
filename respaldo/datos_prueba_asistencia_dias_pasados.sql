-- =====================================================================
-- EventoITCH - Datos de prueba: eventos que YA PASARON con su registro de asistencia
-- Fecha: 23/11/2026
-- La maestra pidio probar con asistencias de dias pasados. Desde el sistema la asistencia solo se
-- registra el mismo dia del evento, asi que estos registros se cargan aqui directo en la BD.
-- Se corre DESPUES de migracion_modulos_1_2_2026-11-23.sql
--
-- Evento 1: "Taller de Arduino" (lunes 9 al jueves 12 de noviembre, 4 dias), pide 75% de asistencia.
--           Organiza Teodora. FINALIZADO.
-- Evento 2: "Rally de atletismo" (viernes 6 al lunes 9 de noviembre). Sabado y domingo NO cuentan:
--           son 2 dias (viernes 6 y lunes 9). Pide 100%. Organiza Rodrigo (ORGA0002). FINALIZADO.
-- Los usuarios se buscan por su numero de control, asi el script sirve aunque los id cambien
-- =====================================================================

-- Categoria Deportivo (si todavia no existe)
INSERT INTO categoria (nombre, descripcion, colorIdentificador, estatus)
SELECT 'Deportivo', 'Torneos, rallys y actividades fisicas', '#28a745', 1 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM categoria WHERE nombre = 'Deportivo');

-- ===================== EVENTO 1: TALLER DE ARDUINO =====================
INSERT INTO evento (titulo, descripcion, idCategoria, idEspacio, idOrganizador, cupoMaximo, esAlAireLibre, estado, porcentajeAsistencia)
VALUES ('Taller de Arduino', 'Taller práctico de electrónica con Arduino (4 sesiones)',
        (SELECT id FROM categoria WHERE nombre = 'Experimentos de fisica'),
        (SELECT id FROM espacio WHERE nombre = 'Laboratorio de Experimentos'),
        (SELECT id FROM usuario WHERE numeroControl = 'MARL850312AB1'),
        15, b'0', 'FINALIZADO', 75);
SET @arduino = LAST_INSERT_ID();

INSERT INTO agenda (idEvento, idEspacio, fechaInicio, fechaFin, horaInicio, horaFin, estadoDisponibilidad, permitirFinDeSemana)
VALUES (@arduino, (SELECT id FROM espacio WHERE nombre = 'Laboratorio de Experimentos'),
        '2026-11-09', '2026-11-12', '10:00:00', '12:00:00', 'OCUPADO', b'0');

-- Inscritos: 5 estudiantes y la docente (que participa como cualquier asistente)
INSERT INTO inscripcion (idEvento, idEstudiante, fechaInscripcion, estado, recordatorioEnviado)
SELECT @arduino, u.id, '2026-11-02 09:00:00', 'INSCRITO', b'1' FROM usuario u
WHERE u.numeroControl IN ('23520101', '23520102', '23520103', '23520104', '23520105', 'DOC00001');

-- Asistencias de dias pasados. (numero de control, dia, hora, metodo, asistio)
--  Carlos 4 de 4 | Ana 3 de 4 (cumple 75%) | Miguel 2 de 4 (no cumple) | Laura 3 de 4 (un dia el administrador
--  lo marco como "no asistio") | Jorge 0 | Sofia (docente) 3 de 4
INSERT INTO asistencia (idInscripcion, idEvento, idEstudiante, fechaHoraEntrada, metodoValidacion, asistio)
SELECT i.id, i.idEvento, i.idEstudiante, CONCAT(d.dia, ' ', d.hora), d.metodo, d.asistio
FROM inscripcion i
INNER JOIN usuario u ON u.id = i.idEstudiante
INNER JOIN (
    SELECT '23520101' AS nc, '2026-11-09' AS dia, '09:41:12' AS hora, 'QR' AS metodo, b'1' AS asistio UNION ALL
    SELECT '23520101', '2026-11-10', '09:52:30', 'QR', b'1' UNION ALL
    SELECT '23520101', '2026-11-11', '10:03:05', 'MANUAL', b'1' UNION ALL
    SELECT '23520101', '2026-11-12', '09:48:44', 'QR', b'1' UNION ALL
    SELECT '23520102', '2026-11-09', '09:45:10', 'QR', b'1' UNION ALL
    SELECT '23520102', '2026-11-10', '10:15:00', 'QR', b'1' UNION ALL
    SELECT '23520102', '2026-11-12', '09:58:20', 'MANUAL', b'1' UNION ALL
    SELECT '23520103', '2026-11-09', '09:50:00', 'QR', b'1' UNION ALL
    SELECT '23520103', '2026-11-11', '10:20:31', 'QR', b'1' UNION ALL
    SELECT '23520104', '2026-11-09', '09:40:00', 'QR', b'1' UNION ALL
    SELECT '23520104', '2026-11-10', '09:44:00', 'QR', b'1' UNION ALL
    SELECT '23520104', '2026-11-11', '09:59:00', 'MANUAL', b'0' UNION ALL
    SELECT '23520104', '2026-11-12', '09:42:00', 'QR', b'1' UNION ALL
    SELECT 'DOC00001', '2026-11-10', '09:55:00', 'QR', b'1' UNION ALL
    SELECT 'DOC00001', '2026-11-11', '09:57:00', 'QR', b'1' UNION ALL
    SELECT 'DOC00001', '2026-11-12', '10:01:00', 'MANUAL', b'1'
) d ON d.nc = u.numeroControl
WHERE i.idEvento = @arduino;

-- ===================== EVENTO 2: RALLY DE ATLETISMO =====================
INSERT INTO evento (titulo, descripcion, idCategoria, idEspacio, idOrganizador, cupoMaximo, esAlAireLibre, estado, porcentajeAsistencia)
VALUES ('Rally de atletismo', 'Rally de carreras y relevos en la cancha',
        (SELECT id FROM categoria WHERE nombre = 'Deportivo'),
        (SELECT id FROM espacio WHERE nombre = 'Cancha de basquet ball'),
        (SELECT id FROM usuario WHERE numeroControl = 'ORGA0002'),
        30, b'1', 'FINALIZADO', 100);
SET @rally = LAST_INSERT_ID();

INSERT INTO agenda (idEvento, idEspacio, fechaInicio, fechaFin, horaInicio, horaFin, estadoDisponibilidad, permitirFinDeSemana)
VALUES (@rally, (SELECT id FROM espacio WHERE nombre = 'Cancha de basquet ball'),
        '2026-11-06', '2026-11-09', '08:00:00', '10:00:00', 'OCUPADO', b'0');

INSERT INTO inscripcion (idEvento, idEstudiante, fechaInscripcion, estado, recordatorioEnviado)
SELECT @rally, u.id, '2026-11-01 12:00:00', 'INSCRITO', b'1' FROM usuario u
WHERE u.numeroControl IN ('23520101', '23520102', 'NAOP900215XY3');

-- Carlos 2 de 2 | Ana 1 de 2 (no cumple 100%) | Pedro (invitado) 2 de 2
INSERT INTO asistencia (idInscripcion, idEvento, idEstudiante, fechaHoraEntrada, metodoValidacion, asistio)
SELECT i.id, i.idEvento, i.idEstudiante, CONCAT(d.dia, ' ', d.hora), d.metodo, b'1'
FROM inscripcion i
INNER JOIN usuario u ON u.id = i.idEstudiante
INNER JOIN (
    SELECT '23520101' AS nc, '2026-11-06' AS dia, '07:40:00' AS hora, 'QR' AS metodo UNION ALL
    SELECT '23520101', '2026-11-09', '07:45:00', 'QR' UNION ALL
    SELECT '23520102', '2026-11-06', '07:50:00', 'MANUAL' UNION ALL
    SELECT 'NAOP900215XY3', '2026-11-06', '07:35:00', 'QR' UNION ALL
    SELECT 'NAOP900215XY3', '2026-11-09', '07:38:00', 'QR'
) d ON d.nc = u.numeroControl
WHERE i.idEvento = @rally;
