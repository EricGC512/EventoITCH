-- =====================================================================
-- EventoITCH - Migracion para los modulos 1 (Usuarios) y 2 (Autenticacion)
-- Fecha: 23/11/2026
-- Se corre UNA sola vez, ANTES de arrancar la nueva version del proyecto.
-- Respaldo previo: respaldo/tspproyecto_respaldo_2026-11-23_antes_modulos_1_2.sql
--
-- Que hace:
--   1) Crea la tabla tipousuario con los 5 tipos
--   2) Cambia usuario.tipoUsuario (texto) por la llave foranea usuario.idTipoUsuario
--   3) Agrega un administrador y un segundo organizador de prueba
--   4) Crea la tabla autenticacion con la cuenta de cada usuario
--      (username = numero de control o RFC, contraseña de prueba Itch2026 cifrada con BCrypt)
--   5) Agrega los estados SOLICITADA y RECHAZADA a las inscripciones
--   6) Agrega evento.porcentajeAsistencia y agenda.permitirFinDeSemana
-- Las tablas solicitudorganizador, clima y reporte las crea Hibernate solo al arrancar (ddl-auto=update)
-- =====================================================================

-- 1) Tipos de usuario
CREATE TABLE IF NOT EXISTS tipousuario (
    id int NOT NULL AUTO_INCREMENT,
    descripcion varchar(255) DEFAULT NULL,
    nombre varchar(255) DEFAULT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO tipousuario (id, nombre, descripcion) VALUES
    (1, 'ESTUDIANTE', 'Alumno del Tecnologico; se inscribe solo a los eventos'),
    (2, 'DOCENTE', 'Maestro; consulta asistencias de alumnos y se inscribe con solicitud'),
    (3, 'ADMINISTRADOR', 'Acceso a todo el sistema y cambia los roles'),
    (4, 'ORGANIZADOR', 'Maneja sus eventos: agenda, inscripciones, asistencia, constancias y reportes'),
    (5, 'INVITADO', 'Persona de otra institucion; se registra con su RFC y se inscribe con solicitud');

-- 2) usuario.tipoUsuario (enum de texto) -> usuario.idTipoUsuario (llave foranea)
ALTER TABLE usuario ADD COLUMN idTipoUsuario int DEFAULT NULL;
UPDATE usuario u INNER JOIN tipousuario t ON t.nombre = u.tipoUsuario SET u.idTipoUsuario = t.id;
ALTER TABLE usuario ADD CONSTRAINT FK_usuario_tipousuario FOREIGN KEY (idTipoUsuario) REFERENCES tipousuario (id);
ALTER TABLE usuario DROP COLUMN tipoUsuario;

-- La docente de prueba tenia su RFC en numeroControl; los docentes ahora entran con numero de control (8 caracteres)
UPDATE usuario SET numeroControl = 'DOC00001' WHERE numeroControl = 'MODS800101AB2';

-- 3) Usuarios de prueba nuevos: un administrador y un segundo organizador
INSERT INTO usuario (nombre, apellidos, numeroControl, email, telefono, fotografia, idTipoUsuario, estatus) VALUES
    ('Administrador', 'del Sistema', 'ADMIN001', 'admin.eventoitch@itch.edu.mx', '7470000000', 'noImagen.jpg', 3, 1),
    ('Rodrigo', 'Salgado Perez', 'ORGA0002', 'rodrigo.salgado@itch.edu.mx', '7470000001', 'noImagen.jpg', 4, 1);

-- 4) Cuentas de acceso (modulo 2). El username no se repite y cada usuario tiene UNA sola cuenta
CREATE TABLE IF NOT EXISTS autenticacion (
    id int NOT NULL AUTO_INCREMENT,
    passwordHash varchar(255) DEFAULT NULL,
    ultimoAcceso datetime(6) DEFAULT NULL,
    username varchar(255) DEFAULT NULL,
    idRol int DEFAULT NULL,
    idUsuario int DEFAULT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY UK_autenticacion_username (username),
    UNIQUE KEY UK_autenticacion_usuario (idUsuario),
    CONSTRAINT FK_autenticacion_rol FOREIGN KEY (idRol) REFERENCES tipousuario (id),
    CONSTRAINT FK_autenticacion_usuario FOREIGN KEY (idUsuario) REFERENCES usuario (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Una cuenta por usuario. Contraseña de prueba para todos: Itch2026
INSERT INTO autenticacion (idUsuario, username, passwordHash, idRol)
SELECT u.id, u.numeroControl, '$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu', u.idTipoUsuario
FROM usuario u
WHERE NOT EXISTS (SELECT 1 FROM autenticacion a WHERE a.idUsuario = u.id);

-- 5) Estados nuevos de inscripcion (MySQL guarda el enum con su lista de valores)
ALTER TABLE inscripcion MODIFY estado
    enum('CANCELADO','EN_LISTA_ESPERA','INSCRITO','SIN_CUPO','SOLICITADA','RECHAZADA') DEFAULT NULL;

-- 6) Columnas nuevas
-- Porcentaje de asistencia para la constancia: los eventos que ya existian siguen pidiendo el 100%
ALTER TABLE evento ADD COLUMN porcentajeAsistencia int DEFAULT NULL;
UPDATE evento SET porcentajeAsistencia = 100 WHERE porcentajeAsistencia IS NULL;

-- Fines de semana: los horarios que ya existian y pasan por un sabado o domingo se dejan habilitados,
-- para que no pierdan esos dias (WEEKDAY: lunes = 0 ... sabado = 5, domingo = 6)
ALTER TABLE agenda ADD COLUMN permitirFinDeSemana bit(1) DEFAULT NULL;
UPDATE agenda SET permitirFinDeSemana = (WEEKDAY(fechaInicio) + DATEDIFF(fechaFin, fechaInicio) >= 5);
