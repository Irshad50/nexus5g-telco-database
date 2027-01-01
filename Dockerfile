FROM postgres:16-alpine

COPY 01_schema.sql /docker-entrypoint-initdb.d/01_schema.sql
COPY 02_seed.sql /docker-entrypoint-initdb.d/02_seed.sql

RUN sed -i 's/\r$//' /docker-entrypoint-initdb.d/*.sql && chmod 644 /docker-entrypoint-initdb.d/*.sql

EXPOSE 5432

HEALTHCHECK --interval=10s --timeout=5s --retries=10 \
  CMD pg_isready -U "${POSTGRES_USER:-nexus_app}" -d "${POSTGRES_DB:-nexus5g}" || exit 1
