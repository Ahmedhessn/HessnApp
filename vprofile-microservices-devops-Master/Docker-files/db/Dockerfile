FROM mysql:8.0.33
LABEL "Project"="Vprofile"
LABEL "Maintainer"="DevOps Team"

# Set environment variables
ENV MYSQL_ROOT_PASSWORD="vprodbpass"
ENV MYSQL_DATABASE="accounts"

# Copy database backup script
COPY db_backup.sql /docker-entrypoint-initdb.d/db_backup.sql

# Expose MySQL port
EXPOSE 3306

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=30s --retries=3 \
  CMD mysqladmin ping -h localhost || exit 1
