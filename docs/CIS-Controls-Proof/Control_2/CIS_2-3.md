# Control 2: Inventory and Control of Software Assets
## 2.3: Address Unauthorized Software

### Description
Ensure that unauthorized software is identified and removed or remediated across all enterprise assets. This includes software not present on the approved software inventory or that violates organizational policies.

### Purpose
By removing or addressing unauthorized software, organizations reduce the risk of malware, data exfiltration, or system compromise due to unvetted and potentially vulnerable applications.


### Why It Matters
Unauthorized software is often unpatched and unsupported, increasing the risk of exploitation. Managing it proactively prevents malware infections and supports policy compliance.

### Outcomes
- Reduced software-related vulnerabilities.
- Enhanced compliance with organizational and regulatory policies.
- Fewer security incidents from unauthorized or unknown applications.

### Proof

**Scan for Installed Software and Compare with Approved Software List**
- [Unauthorized-software-discovery](../../../K3s-Cluster-Configuration/Ansible/software-inventory/script.sh)

**result of scan**

![Scan result](Result.png)

**Procedure**
- [Unauthorized-software](../../procedures/unauthorizedsoftware.md)
