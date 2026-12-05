from pathlib import Path
import json
import re

ROOT = Path(__file__).resolve().parents[1]
manifest = json.loads((ROOT / "docs/ASSET_PROVENANCE_MANIFEST.json").read_text(encoding="utf-8"))

verified = {entry["path"] for entry in manifest["verified_source_assets"]}
confirmed_ai_runtime = set(manifest["confirmed_ai_runtime_assets"])
retired_ai = set(manifest["retired_confirmed_ai_assets"])
known = verified | confirmed_ai_runtime

runtime_scripts = [
    ROOT / "scripts/game.gd",
    ROOT / "scripts/player.gd",
    ROOT / "scripts/enemy.gd",
    ROOT / "scripts/living_forest.gd",
    ROOT / "scripts/parallax_backdrop.gd",
]
runtime_refs = set()
for script in runtime_scripts:
    source = script.read_text(encoding="utf-8")
    runtime_refs.update("assets/" + match for match in re.findall(r"res://assets/([^\\\"')]+)", source))

unclassified = runtime_refs - known
assert not unclassified, f"Runtime assets lack provenance classification: {sorted(unclassified)}"
assert runtime_refs & retired_ai == set(), f"Retired AI assets are still referenced: {sorted(runtime_refs & retired_ai)}"

for relative_path in verified:
    assert (ROOT / relative_path).is_file(), f"Missing verified source asset: {relative_path}"
for relative_path in confirmed_ai_runtime:
    assert (ROOT / relative_path).is_file(), f"Missing temporary legacy character asset: {relative_path}"
for relative_path in retired_ai:
    assert not (ROOT / relative_path).exists(), f"Retired AI asset still exists: {relative_path}"

assert manifest["policy"]["no_ai_generated_images"] is True
assert manifest["policy"]["source_required"] == ["creator", "source_url", "license"]
assert "not yet free of AI-generated art" in manifest["policy"]["note"]

print(
    "PASS: runtime asset provenance audit "
    f"({len(verified)} verified source files, "
    f"{len(confirmed_ai_runtime)} temporary AI character files, "
    f"{len(retired_ai)} retired AI files)"
)
