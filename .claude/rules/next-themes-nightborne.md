---
paths:
  - "themes/next/Siphon.lua"
  - "themes/next/Nightborne.lua"
  - "tools/next_nightborne.py"
  - "tools/spec/siphon_spec.lua"
  - "tools/spec/siphon_dump.lua"
---

## 46. The Races - Nightborne theme and its engine (`themes/next/Nightborne.lua`, `themes/next/Siphon.lua`)

Asked (the user): "just like we had other snazzy themes in betterbags for glitch, frozen, papercraft, etc, we need to make
another really, really fancy theme for nightborne. do some research on nightborne architecture (suramar city, shal'dorei
arcane elegance, purple and gold, leylines), and make it really glam like the others, with cool open and close animations
(maybe open is arcane leylines tracing the window's outline in glowing purple, and close is it being siphoned away into an
arcwine goblet?) be super creative here. go nuts."

A new theme, key `RacesNightborne` ("Races - Nightborne"). Its engine is this addon's own, the twenty-first
`HeraldHooks.lua` drives through `ns.PanelEngines`. TOC order: Herald, Forge, Bloom, Gizmo, Prism, Howl, Rift, Beacon,
Magma, Tide, Scrap, Brush, Hatch, Chisel, Sunfire, Wardrum, Grave, Stampede, Hex, Jackpot, Siphon, Avalanche (Races - Highmountain, next-themes-highmountain.md §47), Hunt (Races - Mag'har Orc, next-themes-maghar.md §48), Soar (Races - Zandalari Troll, next-themes-zandalari.md §49), Caravan (Races - Vulpera, next-themes-vulpera.md §50), Tangle (Races - Haranir, next-themes-haranir.md §51), Glaze (Aero Glass, next-themes-aeroglass.md §52), Genie (MacOS - Light, next-themes-macoslight.md §53), Expose (MacOS - Dark, next-themes-macosdark.md §54), Gilt (Art Deco, next-themes-artdeco.md §55), Zephyr (Races - High Order Skyborne, next-themes-highorderskyborne.md §56), Tempest (Races - Windshaper Skyborne, next-themes-windshaperskyborne.md §57), then the hooks;
next-themes-human.md §26 has the family's contract. The hooks needed no code change, only their header comment. It was
built after Goblin (§45) with every lesson of the Troll, Tauren and Goblin bug reviews as a requirement (listed below).

### The look (`themes/next/Nightborne.lua`, `tools/next_nightborne.py`, `textures/next/Nightborne/`)

Per the Warcraft wiki (warcraft.wiki.gg: Nightborne, Suramar City, Nightwell, Arcwine, Ley line, Nightborne (playable);
read 2026-11-19; the quotes are in the theme file's header): Suramar City is "strategically positioned on top of a series
of ley lines"; of the Nightwell, "The convergence of ley lines is what feeds its great power."; arcwine "faintly glows";
ley lines "tend to crystallize in the form of glowing purple mana crystals"; "The modern Nightborne crest features the
dusk lily".
- **Not on the pages read:** any palette beyond the purple crystals, building materials, a colour for the Nightwell, and
  any goblet or glass (the arcwine page names bottles, casks, phials and flasks). The gold, the midnight indigo, the
  filigree, the goblet, the emblem and both animations are this theme's own. The emblem is a crescent cradling a lily bud
  of this theme's own drawing, not the game's crest. No hanging banners or cloth.

**At rest:**
- **Body:** midnight-indigo stone with a very faint ogee lattice of filigree and a few faint ley veins (`body.png`, 256).
- **Frame:**
  - down the inner side, a slender gilded rail with a violet crystal channel; its ley line breathes as its own ADD piece
    (`ley_side.png`, and `ley_side_outer.png` for a small bag's outer side: a tiled span takes no `TexCoords`);
  - along the top, an openwork gold arcade of pointed arches under crescents, its gems glowing;
  - along the bottom, a scrolled gold rail;
  - at the corners, gold-framed jewels.
- **By the title:** the emblem, a violet glow pulsing behind it.
- **In the feather:**
  - a Suramar lamppost with its orb glowing;
  - a cluster of mana crystals bobbing (`Bob` 4, `Period` 5) and glowing;
  - a faintly glowing bottle of arcwine;
  - arcane motes and lily petals drifting down (NextSnow only falls), with gusts now and then.
- **Small parts:** tabs of indigo stone, the chosen one violet enamel framed in gold. Buttons of old gold, plain indigo,
  and crimson for danger.

**The engine's art,** on a canvas geometry shared by the art and the engine (shares of each canvas, in the theme's data):
- the goblet, 128 x 256: `Mouth` { 0.16, 0.08, 0.84 }, `Bowl` { 0.10, 0.46 }, `Foot` 0.96;
- its wine (drawn in its own colours, under the glass, spanning y 31 to 117 of the canvas), meniscus and glow;
- the tracer trail (256 x 32, its head on the right) and head;
- the flare, the sigil, the stream (32 x 128, tiled down) and the motes.

**Text:** both fonts are SIL Open Font License, in `fonts/nightborne` with their licenses, and are drawn in the Latin
locales only.
- **Italiana** (titles) lacks œ, so it is not drawn in French.
- **Forum** (sections, tabs).

### The data (`Panel.Siphon`)

```
Siphon = {
  Open = { Reveal, Away, Margin,
    Spark  = { Texture, Color, Alpha, BlendMode, Size, Time },
    Lines  = { Texture, Head, Color, Alpha, BlendMode, Width, Trail, Time, Glow, HeadSize },
    Flare  = { Texture, Sigil, Color, SigilColor, Alpha, BlendMode, Size, Time },
    Veins  = { Texture, Color, Alpha, BlendMode, Count, Width, Time },
    Fill   = { Texture, Color, Alpha, BlendMode, Tile, Cell, Time, Tint },
    Motes  = { Texture, Colors, Alpha, BlendMode, Count, Size = { , }, Life = { , }, Drift } },
  Close = { Hide, Vanish, Margin,
    Body   = { Texture, Color, Alpha, BlendMode, Tile, In, Cell, Jitter },
    Goblet = { Texture, Glow, Color, GlowColor, Alpha, BlendMode, Size, MaxShare, Mouth, Bowl, Foot, In, Out },
    Siphon = { Time, Turns, Stretch, Tint, Wisp },
    Stream = { Texture, Color, Alpha, BlendMode, Width, Time },
    Wine   = { Texture, Meniscus, Color, MeniscusColor, Alpha, BlendMode, Full },
    Glow   = { Time, Shimmer, Gleam, GleamColor, Alpha },
    Motes  = { Texture, Colors, Alpha, BlendMode, Count, Size = { , }, Life = { , }, Rise } },
}
```

The engine file's header describes every part and lists every constant and default.

**`ns.Siphon:Check(spec, theme)`** works as its siblings' do: it refuses unknown keys, wrong kinds, windows that do not
start from 0, windows shorter than `MIN_SPAN`, numbers that are not finite, ranges out of order, and shares outside their
canvas. It also refuses:
- a colour or texture name the theme cannot resolve. Names are looked up as the runtime does: the theme, then its
  `Parent`, else Default, through `SonataNext:Resolve`.
- `Reveal` ending after `BUDGET`.
- `Reveal` or `Vanish` shorter than `PANEL_FADE`.
- `Away` or `Body.In` shorter than `FADE_TIME`.
- the lines not starting from the spark's start.
- the flare or the veins not starting from the lines' end.
- the fill starting before the lines start, not in by `Reveal`'s start, or shorter than `FILL_IN`.
- `Away` starting before `Reveal`'s end.
- `Vanish` ending after `Hide`.
- `Body.In` not done by `Vanish`'s start.
- the goblet not in by the siphon's start.
- the siphon starting before `Vanish`'s end.
- the stream starting before the siphon.
- the glow starting before the siphon's end.
- the goblet's `Out` starting before the glow's end, or before the siphon's end with or without a glow.
- the stream ending after the goblet's `Out` starts.
- `3 x Veins.Count + Motes.Count` over `OPEN_EXTRA` (46): the open's texture cap.
- a `Bowl` not below its `Mouth`.
- `Wine.Full` outside the bowl.
- mote lives under two `FADE_TIME`s.

The engine agent found that design.md's first numbers failed this Check: the siphon started inside `Vanish`, and the
veins started before the lines ended. The shipped numbers below pass it.

### The engine (`ns.Siphon`, `themes/next/Siphon.lua`)

**The family's means:**
- pooled 1 x 1 textures on its own layer (`DIALOG` level 51), moved with `SetVertexOffset`;
- mirrored about the body's middle on a panel on the left of the screen;
- the stream loaded `REPEAT` down its length;
- every fade by time;
- every moving thing's speed bounded by `TRAVEL_SPEED`;
- nothing cut at the body grown by `Margin`.

**Opening:**
- A spark kindles at the body's bottom middle.
- Two tracers run round the outline in opposite directions and meet at the top middle. Their heads ease from half speed,
  and the run is drawn out where it would pass `TRAVEL_SPEED`.
- A flare and the gold sigil bloom where the tracers meet.
- `Count` ley veins sweep down across the body from there.
- The body's own art fills in, cell by cell: each cell starts when the nearest traced line has reached it, plus its
  distance from the lines. There are at most `FILL_CELLS` (36) cells; with `OPEN_PARTS` (17) and Check's cap of 46 on `3 x Veins.Count + Motes.Count` (`OPEN_EXTRA`), the open takes at most 99 textures for any data Check accepts.
- Motes are shed from the heads and burst from the flare.
- The outline settles to `Glow` and breathes, then fades last.
- The panel shows under all of it over `Reveal`.

**Closing:**
- The body is drawn as a jittered lattice of at most `MAX_CELLS` (56) cells. Each flying cell takes two textures (it and its wisp), so with `CLOSE_PARTS` (6) and `MAX_MOTES` (40) the close takes at most 158 textures, under 164.
- The goblet rises in at the bottom middle.
- The cells leave in turn along a whirlpool's arm: their order sweeps `SWEEP` (1.5) turns round the mouth from the top, from the farthest in to the nearest (strictly farthest first read as a shrinking dome, not a swirl). Each spirals round the goblet's axis into its mouth, on a
  funnel seen a little from above: shrinking, turning, stretching along its way and tinting to `Tint`. Each fades evenly
  over the `FADE_TIME` before it reaches the mouth.
- Each flying cell carries a wisp (`Wisp`, ADD) so that dark cells show against the bag. Without it they could not be
  seen.
- A glowing stream pours into the mouth.
- The wine rises with each arrival and never goes back down. It sloshes after each arrival, the slosh coming in over `FADE_TIME` and dying over `SLOSH_TIME`; its meniscus is as wide as the bowl.
- Once full, the goblet glows and shimmers, and a gleam runs along its rim.
- Motes rise.
- Over `Out` the goblet shrinks about its foot and fades.

**Lifecycle:**
- A run keeps the spec, art and colours it began with.
- `ClearTime(phase, panel)` is an upper bound on when its last part has gone (`LEAST_SCALE` 0.5 without a body).
- A run lingers to its own clear time.

### The theme's numbers and why

The engine agent's, from storyboards of the real Lua (`siphon_dump.lua`):

**Open:**
- Reveal { 0.76, 0.95 }, Away { 0.95, 1.1 };
- Lines { 0.03, 0.42 }, Width 24, Glow 0.9 (12 and 0.7 left the outline faint on a full bag);
- Flare { 0.42, 0.62 };
- Veins { 0.42, 0.64 };
- Fill { 0.3, 0.74 }.

The open stays inside BetterBags' 1 s bank wait.

**Close:**
- Hide 0.3, Vanish { 0.12, 0.3 };
- Siphon { 0.3, 1.2 }, Turns 2;
- Stream { 0.32, 1.25 };
- Glow { 1.2, 1.45 };
- Goblet Out { 1.45, 1.65 }.

**Cost (458 x 1000):**
- at most 77 textures shown at once for the open and 129 for the close;
- `Begin` about 1.1 ms for each phase (averaged over 20, on the spec mock).

### Coverage

**`tools/spec/siphon_spec.lua`** (70 tests). It loads the shipped `Panel.Siphon` from `Nightborne.lua` (`local
NIGHTBORNE`). It covers:
- Check;
- every part's place and timing;
- mirroring;
- the speed bound;
- per-frame strength steps at 1/60 and 1/30 s, sampled at every tenth of each part, `Draw`'s return included;
- every moving thing inside the body grown by `Margin`;
- cell counts;
- `ClearTime` as a bound;
- the cost caps by construction and counted on bodies at the caps (900 x 800 at 0.75 among them);
- the whirlpool order;
- the wine level before the first arrival and never jumping;
- pools;
- `Begin`'s cost.

It was red first: the spec failed to load without the engine, and a bare skeleton passed 3 tests, failed 2 and errored
on 60.

**Mutants:** 26, one per requirement. 25 were caught. The survivor makes the glow a product of two fades instead of the
gentler one; no test can tell them apart, because the glow's rise and the goblet's `Out` never overlap.

**Other specs:**
- `tools/spec/herald_hooks_spec.lua` adds the Siphon block, copied from Goblin's, with test data derived from the shipped
  block.
- The local check, panel and pixel theme checks load `RacesNightborne` clean.

### The bug review

Two opus reviews, each confirming its findings with probe specs (in the session's scratchpad), neither editing the repo.

**The first** found nothing a player sees with the shipped numbers, and four things, each fixed test-first:
1. The close could take 180 textures (72 cells and their wisps, the goblet's parts, 30 motes), showing 164 at once on a
   675 x 600 body: `MAX_CELLS` 72 to 56, a test of the cap by construction and on bodies at it.
2. Data Check accepted could take the open to 129 textures: `FILL_CELLS` 48 to 36, and Check caps veins and motes
   together (`OPEN_EXTRA`).
3. Check accepted a goblet gone while cells still flew into its mouth (no `Glow`, an early `Out`) and a stream outliving
   the goblet: `Out` now follows the siphon's end either way, and the stream ends by `Out`.
4. The wine sloshed before each arrival (`f > -1`): now only after.

The engine agent also replaced the farthest-first departure with the whirlpool order and retuned the numbers above, so
the close reads as a swirl and the outline reads on a full bag.

**The second**, of those fixes alone, confirmed the caps (99 open and 158 close at Check's maxima over 121 body sizes at
two scales), the new order (every cell arrives, fades evenly, stays inside the Margin, the same order mirrored, a strict
total order with no NaN on bodies of nothing), the speed bound with Turns 2 (4416 of 5000) and the per-frame steps with
the wider lines (0.139 at 60 fps, 0.278 at 30). It found one bug, fixed test-first: fix 4 made the slosh jump from level
to full at an arrival (2.8 units on a full bag). Each arrival's slosh now comes in over `FADE_TIME`; the wine test fails on
any step over that rate.

### The tiling origin

Found by the Windshaper review (§57), fixed test-first (the test seen red): the fill's cells and the body's cells (`lattice`) tiled the body's art from the body's top left, while BetterBags tiles `Panel.Fill` from the fill's own corner (`panel:FillRect()`, BetterBags next/panel.lua; OVERREACH past a docked full bag's screen edge on the LEFT, and moved by `FillInsets`), so on the bank the art jumped as the run handed over to the panel or took over from it. `runProto:art` now tiles from the fill's corner on the screen (never mirrored), else the body's (a panel without `FillRect`, or one returning nil), as Tempest does (§57). The test (`siphon_spec.lua`, "tiles the fill's cells and the body's cells from where the panel's own fill starts ...") checks every body-art piece's texture coordinates at its corners against a fill corner moved off the body's on both sides and above its top, both sides, both phases; a run ignoring the fill's top, or tiling from the body's left, fails it (each mutant seen red). No other piece uses `art`.

### Not done, not known

- Not seen in game.
- The traced line's corner pieces grow out of nothing as a head turns a corner: up to about 2,900 square units drawn in
  one 30 fps frame on 1400 x 458 and 300 x 900 bodies. A line growing by a frame of its head's travel, not a fade; the
  frame test exempts the traced line, vein and wine quads for this.
- The first review's out-of-scope note: a bag closed or reopened while the open's outline and fill still fade loses them
  at once (HeraldHooks' `releaseAll`, the whole family).
- A body taller than about 1,030 units draws the tracing out past `Reveal`'s start. The fill finishes after the panel
  starts to show; no shipped bag is that tall at Bag Scale 1.
- `ClearTime` can overshoot the real clear by up to 1.5 s on very large bodies. It is an upper bound, which only
  lengthens the linger.
