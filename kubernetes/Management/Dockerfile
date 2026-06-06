FROM python:3.11-slim

WORKDIR /app

# Install system dependencies including kubectl and docker
RUN apt-get update && apt-get install -y \
    curl \
    wget \
    gnupg2 \
    software-properties-common \
    apt-transport-https \
    ca-certificates \
    sshpass \
    openssl \
    && rm -rf /var/lib/apt/lists/*

# Install Docker CLI
RUN curl -fsSL https://download.docker.com/linux/debian/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg \
    && echo "deb [arch=amd64 signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/debian bullseye stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null \
    && apt-get update \
    && apt-get install -y docker-ce-cli \
    && rm -rf /var/lib/apt/lists/*

# Install kubectl
RUN curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl" \
    && chmod +x kubectl \
    && mv kubectl /usr/local/bin/

# Copy requirements and install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application source
COPY src/ ./src/
COPY templates/ ./templates/

# Create data directory for persistent storage
RUN mkdir -p /app/data

# Create kubectl configuration script
RUN mkdir -p /app/scripts
COPY <<EOF /app/scripts/setup-kubectl.sh
#!/bin/bash
# Configure kubectl to use service account authentication
mkdir -p /root/.kube

cat > /root/.kube/config << 'KUBE_EOF'
apiVersion: v1
kind: Config
clusters:
- cluster:
    certificate-authority: /var/run/secrets/kubernetes.io/serviceaccount/ca.crt
    server: https://kubernetes.default.svc
  name: default
contexts:
- context:
    cluster: default
    namespace: management
    user: default
  name: default
current-context: default
users:
- name: default
  user:
    tokenFile: /var/run/secrets/kubernetes.io/serviceaccount/token
KUBE_EOF

# Verify kubectl works
kubectl version --client
echo "kubectl configured successfully"
EOF

RUN chmod +x /app/scripts/setup-kubectl.sh

# Set environment variables
ENV PYTHONPATH=/app
ENV PYTHONUNBUFFERED=1

# Expose port
EXPOSE 8000

# Create startup script that configures kubectl and starts the app
COPY <<EOF /app/start.sh
#!/bin/bash

# Configure kubectl if in Kubernetes
if [ -f "/var/run/secrets/kubernetes.io/serviceaccount/token" ]; then
    /app/scripts/setup-kubectl.sh > /dev/null 2>&1
fi

# Start the application
exec python -m uvicorn src.main:app --host 0.0.0.0 --port 8000
EOF

RUN chmod +x /app/start.sh

# Use the startup script
CMD ["/app/start.sh"]
