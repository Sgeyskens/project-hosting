# Control 8: Audit Log Management

## 8.9: Centralize Audit Logs

### Description

Centralize the collection of audit logs from enterprise assets. Configure systems to send their logs to a centralized log management system for secure storage and analysis.

### Purpose

The goal of centralizing audit logs is to enable efficient monitoring, analysis and correlation of security events across the organization. A centralized approach simplifies log management and provides a single source of truth for audits, investigations, and compliance.

### Why It Matters

Without centralized logging, logs remain siloed on individual systems, increasing the risk that critical security events are missed or tampered with. Centralization ensures logs are collected even if an endpoint is compromised and supports robust alerting, threat detection and incident response workflows. It also meets many regulatory requirements for log retention and protection.

### Outcomes

- All enterprise assets are configured to forward audit and system logs to a central logging server.
- Security teams have a unified view of enterprise events across systems.

### Proof

#### Central server receives logs from remote systems

![Central server receives logs from remote systems](Images/CIS_8-9-Proof1.png)

![Central server receives logs from remote systems](Images/CIS_8-9-Proof2.png)

The directory `/var/log/remote/` on `ubuntu-vm-0` contains all directories for remote logging from all enterprise assets.

The directory `/var/log/remote/ubuntu-vm-1/` on `ubuntu-vm-0` contains logs forwarded from the asset `ubuntu-vm-1`.

System configuration used to implement these controls is available in the following directory:  
[View configuration files](../../../K3s-Cluster-Configuration/Kubernetes/k3s/monitoring/)
