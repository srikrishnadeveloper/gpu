# Thermal Issue Probability Assessment

For Gigabyte G5 MF / RTX 4050 — Code 43 + BSOD 0x10E → FIXED by thermal pad replacement

---

## CONFIRMED ROOT CAUSE (100%)

### VRAM Thermal Pads Degraded (Ant Damage)
- **Probability:** VERY HIGH — CONFIRMED
- **Evidence:** Ants ate the original thermal pads. Replacement fixed the issue immediately.
- **Symptom signature:** VRAM overheats within seconds of GPU driver loading → memory training fails → BSOD 0x10E + Code 43
- **Currently:** Fixed. New pads installed.
- **Risk of recurrence:** Low if pads are quality replacements (thermal conductivity ≥6 W/mK recommended)

### VRM/MOSFET Thermal Pads Degraded (Ant Damage)
- **Probability:** VERY HIGH — CONFIRMED
- **Evidence:** Same ant damage affected VRM pads. MOSFETs/VRM overheating → GPU power rail instability → Code 43 at init.
- **Symptom signature:** Code 43 without BSOD (power issue, not memory issue)
- **Currently:** Fixed. New pads installed.
- **Risk of recurrence:** Low with proper pads. But VRM area runs very hot on G5 MF — monitor VRM temps in HWInfo64.

---

## VERY LIKELY (70-90%)

### GPU Core Thermal Paste Pump-Out
- **Probability:** HIGH
- **Evidence:** 6+ months of overheating cycles causes thermal paste to pump out from die edges. Core hotspot increases dramatically.
- **Symptom signature:** GPU core temp rises rapidly under any load → thermal throttle → potential shutdown during init
- **Currently:** If new paste was applied during pad replacement, this is fixed. If not, apply new paste.
- **Action:** Verify good quality paste was used (Honeywell PTM7950 or Thermal Grizzly Kryonaut recommended)

### Combined Thermal Failure (VRAM + VRM + Core Together)
Overheating in any one area stresses the others. The failure was likely a cascade:
1. VRAM pads gone → VRAM overheats
2. VRM pads gone → MOSFETs overheat → dirty power to GPU
3. Core paste dried → core hot → GPU can't initialize
4. Any single one of the three → Code 43

---

## LIKELY (30-70%)

### Heatsink Not Making Proper Contact (Before Fix)
- **Probability:** MEDIUM
- **Evidence:** Ant-damaged pads were compressed/thinner than spec. This reduces heatsink contact pressure on GPU core and VRAM.
- **Symptom signature:** Inconsistent temperatures across different VRAM chips, one area much hotter than others
- **Currently:** Fixed by new pads of correct thickness.

### Uneven Mounting Pressure
- **Probability:** MEDIUM
- **Evidence:** Laptop GPU heatsinks have screw-tightening sequence. If screws were uneven, one side of GPU/VRAM had poor contact.
- **Currently:** May be fine after reassembly. Cross-tighten screws evenly.

---

## POSSIBLE (10-30%)

### Fan Failure / Bearing Wear
- **Probability:** LOW-MEDIUM
- **Evidence:** Fans may have been affected by ants or running at high speed for months.
- **Symptom signature:** Overall system temps higher than normal, fans loud or not spinning
- **Currently:** Check fan RPM in HWInfo64. Compare to spec (should reach 4000-5000 RPM under load).
- **Action:** Clean fans if not done during pad replacement.

### Dust Clogged Heatsink Fins
- **Probability:** MEDIUM
- **Evidence:** 6+ months of operation with dust accumulation reduces airflow.
- **Currently:** If heatsink wasn't cleaned during pad replacement, airflow is still reduced.
- **Action:** Clean heatsink fins with compressed air.

### Vapor Chamber / Heat Pipe Failure
- **Probability:** LOW
- **Evidence:** G5 MF uses heat pipes, not vapor chamber. Heat pipe failure is rare and typically catastrophic (immediate max temp).
- **Symptom signature:** One part of heatsink cold while GPU is hot (heat pipe broken)
- **Currently:** Check with thermal camera or touch-test heatsink under load.

---

## UNLIKELY (<10%)

### Wrong Pad Thickness After Replacement
- **Probability:** LOW (if careful)
- **Evidence:** If pads are too thick → board bends → BGA stress → eventual failure. Too thin → no contact → overheating.
- **Symptom signature:** Gradual return of symptoms weeks later
- **Action:** Verify pad thickness used matches original spec (G5 MF: 1.0mm VRAM, 1.5mm VRM typically)

### Phase Change Material Degradation
- **Probability:** LOW
- **Evidence:** PTM pads are more durable than standard silicone pads. Unlikely to fully fail within 6 months.
- **Symptom signature:** Gradual temp increase over months

---

## Summary Table

| Issue | Before Fix | After Fix | Monitor |
|-------|-----------|-----------|---------|
| VRAM thermal pads | 🔴 Complete failure | ✅ New pads | VRAM temp <90°C |
| VRM thermal pads | 🔴 Complete failure | ✅ New pads | VRM temp <85°C |
| GPU core paste | 🟡 Probably failed | ⚠️ Verify after repair | Core temp <85°C |
| Heat sink contact | 🟡 Poor | ✅ Good | Check screw torque |
| Fans | 🟡 May have debris | ⚠️ Clean if skipped | RPM at load |
| Dust in fins | 🟡 Likely clogged | ⚠️ Clean if skipped | Airflow at exhaust |
| Heat pipes | ✅ Likely fine | ✅ Fine | Even heat distribution |
