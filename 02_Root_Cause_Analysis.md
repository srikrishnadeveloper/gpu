# Root Cause Analysis

## Why Hardware Was Suspected (Before Fix)

### 1. Survived Fresh Windows Install
```
Reinstall Windows → Fresh NVIDIA driver → Code 43 still present → Same BSOD
```
This made pure software corruption unlikely.

### 2. Code 43 Meaning
> "The driver tried to start the device and the device reported a problem."
- Driver loads → Windows sees the GPU → initialization fails
- Common hardware triggers: bad VRAM, GPU silicon fault, power delivery, motherboard issue

### 3. No TDR Events
- No `nvlddmkm stopped responding` events
- GPU wasn't running then crashing — it was **failing before normal operation**

### 4. BSOD 0x10E
- Stop code: `VIDEO_MEMORY_MANAGEMENT_INTERNAL`
- Points to VRAM or memory controller

### 5. Ant Damage History
- Thermal pads were "eaten by ant"
- Ants can cause corrosion, short circuits, conductive debris around VRAM chips

## What Actually Fixed It
- **Thermal pad replacement**
- The original thermal pads were compromised by ants
- This likely caused:
  - VRAM overheating on initial load
  - Power stage overheating
  - GPU failing thermal/throttle checks during initialization
- Result: Code 43 + BSOD on any GPU access

## Why It Wasn't a Dead GPU
- After pad replacement: FurMark detected the GPU, allocated VRAM, reported VRAM temp (58°C), boosted core clock, and rendered successfully
- A truly dead GPU cannot suddenly do any of these things
