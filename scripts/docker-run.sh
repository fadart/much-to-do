#!/bin/bash
set -e
echo "Starting MuchToDo with Docker Compose..."
docker compose build
docker compose up -d
echo "✅ Stack is running!"
echo "Backend API : http://localhost:8080"
echo "Health check: http://localhost:8080/health"
