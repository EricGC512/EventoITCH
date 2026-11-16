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

SET @@GLOBAL.GTID_PURGED=/*!80000 '+'*/ '3a486a32-f964-11f0-a921-74d4ddc7cf04:1-938';

--
-- Table structure for table `agenda`
--

DROP TABLE IF EXISTS `agenda`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `agenda` (
  `id` int NOT NULL AUTO_INCREMENT,
  `estadoDisponibilidad` enum('DISPONIBLE','OCUPADO') DEFAULT NULL,
  `fecha` date DEFAULT NULL,
  `horaFin` time DEFAULT NULL,
  `horaInicio` time DEFAULT NULL,
  `idEspacio` int DEFAULT NULL,
  `idEvento` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FK8pl5ap7cppu8ge6ofvbssns7j` (`idEspacio`),
  KEY `FKeyopt35cshihawnc0xisfxm70` (`idEvento`),
  CONSTRAINT `FK8pl5ap7cppu8ge6ofvbssns7j` FOREIGN KEY (`idEspacio`) REFERENCES `espacio` (`id`),
  CONSTRAINT `FKeyopt35cshihawnc0xisfxm70` FOREIGN KEY (`idEvento`) REFERENCES `evento` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `agenda`
--

LOCK TABLES `agenda` WRITE;
/*!40000 ALTER TABLE `agenda` DISABLE KEYS */;
INSERT INTO `agenda` VALUES (1,'DISPONIBLE','2026-11-03','12:00:00','10:00:00',1,2),(2,'OCUPADO','2026-11-03','16:00:00','12:00:00',4,3),(3,'OCUPADO','2026-11-05','16:00:00','12:00:00',2,4),(4,'OCUPADO','2026-12-31','11:30:00','10:30:00',2,4),(5,'OCUPADO','2026-11-12','12:00:00','11:00:00',1,2),(6,'OCUPADO','2027-12-12','12:00:00','11:00:00',5,5),(7,'OCUPADO','2027-12-07','12:00:00','11:00:00',4,3);
/*!40000 ALTER TABLE `agenda` ENABLE KEYS */;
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
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `categoria`
--

LOCK TABLES `categoria` WRITE;
/*!40000 ALTER TABLE `categoria` DISABLE KEYS */;
INSERT INTO `categoria` VALUES (1,'#0646ac','Ven y se tu mismo ',1,'Arte'),(2,'#36ddab','Ven a cantar',1,'Música'),(3,'#ff1900','Demuestra tus habilidades para ser gamer ',1,'Videojuegos'),(4,'#1ee65a','Realiza experimentos con cuidado ',1,'Experimentos de fisica'),(5,'#a96df3','Construcción ',0,'Ingeniería Civil');
/*!40000 ALTER TABLE `categoria` ENABLE KEYS */;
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
  PRIMARY KEY (`id`),
  KEY `FKlwqso1kproi7wu5xjfkd3maod` (`idCategoria`),
  KEY `FKjngce1xupanjxa4u4j5q8kpv` (`idEspacio`),
  KEY `FK4wj9gx3gr9j2fg989y5xgvwr` (`idOrganizador`),
  CONSTRAINT `FK4wj9gx3gr9j2fg989y5xgvwr` FOREIGN KEY (`idOrganizador`) REFERENCES `usuario` (`id`),
  CONSTRAINT `FKjngce1xupanjxa4u4j5q8kpv` FOREIGN KEY (`idEspacio`) REFERENCES `espacio` (`id`),
  CONSTRAINT `FKlwqso1kproi7wu5xjfkd3maod` FOREIGN KEY (`idCategoria`) REFERENCES `categoria` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `evento`
--

LOCK TABLES `evento` WRITE;
/*!40000 ALTER TABLE `evento` DISABLE KEYS */;
INSERT INTO `evento` VALUES (2,40,'Ser el mas Pro',_binary '\0','PROGRAMADO','Torneo de Fornite',3,1,1),(3,40,'Te interesa la IA ',_binary '\0','PROGRAMADO','Conferencia de IA',1,4,1),(4,100,'ven a cantar ',_binary '','PROGRAMADO','Torneo musical',2,2,1),(5,20,'Vuélvete loco por tus experimentos  y disfruta del evento ',_binary '\0','PROGRAMADO','Científicos',4,5,1);
/*!40000 ALTER TABLE `evento` ENABLE KEYS */;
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
  `tipoUsuario` enum('ADMINISTRADOR','DOCENTE','ESTUDIANTE','INVITADO','ORGANIZADOR') DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `usuario`
--

LOCK TABLES `usuario` WRITE;
/*!40000 ALTER TABLE `usuario` DISABLE KEYS */;
INSERT INTO `usuario` VALUES (1,'Villavicencio','teodora.villavicencio@ejemplo.com',1,'noImagen.jpg','Teodora','MARL850312AB1','7471234567','ORGANIZADOR'),(2,'Hernandez Lopez','carlos.hernandez@ejemplo.com',1,'noImagen.jpg','Carlos','23520101','7471112233','ESTUDIANTE'),(3,'Garcia Torres','ana.garcia@ejemplo.com',1,'noImagen.jpg','Ana','23520102','7472223344','ESTUDIANTE'),(4,'Sanchez Flores','miguel.sanchez@ejemplo.com',1,'noImagen.jpg','Miguel','23520103','7473334455','ESTUDIANTE');
/*!40000 ALTER TABLE `usuario` ENABLE KEYS */;
UNLOCK TABLES;
SET @@SESSION.SQL_LOG_BIN = @MYSQLDUMP_TEMP_LOG_BIN;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-13 14:06:24
