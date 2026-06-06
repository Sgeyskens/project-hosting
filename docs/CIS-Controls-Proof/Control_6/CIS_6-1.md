# Control 6: Access Control management
## 6.1: Establish an Access granting process
### Description
We have implemented an access granting process that defines how and when users receive access to components of the hosting platform. This includes maintaining a log to record who was granted access, when the access was given and for what purpose. This applies to both system access and platform interfaces (e.g. monitoring dashboard, deployment tools).

### Purpose
The purpose is to ensure that access to the hosting platform is only given to authorized users. This prevents unauthorized access, limits potential damage, and supports accountability.

### Why it matters 
Without a clear access process, users might receive too many rights or people who should no longer have access might still be able to log in. Logging who has access, when it was granted and why, helps with troubleshooting and keeping the environment secure.

### Outcomes
- Transparent overview of who has access to the platform.
- Improved control and traceability, helping to detect misused or outdated access.
- Supports compliance and internal responsibility in team projects.
- Easier revocation, when someone no longer needs access.

### Proof

We log user logins on our centralized monitoring system (Grafana). We can see successfull and failed logins attemps, and when they happend.

**Successfull login attemps**
![dashboard](Succesfull.png)

**failed login attemps**

![dashboard](Failure.png)