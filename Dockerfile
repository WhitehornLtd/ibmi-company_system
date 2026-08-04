FROM eclipse-temurin:17-jre

WORKDIR /app

ADD https://repo1.maven.org/maven2/com/ibm/db2/jcc/11.5.9.0/jcc-11.5.9.0.jar db2jcc.jar
COPY dist/company-api.jar company-api.jar

ENV PORT=7000
EXPOSE 7000

ENTRYPOINT ["java", "-cp", "company-api.jar:db2jcc.jar", "ltd.whitehorn.company.App"]
