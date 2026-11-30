FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /build
COPY api/pom.xml .
RUN mvn -B -q dependency:go-offline
COPY api/src ./src
RUN mvn -B -q package -DskipTests && cp target/spring-petclinic-rest-*.jar app.jar

FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
RUN addgroup -S petclinic && adduser -S petclinic -G petclinic
COPY --from=build /build/app.jar app.jar
USER petclinic
EXPOSE 9966
HEALTHCHECK --interval=5s --timeout=5s --start-period=40s --retries=24 \
  CMD wget -q -O /dev/null http://127.0.0.1:9966/petclinic/actuator/health 2>/tmp/health || grep -q 401 /tmp/health
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75", "-jar", "app.jar"]
