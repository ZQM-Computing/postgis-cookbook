# postgis-cookbook — PostGIS Patterns & Best Practices for PostgreSQL

![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)
![GitHub](https://img.shields.io/github/stars/ZQM-Computing/postgis-cookbook?style=social)

<!-- ZQM-START -->
<!-- markdownlint-disable MD033 -->
<p align="center">
  <strong>ZQM Computing — Geospatial Engineering & Scientific Computing</strong><br>
  <a href="https://github.com/ZQM-Computing">ZQM Computing</a> •
  <a href="https://github.com/ZQM-Labs">ZQM Labs</a>
</p>
<!-- markdownlint-enable MD033 -->
<!-- ZQM-END -->

[![Validate examples](https://github.com/ZQM-Computing/postgis-cookbook/actions/workflows/validate.yml/badge.svg)](https://github.com/ZQM-Computing/postgis-cookbook/actions)


## Purpose and scope

A runnable **PostgreSQL/PostGIS spatial database cookbook** for GIS analysts, backend developers, and data engineers. Learn spatial SQL, GiST/SP-GiST/BRIN indexes, spatial joins, K-nearest-neighbor (KNN) queries, CRS/SRID management, geometry validation, partitioning, query-plan analysis, and vector tiles with `ST_AsMVT`. Synthetic fixtures and automated checks make the examples reproducible; workload-specific performance and production suitability still require validation.

The examples use a small, synthetic dataset shaped like a Florida county: service areas, sites, parcels, and sensor observations. Every pattern answers a practical question, runs against the sample data, and calls out the trade-off or anti-pattern that matters in production.

**Who this is for:** GIS analysts moving into spatial database work, backend and data engineers adding geospatial queries to PostgreSQL, and geospatial architects who need reproducible, tested examples instead of one-off snippets. Think of it as a PostGIS tutorial you can actually run — every example executes end-to-end against the included Docker demo and is verified by CI.

### Design principles

1. **Store coordinates deliberately.** The examples store longitude/latitude as `geometry(..., 4326)`, use `geography` for meter-based distance and area, and transform to Florida State Plane East (EPSG:2236) when a projected measurement is the point.
2. **Let the index participate.** Predicates are written so PostgreSQL can use spatial indexes — `ST_DWithin` instead of filtering on a computed `ST_Distance`, and no unnecessary transform wrapped around the indexed column.
3. **Prefer boring, observable SQL.** Each example names its output columns, shows the plan-reading hook in comments, and avoids hiding the important operation inside a framework.
4. **Separate the demo from the decision.** Synthetic data makes the patterns runnable; the guide explains when the same choice would — or would not — scale to millions of rows.

## Status

**Status:** Active, public.

**What this repository is:** A runnable cookbook of practical PostGIS SQL examples covering GiST/SP-GiST/BRIN indexing, spatial joins and nearest-neighbor (KNN) queries, CRS and SRID management, and vector-tile generation.

**What it contributes:** Part of the ZQM Computing geospatial portfolio. It provides runnable PostGIS SQL examples and operational guidance for spatial database workflows; validate behavior and performance against your own schema, data volume, query patterns, and PostgreSQL/PostGIS versions. The umbrella index for the series is [geospatial-cookbooks](https://github.com/ZQM-Computing/geospatial-cookbooks).

**Validation scope:** The included examples and CI checks exercise the documented SQL against the synthetic demo fixture. The fixture is useful for correctness and smoke tests, not representative performance benchmarking; CI does not establish production readiness or successful recovery procedures.

## Installation

See [docs/installation.md](docs/installation.md) for software setup, platform prerequisites, and verification boundaries.

## Prerequisites

### Installation

There is no application package to install. The local Docker Compose database is the runtime for the SQL examples; follow [Quick start](#quick-start) to create it and execute the suite.

## Quickstart

### Quick start

Requirements: Docker Engine or Docker Desktop with Compose v2. Make is optional. The demo container uses PostgreSQL 16 / PostGIS 3.4, binds its host port to `127.0.0.1`, and requires a unique password from the ignored local `.env` file. The example runner truncates and reloads synthetic demo tables and therefore requires an explicit `POSTGIS_CONFIRM_DESTRUCTIVE=postgis_patterns` acknowledgement. Do not expose this Compose configuration or reuse it for shared or production data.

```bash
git clone https://github.com/ZQM-Computing/postgis-cookbook.git
cd postgis-cookbook
cp .env.example .env
# Edit .env and replace the placeholder password.
docker compose up -d db
POSTGIS_CONFIRM_DESTRUCTIVE=postgis_patterns bash scripts/run_examples.sh
```

The runner waits for PostgreSQL, creates the extensions and sample data, executes every pattern, and finishes with smoke-test assertions. CI then executes the read-only `EXPLAIN (ANALYZE, BUFFERS)` benchmark harness to catch query regressions and syntax/runtime errors; the tiny fixture is not a performance benchmark.

Useful commands:

```bash
make psql       # open psql in the demo database
POSTGIS_CONFIRM_DESTRUCTIVE=postgis_patterns make validate  # rerun the destructive example + assertion suite
POSTGIS_CONFIRM_RESET=postgis_patterns make reset  # DESTRUCTIVE: remove the demo volume
make down       # stop the database, keeping the volume
```

If Make is unavailable, use `docker compose` directly and run the SQL files in the order listed under [Manual run](#manual-run).

### Manual run

```bash
# Required acknowledgement: the sample-data SQL truncates/reloads demo tables.
: "${POSTGIS_CONFIRM_DESTRUCTIVE:?Set to postgis_patterns only after confirming this is the disposable demo database}"
[[ "$POSTGIS_CONFIRM_DESTRUCTIVE" == "postgis_patterns" ]]
docker compose up -d db
bash scripts/wait_for_db.sh

docker compose exec -T db psql -U patterns -d postgis_patterns -v ON_ERROR_STOP=1 < sql/00_extensions_and_schema.sql
docker compose exec -T db psql -U patterns -d postgis_patterns -v ON_ERROR_STOP=1 < sql/01_sample_data.sql
docker compose exec -T db psql -U patterns -d postgis_patterns -v ON_ERROR_STOP=1 < patterns/01_indexing.sql
# Continue with patterns/02_spatial_joins.sql through patterns/08_environmental_constraints.sql,
# then examples/07-environmental-constraints/run.sql and tests/assertions.sql.
```

## Examples / Patterns

### Patterns

| Pattern | Question it answers | File |
| --- | --- | --- |
| Indexing | Which index belongs on this geometry or timestamp? | [`patterns/01_indexing.sql`](patterns/01_indexing.sql) |
| Spatial joins | How do I join, filter by distance, and find nearest neighbors efficiently? | [`patterns/02_spatial_joins.sql`](patterns/02_spatial_joins.sql) |
| Coordinate systems | When should I use geometry, geography, or a projected CRS? | [`patterns/03_coordinate_systems.sql`](patterns/03_coordinate_systems.sql) |
| Tiling and simplification | How do I prepare polygons for fast web delivery? | [`patterns/04_tiling_and_simplification.sql`](patterns/04_tiling_and_simplification.sql) |
| Data quality | How do I find invalid, duplicate, empty, or mixed-SRID data? | [`patterns/05_data_quality.sql`](patterns/05_data_quality.sql) |
| Partitioning and maintenance | How do I keep a growing spatial table observable and manageable? | [`patterns/06_partitioning_and_maintenance.sql`](patterns/06_partitioning_and_maintenance.sql) |
| Security / multi-tenant access | How do I restrict which spatial features a role can see? | [`patterns/07_row_level_security.sql`](patterns/07_row_level_security.sql) |
| Environmental constraints / exhibit prep | How do I screen synthetic parcels against wetland/flood indicators with provenance and QA flags? | [`patterns/08_environmental_constraints.sql`](patterns/08_environmental_constraints.sql) |

Read [`docs/pattern-guide.md`](docs/pattern-guide.md) for the decision rules behind the SQL, [`docs/production-runbook.md`](docs/production-runbook.md) for ingestion, query-plan, migration, security, and recovery checklists, and [`scripts/benchmark_queries.sql`](scripts/benchmark_queries.sql) for a read-only query-plan inspection harness.

### Rank 1: environmental GIS subcontract production evidence

The [synthetic environmental constraints exhibit example](examples/07-environmental-constraints/README.md) demonstrates database-side intersection, source coverage, QA and map-series data preparation for environmental and engineering consultants. Such outputs support the **type of production workflow** a consulting firm may subcontract; this example is **not evidence of a completed client engagement**.

**Synthetic geometry only; desktop/database work only.** It is not a field wetland delineation, jurisdictional determination, Phase I environmental site assessment, survey, regulatory approval or professional certification. The source and retrieval-date register and explicit unknown-coverage flags are required. Calculations use Florida State Plane East EPSG:2236 (US survey feet) and convert ft² to acres; dataset resolution, license, effective date, and uncertainty require separate professional verification before real-world use.

### Migration discovery service application

For engineering and environmental teams considering a change of spatial
database or data pipeline, the [migration discovery template](docs/migration-discovery.md)
maps the cookbook's technical patterns to a bounded commercial assessment.
It covers source inventory, CRS and geometry correctness, data reconciliation,
security, cutover risks, acceptance checks, and a separate implementation
scope. ZQM Computing's proposed discovery fee is **$2,000–$4,000**, subject
to confirmed scope and contracting terms; the open-source cookbook remains
free to use.

This template is **not** a completed client project or production migration
case study. It makes no claim of savings, regulatory certification or
deployment readiness. For a fit discussion, contact
[ZQM Computing](mailto:zqmcomputing@gmail.com) without sending credentials
or confidential datasets by ordinary email.

### How the patterns fit together

```mermaid
flowchart LR
    A[Source spatial data] --> B[Staging + data-quality gates]
    B --> C[Typed PostGIS layers<br/>geometry type + SRID enforced]
    C --> D[Index strategy<br/>GiST / geography / BRIN / partial]
    D --> E[Spatial joins + KNN]
    D --> F[Partitioning + maintenance]
    E --> G[Analysis + APIs]
    F --> G
    C --> H[Subdivision + simplification]
    H --> I[Vector tiles + web delivery]
```

The operating model is deliberate: validate before promotion, enforce coordinate semantics in the schema, index for the predicates the application actually runs, and simplify only at the delivery boundary.

### Repository layout

```text
.
├── docs/pattern-guide.md      # decision rules, anti-patterns, production checklist
├── docs/production-runbook.md # ingest QA, plan review, security, recovery
├── scripts/benchmark_queries.sql # repeatable EXPLAIN ANALYZE harness
├── sql/                       # extensions, schema, and deterministic sample data
├── patterns/                  # numbered, runnable pattern files
├── scripts/                   # database wait + full-suite runner
├── tests/assertions.sql       # smoke tests for the demo dataset and patterns
├── docker-compose.yml         # local PostGIS 3.4 / PostgreSQL 16
└── Makefile                   # up, psql, validate, reset, down
```

## Validation

### Documentation and validation

For setup instructions, reproducible examples, data provenance, CRS/SRID assumptions, security guidance, and dependency labels, follow the [ZQM geospatial repository documentation standard](https://github.com/ZQM-Computing/geospatial-cookbooks/blob/main/docs/repository-documentation-standard.md).

The configured CI workflow is the source of truth for automated checks. A passing workflow establishes only that its checks passed for that commit; it does not certify production deployment or prove that every dependency and operating environment was covered.

## Coordinate reference systems and spatial semantics

The examples store longitude/latitude in `geometry(..., 4326)`, use `geography` for meter-based distance and area, and transform to Florida State Plane East (EPSG:2236) when a projected measurement is appropriate. EPSG:2236 uses US survey feet; convert units explicitly when reporting acres or other measures. GeoJSON and projected geometries are not interchangeable without a deliberate transformation. These examples do not establish survey accuracy or legal parcel boundaries.

## Data provenance and licensing

All features are synthetic. Coordinates fall around Volusia County, Florida so the projected-CRS examples are geographically sensible, but the parcels, sites, service areas, and observations do not represent real property, infrastructure, or people.

The bundled database and all example features are synthetic, geographically shaped around Volusia County only for demonstration. No real property, infrastructure, or people are represented. Repository code is MIT-licensed; PostgreSQL, PostGIS, Docker images, and any user-supplied datasets retain their own licenses and terms. Do not infer source rights or suitability from a synthetic example.

## Performance and operational limits

### Distribution-aware spatial-index benchmark

To compare GiST behavior across different point distributions, run the optional experiment after the demo database is initialized:

```bash
docker compose exec -T db psql -U patterns -d postgis_patterns -v ON_ERROR_STOP=1 < scripts/benchmark_spatial_index.sql
```

The script creates two temporary 200,000-point datasets (uniform and four-cluster), builds GiST indexes, runs `ANALYZE`, and captures planner-selected, index-eligible, and sequential-scan plans with `EXPLAIN (ANALYZE, BUFFERS, SETTINGS)`. It verifies bounding-box result counts against exact intersection counts. All benchmark tables are temporary and disappear when the psql session ends; existing demo tables are not modified.

This is a controlled experiment, not a universal index-performance claim. Planner settings are toggled only to expose alternative plans; the planner-selected plan is the operational baseline. Compare actual rows, buffers, planning/execution time, and the dataset profile. Repeat on representative production-like geometries, selectivities, hardware, and PostgreSQL/PostGIS versions before changing index strategy. Timings from this script have not been collected or asserted by CI.

### Production notes

- Pin the PostGIS and PostgreSQL versions in real deployments; spatial function behavior and planner statistics are part of your platform contract.
- Build large production indexes with `CREATE INDEX CONCURRENTLY` through a migration process that can tolerate its transaction rules. The demo uses ordinary index creation so the files stay runnable as a suite.
- Re-run `ANALYZE` after bulk loads and before judging a query plan.
- Treat geometry validity, SRID consistency, and backup/restore testing as operational requirements, not cleanup tasks.
- Benchmark with representative data volume and distributions. A pattern that wins on 24 parcels can lose on 24 million.

## Security

The Compose database enables PostgreSQL `trust` authentication and binds the host port to `127.0.0.1`; this is for the disposable local demo only. Never expose or reuse it for shared or production data. Treat database contents and SQL inputs as sensitive/untrusted, use least-privilege roles and reviewed authentication in real deployments, and do not commit credentials or private parcel/utility records. Follow [SECURITY.md](SECURITY.md) for vulnerability reporting.

## Relationships

### Relationships

- **Analytical companion:** [duckdb-spatial-cookbook](https://github.com/ZQM-Computing/duckdb-spatial-cookbook) explores similar analytical questions with an embedded engine.
- **Network-analysis extension:** [pgrouting-cookbook](https://github.com/ZQM-Computing/pgrouting-cookbook) demonstrates routing patterns on PostGIS.
- **Portfolio index:** [geospatial-cookbooks](https://github.com/ZQM-Computing/geospatial-cookbooks) is a documentation index; these links do not imply a shared runtime or deployment.

### Related repositories

- [duckdb-spatial-cookbook](https://github.com/ZQM-Computing/duckdb-spatial-cookbook) — DuckDB Spatial patterns for analytical geospatial SQL: GeoParquet, spatial joins, KNN, H3 aggregation — no server required
- [pgrouting-cookbook](https://github.com/ZQM-Computing/pgrouting-cookbook) — pgRouting network analysis on PostGIS: shortest path, driving distance, isochrones, turn restrictions, traffic-aware routing
- [geopandas-cookbook](https://github.com/ZQM-Computing/geopandas-cookbook) — GeoPandas/Shapely patterns for Python geospatial workflows: spatial joins, CRS handling, overlays, interpolation, performance
- [gdal-cookbook](https://github.com/ZQM-Computing/gdal-cookbook) — GDAL/OGR command-line patterns: conversion, reprojection, clipping, mosaicking — runnable examples; validate against your GDAL version and target data
- [stac-cookbook](https://github.com/ZQM-Computing/stac-cookbook) — STAC patterns for geospatial data discovery: catalogs, item validation, search API, bulk operations, cloud deployment
- [maplibre-cookbook](https://github.com/ZQM-Computing/maplibre-cookbook) — MapLibre GL JS patterns for frontend vector tile rendering: custom layers, 3D terrain, performance tuning, interactive maps
- [cog-cookbook](https://github.com/ZQM-Computing/cog-cookbook) — Cloud Optimized GeoTIFF patterns: creation, validation, TiTiler serving, xarray integration, performance benchmarking
- [geoparquet-cookbook](https://github.com/ZQM-Computing/geoparquet-cookbook) — GeoParquet patterns for columnar geospatial analytics: partitioning, predicate pushdown, DuckDB/Spark integration
- [h3-cookbook](https://github.com/ZQM-Computing/h3-cookbook) — H3 hexagonal grid patterns: indexing, aggregation, visualization, grid comparisons, performance benchmarks
- [qgis-resources](https://github.com/ZQM-Computing/qgis-resources) — QGIS expressions, PyQGIS snippets, Processing scripts, styles, and QField field-collection guides
- [geospatial-api-reference](https://github.com/ZQM-Computing/geospatial-api-reference) — OGC API – Features reference implementation with FastAPI and PostGIS backends
- [ollama-fleet-cookbook](https://github.com/ZQM-Computing/ollama-fleet-cookbook) — Ollama fleet operations: model management, health checks, load-spreading, VRAM budgeting, dependency-light RAG
- [proxmox-ceph-operations](https://github.com/ZQM-Computing/proxmox-ceph-operations) — Proxmox VE + Ceph operations runbooks: health checks, backup discipline, OSD replacement, upgrade checklists
- [geospatial-cookbooks](https://github.com/ZQM-Computing/geospatial-cookbooks) — Umbrella index for all ZQM geospatial pattern repos

## Maintenance

### Maintenance

Maintained by ZQM Computing. The configured validation workflow is the source of truth for automated checks on the exact commit. The tiny synthetic fixture and query-plan checks are not representative production benchmarks; repeat performance and recovery testing on representative data, hardware, and PostgreSQL/PostGIS versions before deployment.

### Maintainer

Maintained by [ZQM Computing](https://github.com/ZQM-Computing). Patterns distilled from production geospatial platform and spatial data engineering work by Alex Zelenski, GISP.

## Contributing

Issues and pull requests are welcome — especially patterns with a runnable example, the production problem it solves, and the trade-off it makes. Please keep examples deterministic and free of real parcel, utility, customer, or otherwise sensitive data. See [`CONTRIBUTING.md`](https://github.com/ZQM-Computing/postgis-cookbook/blob/main/CONTRIBUTING.md).

## License

MIT — see [`LICENSE`](https://github.com/ZQM-Computing/postgis-cookbook/blob/main/LICENSE).

*Part of [ZQM Computing](https://github.com/ZQM-Computing) — geospatial engineering, scientific computing, and infrastructure patterns; the geospatial arm of [ZQM Labs](https://zqmlabs.com), makers of Z's Quests & Mischief location games.*
