#!/bin/bash
set -e
CLUSTER_NAME="muchtodo-cluster"
echo "Deploying MuchToDo to Kubernetes..."
kubectl apply -f kubernetes/namespace.yaml
kubectl apply -f kubernetes/mongodb/
kubectl rollout status deployment/mongodb-deployment -n muchtodo
kubectl apply -f kubernetes/backend/
kubectl apply -f kubernetes/ingress.yaml
kubectl rollout status deployment/backend-deployment -n muchtodo
echo "✅ Deployment complete!"
kubectl get pods -n muchtodo
kubectl get services -n muchtodo
