# Installation and runtime prerequisites

## Supported local demo

The SQL examples run against the repository's Docker Compose database:

- Docker Engine or Docker Desktop with Docker Compose v2.
- PostgreSQL 16 with PostGIS 3.4, as defined by the demo stack.
- Bash for the repository runner; `psql` is available in the database container.
- A free local host port as declared by the Compose file; the README requires loopback-only binding.

From a clean checkout:

```bash
docker --version
docker compose version
cp .env.example .env
# Edit .env and replace the placeholder with a unique local password.
docker compose up -d db
POSTGIS_CONFIRM_DESTRUCTIVE=postgis_patterns bash scripts/run_examples.sh
```

The runner waits for the database, creates required extensions and synthetic data, executes patterns, and runs assertions. **The sample-data script truncates and reloads the demo tables.** The runner therefore refuses to execute unless `POSTGIS_CONFIRM_DESTRUCTIVE=postgis_patterns` is explicitly set. This is an operator acknowledgement, not automatic proof that the target is disposable. Review the Compose project, container, volume, image, and loopback port before starting. Compose requires `POSTGIS_PASSWORD` from the local ignored `.env` file; network clients must authenticate. Never expose the service or reuse its database for shared/production data.

## Optional validation

If using Make, inspect the target definitions first. `make reset` is destructive because it removes the demo volume; use it only after confirming the exact Compose project and disposable volume. Do not execute it against any shared database.

**Status: README documents a runnable Docker demo and CI SQL checks; no independent clean-machine install was performed in this audit.**
