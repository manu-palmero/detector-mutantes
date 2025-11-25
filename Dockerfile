# ========================================
# ETAPA 1: BUILD (Compilación optimizada)
# ========================================
FROM eclipse-temurin:17-jdk-alpine as build

# Instalar herramientas necesarias en una sola capa
RUN apk update && apk add --no-cache curl

# Establecer directorio de trabajo
WORKDIR /app

# Copiar solo archivos de configuración primero (mejor cache de Docker)
COPY gradle/ gradle/
COPY gradlew build.gradle settings.gradle ./

# Dar permisos de ejecución
RUN chmod +x ./gradlew

# Descargar dependencias (se cachea si no cambian)
RUN ./gradlew dependencies --no-daemon

# Copiar código fuente
COPY src/ src/

# Compilar con optimizaciones adicionales
RUN ./gradlew bootJar --no-daemon --build-cache --parallel

# ========================================
# ETAPA 2: RUNTIME (Imagen mínima)
# ========================================
FROM eclipse-temurin:17-jre-alpine

# Crear usuario no-root para seguridad
RUN addgroup -S spring && adduser -S spring -G spring

# Documentar puerto
EXPOSE 8080

# Copiar JAR con nombre simplificado
COPY --from=build /app/build/libs/*.jar app.jar

# Cambiar a usuario no-root
USER spring:spring

# Configurar JVM para contenedores
ENTRYPOINT ["java", "-XX:+UseContainerSupport", "-XX:+UnlockExperimentalVMOptions", "-XX:+UseCGroupMemoryLimitForHeap", "-jar", "/app.jar"]
