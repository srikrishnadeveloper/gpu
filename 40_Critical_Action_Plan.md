# CRITICAL: Immediate Action Plan — RTX 4050 Fix Strategy

> **Historical action plan — not current advice.** This plan mixes driver recovery, registry edits and a point-in-time software diagnosis. Later synthesis centers physical thermal/contact failure. Do not copy its registry/service procedures as a fix; read `CANONICAL_TRUTH.md` first.

## Executive Summary
Your RTX 4050 has **two problems**, not one:
1. **Thermal** (ant-damaged pads) → FIXED by pad replacement ✓
2. **Software** (nvpciflt.sys missing + buggy driver + Insider build) → STILL BROKEN

The thermal fix was necessary but NOT sufficient. The GPU BSODs on enable because of these software issues.

---

## Problem 1: nvpciflt.sys COMPLETELY MISSING

**This is the #1 priority fix.**

`nvpciflt.sys` is the NVIDIA PCI Filter driver. On Optimus laptops (like your G5 MF), it:
- Manages PCIe power states for the dGPU
- Handles GPU power-on sequencing
- Is required for the GPU to initialize its PCIe BAR space

**Your system:** No file, no registry key, no service. Completely gone.

**Why it's missing:** Likely DDU removed it and the subsequent driver install (573.22) didn't restore it because of the DCH driver model or INF mismatch.

**Fix:**
```powershell
# 1. Download ANY notebook NVIDIA driver (Game Ready or Studio)
# 2. Extract it (run installer, let it extract to C:\NVIDIA\, then cancel)
# 3. nvpciflt.sys is inside Display.Driver\ folder

# 4. Copy to system folder:
Copy-Item "C:\NVIDIA\DisplayDriver\*\Display.Driver\nvpciflt.sys" "C:\Windows\System32\drivers\nvpciflt.sys"

# 5. Register as boot-start service:
sc create nvpciflt type= kernel start= boot binPath= "system32\drivers\nvpciflt.sys"
```

---

## Problem 2: Driver 573.22 (32.0.15.7322) is Buggy

Driver 573.22 has known 0x10E BSOD issues. Dell confirmed in KB#000325268 that **driver 573.24+ fixes 0x10E/0x116 on wake**. Your exact BSOD matches this.

**Fix:** Update to:
- **First choice:** Driver 566.36 (most stable for RTX 4050, widely reported as reliable on Clevo/Gigabyte chassis)
- **Second choice:** Driver 581.94 (NVIDIA's hotfix for 25H2 performance issues)
- **Avoid 573.xx series entirely**

---

## Problem 3: Windows 11 25H2 Insider Build

Build 26200 has known NVIDIA GPU regressions:
- KB5066835: 30-50% FPS loss
- KB5074109: Black screens, artifacts, BSODs
- NVIDIA hotfix 581.94 was specifically created for 25H2 issues

**Fix:** Either leave Insider build (clean install stable Windows), or install driver 581.94+ which addresses 25H2 issues.

---

## SAFE PROCEDURE: Enable GPU Without Crashing

Do NOT click "Enable" in Device Manager — it WILL crash.

### Method A: Diagnostic Only (Rename Driver)
```powershell
# Safe Mode → CMD (Admin):
takeown /f C:\Windows\System32\drivers\nvlddmkm.sys
icacls C:\Windows\System32\drivers\nvlddmkm.sys /grant Administrators:F
ren C:\Windows\System32\drivers\nvlddmkm.sys nvlddmkm.sys.bak
# Reboot normal mode → Enable GPU in Device Manager
# → GPU detected but NVIDIA driver won't load → No crash!
# → Use RWEverything / HWInfo to probe GPU safely
```

### Method B: Proper Fix (Full Reinstall)
```
1. Download DDU + Driver 566.36
2. Boot Safe Mode → Run DDU (clean NVIDIA + restart)
3. Boot normal (OFFLINE) → Install 566.36
4. Verify nvpciflt.sys exists after install
5. Apply registry tweaks (below)
6. Enable GPU via Device Manager
```

---

## Registry Tweaks (Apply Before Enabling GPU)

```powershell
# TDR - extend to prevent false positive timeouts
reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v TdrDelay /t REG_DWORD /d 10 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v TdrDdiDelay /t REG_DWORD /d 30 /f

# Disable HAGS
reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v HwSchMode /t REG_DWORD /d 1 /f

# Disable runtime power management (prevents D3cold)
reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Power" /v EnableRuntimePowerManagement /t REG_DWORD /d 0 /f

# If nvpciflt is installed:
reg add "HKLM\SYSTEM\CurrentControlSet\Services\nvpciflt\Parameters" /v DisableGpuASPM /t REG_DWORD /d 1 /f

# Disable Fast Startup
powercfg /h off
```

---

## Step-by-Step Action Plan

| Step | Action | Expected Outcome |
|------|--------|-----------------|
| 1 | Download DDU + Driver 566.36 (offline) | Tools ready |
| 2 | Boot Safe Mode → Run DDU | Remove all NVIDIA traces |
| 3 | Reboot normal (OFFLINE) | Windows basic display |
| 4 | Install 566.36 (Custom → Clean Install) | nvpciflt.sys restored |
| 5 | Verify: `sc query nvpciflt` | Service should exist |
| 6 | Apply registry tweaks (above) | Safer GPU init |
| 7 | Disable Fast Startup | `powercfg /h off` |
| 8 | Enable GPU in Device Manager | ✅ GPU should work |
| 9 | Test: nvidia-smi, FurMark 20min | Verify stability |

---

## If STILL Fails After Above

| Scenario | Action |
|----------|--------|
| BSOD 0x10E still occurs | Try Driver 581.94 or 576.88 instead of 566.36 |
| Code 43 instead of BSOD | Check nvpciflt.sys installed correctly |
| Works briefly then crashes | Thermal paste on GPU core may need replacing |
| Still crashes on 566.36 | Clean install STABLE Windows (not Insider) — either 23H2 or 24H2 |
| Still crashes on stable Windows | Hardware issue confirmed — GPU BGA reball or motherboard replacement |
