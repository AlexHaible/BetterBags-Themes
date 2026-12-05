---
paths:
  - "themes/next/Tide.lua"
  - "themes/next/KulTiran.lua"
  - "tools/next_kultiran.py"
  - "tools/spec/tide_spec.lua"
  - "tools/spec/tide_dump.lua"
---

## 35. The Races - Kul Tiran theme and its engine (`themes/next/KulTiran.lua`, `themes/next/Tide.lua`)

Asked (the user): "just like we had other snazzy themes in betterbags for glitch, frozen, papercraft, etc, we need to
make another really, really fancy theme for kul tirans. do some research on kul tiran architecture (boralus, proudmoore
admiralty, naval timber, ropework, tidesage motifs), and make it really glam like the others, with cool open and close
animations (maybe open is sails unfurling and catching the wind, and close is a huge wave crashing over the window and
dragging it under?) be super creative here. go nuts."

A new theme, key `RacesKulTiran` ("Races - Kul Tiran"). Its engine is this addon's own, the tenth `HeraldHooks.lua`
drives through `ns.PanelEngines`. TOC order: Herald, Forge, Bloom, Gizmo, Prism, Howl, Rift, Beacon, Magma, Tide, then
Scrap for Races - Mechagnome (next-themes-mechagnome.md §36), Brush for Races - Pandaren (next-themes-pandaren.md §37), Hatch for Races - Dracthyr (next-themes-dracthyr.md §38), Chisel for Races - Earthen (next-themes-earthen.md §39), Sunfire for Races - Blood Elf (next-themes-bloodelf.md §40), Wardrum for Races - Orc (next-themes-orc.md §41), Grave for Races - Undead (next-themes-undead.md §42), Stampede for Races - Tauren (next-themes-tauren.md §43), Hex for Races - Troll (next-themes-troll.md §44), Jackpot for Races - Goblin (next-themes-goblin.md §45), Siphon for Races - Nightborne (next-themes-nightborne.md §46), Avalanche for Races - Highmountain (next-themes-highmountain.md §47), Hunt for Races - Mag'har Orc (next-themes-maghar.md §48), Soar for Races - Zandalari Troll (next-themes-zandalari.md §49), Caravan for Races - Vulpera (next-themes-vulpera.md §50), Tangle for Races - Haranir (next-themes-haranir.md §51), Glaze for Aero Glass (next-themes-aeroglass.md §52), Genie for MacOS - Light (next-themes-macoslight.md §53), Expose for MacOS - Dark (next-themes-macosdark.md §54), Gilt for Art Deco (next-themes-artdeco.md §55), Zephyr for Races - High Order Skyborne (next-themes-highorderskyborne.md §56), Tempest for Races - Windshaper Skyborne (next-themes-windshaperskyborne.md §57), then
the hooks; next-themes-human.md §26 has the family's contract. The hooks needed no code change, only their header comment.

### The look (`themes/next/KulTiran.lua`, `tools/next_kultiran.py`, `textures/next/KulTiran/`)

Per the Warcraft wiki (warcraft.wiki.gg: Boralus, Kul Tiras, Kul Tiran (playable), Tidesages):
- **Boralus:** "roughhewn wooden planks", "sea-weathered" rooftops, "amber-lit windows and walkway lanterns", "iron-reinforced locks", great galleons in the harbor.
- **The heritage design:** its cut version had "a golden anchor".
- **Tidesages:** murals where "waves wrap around the Tidepriests".
- **Not described anywhere:** no page describes the Proudmoore crest, the flag or the sails. The emblem (an anchor over a ship's wheel, a rope round it), the wave-scroll inlay and the tidesage sigil are this theme's own design in that spirit.
- **Left out on purpose:** Boralus's "hanging colorful nautical flags" (no banners or cloth at rest). The sail appears only in the opening, as asked.

**At rest:**
- **Body:** dark ship's timber, planks running across with tar seams, a lantern's warmth at its top.
- **Inner side:** a twisted hemp rope.
- **Top and bottom:** along the top, a timber beam with a brass running-wave scroll. Along the bottom, a brass rail over sea-blue wave tiles.
- **By the title:** the emblem, with a lantern glow breathing behind it.
- **In the feather:** a tidesage sigil turning slowly in sea-green light, and a brass ship's lantern standing at the foot, its glow flickering.
- **Small bag:** the rope down both sides and brass corner plates, each drawn for its own corner.
- **Small parts:** sea spray for sparkles; timber tabs, the chosen one edged in brass; buttons of timber, navy and red lacquer.

**Text:** IM Fell English SC (`fonts/kultiran`, Igino Marini, SIL Open Font License; google/fonts' `IMFeENsc28P.ttf`, saved as `IMFellEnglishSC-Regular.ttf`):
- It is static (no `fvar` table).
- It has all of basic Latin and Latin-1, 89 of Latin Extended-A's 128, and no Cyrillic, so it is drawn in the eight Latin locales only.
- It is legible at 14 pixels, and tight but readable at 11.
- Its figures are old-style and its ß is small-cap "SS". So it is used only for display roles; counts and stacks keep the client's font.
- Races - Worgen ships IM Fell English, the same family; this is its small-caps cut.

### The data (`Panel.Tide`)

```
Tide = {
  Open = { Reveal = { from, to }, Away = { from, to },
    Yard = { Texture, Color, Alpha, BlendMode, Height, Tile },
    Sail = { Texture, Color, Alpha, BlendMode, Tile, Across, Down, Unfurl = { from, to }, Each, Fold, Pleat },
    Billow = { Time = { in, full, out, gone }, Lift, Pinch, Shade, Ripple, Waves, Speed },
    Wind = MOTES },
  Close = { Hide, Vanish = { from, to },
    Drag = { Texture, Color, Alpha, BlendMode, Count, Tile, In = { from, to }, Sink = { from, to }, Stagger, Deep },
    Wave = { Texture, Color, Alpha, BlendMode, Height, Tile, Sweep = { from, to } },
    Sea = { Texture, Color, Alpha, BlendMode, Count, Tile, Flow, Recede = { from, to }, Amp, Length, Speed },
    Foam = { Texture, Color, Alpha, BlendMode, Height },
    Spray = MOTES, Bubbles = MOTES },
}
MOTES = { Texture, Colors, Alpha, BlendMode, Count, Size, Born, Life, Rise, Drift, Stretch, Growth }
```

Keys: `ns.Tide.KEYS`, `OPEN_KEYS`, `YARD_KEYS`, `SAIL_KEYS`, `BILLOW_KEYS`, `MOTES_KEYS`, `CLOSE_KEYS`, `DRAG_KEYS`,
`WAVE_KEYS`, `SEA_KEYS`, `FOAM_KEYS`.

**`ns.Tide:Check(spec)`** works as the siblings' does: unknown keys, non-tables, kinds and what a run needs. `Rise`, `Drift` and `Growth` must be no less than nothing; `Stretch` must be 1 or more. It also refuses:
- **Parts without their base:**
  - `Yard` or `Billow` without `Sail`;
  - `Sea` or `Spray` without `Wave`;
  - `Foam` or `Bubbles` without `Sea`.
- **The open's timing:**
  - `Reveal` ending after `BUDGET` (0.95);
  - `Away` missing with `Sail`;
  - `Unfurl` ending after `Reveal`'s start;
  - `Each` longer than `Unfurl`;
  - `Away` starting before `Reveal`'s end;
  - the wind (`Billow.Time`) starting before `Unfurl`'s end, or not settled by `Reveal`'s start (the foot's lift and the sides' pinch leave the world showing under them).
- **The close's timing:**
  - `Vanish` ending after `Hide`;
  - `Drag.In` not up by `Vanish`'s start;
  - `Sink` starting before `In`'s end, or before the wave's `Sweep` has ended (the wave is what drags the bag under);
  - `Stagger` not shorter than `Sink`;
  - `Recede` starting before `Sweep`'s end.
- **Checked only by the spec:** the `Colors` lists and `Deep` are resolved against every shipped theme's palette by `tools/spec/tide_spec.lua`.

### The engine (`ns.Tide`, `themes/next/Tide.lua`)

**The family's means, as Magma.lua's:**
- Its layer is DIALOG, level 29, taking no mouse.
- `quad` mirrors, and turns a quad over judged on both triangles the client draws.
- `art` keeps art the right way round on a mirrored panel, tiled from the panel's own fill's corner (see The tiling origin).
- `strength` multiplies every part of a close.
- Nothing is drawn past the body.

**Opening (`Unfold`):**
- **The yard** spans the body's top, `Height` tall (capped to the body), from `Unfurl[1]`, its art tiling across at `Tile`.
- **The sail** is `Across` x `Down` cells (`run.cells`), shown from `Unfurl[1]`.
  - Row k opens over `Each` from `Unfurl[1] + (k - 1) * (span(Unfurl) - Each) / (Down - 1)`.
  - A row is `Fold` of its height until open. Its art is a whole row's, squashed into the fold.
  - Its colour darkens by `Pleat * (1 - open)`, odd rows by 0.35 of that, so the folds pleat light and dark.
  - It is not rolled down: the Human theme's banner (Herald.lua) unrolls from a rod, and this must not read the same.
- **Every vertex is computed once** and shared by the four cells round it, so the sail cannot tear.
- **The wind** (`b = envelope(Billow.Time)`), with `u` across and `v` down the body:
  - the sides draw in by `Pinch * b * sin(pi v)`, toward the middle;
  - the foot lifts by `Lift * b * sin(pi u) * v^2`;
  - ripples move it by `Ripple * b * sin(pi u) * sin(pi v) * sin(2 pi (Waves u + Speed t))`, running toward the inner side.
- **The caps.** Each pull is capped so no cell folds over, whatever the numbers: pinch at `w / 8`, lift at `h / 16`, ripple at `h / (4 pi (1 + 2 Waves))`. That keeps both triangles of every cell wound the right way; the spec checks it with every pull at 900.
- **Shading:** column i is darkened by `Shade * b * (1 - sin(pi (i - 0.5) / Across))`, its edges darkest.
- **The reveal.** The panel shows over `Reveal`; sail and yard fade over `Away` (the canvas giving way to the timber under it).
- **Wind streaks** are motes drifting toward the inner side.

**Closing (`Raise`):**
- **The columns.** The body becomes `Count` columns of its own art (`run.columns`) over `In`, as the panel fades and hides.
- **The sink.** Each boundary (`run.bounds`) starts at smoothed noise over `Stagger` from `Sink[1]` (four smoothing passes, spread from 0 to 1, as Magma's). Its top goes down the whole body, smoothstep over `span(Sink) - Stagger`.
- **The art is cut, not squashed:** what was at the body's top is at the column's top, and the rest is cut off at the bottom, so the bag is dragged down. Its colour mixes to `Deep`, its own alpha kept.
- **The wave** is a strip `Height` tall (capped to the body), tiling across at `Tile`. Its top edge falls from `Height` above the body's top to its bottom over `Sweep`, x squared (faster and faster), so the strip's bottom enters first. That bottom carries the art's top rows (spray, the curling lip): the crest leads. The art's deep rows sit at the strip's top, where the sea behind meets it. It is clipped to the body, its art cut to match.
- **Where the sea reaches down to:**
  - nowhere before the wave;
  - half way into the strip while it crashes;
  - the bottom once it has.
- **The sea's level** falls from `Amp` above the body's top to `Amp` below its bottom, smoothstep over `Recede`.
- **The sea** is `Count` columns:
  - each from its surface (a travelling wave: `Amp`, capped at `h / 8`; `Length`; `Speed`; measured from the inner side so it mirrors) down to where it reaches;
  - its art tiles at `Tile` and flows toward the inner side at `Flow` (the sign follows the mirror).
- **Foam** runs `Height` deep under the surface, its art from the surface down, only once the sea drains.
- **Spray** is never drawn where the wave has not reached.
- **Bubbles** are never drawn above the sea's lowest trough, nor where the wave has not reached.
- **The sea's art** always repeats, `Tile` or not, since it flows.

**Times:** `OpenLock` and `OpenTime` are `Reveal[2]`; `CloseTime` is `Hide`. `ClearTime` is the latest end of the parts present.

**Motes:**
- Each is born where it can rise its `Life` at `Rise` and drift its `Life` toward the inner side at `Drift` without leaving the body; both speeds are slowed to the room there is.
- Each is drawn out `Stretch` times as wide, no wider than the body.
- Each comes in and out as `sin(pi * age / Life)`.

**Races - Kul Tiran's numbers:**
- **Open:**
  - The yard is 22 tall from 0.04.
  - The sail is 8 x 12 cells, each row shaken out over 0.12, all by 0.36, folds 0.08 of a row, pleat 0.45.
  - The wind fills it from 0.36 to 0.62: lift 60 (capped at h / 16), pinch 30, shade 0.35, ripple 14, 1.2 waves at 2.2 a second. Fourteen wind streaks fly.
  - The bag shows from 0.62 to 0.86; the canvas fades by 0.94.
- **Close:**
  - Eighteen columns are up by 0.12; the bag fades 0.14 to 0.3 and hides at 0.32.
  - A wave 240 tall crashes down from 0.06 to 0.4.
  - The bag sinks from 0.4 (stagger 0.25), turning sea blue (`DeepSea`), all gone by 1.05.
  - The sea is see-through (`Alpha` 0.65 over the art's 0.85), flowing at 60. It drains from 0.95 to 1.45, waves 14 high and 220 long, with foam 26 deep.
  - Twenty-four sprays and 18 bubbles.

**Why the wave is tall, the sea see-through and the deep light.** The first storyboards showed:
- a wave 150 tall read as a thin foam line, not a huge wave;
- a nearly opaque sea over a navy deep hid the bag the moment it started sinking, so the "dragging under" was never seen.
- **Cost, full size:** an open takes 8 x 12 + 1 + 14 = 111 textures; a close takes 18 + 18 x 2 + 1 + 24 + 18 = 97.

### Coverage

- `tools/spec/tide_spec.lua` (58 tests), by group:
  - **Loading and Check:** every rule above, plus the shipped theme with its palette names.
  - **The theme's say:** times, and the clear time with each part alone.
  - **The layer.**
  - **The sail:**
    - the reveal, the yard, the folds, shaken out row by row, the pleats;
    - every vertex under the wind at three times, settled flat, the cells joined;
    - the wind streaks, the fade;
    - mirrored, the canvas the right way round, the panel's scale, lingering, a theme going.
  - **The wave:**
    - the fade, the columns tiling the body;
    - the wave's strip clipped and its art cut, the sea filling behind it and flowing toward the inner side on either side;
    - each column's sinking top, cut art, deep colour and own alpha;
    - the drain, its wavy surface and foam;
    - spray only where the wave has been, bubbles only in the sea;
    - every part at the panel's strength, mirrored, the panel's scale, lingering.
  - **Kept whole and inside the body:**
    - a small bag, both sides, both phases, oversized numbers, every 0.01 s;
    - both triangles of every quad, with the theme's numbers and with every pull at 900;
    - the wrap modes.
  - **The bug review:** below.
  - **Runs.**
- **Mutants:** 15 were run while writing it. Two survived first (the sea's flow on a mirrored panel, a column's own `Alpha`) and led to tests; all are now caught.
- `tools/spec/herald_hooks_spec.lua` (63, 3 new):
  - on BetterBags' real backpack, shaken out where it rests and saying it has shown at its `Reveal`'s end;
  - dragged under where it stands, hidden at `Hide`, lingering and given back as it opens again;
  - mirrored on the bank;
  - the engines in TOC order, with `OnError` on all ten.
- Storyboards from the real engine (`tools/spec/tide_dump.lua`).

### The bug review

An independent review of `Tide.lua` and its theme data:
- It ran 46 mutants and traced the theme's own numbers every 0.01 s, on a 218x300 body at scale 0.7, both sides, both phases.
- It found nothing past the body, no NaN through the sea's guards, no hand-off gap, and no cell folded with any `Waves` (20, -3, -0.5), grid or body tried.
- Every finding was reproduced and fixed test-first:

1. **The wave came down led by its hard, opaque bottom edge,** not its crest. The art's deep rows entered the body first, and the lip showed only a third of the way in. Now the art's top rows (spray, the lip) are at the strip's bottom, which leads.
2. **Bubbles born before the wave rose in the dry body** (numbers `Check` takes, though the theme does not ship them). Now they are drawn only where the wave has reached.
3. **A sea with no `Tile` smeared** its clamped edge texels as it flowed. Now the sea's art always repeats.
4. **Tests that could not fail,** each now caught:
   - the sea's drain in the clear time alone;
   - the foam's art when cut off at the sea's floor;
   - many, few and backward `Waves`.

Left as they are:
- **A straight cut where the sea's surface crosses the body's top or bottom inside one column:** the clipped corners are joined by a line rather than the curve, a sliver of at most 2.16 units.
- **Mutants with no effect:** the caps on `Amp`, the wave's `Height` and the foam's `Height` (the drawing is clipped to the body anyway); the smoothing passes; the close's `t >= Hide`.

The fixes are local to the drawing and add no state, so a second review of them alone was skipped.

### The tiling origin

The body's art on the dragged columns now tiles from the panel's own fill's corner (`panel:FillRect()`, read once in `Begin`
before any piece's art is laid; it reaches OVERREACH past a docked full bag's screen edge, and a `Panel.Fill` inset moves
it), else the body's top left, as Tempest (next-themes-windshaperskyborne.md §57) does, so on a docked bank the art no
longer jumps where the columns take over from the panel (`runProto:art`, measured on the screen). Only tiled art moves: with no tile, `art` keeps
the body's share. The engine's other tiled parts (the yard, the sail, the wave and the sea) tile from the same corner, so they stay on the art they lie
over; none hands over to a rest ornament. A panel without `FillRect`, or with it returning nil, keeps the body's corner.
Covered by `tools/spec/tide_spec.lua` ("on the bank tiles the dragged columns from where the panel's own fill starts"): both sides,
the close (the only phase with the body's art), the fill's corner off the body's on both sides and above its top, and with no `FillRect` or a nil one; seen
red on the left first, and mutants ignoring the fill's top, using the body's left, or getting only the left wrong each
fail.

### Not done, not known

- **Not seen in game:**
  - the look, the font at the UI scales the pixel rules cover;
  - the cost of a run;
  - how the client's two triangles draw a sail cell bent by the wind (its art's interpolation across a cell is the client's);
  - the body's art at the hand-off (its origin is now the fill's corner, tested; its repeat, 256 against the fill's file size, only seen in game).
- **Per-frame garbage tables** (as the siblings').
