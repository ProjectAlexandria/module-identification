FROM maven:3-eclipse-temurin-25 AS build

COPY pom.xml .
COPY example-structure example-structure
COPY src src

RUN mvn -B -ntp clean install

FROM eclipse-temurin:25

ENV JAVA_OPTS='-Xmx128m' \
    HEALTHCHECK_URL=http://localhost:8080/actuator/health

COPY --from=build /target/module-identification-*.jar /maven-module-identification.jar

CMD java -jar /maven-module-identification.jar

# Volume with shared data
VOLUME /alexandriadata

HEALTHCHECK --interval=10s --timeout=3s CMD wget --no-verbose --tries=1 --spider $HEALTHCHECK_URL || exit 1
