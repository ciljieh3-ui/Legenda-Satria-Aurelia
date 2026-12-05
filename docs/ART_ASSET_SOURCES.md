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

- The project owner confirmed the following unprovenanced artwork was AI-generated. All are now deleted from the playable branch: `goblin_forest_props.svg`, `goblin_forest_environment.svg`, `goblin_forest_foreground.svg`, `aurelia_environment.svg`, `aurelia_foreground.svg`, `aurelia_sky.svg`, and `aurelia_logo.svg`.
- Their runtime references are absent. The forest uses the documented, unmodified Karisori Studio CC0 source layers for source imagery; spring mushrooms, gate mechanisms, rune markings, altar details, city silhouette, sky gradient, title, and understory accents are rendered with native Godot nodes or drawing primitives.
- The retired files are not kept as fallbacks or hidden dependencies.
- The machine-readable inventory is `docs/ASSET_PROVENANCE_MANIFEST.json`; `tests/art_asset_audit.py` checks every file under `assets/`, all runtime references, file presence, and classification. The audit deliberately reports temporary character AI assets rather than claiming the project is fully source-art-only.

## Legacy character artwork still awaiting replacement

The following SVGs are still referenced by gameplay code. The project owner has stated that the unprovenanced legacy artwork was AI-generated. They are **not** part of the verified source-art set and must be replaced with compatible, provenance-verified character animations before the game can be described as fully source-art-only:

- Arven: `arven_idle.svg`, `arven_run.svg`, `arven_run_alt.svg`, `arven_run_3.svg`, `arven_jump.svg`, `arven_fall.svg`, `arven_land.svg`, `arven_attack_ready.svg`, `arven_attack.svg`, `arven_attack_follow.svg`.
- Slime: `slime.svg`, `slime_move.svg`, `slime_move_3.svg`, `slime_attack.svg`, `slime_hit.svg`.
- Goblin: `goblin.svg`, `goblin_run.svg`, `goblin_run_3.svg`, `goblin_attack.svg`, `goblin_hit.svg`.
- Gorgul: `gorgul.svg`, `gorgul_attack.svg`, `gorgul_move_2.svg`, `gorgul_move_3.svg`, `gorgul_hit.svg`.
The character SVGs above remain temporarily referenced until compatible, provenance-verified replacements and animation mappings are integrated. Do not silently substitute unrelated sprites or remove the current files before the replacement is connected and checked.

## Policy

- Do not create game art with generative image models.
- Every third-party asset must have a verifiable human creator, source URL, license, and intended use recorded.
- Preserve source license text or an authoritative source record in the repository.
- Do not claim the entire project is AI-free until every existing asset is audited.
- Validate all new art in the actual Godot viewport at native gameplay scale before calling it finished.


## Release eligibility gate

The development branch may temporarily keep the legacy character files so gameplay work can continue, but they are not approved for distribution. The audit has two modes:

- `python tests/art_asset_audit.py` checks that every asset is classified, all declared files exist, retired artwork is absent, and runtime references do not point to retired files.
- `python tests/art_asset_audit.py --release` additionally fails while any owner-confirmed AI-generated asset remains in the runtime inventory.

The Android APK workflow runs the strict mode before export and publication. This is intentional: a successful development contract run is not permission to distribute a build containing the temporary character artwork. The release gate can only pass after each character replacement is imported from an identifiable source with a verified license, runtime animation references are migrated, and the old files are removed from the repository.

## Character migration acceptance checklist

A replacement is not accepted merely because it looks similar. Each character family must meet all of these conditions:

1. The source page identifies the human creator or studio and the exact asset pack.
2. The pack's license is recorded locally and permits the intended use.
3. The source explicitly discloses that the artwork was not generated with AI; an unclear disclosure is not treated as proof.
4. The original downloaded files are retained without destructive edits; any derived crops or atlas metadata are reproducible.
5. Idle, locomotion, airborne, attack/wind-up, and hit/reaction states are mapped only where the source pack actually supplies them. Missing states must not be fabricated or falsely attributed.
6. Frame dimensions, transparency, pivot/foot alignment, and nearest-neighbour rendering are checked at the game's native 480×270 viewport.
7. Gameplay code and tests are migrated before the confirmed-AI files are deleted.
8. The normal provenance audit and strict release audit both pass.

No character file is considered migrated until its exact repository path appears under `verified_source_assets` with creator, source URL, license, and intended use.