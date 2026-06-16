<#
  Safe, logged NVIDIA 591.74 clean install for RTX 4050 (Gigabyte G5 MF)
  - Creates a restore point first (best-effort)
  - Silent CLEAN install, -noreboot (we reboot deliberately)
  - Logs everything; never kills the installer
#>
$ErrorActionPreference = 'Continue'
$base = "$env:USERPROFILE\Desktop\RTX4050_GPU_Analysis"
$log  = "$base\logs\install_591_74.log"
function L($m){ $line="[{0}] {1}" -f (Get-Date -Format 'HH:mm:ss'), $m; Add-Content -Path $log -Value $line; Write-Host $line }

"=== NVIDIA 591.74 SAFE INSTALL ===" | Set-Content $log
L "Admin check..."
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
L "IsAdmin=$isAdmin"
if(-not $isAdmin){ L "NOT ADMIN - aborting"; exit 2 }

# Power check
Add-Type -AssemblyName System.Windows.Forms
$ps=[System.Windows.Forms.SystemInformation]::PowerStatus
L ("Power=" + $ps.PowerLineStatus + " Battery=" + [math]::Round($ps.BatteryLifePercent*100) + "%")
if($ps.PowerLineStatus -ne 'Online'){ L "NOT ON AC - aborting for safety"; exit 3 }

# Restore point (best-effort)
L "Enabling System Protection on C: (best-effort)..."
try { Enable-ComputerRestore -Drive "C:\" -ErrorAction Stop; L "System Protection enabled" } catch { L "Enable-ComputerRestore: $($_.Exception.Message)" }
try { Set-Service VSS -StartupType Manual -ErrorAction SilentlyContinue; Start-Service VSS -ErrorAction SilentlyContinue; L "VSS started" } catch { L "VSS: $($_.Exception.Message)" }
try {
  # bypass 24h frequency limit
  New-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore" -Name "SystemRestorePointCreationFrequency" -Value 0 -PropertyType DWord -Force -ErrorAction SilentlyContinue | Out-Null
  Checkpoint-Computer -Description "BEFORE_NV_591.74" -RestorePointType "MODIFY_SETTINGS" -ErrorAction Stop
  L "Restore point 'BEFORE_NV_591.74' created"
} catch { L "Checkpoint-Computer failed: $($_.Exception.Message)" }

# Locate installer
$exe = "$base\tools\591.74-notebook-win10-win11-64bit-international-dch-whql.exe"
if(-not (Test-Path $exe)){ L "Installer missing: $exe"; exit 4 }
L ("Installer OK, sizeMB=" + [math]::Round((Get-Item $exe).Length/1MB,1))

# Run silent CLEAN install, no reboot, WAIT (never kill)
L "Starting silent clean install (-s -clean -noreboot). This can take 5-15 min. DO NOT interrupt."
$args = @('-s','-clean','-noreboot')
$p = Start-Process -FilePath $exe -ArgumentList $args -PassThru -Wait
L ("Installer exit code = " + $p.ExitCode)

Start-Sleep -Seconds 5
$g = Get-PnpDevice -Class Display | Where-Object FriendlyName -like '*NVIDIA*'
L ("GPU after install (pre-reboot): " + $g.Status + " / " + $g.Problem)
$drv = (Get-PnpDeviceProperty -InstanceId $g.InstanceId -KeyName 'DEVPKEY_Device_DriverVersion' -ErrorAction SilentlyContinue).Data
L ("Driver version now: " + $drv)
L "DONE. A reboot is recommended to finalize."
