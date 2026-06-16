# The Complete Guide to Thermal Pads for Laptop GPU Repair

## Table of Contents

1. [How to Choose the Right Thermal Pad Thickness](#1-how-to-choose-the-right-thermal-pad-thickness)
2. [Thermal Pad Materials Comparison](#2-thermal-pad-materials-comparison)
3. [Thermal Pad vs Thermal Putty](#3-thermal-pad-vs-thermal-putty)
4. [Specific Recommendations for RTX 4050 Laptops](#4-specific-recommendations-for-rtx-4050-laptops)
5. [How Ants & Bugs Damage Thermal Pads](#5-how-ants--bugs-damage-thermal-pads)
6. [How to Clean Ant-Damaged Motherboard Areas](#6-how-to-clean-ant-damaged-motherboard-areas)
7. [Thermal Pad Placement Guide with Diagrams](#7-thermal-pad-placement-guide-with-diagrams)
8. [Common Mistakes When Replacing Thermal Pads](#8-common-mistakes-when-replacing-thermal-pads)
9. [How Thickness Affects GPU Core Contact & Pressure](#9-how-thickness-affects-gpu-core-contact--pressure)
10. [Thermal Paste Application Techniques for Laptop GPUs](#10-thermal-paste-application-techniques-for-laptop-gpus)
11. [Proper Disassembly & Reassembly for Good Contact](#11-proper-disassembly--reassembly-for-good-contact)
12. [How to Test Thermal Performance After Replacement](#12-how-to-test-thermal-performance-after-replacement)

---

## 1. How to Choose the Right Thermal Pad Thickness

### Why Thickness Matters
Thermal pad thickness is the single most critical factor. An incorrect thickness causes either air gaps (too thin) or prevents the heatsink from seating on the GPU die (too thick), both of which ruin thermal performance.

### Measurement Methods

#### Method A: Clay/Gap-Filling Test (Most Accurate)
1. Place a small ball of **non-conductive modeling clay** (or Blu Tack wrapped in plastic film) on the component.
2. Mount the heatsink and tighten screws fully.
3. Remove the heatsink and measure the **compressed clay thickness** with digital calipers.
4. This gives you the exact gap distance.

#### Method B: Feeler Gauge Method
- Use a set of feeler gauges to measure the gap between the component top and the heatsink contact surface.
- Slide the gauge until you feel a **snug but not tight** fit.
- Record that thickness.

#### Method C: Digital Caliper Measurement (Old Pads)
- Measure the old pads after removal, but **add 15-25%** to account for years of compression.
- Old pads are often squashed thinner than the original spec.

#### Method D: The Compression Test (Quick Check)
1. Apply a **small dot of thermal paste** on a VRAM chip.
2. Install the heatsink and tighten screws fully.
3. Remove the heatsink.
4. If the paste is **flattened & spread** = correct thickness. If **untouched** = pads are too thick.

### General Thickness Guidelines

| Component | Typical Thickness | Notes |
|---|---|---|
| GPU VRAM (GDDR6/GDDR6X) | 0.5mm - 1.0mm | Too thick here kills GPU die contact |
| VRM / MOSFETs | 1.0mm - 1.5mm | Uneven board heights |
| Chokes / Inductors | 1.5mm - 2.0mm | Typically need thicker pads |
| CPU VRM | 1.0mm | |

### Brand-Specific References

| Brand | VRAM | VRM |
|---|---|---|
| Lenovo Legion (5, 7, Y-series) | 1.0mm | 1.0mm |
| Dell Alienware / G-series | 1.0mm (some 0.5mm) | 1.5mm |
| ASUS ROG / TUF | 0.5mm | 1.0mm - 1.25mm |
| Acer Predator / Nitro | 1.0mm | 1.0mm or 1.5mm |
| MSI Gaming (GE, GS, GP) | 1.0mm | 1.0mm |

### Rules of Thumb
- **Memory chips (VRAM):** 0.5 - 1.0 mm
- **CPU/GPU die area:** 1.0 - 1.5 mm
- **NVMe SSD controllers:** 1 mm (small chips), 0.5 mm (larger chips)
- Most pads compress **20-30%** \u2014 if a gap is 1mm, buy a 1.2-1.5mm pad
- When in doubt, err on the side of **slightly thicker + very soft** pads
- **Always verify with a dry-fit imprint test** before applying paste

---

## 2. Thermal Pad Materials Comparison

### Silicone-Based Pads

| Property | Value |
|---|---|
| Thermal Conductivity | 1 - 15 W/mK |
| Cost | Low |
| Electrical Conductivity | Non-conductive (safe) |
| Compressibility | Good, varies by Shore hardness |
| Lifespan | 2-4 years before hardening |
| Outgassing | Yes (volatile siloxanes) \u2014 can fog optics |

**Best for:** General-purpose use, VRAM, VRM, budget builds.

### Graphene / Graphite Pads (e.g., Thermal Grizzly Carbonaut, KryoSheet)

| Property | Value |
|---|---|
| Thermal Conductivity | 60+ W/mK (up to 62.5) |
| Cost | High |
| Electrical Conductivity | **Conductive** \u2014 must be careful |
| Compressibility | Low (rigid foil) |
| Lifespan | Almost unlimited (no liquid components) |
| Outgassing | None |

**Best for:** CPU/GPU direct die, long-term stability. **Risky for VRAM** due to electrical conductivity. Must be precisely cut to avoid short circuits.

### Phase-Change Pads (e.g., Honeywell PTM7950, Thermal Grizzly Phase Sheet PTM)

| Property | Value |
|---|---|
| Thermal Conductivity | >6.5 W/mK (when melted) |
| Thermal Resistance | 0.048 K/W at 22\u00b5m |
| Cost | Medium-High |
| Electrical Conductivity | Non-conductive |
| Compressibility | Solid at room temp, becomes fluid-like at >45\u00b0C |
| Lifespan | Very long, no drying out, no pump-out |

**Best for:** GPU/CPU die replacement for paste. Requires **burn-in cycles** (10+ thermal cycles) to reach full performance. Melting begins at ~40\u00b0C, fully liquid at ~55\u00b0C.

### Copper Shims

| Property | Value |
|---|---|
| Thermal Conductivity | ~400 W/mK |
| Cost | Low-Medium |
| Electrical Conductivity | **Conductive** |
| Compressibility | None (rigid) |
| Risk | High \u2014 can crack die if too thick |

**Best for:** Only when gap is known exactly and you need maximum conductivity. **Not recommended** for laptop repair due to zero tolerance for error.

### Comparison Summary

| Material | Conductivity | Cost | Safety | Ease of Use | Best Application |
|---|---|---|---|---|---|
| Silicone | Low-Mid | $ | Safe | Easy | VRAM, VRM, general |
| Graphene/Graphite | Very High | $$$ | Risky (conductive) | Moderate | Direct die (experts) |
| Phase-Change | High | $$ | Safe | Moderate | GPU/CPU die replacement |
| Copper | Extreme | $ | Risky (rigid) | Hard | Desktop GPU mods only |

---

## 3. Thermal Pad vs Thermal Putty \u2014 Which Is Better for Laptops?

### Thermal Putty (e.g., K5 PRO, Upsiren UX Pro, TG Putty Advance)

**Advantages:**
- **Self-adjusting:** Works across 0.1mm to 3.0mm gaps automatically
- **No thickness guessing needed** \u2014 eliminates the #1 cause of failed repairs
- Low contact pressure required \u2014 won't lift the heatsink off the GPU die
- Perfect for uneven VRM/VRAM heights
- No pump-out, no drying out
- One material for the entire board

**Disadvantages:**
- Messy to apply
- Thermal conductivity is generally lower than premium pads
- Can be squeezed out if too much is used
- Harder to remove later

### Solid Thermal Pads

**Advantages:**
- Clean installation
- Predictable thickness when chosen correctly
- Higher peak thermal conductivity available (12-15 W/mK premium pads)
- Easier to rework

**Disadvantages:**
- **Must know exact thickness** \u2014 wrong choice can destroy thermal performance
- Hard pads can lift the heatsink off the GPU die
- Multiple thicknesses needed for different zones
- Hardens over time

### Verdict for Laptops

**Thermal putty is the safer, more modern choice** for most laptop VRAM/VRM applications, especially when the factory pad thickness is unknown. Many professional repair technicians now use putty exclusively for secondary components.

For the **GPU and CPU die**, use a **phase-change pad (PTM7950)** or high-quality thermal paste \u2014 not putty and not thick thermal pads.

| Location | Best Material |
|---|---|
| GPU die | PTM7950 or thermal paste |
| CPU die | PTM7950 or thermal paste |
| VRAM | Thermal putty or soft pads |
| VRM/MOSFETs | Thermal putty or soft pads |
| Chokes/Inductors | Thermal putty |

---

## 4. Specific Recommendations for RTX 4050 Laptops

The RTX 4050 laptop GPU uses **GDDR6** memory (not GDDR6X), which runs cooler than higher-tier RTX cards. However, proper pad selection is still critical.

### Recommended Thickness (General RTX 4050 Laptops)

| Component | Thickness | Notes |
|---|---|---|
| GPU VRAM | 1.0mm | Use soft pads or putty |
| GPU VRM / MOSFETs | 1.0mm - 1.5mm | Measure gap, use putty if unsure |
| Chokes | 1.5mm - 2.0mm | Usually thickest pads on board |
| CPU VRM | 1.0mm | |

### Recommended Products

**For GPU/CPU die:**
- **Honeywell PTM7950** \u2014 phase-change, best-in-class for laptops
- **Thermal Grizzly Phase Sheet PTM** \u2014 good alternative to PTM7950
- **Thermal Grizzly Kryonaut** \u2014 traditional paste (needs yearly replacement)

**For VRAM/VRM (solid pads):**
- **Gelid GP-Extreme** (12 W/mK) \u2014 soft, conforms well
- **Thermalright Odyssey** (12.8 W/mK) \u2014 excellent performance
- **Arctic APT2560** (6 W/mK) \u2014 budget option
- **Laird HD90000** \u2014 industry standard, very soft

**For VRAM/VRM (putty):**
- **Upsiren UX Pro Ultra** \u2014 best measured performance (10.5 W/mK effective)
- **Thermal Grizzly TG Putty Advance** (8.2 W/mK)
- **Laird Tputty 607** (8.0 W/mK)
- **Halnziye HY2310** (8.4 W/mK)

### Where to Buy Thickness Data for Your Specific Model

- Check `thermalpadguide.com` for your exact laptop model
- Search Reddit (`r/GamingLaptops`, `r/GPURepair`) for teardown threads
- Use the **clay method** if no data exists
- **Thermal putty eliminates the need for model-specific thickness data**

---

## 5. How Ants & Bugs Damage Thermal Pads

### Known Incidents
Multiple documented cases (Reddit, TechSpot, Tom's Hardware 2024) show fire ants and crazy ants infesting PCs and laptops, specifically targeting:

- **Thermal pads on VRAM** \u2014 ants eat through the soft silicone material
- **Thermal paste on GPU/CPU** \u2014 paste is consumed, leaving dry, cracked residue
- **Nesting inside heatsink fins** \u2014 blocks airflow

### Why Ants Are Attracted
- **Heat** \u2014 electronics provide warmth that colonies seek
- **Electrical fields** \u2014 fire ants are electrotactic (attracted to electrical fields)
- **Pheromone trails** \u2014 once one ant finds the thermal paste, it leaves a trail for others
- **Organic compounds** \u2014 some thermal pastes contain esters or oils that ants find edible

### Damage Profile
| Symptom | Cause |
|---|---|
| GPU temp +20\u00b0C higher | Eaten thermal pads on VRAM |
| Hotspot delta >20\u00b0C | Uneven pressure from missing pad material |
| Random shutdowns | Short circuits from ant bodies / debris |
| Ants visible inside fans/heat sink | Active infestation |
| Dead ants + debris on motherboard | Nesting activity |

---

## 6. How to Clean Ant-Damaged Motherboard Areas

### Safety First
1. **UNPLUG** the laptop and remove the battery immediately
2. Move the device to an open, well-ventilated area (garage or outdoor table)
3. Wear an **anti-static wrist strap**

### Step-by-Step Cleaning

#### Step 1: Remove Visible Ants
- Use **compressed air** to blow ants out of vents, heatsink fins, and crevices
- Hold the can upright \u2014 never tilt it (liquid propellant damages electronics)

#### Step 2: Disassemble
- Remove heatsink, fans, and any modular components
- Isolate the motherboard on a clean, static-free surface

#### Step 3: Dry Debris Removal
- Use a **soft anti-static brush** (or clean makeup brush) to gently sweep away ant bodies, eggs, and frass
- Pay special attention to:
  - Around VRAM chips
  - VRM MOSFETs
  - Heatsink contact areas
  - Fan hubs and bearings
  - PCIe and RAM slots

#### Step 4: Chemical Cleaning
- Use **99% isopropyl alcohol (IPA)** \u2014 never 70% (too much water = corrosion risk)
- Dip **cotton swabs** in 99% IPA and gently wipe:
  - Corroded contacts
  - Pheromone trails (ants follow these back)
  - Areas where ants nested
  - Old thermal paste/pad residue
- For stubborn corrosion on solder joints: use a **soft toothbrush** dipped in 99% IPA

#### Step 5: Remove Pheromone Trails
- IPA breaks down ant pheromones \u2014 important to prevent re-infestation
- Wipe down the entire motherboard surface, case interior, and cables

#### Step 6: Drying
- Let the motherboard air-dry for **minimum 2 hours** (24 hours is safer)
- Use compressed air to blow out any trapped liquid from under components
- Optional: place in warm (not hot) area or use a food dehydrator at 50\u00b0C for 2 hours

#### Step 7: Treat the Surroundings
- Place **ant baits** near the laptop location \u2014 this kills the colony
- Do NOT use liquid insecticide sprays on or near electronics
- Seal any entry points (cable gaps, vents) with tape or mesh

### What NOT to Do
| Action | Why |
|---|---|
| Use 70% isopropyl alcohol | Too much water causes corrosion |
| Use household cleaners (Windex, bleach) | Leaves conductive residue |
| Water rinse | Destroys electronics |
| Liquid insecticide spray | Conductive, causes shorts |
| Vacuum cleaner on board | Static discharge risk |
| Power on before fully dry | Short circuits |

---

## 7. Thermal Pad Placement Guide with Diagrams

### Typical Laptop GPU Heatsink Layout

```
        [=== CPU Die ===]    [=== GPU Die ===]
              |                      |
        [Paste/PTM]             [Paste/PTM]
              |                      |
        +-----+----------------------+-----+
        |  [CPU VRM]          [GPU VRM]    |
        |  1.0-1.5mm          1.0-1.5mm    |
        |                                     |
        | [CHOKES]           [GPU VRAM x4-8] |
        |  1.5-2.0mm          0.5-1.0mm each |
        |                                     |
        +-------------------------------------+
                         |
                   [Heatsink]
                   [Assembly]
```

### Where Pads Go \u2014 Component Roles

```
VRAM Chips (4, 6, or 8 around GPU)
    [###] [###] [###] [###]  <-- 0.5-1.0mm pads
    [###] [###] [###] [###]
     ^--- Each chip gets its own pad or a continuous strip

GPU Die (Center)
    [PASTE or PTM7950]  <-- NEVER use a pad here (too thick)

VRM Power Stages (MOSFETs, DrMOS)
    [###] [###] [###] [###] [###]  <-- 1.0-1.5mm pads
     ^--- Usually one continuous strip covering all stages

Chokes / Inductors (near VRM)
    [###] [###] [###]  <-- 1.5-2.0mm pads
     ^--- Taller components

Backplate (underside of motherboard)
    [###] <-- Sometimes 0.5-1.0mm pads on backside VRAM/VRM
```

### Pad Sizing Rules
- Cut pads **slightly smaller** than the component footprint \u2014 overhang can prevent heatsink seating
- Each VRAM chip typically gets a separate 8x10mm or 10x12mm piece
- VRM stages can share one long strip
- Never bridge pads between components of different heights

### Visual: Correct vs Incorrect Placement

```
CORRECT:
  [Component]    [Component]
  [==PAD==]      [==PAD==]
      |              |
  [==Heatsink==]

INCORRECT - Overhang:
  [Component]    [Component]
  [====PAD====]   (pad overhangs edge)
      |
  [Heatsink]   <-- pad prevents flush contact

INCORRECT - Too Small:
  [Component]    
  [==PAD==]  (doesn't cover full chip)
      |
  [Heatsink]  <-- exposed chip edge has no cooling
```

---

## 8. Common Mistakes When Replacing Thermal Pads

### Mistake #1: Using Pads That Are Too Thick (#1 Killer)
- Prevents the heatsink from contacting the GPU/CPU die
- Causes **+15-30\u00b0C** on the core while VRAM stays cool
- **Fix:** Always dry-fit test before final assembly

### Mistake #2: Using Pads That Are Too Thin
- Creates air gaps \u2014 pads don't touch the heatsink
- **Fix:** Use the clay method to verify gap

### Mistake #3: Leaving the Protective Film On
- One side of the pad has a protective film \u2014 **both must be removed**
- Missing a film creates an insulating plastic layer = thermal disaster
- **Fix:** Double-check both sides before installing

### Mistake #4: Mixing Hard and Soft Pads Incorrectly
- Hard pads resist compression and can tilt the heatsink
- Soft pads conform but can "creep" over time
- **Fix:** Use soft pads (Shore 00-40) for laptop applications

### Mistake #5: Not Cleaning Surfaces Properly
- Old pad residue, dust, or oil prevents proper contact
- **Fix:** Clean component tops and heatsink surface with 99% IPA

### Mistake #6: Pad Shifting During Assembly
- Pad moves off the component when you lower the heatsink
- **Fix:** Use slightly tacky pads, or secure with a tiny dot of thermal paste

### Mistake #7: Stacking Pads to Change Thickness
- Two 1mm pads stacked = much higher thermal resistance
- **Fix:** Use the correct single-thickness pad or thermal putty

### Mistake #8: Using Electrically Conductive Pads Where Not Safe
- Graphite pads (Carbonaut, KryoSheet) are conductive
- If they touch nearby SMD components = short circuit
- **Fix:** Use non-conductive silicone or phase-change pads for sensitive areas

### Mistake #9: Applying Paste Before Checking Pad Thickness
- If pads are wrong, you have to clean paste and start over
- **Fix:** Dry-fit first, then apply paste

### Mistake #10: Ignoring Pad Hardness (Shore Value)
- A pad with the right thickness but wrong hardness still causes problems
- **Fix:** Look for "soft", "ultra-soft", or Shore 00-40/00-50 rated pads for laptops

---

## 9. How Thermal Pad Thickness Affects GPU Core Contact & Pressure

### The Lever Principle
The heatsink is a single rigid plate that must contact multiple components at different heights. Thermal pads act as **springs** that push back against the heatsink. If a pad is too thick or too hard, it creates a **fulcrum effect**:

```
        GPU Die          VRAM Pad (too thick!)
     [PASTE]            [####]
     =======            =======  <-- heatsink
          |                |
          v                v
      Good contact    Heatsink tilts UP at GPU side
```

### Pad Too Thick
```
Heatsink position:      / tilted
GPU contact:            POOR (lifted)
VRAM contact:           GOOD (over-compressed)
GPU temp:               HIGH (+15-30\u00b0C)
VRAM temp:              LOW (too cool, ironically)
Result:                 Thermal throttling on core
```

### Pad Too Thin
```
Heatsink position:      | flat
GPU contact:            GOOD
VRAM contact:           NONE (air gap)
GPU temp:               Normal
VRAM temp:              HIGH (+10-20\u00b0C)
Result:                 Memory throttling, crashes
```

### Pad Just Right
```
Heatsink position:      | flat
GPU contact:            GOOD (paste spreads evenly)
VRAM contact:           GOOD (pad shows compression marks)
GPU temp:               Normal
VRAM temp:              Normal
Result:                 Everything works as designed
```

### Hardness Matters Too
- **Hard pads (Shore A 30+):** Resist compression, transmit force to the PCB, can warp the board, and lift the die contact
- **Soft pads (Shore 00-40 to 00-60):** Conform to height differences, maintain die contact pressure
- **Phase-change pads:** Become fluid when hot, exert no back-pressure \u2014 ideal for die applications

### The Golden Rule
> "The correct pad thickness is the one that allows the heatsink to sit flat against the GPU die while compressing the pads 20-40%."

---

## 10. Thermal Paste Application Techniques for Laptop GPUs

### Important: Bare Die vs IHS
Laptop GPUs use a **bare die** (exposed silicon), not a heat spreader. The die is fragile and smaller than a desktop CPU IHS.

### Recommended Methods

#### Method 1: Pea-Sized Dot (Best for Beginners)
```
    _________
   |         |
   |    .    |  <-- 2-3mm diameter dot in center
   |_________|
```
- Amount: ~0.1ml or a grain of rice size
- **Do not pre-spread** \u2014 heatsink pressure does the work
- Works for square dies up to ~20x20mm

#### Method 2: Thin X Pattern (Best for Rectangular Dies)
```
    _________
   | \     / |
   |  \   /  |
   |   \ /   |
   |   / \   |
   |  /   \  |
   | /     \ |
   |_________|
```
- Draw a thin X from corner to corner
- Ensures coverage across the entire rectangular surface

#### Method 3: Small Line (Best for Elongated Dies)
```
    _________
   |         |
   | -------- |  <-- thin line down the center
   |_________|
```
- Works well for narrow, rectangular GPU dies

### Amount Comparison
| Surface | Correct Amount | Common Mistake |
|---|---|---|
| Laptop GPU die (~15x15mm) | Pea = 2-3mm dot | Using desktop CPU amount (too much) |
| Laptop CPU die (~12x10mm) | Grain of rice = 2mm dot | Using pea size (too much) |
| Desktop CPU IHS | Pea = 4-5mm dot | Spreading manually (adds air bubbles) |

### Key Rules
- **Less is more** \u2014 excess paste does not improve conductivity
- **Never use a metal spatula** on bare silicon (scratches kill dies)
- **Non-conductive paste only** \u2014 avoid liquid metal unless you are experienced
- **Replace paste every 1-2 years** \u2014 laptop paste degrades faster due to thermal cycling
- **Phase-change pads (PTM7950)** are a superior alternative to paste for GPU dies \u2014 they don't pump out

### PTM7950 Application
1. Cut to slightly smaller than the die
2. Apply to die (it's solid at room temp)
3. Mount heatsink normally
4. Run 10+ thermal cycles (heating to 60-80\u00b0C then cooling) for burn-in
5. Performance stabilizes after burn-in

---

## 11. Proper Disassembly & Reassembly for Good Contact

### Disassembly Steps

1. **Power down completely** \u2014 unplug AC, remove battery (internal or external)
2. **Hold power button for 10 seconds** to discharge residual capacitors
3. **Remove all bottom panel screws** \u2014 sort them by location/length in a magnetic tray
4. **Pry open the bottom panel** \u2014 use a plastic spudger, never metal
5. **Disconnect the battery** \u2014 lift the connector gently by the cable, not the wires
6. **Remove the heatsink screws** \u2014 follow the **numbered order on the heatsink** (manufacturers often number them 1-2-3-4-increased). If no numbers, use a **cross-pattern**: loosen opposite corners in stages
7. **Twist, don't pull** \u2014 old thermal paste acts as adhesive. Gently twist the heatsink to break the seal
8. **Lift the heatsink straight up** \u2014 avoid sideways motion that could shear SMD components off the board

### Reassembly Steps

1. **Clean every surface** \u2014 CPU die, GPU die, VRAM chips, VRM stages, and the corresponding heatsink contact points with 99% IPA
2. **Apply fresh thermal paste or PTM7950** to CPU and GPU dies
3. **Place thermal pads/putty** on VRAM, VRM, chokes
4. **Lower the heatsink straight down** \u2014 align all screw holes before letting it touch the dies
5. **Tighten screws in the correct order**:
   - If numbered: follow 1-2-3-4... sequentially
   - If not numbered: use a **cross/star pattern**
   - **Tighten in 3 passes**: first pass ~30% tight, second pass ~60%, third pass to full torque
   - Do NOT overtighten \u2014 laptop screws strip easily (use a calibrated touch, or a torque driver set to 0.3-0.4 Nm)

### Cross-Pattern Tightening (4-screw heatsink)
```
   1    3         3    1
    \  /           \  /
     \/     -->     \/
     /\             /\
    /  \           /  \
   2    4         4    2

  Pass 1: 1\u21923\u21922\u21924 (light)
  Pass 2: 3\u21921\u21924\u21922 (medium)
  Pass 3: 1\u21923\u21922\u21924 (full)
```

### 6+ Screw Heatsinks
- Start from the **center of the heatsink** and work outward
- Finish with the screws around the GPU/CPU area last

### Common Reassembly Pitfalls
| Problem | Solution |
|---|---|
| Heatsink doesn't sit flat | Pads are too thick or too hard |
| Screws feel "springy" | Pad over-compression \u2014 use thinner pads |
| GPU temp spikes after reassembly | Check pad thickness, verify paste spread |
| Memory junction high | Pad too thin or missing contact |
| Laptop won't boot after reassembly | Recheck all connectors (fan, battery, display cable) |

---

## 12. How to Test Thermal Performance After Replacement

### Before You Start
- Let the heatsink assembly go through **3-5 thermal cycles** (heating to operating temp and cooling) before recording final results
- Phase-change pads (PTM7950) need **10+ cycles** to stabilize

### Tools You Need
- **HWiNFO64** (free) \u2014 comprehensive sensor monitoring
- **GPU stress tool:** FurMark, 3DMark Time Spy, Unigine Heaven/Superposition, or a demanding game
- **CPU stress tool:** Cinebench R23, Prime95
- **Screenshot** of your **baseline temps before the repair**

### Testing Protocol

#### Step 1: Idle Test
- Let laptop sit on desktop for 10 minutes with no load
- Record in HWiNFO:
  - GPU temperature
  - GPU hotspot temperature
  - VRAM (memory junction) temperature
  - CPU package temperature
- **Expected idle:** 30-45\u00b0C (ambient-dependent)

#### Step 2: GPU Stress Test
1. Open HWiNFO64, enable logging to CSV
2. Run **FurMark** or **Unigine Heaven** at 1080p for 15-20 minutes
3. Monitor these sensors:
   - GPU Core Temp
   - GPU Hotspot Temp
   - VRAM / Memory Junction Temp
   - GPU Clock speed (watch for throttling)
   - Fan RPM
4. Record the **steady-state maximum** (after thermal soak, typically 10-15 min in)

#### Step 3: Combined CPU+GPU Test
- Run **Cinebench R23** + FurMark simultaneously
- This stresses the shared heatsink and reveals if pads are preventing proper contact
- Watch for **hotspot delta** (difference between GPU temp and hotspot temp)

### What to Look For

#### Good Results
| Metric | Acceptable Range |
|---|---|
| GPU Core temp | 65-80\u00b0C under load |
| GPU Hotspot temp | 75-95\u00b0C (max 105\u00b0C) |
| Hotspot delta | <15\u00b0C (ideal), <20\u00b0C (acceptable) |
| VRAM temp | 70-90\u00b0C (GDDR6) |
| CPU temp | 75-95\u00b0C under load |
| Fan speed | Under 5000 RPM at load |

#### Warning Signs
| Symptom | Likely Cause |
|---|---|
| Hotspot delta >20\u00b0C | GPU die not making full contact (pads too thick) |
| VRAM >100\u00b0C while core is cool | VRAM pads too thin or missing |
| Core temp **higher** than before repair | Pads lifting heatsink off die |
| Immediate thermal throttling | Critical contact issue |
| Uneven core temps across runs | Mounting pressure inconsistent |

### The Hotspot Test (Simplified)
```
GPU Core: 75\u00b0C
Hotspot:   82\u00b0C
Delta:      7\u00b0C  <- Excellent contact

GPU Core: 78\u00b0C
Hotspot:  102\u00b0C
Delta:     24\u00b0C  <- BAD! Pads are too thick!
```

### Performance Validation
Run **3DMark Time Spy** before and after:
- Check the **Graphics Score** \u2014 a properly repaired card should score the same or better
- Check **CPU Profile** for CPU-side improvements
- A +5-15% score improvement is common when fixing degraded thermal pads

### Long-Term Monitoring
- Re-check temps after **1 week** (pads settle after initial compression)
- Re-check after **1 month** (PTM7950 burn-in completes)
- If temps creep up over 3-6 months, check for pad re-compression or paste pump-out

### Final Validation Checklist

- [ ] Idle GPU temp 30-45\u00b0C
- [ ] Load GPU temp 65-80\u00b0C
- [ ] Hotspot delta <15\u00b0C
- [ ] VRAM temp <95\u00b0C
- [ ] No thermal throttling
- [ ] Fans not at 100% constantly
- [ ] Benchmark scores equal to or better than before
- [ ] No crashing after 1 hour of gaming

---

## Quick Reference: Repair Flowchart

```
1. Research your model's pad thickness
   \u2193
2. Disassemble laptop (remove battery FIRST)
   \u2193
3. Remove heatsink (use cross-pattern, twist to break seal)
   \u2193
4. Measure old pads (caliper) AND do clay test
   \u2193
5. Clean ALL surfaces with 99% IPA
   \u2193
6. Cut new pads (slightly smaller than components)
   \u2193
7. DRY-FIT heatsink and check imprint
   \u2193
8. If imprint looks correct: remove heatsink, peel films, apply paste
   \u2193
9. Mount heatsink, tighten in cross-pattern, 3 passes
   \u2193
10. Reassemble laptop, reconnect battery
   \u2193
11. Stress test for 20 min, compare to baseline
   \u2193
12. Run 3+ thermal cycles before final judgment
```

---

*Compiled from Badcaps forum, igor\u00b4sLAB, Tom's Hardware, TechSpot, Reddit r/pcmasterrace, iFixit, and manufacturer datasheets. Always verify thickness for your exact laptop model before purchasing pads.*
