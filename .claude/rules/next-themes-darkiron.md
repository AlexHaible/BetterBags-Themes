---
paths:
  - "themes/next/Magma.lua"
  - "themes/next/DarkIron.lua"
  - "tools/next_darkiron.py"
  - "tools/spec/magma_spec.lua"
  - "tools/spec/magma_dump.lua"
---

## 34. The Races - Dark Iron Dwarf theme and its engine (`themes/next/DarkIron.lua`, `themes/next/Magma.lua`)

Asked (the user): "just like we had other snazzy themes in betterbags for glitch, frozen, papercraft, etc, we need to
make another really, really fancy theme for dark iron dwarves. do some research on dark iron architecture (shadowforge
city, blackrock depths, molten forges, black iron), and make it really glam like the others, with cool open and close
animations (maybe open is the window cooling from flowing lava into cracked obsidian, and close is it melting back down
into magma that drips and pools away?) be super creative here. go nuts."

A new theme, key `RacesDarkIronDwarf` ("Races - Dark Iron Dwarf"). Its engine is this addon's own, the ninth
`HeraldHooks.lua` drives through `ns.PanelEngines` (TOC order: Herald, Forge, Bloom, Gizmo, Prism, Howl, Rift, Beacon,
Magma, then Tide for Races - Kul Tiran, next-themes-kultiran.md §35, and Scrap for Races - Mechagnome, next-themes-mechagnome.md §36, and Brush for Races - Pandaren, next-themes-pandaren.md §37, and Hatch for Races - Dracthyr, next-themes-dracthyr.md §38, and Chisel for Races - Earthen, next-themes-earthen.md §39, and Sunfire for Races - Blood Elf, next-themes-bloodelf.md §40, and Wardrum for Races - Orc, next-themes-orc.md §41, Grave for Races - Undead, next-themes-undead.md §42, Stampede for Races - Tauren, next-themes-tauren.md §43, Hex for Races - Troll, next-themes-troll.md §44, Jackpot for Races - Goblin, next-themes-goblin.md §45, Siphon for Races - Nightborne, next-themes-nightborne.md §46, Avalanche for Races - Highmountain, next-themes-highmountain.md §47, Hunt for Races - Mag'har Orc, next-themes-maghar.md §48, Soar for Races - Zandalari Troll, next-themes-zandalari.md §49, and Caravan for Races - Vulpera, next-themes-vulpera.md §50, Tangle for Races - Haranir, next-themes-haranir.md §51, Glaze for Aero Glass, next-themes-aeroglass.md §52, Genie for MacOS - Light, next-themes-macoslight.md §53, Expose for MacOS - Dark, next-themes-macosdark.md §54, Gilt for Art Deco, next-themes-artdeco.md §55, Zephyr for Races - High Order Skyborne, next-themes-highorderskyborne.md §56, Tempest for Races - Windshaper Skyborne, next-themes-windshaperskyborne.md §57, then the hooks; next-themes-human.md §26 for the family's contract). The hooks needed no code change, only their
header comment.

### The look (`themes/next/DarkIron.lua`, `tools/next_darkiron.py`, `textures/next/DarkIron/`)

Per the Warcraft wiki (warcraft.wiki.gg: Shadowforge City, Blackrock Depths, Dark Iron dwarf (playable)):
- Shadowforge City lies "deep within" Blackrock Mountain and "above the Molten Core".
- Dark Iron ore is smelted there, at the black forge.
- The depths are "lava-lined".
- The race's motto is "Upon hammer and anvil, our kingdom was forged".

No page describes how the city, its glyphs or the heritage armour look. The stepped lintels, rune slots, molten seams and
the emblem are this theme's own design in that spirit. The emblem is an anvil, a hammer and a flame in a stepped
hexagonal frame; it is no copy of a game crest.

**At rest:**
- **Body:** black iron (average 0.08, 0.065, 0.06), faintly hammered, with hairline cracks whose embers glow deep in them.
- **Inner side:** a 24-wide black iron rail. Its open channel shows a lava stream (`channel.png`) scrolling down under it (`Motion.Scroll`, tiled span).
- **Top and bottom:** along the top, a stepped lintel with glowing rune slots. Along the bottom, a band of crusted slag glowing through its cracks.
- **By the title:** the emblem, with a forge glow flickering behind it (`Flicker`).
- **Feather:** a lavafall (a tiled span outside the body, scrolling, ADD) pours into the coals of a forge under an anvil, its fire flickering behind it and a glow pulsing round it.
- **Small bag:** the rail and its lava down both sides, with black iron brackets drawn for each corner.
- **Small parts:** embers for sparkles; black iron tabs, the chosen one heated; buttons of iron, heated iron and crimson-hot iron, in three pieces.

Display text is Pirata One (`fonts/darkiron`, SIL Open Font License, from google/fonts `ofl/pirataone`; a static TTF):
- Basic Latin is complete.
- Of Latin-1 it lacks only U+00BC and U+00BE.
- It has 127 of Latin Extended-A's 128, and no Cyrillic.
- So it is drawn in the eight Latin locales only (`Locales`); other locales draw the client's font.
- A render at 11, 14 and 22 pixels read cleanly. The sizes are a little larger than Lightforged's, because the face is condensed.

**The generator:** standard library only, seeded, byte-identical between runs. It checks:
- every file is a power-of-two RGBA PNG at its listed size;
- every tile wraps seamlessly;
- the body's average;
- crust and cracks agree (0 of 65536 pixels disagree);
- the three-piece buttons' middles are uniform.

The rim (`rim.png`) was added after the storyboards (below).

### The data (`Panel.Magma`)

```
Magma = {
  Open = { Reveal = { from, to }, Away = { from, to },
    Lava = { Texture, Alpha, BlendMode, Tile, Flow, Pour = { from, to }, Ramp = { palette names } },
    Lip = { Texture, Color, Alpha, BlendMode, Height },
    Crust = { Texture, Color, Alpha, BlendMode, Tile, Across, Down, Cool = { from, to }, Each, Spread },
    Cracks = { Texture, Color, Alpha, BlendMode, Tile, Embers },
    Steam = MOTES, Sparks = MOTES },
  Close = { Hide, Vanish = { from, to },
    Heat = { Texture, Color, Alpha, BlendMode, Light = { in, full, out, gone } },
    Columns = { Texture, Color, Alpha, BlendMode, Count, Tile, In = { from, to }, Melt = { from, to }, Stagger, Sag, Glow },
    Rim = { Texture, Color, Alpha, BlendMode, Height },
    Drips = { Texture, Color, Alpha, BlendMode, Count, Size = { least, most }, Born = { from, to }, Life, Fall, Stretch },
    Pool = { Texture, Color, Alpha, BlendMode, Height, Fill = { from, to }, Drain = { from, to }, Cold },
    Smoke = MOTES, Embers = MOTES },
}
MOTES = { Texture, Colors, Alpha, BlendMode, Count, Size, Born, Life, Rise, Growth }
```

Keys: `ns.Magma.KEYS`, `OPEN_KEYS`, `LAVA_KEYS`, `LIP_KEYS`, `CRUST_KEYS`, `CRACKS_KEYS`, `MOTES_KEYS`, `CLOSE_KEYS`,
`HEAT_KEYS`, `COLUMNS_KEYS`, `RIM_KEYS`, `DRIPS_KEYS`, `POOL_KEYS`.

**`ns.Magma:Check(spec)`** works as the siblings' does: unknown keys, non-tables, kinds and what a run needs, each as `"Panel.Magma.<path>: problem"`. It also refuses:
- **Parts without their base:**
  - `Lip` or `Crust` without `Lava`;
  - `Cracks` without `Crust`;
  - `Heat`, `Rim` or `Drips` without `Columns`.
- **The open's timing:**
  - `Reveal` ending after `BUDGET` (0.95, the second a bank waits for its panel);
  - `Away` missing with `Lava`;
  - `Lava.Pour` ending after `Reveal`'s start (the world would show through the panel coming in);
  - `Away` starting before `Reveal`'s end;
  - `Crust.Cool` ending after `Away`'s start;
  - `Each` longer than `Cool`.
- **The close's timing:**
  - `Vanish` ending after `Hide`;
  - `Columns.In` not up by `Vanish`'s start;
  - `Melt` starting before `In`'s end;
  - `Stagger` not shorter than `Melt`;
  - `Pool.Drain` starting before `Fill`'s end.
- **Checked only by the spec:** BetterBags' own `Check` does not walk `Ramp`, `Colors`, `Glow` or `Cold`, so `tools/spec/magma_spec.lua` resolves every shipped theme's against its palette.

### The engine (`ns.Magma`, `themes/next/Magma.lua`)

**The family's means:**
- Pooled 1 x 1 textures on its own layer (DIALOG, level 27, no mouse), corners moved with `SetVertexOffset`, drawn without the client's sharpening.
- `quad` mirrors about the body's middle and turns a quad over when the mirror leaves it the wrong way round, judged on both triangles the client draws (UL LL UR, and LR UR LL) summed, so a quad with no first triangle (a column with one boundary fully down) is still wound right.
- `art` lays art that tiles the body from the panel's own fill's corner (else the body's left), measured on the screen, so a mirrored panel's art is the right way round (see The tiling origin).
- A run keeps its spec as it began.
- `strength` (the panel's alpha at `Begin`) multiplies every part of a close.
- **Nothing is drawn past the body**, on any side, at any size or scale. The spec checks it on a small bag with oversized numbers.

**Opening (`Unfold`):**
- **The cells.** The body is `Across` x `Down` cells, numbered row by row from the top, each with lava, crust and cracks textures (`run.cells`).
- **The pour.** The lava's front comes down from the body's top, smoothstep over `Pour`. A cell is drawn from its top to the front, and hidden until the front reaches it.
- **The lava's art.** It tiles at `Tile` and flows down at `Flow` units a second (`v` less `Flow * t / Tile`). It stops flowing once its cell is half cooled (`min(t, start + Each / 2)`, closed form).
- **When a cell cools.** It starts at `Cool[1] + (span(Cool) - Each) * ((1 - Spread) * inward + Spread * random)`:
  - `inward` is how far in the cell's middle is, as a share of half the body's smaller side, so the edges cool first;
  - the latest start is `Cool[2] - Each`, so every cell has cooled by `Cool[2]`;
  - `Check` and `ClearTime` rely on that.
- **How it cools,** with `k` the share of its `Each` gone:
  - the lava's colour runs evenly along `Ramp`, opaque (`BLEND`: it cools by colour, never by alpha);
  - the crust comes in from 0.15 to 0.85 of `k`;
  - the cracks (ADD, the crust's tile, the same network as the crust's holes) light from 0.1 to 0.5 of `k`, and die over `Embers` once the cell has cooled.
- **The lip.** It is `Height` tall at the front, clipped to the body, and fades over the last fifth of the pour.
- **Steam and sparks** are motes (below).
- **The reveal.** The panel shows over `Reveal`; lava, crust and cracks fade together over `Away`.

**Closing (`Raise`):**
- **The columns.** The body becomes `Count` columns of its own art (`run.columns`), coming in over `In` as the panel fades over `Vanish` and hides at `Hide`.
- **The melt front.** Each of the `Count + 1` boundaries (`run.bounds`) has its own start, `Melt[1] + Stagger * ((1 - Sag) * noise + Sag * edge)`:
  - `noise` is random per boundary, smoothed four times over its neighbours and spread from 0 to 1;
  - `edge` is how far the boundary is from the middle, so the middle goes first.
- **The slump.** Each boundary's top comes down the whole body, smoothstep over `span(Melt) - Stagger`.
- **Drawing a column.** It runs from its two boundary tops to the body's bottom, its whole art squashed into it. Its colour mixes to `Glow` by its mean melted share; its own alpha is kept.
- **Heat** is drawn in each column (`col.heat`, ADD). It reaches up to the lower of the column's top and the heat's front (rising over `Light[1..2]`), its art by height in the body (`v` 0 at the top, 1 at the bottom).
- **The rim** (`col.rim`, ADD) runs `Height` deep along the column's top, its art from its top, once the column has started to melt.
- **Drips.** Each hangs from the melting top at its x as it is now (`run:meltTop(x, t)`, never above the body's top), sinking with it. It falls `Fall` units a second squared below it, stretches by `Stretch` over its `Life`, fades over the last fifth of it, and goes once its foot passes the bottom.
- **The pool** rises `Height` (capped to the body) over `Fill`, then drains to the middle over `Drain`. Its width falls to nothing, its colour mixes to `Cold`, and it fades over the second half of the drain.
- **Smoke and embers** are motes.

**Motes.** Each is born across the body, low enough to rise its `Life` without leaving it:
- its largest size (with `Growth`) is capped to the body;
- its speed is capped to the room left;
- it grows by `Growth` over its life, and comes in and out as `sin(pi * age / Life)`;
- `Rise` is no less than nothing: a mote never falls;
- in an open, none is drawn while any of it is below the lava's front.

**Times:**
- `OpenLock` and `OpenTime` are `Reveal[2]`; `CloseTime` is `Hide`.
- `ClearTime` is the latest end of the parts present.
- `Linger`, `Step`, `ReleasePanel`, `OnError`, `Init` and `Release` work as the siblings'.

**Why the heat is drawn per column.** One quad over the body glowed over the world once the columns had melted below it. Found while choosing the numbers; the test was changed first.

**Why the front sags smoothly, eases out and has a rim.** The first storyboards (`tools/spec/magma_dump.lua`) showed:
- independent random starts gave a saw of spikes;
- a melt that sped up to its end left the last columns as tall spikes (neighbours a moment apart, far apart in height);
- the melting top read as dark iron with no glow.

Each was fixed test-first: `Sag` and the smoothing, the smoothstep slump, and `Rim`.

**Why the open's ramp starts molten.** The white-hot first colour read as pale marble, and random starts made square blocks. The ramp now starts molten, and cells cool over a longer `Each` with little `Spread`, so neighbours differ little.

**Races - Dark Iron Dwarf's numbers:**
- **Open:**
  - The lava pours by 0.22, flowing at 70, a white-hot lip 26 tall at its front.
  - From 0.2 the bag cools in 6 x 11 cells, edges first (`Spread` 0.08), each over 0.42 from molten through ember, magma and scorch to cinder. Every cell has cooled by 0.8, its cracks dying over 0.25.
  - Steam rises (0.25 to 0.9) and sparks spit (0.04 to 0.85).
  - The bag shows from 0.55 to 0.85, and the obsidian fades by 0.93.
- **Close:**
  - Twenty columns are up by 0.11 as the bag fades (0.12 to 0.28) and hides at 0.3, heat rising in them by 0.2.
  - From 0.14 they melt (`Stagger` 0.3, `Sag` 0.3), the last down by 1.0, a molten rim 34 deep along the top.
  - 22 glowing drips fall (born 0.2 to 0.9).
  - The pool rises 46 by 1.0 and drains by 1.45.
  - Smoke and embers rise.
- **Cost, full size:** an open takes 6 x 11 x 3 + 1 + 14 + 16 = 229 textures (cut from 7 x 12, 283, to stay under Frost's
  run of about 240); a close takes 20 x 3 + 22 + 1 + 14 + 18 = 115.

### Coverage

- `tools/spec/magma_spec.lua` (68 tests), by group:
  - **Loading and Check:** every rule above, plus the shipped theme with its palette names.
  - **The theme's say:** times and clear times.
  - **The layer.**
  - **Cooling out of lava:**
    - the reveal, and the cells tiling the body;
    - the pour and its lip, front-clipped cells, opaque first-colour lava;
    - the flow and its stop, edges cooling first and all done by `Cool`'s end;
    - the ramp exactly, the crust's alpha and art, the cracks' light and dying;
    - the fade over `Away`, steam growing and rising;
    - mirrored, the art the right way round, every quad the right way round, the panel's scale;
    - lingering, a theme going.
  - **Melting into magma:**
    - the fade, the columns tiling the body;
    - every boundary's top and the squashed art, the sag and the smoothing, the rim;
    - the colour to `Glow` with the column's own alpha;
    - drips hung from the melt top, falling, stretching and going;
    - the pool's rise, drain, cooling and fade;
    - heat per column, by height, and inside each column as it melts;
    - smoke and embers, a close part shown at its strength;
    - mirrored, the right way round, the panel's scale, lingering.
  - **Kept inside the body:** a small bag, both sides, both phases, oversized numbers, every 0.01 s.
  - **The bug review:** below.
  - **Runs:** release, a failing `Begin`, `ReleasePanel`, a failing draw reported once, `Init`.
- **Mutants:** 12 were run while writing it. Three survived first (a column's alpha through its glow, the pool's fade, a drip's strength) and led to tests; all 12 are now caught.
- `tools/spec/herald_hooks_spec.lua` (60, 3 new), on BetterBags' real backpack and bank:
  - cooled where it rests, saying it has shown at its `Reveal`'s end;
  - melted where it stands, hidden at `Hide`, lingering and given back as it opens again;
  - mirrored on the bank;
  - the engines in TOC order, with `OnError` on all nine.
- BetterBags' own checks of this addon's nine themes (check 3, panel 182, pixel 103); luacheck clean.
- Storyboards from the real engine (`tools/spec/magma_dump.lua`): full and small, open and close.

### The bug review

An independent review of `Magma.lua` and its theme data:
- It ran 38 mutants and traced the theme's own numbers every 0.01 s, full and small, both sides, three scales, 20 seeds.
- It found nothing past the body, no NaN, and no hand-off gap.
- Every finding was reproduced and fixed test-first:

1. **Drips hung in the air over the world.** They hung from where the melting top was when they were born, and the surface fell away up to five times faster (892 of 928 drip frames above it on a full bag, up to 743 units). Now each hangs from the surface as it is now.
2. **Mirrored quads were wound backwards** once a boundary was fully down: a column's first triangle had no area, so the first alone did not turn it over (72 quads on the bank over a close). Now both triangles decide, and the spec checks both for every quad, both sides, both phases.
3. **`Check` took a negative `Rise`,** which drew smoke 40 below a small bag. Now `Rise` is no less than nothing.
4. **Sparks spat over the bare world** before the lava reached them. Now no mote is drawn below the lava's front.
5. **Tests that could not fail,** each now caught:
   - a close's motes and rim at the panel's strength;
   - the wrap modes (tiled art repeating, light clamped);
   - the drips' `Life` in the clear time;
   - the rim's art on both its sides.

Left as they are:
- **`Check` lets `Melt` start before `Vanish` ends** (the theme: 0.14 against 0.28). The fading panel shows above the first sag, 3.4 units at alpha 0.09; negligible.
- **Two mutants with no effect:** the close's `t >= Hide` (`Vanish` already reaches 0) and `Linger`'s `>=`.
- **Drips born before `Melt`** hang at the body's top, over the columns' own art: inside the bag, harmless.
- **Out of scope, older than this change:** a close that cuts an open short gives the lava back in one frame (the hooks' `rest`), as the siblings do.

The fixes are local to the drawing (no new state, no shared path outside this engine), so a second review of them alone was skipped. Their tests cover every quad and every drip at every 0.01 s.

### The tiling origin

The body's art on the columns now tiles from the panel's own fill's corner (`panel:FillRect()`, read once in `Begin`
before any piece's art is laid; it reaches OVERREACH past a docked full bag's screen edge, and a `Panel.Fill` inset moves
it), else the body's top left, as Tempest (next-themes-windshaperskyborne.md §57) does, so on a docked bank the art no
longer jumps where the columns take over from the panel (`runProto:art`, measured on the screen). Only tiled art moves: with no tile, `art` keeps
the body's share. The engine's other tiled parts (the open's lava, crust and cracks) tile from the same corner, so they stay on the art they lie
over; none hands over to a rest ornament. A panel without `FillRect`, or with it returning nil, keeps the body's corner.
Covered by `tools/spec/magma_spec.lua` ("on the bank tiles the columns from where the panel's own fill starts"): both sides,
the close (the only phase with the body's art), the fill's corner off the body's on both sides and above its top, and with no `FillRect` or a nil one; seen
red on the left first, and mutants ignoring the fill's top, using the body's left, or getting only the left wrong each
fail.

### Not done, not known

- **Not seen in game:**
  - the look, the font at the UI scales the pixel rules cover;
  - the cost of a run (283 textures for a full open, each moved every frame for about 0.95 s);
  - whether the client's two-triangle drawing of a column whose two tops differ shows a kink in its squashed art (the heat and rim are linear in height, so they cannot);
  - the body's art at the hand-off (its origin is now the fill's corner, tested; its repeat, 256 against the fill's file size, only seen in game).
- **Per-frame garbage tables** (as the siblings').
- **The cooling rings are rectangular** (inward is measured from the body's edges). Accepted: it reads as cooling from the edges.
