#!/bin/bash
set -e
IMAGE_NAME="muchtodo-backend"
IMAGE_TAG="${1:-latest}"
echo "Building MuchToDo Docker Image: ${IMAGE_NAME}:${IMAGE_TAG}"
docker build --tag "${IMAGE_NAME}:${IMAGE_TAG}" --file Dockerfile .
echo "✅ Build complete! Image: ${IMAGE_NAME}:${IMAGE_TAG}"
