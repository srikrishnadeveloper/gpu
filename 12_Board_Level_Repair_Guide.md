# Board-Level Repair Guide: Laptop GPU (RTX 4050 & Similar)

A comprehensive technical reference for diagnosing and repairing laptop GPU power-stage and solder-joint failures.

---

## Table of Contents

1. [Identifying Blown MOSFETs Around GPU Power Stage](#1-identifying-blown-mosfets-around-gpu-power-stage)
2. [Testing GPU Power Rails with Multimeter](#2-testing-gpu-power-rails-with-multimeter)
3. [VRAM Chip Replacement Procedure](#3-vram-chip-replacement-procedure)
4. [GPU Reballing / Reflow Procedure](#4-gpu-reballing--reflow-procedure)
5. [Finding Short Circuits on GPU Power Lines](#5-finding-short-circuits-on-gpu-power-lines)
6. [Tools Needed for Board-Level GPU Repair](#6-tools-needed-for-board-level-gpu-repair)
7. [Finding & Hiring Reputable Repair Shops in India](#7-finding--hiring-reputable-repair-shops-in-india)
8. [Cost Estimates for Different Repair Types](#8-cost-estimates-for-different-repair-types)
9. [Repair Possible vs Motherboard Replacement](#9-repair-possible-vs-motherboard-replacement)
10. [Common Failure Points on Laptop GPU Power Delivery](#10-common-failure-points-on-laptop-gpu-power-delivery)
11. [Testing Capacitors, Inductors, and Resistors Around GPU](#11-testing-capacitors-inductors-and-resistors-around-gpu)
12. [Safety Precautions for GPU Power Circuits](#12-safety-precautions-for-gpu-power-circuits)
13. [Using Thermal Camera / Freeze Spray to Find Shorts](#13-using-thermal-camera--freeze-spray-to-find-shorts)

---

## 1. Identifying Blown MOSFETs Around GPU Power Stage

### Visual Inspection

- **Burn marks / discoloration** on the MOSFET package or surrounding PCB
- **Cracked, bulging, or exploded** plastic casing
- **Solder cracks** or lifted pads around the component
- **Discolored PCB** (yellow/brown/black) directly under or around the MOSFET

### Multimeter Diode-Check (Power Off, Board Unpowered)

| Measurement | Healthy MOSFET | Shorted MOSFET |
|---|---|---|
| Source ↔ Drain | High resistance (>100 kΩ) or OL | <1 Ω |
| Gate ↔ Source | High resistance (>100 kΩ) or OL | <1 Ω |
| Gate ↔ Drain | High resistance (>100 kΩ) or OL | <1 Ω |

**Procedure:**
1. Set multimeter to diode mode or low-ohms resistance mode.
2. Place black probe on Source (pins 1-3 on typical dual-N-channel package), red probe on Drain (pins 5-8).
3. Reading below 1 Ω = dead short (MOSFET failed).
4. Also test from Source to Gate (pin 4). Any low reading indicates gate-oxide failure.

### Gate Voltage Test (Power On)

- Probe the gate pin (pin 4) while the board is powered and the GPU rail is enabled.
- Expect a stable **4.5 V – 5.5 V** during switching cycles (bootstrap voltage).
- Erratic or missing gate drive = driver IC (e.g. ISL6259) or bootstrap capacitor failure, not the MOSFET itself.

### Leakage / High RDS(on) Detection

- Measure voltage drop across Source–Drain under load.
- Expected drop = Iload × RDS(on). If source rail drops **>200 mV** on a low-voltage rail (e.g. 1.8 V), the MOSFET is degraded.
- Compare temperature against an identical MOSFET in the next phase — a significantly hotter one (>20 °C delta) is suspect.

### Common Symptoms of Shorted MOSFET

- Rail voltage pulled to ground immediately (0 V reading on coil output).
- Immediate over-current shutdown on PWM controller.
- Laptop powers on only when MOSFET is removed from circuit.
- Fan spins, LEDs light, but no display — especially when the short is on GPU/VRAM rail.

---

## 2. Testing GPU Power Rails with Multimeter

### Equipment Needed

- Digital multimeter with **diode mode (fast beep)** and **auto-ranging**
- Sharp pointed probes (fine tips for probing small test points)

### Rail Identification

On an RTX 4050 laptop motherboard, the common rails are:

| Rail | Typical Voltage | Typical Resistance to GND |
|---|---|---|
| GPU VCore (largest coil group) | 0.7 V – 1.2 V | ~0.5–10 Ω (very low — normal) |
| VMem (VRAM) | 1.2 V – 1.5 V | ~10–100 Ω |
| PEX / 1.8 V | 1.8 V | ~100–500 Ω |
| 3.3 V | 3.3 V | >1 kΩ |
| 5 V | 5 V | >1 kΩ |
| 12 V | 12 V | >1 kΩ (kΩ range is normal) |
| 19 V (DC-in) | 19 V | >10 kΩ |

### Resistance Testing (Board Unpowered)

1. Set meter to resistance (Ω) or diode mode.
2. Black probe on a solid ground point (screw hole, shield ground, large capacitor negative pad).
3. Red probe on the output side of the power inductor (coil) for the rail you are testing.
4. Compare against the expected ranges above.

**Critical distinction:**
- VCore rails normally read **very low ohms** (<10 Ω, sometimes <1 Ω) due to the GPU's transistor density — this is **not** a short.
- A **true short** reads **0 Ω (or 0.000 V in diode mode)** with the meter beeping continuously.
- If unsure, compare with a known-good board or consult the schematic.

### Voltage Testing (Board Powered)

1. Set meter to DC voltage mode.
2. Black probe on ground.
3. Red probe on the coil output pad or a nearby test point.
4. Expected readings (with laptop turned on):
   - GPU VCore: **0.7–1.2 V**
   - VRAM: **1.2–1.5 V** (typically 1.35 V for GDDR6)
   - PEX: **1.8 V**
   - 3.3 V / 5 V standby rails should be present even before power button.

### Power-On Sequence Check (No Schematic Workaround)

1. Check **19 V / B+** at DC jack and first MOSFET.
2. Check **3 V and 5 V standby** (3VALW, 5VALW) — must be present before pressing power.
3. Press power button → check **RSMRST#** (3.3 V), **PWROK** (3.3 V), **PLTRST#** (3.3 V).
4. Then check GPU VCore, VMem, PEX rails in sequence.

---

## 3. VRAM Chip Replacement Procedure

### When to Replace VRAM

- Visual damage (cracked chip, burnt package)
- Short on VMem rail (resistance <1 Ω after isolating VRAM)
- Artifacts, black screen, or memory errors in GPU diagnostic software (e.g. MATS / Mods)
- Corrosion damage from liquid ingress

### Required Equipment

- Hot air rework station (≥1000 W, precise temperature control)
- PCB pre-heater (recommended, 130–150 °C bottom heat)
- Stereo microscope (7×–45× zoom)
- Fine tweezers
- Kapton tape / aluminum foil for heat shielding
- Solder wick, flux (no-clean tacky flux preferred)
- Solder paste (if pre-balled chips not used)
- Isopropyl alcohol for cleaning

### Removal Procedure

1. **Preheat board** to 130–150 °C using bottom heater or hot air from distance (10 cm, ~30 sec preheat).
2. **Protect surrounding components** — cover GPU core with thick metal plate or aluminum foil. Cover nearby capacitors and small ICs with Kapton tape.
3. **Apply flux** generously around the VRAM chip.
4. **Heat with hot air** set to 375–425 °C (lower temp if bottom preheat is used). Use a nozzle slightly larger than the chip.
5. **Gradual ramp-up** — 30+ seconds to reach ~250 °C. Flux will begin to bubble.
6. **Nudge test** — when solder is fully liquid, the chip will shift slightly with gentle tweezers pressure. Lift it off.
7. **Clean pads** with solder wick and flux, then IPA.

### Installation Procedure

1. **Prepare fresh VRAM chip** — either pre-balled or reball with matching ball diameter (typically 0.3–0.45 mm for GDDR6).
2. **Apply thin flux layer** to PCB pads.
3. **Align chip** — match pin 1 indicator (triangle/dot on chip) with silkscreen marking on PCB.
4. **Heat** with hot air at 375–400 °C until chip settles (self-alignment effect — chip will "float" into position).
5. **Nudge test** gently to confirm all balls have reflowed.
6. Clean flux residue while board is still warm.

### Post-Replacement Testing

1. **Before powering on** — measure resistance on VMem rail. Should match expected range (~10–100 Ω to GND).
   - If shorted: chip may be misaligned, bridged, or defective — rework.
   - If very high resistance (OL): poor solder joints — reflow or reball.
2. **Power on** and check for VMem voltage present.
3. Run GPU memory stress test (e.g. OCCT, FurMark, or MATS).

---

## 4. GPU Reballing / Reflow Procedure

### Reflow vs Reballing — Key Difference

| Factor | Reflow | Reballing |
|---|---|---|
| What it does | Melts existing solder balls to re-seat chip | Removes old balls, applies new ones |
| Equipment | Hot air station + preheater | BGA rework station + stencil + balls |
| Success duration | Weeks–months (temporary) | Years (permanent if done right) |
| Risk | Low | Medium–High |
| Recommended? | Diagnostic only | For actual repair |

### When Reballing Is Appropriate

- GPU not detected in device manager
- Broken solder joints (known BGA failure on that model)
- No display at all (with CPU iGPU disabled)
- After liquid damage / corrosion on BGA pads
- When reflow already failed

### Reballing Procedure (Step-by-Step)

1. **Removal**: Use BGA rework station with bottom preheat (100–120 °C) and top heater. Follow thermal profile: preheat → soak (150–180 °C) → reflow (210–225 °C leaded / 235–250 °C lead-free) → controlled cool-down.
2. **Clean chip**: Wick off old solder from GPU pads. Clean with flux and IPA.
3. **Stencil alignment**: Use a matched BGA stencil for the GPU (e.g. RTX 4050 mobile uses a specific ball pitch and pattern). Align using jig.
4. **Apply balls**: Pour SAC305 or leaded solder balls across stencil. Ensure every hole has one ball.
5. **Tack reflow**: Low heat to just tack balls in place. Remove stencil slowly. Inspect under microscope.
6. **Clean PCB pads**: Wick old solder, clean with flux and IPA.
7. **Apply flux** to PCB pads — thin, even layer.
8. **Place GPU**: Align using perimeter silkscreen marks. Use vacuum pickup tool if available.
9. **Reflow**: Top heat with BGA station. Watch for chip to "settle" / self-align.
10. **Gentle tap** on chip surface while solder is liquid to ensure all joints bond (especially if board is not perfectly flat).
11. **Cool naturally** — no forced cooling (avoids thermal shock).

### Reflow Procedure (Diagnostic / Emergency Only)

1. Preheat board to 100–120 °C.
2. Apply flux around GPU.
3. Heat with hot air (380–400 °C) in circular motion for 2–4 minutes.
4. Watch for chip to "float" — slight movement indicates solder liquefied.
5. Remove heat and let cool naturally under slight weight/pressure.

> **Warning**: Reflow is a temporary fix. BGA underfill (epoxy) cracks are not repaired by reflow — only new balls fix cracked joints permanently.

### The 200 °C Test (Pre-Reballing Diagnostic)

Heat the GPU to 200 °C for 1–2 minutes. If the device works temporarily after cooling, the problem is likely internal bumps. If heating does not help, the GPU core itself may be internally damaged — reballing will not fix it.

---

## 5. Finding Short Circuits on GPU Power Lines

### Step 1: Confirm the Short (Unpowered)

- Multimeter in **diode mode** (preferred for GPU/CPU rails) or resistance mode.
- Black probe on GND, red probe on rail (coil output).
- **0 Ω or 0.000 V beeping** = hard short.
- **Very low but non-zero** (e.g. 0.5–10 Ω on VCore) = normal for GPU core rails.

### Step 2: Visual Inspection

- Look for burn marks, swollen capacitors, cracked MOSFETs, corrosion.
- Check under microscope for solder bridges, especially near BGA chips.

### Step 3: Voltage Injection (The Primary Method)

1. Use a **current-limited bench power supply** (the single most important tool for shorts).
2. Set voltage to **1–2 V max** (never exceed the rail's rated voltage).
3. Set current limit to **1–3 A** (start low, increase slowly).
4. Connect positive to the shorted rail (via coil output pad or large capacitor pad), negative to GND.
5. Power on — the shorted component will draw current and heat up.

### Step 4: Locate the Hot Component

- **Thermal camera**: Hotspot appears within 1–2 seconds (shorted component will be 30–50 °C above ambient).
- **Alcohol spray**: Spray isopropyl alcohol on the board — it evaporates fastest at the shorted component.
- **Finger touch**: Carefully feel for warmth (low voltage only — safe with ≤2 V).
- **Freeze spray**: Spray area; the component that melts frost first is the short.

### Step 5: Isolate and Confirm

- If multiple components share the same rail, remove zero-ohm jumpers or ferrite beads to isolate sections.
- Remove the suspected component and re-check rail resistance.
- If resistance returns to normal, the removed component was the culprit.

### Prime Suspects When You Find a Short

| Rail | Most Likely Culprit |
|---|---|
| 19 V (B+) | High-side MOSFET in buck converter |
| 3.3 V / 5 V standby | Shorted capacitor or PCH/EC |
| GPU VCore | GPU core itself (usually not fixable) or low-side MOSFET |
| VMem (VRAM) | VRAM chip or low-side MOSFET |
| 1.8 V PEX | PCH or GPU PEX rail |

> **Common rule of thumb**: A shorted MOSFET on the VRAM power rail often means all VRAM ICs + GPU are dead.

---

## 6. Tools Needed for Board-Level GPU Repair

### Essential Tools (Minimum Viable Setup)

| Tool | Specifications | Recommended Models |
|---|---|---|
| Digital Multimeter | Fast continuity beep, auto-ranging, diode mode | Fluke 115 / 87V, Brymen BM235 |
| Hot Air Rework Station | ≥1000 W, stable airflow, accurate temp control | Quick 861DW, Atten ST-862D |
| Soldering Station | Temperature-controlled, fine tips | Hakko FX-888D / T12 stations |
| Bench Power Supply | Adjustable voltage (0–30 V) and current limit (0–5 A min) | Korad KA3005D, Rigol DP832 |
| Stereo Microscope | 7×–45× zoom, trinocular preferred, 0.5× Barlow lens | AmScope SM-4TP, Andonstar |

### Highly Recommended

| Tool | Purpose |
|---|---|
| PCB Pre-heater / Infrared Bottom Heater | Prevents board warpage during BGA work |
| BGA Rework Station (top + bottom heat) | Professional GPU reballing |
| Thermal Camera (board-level resolution) | Instant short circuit detection |
| Ultrasonic Cleaner | Cleaning flux and corrosion after liquid damage |
| Oscilloscope | Verifying PWM signals, gate drive waveforms, serial buses |

### Consumables

- Flux (tacky no-clean, and liquid rosin)
- Solder wick (various widths)
- Leaded solder (Sn63/Pb37, 0.5–0.8 mm)
- Solder balls (e.g. SAC305, 0.3–0.6 mm depending on component pitch)
- BGA stencils (matched to GPU/VRAM package)
- Kapton tape
- Isopropyl alcohol (≥99%)
- Thermal paste (high-quality, e.g. Honeywell PTM7950, Thermal Grizzly)
- Anti-static mat and wrist strap

### Nice to Have

- Freeze spray (for short detection without thermal camera)
- ESR meter (testing capacitors in-circuit)
- Logic analyzer (debugging strap resistors, I²C communication)
- Hot plate for preheating small boards

### Approximate Budget

| Setup Level | Cost (India, INR) |
|---|---|
| Beginner (multimeter + soldering iron + basic hot air) | ₹8,000 – ₹15,000 |
| Intermediate (+ microscope + bench PSU + preheater) | ₹25,000 – ₹50,000 |
| Professional (+ thermal camera + BGA station + oscilloscope) | ₹1,00,000 – ₹2,50,000+ |

---

## 7. Finding & Hiring Reputable Repair Shops in India

### What to Look For

- **Specialized chip-level service center** (not a general laptop repair shop that only swaps boards)
- **Equipped with**: BGA rework station, microscope, thermal camera, oscilloscope, bench PSU
- **Transparent diagnostic fee** (typically ₹300–₹500, adjusted against repair cost)
- **Warranty** offered on repairs (3–12 months is standard for chip-level work)
- **Willing to share** diagnostic findings and photos before proceeding
- **Experience** with your specific GPU generation (RTX 40 series requires newer reballing profiles)

### Reputable Service Centers Mentioned in Sources

| Shop | Location | Specialty | Contact |
|---|---|---|---|
| Blue Chip Laptop Servicing | Kochi, Kerala | 25+ years, BGA GPU/CPU reballing, RTX series | +91 9447108021 |
| Xigox | DN Nagar / GTB Nagar, Mumbai | Chip-level, GPU reballing, VRAM replacement | +91 7499761196 |
| IndiRepair | Mumbai (multiple lines) | Motherboard chip-level repair, free pickup/drop | Website: indirepair.in |
| Asus Service Center Near Me | Pan-India (20+ cities) | GPU, VRAM, IC repair for Asus ROG/TUF | +91 8920617429 |
| Cubicor | India (online + centers) | Chip-level, BIOS, GPU section repair | blogs.cubicor.in |

### How to Vet a Shop

1. **Ask specific questions**: "Do you have a BGA rework station? A thermal camera? An oscilloscope?"
2. **Request references** or Google Maps reviews mentioning "GPU reballing" or "chip level repair".
3. **Check forums** (Badcaps.net, r/IndianGaming on Reddit, TechEnclave) for recommendations.
4. **Get a diagnostic first** — a proper shop should quote after diagnosis, not blindly.
5. **Avoid** shops that immediately recommend motherboard replacement without attempting chip-level diagnostics.

### Red Flags

- No diagnostic fee but vague quotes over the phone
- "We can fix anything" without asking model/symptoms
- No warranty offered
- One-day turnaround for GPU reballing (proper BGA work takes 2–4 days minimum)
- Refuses to show their equipment or workshop

---

## 8. Cost Estimates for Different Repair Types

### India Market Estimates (INR, 2025–2026)

| Repair Type | Cost Range (INR) | Typical Turnaround |
|---|---|---|
| Diagnostic / Inspection Fee | ₹300 – ₹500 | 1 hour – 1 day |
| Power IC / MOSFET Replacement | ₹2,000 – ₹4,000 | 1–2 days |
| Charging IC Repair | ₹2,500 – ₹4,500 | 1–2 days |
| Capacitor / Resistor Replacement | ₹1,000 – ₹2,500 | Same day |
| Backlight / Display IC Repair | ₹2,000 – ₹3,500 | 1–2 days |
| GPU BGA Reballing | ₹4,000 – ₹8,000 | 2–4 days |
| GPU Reflow (temporary) | ₹1,500 – ₹3,000 | Same day |
| VRAM Chip Replacement (per chip) | ₹2,000 – ₹5,000 | 2–4 days |
| Full GPU + VRAM Replacement | ₹7,000 – ₹15,000 | 3–7 days |
| BIOS / Firmware Repair | ₹1,500 – ₹3,000 | 1–2 days |
| Motherboard Replacement (used board) | ₹8,000 – ₹25,000+ | 3–7 days |
| Motherboard Replacement (new / OEM) | ₹15,000 – ₹40,000+ | 5–14 days |

### Pricing Factors

- **Gaming laptops** (ROG, Legion, Predator, Omen) command higher prices due to complexity.
- **Non-gaming** or thin-and-light models with soldered GPU are typically cheaper for repair.
- **Part availability**: Rare/imported VRAM chips or MOSFETs add cost.
- **Urgency**: Express turnaround adds 30–50% premium.

### Repair vs Replace Decision

| Threshold | Action |
|---|---|
| Repair cost < 40% of laptop's current resale value | Repair |
| Repair cost 40–60% of resale value | Get a second opinion; consider replacing |
| Repair cost > 60% of resale value | Replace laptop |

---

## 9. Signs That Board-Level Repair Is Possible vs Motherboard Replacement

### Good Candidates for Board-Level Repair

- **Laptop shows partial life**: fans spin, LEDs light, but no display
- **External monitor works** but internal display does not (GPU/mux issue vs dead dGPU)
- **GPU detected in device manager** but with error code 43 or 10
- **Intermittent issues**: artifacts appear after warming up, or crash under load
- **Power-related faults**: no power, no charging, random shutdowns with specific error patterns
- **No physical PCB damage** (no burnt areas larger than a coin)
- **Liquid damage with limited corrosion** (can be cleaned and repaired)
- **Single voltage rail is missing** but others are present (isolated MOSFET/IC failure)

### Signs Replacement Is Necessary

- **GPU core is internally shorted** (rail reads 0 Ω even after removing MOSFETs and VRAM)
- **Multiple BGA chips failed** (GPU + PCH + VRAM — heat damage is widespread)
- **Physical PCB crack** or broken traces in multiple layers
- **Severe liquid damage with board-layer corrosion** and lifted pads
- **Burnt area larger than a coin** (PCB carbonization creates conductive paths)
- **Reballing already failed** previously (GPU die itself is likely damaged)
- **Proprietary chip failure** (e.g. Apple T2, Intel PCH with integrated GPU/CPU)
- **Repair cost > 60% of laptop value**
- **Board unavailable** for repair and no schematics/boardview exist

### Quick Decision Matrix

| Symptom | Likely Repairable? | Action |
|---|---|---|
| No power, 0 V on all rails after DC-in | Yes | Check DC-in MOSFETs, charging IC |
| Fans spin, no display, GPU not detected | Maybe | Try GPU reflow diagnostic → reball or replace GPU |
| Artifacts on screen, VRAM error in tests | Yes | Replace specific failed VRAM chip(s) |
| Random shutdowns under GPU load | Yes | Check power delivery MOSFETs, capacitors, thermal paste |
| Black screen, 0 Ω on GPU VCore | No | GPU core is dead — replace motherboard |
| Liquid damage, board visibly corroded | Maybe | Ultrasonic clean, inspect for lifted pads/traces |
| Multiple failed reball attempts | No | GPU die has internal bond-wire failure — replace board |

---

## 10. Common Failure Points on Laptop GPU Power Delivery

### RTX 4050 / Ada Lovelace Mobile Specific Observations

- **TDP/power limit throttling**: Many OEMs configure RTX 4050 to run at 35–55 W default, with a cap of ~90–115 W max. Power delivery systems are often designed to the minimum spec, leaving little margin for degradation.
- **Reliability voltage limit**: RTX 4050/4060/4070 mobile GPUs have a firmware-enforced voltage cap (typically 0.925 V on early production, raised to 0.985 V on later batches). This prevents pulling full TDP and can mask power delivery issues.
- **Single-phase VRAM power**: Budget RTX 4050 implementations often use a single power phase for VRAM — if that MOSFET fails, all VRAM is affected.

### Common Physical Failure Points

| Component | Failure Mode | Cause |
|---|---|---|
| **High-side MOSFET** (GPU VCore phase) | Drain-Source short | Thermal stress, overcurrent, ESD |
| **Low-side MOSFET** (GPU VCore phase) | Drain-Source short | Usually kills the entire VCore rail; often indicates GPU core is also dead |
| **VRAM power MOSFET** (e.g. AON6930 dual MOSFET) | Drain-Source short | Kills VMem rail; very often takes VRAM ICs + GPU with it |
| **Bootstrap capacitor** (100 nF ceramic near each driver) | Cracked / shorted | Voltage spikes, thermal cycling |
| **PWM controller / driver IC** (e.g. NCP81599, ISL9538) | No gate drive output | Overvoltage, liquid damage, thermal stress |
| **GPU core BGA solder balls** | Cracked joints (underfill failure) | Thermal cycling, physical shock, high operating temps |
| **VRAM BGA solder balls** | Cracked / cold joints | Same as above — manifests as artifacts or no display |
| **DC-in MOSFETs** (PQB11, PQB12 on many Acer/Nitro boards) | Short D-S | Adapter surges, poor soldering |
| **Filter capacitors near GPU** | Short circuit | Age, voltage spikes, physical damage |
| **Current-sense resistors** | Open circuit / drifted | Overcurrent, corrosion |

### Why RTX 4050 Is Particularly Vulnerable

- **Lower-tier power delivery**: Budget gaming laptops with RTX 4050 use fewer VRM phases (typically 3–4 for VCore, 1 for VMem).
- **Higher thermal density**: Smaller GPU die (AD107) concentrates heat in a smaller area, stressing nearby power components.
- **Dynamic Boost interaction**: When CPU and GPU share thermal/power budgets, the power delivery sees rapid current transients that can stress MOSFETs and capacitors.

---

## 11. Testing Capacitors, Inductors, and Resistors Around GPU

### Safety First

- **Discharge the board** fully before any resistance testing.
- **Unplug all power** and remove battery.

### Testing Capacitors

#### Using Multimeter (Short / Open Test)

1. Set to **resistance (Ω) mode**.
2. Discharge capacitor by shorting leads through a 1 kΩ resistor for a few seconds.
3. Place probes on both leads.
   - **Gradually increasing resistance** (from a few Ω toward OL): normal — capacitor is charging.
   - **Near 0 Ω and stays there**: shorted capacitor — **replace**.
   - **OL immediately and stays**: open capacitor — **replace**.
   - **Stable low value** (e.g. 2 Ω): shorted — **replace**.

#### Using ESR Meter (Preferred for In-Circuit Testing)

- Shorted capacitors show **very low ESR** (<1 Ω when they should be higher).
- Open capacitors show **infinite ESR**.
- Bulging capacitors should be replaced regardless of meter reading.

#### Large GPU Core Filter Capacitors (MLCC / Tantalum)

- On GPU VCore rail, hundreds of tiny capacitors sit parallel — finding one shorted among them is difficult.
- **Voltage injection method** (1 V, 1–3 A) + thermal camera is the only practical approach.
- The shorted capacitor will heat up visibly within seconds.

### Testing Inductors (Coils / Chokes)

1. Set multimeter to **resistance (Ω) or continuity mode**.
2. Place probes on both pads of the inductor.
   - **0.5–10 Ω**: normal (varies by inductance value; check datasheet if available).
   - **Near 0 Ω**: shorted inductor (rare; usually the downstream component is shorted, not the coil itself).
   - **OL**: open inductor — **replace**.
3. **Comparing coils**: In a multi-phase VRM (e.g. 3–4 coils near GPU), all should read approximately the same resistance. Significantly different readings indicate a problem.

#### Thermal Test (Powered)

- Run GPU under load for 5–10 minutes.
- Touch each coil (carefully, they get hot).
- One coil **>20 °C hotter** than its neighbors indicates a shorted downstream component (MOSFET or GPU core) — not a faulty coil.

### Testing Resistors

1. Set multimeter to **Ω mode**.
2. Measure across the resistor.
3. Compare reading to:
   - **Resistor color code** (if no schematic available).
   - **Schematic or boardview** (the proper way — always consult schematic for exact values).

#### Key Resistors to Check

| Type | Location | Failure Sign |
|---|---|---|
| **VRAM strap resistors** (e.g. near GPU) | Tiny 0402/0603 resistors | Drifting value causes wrong VRAM configuration |
| **Current-sense resistors** (e.g. 0.005 Ω, 0.010 Ω) | Between inductor and load | Open = no rail voltage; drifted = incorrect current limiting |
| **Voltage feedback resistors** | Between VOut and FB pin on regulator | Drifted = wrong output voltage |
| **Pull-up/pull-down resistors** (I²C, EN signals) | Near PWM controller, GPU | Open = rail not enabled |

---

## 12. Safety Precautions for GPU Power Circuits

### Electrical Safety

1. **Always disconnect AC power and battery** before probing any circuit with resistance/continuity mode.
2. **Use a current-limited bench power supply** when powering boards with known shorts. Start at 1 V / 1 A and increase slowly.
3. **Never inject more voltage than the rail's rating** — GPU VCore is typically ≤1.2 V. Injecting 3.3 V or 5 V can destroy the GPU core instantly.
4. **Capacitors can hold lethal charge** — discharge all large capacitors through a resistor before handling. The 19 V bulk caps can deliver a painful shock.
5. **Do not probe live circuits with multimeter in continuity/resistance mode** — this shorts pins through the meter and can destroy both the meter and the board.
6. **Inspect cables and probes** for frayed wires or cracked insulation before use.

### ESD (Electrostatic Discharge) Precautions

- **Always wear an anti-static wrist strap** connected to a grounded surface.
- **Work on an anti-static mat**.
- **Touch an unpainted metal surface** (chassis ground) before handling any board.
- **Handle boards by edges** — avoid touching component pins, BGA substrate, or exposed traces.
- **Keep components in anti-static bags** when not in use.

### Thermal Safety

1. **Hot air stations reach 400+ °C** — burns occur instantly. Use proper nozzles and stands.
2. **Preheaters bring the whole board to 100–150 °C** — use heat-resistant gloves when handling the board.
3. **Do not use forced cooling** (compressed air, fans) after reballing — thermal shock cracks solder joints.
4. **Overheating boards can delaminate** — never exceed 250–260 °C on laptop PCBs (typical Tg of FR-4 used in laptops is ~140–170 °C).
5. **Flux smoke is an irritant** — use fume extraction or work in a ventilated area.

### Chemical Safety

- Isopropyl alcohol is **flammable** — keep away from open flames and hot air stations.
- Use flux in moderation — excessive flux residue can cause leakage currents.
- **Wear safety glasses** — solder splatters and flux spatter are common during hot air work.

### Board-Specific Precautions

- **Never lift a BGA chip by prying** — always wait until solder is fully liquid (use the nudge test).
- **Use bottom preheat** for any BGA work — reduces thermal gradient and prevents board warp.
- **Do not exceed 2 V / 2 A on CPU/GPU core rails** during short circuit injection testing.
- **Secure the board firmly** when using hot air — air pressure can blow small components off the board.

---

## 13. Using Thermal Camera or Freeze Spray to Find Shorts

### Thermal Camera Method

#### Equipment

- Board-level thermal camera (e.g. FLIR ONE Pro, Seek Thermal, Hti HT-18)
- Minimum resolution for board work: **160×120 px** (marginal), **240×180 px** (practical), **640×480 px** (ideal)
- Lens close-focus capability (macro lens or close-up adapter helps for small components)

#### Procedure

1. **Confirm the short** first with multimeter (resistance near 0 Ω on the rail).
2. **Connect current-limited bench PSU** — set to 1–2 V, current limit 1–3 A.
3. **Inject power** to the shorted rail (positive to coil/capacitor pad on that rail, negative to GND).
4. **Scan the board** with thermal camera held 10–30 cm away.
5. **Observe** — the shorted component will appear as a hotspot within 1–5 seconds. It may be 10–50 °C hotter than surrounding area.
6. **Mark the hotspot**, then power off and confirm with multimeter (remove the component and re-test resistance).

#### What You Will See

| Symptom | Interpretation |
|---|---|
| One MOSFET dramatically hotter (e.g. 60 °C vs 25 °C) | That MOSFET is shorted |
| Capacitor heating up | Shorted capacitor — replace |
| GPU die area hot | GPU core is internally shorted (likely dead) |
| VRAM chip hot | That VRAM chip is shorted — replace |
| No hotspot at all | Short may be in a different rail, or the current limit is set too low |

### Freeze Spray Method (Low-Cost Alternative)

1. Inject voltage as above (1–2 V, 1–3 A).
2. Spray freeze spray across the suspect area. The board will frost over evenly.
3. The shorted component heats up faster and melts the frost first — it becomes visibly clear.
4. Alternatively, frost may evaporate instantly on the hot component, creating a dry spot.

### Alcohol Drop Method (No Thermal Camera)

1. Inject voltage (1–2 V, 1–3 A).
2. Douse the area with isopropyl alcohol.
3. The shorted component will cause the alcohol to **evaporate rapidly** in that spot (visible bubbling/steaming).
4. Refine by using a dropper to apply alcohol to individual components until you find the one that evaporates fastest.

### Rosin Smoke Trick (Quick Visual Confirmation)

1. Apply a small amount of rosin flux to suspected area.
2. Inject voltage (1–2 V, 1 A).
3. The shorted component heats the flux to its smoke point — smoke will rise from exactly the faulty part.

### Thermal Camera — Common Pitfalls

- **Reflective surfaces** (metal shields, bare copper) give false readings — use aluminum foil tape or apply a flat black coating (dry-erase marker works) to reduce reflections.
- **Airflow from nearby fans** distorts readings — work in a still-air environment.
- **Too far away**: small components (0201, 0402) need close focus or macro lens.
- **Low resolution**: 160×120 cameras can detect a hotspot but cannot isolate the specific component among multiple adjacent ones.
- **Confirmation always required**: thermal imaging tells you *where*; multimeter tells you *what*. Always confirm with diode/resistance measurement after identifying the hot component.

---

## Appendix: Recommended Reading & Resources

- **Repair.Wiki**: Nvidia Pascal / Turing / Ada GPU diagnosing guides
- **Badcaps.net forums**: Laptop motherboard troubleshooting threads (search for your specific motherboard model)
- **Boardrepair.me**: GPU and MOSFET testing guides
- **YouTube channels**: Learn Electronics Repair, Electronics Repair Basics_ERB, Louis Rossmann (archive)
- **Schematic sources**: Badcaps.net donation-accessible schematics, forum requests

---

*Disclaimer: Board-level GPU repair requires specialized tools, skills, and carries risk of total motherboard loss. This guide is for educational purposes. When in doubt, consult a professional chip-level repair technician.*
