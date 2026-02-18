$ErrorActionPreference = "SilentlyContinue"

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$outDir = Join-Path $root "output"
$ts = Get-Date -Format "yyyyMMdd_HHmmss"
$runDir = Join-Path $outDir "run_$ts"
New-Item -ItemType Directory -Force -Path $runDir | Out-Null

function Save($name, $content) {
  $path = Join-Path $runDir $name
  $content | Out-File $path
}

# Header
$os = (Get-CimInstance Win32_OperatingSystem).Caption
Save "SUMMARY.txt" @(
  "Windows Security Baseline Audit"
  "Date: $(Get-Date)"
  "Computer: $env:COMPUTERNAME"
  "User: $env:USERNAME"
  "OS: $os"
)

# System
Get-ComputerInfo | Out-File (Join-Path $runDir "system.txt")

# Defender
Get-MpComputerStatus | Out-File (Join-Path $runDir "defender_status.txt")
Get-MpPreference | Out-File (Join-Path $runDir "defender_prefs.txt")

# Firewall
Get-NetFirewallProfile | Format-List * | Out-File (Join-Path $runDir "firewall_profiles.txt")

# Ports
Get-NetTCPConnection -State Listen |
  Select-Object LocalAddress,LocalPort,OwningProcess |
  Sort-Object LocalPort |
  Out-File (Join-Path $runDir "listening_ports.txt")
Get-Process | Select-Object Id,ProcessName | Out-File (Join-Path $runDir "process_map.txt")

# Accounts
Get-LocalUser | Select-Object Name,Enabled,LastLogon |
  Out-File (Join-Path $runDir "local_users.txt")
Get-LocalGroupMember -Group "Administrators" |
  Out-File (Join-Path $runDir "local_admins.txt")

# Updates (last 30)
Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 30 |
  Out-File (Join-Path $runDir "hotfixes_last30.txt")

# BitLocker (if available)
Get-BitLockerVolume | Out-File (Join-Path $runDir "bitlocker.txt")

# Audit policies
auditpol /get /category:* | Out-File (Join-Path $runDir "audit_policies.txt")

# Services
Get-Service | Where-Object {$_.Status -eq "Running"} |
  Select-Object Name,DisplayName,StartType |
  Out-File (Join-Path $runDir "services_running.txt")

# -------- Simple posture score (heuristic) --------
$score = 0
$max = 100

$def = Get-MpComputerStatus
if ($def.AntivirusEnabled) { $score += 15 }
if ($def.RealTimeProtectionEnabled) { $score += 15 }
if ($def.AntispywareEnabled) { $score += 10 }

$fw = Get-NetFirewallProfile
if (($fw | Where-Object {$_.Enabled -eq "True"}).Count -ge 2) { $score += 15 } # at least 2 profiles on

$admins = (Get-LocalGroupMember -Group "Administrators").Count
if ($admins -le 3) { $score += 10 } elseif ($admins -le 5) { $score += 5 }

$bit = (Get-BitLockerVolume | Where-Object {$_.VolumeStatus -eq "FullyEncrypted"}).Count
if ($bit -ge 1) { $score += 10 }

$hotfix = (Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 1).InstalledOn
if ($hotfix) {
  $days = (New-TimeSpan -Start $hotfix -End (Get-Date)).Days
  if ($days -le 30) { $score += 15 } elseif ($days -le 60) { $score += 8 }
}

Save "SCORE.txt" @(
  "Security posture score (heuristic): $score / $max"
  "Notes:"
  "- Defender enabled + realtime protection"
  "- Firewall profiles enabled"
  "- BitLocker encrypted volumes (if supported)"
  "- Admin group size"
  "- Last hotfix recency"
)

"[+] Done. Output: $runDir" | Out-Host
