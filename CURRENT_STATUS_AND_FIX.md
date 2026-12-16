# RTX 4050 — Live Status & The Clean Fix (Jun 16, 2026)

> **Historical checkpoint:** this document captures the pre-repair software/driver diagnosis. For the final thermal-pad resolution, read `00_Summary.md` and `39_Master_Categorized_Index.md` first.

> Diagnosed live from your PC via PowerShell. No guesswork.

---

## Live Diagnosis (RE-VERIFIED FRESH — old docs were stale)

> The user reinstalled Windows via ISO on **13-Jun-2026**. The old forensic notes that said "Insider Preview" are OUTDATED. Verified facts below.

| Item | Value | Meaning |
|---|---|---|
| **RTX 4050 status** | `Error — CM_PROB_FAILED_POST_START` (Code 43) | Not usable right now |
| **Installed driver** | `32.0.15.6636` = **566.36** | Failing on this setup |
| **Windows** | **Retail Windows 11 Home 25H2, Build 26200.8037** | **STABLE channel — NOT Insider** (re-checked: not enrolled) |
| **OS install date** | **13-Jun-2026** (~3 days ago, fresh ISO) | Clean OS — rules out OS corruption |
| **Intel UHD** | OK | This is what's drawing your screen now |
| **Local installers** | only `566.36` in `tools/` | Need a newer/correct driver |

**Conclusions (updated):**
1. **"Insider build incompatibility" theory is DEAD** — you're on clean, stable retail 25H2.
2. **A fresh Windows install did NOT clear Code 43** → it's not OS corruption. The **566.36 driver is failing** on this hardware/OS.
3. Fix = clean-install the **latest** NVIDIA driver. If even the latest driver still Code 43s on a clean OS, that points back toward residual **hardware** (thermal/corrosion) and we re-open that path.

**Fix = install a compatible driver cleanly. No registry hacks. Do NOT re-run `fix_d3cold_wake.ps1`.**

---

## THE PLAN — Easy Route (recommended, ~15 min, no Safe Mode)

### Step 1 — Download a compatible driver
Pick ONE:
- **Easiest:** Install the **NVIDIA App** → it auto-detects your RTX 4050 and installs the correct latest driver.
  - https://www.nvidia.com/en-us/software/nvidia-app/
- **Manual:** Go to https://www.nvidia.com/en-us/drivers/ → select:
  - Product Type: **GeForce** | Series: **RTX 40 Series (Notebooks)** | Product: **RTX 4050 Laptop GPU** | OS: **Windows 11** → Download the latest **Game Ready** driver.

### Step 2 — Clean install (this replaces DDU for most cases)
1. Run the downloaded installer.
2. Choose **Custom (Advanced)**.
3. **✅ Tick "Perform a clean installation."** ← important, wipes the broken 566.36 state.
4. You only need **Graphics Driver** (+ PhysX). Uncheck GeForce Experience if you want it minimal.
5. Let it finish **without interrupting** (last time an interrupted installer caused the regression).
6. Reboot.

### Step 3 — Tell me when it's done
I'll re-check via terminal: confirm Code 43 is gone, `nvidia-smi` works, and the GPU is on the new driver.

---

## IF the Easy Route fails → Definitive Route (DDU, ~30 min)

1. Download **DDU** (Display Driver Uninstaller) from Guru3D + the new driver (keep both ready).
2. Boot into **Safe Mode** (I'll give exact steps when needed).
3. Run DDU → **Clean and restart**.
4. Back in normal mode → install the new driver (Display driver only).
5. Reboot, then I validate.

> ⚠️ Before Safe Mode: know your Windows **password** (Hello PIN may not work in Safe Mode on 25H2).

---

## After it works — validate stability (I'll run these)
1. `nvidia-smi` shows the GPU.
2. 15-min FurMark — temps core < 80 °C, VRAM < 90 °C.
3. A real game + a local LLM (Ollama/LM Studio) with `nvidia-smi -l 1`.
4. **Leave idle 10 min, then relaunch** — if it survives, the "D3Cold" theory is fully dead and you're stable.

---

## Biggest reliability upgrade (optional, later)
At this checkpoint the machine had already been verified as retail/stable Windows rather than an active Insider flight, so changing Windows channel was no longer the primary lever. The decisive next checks were driver-clean installation, dump analysis and then hardware thermal repair.

---
*Live-diagnosed by Cascade, Jun 16 2026.*
