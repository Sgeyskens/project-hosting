# Control 5: Account Management  
## 5.3: Disable Dormant Accounts

### Description  
Dormant or inactive user accounts present a security risk if they are not regularly monitored and removed or disabled. Attackers can exploit unused accounts that remain enabled to gain unauthorized access to systems without detection.

### Implementation Policy  
- User accounts that have not been used within **30 days** are considered dormant.
- Dormant accounts are **disabled or removed** based on their relevance and purpose.
- Accounts created for temporary use (e.g., testing, contractors) are set with an **expiration date** wherever possible.

### Why It Matters  
Unused accounts increase the organization's attack surface and reduce accountability. Disabling them ensures only active and authorized users retain access to enterprise systems.

### Outcomes  
- Reduced risk of unauthorized access via forgotten or neglected accounts.  
- Improved auditability and user access tracking.  
- Compliance with identity and access management (IAM) best practices.

### Proof  
- We didn't have a lot of dormant account so we disabled most root accounts.

  **Proxmox**

  ![Proxmox](Proxmox.png)

  **PFsense**

  ![PFsense](PFsense.png)

  **Truenas**
  
  ![PFsense](Truenas.png)

  **Procedure**
  [policy](../../procedures/DormantAccounts.md)