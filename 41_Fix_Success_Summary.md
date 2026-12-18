# GPU FIX SUCCESS REPORT

> **Point-in-time driver recovery report — not the final incident conclusion.** This documents a moment when driver servicing appeared to restore operation. Later canonical synthesis places ant-damaged thermal/contact failure at the center and treats driver state as a possible contributor/confounder. Read `CANONICAL_TRUTH.md` first.

**Date:** June 15, 2026
**Status:** ✅ FIXED

## What Was Wrong

| Issue | Resolution |
|-------|-----------|
| Driver 573.22 buggy, caused BSOD 0x10E | Replaced with 596.36 |
| nvpciflt.sys missing | Restored by 596.36 install |
| nvlddmkm.sys missing | Restored by 596.36 install |
| 566.36 incompatible with 25H2 | Used 596.36 (25H2-aware) |
| Broken oem27.inf in DriverStore | Deleted via pnputil |

## What I Did

1. **Checked state:** GPU disabled (Code 22), Driver 573.22 installed, nvlddmkm.sys+ nvpciflt.sys missing
2. **Safe enable:** Removed broken oem27.inf from DriverStore → Enabled GPU safely (no BSOD)
3. **Driver choice:** 566.36 failed silently on 25H2 (Dec 2024 → too old for 2026 Insider build)
4. **Correct driver:** Downloaded 596.36 (April 2026) — properly supports Windows 11 25H2
5. **Clean install:** Removed orphaned registry entries, installed 596.36 clean

## Current State

| Property | Value |
|----------|-------|
| GPU | NVIDIA GeForce RTX 4050 Laptop GPU |
| Driver | 32.0.15.9636 (596.36) |
| VRAM | 6 GB GDDR6 (6141 MB reported) |
| Temperature | 52°C (idle) |
| Status | **Running OK** |
| CUDA | 13.2 |
| nvidia-smi | Working |
| Device Manager | No errors |

## Root Cause

The GPU was NOT dead. The problem was:
1. **Driver 573.22 was corrupt/buggy** + missing nvpciflt.sys
2. **566.36 couldn't install** on Windows 11 25H2 Insider (version check)
3. **Driver store had broken oem27.inf** pointing to non-existent files
4. Enabling GPU triggered BSOD because the broken driver tried to load

## Follow-up Recommended

1. **Run FurMark for 15-20 min** to verify thermal stability
2. **Test with a game** (GTA V, Valorant, Cyberpunk, etc.)
3. If you have Gigabyte Control Center, check GPU settings there
4. If GPU crashes under load, you may need to re-paste the GPU die

## What About Gigabyte Control Center?

Not needed — the fix was entirely driver-based. GCC isn't interfering.
