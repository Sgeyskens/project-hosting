# CIS Control 8: Audit Log Management

**Objective:**  
Collect, alert, review, and retain audit logs of events that could help detect, understand, or recover from an attack.

Audit logs are essential for identifying suspicious activity, analyzing incidents, and demonstrating compliance. This section documents the implementation and proof of CIS Control 8 across the enterprise environment, using tools such as `rsyslog` and `auditd` to meet logging requirements.

## Implemented Sub-Controls

This repository includes documentation and technical evidence for the following sub-controls of CIS Control 8. Each item links to a detailed proof file demonstrating compliance.

| Sub-Control | Title                         | Description                                                                 |
|-------------|-------------------------------|-----------------------------------------------------------------------------|
| [8.1](CIS_8-1.md)   | Enable Logging                  | Logging is enabled across enterprise assets.                                |
| [8.2](CIS_8-2.md)   | Collect Audit Logs             | Logs of security-relevant events are collected from key systems.            |
| [8.5](CIS_8-5.md)   | Collect Detailed Audit Logs    | Logs include detailed user and system activity such as executed commands.   |
| [8.9](CIS_8-9.md)   | Centralize Audit Logs          | Logs are forwarded to a secure, centralized logging server.                 |
| [8.10](CIS_8-10.md) | Retain Audit Logs              | Audit logs are retained and protected against unauthorized changes.         |

## Centralized Dashboard

Here you can see our dashboard configuration files and preview of the dashboard.
[View Dashboard](../../../K3s-Cluster-Configuration/Kubernetes/k3s/monitoring/Grafana-Dashboard/README.md)

## Configuration Files

System configuration used to implement these controls is available in the following directory:  
[View configuration files](../../../K3s-Cluster-Configuration/Kubernetes/k3s/monitoring/)