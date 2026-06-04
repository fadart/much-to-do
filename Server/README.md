# MuchToDo API

A robust RESTful API for a ToDo application built with Go (Golang). This project features user authentication, JWT-based session management, CRUD operations for ToDo items. It connects to a MongoDB database for persistent storage and supports an optional Redis caching layer for improved performance.

The API is built with a clean, layered architecture to separate concerns, making it scalable and easy to maintain. It includes a full suite of unit and integration tests and provides interactive API documentation via Swagger.

The application is containerized using Docker with a multi-stage build for a lean, secure image, and includes Kubernetes manifests for deployment to a local cluster using Kind.

---

## Features

- **User Management** — Secure user registration, login, update, and deletion
- **Authentication** — JWT-based authentication supporting both `httpOnly` cookies and `Authorization` headers
- **CRUD for ToDos** — Full create, read, update, and delete functionality for user-specific ToDo items
- **Structured Logging** — Configurable JSON logging with request context for production-ready monitoring
- **Optional Caching** — Redis-backed caching layer toggled via environment variables
- **API Documentation** — Auto-generated interactive Swagger docs at `/swagger/index.html`
- **Testing** — Comprehensive unit and integration test suites
- **Graceful Shutdown** — Server completes active requests before shutting down
- **Containerized** — Multi-stage Docker build producing a minimal, non-root image
- **Kubernetes Ready** — Full Kubernetes manifests for local deployment using Kind

---

## Architecture Overview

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
│                 └─────────────────┘   └───────────────────┘ │
└──────────────────────────────────────────────────────────────┘

---

## Prerequisites

### For Local Go Development

To run this project locally, you will need the following installed:

* **Go**: Version 1.21 or later.
* **Swag CLI**: To generate the Swagger API documentation.
* **Make** (optional, for easier command execution):

  On macOS, you can install `make` via Homebrew if it's not already available:

  ```bash
  brew install make
  ```

  On Linux, `make` is usually pre-installed or available via your package manager.

```bash
go install github.com/swaggo/swag/cmd/swag@latest
```

## Using Make

This project includes a `Makefile` to simplify common development tasks. You can use `make <target>` to run commands such as starting the server, building, running tests, and managing Docker containers.


### For Docker & Kubernetes

| Tool | Purpose | Install |
|------|---------|---------|
| Docker | Container runtime | https://docs.docker.com/get-docker/ |
| Docker Compose | Multi-container local development | Included with Docker Desktop |
| Kind | Local Kubernetes cluster in Docker | https://kind.sigs.k8s.io/docs/user/quick-start/ |
| kubectl | Kubernetes CLI | https://kubernetes.io/docs/tasks/tools/ |

---

## Getting Started

### 1. Clone the Repository

```bash
git clone <your-repository-url>
cd much-to-do/Server/MuchToDo
```

### 2. Configure Environment Variables

Create a `.env` file in the root of the project by copying the example.

```bash
cp .env.example .env
```

Now, open the `.env` file and **change the** `JWT_SECRET_KEY` to a new, long, random string.

Also, ensure that the `MONGO_URI` and `DB_NAME` points to your local MongoDB instance and db.

You can leave the other variables as they are for local development.

### 3. Start Local Dependencies

With Docker running, start the MongoDB and Redis containers using Docker Compose.

```bash
docker-compose up -d
```
**Or using Make:**
```bash
make dc-up
```

### 4. Install Go Dependencies

Download the necessary Go modules.

```bash
go mod tidy
```
**Or using Make:**
```bash
make tidy
```

### 5. Generate API Documentation

Generate the Swagger/OpenAPI documentation from the code comments.

```bash
swag init -g cmd/api/main.go
```
**Or using Make:**
```bash
make generate-docs
```

### 6. Run the Application

You can now run the API server.

```bash
go run ./cmd/api/main.go
```
**Or using Make (also generates docs first):**
```bash
make run
```

The server will start, and you should see log output in your terminal.

* The API will be available at `http://localhost:8080`.
* The interactive Swagger documentation will be at `http://localhost:8080/swagger/index.html`.

## Running Tests

The project includes both unit and integration tests.

### Run Unit Tests

These tests are fast and do not require any external dependencies.

```bash
go test ./...
```
**Or using Make:**
```bash
make unit-test
```

### Run Integration Tests

These tests require Docker to be running as they spin up their own temporary database and cache containers.

```bash
INTEGRATION=true go test -v --tags=integration ./...
```
**Or using Make:**
```bash
make integration-test
```

The `INTEGRATION=true` environment variable is required to explicitly enable these tests. The `-v` flag provides verbose output.

## Other Useful Make Commands

- **Build the binary:**  
  ```bash
  make build
  ```
- **Clean build artifacts:**  
  ```bash
  make clean
  ```
- **Stop Docker containers:**  
  ```bash
  make dc-down
  ```
- **Restart Docker containers:**  
  ```bash
  make dc-restart
  ```

Refer to the `Makefile` for more available commands.

---

## Container & Kubernetes Deployment

This section covers containerizing the application using Docker and deploying it to a local Kubernetes cluster using Kind.

---

## Additional Prerequisites

| Tool | Purpose | Install |
|------|---------|---------|
| Docker | Container runtime | https://docs.docker.com/get-docker/ |
| Docker Compose | Multi-container local dev | Included with Docker Desktop |
| Kind | Local Kubernetes cluster | https://kind.sigs.k8s.io/docs/user/quick-start/ |
| kubectl | Kubernetes CLI | https://kubernetes.io/docs/tasks/tools/ |

---

## Project Structure

```
much-to-do/  (repository root)
├── Dockerfile
├── docker-compose.yaml
├── .dockerignore
├── kind-config.yaml
├── README.md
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
├── evidence/
└── Server/MuchToDo/   (application source code)
```

---

## Docker Setup

All commands are run from the **repository root**.

### Step 1 — Generate MongoDB keyfile

```bash
openssl rand -base64 756 > Server/MuchToDo/mongodb.key
chmod 600 Server/MuchToDo/mongodb.key
```

### Step 2 — Create environment file

```bash
cp Server/MuchToDo/.env.example Server/MuchToDo/.env
```

Update `MONGO_URI` in `Server/MuchToDo/.env`:

```
MONGO_URI=mongodb://root:example@mongodb:27017/much_todo_db?authSource=admin&replicaSet=rs0&directConnection=true
```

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
docker compose ps
curl http://localhost:8080/health
curl http://localhost:8080/ping
```

Expected responses:

```json
{"cache":"disabled","database":"ok"}
{"message":"pong"}
```

### Step 6 — Stop the stack

```bash
docker compose down
```

---

## Kubernetes Deployment

All commands are run from the **repository root**.

### Step 1 — Create Kind cluster with port mapping

```bash
kind create cluster --name muchtodo-cluster --config kind-config.yaml
```

The cluster config maps `NodePort 30080` on the container to `localhost:30080` on your machine.

### Step 2 — Build and load image into Kind

```bash
docker build -t muchtodo-backend:latest .
kind load docker-image muchtodo-backend:latest --name muchtodo-cluster
```

### Step 3 — Deploy to Kubernetes

```bash
./scripts/k8s-deploy.sh
```

Or manually:

```bash
kubectl apply -f kubernetes/namespace.yaml
kubectl apply -f kubernetes/mongodb/
kubectl rollout status deployment/mongodb-deployment -n muchtodo
kubectl apply -f kubernetes/backend/
kubectl apply -f kubernetes/ingress.yaml
```

### Step 4 — Verify deployment

```bash
kubectl get pods -n muchtodo
kubectl get services -n muchtodo
kubectl get ingress -n muchtodo
```

### Step 5 — Access the application

Via NodePort:

```bash
curl http://localhost:30080/health
curl http://localhost:30080/ping
```

Via Ingress (add to `/etc/hosts` first):

```bash
echo "127.0.0.1 muchtodo.local" | sudo tee -a /etc/hosts
curl http://muchtodo.local/health
```

---

## Cleanup

```bash
./scripts/k8s-cleanup.sh
```

To delete the entire Kind cluster:

```bash
kind delete cluster --name muchtodo-cluster
```

---

## Troubleshooting

**MongoDB pod crashing**

```bash
kubectl logs deployment/mongodb-deployment -n muchtodo
# Increase memory limits in kubernetes/mongodb/mongodb-deployment.yaml
```

**Backend can't connect to MongoDB**

```bash
kubectl logs deployment/backend-deployment -n muchtodo
# Check MONGO_URI in .env.k8s matches the mongodb-service name
```

**NodePort not accessible**

```bash
# Ensure Kind cluster was created with the port mapping config
kind delete cluster --name muchtodo-cluster
kind create cluster --name muchtodo-cluster --config kind-config.yaml
```

**Image not found in Kind**

```bash
kind load docker-image muchtodo-backend:latest --name muchtodo-cluster
```



