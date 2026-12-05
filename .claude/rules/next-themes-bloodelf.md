---
paths:
  - "themes/next/Sunfire.lua"
  - "themes/next/BloodElf.lua"
  - "tools/next_bloodelf.py"
  - "tools/spec/sunfire_spec.lua"
  - "tools/spec/sunfire_dump.lua"
---

## 40. The Races - Blood Elf theme and its engine (`themes/next/BloodElf.lua`, `themes/next/Sunfire.lua`)

Asked (the user): "just like we had other snazzy themes in betterbags for glitch, frozen, papercraft, etc, we need to
make another really, really fancy theme for blood elves. do some research on blood elf architecture (silvermoon city,
quel'thalas, the sunwell, sweeping red-and-gold spires, ornate filigree, floating arcane brooms and self-sweeping magic,
phoenix and sunburst motifs, verdant spheres), and make it really glam like the others, with cool open and close
animations (maybe open is golden arcane runes tracing the window's filigree frame while a phoenix sweeps across and
leaves it shimmering into place in its wake, and close is the window bursting into phoenix fire and burning down to
glowing embers that drift up toward a sunwell-style radiance? floating mana crystals orbiting the frame and gold leaf
peeling and reforming would be cool touches too.) be super creative here. go nuts."

A new theme, key `RacesBloodElf` ("Races - Blood Elf"; the classic theme `themes/BloodElf.lua` is Sonata's, a separate
registry). Its engine is this addon's own, the fifteenth `HeraldHooks.lua` drives through `ns.PanelEngines`. TOC order:
Herald, Forge, Bloom, Gizmo, Prism, Howl, Rift, Beacon, Magma, Tide, Scrap, Brush, Hatch, Chisel, Sunfire, Wardrum (Races - Orc, next-themes-orc.md §41), Grave (Races - Undead, next-themes-undead.md §42), Stampede (Races - Tauren, next-themes-tauren.md §43), Hex (Races - Troll, next-themes-troll.md §44), Jackpot (Races - Goblin, next-themes-goblin.md §45), Siphon (Races - Nightborne, next-themes-nightborne.md §46), Avalanche (Races - Highmountain, next-themes-highmountain.md §47), Hunt (Races - Mag'har Orc, next-themes-maghar.md §48), Soar (Races - Zandalari Troll, next-themes-zandalari.md §49), Caravan (Races - Vulpera, next-themes-vulpera.md §50), Tangle (Races - Haranir, next-themes-haranir.md §51), Glaze (Aero Glass, next-themes-aeroglass.md §52), Genie (MacOS - Light, next-themes-macoslight.md §53), Expose (MacOS - Dark, next-themes-macosdark.md §54), Gilt (Art Deco, next-themes-artdeco.md §55), Zephyr (Races - High Order Skyborne, next-themes-highorderskyborne.md §56), Tempest (Races - Windshaper Skyborne, next-themes-windshaperskyborne.md §57), then the hooks;
next-themes-human.md §26 has the family's contract. The hooks needed no code change, only their header comment.

### The look (`themes/next/BloodElf.lua`, `tools/next_bloodelf.py`, `textures/next/BloodElf/`)

Per the Warcraft wiki (warcraft.wiki.gg: Blood elf, Blood elf (playable), Silvermoon City, Quel'Thalas, Sunwell, Phoenix):
Silvermoon is built "primarily out of radiant white stone and adorned with crimson tapestry", its "majestic spires" and
floating spires powered by crystals; the phoenix is the blood elves' "blazon" (the people rose "from the ashes"); they
drained "mana crystals"; elves built "brooms that constantly sweep their streets"; Quel'Thalas is the "Land of Eternal
Spring"; the Sunwell is "a brilliant fount of energy". From summaries of the long pages only (not read verbatim): red,
gold and a little blue are their colours, a gold phoenix on red marks Silvermoon, flower-shaped levitating ornaments.
- **Not in the wiki's text:** filigree, sunbursts, gold leaf, the Sunwell's colour, what a verdant sphere looks like (its
  page was missing). Those come from the brief; the emblem (a gold phoenix rising in a sunburst on a crimson roundel)
  is this theme's own, no copy of the blood elf crest.
- **Kept apart from its neighbours:** Pandaren is dark red lacquer and gold (next-themes-pandaren.md); here the frame is
  the wiki's radiant white stone with gold filigree, the body crimson velvet. Lightforged's close is taken up a pillar of
  light (next-themes-lightforged.md); here the radiance is a sunburst at the top that embers are drawn into, not a beam.
  Dracthyr's close is a flame front crossing sideways and cells flaking into scales (next-themes-dracthyr.md); here the
  bag burns down from the top in columns with a ragged front, embers and gold leaf travelling to the radiance.

**At rest:**
- **Body:** deep crimson velvet with a faint gold damask (`body.png`, 256).
- **Inner side:** a slender radiant-white marble pilaster inlaid with gold filigree, rubies set in it (`frame.png`).
- **Top and bottom:** a marble arch band of gold filigree with gold sunburst medallions (`arch.png`); a thin gold
  filigree band on marble (`base.png`).
- **By the title:** the phoenix emblem, a warm light breathing behind it, a ring of six mana crystals slowly turning
  round it (`ring.png`, `Motion.Spin`, a turn every 16 s): the brief's crystals orbiting the frame, at rest.
- **In the feather:** a mana crystal floating near the top (`Bob`), an arcane broom sweeping by itself (`Sway` about its
  top, the wiki's self-sweeping brooms), and a verdant sphere at the foot, its orb pulsing; gold motes drifting down the
  feather and faintly behind the items (BetterBags' `Panel.Snow`).
- **Small bag:** the marble pilaster down both sides (the outer side its own art, `frame_outer.png`, lit from the top
  left: span art is never flipped for the outer side) and a solid marble block at each corner (`corner_*.png`: opaque
  from 10 to 54 of 64, a gold rim, a sunburst rosette, a ruby), capping the joints, the bands and pilasters ending under
  it. A full bag has one more at the bottom inner corner, where the pilaster meets the bottom band.
- **The corners, reworked** (asked: "the corners on the Blood Elf frame definitely needs fixing"): the first corners
  were slim marble-and-gold pieces, mostly see-through, so the pilasters and bands ran past each other at the joints;
  the blocks now cover each joint.
- **Small parts:** gold glints, sun, flame and a little mana blue for sparkles; crimson tabs with a leaf-pointed end, the
  chosen one gold-rimmed with a sun-glow line; buttons of gold and crimson.

**Text:** two SIL Open Font License faces from google/fonts, saved in `fonts/bloodelf` with their licenses:
- Cormorant SC SemiBold (Christian Thalmann; `ofl/cormorantsc`), regal small capitals, for large text: the title, the
  empty text, dialog, confirm and settings titles, the brand.
- Bellefair (Nick Shinn; `ofl/bellefair`), elegant and readable from 13 px, for sections, tabs, top tabs, settings
  sections and nav groups.
- Both static (no `fvar`), with all of basic Latin and every accented letter of the eight Latin locales; Bellefair has
  no Cyrillic, so both are drawn in the Latin locales only. Italiana, the first choice for titles, lacks two letters the
  Latin locales need and was dropped (a standard-library `cmap` reader; samples at 11 to 24 px looked at before use).

### The data (`Panel.Sunfire`)

```
Sunfire = {
  Open = { Reveal, Away,
    Trace    = { Texture, Color, Alpha, BlendMode, Width, Tile, Time, Spark, SparkColor, SparkSize },
    Burst    = { Texture, Color, Alpha, BlendMode, Size, Time, Spin },
    Phoenix  = { Texture, Color, Alpha, BlendMode, Frames, Rate, Size, Time, Turns, Trail, TrailColor, TrailWidth,
                 TrailLag, Segments, Reach },
    Gild     = { Texture, Color, Alpha, BlendMode, Tile, Leaf, LeafColor, LeafTile, Across, Down, Sweep, Stagger, Each },
    Crystals = { Texture, Colors, Alpha, BlendMode, Count, Size, Orbit = { x share, y share }, Turns, Time } },
  Close = { Hide, Vanish,
    Burn     = { Texture, Color, Alpha, BlendMode, Tile, In, Time, Columns, Ragged, Edge, EdgeColor, EdgeHeight },
    Ignite   = { Texture, Color, Alpha, BlendMode, Time },
    Flames   = { Texture, Colors, Alpha, BlendMode, Height, Tile, Scroll },
    Embers   = { Texture, Colors, Alpha, BlendMode, Count, Size, Life, Sway = { how far, per second }, Spin, Reach },
    Leaf     = { as Embers },
    Radiance = { Texture, Color, Alpha, BlendMode, Size, Time } },
}
```

Keys: `ns.Sunfire.KEYS`, `OPEN_KEYS`, `TRACE_KEYS`, `BURST_KEYS`, `PHOENIX_KEYS`, `GILD_KEYS`, `CRYSTALS_KEYS`, `CLOSE_KEYS`, `BURN_KEYS`,
`GLOW_KEYS` (Ignite and Radiance), `FLAMES_KEYS`, `MOTE_KEYS` (Embers and Leaf).

**`ns.Sunfire:Check(spec)`** works as the siblings' does (unknown keys, non-tables, kinds, what a run needs; every
window from 0). It also refuses:
- **The open:** `Reveal` ending after `BUDGET` (0.95); `Away` missing while any part would linger, or starting before
  `Reveal`'s end; the phoenix's `Time` ending after `Away`'s end; the burst's and the trace's ending after `Reveal`'s
  end; the crystals' ending after `Away`'s end; `Gild.Sweep[2] + Each` after `Reveal`'s start (every cell turned over to
  the body's art before the panel shows: the panel is handed it whole); `Gild.Stagger` longer than `Sweep`;
  `Gild.Each` or a trace, burst, phoenix, crystal or `Away` window shorter than `MIN_SPAN` (0.03); `Segments` not a
  whole number; `Phoenix.Turns` of 0 (the bird stood still from 0.3 to 0.8 of its flight, then turned a quarter in one
  frame); any number that is not finite (an infinity or NaN passes as a number and leaves corners NaN); `Orbit` outside 0
  to 1.
- **The close:** `Vanish` ending after `Hide`; `Ignite`, `Flames`, `Embers`, `Leaf` or `Radiance` without `Burn`; `In`
  ending after `Vanish`'s start; the burn or the ignition starting before `Vanish`'s end; the radiance starting before
  the burn or ending before the last ember and leaf can reach it (`Burn.Time[2]` plus the longer `Life`); a burn,
  ignition, radiance or `In` window shorter than `MIN_SPAN`.
- **Checked only by the spec:** the `Colors` lists, `SparkColor`, `TrailColor`, `LeafColor` and `EdgeColor` are
  resolved against every shipped theme's palette by `tools/spec/sunfire_spec.lua`.

### The engine (`ns.Sunfire`, `themes/next/Sunfire.lua`)

The family's means: pooled 1 x 1 textures on its own layer (`DIALOG`, level 39, over every panel, no mouse), each moved
with `SetVertexOffset`, both triangles' winding decided together, mirrored about the body's middle on a panel on the
left of the screen. Art that tiles the body takes its `u` straight from `art`, never reordered.

**Parts that live at a wall are kept in by their size, not faded** (Chisel's lesson): the trace's lines are drawn inside
the body along its edges; its sparks are kept in by half their size; the phoenix's loop is held in by half its diagonal
(it turns), and only its exit goes past the inner side; the sunburst is at most what keeps it in however it turns; the crystals' orbit is shrunk by their size. Only small parts that travel (embers, leaf) use `held` (fading as their
leading edge nears the outer side, top or bottom; past the inner side over `Reach`, or with none held in there too).

**Opening** (`Unfold`, the panel's alpha `smoothstep` over `Reveal`):
- **The trace:** two paths from the top inner corner over `Time` (smoothstep): the top then the outer side; the inner
  side then the bottom. Each side's line of light (added) is `Width` in from its edge, its art laid along its path
  from the corner (`u` = distance / `Tile`), cut at the head; each line stops short of the one before it, so no corner is
  drawn twice (added, it would double). Every line shows from the trace's start at no length and grows: a line popping on
  at full strength as its tracer turned a corner was found by the smoothness check. A spark rides each head along the lines' middle (the body inset half a line), the same share of its way as
  the lines are of theirs (a head on each line's own middle jumped about a line's width at each corner), in and out over
  the first and last tenth. The lines fade over `Away`.
- **The sunburst** (`Burst`): a turned square `Size` across (at most the body's shorter side over the square root of
  two, so it stays inside however it turns), in the body's middle, turning `Spin` degrees a second, swelling once over
  `Time` (`sin(pi u)`), added.
- **The phoenix** (`birdAt`, `drawPhoenix`): `Size` across (at most half the body each way), its `Frames` side by side,
  changing `Rate` a second. Over `Time` it comes out of the body's middle, growing from 0.3 of its size to its size over
  the first fifth; spirals out over the first three tenths (`smoothstep(0, 0.3, u)`) onto an ellipse held in by half its
  diagonal; flies `Turns` times round it (from below, counterclockwise, eased by `smoothstep`); and over the last fifth
  leaves toward `Reach` past the inner side, fading by its leading edge (`reachOf`; with no reach, held in there). It is
  turned to its heading (a central difference along its path); its art, drawn flying toward the inner side, is turned
  over across its length when it flies toward the outer side, so it stays upright, squeezed through edge-on while its
  heading is within 30 degrees of upright (`FLIP`: `clamp(-cos(heading) / 0.5, -1, 1)` of its height), never mirrored
  at once. In and out over the first and last tenth of `Time`. Its trail is a ribbon of
  `Segments` quads along the path it flew over the last `TrailLag` seconds, `TrailWidth` wide at the bird (at most its
  size) tapering to nothing, its art laid from the bird back, added.
- **The gilding** (`Gild`, `drawGild`): the body as `Across` x `Down` cells. Over `Sweep` they turn in from the body's
  middle outward, each starting by its middle's distance from the body's plus up to `Stagger` at random. Over `Each` a
  cell flips about its middle line: its width is `|sin(1.5 pi f)|` of the cell's, so it comes in edge-on as gold leaf
  (`Leaf`, tiled every `LeafTile`, `LeafColor`), is face on at a third, edge-on again at two thirds, where it turns
  over to the body's own art (laid where it lies, `Tile`), face on by its end. Each face fades near edge-on (gold
  `smoothstep(0, 0.15, f) * (1 - smoothstep(0.55, 2/3, f))`, art `smoothstep(2/3, 0.8, f)`): a card popping on at full
  strength as it turned over was found by the smoothness check. The cells fade over `Away`, the panel under them.
- The panel shows over `Reveal`, every cell already turned over to the body's art.
- **The crystals:** `Count` round the body's middle on an ellipse (`Orbit` of its half width and height, less a crystal's
  size), `Turns` a second, evenly spaced, 0.8 to 1 of their size and 0.65 to 1 of their strength by where they are in their
  orbit, twinkling (`TWINKLE`, 3 a second), in and out over the first and last fifth of `Time`.

**Closing** (`Raise` while the panel fades over `Vanish` and hides at `Hide`, then alone on the driver):
- **The burn:** the body as `Columns` columns of its own art, shown over `In`. Over `Time` (smoothstep) the front goes
  down from the top; each column is cut at the front plus its own share of `Ragged`, scaled by `sin(pi e)` so none at the
  burn's ends: a ragged front, the columns still tiling the body at both ends. A char edge (added) `EdgeHeight` under each
  column's front, and a band of flame `Height` above it (cut at the body's top, its art's top fading out), its art
  drifting toward the inner side `Scroll` tiles a second on either side of the screen (it cannot flow up: its art fades
  out at its top), its colour along
  `Colors` by how far the burn has come; both in and out over the first and last tenth of the burn.
- **Ignite:** one soft swell over the whole body, `sin(pi u)` over its `Time`: the brief's "bursting into phoenix fire".
- **Embers and gold leaf:** `Count` each, born at random through the burn at random across the body, starting where their
  column's front was then; each travels to the radiance's middle (give or take three tenths of its radius) over `Life`
  (smoothstep), swaying across, `sin(pi life)`; the leaf (blended shaded art) turns at `Spin` and flips.
- **Radiance:** a sunburst at the body's top middle (`Size`, at most the body), `sin(pi u)` over its `Time`, lit until the
  last ember and leaf can reach it (Check).
- Every close part at the panel's strength as it began.

### The theme's numbers and why

- **Open:** a sunburst 300 across in a softened gold from 0 to 0.34, turning 40 degrees a second; the phoenix 170
  across from 0.06 to 0.82, one loop, its ribbon 60 wide over the last 0.14 s in 12 segments, out 160 past the inner side
  (first 0.06 to 0.7: it moved 3.02 units a step on a 458 x 1000 bag); the trace 10 wide from 0.1 to 0.5, sparks 30; six
  mana crystals 30 across orbiting at 0.72 and 0.42 of the half body, a third of a turn a second, from 0.02 to 0.95; the
  gilding 6 x 9 cells of gold leaf (tile 128) turning in from 0.22 to 0.5, up to 0.06 late, each over 0.18, all turned
  by 0.68; `Reveal` 0.68 to 0.86, `Away` 0.86 to 0.95. Gone by 0.95.
- **The open, reworked** (asked: "the opening animation isn't all that visually interesting"): the first open traced
  the frame while one phoenix crossed the bag in an arc and the bag shimmered into place in its wake, a band and a soft
  edge; most of it read as one sideways wipe. Now a sunburst ignites, the phoenix bursts out of it and loops round the
  whole bag on a ribbon of fire, and the bag gilds itself in cell by cell from the middle (the brief's "gold leaf peeling
  and reforming"), each gold card turning over to the crimson. `Wake`, `Arc`, `TrailLength` and the shimmer art are gone.
- **Close:** 18 columns, ragged by 22, burning from 0.3 to 0.86; the ignition from 0.3 to 0.52; flames 120 tall, gold to
  flame to crimson; 44 embers 8 to 14 across living 0.8 and 14 pieces of gold leaf 16 to 24 living 1.0; the radiance 260
  across in a softened gold, lit from 0.3 to 1.9. Gone by 1.9.
- **From the storyboards:** the first open drew the trace too faint to see (6 wide in gold, now 10 in a lighter gold) and
  the phoenix small (120, now 170); the first close drew the
  flames as a flat pale strip (70 tall from sun white, now 120 from gold), the front in stair steps (12 columns, now 18),
  the radiance as a harsh white star (now a softened gold) and the embers too small. Flames and embers are added light:
  over the storyboards' pale stand-in for the world they read paler than they will over a game scene.
- **Cost, full size:** an open takes 6 x 9 x 2 (both faces of each cell) + 4 + 2 + 1 + 1 + 12 + 6 = 134 textures; a close 54 + 1 + 1 + 44 + 14 = 114. Not
  measured in game.

### Coverage

- `tools/spec/sunfire_spec.lua` (55): loading; `Check` (every rule above, the shipped theme with its palette names); the
  theme's say; the key tables; the layer; `held` both ways; the sunburst (in the middle, turning, swelling, kept in); the
  phoenix coming out of the middle and growing, on its loop, turned to its heading and turned over (the expected angle
  worked out on the ellipse), leaving past the inner side and fading by its reach; its ribbon (as wide as given at the
  bird, nothing at its tail, along the path it flew); the trace (both ways from the corner, inside the body, never
  doubled, its art along its path, shown at no length from its start) and its sparks on the lines' middle; the gilding
  (cells from the middle outward, gold leaf then the body's art where it lies, every cell turned by 0.64, faded over
  `Away`); the crystals; inside and smooth (no middle moving over 3 units and no strength over 0.06 in 0.0005 s, nothing
  over a unit across showing or hiding at more than 0.06) both sides at two scales; the mirror image; the close (as
  before); the shipped numbers on 210 x 151.2 at 0.7, 458 x 900 and 458 x 1000, both sides, both phases, checked every
  0.0005 s; odd sets `Check` takes (no gild, a 1 x 1 gild, no segments, no turns, three turns, sizes far past the body),
  smooth too; runs.
- `tools/spec/herald_hooks_spec.lua` (4 new): the test sunfire checks clean; on BetterBags' real backpack, gilded into
  place where it rests and saying it has shown at its `Reveal`'s end; burned where it stands, hidden at `Hide`, lingering
  and given back as it opens again; mirrored on the bank; the engines in TOC order, with `OnError` on all fifteen.
- Storyboards from the real engine (`tools/spec/sunfire_dump.lua`).

### The bug review (of the first open)

An independent review of `Sunfire.lua`, its data and its specs, with the shipped numbers on 216 x 300 at 0.7, 458 x 900
and 458 x 1000 sampled every 0.0005 s, both sides, three seeds (nothing outside the body or its reach, no quad wound
wrong, the largest step 2.86 units and 0.0197 of strength, nothing showing or hiding above 0.002), odd numbers `Check`
takes, and 78 mutations (42 caught at once, 12 equivalent: redundant guards). No bug a player can hit at the shipped
numbers. Fixed test-first:

1. **The spark cut the trace's corners** (data `Check` took): it jumped about a line's width as its tracer turned a corner
   (5.6 units in 0.0005 s with a spark 4 across on lines 10 wide; 47.9 with lines half the body wide). It runs along the
   lines' middle now.
2. **`Away` and `Burn.In` had no least length** (data `Check` took): a ten-thousandth popped the lines, the wake and the
   columns. `Check` wants `MIN_SPAN` for each.
3. **The flames' drift was not mirrored**: toward the outer side on the bank. It goes toward the inner side on either.
4. **Test gaps, each shown by a surviving mutation:** `held` with a reach, the phoenix's reach fade, the trail's, shimmer's
   and edges' art coordinates, the shipped numbers' containment checked every 0.0005 s (it was every 0.01); a misnamed
   hooks test. Each has a test. Other survivors are clamps only odd data reaches, left untested (listed in the review).

The fixes are local to drawing and `Check` and add no state, so a second review of them alone was skipped.
**Pre-existing, the family's:** a close begun mid-open takes its strength from the panel's alpha, which is 0 while the
open is still sweeping, so it draws nothing.

### The bug review of the reworked open

An independent review of the new open alone (the sunburst, `birdAt`, `drawPhoenix` and its ribbon, `drawGild`, their
`Check` rules and `clearOf`), the shipped numbers on 210 x 151.2 at 0.7, 458 x 900 and 458 x 1000 sampled every
0.0005 s on both sides, and 29 mutations (18 caught at once, 6 equivalent: guards `Check` already makes redundant).
Checked and fine: inside the body or its reach (the turned bird held in by its half diagonal, the ribbon no wider than
the bird), the bird turning at most 3.7 degrees a step, its growth, exit and reach fade continuous, the ribbon starting
collapsed with no NaN, the gild cards continuous at 0, 2/3 and 1, the burst at its ends, the mirror, `ClearTime`.
Fixed test-first:

1. **The phoenix's art turned over in one frame at full strength** each time its heading crossed upright (three times a
   flight, at every size; `smooth` follows middles and strength, not which way art faces). It now squeezes through
   edge-on (above). The test reads which way the art faces from its corners and coordinates (`artAxes`) every 0.0005 s.
2. **`Turns = 0`** passed `Check` and snapped the bird a quarter turn in one frame; refused.
3. **Infinities** passed `Check` as numbers (`Rate`, `Reach`, `Turns`) and drew NaN corners; refused.
4. **Test gaps:** the art's turning over was checked only by `run.flipped` (removing it passed the spec); `Gild.Each`,
   `Burst.Time` and `Phoenix.Time` had no test of their least length. Each has one.

Left as it is: **the ribbon's quads overlap where the loop is tightest** (at its ends on a small bag the path's radius is
9.5 against a ribbon half width of 21): up to 18% of the ribbon drawn twice or more for a moment on a small bag, 7.7% on
a full one. It is added light, so those places glow brighter, which reads as fire bunching at the turn; every quad is
wound right. Sharing each joint's corners or capping the width by the curvature would remove it if it shows in game.

### The tiling origin

Found by the Windshaper review (§57), fixed test-first (the test seen red): the gilded cells' body-art faces and the burning columns tiled the body's art from the body's top left, while BetterBags tiles `Panel.Fill` from the fill's own corner (`panel:FillRect()`, BetterBags next/panel.lua; OVERREACH past a docked full bag's screen edge on the LEFT, and moved by `FillInsets`), so on the bank the art jumped as the run handed over to the panel or took over from it. `runProto:art` now tiles from the fill's corner on the screen (never mirrored), else the body's (a panel without `FillRect`, or one returning nil), as Tempest does (§57). The test (`sunfire_spec.lua`, "tiles the gilded cells and the burning columns from where the panel's own fill starts ...") checks every body-art piece's texture coordinates at its corners against a fill corner moved off the body's on both sides and above its top, both sides, both phases; a run ignoring the fill's top, or tiling from the body's left, fails it (each mutant seen red). The gold-leaf faces, char edges and flame strips also take their `u` from `art`, so they share the origin: a fixed phase shift of art that never hands over to the fill.

### Not done, not known

- **Not seen in game:** the look, the fonts at the UI scales the pixel rules cover, the cost of a run, the body's art phase
  at the hand-off (tiled from the fill's own corner since §57's fix above; the cells at 256, the fill at its file's size).
- **Per-frame garbage tables** (as the siblings').
