# Linux NVIDIA Laptop GPU Testing — Complete Guide

> **Applicable to:** RTX 4050/4060/4070/4080/4090 laptop GPUs, GTX/RTX desktop GPUs, and Optimus laptops  
> **Distros covered:** Ubuntu (22.04 / 24.04 LTS), Linux Mint (21.x / 22), Fedora (40 / 41)  
> **Last updated:** June 2026

---

## Table of Contents

1. [Creating Ubuntu Bootable USB](#1-creating-ubuntu-bootable-usb)
2. [Testing GPU in "Try Ubuntu" Live Session](#2-testing-gpu-in-try-ubuntu-live-session)
3. [Installing NVIDIA Drivers in Linux Live Session Temporarily](#3-installing-nvidia-drivers-in-linux-live-session-temporarily)
4. [nvidia-smi and nvidia-settings Complete Guide](#4-nvidia-smi-and-nvidia-settings-complete-guide)
5. [Checking if dGPU is Detected](#5-checking-if-dgpu-is-detected)
6. [PRIME/Optimus Configuration](#6-primeoptimus-configuration)
7. [Running FurMark / GpuTest / glxgears / glmark2 on Linux](#7-running-furmark-gputest-glxgears-glmark2-on-linux)
8. [Benchmarking GPU on Linux](#8-benchmarking-gpu-on-linux)
9. [Checking GPU Temperatures](#9-checking-gpu-temperatures)
10. [Interpreting Kernel Messages (dmesg for NVIDIA)](#10-interpreting-kernel-messages-dmesg-for-nvidia)
11. [Difference Between Nouveau and Proprietary NVIDIA Drivers](#11-difference-between-nouveau-and-proprietary-nvidia-drivers)
12. [What It Means If GPU Works on Linux but Not Windows](#12-what-it-means-if-gpu-works-on-linux-but-not-windows)
13. [What It Means If GPU Fails on Both Linux and Windows](#13-what-it-means-if-gpu-fails-on-both-linux-and-windows)
14. [Bumblebee / Optimus Manager Setup](#14-bumblebee--optimus-manager-setup-deprecated)
15. [How to Force dGPU on Linux (6 Methods)](#15-how-to-force-dgpu-on-linux-6-methods)
16. [Linux Mint vs Ubuntu vs Fedora for NVIDIA Testing](#16-linux-mint-vs-ubuntu-vs-fedora-for-nvidia-testing)
17. [Quick Reference Cheatsheet](#17-quick-reference-cheatsheet)

---

## 1. Creating Ubuntu Bootable USB

### 1.1 Requirements

| Item | Notes |
|------|-------|
| USB drive | ≥ 8 GB (16 GB recommended), USB 3.0+ |
| Ubuntu ISO | Download from https://ubuntu.com/download/desktop |
| Rufus (Windows) | https://rufus.ie — v4.5+ |
| Ventoy (cross-platform) | https://www.ventoy.net |
| dd (Linux / macOS) | Built-in command-line tool |
| Checksum utility | `certutil -hashfile` (Win), `sha256sum` (Linux), `shasum -a 256` (macOS) |

### 1.2 Verify the ISO Checksum

Before writing, **always verify the ISO integrity**:

```powershell
# Windows (PowerShell)
certutil -hashfile ubuntu-24.04-desktop-amd64.iso SHA256
```

```bash
# Linux
sha256sum ubuntu-24.04-desktop-amd64.iso

# macOS
shasum -a 256 ubuntu-24.04-desktop-amd64.iso
```

Compare against the SHA256SUMS file published at releases.ubuntu.com.

### 1.3 Rufus on Windows

1. Download and run **Rufus** (no installation needed).
2. Plug in USB drive.
3. Under **Device**, select your USB drive.
4. Click **SELECT** and choose the Ubuntu ISO.
5. **Partition scheme:** GPT (for UEFI systems) or MBR (for legacy BIOS).
6. **Target system:** UEFI (non-CSM) or BIOS or UEFI-CSM.
7. **File system:** FAT32 (default).
8. Click **START**.
9. When prompted about ISO mode, select **"Write in DD mode"** if you encounter boot issues with the default mode.
10. Wait for completion ("READY").

> **Tip:** For modern laptops (2020+), use GPT + UEFI. If the laptop won't boot the USB, retry with **DD mode** in Rufus.

### 1.4 dd on Linux

```bash
# Identify your USB device (BE VERY CAREFUL — wrong device = data loss)
lsblk
sudo fdisk -l

# Unmount any mounted partitions
sudo umount /dev/sdX1  # replace with actual device

# Write the ISO (this destroys all data on /dev/sdX)
sudo dd if=ubuntu-24.04-desktop-amd64.iso of=/dev/sdX bs=4M status=progress conv=fsync

# Verify the write
sudo dd if=/dev/sdX bs=4M count=10 | sha256sum
# Compare against the first 40MB of the ISO (adjust count as needed)
```

**Safety checklist before dd:**
- Check output of `lsblk` — the target device should NOT be your system disk.
- USB devices are typically `/dev/sdb`, `/dev/sdc`, or `/dev/sdX`.
- On NVMe-only systems, USB may appear as `/dev/sda`.
- The `of=` parameter should be the **device**, not a partition (e.g., `/dev/sdb`, not `/dev/sdb1`).

### 1.5 Ventoy (Cross-Platform)

Ventoy creates a bootable USB that can hold **multiple ISOs** — you just copy ISO files to the data partition.

```bash
# Download from https://github.com/ventoy/Ventoy/releases
# Extract and run:
sudo sh Ventoy2Disk.sh -i /dev/sdX
```

Then simply **copy** `ubuntu-24.04-desktop-amd64.iso` to the Ventoy data partition. No re-flashing needed for different ISOs.

**Ventoy advantages:**
- Keep multiple Linux distros on one stick.
- Add/remove ISOs by file copy.
- No re-flash when you want a different distro.

### 1.6 Booting from USB

1. Enter boot menu (varies by manufacturer):
   - **F12** — Dell, Lenovo, Acer
   - **F9** — HP
   - **F2** — Asus
   - **Esc** — Some Lenovo, HP
   - **F7** — Some Lenovo
   - **Option key at startup** — Mac
2. Select **UEFI: <USB drive name>** (preferred) or **<USB drive name>**.
3. In GRUB, select **"Try Ubuntu"** (or **"Try Ubuntu without installing"**).

**Secure Boot note:** If Ubuntu won't boot, try disabling Secure Boot in BIOS. Some NVIDIA cards require Secure Boot off for proprietary driver installation (even in live session).

---

## 2. Testing GPU in "Try Ubuntu" Live Session

The "Try Ubuntu" live environment provides a full desktop with kernel drivers loaded. This is ideal for initial GPU diagnostics.

### 2.1 Before You Begin

```bash
# Open a terminal (Ctrl+Alt+T)
# Switch to root for some commands
sudo -i
```

### 2.2 lspci — List PCI Devices

The most fundamental check: does the system see your GPU at the PCI level?

```bash
# Basic listing — look for "VGA compatible controller" or "3D controller"
lspci

# Filter for NVIDIA / VGA / 3D
lspci | grep -E "VGA|3D|NVIDIA"

# Verbose output — shows kernel driver in use
lspci -v | grep -A 20 -E "VGA|3D"

# Show kernel driver and modules
lspci -k
```

**Example output for a dual-GPU laptop:**

```
01:00.0 3D controller: NVIDIA Corporation AD107M [GeForce RTX 4050 Max-Q / Mobile] (rev a1)
    Subsystem: Dell Device 0c0f
    Kernel driver in use: nouveau
    Kernel modules: nouveau, nvidiafb
```

**Key observations:**
- If the GPU appears in `lspci`, it is detected at the hardware level.
- The kernel driver shown indicates which driver is loaded (`nouveau` or `nvidia`).
- If `Kernel driver in use: N/A` or no driver listed, the card is seen but no driver is bound.

### 2.3 lspci -k — Kernel Driver Details

```bash
lspci -k

# Output example showing NVIDIA section:
# 01:00.0 3D controller: NVIDIA Corporation AD107M [GeForce RTX 4050 Max-Q / Mobile] (rev a1)
#     Subsystem: Dell Device 0c0f
#     Kernel driver in use: nouveau
#     Kernel modules: nouveau, nvidiafb
```

**What to check:**
1. **Presence** — Is the GPU listed at all? If no, there may be a hardware, BIOS, or ACPI issue.
2. **Driver binding** — `Kernel driver in use:` should be `nouveau` (default in live session) or `nvidia` (after driver install).
3. **Modules available** — `Kernel modules:` shows which drivers can bind.

### 2.4 glxinfo — OpenGL Information

**Install mesa-utils if not present** (usually it is in Ubuntu live session):

```bash
sudo apt update && sudo apt install -y mesa-utils
```

```bash
# Basic OpenGL info
glxinfo

# Check OpenGL renderer (the GPU OpenGL will use)
glxinfo | grep "OpenGL renderer"

# Check if hardware acceleration is active
glxinfo | grep "OpenGL vendor"
glxinfo | grep "OpenGL version"
glxinfo | grep "direct rendering"

# Comprehensive output for analysis
glxinfo -B
```

**Example outputs:**

**Nouveau driver (software-ish rendering):**
```
OpenGL vendor string: nouveau
OpenGL renderer string: NV186 (AD107M)
OpenGL version string: 4.6 (Compatibility Profile) Mesa 24.0.3
direct rendering: Yes
```

**Proprietary NVIDIA driver (hardware accelerated):**
```
OpenGL vendor string: NVIDIA Corporation
OpenGL renderer string: NVIDIA GeForce RTX 4050 Laptop GPU/PCIe/SSE2
OpenGL version string: 4.6.0 NVIDIA 550.120
direct rendering: Yes
```

**Software rendering (no GPU acceleration — this is BAD):**
```
OpenGL vendor string: Mesa/X.org
OpenGL renderer string: llvmpipe (LLVM 17.0.6, 256 bits)
OpenGL version string: 4.5 (Core Profile) Mesa 24.0.3
direct rendering: Yes
```

> **If you see `llvmpipe`**, the GPU is not being used for rendering. This could mean the display is running on the iGPU and the dGPU is not accessible for rendering, or the driver failed to load.

### 2.5 glxgears — Quick FPS Test

```bash
# Basic FPS test (runs in a window, shows FPS every 5 seconds)
glxgears

# Fullscreen at a specific resolution
glxgears -fullscreen

# Set geometry
glxgears -geometry 800x600+0+0

# Run with specific visual
glxgears -display :0
```

**Interpreting glxgears:**
- **Nouveau + dGPU:** 300–3000 FPS at default window size (250x250).
- **NVIDIA proprietary + dGPU:** 5000–60000+ FPS depending on GPU.
- **llvmpipe (software):** 30–200 FPS — clearly slow.
- **iGPU only (Intel/AMD):** 500–3000 FPS.

> **Important:** glxgears is a **synthetic, low-stress test**. High FPS does not guarantee stability, and low FPS does not guarantee a hardware fault — it may just mean the iGPU is active.

### 2.6 What to Check in the Live Session

| Checklist Item | Good | Bad |
|----------------|------|-----|
| `lspci` shows NVIDIA GPU | GPU listed | No GPU entry |
| `lspci -k` shows driver bound | `nouveau` or `nvidia` | No driver or `N/A` |
| `glxinfo | grep renderer` | NVIDIA/nouveau GPU name | `llvmpipe` |
| `glxinfo | grep "direct rendering"` | `Yes` | `No` |
| `glxgears` (default window) | ≥ 300 FPS (nouveau), ≥ 5000 (nvidia) | < 60 FPS |

---

## 3. Installing NVIDIA Drivers in Linux Live Session Temporarily

In a "Try Ubuntu" session, you can **temporarily install** the proprietary NVIDIA driver to test GPU functionality without a full install.

> **Caveat:** Live sessions have no persistent storage. Everything is in-memory (tmpfs). Driver installation lasts only until reboot. This is intentional for testing.

### 3.1 Preparation — Enable Universe/Multiverse Repos

```bash
sudo add-apt-repository universe
sudo add-apt-repository multiverse
sudo apt update
```

### 3.2 Identify the Recommended Driver

```bash
# Install ubuntu-drivers if not present
sudo apt install -y ubuntu-drivers-common

# List available drivers and recommended one
ubuntu-drivers devices

# Example output:
# == /sys/devices/pci0000:00/0000:00:01.0/0000:01:00.0 ==
# vendor   : NVIDIA Corporation
# model    : AD107M [GeForce RTX 4050 Max-Q / Mobile]
# driver   : nvidia-driver-550 (recommended) - distro non-free
# driver   : nvidia-driver-535 - distro non-free
# driver   : nvidia-driver-470 - distro non-free
# driver   : xserver-xorg-video-nouveau - distro free
```

### 3.3 Install the NVIDIA Driver (Live Session)

#### Method A: Automatic (recommended driver)

```bash
# Install the recommended driver and all dependencies
sudo ubuntu-drivers autoinstall
```

#### Method B: Specific Version

```bash
# Install a specific driver version (e.g., 550)
sudo apt install -y nvidia-driver-550
```

#### Method C: Using the NVIDIA PPA (newer drivers)

```bash
# Add the graphics drivers PPA
sudo add-apt-repository -y ppa:graphics-drivers/ppa
sudo apt update

# Install recommended driver from PPA
sudo ubuntu-drivers autoinstall

# Or install a specific version
sudo apt install -y nvidia-driver-560
```

### 3.4 Blacklist Nouveau and Load the NVIDIA Driver

```bash
# Blacklist nouveau (prevents it from loading)
sudo bash -c "echo 'blacklist nouveau' > /etc/modprobe.d/blacklist-nvidia.conf"
sudo bash -c "echo 'options nouveau modeset=0' >> /etc/modprobe.d/blacklist-nvidia.conf"

# Unload nouveau (if currently loaded)
sudo rmmod nouveau

# Load the NVIDIA kernel modules
sudo modprobe nvidia
sudo modprobe nvidia_drm
sudo modprobe nvidia_modeset
sudo modprobe nvidia_uvm
```

**If modprobe fails:**

```bash
# Check dmesg for errors
dmesg | grep -i nvidia

# Ensure secure boot is off (NVIDIA signed modules may not load with Secure Boot)
# Check status:
mokutil --sb-state
# If Secure Boot is enabled, you'll need to sign modules or disable it in BIOS
```

### 3.5 Restart the Display Manager to Use NVIDIA

```bash
# In live session, restart GDM to use the new driver
sudo systemctl restart gdm

# Or if using lightdm:
sudo systemctl restart lightdm
```

### 3.6 Verify the Driver is Working

```bash
# Check loaded modules
lsmod | grep nvidia

# Check kernel driver
lspci -k | grep -A 5 "3D controller"

# Check nvidia-smi
nvidia-smi

# Check OpenGL
glxinfo | grep "OpenGL renderer"
glxinfo | grep "OpenGL vendor"

# Run a quick test
glxgears
```

### 3.7 What to Do If Driver Fails to Load in Live Session

| Symptom | Likely Cause | Fix |
|---------|--------------|-----|
| `modprobe: ERROR: could not insert 'nvidia': Key was rejected by service` | Secure Boot | Disable Secure Boot in BIOS, or sign modules |
| `modprobe: ERROR: could not insert 'nvidia': No such device` | GPU not visible to driver | Check `lspci`, may need PCIe reset or ACPI fix |
| `nvidia-smi: No devices were found` | Driver loaded but no GPU detected | Check `dmesg | grep NVRM` for Xid errors |
| GDM fails after `systemctl restart gdm` | Wrong driver version or Xorg config | Fall back to nouveau by reinstalling |
| Black screen after restarting display manager | Driver partially loaded, display connected to iGPU | Switch to TTY with Ctrl+Alt+F2, check logs |

---

## 4. nvidia-smi and nvidia-settings Complete Guide

### 4.1 nvidia-smi — NVIDIA System Management Interface

nvidia-smi is the **primary tool** for monitoring NVIDIA GPU status. It ships with the proprietary driver.

#### Basic Usage

```bash
# Basic summary (one-shot)
nvidia-smi

# Continuous monitoring (updates every 1 second)
nvidia-smi -l 1

# Monitoring with specific refresh interval (e.g., every 5 seconds)
watch -n 1 nvidia-smi
```

#### Example Output

```
Mon Jun 14 14:23:45 2026
+-----------------------------------------------------------------------------------------+
| NVIDIA-SMI 550.120                 Driver Version: 550.120         CUDA Version: 12.4   |
|-----------------------------------------+------------------------+----------------------+
| GPU  Name                 Persistence-M | Bus-Id          Disp.A | Volatile Uncorr. ECC |
| Fan  Temp   Perf          Pwr:Usage/Cap |           Memory-Usage | GPU-Util  Compute M. |
|                                         |                        |               MIG M. |
|=========================================+========================+======================|
|   0  NVIDIA GeForce RTX 4050 ...    Off | 00000000:01:00.0  Off |                  N/A |
| N/A   42C    P8               7W /  45W |      0MiB /  6144MiB |      0%      Default |
|                                         |                        |                  N/A |
+-----------------------------------------+------------------------+----------------------+

+-----------------------------------------------------------------------------------------+
| Processes:                                                                            |
|  GPU   GI   CI        PID   Type   Process name                            GPU Memory |
|        ID   ID                                                             Usage      |
|=========================================================================================|
|  No running processes found                                                             |
+-----------------------------------------------------------------------------------------+
```

#### Understanding the Output

| Field | Meaning | Typical Values |
|-------|---------|----------------|
| **NVIDIA-SMI** | Tool version | 550.120 |
| **Driver Version** | NVIDIA driver version | 550.120 |
| **CUDA Version** | Max CUDA supported | 12.4 |
| **GPU** | GPU index (0-based) | 0 |
| **Name** | GPU model | GeForce RTX 4050 Laptop GPU |
| **Persistence-M** | Persistence mode (keep driver loaded) | On / Off |
| **Bus-Id** | PCI bus address | 00000000:01:00.0 |
| **Disp.A** | Display active (X server bound) | On / Off |
| **Fan** | Fan speed (%) | N/A (laptop), 0–100% (desktop) |
| **Temp** | GPU temperature in Celsius | 30–85°C |
| **Perf** | Performance state (P0=highest, P8=lowest) | P0, P2, P5, P8 |
| **Pwr:Usage/Cap** | Current power draw / Power limit | 7W / 45W |
| **Memory-Usage** | Used / Total VRAM | 0MiB / 6144MiB |
| **GPU-Util** | GPU compute utilization (%) | 0–100% |
| **Compute M.** | Compute mode | Default, Exclusive, Prohibited |

#### Detailed Commands

```bash
# Query one specific GPU
nvidia-smi -i 0

# Show GPU and memory clock speeds
nvidia-smi -q -d CLOCK

# Show temperature information
nvidia-smi -q -d TEMPERATURE

# Show power readings
nvidia-smi -q -d POWER

# Show PCIe information (link speed, width)
nvidia-smi -q -d PCIE

# Show everything
nvidia-smi -q

# Show processes using GPU
nvidia-smi pmon

# Show GPU utilization history
nvidia-smi -q -d UTILIZATION
```

#### Queryable Fields

```bash
# List all queryable fields
nvidia-smi --help-query-gpu
nvidia-smi --help-query-gpu 2>&1 | head -50
```

#### Format Options

```bash
# CSV output (for scripting)
nvidia-smi --query-gpu=index,name,temperature.gpu,utilization.gpu,memory.used,memory.total --format=csv

# CSV with no headers
nvidia-smi --query-gpu=index,name,temperature.gpu --format=csv,noheader

# Human-readable
nvidia-smi --query-gpu=index,name,temperature.gpu --format=csv

# XML output
nvidia-smi -q -x
```

#### Monitoring Scripts

**One-liner with timestamps:**
```bash
while true; do echo "$(date) $(nvidia-smi --query-gpu=temperature.gpu,utilization.gpu,memory.used,power.draw --format=csv,noheader)"; sleep 2; done
```

**Log to file with timestamp:**
```bash
while true; do echo "$(date '+%Y-%m-%d %H:%M:%S'),$(nvidia-smi --query-gpu=temperature.gpu,utilization.gpu,memory.used,power.draw --format=csv,noheader)" >> gpu_log.csv; sleep 5; done
```

**GPU stress monitoring:**
```bash
# Run in one terminal
nvidia-smi -l 1
# Run GPU stress in another terminal
```

#### Persistence Mode

```bash
# Enable persistence mode (keeps driver loaded, faster response)
sudo nvidia-smi -pm 1

# Disable persistence mode
sudo nvidia-smi -pm 0

# Check current state
nvidia-smi -q -d PERSISTENCE
```

#### Power Management

```bash
# Set power limit (in watts)
sudo nvidia-smi -pl 35

# Query power limits
nvidia-smi -q -d POWER

# Overclocking (if supported by driver and card)
sudo nvidia-smi -ac 5001,1590  # memory_clock, graphics_clock (MHz)
```

### 4.2 nvidia-settings — NVIDIA Control Panel (GUI)

nvidia-settings is the **GUI configuration tool** for the NVIDIA driver.

#### Launch

```bash
# Run as normal user (requires X server running)
nvidia-settings

# Or launch with specific display
DISPLAY=:0 nvidia-settings
```

#### Key Tabs and Functionality

| Tab | Purpose |
|-----|---------|
| **X Server Information** | Display configuration, resolution, rotation |
| **X Server XVideo Settings** | Video acceleration settings |
| **X Server Color Correction** | Brightness, contrast, gamma, color temperature |
| **X Server Display Configuration** | Monitor arrangement, resolution, refresh rate |
| **GPU 0 (GeForce RTX 4050)** | GPU info, temperature, clock speeds, BIOS version |
| **PowerMizer** | Performance levels, clock frequencies, thermal limits |
| **Thermal Settings** | Current temperature, threshold for throttling |
| **OpenGL/GLX Information** | OpenGL vendor, version, extensions |
| **Application Profiles** | Per-application GPU profile settings |

#### CLI Usage of nvidia-settings

```bash
# Query current settings (all)
nvidia-settings -q all

# Query specific attribute
nvidia-settings -q [gpu:0]/GPUCoreTemp

# Query thermal thresholds
nvidia-settings -q [gpu:0]/ThermalSettings

# Set display options (must be on X server)
nvidia-settings --assign CurrentMetaMode="HDMI-0: 1920x1080_60 { ForceCompositionPipeline=On }"
```

#### Useful Query Examples

```bash
# GPU temperature
nvidia-settings -q [gpu:0]/GPUCoreTemp -t

# GPU clocks
nvidia-settings -q [gpu:0]/GPUCurrentClockFreqs -t

# Memory clock
nvidia-settings -q [gpu:0]/MemoryTransferRate -t

# Fan speed (if controllable)
nvidia-settings -q [gpu:0]/GPUCurrentFanSpeed -t

# All at once
nvidia-settings -q all | grep -i "temp\|clock\|fan\|power"
```

#### Saving Configuration

```bash
# Save current settings to X config file
sudo nvidia-settings --load-config-only

# Write current settings to a specific file
nvidia-settings --config=~/nvidia-settings.rc
```

---

## 5. Checking if dGPU is Detected

Multiple methods exist to check if the discrete GPU (dGPU) is recognized by the Linux kernel.

### 5.1 lspci (PCI Subsystem Level)

The most basic check — if the GPU isn't here, it's not visible to the system at all.

```bash
# Check for NVIDIA GPU
lspci | grep -i nvidia

# Check for all VGA/3D controllers
lspci | grep -E "VGA|3D"

# Full details
lspci -vvs $(lspci | grep -i nvidia | cut -d' ' -f1)

# Check PCIe link speed and width (important for performance)
lspci -vv | grep -A 5 -B 5 "NVIDIA" | grep -E "LnkSta|LnkCap|LnkSta2"
```

**Interpreting PCIe information:**
```
LnkCap: Port #1, Speed 16GT/s, Width x16, ASPM L0s L1, Exit Latency L0s <1us, L1 <4us
LnkSta: Speed 16GT/s (PCIe 4.0), Width x8 (downgraded from x16)
```

- **LnkCap** = what the GPU supports (link capability).
- **LnkSta** = what is actually negotiated.
- If LnkSta shows lower width than LnkCap, check for physical connection issues, BIOS settings, or power saving.
- **Speed 2.5GT/s** = PCIe 1.0, **5GT/s** = PCIe 2.0, **8GT/s** = PCIe 3.0, **16GT/s** = PCIe 4.0.

### 5.2 lshw (Hardware Lister)

```bash
# Install lshw
sudo apt install -y lshw

# Show all display adapters
sudo lshw -C display

# Verbose GPU info
sudo lshw -numeric -C display
```

**Example output:**
```
  *-display
       description: 3D controller
       product: AD107M [GeForce RTX 4050 Max-Q / Mobile]
       vendor: NVIDIA Corporation
       physical id: 0
       bus info: pci@0000:01:00.0
       logical name: /dev/fb0
       version: a1
       width: 64 bits
       clock: 33MHz
       capabilities: pm msi pciexpress bus_master cap_list rom fb
       configuration: driver=nouveau latency=0
       resources: irq:146 memory:... ioport:...
```

**What to check:**
- `product:` — Should show the exact NVIDIA model.
- `driver=` — Which driver is bound (`nouveau` or `nvidia`).
- If the `-display` section is missing entirely, the GPU is not detected by the kernel.

### 5.3 /sys/bus/pci (Sysfs)

The kernel exposes all PCI devices via sysfs. This is the **most direct low-level check**.

```bash
# List all NVIDIA PCI devices in sysfs
ls /sys/bus/pci/devices/*/ | grep 10de

# Show vendor and device IDs for all PCI devices
cat /sys/bus/pci/devices/*/vendor 2>/dev/null | grep "0x10de"

# Find NVIDIA GPU sysfs path
for dev in /sys/bus/pci/devices/*/; do
    if [ "$(cat $dev/vendor 2>/dev/null)" = "0x10de" ]; then
        echo "NVIDIA GPU found at: $dev"
        echo "  Device ID: $(cat $dev/device)"
        echo "  Subsystem: $(cat $dev/subsystem_vendor):$(cat $dev/subsystem_device)"
        echo "  Driver: $(readlink $dev/driver 2>/dev/null || echo 'none')"
        echo "  Power control: $(cat $dev/power/control 2>/dev/null)"
        echo "  Enable: $(cat $dev/enable 2>/dev/null)"
    fi
done
```

**Key sysfs files for GPU status:**

| File | Meaning |
|------|---------|
| `vendor` | PCI vendor ID (0x10de = NVIDIA) |
| `device` | PCI device ID (e.g., 0x28e0 for RTX 4050) |
| `subsystem_vendor` | Laptop OEM vendor ID |
| `subsystem_device` | OEM-specific device ID |
| `driver` | Symlink to bound driver (nouveau, nvidia, or none) |
| `power/control` | Power management: `on` or `auto` |
| `enable` | Device enable state: `1` = enabled |
| `numa_node` | NUMA node (-1 if none) |
| `irq` | Assigned IRQ number |
| `config` | Raw PCI config space (binary) |

**Quick sysfs check script:**

```bash
#!/bin/bash
echo "=== NVIDIA GPU Detection via sysfs ==="
for dev in /sys/bus/pci/devices/*/; do
    ven=$(cat $dev/vendor 2>/dev/null)
    if [ "$ven" = "0x10de" ]; then
        cls=$(cat $dev/class 2>/dev/null)
        echo "Found: $dev"
        echo "  Class: $cls"
        echo "  Driver: $(readlink $dev/driver 2>/dev/null | sed 's/.*\///' || echo 'unbound')"
        echo "  Power: $(cat $dev/power/control 2>/dev/null)"
        echo "  D3cold: $(cat $dev/d3cold_allowed 2>/dev/null)"
    fi
done
```

### 5.4 Checking dGPU Power State

```bash
# Check if dGPU is powered off (common on Optimus laptops)
cat /sys/bus/pci/devices/0000:01:00.0/power/control
# "auto" = can be powered off, "on" = forced on

# Check runtime PM status
cat /sys/bus/pci/devices/0000:01:00.0/power/runtime_status
# "active" = powered on, "suspended" = powered off

# Check runtime PM usage count
cat /sys/bus/pci/devices/0000:01:00.0/power/runtime_usage
```

### 5.5 Detection Checklist

| Check | Command | Expected Result |
|-------|---------|-----------------|
| PCI listing | `lspci \| grep NVIDIA` | GPU string appears |
| Kernel driver | `lspci -k \| grep -A 3 "3D"` | `Kernel driver in use: nouveau` or `nvidia` |
| Hardware info | `sudo lshw -C display` | Display section with product name |
| Sysfs vendor | `cat /sys/bus/pci/devices/*/vendor` | Contains `0x10de` |
| Sysfs driver | `readlink /sys/bus/pci/devices/*/driver` | Points to nouveau or nvidia |
| Power state | `cat /sys/bus/pci/devices/*/power/control` | `on` or `auto` |
| Power runtime | `cat /sys/bus/pci/devices/*/power/runtime_status` | `active` or `suspended` |

---

## 6. PRIME/Optimus Configuration

### 6.1 How PRIME / Optimus Works

NVIDIA Optimus (now called **PRIME** in the Linux world) is a technology that allows laptops with two GPUs — an integrated GPU (iGPU, typically Intel or AMD) and a discrete GPU (dGPU, NVIDIA) — to share the display.

**Architecture:**

```
                    +-------------------+
                    |   Display Panel   |
                    +--------+----------+
                             |
                    +--------+----------+
                    |   iGPU (Intel/AMD) |
                    |  (drives display)  |
                    +--------+----------+
                             |
                    +--------+----------+
                    | dGPU (NVIDIA RTX) |
                    |  (renders frames) |
                    +-------------------+
```

**How rendering works:**

| Mode | iGPU Role | dGPU Role | Display Output |
|------|-----------|-----------|----------------|
| **iGPU only** | Renders everything | Powered off | Direct |
| **PRIME Render Offload** | Composite display | Renders demanding apps | dGPU renders → copies to iGPU framebuffer |
| **Sync (Obsolete)** | Composite display | Renders all | dGPU renders → copy to iGPU |
| **Native (MSHybrid)** | Varies | Varies | Direct from dGPU on some laptops |

### 6.2 PRIME Render Offload (Modern Standard)

Introduced with NVIDIA driver 435.17+, PRIME Render Offload is the **current recommended method** for Optimus laptops.

**How it works:**
- X server or Wayland compositor runs on the iGPU.
- Applications can be explicitly launched to render on the dGPU.
- Rendered frames are copied from dGPU → iGPU → display via DMA-BUF.
- Power saving: dGPU can be powered off when not in use.

#### Command to Run on dGPU:

```bash
# Run a single application on the NVIDIA dGPU
__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia glxgears

# Run OpenGL app
__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia glmark2

# Run Vulkan app
__NV_PRIME_RENDER_OFFLOAD=1 vkcube

# Run any application
__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia <application>
```

#### Verify PRIME Render Offload Works:

```bash
# With the offload variables
__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia glxinfo | grep "OpenGL renderer"
# Should show: NVIDIA GeForce RTX 4050 Laptop GPU

# Without offload
glxinfo | grep "OpenGL renderer"
# Should show: Intel or AMD iGPU
```

#### Persistent Configuration (per application):

**Method 1: Environment variables in launcher script**
```bash
#!/bin/bash
export __NV_PRIME_RENDER_OFFLOAD=1
export __GLX_VENDOR_LIBRARY_NAME=nvidia
exec "$@"
```

**Method 2: .desktop file modification**
```ini
[Desktop Entry]
Exec=env __NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia steam
```

**Method 3: System-wide (NOT recommended)**
```bash
# Set in /etc/environment or ~/.profile
export __NV_PRIME_RENDER_OFFLOAD=1
export __GLX_VENDOR_LIBRARY_NAME=nvidia
```

### 6.3 prime-select (Ubuntu/Debian Specific)

The `prime-select` tool (from the `nvidia-prime` package) switches the **default GPU** system-wide.

```bash
# Install
sudo apt install -y nvidia-prime

# Check current setting
prime-select query

# Switch to NVIDIA (dGPU always on, all rendering on dGPU)
sudo prime-select nvidia

# Switch to Intel (iGPU always on, dGPU powered off)
sudo prime-select intel

# Switch to on-demand (iGPU as default, PRIME offload available)
sudo prime-select on-demand

# Apply changes (requires logout/login)
prime-select query
```

**How each mode behaves:**

| Mode | Default Renderer | dGPU State | NVIDIA Driver | Power Use |
|------|------------------|------------|---------------|-----------|
| `nvidia` | dGPU | Always on | Fully loaded | High (battery drain) |
| `intel` | iGPU | Powered off | Unloaded | Minimal |
| `on-demand` | iGPU | Powered off until used | Loaded, idle | Low (dGPU spins up on demand) |

**Checking current mode:**
```bash
# The symlink /etc/alternatives/glx points to the active GL implementation
ls -la /etc/alternatives/glx
ls -la /etc/alternatives/nvidia__glx_server

# Example when using nvidia mode:
# /etc/alternatives/glx -> /usr/lib/nvidia-550/ld.so.conf
```

#### Debugging prime-select:

```bash
# Reconfigure prime
sudo dpkg-reconfigure nvidia-prime

# If prime-select is broken, manually set:
sudo update-alternatives --config glx
```

### 6.4 Checking Which GPU Is Active

```bash
# Check which GPU is driving the display
glxinfo | grep "OpenGL renderer"

# Check PRIME offload capability
xrandr --listproviders

# For Wayland
echo $WAYLAND_DISPLAY

# Check DRI devices
ls -la /dev/dri/
# card0 = usually iGPU, card1 = usually dGPU
```

### 6.5 Power Management for Optimus

NVIDIA driver 495+ includes **Dynamic Power Management** for RTX 30/40 series:

```bash
# Check if DPM is enabled
cat /sys/bus/pci/devices/0000:01:00.0/power/control
# Should be "auto" for power saving

# Check dGPU runtime status
cat /sys/bus/pci/devices/0000:01:00.0/power/runtime_status

# Enable runtime PM for dGPU (if not already)
sudo bash -c 'echo auto > /sys/bus/pci/devices/0000:01:00.0/power/control'
```

---

## 7. Running FurMark / GpuTest / glxgears / glmark2 on Linux

### 7.1 glxgears (Quick Sanity Check)

Already covered in Section 2.5. Use for quick verification only.

```bash
# Default
glxgears

# With PRIME offload
__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia glxgears

# FPS output is printed to terminal every 5 seconds
```

### 7.2 glmark2 (OpenGL 2.0/3.0/4.0 Benchmark)

A more comprehensive OpenGL benchmark that tests various rendering scenarios.

```bash
# Install
sudo apt install -y glmark2

# Run with default settings
glmark2

# Run with specific resolution
glmark2 --size 1920x1080

# Run with PRIME offload (NVIDIA)
__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia glmark2 --size 1920x1080

# Short run (fewer tests)
glmark2 --run-forever  # runs until Ctrl+C

# Output to file
glmark2 > glmark2_results.txt 2>&1

# Annotated output with details
glmark2 --show-all
```

**Test scenarios in glmark2:**
- Build: Use fixed-function pipeline
- Texture: Texture loading and rendering
- Lighting: Various lighting models
- Bump: Bump mapping
- Effect2D: 2D image effects
- Polygon: Polygon-heavy rendering
- Conditionals: Shader conditionals
- Function: Function calls in shaders
- Loop: Loop unrolling

**Expected scores (RTX 4050 laptop, 1920x1080):**
- Nouveau: ~500–1200
- NVIDIA proprietary: ~4000–8000

### 7.3 GpuTest (Cross-Platform GPU Benchmark)

GpuTest offers FurMark-like stress testing and multiple 3D tests.

```bash
# Download from the website
wget https://www.geeks3d.com/gputest/old/gputest.zip

# Or use command-line
# Note: GpuTest is unmaintained but still works on Linux
wget -O gputest.zip https://www.geeks3d.com/files/gputest/GpuTest_Linux_x64_0.7.0.zip

# Extract
unzip gputest.zip -d gputest
cd gputest

# Run FurMark-like test (fullscreen 1920x1080, no GUI)
./GpuTest /test=fur /width=1920 /height=1080 /screen_mode=0

# Run various tests
./GpuTest /test=fur         # FurMark-like
./GpuTest /test=gl_story    # OpenGL story scene
./GpuTest /test=tess_x8     # Tessellation (x8)
./GpuTest /test=triangle    # Simple triangle test
./GpuTest /test=pix_storm   # Pixel fill rate test

# With PRIME offload
__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia ./GpuTest /test=fur /width=1920 /height=1080 /screen_mode=0

# Run for a specific duration (seconds)
./GpuTest /test=fur /benchmark_duration=60000  # 60 seconds
```

**Test list in GpuTest:**
| Test ID | Description | What It Tests |
|---------|-------------|---------------|
| `fur` | FurMark-like rendering (furry torus) | GPU stability, thermals |
| `gl_story` | 3D animated scene | General 3D rendering |
| `tess_x8` | Tessellation benchmark | Geometry shaders |
| `tess_x16` | Heavy tessellation | Extreme geometry |
| `triangle` | Simple triangle | Raw fill rate |
| `pix_storm` | Pixel shader storm | Pixel shader throughput |

### 7.4 FurMark on Linux (via Weston or Virtual Display)

The official FurMark binary is Windows-only, but you can run it via Wine or use alternatives:

#### Method 1: GpuTest (FurMark-like)

GpuTest includes a FurMark-like test (the furry torus) — see Section 7.3.

#### Method 2: gpu-burn (Compute Stress)

```bash
# Install
sudo apt install -y git build-essential
git clone https://github.com/wilicc/gpu-burn
cd gpu-burn
make

# Run
./gpu_burn 60  # stress for 60 seconds
```

gpu-burn stresses the GPU using CUDA compute, which generates significant heat and power draw — excellent for thermal and stability testing.

#### Method 3: Unigine Benchmarks (Heaven / Valley / Superposition)

```bash
# Download Unigine Heaven (Linux version)
wget https://assets.unigine.com/d/Unigine_Heaven-4.0.run
chmod +x Unigine_Heaven-4.0.run

# Run installer
./Unigine_Heaven-4.0.run

# Run benchmark (replace with actual install path)
~/Unigine_Heaven/heaven

# With PRIME offload
__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia ~/Unigine_Heaven/heaven

# Command-line mode (no GUI)
cd ~/Unigine_Heaven
./heaven -engine_config heaven.cfg -video_app opengl -sound_app null -system_script heaven/unigine.cpp -video_width 1920 -video_height 1080 -video_fullscreen 1
```

### 7.5 Creating a Persistent GPU Stress Test

```bash
#!/bin/bash
# gpu_stress_test.sh — Run comprehensive GPU stress test

echo "=== GPU Stress Test ==="
date

# 1. glmark2
echo "--- glmark2 ---"
__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia glmark2 --size 1920x1080 2>&1 | tee glmark2_result.txt

# 2. gpu-burn (60 seconds)
echo "--- gpu-burn (60s) ---"
./gpu_burn/gpu_burn 60 2>&1 | tee gpuburn_result.txt

# 3. Monitor during stress
echo "--- Monitoring ---"
nvidia-smi -l 1 &
NVIDIA_PID=$!
sleep 60
kill $NVIDIA_PID

echo "=== Test Complete ==="
date
```

### 7.6 Scoring and Interpretations

| Benchmark | Tool | RTX 4050 (NVIDIA) | RTX 4050 (Nouveau) | iGPU (typical) |
|-----------|------|-------------------|--------------------|----------------|
| glmark2 | glmark2 | 4000–8000 | 500–1200 | 200–800 |
| glxgears | glxgears | 5000–30000+ | 300–3000 | 300–2000 |
| FurMark | GpuTest/fur | 30–120 FPS | N/A | N/A |
| gpu-burn | gpu_burn | 100–250 GFLOPS | N/A | N/A |
| Heaven 4.0 | Unigine Heaven | 60–180 FPS | 10–40 FPS | N/A |

---

## 8. Benchmarking GPU on Linux

### 8.1 Phoronix Test Suite (PTS)

The **Phoronix Test Suite** is the industry standard for Linux benchmarking. It includes dozens of GPU tests.

```bash
# Install
sudo apt install -y phoronix-test-suite

# Or download latest
wget https://phoronix-test-suite.com/releases/phoronix-test-suite-10.8.4.tar.gz
tar xzf phoronix-test-suite-10.8.4.tar.gz
cd phoronix-test-suite
sudo ./install.sh

# List available GPU tests
phoronix-test-suite list-tests | grep -i "gpu\|nvidia\|opengl\|vulkan"

# Install and run individual GPU tests
phoronix-test-suite benchmark unigine-heaven
phoronix-test-suite benchmark unigine-valley
phoronix-test-suite benchmark unigine-superposition

# Install and run
sudo phoronix-test-suite install gputest
sudo phoronix-test-suite run gputest
```

**Useful PTS GPU tests:**

| Test Name | Description |
|-----------|-------------|
| `unigine-heaven` | Unigine Heaven (DX11/OpenGL 4.0) |
| `unigine-valley` | Unigine Valley (landscape benchmark) |
| `unigine-superposition` | Unigine Superposition (latest) |
| `gputest` | GpuTest suite |
| `glmark2` | glmark2 OpenGL benchmark |
| `parboil` | CUDA/HPC benchmark |
| `lulesh` | Livermore Unstructured Lagrangian Explicit Shock Hydro |

**Running a full GPU benchmark suite:**

```bash
# Install multiple GPU tests
phoronix-test-suite install unigine-heaven unigine-valley glmark2

# Run all installed
phoronix-test-suite batch-benchmark unigine-heaven unigine-valley glmark2

# Upload results to openbenchmarking.org (comparison with others)
phoronix-test-suite upload-result <result-id>
```

### 8.2 gpu-burn (CUDA Compute Stress)

gpu-burn stresses the GPU using CUDA kernels, producing maximum heat and power draw. Ideal for:
- Thermal testing
- Power delivery testing
- Stability validation
- VRAM testing

```bash
# Build and install
git clone https://github.com/wilicc/gpu-burn
cd gpu-burn
make

# Basic usage — burn for N seconds
./gpu_burn 120   # burn for 120 seconds

# Watch temperatures during burn
nvidia-smi -l 1  # in another terminal

# Check for errors (gpu-burn reports any GPU errors on exit)
./gpu_burn 300
# If no errors reported, the GPU is stable under compute load.

# Multi-GPU burn
./gpu_burn -d 0 120  # burn only GPU 0 for 120s
```

**Expected output:**
```
GPU 0: GeForce RTX 4050 Laptop GPU (util: 99%, temp: 72C, power: 45W)
Burning for 120 seconds...
Test complete, no errors.
```

### 8.3 CUDA Sample Benchmarks

If CUDA toolkit is installed:

```bash
# Install CUDA toolkit (if not present)
sudo apt install -y nvidia-cuda-toolkit

# Find and run CUDA samples
cd /usr/local/cuda/samples
make -j$(nproc)

# Bandwidth test
./bin/x86_64/linux/release/bandwidthTest

# Device query
./bin/x86_64/linux/release/deviceQuery

# CUDA benchmark
./bin/x86_64/linux/release/nbody -benchmark -numbodies=256000
```

### 8.4 Vulkan Benchmarks

```bash
# Install Vulkan tools
sudo apt install -y vulkan-tools mesa-vulkan-drivers

# Check Vulkan support
vulkaninfo

# Run vkcube
vkcube
vkcube --vulkan 1.1  # specify Vulkan version

# With PRIME offload
__NV_PRIME_RENDER_OFFLOAD=1 vkcube

# Vulkan benchmark
# Install vkmark
sudo apt install -y vkmark

# Run
__NV_PRIME_RENDER_OFFLOAD=1 vkmark

# Or SAS (Sascha Willems Vulkan examples) — comprehensive
git clone https://github.com/SaschaWillems/Vulkan
cd Vulkan
mkdir build && cd build
cmake ..
make -j$(nproc)

# Run benchmarks
./bin/x86_64/vkexample tri
./bin/x86_64/vkexample shadowmapping
```

### 8.5 Comprehensive Benchmarking Script

```bash
#!/bin/bash
# full_gpu_benchmark.sh — Comprehensive GPU Benchmark Suite

DATE=$(date +%Y%m%d_%H%M%S)
OUTDIR="gpu_benchmark_$DATE"
mkdir -p "$OUTDIR"

echo "=== GPU Benchmark Suite ===" | tee "$OUTDIR/summary.txt"
date | tee -a "$OUTDIR/summary.txt"

# System info
echo "--- System Info ---" | tee -a "$OUTDIR/summary.txt"
lspci | grep -E "VGA|3D" | tee -a "$OUTDIR/summary.txt"
nvidia-smi --query-gpu=name,driver_version,memory.total --format=csv,noheader 2>/dev/null | tee -a "$OUTDIR/summary.txt"

# 1. glxgears (quick)
echo "--- glxgears ---" | tee -a "$OUTDIR/summary.txt"
__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia timeout 30 glxgears 2>&1 | tee "$OUTDIR/glxgears.txt"

# 2. glmark2
echo "--- glmark2 ---" | tee -a "$OUTDIR/summary.txt"
__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia glmark2 --size 1920x1080 2>&1 | tee "$OUTDIR/glmark2.txt"

# 3. nbody CUDA benchmark
if command -v nbody &> /dev/null; then
    echo "--- CUDA nbody ---" | tee -a "$OUTDIR/summary.txt"
    nbody -benchmark -numbodies=256000 2>&1 | tee "$OUTDIR/nbody.txt"
fi

# 4. gpu-burn (short)
if [ -f ./gpu-burn/gpu_burn ]; then
    echo "--- gpu-burn (30s) ---" | tee -a "$OUTDIR/summary.txt"
    ./gpu-burn/gpu_burn 30 2>&1 | tee "$OUTDIR/gpuburn.txt"
fi

# 5. Temperature log during idle
echo "--- Temperature (idle) ---" | tee -a "$OUTDIR/summary.txt"
nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader | tee -a "$OUTDIR/summary.txt"

echo "=== Benchmark Complete ===" | tee -a "$OUTDIR/summary.txt"
date | tee -a "$OUTDIR/summary.txt"
```

---

## 9. Checking GPU Temperatures

### 9.1 nvidia-smi (NVIDIA Driver)

The most direct and reliable method. Works with proprietary driver only.

```bash
# Quick temperature check
nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader

# Full detail including temp threshold
nvidia-smi -q -d TEMPERATURE
```

**Example output:**
```
==============NVSMI LOG==============
Timestamp                                 : Mon Jun 14 14:23:45 2026
Driver Version                            : 550.120
CUDA Version                              : 12.4

Attached GPUs                             : 1
GPU 00000000:01:00.0
    Temperature
        GPU Current Temp                  : 42 C
        GPU T.Limit Temp                  : 87 C
        GPU Shutdown Temp                 : 95 C
        GPU Slowdown Temp                 : 91 C
        GPU Max Operating Temp            : 87 C
        GPU Target Temperature            : 83 C
    Memory Temperature
        Memory Current Temp               : N/A
```

**Temperature thresholds explained:**
| Threshold | Meaning |
|-----------|---------|
| GPU Current Temp | Current temperature reading |
| GPU T.Limit Temp | Thermal limit (throttling starts here) |
| GPU Shutdown Temp | Hardware shutdown occurs if exceeded |
| GPU Slowdown Temp | Clock speeds reduced at this temp |
| GPU Max Operating Temp | Maximum safe sustained temp |
| GPU Target Temperature | Driver attempts to stay below this |

### 9.2 lm-sensors (System-wide Temperature Monitoring)

```bash
# Install
sudo apt install -y lm-sensors

# Detect sensors
sudo sensors-detect

# View all sensor readings
sensors

# View only GPU temp (if available via ACPI/APCI)
sensors | grep -i "gpu\|edge\|junction"
```

**Example output:**
```
nvidia-isa-0000
Adapter: ISA adapter
GPU core:     +42.0°C  (crit = +95.0°C)

acpitz-acpi-0
Adapter: ACPI interface
temp1:        +42.0°C  (crit = +103.0°C)

coretemp-isa-0000
Adapter: ISA adapter
Package id 0:  +51.0°C  (high = +80.0°C, crit = +100.0°C)
```

**Note:** lm-sensors reads NVIDIA GPU temperature via the nvidia kernel module. If `sensors` doesn't show the GPU, ensure the NVIDIA driver is loaded or try `sudo modprobe nvidia`.

### 9.3 nvtop (NVIDIA TOP — Like htop for GPUs)

```bash
# Install nvtop
sudo apt install -y nvtop

# Run
nvtop

# Run with specific metrics
nvtop -C  # Color mode
```

**nvtop features:**
- Real-time GPU utilization graph
- Memory usage
- Temperature per GPU
- Process list with GPU usage
- Power draw
- Fan speed (if supported)
- Performance state

**Keyboard shortcuts:**
| Key | Action |
|-----|--------|
| Up/Down | Scroll processes |
| F2 | Setup / configure |
| F5 | Refresh interval |
| q | Quit |
| h | Help |

### 9.4 gpustat (Python-based GPU Monitor)

```bash
# Install via pip
pip install gpustat

# Quick view
gpustat

# Watch mode (updates every 1 second)
watch -n 1 gpustat

# Show all GPUs with more details
gpustat --no-header -cp

# Colored output
gpustat --color
```

**Example output:**
```
RTX4050           |  42°C,   0% |   0MB/6144MB |
```

### 9.5 psensor (GUI Temperature Monitor)

```bash
# Install
sudo apt install -y psensor

# Run
psensor
```

Shows system temperatures in a systray applet with alerts and graphs.

### 9.6 Manual Temperature Logging Script

```bash
#!/bin/bash
# log_gpu_temp.sh — Log GPU temperature over time

DURATION=${1:-300}  # Default 5 minutes
INTERVAL=${2:-5}     # Every 5 seconds
LOGFILE="gpu_temp_$(date +%Y%m%d_%H%M%S).csv"

echo "timestamp,temp_c,power_w,gpu_util_pct,mem_util_pct" > "$LOGFILE"
echo "Logging GPU temperature for ${DURATION}s every ${INTERVAL}s to $LOGFILE"

END=$((SECONDS + DURATION))
while [ $SECONDS -lt $END ]; do
    TS=$(date +%Y-%m-%dT%H:%M:%S)
    DATA=$(nvidia-smi --query-gpu=temperature.gpu,power.draw,utilization.gpu,utilization.memory --format=csv,noheader,nounits 2>/dev/null)
    echo "$TS,$DATA" >> "$LOGFILE"
    sleep "$INTERVAL"
done

echo "Done. Log saved to $LOGFILE"

# Quick analysis
echo "--- Summary ---"
awk -F ',' 'NR>1 {sum+=$2; count++} END {print "Avg temp: " sum/count "°C"}' "$LOGFILE"
awk -F ',' 'NR>1 {if(NR==2||$2>max){max=$2}} END {print "Max temp: " max "°C"}' "$LOGFILE"
awk -F ',' 'NR>1 {if(NR==2||$2<min){min=$2}} END {print "Min temp: " min "°C"}' "$LOGFILE"
```

### 9.7 Safe Temperature Ranges

| Temperature Range | Status | Notes |
|-------------------|--------|-------|
| **30–45°C** | Idle | Normal for desktop/light use |
| **45–65°C** | Light load | Web browsing, video playback |
| **65–75°C** | Medium load | Gaming, rendering moderate scenes |
| **75–85°C** | Heavy load | Demanding games, GPU compute |
| **85–90°C** | High (throttling) | GPU may start throttling clocks |
| **90–95°C** | Critical (heavy throttling) | Significant performance loss |
| **95–100°C** | Shutdown imminent | Hardware protection will trigger |
| **> 100°C** | Damage risk | Permanent damage possible |

**Laptop-specific notes:**
- RTX 4050 laptop: Typical max temp is **87°C** (T.Limit).
- Sustained 85°C+ is normal for thin gaming laptops under load.
- If the GPU hits T.Limit (87°C) and stays there while clocks drop **more than 15%**, you may have a **thermal issue** (dust, dried paste, poor chassis design).
- If the GPU hits Shutdown Temp (95°C), there is a serious cooling problem.

### 9.8 Temperature Monitoring Tools Comparison

| Tool | Real-time | Logging | GUI | Requires NVIDIA Driver | GPU Detail Level |
|------|-----------|---------|-----|----------------------|-----------------|
| `nvidia-smi` | Yes (with `-l`) | Manual | No | Yes | High |
| `nvidia-settings` | Yes | No | Yes | Yes | Medium |
| `nvtop` | Yes | No | TUI | Yes | Very high |
| `gpustat` | Yes (with watch) | No | No | Yes | Medium |
| `sensors` | Yes | No | No | Yes (for GPU) | Low (just temp) |
| `psensor` | Yes | Yes | Yes | Yes (via sensors) | Medium |
| Custom script | Yes | Yes | No | Yes | Full control |

---

## 10. Interpreting Kernel Messages (dmesg for NVIDIA)

### 10.1 Viewing NVIDIA-Related Kernel Messages

```bash
# All NVIDIA-related messages
dmesg | grep -i nvidia

# All kernel messages since boot, filtered
sudo dmesg --level=err,warn | grep -i nvidia

# Follow new messages in real-time
sudo dmesg -w | grep -i nvidia

# Show only NVRM (NVIDIA hardware driver) messages
dmesg | grep -i nvrm

# Show messages with timestamps
dmesg -T | grep -i nvidia

# Check for PCIe errors related to GPU
dmesg | grep -E "PCIe|pcie" | grep -i "error|fail|timeout"

# ACPI errors related to GPU
dmesg | grep -i acpi | grep -i nvidia
```

### 10.2 Common NVIDIA Error Patterns

| Error Message | Meaning | Severity | Fix |
|---------------|---------|----------|-----|
| `NVRM: failed to initialize` | Driver couldn't init GPU | **High** | Check PCIe connection, BIOS settings |
| `NVRM: No NVIDIA GPU found` | Driver loaded but no GPU | **High** | GPU not visible, check lspci |
| `NVRM: RmInitAdapter failed` | GPU initialization failure | **High** | Hardware issue or power problem |
| `NVRM: GPU at 0000:01:00.0 has fallen off the bus` | GPU disconnected from PCIe | **Critical** | TLP power saving, PCIe hotplug, hardware failure |
| `NVRM: Failed to register GPU` | Driver-GPU registration failed | **High** | Try reloading driver, check power |
| `ACPI: \_SB_.PCI0.GPP0.PEGP: power state transition failed` | ACPI power management error | **Medium** | ACPI DSDT bug, kernel parameter workaround |
| `pcieport 0000:00:01.0: PCIe Bus Error: severity=Uncorrected` | PCIe bus error | **High** | Unstable PCIe link, power, or hardware |
| `NVRM: Xid (PCI:0000:01:00.0): 13, ...` | Xid error (see table below) | **Varies** | Depends on Xid code |
| `nouveau: DRM: failed to create display` | Nouveau display init failure | **Medium** | Try proprietary driver |
| `nouveau: fifo: SCHED_ERROR 0a` | Nouveau scheduler error | **Medium** | Often benign with nouveau on modern cards |
| `nvidia-modeset: WARNING: GPU has fallen off the bus` | GPU disconnected | **Critical** | Hardware fault |
| `nvidia 0000:01:00.0: Refused to change power state` | Power management conflict | **Medium** | Try `pcie_aspm=off` kernel parameter |
| `nvidia 0000:01:00.0: can't change power state from D3cold to D0` | GPU can't wake from deep sleep | **High** | ACPI/D-state issue, may need hardware workaround |

### 10.3 Xid Error Codes (NVIDIA-Specific GPU Errors)

Xid errors are **NVIDIA's internal error reporting mechanism**. They indicate problems detected by the GPU hardware or driver.

```bash
# View Xid errors
dmesg -T | grep "Xid"
```

#### Xid Error Code Reference Table

| Xid Code | Meaning | Likely Cause | Action |
|----------|---------|--------------|--------|
| **1** | Graphics exception | Shader error, often transient | Check if repeatable; if so, GPU may be unstable |
| **6** | NVSOS error | OS/driver communication | Reinstall driver |
| **7** | NVOS error | Memory or execution error | Check for overheating, underpowered PSU |
| **8** | GPU stopped processing | Hang/crash | Usually transient; if frequent, check driver |
| **9** | ECC error (correctable) | VRAM error (correctable) | Log and monitor; can indicate failing VRAM |
| **12** | Display engine error | Display output issue | Check cables, monitor, display driver |
| **13** | Graphics memory error | **GPU memory failure** | **HIGH CONCERN** — indicates defective VRAM |
| **14** | ECC error (uncorrectable) | **VRAM data corruption** | **HIGH CONCERN** — GPU may have hardware fault |
| **15** | DMA error | Memory transfer failure | Try different PCIe slot, check PSU |
| **29** | GPU has fallen off the bus | PCIe link lost | **HIGH CONCERN** — hardware failure, thermal or power |
| **31** | GPU memory page fault | Invalid memory access | Application bug or corrupted driver |
| **32** | Invalid address | Bad pointer in driver | Update driver |
| **43** | GPU stopped processing (recovery failed) | GPU hang, couldn't recover | **HIGH CONCERN** — likely hardware defect |
| **44** | GPU internal error | Various hardware issues | **HIGH CONCERN** — likely hardware failure |
| **45** | GPU semaphore timeout | GPU not responding | Try driver reinstall, check temperatures |
| **48** | Double bit ECC error | VRAM double-bit error | **CRITICAL** — replace card |
| **56** | GSP error | GPU System Processor error | Update firmware/driver or hardware issue |
| **61** | Engines timeout | GPU compute engine stalled | Application crash or thermal issue |
| **62** | Timeout on internal sync | GPU hang | Often transient; frequent = hardware issue |
| **64** | GPU DMA timeout | Memory controller issue | Check for overheating or underpowered PSU |
| **79** | GPU bridge error | NVLink/PCIe bridge issue | Multi-GPU setup only |

#### Interpretations

- **Single, non-repeating Xid 13 / 48 / 14:** Strong indicator of **defective VRAM**. Run VRAM tests (e.g., `memtest86+` or `nvidia-smi` memory tests).
- **Xid 29 / 43 / 44:** Almost always **hardware failure**. The GPU physically disconnects or stops responding.
- **Occasional Xid 1 / 6 / 7 / 8:** May be transient or driver-related. Reinstall driver, check temps, and retest.
- **Xid 31 / 32:** Usually **application or driver bugs**, not hardware.
- **Any Xid that repeats consistently under the same workload:** Likely **hardware defect**.

### 10.4 Checking for GPU Hangs

```bash
# Check if watchdog reports GPU hangs
dmesg | grep -i "hung\|timeout\|lockup"

# Check for fence timeout (Wayland hangs)
dmesg | grep "fence.*timeout"

# Check for drm timeout
dmesg | grep "drm.*timeout"
```

### 10.5 Clearing dmesg

```bash
# Clear kernel ring buffer (for fresh test)
sudo dmesg -c

# Now run your GPU test, then check only new messages
dmesg | grep -i nvidia
```

### 10.6 Setting Up Kernel Message Monitoring While Testing

```bash
# Terminal 1: Run monitoring
sudo dmesg -w | grep -E "nvidia|NVRM|Xid|pcie.*error|nouveau" | tee nvidia_kernel_log.txt

# Terminal 2: Run GPU test
__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia glmark2
```

---

## 11. Difference Between Nouveau and Proprietary NVIDIA Drivers

### 11.1 Comparison Table

| Feature | Nouveau (Open Source) | NVIDIA Proprietary (nvidia-driver-*) |
|---------|----------------------|--------------------------------------|
| **Developer** | Community (reverse-engineered) | NVIDIA Corporation |
| **License** | MIT / GPL | Proprietary |
| **RTX 4050 support** | Limited (basic 2D, low perf 3D) | Full support |
| **OpenGL version** | Up to 4.6 (Mesa) | Full 4.6 |
| **Vulkan support** | Limited (experimental) | Full (Vulkan 1.3+) |
| **CUDA** | ❌ Not supported | ✅ Full support |
| **OptiX** | ❌ | ✅ |
| **RTX (Ray Tracing)** | ❌ Not supported | ✅ Full RTX support |
| **DLSS / Frame Gen** | ❌ | ✅ |
| **NVENC/NVDEC** | ❌ Not available | ✅ Full encode/decode |
| **nvidia-smi** | ❌ | ✅ |
| **nvidia-settings** | ❌ | ✅ |
| **DisplayPort/HDMI** | ✅ Limited (no DSC) | ✅ Full (DSC, VRR, HDR) |
| **Dynamic Boost** | ❌ | ✅ (laptop power optimization) |
| **Advanced Power Mgmt** | ❌ (minimal) | ✅ (full P-States, DPM) |
| **Resizable BAR** | ❌ | ✅ |
| **G-Sync** | ❌ | ✅ |
| **PRIME Render Offload** | ❌ | ✅ |
| **Wayland support** | ✅ Good (via Mesa) | ⚠️ Improving (550+) |
| **Multiple monitor** | ✅ Basic | ✅ Full |
| **Power efficiency** | Poor (no dynamic clocking) | Good (full P-state control) |
| **3D Performance** | ~10–20% of proprietary | 100% baseline |
| **Video playback** | ✅ Decent (with firmware) | ✅ Full HW acceleration |
| **Secure Boot** | ✅ Works out of box | ⚠️ Needs module signing |
| **Kernel integration** | ✅ In-kernel | ❌ DKMS / out-of-tree |
| **Installation** | ✅ Built into kernel | ⚠️ Manual install needed |
| **Update frequency** | ✅ With kernel updates | ⚠️ Vendor release schedule |

### 11.2 Which Driver Is Currently Loaded?

```bash
# Method 1: lspci
lspci -k | grep -A 3 "3D controller"

# Method 2: lsmod
lsmod | grep -E "^nvidia|^nouveau"

# Method 3: glxinfo
glxinfo | grep "OpenGL vendor"

# Method 4: nvidia-smi
nvidia-smi 2>/dev/null && echo "Proprietary driver" || echo "nvidia-smi not available"
```

### 11.3 When to Use Which

**Use Nouveau when:**
- You just want to see if the GPU is detected (basic test).
- You need open-source software for compliance or debugging.
- You're testing in a live session without installing proprietary drivers.
- You're on a system where proprietary drivers can't be installed (Secure Boot without signing).

**Use NVIDIA Proprietary when:**
- You need full GPU performance.
- You need CUDA, NVENC, OptiX, or RTX features.
- You're gaming or doing 3D rendering.
- You need accurate temperature monitoring.
- You're doing any serious GPU workload.
- You need proper power management on a laptop.

### 11.4 Performance Comparison (RTX 4050 Estimates)

| Benchmark | Nouveau | NVIDIA Proprietary | Ratio |
|-----------|---------|-------------------|-------|
| glmark2 | ~800 | ~6000 | 1:7.5 |
| Unigine Heaven 4.0 | ~25 FPS | ~120 FPS | 1:4.8 |
| glxgears | ~1500 FPS | ~25000 FPS | 1:16.7 |
| CUDA compute | N/A | Full | N/A |
| Ray tracing | N/A | Full | N/A |
| Power efficiency | Poor | Good | N/A |

---

## 12. What It Means If GPU Works on Linux but Not Windows

This is a surprisingly common scenario. Here's the breakdown:

### 12.1 Common Causes

| Cause | Explanation | Likelihood |
|-------|-------------|------------|
| **Driver differences** | Windows drivers are more complex; a bad driver install can cause black screens, error 43, or crashes. Linux nouveau/nvidia often handles initialization more gracefully. | **High** |
| **Power management disparity** | Windows aggressively power-gates the dGPU when not in use. On some laptops, the GPU fails to wake from D3cold (deep sleep). Linux may keep the GPU in D0 (fully on) when the driver is loaded. | **Very High** |
| **Thermal/throttling behavior** | Windows may apply more aggressive thermal throttling or fan curves. Linux may allow higher sustained performance (or vice versa). | **Medium** |
| **BIOS/UEFI initialization** | The GPU may fail to initialize properly during Windows POST but work on Linux cold boot. A cold reboot vs. warm reboot matters. | **Medium** |
| **ACPI/SCI differences** | ACPI power management events (SCI) differ between OSes. Linux may ignore or handle ACPI events that Windows acts on. | **Medium** |
| **VRAM allocation** | Windows allocates VRAM differently (WDDM model vs Linux DRM). A VRAM defect might manifest only under Windows' allocation pattern. | **Low-Medium** |
| **GPU reset behavior** | When a GPU hangs, Windows may attempt a full GPU reset that fails, while Linux may just kill the offending process. | **Medium** |
| **Driver version** | The specific Windows driver version (e.g., 551.86 vs 552.22) may have a bug that the equivalent Linux driver doesn't. | **Medium** |
| **Hybrid graphics mode** | Windows uses Microsoft's driver model for Optimus switching. Linux PRIME render offload works differently. The GPU may be accessible via one method but not the other. | **High** |

### 12.2 If GPU Works in Linux but NOT Windows

**What this means:**
- The GPU **hardware is functional** (it works in Linux, which stresses the GPU via driver-level access).
- The problem is almost certainly **software or firmware-related** on Windows.
- The GPU is **not dead** or physically damaged.

**Diagnostic steps for Windows:**
1. **Clean install NVIDIA drivers** using DDU (Display Driver Uninstaller) in Safe Mode.
2. **Try different driver versions** — go back 2–3 major versions.
3. **Check Windows Event Viewer** for `Display` or `nvlddmkm` errors.
4. **Disable Windows Fast Startup** (`powercfg /h off`) — this is a very common cause.
5. **Try different GPU mode in BIOS** (if available):
   - Switch from "Hybrid" to "dGPU Only" mode.
   - Disable "NVIDIA Optimus" in BIOS if present.
6. **Check for BIOS update** that may fix GPU initialization issues.
7. **Try Windows in Safe Mode** — if GPU works there, a driver or service is conflicting.
8. **Reinstall chipset drivers** (especially from laptop OEM, not just Windows Update).

**Specific Windows error codes and their Linux implications:**

| Windows Error | What It Means | Linux Observation |
|---------------|---------------|-------------------|
| **Code 43** | Driver failed to start | GPU usually works fine in Linux — driver issue |
| **Code 31** | Driver failed to load | GPU works in Linux — Windows driver stack issue |
| **Code 12** | Not enough resources | GPU works in Linux — ACPI resource conflict |
| **Code 14** | Cannot start (reboot needed) | GPU works in Linux — Windows power state issue |
| **nvlddmkm stopped responding** | TDR timeout | GPU works in Linux — GPU hang recovery differs |
| **Black screen after login** | Display driver crash | GPU works in Linux — specific to Windows DWM/WDDM |

**Bottom line:** If the GPU passes Linux benchmarks (glmark2, gpu-burn, nvidia-smi shows stable temps), the hardware is **definitely fine**. The issue is a Windows software/firmware problem.

### 12.3 If GPU Works in Windows but NOT Linux

**What this means:**
- The GPU hardware is functional.
- There is a Linux-specific issue: driver, kernel, ACPI, or BIOS compatibility.

**Common Linux-side fixes:**
1. Install a newer NVIDIA driver (try the graphics-drivers PPA).
2. Try a newer kernel (Ubuntu Mainline or Xanmod).
3. Add kernel parameters:
   ```
   nvidia-drm.modeset=1
   pcie_aspm=off
   acpi_osi=! acpi_osi="Windows 2020"
   ```
4. Disable Secure Boot.
5. Try Ubuntu 24.04 LTS (kernel 6.8+) for best RTX 40-series support.
6. Switch from Wayland to X11 (or vice versa).

---

## 13. What It Means If GPU Fails on Both Linux and Windows

### 13.1 Likelihood of Hardware Failure

If a GPU fails in **both** operating systems (with proper driver installation and configuration in both), the probability of **hardware failure is very high (>90%)**.

| Symptom | Both OSes | Likely Cause |
|---------|-----------|--------------|
| GPU not detected in `lspci` or Device Manager | ✅ | Dead GPU, dead PCIe slot, dead motherboard |
| GPU detected but driver fails to load | ✅ | VRAM failure, GPU core failure, power delivery |
| Artifacts in both OSes | ✅ | VRAM failure, GPU core failure |
| Extreme temperatures (>95°C immediately) | ✅ | Bad thermal paste, dead fan, pump failure |
| System crashes when GPU is used | ✅ | Power delivery failure, GPU die failure |
| GPU works in safe mode (both OSes) but not normal | ❌ | Driver conflict, not hardware |
| Intermittent failures (works sometimes) | ⚠️ | Could be hardware or power/thermal |
| Code 43 in Windows & Xid 13/48 in Linux | ✅ | **Almost certainly VRAM failure** |
| GPU falls off bus (Xid 29) in Linux & TDR in Windows | ✅ | **GPU hardware failure** |

### 13.2 Diagnostic Steps to Confirm Hardware Failure

#### Step 1: PCI-level Detection

```bash
# Linux
lspci | grep -i nvidia
```

If the GPU doesn't appear in `lspci` at all:
- Reseat the GPU (if removable).
- Try in another system (desktop) or another M.2 slot (if MXM).
- Check for physical damage (burnt components, swollen caps).

#### Step 2: Power Delivery Check

```bash
# Check if the GPU is getting power
# On Linux, check power management state:
cat /sys/bus/pci/devices/*/power/runtime_status
cat /sys/bus/pci/devices/*/power/control

# Check power draw:
nvidia-smi -q -d POWER
# If power draw stays at 0.00W even under load, there's a power issue.
```

#### Step 3: VRAM Test

```bash
# Using nvidia-smi (proprietary driver)
nvidia-smi -q -d ECC

# Run memtest86+ for VRAM testing (requires reboot with memtest86+ USB)
# Or use the CUDA memory test sample:
cd /usr/local/cuda/samples/1_Utilities/memtest
make
./memtest -iterations 10
```

#### Step 4: Visual Inspection

- Look for **artifacts** (colored dots, lines, flickering, checkerboard patterns) on screen.
- Artifacts that appear before the OS boots (in BIOS/UEFI screen) are **hardware**.
- Artifacts that appear only after driver loads could be driver or hardware.

#### Step 5: Multi-OS Cross-Reference

| Result | Conclusion |
|--------|------------|
| GPU not detected in Linux `lspci` AND in Windows Device Manager | **Dead GPU or PCIe slot** — likely motherboard/GPU replacement |
| GPU detected but driver fails in both | **VRAM or core failure** — likely GPU replacement |
| GPU works in Windows safe mode but not normal, AND works in Linux nouveau but not nvidia | **Could still be software** — try DDU and different driver versions |
| Artifacts in BIOS screen across all OSes | **Definitive hardware failure** |
| GPU passes stress test in one OS but not the other | **Not hardware** — software/driver issue (see Section 12) |

### 13.3 Hardware Failure Probability Matrix

| Scenario | Prob. Hardware Failure | Recommended Action |
|----------|----------------------|-------------------|
| Not detected in any OS | **99%** | Replace GPU or motherboard |
| Detected, driver fails, Xid 13/48 in Linux, Code 43 in Windows | **95%** | RMA GPU |
| Detected, artifacts in BIOS | **99%** | RMA GPU |
| Detected, crashes under load in both, good temps | **85%** | RMA GPU |
| Detected, crashes under load in both, high temps (>95°C) | **70%** | Fix cooling first, then retest |
| Detected, works sometimes | **60%** | Could be thermal, power, or intermittent hardware |
| Detected, works in one OS but not the other | **<10%** | Almost certainly software issue |

### 13.4 Final Hardware Test — Boot with Minimal Config

```bash
# Create a minimal Linux environment to test GPU
# Use a lightweight distro like SystemRescue or Arch ISO

# Boot using: nouveau.modeset=0 rd.driver.blacklist=nouveau

# Load the proprietary driver manually:
modprobe nvidia
modprobe nvidia_drm

# Run nvidia-smi — if it shows the GPU, the hardware is alive
nvidia-smi

# Run gpu-burn for 10 minutes
./gpu_burn 600

# No errors + stable temps = hardware is FINE
# Errors or crash = hardware failure
```

---

## 14. Bumblebee / Optimus Manager Setup (Deprecated)

### 14.1 What Is Bumblebee?

**Bumblebee** was the original solution for NVIDIA Optimus on Linux. It provided:

- A daemon (`bumblebeed`) that controls dGPU power.
- `optirun` / `primusrun` to launch apps on dGPU.
- VirtualGL-based rendering: dGPU renders to an offscreen buffer, then copies to iGPU display.

**Why it's deprecated:**
- PRIME Render Offload (Section 6.2) is the **official, supported** method.
- Bumblebee has **not been actively maintained** since ~2018.
- Performance overhead from VirtualGL (10–30% loss).
- No support for Vulkan, CUDA, or modern OpenGL features.
- May not work with RTX 30/40 series GPUs at all.

**Do not use Bumblebee on new hardware.** This section is provided for legacy reference.

### 14.2 Bumblebee Installation (Legacy — Ubuntu 20.04 and Older)

```bash
# Install Bumblebee with proprietary driver
sudo apt install -y bumblebee bumblebee-nvidia primus primus-nvidia

# Install for nouveau (rare)
sudo apt install -y bumblebee bumblebee-nouveau

# Add your user to the bumblebee group
sudo usermod -a -G bumblebee $USER

# Enable and start the service
sudo systemctl enable bumblebeed
sudo systemctl start bumblebeed

# Reboot
sudo reboot
```

### 14.3 Using optirun / primusrun

```bash
# Run application on dGPU
optirun glxgears
optirun glxinfo | grep "OpenGL renderer"
optirun glmark2

# Or with primus (better performance, different rendering backend)
primusrun glxgears

# Check if optirun is working
optirun --status
```

**Expected output if working:**
```
$ optirun --status
Bumblebee status: Ready (3.2.1)
$ optirun glxinfo | grep "OpenGL renderer"
OpenGL renderer string: GeForce RTX 4050 Laptop GPU/PCIe/SSE2
```

### 14.4 Bumblebee Configuration

Config file: `/etc/bumblebee/bumblebee.conf`

```ini
[bumblebeed]
KeepUnusedXServer=false
ServerResponse=3600
TurnCardOffAtExit=true

[driver-nvidia]
KernelDriver=nvidia
PMMethod=auto
LibraryPath=/usr/lib/nvidia-550:/usr/lib32/nvidia-550
XorgModulePath=/usr/lib/nvidia-550/xorg,/usr/lib/xorg/modules
XorgConfFile=/etc/bumblebee/xorg.conf.nvidia
```

### 14.5 Bumblebee vs. PRIME Render Offload

| Feature | Bumblebee (optirun) | PRIME Render Offload |
|---------|---------------------|---------------------|
| **Status** | Deprecated | Current standard |
| **Performance loss** | 10–30% (VirtualGL overhead) | <3% (direct rendering) |
| **Vulkan support** | ❌ | ✅ |
| **CUDA support** | ❌ | ✅ |
| **NVENC/NVDEC** | ❌ | ✅ |
| **Wayland support** | ❌ | ✅ |
| **Power management** | ✅ (turns GPU off when unused) | ✅ (runtime PM in driver 495+) |
| **Compatibility** | RTX 20XX limited, RTX 30/40 series broken | Full support |
| **Configuration** | Complex daemon setup | Simple environment variables |
| **Maintenance** | Dead since ~2018 | Active (part of NVIDIA driver) |

### 14.6 Migrating from Bumblebee to PRIME Render Offload

```bash
# 1. Remove Bumblebee
sudo apt remove --purge bumblebee bumblebee-nvidia primus primus-nvidia

# 2. Install latest NVIDIA driver
sudo apt install -y nvidia-driver-550

# 3. Enable PRIME (if using prime-select)
sudo apt install -y nvidia-prime
sudo prime-select on-demand

# 4. Reboot
sudo reboot

# 5. Use PRIME offload environment variables
__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia glxgears
```

### 14.7 Optimus Manager (Alternative to Bumblebee — Also Deprecated)

Optimus Manager was a tool for **Pop!_OS** and other distros to switch GPUs via GUI.

```bash
# Install on Pop!_OS / Ubuntu (legacy)
sudo apt install -y optimus-manager

# Enable service
sudo systemctl enable optimus-manager
sudo systemctl start optimus-manager
```

**Optimus Manager modes:**
```
optimus-manager --switch nvidia
optimus-manager --switch integrated
optimus-manager --switch hybrid
```

**Note:** Optimus Manager is largely superseded by `prime-select` and `supergfxctl` on modern distributions. For System76 hardware, use `system76-power` instead.

---

## 15. How to Force dGPU on Linux (6 Methods)

### 15.1 Method 1: PRIME Render Offload (Per-Application)

Best for: Running specific applications on dGPU while keeping iGPU for desktop.

```bash
# Run any application on dGPU
__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia <app>

# Example
__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia glmark2

# For Vulkan
__NV_PRIME_RENDER_OFFLOAD=1 vkcube
```

**Persistent per-application:**
```bash
# Create a wrapper script
cat > ~/bin/nvrun << 'EOF'
#!/bin/bash
__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia "$@"
EOF
chmod +x ~/bin/nvrun

# Use it
nvrun glxgears
nvrun steam
```

### 15.2 Method 2: prime-select (System-Wide Switch — Ubuntu/Debian)

Best for: Permanently switching to dGPU for all rendering.

```bash
# List available modes
prime-select --help

# Query current
prime-select query

# Switch to NVIDIA (system-wide dGPU)
sudo prime-select nvidia

# Apply (log out and back in)
```

**How it works:**
- Creates symlinks `/etc/alternatives/glx` → NVIDIA GL library.
- Sets `/etc/alternatives/nvidia__glx_server` → NVIDIA X server.
- Configures Xorg to use the NVIDIA card.
- All subsequent rendering goes through dGPU.

**Reverting:**
```bash
sudo prime-select intel    # back to iGPU
sudo prime-select on-demand  # PRIME offload mode
```

### 15.3 Method 3: Xorg Configuration (Force NVIDIA as Primary GPU)

Best for: When prime-select is unavailable or you need custom X configuration.

```bash
# Create or edit /etc/X11/xorg.conf
sudo nano /etc/X11/xorg.conf
```

**Example xorg.conf for dGPU-only:**

```conf
Section "ServerLayout"
    Identifier     "Layout0"
    Screen      0  "Screen0"
    InputDevice    "Keyboard0" "CoreKeyboard"
    InputDevice    "Mouse0" "CorePointer"
EndSection

Section "Device"
    Identifier     "Device0"
    Driver         "nvidia"
    VendorName     "NVIDIA Corporation"
    BoardName      "GeForce RTX 4050 Laptop GPU"
    BusID          "PCI:1:0:0"   # Use lspci to find your bus ID
    Option         "AllowEmptyInitialConfiguration"
    Option         "PrimaryGPU" "yes"
EndSection

Section "Screen"
    Identifier     "Screen0"
    Device         "Device0"
    DefaultDepth    24
    SubSection     "Display"
        Depth       24
    EndSubSection
EndSection
```

**Find your BusID:**
```bash
# lspci shows bus in hex (01:00.0)
# In Xorg, this becomes PCI:1:0:0
lspci | grep -i nvidia | cut -d' ' -f1
# Convert: "01:00.0" → "PCI:1:0:0"
# Remove leading zero, replace colon with dot
```

**For Optimus laptops — use "PrimaryGPU" option:**

```conf
Section "Device"
    Identifier     "NVIDIA"
    Driver         "nvidia"
    BusID          "PCI:1:0:0"
    Option         "PrimaryGPU" "yes"
EndSection
```

### 15.4 Method 4: Kernel Parameters (Forced Power-On)

Best for: Ensuring dGPU is powered on at boot, preventing D3cold issues.

**Add to GRUB_CMDLINE_LINUX in `/etc/default/grub`:**

```bash
# Edit grub
sudo nano /etc/default/grub

# Find: GRUB_CMDLINE_LINUX=""
# Change to:
GRUB_CMDLINE_LINUX="nvidia.NVreg_DynamicPowerManagement=0x02 nvidia-drm.modeset=1"
```

**Useful kernel parameters for NVIDIA:**

| Parameter | Effect |
|-----------|--------|
| `nvidia-drm.modeset=1` | Enable NVIDIA DRM (KMS) — required for Wayland |
| `nvidia.NVreg_DynamicPowerManagement=0x00` | Disable DPM (keeps GPU on) |
| `nvidia.NVreg_DynamicPowerManagement=0x01` | DPM with optimus (default) |
| `nvidia.NVreg_DynamicPowerManagement=0x02` | DPM with GPU on-demand |
| `nvidia.NVreg_EnablePCIeGen3=1` | Force PCIe 3.0 (if supported) |
| `nvidia.NVreg_UsePageAttributeTable=1` | Enable PAT (performance) |
| `nouveau.modeset=0` | Disable nouveau (when using nvidia) |
| `pcie_aspm=off` | Disable PCIe ASPM (power saving, can cause issues) |
| `pcie_aspm=force` | Force PCIe ASPM |
| `acpi_osi=! acpi_osi="Windows 2020"` | Force Windows 2020 ACPI compat |
| `acpi_osi='!Windows 2020'` | Other ACPI override variants |

**Apply grub changes:**
```bash
sudo update-grub
sudo reboot
```

### 15.5 Method 5: Forced Power-On via sysfs / Runtime PM

Best for: Temporarily forcing the dGPU on without rebooting.

```bash
# Force dGPU power on
sudo bash -c 'echo on > /sys/bus/pci/devices/0000:01:00.0/power/control'

# Prevent d3cold (deep sleep)
sudo bash -c 'echo 0 > /sys/bus/pci/devices/0000:01:00.0/d3cold_allowed'

# Check status
cat /sys/bus/pci/devices/0000:01:00.0/power/control
cat /sys/bus/pci/devices/0000:01:00.0/power/runtime_status
```

**Make persistent (udev rule):**

```bash
# Create udev rule
sudo nano /etc/udev/rules.d/80-nvidia-pm.rules

# Add:
# Force NVIDIA GPU power control to "on"
ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x030000", ATTR{power/control}="on"
ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x030200", ATTR{power/control}="on"
```

```bash
# Reload udev
sudo udevadm control --reload-rules
sudo udevadm trigger
```

### 15.6 Method 6: BIOS / Firmware Settings

Best for: Hardware-level dGPU forcing.

| BIOS Setting | Expected Effect | Notes |
|-------------|----------------|-------|
| **Switchable Graphics → dGPU Only** | iGPU disabled, dGPU drives all displays | Highest performance, worst battery |
| **Graphics Mode → Discrete** | Same as above | Common on Dell/Lenovo business laptops |
| **NVIDIA Optimus → Disabled** | Disables Optimus switching | Forces dGPU |
| **UMA Buffer size** | Doesn't force dGPU | Controls iGPU VRAM allocation |
| **PCIe Power Management → Off** | Prevents PCIe power saving | Can help with GPU detection issues |

**How to access:** F2 / Del / F10 at boot → Video / Graphics / Advanced → Switchable Graphics / Graphics Mode.

### 15.7 Method Comparison

| Method | Scope | Persistence | Revert Method | Difficulty | Effectiveness |
|--------|-------|-------------|---------------|------------|---------------|
| PRIME offload (env vars) | Per-app | Per command | Don't set vars | Easy | ✅ Best for daily use |
| prime-select | System-wide | Across reboots | Run another prime-select | Easy | ✅✅ Very effective |
| Xorg config | System-wide | Across reboots | Remove config file | Medium | ✅✅ Very effective |
| Kernel params | System-wide | Until grub change | Edit grub, update | Medium | ✅ Effective |
| sysfs forced power-on | System-wide | Until reboot | Re-write sysfs | Easy | ⚠️ Temporary |
| BIOS settings | System-wide | Until changed | Enter BIOS | Medium | ✅✅ Most definitive |

---

## 16. Linux Mint vs Ubuntu vs Fedora for NVIDIA Testing

### 16.1 Comparison Table

| Feature | Ubuntu 24.04 LTS | Linux Mint 22 | Fedora 40/41 |
|---------|-----------------|---------------|--------------|
| **Base** | Debian (stable) | Ubuntu LTS | RHEL/Fedora upstream |
| **Kernel** | 6.8 LTS (HWE available) | 6.8 (based on Ubuntu) | 6.9+ (latest) |
| **NVIDIA Driver in repos** | ✅ `nvidia-driver-550` | ✅ `nvidia-driver-550` | ❌ Not in official repos |
| **NVIDIA Install Ease** | ✅ `ubuntu-drivers autoinstall` | ✅ `mintdrivers` GUI | ⚠️ RPMFusion required |
| **Prime-select** | ✅ Built-in (`nvidia-prime`) | ✅ Built-in | ❌ Manual setup |
| **Wayland default** | ✅ (since 23.04) | ❌ (X11 default) | ✅ (since Fedora 40) |
| **X11 support** | ✅ | ✅ (default) | ✅ (fallback) |
| **Nouveau live session** | ✅ | ✅ | ✅ |
| **Secure Boot support** | ✅ (signed drivers in repo) | ✅ (signed drivers in repo) | ⚠️ Requires manual signing |
| **Software Center** | Snap Store | ✅ Mint Software Manager (native) | ✅ GNOME Software |
| **Snap packages** | ✅ (default) | ❌ (removes snap) | ❌ |
| **PPA support** | ✅ Native | ✅ (inherits from Ubuntu) | ❌ (uses COPR) |
| **RPMFusion** | N/A | N/A | Required for NVIDIA |
| **Freshness of NVIDIA driver** | Latest from graphics-drivers PPA | Latest from graphics-drivers PPA | Latest from RPMFusion |
| **Kernel live patching** | ✅ (Canonical Livepatch) | ❌ | ❌ |
| **NVIDIA driver reinstall** | `sudo ubuntu-drivers autoinstall` | `mintdrivers` tool | `sudo dnf reinstall *nvidia*` |
| **Ideal for** | General testing, latest hardware | Users coming from Windows | Users wanting latest kernel and software |
| **Disk space (fresh)** | ~10 GB | ~9 GB | ~8 GB |
| **Memory usage (idle)** | ~1.5 GB | ~1.2 GB | ~1.3 GB |
| **Boot time (SSD)** | ~15s | ~12s | ~13s |

### 16.2 Detailed Recommendations

#### Ubuntu 24.04 LTS — Best for Most Users

**Pros:**
- Largest community → easiest to find help for NVIDIA issues.
- `ubuntu-drivers` makes driver installation trivial.
- PPA support for bleeding-edge drivers (`ppa:graphics-drivers/ppa`).
- HWE kernel (Hardware Enablement) supports newer hardware.
- `prime-select` built-in for Optimus management.
- Canonical provides signed NVIDIA drivers (works with Secure Boot).

**Cons:**
- Ships with Snap by default (can be slow, some find annoying).
- Kernel is conservative (6.8), but HWE updates provide newer kernels.
- Wayland default may cause issues with some NVIDIA configurations.

**Best for:** First-time NVIDIA testers, general purpose, stable systems.

#### Linux Mint 22 — Best for Windows Migrators

**Pros:**
- Traditional desktop layout (like Windows 7/10).
- Built-in Driver Manager (`mintdrivers`) — graphical NVIDIA installation.
- No Snap (Mint removed it, uses Flatpak instead).
- X11 default (more compatible with NVIDIA).
- Slightly lower resource usage than Ubuntu.
- Based on Ubuntu LTS → compatible with Ubuntu instructions.

**Cons:**
- Slightly behind Ubuntu on kernel updates.
- Smaller community for NVIDIA-specific issues.
- No native Wayland support (yet).
- Inherits some Ubuntu bugs.

**Best for:** Users who prefer GUI tools, Windows-style desktop, stable testing.

#### Fedora 40/41 — Best for Cutting-Edge

**Pros:**
- **Very latest kernel** (6.9+) — best support for RTX 40 series.
- **Latest Mesa and graphics stack.**
- **Wayland works well** with NVIDIA driver 550+.
- Pure GNOME experience (what Ubuntu's GNOME should be).
- Btrfs + Snapper for easy rollbacks.

**Cons:**
- **NVIDIA driver not in official repos** — must enable RPMFusion non-free.
- Manual driver installation (`sudo dnf install akmod-nvidia xorg-x11-drv-nvidia-cuda`).
- `prime-select` not available — must use env vars or manual config.
- Secure Boot requires manual module signing.
- Shorter support cycle (each Fedora release supported ~13 months).

**NVIDIA driver install on Fedora:**

```bash
# Enable RPMFusion
sudo dnf install -y https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm
sudo dnf install -y https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm

# Install NVIDIA driver
sudo dnf install -y akmod-nvidia xorg-x11-drv-nvidia-cuda

# For CUDA
sudo dnf install -y xorg-x11-drv-nvidia-cuda-libs

# Wait for kmod to build (or reboot)
sudo akmods --force
sudo dracut --force

# Reboot
sudo reboot
```

**Best for:** Users comfortable with command line, need latest kernel, want Wayland with NVIDIA.

### 16.3 Installation Time Comparison (NVIDIA Driver + Testing Tools)

| Distro | Time to install | Commands needed |
|--------|----------------|-----------------|
| Ubuntu | ~5 minutes | `sudo ubuntu-drivers autoinstall && sudo apt install mesa-utils glmark2` |
| Linux Mint | ~5 minutes | Open Driver Manager → click NVIDIA → Apply |
| Fedora | ~10 minutes | Enable RPMFusion (2 commands), install akmod-nvidia (1 command), wait for kmod build |

### 16.4 Which Distro for Specific Testing Goals

| Goal | Recommended Distro |
|------|-------------------|
| Quick live USB test | Ubuntu (easiest live session) |
| First-time NVIDIA tester | Linux Mint (GUI tools, less intimidating) |
| Latest RTX 4050 support | Fedora (newest kernel) |
| Wayland + NVIDIA | Fedora 40+ or Ubuntu 24.04 |
| Using PPA for latest drivers | Ubuntu or Mint |
| Secure Boot required | Ubuntu (signed drivers in repo) |
| Benchmarking suite | Ubuntu (best phoronix-test-suite support) |
| Power management testing | Ubuntu with prime-select (on-demand) |
| Minimal footprint | Fedora (lighter base install) |
| Long-term testing setup | Ubuntu 24.04 LTS (5 years support) |

---

## 17. Quick Reference Cheatsheet

### 17.1 GPU Detection

```bash
lspci | grep -E "VGA|3D|NVIDIA"          # Basic PCI detection
lspci -k | grep -A 3 "3D controller"      # Show kernel driver
sudo lshw -C display                       # Detailed hardware info
glxinfo | grep "OpenGL renderer"           # Current renderer
```

### 17.2 Driver Status

```bash
lsmod | grep -E "^nvidia|^nouveau"        # Loaded kernel modules
nvidia-smi                                  # Full GPU status (proprietary only)
cat /sys/bus/pci/devices/*/vendor           # Check PCI vendor IDs
```

### 17.3 PRIME / Optimus

```bash
__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia glxgears    # Run on dGPU
prime-select query                          # Current prime mode
sudo prime-select nvidia                    # Switch to dGPU
sudo prime-select on-demand                 # PRIME render offload mode
```

### 17.4 Temperature Monitoring

```bash
nvidia-smi --query-gpu=temperature.gpu --format=csv       # Quick temp
watch -n 1 nvidia-smi                                      # Live monitor
nvtop                                                      # Interactive TUI
sensors | grep -i gpu                                      # Through lm-sensors
```

### 17.5 Stress Testing

```bash
glxgears                                                   # Quick FPS test
__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia glmark2     # Benchmark
./gpu_burn/gpu_burn 120                                    # CUDA stress
```

### 17.6 Kernel Messages

```bash
dmesg | grep -i nvidia                                     # All NVIDIA messages
dmesg | grep -i Xid                                        # Xid errors
sudo dmesg -w | grep -i nvidia                             # Live monitoring
dmesg -T | grep -E "nvidia|NVRM|Xid"                       # With timestamps
```

### 17.7 Power Management

```bash
cat /sys/bus/pci/devices/*/power/control                   # Power control state
cat /sys/bus/pci/devices/*/power/runtime_status            # Runtime PM state
sudo bash -c 'echo on > /sys/bus/pci/devices/0000:01:00.0/power/control'  # Force on
```

### 17.8 Quick Script: Full GPU Health Check

```bash
#!/bin/bash
echo "=== GPU Health Check ==="
echo "--- PCI Detection ---"
lspci | grep -E "VGA|3D|NVIDIA"
echo "--- Kernel Driver ---"
lspci -k | grep -A 3 -E "3D|VGA"
echo "--- OpenGL Renderer ---"
glxinfo | grep "OpenGL renderer" 2>/dev/null || echo "glxinfo not installed"
echo "--- Temperatures ---"
nvidia-smi --query-gpu=temperature.gpu,power.draw,utilization.gpu --format=csv 2>/dev/null || echo "nvidia-smi not available"
echo "--- Recent Kernel Errors ---"
dmesg | grep -E "Xid|NVRM.*error|nvidia.*fail" | tail -5
echo "--- dGPU Power State ---"
for d in /sys/bus/pci/devices/*/; do
    if [ "$(cat $d/vendor 2>/dev/null)" = "0x10de" ]; then
        echo "GPU: $(cat $d/power/control) / $(cat $d/power/runtime_status)"
    fi
done
echo "=== Done ==="
```

### 17.9 Common Fixes Cheatsheet

| Problem | Quick Fix |
|---------|-----------|
| GPU not detected | Check BIOS, reseat GPU, check for power |
| Black screen with NVIDIA driver | Add `nvidia-drm.modeset=1` to kernel params |
| nvidia-smi: "No devices found" | Reload modules: `sudo rmmod nvidia_drm nvidia_modeset nvidia; sudo modprobe nvidia` |
| PRIME offload not working | Ensure `nvidia-prime` is installed, driver version ≥ 435 |
| GPU overheating | Clean fans, repaste, undervolt, reduce power limit with `nvidia-smi -pl` |
| Xid 13 errors (VRAM) | Test with gpu-burn; if repeatable, RMA GPU |
| GPU falls off bus (Xid 29) | Likely hardware failure — try reseating, then RMA |
| Secure Boot blocks NVIDIA | Sign modules with `mokutil` or disable Secure Boot |
| Wayland + NVIDIA flickering | Add `nvidia.NVreg_EnableGpuFirmware=0` to kernel params |
| Suspend/resume GPU dead | Add `acpi_osi=! acpi_osi="Windows 2020"` to kernel params |

---

*Generated as part of RTX 4050 GPU Analysis — Linux GPU Testing Guide*
*Covers: Ubuntu 24.04 LTS / Linux Mint 22 / Fedora 40–41 | NVIDIA Driver 550+ | kernel 6.8+*
