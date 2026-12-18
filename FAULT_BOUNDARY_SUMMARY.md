# GPU Fault Boundary Analysis — Summary

> **Historical fault-boundary snapshot — interpretation superseded.** The D3Cold observations may remain useful evidence, but this document is not the final root-cause synthesis and must not be used to justify registry/power hacks. Read `CANONICAL_TRUTH.md` first.

## Root Cause Identified: D3Cold→D0 Wake Failure

**The NVIDIA GeForce RTX 4050 Laptop GPU fails to wake from D3Cold (complete power-off) state.**

### Detailed Findings

1. **GPU works perfectly when awake**: All D3D11, D3D12, swap chain, Present, staging buffer, 
   CPU Host Aperture, and shader tests pass with automatic clocks when the GPU is kept active.

2. **GPU fails after idle → D3Cold → wake cycle**: When the GPU enters D3Cold (complete power-off 
   after a period of inactivity), it cannot successfully re-initialize. This manifests as:
   - CM_PROB_FAILED_POST_START (Code 43) in Device Manager
   - BSOD 0x10E (VIDEO_TDR_FAILURE) param 0x2d (VIDEO_DRIVER_DEBUG_REPORT)
   - The failure is: DdiMapCpuHostAperture during GPU start

3. **Clock/Power state independence**: The failure is NOT related to specific clock speeds 
   or power states. The GPU works at ALL clock speeds (210-3105 MHz graphics, 405-8001 MHz memory) 
   as long as it was successfully initialized.

4. **Not driver-specific**: The same failure occurs across 3 driver versions (566.36, 576.02, 596.36), 
   confirming a hardware-level issue.

### Test Results (with GPU kept awake)

| Test | Result |
|------|--------|
| D3D11 Device Creation | PASS |
| D3D11 1920x1080 Swap Chain + 200 Present | PASS |
| D3D11 1 MB Staging Buffer CPU Write/Read | PASS |
| D3D11 16 MB Staging Write+Readback | PASS |
| D3D11 64 MB Dynamic Buffer (WriteDiscard) | PASS |
| D3D12 Device Creation | PASS |
| HLSL Shader Compilation | PASS |
| Clock Lock (210 MHz) | PASS |
| Clock Lock (1500 MHz) | PASS |
| Automatic Clocks | PASS |

### Likely Hardware Causes

1. **Ant-damaged VRM/MOSFET** — The ant infestation damaged thermal pads; corrosion/debris 
   on power delivery components causes voltage droop or timing issues during cold start
2. **Bad solder joint** — GPU package BGA or power component solder joint has micro-crack 
   that opens when thermally cycled (cold→hot transition)
3. **vBIOS corruption** — vBIOS has CRC error or corrupted power table that only manifests 
   during full re-initialization
4. **PCIe link training failure** — PCIe root port fails to link-train at Gen4 speed after 
   D3Cold, and fallback mechanism is broken

### Recommended Fix Paths

1. **Keep GPU awake** (software workaround): Use a lightweight process that periodically 
   accesses the GPU (e.g., nvidia-smi polling every 30s) to prevent D3Cold entry
2. **Disable GPU power saving**: Set NVIDIA Power Management to "Prefer Maximum Performance" 
   in NVIDIA Control Panel for all applications
3. **Disable RTX 4050 completely**: Fall back to Intel UHD Graphics for all tasks
4. **Hardware repair**: Replace damaged VRM components, reflow GPU, or replace motherboard
