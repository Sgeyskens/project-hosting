# Run Level: Dynamic Scaling & Performance Optimization
## Deploy a load balancer to distribute traffic dynamically.
As mentioned in Walk-level, we make use of Traefik which is an ingress/loadbalancer/reverse-proxy application. It is capable of loadbalancing like any other fully-fledged load balancer. In fact, it will loadbalance the scaled applications automatically.

## Use containerization (e.g., Docker) and orchestration tools (e.g., Kubernetes) for scalability.
We make use of isolated containers running inside of pods, managed by Kubernetes. 
### Proof
![image](kubernetesproof.png)

## Implement database scaling strategies (e.g., read replicas, partitioning).
Not implemented. Database scaling is not easy and doesn't happen in blink of an eye.

## Automate performance monitoring with alerting systems (e.g., Prometheus, Grafana).
We have a fully-fledged centralized logging and monitoring system, but we do not have an alerting system. The notifications, alerts and other monitoring events do appear on the dashboard screen though. A procedure to mandatory monitor the dashboard could be implemented.

## Conduct performance testing to ensure smooth scaling under increased loads.
We manually performed stress-tests on the infrastructure (specifically HTTP floods) by using the Apache Benchmarking tool. 
We tested it up to 40MB/s of traffic so far, which is about 320mbps of pure HTTP traffic.
The system did not bend an inch. The cluster's total CPU usage went up by only by about 4% (coming from 39.7%, going to 43.8%), while the traefik pod went up 4x (4 cores)
Traefik turned out to be a powerful ingress router.


### Proof
It turned out that only the loadbalancer had a significant increase in CPU-usage. The actual PHP-app remained more or less the same. 
It had only a slight increase in CPU-usage. Please kindly refer to the exhibit below.

![image](largeload.png)

![image](cpulargeload.png)
![image](largeloadstatistics.png)
