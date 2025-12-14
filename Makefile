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

# Build and push to Docker Hub
push:
	docker build -t soldatovdev/mikrotik-netwatch-gateway .
	docker push soldatovdev/mikrotik-netwatch-gateway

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