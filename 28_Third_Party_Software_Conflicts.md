# Third-Party Software Conflicts — Complete List & Fixes

## 1. Complete Conflict List

| Software Type | Examples | Fix |
|--------------|----------|-----|
| GPU Overlays | Discord, Steam, Xbox Game Bar, Ubisoft Connect | Disable all overlays |
| Recording | OBS, ShadowPlay, Bandicam, FRAPS | Close/Uninstall |
| GPU Tools | MSI Afterburner, RivaTuner, EVGA Precision | Uninstall |
| RGB Control | iCUE, RGB Fusion, Mystic Light, OpenRGB | Uninstall all but one |
| Antivirus | Norton, McAfee, Kaspersky, Bitdefender | Disable or add exclusions |
| Audio | Nahimic, Dolby Atmos, DTS | Stop service |
| OEM Tools | Gigabyte Control Center, Armoury Crate, Lenovo Vantage | Uninstall |
| VPN | NordVPN, ExpressVPN, Cisco AnyConnect | Uninstall TAP adapters |
| Remote Desktop | TeamViewer, AnyDesk, Parsec, RDP | Uninstall |
| Macro Tools | AutoHotkey, Interception drivers | Exit/Uninstall |
| Game Mods | ReShade, Special K, ENB Series | Uninstall |
| Anti-Cheat | EAC, BattlEye, Vanguard | May conflict at kernel level |

## 2. Gigabyte Control Center (GCC)
- **Key conflict source** for Gigabyte G5 MF
- Installs: cFosSpeed, Norton trial, RGB Fusion
- Push updates can replace clean NVIDIA drivers
- **Fix:** Uninstall GCC completely. Test GPU. Reinstall only needed components (fan control).

## 3. Nahimic Audio Service
- Bundled with Realtek on Gigabyte laptops
- Known to conflict with NVIDIA drivers
- **Fix:** Services.msc → Nahimic Service → Stop → Disable
- **Alternative:** Uninstall via Programs and Features

## 4. cFosSpeed
- Packet shaping software (often bundled with Gigabyte GCC)
- Hooks system timers → DPC latency → GPU interrupt delays
- **Fix:** Uninstall cFosSpeed

## 5. MSI Afterburner / RTSS
- Hooks DirectX Present() calls
- Corrupt overclock profiles saved in registry can cause Code 43 at boot
- **Fix:** Uninstall + delete `HKLM\SOFTWARE\MSI\Afterburner` and `HKCU\Software\MSI\Afterburner`

## 6. Windows Defender / Microsoft Security
- Real-time scanning can delay driver load → TDR timeout
- **Fix:** Add exclusions: `C:\ProgramData\NVIDIA Corporation\`, `C:\Program Files\NVIDIA Corporation\`, `%WINDIR%\System32\drivers\nv*.sys`

## 7. Clean Boot Diagnostic
1. `msconfig` → Services → Hide all Microsoft services → Disable all
2. Task Manager → Startup → Disable all
3. Reboot → Test GPU
4. If GPU works → enable services in batches (binary search)
5. Finding culprit → update/remove that software

## 8. Autoruns Analysis
- SysInternals autoruns.exe
- Shows ALL startup programs, services, drivers
- Disable non-Microsoft drivers one at a time
- Focus on: `Everything` tab → Logon, Services, Drivers

## 9. Process of Elimination
1. Create System Restore point
2. Uninstall ALL third-party GPU-related software
3. DDU + clean NVIDIA driver
4. Test GPU
5. Install software ONE at a time, testing between each

## 10. Background Services That Interfere
- Windows Error Reporting: `WerSvc` — can interfere with driver crash recovery
- Print Spooler: `Spooler` — historically caused GDI conflicts
- Windows Search: `WSearch` — indexing can cause I/O contention
- SysMain (Superfetch): Memory management conflicts

## 11. Overlay Testing Protocol
1. Disable ALL overlays (Discord, Steam, Xbox Game Bar, NVIDIA overlay)
2. Test GPU
3. Enable overlays one at a time
4. Known: Multiple overlays simultaneously cause most issues

## 12. Vendor-Specific Conflicts
- **Intel XTU / ThrottleStop:** CPU undervolt can affect GPU Dynamic Boost
- **ASUS GPUTweak:** Has own kernel driver that conflicts with NVIDIA
- **CrystalIDEA uninstaller:** Driver cleanup tools can remove critical components

## 13. DirectX Hooking Software
- ReShade, Special K, ENB inject DLLs into game processes
- Can cause live kernel events (141, 117) and Code 43
- **Fix:** Remove dxgi.dll/d3d11.dll/d3d12.dll overrides from game folders

## 14. Clean Boot via Minimal Services
Safe Services to keep:
- `NVDisplay.ContainerLocalSystem` (NVIDIA)
- `PlugPlay` (PnP)
- `Power` (Power management)
- `RpcSs` (RPC)
- `EventLog` (Event logging)

## 15. Driver Conflict Detection
Check: `msinfo32` → Software Environment → System Drivers
Look for multiple NVIDIA drivers loaded (should be 1 set)
Look for stopped NVIDIA services

## 16. Firmware/BIOS Overriding Software
- Some Gigabyte laptops have firmware that conflicts with OS power management
- Control Center software may install ACPI filter drivers
- **Fix:** Uninstall OEM software and let Windows manage power

## 17. Known Non-Obvious Conflicts
| Application | Issue |
|------------|-------|
| Unity Hub | Spawns Unity processes that hold GPU handle |
| Wallpaper Engine | Uses GPU for rendering → keeps GPU active |
| Folding@Home / BOINC | Uses GPU compute → interferes with display driver |
| Oculus/Meta software | Installs VR display drivers that conflict |
| Parsec | Holds WDDM device handle for streaming |
