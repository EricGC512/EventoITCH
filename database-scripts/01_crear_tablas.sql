-- =====================================================================
-- EventoITCH · Script de creación de la base de datos tspproyecto
-- Autor: Eric Guevara Catarino · Temas Selectos de Programación Web
-- Motor: MySQL 8.4 (también funciona en MySQL 8.0 y 9.x)
--
-- Solo crea la estructura (DDL): base de datos, 16 tablas, llaves
-- primarias, llaves foráneas e índices. No trae datos; los datos
-- iniciales están en 02_datos_iniciales.sql.
--
-- Las tablas se crean en orden: primero las que no dependen de otra
-- y al final las que tienen llaves foráneas hacia las anteriores.
--
-- El microservicio clima-servicio NO tiene base de datos propia:
-- consulta la API de Open-Meteo y le regresa el pronóstico a EventoITCH,
-- que lo guarda en la tabla clima.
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
