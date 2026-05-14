.PHONY: help start stop restart logs logs-backend logs-frontend logs-mongodb build rebuild up down clean status shell-backend shell-frontend

help:
	@echo "Advanced Computer Lab - Docker Commands"
	@echo ""
	@echo "Available commands:"
	@echo "  make start              - Start all services (same as 'make up')"
	@echo "  make stop               - Stop all services (same as 'make down')"
	@echo "  make restart            - Restart all services"
	@echo "  make build              - Build Docker images"
	@echo "  make rebuild            - Rebuild Docker images without cache"
	@echo "  make logs               - View logs from all services"
	@echo "  make logs-backend       - View backend logs"
	@echo "  make logs-frontend      - View frontend logs"
	@echo "  make logs-mongodb       - View MongoDB logs"
	@echo "  make status             - Show status of all services"
	@echo "  make clean              - Stop services and remove volumes"
	@echo "  make shell-backend      - Access backend container shell"
	@echo "  make shell-frontend     - Access frontend container shell"
	@echo "  make up                 - Start all services"
	@echo "  make down               - Stop all services"

start: up

up:
	docker-compose up -d
	@echo ""
	@echo "Services are starting..."
	@sleep 3
	@docker-compose ps
	@echo ""
	@echo "Frontend:  http://localhost:3000"
	@echo "Backend:   http://localhost:5000"

stop: down

down:
	docker-compose down

restart:
	docker-compose restart
	@echo ""
	@echo "Services restarted"
	@docker-compose ps

build:
	docker-compose build

rebuild:
	docker-compose build --no-cache

logs:
	docker-compose logs -f

logs-backend:
	docker-compose logs -f backend

logs-frontend:
	docker-compose logs -f frontend

logs-mongodb:
	docker-compose logs -f mongodb

status:
	docker-compose ps

clean:
	docker-compose down -v
	@echo "All services stopped and volumes removed"

shell-backend:
	docker-compose exec backend sh

shell-frontend:
	docker-compose exec frontend sh

.DEFAULT_GOAL := help
