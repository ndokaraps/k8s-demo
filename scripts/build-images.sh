#!/bin/bash
set -e

echo "================================================"
echo " Building Docker images for K8s demo"
echo "================================================"
echo ""

echo "Pointing Docker at Minikube's daemon..."
eval $(minikube docker-env)

echo ""
echo "Building backend:v1..."
docker build --build-arg APP_VERSION=v1 -t backend:v1 -f Dockerfile .

echo ""
echo "Building backend:v2..."
docker build --build-arg APP_VERSION=v2 -t backend:v2 -f Dockerfile .

echo ""
echo "Done! Images available in Minikube:"
docker images | grep backend