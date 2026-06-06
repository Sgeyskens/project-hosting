#!/bin/bash
# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

# Check if cluster already exists
if kind get clusters | grep -q "laravel-cluster"; then
    echo -e "${GREEN}Cluster already exists${NC}"
    exit 0
fi

# Create the cluster
echo "Creating Kubernetes cluster..."
kind create cluster --name=laravel-cluster --config=kind-config.yaml

# Verify cluster creation
if kubectl cluster-info &>/dev/null; then
    echo -e "${GREEN}Cluster created successfully${NC}"
else
    echo -e "${RED}Failed to create cluster${NC}"
    exit 1
fi