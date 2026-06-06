**Repository Link:** [deployment.js](../../../../kubernetes/Management/templates/static/js/deployment.js)
=======
**Authentication logs dashboard preview:**

![Proxmox Authentication Monitoring](image8.png)

**Repository Link:** 

[View monitoring dashboard](../../../../K3s-Cluster-Configuration/Kubernetes/k3s/monitoring/Grafana-Dashboard/)

## ✅ Version Control for Automation Scripts

**Requirement Implemented:** Store automation scripts and configurations in version control (e.g., GitLab or GitHub).

**Implementation Details:**
All automation scripts, Kubernetes configurations, and deployment management code are stored in GitLab repository with proper branching strategy and automated deployment processes.

**Repository Structure:**
```
/kubernetes/
├── Laravel-k8s-deployment/
│   ├── sync-app.sh           # SFTP synchronization
│   ├── build.sh              # Docker build & K8s deploy
│   └── config.env            # Dynamic configuration
├── Management/
│   ├── src/main.py           # FastAPI backend
│   └── templates/static/js/  # Frontend monitoring
```

**Repository Link:** [Complete automation codebase](../../../../kubernetes/)

**Version Control Benefits:**
- Complete audit trail of all automation changes
- Rollback capabilities for failed deployments
- Collaborative development with merge request reviews
- Automated deployment pipeline integration
