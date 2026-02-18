# Windows Security Audit Baseline (Local, Safe)

## Goal
A safe, local cybersecurity project demonstrating:
- Windows security posture inventory (Defender, firewall, updates, accounts, ports, BitLocker)
- automation with PowerShell
- a clear report deliverable (generated Markdown)

## Run (PowerShell)
```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\audit\audit.ps1
.\audit\generate_report.ps1
```

Outputs

Raw outputs: audit/output/run_YYYYMMDD_HHMMSS/

Generated report: report/generated_report.md

Key file: audit/output/.../SCORE.txt

Notes

This project is strictly local and educational. No scanning or attacks on third-party systems.
