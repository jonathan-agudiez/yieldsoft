COMPOSE=docker compose --env-file .env.production -f docker-compose.prod.yml

prod-build:
	$(COMPOSE) build

prod-up:
	$(COMPOSE) up -d

prod-down:
	$(COMPOSE) down

prod-logs:
	$(COMPOSE) logs -f --tail=150

prod-migrate:
	$(COMPOSE) exec backend php artisan migrate --force

prod-seed-admin:
	$(COMPOSE) exec backend php artisan db:seed --class=UserSeeder --force

prod-empty-delivery:
	$(COMPOSE) exec backend php artisan yieldsoft:prepare-empty-delivery --force

prod-cache:
	$(COMPOSE) exec backend php artisan config:cache
	$(COMPOSE) exec backend php artisan route:cache
	$(COMPOSE) exec backend php artisan view:cache

prod-health:
	curl https://app.yieldsoft.net/api/healthz/live && echo ""
	curl https://app.yieldsoft.net/api/healthz/ready && echo ""
	curl https://app.yieldsoft.net/api/healthz && echo ""

test-backend:
	sh scripts/test-backend.sh

test-backend-down:
	docker compose -p yieldsoft-test -f docker-compose.test.yml down -v --remove-orphans
