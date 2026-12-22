-- Shopfront PostgreSQL initialization script
-- Runs automatically when the PostgreSQL container initializes an empty volume.
-- Schema migrations and seed data are applied by the backend service on startup.

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Ensure the application user owns the database
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'shopfront') THEN
    CREATE ROLE shopfront WITH LOGIN PASSWORD 'shopfront_secret';
  END IF;
END
$$;

GRANT ALL PRIVILEGES ON DATABASE shopfront_production TO shopfront;
