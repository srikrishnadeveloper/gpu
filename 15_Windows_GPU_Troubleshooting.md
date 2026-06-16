# Windows-Level GPU Troubleshooting: The Complete Exhaustive Guide

> **Scope:** Windows 10 / 11 (23H2, 24H2, 25H2, Insider builds) | NVIDIA, AMD, Intel GPUs  
> **Last Updated:** June 2026

---

## Table of Contents

1. [NVIDIA Registry Keys](#1-nvidia-registry-keys)
2. [Windows Driver Framework (WDF) and GPU](#2-windows-driver-framework-and-gpu)
3. [Windows PnP Device Enumeration and GPU Detection](#3-windows-pnp-device-enumeration-and-gpu-detection)
4. [Group Policy Settings Affecting GPU Drivers](#4-group-policy-settings-affecting-gpu-drivers)
5. [Windows Security / Core Isolation / Memory Integrity Impact on GPU](#5-windows-security--core-isolation--memory-integrity-impact-on-gpu)
6. [Virtualization-Based Security (VBS) and GPU Performance](#6-virtualization-based-security-vbs-and-gpu-performance)
7. [Hyper-V and GPU Passthrough (DDA / GPU-P)](#7-hyper-v-and-gpu-passthrough)
8. [Windows Sandbox / WSL2 GPU Conflicts](#8-windows-sandbox--wsl2-gpu-conflicts)
9. [Windows Event Tracing for GPU (ETW)](#9-windows-event-tracing-for-gpu)
10. [Driver Verifier Tool Complete Guide](#10-driver-verifier-tool-complete-guide)
11. [Windows Performance Toolkit / GPU Profiling](#11-windows-performance-toolkit--gpu-profiling)
12. [How to Read Windows Dump Files for GPU Crashes](#12-how-to-read-windows-dump-files-for-gpu-crashes)
13. [Windows Registry Backup and Restore Procedures](#13-windows-registry-backup-and-restore-procedures)
14. [System Restore and When to Use It](#14-system-restore-and-when-to-use-it)
15. [Windows 11 Specific GPU Issues (23H2, 24H2, Insider)](#15-windows-11-specific-gpu-issues)

---

## 1. NVIDIA Registry Keys

### 1.1 Primary Registry Hives for NVIDIA GPU

NVIDIA GPU drivers store parameters in two main registry branches:

| Branch | Location | Contains |
|--------|----------|----------|
| **nvlddmkm** | `HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm` | Binary enable/disable parameters, kernel driver configuration |
| **Display Class** | `HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0000` | Complex bitfield parameters, per-device configuration |
| **Global\NVTweak** | `HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm\Global\NVTweak` | Hidden/undocumented tweak values |
| **State** | `HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm\State` | Driver's persistent state store (DisplayDatabase, HDCP SRM, TDR timing records) |
| **DRS/NVAPI** | `HKLM\SOFTWARE\NVIDIA Corporation\Global\NvCplApi\Policies` | Driver settings profiles (per-application and global) |

**GPU Device Instance GUID:** `{4d36e968-e325-11ce-bfc1-08002be10318}`  
Each GPU instance gets a subkey `0000`, `0001`, etc.

### 1.2 Key nvlddmkm Parameters

The `nvlddmkm` service key contains kernel-mode driver configuration:

| Parameter | Type | Function |
|-----------|------|----------|
| `DisableDynamicPstate` | DWORD | Disables dynamic P-state transitions |
| `DisableAsyncPstates` | DWORD | Disables asynchronous P-state transitions |
| `RMPowerFeature` / `RMPowerFeature2` | DWORD | Internal RM power feature flags |
| `RMBlcg` | DWORD | Block-level clock gating |
| `RMElcg` | DWORD | Engine-level clock gating |
| `RMElpg` | DWORD | Engine-level power gating |
| `RMSlcg` | DWORD | Second-level clock gating |
| `RMFspg` | DWORD | Full-chip power gating |
| `RMDisableGpuASPMFlags` | DWORD | Disables PCIe ASPM for GPU |
| `RmDisableHdcp22` | DWORD | Disables HDCP 2.2 initialization |
| `RMHdcpKeyglobZero` | DWORD | Zeroes HDCP key glob |
| `RMSkipHdcp22Init` | DWORD | Skips HDCP 2.2 initialization entirely |
| `RMNoECCFuseCheck` | DWORD | Disables ECC fuse check (consumer GPUs) |
| `RMEnableL1ECC` / `RMEnableSMECC` | DWORD | ECC error correction control |
| `EnablePerformanceMode` | DWORD | Forces maximum performance mode |
| `EnableMidGfxPreemptionVGPU` | DWORD | Mid-GFX preemption control for vGPU |
| `UseDpcForGpuWatchdogCallback` | DWORD | DPC-based watchdog behavior |
| `EnableValidationOfGPUMemoryAddressability` | DWORD | Memory address validation |
| `TdrLevel` | DWORD | Timeout Detection & Recovery level (0=off, 3=recover) |
| `TdrDelay` | DWORD | TDR timeout in seconds (default: 2) |
| `TdrDdiDelay` | DWORD | DDI-level TDR timeout |
| `TdrDebugMode` | DWORD | TDR debug behavior |

### 1.3 Display Class Bitfield Parameters

Located under `{4d36e968-e325-11ce-bfc1-08002be10318}\0000`. These are complex bitfield values mapped from the official NVIDIA Resource Manager definitions (~967 known values). Tools like [nvtweak](https://github.com/NZK95/nvtweak) and [bitmask-calc](https://github.com/nohuto/bitmask-calc) parse these definitions.

Categories of parameters:

| Category | Examples |
|----------|----------|
| Power Management | `DisableDynamicPstate`, `DisableUltraLowPower`, `PowerMizerEnable` |
| Clock Gating | `RMBlcg`, `RMElcg`, `RMSlcg`, `RMFspg`, `RMLpClkGating` |
| ASPM | `RMDisableGpuASPMFlags`, `RMEnableASPMDT`, `RMEnableASPMAtLoad` |
| HDCP | `RmDisableHdcp22`, `RMHdcpKeyglobZero`, `RMSkipHdcp22Init` |
| ECC | `RMNoECCFuseCheck`, `RMEnableL1ECC`, `RMEnableSMECC` |
| Telemetry | `RMDisableTelemetry`, `RMCrashReportDisabled` |
| Logging | `RMKernelLoggingDisable`, `RmProfilingAdminOnly` |
| Display | `EnableUpscale`, `WKS_SCANOUT_COMPOSITION_CONTROL` |
| VRR / G-Sync | `VRR_MODE`, `VRROverride` |
| SLI | `SLI_GPU_COUNT`, `SLI_RENDERING_MODE`, `SLI_PREDEFINED_GPU_COUNT` |

### 1.4 NVAPI Profile Settings (DRS)

NVIDIA Driver Settings (DRS) are stored through the NVAPI interface. Settings exist at two levels:

| Profile Level | Location |
|---------------|----------|
| **Global Profile** | Applies to all applications |
| **Application Profile** | Overrides for specific executables |

Common NVAPI-defined settings (from `NvApiDriverSettings.h`):

| Setting ID | Name | Description |
|------------|------|-------------|
| `AA_MODE_ID` | Antialiasing - Mode | `MASK`, `APP_CONTROL`, `OVERRIDE`, `ENHANCE`, `MAX` |
| `AA_BEHAVIOR_FLAGS_ID` | Antialiasing - Behavior Flags | Bitfield for AA behavior |
| `ANISO_MODE_LEVEL_ID` | Anisotropic filtering level | 2x, 4x, 8x, 16x |
| `OGL_CPL_PREFER_DXPRESENT_ID` | OpenGL prefer DX present | Controls presentation path |
| `OGL_DEFAULT_SWAP_INTERVAL_ID` | OpenGL swap interval | Controls V-Sync behavior |
| `SLI_GPU_COUNT_ID` | Number of GPUs for SLI | `AUTOSELECT`, `ONE`, `TWO`, `THREE`, `FOUR` |
| `SLI_RENDERING_MODE_ID` | SLI rendering mode | AFR, SFR, etc. |
| `VRR_MODE_ID` | Variable Refresh Rate | Controls G-Sync behavior |
| `VRR_OVERRIDE_ID` | VRR override | Force G-Sync behavior |
| `NGX_DLAA_OVERRIDE_ID` | Override DLSS to DLAA | Force DLAA mode |
| `NGX_DLSS_SR_MODE_ID` | DLSS Super Resolution mode | Quality, Balanced, Performance, Ultra Performance |
| `NGX_DLSS_FG_OVERRIDE_ID` | DLSS Frame Generation override | Force FG on/off |
| `NGX_DLSS_RR_MODE_ID` | DLSS Ray Reconstruction | Force RR on/off |
| `CUDA_EXCLUDED_GPUS_ID` | CUDA excluded GPUs | List of GPU UIDs to exclude from CUDA |
| `D3DOGL_GPU_MAX_POWER_ID` | Maximum GPU power | Power limit override |
| `FXAA_ENABLE_ID` | FXAA enable | Global FXAA toggle |
| `THREADED_OPTIMIZATION_ID` | Threaded optimization | Controls multi-threaded driver behavior |
| `TRIPLE_BUFFERING_ID` | Triple buffering | V-Sync triple buffering |

### 1.5 Tools for Modifying NVIDIA Registry Values

| Tool | Purpose | Link |
|------|---------|------|
| **nvtweak** | Automates NVIDIA registry tweaks | [github.com/NZK95/nvtweak](https://github.com/NZK95/nvtweak) |
| **Bitmask Calculator** | Parses 967+ NVIDIA RM definitions | [github.com/nohuto/bitmask-calc](https://github.com/nohuto/bitmask-calc) |
| **Kairos-NVIDIA-Tweaker** | Batch script for performance tweaks | [github.com/KairoZXT/Kairos-NVIDIA-Tweaker](https://github.com/KairoZXT/Kairos-NVIDIA-Tweaker) |
| **NVPI** | Displays current driver state | Part of NVIDIA tools |
| **ProcMon / WPA** | Capture registry access to discover hidden keys | Windows Sysinternals / WPT |

### 1.6 Safety Notes

- Most NVIDIA registry values are **undocumented** and not officially supported.
- Incorrect values can cause driver instability, crashes, or hardware damage.
- Always create a system restore point or registry backup before making changes.
- Values entered at `nvlddmkm\Global\NVTweak` require a system reboot.
- Values entered at the Display Class key require a driver restart (or reboot).
- Some values are only read once during driver initialization.
- The `State` hive is driver-owned; manual edits may be overwritten or ignored.

---

## 2. Windows Driver Framework and GPU

### 2.1 Architecture Overview

The Windows graphics driver stack is built on **WDDM** (Windows Display Driver Model), which itself leverages concepts from the broader **Windows Driver Framework (WDF)**.

```
┌──────────────────────────────────────────┐
│            Application                    │
├──────────────────────────────────────────┤
│        Direct3D Runtime (d3d*.dll)        │
├──────────────────────────────────────────┤
│   User-Mode Graphics Driver (UMD)         │  ← Provided by IHV
├──────────────────────────────────────────┤
│         gdi32.dll (thunk layer)           │
├──────────────────────────────────────────┤
│         dxgkrnl.sys + dxgmms2.sys         │  ← Microsoft (Dxgkrnl)
├──────────────────────────────────────────┤
│  Kernel-Mode Miniport Driver (KMD)        │  ← Provided by IHV
├──────────────────────────────────────────┤
│            GPU Hardware                    │
└──────────────────────────────────────────┘
```

### 2.2 Windows Driver Framework (WDF)

WDF is an abstraction layer that handles boilerplate driver code. Two variants:

| Framework | Type | Uses | GPU Relevance |
|-----------|------|------|---------------|
| **KMDF** (Kernel-Mode Driver Framework) | Kernel mode | Most hardware drivers | GPU miniport drivers are **not** KMDF-based (they use WDDM DDI directly). However, auxiliary drivers (e.g., chipset, PCI bridge) use KMDF. |
| **UMDF** (User-Mode Driver Framework) | User mode | Peripheral drivers | GPU user-mode drivers are **not** UMDF-based. Display drivers cannot be UMDF drivers. |

**Key WDF Concepts:**
- **Object-based, event-driven model** — Framework objects represent drivers, devices, I/O queues, and requests.
- **PnP and power management** — Handled by the framework; driver registers `EvtDeviceD0Entry`, `EvtDeviceD0Exit`, `EvtDevicePrepareHardware` callbacks.
- **I/O queues** — WDFQUEUE objects manage I/O request processing.
- **Framework handles IRPs** — The framework registers dispatch routines, receives IRPs from the I/O manager, parses them, and invokes driver callbacks.

**WDF Versions shipped with Windows:**
- Windows 11 / Server 2022: KMDF 1.33, UMDF 2.33
- Windows 10 22H2: KMDF 1.31, UMDF 2.31

### 2.3 WDDM (Windows Display Driver Model)

WDDM is the **specific architecture for GPU drivers** — it is NOT a KMDF/UMDF driver but uses its own DDI (Device Driver Interface).

| WDDM Version | Windows Version | Key Features |
|-------------|-----------------|--------------|
| WDDM 1.0 | Windows Vista | Basic GPU scheduling, DWM composition |
| WDDM 1.1 | Windows 7 | Performance improvements |
| WDDM 1.2 | Windows 8 | TDR improvements, FPO disabling requirement |
| WDDM 1.3 | Windows 8.1 | Mixed reality support, improved power mgmt |
| WDDM 2.0 | Windows 10 | GPU virtual addressing, driver residency model |
| WDDM 2.1–2.9 | Windows 10 versions | Incremental updates (variable refresh, etc.) |
| WDDM 3.0 | Windows 11 | WSL GPU support, improved video capabilities |
| WDDM 3.1 | Windows 11 22H2 | Enhanced DWM, improved GPU partitioning |
| WDDM 3.2 | Windows 11 24H2 | Work graphs, generic programs, shader model enhancements |

### 2.4 WDDM Core Components

**System-Supplied (Microsoft):**

| Module | File | Role |
|--------|------|------|
| DirectX Graphics Kernel | `dxgkrnl.sys` | Core kernel-mode graphics subsystem. Handles D3DKMT calls, display modes, GPU virtualization, power management. |
| GPU Scheduler + Memory Manager | `dxgmms2.sys` | GPU/NPU scheduler and video memory manager (WDDM 2.0+). |
| Legacy GPU Scheduler | `dxgmms1.sys` | For WDDM < 2.0. |
| Desktop Window Manager | `dwm.exe` / `dwmcore.dll` | Compositing window manager; renders desktop via GPU. |

**IHV-Supplied (NVIDIA/AMD/Intel):**

| Module | Role |
|--------|------|
| **KMD** (Kernel-Mode Miniport Driver) | `nvlddmkm.sys` (NVIDIA), `amdxwddm.sys` / `amdkmdag.sys` (AMD), `igdkmd64.sys` (Intel). Communicates with Dxgkrnl and hardware. |
| **UMD** (User-Mode Driver) | `nvwgf2umx.dll` (NVIDIA), `amdxx64.dll` (AMD), `igd10iumd64.dll` (Intel). Loaded per-process by Direct3D runtime. |

### 2.5 WDDM Operation Flow (Frame Rendering)

1. Application calls D3D API → Direct3D runtime
2. Runtime calls UMD `CreateDevice`, `CreateResource`, `Present`
3. UMD builds command buffer, calls `pfnRenderCb` / `pfnPresentCb` to submit to kernel
4. `Dxgkrnl` passes command buffer to KMD's `DxgkDdiRender` / `DxgkDdiPresent`
5. KMD validates and converts to hardware DMA buffer
6. `DxgkDdiBuildPagingBuffer` creates paging buffers for memory transfers
7. `DxgkDdiSubmitCommand` queues DMA buffer to GPU
8. GPU processes, generates interrupt on completion
9. KMD `DxgkDdiInterruptRoutine` reads fence identifier
10. `DxgkCbNotifyInterrupt` notifies Dxgkrnl of completion

### 2.6 GPU Scheduling

The GPU scheduler (`VidSch` in dxgmms2.sys) manages:
- **Preemptive scheduling** — multiple applications share GPU efficiently
- **GPU contexts** — threads of execution on the GPU
- **DMA buffer submission** — queues command buffers to hardware
- **Fence-based synchronization** — tracks GPU progress

### 2.7 GPU Virtual Memory (WDDM 2.0+)

- Each process gets its own **GPU Virtual Address (GPUVA)** space
- **Driver residency model** — applications control which allocations are resident in GPU memory
- Eliminates much kernel-mode complexity from WDDM 1.x

### 2.8 Debugging WDDM Drivers

- Modify GPU scheduler behavior via registry (preemption enable/disable)
- WDDM 1.2+ drivers must disable FPO (Frame Pointer Omission)
- ETW logging interface for user-mode driver (Windows 8+)
- GPUView for visual analysis
- TDR (Timeout Detection and Recovery) configuration in registry

---

## 3. Windows PnP Device Enumeration and GPU Detection

### 3.1 The PnP Manager

Windows Plug and Play (PnP) manager handles:
- Device detection and enumeration during boot
- Dynamic device addition/removal at runtime
- Driver package matching and installation
- Resource allocation (IRQs, I/O ports, memory ranges)

Two PnP managers exist:
- **Kernel-mode PnP manager** — maintains the **device tree**
- **User-mode PnP manager** — handles driver installation UI, co-installers

### 3.2 The Device Tree

The device tree is a hierarchical structure maintained by the kernel-mode PnP manager:

```
Root Device
  └── PCI Bus (Pci.sys)
        ├── PCI Express Root Port
        ├── USB Host Controller
        │     └── USB Hub
        │           └── USB Device
        ├── High Definition Audio Controller
        ├── SATA AHCI Controller
        └── PCI Express Port
              └── GPU (Display Adapter)
                    ├── Function Driver (nvlddmkm.sys) → FDO
                    ├── Upper Filter Driver(s) → Filter DO
                    └── Lower Filter Driver(s) → Filter DO
```

**Device Node (devnode)** — Each node consists of:
- **PDO** (Physical Device Object) — created by the bus driver (e.g., PCI driver `pci.sys`)
- **FDO** (Functional Device Object) — created by the function driver (e.g., GPU miniport)
- **Filter DOs** — created by optional filter drivers (upper/lower)

### 3.3 GPU Detection During Boot

**Phase 1: Boot Driver Loading**
- The PnP manager loads `SERVICE_BOOT_START` drivers.
- The PCI bus driver (`pci.sys`) enumerates the PCI bus, creating PDOs for each device, including the GPU.
- If the GPU's drivers are all boot-start, it is configured and started immediately.

**Phase 2: Enumeration**
- The PnP manager sends `IRP_MN_QUERY_DEVICE_RELATIONS` to the bus driver.
- The PCI driver queries PCI configuration space (vendor ID, device ID, subsystem IDs, revision).
- ACPI driver (`acpi.sys`) may provide additional identification via `_HID` and `_CID` objects.

**Phase 3: Driver Selection**
- Windows searches the **Driver Store** for the best matching driver package.
- Matching is hierarchical: hardware IDs first, then compatible IDs.
- Most specific HW ID wins (e.g., `PCI\VEN_10DE&DEV_2684&SUBSYS_40011762&REV_A1` → `PCI\VEN_10DE&DEV_2684&SUBSYS_40011762` → etc.)

**Phase 4: Device Stack Building**
- PnP manager calls `DriverEntry` for any unloaded drivers.
- PnP manager calls `AddDevice` for each driver (lower filters → function driver → upper filters).
- Each driver creates its device object and attaches to the device stack.

**Phase 5: Resource Assignment**
- PnP manager assigns hardware resources (MMIO ranges, IRQs).
- Sends `IRP_MN_START_DEVICE` to start the device.
- KMD receives resource information and initializes the GPU hardware.

**Phase 6: Child Enumeration**
- After the GPU starts, it may enumerate child devices (e.g., display outputs, HDAudio).
- If the GPU supports GPU partitioning, child partition devices may be enumerated.

### 3.4 Device Identification Strings for PCI GPUs

**Hardware ID format** (most specific to least):
```
PCI\VEN_vvvv&DEV_dddd&SUBSYS_ssssssss&REV_rr
PCI\VEN_vvvv&DEV_dddd&SUBSYS_ssssssss
PCI\VEN_vvvv&DEV_dddd&REV_rr
PCI\VEN_vvvv&DEV_dddd
PCI\VEN_vvvv&DEV_dddd&CC_cccc
PCI\VEN_vvvv&DEV_dddd&CC_cccc&REV_rr
```

**Compatible ID format:**
```
PCI\CC_cccc
PCI\CC_cccc&REV_rr
PCI\CC_cccc&SUBSYS_ssssssss&REV_rr
```

Where:
- `vvvv` = 4-digit vendor ID (e.g., `10DE` = NVIDIA, `1002` = AMD, `8086` = Intel)
- `dddd` = 4-digit device ID
- `ssssssss` = 8-digit subsystem ID
- `rr` = 2-digit revision
- `cccc` = 4-digit class code (e.g., `0300` = VGA compatible display controller)

### 3.5 Registry Enumeration Storage

PnP manager stores device information in:
```
HKLM\SYSTEM\CurrentControlSet\Enum\<Enumerator>\<DeviceID>\<InstanceID>
```

For PCI GPUs:
```
HKLM\SYSTEM\CurrentControlSet\Enum\PCI\VEN_10DE&DEV_2684&SUBSYS_40011762&REV_A1\<InstanceID>
```

Stored data includes: `DeviceDesc`, `HardwareID`, `CompatibleIDs`, `Capabilities`, `ContainerID`, `Location`, resource requirements.

### 3.6 Device Instance ID

The **instance ID** uniquely identifies each device instance on a system. For non-unique device IDs, PnP manager modifies them to ensure system-wide uniqueness.

### 3.7 Viewing Device Information

```powershell
# List all display devices
Get-PnpDevice -Class Display

# Get detailed hardware IDs
Get-PnpDeviceProperty -InstanceId "PCI\VEN_10DE&DEV_2684*" -KeyName DEVPKEY_Device_HardwareIds

# List via pnputil
pnputil /enum-devices /class Display

# Show PCI device IDs
pnputil /enum-devices /bus PCI /deviceids
```

### 3.8 Dynamic GPU Addition/Removal

- **Hot-plug GPU (e.g., Thunderbolt eGPU):** Bus driver detects arrival → reports to PnP manager → new devnode created → driver selected and loaded → device stack built → device started.
- **GPU removal:** Bus driver reports absence → PnP manager sends remove IRPs → drivers clean up.

---

## 4. Group Policy Settings Affecting GPU Drivers

### 4.1 Device Installation Restrictions

These policies are found at:
```
Computer Configuration → Administrative Templates → System → Device Installation → Device Installation Restrictions
```

| Policy | Effect |
|--------|--------|
| **Allow administrators to override device installation policy** | Members of local Administrators group can install/update any driver regardless of other policies. |
| **Prevent installation of devices that match these device IDs** | Blocks installation based on hardware/compatible IDs. Takes precedence over all allow policies. |
| **Allow installation of devices that match any of these device IDs** | Permits installation of specified IDs (only effective when restricted by other policies). |
| **Prevent installation of devices for these device classes** | Blocks entire device classes by GUID (e.g., all display adapters). |
| **Allow installation of devices using drivers that match these device setup classes** | Permits specified device setup classes. |
| **Prevent installation of removable devices** | Blocks all removable devices. |
| **Prevent installation of devices not described by other policy settings** | Requires explicit allow for all devices. |
| **Apply layered order of evaluation for Allow and Prevent device installation policies** | Changes evaluation hierarchy — more specific match criteria supersedes less specific. |
| **Time (seconds) to force reboot** | Sets reboot delay for policy enforcement. |
| **Display a custom message when installation is prevented** | Custom notification text. |

### 4.2 Blocking GPU Driver Updates via Hardware ID

**Step-by-step procedure:**

1. Open Device Manager, find GPU → Properties → Details → Hardware Ids
2. Note the topmost HW ID (most specific)
3. Open `gpedit.msc` → Computer Configuration → Administrative Templates → System → Device Installation → Device Installation Restrictions
4. Enable **"Prevent installation of devices that match these device IDs"**
5. Click **Show** → Add the hardware ID(s)
6. Check **"Also apply to matching devices that are already installed"** (for retroactive effect)
7. Run `gpupdate /force` and reboot

**Registry method (for Windows Home without gpedit):**
```
HKLM\SOFTWARE\Policies\Microsoft\Windows\DeviceInstall\Restrictions
```
- Create DWORD `DenyDeviceIDs` = `1`
- Create subkey `DenyDeviceIDsList`
- Create String values `1`, `2`, etc., each containing one hardware ID

### 4.3 Blocking Windows Update Driver Delivery

```
Computer Configuration → Administrative Templates → Windows Components → Windows Update
→ Manage updates offered from Windows Update → Do not include drivers with Windows Updates
```
Set to **Enabled** to prevent Windows Update from delivering driver updates.

### 4.4 Device Setup Class GUIDs for GPUs

| Device Class | GUID |
|-------------|------|
| Display adapters | `{4d36e968-e325-11ce-bfc1-08002be10318}` |
| Key GUIDs for blocking entire GPU classes | Use the display class GUID in "Prevent installation of devices for these device classes" |

### 4.5 Remote Desktop GPU Policy

For VMs using GPU passthrough with RDP:
```
Computer Configuration → Administrator Templates → Windows Components → Remote Desktop Services
→ Remote Desktop Session Host → Remote Session Environment
→ Use hardware graphics adapters for all Remote Desktop Services sessions
```
Set to **Enabled**.

### 4.6 Windows Sandbox vGPU Policy

```
Computer Configuration → Administrative Templates → Windows Components → Windows Sandbox
→ Allow vGPU sharing for Windows Sandbox
```
Set to **Disabled** if Sandbox has GPU-related crashes (error 0x80072746).

### 4.7 Intune / MDM Policies

The **DeviceInstallation CSP** exposes these same settings for mobile device management (Intune):
- `DeviceInstall/AllowAdminInstall`
- `DeviceInstall/PreventInstallationOfDevices`
- `DeviceInstall/PreventInstallationOfMatchingDeviceIDs`
- `DeviceInstall/PreventInstallationOfMatchingDeviceSetupClasses`
- `DriverInstall/Classes_AllowUser`

---

## 5. Windows Security / Core Isolation / Memory Integrity Impact on GPU

### 5.1 What Is Core Isolation?

Core Isolation is a Windows Security feature that uses **virtualization-based security (VBS)** to isolate critical Windows kernel processes from the rest of the OS. Its primary component is **Memory Integrity** (also called **Hypervisor-Protected Code Integrity** or **HVCI**).

### 5.2 How Memory Integrity Works

- Runs the kernel code integrity mechanism inside an **isolated virtual environment** (hypervisor)
- Verifies that all kernel-mode drivers and code are **properly signed and HVCI-compatible**
- Prevents **injection of malicious code** into kernel processes
- Ensures **loaded code has not been modified**

### 5.3 GPU Driver Compatibility Issues

Memory Integrity can cause:
- **Incompatible driver detection** — Windows may disable Memory Integrity if HVCI-incompatible drivers are detected
- **Driver load failure** — "A driver can't load on this device" notification
- **Blue screens** — System crashes due to driver conflicts with HVCI
- **Performance degradation** — Additional validation overhead on GPU context switching

**Common incompatible drivers:**
- `ftdibus.sys` (FTDI USB-serial)
- `igdkmd64.sys` (older Intel GPU drivers)
- `pxhlpa64.sys` (Sonic CD/DVD driver)
- Older NVIDIA GPU drivers (pre-2018)
- Old anti-cheat drivers (Faceit, etc.)
- Older virtualization drivers (VMware, VirtualBox)
- `wdcsam64.sys` (Western Digital)
- `STTub30.sys` (Seagate)

### 5.4 Checking Memory Integrity Status

```
Settings → Privacy & Security → Windows Security → Device Security
→ Core isolation → Core isolation details → Memory integrity
```

Or via PowerShell:
```powershell
Get-ComputerInfo -Property "DeviceGuard*"
```

### 5.5 Troubleshooting Memory Integrity Blocks

1. Open Windows Security → Device Security → Core isolation → **Review incompatible drivers**
2. Note the driver file names (`.sys` files)
3. **Update** the drivers via Windows Update, manufacturer website, or optional updates
4. If no update available, **uninstall** the offending driver:
   - Device Manager → View → Devices by driver → locate → right-click → Uninstall
   - Or use `pnputil /delete-driver`
5. Verify **BIOS virtualization** is enabled (Intel VT-x / AMD-V)
6. Ensure **Secure Boot** is enabled
7. Reboot, toggle Memory Integrity back ON

### 5.6 Disabling Memory Integrity

```powershell
# Disable via registry (requires reboot)
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" /v Enabled /t REG_DWORD /d 0 /f
```

**Warning:** Disabling Memory Integrity on a Secured-core PC removes it from the secured-core state.

### 5.7 Measured Performance Impact of HVCI

| Workload | Measured Impact | Source |
|----------|----------------|--------|
| Gaming (CPU-bound) | Up to 8-10% FPS loss | ComputerBase, Tom's Hardware |
| Gaming (GPU-bound) | 0-2% | Various benchmarks |
| Productivity | 2-5% | PCWorld, UL benchmarks |
| CPU-limited scenarios | 5-15% | Various sources |

The impact is primarily **CPU-related** due to additional validation at kernel transitions. Modern CPUs with **MBEC** (Intel) or **GMET** (AMD) hardware acceleration reduce this overhead significantly.

### 5.8 Known GPU-Specific HVCI Conflicts

| Issue | Cause | Resolution |
|-------|-------|------------|
| MSI Mystic Light / RGB software | Sends commands via kernel drivers | Update software or uninstall |
| Old GPU drivers | Lack HVCI-compatible signing | Update to latest driver |
| Anti-cheat software | Kernel hooks detected | Update anti-cheat |
| GPU overclocking tools (MSI Afterburner, EVGA Precision) | Kernel-mode GPU access | Check for HVCI-compatible versions |

---

## 6. Virtualization-Based Security (VBS) and GPU Performance

### 6.1 What Is VBS?

Virtualization-Based Security uses **hardware virtualization features** (Intel VT-x / AMD-V with IOMMU) to create an isolated secure region of memory separate from the normal operating system. It runs security solutions (HVCI, Credential Guard, etc.) inside this isolated environment.

### 6.2 VBS Requirements

- CPU with virtualization extensions (Intel VT-x / AMD-V)
- **MBEC** (Mode-Based Execution Control, Intel) or **GMET** (Guest Mode Execute Trap, AMD) — without these, VBS performance impact is dramatically worse
- TPM 2.0
- Secure Boot enabled
- Virtualization enabled in BIOS/UEFI

### 6.3 Performance Impact on GPUs

**Key findings from multiple benchmarks:**

| Source | Hardware | Impact |
|--------|----------|--------|
| Tom's Hardware (2023) | RTX 4090 + modern CPU | ~5% avg, up to 10-15% in CPU-bound titles |
| ComputerBase (2024) | Ryzen 5800X3D | ~8% penalty on 24H2 |
| PC Gamer (2021) | Various | Up to 28% in Shadow of the Tomb Raider |
| HowToGeek (2023) | Mid-range | ~2-5% overall, ~5.3% CPU score |

**CPU-bound scenarios show the most impact:**
- Microsoft Flight Simulator: 10-15% improvement with VBS off
- Simulation-heavy titles: 10-15% restoration
- eSports titles at low resolutions: noticeable gains
- 1080p gaming: more impact than 4K (GPU-bound at 4K masks overhead)

**GPU-bound scenarios (1440p / 4K Ultra):**
- Performance impact largely masked by GPU rendering time
- 0-2% variation typically within margin of error

### 6.4 How VBS Affects GPU Performance

- **Hypervisor overhead:** All system calls, context switches, and interrupts must be validated by the hypervisor
- **Memory integrity checks:** Each kernel-mode transition requires code integrity verification
- **TLB flushing:** Virtualization adds TLB (Translation Lookaside Buffer) pressure
- **Interrupt latency:** Hypervisor-mediated interrupt handling adds latency
- **Memory pool overhead:** Additional memory required for hypervisor and isolated regions

### 6.5 Checking VBS Status

```powershell
# Method 1: MSInfo32
msinfo32.exe → System Summary → "Virtualization-based security" line

# Method 2: PowerShell
Get-CimInstance -ClassName Win32_DeviceGuard -Namespace root\Microsoft\Windows\DeviceGuard

# Method 3: Check via registry
Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard
```

### 6.6 Disabling VBS

**Method 1 — Settings (most straightforward):**
1. Windows Security → Device Security → Core isolation → Memory integrity → **Off**
2. Reboot

**Method 2 — Registry:**
```powershell
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard" /v EnableVirtualizationBasedSecurity /t REG_DWORD /d 0 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" /v Enabled /t REG_DWORD /d 0 /f
```

**Method 3 — Group Policy:**
```
Computer Configuration → Administrative Templates → System → Device Guard
→ Turn on Virtualization Based Security → Disabled
```

**Method 4 — BCDEdit (most thorough, disables Hyper-V):**
```powershell
bcdedit /set hypervisorlaunchtype off
```

### 6.7 Firmware-Level VBS Control

Some motherboards expose a firmware setting for "Virtualization Technology" or "SVM Mode" that must be enabled for VBS. Disabling virtualization in firmware effectively disables VBS at the hardware level.

### 6.8 Recommendation Summary

| User Type | Recommendation |
|-----------|---------------|
| Average user, office tasks | Leave VBS ON (security benefit outweighs minimal impact) |
| Gamer with modern CPU | Leave ON (modern MBEC hardware minimizes impact; 2-5% loss acceptable) |
| Competitive gamer (high FPS) | Consider disabling VBS (5-15% potential gain in CPU-bound titles) |
| Simulation/rendering workstation | Test both; impact varies significantly by workload |
| Enterprise managed PC | Leave ON (security baseline requirement) |

---

## 7. Hyper-V and GPU Passthrough

### 7.1 Overview of GPU Virtualization Technologies in Hyper-V

| Technology | Availability | Description |
|-----------|-------------|-------------|
| **DDA** (Discrete Device Assignment) | Windows Server 2016+, Windows 10/11 (limited) | Pass entire PCIe device to a single VM. High performance, full driver support. |
| **GPU-P** (GPU Partitioning) | Windows 10/11 (1903+), Server | Shared GPU partitions across multiple VMs. Requires GPU and driver support. |
| **RemoteFX** (vGPU) | Removed in 1809/Server 2019 | Legacy technology, no longer supported. |

### 7.2 DDA (Discrete Device Assignment) — Complete Guide

**Requirements:**
- Gen 2 VMs only
- Dynamic memory and checkpoints must be disabled
- GPU must support DDA (enterprise GPUs from NVIDIA Quadro/RTX, AMD Radeon Pro; consumer cards may work with limitations)
- SR-IOV recommended but not strictly required
- IOMMU / VT-d must be enabled in BIOS

**Setup Process:**

```powershell
# 1. Disable the GPU on the host
Disable-PnpDevice -InstanceId "PCI\VEN_10DE&DEV_1EB8&SUBSYS_12A210DE&REV_A1\4&269F7882&0&0000" -Confirm:$false

# 2. Dismount from host
Dismount-VMHostAssignableDevice -Force -LocationPath "PCIROOT(D7)#PCI(0000)#PCI(0000)"

# 3. Verify availability
Get-VMHostAssignableDevice

# 4. Configure VM for DDA
Set-VM -VMName "VMName" -DynamicMemoryEnabled $false
Set-VM -VMName "VMName" -AutomaticStopAction ShutDown
Set-VM -VMName "VMName" -CheckpointType Disabled

# 5. Configure MMIO space (critical for GPUs >16GB VRAM)
Set-VM -VMName "VMName" -GuestControlledCacheTypes $true
Set-VM -VMName "VMName" -LowMemoryMappedIoSpace 3Gb
Set-VM -VMName "VMName" -HighMemoryMappedIoSpace 33280Mb

# Formula: MMIO space = 2 × GPU_BAR1_memory × assigned_GPUs

# 6. Assign device to VM
Add-VMAssignableDevice -LocationPath "PCIROOT(D7)#PCI(0000)#PCI(0000)" -VMName "VMName"
```

### 7.3 Common DDA Issues and Solutions

| Error | Cause | Fix |
|-------|-------|-----|
| **Code 43** in VM | Driver error in VM | Update GPU drivers, check MMIO allocation, disable WSL on host |
| **Code 12** | Insufficient resources (MMIO) | Increase LowMemoryMappedIoSpace / HighMemoryMappedIoSpace |
| **0x80070490** | PCI Express Virtual Port error | Create registry key: `HKLM\SOFTWARE\Policies\Microsoft\Windows\HyperV` with `RequireSecureDeviceAssignment=0`, `RequireSupportedDeviceAssignment=0`. Also run: `bcdedit /set hypervisoriommupolicy enable` |
| **0xC0350019** | Hypervisor object in use | Device may be used by another component. Disable WSL, check services. |
| **GPU not detected after VM reboot** | Device state lost | Requires host reboot to reassign |
| **VM fails to start** | Insufficient MMIO | Recalculate MMIO space with `MMIO = 2 × BAR1 × GPU_count` |
| **PCI Express port error** | Group Policy restriction | Check `HyperV\RequireSecureDeviceAssignment` and `HyperV\RequireSupportedDeviceAssignment` policies |

### 7.4 GPU Partitioning (GPU-P) Setup

```powershell
# 1. Check if GPU supports partitioning
Get-VMHostPartitionableGpu

# 2. Add GPU partition adapter
Add-VMGpuPartitionAdapter -VMName "VMName"

# 3. Configure
Set-VM -VMName "VMName" -GuestControlledCacheTypes $true
Set-VM -VMName "VMName" -LowMemoryMappedIoSpace 1Gb
Set-VM -VMName "VMName" -HighMemoryMappedIoSpace 32Gb

# 4. Copy drivers to VM (use Easy-GPU-PV script)
# https://github.com/jamesstringerparsec/Easy-GPU-PV
```

**Known GPU-P limitations:**
- WSL enabled on host can cause Code 43 in the VM
- Live migration requires NVIDIA vGPU Software v18.x+
- Must update GPU drivers in both host and VM
- Consumer GPUs may have limited or no GPU-P support

### 7.5 DDA vs GPU-P Comparison

| Feature | DDA | GPU-P |
|---------|-----|-------|
| GPU allocation | Entire GPU to one VM | Shared across VMs |
| Performance | Near-native | Slightly reduced |
| Live migration | No | Yes (with proper licensing) |
| VM checkpointing | Must be disabled | Must be disabled |
| Host GPU usage | Disabled | Shared with host |
| GPU requirement | Enterprise GPUs recommended | Broad support |
| Setup complexity | High | Medium |

### 7.6 Survey Script for DDA Compatibility

```powershell
# Download and run the Microsoft DDA survey script
# https://github.com/MicrosoftDocs/Virtualization-Documentation/tree/main/hyperv-tools/DiscreteDeviceAssignment
.\SurveyDDA.ps1
```

### 7.7 NVIDIA Licensing for Virtual GPUs

| Product | License Required | Use Case |
|---------|-----------------|----------|
| NVIDIA Quadro/RTX (Desktop) | No extra license for DDA | Workstation virtualization |
| NVIDIA Tesla / A-series | vGPU Software license required | Data center, VDI |
| NVIDIA GeForce | Consumer — DDA may work unofficially | Not supported by NVIDIA |
| NVIDIA vGPU | vGPU Software + NVIDIA vGPU license | GPU-P with live migration |

---

## 8. Windows Sandbox / WSL2 GPU Conflicts

### 8.1 Windows Sandbox GPU Overview

Windows Sandbox uses a lightweight Hyper-V VM. GPU support is controlled by the **vGPU** configuration:
- **`Default`** — vGPU enabled on Windows 11, disabled on Windows 10
- **`Enable`** — Forces vGPU on
- **`Disable`** — Disables vGPU

### 8.2 Common Windows Sandbox GPU Issues

**Issue 1: Sandbox fails with error 0x80072746**

```
"The connection to the Windows Sandbox environment was lost.
 An existing connection was forcibly closed by the remote host."
```

**Causes:** GPU compatibility issues, especially with multiple GPUs  
**Fixes:**
1. Disable vGPU sharing via Group Policy:
   ```
   gpedit.msc → Computer Configuration → Administrative Templates
   → Windows Components → Windows Sandbox → Allow vGPU sharing → Disabled
   ```
   PowerShell equivalent:
   ```powershell
   reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Sandbox" /v AllowVGPU /t REG_DWORD /d 0 /f
   ```
2. Create a `.wsb` configuration file:
   ```xml
   <Configuration>
       <vGPU>Disable</vGPU>
   </Configuration>
   ```
3. Disable integrated GPU (iGPU) in Device Manager
4. Set Windows Sandbox to use Power Saving GPU via Graphics Settings:
   ```
   Settings → System → Display → Graphics → Add desktop app
   → C:\Windows\system32\WindowsSandbox.exe → GPU preference: Power Saving
   ```

**Issue 2: CUDA not available in Sandbox with `VGpu=Enable`**

- NVIDIA CUDA libraries (`nv*.dll`) are not propagated when vGPU is explicitly enabled
- **Workaround:** Use `VGpu=Default` instead of `VGpu=Enable`
- Applies to Windows 11 only

**Issue 3: Distorted graphics in Sandbox (AMD GPUs)**

- Occurs with specific GPU models (e.g., MSI 7900XTX)
- Does not affect Hyper-V VMs
- Workaround: Disable vGPU in Sandbox configuration

**Issue 4: Infinite loading screen**
- Disable vGPU via Group Policy
- Verify Hyper-V and Virtual Machine Platform are enabled
- Restart related services: Network Virtualization Service, Hyper-V Host Compute Service, Container Manager Service

**Issue 5: Games fail with DirectX error**
- By default, vGPU is not enabled in Windows 10 Sandbox
- Enable with `.wsb` config:
  ```xml
  <Configuration>
      <vGPU>Enable</vGPU>
  </Configuration>
  ```

### 8.3 WSL2 GPU Architecture

WSL2 uses a **paravirtualized GPU path**:
- Windows host NVIDIA driver is stubbed inside WSL2 as `libcuda.so`
- CUDA driver in WSL2 is NOT a real Linux driver — it's a proxy that forwards calls to the host driver through `dxgkrnl`
- The host driver communicates directly with the WSL2 kernel through the `/dev/dxg` device node

```
┌────────────────────────────────────┐
│        Windows Host                 │
│  ┌──────────────────────────────┐   │
│  │   NVIDIA Windows Driver      │   │
│  └───────────┬──────────────────┘   │
│              │ dxgkrnl              │
│              │ hypercall interface  │
├──────────────┼──────────────────────┤
│  WSL2 VM     │                      │
│  ┌───────────▼──────────────────┐   │
│  │  /dev/dxg  (paravirtual GPU)  │   │
│  │  libcuda.so (shim to host)    │   │
│  └───────────────────────────────┘   │
└────────────────────────────────────┘
```

### 8.4 WSL2 CUDA Setup

**Requirements:**
- Windows 11 or Windows 10 21H2+
- NVIDIA Windows GPU driver (must be WSL2-compatible, 560.94+)
- WSL kernel 5.10.43.3+ (5.15.153.1+ preferred)
- Ubuntu 24.04 or other glibc-based distro

**Installation:**
1. Install NVIDIA Windows driver (with CUDA support) on host
2. Install WSL2: `wsl --install -d Ubuntu-24.04`
3. Update WSL kernel: `wsl --update`
4. Inside WSL2, install ONLY CUDA toolkit (NOT the driver):
   ```bash
   wget https://developer.download.nvidia.com/compute/cuda/repos/wsl-ubuntu/x86_64/cuda-keyring_1.1-1_all.deb
   sudo dpkg -i cuda-keyring_1.1-1_all.deb
   sudo apt-get update
   sudo apt-get install -y cuda-toolkit-13-1
   ```
5. Configure `LD_LIBRARY_PATH` **correctly** (CUDA toolkit libs BEFORE wsl libs):
   ```bash
   export CUDA_HOME=/usr/local/cuda-13.1
   export PATH=$CUDA_HOME/bin:$PATH
   export LD_LIBRARY_PATH=$CUDA_HOME/lib64:/usr/lib/wsl/lib:$LD_LIBRARY_PATH
   ```
6. Verify: `nvidia-smi` and `nvcc --version`

### 8.5 Common WSL2 GPU Issues

| Issue | Cause | Fix |
|-------|-------|-----|
| `nvidia-smi` not found | Windows driver missing or broken | Update NVIDIA driver on host, then `wsl --shutdown` and restart |
| `nvidia-container-cli: initialization error` | Docker container toolkit mismatch | Reinstall nvidia-container-toolkit, check versions |
| `CUDA driver version is insufficient` | Toolkit requires newer driver than host | Match CUDA toolkit version to driver's CUDA support (check `nvidia-smi` top-right) |
| `libcuda.so` version mismatch | `LD_LIBRARY_PATH` wrong order | Put CUDA toolkit libraries BEFORE `/usr/lib/wsl/lib` |
| `cuPvtCompilePtx` undefined symbol | Host driver/CUDA version incompatibility | Sync host driver and WSL2 CUDA toolkit versions |
| `no CUDA devices found` | WSL kernel too old, `/dev/dxg` missing | `wsl --update`, verify kernel ≥ 5.15.153.1 |
| 0% GPU utilization | WSL2 GPU passthrough broken | `wsl --shutdown`, verify host driver, check `/dev/dxg` |
| **Critical:** Don't install Linux NVIDIA driver inside WSL2 | Breaks the paravirtualized path | Use `cuda-toolkit-*` packages only, NOT `cuda-drivers` |

### 8.6 NVML Driver/Library Version Mismatch

This is a **three-layer problem**:
1. **Windows host driver** — Windows Update may auto-update, breaking synchronization
2. **WSL2 CUDA runtime** — Does NOT auto-sync with host driver changes
3. **Docker nvidia-container-toolkit** — Must align with both

**Resolution:**
1. `wsl --shutdown` completely
2. DDU + reinstall NVIDIA driver on Windows
3. Reinstall CUDA toolkit inside WSL2
4. Reinstall Docker container toolkit
5. Restart WSL2

**Note:** Every Windows Update that updates the NVIDIA driver can break WSL2 CUDA — this is a known architectural limitation.

### 8.7 WSL2 and Hyper-V DDA Conflict

- WSL enabled on host can cause Code 43 errors when passing GPUs to VMs via DDA
- Workaround: Disable WSL while using GPU passthrough or disable the WSL GPU hook

---

## 9. Windows Event Tracing for GPU

### 9.1 ETW (Event Tracing for Windows) Overview

ETW is a high-speed, low-overhead tracing facility built into the Windows kernel. It provides an infrastructure for events raised by both user-mode and kernel-mode components.

**Four ETW components:**

| Component | Role |
|-----------|------|
| **Provider** | Instrumented component that generates events (can be app, driver, or kernel) |
| **Session** | Kernel object that collects events from providers into buffers, writes to ETL file or real-time consumer |
| **Controller** | Starts/stops/updates trace sessions, enables/disables providers |
| **Consumer** | Reads and processes ETL files (e.g., GPUView, WPA, XPerf) |

### 9.2 GPU-Specific ETW Providers

| Provider Name | GUID | Events |
|--------------|------|--------|
| **Microsoft-Windows-DxgKrnl** | Core graphics kernel | GPU command buffer submission, resource creation/destruction, context switching, TDR events |
| **Microsoft-Windows-Win32k** | Win32k subsystem | Desktop composition, GDI events |
| **Microsoft-Windows-D3D9** | DirectX 9 runtime | D3D9 API calls, resource tracking |
| **Microsoft-Windows-DXGI** | DXGI layer | Swap chain creation, presentation events |
| **Microsoft-Windows-Dwm-Core** | DWM core | Desktop composition, flip events |
| **NVIDIA-D3D** (custom) | NVIDIA D3D events | NVIDIA-specific GPU events |
| **AMD Logging Provider** | AMD GPU events | AMD-specific GPU events |

### 9.3 GPU ETW Events Logged

With `Microsoft-Windows-DxgKrnl` and related providers enabled, these events are captured:

- All CPU context switches (including stack traces and reasons)
- All kernel-mode enters and exits
- All GPU events as recorded by the DirectX Graphics Kernel:
  - DMA buffer submissions
  - Resource creation, destruction, lock, and bind events
  - Command buffer start/end times
- Vertical synchronization intervals per adapter
- GPU interrupts and DPCs
- Page faults
- TDR (Timeout Detection and Recovery) events
- GPU engine utilization

### 9.4 Capturing GPU ETW Traces

**Using Windows Performance Recorder (WPR):**
```cmd
wpr -start GPU -add Microsoft-Windows-DxgKrnl -add Microsoft-Windows-DXGI -fileMode
:: ... reproduce the issue ...
wpr -stop trace.etl
```

**Using GPUView Log.cmd:**
```cmd
cd "C:\Program Files (x86)\Windows Kits\10\Windows Performance Toolkit\gpuview"
Log.cmd              :: Starts logging with default providers
:: ... run workload ...
Log.cmd              :: Stops logging, creates Merged.etl
```

**Using xperf.exe:**
```cmd
xperf -start GPUTrace -on Microsoft-Windows-DxgKrnl+Microsoft-Windows-DXGI
:: ... reproduce the issue ...
xperf -stop GPUTrace -d gpu_trace.etl
```

**Using PowerShell:**
```powershell
# Start trace session
New-EtwTraceSession -Name "GPUTrace" -LogFileMode 0x08000100 -LocalFilePath "C:\traces\gpu.etl"
Enable-EtwTraceProvider -SessionName "GPUTrace" -Guid "{7C07E000-F10F-4D4E-B4B8-D5A8F5C8E5C5}" -Level 0xFF

# Stop
Disable-EtwTraceProvider -SessionName "GPUTrace" -Guid "{7C07E000-F10F-4D4E-B4B8-D5A8F5C8E5C5}"
Remove-EtwTraceSession -Name "GPUTrace"
```

### 9.5 Analyzing GPU ETW Traces

**GPUView** — visual analysis of GPU/CPU activity:
- Shows DMA buffer processing on GPU hardware queues
- Displays context switches, DPCs, ISRs
- Enables detection of glitches, delays, poor synchronization
- Built-in analysis for outlier events

**WPA (Windows Performance Analyzer):**
- Load the same ETL file
- Use `GPU Utilization (FM)` graph for per-process GPU usage
- Use `DX Frames` graph for frame timing analysis
- Use `Dwm Frame Details` for composition analysis

**Key metrics to examine:**
- GPU busy vs. idle time — detect GPU starvation
- CPU queue depth — detect CPU bottleneck
- Present packet timing — detect frame pacing issues
- VSync intervals — detect missed syncs
- DPC/ISR duration — detect driver overhead

### 9.6 Custom ETW Providers for GPU

Application developers can create custom ETW providers using:
- **WinPixEventsRuntime** (Microsoft PIX marker API)
- **ITT API** (Intel Instrumentation and Tracing Technology)
- **User-defined ETW providers** via `EventRegister` / `EventWrite` APIs

These enable frame-level markers that appear in GPUView/WPA/timeline tools.

### 9.7 ETW Performance Considerations

- ETW has minimal overhead (sub-millisecond per event)
- Full kernel traces can generate very large ETL files (hundreds of MB per minute)
- Use `Log m` (medium) or targeted provider filtering to reduce trace size
- Symbol files (`.pdb`) required for detailed stack trace analysis
- GPUView only works with en-US locale (known limitation)

---

## 10. Driver Verifier Tool Complete Guide

### 10.1 Overview

Driver Verifier (`verifier.exe`) is a Windows testing tool that monitors kernel-mode and graphics drivers to detect illegal function calls, memory corruption, and problematic behaviors. It subjects drivers to stress tests and validation to find improper behavior.

**Critical: Run Driver Verifier only on test/debug systems.** It can cause crashes and boot failures.

### 10.2 Driver Verifier Options

**Standard settings** (enabled with `/standard` or `0x209BB`):

| Option | Bit | Flag Value | Description |
|--------|-----|------------|-------------|
| Special Pool | 0 | 0x1 | Monitors memory pool allocations for overruns/underruns |
| Force IRQL Checking | 1 | 0x2 | Forces drivers to run at elevated IRQL, catches IRQL violations |
| Pool Tracking | 3 | 0x8 | Monitors for memory leaks in pool allocations |
| I/O Verification | 4 | 0x10 | Monitors I/O request handling, IRP handling compliance |
| Deadlock Detection | 5 | 0x20 | Detects potential deadlocks (spin locks, mutexes, fast mutexes) |
| DMA Verification | 7 | 0x80 | Monitors DMA operations for compliance |
| Security Checks | 8 | 0x100 | Checks for driver security vulnerabilities |
| Miscellaneous Checks | 11 | 0x800 | Various driver correctness checks |
| DDI Compliance Checking | 17 | 0x20000 | Validates proper DDI call sequences |

**Additional options** (for targeted testing):

| Option | Bit | Flag Value | Description |
|--------|-----|------------|-------------|
| Low Resources Simulation | 2 | 0x4 | Simulates low memory/IRP/resource scenarios |
| Force Pending I/O Requests | 9 | 0x200 | Randomly marks I/O requests as pending (requires I/O Verif.) |
| IRP Logging | 10 | 0x400 | Logs all I/O Request Packets |
| Invariant MDL Checking (Stack) | 13 | 0x2000 | Checks invariant MDL buffer for entire stack |
| Invariant MDL Checking (Driver) | 14 | 0x4000 | Checks invariant MDL buffer per driver |
| Power Framework Delay Fuzzing | 15 | 0x8000 | Fuzzes power management timing |
| Port/Miniport Interface Checking | 16 | 0x10000 | Validates port/miniport interface usage |
| Systematic Low Resources Simulation | 18 | 0x40000 | Systematic resource failure injection |
| Kerner Sync Delay Fuzzing | 23 | 0x800000 | Fuzzes kernel synchronization |
| NDIS/WIFI Verification | 21 | 0x200000 | NDIS/WIFI driver verification |
| Code Integrity Checks | 25 | 0x2000000 | Validates driver code integrity |
| Driver Isolation Checks | 33 | — | Validates driver isolation |
| WDF Verification | 34 | — | Verifies WDF framework compliance |

### 10.3 Command Line Usage

```cmd
:: Enable standard options for all drivers (NEXT BOOT)
verifier /standard /all

:: Enable for specific driver(s)
verifier /standard /driver nvlddmkm.sys
verifier /standard /driver dxgkrnl.sys

:: Custom flags
verifier /flags 0x209BB /driver nvlddmkm.sys

:: Volatile settings (immediate, no reboot — subset of options)
verifier /volatile /flags 0x201
verifier /volatile /adddriver nvlddmkm.sys

:: Query current settings
verifier /query
verifier /querysettings

:: Reset all Driver Verifier settings
verifier /reset

:: Fault injection
verifier /faults 5 "tag1 tag2" "myapp.exe" 3

:: Boot mode
verifier /bootmode persistent
verifier /bootmode disableafterfail
verifier /bootmode oneboot

:: Logging
verifier /log C:\logs\verifier.log /interval 5

:: Live dumps on verification failure
verifier /livedump
```

### 10.4 GPU-Specific Driver Verifier Behavior

Graphics drivers (`nvlddmkm.sys`, `amdkmpfd.sys`, `igdkmd64.sys`) are treated **differently** from other kernel-mode drivers:

- **IRQL checking and I/O verification are NOT applicable** — these are ignored for graphics drivers
- **Special pool, random failure, pool tracking** — supported in graphics DDI callbacks
- **Supported DDI callback functions** for random allocation failure:
  - `EngAllocMem`
  - AllocMem callback
  - Other specialized callbacks that return pool memory
- **`!gdikdx.verifier`** kernel-debugger command shows Driver Verifier state for graphics drivers

**Verifier support is incorporated into Win32k.sys** for graphics drivers, not directly in the graphics driver itself.

### 10.5 Using Driver Verifier Manager (GUI)

```cmd
verifier
```

1. **Create standard settings** — Select this for typical driver testing
2. **Create custom settings** — Select this for specific options
3. **Delete existing settings** — Removes all Driver Verifier configuration
4. **Display existing settings** — Shows current configuration
5. **Display information about currently verified drivers**

**Verification levels for GPU drivers:**

| Level | Value | Description |
|-------|-------|-------------|
| Standard | 0x1B | Preferred; special pool + pool tracking + deadlock detection |
| Memory leak tracking | 0xB | Special pool + pool tracking (no I/O verif.) |

### 10.6 Selecting Drivers to Verify

| Selection Method | Use Case |
|-----------------|----------|
| **Automatically select unsigned drivers** | Systems without mandatory signing |
| **Automatically select drivers for older Windows** | Compatibility testing |
| **Automatically select all drivers** | Maximum coverage, but high resource usage |
| **Select driver names from a list** | Most targeted — verify only specific driver in a device stack |

**For GPU debugging:** Select only the GPU miniport driver (e.g., `nvlddmkm.sys`) and the DirectX graphics kernel (`dxgkrnl.sys`, `dxgmms2.sys`).

### 10.7 What Happens When a Violation Is Detected

- **Bugcheck (blue screen)** — Critical violations immediately crash the system
- The bugcheck code is typically `0xCC` (Page Fault in Special Pool) or `0xC4` (Driver Verifier Detected Violation)
- The crash dump includes detailed information about the violation
- Use WinDbg to analyze: `!analyze -v` will identify the violating driver and the specific violation type

### 10.8 Recovering from Driver Verifier Boot Loop

If Driver Verifier causes system to crash during boot:

1. Boot into **Safe Mode** (press F8 or interrupt boot 3 times to trigger WinRE)
2. Once in Safe Mode, run `verifier /reset`
3. Reboot normally

**Alternative recovery:**
1. Boot from Windows installation media
2. Select "Repair your computer" → Troubleshoot → Advanced Options → Command Prompt
3. `verifier /bootmode disableafterfail` — disables Verifier after next boot failure
4. Or delete the Verifier registry key:
   ```
   reg delete HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management /v VerifyDriverLevel
   reg delete HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management /v VerifyDrivers
   ```

### 10.9 Using Driver Verifier to Find Incompatible Drivers for HVCI

```cmd
verifier /flags 0x2000000 /driver *.sys   :: Code integrity checks for all drivers
```

This tests whether all drivers pass HVCI (Memory Integrity) compatibility checks without actually enabling Hyper-V.

### 10.10 Registry Configuration

Settings are stored at:
```
HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management
```

| Value | Description |
|-------|-------------|
| `VerifyDriverLevel` | Bitfield of enabled verifier options |
| `VerifyDrivers` | List of driver names to verify |

### 10.11 Best Practices

1. **Always run on test systems first**
2. **Use a kernel debugger** (WinDbg connected via network or USB) for full benefit
3. **Start with standard settings**, add advanced options as needed
4. **Verify one driver at a time** for best resource allocation
5. **Use volatile settings** for immediate-on/off without reboot loops
6. **For GPU debugging**, use `verifier /standard /driver nvlddmkm.sys`
7. **Create a system restore point** before enabling Driver Verifier

---

## 11. Windows Performance Toolkit / GPU Profiling

### 11.1 Windows Performance Toolkit (WPT) Overview

WPT is part of the Windows Assessment and Deployment Kit (ADK). It consists of two primary tools:

| Tool | Function |
|------|----------|
| **Windows Performance Recorder (WPR)** | Captures ETW traces via GUI (`wprui.exe`) or CLI (`wpr.exe`) |
| **Windows Performance Analyzer (WPA)** | Analyzes ETL files with pivoting tables and graphs |
| **GPUView** | Specialized GPU performance visualization |
| **XPerf** | Legacy CLI tool for ETW capture and analysis |

### 11.2 Installation

```cmd
:: Install via Windows ADK (requires admin)
:: Download from https://learn.microsoft.com/en-us/windows-hardware/get-started/adk-install
:: Select "Windows Performance Toolkit"

:: Typical install path:
C:\Program Files (x86)\Windows Kits\10\Windows Performance Toolkit\
```

### 11.3 Capturing GPU Performance Traces

**Using WPR GUI:**
1. Open `wprui.exe` as Administrator
2. Under "Performance scenarios" select:
   - **First-level:** General
   - **Second-level:** CPU usage + GPU activity + Video
3. Click **Start**, reproduce the issue, click **Save**

**Using WPR CLI:**
```cmd
:: Capture GPU trace
wpr -start GPU -add Microsoft-Windows-DxgKrnl -add Microsoft-Windows-DXGI -add GPUActivity -fileMode

:: Run workload, then stop
wpr -stop C:\traces\gpu_profile.etl
```

**Using GPUView Log.cmd:**
```cmd
cd "C:\Program Files (x86)\Windows Kits\10\Windows Performance Toolkit\gpuview"
Log.cmd              :: Start capture
:: Run workload
Log.cmd              :: Stop capture — creates Merged.etl
```

### 11.4 Windows Performance Analyzer — GPU Graphs

After opening an ETL file in WPA, the following GPU-related graphs are available:

| Graph Name | Description |
|-----------|-------------|
| **GPU Utilization (FM)** | GPU utilization by process over time |
| **DX Frames** | Frame duration by process and flip type |
| **Dwm Frame Details** | DWM frame rate, end-to-end timing, GPU timing |
| **GPU Segment Usage** | Video memory usage by segment |
| **GPU Workload** | GPU engine utilization breakdown |
| **Context Switches** | CPU context switching related to GPU work |
| **DPC/ISR** | Deferred procedure call / Interrupt service routine timing |
| **GPU Virtual Address Space** | GPUVA usage per process |

### 11.5 Analyzing GPU Performance with WPA

**Identifying GPU vs. CPU bottleneck:**
1. Open the GPU Utilization graph
2. If GPU is at 95-100% → GPU-bound (reduce quality settings, resolution)
3. If GPU is < 80% with CPU at 100% → CPU-bound (check CPU graph)

**Analyzing frame timing:**
1. Open DX Frames graph
2. Look for frame duration spikes (above 16.7ms for 60 FPS, 8.3ms for 120 FPS)
3. Check Dwm Frame Details — examine composition delays

**Memory profiling:**
1. Edit `perfcore.ini` in the WPT install directory — add `perf_dx.dll` to enable video memory graph
2. Open WPA → GPU Segment Usage graph
3. Track allocation sizes per segment ID over time
4. Identify peak usage and memory pressure

### 11.6 GPUView — Deep GPU Analysis

GPUView provides a timeline visualization of GPU/CPU interaction:

**Key visual elements:**
- **CPU context queue** — Shows queued work waiting for GPU
- **GPU hardware queue** — Active GPU execution on each engine (3D, Copy, Compute, Video Decode, Video Encode)
- **VSync** — Vertical sync intervals
- **DMA packets** — Individual command buffer submissions
- **Present packets** — Flip/present operations

**Diagnosing specific issues:**
- **CPU starvation:** CPU context queue is empty while GPU is idle — CPU is bottleneck
- **GPU starvation:** CPU context queue is full, GPU queue shows gaps — GPU is bottleneck
- **DWM jitter:** DWM present packets show irregular timing
- **TDR events:** Timeout Detection and Recovery events shown in the trace
- **Outlier detection:** GPUView's built-in analysis flags abnormal events

### 11.7 PIX Timing Captures

PIX on Windows (Microsoft's DirectX debugger) provides:
- **CPU profiling** — Thread distribution, file I/O, memory allocation
- **GPU profiling** — GPU timings, utilization, presentation counters
- **Timeline view** — CPU/GPU interaction with application-defined markers
- **GPU executions** — Per-dispatch/draw timing
- **SysMon counters** — GPU utilization by engine, FPS, present-to-photon latency

**Key GPU counters in PIX:**
- `MsBetweenPresents` — Time between present calls
- `MsUntilRenderComplete` — Present start to GPU work completion
- GPU utilization by engine (3D, Compute, Copy, Video)

### 11.8 WPT with WDF (Driver Performance)

WPT can trace KMDF and UMDF driver performance:
- I/O request completion rate
- Time spent in PnP and power callbacks
- I/O request duration (Gantt chart view)
- Callback timing for `EvtDeviceD0Entry`, `EvtDeviceD0Exit`, `EvtDevicePrepareHardware`

Enable WDF tracing:
```cmd
WdfPerfEnhancedVerifier.cmd <driver_name>
```

### 11.9 Specific Scenarios

| Scenario | Tools | Key Metrics |
|----------|-------|-------------|
| Low FPS | GPUView, WPA | GPU utilization, frame timing, DPC/ISR |
| Stuttering | GPUView | Frame time variance, VSync misses, present queue depth |
| TDR/Driver crash | GPUView, WinDbg | TDR events, GPU hang duration, faulting driver |
| VRAM issues | WPA (GPU Segment Usage) | Memory pressure, paging operations, budget overruns |
| Driver overhead | GPUView, PIX | CPU queue depth, command buffer submission gaps |
| Power throttling | WPA | Clock frequency, GPU utilization vs. power state |
| Multi-GPU issues | GPUView, PIX | SLI frame distribution, GPU load balancing |

### 11.10 Performance Guidelines

- Record only **15-60 seconds** of activity (ETL files grow quickly)
- Close unnecessary background apps before tracing
- Record the problematic scenario specifically (don't trace idle time)
- Use the same conditions for A/B comparisons
- For reproducible issues, trace with multiple capture configurations

---

## 12. How to Read Windows Dump Files for GPU Crashes

### 12.1 Types of Windows Dump Files

| Dump Type | Location | Size | Description |
|-----------|----------|------|-------------|
| **Complete memory dump** | `%SystemRoot%\Memory.dmp` | Size of RAM | Full contents of physical memory at crash time |
| **Kernel memory dump** | `%SystemRoot%\Memory.dmp` | ~1/3 of RAM | Kernel-mode memory only |
| **Small memory dump (minidump)** | `%SystemRoot%\Minidump\*.dmp` | 256 KB | Minimum info: bugcheck code, parameters, loaded drivers, faulting context |
| **Automatic memory dump** | `%SystemRoot%\Memory.dmp` | Variable | Same as kernel dump, managed by Windows |
| **Active memory dump** | `%SystemRoot%\Memory.dmp` | Variable | Kernel dump + user-mode memory for active processes |

**GPU-related dump locations:**
- Application/driver crashes: `%LOCALAPPDATA%\CrashDumps\`
- Live kernel dumps / Watchdog: `C:\Windows\LiveKernelReports\WATCHDOG\`
- Blue screen / bugcheck: `%SystemRoot%\Memory.dmp` or `%SystemRoot%\Minidump\`

### 12.2 Required Tools

| Tool | Install Location | Purpose |
|------|-----------------|---------|
| **WinDbg** (classic) | Windows SDK | Full kernel/user-mode dump analysis |
| **WinDbg (Preview)** | Microsoft Store | Modern UI, recommended |
| **KD** | Windows SDK | Command-line kernel debugger |
| **NVIDIA Nsight Aftermath** | NVIDIA SDK | GPU crash dump inspector for NVIDIA |
| **AMD Radeon GPU Detective (RGD)** | GPUOpen Tools | Post-mortem AMD GPU crash analysis |

### 12.3 Setting Up WinDbg for GPU Crash Analysis

1. **Install WinDbg** (from Microsoft Store or Windows SDK)
2. **Configure symbol path:**
   ```
   WinDbg → File → Settings → Debugging Settings → Default symbol path
   SRV*C:\Symbols*https://msdl.microsoft.com/download/symbols
   ```
3. **Configure source path** (optional):
   ```
   SRV*https://src.microsoft.com/download/symbols
   ```

### 12.4 Opening a Dump File

**In WinDbg:**
1. File → Start Debugging → Open Dump File
2. Select the dump file (`.dmp` or `.hdmp`)
3. WinDbg will load symbols (ensure internet connectivity for symbol download)

**Command line:**
```cmd
windbg -y "SRV*C:\Symbols*https://msdl.microsoft.com/download/symbols" -z C:\Windows\Minidump\minidump.dmp
```

### 12.5 Core Analysis Commands

```cmd
!analyze -v          :: Primary analysis — shows bugcheck code, faulting module, call stack
lm                   :: List loaded modules (drivers)
lm n                 :: Show module version info
lm lm nvlddmkm       :: Show NVIDIA driver version
!process 0 0         :: List all processes
!thread              :: Show faulting thread
kb                   :: Display stack trace
.dump                :: View dump info
!errlog              :: Show I/O error log
!memusage            :: Memory usage summary
```

### 12.6 Interpreting GPU Crash Dump Output

**Key fields in `!analyze -v` output:**

```
BUGCHECK_CODE:      0x116              (VIDEO_TDR_FAILURE — GPU timeout)
BUGCHECK_P1:        0xFFFFA8...        (Pointer to the graphics device)
BUGCHECK_P2:        0xFFFFA8...        (Pointer to the driver context)
BUGCHECK_P3:        0x0                (Optional parameter)
BUGCHECK_P4:        0x0                (Optional parameter)

IMAGE_NAME:         nvlddmkm.sys       ← THE CULPRIT
MODULE_NAME:        nvlddmkm
SYMBOL_NAME:        nvlddmkm!DisplayDriver+0x12345
PROCESS_NAME:       application.exe

STACK_TEXT:
 fffff801`12345678 fffff800`87654321 : ... : dxgkrnl!TdrUpdateRecovery+0x100
 fffff801`12345679 fffff800`12345678 : ... : dxgkrnl!TdrTimerCallBackRoutine+0x200
 fffff801`12345680 fffff800`87654321 : ... : nvlddmkm!DriverEntry+0x300
```

**Common GPU-related bugcheck codes:**

| Bugcheck Code | Symbolic Name | Meaning |
|--------------|---------------|---------|
| `0x116` | `VIDEO_TDR_FAILURE` | GPU timeout — driver failed to respond within TDR period |
| `0x117` | `VIDEO_TDR_TIMEOUT_DETECTED` | TDR detected GPU hung |
| `0x119` | `VIDEO_SCHEDULER_INTERNAL_ERROR` | GPU scheduler detected an internal problem |
| `0x10E` | `VIDEO_MEMORY_MANAGEMENT_INTERNAL` | Video memory manager error |
| `0x3B` | `SYSTEM_SERVICE_EXCEPTION` | System service exception (often GPU-related) |
| `0x1A` | `MEMORY_MANAGEMENT` | Memory management error (VRAM corruption) |
| `0x50` | `PAGE_FAULT_IN_NONPAGED_AREA` | Page fault in GPU driver memory |
| `0x159` | `HAL_ILLEGAL_IOMMU_PAGE_FAULT` | IOMMU page fault (virtualization, GPU passthrough) |
| `0xCA` | `PNP_DETECTED_FATAL_ERROR` | PnP fatal error (GPU driver install issue) |
| `0xD1` | `DRIVER_IRQL_NOT_LESS_OR_EQUAL` | GPU driver attempted to access memory at invalid IRQL |
| `0xC4` | `DRIVER_VERIFIER_DETECTED_VIOLATION` | Driver verifier caught a violation in GPU driver |

### 12.7 Identifying the Faulting Module

**GPU-related module names:**

| Module | Manufacturer | Description |
|--------|-------------|-------------|
| `nvlddmkm.sys` | NVIDIA | NVIDIA kernel-mode display driver miniport |
| `nvmkec.sys` | NVIDIA | NVIDIA kernel-mode driver for GeForce Experience |
| `nvfbc.sys` | NVIDIA | NVIDIA Frame Buffer Capture |
| `amdkmpfd.sys` / `amdkmdag.sys` | AMD | AMD kernel-mode display driver |
| `amdxx64.dll` | AMD | AMD user-mode driver |
| `igdkmd64.sys` | Intel | Intel GPU kernel-mode driver |
| `dxgkrnl.sys` | Microsoft | DirectX Graphics Kernel |
| `dxgmms2.sys` | Microsoft | DirectX GPU Memory Manager/Scheduler |
| `dxgmms1.sys` | Microsoft | DirectX GPU Scheduler (pre-WDDM 2.0) |
| `dwmcore.dll` | Microsoft | Desktop Window Manager core |
| `watchdog.sys` | Microsoft | GPU TDR/watchdog driver |
| `win32kbase.sys` | Microsoft | Win32k base driver |

### 12.8 Analyzing GPU Live Kernel Dumps

Live kernel dumps from `C:\Windows\LiveKernelReports\` capture the state of the GPU during a TDR event without fully crashing the system:

```
C:\Windows\LiveKernelReports\WATCHDOG\*.dmp
```

These are particularly useful for diagnosing:
- Intermittent GPU hangs
- TDR events that recover
- GPU driver timeouts that don't result in BSOD

### 12.9 NVIDIA Nsight Aftermath — GPU Crash Dumps

NVIDIA provides the **Nsight Aftermath SDK** for developers:
- Enables GPU crash dumps on TDR
- Captures GPU state at crash time
- Works with DirectX 12 and Vulkan
- Requires shader debug information (PDB files)

**Enable GPU crash dumps:**
1. Install Nsight Graphics
2. The Aftermath DLL is at `<install>\SDKs\NsightAftermathSDK`
3. Applications must link against `GFSDK_Aftermath.lib`
4. On crash, `.nv-gpudmp` files are generated

**Inspection:**
- Use `GPU Crash Dump Inspector` in Nsight Graphics
- View GPU state at crash, shader debug info, pipeline state

### 12.10 AMD Radeon GPU Detective (RGD)

AMD RGD provides post-mortem GPU crash analysis for AMD GPUs:

**Requirements:**
- Windows 10/11
- RDNA 2 (RX 6000) or newer GPU
- Radeon Adrenalin driver with Crash Analysis support

**Capture GPU crash dump:**
1. Open `RadeonDeveloperPanel.exe`
2. CAPTURE → Enable "Crash Analysis"
3. Ensure TDR is enabled (`TdrLevel = 3`)
4. Reproduce the crash
5. `.rgd` file is created

**Analysis:**
```cmd
rgd.exe --input crashdump.rgd --output report.txt
```

**Report contents:**
- System information (CPU, GPU, driver, OS)
- Execution marker tree pointing to render passes and draw calls
- In-progress markers at crash time
- Page fault summary (if applicable)
- GPU state at time of failure

### 12.11 Quick Troubleshooting Flowchart

```
GPU Crash or BSOD
        │
        ▼
Check dump file location:
  C:\Windows\Minidump\*.dmp
  C:\Windows\Memory.dmp
  C:\Windows\LiveKernelReports\WATCHDOG\
        │
        ▼
Open in WinDbg → !analyze -v
        │
        ▼
Check IMAGE_NAME:
  │
  ├─ nvlddmkm.sys → NVIDIA driver issue
  │     → Update driver / roll back / DDU clean install
  │     → Check GPU temperature / power
  │     → Run GPU stress test
  │
  ├─ amdkmdag.sys → AMD driver issue
  │     → Same steps as NVIDIA
  │     → Check for known issues with specific driver version
  │
  ├─ dxgkrnl.sys / dxgmms2.sys → Windows graphics kernel
  │     → Could be GPU hardware or driver
  │     → Check Windows Update for fixes
  │     → Could indicate failing GPU
  │
  ├─ watchdog.sys → TDR event
  │     → Usually GPU driver hung
  │     → Check TDR registry settings
  │
  ├─ ntoskrnl.exe → Kernel crash (not GPU-specific)
  │     → Could be RAM, overclocking, or general system instability
  │
  └─ Varies → Look for consistent pattern
        │
        ▼
Consistent dump results → Likely software/driver issue
Inconsistent dump results → Likely hardware (RAM, GPU, PSU)
```

---

## 13. Windows Registry Backup and Restore Procedures

### 13.1 Automatic Registry Backups

**Important:** Starting with Windows 10 version 1803, Microsoft **disabled automatic registry backups** by default. The `RegBack` folder (`%windir%\System32\config\RegBack`) exists but stores 0-byte files.

**Hives stored in RegBack:**

| Hive File | Registry Key |
|-----------|-------------|
| `DEFAULT` | `HKEY_USERS\.DEFAULT` |
| `SAM` | `HKEY_LOCAL_MACHINE\SAM` |
| `SECURITY` | `HKEY_LOCAL_MACHINE\SECURITY` |
| `SOFTWARE` | `HKEY_LOCAL_MACHINE\SOFTWARE` |
| `SYSTEM` | `HKEY_LOCAL_MACHINE\SYSTEM` |

### 13.2 Enabling Automatic Registry Backups

To re-enable automatic registry backups:

**Method 1 — Registry Editor:**
```
HKLM\System\CurrentControlSet\Control\Session Manager\Configuration Manager
```
Create DWORD `EnablePeriodicBackup` = `1`

**Method 2 — PowerShell:**
```powershell
Set-ItemProperty -Path "HKLM:\System\CurrentControlSet\Control\Session Manager\Configuration Manager" -Name EnablePeriodicBackup -Value 1 -Type DWord
```

**Note:** The backup task (`RegIdleBackup`) runs as part of automatic maintenance. It can be triggered manually:
```
taskschd.msc → Task Scheduler Library → Microsoft → Windows → Registry → RegIdleBackup
```

### 13.3 Manual Registry Backup Methods

**Method 1 — Export individual hive (from regedit):**
1. Open `regedit.exe`
2. Select the key you want to back up
3. File → Export
4. Choose save range (Selected branch or All)
5. Save as `.reg` file

**Method 2 — Export entire registry:**
```cmd
reg export HKLM C:\Backups\HKLM_backup.reg
reg export HKCU C:\Backups\HKCU_backup.reg
```

**Method 3 — Backup hive files via command prompt:**
```cmd
:: For registry hives that are NOT currently loaded (more thorough)
:: Requires Windows PE or secondary Windows installation
xcopy C:\Windows\System32\config C:\Backup\config /e /h /k
```

**Method 4 — System Restore (includes registry):**
Creating a System Restore point automatically snapshots the registry hives.

**Method 5 — Third-party tools:**
- ERUNT (registry backup utility)
- Tweaking.com Registry Backup
- Registry First Aid

### 13.4 Restoring Registry from RegBack

**Use when:** Windows won't boot due to registry corruption. System Restore unavailable.

**Prerequisites:**
- Registry auto-backup was previously enabled
- RegBack folder contains usable files (> 0 bytes)
- Access to Windows Recovery Environment (WinRE)

**Step-by-step procedure:**

1. **Boot into WinRE:**
   - Interrupt boot 3 times → Advanced Options → Command Prompt
   - Or use Windows installation media → Repair your computer → Troubleshoot → Advanced Options → Command Prompt

2. **Identify Windows drive** (drive letters may change in WinRE):
   ```cmd
   dir D:\Windows
   dir E:\Windows
   :: etc. — find the drive with the Windows folder
   ```

3. **Navigate to System32:**
   ```cmd
   D:
   cd Windows\System32
   ```

4. **Create backup of current config:**
   ```cmd
   mkdir configBak
   copy config configBak
   ```

5. **Verify RegBack files are usable:**
   ```cmd
   cd config\RegBack
   dir
   ```
   **CRITICAL:** If any file shows `0` bytes, DO NOT continue — the backup is not usable.

6. **Restore registry hives:**
   ```cmd
   copy * ..\*
   ```
   Press `A` (all) when prompted to overwrite.

7. **Reboot:**
   ```cmd
   exit
   ```
   Choose "Continue" or restart.

### 13.5 Restoring Registry from Windows.old

After a Windows update or upgrade that failed:
```cmd
:: Copy from Windows.old backup
xcopy D:\Windows.old\System32\config D:\Windows\System32\config /e /h /k
```

### 13.6 Restoring Specific Registry Hives

If only one hive is corrupted (e.g., SYSTEM hive), restore individually:
```cmd
copy D:\Windows\System32\config\RegBack\SYSTEM D:\Windows\System32\config\SYSTEM
```

### 13.7 Registry Backup Verification

```powershell
# Check if automatic backup is enabled
Get-ItemProperty -Path "HKLM:\System\CurrentControlSet\Control\Session Manager\Configuration Manager" -Name EnablePeriodicBackup

# Check if RegBack files are valid
Get-ChildItem "C:\Windows\System32\config\RegBack" | Select-Object Name, Length
```

### 13.8 Best Practices

1. **Create a System Restore point** before any driver installation or registry change
2. **Export individual registry keys** before modifying them (right-click → Export)
3. **Enable automatic registry backups** on all production machines
4. **Use Group Policy** to enforce registry backup settings in domain environments:
   ```
   Create EnablePeriodicBackup = 1 via Group Policy Preferences
   ```
5. **Test registry restoration** procedures on non-critical systems first
6. **Maintain external backups** of important registry hives (especially SOFTWARE and SYSTEM)

---

## 14. System Restore and When to Use It

### 14.1 What System Restore Does

System Restore creates **restore points** — snapshots of:
- Windows system files
- Registry hives
- Driver Store contents
- COM/WMI database
- IIS metabase
- Program files (for installer-aware applications)

**System Restore does NOT affect:**
- Personal files (documents, photos, music, videos)
- User profile data
- Email, browsing history
- Files in user folders (`C:\Users\`)

### 14.2 When to Use System Restore for GPU Issues

| Scenario | Recommended | Why |
|----------|-------------|-----|
| GPU driver update causes crash | **Yes** | Restores previous driver and registry state |
| Windows Update breaks GPU | **Yes** | If restore point exists before the update |
| GPU overclock caused instability | **Yes** | Reverts registry changes from OC software |
| Corrupted GPU driver installation | **Yes** | Rolls back to pre-installation state |
| System not booting after GPU driver | **Yes** (via WinRE) | Safe rollback without losing files |
| Malware infection | **Maybe** | Not designed for malware removal |
| Hardware failure | **No** | Does not fix hardware issues |
| Regular use (preventive) | **No** | Only needed when changes are made |

### 14.3 Creating Restore Points

**Manual creation (before any GPU driver installation):**
```cmd
SystemPropertiesProtection.exe
```
Or via PowerShell:
```powershell
Checkpoint-Computer -Description "Before NVIDIA Driver 572.16" -RestorePointType MODIFY_SETTINGS
```

**Automatic creation triggers:**
- Before installing Windows Update
- Before installing unsigned drivers
- Before certain application installations (installer-aware)
- Every 24 hours (if enabled and system idle)
- Before System Restore itself (as a backup)

### 14.4 Performing System Restore

**From within Windows:**
```cmd
rstrui.exe
```
1. Recommended restore point (or choose a different one)
2. Check "Show more restore points" for older entries
3. **Scan for affected programs** — preview what will be removed/restored
4. Click Finish → Confirm → System restarts

**From Windows Recovery Environment (WinRE):**
1. Boot from installation media or trigger recovery (3 failed boots)
2. Troubleshoot → Advanced Options → System Restore
3. Select restore point → Finish

**From Safe Mode:**
1. Boot into Safe Mode (with networking if symbols needed)
2. Run `rstrui.exe`
3. Cannot be undone from Safe Mode (see warning below)

### 14.5 Undoing a System Restore

If System Restore causes additional problems:
```cmd
rstrui.exe
```
→ **Undo System Restore** (available only if not run from Safe Mode)

### 14.6 System Restore and GPU Drivers

**Driver Rollback** method (when System Restore is not needed):
1. Device Manager → Display Adapters → GPU → Properties → Driver tab
2. **Roll Back Driver** — reverts to previous driver version
3. Only available if Windows cached the previous driver (`C:\Windows\System32\DriverStore\FileRepository`)

**Comparison: Driver Rollback vs. System Restore**

| Aspect | Driver Rollback | System Restore |
|--------|----------------|----------------|
| Scope | Single driver only | All system files and registry |
| Personal files affected | No | No |
| Time to complete | Seconds | 10-30 minutes |
| Requires restore point | No | Yes |
| DDU (clean uninstall) needed? | No (but recommended) | No |
| Fixes registry issues? | No | Yes |
| Fixes other driver conflicts? | No | Yes |
| Can undo? | Yes (re-install new driver) | Yes (on next boot, if not Safe Mode) |

### 14.7 Enabling System Protection

System Restore requires **System Protection** to be enabled on the system drive:

```cmd
SystemPropertiesProtection.exe
```
→ Select drive → **Configure** → **Turn on system protection**
→ Set maximum disk usage (5-10% recommended)

### 14.8 Disabling System Restore

**Not recommended** for GPU troubleshooting scenarios. If necessary:
- WinRE → Command Prompt:
  ```cmd
  reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore" /v DisableSR /t REG_DWORD /d 1 /f
  ```

### 14.9 System Restore Limitations

| Limitation | Detail |
|-----------|--------|
| **Time-limited** | Restore points may be deleted after 90 days (default) or when disk space threshold is exceeded |
| **Not a backup** | Does not protect personal files — use File History or full system image backup |
| **Does not remove malware** | Malware can embed itself in user files and survive restore |
| **BitLocker issue** | May prompt for BitLocker recovery key after restore |
| **Space consumption** | Each restore point uses disk space (managed by shadow copy mechanism) |
| **Cannot fix hardware** | Software-only solution |
| **Cannot restore deleted files** | Only reverts system files to previous state |

### 14.10 Best Practices for GPU Driver Management

1. **Create a manual restore point** before every GPU driver installation
2. **Create a restore point** before enabling/disabling any registry tweaks
3. **After driver install**, verify stability before the 10-day rollback window expires
4. **Keep at least 5% of drive space** for System Restore to function
5. **Use DDU** (Display Driver Uninstaller) in Safe Mode for clean driver removal before installing new drivers
6. **Driver Rollback** (Device Manager) is the fastest recovery for single-driver issues
7. **System Restore** is the best option when multiple driver/system changes are affecting GPU

---

## 15. Windows 11 Specific GPU Issues

### 15.1 Version Summary

| Windows 11 Version | Build | WDDM | Status |
|-------------------|-------|------|--------|
| 21H2 (original) | 22000 | 3.0 | End of service |
| 22H2 | 22621 | 3.1 | End of service (Home/Pro) |
| 23H2 | 22631 | 3.1 | End of service (Home/Pro) |
| 24H2 | 26100 | 3.2 | Current |
| 25H2 | 26200 | 3.2+ | Current (2026 feature update) |
| Insider (Canary) | 27xxx | 3.3? | Preview |

### 15.2 Windows 11 23H2 GPU Issues

- **End of servicing** for Home/Pro editions (Enterprise/Education until Nov 2026)
- Anti-cheat conflicts with Radeon drivers (Faceit + RX 7600 driver corruption)
- Same WDDM version as 22H2 — no major GPU stack changes
- Added HDR10/SDR WCG support via IDD model 1.10
- Generally considered the most **stable** version for gaming

### 15.3 Windows 11 24H2 GPU Issues

**KB5074109 (January 2026 Update) — Significant GPU regressions:**

| Issue | Symptoms | Affected Hardware | Status |
|-------|----------|-------------------|--------|
| GPU deadlock | OpenGL applications crash, dxgmms2.sys failure | NVIDIA Quadro M2000M + RTX 4090 | Confirmed |
| Black screen at boot | Black screen before desktop appears | NVIDIA GPUs | Fixed in KB5074105 |
| Artifacts in games | Rectangular artifacts, graphic glitches | NVIDIA GPUs (Forza Horizon, etc.) | Under investigation |
| KERNEL_SECURITY_CHECK_FAILURE | Bugcheck 0x139 | NVIDIA (RTX 4090) | Rollback resolves |

**Multi-GPU driver load failure (Error 43):**

| Issue | Symptoms | Affected Hardware | Status |
|-------|----------|-------------------|--------|
| Radeon + Intel IGP conflict | Error 43 on dGPU when IGP enabled | AMD Radeon + Intel IGP or Aspeed BMC | Widespread |
| Nvidia + IGP conflict | Driver load failure with multiple adapters | NVIDIA 3090, 2080 Super + integrated | Observed |
| Workaround | Disable IGP in BIOS or Device Manager | — | Temporary fix |

- **AMD-specific:** Driver 25.3.1 or Canary build 27924 fixes Radeon issues
- **Workaround:** Use `wushowhide.diagcab` to block problematic updates
- **Rollback:** `wusa /uninstall /kb:5074109`

**Other 24H2 GPU notes:**
- H265 encode/decode regression with Intel iGPUs in Adobe Premiere
- Black screen issues in March 2025 builds (fixed in later cumulative updates)
- RTX 4000 and 5000 series specific driver-crash reports
- Performance improvement over 23H2 in some scenarios (Ryzen branch prediction optimizations)
- Some users report stable experience after AMD driver fix in 25.3.1+

### 15.4 Windows 11 25H2 GPU Issues

25H2 is built on the same platform as 24H2 and shares many of the same issues.

**KB5066835 (October 2025) + KB5068861 (November 2025):**

| Issue | Impact | Resolution |
|-------|--------|------------|
| Gaming performance regression | Lower FPS in some games | NVIDIA Driver 581.94 fixes |
| File Explorer/Taskbar sluggishness | General OS responsiveness | Affects Intel/AMD PCs too |
| Affected builds | 26200.6899+ | Must update GPU driver |

**KB5070311 (December 2025) — AMD GPU fixes:**
- Fixes "GPU hung" / "driver removed" crashes
- Specifically helps RX 9070 XT with Adrenalin 25.11.1
- Fixes "Unsupported graphics card detected" error (even with supported cards)
- Included in December 2025 Patch Tuesday (KB5072033)

**KB5077181 (Post-January 2026) — Ongoing issues:**
- Some AMD users still reporting massive FPS drops
- Build 26200.8117 broke Windows Sandbox for some users
- Cumulative updates continue to address regressions

### 15.5 Insider Build GPU Issues

| Channel | Build Range | Notable GPU Issues |
|---------|-------------|-------------------|
| Canary | 279xx+ | Best for AMD Radeon multi-GPU fixes (27924 works) |
| Dev | Varies | Frequent TDR changes, WDDM preview features |
| Beta | Near-release | Pre-release of cumulative update fixes |
| Release Preview | Final test | Should match RTM |

**Insider-specific risks:**
- Unstable WDDM pre-release code
- Incomplete GPU driver compatibility
- TDR parameter changes
- DWM composition changes
- GPU scheduler modifications

### 15.6 Cross-Version GPU Issues

**NVIDIA-specific:**
- Driver 555.xx series: Known WSL CUDA initialization failures
- Studio drivers recommended for stability over Game Ready drivers
- GeForce Experience/App conflicts with Windows updates
- Taskbar 60Hz flicker on some displays (persistent across versions)

**AMD-specific:**
- Adrenalin driver timeouts in Cyberpunk 2077 with Path Tracing
- Intermittent timeouts in Battlefield 6 on Ryzen AI 9 HX 370
- Roblox crashes on RX 7000 series
- Anti-Lag 2 malfunctions in CS2 on RX 9070 XT
- "Combined driver" package recommended for multi-GPU systems

**Intel-specific:**
- H265 encode/decode issues with 13th-gen iGPUs in Adobe apps
- Arc GPU driver maturity ongoing

### 15.7 KB Patch Rollback Procedures

**Method 1 — Settings:**
```
Settings → Windows Update → Update history → Uninstall updates
→ Select KB → Uninstall → Reboot
```

**Method 2 — Command Line:**
```cmd
wusa /uninstall /kb:5074109
```

**Method 3 — System Restore:**
```cmd
rstrui.exe
```
Select a restore point prior to the update.

**Method 4 — wushowhide.diagcab (to block updates):**
```
Download from Microsoft → Run → Hide problematic update
```

**Method 5 — Pause updates:**
```
Settings → Windows Update → Pause updates (up to 5 weeks)
```

### 15.8 General Windows 11 GPU Recommendations

| Recommendation | Rationale |
|---------------|-----------|
| Keep Windows updated | Cumulative updates fix regression bugs |
| Monitor KB release notes | Microsoft often documents known issues |
| Delay feature updates 2-3 months | Allow initial bugs to be ironed out |
| Use DDU for major driver upgrades | Prevents driver stack corruption |
| Create restore points before updates | Enables quick rollback |
| Consider Studio drivers over Game Ready | More stable, same performance in most games |
| Check NVIDIA/AMD release notes | Vendor documentation of known Windows issues |
| Report issues via Feedback Hub | Drives Microsoft/Vendor fixes |
| For mission-critical work, stay on 23H2 | Most stable version for GPU workloads |
| For multi-GPU systems, test 24H2/25H2 thoroughly | Known multi-adapter driver load issues |

### 15.9 Version Comparison Matrix

| Feature | 23H2 | 24H2 | 25H2 |
|---------|------|------|------|
| WDDM Version | 3.1 | 3.2 | 3.2+ |
| Multi-GPU stability | Good | Poor (Error 43 with IGP) | Improving |
| Gaming performance | Stable baseline | +5% in some titles, regressions in others | Regression in Oct-Nov 2025, fixed later |
| WSL2 GPU | Good | Good | Good |
| Windows Sandbox | Reliable | Sporadic 0x80072746 | Continuing issues |
| Security (VBS default) | On | On | On |
| Known GPU patches | N/A | KB5074105 (fixes black screen) | KB5070311 (AMD), driver 581.94 (NVIDIA) |
| Support status (Home/Pro) | End of Service | Current | Current |

---

## Appendices

### Appendix A: Useful PowerShell Commands for GPU Troubleshooting

```powershell
# Get GPU information
Get-PnpDevice -Class Display | Format-List

# Get GPU driver version
Get-WmiObject Win32_VideoController | Select-Object Name, DriverVersion, DriverDate

# Check GPU performance counters
Get-Counter -Counter "\GPU(*)\*" -SampleInterval 1 -MaxSamples 10

# Check VBS/HVCI status
Get-CimInstance -ClassName Win32_DeviceGuard -Namespace root\Microsoft\Windows\DeviceGuard

# List all loaded drivers (filter for GPU)
Get-PnpDevice -Class Display | Get-PnpDeviceDriver

# Query registry for TDR settings
Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers -Name TdrLevel,TdrDelay,TdrDdiDelay

# Check driver store for GPU drivers
pnputil /enum-devices /class Display

# Enable registry auto-backup
Set-ItemProperty -Path "HKLM:\System\CurrentControlSet\Control\Session Manager\Configuration Manager" -Name EnablePeriodicBackup -Value 1 -Type DWord

# List available WSL GPU devices
wsl nvidia-smi

# Get WSL kernel version
wsl cat /proc/version

# Hyper-V GPU status
Get-VMHostPartitionableGpu
```

### Appendix B: Registry Paths Quick Reference

```
GPU Device Class:        HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}
NVIDIA nvlddmkm:         HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm
NVIDIA NVTweak:          HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm\Global\NVTweak
NVIDIA State:            HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm\State
NVIDIA NVAPI Profiles:   HKLM\SOFTWARE\NVIDIA Corporation\Global\NvCplApi\Policies
TDR Settings:            HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers
PnP Enumeration:         HKLM\SYSTEM\CurrentControlSet\Enum\PCI
DeviceGuard/VBS:         HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard
HVCI:                    HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity
Hyper-V DDA Policies:    HKLM\SOFTWARE\Policies\Microsoft\Windows\HyperV
Sandbox vGPU:            HKLM\SOFTWARE\Policies\Microsoft\Windows\Sandbox
Driver Verifier:         HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management
Registry Auto-Backup:    HKLM\System\CurrentControlSet\Control\Session Manager\Configuration Manager
Device Install Policy:   HKLM\SOFTWARE\Policies\Microsoft\Windows\DeviceInstall\Restrictions
```

### Appendix C: Key File Paths

```
GPU Miniport (NVIDIA):   C:\Windows\System32\drivers\nvlddmkm.sys
GPU Miniport (AMD):      C:\Windows\System32\drivers\amdkmpfd.sys
GPU Miniport (Intel):    C:\Windows\System32\drivers\igdkmd64.sys
DX Graphics Kernel:      C:\Windows\System32\drivers\dxgkrnl.sys
DX Memory Manager:       C:\Windows\System32\drivers\dxgmms2.sys
TDR Watchdog:            C:\Windows\System32\drivers\watchdog.sys
Registry Hives:          C:\Windows\System32\config\
Registry Backup:         C:\Windows\System32\config\RegBack\
Minidumps:               C:\Windows\Minidump\
Full Memory Dump:        C:\Windows\Memory.dmp
Live Kernel Dumps:       C:\Windows\LiveKernelReports\WATCHDOG\
Driver Store:            C:\Windows\System32\DriverStore\FileRepository\
Crash Dumps (apps):      %LOCALAPPDATA%\CrashDumps\
GPUView:                 C:\Program Files (x86)\Windows Kits\10\Windows Performance Toolkit\gpuview\
WPT:                     C:\Program Files (x86)\Windows Kits\10\Windows Performance Toolkit\
```

### Appendix D: Bugcheck Codes Quick Reference for GPU

| Code | Name | Likely Cause | First Step |
|------|------|-------------|-----------|
| 0x116 | VIDEO_TDR_FAILURE | GPU hung, TDR timeout | Update driver, increase TdrDelay |
| 0x117 | VIDEO_TDR_TIMEOUT | TDR detected | Check GPU temps, power |
| 0x119 | VIDEO_SCHEDULER_ERROR | Scheduler internal fault | DDU driver reinstall |
| 0x10E | VIDEO_MEMORY_MGMT | VRAM issue | Run GPU memory test |
| 0x3B | SYSTEM_SERVICE_EXCEPTION | Often GPU driver fault | Check which module caused it |
| 0x1A | MEMORY_MANAGEMENT | Could be VRAM | Memtest86, GPU memory test |
| 0x50 | PAGE_FAULT_NONPAGED | GPU driver memory access | Update driver |
| 0xD1 | DRIVER_IRQL_NOT_LESS | Driver memory violation | Check with Driver Verifier |
| 0xC4 | VERIFIER_DETECTED | Driver Verifier found violation | Check verifier output |
| 0xCA | PNP_FATAL_ERROR | GPU driver install issue | Remove driver, reinstall |
| 0x159 | IOMMU_PAGE_FAULT | GPU virtualization issue | Check DDA/WSL config |

---

*This document is a living reference compiled from Microsoft documentation, NVIDIA/AMD/Intel developer resources, community knowledge, and real-world troubleshooting experience. Always refer to vendor-specific documentation for the most current information.*
