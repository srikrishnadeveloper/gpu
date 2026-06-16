# Safe Mode & Boot Options — Complete Diagnostic Guide

## 1. Types of Safe Mode
| Mode | Boot Command | What Loads |
|------|-------------|------------|
| Minimal | `bcdedit /set {current} safeboot minimal` | Basic drivers only, network OFF |
| Networking | `bcdedit /set {current} safeboot network` | Basic + network drivers |
| Command Prompt | `bcdedit /set {current} safeboot minimal` + `bcdedit /set {current} safebootalternateshell yes` | CMD only |

## 2. Boot in Safe Mode
Method 1: Settings → Recovery → Advanced Startup → Restart → Troubleshoot → Advanced → Startup Settings → Restart → Press 4

Method 2: Hold Shift while clicking Restart

Method 3 (from login): Hold Shift + Click Power → Restart

## 3. NVIDIA Driver in Safe Mode
- Safe Mode loads Microsoft Basic Display Adapter
- NVIDIA driver does NOT load
- If Code 43 is NOT present in Safe Mode → driver issue
- If Code 43 IS present in Safe Mode → deeper issue (hardware/PnP)

## 4. Enable Low Resolution Video Mode (VGA Mode)
- Boot with: Enable VGA Mode (F8 menu or Startup Settings option 5)
- Forces 640x480, basic display driver
- Tests if GPU outputs ANY display signal

## 5. Boot Logging
Enable: `msconfig → Boot → Boot log`
Check: `C:\Windows\ntbtlog.txt`
Look for:
- `Did not load driver \SystemRoot\System32\drivers\nvlddmkm.sys` → driver failed to load
- Load order of NVIDIA vs other drivers

## 6. Last Known Good Configuration
- F8 menu → Last Known Good Configuration (Advanced)
- Restores registry from last successful boot
- Can undo bad driver installation that prevents boot

## 7. Windows Recovery Environment (WinRE)
Access: Hold Shift + Restart → Troubleshoot → Advanced
Options:
- Startup Repair → automatic fix
- Safe Mode options
- Command Prompt
- System Restore

## 8. Disable Specific Driver at Boot
Method: `msconfig → Services → Hide Microsoft services → Disable NVIDIA services`
Or: `msconfig → Boot → Advanced → Number of processors` (limits cores)

## 9. Boot Parameters for GPU Debug
```
bcdedit /set {current} bootlog yes         # Enable boot logging
bcdedit /set {current} sos                 # Display driver names during boot
bcdedit /set {current} basevideo           # Force basic VGA
bcdedit /set {current} novga               # Disable VGA (test)
bcdedit /set {current} pciexpress forcedisable  # Disable PCIe ASPM
```

## 10. Determining GPU State by Boot Mode
| Mode | Expected GPU | If Code 43 persists | Conclusion |
|------|-------------|-------------------|------------|
| Normal | NVIDIA with driver | - | Issue exists |
| Safe Mode | Basic Display | Code 43 still? | Hardware or PnP problem |
| Safe Mode + Networking | Basic Display | Works fine | Driver or software conflict |
| VGA Mode | 640x480 Basic | Works | Driver stack issue |

## 11. Creating Diagnostic Boot Profile
```
bcdedit /copy {current} /d "GPU Diagnostics"
bcdedit /set {guid} basevideo yes
bcdedit /set {guid} sos
bcdedit /set {guid} bootlog yes
```
Then select this profile at boot for GPU testing.

## 12. Selective Driver Loading
- Device Manager → View → Show hidden devices
- Non-Plug and Play Drivers → Find NVIDIA drivers
- Disable specific NVIDIA drivers for testing

## 13. Windows System Configuration (msconfig)
- `Boot → Safe boot → Minimal` — clean boot with no third-party services
- `Services → Hide all Microsoft → Disable all` — kill all third-party services
- `Boot → No GUI boot` — skip boot animation, shows driver loading

## 14. Driver Load Order
- Boot: `nvpciflt.sys` loads first (filter driver)
- System: `nvlddmkm.sys` loads during graphics initialization
- Manual: NVIDIA Container services start after boot

## 15. What Safe Mode Reveals
If GPU works in Safe Mode:
- Software conflict (most likely)
- Driver corruption (reinstall with DDU)
- Third-party service conflict

If GPU fails in Safe Mode:
- PnP device state corruption
- Physical hardware issue
- vBIOS/firmware corruption

## 16. Disable Driver Signature Enforcement
Startup Settings → Disable driver signature enforcement
Loads unsigned drivers (for testing beta NVIDIA drivers)

## 17. Boot from External / VHD
- Create VHD with clean Windows install
- Boot from VHD
- Test GPU with no original OS interference
- Advanced diagnostic technique
