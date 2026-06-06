# SKIL2.2 Project Hosting team VCO3
## Intro
This repo is used to host PHP/Laravel applications on a single hypervisor server inside of a kubernetes (k3s) cluster.

### Infrastructure schematic
![Infrastructure](docs/images/infradesign.png)

### Logical software diagram
![Software diagram](docs/images/softwarediagram.png)


## Directory structure
- `docs/`: This directory should contain all documentation related to the project.
- `docs/requirements/cis_controls/`: This directory contains the checklists for the CIS Security Controls that your team is implementing.
- `docs/requirements/automation/`: This directory contains the checklists for the Automation level that the team implemented.
- `docs/requirements/scaling/`: This directory contains the checklists for the Scaling level that the team implemented.
- `Kubernetes/?`: This directory contains the information regarding Kubernetes deployment (K3S)
- `K3s-Cluster-Configuration/`: This directory holds the repository with the actual deployment scripts used behind the scenes.
- `K3s-Cluster-Configuration/Terraform`: This directory has information on Terraform deployment files. It deploys the (empty ubuntu) virtual machines in Proxmox hypervisor.
- `K3s-Cluster-Configuration/Ansible`: This directory has information on Ansible deployment files. It deploys the K3S-environment.
- For all other files, you can use any directory structure that you see fit. Make sure to document it in the README.md file.
