---
paths:
  - "themes/next/Caravan.lua"
  - "themes/next/Vulpera.lua"
  - "tools/next_vulpera.py"
  - "tools/spec/caravan_spec.lua"
  - "tools/spec/caravan_dump.lua"
---

## 50. The Races - Vulpera theme and its engine (`themes/next/Vulpera.lua`, `themes/next/Caravan.lua`)

Asked (the user): "just like we had other snazzy themes in betterbags for glitch, frozen, papercraft, etc, we need to make
another really, really fancy theme for vulpera. do some research on vulpera architecture (vol'dun, caravans, patched
fabric, desert scavenger chic), and make it really glam like the others, with cool open and close animations (maybe open
is a caravan wagon rolling in and the window unfurling like a tent canopy, and close is a sandstorm sweeping it away while
a fox tail flicks out of frame?) be super creative here. go nuts."

A new theme, key `RacesVulpera` ("Races - Vulpera"; the classic theme `themes/Vulpera.lua` is Sonata's, a separate
registry). Its engine is this addon's own, the twenty-fifth `HeraldHooks.lua` drives through `ns.PanelEngines`. TOC
order: ... Avalanche, Hunt, Soar, Caravan, Tangle (Races - Haranir, next-themes-haranir.md §51), Glaze (Aero Glass, next-themes-aeroglass.md §52), Genie (MacOS - Light, next-themes-macoslight.md §53), Expose (MacOS - Dark, next-themes-macosdark.md §54), Gilt (Art Deco, next-themes-artdeco.md §55), Zephyr (Races - High Order Skyborne, next-themes-highorderskyborne.md §56), Tempest (Races - Windshaper Skyborne, next-themes-windshaperskyborne.md §57), then the hooks; `themes/next/Vulpera.lua` after `Zandalari.lua`, in both
TOCs. next-themes-human.md §26 has the family's contract. The hooks needed no code change, only their header comment. It
was built after Zandalari (§49) with every finding of its, Mag'har's and Highmountain's bug reviews as a requirement.

**Kept apart from its neighbours:** Zandalari (§49) is gold ziggurats and jade; Mag'har (§48) bone and hide; Goblin
(§45) brass, neon and a casino. Here: a caravan camp at dusk, patched canvas, sun-bleached wood, brass and lantern light.

### The look (`themes/next/Vulpera.lua`, `tools/next_vulpera.py`, `textures/next/Vulpera/`)

Per the Warcraft wiki (warcraft.wiki.gg: Vulpera, Vulpera (playable), Vol'dun, Vulpera Hideaway; read 2026-11-21; the
quotes are in the theme's header): nomadic fox people of Vol'dun's dunes who "travel across the dunes in caravans and
survive by scavenging and trading", "Home is where the wagon is", alpacas pull the caravans, the look is "based on the
fennec fox", with "long, fluffy tails".
- **Not on the pages read:** tents, sandstorms, patched or stitched cloth, how wagons look, any cloth or wagon colour. The
  wiki notes the vulpera draw on real peoples' themes, so no real people's textile patterns, motifs or sacred symbols are
  copied: the patches, stitching and marks (stripes, dots, small stars), the palette, the emblem (a fennec's head with
  great ears over a wagon wheel, in a brass ring) and both animations are this theme's own. The canopy and the patched
  fabric are the user's asks; the user's standing rule (no hanging banners or cloth) is kept by keeping the canvas always
  stretched taut on poles and cords: nothing hangs, no tassels. No skulls.

**At rest** (39 power-of-two RGBA PNGs, seeded, byte-identical reruns; `next_vulpera.py` makes them in parallel through
`multiprocessing`, about 20 s):
- **Body:** a quiet patchwork of dark dyed canvas (`body.png`, 256, average 0.100, 0.070, 0.110): plum, indigo, a dark
  rust and a dark teal, joined by fine running stitches.
- **Frame:** a sun-bleached wooden tent pole with brass bands and cord wound round it, the canvas hem laced to it through
  brass grommets (`frame.png`, `frame_outer.png`); along the top a wooden ridge pole and a taut band of patched canvas
  laced to it (`top.png`, its grommets glinting, `grommets.png`, Pulse); the wagon's running board along the bottom
  (`base.png`); lashed timber corner joints, each its own.
- **By the title:** the emblem (`crest.png`) and lantern light pulsing behind it (`glow.png`).
- **In the feather:** a crescent moon and a few stars (`moon.png`, set at `Y = 40` so it clears the tabs at ContentTop
  110, BetterBags `default.lua`); a buzzard gliding (`buzzard.png`, Bob); at the foot a small caravan on a dune
  (`caravan.png`), its lantern glowing (`lantern_glow.png`, Pulse). BetterBags' `Panel.Snow`: sand grains and dust specks
  on a dry wind with gusts.
- **Small parts:** tabs of patched canvas with a stitched edge, the chosen one saffron with a brass line; buttons of
  brass, canvas, and rust for danger.
- **The haze's art** (`storm.png`): long soft streaks running with the wind, varying only across it, no isolated clumps
  (alpha 0.25 to 0.64); its first version showed its tile as blotches when scrolled.

**Text:** Berkshire Swash (titles, a painted caravan sign) and Cabin Condensed SemiBold (sections, tabs), SIL Open Font
License, static TTFs from google/fonts, in `fonts/vulpera` with their licenses. A standard-library `cmap` reader found
basic Latin and every accented letter of the eight Latin locales in both; drawn in the Latin locales only.

### The engine (`ns.Caravan`, `themes/next/Caravan.lua`)

Its header comment describes every part; in short:
- **Opening (Pitch):** a vulpera wagon (`wagon.png`, its wheels drawn apart as `wheel.png` and turned exactly as far as it
  rolls: distance over radius) rolls in along the body's bottom from the outer side, two alpacas walking ahead in harness
  (`alpaca.png`, four frames stepping only while it moves), and eases to a stop bouncing on its springs; dust and grains
  kick up; two tent poles spring up at the body's sides, brass caps on top, cords snapping taut from the caps to the roof;
  the rolled canopy (`roll.png`) rises from the roof up the body, widening to its width and moving to the body's middle,
  and below it the body's art (tiled at 256 as `Panel.Fill`, at most 48 cells) unrolls row by row, billowing then pulling
  taut, warm at the roll; the lantern glows while the wagon waits; it rolls on toward the inner side and fades. The panel
  shows under the canopy over Reveal; the rest fades over Away.
- **Closing (Storm):** a wall of blowing sand (`storm.png` tiled and scrolling, soft at its front and at the room's outer
  edge, drawn as a tent of a middle, four edges and eight corner triangles) sweeps across from the outer side; the window
  (the body's art, at most 40 cells, shown over In; the panel fades under it over Vanish and hides at Hide) flutters as the
  front passes, then tears loose from the outer column inward (never before Vanish's end), each cell snatched down-wind
  and up, spinning and foreshortened, receding to `RECEDE` (0.35) of its size and fading from 0.3 to 0.8 of its flight
  (0.7 s); its reach and lift spread by a low-discrepancy sequence so no column or band moves alike; sand streaks and
  grains race along; as the storm clears a fennec tail (`tail.png`, four flick frames) flicks in at the bottom inner corner
  and whisks up and out of frame.
- **On screen:** every part moves in the body grown by Margin clipped to the screen (UIParent's rect, mirrored on the left;
  BetterBags `next/panel.lua` `BodyRect` gives a full panel's body the screen's height), as Soar and Hunt. The convoy (the
  wagon and its team) is measured whole (`extents`: each wheel's box as it turns, the bounce and rock, the alpacas), held to
  `CONVOY` (0.6) of the room's width, and its ground raised by its extents; the wagon stops at the body's middle, or nearer
  the outer side so it can still roll on `LEAVE_ROOM` (0.45) of its width before fading (`P.Xs`).
- **New keys** beyond the design: `Wagon.Ground` (default 0.98). `WHEEL_RIM` (0.47) is a constant; `Billow` over about
  0.13 is capped (`BILLOW_FOLD`) so rows never fold.
- **Begin:** each canopy cell's reveal is solved in closed form: the roll's top, half-width, middle and the lower front
  move linearly in the rise's smoothstep e, and the smoothstep is inverted once (`u = 1/2 - sin(asin(1 - 2e)/3)`). Begin
  takes about 0.5 to 0.7 ms (open) and 1.4 ms (close) in desktop Lua 5.1.
- **The haze's soft band** is as wide as a point needs to light at most `HAZE_STEP` (0.3) a frame at 30 fps at the front's
  fastest speed, capped at `HAZE_ROOM` (0.4) of the room; the trailing band matches.
- **Cost:** most at once at 458 x 1000, open 66, close 74; at most 93 and 114 by construction.

### The bug reviews

**Storyboard review (the main session):** torn cells first piled into a column in the inner margin and lingered; now they
recede and fade over their flight, spread apart (tests: the torn cells' summed strength times size squared never rises
after Strip, no point under more than a quarter of them, no half-cell column or row holding over three fifths). The haze's
front had notches at its top and bottom corners; now filled, soft over the whole height.

**First review** (independent; each finding reproduced):
1. **On a full bag the wheels floated 3.58 units above their hubs** (768, 1080, 2160, both sides): the ground was raised
   for the wagon's picture only, and each wheel was held in the room by its own box. Now the whole convoy's extents raise
   the ground; the wheels sit exactly on their hubs.
2. **A small bag with its inner side against the screen edge** (the backpack on the left, the bank on the right): the
   wagon never rolled on (it faded where it stood), the alpacas stepped in place, and the second was shoved 22 units out of
   harness. Now the stop moves toward the outer side to leave room to roll on, and the alpacas' clock runs only on a way
   that exists. Tests: small bags against each screen edge, both sides, scales 1 and 0.7.
3. **The haze's trailing outer edge was a hard cut** at the room's edge (alpha 0.5): now soft, fading before it.
4. **Test gaps:** the lamp's size on a small bag, Billow at 0.5, dust as the last part to go each got a test; a dead cap on
   the motes' speed was removed.

**Review of the fixes:** all held; it found the Begin-time test flaky (the open's Begin had grown to 2.2 to 2.85 ms
against 3 ms, three bisections per cell): now the closed form above. And a screen point under the haze's front lit 0.44 in
one frame at 30 fps (the front 67 units a frame over a 120-unit band): now the band is sized by `HAZE_STEP`, tested at 41
fixed screen points read from the client's triangles. Two older haze tests now sample from 0.33 s, where the two soft bands
no longer meet.

**Last review** (of those two fixes): clean. The closed form matched a 60-step bisection on 13,160 cells (UI heights 768
to 2160, bodies 120 to 700, scales 0.5 to 1.5, both sides, screen edges, full bags) within 2.3e-5 s, no cell early or
shrinking. The haze from 0 to 0.36 s, which the two older tests no longer sample, stepped at most 0.144 a frame at 1/60 s
and 0.280 at 1/30 s at any point, 0 at every room edge, never stronger where the bands overlap, no notch. With the wider
bands the haze is at full strength across about a quarter of the room at its peak, the rest gradient.

**Left, out of scope:** a close started mid-open while the panel is still unseen cuts the open's parts in one frame
(HeraldHooks' `rest()`, the family's behaviour, not Caravan's). At Margin 0 (not shipped) the convoy shrinks to about 41%
of its size on the smallest bag.

**The tiling origin** (found by the Windshaper review, §57; fixed test-first, the test seen red on the left): Caravan's
body art (the canopy's cells, the sheet's) was tiled from the body's top left (its screen left on a mirrored panel),
while BetterBags tiles `Panel.Fill` from the fill's own corner (`panel:FillRect()`: OVERREACH past a docked full bag's
screen edge, moved by a Fill inset), so the bank's art jumped at the hand-overs. `runProto:art` now tiles from the
fill's corner (else the body's: no `FillRect`, or none yet), as Tempest does, so a docked bank's art no longer jumps.
Test: `tools/spec/caravan_spec.lua` "the bank's fill": every shown piece with the body's art, at rest, on a full bag on
both sides, both phases, the fill's corner off the body's on both sides and below its top; ignoring the fill's top,
using the body's left, or keeping the old mirrored sum on the LEFT each fails it (seen red).

### Coverage

- `tools/spec/caravan_spec.lua` (82): Check; the wagon (entering, speed, stop, bounce, wheels turned by distance, facing,
  leaving, wheels on their hubs), the team (harness, frames only while moving), poles and cords, the canopy (tiling, roll,
  billow, all in by Reveal's start), dust and lamp; Reveal, Away, linger, ClearTime; the haze (front, tent edges, steps at
  fixed points), the sheet (tearing order and time, flutter, tumble, recede, spread), streaks, grains, the tail; release and
  pools; mirroring; on screen (full bags 768 to 2160, small bags against each screen edge, both sides); odd data; frame
  tests at 1/60 and 1/30 s for every part and Draw's return; cost and Begin's time. Written first and seen failing; about
  50 mutants, each killed by its own test.
- `tools/spec/herald_hooks_spec.lua` (123 in all): Caravan through the hooks.
- Storyboards from the real engine and art (`tools/spec/caravan_dump.lua`): full and small, open and close, both sides,
  and a full bag against a screen rect.
- **Not seen in game.**
