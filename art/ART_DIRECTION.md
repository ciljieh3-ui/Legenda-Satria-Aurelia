# Legenda Satria Aurelia — Art Direction

## Visual identity

**Direction:** Aurelia, the Duskbound Kingdom — a grounded 16-bit-inspired pixel-art adventure with a royal frontier atmosphere. The world should feel inhabited, old, and geographically distinct rather than assembled from repeated platform-game props.

## Technical frame

- Engine: Godot 4.7, 2D side view
- Internal viewport: 480 × 270
- Display: 16:9, nearest-neighbour pixel filtering
- Character reference canvas: 48 × 64 px
- Environment reference canvas: 480 × 270 px
- Target: Android first; retain readable silhouettes and UI at phone scale
- Existing collision dimensions and gameplay contracts remain authoritative unless a measured change is approved

## Palette roles

| Role | Colour | Use |
|---|---|---|
| Midnight | `#111F3A` | deep sky, outlines, UI foundation |
| Blue slate | `#253B56` | armour shadows, distant architecture |
| Steel | `#758DA0` | armour midtones |
| Pale steel | `#C4CDD0` | focal highlights |
| Royal gold | `#D8B86A` | trim, lamps, important details |
| Warm stone | `#8A7159` | city architecture |
| Moss | `#4B9C62` | living forms and forest accents |
| Spell cyan | `#7DD7EF` | rare magical feedback only |

Use dark-to-light value grouping to keep the player readable against the environment. Cyan is a focal accent, not a general decoration.

## Shape, lighting, and detail

- Player: compact, upright silhouette; layered royal-blue cloth, steel-toned armour, restrained gold trim.
- Enemies: distinct body proportions and readable faces; do not recolour one silhouette to fake variety.
- Architecture: layered stone masses, narrow towers, roof breaks, banners, warm window lights, and landmarks that orient the player.
- Lighting: cool blue shadows with a restrained amber dusk horizon. Keep light direction consistent across characters and scenery.
- Pixel clusters: crisp edges, intentional cluster sizes, no accidental one-pixel noise, no smooth vector gradients in pixel-art focal assets.
- Detail density: highest on the player and nearby interactables; medium on foreground architecture; low on distant silhouettes.

## UI language

Use the existing dark-navy and muted-gold identity as a foundation. Panels should have clear hierarchy, restrained borders, readable type, and generous spacing. Avoid emoji-as-icons, excessive ornamental borders, generic glass effects, and stacked status pills.

## Anti-slop acceptance rules

- Every asset must serve a gameplay, navigation, identity, or atmosphere purpose.
- No random glow, filler particles, repetitive building silhouettes, arbitrary gradients, or decorative noise.
- No unrelated art styles mixed in the same scene.
- No fake animation: idle, movement, and action poses must visibly differ while preserving the same silhouette and costume.
- Review assets at native 480 × 270 gameplay scale, not only enlarged.
- Do not claim a visual pass until the assets have been opened in Godot and inspected in context.

## Current implementation scope

The first art pass refines Arven's idle/run/action sprite family, the two existing creature sprites, and the Aurelia dusk backdrop. It does not claim a complete tileset, final animation set, or final level art.


## Parallax depth pass

The opening Aurelia route now has a dedicated camera-following backdrop layer. Mountain ridges, distant spires, and restrained cloud bands move at a slower rate than the foreground to establish depth without competing with the city landmarks. The layer is deliberately geometric and low-contrast; it is an interim authored environment layer, not a substitute for the reviewed external forest/building packs. Runtime composition and mobile readability still require an in-engine visual pass.


## Architecture detail pass

The Aurelia city facade pass adds restrained stone jointing, framed amber windows, tower crenellations, and a small number of heraldic banners. Detail density stays concentrated on readable landmarks; the existing collision and traversal geometry is unchanged. This is authored in-engine pixel geometry and still requires Godot runtime review at native viewport size.


## Street population pass

Three distinct unarmed civilian silhouettes now occupy selected points along the opening city route. Their scale, robe palette, headwear, and shadow are intentionally varied to make the city feel inhabited without competing with Arven or changing collision/gameplay behavior. The silhouettes are authored project geometry and require a native-size Godot visual review.


## Player motion feedback pass

Arven now distinguishes grounded movement, airborne travel, idle breathing, and active action with small whole-pixel offsets. Temporary damage protection also has a restrained visibility cue. The animation uses the existing sprite family and preserves the original character design; final motion quality must be reviewed in Godot at native scale.


## Aurelia dusk depth and street life

The backdrop separates distant ridge, mountain, and spire movement into independent camera rates. Low-opacity horizon bands and slow cloud drift add atmospheric motion without full-screen particle systems. Two market stalls add readable street-life landmarks to the opening city route. These are authored Godot pixel-geometry details, not imported third-party art; native-resolution in-engine review remains pending.


## Arven motion polish

Arven retains the established 48x64 pixel-art silhouette and navy/steel/gold palette. Motion response adds restrained idle breathing, run-cycle bob and squash/stretch, and distinct airborne/attack stances through Sprite2D transforms. Effects are deliberately subtle at the 480x270 logical resolution to avoid noisy movement on mobile.


## Environment family pass — December 2026

- Aurelia's opening city is now represented by one authored 2280 × 230 SVG environment family asset. It uses the established dusk palette, warm limestone, slate roofs, heraldic cloth, amber windows, and consistent left-lit pixel clusters. The existing ground collision and platform layout remain separate and unchanged.
- Hutan Goblin has a distinct 2280 × 270 concept environment in a deep-canopy palette: overlapping old-growth trunks, root silhouettes, mossy ruins, fungi, hanging vines, and a single stone shrine landmark. It is an art-direction asset for the next region, not yet a playable level.
- A 256 × 128 forest prop sheet groups trees, mushrooms, rocks, roots, and ruin details on a consistent 48 px cell rhythm. Props remain original project artwork; no external pack is redistributed.
- Review remains pending until the assets are imported and inspected in a running Godot scene at 480 × 270. SVG source dimensions do not substitute for runtime visual approval.


## Character and creature animation family pass

- Arven's run cycle alternates two distinct leg poses on the same 48 × 64 canvas; idle and action remain separate states.
- Slime, goblin, and Gorgul each have a second authored pose on the same canvas as their base sprite. The enemy controller selects frames by creature type and movement state, rather than relying on scale-only bobbing.
- These are two-frame movement cycles, not a claim of full production animation coverage. Dedicated hit, attack, death, and richer idle frames remain future work and require native-scale review.


## Landmark and foreground prop pass

- Aurelia's foreground layer now groups street lamps, market counters, crates, carts, civilian silhouettes, and heraldic cloth on the same 2280 × 230 world canvas as the city architecture.
- Hutan Goblin receives a separate foreground layer with root masses, fallen timber, fungi, ground plants, a broken crossing, and a stone shrine. It remains a region design asset until the playable forest level is implemented.
- Foreground and architecture layers share the same crisp-edge rendering, scale, and left-to-right scene coordinates.
