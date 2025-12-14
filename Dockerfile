# Build stage
FROM golang:1.25-alpine AS builder

WORKDIR /app

# Copy go mod files (if they exist)
COPY go.mod go.sum* ./

# Download dependencies
RUN go mod download || true

# Copy source code
COPY main.go .

# Build the application
RUN CGO_ENABLED=0 GOOS=linux go build -a -installsuffix cgo -o main .

# Final stage
FROM alpine:latest

RUN apk --no-cache add ca-certificates

WORKDIR /app

# Copy the binary from builder stage
COPY --from=builder /app/main .

# Expose port 80
EXPOSE 80

# Run the binary
CMD ["./main"]