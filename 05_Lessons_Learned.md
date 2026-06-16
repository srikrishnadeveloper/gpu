# Lessons Learned

## 1. Code 43 ≠ Dead GPU
Code 43 means initialization failed — not that the GPU is permanently dead. Always investigate thermal, power, and contact issues first.

## 2. Thermal Pads Matter
Ant-damaged thermal pads can cause VRAM/power stages to overheat immediately on load, triggering Code 43 and BSOD. Replacing them can resurrect a "dead" GPU.

## 3. No TDR Events Is a Clue
TDR events (nvlddmkm stopped responding) indicate runtime crashes. Their absence suggests the failure occurs at initialization — which can be thermal or power-related rather than silicon death.

## 4. Don't Jump to Motherboard Replacement
Board-level repair (VRAM chip, power stage, controller) can cost 5-20x less than a full motherboard swap. Find a reputable technician before authorizing expensive replacements.

## 5. Windows Insider Builds Can Complicate Diagnosis
Insider builds (like Build 26300) can introduce driver incompatibilities. Always test on a stable public release when troubleshooting.

## 6. Physical History Is Relevant
Ant damage, liquid spills, and physical contamination can cause intermittent or persistent hardware-level symptoms that mimic actual component failure.

## 7. The Timeline Matters
If a GPU problem started after physical damage (ants, drops, liquid), always investigate physical causes before assuming the GPU chip itself is faulty.
