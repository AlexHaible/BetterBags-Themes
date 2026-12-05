---
paths:
  - "themes/next/Hunt.lua"
  - "themes/next/Maghar.lua"
  - "tools/next_maghar.py"
  - "tools/spec/hunt_spec.lua"
  - "tools/spec/hunt_dump.lua"
---

## 48. The Races - Mag'har Orc theme and its engine (`themes/next/Maghar.lua`, `themes/next/Hunt.lua`)

Asked (the user): "just like we had other snazzy themes in betterbags for glitch, frozen, papercraft, etc, we need to make
another really, really fancy theme for mag'har orcs. do some research on mag'har architecture (nagrand, draenor clan
styles, bone and hide, uncorrupted brown-skinned orc heritage), and make it really glam like the others, with cool open
and close animations (maybe open is wolves howling as the window is stretched on a hide frame, and close is it being torn
down and carried away by a pack of charging wolves?) be super creative here. go nuts."

A new theme, key `RacesMaghar` ("Races - Mag'har Orc"; the classic theme `themes/MagharOrc.lua` is Sonata's, a separate
registry). Its engine is this addon's own, the twenty-third `HeraldHooks.lua` drives through `ns.PanelEngines`. TOC
order: ... Jackpot, Siphon, Avalanche, Hunt, Soar (Races - Zandalari Troll, next-themes-zandalari.md §49), Caravan (Races - Vulpera, next-themes-vulpera.md §50), Tangle (Races - Haranir, next-themes-haranir.md §51), Glaze (Aero Glass, next-themes-aeroglass.md §52), Genie (MacOS - Light, next-themes-macoslight.md §53), Expose (MacOS - Dark, next-themes-macosdark.md §54), Gilt (Art Deco, next-themes-artdeco.md §55), Zephyr (Races - High Order Skyborne, next-themes-highorderskyborne.md §56), Tempest (Races - Windshaper Skyborne, next-themes-windshaperskyborne.md §57), then the hooks; `themes/next/Maghar.lua` after `Highmountain.lua`, in both
TOCs. next-themes-human.md §26 has the family's contract. The hooks needed no code change, only their header comment.
It was built after Highmountain (§47) with every finding of the Troll, Tauren, Goblin, Nightborne and Highmountain bug
reviews as a requirement.

**Kept apart from its neighbours:** Races - Orc (§41) is Orgrimmar: black iron, spikes, timber, red, a war drum, a brown
hide body (0.17, 0.11, 0.08), Metal Mania. Races - Worgen (§31) has the moon, a gas lamp and its own Howl engine. Here
there is no iron, no moon, no fire: bone, hide and sinew, Nagrand's grass and pink sky, frost-blue spirit wolves, a
plum-umber body.

### The look (`themes/next/Maghar.lua`, `tools/next_maghar.py`, `textures/next/Maghar/`)

Per the Warcraft wiki (warcraft.wiki.gg: Mag'har orc, Nagrand, Garadar, Frostwolf clan, Warsong clan, Wolf; read
2026-11-20; the quotes are in the theme's header): the Mag'har kept their brown skin, a shamanistic tribal society;
Nagrand is "Green and yellow grassy plains" under a "Pink-channeled sky", the "Land of Winds"; the Frostwolves bond with
frost wolves; the Warsong wear bone necklaces "inscribed with their personal runes".
- **Not on the pages read:** the shape of their tents or huts, any building material, totems, war paint, a clan
  palette, the heritage armor (its page was missing). The bone-and-hide frame, the sinew lacing, the palette, the emblem
  (a howling wolf's head over a crescent of two tusks in a ring of lashed bone) and both animations are this theme's own.
  No game crest or art is copied, no real people's sacred designs; no hanging banners, cloth, fringe, feathers or skulls.

**At rest** (43 power-of-two RGBA PNGs, seeded, byte-identical reruns):
- **Body:** hide smoked at dusk (`body.png`, 256, plum-umber), a fine grain, faint mottling and chalk scuffs.
- **Inner side:** a bleached bone pole with faint carved runes, lashed with sinew, a small tusk bound at each lashing
  (`frame.png`, `frame_outer.png`). **Top:** a bone lintel, an ochre line, a row of standing bone beads and teeth glinting
  frost-blue (`top.png`, `beads.png`, Pulse). **Bottom:** a bone pole over wind-bent Nagrand grass (`base.png`).
  **Corners:** two bone ends crossing, bound with a sinew knot, each its own drawing lit from the top left, open on two
  sides (not solid plates).
- **By the title:** the emblem (`crest.png`) and a spirit glow pulsing behind it (`glow.png`).
- **In the feather:** Nagrand's pink-channelled sky, a floating island drifting (Bob) with its waterfall glinting
  (`falls_glow.png`; it pulses on the Bob's 7 s period: one piece has one `Period`), a spirit wolf at the foot with its
  outline and eye glowing (`wolf.png`, `wolf_glow.png`, Pulse), tall grass swaying (`grass.png`, Sway). BetterBags'
  `Panel.Snow`: grass seeds, fluff and spirit motes on a strong wind with gusts and streaks (`streak.png`, added beyond
  the design).
- **Small parts:** tabs of smoked hide stitched with sinew rimmed in bone (darker than the design's rawhide, so chalk
  text reads), the chosen one ochre and chalk with a bone bead; buttons of ochre-painted hide, smoked hide rimmed with
  bone, clay red.

**Text:** Macondo (John Vargas Beltran; titles) and Enriqueta SemiBold (FontFuror; sections, tabs), SIL Open Font
License, from google/fonts, in `fonts/maghar` with their licenses. A standard-library `cmap` reader found basic Latin and
every accented letter of the eight Latin locales (œ/Œ, « », ¿ ¡, £, €, curly quotes and dashes) in both; drawn in the
Latin locales only. Rejected for coverage: Arvo (no œ, €), Vollkorn SC (no ^ |), Almendra Display (no À, Ÿ).

### The data (`Panel.Hunt`)

The shipped block is in `themes/next/Maghar.lua` (Open: Reveal {0.72, 0.92}, Away {0.92, 1.1}, Margin 80; Bones, Knots,
Laces, Hide, Wolves, Rings, Wisps. Close: Hide 0.3, Vanish {0.12, 0.3}, Margin 160; Snap, Body, Pack, Scraps, Bones,
Dust). Keys: `ns.Hunt.KEYS`, `OPEN_KEYS`, `BONES_KEYS`, `KNOTS_KEYS`, `LACES_KEYS`, `HIDE_KEYS`, `WOLVES_KEYS`,
`RINGS_KEYS`, `WISPS_KEYS`, `CLOSE_KEYS`, `SNAP_KEYS`, `BODY_KEYS`, `PACK_KEYS`, `SCRAPS_KEYS`, `FALL_KEYS`,
`DUST_KEYS`. **`ns.Hunt:Check(spec, theme)`**, as the siblings': unknown keys, non-tables, ranges, the budget (Reveal by
0.95), PANEL_FADE and FADE_TIME minimums (every eased growth at least PANEL_FADE), order rules (the pack from Vanish's
end, the snap from the body's In), the cost ceilings (wolves, rings and wisps together at most `OPEN_EXTRA`; Lanes at
most 8), and every texture and colour name resolved as the runtime resolves it (the theme, its Parent, else Default).

### The engine (`ns.Hunt`, `themes/next/Hunt.lua`)

Its header comment describes every part; in short:
- **Opening (Stretch):** four bone poles drop into place round the body (Over outside it) in one sweep (inner side up,
  top, outer side down, bottom), each growing from its tail with its knobbly end at the tip, overshooting and landing;
  a sinew knot turns into place at each crossing; laces shoot from holes on the bones to the hide's hem, sagging, then
  taut; the hide (the body's own art, tiled at 256 as `Panel.Fill`, on a mesh of at most 36 cells from shared vertices)
  is pulled from a small slack sheet near the middle to the body's rect, overshooting and springing back (never past its
  laces' holes), its tint from rawhide to white, its edges straight (the hem one quad a side), the slack shown in its art
  and fold shading; two spirit wolves (Size 140, 98 on a small bag) rise at the bottom corners outside the body and lift
  their heads through four frames to howl as the hide springs taut, four rings of spirit-blue sound rising from each
  muzzle; wisps spun off the knots and rings. The panel shows under it over Reveal; frame, laces and hide fade over Away.
- **Closing (Hunt):** the body's art as at most 40 torn pieces (Jitter 0.35), each over a torn rawhide rim
  (`scrap_rim.png`, a VERTICAL gradient lighter at its top: the dark body art cannot be tinted lighter); the frame and
  its knots in over In, each bone where the theme's own rest frame is (`Close.Bones.Sides`, by the panel's size,
  `Full` or `Small` from `panel:IsSmall()`, each side `{ At, Width }`, positive outward: Full INNER 6.5 / 8.5, TOP -14 /
  6, BOTTOM -11.5 / 4 and no OUTER, as a full bag has no outer pole; Small adds OUTER 6.5 / 8.5, TOP -6, BOTTOM -7.5;
  worked out in the spec from Maghar.lua's ornaments and `next_maghar.py`'s coordinates), knots only at the corners the rest art
  has a corner piece (`Close.Bones.Corners`, a list of corners by size: Full `BOTTOMINNER`, Small all four; Check
  refuses an unknown corner), snap cords only on sides with a bone, each hole at least `CORD_MIN` (6, scaled) past its
  frame end, up to half the body (a small bag's top cords were 0 long); `At` clamped as `Over` is, from -min(w, h) / 2
  to Margin less half the bone; the open's bones stay outside the body (on the lintel and base they would
  lie over the hide they stretch, the laces could not pull outward and the hide's overshoot clamp, the bone's offset
  less the hole's, would have no room), so the open cross-fades to the rest frame over Away; laces snap and whip loose as the hide shudders; a pack of six spirit wolves (Size 120 to 160) in
  three lanes charges from the panel's outer side to its inner side, up to Speed, galloping through four frames, each
  seizing pieces in its lane at its jaws (pinned by a corner, trailing, flapping) and fading with them before
  body+Margin; the pieces left tear free after the last wolf and flutter down; the bones topple and drop, knots falling
  with them; dust and torn grass kicked up.
- **Cost:** by construction for any data Check takes, open 99 (20 + 36 + 43), close 160 (2 x 40 + 16 + 8 + 16 + 40);
  most at once in the dump at 458 x 1000, open 96, close 110. Begin about 1.1 to 2.6 ms in desktop Lua 5.1.
- **A gradient by where its corners land:** WoW sets a gradient's colours by vertex slot (VERTICAL: the second colour
  on the top slots, BetterBags `next/panel.lua` paintWash), and `quad()` moves corners between slots (a mirrored panel
  swaps two; a concave piece is renamed). `quad()` reports which corner landed in which slot, and the rim's colours
  come from where those slots are on screen: the higher pair brighter by how far up it is, a piece turned a quarter lit
  evenly, so a turning piece's light never jumps. A pooled texture's gradient is cleared by `take()`'s
  `SetVertexColor`.
- **`quad()`:** its siblings' quad turned a concave quad over to the diagonal it had just left, drawing one triangle
  inside out (seen on the jittered pieces). Hunt's is fixed, with a regression test; the siblings are not changed here.

- **On screen** (found building the next engine, Soar: BetterBags `next/panel.lua` `BodyRect`, line 2435, gives a full
  panel's body the screen's height, flush against its outer edge, so the margin above, below and outside it is off
  screen): every part but the pack moves in the body grown by Margin intersected with the screen (UIParent's rect, in
  `BodyRect`'s units, clipped as drawn so it mirrors; never smaller than the body). On a full bag the four bones sit just
  inside the screen's edges, both howling wolves stand fully on screen on its bottom edge (the outer one just inside the
  body's outer corner) and fade in where they stand instead of rising from below, and the hide has no room to overshoot.
  The pack still sets off from the unclipped Margin: it fades in off screen and charges in. A small bag with room inside
  the screen draws as before. Test: a full bag at screen size, both sides, every texture of both phases on screen but the
  pack wolves (at least half on screen once over the body) and the carried scraps.

### The bug reviews

**First review** (independent; each finding reproduced in throwaway specs and mutants):
1. **The rims lit from the side or below on a panel on the left** (44 of 70 shown; on the right 39 of 32,420 lying and 5
   of 7,968 carried, from concave pieces): the gradient followed the vertex slots, not the screen. Fixed test-first
   (above); the test checks the exact colours against the drawn slots on both sides, concave and turned pieces
   included.
2. **The header said "It draws no gradient".** Rewritten.
3. **Two frames at the close's start:** the close's bones lay 10 outside every side while the rest art's poles sit
   elsewhere (the lintel 11 to 17 inside the top, the base 9.5 to 13.5 inside the bottom, no outer pole on a full bag).
   Fixed with `Sides` (above); an overlay against a rest mockup shows one frame at both sizes.
4. **Two test gaps:** the bones' term of `bound()` and the flap's speed bound were pinned by no test (their mutants
   passed). Each now has its own test.
- Held: a seized scrap does not jump, the hide's overshoot clamp, `quad()`'s concave fix (a fuzz of 21,430 quads),
  `ClearTime` as an upper bound (fuzzed, sampled every 1/240 s).
**Second review** (the fixes alone): the rims on a panel on the left were then lit evenly (a mirrored quad's top slots
are a vertical edge): their corners now go in mirrored about the upright, and the test requires 90% of lying rims lit
from the top on each side and the light changing at most 0.35 of its range a frame; a small bag's top and bottom snap
cords were 0 and 1.5 long (`CORD_MIN`); a knot was drawn over the emblem on a full bag (`Corners`); `Sides` far out of
range passed Check (clamped). Each fixed test-first.
**Seen on the storyboard after the second review:** while the pieces faded in over `Body.In`, every rim showed through
them as a lattice across the bag (in game a flash of a light rawhide grid at every close's start). Each rim now stays
unseen until `In` ends, then comes in over FADE_TIME (by 0.24, before any piece can be seized at Vanish's end, 0.3).
Fixed test-first ("shows no rim through its piece", both sides, both sizes).

**Third review** (the second round's fixes alone): every one holds (both sides 22,311 lying rims lit from the top, none
from below; the flat ones are fluttering pieces turned on their side, lit evenly by design; cords finite and inside the
body grown by Margin down to a body of nothing; corners as the rest art, mirrored; `ClearTime` still an upper bound).
**Left, with why:** `Sides` far out of range (an `At` of 500, clamped to the edge of the body grown by Margin, or a
`Width` of 400 on a 400 x 600 body) leaves a bone no room to fall, so it fades in place over 0.24 s instead of
toppling. Only odd data reaches it (the shipped `Sides` topple); nothing is cut or left behind. A theme without
`Corners` gets a knot at every crossing, on a full bag one over the emblem.
- Two mutants are now equivalent and survive: the rim's corners passed in the other order (the gradient is read from
  where they land), and the siblings' rename in `quad()` (it picks the same diagonal and the flip after fixes it).

**The tiling origin** (found by the Windshaper review, §57; fixed test-first, the test seen red on the left): Hunt's
body art (the hide's mesh, the torn body's cells) was tiled from the body's top left (its screen left on a mirrored
panel), while BetterBags tiles `Panel.Fill` from the fill's own corner (`panel:FillRect()`: OVERREACH past a docked full
bag's screen edge, moved by a Fill inset), so the bank's art jumped at the hand-overs. `runProto:art` now tiles from the
fill's corner (else the body's: no `FillRect`, or none yet), as Tempest does, so a docked bank's art no longer jumps.
Test: `tools/spec/hunt_spec.lua` "the bank's fill": every shown piece with the body's art, at rest, on a full bag on
both sides, both phases, the fill's corner off the body's on both sides and below its top; ignoring the fill's top,
using the body's left, or keeping the old mirrored sum on the LEFT each fails it (seen red).

### Coverage

- `tools/spec/hunt_spec.lua` (78): Check; the bones, knots, laces, hide (mesh never folding, tiled both sides, every
  vertex home, speed bounded), hem, wolves, rings, wisps; Reveal, Away, linger, ClearTime; the snap, pieces and rims,
  pack, scraps, bones and dust; mirroring; odd data; frame tests at 1/60 and 1/30 s for every part and Draw's return;
  cost and Begin's time. Written first and seen failing. 26 mutants, one per review requirement, each killed by its own
  test (three first survived and led to tests).
- `tools/spec/herald_hooks_spec.lua`: Hunt through the hooks (115 in all; Check clean, opens in place and says it has shown at
  Reveal's end, closes in place, hides at Hide, lingers alone).
- Storyboards from the real engine and art (`tools/spec/hunt_dump.lua`): full and small, open and close.
- **Not seen in game.**
