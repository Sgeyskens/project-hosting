# 11.1: Establish and maintain a Data Recovery process
## Purpose
To establish a systematic approach for data recovery to ensure critical data can be restored after loss.

## Scope
Applies to all data stored within the organization’s information systems, except data deemed non-critical.

## Procedure Steps

### 1. Identify Critical Data
- Conduct an inventory of data assets.
- Classify data as critical, important, or non-essential.
- Data from individual client's application is not critical. Customers with SLA are exempt.

### 2. Backup Schedule
- **Critical Data**: Daily backups
- **Important Data**: Weekly backups
- **Non-Essential Data**: Monthly backups

### 3. Ensure the backups are reliable
- Reliable backup software and storage solutions must be used. At this moment, VCO3 uses a TrueNAS backup NAS in a remote site. It does periodic backups.
- Ensure backups are stored securely (off-site).

### 4. Test Data Recovery
- Regular recovery tests must be conduct at least quarterly.
- The results must be reported to the correct people and documented carefully.

### 5. Review and Update
- Review the current recovery process annually.
- Update this procedure based on changes in technology or other related fields.
