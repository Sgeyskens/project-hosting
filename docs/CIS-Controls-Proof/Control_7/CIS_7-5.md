# Control 7: Continuous vulnerability management
## Control 7.5: Perform Automated Vulnerability Scans of Internal Enterprise Assets

### Description
Automated vulnerability scanning of internal enterprise assets ensures that systems not directly exposed to the internet are also monitored for known vulnerabilities. These internal assets—such as internal servers, virtual machines, container nodes, and management interfaces—can be exploited by attackers who have gained initial access to the environment.

### Purpose
This control aims to identify and remediate vulnerabilities within internal systems, which may be overlooked despite being critical to infrastructure and operations. Internal scanning complements external scans by providing a comprehensive view of the organization’s security posture.

### Implementation Strategy

- **Scanning Tools**: Use reputable automated vulnerability scanning tools such as Trivy and ClamAV, or Nmap with vulnerability scripts to perform scheduled scans.
- **Target Systems**: All non-public systems, including Kubernetes nodes.
- **Frequency**: Perform scans bi-weekly or immediately after significant infrastructure changes (e.g., new software installation, system upgrades).
- **Logging**: Store scan logs in a centralized location.

### Why It Matters
Internal assets are often assumed to be safe, but in reality, attackers who bypass perimeter defenses often exploit internal weaknesses. Routine internal scanning helps detect vulnerabilities, misconfigurations, and outdated software that could lead to privilege escalation or lateral movement.

### Outcomes
- Improved security awareness and hygiene of internal systems.
- Reduced risk of internal exploitation.
- Faster remediation cycles for discovered vulnerabilities.
- Support for compliance with internal audit and regulatory standards.

### Tools Used
- **Trivy**: To detect vulnerabilty on systems and configurations
- **Scheduled Cron Jobs**: To run scans automatically and send results to sysadmins.

### Proof

We scan not only the externally accessable assest but also our monitoring and logging infrastructure.

We deployed a ansible playbook that create a cron job that scans the kubernetes cluster nodes for vulnerablities using Trivy.

[Cron-playbook](../../../K3s-Cluster-Configuration/Ansible/Trivy/playbook.yml)

We scan the contrainer images used to manage and deploy the client application during deployment. We also check for misconfigurations in the deployment.

using this [script](../../../K3s-Cluster-Configuration/Ansible/Trivy/files/vulnerabilty-scan.sh)

The output created during the scanning process is stored and reviewed on the centralize logging VM.

**example output:**

Virtual Machine vulnerability scan.

![image](VM-vulnerablity.png)

Deployment misconfiguration scan.

![image](Misconfiguration.png)

Contrainer image scan.

![image](Image.png)
