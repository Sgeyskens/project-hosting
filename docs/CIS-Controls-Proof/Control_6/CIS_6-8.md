# Control 6: Access Control management
## Control 6.8: Define and Maintain Role-Based Access Control (RBAC)

### Description
Role-Based Access Control (RBAC) is a security approach that restricts system access to authorized users based on their role within an organization. RBAC ensures users only have access to the information and resources necessary to perform their job functions.

### Purpose
The purpose of this control is to enforce the principle of least privilege by granting permissions based on well-defined roles, reducing the risk of unauthorized access, and simplifying access management.

### Implementation Strategy

- **Define Roles**: Establish clear roles based on job responsibilities (e.g., Administrator, Developer, Client User, Auditor).
- **Assign Permissions**: Each role is assigned specific access rights to systems, files, and services.
- **User Mapping**: Users are assigned to roles instead of being given direct access. A user may belong to one or more roles.
- **Central Management**: Access control is managed centrally (e.g., through TrueNAS, pfSense, Kubernetes RBAC, Proxmox groups).
- **Regular Review**: RBAC definitions and role assignments are reviewed at least quarterly to ensure they reflect current responsibilities.

### Why It Matters
RBAC minimizes the risk of unauthorized access and privilege misuse by clearly defining who has access to what. This improves accountability, simplifies audits, and enhances the organization’s security posture.

### Outcomes
- Users only access the resources needed for their role.
- Reduced exposure of sensitive systems and data.
- Simplified user management and compliance verification.
- Easier revocation of access when a user's role changes or they leave the organization.

### Examples

- On **Proxmox**, users are grouped into `admins` and assigned the `PVEAdmin` role to manage virtual machines.
- On **TrueNAS**, users like `truenas_admin` and `Siebe.Geyskens` are assigned the `local Administrator` role. Clients have their own group where they have access to only the thinks they need.
- On **pfSense**, system users are grouped under the `admin` group with specific web interface rights.
- On **Kubernetes**, sudo privileges are assigned only to cluster administrators, while client applications and services use service accounts with limited permissions.

### Maintenance
- Role definitions and associated permissions are documented and stored in the internal access control register.
- Changes to user roles must be reviewed and approved by the designated system administrator.
- All access control changes are logged and audited.

### Proof

Account details are stored and reviewed in the centralized inventory:  
[Account Inventory](../../inventory/Account-inventory.md)