#!/bin/bash

# Colors and formatting
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'
BOLD='\033[1m'

# Validate environment variables
if [ -z "$CLIENT" ] || [ -z "$APP_NAME" ]; then
    echo -e "${YELLOW}Error: Missing required environment variables${NC}"
    echo "CLIENT: ${CLIENT:-not set}"
    echo "APP_NAME: ${APP_NAME:-not set}"
    exit 1
fi

# Spinner function
spinner() {
    local pid=$1
    local message=$2
    local spin='⣾⣽⣻⢿⡿⣟⣯⣷'
    local charwidth=3
    
    tput civis  # Hide cursor
    while kill -0 $pid 2>/dev/null; do
        local i=$(((i + charwidth) % ${#spin}))
        printf "\r[ %s ] %s" "${spin:$i:$charwidth}" "$message"
        sleep .1
    done
    
    wait $pid
    if [ $? -eq 0 ]; then
        printf "\r[ ${GREEN}✓${NC} ] %-50s\n" "$message"
    else
        printf "\r[ ${RED}✗${NC} ] %-50s\n" "$message"
        exit 1
    fi
    tput cnorm  # Show cursor
}

# Clean output helper
clean_output() {
    sed 's/\x1b\[[0-9;]*m//g' | grep -v "Layer already exists" | grep -v "digest: sha256:"
}

echo -e "\n${BOLD}Laravel Kubernetes Deployment${NC}"
echo -e "=============================\n"

# Sanitize image tag
# ...existing code...

# Sanitize image tag and set variables
IMAGE_TAG=$(echo "${CLIENT}-${APP_NAME}" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9-]/-/g')
DOCKER_REGISTRY="docker.io"
DOCKER_REPO="projecthostingvco3/laravel-app"
FULL_IMAGE_NAME="${DOCKER_REGISTRY}/${DOCKER_REPO}:${IMAGE_TAG}"

# Docker Hub authentication
echo "Authenticating with Docker Hub..."
echo "ProjecthostingVCO3!" | docker login -u projecthostingvco3 --password-stdin &
PID=$!
spinner $PID "Docker Hub authentication"

# Build and push Docker image
echo "Building Docker image..." 
docker build -t "${FULL_IMAGE_NAME}" -f docker/Dockerfile . 2>&1 | clean_output &
PID=$!
spinner $PID "Building application image for ${CLIENT}/${APP_NAME}"

echo "Pushing Docker image..."
docker push "${FULL_IMAGE_NAME}" 2>&1 | clean_output &
PID=$!
spinner $PID "Pushing image to Docker Hub"

# Update and apply Kubernetes manifests
echo "Preparing Kubernetes resources..."
sed -e "s|\${CLIENT}|${CLIENT}|g" \
    -e "s|\${APP_NAME}|${APP_NAME}|g" \
    -e "s|image: projecthostingvco3/laravel-app:.*|image: ${FULL_IMAGE_NAME}|g" \
    laravel-k8s.yaml > "k8s-${IMAGE_TAG}.yaml"

# Ensure Kubernetes has access to Docker Hub
kubectl delete secret regcred --ignore-not-found
kubectl create secret docker-registry regcred \
    --docker-server=https://index.docker.io/v1/ \
    --docker-username=projecthostingvco3 \
    --docker-password=ProjecthostingVCO3! \
    --docker-email=otisschool10@gmail.com

# Update default service account
kubectl patch serviceaccount default -p '{"imagePullSecrets": [{"name": "regcred"}]}'

echo "Applying Kubernetes manifests..."
kubectl apply -f "k8s-${IMAGE_TAG}.yaml" > /tmp/k8s_apply.log 2>&1 &
PID=$!
spinner $PID "Deploying application resources"

# ...rest of existing code...

# Wait for pods
echo "Waiting for database..."
kubectl wait --for=condition=ready pod -l app=mysql --timeout=120s &
PID=$!
spinner $PID "MySQL initialization"

echo "Waiting for application..."
kubectl wait --for=condition=ready pod -l app=app --timeout=120s &
PID=$!
spinner $PID "Laravel pod initialization"

# Get pod name
APP_POD=$(kubectl get pod -l app=app -o jsonpath="{.items[0].metadata.name}")

# Extra wait for MySQL to be fully ready
sleep 10 &
PID=$!
spinner $PID "Establishing database connection"

# ...existing code...

echo -e "\n${BOLD}Laravel Application Setup${NC}"
echo -e "========================\n"

# Laravel setup commands
echo "Setting up Laravel application..."

# Create and set permissions for cache directories
kubectl exec -it $APP_POD -- bash -c '
    mkdir -p /var/www/bootstrap/cache
    mkdir -p /var/www/storage/framework/{sessions,views,cache}
    chmod -R 775 /var/www/storage
    chmod -R 775 /var/www/bootstrap/cache
    chown -R www-data:www-data /var/www/storage
    chown -R www-data:www-data /var/www/bootstrap
' &
PID=$!
spinner $PID "Setting up cache directories"

# Install dependencies without dev packages
kubectl exec -it $APP_POD -- bash -c '
    cd /var/www && 
    COMPOSER_ALLOW_SUPERUSER=1 composer install --no-dev --optimize-autoloader
' &
PID=$!
spinner $PID "Installing PHP dependencies"

# Generate application key and cache configurations
kubectl exec -it $APP_POD -- bash -c '
    cd /var/www && 
    mkdir -p bootstrap/cache &&
    php artisan key:generate --force &&
    php artisan config:cache &&
    php artisan route:cache &&
    php artisan view:cache
' &
PID=$!
spinner $PID "Configuring Laravel application"

# Run migrations
kubectl exec -it $APP_POD -- bash -c 'cd /var/www && php artisan migrate --force' &
PID=$!
spinner $PID "Running database migrations"

# Frontend assets (if needed)
echo "Setting up frontend assets..."
kubectl exec -it $APP_POD -- bash -c 'cd /var/www && npm ci' &
PID=$!
spinner $PID "Installing JavaScript dependencies"

kubectl exec -it $APP_POD -- bash -c 'cd /var/www && npm run build' &
PID=$!
spinner $PID "Building frontend assets"


# Cleanup
echo "Performing cleanup..."
docker logout > /dev/null 2>&1
rm -f "k8s-${IMAGE_TAG}.yaml"

echo -e "\n${GREEN}${BOLD}Deployment Complete!${NC}"
echo -e "${BOLD}Access your application at:${NC} http://192.168.1.21:30080/\n"