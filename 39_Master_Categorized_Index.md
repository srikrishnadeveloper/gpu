# Master Categorized Probability Index

> **Canonical epistemic note:** this is a probability synthesis, not controlled single-variable proof. The physical thermal/contact explanation is the best-supported final inference, but EC resets, driver servicing, corrosion cleanup, and disassembly remain possible confounders. Read `CANONICAL_TRUTH.md` first.

For Gigabyte G5 MF / RTX 4050 — Code 43 + BSOD 0x10E → strongest-supported repair correlation: thermal pad replacement after ant damage

---

## CATEGORY 1: STRONGEST-SUPPORTED PHYSICAL CAUSES
High-confidence inference — probably central to the failure, but not controlled single-variable proof

| Cause | Evidence | Status |
|-------|----------|--------|
| **VRAM thermal pads eaten by ants** | User-reported damage plus immediate functional recovery after replacement. | ✅ Strongest repair correlation |
| **VRM/MOSFET thermal pads eaten by ants** | Same reported ant damage; VRM overheating is a consistent power-rail instability mechanism. | ✅ Strong inference |
| **GPU core thermal paste pump-out** | Possible after months of thermal cycling, but not directly proven in this archive. | 🟡 Possible contributor |
| **Combined thermal cascade failure** | VRAM/VRM/core thermal stress can plausibly explain initialization failure before normal runtime. | ✅ Best-supported mechanism |

**Best-supported mechanism:** Ants consumed thermal pads → no heat transfer → GPU/VRAM/VRM hit thermal limits within seconds of driver initialization → vBIOS/EC asserts thermal protection → GPU fails to initialize → Windows reports Code 43. BSOD 0x10E is consistent with memory/thermal initialization failure, though the exact instant was not directly instrumented.

---

## CATEGORY 2: HIGHLY LIKELY (70-90%)
Strongly suggested by evidence — very probably involved

| Cause | Why Likely | Risk Going Forward |
|-------|-----------|-------------------|
| **EC firmware thermal protection (sticky flag)** | EC may have detected overtemperature and set a persistent flag. Battery removal during disassembly may have reset it. | 🟡 Test: EC reset procedure. If GPU stays stable, pads alone were sufficient. |
| **BIOS thermal throttle policy** | G5 MF BIOS may have cut GPU power when thermal limits were hit. New pads plausibly removed that thermal pressure. | 🟢 Resolved by cooling. |
| **Heatsink not making proper contact** | Degraded pads were thinner than spec, reducing core/VRAM contact pressure. | ✅ Resolved by new pads of correct thickness. |

---

## CATEGORY 3: POSSIBLE CONTRIBUTORS (30-70%)
May have been contributing factors

| Cause | Why Possible | Action |
|-------|-------------|--------|
| **PCIe link training failure (when hot)** | GPU PCIe PHY fails to negotiate link when overheated. Cooler temps fix it. | Verify in GPU-Z. Bus should show "PCIe x16 4.0 @ x8 4.0" |
| **BGA solder ball micro-cracks** | Thermal cycling caused marginal BGA connections that remake when cooled. | 🟡 Watch for return of symptoms over months of thermal cycling. |
| **Ant debris causing intermittent shorts** | Conductive frass moved during disassembly, clearing a short. | 🟡 Clean motherboard thoroughly with IPA. |
| **Corrosion of PCB traces (formic acid)** | Ant secretions corrode copper. Ongoing even after ants removed. | 🟡 Neutralize with IPA/baking soda cleaning. |
| **Windows Insider Build 26300 power defaults** | Insider builds may have more aggressive power-saving, lowering thermal threshold. | Consider leaving Insider for stable build. |
| **Third-party software (Gigabyte Control Center)** | GCC sets fan curves, power limits that reduced cooling margin. | Test with GCC uninstalled. |
| **BIOS FB12 firmware bug** | Known issues with G5 series BIOS. Possible NVRAM corruption reset by battery drain. | Check for BIOS update > FB12. |
| **Windows Update driver with worse thermal handling** | WU may have pushed a driver more sensitive to overheating. | Block WU driver updates. |

---

## CATEGORY 4: UNLIKELY (10-30%)
Could theoretically cause symptoms but evidence is weak

| Cause | Why Unlikely |
|-------|-------------|
| **Missing nvpciflt.sys service** | DDU reinstall would have fixed it. Still, verify it's running now. |
| **D3cold power state corruption (software)** | Could contribute, but the final recovery followed physical pad replacement; archived registry tweaks are banned rather than preventive advice. |
| **Capacitor degradation on GPU power rail** | Overheating increases ESR. May still be marginal even after cooling. |
| **Residual ants in fan assembly** | Could reduce cooling but isn't the GPU init failure cause. |
| **Moisture damage / electrochemical migration** | Possible but low probability given symptom pattern. |

---

## CATEGORY 5: VERY UNLIKELY (<10%)
Technically possible but almost certainly not the case

| Cause | Why Ruled Out |
|-------|--------------|
| **GPU core (AD107) silicon failure** | Runs FurMark now. Dead silicon doesn't come back. |
| **VRAM chip complete failure** | Allocating VRAM, reporting temp, no artifacts. |
| **vBIOS corruption** | GPU-Z shows correct IDs, clocks, temps. Pads don't fix vBIOS. |
| **ACPI DSDT/SSDT table corruption** | Fresh Windows re-reads same tables. Tables unchanged. |
| **UEFI GOP driver failure** | No pre-OS display symptoms. iGPU handled boot display. |
| **Secure Boot / driver signature** | Same Secure Boot state, GPU works now. |
| **Resizable BAR / Above 4G Decoding** | Would cause game crashes, not Code 43 at init. |
| **CSM vs UEFI boot mode** | Windows 11 requires UEFI. Laptop booted fine. |

---

## CATEGORY 6: RULED OUT AS THE SOLE/ROOT CAUSE
Strongly argued against as the sole or root cause, while confounders can still exist

| Cause | Evidence against sole/root cause |
|-------|--------------------------------|
| **Simple GPU driver corruption** | DDU + clean reinstall did not fix. Same driver works now on cool GPU. |
| **Windows system file corruption** | SFC/DISM ran without fixing. Pads don't fix system files. |
| **DirectX/Vulkan runtime corruption** | Code 43 happens before any runtime loads. |
| **Registry corruption (TDR settings)** | No TDR events ever logged. Registry wasn't the issue. |
| **PnP device state corruption** | Fresh Windows install gave clean PnP tree. Still failed. |
| **Fast Startup stale state** | Full restarts bypass Fast Startup. Explicitly disabled. Still failed. |
| **Antivirus blocking driver** | Same AV now, GPU works. AV doesn't care about temperature. |
| **System RAM failure** | Windows Memory Diagnostic would catch it. 0x10E is GPU-specific. |
| **AC adapter power failure** | GPU works on same AC adapter now. |
| **Motherboard complete failure** | Only GPU was affected. System otherwise healthy. |

---

## Ultimate Conclusion

**The GPU was probably not dead. The best-supported explanation is thermal lockout.**

Ants ate the thermal pads. The strongest inference is that, without heat transfer, the GPU, VRAM, and VRM overheated within seconds of driver initialization. The vBIOS/EC may then have either:
1. Asserted PROCHOT to cut GPU power
2. Failed PCIe link training (PHY malfunction when hot)
3. Returned error codes from thermal sensors that caused the driver to abort

The result was the exact symptom pattern observed: Code 43 (device failed to start because it reported a problem), BSOD 0x10E (video memory management internal — VRAM overheated during training), and NO TDR events (failure happened before GPU ever ran normally).

**The strongest explanation for the recovery is:**
1. New thermal pads restored heat transfer → the GPU stayed cool enough during init → initialization completed successfully → the GPU worked.

**Possible secondary factor:**
Battery removal during disassembly may have reset EC sticky thermal flags. If EC firmware was holding the GPU in a power-gated state from a previous thermal event, this contributed to the 6-month persistence of the issue.

**To verify the fix is permanent:**
1. ✅ GPU should continue working as long as temperatures stay within spec
2. ✅ Replace thermal pads every 1-2 years (they degrade over time)
3. ✅ Keep laptop clean of dust and ants
4. 🟡 Monitor GPU/VRAM/VRM temperatures periodically
5. 🟡 If symptoms return → check pad condition and EC reset procedure
