# Control 4: Secure Configuration of Enterprise Assets & Software
## 4.4: Implement and Manage a Firewall on Servers

### Description
Deploy and manage host-based firewalls on all enterprise servers to restrict inbound and outbound network connections based on an approved policy. Firewalls help enforce segmentation and reduce the attack surface by limiting unnecessary network communication.

### Purpose
Firewalls are a foundational security control that block unauthorized access and help isolate systems. Implementing host-based firewalls ensures consistent protection even when network perimeter defenses are bypassed.

### Why It Matters
Without host-based firewalls, servers are exposed to unnecessary and potentially dangerous network traffic. Firewalls reduce the risk of lateral movement, unauthorized access, and help enforce least-privilege networking.

### Outcomes
- Restricted network communication to known-good paths.
- Enhanced server isolation and containment of threats.
- Improved compliance posture with regulatory standards.

### Proof
We deploy and manage the firewall using Ansible. The firewall is installed on all cluster nodes. It is a simple `ufw`-based configuration that only allows traffic on:

- **Port 22** (SSH)  
- **Port 80** (HTTP)  
- **Port 443** (HTTPS)

and deny the rest.

To run the Ansible playbook (execute this in the root directory of the repository):

```bash
ansible-playbook Step4-kubeadm/Ansible/firewall/playbook.yml -i Step4-kubeadm/Ansible/Ansible-K3s/inventory.yml
```
- [firewall-playbook](../../../K3s-Cluster-Configuration/Ansible/firewall/playbook.yml)

![image](Result.png)