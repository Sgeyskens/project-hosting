# Proxmox VE Data Inventory

## Critical Data Inventory

| Data Type              | Description                                                       | Sensitivity | Storage Location(s)                             | Notes |
|------------------------|-------------------------------------------------------------------|-------------|-------------------------------------------------|-------|
| User Account Info      | Usernames, roles, permissions for web GUI and API                | High        | `/etc/pve/user.cfg`                             | Local user database |
| Authentication Realms  | Auth source configurations (PAM, LDAP, etc.)                    | Medium      | `/etc/pve/domains.cfg`                          | Controls how users authenticate |
| Permissions & Roles    | Access control for users/groups to datacenter, VMs, etc.         | Medium      | `/etc/pve/priv/acl.cfg`, `/etc/pve/user.cfg`    | Defines what users can access |
| VM Configuration Files | VM hardware config: CPU, RAM, disk, ISO, etc.                    | High        | `/etc/pve/qemu-server/<vmid>.conf`              | One file per VM |
| VM Disk Images         | Virtual hard disks (user OS, data, applications)                 | High        | `/var/lib/vz/images/<vmid>/` (or other storage) | Path depends on storage type (local, ZFS, etc.) |
| VM Snapshots           | Point-in-time backup of VM state                                 | High        | Same as VM disk location                        | If snapshots are taken |
| VM Metadata            | Names, IDs, descriptions, tags                                   | Medium      | `/etc/pve/qemu-server/`, `/etc/pve/vmids`       | Shown in GUI |
| Audit Logs (optional)  | UI/API access logs, system logs                                  | Medium      | `/var/log/syslog`, `/var/log/daemon.log`        | Logging may be minimal unless extended externally |
| Session Tokens         | Session cookies or API tokens                                    | Low         | Stored in memory / browser                      | Temporary per session |

## Notes

- VM data is **potentially highly sensitive** depending on the workloads and guest operating systems.
- If using shared storage (e.g., NFS, Ceph, ZFS), storage paths will vary.
- Snapshots and backups must also be inventoried if in use.

## Change History

| Date       | Change Description                        | Modified By        |
|------------|-------------------------------------------|--------------------|
| 2025-05-27 | Added VM creation data to inventory       | Siebe Geyskens   |
| 2025-05-27 | Initial version with user account data    | Siebe Geyskens   |# pfSense Firewall Data Inventory

# PFsense (firewall / backup)
## Critical Data Inventory

| Data Type                       | Description                                                               | Sensitivity | Storage Location(s)                                              | Notes |
|--------------------------------|---------------------------------------------------------------------------|-------------|-------------------------------------------------------------------|-------|
| VPN Credentials (Usernames/Passwords) | User authentication data for VPN access                                   | High        | `/conf/config.xml`<br>GUI: VPN > OpenVPN > Users                  | Encrypted in export |
| VPN Keys and Certificates      | Used to authenticate server and clients over VPN                          | High        | `/conf/config.xml`<br>GUI: System > Cert Manager                  | May include CA, server certs, and client certs |
| Firewall Rules & NAT Configs   | Define network security boundaries and translation rules                  | Medium      | `/conf/config.xml`<br>GUI: Firewall > Rules / NAT                | Config includes aliases and scheduling |
| DHCP and Static IP Mappings    | IP-MAC bindings for devices                                               | Medium      | `/conf/config.xml`<br>GUI: Services > DHCP Server                 | Used for device identification |
| VPN Logs / Connection History  | Contains connection timestamps, source IPs, usernames                     | High        | `/var/log/openvpn.log`<br>`/var/log/ipsec.log`<br>`/var/log/system.log` | Can be rotated or purged for compliance |
| Admin/User Accounts            | Users with access to GUI and VPN services                                 | High        | `/etc/passwd`, `/etc/group`, `/conf/config.xml`                  | Includes roles and access levels |
| System Config Backups          | Full configuration, including secrets                                     | High        | `/conf/backup/`<br>Manual downloads from Diagnostics > Backup     | Store securely offline or encrypted |


## Change History

| Date       | Change Description            | Modified By      |
|------------|-------------------------------|------------------|
| 2025-05-27 | Initial inventory created      | Siebe Geyskens |


# TrueNAS (NAS / backup)

## Critical Data Inventory

| Data Type             | Description                                                    | Sensitivity | Storage Location(s)                         | Notes |
|-----------------------|----------------------------------------------------------------|-------------|---------------------------------------------|-------|
| Application Files     | Files stored by client applications (e.g., project data, logs) | High        | `/mnt/<pool>/<dataset>/`                    | Mounted via NFS, SMB, FTP, etc. |
| FTP User Credentials  | Usernames and passwords for FTP access                         | High        | `/etc/passwd`, `/etc/shadow`, `/etc/ftpusers` or LDAP | Shared with dashboard login |
| TrueNAS Web UI Users  | Web UI and API access credentials                              | High        | Same as system users if not using LDAP      | Use strong passwords |
| FTP Access Logs       | Login, logout, file access, uploads/downloads                  | Medium      | `/var/log/ftp*` or `/var/log/messages`      | May vary by FTP server used |
| Dataset Metadata      | ZFS dataset names, properties, permissions                     | Medium      | `/mnt/<pool>/`, managed via Web UI          | Includes quotas, compression, etc. |
| Snapshot/Backup Data  | ZFS snapshots and replication jobs                             | High        | Same dataset location                       | Snapshot metadata in ZFS |
| Configuration Backup  | Full system config export (UI → System → General)              | High        | UI Export or `/data/freenas-v1.db`          | Contains system + user config |
| Encryption Keys       | Dataset encryption keys (if used)                              | Critical    | `/etc/zfs/` or via UI                       | Must be backed up securely |
| SMB/NFS Shares        | Share definitions and ACLs                                     | Medium      | `/etc/samba/smb4.conf`, UI defined          | Includes user/group access |

## Notes

- FTP users share authentication with the **TrueNAS Web UI**, increasing their impact.
- Application files may include sensitive client data.

## Change History

| Date       | Change Description                             | Modified By        |
|------------|------------------------------------------------|--------------------|
| 2025-05-27 | Initial inventory for application and FTP data | Siebe Geyskens   |

# K3s Kubernetes Cluster Data Inventory

## Critical Data Inventory

| Data Type              | Description                                                     | Sensitivity | Storage Location(s)                        | Notes |
|------------------------|------------------------------------------------------------------|-------------|--------------------------------------------|-------|
| Customer Application Data | Application data (e.g., uploads, transactions, user content)    | High        | Persistent Volumes (e.g., Longhorn, NFS)    | Mounts defined in PVCs |
| Customer Database Data | Database files (MySQL, PostgreSQL, etc.) inside pods             | Critical    | PVC-backed storage (e.g., `/var/lib/mysql`) | Ensure encrypted volumes |
| Monitoring Metrics     | Prometheus/Grafana data                                          | Medium      | `prometheus` pod volume (PVC), Grafana SQLite | May contain system/internal metrics |
| Logging Data           | Logs from all cluster pods (via Fluentd, Loki, etc.)             | Medium      | PVC for log aggregation service             | Retention policies recommended |
| Kubernetes Secrets     | DB credentials, API tokens, config secrets                       | Critical    | `kube-system` namespace, etcd (or K3s DB)   | Protect with RBAC and encryption |
| Kubernetes ConfigMaps  | Application/environment configs                                  | Medium      | Cluster-wide (non-sensitive)               | Should be version-controlled |
| Container Images       | App containers from private or public registries                | Medium      | `/var/lib/rancher/k3s/agent/containerd/`    | Keep base images up to date |
| TLS Certificates       | For ingress or internal services (e.g., cert-manager)            | High        | Secrets or cert-manager store               | Rotate regularly |
| Cluster Configuration  | K3s config, kubeconfig, manifests                                | High        | `/etc/rancher/k3s/`, `/etc/kubernetes/`     | Back up and secure kubeconfig |
| Node Audit/Log Files   | kubelet logs, system logs                                        | Medium      | `/var/log/`, system journal                 | Useful for troubleshooting and auditing |

## Notes

- The customer database and application data are **most sensitive**. 

## Change History

| Date       | Change Description                              | Modified By      |
|------------|--------------------------------------------------|------------------|
| 2025-05-27 | Initial inventory for monitoring, logs, and apps | Siebe Geyskens |

# BIND DNS Server Data Inventory

## Critical Data Inventory

| Data Type              | Description                                                        | Sensitivity | Storage Location(s)            | Notes |
|------------------------|---------------------------------------------------------------------|-------------|--------------------------------|-------|
| DNS Zone Files         | Configuration for domain names, A/AAAA, MX, CNAME, NS records       | High        | `/etc/bind/zones/`, `/var/named/` | Often static, can expose internal infra |
| named.conf             | Main BIND configuration file                                        | High        | `/etc/bind/named.conf`          | Includes zone definitions, keys |
| named.conf.options     | Resolver, recursion, and logging settings                           | Medium      | `/etc/bind/named.conf.options`  | Adjust for caching/forwarding |
| TSIG Keys              | Transaction signatures for secure zone transfers (AXFR/IXFR)        | Critical    | `/etc/bind/keys/` or inline in config | Protect with file permissions |
| Log Files              | DNS query logs, error logs                                          | Medium      | `/var/log/syslog`, `/var/log/named/` | May contain client query history |
| rndc.conf              | Remote management config (for `rndc` utility)                       | High        | `/etc/bind/rndc.conf`           | Contains control key |
| DNS Cache              | Temporarily stored query results                                    | Low         | In-memory                        | Volatile, not saved to disk |
| Forwarding Config      | Upstream DNS server IPs (e.g., 8.8.8.8)                             | Low         | `named.conf.options`            | May affect query privacy |
| ACLs                   | IP-based access rules for recursion or zone transfer                | Medium      | `named.conf.options` or `acl` block | Key for restricting abuse |
| PID and Runtime State  | Process ID and runtime status                                       | Low         | `/run/named/named.pid`, `/var/run/` | Used by services and monitoring |

## Notes

- **Zone files and config files** are critical—backup regularly and control access.

## Change History

| Date       | Change Description                      | Modified By      |
|------------|------------------------------------------|------------------|
| 2025-05-27 | Initial data inventory for BIND DNS     | Siebe Geyskens |
