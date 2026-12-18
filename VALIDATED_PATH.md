# Validated Recovery Path — RTX 4050 Code 43

> **Superseded pre-repair hypothesis — do not follow as a repair procedure.** This document validated a D3Cold/keep-awake intervention before the final physical-repair synthesis. Its registry plan is archived history, not current advice. Read `CANONICAL_TRUTH.md` first.

**Based on:** 4 parallel research agents validating the proposed path  
**Date:** 2026-06-16  
**Status:** Path validated with 5 adjustments

---

## Root Cause (Confirmed — High Confidence ~85%)

Hardware-level D3Cold→D0 wake failure. NVIDIA GPU (AD107) on Gigabyte G5 MF fails `DdiMapCpuHostAperture` during `DxgkDdiStartDevice` when transitioning from complete power-off (D3Cold) to active (D0). All D3D11/D3D12/tests pass when GPU is kept awake. Failure is deterministic (100% reproducible), driver-independent (3 versions tested), and consistent with ant-damaged VRM/BGA from formic acid corrosion.

---

## The Original Proposed Path

1. Create restore point → recover GPU from Code 43 → apply D3Cold registry fixes → keep-awake task → test

## Validated Path (With Adjustments)

### The path is correct, BUT these 5 adjustments are needed:

1. **Skip `pnputil /delete-driver`** — it gave incomplete results before; go straight to **DDU in Safe Mode**
2. **Add EC reset** before recovery (2.5 min power button hold, no AC/battery)
3. **Add TdrDelay=10 + TdrDdiDelay=10** to the registry fix set (prevent false TDRs)
4. **Use D3D11 persistent device** instead of (or as backup to) nvidia-smi polling — more reliable, lower overhead
5. **Backup registry keys manually** before any changes — System Restore is broken and cannot be relied on

---

## Step-by-Step Validated Plan

### Phase 0: Backup (before touching anything)
1. Export GPU device registry: `reg export "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}" C:\Backup\nvidia_class.reg`
2. Export nvlddmkm service: `reg export "HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm" C:\Backup\nvlddmkm.reg`
3. Export GraphicsDrivers: `reg export "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" C:\Backup\graphicsdrivers.reg`
4. Export current driver: `pnputil /export-driver oem69.inf C:\Backup\gpu_driver\`
5. Save the .reg and .ps1 fix files to removable media

### Phase 1: GPU Recovery from Code 43
**Sequence (least → most invasive):**
1. **EC reset**: Shutdown → unplug AC → remove battery → hold power button 2.5 min → reconnect → boot
2. **Device Manager uninstall**: Uninstall device (uncheck "Delete driver") → scan for hardware changes
3. If still Code 43: **DDU in Safe Mode** (v18.1.5.2+) → clean install 596.36 with `-s -n Display.Driver` only

### Phase 2: Apply D3Cold Prevention (once GPU is working)
Apply through registry only — no boot-affecting keys:
- `D3ColdSupported=0` per-device params
- `EnableRuntimePowerManagement=0`
- `EnableUlps=0`
- `PowerMizerLevel=0` (Prefer Maximum Performance)
- `DisableDynamicPstate=1`
- `HwSchMode=2` (HAGS)
- `TdrDelay=10`, `TdrDdiDelay=10` (extended TDR timeout)
- PCIe ASPM off via `powercfg`

### Phase 3: Keep-Awake Mechanism
**Primary:** D3D11 persistent device (hold reference, no rendering) — best reliability, lowest overhead  
**Backup:** `nvidia-smi` every 15-30s via scheduled task if D3D approach is insufficient  
**Tertiary:** Windows Graphics Settings → High Performance for the keep-awake process

### Phase 4: Testing (progressive)
1. `nvidia-smi` queries (driver loaded)
2. Lightweight D3D11 device creation + immediate Present
3. Sustained 3D workload (FurMark or equivalent) for 30+ seconds
4. Idle for 2-3 minutes → verify GPU does NOT enter Code 43 (D3Cold prevented)
5. Extended idle test (30+ minutes) with periodic wake checks

---

## Validation Results Summary

| Question | Verdict | Confidence |
|----------|---------|-----------|
| Is Code 43 still D3Cold→D0 wake failure after System Restore? | **Yes** — System Restore just removed the protections; hardware fault unchanged | High |
| Is the recovery sequence correct? | **Mostly** — needs EC reset first, skip pnputil, go to DDU | Medium |
| Are registry tweaks safe to write while GPU is in Code 43? | **Yes** — safe, no boot-critical values | High |
| Is the keep-awake approach correct? | **Yes** — D3D11 persistent device is best; nvidia-smi is acceptable backup | High |
| Is this hardware damage (not driver)? | **~85% confident** — 3 driver versions, deterministic failure, ant history | High |
| Is DDU the definitive software fix? | **Yes** — 70-80% success for Code 43 if driver-related | High |
| Are there alternatives to keep-awake? | **No** — registry alone can be bypassed by firmware; keep-awake is needed | High |
| Risk of keep-awake failure mid-session? | **Low** — Code 43 recoverable, no data loss from GPU alone | High |

---

## Risks Noted
1. D3D11 persistent device uses ~5 MB VRAM + minimal CPU — negligible
2. Keep-awake failure → Code 43 → `pnputil /restart-device` or reboot → recoverable
3. Corrosion progression continues even with software workaround — monitor GPU temps
4. Thermal pad deterioration — keep VRM temps below 85°C, GPU hotspot below 95°C
5. Software workaround is temporary; hardware repair (ultrasonic cleaning) is the permanent fix
