---
paths:
  - "themes/next/Hatch.lua"
  - "themes/next/Dracthyr.lua"
  - "tools/next_dracthyr.py"
  - "tools/spec/hatch_spec.lua"
  - "tools/spec/hatch_dump.lua"
---

## 38. The Races - Dracthyr theme and its engine (`themes/next/Dracthyr.lua`, `themes/next/Hatch.lua`)

Asked (the user): "just like we had other snazzy themes in betterbags for glitch, frozen, papercraft, etc, we need to
make another really, really fancy theme for dracthyr. do some research on dracthyr architecture (forbidden reach, dragon
isles, titan-touched dragonflight motifs, scales), and make it really glam like the others, with cool open and close
animations (maybe open is the window hatching out of a cracking dragon egg, and close is a blast of evoker flame that
chars it to embers that scatter like scales?) be super creative here. go nuts."

A new theme, key `RacesDracthyr` ("Races - Dracthyr"). Its engine is this addon's own, the thirteenth `HeraldHooks.lua`
drives through `ns.PanelEngines`. TOC order: Herald, Forge, Bloom, Gizmo, Prism, Howl, Rift, Beacon, Magma, Tide, Scrap,
Brush, Hatch, Chisel (Races - Earthen, next-themes-earthen.md §39), Sunfire (Races - Blood Elf, next-themes-bloodelf.md §40), Wardrum (Races - Orc, next-themes-orc.md §41), Grave (Races - Undead, next-themes-undead.md §42), Stampede (Races - Tauren, next-themes-tauren.md §43), Hex (Races - Troll, next-themes-troll.md §44), Jackpot (Races - Goblin, next-themes-goblin.md §45), Siphon (Races - Nightborne, next-themes-nightborne.md §46), Avalanche (Races - Highmountain, next-themes-highmountain.md §47), Hunt (Races - Mag'har Orc, next-themes-maghar.md §48), Soar (Races - Zandalari Troll, next-themes-zandalari.md §49), Caravan (Races - Vulpera, next-themes-vulpera.md §50), Tangle (Races - Haranir, next-themes-haranir.md §51), Glaze (Aero Glass, next-themes-aeroglass.md §52), Genie (MacOS - Light, next-themes-macoslight.md §53), Expose (MacOS - Dark, next-themes-macosdark.md §54), Gilt (Art Deco, next-themes-artdeco.md §55), Zephyr (Races - High Order Skyborne, next-themes-highorderskyborne.md §56), Tempest (Races - Windshaper Skyborne, next-themes-windshaperskyborne.md §57), then the hooks; next-themes-human.md §26 has the family's contract. The hooks needed no code change, only
their header comment.

### The look (`themes/next/Dracthyr.lua`, `tools/next_dracthyr.py`, `textures/next/Dracthyr/`)

Per the Warcraft wiki (warcraft.wiki.gg: Dracthyr, Dracthyr (playable), Forbidden Reach, Dragon Isles, Valdrakken, Evoker,
Dragonflight): the dracthyr were made by Neltharion of the black flight and wield the magic of all five flights; they wear
signets on their horns, inscribed with their names; their wings glow in a flight's colour as they cast. Valdrakken's
draconic architecture is "defined by gilded edges and sharp points", set among titan facilities. The five flights are
known by their colours (black, blue, bronze, green, red). An evoker's Pyre is a prismatic swirl of all the flights'
colours that turns red. The Forbidden Reach is a caldera of ruins half buried by magma, its dracthyr asleep in creches.
- **Not in the wiki's text:** what the eggs, the crest, the glyphs or the Obsidian Citadel look like; no palette.
- **This theme's own:** the emblem (a dragon's eye in a gold claw setting, no copy of the dracthyr crest), the egg, the
  nest, the scale patterns, the palette (violet-black, titan gold, the flights' jewels).
- **Kept apart from its neighbours:** Dark Iron is black iron and lava (next-themes-darkiron.md); this is violet-black scales,
  gold and jewel colours, no lava. Its close is a flame front, like Pandaren's wind front (next-themes-pandaren.md), but
  the cells char and flake where they are, their embers flaring, the flame swirling through the flights' colours to red
  (Pyre), and the scales they shed rise as well as drift.

**At rest:**
- **Body:** dark violet-black dragon scales in offset rows (`body.png`, 256, averaging about 0.07, 0.05, 0.09), a faint
  iridescent sheen on their rims, lit from the top left.
- **Inner side:** a dorsal ridge of bronze spines with gold tips (`spine.png`), 24 wide over the edge.
- **Top and bottom:** a gilded titan band of sharp points set with amethysts (`crown.png`); a bronze band set with the five
  flights' gems in order (`trim.png`).
- **By the title:** the dragon's eye (`crest_lid.png`, the closed lid; `crest_eye.png` over it, the open eye) blinking now
  and then (BetterBags' `Motion.Blink`: `Every` 4 to 9 s, shut 0.14 s, a quarter of blinks twice; keys read in
  BetterBags' `next/ornaments.lua`, `ornaments.BLINK`), an amethyst light breathing behind it.
- **In the feather:** a horn wearing a gold signet curling from the top corner; a dragon egg in an obsidian and gold nest
  at the foot, light flickering through its cracks (`Flicker`) and an amethyst glow round it; ash and embers drifting down
  the feather and faintly behind the items, a gust now and then (BetterBags' `Panel.Snow`; added light, as embers glow).
  NextSnow only wraps a flake that falls past the bottom (`next/snow.lua`), so nothing there rises.
- **Small bag:** the ridge down both sides and gold corner fittings, each drawn for its own corner.
- **Small parts:** gold glints and the flights' colours for sparkles, a glint for the title's spark; scaled tabs, the
  chosen one gold-rimmed with amethyst light; buttons of amethyst, scales and ember red.

**Text:** two SIL Open Font License faces from google/fonts, saved in `fonts/dracthyr` with their licenses:
- New Rocker (Pablo Impallari, Brenda Gallo, Rodrigo Fuenzalida; `ofl/newrocker`), sharp and spined, for large text: the
  title, the empty text, dialog, confirm and settings titles, the brand.
- Spectral SC SemiBold (Production Type; `ofl/spectralsc`), small capitals that read at 11 px, for sections, tabs, top
  tabs, settings sections and nav groups.
- Both static (no `fvar`; Grenze, first chosen, is only variable on google/fonts and was dropped), with all of basic Latin
  and every accented letter of the eight Latin locales (each 127 of Latin Extended-A's 128); New Rocker has no Cyrillic,
  so both are drawn in the Latin locales only (read with a standard-library `cmap` reader; samples at 11 to 24 px looked
  at before use).

### The data (`Panel.Hatch`)

```
Hatch = {
  Open = { Reveal, Away,
    Egg    = { Texture, Color, Alpha, BlendMode, Size, Appear, Rock = { degrees, swings a second }, Burst },
    Cracks = { Texture, Color, Alpha, BlendMode, Frames, Time, Glow, GlowColor },
    Shell  = { Across, Down, Speed = { least, most }, Spin, Gravity, Life, Reach },
    Flash  = { Texture, Color, Alpha, BlendMode, Size, Time },
    Emerge = { Texture, Color, Alpha, BlendMode, Tile, Grow },
    Sparks = { Texture, Colors, Alpha, BlendMode, Count, Size, Born, Life, Speed, Lift, Reach } },
  Close = { Hide, Vanish,
    Cells  = { Texture, Color, Alpha, BlendMode, Tile, Across, Down, In, Sweep, Stagger, Burn, Turn, Char, Embers,
               EmberColor, EmberTile },
    Flame  = { Texture, Colors, Alpha, BlendMode, Width, Tile, Scroll },
    Scales = { Texture, Colors, Alpha, BlendMode, Each, Size, Life, Drift, Lift, Sway = { how far, per second }, Spin,
               Reach },
    Sparks = { as the open's } },
}
```

Keys: `ns.Hatch.KEYS`, `OPEN_KEYS`, `EGG_KEYS`, `CRACKS_KEYS`, `SHELL_KEYS`, `FLASH_KEYS`, `EMERGE_KEYS`, `SPARKS_KEYS`,
`CLOSE_KEYS`, `CELLS_KEYS`, `FLAME_KEYS`, `SCALES_KEYS`.

**`ns.Hatch:Check(spec)`** works as the siblings' does: unknown keys, non-tables, kinds and what a run needs. It also
refuses:
- **Every window** (`{ from, to }`) must start from 0 (an `Appear` from -0.1 drew the egg at half strength on the first
  frame).
- **The open:** `Reveal` ending after `BUDGET` (0.95); `Rock` past `MAX_ROCK` (10 degrees: rocked 60, the egg was pressed
  against the body's sides and drawn with holes); `Flash.Time` starting before the egg's `Appear` ends; `Cracks`, `Shell`, `Flash`, `Emerge` or `Sparks` without `Egg`, and
  `Egg` without `Shell` (the egg is drawn as the pieces it breaks into); `Away` missing while any part would linger, or
  starting before `Reveal`'s end; `Appear` ending after `Burst`; `Burst` after `Reveal`'s start; `Cracks.Time` ending
  after `Burst`; `Grow` starting before `Burst` or ending after `Reveal`'s start (the panel is handed the body's art
  whole); the open's `Sparks.Born` starting before `Burst`.
- **The close:** `Vanish` ending after `Hide`; `Flame`, `Scales` or `Sparks` without `Cells`; `Cells.In` ending after
  `Vanish`'s start; `Sweep` starting before `In`'s end or before `Vanish`'s end (the panel gone from under the cells); the
  close's `Sparks.Born` outside `Sweep` (they rise from the front).
- **Checked only by the spec:** the `Colors` lists, `GlowColor`, `Char` and `EmberColor` are resolved against every
  shipped theme's palette by `tools/spec/hatch_spec.lua`.

### The engine (`ns.Hatch`, `themes/next/Hatch.lua`)

The family's means: pooled 1 x 1 textures on its own layer (`DIALOG`, level 35, over every panel, no mouse), each moved
with `SetVertexOffset`, both triangles' winding decided together (`first + second < 0`), mirrored about the body's middle
on a panel on the left of the screen. Art that tiles the body takes its `u` straight from `art`, never reordered, from the panel's own fill's corner (see The tiling origin).

**Held in, by every side but the inner one** (`held`): a part that moves is kept inside the body against its outer side,
top and bottom, fading as its leading edge nears them over half its larger half extent (at least `FADE`, 12 units: the
first storyboard check found a small spark fading over a unit or two, losing 0.066 of its strength in 0.0005 s); past the
inner side it fades by its leading edge over its `Reach` (`reachOf`, as the siblings').

**Opening** (`Unfold`, the panel's alpha `smoothstep` over `Reveal`):
- **The egg:** `Size` across (at most `HOLD`, 0.7, of the body each way), in the body's middle, drawn from the start as
  `Shell.Across x Down` pieces of its own art tiling it exactly (so nothing is swapped when it breaks). It grows from 0.6
  of its size and fades in over `Appear`; it rocks about its bottom middle by `Rock[1] sin(pi u) sin(2 pi Rock[2] t)`
  (`u` from `Appear`'s end to `Burst`: still at both ends); each crack stage kicks it `KICK` (4%) larger and back over
  `KICK_TIME` (0.1 s, a half sine), the largest kick under way and never their sum (forty stages over 0.1 s summed to
  an egg wider than the body). Its pose stops at `Burst`: the pieces fly from where it was then.
- **The cracks:** `Frames` stages side by side in `Cracks.Texture`, each only the new cracks, each fading in over its share
  of `Time` and staying, drawn added over every piece where it lies and flying with it, fading over the first half of
  the shell's `Life`. **The light** (`Glow`, `GlowColor`): a halo `GLOW` (1.5) of the egg across (at most the body),
  behind the egg (in front of it, it tinted the whole shell copper in the first storyboard), as bright as the stages are
  in, beating `BEAT` (3) times a second between 0.85 and 1 of that (an egg-sized light, no strobe over the body), out
  from 0.04 s before `Burst` to 0.16 s after.
- **The burst:** each piece flies out from the egg's middle through its own at `Speed`, turning at `Spin` (one way or the
  other), falling under `Gravity`, fading over the last six tenths of `Life`. `Flash`: one soft swell, `sin(pi u)` over
  `Time`, from the egg's size to `Size` of it (at most the body), from its middle. `Sparks`: born over `Born` near the
  egg's middle, any way at `Speed`, rising by `Lift` (units a second a second), `sin(pi age / Life)`.
- **The emerging bag:** the body's own art from the egg's square to the whole body over `Grow` (smoothstep), laid where it
  lies on the body, fading in as it grows (whole by `EMERGE_IN`, 0.7, of `Grow`: the first storyboard showed a hard-edged
  square), fading over `Away`. Because it is the body's art at `Reveal`'s start, the panel showing under it hands over
  without a swap.

**Closing** (`Raise` while the panel fades over `Vanish` and hides at `Hide`, then alone on the driver):
- **Cells:** `Across x Down` of the body's art at their places, shown over `In`. The flame front crosses from the outer
  side (`front(t)`: from the right, unmirrored, to the left over `Sweep`); a cell starts at `Sweep[1] + span(Sweep) * (1 -
  its middle's share of the way from the inner side)` plus up to `Stagger`. Over `Burn` (`f` from 0 to 1) its colour goes
  to `Char` by `CHAR` (0.3); its embers (`Embers`, tiled every `EmberTile`, added in `EmberColor`) flare
  `smoothstep(0.05, 0.3, f) (1 - smoothstep(0.45, 0.9, f))`, fading with their cell as `(1 - g)^2`; from `FLAKE` (0.3) it shrinks to `1 - SHRINK`, turns `Turn`
  degrees and fades as `(1 - g)^3` (the second storyboard showed dim squares lingering at `(1 - g)^2` from 0.4), held in by its turned extent and never larger than the body.
- **The flame:** a band `Width` wide at the front, the body's height, cut where the body cuts it (its art cut with it),
  its art flowing up `Scroll` tiles a second (`Tile` units a tile), its colour along `Colors` by how far the front has
  come (the last at the end: Pyre turning red), in and out over the first and last tenths of the sweep. It flickers by
  its art scrolling, never by its alpha.
- **Scales:** `Each` from each cell, born in it between `SHED` (0.4 and 0.8) of its `Burn`. A scale drifts `Drift` a second
  toward the inner side, rises at `Lift`, sways (`Sway`), turns at `Spin` and flutters (its width `0.35 + 0.65 |cos|`),
  fading in over the first tenth of `Life` and out over its last half, held in at the top (fading there) and leaving only
  by the inner side.
- **Sparks:** born at the front where it is as each is born, anywhere down the body, up and toward the inner side
  (100 to 150 degrees), rising by `Lift`.
- Every close part at the panel's strength as it began.

### The theme's numbers and why

- **Open:** the egg 190 across (held to 0.7 of a small bag), grown in over 0 to 0.1, rocking 7 degrees 3 times a second, 4
  crack stages from 0.12 to 0.42, bursting at 0.46 into 4 x 5 pieces flying at 120 to 320, gone by 1.01; the flash from
  0.42 to 0.74, 2.4 times the egg; 18 sparks; the bag's scales grow out from 0.46 to 0.66; `Reveal` 0.66 to 0.84, `Away`
  0.84 to 0.94. All gone by 1.02.
- **Close:** 5 x 7 cells, the flame 130 wide from 0.3 (once the bag has faded) to 0.72, blue, green, bronze, amethyst,
  then red; `Stagger` 0.08, `Burn` 0.28, `Turn` 40; two scales a cell in the five flights' colours, 22 to 32, living
  0.9, `Drift` 300, `Lift` 70, `Reach` 160; 16 sparks. Gone by 1.92.
- **From the storyboards:** the first open tinted the egg copper (the light over it, now behind it) and grew the bag's art
  as a hard-edged square (now faint while small, under the flash); the shell broke into 3 x 4 blocks (now 4 x 5). The
  first close drew the flame 56 wide, a thin rope (now 130, and broader art), an even orange fishnet of embers (sparser,
  broken art), cells lingering as dim squares (a shorter `Burn`), and scales too small and pale, added
  over a light background (now larger, fewer and blended). The second still showed the flaking cells as dim
  squares (now flaking from 0.3 and fading as `(1 - g)^3`, and smaller cells, 5 x 7, burning over 0.28 and turning 40) and the flame as a flat neon tube (art with a hot core and
  darker tongues).
- **Cost, full size:** an open takes 1 + 20 x 5 + 1 + 1 + 18 = 121 textures; a close 35 x 2 + 1 + 70 + 16 = 157. Not
  measured in game.

### Coverage

- `tools/spec/hatch_spec.lua`: loading; `Check` (every rule above, the shipped theme with its palette names); the theme's
  say; the key tables; the layer; the hatch (the reveal; the egg in the body's middle as pieces tiling it with its art,
  held to 0.7 of a small body, grown and faded in, rocked about its bottom middle still at both ends and kicked at each
  stage; the cracks a stage at a time over every piece; the light behind the egg beating and going out; the burst out
  from the middle, turning, falling, fading; the flash; the bag's art growing in place, faint while small, fading over
  `Away`; the sparks; inside the body or its inner side's reach and smooth (no middle moving over 6 units and no strength
  over 0.06 in 0.0005 s, nothing over a unit across showing or hiding at more than 0.06) both sides at two scales; the
  mirror image and the drawn left's `u`); the flame (the fade, the cells tiling the body over `In`, burning from the outer
  side, charring, the embers, flaking and gone; the flame at the front, cut at the body, its colour along the sweep, its
  art flowing up; scales born in their cell as it flakes, rising and drifting; sparks from the front; the panel's
  strength on every part (cells, embers, flame, scales, sparks) by comparing a run at half strength; inside the body or
  its reach and smooth both sides at two scales; the mirror image); `held` fading and holding in by the outer side, top
  and bottom; the kick bounded however many stages overlap; the cracks fading as the pieces fly; the shipped numbers on
  a 216 x 300 bag at 0.7 and a full 458 x 900 one, both sides, both phases, smooth to 3 units; six odd sets `Check`
  takes; runs.
- **Mutants:** the bug review's mutations of the engine first survived on the edge fade, the panel's strength on the
  scales, sparks and embers, and the cracks' fade after the burst; with its tests, those and six more (the kick summed,
  the embers' fade, windows from below 0, `MAX_ROCK`, the flash before the egg) are each caught.
- `tools/spec/herald_hooks_spec.lua` (4 new): the test hatch checks clean; on BetterBags' real backpack, hatched where it
  rests and saying it has shown at its `Reveal`'s end; charred where it stands, hidden at `Hide`, lingering and given back
  as it opens again; mirrored on the bank; the engines in TOC order, with `OnError` on all thirteen.
- Storyboards from the real engine (`tools/spec/hatch_dump.lua`).

### The bug review

An independent review of `Hatch.lua`, its data and its specs, with the shipped numbers on 216 x 300 at 0.7 and 458 x 1000
sampled every 0.0005 s, both sides (nothing outside the body or its reach, the largest step 0.55 units and 0.018 of
strength, nothing showing or hiding above 0.015), odd numbers `Check` takes, and mutations of the engine. No bug a
player can hit at the shipped numbers. Fixed test-first:

1. **The egg's pose was unbounded for data `Check` took:** overlapping crack kicks summed (40 stages over 0.1 s made the
   egg 180 wide in a 151 body) and `Rock` had no limit (60 degrees, the same). The largest kick now, never the sum;
   `Check` caps `Rock` at `MAX_ROCK`.
2. **Windows could start before 0** (the egg at half strength on the first frame), and a flash could come before the egg
   appeared. `Check` refuses both.
3. **Test gaps, each shown by a surviving mutation:** the edge fade in `held`; the panel's strength on the scales, sparks
   and embers; the cracks' fade after the burst; the shipped numbers only on a small bag. Each now has a test, and the
   smoothness check of the shipped numbers allows 3 units a step, not 6.
4. **Side note:** the embers faded as `(1 - g)` while their cell faded as `(1 - g)^3`, outshining a cell nearly gone; now
   `(1 - g)^2`.

The fixes are local to `Check` and drawing and add no state, so a second review of them alone was skipped.

### The tiling origin

The body's art on the emerging body and the cells now tiles from the panel's own fill's corner (`panel:FillRect()`, read once in `Begin`
before any piece's art is laid; it reaches OVERREACH past a docked full bag's screen edge, and a `Panel.Fill` inset moves
it), else the body's top left, as Tempest (next-themes-windshaperskyborne.md §57) does, so on a docked bank the art no
longer jumps where the emerging body hands over to the panel or the cells take over from it (`runProto:art`, measured on the screen). Only tiled art moves: with no tile, `art` keeps
the body's share. The engine's other tiled parts (the cells' embers) tile from the same corner, so they stay on the art they lie
over; none hands over to a rest ornament. A panel without `FillRect`, or with it returning nil, keeps the body's corner.
Covered by `tools/spec/hatch_spec.lua` ("on the bank tiles the emerging body and the cells from where the panel's own fill starts"): both sides,
both phases, the fill's corner off the body's on both sides and above its top, and with no `FillRect` or a nil one; seen
red on the left first, and mutants ignoring the fill's top, using the body's left, or getting only the left wrong each
fail.

### Not done, not known

- **Not seen in game:** the look, the fonts at the UI scales the pixel rules cover, the cost of a run, the body's art
  at the hand-off (the bag's art now tiles from the fill's corner, tested; at 256, the panel's fill at its file's size,
  unseen).
- **Per-frame garbage tables** (as the siblings').
