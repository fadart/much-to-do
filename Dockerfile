# =============================================================================
# Stage 1: Builder
# Downloads dependencies and compiles the Go binary
# =============================================================================
FROM golang:1.25-alpine AS builder

# Install git and ca-certificates (needed for fetching modules and TLS)
RUN apk add --no-cache git ca-certificates tzdata

# Create a non-root user for the final image
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# Set working directory inside the builder
WORKDIR /app

# Copy go.mod and go.sum first — this allows Docker to cache the
# dependency download layer separately from the source code
COPY Server/MuchToDo/go.mod Server/MuchToDo/go.sum ./

# Download all dependencies
# This layer is cached as long as go.mod and go.sum don't change
RUN go mod download && go mod verify

# Copy the rest of the application source code
COPY Server/MuchToDo/ .

# Build the binary
# CGO_ENABLED=0   → static binary (no C dependencies)
# GOOS=linux      → target Linux OS
# -ldflags="-w -s" → strip debug info to reduce binary size
RUN CGO_ENABLED=0 GOOS=linux go build \
    -ldflags="-w -s" \
    -o /app/server \
    ./cmd/api/main.go

# =============================================================================
# Stage 2: Final (minimal runtime image)
# Only copies the compiled binary and required files — no build tools
# =============================================================================
FROM alpine:3.19

# Install ca-certificates for HTTPS calls and tzdata for timezone support
RUN apk add --no-cache ca-certificates tzdata curl

# Create non-root user and group in the final image
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# Set working directory
WORKDIR /app

# Copy the compiled binary from the builder stage
COPY --from=builder /app/server .

# Copy .env file for Viper configuration
COPY --from=builder /app/.env.k8s .env

# Copy user/group info for non-root user
COPY --from=builder /etc/passwd /etc/passwd
COPY --from=builder /etc/group /etc/group

# Set correct ownership of the app directory
RUN chown -R appuser:appgroup /app

# Switch to non-root user
USER appuser

# Expose the application port
EXPOSE 8080

# Health check — hits the /health endpoint every 30 seconds
HEALTHCHECK --interval=30s --timeout=10s --start-period=15s --retries=3 \
    CMD curl -f http://localhost:8080/health || exit 1

# Run the binary
ENTRYPOINT ["/app/server"]
