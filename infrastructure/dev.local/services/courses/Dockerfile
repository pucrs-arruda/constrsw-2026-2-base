# Resolve the pinned Courses dependencies through Maven Central during the build.
FROM maven:3.9.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml ./
RUN printf '%s\n' '<settings><mirrors><mirror><id>central-build</id><mirrorOf>*</mirrorOf><url>https://repo.maven.apache.org/maven2</url></mirror></mirrors></settings>' > /tmp/maven-settings.xml
RUN mvn -B -ntp -s /tmp/maven-settings.xml dependency:go-offline
COPY src ./src
COPY openapi.json openapi.yaml ./
COPY schemas ./schemas
RUN mvn -B -ntp -s /tmp/maven-settings.xml verify

FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
RUN addgroup -S courses && adduser -S courses -G courses
COPY --from=build --chown=courses:courses /app/target/courses-1.0.0.jar ./courses.jar
RUN apk add --no-cache curl
USER courses
EXPOSE 8080
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=70", "-jar", "/app/courses.jar"]
