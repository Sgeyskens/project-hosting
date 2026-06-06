# Control 8: Audit Log management

## 8.2: Collect Audit Logs

### Description

Collect audit logs. Ensure that logging, per the enterprise’s audit log management process, has been enabled across enterprise assets.

### Purpose

The purpose of collecting audit logs is to create a reliable, tamper-evident record of activity within an organization’s IT environment. This enables security teams to detect malicious behavior, troubleshoot incidents, and provide evidence during investigations or audits.

### Why It Matters

Audit logs provide a critical source of truth for detecting anomalies, understanding the scope of incidents, and verifying the integrity of systems. Without comprehensive logging, it becomes nearly impossible to identify the cause and impact of a security event, which can delay response times and increase risk exposure. Furthermore, regulatory and industry standards often mandate log collection to ensure accountability and traceability.


### Outcomes

- Logging is enabled on key systems, applications, and services, capturing relevant security events.
- Logs include essential details such as timestamps, source and destination addresses, user identifiers, and event types.
- Logs are collected in a centralized and secure location to support monitoring and analysis.
- The organization can reconstruct events for forensic analysis and demonstrate due diligence.

## Proof

### Logging service is active on central log server

![Proof of logging service status being active](Images/CIS_8-2-Proof1.png)  
`systemctl status rsyslog` confirms that the rsyslog service is installed and running on `ubuntu-vm-0`, the central log server.

---

### Logging configuration is in place on all enterprise assets

[Rsyslog configuration](../../../K3s-Cluster-Configuration/Kubernetes/k3s/monitoring/Rsyslog-Logging)  
This configuration ensures logs are forwarded from sources like `ubuntu-vm-1` to the central server securely and reliably.

---

### Logs are being collected and stored

![Proof of logs being collected](Images/CIS_8-2-Proof2.png)  
This screenshot shows that log files from `ubuntu-vm-1` are appearing on `ubuntu-vm-0` under `/var/log/remote/`, indicating successful remote log collection.

---

### Logs contain relevant audit data

![Proof of logs being collected](Images/CIS_8-2-Proof3.png)  
Example log entries contain critical audit information, such as:
- Timestamps
- User identifiers (UID, AUID)
- Executed commands
- Session IDs
- Terminal and login details

This confirms logs are collecting sufficient detail for audit, monitoring, and forensic investigation.

System configuration used to implement these controls is available in the following directory:  
[View configuration files](../../../K3s-Cluster-Configuration/Kubernetes/k3s/monitoring/)