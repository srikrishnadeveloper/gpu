# Symptoms Observed

## Device Manager
- **Code 43** — "Windows has stopped this device because it has reported problems"
- Meaning: The NVIDIA driver loaded, but the GPU reported a failure during initialization

## BSOD
- **0x10E — VIDEO_MEMORY_MANAGEMENT_INTERNAL**
- Specifically related to video memory management
- Occurred immediately on GPU access, not after running

## What Was NOT Seen (Important)
- **No TDR events** — no `nvlddmkm stopped responding` in Event Viewer
- This means: the GPU wasn't crashing during operation — it was **failing to initialize** from the start

## Timing
- Problem persisted for **6+ months**
- Survived a **fresh Windows install** + fresh NVIDIA drivers
- This ruled out simple driver corruption

## Environment
- Gigabyte G5 MF Laptop
- Windows 11 Insider Preview Build 26300
- Ant damage to thermal pads (prior history)
