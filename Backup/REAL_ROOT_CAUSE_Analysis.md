# The Real Story — Did the "Don't Let GPU Sleep" Workaround Actually Work?

> Built from the full chat transcripts (`ALL_GPU_CHATS_COMBINED.txt`, `full_chat_export.json`), the forensic docs, and the post-incident recovery log (`after first opencode d3 fix...restore.md.txt`).

---

## SHORT ANSWER

**No — the "keep the GPU awake / disable D3Cold" workaround did NOT fix the GPU. It actually made things worse (it broke Windows boot). The thing that actually brought the GPU back to life was replacing the ant-eaten thermal pads.**

The D3Cold "hardware wake failure" was a **theory**, never proven. The real fault was **thermal/physical** (bad thermal contact + ant corrosion), not a power-state software bug.

---

## 1. The Two Competing Theories

| | Theory A: D3Cold Wake Failure (software workaround) | Theory B: Thermal / Physical Damage |
|---|---|---|
| **Source** | OpenCode AI agent (forensic docs 09, FAULT_BOUNDARY_SUMMARY) | Second AI + actual repair (00, 03 timeline) |
| **Claim** | GPU silicon is fine; it just can't wake from D3Cold power-off. Fix = never let it sleep. | GPU fails because ant-damaged thermal pads cause poor contact / overheating on VRAM/VRM. |
| **Proposed fix** | Registry hacks + keep-awake polling (`fix_d3cold_wake.ps1`) | Replace thermal pads, clean corrosion |
| **Outcome** | ❌ Broke Windows boot (INACCESSIBLE_BOOT_DEVICE). Required System Restore. GPU still broken after. | ✅ GPU immediately worked. FurMark ran under load (the exact thing that used to BSOD). |

## 2. What Actually Happened (Chronological Truth)

1. **GPU dead 6+ months** — Code 43 + BSOD 0x10E. Survived a fresh Windows install (rules out simple driver corruption).
2. **OpenCode forensic phase** — agent ran D3D tests *while keeping GPU awake with `nvidia-smi`*, all passed. When polling stopped → Code 43 returned. Agent concluded "D3Cold→D0 wake failure, hardware-level."
3. **Critical logic flaw** — the tests only passed *because* the GPU was constantly poked. The agent interpreted "fails when left alone" as a power-state bug. But that same pattern is **exactly what intermittent thermal/contact faults look like.**
4. **The workaround backfired** — `fix_d3cold_wake.ps1` set `PlatformAoAcOverride=0` plus aggressive registry edits. After reboot → **INACCESSIBLE_BOOT_DEVICE**, Windows wouldn't boot. Hours lost in WinRE / DISM / SFC. **System Restore** was the only thing that recovered the PC.
5. **Second AI pushed back** (in the recovery log) — explicitly stated the root cause was **NOT proven**:
   - High confidence: power-state transitions *involved*
   - Medium confidence: D3Cold *specifically* involved
   - Low confidence: corroded MOSFETs / BGA / VRM
6. **The actual fix** — user replaced the ant-damaged thermal pads (done as a cleaning step, not even expecting it to fix the GPU). **GPU immediately came back to life.** FurMark detected it, clocks boosted 690→1096 MHz, VRAM allocated, temps reported, OpenGL rendered — **all under sustained 3D load, the exact condition that previously caused instant BSOD.**

## 3. Why the Workaround Was a Red Herring

- **It treated a symptom, not the cause.** Preventing sleep can't fix bad physical contact — it just avoids one trigger.
- **The "wake failure" was misdiagnosed thermal flakiness.** A GPU with marginal thermal contact / corroded power delivery behaves intermittently: fine when warm & active, fails when it cools/idles or when load spikes. That mimics a "wake" problem.
- **It was actively dangerous.** The registry/power edits bricked the boot. The most invasive "fix" caused the worst outcome.
- **It never actually ran cleanly** — the script couldn't even find the GPU registry key (`Using default 0000... key does not exist`) because the GPU had been removed via pnputil. Half the fix silently no-op'd.

## 4. What the Evidence Actually Proves

- **The GPU silicon is fundamentally OK** — it renders 3D under load after the pad replacement.
- **The fault was physical/thermal** — ant formic-acid corrosion + degraded/eaten thermal pads causing poor contact on VRAM/VRM and likely overheating at the power-delivery stage.
- **Software was never the root cause** — fresh Windows install didn't fix it; 3 driver versions all failed; only the physical repair worked.

## 5. Honest Confidence Levels (post-repair)

| Statement | Confidence |
|---|---|
| Thermal pad / physical contact was the real root cause | **70–85%** |
| Some residual hardware risk remains (corrosion can progress) | **15–30%** |
| D3Cold software workaround was the actual fix | **~0% (disproven — it broke boot)** |

## 6. What To Do Now (for stable gaming + local LLM)

1. **Do NOT re-run `fix_d3cold_wake.ps1` or set `PlatformAoAcOverride=0`.** That is what broke your boot. Keep it disabled.
2. **Keep the new thermal pads** and verify temps under load (FurMark/HWiNFO): target core < 80 °C, VRAM < 90 °C.
3. **Clean driver baseline:** DDU in Safe Mode → install stable NVIDIA driver (Display.Driver only) on a **stable** Windows build (not Insider).
4. **Create a restore point named `GPU_WORKING_BASELINE`** right now (you already learned System Restore saves you).
5. **Stress validate:** 15-min FurMark, a real game, and a local LLM run (Ollama/LM Studio) with `nvidia-smi -l 1`. Then leave idle 10 min and re-launch — if it survives idle, the "D3Cold" theory is fully dead and you're stable.
6. **Watch for recurrence:** if instability returns weeks later, suspect **progressing ant corrosion** → 99% isopropyl clean of VRM area + inspect under magnification. That's the real hardware path, not registry hacks.

---
*Generated by Cascade, Jun 2026 — reconstructed from the full backup transcripts.*
