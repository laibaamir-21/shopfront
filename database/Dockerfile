# Database Tier - PostgreSQL 16 for Shopfront
FROM postgres:16-alpine

# Default database environment variables (can be overridden by docker-compose or k8s)
ENV POSTGRES_DB=shopfront_production
ENV POSTGRES_USER=shopfront
ENV POSTGRES_PASSWORD=shopfront_secret

# Initialization script runs automatically on first container start
# when the data volume is empty
COPY init/ /docker-entrypoint-initdb.d/

EXPOSE 5432

# Healthcheck so dependent services (backend) wait until Postgres is ready
HEALTHCHECK --interval=10s --timeout=5s --start-period=10s --retries=5 \
  CMD pg_isready -U "$POSTGRES_USER" -d "$POSTGRES_DB" || exit 1
