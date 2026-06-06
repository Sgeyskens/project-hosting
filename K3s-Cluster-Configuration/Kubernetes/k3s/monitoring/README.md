# Kubernetes Monitoring Stack

This repository contains the manifests required to deploy a full-featured monitoring stack for a Kubernetes (k3s) cluster. The stack includes **Prometheus** for metrics, **Loki** for logs, **Grafana** for visualization, and **Promtail** as the log forwarding agent.

---

## Directory Structure

- **`Grafana-Dashboard/`**  
  Contains all files necessary to install and configure the Grafana dashboard as used on our platform.

- **`Prometheus-Monitoring/`**  
  Includes all Kubernetes manifests required to set up Prometheus monitoring for the Kubernetes cluster. This directory is explained in detail below.

- **`Loki-Logging/`**  
  Contains installation files for Loki, the log aggregation system used for monitoring system logs.

- **`Loki-Logging/Promtail-Agent/`**  
  Subdirectory containing the manifests for deploying Promtail, the log shipping agent that forwards logs to Loki.

- **`Rsyslog-Logging/`**  

---

## Monitoring Tools Overview

This monitoring stack integrates several open-source tools:

- **Grafana**  
  A visualization platform that displays metrics and logs from Prometheus and Loki using customizable dashboards.

- **Prometheus**  
  A monitoring and alerting toolkit that scrapes numeric metrics from Kubernetes components and services.

- **Loki**  
  A log aggregation system that works seamlessly with Grafana. It collects logs based on Kubernetes labels.

- **Promtail**  
  A lightweight agent that ships logs from each node to Loki by tailing system logs.

- **Rsyslog**
  A lightweight tool for audit logging and centralizing.
---