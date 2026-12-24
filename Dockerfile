
# ==========================================================
# Stage 1: Build Spring3Hibernate application
# ==========================================================
FROM maven:3.9.9-eclipse-temurin-8 AS builder

LABEL stage="build"

WORKDIR /usr/src/spring3hibernate

# Copy Maven project files
COPY pom.xml ./
COPY src ./src

# Build WAR without triggering the outdated OWASP NVD 1.1 feed.
# Security scanning should be executed separately in CI/CD.
RUN mvn -B -ntp \
    -Ddependency-check.skip=true \
    clean package \
    && test -f target/Spring3HibernateApp.war

# ==========================================================
# Stage 2: Runtime image
# ==========================================================
FROM tomcat:9.0-jre8-temurin

LABEL maintainer="OpsTree"
LABEL application="Spring3HibernateApp"
LABEL description="Spring 3 Hibernate sample web application"

# Remove default Tomcat applications
RUN rm -rf /usr/local/tomcat/webapps/*

# Copy generated WAR into Tomcat
COPY --from=builder \
    /usr/src/spring3hibernate/target/Spring3HibernateApp.war \
    /usr/local/tomcat/webapps/ROOT.war

# Create upload directory
RUN mkdir -p /usr/local/tomcat/uploads \
    && chown -R root:root /usr/local/tomcat/uploads

WORKDIR /usr/local/tomcat

# Tomcat HTTP port
EXPOSE 8080

# Start Tomcat in foreground
CMD ["catalina.sh", "run"]

