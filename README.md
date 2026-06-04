MuchToDo is a production-ready RESTful API for task management with user authentication, built with Go (Golang) using the Gin framework. The application connects to MongoDB for persistent storage and supports an optional Redis caching layer. It is fully containerized using Docker with a multi-stage build and deployed to a local Kubernetes cluster using Kind.

---

## 📋 Table of Contents

- [Project Overview](#project-overview)
- [Architecture](#architecture)
- [Prerequisites](#prerequisites)
- [Project Structure](#project-structure)
- [Quick Start](#quick-start)
- [Phase 1: Docker Setup](#phase-1-docker-setup)
- [Phase 2: Kubernetes Deployment](#phase-2-kubernetes-deployment)
- [Local Go Development](#local-go-development)
- [Environment Variables](#environment-variables)
- [API Endpoints](#api-endpoints)
- [Running Tests](#running-tests)
- [Scripts Reference](#scripts-reference)
- [Cleanup](#cleanup)
- [Troubleshooting](#troubleshooting)

---

## Project Overview

MuchToDo provides user management and ToDo CRUD operations, secured with JWT authentication. This project containerizes the existing Go backend and deploys it using Docker Compose for local development and Kubernetes (Kind) for cluster-based deployment.

### Key Features

- **User Management** — Secure user registration, login, update, and deletion
- **Authentication** — JWT-based authentication supporting both `httpOnly` cookies and `Authorization` headers
- **CRUD for ToDos** — Full create, read, update, and delete functionality for user-specific ToDo items
- **Structured Logging** — Configurable JSON logging with request context for production-ready monitoring
- **Optional Caching** — Redis-backed caching layer toggled via environment variables
- **API Documentation** — Auto-generated interactive Swagger docs at `/swagger/index.html`
- **Testing** — Comprehensive unit and integration test suites
- **Graceful Shutdown** — Server completes active requests before shutting down
- **Multi-stage Docker Build** — Lean, secure image using `golang:1.25-alpine` builder and `alpine:3.19` runtime
- **Non-root Container User** — Runs as a non-root user for enhanced container security
- **Kubernetes Ready** — Full Kubernetes manifests with health probes, resource limits, and persistent storage
- **Automation Scripts** — Shell scripts for building, running, deploying, and cleaning up

---

## Architecture

### Docker Compose (Local Development)
┌──────────────────────────────────────────────────────────────┐
│                        Docker Compose                         │
│                                                               │
│  ┌─────────────────┐   ┌─────────────┐   ┌───────────────┐  │
│  │    Backend API   │──▶│   MongoDB   │   │     Redis     │  │
│  │   :8080          │   │   :27017    │   │   :6379       │  │
│  └─────────────────┘   └─────────────┘   └───────────────┘  │
│                                                               │
│  ┌─────────────────┐   ┌─────────────────────────────────┐  │
│  │  Mongo Express  │   │       Redis Commander            │  │
│  │   :8081         │   │          :8082                   │  │
│  └─────────────────┘   └─────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────┘

### Kubernetes (Kind Cluster)
┌──────────────────────────────────────────────────────────────┐
│                  Kubernetes — namespace: muchtodo              │
│                                                               │
│  ┌──────────┐   ┌────────────────────┐   ┌───────────────┐  │
│  │ Ingress  │──▶│  backend-service   │   │ mongodb-      │  │
│  │ :80      │   │  NodePort: 30080   │   │ service       │  │
│  └──────────┘   └─────────┬──────────┘   └──────┬────────┘  │
│                            │                     │           │
│                 ┌──────────▼──────┐   ┌──────────▼────────┐ │
│                 │  Backend Pod x2  │   │  MongoDB Pod x1   │ │
│                 │  (Deployment)    │   │  (Deployment)     │ │
│                 └─────────────────┘   └───────────────────┘ │
└──────────────────────────────────────────────────────────────┘

### Kubernetes Resources

| Resource | Name | Purpose |
|----------|------|---------|
| Namespace | muchtodo | Isolates all application resources |
| Deployment | mongodb-deployment | MongoDB database (1 replica) |
| Deployment | backend-deployment | Go API (2 replicas) |
| Service | mongodb-service | Internal DB access (ClusterIP :27017) |
| Service | backend-service | External API access (NodePort :30080) |
| ConfigMap | backend-configmap | Non-sensitive app configuration |
| ConfigMap | mongodb-configmap | MongoDB configuration |
| Secret | backend-secret | JWT key and MongoDB URI |
| Secret | mongodb-secret | MongoDB credentials |
| PVC | mongodb-pvc | 1Gi persistent storage |
| Ingress | muchtodo-ingress | HTTP routing via NGINX |

---

## Prerequisites

### For Docker & Kubernetes

| Tool | Minimum Version | Purpose |
|------|----------------|---------|
| Docker | 24.0+ | Container runtime |
| Docker Compose | 2.0+ | Local orchestration |
| Kind | 0.20+ | Local Kubernetes cluster |
| kubectl | 1.28+ | Kubernetes CLI |
| OpenSSL | Any | MongoDB keyfile generation |
| curl | Any | API testing |

### For Local Go Development

| Tool | Minimum Version | Purpose |
|------|----------------|---------|
| Go | 1.25+ | Runtime and build |
| Swag CLI | Latest | Swagger documentation generation |
| Make | Any | Simplified command execution |

```bash
# Install Swag CLI
go install github.com/swaggo/swag/cmd/swag@latest

# Install Make on macOS
brew install make
```

---

## Project Structure
container-assessment/
├── <application-code>
├── Dockerfile
├── docker-compose.yml
├── .dockerignore
├── kubernetes/
│   ├── namespace.yaml
│   ├── mongodb/
│   │   ├── mongodb-secret.yaml
│   │   ├── mongodb-configmap.yaml
│   │   ├── mongodb-pvc.yaml
│   │   ├── mongodb-deployment.yaml
│   │   └── mongodb-service.yaml
│   ├── backend/
│   │   ├── backend-secret.yaml
│   │   ├── backend-configmap.yaml
│   │   ├── backend-deployment.yaml
│   │   └── backend-service.yaml
│   └── ingress.yaml
├── scripts/
│   ├── docker-build.sh
│   ├── docker-run.sh
│   ├── k8s-deploy.sh
│   └── k8s-cleanup.sh
└── README.md

---

## Quick Start

```bash
# 1. Clone the repository
git clone <your-repository-url>
cd much-to-do
git checkout feature/backend-only
cd Server/MuchToDo

# 2. Generate MongoDB keyfile
openssl rand -base64 756 > mongodb.key
chmod 600 mongodb.key

# 3. Create environment file
cp .env.example .env
# Update MONGO_URI in .env (see Environment Variables section)

# 4. Build and run with Docker Compose
./scripts/docker-build.sh
./scripts/docker-run.sh

# 5. Test the API
curl http://localhost:8080/health
```

---

## Phase 1: Docker Setup

### Step 1 — Generate MongoDB keyfile

The existing `docker-compose.yaml` requires a keyfile for MongoDB replica set authentication.

```bash
openssl rand -base64 756 > mongodb.key
chmod 600 mongodb.key
```

### Step 2 — Create the environment file

```bash
cp .env.example .env
```

Update `MONGO_URI` in `.env`:
MONGO_URI=mongodb://root:example@mongodb:27017/much_todo_db?authSource=admin&replicaSet=rs0&directConnection=true

### Step 3 — Build the Docker image

```bash
./scripts/docker-build.sh
```

Or manually:

```bash
docker build -t muchtodo-backend:latest .
```

### Step 4 — Start the full stack

```bash
./scripts/docker-run.sh
```

Or manually:

```bash
docker compose up -d
```

### Step 5 — Verify

```bash
# Check all containers are running
docker compose ps

# Test API endpoints
curl http://localhost:8080/health
curl http://localhost:8080/ping
curl http://localhost:8080/
```

Expected responses:

```json
{"cache":"disabled","database":"ok"}
{"message":"pong"}
{"message":"Welcome to MuchToDo API"}
```

### Step 6 — View logs

```bash
docker compose logs -f backend
```

---

## Phase 2: Kubernetes Deployment

### Step 1 — Create Kind cluster with port mapping

```bash
kind create cluster --name muchtodo-cluster --config kind-config.yaml
```

The `kind-config.yaml` maps `NodePort 30080` on the container to `localhost:30080` on your host machine.

Verify the cluster is ready:

```bash
kubectl cluster-info --context kind-muchtodo-cluster
kubectl get nodes
```

### Step 2 — Build and load image into Kind

```bash
docker build -t muchtodo-backend:latest .
kind load docker-image muchtodo-backend:latest --name muchtodo-cluster
```

### Step 3 — Deploy to Kubernetes

```bash
./scripts/k8s-deploy.sh
```

Or manually in order:

```bash
kubectl apply -f kubernetes/namespace.yaml
kubectl apply -f kubernetes/mongodb/
kubectl rollout status deployment/mongodb-deployment -n muchtodo
kubectl apply -f kubernetes/backend/
kubectl apply -f kubernetes/ingress.yaml
```

### Step 4 — Verify deployment

```bash
# Check all pods are Running
kubectl get pods -n muchtodo

# Check services
kubectl get services -n muchtodo

# Check ingress
kubectl get ingress -n muchtodo
```

### Step 5 — Access the application

Via NodePort:

```bash
curl http://localhost:30080/health
curl http://localhost:30080/ping
```

Via Ingress (add `muchtodo.local` to `/etc/hosts` first):

```bash
echo "127.0.0.1 muchtodo.local" | sudo tee -a /etc/hosts
curl http://muchtodo.local/health
```

### Step 6 — Useful Kubernetes commands

```bash
# View all resources in namespace
kubectl get all -n muchtodo

# View backend logs
kubectl logs -n muchtodo deployment/backend-deployment

# View MongoDB logs
kubectl logs -n muchtodo deployment/mongodb-deployment

# Restart a deployment
kubectl rollout restart deployment/backend-deployment -n muchtodo

# Describe a pod for debugging
kubectl describe pod -n muchtodo <pod-name>

# View recent events
kubectl get events -n muchtodo --sort-by='.lastTimestamp'
```

---

## Local Go Development

### Install dependencies

```bash
go mod tidy
```

### Generate API documentation

```bash
swag init -g cmd/api/main.go
```

### Run the application

```bash
go run ./cmd/api/main.go
```

The API will be available at `http://localhost:8080` and Swagger docs at `http://localhost:8080/swagger/index.html`.

### Useful Make commands

| Command | Description |
|---------|-------------|
| `make run` | Generate docs and start the server |
| `make build` | Compile the binary |
| `make tidy` | Install Go dependencies |
| `make generate-docs` | Generate Swagger documentation |
| `make dc-up` | Start Docker Compose stack |
| `make dc-down` | Stop Docker Compose stack |
| `make dc-restart` | Restart Docker Compose stack |
| `make unit-test` | Run unit tests |
| `make integration-test` | Run integration tests |

---

## Environment Variables

| Variable | Description | Default | Required |
|----------|-------------|---------|---------|
| `PORT` | Server port | `8080` | No |
| `MONGO_URI` | MongoDB connection string | — | Yes |
| `DB_NAME` | MongoDB database name | `much_todo_db` | Yes |
| `JWT_SECRET_KEY` | JWT signing secret | — | Yes |
| `JWT_EXPIRATION_HOURS` | JWT token lifespan in hours | `72` | No |
| `ENABLE_CACHE` | Enable Redis caching (`true`/`false`) | `false` | No |
| `REDIS_ADDR` | Redis address | `localhost:6379` | No |
| `REDIS_PASSWORD` | Redis password | — | No |
| `LOG_LEVEL` | Log level (`DEBUG`, `INFO`, `WARN`, `ERROR`) | `DEBUG` | No |
| `LOG_FORMAT` | Log format (`json` or `text`) | `json` | No |

---

## API Endpoints

| Method | Path | Description | Auth Required |
|--------|------|-------------|---------------|
| GET | `/` | Welcome message | No |
| GET | `/health` | Health check (database & cache status) | No |
| GET | `/ping` | Liveness ping | No |
| GET | `/swagger/*` | Interactive API documentation | No |
| POST | `/users/register` | Register a new user | No |
| POST | `/users/login` | Login and receive JWT | No |
| GET | `/todos` | List all todos | Yes |
| POST | `/todos` | Create a todo | Yes |
| PUT | `/todos/:id` | Update a todo | Yes |
| DELETE | `/todos/:id` | Delete a todo | Yes |

---

## Running Tests

### Unit tests

```bash
go test ./...
```

Or using Make:

```bash
make unit-test
```

### Integration tests

Integration tests require Docker to be running as they spin up temporary database and cache containers.

```bash
INTEGRATION=true go test -v --tags=integration ./...
```

Or using Make:

```bash
make integration-test
```

---

## Scripts Reference

| Script | Purpose | Usage |
|--------|---------|-------|
| `docker-build.sh` | Builds the Docker image | `./scripts/docker-build.sh` |
| `docker-run.sh` | Starts the Docker Compose stack | `./scripts/docker-run.sh` |
| `k8s-deploy.sh` | Deploys all manifests to Kind cluster | `./scripts/k8s-deploy.sh` |
| `k8s-cleanup.sh` | Removes all Kubernetes resources | `./scripts/k8s-cleanup.sh` |

---

## Cleanup

### Docker Compose

```bash
# Stop containers (keep data)
docker compose down

# Stop containers and remove volumes
docker compose down -v
```

### Kubernetes

```bash
# Remove all application resources
./scripts/k8s-cleanup.sh

# Delete the Kind cluster entirely
kind delete cluster --name muchtodo-cluster
```

---

## Troubleshooting

| Issue | Solution |
|-------|----------|
| MongoDB keyfile permission error | `chmod 600 mongodb.key` |
| MongoDB container restarting | Regenerate keyfile: `openssl rand -base64 756 > mongodb.key && chmod 600 mongodb.key` |
| Backend can't connect to MongoDB | Check `MONGO_URI` value in `.env` matches the service name |
| MongoDB pod crashing in Kubernetes | Increase memory limits in `kubernetes/mongodb/mongodb-deployment.yaml` |
| NodePort not accessible on `localhost:30080` | Recreate Kind cluster using `kind-config.yaml` with port mapping |
| Image not found in Kind | `kind load docker-image muchtodo-backend:latest --name muchtodo-cluster` |
| Port 8080 already in use | `docker compose down` or check `sudo lsof -i :8080` |
| Backend CrashLoopBackOff in Kubernetes | Check logs: `kubectl logs -n muchtodo deployment/backend-deployment` |
| Ingress not routing traffic | Verify `/etc/hosts` has `127.0.0.1 muchtodo.local` |

### Debugging commands

```bash
# Check pod status
kubectl get pods -n muchtodo

# View pod logs
kubectl logs -n muchtodo deployment/backend-deployment

# Describe a pod
kubectl describe pod -n muchtodo <pod-name>

# Execute into a running pod
kubectl exec -it -n muchtodo <pod-name> -- /bin/sh

# View cluster events
kubectl get events -n muchtodo --sort-by='.lastTimestamp'
```

---

## Technology Stack

| Component | Technology | Version |
|-----------|-----------|---------|
| API | Go (Golang) | 1.25 |
| Framework | Gin | v1.11 |
| Database | MongoDB | 7.0 |
| Cache | Redis | 7.2 |
| Auth | JWT (golang-jwt) | v5 |
| Config | Viper | v1.21 |
| Container Runtime | Docker | 24.0+ |
| Local Kubernetes | Kind | v1.35 |
| Ingress Controller | NGINX | Latest |
| Logging | slog (structured) | — |