<#
  Safe, logged NVIDIA 591.74 clean install for RTX 4050 (Gigabyte G5 MF)
  - Windows-only manual troubleshooting helper, not a universal repair
  - Creates a restore point first (best-effort)
  - Verifies the NVIDIA installer Authenticode signature before execution
  - Treats undocumented installer exit codes as failure
  - Silent CLEAN install, -noreboot (we reboot deliberately)
  - Logs evidence; never kills the installer and never claims the GPU is fixed before post-reboot validation
#>
$ErrorActionPreference = 'Continue'

if ($env:OS -ne 'Windows_NT') {
    Write-Host 'This helper is Windows-only and would mutate Windows driver/restore state. Refusing to run here.'
    exit 1
}

$base = Join-Path $env:USERPROFILE 'Desktop\RTX4050_GPU_Analysis'
$logDir = Join-Path $base 'logs'
try {
    New-Item -ItemType Directory -Path $logDir -Force -ErrorAction Stop | Out-Null
} catch {
    Write-Host "Cannot create log directory $logDir : $($_.Exception.Message)"
    exit 5
}

$log = Join-Path $logDir 'install_591_74.log'
try {
    "=== NVIDIA 591.74 SAFE INSTALL ===" | Set-Content -Path $log -ErrorAction Stop
} catch {
    Write-Host "Cannot initialize log file $log : $($_.Exception.Message)"
    exit 6
}

function L($m) {
    $line = '[{0}] {1}' -f (Get-Date -Format 'HH:mm:ss'), $m
    Add-Content -Path $log -Value $line
    Write-Host $line
}

L 'Admin check...'
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
L "IsAdmin=$isAdmin"
if (-not $isAdmin) { L 'NOT ADMIN - aborting'; exit 2 }

# Power check
Add-Type -AssemblyName System.Windows.Forms
$ps = [System.Windows.Forms.SystemInformation]::PowerStatus
L ('Power=' + $ps.PowerLineStatus + ' Battery=' + [math]::Round($ps.BatteryLifePercent * 100) + '%')
if ($ps.PowerLineStatus -ne 'Online') { L 'NOT ON AC - aborting for safety'; exit 3 }

# Locate and authenticate the installer before any restore-point/system mutation.
$exe = Join-Path $base 'tools\591.74-notebook-win10-win11-64bit-international-dch-whql.exe'
if (-not (Test-Path -LiteralPath $exe -PathType Leaf)) { L "Installer missing: $exe"; exit 4 }
L ('Installer OK, sizeMB=' + [math]::Round((Get-Item -LiteralPath $exe).Length / 1MB, 1))

try {
    $installerHash = (Get-FileHash -LiteralPath $exe -Algorithm SHA256 -ErrorAction Stop).Hash
    L "Installer SHA256=$installerHash"
} catch {
    L "Cannot hash installer: $($_.Exception.Message)"
    exit 7
}

try {
    $signature = Get-AuthenticodeSignature -FilePath $exe -ErrorAction Stop
} catch {
    L "Cannot inspect installer signature: $($_.Exception.Message)"
    exit 8
}

$signerSubject = ''
if ($signature.SignerCertificate) { $signerSubject = $signature.SignerCertificate.Subject }
L "Authenticode status=$($signature.Status); signer=$signerSubject"
if ($signature.Status -ne 'Valid') {
    L 'INSTALLER SIGNATURE IS NOT VALID - aborting before execution'
    exit 9
}
if ($signerSubject -notmatch 'NVIDIA Corporation') {
    L 'INSTALLER IS NOT SIGNED BY NVIDIA CORPORATION - aborting before execution'
    exit 10
}

# Restore point (best-effort). Preserve and restore any pre-existing creation-frequency value.
L 'Enabling System Protection on C: (best-effort)...'
try { Enable-ComputerRestore -Drive 'C:\' -ErrorAction Stop; L 'System Protection enabled' } catch { L "Enable-ComputerRestore: $($_.Exception.Message)" }
try { Set-Service VSS -StartupType Manual -ErrorAction SilentlyContinue; Start-Service VSS -ErrorAction SilentlyContinue; L 'VSS started' } catch { L "VSS: $($_.Exception.Message)" }

$restoreKey = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore'
$frequencyValueExisted = $false
$oldFrequencyValue = $null
try {
    $existingFrequency = Get-ItemProperty -Path $restoreKey -Name 'SystemRestorePointCreationFrequency' -ErrorAction Stop
    $oldFrequencyValue = $existingFrequency.SystemRestorePointCreationFrequency
    $frequencyValueExisted = $true
} catch {}

try {
    New-ItemProperty -Path $restoreKey -Name 'SystemRestorePointCreationFrequency' -Value 0 -PropertyType DWord -Force -ErrorAction SilentlyContinue | Out-Null
    Checkpoint-Computer -Description 'BEFORE_NV_591.74' -RestorePointType 'MODIFY_SETTINGS' -ErrorAction Stop
    L "Restore point 'BEFORE_NV_591.74' created"
} catch {
    L "Checkpoint-Computer failed: $($_.Exception.Message)"
} finally {
    if ($frequencyValueExisted) {
        New-ItemProperty -Path $restoreKey -Name 'SystemRestorePointCreationFrequency' -Value $oldFrequencyValue -PropertyType DWord -Force -ErrorAction SilentlyContinue | Out-Null
    } else {
        Remove-ItemProperty -Path $restoreKey -Name 'SystemRestorePointCreationFrequency' -ErrorAction SilentlyContinue
    }
}

# Run silent CLEAN install, no reboot, WAIT (never kill). NVIDIA documents 0 as success,
# 1 as success requiring reboot, and all other values as failure.
L 'Starting silent clean install (-s -clean -noreboot). This can take 5-15 min. DO NOT interrupt.'
$installArgs = @('-s', '-clean', '-noreboot')
$p = Start-Process -FilePath $exe -ArgumentList $installArgs -PassThru -Wait
L ('Installer exit code = ' + $p.ExitCode)
if (@(0, 1) -notcontains $p.ExitCode) {
    L 'INSTALL FAILED according to NVIDIA installer exit-code contract - aborting'
    exit 11
}
if ($p.ExitCode -eq 1) {
    L 'Installer succeeded and explicitly requires reboot'
}

Start-Sleep -Seconds 5
$nvidiaDevices = @(Get-PnpDevice -Class Display -ErrorAction SilentlyContinue | Where-Object { $_.FriendlyName -like '*NVIDIA*' })
if ($nvidiaDevices.Count -eq 0) {
    L 'NO NVIDIA DISPLAY DEVICE FOUND AFTER INSTALL - treating post-install evidence as failed'
    exit 12
}

$gpu = $nvidiaDevices[0]
L ('GPU after install (pre-reboot): ' + $gpu.Status + ' / ' + $gpu.Problem)
$driverProperty = Get-PnpDeviceProperty -InstanceId $gpu.InstanceId -KeyName 'DEVPKEY_Device_DriverVersion' -ErrorAction SilentlyContinue
$drv = $null
if ($driverProperty) { $drv = $driverProperty.Data }
if ([string]::IsNullOrWhiteSpace([string]$drv)) {
    L 'Driver version unavailable before reboot; this is transitional evidence, not proof of failure or success'
} else {
    L ('Driver version now: ' + $drv)
}
if ($gpu.Status -ne 'OK') {
    L 'GPU is not healthy yet; reboot and post-reboot validation are still required'
}

L 'INSTALLER COMPLETED. Reboot now, then validate with Device Manager/nvidia-smi before treating the GPU as repaired.'
exit 0
