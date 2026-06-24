# --- Etapa 1: Construcción y Generación Estática ---
FROM maven:3.9-eclipse-temurin-17 AS builder
WORKDIR /app

# Copiar el archivo de configuración de Maven para aprovechar la caché de capas de Docker
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Copiar el código fuente y ejecutar el generador
COPY src ./src
RUN mvn clean compile exec:java

# --- Etapa 2: Servidor de Producción Ultra Ligero ---
FROM nginx:1.25-alpine

# Copiar los archivos estáticos generados en la Etapa 1 al directorio de Nginx
COPY --from=builder /app/output /usr/share/nginx/html

# Exponer el puerto estándar HTTP
EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]