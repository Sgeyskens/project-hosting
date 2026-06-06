# Walk Level: Initial Load Handling & Multi-Tenancy
## Implement user authentication and authorization for multiple customers.
We make use of an [account-inventory](docs/inventory/Account-inventory.md) system. This list will be used on other platforms where user accounts are created such as pfSense, Proxmox, TrueNAS (SFTP), ...
The file permissions that the FTP-users use, are the same file permissions used on the linux system itself. By default, only said user can access its own home directory. But we make use of chroot.

## Allow multiple customers to create multiple hosted applications.
In Walk level, we showcased that a single user can create applications. In the exhibit below, a second user created an application.
![image](2025-05-28_22.42.10_dashboard.banaantje.be_0e97a5ee8a93.png)

## Introduce basic load balancing (e.g., round-robin DNS or simple reverse proxy).
We make use of Traefik to do kubernetes ingress traffic routing. It is a reverse proxy and also does simple loadbalancing.