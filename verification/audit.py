#!/usr/bin/env python3
"""Verify this distribution, re-run check.py and inspect the saved Lean evidence."""
from hashlib import sha256
import json
from pathlib import Path
import re
import subprocess
import sys

if not __debug__:
    raise SystemExit("Run without -O so the checks remain enabled.")
ROOT = Path(__file__).resolve().parent.parent
FILES = {
    ".gitignore",
    "CITATION.cff",
    "LICENSE",
    "README.md",
    "REVIEW.md",
    "STATUS.md",
    "TARGET.md",
    "lean/ParityPlanarity.lean",
    "lean/Probe.lean",
    "lean/build.log",
    "lean/check.sh",
    "lean/lake-manifest.json",
    "lean/lakefile.toml",
    "lean/lean-toolchain",
    "paper.json",
    "paper/build.sh",
    "paper/main.pdf",
    "paper/main.tex",
    "verification/artifacts.sha256",
    "verification/audit.py",
    "verification/check.py",
    "verification/package.log",
    "verify.log",
}


def read(name):
    return (ROOT / name).read_text(encoding="utf-8")


def digest(name):
    path = ROOT / name
    assert path.is_file() and not path.is_symlink() and path.stat().st_size, name
    assert path.resolve().is_relative_to(ROOT), name
    return sha256(path.read_bytes()).hexdigest()


def check_manifest(path, expected):
    listed = set()
    for line in read(path).splitlines():
        h, name = line.split("  ", 1)
        assert name in expected and name not in listed, name
        assert re.fullmatch(r"[0-9a-f]{64}", h) and digest(name) == h, name
        listed.add(name)
    assert listed == expected, listed ^ expected


check_manifest("SHA256SUMS", FILES)
check_manifest("verification/artifacts.sha256", {
    "TARGET.md", "paper.json", "paper/main.pdf", "paper/main.tex",
    "lean/ParityPlanarity.lean", "lean/Probe.lean", "lean/build.log",
    "verification/check.py", "verify.log",
})
meta = json.loads(read("paper.json"))
assert meta["status"] == "preprint"
assert meta["pdf"] == "paper/main.pdf" and meta["tex"] == "paper/main.tex"
assert (ROOT / meta["pdf"]).read_bytes().startswith(b"%PDF-")
source, = meta["problemSources"]
assert source["url"] == "https://drops.dagstuhl.de/storage/00lipics/lipics-vol380-lics2026/LIPIcs.LICS.2026.75/LIPIcs.LICS.2026.75.pdf#page=24"
assert source["url"] in read("TARGET.md")
assert "title: " + json.dumps(meta["title"], ensure_ascii=False) in read("CITATION.cff")
print(f"PASS: {len(FILES)} package digests and source metadata")

replay = read("verify.log").splitlines()
assert replay[0].startswith("$ python3 ") and replay[-1] == "exit: 0"
result = subprocess.run(
    [sys.executable, "-I", "-B", "verification/check.py"],
    cwd=ROOT, check=True, capture_output=True, text=True,
)
assert not result.stderr and result.stdout.splitlines() == replay[1:-1]
assert len(replay) == 8 and all(s.startswith("PASS: ") for s in replay[1:-1])
assert "240 exact systems" in replay[1] and "48 exact systems" in replay[2]
print("PASS: exact finite replay matches verify.log")

assert read("lean/lean-toolchain").strip() == "leanprover/lean4:v4.33.1"
manifest = json.loads(read("lean/lake-manifest.json"))
revision, = [p["rev"] for p in manifest["packages"] if p["name"] == "mathlib"]
assert revision == "0df444a360eaa60ab8c11dca51a86af692955474"
log = read("lean/build.log")
assert revision in log and log.count("exit=0") == 2
assert not re.search(r"(?im)^error:|sorryAx|declaration uses 'sorry'", log)
for name in ("ParityPlanarity.lean", "Probe.lean"):
    path = "lean/" + name
    assert "SHA256 " + name + "  " + digest(path) in log
    assert not re.search(r"\b(sorry|admit|axiom|unsafe|native_decide)\b", read(path))
probes = re.findall(r"^#print axioms (\S+)$", read("lean/Probe.lean"), re.M)
expected = [
    "ParityPlanarity.trace_sum",
    "ParityPlanarity.edges_odd",
    "ParityPlanarity.trace_delta",
    "ParityPlanarity.oddomorphism_preserves",
    "ParityPlanarity.weak_oddomorphism_preserves",
]
results = re.findall(r"^'(\S+)' depends on axioms: \[([^\]]+)\]$", log, re.M)
assert probes == [name for name, _ in results] == expected
for name, values in results:
    assert set(values.split(", ")) <= {"propext", "Classical.choice", "Quot.sound"}, name
print(f"PASS: {len(probes)} recorded standard-axiom reports for ParityPlanarity (no Lean process run)")
