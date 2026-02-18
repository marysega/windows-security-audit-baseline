# Sample — Windows Security Baseline Audit

## Context
- Date: 2026-02-17
- Machine: WORKSTATION-01
- OS: Windows 10 Pro
- Scope: local baseline only (no exploitation)

## Executive summary
Security posture: Medium
Top 3 priorities:
1) Enable BitLocker on system volume
2) Review open ports and disable unused services
3) Remove two unused local admin accounts

## Findings (excerpt)
### Defender
Evidence: RealTimeProtection: True, AntivirusEnabled: True
Risk: Low
Recommendation: Keep cloud-delivered protection enabled

### Firewall
Evidence: Domain/Private enabled, Public disabled
Risk: Medium
Recommendation: Enable Public profile or restrict inbound rules

## SCORE
Security posture score (heuristic): 70 / 100

---
