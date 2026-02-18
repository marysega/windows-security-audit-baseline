# Windows Security Baseline Audit â€” Generated Report

## Context
\\\
Windows Security Baseline Audit
Date: 2026-02-17
Computer: TEST-MACHINE
User: testuser
OS: Windows 10 Pro
\\\

## Posture score
\\\
Security posture score (heuristic): 72 / 100
Notes:
- Defender enabled + realtime protection
- Firewall profiles enabled
- BitLocker encrypted volumes (if supported)
\\\

## Key findings (quick)
### 1) Defender status
Evidence excerpt:
\\\
AntivirusEnabled : True
RealTimeProtectionEnabled : True
AntispywareEnabled : True

\\\
Recommendation: Ensure Real-time protection and cloud-delivered protection are enabled.

### 2) Firewall profiles
Evidence excerpt:
\\\
Name : Domain
Enabled : True
Name : Private
Enabled : True
Name : Public
Enabled : False

\\\
Recommendation: Keep firewall enabled for all profiles and review inbound rules.

### 3) Local administrators
Evidence:
\\\
Administrator
AdminUser1
AdminUser2
\\\
Recommendation: Apply least privilege and remove unused admin accounts.

### 4) Listening ports (exposure)
Evidence excerpt:
\\\
LocalAddress LocalPort OwningProcess
0.0.0.0 80 1234
0.0.0.0 443 1234
127.0.0.1 5432 2345

\\\
Recommendation: Close/disable unnecessary services and restrict exposure.

### 5) BitLocker
Evidence:
\\\
Volume C: FullyEncrypted: True

\\\
Recommendation: Enable BitLocker if supported (data-at-rest protection).

## Patch snapshot
\\\
KB5000000 - InstalledOn: 2026-02-01
KB5000001 - InstalledOn: 2026-01-15

\\\

## Limitations
- Baseline audit only (no exploitation).
- Some checks require admin rights.
