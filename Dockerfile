# =====================================================================
# Imagen de Docker del sistema EventoITCH
# Se arma en dos etapas:
#   1) "construccion": compila el proyecto con Maven y genera el .jar
#   2) "ejecucion": una imagen ligera que solo tiene Java y el .jar
# Asi la imagen final no lleva Maven ni el codigo fuente.
# =====================================================================

# ---------- Etapa 1: compilar con Maven ----------
FROM eclipse-temurin:25-jdk AS construccion
WORKDIR /proyecto

# Primero se copian solo los archivos de Maven y se descargan las dependencias.
# Docker guarda este paso en cache: si solo cambia el codigo, no vuelve a descargar todo
COPY mvnw pom.xml ./
COPY .mvn .mvn
RUN chmod +x mvnw && ./mvnw dependency:go-offline -B

# Despues se copia el codigo y se arma el .jar (las pruebas se saltan porque necesitan la BD)
COPY src src
RUN ./mvnw package -DskipTests -B

# ---------- Etapa 2: imagen para ejecutar ----------
FROM eclipse-temurin:25-jre
WORKDIR /app

# Carpetas donde el sistema guarda las fotos y las constancias en PDF
# (en docker-compose.yml se conectan a un volumen para que no se pierdan)
RUN mkdir -p /app/imagenes/PDF

COPY --from=construccion /proyecto/target/*.jar app.jar

# Puerto donde escucha Spring Boot
EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
