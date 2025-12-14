# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a simple Go-based HTTP gateway that forwards GET requests to a configurable target URL. Designed for Mikrotik Netwatch integration, it acts as a reverse proxy that preserves the original response status code and content-type.

## Commands

### Build and Run

```bash
# Build locally
go build -o netwatch-gateway .

# Run locally with environment variable
GET_REQUEST=http://localhost:8080/isDisabled ./netwatch-gateway

# Build and run with Docker Compose
docker-compose up --build

# Run in production mode
docker-compose up -d
```

### Testing

```bash
# Test the gateway (after starting)
curl http://localhost:8090/

# Test non-GET methods (should return 405)
curl -X POST http://localhost:8090/
```

### Docker Commands

```bash
# Build Docker image
docker build -t mikrotik-netwatch-gateway .

# Run container with custom target
docker run -p 8090:80 -e GET_REQUEST=http://your-target.com/status mikrotik-netwatch-gateway
```

## Architecture

### Core Components

- **main.go**: Single-file application containing all HTTP handler logic
- **docker-compose.yml**: Container orchestration with default configuration
- **Dockerfile**: Multi-stage build using Go 1.21-alpine → Alpine runtime

### Request Flow

1. Client sends GET request to `http://localhost:8090/`
2. Gateway forwards request to URL specified in `GET_REQUEST` environment variable
3. Gateway returns the same HTTP status code and Content-Type as the target response
4. Non-GET requests return 405 Method Not Allowed

### Configuration

- **GET_REQUEST** (Required): Target URL for forwarding requests
  - Default: `http://localhost:8080/isDisabled`
  - Set via environment variable in docker-compose.yml
- **Port**: Container listens on port 80, exposed on host port 8090

### Key Implementation Details

- Uses only Go standard library (`net/http`, `io`, `os`, `fmt`, `log`)
- Go version: 1.25.0 (specified in go.mod)
- Single HTTP handler for root path `/`
- Hardcoded port 80 in application code
- Proper resource management with `defer resp.Body.Close()`
- Error responses include descriptive messages with proper HTTP status codes

### Integration Context

This gateway is specifically designed for Mikrotik Netwatch functionality, typically used for network health monitoring where Mikrotik devices perform HTTP checks against internal services that shouldn't be directly exposed to the network.