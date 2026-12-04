# Legenda Satria Aurelia

Godot 4.7 project for a 2D side-scrolling action-adventure game.

## Current playable slice

- Opening dialogue with Arven, Orin, and Elara.
- Side-scrolling movement, jumping, magical pulse, and dash input.
- Touch controls and keyboard controls.
- New original SVG pixel-art assets; no visual assets are carried over from the HTML game.
- Slime and goblin enemies, collectible coins, checkpoints, and an episode-clear state.
- Story reference data for the ten regions, named characters, Aldric's letters, and the three ending concepts.

## Controls

- Move: A/D or arrow keys
- Jump: Space or W
- Pulse: J
- Dash: K

The project uses a 480×270 internal viewport, nearest-neighbor texture filtering, and the Compatibility renderer for a conservative mobile rendering path.

## Current development slice

- Godot 4.7 project targeting Android with a 480×270 pixel-art viewport.
- Chapter I: Aurelia gate approach, collectible coins, enemies, and the Gorgul gatekeeper encounter.
- Character progression: enemy XP, level thresholds, persistent level/XP, and automatic HP/attack growth on level-up.
- The eastern gate remains locked until Gorgul is defeated.
- Visual direction and asset notes: `art/ART_DIRECTION.md` and `art/ASSET_MANIFEST.json`.

## Static validation

Run these checks from the repository root:

```bash
python tests/static_project_check.py
python tests/story_contract.py
python tests/progression_contract.py
```

These checks verify project references, SVG structure, story anchors, and progression/boss contracts. They do **not** replace Godot editor parsing, runtime gameplay testing, or Android export testing.
