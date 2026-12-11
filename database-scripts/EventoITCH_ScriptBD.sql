-- =====================================================================
-- EventoITCH · Script completo de la base de datos tspproyecto
-- Autor: Eric Guevara Catarino
-- Materia: Temas Selectos de Programación Web · Instituto Tecnológico de Chilpancingo
-- Motor: MySQL 8.4 (también funciona en MySQL 8.0 y 9.x)
--
-- Qué hace este script:
--   1. Crea la base de datos tspproyecto (si no existe).
--   2. Borra y vuelve a crear las 16 tablas, con sus llaves primarias,
--      llaves foráneas e índices.
--   3. Inserta datos de ejemplo (241 registros) para poder probar el
--      sistema: tipos de usuario, categorías, espacios, usuarios, eventos,
--      agenda, inscripciones, asistencias, códigos QR y constancias.
--
-- Cómo ejecutarlo:
--   · MySQL Workbench: File > Open SQL Script, elegir este archivo y
--     presionar el rayo (Execute).
--   · Línea de comandos:  mysql -u root -p < EventoITCH_ScriptBD.sql
--
-- OJO: si ya existe la base tspproyecto, sus tablas se borran y se
-- vuelven a crear con estos datos.
--
-- Usuarios de prueba: todos tienen la contraseña Itch2026
--   ADMIN001 (administrador) · ORGA0002 (organizador) · 23520101 (estudiante)
--   DOC00001 (docente) · NAOP900215XY3 (invitado)
--
-- El microservicio clima-servicio NO tiene base de datos propia:
-- consulta la API de Open-Meteo y EventoITCH guarda el pronóstico en la
-- tabla clima.
--
-- Registros por tabla: categoria (6), espacio (7), tipousuario (5), usuario (12), autenticacion (12), evento (11), notificacion (87), reporte (0), solicitudorganizador (1), agenda (11), clima (4), constancia (3), inscripcion (28), reportedetalle (0), asistencia (31), codigoqr (23)
-- =====================================================================

-- =====================================================================
-- PARTE 1. Estructura (base de datos y tablas)
-- =====================================================================

CREATE DATABASE IF NOT EXISTS tspproyecto
  DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE tspproyecto;

-- Se borran en orden inverso para no chocar con las llaves foráneas
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS `codigoqr`;
DROP TABLE IF EXISTS `asistencia`;
DROP TABLE IF EXISTS `reportedetalle`;
DROP TABLE IF EXISTS `inscripcion`;
DROP TABLE IF EXISTS `constancia`;
DROP TABLE IF EXISTS `clima`;
DROP TABLE IF EXISTS `agenda`;
DROP TABLE IF EXISTS `solicitudorganizador`;
DROP TABLE IF EXISTS `reporte`;
DROP TABLE IF EXISTS `notificacion`;
DROP TABLE IF EXISTS `evento`;
DROP TABLE IF EXISTS `autenticacion`;
DROP TABLE IF EXISTS `usuario`;
DROP TABLE IF EXISTS `tipousuario`;
DROP TABLE IF EXISTS `espacio`;
DROP TABLE IF EXISTS `categoria`;
SET FOREIGN_KEY_CHECKS = 1;

--  1. categoria (no depende de otra tabla)
CREATE TABLE `categoria` (
  `id` int NOT NULL AUTO_INCREMENT,
  `colorIdentificador` varchar(255) DEFAULT NULL,
  `descripcion` varchar(255) DEFAULT NULL,
  `estatus` int DEFAULT NULL,
  `nombre` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--  2. espacio (no depende de otra tabla)
CREATE TABLE `espacio` (
  `id` int NOT NULL AUTO_INCREMENT,
  `capacidad` int DEFAULT NULL,
  `esAlAireLibre` bit(1) DEFAULT NULL,
  `estado` enum('DISPONIBLE','MANTENIMIENTO') DEFAULT NULL,
  `estatus` int DEFAULT NULL,
  `fotoLugar` varchar(255) DEFAULT NULL,
  `nombre` varchar(255) DEFAULT NULL,
  `tipo` enum('AUDITORIO','AULA','CANCHA','LABORATORIO','EXPLANADA') DEFAULT NULL,
  `ubicacionFisica` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--  3. tipousuario (no depende de otra tabla)
CREATE TABLE `tipousuario` (
  `id` int NOT NULL AUTO_INCREMENT,
  `descripcion` varchar(255) DEFAULT NULL,
  `nombre` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--  4. usuario (depende de: tipousuario)
CREATE TABLE `usuario` (
  `id` int NOT NULL AUTO_INCREMENT,
  `apellidos` varchar(255) DEFAULT NULL,
  `email` varchar(255) DEFAULT NULL,
  `estatus` int DEFAULT NULL,
  `fotografia` varchar(255) DEFAULT NULL,
  `nombre` varchar(255) DEFAULT NULL,
  `numeroControl` varchar(255) DEFAULT NULL,
  `telefono` varchar(255) DEFAULT NULL,
  `idTipoUsuario` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FK_usuario_tipousuario` (`idTipoUsuario`),
  CONSTRAINT `FK_usuario_tipousuario` FOREIGN KEY (`idTipoUsuario`) REFERENCES `tipousuario` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--  5. autenticacion (depende de: tipousuario, usuario)
CREATE TABLE `autenticacion` (
  `id` int NOT NULL AUTO_INCREMENT,
  `passwordHash` varchar(255) DEFAULT NULL,
  `ultimoAcceso` datetime(6) DEFAULT NULL,
  `username` varchar(255) DEFAULT NULL,
  `idRol` int DEFAULT NULL,
  `idUsuario` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UK_autenticacion_username` (`username`),
  UNIQUE KEY `UK_autenticacion_usuario` (`idUsuario`),
  KEY `FK_autenticacion_rol` (`idRol`),
  CONSTRAINT `FK_autenticacion_rol` FOREIGN KEY (`idRol`) REFERENCES `tipousuario` (`id`),
  CONSTRAINT `FK_autenticacion_usuario` FOREIGN KEY (`idUsuario`) REFERENCES `usuario` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--  6. evento (depende de: categoria, espacio, usuario)
CREATE TABLE `evento` (
  `id` int NOT NULL AUTO_INCREMENT,
  `cupoMaximo` int DEFAULT NULL,
  `descripcion` varchar(255) DEFAULT NULL,
  `esAlAireLibre` bit(1) DEFAULT NULL,
  `estado` enum('CAMBIO_UBICACION','CANCELADO','EN_RIESGO','FINALIZADO','MANTENIDO','PROGRAMADO','REPROGRAMADO') DEFAULT NULL,
  `titulo` varchar(255) DEFAULT NULL,
  `idCategoria` int DEFAULT NULL,
  `idEspacio` int DEFAULT NULL,
  `idOrganizador` int DEFAULT NULL,
  `porcentajeAsistencia` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FKlwqso1kproi7wu5xjfkd3maod` (`idCategoria`),
  KEY `FKjngce1xupanjxa4u4j5q8kpv` (`idEspacio`),
  KEY `FK4wj9gx3gr9j2fg989y5xgvwr` (`idOrganizador`),
  CONSTRAINT `FK4wj9gx3gr9j2fg989y5xgvwr` FOREIGN KEY (`idOrganizador`) REFERENCES `usuario` (`id`),
  CONSTRAINT `FKjngce1xupanjxa4u4j5q8kpv` FOREIGN KEY (`idEspacio`) REFERENCES `espacio` (`id`),
  CONSTRAINT `FKlwqso1kproi7wu5xjfkd3maod` FOREIGN KEY (`idCategoria`) REFERENCES `categoria` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--  7. notificacion (depende de: usuario)
CREATE TABLE `notificacion` (
  `id` int NOT NULL AUTO_INCREMENT,
  `fechaEnvio` datetime(6) DEFAULT NULL,
  `leido` bit(1) DEFAULT NULL,
  `mensaje` varchar(500) DEFAULT NULL,
  `tipo` enum('EMAIL','SISTEMA') DEFAULT NULL,
  `titulo` varchar(255) DEFAULT NULL,
  `idUsuario` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FK86pdl9j1lo4y1dhd6lel75es3` (`idUsuario`),
  CONSTRAINT `FK86pdl9j1lo4y1dhd6lel75es3` FOREIGN KEY (`idUsuario`) REFERENCES `usuario` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--  8. reporte (depende de: usuario)
CREATE TABLE `reporte` (
  `id` int NOT NULL AUTO_INCREMENT,
  `fechaGeneracion` datetime(6) DEFAULT NULL,
  `parametrosFiltro` varchar(255) DEFAULT NULL,
  `tipoReporte` enum('ASISTENCIA_POR_EVENTO','EVENTOS_POR_ESTADO','PARTICIPACION_POR_CATEGORIA','PARTICIPACION_POR_TIPO_USUARIO') DEFAULT NULL,
  `idUsuario` int DEFAULT NULL,
  `fechaDesde` date DEFAULT NULL,
  `fechaHasta` date DEFAULT NULL,
  `filtroCategoria` varchar(255) DEFAULT NULL,
  `filtroEvento` varchar(255) DEFAULT NULL,
  `filtroOrganizador` varchar(255) DEFAULT NULL,
  `personasDistintas` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FKpjrp01ide8e4wlp9uo0oc1wam` (`idUsuario`),
  CONSTRAINT `FKpjrp01ide8e4wlp9uo0oc1wam` FOREIGN KEY (`idUsuario`) REFERENCES `usuario` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--  9. solicitudorganizador (depende de: usuario)
CREATE TABLE `solicitudorganizador` (
  `id` int NOT NULL AUTO_INCREMENT,
  `estado` enum('ACEPTADA','PENDIENTE','RECHAZADA') DEFAULT NULL,
  `fechaRespuesta` datetime(6) DEFAULT NULL,
  `fechaSolicitud` datetime(6) DEFAULT NULL,
  `motivo` varchar(500) DEFAULT NULL,
  `idUsuario` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FKd73r36joq148w13lxsdl21ewm` (`idUsuario`),
  CONSTRAINT `FKd73r36joq148w13lxsdl21ewm` FOREIGN KEY (`idUsuario`) REFERENCES `usuario` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 10. agenda (depende de: espacio, evento)
CREATE TABLE `agenda` (
  `id` int NOT NULL AUTO_INCREMENT,
  `estadoDisponibilidad` enum('DISPONIBLE','OCUPADO') DEFAULT NULL,
  `horaFin` time DEFAULT NULL,
  `horaInicio` time DEFAULT NULL,
  `idEspacio` int DEFAULT NULL,
  `fechaInicio` date DEFAULT NULL,
  `fechaFin` date DEFAULT NULL,
  `idEvento` int DEFAULT NULL,
  `permitirFinDeSemana` bit(1) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FK8pl5ap7cppu8ge6ofvbssns7j` (`idEspacio`),
  KEY `FKeyopt35cshihawnc0xisfxm70` (`idEvento`),
  CONSTRAINT `FK8pl5ap7cppu8ge6ofvbssns7j` FOREIGN KEY (`idEspacio`) REFERENCES `espacio` (`id`),
  CONSTRAINT `FKeyopt35cshihawnc0xisfxm70` FOREIGN KEY (`idEvento`) REFERENCES `evento` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 11. clima (depende de: evento)
CREATE TABLE `clima` (
  `id` int NOT NULL AUTO_INCREMENT,
  `alertaRiesgo` bit(1) DEFAULT NULL,
  `ciudad` varchar(255) DEFAULT NULL,
  `condicionClimatica` varchar(255) DEFAULT NULL,
  `fechaConsulta` datetime(6) DEFAULT NULL,
  `fechaPronostico` date DEFAULT NULL,
  `latitud` double DEFAULT NULL,
  `longitud` double DEFAULT NULL,
  `probabilidadLluvia` int DEFAULT NULL,
  `temperatura` double DEFAULT NULL,
  `velocidadViento` double DEFAULT NULL,
  `idEvento` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FKhee6i46y8jqbgsi3f1802h6qg` (`idEvento`),
  CONSTRAINT `FKhee6i46y8jqbgsi3f1802h6qg` FOREIGN KEY (`idEvento`) REFERENCES `evento` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 12. constancia (depende de: evento, usuario)
CREATE TABLE `constancia` (
  `id` int NOT NULL AUTO_INCREMENT,
  `fechaEmision` datetime(6) DEFAULT NULL,
  `folioUnico` varchar(255) DEFAULT NULL,
  `plantillaUsada` varchar(255) DEFAULT NULL,
  `urlDocumentoPDF` varchar(255) DEFAULT NULL,
  `idEstudiante` int DEFAULT NULL,
  `idEvento` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UK39ujlqkc4c95f3v95enydvg86` (`folioUnico`),
  KEY `FKcusyendlqpw3sq3k8dugycrwj` (`idEstudiante`),
  KEY `FK5hssn15p9iwwgmmnn3pv1essv` (`idEvento`),
  CONSTRAINT `FK5hssn15p9iwwgmmnn3pv1essv` FOREIGN KEY (`idEvento`) REFERENCES `evento` (`id`),
  CONSTRAINT `FKcusyendlqpw3sq3k8dugycrwj` FOREIGN KEY (`idEstudiante`) REFERENCES `usuario` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 13. inscripcion (depende de: evento, usuario)
CREATE TABLE `inscripcion` (
  `id` int NOT NULL AUTO_INCREMENT,
  `estado` enum('CANCELADO','EN_LISTA_ESPERA','INSCRITO','SIN_CUPO','SOLICITADA','RECHAZADA') DEFAULT NULL,
  `fechaInscripcion` datetime(6) DEFAULT NULL,
  `recordatorioEnviado` bit(1) DEFAULT NULL,
  `idEstudiante` int DEFAULT NULL,
  `idEvento` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FKjuwujil15ixd7sca7vsdfpf3m` (`idEstudiante`),
  KEY `FK8ktwmjhptna6uklbu5rre1kel` (`idEvento`),
  CONSTRAINT `FK8ktwmjhptna6uklbu5rre1kel` FOREIGN KEY (`idEvento`) REFERENCES `evento` (`id`),
  CONSTRAINT `FKjuwujil15ixd7sca7vsdfpf3m` FOREIGN KEY (`idEstudiante`) REFERENCES `usuario` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 14. reportedetalle (depende de: reporte)
CREATE TABLE `reportedetalle` (
  `id` int NOT NULL AUTO_INCREMENT,
  `asistencias` int DEFAULT NULL,
  `constancias` int DEFAULT NULL,
  `descripcion` varchar(255) DEFAULT NULL,
  `eventos` int DEFAULT NULL,
  `inscritos` int DEFAULT NULL,
  `nombre` varchar(255) DEFAULT NULL,
  `personas` int DEFAULT NULL,
  `idReporte` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FKmpbwufr2fp1g1sedls7qsrqrr` (`idReporte`),
  CONSTRAINT `FKmpbwufr2fp1g1sedls7qsrqrr` FOREIGN KEY (`idReporte`) REFERENCES `reporte` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 15. asistencia (depende de: evento, inscripcion, usuario)
CREATE TABLE `asistencia` (
  `id` int NOT NULL AUTO_INCREMENT,
  `asistio` bit(1) DEFAULT NULL,
  `fechaHoraEntrada` datetime(6) DEFAULT NULL,
  `metodoValidacion` enum('MANUAL','QR') DEFAULT NULL,
  `idEstudiante` int DEFAULT NULL,
  `idEvento` int DEFAULT NULL,
  `idInscripcion` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FKjxx77gyq6t2ykkro0uy1vnpr4` (`idEstudiante`),
  KEY `FKrbb58k8x85am8ewa8mi2p5cbo` (`idEvento`),
  KEY `FKf13yo30m4aqg8lsqs0hyhp9s9` (`idInscripcion`),
  CONSTRAINT `FKf13yo30m4aqg8lsqs0hyhp9s9` FOREIGN KEY (`idInscripcion`) REFERENCES `inscripcion` (`id`),
  CONSTRAINT `FKjxx77gyq6t2ykkro0uy1vnpr4` FOREIGN KEY (`idEstudiante`) REFERENCES `usuario` (`id`),
  CONSTRAINT `FKrbb58k8x85am8ewa8mi2p5cbo` FOREIGN KEY (`idEvento`) REFERENCES `evento` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 16. codigoqr (depende de: inscripcion)
CREATE TABLE `codigoqr` (
  `id` int NOT NULL AUTO_INCREMENT,
  `codigoHash` varchar(255) DEFAULT NULL,
  `fechaExpiracion` datetime(6) DEFAULT NULL,
  `fechaGeneracion` datetime(6) DEFAULT NULL,
  `fechaValida` date DEFAULT NULL,
  `fueUsado` bit(1) DEFAULT NULL,
  `qrImagenBase64` longtext,
  `idInscripcion` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UK62iow7da5jhhsnnbp4woj3rvd` (`codigoHash`),
  KEY `FKnrj3fgwjsicengcsw7k2y993s` (`idInscripcion`),
  CONSTRAINT `FKnrj3fgwjsicengcsw7k2y993s` FOREIGN KEY (`idInscripcion`) REFERENCES `inscripcion` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- =====================================================================
-- PARTE 2. Datos de ejemplo
-- Las llaves foráneas siguen desactivadas (FOREIGN_KEY_CHECKS = 0),
-- aun así los datos van en el mismo orden en que se crearon las tablas.
-- =====================================================================

SET NAMES utf8mb4;

-- ---------------------------------------------------------------------
-- categoria: 6 registros
-- ---------------------------------------------------------------------
INSERT INTO `categoria` (`id`, `colorIdentificador`, `descripcion`, `estatus`, `nombre`) VALUES (1,'#0646ac','Ven y se tu mismo ',1,'Arte');
INSERT INTO `categoria` (`id`, `colorIdentificador`, `descripcion`, `estatus`, `nombre`) VALUES (2,'#36ddab','Ven a cantar',1,'Música');
INSERT INTO `categoria` (`id`, `colorIdentificador`, `descripcion`, `estatus`, `nombre`) VALUES (3,'#ff1900','Demuestra tus habilidades para ser gamer ',1,'Videojuegos');
INSERT INTO `categoria` (`id`, `colorIdentificador`, `descripcion`, `estatus`, `nombre`) VALUES (4,'#1ee65a','Realiza experimentos con cuidado ',1,'Experimentos de fisica');
INSERT INTO `categoria` (`id`, `colorIdentificador`, `descripcion`, `estatus`, `nombre`) VALUES (5,'#a96df3','Construcción ',0,'Ingeniería Civil');
INSERT INTO `categoria` (`id`, `colorIdentificador`, `descripcion`, `estatus`, `nombre`) VALUES (6,'#28a745','Torneos, rallys y actividades fisicas',1,'Deportivo');

-- ---------------------------------------------------------------------
-- espacio: 7 registros
-- ---------------------------------------------------------------------
INSERT INTO `espacio` (`id`, `capacidad`, `esAlAireLibre`, `estado`, `estatus`, `fotoLugar`, `nombre`, `tipo`, `ubicacionFisica`) VALUES (1,40,0x00,'DISPONIBLE',1,'153d8631-ac9c-4640-b501-15e864bddba9.jpg','Sala VideoWall R1','AULA','Edificio R1');
INSERT INTO `espacio` (`id`, `capacidad`, `esAlAireLibre`, `estado`, `estatus`, `fotoLugar`, `nombre`, `tipo`, `ubicacionFisica`) VALUES (2,100,0x01,'DISPONIBLE',1,'ce051e89-5293-4560-85ce-5a1e6113f7cc.jpg','Cancha de basquet ball','CANCHA','Cancha de BasquetBall');
INSERT INTO `espacio` (`id`, `capacidad`, `esAlAireLibre`, `estado`, `estatus`, `fotoLugar`, `nombre`, `tipo`, `ubicacionFisica`) VALUES (3,80,0x01,'DISPONIBLE',1,'e2474377-c34f-45cf-8b4e-f359159f574d.jpg','Edificio Administrativo','EXPLANADA','Afuera de la dirección ');
INSERT INTO `espacio` (`id`, `capacidad`, `esAlAireLibre`, `estado`, `estatus`, `fotoLugar`, `nombre`, `tipo`, `ubicacionFisica`) VALUES (4,40,0x00,'DISPONIBLE',1,'e48667ca-2dc6-4ebd-a676-6fb97f30e41f.jpg','Sala VideoWall R2','AULA','Edificio R2');
INSERT INTO `espacio` (`id`, `capacidad`, `esAlAireLibre`, `estado`, `estatus`, `fotoLugar`, `nombre`, `tipo`, `ubicacionFisica`) VALUES (5,20,0x00,'DISPONIBLE',1,'e58f0ce9-0fba-4d1c-976e-b30c41551f08.png','Laboratorio de Experimentos','LABORATORIO','Edificio S');
INSERT INTO `espacio` (`id`, `capacidad`, `esAlAireLibre`, `estado`, `estatus`, `fotoLugar`, `nombre`, `tipo`, `ubicacionFisica`) VALUES (6,10,0x01,'DISPONIBLE',0,'ec4a468e-d574-4d82-a9c5-0c9d660f6b6b.jpg','Edificio G','AULA','Edificio G');
INSERT INTO `espacio` (`id`, `capacidad`, `esAlAireLibre`, `estado`, `estatus`, `fotoLugar`, `nombre`, `tipo`, `ubicacionFisica`) VALUES (7,10,0x01,'DISPONIBLE',0,'noImagen.jpg','Sala de mascotas','AULA','edificio f');

-- ---------------------------------------------------------------------
-- tipousuario: 5 registros
-- ---------------------------------------------------------------------
INSERT INTO `tipousuario` (`id`, `descripcion`, `nombre`) VALUES (1,'Alumno del Tecnologico; se inscribe solo a los eventos','ESTUDIANTE');
INSERT INTO `tipousuario` (`id`, `descripcion`, `nombre`) VALUES (2,'Maestro; consulta asistencias de alumnos y se inscribe con solicitud','DOCENTE');
INSERT INTO `tipousuario` (`id`, `descripcion`, `nombre`) VALUES (3,'Acceso a todo el sistema y cambia los roles','ADMINISTRADOR');
INSERT INTO `tipousuario` (`id`, `descripcion`, `nombre`) VALUES (4,'Maneja sus eventos: agenda, inscripciones, asistencia, constancias y reportes','ORGANIZADOR');
INSERT INTO `tipousuario` (`id`, `descripcion`, `nombre`) VALUES (5,'Persona de otra institucion; se registra con su RFC y se inscribe con solicitud','INVITADO');

-- ---------------------------------------------------------------------
-- usuario: 12 registros
-- ---------------------------------------------------------------------
INSERT INTO `usuario` (`id`, `apellidos`, `email`, `estatus`, `fotografia`, `nombre`, `numeroControl`, `telefono`, `idTipoUsuario`) VALUES (1,'Villavicencio','teodora.villavicencio@ejemplo.com',1,'noImagen.jpg','Teodora','MARL850312AB1','7471234567',4);
INSERT INTO `usuario` (`id`, `apellidos`, `email`, `estatus`, `fotografia`, `nombre`, `numeroControl`, `telefono`, `idTipoUsuario`) VALUES (2,'Hernandez Lopez','carlos.hernandez@ejemplo.com',1,'noImagen.jpg','Carlos','23520101','7471112233',1);
INSERT INTO `usuario` (`id`, `apellidos`, `email`, `estatus`, `fotografia`, `nombre`, `numeroControl`, `telefono`, `idTipoUsuario`) VALUES (3,'Garcia Torres','ana.garcia@ejemplo.com',1,'noImagen.jpg','Ana','23520102','7472223344',1);
INSERT INTO `usuario` (`id`, `apellidos`, `email`, `estatus`, `fotografia`, `nombre`, `numeroControl`, `telefono`, `idTipoUsuario`) VALUES (4,'Sanchez Flores','miguel.sanchez@ejemplo.com',1,'noImagen.jpg','Miguel','23520103','7473334455',1);
INSERT INTO `usuario` (`id`, `apellidos`, `email`, `estatus`, `fotografia`, `nombre`, `numeroControl`, `telefono`, `idTipoUsuario`) VALUES (5,'Mendoza Ruiz','laura.mendoza@ejemplo.com',1,'noImagen.jpg','Laura','23520104','7471000004',1);
INSERT INTO `usuario` (`id`, `apellidos`, `email`, `estatus`, `fotografia`, `nombre`, `numeroControl`, `telefono`, `idTipoUsuario`) VALUES (6,'Ramirez Castillo','jorge.ramirez@ejemplo.com',1,'noImagen.jpg','Jorge','23520105','7471000005',1);
INSERT INTO `usuario` (`id`, `apellidos`, `email`, `estatus`, `fotografia`, `nombre`, `numeroControl`, `telefono`, `idTipoUsuario`) VALUES (7,'Morales Diaz','sofia.morales@ejemplo.com',1,'noImagen.jpg','Sofia','DOC00001','7471000006',2);
INSERT INTO `usuario` (`id`, `apellidos`, `email`, `estatus`, `fotografia`, `nombre`, `numeroControl`, `telefono`, `idTipoUsuario`) VALUES (8,'Navarro Ortiz','pedro.navarro@ejemplo.com',1,'noImagen.jpg','Pedro','NAOP900215XY3','7471000007',5);
INSERT INTO `usuario` (`id`, `apellidos`, `email`, `estatus`, `fotografia`, `nombre`, `numeroControl`, `telefono`, `idTipoUsuario`) VALUES (9,'del Sistema','admin.eventoitch@itch.edu.mx',1,'418ecb05-fa55-4d1b-87e0-a6ab6916fcf0.jpg','Administrador','ADMIN001','7470000000',3);
INSERT INTO `usuario` (`id`, `apellidos`, `email`, `estatus`, `fotografia`, `nombre`, `numeroControl`, `telefono`, `idTipoUsuario`) VALUES (10,'Salgado Perez','rodrigo.salgado@itch.edu.mx',1,'noImagen.jpg','Rodrigo','ORGA0002','7470000001',4);
INSERT INTO `usuario` (`id`, `apellidos`, `email`, `estatus`, `fotografia`, `nombre`, `numeroControl`, `telefono`, `idTipoUsuario`) VALUES (11,'Juan','juan@gmail.com',1,'noImagen.jpg','Paquito','GOMC850519H92','4145236688',5);
INSERT INTO `usuario` (`id`, `apellidos`, `email`, `estatus`, `fotografia`, `nombre`, `numeroControl`, `telefono`, `idTipoUsuario`) VALUES (12,'Guevara Catarino','eric.guevara@ejemplo.com',1,'f702b64e-f774-4a1e-821f-00f88e9dc078.jpg','Eric','23520341','7470000012',1);

-- ---------------------------------------------------------------------
-- autenticacion: 12 registros
-- ---------------------------------------------------------------------
INSERT INTO `autenticacion` (`id`, `passwordHash`, `ultimoAcceso`, `username`, `idRol`, `idUsuario`) VALUES (1,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu','2026-12-01 08:04:23.852495','MARL850312AB1',4,1);
INSERT INTO `autenticacion` (`id`, `passwordHash`, `ultimoAcceso`, `username`, `idRol`, `idUsuario`) VALUES (2,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu','2026-11-26 01:15:22.726893','23520101',1,2);
INSERT INTO `autenticacion` (`id`, `passwordHash`, `ultimoAcceso`, `username`, `idRol`, `idUsuario`) VALUES (3,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'23520102',1,3);
INSERT INTO `autenticacion` (`id`, `passwordHash`, `ultimoAcceso`, `username`, `idRol`, `idUsuario`) VALUES (4,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu','2026-11-28 12:28:52.580223','23520103',1,4);
INSERT INTO `autenticacion` (`id`, `passwordHash`, `ultimoAcceso`, `username`, `idRol`, `idUsuario`) VALUES (5,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'23520104',1,5);
INSERT INTO `autenticacion` (`id`, `passwordHash`, `ultimoAcceso`, `username`, `idRol`, `idUsuario`) VALUES (6,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'23520105',1,6);
INSERT INTO `autenticacion` (`id`, `passwordHash`, `ultimoAcceso`, `username`, `idRol`, `idUsuario`) VALUES (7,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu','2026-11-27 08:11:08.391105','DOC00001',2,7);
INSERT INTO `autenticacion` (`id`, `passwordHash`, `ultimoAcceso`, `username`, `idRol`, `idUsuario`) VALUES (8,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu','2026-12-01 08:03:55.575843','NAOP900215XY3',5,8);
INSERT INTO `autenticacion` (`id`, `passwordHash`, `ultimoAcceso`, `username`, `idRol`, `idUsuario`) VALUES (9,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu','2026-12-01 08:01:34.025634','ADMIN001',3,9);
INSERT INTO `autenticacion` (`id`, `passwordHash`, `ultimoAcceso`, `username`, `idRol`, `idUsuario`) VALUES (10,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu','2026-11-26 01:11:29.026383','ORGA0002',4,10);
INSERT INTO `autenticacion` (`id`, `passwordHash`, `ultimoAcceso`, `username`, `idRol`, `idUsuario`) VALUES (16,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu','2026-11-27 08:10:41.929851','GOMC850519H92',5,11);
INSERT INTO `autenticacion` (`id`, `passwordHash`, `ultimoAcceso`, `username`, `idRol`, `idUsuario`) VALUES (17,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu','2026-12-01 08:03:02.541834','23520341',1,12);

-- ---------------------------------------------------------------------
-- evento: 11 registros
-- ---------------------------------------------------------------------
INSERT INTO `evento` (`id`, `cupoMaximo`, `descripcion`, `esAlAireLibre`, `estado`, `titulo`, `idCategoria`, `idEspacio`, `idOrganizador`, `porcentajeAsistencia`) VALUES (2,40,'Ser el mas Pro',0x01,'MANTENIDO','Torneo de Fornite',3,2,1,100);
INSERT INTO `evento` (`id`, `cupoMaximo`, `descripcion`, `esAlAireLibre`, `estado`, `titulo`, `idCategoria`, `idEspacio`, `idOrganizador`, `porcentajeAsistencia`) VALUES (3,40,'Te interesa la IA ',0x00,'PROGRAMADO','Conferencia de IA',1,4,1,100);
INSERT INTO `evento` (`id`, `cupoMaximo`, `descripcion`, `esAlAireLibre`, `estado`, `titulo`, `idCategoria`, `idEspacio`, `idOrganizador`, `porcentajeAsistencia`) VALUES (4,100,'ven a cantar ',0x01,'PROGRAMADO','Torneo musical',2,2,1,100);
INSERT INTO `evento` (`id`, `cupoMaximo`, `descripcion`, `esAlAireLibre`, `estado`, `titulo`, `idCategoria`, `idEspacio`, `idOrganizador`, `porcentajeAsistencia`) VALUES (5,20,'Vuélvete loco por tus experimentos  y disfruta del evento ',0x00,'PROGRAMADO','Científicos',4,5,1,100);
INSERT INTO `evento` (`id`, `cupoMaximo`, `descripcion`, `esAlAireLibre`, `estado`, `titulo`, `idCategoria`, `idEspacio`, `idOrganizador`, `porcentajeAsistencia`) VALUES (7,3,'Necesitamos plantar mas arboles para salvar el planeta ',0x01,'FINALIZADO','Plantemos Arboles',1,2,1,100);
INSERT INTO `evento` (`id`, `cupoMaximo`, `descripcion`, `esAlAireLibre`, `estado`, `titulo`, `idCategoria`, `idEspacio`, `idOrganizador`, `porcentajeAsistencia`) VALUES (8,3,'madera',0x01,'EN_RIESGO','Carpinteria',1,2,1,100);
INSERT INTO `evento` (`id`, `cupoMaximo`, `descripcion`, `esAlAireLibre`, `estado`, `titulo`, `idCategoria`, `idEspacio`, `idOrganizador`, `porcentajeAsistencia`) VALUES (9,15,'Taller práctico de electrónica con Arduino (4 sesiones)',0x00,'FINALIZADO','Taller de Arduino',4,5,1,75);
INSERT INTO `evento` (`id`, `cupoMaximo`, `descripcion`, `esAlAireLibre`, `estado`, `titulo`, `idCategoria`, `idEspacio`, `idOrganizador`, `porcentajeAsistencia`) VALUES (10,30,'Rally de carreras y relevos en la cancha',0x01,'FINALIZADO','Rally de atletismo',6,2,10,100);
INSERT INTO `evento` (`id`, `cupoMaximo`, `descripcion`, `esAlAireLibre`, `estado`, `titulo`, `idCategoria`, `idEspacio`, `idOrganizador`, `porcentajeAsistencia`) VALUES (11,50,'Ven a jugar golf y diviértete ',0x01,'PROGRAMADO','Torneo de Golf',6,2,1,100);
INSERT INTO `evento` (`id`, `cupoMaximo`, `descripcion`, `esAlAireLibre`, `estado`, `titulo`, `idCategoria`, `idEspacio`, `idOrganizador`, `porcentajeAsistencia`) VALUES (12,10,'operacion mochila',0x01,'MANTENIDO','Mochila',4,2,1,100);
INSERT INTO `evento` (`id`, `cupoMaximo`, `descripcion`, `esAlAireLibre`, `estado`, `titulo`, `idCategoria`, `idEspacio`, `idOrganizador`, `porcentajeAsistencia`) VALUES (13,2,'Arregla tu computadora',0x00,'REPROGRAMADO','Arreglar computadoras',4,4,1,100);

-- ---------------------------------------------------------------------
-- notificacion: 87 registros
-- ---------------------------------------------------------------------
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (1,'2026-11-14 12:56:46.562693',0x01,'Tu lugar en Plantemos Arboles quedó confirmado: del 15/11/2026 al 16/11/2026, de 10:00 a 14:00, en Cancha de basquet ball. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',3);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (2,'2026-11-14 12:56:46.618516',0x01,'Te recordamos que Plantemos Arboles es del 15/11/2026 al 16/11/2026, de 10:00 a 14:00, en Cancha de basquet ball. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es mañana',3);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (3,'2026-11-14 12:59:11.544787',0x01,'Tu lugar en Plantemos Arboles quedó confirmado: del 15/11/2026 al 16/11/2026, de 10:00 a 14:00, en Cancha de basquet ball. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',2);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (4,'2026-11-14 12:59:11.605329',0x01,'Te recordamos que Plantemos Arboles es del 15/11/2026 al 16/11/2026, de 10:00 a 14:00, en Cancha de basquet ball. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es mañana',2);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (5,'2026-11-14 13:00:07.317211',0x01,'Tu lugar en Plantemos Arboles quedó confirmado: del 15/11/2026 al 16/11/2026, de 10:00 a 14:00, en Cancha de basquet ball. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',6);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (6,'2026-11-14 13:00:07.386068',0x01,'Te recordamos que Plantemos Arboles es del 15/11/2026 al 16/11/2026, de 10:00 a 14:00, en Cancha de basquet ball. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es mañana',6);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (7,'2026-11-14 13:15:35.780183',0x01,'El cupo de Plantemos Arboles está lleno. Quedaste en la lista de espera, posición 1. Si alguien se da de baja antes de que empiece el evento, entras en su lugar y te avisamos.','SISTEMA','Estás en lista de espera',5);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (8,'2026-11-14 13:15:42.158197',0x01,'El cupo de Plantemos Arboles está lleno. Quedaste en la lista de espera, posición 2. Si alguien se da de baja antes de que empiece el evento, entras en su lugar y te avisamos.','SISTEMA','Estás en lista de espera',4);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (9,'2026-11-14 13:17:24.674597',0x01,'Se canceló tu registro en Plantemos Arboles.','SISTEMA','Inscripción cancelada',6);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (10,'2026-11-14 13:17:24.707251',0x01,'Se abrió un lugar en Plantemos Arboles y, como seguías en la lista de espera, ahora ya tienes lugar (INSCRITO).','SISTEMA','¡Se liberó un lugar! Ya estás dentro',5);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (11,'2026-11-14 13:17:24.785797',0x01,'Te recordamos que Plantemos Arboles es del 15/11/2026 al 16/11/2026, de 10:00 a 14:00, en Cancha de basquet ball. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es mañana',5);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (12,'2026-11-14 13:17:55.553425',0x01,'El cupo de Plantemos Arboles está lleno. Quedaste en la lista de espera, posición 2. Si alguien se da de baja antes de que empiece el evento, entras en su lugar y te avisamos.','SISTEMA','Estás en lista de espera',6);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (13,'2026-11-14 13:18:24.389630',0x01,'El evento Plantemos Arboles ahora será el 14/11/2026, de 10:00 a 14:00, en Cancha de basquet ball.','SISTEMA','Cambio de horario',3);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (14,'2026-11-14 13:18:24.412639',0x01,'El evento Plantemos Arboles ahora será el 14/11/2026, de 10:00 a 14:00, en Cancha de basquet ball.','SISTEMA','Cambio de horario',2);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (15,'2026-11-14 13:18:24.430638',0x01,'El evento Plantemos Arboles ahora será el 14/11/2026, de 10:00 a 14:00, en Cancha de basquet ball.','SISTEMA','Cambio de horario',5);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (16,'2026-11-14 13:18:24.448634',0x01,'El evento Plantemos Arboles ahora será el 14/11/2026, de 10:00 a 14:00, en Cancha de basquet ball.','SISTEMA','Cambio de horario',4);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (17,'2026-11-14 13:18:24.458640',0x01,'El evento Plantemos Arboles ahora será el 14/11/2026, de 10:00 a 14:00, en Cancha de basquet ball.','SISTEMA','Cambio de horario',6);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (18,'2026-11-14 13:18:24.557146',0x01,'El evento Plantemos Arboles ya comenzó y no se liberó ningún lugar. Tu registro quedó como SIN CUPO.','SISTEMA','No alcanzaste cupo',4);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (19,'2026-11-14 13:18:24.612693',0x01,'El evento Plantemos Arboles ya comenzó y no se liberó ningún lugar. Tu registro quedó como SIN CUPO.','SISTEMA','No alcanzaste cupo',6);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (20,'2026-11-14 13:20:56.348685',0x01,'El evento Plantemos Arboles ahora será el 14/11/2026, de 10:00 a 13:21, en Cancha de basquet ball.','SISTEMA','Cambio de horario',3);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (21,'2026-11-14 13:20:56.361336',0x01,'El evento Plantemos Arboles ahora será el 14/11/2026, de 10:00 a 13:21, en Cancha de basquet ball.','SISTEMA','Cambio de horario',2);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (22,'2026-11-14 13:20:56.372350',0x01,'El evento Plantemos Arboles ahora será el 14/11/2026, de 10:00 a 13:21, en Cancha de basquet ball.','SISTEMA','Cambio de horario',5);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (23,'2026-11-14 13:25:54.716587',0x01,'Ya puedes descargar tu constancia de Plantemos Arboles. Folio: ITCH-2026-00001.','SISTEMA','Tu constancia está lista',3);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (24,'2026-11-14 13:25:54.831780',0x01,'Ya puedes descargar tu constancia de Plantemos Arboles. Folio: ITCH-2026-00002.','SISTEMA','Tu constancia está lista',2);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (25,'2026-11-14 13:25:54.949728',0x01,'Ya puedes descargar tu constancia de Plantemos Arboles. Folio: ITCH-2026-00003.','SISTEMA','Tu constancia está lista',5);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (26,'2026-11-17 07:30:18.521650',0x00,'Tu lugar en Carpinteria quedó confirmado: del 17/11/2026 al 21/11/2026, de 08:30 a 09:30, en Cancha de basquet ball. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',3);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (27,'2026-11-17 07:30:18.616389',0x00,'Te recordamos que Carpinteria es del 17/11/2026 al 21/11/2026, de 08:30 a 09:30, en Cancha de basquet ball. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',3);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (28,'2026-11-17 07:30:27.213874',0x00,'Tu lugar en Carpinteria quedó confirmado: del 17/11/2026 al 21/11/2026, de 08:30 a 09:30, en Cancha de basquet ball. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',2);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (29,'2026-11-17 07:30:27.319466',0x00,'Te recordamos que Carpinteria es del 17/11/2026 al 21/11/2026, de 08:30 a 09:30, en Cancha de basquet ball. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',2);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (30,'2026-11-17 07:30:33.322047',0x00,'Tu lugar en Carpinteria quedó confirmado: del 17/11/2026 al 21/11/2026, de 08:30 a 09:30, en Cancha de basquet ball. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',6);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (31,'2026-11-17 07:30:33.444661',0x00,'Te recordamos que Carpinteria es del 17/11/2026 al 21/11/2026, de 08:30 a 09:30, en Cancha de basquet ball. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',6);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (32,'2026-11-17 07:30:38.370464',0x00,'El cupo de Carpinteria está lleno. Quedaste en la lista de espera, posición 1. Si alguien se da de baja antes de que empiece el evento, entras en su lugar y te avisamos.','SISTEMA','Estás en lista de espera',5);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (33,'2026-11-17 07:30:43.690770',0x00,'El cupo de Carpinteria está lleno. Quedaste en la lista de espera, posición 2. Si alguien se da de baja antes de que empiece el evento, entras en su lugar y te avisamos.','SISTEMA','Estás en lista de espera',4);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (34,'2026-11-17 07:30:52.075209',0x00,'Se canceló tu registro en Carpinteria.','SISTEMA','Inscripción cancelada',3);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (35,'2026-11-17 07:30:52.141492',0x00,'Se abrió un lugar en Carpinteria y, como seguías en la lista de espera, ahora ya tienes lugar (INSCRITO).','SISTEMA','¡Se liberó un lugar! Ya estás dentro',5);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (36,'2026-11-17 07:30:52.239684',0x00,'Te recordamos que Carpinteria es del 17/11/2026 al 21/11/2026, de 08:30 a 09:30, en Cancha de basquet ball. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',5);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (37,'2026-11-17 07:30:57.822924',0x00,'El cupo de Carpinteria está lleno. Quedaste en la lista de espera, posición 2. Si alguien se da de baja antes de que empiece el evento, entras en su lugar y te avisamos.','SISTEMA','Estás en lista de espera',3);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (38,'2026-11-17 07:33:06.214638',0x00,'El evento Carpinteria ahora será del 17/11/2026 al 21/11/2026, de 07:30 a 09:30, en Cancha de basquet ball.','SISTEMA','Cambio de horario',2);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (39,'2026-11-17 07:33:06.258655',0x00,'El evento Carpinteria ahora será del 17/11/2026 al 21/11/2026, de 07:30 a 09:30, en Cancha de basquet ball.','SISTEMA','Cambio de horario',6);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (40,'2026-11-17 07:33:06.289310',0x00,'El evento Carpinteria ahora será del 17/11/2026 al 21/11/2026, de 07:30 a 09:30, en Cancha de basquet ball.','SISTEMA','Cambio de horario',5);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (41,'2026-11-17 07:33:06.315411',0x00,'El evento Carpinteria ahora será del 17/11/2026 al 21/11/2026, de 07:30 a 09:30, en Cancha de basquet ball.','SISTEMA','Cambio de horario',4);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (42,'2026-11-17 07:33:06.330663',0x00,'El evento Carpinteria ahora será del 17/11/2026 al 21/11/2026, de 07:30 a 09:30, en Cancha de basquet ball.','SISTEMA','Cambio de horario',3);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (43,'2026-11-17 07:33:06.415481',0x00,'El evento Carpinteria ya comenzó y no se liberó ningún lugar. Tu registro quedó como SIN CUPO.','SISTEMA','No alcanzaste cupo',4);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (44,'2026-11-17 07:33:06.438399',0x00,'El evento Carpinteria ya comenzó y no se liberó ningún lugar. Tu registro quedó como SIN CUPO.','SISTEMA','No alcanzaste cupo',3);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (45,'2026-11-17 22:31:02.995712',0x00,'El evento Carpinteria ahora será del 17/11/2026 al 21/11/2026, de 07:30 a 21:30, en Cancha de basquet ball.','SISTEMA','Cambio de horario',2);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (46,'2026-11-17 22:31:03.067909',0x00,'El evento Carpinteria ahora será del 17/11/2026 al 21/11/2026, de 07:30 a 21:30, en Cancha de basquet ball.','SISTEMA','Cambio de horario',6);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (47,'2026-11-17 22:31:03.093919',0x00,'El evento Carpinteria ahora será del 17/11/2026 al 21/11/2026, de 07:30 a 21:30, en Cancha de basquet ball.','SISTEMA','Cambio de horario',5);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (48,'2026-11-17 22:35:47.960744',0x00,'El evento Carpinteria ahora será del 17/11/2026 al 21/11/2026, de 07:30 a 23:50, en Cancha de basquet ball.','SISTEMA','Cambio de horario',2);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (49,'2026-11-17 22:35:47.977777',0x00,'El evento Carpinteria ahora será del 17/11/2026 al 21/11/2026, de 07:30 a 23:50, en Cancha de basquet ball.','SISTEMA','Cambio de horario',6);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (50,'2026-11-17 22:35:47.994852',0x00,'El evento Carpinteria ahora será del 17/11/2026 al 21/11/2026, de 07:30 a 23:50, en Cancha de basquet ball.','SISTEMA','Cambio de horario',5);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (51,'2026-11-19 20:24:53.660067',0x00,'Tu lugar en Conferencia de IA quedó confirmado: el 07/12/2027, de 11:00 a 12:00, en Sala VideoWall R2. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',2);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (52,'2026-11-26 01:04:38.847748',0x00,'El pronóstico para Torneo de Fornite indica riesgo: 26/11/2026 (Llovizna, lluvia 100%, viento 7.9 km/h). 27/11/2026 (Llovizna, lluvia 93%, viento 12.3 km/h). 28/11/2026 (Chubascos, lluvia 100%, viento 11.3 km/h). Entra a Clima para decidir si lo mantienes, lo cambias de lugar, lo reprogramas o lo cancelas.','SISTEMA','Evento en riesgo por condiciones meteorológicas',1);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (53,'2026-11-26 01:14:26.226986',0x00,'Tu lugar en Torneo de Fornite quedó confirmado: del 26/11/2026 al 28/11/2026, de 11:00 a 12:00, en Cancha de basquet ball. Para recibir tu constancia necesitas asistir al menos al 100% de los días.','SISTEMA','Inscripción confirmada',2);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (54,'2026-11-26 01:14:26.270255',0x00,'Te recordamos que Torneo de Fornite es del 26/11/2026 al 28/11/2026, de 11:00 a 12:00, en Cancha de basquet ball. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',2);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (55,'2026-11-26 01:15:37.927407',0x00,'Carlos Hernandez Lopez (ESTUDIANTE) quiere ser organizador: quiero ser admin','SISTEMA','Solicitud para ser organizador',9);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (56,'2026-11-26 01:16:32.647676',0x00,'El administrador rechazó tu solicitud para ser organizador. Puedes volver a enviarla.','SISTEMA','Solicitud para ser organizador rechazada',2);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (57,'2026-11-26 01:18:22.799274',0x00,'Pedro Navarro Ortiz (INVITADO) solicita inscribirse a Torneo de Fornite. Revísala en Inscripciones > Solicitudes para aceptarla o rechazarla.','SISTEMA','Nueva solicitud de inscripción',1);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (58,'2026-11-26 01:18:22.804274',0x00,'Pedro Navarro Ortiz (INVITADO) solicita inscribirse a Torneo de Fornite. Revísala en Inscripciones > Solicitudes para aceptarla o rechazarla.','SISTEMA','Nueva solicitud de inscripción',9);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (59,'2026-11-26 01:18:22.809804',0x00,'Tu solicitud para Torneo de Fornite se envió al organizador. Te avisaremos cuando la revise.','SISTEMA','Solicitud enviada',8);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (60,'2026-11-26 01:19:15.890761',0x00,'Tu lugar en Torneo de Fornite quedó confirmado: del 26/11/2026 al 28/11/2026, de 11:00 a 12:00, en Cancha de basquet ball. Para recibir tu constancia necesitas asistir al menos al 100% de los días.','SISTEMA','Inscripción confirmada',8);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (61,'2026-11-26 01:19:15.946653',0x00,'Te recordamos que Torneo de Fornite es del 26/11/2026 al 28/11/2026, de 11:00 a 12:00, en Cancha de basquet ball. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',8);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (62,'2026-11-26 07:49:37.046673',0x00,'El evento Carpinteria ahora será el 26/11/2026, de 07:30 a 23:50, en Cancha de basquet ball.','SISTEMA','Cambio de horario',2);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (63,'2026-11-26 07:49:37.067173',0x00,'El evento Carpinteria ahora será el 26/11/2026, de 07:30 a 23:50, en Cancha de basquet ball.','SISTEMA','Cambio de horario',6);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (64,'2026-11-26 07:49:37.078820',0x00,'El evento Carpinteria ahora será el 26/11/2026, de 07:30 a 23:50, en Cancha de basquet ball.','SISTEMA','Cambio de horario',5);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (65,'2026-11-26 07:49:42.452636',0x00,'El pronóstico para Carpinteria indica riesgo: 26/11/2026 (Llovizna, lluvia 100%, viento 7.9 km/h). Entra a Clima para decidir si lo mantienes, lo cambias de lugar, lo reprogramas o lo cancelas.','SISTEMA','Evento en riesgo por condiciones meteorológicas',1);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (66,'2026-11-27 08:04:25.614425',0x00,'El pronóstico para Mochila indica riesgo: 27/11/2026 (Llovizna, lluvia 100%, viento 13.6 km/h). Entra a Clima para decidir si lo mantienes, lo cambias de lugar, lo reprogramas o lo cancelas.','SISTEMA','Evento en riesgo por condiciones meteorológicas',1);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (67,'2026-11-27 08:09:48.722962',0x00,'Paquito Juan (INVITADO) solicita inscribirse a Mochila. Revísala en Inscripciones > Solicitudes para aceptarla o rechazarla.','SISTEMA','Nueva solicitud de inscripción',1);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (68,'2026-11-27 08:09:48.738960',0x00,'Paquito Juan (INVITADO) solicita inscribirse a Mochila. Revísala en Inscripciones > Solicitudes para aceptarla o rechazarla.','SISTEMA','Nueva solicitud de inscripción',9);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (69,'2026-11-27 08:09:48.748959',0x00,'Tu solicitud para Mochila se envió al organizador. Te avisaremos cuando la revise.','SISTEMA','Solicitud enviada',11);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (70,'2026-11-27 08:13:01.992391',0x00,'Tu solicitud para Mochila fue rechazada. Si lo necesitas, puedes volver a solicitarla.','SISTEMA','Solicitud rechazada',11);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (71,'2026-11-27 08:14:15.932993',0x00,'Tu lugar en Mochila quedó confirmado: el 27/11/2026, de 08:30 a 11:03, en Cancha de basquet ball. Para recibir tu constancia necesitas asistir al menos al 100% de los días.','SISTEMA','Inscripción confirmada',5);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (72,'2026-11-27 08:14:15.979543',0x00,'Te recordamos que Mochila es el 27/11/2026, de 08:30 a 11:03, en Cancha de basquet ball. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',5);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (73,'2026-11-28 12:18:15.653837',0x00,'El pronóstico para Arreglar computadoras indica riesgo: 28/11/2026 (Chubascos, lluvia 100%, viento 8.0 km/h). Entra a Clima para decidir si lo mantienes, lo cambias de lugar, lo reprogramas o lo cancelas.','SISTEMA','Evento en riesgo por condiciones meteorológicas',1);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (74,'2026-11-28 12:19:11.103657',0x00,'Se canceló tu registro en Conferencia de IA.','SISTEMA','Inscripción cancelada',2);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (75,'2026-11-28 12:21:06.270543',0x00,'Tu lugar en Arreglar computadoras quedó confirmado: el 28/11/2026, de 12:23 a 18:17, en Sala VideoWall R2. Para recibir tu constancia necesitas asistir al menos al 100% de los días.','SISTEMA','Inscripción confirmada',12);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (76,'2026-11-28 12:21:06.374979',0x00,'Te recordamos que Arreglar computadoras es el 28/11/2026, de 12:23 a 18:17, en Sala VideoWall R2. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',12);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (77,'2026-11-28 12:28:02.266993',0x00,'El evento Arreglar computadoras ahora será el 28/11/2026, de 12:37 a 18:17, en Sala VideoWall R2.','SISTEMA','Cambio de horario',12);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (78,'2026-11-28 12:28:02.338185',0x00,'Te recordamos que Arreglar computadoras es el 28/11/2026, de 12:37 a 18:17, en Sala VideoWall R2. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',12);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (79,'2026-11-28 12:28:25.038837',0x00,'Tu lugar en Arreglar computadoras quedó confirmado: el 28/11/2026, de 12:37 a 18:17, en Sala VideoWall R2. Para recibir tu constancia necesitas asistir al menos al 100% de los días.','SISTEMA','Inscripción confirmada',4);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (80,'2026-11-28 12:28:25.131183',0x00,'Te recordamos que Arreglar computadoras es el 28/11/2026, de 12:37 a 18:17, en Sala VideoWall R2. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',4);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (81,'2026-12-01 07:53:47.744311',0x00,'Tu lugar en Torneo de Golf quedó confirmado: el 01/12/2026, de 08:20 a 09:50, en Cancha de basquet ball. Para recibir tu constancia necesitas asistir al menos al 100% de los días.','SISTEMA','Inscripción confirmada',12);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (82,'2026-12-01 07:53:47.863858',0x00,'Te recordamos que Torneo de Golf es el 01/12/2026, de 08:20 a 09:50, en Cancha de basquet ball. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',12);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (83,'2026-12-01 08:04:02.537050',0x00,'Pedro Navarro Ortiz (INVITADO) solicita inscribirse a Torneo de Golf. Revísala en Inscripciones > Solicitudes para aceptarla o rechazarla.','SISTEMA','Nueva solicitud de inscripción',1);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (84,'2026-12-01 08:04:02.578582',0x00,'Pedro Navarro Ortiz (INVITADO) solicita inscribirse a Torneo de Golf. Revísala en Inscripciones > Solicitudes para aceptarla o rechazarla.','SISTEMA','Nueva solicitud de inscripción',9);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (85,'2026-12-01 08:04:02.594577',0x00,'Tu solicitud para Torneo de Golf se envió al organizador. Te avisaremos cuando la revise.','SISTEMA','Solicitud enviada',8);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (86,'2026-12-01 08:04:40.181052',0x00,'Tu lugar en Torneo de Golf quedó confirmado: el 01/12/2026, de 08:20 a 09:50, en Cancha de basquet ball. Para recibir tu constancia necesitas asistir al menos al 100% de los días.','SISTEMA','Inscripción confirmada',8);
INSERT INTO `notificacion` (`id`, `fechaEnvio`, `leido`, `mensaje`, `tipo`, `titulo`, `idUsuario`) VALUES (87,'2026-12-01 08:04:40.321601',0x00,'Te recordamos que Torneo de Golf es el 01/12/2026, de 08:20 a 09:50, en Cancha de basquet ball. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',8);

-- ---------------------------------------------------------------------
-- reporte: 0 registros
-- ---------------------------------------------------------------------
-- (sin datos: se llena cuando el organizador genera un reporte)

-- ---------------------------------------------------------------------
-- solicitudorganizador: 1 registro
-- ---------------------------------------------------------------------
INSERT INTO `solicitudorganizador` (`id`, `estado`, `fechaRespuesta`, `fechaSolicitud`, `motivo`, `idUsuario`) VALUES (1,'RECHAZADA','2026-11-26 01:16:32.637958','2026-11-26 01:15:37.913981','quiero ser admin',2);

-- ---------------------------------------------------------------------
-- agenda: 11 registros
-- ---------------------------------------------------------------------
INSERT INTO `agenda` (`id`, `estadoDisponibilidad`, `horaFin`, `horaInicio`, `idEspacio`, `fechaInicio`, `fechaFin`, `idEvento`, `permitirFinDeSemana`) VALUES (4,'OCUPADO','11:30:00','10:30:00',2,'2026-12-31','2026-12-31',4,0x00);
INSERT INTO `agenda` (`id`, `estadoDisponibilidad`, `horaFin`, `horaInicio`, `idEspacio`, `fechaInicio`, `fechaFin`, `idEvento`, `permitirFinDeSemana`) VALUES (5,'DISPONIBLE','12:00:00','11:00:00',2,'2026-11-26','2026-11-28',2,0x01);
INSERT INTO `agenda` (`id`, `estadoDisponibilidad`, `horaFin`, `horaInicio`, `idEspacio`, `fechaInicio`, `fechaFin`, `idEvento`, `permitirFinDeSemana`) VALUES (6,'DISPONIBLE','20:00:00','11:00:00',5,'2026-11-14','2026-11-16',5,0x01);
INSERT INTO `agenda` (`id`, `estadoDisponibilidad`, `horaFin`, `horaInicio`, `idEspacio`, `fechaInicio`, `fechaFin`, `idEvento`, `permitirFinDeSemana`) VALUES (7,'OCUPADO','12:00:00','11:00:00',4,'2027-12-07','2027-12-07',3,0x00);
INSERT INTO `agenda` (`id`, `estadoDisponibilidad`, `horaFin`, `horaInicio`, `idEspacio`, `fechaInicio`, `fechaFin`, `idEvento`, `permitirFinDeSemana`) VALUES (10,'DISPONIBLE','13:21:00','10:00:00',2,'2026-11-14','2026-11-14',7,0x01);
INSERT INTO `agenda` (`id`, `estadoDisponibilidad`, `horaFin`, `horaInicio`, `idEspacio`, `fechaInicio`, `fechaFin`, `idEvento`, `permitirFinDeSemana`) VALUES (11,'OCUPADO','23:50:00','07:30:00',2,'2026-11-26','2026-11-26',8,0x00);
INSERT INTO `agenda` (`id`, `estadoDisponibilidad`, `horaFin`, `horaInicio`, `idEspacio`, `fechaInicio`, `fechaFin`, `idEvento`, `permitirFinDeSemana`) VALUES (12,'OCUPADO','12:00:00','10:00:00',5,'2026-11-09','2026-11-12',9,0x00);
INSERT INTO `agenda` (`id`, `estadoDisponibilidad`, `horaFin`, `horaInicio`, `idEspacio`, `fechaInicio`, `fechaFin`, `idEvento`, `permitirFinDeSemana`) VALUES (13,'OCUPADO','10:00:00','08:00:00',2,'2026-11-06','2026-11-09',10,0x00);
INSERT INTO `agenda` (`id`, `estadoDisponibilidad`, `horaFin`, `horaInicio`, `idEspacio`, `fechaInicio`, `fechaFin`, `idEvento`, `permitirFinDeSemana`) VALUES (14,'OCUPADO','11:03:00','08:30:00',2,'2026-11-27','2026-11-27',12,0x00);
INSERT INTO `agenda` (`id`, `estadoDisponibilidad`, `horaFin`, `horaInicio`, `idEspacio`, `fechaInicio`, `fechaFin`, `idEvento`, `permitirFinDeSemana`) VALUES (15,'OCUPADO','18:17:00','12:37:00',4,'2026-11-28','2026-11-28',13,0x01);
INSERT INTO `agenda` (`id`, `estadoDisponibilidad`, `horaFin`, `horaInicio`, `idEspacio`, `fechaInicio`, `fechaFin`, `idEvento`, `permitirFinDeSemana`) VALUES (16,'OCUPADO','09:50:00','08:20:00',2,'2026-12-01','2026-12-01',11,0x00);

-- ---------------------------------------------------------------------
-- clima: 4 registros
-- ---------------------------------------------------------------------
INSERT INTO `clima` (`id`, `alertaRiesgo`, `ciudad`, `condicionClimatica`, `fechaConsulta`, `fechaPronostico`, `latitud`, `longitud`, `probabilidadLluvia`, `temperatura`, `velocidadViento`, `idEvento`) VALUES (34,0x01,'Chilpancingo de los Bravo','Llovizna','2026-11-26 07:49:42.425074','2026-11-26',17.5515,-99.5006,100,24.3,7.9,8);
INSERT INTO `clima` (`id`, `alertaRiesgo`, `ciudad`, `condicionClimatica`, `fechaConsulta`, `fechaPronostico`, `latitud`, `longitud`, `probabilidadLluvia`, `temperatura`, `velocidadViento`, `idEvento`) VALUES (39,0x01,'Chilpancingo de los Bravo','Llovizna','2026-11-27 08:04:25.590507','2026-11-27',17.5515,-99.5006,100,25.5,13.6,12);
INSERT INTO `clima` (`id`, `alertaRiesgo`, `ciudad`, `condicionClimatica`, `fechaConsulta`, `fechaPronostico`, `latitud`, `longitud`, `probabilidadLluvia`, `temperatura`, `velocidadViento`, `idEvento`) VALUES (40,0x01,'Chilpancingo de los Bravo','Chubascos','2026-11-28 11:40:41.679331','2026-11-28',17.5515,-99.5006,100,18.2,8,2);
INSERT INTO `clima` (`id`, `alertaRiesgo`, `ciudad`, `condicionClimatica`, `fechaConsulta`, `fechaPronostico`, `latitud`, `longitud`, `probabilidadLluvia`, `temperatura`, `velocidadViento`, `idEvento`) VALUES (41,0x01,'Chilpancingo de los Bravo','Chubascos','2026-11-28 12:18:15.627994','2026-11-28',17.5515,-99.5006,100,18.2,8,13);

-- ---------------------------------------------------------------------
-- constancia: 3 registros
-- ---------------------------------------------------------------------
INSERT INTO `constancia` (`id`, `fechaEmision`, `folioUnico`, `plantillaUsada`, `urlDocumentoPDF`, `idEstudiante`, `idEvento`) VALUES (1,'2026-11-14 13:25:54.156148','ITCH-2026-00001','Constancia de participacion v1','ITCH-2026-00001.pdf',3,7);
INSERT INTO `constancia` (`id`, `fechaEmision`, `folioUnico`, `plantillaUsada`, `urlDocumentoPDF`, `idEstudiante`, `idEvento`) VALUES (2,'2026-11-14 13:25:54.728729','ITCH-2026-00002','Constancia de participacion v1','ITCH-2026-00002.pdf',2,7);
INSERT INTO `constancia` (`id`, `fechaEmision`, `folioUnico`, `plantillaUsada`, `urlDocumentoPDF`, `idEstudiante`, `idEvento`) VALUES (3,'2026-11-14 13:25:54.844784','ITCH-2026-00003','Constancia de participacion v1','ITCH-2026-00003.pdf',5,7);

-- ---------------------------------------------------------------------
-- inscripcion: 28 registros
-- ---------------------------------------------------------------------
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (1,'INSCRITO','2026-11-14 12:56:46.520671',0x00,3,7);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (2,'INSCRITO','2026-11-14 12:59:11.531781',0x00,2,7);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (3,'SIN_CUPO','2026-11-14 13:17:55.540973',0x00,6,7);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (4,'INSCRITO','2026-11-14 13:15:35.678171',0x00,5,7);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (5,'SIN_CUPO','2026-11-14 13:15:42.140197',0x00,4,7);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (6,'SIN_CUPO','2026-11-17 07:30:57.755080',0x00,3,8);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (7,'INSCRITO','2026-11-17 07:30:27.197340',0x00,2,8);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (8,'INSCRITO','2026-11-17 07:30:33.300956',0x00,6,8);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (9,'INSCRITO','2026-11-17 07:30:38.346986',0x00,5,8);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (10,'SIN_CUPO','2026-11-17 07:30:43.667771',0x00,4,8);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (11,'CANCELADO','2026-11-19 20:24:53.583006',0x00,2,3);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (12,'INSCRITO','2026-11-02 09:00:00.000000',0x01,2,9);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (13,'INSCRITO','2026-11-02 09:00:00.000000',0x01,3,9);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (14,'INSCRITO','2026-11-02 09:00:00.000000',0x01,4,9);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (15,'INSCRITO','2026-11-02 09:00:00.000000',0x01,5,9);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (16,'INSCRITO','2026-11-02 09:00:00.000000',0x01,6,9);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (17,'INSCRITO','2026-11-02 09:00:00.000000',0x01,7,9);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (19,'INSCRITO','2026-11-01 12:00:00.000000',0x01,2,10);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (20,'INSCRITO','2026-11-01 12:00:00.000000',0x01,3,10);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (21,'INSCRITO','2026-11-01 12:00:00.000000',0x01,8,10);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (22,'INSCRITO','2026-11-26 01:14:26.219053',0x01,2,2);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (23,'INSCRITO','2026-11-26 01:19:15.883755',0x01,8,2);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (24,'RECHAZADA','2026-11-27 08:09:48.680957',0x00,11,12);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (25,'INSCRITO','2026-11-27 08:14:15.923988',0x01,5,12);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (26,'INSCRITO','2026-11-28 12:21:06.255954',0x01,12,13);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (27,'INSCRITO','2026-11-28 12:28:25.023838',0x01,4,13);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (28,'INSCRITO','2026-12-01 07:53:47.720767',0x01,12,11);
INSERT INTO `inscripcion` (`id`, `estado`, `fechaInscripcion`, `recordatorioEnviado`, `idEstudiante`, `idEvento`) VALUES (29,'INSCRITO','2026-12-01 08:04:40.127958',0x01,8,11);

-- ---------------------------------------------------------------------
-- reportedetalle: 0 registros
-- ---------------------------------------------------------------------
-- (sin datos: se llena cuando el organizador genera un reporte)

-- ---------------------------------------------------------------------
-- asistencia: 31 registros
-- ---------------------------------------------------------------------
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (1,0x01,'2026-11-14 13:19:45.119746','MANUAL',3,7,1);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (2,0x01,'2026-11-14 13:19:47.852283','MANUAL',2,7,2);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (3,0x01,'2026-11-14 13:19:53.365212','MANUAL',5,7,4);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (4,0x01,'2026-11-17 07:33:18.903852','QR',2,8,7);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (5,0x01,'2026-11-17 22:36:20.845692','MANUAL',6,8,8);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (6,0x01,'2026-11-17 22:36:39.563183','MANUAL',5,8,9);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (7,0x01,'2026-11-09 09:41:12.000000','QR',2,9,12);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (8,0x01,'2026-11-10 09:52:30.000000','QR',2,9,12);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (9,0x01,'2026-11-11 10:03:05.000000','MANUAL',2,9,12);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (10,0x01,'2026-11-12 09:48:44.000000','QR',2,9,12);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (11,0x01,'2026-11-09 09:45:10.000000','QR',3,9,13);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (12,0x01,'2026-11-10 10:15:00.000000','QR',3,9,13);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (13,0x01,'2026-11-12 09:58:20.000000','MANUAL',3,9,13);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (14,0x01,'2026-11-09 09:50:00.000000','QR',4,9,14);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (15,0x01,'2026-11-11 10:20:31.000000','QR',4,9,14);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (16,0x01,'2026-11-09 09:40:00.000000','QR',5,9,15);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (17,0x01,'2026-11-10 09:44:00.000000','QR',5,9,15);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (18,0x00,'2026-11-11 09:59:00.000000','MANUAL',5,9,15);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (19,0x01,'2026-11-12 09:42:00.000000','QR',5,9,15);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (20,0x01,'2026-11-10 09:55:00.000000','QR',7,9,17);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (21,0x01,'2026-11-11 09:57:00.000000','QR',7,9,17);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (22,0x01,'2026-11-12 10:01:00.000000','MANUAL',7,9,17);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (38,0x01,'2026-11-06 07:40:00.000000','QR',2,10,19);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (39,0x01,'2026-11-09 07:45:00.000000','QR',2,10,19);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (40,0x01,'2026-11-06 07:50:00.000000','MANUAL',3,10,20);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (41,0x01,'2026-11-06 07:35:00.000000','QR',8,10,21);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (42,0x01,'2026-11-09 07:38:00.000000','QR',8,10,21);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (45,0x01,'2026-11-26 11:00:00.000000','MANUAL',2,2,22);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (46,0x00,'2026-11-28 12:24:34.825457','QR',12,13,26);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (47,0x01,'2026-11-28 12:29:01.904268','QR',4,13,27);
INSERT INTO `asistencia` (`id`, `asistio`, `fechaHoraEntrada`, `metodoValidacion`, `idEstudiante`, `idEvento`, `idInscripcion`) VALUES (48,0x01,'2026-12-01 08:01:49.366895','QR',12,11,28);

-- ---------------------------------------------------------------------
-- codigoqr: 23 registros
-- ---------------------------------------------------------------------
INSERT INTO `codigoqr` (`id`, `codigoHash`, `fechaExpiracion`, `fechaGeneracion`, `fechaValida`, `fueUsado`, `qrImagenBase64`, `idInscripcion`) VALUES (1,'a9193dfd6fb70b96f01250f0caafbbb4f504d6c310d1761860e2b63ac384b68a','2026-11-15 14:00:00.000000','2026-11-14 12:57:55.534062','2026-11-15',0x00,'iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACN0lEQVR4Xu2YQY6DMAxFXbHIskfITeBilUDiYvQmHIFlFgjP/w6aaTqjrr9GeJGhnleJpN/2B/PPsdh75i0uoMYF1LiAGv8JMEQu/X3PSHRrGXxnapQCkvuebdiQHLZHxp9Hdt/EgAWZckMmPX1efcF+jB/lAOvv82o45VxMFvCDC/WQnjxvOYB6QHpcI/2HHgQAZIzA42dhSguocdx3c4iWV99JHQB3jNu+eYgWH3mFlqUFlJ5SPXDeSBhSW+fYjxaApjRFj1qxQA9RY88X0SoA5cYFKl0TUIoCPWqoX9UBehwwNhAjk/KAfI1fUgKSsz1xuCfqoQzUw/IiWgUgBiWkyq2g/BP/x74qBRgqCxn3tfYop3Kbbq8AMCCFmSOJI5NejsNJDBh5jaI/YEN+60EBKLSZWFD+/BheBNU2SgHIsPIBeNgk7McaB6IAoGlOOG700GifNJxUiBZwGvZTFBYtq21iAkDMILpO7gLlv0C5KXghgINoxdlypPvE4Y7KetWDBrDBIXntUbAhFEOjBwUAI9OZjh41VT20jlQASEw7d5E4jdijrNGDBMCl1LPdYoLWrWgBdCDwcmHo0OhDDY2XEwAiqjni3AyH1LhiBYA3Td8x0ybtnKDxkDFKAeyh58si9FAPKegBGEQZB9ydPYqPG2+CUQEO+nc2As76TJOsB+C2J4vyR2V13MqoBcQbrYPPvHy+CL6ZmwoAf/6c2O3pOuM9zGnnhYAPcQE1LqDGBdS4gBrLF0XYXAxvMLrxAAAAAElFTkSuQmCC',1);
INSERT INTO `codigoqr` (`id`, `codigoHash`, `fechaExpiracion`, `fechaGeneracion`, `fechaValida`, `fueUsado`, `qrImagenBase64`, `idInscripcion`) VALUES (2,'b1f5b0430366fee648cbd2d26fe047c7018648c539c89e877112cbdc48f23cbe','2026-11-16 14:00:00.000000','2026-11-14 12:57:55.584557','2026-11-16',0x00,'iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACNElEQVR4Xu2YQW6DQBAEB3HgyBP4SfiYJZD8MfjJPoEjB8Ske8axDIl8dStiDois67C76entxfx9TXYeOdUFZF1A1gVk/SfAUN361bo3ezua9b5xaJACGvets2q5WTMvA/lb576IARNGVgybz4t1zdQGLwhYv9RuFf5cTRZwSAEP7DP2+yYIUA/N7F6cb9z07rdgPgxEZ8Xcn49jZykAWbsNBQN1gQc8B3UAY1NBAD+irfxewrKkAIzQQ7eHaB2oz/xFCMCMR7S/j2H0XbNTtLRULQAqyH7aLRawkWfpANhqOidV0C/0/RbnJpWhBDhbyb6wCpxG9xK+79OLaBWANVTgi3HuGymY60EPAgAEmnowrAc95nTTV7dXADDjWMAdyqAeKma5w7kpAHDuNHp21p96UADWigkOAig0qvQoWMIgBTj7yRkzncplarJDAlEAeBoZllKXdKvwqMP9QgCIVURgp9sXLoCLil9kAONphFUMBakT0Tj5Y9j7OEC3L+x8SCHzOzrrIBgBICNHdD6daaUYToIRAJxXi4dHjcxywzFwagDweOxtTT1s4VH0gEEL4NXikYtAIcvlUsQASJVNBaPyaDTUa5ZTAKKMZxAexu8ceOvFAE46UzF3uYtozO2XAuLrAU5znJZTZrkhNKIFsPMxHEuJO5GdBCMD8JLh7PzMSrMkwM5fmTWxBLxRw1IA9cBpM4bEuR6+qgXw388PmKGCvP1yTAt4UxeQdQFZF5B1AVnTN1XlCxxOqpnFAAAAAElFTkSuQmCC',1);
INSERT INTO `codigoqr` (`id`, `codigoHash`, `fechaExpiracion`, `fechaGeneracion`, `fechaValida`, `fueUsado`, `qrImagenBase64`, `idInscripcion`) VALUES (3,'c315461767386777e606a4f08bf3e87a662bfdf8d9e5b443bf3cb72a9c55d03b','2026-11-14 13:21:00.000000','2026-11-14 13:19:24.553359','2026-11-14',0x01,'iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACL0lEQVR4Xu2YQY6DMAxFjVhk2SPkJu3FKoHUi8FNOALLLNBk/nOqmUKl2dYa4QUKyVvE6fePi9W/Y7LjzCFOoMUJtDiBFv8JMEUu18uW69dlNLvVjakhFJBq3TIPK51GWrvnWtdgwKSZcmXbX1qtk/KxLiKgA34s5abXYmEBJXDPGpmleb0HBFwPmrbEa3nXQwBAOzcHfh9MxQKesQ5LovzlAT9zcQDtWNvuJFo9dNSMZFmxANXToyZEKw9AFGtf68xKIIAfXx6/9kuahXqN1fkg2k8Dabooi1lu7wAjLIsIBYymbZsV6gkjRR6xAH8xVOqVxaFr6VXVAQCJduRyV2XdsFTW0qseIgBkwVpdKpTcSm66c/sQABclqeiUBzwKPQQDEn5k3iYh33c9RABQgZGFygs9PC11iAboDkIUWrOs2bvtO5AAgIpqpGtv1NOjDv8vPg5ohttcB0wW3JvDsveoAIDs0+39Qeu+6ajFqz8eQgG6jfrFaD64l2jiVVmveogA+L2ZWHNnKohhL5gIAAJI3gtzb/rrruEMAUzas+wJPaztP5vtBRMCoJfz23LmmtfDU4kGjFke4Ea15aYH3CoS4OFnK4+if1cCugFiAWw6N4/qdNQuCqFDKCDx9aB0lNdkze3JJxjAdxjZU09lyaOupLUXTBAg8bHNLZWGifIKCCgL+6msnrt+iAWgh5YKbuqjYy/3cYCf/1lZ6IERc7GAP+IEWpxAixNocQItpm+lmQ3T6uECDAAAAABJRU5ErkJggg==',1);
INSERT INTO `codigoqr` (`id`, `codigoHash`, `fechaExpiracion`, `fechaGeneracion`, `fechaValida`, `fueUsado`, `qrImagenBase64`, `idInscripcion`) VALUES (4,'64208d1805f741d5ef5f246528982e8666a5f00dd4b18991a056728a3b201adf','2026-11-14 13:21:00.000000','2026-11-17 07:13:47.627749','2026-11-14',0x00,'iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACQUlEQVR4Xu2YQY6DMAxFjbrIkiNwk3IxJJC4GNwkR2DJAo3nf6eaIWjUbb9GeBG14VVK0m9/B/P3sdh15hI3UOIGStxAif8EGKLbn+0Ug1nvB6dGKSC5H11atzH7ulmHZ0PnvokBC2Z2rt1Xn7q0tEdnjSJg/fbgoQM1WcC/oAcMc8ahD4JA0YN7tgaf/tCDAIAZo2iH34FTWsArMA3Rzp6+2p85HQArxrKb7ZHtaWPeG58zqpUYwKSCXo/OFxTS5Py68okQgDgMNcozPyG9KNr1JFoFAMc6+95Ar1EDkGNIrz5+qANg2WZQwYQBa2chhTzEANQozzvz3Yq5Uw/LSbQSAHYR5b2Ye+KzdNaDAsDKHkZkGB78imp6rvYKACrnxMyac7glfYklSwuAaFmjXg4P9KoHDYANMfXArVAe6JWeZ98UAOK/p5tnNEwULRyq6kAUAOS7wYjolqimVmpU1aIIADhW+Do7uBQNJxOt0oMCQEtnvg9Mr4k1auahj1KAWVukWmpUikSr9CAAON2cz6gH+mYJLYC7YId5UA/Ry43XjvTzQKIeeN196SEO/awHDQCZxQ6E+YRdEI26JQXQzS18s994MWfUvdzngQjcf+CbkfkrNlB3xQIAF81dTOU9TGwFohilgHh74Ozl2MR3UZ70ALg5u2L4El9xwKGuglEB4mUbu7rMQ+d1TRDg1SdH144toBpUvZwCQD0AGFkIQJGvfFMB4N9PN4IvkYrW2Grf/DzwJm6gxA2UuIESN1Bi+QY33Q3E2WUirQAAAABJRU5ErkJggg==',2);
INSERT INTO `codigoqr` (`id`, `codigoHash`, `fechaExpiracion`, `fechaGeneracion`, `fechaValida`, `fueUsado`, `qrImagenBase64`, `idInscripcion`) VALUES (5,'99e0948639b984f447719b56e0d61041e478fee51653c6bc92fa94b738ce32bf','2026-11-17 23:50:00.000000','2026-11-17 07:31:06.161718','2026-11-17',0x01,'iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACMklEQVR4Xu2YMa7CQAxEjShScoTcJLkYEkhcLNxkj5Byiyj+M3b0lc2XaBl9xUUEm1esl/HYi/nnmOy4cogTyDiBjBPI+E+AIfo63Jbe19tiNvrCpYcU0Lkvffeeje9eXs3uvfssBkxYqQO3TaqbkI9dFAEb8a5ekE81WQBSwKfVrgWHfhcENj3wnYeGj3oQAKKyYu+/j7ayFICMNVb8VeLQt9ABsGNs++JPCxVAua8CyxIDLpCCRfnTSDufrzACvhECatg7907lsrwg2vdOtAqA2S093gBQvig0+D5DB6ghBXSjglS80EiZlBYQUoByDW5K+Y7Uw7QXrQAQeqBKC768YP70/T+C+TYw3KDXsPzJkIDTTfdurwCkPY30gM2jqAcxoFKvMRzBoxL1ox6+DsCUoFd2oyh/Kncb7YSAbD+TPYrT6Dk1WTOBKAC0dwrAeMp3S49q7hcCQFT+lkrU2Ix89nqQAKgHLONqkR5AatpnIQCw1Esd8ehWdFDO795OxQJAXH3Q4Z/ZLSvF0OhBAYjhqMYKDt1CD83AKQFQBTF8UBThUdboQQNgIxq4/EZzR6E9IxUtILZNt4/zTjVQGUpABAY6eAD7ZkztzVSsAHDTHNi9wO2thxFgTMrbpQ4QokUpLXHeKQ89AN28Tz2EpQ5HPegAfNgQs5w/4+T1APSlO/WKMc7sylQeWsB2tXgQtcynneUEAP782x+YY7R5KNeiQwkBH+IEMk4g4wQyTiBj+gEJfA+4p5TbIQAAAABJRU5ErkJggg==',7);
INSERT INTO `codigoqr` (`id`, `codigoHash`, `fechaExpiracion`, `fechaGeneracion`, `fechaValida`, `fueUsado`, `qrImagenBase64`, `idInscripcion`) VALUES (6,'9cfb8dee7997f0f604f18ed3fffa3954eb157fd0870721ba1a16ce0328792d1b','2026-11-18 23:50:00.000000','2026-11-17 07:31:06.215717','2026-11-18',0x00,'iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACM0lEQVR4Xu2YQY6DMAxFXbHIskfITejFKoHExehNcgSWLFAz/9tth3RG3c7XCC8YCG8Re36+Ta1+jtneV97iACIOIOIAIv4TYIi89uctY+FqdqkblwYpINW6ZVxqqbc61dXsmmtdxADsPa+XBct37L7OyMdOigAKPJqd8LiaLIAEsHKHHtIN+egBrofb0hVk8aseBAA/Wb7316U9WQrAdySIFkU/vxZ0AOwY2z4tFqJlvQssSwuI/z33vvaA8NhVuJUWsCIBetRAI914xiDa2060CgCcE7VlvWmk2SlYlr+RAZ5SmHj88Q5GGspQAlwPTzftCoreMTMtwLvRim2XVOlRfJf2elAAdu/u5wkLvNu7vQKAso4ZLX0075YURdwpAdbbUHihUaHoP/UgANA+4VGoNx4m9iWMds4LAYZtswdtBvvs/IxZdAAloEeBfWr3TwsOnPCsfRYCgJ/3mOBmeBQPVWn0IAKM6EFcfnjUVFDvQQpAbflncRUgC1g+H7WA6rMwPLR4S6cWWj0oACwrTlbowZgKHxs9CADMAvZpbJ5bpkdZKxgFgBcMH0NJ8ABOnaM1fVMD8G7OMYQqCDXsZzkFwMNrm9g3fWpvpmIFgJvOjyqjJUEZPGg7PSgAib8e+MnC3eRuX/UATu2hB5/l+E3ZCkYG4LZdDxiYRlZeEEDfhDMhFczH/BLq30v91wD1QICpxCyXm76pAMTJol790wKlnrimBXyIA4g4gIgDiDiAiPkLyYZYaiMU2WYAAAAASUVORK5CYII=',7);
INSERT INTO `codigoqr` (`id`, `codigoHash`, `fechaExpiracion`, `fechaGeneracion`, `fechaValida`, `fueUsado`, `qrImagenBase64`, `idInscripcion`) VALUES (7,'59c313d9c475db697aaee2ae17cce6cfb252156d7d4ac8c1f01470a396f920b2','2026-11-19 23:50:00.000000','2026-11-17 07:31:06.261756','2026-11-19',0x00,'iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACLElEQVR4Xu2YQW6DMBBFp2LBMkfgJsnFkEDKxeAmHIElCxT3v3Gqhrbqtl8Vs3DBfgvb/fNnSJTfY4qvM1/iBGqcQI0TqPGfgFB0G4MmFLey82ewAtpS9q4t67DE25po3xW9egGTZrYr235c7ks7XfZOqCEQtzViuxVu3hbQAfIposxrbwikHua1WSSK/ic9GACkEUD/ORwzywF4hqbLA5RLf4YPoB1r22/lvmxSgQaerkn5AFvoRenfc4AxJIqmlJkVI4ALDqlAB5AHiEK084toHYB2Lneee1Fl1JoSTXWJ8AEkBZyzjCqZ2JOMFHmYAaR6ZEmaVJJ03w1PXgCZ33HLsVHccw15WAHoAaMfGJ6Wz6sVsCGAluZDxX3v5FHowQ/AOfGoKZolvunBArheRtqkgbUBy/po7YwAOSfTKVW5FV1THFsUA0AxdiT9kvaZ8khLcALa/N8/1AtrIqibw3LQgwMQ6UxZN/H9gpvqvgcvQC3RUj0g1x6hzHrVgwOQ1Vz2dM9eTnqo4QUEa9kcyU33qodjR2oAkO90IDt1s0mPioMeLIBMJaq5SjqtZ8nW2A2gl6MuZQdX1fDayzkAGUHdzCY+z3Poih0ANq2+qF5wj+8j39fMMgDyqkt+XxQ+gpCCH0BmZddZ0+vKsQ6CsQEYpIes8CO8IYBKdQp5lNy+of8cvIDnL1oYFd+8eZ5vHvXHQM0sPBQ9ZAVlzgv4JU6gxgnUOIEaJ1BjegdUiR0jrrS2hQAAAABJRU5ErkJggg==',7);
INSERT INTO `codigoqr` (`id`, `codigoHash`, `fechaExpiracion`, `fechaGeneracion`, `fechaValida`, `fueUsado`, `qrImagenBase64`, `idInscripcion`) VALUES (8,'e1e73603c7b5d6ca4e965bf36b3602410516fe8c4daba8fc796ad9c31f6c90f9','2026-11-20 23:50:00.000000','2026-11-17 07:31:06.311392','2026-11-20',0x00,'iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACO0lEQVR4Xu2YQY6DMAxFjVhkyRFyk87FKoHUi4Wb5AgsWaB6/rfRiKCqW6wRXmTAfSMl0Y/9g+j3KHLOnOIGPG7A4wY8/hMgiIxnDO9hEvnRjakxFJBUtyw/y1gxPPMq8syqSzCgCNODVi1YRSoD+C4igAWIrB1WIRIWgBTw9B5eVWdS4QDqIc1Yhc54/aCHAICdrMS5/w0fjt7FwB6cdsFWJ276HnEAzBjT7nSCaPGK4VXXh1FxAMSrygN7m96Aky69mjJCAThZkmZSWEoGBdHOB9FGAKDSXlnoBQnK14r//q9RACtKqPZQQedPG+URC0B5d+VmK6RYD/RQGlVfD6ywHBl/J7wt2Gr+lo56iADY3ClV9nW0JGU1bdpBBGCmecMGUw8jaxT1EA/QCqny5JvhPOshAqA0bxQAzAeVwRq1sq5GAuxkoQdtAlH0la5JTg7kesDmLuyWGLa9RjUOJABgjdJqlNoqlJveCCYAsNJ8sDyxeTLLalAOq4gAUAVM229A7bUtYtcDSG9w7XYJMj14xAJg43p3mH6yqIfWkQYAkHna/acq5csaJa0eIgCUgl19qFx4TWiYS4kFMAOHOflN19Vw9HIRAAu7X9jHInPtrSsOAHDS9Ooba9SUV34xgnzHUIB9PcChH2noemp45BkLBhS6dt7U/H7xOOshDGD7vd8veKe05hQNYKZCCsJNZ139sNWXAtQDTpZRU1bybWMNAPguW9/k3OnqmIsFfIkb8LgBjxvwuAGP8gvnfyRdakyUaQAAAABJRU5ErkJggg==',7);
INSERT INTO `codigoqr` (`id`, `codigoHash`, `fechaExpiracion`, `fechaGeneracion`, `fechaValida`, `fueUsado`, `qrImagenBase64`, `idInscripcion`) VALUES (9,'6b89caeb076374c436411082c87d261996196f070149fa490793ac6ec2e0346d','2026-11-21 23:50:00.000000','2026-11-17 07:31:06.352487','2026-11-21',0x00,'iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACL0lEQVR4Xu2YMW7DMAxFGXjQ6CP4JsnFAjiAL+bcREfoqCEw+z+ZprYDdM1HYQ6uIr3BYj+/aJn/HbPtZ3ZxABkHkHEAGf8JMMTQzr17mTm++IN/RimguD8GO32N1f3rOmDtOmAkBsyYwS4eA3eBR5+8HoAET7Vxupks4AseZelvVu7MtxxAPXDa7ERlvOtBAMCMBfD74JQW8Irqd4gC+X7N6AB448jyxNHoHNWwLCUAepi8LMi3U7SQQufYjxjAymonpLpdKFXWmN/3pfdhAM7UcXw1eOgNayyvC1eEgKisRhVACvzZPygPMeAMqf64qRnyzU2tVS0AQLQ342lUC7Mca2UjGAEgqig7EFTWUNiGlLXbKwCNHlXooXFaQgrUgxiAUu+eHnCGR73rQQHItQtEgaTfshdpFLISYOFRaEP4C+cmeNt2IAIA7ZOV1VUUP9q48KjN94UAELtgr0k9TJUbqFsTUwDOoYf0KM72ke9RC7B+SuXSUtG/G+WxFowAUFhPL4+qjWLYCkYAiIM8dhG9HI1+15EKAMjt1aIDgSiMqWbDtN6mAjBbuj2NdIrMx1bUAKNHWZyWTz2sezkFICK/z0IPd2xg0xUrAHxpVj4/J2ONbdKy8ajPA4W3Bx5XCGw9Qwp6ACsf7x6iGGn+Oz3oAAY9WPZy6auCAKTa8YoDX5JmXX1v9j4NhBQWXmA6KfLbc1MA4L//99x0pPp5I6ME/BEHkHEAGQeQcQAZ8zcruQBUtVmbFQAAAABJRU5ErkJggg==',7);
INSERT INTO `codigoqr` (`id`, `codigoHash`, `fechaExpiracion`, `fechaGeneracion`, `fechaValida`, `fueUsado`, `qrImagenBase64`, `idInscripcion`) VALUES (10,'5fef641ec1479f755de4550d78f120e6d42dba49af13b9d0ed57f12db541a27b','2026-11-17 21:30:00.000000','2026-11-17 22:32:36.788216','2026-11-17',0x01,'iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACK0lEQVR4Xu2YQW6DMBBFB7FgmSP4JvhiSCBxMbgJR2DJAmX6/zht4rTqtl8VsyBg3sJ2/vwZY/57LPY+8hYXUOICSlxAif8EGCId/W1Kfr9NZtlPDo1SQOd+Jlx889VnP8yG5L6LAQtGsIoTq8DsuwV31igC2ODJjsa587IAFjB6x1X4ug+CQOgBw2aNT+kHPQgAkVkEnpc6sxSAEtzqyCx4wNegDoAZxy7PW8w97pBoWsAR23oP5cJIIYWW69ECOMz09y30UND1RbQKgPU3eDzyfcMA5YtEIy8F0JTgoTvUkDH3A0ZKeWgBGIFKjSpd+C5TD0sl2r8HSt1k34GHGY94173qQQK4W7t1Tg/13ZI/7rSAI0MPkGoU9zPxYlXdVADo8Rv2eyzr+a4HBcB66qFhtcws8/Soo6e5agFI+uylK6ZRDVZ3IAoAk6pUy6dHvXYgCgB7YeoB+bSgbjKpttrEBIA4UGCXT74L6qFhJYCpvuH3ZNduhuKOzKr0IABwl2lPc6DRJNd6UACiQzroAZ+93PjWkQoAcaDAsMUlejmrBaMAMIt4PkNdIsDiVBdWCSD0wF7uqYfXXk4BiDCjAEIPK6ksBnDSPOnG3HnSoFHF6VIIiK8HYfnFoygFPSCq0bq3rJtDQq2P9TDEgPiOFdUIvcgEXhIodQnpDyNo6aujFkA9YHfjOM6GmHeVRwkA/PvTo5ejfDMraFU3BYBf4gJKXECJCyhxASWWD160NqVeUQmFAAAAAElFTkSuQmCC',8);
INSERT INTO `codigoqr` (`id`, `codigoHash`, `fechaExpiracion`, `fechaGeneracion`, `fechaValida`, `fueUsado`, `qrImagenBase64`, `idInscripcion`) VALUES (11,'e1fe534dccf7f14cd71709dc63de372ca10642e64e43152b8f57bf842996ab80','2026-11-18 21:30:00.000000','2026-11-17 22:32:36.838613','2026-11-18',0x00,'iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACLUlEQVR4Xu2YMW7DMBRDf+BBo4+gm8QXC5AAuZh9Ex3Bo4YgKkmhQewWXUMU/oNQS2+QXH6KTrS/a479zK4OoNcB9DqAXv8JCFSuEZeMiaHUqT04dbUCUmuPHNN6icTHjrbVDJgxUwlgOiLNI/iTIxDn8V7ixPOELdCefRhKW9aLIUA9pGUdcAqu/dSDAaDOStz7a/il9T4M9Hpy5jneObwmfQDsGNs+oamkAij3XupZlA+QeIA+8xxvmFqH1hauGAGyp7Rw7xPlqx5b3kRrAfAAoK4Fa4E1mT9XrADqYfpu/wojhTLMAO64UAqZnVWIYuld1QZAPUkPeNU6hdb46AXE2AqudA33khrd9N3tHQC8YKn0FugsHopZjm5lBdCUcMNfOYTk2zZ6cACYQKKfAkbflEXQbVcrAKJlYKdHIXDmRn6TQBwAxqSoCpwTeXnU/vvi44Aix8yLiHpgU5WtHgwACCD4xyNwW/JV0wOoYSeAzqQbHs7URYvO2ujBAEC/4xjSA1Ido7vKC0jMbfSArHuTB9gFTgeAd1BlKu4oPCq2enAA8FCUlaCHG5SLYXNvWgCMmTB6uv36rYf3LOcAqIIqTdIDE5Is1QngprNSsTyqG4G+Lo0AXkl81ZoYqGGexw1g5yuBKMFBvrETjA0g5+Q3L9EsI/ADaPmSQg3+1LoPex8HqAd9BGHvt9zk+xuPMgD478/qfOmBv8N0N3AC/qgD6HUAvQ6g1wH0mr8A2TQe1jYk418AAAAASUVORK5CYII=',8);
INSERT INTO `codigoqr` (`id`, `codigoHash`, `fechaExpiracion`, `fechaGeneracion`, `fechaValida`, `fueUsado`, `qrImagenBase64`, `idInscripcion`) VALUES (12,'d87d97fb3c3eb343d8793dc7092099320e9e6548f506505520037f8d7ea5eecf','2026-11-19 21:30:00.000000','2026-11-17 22:32:36.886764','2026-11-19',0x00,'iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACNUlEQVR4Xu2YPY6DMBCFB1FQcgRuQi6GBBIXIzfxEShdIGbfG7NRSFZp87RiCkPGX2E7b36M+Wdb7NXzYhdQ7AKKXUCx/wQYrMt9u3W+t3PKN9/oGqWAxn3rmrt74uDZbOjcVzFggSf3NqZmaSfDsHVWKQJ2W+sU7myyAKSwURTYxX0dBIFDD5v5HW5714MAEJEVa38Mf4Tel4Ffw1bccdR7+3DpAFgxll1RtDxlqxyJqg9KCLjxvz9EOydIoXZnttICcMpeROtT1+wULeWrBEQOLQD1wDekLM4IAXiY5SORQg9IpJCHGMC5ooejuPPn8iRaBSAKJfqOuZSkmGue9SABRPPhHHarEyIL2fRUDgQAiHbgy7GLXLGXi/0IAQj1OpUObkdxZy9SzlsJQA2aIt5TjrUzRzElSAEl21MAbDg7dk127kAEgOiFM+smpICtRI463S80gNmNlyBElhmDKr3mqK8DeBjrprMu8aiRTXHeoxaAOWcNSowxihbDsx40gDVUWrMX8WiSz3pQAKzHsuN+xkMnOr40nAJARJaxbpYDRo6ykx4kAC4b1MarxcReborw0gI4B3fUTSR6o1WcEQLC4nYe94vokM5dsQDARaNursYPB/E2MKWOUkB8PcATekCvFPJwPYCnDDc2w+sQmo83wYgAFkmJ8oUUUJdYAfQA6qGkfEP/fm72FID4BMN44v2CXvTH5yT2fYB/P0KpPe4XkMJMnxbwwS6g2AUUu4BiF1Bs+QHKUGmuXQo8HgAAAABJRU5ErkJggg==',8);
INSERT INTO `codigoqr` (`id`, `codigoHash`, `fechaExpiracion`, `fechaGeneracion`, `fechaValida`, `fueUsado`, `qrImagenBase64`, `idInscripcion`) VALUES (13,'ab57ff2d77b5b0b6d9bd2b40353d4e41bd2d2dcd32c9e29922677c40361fa55e','2026-11-20 21:30:00.000000','2026-11-17 22:32:36.931915','2026-11-20',0x00,'iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACK0lEQVR4Xu2XQY7CQAwEjTjkmCfkJ/AxpETiY8lP8gSOOUR4u3uAZWDFldYqPiyZ2TrMWG27J/JzjPG68xIbUGIDSmxAif8EBKJbDu3aYQNxzJU/vRXQZK5d7PI8N3k5dUvEqcu8mAEjdpZd5tyM7RA5tuQdAST4PC873cIWyCtE0Vxb5HsC5QdQD83EVFMF8a4HA0CVpbM//vxRel8G7rFGTpd95rV9bPkAODGOjfLPODLVbARoWV4A9LrHDvKdKv/kVSb9xweQAKBciZblRdFOz6p2AK4UKPUKKQyBGlvZshg+AEdmoIfufxsp5eEFoJH2okojhXKhh/FJtBbAlEgwpDpzBb6VRnorIKI9JxKcrKczKHbTutt/H4BUKQDcQtMSUtDSC1gogJDhZGVpWenBAaCDo5ej+UDLV49CX+2tAE2jmwCoXLimqB2IAaBb4FeVDxunHlW9LwyARQKV6xxbVVY/14IxADAyB5ZSBB8ZKUrN1Qq4Ozg+gnALGJKs9WAAoIpOfOnCwR25pBhqPRgAWqjokeDgcOrfHOnXgYYOLimKhs8hpBrWrhaMAUA9xOFWWRyemvVmgLLMuX7zcozKyxkAioY96v4wx4Q/mgE8NLx66VEDv4jWlfV1oEg1+RKCMmZJwQ9QlilV9SjI91UwNgCPzS9SA3lDgE+fGQua+PJO770A6oGGvUsaJvH1YDUASmXRFYviVxlTTsCH2IASG1BiA0psQInxB1GYR4rMnWxOAAAAAElFTkSuQmCC',8);
INSERT INTO `codigoqr` (`id`, `codigoHash`, `fechaExpiracion`, `fechaGeneracion`, `fechaValida`, `fueUsado`, `qrImagenBase64`, `idInscripcion`) VALUES (14,'9de5208d32e09a9bcbabd46c834e484d92ea72662fdea39a938abecab3225ebd','2026-11-21 21:30:00.000000','2026-11-17 22:32:36.974530','2026-11-21',0x00,'iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACLklEQVR4Xu2YQa6DMAxEjViw7BFyk3KxSkXiYnCTHIFlFgj/GYdflfar246+8II2zluk6diZYP45JnvNvMQJ1DiBGidQ4z8BhkjlelkTEojeV37cpYDOfU3WLG3uOCxmt+S+iAETMuVqN4xITZfgBQHrMVeaBajJAr5dhtRtlzF3Myg9gHroZnfoYbFk73oQAKKyYu2Pxx+l92XgN1aDXgdu+iOlA2DFWHazmBWqwBofM1qWFoC1j9mYwWMw9gD3mTNCAAJpihaP0buNop2fRCsBcIDKgh4CmNn8+5jRAaLoS08VoJ4yGynkoQbMcRCxB2yc66mH6Vm0AkCh5eB+59Brx7nuWQ8KAD7a6juiR2Hnb3xoAUyzsqAH/J5UGnq5Rgww2jjnCQ9RtPldDwpA6dHow8ZhsPcoWLu7FtCwh0b7RHkZXRN5LcDCEFMPoYLaow4WRQBg+3Tsbb0JGYsqH/UgAHCXeT/bz03nWY/9vmsBe7e/18MJPCrr0MQEAHR245eBnYmXoBpaABwcHSYzcQmiHo6OVACALxoMjQrp8B2Ux0EPEgDWzvKK+09LQzxEeWkBzDhFwVcwvE7aq5f7PhAR9wvnuRkm+WibBQAuOtG154r2tEnbc2UJAPH2INYe7zmiPekBdEhGG1L1cH3VgwyA8opES9c5cOcFAaMXjlsFGkG791UlgHqw6FFhOMkfz00BgH9/4rlOFazG2y9zWsCHOIEaJ1DjBGqcQI3pB5pxWHl9zI3YAAAAAElFTkSuQmCC',8);
INSERT INTO `codigoqr` (`id`, `codigoHash`, `fechaExpiracion`, `fechaGeneracion`, `fechaValida`, `fueUsado`, `qrImagenBase64`, `idInscripcion`) VALUES (15,'75aa658665b36adc0e6436d220cc3d36d1f1cc25f8415272de52d3665165dc27','2026-11-26 12:00:00.000000','2026-11-26 01:14:38.108379','2026-11-26',0x00,'iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACPUlEQVR4Xu2YQW6DUAxEjbJgmSNwk+RiSCBxseQm/whZsohwZ+ajFqjUbUYVXtDyeQvsju2hkX/HI44nhziBGidQ4wRq/CcgEN0c0Xc4QNzzzR+DFdBmvrv2+bqUaF7RhdB8mQEPnCCLobTLdYx8XN8dUEMABZ6QBfKZwxbIpV4uBUXvDYGqhxwDWUjDRz0YADgJirb/ufDIC6iBUvNuKrlcvw99ALwxXrth+99R4LkBNd9E+QCzVHBDP6Hzx2jzdcl88okRkNQrj4vuWvXYcyNaByBY1vmeWVpkwR57c2QxfIBkKyGLoCiGwkFaB4ETgHdXAviVKwnKhR50awTgtaEHFDhmriQ9a7d6cADY+VUPyGLCAafpbtobAFxJwfbitoQXaejljnvz0wCeTWz6gXqYOE0PenAA2PR87T5Qb6FI5bZ1xQaAVCAHB6kGDKc26LbUBsAqAG7L+2o4Ma42WTgAgbIWfQTBesJwIoGy04MDID2ovXAZOzybMFePgvkwABs3FImWWVC06Ky9YD4PoNT06voIwoyiFn7p4eOAVmY1R5xRTGBvOC0AermUa9e2BMqiD16AWkmxVC8n/2kH9DQfIx3SoA83jiyGD6AIqZSDQPXeu2IDgC8t8xH8PwcME22Sdr0RwBnKRZQ08et48gOwzbu6NzmjYD7iIBgbQHuzerlUexkCLb952fkoOjb8wewZANQDEsD3z4JkkvxubzoA/POveuCMkjWO3WI1AP6IE6hxAjVOoMYJ1Hh8ASv5RpDrJr3cAAAAAElFTkSuQmCC',22);
INSERT INTO `codigoqr` (`id`, `codigoHash`, `fechaExpiracion`, `fechaGeneracion`, `fechaValida`, `fueUsado`, `qrImagenBase64`, `idInscripcion`) VALUES (16,'13a318dbf96d6245b9dbb8391384e5e33ee100370accc55dbe45f92c2718d4f0','2026-11-27 12:00:00.000000','2026-11-26 01:14:38.167703','2026-11-27',0x00,'iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACLklEQVR4Xu2YMY7CMBREP6JwyRFyE3IxJJC4mHMTH4HSRYR3ZrzsxqxEPVrlF5DYr/C35o+/E+1z5HgfeYsd6LEDPXagx38CAjHViMvUnqc1Ym4rh65WQGptnWJ+XAJPd/JA28MMyBip59M6taXdomU8xcERQBbHUs/Y4AhbgFKYUj4hi+VxMQSoh7RID5z7qwcDQJVF4PdnrCwH4BUr9/te0vP0M+QDYMVY9gFFVQ+SQrtDvqJ8gPTEtqqoErOAFI4NRuAFyN5fooUynhTtshWtAcAESuJTo9sjAXjUrDcjgJUFI42o86MbKeXhBWCDj6WxnmSkoKCHvBWtAyABkJKRJs6lrR4cgIbKKtjqa2nUQ6e2bu8AVNoTthq7DI8veKUezAD8IYtvj7oFe5E26MEBkB609qq165W8E4BhVBZUwP2+q2uKoQNxAOJMKfC0lAqqPGpoUQyAtHBOHRz1wKIqox4MAM2BksffJsyhV8rbNA2ARmdSX8SbGnq5QGUNJmYAsIPDrYL7zXriMcrwAvoZlKkHnpvSw9hwOgCUAo50XcyhB3hUDHqwAHLAo5QFKovy7al4AYuukxhmfzx1NQy9nAGgCKlU+bBDGrpiB4CL7llokMrgJeNqBaR+3UUbwnOzSAp+APWa2BVLBWg+4k0wNgCLSpUPKai8HAHaJy2fbv/9Ac4KoB7YdeKNF3O51eBRBsCrstjLAa1z0/dgL+BD7ECPHeixAz12oEf+AqTaR0SE/rYdAAAAAElFTkSuQmCC',22);
INSERT INTO `codigoqr` (`id`, `codigoHash`, `fechaExpiracion`, `fechaGeneracion`, `fechaValida`, `fueUsado`, `qrImagenBase64`, `idInscripcion`) VALUES (17,'3784cecc2883a14d95740b5531e033e892e654ee35c35c0545431d147fdacfcc','2026-11-28 12:00:00.000000','2026-11-26 01:14:38.210745','2026-11-28',0x00,'iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACJUlEQVR4Xu2YQW6rUAxFHWXAkCWwk7KxSCCxsWQnbwkZMkDxv8duo4ZWncb6wgMCjzPA1vW1FfO/42r7k10cQMYBZBxAxv8EmGJYP3r37tFvZqNvHE2lgM59G3RZWne7n+Evg/u9GHDVyapjA2jdtd8GO1UEbNQ7O+lxtbKASwq6ZCqXgkDo4XaflIX0QNGHXwTzXiA6K779efml9d4MZDz6+FF7fd4RdQCjqagypZ5cyl1aWFYlQAnEtyPaftaRROG3eFMH6BwVOB4f/fRAtLcXVb8fUFkXXdIDZrW/Gk1ziSgFbHz2ua0j9mQMTyy1EmBk4QwiTaMF6sxjLWA9+Zx7Rxd65R2+WgrQSJoaKm0CbPDUcDFgJQGa/ulRXz1WCNDyoSzQg+Q72089VABiuK+ne+5y6VFyg6kUsOY08vAAM7YmKl8NyDXpSw/hUd83kBLAB5311AMJ8MirQgAehdEzjeZ0UyyhFjBmgZ01ZEG0Uu6LHioAKnDqIZSxIoadHt4PMMibs8t1SgDLn3YbaQFAHjWzyy14wAx1wQOmWoBUmv9uSLS6k3IZ88UArZmDkwXybamH77tcBSACj6fzSYVGG4sBfHT8XdD0sOAGF0QxlQI+h3sunGZhT/UAqqzazhZzUxNqL5gyQOxFki9LPL5aEaDeeqfVXZ0l3w++EoAe6CdGeu5yw8vcrADo0NADbo8edMdZLeCPOICMA8g4gIwDyLj+Azp9RBpBtlvfAAAAAElFTkSuQmCC',22);
INSERT INTO `codigoqr` (`id`, `codigoHash`, `fechaExpiracion`, `fechaGeneracion`, `fechaValida`, `fueUsado`, `qrImagenBase64`, `idInscripcion`) VALUES (18,'2d3bc811f039587c6dd0748eb2900df976fa1badbd88eeed8d56505cc4353c0c','2026-11-09 12:00:00.000000','2026-11-28 12:16:02.144268','2026-11-09',0x00,'iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACi0lEQVR4Xu2YQa7iQAxEjVhkmSPkJuRikUDiYuEmfYQss0DxVJXJwPClv6U0ohchmLeIm3LZncjf1xzvkbf1BWp9gVouwD2wzm09LOeM6K/Z3fKaDA5GAD6XKWJEuMODtzgg1tUPPkAggdbdlmOup5iGdVxi6GbcmQFTYIOTWdwD0XM6AucWfPZkKqAuP7L4OFB6OEG5uki+/+jBAGARTQP08Hp5L70PA/tieI3+wp0/7kEXAFkcIAUWFTygNn2K9QS38gGypf77rc+2ykjn/tpw2fVgAdCZkAUVkAyz0Bj+m4UBIGdHDzr1F+wys8glAllcBitgkx+VR6H8I+T7VK4RgAvdHiqQh27IRx7gA1C0y7ExDI/vM+mm3Pl8ZGEBJJ0pqhtt+A1uDw84vKraAaBz7huMvqTRjqn4ALCimfbEoi/7nFleN/7gA4SKCpEL5auk0JyeW+0C6Au75czKHzl/ssZ8ADYiCCA1cG7oRiuL6sWjLADYu+yJRkqPx6wZtKxdDxZAY9ErlYc9cQyBHrhcAFXWHUcf3NUsN743988DqYGdCTxmObbR0FTiA6iy8Owho2I98WAOS3UCIFoUfcsNUoUHIJ8Dq60GOhtgr3dkERSFLFVu4ARQpXv5o8Y0utNNjQDoAU9MI71Wh392KCOAszCcU2EYAcuLCWj5ABgupQKYEixVU1PTCzgngK+woirrtp95g2OID6DFQyQ+olo6t39+Oq0BAAHUexiKVqPnmOrw5zQCBtlnx/PFSlRGpUJzAuq/Z4QH80YN17sZNyDkTCkV0E1h/k+PsgHYKCmFZMuUPLh8gORbVs1yoVlOvM5sPoAqi++JcDfW1zoJGQG/ri9Q6wvU+k+AP05To62VCVleAAAAAElFTkSuQmCC',12);
INSERT INTO `codigoqr` (`id`, `codigoHash`, `fechaExpiracion`, `fechaGeneracion`, `fechaValida`, `fueUsado`, `qrImagenBase64`, `idInscripcion`) VALUES (19,'90cf256bb397ceb450bec28ec78ce6d9643d0345e149509aae5698c1f529b016','2026-11-10 12:00:00.000000','2026-11-28 12:16:02.214730','2026-11-10',0x00,'iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACkElEQVR4Xu2YQY6rQAxEHWXBkiNwk3AxJJByscxNOEKWLFA89WzIZPKl2WJ9pRckNG/RtlzV7jb/e9zsfeZtfIAcHyBHFWA1jdH9y9duubRXb7786kx2hQD93gdbep+65tH6bKf70DX5oQ6gmdH1sG6xVqEEerOhGqBlk2Ct3WfnW0VgVD0oiniIEloNiHpobpTCxVQZ/9RDAQARkerI9/54l97BwDasJ+nWTlke22wVQFFsolKqeyU9841bFQI608u8xLTpHxqbVR4/BXM8IL0/bAQwc6aXU6Z5j6IGECpKo7/YWUZ139BCgBNAx3TH5ql825mgxj2KCsC8oKfN7e+K4hGvIa8qwIqU8COikJvSfAwYKaMK4Fo7BUoUKt+hw+0FPeVfAUBKmvEHyleqZ32U0Hr20jKA5L9TXXiU8q3KoP+sBGjtA6KakNfoEZSM6tWjjgZYLKInCvLtajijRvYoKgC8pD1dUf41eiWdNGSpdYDVwj53+U88YvN8hlkCUAdy5ugTm+cQTbLM9en2FQCaI9Wr9E6bSS/Hv6iMOoAymh1Im5W79XI9mS8DxKAhFhXxZPnGmagMsLLiMw2dqXwpBXq5JU5vZQC9qGvnwZakeCSqCbUxygCYkgLA8tFTxvNr3zweiGV7diC0cdbEv3CrQoDFbuRKcJ7O45WurhJAV7ytXUbgUcN28pdergRgXHGksjaPMlrjOkCMlcs2de25petVn95M7FBg3VccN4IYAUavoEYvBOib7DN7TdDcNymPSkBIKYo2LjuyHribqQdkL0cV4AHa6988qgDAPZGzuWcboqBe3L4CwG5k+92g8q2itV/XbgWAUBa3L0nhVuPrmbcC8Of4ADk+QI7/BPgGNBZ8B7LtxUIAAAAASUVORK5CYII=',12);
INSERT INTO `codigoqr` (`id`, `codigoHash`, `fechaExpiracion`, `fechaGeneracion`, `fechaValida`, `fueUsado`, `qrImagenBase64`, `idInscripcion`) VALUES (20,'8419f92cc9c96beacf75fe47dd07061617b8e66a5d3ca0e0dd213276f12ba8a1','2026-11-11 12:00:00.000000','2026-11-28 12:16:02.268726','2026-11-11',0x00,'iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAAClUlEQVR4Xu2YQa6zMAyEXbFgyRG4SbkYEki9GL1JjsCSBcL/jA0tf5/0toyemgWF9FvE1mTsxPz3MdnnzMf4Ajm+QA4VYDWModRPX1u7+cPx9nBOtkIAfufe8r+pcV9umKvzDx3AbvOAtePhW4PPbra2nqxXA/p26Zjgbh4KZsELAkOJtfvTR2Z5/BHF5UDowZHqstwh36VDUD8Fcy3ATYSZJ6dfj8+tdzFwjJyGaGsE1e6TKgCiuM1YM7NM+fKtt+XePLQArN18wiOmaaQFbnXWw9WAl3rjft+sKknB/JnmIwoFAFHcuWJ4qJHyffufU3054A4BVAVSNXoUo2jGlkYgBcR0qsDnKpMetV4HyASXI8Ewf+ws9iIcOoB1UC48qkJxh30urFDRKykBiKLnw4xtSDG2dic9iADcRZHbtE8GULPM6wB+rJh62Bp8Gt3+rQcNAG6PZXNTYaJydHVODR96kAD4w64YL4hiZF16RSYDRI3EC42UykCvaWkEQgBOPexADGtPe4r+fTuFeT2wxiEte2FjNWLXBKM6m9jlAFK9OxP307uXQ76VgFCBUarw/ZEVnh5FecgAbJN4KpsQB5Q7sDXOh+sAWHvqtQlnwvkCRm/sSl5hCgBwTnoot//CkpkVvntHIQDE0eJRUgU0UjYf7ECgDB0gbw+4dpZ55z3CwBsjDiGAzhRRgOKNzMyG6W1iEgA9yvd8Hx5lvFHQAWKsLEQ9u3bKF5/4SwlYc8X1fr4IPbC4ByoDtGGf0cstRKOCpjyEAOysmOHpF6KAhhHZqRzoAHkwn1jStzgEcbepAUajR3Ffow3Zd5sQ4LwMjJ21GHuR6OV4fS0EYP3RvFEFjILx+H9n3uuBX8cXyPEFcvwR4B/8wUcevMSjnQAAAABJRU5ErkJggg==',12);
INSERT INTO `codigoqr` (`id`, `codigoHash`, `fechaExpiracion`, `fechaGeneracion`, `fechaValida`, `fueUsado`, `qrImagenBase64`, `idInscripcion`) VALUES (21,'59fe97ecc46b0f6f0f0b600b29d47d840c845e32dd3b7769ede9414c5e113644','2026-11-12 12:00:00.000000','2026-11-28 12:16:02.311735','2026-11-12',0x00,'iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAAClklEQVR4Xu2ZQW6DUAxEHf0FS47ATcLFkEDKxeAmHIElCxR3ZkxCmkjdYlXxgsLPi4R/7fH81vzvGO195S2+QMQXiMgCbIbo3dql9/Va3+Zq8ptzsUkE4OfS2dpiuZpIXbBWxQd5ALtoeekaH2s8tos11WhdNqDDDbPAdcZq7xmBHlWwmPnEBNyHjyxOB1QPFd/drtbPK3f+s2DOBdhEXYMsXi/vrXcysAeafmtWqweVR7OvZgGQxQWloF1GU3W8gxpArRIBaCU01YyVzZAFhQqP1Yh88gCbfvcs2jL73VQKPb/EyAJQlGplcZuNWXi0f50L0GtXDnnyCY9Ckc+zsxIA6iePkS4Km27Y7/oQsfMB99U4g/Da5txg9hgrl5EGmMNyMAsVLdS+RFJ5AHzGZb/XA54wQVUeK1PJAzjNGyqX0zI6S5VB8c8DhEaxqW40Rz3LA5J/ednqDEB1h9BjpPeoB2RBEz87hSoP4FwpGkRoKkmq5qYVTwTMOFpweFJIOS0h9Nz0Q6MyACyAgqLlHfuJNsmo+54H2PiAym1dur/RyxV227NoEwAeg4gJ0LU/vdwxWFMAmpsclIZUhl0I6N/zAFL7wnt4OWoAUOcR+NFZGQAKPV5brjg0fvKBNfLUqBSApmV4uZGujl5kpW7lAdBPrT+8nCa87l7PFykAejnaYKNh55jvlM+RRQJANlPvDqr3lWfKihM0E8AC4ITnLuszOZDf7X8yoMBxV14uRroyexHS8wHIJ/8O8yhVzPqrJvxRDxmARu2PLIzl28UEjfJIBDwsh7zcYKRYD9z0bMAupIVCte93OiBOQi0ubH+eLhl5ACSwVwG9SJgP/SMgERCdxQttkh5L+OM8wJ/xBSK+QMQ/AX4ATbyVekTwaNUAAAAASUVORK5CYII=',12);
INSERT INTO `codigoqr` (`id`, `codigoHash`, `fechaExpiracion`, `fechaGeneracion`, `fechaValida`, `fueUsado`, `qrImagenBase64`, `idInscripcion`) VALUES (22,'8682ee2bd1bdb7734f1587b77cde28503efa26fcef406506c503881a08818580','2026-11-28 18:17:00.000000','2026-11-28 12:21:21.408312','2026-11-28',0x01,'iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACoklEQVR4Xu2YQY6DMAxFjWaRJUfITcrFkILUi9Gb5AgsWSA8/zuUdjrSbPs1qhcUwlvErv3tYP63zfa68mIfoNkHaKYCbAYr1bqluFl/9XTzq3MxCwH4XUbD8pTTDnS1fsupvdABmgPdMub1YmO2YbGcZtyJASNuEGDs3StWiysCpaYb9u68gJp+efF2IPLBLtg7Q23rgKD/yAcBgEWElRuXz8tr6b0ZuBuXo6iMXhyLKgC86BYz3/vNVt5ZxPsCtRICsuEh6qna4NdKIa1p7qcsBFjy5YsALnAlr90R59NNASCywHDxmvYIMIVg7h+lJwAwAahMWKYDaEn25b7zIgTAAfz3bOlBwZUJqfvkhQKAyi/YNqm5dw4f0KjBaSoAf7BjyGcEGELVIYdRWcwMGaDCC1ZWz8pHBzWOduhLRQngmHloPOWztszgaKcE3OcOLO/IB4Sa8Y43KgAqa/DJYsxcObozyhX8U+m9HQhRKkeAIaTxyIGp3N2UALwNxPDC2S1Do9JD7RUAtiTYytGYw0cbkkOtdABnS5+onCgv1ljzh5FXAtg3jQlQn2e5x1QsAaDUo3mizQ9UpqZRMRrrAM5TWYpZzqHxMTCxL7kQgFJnFc2c5ZjDiboKV87SUwCiR9ZDSJEUCWPcz8b6fmCL80+OT0QhTx5fZB59UwKILwWGvVvIJ5tTYfM8vZAA0DfdDy+Qvuz1OGKeGqUBGA8U0TLbO2qUcTTWAcI2ns7RjS5x9GFRURJ0gC12TBKpym7JqSkky4WATPmEPEE5VwY4OmiUlxIQUY5GFB87SDHyDy90gDbLoaUjfUNc7cULAcB4oEAqcJLHI9SApgPAgZHyObZZjs0J1JNGCQBRWTxJbhyT4rFwvitCwJ/2AZp9gGb/BPgGrRRS+Vc31cAAAAAASUVORK5CYII=',26);
INSERT INTO `codigoqr` (`id`, `codigoHash`, `fechaExpiracion`, `fechaGeneracion`, `fechaValida`, `fueUsado`, `qrImagenBase64`, `idInscripcion`) VALUES (23,'94c91045feb2e8774a8d36ef5831de4b8572da60faeaf048ec4066e735018620','2026-12-01 09:50:00.000000','2026-12-01 08:04:52.976141','2026-12-01',0x00,'iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACkklEQVR4Xu2YQa6jMBBEO2LBkiP4JuRilojExchNfASWLBA9VW3IMMzobymN4gVJzFvQVnV1BfOf12TXncv6AnV9gbpUgNWwhtJOuCx990r+nhvnZhIC8DnnZL01xafOca9bU1tv6AD2mAdHAV7ajffe+ImishqQzZ6zpeXhpHBPEcBju4+4gMJ5j39VcTtAPdih1zj0fwjmZoBNlKmC8+XaejcDdRVIAQe82eBQxnBsqwCo4jGbQQBofxRgFC1PfhQCsGrTU74wqpAvfJXykAGis4zkC00Po1quRy0BLE/cI5UWyhd62H1fCYAzDcUoWnvilBfDvaWHfJUAf/sLX8JD0fR0U2i4O5mYAMB+L7T8Et+iAP78VCEBMHLgXoYeulAGxihPXgfwmJFGFbCKHOZvJz1IAPQjuGnP7Wc8O30fGkk6QLh9Zi5C028MnEx1DEwuBCRnF+2lQA8LPaqlr+oAUAFOmdtGI/DwUNRz0oMCABXwezcyEMOe6FbRbUKA8w9F8WNuOufmeSRJABHjkJDYVBsSCOeSR7QTAhgzc0JT4aiZ5Q6PgjxkgNVq09MD4KZjZDkef1YCUgR2Dz1wO/QAvnEhgDMS6832x3k7o505Q7IOwJEEAbQULU+ZWQ6Af6pQAFZOS64w0jmyXEN52F6FBJD4xAX9hATX19daa7zscCUg0saR5cJXjSf/EYwGMNE+jcP9k+V4EQJirfy7O1CvoVwUMEkBa33imuWwEI1jgtrJo+4H8LBwznZD0+/DnXsxRoWAmoqj/VkU3HRlUh70gHjssKc2Xq/zvOUAZs0U76sPeVzLvBeAHjLnesPA1DBwGib8n4K5G9g7K0Tr1aP4Pvh3FQLAj+sL1PUF6vpPgF8MNWISXD7yrAAAAABJRU5ErkJggg==',29);

SET FOREIGN_KEY_CHECKS = 1;

-- Fin del script
