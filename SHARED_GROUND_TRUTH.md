# SHARED GROUND TRUTH — RTX 4050 (Gigabyte G5 MF)
> Single source of truth for BOTH agents (Cascade=controller, OpenCode=executor). 
> Only VERIFIED facts. If a claim is not here and not freshly verified, treat it as UNKNOWN.
> Last verified live via PowerShell: **2026-06-16 ~17:26**.

---

## A. VERIFIED HARDWARE / OS FACTS (live-checked)
- **Laptop:** Gigabyte G5 MF. **GPU:** NVIDIA RTX 4050 Laptop (AD107, PCI `VEN_10DE&DEV_28A1&SUBSYS_A5501558`, instance `...\4&C73D50B&0&0008`).
- **iGPU:** Intel UHD — working, currently driving the display.
- **OS:** Windows 11 Home Single Language, **25H2, build 26200.8037**. **RETAIL/STABLE.**
- **Insider enrolled:** **FALSE** (verified: `WindowsSelfHost\Applicability` Ring empty).
- **OS installed:** **13-Jun-2026** via clean ISO (~3 days ago).
- **Free disk C:** ~306 GB. **Power:** was Online (AC) during install.

## B. CURRENT GPU STATE (live-checked)
- **Status:** `Error / CM_PROB_DISABLED` (user manually disabled it in Device Manager after crashes).
- **Driver bound:** `32.0.15.9174` = **591.74** (clean-installed this session).
- **nvpcf:** installed (was missing in earlier history).

## C. WHAT WE DID THIS SESSION (with outcomes)
1. Found GPU in Code 43 on driver 566.36 (rolled back by an earlier System Restore).
2. Created restore point **`BEFORE_NV_591.74`** (rollback safety net).
3. Downloaded **591.74** notebook driver from official NVIDIA server (us.download.nvidia.com, 877 MB, HTTP 200 verified).
4. Silent **CLEAN install** (`-s -clean -noreboot`), **exit code 0** (success). Driver bound to 591.74.
5. Rebooted to finalize → **system crashed 2–3 times**.
6. **BSOD `0x0000010E`** (VIDEO_MEMORY_MANAGEMENT_INTERNAL) recorded at **17:06** and **17:08**. (Same code as historical crashes 06-15.)
7. User disabled the GPU → system now stable on Intel iGPU.

## D. THE DECISIVE EXPERIMENT (why this matters)
**Fresh retail Windows + brand-new clean driver (591.74) + reboot → same `0x10E` crash.**
Every software variable was replaced; the same hardware threw the same memory-management BSOD.
=> Strong evidence of a **hardware-level fault in the VRAM/memory subsystem** (consistent with ant-corrosion history).

## E. DEBUNKED / CORRECTED CLAIMS (do NOT repeat these)
- ❌ "Driver 591.74 does not exist" — FALSE. It exists, was downloaded from NVIDIA, and is currently installed (32.0.15.9174). [Hard fact, not debatable.]
- ❌ "Currently on 566.36 / 596.36 download partial" — STALE. Currently on 591.74.
- ⚠️ "Keep-awake is the PROVEN fix" — UNPROVEN. Never validated for stable long-term use, and its registry form broke the boot. There is currently **no safe, proven software fix** of any kind.

### E.1 NUANCED CLAIMS (refined after OpenCode review — both agents read this)
- **OS channel:** Build is **26200 / 25H2**. Evidence it is the STABLE release channel, not an active Insider flight: `BuildLabEx = ...ge_release...` (release branch, not prerelease/canary), **no Insider ring or Account configured**, and it was installed from a **standard retail ISO**. By the current date 25H2 (26200) is GA. CONCLUSION: not an actively-flighted Insider build. (OpenCode's point that 26200 was *originally* a Dev-channel number is noted but does not change that this install is on the release branch.) **Low importance — does not affect the conclusion either way.**
- **"Crash on boot rules out D3Cold":** RETRACTED as too strong. Boot/driver-init includes an un-powered→D0 power-on, so a crash at boot does NOT by itself exclude a power-transition fault. **However:** the failing operation is the *same* `DdiMapCpuHostAperture` (0x10E, Arg1=0x2d) seen historically, and it now fails at **cold initialization** (not only after runtime idle). That makes the fault MORE fundamental than the original "only after idle D3Cold" framing — the video-memory aperture mapping is unreliable at init.

### E.2 THE ALIGNMENT THAT MATTERS (controller ruling)
Whether we label this "D3Cold→D0 wake fault" or "VRAM/aperture hardware fault," **the actionable conclusion is identical**: the only software fix that ever targeted D3Cold (`PlatformAoAcOverride=0` / registry hacks) is BANNED because it bricked the boot, and no other software fix is proven. So the semantic debate must NOT reopen the dangerous software path. Next move is OBJECTIVE: read the dump to name the faulting module + decode Arg1.

## F. HARD SAFETY RULES (both agents MUST obey)
1. **NEVER set `PlatformAoAcOverride=0`** — it caused INACCESSIBLE_BOOT_DEVICE on this Modern-Standby laptop. Permanently banned.
2. **NEVER run `fix_d3cold_wake.ps1`** or its registry hacks.
3. **No action unless on AC power** (battery death mid-op previously corrupted state).
4. **Always create/confirm a restore point before any registry or driver change.**
5. **Never kill/interrupt a running driver installer.**
6. **Prefer reversible, logged actions.** Log to `logs\`.

## G. OPEN QUESTIONS (genuinely unknown)
- ~~Exact 0x10E parameter set / failing call~~ → ANSWERED, see section J.
- Whether toggling **Resizable BAR / Above-4G Decoding** changes the aperture fault (untested — the one remaining safe lever).
- Whether the earlier "thermal pad swap revived it" state is reproducible or was temporary.
- Whether home corrosion-cleaning can restore stable operation.

## J. DUMP ANALYSIS RESULT (verified 2026-06-16 via WinDbg/cdb — OpenCode executor)
- **Bugcheck:** `0x10E` VIDEO_MEMORY_MANAGEMENT_INTERNAL, **Arg1=0x2d**.
- **FAILURE_BUCKET_ID:** `0x10e_2d_dxgmms2!VIDMM_PAGE_TABLE_BASE::GetCpuVisibleAddress`
- **Faulting module:** `dxgmms2.sys` (Microsoft WDDM video-memory manager) v10.0.26100.7920. `nvlddmkm.sys` (591.74, dated 2025-12-30) was loaded but NOT the faulting frame.
- **Stack:** GetCpuVisibleAddress ← GetDriverUpdateAddress ← UpdatePageTableInvalidate ← CommitVirtualAddressRange ← **InitPagingProcessVaSpace** ← ProcessSystemCommand ← VidMmWorkerThreadProc. Process=System.
- **CONTROLLER INTERPRETATION (important nuance):** dxgmms2 being the faulting module does NOT mean Microsoft software is the culprit. `dxgmms2` is the *detector*: it bugchecks when it cannot obtain a valid **CPU-visible address for a GPU page table** while initialising the GPU's paging VA space (`InitPagingProcessVaSpace`). The root cause is **upstream** — the GPU's **CPU-visible VRAM aperture (PCIe BAR)** returns invalid/garbage page-table data during init. This is fully consistent with: (1) hardware damage to the GPU memory controller / VRAM (ant corrosion) — LEADING; or (2) a broken/misconfigured **BAR / Resizable BAR** mapping. It is NOT a Microsoft-driver bug and NOT something a driver reinstall can fix (already proven).
- **NEW SAFE LEVER IDENTIFIED:** the fault is specifically in the **CPU host aperture**, which is governed by **Resizable BAR / "Above 4G Decoding"** in firmware. Toggling that (reversible, BIOS-level, NOT a banned registry edit) is the single remaining safe non-hardware thing to try before physical repair.

### J.1 BAR READ RESULT (2026-06-16, GPU still disabled — inconclusive on purpose)
- GPU at **PCI bus 1, dev 0, fn 0**. MSI enabled.
- `DEVPKEY_PciDevice_ResizableBar_*` properties **absent** → cannot determine ReBAR state from Windows **while the device is DISABLED** (these only populate on a started device). Not conclusive either way.
- LogConf `BasicConfigVector` is a binary blob; not hand-decoding it (would be guesswork).
- **DECISION:** skip further Windows-side BAR archaeology. The **BIOS setup screen shows the true ReBAR / Above-4G state directly** — check/toggle there. (User-side; OpenCode cannot change firmware.)
- **Recommended toggle:** set **Resizable BAR Support = Disabled** (shrinks CPU-visible VRAM aperture → most likely to dodge the failing mapping), leave Above-4G enabled if separate. Fully reversible. Then re-enable GPU and test for 0x10E.

### J.2 BIOS REALITY (verified via user photos, 2026-06-16)
- BIOS = **InsydeH2O**, OEM-locked. **Resizable BAR / Above-4G Decoding are NOT exposed.** Lever unavailable.
- Entire exposed option set: Advanced→Advanced Chipset Control = {FlexiCharger, **VT-d=Enabled**, **UEFI OS Fast Boot=Enabled**, Battery Saver}; Advanced root = {Enable VMD=Disabled, Battery Low Alarm Beep}; Boot→UEFI = {Network Stack=Disabled}; Security = {Supervisor Password, TPM}.
- **Remaining reversible firmware experiment (LONG SHOT ~10–15%):** disable **UEFI OS Fast Boot** (forces full hardware re-init each boot — plausibly helps a GPU that fails at cold init). Secondary option: disable **VT-d** (IOMMU; weaker link, also reversible). Change ONE at a time. If neither stops the 0x10E → **software/firmware path fully exhausted → hardware corrosion clean.**

### J.3 RESULT — FIRMWARE TEST FAILED (2026-06-17)
- User disabled **UEFI OS Fast Boot**, rebooted, re-enabled the GPU → **STILL crashed (same 0x10E)**.
- GPU re-disabled by Cascade via elevated `Disable-PnpDevice` (verified `CM_PROB_DISABLED`). System stable on Intel iGPU.
- **VERDICT: SOFTWARE + FIRMWARE PATH FULLY EXHAUSTED.** Fresh OS + latest clean driver + dump-confirmed CPU-aperture fault + no ReBAR lever + Fast-Boot toggle all failed. **Conclusion = hardware (ant-corrosion VRAM/aperture damage).** Next = `HOME_HARDWARE_FIX_GUIDE.md` (corrosion clean + thermal), else repair shop. Keep GPU DISABLED until then.

## H. USER GOAL
- A **permanent, reliable** experience: power on → GPU works → run games + local LLMs, **no BSODs**.
- User is **non-technical**; acts as message transmitter between the two agents.

## I. WORKING THEORIES (ranked by current evidence)
1. **Hardware VRAM/memory-aperture fault from ant corrosion** — HIGH (best fits `0x10E` Arg1=0x2d / DdiMapCpuHostAperture across fresh OS + multiple drivers).
2. **Power-delivery (VRM) corrosion causing instability at power-on/under load** — MEDIUM.
3. **D3Cold→D0 power-transition fault** — MEDIUM (boot includes a D0 power-on, and keep-awake tests genuinely passed). BUT even if true, it overlaps with #1/#2 at the hardware level and has **no safe proven software fix**. Not to be used to justify banned registry edits.

### I.1 DECISIVE NEXT DIAGNOSTIC (agreed)
Install a debugger (WinDbg/cdb via winget — safe, reversible) and run `!analyze -v` on the latest minidump + `MEMORY.DMP` to obtain: (a) faulting module (expect `nvlddmkm.sys`), (b) exact decode of 0x10E Arg1=0x2d, (c) call stack. This is the objective tie-breaker.

---
*Maintained by Cascade. OpenCode: append verified results under a dated section; do not edit A–F.*
