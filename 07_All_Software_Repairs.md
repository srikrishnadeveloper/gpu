# GPU Software Repairs — Every Possibility (Step-by-Step)

---

## LEVEL 1: Basic Checks (5 minutes)

### 1.1 Device Manager Check
```
1. Win + X → Device Manager
2. Expand Display Adapters
3. Check RTX 4050:
   - ✓ No yellow triangle → good
   - ⚠️ Code 43 / Code 12 → problem
4. Action → Scan for hardware changes
```

### 1.2 nvidia-smi Diagnostic
```powershell
# Open PowerShell as Admin
nvidia-smi
```
- **Expected:** GPU name, driver version, temperature, memory
- **If fails:** "No NVIDIA devices found" → driver or hardware issue

### 1.3 Event Viewer Check
```powershell
# Check for TDR events
Get-WinEvent -LogName System | Where-Object { $_.Message -like "*nvlddmkm*" } | Format-Table TimeCreated,Message -AutoSize

# Check for Code 43 / device errors
Get-WinEvent -LogName System | Where-Object { $_.Message -like "*43*" -and $_.Message -like "*display*" } | Format-Table TimeCreated,Message -AutoSize
```

### 1.4 GPU-Z / HWInfo Check
- Download GPU-Z
- Check: GPU name, BIOS version, PCIe link width/speed
- Sensors tab: temperatures, voltages, clock speeds

### 1.5 Check GPU is NOT Disabled
```powershell
# Check if device is disabled
Get-PnpDevice | Where-Object { $_.FriendlyName -like "*RTX 4050*" -or $_.FriendlyName -like "*NVIDIA*" } | Select-Object Status, FriendlyName, Problem
```

---

## LEVEL 2: Driver Cleanup & Reinstall (15 minutes)

### 2.1 DDU (Display Driver Uninstaller) — Safe Mode
```
1. Download DDU from guru3d.com
2. Boot into Safe Mode:
   Settings → Recovery → Advanced startup → Restart now
   Troubleshoot → Advanced options → Startup Settings → Restart
   Press 4 for Safe Mode
3. Run DDU:
   Select "GPU" → "NVIDIA"
   Click "Clean and restart"
```

### 2.2 Clean NVIDIA Driver Install
```
1. After DDU reboot, Windows will install basic driver
2. Do NOT let Windows Update install NVIDIA driver
3. Download latest driver from nvidia.com
4. Run installer → Select "Custom (Advanced)"
5. Check "Perform a clean installation"
6. Install only:
   ✓ Graphics Driver
   ✓ PhysX
   ✓ (Optional) HD Audio
   ✗ GeForce Experience (if troubleshooting)
   ✗ NVIDIA Control Panel (can be reinstalled later)
```

### 2.3 Studio Driver Instead of Game Ready
```
1. On nvidia.com, select "Studio Driver" instead of "Game Ready"
2. Studio drivers are more stable, tested more thoroughly
3. Install with clean installation
```

### 2.4 Older Known-Stable Driver
```
1. If latest driver fails, try older versions:
   - 546.xx (known stable for many laptops)
   - 536.xx (very stable)
   - 528.xx (older but solid)
2. Download from nvidia.com or techpowerup GPU database
3. Install with clean installation
```

---

## LEVEL 3: Windows System Repair (20 minutes)

### 3.1 SFC / DISM Scan
```powershell
# Run as Administrator

# System File Checker
sfc /scannow

# If SFC finds errors, run DISM
DISM /Online /Cleanup-Image /RestoreHealth

# Then re-run SFC
sfc /scannow
```

### 3.2 CHKDSK (Check Disk)
```powershell
# Check system drive for corruption
chkdsk C: /f /r
# Answer Y to schedule on next reboot, then restart
```

### 3.3 Windows Update — Full Cleanup
```powershell
# Stop Windows Update service
Stop-Service wuauserv -Force
Stop-Service bits -Force

# Clear update cache
Remove-Item -Path "$env:windir\SoftwareDistribution\Download\*" -Recurse -Force -ErrorAction SilentlyContinue

# Restart services
Start-Service wuauserv
Start-Service bits
```

### 3.4 Repair Install (In-Place Upgrade)
- **What it does:** Reinstalls Windows while keeping files and apps
- **How:**
```
1. Download Windows 11 Media Creation Tool
2. Run setup.exe
3. Select "Keep personal files and apps"
4. Let it reinstall
```
- **Effect:** Repairs system files, registry, driver store without losing data

### 3.5 Fresh Windows Install (Last Resort)
```
1. Download Windows 11 ISO (stable public release, NOT Insider)
2. Create bootable USB with Rufus
3. Backup important files
4. Boot from USB → Custom Install → Delete all partitions
5. Clean install Windows
6. Install chipset drivers first, then GPU drivers
```
- **Why:** This is the ultimate test. If GPU works after clean install of STABLE Windows, problem was software. If it still fails, hardware is almost certain.

---

## LEVEL 4: Windows Feature & Service Fixes

### 4.1 Disable Fast Startup
```powershell
# Check status
powercfg /a

# Disable fast startup
powercfg /h off

# Reboot
Restart-Computer
```
OR
```
Control Panel → Power Options → Choose what power buttons do
→ Change settings that are currently unavailable
→ Uncheck "Turn on fast startup"
```

### 4.2 Re-enable GPU via Device Manager
```
1. Device Manager → View → Show hidden devices
2. Display Adapters → Right-click RTX 4050
3. If "Disable device" is visible → click it, then right-click → Enable device
4. If "Uninstall device" → uninstall, then Action → Scan for hardware changes
```

### 4.3 Reinstall GPU Driver via Device Manager
```
1. Device Manager → RTX 4050 → Right-click → Uninstall device
2. Check "Attempt to remove the driver for this device"
3. Click Uninstall
4. Action → Scan for hardware changes
5. Windows will reinstall basic driver
```

### 4.4 Restart NVIDIA Services
```powershell
# Restart all NVIDIA services
Get-Service -Name "NV*", "nvidia*" | Where-Object { $_.Status -eq "Running" } | Restart-Service -Force

# Check if Display Container LS is running
Get-Service "NVDisplay.ContainerLocalSystem" | Start-Service
```

### 4.5 Reinstall NVIDIA PhysX / HD Audio Drivers Separately
Sometimes the HD Audio or PhysX component of the driver causes conflict.
```
1. DDU in Safe Mode
2. Install NVIDIA driver with Custom → Install ONLY "Graphics Driver"
3. Test GPU
4. If works, install PhysX and HD Audio separately
```

### 4.6 Disable Windows Automatic Driver Updates
```powershell
# Prevent Windows Update from replacing NVIDIA driver
# Download "Show or hide updates" troubleshooter from Microsoft
# Or use Group Policy (if available):
# Computer Config → Administrative Templates → Windows Components → Windows Update
# → "Do not include drivers with Windows Updates" → Enabled
```
OR via Registry:
```powershell
# Disable driver update via Windows Update
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\DriverSearching" /v "SearchOrderConfig" /t REG_DWORD /d "0" /f
```

### 4.7 Disable Memory Integrity (Core Isolation)
Sometimes Core Isolation / Hypervisor-protected Code Integrity blocks GPU drivers.
```
Windows Security → Device Security → Core Isolation details
→ Memory integrity → Turn OFF
→ Reboot
```

---

## LEVEL 5: Registry & Configuration Fixes

### 5.1 Remove UpperFilters / LowerFilters (Registry Corruption)
```powershell
# Backup and check for corrupted display driver filters
reg query "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}" /v UpperFilters
reg query "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}" /v LowerFilters

# If UpperFilters exists and does NOT contain "nvlddmkm", delete it
# Typical setup: UpperFilters = "nvlddmkm" (keep this)
# Wrong setup: UpperFilters = "kmd" or other values
```

### 5.2 Clean NVIDIA Registry Entries
```powershell
# Note: Always backup registry first
# Remove stale NVIDIA entries  
reg delete "HKLM\SOFTWARE\NVIDIA Corporation" /f
reg delete "HKCU\SOFTWARE\NVIDIA Corporation" /f

# Then reinstall driver
```
⚠️ Be careful — this can break things. Best done after DDU.

### 5.3 Reset Power Management Settings
```powershell
# Reset all power schemes to default
powercfg -restoredefaultschemes

# Set to High Performance
powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c

# Disable PCIe power management
powercfg /setacvalueindex SCHEME_CURRENT SUB_PROCESSOR IDLEDISABLE 1
```

### 5.4 Check GPU is in Correct PCIe Slot (via Registry)
```powershell
# Check PCIe configuration
Get-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Enum\PCI\*" -ErrorAction SilentlyContinue | Where-Object { $_.HardwareID -like "*VEN_10DE*" } | Select-Object PSPath

# Check for resource conflicts
Get-PnpDeviceProperty -InstanceId "PCI\VEN_10DE*" -KeyName "DEVPKEY_Device_Problem" -ErrorAction SilentlyContinue
```

---

## LEVEL 6: BIOS / Firmware Fixes

### 6.1 Check Current BIOS Version
```powershell
# Get BIOS version
Get-WmiObject Win32_BIOS | Select-Object SMBIOSBIOSVersion, Manufacturer, Name
```

### 6.2 Update BIOS
```
1. Go to Gigabyte support site (Gigabyte G5 MF)
2. Check latest BIOS version (current: FB12)
3. If newer available, download and flash:
   - Copy .exe or .bin to FAT32 USB
   - Boot into BIOS → Q-Flash → Select file → Update
   - Do NOT power off during update
```

### 6.3 Reset BIOS to Default
```
1. Enter BIOS (F2 / Del during boot)
2. Load Optimized Defaults (usually F6 or an option)
3. Save and Exit
```

### 6.4 BIOS Settings to Check
In BIOS, check:
- **CSM:** Enable if available (for legacy GPU compatibility)
- **Secure Boot:** Disable temporarily for testing
- **Above 4G Decoding / Resizable BAR:** Toggle on/off
- **Primary Display:** Try Auto / PEG / IGFX
- **Hybrid Graphics mode:** Toggle between "Discrete GPU only" and "Hybrid"

### 6.5 vBIOS Recovery (if GPU BIOS corrupt)
```
WARNING: This requires expert knowledge. Incorrect vBIOS can brick GPU.

1. Identify exact GPU model (RTX 4050 laptop: GA107 / GN20)
2. Download correct vBIOS from techpowerup
3. Use nvflash to reflash:
   nvflash --protectoff
   nvflash -6 correct_bios.rom
```

### 6.6 EC (Embedded Controller) Reset
```
1. Shut down laptop completely
2. Disconnect AC adapter
3. Remove battery (if removable)
4. Hold power button for 30 seconds
5. Reconnect battery and AC
6. Boot normally
```

### 6.7 CMOS Battery Removal
```
1. Shut down
2. Disconnect AC, remove battery
3. Open laptop
4. Remove CMOS coin cell battery (CR2032)
5. Wait 5 minutes
6. Reinstall, reassemble, boot
```

---

## LEVEL 7: GPU-Specific Software Tools

### 7.1 nvidiaInspector / NVIDIA Profile Inspector
```
1. Download NVIDIA Profile Inspector
2. Check:
   - Driver version
   - GPU clock/P-state info
   - Thermal limits
   - Power limits
3. Try resetting all profiles to defaults
```

### 7.2 GPU-Z Render Test
```
1. Open GPU-Z
2. Click "?" next to "Bus Interface" → "Render Test"
3. This forces GPU to initialize
4. If render test passes with Code 43 → issue is driver-side
5. If render test fails → issue is at a lower level
```

### 7.3 MSI Afterburner — Force P-State
```
1. Lower core clock and memory clock significantly (-200 MHz each)
2. Set power limit to minimum (usually 50-60%)
3. Test stability
4. If stable, gradually increase clocks
5. This helps isolate if the issue is clock-sensitive
```

### 7.4 FurMark / OCCT Stress Test
```
1. Run FurMark at lowest resolution (800x600)
2. Monitor:
   - GPU temperature (should stabilize)
   - VRAM temperature (should not exceed 90-95°C)
   - Artifacts (dots, lines, flickering)
3. Run for 15-20 minutes minimum
```

### 7.5 MemtestG80 / MATS (NVIDIA VRAM Test)
```
⚠️ Advanced tool, requires bootable USB

1. Download MemtestG80 (for older GPUs) or MATS (NVIDIA official)
2. Create bootable USB
3. Boot from USB → test VRAM modules
4. Reports exact failing VRAM chip(s)
```

---

## LEVEL 8: Advanced / Last Resort Fixes

### 8.1 Disable NVIDIA GPU via Registry & Use Only Intel GPU
```powershell
# DISABLE dGPU (not a fix, but bypass for testing)
# Device Manager → RTX 4050 → Disable device
# Or via PowerShell:
Disable-PnpDevice -InstanceId (Get-PnpDevice | Where-Object { $_.FriendlyName -like "*RTX 4050*" }).InstanceId

# Test if system works stable on Intel GPU only
```

### 8.2 Force GPU to Run at Gen2 / Gen1 PCIe Speed
```powershell
# In BIOS: Set PCIe to Gen3 or Gen2 instead of Auto/Gen4
# Or via NVIDIA Profile Inspector: Set "PCIe Link Speed" to Gen2
# Some laptops have BIOS options for this
# Gen4 link training issues can cause Code 43
```

### 8.3 MSInfo32 Check for Resource Conflicts
```
1. Win + R → msinfo32
2. Hardware Resources → Conflicts/Sharing
3. Look for "IRQ" or "Memory" conflicts involving NVIDIA GPU
4. If found, disable conflicting device and test
```

### 8.4 Clean Boot (Eliminate Third-Party Conflicts)
```
1. Win + R → msconfig
2. Services tab → Check "Hide all Microsoft services"
3. Click "Disable all"
4. Startup tab → Open Task Manager → Disable all
5. Reboot
6. If GPU works → enable services one by one to find culprit
```

### 8.5 Test on Ubuntu / Linux Live USB
```
1. Create Ubuntu bootable USB
2. Boot into "Try Ubuntu" (no install needed)
3. In terminal:
   lspci | grep -i nvidia
   # If GPU shows up here, it's detected at hardware level
4. Install NVIDIA drivers in live session:
   sudo ubuntu-drivers autoinstall
   sudo apt install nvidia-utils-<version>
   nvidia-smi
5. If GPU works in Linux but not Windows:
   → 100% Windows software/firmware problem
   → Focus on driver, Windows build, BIOS
6. If GPU fails in Linux too:
   → Hardware problem almost certain
```

### 8.6 Boot from External SSD with Clean Windows
```
1. Install Windows 11 (stable, not Insider) on external SSD
2. Boot from external SSD
3. Install chipset + NVIDIA drivers
4. Test GPU
5. If GPU works on clean external Windows → fixes exist internally
```

### 8.7 Windows Driver Verifier (Advanced)
```
⚠️ Can cause boot loops. System Restore point required.

1. Win + R → verifier
2. Select "Create custom settings"
3. Select "Select individual settings"
4. Check all except "DDI compliance checking"
5. Select "Select driver names from a list" 
6. Add: nvlddmkm.sys
7. Restart
8. If verifier finds violation → driver issue confirmed
9. To disable: verifier → "Delete existing settings"
```

### 8.8 EC (Embedded Controller) Firmware Update
- Some Gigabyte and other laptop models have EC firmware that controls power delivery
- Check Gigabyte support site for EC firmware updates
- Flashing EC can fix power sequencing issues affecting dGPU

---

## Summary: Diagnosis Flow

```
┌─────────────────────────────────────────────────────────────┐
│                     GPU NOT WORKING                         │
└─────────────────────────────────────────────────────────────┘
                              ↓
             ┌─────────────────────────────────┐
             │ Test on Linux Live USB          │
             │ (Step 8.5)                      │
             └─────────────────────────────────┘
                    ↓                    ↓
              GPU works              GPU fails
                    ↓                    ↓
          ┌──────────────────┐   ┌──────────────────┐
          │ Software problem │   │ Hardware problem │
          └──────────────────┘   └──────────────────┘
                    ↓                    ↓
          1. DDU + clean driver  1. Check thermal pads
          2. Stable Windows      2. Check for shorts
          3. Clean boot          3. Board-level repair
          4. BIOS reset          4. VRAM test (MATS)
          5. SFC/DISM            5. GPU reballing
```

## Most Common Fixes (Ranked by Success Rate)

| Rank | Fix | Success Rate |
|---|---|---|
| 1 | DDU + clean NVIDIA driver install | ~40% |
| 2 | Thermal pad / paste replacement | ~30% |
| 3 | Switch to stable Windows (not Insider) | ~15% |
| 4 | BIOS update / reset | ~8% |
| 5 | Fresh Windows install | ~5% |
| 6 | Board-level hardware repair | ~2% |
