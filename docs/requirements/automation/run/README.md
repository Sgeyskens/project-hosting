# Run Level: Full Infrastructure as Code for Deployment - Proof of Implementation

## ✅ Infrastructure as Code Deployment

**Requirement Implemented:** Provision and manage the entire deployment using Infrastructure as Code.

**Implementation Details:**
Complete infrastructure provisioning using Kubernetes manifests generated dynamically through shell scripts. Includes container orchestration, persistent storage, networking, SSL certificates, and complete application stack management.

**Code Example:**
```bash
# Dynamic Infrastructure as Code generation from build.sh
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
apiVersion: apps/v1
kind: Deployment
metadata:
  name: mysql-${CLIENT}-${APP_NAME}
# ... complete infrastructure definition
EOF

kubectl apply -f "${RESOURCE_FILE}" -n ${CLIENT}
```

**Repository Link:** [build.sh - Infrastructure as Code](../../../../kubernetes/Laravel-k8s-deployment/build.sh)


**Requirement Implemented:** Implement centralized logging and monitoring (e.g., using Prometheus, ELK Stack, or similar solutions).

**Implementation Details:**
Deployed comprehensive monitoring solution using FastAPI backend with real-time deployment tracking, status monitoring, and centralized deployment history management with persistent storage.

**K3s cluster visualisation preview using Prometheus:**

![Proxmox Authentication Monitoring](../../../../K3s-Cluster-Configuration/Kubernetes/k3s/monitoring/Grafana-Dashboard/image1.png)

**Repository Link:** [View monitoring system](../../../../K3s-Cluster-Configuration/Kubernetes/k3s/monitoring/Grafana-Dashboard/)

**Repository Link:** [View prometheus config files](../../../../K3s-Cluster-Configuration/Kubernetes/k3s/monitoring/Prometheus-Monitoring/)

**Monitoring Features Implemented:**
- Real-time deployment status tracking
- Persistent deployment history storage
- Web-based monitoring dashboard
- Automated status updates
- Container health monitoring through Kubernetes probes

**Health Check Configuration:**
```yaml
# From build.sh - Container health monitoring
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
```

**Repository Link:** [View complete monitoring configuration](../../../../kubernetes/Laravel-k8s-deployment/build.sh)

# Implement centralized logging and monitoring
We implemented a fully-fledged dashboard using Prometheus/Grafana. Please refer to the Monitoring-toolkit deployments [here](../../../../K3s-Cluster-Configuration/Kubernetes/k3s/monitoring/)