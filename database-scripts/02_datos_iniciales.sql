-- =====================================================================
-- EventoITCH · Datos iniciales (catálogos)
-- Ejecutar después de 01_crear_tablas.sql
--
-- tipousuario es obligatorio: sin los 5 tipos nadie puede registrarse.
-- categoria trae las categorías de ejemplo de los eventos.
-- Los usuarios, eventos e inscripciones de prueba vienen en el respaldo
-- completo docker/mysql/tspproyecto.sql (estructura + datos).
-- =====================================================================

USE tspproyecto;

INSERT INTO `tipousuario` VALUES (1,'Alumno del Tecnologico; se inscribe solo a los eventos','ESTUDIANTE'),(2,'Maestro; consulta asistencias de alumnos y se inscribe con solicitud','DOCENTE'),(3,'Acceso a todo el sistema y cambia los roles','ADMINISTRADOR'),(4,'Maneja sus eventos: agenda, inscripciones, asistencia, constancias y reportes','ORGANIZADOR'),(5,'Persona de otra institucion; se registra con su RFC y se inscribe con solicitud','INVITADO');

INSERT INTO `categoria` VALUES (1,'#0646ac','Ven y se tu mismo ',1,'Arte'),(2,'#36ddab','Ven a cantar',1,'Música'),(3,'#ff1900','Demuestra tus habilidades para ser gamer ',1,'Videojuegos'),(4,'#1ee65a','Realiza experimentos con cuidado ',1,'Experimentos de fisica'),(5,'#a96df3','Construcción ',0,'Ingeniería Civil'),(6,'#28a745','Torneos, rallys y actividades fisicas',1,'Deportivo');
