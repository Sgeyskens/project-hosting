# Account Inventory

## Proxmox

| User                         | Realm | Groups | Role        |
|------------------------------|-------|--------|-------------|
| Mathijs.Vancaesbroeck@pve    | pve   | admins | PVEadmin    |
| Niels.Schraepen@pve          | pve   | admins | PVEadmin    |
| Otis.Hoymans@pve             | pve   | admins | PVEadmin    |
| Romy.Matthijs@pve            | pve   | admins | PVEadmin    |
| Siebe.Geyskens@pve           | pve   | admins | PVEadmin    |
| Terraform@pve                | pve   |        | Terraform   |
| root@pve                     | pve   | admins | administrator |

---

## TrueNAS

| User                    | UID  | Role               |
|-------------------------|------|--------------------|
| root                    | 0    | root               |
| truenas_admin           | 950  | local Administrator |
| Siebe.Geyskens          | 3000 | local Administrator |
| Mathijs.VanCaesbroeck   | 3001 | local Administrator |
| Niels.Schreapen         | 3002 | local Administrator |
| Romy.Matthijs           | 3003 | local Administrator |
| Otis.Hoymans            | 3004 | local Administrator |

### Client Users

| User         | UID  | Role  |
|--------------|------|-------|
| klant-vince  | 3005 | klant |
| klant-…      |      | klant |

---

## pfSense

| User                  | Groups |
|-----------------------|--------|
| admin                 | admin  |
| Siebe.Geyskens        | admin  |
| Mathijs.Vancaesbroeck | admin  |
| Niels.Schreapen       | admin  |
| Romy.Matthijs         | admin  |
| Otis.Hoymans          | admin  |
| Sync                  |        |

---

## Kubernetes Nodes

| User                   | Group |
|------------------------|--------|
| root                   | root   |
| Siebe.Geyskens         | sudo   |
| Niels.Schraepen        | sudo   |
| Mathijs.Vancaesbroeck  | sudo   |
| Romy.Matthijs          | sudo   |
| Otis.Hoymans           | sudo   |


## Change History

| Date       | Change Description            | Modified By      |
|------------|-------------------------------|------------------|
| 2025-05-28 | Initial inventory created      | Siebe Geyskens |
