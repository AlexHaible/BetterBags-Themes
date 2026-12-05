---
paths:
  - "themes/next/Grave.lua"
  - "themes/next/Undead.lua"
  - "tools/next_undead.py"
  - "tools/spec/grave_spec.lua"
  - "tools/spec/grave_dump.lua"
---

## 42. The Races - Undead theme and its engine (`themes/next/Undead.lua`, `themes/next/Grave.lua`)

Asked (the user): "we need to make another really, really fancy theme for undead. do some research on forsaken
architecture (the undercity, lordaeron ruins, plague cauldrons, gothic decay), and make it really glam like the others,
with cool open and close animations (maybe open is the window rising out of a grave with green plague mist, and close is
it rotting away into a pile of bones and dust that sinks into the ground?) be super creative here. go nuts."

A new theme, key `RacesUndead` ("Races - Undead"; the classic theme `themes/Undead.lua` is Sonata's, a separate registry).
Its engine is this addon's own, the seventeenth `HeraldHooks.lua` drives through `ns.PanelEngines`. TOC order: Herald,
Forge, Bloom, Gizmo, Prism, Howl, Rift, Beacon, Magma, Tide, Scrap, Brush, Hatch, Chisel, Sunfire, Wardrum, Grave, Stampede (Races - Tauren, next-themes-tauren.md §43), Hex (Races - Troll, next-themes-troll.md §44), Jackpot (Races - Goblin, next-themes-goblin.md §45), Siphon (Races - Nightborne, next-themes-nightborne.md §46), Avalanche (Races - Highmountain, next-themes-highmountain.md §47), Hunt (Races - Mag'har Orc, next-themes-maghar.md §48), Soar (Races - Zandalari Troll, next-themes-zandalari.md §49), Caravan (Races - Vulpera, next-themes-vulpera.md §50), Tangle (Races - Haranir, next-themes-haranir.md §51), Glaze (Aero Glass, next-themes-aeroglass.md §52), Genie (MacOS - Light, next-themes-macoslight.md §53), Expose (MacOS - Dark, next-themes-macosdark.md §54), Gilt (Art Deco, next-themes-artdeco.md §55), Zephyr (Races - High Order Skyborne, next-themes-highorderskyborne.md §56), Tempest (Races - Windshaper Skyborne, next-themes-windshaperskyborne.md §57),
then the hooks; next-themes-human.md §26 has the family's contract. The hooks needed no code change, only their header comment.

### The look (`themes/next/Undead.lua`, `tools/next_undead.py`, `textures/next/Undead/`)

Per the Warcraft wiki (warcraft.wiki.gg: Undercity, Forsaken, Ruins of Lordaeron, Plague cauldron, Tirisfal Glades,
Brill; read 2026-11-15): "Rivers of poisonous sludge flow through all avenues of the vast Undercity", "the green liquid";
the throne room's "floor is littered with dead rose petals"; the city "held the ancient crypts and catacombs of
Lordaeron's royalty"; the Forsaken "prescribed to stick to black, gray, and dark purple colors", "dark, somber colors,
stone walkways, and steps"; "giant cauldrons filled with the vile toxins and poisons of the Scourge"; Tirisfal, where
"mists constantly waft through the trees", "tinted a blighted green", with its "mass graves".
- **Not on the pages read:** any emblem shape (the Forsaken crest is only captioned), a gothic style, stone colours, a
  colour for the plague. The palette (black, grey and dark purple from the wiki, the sludge's green), the pointed-arch
  tracery and the emblem (a cracked skull in a bronze lancet frame, its eyes burning green) are this theme's own; no
  Forsaken crest or game art is copied. No hanging banners or cloth (a standing preference).
- **Kept apart from its neighbours:** Void Elf and Dark Iron are dark too; here the stone is a cold violet grey, the metal
  tarnished bronze, and the only light is the plague's green.

**At rest:**
- **Body:** weathered violet-grey ashlar (`body.png`, 256, average 0.16, 0.14, 0.17), its courses, cracks and damp
  stains faint (a first version's strong mortar lines read too busy behind items and were cut to a third).
- **Frame:** down the inner side a stone pilaster with a channel of glowing green slime between bronze ribs and
  pointed-arch windows toward the feather (`frame.png`, `frame_outer.png` its outer-side drawing); along the top a cornice
  of blind pointed arches under a bronze rail with pinnacles, a few ruined (`top.png`); along the bottom a cracked sill
  over a line of slime (`base.png`); solid stone corner caps with a bronze finial and a small skull (`corner_*.png`).
- **By the title:** the emblem, a plague light pulsing behind it.
- **In the feather:** an iron gothic lantern with a green flame swaying on its chain (`Sway` 5 about its top), an iron
  plague cauldron on claw feet, its brew bubbling and fuming over it (`Flicker`), a leaning gravestone at the foot, green
  glows pulsing behind them; green plague motes and dead rose petals (the throne room's) drifting down the feather and
  faintly behind the items (BetterBags' `Panel.Snow`), a gust now and then.
- **Small parts:** tabs of dark stone with a pointed-arch end, the chosen one bronze-rimmed with a slime line; buttons of
  stone and bronze, rust for danger.

**Text:** UnifrakturCook Bold (Jacques Mach Wust and Peter Wiegel; titles) and Alegreya SC Bold (Juan Pablo del Peral,
Huerta Tipografica; sections, tabs), SIL Open Font License, from google/fonts, in `fonts/undead` with their licenses. Both
have basic Latin and every accented letter of the eight Latin locales (a standard-library `cmap` reader), so both are drawn
in the Latin locales only.

### The data (`Panel.Grave`)

```
Grave = {
  Open = { Reveal, Away, Margin,
    Ground = { Texture, Color, Alpha, BlendMode, Height, In, Tile },
    Rise   = { Time, Lurch, Tilt, Wobble },
    Body   = { Texture, Color, Alpha, BlendMode, Tile },
    Soil   = { Texture, Colors, Alpha, BlendMode, Count, Size = { , }, Life, Speed = { , }, Gravity, Spin },
    Mist   = { Texture, Colors, Alpha, BlendMode, Count, Size = { , }, Life = { , }, Rise, Drift, Growth },
    Wisps  = { Texture, Color, Alpha, BlendMode, Count, Size = { , }, Life, Rise, Sway } },
  Close = { Hide, Vanish, Margin,
    Rot     = { Texture, Color, Alpha, BlendMode, Tile, In, Cell (or Cols and Rows), Spread, Tint, Sag,
                Stain = { Texture, Color, Alpha, BlendMode, Count, Size = { , } } },
    Crumble = { Fall, Gravity, Spin, Life },
    Bones   = { Texture, Frames, Colors, Alpha, BlendMode, Count, Size = { , }, Gravity, Bounce, Spin },
    Dust    = { Texture, Colors, Alpha, BlendMode, Count, Size = { , }, Life, Rise, Drift },
    Sink    = { Time, Ground = { Texture, Color, Alpha, BlendMode, Height, Tile } },
    Mist    = { as the open's } },
}
```

The file's header lists every default. **`ns.Grave:Check(spec)`** works as the siblings' does (unknown keys, kinds, every
window from 0, MIN_SPAN 0.03, finite numbers, ranges in order). It also refuses: `Reveal` ending after `BUDGET` (0.95);
a rise not over by `Reveal`'s start; `Ground.In` starting after the rise; `Away` from before `Reveal`'s end; `Wobble` past
`Margin`; `Vanish` ending after `Hide`; `Rot.In` not up by `Vanish`'s start, `Spread` from before `In`'s start or shorter
than 0.15; a `Rot` without `Cell` or both `Cols` and `Rows`; `Bones` without `Sink` and the other way round; a sink starting
less than `LAND` (0.1) after `Spread`'s end.

### The engine (`ns.Grave`, `themes/next/Grave.lua`)

The family's means (pooled 1 x 1 textures on its own layer, `DIALOG` level 43, moved with `SetVertexOffset`, mirrored
about the body's middle on a panel on the left of the screen). Like Wardrum, its parts may go each phase's `Margin` past
the body, held to it; small travelling parts are held in by their size and place (faded against the edge, most mist never
showed). **What rises out of or sinks into the ground is cut at the ground line**, its art cut with it, never drawn below.

**Opening** (`Unfold`): a band of grave earth comes in along the body's bottom. Over `Rise.Time` the body's own art rises
out of it, cut at its top line, its speed dipping `Lurch` times (`LURCH` 0.9 deep), leaning to `Tilt` over the first sliver
and righting itself, wobbling `Wobble` across, dying out. Soil bursts up where it breaks through; plague mist is born along
the ground and rolls out and up, lingering after the panel shows; ghostly wisps ride its top edge and curl up. The panel
shows under it over `Reveal`; stone and earth fade over `Away`.
- **The slab comes out level, then leans.** Tilted from the first frame, its top edge cut by the ground line made the cut
  point sweep tens of thousands of units a second; it leans in only once its top edge is clear. With `Margin` 0 it never
  tilts.

**Closing** (`Raise`): the body's art over `In` as a grid of cells (`Cell` units across at the panel's scale, at most 160,
larger if needed). Each cell's time comes from where it is (top first, edges in) and seeded noise (0.5 of it, so neighbours
go apart) over `Spread`: it darkens toward `Tint`, slumps (`Sag` times its height share, the top most, at most 0.45 of a
cell, never folding over the cell below), a mould stain growing over it (`Stain`, drawn over the cells, carried by the sag,
gone before its cell falls); then it falls at its own time while still nearly whole, eaten as it falls, drifting sideways
at its own speed (0.5 to 1.5 of `Fall`, either way), turning, shrinking and fading over `Life`. Bones fall out of crumbling
cells into a heap on the ground (each to its own seeded spot, a hump toward the middle), turning until they land flat,
bouncing once; a bone that would not land in time falls faster (at most `BONE_SPEED`). Dust puffs from cells and where
bones land. Over `Sink.Time` the heap sinks, cut at the ground line, as the band of earth rises over it and fades; a
little mist rises. The panel fades over `Vanish` and hides at `Hide`.
- **From the storyboards:** with a fixed 8 x 14 grid and only darkening, a full bag's cells were large, hung as a lattice of
  shrunk squares and fell together: tiles breaking, not a wall rotting. Stains, the sag, per-cell fall times and drift and a
  grid by size (`Cell`) were added for it.

### The theme's numbers and why

- **Open:** earth 18 tall in by 0.06; the rise 0.04 to 0.62, two lurches, leaning 4, wobbling 6; 18 clods; 26 mist puffs
  80 to 160 across living 0.6 to 1.1; 6 wisps; `Margin` 40; `Reveal` 0.66 to 0.86, `Away` 0.86 to 0.95. Under the 1 s a bank
  waits for its panel to show.
- **Close:** the bag fading from 0.08 to 0.2 (the first 0.1 to 0.3 showed the panel through the first gaps), hidden at 0.22;
  cells 56 across (144 on a full bag), the rot over 0.05 to 0.62 in a sickly green (`Rot`, 0.62, 0.74, 0.42), slumping 40,
  18 stains 50 to 110 across; cells falling fast (`Gravity` 1800, `Fall` 90, `Spin` 420, `Life` 0.35); 28 bones 26 to 50
  across; 34 dust puffs; the sink 0.85 to 1.25.
- **Cost:** at most 174 textures shown at once in a close (counted in the storyboard dump of a 460 x 900 bag), 112 to 144 of
  them rot cells; the most of any engine in the family. Not measured in game.

### Coverage

- `tools/spec/grave_spec.lua` (78; about 8 minutes, most of it the every-0.0005 s sweeps): loading the shipped theme;
  `Check`; the layer; the rise cut at the ground, lurching, tilt and wobble dying, resting at its end; soil, mist and wisps
  seen and held in; the reveal; lingering and `ClearTime`; the rot's cells darkening, slumping and stained, falling each at
  its own time and drifting either way; bones landing in a heap on the ground and resting; dust; the sink cut at the ground
  and the earth closing; release, pools, `Init`; the mirror image; odd data; the shipped numbers on 151.2 x 210 at 0.7 and
  458 x 1000, both sides, both phases, smooth (largest step 2.6 units and 0.024 of strength) and inside the body grown by
  `Margin`. Nine mutations of the first version, all caught; the new tests of the close each failed first.
- `tools/spec/herald_hooks_spec.lua` (4 new): the test grave checks clean; on BetterBags' real backpack, risen where it
  rests and saying it has shown at its `Reveal`'s end; rotted where it stands, hidden at `Hide`, lingering and given back as
  it opens again; mirrored on the bank; the engines in TOC order, with `OnError` on all seventeen.
- Storyboards from the real engine (`tools/spec/grave_dump.lua`).

### The bug review

An independent review of `Grave.lua`, its data and specs (probes over 200 seeds on a full and a small bag, both sides,
mutations): nothing crashed or left the body grown by `Margin`, no race or pool problem. Fixed test-first:

1. **A bone could shoot sideways across a full bag** (8 of 5,600 bones over 200 seeds; worst 315 units across in 0.045 s,
   3.5 units a 0.0005 s step at strength 0.84). The cell picker compared only the downward landing speed with
   `BONE_SPEED`, and the bone went across to its heap spot over the same fall. It now counts the speed across too; if no
   cell is slow enough, the bone's spot is pulled toward where it falls from (`b.pulled`). A test over 200 seeds keeps
   every bone under `BONE_SPEED` with no bone pulled at the shipped numbers (the picker alone), another forces the pull
   (`BONE_SPEED` 300).
2. **Crumbled stone showed through the rising earth**: falling cells rested on the body's bottom, under the line, while
   the sink began before the last fell. They rest on the line now.
3. **A see-through strip above the soil**: `ground.png`'s top 5 of 32 rows are clear (`GROUND_CLEAR` 0.2), and the slab
   was cut at the band's top. It is cut at the soil's visible top; on the close the line follows the earth only once it has
   grown past its clear edge.
4. **A body 0 units wide or tall** looped without end laying out cells; it gets one cell. A falling piece too big for its
   room is drawn smaller about its middle (a corner case of tiny bodies only).

A second review of those fixes alone found no regression a player can hit and one NaN: a body with no height divided
each cell's sag by it (every quad at NaN). Fixed test-first (the zero-size test now checks what is drawn is finite). Its
mutants showed the two halves of fix 1 hid each other in the tests; the two tests above each fail on their own mutant.
**Left as it is:** the pull lands a pulled bone straight down at its cell (it never fires at the shipped numbers);
`Count` and `Cell` have no upper bound past the 160-cell cap (as the siblings').

### The tiling origin

Found by the Windshaper review (§57), fixed test-first (the test seen red): the rising slab and the rotting cells tiled the body's art from the body's top left, while BetterBags tiles `Panel.Fill` from the fill's own corner (`panel:FillRect()`, BetterBags next/panel.lua; OVERREACH past a docked full bag's screen edge on the LEFT, and moved by `FillInsets`), so on the bank the art jumped as the run handed over to the panel or took over from it. `runProto:art` now tiles from the fill's corner on the screen (never mirrored), else the body's (a panel without `FillRect`, or one returning nil), as Tempest does (§57). The test (`grave_spec.lua`, "tiles the slab and the rotting cells from where the panel's own fill starts ...") checks every body-art piece's texture coordinates at its corners against a fill corner moved off the body's on both sides and above its top, both sides, both phases; a run ignoring the fill's top, or tiling from the body's left, fails it (each mutant seen red). The grave earth bands (open and sink) also take their `u` from `art`, so they share the origin: a fixed phase shift of art that never hands over to the fill.

### Not done, not known

- **Not seen in game:** the look, the fonts at the UI scales the pixel rules cover, the cost of a close (the most textures
  of the family), the art phase at the hand-off.
- **Mirrored art:** on a panel on the left of the screen the bones, soil and wisps are flipped, so they read lit from the
  top right (as Wardrum's chips).
- **A very short sink** (under about 0.05 s) cuts a bone more than a unit a frame; `Check` cannot see it (the heap's height
  depends on the body).
- **Per-frame garbage tables** (as the siblings').
