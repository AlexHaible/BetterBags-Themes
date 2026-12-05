---
paths:
  - "themes/next/Chisel.lua"
  - "themes/next/Earthen.lua"
  - "tools/next_earthen.py"
  - "tools/spec/chisel_spec.lua"
  - "tools/spec/chisel_dump.lua"
---

## 39. The Races - Earthen theme and its engine (`themes/next/Earthen.lua`, `themes/next/Chisel.lua`)

Asked (the user): "just like we had other snazzy themes in betterbags for glitch, frozen, papercraft, etc, we need to
make another really, really fancy theme for earthen. do some research on earthen architecture (dornogal, khaz algar,
titan-forged stone and gem inlay), and make it really glam like the others, with cool open and close animations (maybe
open is the window being carved out of a stone block with glowing titan runes lighting up, and close is it crumbling
into a rockslide of gemstones and rubble?) be super creative here. go nuts."

A new theme, key `RacesEarthen` ("Races - Earthen"). Its engine is this addon's own, the fourteenth `HeraldHooks.lua`
drives through `ns.PanelEngines`. TOC order: Herald, Forge, Bloom, Gizmo, Prism, Howl, Rift, Beacon, Magma, Tide, Scrap,
Brush, Hatch, Chisel, Sunfire (Races - Blood Elf, next-themes-bloodelf.md §40), Wardrum (Races - Orc, next-themes-orc.md §41), Grave (Races - Undead, next-themes-undead.md §42), Stampede (Races - Tauren, next-themes-tauren.md §43), Hex (Races - Troll, next-themes-troll.md §44), Jackpot (Races - Goblin, next-themes-goblin.md §45), Siphon (Races - Nightborne, next-themes-nightborne.md §46), Avalanche (Races - Highmountain, next-themes-highmountain.md §47), Hunt (Races - Mag'har Orc, next-themes-maghar.md §48), Soar (Races - Zandalari Troll, next-themes-zandalari.md §49), Caravan (Races - Vulpera, next-themes-vulpera.md §50), Tangle (Races - Haranir, next-themes-haranir.md §51), Glaze (Aero Glass, next-themes-aeroglass.md §52), Genie (MacOS - Light, next-themes-macoslight.md §53), Expose (MacOS - Dark, next-themes-macosdark.md §54), Gilt (Art Deco, next-themes-artdeco.md §55), Zephyr (Races - High Order Skyborne, next-themes-highorderskyborne.md §56), Tempest (Races - Windshaper Skyborne, next-themes-windshaperskyborne.md §57), then the hooks; next-themes-human.md §26 has the family's contract. The hooks needed no code change,
only their header comment.

### The look (`themes/next/Earthen.lua`, `tools/next_earthen.py`, `textures/next/Earthen/`)

Per the Warcraft wiki (warcraft.wiki.gg: Earthen, Earthen (playable), Dornogal, Khaz Algar, Isle of Dorn, The Ringing
Deeps, Titan-forged): the earthen are titan-forged, made from "magical, living stone" in the Forge of Wills; Dornogal, on
the Isle of Dorn, "was apparently carved from the land" and is a titan facility; gems matter to them (they ingest gems,
keep memory crystals; Magni became a diamond); the vanir were made from stone, the aesir from metal.
- **Not in the wiki's text:** any colour, stone, metal, gem colour or rune shape; no description of Dornogal's architecture.
  The palette (cool slate, titan gold, titan blue, the five gems) is this theme's own, as are the runes (invented glyphs,
  no real script) and the emblem (a brilliant-cut sapphire in an octagonal titan-gold mount, no copy of the earthen crest).
- **Kept apart from its neighbours:** Dwarf is warm brown granite, bronze and forge embers with rune slots down its side
  (next-themes-dwarf.md); Dark Iron black iron and lava. Here gem inlay is the frame's signature and runes appear only
  in the open; the stone is cool slate and the light titan blue. The close is a third cells-into-debris animation (after
  Pandaren's petals and Dracthyr's scales), so its tiles are a jittered mesh (irregular rocks, not squares), and they
  give way from the bottom up and slide off rather than crumbling in place.

**At rest:**
- **Body:** cool slate titan stone in large ashlar blocks (`body.png`, 256, averaging 0.10, 0.11, 0.13), fine chisel
  texture, a hair-thin vein of titan-blue light in a few joints.
- **Inner side:** a titan-gold strip framing a column of cut gems (sapphire, emerald, amber, amethyst, ruby; `inlay.png`).
- **Top and bottom:** a carved stone lintel edged in gold with sapphires set in gold diamonds (`lintel.png`); a gold band of
  small gems in the five colours (`sill.png`).
- **By the title:** the sapphire seal, a titan-blue light breathing behind it.
- **In the feather:** a titan rune-stone shard floating near the top (`Bob`), a light round it; a split geode at the foot,
  light flickering from its crystals; stone-dust motes drifting down the feather and faintly behind the items, a gust now
  and then (BetterBags' `Panel.Snow`).
- **Small bag:** gem inlay down both sides (the outer side its own art, `inlay_outer.png`, lit from the top left: span art
  is never flipped for the outer side, BetterBags' `next/ornaments.lua`) and slim gold corner fittings each holding a gem.
- **Small parts:** gold glints and the gems' colours for sparkles; slate tabs with a cut-stone bevel, the chosen one
  gold-rimmed with a titan-blue line; buttons of titan-blue stone, slate and ruby stone.

**Text:** two SIL Open Font License faces from google/fonts, saved in `fonts/earthen` with their licenses:
- Federo (Cyreal; `ofl/federo`), carved and geometric, for large text: the title, the empty text, dialog, confirm and
  settings titles, the brand.
- Tenor Sans (Denis Masharov; `ofl/tenorsans`), clear at 11 px, for sections, tabs, top tabs, settings sections and nav
  groups.
- Both static (no `fvar`), with all of basic Latin and every accented letter of the eight Latin locales; Federo has no
  Cyrillic, so both are drawn in the Latin locales only (a standard-library `cmap` reader; samples at 11 to 24 px looked
  at before use, beside Forum and Michroma).

### The data (`Panel.Chisel`)

```
Chisel = {
  Open = { Reveal, Away,
    Block = { Texture, Color, Alpha, BlendMode, Tile, Across, Down, Jitter, Appear, Carve, Stagger, Life, Gravity, Push,
              Spin, Reach },
    Face  = { Texture, Color, Alpha, BlendMode, Tile },
    Runes = { Texture, Color, Alpha, BlendMode, Frames, Count, Size, Radius, Light, Ring },
    Dust  = { Texture, Colors, Alpha, BlendMode, Each, Size, Life, Rise, Spread } },
  Close = { Hide, Vanish,
    Cells  = { Texture, Color, Alpha, BlendMode, Tile, Across, Down, Jitter, In, Shake, Tremble, Cracks, CrackColor,
               CrackTile, Fall, Stagger, Life, Gravity, Slide, Spin, Reach },
    Gems   = { Texture, Colors, Alpha, BlendMode, Each, Size, Life, Burst = { least, most }, Gravity, Slide, Spin, Reach },
    Rubble = { as Gems },
    Dust   = { as the open's } },
}
```

Keys: `ns.Chisel.KEYS`, `OPEN_KEYS`, `BLOCK_KEYS`, `FACE_KEYS`, `RUNES_KEYS`, `DUST_KEYS`, `CLOSE_KEYS`, `CELLS_KEYS`,
`DEBRIS_KEYS` (Gems and Rubble).

**`ns.Chisel:Check(spec)`** works as the siblings' does (unknown keys, non-tables, kinds, what a run needs). Every
window must start from 0 (the Dracthyr review's lesson). It also refuses:
- **The open:** `Reveal` ending after `BUDGET` (0.95); `Face`, `Runes` or `Dust` without `Block`; `Away` missing while any
  part would linger, or starting before `Reveal`'s end; `Appear` ending at or after `Carve`'s start (the face comes in
  under the block between them, whole before any chunk leaves); `Carve` ending after `Reveal`'s start; `Stagger` longer
  than `Carve`; `Carve` starting less than `MIN_SPAN` (0.03) after `Appear`'s end, or `Light` giving each rune less than
  `MIN_SPAN` (either went from nothing to full in one frame); `Runes.Light` starting before the block's `Appear` ends or
  ending after `Reveal`'s start; `Jitter` from 0 to below `MAX_JITTER` (0.4: more could let neighbouring corners cross).
- **The close:** `Vanish` ending after `Hide`; `Gems`, `Rubble` or `Dust` without `Cells`; `In` ending after `Vanish`'s
  start; `Shake` starting before `Vanish`'s end; `Fall` starting before `Shake`'s end (the cracks are out before a cell
  moves); `Stagger` longer than `Fall`.
- **Checked only by the spec:** the `Colors` lists and `CrackColor` are resolved against every shipped theme's palette by
  `tools/spec/chisel_spec.lua`.

### The engine (`ns.Chisel`, `themes/next/Chisel.lua`)

The family's means: pooled 1 x 1 textures on its own layer (`DIALOG`, level 37, over every panel, no mouse), each moved
with `SetVertexOffset`, both triangles' winding decided together (`first + second < 0`), mirrored about the body's middle
on a panel on the left of the screen. Art that tiles the body takes its `u` straight from `art`, never reordered, from the panel's own fill's corner (see The tiling origin).

**Tiles** (`tiles`, `drawTile`): the block's chunks and the body's cells are an `Across x Down` mesh over the body, its
inner corners moved up to `Jitter` of a cell either way (those on an edge only along it, the body's corners still): they
tile the body exactly as irregular quads (not parallelograms), each corner's art where it lies on the body. A tile turns
and shrinks about its middle; it is held in by its own extent on each side (never larger than the body, `fit`), so a
tile against a side draws whole at rest and the floor stops a falling one; it may leave only by the inner side by its
`Reach`, fading by its leading edge (with no `Reach` it is held in there too). The client splits a quad along its LL-UR
diagonal: a jittered tile with a corner across that diagonal would fold, one triangle drawn inverted over its neighbour,
so `quad` names such a quad's corners round by one (UL b, LL d, UR a, LR c), splitting it along its other diagonal,
inside it. A moving tile is drawn over those at rest (its own sublevel). (Dracthyr's `held`,
which fades a part as it nears a side, would have hidden every tile against a side; it is kept for small parts only.)

**Small parts** (`held`): runes, dust and gems are held in by the outer side, top and bottom, fading as their leading edge
nears them over half their larger half extent (at least `FADE`, 12 units); past the inner side they fade over their
`Reach`, or with none they are held in there too (dust drifting in blinked out at 0.96 of its strength before).

**Opening** (`Unfold`, the panel's alpha `smoothstep` over `Reveal`):
- **The block:** its chunks fade in over `Appear`. Over `Carve` they are knocked out top row first (the row's share of
  `Carve` less `Stagger`, plus up to `Stagger` at random): each moves `Push` a second toward the inner side, drops under
  `Gravity`, turns at `Spin` (one way or the other by its place), shrinks by `SHRINK` (0.55) over `Life`, fading over its
  last six tenths.
- **The face:** the body's own art over the whole body, in under the block from `Appear`'s end to `Carve`'s start, fading
  over `Away`.
- **The runes:** `Count` of them round a ring `Radius` across the body's middle (held inside it), each a frame of `Texture`
  (`Frames` side by side), added. Over `Light` each lights in turn over its share: up to full by half its share, then
  settling to `REST` (0.7), `FLARE` (a quarter) larger at its peak; they stay lit and fade over `Away`. The `Ring` lights
  as much as its runes are lit on average.
- **Dust:** `Each` puffs from every chunk as it is knocked out, swelling from 0.6 to 1.4 of its size, rising (`Rise`),
  drifting out one way or the other (`Spread`), `sin(pi age / Life)`.

**Closing** (`Raise` while the panel fades over `Vanish` and hides at `Hide`, then alone on the driver):
- **Cells:** the body's art as the mesh's tiles, shown over `In`. Over `Shake` they tremble by `Tremble` units at most
  (`sin(pi u)` over the window, `TREMBLE_HZ` 18 across and 1.3 times that up and down, each from its own phase), and one
  crack texture (`Cracks`, tiled every `CrackTile`, added in `CrackColor`) lights over the whole body (in over the first
  four tenths, out over the last quarter), gone before `Fall`. Over `Fall` they give way from the bottom row up (as the
  chunks do from the top), each sliding toward the inner side at `Slide`, dropping, turning, shrinking and fading over
  `Life`.
- **Gems and rubble:** `Each` from every cell as it gives way, near its middle, thrown up and out (60 to 120 degrees at
  `Burst`) while sliding toward the inner side at `Slide`, falling under their own `Gravity`, turning at `Spin`, fading
  in over the first tenth of `Life` and out over its last half; gems glint (`TWINKLE`, 4 a second, between 0.5 and 1).
- **Dust:** as the open's, from every cell as it gives way.
- Every close part at the panel's strength as it began.

### The theme's numbers and why

- **Open:** a block of raw stone (`stone.png`) as 5 x 7 chunks jittered 0.3, in over 0 to 0.08; 8 runes 56 across round a
  ring 150 out, lit from 0.08 to 0.34; the face in under the block by 0.32; the chunks knocked out from 0.32 to 0.64, top
  row first, `Push` 140, `Spin` 60, living 0.42; dust 50 to 80; `Reveal` 0.66 to 0.84, `Away` 0.84 to 0.94. Gone by 1.19.
- **Close:** 6 x 8 cells jittered 0.3, trembling 2.5 from 0.3 to 0.48 as titan-blue cracks (tiled every 320) light over
  them; giving way from 0.48 to 0.86, bottom row first, `Slide` 340, living 0.5; a gem from each, 18 to 26, in the five
  gems' colours, thrown at 120 to 260; dust. Gone by 1.76. No rubble: the cells themselves are the rubble.
- **From the storyboards:** the first open drew the runes too small to read beside their ring (34, now 56), the chunks
  spinning like tiles (`Spin` 140, now 60) and faint dust (now larger); the first close drew the cracks as a dense mesh
  (tiled every 160, now 320), and the cells as 5 x 7 tiles piling up at the floor with tiny gems (now 6 x 8, shrinking
  more, sliding off faster, larger gems, no separate rubble).
- **Cost, full size:** an open takes 35 + 1 + 8 + 1 + 35 = 80 textures; a close 48 + 1 + 48 + 48 = 145. Not measured in
  game.

### Coverage

- `tools/spec/chisel_spec.lua`: loading; `Check` (every rule above, windows from 0, the shipped theme with its palette
  names); the theme's say; the key tables; the layer; the mesh (jittered inner corners, edge ones along their edge, the
  body's corners still; tiling the body exactly, each corner's art where it lies; 1 x 1 and 2 x 2 grids on a 210 x 151
  body drawn whole at full strength, every tile against a side); `held` (fading and holding in by every side, the inner
  one with no reach); the carving (the reveal; the block's chunks faded in, their art the stone's; the face in under the
  block, whole by `Carve`'s start, under the chunks; the runes lit in turn round the ring, flaring to full and settling,
  their frames, the ring as lit as they are; the chunks knocked out top row first; a chunk pushed in, dropped, faded over
  `Life`, drawn over those at rest; dust from each; inside the body or its reach and smooth (no middle moving over 3
  units and no strength over 0.06 in 0.0005 s, nothing over a unit across showing or hiding at more than 0.06) both sides
  at two scales; the mirror image); the rockslide (the fade; the cells over `In`; trembling no more than `Tremble`, still
  before and after; the cracks over the whole body, out before `Fall`; giving way from the bottom row up; a cell sliding
  in and dropping, over those at rest; a gem and a stone from each cell, thrown up and falling; the panel's strength on
  every part; inside and smooth both sides at two scales; the mirror image); the shipped numbers on a 216 x 300 bag at
  0.7 and full 458 x 900 and 458 x 1000 ones, both sides, both phases; six odd sets `Check` takes; no reach (tiles held in
  at the inner side, smooth); no tile folded over 300 meshes at the cap of `Jitter`, at rest and moving; a rune larger
  than a tiny body held in it; a chunk's push and a gem's slide by the panel's scale; a trembling cell fading by a small reach; runs.
- **Mutants:** the review's 51 (43 caught at once, five equivalent, its three survivors now each caught by a test); then
  6 of its fixes: 4 caught at once, one equivalent (a tile's strength by reach once it is held in, so the branch was
  removed), one (a trembling cell's strength by its reach) caught after a test with a small `Reach`.
- `tools/spec/herald_hooks_spec.lua` (4 new): the test chisel checks clean; on BetterBags' real backpack, carved where it
  rests and saying it has shown at its `Reveal`'s end; crumbled where it stands, hidden at `Hide`, lingering and given
  back as it opens again; mirrored on the bank; the engines in TOC order, with `OnError` on all fourteen.
- Storyboards from the real engine (`tools/spec/chisel_dump.lua`).

### The bug review

An independent review of `Chisel.lua`, its data and its specs, with the shipped numbers on 216 x 300 at 0.7, 458 x 900
and 458 x 1000 sampled every 0.0005 s, both sides, three seeds (nothing outside the body or its reach, no quad wound
wrong, the largest step 0.32 units and 0.046 of strength, a rune flaring; nothing showing or hiding above 0.007), odd
numbers `Check` takes, and 51 mutations (43 caught at once; five more were equivalent, redundant code). Fixed test-first:

1. **Tiles folded at the shipped `Jitter` 0.3** (a player could see it, rarely): over 6000 seeded meshes, 3 of 210,000
   chunks and 14 of 288,000 cells (about one close in 430) had a corner across the client's split diagonal, one triangle
   drawn inverted over its neighbour, carried along as the tile fell. `quad` now splits such a quad along its other
   diagonal; a spec checks 300 meshes at the cap of `Jitter`, at rest and moving.
2. **With no `Reach`, tiles blinked out at the inner side**, and a trembling cell at rest was drawn past it at full
   strength (data `Check` took). With no reach a tile is held in there as at the other sides; a trembling cell's strength
   follows its reach.
3. **Windows short enough to pop** (data `Check` took): the face over 0.00001 s, a rune over 0.003 s. `Check` wants
   `MIN_SPAN` for each.
4. **Test gaps, each shown by a surviving mutation:** the rune size clamp (now a 30 x 20 body), a gem's slide and a
   chunk's push by the panel's scale, the shipped numbers at 458 x 1000. Each has a test.

The fixes are local to `quad`, `drawTile`, one tint and `Check` and add no state, so a second review of them alone was
skipped.

### The tiling origin

The body's art on the face and the cells now tiles from the panel's own fill's corner (`panel:FillRect()`, read once in `Begin`
before any piece's art is laid; it reaches OVERREACH past a docked full bag's screen edge, and a `Panel.Fill` inset moves
it), else the body's top left, as Tempest (next-themes-windshaperskyborne.md §57) does, so on a docked bank the art no
longer jumps where the face hands over to the panel or the cells take over from it (`runProto:art`, measured on the screen). Only tiled art moves: with no tile, `art` keeps
the body's share. The engine's other tiled parts (the block's chunks and the cracks) tile from the same corner, so they stay on the art they lie
over; none hands over to a rest ornament. A panel without `FillRect`, or with it returning nil, keeps the body's corner.
Covered by `tools/spec/chisel_spec.lua` ("on the bank tiles the face and the cells from where the panel's own fill starts"): both sides,
both phases, the fill's corner off the body's on both sides and above its top, and with no `FillRect` or a nil one; seen
red on the left first, and mutants ignoring the fill's top, using the body's left, or getting only the left wrong each
fail.

### Not done, not known

- **Not seen in game:** the look, the fonts at the UI scales the pixel rules cover, the cost of a run, the body's art
  at the hand-off (the face now tiles from the fill's corner, tested; at 256, the panel's fill at its file's size,
  unseen), and how the client draws a non-parallelogram quad's texture across its two triangles (affinely per
  triangle, by the API; a jittered tile's art may show a faint bend along its diagonal).
- **Per-frame garbage tables** (as the siblings').
