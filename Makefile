.PHONY: build run stop clean publish

# Build and run the application
build:
	docker compose build

run:
	docker compose up -d

# Stop and clean
stop:
	docker compose down

clean: stop
	docker rmi soldatovdev/mikrotik-netwatch-gateway || true

# Build and push to Docker Hub (multi-platform)
push:
	@if ! docker buildx ls | grep -q "multiplatform-builder"; then \
		docker buildx create --name multiplatform-builder --use --bootstrap; \
	else \
		docker buildx use multiplatform-builder; \
	fi
	docker buildx build --platform linux/amd64,linux/arm64 -t soldatovdev/mikrotik-netwatch-gateway --push .

# Development commands
dev-build:
	go build -o netwatch-gateway .

dev-run:
	GET_REQUEST=http://host.docker.internal:8080/isDisabled ./netwatch-gateway

# Test the running application
test:
	curl http://localhost:8090/

# View logs
logs:
	docker compose logs -f

# Full deployment workflow
deploy: clean push
	@echo "Deployed to Docker Hub: soldatovdev/mikrotik-netwatch-gateway"