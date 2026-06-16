# Windows Version & Build — Complete Compatibility Guide

## 1. Insider Build 26300 Issues
- **Dev Channel build** — experimental GPU driver stack
- May include WDDM changes not validated for production
- Known to cause driver incompatibility with some NVIDIA versions
- **Fix:** Leave Insider Program → clean install stable build

## 2. Windows 11 23H2 vs 24H2 vs 25H2
| Version | Build | WDDM | GPU Stack |
|---------|-------|------|-----------|
| 23H2 | 22631 | 3.1 | Stable, well-tested |
| 24H2 | 26100 | 3.2 | New features, more security, some NVIDIA regressions |
| 25H2 | 26200 | 3.2 | Enablement package on 24H2 base |

## 3. Known NVIDIA-Regression KBs
| KB | Issue | Affected |
|----|-------|----------|
| KB5074109 | Black screens, FPS drops 15-20% | 24H2, 25H2 |
| KB5066835 | Gaming performance loss | 24H2, 25H2 |
| KB5060999 | Graphics kernel crashes | 24H2 |
| KB5035853 | D3D9 crash | 23H2 |

## 4. Roll Back Feature Update
Within 10 days:
```
Settings → System → Recovery → Go back
```
After 10 days:
- Requires clean install (cannot in-place downgrade across platform boundaries)

## 5. Leave Insider Program
Method 1: `Settings → Windows Update → Windows Insider Program → Stop getting preview builds`
Then wait for public release > current build

Method 2: Delete registry key `HKLM\SOFTWARE\Microsoft\WindowsSelfHost`

Method 3: Clean install stable Windows 11 (required if build > public release)

## 6. In-Place Upgrade Repair
- `Settings → System → Recovery → Fix problems using Windows Update → Reinstall now`
- Preserves files, apps, settings
- Reinstalls current version only (no downgrade)

## 7. Clean Install (Fresh Start)
1. Download Media Creation Tool
2. Create bootable USB
3. Boot from USB → Custom Install → Delete all partitions
4. Install stable Windows 11 (23H2 or 24H2)
5. Install chipset drivers, then NVIDIA drivers
6. This is the definitive test for software vs hardware issues

## 8. Windows 11 24H2 Specific Issues
- Secure System process (virtualizes drivers)
- Harder to disable VBS/HVCI
- Persistent black screen on Alt+Tab with NVIDIA
- Black screen on wake from sleep
- Safeguard hold on some NVIDIA driver versions

## 9. Windows 11 23H2 Specific Issues
- Gaming performance bug (stuttering)
- EAC conflict with BypassIO
- Wallpaper Engine/overlay issues
- Generally more stable for GPU than 24H2

## 10. LTSC Considerations
- Win11 IoT LTSC 2024: WDDM 3.2, 10-year support
- Win10 IoT LTSC 2021: WDDM 2.7 only
- RTX 4050 may not have official LTSC drivers
- Not recommended for gaming

## 11. Driver Compatibility by Build
| Driver Version | 23H2 | 24H2 | Insider |
|---------------|------|------|---------|
| 537.58 | ✓ | ✓ | ⚠️ |
| 566.36 | ✓ ✓ | ✓ | ⚠️ |
| 576.02 | ✓ | ✓ | ✓ |
| 581.94 | ✓ | ✓ (hotfix) | ✓ |
| 610.47 | ✓ | ✓ | ✓ |

## 12. Windows 10 vs Windows 11 GPU Differences
- Win11: WDDM 3.x (better GPU scheduling)
- Win11: IOMMU DMA remapping (security)
- Win11: HAGS improved
- Win11: WSL GPU acceleration native
- Some CUDA workloads perform differently (H2D/D2H overlapping changed)

## 13. Windows Update Quality Updates
- "B week" = Patch Tuesday (2nd Tuesday)
- "D week" = Preview updates (4th Tuesday)
- Always check GPU-specific changes before installing preview/D week updates

## 14. Block Feature Updates
```
HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate
TargetReleaseVersion = 1
TargetReleaseVersionInfo = "23H2"
ProductVersion = "Windows 11"
```
Use Gibson's InControl tool for easy toggle

## 15. Reset This PC vs Clean Install
| Method | Keeps Files | Keeps Apps | Fixes GPU Software |
|--------|------------|------------|-------------------|
| Keep My Files | ✓ | ✗ | Sometimes |
| Remove Everything | ✗ | ✗ | Yes (fresh OS) |
| In-place Upgrade | ✓ | ✓ | Sometimes |
| Clean Install | ✗ | ✗ | Definitely |
