# RTX 4050 (Gigabyte G5 MF) — GPU Recovery Summary

## The Problem
- RTX 4050 stopped working for **6+ months**
- Symptoms: **Code 43** in Device Manager, **BSOD 0x10E** (VIDEO_MEMORY_MANAGEMENT_INTERNAL)
- Survived a **fresh Windows install** — ruled out simple driver corruption
- **No TDR events** (nvlddmkm stopped responding) — failure happened at initialization, not during runtime
- An early checkpoint used **Windows 11 Insider Preview Build 26300**; later checkpoints verified retail/stable Windows, so Insider status is a superseded contributor rather than the final root cause

## Initial Diagnosis (Before Fix)
| Cause | Likelihood |
|---|---|
| Hardware fault (GPU/VRAM/power) | High |
| Insider Build incompatibility | Medium |
| Missing nvpciflt service | Medium-Low |
| Simple driver corruption | Low |

## The Fix
- **Replaced thermal pads** (originals were eaten by ants)
- Immediately after replacement, GPU started working again
- FurMark detected the RTX 4050, allocated VRAM, reported VRAM temperature, and ran OpenGL workloads

## Updated Diagnosis (After Fix)
| Cause | Likelihood |
|---|---|
| Thermal pad contact / overheating issue | 70-80% |
| Hardware fault | 20-30% |

## Key Takeaway
The GPU wasn't dead — it was likely failing to initialize due to **poor thermal contact** (ant-damaged thermal pads causing VRAM/power stage overheating). Once proper thermal pads were installed, the GPU resumed normal operation.
