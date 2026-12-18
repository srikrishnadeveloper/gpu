<#
.SYNOPSIS
    Post-reboot NVIDIA GPU registry fix (run after GPU is re-enumerated)
.NOTES
    Run as Administrator after reboot.
    This applies the GPU-specific registry values that couldn't be set
    while the GPU was removed from PnP.
#>

Write-Host "ARCHIVAL EVIDENCE ONLY - EXECUTION DISABLED" -ForegroundColor Red
Write-Host "This script belongs to the same superseded registry intervention path and must not be used as repair advice." -ForegroundColor Yellow
Write-Host "Read CANONICAL_TRUTH.md and SHARED_GROUND_TRUTH.md before interpreting this file." -ForegroundColor Yellow
exit 1

#Requires -RunAsAdministrator
Write-Host "=== Post-Reboot NVIDIA GPU Registry Fix ===" -ForegroundColor Cyan
Write-Host ""

# Wait for GPU to be enumerated (up to 30 seconds)
Write-Host "Waiting for NVIDIA GPU to be enumerated..." -ForegroundColor Yellow
$gpuFound = $false
for ($i = 0; $i -lt 30; $i++) {
    $desc = (Get-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0000" -Name "DriverDesc" -ErrorAction SilentlyContinue).DriverDesc
    if ($desc -match "NVIDIA") {
        $gpuFound = $true
        break
    }
    $desc = (Get-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0001" -Name "DriverDesc" -ErrorAction SilentlyContinue).DriverDesc
    if ($desc -match "NVIDIA") {
        $gpuFound = $true
        break
    }
    Start-Sleep -Seconds 1
}

if (-not $gpuFound) {
    Write-Host "GPU not found after 30s. It may need manual restart." -ForegroundColor Red
    exit 1
}

Write-Host "Found NVIDIA GPU. Applying registry fixes..." -ForegroundColor Green

# Determine correct subkey (scan all for NVIDIA)
$gpuClass = "{4d36e968-e325-11ce-bfc1-08002be10318}"
$nvIdx = $null
Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$gpuClass" -ErrorAction SilentlyContinue | ForEach-Object {
    $path = $_.PSPath
    $desc = (Get-ItemProperty -Path $path -Name "DriverDesc" -ErrorAction SilentlyContinue).DriverDesc
    if ($desc -match "NVIDIA") {
        $nvIdx = [System.IO.Path]::GetFileName($path)
    }
}

if (-not $nvIdx) {
    Write-Host "Could not find NVIDIA subkey. Aborting." -ForegroundColor Red
    exit 1
}

$cp = "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$gpuClass\$nvIdx"
Write-Host "Using subkey: $cp" -ForegroundColor Gray

$settings = @{
    "EnableRuntimePowerManagement" = 0
    "EnableUlps" = 0
    "PowerMizerEnable" = 0
    "PowerMizerLevel" = 0
    "PowerMizerLevelAC" = 0
    "PerfLevelSrc" = 2222
    "DisableDynamicPstate" = 1
    "AllowMaxPerf" = 1
    "EnableAggressivePStateBoost" = 1
    "DisablePowerGating" = 1
    "AllowDeepCStates" = 0
    "StutterMode" = 0
    "PP_SclkDeepSleepDisable" = 1
    "RMDisableGpuASPMFlags" = 1
    "RMEnableASPMAtLoad" = 0
    "PCIEPowerControl" = 0
    "TCCSupported" = 0
    "DisplayPowerSaving" = 0
    "RmPerfRatedTdpLimit" = 0
}

$count = 0
foreach ($k in $settings.Keys) {
    try {
        Set-ItemProperty -Path $cp -Name $k -Value $settings[$k] -Type DWord -ErrorAction Stop
        $count++
    } catch {
        Write-Host "  Failed: $k = $($settings[$k])" -ForegroundColor DarkYellow
    }
}

Write-Host "Applied $count/$($settings.Count) registry values" -ForegroundColor Green

# Also set PCIe ASPM to OFF (double-check)
try {
    $scheme = (powercfg /getactivescheme).Split()[3]
    powercfg -setacvalueindex $scheme "501a4d13-42af-4429-9fd1-a8218c268e20" "ee12f906-d277-404b-b6da-e5fa1a576df5" 0
    powercfg -setactive $scheme
    Write-Host "PCIe ASPM confirmed OFF" -ForegroundColor Green
} catch {}

Write-Host "`nDone! GPU registry fixes applied." -ForegroundColor Cyan
Write-Host "Test with: nvidia-smi" -ForegroundColor Cyan
Write-Host "The keep-awake task should already be running." -ForegroundColor Cyan
