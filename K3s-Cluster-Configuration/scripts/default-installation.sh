
#!/bin/bash

# ====================================
# Docker, Kind, Kubectl, and Helm Setup Script
# ====================================

# Prompt for Docker Hub credentials securely
read -p "Enter your Docker Hub username: " DOCKER_USERNAME
read -s -p "Enter your Docker Hub password: " DOCKER_PASSWORD
echo ""

# ------------------------------------
# Install Docker
# ------------------------------------
echo "Installing Docker..."
sudo apt-get update -y
sudo apt-get install -y apt-transport-https curl gnupg lsb-release

# Add Docker GPG key and repository
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Install Docker packages
sudo apt-get update -y
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Add current user to the Docker group to allow running Docker without sudo
sudo usermod -aG docker "$USER"

# Refresh group membership for current shell
newgrp docker

# ------------------------------------
# Docker Login
# ------------------------------------
echo "Logging into Docker Hub..."
echo "$DOCKER_PASSWORD" | docker login -u "$DOCKER_USERNAME" --password-stdin

# ------------------------------------
# Install Kind (Kubernetes-in-Docker)
# ------------------------------------
echo "Installing Kind..."
ARCH=$(uname -m)
if [[ "$ARCH" == "x86_64" ]]; then
    curl -Lo kind https://kind.sigs.k8s.io/dl/v0.24.0/kind-linux-amd64
elif [[ "$ARCH" == "aarch64" ]]; then
    curl -Lo kind https://kind.sigs.k8s.io/dl/v0.24.0/kind-linux-arm64
else
    echo "Unsupported architecture: $ARCH"
    exit 1
fi
chmod +x kind
sudo mv kind /usr/local/bin/kind

# ------------------------------------
# Install kubectl (Kubernetes CLI)
# ------------------------------------
echo "Installing kubectl..."
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.31/deb/Release.key | sudo gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.31/deb/ /" | \
  sudo tee /etc/apt/sources.list.d/kubernetes.list > /dev/null

sudo apt-get update -y
sudo apt-get install -y kubectl

# ------------------------------------
# Install Helm (Kubernetes package manager)
# ------------------------------------
echo "Installing Helm..."
curl -fsSL -o get_helm.sh https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3
chmod +x get_helm.sh
./get_helm.sh
rm get_helm.sh


# Install terraform
curl -fsSL https://apt.releases.hashicorp.com/gpg | sudo apt-key add -

sudo apt-add-repository "deb [arch=$(dpkg --print-architecture)] https://apt.releases.hashicorp.com $(lsb_release -cs) main"

sudo apt update

sudo apt install terraform


# install ansible
sudo apt update
sudo apt upgrade
sudo apt install software-properties-common
sudo add-apt-repository --yes --update ppa:ansible/ansible
sudo apt install ansible


echo ""
echo "Installation complete!"
