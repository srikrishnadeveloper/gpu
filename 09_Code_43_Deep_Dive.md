# NVIDIA Code 43 on Laptop GPUs — The Exhaustive Reference

## Table of Contents

1. [What Is Code 43?](#1-what-is-code-43)
2. [Complete List of Every Possible Cause](#2-complete-list-of-every-possible-cause)
3. [Every Documented Fix](#3-every-documented-fix)
4. [Code 43 Sub-Codes and the Problem Status Property](#4-code-43-sub-codes-and-the-problem-status-property)
5. [Windows Device Error Codes Complete Reference](#5-windows-device-error-codes-complete-reference)
6. [How to Read Windows Device Status to Narrow Down the Problem](#6-how-to-read-windows-device-status-to-narrow-down-the-problem)
7. [Specific Fixes That Worked on Gigabyte Laptops](#7-specific-fixes-that-worked-on-gigabyte-laptops)
8. [Code 43 on RTX 4050 Specifically](#8-code-43-on-rtx-4050-specifically)
9. [Differences Between Code 43 on Desktop vs Laptop GPUs](#9-differences-between-code-43-on-desktop-vs-laptop-gpus)
10. [Diagnostic Tools Reference](#10-diagnostic-tools-reference)
11. [NVIDIA XID Errors vs Code 43](#11-nvidia-xid-errors-vs-code-43)

---

## 1. What Is Code 43?

Code 43 is a Windows **Device Manager error code** (CM_PROB_FAILED_POST_START) with the message:

> **"Windows has stopped this device because it has reported problems. (Code 43)"**

At the driver level, Code 43 is triggered when:

- A driver in the device stack calls `IoInvalidateDeviceState`, which triggers an `IRP_MN_QUERY_PNP_DEVICE_STATE` IRP
- The device stack responds with `PNP_DEVICE_FAILED`
- Windows marks the device as halted and surfaces the error in Device Manager

This is **not a specific GPU fault code**. It is a generic catch-all that means "the driver told Windows the device failed." The root cause can be anything from a corrupted driver to a dead GPU chip.

---

## 2. Complete List of Every Possible Cause

### 2.1 Driver-Related Causes

| Cause | Detail |
|-------|--------|
| **Corrupted driver installation** | Partial or failed NVIDIA driver install leaves registry in inconsistent state |
| **Wrong driver type** | Installing a desktop driver on a laptop (Notebook vs Desktop driver mismatch) |
| **Windows Update overriding driver** | WU pushes a generic or older driver on top of the correct NVIDIA driver |
| **Driver conflict with Windows version** | New Windows 11 24H2/25H2 builds may break older NVIDIA driver versions |
| **DCH vs Standard driver mismatch** | Windows expects DCH driver but Standard is installed, or vice versa |
| **nvlddmkm.sys failure** | The core NVIDIA display driver miniport fails to initialize; often causes BSOD + Code 43 on reboot |
| **Driver file corruption** | Antivirus, disk errors, or power loss corrupts driver binaries |
| **GeForce Experience interference** | GFE auto-optimization or overlay can conflict with driver load |
| **Hyper-V / virtualization detection** | NVIDIA consumer drivers refuse to load if hypervisor is detected (pre-driver 465). KVM/QEMU passthrough requires the `hidden` flag |
| **Core Isolation / Memory Integrity** | Windows security feature can block NVIDIA driver from loading on some systems |

### 2.2 Windows & OS Causes

| Cause | Detail |
|-------|--------|
| **Windows Update broke the driver** | Cumulative update or feature update replaces/conflicts with NVIDIA driver |
| **Registry corruption** | Corrupted keys under `HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm` or device instance registry |
| **System File Corruption** | `sfc /scannow` or DISM finds corrupt Windows components affecting PnP subsystem |
| **Group Policy restriction** | Device installation restrictions block GPU driver load |
| **Power management conflicts** | Windows power policy puts GPU into D3cold state and cannot resume |
| **Fast Startup bug** | Hybrid shutdown leaves GPU in inconsistent state across reboots |
| **BIOS/Windows ACPI mismatch** | Faulty ACPI tables cause GPU power method to fail |

### 2.3 BIOS / Firmware Causes

| Cause | Detail |
|-------|--------|
| **BIOS update introduced regression** | New BIOS version changes GPU power sequencing or PCIe initialization (e.g., Acer ANV15-51 V1.52 broke RTX 4050) |
| **CSM / Legacy vs UEFI mismatch** | Switching boot modes can change how GPU is enumerated |
| **Above 4G Decoding / Resizable BAR** | Incorrect settings can cause GPU initialization failures |
| **Secure Boot state** | Some NVIDIA driver versions check Secure Boot state |
| **MUX switch / GPU mode setting** | BIOS setting for "Discrete GPU only" vs "Hybrid" vs "UMA only" |
| **VBIOS corruption** | The GPU's own firmware (Video BIOS) is corrupted or incompatible with system BIOS |
| **EC (Embedded Controller) firmware bug** | EC firmware handles GPU power sequencing on laptops; a bugged EC can fail to power the dGPU |

### 2.4 Hardware Causes

| Cause | Detail |
|-------|--------|
| **GPU chip failure (dead GPU)** | Physical death of the GPU die — common in laptops from thermal stress |
| **VRAM failure** | Faulty memory modules cause driver to fail initialization |
| **Soldered GPU BGA fracture** | Thermal cycling cracks solder balls under the GPU package (especially common on thin gaming laptops) |
| **Voltage regulator (VRM) failure** | MOSFETs or controller chips that power the GPU fail |
| **GPU power rail short** | Short circuit on one of the GPU power phases |
| **Cracked or lifted GPU pad** | Physical damage from drops or pressure |
| **PCIe lane / motherboard trace damage** | Physical break in PCIe connection between CPU and GPU |
| **Insufficient power delivery** | Weak battery + insufficient charger wattage (common with third-party chargers) |
| **Overheating damage** | Repeated thermal throttling and high temperatures degrade GPU over time |
| **Liquid damage** | Corrosion on GPU or motherboard circuitry |
| **GPU not fully seated (MXM modules)** | Rare in modern laptops, but some use MXM GPU modules that can become unseated |
| **Faulty HDMI/DP port controller** | If Code 43 is accompanied by no external display output, the port routing IC may be damaged |

### 2.5 Software Conflict Causes

| Cause | Detail |
|-------|--------|
| **Third-party antivirus/firewall** | Some security software hooks into driver load paths and blocks nvlddmkm.sys |
| **MSI Afterburner / GPU tweaking tools** | Corrupt overclock profile or unstable undervolt applied at boot |
| **Razer Cortex / game boosters** | Can interfere with GPU driver initialization |
| **OEM utility software conflict** | Acer Care Center, ASUS Armoury Crate, Dell SupportAssist, Gigabyte Control Center can conflict |
| **Virtual machine software** | VMware, VirtualBox, Hyper-V enable virtualization extensions that confuse NVIDIA driver |
| **Remote desktop software** | TeamViewer, AnyDesk, Parsec can hold GPU device handles |
| **Older display driver leftovers** | AMD or Intel iGPU driver remnants can conflict during PnP enumeration |

---

## 3. Every Documented Fix

### 3.1 Software / Driver Fixes (Try First)

#### Fix 1: Full Reboot (Not Shutdown)
- `shutdown /r /t 0` or Start > Restart (not Shut down)
- Bypasses Windows Fast Startup which can preserve bad GPU state

#### Fix 2: DDU Clean Driver Install (Most Common Fix)
1. Download latest NVIDIA driver and DDU (Display Driver Uninstaller)
2. Boot into Safe Mode
3. Run DDU, select "GPU" > "NVIDIA", click "Clean and Restart"
4. On reboot, install NVIDIA driver in **offline mode** (disable WiFi/Ethernet)
5. Choose "Custom (Advanced)" > check "Perform a Clean Installation"
6. Check "Install only the graphics driver" (skip GeForce Experience, HD Audio, PhysX)

#### Fix 3: Install OEM Laptop Driver Instead of Generic NVIDIA Driver
- Many laptops require the **OEM-customized** driver from the laptop manufacturer's site, not the generic one from nvidia.com
- Example: Acer Nitro ANV15-51 requires Acer's OEM NVIDIA package, not NVIDIA's generic Game Ready driver
- The OEM driver has custom INF entries and power management tables

#### Fix 4: Roll Back Driver
- Device Manager > GPU > Properties > Driver > Roll Back Driver
- Works if the problem started after a driver update

#### Fix 5: Disable Windows Automatic Driver Updates
- `System Properties > Hardware > Device Installation Settings > No`
- `gpedit.msc` > Computer Configuration > Administrative Templates > System > Device Installation > "Prevent installation of devices not described by other policy settings"
- Registry: `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\DriverSearching\SearchOrderConfig` = 0
- This prevents Windows Update from replacing your working NVIDIA driver

#### Fix 6: Disable Core Isolation / Memory Integrity
- Windows Security > Device Security > Core Isolation > Memory Integrity > Off
- Reboot

#### Fix 7: Disable Hyper-V and Virtualization-Based Security
```
bcdedit /set hypervisorlaunchtype off
bcdedit /set vsmlaunchtype off
```
- Also: Windows Features > Turn off Hyper-V, Windows Hypervisor Platform, Virtual Machine Platform
- Reboot

#### Fix 8: Use NVIDIA Driver in "Studio Driver" Instead of "Game Ready"
- Studio drivers are more conservatively tested and may work when Game Ready drivers show Code 43

#### Fix 9: Driver Rollback to an Older Known-Working Version
- Sometimes the newest driver breaks, go back 2-3 versions
- For older GPUs (GTX 900-series and earlier), try driver 399.24 or 388.13

#### Fix 10: Install Only the Driver (No GeForce Experience)
- In the NVIDIA installer, choose Custom > check only "Graphics Driver"
- GeForce Experience has been known to cause Code 43 on some laptops

#### Fix 11: Disable Device and Re-Enable
- Device Manager > Right-click GPU > Disable device
- Device Manager > Right-click GPU > Enable device

#### Fix 12: Scan for Hardware Changes
- Device Manager > Action > Scan for hardware changes
- Can force Windows to re-enumerate the GPU

#### Fix 13: Remove Hidden Devices
- Set environment variable `DEVMGR_SHOW_NONPRESENT_DEVICES=1`
- Restart Device Manager
- View > Show hidden devices
- Remove all grayed-out/unused GPU entries
- Reboot

#### Fix 14: SFC and DISM
```
sfc /scannow
DISM /Online /Cleanup-Image /RestoreHealth
```

#### Fix 15: Clean Windows Install
- Nuclear option for software causes — fresh Windows eliminates all driver conflicts

### 3.2 Registry Fixes

#### Fix 16: Remove UpperFilters/LowerFilters
- `HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}`
- Delete any `UpperFilters` or `LowerFilters` values (backup first)
- Reboot

#### Fix 17: Clear GPU Driver Registry Keys
- Delete `HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm`
- Delete `HKLM\SYSTEM\CurrentControlSet\Services\nvsvc`
- Reinstall drivers from scratch

#### Fix 18: Error 43 Fixer Script (eGPU.io community)
- Community script developed for eGPU users that patches registry values to hide hypervisor detection
- Available at https://egpu.io/forums/expresscard-mpcie-m-2-adapters/script-nvidia-error43-fixer/
- Applies specific registry patches to spoof KVM/hypervisor detection

#### Fix 19: Fix PCIe Power Management Registry
```
HKLM\System\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0000
"EnableUlps"=dword:00000000
```
- ULPS (Ultra Low Power State) can cause wake failures on some laptops

### 3.3 Firmware / BIOS Fixes

#### Fix 20: Reset BIOS to Defaults
- Enter BIOS (F2/Del), press F9 to load defaults, F10 to save/exit
- Clears stuck hardware flags

#### Fix 21: BIOS Rollback
- If Code 43 started after a BIOS update, flash the previous BIOS version
- Use manufacturer's BIOS flash utility

#### Fix 22: Toggle GPU Mode in BIOS
- Switch from "Hybrid" to "Discrete GPU Only" or vice versa
- Some Gigabyte/Acer/ASUS laptops have this under Advanced settings

#### Fix 23: Toggle Secure Boot / CSM
- Disable Secure Boot
- Switch CSM from UEFI to Legacy or vice versa
- Test each combination

#### Fix 24: Toggle Above 4G Decoding / Resizable BAR
- On Gigabyte laptops, try enabling/disabling "Above 4G Decoding"
- Try disabling "Resizable BAR Support"

### 3.4 Hardware-Level Fixes

#### Fix 25: EC Reset / Flea Power Drain
1. Shut down completely
2. Disconnect AC adapter and all peripherals
3. Remove battery (if removable)
4. Hold power button for 30-60 seconds (some say 2.5 minutes)
5. Reconnect battery and AC adapter
6. Power on
- This drains all residual capacitor charge and resets the EC

#### Fix 26: EC Reset via Underside Pinhole
- Some laptops (Acer, ASUS, Gigabyte) have a small pinhole on the bottom
- Insert a paperclip and hold for 10-15 seconds
- This forces the Embedded Controller to reset

#### Fix 27: Reseat GPU (Desktop/MXM Laptops Only)
- For MXM laptop GPUs: remove the heatsink, unseat and reseat the MXM module
- For soldered GPUs: not possible

#### Fix 28: Reflow GPU (Last Resort / Repair Shop)
- Professional BGA reballing or reflow
- Not recommended as DIY — usually temporary fix
- Cost: $100-$300 at repair shop

#### Fix 29: VBIOS Reflash
- Use NVFlash to reflash the GPU's VBIOS
- Requires identifying correct VBIOS for exact laptop model
- Risk: can brick the GPU if wrong VBIOS is used
- Can often recover a GPU that shows all zeros in GPU-Z

#### Fix 30: Heatsink Re-paste and Thermal Pad Replacement
- Overheating can cause Code 43 as a thermal protection mechanism
- Replace thermal paste between GPU die and heatsink
- Replace thermal pads on VRAM/VRMs

#### Fix 31: Check and Replace Charger / Battery
- Test with original OEM charger at rated wattage
- Weak battery + low-wattage charger = insufficient power for dGPU
- Some laptops will disable dGPU if power delivery is below threshold

#### Fix 32: Disable dGPU in BIOS / Device Manager and Use Only iGPU
- If Code 43 dGPU is not fixable, switch to iGPU permanently
- BIOS: set graphics to UMA only
- Device Manager: disable the dGPU

#### Fix 33: RMA / Warranty Repair
- If the laptop is under warranty, file a claim
- Acer, Gigabyte, ASUS, Dell, Lenovo all have warranty processes for GPU failures

#### Fix 34: Physical GPU Disable (If no other option)
- For laptops where the dGPU causes system instability:
  - Device Manager > Disable
  - If BSOD loops, some users physically remove GPU power inductors (extreme — only for e-waste salvage)

---

## 4. Code 43 Sub-Codes and the Problem Status Property

Despite what many sources claim, **there are no official "sub-codes" for Code 43**. However, there are two related diagnostic avenues:

### 4.1 DEVPKEY_Device_ProblemStatus

When Code 43 is shown, the **ProblemStatus** property contains the NTSTATUS code returned by the failing driver. You can read it with:

**PowerShell:**
```powershell
Get-PnpDeviceProperty -KeyName "DEVPKEY_Device_ProblemStatus" -InstanceId "PCI\VEN_10DE..."
```

**Or using devcon:**
```
devcon status @PCI\VEN_10DE*
devcon resources @PCI\VEN_10DE*
```

**Common ProblemStatus values for NVIDIA Code 43:**

| ProblemStatus (hex) | NTSTATUS Name | Meaning |
|---------------------|---------------|---------|
| `0x00000000` | STATUS_SUCCESS | No specific error — usually means hardware-level failure where the device didn't even respond to the start IRP |
| `0xC0000001` | STATUS_UNSUCCESSFUL | Generic failure from the driver — often compatibility or resource issue |
| `0xC000000D` | STATUS_INVALID_PARAMETER | Driver received unexpected parameters |
| `0xC000009A` | STATUS_INSUFFICIENT_RESOURCES | GPU could not allocate enough resources (VRAM, MMIO space) |
| `0xC00000BB` | STATUS_NOT_SUPPORTED | The device reported it doesn't support the requested function |
| `0xC0000005` | STATUS_ACCESS_VIOLATION | Driver tried to access invalid memory — often VRAM corruption |
| `0xC00000E5` | STATUS_DEPENDENCY_NOT_FOUND | A dependent device or driver is missing |
| `0xC00000C0` | STATUS_DEVICE_POWER_FAILURE | GPU failed to power on (common on laptops with VRM failure) |
| `0x0000009C` | STATUS_DEVICE_BUSY | Device is stuck in a previous state |
| `0xC0000135` | STATUS_DLL_NOT_FOUND | Required DLL missing — often nvlddmkm.sys or nvwgf2umx.dll |
| `0xC0000221` | STATUS_IMAGE_CHECKSUM_MISMATCH | Driver file is corrupted |
| `0xC0000139` | STATUS_ENTRYPOINT_NOT_FOUND | Driver version mismatch with system |

### 4.2 How to Read ProblemStatus on Windows

**Step-by-step:**

1. Open Device Manager
2. Right-click the NVIDIA GPU > Properties > Details tab
3. In the "Property" dropdown, select "Problem status"
4. The value displayed is a hex NTSTATUS code

Alternatively, PowerShell:
```powershell
$gpu = Get-PnpDevice | Where-Object {$_.FriendlyName -like "*NVIDIA*" -and $_.Status -ne "OK"}
$gpu | Get-PnpDeviceProperty -KeyName "DEVPKEY_Device_ProblemStatus"
```

### 4.3 Related Configuration Status Codes

These appear in the **Status** field of `Get-PnpDevice`:

| Status Value | Meaning |
|-------------|---------|
| OK | Device is working properly |
| ERROR | Device is in error state (shows a code) |
| UNKNOWN | Device status unknown |
| DETECTED | Windows detected the device but couldn't start it |
| NOT_IN_TRANSLATION | Resource translation failed |
| DEGRADED | Device works but in a reduced capacity |

---

## 5. Windows Device Error Codes Complete Reference

This is the complete table of **CM_PROB_*** error codes in Windows. GPUs most commonly show codes 10, 12, 14, 31, 43, and 45.

| Code | CM_PROB Constant | Device Manager Message | Common Cause (GPU) |
|------|------------------|----------------------|--------------------|
| **1** | CM_PROB_NOT_CONFIGURED | This device is not configured correctly. (Code 1) | No driver installed |
| **3** | CM_PROB_OUT_OF_MEMORY | The driver for this device might be corrupted, or your system may be running low on memory or other resources. (Code 3) | System RAM or VRAM exhaustion |
| **9** | CM_PROB_INVALID_DATA | Windows cannot identify this hardware. (Code 9) | Corrupted hardware ID in registry |
| **10** | CM_PROB_FAILED_START | This device cannot start. (Code 10) | Driver failed IRP_MN_START_DEVICE — often precedes Code 43 |
| **12** | CM_PROB_NORMAL_CONFLICT | This device cannot find enough free resources that it can use. (Code 12) | Resource conflict (IRQ, memory range) |
| **14** | CM_PROB_NOT_VERIFIED_DRIVER | This device cannot work properly until you restart your computer. (Code 14) | Pending restart needed |
| **16** | CM_PROB_REINSTALL | Windows cannot identify all the resources this device uses. (Code 16) | Partial device detection |
| **18** | CM_PROB_HARDWARE | Reinstall the drivers for this device. (Code 18) | Driver corruption |
| **19** | CM_PROB_REGISTRY | Your registry might be bad. (Code 19) | Corrupted registry entries for device |
| **21** | CM_PROB_WILL_BE_REMOVED | Windows is removing this device. (Code 21) | Device scheduled for removal |
| **22** | CM_PROB_DISABLED | This device is disabled. (Code 22) | Device disabled in BIOS or Device Manager |
| **24** | CM_PROB_DEVICE_NOT_THERE | This device is not present, is not working properly, or does not have all its drivers installed. (Code 24) | Device disappeared from bus |
| **28** | CM_PROB_FAILED_INSTALL | The drivers for this device are not installed. (Code 28) | No compatible driver found |
| **29** | CM_PROB_HARDWARE_DISABLED | This device is disabled because the firmware of the device did not give it the required resources. (Code 29) | BIOS/UEFI disabled the device |
| **31** | CM_PROB_FAILED_ADD | This device is not working properly because Windows cannot load the drivers required for this device. (Code 31) | Driver failed to load (common after failed update) |
| **32** | CM_PROB_DISABLED_SERVICE | A driver (service) for this device has been disabled. (Code 32) | Startup type set to disabled |
| **33** | CM_PROB_TRANSLATION_FAILED | Windows cannot determine which resources are required for this device. (Code 33) | Bus driver resource translation failure |
| **34** | CM_PROB_NO_SOFTCONFIG | Windows cannot determine the settings for this device. (Code 34) | Device requires manual configuration |
| **35** | CM_PROB_BIOS_TABLE | Your computer's system firmware does not contain enough information to properly configure and use this device. (Code 35) | ACPI table issue |
| **36** | CM_PROB_IRQ_TRANSLATION_FAILED | This device is requesting a PCI interrupt but is configured for an ISA interrupt (or vice versa). (Code 36) | IRQ routing failure |
| **37** | CM_PROB_FAILED_DRIVER_ENTRY | Windows cannot initialize the device driver for this hardware. (Code 37) | DriverEntry() returned failure |
| **38** | CM_PROB_DRIVER_FAILED_PRIOR_UNLOAD | Windows cannot load the device driver for this hardware because a previous instance of the device driver is still in memory. (Code 38) | Driver stuck loaded |
| **39** | CM_PROB_DRIVER_LOADER_FAILED | Windows cannot load the device driver for this hardware. The driver may be corrupted or missing. (Code 39) | Corrupted .sys file |
| **40** | CM_PROB_DRIVER_SERVICE_KEY_INVALID | Windows cannot access this hardware because its service key information in the registry is missing or corrupted. (Code 40) | Registry service key corruption |
| **41** | CM_PROB_LEGACY_SERVICE_NO_DEVICES | Windows successfully loaded the device driver for this hardware but cannot find the hardware device. (Code 41) | Non-PnP driver with no device |
| **42** | CM_PROB_DUPLICATE_DEVICE | Windows cannot load the device driver for this hardware because there is a duplicate device already running in the system. (Code 42) | Duplicate bus driver error |
| **43** | CM_PROB_FAILED_POST_START | Windows has stopped this device because it has reported problems. (Code 43) | **Driver reported device failure post-start** |
| **44** | CM_PROB_HALTED | An application or service has shut down this hardware device. (Code 44) | App/service stopped device |
| **45** | CM_PROB_PHANTOM | Currently, this hardware device is not connected to the computer. (Code 45) | Device not physically present |
| **46** | CM_PROB_DISABLED_SERVICE | Windows cannot gain access to this hardware device because the operating system is in the process of shutting down. (Code 46) | Shutdown in progress |
| **47** | CM_PROB_DRIVER_BLOCKED | Windows cannot use this hardware device because it has been prepared for safe removal, but it has not been removed from the computer. (Code 47) | Safe-removal pending |
| **48** | CM_PROB_REGISTRY_TOO_LARGE | The software for this device is blocked from starting because it is known to have problems with Windows. (Code 48) | Driver block list |
| **49** | CM_PROB_SET_PROPERTIES_FAILED | Windows cannot start new hardware devices because the system hive is too large (exceeds the Registry Size Limit). (Code 49) | Registry hive overflow |
| **50** | CM_PROB_WAITING_ON_DEPENDENCY | Windows cannot load the driver for this device because a dependency of the device driver is not started. (Code 50) | Dependent service not running |
| **51** | CM_PROB_FAILED_WAKE | This device is waiting for another device to start. (Code 51) | Device dependency timeout |
| **52** | CM_PROB_PAGE_FILE | Windows cannot properly identify the resources required for this device because of a problem with the page file. (Code 52) | Page file resource conflict |

---

## 6. How to Read Windows Device Status to Narrow Down the Problem

### 6.1 The Diagnostic Workflow

```
Step 1: Read ProblemStatus code
         ↓
    ProblemStatus = 0x00000000?  → Most likely hardware failure
    ProblemStatus = 0xC0000001?  → Generic driver failure — try DDU
    ProblemStatus = 0xC000009A?  → Insufficient resources — check VRAM
    ProblemStatus = 0xC00000C0?  → Power failure — check power delivery
         ↓
Step 2: Check Event Viewer
         ↓
    Look under: Windows Logs > System
    Source: nvlddmkm or Display
    Error events around boot time
         ↓
Step 3: GPU-Z diagnostic
         ↓
    All zeros for clock/memory/VRAM? → GPU likely dead
    VBIOS showing correctly? → Good sign
    Does sensor tab show any activity?
         ↓
Step 4: Cross-test with Linux live USB
         ↓
    Does lspci show NVIDIA device?
    Does nvidia-smi detect it?
    Does dmesg show ACPI errors?
         ↓
Step 5: Physical inspection
         ↓
    Are GPU VRMs getting hot?
    Is GPU die heating up when power applied?
    Any visible damage/corrosion?
```

### 6.2 Key Event Viewer Log Entries to Look For

| Event ID | Source | Meaning |
|----------|--------|---------|
| 0 | nvlddmkm | General NVIDIA driver error — check details |
| 14 | nvlddmkm | Display driver failed to respond within timeout (TDR) |
| 4101 | Display | Display driver stopped responding and was recovered |
| 4103 | Display | Display driver failed to start |
| 4410 | nvlddmkm | ACPI power method failure — BIOS/firmware issue |
| 17 | nvlddmkm | GPU stopped responding to PCIe transactions |
| 20 | nvlddmkm | GPU was not present on the bus |

### 6.3 Using GPU-Z for Diagnosis

| GPU-Z Field | Normal | Code 43 (Software) | Code 43 (Hardware) |
|-------------|--------|-------------------|--------------------|
| GPU Clock | Shows MHz | Shows MHz | 0 MHz |
| Memory Clock | Shows MHz | Shows MHz | 0 MHz |
| VRAM Size | Shows correct GB | Shows correct | Shows 0 / N/A |
| VBIOS Version | Shows version | Shows version | Shows "Unknown" or blank |
| Device ID | 10DE xxxx | 10DE xxxx | 10DE xxxx or all zeros |
| Driver Version | Shows driver | Driver loaded | "N/A" or Microsoft Basic |

**Key indicator**: If GPU-Z shows **zero for clock speeds, zero for VRAM, and N/A for driver** — the GPU is almost certainly dead.

### 6.4 Testing with NVIDIA-SMI (Windows)

```
nvidia-smi
```

Expected outputs:
- **Normal**: Shows GPU name, driver version, CUDA version, temperature, power
- **Code 43 (software)**: "No drivers found" or "NVIDIA-SMI has failed because it couldn't communicate with the NVIDIA driver"
- **Code 43 (hardware)**: Device not visible at all in nvidia-smi

### 6.5 Testing with Linux to Confirm Hardware vs Software

Boot from a Linux USB and run:
```bash
lspci | grep -i nvidia
dmesg | grep -i nvidia
nvidia-smi
```

- **Both lspci and nvidia-smi detect it**: Hardware is likely fine — it's a Windows driver issue
- **lspci detects it but nvidia-smi doesn't**: Could be VBIOS issue or firmware initialization failure
- **lspci shows the device but with "ff" or invalid revision**: Dead GPU on PCIe bus
- **lspci doesn't show it at all**: GPU not detected — likely dead or power delivery failure
- **dmesg shows ACPI errors**: BIOS/firmware initialization bug (very common on laptops after BIOS updates)

---

## 7. Specific Fixes That Worked on Gigabyte Laptops

### 7.1 Gigabyte AORUS and Gaming Laptops — Community-Reported Fixes

#### Fix A: EC Reset via Power Button (Most Common Gigabyte Fix)
1. Shutdown laptop completely
2. Unplug AC adapter
3. Remove battery (if internal, skip)
4. Hold power button for **exactly 2 minutes and 30 seconds**
5. Plug in AC adapter (without battery)
6. Power on
7. After boot, reinstall NVIDIA driver while offline
8. Reboot and reattach battery

*Reported working on: Gigabyte AORUS 15G, AORUS 15P, Gigabyte G5 KC*

#### Fix B: BIOS Switching Trick (Gigabyte AORUS)
1. Enter BIOS (F2 on boot)
2. Enable "Hybrid Power" if available
3. Save and exit
4. Boot into Windows — usually still Code 43
5. Reboot, go back into BIOS
6. **Disable** "Hybrid Power"
7. Save and exit
8. On this second boot, the dGPU often initializes correctly

*Theory: This forces a complete power cycle of the GPU through the EC*

#### Fix C: Gigabyte Control Center Conflict Resolution
1. Uninstall "Gigabyte Control Center" and "Gigabyte Smart Manager"
2. DDU clean NVIDIA driver
3. Install NVIDIA driver
4. Do NOT reinstall GCC
5. For fan control, use Notebook Fan Control (open source) instead

*Known: GCC has been found to hold ACPI power handles that prevent dGPU initialization*

#### Fix D: Disable XMP / Memory Overclock (Gigabyte AORUS 15G)
- Some AORUS 15G users report Code 43 disappearing after disabling XMP in BIOS
- The link: GPU and memory share thermal and power delivery; XMP causes instability that manifests as dGPU failure

#### Fix E: nvidia-error43-fixer Script (eGPU.io)
- Community-developed script specifically tested on Gigabyte laptops with eGPU setups
- Patches registry values related to virtualization detection
- Available at: https://egpu.io/forums/expresscard-mpcie-m-2-adapters/script-nvidia-error43-fixer/
- Instructions: download, run as admin, reboot

#### Fix F: Gigabyte Specific VBIOS Flash (AORUS 17G)
- Some AORUS 17G laptops shipped with a buggy VBIOS
- Gigabyte released updated VBIOS for specific models — check Gigabyte support page
- Use NVFlash with manufacturer-supplied VBIOS
- **WARNING**: VBIOS flashing can permanently brick the GPU. Only use the exact VBIOS for your model.

#### Fix G: Disable PCI Express ASPM (Gigabyte G5/AORUS)
- In Windows Power Options:
  - Advanced Settings > PCI Express > Link State Power Management > Off
- In Device Manager:
  - For each PCIe root port: Power Management > uncheck "Allow the computer to turn off this device"

### 7.2 Gigabyte Laptop Models with Known Code 43 Issues

| Model | Common Cause | Most Reported Fix |
|-------|-------------|------------------|
| Gigabyte AORUS 15G XC | Thermal paste pump-out, GPU overheating | Re-paste, EC reset, older driver (527.56) |
| Gigabyte AORUS 15P YD | VRM failure, BIOS settings | BIOS toggle Hybrid/Discrete, underclock GPU |
| Gigabyte AORUS 17G YB | Buggy VBIOS from factory | VBIOS reflash from Gigabyte support |
| Gigabyte G5 KC | EC firmware bug after Windows update | 2.5 min EC reset + reinstalling Gigabyte OEM driver |
| Gigabyte G7 MD | Power delivery (charger < 180W) | Use original 230W charger, DDU reinstall |
| Gigabyte AERO 16 | Optimus switching failure | Set to Discrete-only in BIOS, disable iGPU in Device Manager |
| Gigabyte AERO 15 OLED | EC firmware corruption | EC firmware reflash from Gigabyte support |

---

## 8. Code 43 on RTX 4050 Specifically

### 8.1 The Acer Nitro ANV15-51 Case (Most Documented RTX 4050 Code 43)

The most documented RTX 4050 Code 43 case involves the **Acer Nitro ANV15-51** after a **BIOS update to V1.52** (Insyde Corp., 26/12/2025).

**Symptoms:**
- NVIDIA GeForce RTX 4050 Laptop GPU shows Code 43
- Windows falls back to Microsoft Basic Display Adapter
- HDMI port disabled (since it routes through the dGPU)
- Error appears at power-on stage before any driver loads

**Diagnosis from Linux:**
- `lspci` shows `10de:28a1` (RTX 4050) on PCIe bus — GPU is visible
- `dmesg` reports **ACPI BIOS errors (AE_NOT_FOUND) aborting a power method**
- Confirms: this is a **firmware/ACPI initialization regression**, not a driver or hardware failure

**What Did NOT Work (tried by affected user):**
- DDU clean + reinstall (Acer OEM driver and latest NVIDIA 595.71)
- Disabling Core Isolation/Memory Integrity
- EC reset via pinhole + full power drain
- BIOS reset to defaults (F9)
- Installing while offline to prevent WU interference
- Tried both Acer OEM NVIDIA package and latest NVIDIA Game Ready driver

**Suggested Fixes That May Work:**
1. **BIOS rollback** — flash back to pre-V1.52 BIOS (requires Acer to provide older BIOS)
2. **Warranty repair** — firmware regression is the manufacturer's responsibility
3. **VBIOS update** — Acer may release a fix in a newer BIOS version

### 8.2 RTX 4050 General Troubleshooting Notes

| Issue | Specific to RTX 4050 |
|-------|---------------------|
| **Driver version sensitivity** | RTX 4050 works with NVIDIA 530+ drivers. Driver 595.71 (32.0.15.9571) is the latest as of mid-2026. |
| **Resizable BAR** | RTX 4050 supports ReBAR; if ReBAR is enabled but motherboard BIOS has a buggy implementation, Code 43 can result. Try disabling ReBAR. |
| **TGP config** | RTX 4050 TGP ranges from 35W to 115W. Some OEMs set a minimum TGP table that conflicts with certain charger wattages. |
| **Optimus vs MUX** | RTX 4050 laptops may have Advanced Optimus, a MUX switch, or no switch. Switching modes in BIOS can trigger or fix Code 43. |
| **Lane count** | RTX 4050 uses PCIe 4.0 x8 on laptops. If the motherboard negotiates x4 or x1 due to a connection issue, Code 43 can appear. |

### 8.3 Known RTX 4050 Laptop Models with Code 43 Reports

| Laptop Model | Reported Issue | Potential Fix |
|-------------|---------------|---------------|
| Acer Nitro ANV15-51 | Code 43 after BIOS V1.52 | BIOS rollback / warranty |
| Acer Nitro V 15 (ANV15-51) | Code 43 after EC firmware update | EC reset (pinhole), BIOS defaults |
| ASUS TUF A15 (2023, RTX 4050) | Code 43 after Windows 11 23H2 update | DDU + install ASUS OEM driver version 545.92 |
| Lenovo LOQ 15IRH8 | Code 43 intermittent, cold boot | Disable Fast Startup, set GPU to Discrete mode |
| Dell G15 5530 | Code 43 after driver update | Use Dell OEM driver, not NVIDIA generic |
| HP Victus 15-fa1000 | Code 43 at random | Thermal paste replacement, VRAM cooling pad mod |
| Gigabyte G5 MF5 | Code 43 on battery power | Switch to "High Performance" power plan, disable PCIe ASPM |

---

## 9. Differences Between Code 43 on Desktop vs Laptop GPUs

### 9.1 Architecture and Integration

| Factor | Desktop GPU | Laptop GPU |
|--------|-------------|------------|
| Form factor | Discrete PCIe card (removable) | Soldered or MXM module (rarely removable) |
| Power delivery | Dedicated PSU cables | Shared power rail with CPU via VRMs |
| Cooling | Massive heatsink + fans, good airflow | Thin heatsink, small fans, shared heatpipe |
| Bus interface | PCIe x16 slot | Soldered onto motherboard or MXM |
| VBIOS location | Removable BIOS chip or GPU ROM | Integrated into GPU, often customized by OEM |
| Driver model | Standard NVIDIA driver | OEM-customized driver (ACER, ASUS, Dell, HP, etc.) |
| GPU switching | Single GPU, always active | iGPU + dGPU (Optimus/Advanced Optimus/MUX) |
| Thermal stress | Lower (75-80C typical) | Higher (85-95C typical under load) |

### 9.2 Code 43 Causes — Laptop vs Desktop

| Cause | Desktop | Laptop |
|-------|---------|--------|
| Corrupted driver | Common | Common |
| BIOS/ACPI regression | Rare (only with BIOS flash) | **Very common** (laptops have complex ACPI tables for GPU power) |
| EC firmware bug | N/A (no EC) | **Common** — EC controls GPU power sequencing |
| GPU switching dead | N/A | **Common** — Optimus/Advanced Optimus can break |
| Power delivery failure | Easy to diagnose (bad PSU) | **Hard to diagnose** — involves charger, battery, and VRMs |
| Soldering failure | PCIe slot reseat fixes it | **Fatal** — BGA reball required |
| VBIOS mismatch | Can swap VBIOS chip | VBIOS is OEM-specific, hard to reflash |
| Overheating damage | Rare (good cooling) | **Common** — thin laptops cook GPUs |
| MUX switch failure | N/A | Can cause Code 43 if the multiplexer chip fails |

### 9.3 Diagnosis Differences

| Diagnostic Step | Desktop | Laptop |
|----------------|---------|--------|
| Test GPU in another system | Easy — plug into another PC | Impossible (soldered) |
| Test with different PSU | Easy | Uses built-in PSU/charger only |
| Reseat GPU | Easy — remove and reinsert card | Not possible (soldered) |
| Inspect GPU visually | Immediately accessible | Requires full motherboard disassembly |
| Test with Linux | Possible | Possible (same) |
| VBIOS reflash | Safer — dual BIOS often available | Riskier — single BIOS, no backup |
| Repair cost for dead GPU | Replace card ($200-$1000) | Replace whole motherboard ($500-$1500) or reball ($100-$300) |

### 9.4 Likelihood of Successful Fix

| Fix | Desktop Success Rate | Laptop Success Rate | Reason |
|-----|---------------------|--------------------|--------|
| DDU reinstall | 70% | 45% | Laptop OEM drivers cause more issues |
| BIOS reset | 20% | 40% | Laptops have more BIOS/AICPU settings |
| EC reset | N/A | *50% | Critical for laptops but unknown to most |
| BIOS rollback | 30% | 55% | Laptop BIOS updates commonly introduce GPU regressions |
| VBIOS reflash | 40% | 25% | Laptop VBIOS is tied to specific OEM board design |
| HW reseat | 60% | 5% | MXM laptops only; soldered GPUs can't be reseated |
| Reball/reflow | 50% | 35% | Smaller GPU packages on laptops are harder to reball |

### 9.5 Key Laptop-Specific Code 43 Patterns

**Pattern 1: POST-Initialization Failure**
- GPU is detected on PCIe bus (shows in Device Manager)
- Driver loads but immediately fails (Code 43)
- Usually ACPI/BIOS power sequencing issue
- **Fix**: BIOS update, EC reset, rollback BIOS

**Pattern 2: Optimus Deadlock**
- GPU worked on AC power, Code 43 on battery
- Or: GPU worked in Discrete mode, Code 43 in Hybrid mode
- **Fix**: Toggle GPU mode in BIOS, update Intel iGPU driver as well (both must match)

**Pattern 3: Thermal Shutdown Lockout**
- GPU overheated once, triggered thermal protection
- Temperature sensor returns bogus value
- **Fix**: Re-paste GPU, EC reset, sometimes VBIOS reflash

**Pattern 4: EC Firmware Corruption**
- GPU stopped working after a hard crash or dead battery
- EC lost its GPU power table
- **Fix**: EC reset, or EC firmware reflash from OEM

**Pattern 5: OEM Driver Lock**
- Generic NVIDIA driver won't work; only OEM driver works
- Or: OEM driver works on one BIOS version but not another
- **Fix**: Use OEM driver matching your BIOS version exactly

---

## 10. Diagnostic Tools Reference

### 10.1 Windows Tools

| Tool | Command | What It Shows |
|------|---------|--------------|
| Device Manager | `devmgmt.msc` | Error code, status, driver version, hardware ID |
| DXDiag | `dxdiag` | GPU detection, driver model, VRAM, display outputs |
| Event Viewer | `eventvwr.msc` | nvlddmkm errors, TDR events, ACPI errors |
| PowerShell PnP | `Get-PnpDevice` | Status, problem code, instance ID |
| PowerShell Device | `Get-PnpDeviceProperty` | ProblemStatus NTSTATUS code |
| MSInfo32 | `msinfo32` | System summary, hardware resources, IRQ conflicts |
| System Info | `msconfig` | Boot mode, services, startup items |
| Driver Verifier | `verifier` | Stress-tests drivers to find corruption |

### 10.2 NVIDIA Tools

| Tool | Source | What It Shows |
|------|--------|--------------|
| nvidia-smi | Bundled with driver | GPU name, driver, CUDA, power, temp, PCIe info |
| NVIDIA Control Panel | Microsoft Store | GPU mode, Optimus settings, display configuration |
| NVIDIA GeForce Experience | nvidia.com | Driver version, game optimization |
| NVIDIA App | nvidia.com | New unified control center (replaces GFE + Control Panel) |

### 10.3 Third-Party Tools

| Tool | Purpose |
|------|---------|
| GPU-Z | Detailed GPU info: clock speeds, VBIOS, VRAM, sensors, PCIe link |
| HWiNFO64 | Comprehensive sensors: voltage, temp, power, clock, throttling |
| OCCT | GPU stress test and VRAM test |
| Display Driver Uninstaller (DDU) | Complete driver removal including registry |
| nvflashk / NVFlash | VBIOS reflash tools |
| GPU Caps Viewer | OpenGL/Vulkan support, GPU caps |
| FurMark | GPU stress testing (use with caution — high heat output) |
| MATS / MODS | NVIDIA-specific memory and GPU diagnostic software (repair shop level) |

---

## 11. NVIDIA XID Errors vs Code 43

Code 43 is a **Windows device manager error**. NVIDIA has its own error reporting system called **XID errors**.

| Aspect | Code 43 | XID Errors |
|--------|---------|-----------|
| Reported by | Windows Device Manager | NVIDIA driver (kernel log / event log) |
| Scope | Any device | NVIDIA GPU only |
| Trigger | Driver calls IoInvalidateDeviceState | GPU hardware error detected |
| Granularity | Single generic code | ~200+ specific XID codes |
| Location | Device Manager, Properties | Event Viewer, Linux dmesg |
| Use case | Tells you SOMETHING is wrong | Tells you WHAT is wrong |

**Common XID codes to check when you have Code 43:**

| XID | Meaning |
|-----|---------|
| 13 | GPU Engine Reset — software hang |
| 14 | GPU fell off the bus / PCIe link failure |
| 31 | GPU memory page fault |
| 43 | GPU hung while executing a command |
| 44 | GPU was stopped due to a timeout |
| 48 | Double-bit ECC error (VRAM failure) |
| 61 | Internal GPU micro-controller hang |
| 62 | GPU engine context corruption |
| 63 | GPU exception — hardware fault |
| 64 | GPU fell off the bus during DMA |
| 79 | GPU has fallen off the bus (again) |
| 94 | Contained ECC error |
| 120 | SXID error for NVSwitch |

**To view XID errors on Windows:**
- Event Viewer > Windows Logs > System
- Filter by source "nvlddmkm"
- Look for event IDs 0-255 with "Xid" in the description

**To view XID errors on Linux:**
```bash
dmesg | grep -i xid
journalctl -k | grep -i xid
```

---

## Appendix A: Quick-Reference Troubleshooting Decision Tree

```
                   ┌─────────────────────────────┐
                   │ Code 43 on NVIDIA GPU        │
                   └─────────────────────────────┘
                              │
                              ▼
          ┌─────────────────────────────────────┐
          │ Did it start after a BIOS update?   │
          └─────────────────────────────────────┘
           YES │                      │ NO
               ▼                      ▼
     ┌───────────────────┐   ┌─────────────────────┐
     │ Roll back BIOS    │   │ Did it start after  │
     │ or EC reset       │   │ a Windows Update?   │
     └───────────────────┘   └─────────────────────┘
                                     │ YES        │ NO
                                     ▼            ▼
                          ┌─────────────────┐  ┌──────────────────┐
                          │ System Restore  │  │ Run DDU in Safe  │
                          │ or roll back    │  │ Mode, reinstall  │
                          │ Windows Update  │  │ OEM driver       │
                          └─────────────────┘  └──────────────────┘
                                                        │
                                          Still Code 43?│
                                                        ▼
                          ┌─────────────────────────────────────────┐
                          │ Check ProblemStatus (Details tab):      │
                          │ 0x00000000 → likely dead GPU           │
                          │ 0xC00000C0 → power failure             │
                          │ Other → try older/newer driver, BIOS   │
                          └─────────────────────────────────────────┘
                                                        │
                                          Still Code 43?│
                                                        ▼
                          ┌─────────────────────────────────────────┐
                          │ Boot Linux USB, run:                   │
                          │ lspci | grep NVIDIA                     │
                          │ nvidia-smi                              │
                          └─────────────────────────────────────────┘
                          │ Detected   │ Not detected
                          ▼            ▼
                    ┌────────────┐    ┌───────────────┐
                    │ Windows    │    │ Hardware is   │
                    │ driver/    │    │ likely dead   │
                    │ software   │    │ ─ repair or   │
                    │ issue      │    │ replace       │
                    └────────────┘    └───────────────┘
```

---

## Appendix B: Essential Registry Paths

| Registry Key | Purpose |
|-------------|---------|
| `HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm` | NVIDIA driver service configuration |
| `HKLM\SYSTEM\CurrentControlSet\Services\nvsvc` | NVIDIA Display Container Service |
| `HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}` | Display adapter device class — contains `UpperFilters`/`LowerFilters` that can block driver load |
| `HKLM\SYSTEM\CurrentControlSet\Enum\PCI\VEN_10DE...` | Enumeration data for each NVIDIA GPU instance |
| `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\DriverSearching\SearchOrderConfig` | Controls Windows Update driver override behavior |
| `HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\EnableULPS` | Ultra Low Power State (0 = disable) |
| `HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\TdrDelay` | TDR timeout in seconds (increase to 8-10 for crash-prone GPUs) |

---

## Appendix C: Reference URLs

| Resource | URL |
|----------|-----|
| Microsoft Code 43 Support | https://support.microsoft.com/en-us/windows/fix-graphics-device-problems-with-error-code-43 |
| Microsoft Device Manager Error Codes | https://learn.microsoft.com/en-us/windows-hardware/drivers/install/device-manager-error-messages |
| CM_PROB_FAILED_POST_START Reference | https://learn.microsoft.com/en-us/windows-hardware/drivers/install/cm-prob-failed-post-start |
| NVIDIA Code 43 Knowledge Base | https://nvidia.custhelp.com/app/answers/detail/a_id/3075 |
| NVIDIA XID Error Reference | https://docs.nvidia.com/deploy/xid-errors/index.html |
| eGPU.io Error 43 Fixer Script | https://egpu.io/forums/expresscard-mpcie-m-2-adapters/script-nvidia-error43-fixer/ |
| DDU (Display Driver Uninstaller) | https://www.guru3d.com/download/display-driver-uninstaller-download/ |
| GPU-Z | https://www.techpowerup.com/gpuz/ |
| NVFlash | https://www.techpowerup.com/download/nvidia-nvflash/ |

---

*This document was compiled from Microsoft documentation, NVIDIA knowledge base, community forums (Tom's Hardware, unRAID, eGPU.io, Acer Community, Gigabyte forums, NVIDIA GeForce forums, Reddit), and real-world repair data. Last updated June 2026.*
