# Driver Component Isolation — Every Software Fix

## 1. NVIDIA Driver Components
| Component | File(s) | Purpose |
|-----------|---------|---------|
| Display Driver | `nvlddmkm.sys` | Kernel-mode driver (core) |
| PhysX | `PhysX*.dll` | Physics simulation |
| HD Audio | `nvaud.sys` | HDMI/DP audio |
| GeForce Experience | Various | Overlay, optimization, telemetry |
| NV Container | `NVDisplay.Container.exe` | Service host |
| nvpciflt.sys | Filter driver | PCIe power management for Optimus |

## 2. Minimum Installation (Troubleshooting)
Install ONLY: Graphics Driver + PhysX
Skip: GeForce Experience, HD Audio, USB-C, 3D Vision

## 3. DCH vs Standard Drivers
- DCH: Declarative Componentized Hardware — distributed via Windows Update
- Standard: Full installer package
- If DCH causes issues, try Standard (OEM-provided)

## 4. Game Ready vs Studio Drivers
- Game Ready: Optimized for games, faster updates
- Studio: More stable, validated for creative apps
- Try Studio if Game Ready crashes

## 5. nvpciflt.sys — Critical Filter Driver
- Service: `nvpciflt` (Start=0 boot start or Start=1 system start)
- Missing service → Code 43 on Optimus laptops
- Check: `Get-Service nvpciflt` (PowerShell)
- Registry: `HKLM\SYSTEM\CurrentControlSet\Services\nvpciflt\Start`

## 6. NVIDIA Container Services
| Service | Purpose |
|---------|---------|
| `NVDisplay.ContainerLocalSystem` | Main display container |
| `NVIDIA LocalSystem Container` | Telemetry/updates |
| `NVIDIA NetworkService Container` | Network features |
| All should be Running after driver install |

## 7. Driver Files Manifest
Extract driver with 7-Zip or extract from .exe
Key files in `Display.Driver` folder:
- `nvlddmkm.sys` — kernel-mode driver
- `nvd3dum64.dll`, `nvd3dum.dll` — user-mode driver (D3D)
- `nvwgf2umx.dll`, `nvwgf2um.dll` — WDDM user-mode driver
- `nvmcumd.dll` — CUDA
- `nvoglv64.dll`, `nvoglv32.dll` — OpenGL

## 8. Manual Driver Installation (When Installer Fails)
1. Extract driver with 7-Zip
2. Device Manager → Update driver → Browse my computer
3. Point to extracted `Display.Driver` folder
4. Select `nv_disp.inf` (or appropriate .inf)
5. If "inf does not support this device" — modify .inf to add HardwareID

## 9. Driver Store Cleanup
```
pnputil /enum-drivers | findstr "nvidia"
pnputil /delete-driver oem##.inf /uninstall
```
Then reboot and reinstall.

## 10. Catroot/Catalog File Issues
Clear: `C:\Windows\System32\catroot\{F750E6C3-38EE-11D1-85E5-00C04FC295EE}\` (NVIDIA .cat files)
Open Admin CMD: `net stop cryptsvc`, delete, `net start cryptsvc`

## 11. Driver Signature Enforcement Override
- Boot option: `bcdedit /set testsigning on` (shows watermark)
- Or: Disable Secure Boot temporarily
- For testing unsigned/beta drivers

## 12. Known Code 43 by Component
| Missing/Faulty Component | Symptom |
|-------------------------|---------|
| nvpciflt.sys service | Code 43 on Optimus laptops |
| Corrupt nvlddmkm.sys | Code 43, BSOD on load |
| Missing NV Container | Control Panel missing, some features broken |
| PhysX driver | Games crash, not Code 43 |

## 13. Driver Version Rollback
1. DDU in Safe Mode
2. Try 3 versions back (e.g., 566.36 if latest is 610.47)
3. Notebookcheck driver database for tested versions

## 14. OEM vs NVIDIA.com Drivers
- NVIDIA.com: Universal drivers, may not support all OEM features
- OEM (Gigabyte): Tested for G5 MF, may include fixes
- Try both; OEM recommended for laptop-specific issues
