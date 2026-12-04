from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
story = (ROOT / "scripts/story_data.gd").read_text(encoding="utf-8")
project = (ROOT / "project.godot").read_text(encoding="utf-8")

required = [
    "Arven", "Orin", "Elara", "Kael", "Aldric", "Gorgul", "Lord Malakar",
    "Gerbang Kota Aurelia", "Hutan Goblin", "Reruntuhan Kuno", "Menara Gelap",
    "Puncak Beku", "Gurun Setekh", "Teluk Hantu", "Puri Vesper", "Kawah Bara", "Takhta Malakar",
    "Mahkota Aurelia tidak ditempa untuk memerintah", "pilihan ketiga", "Menghancurkan mahkota", "Memakai mahkota"
]
missing = [item for item in required if item.lower() not in story.lower()]
assert not missing, f"Story contract missing: {missing}"
assert 'run/main_scene="res://scenes/main.tscn"' in project
for asset in ["arven_idle.svg", "arven_run.svg", "arven_attack.svg", "slime.svg", "goblin.svg", "gorgul.svg", "aurelia_sky.svg"]:
    assert (ROOT / "assets" / asset).is_file(), f"Missing original asset: {asset}"
print(f"PASS: {len(required)} story anchors and project assets verified")
