# Power Management — All Software Fixes

## 1. Windows Power Plans
- **High Performance** — disables most power saving, keeps PCIe ASPM off
- **Ultimate Performance** — even more aggressive (may not reduce temps)
- Create custom: `powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61`

## 2. PCIe Link State Power Management
- Set to OFF: `powercfg -setacvalueindex SCHEME_CURRENT SUB_PCIEXPRESS ASPM 0`
- Or via Power Options GUI: PCI Express → Link State Power Management → Off

## 3. Disable GPU D3cold State
- Registry: `HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Power`
- `EnableRuntimePowerManagement` = 0
- `DisableGpuASPM` = 1 (under nvpciflt Parameters)

## 4. NVIDIA Power Management Mode
- Prefer Maximum Performance (registry: PowerManagementMode = 2)
- Prevents GPU from downclocking
- Helps if Code 43 occurs during P-state transitions

## 5. Modern Standby vs S3
- Check with: `powercfg /a`
- If S0 Low Power Idle (Modern Standby): Set `PlatformAoAcOverride = 0` in registry
- S3 preferred for GPU stability

## 6. Fast Startup Disable
- `powercfg /h off` — also disables hibernation
- Prevents GPU state from being frozen across reboots

## 7. Dynamic Boost
- Controlled by vBIOS + EC firmware
- No user toggle in NVIDIA Control Panel (removed for RTX 40 series)
- Monitor with: `nvidia-smi --query-gpu=power.draw`

## 8. Battery vs AC Profile
- Set separate power plans for battery and AC
- GPU may behave differently on battery (lower TGP)
- Always test GPU on AC power

## 9. Processor Power Management
- Set min/max processor state to 100% for GPU testing
- Prevents CPU from throttling which can affect GPU Dynamic Boost

## 10. GPU Power Limit Adjustment
- MSI Afterburner: reduce power limit to test stability
- `nvidia-smi -pl <value>` (if supported by vBIOS)
- Reducing power can help if VRAM is marginal

## 11. Windows Power Efficiency Report
`powercfg /energy -output report.html`
- Check for: ASPM warnings, USB suspend, CPU utilization

## 12. Sleep Study (Modern Standby)
`powercfg /sleepstudy`
- Analyzes D3cold transitions for GPU

## 13. Turn Off Display & Sleep Timeouts
Set to Never during GPU testing
Prevents driver from trying to suspend GPU

## 14. USB Selective Suspend
Disable: Power Plan → USB settings → USB selective suspend → Disabled
Can interfere with PCIe power management

## 15. NVIDIA PowerMizer (Legacy)
- Registry: `PowerMizerEnable` = 0 (disable)
- Not effective in modern drivers (R515+)

## 16. Disable CPU Idle States
`powercfg -setacvalueindex SCHEME_CURRENT SUB_PROCESSOR IDLEDISABLE 1`
- Prevents deep C-states that can delay GPU interrupt response
