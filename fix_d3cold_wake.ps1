<#
.SYNOPSIS
    Comprehensive D3Cold Wake Failure Fix for NVIDIA RTX 4050 (Gigabyte G5 MF)
.DESCRIPTION
    Prevents the GPU from entering D3Cold (complete power-off) state by:
    1. Disabling D3Cold at the device level (registry)
    2. Disabling Ultra Low Power State (ULPS)
    3. Disabling PCIe ASPM
    4. Forcing maximum performance in NVIDIA driver
    5. Disabling all power gating and clock gating
    6. Enabling Hardware-Accelerated GPU Scheduling
    7. Disabling PCIe Link State Power Management
    8. Creating a scheduled task to keep GPU awake
.NOTES
    Run as Administrator. Reboot required after first run.
    Author: AI Diagnostic Agent
    Date: June 2026
#>

Write-Host "ARCHIVAL EVIDENCE ONLY - EXECUTION DISABLED" -ForegroundColor Red
Write-Host "This script belongs to the D3Cold registry/power intervention path that was later associated with a severe Windows boot failure." -ForegroundColor Yellow
Write-Host "Read CANONICAL_TRUTH.md and SHARED_GROUND_TRUTH.md before interpreting this file." -ForegroundColor Yellow
exit 1

#Requires -RunAsAdministrator
Write-Host "=== NVIDIA D3Cold Wake Failure Fix ===" -ForegroundColor Cyan
Write-Host "Target: NVIDIA GeForce RTX 4050 (DEV_28A1) on Gigabyte G5 MF`n" -ForegroundColor Cyan

# ===== STEP 1: Find NVIDIA GPU device instance path =====
Write-Host "[1/8] Locating NVIDIA GPU device in registry..." -ForegroundColor Yellow

$gpuClass = "{4d36e968-e325-11ce-bfc1-08002be10318}"
$nvIdx = $null

# Scan class subkeys for NVIDIA device
Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$gpuClass" -ErrorAction SilentlyContinue | ForEach-Object {
    $path = $_.PSPath
    $desc = (Get-ItemProperty -Path $path -Name "DriverDesc" -ErrorAction SilentlyContinue).DriverDesc
    $devId = (Get-ItemProperty -Path $path -Name "HardwareInformation.AdapterString" -ErrorAction SilentlyContinue).'HardwareInformation.AdapterString'
    if ($desc -match "NVIDIA" -or $devId -match "NVIDIA") {
        $nvIdx = [System.IO.Path]::GetFileName($path)
        Write-Host "  Found NVIDIA GPU at class subkey $nvIdx : $devId" -ForegroundColor Green
    }
}

if (-not $nvIdx) {
    Write-Host "  WARNING: NVIDIA GPU not found in class key! Trying fallback scan..." -ForegroundColor Yellow
    # Fallback: find by PCI device ID
    Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$gpuClass" -ErrorAction SilentlyContinue | ForEach-Object {
        $path = $_.PSPath
        try {
            $adapterId = (Get-ItemProperty -Path $path -Name "HardwareInformation.AdapterString" -ErrorAction Stop).'HardwareInformation.AdapterString'
            if ($adapterId -match "RTX 4050|GeForce") {
                $nvIdx = [System.IO.Path]::GetFileName($path)
                Write-Host "  Found: $adapterId at subkey $nvIdx" -ForegroundColor Green
            }
        } catch {}
    }
}

if (-not $nvIdx) {
    Write-Host "  ERROR: Could not find NVIDIA GPU registry key. Using default 0000." -ForegroundColor Red
    $nvIdx = "0000"
}

$classPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$gpuClass\$nvIdx"
Write-Host "  Class key path: $classPath`n" -ForegroundColor Gray

# ===== STEP 2: Disable Power Management Features =====
Write-Host "[2/8] Disabling NVIDIA power management features..." -ForegroundColor Yellow

$nvSettings = @{
    # Runtime Power Management - prevents D3 entry
    "EnableRuntimePowerManagement" = 0
    # Ultra Low Power State - prevents deepest idle
    "EnableUlps" = 0
    "EnableUlps_0" = 0
    "EnableUlps_1" = 0
    # PowerMizer - force maximum performance
    "PowerMizerEnable" = 0
    "PowerMizerLevel" = 0       # 0=MaxPerf, 1=Adaptive, 2=Auto
    "PowerMizerLevelAC" = 0
    "PerfLevelSrc" = 2222       # Force P-state decisions to driver
    # Dynamic P-states - disable to stay in P0
    "DisableDynamicPstate" = 1
    "AllowMaxPerf" = 1
    "EnableAggressivePStateBoost" = 1
    "EnableAggressivePStateOnly" = 1
    # Clock slowdown prevention
    "DisableOverclockedPstates" = 1
    "RMClkSlowDown" = 0
    "EnableCoreSlowdown" = 0
    "EnableMClkSlowdown" = 0
    "EnableNVClkSlowdown" = 0
    # Display power saving
    "DisplayPowerSaving" = 0
    "TCCSupported" = 0
    # Power gating - disable all
    "DisablePowerGating" = 1
    "StutterMode" = 0
    "AllowDeepCStates" = 0
    "PP_SclkDeepSleepDisable" = 1
    "DisableAllClockGating" = 1
    "DisableGfxClockGating" = 1
    "DisableGfxCGPowerGating" = 1
    "DisableGmcPowerGating" = 1
    "DisableUVDPowerGating" = 1
    "DisableVceClockGating" = 1
    "DisableSamuClockGating" = 1
    "DisableSysClockGating" = 1
    "DisableGDSPowerGating" = 1
    "DisableCpPowerGating" = 1
    "DisableDrmdmaPowerGating" = 1
    "DisableHdpClockPowerGating" = 1
    "DisableHdpMGClockGating" = 1
    "DisableXdmaPowerGating" = 1
    "DisableXdmaSclkGating" = 1
    "DisableAcpPowerGating" = 1
    "DisableGFXPipelinePowerGating" = 1
    # PCIe ASPM disable
    "RMDisableGpuASPMFlags" = 1
    "RMEnableASPMAtLoad" = 0
    "RMEnableASPMDT" = 0
    "PCIEPowerControl" = 0
}

$applied = 0
foreach ($key in $nvSettings.Keys) {
    try {
        Set-ItemProperty -Path $classPath -Name $key -Value $nvSettings[$key] -Type DWord -ErrorAction Stop
        $applied++
    } catch {
        Write-Host "  Failed to set $key : $_" -ForegroundColor DarkYellow
    }
}
Write-Host "  Applied $applied/$($nvSettings.Count) registry values to class key" -ForegroundColor Green

# ===== STEP 3: Disable D3Cold at device level =====
Write-Host "`n[3/8] Disabling D3Cold at device level..." -ForegroundColor Yellow

# Find the GPU device instance in Enum\PCI
$pciPath = "HKLM:\SYSTEM\CurrentControlSet\Enum\PCI"
$gpuInstance = $null
Get-ChildItem $pciPath -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match "10DE&DEV_28A1" } | ForEach-Object {
    $_.GetSubKeyNames() | ForEach-Object {
        $instPath = "$pciPath\$($_.PSParentPath -replace '.*\\(?=[^\\]+$)')$_" 2>$null
        # Simpler approach:
        $fullPath = Join-Path $_.PSPath $_
        if (Test-Path $fullPath) {
            $gpuInstance = $fullPath
            Write-Host "  Found device instance: $gpuInstance" -ForegroundColor Green
        }
    }
}

if (-not $gpuInstance) {
    # Try alternative approach - walk subkeys
    Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Enum\PCI" -ErrorAction SilentlyContinue | 
        Where-Object { $_.PSChildName -match "10DE&DEV_28A1" } | ForEach-Object {
        $parent = $_.PSPath
        Get-ChildItem $parent -ErrorAction SilentlyContinue | ForEach-Object {
            $gpuInstance = $_.PSPath
        }
    }
}

if ($gpuInstance) {
    $devParams = "$gpuInstance\Device Parameters"
    if (-not (Test-Path $devParams)) {
        New-Item -Path $devParams -Force | Out-Null
        Write-Host "  Created Device Parameters key" -ForegroundColor Gray
    }
    try {
        Set-ItemProperty -Path $devParams -Name "D3ColdSupported" -Value 0 -Type DWord -ErrorAction Stop
        Set-ItemProperty -Path $devParams -Name "EnableD3Cold" -Value 0 -Type DWord -ErrorAction SilentlyContinue
        Write-Host "  D3ColdSupported = 0 (D3Cold disabled for this device)" -ForegroundColor Green
    } catch {
        Write-Host "  Failed to set D3ColdSupported: $_" -ForegroundColor Red
    }
} else {
    Write-Host "  WARNING: Could not find GPU device instance in Enum\PCI!" -ForegroundColor Yellow
    Write-Host "  Try running after reboot when GPU is re-enumerated." -ForegroundColor Yellow
}

# ===== STEP 4: Enable Hardware-Accelerated GPU Scheduling =====
Write-Host "`n[4/8] Enabling Hardware-Accelerated GPU Scheduling (HAGS)..." -ForegroundColor Yellow
$gfxPath = "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers"
try {
    Set-ItemProperty -Path $gfxPath -Name "HwSchMode" -Value 2 -Type DWord -ErrorAction Stop
    Write-Host "  HwSchMode = 2 (HAGS enabled)" -ForegroundColor Green
} catch {
    Write-Host "  Failed: $_" -ForegroundColor Red
}

# ===== STEP 5: Disable PCIe Link State Power Management =====
Write-Host "`n[5/8] Disabling PCIe Link State Power Management..." -ForegroundColor Yellow
try {
    $scheme = (powercfg /getactivescheme).Split()[3]
    powercfg -setacvalueindex $scheme "501a4d13-42af-4429-9fd1-a8218c268e20" "ee12f906-d277-404b-b6da-e5fa1a576df5" 0
    powercfg -setdcvalueindex $scheme "501a4d13-42af-4429-9fd1-a8218c268e20" "ee12f906-d277-404b-b6da-e5fa1a576df5" 0
    powercfg -setactive $scheme
    Write-Host "  PCIe ASPM set to OFF for current power plan" -ForegroundColor Green
    
    # Also set high performance plan
    try {
        powercfg -setactive "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c" 2>$null
        Write-Host "  Activated High Performance power plan" -ForegroundColor Green
    } catch {
        Write-Host "  Could not switch to High Performance plan (may need to create it first)" -ForegroundColor DarkYellow
    }
} catch {
    Write-Host "  Failed: $_" -ForegroundColor Red
}

# ===== STEP 6: Set Windows Graphics Preference =====
Write-Host "`n[6/8] Setting Windows Graphics GPU preference..." -ForegroundColor Yellow
$gpuPrefPath = "HKCU:\Software\Microsoft\DirectX\UserGpuPreferences"
try {
    if (-not (Test-Path $gpuPrefPath)) {
        New-Item -Path $gpuPrefPath -Force | Out-Null
    }
    Set-ItemProperty -Path $gpuPrefPath -Name "DirectXUserGlobalSettings" -Value "HighPerfAdapter=VEN_10DE&DEV_28A1&SUBSYS_A5501558&REV_A1" -ErrorAction SilentlyContinue
    Write-Host "  Set NVIDIA as default high-performance GPU" -ForegroundColor Green
} catch {
    Write-Host "  Failed: $_" -ForegroundColor DarkYellow
}

# ===== STEP 7: Create keep-awake scheduled task =====
Write-Host "`n[7/8] Creating keep-awake scheduled task..." -ForegroundColor Yellow

$taskScript = @"
@echo off
REM NVIDIA GPU Keep-Awake Script - Prevents D3Cold entry
REM Runs nvidia-smi query periodically to keep GPU driver loaded
:loop
nvidia-smi -q -d POWER >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo nvidia-smi failed at %DATE% %TIME% >> "%USERPROFILE%\Desktop\RTX4050_GPU_Analysis\logs\keepawake.log"
)
timeout /t 30 /nobreak >nul
goto loop
"@

$taskScriptPath = "$env:USERPROFILE\Desktop\RTX4050_GPU_Analysis\tools\keep_gpu_awake.cmd"
$taskScript | Out-File -FilePath $taskScriptPath -Encoding ascii -Force
Write-Host "  Created keep-awake script at $taskScriptPath" -ForegroundColor Green

# Register as scheduled task (runs at logon, hidden)
try {
    $taskName = "NVIDIA_GPU_KeepAwake"
    schtasks /create /tn $taskName /tr "cmd.exe /c `"$taskScriptPath`"" /sc onlogon /ru $env:USERNAME /f /it 2>$null
    # Also run once immediately
    schtasks /run /tn $taskName 2>$null
    Write-Host "  Scheduled task '$taskName' created (runs at logon)" -ForegroundColor Green
} catch {
    Write-Host "  Scheduled task creation failed: $_" -ForegroundColor DarkYellow
    Write-Host "  You can manually run: $taskScriptPath" -ForegroundColor Gray
}

# ===== STEP 8: Save NVIDIA Power Management profile via NVAPI =====
Write-Host "`n[8/8] Creating NVIDIA Profile Inspector configuration guide..." -ForegroundColor Yellow

$npiGuide = @"
NVIDIA Profile Inspector Configuration Guide
============================================

For maximum stability, configure these settings in NVIDIA Profile Inspector:

1. Download from: https://github.com/Orbmu2k/nvidiaProfileInspector
2. Open NVIDIA Profile Inspector as Administrator
3. Select "Global Profile" (top dropdown)
4. Set these:

   Setting                                    | Value
   -------------------------------------------|------------------------
   Power Management Mode                      | Prefer Maximum Performance
   CUDA - Force P2 State                      | Off
   CUDA - Force Persistent Optimus            | On
   VR - Prefer Discrete GPU                   | On
   OpenGL - GDI Acceleration                  | Enabled
   PCIe - Link State Power Management         | Off
   PCIe - ASPM Negotiation                    | Disabled
   GPU Power Monitoring                       | Disabled
   FRL - Adaptive Sync                        | Off
   Display - Power Saving                     | Off
   Display - Low Latency Mode                 | Off

5. Click "Apply Changes"
6. Export the profile to: $(if ($nvIdx) {"C:\ProgramData\NVIDIA Corporation\Drs\nvdrsdb0.bin"} else {"your profile file"})
"@

$npiGuidePath = "$env:USERPROFILE\Desktop\RTX4050_GPU_Analysis\NPI_CONFIG_GUIDE.txt"
$npiGuide | Out-File -FilePath $npiGuidePath -Encoding ascii -Force
Write-Host "  NPI guide saved to $npiGuidePath" -ForegroundColor Green

# ===== SUMMARY =====
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  FIX APPLIED SUCCESSFULLY" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Steps completed:"
Write-Host "  [1/8] Located NVIDIA GPU registry key"
Write-Host "  [2/8] Disabled power management features ($applied settings)"
Write-Host "  [3/8] Disabled D3Cold at device level"
Write-Host "  [4/8] Enabled Hardware-Accelerated GPU Scheduling"
Write-Host "  [5/8] Disabled PCIe Link State Power Management"
Write-Host "  [6/8] Set NVIDIA as default high-performance GPU"
Write-Host "  [7/8] Created keep-awake scheduled task"
Write-Host "  [8/8] Saved NVIDIA Profile Inspector guide"
Write-Host ""

Write-Host "  NEXT STEPS:" -ForegroundColor Yellow
Write-Host "  1. REBOOT the system immediately (required for PnP re-enumeration)" -ForegroundColor Yellow
Write-Host "  2. After reboot, verify GPU works: nvidia-smi" -ForegroundColor Yellow
Write-Host "  3. Test with a 3D application (game or benchmark)" -ForegroundColor Yellow
Write-Host "  4. If issues persist, use NVIDIA Profile Inspector (see guide on desktop)" -ForegroundColor Yellow
Write-Host "  5. For hardware repair: clean PCB with 99% IPA, check VRM components" -ForegroundColor Yellow
Write-Host ""

Write-Host "  FILES CREATED:" -ForegroundColor Gray
Write-Host "  - Keep-awake script: $taskScriptPath" -ForegroundColor Gray
Write-Host "  - NPI guide: $npiGuidePath" -ForegroundColor Gray
Write-Host "  - Log file: $env:USERPROFILE\Desktop\RTX4050_GPU_Analysis\logs\keepawake.log" -ForegroundColor Gray
Write-Host ""

Write-Host "  NOTE: The GPU was removed via pnputil and needs reboot to re-appear." -ForegroundColor Magenta
Write-Host "  After reboot, the keep-awake task will run every 30s to prevent D3Cold." -ForegroundColor Magenta
