# The Complete Guide to GPU Diagnostic Tools

> An exhaustive reference covering every major GPU diagnostic, benchmarking, stress testing, and crash analysis tool available today.

---

## Table of Contents

1. [GPU-Z — Complete Diagnostic Guide](#1-gpu-z--complete-diagnostic-guide)
2. [FurMark — Settings & Result Interpretation](#2-furmark--settings--result-interpretation)
3. [OCCT GPU Test Guide](#3-occt-gpu-test-guide)
4. [3DMark & Unigine Benchmark Usage for Stability Testing](#4-3dmark--unigine-benchmark-usage-for-stability-testing)
5. [HWInfo Sensor Monitoring Guide](#5-hwinfo-sensor-monitoring-guide)
6. [MemtestG80 / MATS / NVIDIA Diagnostic Tools](#6-memtestg80--mats--nvidia-diagnostic-tools)
7. [nvidia-smi Complete Command Reference](#7-nvidia-smi-complete-command-reference)
8. [Windows Performance Monitor GPU Counters](#8-windows-performance-monitor-gpu-counters)
9. [Event Viewer GPU-Related Log Analysis](#9-event-viewer-gpu-related-log-analysis)
10. [BlueScreenView — BSOD Dump Analysis](#10-bluescreenview--bsod-dump-analysis)
11. [WhoCrashed — Crash Dump Analyzer](#11-whocrashed--crash-dump-analyzer)
12. [GPU Stress Test Best Practices](#12-gpu-stress-test-best-practices)
13. [How to Properly Test GPU Over Long Periods](#13-how-to-properly-test-gpu-over-long-periods)
14. [Signs of GPU Artifacts & What They Mean](#14-signs-of-gpu-artifacts--what-they-mean)
15. [Temperature Monitoring & Safe Ranges for RTX 4050 Mobile](#15-temperature-monitoring--safe-ranges-for-rtx-4050-mobile)

---

## 1. GPU-Z — Complete Diagnostic Guide

**GPU-Z** (TechPowerUp) is a lightweight, read-only system utility that displays accurate real-time specs and sensor data for your GPU. It supports NVIDIA, AMD, ATI, and Intel graphics devices.

### Graphics Card Tab (Specifications)

| Field | What It Tells You | Red Flags |
|---|---|---|
| GPU Name | Official marketing name (e.g., "GeForce RTX 4090") | Generic name like "NVIDIA GPU" — missing driver or unsupported chip |
| GPU Codename | Underlying microarchitecture (e.g., GA104, AD104) | Misidentification can cause wrong driver selection |
| Device ID / Subsys ID | Unique hardware identifier | ID doesn't match known databases — possible counterfeit |
| Memory Type | Physical VRAM tech (GDDR6, GDDR6X, HBM2e) | Mismatch with spec sheet — BIOS/driver reporting error |
| Bus Width | Memory interface width (e.g., 384-bit) | Lower than expected — possible cut-down variant |
| BIOS Version | GPU firmware version | Useful before/after VBIOS flash |
| PCIe Link Width/Speed | Current PCIe configuration | Drop from x16 4.0 to x8 3.0 = slot obstruction, BIOS config, or motherboard bug |

### Sensors Tab (Real-Time Monitoring)

| Metric | What It Indicates | Critical Threshold |
|---|---|---|
| GPU Temperature | Die temperature | >85°C sustained = thermal concern |
| Hot Spot / Junction Temp | Hottest point on die | >100°C = poor thermal contact or inadequate cooling |
| Memory Temperature | VRAM module temp (especially GDDR6X) | >95°C = thermal concern |
| GPU Load (%) | Shader core occupancy | 95-100% = GPU-bound (normal under load) |
| Memory Usage (% VRAM) | Committed VRAM | 100% = VRAM limit, reduce texture quality |
| Core Clock / Memory Clock | Current operating frequencies | Drops under sustained load = throttling |
| Voltage (VDDC) | GPU core voltage | Critical when undervolting or overclocking |
| Power Draw (W) | Total board power | Near TDP = normal; sudden drops = power limit throttling |
| Fan Speed (% / RPM) | Cooling fan duty cycle | 100% with climbing temp = cooling problem |

### GPU Load Test (PCIe Render Test)

GPU-Z includes a built-in GPU load test that renders a rotating 3D object to verify PCI-Express lane configuration. It confirms whether the card is running at the correct link width and speed under load.

### Validation Tool

GPU-Z can validate your card's specs against an online database to detect counterfeit or misrepresented GPUs.

### Logging to File

Click "Log to File" at the bottom of the Sensors tab to record all sensor data to a CSV file. This is essential for comparing GPU states before and after modifications (e.g., new cooling, PSU change, overclocking).

### Key Diagnostics Workflow

1. Open GPU-Z Sensors tab
2. Right-click temperature → "Show Highest Reading"
3. Open a second GPU-Z instance, set to "Show Average Reading"
4. Run a benchmark or stress test
5. Compare highest vs average to detect thermal/power issues
6. Enable logging for post-test analysis

---

## 2. FurMark — Settings & Result Interpretation

FurMark (Geeks3D) is a synthetic GPU stress test that renders a fur-covered torus in real time, generating the highest sustained GPU power draw of any consumer stress tool.

### Settings Explained

**Resolution:** Has the greatest impact on GPU workload. Presets range from 400x300 to 8K. Higher resolutions = higher VRAM pressure.

**Anti-Aliasing (AA):** Controls edge smoothing level. Higher AA = more samples per pixel = greater GPU load. Use 4x or 8x for maximum stress.

**API Selection:** OpenGL or Vulkan. Each exercises the driver stack differently. Keep the same API across comparison runs.

**Fullscreen / Windowed:** Fullscreen mode typically produces higher sustained load.

**GPU Stress Test (Custom):** Lets you configure resolution, AA, and duration manually instead of using presets.

**Predefined Benchmarks:** 1080p, 1440p, 4K presets with automatic scoring.

**Settings Button:** Configure temperature shutdown threshold, alarm temperature, and logging.

### Interpreting Results

**FPS (Min/Max/Average):** Performance indicator. Lower-than-expected scores = throttling or power limit.

**GPU Temperature Graph:** Watch the temperature curve over time. Key patterns:
- **Plateaus and holds** = adequate cooling
- **Keeps climbing without stabilizing** = cooling inadequate
- **Sudden drop mid-test** = thermal throttling engaged

**GPU Core Clock:** Should be stable under load. Drops = thermal or power throttling.

**Hotspot Temperature:** Watch this more closely than core temp. A delta >20-25°C between core and hotspot suggests TIM issues.

### Hotspot Temperature Guide (FurMark 2)

| Range | Status |
|---|---|
| Below 80°C | Excellent cooling |
| 80-90°C | Very good to good — normal for most cards |
| 90-95°C | Acceptable but warm |
| 95-105°C | Watch out — approaching upper limits, throttling likely |
| Above 105°C | Danger zone — stop immediately |

### Artifact Detection

If graphical artifacts (colored squares, strange lines, image corruption, checkerboards) appear during the test, it indicates:
- Damaged VRAM
- Excessive temperature
- Insufficient voltage
- Unstable overclock

### Best Practices

- **Run duration:** 10-30 minutes. Do NOT run for hours.
- **Monitor continuously** with HWiNFO, GPU-Z, or MSI Afterburner
- **Stop immediately** if hotspot exceeds 105°C or artifacts appear
- **Use as a thermal sanity check** — not as the sole stability test
- FurMark stability does NOT guarantee gaming stability (OCCT and 3DMark are more representative)

---

## 3. OCCT GPU Test Guide

OCCT (OCBASE) is a comprehensive stability testing tool with the most advanced GPU stress testing methodology available.

### OCCT Test Types for GPU

**GPU: 3D Standard**
- Renders a complex 3D scene at full load
- Tests GPU compute units and VRAM simultaneously
- Provides a fixed high load — good for thermal validation

**GPU: 3D Adaptive**
- Gradually ramps GPU utilization up and down
- Tests a wide variety of clock speeds and power loads
- Better reflects real-world workloads (gaming, workstation)
- Catches instability that fixed-load tests miss

**GPU: Variable Mode**
- Tests GPU at varying load levels
- Replicates rapid load spikes

**GPU: Switch Mode**
- Reproduces rapid load transitions (e.g., switching between games, menus, and Windows)
- Uncovers instability in transient states

**VRAM Test**
- Specifically targets graphics card memory
- Sets memory usage to 95-100%
- Detects damaged VRAM chips via error detection

**Power Test**
- Stresses CPU, GPU, RAM, and VRAM simultaneously
- Most demanding scenario — tests PSU capacity
- Recommended duration: at least several minutes
- Monitor for voltage anomalies or spontaneous shutdowns

### OCCT Settings Guide

| Setting | Recommendation |
|---|---|
| Test Duration | 30-60 minutes minimum for stability validation |
| Shader Complexity | Medium-high (e.g., level 3) |
| Usage Limit | 100% (so GPU truly operates at full load) |
| Error Detection | ENABLE — OCCT alerts on detected errors |
| Resolution | Your monitor's native resolution |
| FPS Limit | Optional — uncapped for full stress |

### Interpreting OCCT Results

- **No errors + stable temps** = PASS
- **Errors within first 5-10 minutes** = aggressive overclock/undervolt, overheating, or faulty hardware
- **Errors at end of long test (e.g., 49 min)** = thermal soak revealing marginal stability
- **VRAM errors** = likely failing memory chips
- **Spontaneous shutdown/restart** = PSU inadequate or VRM overheating

### Why OCCT Is Superior to FurMark

OCCT is the successor methodology to FurMark. Fixed 100% loads (FurMark) don't test GPUs at their peak clock speeds because modern GPUs downclock slightly under maximum power draw. OCCT's adaptive approach tests multiple clock speed states, revealing instability that FurMark misses.

---

## 4. 3DMark & Unigine Benchmark Usage for Stability Testing

### 3DMark (UL Benchmarks)

3DMark is the industry standard for gaming performance benchmarking and includes built-in stress tests.

#### Recommended 3DMark Benchmarks (2025+)

| Benchmark | API | What It Tests | Best For |
|---|---|---|---|
| **Speed Way** | DX12 Ultimate | Ray tracing, mesh shaders, DX12 Ultimate features | Modern GPU validation (mandatory for RT-capable cards) |
| **Steel Nomad** | DX12 | Heavy-duty rasterization, non-RT | Cross-platform performance comparisons |
| **Port Royal** | DX12 | Real-time ray tracing | Legacy RT stability check |
| **Time Spy** | DX12 | DX12 raster performance | Historical comparisons |
| **Time Spy Extreme** | DX12 | 4K DX12 raster | Higher-end GPU validation |
| **Fire Strike / Fire Strike Ultra** | DX11 | Legacy DX11 raster | Older hardware only |

#### 3DMark Stress Tests

- Run for **20 minutes** (or 20+ loops depending on the test)
- Results show the **frame rate stability percentage** — the ratio of lowest to highest score
- **97% or higher** = PASS (considered stable)
- Below 90% = thermal throttling or instability likely
- Mobile devices often score lower on stability due to thermal constraints

#### Pro Tips

- Do NOT run a single pass — **loop the stress test** to evaluate heat soak and clock drift
- Ensure the device hasn't been running previous benchmarks before starting (cold start)
- Monitor with HWiNFO or MSI Afterburner during the test
- For modern GPUs, prioritize **Speed Way** and **Steel Nomad** over legacy DX11 tests

### Unigine Benchmarks

**Unigine Superposition** (and the older Heaven/Valley) are free secondary tools using the UNIGINE 2 Engine.

#### Key Features

- SSRTGI (Screen-Space Ray-Traced Global Illumination) dynamic lighting
- GPU temperature and clock monitoring built-in
- Looped stress test mode (Advanced/Pro versions)
- Global leaderboard integration
- Presets: 720p Low, 1080p Medium, 1080p High, 4K Optimized, 8K Optimized

#### How to Test

1. Select preset (e.g., 1080p Extreme or 4K Optimized)
2. Enable looped mode
3. Run for 30+ minutes
4. Watch for artifacts, clock drops, temperature plateaus

#### Interpreting Superposition Results

- **Score comparison** against leaderboards identifies performance deficits
- **Artifacts during test** = VRAM or core instability
- **Clock speed regression** across loops = thermal/power throttling
- **Test crash/reboot** = PSU or VRM limit reached

#### Limitations

- No longer a cutting-edge ray/path-traced workload
- Treat as a **second opinion** rather than the final word
- Use alongside 3DMark for comprehensive validation

---

## 5. HWInfo Sensor Monitoring Guide

### How to Launch

Run HWiNFO64 in **Sensors-only** mode. This opens the sensor status window with real-time readings from every component.

### The Only Metrics That Matter (Gamers & Diagnostics)

#### GPU Metrics

| Sensor Name | What It Tells You | Warning Signs |
|---|---|---|
| **GPU Temperature** | Average die temperature | >85°C sustained under gaming load |
| **GPU Hot Spot / Junction Temperature** | Hottest single point on the die | >100°C = throttling imminent; >105°C = critical |
| **GPU Memory Temperature** | VRAM module temperature | >95°C on GDDR6X = concern |
| **GPU Core Clock (MHz)** | Current GPU core frequency | Drops >200 MHz under sustained load = throttling |
| **GPU Load (%)** | How much of the GPU is utilized | 95-100% = GPU-bound (normal); <80% with low FPS = CPU bottleneck |
| **GPU Memory Used** | Current VRAM allocation | Near 100% = VRAM overflow risk |
| **GPU Board Power Draw (W)** | Real-time power consumption | Way below TDP = GPU not fully utilized |
| **GPU Performance Cap Reason** | WHY the GPU is limiting performance | **Thermal** = overheating; **Power** = power limit hit; **Utilization** = CPU bottleneck |

#### CPU Metrics

| Sensor Name | What It Tells You |
|---|---|
| **CPU Package Temperature** | Overall CPU heat |
| **Per-Core Temperature** | Individual core temps — detects uneven cooling |
| **Per-Core CPU Usage** | The real bottleneck detector — one core at 100% = single-thread limit |
| **CPU Package Power (W)** | Confirms CPU is running at full performance |

### Throttling Indicators (Critical)

HWiNFO exposes **Yes/No** flags for each throttling type:

- **Thermal Throttling: Yes** = Component too hot, reducing performance
- **Power Limit Throttling: Yes** = Power limit (TDP) reached
- **Voltage Limit: Yes** = GPU can't get enough voltage to boost higher

### Bottleneck Diagnosis

| Pattern | Diagnosis |
|---|---|
| GPU at 95-100%, CPU moderate | GPU-bound — normal |
| GPU at 60-80%, one CPU core at 100% | CPU bottleneck |
| GPU at 60-80%, all CPU cores high | Multi-threaded CPU limit |
| Low CPU + low GPU usage | Frame cap active or software issue |
| PerfCap = "Utilization" | CPU bottleneck (GPU not being fed enough work) |

### Customization Tips

- **Drag to rearrange** — put important sensors at the top
- **Set alarms** — define temperature thresholds for alerts
- **Adjust polling rate** — 250ms recommended for smooth data without overhead
- **Log to file** — essential for identifying issues that appear only after extended runtime
- **Hide irrelevant sensors** — right-click to remove clutter

### Temperature Reference Ranges

| Component | Idle | Gaming Load | Stress Test Max |
|---|---|---|---|
| GPU Core | 30-50°C | 65-85°C | 85-90°C |
| GPU Hot Spot | 35-55°C | 80-95°C | 95-105°C |
| GPU Memory (GDDR6X) | 40-55°C | 80-95°C | 95-105°C |
| CPU Package (Desktop) | 30-50°C | 60-85°C | 85-95°C |

---

## 6. MemtestG80 / MATS / NVIDIA Diagnostic Tools

### MemtestG80 / MemtestCL

**MemtestG80** (CUDA-based, NVIDIA only) and **MemtestCL** (OpenCL-based, vendor-agnostic) are software-based testers for detecting "soft errors" in GPU memory or logic.

**Features:**
- Uses proven test patterns (some custom, some based on Memtest86)
- Verifies correct operation of GPU memory and logic
- Detects "silent errors" that may corrupt computation results
- Open source: github.com/ihaque/memtestCL

**Usage:**
```bash
# Basic execution (CUDA version)
./memtestG80

# OpenCL version
./memtestCL
```

### MATS (Memory Automated Test System) & MODS (Modular Diagnostic Software)

MATS and MODS are internal NVIDIA diagnostic tools that have been released to the public. They are the gold standard for diagnosing faulty NVIDIA GPUs.

#### What They Test

| Tool | Purpose |
|---|---|
| **MATS** | Specifically tests VRAM — identifies faulty memory chips down to the individual chip |
| **MODS** | Comprehensive GPU testing — GPU core, VRAM, voltage regulators, PCIe interface |

#### Getting MATS/MODS

The software comes as a bootable Linux image (or FreeDOS variant). Flash it to a USB drive using Rufus or Etcher.

**Required:**
- A CPU with integrated graphics (or a secondary GPU) for display output while testing the target card
- Boot in CSM/Legacy/BIOS mode (not UEFI)

#### Using MATS

**Card with no display output (using iGPU or secondary card):**
```bash
./mods gputest.js -skip_rm_state_init -mfg
./mats -n 1 -e 50
```

**Card with display output:**
```bash
./mats -b 60 -e 70
```
The `-b` flag skips initial memory to avoid conflicts with display routines.

#### Identifying Faulty Memory Banks

MATS generates a `report.txt` file. Example output:
```
Errors found on: D1, C0
```
These correspond to specific physical VRAM chips on the PCB:
- **D1** = specific memory chip position
- **C0** = another position
- **All channels failing** = likely IMC (Integrated Memory Controller) or power issue

#### MODS Test Suite Examples

Edit the `ARGS` file to specify tests:
```
gputest.js
-test 3
-test 18
-test 19
-test 52
-test 111
-test 112
-test 143
-mfg
-null_display
-poll_interrupts
-pstate 0.max
-no_thermal_slowdown
-matsinfo
```

**Key MODS test commands:**
- `mods gputest.js -mfg` — OEM CEM (Component Engineering Manufacturing) test suite
- `mods gputest.js -oqa` — OEM outgoing QA test suite

---

## 7. nvidia-smi Complete Command Reference

### Synopsis
```bash
nvidia-smi [OPTION1 [ARG1]] [OPTION2 [ARG2]] ...
```

### General Options

| Command | Description |
|---|---|
| `nvidia-smi -h` / `--help` | Print usage information |
| `nvidia-smi --version` | Display tool version |
| `nvidia-smi -L` / `--list-gpus` | List all NVIDIA GPUs with UUIDs |

### Query Options

| Command | Description |
|---|---|
| `nvidia-smi -q` / `--query` | Display all GPU info (full attributes) |
| `nvidia-smi -q -i 0` | Query a specific GPU by index |
| `nvidia-smi -q -d TEMPERATURE` | Show only temperature information |
| `nvidia-smi -q -d POWER` | Show only power information |
| `nvidia-smi -q -d ECC` | Show ECC error counts |
| `nvidia-smi -q -d SUPPORTED_CLOCKS` | Show supported GPU clocks |
| `nvidia-smi -q -d MEMORY` | Show memory usage |
| `nvidia-smi -q -d UTILIZATION` | Show utilization percentages |
| `nvidia-smi -q -d PERFORMANCE` | Show performance state (P0-P12) |
| `nvidia-smi -q -l 5` | Query every 5 seconds (loop) |
| `nvidia-smi -f output.txt` | Write output to file |
| `nvidia-smi -x` | XML format output |

### Selective Query Options

| Command | Description |
|---|---|
| `nvidia-smi --query-gpu=name,temperature.gpu,utilization.gpu` | Query specific fields |
| `nvidia-smi --query-gpu=name,power.draw,clocks.current.gpu` | Clocks and power |
| `nvidia-smi --format=csv,noheader --query-gpu=index,name,memory.used,memory.total` | CSV output with specific fields |

**Available query-gpu fields (comma-separated):**
- `index` — GPU index
- `name` — GPU name/product name
- `uuid` — GPU UUID
- `temperature.gpu` — GPU temperature (°C)
- `temperature.memory` — Memory temperature (°C)
- `utilization.gpu` — GPU utilization (%)
- `utilization.memory` — Memory bandwidth utilization (%)
- `memory.total` — Total VRAM (MB)
- `memory.used` — Used VRAM (MB)
- `memory.free` — Free VRAM (MB)
- `power.draw` — Current power draw (W)
- `power.limit` — Power limit (W)
- `clocks.current.graphics` — Current graphics clock (MHz)
- `clocks.current.memory` — Current memory clock (MHz)
- `clocks.current.sm` — Current SM clock (MHz)
- `clocks.max.graphics` — Max graphics clock (MHz)
- `clocks.max.memory` — Max memory clock (MHz)
- `fan.speed` — Fan speed (%)
- `pcie.link.gen.current` — Current PCIe link generation
- `pcie.link.width.current` — Current PCIe link width
- `compute_mode` — Current compute mode
- `driver_version` — Driver version

### Device Modification Options

| Command | Description |
|---|---|
| `nvidia-smi -pm 1` | Enable persistence mode |
| `nvidia-smi -pm 0` | Disable persistence mode |
| `nvidia-smi -c 0` | Set compute mode to DEFAULT |
| `nvidia-smi -c 1` | Set compute mode to EXCLUSIVE_THREAD |
| `nvidia-smi -c 3` | Set compute mode to EXCLUSIVE_PROCESS |
| `nvidia-smi -r` | GPU reset (requires specific support) |
| `nvidia-smi -pl 250` | Set power limit to 250W |
| `nvidia-smi -lgc 1500,1800` | Lock GPU clocks (min,max) |
| `nvidia-smi -rgc` | Reset/Unlock GPU clocks |
| `nvidia-smi -lmc 5001,5001` | Lock memory clocks (min,max) |
| `nvidia-smi -rmc` | Reset memory clocks |
| `nvidia-smi -ac 2500,745` | Set application clocks: mem_clock,graphics_clock |
| `nvidia-smi -rac` | Reset application clocks |
| `nvidia-smi -e 0` | Disable ECC support |
| `nvidia-smi -e 1` | Enable ECC support |
| `nvidia-smi -p <0|1>` | Reset ECC error counts |

### Device Monitoring (dmon)

```bash
nvidia-smi dmon
```

Monitors up to 16 GPUs in real time with concise one-line-per-cycle output.

**Metric selection (`-s` flag):**
| Group | Metrics |
|---|---|
| `p` | Power usage (W) + temperatures (°C) |
| `u` | SM, Memory, Encoder, Decoder, JPEG, OFA utilization (%) |
| `c` | Proc and Mem clocks (MHz) |
| `v` | Power violations (%) + Thermal violations (boolean) |
| `m` | Frame buffer, Bar1, confidential compute memory usage (MB) |
| `e` | ECC errors (single bit, double bit) + PCIe replay errors |
| `t` | PCIe Rx and Tx throughput (MB/s) |

**Examples:**
```bash
nvidia-smi dmon -s puc -i 0  # GPU 0: power, utilization, clocks only
nvidia-smi dmon -s p -d 5    # Power metrics every 5 seconds
nvidia-smi dmon --format=csv # CSV output for scripting
nvidia-smi dmon -o D         # Prepend date (YYYYMMDD)
nvidia-smi dmon -o T         # Prepend time (HH:MM:SS)
```

### Process Monitoring (pmon)

```bash
nvidia-smi pmon
```
Shows per-process GPU usage for up to 16 devices.

### Common One-Liners

```bash
# Basic health check
nvidia-smi

# JSON output for scripting
nvidia-smi --query-gpu=index,name,temperature.gpu,utilization.gpu,memory.used,memory.total --format=csv,noheader

# Periodic monitoring (log every 2 seconds)
nvidia-smi -q -l 2

# Continuous dmon
nvidia-smi dmon -s pucvmet -d 1

# Check process using GPU
nvidia-smi pmon -c 1

# Dump all info for GPU 0 to file
nvidia-smi -q -i 0 -f gpu0_info.txt
```

---

## 8. Windows Performance Monitor GPU Counters

Windows Performance Monitor (PerfMon) exposes raw GPU performance counters through the Windows Graphics Subsystem. These are engine-specific, low-level metrics.

### Enabling GPU Performance Counters

GPU performance counters may not be enabled by default. To enable them:

```
Windows Registry Editor Version 5.00
[HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\GpuEnergyDrv]
"Start"=dword:00000002
```

Restart after making the registry change.

### Adding GPU Counters

1. Press Win+R, type `perfmon`, enter
2. Navigate to **Monitoring Tools > Performance Monitor**
3. Click the green **+** (Add Counters)
4. Find the relevant GPU counter category

### GPU Counter Categories

| Counter Category | What It Measures | Key Counters |
|---|---|---|
| **GPU Engine** | Per-engine utilization | `Utilization Percentage` — per 3D, Copy, Video Decode, Video Encode, Compute |
| **GPU Adapter Memory** | Total VRAM usage per adapter | `Dedicated Usage`, `Shared Usage`, `Total Usage` |
| **GPU Process Memory** | Per-application VRAM consumption | `Dedicated Usage`, `Shared Usage` per process |
| **NVIDIA GPU** (if NVWMI installed) | NVIDIA-specific counters | Temperature, fan speed, clock speeds, power |

### Key GPU Engine Instances

Instance names follow the pattern: `GPU<index>_<phys>|<enginetype>`

- `GPU0_phys|3D` — 3D rendering engine
- `GPU0_phys|Copy` — DMA copy engine
- `GPU0_phys|Video Decode` — Hardware video decoder
- `GPU0_phys|Video Encode` — Hardware video encoder
- `GPU0_phys|Compute` — Compute shader workload

### Creating a Data Collector Set

1. Right-click **Data Collector Sets > User Defined > New > Data Collector Set**
2. Name it (e.g., "GPU Diagnostic Log")
3. Choose **Create manually (Advanced)**
4. Select **Performance Counter**
5. Add counters:
   - `\GPU Engine(*)\Utilization Percentage`
   - `\GPU Process Memory(*)\Dedicated Usage`
   - `\GPU Adapter Memory(*)\Dedicated Usage`
6. Set sample interval (1-5 seconds)
7. Choose output location
8. Click **Finish**

### PowerShell Scripting

```powershell
# Quick counter query
Get-Counter -Counter "\GPU Engine(*)\Utilization Percentage" -MaxSamples 10 -SampleInterval 2

# Continuous monitoring loop
$GPUCounters = "\GPU Engine(*)\Utilization Percentage"
while ($true) {
    $GPUUsage = Get-Counter -Counter $GPUCounters -SampleInterval 1 -MaxSamples 1
    $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Write-Host "$Timestamp - $($GPUUsage.CounterSamples.CookedValue)%"
    Start-Sleep 5
}
```

### When to Use PerfMon vs. Task Manager

| Tool | Best For |
|---|---|
| Task Manager | Quick glance, per-process GPU usage, real-time utilization |
| Performance Monitor | Long-term logging, historical analysis, engine-specific breakdowns |

### Important Notes

- PerfMon values are **engine-specific**, not aggregated
- Admin privileges required for full GPU telemetry access
- WDDM 2.0+ driver required for GPU counters to appear
- Use NVIDIA WMI for additional GPU metrics (temperature, fan, clocks) via PerfMon

---

## 9. Event Viewer GPU-Related Log Analysis

### Primary Log Locations

| Log Path | What to Look For |
|---|---|
| `Windows Logs > System` | Driver errors, TDR events, crashes |
| `Windows Logs > Application` | Application crashes related to graphics |
| `Applications and Services Logs > Microsoft > Windows > Kernel-PnP > Device Configuration` | Device enumeration, driver loading failures |
| `Applications and Services Logs > Microsoft > Windows > Kernel-Power > Diagnostic` | Power-related events, unexpected shutdowns |
| (May exist) `Applications and Services Logs > Microsoft > Windows > GraphicsDrivers` | Graphics driver-specific events |

### Critical GPU Events

**1. Source: `Display` — Event ID: `4101`**

> "Display driver stopped responding and has successfully recovered."

- **This is a TDR (Timeout Detection and Recovery) event**
- The GPU driver briefly crashed and Windows reset it
- **Frequent occurrence = major red flag**
- Causes: unstable overclock, insufficient power, overheating, faulty driver

**2. Source: `nvlddmkm` (NVIDIA) — Event IDs vary**

> NVIDIA display driver encountered a problem.

- Directly related to the NVIDIA GPU driver
- Usually indicates: corrupt driver installation, incompatibility, or instability
- Often accompanied by TDR events

**3. Source: `amdkmdap` (AMD)**

> AMD display kernel driver errors.

- Equivalent to nvlddmkm for AMD GPUs
- Points to driver issues

**4. Source: `Kernel-Power` — Event ID: `41`**

> "The system has rebooted without cleanly shutting down first."

- Unexpected reboot under graphics load = GPU instability or insufficient PSU
- Not exclusively a GPU error, but a common symptom of GPU/PSU problems

**5. Source: `Application Error` — Event ID: `1000` or `1002`**

> "Faulting application name: [GameName.exe], faulting module name: [some_DLL.dll]."

- Game or graphics-intensive application crashed
- Check the `faulting module` — can point to a graphics-related DLL

**6. LiveKernelEvent 141 (or 117)**

- GPU timeout/reset problem (TDR)
- Shows up as freezes, black screens, driver resets
- Often tied to driver crashes

### DXGI Errors

| Error | Meaning |
|---|---|
| `DXGI_ERROR_DEVICE_HUNG` | GPU stopped responding under load |
| `DXGI_ERROR_DEVICE_REMOVED` | GPU was removed or driver crashed |
| `DXGI_ERROR_DEVICE_RESET` | GPU was reset (often TDR-related) |
| `DXGI_ERROR_DRIVER_INTERNAL_ERROR` | Driver-side error |

### Filtering GPU Events

1. Open Event Viewer
2. Navigate to **Windows Logs > System**
3. Click **Filter Current Log** on the right
4. Set source to: `Display`, `nvlddmkm`, `amdkmdap`, `Kernel-Power`
5. Or use PowerShell:
```powershell
Get-WinEvent -LogName System | Where-Object { $_.ProviderName -match "Display|nvlddmkm|amdkmdap|Kernel-Power" } | Format-Table TimeCreated, Id, LevelDisplayName, Message -AutoSize
```

### Troubleshooting from Event Viewer

| Event Pattern | Likely Cause | Action |
|---|---|---|
| Repeated 4101 (TDR) | Unstable OC, overheating, driver issue | Reset to stock, clean drivers, check cooling |
| nvlddmkm errors near TDR events | NVIDIA driver crash | DDU + clean driver install |
| Kernel-Power 41 under GPU load | PSU insufficient or GPU triggering OCP | Test with different PSU or lower power limit |
| Application Error + faulting dll related to graphics | Game/driver incompatibility | Update game, drivers, or Windows |
| LiveKernelEvent 141 under light load | Idle/low-load GPU instability | Disable GPU deep sleep states, check drivers |

---

## 10. BlueScreenView — BSOD Dump Analysis

BlueScreenView (NirSoft) is a free, portable tool that scans minidump files created during BSOD crashes and displays crash information in an easy-to-read table.

### How It Works

BlueScreenView reads kernel-mode memory dumps from `C:\Windows\Minidump` and extracts:

- **Dump filename** and **crash date/time**
- **Bug Check Code** (e.g., `0x00000116`) and **Bug Check String** (e.g., `VIDEO_TDR_FAILURE`)
- **Four parameters** passed to the bug check — useful for advanced analysis
- **Caused By Driver** — the driver or module most likely responsible
- **Full driver stack** at time of crash (lower pane)

### How to Use

1. **Download** from nirsoft.net (no installation required)
2. **Run** `BlueScreenView.exe` — automatically scans the minidump folder
3. **Upper pane:** Lists all crashes chronologically
4. **Lower pane:** Shows all loaded drivers at the time of the selected crash
5. **Pink-highlighted drivers** = addresses found in the crash stack (suspected causes)

### Key Columns (Upper Pane)

| Column | Description |
|---|---|
| Dump File | Minidump filename (e.g., `062125-12345-01.dmp`) |
| Crash Time | Exact date/time of crash |
| Bug Check String | Error name (e.g., `VIDEO_TDR_FAILURE`) |
| Bug Check Code | Hex stop code (e.g., `0x00000116`) |
| Caused By Driver | Most likely culprit driver filename |
| Caused By Address | Memory address of the faulting instruction |

### Important Features

- **View Blue Screen**: Simulates the BSOD screen as it appeared
- **Google Search**: Right-click a crash → "Google Search – Bug Check + Driver"
- **HTML Report**: File → Save Selected Items → HTML Report
- **Command Line**: `BlueScreenView.exe /shtml f:\temp\crashes.html`
- **Advanced Options**: Load dumps from a different folder or remote system
- **Mark Drivers Found In Crash Stack**: Options → Mark Drivers Found In Crash Stack (pink highlighting)

### Common GPU-Related Bug Check Codes

| Bug Check Code | String | Common Cause |
|---|---|---|
| `0x00000116` | `VIDEO_TDR_FAILURE` | GPU driver timeout |
| `0x00000117` | `VIDEO_TDR_TIMEOUT_DETECTED` | GPU not responding in time |
| `0x00000119` | `VIDEO_SCHEDULER_INTERNAL_ERROR` | GPU scheduler failure |
| `0x0000010A` | `VIDEO_DRIVER_CRITICAL_FAILURE` | Critical GPU driver failure |
| `0x00000124` | `WHEA_UNCORRECTABLE_ERROR` | Hardware error (can be GPU/CPU/RAM) |
| `0x000000EA` | `THREAD_STUCK_IN_DEVICE_DRIVER` | GPU stuck processing a command |

### Diagnosis Steps

1. Open BlueScreenView (auto-loads dumps)
2. Sort by Crash Time (most recent first)
3. Select the crash — note **Caused By Driver** and **Bug Check Code**
4. Check lower pane for pink-highlighted drivers
5. Right-click → **Google Search – Bug Check + Driver**
6. If `nvlddmkm.sys` or `atikmdag.sys` is the cause = GPU driver or hardware
7. If `ntoskrnl.exe` is the cause alone = likely hardware (run memory tests and GPU stress tests)

---

## 11. WhoCrashed — Crash Dump Analyzer

WhoCrashed (Resplendence Software) is an automatic crash dump analyzer that identifies drivers or hardware causing system crashes.

### Capabilities

- Analyzes BSOD and unexpected reboot dumps
- Identifies likely culprit driver or hardware failure
- Generates human-readable reports with suggested solutions
- Supports local and remote system analysis (Professional edition)
- Command-line operation for batch/automated analysis

### How to Use

1. **Install** WhoCrashed
2. **Launch** (run as Administrator for full access)
3. Click **Analyze**
4. Wait for dump scanning and analysis to complete
5. Read the generated **Report** view

### Understanding the Report

WhoCrashed provides:
- **On Wed Jun 14 2026, your system crashed** — crash timestamp
- **Bug check code:** with description
- **Probably caused by:** driver or hardware component
- **A troubleshooting suggestion** with contextual links

### Ensuring Crash Dumps Are Enabled

Windows must be configured to create crash dumps:

1. Right-click **This PC** → **Properties** → **Advanced system settings**
2. Under **Startup and Recovery** → **Settings**
3. Ensure **Write debugging information** is set to at least **Small memory dump (256 KB)**
4. Dump location: `%SystemRoot%\Minidump`

### Command-Line Options (Professional)

```bash
# Analyze current system
WhoCrashedEx.exe /analyze

# Analyze remote system
WhoCrashedEx.exe /analyze:SATURN

# Analyze dump directory
WhoCrashedEx.exe /analyzedir:c:\mydumpdir

# Analyze single dump file
WhoCrashedEx.exe /analyzefile:c:\mydumpdir\dumpfile.dmp

# Save report to HTML
WhoCrashedEx.exe /analyzefile:c:\mydumpdir\dumpfile.dmp /outputfile:c:\tmp\DumpReport.htm

# Analyze including subdirectories
WhoCrashedEx.exe /analyzedir:c:\mydumpdir /subdirs
```

### WhoCrashed vs. BlueScreenView

| Tool | Best For |
|---|---|
| BlueScreenView | Quick scanning, seeing all crashes in a table, driver stack analysis |
| WhoCrashed | Readable reports with plain-English explanations, automated analysis, remote systems |

### Important Notes

- WhoCrashed analyzes **system-level** crashes (BSODs, unexpected restarts), not application crashes
- If dumps aren't being created, verify the paging file is large enough and dump settings are correct
- Always pair crash analysis with stress testing to reproduce the failure

---

## 12. GPU Stress Test Best Practices

### Before You Start

1. **Reset to stock** — Remove all overclocks, undervolts, and custom fan curves before establishing a baseline
2. **Close background apps** — Browser tabs, overlays, background processes all affect results
3. **Update drivers** — Use the latest WHQL driver for your GPU
4. **Check airflow** — Clean dust filters, ensure case fans are working
5. **Run monitoring** — Have HWiNFO64, GPU-Z, or MSI Afterburner running and logging
6. **Verify PSU capacity** — Peak GPU+CPU draw must be within PSU limits

### What to Monitor (Minimum)

| Metric | Why |
|---|---|
| GPU Core Temperature | Detects thermal issues |
| GPU Hotspot/Junction | Real throttling trigger on modern cards |
| GPU Memory Temperature | VRAM health (critical for GDDR6X) |
| GPU Core Clock | Detects throttling |
| GPU Power Draw | Confirms full utilization |
| Fan Speed (%) | Verifies cooling system response |
| VRAM Usage | Detects overflow |
| Performance Cap Reason | Tells you WHY the GPU is limiting itself |

### Test Duration Guidelines

| Purpose | Duration | Tool |
|---|---|---|
| Quick smoke test (driver change) | 5-10 min | GPU-Z render test, FurMark |
| Thermal validation | 15-30 min | FurMark, OCCT 3D Standard |
| Overclock stability | 30-60 min | 3DMark loop, OCCT Adaptive |
| Used GPU purchase validation | 2-8 hours | OCCT Combined, 3DMark loop |
| VRAM validation | 30-60 min | OCCT VRAM test, MemtestCL |
| Power supply test | 10-20 min | OCCT Power test |

### The Validation Gauntlet (Recommended Order)

1. **Stock baseline** with GPU-Z & HWiNFO logging
2. **5-min OCCT 3D Adaptive** — quick stability check
3. **10-min FurMark** — thermal/power sanity check (you want to see: stable clock, plateauing temps, clean rendering)
4. **20-min 3DMark Stress Test** (Speed Way or Steel Nomad) — clock drift and heat soak check
5. **Real game testing** — 30-60 min of your most demanding game
6. **If overclocking:** Loop steps 2-5 at each clock increment (25-50 MHz steps)

### Common Mistakes

- **Running FurMark alone** — FurMark-stable doesn't mean game-stable
- **Skipping the baseline** — without stock data, you can't tell what changed
- **One-pass validation** — heat soak takes time; a single pass means nothing
- **Testing without monitoring** — you won't catch gradual throttling without logging
- **Ignoring hotspot temps** — core temp can look fine while hotspot is critical
- **Changing multiple variables** — always test one change at a time

---

## 13. How to Properly Test GPU Over Long Periods

Long-duration testing (burn-in) is for validating used GPU purchases, overclock stability, and finding intermittent faults.

### Long-Test Protocol

#### Phase 1: Initial Validation (1-2 hours)

1. Start with HWiNFO64 logging enabled (200ms polling)
2. Run OCCT **3D Adaptive** for 30 minutes
3. Run OCCT **VRAM Test** at 95-100% memory load for 30 minutes
4. Check logs for: max temps, min clocks, power draw, error count
5. If any errors appear at this stage = immediate fail

#### Phase 2: Combined Load (2-4 hours)

1. Run OCCT **Power Test** (CPU + GPU + VRAM simultaneously) for 1-2 hours
2. This tests PSU capacity, VRM cooling, and system-level thermal interaction
3. Watch for: voltage drops, spontaneous shutdowns, thermal runaway

#### Phase 3: Extended Stability (4-8 hours)

1. Loop 3DMark (Speed Way or Time Spy Stress Test) continuously
2. Alternatively, loop Unigine Superposition
3. Check **frame rate stability %** — should remain above 97%
4. Monitor for **clock drift** — clocks should not progressively decrease

#### Phase 4: Real-World Validation (2+ hours)

1. Play the most demanding game you own for 2+ hours
2. Alternatively, run a GPU compute workload (render, encode, train)
3. This catches instability that synthetic tests miss

### Burn-In Success Criteria

| Metric | Pass | Fail |
|---|---|---|
| Temperature trend | Plateaus at safe level | Keeps climbing |
| Core clock | Stable (±50 MHz) | Progressive drop >200 MHz |
| Frame rate stability | >97% | <95% |
| Errors (any test) | 0 | 1+ |
| Crashes/reboots | 0 | 1 |
| Artifacts | None | Any |
| Power draw | Stable near TDP | Sudden drops |

### When to Stop Immediately

- Hotspot > 105°C
- Burning smell from PC
- Visible artifacts on screen
- Fan failure (0 RPM at high temp)
- System shutdown or reboot
- Smoke (any color)

---

## 14. Signs of GPU Artifacts & What They Mean

### Artifact Classification

| Type | Visual Appearance | Most Likely Cause | Severity |
|---|---|---|---|
| **Pixel blocks / colored squares** | Small bright green, pink, or white squares scattered across display | VRAM instability or driver issue | Medium |
| **Checkerboard patterns** | Alternating square patterns covering large screen areas | VRAM failure, GPU core damage | Critical |
| **Texture corruption** | Missing textures, distorted surfaces, "hall of mirrors" | VRAM addressing issue, shader core failure | High |
| **Geometric artifacts** | Stretched polygons, spikes jutting from models, broken geometry | GPU core/shader hardware failure | Critical |
| **Screen flickering** | Entire display or sections flash on/off rapidly | Driver issue, loose cable, failing display output | Low-Medium |
| **"Space invaders"** | Small pixelated blocks in repeating patterns | VRAM chip failure (classic symptom) | Critical |
| **Vertical lines / horizontal bars** | Fixed lines across screen regardless of content | Display connector, VRAM, or GPU core failure | High |
| **Color distortion** | Incorrect/psychedelic colors | VRAM data corruption | Medium |
| **Driver resets (TDR)** | Screen goes black then returns | Driver crash from instability, heat, or power | Medium |

### Location-Based Diagnosis

| When Artifacts Appear | Likely Cause |
|---|---|
| **Before Windows loads** (BIOS/boot screen) | Hardware failure (GPU core or VRAM) — NOT driver |
| **Only in one specific game** | Game bug, shader compilation issue, driver interaction |
| **Across multiple games & applications** | VRAM or GPU core failure |
| **Only when GPU is hot** | Thermal-related VRAM/core instability |
| **Only under heavy load** | Power delivery, VRAM, or overclock instability |
| **Only on desktop / light load** | Idle-state instability, driver issue |
| **After driver update** | Driver bug or incompatibility |
| **After overclock** | Unstable overclock (back off immediately) |

### Diagnosis Steps

1. **Isolate the cable** — swap cable and port (HDMI vs DP). Cable issues mimic VRAM failure
2. **Test another monitor** — rule out display panel failure
3. **Check at BIOS/UEFI** — artifacts before Windows = near-certain hardware failure
4. **Reset to stock clocks** — rule out overclock instability
5. **DDU + clean driver install** — rule out software corruption
6. **Run VRAM-specific test** — OCCT VRAM test, MATS, or MemtestCL
7. **Underclock VRAM** — if artifacts reduce/disappear, VRAM is the likely culprit
8. **Check temperatures** — use HWiNFO to log hotspot and memory temps

### Urgency Levels

**Green (monitor):** Rare flicker, artifacts only in one game post-patch
- Steps: Update drivers, verify game files, check cable

**Yellow (act soon):** Recurring artifacts across apps, under load
- Steps: DDU drivers, verify temps, underclock, run memory tests

**Red (stop using):** Artifacts at boot, persistent checkerboard, burning smell
- Steps: Stop use immediately, back up data, prepare for RMA or repair

---

## 15. Temperature Monitoring & Safe Ranges for RTX 4050 Mobile

### RTX 4050 Laptop Overview

The RTX 4050 Mobile (Ada Lovelace) has a configurable TGP of **35W to 115W** (+ 25W Dynamic Boost). The actual sustained power depends on the laptop manufacturer's cooling solution and firmware settings.

### Safe Temperature Ranges

| Condition | GPU Core Temp | GPU Hotspot/Junction Temp | Status |
|---|---|---|---|
| Idle / Desktop | 30-50°C | 35-55°C | Normal |
| Light gaming / Web | 50-65°C | 60-75°C | Normal |
| Gaming (sustained) | 65-82°C | 75-90°C | Normal range |
| Gaming (warm) | 82-87°C | 90-95°C | Acceptable but warm |
| Heavy stress test | 85-90°C | 95-100°C | Monitor carefully |
| **Throttling threshold** | ~87°C (typical) | ~95-100°C | Performance degradation begins |
| **Critical limit** | >90°C sustained | >100°C sustained | Stop immediately |

### Factors Affecting RTX 4050 Mobile Temps

| Factor | Impact |
|---|---|
| **TGP configuration** | A 115W config runs significantly hotter than a 35W config |
| **Chassis design** | Dual-fan + multiple heat pipes = better; single-fan = throttling |
| **Ambient temperature** | Every 1°C ambient increase = ~1-2°C GPU temp increase |
| **Surface/ventilation** | Laptop on soft surfaces (bed, lap) = +10-15°C |
| **Dust accumulation** | Can add +5-10°C over 6-12 months |
| **Thermal paste age** | Degrades over 1-2 years, increasing temps by 3-8°C |

### Best Laptop Thermal Performances (RTX 4050)

Based on real-world testing:

| Laptop Model | TGP | Sustained GPU Temp (Gaming) | Thermal Rating |
|---|---|---|---|
| ASUS TUF A15 | ~80-115W | 78-82°C | Excellent |
| Lenovo Legion 5 | ~95-115W | 80-85°C | Good |
| Dell G15 | ~60-85W | 80-85°C | Average |
| HP Victus 15 | ~65-95W | 85-92°C | Below Average |
| MSI Cyborg 15 | ~45-75W | 85-88°C+ (throttles) | Weak |

### Signs of Thermal Throttling on RTX 4050 Mobile

- GPU clock drops >200 MHz from boost after 5-15 minutes of gaming
- Frame rate drops sharply after initial high performance
- Hotspot temperature >95-100°C
- Fan at 100% RPM but temperature still climbing
- PerfCap Reason in HWiNFO shows "Thermal" or "Power"

### Cooling Optimization for RTX 4050 Laptops

1. **Elevate the laptop** — use a stand or cooling pad (adds 3-5°C improvement)
2. **Clean fans** — compressed air every 3-6 months
3. **Undervolt** — reduce CPU voltage via ThrottleStop or Ryzen Controller (-80mV can lower GPU temps by ~4°C)
4. **Lower TGP** — use NVIDIA Control Panel or Vantage to limit max power
5. **Raise fan speed** — use custom fan curve via MSI Afterburner or OEM software
6. **Improve airflow** — ensure intake vents aren't blocked
7. **Replace thermal paste** — after 1-2 years, stock paste degrades

### When to Be Concerned

| Observation | Action |
|---|---|
| Idle temp >60°C | Check background processes, clean fans |
| Gaming temp >87°C consistently | Improve cooling, check thermal paste |
| Hotspot >100°C under gaming | Stop game, immediate cooling investigation |
| Thermal throttling within 5 min of gaming | PSU/cooling bottleneck — reduce TGP or improve cooling |
| Sudden increase of 10°C+ from previous baseline | Clean dust, check fan operation, re-paste |

---

## Appendix: Quick Reference Tool Selection

| Task | Recommended Tool(s) |
|---|---|
| GPU specifications & real-time monitoring | GPU-Z |
| Full sensor logging & bottleneck analysis | HWiNFO64 |
| Maximum thermal stress | FurMark (10-30 min only) |
| Comprehensive stability testing | OCCT (3D Adaptive + VRAM + Power) |
| Gaming performance & looped stability | 3DMark (Speed Way, Steel Nomad) |
| Secondary bench & artifact check | Unigine Superposition |
| VRAM failure diagnosis | MATS/MODS (NVIDIA), OCCT VRAM, MemtestCL |
| Quick GPU health check (CLI) | nvidia-smi -q -l 5 |
| BSOD crash dump analysis | BlueScreenView (quick) / WhoCrashed (detailed) |
| GPU driver crash/TDR analysis | Event Viewer (Display/4101, nvlddmkm) |
| Performance logging over time | Windows Performance Monitor |
| OS-level GPU utilization | Task Manager (Performance tab) |
| Per-process GPU usage | Task Manager (Details tab) |

---

*Document compiled June 2026. GPU tools and versions evolve rapidly — always check the official vendor site for the latest version.*
