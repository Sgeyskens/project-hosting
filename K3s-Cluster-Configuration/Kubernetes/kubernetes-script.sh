#!/bin/bash
kubectl config use-context k3s-ansible

kubectl create namespace customer001
# Step 3: Apply Kubernetes Secret
# Contains sensitive data like database credentials
kubectl apply -f ./kubernetes/secret.yml

# Step 4: Create Persistent Storage
# Define persistent volume and claim for MySQL data
kubectl apply -f ./kubernetes/persistent-volume.yml
kubectl apply -f ./kubernetes/persistent-volume-claim.yml

# Step 5: Create ConfigMap
# Used to inject NGINX configuration into containers
kubectl apply -f ./kubernetes/config-map.yml

# Step 6: Deploy Services
# Exposes internal applications via ClusterIP
kubectl apply -f ./kubernetes/service.yml

# Step 7: Deploy Applications
# Includes deployments for NGINX, FastAPI, and MySQL
kubectl apply -f ./kubernetes/deployment.yml

# Step 8: Enable Ingress Controller and Rules
# Sets up ingress for external access and routing
kubectl apply -f ./kubernetes/ingress.yml

# Apply NGINX Ingress Controller for KIND (must be last)
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/master/deploy/static/provider/kind/deploy.yaml
