# Control 4: Secure Configuration of Enterprise Assets & Software
## 4.3: Configure Automatic Session Locking on Enterprise Assets

### Description
Automatic session locking ensures that unattended systems are not left accessible, reducing the risk of unauthorized access. This is achieved by configuring systems to automatically lock or terminate user sessions after a period of inactivity.

### Why It Matters
Unattended and unlocked sessions are a common entry point for unauthorized access. Enforcing automatic session locking ensures users are re-authenticated after being idle, enhancing security and access control.

### Outcomes
- Reduced risk of unauthorized access from unattended sessions.
- Improved user accountability and session control.
- Compliance with best practices for secure configuration.

### Proof

- **Proxmox**:  
  It is not possible to configure session locking because the timeout is hardcoded to 2 hours. If the Proxmox web interface remains open, the session does not expire due to background activity.  
  [Source](https://forum.proxmox.com/threads/proxmox-gui-session-timeout.46583/#:~:text=there%20is%20no,VNC/SPICE%20connections)

- **TrueNAS SCALE**:  
  The default GUI session timeout is 300 seconds (5 minutes). After this period of inactivity, users are automatically logged out, enhancing session security.  
  [Source](https://www.truenas.com/docs/scale/scaletutorials/systemsettings/advanced/?utm_source=chatgpt.com#managing-access-websocket-sessions)

- **pfSense**:  
  The session timeout setting determines how long a user can remain logged into the web interface without activity. We configured this timeout to **15 minutes**, ensuring administrative sessions are not left open indefinitely and reducing the risk of session hijacking.  
  [Source](https://docs.netgate.com/pfsense/en/latest/usermanager/logout.html)  
  ![pfSense Timeout](PFsense.png)

- **Kubernetes Cluster (SSH sessions)**:  
  We configured SSH session timeouts on all Kubernetes cluster VMs to automatically disconnect users after 15 minutes of inactivity. This is implemented via the following settings in `/etc/ssh/sshd_config`:
  
  ```bash
  ClientAliveInterval 60
  ClientAliveCountMax 15
  ```
  ![image](sshd.png) 