# Production Intelligence Platform - Makefile
# Cross-platform commands for common tasks

.PHONY: help setup start stop restart logs clean build test dev-backend dev-frontend

# Default target
help:
	@echo "Production Intelligence Platform - Available Commands"
	@echo ""
	@echo "  make setup          - Run initial setup (creates .env, checks dependencies)"
	@echo "  make start          - Start all services with Docker Compose"
	@echo "  make stop           - Stop all services"
	@echo "  make restart        - Restart all services"
	@echo "  make logs           - View logs from all services"
	@echo "  make logs-backend   - View backend logs only"
	@echo "  make logs-frontend  - View frontend logs only"
	@echo "  make build          - Build Docker images"
	@echo "  make clean          - Stop services and remove volumes"
	@echo "  make test           - Run backend tests"
	@echo "  make dev-backend    - Start backend in development mode"
	@echo "  make dev-frontend   - Start frontend in development mode"
	@echo "  make db-shell       - Connect to MySQL shell"
	@echo "  make backend-shell  - Connect to backend container shell"
	@echo ""

# Setup
setup:
	@if [ ! -f .env ]; then \
		cp .env.example .env; \
		echo "Created .env file. Please update with your configuration."; \
	else \
		echo ".env file already exists"; \
	fi

# Start services
start:
	docker-compose up -d
	@echo ""
	@echo "✓ Application started!"
	@echo "  Frontend: http://localhost"
	@echo "  Backend:  http://localhost:8080"
	@echo ""

# Stop services
stop:
	docker-compose down

# Restart services
restart: stop start

# View logs
logs:
	docker-compose logs -f

logs-backend:
	docker-compose logs -f backend

logs-frontend:
	docker-compose logs -f frontend

logs-mysql:
	docker-compose logs -f mysql

# Build images
build:
	docker-compose build

# Clean everything
clean:
	docker-compose down -v
	@echo "Cleaned up containers and volumes"

# Run tests
test:
	cd backend && mvn test

# Development mode
dev-backend:
	@echo "Starting MySQL..."
	@docker-compose up -d mysql
	@echo "Waiting for MySQL to be ready..."
	@sleep 10
	@echo "Starting backend..."
	cd backend && mvn spring-boot:run

dev-frontend:
	cd frontend && npm run dev

# Database shell
db-shell:
	docker-compose exec mysql mysql -u pip_user -p pip_db

# Backend shell
backend-shell:
	docker-compose exec backend /bin/sh

# Health check
health:
	@echo "Checking service health..."
	@curl -s http://localhost:8080/actuator/health | grep -q "UP" && echo "✓ Backend is healthy" || echo "✗ Backend is down"
	@curl -s http://localhost/ > /dev/null && echo "✓ Frontend is healthy" || echo "✗ Frontend is down"

# Install dependencies
install-backend:
	cd backend && mvn clean install -DskipTests

install-frontend:
	cd frontend && npm install

install: install-backend install-frontend
