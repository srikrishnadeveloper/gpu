# GPU Problems — All Possible Causes (Exhaustive)

## 1. SOFTWARE & DRIVER ISSUES

### 1.1 Corrupt / Incompatible GPU Driver
- **Symptoms:** Code 43, BSOD, low performance, artifacts
- **Cause:** Bad driver install, Windows Update override, partial uninstall

### 1.2 Windows Insider Build Incompatibility
- **Symptoms:** GPU not detected, Code 43, crashes
- **Cause:** Pre-release Windows builds have unstable GPU driver stacks

### 1.3 Corrupt Windows System Files
- **Symptoms:** Random GPU errors, driver install failures
- **Cause:** Corrupted registry, system DLLs, or driver store

### 1.4 Third-Party Software Conflict
- **Symptoms:** GPU crashes in specific apps
- **Cause:** MSI Afterburner, RivaTuner, overlays (Discord), antivirus interfering with driver

### 1.5 Driver Overlays / GPU Monitoring Tools
- **Symptoms:** Random instability
- **Cause:** RTSS, MSI Afterburner, GeForce Experience overlay interfering with driver-level calls

### 1.6 Windows Fast Startup / Hybrid Shutdown
- **Symptoms:** GPU errors after boot, Code 43
- **Cause:** Fast startup prevents full driver re-initialization

### 1.7 Windows Update Replacing NVIDIA Driver
- **Symptoms:** Driver downgraded, Code 43 after reboot
- **Cause:** Windows Update pushes its own driver version automatically

### 1.8 Missing or Corrupt GPU Services
- **Symptoms:** Code 43, GPU not working
- **Cause:** `nvpciflt.sys` service missing, NV Container services not running

---

## 2. FIRMWARE & BIOS ISSUES

### 2.1 Outdated BIOS
- **Symptoms:** GPU compatibility issues, power problems
- **Cause:** Newer GPU/driver versions need updated ACPI/BIOS tables

### 2.2 Corrupt BIOS / UEFI Settings
- **Symptoms:** GPU not detected, boot issues
- **Cause:** Incorrect Secure Boot, CSM, or PCIe settings

### 2.3 GPU vBIOS Corruption
- **Symptoms:** GPU detected but Code 43, wrong clocks, wrong memory size
- **Cause:** Failed vBIOS update, corrupt vBIOS chip

### 2.4 Hybrid Graphics / MUX Switch Issues
- **Symptoms:** RTX 4050 not available, code 43 on dGPU
- **Cause:** MUX driver not switching properly, ACPI _DSM methods broken

### 2.5 PCIe Link Training Failure
- **Symptoms:** GPU detected but Code 43, device shows error
- **Cause:** PCIe link fails to negotiate speed/width correctly

---

## 3. THERMAL ISSUES

### 3.1 Dried / Damaged Thermal Pads (VRAM / VRM)
- **Symptoms:** GPU crashes under load, Code 43 on init, BSOD 0x10E
- **Cause:** Pads no longer conduct heat; VRAM or VRM overheats within seconds of load

### 3.2 Dried Thermal Paste (GPU Core)
- **Symptoms:** High temperatures, thermal throttling, shutdowns
- **Cause:** Pump-out effect over time, core overheats

### 3.3 Heatsink Not Making Proper Contact
- **Symptoms:** Immediate overheating on GPU load
- **Cause:** Warped board, missing screws, wrong pad thickness

### 3.4 Fan Failure
- **Symptoms:** Temperature spikes, throttling
- **Cause:** Fan bearing dead, fan not spinning, blocked by dust

### 3.5 Dust Clogged Heatsink / Vents
- **Symptoms:** Gradually worsening temps
- **Cause:** Accumulated dust blocking airflow

---

## 4. POWER & ELECTRICAL ISSUES

### 4.1 GPU Power Stage (MOSFET) Failure
- **Symptoms:** GPU not powering on, Code 43, no VRM readings
- **Cause:** Blown MOSFET, burnt power stage

### 4.2 GPU Power Controller IC Failure
- **Symptoms:** No voltage to GPU core/memory, Code 43
- **Cause:** Controller chip damaged, no PWM signal

### 4.3 Missing / Dropped GPU Power Rail
- **Symptoms:** GPU detected but cannot initialize
- **Cause:** Broken inductor, burnt capacitor, cold solder joint

### 4.4 Bad Capacitors (Bulk / Coupling)
- **Symptoms:** Instability, crashes, Code 43
- **Cause:** Bulging, leaking, or shorted capacitors on GPU power rail

### 4.5 Loose / Damaged Power Connectors
- **Symptoms:** Intermittent GPU detection
- **Cause:** Internal connector loose, broken wire to motherboard

### 4.6 Battery / AC Adapter Insufficient Power
- **Symptoms:** GPU works on AC only, crashes on battery
- **Cause:** Worn battery can't supply peak current

---

## 5. GPU HARDWARE FAILURES

### 5.1 Bad VRAM Chip(s)
- **Symptoms:** BSOD 0x10E, artifacts in specific pattern, Code 43
- **Cause:** Dead or failing GDDR6 memory chip

### 5.2 GPU Core / Silicon Failure
- **Symptoms:** No display, Code 43, system freezes
- **Cause:** Internal transistor failure, crack in die

### 5.3 Cold / Broken Solder Joints (BGA)
- **Symptoms:** Works sometimes, fails when warm/cold
- **Cause:** Cracked BGA balls under GPU core or VRAM chips

### 5.4 GPU-to-Board Trace Damage
- **Symptoms:** Specific functions fail (no display, no VRAM detection)
- **Cause:** Physical damage, corrosion, broken traces

### 5.5 Short Circuit on GPU Power Rail
- **Symptoms:** No power to GPU, system won't boot with dGPU enabled
- **Cause:** Component shorted, conductive debris (ants!)

---

## 6. PHYSICAL / ENVIRONMENTAL DAMAGE

### 6.1 Ant / Insect Infestation
- **Symptoms:** Corrosion, shorts, intermittent failures
- **Cause:** Ants nest inside laptop, damage pads, leave conductive debris

### 6.2 Liquid Damage (Spills / Humidity)
- **Symptoms:** Corrosion, shorts, progressive failure
- **Cause:** Water, coffee, sweat corrosion over time

### 6.3 Physical Shock / Drop Damage
- **Symptoms:** BGA cracks, loose connectors
- **Cause:** Dropped laptop, BGA balls crack under GPU

### 6.4 Corrosion from Humidity / Sweat
- **Symptoms:** Gradual failure over months
- **Cause:** High humidity environment, sweat ingress through keyboard

---

## 7. MOTHERBOARD & OTHER COMPONENTS

### 7.1 Motherboard PCIe Slot / Traces Issue
- **Symptoms:** GPU not detected properly
- **Cause:** Broken PCIe traces on motherboard (common on thin laptops)

### 7.2 Intel iGPU / Display Controller Failure
- **Symptoms:** Laptop display issues affecting dGPU path
- **Cause:** iGPU is needed to render dGPU output via Optimus

### 7.3 RAM / System Memory Issue
- **Symptoms:** BSODs including 0x10E
- **Cause:** Faulty system RAM can cause memory management errors

### 7.4 Chipset Failure
- **Symptoms:** Various device failures including GPU
- **Cause:** Chipset overheating or damaged

---

## 8. REPAIR HISTORY / MODIFICATION ISSUES

### 8.1 Previous Repair Damage
- **Symptoms:** New problems after repair attempt
- **Cause:** Someone worked on board before, damaged traces, knocked off components

### 8.2 Wrong Thermal Pad Thickness / Size
- **Symptoms:** Overheating or no contact
- **Cause:** Pads too thick (bends board) or too thin (no contact)

### 8.3 Missing Screws / Wrong Assembly
- **Symptoms:** Intermittent issues
- **Cause:** Not all screws reinstalled, heatsink pressure uneven
