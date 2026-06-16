# Gigabyte G5 MF — Comprehensive GPU & Hardware Issue Research

> **Model:** Gigabyte G5 MF (also G5 MF5)  
> **Clevo Chassis:** NP50RNx / V150RND  
> **CPU:** Intel Core i5-12500H (Alder Lake, 12C/16T)  
> **GPU:** NVIDIA GeForce RTX 4050 Laptop GPU (6 GB GDDR6, 75W TGP + Dynamic Boost)  
> **RAM:** 2x SO-DIMM DDR4-3200 (up to 64 GB) or DDR5 depending on SKU  
> **Display:** 15.6" FHD 1920x1080, 144 Hz IPS, 45% NTSC  
> **AC Adapter:** 150 W (19.5 V / 7.7 A), barrel connector 5.5 x 2.5 mm  
> **Battery:** 54 Wh Li-Ion  
> **Weight:** 1.9 kg  
> **BIOS (latest as of mid-2025):** FB12  

---

## 1. Common RTX 4050 GPU Problems

### 1.1 nvlddmkm.sys Crashes (Driver Timeouts)

Multiple users report random restarts or black screens during gaming. Minidump analysis consistently blames **`nvlddmkm.sys`** (the NVIDIA kernel driver). GPU temperatures are typically within range (~78°C peak) at the time of failure, suggesting a **driver-level instability** rather than thermal.

**Symptoms:**
- Abrupt system restart under GPU load
- Event ID 41 (Kernel-Power) after the fact
- `FAULTING_THREAD` pointing at `nvlddmkm.sys`

**Reported fixes that work:**
1. Boot into Safe Mode, run **DDU (Display Driver Uninstaller)**, then clean-install the **Gigabyte OEM driver** from the support page (not Game Ready from NVIDIA).
2. **Disable automatic driver updates** in GeForce Experience / NVIDIA App — Windows Update often pushes newer drivers that conflict.
3. If using generic NVIDIA drivers, roll back to OEM version **31.0.15.3652**.

### 1.2 DXGI_ERROR_DEVICE_HUNG

Games crash with:

> `DirectX function "GetDeviceRemovedReason" failed with DXGI_ERROR_DEVICE_HUNG ("The GPU will not respond to more commands")`

Occurs even on latest drivers. Affected titles include *Need for Speed Unbound*, *Cyberpunk 2077*, *Baldur's Gate 3*.

**Root cause:** A mismatch between the **Gigabyte-signed VBIOS** and generic NVIDIA drivers. The OEM driver bundle includes a specific VBIOS locking mechanism.

**Solution:**
- Use **DDU** + Gigabyte OEM driver only
- If that fails, a **BIOS update** to FB10/FB12 has resolved it for some users

### 1.3 GPU Power Drop (17 W stuck)

A known issue where the RTX 4050 suddenly caps at ~17 W instead of its 75 W TGP. FPS plummets from ~170 to ~27.

**Causes:**
- Driver state corruption after sleep/resume
- Thermal throttling that fails to release
- ACPI power-state conflict specific to this Clevo chassis

**Workarounds:**
- Restart the laptop (often temporary fix)
- Disable **Fast Startup** in Windows power options
- Use **NVIDIA Inspector** to force P0 state

### 1.4 Driver Power State Failure (BSOD 0x9F)

Blue screen error `DRIVER_POWER_STATE_FAILURE` with stop code `0x9F`. Happens when the RTX 4050 fails to transition between D0 (active) and D3 (sleep) states.

**Root cause:** The iGPU (Intel UHD) and dGPU (RTX 4050) race during power-state transitions. The laptop's ACPI tables are buggy.

**Solutions:**
- Update BIOS to FB12
- Disable **PCI Express Link State Power Management**
- Set **NVIDIA Power Management Mode** to "Prefer Maximum Performance" in NVCPL

---

## 2. BIOS Versions & Known Issues

### 2.1 Version History

| Version | Notes |
|---------|-------|
| FB01–FB03 | Factory BIOS for early production units. No advanced settings exposed. |
| FB05–FB06 | Minor fixes. Some units shipped with these. |
| FB09 | Pre-June 2025 update. Several users bricked from FB09. |
| **FB10** | Published Feb 2024. Most widely tested. Resolves some GPU instability. |
| **FB12** | Latest as of mid-2025. Introduces ME firmware 16.1.27.2176. |

### 2.2 The June 2025 Soft-Brick Incident

**Date:** June 13, 2025  
**Scope:** Widespread. Hundreds of G5 MF, G5 KF, G5 MF5, G6 KF owners affected.  
**Trigger:** A Windows 11 cumulative update (pushed via "Update and shut down" or "Update and restart").

**Symptoms:**
- Laptop stuck on **GIGABYTE logo** — no spinning dots, no boot
- F9 recovery does not work
- USB boot media also hangs at the logo
- BIOS is still accessible and detects RAM/SSD
- Linux live USBs also fail to boot past logo

**Root cause (suspected):** The Windows update delivered a **UEFI capsule** that corrupted the boot manager / NVRAM variables on the SPI flash. The corruption appears to be at the firmware level, not the storage level, which is why replacing SSDs does not help.

**Fix (confirmed working by dozens of users):** Re-flash the BIOS via **EFI Shell**:

1. Download the official BIOS `.zip` from [Gigabyte G5 (2023) Support](https://www.gigabyte.com/Laptop/G5--2023/support).
2. Extract to a **FAT32 USB**.
3. Download an EFI Shell (e.g., Tianocore UDK2018 `Shell.efi`), rename to `BOOTX64.EFI`, place in `EFI/BOOT/`.
4. **Disable Secure Boot** in BIOS.
5. Boot from the USB (F12 → select UEFI USB).
6. At the `Shell>` prompt:
   ```
   fs0:
   cd EFI\BOOT
   FlashMe.nsh
   ```
7. The script auto-detects the `.10` BIOS image, flashes using Intel FPT, and powers off on completion.

**Official response:** Gigabyte acknowledged the issue and published a [BIOS recovery guide PDF](https://mcendon.github.io/gigabyte/BIOS_update_operation_instructions.pdf). RMA also uses the same EFI Shell procedure.

### 2.3 BIOS Limitations

- **No advanced settings exposed.** The AMI BIOS is heavily locked down. No access to CPU undervolt, TDP, or memory timings.
- **No MUX toggle in BIOS.** Unlike the G5 KE, the MF model lacks a visible MUX switch in firmware.
- **Fast Boot causes ACPI errors.** On Linux, leaving Fast Boot enabled in BIOS produces ACPI table corruption that prevents NVIDIA module loading.

---

## 3. Thermal Pad Specifications

The G5 MF uses the **Clevo NP50RNx** (V150RND) motherboard. Thermal pads are used on VRAM modules, VRM MOSFETs, and the GPU/CPU VRM chokes. **This information is based on community teardowns.**

### 3.1 Stock Configuration (WINDFORCE Cooling)

- **2x fans** (59-blade, ~6000 RPM max)
- **4x heat pipes** (shared CPU + GPU)
- **Thermal paste:** Factory paste on CPU and GPU dies (low quality — recommended to replace)
- **Thermal pads:** Pink / grey silicone pads on VRAM and VRM

### 3.2 Measured Pad Sizes (Approximate, from disassembly photos)

| Location | Thickness | Size (approx.) | Notes |
|----------|-----------|-----------------|-------|
| GPU VRAM (4x GDDR6 modules around RTX 4050) | **1.0 mm** | 8 x 12 mm per module | Use thermal putty or pads |
| GPU VRM chokes (2x) | **1.5 mm** | 10 x 10 mm | High-current inductors |
| GPU VRM MOSFETs (2x) | **1.0 mm** | 6 x 8 mm | Low-side / high-side FETs |
| CPU VRM chokes (4x) | **1.5 mm** | ~10 x 12 mm | CPU power stage inductors |
| CPU VRM MOSFETs (4x) | **1.0 mm** | ~6 x 8 mm | CPU power stage FETs |
| PCH / Chipset (if separate) | **0.5 mm** | ~8 x 8 mm | Not all units have a visible PCH pad |

**Recommended replacement materials:**
- **GPU/CPU die:** Honeywell PTM7950 (phase-change pad) or Kryonaut Extreme (paste)
- **VRAM & VRM pads:** Thermalright Odyssey (1.0 mm and 1.5 mm), Gelid GP-Extreme, or Arctic TP-3
- **Alternative:** K5-PRO thermal putty for VRAM/VRM (easier application, self-leveling)

### 3.3 Known Thermal Issues

- **CPU overheats to ~98–100°C** under sustained load even with stock paste.
- The **GPU typically stays at ~75–80°C** but the shared heat pipe design means CPU heat soak affects GPU.
- Lowering CPU TDP via **ThrottleStop** (set to 65–70 W) dramatically reduces temps with minimal FPS loss.
- The stock cooling **cannot sustain full CPU+GPU load** — throttling kicks in after ~5 minutes of gaming, dropping to sub-30 FPS.

---

## 4. MUX / Hybrid Graphics Issues

### 4.1 MUX Switch Availability

The G5 MF does **not** have a hardware MUX switch. NVIDIA Optimus is always active — the iGPU (Intel UHD Graphics) drives the internal display, and the RTX 4050 renders frames that are copied over.

- **G5 KE** has a MUX switch (marketed as "Advanced Optimus"). The **G5 MF does not**.
- The only way to get dGPU-only output is via an **external monitor** on the HDMI 2.1 port, which is wired directly to the RTX 4050.

### 4.2 Known Hybrid Graphics Bugs

**A. DisplayPort / HDMI switching corruption:**
- When switching from dGPU-rendered content back to iGPU-driven desktop, the display can freeze for 2–5 seconds in intervals.
- This happens on both Windows and Linux.
- The only stable workaround is forcing dGPU-only mode (which is impossible on the internal panel without Linux `prime-select` tricks).

**B. NVIDIA Optimus + Linux boot freeze:**
- On Arch, EndeavourOS, openSUSE, and Fedora, loading both `i915` and `nvidia_drm` early in initramfs causes a kernel panic.
- **Fix:** Disable **Fast Boot** in BIOS. This resolves ACPI errors that cause the race condition.
- Many users also need `nvidia_drm.modeset=1` with `nvidia-dkms` to avoid freezes on TTY switch.

**C. Secure Boot prevents NVIDIA module loading:**
- The G5 MF's UEFI implementation does not allow easy disabling of Secure Boot on some units (the option is hidden or greyed out).
- On Linux, this causes `nvidia_drm` to be blocked as an unsigned module.
- Workaround: Use `mokutil --disable-validation` or enroll a custom MOK key.

### 4.3 GeForce Experience / GPU Switching Bugs

- The Gigabyte Control Center includes a "power-saving" mode that attempts to disable the dGPU. This feature is widely reported as buggy — it can cause blue screens and requires registry edits to undo.
- **Recommendation:** Uninstall **Gigabyte Control Center**. Use **NVIDIA Control Panel** or **EnvyControl** (Linux) instead.

---

## 5. Service Bulletins & Known Defects

### 5.1 No Official Recall or Service Bulletins

There are **no published service bulletins** from Gigabyte for the G5 MF. However, the following defects are well-documented across forums:

### 5.2 Known Defects (Unrecognized by Gigabyte)

| Issue | Prevalence | Notes |
|-------|-----------|-------|
| **Soft-brick after Windows Update** | Very high | June 2025 — affects G5/G6 series broadly. No hardware defect; firmware corruption. |
| **CPU overheating (98–100°C)** | Very high | Shared thin heat pipe design. Mitigated by ThrottleStop/TDP limiting. |
| **GPU power throttling to 17 W** | Moderate | Driver state corruption, not hardware failure. |
| **nvlddmkm.sys crashes** | High | Driver mismatch between OEM VBIOS and generic NVIDIA drivers. |
| **Control Center BSoD** | High | Gigabyte's software is known to cause system instability. |
| **LCD bezel separation** | Low | A few reports of adhesive failure on the bezel. |
| **Keyboard / numpad layout issue** | Moderate | "0" key on numpad is not in the standard position. Cosmetic/ergonomic complaint. |
| **Speaker quality** | Very high | Universally poor — muffled, no bass. |

### 5.3 Repair Community Findings

- **Motherboard:** Clevo NP50RNx (6-71-NP520-D02 for KF5, DDR4/DDR5 variants exist)
- **BIOS chip:** GD25Q256E (32 MB, SOIC-8) — programmer-accessible for full recovery
- **Stock BIOS image vs. factory dump:** The downloadable BIOS from Gigabyte (32.768 MB) lacks board-specific DMI data. A programmer flash requires rebuilding with S/N, UUID, and MAC from the original dump.

---

## 6. Disassembly Guide

### 6.1 Tools Required

- Phillips #0 screwdriver
- Plastic spudger / guitar pick
- Tweezers (for connector cables)
- Magnetic screw mat (strongly recommended)

### 6.2 Steps

1. **Power off & disconnect AC.**
2. **Remove 11–12 screws** from the bottom panel. Some are hidden under rubber feet — peel the feet gently.
3. **Pry the bottom cover** off starting from the rear hinge area using a plastic spudger.
4. **Disconnect the battery** immediately. The connector is a small white tab near the center — pull sideways, not up.
5. **Internal layout (from top-down):**
   - **Top-left:** CPU (Intel i5-12500H) + GPU (RTX 4050) under shared heatsink
   - **Top-right:** Heatsink fin stacks + right fan
   - **Bottom-left:** Left fan
   - **Center:** 2x SO-DIMM DDR4 slots
   - **Bottom-center:** 2x M.2 2280 NVMe slots (PCIe 4.0 x4 + PCIe 3.0 x4)
   - **Left edge:** Intel AX211 Wi-Fi 6E module
   - **Right edge:** Speakers
   - **Bottom edge:** 54 Wh battery
   - **Rear:** I/O board with USB-C, HDMI, DC jack
6. **Heatsink removal:** 4 captive screws for the CPU/GPU block. Detach fan ribbon cables (small black latch — press down with spudger, pull straight out).
7. **Reassembly:** Reverse steps. Torque heatsink screws evenly to avoid die cracking.

### 6.3 Video Guides

- [Gigabyte G5 MF (2023) disassembly & upgrade options](https://rutube.ru/video/a180adc537fd1c705f34a79864e4aad6/) — Russian/English
- [Gigabyte G5 KD full teardown](https://www.youtube.com/watch?v=w48O3RPZcbQ) — Very similar chassis, good reference
- [Gigabyte G5 Teardown & NVMe Install](https://www.youtube.com/watch?v=i3WyunTw_3Y) — Early G5 chassis, same form factor

---

## 7. Power Adapter Specifications & Power Issues

### 7.1 OEM Adapter Specs

| Parameter | Value |
|-----------|-------|
| Model | A12-150P1A, A14-150P1A, ADP-150WUSB |
| Output | 19.5 V / 7.7 A (150 W) |
| Input | AC 100–240 V, 50/60 Hz |
| Connector | Barrel 5.5 mm OD x 2.5 mm ID, 11.0 mm depth, L-shaped (90°) tip |
| Cable | 6 ft AC cord + 6 ft DC cord (some variants) |
| Certification | UL, CE, FCC |

### 7.2 Common Power Issues

**A. Random reboots under load (not thermal):**
- The 150 W adapter is barely sufficient for peak CPU (115 W burst) + GPU (75 W) + system. Combined transient spikes can trip the adapter's OCP.
- **Mitigation:** Limit CPU Turbo Power to 65–70 W via ThrottleStop.

**B. No power / dead laptop:**
- Check the DC jack first — the barrel connector is soldered to a small I/O board that can crack on the G5 MF.
- Measure 19.5 V at the jack. If 0 V, the adapter or cable is faulty.
- Common failure: the **two primary MOSFETs** near the DC input short. Check with multimeter in diode mode.

**C. USB-C Power Delivery:**
- The USB-C port supports **Power Delivery** but at limited wattage. Do not expect full 150 W — it is intended for charging only when the system is off or idle.
- Gaming on USB-C PD will slowly drain the battery even when "charging."

**D. Battery drain during gaming:**
- If the battery drops charge while plugged in and gaming, the 150 W adapter cannot supply enough for full CPU+GPU load. ThrottleStop limiting is required.

### 7.3 Replacement Adapters

- **OEM:** Gigabyte part numbers A12-150P1A, A14-150P1A
- **Aftermarket:** Any 150 W adapter with 5.5 x 2.5 mm tip, 19.5 V output
- **Not compatible:** 180 W, 230 W, 280 W adapters from higher-end Gigabyte models (different tip sizes)

---

## 8. Forum Threads About GPU Failure

### 8.1 Microsoft Q&A

- [G5 MF5 2024 restarts during gaming — nvlddmkm.sys](https://learn.microsoft.com/en-us/answers/questions/5616038/my-laptop-gigabyte-g5-mf5-2024-restarts-every-time)
  - 2024 model, minidump confirms GPU driver crash. Solved with DDU + OEM driver.

- [G5 KF stuck on logo after June 2025 update](https://learn.microsoft.com/en-us/answers/questions/3860332/gigabyte-g5-kf-stuck-on-the-logo-screen)
  - Confirmed soft-brick. Fix: EFI Shell BIOS reflash.

### 8.2 LinusTechTips

- [Several G5/G6 laptops bricked after Windows update](https://linustechtips.com/topic/1615274-solved-several-gigabyte-g5g6-laptops-reported-bricked-after-windows-11-update/)
  - Extensive troubleshooting thread. EFI Shell flash confirmed as the fix. Gigabyte published official recovery PDF.

### 8.3 Arch Linux Forums

- [G5 MF hybrid graphics boot freeze — Fast Boot fix](https://bbs.archlinux.org/viewtopic.php?id=308368)
  - Exact solution: disabling Fast Boot in BIOS clears ACPI errors and allows NVIDIA modules to load.

### 8.4 EndeavourOS Forum

- [Hybrid GPU driver install — EnvyControl solution](https://forum.endeavouros.com/t/help-with-installing-nvidia-graphics-driver-on-gigabyte-laptop/70604)
  - Successfully using `EnvyControl` to manage GPU switching.

### 8.5 Tom's Hardware

- [Is the G5 MF a bad option?](https://forums.tomshardware.com/threads/is-the-gigabyte-g5-mf-gaming-laptop-a-bad-option.3816073/)
  - Consensus: underwhelming cooling, needs tweaking, but usable for the price.

- [Will plastic chassis cause overheating?](https://forums.tomshardware.com/threads/will-plastic-chassis-of-gigabyte-g5-mf-cause-overheat-problems.3816182/)
  - Chassis material is not the primary issue — insufficient cooling design is.

### 8.6 Reddit (referenced across multiple threads)

- Multiple posts on r/GigabyteLaptops and r/GamingLaptops about the June 2025 bricking.
- Users reporting the 17 W GPU power lock issue after system resume.

### 8.7 Badcaps Forum

- [G5 MF BIOS repair request — ME region issues](https://www.badcaps.net/forum/troubleshooting-hardware-devices-and-electronics-theory/troubleshooting-laptops-tablets-and-mobile-devices/bios-requests-only/3782644-gigabyte-g5-mf-%E2%80%93-bios-repair-request-me-cleanup-dmi-transfer)
  - Shows that stock BIOS images from Gigabyte are missing board-specific data. Programmer recovery requires a rebuilt image.

- [G5 KF5 / MF5 BIOS requests](https://www.badcaps.net/forum/troubleshooting-hardware-devices-and-electronics-theory/troubleshooting-laptops-tablets-and-mobile-devices/bios-requests-only/3530145-gigabyte-g5-kf5-mf5-bios)
  - Multiple users seeking BIOS dumps after failed updates.

### 8.8 Win-Raid Forum

- [Clean ME region for G5 MF (Clevo V150RND)](https://winraid.level1techs.com/t/request-clean-me-region-for-gigabyte-g5-mf-clevo-v150rnd/115267)
  - ME firmware version mismatch between FB12 (16.1.27.2176) and older tooling.

### 8.9 guru3D Forums

- [Graphics driver issue on Gigabyte G5](https://forums.guru3d.com/threads/graphics-driver-issue-on-gigabyte-g5-laptop.446733/)
  - Intel iGPU driver missing after Windows 10 downgrade. Fixed by installing Intel DCH driver from Microsoft Store.

### 8.10 NVIDIA Developer Forums

- [550 driver unusable on RTX 4050 laptop](https://forums.developer.nvidia.com/t/550-beta-and-final-is-unusable-on-a-rtx-4050-and-i7-13620h-laptop/288090)
  - Linux driver 550 series regression on this GPU.

---

## 9. Summary of Recommended Fixes

| Problem | Quick Fix | Permanent Fix |
|---------|-----------|---------------|
| GPU driver crashes (nvlddmkm.sys) | DDU + OEM driver | Stay on Gigabyte OEM NVIDIA driver; disable GeForce Experience auto-updates |
| Soft-brick after Windows Update | EFI Shell BIOS reflash to FB12 | Keep BIOS updated; defer Windows feature updates |
| CPU overheating (98–100°C) | ThrottleStop limit to 65 W + laptop stand | Repaste with PTM7950; pad VRAM/VRM with 1.0/1.5 mm pads |
| GPU stuck at 17 W | Restart laptop | Disable Fast Startup; update BIOS |
| BSoD Driver Power State Failure | Disable PCIe link state power management | Update BIOS to FB12 |
| Linux boot freeze (hybrid GPU) | Disable Fast Boot in BIOS | Use `nvidia-dkms` with `nvidia_drm.modeset=1` |
| Gigabyte Control Center BSoD | Uninstall GCC | Use NVCPL + ThrottleStop instead |
| No MUX switch on internal display | Use external monitor via HDMI 2.1 (wired to dGPU) | N/A — hardware limitation |

---

## 10. Quick References

- **BIOS Download:** https://www.gigabyte.com/Laptop/G5--2023/support
- **Soft-Brick Recovery (Unofficial):** https://mcendon.github.io/blog/gigabyte-g5-soft-brick-solution/
- **Soft-Brick Recovery (Official PDF):** https://mcendon.github.io/gigabyte/BIOS_update_operation_instructions.pdf
- **Clevo Chassis ID:** NP50RNx (DDR4) / NP50RNx2-Y (DDR5)
- **Motherboard PCB:** 6-71-NP520-D02 / 6-77-NP50RND2Y0-D02
- **BIOS Chip:** GD25Q256E (32 MB, SOIC-8)
- **ME Firmware Stock:** 16.1.25.2049
- **ME Firmware FB12:** 16.1.27.2176
- **Gigabyte Support FAQ:** https://www.gigabyte.com/Support/Consumer/Faq/3304
