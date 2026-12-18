# Canonical truth — RTX 4050 / Gigabyte G5 MF incident

This is the current interpretive layer for the archive. Read it before any older hypothesis, action plan, or script. It deliberately separates **observed fact** from **inference** because the repository contains real evidence, real wrong turns, and some point-in-time documents that contradict each other.

## Current best-supported conclusion

The most consistent final explanation is **thermal/physical initialization failure**, probably centered on ant-damaged thermal interface material around the GPU/VRAM/VRM area. In plain language: the GPU was probably not electrically dead; it was failing early initialization or memory/aperture setup because heat transfer and physical contact were compromised.

Thermal-pad replacement is the strongest candidate for the decisive repair because the final archive reports that the GPU became detectable and workload-capable immediately after that physical intervention. That temporal correlation is meaningful, but it is not the same as a controlled single-variable experiment.

## Evidence hierarchy

| Status | Claim | Evidence quality |
|---|---|---|
| Established observation | Code 43 and `VIDEO_MEMORY_MANAGEMENT_INTERNAL` (`0x10E`) occurred around GPU initialization/access. | Repeated symptoms, forensic notes, WinDbg-oriented documents |
| Established observation | Ordinary driver/software repair attempts did not produce a durable explanation by themselves. | Fresh-install and driver-history notes |
| Established observation | No ordinary runtime TDR pattern was the center of the failure. | Symptom/RCA notes |
| Established observation | `fix_d3cold_wake.ps1` / aggressive registry-power edits were followed by a severe boot failure and are unsafe as advice. | `SHARED_GROUND_TRUTH.md`, backup postmortem notes |
| Strong inference | Ant-damaged thermal pads and poor thermal contact were the dominant final cause. | Final summary, master causal index, post-repair functional evidence |
| Plausible contributor | VRAM/VRM heating or thermal-protection behavior caused initialization to fail before normal runtime. | Consistent mechanism, but not directly instrumented at the exact failure instant |
| Plausible contributor | Ant corrosion/debris, EC state, battery removal, driver-store damage, or driver servicing may have changed the system state around the same period. | Possible confounders; exact causal weight unresolved |
| Superseded hypothesis | Pure Windows/driver corruption was sufficient to explain the incident. | Weakened by clean-install persistence and physical-repair correlation |
| Superseded hypothesis | Windows Insider status alone was the root cause. | Later notes verify a retail/stable installation at one checkpoint |
| Superseded hypothesis | Missing `nvpciflt.sys` alone was the root cause. | It may have been a real service/driver defect at one checkpoint, but the archive no longer supports it as the final singular cause |
| Superseded as repair advice | D3Cold/keep-awake registry prevention was a safe validated fix. | Rejected: the aggressive implementation broke boot and the final repair path was physical |

## Why the archive looks contradictory

The investigation moved through overlapping layers:

1. **A real driver/service layer existed at some checkpoints.** Documents such as `40_Critical_Action_Plan.md` and `41_Fix_Success_Summary.md` describe missing NVIDIA components, driver-store damage, and a driver release that appeared to restore operation at that time.
2. **A real power-transition hypothesis existed.** `FAULT_BOUNDARY_SUMMARY.md`, `VALIDATED_PATH.md`, and parts of `FULL_FORENSIC_DOCUMENT.md` describe D3Cold-to-D0 failures and aperture-mapping evidence.
3. **The final synthesis is physical/thermal.** `00_Summary.md`, `02_Root_Cause_Analysis.md`, and `39_Master_Categorized_Index.md` place ant-damaged thermal pads at the center.

Those documents should not be flattened into one false certainty. The responsible reading is: driver and power-state evidence were important diagnostic layers, but the final best-supported repair mechanism was physical thermal/contact restoration. The exact contribution of EC resets, driver changes, and corrosion cleanup remains uncertain.

## What is safe to take away

1. Do **not** treat Code 43 as automatically a dead GPU.
2. Do **not** treat `0x10E` as proof of one universal cause; decode parameters and context.
3. Do **not** copy aggressive registry/power scripts from this archive.
4. Exhaust reversible, boring checks first: driver installation state, Windows build, Device Manager status, dump evidence, temperatures, and power/firmware settings.
5. If opening the machine, follow the safety-first physical guide in `HOME_HARDWARE_FIX_GUIDE.md`: power off, unplug, disconnect battery, use ESD care, photograph disassembly, use correct thermal material thickness, and stop before board-level work unless qualified.
6. If symptoms return after thermal service, prioritize corrosion inspection and professional board-level diagnosis rather than more registry escalation.

## Archived dangerous artifacts

`fix_d3cold_wake.ps1` and `fix_gpu_registry_postboot.ps1` are preserved only as evidence of the failed intervention path. They are intentionally disabled in the repository. Do not bypass that guard.

## Remaining uncertainty

- The exact minute-by-minute chronology across driver recovery, Windows reinstall, EC/battery reset, thermal-pad replacement, and final validation is not perfectly reconstructed in the archive.
- It is not proven whether thermal pads alone were sufficient or whether battery/EC reset and driver servicing were necessary contributors.
- Long-term recurrence risk depends on corrosion progression, thermal cycling, and solder/joint health; those cannot be excluded by a short successful run.

This uncertainty is a feature of honest forensic documentation, not a defect to hide.
