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

## Policy

- Do not create game art with generative image models.
- Every third-party asset must have a verifiable human creator, source URL, license, and intended use recorded.
- Preserve source license text or an authoritative source record in the repository.
- Do not claim the entire project is AI-free until every existing asset is audited.
- Validate all new art in the actual Godot viewport at native gameplay scale before calling it finished.
