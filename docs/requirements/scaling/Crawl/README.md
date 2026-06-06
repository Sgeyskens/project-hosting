# Crawl Level: Basic Scalability Considerations
## Verify that a single customer can create multiple hosted applications manually.
The customers can create multiple PHP-Laravel applications.
### Proof
![image](2025-05-28_19.54.55_dashboard.banaantje.be_d7992c10c1b4.png)
![image](2025-05-28_20-00.png)


## Ensure that multiple customers can sign up and create at least one hosted application.
FTP user created on TrueNAS system. SFTP (SSH) inherits these user permissions.
### Proof
![image](2025-05-28_20.05.44_192.168.1.20_b06134e0a5e9.png)
![image](vinceusershow.png)
![image](ftpvince.png)
![image](2025-05-28_22.18.48_dashboard.banaantje.be_ee213b361ebc.png)

## Implement basic resource allocation (e.g., CPU, RAM, storage) to support applications.
~~In pod-deployment.yaml~~. Is not implemented anymore, in the current latest version :(

## Document system limitations regarding the number of applications and users.
At present time, our POC has no system limitations on number of applications or users in any way, shape or form at all.

Users may create an unlimited amount of applications at present time.

## Manually monitor system performance under a small load.
Stresstest via Apache Benchmarking (AB) tool and monitoring in Grafana. These checks work. 

Additionally, this was demonstrated in the live demo presentation as well.

![image](smallload.png)