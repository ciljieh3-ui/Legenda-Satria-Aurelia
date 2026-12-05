from pathlib import Path
import argparse
import json
import re

ROOT = Path(__file__).resolve().parents[1]
manifest = json.loads(
    (ROOT / "docs/ASSET_PROVENANCE_MANIFEST.json").read_text(encoding="utf-8")
)

verified_entries = manifest["verified_source_assets"]
verified = {entry["path"] for entry in verified_entries}
confirmed_ai_runtime = set(manifest["confirmed_ai_runtime_assets"])
retained_ai_nonruntime = set(manifest["retained_ai_nonruntime_assets"])
procedural_code = {entry["path"] for entry in manifest["procedural_code_assets"]}
retired_ai = set(manifest["retired_confirmed_ai_assets"])
source_records = set(manifest["source_records"])
known = verified | confirmed_ai_runtime | retained_ai_nonruntime | procedural_code

runtime_sources = (
    list((ROOT / "scripts").rglob("*.gd"))
    + list((ROOT / "scenes").rglob("*.tscn"))
    + list((ROOT / "scenes").rglob("*.tres"))
    + [ROOT / "project.godot"]
)
runtime_refs = set()
for source_path in runtime_sources:
    source = source_path.read_text(encoding="utf-8")
    matches = re.findall(r"res://assets/([A-Za-z0-9_./-]+)", source)
    runtime_refs.update("assets/" + match for match in matches)

unclassified = runtime_refs - known
assert not unclassified, (
    f"Runtime assets lack provenance classification: {sorted(unclassified)}"
)
assert not (runtime_refs & retired_ai), (
    f"Retired AI assets are still referenced: {sorted(runtime_refs & retired_ai)}"
)

for entry in verified_entries:
    assert all(entry.get(field) for field in ("creator", "source_url", "license", "use")), entry
    assert entry["source_url"].startswith("https://"), entry
    relative_path = entry["path"]
    assert (ROOT / relative_path).is_file(), (
        f"Missing verified source asset: {relative_path}"
    )

on_disk_svg = {
    path.relative_to(ROOT).as_posix()
    for path in (ROOT / "assets").glob("*.svg")
}
assert on_disk_svg == confirmed_ai_runtime | retained_ai_nonruntime, (
    "Every root-level SVG must be explicitly classified; "
    f"unclassified={sorted(on_disk_svg - confirmed_ai_runtime)}, "
    f"missing={sorted(confirmed_ai_runtime - on_disk_svg)}"
)

for relative_path in confirmed_ai_runtime:
    assert (ROOT / relative_path).is_file(), (
        f"Missing temporary legacy character asset: {relative_path}"
    )
for relative_path in retired_ai:
    assert not (ROOT / relative_path).exists(), (
        f"Retired AI asset still exists: {relative_path}"
    )
for relative_path in source_records:
    assert (ROOT / relative_path).is_file(), (
        f"Missing source provenance record: {relative_path}"
    )

asset_files = {
    path.relative_to(ROOT).as_posix()
    for path in (ROOT / "assets").rglob("*")
    if path.is_file()
}
expected_asset_files = verified | confirmed_ai_runtime | retained_ai_nonruntime | procedural_code | source_records
assert asset_files == expected_asset_files, (
    "Every file under assets/ must be classified; "
    f"unclassified={sorted(asset_files - expected_asset_files)}, "
    f"missing={sorted(expected_asset_files - asset_files)}"
)

for entry in manifest["procedural_code_assets"]:
    assert entry.get("authoring") and entry.get("use"), entry
    assert (ROOT / entry["path"]).is_file(), f"Missing procedural code asset: {entry['path']}"

assert manifest["policy"]["no_ai_generated_images"] is True
assert manifest["policy"]["source_required"] == ["creator", "source_url", "license"]
assert "not yet free of AI-generated art" in manifest["policy"]["note"]

parser = argparse.ArgumentParser(description="Audit asset provenance and release eligibility.")
parser.add_argument(
    "--release",
    action="store_true",
    help="Fail unless every runtime image is source-verified and no confirmed AI artwork remains.",
)
args = parser.parse_args()

if args.release and confirmed_ai_runtime:
    remaining = "\n".join(f"  - {path}" for path in sorted(confirmed_ai_runtime))
    raise SystemExit(
        "BLOCKED: distributable builds may not contain confirmed AI-generated artwork. "
        f"Replace and verify all {len(confirmed_ai_runtime)} remaining character files first:\n{remaining}"
    )

print(
    "PASS: runtime asset provenance audit "
    f"({len(verified)} verified source files, "
    f"{len(procedural_code)} procedural code assets, "
    f"{len(confirmed_ai_runtime)} AI-origin runtime files, "
    f"{len(retained_ai_nonruntime)} retained non-runtime legacy files, "
    f"{len(retired_ai)} retired AI files)"
)
if args.release:
    print("PASS: release artwork gate — all runtime images have verified provenance")
