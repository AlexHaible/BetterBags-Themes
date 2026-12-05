---
paths:
  - "themes/next/Brush.lua"
  - "themes/next/Pandaren.lua"
  - "tools/next_pandaren.py"
  - "tools/spec/brush_spec.lua"
  - "tools/spec/brush_dump.lua"
---

## 37. The Races - Pandaren theme and its engine (`themes/next/Pandaren.lua`, `themes/next/Brush.lua`)

Asked (the user): "just like we had other snazzy themes in betterbags for glitch, frozen, papercraft, etc, we need to
make another really, really fancy theme for pandaren. do some research on pandaren architecture (the wandering isle, the
jade forest, pagodas, lacquered wood, cherry blossoms), and make it really glam like the others, with cool open and close
animations (maybe open is a scroll unrolling with ink brushing itself onto the window, and close is it scattering into
cherry blossom petals carried off on the wind?) be super creative here. go nuts."

A new theme, key `RacesPandaren` ("Races - Pandaren"; the classic theme of the same key is Sonata's, a separate
registry). Its engine is this addon's own, the twelfth `HeraldHooks.lua` drives through `ns.PanelEngines`. TOC order:
Herald, Forge, Bloom, Gizmo, Prism, Howl, Rift, Beacon, Magma, Tide, Scrap, Brush, Hatch (Races - Dracthyr, next-themes-dracthyr.md §38), Chisel (Races - Earthen, next-themes-earthen.md §39), Sunfire (Races - Blood Elf, next-themes-bloodelf.md §40), Wardrum (Races - Orc, next-themes-orc.md §41), Grave (Races - Undead, next-themes-undead.md §42), Stampede (Races - Tauren, next-themes-tauren.md §43), Hex (Races - Troll, next-themes-troll.md §44), Jackpot (Races - Goblin, next-themes-goblin.md §45), Siphon (Races - Nightborne, next-themes-nightborne.md §46), Avalanche (Races - Highmountain, next-themes-highmountain.md §47), Hunt (Races - Mag'har Orc, next-themes-maghar.md §48), Soar (Races - Zandalari Troll, next-themes-zandalari.md §49), Caravan (Races - Vulpera, next-themes-vulpera.md §50), Tangle (Races - Haranir, next-themes-haranir.md §51), Glaze (Aero Glass, next-themes-aeroglass.md §52), Genie (MacOS - Light, next-themes-macoslight.md §53), Expose (MacOS - Dark, next-themes-macosdark.md §54), Gilt (Art Deco, next-themes-artdeco.md §55), Zephyr (Races - High Order Skyborne, next-themes-highorderskyborne.md §56), Tempest (Races - Windshaper Skyborne, next-themes-windshaperskyborne.md §57), then the hooks; next-themes-human.md
§26 has the family's contract. The hooks needed no code change, only their header comment. (`Brush`, not `Scroll`:
BetterBags already means ornament motion and scroll bars by that word.)

### The look (`themes/next/Pandaren.lua`, `tools/next_pandaren.py`, `textures/next/Pandaren/`)

Per the Warcraft wiki (warcraft.wiki.gg: Pandaren, Pandaren (playable), Wandering Isle, Shen-zin Su, Jade Forest, Temple
of the Jade Serpent, Pandaria): the Wandering Isle on the turtle Shen-zin Su; the Jade Forest's "emerald bamboo" and
"statuesque stone spires"; the Temple of the Jade Serpent with its "living archives" (Scrollkeeper's Sanctum); jade, silk,
cranes, cloud serpents, the August Celestials, the Mists; scrolls in a constructed script.
- **From the brief, not the wiki:** lacquered wood, pagodas, red and gold, cherry blossoms (the wiki's text names none of
  them; the palette is inferred).
- **This theme's own:** the emblem (a jade disc carved with cloud scrolls in a gold rim) and the seal (a paw print).
  No script, real or invented, is drawn anywhere.
- **Kept apart from its neighbours:** the Human theme's banner unrolls down from one rod (next-themes-human.md); this is a
  handscroll opened from its middle, two rollers parting sideways. Papercraft owns a cream sheet; here the paper shows
  briefly and is painted over. Halloween and Frost break the body into flying pieces from a break point; here a wind front
  crosses it and the cells crumble where they are, the petals doing the flying. Night Elf's close has feathers falling
  and fireflies rising; here petals are blown sideways out into the world.

**At rest:**
- **Body:** dark red lacquered wood (`body.png`, 256, averaging 0.15, 0.055, 0.045): panels 128 wide with a hair-fine gold
  line in their joins, a faint grain under the gloss.
- **Inner side:** a stalk of green bamboo, a node every 128 rows.
- **Top and bottom:** a pagoda eave of green glazed tiles, gold bosses in their round ends; a gold key-fret on red.
- **By the title:** the jade disc, a warm light breathing behind it.
- **In the feather:** a cherry branch in blossom reaching from the top corner, swaying (`Sway` about `TOPOUTER`); a red
  paper lantern standing at the foot, its glow flickering; cherry petals drifting down the feather and faintly behind
  the items, a gust now and then (BetterBags' `Panel.Snow`, as Halloween's leaves; its keys read in BetterBags'
  `next/snow.lua`, `FLAKE_KEYS`, `GUST_KEYS`; Appearance > Animation > Snow, Leaves and Stars turns them off).
- **Small bag:** bamboo down both sides and gold corner fittings, each drawn for its own corner.
- **Small parts:** gold glints for sparkles, a petal for the title's spark; lacquer tabs, the chosen one gold-rimmed with
  jade light under it; buttons of lacquer, jade and vermilion.

**Text:** two SIL Open Font License faces from google/fonts, saved in `fonts/pandaren` with their licenses:
- Kaushan Script (Pablo Impallari; `ofl/kaushanscript`), brush lettering, for large text: the title, the empty text,
  dialog, confirm and settings titles, the brand.
- Courgette (Sorkin Type; `ofl/courgette`), calligraphic and legible small, for sections, tabs, top tabs, settings
  sections and nav groups.
- Both static (no `fvar`), with all of basic Latin and Latin-1 and every accented letter of the eight Latin locales
  (Kaushan 127 and Courgette 126 of Latin Extended-A's 128), no Cyrillic, Hangul or CJK: drawn in the Latin locales only
  (read with a standard-library `cmap` reader).

### The data (`Panel.Brush`)

```
Brush = {
  Open = { Reveal, Away,
    Paper   = { Texture, Color, Alpha, BlendMode, Tile, Unroll },
    Rollers = { Texture, Color, Alpha, BlendMode, Width, Tile, Cap, Foot, CapHeight },
    Ink     = { Texture, Color, Alpha, BlendMode, Tile, Rows, Paint, Each, Tip, TipColor, TipSize, Edge, EdgeColor,
                EdgeTile, Spread },
    Seal    = { Texture, Color, Alpha, BlendMode, Size, Inset, Time } },
  Close = { Hide, Vanish,
    Cells  = { Texture, Color, Alpha, BlendMode, Tile, Across, Down, In, Sweep, Stagger, Crumble, Turn },
    Petals = { Texture, Colors, Alpha, BlendMode, Each, Size, Life, Drift, Fall, Sway = { how far, per second }, Spin,
               Reach },
    Gusts  = { Texture, Colors, Alpha, BlendMode, Count, Size, Stretch, Born, Life, Drift, Reach } },
}
```

Keys: `ns.Brush.KEYS`, `OPEN_KEYS`, `PAPER_KEYS`, `ROLLERS_KEYS`, `INK_KEYS`, `SEAL_KEYS`, `CLOSE_KEYS`, `CELLS_KEYS`,
`PETALS_KEYS`, `GUSTS_KEYS`.

**`ns.Brush:Check(spec)`** works as the siblings' does: unknown keys, non-tables, kinds and what a run needs. It also
refuses:
- **The open:** `Reveal` ending after `BUDGET` (0.95); `Rollers` without `Paper`; `Away` missing while paper, rollers,
  ink or a seal would linger, or starting before `Reveal`'s end; `Ink.Paint` starting before the paper's `Unroll` ends
  or ending after `Reveal`'s start (the panel is handed the body's art whole); `Each` longer than `Paint`; `Unroll` or
  the seal's `Time` ending after `Reveal`'s end; `Spread` outside 0 to 1.
- **The close:** `Vanish` ending after `Hide`; `Petals` without `Cells`; `Cells.In` ending after `Vanish`'s start;
  `Sweep` starting before `In`'s end or before `Vanish`'s end (the panel gone from under the cells); `Sway` with a negative part; `Stretch` under 1.
- **Checked only by the spec:** the `Colors` lists, `TipColor` and `EdgeColor` are resolved against every shipped theme's
  palette by `tools/spec/brush_spec.lua`.

### The engine (`ns.Brush`, `themes/next/Brush.lua`)

The family's means: pooled 1 x 1 textures on its own layer (`DIALOG`, level 33, over every panel, no mouse), each moved
with `SetVertexOffset`, both triangles' winding decided together (`first + second < 0`), mirrored about the body's middle
on a panel on the left of the screen. Art that tiles the body takes its `u` straight from `art` (measured on the screen
from the panel's own fill's corner, see The tiling origin), never reordered: on a mirrored panel it reads the right way round (the Mechagnome review's lesson). Every quad is
a parallelogram.

**Opening** (`Unfold`, the panel's alpha `smoothstep` over `Reveal`):
- **The scroll:** the rollers' middles go from either side of the body's middle (`Width` apart) out to its sides over
  `Unroll` (smoothstep), faded in over its first fifth; the paper tiles the body between them from the fill's corner; each
  roller tiles down its height, capped top and bottom (`Cap`, `CapHeight`, else the roller's width; `Foot`, the foot's
  own art drawn for the foot, else the top's turned over by its coordinates).
- **The ink:** `Rows` rows down the body; row k starts `(k - 1) * (span(Paint) - Each) / (Rows - 1)` after `Paint`'s start
  and is painted over `Each` (smoothstep), odd rows from the inner side, even rows back from the outer. What is painted
  is the body's own art where it lies, cut at the stroke's head, never stretched. Its edge (`Edge`, tinted `EdgeColor`)
  is a strip `Spread` of a row past it each way, cut at the body (its art too), laid along the stroke from its start
  (`EdgeTile`), shown until the next row has been painted over where it reaches (the last row's until `Away`). The tip
  (`Tip`, `TipSize`, tinted `TipColor`) rides the head while the row paints, fading in over the first quarter of the
  stroke and out over its last, its art drawn for a stroke toward the outer side and turned for one coming back, kept in
  by half its size.
- **The seal:** after `Time`'s start, `Size` square, `Inset` in from the outer bottom corner, pressed down from half again
  its size (`1.5 - 0.5 smoothstep(Time)`), fading in over the first four tenths, kept in at its largest.
- Everything fades over `Away`; because the ink is the body's own art at `Reveal`'s start, the panel showing under it hands
  over without a swap.

**Closing** (`Raise` while the panel fades over `Vanish` and hides at `Hide`, then alone on the driver):
- **Cells:** `Across x Down` of the body's art at their places, shown over `In`. The wind crosses from the outer side: a
  cell starts at `Sweep[1] + span(Sweep) * (1 - its middle's share of the way from the inner side)` plus up to `Stagger`
  at random. Over `Crumble` it shrinks to `1 - SHRINK` (0.3) of its size, turns `Turn` degrees (one way or the other by its
  place), fades as `(1 - f)^2` so its petals take over, held in by its turned extent and never larger than the body.
- **Petals:** `Each` from each cell, born in it over the first `SHED` (0.6) of its crumble. A petal flies `Drift` a second
  toward the inner side, falls at `Fall`, sways (`Sway`), turns at `Spin` (one way or the other) and flips (its width
  `0.25 + 0.75 |cos|`), fading in over the first tenth of `Life` and out over its last four tenths.
- **Gusts:** streaks `Stretch` times as long as they are thick blowing toward the inner side, `sin(pi age / Life)`.
- **The inner side is open:** petals and streaks may leave the body by its inner side (the side the world is on) by up to
  `Reach`, fading by their leading edge over it to nothing as that edge reaches it; never past the top, bottom or outer
  side.
- Every close part at the panel's strength as it began.

### The theme's numbers and why

- **Open:** rollers 20 wide (capped 20) parting over rice paper from 0.02 to 0.22; 6 rows of lacquer from 0.22 to 0.58,
  each over 0.14, bristles a quarter of a row past each edge, the tip 64 in a lacquer darker than the body; the seal 38,
  22 in, from 0.56 to 0.66; `Reveal` 0.6 to 0.84, `Away` 0.84 to 0.93.
- **Close:** 4 x 7 cells, the wind from 0.3 (once the bag has faded) to 0.8, `Stagger` 0.1, `Crumble` 0.32, `Turn` 35; three petals a cell, 14 to
  22, living 1.0, `Drift` 380, `Reach` 160; ten streaks. Gone by 2.09.
- **From the storyboards:** the first painted 8 rows as hard-edged blocks and a black blob for a tip (now 6 rows with dry
  bristles fraying their edges, the tip a lacquer teardrop), and its close showed dark squares with petals too small to
  read (now fewer, faster-fading cells and three larger petals each, flying further).
- **Cost, full size:** an open takes 1 + 2 + 4 + 6 x 3 + 1 = 26 textures; a close 28 + 84 + 10 = 122. Not measured in
  game.

### Coverage

- `tools/spec/brush_spec.lua`: loading; `Check` (every rule above, the shipped theme with its palette names); the theme's
  say; the key tables; the layer; the scroll (the reveal, the rollers parting and their caps, the paper between them
  tiled from the top left, each row painted from its side with its art where it lies, its bristle edge and its fading, the
  tip on the head and turned, the seal pressed, the fade, inside the body and smooth (no middle moving over 6 units and no
  strength over 0.06 in 0.0005 s, nothing over a unit across showing or hiding at more than 0.06) both sides at two scales, the mirror image, the drawn left's `u`); the petals (the fade, the cells tiling the
  body, the wind from the outer side, the crumble, petals born in their cell and flying toward the inner side, the reach
  fading and never passed, the streaks, the panel's strength, inside the body or its reach and smooth both sides at two
  scales, the mirror image, the drawn left's `u`); the shipped numbers on a 216 x 300 bag at 0.7 both sides, both phases,
  and five odd sets `Check` takes (optional parts left out, one row and one cell, nils, no paper); runs.
- **Mutants:** 35 first; three survived: the scroll shown before `Unroll` and the seal's fade-in (each led to a test), and
  deciding the winding by the first triangle alone (every quad is a parallelogram: equivalent). After the bug review, 10
  more for its fixes, all caught but one, which showed the reach's hide branch was dead code once it faded by its leading
  edge (removed).
- `tools/spec/herald_hooks_spec.lua` (4 new): the test brush checks clean; on BetterBags' real backpack, unrolled where it
  rests and saying it has shown at its `Reveal`'s end; scattered where it stands, hidden at `Hide`, lingering and given
  back as it opens again; mirrored on the bank; the engines in TOC order, with `OnError` on all twelve.
- Storyboards from the real engine (`tools/spec/brush_dump.lua`).

### The bug review

An independent review of `Brush.lua`, its data and its specs, with the shipped numbers on 216 x 300 at 0.7 and 458 x 1000
sampled every 0.0005 s, both sides, and odd numbers `Check` takes. Fixed test-first:

1. **Streaks and petals blinked out at their reach** (shipped numbers: streaks dropping 0.165 of strength in a frame,
   petals 0.097): the fade was measured by the middle, the hide by the leading edge. Both by the leading edge now.
2. **The brush tip popped on and off at full strength**, six times an open. It fades in and out at the stroke's ends.
3. **A cap with no `CapHeight` was scaled twice** (only with data `Check` takes). Now the roller's width.
4. **The foot cap was the top's art turned over, lit from below.** The foot has its own art (`Foot`, `cap_foot.png`).
5. **The bag's items showed through cells crumbling before it had faded** (shipped numbers: the first cell at 0.232 over
   a panel at 0.39). `Check` now wants `Sweep` from `Vanish`'s end; the theme's wind starts at 0.3.
6. **The specs:** the smoothness check now holds strength too and catches anything popping in or out (it found the
   scroll appearing at full strength as well: now faded in over the first fifth of `Unroll`); the odd-numbers case with no
   `Reach` checks a reach of 0.

The fixes are local to drawing and `Check` and add no state, so a second review of them alone was skipped.

### The tiling origin

The body's art on the ink and the cells now tiles from the panel's own fill's corner (`panel:FillRect()`, read once in `Begin`
before any piece's art is laid; it reaches OVERREACH past a docked full bag's screen edge, and a `Panel.Fill` inset moves
it), else the body's top left, as Tempest (next-themes-windshaperskyborne.md §57) does, so on a docked bank the art no
longer jumps where the ink hands over to the panel or the cells take over from it (`runProto:art`, measured on the screen). Only tiled art moves: with no tile, `art` keeps
the body's share. The engine's other tiled parts (the paper) tile from the same corner, so they stay on the art they lie
over; none hands over to a rest ornament. A panel without `FillRect`, or with it returning nil, keeps the body's corner.
Covered by `tools/spec/brush_spec.lua` ("on the bank tiles the ink and the cells from where the panel's own fill starts"): both sides,
both phases, the fill's corner off the body's on both sides and above its top, and with no `FillRect` or a nil one; seen
red on the left first, and mutants ignoring the fill's top, using the body's left, or getting only the left wrong each
fail.

### Not done, not known

- **Not seen in game:** the look, the fonts at the UI scales the pixel rules cover, the cost of a run, the body's art
  at the hand-off (the ink now tiles from the fill's corner, tested; at 256, the panel's fill at its file's size, unseen).
- **Per-frame garbage tables** (as the siblings').
