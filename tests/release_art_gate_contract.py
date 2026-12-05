from pathlib import Path
import json
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
manifest = json.loads(
    (ROOT / "docs/ASSET_PROVENANCE_MANIFEST.json").read_text(encoding="utf-8")
)
remaining = manifest["confirmed_ai_runtime_assets"]
assert remaining, "This contract should only change after the character migration is complete."

normal = subprocess.run(
    [sys.executable, str(ROOT / "tests/art_asset_audit.py")],
    cwd=ROOT,
    capture_output=True,
    text=True,
)
assert normal.returncode == 0, normal.stdout + normal.stderr

strict = subprocess.run(
    [sys.executable, str(ROOT / "tests/art_asset_audit.py"), "--release"],
    cwd=ROOT,
    capture_output=True,
    text=True,
)
assert strict.returncode != 0, (
    "Release audit unexpectedly passed while confirmed AI assets remain."
)
assert "BLOCKED" in strict.stderr or "BLOCKED" in strict.stdout
assert str(len(remaining)) in strict.stderr + strict.stdout
print(
    "PASS: development provenance audit remains usable; "
    f"strict distribution gate blocks all {len(remaining)} confirmed AI character assets"
)
