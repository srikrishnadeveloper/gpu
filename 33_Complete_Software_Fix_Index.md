# Complete Software Fix Index — Every Possibility in One Place

> **Reference index, not an action plan.** Software and registry interventions listed here must be interpreted through `CANONICAL_TRUTH.md`; several were superseded or unsafe in this incident.

## Quick Reference: Fix Priority for Code 43 + BSOD 0x10E

| Priority | Fix | Target Problem |
|----------|-----|---------------|
| 1 | DDU + clean NVIDIA driver (Safe Mode) | Driver corruption |
| 2 | Thermal pad replacement | Overheating VRAM/VRM |
| 3 | Disable Fast Startup | Stale driver state |
| 4 | nvpciflt.sys service check | Missing filter driver |
| 5 | Stable Windows (leave Insider) | Build incompatibility |
| 6 | Disable Core Isolation / HVCI | Security blocking driver |
| 7 | Disable Hyper-V / VBS | Virtualization conflict |
| 8 | BIOS update/reset | Firmware/ACPI issues |
| 9 | SFC + DISM scan | System file corruption |
| 10 | BIOS → Force PCIe Gen3 | Link training issues |
| 11 | Clean boot (msconfig) | Third-party software |
| 12 | Registry: TdrDelay = 8 | TDR timeout |
| 13 | Registry: DisableRuntimePM | D3cold state corruption |
| 14 | Linux Live USB test | Cross-platform diagnosis |
| 15 | Clean Windows install (stable) | Definitive test |

## Index of All Software Fixes by Category

### A. Driver Fixes (files 09, 13, 23)
- DDU in Safe Mode
- Clean NVIDIA driver install
- Studio vs Game Ready driver
- Older/newer driver version
- OEM vs NVIDIA.com driver
- DCH vs Standard driver
- Manual driver install from extracted .inf
- Driver store cleanup (pnputil)
- nvpciflt.sys service restore

### B. Windows System Fixes (files 15, 26, 30)
- SFC + DISM scan
- Windows Update repair
- In-place upgrade repair
- Reset this PC (keep files)
- Clean install Windows
- Leave Insider Program
- Roll back feature update
- Block driver updates (GP/registry)

### C. Registry Fixes (files 20, 31)
- TdrDelay increase
- Disable Runtime Power Management
- Disable GPU ASPM
- Disable Dynamic P-states
- Power Management Mode = Max Performance
- Disable HAGS
- Disable Fast Startup
- Clear NVIDIA registry remnants

### D. Power Management (files 19, 22)
- Power Plan → High Performance
- PCIe ASPM → Off
- Disable USB selective suspend
- Test on AC power only
- MSI Afterburner power limit reduction
- Force GPU to stay in D0

### E. Virtualization (file 25)
- Disable Hyper-V
- Disable VBS
- Disable Core Isolation/HVCI
- Disable Credential Guard
- Disable Virtualization in BIOS
- eGPU nvidia-error43-fixer

### F. BIOS/UEFI (files 08, 27)
- Reset to optimized defaults
- Update BIOS (latest for G5 MF)
- CSM on/off toggle
- PCIe Gen force
- GPU Mode: Discrete
- ReBAR on/off toggle
- Secure Boot on/off toggle
- EC reset

### G. Third-Party Software (file 28)
- Clean boot (msconfig)
- Uninstall Gigabyte Control Center
- Disable Nahimic Audio
- Uninstall MSI Afterburner/RTSS
- Disable all overlays
- Uninstall RGB software
- Add AV exclusions for NVIDIA

### H. Runtime/API Fixes (files 21, 29)
- DirectX Runtime repair
- Vulkan Runtime repair
- Clear all GPU caches
- Enable/disable HAGS
- Graphics Tools feature install

### I. Debugging (files 31, 32)
- Event Viewer GPU log analysis
- WinDbg crash dump analysis
- Driver Verifier for NVIDIA drivers
- ETW GPU tracing
- GPUView performance analysis
- Boot logging for driver loading
- Driver Load Order analysis

### J. Cross-Platform Confirmation (file 16)
- Linux Live USB boot
- Test GPU with nvidia-smi on Linux
- Verify GPU appears in lspci
- Dmesg Xid error analysis

## Diagnostic Decision Tree

```
GPU Not Working / Code 43 / BSOD 0x10E
│
├─ Boot Linux Live USB → GPU works?
│  ├─ YES → 100% Windows software issue
│  └─ NO  → Hardware likely (see hardware docs)
│
├─ DDU + Clean Driver → Fixed?
│  ├─ YES → Driver corruption confirmed
│  └─ NO  → Go deeper
│
├─ Clean Boot (msconfig) → Fixed?
│  ├─ YES → Find conflicting service/startup
│  └─ NO  → Go deeper
│
├─ Disable Core Isolation + VBS → Fixed?
│  ├─ YES → Virtualization blocking driver
│  └─ NO  → Go deeper
│
├─ Disable Fast Startup → Fixed?
│  ├─ YES → Hybrid shutdown issue
│  └─ NO  → Go deeper
│
├─ Registry TdrDelay = 8 → Fixed?
│  ├─ YES → TDR timeout too short
│  └─ NO  → Go deeper
│
├─ BIOS Reset + PCIe Gen3 → Fixed?
│  ├─ YES → Firmware/Power issue
│  └─ NO  → Go deeper
│
├─ Disable Runtime PM + ASPM → Fixed?
│  ├─ YES → D3cold transition failure
│  └─ NO  → Go deeper
│
├─ Stable Windows Clean Install → Fixed?
│  ├─ YES → OS build issue confirmed
│  └─ NO  → Thermal/hardware likely
│
└─ Thermal pad replacement → Fixed ✓
   (Your actual fix!)
```

## Summary: What to Try in Order (After Thermal Fix)

1. **nvidia-smi** → verify GPU detected
2. **Device Manager** → no Code 43
3. **FurMark 15-20 min** → stability check
4. **Game test** → real workload
5. Apply registry tweaks for stability:
   - TdrDelay = 8
   - DisableRuntimePM = 0
   - DisableGpuASPM = 1
   - PowerManagementMode = 2
6. Block Windows Update from replacing driver
7. Keep stable Windows build (avoid Insider)
8. Maintain thermal pads annually
