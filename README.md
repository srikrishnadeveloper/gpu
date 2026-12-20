# GPU / Gigabyte G5 MF Repair Knowledge Base

A safety-first forensic archive for diagnosing and repairing a **Gigabyte G5 MF / RTX 4050 failure involving Windows Code 43 and `VIDEO_MEMORY_MANAGEMENT_INTERNAL` (`0x10E`) bluescreens**.

This repository is not a generic GPU troubleshooting blog. It is a real incident archive: correct observations, wrong turns, risky experiments, forensic evidence, and the final physical-repair synthesis are preserved together.

## Start here

**Read [`CANONICAL_TRUTH.md`](CANONICAL_TRUTH.md) first.** It separates verified observations, strongest inference, contributing factors, superseded hypotheses, and unresolved uncertainty.

Current best-supported conclusion in one sentence: **the GPU was probably not dead; ant-damaged thermal interface material and compromised GPU/VRAM/VRM thermal contact were the dominant final cause, while driver/power-state evidence were important diagnostic layers but not safe final repair advice.**

## Choose the right path

| I want to… | Read this first | Then |
|---|---|---|
| Understand what finally happened | [`CANONICAL_TRUTH.md`](CANONICAL_TRUTH.md) | [`00_Summary.md`](00_Summary.md), [`02_Root_Cause_Analysis.md`](02_Root_Cause_Analysis.md), [`39_Master_Categorized_Index.md`](39_Master_Categorized_Index.md) |
| Follow the incident chronology | [`03_Timeline_Recovery.md`](03_Timeline_Recovery.md) | [`FULL_FORENSIC_DOCUMENT.md`](FULL_FORENSIC_DOCUMENT.md) as a historical snapshot |
| Safely inspect/repair similar thermal damage | [`HOME_HARDWARE_FIX_GUIDE.md`](HOME_HARDWARE_FIX_GUIDE.md) | [`11_Thermal_Pad_Guide.md`](11_Thermal_Pad_Guide.md) |
| Understand the two error signatures | [`09_Code_43_Deep_Dive.md`](09_Code_43_Deep_Dive.md) | [`10_BSOD_0x10E_Complete_Guide.md`](10_BSOD_0x10E_Complete_Guide.md) |
| Browse general reference material | [`06_All_Possible_Problems.md`](06_All_Possible_Problems.md) | numbered guides `07`–`38` |
| Inspect the disagreement between hypotheses | [`CANONICAL_TRUTH.md`](CANONICAL_TRUTH.md) | historical banners in `VALIDATED_PATH.md`, `FAULT_BOUNDARY_SUMMARY.md`, `40_Critical_Action_Plan.md`, `41_Fix_Success_Summary.md` |

## Critical safety boundary

The root-level scripts `fix_d3cold_wake.ps1` and `fix_gpu_registry_postboot.ps1` are **archived dangerous artifacts, not fixes**. They belong to a superseded registry/power intervention path associated with a severe boot failure. They are intentionally disabled and must not be re-enabled as advice.

Likewise, general reference documents may mention registry keys for educational completeness. That does **not** mean those edits are the validated repair for this incident.

`tools/install_nv_safe.ps1` is a narrower Windows-only troubleshooting helper, not a universal repair. It now refuses non-Windows execution, validates the NVIDIA installer's Authenticode signature before any system mutation, treats undocumented NVIDIA installer exit codes as failure, and intentionally does **not** claim the GPU is repaired before reboot/post-install validation.

## Reading order for the incident report

| # | File | Purpose |
|---|------|---------|
| 00 | [`00_Summary.md`](00_Summary.md) | Executive summary of the final repair synthesis |
| 01 | [`01_Symptoms_Observed.md`](01_Symptoms_Observed.md) | Failure symptoms as first observed |
| 02 | [`02_Root_Cause_Analysis.md`](02_Root_Cause_Analysis.md) | Why hardware/thermal failure became the strongest explanation |
| 03 | [`03_Timeline_Recovery.md`](03_Timeline_Recovery.md) | Condensed recovery chronology |
| 04 | [`04_Cost_Analysis.md`](04_Cost_Analysis.md) | Repair-versus-replace cost context |
| 05 | [`05_Lessons_Learned.md`](05_Lessons_Learned.md) | Process lessons and prevention |

## Reference atlas

| Range | Theme |
|---|---|
| `06`–`08` | Candidate faults, software repairs, Gigabyte-specific issues |
| `09`–`10` | Code 43 and `0x10E` deep dives |
| `11`–`12` | Thermal pads and board-level repair context |
| `13`–`17` | Drivers, diagnostic tools, Windows/Linux testing, maintenance |
| `18`–`20` | vBIOS, power delivery, registry internals |
| `21`–`33` | WDDM/D3D, power management, ACPI/firmware, virtualization, update/PnP, runtime, debugging, software-fix index |
| `34`–`39` | Probability analyses and the master categorized index |
| `40`–`42` | Historical action/success/savepoint artifacts — read through the canonical truth layer |

Supplementary entry points: [`SHARED_GROUND_TRUTH.md`](SHARED_GROUND_TRUTH.md), [`CURRENT_STATUS_AND_FIX.md`](CURRENT_STATUS_AND_FIX.md), [`HOME_HARDWARE_FIX_GUIDE.md`](HOME_HARDWARE_FIX_GUIDE.md), [`FULL_FORENSIC_DOCUMENT.md`](FULL_FORENSIC_DOCUMENT.md), plus logs, registry exports and backup material.

## Archive integrity

Run `python3 tools/verify_archive.py` after editing. The check verifies that the canonical truth layer stays prominent, superseded documents keep visible warnings, dangerous scripts remain inert before mutation logic, the savepoint evidence remains inspectable, and root Markdown links resolve.

## Physical-repair warning

Board and heatsink work can permanently damage a laptop. Power off, unplug, disconnect the battery before internal work, use ESD-safe handling, photograph every step, keep track of screws, use correct thermal pad thickness, and do not attempt reball/reflow work without proper equipment and experience.

## License

Personal documentation — use at your own discretion and risk.
