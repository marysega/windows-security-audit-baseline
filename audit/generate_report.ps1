param(
  [Parameter(Mandatory=$false)]
  [string]$RunDir = ""
)

$ErrorActionPreference = "SilentlyContinue"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path

if ($RunDir -eq "") {
  # pick latest run folder
  $runs = Get-ChildItem (Join-Path $root "output") -Directory | Sort-Object Name -Descending
  if ($runs.Count -eq 0) { Write-Host "No runs found. Run audit.ps1 first."; exit 1 }
  $RunDir = $runs[0].FullName
}

$reportDir = Join-Path (Split-Path -Parent $root) "report"
New-Item -ItemType Directory -Force -Path $reportDir | Out-Null
$out = Join-Path $reportDir "generated_report.md"

function ReadFile($name) {
  $p = Join-Path $RunDir $name
  if (Test-Path $p) { return Get-Content $p -Raw } else { return "" }
}

$summary = ReadFile "SUMMARY.txt"
$score = ReadFile "SCORE.txt"
$fw = ReadFile "firewall_profiles.txt"
$ports = ReadFile "listening_ports.txt"
$admins = ReadFile "local_admins.txt"
$defender = ReadFile "defender_status.txt"
$bitlocker = ReadFile "bitlocker.txt"
$hotfix = ReadFile "hotfixes_last30.txt"

@"
# Windows Security Baseline Audit — Generated Report

## Context
\`\`\`
$summary
\`\`\`

## Posture score
\`\`\`
$score
\`\`\`

## Key findings (quick)
### 1) Defender status
Evidence excerpt:
\`\`\`
$($defender.Split("`n") | Select-Object -First 25 | Out-String)
\`\`\`
Recommendation: Ensure Real-time protection and cloud-delivered protection are enabled.

### 2) Firewall profiles
Evidence excerpt:
\`\`\`
$($fw.Split("`n") | Select-Object -First 40 | Out-String)
\`\`\`
Recommendation: Keep firewall enabled for all profiles and review inbound rules.

### 3) Local administrators
Evidence:
\`\`\`
$admins
\`\`\`
Recommendation: Apply least privilege and remove unused admin accounts.

### 4) Listening ports (exposure)
Evidence excerpt:
\`\`\`
$($ports.Split("`n") | Select-Object -First 40 | Out-String)
\`\`\`
Recommendation: Close/disable unnecessary services and restrict exposure.

### 5) BitLocker
Evidence:
\`\`\`
$($bitlocker.Split("`n") | Select-Object -First 30 | Out-String)
\`\`\`
Recommendation: Enable BitLocker if supported (data-at-rest protection).

## Patch snapshot
\`\`\`
$($hotfix.Split("`n") | Select-Object -First 30 | Out-String)
\`\`\`

## Limitations
- Baseline audit only (no exploitation).
- Some checks require admin rights.
"@ | Out-File $out -Encoding utf8

Write-Host "[+] Generated report:" $out
