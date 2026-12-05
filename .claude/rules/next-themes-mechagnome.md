---
paths:
  - "themes/next/Scrap.lua"
  - "themes/next/Mechagnome.lua"
  - "tools/next_mechagnome.py"
  - "tools/spec/scrap_spec.lua"
  - "tools/spec/scrap_dump.lua"
---

## 36. The Races - Mechagnome theme and its engine (`themes/next/Mechagnome.lua`, `themes/next/Scrap.lua`)

Asked (the user): "just like we had other snazzy themes in betterbags for glitch, frozen, papercraft, etc, we need to
make another really, really fancy theme for mechagnomes. do some research on mechagnome architecture (mechagon island,
rustbolt, scrap-metal, mechanical augmentations), and make it really glam like the others, with cool open and close
animations (maybe open is a holographic scan-line booting the window up with a HUD, and close is it being disassembled by
little robot arms and fed into a scrap compactor?) be super creative here. go nuts."

A new theme, key `RacesMechagnome` ("Races - Mechagnome"; the classic theme of the same key is Sonata's, a separate
registry). Its engine is this addon's own, the eleventh `HeraldHooks.lua` drives through `ns.PanelEngines`. TOC order:
Herald, Forge, Bloom, Gizmo, Prism, Howl, Rift, Beacon, Magma, Tide, Scrap, Brush (Races - Pandaren,
next-themes-pandaren.md §37), Hatch (Races - Dracthyr, next-themes-dracthyr.md §38), Chisel (Races - Earthen, next-themes-earthen.md §39), Sunfire (Races - Blood Elf, next-themes-bloodelf.md §40), Wardrum (Races - Orc, next-themes-orc.md §41), Grave (Races - Undead, next-themes-undead.md §42), Stampede (Races - Tauren, next-themes-tauren.md §43), Hex (Races - Troll, next-themes-troll.md §44), Jackpot (Races - Goblin, next-themes-goblin.md §45), Siphon (Races - Nightborne, next-themes-nightborne.md §46), Avalanche (Races - Highmountain, next-themes-highmountain.md §47), Hunt (Races - Mag'har Orc, next-themes-maghar.md §48), Soar (Races - Zandalari Troll, next-themes-zandalari.md §49), Caravan (Races - Vulpera, next-themes-vulpera.md §50), Tangle (Races - Haranir, next-themes-haranir.md §51), Glaze (Aero Glass, next-themes-aeroglass.md §52), Genie (MacOS - Light, next-themes-macoslight.md §53), Expose (MacOS - Dark, next-themes-macosdark.md §54), Gilt (Art Deco, next-themes-artdeco.md §55), Zephyr (Races - High Order Skyborne, next-themes-highorderskyborne.md §56), Tempest (Races - Windshaper Skyborne, next-themes-windshaperskyborne.md §57), then the hooks; next-themes-human.md §26 has
the family's contract. The hooks needed no code change, only their header comment.

### The look (`themes/next/Mechagnome.lua`, `tools/next_mechagnome.py`, `textures/next/Mechagnome/`)

Per the Warcraft wiki (warcraft.wiki.gg: Mechagnome, Mechagnome (playable), Mechagon Island, Rustbolt, Rustbolt
Resistance, King Mechagon, Operation: Mechagon):
- **Mechagnomes:** "metallic plates and screws, marked by runic tracks of light" (the Mechagnome page's titan-forged
  ones); the playable race's "balance between flesh and steel"; legs of "exposed metal".
- **Places:** Mechagon City, underground; Rustbolt, the Resistance's town; the Junkyard and the Workshop of Operation:
  Mechagon, the Under Junk ("the city's refuse"), the Robodrome.
- **Racial abilities:** Combat Analysis, Hyper Organic Light Originator, Mastercraft, Emergency Failsafe, Skeleton Pinkie.
- **Not described anywhere:** colours, the crest's look. The race's icon is the Arcforged insignia, not the Resistance's.
  The emblem (a bronze hex nut round an augmented eye, Combat Analysis's crosshair cut into it) is this theme's own
  design. The palette is inferred (graphite steel, bronze-copper, electric blue for the "tracks of light", amber
  warnings). Nothing here claims "flesh is weak", punch cards or mechanical chickens: no page sourced them.
- **Kept apart from its neighbours:** Races - Gnome (next-themes-gnome.md) owns blued gunmetal, cogs everywhere, a copper
  pipe, hazard stripes, teal and pink, and plates sliding in on pistons; this is graphite scrap plating, no cogs, no
  hazard stripes, blue and amber light. Glitch owns the CRT beam, scanlines over the items, flicker and corner brackets
  that twitch; this scan never flickers and its brackets lock on from the middle once. Make It So owns a column of light
  with flecks; this has none.

**At rest:**
- **Body:** patchwork scrap plating (`body.png`, 256, averaging 0.085, 0.09, 0.1): steel panels each its own tone, brushed
  along or across, welded and riveted, a few warm with old rust, two copper patches, faint etched tracks.
- **Inner side:** a ribbed cable conduit with a channel of blue light (`conduit.png`), a collar every 64 rows.
- **Top and bottom:** a riveted girder with vents and amber indicator lights; a track of steel links.
- **By the title:** the emblem, a blue light breathing behind it.
- **In the feather:** a radar scanner sweeping (`Spin`, a turn every 4 s) near the top; a power cell at the foot, its
  blue charge pulsing.
- **Small bag:** the conduit down both sides and steel angle brackets at the corners, each drawn for its own corner.
- **Small parts:** sparks for sparkles; steel tabs, the chosen one copper-rimmed with a strip of blue light; buttons of
  steel, blue anodizing and warning orange.

**Text:** Chakra Petch SemiBold (`fonts/mechagnome`, Cadson Demak, SIL Open Font License; google/fonts'
`ofl/chakrapetch/ChakraPetch-SemiBold.ttf` and its `OFL.txt`, saved as `ChakraPetch_OFL.txt`):
- It is static (no `fvar` table; read with a standard-library table reader, as fontTools is not installed).
- It has all of basic Latin, 95 of Latin-1's 96, 127 of Latin Extended-A's 128, every accented letter of the eight Latin
  locales, and no Cyrillic, Hangul or CJK, so it is drawn in the eight Latin locales only.
- Its figures are lining; it is still used for display roles only, as the siblings' fonts are.

### The data (`Panel.Scrap`)

```
Scrap = {
  Open = { Reveal, Away,
    Scan   = { Texture, Color, Alpha, BlendMode, Height, Sweep },
    Holo   = { Texture, Color, Alpha, BlendMode, Tile, Shimmer = { depth, per second } },
    Render = { Texture, Color, Alpha, BlendMode, Tile, Sweep, Line },
    Hud    = { Texture, Color, Alpha, BlendMode, Size, Time },
    Load   = { Texture, Color, Alpha, BlendMode, Track, Height, Inset, Y, Time, Steps },
    Bits   = motes },
  Close = { Hide, Vanish, Away,
    Plates    = { Texture, Color, Alpha, BlendMode, Tile, Across, Down, In, Edge, EdgeColor, Pry },
    Bolts     = { Texture, Color, Alpha, BlendMode, Size, Inset, Life, Fly, Spin },
    Arms      = { Texture, Claw, Rail, Color, Alpha, BlendMode, RailWidth, Width, ClawSize, Count, Tile, In, Take,
                  Each, Reach, Grab, Carry, Tilt, Fall },
    Compactor = { Texture, Color, Alpha, BlendMode, Height, Tile, Jaw, JawWidth, Crush, Strokes, Cube, CubeSize,
                  Eject },
    Sparks    = motes },
}
motes = { Texture, Colors, Alpha, BlendMode, Count, Size, Born, Life, Rise, Drift }
```

Keys: `ns.Scrap.KEYS`, `OPEN_KEYS`, `SCAN_KEYS`, `HOLO_KEYS`, `RENDER_KEYS`, `HUD_KEYS`, `LOAD_KEYS`, `MOTES_KEYS`,
`CLOSE_KEYS`, `PLATES_KEYS`, `BOLTS_KEYS`, `ARMS_KEYS`, `COMPACTOR_KEYS`.

**`ns.Scrap:Check(spec)`** works as the siblings' does: unknown keys, non-tables, kinds and what a run needs. It also
refuses:
- **The open:** `Reveal` ending after `BUDGET` (0.95); a `Holo` without `Scan`; `Away` missing while a hologram, render,
  HUD or bar would linger, or starting before `Reveal`'s end; `Scan.Sweep` or `Render.Sweep` ending after `Reveal`'s
  start (drawn whole before the panel shows); `Load.Time` or `Hud.Time` ending after `Reveal`'s end; a `Shimmer` deeper
  than 1 or faster than `SHIMMER_RATE` (3 a second: a shimmer, never a strobe; WCAG 2.3.1 counts three flashes a
  second); `Render.Line` outside 0 to 1; `Load.Steps` not whole.
- **The close:** `Vanish` ending after `Hide`; the machine kept whole (`Plates` needs `Arms`, `Arms` needs `Plates` and
  `Compactor`, `Compactor` needs `Arms`, `Bolts` needs `Plates`, `Sparks` needs `Compactor`); `Close.Away` missing with
  arms, or starting before `Crush`'s end; `Plates.In` ending after `Vanish`'s start; `Take` starting before the plates'
  and the arms' `In` end; `Each` longer than `Take`'s span over the busiest arm's plates (`Down` x ceil(`Across` /
  `Count`)); `Reach` and `Grab` (each more than nothing) together 1 or more; `Count` not 1 or 2; `Carry` not in (0, 1];
  `Crush` starting before `Take`'s end plus `Fall` (the last plate in the bin); `Eject` starting before `Crush`'s end;
  `Close.Away` ending before `Eject`'s end (the bin would hide the cube still dropping); two arms for a single column
  (the inner arm would have none).
- **Checked only by the spec:** the `Colors` lists, `Load.Track` and `Plates.EdgeColor` are resolved against every shipped
  theme's palette by `tools/spec/scrap_spec.lua`.

### The engine (`ns.Scrap`, `themes/next/Scrap.lua`)

The family's means: pooled 1 x 1 textures on its own layer (`DIALOG`, level 31, over every panel, no mouse), each moved
with `SetVertexOffset`, both triangles' winding decided together (`first + second < 0`, as Magma and Tide), the art
measured from the drawn left (`art`), mirrored about the body's middle on a panel on the left of the screen.

**Opening** (`Unfold`, returning the panel's alpha: `smoothstep` over `Reveal`):
- **The scan:** its front is `top - h * smoothstep(Sweep)` (slowing at both ends); its strip `Height` tall about the
  front, cut at the body, its art cut to match; shown only while it sweeps.
- **Tiled art** (the wireframe, the render, the bin) takes its `u` straight from `art`: the drawn left is 0 on either side.
- **The wireframe** (`Holo`, ADD, tiled from the fill's corner, as the render): from the render's front down to the scan's; its
  strength `1 - depth * (0.5 + 0.5 sin(2 pi rate t))` (smooth, at most 3 a second), times the fade.
- **The render** (the body's own art): from the top down to its front, `max(top - h * smoothstep(Render.Sweep), scan
  front)`: never past the scan. Its line is the scan's art at `Line` of its strength while it sweeps.
- **The HUD:** four brackets `Size` square (the art drawn for the top left, the others flipped by their coordinates),
  their outer corners `lerp(Size, half the body, smoothstep(Time))` from the middle: they lock on from the middle out to
  the corners; faded in over the first quarter of `Time`.
- **The bar:** `Height` tall, `Y` above the body's bottom, `Inset` in from both sides, its track in `Track`; its fill from
  the inner side `floor(smoothstep(Time) * Steps) / Steps` of the way, its art cut there, never stretched.
- **Bits:** motes born over the body, never drawn below the scan's front.
- Everything but the scan fades over `Away`; the panel shows under it over `Reveal`.

**Closing** (`Raise` while the panel fades over `Vanish` and hides at `Hide`, then alone on the driver, `Linger`):
- **Plates:** `Across x Down` of the body's own art at their places (tiled from the fill's corner), shown over `In`, their
  seams (`Edge`, ADD, in `EdgeColor`) over them, a bolt at each corner `Inset` in.
- **Who takes what:** one arm takes every plate; two split the columns (the outer arm takes the middle one of an odd
  count). Each arm's plates in order: top row first, nearest its rail first. Its m-th starts at `Take[1] + m * span(Take)
  / many`, `many` the busiest arm's count, so both arms work in step.
- **A pick** over `Each`: the claw reaches from the last lane to the plate (`Reach` of it, smoothstep), holds it while it
  is pried loose (`Grab` of it: it shrinks by `Pry`; its bolts pop as the grab begins), and carries it to its lane (the
  rest: shrinking to `Carry`, tilting to `Tilt` degrees, one way or the other by its place), then lets go; the plate falls
  over `Fall`, `y = laneY - (laneY - yEnd) u^2`, `yEnd` behind the bin's front (no lower than its half diagonal above the
  body's bottom), and is gone. A plate taken draws over those still resting (`moving` sublevels).
- **The lane:** beside the arm's rail, the carried plate's half diagonal (or the claw's, if more) in from it, at the
  plate's own height kept inside the body. The carried size is `Carry`, no more than the body's half width less the rail
  and its half height allow. A plate on its way is held in by its turned extent (at rest and unturned that moves
  nothing).
- **An arm:** a carriage on its rail at the claw's height (its hub held in by half its size); two struts of one length,
  `0.55` of the farthest the arm reaches across, so `2L` always reaches; the elbow at the midpoint, `sqrt(L^2 - d^2/4)`
  up, always, held inside the body where there is no room (the struts then differ a little: the top row of a full bag,
  any row of a short one). Up only, because choosing by the room there was flipped it in a frame (the bug review), and
  the plates' grid is centred, so down never has more room than up for a whole run. The claw is turned along the forearm, open as it
  reaches and closed as it holds (`Claw`'s four frames: open, closed, a joint's hub, blank), kept in by its half
  diagonal; hubs at the shoulder and elbow.
- **Bolts:** at rest held in by half their size; pop as their plate is grabbed: straight out from its middle `Fly * (1 - (1 - u)^2)`, turning `Spin` degrees
  a second, fading over `Life`, kept in by their half diagonal.
- **The bin** (`Compactor`, `Height` tall, at most a third of the body) along the bottom, over the falling plates. Its
  rams push in `Strokes` times over `Crush` (each slams in over its first half and back half a stroke over its second,
  the last all the way), their faces meeting the cube's sides; the mass between them is squeezed from the gap's width
  and `0.4` of the cube's height into the cube; over `Eject` the cube drops out through the body's bottom (cut there, its
  art too, `u^2`) and the rams pull back. Each stroke starts from where the last pulled back to, so the rams never
  jump.
- **Sparks:** motes born in the bin, rising.
- The rails, arms and bin come up over `Arms.In` and fade over `Close.Away`; every close part at the panel's strength as
  it began.
- **Nothing past the body:** every quad, turned or not, is inside the body at every time (the spec sweeps both phases,
  both sides, two scales and a short, wide body every 0.01 s).

### The theme's numbers and why

- **Open:** scan 70 tall from 0.02 to 0.34; wireframe at 0.55, shimmering 2.5 a second a quarter deep; the render from 0.3
  to 0.6, its line at 0.6; brackets 34 from 0.06 to 0.36; the bar 8 tall, 60 in, 34 up, 16 blocks from 0.1 to 0.6;
  18 bits; `Reveal` 0.62 to 0.86, `Away` 0.86 to 0.94.
- **Close:** 4 x 5 plates (Tile 256, the panel's fill's own), in by 0.12, seams in `SeamGlow` (amber at 0.7); bolts 9,
  flying 50, spinning 540; rails 24, struts 16, claws 36, two arms, in from 0.12 to 0.32, taking 10 plates each from 0.34
  to 1.54, 0.12 each (0.38 reaching, 0.22 prying, the rest carrying to 0.32 of a plate, tilted 18), falling 0.22; the bin
  100 tall (Tile 200 keeps its art's 2:1), rams 30, the cube 72, crushing in three strokes from 1.78 to 2.06, ejecting by
  2.3; sparks 22; the machinery fading from 2.08 to 2.32.
- **From the storyboards:** the first had seams so bright the plates read as a cage (now thinner, softer, at 0.7), struts
  so thin the arms read as tongs (now 16 and their art fuller), a 64-tall bin whose crush was a sliver (now 100, the cube
  72), a body whose brushing and rust read as wood planks (grain and rust lowered), and a conduit whose collars every 22
  units read as a ladder (now every 44, its blue channel wider).
- **Cost, full size:** an open takes 1 + 1 + 1 + 1 + 4 + 2 + 18 = 28 textures; a close takes 20 x 2 + 80 + 2 + 2 x 5 + 1
  + 2 x 2 + 1 + 22 = 160 (the bolts are half of it). Not measured in game.

### Coverage

- `tools/spec/scrap_spec.lua` (64 tests): loading; `Check` (every rule above, the shimmer's rate, the shipped theme with
  its palette names); the theme's say (times, clear times); the key tables; the layer; the boot (the reveal, the scan's
  strip and art cut at the top, the wireframe's region and tiling, the shimmer's every value, the render behind the scan,
  its line, the brackets locking on with each corner's art, the bar's steps from either side, bits above the front, the
  fade, inside the body and wound right both sides at two scales, the mirror image); the scrapping (the fade, the plates
  tiling the body with their art and bolts, who takes what and when, reach, pry, carry and tilt, the bolts' flight and
  fade, the fall into the bin, the arm's carriage and equal joined struts every 0.01 s, the claw's frames, the crush in
  strokes with the mass between the faces, the cube's drop cut at the bottom, sparks, the fade, the panel's strength, one
  arm, inside the body and wound right both sides at two scales and on a short, wide body, the mirror image); runs
  (lingering then stopping, pools, a failed Begin, a panel's runs given back, a failing draw reported once, Init).
- **The bug review's tests** (below): the rams' steps every 0.001 s; the elbow's steps every 0.0005 s on three short
  bodies both sides and with the shipped numbers; the drawn left's `u` on a mirrored panel; the one-column and cube
  `Check` rules; every part inside a 216 x 300 bag at 0.7 with four odd sets of numbers `Check` takes, and with the
  shipped numbers both sides, both phases.
- **Mutants:** 38 were run first (`Scrap.lua` changed one at a time, the spec run); after the bug review, 47 with each
  fix's own, every one caught but the winding below. Eight survived first. Seven, each now caught by a test of its own: the pry and the tilt
  part way (tested only at their ends), the struts' length, the elbow folding down, a middle stroke pulling back, the
  mass growing to the cube, sparks born in the bin. The eighth, deciding the
  winding by the first triangle alone, cannot be told apart: every quad this engine draws is a parallelogram, whose two
  triangles always wind alike.
- `tools/spec/herald_hooks_spec.lua` (67, 4 new): the test scrap checks clean; on BetterBags' real backpack, booted where it
  rests and saying it has shown at its `Reveal`'s end; taken apart where it stands, hidden at `Hide`, lingering and given
  back as it opens again; mirrored on the bank; the engines in TOC order, with `OnError` on all eleven.
- Storyboards from the real engine (`tools/spec/scrap_dump.lua`). Both racks face in (the outer rail's art turned).

### The bug review

An independent review of `Scrap.lua`, its theme data and its specs ran the shipped numbers every 0.01 s on 458 x 1000,
216 x 300 at 0.7, 458 x 300 and 216 x 300, both sides, both phases, and odd numbers `Check` takes. Every finding was
reproduced and fixed test-first:

1. **The rams jumped between strokes** (shipped numbers: 27 units of 163 at 1.873): each stroke started from its own top,
   not where the last pulled back to.
2. **The elbow flipped between up and down in a frame** (shipped numbers on short bags: up to 154 units): the side was
   chosen each frame from the room there was. Now always up, held in.
3. **Tiled art read backwards on a panel on the left of the screen** (the render, wireframe and bin; the bank, vendor and
   guild bank): ordering `u` undid the mirroring. The mirror tests had compared corners only.
4. **`Count` 2 with one column failed the first close** (the inner arm had no plate). `Check` refuses it.
5. **Resting bolts with no `Inset` sat over the body's edge.** Held in.
6. **Parts past the body with odd numbers:** the shoulder hub with 20 rows, a carried plate with `Carry` 0.8 on one
   column, a plate turned 90 early in its carry. Held in (hub, carried size, turned extent).
7. **The cube could drop out unseen** after the machinery had faded. `Check` ties `Close.Away`'s end to `Eject`'s.

The spec's cannot-fail `last > 0` was removed. Not changed: the bin covers the bottom rows of resting plates from 0.32,
so the claws reach behind it (a look choice); the bin's art is stretched when its height is capped at a third of the
body. The fixes are local to the drawing and `Check` (one run field, the carried size), so a second review of them alone
was skipped.

### The tiling origin

The body's art on the render and the plates now tiles from the panel's own fill's corner (`panel:FillRect()`, read once in `Begin`
before any piece's art is laid; it reaches OVERREACH past a docked full bag's screen edge, and a `Panel.Fill` inset moves
it), else the body's top left, as Tempest (next-themes-windshaperskyborne.md §57) does, so on a docked bank the art no
longer jumps where the render hands over to the panel or the plates take over from it (`runProto:art`, measured on the screen). Only tiled art moves: with no tile, `art` keeps
the body's share. The engine's other tiled parts (the wireframe and the bin) tile from the same corner, so they stay on the art they lie
over; none hands over to a rest ornament. A panel without `FillRect`, or with it returning nil, keeps the body's corner.
Covered by `tools/spec/scrap_spec.lua` ("on the bank tiles the render and the plates from where the panel's own fill starts"): both sides,
both phases, the fill's corner off the body's on both sides and above its top, and with no `FillRect` or a nil one; seen
red on the left first, and mutants ignoring the fill's top, using the body's left, or getting only the left wrong each
fail.

### Not done, not known

- **Not seen in game:**
  - the look, the font at the UI scales the pixel rules cover;
  - the cost of a run (160 textures for a full close);
  - the body's art at the hand-off (the render and the plates now tile from the fill's corner, tested; at 256, the panel's
    fill at its file's size, only seen in game);
  - turned quads (bolts, claws, carried plates) drawn by the client's two triangles as the mock says.
- **Per-frame garbage tables** (as the siblings').
- **The shimmer:** 2.5 a second, a quarter of the wireframe's strength (at most 0.14 alpha of a blue ADD layer), under the
  three a second the rules count; it is not covered by any Animation switch (BetterBags' switches name BetterBags'
  parts, not this addon's), so it is kept smooth and shallow instead.
