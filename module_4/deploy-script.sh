#!/bin/bash

CLUSTER_NAME="mongo-cluster"

echo "=== Creating cluster '$CLUSTER_NAME' ==="
kind create cluster --name "$CLUSTER_NAME" --config cluster-config.yaml

echo "=== Applying ConfigMap and Secret ==="
kubectl apply -f mongo-configmap.yaml -f mongo-secret.yaml

echo "=== Deploying Mongo Express and Mongo DB ==="
kubectl apply -f mongo-express.yaml -f mongo.yaml

echo "=== Verifying ==="
kubectl get pods,services,configmap,secret

echo ""
read -p "Press [Enter] to delete the cluster and clean up..."

echo "=== Deleting cluster ==="
kind delete cluster --name "$CLUSTER_NAME"   