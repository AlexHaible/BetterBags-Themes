---
paths:
  - "themes/next/Zephyr.lua"
  - "themes/next/HighOrderSkyborne.lua"
  - "tools/next_highorderskyborne.py"
  - "tools/spec/zephyr_spec.lua"
  - "tools/spec/zephyr_dump.lua"
---

## 56. The Races - High Order Skyborne theme and its engine (`themes/next/HighOrderSkyborne.lua`, `themes/next/Zephyr.lua`)

Asked (the user): "make another really, really fancy theme for high order skyborne. do some research on high order
skyborne architecture and visual style (how they differ from windshaper skyborne, their colors, sigils, and the more
structured, disciplined side of skyborne culture), and make it really glam like the others, with cool open and close
animations (maybe open is the window descending through parting clouds in a precise, symmetrical formation with gleaming
sigils locking into place, and close is it folding up like ceremonial wings and ascending in a clean, regal column of
light and wind?) it should feel like a sibling to the windshaper skyborne theme: shared sky/feather/cloud DNA, but
clearly the orderly, formal version."

A new Next theme, key `RacesHighOrderSkyborne` ("Races - High Order Skyborne"); the classic `themes/HighOrderSkyborne.lua`
(Sonata, same key) is a separate registry, and Races - Dynamic picks the classic one by race ID 95. One new engine for
both phases, named for what both Skyborne share: `themes/next/Zephyr.lua` (`ns.Zephyr`, `Panel.Zephyr`, layer DIALOG
level 71, appended to `ns.PanelEngines`). Every look, count and time is data. (It was meant for a Next Windshaper too;
the Windshaper's gathering and cyclone could not be said in its parts, so Races - Windshaper Skyborne has its own engine,
`Tempest.lua`, §57.) TOC order: ... Expose, Gilt, Zephyr, then the hooks; `themes/next/HighOrderSkyborne.lua` after
`ArtDeco.lua`, in both TOCs.

### The Skyborne family (what Races - Windshaper Skyborne follows, §57)

This theme defines the family's Next DNA, in its generator (`tools/next_highorderskyborne.py`) and its header. The
Windshaper generator (`tools/next_windshaperskyborne.py`) imports these helpers from it (`cloud_bank`, `Feather`, the
sigil strokes, the PNG writer and checks); arguments added for it default to High Order's drawing, and High Order's art
must stay byte-identical when they change:
- **Clouds:** soft layered billows lit from above (`cloud_bank`), so the art reads the same turned over.
- **Feathers:** long tapering feathers with a central quill and fine barbs (`Feather`).
- **The wind sigil:** a curl sweeping into an S-shaped gust, the classic trace's two tapered strokes (widened 1.3).
- **The frame:** window.png, a 9-slice of Slice 24 drawn 16 out of the body and 8 in, round sigil medallions in its
  corner slices (centres 4 out of the body's corner, radius 10.5; sigil.png drawn 28 across coincides).
- **High Order is the formal side:** strict bilateral symmetry, true arcs, feathers in even ranks, ivory marble, gold,
  arcane violet. The Windshaper is the free side: asymmetric gusts, loose feathers, cerulean and silver, storm and
  lightning, and its own engine (`Tempest.lua`, §57).

### The look (`themes/next/HighOrderSkyborne.lua`, `tools/next_highorderskyborne.py`, `textures/next/HighOrderSkyborne/`)

Sources (read 2026-11-27; quotes in the theme's header): Blizzard's "WoW: Forever Meet the New Skyborne" and the Warcraft
Wiki's "Skyborne", "Zephras Isle" and "High Order Apprentice". They say the High Order is "made up of the descendants of
the ancient Highborne scholars of Eldre'Thalas" who "pursue the arcane legacy of their ancestors"; the Windshapers
"embrace elemental traditions"; ley lines are what "the High Order regarded as valuable sources of arcane energy and the
Windshapers considered scars upon the land"; "the anchor pylons both suspended Zephras in Skywall".
- **Not in the sources:** any faction colour, sigil, banner or architecture. The palette and the wind sigil come from
  this addon's classic High Order theme; the ley-line lattice, the pylon and both animations are this theme's own reading.
  Every drawing is the addon's own; no game file is copied.
- **The look:** a deep twilight-indigo body (opaque) with a faint violet ley-line lattice; an ivory marble band between
  gold rails with a violet enamel line, wind-sigil medallions at the corners and small gold wings along the bands (winged
  violet crystals at the middle of a full bag's top and bottom); a winged cerulean shield crest with a violet pylon
  crystal pulsing (TOPINNER, its middle 64 from the inner edge on a small bag, 229 on a full one, as Art Deco's crown,
  §55); a marble anchor pylon in the feather with ley lines and drifting clouds; falling motes. The corner sigil
  overlays use `Mirror = false`, so the S stays upright on the bank.
- **Fonts:** Cinzel Decorative Bold (`fonts/lightforged`) for titles, Marcellus (`fonts/draenei`) for sections and tabs,
  used by path; both Latin only. No other theme pairs them.

### Open (the Descent)

Two banks of cloud (cloud.png rows at their own aspect, stacked, mirror images) cover the body's place and part like
curtains, thinning and fading before the room's edge: the declared part lit before its part exists. The window (the body
lattice in Chrome with its studs) comes straight down `Drop` into place (a full bag, with no room above, a `Short` way),
eased, landing exactly. Then four sigils (two on a full bag: corners only where a band is) fly in a mirrored formation
on true arcs and lock onto the corner medallions with a ring and a glint, a violet ley line traces the frame from its
top middle down both sides, and the crest settles with its crystal flashing. Sigils, ley and crest start at the
descent's end (Check), so nothing rides the descent. A piece the screen's edge cuts fades over FADE_TIME as it crosses
it. The panel shows under it over Reveal; the engine's parts fade over Away.

### Close (the Ascension)

The family's pattern: the engine's Sheet (with every rest piece and the crest) fades in over the panel, the panel
vanishes under it, then the window's halves fold toward its vertical middle in true perspective (`Fold.Angle` 66,
trapezoids sharing corners, shaded by vertex slots, light not mirrored) as two ceremonial wings unfold over them (no
taller than twice their width: on a full bag they cloak the column's middle). The folded column rises (`Ascend`), a
column of light stands and fades, wind streaks rise in symmetric pairs, feathers shed in mirrored pairs drift down, motes
rise. Every part is drawn at the panel's strength as the close began.

### Shipped numbers

Open: Reveal {0.72, 0.88}, Away {0.88, 1.06}, Margin 120; Clouds Alpha 0.95, Rows 14, Thin 0.35, Time {0, 0.5};
Descent Columns 3, Drop 100, Short 40, Time {0.04, 0.4}; Sigils Size 28, Reach 90, Sweep 70, Stagger 0.08, Life 0.3,
Time {0.4, 0.7}; Ley Width 10, Time {0.4, 0.88}; Crest Size 96, Rise 24, Time {0.4, 0.58} (its crystal flash full by 0.7, before Reveal).
Close: Hide 0.27, Vanish {0.12, 0.27}, Margin 160; Sheet In {0, 0.12}; Crest Time {0.27, 0.45}; Fold Columns 4, Angle
66, Time {0.27, 0.66}; Ascend Rise 600, Short 60, Time {0.66, 1.3}; Beam Alpha 0.8, Width 90, Time {0.55, 1.45};
Streaks Count 6, Length 220, Rise 520, Time {0.6, 1.4}; Feathers Count 3, Size 44, Time {0.6, 1.5}; Motes Count 6, Time
{0.6, 1.5}. Most textures at once (458 x 1000): open 58 (ceiling 93), close 119 (ceiling 153).

### Coverage

`tools/spec/zephyr_spec.lua` (written red first; loads `themes/next/HighOrderSkyborne.lua` as shipped, BetterBags'
`sonataNext:Check` included): Check, the clouds' symmetry and fade, the descent's lattice and landing, the sigils'
formation and lock on the medallions, the ley line, the crest's hand-off at widths and sizes on both sides, the fold's
perspective and seams, the wings, the ascent, beam, streaks, feathers and motes, the crest lights' hand-over, joint speed caps, frame steps at 1/60
and 1/30 s, the room on screen edges, odd data, Release and pools, the cost and Begin's time. 82 mutants, 81 caught (the
survivor's change is hidden by the ring's own alpha ramp). `herald_hooks_spec.lua` drives Zephyr through the hooks.

### The independent review (reproduced; fixed test-first, each test seen red)

1. **A small bag's crest glow doubled over the world through Reveal:** the engine's ADD halo stayed full while the
   panel's own pulsing glow came in under it. Where the crest stands over the world, its glow and crystal flash now
   give way over Reveal. Art Deco's Gilt had the same flaw in its open (§55).
2. **A full bag's lock glints flashed about 36 units off their sigils:** the inner corners' medallions sit just past
   the screen's edge, and the glint was pulled inside the room by its turned size. It is now centred on the ring, drawn
   upright and cut by the screen where it cannot turn.
3. Test gaps closed: each ley piece lit at its path's start, a ley line lit into Away fading with it, streaks never cut
   at the room's top, the wing tips' speed, the close's crystal shine on a full bag's first frame, an off-centre crystal
   on the left, pieces under the screen's bottom (`piece.off`); pooled textures now handed out reset; dead returns
   removed.

The review of the fixes (reproduced; fixed test-first): no visible bug, but a small bag's crystal flash, held over
Reveal, never passed half strength, so the crest now lands earlier (Time {0.4, 0.58}) and flashes fully before Reveal;
the crest spark at the screen's top was pulled into the room away from its crystal, and now stays on it (turned only
where it fits, else upright and cut by the screen; never shown when the crystal is off the screen). Surviving mutants (a
glint that never turns, the turn check's half diagonal, an upright glint's art flipped, a full bag's halo held) each now
have a test. 86 tests.

**The tiling origin** (found by the Windshaper review, §57; fixed test-first, the test seen red on the left): the body's art was tiled from the body's top left, while BetterBags tiles `Panel.Fill` from the fill's own corner (`panel:FillRect()`, OVERREACH past a docked full bag's screen edge on the LEFT), so the bank's art jumped at the hand-offs. `runProto:art` now tiles from the fill's corner (else the body's), as Tempest does; a test checks every body-art piece on a docked full bag, both sides, both phases. Its review found no visible bug; the test's fill corner was moved off the body's on both sides and above its top, so a run ignoring the fill's top or getting only the right wrong fails (each mutant seen red). 87 tests.

### Left

- Not seen in game.
- The close's crest light uses the middles of the rest pulses: it may step slightly as the panel vanishes (as Gilt).
- On a small bag with little room on its outer side, the sigils start close to their corners and barely travel.
- No fixed-screen-point probe on the clouds or the beam: their soft edges are in the art, which a vertex-alpha probe
  cannot see.
- The feather's clouds are a full-height tiled span drifting up (`Motion.Scroll` only works on tiled spans), not a
  cluster at the pylon's foot; a small bag has no winged side crystals (ornaments cannot centre a piece on a band the
  player sizes).
- Out of scope, noted by the review: HeraldHooks releases the other phase's run in one frame when a bag is closed
  mid-open or reopened mid-close, so its parts vanish at once (every engine).
