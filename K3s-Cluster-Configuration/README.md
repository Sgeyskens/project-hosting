## Introduction
Welcome to the K3S-deployment repo. Here you will find all kinds of scripts relating to the deployment of our Kubernetes cluster. These scripts set up both the (node) virtual machines, node preparation and cluster installation.

## Directory structure
- `Terraform/`: This directory contains the scripts needed to deploy empty Ubuntu VM's on the Proxmox hypervisor.
- `Ansible/`: This directory contains the scripts needed to prepare empty Ubuntu VM's and turn them into K3S cluster nodes.
- `scripts/`: This directory contains all kinds of scripts to help us navigate between different folders and combine these scripts.
- `Kubernetes/`: This directory contains the information regarding Kubernetes deployment (K3S)
- `Kubernetes/kubernetes`: This directory contains the kubernetes scripts to setup the environment.
- `Kubernetes/k3s`: This directory contains the information regarding Kubernetes deployment (K3S).
- `Kubernetes/k3s/monitoring`: This directory contains all scripts used to get the monitoring systems (Prometheus, Grafana, ...) up and running.
- `Kubernetes/k3s/Laravel-k8s-deployment`: This directory contains all scripts to get Grafana, Prometheus, Lowkey, Promtail.
