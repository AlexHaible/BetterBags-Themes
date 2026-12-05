---
paths:
  - "themes/next/Jackpot.lua"
  - "themes/next/Goblin.lua"
  - "tools/next_goblin.py"
  - "tools/spec/jackpot_spec.lua"
  - "tools/spec/jackpot_dump.lua"
---

## 45. The Races - Goblin theme and its engine (`themes/next/Goblin.lua`, `themes/next/Jackpot.lua`)

Asked (the user): "make another really, really fancy theme for goblins. do some research on goblin architecture (kezan,
bilgewater, gadgetzan, scrap metal, neon signs, gold everywhere), and make it really glam like the others, with cool open
and close animations (maybe open is a slot machine spinning and hitting jackpot with coins flying, and close is it getting
blown up by a rocket and raining gold coins?) be super creative here. go nuts."

A new theme, key `RacesGoblin` ("Races - Goblin"; the classic theme `themes/Goblin.lua` is Sonata's, a separate registry).
Its engine is this addon's own, the twentieth `HeraldHooks.lua` drives through `ns.PanelEngines`. TOC order: Herald,
Forge, Bloom, Gizmo, Prism, Howl, Rift, Beacon, Magma, Tide, Scrap, Brush, Hatch, Chisel, Sunfire, Wardrum, Grave,
Stampede, Hex, Jackpot, Siphon (Races - Nightborne, next-themes-nightborne.md §46), Avalanche (Races - Highmountain, next-themes-highmountain.md §47), Hunt (Races - Mag'har Orc, next-themes-maghar.md §48), Soar (Races - Zandalari Troll, next-themes-zandalari.md §49), Caravan (Races - Vulpera, next-themes-vulpera.md §50), Tangle (Races - Haranir, next-themes-haranir.md §51), Glaze (Aero Glass, next-themes-aeroglass.md §52), Genie (MacOS - Light, next-themes-macoslight.md §53), Expose (MacOS - Dark, next-themes-macosdark.md §54), Gilt (Art Deco, next-themes-artdeco.md §55), Zephyr (Races - High Order Skyborne, next-themes-highorderskyborne.md §56), Tempest (Races - Windshaper Skyborne, next-themes-windshaperskyborne.md §57), then the hooks; next-themes-human.md §26 has the family's contract. The hooks needed no code
change, only their header comment. It was built after Troll (§44) with every finding of the Troll and Tauren bug reviews
as a requirement.

### The look (`themes/next/Goblin.lua`, `tools/next_goblin.py`, `textures/next/Goblin/`)

Per the Warcraft wiki (warcraft.wiki.gg: Goblin, Kezan, Bilgewater Cartel, Gadgetzan, Undermine, Jastor Gallywix,
Gallagio, Liberation of Undermine; read 2026-11-18, each quote checked against the page text by a second fetch): goblins
are "small green humanoids from the Isle of Kezan", "Their love of money, explosives, and technology makes them a very
dangerous race"; Kezan's goblins "view every inch of land as an opportunity waiting to be converted into gold and silver";
the Bilgewater Cartel: "In the Undermine, their color scheme is red.", "building things, and blowing them up"; Gadgetzan:
"a blanket of black fumes hanging over the city"; Undermine: "its air is stale and oily"; Gallywix is the "Chrome King";
the Gallagio: "The bottom floor is a casino, featuring slot machines and card games."; and "The One-Armed Bandit is the
premiere slot machine in Gallywix's casino." (Liberation of Undermine).
- **Not on the pages read:** any palette but Bilgewater's red, the word "neon", signage or lettering, materials but paved
  road and lava tubes, any emblem. Each page was read only to about its first 40,000 characters (the Goblin page's
  Culture and Technology sections were not read). The palette (blackened scrap iron, polished gold and brass, chrome,
  Bilgewater red, hot-pink neon, hazard yellow), the riveted plate, the neon, the marquee bulbs, the emblem, the slot
  machine and the rocket are this theme's own; no game crest or art is copied. No hanging banners or cloth: the neon sign
  is held out from the girder on a pipe.

**At rest:**
- **Body:** blackened scrap-iron plates riveted at their corners only, a faint oily sheen (`body.png`, 256), dark enough for
  cream text and quiet behind items.
- **Frame:** down the inner side a riveted girder with a polished brass pipe and a thin neon tube in its channel
  (`frame.png`, `frame_outer.png`), the tube's glow its own ADD piece buzzing (`neon_side.png`, `neon_side_outer.png`:
  `Check` refuses `TexCoords` on a tiled span, so the outer side has its own file); along the top a casino marquee rail of
  gold-trimmed iron and red enamel set with bulbs (`top.png`), their glow in two layers (`bulbs.png`, `bulbs_b.png`) pulsing
  opposite ways with one period: a chase. (`Delay` is a `Play` offset in seconds, BetterBags next/ornaments.lua; its
  effect against a bounce is unclear, so the two layers pulse `{0.12, 0.95}` and `{0.95, 0.12}` instead.) Along the bottom
  an iron rail with hazard stripes (`base.png`); solid riveted brackets with gold caps at the corners.
- **By the title:** the emblem, a polished gold coin with a milled rim and a ring of rivets on red enamel, struck with a
  crossed wrench and rocket, a gold glow pulsing behind it.
- **In the feather:** a neon rocket sign on a pipe arm, flickering; a teetering stack of gold coins glinting; a dynamite
  crate at the foot, its fuse sparking; gold glints and welding sparks drifting down (BetterBags' `Panel.Snow` only falls,
  next/snow.lua, so they cannot rise as the design first asked), gusts now and then.
- **Small parts:** tabs of riveted iron, the chosen one red lacquer in a gold frame with a neon line (a gold plate made
  cream text unreadable); buttons of brass, plain iron, Bilgewater red for danger.
- **The engine's art,** on a shared canvas geometry the art and the engine were both built from (shares of each canvas,
  in the theme's data): the cabinet (`slot.png`, three reel windows as holes, the tray, the lever's pivot), its two bulb
  layers, the lever (`lever.png`), the reel strip and its blurred twin (`reel.png`, `reel_blur.png`, 64 x 512, eight
  symbols, the gold coin first), the coin's four flip poses (`coin.png`), the rocket facing left (`rocket.png`) and its
  flame, the flash, the shock ring, smoke (an irregular puff: the first was a symmetric rosette) and sparks.

**Text:** Limelight (Sorkin Type; titles) and Bai Jamjuree SemiBold (Cadson Demak; sections, tabs), SIL Open Font License,
from google/fonts, in `fonts/goblin` with their licenses. Both cover basic Latin and every accented letter of the eight
Latin locales (the standard-library `cmap` reader), so both are drawn in the Latin locales only.

### The data (`Panel.Jackpot`)

```
Jackpot = {
  Open = { Reveal, Away, Margin,
    Cabinet = { Texture, Bulbs, BulbsB, Color, BulbColor, Size, MaxShare, Window, Tray, In, Out },
    Lever   = { Texture, Color, Pivot, Hub, Tall, Time, Swing },
    Reels   = { Texture, Blur, Color, Gap, Symbols, Jackpot, Time, Stops, Speed, Bounce },
    Jackpot = { Time, Flash, Color, Alpha, Shake, Hop, Glint, GlintColor, Glints, GlintSize },
    Coins   = { Texture, Frames, Color, Count, Size = { , }, Life, Speed = { , }, Gravity, Spin },
    Payout  = { Texture, Color, Tile, Time, Overshoot } },
  Close = { Hide, Vanish, Margin,
    Body   = { Texture, Color, Tile, In, Cell, Jitter },
    Rocket = { Texture, Flame, Color, FlameColor, Size, MaxShare, Nose, Tail, Time, Wobble },
    Blast  = { Flash, Ring, Color, RingColor, Time, Size, Shake },
    Debris = { Fly = { , }, Spin, Gravity, Life },
    Rain   = { Texture, Frames, Color, Glint, GlintColor, Count, Size = { , }, Time, Gravity, Bounce, Settle },
    Smoke  = { Texture, Colors, Alpha, Count, Size = { , }, Life, Rise, Drift, Growth } },
}
```

The number of reels is `#Stops` (at most 5). The file's header lists every default and constant. **`ns.Jackpot:Check(spec,
theme)`** works as the siblings' (unknown keys, kinds, every window from 0, `MIN_SPAN` 0.03, finite numbers, ranges in
order, shares within their canvas). It also refuses: a colour or texture name the theme cannot resolve (looked up as the
runtime does: the theme, then its `Parent`, else Default, through `SonataNext:Resolve`; BetterBags sonata/resolve.lua and
sonata/next.lua); `Reveal` ending after `BUDGET`; `Reveal` or `Vanish` shorter than `PANEL_FADE` (0.15); `Away` or
`Body.In` shorter than `FADE_TIME` (0.12); stops out of order, closer than 0.1, or outside `Reels.Time` (the first at least the brake's
length after its start); the first stop before the lever's end; a `Jackpot` symbol outside `Symbols`; the jackpot shorter than `FADE_TIME` or before the last stop;
the payout before the jackpot or not at rest by `Reveal`'s start; `Vanish` ending after `Hide`; `Body.In` not up by
`Vanish`'s start; the blast not starting at the rocket's end, or starting before `Vanish`'s end; the rain before the blast; `Coins`, `Debris` or `Smoke`
lives under 0.24 s (two `FADE_TIME`s; a one-number life counted at 0.8 of itself).

### The engine (`ns.Jackpot`, `themes/next/Jackpot.lua`)

The family's means (pooled 1 x 1 textures on its own layer, `DIALOG` level 49, moved with `SetVertexOffset`, mirrored
about the body's middle on a panel on the left of the screen; the reel strip loaded with `REPEAT` down it, so its wrap is
no seam). Every fade is by time (at least `FADE_TIME`; where two fades meet the gentler is taken); everything travelling is
bounded in its whole speed by `TRAVEL_SPEED` (5000 units a second, scaled); nothing is cut at the body grown by `Margin`:
a coin's, a piece's or a raindrop's path ends where it would leave it, and it fades evenly by time before then (the Troll
frog's rule). The panel's own alpha (`Draw`'s return, which HeraldHooks gives the panel: its tabs and feather have nothing
else over them) comes and goes by smoothstep over `Reveal` and `Vanish`, each at least `PANEL_FADE`.

**Opening** (`Unfold`): the cabinet drops in over the body's middle, stretched as it falls, lands with a squash and a
bounce, its bulbs lighting and chasing (a crossfade of the two layers, never a blink); the reels are already spinning,
blurred; the lever is yanked down and springs back with a wobble; the reels brake and stop one by one, each overshooting
the gold coin and settling back with a clunk that jolts the cabinet. JACKPOT: a gold glow bursts in the windows, the bulbs
chase fast, the cabinet shakes and hops twice for joy, glints twinkle (never stronger than the coin or cabinet they lie
on), and a fountain of coins bursts up out of the tray, flipping through their poses (never turned in their plane: that
would turn the light), arcing and falling under gravity on into the linger. The bag's own art (tiled at 256, as the
panel's fill) grows out of the tray to the body's rect, overshooting and settling, its height lagging; the cabinet shrinks
and fades behind it; the panel shows under it over `Reveal`.

**Closing** (`Raise`): the body's art (tiled at 256) as a lattice of at most 72 jittered cells; the panel fades under it
over `Vanish` and hides at `Hide`. A grinning goblin rocket streaks in from the body's outer top corner, sputtering (it
stalls and surges) and wobbling, its flame flickering with its thrust, a trail of smoke behind, and hits the middle. A
flash and a shock ring; the cells tremble as it nears, then are flung out from the middle, the nearest first, spinning,
falling and shrinking, each fading before its bound (a circle round its farthest corner, with a closed-form exit time)
reaches the body grown by `Margin`; black fumes billow. Then gold coins rain from the top, flipping, land on the bottom
line, bounce, glint and settle in a little heap: a coin stacks only on coins already at rest when it lands, a coin that
would sink into one still settling starts its fall a little later, and a coin under others fades no sooner than they do.
`ClearTime(phase, panel)` is an upper bound for that body (with no panel, a UIParent-sized one): a full bag's close
lingers up to about 2.8 s.

### The theme's numbers and why

- **Open:** the cabinet 200 across (at most 0.6 of the least side), in over 0 to 0.14, out over 0.62 to 0.8; the lever over
  0.03 to 0.24, 60 degrees; the reels spinning from 0, 24 symbols a second, stopping at 0.24, 0.34 and 0.44 (0.1 apart:
  the least `Check` allows, so each clunk reads), bouncing 0.3 of a symbol; the jackpot over 0.44 to 0.62, 14 glints; 28
  coins thrown at 700 to 1100 under gravity 2600, living 1 to 1.4 s (the design's 260 to 460 made a fountain that read as
  coins hanging in a band); the payout over 0.47 to 0.8, overshooting 0.04; `Reveal` 0.8 to 0.95 (it ends at `BUDGET`),
  `Away` 0.95 to 1.08.
- **Close:** the body up over 0 to 0.12, the panel fading 0.12 to 0.3 and hidden at 0.3; the rocket 110 long over 0.04 to
  0.36; the blast over 0.36 to 0.6; debris flung at 200 to 420; 30 raindrops over 0.5 to 1.2, bouncing 0.15 (at 0.35 no
  heap formed), gathering toward the middle (`RAIN_SPREAD` 0.3); 24 puffs of iron and plate grey (they read pale grey, not black, on a dark storyboard).
- **Cost:** at most 50 textures shown at once in an open and 90 in a close (458 x 1000), under Tauren's 164. A close's
  `Begin` takes 1.5 to 4.9 ms in desktop Lua 5.1, depending on size and `Margin` (10.3 ms before the debris bound was made
  closed-form). Not measured in
  game.

### Coverage

- `tools/spec/jackpot_spec.lua` (78; about 7 minutes): loading the shipped theme; `Check`; the layer; the cabinet's drop,
  size on a small bag, containment through its bounce, shake and hop; the lever about its pivot; the reels under the
  cabinet, cropped to their windows, following it, stopping on the jackpot symbol with an overshoot, the blur crossfade, the
  wrap; the glow and bulb chase; the fountain (falling at full gravity after its apex, ending well below its tray or at the
  bound); the payout's growth, overshoot within `Margin`, its art tiled as the fill on both sides; the reveal; the cells,
  rocket, blast, debris (containment on 151.2 x 210, 220 x 300 and 458 x 1000 bodies, both sides, `Margin` 0 and 40), the
  rain and its heap; release and pools; the mirror image; odd data; smoothness and frames at 1/60 and 1/30 s (every part
  sampled at every tenth across it, and `Draw`'s return); the cost; `ClearTime`. Mutation runs: every test fails on its own
  mutant but two (the `ClearTime` bound's extra margin for a late raindrop, kept as a safety margin; and a bare clamp
  at `HEAP_MOST`, which the search for a lower spot never leaves to act in the cases tested).
- `tools/spec/herald_hooks_spec.lua` (4 new): the test jackpot (the shipped numbers on plain textures) checks clean; on
  BetterBags' real backpack, paid out where it rests and saying it has shown at its `Reveal`'s end; blown up where it
  stands, hidden at `Hide`, lingering and given back as it opens again; mirrored on the bank; the engines in TOC order, with
  `OnError` on all twenty.
- Storyboards from the real engine (`tools/spec/jackpot_dump.lua`).

### The bug review

An independent review of `Jackpot.lua`, its data and specs (probes on full and small bags, both sides, `Margin` 0). Pools,
release, the bulb chase, the flashes' attack and decay, the blur crossfade, the reel wrap, the lever and reels following
the cabinet, the rocket's mirrored path and the payout's tiling were clean. Fixed test-first, each test failing on its own
mutant:

1. **The spec was red** once the numbers moved into Goblin.lua: its parts say `Color = "White"`, which Goblin inherits from
   Default, and `Check` read only the theme's own palette. `Check` now resolves names as the runtime does.
2. **The panel's tabs and feather popped:** `Reveal` (0.12 s) and `Vanish` (0.08 s) by smoothstep stepped the panel's
   alpha 0.41 and 0.59 a frame at 30 a second, and the frame test never looked at `Draw`'s return. Both are held to 0.15 s
   now (0.33 a frame) and tested. Troll's and Tauren's `Vanish` have the same pattern; not changed here.
3. **Coins in the rain's heap rested on nothing** (6 to 8 of 30, up to 60 units up, for 0.32 s): a coin stacked on coins
   still bouncing or fading before it.
4. **Glints twinkled over the bag** after the cabinet had gone, and one on a coin that had faded.
5. **`Check` took lives that pop or never show** (debris living 0.05 s dropped 0.72 a frame).
6. **A close's `Begin` cost 10.3 ms** (the debris path sampled 41,000 corner positions): now a closed-form bound.
7. **`ClearTime` said 1.32 s** where a full bag's close lingers about 3 s.

A second review of those fixes found, fixed test-first the same way:
- **Coins at rest inside each other** (460 overlapping pairs in 300 coins over ten seeds): a raindrop ignored a coin still
  bouncing where it landed, and that coin dropped back into it. A raindrop now lands on every coin under it, bouncing or
  not, starting its fall later until none of them is in the air; a coin landing on coins does not bounce.
- **The rain's glint** was not held to its coin's strength (only the open's were).
- **Border debris never flew** at a small `Margin` (27 of 60 cells at 20): a border cell's circle bound starts past the
  edge. Those cells alone fall back to stepped corner sampling (16 steps, 8 halvings; at most 0.07 units past between
  samples, which the draw's backstop covers).
- **`ClearTime` with no panel** was no bound for a small bag at Bag Scale 50% stretched to the screen's height: it now
  takes the larger of scale 1 and `LEAST_SCALE` 0.5 (BetterBags config/catalog.lua, its least Bag Scale).

A third review of those found coins landing inside coins on small bags once the heap reached its height cap
(`HEAP_MOST`; 19% of coins on a 151.2 x 210 bag). A raindrop whose spot is at the cap now falls at the nearest spot along
the body where it rests lower, chosen before it falls, so it never slides; the overlap test holds everywhere now (three
sizes, seeds 1 to 20, `Margin` 0 and 40, `Settle` 0, `Bounce` 0.5). It also found a step ("coins under it bounce no
more") that could never run; it was removed. That last fix adds no state and was not reviewed again; the reviewers' own probes were rerun on the final code and found
no coins overlapping at rest, no debris left unthrown, and no fade over 0.35 a frame.

### The tiling origin

Found by the Windshaper review (§57), fixed test-first (the test seen red): the payout and the body's cells tiled the body's art from the body's top left, while BetterBags tiles `Panel.Fill` from the fill's own corner (`panel:FillRect()`, BetterBags next/panel.lua; OVERREACH past a docked full bag's screen edge on the LEFT, and moved by `FillInsets`), so on the bank the art jumped as the run handed over to the panel or took over from it. `runProto:art` now tiles from the fill's corner on the screen (never mirrored), else the body's (a panel without `FillRect`, or one returning nil), as Tempest does (§57). The test (`jackpot_spec.lua`, "tiles the payout and the body's cells from where the panel's own fill starts ...") checks every body-art piece's texture coordinates at its corners against a fill corner moved off the body's on both sides and above its top, both sides, both phases; a run ignoring the fill's top, or tiling from the body's left, fails it (each mutant seen red). No other piece uses `art`.

### Not done, not known

- **Not seen in game:** the look, the fonts at the UI scales the pixel rules cover, the cost, the feather's pieces in
  BetterBags' layout (they were placed in the art builder's own mock).
- **Reopening a bag during the rain's linger** gives the coins back at once, at full strength (the family's
  `ReleasePanel`; Goblin's long linger makes it likelier).
- **Mirrored art:** on a panel on the left of the screen the reel's gold seven and the rocket's grin read backwards, and
  the rocket and coins read lit from the top right.
- **The fumes read pale grey,** not black, on a dark storyboard.
- **Per-frame garbage tables** (as the siblings').
