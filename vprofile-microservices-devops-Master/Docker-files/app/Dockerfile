FROM openjdk:11 AS build_image
LABEL "Project"="Vprofile"
LABEL "Maintainer"="DevOps Team"

# Install Maven
RUN apt-get update && \
    apt-get install -y maven git && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Clone and build the application
WORKDIR /build
RUN git clone https://github.com/devopshydclub/vprofile-project.git && \
    cd vprofile-project && \
    git checkout docker && \
    mvn clean install -DskipTests

# Runtime stage
FROM tomcat:9-jre11
LABEL "Project"="Vprofile"
LABEL "Maintainer"="DevOps Team"

# Remove default Tomcat webapps
RUN rm -rf /usr/local/tomcat/webapps/*

# Copy WAR file from build stage
COPY --from=build_image /build/vprofile-project/target/vprofile-v2.war /usr/local/tomcat/webapps/ROOT.war

# Expose port
EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
  CMD curl -f http://localhost:8080/ || exit 1

# Run Tomcat
CMD ["catalina.sh", "run"]
