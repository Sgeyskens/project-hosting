# Fly Level: Fully Automated & Self-Healing Systems - Proof of Implementation

## ✅ Kubernetes Self-Healing Systems

**Requirement Implemented:** Utilize full Infrastructure as Code with self-healing systems (e.g., Kubernetes) to orchestrate deployments.

**Implementation Details:**
Deployed applications on Kubernetes cluster with comprehensive self-healing capabilities including health checks, automatic restarts, rolling updates, resource management, and integrated SSL certificate management through Traefik and cert-manager.

**Code Example:**
```yaml
# Self-healing configuration from build.sh
containers:
- name: app
  image: ${FULL_IMAGE_NAME}
  imagePullPolicy: Always
  resources:
    requests:
      memory: "256Mi"
      cpu: "100m"
    limits:
      memory: "512Mi"
      cpu: "500m"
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

**Repository Link:** [build.sh - Self-healing Infrastructure](../../../../kubernetes/Laravel-k8s-deployment/build.sh)

**Self-Healing Features Implemented:**
- **Automatic Pod Restart**: Failed containers automatically restarted by Kubernetes
- **Health Checks**: TCP-based liveness and readiness probes ensure healthy containers
- **Rolling Updates**: Zero-downtime deployments with automatic pod replacement
- **Resource Management**: Memory and CPU limits prevent resource exhaustion
- **Automatic SSL**: Traefik and cert-manager provide automatic HTTPS certificates
- **Load Balancing**: Kubernetes services automatically distribute traffic

**SSL and Ingress Automation:**
```yaml
# Automated SSL certificate management from build.sh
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
```

**Automated Deployment Orchestration:**
```python
# Full deployment automation from main.py
@app.post("/deploy/{username}/{app_name}")
async def deploy_app(username: str, app_name: str):
    async def generate():
        try:
            # Automated sync phase
            update_deployment_status(username, app_name, "syncing")
            sync_process = await asyncio.create_subprocess_shell(
                f'cd {deployment_dir} && CLIENT={username} APP_NAME={app_name} bash sync-app.sh'
            )
            
            # Automated build and deploy phase
            update_deployment_status(username, app_name, "building")
            build_process = await asyncio.create_subprocess_shell(
                f'cd {deployment_dir} && CLIENT={username} APP_NAME={app_name} bash build.sh'
            )
            
            # Final deployment status
            update_deployment_status(username, app_name, "deployed")
            yield f"data: DEPLOYMENT_COMPLETE\n\n"
```

**Repository Link:** [main.py - Automated Orchestration](../../../../kubernetes/Management/src/main.py)

**Benefits Achieved:**
- **High Availability**: Self-healing ensures automatic recovery from failures
- **Zero-Downtime Deployments**: Rolling updates maintain service availability  
- **Automatic SSL Management**: HTTPS certificates provisioned and renewed automatically
- **Resource Optimization**: Kubernetes manages resource allocation efficiently
- **Complete Automation**: Full deployment pipeline from file sync to live application
- **Real-time Monitoring**: Web dashboard provides complete visibility into deployment status

**Repository Links:**
- [Complete Self-healing Infrastructure](../../../../kubernetes/Laravel-k8s-deployment/build.sh)
- [Automated Deployment Management](../../../../kubernetes/Management/src/main.py)
- [Real-time Monitoring Dashboard](../../../../kubernetes/Management/templates/static/js/deployment.js)
- [File Synchronization Automation](../../../../kubernetes/Laravel-k8s-deployment/sync-app.sh)


# Implement automated security scanning throughout the deployment lifecycle.
We have implemented a scanner that the entire system for vulnerabilities. It also scans builded images for vulns, through the entire deployment's lifecycle.
Please refer to [Ansible scripts](K3s-Cluster-Configuration/Ansible). Clam AV & Trivy are used. These toolkits were demonstrated in the live demo presentation.
