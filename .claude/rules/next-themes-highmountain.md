---
paths:
  - "themes/next/Avalanche.lua"
  - "themes/next/Highmountain.lua"
  - "tools/next_highmountain.py"
  - "tools/spec/avalanche_spec.lua"
  - "tools/spec/avalanche_dump.lua"
---

## 47. The Races - Highmountain theme and its engine (`themes/next/Highmountain.lua`, `themes/next/Avalanche.lua`)

Asked (the user): "just like we had other snazzy themes in betterbags for glitch, frozen, papercraft, etc, we need to make
another really, really fancy theme for highmountain tauren. do some research on highmountain architecture (thunder totem,
carved antlers, river and mountain tribes, drogbar stone), and make it really glam like the others, with cool open and
close animations (maybe open is a giant moose antler growing into the window frame, and close is an avalanche rolling
down and burying it?) be super creative here. go nuts."

A new theme, key `RacesHighmountain` ("Races - Highmountain"). Its engine is this addon's own, the twenty-second
`HeraldHooks.lua` drives through `ns.PanelEngines`. TOC order: ... Jackpot, Siphon, Avalanche, Hunt (Races - Mag'har Orc, next-themes-maghar.md §48), Soar (Races - Zandalari Troll, next-themes-zandalari.md §49), Caravan (Races - Vulpera, next-themes-vulpera.md §50), Tangle (Races - Haranir, next-themes-haranir.md §51), Glaze (Aero Glass, next-themes-aeroglass.md §52), Genie (MacOS - Light, next-themes-macoslight.md §53), Expose (MacOS - Dark, next-themes-macosdark.md §54), Gilt (Art Deco, next-themes-artdeco.md §55), Zephyr (Races - High Order Skyborne, next-themes-highorderskyborne.md §56), Tempest (Races - Windshaper Skyborne, next-themes-windshaperskyborne.md §57), then the hooks;
next-themes-human.md §26 has the family's contract. The hooks needed no code change, only their header comment. It was
built after Nightborne (§46) with every lesson of the Troll, Tauren, Goblin and Nightborne bug reviews as a requirement.

It must not look like the Classic `themes/HighmountainTauren.lua` or the Next Races - Tauren theme (§43: Mulgore plains,
kodo, Bree Serif and Ribeye). Its key and texture names (`Highmountain*`) do not collide with either.

### The look (`themes/next/Highmountain.lua`, `tools/next_highmountain.py`, `textures/next/Highmountain/`)

Per the Warcraft wiki (warcraft.wiki.gg: Highmountain, Thunder Totem, Highmountain tauren, Drogbar; read 2026-11-20; the
quotes are in the theme file's header): Highmountain's "jagged peaks" and "icy peaks"; Thunder Totem "resembles a massive
totem", its camps "connected by wooden bridges", the weather "crisp and breezy"; the "Horns of Eche'ro", which the tauren
"inscribe and decorate"; moose mounts; the Skyhorn (eagle, air) and Rivermane (bear, water); "the spirits of earth, river,
and sky"; the drogbar working stone.
- **Not on the pages read:** any palette, the totem's material, the antlers' shape, any carving on Thunder Totem, and any
  avalanche. The palette, the carved cedar, the turquoise inlay, the antler's drawing, the emblem and both animations are
  this theme's own. No game crest or art is copied, no real people's sacred designs or totem-pole figures are copied (the
  totem's eagle and bear are this theme's own simple carving). No hanging banners, cloth or feathers.

**At rest** (the theme file's header has every piece): a body of drogbar slate; a carved cedar post down the inner side
with a river-turquoise inlay flowing in it and a slender antler rod with beads; a cedar lintel under carved snowy peaks
along the top, its beads glowing; a river-stone ledge along the bottom; cedar corner plates with bound antler tips; the
emblem (moose antlers cradling three peaks over a river line, in a carved ring) with a pulsing glow; in the feather a
carved totem (eagle over bear, inlaid eyes glowing), an eagle gliding (`Bob`), far peaks with a glinting waterfall,
snowflakes, pine needles and petals drifting, gusts. A small-bag set as Nightborne has.

**The engine's art,** on a canvas geometry shared by the art and the engine (in the theme's data where it varies):
- `beam.png` 256 x 64, bone running left to right, its bone in `Band` { 0.2, 0.8 } of the height, a repeat every 4 of its
  height (`BEAM_ASPECT`); `tip.png` 64 x 64, its point `TipEnd` 0.9 across; `burr.png`;
- `tine.png` 64 x 128, its root at the bottom middle (the bone fills about 0.84 of the width at the root, hence
  `Tines.Width` 20, not 14: 14 read as thorns);
- `palm.png` 256 x 128 (`PALM_ASPECT` 2), its root on the left middle;
- `runes.png` (ADD, the carvings alone on the beam's band), `glow_line.png`;
- `puff.png`, `puff2.png`, `powder.png`, `rock_1..3.png`, `drift.png` 256 x 128 (crest along its top, seamless across),
  `dust.png`, `flake.png`, `mote.png`, and `body.png` (256, the panel's fill).

**Text:** both fonts are SIL Open Font License, in `fonts/highmountain` with their licenses, Latin locales only.
- **Amarante** (titles).
- **Caudex Bold** (sections, tabs).

### The data (`Panel.Avalanche`)

```
Avalanche = {
  Open = { Reveal, Away, Margin,
    Burr  = { Texture, Color, Size, Time },
    Beam  = { Texture, Tip, Color, Width = { base, end }, Time, Band, TipEnd },
    Tines = { Texture, Color, Count, Length = { , }, Width, Time, Lean },
    Palm  = { Texture, Color, Size, Time },
    Runes = { Texture, Color, Time },
    Fill  = { Texture, Color, Tile, Cell, Time, Tint },
    Dust  = { Texture, Colors, Count, Size = { , }, Life = { , }, Drift } },
  Close = { Hide, Vanish, Margin,
    Rumble = { Time, Tremble, Sift, Texture, Color, Size = { , } },
    Body   = { Texture, Color, Tile, In, Cell, Jitter },
    Front  = { Texture | Textures, Colors, Count, Size = { , }, Time, Billow },
    Rocks  = { Textures, Color, Count, Size = { , }, Bounce, Spin },
    Drift  = { Texture, Color, Height, Time, Settle, Out },
    Powder = { Texture, Colors, Count, Size = { , }, Life = { , }, Rise, Drift },
    Glints = { Texture, Colors, Count, Size = { , }, Life = { , } } },
}
```

The engine file's header describes every part and lists every constant and default.

**`ns.Avalanche:Check(spec, theme)`** works as its siblings' do (unknown keys, wrong kinds, windows from 0 and at least
`MIN_SPAN`, finite numbers, ranges in order, names resolved theme, `Parent`, else Default through `SonataNext:Resolve`).
It also refuses:
- `Reveal` ending after `BUDGET` (0.95); `Reveal`, `Vanish` and every eased growth (burr, tines, palm, drift) shorter
  than `PANEL_FADE`; `Away`, `Body.In` shorter than `FADE_TIME`; `Away` before `Reveal`'s end.
- the beam not from the burr's start; the tines not grown by `Reveal`'s start; the palm and the runes not from the
  beam's end; the fill before the beam's start, not in by `Reveal`'s start, or shorter than `FILL_IN`.
- the tines and dust together over `OPEN_EXTRA` (32).
- `Vanish` ending after `Hide`; `Body.In` not up by `Vanish`'s start.
- the front not from `Vanish`'s end (a knocked cell must never uncover the panel while it still shows) or before the
  rumble's start; the drift before the front's start or full sooner than its end; `Drift.Out` before the drift is full.
- the puffs, rocks, sift, powder and glints together over `CLOSE_EXTRA` (98), whichever of them it has.

### The engine (`ns.Avalanche`, `themes/next/Avalanche.lua`)

**The family's means:** pooled 1 x 1 textures on its own layer (`DIALOG` level 53), moved with `SetVertexOffset`; mirrored
about the body's middle on a panel on the left of the screen (the antler grows from the bottom inner corner); the beam
and the drift tiled along their lengths; one gradient (the beam's chain fading in along its length, `SetGradient` with
`style:CreateColor`), cleared by `SetVertexColor` on a pooled texture; every fade by time, the gentler of two taken,
never their product; every moving thing's speed bounded by `TRAVEL_SPEED` (5000, scaled); nothing cut at the body grown
by `Margin`.

**Opening (Grow):**
- The burr pushes up at the body's bottom inner corner, swelling, a third of the dust puffed out of it.
- The beam grows as a chain of `BEAM_SEGS` (14) quads up the inner side, round a quarter-circle corner (`BEAM_ARC`) and
  along the top, tapering from `Width[1]` to `Width[2]`; its art's u is fixed along the way, so no seam moves as it
  grows. The tip rides its growing end, its length grown by time too (over `run.tipGrow`, at least `PANEL_FADE`). Fast,
  then easing; drawn out (with everything after: the run's delay) where any corner of the tip or the chain's quads would
  pass `TRAVEL_SPEED`, round the arc too (a corner off the way goes faster than the way's point there).
- `Count` tines bud as the tip passes their roots and grow out (longest about the top inner corner: a crown), pointing
  out from the side and up from the top, turned `Lean` toward up the side; cut where they would leave the body grown by
  `Margin`.
- The palm unfolds from its root over the top outer corner (its art shown from the root out by its texture coordinates).
- The runes light river-turquoise in a wave from burr to palm and breathe.
- The body's art fills in as at most `FILL_CELLS` (36) cells, each from the later of when the antler nearest it grew
  there and its distance from the antler, all in by `Reveal`'s start.
- The panel shows under it over `Reveal`; the antler and the fill fade over `Away`.

**Closing (Bury):**
- The body is drawn as a jittered lattice of at most `MAX_CELLS` (64) cells over `In`.
- The rumble: every still cell shudders by one common offset, more and more, so their shared corners stay shared (no
  seams open while the world shows through after `Hide`); snow sifts from the top.
- The front: a wall of `Count` billowing puffs comes down from the top, slow, then gathering speed, its foot in Colors'
  second colour (shadowed churn), drawn out where it would pass `TRAVEL_SPEED`. Each cell is knocked loose only when the
  front's line reaches it, carried down tumbling and tinting to snow, fading evenly before its path ends (under the drift,
  or the body grown by `Margin`).
- Boulders set off ahead of the front, fall, bounce once on the drift's crest and roll out toward the nearer side.
- The drift rises from the body's bottom to `Height` of it, full no sooner than the front ends, settles, then fades over
  `Out`; the puffs spend themselves into the powder blown up off it, ice glinting in it.

**Lifecycle:** a run keeps the spec, art and colours it began with. `ClearTime(phase, panel)` is an upper bound on when
its last part has gone (`LEAST_SCALE` 0.5 without a body). A run lingers to its own clear time.

**Cost:** worst case for any data Check accepts: open 31 + 36 + 32 = 99, close 64 + 1 + 98 = 163.

### The theme's numbers and why

The engine agent's, from storyboards of the real Lua and art (`avalanche_dump.lua`), moved from design.md's first numbers
where Check needed it (the palm from the beam's end, the front from `Vanish`'s end, every eased growth at least
`PANEL_FADE`):
- **Open:** Reveal { 0.76, 0.95 }, Away { 0.95, 1.12 }, Margin 60; Burr Time { 0, 0.16 }; Beam Width { 40, 24 }, Time
  { 0.04, 0.52 }; Tines Count 9, Length { 32, 80 }, Width 20; Palm Size 150, Time { 0.52, 0.7 }; Runes { 0.54, 0.8 };
  Fill { 0.3, 0.74 }. The open stays inside BetterBags' 1 s bank wait.
- **Close:** Hide 0.3, Vanish { 0.12, 0.3 }; Front Count 26, Size { 90, 170 }, Time { 0.3, 0.85 }; Rocks Count 6, Size
  { 26, 46 }; Drift Height 0.3, Time { 0.6, 1.0 }, Settle 0.06, Out { 1.35, 1.6 }; Powder Count 14, Size { 100, 180 },
  Rise 60.
- **Shown at once (458 x 1000):** open about 86 textures, close about 100. `Begin` about 1.2 to 1.8 ms.

**The tiling origin** (found by the Windshaper review, §57; fixed test-first, the test seen red on the left):
Avalanche's body art (the fill's cells as they grow in, the buried body's cells) was tiled from the body's top left (its
screen left on a mirrored panel), while BetterBags tiles `Panel.Fill` from the fill's own corner (`panel:FillRect()`:
OVERREACH past a docked full bag's screen edge, moved by a Fill inset), so the bank's art jumped at the hand-overs.
`runProto:art` now tiles from the fill's corner (else the body's: no `FillRect`, or none yet), as Tempest does, so a
docked bank's art no longer jumps. Test: `tools/spec/avalanche_spec.lua` "the bank's fill": every shown piece with the
body's art, at rest, on a full bag on both sides, both phases, the fill's corner off the body's on both sides and below
its top; ignoring the fill's top, using the body's left, or keeping the old mirrored sum on the LEFT each fails it (seen
red).

### Coverage

**`tools/spec/avalanche_spec.lua`** (70 tests) loads the shipped `Panel.Avalanche` from `Highmountain.lua` (`local
HIGHMOUNTAIN`). It covers Check; every part's place and timing; the beam's path, taper and fixed seams; the tines inside
the Margin; mirroring; the speed bound; per-frame strength and size steps at 1/60 and 1/30 s sampled at every tenth of
each part, `Draw`'s return included; every moving thing inside the body grown by `Margin`; cell knocking only once the
front arrives; the drift's monotone rise; `ClearTime` as a bound; the cost; pools; odd data; `Begin`'s cost.

It was red first: it could not load without the engine. **Mutants:** 26, all killed (5 first survived and each got a
test: cells carried past the Margin, motes not speed-capped, a tine not cut at the Margin, a fade taken as a product,
the beam's fade without its gradient).

**Other specs:** `tools/spec/herald_hooks_spec.lua` adds the Avalanche block, copied from Siphon's, with test data
derived from the shipped block. The local check, panel and pixel theme checks load `RacesHighmountain`.

### Not done, not known

- Not seen in game.
- The beam fades in by time over `FADE_TIME` behind its growing tip, so a pale band trails the tip: smooth, not stepped.
- A body whose antler path is longer than about 1,560 units (about 1,210 tall on a full bag) draws the growth out past
  `Reveal`'s start; one about 1,400 tall draws the front out the same way. Wide bodies are drawn out for the arc's
  corners: 900 x 300 by 0.08 s, 1400 x 600 by 0.38 s. `Reveal` is not shifted (the panel still shows on time, inside
  the bank's wait); the antler and fill finish after it starts to show. Shipped full and small bags are not drawn out.
  Avoiding it would need a different ease or `BEAM_ARC`: a design call, left.
- Boulders roll on at the height they landed while the drift still rises, so they end a little into its face (drawn in
  front of it). Left: it reads as rolling down the drift.

### The bug review

**The first** (opus, probes in the session's scratchpad, no repo edits) found nothing a player sees on a default bag and
five things, each fixed test-first (a test in the spec's "the bug review" block, seen red, then green):
1. Check's close cap ran only when `Glints` was present: without it each part at its maximum passed and a run took up to
   181 textures. The sum now covers whichever parts exist.
2. On the arc the tip's and chain's corners passed `TRAVEL_SPEED` on wide bodies (7,400 on 1400 x 500); only the way's
   point was bounded. The duration now bounds every corner (bisected); the test checks every corner on 12 bodies.
3. Still cells shuddered each with its own phase, opening flickering seams up to 0.87 wide after `Hide`: one common
   offset now.
4. The tip grew from nothing to full in one frame (at low alpha): its length is now also grown by time; the per-frame
   size test includes it.
5. A body whose area underflows to 0 with a tiny `Cell` looped forever in `lattice`: guarded.

**The second**, of those fixes alone, confirmed with probes the shipped numbers keep every tip and chain corner within
`TRAVEL_SPEED` on 15 bodies, both sides, at scales 1, 0.7 and 0.5; the delay and `ClearTime` consistent; the bisection
finite on odd bodies; a knocked cell leaving where it shook; no NaN at the tip's start. It found three things:
1. A beam widening toward its end (`Width[2] > Width[1]`, which Check took) outran the corner bound, which sizes the tip
   from the base: Check now refuses it (test-first: "refuses a beam that widens toward its end").
2. Left, needs odd data: `fit()`'s backstop pulling an outsized tip in (a narrow `Band` with a low `TipEnd` on a
   1400 x 500 body: 6,659 against 5,000) adds corner speed. Not with the shipped numbers on any body probed.
3. Left, cosmetic: while the tip grows by time the chain's end can step back a fraction (`chainAt` is `d - 0.8 L(t)`):
   1.16 units in all on a 216 x 40 body, sub-pixel a frame, none on the shipped full and small bags.

Older, out of scope: a vanishing but non-zero arc snaps the tip's front round in one step with odd data.
