
# Build stage
FROM eclipse-temurin:21-jdk AS build

WORKDIR /app

# Copy Maven Wrapper and project configuration
COPY .mvn/ .mvn/
COPY mvnw pom.xml ./

# Make Maven Wrapper executable
RUN chmod +x mvnw

# Download dependencies
RUN ./mvnw dependency:go-offline -B

# Copy application source code
COPY src/ src/

# Build executable Spring Boot JAR
RUN ./mvnw clean package -DskipTests -B

# Runtime stage
FROM eclipse-temurin:21-jre

WORKDIR /app

# Create non-root user
RUN useradd --system --uid 10001 appuser

# Copy executable JAR from build stage
COPY --from=build /app/target/spring-ai-rag-demo-0.0.1-SNAPSHOT.jar app.jar

# Run application as non-root user
USER 10001

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
