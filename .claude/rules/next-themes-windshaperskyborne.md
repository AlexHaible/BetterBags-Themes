---
paths:
  - "themes/next/Tempest.lua"
  - "themes/next/WindshaperSkyborne.lua"
  - "tools/next_windshaperskyborne.py"
  - "tools/spec/tempest_spec.lua"
  - "tools/spec/tempest_dump.lua"
---

## 57. The Races - Windshaper Skyborne theme and its engine (`themes/next/WindshaperSkyborne.lua`, `themes/next/Tempest.lua`)

Asked (the user): "we need to make another really, really fancy theme for windshaper skyborne. do some research on
windshaper skyborne architecture and visual style (how they differ from high order skyborne, their colors, markings, and
the wilder, more elemental side of skyborne culture), and make it really glam like the others, with cool open and close
animations (maybe open is a gust of wind whipping scattered feathers and clouds together into the window, and close is a
howling cyclone tearing it apart and flinging the pieces off into a storm?) it should feel like a sibling to the high
order skyborne theme: shared sky/feather/cloud DNA, but clearly the untamed, stormy version."

A new Next theme, key `RacesWindshaperSkyborne` ("Races - Windshaper Skyborne"); the classic `themes/WindshaperSkyborne.lua`
(Sonata, same key) is a separate registry. One new engine for both phases: `themes/next/Tempest.lua` (`ns.Tempest`,
`Panel.Tempest`, layer DIALOG level 73, appended to `ns.PanelEngines` after Zephyr). Zephyr (§56) was meant to serve a
Windshaper too, but gathering scattered pieces and a cyclone cannot be said in its parts (parting banks, a straight
descent, a formation, a fold, a straight ascent), so Tempest is its own engine. TOC order: ... Gilt, Zephyr, Tempest,
then the hooks; `themes/next/WindshaperSkyborne.lua` after `HighOrderSkyborne.lua`, in both TOCs.

### The family (§56) and what is shared

The sibling follows §56's Skyborne family: the same window.png geometry (Slice 24, 16 out and 8 in, corner medallions
centred 4 out of the body's corner, radius 10.5, sigil.png drawn 28 across), the same crest placement (TOPINNER, middle 64
from the inner edge on a small bag, 229 on a full one), and the same drawing: `tools/next_windshaperskyborne.py` imports
High Order's helpers (`cloud_bank`, `Feather`, the sigil strokes, `paint`, the frame outline, the PNG writer and checks)
from `tools/next_highorderskyborne.py`. Arguments added there for the Windshaper default to High Order's drawing
(`paint(shader=None)`, `Feather(quill=("gold", 0.08))`, `cloud_bank(colors, rough=0.08, squash=0.8, soft=1.4)`); High
Order's 27 PNGs were checked byte-identical (md5) after the change. Any later change to those helpers must keep both.
Windshaper is the free side: everything blows one way (clockwise round the frame, the theme's one rotation), loose
feathers at odd angles, torn storm clouds, cerulean and silver, the windstone's pale cyan, lightning; no ley lines.

### The look (`themes/next/WindshaperSkyborne.lua`, `tools/next_windshaperskyborne.py`, `textures/next/WindshaperSkyborne/`)

Sources (read 2026-11-28; quotes in the theme's header): Blizzard's "WoW: Forever Meet the New Skyborne" and the Warcraft
Wiki's "Skyborne". They give the Windshapers' descent ("the first shen'dorei high elves to receive the wind spirits' gift
of elemental skysight"), their shamans as "the spiritual leaders of the Skyborne", that they "trusted the spirits", that
ley lines are to them "scars upon the land", and the Shen'dar standing stones, "a sacred site of elemental magic".
- **Not in the sources:** any Windshaper faction colour, heraldry, marking or architecture (Icy Veins refused the
  fetch; only verbatim text read is quoted). The palette and the wind sigil come from the classic Windshaper theme; the
  standing stone, the storm, the windstones, the lightning and both animations are this theme's own reading.
- **The look:** a deep storm-slate body (opaque) with faint swirling currents; a cerulean enamel band between silver
  rails, silver curls blowing one way round it (tiled spans, `current_*.png`: the band's edge slices are stretched, so
  the curls cannot live in window.png), corner medallions with glowing windstones, caught feathers, a windstone mount
  (placed by fixed X: the full bag's bottom middle, under the crest on small bags); the crest (the classic one redrawn,
  plumes streaming downwind, deliberately asymmetric, its windstone pulsing); in the feather a leaning standing stone
  with its windstone, wisps spiralling up, clouds rising (`Motion.Scroll` repeats only along a side span, so they rise
  rather than scud; small bags have no feather pieces).
- **Fonts:** Uncial Antiqua (`fonts/voidelf`) for titles, Tenor Sans (`fonts/earthen`) for sections and tabs, used by
  path; no other theme pairs them; every accented letter of the eight Latin locales present.

### Open (the Gathering)

Gust ribbons curl in over the body's place from t = 0 (the declared exception: the only part lit before its part
exists). The window's own cells (the body art tiled from the panel's fill origin, `panel:FillRect()`, as BetterBags'
shatter maps it; the body's corner without one) start scattered round the body, fade in by time, and spiral in on the
theme's one rotation, turning at most half a turn (`TURN_MOST`) to upright, landing exactly with no seams; feathers and
wisps whirl in and dissipate. A gust light runs once round the frame the way the current flows, lighting the Chrome
(spans and studs as the rest draws them), each banded corner's windstone flaring as it passes; the crest swoops in on a
curling arc, its windstone flashing. The panel shows over Reveal; the engine's parts fade over Away. Each kind has its
own sublevel in the rest's order (span 2, rest pieces 3, their lights 4, crest 5, spark OVERLAY).

### Close (the Cyclone)

The family's pattern: the Sheet (cells, Chrome spans and studs, the crest) fades in over the panel, which vanishes under
it; only then does anything move. Torn storm clouds roll across the room's top; lightning strikes (each flash ramped
over at least FADE_TIME, the bolt inside the room); a funnel of stacked rings (swirl.png scrolled sideways, REPEAT)
spins up over the body's middle, its axis swaying, then thins. The cells, Chrome pieces and crest are torn off, lifted
into an orbit round the axis, tumbling, then flung out on tangents (a `Kick` outward and up, eased in over KICK_EASE
0.08 s) toward where the room has space: both sides on a small bag (each piece toward its own side), the inner side on a
full bag. A piece the room's edge holds is blown off flat. Each piece's fade begins only once its middle has passed the
body's side (`outAt`) and lasts the larger of FADE_TIME and TEAR_FADE of its flight; the planner tries a full orbit,
flat at full strength, weaker orbits, flat at half, then still. The crest's halo and shine ride the torn crest; the
shine follows the Sheet's alpha (the panel's own glint is under the engine's opaque crest), the halo over the world
waits for Vanish. Rain slants with the wind; feathers and debris whip round. Sublevels: span 2, pieces 3, lights 4,
crest 5, shine 6. `Check` requires `Close.Sheet` whenever a Close is given.

### Shipped numbers

Open: Reveal {0.72, 0.88}, Away {0.88, 1.06}, Margin 140; Gust Count 3, Turns 1.2, Time {0, 0.45}; Pieces Columns 3,
Turns 0.6, Radius 0.8, Spin 200, Flip 60, Stagger 0.16, Time {0.04, 0.6}; Feathers Count 4, Time {0.02, 0.6}; Wisps
Count 4, Time {0, 0.62}; Chrome light Time {0.2, 0.66}; Crest Time {0.38, 0.58}.
Close: Hide 0.27, Vanish {0.12, 0.27}, Margin 320; Sheet In {0, 0.12}, Columns 4; Storm Count 6, Size 340, Time {0.27,
1.5}; Bolts Count 3, Time {0.36, 1.3}; Funnel Count 10, Height 72, Spin 1.6, Time {0.27, 1.42}; Tear Rise 160, Spin 280,
Tumble 380, Orbit 3.5, Fling 3000, Kick 400, Stagger 0.3, Time {0.3, 1.45}; Rain Count 20, Time {0.3, 1.45}; Feathers
Count 4, Time {0.3, 1.5}; Debris Count 8, Time {0.3, 1.5}. Most textures at once (458 x 1000): open 75, close 92.
Begin about 1.8 ms (open) and 2.4 ms (close) alone.

### Coverage

`tools/spec/tempest_spec.lua` (written red first; loads `themes/next/WindshaperSkyborne.lua` as shipped, BetterBags'
`sonataNext:Check` included): Check, the gust, the cells landing exactly from the fill's origin on both sides, feathers
and wisps, the frame light and flares only on banded corners, the crest at widths and sizes on both sides and its lights
over Reveal, the close's sheet and crest lights, storm, bolts, funnel, the tear (flung pieces past the body's edge at full
strength before fading, pieces at the room's edge blown off flat, no speed jump at the fling), rain, feathers, debris,
speed caps, frame steps at 1/60 and 1/30 s, the room on screen edges, odd data, Release and pools, the cost and Begin's
time (asserted under 4 ms: machine-dependent). Every mutant of the tests' claims was caught. `herald_hooks_spec.lua`
drives Tempest through the hooks.

### The reviews

Four independent reviews, each finding reproduced and fixed test-first (each test seen red):
1. **The fling** (review 1): the planner's last, flat pass ran at the shrunken strength of seven failed passes, so on a
   full bag 11 to 14 of 56 pieces (top and bottom rows, inner bands) hung still for about 0.8 s and faded inside the
   window. Now the flat pass is tried at full strength first, a pass counts only if the piece's middle passes the body's
   side in time, and the fling test requires every non-still piece past the body's edge at full strength before its
   fade. The throw (`Kick`) now eases in instead of jumping the speed in one frame.
2. **The rest** (review 2): a small bag's crest windstone blinked dark at the close's start (the engine's opaque crest
   covered the panel's glint while its own shine waited for Vanish); the crest's lights stayed where it rested as it
   was torn away; parts that overlap at rest shared a sublevel in the engine (now one per kind, in the rest's order);
   `Check` passed a Close without a Sheet, which drew nothing (now required); the header described the frame light's
   path wrongly; and the cells tiled from the body's left while BetterBags tiles `Panel.Fill` from the fill's own corner
   (`panel:FillRect()`, OVERREACH past a docked full bag's screen edge on the LEFT), so a docked bank's art would jump at
   the hand-offs. Zephyr and Gilt tiled from the body's corner too; both now tile from the fill's (§56, §55).
3. **The fixes** (review 3): the torn crest dropped under its own halo and the untorn frame on small bags (torn pieces
   now always rank over every untorn one, the crest's lights follow its layer); the crest's lights faded while it still
   flew lit (they now take its strength); pieces already outside the window when flung faded almost in place (each now
   flies at least FADE_TIME at full strength before fading); a tie between a torn band and the mount's windstone.
4. **Those fixes** (review 4): the lights now dim with the crest's facing (dark edge-on and on its back); the torn crest
   has a level no other torn piece shares; the cut-light path (a crest whose lights the screen's top cuts) has a test.
Close sublevels after these: untorn cell -8, frame -7, glow -6, span -5, rest piece -4, its light -3, crest -2, shine
-1; torn behind the funnel 0, torn crest behind 1, funnel rings 2, torn in front 3, torn crest in front 4, debris and
feathers 6, bolts 7; OVERLAY clouds -1, bolts' light 0, rain 1. A torn piece behind the funnel draws over untorn sheet
still in front of it (by design: never a pop).

### Left

- Not seen in game.
- Whether the client's fill tiling is in the panel's own scaled units (if so, every engine's `Tile` should scale with
  Bag Scale, this one's included).
- The tiling origin's untiled path: Tempest, Zephyr, Gilt and 17 engines fixed later (Avalanche, Caravan, Expose,
  Genie, Glaze, Grave, Hex, Howl, Hunt, Jackpot, Rift, Siphon, Soar, Stampede, Sunfire, Tangle, Wardrum) measure from
  the fill's corner even when a part has no Tile (stretched art), while Beacon, Brush, Chisel, Hatch, Magma, Scrap and
  Tide keep the body's share there. Left: every shipped body-art part sets Tile, so no player sees it; no test covers
  the untiled path with a fill rect.
- Out of scope, noted by the review: HeraldHooks releases the other phase's run in one frame when a bag is closed
  mid-open or reopened mid-close, so its parts vanish at once (every engine).
