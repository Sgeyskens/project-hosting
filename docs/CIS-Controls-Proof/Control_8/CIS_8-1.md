# Control 8: Audit Log Management

## 8.1: Establish and Maintain an Audit Log Management Process

### Description

Establish and maintain a logging process that captures detailed audit logs from enterprise assets. This process should define which events to log, how to securely store logs, how long to retain them, and how they are reviewed.

### Purpose

A formal audit log management process ensures that security-relevant events are consistently recorded across all systems. It also defines operational procedures for reviewing and responding to those events in a timely manner.

### Why It Matters

Without a centralized and well-documented logging process, important activity may go unrecorded or unnoticed. Logs are crucial for detecting incidents, understanding attack impact, and fulfilling compliance obligations. A clear logging policy also helps align teams on responsibilities and standardizes log collection methods.

### Outcomes

- A formalized, documented process for managing audit logs exists and is maintained.
- Logging responsibilities are clearly assigned to system administrators and security personnel.
- Logging practices are consistent across all enterprise systems and reviewed for accuracy.
- Logs are stored securely and retained in accordance with organizational policy.

### Audit Log Management Policy

The organization maintains a centralized logging process using `rsyslog` and `auditd` to ensure comprehensive log collection across enterprise assets. Key elements of the policy include:

- **Scope:** All critical systems, including Kubernetes nodes, Linux servers, and key applications.
- **Log Sources:** System logs (`rsyslog`), audit logs (`auditd`), and service-specific logs (e.g., `k3s`, `sshd`, `sudo`).
- **Log Destination:** Logs are forwarded to a centralized logging server (`ubuntu-vm-0`) and stored in `/var/log/remote/<hostname>/`.
- **Log Content:** Collected logs include timestamps, user IDs, event types, and source/destination IPs, supporting forensic analysis and compliance.
- **Retention:** Logs are retained in a tamper-evident location and managed according to organizational data retention standards.
- **Access Control:** Only authorized personnel have access to audit logs. Logs are monitored but not modified.
- **Review Process:** Logs are reviewed periodically for signs of anomalous activity or security incidents.
- **Compliance:** This logging process supports compliance with CIS Controls and organizational security policies.

System configuration used to implement these controls is available in the following directory:  
[View configuration files](../../../K3s-Cluster-Configuration/Kubernetes/k3s/monitoring/)
