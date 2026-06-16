# ACPI & Firmware — Software-Level Fixes for GPU Issues

## 1. ACPI Power States for GPU
- D0 — Fully on, working
- D1/D2 — Optional intermediate low-power states
- D3hot — Main power on, clocks off, config accessible
- D3cold — Main power removed, full re-init needed on wake

## 2. Check GPU Current Power State
- `powercfg /devicequery all_devices` — list all devices
- Event Viewer: WHEA-Logger, Kernel-PnP events show D-state transitions
- GPU-Z: PerfCap Reason shows PWR if power-limited

## 3. Check GPU D3cold Support
- Device Manager → GPU → Properties → Details → "Power data"
- If "D3cold" is supported, GPU can enter deep sleep
- Disable via registry: `EnableRuntimePowerManagement = 0`

## 4. Force D0 (Full Power)
- NVIDIA Control Panel: Power Management → Prefer Maximum Performance
- Registry: `DisableDynamicPstate = 1`
- Registry: `EnableRuntimePowerManagement = 0`

## 5. ACPI _DSM (Device Specific Method) for Optimus
- NVIDIA-specific UUIDs control Optimus switching
- _DSM methods embedded in DSDT/SSDT tables
- Windows calls _DSM to switch between iGPU and dGPU
- Can be disrupted by BIOS update version

## 6. Dump ACPI Tables
1. Admin PowerShell: `Get-WmiObject -Namespace root\wmi -Class MSAcpiTable`
2. Save as .bin, decompile with `iasl -d table.bin`
3. Look for: `_PS0`, `_PS3`, `_ON`, `_OFF`, `_DSM` related to PEG0/PEGP/GPU

## 7. ACPI Table Override (Advanced)
- Windows can load modified ACPI tables from registry
- Not recommended unless you know what you're doing
- Tools: RWEverything, ACPIVIEW

## 8. Windows ACPI Driver
- `acpi.sys` — handles ACPI method calls
- If ACPI methods fail, GPU may not power on
- Check: `sc query acpi` (should be running)
- Update: Intel Chipset INF driver (restores ACPI integration)

## 9. UEFI Runtime Services
- UEFI Runtime Services can affect GPU state across reboots
- Fast Startup uses UEFI Runtime to save/restore device state
- Disable Fast Startup to bypass: `powercfg /h off`

## 10. EFI GOP (Graphics Output Protocol)
- GPU vBIOS provides GOP driver for UEFI boot
- CSM mode uses legacy VBIOS INT 10h instead
- Try CSM disabled (UEFI only) if GPU is not initializing

## 11. Reset ACPI Power State for GPU
Method 1: Disable/Enable in Device Manager
Method 2: `devcon restart "PCI\VEN_10DE*"`
Method 3: Remove device and scan for hardware changes

## 12. EC (Embedded Controller) Reset
1. Power off, unplug AC, remove battery (if possible)
2. Hold power button 30 seconds
3. Reconnect power, boot
Resets EC power management state without BIOS changes

## 13. BIOS CMOS Reset
1. Open laptop, remove CMOS battery (CR2032)
2. Wait 5 minutes
3. Reinstall, boot into BIOS → Load Optimized Defaults
Resets all ACPI and power management tables in firmware

## 14. PCIe Native Power Management
- Windows can manage PCIe power (Native) or rely on ACPI (_OSC)
- Check: `powercfg /energy` report shows ACPI vs Native control
- If ACPI power management is causing issues, BIOS may have override

## 15. WHEA Errors for GPU
- Event ID 47: PCIe error (corrected)
- Event ID 1: Machine Check Exception
- Filter: `Get-WinEvent -LogName System | Where-Object { $_.Id -eq 47 }`
- WHEA errors during GPU init → hardware power issue likely
