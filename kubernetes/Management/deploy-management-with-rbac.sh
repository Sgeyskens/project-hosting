#!/bin/bash

# Apply RBAC configuration
kubectl apply -f rbac.yaml

# Wait a moment for RBAC to be processed
sleep 2

# Build and push the dashboard image
docker build -t projecthostingvco3/management-dashboard:latest .
docker push projecthostingvco3/management-dashboard:latest

# Apply the management namespace and resources
kubectl apply -f dashboard-deployment.yaml
kubectl apply -f selfsigned-issuer.yaml

# Wait for deployment
kubectl wait --for=condition=available deployment/dashboard-deployment -n management --timeout=300s

if [ $? -eq 0 ]; then
    echo "anagement dashboard deployed successfully!"
    echo "Dashboard URL: https://dashboard.banaantje.be/"
else
    echo "Management dashboard deployment failed"
    kubectl describe deployment/dashboard-deployment -n management
fi
