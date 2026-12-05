---
paths:
  - "themes/next/Wardrum.lua"
  - "themes/next/Orc.lua"
  - "tools/next_orc.py"
  - "tools/spec/wardrum_spec.lua"
  - "tools/spec/wardrum_dump.lua"
---

## 41. The Races - Orc theme and its engine (`themes/next/Orc.lua`, `themes/next/Wardrum.lua`)

Asked (the user): "we need to make another really, really fancy theme for orcs. do some research on orc architecture
(orgrimmar, spiked iron, hide and timber, war banners), and make it really glam like the others, with cool open and close
animations (maybe open is a war drum beat shaking the window into place with spikes slamming out, and close is a giant
axe cleaving it in half?) be super creative here. go nuts."

A new theme, key `RacesOrc` ("Races - Orc"; the classic theme `themes/Orc.lua` is Sonata's, a separate registry). Its
engine is this addon's own, the sixteenth `HeraldHooks.lua` drives through `ns.PanelEngines`. TOC order: Herald, Forge,
Bloom, Gizmo, Prism, Howl, Rift, Beacon, Magma, Tide, Scrap, Brush, Hatch, Chisel, Sunfire, Wardrum, Grave (Races - Undead, next-themes-undead.md §42), Stampede (Races - Tauren, next-themes-tauren.md §43), Hex (Races - Troll, next-themes-troll.md §44), Jackpot (Races - Goblin, next-themes-goblin.md §45), Siphon (Races - Nightborne, next-themes-nightborne.md §46), Avalanche (Races - Highmountain, next-themes-highmountain.md §47), Hunt (Races - Mag'har Orc, next-themes-maghar.md §48), Soar (Races - Zandalari Troll, next-themes-zandalari.md §49), Caravan (Races - Vulpera, next-themes-vulpera.md §50), Tangle (Races - Haranir, next-themes-haranir.md §51), Glaze (Aero Glass, next-themes-aeroglass.md §52), Genie (MacOS - Light, next-themes-macoslight.md §53), Expose (MacOS - Dark, next-themes-macosdark.md §54), Gilt (Art Deco, next-themes-artdeco.md §55), Zephyr (Races - High Order Skyborne, next-themes-highorderskyborne.md §56), Tempest (Races - Windshaper Skyborne, next-themes-windshaperskyborne.md §57), then the hooks;
next-themes-human.md §26 has the family's contract. The hooks needed no code change, only their header comment.

### The look (`themes/next/Orc.lua`, `tools/next_orc.py`, `textures/next/Orc/`)

Per the Warcraft wiki (warcraft.wiki.gg: Orgrimmar, Orc, Orc (playable); read 2026-11-15): Orgrimmar's "Spiked metal
towers line the city's streets", rebuilt in "new iron and stone buildings", "guarded by stout walls, massive gates, and
tall towers", "the red-and-black banners of the Horde wave from every post"; orcs carry war drums into battle (from a
summary of the long Orc page, not read verbatim), wield "axes and hammers", prize "blood and honor above all things".
- **Not on the pages read:** hide and timber, tusks and bone (the brief's); the Horde symbol (its page was missing).
  The emblem (a war drum's laced hide head with a red three-claw clan mark and crossed axes) is this theme's own, no copy
  of the Horde crest. No hanging banners or cloth (a standing preference): the banners' red and black are in the tabs.
- **Kept apart from its neighbours:** Dark Iron is iron and magma (next-themes-darkiron.md); here the iron is black and
  cold, the warmth is a brazier's, the body tanned hide. Its open is the only one beaten in by drums, its close the only
  one cut in two.

**At rest:**
- **Body:** dark tanned hide, two faint stitched seams (`body.png`, 256, average 0.17, 0.11, 0.08), dark so text reads.
- **Inner side:** a charred timber post bound in black iron bands, short iron spikes jutting toward the feather
  (`frame.png`, 32 x 256; the post from 10.5 to 26.5 across, drawn at Blood Elf's Width 24, X -12).
- **Top and bottom:** a black iron band of rivets and upward spikes on a timber beam (`top.png`); a lashed timber log
  (`base.png`).
- **Corners:** solid black-iron caps (opaque from 11 to 53 of 64), a rivet boss, a spike out of the corner; a small bag
  has one on every corner, a full bag one where the post meets the log (Blood Elf's lesson: see-through corner pieces
  left the bands and posts crossing at the joints).
- **By the title:** the emblem, an ember light breathing behind it.
- **In the feather:** a war drum on stands with its mallet near the top, thumping (`Bob` 2 every 0.8 s), crossed axes on
  an iron boss, an iron brazier at the foot, its fire drawn over it in the same rect and flickering (`Flicker`), an
  ember glow pulsing behind it; ash and embers drifting down the feather and faintly behind the items (BetterBags'
  `Panel.Snow`; it cannot rise).
- **Small parts:** embers and flame for sparkles; blood-red tabs notched like a banner's tail on the left, the chosen
  one iron-rimmed with an ember line; buttons of red and iron.

**Text:** Metal Mania (Open Window; titles) and Alegreya Sans SC Bold (Juan Pablo del Peral, Huerta Tipografica;
sections, tabs), SIL Open Font License, from google/fonts, in `fonts/orc` with their licenses. Both have basic Latin and
every accented letter of the eight Latin locales (checked with a standard-library `cmap` reader); Metal Mania has no
Cyrillic, so both are drawn in the Latin locales only. Rye and Germania One were tried for titles and dropped (Rye lacks
Ÿ, Germania One the ellipsis).

### The data (`Panel.Wardrum`)

```
Wardrum = {
  Open = { Reveal, Away, Margin, Beats = { times }, Strengths = { 0 to 1, one a beat }, Snap,
    Body   = { Texture, Color, Alpha, BlendMode, Tile, Scale, Shake, Decay, Rate },
    Beams  = { Texture, Color, Alpha, BlendMode, Width, Tile, Order = { INNER, OUTER, TOP, BOTTOM beats }, Throw },
    Spikes = { Texture, Color, Alpha, BlendMode, Spacing, Length, Width, Beat, Overshoot, Stagger },
    Shock  = { Texture, Color, Alpha, BlendMode, Size, Time },
    Dust   = { Texture, Colors, Alpha, BlendMode, Count, Size = { , }, Life, Rise, Drift } },
  Close = { Hide, Vanish, Margin,
    Split  = { Texture, Color, Alpha, BlendMode, Tile, In, Rows, Jag, Fall, Gap, Drop, Tilt },
    Axe    = { Texture, Color, Alpha, BlendMode, Size, Swing = { from, strike }, Cut, Through, Arc,
               Trail = { Texture, Color, Alpha, Width, Lag, Segments } },
    Gash   = { Texture, Color, Alpha, BlendMode, Width },
    Sparks = { Texture, Colors, Alpha, BlendMode, Count, Size = { , }, Life, Speed = { , }, Gravity },
    Chips  = { as Sparks, Spin },
    Shake  = { Amount, Decay, Rate } },
}
```

Defaults where the data gives none (the file's header lists them): sparks Size 4 to 8, Life 0.5, Speed 80 to 220,
Gravity 500; chips Size 8 to 16, Life 0.6, Speed 60 to 160, Gravity 600, Spin 360; the trail a quarter of the axe wide.

**`ns.Wardrum:Check(spec)`** works as the siblings' does (unknown keys, non-tables, kinds, what a run needs; every window
from 0; MIN_SPAN 0.03; finite numbers). It also refuses:
- **The open:** `Reveal` ending after `BUDGET` (0.95) or starting before the last beat; `Strengths` not one for each beat;
  a beat not snapped by `Reveal`'s start; `Spikes.Beat` or a `Beams.Order` beat that is not a beat; `Spikes.Length` with
  `Overshoot` past `Margin`; a spike not settled by `Away`'s start; `Away` from before `Reveal`'s end; `Shock.Time` or
  `Dust.Life` ending after `Away`'s end.
- **The close:** `Vanish` ending after `Hide` or after the axe's strike; `Split.In` not up by `Vanish`'s start; `Fall`
  starting before the strike; `Split.Tilt` outside 0 to 45.

### The engine (`ns.Wardrum`, `themes/next/Wardrum.lua`)

The family's means (pooled 1 x 1 textures on its own layer, `DIALOG` level 41, moved with `SetVertexOffset`, both
triangles wound together, Chisel's fold-safe `quad`, mirrored about the body's middle on a panel on the left of the
screen). **Unlike its siblings, its parts may go each phase's `Margin` past the body on every side** (the body's overshoot
and shake, the beams' throw, the spikes, the axe, the falling halves), each held to it however the data asks; small
travelling parts (dust, sparks, chips) are held in the body itself (`held`). The specs check every corner inside the body
grown by `Margin`. Its header describes every part exactly; in short:

**Opening** (`Unfold`): on each beat the hide (the body's own art as one quad) snaps (outBack over `Snap`) a step toward
full size from `Scale`, then shakes and dies away; the four timber beams are slammed in from `Throw` outside on their
beats; on `Spikes.Beat` iron spikes shoot out of every edge, the middle of each edge first, overshoot and settle, and draw
back in over `Away`; each beat throws a shockwave ring out from the middle and puffs of dust along the bottom. The panel
shows under it over `Reveal`, from the last beat.

**Closing** (`Raise`): the body's art as `Rows` rows of two pieces either side of a jagged cut. The axe turns about its
pivot (the haft's end, `Size` above the top middle) from `Arc` toward the outer side to upright, its edge striking the
top middle at `Swing[2]`, then is driven down the cut over `Cut`. A row the edge passes parts a little; over `Fall` the
halves move apart `Gap`, sink `Drop` and turn outward `Tilt` (cut at `Begin` to what `Margin` leaves), fading. A glowing
gash follows the edge down the cut; sparks fly from the strike, splinters from the edge; everything shakes from the strike.
- **The axe is cut, not held in.** With a `Margin` below `Size` its pivot is outside, so only the length up its own axis
  from the edge that stays inside the body grown by `Margin` is drawn, its art cut to match. Its size is capped so its
  swing is never cut down a side (cut there while nearly upright, its middle jumped). It comes in by how far its edge's
  higher corner has come inside, over `AXE_IN` (20) units or `AXE_IN_SHARE` (0.25) of its size, the longer. Fading it by
  how much of it showed (the first version) let a sliver come in at full strength, and an axe swung past level (an `Arc`
  over 90) grow its shown length without bound: it popped on at 0.15 in a step on the odd-numbers test once `Margin` was
  280. Its edge moves at its pivot's distance times its turn, so this fade is as quick at every size.

### The theme's numbers and why

- **Open:** beats at 0.06, 0.24, 0.42 and 0.6 at strengths 0.55 to 1, each snapped over 0.08; the hide from 0.82 of its
  size, shaking 7 dying over 0.16 at 22 swings a second; beams 20 wide thrown 40, the sides on the first beat, top and
  bottom on the second; spikes 40 apart, 30 long and 16 wide, overshooting 8, on the last beat, staggered 0.08; shock
  rings 520 across over 0.3 in a bright ember (`Shock`); dust 10 a beat, 30 to 60 across, living 0.35; `Margin` 40;
  `Reveal` 0.7 to 0.86, `Away` 0.86 to 0.95. Gone by 0.95.
- **Close:** the axe 300 across swinging 70 degrees from 0.08, striking at 0.36, driven down the whole bag over 0.3, its
  trail 60 wide; the bag fading from 0.28 to the strike (its items show until the swing is nearly home), hidden at 0.38;
  16 rows, the cut wandering up to 12; the halves falling apart from 0.46 to 1.1, 80 apart, 90 down, turning 10 degrees;
  the gash 14 wide; 30 sparks 12 to 24 across, 22 splinters 14 to 26 across; a shake of 8. `Margin` 280, so the axe swings
  in from above the bag: a full bag stands at the screen's top, so there only its strike and drive show.
- **From the storyboards:** at `Close.Margin` 40 (the first numbers) the axe showed only as it struck and the halves
  barely parted (Gap 30, Drop 40, no room to tilt): a crack, not a cleave. The bag also faded 0.16 before the strike,
  leaving a blank hide. Spikes 22 long and dust 18 to 34 across were too small to notice; the shock ring's first colour
  read dim on the hide.
- **Cost:** at most 89 textures shown at once in an open and 87 in a close (counted in the storyboard dump, a 460 x 900
  bag and a 420 x 500 one). Not measured in game.

### Coverage

- `tools/spec/wardrum_spec.lua` (70): loading; `Check` (every rule, the shipped theme); the key tables; the layer; each
  part exactly (beats, snaps and scale steps, the shake dying, beams on their beats, spikes along each edge evenly,
  outward, staggered, overshooting, drawing back; shocks; dust; the axe's swing striking the top middle at `Swing[2]`,
  its drive, its trail, its cut and its fade in by its edge; the jagged cut shared by both pieces of a row; the cut
  opening only above the axe; the halves parting, sinking, tilting, held in and fading; the gash; sparks; chips; the
  shake); the panel's alpha over `Reveal` and `Vanish`; inside the body grown by `Margin` and smooth (no middle moving
  over 3 units and no strength over 0.06 in 0.0005 s, nothing over a unit across showing or hiding above 0.06) both
  sides; the mirror image; the shipped numbers on 210 x 151.2 at 0.7 and 458 x 1000, both sides, both phases, every
  0.0005 s (largest steps 2.57 units and 0.021 of strength, the full bag's close; the halves tilt the full 10 degrees); five odd sets `Check` takes, smooth
  too; lingering, release, pools, `Init`, a failing lingering run.
- `tools/spec/herald_hooks_spec.lua` (4 new): the test war drum checks clean; on BetterBags' real backpack, beaten into
  place where it rests and saying it has shown at its `Reveal`'s end; cleaved where it stands, hidden at `Hide`, lingering
  and given back as it opens again; mirrored on the bank; the engines in TOC order, with `OnError` on all sixteen.
- Storyboards from the real engine (`tools/spec/wardrum_dump.lua`).

### The bug review

An independent review of `Wardrum.lua`, its data and specs: the shipped numbers on 151.2 x 210 at 0.7 (and turned), 458 x
900 and 458 x 1000 sampled every 0.0005 s on both sides, any suspect step bisected 16 times (no pop, nothing outside the
body grown by `Margin`, no quad wound wrong, the mirror exact; the largest real step the axe trail's tail swivelling as
the swing turns into the cut, continuous), odd numbers `Check` takes, and 44 mutations (31 caught, 6 equivalent: guards
`Check` already makes redundant). No bug a player can hit at the shipped numbers but the first. Fixed test-first:

1. **A third of the sparks were never seen**: thrown up from the top middle, held in, they sat at the top faded (10 of
   30). They fly out and down now (level to 65 degrees below), born just under the top by half their size and the fade
   band (born straddling it, a spark was born faded). A test sees every spark.
2. **`Gash.Width` had no cap** (data `Check` took): 900 wide was drawn far past `Margin`. It is at most twice the room the
   cut leaves to a side, less the shake.
3. **Test gaps, each shown by a surviving mutation:** rows the axe never reached parting only 0.8 of `Gap`, the trail at
   the panel's strength instead of the axe's (it would show along `Margin`'s top before the axe), the halves' sideways
   hold-in. Each has a test. Others are clamps only odd data reaches, left untested (the review lists them).

The fixes are local to drawing and add no state, so a second review of them alone was skipped.
**Left as it is:** `Spacing`, `Rows`, `Count` and `Segments` have no upper bound in `Check`; a huge one makes that many
textures (as the siblings').

### The tiling origin

Found by the Windshaper review (§57), fixed test-first (the test seen red): the beaten hide (`Body`) and the split's pieces tiled the body's art from the body's top left, while BetterBags tiles `Panel.Fill` from the fill's own corner (`panel:FillRect()`, BetterBags next/panel.lua; OVERREACH past a docked full bag's screen edge on the LEFT, and moved by `FillInsets`), so on the bank the art jumped as the run handed over to the panel or took over from it. `runProto:art` now tiles from the fill's corner on the screen (never mirrored), else the body's (a panel without `FillRect`, or one returning nil), as Tempest does (§57). The test (`wardrum_spec.lua`, "tiles the body and the split's pieces from where the panel's own fill starts ...") checks every body-art piece's texture coordinates at its corners against a fill corner moved off the body's on both sides and above its top, both sides, both phases; a run ignoring the fill's top, or tiling from the body's left, fails it (each mutant seen red). No other piece uses `art`.

### Not done, not known

- **Not seen in game:** the look, the fonts at the UI scales the pixel rules cover, the cost of a run, the hide's art
  phase at the hand-off (the run tiles from the fill's own corner since the fix above, at 256, the panel's fill at its file's size).
- **A full bag's axe swing** happens above the screen's top; only the strike and the drive show there.
- **Per-frame garbage tables** (as the siblings').
