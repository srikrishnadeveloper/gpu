# Laptop GPU Power Delivery: A Comprehensive Technical Guide

## 1. How Laptop GPU Power Delivery Works (VRM, Phases, Controllers)

Laptop GPU power delivery relies on a **Voltage Regulator Module (VRM)** — a multi-stage buck converter that steps the system's ~19V DC input (from the AC adapter) down to the low voltages required by the GPU core (~0.7–1.2V), memory (~1.35V for GDDR6), and auxiliary rails.

### VRM Architecture

A VRM consists of three main component groups:

- **PWM Controller** — The "brain" that regulates output voltage by modulating the duty cycle of MOSFET switching. Common laptop GPU controllers include the Onsemi NCP81610 (up to 8 phases), NCP81276 (up to 4 phases), and Infineon XDPE1A2G7B (up to 16 phases, dual loop). These controllers communicate with the GPU via **PWM_VID** (a variable-frequency pulse train that encodes the target voltage) and often an I2C bus for configuration and telemetry.

- **Power Stages (MOSFETs + Drivers)** — Each phase uses a high-side and low-side MOSFET (or a single integrated DrMOS/power stage package) to switch current through the output inductor. Modern laptop GPUs use integrated power stages like the Vishay SIC634 or Onsemi NCP303150, which combine the driver, high-side, and low-side FETs into one package for space efficiency.

- **Output Inductors (coils) and Capacitors** — Each phase has a power inductor (typically 0.1–0.47 µH) that stores energy during the switching cycle, plus output capacitors (MLCCs and polymer tantalum caps) that filter ripple voltage to within ±10–20 mV of the target.

### Multi-Phase Operation

Multiple phases are interleaved so that while one phase is in its "off" period, another is delivering current. This reduces output ripple, spreads thermal load, and allows the use of smaller components. When load is light, the controller may **phase-shed** (disable unneeded phases) via the PSI (Power Saving Interface) to improve efficiency.

### VRM Protections

Modern PWM controllers include:
- **UVP (Under-Voltage Protection)** — Shuts down if output drops below threshold
- **OVP (Over-Voltage Protection)** — Shuts down if output exceeds safe level
- **OCP (Over-Current Protection)** — Per-phase or total current limiting
- **Thermal Shutdown** — Controller or power stage temperature monitoring

---

## 2. Common Power-Related Causes of Code 43

Code 43 in Windows Device Manager ("Windows has stopped this device because it has reported problems") is a generic error, but when related to laptop GPUs, power delivery issues are a frequent root cause.

### Power-Related Code 43 Triggers

- **Missing GPU Core Voltage (VGPU)** — If the VRM fails to produce the GPU core voltage (0.7–1.2V) during boot, the GPU fails initialization and the driver reports Code 43. This is often seen as "VBIOS Version: Unknown" in GPU-Z when Code 43 is active.

- **Embedded Controller (EC) Power Handoff Failure** — The EC manages dGPU power state transitions. If the EC "hangs" in a specific power state or fails to hand control to the NVIDIA driver on reboot, Code 43 results. This is reproducible on cold boots and often temporarily fixed by disabling/re-enabling the device in Device Manager.

- **Missing Auxiliary Rails** — Rails like +1.8V, PEX, or +1.35V memory power may be absent or out of spec, preventing the GPU from completing its power-up sequence.

- **Power State Transition Failures (D3)** — Some RTX 50-series laptops crash during D3 power state transitions (sleep/wake), producing Code 43 + bugcheck 0x117/0x116. This is tied to the GPU firmware failing to complete object destruction sequences during Modern Standby coordination.

- **Voltage Droop Under Load** — Insufficient power delivery causes the GPU to drop below its minimum operating voltage, triggering a hardware fault that the driver cannot recover from.

- **Battery-Related Power Capping** — A faulty or degraded battery can cause the system firmware to limit GPU power, leading to initialization failures on reboot (see Section 4).

### Diagnosis Tips
- Check if disabling/re-enabling the device in Device Manager temporarily resolves it → likely power sequencing or EC initialization issue
- Check if VBIOS version shows as "Unknown" in GPU-Z → likely GPU not receiving power during boot
- Check if issue is reproducible on cold boot but not warm reboot → likely EC or capacitor charge issue

---

## 3. How to Test Laptop AC Adapter Output

### Required Tool
- Digital multimeter (set to DC voltage mode, 20V or higher range)

### Procedure

1. **Read the adapter label** — Find the OUTPUT specification (e.g., "19.5V === 3.34A" or "20V === 6A"). This is your target voltage.

2. **Set up the multimeter** — Black probe into COM port, red probe into VΩmA port. Set dial to DC voltage (marked V⎓ or DCV). If not autoranging, select a range higher than the adapter's rated voltage (e.g., 20V or 200V).

3. **Test under no-load** — Plug the AC adapter into a wall outlet but do NOT connect it to the laptop. This is safer and isolates the adapter.

4. **Probe the connector** — Touch the red probe to the **center pin** (inner conductor) and the black probe to the **outer barrel** (outer conductor). Do NOT probe the center data pin (if present) — that communicates the adapter wattage rating to the EC, not the power voltage.

5. **Read the voltage** — Compare to the label specification:
   - Within ±0.3V of rated voltage → adapter is likely good
   - Significantly lower (e.g., 12V on a 19.5V adapter) → adapter is faulty
   - Fluctuating or zero → adapter is faulty

### Important Notes
- Testing under **no-load** is the standard approach. Some adapters may show slightly higher voltage when unloaded (e.g., 20.2V for a 19.5V-rated adapter), which is normal.
- If voltage is correct at no-load but the laptop still exhibits power issues, the adapter may be **drooping under load** — this requires testing with a load or substituting a known-good adapter.
- The center data pin (often used for adapter identification) should not be probed for voltage — it carries a digital signal, not power.

---

## 4. Battery Health and GPU Stability Relationship

A degraded or faulty battery directly affects GPU stability and performance — even when the laptop is plugged into AC power.

### How It Works

Many laptop systems use a **shared power path**: the AC adapter and battery can supply power simultaneously during peak demands. When the battery is healthy, it acts as a buffer during transient spikes. When the battery is degraded:
- The system loses this buffer capacity
- The Embedded Controller (EC) detects the battery cannot support peak loads
- The firmware proactively **downclocks the GPU** to prevent crashes

### Documented Effects

- **HP OMEN laptops** with a faulty or missing battery have been observed dropping GPU clocks from 1447 MHz to 164 MHz when on AC power, because the firmware throttles the dGPU to prevent power-related instability.

- **ASUS ROG Strix G16 (BIOS 3.10)** exhibits instant shutdown on game launch when the battery charge limit is set to 80% (battery not actively charging). With the battery actively charging, the power spike is absorbed. This is a firmware EC power routing bug.

- **Tom's Hardware research** indicates laptops with dying batteries can see FPS drops of up to 40% in graphically intensive games, as the system prioritizes longevity over performance.

### Warning Signs
- Games run better on battery than on AC (inverse of expected behavior)
- Sudden shutdowns when GPU load ramps up, while AC is connected
- GPU clock speeds drop drastically when battery is <100% charge
- GPU works normally after battery replacement

### Recommendation
Replace a degraded battery even if the laptop is used primarily on AC power. A healthy battery is required for full GPU performance on most modern gaming laptops.

---

## 5. How to Check GPU Voltage with Monitoring Tools

### Software Options

| Tool | Capabilities | Platform |
|------|-------------|----------|
| **HWiNFO64** | GPU core voltage, memory voltage, 12V input rail, per-pin current (RTX 40/50 series), PCIe 12V rail, Vdroop tracking | Windows |
| **GPU-Z** | GPU core voltage, 12V PCIe input, VBIOS info, sensor logging | Windows |
| **HWMonitor** | GPU core voltage, 12V rail, temperature, power draw | Windows |
| **MSI Afterburner** | GPU voltage monitoring (requires unlocking in settings), voltage/frequency curve editor, OSD display | Windows |
| **NVIDIA-SMI** | Power draw, Pstate, voltage (Linux/Windows) | Cross-platform |

### What to Look For

- **GPU Core Voltage (VGPU/VDDC)** — Typically 0.7–0.95V at idle, up to 1.0–1.2V under load depending on GPU generation. RTX 4050 mobile is typically capped around 0.925V stock (reliability voltage limit).

- **PCIe 12V Input Rail** — Should read 12.0–12.2V at idle. Under load, some sag to 11.8–11.9V is within ATX spec. Sustained drops below 11.7V may indicate power delivery issues.

- **Memory Voltage** — GDDR6 typically runs at 1.35V. Check with HWiNFO's GPU memory voltage sensor.

- **+12V Vdroop** — Compare idle vs. loaded voltage. A drop >0.3V under sustained load suggests the power delivery system is marginal.

### Unlocking Voltage Monitoring in MSI Afterburner

1. Open MSI Afterburner settings > General tab
2. Check "Unlock voltage control" and "Unlock voltage monitoring"
3. Restart MSI Afterburner
4. Voltage readings will now appear in the OSD and monitoring graphs

### RTX 4050/4060/4070 Mobile Voltage Limit Note

NVIDIA applies a **Reliability Voltage Limit** on RTX 4050/60/70 mobile GPUs (not present on 4080/4090) that caps core voltage to approximately 0.925V at stock. This prevents these GPUs from reaching their maximum power target (e.g., 140W sustained), keeping them around 80–110W in many workloads. This is a firmware/VBIOS limitation, not a hardware failure.

---

## 6. Signs of VRM Failure

### Physical Signs
- **Burning smell** — A distinctive acrid odor from the GPU area, indicating a MOSFET or capacitor has failed catastrophically
- **Visible charring or discoloration** — Dark spots, bubbles, or discolored PCB around power stages
- **Bulging/dimpled capacitors** — Top of electrolytic capacitors bulges outward or shows venting marks
- **Cracked inductor cores** — Ferrite cores of power inductors may crack, especially after physical shock or repeated thermal stress

### Electrical Signs
- **No voltage on GPU coils** — Measuring near-zero volts on the output inductors when the GPU should be active
- **Short circuit on power rail** — Very low resistance (<10Ω) between a power rail and ground
- **Coil not warming up** — During operation, one phase's inductor remains cold while others are warm, indicating that phase is not switching
- **Excessive heat around VRM** — An area near the MOSFETs or controller that is significantly hotter than adjacent areas, even at idle

### Audible Signs
- **Coil whine** — A high-pitched squealing or buzzing sound from the inductors. While moderate coil whine is normal (caused by magnetostriction in the ferrite core at switching frequency), loud or new-onset whine combined with instability may indicate a failing phase.
- **Clicking or ticking** — May indicate arcing across a failing component.

### Behavioral Signs
- GPU works at idle but crashes immediately under load
- System shuts down within seconds of GPU initialization
- GPU fails initialization randomly (sometimes works, sometimes doesn't)
- Code 43 that appears/disappears with physical pressure on the board (suggests cracked solder joints on VRM components)

---

## 7. How to Use a Multimeter to Test GPU Power Rails

### Safety Precautions
- Always disconnect the battery and AC power before measuring resistance
- Use the ground screw hole on the motherboard edge or a large ground plane as your reference point
- Never probe between two power rails — always measure rail to ground

### Resistance Testing (Board Unpowered)

1. **Set multimeter to resistance (Ω) mode**, lowest range (200Ω or autoranging).

2. **Identify the coils (inductors)** — These are the small, typically gray or black square blocks near the GPU, arranged in a row. Each coil corresponds to one VRM phase.

3. **Measure resistance to ground** — Place black probe on a ground point, red probe on each coil terminal:
   - **GPU Core coils (VGPU)** — Expect very low resistance, typically 0.3–5Ω. Modern GPUs have such low resistance that many meters beep continuity on this rail. Do NOT assume a short — check against known values for your specific GPU.
   - **Memory coils (VMem)** — GDDR6 memory rail is typically higher, around 10–100Ω to ground.
   - **Auxiliary rails (1.8V, PEX)** — Typically 100Ω to several kΩ.
   - **12V input** — Should read several kΩ to ground. A reading of <50Ω suggests a short on the 12V rail.

4. **Identifying a short** — A reading of near-zero ohms (0.0–0.3Ω) with a solid beep on continuity mode, confirmed with a low-ohm scale, indicates a shorted rail.

### Voltage Testing (Board Powered)

1. **Set multimeter to DC voltage** (20V range).

2. **Establish ground** — Clip black probe to a ground point (screw hole, shield ground, or negative terminal of a bulk cap).

3. **Test input stage**:
   - DC jack pin to ground: Should read adapter voltage (19–20V)
   - After protection MOSFETs: Should also show 19–20V

4. **Test standby rails**:
   - +3VALW: 3.3V (±5%)
   - +5VALW: 5.0V (±5%)

5. **Test GPU VRM output (coils)** :
   - Red probe on the coil terminal (not the board pad — measure the metal terminal of the inductor)
   - GPU core voltage: 0.7–1.2V (varies by GPU state; 0V if GPU is powered off, ~0.8V at idle, ~0.9–1.05V under load)
   - GPU memory voltage: ~1.35V for GDDR6 (present even if GPU appears idle, as long as dGPU is powered)

6. **Test enable signals** — Find the EN (enable) pin of the PWM controller. It should read 1.8–3.3V when the system requests GPU power. If the enable pin has voltage but the output coils do not, the controller may be faulty.

---

## 8. Typical Voltage Values for RTX 4050 Core and Memory

### RTX 4050 Laptop GPU (AD107, GN21-X2)

| Parameter | Typical Value | Notes |
|-----------|--------------|-------|
| **GPU Core Voltage (Idle)** | ~0.7–0.75V | When dGPU is in low-power state (P8/P2) |
| **GPU Core Voltage (Load)** | ~0.85–0.925V | Capped by NVIDIA Reliability Voltage Limit |
| **Memory Voltage (VMem)** | ~1.35V | Standard for GDDR6 |
| **Memory Voltage (VDDQ)** | ~1.2–1.35V | May vary by OEM design |
| **12V PCIe Input** | 12.0–12.2V idle, 11.8–12.0V load | Measured at PCIe slot |
| **PEX (PCIe PHY) Voltage** | ~1.8V | Always-on auxiliary rail |
| **TGP Range** | 35–115W (+25W Dynamic Boost) | Max effective ~90–92W in gaming |
| **VBIOS Voltage Limit** | 0.925V (stock), 0.975–0.985V (later revisions) | Hardware/firmware enforced |

### RTX 4050 Power Scaling

Based on Notebookcheck testing, the RTX 4050 reaches its practical gaming performance ceiling at approximately **90–92W**:
- 35W: ~61 FPS (Witcher 3 Ultra)
- 50W: ~73 FPS
- 65W: ~80 FPS
- 80W: ~86 FPS
- 100W: ~89 FPS
- 115W: ~89 FPS

Beyond ~90W, the voltage limit prevents the GPU from drawing additional power in real-world gaming, so higher TGP bins yield diminishing returns.

---

## 9. Power Stage (MOSFET) Failure Symptoms and Testing

### Failure Modes

1. **Short-circuit failure** — The most common. A MOSFET fails with its drain-source path shorted, connecting the input voltage (e.g., 19V or 12V) directly to the output rail. This usually destroys the GPU core or memory and may cause the system to shut down immediately (overcurrent protection) or fail to boot.

2. **Open-circuit failure** — The MOSFET stops switching entirely. The affected phase delivers no current, placing the full load on the remaining phases. This causes:
   - Uneven heating (one coil cold, others hot)
   - VRM efficiency loss and excess heat
   - Instability under load, but the GPU may work at idle

3. **Gate driver failure** — The MOSFET itself is healthy, but the driver cannot turn it on/off. Results in a phase that never switches (cold coil) or switches erratically.

### Physical Signs of MOSFET Failure
- **Bubbling or dimpling** on the top surface of the MOSFET package
- **Visible crack** in the package
- **Burned or discolored** PCB directly underneath the MOSFET
- **Solder ball** between adjacent pins (causes short)

### Testing MOSFETs

1. **Diode mode test (board unpowered)** :
   - Set multimeter to diode mode
   - Measure between drain and source of each MOSFET
   - A healthy MOSFET should show a diode drop (~0.4–0.6V) in one direction and open (OL) in the other
   - A reading of near-zero in both directions = shorted

2. **Resistance test**:
   - Measure from the output coil to ground
   - If one coil reads significantly lower resistance than the others in the same group, that phase may have a shorted MOSFET

### Repeated MOSFET Failure

If the same MOSFET fails repeatedly after replacement:
- Check the **current sense circuit** (gate resistors, sense resistors) — damaged feedback causes the controller to overdrive the MOSFET
- Replace the **PWM controller** and MOSFET driver together — the controller may be damaged and over-stressing new parts
- Check for a **shorted downstream load** (GPU core or memory) that draws excessive current

---

## 10. How Dynamic Boost Works and Power Budgeting

### Concept

Dynamic Boost is NVIDIA's system-wide power controller that **shifts power between the CPU and GPU** dynamically based on workload, staying within the laptop's combined thermal and electrical budget.

### How It Works

1. **Total Power Budget** — The system firmware (SBIOS) defines a maximum total power limit for the CPU + GPU combined (e.g., 115W total: 35W CPU + 80W GPU).

2. **AI-Powered Allocation (Dynamic Boost 2.0)** — An AI network analyzes workload in real-time and allocates power to CPU, GPU, and GPU memory where it provides the most performance benefit. On Ampere GPUs and newer, this allocation can change frame-to-frame.

3. **CPU Throttling** — When Dynamic Boost is active and the GPU needs more power, the NVIDIA driver requests the CPUFreq governor to lower CPU clock speeds via `scaling_max_freq`, freeing up thermal/power headroom for the GPU.

4. **Typical Uplift** — Dynamic Boost typically adds ~15W to the GPU budget. For example, an RTX 2080 Super Max-Q went from 80W (Dynamic Boost off) to 95W (Dynamic Boost on), while the CPU dropped from ~45W to ~20W during gaming.

### Requirements
- Notebook form factor
- Ampere GPU or newer
- Intel CometLake+ or AMD Renoir/Cezanne/Rembrandt+ CPU
- SBIOS support
- AC power (Dynamic Boost is disabled on battery)

### When Dynamic Boost Is Inactive
- System running on battery (preserves battery life)
- Low battery charge level
- SBIOS disables it due to thermal conditions
- Workload not GPU-bound

### Impact on Power Budgeting

Dynamic Boost means the "TGP" number on a laptop spec sheet is not absolute. A 140W-rated RTX 4070 may include up to 25W of Dynamic Boost — but that 25W must come from the CPU's budget. If the CPU is also under heavy load, the GPU may not reach its full TGP, and vice versa.

---

## 11. Thermal Throttle vs Power Throttle

| Feature | Thermal Throttle | Power Throttle |
|---------|-----------------|----------------|
| **Trigger** | GPU temperature reaches a threshold (typically 83–87°C core, 90–105°C hotspot) | GPU power draw hits the TGP/TDP limit, or the total system power budget is exceeded |
| **Behavior** | Clocks drop to reduce heat generation. The GPU may oscillate around the temperature limit (thermal "sawtooth"). | Clocks are capped at a level that keeps power consumption within the limit. The voltage-frequency curve is followed down to stay under the power ceiling. |
| **Primary Sensor** | GPU temperature, hotspot temperature, memory junction temperature | GPU power draw (W), total system power |
| **HWiNFO Indicator** | "Thermal Throttling" = Yes, GPU temperature near Tmax | "Power Limit" = Yes, GPU power near TGP ceiling |
| **Often Confused With** | Power throttle (both reduce clocks) | Thermal throttle (both reduce clocks) |
| **Typical Cause** | Clogged cooling, dried thermal paste, high ambient, fan failure | Undersized adapter, degraded battery, low TGP bin, Dynamic Boost reversal |
| **Fixes** | Clean cooling system, replace thermal paste, improve airflow | Replace adapter/battery, raise power limit (if unlocked), undervolt GPU |

### How to Distinguish Them

1. **Monitor both temperature and power** in HWiNFO64 simultaneously.
2. If temperature is at 86°C and clocks drop → **thermal throttle**.
3. If temperature is 70°C but power is at the TGP limit and clocks drop → **power throttle**.
4. If both are at their limits → **both active simultaneously**.

### NVIDIA Throttle Indicator in HWiNFO

HWiNFO exposes several throttle reason flags for NVIDIA GPUs:
- **Power Limit** — GPU has hit its power ceiling
- **Thermal Limit** — GPU has hit its temperature ceiling
- **Reliability Voltage Limit** (RTX 40-series mobile) — Voltage capped by NVIDIA's firmware limit (~0.925V on 4050/60/70)
- **Operating Voltage Limit** — Maximum voltage attained by the V/F curve

---

## 12. Power Limit Adjustment and Its Effects

### Tools
- **MSI Afterburner** — Power Limit slider (0–100%+)
- **NVIDIA App** — Automatic tuning
- **VBIOS flashing** — Requires modified or higher-TGP VBIOS from TechPowerUp database

### What Power Limit Does

The Power Limit slider controls the maximum power the GPU is allowed to draw (within the VBIOS-defined ceiling). Moving it:
- **Up** (+10–20%) — Allows higher sustained clocks if thermals permit. Often provides marginal gains on laptops due to thermal constraints. Increases fan noise and heat.
- **Down** (50–80%) — Reduces power consumption and heat. Useful for extending battery life or reducing fan noise in less demanding games.

### Power Limit vs. Undervolt

These are frequently confused but are different controls:
- **Lowering Power Limit** = Capping total board power. The GPU will run at whatever voltage/frequency fits within that cap.
- **Undervolting** = Reducing voltage for a given frequency. This reduces power at the same clock speed, potentially allowing higher clocks within the same power budget.

### Effects on Laptop GPUs

- **RTX 4050/60/70 mobile**: Raising the power limit often shows **limited benefit** because the Reliability Voltage Limit (~0.925V) prevents the GPU from using the additional power budget. The GPU hits the voltage ceiling before the power ceiling. A higher power limit may only help in GPU-bound scenarios where the voltage limit was not already the bottleneck.

- **RTX 4080/90 mobile**: These are not subject to the same voltage limit and can benefit from a higher power limit if thermals allow.

### Risks
- **Voided warranty** — Especially with VBIOS flashing
- **Thermal damage** — Increased power = increased heat. If the cooling cannot handle it, component lifespan decreases
- **Stability issues** — Pushing too far can cause driver crashes or system shutdowns
- **Power adapter overload** — If the adapter cannot supply the increased draw, the battery may drain even while plugged in, or the system may shut down

---

## 13. How to Identify if Issue Is Power-Related vs GPU Core Related

### Diagnostic Decision Tree

| Observation | Likely Power Related | Likely GPU Core Related |
|------------|---------------------|------------------------|
| GPU not detected in BIOS | ✓ (VGPU rail missing, EC handoff failure) | ✓ (dead GPU core) |
| GPU detected but Code 43 | ✓ (missing rail, sequencing failure) | ✓ (internal GPU fault, bad solder balls) |
| Works at idle, crashes under load | ✓ (VRM can't handle peak current) | Less likely |
| Crashes with specific power state transitions | ✓ (D3 state machine, EC bug) | Less likely |
| GPU works intermittently with board flex | — | ✓ (BGA solder ball fracture) |
| Burning smell from GPU area | ✓ (MOSFET/capacitor failure) | — |
| GPU works after Windows repair install | ✓ (EC initialization issue) | Unlikely (hardware is fine) |
| VBIOS shows "Unknown" in GPU-Z | ✓ (GPU not powered during boot) | Possible (GPU can't respond) |
| Voltages present on coils but no display | — | ✓ (GPU core or VBIOS failure) |
| Coil cold while others hot | ✓ (dead phase) | — |

### Step-by-Step Diagnosis

1. **Measure GPU coil voltages** — If all coils show expected voltage (0.7–1.05V core, 1.35V memory), power delivery is likely functional. If any rail is 0V, trace back to the VRM controller enable signal.

2. **Check resistance to ground on all rails** — A short (<1Ω on core rail, <5Ω on memory rail) indicates a failed power stage or a dead GPU.

3. **Test with Linux live USB** — Boot Ubuntu from USB. If `nvidia-smi` fails to detect the GPU ("NVIDIA-SMI has failed because it couldn't communicate with the NVIDIA driver"), this suggests a hardware-level issue rather than a Windows driver problem.

4. **Thermal camera or finger test** — Power the board for 10–30 seconds. If one VRM component becomes extremely hot while others stay warm, it is likely shorted.

5. **Inject voltage and look for heating** (advanced) — Inject 1V into the suspect rail using a bench power supply with current limiting. If a component draws excessive current (>2A) and heats up, that component is likely shorted. On GPU core rails, a short with >2A draw at 1V usually means the GPU core itself is dead.

6. **Remove the suspect MOSFET** (advanced) — If removing a MOSFET from a VRM phase restores 19V on the input rail and the system boots (using integrated graphics), that MOSFET was shorted. Replace it and test — if the new MOSFET also shorts, the GPU core or memory is the underlying load causing the failure.

---

## 14. GPU Power Sequencing (Which Rails Come Up in What Order)

### Laptop System-Level Power Sequence

The complete laptop power sequence (from DC jack to GPU active):

```
19V DC Input → ACOK/ACIN → +3VALW/+5VALW (standby) → EC Alive → 
3V_EN/5V_EN → +3VSUS/+5VSUS → SUS_PWRGD → PM_RSMRST → 
PM_SLP_S5/S3/S0 → VRON → CPU VCORE → DRAMRST → SYS_PWRGD → 
dGPU Power Rail Enable → USB/WLAN/LCD/GPU ON
```

### GPU-Specific Power Sequence (Turing/Ada Lovelace)

Based on the Nvidia Turing GPU Diagnosing Guide and Ada Lovelace architecture, the order in which voltage rails activate on NVIDIA laptop GPUs:

1. **+5V** — Generated from the 3.3V or 12V input via a linear or buck regulator. Always-on when the dGPU is powered.
2. **+1.8V** — PEX (PCIe PHY) and I/O voltage rail. Required for PCIe communication and controller operation.
3. **GPU Core Voltage (VGPU/NVVDD)** — The main GPU core supply. Activated after the controller receives the enable signal (from EC or PCH) and the 1.8V rail is stable.
4. **Memory Voltage (VMem/FBVDDQ)** — GDDR6 power rail (~1.35V). Must come up after the core rail.
5. **Auxiliary voltages (VPP, VDDCI, MSVDD)** — Additional rails for specific GPU subsystems.

**Constraint**: Each rail in the sequence typically waits for a **Power Good (PG)** signal from the previous rail before enabling. If any rail fails to come up, all subsequent rails in the chain will remain off.

### Example from ASUS ROG Laptop Schematic

Based on the G533QS schematics (NVIDIA GN20-E GPU):
- **GPU_NVVDD** — Core voltage (NCP81610 controller, multi-phase)
- **FBVDDQ** — Memory voltage
- **MSVDD** — Miscellaneous supply
- **P1V35S_DGPU** — 1.35V rail (memory I/O)
- **P0V95S_DGPU** — 0.95V auxiliary rail
- **P1V8S_AON1** — 1.8V always-on rail
- **PVCORE_DGPU** — GPU core voltage (NCP303150 power stages)

### Detecting Sequence Failure

If the laptop powers on (fans spin, backlight may come on) but the dGPU is not detected:
1. Check if the 1.8V PEX rail is present (measure at a small inductor near the GPU)
2. Check if core voltage appears on the GPU coils after the enable signal
3. If core voltage is absent but earlier rails are present, the problem is in the GPU's VRM controller or its enable circuit
4. If core voltage appears briefly then shuts off, overcurrent protection may be tripping (shorted GPU core)

---

## 15. How Motherboard Power Delivery Affects GPU

### The Power Delivery Network (PDN)

In a laptop, the GPU does not consume power directly from the AC adapter. It goes through:
```
AC Adapter → DC Jack → Protection MOSFETs → Charger IC → 
System Power Rail (19V/12V) → GPU VRM → GPU Core/Memory
```

### Factors That Affect GPU Performance

- **PCB Copper Weight** — Gaming laptops require 2–3 oz copper for GPU and CPU power planes to handle the 150–300A combined current without excessive voltage drop. Thinner copper = higher resistance = more Vdroop.

- **Decoupling Capacitor Placement** — Bulk capacitors (470 µF+) near the VRM output, mid-frequency ceramics (10–100 µF) along power plane edges, and high-frequency ceramics (100 nF–10 µF) directly at the GPU die are critical. Missing or failed capacitors increase voltage ripple, causing instability.

- **VRM Phase Count** — More phases = lower ripple, better transient response, and reduced thermal load per component. A 4-phase GPU VRM is standard for mid-range laptop GPUs; high-end GPUs may use 6–8 phases. A phase that is not working (cold coil) forces the remaining phases to carry more current, leading to overheating and instability.

- **PDN Impedance** — The target impedance for modern processor power delivery is approximately 5 mΩ flat to 100 MHz. Higher impedance = more voltage droop during transient loads. Meeting this requires careful PCB stackup design with power and ground planes close together.

- **Thermal Cross-Coupling** — In laptops, CPU and GPU often share heat pipes. A hot CPU can heat-soak the GPU's cooling path, causing the GPU to thermal-throttle even though its own temperature sensor reads "normal." Conversely, the CPU's temperature impacts the thermal budget available for GPU Dynamic Boost.

- **VRM Cooling** — The MOSFETs and inductors generate significant heat. If the VRM overheats (measured at the inductor or MOSFET temperature), the PWM controller may reduce switching frequency or shut down, even with the GPU die at normal temperatures.

### Motherboard VRM Quality Indicators

- **High-quality inductors** (shielded ferrite cores) vs. unshielded — Shielded inductors produce less electromagnetic interference and run cooler
- **DrMOS/integrated power stages** vs. discrete MOSFETs — Integrated stages have better switching characteristics and thermal performance
- **Heatsink coverage** — VRM heatsinks on the MOSFETs and inductors indicate the manufacturer expects significant heat dissipation
- **Copper thickness and layer count** — More copper layers = lower impedance PDN

---

## 16. Capacitor and Inductor Failure Symptoms

### Capacitor Failure

#### Types on GPU Power Rails
- **MLCCs (Multi-Layer Ceramic Capacitors)** — Small, surface-mount, no polarity. Found in large numbers around the GPU and VRM. Fail short or crack due to mechanical stress/thermal cycling.
- **Polymer Tantalum Capacitors** — Larger, polarized. Found in bulk decoupling. Fail short (typically catastrophically) and may burn.
- **Electrolytic Capacitors** — Larger, cylindrical. Found on the motherboard, not directly on the GPU module. Fail by bulging, leaking, or drying out.

#### Symptoms
| Symptom | Likely Cause |
|---------|-------------|
| Bulging top (electrolytic) | Capacitor drying out, imminent failure |
| Brown electrolyte residue | Capacitor has burst |
| GPU works at idle but crashes under load | Output capacitors have high ESR (equivalent series resistance) — cannot filter ripple at high current |
| Faint high-frequency noise | Ceramic capacitors exhibiting piezoelectric effect (normally benign, but can indicate resonance issues) |
| Random shutdowns that worsen over time | Bulk decoupling caps failing — voltage droop increases as capacitance falls |
| System doesn't boot after mechanical shock | Cracked MLCCs shorting a power rail |
| GPU voltage has excessive ripple (seen on oscilloscope) | Failed filter caps |

#### Testing Capacitors
- **Visual inspection** — Look for bulging, cracking, discoloration, or electrolyte leakage
- **ESR meter** — High ESR (>3× spec) indicates failing capacitor even with no visual signs
- **Capacitance meter** — Capacitance drop >20% from nominal = degraded
- **Diode mode (board unpowered)** — A solid short (0.000V drop) across a capacitor indicates failure. Note: on very low-voltage rails (VGPU), the low resistance is normal and not a cap failure.

### Inductor (Coil) Failure

#### Symptoms
- **Coil whine** — Audible high-pitched noise. Physically normal (magnetostriction) but can indicate power delivery stress if accompanied by instability.
- **Cracked ferrite core** — Physical crack visible on the inductor body. Usually caused by mechanical stress or thermal shock.
- **Discoloration (yellow/brown)** — The inductor has been overheating, usually from excess current draw caused by a downstream short or a perpetually unbalanced phase.
- **One coil dramatically hotter than neighbors** — Suggests that phase is carrying more than its share of current, or the other phases are not switching.
- **Near-zero resistance across coil** — A healthy inductor is a short (very low DC resistance, typically <5 mΩ). An open coil (OL on multimeter) is failed. A truly shorted coil (reading even lower than its normal near-zero) is rare and usually means the winding insulation has melted and shorted turns.
- **Burning smell from a specific coil** — The inductor's insulation or core is overheating, often because of a shorted MOSFET feeding it continuous DC (not switched PWM).

#### Testing Inductors
1. **Resistance mode** — Measure across the coil terminals. A healthy coil reads very low resistance (typically 0.5–10 mΩ). An open coil reads OL (over limit). Note: most multimeters cannot accurately measure such low resistance — use a milliohm meter or compare relative values between identical coils.
2. **Voltage ripple test** — With an oscilloscope probe on the coil output, a healthy VRM shows a clean DC voltage with small ripple at the switching frequency. A failed phase or bad inductor will show abnormal ripple patterns.
3. **Temperature comparison** — After running a GPU stress test for 5 minutes, carefully touch each coil. If one is substantially cooler or hotter than the others, that phase is suspect.

#### Important Note
Inductors rarely fail on their own. A blown inductor is almost always the **symptom, not the root cause** — it was damaged by excessive current from a shorted MOSFET, failed PWM controller, or shorted GPU core. Replacing an inductor without fixing the underlying fault will result in the replacement failing too.

---

### Quick Reference: Power Rail Measurement Summary

| Rail | Typical Voltage | Typical Resistance to Ground | Measurement Point |
|------|----------------|------------------------------|-------------------|
| DC Input | 19–20V | >100 kΩ | DC jack center pin |
| +3VALW | 3.3V | 20–100Ω | Coil near EC/chipset |
| +5VALW | 5.0V | 30–200Ω | Coil near EC/chipset |
| GPU Core (VGPU) | 0.7–1.05V | 0.3–5Ω | GPU power inductors |
| GPU Memory (VMem) | 1.35V (GDDR6) | 10–100Ω | Memory power inductor |
| GPU 1.8V (PEX) | 1.8V | 10–50Ω | Small inductor near GPU |
| GPU 0.95V | 0.95V | 5–30Ω | Small inductor near GPU |
| PCIe 12V | 12.0–12.2V | >1 kΩ | PCIe slot pins or GPU 12V inductor |

---

*This document is a compilation of information from hardware datasheets (Onsemi NCP81610, Infineon XDPE1A2G7B), repair community knowledge (Repair Wiki, Badcaps forums), hardware review sites (Notebookcheck, Tom's Hardware), official NVIDIA documentation (Dynamic Boost), and first-hand laptop repair case studies. Always refer to your specific laptop's schematic and boardview for exact rail voltages and test points.*
