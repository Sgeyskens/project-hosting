#!/bin/bash

# Colors for output
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

# Test variables
CLIENT="test-client"
APP_NAME="test-app"
IMAGE_TAG=$(echo "${CLIENT}-${APP_NAME}" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9-]/-/g')

echo -e "${YELLOW}Starting deployment test...${NC}"

# 1. Test Docker Hub login
echo -e "\n${YELLOW}1. Testing Docker Hub authentication...${NC}"
if echo "ProjecthostingVCO3!" | docker login -u projecthostingvco3 --password-stdin; then
    echo -e "${GREEN}✓ Docker Hub login successful${NC}"
else
    echo -e "${RED}✗ Docker Hub login failed${NC}"
    exit 1
fi

# 2. Test Docker build
echo -e "\n${YELLOW}2. Testing Docker build...${NC}"
if docker build -t "projecthostingvco3/laravel-app:${IMAGE_TAG}" -f docker/Dockerfile .; then
    echo -e "${GREEN}✓ Docker build successful${NC}"
else
    echo -e "${RED}✗ Docker build failed${NC}"
    exit 1
fi

# 3. Test Docker push
echo -e "\n${YELLOW}3. Testing Docker push...${NC}"
if docker push "projecthostingvco3/laravel-app:${IMAGE_TAG}"; then
    echo -e "${GREEN}✓ Docker push successful${NC}"
else
    echo -e "${RED}✗ Docker push failed${NC}"
    exit 1
fi

# 4. Test Kubernetes cluster access
echo -e "\n${YELLOW}4. Testing Kubernetes cluster access...${NC}"
if kubectl cluster-info; then
    echo -e "${GREEN}✓ Kubernetes cluster accessible${NC}"
else
    echo -e "${RED}✗ Cannot access Kubernetes cluster${NC}"
    exit 1
fi

# 5. Test deployment
echo -e "\n${YELLOW}5. Testing Kubernetes deployment...${NC}"
export CLIENT APP_NAME
if ./build.sh; then
    echo -e "${GREEN}✓ Deployment successful${NC}"
else
    echo -e "${RED}✗ Deployment failed${NC}"
    exit 1
fi

# 6. Test application access
echo -e "\n${YELLOW}6. Testing application access...${NC}"
sleep 10  # Wait for deployment to be ready
if curl -s -f -o /dev/null "http://192.168.1.10:30080/${CLIENT}/${APP_NAME}"; then
    echo -e "${GREEN}✓ Application is accessible${NC}"
else
    echo -e "${RED}✗ Cannot access application${NC}"
    exit 1
fi

echo -e "\n${GREEN}All tests completed successfully!${NC}"
echo -e "You can access the test application at: http://192.168.1.10:30080/${CLIENT}/${APP_NAME}"