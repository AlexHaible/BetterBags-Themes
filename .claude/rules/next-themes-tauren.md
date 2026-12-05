---
paths:
  - "themes/next/Stampede.lua"
  - "themes/next/Tauren.lua"
  - "tools/next_tauren.py"
  - "tools/spec/stampede_spec.lua"
  - "tools/spec/stampede_dump.lua"
---

## 43. The Races - Tauren theme and its engine (`themes/next/Tauren.lua`, `themes/next/Stampede.lua`)

Asked (the user): "make another really, really fancy theme for tauren. do some research on tauren architecture (thunder
bluff, totems, tents, hide and painted wood, earthmother motifs), and make it really glam like the others, with cool open
and close animations (maybe open is a totem pole rising and the window stretching out like painted hide, and close is a
stampede of spirit kodos trampling it into the dust?) be super creative here. go nuts."

A new theme, key `RacesTauren` ("Races - Tauren"; the classic theme `themes/Tauren.lua` is Sonata's, a separate registry).
Its engine is this addon's own, the eighteenth `HeraldHooks.lua` drives through `ns.PanelEngines`. TOC order: Herald,
Forge, Bloom, Gizmo, Prism, Howl, Rift, Beacon, Magma, Tide, Scrap, Brush, Hatch, Chisel, Sunfire, Wardrum, Grave,
Stampede, Hex (Races - Troll, next-themes-troll.md §44), Jackpot (Races - Goblin, next-themes-goblin.md §45), Siphon (Races - Nightborne, next-themes-nightborne.md §46), Avalanche (Races - Highmountain, next-themes-highmountain.md §47), Hunt (Races - Mag'har Orc, next-themes-maghar.md §48), Soar (Races - Zandalari Troll, next-themes-zandalari.md §49), Caravan (Races - Vulpera, next-themes-vulpera.md §50), Tangle (Races - Haranir, next-themes-haranir.md §51), Glaze (Aero Glass, next-themes-aeroglass.md §52), Genie (MacOS - Light, next-themes-macoslight.md §53), Expose (MacOS - Dark, next-themes-macosdark.md §54), Gilt (Art Deco, next-themes-artdeco.md §55), Zephyr (Races - High Order Skyborne, next-themes-highorderskyborne.md §56), Tempest (Races - Windshaper Skyborne, next-themes-windshaperskyborne.md §57), then the hooks; next-themes-human.md §26 has the family's contract. The hooks needed no code change, only their
header comment.

### The look (`themes/next/Tauren.lua`, `tools/next_tauren.py`, `textures/next/Tauren/`)

Per the Warcraft wiki (warcraft.wiki.gg: Thunder Bluff, Tauren, Earth Mother, Mulgore, Kodo; read 2026-11-17, each quote
checked verbatim against the page but the Tauren page's "spirits of the land" line, seen only in a summary of its RPG
section): Thunder Bluff is "four towering mesas or rises", "Long bridges of wood and rope span the chasms between the
mesas", "each mesa is topped with tents, longhouses, colorfully painted totems, and spirit lodges"; "The totem poles of the
tauren people represent a link to their past", "a branch with feathers, beads, and bits of bone tied around it"; the Earth
Mother's "eyes are the sun (An'she) and the White Lady (Mu'sha)"; Mulgore is "framed by big tauren totems and windmills";
kodos have "a large horn that sprouts from their nose" and "travel in herds of five to fifty".
- **Not on the pages read:** any palette, any emblem, the totems' painted patterns, hide tents (only "tents"), drums as a
  tauren thing, stampedes, spirit kodos. Not read at all: Totem, Sun and Moon (An'she, Mu'sha), Bloodhoof Village, Elder
  Rise, Red Rocks. The palette (tanned hide, carved wood, red ochre, turquoise, bone, sun gold), the stepped and chevron
  paint, the emblem (the Earth Mother's two eyes, the sun and the moon, under a pair of horns) and the spirit stampede are
  this theme's own; no game crest or art is copied. No hanging banners or cloth: the feathers lie along the top pole.

**At rest:**
- **Body:** tanned hide stretched on its frame (`body.png`, 256): a soft leather grain and faint painted bands, dark enough
  for cream text (its creases cut to about 0.28 of their first depth, the Undead lesson: a busy body reads badly behind
  items).
- **Frame:** down the inner side a carved, painted totem pole lashed with thong, straddling the edge (`frame.png`, 32 wide,
  `X` -16; `frame_outer.png` its outer-side drawing); along the top a painted lintel pole, stepped triangles, lashings, a
  feather or two lying along it (`top.png`); along the bottom a lashed lower pole (`base.png`); solid lashed joints of two
  crossed poles on the corners (`corner_*.png`).
- **By the title:** the emblem, a sun-gold glow pulsing behind it.
- **In the feather:** a Thunder Bluff windmill, its hide-sailed blades turning (`Spin`, a turn every 16 s), a horned kodo
  skull leaning at its foot, a sun glow behind; golden grass seeds and dust drifting on Mulgore's wind down the feather and
  faintly behind the items (BetterBags' `Panel.Snow`), gusts now and then.
- **Small parts:** tabs of painted hide on a lashed wooden end, the chosen one with a turquoise band and a bead; buttons of
  painted wood, plain hide, red ochre for danger.
- **The kodo sheet** (`kodo.png`, 512 x 128, four square gallop poses facing left: extended, gathering, gathered, pushing
  off) is one silhouette: its parts drawn as one coverage mask and lit only at its outer edge. The first version drew each
  part with its own outline (a head circle, pill-shaped legs) and read as overlapping sausages, not a beast.

**Text:** Ribeye (Brian J. Bonislawsky, Astigmatic; titles, at 25 and 20, the face is wide) and Bree Serif (TypeTogether;
sections, tabs), SIL Open Font License, from google/fonts, in `fonts/tauren` with their licenses. Both have basic Latin and
every accented letter of the eight Latin locales (a standard-library `cmap` reader), so both are drawn in the Latin locales
only.

### The data (`Panel.Stampede`)

```
Stampede = {
  Open = { Reveal, Away, Margin,
    Totem  = { Texture, Cap, Color, Alpha, BlendMode, Width, CapWidth, CapHeight, Time, Overshoot, Tile },
    Pelt   = { Texture, Color, Alpha, BlendMode, Tile, Cell, Time, Stretch, Bow, Lag },
    Laces  = { Texture, Color, Alpha, BlendMode, Count, Width, Time },
    Dust   = { Texture, Colors, Alpha, BlendMode, Count, Size = { , }, Life, Rise, Drift, Growth },
    Sun    = { Texture, Color, Alpha, BlendMode, Width, Time } },
  Close = { Hide, Vanish, Margin,
    Slab    = { Texture, Color, Alpha, BlendMode, Tile, In, Cell, Jitter },
    Kodos   = { Texture, Frames, FrameRate, Color, Alpha, BlendMode, Size = { , }, Speed = { , }, Time, Bob, MaxShare,
                PerLane, Trail = { Texture, Color, Alpha, BlendMode, Length } },
    Trample = { Fly, Spin, Gravity, Squash, Life },
    Dust    = { as the open's },
    Settle  = { Texture, Color, Alpha, BlendMode, Height, Time } },
}
```

The hide is `Pelt`: `Close.Hide` is the family's hide time, and `Hide` a palette colour. The file's header lists every
default. **`ns.Stampede:Check(spec)`** works as the siblings' does (unknown keys, kinds, every window from 0, `MIN_SPAN`
0.03, finite numbers, ranges in order). It also refuses: `Reveal` ending after `BUDGET` (0.95); the totem not up by
`Reveal`'s start, or its `Overshoot` past `Margin`; the hide starting before the totem or not taut by `Reveal`'s start, its
`Lag` over `LAG_MOST` of its time; laces outside the hide's time; `Away` from before `Reveal`'s end; `Vanish` ending after
`Hide`; `Slab.In` not up by `Vanish`'s start; the herd starting before the slab is up or before `Vanish` ends (a trampled
gap would show the panel through); more than `MAX_DUST` (40) dust puffs. `Stretch` is held to `Margin` where it is drawn.

### The engine (`ns.Stampede`, `themes/next/Stampede.lua`)

The family's means (pooled 1 x 1 textures on its own layer, `DIALOG` level 45, moved with `SetVertexOffset`, mirrored
about the body's middle on a panel on the left of the screen). What rises out of the ground (the totem) is cut at the body's
bottom line, its art cut with it; kodos and trails are cut, quad and art together, to the body grown by `Margin`.

**Opening** (`Unfold`): a carved totem pole rises out of the ground straddling the body's inner edge, where the frame's own
carved pole stands at rest, so it fades into it over `Away`: hauled up (smoothstep) to `Overshoot` past its rest over the
first share of its time, then dropping back onto it under its weight (a thud). Its cap, a carved bird, is drawn the pole's
width while it rises (wings folded) and spreads to `CapWidth` as it settles. Dust bursts at its foot. From the totem the
hide (the body's art in columns about `Cell` across, each keeping its art) stretches out to `Stretch` past the outer edge,
then springs back past its rest and settles, farther columns lagging up to `Lag` so it ripples; its top and bottom edges
bow in (`Bow`) and pull flat. Leather laces along the top and bottom shrink as it pulls taut; dust puffs along the bottom
as it snaps; a band of sun gold sweeps it from the totem outward. The panel shows under it over `Reveal`.
- **The pole rises with a smoothstep, not a burst:** coming out of the ground fast at full strength, its cap popped a
  strip in one frame.

**Closing** (`Raise`): the body's art over `In` as a lattice of irregular pieces (`Cell` across, inner corners jittered up
to `Jitter` of a piece, as BetterBags' shatter mesh; at most 120, larger when needed; one for a body of nothing) that tile
the body exactly; the panel fades under it over `Vanish` and hides at `Hide`. Spirit kodos (the flipbook, `FrameRate`,
bobbing `Bob` a stride, ADD, in `Spirit` blue) gallop in lanes covering the body from its outer side toward its inner one,
out into the world, `PerLane` to a lane, a trail streaming behind each. A kodo starts with its front on the outer cut line and
fades in over `START_TIME` (0.12 s) of its run and out over its last 0.12 s as its rear clears the inner cut line (by
time, so over several frames whatever its speed; the gentler of that and the cut line's fade, never their product), and is drawn as three parts, each a
horizontal gradient (`SetGradient` with `style:CreateColor`, as BetterBags' own fades in `next/content.lua` and
`next/panel.lua`), so the side cut at the body grown by `Margin` is at no strength there while the rest shows; each kodo at most `MaxShare` (0.45) of the body's
height, and at most the body's width, so a small bag (151.2 x 210 at 0.7) gets kodos about 95 tall and fewer lanes. Every piece is trampled once, by the first kodo to reach it, its own lane's or any drawn over its middle (a kodo is
taller than its lane), at a seeded spot from its middle out toward its outer edge, never where that kodo shows at less
than `SEEN` (0.5) of its strength: it trembles as that front nears, then is knocked forward
(`Fly`), turned (`Spin`), squashed (`Squash`) and crumpled (each corner drawn in its own share), falls under `Gravity` to the
body's bottom, rests with its lowest corner on the bottom line, shrinking and fading. Dust kicks up behind the hooves and
where pieces land; a bank of dust (`Settle`) rises along the bottom and thins away.
- **From the storyboards:** the close reads as torn hide trampled, not tiles breaking (the lesson of Undead's first
  close): jittered pieces, each at its own time, the squash and crumple doing the work.
- **Pieces rest on the body's bottom line**: `body.png` is opaque to its edges, so its lowest corner is its visible bottom
  (no `GROUND_CLEAR` as Grave's ground needed).
- **Trampled pieces are held in the body sideways**, so none lies in a heap beside the bag; a piece's speed across and down
  together is at most `TRAMPLE_SPEED` (scaled), its life longer when that cannot land it in time.

### The theme's numbers and why

- **Open:** the totem 44 wide, its cap spreading to 96, 48 tall, rising over 0 to 0.36 with a 10-unit overshoot (a
  1000-tall pole risen in 0.3 s moved its cap more than 3 units a 0.0005 s step); the hide over 0.28 to 0.64, columns 24
  across, stretching 0.06 past, bowing 30, lagging 0.08; 7 laces a side over 0.28 to 0.62; 20 dust puffs in bone and cream;
  the sun 140 wide over 0.6 to 0.8; `Margin` 50 (the cap reaches 48 past the inner edge); `Reveal` 0.66 to 0.86, `Away`
  0.86 to 1.01 (in the linger: see the fifth review). Under the 1 s a bank waits for its panel to show.
- **Close:** the slab up over 0 to 0.15, the panel fading 0.15 to 0.2 and hidden at 0.22, so the herd (from 0.2) never
  shows it through a trampled gap; pieces 56 across, jittered 0.3; kodos 90 to 130 tall at 1100 to 1500 a second over 0.2 to 0.62,
  bobbing 6, 14 frames a second, at 0.8, trails 160 at 0.45; trampled pieces flung 220, turning 540, gravity 1600, squashed
  0.6, living 0.45; 40 dust puffs in bone and cream (the hide's brown read as mud); the settle 60 tall over 0.82 to 1.42.
- **Cost:** at most 164 textures shown at once in a close (14 kodos, each drawn in three parts; counted in the spec on a
  458 x 1000 bag), under Grave's 174. Not measured in game.

### Coverage

- `tools/spec/stampede_spec.lua` (83; about 5 minutes, most of it the every-0.0005 s sweeps): loading the shipped theme;
  `Check`; the layer; the totem cut at the ground, overshooting and settling, its cap spreading, resting at its end; the
  hide stretching from the totem inside the body grown by `Margin`, springing, bowing and pulling taut, lagging; laces
  shrinking and gone; dust and sun seen and held; the reveal; lingering and `ClearTime`; the slab's lattice tiling the body
  exactly; kodos galloping, bobbing, running toward the inner side, cut to the body grown by `Margin` on a small and a full
  bag, sized by `MaxShare`; every piece trampled once, after a kodo reaches it, resting on the bottom line, squashed and
  fading; dust; the settle; release, pools, `Init`; the mirror image; odd data (zero counts, `Margin` 0, a body of nothing:
  everything drawn finite); the cost ceiling; the shipped numbers on 151.2 x 210 at 0.7 and 458 x 1000, both sides, both
  phases, smooth (largest step 2.63 units and 0.025 of strength, a kodo's at most 0.35 of its
  strength a frame at 60 frames a second) and inside the body grown by `Margin`; and the review
  tests below. Thirteen mutations of the first version, then seventeen of the review fixes, each caught (the speed cap and
  the longer life that lets a slowed piece land each fail on their own).
- `tools/spec/herald_hooks_spec.lua` (4 new): the test stampede checks clean; on BetterBags' real backpack, stretched out
  where it rests and saying it has shown at its `Reveal`'s end; trampled where it stands, hidden at `Hide`, lingering and
  given back as it opens again; mirrored on the bank; the engines in TOC order, with `OnError` on all eighteen.
- Storyboards from the real engine (`tools/spec/stampede_dump.lua`).

### The bug review

An independent review of `Stampede.lua`, its data and specs (probes over many seeds on a full and a small bag, both
sides): no race or pool problem, nothing below the bottom line, `Check` refusing everything the runtime cannot run.
Fixed test-first, each test failing on its own mutant:

1. **The hide and the slab drew the body's art stretched over the body** where the panel's fill tiles it at its 256 size:
   the grain jumped about 1.8 times across and 3.9 times down on a full bag as the slab covered the panel, and as the
   hide faded into the real body. Both tile at 256 now (every sibling does); a test compares them with `Panel.Fill`, on
   both sides. The test stampede's own `Tile` (200) had hidden it.
2. **Kodos and trails were cut by a hard edge 40 units out in the world** while still at more than half strength (they
   faded over their own length, longer than `Margin`). See the gradient above; a test holds every corner on the cut line
   at no more than 0.02 of strength.
3. **A faster second kodo could overtake its lane's first** (4 of 40 seeds) and gallop over hide not yet broken. Pieces
   are trampled by the first kodo to reach them.

A second review of those fixes found two more, also fixed test-first: the first fade (the whole kodo faded until its rear
was inside the cut line) left the outer column of hide knocked away about 0.08 s before any kodo showed (325 of 2240
pieces on a full bag); and on a small bag a kodo in one lane galloped over a piece of the next 0.1 s before it broke (a
kodo is taller than its lane). Tests: at every trample its kodo is drawn at 0.4 of its strength or more; over 25 seeds a side
no kodo drawn at 0.4 of its strength or more passes over an unbroken piece's middle (the third review's fix loosened
this from 0.1: a kodo still fading in may). A kodo is no wider than the body (one 124 wide
on a 120-wide body barely showed).

A third review of those fixes found the three parts tiling the kodo exactly, every corner's gradient matching its
strength (mirrored too) and no stale gradient reaching another part (`SetVertexColor` clears it), and one more, fixed
test-first: the fade-in over 12 units took a kodo from nothing to 0.8 of its strength in one frame at 60 a second (the
every-0.0005 s sweep cannot see that); it fades by time now, and a test steps at 1/60 s. So that outer pieces wait for
their kodo to show, a kodo still fading in (under `SEEN`) may pass over hide that breaks a moment later.
A fourth review, of the time-based fade alone, found no piece left or trampled twice, no kodo released mid-fade (a
run lingers at least 0.4 s past its last kodo), every shipped kodo at full strength for at least 0.08 s (0.24 s on a full
bag), and two small pops on the shipped numbers, fixed test-first: the fade-out multiplied by the cut line's fade dropped a kodo 0.42 of its strength
in one frame at 30 a second, now the gentler of the two; and the trail, tinted at once by its kodo's rear, went from 0.24
to full in one frame as it came in, now a gradient from the kodo's rear to the tail's own strength, coming on over twice
`START_TIME`. The frame test steps at 1/60 and 1/30 s and holds each part and the trail to 0.35 of its strength a frame
(a part may only switch on or off while narrower than a frame's travel).
A fifth finding came from the Troll theme's review (§44), whose engine shared the pattern: the hide faded over `Away`
in 0.09 s and the slab came up over `Slab.In` in 0.03 s, and the panel's own title, search box, buttons and ornaments,
drawn on the panel under them, popped in or out within one to three frames at 30 a second (the frame test had left both
out, "the panel shows the same art under it": true of its fill, not of what is drawn over it). Both take 0.15 s now and
the frame test holds them to 0.35 a frame. `Check` sets no least length for them (the hooks spec's test stampede fades
over 0.09 s).
**Left as it is** (none of it the shipped numbers): with pieces smaller than the shipped 56 and `Margin` 0 the trample
rules bend (pieces trampled past their middle); with kodos as fast as 6000 a second a piece can be trampled where its kodo
shows at 0.31; on a body 20 or less across a kodo never reaches `SEEN` and its pieces are trampled at the body's inner
edge. `Check` cannot refuse these cheaply: they depend on the body's size and the kodos' speed together.

### The tiling origin

Found by the Windshaper review (§57), fixed test-first (the test seen red): the hide's columns and the slab's pieces tiled the body's art from the body's top left, while BetterBags tiles `Panel.Fill` from the fill's own corner (`panel:FillRect()`, BetterBags next/panel.lua; OVERREACH past a docked full bag's screen edge on the LEFT, and moved by `FillInsets`), so on the bank the art jumped as the run handed over to the panel or took over from it. `runProto:art` now tiles from the fill's corner on the screen (never mirrored), else the body's (a panel without `FillRect`, or one returning nil), as Tempest does (§57). `drawPelt` also took its top `v` as 0, the body's top, not from `art`; it takes it from `art` now. The test (`stampede_spec.lua`, "tiles the hide's columns and the slab's pieces from where the panel's own fill starts ...") checks every body-art piece's texture coordinates at its corners against a fill corner moved off the body's on both sides and above its top, both sides, both phases; a run ignoring the fill's top, or tiling from the body's left, fails it (each mutant seen red). The settling dust bank also takes its `u` from `art`, so it shares the origin: a fixed phase shift of art that never hands over to the fill.

### Not done, not known

- **Not seen in game:** that the client shades a gradient over corners moved with `SetVertexOffset` as the mock does; the look, the fonts at the UI scales the pixel rules cover, the cost of a close, the windmill's
  spin (its `Spin` and `Period` copied from a sibling's ring).
- **The totem's hand-off:** the rising totem (44 wide, its art every 176) fades over `Away` into the frame's carved pole
  (32 wide, every 128); no storyboard shows the two together.
- **The feather's pieces** (the windmill reaching 127 out from the inner edge, the feather 96 wide) were placed in the art
  builder's own mock, not seen in BetterBags' layout.
- **Mirrored art:** on a panel on the left of the screen the kodos run left to right, mirrored, so their art reads lit
  from the top right (as Grave's bones).
- **`ClearTime("Close")`** is a lower bound from the numbers alone; a run lingers until its own clear time (its herd
  crossing its body). HeraldHooks never calls `ClearTime`.
- **Per-frame garbage tables** (as the siblings').
