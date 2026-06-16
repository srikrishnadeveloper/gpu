# Registry Deep Dive — Every GPU-Related Registry Fix

## 1. GPU Device Class Registry
`HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0000`

Key values for NVIDIA:
- `UpperFilters` = `nvlddmkm` (must be exactly this)
- `LowerFilters` = (should NOT exist for NVIDIA)
- `DriverVersion` — current driver version string
- `InfPath` — path to driver INF
- `HardwareID` — PCI vendor/device/sub系统 ID

## 2. TDR Registry Keys (ALL)
`HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers`

| Value | Type | Default | Description |
|-------|------|---------|-------------|
| `TdrLevel` | DWORD | 3 | 0=off, 1=log, 2=msgbox, 3=recover |
| `TdrDelay` | DWORD | 2 | seconds before TDR (increase to 8-10 for stability) |
| `TdrDdiDelay` | DWORD | 5 | seconds for driver to respond |
| `TdrDebugMode` | DWORD | 2 | 0=break, 1=debug, 2=recover |
| `TdrLimitCount` | DWORD | 5 | TDRs before bugcheck |
| `TdrLimitTime` | DWORD | 60 | window in seconds for TDR count |
| `DisableTimeOut` | DWORD | 0 | 1=disable TDR entirely |

## 3. HAGS (Hardware Accelerated GPU Scheduling)
`HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\HwSchMode`
- 0 = Off
- 1 = On
- 2 = Auto

## 4. Runtime Power Management
`HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Power`
- `EnableRuntimePowerManagement` = 0 (disable runtime D3)
- `DefaultD3TransitionLatency` = 1 (prevent D3 entry)
- `DefaultMemoryBudget` = 0

## 5. NVIDIA-Specific Registry
`HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm\Parameters`
- Various undocumented performance/power flags
- `RmStreamMemOps` — streaming memory operations

`HKLM\SYSTEM\CurrentControlSet\Services\nvpciflt\Parameters`
- `DisableGpuASPM` = 1 (disable ASPM for GPU)
- `AspmDefault` — ASPM policy override

## 6. PCIe Power Management
`HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\`
- PCIe ASPM GUID: `ee12f906-d277-404b-b6da-e5fa1a576df5`
- Link State Power: `abfc05f4-093a-48d0-9e63-4c3b1e4a54c3`

## 7. Power Plan Override
`powercfg /setacvalueindex SCHEME_CURRENT SUB_PROCESSOR IDLEDISABLE 1`

## 8. WDDM Feature Forcing
DirectX SDK debug layer registry keys under `HKLM\SOFTWARE\Microsoft\Direct3D`

## 9. Driver Store Cleanup
`pnputil /delete-driver` with specific published name
`DISM /Online /Get-Drivers` to list

## 10. Fast Startup Disable
`powercfg /h off` (disables hibernation + fast startup)

## 11. Block Windows Update Driver Replacement
`HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate`
- `ExcludeWUDriversInQualityUpdate` = 1

`HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\DriverSearching`
- `SearchOrderConfig` = 0

## 12. Core Isolation / HVCI Disable
`HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity`
- `Enabled` = 0

## 13. VBS / Hyper-V Disable (Registry)
`HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard`
- `EnableVirtualizationBasedSecurity` = 0

## 14. Windows Insider Program Leave
Delete `HKLM\SOFTWARE\Microsoft\WindowsSelfHost`

## 15. NVIDIA Control Panel Settings
`HKCU\Software\NVIDIA Corporation\Global\NvCplApi\Policies`
- `PowerManagementMode` = 2 (Prefer Maximum Performance)

## 16. Device Problem Code Reset
Delete device node in `HKLM\SYSTEM\CurrentControlSet\Enum\PCI\VEN_10DE...` and rescan (triggers fresh enumeration)
