# Software Issue Probability Assessment

> **Reference analysis, not an action plan.** Registry and power-state ideas discussed here are diagnostic context, not validated repair advice for this incident. Read `CANONICAL_TRUTH.md` before applying anything.

For Gigabyte G5 MF / RTX 4050 — Code 43 + BSOD 0x10E → FIXED by thermal pad replacement

## Key Insight
Thermal pads fixed it. Any software cause that was the ROOT cause would still exist after pad replacement. Software could only be a CONTRIBUTOR if it lowered the thermal threshold at which failure occurred.

---

## VERY LOW Probability (Ruled Out as Root Cause)

### GPU Driver Corruption (nvlddmkm.sys)
- **Why ruled out:** DDU + clean reinstall was attempted multiple times. Same Code 43. After pads, same driver works fine.
- **Contributor?** No. Driver state is binary: corrupt or not. Clean install proves it wasn't corrupt.

### Windows Insider Build 26300 Incompatibility
- **Why ruled out:** GPU now works on the SAME Insider build after pad replacement. Build wasn't blocking it.
- **Contributor?** Possible (Low). Insider builds may have more aggressive power-saving defaults that lowered the thermal threshold for failure. But the fix worked without leaving Insider.

### Windows System File Corruption (SFC/DISM)
- **Why ruled out:** SFC and DISM ran during 6-month period. System files either pass or fail verification. Pads don't fix system files.
- **Contributor?** No.

### DirectX / Vulkan Runtime Corruption
- **Why ruled out:** Code 43 is a device initialization failure — GPU never gets far enough to use DX/Vulkan. Runtime corruption produces rendering errors, not Code 43.
- **Contributor?** No.

### Registry Corruption (TdrDelay, UpperFilters, etc.)
- **Why ruled out:** No TDR events were ever logged. TDR timing tweaks are irrelevant to init-only failures. Registry was reset with clean Windows install — still failed.
- **Contributor?** No.

### PnP Device State Corruption
- **Why ruled out:** Fresh Windows install gives clean PnP tree. Code 43 persisted on fresh install.
- **Contributor?** No.

### Antivirus / Security Software Blocking Driver
- **Why ruled out:** Same AV software running now; GPU works. AV doesn't care about GPU temperature.
- **Contributor?** No.

---

## LOW Probability (Unlikely but Theoretically Possible)

### Windows Fast Startup Causing Stale Driver State
- **Why low probability:** Full restarts (bypass Fast Startup) were tried. Disabling Fast Startup was tried. Never worked. Pads fixed it.
- **Contributor?** No. Fast startup didn't cause overheating.

### Core Isolation / Memory Integrity (HVCI) Blocking Driver
- **Why low probability:** HVCI blocks drivers at load time, regardless of temperature. Toggling it didn't help during 6 months. Pads don't bypass HVCI.
- **Contributor?** No. But worth checking if enabled for performance reasons.

### Hyper-V / VBS Enabled
- **Why low probability:** VBS makes GPU slightly less performant but can't cause Code 43 that thermal pads fix. Same VBS state now, GPU works.
- **Contributor?** Very Low. Disable if not needed.

### Missing nvpciflt.sys Service (PCI Filter Driver)
- **Why low probability:** DDU reinstall restores this service. If it was missing, reinstall would fix it. Reinstall didn't fix.
- **Contributor?** Low. Check service is running now as precaution.

---

## MEDIUM Probability (Could Have Contributed)

### PCIe ASPM / D3cold Power State Corruption
This is the STRONGEST software mechanism overlap with a thermal hardware fix.
- **How it works:** Overheating VRAM → D3cold resume fails → Code 43. After pads → GPU cool → D3cold resume works.
- **Was it the root cause?** No — the overheating was the root cause. But the MECHANISM of failure was a power state transition failure.
- **Contributor?** Yes (Medium confidence). The overheating caused D3cold resume failures. Cooler temps now allow proper transitions.
- **Action:** Set `EnableRuntimePowerManagement = 0` and `DisableGpuASPM = 1` in registry to prevent future D3cold-related issues.

### Windows Update Driver Override
- **How it could contribute:** WU could have pushed a buggy driver that had worse thermal handling. DDU + clean install should have fixed this — and it didn't.
- **Why still Medium:** If WU pushed a driver with different power management behavior that was MORE sensitive to overheating, then pad replacement would fix the overheating and the driver would work.
- **Action:** Block WU driver updates: `ExcludeWUDriversInQualityUpdate = 1`

### Third-Party Software Conflict (Gigabyte Control Center)
- **How it could contribute:** GCC sets aggressive fan curves, power limits, or pushes BIOS/driver updates that interfere.
- **Why Medium:** GCC runs on the G5 MF by default. It could have been setting conservative power limits that reduced cooling margin.
- **Action:** Test with GCC uninstalled. If GPU performance improves, GCC was contributing.

---

## HIGH Probability (Confirmed)

### Thermal Protection Triggering Code 43
This is NOT software in the traditional sense — but the vBIOS/EC thermal protection logic is firmware that caused Windows to report Code 43.
- **Mechanism:** GPU overheats → vBIOS thermal protection asserts → GPU fails initialization → Windows sees "device reported a problem" → Code 43
- **Fix:** Thermal pads eliminated overheating
- **Status:** Confirmed resolved

---

## Summary: Software Probability Table

| Cause | As Root Cause | As Contributor | Action |
|-------|--------------|----------------|--------|
| Thermal protection (vBIOS/EC) | HIGH (confirmed) | N/A | Fixed by pads |
| PCIe ASPM / D3cold corruption | LOW | MEDIUM | Registry tweaks |
| Windows Update driver push | VERY LOW | LOW-MEDIUM | Block WU drivers |
| Third-party software (GCC) | VERY LOW | LOW | Test without GCC |
| nvpciflt.sys missing | VERY LOW | LOW | Verify service |
| Insider Build 26300 | VERY LOW | LOW | Leave Insider if worried |
| All other software causes | VERY LOW | VERY LOW | None needed |
