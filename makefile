# Variables
IMAGE_NAME = my-node-app
CONTAINER_NAME = my-node-app-container
PORT = 3000

# Default target
.PHONY: help
help:
	@echo "Available commands:"
	@echo "  build     - Build the Docker image"
	@echo "  run       - Run the container"
	@echo "  dev       - Run container with volume mounting for development"
	@echo "  stop      - Stop the running container"
	@echo "  clean     - Remove container and image"
	@echo "  logs      - Show container logs"
	@echo "  shell     - Open shell in running container"
	@echo "  install   - Install npm dependencies locally"
	@echo "  test      - Run tests in container"

# Build the Docker image
.PHONY: build
build:
	@echo "Building Docker image..."
	docker build -t $(IMAGE_NAME) .

# Run the container
.PHONY: run
run: build
	@echo "Running container..."
	docker run -d -p $(PORT):$(PORT) --name $(CONTAINER_NAME) $(IMAGE_NAME)
	@echo "Application running at http://localhost:$(PORT)"

# Development mode with volume mounting
.PHONY: dev
dev: build
	@echo "Running in development mode..."
	docker run -it --rm -p $(PORT):$(PORT) \
		-v $(PWD):/app \
		-v /app/node_modules \
		--name $(CONTAINER_NAME)-dev \
		$(IMAGE_NAME)

# Stop the container
.PHONY: stop
stop:
	@echo "Stopping container..."
	-docker stop $(CONTAINER_NAME)
	-docker stop $(CONTAINER_NAME)-dev

# Clean up containers and images
.PHONY: clean
clean: stop
	@echo "Cleaning up..."
	-docker rm $(CONTAINER_NAME)
	-docker rm $(CONTAINER_NAME)-dev
	-docker rmi $(IMAGE_NAME)

# Show logs
.PHONY: logs
logs:
	docker logs -f $(CONTAINER_NAME)

# Open shell in container
.PHONY: shell
shell:
	docker exec -it $(CONTAINER_NAME) /bin/sh

# Install dependencies locally
.PHONY: install
install:
	npm install

# Run tests in container
.PHONY: test
test: build
	docker run --rm $(IMAGE_NAME) npm test

# Rebuild and restart
.PHONY: restart
restart: stop clean run

# Show container status
.PHONY: status
status:
	@echo "Container status:"
	docker ps -a --filter name=$(CONTAINER_NAME)