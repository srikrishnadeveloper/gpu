# Debugging & Logging — All Methods for GPU Diagnosis

## 1. NVIDIA Driver Verbose Logging
Enable registry keys:
```
HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0000
"RmR3DebugLevel"=dword:00000005
"RmR0DebugLevel"=dword:00000005
"RmBuildUpDbg"=dword:00000001
```
Logs written to: `C:\Windows\System32\drivers\NVIDIA\RmNv*

## 2. NVIDIA Nsight / GPU Trace
- Part of NVIDIA Nsight developer tools
- Captures GPU activity, driver calls, performance counters
- Use with Windows Performance Toolkit integration

## 3. ETW (Event Tracing for Windows)
GPU Provider GUIDs:
- `{B7E54B5D-0D8A-4C8E-B4B7-5927C6EAD0E5}` — GPU Tracing
- `{F2BD7A60-0BCC-4C42-AA0F-6E57E2B830A2}` — Microsoft-Windows-DxgKrnl
- `{CA11C036-5D6E-4B17-A8E5-7D140E2BE6A2}` — NVIDIA GPU Provider

Capture:
```
wpr -start GPU -start GPUActivity -start Microsoft.Windows.Kernel.Graphics
```

## 4. GPUView
1. Install Windows Performance Toolkit (WPT)
2. Run: `gpuview.exe`
3. Open .etl trace
4. Visualizes GPU activity, context switching, VSync, DPC latency

## 5. Windows Performance Recorder (WPR)
```
wpr -start GPU -filemode
<reproduce GPU issue>
wpr -stop capture.etl
```

## 6. Windows Performance Analyzer (WPA)
- Open .etl file
- Expand: GPU Activity → GPU Utilization
- Check for: GPU starvation, long DPCs, context switching issues

## 7. Event Viewer GPU Analysis
Key Event IDs:
| Event ID | Source | Meaning |
|----------|--------|---------|
| 4101 | Display | TDR: display driver stopped responding |
| 14 | nvlddmkm | Driver failed to recover |
| 153 | LiveKernelEvent | GPU-related live kernel event |
| 117 | LiveKernelEvent | VIDEO_TDR_FAILURE |
| 141 | LiveKernelEvent | VIDEO_ENGINE_TIMEOUT |
| 0 | pci.sys | PCIe error |
| 47 | WHEA-Logger | WHEA PCIe error |

## 8. BlueScreenView (NirSoft)
- Reads minidump files
- Shows: bug check code, parameters, driver stack
- Look for: `nvlddmkm.sys` on stack, bugcheck 0x10E

## 9. WhoCrashed
- Paid tool, reads crash dumps
- Generates human-readable analysis
- Suggests possible causes

## 10. WinDbg Analysis
```cmd
windbg -z C:\Windows\Minidump\xxxxx.dmp
```
Commands:
```
!analyze -v
lmvm nvlddmkm
kb
```

## 11. NVIDIA Aftermath SDK
- Developer tool for GPU crash analysis
- Captures GPU state at time of crash
- Used by games to report GPU crashes

## 12. Windows Error Reporting (WER)
- `WerFault.exe` captures crash data
- Reports in: `C:\ProgramData\Microsoft\Windows\WER\ReportArchive`
- Check for GPU-related `.wer` files

## 13. PnP Device Logging
Enable verbose PnP logging:
```
HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Setup\LogLevel = 0x80000000
```
Logs: `C:\Windows\INF\setupapi.dev.log`
Look for: NVIDIA device installation entries

## 14. Driver Verifier (Advanced)
⚠️ Can cause boot loops. System Restore point required.
```cmd
verifier /flags 0x209BB /driver nvlddmkm.sys nvpciflt.sys
```
Then reboot and reproduce issue.
If Verifier finds violation → driver bug confirmed.

To disable:
```cmd
verifier /reset
```

## 15. Performance Monitor Counters
```
lodctr /E:GPU
```
Counters:
- `\GPU Adapter Memory\Dedicated Usage`
- `\GPU Engine\<gpu>\Utilization Percentage`
- `\GPU Process Memory\Dedicated Usage`

## 16. GPU Initialization Sequence Logging
- Enable boot logging: `msconfig → Boot → Boot log`
- Check: `C:\Windows\ntbtlog.txt` for driver loading sequence
- Look for NVIDIA driver loading order and failures

## 17. Debug Build of NVIDIA Driver
- NVIDIA provides debug drivers for developers (NDA)
- Contact NVIDIA Developer Program
- Not available publicly

## 18. DXDiag Comprehensive Report
```
dxdiag /x dxdiag_output.xml
/t dxdiag_output.txt
```
Check:
- Display devices
- DirectX features
- Driver signing
- WHQL status

## 19. System Information Report
```
msinfo32 /report systeminfo.txt
```
Check: Hardware Resources → Conflicts/Sharing → GPU IRQ conflicts
Check: Components → Display → NVIDIA

## 20. Crash Dump Configuration
```
System Properties → Advanced → Startup and Recovery → Settings
```
- Select: "Small memory dump (256 KB)"
- Dump file: `%SystemRoot%\Minidump`
- Or: "Kernel memory dump" for full analysis
