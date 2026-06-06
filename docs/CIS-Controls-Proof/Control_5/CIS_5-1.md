# Control 5: Account Management  
## 5.1: Establish and Maintain an Inventory of Accounts

### Description
Maintain an up-to-date inventory of all user and service accounts across enterprise assets. This includes accounts on servers, workstations, applications, databases, network devices, and cloud services. The inventory should capture relevant details such as account type, associated user or service, privilege level, and last activity date.

### Purpose
A complete inventory of accounts ensures visibility into who has access to what systems and data. It supports accountability, enables identification of unauthorized or inactive accounts, and is foundational to proper access management.

### Why It Matters
Accounts are entry points into your environment. Unauthorized, unused, or overly privileged accounts are common targets for attackers. Without an accurate account inventory, it is difficult to enforce access controls or detect anomalies.

### Outcomes
- Clear visibility into all user and service accounts.
- Easier identification of unauthorized or unused accounts.
- Improved enforcement of least privilege and account lifecycle policies.
- Stronger support for audits and incident response.

### Proof

Account details are stored and reviewed in the centralized inventory:  
[Account Inventory](../../inventory/Account-inventory.md)


#### Ansible script to create users on cluster nodes
To run the Ansible playbook (execute this in the root directory of the repository):

```bash
ansible-playbook Step4-kubeadm/Ansible/create-users/playbook.yml -i Step4-kubeadm/Ansible/Ansible-K3s/inventory.yml
```
- [users-playbook](../../../K3s-Cluster-Configuration/Ansible/create-users/playbook.yml)
