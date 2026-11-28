-- MySQL dump 10.13  Distrib 9.6.0, for Win64 (x86_64)
--
-- Host: localhost    Database: tspproyecto_doc
-- ------------------------------------------------------
-- Server version	9.6.0

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;
SET @MYSQLDUMP_TEMP_LOG_BIN = @@SESSION.SQL_LOG_BIN;
SET @@SESSION.SQL_LOG_BIN= 0;

--
-- GTID state at the beginning of the backup 
--

SET @@GLOBAL.GTID_PURGED=/*!80000 '+'*/ '3a486a32-f964-11f0-a921-74d4ddc7cf04:1-1708';

--
-- Table structure for table `agenda`
--

DROP TABLE IF EXISTS `agenda`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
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
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `agenda`
--

LOCK TABLES `agenda` WRITE;
/*!40000 ALTER TABLE `agenda` DISABLE KEYS */;
INSERT INTO `agenda` VALUES (4,'OCUPADO','11:30:00','10:30:00',2,'2026-12-31','2026-12-31',4,_binary '\0'),(5,'OCUPADO','12:00:00','11:00:00',1,'2026-11-12','2026-11-12',2,_binary '\0'),(6,'DISPONIBLE','20:00:00','11:00:00',5,'2026-11-14','2026-11-16',5,_binary ''),(7,'DISPONIBLE','12:00:00','11:00:00',4,'2027-12-07','2027-12-07',3,_binary '\0'),(10,'DISPONIBLE','14:00:00','10:00:00',2,'2026-11-15','2026-11-16',7,_binary ''),(11,'OCUPADO','14:00:00','10:00:00',2,'2026-12-10','2026-12-13',8,_binary ''),(12,'OCUPADO','13:35:00','13:20:00',1,'2026-11-14','2026-11-14',9,_binary ''),(13,'OCUPADO','15:00:00','13:00:00',4,'2026-12-12','2026-12-14',10,_binary ''),(14,'OCUPADO','23:59:00','22:31:00',3,'2026-11-17','2026-11-17',11,_binary '\0'),(15,'OCUPADO','12:00:00','10:00:00',5,'2026-11-09','2026-11-12',12,_binary '\0'),(16,'OCUPADO','10:00:00','08:00:00',2,'2026-11-06','2026-11-09',13,_binary '\0'),(17,'OCUPADO','23:59:00','20:00:00',4,'2026-11-23','2026-11-23',14,_binary '\0'),(18,'OCUPADO','18:00:00','16:00:00',3,'2026-11-25','2026-11-27',15,_binary '\0'),(19,'OCUPADO','14:00:00','12:00:00',1,'2026-11-28','2026-12-01',16,_binary '');
/*!40000 ALTER TABLE `agenda` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `asistencia`
--

DROP TABLE IF EXISTS `asistencia`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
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
) ENGINE=InnoDB AUTO_INCREMENT=53 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `asistencia`
--

LOCK TABLES `asistencia` WRITE;
/*!40000 ALTER TABLE `asistencia` DISABLE KEYS */;
INSERT INTO `asistencia` VALUES (1,_binary '','2026-11-14 13:07:29.844463','QR',2,9,9),(2,_binary '','2026-11-14 13:07:32.561446','MANUAL',7,9,10),(3,_binary '','2026-11-17 22:19:40.361222','MANUAL',9,11,17),(4,_binary '','2026-11-17 22:19:42.453255','MANUAL',10,11,18),(5,_binary '','2026-11-17 22:19:42.463536','MANUAL',11,11,19),(6,_binary '','2026-11-17 22:19:42.471509','MANUAL',12,11,20),(7,_binary '','2026-11-17 22:19:42.481590','MANUAL',13,11,21),(8,_binary '','2026-11-17 22:19:42.491298','MANUAL',14,11,22),(9,_binary '','2026-11-17 22:19:42.501001','MANUAL',15,11,23),(10,_binary '','2026-11-17 22:19:42.513731','MANUAL',16,11,24),(11,_binary '','2026-11-09 09:41:12.000000','QR',2,12,27),(12,_binary '','2026-11-10 09:52:30.000000','QR',2,12,27),(13,_binary '','2026-11-11 10:03:05.000000','MANUAL',2,12,27),(14,_binary '','2026-11-12 09:48:44.000000','QR',2,12,27),(15,_binary '','2026-11-09 09:45:10.000000','QR',3,12,28),(16,_binary '','2026-11-10 10:15:00.000000','QR',3,12,28),(17,_binary '','2026-11-12 09:58:20.000000','MANUAL',3,12,28),(18,_binary '','2026-11-09 09:50:00.000000','QR',4,12,29),(19,_binary '','2026-11-11 10:20:31.000000','QR',4,12,29),(20,_binary '','2026-11-09 09:40:00.000000','QR',5,12,30),(21,_binary '','2026-11-10 09:44:00.000000','QR',5,12,30),(22,_binary '','2026-11-11 09:59:00.000000','MANUAL',5,12,30),(23,_binary '','2026-11-12 09:42:00.000000','QR',5,12,30),(24,_binary '','2026-11-10 09:55:00.000000','QR',7,12,32),(25,_binary '','2026-11-11 09:57:00.000000','QR',7,12,32),(26,_binary '','2026-11-12 10:01:00.000000','MANUAL',7,12,32),(42,_binary '','2026-11-06 07:40:00.000000','QR',2,13,34),(43,_binary '','2026-11-09 07:45:00.000000','QR',2,13,34),(44,_binary '','2026-11-06 07:50:00.000000','MANUAL',3,13,35),(45,_binary '','2026-11-06 07:35:00.000000','QR',8,13,36),(46,_binary '','2026-11-09 07:38:00.000000','QR',8,13,36),(49,_binary '','2026-11-23 21:20:56.772427','MANUAL',4,14,39),(50,_binary '','2026-11-10 10:00:00.000000','MANUAL',6,12,31),(51,_binary '','2026-11-23 21:23:34.797649','QR',3,14,38),(52,_binary '','2026-11-23 21:26:45.147575','QR',2,14,37);
/*!40000 ALTER TABLE `asistencia` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `autenticacion`
--

DROP TABLE IF EXISTS `autenticacion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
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
) ENGINE=InnoDB AUTO_INCREMENT=33 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `autenticacion`
--

LOCK TABLES `autenticacion` WRITE;
/*!40000 ALTER TABLE `autenticacion` DISABLE KEYS */;
INSERT INTO `autenticacion` VALUES (1,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu','2026-11-23 21:26:56.911683','MARL850312AB1',4,1),(2,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu','2026-11-23 21:26:44.038396','23520101',1,2),(3,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu','2026-11-23 21:23:34.791651','23520102',1,3),(4,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'23520103',1,4),(5,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'23520104',1,5),(6,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu','2026-11-23 21:26:49.124466','23520105',1,6),(7,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu','2026-11-23 21:26:53.958230','DOC00001',2,7),(8,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'NAOP900215XY3',5,8),(9,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'23520106',1,9),(10,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'23520107',1,10),(11,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'23520108',1,11),(12,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'23520109',1,12),(13,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'23520110',1,13),(14,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'23520111',1,14),(15,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'23520112',1,15),(16,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'23520113',1,16),(17,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'23520114',1,17),(18,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'23520115',1,18),(19,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'23520116',1,19),(20,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'23520117',1,20),(21,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu','2026-11-23 21:27:07.138652','ADMIN001',3,21),(22,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'ORGA0002',4,22),(32,'$2a$10$I7a5Cd/1fbA3mR7ELLCX5ex05MZGPCS1ANQAPitThkSjKEWiZygOi','2026-11-23 21:26:51.805493','PRUE900101AB1',5,23);
/*!40000 ALTER TABLE `autenticacion` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `categoria`
--

DROP TABLE IF EXISTS `categoria`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `categoria` (
  `id` int NOT NULL AUTO_INCREMENT,
  `colorIdentificador` varchar(255) DEFAULT NULL,
  `descripcion` varchar(255) DEFAULT NULL,
  `estatus` int DEFAULT NULL,
  `nombre` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `categoria`
--

LOCK TABLES `categoria` WRITE;
/*!40000 ALTER TABLE `categoria` DISABLE KEYS */;
INSERT INTO `categoria` VALUES (1,'#0646ac','Ven y se tu mismo ',1,'Arte'),(2,'#36ddab','Ven a cantar',1,'Música'),(3,'#ff1900','Demuestra tus habilidades para ser gamer ',1,'Videojuegos'),(4,'#1ee65a','Realiza experimentos con cuidado ',1,'Experimentos de fisica'),(5,'#a96df3','Construcción ',0,'Ingeniería Civil'),(6,'#f39c12','Torneos y actividades deportivas',1,'Deportivo'),(7,'#6f42c1','Talleres y cursos de tecnologia',1,'Tecnologico');
/*!40000 ALTER TABLE `categoria` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `clima`
--

DROP TABLE IF EXISTS `clima`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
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
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `clima`
--

LOCK TABLES `clima` WRITE;
/*!40000 ALTER TABLE `clima` DISABLE KEYS */;
INSERT INTO `clima` VALUES (1,_binary '','Chilpancingo de los Bravo','Llovizna','2026-11-23 21:19:02.816512','2026-11-25',17.5515,-99.5006,97,26.7,9.8,15),(2,_binary '','Chilpancingo de los Bravo','Llovizna','2026-11-23 21:19:02.843152','2026-11-26',17.5515,-99.5006,99,26.8,6.3,15),(3,_binary '','Chilpancingo de los Bravo','Chubascos','2026-11-23 21:19:02.854152','2026-11-27',17.5515,-99.5006,96,22.7,9.8,15);
/*!40000 ALTER TABLE `clima` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `codigoqr`
--

DROP TABLE IF EXISTS `codigoqr`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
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
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `codigoqr`
--

LOCK TABLES `codigoqr` WRITE;
/*!40000 ALTER TABLE `codigoqr` DISABLE KEYS */;
INSERT INTO `codigoqr` VALUES (1,'a9193dfd6fb70b96f01250f0caafbbb4f504d6c310d1761860e2b63ac384b68a','2026-11-15 14:00:00.000000','2026-11-14 12:57:55.534062','2026-11-15',_binary '\0','iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACN0lEQVR4Xu2YQY6DMAxFXbHIskfITeBilUDiYvQmHIFlFgjP/w6aaTqjrr9GeJGhnleJpN/2B/PPsdh75i0uoMYF1LiAGv8JMEQu/X3PSHRrGXxnapQCkvuebdiQHLZHxp9Hdt/EgAWZckMmPX1efcF+jB/lAOvv82o45VxMFvCDC/WQnjxvOYB6QHpcI/2HHgQAZIzA42dhSguocdx3c4iWV99JHQB3jNu+eYgWH3mFlqUFlJ5SPXDeSBhSW+fYjxaApjRFj1qxQA9RY88X0SoA5cYFKl0TUIoCPWqoX9UBehwwNhAjk/KAfI1fUgKSsz1xuCfqoQzUw/IiWgUgBiWkyq2g/BP/x74qBRgqCxn3tfYop3Kbbq8AMCCFmSOJI5NejsNJDBh5jaI/YEN+60EBKLSZWFD+/BheBNU2SgHIsPIBeNgk7McaB6IAoGlOOG700GifNJxUiBZwGvZTFBYtq21iAkDMILpO7gLlv0C5KXghgINoxdlypPvE4Y7KetWDBrDBIXntUbAhFEOjBwUAI9OZjh41VT20jlQASEw7d5E4jdijrNGDBMCl1LPdYoLWrWgBdCDwcmHo0OhDDY2XEwAiqjni3AyH1LhiBYA3Td8x0ybtnKDxkDFKAeyh58si9FAPKegBGEQZB9ydPYqPG2+CUQEO+nc2As76TJOsB+C2J4vyR2V13MqoBcQbrYPPvHy+CL6ZmwoAf/6c2O3pOuM9zGnnhYAPcQE1LqDGBdS4gBrLF0XYXAxvMLrxAAAAAElFTkSuQmCC',1),(2,'b1f5b0430366fee648cbd2d26fe047c7018648c539c89e877112cbdc48f23cbe','2026-11-16 14:00:00.000000','2026-11-14 12:57:55.584557','2026-11-16',_binary '\0','iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACNElEQVR4Xu2YQW6DQBAEB3HgyBP4SfiYJZD8MfjJPoEjB8Ske8axDIl8dStiDois67C76entxfx9TXYeOdUFZF1A1gVk/SfAUN361bo3ezua9b5xaJACGvets2q5WTMvA/lb576IARNGVgybz4t1zdQGLwhYv9RuFf5cTRZwSAEP7DP2+yYIUA/N7F6cb9z07rdgPgxEZ8Xcn49jZykAWbsNBQN1gQc8B3UAY1NBAD+irfxewrKkAIzQQ7eHaB2oz/xFCMCMR7S/j2H0XbNTtLRULQAqyH7aLRawkWfpANhqOidV0C/0/RbnJpWhBDhbyb6wCpxG9xK+79OLaBWANVTgi3HuGymY60EPAgAEmnowrAc95nTTV7dXADDjWMAdyqAeKma5w7kpAHDuNHp21p96UADWigkOAig0qvQoWMIgBTj7yRkzncplarJDAlEAeBoZllKXdKvwqMP9QgCIVURgp9sXLoCLil9kAONphFUMBakT0Tj5Y9j7OEC3L+x8SCHzOzrrIBgBICNHdD6daaUYToIRAJxXi4dHjcxywzFwagDweOxtTT1s4VH0gEEL4NXikYtAIcvlUsQASJVNBaPyaDTUa5ZTAKKMZxAexu8ceOvFAE46UzF3uYtozO2XAuLrAU5znJZTZrkhNKIFsPMxHEuJO5GdBCMD8JLh7PzMSrMkwM5fmTWxBLxRw1IA9cBpM4bEuR6+qgXw388PmKGCvP1yTAt4UxeQdQFZF5B1AVnTN1XlCxxOqpnFAAAAAElFTkSuQmCC',1),(3,'94595c13f91501d910df163d6aa8d90bdccfeddd8731a661ceadf6013db2af9a','2026-12-10 14:00:00.000000','2026-11-14 13:07:23.597735','2026-12-10',_binary '\0','iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACM0lEQVR4Xu2YTa7CMAyEXbHIkiP0JvRiSEXiYuEmPUKXWSD8Zuz3Q4rEltFTvaio+yHV0WTs1Px9VNtmNrEDGTuQsQMZ/wkwxNhOx3tczCa/MzVLAcX9PiJ9sXJbD+TPo/sqBlRk2rDOi99AeUU9NigCdjpelzY5V14W8Acu+GXmt/UsCFAPkIJZceihvepBAMCbG4Hz34UpLSDjcfQUbcGvn9AB8MZ47WE9LDbgtg0O+Z6C0gHKLTM0UvsWBerRAmjvI5TrC9BL7jFsr1kKaFxgbKXwAMo3zZ+hA+CZGdzeKIoZ25/NM/+kA4TR5356HC9o7tRDfVa1AjCwW0Kq1MM1n5VOMAJACpR9CWlQVEZ5dnsNAFU0lhJSRVHUgxhgJ8OEVNmDKoTbXvUgAEQB0S2xvfCMHgVLnaUAY/spSHPWhJGylH4CEQAg0JhADPYJvaZH9eeLzwONNyUEUOlWziG+04MA8L2zmHb2zaBCw0IADhRXTkh3Q/pAZUC5/VT8eQBLjTPvxOY5oRTevujh4wA9ni3dKQqUQj1sBk4BACrA+QxL/etRXPRZC3jA7ZlZiI6h4a5vagCxwNxe0EPIo5/lFICIUCn0EM1p5jivBfClOavTqDDLheVz+aWAwq8HHOgwGgMNe9IDctbkmXLCbZwpe8GoABjoQFU+w6KTFwQ4hvDZlTvrsHSznAQQX7To8eH7wW9muc8DXF4AqQdYPkux576pALyJHcjYgYwdyNiBjPoF3BU7fZQZ7bkAAAAASUVORK5CYII=',4),(4,'bf840998a729703459aa42b2b5d547f990cce8917dbac82f7bd2fd4881267efe','2026-12-11 14:00:00.000000','2026-11-14 13:07:23.606734','2026-12-11',_binary '\0','iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACOElEQVR4Xu2YQY6jUAxEjVj8ZY7ATcLFIoHExeAm/wgsWaB4quwoAmbU2y6N8KITOW+Bf5fL/pj/HLNdM5e4gYwbyLiBjP8JMES3PR9j5+/HaNb7ztQgBRT3vbNmHWp828xenfsqBszIbPbg99W6Mj+S1wOsX9u6Nc6TlwUghb0rb+jAl/UlCFAFZfEJekDa/taDABCdVfjs3z/nzlIAvlFxyq2Xd8g3QgfAE+Oxm9VsowdAuVOFZYkBPdPMoIDdIIrWfeEvSkBDI+19tK33yf1N0S5H0SoAIdBQAUYSeyx4hhDQ0JR6qgDpCt/H3KSlKgE+o4DtiQOGpSJ66oE5JSBMiSOTeti7+K0c9aAA4KOt9mRTzdSD002Pbi8BcIPDx/j1KOpBDIAz0TnRXihl/JceBIBciDGNKic8eMg3eCWAg7KiqYaoh1uT2XlFEQAQYUpjOlN61GUD+XUAuxztExkcsHFuDvUsGAEg0hyeVjjS4QFTnrwSYBBojc6PuYnhjs466kEBwFGPXWxw4Uwba7KLHn4dCKmWz01oTD2cF04BgJdcSCE9CiMJHmUnPUgAscYt1EPcL0BFKVoAprkV6jWX+FDDcZdTACLYXkhQD6jHT1uxAsCHxsKeNzVjKS+KYpACSrzH4ik7d6WwJz2AnR+7ZhywfcyfIQZ89IDOx/4e1zVFoOfblwbtjxLa3D+lAOqBZ1s5nOihlzdaCgD//ZRC3HkDnT6XdSHgh7iBjBvIuIGMG8iY/wCDiCHEuiMrRAAAAABJRU5ErkJggg==',4),(5,'d8aefbdb39f7802dd136bf794e484718e1d0e4de10a3d015bda16cbf92ca8cf9','2026-12-12 14:00:00.000000','2026-11-14 13:07:23.616247','2026-12-12',_binary '\0','iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACOUlEQVR4Xu2YQY6DMAxFjVhk2SNwk/ZilUDqxcpNcgSWLFA9/zmjqrSj2Y41wgsGkjdSnP58G8x/j7u9j7zFAbQ4gBYH0OI/AaYYdH8d1vNpM7v4xtCYCiju22CXZaw++81XE+q+JAMiATt5LfNiVu4n8V1GQFn0de2WQLMC/tBweZxupHJNCKCHMru22pn71EMCIE5WrP15+eHo/THQ4sHaZ4lC+/0czANoxVp2pznreOz8VuVWuYD1wm+PaJWKaWjpXW6VC5BeN7K4htHreLVNH5MBWrZSuZKAitMc5s9MIsCxd3n8ZCvOZEbxRBmZAM3F/eg6VJspn55/ygVEFvpzqxz/xpdXPaQA6Dtk9OpAoMLyeUwFxHmSFLB47bekEActF6DmrcejdHdGuR96SAKobqrCWxhBeNR6fqmbKYAoPzpZVZeei9muA8kAhHNKpRqnODWP2nUgCYBCoaR114D0QAJ1b2IJAJY8xHDhUXPyAHw1E0C3UenlTHrljHF508OfA1HXWwfXUde/IxdgZ5bNmxBZ1Nj0fUeaAKD5GNYL+z37RNepTX/VQwqA357XXeN1kv5zsl3dTAHwaua87q5U0KaGXS+XAIiIQlTC7emQ9l1xAoBF84nDeJq4C/mOqQDq+oC9Y599k0c+IE4+H7Po4HTy3/WQB6CXk3In3imngc8y+YD4ehC9nFLoSWXMBaAHDWOfslSH39XNDIDm6IqlB1XQMb7DMJYL+CUOoMUBtDiAFgfQ4v4Fej5Mikkx1oMAAAAASUVORK5CYII=',4),(6,'bfcfab014118a535e5d940277a5d534fe0355a5265b7cfdb0336710e899a021a','2026-12-13 14:00:00.000000','2026-11-14 13:07:23.623160','2026-12-13',_binary '\0','iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACNElEQVR4Xu2YPa7CQAyEjVJsmSPsTeBiSETiYslN9giUKRB+MzaCBBAto6e4CMnyFWtn/LMx/26jva682AakbUDaBqT9J8Bgdd737mXk/cGv/DlJAcX9WrE8WPFLR/5Y3S9iwIiVeceV6WLVxx58PKoB4UVQs8kCfoMAyq1HvKfLURCgHricepjf9SAARGbF3h+XD6n3YyAtQu0+VMT7sagDYMfY9g6ixcV93vm5RclSAiCArhV6AVfuovCJ/wgBZv1QUZ66hvTvkF4U7bQS7e8BxtazkN4MwJTFnyYEMI9SBTtkFgtpKkMJYFihUgQYSXVudqAexoVoFYB7jXdvodfC/8pSDwrAfOAFemgxJoGCP8tqrwAg1Yc6I8CM8skhBepBDECUz3AAcwdUgDHkXQ8CgO3RN5HvyCzMSpxFkF77ZWMVAOLdY+9QAbyoIYqXEUUA4Nxh+8z8E4s/9LA6XwgA9mxE1AMdaGs9CADOfMf13OIB8aaGF14oAFGjjN0Iv/CCzXOlBwUgZ+HoRqxM1MIHwfwYMA6X0TedzSn0sJ5IBQA4cK1wxdg8s0bZSg8iQGZ+e1BsnmJAnnlTD6hWYctZTgEIe1Ixta+mYgWAm648SXLuYAeNRFtmlgBQ+PVg5sc2jxpFKegBjHKJkxorEweSD4JRANjSawzxMStxkhcEIv0RamZWxzPRSQuIL1qeX7SMNZQddFmjBAC+/mo88/JoEXdc0wK+2AakbUDaBqRtQNr4B036BOGcQw6sAAAAAElFTkSuQmCC',4),(7,'e8d667f5b576fd5d9377bc26b8650c9957a5f51499d079bb36959cf953352459','2026-11-14 13:35:00.000000','2026-11-14 13:07:29.088812','2026-11-14',_binary '','iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACNElEQVR4Xu2YQa6DMAxEU7HIskfgJnAxJCpxsXCTHIEliwr/GYf2/1CpW0ZfeIGQeYskjMeGYN8jhWPmEBdQ4gJKXECJ/wQERIt7XLb7I4TenkyNUkA0e7ZIW8bdo8WzoTVbxICEzHoDFTc8jekO/qYIYBc4ZaZDkAVsowCoB5uXQRCgHuK8NNlm3K2fehAAoIFAYPi9MKUFvIO7eNAD3hkdACvGsm8UbYe1o8amvHZO6QBxu0+28pkliDba0hj2owXw5eMGon0ZFUQ7H0R7NoDKbzKYMXM/pbxo/loADhjLpgq4Cxop5SEHoKjc8jvsZ+2ph/RHtApA2CtrypGn7M/iQTDnA2XtGI5cGZAv3LRyewEAVUS3t8nQLcssUtq8EhCdYtHDPqccPvSgALAR8QYeypbkHlV8VQiAaBtb6VHmHpWQOE4gpwNGj2K3pB7QN92jqglEANjTr48gFlWuPUoAKLvoOSYZayzhvDEpj1IAjzVTqiH66A6jsqNgzgc69k2D2wf2TR76QQ8CQOS7D/5VQbd3PdQDpwLg3dLo8f3uUaHSgwTAU977JuZj99Wqb2oA/DTjBOJjZlHD31lOAfBgskVi4If5aPVULAD4M4jCMMuhr6O5DxTFKAVE/j1YMSHBo4hSCnpAmdrhoWxOqHxuqxKMDsBl0+2LB8ySQM+fRTxluH3DrYxaAPXgvy1dD0a+6psKAF8/dxECviRR+T7VVY1VAPgSF1DiAkpcQIkLKJF+AL1XDX5BlyewAAAAAElFTkSuQmCC',9);
/*!40000 ALTER TABLE `codigoqr` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `constancia`
--

DROP TABLE IF EXISTS `constancia`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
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
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `constancia`
--

LOCK TABLES `constancia` WRITE;
/*!40000 ALTER TABLE `constancia` DISABLE KEYS */;
INSERT INTO `constancia` VALUES (1,'2026-11-14 13:35:24.903405','ITCH-2026-00001','Constancia de participacion v1','ITCH-2026-00001.pdf',2,9),(2,'2026-11-14 13:35:25.046292','ITCH-2026-00002','Constancia de participacion v1','ITCH-2026-00002.pdf',7,9),(3,'2026-11-23 21:21:08.844593','ITCH-2026-00003','Constancia de participacion v1','ITCH-2026-00003.pdf',2,12),(4,'2026-11-23 21:21:09.004270','ITCH-2026-00004','Constancia de participacion v1','ITCH-2026-00004.pdf',3,12),(5,'2026-11-23 21:21:09.049695','ITCH-2026-00005','Constancia de participacion v1','ITCH-2026-00005.pdf',5,12),(6,'2026-11-23 21:21:09.109699','ITCH-2026-00006','Constancia de participacion v1','ITCH-2026-00006.pdf',7,12);
/*!40000 ALTER TABLE `constancia` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `espacio`
--

DROP TABLE IF EXISTS `espacio`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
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
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `espacio`
--

LOCK TABLES `espacio` WRITE;
/*!40000 ALTER TABLE `espacio` DISABLE KEYS */;
INSERT INTO `espacio` VALUES (1,40,_binary '\0','DISPONIBLE',1,'153d8631-ac9c-4640-b501-15e864bddba9.jpg','Sala VideoWall R1','AULA','Edificio R1'),(2,100,_binary '','DISPONIBLE',1,'ce051e89-5293-4560-85ce-5a1e6113f7cc.jpg','Cancha de basquet ball','CANCHA','Cancha de BasquetBall'),(3,80,_binary '','DISPONIBLE',1,'e2474377-c34f-45cf-8b4e-f359159f574d.jpg','Edificio Administrativo','EXPLANADA','Afuera de la dirección '),(4,40,_binary '\0','DISPONIBLE',1,'e48667ca-2dc6-4ebd-a676-6fb97f30e41f.jpg','Sala VideoWall R2','AULA','Edificio R2'),(5,20,_binary '\0','DISPONIBLE',1,'e58f0ce9-0fba-4d1c-976e-b30c41551f08.png','Laboratorio de Experimentos','LABORATORIO','Edificio S'),(6,10,_binary '','DISPONIBLE',0,'ec4a468e-d574-4d82-a9c5-0c9d660f6b6b.jpg','Edificio G','AULA','Edificio G'),(7,10,_binary '','DISPONIBLE',0,'noImagen.jpg','Sala de mascotas','AULA','edificio f');
/*!40000 ALTER TABLE `espacio` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `evento`
--

DROP TABLE IF EXISTS `evento`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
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
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `evento`
--

LOCK TABLES `evento` WRITE;
/*!40000 ALTER TABLE `evento` DISABLE KEYS */;
INSERT INTO `evento` VALUES (2,40,'Ser el mas Pro',_binary '\0','PROGRAMADO','Torneo de Fornite',3,1,1,100),(3,40,'Te interesa la IA ',_binary '\0','CANCELADO','Conferencia de IA',1,4,1,100),(4,100,'ven a cantar ',_binary '','PROGRAMADO','Torneo musical',2,2,1,100),(5,20,'Vuélvete loco por tus experimentos  y disfruta del evento ',_binary '\0','PROGRAMADO','Científicos',4,5,1,100),(7,3,'Necesitamos plantar mas arboles para salvar el planeta ',_binary '','PROGRAMADO','Plantemos Arboles',1,2,1,100),(8,3,'Torneo relámpago entre carreras, cuatro días de partidos',_binary '','PROGRAMADO','Torneo de fútbol rápido',6,2,1,100),(9,3,'Taller practico de una tarde',_binary '\0','FINALIZADO','Taller de Spring Boot',7,1,1,100),(10,10,'Competencia de robots seguidores de linea',_binary '\0','PROGRAMADO','Rally de robotica',7,4,1,100),(11,15,'Platica sobre seguridad en aplicaciones web',_binary '','PROGRAMADO','Conferencia de ciberseguridad',7,3,1,100),(12,15,'Taller práctico de electrónica con Arduino (4 sesiones)',_binary '\0','FINALIZADO','Taller de Arduino',4,5,1,75),(13,30,'Rally de carreras y relevos en la cancha',_binary '','FINALIZADO','Rally de atletismo',6,2,22,100),(14,10,'Taller para hacer páginas con Thymeleaf y Bootstrap',_binary '\0','PROGRAMADO','Taller de Thymeleaf',7,4,1,100),(15,20,'Torneo de voleibol mixto entre carreras',_binary '','CAMBIO_UBICACION','Torneo de voleibol',6,3,22,80),(16,3,'Inicio de sesión y roles con Spring Security',_binary '\0','PROGRAMADO','Curso de Spring Security',7,1,1,50);
/*!40000 ALTER TABLE `evento` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `inscripcion`
--

DROP TABLE IF EXISTS `inscripcion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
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
) ENGINE=InnoDB AUTO_INCREMENT=43 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inscripcion`
--

LOCK TABLES `inscripcion` WRITE;
/*!40000 ALTER TABLE `inscripcion` DISABLE KEYS */;
INSERT INTO `inscripcion` VALUES (1,'INSCRITO','2026-11-14 12:56:46.520671',_binary '',3,7),(2,'INSCRITO','2026-11-14 12:59:11.531781',_binary '',2,7),(3,'INSCRITO','2026-11-14 13:00:07.301194',_binary '',6,7),(4,'INSCRITO','2026-11-14 13:07:09.747500',_binary '\0',2,8),(5,'CANCELADO','2026-11-14 13:07:10.710551',_binary '\0',3,8),(6,'INSCRITO','2026-11-14 13:07:11.701489',_binary '\0',4,8),(7,'INSCRITO','2026-11-14 13:07:12.655835',_binary '\0',5,8),(8,'EN_LISTA_ESPERA','2026-11-14 13:07:13.944122',_binary '\0',6,8),(9,'INSCRITO','2026-11-14 13:07:24.860172',_binary '',2,9),(10,'INSCRITO','2026-11-14 13:07:25.816857',_binary '',7,9),(11,'INSCRITO','2026-11-14 13:07:26.860446',_binary '',3,9),(12,'SIN_CUPO','2026-11-14 13:07:27.818298',_binary '\0',8,9),(13,'CANCELADO','2026-11-14 13:07:35.817423',_binary '\0',4,3),(14,'CANCELADO','2026-11-14 13:07:36.746768',_binary '\0',6,3),(15,'INSCRITO','2026-11-14 13:07:41.926408',_binary '\0',8,10),(16,'EN_LISTA_ESPERA','2026-11-17 22:18:47.633873',_binary '\0',9,8),(17,'INSCRITO','2026-11-17 22:19:28.239140',_binary '',9,11),(18,'INSCRITO','2026-11-17 22:19:29.635410',_binary '',10,11),(19,'INSCRITO','2026-11-17 22:19:30.998767',_binary '',11,11),(20,'INSCRITO','2026-11-17 22:19:32.389345',_binary '',12,11),(21,'INSCRITO','2026-11-17 22:19:33.835522',_binary '',13,11),(22,'INSCRITO','2026-11-17 22:19:35.171242',_binary '',14,11),(23,'INSCRITO','2026-11-17 22:19:36.126661',_binary '',15,11),(24,'INSCRITO','2026-11-17 22:19:37.104777',_binary '',16,11),(25,'INSCRITO','2026-11-17 22:19:38.072700',_binary '',17,11),(26,'INSCRITO','2026-11-17 22:19:39.057294',_binary '',18,11),(27,'INSCRITO','2026-11-02 09:00:00.000000',_binary '',2,12),(28,'INSCRITO','2026-11-02 09:00:00.000000',_binary '',3,12),(29,'INSCRITO','2026-11-02 09:00:00.000000',_binary '',4,12),(30,'INSCRITO','2026-11-02 09:00:00.000000',_binary '',5,12),(31,'INSCRITO','2026-11-02 09:00:00.000000',_binary '',6,12),(32,'INSCRITO','2026-11-02 09:00:00.000000',_binary '',7,12),(34,'INSCRITO','2026-11-01 12:00:00.000000',_binary '',2,13),(35,'INSCRITO','2026-11-01 12:00:00.000000',_binary '',3,13),(36,'INSCRITO','2026-11-01 12:00:00.000000',_binary '',8,13),(37,'INSCRITO','2026-11-20 10:00:00.000000',_binary '',2,14),(38,'INSCRITO','2026-11-20 10:00:00.000000',_binary '',3,14),(39,'INSCRITO','2026-11-20 10:00:00.000000',_binary '',4,14),(40,'INSCRITO','2026-11-23 21:19:48.995673',_binary '\0',2,15),(41,'INSCRITO','2026-11-23 21:20:47.095638',_binary '\0',7,16),(42,'SOLICITADA','2026-11-23 21:24:36.644579',_binary '\0',23,16);
/*!40000 ALTER TABLE `inscripcion` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notificacion`
--

DROP TABLE IF EXISTS `notificacion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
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
) ENGINE=InnoDB AUTO_INCREMENT=69 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notificacion`
--

LOCK TABLES `notificacion` WRITE;
/*!40000 ALTER TABLE `notificacion` DISABLE KEYS */;
INSERT INTO `notificacion` VALUES (1,'2026-11-14 12:56:46.562693',_binary '','Tu lugar en Plantemos Arboles quedó confirmado: del 15/11/2026 al 16/11/2026, de 10:00 a 14:00, en Cancha de basquet ball. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',3),(2,'2026-11-14 12:56:46.618516',_binary '','Te recordamos que Plantemos Arboles es del 15/11/2026 al 16/11/2026, de 10:00 a 14:00, en Cancha de basquet ball. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es mañana',3),(3,'2026-11-14 12:59:11.544787',_binary '\0','Tu lugar en Plantemos Arboles quedó confirmado: del 15/11/2026 al 16/11/2026, de 10:00 a 14:00, en Cancha de basquet ball. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',2),(4,'2026-11-14 12:59:11.605329',_binary '\0','Te recordamos que Plantemos Arboles es del 15/11/2026 al 16/11/2026, de 10:00 a 14:00, en Cancha de basquet ball. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es mañana',2),(5,'2026-11-14 13:00:07.317211',_binary '\0','Tu lugar en Plantemos Arboles quedó confirmado: del 15/11/2026 al 16/11/2026, de 10:00 a 14:00, en Cancha de basquet ball. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',6),(6,'2026-11-14 13:00:07.386068',_binary '\0','Te recordamos que Plantemos Arboles es del 15/11/2026 al 16/11/2026, de 10:00 a 14:00, en Cancha de basquet ball. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es mañana',6),(7,'2026-11-14 13:07:09.752894',_binary '\0','Tu lugar en Torneo de fútbol rápido quedó confirmado: del 10/12/2026 al 13/12/2026, de 10:00 a 14:00, en Cancha de basquet ball. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',2),(8,'2026-11-14 13:07:10.718554',_binary '\0','Tu lugar en Torneo de fútbol rápido quedó confirmado: del 10/12/2026 al 13/12/2026, de 10:00 a 14:00, en Cancha de basquet ball. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',3),(9,'2026-11-14 13:07:11.710496',_binary '\0','Tu lugar en Torneo de fútbol rápido quedó confirmado: del 10/12/2026 al 13/12/2026, de 10:00 a 14:00, en Cancha de basquet ball. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',4),(10,'2026-11-14 13:07:12.659846',_binary '\0','El cupo de Torneo de fútbol rápido está lleno. Quedaste en la lista de espera, posición 1. Si alguien se da de baja antes de que empiece el evento, entras en su lugar y te avisamos.','SISTEMA','Estás en lista de espera',5),(11,'2026-11-14 13:07:13.949936',_binary '\0','El cupo de Torneo de fútbol rápido está lleno. Quedaste en la lista de espera, posición 2. Si alguien se da de baja antes de que empiece el evento, entras en su lugar y te avisamos.','SISTEMA','Estás en lista de espera',6),(12,'2026-11-14 13:07:19.132495',_binary '\0','Se canceló tu registro en Torneo de fútbol rápido.','SISTEMA','Inscripción cancelada',3),(13,'2026-11-14 13:07:19.141313',_binary '\0','Se abrió un lugar en Torneo de fútbol rápido y, como seguías en la lista de espera, ahora ya tienes lugar (INSCRITO).','SISTEMA','¡Se liberó un lugar! Ya estás dentro',5),(14,'2026-11-14 13:07:24.865169',_binary '\0','Tu lugar en Taller de Spring Boot quedó confirmado: el 14/11/2026, de 13:20 a 13:35, en Sala VideoWall R1. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',2),(15,'2026-11-14 13:07:24.881887',_binary '\0','Te recordamos que Taller de Spring Boot es el 14/11/2026, de 13:20 a 13:35, en Sala VideoWall R1. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',2),(16,'2026-11-14 13:07:25.911407',_binary '\0','Tu lugar en Taller de Spring Boot quedó confirmado: el 14/11/2026, de 13:20 a 13:35, en Sala VideoWall R1. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',7),(17,'2026-11-14 13:07:25.934747',_binary '\0','Te recordamos que Taller de Spring Boot es el 14/11/2026, de 13:20 a 13:35, en Sala VideoWall R1. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',7),(18,'2026-11-14 13:07:26.865281',_binary '\0','Tu lugar en Taller de Spring Boot quedó confirmado: el 14/11/2026, de 13:20 a 13:35, en Sala VideoWall R1. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',3),(19,'2026-11-14 13:07:26.883504',_binary '\0','Te recordamos que Taller de Spring Boot es el 14/11/2026, de 13:20 a 13:35, en Sala VideoWall R1. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',3),(20,'2026-11-14 13:07:27.823298',_binary '\0','El cupo de Taller de Spring Boot está lleno. Quedaste en la lista de espera, posición 1. Si alguien se da de baja antes de que empiece el evento, entras en su lugar y te avisamos.','SISTEMA','Estás en lista de espera',8),(21,'2026-11-14 13:07:35.821045',_binary '\0','Tu lugar en Conferencia de IA quedó confirmado: el 07/12/2027, de 11:00 a 12:00, en Sala VideoWall R2. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',4),(22,'2026-11-14 13:07:36.749772',_binary '\0','Tu lugar en Conferencia de IA quedó confirmado: el 07/12/2027, de 11:00 a 12:00, en Sala VideoWall R2. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',6),(23,'2026-11-14 13:07:37.713610',_binary '\0','El evento Conferencia de IA fue cancelado por el organizador. Tu registro quedó cancelado.','SISTEMA','Evento cancelado',4),(24,'2026-11-14 13:07:37.721612',_binary '\0','El evento Conferencia de IA fue cancelado por el organizador. Tu registro quedó cancelado.','SISTEMA','Evento cancelado',6),(25,'2026-11-14 13:07:41.929419',_binary '\0','Tu lugar en Rally de robotica quedó confirmado: del 12/12/2026 al 14/12/2026, de 13:00 a 15:00, en Sala VideoWall R2. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',8),(26,'2026-11-14 13:20:20.656197',_binary '\0','El evento Taller de Spring Boot ya comenzó y no se liberó ningún lugar. Tu registro quedó como SIN CUPO.','SISTEMA','No alcanzaste cupo',8),(27,'2026-11-14 13:35:25.036291',_binary '\0','Ya puedes descargar tu constancia de Taller de Spring Boot. Folio: ITCH-2026-00001.','SISTEMA','Tu constancia está lista',2),(28,'2026-11-14 13:35:25.087056',_binary '\0','Ya puedes descargar tu constancia de Taller de Spring Boot. Folio: ITCH-2026-00002.','SISTEMA','Tu constancia está lista',7),(29,'2026-11-17 22:18:47.784935',_binary '\0','El cupo de Torneo de fútbol rápido está lleno. Quedaste en la lista de espera, posición 2. Si alguien se da de baja antes de que empiece el evento, entras en su lugar y te avisamos.','SISTEMA','Estás en lista de espera',9),(30,'2026-11-17 22:19:28.271933',_binary '\0','Tu lugar en Conferencia de ciberseguridad quedó confirmado: el 17/11/2026, de 22:31 a 23:59, en Edificio Administrativo. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',9),(31,'2026-11-17 22:19:28.364762',_binary '\0','Te recordamos que Conferencia de ciberseguridad es el 17/11/2026, de 22:31 a 23:59, en Edificio Administrativo. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',9),(32,'2026-11-17 22:19:29.648111',_binary '\0','Tu lugar en Conferencia de ciberseguridad quedó confirmado: el 17/11/2026, de 22:31 a 23:59, en Edificio Administrativo. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',10),(33,'2026-11-17 22:19:29.741034',_binary '\0','Te recordamos que Conferencia de ciberseguridad es el 17/11/2026, de 22:31 a 23:59, en Edificio Administrativo. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',10),(34,'2026-11-17 22:19:31.012032',_binary '\0','Tu lugar en Conferencia de ciberseguridad quedó confirmado: el 17/11/2026, de 22:31 a 23:59, en Edificio Administrativo. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',11),(35,'2026-11-17 22:19:31.082390',_binary '\0','Te recordamos que Conferencia de ciberseguridad es el 17/11/2026, de 22:31 a 23:59, en Edificio Administrativo. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',11),(36,'2026-11-17 22:19:32.400057',_binary '\0','Tu lugar en Conferencia de ciberseguridad quedó confirmado: el 17/11/2026, de 22:31 a 23:59, en Edificio Administrativo. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',12),(37,'2026-11-17 22:19:32.468470',_binary '\0','Te recordamos que Conferencia de ciberseguridad es el 17/11/2026, de 22:31 a 23:59, en Edificio Administrativo. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',12),(38,'2026-11-17 22:19:33.854299',_binary '\0','Tu lugar en Conferencia de ciberseguridad quedó confirmado: el 17/11/2026, de 22:31 a 23:59, en Edificio Administrativo. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',13),(39,'2026-11-17 22:19:33.944946',_binary '\0','Te recordamos que Conferencia de ciberseguridad es el 17/11/2026, de 22:31 a 23:59, en Edificio Administrativo. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',13),(40,'2026-11-17 22:19:35.181246',_binary '\0','Tu lugar en Conferencia de ciberseguridad quedó confirmado: el 17/11/2026, de 22:31 a 23:59, en Edificio Administrativo. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',14),(41,'2026-11-17 22:19:35.208109',_binary '\0','Te recordamos que Conferencia de ciberseguridad es el 17/11/2026, de 22:31 a 23:59, en Edificio Administrativo. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',14),(42,'2026-11-17 22:19:36.137232',_binary '\0','Tu lugar en Conferencia de ciberseguridad quedó confirmado: el 17/11/2026, de 22:31 a 23:59, en Edificio Administrativo. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',15),(43,'2026-11-17 22:19:36.177485',_binary '\0','Te recordamos que Conferencia de ciberseguridad es el 17/11/2026, de 22:31 a 23:59, en Edificio Administrativo. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',15),(44,'2026-11-17 22:19:37.112627',_binary '\0','Tu lugar en Conferencia de ciberseguridad quedó confirmado: el 17/11/2026, de 22:31 a 23:59, en Edificio Administrativo. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',16),(45,'2026-11-17 22:19:37.143623',_binary '\0','Te recordamos que Conferencia de ciberseguridad es el 17/11/2026, de 22:31 a 23:59, en Edificio Administrativo. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',16),(46,'2026-11-17 22:19:38.078753',_binary '\0','Tu lugar en Conferencia de ciberseguridad quedó confirmado: el 17/11/2026, de 22:31 a 23:59, en Edificio Administrativo. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',17),(47,'2026-11-17 22:19:38.113151',_binary '\0','Te recordamos que Conferencia de ciberseguridad es el 17/11/2026, de 22:31 a 23:59, en Edificio Administrativo. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',17),(48,'2026-11-17 22:19:39.063840',_binary '\0','Tu lugar en Conferencia de ciberseguridad quedó confirmado: el 17/11/2026, de 22:31 a 23:59, en Edificio Administrativo. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',18),(49,'2026-11-17 22:19:39.100627',_binary '\0','Te recordamos que Conferencia de ciberseguridad es el 17/11/2026, de 22:31 a 23:59, en Edificio Administrativo. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',18),(50,'2026-11-23 21:19:02.880154',_binary '\0','El pronóstico para Torneo de voleibol indica riesgo: 25/11/2026 (Llovizna, lluvia 97%, viento 9.8 km/h). 26/11/2026 (Llovizna, lluvia 99%, viento 6.3 km/h). 27/11/2026 (Chubascos, lluvia 96%, viento 9.8 km/h). Entra a Clima para decidir si lo mantienes, lo cambias de lugar, lo reprogramas o lo cancelas.','SISTEMA','Evento en riesgo por condiciones meteorológicas',22),(51,'2026-11-23 21:19:48.999686',_binary '\0','Tu lugar en Torneo de voleibol quedó confirmado: del 25/11/2026 al 27/11/2026, de 16:00 a 18:00, en Cancha de basquet ball. Para recibir tu constancia necesitas asistir al menos al 80% de los días.','SISTEMA','Inscripción confirmada',2),(52,'2026-11-23 21:20:09.981985',_binary '\0','Sofia Morales Diaz (DOCENTE) solicita inscribirse a Curso de Spring Security. Revísala en Inscripciones > Solicitudes para aceptarla o rechazarla.','SISTEMA','Nueva solicitud de inscripción',1),(53,'2026-11-23 21:20:09.991990',_binary '\0','Sofia Morales Diaz (DOCENTE) solicita inscribirse a Curso de Spring Security. Revísala en Inscripciones > Solicitudes para aceptarla o rechazarla.','SISTEMA','Nueva solicitud de inscripción',21),(54,'2026-11-23 21:20:09.995998',_binary '\0','Tu solicitud para Curso de Spring Security se envió al organizador. Te avisaremos cuando la revise.','SISTEMA','Solicitud enviada',7),(55,'2026-11-23 21:20:22.629376',_binary '\0','Sofia Morales Diaz (DOCENTE) quiere ser organizador: Quiero organizar el concurso de programación de diciembre con mis grupos de Programación Web.','SISTEMA','Solicitud para ser organizador',21),(56,'2026-11-23 21:20:47.100641',_binary '\0','Tu lugar en Curso de Spring Security quedó confirmado: del 30/11/2026 al 01/12/2026, de 12:00 a 14:00, en Sala VideoWall R1. Para recibir tu constancia necesitas asistir al menos al 50% de los días.','SISTEMA','Inscripción confirmada',7),(57,'2026-11-23 21:21:08.999275',_binary '\0','Ya puedes descargar tu constancia de Taller de Arduino. Folio: ITCH-2026-00003.','SISTEMA','Tu constancia está lista',2),(58,'2026-11-23 21:21:09.044694',_binary '\0','Ya puedes descargar tu constancia de Taller de Arduino. Folio: ITCH-2026-00004.','SISTEMA','Tu constancia está lista',3),(59,'2026-11-23 21:21:09.102700',_binary '\0','Ya puedes descargar tu constancia de Taller de Arduino. Folio: ITCH-2026-00005.','SISTEMA','Tu constancia está lista',5),(60,'2026-11-23 21:21:09.152988',_binary '\0','Ya puedes descargar tu constancia de Taller de Arduino. Folio: ITCH-2026-00006.','SISTEMA','Tu constancia está lista',7),(61,'2026-11-23 21:21:53.636717',_binary '\0','El administrador aceptó tu solicitud. Cierra sesión y vuelve a entrar para ver las opciones de organizador.','SISTEMA','Ya eres organizador',7),(62,'2026-11-23 21:22:19.732513',_binary '\0','El evento Curso de Spring Security ahora será del 28/11/2026 al 01/12/2026, de 12:00 a 14:00, en Sala VideoWall R1.','SISTEMA','Cambio de horario',7),(63,'2026-11-23 21:23:07.274925',_binary '\0','El evento Torneo de voleibol cambió a CAMBIO_UBICACION. Lugar: Edificio Administrativo. Tu registro sigue igual; revisa la fecha y el horario en la agenda.','SISTEMA','Cambio de lugar',2),(64,'2026-11-23 21:24:36.649493',_binary '\0','Invitado De Prueba (INVITADO) solicita inscribirse a Curso de Spring Security. Revísala en Inscripciones > Solicitudes para aceptarla o rechazarla.','SISTEMA','Nueva solicitud de inscripción',1),(65,'2026-11-23 21:24:36.655495',_binary '\0','Invitado De Prueba (INVITADO) solicita inscribirse a Curso de Spring Security. Revísala en Inscripciones > Solicitudes para aceptarla o rechazarla.','SISTEMA','Nueva solicitud de inscripción',21),(66,'2026-11-23 21:24:36.659575',_binary '\0','Tu solicitud para Curso de Spring Security se envió al organizador. Te avisaremos cuando la revise.','SISTEMA','Solicitud enviada',23),(67,'2026-11-23 21:26:50.084607',_binary '\0','Jorge Ramirez Castillo (ESTUDIANTE) quiere ser organizador: Quiero organizar el torneo de ajedrez de la semana cultural.','SISTEMA','Solicitud para ser organizador',21),(68,'2026-11-23 21:27:14.039598',_binary '\0','El evento Torneo de voleibol cambió a CAMBIO_UBICACION. Lugar: Edificio Administrativo. Tu registro sigue igual; revisa la fecha y el horario en la agenda.','SISTEMA','Cambio de lugar',2);
/*!40000 ALTER TABLE `notificacion` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `reporte`
--

DROP TABLE IF EXISTS `reporte`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `reporte` (
  `id` int NOT NULL AUTO_INCREMENT,
  `datosResumen` longtext,
  `fechaGeneracion` datetime(6) DEFAULT NULL,
  `parametrosFiltro` varchar(255) DEFAULT NULL,
  `tipoReporte` enum('ASISTENCIA_POR_EVENTO','EVENTOS_POR_ESTADO','PARTICIPACION_POR_CATEGORIA','PARTICIPACION_POR_TIPO_USUARIO') DEFAULT NULL,
  `idUsuario` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FKpjrp01ide8e4wlp9uo0oc1wam` (`idUsuario`),
  CONSTRAINT `FKpjrp01ide8e4wlp9uo0oc1wam` FOREIGN KEY (`idUsuario`) REFERENCES `usuario` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reporte`
--

LOCK TABLES `reporte` WRITE;
/*!40000 ALTER TABLE `reporte` DISABLE KEYS */;
INSERT INTO `reporte` VALUES (1,'Evento|Fechas|Días|Inscritos|Asistencias|% de asistencia|Constancias\nTorneo de Fornite|12/11/2026 - 12/11/2026|1|0|0|0%|0\nCientíficos|14/11/2026 - 16/11/2026|3|0|0|0%|0\nPlantemos Arboles|15/11/2026 - 16/11/2026|2|3|0|0%|0\nTaller de Spring Boot|14/11/2026 - 14/11/2026|1|3|2|66%|2\nConferencia de ciberseguridad|17/11/2026 - 17/11/2026|1|10|8|80%|0\nTaller de Arduino|09/11/2026 - 12/11/2026|4|6|15|62%|4\nTaller de Thymeleaf|23/11/2026 - 23/11/2026|1|3|1|33%|0\nCurso de Spring Security|30/11/2026 - 01/12/2026|2|1|0|0%|0','2026-11-23 21:21:16.260738','Del 01/11/2026 al 30/11/2026 (eventos de Teodora Villavicencio)','ASISTENCIA_POR_EVENTO',1),(2,'Tipo de usuario|Inscritos|Asistieron al menos un día|Constancias\nESTUDIANTE|23|17|4\nDOCENTE|3|2|2','2026-11-23 21:27:03.831046','Del 01/11/2026 al 30/11/2026 (eventos de Teodora Villavicencio)','PARTICIPACION_POR_TIPO_USUARIO',1);
/*!40000 ALTER TABLE `reporte` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `solicitudorganizador`
--

DROP TABLE IF EXISTS `solicitudorganizador`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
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
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `solicitudorganizador`
--

LOCK TABLES `solicitudorganizador` WRITE;
/*!40000 ALTER TABLE `solicitudorganizador` DISABLE KEYS */;
INSERT INTO `solicitudorganizador` VALUES (1,'ACEPTADA','2026-11-23 21:21:53.622718','2026-11-23 21:20:22.623371','Quiero organizar el concurso de programación de diciembre con mis grupos de Programación Web.',7),(2,'PENDIENTE',NULL,'2026-11-23 21:26:50.080608','Quiero organizar el torneo de ajedrez de la semana cultural.',6);
/*!40000 ALTER TABLE `solicitudorganizador` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tipousuario`
--

DROP TABLE IF EXISTS `tipousuario`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tipousuario` (
  `id` int NOT NULL AUTO_INCREMENT,
  `descripcion` varchar(255) DEFAULT NULL,
  `nombre` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tipousuario`
--

LOCK TABLES `tipousuario` WRITE;
/*!40000 ALTER TABLE `tipousuario` DISABLE KEYS */;
INSERT INTO `tipousuario` VALUES (1,'Alumno del Tecnologico; se inscribe solo a los eventos','ESTUDIANTE'),(2,'Maestro; consulta asistencias de alumnos y se inscribe con solicitud','DOCENTE'),(3,'Acceso a todo el sistema y cambia los roles','ADMINISTRADOR'),(4,'Maneja sus eventos: agenda, inscripciones, asistencia, constancias y reportes','ORGANIZADOR'),(5,'Persona de otra institucion; se registra con su RFC y se inscribe con solicitud','INVITADO');
/*!40000 ALTER TABLE `tipousuario` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `usuario`
--

DROP TABLE IF EXISTS `usuario`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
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
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `usuario`
--

LOCK TABLES `usuario` WRITE;
/*!40000 ALTER TABLE `usuario` DISABLE KEYS */;
INSERT INTO `usuario` VALUES (1,'Villavicencio','teodora.villavicencio@ejemplo.com',1,'noImagen.jpg','Teodora','MARL850312AB1','7471234567',4),(2,'Hernandez Lopez','carlos.hernandez@ejemplo.com',1,'noImagen.jpg','Carlos','23520101','7471112233',1),(3,'Garcia Torres','ana.garcia@ejemplo.com',1,'noImagen.jpg','Ana','23520102','7472223344',1),(4,'Sanchez Flores','miguel.sanchez@ejemplo.com',1,'noImagen.jpg','Miguel','23520103','7473334455',1),(5,'Mendoza Ruiz','laura.mendoza@ejemplo.com',1,'noImagen.jpg','Laura','23520104','7471000004',1),(6,'Ramirez Castillo','jorge.ramirez@ejemplo.com',1,'noImagen.jpg','Jorge','23520105','7471000005',1),(7,'Morales Diaz','sofia.morales@ejemplo.com',1,'noImagen.jpg','Sofia','DOC00001','7471000006',2),(8,'Navarro Ortiz','pedro.navarro@ejemplo.com',1,'noImagen.jpg','Pedro','NAOP900215XY3','7471000007',5),(9,'Garcia Ramos','daniela.garcia@ejemplo.com',1,'noImagen.jpg','Daniela','23520106','7471000008',1),(10,'Lopez Garcia','fernando.lopez@ejemplo.com',1,'noImagen.jpg','Fernando','23520107','7471000009',1),(11,'Torres Nava','valeria.torres@ejemplo.com',1,'noImagen.jpg','Valeria','23520108','7471000010',1),(12,'Nava Salgado','ricardo.nava@ejemplo.com',1,'noImagen.jpg','Ricardo','23520109','7471000011',1),(13,'Salgado Ortiz','mariana.salgado@ejemplo.com',1,'noImagen.jpg','Mariana','23520110','7471000012',1),(14,'Ortega Bello','luis.ortega@ejemplo.com',1,'noImagen.jpg','Luis','23520111','7471000013',1),(15,'Bello Garcia','paola.bello@ejemplo.com',1,'noImagen.jpg','Paola','23520112','7471000014',1),(16,'Vargas Rios','andres.vargas@ejemplo.com',1,'noImagen.jpg','Andres','23520113','7471000015',1),(17,'Rios Campos','ximena.rios@ejemplo.com',1,'noImagen.jpg','Ximena','23520114','7471000016',1),(18,'Campos Leyva','diego.campos@ejemplo.com',1,'noImagen.jpg','Diego','23520115','7471000017',1),(19,'Leyva Moreno','renata.leyva@ejemplo.com',1,'noImagen.jpg','Renata','23520116','7471000018',1),(20,'Moreno Diaz','hugo.moreno@ejemplo.com',1,'noImagen.jpg','Hugo','23520117','7471000019',1),(21,'del Sistema','admin.eventoitch@itch.edu.mx',1,'noImagen.jpg','Administrador','ADMIN001','7470000000',3),(22,'Salgado Perez','rodrigo.salgado@itch.edu.mx',1,'noImagen.jpg','Rodrigo','ORGA0002','7470000001',4),(23,'De Prueba','invitado.prueba@ejemplo.com',1,'noImagen.jpg','Invitado','PRUE900101AB1','',5);
/*!40000 ALTER TABLE `usuario` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'tspproyecto_doc'
--
SET @@SESSION.SQL_LOG_BIN = @MYSQLDUMP_TEMP_LOG_BIN;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-26  0:18:43
