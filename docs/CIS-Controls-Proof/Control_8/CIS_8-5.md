# Control 8: Audit Log Management

## 8.5: Collect Detailed Audit Logs

### Description

Collect detailed audit logs for enterprise assets handling sensitive data or performing critical functions. Ensure logs include sufficient context to understand user activity, process execution, and system changes.

### Purpose

The purpose of collecting detailed audit logs is to capture comprehensive records of system-level and user-level events. This enables organizations to detect unauthorized access, trace system modifications, and respond effectively to security incidents involving high-value systems.

### Why It Matters

Systems that process sensitive data or perform essential operations are frequent targets for attackers. Detailed logs allow security teams to understand the full scope of an event—including who did what, when, and how. They also help meet regulatory requirements and support forensic investigations. Without sufficient detail, key clues about malicious activity may be missed.

### Outcomes

- Auditd or an equivalent tool is installed and active on all critical systems.
- Audit rules are configured to track sensitive operations (e.g., file access, user logins, privilege escalation).
- Collected logs are detailed, capturing context such as executable paths, user IDs, and command-line arguments.
- Logs are protected from unauthorized access and stored in a central location.

## Proof

### Audit service is active on source system

![Audit service is active on source system](Images/CIS_8-5-Proof1.png)

`systemctl status auditd` shows `auditd` running on `ubuntu-vm-1`, confirming that detailed auditing is enabled.

---

### Centralized collection of detailed audit logs

![Centralized collection of detailed audit logs](Images/CIS_8-5-Proof2.png)

The log file `auditd.log` appears in `/var/log/remote/ubuntu-vm-1/` on the central log server `ubuntu-vm-0`, confirming that audit logs are being forwarded.

---

### Detailed data logs 

![Detailed data logs ](Images/CIS_8-5-Proof3.png)

The log file `sudo.log` appears in `/var/log/remote/ubuntu-vm-1/` on the central log server `ubuntu-vm-0`, this shows all times that sudo is used in great detail.

System configuration used to implement these controls is available in the following directory:  
[View configuration files](../../../K3s-Cluster-Configuration/Kubernetes/k3s/monitoring/)

