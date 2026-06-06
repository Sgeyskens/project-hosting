# Control 1: Inventory and Control of Enterprise Assets

## 1.2: Address Unauthorized Assets

### Description
Ensure that unauthorized assets are either removed from the network or quarantined as soon as they are discovered. Unauthorized assets can include devices, systems that do not comply with or are unknown to us.

### Purpose
Promptly addressing unauthorized assets reduces the risk of compromise, data leakage, or malicious activity. It ensures that only approved and managed devices are allowed to operate in the enterprise environment.

### Why It Matters
Unauthorized assets often lack proper security controls and can serve as entry points for attackers. By identifying and removing or isolating these assets, organizations limit the attack surface and enhance overall security posture.

### Outcomes
- Unauthorized devices are identified quickly and removed or quarantined.
- Only approved assets are allowed to communicate within the environment.
- Reduced risk of breaches originating from unmanaged or rogue systems.

### Proof

**Scan for assets and Compare with Approved asset List**
- [Asset Discovery](../../../K3s-Cluster-Configuration/scripts/unauthorized-assest.sh)

**result of scan**

![Scan result](Result.png)

**Procedure**
- [Unauthorized Asset Response Procedure](../../procedures/unauthorizedhardware.md)


