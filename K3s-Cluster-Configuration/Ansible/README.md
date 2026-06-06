# Ansible Configuration Playbooks

This directory contains all Ansible playbooks used to automate the configuration and setup of our infrastructure. The playbooks are structured into subfolders based on their function and the component they configure.

Each subfolder contains relevant playbooks, variable files, and inventories necessary to apply consistent and repeatable configurations across our servers and services.

## Folder Structure

### `firewall/`
Contains playbooks to configure and manage host-based firewalls using UFW. This ensures only approved network ports (e.g., SSH, HTTP, HTTPS) are open, enforcing network segmentation and security.

### `create-users/`
Automates the creation of local user accounts, assigns appropriate groups and permissions, and ensures consistent identity management across all systems.

### `software-inventory/`
A playbook that pulls all installed software from the system and compares it to a list of approved software packages.

### `clam/`
Deploys anti-malware tools (e.g., ClamAV or similar) and configures scheduled scans and real-time protection, strengthening endpoint defense.

### `trivy/`
Deploys all trivy scan and makes cron jobs to run the scans.

### `Ansible-K3s` 
This holds the entire configuration necessary to deploy the k3s kubernetes clusters. It installs k3s, connects all the nodes, and configures them.
---

## How to Use

To run a specific playbook, use the following command:

```bash
ansible-playbook <subfolder>/playbook.yml -i Ansible-K3s/inventory.yml
