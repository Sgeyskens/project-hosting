# Prometheus Monitoring for Kubernetes (k3s)

This directory contains all the necessary Kubernetes manifest files to deploy a complete Prometheus-based monitoring stack on a lightweight Kubernetes cluster using k3s.

## Overview

The stack includes:
- **Prometheus Server** for metrics scraping and storage
- **Alertmanager** for alert processing
- **Node Exporter** and **Kube-State-Metrics** for exposing node and cluster-level metrics
- **Pushgateway** for ephemeral job metrics
- **Ingress** configuration for external access
- **Persistent Volume Claims** for Prometheus data storage

---

## File Descriptions

### Ingress

- **`ingress-class.yml`**  
  Defines a custom ingress class, which may be required depending on the ingress controller being used (e.g., Traefik, NGINX).

- **`ingress.yaml`**  
  Configures ingress routes to expose Prometheus, Alertmanager, and possibly other services externally.

---

### Alertmanager

- **`prometheus-alertmanager-headless-svc.yaml`**  
  Headless service used for stable network identity in StatefulSets.

- **`prometheus-alertmanager-ss.yaml`**  
  StatefulSet that deploys the Alertmanager pods. Useful for maintaining identity across restarts.

- **`prometheus-alertmanager-svc.yaml`**  
  ClusterIP service to expose Alertmanager within the cluster.

---

### Kube State Metrics

- **`prometheus-kube-state-metrics-deployment.yaml`**  
  Deployment for the `kube-state-metrics` service, which exposes Kubernetes object states as metrics.

- **`prometheus-kube-state-metrics-svc.yaml`**  
  Service to expose the `kube-state-metrics` deployment internally within the cluster.

---

### Node Exporter

- **`prometheus-node-exporter-ds.yaml`**  
  DaemonSet to deploy `node-exporter` on every node to collect hardware and OS metrics.

- **`prometheus-node-exporter-svc.yaml`**  
  ClusterIP service to expose metrics from the node exporter.

---

### Pushgateway

- **`prometheus-pushgateway-deployment.yaml`**  
  Deployment for Prometheus Pushgateway, useful for jobs that cannot be scraped.

- **`prometheus-pushgateway-svc.yaml`**  
  Service to expose the Pushgateway.

---

### Prometheus Server

- **`prometheus-pvc.yaml`**  
  PersistentVolumeClaim for Prometheus to persist metric data across pod restarts.

- **`prometheus-server-deployment.yaml`**  
  Deployment for Prometheus server. Includes configuration for scraping targets.

- **`prometheus-server-ext-svc.yaml`**  
  LoadBalancer or NodePort service to expose Prometheus server externally.

- **`prometheus-server-svc.yaml`**  
  ClusterIP service for internal communication with Prometheus server.

---

### Miscellaneous

- **`prometheus-service.yaml`**  
  May contain additional or custom service definitions not covered above (verify the content to clarify its purpose).

---
