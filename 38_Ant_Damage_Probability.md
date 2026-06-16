# Ant / Physical Damage Probability Assessment

For Gigabyte G5 MF / RTX 4050 — Code 43 + BSOD 0x10E → FIXED by thermal pad replacement

---

## CONFIRMED ROOT CAUSE

### Ants Ate Thermal Pads → VRAM/VRM Overheating
- **Probability:** VERY HIGH (CONFIRMED)
- **Evidence:** User confirmed "thermal pad all eaten by ant." Replacement fixed the GPU immediately.
- **Mechanism:** Ants consumed silicone thermal pads → no thermal transfer → VRAM and VRM overheat within seconds of GPU driver loading → Code 43 + BSOD 0x10E
- **Currently:** Resolved by new pads.
- **Future risk:** Low, if ants are no longer in the laptop.

---

## HIGH Risk (Needs Immediate Attention)

### Residual Conductive Debris (Frass, Dead Ants, Nest Material)
- **Probability:** MEDIUM-HIGH
- **Evidence:** Ant infestation leaves debris in hard-to-reach areas under heatsink, around VRAM BGA, and on motherboard.
- **Why this matters:** Conductive debris can cause intermittent shorts that appear weeks later when the laptop is bumped, moved, or heated.
- **Resolved by pad replacement?** NO. The pad replacement may have disturbed debris without removing it.
- **Action:** Thorough IPA cleaning of entire motherboard area around GPU/VRAM. Use compressed air at multiple angles. Inspect under magnification.
- **Watch for:** Random GPU failures that come and go.

### Corrosion from Ant Secretions (Formic Acid)
- **Probability:** MEDIUM-HIGH
- **Evidence:** Ants secrete formic acid, which corrodes copper PCB traces. 6+ months of exposure is significant.
- **Why this matters:** Corrosion is ongoing — acid residue continues to eat copper even after ants are gone.
- **Resolved by pad replacement?** NO. Corrosion requires chemical neutralization.
- **Action:** Clean PCB with isopropyl alcohol (≥90%). For acid neutralization, use very dilute baking soda solution → distilled water rinse → IPA dehydration. Inspect trace integrity under magnification.
- **Watch for:** Gradual return of GPU issues over weeks/months as corrosion progresses.

---

## MEDIUM Risk

### Ants in Fan Assembly
- **Probability:** MEDIUM
- **Evidence:** Ants are attracted to warm, dark fan housings. Dead ants on fan blades cause imbalance.
- **Why this matters:** Reduced fan speed → higher system temps → thermal stress on GPU.
- **Action:** Remove and clean both fans. Spin by hand to check bearing smoothness. Replace if gritty/noisy.
- **Watch for:** Higher than normal fan noise, lower RPM than expected.

### Corrosion Spreading After Ants Removed
- **Probability:** MEDIUM
- **Evidence:** Formic acid residue continues corroding copper traces even after ants are gone. This is electrochemical — it needs electrolyte and oxygen.
- **Why this matters:** Progressive damage that gets worse over time.
- **Action:** Neutralize with IPA cleaning. If visible green/black corrosion, consider conformal coating application to seal affected traces.

---

## LOW-MEDIUM Risk

### Ant Debris in Keyboard/IO Ports → Power Short
- **Probability:** LOW-MEDIUM
- **Evidence:** Ants can enter through keyboard gaps and USB ports. Debris can short I/O controller lines.
- **Why it's lower:** GPU Code 43 symptoms don't match I/O short behavior unless EC power lines affected.
- **Action:** Inspect USB ports, HDMI, audio jack for debris. Clean with compressed air + contact cleaner.

### Moisture from Ant Infestation → Electrochemical Migration
- **Probability:** LOW-MEDIUM
- **Evidence:** Ants carry moisture into the laptop. Moisture + voltage = metal ions migrate between traces → conductive dendrites → shorts.
- **Action:** If infestation was recent, consider baking motherboard at 50-60°C for 1-2 hours to drive out moisture. (Remove CMOS battery first.)

---

## LOW Risk

### Ants Near CMOS Battery → RTC Disruption
- **Ruled out by:** No CMOS-related symptoms (clock reset, BIOS loss, boot loops).

### Ant Urine on PCB → Direct Short
- **Ruled out by:** If this caused a short, the GPU would likely still have issues. But urine residue can be conductive when moist.

### BGA Solder Ball Bridging by Ant Debris
- **Ruled out by:** If debris bridged BGA balls, cleaning during pad replacement may have fixed it. Would likely recur if debris wasn't fully removed.

---

## Urgency: Post-Repair Cleaning Checklist

| Task | Urgency | What to Do |
|------|---------|------------|
| IPA clean motherboard around GPU | 🔴 HIGH | Remove heatsink, clean all VRAM/VRM area with IPA + soft brush |
| Inspect PCB traces for corrosion | 🔴 HIGH | Look for green/black discoloration, especially near thermal pad areas |
| Clean fan assemblies | 🟡 MEDIUM | Remove fans, clean blades and housing, check bearing |
| Neutralize acid residue | 🟡 MEDIUM | Dilute baking soda → distilled water rinse → IPA dry |
| Inspect IO ports for debris | 🟢 LOW | Visual inspection, compressed air |
| Check for moisture damage | 🟢 LOW | If laptop was in humid environment, consider low-temp bake |
