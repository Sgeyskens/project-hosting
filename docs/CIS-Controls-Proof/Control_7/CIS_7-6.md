# Control 7: Continuous vulnerability management
## Control 7.3: Perform Automated Vulnerability Scans of Externally-Exposed Enterprise Assets

### Description
Automated vulnerability scanning of externally-exposed enterprise assets (such as websites, VPN gateways, or remote access tools) is essential for identifying security weaknesses that are accessible from the internet. This control ensures that vulnerabilities are detected and addressed before they can be exploited by attackers.

### Purpose
The goal of this control is to:
- Continuously monitor internet-facing assets for known vulnerabilities.
- Rapidly identify misconfigurations or unpatched services.
- Proactively mitigate risks before they can be leveraged in attacks.

### Implementation Strategy

- **Scanning Tools**: Use reputable automated vulnerability scanning tools such as Trivy and ClamAV, or Nmap with vulnerability scripts to perform scheduled scans.
- **Scope**: Include all assets accessible from the public internet (e.g. kubernetes cluster vms)
- **Frequency**: Perform automated scans at least daily, and additionally after significant changes (e.g., software upgrades, new deployments).

### Why It Matters
Externally accessible assets are the most likely targets of attackers. Regular vulnerability scanning allows organizations to detect and fix issues like outdated software, open ports, and weak configurations before they are exploited.

### Outcomes
- Increased visibility into the security posture of public-facing assets.
- Reduced risk of external attacks due to known vulnerabilities.
- Compliance with industry standards and audit requirements.

### Tools Used
- **Trivy**: To detect vulnerabilty on systems and configurations
- **Scheduled Cron Jobs**: To run scans automatically and send results to sysadmins.

### Proof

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

Used contrainer image.

![image](Image.png)

