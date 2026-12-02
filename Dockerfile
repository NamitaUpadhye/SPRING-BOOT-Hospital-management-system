# ---- Build stage ----
FROM maven:3.9.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
COPY src ./src
RUN mvn -q -DskipTests clean package

# ---- Run stage ----
FROM eclipse-temurin:21-jre
WORKDIR /app
COPY --from=build /app/target/*.jar app.jar

# Defaults for Render (can be overridden in the Render dashboard)
ENV SERVER_PORT=10000
ENV SPRING_PROFILES_ACTIVE=h2
ENV JAVA_TOOL_OPTIONS=-Xmx384m
EXPOSE 10000

ENTRYPOINT ["java", "-jar", "app.jar"]
