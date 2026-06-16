# Hardware Failure Probability Assessment

For Gigabyte G5 MF / RTX 4050 — Code 43 + BSOD 0x10E → FIXED by thermal pad replacement

## Probability Ratings
Based on: fix method (thermal pads), 6-month timeline, specific symptoms (Code 43, 0x10E, no TDR events), ant damage history, now runs FurMark successfully.

---

## VERY HIGH Probability

### GPU Power Stage / VRM MOSFET Overheating
The VRM power stages around the GPU overheat within seconds of driver initializing the GPU. Degraded thermal pads cannot transfer heat → MOSFETs thermal-trip → GPU loses power during init → Code 43.
- **Why pads fix it:** New pads cool VRM, MOSFETs stay within spec
- **Symptom signature:** Code 43 at initial driver load, no runtime crashes (GPU never got far enough)
- **Still a risk?** Low if pads are properly installed. Monitor VRM temps in HWInfo64.

---

## HIGH Probability

### VRAM Overheating
GDDR6 VRAM chips overheat before driver can complete memory training → BSOD 0x10E or Code 43.
- **Why pads fix it:** New pads transfer VRAM heat to heatsink
- **Symptom signature:** BSOD 0x10E specifically (VIDEO_MEMORY_MANAGEMENT_INTERNAL)
- **Still a risk?** Check VRAM temps in GPU-Z under load. Should stay under 90°C.

### BGA Solder Ball Cracks (GPU Core or VRAM)
Thermal cycling over months of overheating caused micro-cracks in BGA balls. Once cooled (new pads), contacts re-make.
- **Why pads fix it:** Reduced thermal expansion, contacts stabilize at lower temps
- **Symptom signature:** Intermittent failure, works when cold, fails when hot
- **Still a risk?** Medium. If cracks exist, they will eventually return with thermal cycling over months.

### GPU Power Controller IC Fault
NCP81610 or similar PWM controller overheating → incorrect voltage/fault → GPU fails init.
- **Why pads fix it:** Cooling restores correct controller operation
- **Symptom signature:** No voltage to GPU core → Code 43, GPU appears "dead"
- **Still a risk?** Low if controller wasn't permanently damaged.

---

## MEDIUM Probability

### Bad Capacitor(s) on GPU Power Rail
Overheating caused capacitor degradation (increased ESR, reduced capacitance). Cooling allows marginal function.
- **Why pads fix it:** Lower temps reduce ESR within tolerance
- **Symptom signature:** Instability under load, not necessarily Code 43
- **Still a risk?** Medium. Capacitors degrade permanently; may fail eventually.

### GPU Silicon Degradation (AD107 Core)
Prolonged overheating caused minor silicon degradation that's now within operating margins.
- **Why pads fix it:** Cooler operation keeps degradation within functional limits
- **Symptom signature:** Progressive performance loss over 6 months
- **Still a risk?** Medium. Degraded silicon cannot recover. Watch for increasing instability.

### Ant Damage — Conductive Debris Around Components
Ant debris bridging pins/components causes shorts that clear when moved during disassembly.
- **Why pads fix it:** Physical disturbance during replacement moved debris
- **Symptom signature:** Random failures, may fix/reseat itself
- **Still a risk?** Yes. If debris wasn't cleaned, it can migrate back.

### Inductor Failure (GPU Power Rail)
Cracked or shorted inductor from thermal stress.
- **Why pads fix it:** Not directly related; pad replacement didn't touch inductors
- **Symptom signature:** Coil whine, no GPU power, burning smell
- **Still a risk?** Low. Would produce audible signs if failing.

---

## LOW Probability

### GPU Core (AD107) Complete Failure
Total silicon death — GPU wouldn't work at all, FurMark wouldn't run.
- **RULED OUT by:** FurMark running, VRAM temperature reporting, clock boosting

### Motherboard Trace Damage
Broken PCB traces from corrosion (ant urine).
- **Symptom signature:** Permanent failure of specific functions
- **Ruled out by:** Full GPU functionality after fix. BUT corrosion can progress.

### Chipset Failure
PCH/chipset overheating affecting GPU PCIe path.
- **Ruled out by:** Other PCIe devices (SSD, Wi-Fi) unaffected

### System RAM / Memory Failure
Bad system RAM causing memory management BSOD.
- **Ruled out by:** Windows Memory Diagnostic would catch it, 0x10E is GPU-specific

### AC Adapter Failure
150W adapter not delivering clean/stable power.
- **Ruled out by:** GPU works now on same adapter

---

## Summary: Current Risk Status

| Component | Risk Level | Action Needed |
|-----------|-----------|---------------|
| Thermal pads (new) | ✅ Safe | Replace every 1-2 years |
| GPU Core AD107 | ✅ Very low | None |
| VRAM (GDDR6) | 🟡 Monitor | Check temps under load |
| VRM MOSFETs | 🟡 Monitor | Check temps under load |
| BGA Solder Balls | 🟡 Medium-term risk | Watch for return of symptoms |
| Capacitors | 🟡 Medium-term risk | Watch for instability |
| Ant corrosion (PCB) | 🟡 Medium-term risk | Inspect, clean with IPA |
