# Database Tier (`database/`)

PostgreSQL 16 database container for **Shopfront**.

- **Base image:** `postgres:16-alpine`
- **Port:** `5432`
- **Default database:** `shopfront_production`
- **Default user:** `shopfront`
- **Persistent volume mount:** `/var/lib/postgresql/data`

## Build & Run Standalone

```bash
docker build -t shopfront-database ./database
docker run -d --name shopfront-db -p 5432:5432 \
  -e POSTGRES_DB=shopfront_production \
  -e POSTGRES_USER=shopfront \
  -e POSTGRES_PASSWORD=shopfront_secret \
  -v shopfront_pgdata:/var/lib/postgresql/data \
  shopfront-database
```

Schema migrations and idempotent seed data are executed automatically by the `backend` container when it starts.
