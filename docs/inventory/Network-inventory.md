# network inventory

### Host: Proxmox
| Hostname | Proxmox Interface | OS Interface | IP Address     | Interface Role | Server Role | OS                   | Notes |
|----------|-------------------|--------------|----------------|----------------|-------------|----------------------|-------|
| Proxmox  | vmbr0             |              | 170.16.101.170 | WAN            | Proxmox Host|  Proxmox 8.3.5       | Hosts all other machines     |
| Proxmox  | vmbr1             |              |                | LAN            |             |                      |       |

---

### Host: pfSense (Firewall)
| Hostname | Proxmox Interface | OS Interface | IP Address     | Interface Role | Server Role | OS                   | Notes |
|----------|-------------------|--------------|----------------|----------------|-------------|----------------------|-------|
| pfSense  | vmbr0             | vtnet0       | 170.16.101.179 | WAN            | Firewall    | pfSense 2.7.2-release|       |
| pfSense  | vmbr1             | vtnet1       | 192.168.1.254  | LAN            |             |                      |       |

---


### Host: pfSense2 (Firewall-backup)

| Hostname | Proxmox Interface | OS Interface | IP Address     | Interface Role | Server Role | OS                   | Notes |
|----------|-------------------|--------------|----------------|----------------|-------------|----------------------|-------|
| pfSense2 | vmbr0             | vtnet0       | 170.16.101.239 | WAN            | Firewall    | pfSense 2.7.2-release|       |
| pfSense2 | vmbr1             | vtnet1       | 192.168.1.253  | LAN            |             |                      |       |

---

### Host: DNS-server

| Hostname   | Proxmox Interface | OS Interface | IP Address     | Interface Role | Server Role | OS             | Notes |
|------------|-------------------|--------------|----------------|----------------|-------------|----------------|-------|
| DNS-server | vmbr1             | ens18        | 192.168.1.104  | LAN            | DNS         | Ubuntu 24.04.2 |       |

---

### TrueNAS servers

| Hostname | Proxmox Interface | OS Interface | IP Address     | Interface Role | Server Role | OS                              | Notes |
|----------|-------------------|--------------|----------------|----------------|-------------|----------------------------------|-------|
| truenas  | vmbr1             | ens18        | 192.168.1.20   | LAN            | NFS Server  | TrueNAS SCALE ElectricEel 24.10 |       |
| truenas-backup | vmbr1             | ens18        | 192.168.1.120  | LAN            | NFS Server  | TrueNAS SCALE ElectricEel 24.10 | The backup NAS is supposed to be hosted at a remote site for backup security purposes.  |

---

### Kubernetes Cluster Nodes

| Hostname    | Proxmox Interface | OS Interface | IP Address     | Interface Role | Server Role             | OS             | Notes |
|-------------|-------------------|--------------|----------------|----------------|--------------------------|----------------|-------|
| ubuntu-vm-0 | vmbr1             | ens18        | 192.168.1.10   | LAN            | Kubernetes Master Node   | Ubuntu 24.04.2 |       |
| ubuntu-vm-1 | vmbr1             | ens18        | 192.168.1.11   | LAN            | Kubernetes Slave Node    | Ubuntu 24.04.2 |       |
| ubuntu-vm-2 | vmbr1             | ens18        | 192.168.1.12   | LAN            | Kubernetes Slave Node    | Ubuntu 24.04.2 |       |

---
## Change History

| Date       | Change Description            | Modified By      |
|------------|-------------------------------|------------------|
| 2025-05-27 | DNS server added     | Siebe Geyskens |


# pfSense / pfSense Backup - Port Overview

## VPN & Remote Access

| Port  | Protocol | Service   | Binding        | Description                    |
|-------|----------|-----------|----------------|--------------------------------|
| 1194  | UDP      | OpenVPN   | 172.16.101.179 | VPN endpoint for remote access |

## Web Interface & Admin

| Port | Protocol | Service   | Binding        | Description                          |
|------|----------|-----------|----------------|--------------------------------------|
| 80   | TCP      | Nginx     | *              | WebConfigurator (HTTP access)        |
| 443  | TCP      | Nginx     | *              | WebConfigurator (HTTPS access)       |
| 443  | TCP      | Nginx     | 192.168.1.254  | Web GUI bound to LAN                 |
| *    | UDP      | PHP-FPM   | *              | Web GUI backend used by NGINX        |

## Network Services

| Port | Protocol   | Service     | Binding        | Description                    |
|------|------------|-------------|----------------|--------------------------------|
| 67   | UDP        | Kea DHCPv4  | 192.168.1.254  | DHCP server for LAN            |
| 53   | UDP/TCP    | Dnsmasq     | *              | DNS resolver and forwarder     |

## Time & Logging

| Port | Protocol | Service  | Binding       | Description                                |
|------|----------|----------|---------------|--------------------------------------------|
| 123  | UDP      | NTPD     | 192.168.1.254 | Network Time Protocol for LAN              |
| 123  | UDP      | NTPD     | 127.0.0.1     | Local loopback NTP                         |
| 514  | UDP      | Syslogd  | *             | System logging (remote syslog capable)     |

---

# TrueNAS / TrueNAS Backup - Port Overview

## TrueNAS

| Port | Protocol | Description                                 |
|------|----------|---------------------------------------------|
| 22   | SSH      | Remote shell access for system management   |
| 80   | HTTP     | Unencrypted web UI for TrueNAS management   |
| 111  | RPCBind  | Port mapper for NFS and other RPC services  |
| 443  | HTTPS    | Encrypted web UI for TrueNAS management     |
| 2049 | NFS      | Network File System for shared storage      |

## TrueNAS Backup

| Port | Protocol | Description                                 |
|------|----------|---------------------------------------------|
| 22   | SSH      | Remote shell access for backup operations   |
| 80   | HTTP     | Unencrypted web UI for backup system        |
| 111  | RPCBind  | Port mapper for NFS and RPC services        |
| 443  | HTTPS    | Encrypted web UI for backup system          |
| 2049 | NFS      | NFS for backing up and restoring data       |

---


# DNS Server - Port Overview

## DNS-server

| Port | Protocol | Description                                |
|------|----------|--------------------------------------------|
| 22   | SSH      | Remote shell access to the DNS server      |
| 53   | DNS      | Used to resolve DNS requests               |

---

# Kubernetes Cluster Nodes - Port Overview

## ubuntu-vm-0 (Master Node)

| Port | Protocol | Description                                 |
|------|----------|---------------------------------------------|
| 22   | SSH      | Secure shell access to the master node      |
| 80   | HTTP     | Unencrypted Kubernetes dashboard/API access |
| 443  | HTTPS    | Secure Kubernetes dashboard/API access      |

## ubuntu-vm-1 (Worker Node)

| Port | Protocol | Description                                 |
|------|----------|---------------------------------------------|
| 22   | SSH      | Remote shell access to the first worker node |
| 80   | HTTP     | Used by containerized applications (HTTP)   |
| 443  | HTTPS    | Used by containerized applications (HTTPS)  |

## ubuntu-vm-2 (Worker Node)

| Port | Protocol | Description                                 |
|------|----------|---------------------------------------------|
| 22   | SSH      | Remote shell access to the second worker node |
| 80   | HTTP     | Used by containerized applications (HTTP)   |
| 443  | HTTPS    | Used by containerized applications (HTTPS)  |

---
## Change History

| Date       | Change Description            | Modified By      |
|------------|-------------------------------|------------------|
| 2025-05-27 | DNS server added      | Siebe Geyskens |
