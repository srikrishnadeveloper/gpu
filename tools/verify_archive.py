#!/usr/bin/env python3
"""Lightweight integrity checks for the GPU repair knowledge archive."""
from pathlib import Path
import re
import sys
from urllib.parse import unquote

ROOT = Path(__file__).resolve().parents[1]
failures = []


def check(condition, message):
    if condition:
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
print("\narchive integrity checks passed")
