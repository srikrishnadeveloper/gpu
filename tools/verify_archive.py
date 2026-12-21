#!/usr/bin/env python3
"""Lightweight integrity checks for the GPU repair knowledge archive."""
from pathlib import Path
import re
import sys
from urllib.parse import unquote

ROOT = Path(__file__).resolve().parents[1]
failures = []
passed = 0


def check(condition, message):
    global passed
    if condition:
        passed += 1
        print(f"PASS {message}")
    else:
        print(f"FAIL {message}")
        failures.append(message)


readme = ROOT / "README.md"
canonical = ROOT / "CANONICAL_TRUTH.md"
check(readme.exists(), "README exists")
check(canonical.exists(), "canonical truth layer exists")
if readme.exists() and canonical.exists():
    first_screen = "\n".join(readme.read_text(encoding="utf-8").splitlines()[:28])
    check("CANONICAL_TRUTH.md" in first_screen, "README puts canonical truth in the first screen")
    check("archived dangerous artifacts" in first_screen or "Critical safety boundary" in readme.read_text(encoding="utf-8"), "README names the critical safety boundary")

bannered = {
    "VALIDATED_PATH.md": "Superseded pre-repair hypothesis",
    "FAULT_BOUNDARY_SUMMARY.md": "Historical fault-boundary snapshot",
    "40_Critical_Action_Plan.md": "Historical action plan",
    "41_Fix_Success_Summary.md": "Point-in-time driver recovery report",
    "FULL_FORENSIC_DOCUMENT.md": "Historical forensic snapshot",
    "39_Master_Categorized_Index.md": "Canonical epistemic note",
    "HOME_HARDWARE_FIX_GUIDE.md": "Best-supported working explanation",
}
for name, phrase in bannered.items():
    path = ROOT / name
    check(path.exists(), f"{name} exists")
    if path.exists():
        head = "\n".join(path.read_text(encoding="utf-8", errors="ignore").splitlines()[:8])
        check(phrase in head and "CANONICAL_TRUTH.md" in head, f"{name} carries a visible epistemic banner")

mutation_tokens = ("Set-ItemProperty", "reg add", "powercfg -set", "sc create")
for name in ("fix_d3cold_wake.ps1", "fix_gpu_registry_postboot.ps1"):
    path = ROOT / name
    check(path.exists(), f"{name} exists")
    if path.exists():
        text = path.read_text(encoding="utf-8", errors="ignore")
        guard = text.find("ARCHIVAL EVIDENCE ONLY - EXECUTION DISABLED")
        exits = text.find("exit 1")
        positions = [text.find(token) for token in mutation_tokens if text.find(token) >= 0]
        first_mutation = min(positions) if positions else 10**9
        check(guard >= 0 and exits >= 0 and exits < first_mutation, f"{name} is inert before mutation logic")

installer = ROOT / "tools" / "install_nv_safe.ps1"
check(installer.exists(), "active NVIDIA installer helper exists")
if installer.exists():
    text = installer.read_text(encoding="utf-8", errors="ignore")
    log_dir_pos = text.find("$logDir =")
    mkdir_pos = text.find("New-Item -ItemType Directory -Path $logDir")
    init_log_pos = text.find("Set-Content -Path $log")
    check(log_dir_pos >= 0 and mkdir_pos > log_dir_pos and init_log_pos > mkdir_pos, "installer helper creates the log directory before first log write")

    signature_pos = text.find("Get-AuthenticodeSignature")
    valid_pos = text.find("$signature.Status -ne 'Valid'")
    signer_pos = text.find("NVIDIA Corporation")
    restore_pos = text.find("Checkpoint-Computer")
    start_pos = text.find("Start-Process -FilePath $exe")
    check(signature_pos >= 0 and valid_pos > signature_pos and signer_pos > signature_pos and signature_pos < restore_pos < start_pos, "installer helper verifies a valid NVIDIA Authenticode signature before mutation/execution")

    check("$installArgs =" in text and not re.search(r"(?m)^\$args\s*=", text), "installer helper avoids the automatic $args variable")
    check("@(0, 1) -notcontains $p.ExitCode" in text and "INSTALL FAILED" in text, "installer helper fails closed on unsupported NVIDIA installer exit codes")
    check("NO NVIDIA DISPLAY DEVICE FOUND AFTER INSTALL" in text and "exit 12" in text, "installer helper fails when post-install NVIDIA evidence is absent")
    check("Driver version unavailable before reboot" in text and "not proof of failure or success" in text, "installer helper treats pre-reboot driver evidence as transitional")
    check("DONE. A reboot is recommended" not in text and "before treating the GPU as repaired" in text, "installer helper no longer claims completion equals repair")
    check("SystemRestorePointCreationFrequency" in text and "Remove-ItemProperty" in text and "$oldFrequencyValue" in text, "installer helper restores the restore-point frequency mutation")

summary = ROOT / "00_Summary.md"
if summary.exists():
    text = summary.read_text(encoding="utf-8", errors="ignore")
    check(
        "superseded contributor rather than the final root cause" in text
        and "possible build incompatibility" not in text,
        "final summary does not revive the superseded Insider-root-cause theory",
    )

master_index = ROOT / "39_Master_Categorized_Index.md"
if master_index.exists():
    text = master_index.read_text(encoding="utf-8", errors="ignore")
    check(
        "controlled single-variable proof" in text
        and "Definitively proven" not in text
        and "The GPU was never dead" not in text
        and "strongest explanation for the recovery" in text,
        "master probability index keeps thermal causality probabilistic",
    )

home_guide = ROOT / "HOME_HARDWARE_FIX_GUIDE.md"
if home_guide.exists():
    text = home_guide.read_text(encoding="utf-8", errors="ignore")
    check(
        "not controlled proof" in text
        and "leading explanation" in text
        and "caused by **ant corrosion**" not in text,
        "home hardware guide frames corrosion as best-supported evidence",
    )

ai_findings = ROOT / "AI_Findings_Summary.md"
check(ai_findings.exists(), "AI findings synthesis exists")
if ai_findings.exists():
    text = ai_findings.read_text(encoding="utf-8", errors="ignore")
    check(
        "not automated fixes and must not be run" in text
        and "Do not run `fix_d3cold_wake.ps1`" in text
        and "archived registry scripts are banned" in text
        and "must not auto-run registry" in text,
        "AI findings does not route readers into banned registry scripts",
    )

savepoint = ROOT / "42_Savepoint_PreTest.md"
if savepoint.exists():
    raw = savepoint.read_bytes()
    check(not raw.startswith(b"\xff\xfe") and b"\x00" not in raw[:200], "savepoint evidence is UTF-8/inspectable text")

broken = []
for path in ROOT.glob("*.md"):
    text = path.read_text(encoding="utf-8", errors="ignore")
    for match in re.finditer(r"!?\[[^\]]+\]\(([^)]+)\)", text):
        target = match.group(1).split("#", 1)[0].strip()
        if not target or "://" in target or target.startswith("mailto:"):
            continue
        target = unquote(target)
        if not (path.parent / target).exists():
            broken.append(f"{path.name} -> {target}")
check(not broken, "root Markdown local links resolve")
if broken:
    print("  broken:", "; ".join(broken[:12]))

root_docs = list(ROOT.glob("*.md"))
check(len(root_docs) >= 51, f"root archive inventory remains broad ({len(root_docs)} Markdown files)")

if failures:
    print(f"\n{len(failures)} archive integrity check(s) failed")
    sys.exit(1)
print(f"\n{passed} archive integrity checks passed")
