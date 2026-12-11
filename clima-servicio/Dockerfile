# =====================================================================
# Imagen de Docker del microservicio de clima (clima-servicio)
# Igual que la de EventoITCH: una etapa compila y otra solo ejecuta el .jar
# =====================================================================

# ---------- Etapa 1: compilar con Maven ----------
FROM eclipse-temurin:25-jdk AS construccion
WORKDIR /proyecto

COPY mvnw pom.xml ./
COPY .mvn .mvn
RUN chmod +x mvnw && ./mvnw dependency:go-offline -B

COPY src src
RUN ./mvnw package -DskipTests -B

# ---------- Etapa 2: imagen para ejecutar ----------
FROM eclipse-temurin:25-jre
WORKDIR /app

COPY --from=construccion /proyecto/target/*.jar app.jar

# El microservicio usa el puerto 8082 (server.port en su application.properties)
EXPOSE 8082

ENTRYPOINT ["java", "-jar", "app.jar"]
