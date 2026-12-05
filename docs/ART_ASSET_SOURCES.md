# Art asset sources

## Pixel Art Woods — Karisori Studio

- Original source: https://karsiori.itch.io/woods-tileset-and-background
- Creator: Karisori Studio
- License: CC0 1.0 Universal; local license/source record at `assets/source/karsiori/ASSET_SOURCE.md`.
- Provenance cross-check: https://github.com/lgalcat/Customer-Service-Simulator-Godot/blob/cc38378472059ec215ebf8825826f1603ccb95b2/docs/asset_traceability.md
- Imported original layers:
  - `woods_background_layer_1.png` — distant tree silhouettes
  - `woods_background_layer_3.png` — dense canopy silhouettes
  - `woods_foreground_layer_6.png` — foreground trunks and foliage
- Intended usage: transition from the outer city edge into the Goblin Forest direction. Pixel content is unmodified; tinting and placement happen in Godot.
- No character or combat art is taken from this pack.

## Removed generated artwork

- `assets/goblin_forest_props.svg` was identified by the project owner as AI-generated and has been removed from the playable branch.
- Its former tree, mushroom, gate, rune, and altar regions are no longer loaded or referenced by runtime scripts.
- Tree and canopy imagery uses only the documented, unmodified Karisori Studio CC0 source layers. Small spring mushrooms, gate mechanisms, rune markings, altar details, and understory accents are native Godot geometry; they are not presented as third-party source artwork.
- The former atlas is intentionally not retained as a fallback or hidden dependency.
- `aurelia_environment.svg`, `aurelia_foreground.svg`, `aurelia_sky.svg`, and `aurelia_logo.svg` were also confirmed by the project owner as AI-generated. Their runtime references have been replaced: the sky uses a Godot gradient, the city silhouette uses native drawing primitives, and the title uses a text label. The original files remain in the repository temporarily, but are no longer referenced by `scripts/game.gd`.

## Legacy character artwork still awaiting replacement

The following SVGs are still referenced by gameplay code. The project owner has stated that the unprovenanced legacy artwork was AI-generated. They are **not** part of the verified source-art set and must be replaced with compatible, provenance-verified character animations before the game can be described as fully source-art-only:

- Arven: `arven_idle.svg`, `arven_run.svg`, `arven_run_alt.svg`, `arven_run_3.svg`, `arven_jump.svg`, `arven_fall.svg`, `arven_land.svg`, `arven_attack_ready.svg`, `arven_attack.svg`, `arven_attack_follow.svg`.
- Slime: `slime.svg`, `slime_move.svg`, `slime_move_3.svg`, `slime_attack.svg`, `slime_hit.svg`.
- Goblin: `goblin.svg`, `goblin_run.svg`, `goblin_run_3.svg`, `goblin_attack.svg`, `goblin_hit.svg`.
- Gorgul: `gorgul.svg`, `gorgul_attack.svg`, `gorgul_move_2.svg`, `gorgul_move_3.svg`, `gorgul_hit.svg`.
The four Aurelia presentation SVG files are no longer referenced at runtime, but remain on disk pending repository cleanup. The character SVGs above remain in use until compatible source-pack animations and mappings are integrated; do not silently substitute unrelated sprites.

## Policy

- Do not create game art with generative image models.
- Every third-party asset must have a verifiable human creator, source URL, license, and intended use recorded.
- Preserve source license text or an authoritative source record in the repository.
- Do not claim the entire project is AI-free until every existing asset is audited.
- Validate all new art in the actual Godot viewport at native gameplay scale before calling it finished.
