# BIOS/UEFI Software Interaction — Every Fix

## 1. UEFI GOP Driver
- GPU vBIOS provides UEFI GOP (Graphics Output Protocol) driver
- Required for UEFI boot without CSM
- If GOP driver is corrupted → no display, Code 43
- **Check:** BIOS → Boot Mode → UEFI (CSM disabled)
- **Fix:** Update vBIOS via system BIOS update

## 2. Secure Boot Impact
- Verifies all kernel-mode driver signatures at boot
- NVIDIA WHQL drivers are signed and pass Secure Boot
- Beta/unsigned drivers will fail with Code 52
- **Troubleshoot:** Disable Secure Boot → install NVIDIA driver → re-enable

## 3. TPM 2.0
- Required for Windows 11
- Does NOT directly affect GPU
- BitLocker recovery key needed after hardware changes (BIOS update, GPU replacement)

## 4. Resizable BAR / Above 4G Decoding
- Allows CPU to access full GPU VRAM
- Can cause instability on some laptop implementations
- **Toggle:** BIOS → Above 4G Decoding → Enable/Disable
- **Fix:** Try disabling if Code 43 occurs on driver load

## 5. CSM (Compatibility Support Module)
- Legacy BIOS mode for GPU
- Some NVIDIA GPUs require CSM disabled (UEFI only)
- **Toggle:** CSM → Enable/Disable
- **Check:** GPU works in UEFI mode but may fail in CSM mode

## 6. BCDEdit GPU Settings
```cmd
bcdedit /set {current} pciexpress forcedisable   # Disable PCIe ASPM at boot
bcdedit /set {current} useplatformclock no       # Use HPET instead of platform clock
bcdedit /set {current} msilo    no              # MSI lock-off
bcdedit /set {current} debug    off             # Disable debug
```

## 7. PCIe Link Speed
- BIOS → PCIe Gen → Auto/Gen3/Gen4
- RTX 4050 supports Gen4 x8
- Try Gen3 to rule out Gen4 link training issues
- **Fix:** Force Gen3 if Code 43 appears

## 8. GPU Mode Selection (Optimus/Hybrid)
- BIOS → GPU Mode → MS-Hybrid / Discrete / Optimus
- Discrete only: Uses RTX 4050 exclusively (better for testing)
- Hybrid/Optimus: Shares with iGPU
- **Fix:** Try Discrete mode to bypass Optimus issues

## 9. Boot Graphics
- UEFI boots using GPU GOP driver
- If boot logo appears → GOP driver is working
- No boot logo → vBIOS/GOP issue

## 10. UEFI Firmware Settings from Windows
Check current settings:
```powershell
Get-WmiObject -Namespace root\wmi -Class MSAcpiTable
[System.Environment]::FirmwareType   # UEFI or Legacy
```

## 11. BIOS Update Procedure
1. Check current: `wmic bios get smbiosbiosversion`
2. Gigabyte G5 MF current: FB12
3. Download from Gigabyte support
4. Q-Flash in BIOS (from FAT32 USB)
5. Never power off during update

## 12. BIOS Reset to Default
1. Enter BIOS (F2/Del on boot)
2. Load Optimized Defaults (F6 or similar)
3. Save and Exit
4. This resets all GPU-related ACPI settings

## 13. GPU vBIOS Embedded in System BIOS
- On soldered laptop GPUs, vBIOS is part of system BIOS
- Updating system BIOS also updates GPU vBIOS
- Cannot flash laptop vBIOS independently

## 14. EC (Embedded Controller) Firmware
- Controls power delivery to GPU
- Some Gigabyte models have EC firmware updates
- Flashing EC can fix power sequencing issues

## 15. UEFI Variables for GPU
- Check with: `Get-SecureBootUEFI` (PowerShell)
- Secure Boot variables stored in NVRAM
- Clearing Secure Boot keys may help with driver signing issues
