# GPU / Gigabyte G5 MF Repair Knowledge Base

A structured, end-to-end record of diagnosing and repairing a **GPU fault (Windows Code 43 + BSOD `0x10E`) on a Gigabyte G5 MF** laptop. Every stage — from first symptoms to board-level repair — is written up as its own document.

When the GPU started throwing Code 43 and `VIDEO_MEMORY_MANAGEMENT_INTERNAL` (`0x10E`) bluescreens, this repo was used to track the investigation: what was observed, how the root cause was isolated, which fixes were attempted, and what actually worked.

## Reading order

| # | File | Description |
|---|------|-------------|
| 00 | `00_Summary.md` | Executive summary of the whole case |
| 01 | `01_Symptoms_Observed.md` | The failures as they first appeared |
| 02 | `02_Root_Cause_Analysis.md` | Isolation and root-cause reasoning |
| 03 | `03_Timeline_Recovery.md` | Chronological recovery log |
| 04 | `04_Cost_Analysis.md` | Repair vs. replace cost breakdown |
| 05 | `05_Lessons_Learned.md` | Takeaways and prevention |

## Reference guides

| File | Description |
|------|-------------|
| `06_All_Possible_Problems.md` | Catalogue of candidate faults |
| `07_All_Software_Repairs.md` | Every software-level fix tried |
| `08_Gigabyte_G5_MF_Specific_Issues.md` | Model-specific quirks |
| `09_Code_43_Deep_Dive.md` | Deep dive on Windows GPU Code 43 |
| `10_BSOD_0x10E_Complete_Guide.md` | Full guide to the 0x10E bugcheck |
| `11_Thermal_Pad_Guide.md` | Thermal pad replacement |
| `12_Board_Level_Repair_Guide.md` | Board-level diagnostics and repair |
| `13_NVIDIA_Driver_Guide.md` | Driver install / rollback guidance |
| `14`–`17` | Diagnostics, Windows/Linux GPU testing, preventive maintenance |
| `18`–`20` | vBIOS, power delivery, registry deep dives |
| `21`–`33` | WDDM/D3D internals, driver isolation, ACPI/firmware, Windows Update/PnP, BIOS/UEFI, runtime and debugging |
| `34`–`42` | Probability analyses, master index, critical action plan, and the fix-success summary |

Additional material: `FULL_FORENSIC_DOCUMENT.md`, `FAULT_BOUNDARY_SUMMARY.md`, `SHARED_GROUND_TRUTH.md`, `CURRENT_STATUS_AND_FIX.md`, `VALIDATED_PATH.md`, plus helper scripts (`fix_d3cold_wake.ps1`, `fix_gpu_registry_postboot.ps1`) and a `tools/` directory.

## Who this is for

Anyone troubleshooting a Clevo/Gigabyte laptop with GPU Code 43, `0x10E` bluescreens, or thermal instability — and anyone who wants a worked example of systematic hardware debugging.

> **Disclaimer:** Board-level repair carries real risk of further damage. Proceed at your own risk.

## License

Personal documentation — use at your own discretion.
