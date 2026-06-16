# Virtualization Conflicts — Complete Software Fixes

## 1. Hyper-V Platform
- Enables GPU Paravirtualization (GPU-PV)
- Can cause Code 43 on host if Hyper-V reserves GPU resources
- **Fix:** `bcdedit /set hypervisorlaunchtype off` + reboot

## 2. Virtualization-Based Security (VBS)
- Runs Windows kernel in virtualized environment
- Blocks some NVIDIA driver components
- **Check is ON:** `msinfo32` → System Summary → "Virtualization-based security"
- **Fix:**
  1. `bcdedit /set hypervisorlaunchtype off`
  2. Registry: `HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\EnableVirtualizationBasedSecurity` = 0
  3. Group Policy: Turn off VBS

## 3. Core Isolation / Memory Integrity (HVCI)
- Blocks unsigned kernel drivers from loading
- Can block NVIDIA drivers if certificates are old
- **Fix:** Windows Security → Device Security → Core Isolation → Memory Integrity → OFF
- Registry: `HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity\Enabled` = 0

## 4. Credential Guard
- Uses VBS, can interfere with GPU if enabled
- Disable via Group Policy or registry

## 5. Device Guard
- Code Integrity policies can block NVIDIA drivers
- Check: `Get-CimInstance -ClassName Win32_DeviceGuard`
- Disable via Group Policy

## 6. Windows Sandbox
- Uses Hyper-V, counts as virtualization
- Even enabled (not running) can change GPU behavior
- **Fix:** Turn off in Windows Features

## 7. WSL2
- Uses Virtual Machine Platform
- GPU compute via GPU-PV
- Can conflict with host GPU driver
- **Fix:** `wsl --shutdown` and disable Virtual Machine Platform

## 8. GPU Paravirtualization (GPU-PV)
- Hyper-V feature for sharing GPU with VMs
- Can cause Code 43 on host GPU
- **Fix:** Disable Hyper-V and Virtual Machine Platform

## 9. Hyper-V Management Tools
- Even without Hyper-V platform, management tools can interfere
- **Fix:** Uninstall all Hyper-V features

## 10. Windows Hypervisor Platform (WHPX)
- Used by third-party virtualization (VMWare, VirtualBox)
- Can conflict with Hyper-V/NVIDIA interaction
- **Fix:** Disable in Windows Features

## 11. eGPU nvidia-error43-fixer Script
- GitHub tool: modifies registry to spoof hypervisor detection
- Specifically fixes Code 43 on eGPU when Hyper-V/VBS is enabled
- May apply to laptop dGPU if Hyper-V is running

## 12. Vulnerable Driver Blocklist
- Windows security blocks known vulnerable drivers
- Can incorrectly flag NVIDIA drivers
- Check: `C:\Windows\System32\CodeIntegrity\drvblocklist.bin`

## 13. Check All Virtualization Status
PowerShell:
```powershell
Get-ComputerInfo -Property "HyperV*"
Get-CimInstance -ClassName Win32_DeviceGuard
msinfo32 /report systeminfo.txt
```

## 14. Nuclear Option: Disable Virtualization in BIOS
- Disable Intel VT-x/AMD SVM in BIOS
- Disables ALL virtualization features
- Best for testing if ANY virtualization is causing GPU issues
- Trade-off: WSL2, Hyper-V, sandbox, Windows Defender features stop working

## 15. Tools to Help
- **DG_Readiness_Tool** — Microsoft tool to check/disable VBS/Device Guard
- **InControl** — block feature updates (prevents forced VBS changes)
