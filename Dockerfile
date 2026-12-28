# Runtime stage
FROM tomcat:9.0.125-jre21-temurin-noble

# Install curl for application health checks
RUN apt-get update \
    && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*

# Deploy the application built by Jenkins
COPY target/jpetstore.war \
    /usr/local/tomcat/webapps/jpetstore.war

# Check application availability
HEALTHCHECK --interval=30s \
    --timeout=5s \
    --start-period=60s \
    --retries=3 \
    CMD curl --fail --silent http://127.0.0.1:8080/jpetstore/ || exit 1

EXPOSE 8080

CMD ["catalina.sh", "run"]
