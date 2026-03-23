#!/bin/bash
set -e

echo "================================================"
echo " K8s Demo — Full Setup"
echo "================================================"
echo ""

echo "Step 1/6 — Starting Minikube..."
minikube start --cpus=4 --memory=3500
echo ""

# metrics-server is required for HPA to work.
# Without it, kubectl top and the HPA have no CPU data to work with.
echo "Step 2/6 — Enabling metrics-server addon..."
minikube addons enable metrics-server
echo ""

# Point Docker at Minikube's internal daemon, then build both images.
# Images built this way are directly visible to Kubernetes inside Minikube.
echo "Step 3/6 — Building Docker images inside Minikube..."
eval $(minikube docker-env)
docker build --build-arg APP_VERSION=v1 -t backend:v1 -f Dockerfile .
docker build --build-arg APP_VERSION=v2 -t backend:v2 -f Dockerfile .
echo ""

echo "Step 4/6 — Applying Kubernetes manifests..."
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl apply -f k8s/hpa.yaml
echo ""

echo "Step 5/6 — Waiting for deployment to become ready..."
kubectl rollout status deployment/backend
echo ""

echo "Step 6/6 — Getting service URL..."
APP_URL=$(minikube service backend-service --url)

echo ""
echo "================================================"
echo " Setup complete!"
echo "================================================"
echo ""
echo " App URL:  $APP_URL"
echo ""
echo " Endpoints:"
echo "   $APP_URL/api/health"
echo "   $APP_URL/api/version"
echo "   $APP_URL/api/items"
echo "   $APP_URL/api/stress"
echo ""
echo " Suggested terminal layout for the demo:"
echo "   Terminal 1:  watch kubectl get pods"
echo "   Terminal 2:  watch kubectl get hpa"
echo "   Terminal 3:  run demo-commands.sh steps one by one"
echo ""