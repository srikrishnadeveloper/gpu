# Home Fix Guide for the RTX 4050 — Simple, Non-Technical (Ant-Corrosion 0x10E)

> **Best-supported working explanation, not controlled proof:** the crash pattern is consistent with GPU memory/initialization failure probably driven by ant corrosion and damaged thermal contact. Read `CANONICAL_TRUTH.md` for the uncertainty boundary. This guide covers what YOU can safely do at home. The good news: the last thermal-pad swap revived it once, so careful cleaning + good contact has a real chance.

---

## Realistic expectations (be honest with yourself)

| Fix | Can you do it at home? | Chance it helps your 0x10E |
|---|---|---|
| Clean corrosion + new thermal pads | ✅ Yes, with care | **Medium–High** (corrosion/thermal damage is the leading explanation) |
| Reseat the GPU heatsink properly | ✅ Yes | Medium |
| VRAM/GPU chip re-soldering (reball/reflow) | ❌ No — needs a pro + hot-air station | High, but NOT a home job |
| Motherboard replacement | ❌ No — pro/service centre | Definitive |

**If the home cleaning doesn't work, the next step is a professional laptop repair shop — not more software.**

---

## What you need (cheap, from any electronics/hardware store)

1. **99% Isopropyl Alcohol (IPA)** — NOT 70%. The 99% evaporates clean and removes corrosion. (~₹150–300)
2. **Soft anti-static brush** or a clean, new soft toothbrush.
3. **Thermal pads** — you may already have spares from last time. Common sizes: **1.0 mm** (VRAM/VRM), **0.5 mm** (smaller parts). A "thermal pad assortment kit" is easiest. (~₹300–600)
4. **Thermal paste** — for the main GPU chip (e.g., MX-4, Cooler Master, Arctic). (~₹300)
5. **Small Phillips screwdriver set** (precision/laptop kit).
6. **A plastic pry tool** or old guitar pick (to open the laptop without scratching).
7. **A clean, well-lit table** + a small bowl/magnet sheet for screws.
8. **(Optional but great):** a magnifying glass or phone macro/zoom to spot corrosion.

---

## SAFETY FIRST (read before opening)

- **Power off fully.** Shut down, unplug charger.
- **Disconnect the internal battery** once inside (one connector on the board) — important so nothing is powered.
- **Don't work on carpet.** Touch a metal object first to discharge static. Ideally touch a grounded metal surface every few minutes.
- **Don't force anything.** Plastic clips are fragile. If a part won't move, you missed a screw.
- **Take phone photos at every step** so you know how to put it back.
- **Keep liquids (IPA) away from the battery.** Apply IPA to the brush, not poured on the board.

---

## The Step-by-Step (go slow, ~1–2 hours)

### Step 1 — Open the laptop
1. Remove all bottom-case screws (check under rubber feet — some hide there).
2. Gently pry the bottom cover off with the plastic tool, working around the edges.
3. **Photo the inside before touching anything.**

### Step 2 — Disconnect the battery
1. Find the **battery cable connector** on the motherboard.
2. Gently lift its latch / pull the connector straight up. Now the board is unpowered.

### Step 3 — Remove the GPU heatsink (the copper heat pipes over the chips)
1. The heatsink is held by several screws, usually **numbered 1-2-3-4**.
2. Loosen them **a little at a time in number order** (1→2→3→4), then fully remove. This prevents cracking the chip.
3. Lift the heatsink off gently. The GPU chip (square, shiny) and the VRAM chips (smaller rectangles around it) are now visible.

### Step 4 — INSPECT for ant damage (the key step)
Look closely (magnifier/phone zoom) at the **GPU chip, the VRAM chips around it, and the small power components (tiny black/metal rectangles = VRM)**:
- **White/green/blue crusty residue** = corrosion. ← this is your enemy
- **Dead ants, dust, or sticky residue** = clean it.
- **Black burn marks** = bad sign (likely needs a pro).
- Take photos of anything that looks corroded.

### Step 5 — Clean the corrosion (the part that may actually fix it)
1. Dip the soft brush in **99% IPA**.
2. **Gently scrub** the GPU area, around the VRAM chips, and the VRM components. Work the corrosion loose.
3. Wipe residue away. Re-dip and repeat until the brush comes away clean and the board looks shiny/clean.
4. Pay extra attention to the **small power components near the GPU** and the gaps between VRAM chips.
5. Let it **air-dry 15–20 minutes** (IPA evaporates fast). Make sure it's 100% dry before powering on.

### Step 6 — Fresh thermal interface
1. **GPU main chip:** wipe off old paste with IPA, apply a **small pea-sized dot** of fresh thermal paste.
2. **VRAM + VRM:** place **new thermal pads** of the correct thickness where the old ones were (match what you removed). Don't reuse squashed/torn old pads. Remove the plastic film from both sides of each pad.
3. Make sure pads actually **touch both the chip and the heatsink** (correct thickness = good contact). This is what fixed it last time.

### Step 7 — Reassemble
1. Place the heatsink back. Tighten screws **a little at a time in number order (1→2→3→4)** until snug. Don't over-tighten.
2. **Reconnect the battery** connector.
3. Put the bottom cover back, clip it in, replace all screws.

### Step 8 — Test (carefully)
1. Plug in charger, power on.
2. In Windows: **re-enable the GPU** (Device Manager → Display adapters → right-click RTX 4050 → Enable). *(Or just tell me and I'll enable + test it from the terminal.)*
3. Watch for crashes. If it's stable, run a **short** light test first, then a longer one.

---

## After you reassemble — let me handle the testing

Tell me when it's back together and I'll, from the terminal:
- Re-enable the GPU and check for Code 43 / errors
- Run `nvidia-smi` and a short stability check
- Slowly ramp load and watch for the 0x10E crash
- Tell you honestly whether the clean fixed it or it needs a pro

---

## If the home clean does NOT fix it

Then it's deeper damage (VRAM chip / solder). Options:
1. **Local laptop repair shop** — ask for "GPU/VRAM reball or reflow, ant-corrosion cleaning." (~₹3,000–8,000 typically)
2. **Use the Intel iGPU** meanwhile — your laptop is fully usable for everyday tasks, just not heavy gaming/LLM.
3. For serious local-LLM/gaming needs, an **external GPU** or a different machine may be more cost-effective than a board-level repair.

---

## What NOT to do
- ❌ Don't run the old `fix_d3cold_wake.ps1` / registry hacks — they broke your boot and won't fix hardware.
- ❌ Don't use water or 70% alcohol on the board.
- ❌ Don't bake the card / heat-gun it yourself (the "oven reflow" trick) — high risk of permanent damage.

---
*Guide written by Cascade, Jun 16 2026, for a non-technical home repair.*
