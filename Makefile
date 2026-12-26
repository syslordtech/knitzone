.PHONY: up down restart logs migrate seed test lint

up:
	@docker compose up -d

down:
	@docker compose down

restart:
	@docker compose down
	@docker compose up -d

logs:
	@docker compose logs -f

migrate:
	@docker exec knitzone-db psql -U knitzone -d knitzone -c "SELECT 1;"

seed:
	@docker exec knitzone-db psql -U knitzone -d knitzone -c "SELECT * FROM jobs;"

test:
	@cd api && npm test

lint:
	@cd api && npm run lint
