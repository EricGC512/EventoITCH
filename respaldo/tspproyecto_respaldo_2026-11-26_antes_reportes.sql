-- MySQL dump 10.13  Distrib 9.6.0, for Win64 (x86_64)
--
-- Host: localhost    Database: tspproyecto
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
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `agenda`
--

LOCK TABLES `agenda` WRITE;
/*!40000 ALTER TABLE `agenda` DISABLE KEYS */;
INSERT INTO `agenda` VALUES (4,'OCUPADO','11:30:00','10:30:00',2,'2026-12-31','2026-12-31',4,_binary '\0'),(5,'OCUPADO','12:00:00','11:00:00',1,'2026-11-12','2026-11-12',2,_binary '\0'),(6,'DISPONIBLE','20:00:00','11:00:00',5,'2026-11-14','2026-11-16',5,_binary ''),(7,'OCUPADO','12:00:00','11:00:00',4,'2027-12-07','2027-12-07',3,_binary '\0'),(10,'DISPONIBLE','13:21:00','10:00:00',2,'2026-11-14','2026-11-14',7,_binary ''),(11,'OCUPADO','23:50:00','07:30:00',2,'2026-11-17','2026-11-21',8,_binary ''),(12,'OCUPADO','12:00:00','10:00:00',5,'2026-11-09','2026-11-12',9,_binary '\0'),(13,'OCUPADO','10:00:00','08:00:00',2,'2026-11-06','2026-11-09',10,_binary '\0');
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
) ENGINE=InnoDB AUTO_INCREMENT=45 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `asistencia`
--

LOCK TABLES `asistencia` WRITE;
/*!40000 ALTER TABLE `asistencia` DISABLE KEYS */;
INSERT INTO `asistencia` VALUES (1,_binary '','2026-11-14 13:19:45.119746','MANUAL',3,7,1),(2,_binary '','2026-11-14 13:19:47.852283','MANUAL',2,7,2),(3,_binary '','2026-11-14 13:19:53.365212','MANUAL',5,7,4),(4,_binary '','2026-11-17 07:33:18.903852','QR',2,8,7),(5,_binary '','2026-11-17 22:36:20.845692','MANUAL',6,8,8),(6,_binary '','2026-11-17 22:36:39.563183','MANUAL',5,8,9),(7,_binary '','2026-11-09 09:41:12.000000','QR',2,9,12),(8,_binary '','2026-11-10 09:52:30.000000','QR',2,9,12),(9,_binary '','2026-11-11 10:03:05.000000','MANUAL',2,9,12),(10,_binary '','2026-11-12 09:48:44.000000','QR',2,9,12),(11,_binary '','2026-11-09 09:45:10.000000','QR',3,9,13),(12,_binary '','2026-11-10 10:15:00.000000','QR',3,9,13),(13,_binary '','2026-11-12 09:58:20.000000','MANUAL',3,9,13),(14,_binary '','2026-11-09 09:50:00.000000','QR',4,9,14),(15,_binary '','2026-11-11 10:20:31.000000','QR',4,9,14),(16,_binary '','2026-11-09 09:40:00.000000','QR',5,9,15),(17,_binary '','2026-11-10 09:44:00.000000','QR',5,9,15),(18,_binary '\0','2026-11-11 09:59:00.000000','MANUAL',5,9,15),(19,_binary '','2026-11-12 09:42:00.000000','QR',5,9,15),(20,_binary '','2026-11-10 09:55:00.000000','QR',7,9,17),(21,_binary '','2026-11-11 09:57:00.000000','QR',7,9,17),(22,_binary '','2026-11-12 10:01:00.000000','MANUAL',7,9,17),(38,_binary '','2026-11-06 07:40:00.000000','QR',2,10,19),(39,_binary '','2026-11-09 07:45:00.000000','QR',2,10,19),(40,_binary '','2026-11-06 07:50:00.000000','MANUAL',3,10,20),(41,_binary '','2026-11-06 07:35:00.000000','QR',8,10,21),(42,_binary '','2026-11-09 07:38:00.000000','QR',8,10,21);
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
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `autenticacion`
--

LOCK TABLES `autenticacion` WRITE;
/*!40000 ALTER TABLE `autenticacion` DISABLE KEYS */;
INSERT INTO `autenticacion` VALUES (1,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'MARL850312AB1',4,1),(2,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'23520101',1,2),(3,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'23520102',1,3),(4,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'23520103',1,4),(5,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'23520104',1,5),(6,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'23520105',1,6),(7,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'DOC00001',2,7),(8,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'NAOP900215XY3',5,8),(9,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu','2026-11-26 00:02:39.010103','ADMIN001',3,9),(10,'$2a$10$4IGCodjRgxI5BJin3hI1pOnB6kuqvUOEYrXWa3ay0L7qYc2c6relu',NULL,'ORGA0002',4,10);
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
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `categoria`
--

LOCK TABLES `categoria` WRITE;
/*!40000 ALTER TABLE `categoria` DISABLE KEYS */;
INSERT INTO `categoria` VALUES (1,'#0646ac','Ven y se tu mismo ',1,'Arte'),(2,'#36ddab','Ven a cantar',1,'Música'),(3,'#ff1900','Demuestra tus habilidades para ser gamer ',1,'Videojuegos'),(4,'#1ee65a','Realiza experimentos con cuidado ',1,'Experimentos de fisica'),(5,'#a96df3','Construcción ',0,'Ingeniería Civil'),(6,'#28a745','Torneos, rallys y actividades fisicas',1,'Deportivo');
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `clima`
--

LOCK TABLES `clima` WRITE;
/*!40000 ALTER TABLE `clima` DISABLE KEYS */;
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
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `codigoqr`
--

LOCK TABLES `codigoqr` WRITE;
/*!40000 ALTER TABLE `codigoqr` DISABLE KEYS */;
INSERT INTO `codigoqr` VALUES (1,'a9193dfd6fb70b96f01250f0caafbbb4f504d6c310d1761860e2b63ac384b68a','2026-11-15 14:00:00.000000','2026-11-14 12:57:55.534062','2026-11-15',_binary '\0','iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACN0lEQVR4Xu2YQY6DMAxFXbHIskfITeBilUDiYvQmHIFlFgjP/w6aaTqjrr9GeJGhnleJpN/2B/PPsdh75i0uoMYF1LiAGv8JMEQu/X3PSHRrGXxnapQCkvuebdiQHLZHxp9Hdt/EgAWZckMmPX1efcF+jB/lAOvv82o45VxMFvCDC/WQnjxvOYB6QHpcI/2HHgQAZIzA42dhSguocdx3c4iWV99JHQB3jNu+eYgWH3mFlqUFlJ5SPXDeSBhSW+fYjxaApjRFj1qxQA9RY88X0SoA5cYFKl0TUIoCPWqoX9UBehwwNhAjk/KAfI1fUgKSsz1xuCfqoQzUw/IiWgUgBiWkyq2g/BP/x74qBRgqCxn3tfYop3Kbbq8AMCCFmSOJI5NejsNJDBh5jaI/YEN+60EBKLSZWFD+/BheBNU2SgHIsPIBeNgk7McaB6IAoGlOOG700GifNJxUiBZwGvZTFBYtq21iAkDMILpO7gLlv0C5KXghgINoxdlypPvE4Y7KetWDBrDBIXntUbAhFEOjBwUAI9OZjh41VT20jlQASEw7d5E4jdijrNGDBMCl1LPdYoLWrWgBdCDwcmHo0OhDDY2XEwAiqjni3AyH1LhiBYA3Td8x0ybtnKDxkDFKAeyh58si9FAPKegBGEQZB9ydPYqPG2+CUQEO+nc2As76TJOsB+C2J4vyR2V13MqoBcQbrYPPvHy+CL6ZmwoAf/6c2O3pOuM9zGnnhYAPcQE1LqDGBdS4gBrLF0XYXAxvMLrxAAAAAElFTkSuQmCC',1),(2,'b1f5b0430366fee648cbd2d26fe047c7018648c539c89e877112cbdc48f23cbe','2026-11-16 14:00:00.000000','2026-11-14 12:57:55.584557','2026-11-16',_binary '\0','iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACNElEQVR4Xu2YQW6DQBAEB3HgyBP4SfiYJZD8MfjJPoEjB8Ske8axDIl8dStiDois67C76entxfx9TXYeOdUFZF1A1gVk/SfAUN361bo3ezua9b5xaJACGvets2q5WTMvA/lb576IARNGVgybz4t1zdQGLwhYv9RuFf5cTRZwSAEP7DP2+yYIUA/N7F6cb9z07rdgPgxEZ8Xcn49jZykAWbsNBQN1gQc8B3UAY1NBAD+irfxewrKkAIzQQ7eHaB2oz/xFCMCMR7S/j2H0XbNTtLRULQAqyH7aLRawkWfpANhqOidV0C/0/RbnJpWhBDhbyb6wCpxG9xK+79OLaBWANVTgi3HuGymY60EPAgAEmnowrAc95nTTV7dXADDjWMAdyqAeKma5w7kpAHDuNHp21p96UADWigkOAig0qvQoWMIgBTj7yRkzncplarJDAlEAeBoZllKXdKvwqMP9QgCIVURgp9sXLoCLil9kAONphFUMBakT0Tj5Y9j7OEC3L+x8SCHzOzrrIBgBICNHdD6daaUYToIRAJxXi4dHjcxywzFwagDweOxtTT1s4VH0gEEL4NXikYtAIcvlUsQASJVNBaPyaDTUa5ZTAKKMZxAexu8ceOvFAE46UzF3uYtozO2XAuLrAU5znJZTZrkhNKIFsPMxHEuJO5GdBCMD8JLh7PzMSrMkwM5fmTWxBLxRw1IA9cBpM4bEuR6+qgXw388PmKGCvP1yTAt4UxeQdQFZF5B1AVnTN1XlCxxOqpnFAAAAAElFTkSuQmCC',1),(3,'c315461767386777e606a4f08bf3e87a662bfdf8d9e5b443bf3cb72a9c55d03b','2026-11-14 13:21:00.000000','2026-11-14 13:19:24.553359','2026-11-14',_binary '','iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACL0lEQVR4Xu2YQY6DMAxFjVhk2SPkJu3FKoHUi8FNOALLLNBk/nOqmUKl2dYa4QUKyVvE6fePi9W/Y7LjzCFOoMUJtDiBFv8JMEUu18uW69dlNLvVjakhFJBq3TIPK51GWrvnWtdgwKSZcmXbX1qtk/KxLiKgA34s5abXYmEBJXDPGpmleb0HBFwPmrbEa3nXQwBAOzcHfh9MxQKesQ5LovzlAT9zcQDtWNvuJFo9dNSMZFmxANXToyZEKw9AFGtf68xKIIAfXx6/9kuahXqN1fkg2k8Dabooi1lu7wAjLIsIBYymbZsV6gkjRR6xAH8xVOqVxaFr6VXVAQCJduRyV2XdsFTW0qseIgBkwVpdKpTcSm66c/sQABclqeiUBzwKPQQDEn5k3iYh33c9RABQgZGFygs9PC11iAboDkIUWrOs2bvtO5AAgIpqpGtv1NOjDv8vPg5ohttcB0wW3JvDsveoAIDs0+39Qeu+6ajFqz8eQgG6jfrFaD64l2jiVVmveogA+L2ZWHNnKohhL5gIAAJI3gtzb/rrruEMAUzas+wJPaztP5vtBRMCoJfz23LmmtfDU4kGjFke4Ea15aYH3CoS4OFnK4+if1cCugFiAWw6N4/qdNQuCqFDKCDx9aB0lNdkze3JJxjAdxjZU09lyaOupLUXTBAg8bHNLZWGifIKCCgL+6msnrt+iAWgh5YKbuqjYy/3cYCf/1lZ6IERc7GAP+IEWpxAixNocQItpm+lmQ3T6uECDAAAAABJRU5ErkJggg==',1),(4,'64208d1805f741d5ef5f246528982e8666a5f00dd4b18991a056728a3b201adf','2026-11-14 13:21:00.000000','2026-11-17 07:13:47.627749','2026-11-14',_binary '\0','iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACQUlEQVR4Xu2YQY6DMAxFjbrIkiNwk3IxJJC4GNwkR2DJAo3nf6eaIWjUbb9GeBG14VVK0m9/B/P3sdh15hI3UOIGStxAif8EGKLbn+0Ug1nvB6dGKSC5H11atzH7ulmHZ0PnvokBC2Z2rt1Xn7q0tEdnjSJg/fbgoQM1WcC/oAcMc8ahD4JA0YN7tgaf/tCDAIAZo2iH34FTWsArMA3Rzp6+2p85HQArxrKb7ZHtaWPeG58zqpUYwKSCXo/OFxTS5Py68okQgDgMNcozPyG9KNr1JFoFAMc6+95Ar1EDkGNIrz5+qANg2WZQwYQBa2chhTzEANQozzvz3Yq5Uw/LSbQSAHYR5b2Ye+KzdNaDAsDKHkZkGB78imp6rvYKACrnxMyac7glfYklSwuAaFmjXg4P9KoHDYANMfXArVAe6JWeZ98UAOK/p5tnNEwULRyq6kAUAOS7wYjolqimVmpU1aIIADhW+Do7uBQNJxOt0oMCQEtnvg9Mr4k1auahj1KAWVukWmpUikSr9CAAON2cz6gH+mYJLYC7YId5UA/Ry43XjvTzQKIeeN196SEO/awHDQCZxQ6E+YRdEI26JQXQzS18s994MWfUvdzngQjcf+CbkfkrNlB3xQIAF81dTOU9TGwFohilgHh74Ozl2MR3UZ70ALg5u2L4El9xwKGuglEB4mUbu7rMQ+d1TRDg1SdH144toBpUvZwCQD0AGFkIQJGvfFMB4N9PN4IvkYrW2Grf/DzwJm6gxA2UuIESN1Bi+QY33Q3E2WUirQAAAABJRU5ErkJggg==',2),(5,'99e0948639b984f447719b56e0d61041e478fee51653c6bc92fa94b738ce32bf','2026-11-17 23:50:00.000000','2026-11-17 07:31:06.161718','2026-11-17',_binary '','iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACMklEQVR4Xu2YMa7CQAxEjShScoTcJLkYEkhcLNxkj5Byiyj+M3b0lc2XaBl9xUUEm1esl/HYi/nnmOy4cogTyDiBjBPI+E+AIfo63Jbe19tiNvrCpYcU0Lkvffeeje9eXs3uvfssBkxYqQO3TaqbkI9dFAEb8a5ekE81WQBSwKfVrgWHfhcENj3wnYeGj3oQAKKyYu+/j7ayFICMNVb8VeLQt9ABsGNs++JPCxVAua8CyxIDLpCCRfnTSDufrzACvhECatg7907lsrwg2vdOtAqA2S093gBQvig0+D5DB6ghBXSjglS80EiZlBYQUoByDW5K+Y7Uw7QXrQAQeqBKC768YP70/T+C+TYw3KDXsPzJkIDTTfdurwCkPY30gM2jqAcxoFKvMRzBoxL1ox6+DsCUoFd2oyh/Kncb7YSAbD+TPYrT6Dk1WTOBKAC0dwrAeMp3S49q7hcCQFT+lkrU2Ix89nqQAKgHLONqkR5AatpnIQCw1Esd8ehWdFDO795OxQJAXH3Q4Z/ZLSvF0OhBAYjhqMYKDt1CD83AKQFQBTF8UBThUdboQQNgIxq4/EZzR6E9IxUtILZNt4/zTjVQGUpABAY6eAD7ZkztzVSsAHDTHNi9wO2thxFgTMrbpQ4QokUpLXHeKQ89AN28Tz2EpQ5HPegAfNgQs5w/4+T1APSlO/WKMc7sylQeWsB2tXgQtcynneUEAP782x+YY7R5KNeiQwkBH+IEMk4g4wQyTiBj+gEJfA+4p5TbIQAAAABJRU5ErkJggg==',7),(6,'9cfb8dee7997f0f604f18ed3fffa3954eb157fd0870721ba1a16ce0328792d1b','2026-11-18 23:50:00.000000','2026-11-17 07:31:06.215717','2026-11-18',_binary '\0','iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACM0lEQVR4Xu2YQY6DMAxFXbHIskfITejFKoHExehNcgSWLFAz/9tth3RG3c7XCC8YCG8Re36+Ta1+jtneV97iACIOIOIAIv4TYIi89uctY+FqdqkblwYpINW6ZVxqqbc61dXsmmtdxADsPa+XBct37L7OyMdOigAKPJqd8LiaLIAEsHKHHtIN+egBrofb0hVk8aseBAA/Wb7316U9WQrAdySIFkU/vxZ0AOwY2z4tFqJlvQssSwuI/z33vvaA8NhVuJUWsCIBetRAI914xiDa2060CgCcE7VlvWmk2SlYlr+RAZ5SmHj88Q5GGspQAlwPTzftCoreMTMtwLvRim2XVOlRfJf2elAAdu/u5wkLvNu7vQKAso4ZLX0075YURdwpAdbbUHihUaHoP/UgANA+4VGoNx4m9iWMds4LAYZtswdtBvvs/IxZdAAloEeBfWr3TwsOnPCsfRYCgJ/3mOBmeBQPVWn0IAKM6EFcfnjUVFDvQQpAbflncRUgC1g+H7WA6rMwPLR4S6cWWj0oACwrTlbowZgKHxs9CADMAvZpbJ5bpkdZKxgFgBcMH0NJ8ABOnaM1fVMD8G7OMYQqCDXsZzkFwMNrm9g3fWpvpmIFgJvOjyqjJUEZPGg7PSgAib8e+MnC3eRuX/UATu2hB5/l+E3ZCkYG4LZdDxiYRlZeEEDfhDMhFczH/BLq30v91wD1QICpxCyXm76pAMTJol790wKlnrimBXyIA4g4gIgDiDiAiPkLyYZYaiMU2WYAAAAASUVORK5CYII=',7),(7,'59c313d9c475db697aaee2ae17cce6cfb252156d7d4ac8c1f01470a396f920b2','2026-11-19 23:50:00.000000','2026-11-17 07:31:06.261756','2026-11-19',_binary '\0','iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACLElEQVR4Xu2YQW6DMBBFp2LBMkfgJsnFkEDKxeAmHIElCxT3v3Gqhrbqtl8Vs3DBfgvb/fNnSJTfY4qvM1/iBGqcQI0TqPGfgFB0G4MmFLey82ewAtpS9q4t67DE25po3xW9egGTZrYr235c7ks7XfZOqCEQtzViuxVu3hbQAfIposxrbwikHua1WSSK/ic9GACkEUD/ORwzywF4hqbLA5RLf4YPoB1r22/lvmxSgQaerkn5AFvoRenfc4AxJIqmlJkVI4ALDqlAB5AHiEK084toHYB2Lneee1Fl1JoSTXWJ8AEkBZyzjCqZ2JOMFHmYAaR6ZEmaVJJ03w1PXgCZ33HLsVHccw15WAHoAaMfGJ6Wz6sVsCGAluZDxX3v5FHowQ/AOfGoKZolvunBArheRtqkgbUBy/po7YwAOSfTKVW5FV1THFsUA0AxdiT9kvaZ8khLcALa/N8/1AtrIqibw3LQgwMQ6UxZN/H9gpvqvgcvQC3RUj0g1x6hzHrVgwOQ1Vz2dM9eTnqo4QUEa9kcyU33qodjR2oAkO90IDt1s0mPioMeLIBMJaq5SjqtZ8nW2A2gl6MuZQdX1fDayzkAGUHdzCY+z3Poih0ANq2+qF5wj+8j39fMMgDyqkt+XxQ+gpCCH0BmZddZ0+vKsQ6CsQEYpIes8CO8IYBKdQp5lNy+of8cvIDnL1oYFd+8eZ5vHvXHQM0sPBQ9ZAVlzgv4JU6gxgnUOIEaJ1BjegdUiR0jrrS2hQAAAABJRU5ErkJggg==',7),(8,'e1e73603c7b5d6ca4e965bf36b3602410516fe8c4daba8fc796ad9c31f6c90f9','2026-11-20 23:50:00.000000','2026-11-17 07:31:06.311392','2026-11-20',_binary '\0','iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACO0lEQVR4Xu2YQY6DMAxFjVhkyRFyk87FKoHUi4Wb5AgsWaB6/rfRiKCqW6wRXmTAfSMl0Y/9g+j3KHLOnOIGPG7A4wY8/hMgiIxnDO9hEvnRjakxFJBUtyw/y1gxPPMq8syqSzCgCNODVi1YRSoD+C4igAWIrB1WIRIWgBTw9B5eVWdS4QDqIc1Yhc54/aCHAICdrMS5/w0fjt7FwB6cdsFWJ276HnEAzBjT7nSCaPGK4VXXh1FxAMSrygN7m96Aky69mjJCAThZkmZSWEoGBdHOB9FGAKDSXlnoBQnK14r//q9RACtKqPZQQedPG+URC0B5d+VmK6RYD/RQGlVfD6ywHBl/J7wt2Gr+lo56iADY3ClV9nW0JGU1bdpBBGCmecMGUw8jaxT1EA/QCqny5JvhPOshAqA0bxQAzAeVwRq1sq5GAuxkoQdtAlH0la5JTg7kesDmLuyWGLa9RjUOJABgjdJqlNoqlJveCCYAsNJ8sDyxeTLLalAOq4gAUAVM229A7bUtYtcDSG9w7XYJMj14xAJg43p3mH6yqIfWkQYAkHna/acq5csaJa0eIgCUgl19qFx4TWiYS4kFMAOHOflN19Vw9HIRAAu7X9jHInPtrSsOAHDS9Ooba9SUV34xgnzHUIB9PcChH2noemp45BkLBhS6dt7U/H7xOOshDGD7vd8veKe05hQNYKZCCsJNZ139sNWXAtQDTpZRU1bybWMNAPguW9/k3OnqmIsFfIkb8LgBjxvwuAGP8gvnfyRdakyUaQAAAABJRU5ErkJggg==',7),(9,'6b89caeb076374c436411082c87d261996196f070149fa490793ac6ec2e0346d','2026-11-21 23:50:00.000000','2026-11-17 07:31:06.352487','2026-11-21',_binary '\0','iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACL0lEQVR4Xu2YMW7DMAxFGXjQ6CP4JsnFAjiAL+bcREfoqCEw+z+ZprYDdM1HYQ6uIr3BYj+/aJn/HbPtZ3ZxABkHkHEAGf8JMMTQzr17mTm++IN/RimguD8GO32N1f3rOmDtOmAkBsyYwS4eA3eBR5+8HoAET7Vxupks4AseZelvVu7MtxxAPXDa7ERlvOtBAMCMBfD74JQW8Irqd4gC+X7N6AB448jyxNHoHNWwLCUAepi8LMi3U7SQQufYjxjAymonpLpdKFXWmN/3pfdhAM7UcXw1eOgNayyvC1eEgKisRhVACvzZPygPMeAMqf64qRnyzU2tVS0AQLQ342lUC7Mca2UjGAEgqig7EFTWUNiGlLXbKwCNHlXooXFaQgrUgxiAUu+eHnCGR73rQQHItQtEgaTfshdpFLISYOFRaEP4C+cmeNt2IAIA7ZOV1VUUP9q48KjN94UAELtgr0k9TJUbqFsTUwDOoYf0KM72ke9RC7B+SuXSUtG/G+WxFowAUFhPL4+qjWLYCkYAiIM8dhG9HI1+15EKAMjt1aIDgSiMqWbDtN6mAjBbuj2NdIrMx1bUAKNHWZyWTz2sezkFICK/z0IPd2xg0xUrAHxpVj4/J2ONbdKy8ajPA4W3Bx5XCGw9Qwp6ACsf7x6iGGn+Oz3oAAY9WPZy6auCAKTa8YoDX5JmXX1v9j4NhBQWXmA6KfLbc1MA4L//99x0pPp5I6ME/BEHkHEAGQeQcQAZ8zcruQBUtVmbFQAAAABJRU5ErkJggg==',7),(10,'5fef641ec1479f755de4550d78f120e6d42dba49af13b9d0ed57f12db541a27b','2026-11-17 21:30:00.000000','2026-11-17 22:32:36.788216','2026-11-17',_binary '','iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACK0lEQVR4Xu2YQW6DMBBFB7FgmSP4JvhiSCBxMbgJR2DJAmX6/zht4rTqtl8VsyBg3sJ2/vwZY/57LPY+8hYXUOICSlxAif8EGCId/W1Kfr9NZtlPDo1SQOd+Jlx889VnP8yG5L6LAQtGsIoTq8DsuwV31igC2ODJjsa587IAFjB6x1X4ug+CQOgBw2aNT+kHPQgAkVkEnpc6sxSAEtzqyCx4wNegDoAZxy7PW8w97pBoWsAR23oP5cJIIYWW69ECOMz09y30UND1RbQKgPU3eDzyfcMA5YtEIy8F0JTgoTvUkDH3A0ZKeWgBGIFKjSpd+C5TD0sl2r8HSt1k34GHGY94173qQQK4W7t1Tg/13ZI/7rSAI0MPkGoU9zPxYlXdVADo8Rv2eyzr+a4HBcB66qFhtcws8/Soo6e5agFI+uylK6ZRDVZ3IAoAk6pUy6dHvXYgCgB7YeoB+bSgbjKpttrEBIA4UGCXT74L6qFhJYCpvuH3ZNduhuKOzKr0IABwl2lPc6DRJNd6UACiQzroAZ+93PjWkQoAcaDAsMUlejmrBaMAMIt4PkNdIsDiVBdWCSD0wF7uqYfXXk4BiDCjAEIPK6ksBnDSPOnG3HnSoFHF6VIIiK8HYfnFoygFPSCq0bq3rJtDQq2P9TDEgPiOFdUIvcgEXhIodQnpDyNo6aujFkA9YHfjOM6GmHeVRwkA/PvTo5ejfDMraFU3BYBf4gJKXECJCyhxASWWD160NqVeUQmFAAAAAElFTkSuQmCC',8),(11,'e1fe534dccf7f14cd71709dc63de372ca10642e64e43152b8f57bf842996ab80','2026-11-18 21:30:00.000000','2026-11-17 22:32:36.838613','2026-11-18',_binary '\0','iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACLUlEQVR4Xu2YMW7DMBRDf+BBo4+gm8QXC5AAuZh9Ex3Bo4YgKkmhQewWXUMU/oNQS2+QXH6KTrS/a479zK4OoNcB9DqAXv8JCFSuEZeMiaHUqT04dbUCUmuPHNN6icTHjrbVDJgxUwlgOiLNI/iTIxDn8V7ixPOELdCefRhKW9aLIUA9pGUdcAqu/dSDAaDOStz7a/il9T4M9Hpy5jneObwmfQDsGNs+oamkAij3XupZlA+QeIA+8xxvmFqH1hauGAGyp7Rw7xPlqx5b3kRrAfAAoK4Fa4E1mT9XrADqYfpu/wojhTLMAO64UAqZnVWIYuld1QZAPUkPeNU6hdb46AXE2AqudA33khrd9N3tHQC8YKn0FugsHopZjm5lBdCUcMNfOYTk2zZ6cACYQKKfAkbflEXQbVcrAKJlYKdHIXDmRn6TQBwAxqSoCpwTeXnU/vvi44Aix8yLiHpgU5WtHgwACCD4xyNwW/JV0wOoYSeAzqQbHs7URYvO2ujBAEC/4xjSA1Ido7vKC0jMbfSArHuTB9gFTgeAd1BlKu4oPCq2enAA8FCUlaCHG5SLYXNvWgCMmTB6uv36rYf3LOcAqIIqTdIDE5Is1QngprNSsTyqG4G+Lo0AXkl81ZoYqGGexw1g5yuBKMFBvrETjA0g5+Q3L9EsI/ADaPmSQg3+1LoPex8HqAd9BGHvt9zk+xuPMgD478/qfOmBv8N0N3AC/qgD6HUAvQ6g1wH0mr8A2TQe1jYk418AAAAASUVORK5CYII=',8),(12,'d87d97fb3c3eb343d8793dc7092099320e9e6548f506505520037f8d7ea5eecf','2026-11-19 21:30:00.000000','2026-11-17 22:32:36.886764','2026-11-19',_binary '\0','iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACNUlEQVR4Xu2YPY6DMBCFB1FQcgRuQi6GBBIXIzfxEShdIGbfG7NRSFZp87RiCkPGX2E7b36M+Wdb7NXzYhdQ7AKKXUCx/wQYrMt9u3W+t3PKN9/oGqWAxn3rmrt74uDZbOjcVzFggSf3NqZmaSfDsHVWKQJ2W+sU7myyAKSwURTYxX0dBIFDD5v5HW5714MAEJEVa38Mf4Tel4Ffw1bccdR7+3DpAFgxll1RtDxlqxyJqg9KCLjxvz9EOydIoXZnttICcMpeROtT1+wULeWrBEQOLQD1wDekLM4IAXiY5SORQg9IpJCHGMC5ooejuPPn8iRaBSAKJfqOuZSkmGue9SABRPPhHHarEyIL2fRUDgQAiHbgy7GLXLGXi/0IAQj1OpUObkdxZy9SzlsJQA2aIt5TjrUzRzElSAEl21MAbDg7dk127kAEgOiFM+smpICtRI463S80gNmNlyBElhmDKr3mqK8DeBjrprMu8aiRTXHeoxaAOWcNSowxihbDsx40gDVUWrMX8WiSz3pQAKzHsuN+xkMnOr40nAJARJaxbpYDRo6ykx4kAC4b1MarxcReborw0gI4B3fUTSR6o1WcEQLC4nYe94vokM5dsQDARaNursYPB/E2MKWOUkB8PcATekCvFPJwPYCnDDc2w+sQmo83wYgAFkmJ8oUUUJdYAfQA6qGkfEP/fm72FID4BMN44v2CXvTH5yT2fYB/P0KpPe4XkMJMnxbwwS6g2AUUu4BiF1Bs+QHKUGmuXQo8HgAAAABJRU5ErkJggg==',8),(13,'ab57ff2d77b5b0b6d9bd2b40353d4e41bd2d2dcd32c9e29922677c40361fa55e','2026-11-20 21:30:00.000000','2026-11-17 22:32:36.931915','2026-11-20',_binary '\0','iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACK0lEQVR4Xu2XQY7CQAwEjTjkmCfkJ/AxpETiY8lP8gSOOUR4u3uAZWDFldYqPiyZ2TrMWG27J/JzjPG68xIbUGIDSmxAif8EBKJbDu3aYQNxzJU/vRXQZK5d7PI8N3k5dUvEqcu8mAEjdpZd5tyM7RA5tuQdAST4PC873cIWyCtE0Vxb5HsC5QdQD83EVFMF8a4HA0CVpbM//vxRel8G7rFGTpd95rV9bPkAODGOjfLPODLVbARoWV4A9LrHDvKdKv/kVSb9xweQAKBciZblRdFOz6p2AK4UKPUKKQyBGlvZshg+AEdmoIfufxsp5eEFoJH2okojhXKhh/FJtBbAlEgwpDpzBb6VRnorIKI9JxKcrKczKHbTutt/H4BUKQDcQtMSUtDSC1gogJDhZGVpWenBAaCDo5ej+UDLV49CX+2tAE2jmwCoXLimqB2IAaBb4FeVDxunHlW9LwyARQKV6xxbVVY/14IxADAyB5ZSBB8ZKUrN1Qq4Ozg+gnALGJKs9WAAoIpOfOnCwR25pBhqPRgAWqjokeDgcOrfHOnXgYYOLimKhs8hpBrWrhaMAUA9xOFWWRyemvVmgLLMuX7zcozKyxkAioY96v4wx4Q/mgE8NLx66VEDv4jWlfV1oEg1+RKCMmZJwQ9QlilV9SjI91UwNgCPzS9SA3lDgE+fGQua+PJO770A6oGGvUsaJvH1YDUASmXRFYviVxlTTsCH2IASG1BiA0psQInxB1GYR4rMnWxOAAAAAElFTkSuQmCC',8),(14,'9de5208d32e09a9bcbabd46c834e484d92ea72662fdea39a938abecab3225ebd','2026-11-21 21:30:00.000000','2026-11-17 22:32:36.974530','2026-11-21',_binary '\0','iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAACLklEQVR4Xu2YQa6DMAxEjViw7BFyk3KxSkXiYnCTHIFlFgj/GYdflfar246+8II2zluk6diZYP45JnvNvMQJ1DiBGidQ4z8BhkjlelkTEojeV37cpYDOfU3WLG3uOCxmt+S+iAETMuVqN4xITZfgBQHrMVeaBajJAr5dhtRtlzF3Myg9gHroZnfoYbFk73oQAKKyYu2Pxx+l92XgN1aDXgdu+iOlA2DFWHazmBWqwBofM1qWFoC1j9mYwWMw9gD3mTNCAAJpihaP0buNop2fRCsBcIDKgh4CmNn8+5jRAaLoS08VoJ4yGynkoQbMcRCxB2yc66mH6Vm0AkCh5eB+59Brx7nuWQ8KAD7a6juiR2Hnb3xoAUyzsqAH/J5UGnq5Rgww2jjnCQ9RtPldDwpA6dHow8ZhsPcoWLu7FtCwh0b7RHkZXRN5LcDCEFMPoYLaow4WRQBg+3Tsbb0JGYsqH/UgAHCXeT/bz03nWY/9vmsBe7e/18MJPCrr0MQEAHR245eBnYmXoBpaABwcHSYzcQmiHo6OVACALxoMjQrp8B2Ux0EPEgDWzvKK+09LQzxEeWkBzDhFwVcwvE7aq5f7PhAR9wvnuRkm+WibBQAuOtG154r2tEnbc2UJAPH2INYe7zmiPekBdEhGG1L1cH3VgwyA8opES9c5cOcFAaMXjlsFGkG791UlgHqw6FFhOMkfz00BgH9/4rlOFazG2y9zWsCHOIEaJ1DjBGqcQI3pB5pxWHl9zI3YAAAAAElFTkSuQmCC',8);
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
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `constancia`
--

LOCK TABLES `constancia` WRITE;
/*!40000 ALTER TABLE `constancia` DISABLE KEYS */;
INSERT INTO `constancia` VALUES (1,'2026-11-14 13:25:54.156148','ITCH-2026-00001','Constancia de participacion v1','ITCH-2026-00001.pdf',3,7),(2,'2026-11-14 13:25:54.728729','ITCH-2026-00002','Constancia de participacion v1','ITCH-2026-00002.pdf',2,7),(3,'2026-11-14 13:25:54.844784','ITCH-2026-00003','Constancia de participacion v1','ITCH-2026-00003.pdf',5,7);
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
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `evento`
--

LOCK TABLES `evento` WRITE;
/*!40000 ALTER TABLE `evento` DISABLE KEYS */;
INSERT INTO `evento` VALUES (2,40,'Ser el mas Pro',_binary '\0','PROGRAMADO','Torneo de Fornite',3,1,1,100),(3,40,'Te interesa la IA ',_binary '\0','PROGRAMADO','Conferencia de IA',1,4,1,100),(4,100,'ven a cantar ',_binary '','PROGRAMADO','Torneo musical',2,2,1,100),(5,20,'Vuélvete loco por tus experimentos  y disfruta del evento ',_binary '\0','PROGRAMADO','Científicos',4,5,1,100),(7,3,'Necesitamos plantar mas arboles para salvar el planeta ',_binary '','FINALIZADO','Plantemos Arboles',1,2,1,100),(8,3,'madera',_binary '','PROGRAMADO','Carpinteria',1,2,1,100),(9,15,'Taller práctico de electrónica con Arduino (4 sesiones)',_binary '\0','FINALIZADO','Taller de Arduino',4,5,1,75),(10,30,'Rally de carreras y relevos en la cancha',_binary '','FINALIZADO','Rally de atletismo',6,2,10,100);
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
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inscripcion`
--

LOCK TABLES `inscripcion` WRITE;
/*!40000 ALTER TABLE `inscripcion` DISABLE KEYS */;
INSERT INTO `inscripcion` VALUES (1,'INSCRITO','2026-11-14 12:56:46.520671',_binary '\0',3,7),(2,'INSCRITO','2026-11-14 12:59:11.531781',_binary '\0',2,7),(3,'SIN_CUPO','2026-11-14 13:17:55.540973',_binary '\0',6,7),(4,'INSCRITO','2026-11-14 13:15:35.678171',_binary '\0',5,7),(5,'SIN_CUPO','2026-11-14 13:15:42.140197',_binary '\0',4,7),(6,'SIN_CUPO','2026-11-17 07:30:57.755080',_binary '\0',3,8),(7,'INSCRITO','2026-11-17 07:30:27.197340',_binary '\0',2,8),(8,'INSCRITO','2026-11-17 07:30:33.300956',_binary '\0',6,8),(9,'INSCRITO','2026-11-17 07:30:38.346986',_binary '\0',5,8),(10,'SIN_CUPO','2026-11-17 07:30:43.667771',_binary '\0',4,8),(11,'INSCRITO','2026-11-19 20:24:53.583006',_binary '\0',2,3),(12,'INSCRITO','2026-11-02 09:00:00.000000',_binary '',2,9),(13,'INSCRITO','2026-11-02 09:00:00.000000',_binary '',3,9),(14,'INSCRITO','2026-11-02 09:00:00.000000',_binary '',4,9),(15,'INSCRITO','2026-11-02 09:00:00.000000',_binary '',5,9),(16,'INSCRITO','2026-11-02 09:00:00.000000',_binary '',6,9),(17,'INSCRITO','2026-11-02 09:00:00.000000',_binary '',7,9),(19,'INSCRITO','2026-11-01 12:00:00.000000',_binary '',2,10),(20,'INSCRITO','2026-11-01 12:00:00.000000',_binary '',3,10),(21,'INSCRITO','2026-11-01 12:00:00.000000',_binary '',8,10);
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
) ENGINE=InnoDB AUTO_INCREMENT=52 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notificacion`
--

LOCK TABLES `notificacion` WRITE;
/*!40000 ALTER TABLE `notificacion` DISABLE KEYS */;
INSERT INTO `notificacion` VALUES (1,'2026-11-14 12:56:46.562693',_binary '','Tu lugar en Plantemos Arboles quedó confirmado: del 15/11/2026 al 16/11/2026, de 10:00 a 14:00, en Cancha de basquet ball. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',3),(2,'2026-11-14 12:56:46.618516',_binary '','Te recordamos que Plantemos Arboles es del 15/11/2026 al 16/11/2026, de 10:00 a 14:00, en Cancha de basquet ball. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es mañana',3),(3,'2026-11-14 12:59:11.544787',_binary '','Tu lugar en Plantemos Arboles quedó confirmado: del 15/11/2026 al 16/11/2026, de 10:00 a 14:00, en Cancha de basquet ball. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',2),(4,'2026-11-14 12:59:11.605329',_binary '','Te recordamos que Plantemos Arboles es del 15/11/2026 al 16/11/2026, de 10:00 a 14:00, en Cancha de basquet ball. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es mañana',2),(5,'2026-11-14 13:00:07.317211',_binary '','Tu lugar en Plantemos Arboles quedó confirmado: del 15/11/2026 al 16/11/2026, de 10:00 a 14:00, en Cancha de basquet ball. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',6),(6,'2026-11-14 13:00:07.386068',_binary '','Te recordamos que Plantemos Arboles es del 15/11/2026 al 16/11/2026, de 10:00 a 14:00, en Cancha de basquet ball. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es mañana',6),(7,'2026-11-14 13:15:35.780183',_binary '','El cupo de Plantemos Arboles está lleno. Quedaste en la lista de espera, posición 1. Si alguien se da de baja antes de que empiece el evento, entras en su lugar y te avisamos.','SISTEMA','Estás en lista de espera',5),(8,'2026-11-14 13:15:42.158197',_binary '','El cupo de Plantemos Arboles está lleno. Quedaste en la lista de espera, posición 2. Si alguien se da de baja antes de que empiece el evento, entras en su lugar y te avisamos.','SISTEMA','Estás en lista de espera',4),(9,'2026-11-14 13:17:24.674597',_binary '','Se canceló tu registro en Plantemos Arboles.','SISTEMA','Inscripción cancelada',6),(10,'2026-11-14 13:17:24.707251',_binary '','Se abrió un lugar en Plantemos Arboles y, como seguías en la lista de espera, ahora ya tienes lugar (INSCRITO).','SISTEMA','¡Se liberó un lugar! Ya estás dentro',5),(11,'2026-11-14 13:17:24.785797',_binary '','Te recordamos que Plantemos Arboles es del 15/11/2026 al 16/11/2026, de 10:00 a 14:00, en Cancha de basquet ball. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es mañana',5),(12,'2026-11-14 13:17:55.553425',_binary '','El cupo de Plantemos Arboles está lleno. Quedaste en la lista de espera, posición 2. Si alguien se da de baja antes de que empiece el evento, entras en su lugar y te avisamos.','SISTEMA','Estás en lista de espera',6),(13,'2026-11-14 13:18:24.389630',_binary '','El evento Plantemos Arboles ahora será el 14/11/2026, de 10:00 a 14:00, en Cancha de basquet ball.','SISTEMA','Cambio de horario',3),(14,'2026-11-14 13:18:24.412639',_binary '','El evento Plantemos Arboles ahora será el 14/11/2026, de 10:00 a 14:00, en Cancha de basquet ball.','SISTEMA','Cambio de horario',2),(15,'2026-11-14 13:18:24.430638',_binary '','El evento Plantemos Arboles ahora será el 14/11/2026, de 10:00 a 14:00, en Cancha de basquet ball.','SISTEMA','Cambio de horario',5),(16,'2026-11-14 13:18:24.448634',_binary '','El evento Plantemos Arboles ahora será el 14/11/2026, de 10:00 a 14:00, en Cancha de basquet ball.','SISTEMA','Cambio de horario',4),(17,'2026-11-14 13:18:24.458640',_binary '','El evento Plantemos Arboles ahora será el 14/11/2026, de 10:00 a 14:00, en Cancha de basquet ball.','SISTEMA','Cambio de horario',6),(18,'2026-11-14 13:18:24.557146',_binary '','El evento Plantemos Arboles ya comenzó y no se liberó ningún lugar. Tu registro quedó como SIN CUPO.','SISTEMA','No alcanzaste cupo',4),(19,'2026-11-14 13:18:24.612693',_binary '','El evento Plantemos Arboles ya comenzó y no se liberó ningún lugar. Tu registro quedó como SIN CUPO.','SISTEMA','No alcanzaste cupo',6),(20,'2026-11-14 13:20:56.348685',_binary '','El evento Plantemos Arboles ahora será el 14/11/2026, de 10:00 a 13:21, en Cancha de basquet ball.','SISTEMA','Cambio de horario',3),(21,'2026-11-14 13:20:56.361336',_binary '','El evento Plantemos Arboles ahora será el 14/11/2026, de 10:00 a 13:21, en Cancha de basquet ball.','SISTEMA','Cambio de horario',2),(22,'2026-11-14 13:20:56.372350',_binary '','El evento Plantemos Arboles ahora será el 14/11/2026, de 10:00 a 13:21, en Cancha de basquet ball.','SISTEMA','Cambio de horario',5),(23,'2026-11-14 13:25:54.716587',_binary '','Ya puedes descargar tu constancia de Plantemos Arboles. Folio: ITCH-2026-00001.','SISTEMA','Tu constancia está lista',3),(24,'2026-11-14 13:25:54.831780',_binary '','Ya puedes descargar tu constancia de Plantemos Arboles. Folio: ITCH-2026-00002.','SISTEMA','Tu constancia está lista',2),(25,'2026-11-14 13:25:54.949728',_binary '','Ya puedes descargar tu constancia de Plantemos Arboles. Folio: ITCH-2026-00003.','SISTEMA','Tu constancia está lista',5),(26,'2026-11-17 07:30:18.521650',_binary '\0','Tu lugar en Carpinteria quedó confirmado: del 17/11/2026 al 21/11/2026, de 08:30 a 09:30, en Cancha de basquet ball. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',3),(27,'2026-11-17 07:30:18.616389',_binary '\0','Te recordamos que Carpinteria es del 17/11/2026 al 21/11/2026, de 08:30 a 09:30, en Cancha de basquet ball. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',3),(28,'2026-11-17 07:30:27.213874',_binary '\0','Tu lugar en Carpinteria quedó confirmado: del 17/11/2026 al 21/11/2026, de 08:30 a 09:30, en Cancha de basquet ball. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',2),(29,'2026-11-17 07:30:27.319466',_binary '\0','Te recordamos que Carpinteria es del 17/11/2026 al 21/11/2026, de 08:30 a 09:30, en Cancha de basquet ball. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',2),(30,'2026-11-17 07:30:33.322047',_binary '\0','Tu lugar en Carpinteria quedó confirmado: del 17/11/2026 al 21/11/2026, de 08:30 a 09:30, en Cancha de basquet ball. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',6),(31,'2026-11-17 07:30:33.444661',_binary '\0','Te recordamos que Carpinteria es del 17/11/2026 al 21/11/2026, de 08:30 a 09:30, en Cancha de basquet ball. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',6),(32,'2026-11-17 07:30:38.370464',_binary '\0','El cupo de Carpinteria está lleno. Quedaste en la lista de espera, posición 1. Si alguien se da de baja antes de que empiece el evento, entras en su lugar y te avisamos.','SISTEMA','Estás en lista de espera',5),(33,'2026-11-17 07:30:43.690770',_binary '\0','El cupo de Carpinteria está lleno. Quedaste en la lista de espera, posición 2. Si alguien se da de baja antes de que empiece el evento, entras en su lugar y te avisamos.','SISTEMA','Estás en lista de espera',4),(34,'2026-11-17 07:30:52.075209',_binary '\0','Se canceló tu registro en Carpinteria.','SISTEMA','Inscripción cancelada',3),(35,'2026-11-17 07:30:52.141492',_binary '\0','Se abrió un lugar en Carpinteria y, como seguías en la lista de espera, ahora ya tienes lugar (INSCRITO).','SISTEMA','¡Se liberó un lugar! Ya estás dentro',5),(36,'2026-11-17 07:30:52.239684',_binary '\0','Te recordamos que Carpinteria es del 17/11/2026 al 21/11/2026, de 08:30 a 09:30, en Cancha de basquet ball. No olvides tu código QR de cada día.','SISTEMA','Recordatorio: tu evento es hoy',5),(37,'2026-11-17 07:30:57.822924',_binary '\0','El cupo de Carpinteria está lleno. Quedaste en la lista de espera, posición 2. Si alguien se da de baja antes de que empiece el evento, entras en su lugar y te avisamos.','SISTEMA','Estás en lista de espera',3),(38,'2026-11-17 07:33:06.214638',_binary '\0','El evento Carpinteria ahora será del 17/11/2026 al 21/11/2026, de 07:30 a 09:30, en Cancha de basquet ball.','SISTEMA','Cambio de horario',2),(39,'2026-11-17 07:33:06.258655',_binary '\0','El evento Carpinteria ahora será del 17/11/2026 al 21/11/2026, de 07:30 a 09:30, en Cancha de basquet ball.','SISTEMA','Cambio de horario',6),(40,'2026-11-17 07:33:06.289310',_binary '\0','El evento Carpinteria ahora será del 17/11/2026 al 21/11/2026, de 07:30 a 09:30, en Cancha de basquet ball.','SISTEMA','Cambio de horario',5),(41,'2026-11-17 07:33:06.315411',_binary '\0','El evento Carpinteria ahora será del 17/11/2026 al 21/11/2026, de 07:30 a 09:30, en Cancha de basquet ball.','SISTEMA','Cambio de horario',4),(42,'2026-11-17 07:33:06.330663',_binary '\0','El evento Carpinteria ahora será del 17/11/2026 al 21/11/2026, de 07:30 a 09:30, en Cancha de basquet ball.','SISTEMA','Cambio de horario',3),(43,'2026-11-17 07:33:06.415481',_binary '\0','El evento Carpinteria ya comenzó y no se liberó ningún lugar. Tu registro quedó como SIN CUPO.','SISTEMA','No alcanzaste cupo',4),(44,'2026-11-17 07:33:06.438399',_binary '\0','El evento Carpinteria ya comenzó y no se liberó ningún lugar. Tu registro quedó como SIN CUPO.','SISTEMA','No alcanzaste cupo',3),(45,'2026-11-17 22:31:02.995712',_binary '\0','El evento Carpinteria ahora será del 17/11/2026 al 21/11/2026, de 07:30 a 21:30, en Cancha de basquet ball.','SISTEMA','Cambio de horario',2),(46,'2026-11-17 22:31:03.067909',_binary '\0','El evento Carpinteria ahora será del 17/11/2026 al 21/11/2026, de 07:30 a 21:30, en Cancha de basquet ball.','SISTEMA','Cambio de horario',6),(47,'2026-11-17 22:31:03.093919',_binary '\0','El evento Carpinteria ahora será del 17/11/2026 al 21/11/2026, de 07:30 a 21:30, en Cancha de basquet ball.','SISTEMA','Cambio de horario',5),(48,'2026-11-17 22:35:47.960744',_binary '\0','El evento Carpinteria ahora será del 17/11/2026 al 21/11/2026, de 07:30 a 23:50, en Cancha de basquet ball.','SISTEMA','Cambio de horario',2),(49,'2026-11-17 22:35:47.977777',_binary '\0','El evento Carpinteria ahora será del 17/11/2026 al 21/11/2026, de 07:30 a 23:50, en Cancha de basquet ball.','SISTEMA','Cambio de horario',6),(50,'2026-11-17 22:35:47.994852',_binary '\0','El evento Carpinteria ahora será del 17/11/2026 al 21/11/2026, de 07:30 a 23:50, en Cancha de basquet ball.','SISTEMA','Cambio de horario',5),(51,'2026-11-19 20:24:53.660067',_binary '\0','Tu lugar en Conferencia de IA quedó confirmado: el 07/12/2027, de 11:00 a 12:00, en Sala VideoWall R2. Recuerda que necesitas asistir todos los días para recibir tu constancia.','SISTEMA','Inscripción confirmada',2);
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reporte`
--

LOCK TABLES `reporte` WRITE;
/*!40000 ALTER TABLE `reporte` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `solicitudorganizador`
--

LOCK TABLES `solicitudorganizador` WRITE;
/*!40000 ALTER TABLE `solicitudorganizador` DISABLE KEYS */;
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
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `usuario`
--

LOCK TABLES `usuario` WRITE;
/*!40000 ALTER TABLE `usuario` DISABLE KEYS */;
INSERT INTO `usuario` VALUES (1,'Villavicencio','teodora.villavicencio@ejemplo.com',1,'noImagen.jpg','Teodora','MARL850312AB1','7471234567',4),(2,'Hernandez Lopez','carlos.hernandez@ejemplo.com',1,'noImagen.jpg','Carlos','23520101','7471112233',1),(3,'Garcia Torres','ana.garcia@ejemplo.com',1,'noImagen.jpg','Ana','23520102','7472223344',1),(4,'Sanchez Flores','miguel.sanchez@ejemplo.com',1,'noImagen.jpg','Miguel','23520103','7473334455',1),(5,'Mendoza Ruiz','laura.mendoza@ejemplo.com',1,'noImagen.jpg','Laura','23520104','7471000004',1),(6,'Ramirez Castillo','jorge.ramirez@ejemplo.com',1,'noImagen.jpg','Jorge','23520105','7471000005',1),(7,'Morales Diaz','sofia.morales@ejemplo.com',1,'noImagen.jpg','Sofia','DOC00001','7471000006',2),(8,'Navarro Ortiz','pedro.navarro@ejemplo.com',1,'noImagen.jpg','Pedro','NAOP900215XY3','7471000007',5),(9,'del Sistema','admin.eventoitch@itch.edu.mx',1,'noImagen.jpg','Administrador','ADMIN001','7470000000',3),(10,'Salgado Perez','rodrigo.salgado@itch.edu.mx',1,'noImagen.jpg','Rodrigo','ORGA0002','7470000001',4);
/*!40000 ALTER TABLE `usuario` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'tspproyecto'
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
