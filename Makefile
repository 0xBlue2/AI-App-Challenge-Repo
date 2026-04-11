.PHONY: build dev test clean help

help:
	@echo "Available commands:"
	@echo "  make build          - Build frontend only"
	@echo "  make dev            - Build frontend and start backend server"
	@echo "  make test           - Run all tests (root + backend + frontend)"
	@echo "  make clean          - Remove build artifacts"
	@echo "  make backend-test   - Run backend tests only"
	@echo "  make frontend-test  - Run frontend tests only"

build:
	@echo "Building frontend..."
	@cd frontend && gleam run -m lustre/dev build app

dev: build
	@echo "Starting backend server..."
	@cd backend && gleam run

test:
	@echo "Running root tests..."
	@gleam test
	@echo "Running backend tests..."
	@cd backend && gleam test
	@echo "Running frontend tests..."
	@cd frontend && gleam test

backend-test:
	@cd backend && gleam test

frontend-test:
	@cd frontend && gleam test

clean:
	@echo "Cleaning build artifacts..."
	@rm -rf frontend/build frontend/priv
	@rm -rf backend/build
	@echo "Clean complete"
