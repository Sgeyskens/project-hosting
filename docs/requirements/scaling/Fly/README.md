# Fly Level: Fully Automated & Self-Adaptive Scaling
## Implement full multi-tenancy with resource isolation per customer
- Not only are all customers isolated by being in a separate **namespace**,
- All applications are isolated from each other by using isolated pods (containers)

### Proof
- Customers in separate namespaces (NS)
- Apps in separate (isolated) pods.
This is default kubernetes behaviour. Please refer to the screenshot proof below:

![image](ftpvince.png)

![image](2025-05-28_22.18.48_dashboard.banaantje.be_ee213b361ebc.png)
![image](2025-05-28_22.33.51_dashboard.banaantje.be_43293232a986.png)

## Enable predictive scaling using AI-driven analytics.
Not implemented.

## Implement self-healing infrastructure to detect and recover from failures automatically
Kubernetes handles this by default. When a pod is having an issue, it will automatically restart said container(s). It detects and recovers from the error.
### Proof
This is kubernetes default behavior. Please refer to [this](https://stackoverflow.com/questions/66650558/is-there-a-way-to-automatically-restart-a-pod-deployment-if-a-container-is-unhea) site for more information.

## Conduct chaos engineering tests to assess system resilience under extreme conditions
Not implemented. We tested rigorously with a stress-test manually. We did not perform chaos engineering to turn off random components in the system.

## Implement automated rollback and failover mechanisms
Kubernetes handles this by default. When a pod is having an issue, it will automatically restart said container(s). It detects and recovers from the error.
We did not implement rollback (as in versions); Although it can rollback the pod to the start position!
### Proof
This is kubernetes default behavior. Please refer to [this](https://stackoverflow.com/questions/66650558/is-there-a-way-to-automatically-restart-a-pod-deployment-if-a-container-is-unhea) site for more information.

## Ensure cost-efficient scaling by optimizing infrastructure usage dynamically
Tried but failed. Not enough time.
