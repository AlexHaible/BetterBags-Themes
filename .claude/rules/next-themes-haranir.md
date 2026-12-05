---
paths:
  - "themes/next/Tangle.lua"
  - "themes/next/Haranir.lua"
  - "tools/next_haranir.py"
  - "tools/spec/tangle_spec.lua"
  - "tools/spec/tangle_dump.lua"
---

## 51. The Races - Haranir theme and its engine (`themes/next/Haranir.lua`, `themes/next/Tangle.lua`)

Asked (the user): "just like we had other snazzy themes in betterbags for glitch, frozen, papercraft, etc, we need to make
another really, really fancy theme for haranir. do some research on haranir architecture and visual style (harandar, their
roots-and-overgrowth aesthetic), and make it really glam like the others, with cool open and close animations (maybe open
is roots and vines weaving the window together with bioluminescent spores, and close is it decomposing back into the soil
and being pulled underground by roots?) be super creative here. go nuts."

A new theme, key `RacesHaranir` ("Races - Haranir"; the classic theme `themes/Haranir.lua` is Sonata's, a separate
registry). Its engine is this addon's own, the twenty-sixth `HeraldHooks.lua` drives through `ns.PanelEngines` (layer
level 61). TOC order: ... Hunt, Soar, Caravan, Tangle, Glaze (Aero Glass, next-themes-aeroglass.md §52), Genie (MacOS - Light, next-themes-macoslight.md §53), Expose (MacOS - Dark, next-themes-macosdark.md §54), Gilt (Art Deco, next-themes-artdeco.md §55), Zephyr (Races - High Order Skyborne, next-themes-highorderskyborne.md §56), Tempest (Races - Windshaper Skyborne, next-themes-windshaperskyborne.md §57), then the hooks; `themes/next/Haranir.lua` after `Vulpera.lua`, in
both TOCs. next-themes-human.md §26 has the family's contract. The hooks needed no code change, only their header
comment. `Bloom.lua` is an older engine: the name was taken, hence Tangle (after the Tangleknot, a place in Harandar). It
was built after Vulpera (§50) with every finding of its, Zandalari's, Mag'har's and Highmountain's bug reviews as a
requirement.

**Kept apart from its neighbours:** Vulpera (§50) is dusk canvas, brass and lantern light; Nightborne (§46) arcane
violet and silver; Troll (§44) jungle and voodoo; Zandalari (§49) gold and jade. Here: a root cathedral in the deep,
living root-wood, loam and moss lit from within by bioluminescent fungi and spores, cool cyan-green and fungal violet.

### The look (`themes/next/Haranir.lua`, `tools/next_haranir.py`, `textures/next/Haranir/`)

Per the Warcraft wiki (warcraft.wiki.gg: Haranir, Haranir (playable), Harandar, Great roots; read 2026-11-22; the quotes
are in the theme's header): a reclusive people of Harandar, "a primordial jungle that lies where the roots of the World
Trees converge", "subterranean guardians of sacred and hidden lands", "grayish-purple skin", "clothing made out of leaves
and thorns", they "can shapeshift into bats", "read the history of an ancient by reading the rings of wood in their
roots", and their Zur'ashar paint history on Harandar's walls; Harandar is "A bioluminscent primordial jungle" (sic).
- **Not on the pages read:** any colour of the glow, of Harandar, of their buildings or crest; how their dwellings look
  (the Den's page is a stub); the shapes of their paint. So the palette, the glow colours, the painted lines (simple
  flowing lines, dots and spirals), the emblem (a cut root's rings with a glowing spiral sprout, ringed by a thorned
  root) and both animations are this theme's own. No game crest or art copied. The user's standing rule (no hanging
  banners or cloth) holds: roots grow up and along, nothing dangles. No skulls.

**At rest** (39 power-of-two RGBA PNGs, seeded, byte-identical reruns, made in parallel through `multiprocessing`):
- **Body:** dark loam and packed root-wood grain (`body.png`, 256, average 0.071, 0.061, 0.091), a few hair-thin
  mycelium threads barely glowing.
- **Frame:** braided living roots along the inner side, moss in the creases, tiny glowing caps, a fine painted glow-line
  (`frame.png`, `frame_outer.png`); along the top a great root with leaves and thorns standing up and a pulsing painted
  line (`top.png`, `glowline.png`); roots into loam at the bottom (`base.png`); four knotted root corners, each its own.
- **By the title:** the emblem (`crest.png`) and a soft glow behind it (`glow.png`, Pulse; tinted Spore only).
- **In the feather:** a grove of tall glowing mushrooms and ferns at the foot (`grove.png`, `grove_glow.png` Pulse; it
  reaches about 113 from the inner edge, a little past the ~110 guide), a bat flitting (`bat.png`, Bob), tiny glowing
  seeds high up. BetterBags' `Panel.Snow`: luminous spores drifting down slowly (no Gusts; next/snow.lua handles none).
- **Small parts** as Vulpera's: root-wood tabs, the chosen one with a glowing Spore line; heartwood buttons.

**Text:** Eagle Lake (titles) and Overlock Bold (sections, tabs), SIL Open Font License, static TTFs from google/fonts, in
`fonts/haranir` with their licenses; a standard-library `cmap` reader found basic Latin and every accented letter of the
eight Latin locales in both. Rejected: Almendra Display (no À, Ÿ), Federant (no Ÿ, …).

### The engine (`ns.Tangle`, `themes/next/Tangle.lua`)

Its header comment describes every part and constant; in short:
- **Opening (Weave):** two roots (`root.png` tiled along them by length, so the bark never slides as they grow; tapering;
  `tip.png` leading) burst up from the body's bottom corners with crumbs and spores, grow up its sides and arch over its
  top to meet, fast then easing, swaying and settling still. Vines (`vine.png`) shoot diagonally from the roots both ways
  into a diamond trellis woven over and under, a node (`halo.png`) flaring at each crossing. The window knits in diamond
  by diamond once its bounding vines have passed: each diamond is a band per vine edge whose inner corners close on the
  middle, so a shrinking hole of the diamond's shape closes, soft at its growing edge (a gradient by the slots); done, the
  pieces meet exactly. Flowers (`bloom.png`, four frames) open at some crossings and pulse, caps pop up along the roots,
  spores rise with a wobble and twinkle, a faint light breathes; the panel shows under the weave over Reveal, the rest
  fades over Away.
- **Closing (Rot):** the body's art as a sheet of cells; rot rises from the bottom as a soft front (`rot.png` turned and
  tiled every 512 so its patches never repeat in line; each corner the lesser of the front's share and the cell's fade),
  wandering glowing mycelium threads (`thread.png`, some branching, brightest at their tips) creeping ahead of it; a root
  rises beside each group of columns, waving, and curls its tip over the column's top cell; then each column is hauled
  down as one joined piece (cells share corners: no gaps) and swallowed by a heaving band of loam (`soil.png`, mounded
  top, soft edges): each cell darkens and fades by time from when it reaches the soil's top line, crumbs and dead leaves
  popping there; the last spores dim and drift down; the soil holds until the last cell is under, then fades.
- **On screen:** every part in the body grown by Margin clipped to the screen (UIParent's rect, mirrored on the left), as
  Caravan, Soar and Hunt.
- **Data keys** differ from the design's first sketch: `Weave` has no `Cell` (its cells are the trellis diamonds; Count
  of vines 2 to 6 sets the lattice), `Caps`, `Sink` and `Litter` are parts of their own. Check requires: Sink from
  FADE_TIME after Vanish's end; the close roots curled by the sink's start; the soil's fade-out from FADE_TIME after the
  sink's end; Rot.Time at least 0.3 s; the weave done by Reveal's start.
- **Cost:** most at once at 458 x 1000, open 82, close 143; at most 97 and 163 by construction. Begin about 1 ms (open)
  and 1.6 ms (close) in desktop Lua 5.1.

### The bug reviews

**Storyboard review (the main session), two rounds:** the knit first read as broken glass (dark needles, pale gaps): now
the closing diamond hole. Blooms read as white stars: now Violet, 56. The light read as an oval: Alpha 0.14, broader.
Full-bag roots barely eased: the times were spread (Roots {0, 0.4} ... Reveal {0.77, 0.92}). The rot read as camouflage
with a visible tile repeat: now a rising front, turned and tiled at 512. Threads read as rain: now wandering, branching,
continuous. Close roots were straight poles: now tapered, waving, curling over their columns. Sinking cells became a
checkerboard of shrinking translucent boxes: now each column sinks as one joined piece and is swallowed at the soil line
(`Sink.Shrink` narrows a whole column and ships at 1, off: any narrowing opens slits between columns). The soil read as a
black shadow bar: now textured loam with a mounded top, its height at most 0.14 of the body's.

**Independent review** (each finding reproduced):
1. **The hauling roots' flat feet showed bare beside the soil on small bags** (151.2 x 210 at 0.7: fully visible at
   0.17 s; 216 x 300: 0.94): a square end cut at a line, the soil fading in later and ending inside the outer roots. Now
   each root has a foot faded from nothing at its base (by the slots), its base and the root held inside the soil's solid
   part, the soil's solid part widened past the outermost roots.
2. **The soil faded out while the last columns were still going under** (from 1.05 s; cells arriving to 1.42 s). Now
   Check refuses a soil fading before FADE_TIME after the sink's end; shipped `Soil.Time` {0.05, 1.62}.
3. **The rot was a product of two fades** (stepping 0.367 a frame at 1/30 s with Rot.Time {0, 0.3}). Now the lesser.
4. **Test gaps:** the rot band (a fixed-point test at Rot.Time {0, 0.3}, 1/30 and 1/60 s), a hauling root squashed
   against the screen edge (its area held to 0.8 of mid-screen on 216 x 300 at 0.7). Dead code in `reachOf` removed.
   `quad`'s mirrored zero-area clause is kept as Caravan has it with no test: equivalent here, since every gradient is set
   from its own draw's slot report and a zero-area quad draws nothing.

**Review of the fixes** (each reproduced): they held. It found:
1. **On a full bag docked at the screen edge the soil faded out inside the body** (the common backpack case; right side,
   body 1462 to 1920: solid only to 1840, 25% at 1900): its soft end was clamped to the room's edge, there the screen's.
   Now the room records which ends the screen cuts; there the soil has no soft end (solid to the screen edge, which cuts
   nothing visible), and the screen-side root is no longer pulled about 107 units into its column.
2. **The foot's length was untested:** now asserted.
3. **Litter could outlive the soil** (bare at 0.094 at 1.47 s): each piece now ends by FADE_TIME after the sink's end
   (or 2 FADE_TIME after it is born); with Litter, Check requires the soil's fade-out from 2 FADE_TIME after the sink's
   end. Shipped `Sink.Time` {0.42, 1.2}, `Soil.Time` {0.05, 1.64}.
4. **Two neighbouring close roots crossed in an X** at their shared column boundary: now roots in the bag's left half
   stand on their columns' left side, the right half's on the right; a test checks no two cross.

**Last review** (of those four fixes): clean on screen. Screen-cut ends were checked docked at either edge, 100 px from
one, wider than the screen, and with top- or bottom-only cuts. Three runs at once and release-and-restart left no stale
state. Roots were checked at Count 1 to 6, scales 0.5 to 1.5, widths 120 to 1900 and both sides. Litter stepped at most
0.278 a frame at 1/30 s. Two tests were too weak: the foot's length was read from the shape, not from what is drawn,
and the side rule was checked only for crossing. Both now measure the drawn result, and each kills its mutant.

**Left, out of scope:** a close started mid-open cuts the open's parts in one frame (HeraldHooks' `rest()`, the family's
behaviour). The full-bag trellis is 2 x 2 diamonds (the budget). The soil reaches past the body's inner side (about 38
units solid, then its 80-unit soft end, over the feather) to hold the outer roots; on a docked bag's screen side it stops
solid at the screen edge. Cells half-faded above the soil's soft top are translucent with hard edges, by design.

**The tiling origin** (found by the Windshaper review, §57; fixed test-first, the test seen red on the left): Tangle's
body art (the weave's pieces, the sheet's cells) was tiled from the body's top left (its screen left on a mirrored
panel), while BetterBags tiles `Panel.Fill` from the fill's own corner (`panel:FillRect()`: OVERREACH past a docked full
bag's screen edge, moved by a Fill inset), so the bank's art jumped at the hand-overs. `runProto:art` now tiles from the
fill's corner (else the body's: no `FillRect`, or none yet), as Tempest does, so a docked bank's art no longer jumps.
Test: `tools/spec/tangle_spec.lua` "the bank's fill": every shown piece with the body's art, at rest, on a full bag on
both sides, both phases, the fill's corner off the body's on both sides and below its top; ignoring the fill's top,
using the body's left, or keeping the old mirrored sum on the LEFT each fails it (seen red).

### Coverage

- `tools/spec/tangle_spec.lua` (84): Check; roots, vines, the weave (tiling as Panel.Fill on both sides, knitting after
  its vines, exact cover at Reveal), blooms, caps, spores, the light; Reveal, Away, linger, ClearTime; the sheet, rot,
  threads, close roots, the sink (joined columns, swallowing, never piling above the soil line), soil, litter, spores;
  release and pools; mirroring; on screen (full bags, small bags against each screen edge, both sides); odd data; frame
  tests at 1/60 and 1/30 s for every part and Draw's return, fixed-point steps for the soft surfaces; cost and Begin's
  time. Written first and seen failing; about 85 mutants, each killed by its own test.
- `tools/spec/herald_hooks_spec.lua` (127 in all): Tangle through the hooks.
- Storyboards from the real engine and art (`tools/spec/tangle_dump.lua`): full and small, open and close, both sides,
  and a full bag against a screen rect. Previews in `.claude/previews/haranir/`.
- **Not seen in game.**
