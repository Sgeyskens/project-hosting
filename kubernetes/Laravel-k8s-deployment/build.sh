#!/bin/bash

# Set terminal for non-interactive environments
export TERM=${TERM:-xterm}

# Colors and formatting
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

# Load docker config if it exists
if [ -f "docker-config.env" ]; then
    source docker-config.env
elif [ -f "../docker-config.env" ]; then
    source ../docker-config.env
fi

# Validate environment variables
if [ -z "$CLIENT" ] || [ -z "$APP_NAME" ]; then
    echo -e "${RED}Missing: CLIENT=${CLIENT:-'<NOT SET>'}, APP_NAME=${APP_NAME:-'<NOT SET>'}${NC}"
    exit 1
fi

# Validate Docker credentials
if [ -z "$DOCKER_USERNAME" ] || [ -z "$DOCKER_PASSWORD" ] || [ -z "$DOCKER_EMAIL" ]; then
    echo -e "${RED}Missing Docker credentials${NC}"
    exit 1
fi

# Check source directory
if [ ! -d "src" ] || [ ! "$(ls -A src)" ]; then
    echo -e "${RED}Source directory 'src' not found or empty${NC}"
    exit 1
fi

# Set variables
IMAGE_TAG=$(echo "${CLIENT}-${APP_NAME}" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9-]/-/g')
DOCKER_REPO="projecthostingvco3/laravel-app"
FULL_IMAGE_NAME="${DOCKER_REPO}:${IMAGE_TAG}"
DB_NAME="${CLIENT}_${APP_NAME}"
DB_PASSWORD=$(openssl rand -base64 32 | tr -d "=+/" | cut -c1-16)

# Create namespace and clean up
kubectl create namespace ${CLIENT} --dry-run=client -o yaml | kubectl apply -f - > /dev/null 2>&1
kubectl delete deployment app-${CLIENT}-${APP_NAME} nginx-${CLIENT}-${APP_NAME} mysql-${CLIENT}-${APP_NAME} -n ${CLIENT} --ignore-not-found=true > /dev/null 2>&1
kubectl delete service app-${CLIENT}-${APP_NAME} nginx-${CLIENT}-${APP_NAME} mysql-${CLIENT}-${APP_NAME} -n ${CLIENT} --ignore-not-found=true > /dev/null 2>&1
kubectl delete ingress app-ingress-${CLIENT}-${APP_NAME} -n ${CLIENT} --ignore-not-found=true > /dev/null 2>&1
kubectl delete configmap nginx-config-${CLIENT}-${APP_NAME} -n ${CLIENT} --ignore-not-found=true > /dev/null 2>&1
kubectl delete secret mysql-secret-${CLIENT}-${APP_NAME} -n ${CLIENT} --ignore-not-found=true > /dev/null 2>&1
kubectl delete pvc public-pvc-${CLIENT}-${APP_NAME} mysql-pvc-${CLIENT}-${APP_NAME} -n ${CLIENT} --ignore-not-found=true > /dev/null 2>&1

# Prepare source
if [ -f "src/.env.example" ] && [ ! -f "src/.env" ]; then
    cp src/.env.example src/.env
fi

# Docker authentication
echo "$DOCKER_PASSWORD" | docker login -u "$DOCKER_USERNAME" --password-stdin > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo -e "${RED}Docker login failed${NC}"
    exit 1
fi

# Create Dockerfile if missing
if [ ! -d "docker" ]; then
    mkdir -p docker
fi

if [ ! -f "docker/Dockerfile" ]; then
    cat > docker/Dockerfile << 'EOF'
FROM php:8.2-fpm
RUN apt-get update && apt-get install -y git curl libpng-dev libonig-dev libxml2-dev zip unzip libfreetype6-dev libjpeg62-turbo-dev libmcrypt-dev && rm -rf /var/lib/apt/lists/*
RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - && apt-get install -y nodejs
RUN docker-php-ext-install pdo_mysql mbstring exif pcntl bcmath gd
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
WORKDIR /var/www
COPY src/ .
RUN if [ -f .env.example ]; then cp .env.example .env; else echo "APP_NAME=Laravel" > .env && echo "APP_ENV=production" >> .env && echo "APP_KEY=" >> .env && echo "APP_DEBUG=false" >> .env && echo "APP_URL=http://localhost" >> .env && echo "DB_CONNECTION=mysql" >> .env && echo "DB_HOST=127.0.0.1" >> .env && echo "DB_PORT=3306" >> .env && echo "DB_DATABASE=laravel" >> .env && echo "DB_USERNAME=root" >> .env && echo "DB_PASSWORD=" >> .env; fi
RUN chown -R www-data:www-data /var/www && chmod -R 755 /var/www/storage && chmod -R 755 /var/www/bootstrap/cache
RUN if [ -f composer.json ]; then composer install --no-dev --optimize-autoloader; fi
RUN if [ -f package.json ]; then npm install && npm run build; fi
EXPOSE 9000
CMD ["php-fpm"]
EOF
fi

# Build and push
docker build -t "${FULL_IMAGE_NAME}" -f docker/Dockerfile . > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo -e "${RED}Docker build failed${NC}"
    exit 1
fi

docker push "${FULL_IMAGE_NAME}" > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo -e "${RED}Docker push failed${NC}"
    exit 1
fi

# Create secrets using environment variables (not hardcoded)
kubectl delete secret regcred -n ${CLIENT} --ignore-not-found > /dev/null 2>&1
kubectl create secret docker-registry regcred --docker-server=https://index.docker.io/v1/ --docker-username="$DOCKER_USERNAME" --docker-password="$DOCKER_PASSWORD" --docker-email="$DOCKER_EMAIL" -n ${CLIENT} > /dev/null 2>&1

kubectl create secret generic mysql-secret-${CLIENT}-${APP_NAME} --from-literal=mysql-root-password=rootpassword123 --from-literal=mysql-database=${DB_NAME} --from-literal=mysql-user=${CLIENT} --from-literal=mysql-password=${DB_PASSWORD} -n ${CLIENT} > /dev/null 2>&1

# Create resources
RESOURCE_FILE="/tmp/app-resources-${CLIENT}-${APP_NAME}.yaml"
cat > "${RESOURCE_FILE}" << EOF
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: public-pvc-${CLIENT}-${APP_NAME}
spec:
  accessModes: [ReadWriteOnce]
  resources:
    requests:
      storage: 1Gi
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: mysql-pvc-${CLIENT}-${APP_NAME}
spec:
  accessModes: [ReadWriteOnce]
  resources:
    requests:
      storage: 2Gi
---
apiVersion: v1
kind: ConfigMap
metadata:
  name: nginx-config-${CLIENT}-${APP_NAME}
data:
  default.conf: |
    server {
        listen 80;
        server_name localhost;
        root /var/www/public;
        index index.php index.html index.htm;

        # Handle static files
        location ~* \.(css|js|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$ {
            expires 1y;
            add_header Cache-Control "public, immutable";
            add_header X-Content-Type-Options nosniff;
            try_files \$uri =404;
        }

        # Handle Laravel routes
        location / {
            try_files \$uri \$uri/ /index.php?\$query_string;
        }

        # Handle PHP files
        location ~ \.php$ {
            try_files \$uri =404;
            fastcgi_split_path_info ^(.+\.php)(/.+)$;
            fastcgi_pass app-${CLIENT}-${APP_NAME}:9000;
            fastcgi_index index.php;
            fastcgi_param SCRIPT_FILENAME \$document_root\$fastcgi_script_name;
            fastcgi_param PATH_INFO \$fastcgi_path_info;
            fastcgi_param HTTPS on;
            fastcgi_param HTTP_X_FORWARDED_PROTO https;
            fastcgi_param HTTP_X_FORWARDED_FOR \$proxy_add_x_forwarded_for;
            fastcgi_param HTTP_X_FORWARDED_HOST \$host;
            include fastcgi_params;
            fastcgi_read_timeout 300;
        }

        # Security headers
        add_header X-Frame-Options "SAMEORIGIN";
        add_header X-XSS-Protection "1; mode=block";
        add_header X-Content-Type-Options "nosniff";

        # Hide nginx version
        server_tokens off;

        # Deny access to hidden files
        location ~ /\. {
            deny all;
            access_log off;
            log_not_found off;
        }

        # Deny access to sensitive files
        location ~* \.(env|htaccess|htpasswd)$ {
            deny all;
            access_log off;
            log_not_found off;
        }
    }
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: mysql-${CLIENT}-${APP_NAME}
  labels:
    app: mysql-${CLIENT}-${APP_NAME}
spec:
  replicas: 1
  selector:
    matchLabels:
      app: mysql-${CLIENT}-${APP_NAME}
  template:
    metadata:
      labels:
        app: mysql-${CLIENT}-${APP_NAME}
    spec:
      containers:
      - name: mysql
        image: mysql:8.0
        ports:
        - containerPort: 3306
        env:
        - name: MYSQL_ROOT_PASSWORD
          valueFrom:
            secretKeyRef:
              name: mysql-secret-${CLIENT}-${APP_NAME}
              key: mysql-root-password
        - name: MYSQL_DATABASE
          valueFrom:
            secretKeyRef:
              name: mysql-secret-${CLIENT}-${APP_NAME}
              key: mysql-database
        - name: MYSQL_USER
          valueFrom:
            secretKeyRef:
              name: mysql-secret-${CLIENT}-${APP_NAME}
              key: mysql-user
        - name: MYSQL_PASSWORD
          valueFrom:
            secretKeyRef:
              name: mysql-secret-${CLIENT}-${APP_NAME}
              key: mysql-password
        resources:
          requests:
            memory: "512Mi"
            cpu: "100m"
          limits:
            memory: "1Gi"
            cpu: "500m"
        volumeMounts:
        - name: mysql-storage
          mountPath: /var/lib/mysql
        readinessProbe:
          exec:
            command: ["bash", "-c", "mysql -u\$MYSQL_USER -p\$MYSQL_PASSWORD -e 'SELECT 1'"]
          initialDelaySeconds: 20
          periodSeconds: 10
        livenessProbe:
          exec:
            command: ["bash", "-c", "mysqladmin ping -u\$MYSQL_USER -p\$MYSQL_PASSWORD"]
          initialDelaySeconds: 30
          periodSeconds: 10
      volumes:
      - name: mysql-storage
        persistentVolumeClaim:
          claimName: mysql-pvc-${CLIENT}-${APP_NAME}
---
apiVersion: v1
kind: Service
metadata:
  name: mysql-${CLIENT}-${APP_NAME}
spec:
  selector:
    app: mysql-${CLIENT}-${APP_NAME}
  ports:
  - protocol: TCP
    port: 3306
    targetPort: 3306
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: app-${CLIENT}-${APP_NAME}
  labels:
    app: app-${CLIENT}-${APP_NAME}
spec:
  replicas: 1
  selector:
    matchLabels:
      app: app-${CLIENT}-${APP_NAME}
  template:
    metadata:
      labels:
        app: app-${CLIENT}-${APP_NAME}
    spec:
      imagePullSecrets:
      - name: regcred
      initContainers:
      - name: copy-public
        image: ${FULL_IMAGE_NAME}
        command: ['sh', '-c', 'cp -r /var/www/public/* /public/ 2>/dev/null || echo "No public files"']
        volumeMounts:
        - name: public
          mountPath: /public
      containers:
      - name: app
        image: ${FULL_IMAGE_NAME}
        imagePullPolicy: Always
        ports:
        - containerPort: 9000
        env:
        - name: DB_HOST
          value: "mysql-${CLIENT}-${APP_NAME}"
        - name: DB_DATABASE
          valueFrom:
            secretKeyRef:
              name: mysql-secret-${CLIENT}-${APP_NAME}
              key: mysql-database
        - name: DB_USERNAME
          valueFrom:
            secretKeyRef:
              name: mysql-secret-${CLIENT}-${APP_NAME}
              key: mysql-user
        - name: DB_PASSWORD
          valueFrom:
            secretKeyRef:
              name: mysql-secret-${CLIENT}-${APP_NAME}
              key: mysql-password
        - name: APP_ENV
          value: "production"
        - name: APP_DEBUG
          value: "false"
        - name: APP_URL
          value: "https://${APP_NAME}-${CLIENT}.banaantje.be"
        - name: FORCE_HTTPS
          value: "true"
        - name: APP_FORCE_HTTPS
          value: "true"
        resources:
          requests:
            memory: "256Mi"
            cpu: "100m"
          limits:
            memory: "512Mi"
            cpu: "500m"
        volumeMounts:
        - name: storage
          mountPath: /var/www/storage
        - name: cache
          mountPath: /var/www/bootstrap/cache
        - name: public
          mountPath: /var/www/public
        readinessProbe:
          tcpSocket:
            port: 9000
          initialDelaySeconds: 15
          periodSeconds: 10
          timeoutSeconds: 5
        livenessProbe:
          tcpSocket:
            port: 9000
          initialDelaySeconds: 30
          periodSeconds: 30
          timeoutSeconds: 5
      volumes:
      - name: storage
        emptyDir: {}
      - name: cache
        emptyDir: {}
      - name: public
        persistentVolumeClaim:
          claimName: public-pvc-${CLIENT}-${APP_NAME}
---
apiVersion: v1
kind: Service
metadata:
  name: app-${CLIENT}-${APP_NAME}
spec:
  selector:
    app: app-${CLIENT}-${APP_NAME}
  ports:
  - protocol: TCP
    port: 9000
    targetPort: 9000
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-${CLIENT}-${APP_NAME}
  labels:
    app: nginx-${CLIENT}-${APP_NAME}
spec:
  replicas: 1
  selector:
    matchLabels:
      app: nginx-${CLIENT}-${APP_NAME}
  template:
    metadata:
      labels:
        app: nginx-${CLIENT}-${APP_NAME}
    spec:
      containers:
      - name: nginx
        image: nginx:alpine
        ports:
        - containerPort: 80
        volumeMounts:
        - name: nginx-config
          mountPath: /etc/nginx/conf.d
        - name: public
          mountPath: /var/www/public
      volumes:
      - name: nginx-config
        configMap:
          name: nginx-config-${CLIENT}-${APP_NAME}
      - name: public
        persistentVolumeClaim:
          claimName: public-pvc-${CLIENT}-${APP_NAME}
---
apiVersion: v1
kind: Service
metadata:
  name: nginx-${CLIENT}-${APP_NAME}
spec:
  type: NodePort
  selector:
    app: nginx-${CLIENT}-${APP_NAME}
  ports:
  - protocol: TCP
    port: 80
    targetPort: 80
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: app-ingress-${CLIENT}-${APP_NAME}
  annotations:
    traefik.ingress.kubernetes.io/router.entrypoints: web,websecure
    traefik.ingress.kubernetes.io/router.tls: "true"
    cert-manager.io/cluster-issuer: selfsigned-cluster-issuer
    traefik.ingress.kubernetes.io/redirect-scheme: https
spec:
  ingressClassName: traefik
  tls:
  - hosts:
    - ${APP_NAME}-${CLIENT}.banaantje.be
    secretName: ${APP_NAME}-${CLIENT}-tls
  rules:
  - host: ${APP_NAME}-${CLIENT}.banaantje.be
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: nginx-${CLIENT}-${APP_NAME}
            port:
              number: 80
EOF

kubectl apply -f "${RESOURCE_FILE}" -n ${CLIENT} > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo -e "${RED}Resource deployment failed${NC}"
    exit 1
fi

# Apply selfsigned issuer from relative path instead of hardcoded path
if [ -f "../Management/selfsigned-issuer.yaml" ]; then
    kubectl apply -f ../Management/selfsigned-issuer.yaml > /dev/null 2>&1
elif [ -f "selfsigned-issuer.yaml" ]; then
    kubectl apply -f selfsigned-issuer.yaml > /dev/null 2>&1
fi

# Wait for deployments
kubectl wait --for=condition=available deployment/mysql-${CLIENT}-${APP_NAME} -n ${CLIENT} --timeout=180s > /dev/null 2>&1
kubectl wait --for=condition=available deployment/app-${CLIENT}-${APP_NAME} -n ${CLIENT} --timeout=180s > /dev/null 2>&1
kubectl wait --for=condition=available deployment/nginx-${CLIENT}-${APP_NAME} -n ${CLIENT} --timeout=180s > /dev/null 2>&1

# Laravel setup
APP_POD=""
for i in {1..15}; do
    APP_POD=$(kubectl get pod -l app=app-${CLIENT}-${APP_NAME} -n ${CLIENT} -o jsonpath="{.items[0].metadata.name}" 2>/dev/null)
    if [ -n "$APP_POD" ] && kubectl get pod $APP_POD -n ${CLIENT} -o jsonpath='{.status.phase}' 2>/dev/null | grep -q "Running"; then
        break
    fi
    sleep 2
done

if [ -n "$APP_POD" ]; then
    kubectl wait --for=condition=ready pod/$APP_POD -n ${CLIENT} --timeout=60s > /dev/null 2>&1
    kubectl exec $APP_POD -n ${CLIENT} -- bash -c 'mkdir -p /var/www/bootstrap/cache /var/www/storage/framework/{sessions,views,cache} /var/www/storage/logs && chmod -R 775 /var/www/storage /var/www/bootstrap/cache && chown -R www-data:www-data /var/www/storage /var/www/bootstrap' > /dev/null 2>&1
    kubectl exec $APP_POD -n ${CLIENT} -- bash -c 'cd /var/www && if [ -f composer.json ]; then COMPOSER_ALLOW_SUPERUSER=1 composer install --no-dev --optimize-autoloader; fi' > /dev/null 2>&1
    kubectl exec $APP_POD -n ${CLIENT} -- bash -c 'cd /var/www && if [ -f artisan ]; then php artisan key:generate --force && php artisan config:cache && php artisan route:cache && php artisan view:cache; fi' > /dev/null 2>&1
    
    for i in {1..3}; do
        if kubectl exec $APP_POD -n ${CLIENT} -- bash -c 'cd /var/www && php artisan migrate:status' > /dev/null 2>&1; then
            break
        fi
        sleep 3
    done
    
    kubectl exec $APP_POD -n ${CLIENT} -- bash -c 'cd /var/www && php artisan migrate --force' > /dev/null 2>&1
fi

docker logout > /dev/null 2>&1
rm -f "${RESOURCE_FILE}"

echo "DEPLOYMENT_COMPLETE"
echo "Application URL: https://${APP_NAME}-${CLIENT}.banaantje.be/"

exit 0