# BIOS / Firmware Issue Probability Assessment

For Gigabyte G5 MF / RTX 4050 — Code 43 + BSOD 0x10E → FIXED by thermal pad replacement

---

## HIGH Probability

### EC (Embedded Controller) Firmware Thermal Protection
- **Probability:** MEDIUM-HIGH
- **Mechanism:** The EC detects GPU overtemperature (via thermistor near VRAM/VRM) and asserts PROCHOT or power-gates the GPU. This sets a "sticky" flag in EC state that persists across reboots. GPU appears unresponsive → Code 43.
- **Why thermal pads fix it:** Battery removal during disassembly resets EC state + new pads prevent overheating recurrence.
- **Coincidence factor:** Strong. The EC reset from power drain may have been equally important as the pad replacement.
- **Still a concern?** If the EC sticky flag was the mechanism, the fix might be temporary. Test by: EC reset (shutdown → unplug AC → hold power 30s → boot) — if GPU still works, pads alone were sufficient. If GPU fails again → EC state was part of the issue.

### BIOS Thermal Policy / Throttle Threshold
- **Probability:** HIGH
- **Mechanism:** G5 MF BIOS has thermal throttle limits (PROCHOT temperature, TCC offset). Degraded pads caused GPU to hit these limits within seconds of driver loading. BIOS thermal policy then cut GPU power.
- **Why thermal pads fix it:** Directly — cooling prevents hitting thermal limits.
- **Still a concern?** Monitor GPU temps. If GPU throttles below 85°C, BIOS TCC offset may be set too conservatively. Check ThrottleStop for PROCHOT offset.

---

## MEDIUM Probability

### BIOS FB12 Firmware Bug
- **Probability:** MEDIUM
- **Mechanism:** FB12 may have bugs in GPU initialization sequences, PCIe configuration, or thermal management. Reddit reports confirm G5 series BIOS issues.
- **Why pads might have helped coincidentally:** Battery removal + CMOS drain resets NVRAM variables that could have been corrupted. The BIOS code itself (in flash) wasn't changed.
- **Still a concern?** If FB12 has a known GPU-related bug, it may cause issues even with good cooling. Check Gigabyte support for BIOS versions newer than FB12.

### PCIe Link Training Failure
- **Probability:** MEDIUM
- **Mechanism:** GPU PCIe PHY (SerDes) does not properly negotiate link with CPU PEG root port when GPU is overheated. Link degrades to Gen1 x1 or fails entirely → Code 43.
- **Why thermal pads fix it:** Cool GPU PHY works correctly. Additionally, motherboard flexing during disassembly may have reseated contacts.
- **Still a concern?** Check GPU-Z → Bus Interface field. Should show "PCIe x16 4.0 @ x8 4.0" (RTX 4050 is x8). If degraded, PCIe link training is still marginal.

---

## LOW Probability

### vBIOS Corruption
- **Ruled out by:** GPU detected correctly in GPU-Z, VRAM temperature reports, clock boosting works. Corrupt vBIOS would show zeros. Thermal pads don't touch vBIOS chip.

### ACPI _DSM / Power Methods (DSDT/SSDT)
- **Ruled out by:** ACPI tables not modified. Fresh Windows install re-reads same ACPI tables. If ACPI was broken, it would remain broken after pad replacement.

### UEFI GOP Driver
- **Ruled out by:** No pre-OS display issues. Laptop booted fine through iGPU. GOP only matters for discrete GPU boot.

### Secure Boot / Driver Signing
- **Ruled out by:** Same Secure Boot state, GPU works now. Pads don't change driver signing.

---

## VERY LOW Probability

### Resizable BAR / Above 4G Decoding
- **Ruled out by:** Would cause performance issues or game crashes, not Code 43 at init. CMOS reset didn't change BAR behavior.

### CSM vs UEFI Mode
- **Ruled out by:** Windows 11 requires UEFI. Laptop booted fine. CMOS reset wouldn't change this.

### Intel ME Firmware
- **Ruled out by:** ME issues affect multiple devices. Only GPU was affected. ME firmware not touched by repair.

### Board ID / Subsystem ID Mismatch
- **Ruled out by:** Stock laptop, no vBIOS flash. GPU-Z shows correct IDs.

---

## Summary: Firmware Risk Table

| Firmware Component | Role in Failure | Current Risk | Action |
|-------------------|----------------|-------------|--------|
| EC firmware | 🔴 Probably asserted thermal protection | 🟡 May recur if RTC battery drain was key | Test EC reset procedure |
| BIOS thermal policy | 🔴 Caused throttle at low threshold | 🟢 Fixed by cooling | Monitor temps |
| BIOS FB12 | 🟡 Possible NVRAM corruption | 🟡 Check for newer BIOS | Update if available |
| PCIe link training | 🟡 Marginal when hot | 🟢 Fixed by cooling | Verify in GPU-Z |
| vBIOS | ✅ Not involved | ✅ No concern | None |
| ACPI tables | ✅ Not involved | ✅ No concern | None |
| Secure Boot | ✅ Not involved | ✅ No concern | Verify status |
