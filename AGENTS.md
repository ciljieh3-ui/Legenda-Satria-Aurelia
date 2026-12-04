# Agent guidance — Legenda Satria Aurelia

## Product contract
- Engine: Godot 4.7, GDScript 2, 2D side-scrolling Action RPG.
- Target: Android landscape first; desktop editor builds are for development only.
- Preserve the known original story sequence and named story anchors. Do not invent claims that missing regional dialogue was present in the source.
- Replace all original HTML-era visual assets; create a coherent new art set.
- Keep the game lightweight for entry-level Android hardware. Never promise a frame rate or compatibility without device measurements.

## Visual direction
- High-craft hand-authored pixel-art language: deliberate pixel clusters, controlled palette, readable silhouettes, consistent light direction, material-specific value grouping, and animation frames aligned to a shared grid.
- Avoid primitive geometric stand-ins as shipped art, random mixed-style assets, fake pixel filters over vector art, noisy outlines, generic gradients, and decorative UI clutter.
- Approve one representative character/environment style target at native gameplay scale before expanding the asset family.
- Build assets as coherent families (player, enemies, bosses, tiles, props, UI) and validate them together in a real scene.
- Use licensed assets only when the license and source are recorded. Prefer original art; never reuse assets from the legacy HTML project.
- **No generative-AI game art.** Every imported asset must have a verifiable human creator, source URL, exact version/hash, and preserved license. Record intended usage and inspect visual compatibility before integrating it into a shipped scene. Do not claim the whole project is AI-free until every existing asset has been audited.

## Engineering rules
- Keep scenes composable and scripts typed. Gameplay state must have one source of truth.
- Separate gameplay, presentation, progression, save data, and UI responsibilities.
- Avoid giant all-in-one scene scripts and placeholder systems presented as finished features.
- Every visible control must work. Every advertised region, boss, item, skill, save feature, and ending must be implemented and tested before being called complete.
- Keep touch controls comfortable in landscape and test safe-area/layout behavior at multiple aspect ratios.
- Preserve the Compatibility renderer and nearest-neighbor pixel presentation unless a measured test justifies a change.

## Verification contract
- Run Python story-contract and static-project tests.
- Run Godot import, GDScript parse/compile, and headless scene smoke tests whenever a Godot binary is available.
- Capture screenshots from the actual running Godot scene; never label a mockup, generated illustration, or composited asset preview as gameplay capture.
- Android APK export and OPPO A16 performance are NOT VERIFIED until built and tested on the device.
- Report exact commands, results, and anything NOT VERIFIED. Do not weaken tests to manufacture a pass.

## Recommended external game-development skills
Source: https://github.com/gamedev-skills/awesome-gamedev-agent-skills (Apache-2.0).
For a local coding-agent workspace, install the router plus the relevant Godot, art, UI, platformer, and RPG skills with:

```bash
npx skills add gamedev-skills/awesome-gamedev-agent-skills --skill router --skill godot-gdscript --skill godot-nodes-scenes --skill godot-2d-movement --skill create-game-assets --skill game-ui-ux --skill platformer --skill rpg
```

The upstream installer currently requires Node.js 22.20 or later. Keep the skill set focused; do not install unrelated engine skills.
