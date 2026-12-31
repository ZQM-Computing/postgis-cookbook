.PHONY: up down psql demo validate reset

up:
	docker compose up -d db
	bash scripts/wait_for_db.sh

down:
	docker compose down

psql:
	docker compose exec db psql -U patterns -d postgis_patterns

demo: up
	POSTGIS_CONFIRM_DESTRUCTIVE=postgis_patterns bash scripts/run_examples.sh

validate: up
	POSTGIS_CONFIRM_DESTRUCTIVE=postgis_patterns bash scripts/run_examples.sh

reset:
	@test "$(POSTGIS_CONFIRM_RESET)" = "postgis_patterns" || (echo "Set POSTGIS_CONFIRM_RESET=postgis_patterns only after confirming the disposable demo volume." >&2; exit 2)
	docker compose down --volumes
	docker compose up -d db
	POSTGIS_CONFIRM_DESTRUCTIVE=postgis_patterns bash scripts/run_examples.sh
