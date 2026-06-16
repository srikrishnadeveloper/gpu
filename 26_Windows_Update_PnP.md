# Windows Update & PnP — Complete Software Fixes

## 1. Windows Update Driver Override
Windows Update replaces NVIDIA driver with its own version
- **Check:** `pnputil /enum-drivers | findstr nvidia` — see what's installed
- **Block driver updates via Group Policy:**
  `Computer Config → Admin Templates → Windows Components → Windows Update → Do not include drivers with Windows Updates` = Enabled

## 2. Registry to Block Driver Updates
```registry
[HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate]
"ExcludeWUDriversInQualityUpdate"=dword:00000001

[HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\DriverSearching]
"SearchOrderConfig"=dword:00000000
```

## 3. Show or Hide Updates Tool
- **wushowhide.diagcab** — Microsoft official tool
- Hides specific driver updates from Windows Update
- Download from Microsoft support site

## 4. PnP Device Enumeration
Windows enumerates GPU on:
- Boot
- Device Manager → Scan for hardware changes
- Driver installation
- **Force re-enumeration:**
  1. Device Manager → View → Show hidden devices
  2. Display Adapters → Right-click RTX 4050 → Uninstall (check "Delete driver")
  3. Action → Scan for hardware changes

## 5. pnputil Commands
```cmd
pnputil /enum-drivers                           # List all drivers
pnputil /export-driver * D:\backup              # Backup all drivers
pnputil /delete-driver oem##.inf                # Delete specific driver
pnputil /add-driver D:\driver\nv_disp.inf       # Install driver
pnputil /disable-device "PCI\VEN_10DE..."       # Disable GPU
pnputil /enable-device "PCI\VEN_10DE..."        # Enable GPU
pnputil /restart-device "PCI\VEN_10DE..."       # Restart GPU
```

## 6. devcon (Legacy)
Download from Microsoft (Windows Driver Kit)
```cmd
devcon find =Display                        # Find display devices
devcon restart "PCI\VEN_10DE*"              # Restart GPU
devcon remove "PCI\VEN_10DE*"              # Remove GPU
devcon rescan                              # Rescan for hardware
```

## 7. Driver Store Cleanup
Complete purge of NVIDIA from driver store:
```cmd
pnputil /enum-drivers | findstr "nvidia"
for /f %i in ('pnputil /enum-drivers ^| findstr "nvidia"') do pnputil /delete-driver %i /uninstall
```
Then reboot and reinstall.

## 8. Windows Update Medic Service
- Service: `WaaSMedicSvc`
- Automatically fixes Windows Update components
- Can re-enable driver updates after you disable them
- **Disable:** `sc config WaaSMedicSvc start=disabled` (may be re-enabled by Windows)

## 9. Windows Update Troubleshooter
Settings → System → Troubleshoot → Other troubleshooters → Windows Update
Use this after any driver installation issues.

## 10. Known Bad NVIDIA Drivers via Windows Update
- Windows Update sometimes pushes buggy drivers
- Driver versions ending in .00 (initial WHQL) are often buggy
- Always check NVIDIA Release Notes before installing

## 11. Device Migration Registry
Feature updates migrate PnP device state:
`HKLM\SYSTEM\CurrentControlSet\Enum\PCI\VEN_10DE...`
- `Driver` key points to new OS driver store
- Old driver entries removed by DDU only

## 12. Driver Ranking Algorithm
Windows selects driver based on:
- Date (newest wins)
- Version number
- WHQL signature
- Device compatibility
NVIDIA.com drivers usually rank higher than Windows Update ones.

## 13. Prevent Windows Update from Running During Driver Install
```cmd
net stop wuauserv
net stop bits
```
Then install NVIDIA driver. Reboot before starting services again.

## 14. Windows Update Pause
Settings → Windows Update → Pause updates (max 5 weeks)
Gives time to install and test GPU driver before Windows replaces it.

## 15. Metered Connection
Set WiFi/Ethernet as metered
Windows Update will not download drivers over metered connections
Settings → Network & Internet → Properties → Metered connection → On
