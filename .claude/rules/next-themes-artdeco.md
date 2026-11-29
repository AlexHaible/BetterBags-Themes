---
paths:
  - "themes/next/Gilt.lua"
  - "themes/next/ArtDeco.lua"
  - "tools/next_artdeco.py"
  - "tools/spec/gilt_spec.lua"
  - "tools/spec/gilt_dump.lua"
---

## 55. The Art Deco theme and its engine (`themes/next/ArtDeco.lua`, `themes/next/Gilt.lua`)

Asked (the user): "just like we had other snazzy themes in betterbags for glitch, frozen, papercraft, etc, we need to
make another really, really fancy theme for art deco. do some research on art deco architecture and design (chrysler
building, gatsby-era geometry, sunbursts, stepped ziggurat shapes, gold and black lacquer, chevrons, fan motifs), and
make it really glam like the others, with cool open and close animations (maybe open is gold sunburst rays fanning out
and the frame stepping up like a skyscraper crown, and close is the gilded panels folding in like elevator doors and the
whole thing sinking away in a shimmer of champagne bubbles?) be super creative here. go nuts."

A new Next theme, key `ArtDeco` ("Art Deco"); the classic `themes/ArtDeco.lua` (Sonata, Name `ThemesArtDeco`) is a
separate registry, and only its font (Poiret One) is shared. One new engine for both phases:
`themes/next/Gilt.lua` (`ns.Gilt`, `Panel.Gilt`, layer DIALOG level 69, appended to `ns.PanelEngines`). TOC order:
... Glaze, Genie, Expose, Gilt, then the hooks; `themes/next/ArtDeco.lua` after `MacOSDark.lua`, in both TOCs.

### The look (`themes/next/ArtDeco.lua`, `tools/next_artdeco.py`, `textures/next/ArtDeco/`)

Sources (read 2026-11-24; quotes in the theme's header): Wikipedia's "Art Deco", "Chrysler Building" and "Sunburst".
They say: "geometric designs, chevrons, zigzags, and stylized bouquets of flowers"; "the same principles of symmetry and
geometric forms"; "rare and expensive materials such as ebony and ivory"; "ivory, onyx, alabaster, and gold leaf"; the
crown "Composed of seven radiating terraced arches", "ribbed and riveted in a radiating sunburst pattern"; lobby bands
"designed as inverted chevrons"; elevator doors "designed in a lotus pattern"; "Traditional sunburst motifs usually show
the rays tapering as they extend further from the centre."; "Sometimes part of a sunburst, a semicircular or
semi-elliptical shape, is used."
- **Not in the sources:** black lacquer as a colour, jade, any Deco typography, any colour value. The gold-on-black
  palette and both animations are the theme's own. No likeness of any real building: the crown is generic (five stepped
  tiers of fanned arcs, mixed window shapes), and no "Chrysler", "Gatsby" or "Nirosta" appears in art, strings or
  palette keys (stainless silver is `Steel`). The header leaves out every quote naming the building or its steel.
- **The look:** a deep black lacquer body (opaque, §52-§54) with a faint gold fan and chevron lattice; a double gold
  frame (window.png, 9-slice 24, each band 16 out of the body and 8 in) with stepped ziggurat corners and chevron studs;
  a skyscraper-crown crest with a semicircular gold sunburst behind it, pulsing; chevron bands under the tabs, a gold fan
  medallion in the feather; gold dust falling (Snow). Text contrast on the lacquer: Text 16:1, TextSoft 11:1, Muted
  7.7:1, Gold 9:1.
- **Font:** `fonts/PoiretOne-Regular.ttf` (Latin and Cyrillic: the 8 Latin locales and ruRU) for titles, sections, tabs
  and dialog titles only; it is hairline-thin and does not read at 12, so small text uses the client font.
- **The crest's place.** BetterBags' ornaments cannot centre a fixed-size piece (`next/ornaments.lua`: TOP and BOTTOM
  are stretched bands), so the crest is TOPINNER. A full bag is always 458 across, so its crown's middle is 229 from the
  inner edge, its base 100 below the top (the whole crown on screen). A small bag is sized by the player down to its
  MinWidth (`next/panel.lua` `panelProto:MinWidth`), so its crown's middle is 64 from the inner edge, its base 6 above
  the top, where it stays on the frame at any width. `crest(sizes, base, mid)` in the theme; the engine's `Crown.Small`
  and `Crown.Full` hold the same numbers, and a test checks the crown, fan and glow at several widths on both sides.
- Full header: SearchTop 108, ContentTop 148 (the crown stands between the title and the buttons; a bank or vendor with
  six or more header buttons may reach it).

### Open (the Crown: a sunburst fanning out, the bag stepping up into a skyscraper crown)

Gold rays (`ray.png`, ADD, vertex-offset quads pivoting at their root) fan open from folded upright to a semicircle
from the crown's base, staggered from the middle out, shortened (never cut) at the room's edge; the rays are the one
deliberate part lit before its part exists (as Expose's veil). The body lattice (tiled as Panel.Fill) is revealed as a
ziggurat: each cell fades in by time on the body's exact grid (no per-cell motion: a moving cell opens seams), its time
by its row from the bottom plus `Lag` times its column's distance from the middle, so a stepped tower climbs and widens;
a gold `Step` trim rides each tier's top. The frame (Chrome, with its studs) traces in; then the crown rises onto its
crest with a halo and a spark on the spire (Check orders the crown from the frame's end: on a small bag it stands on the
top band); glints twinkle at the frame's corners, only on sides with a band (a full bag's outer
side has none: two glints there; at most 4). The panel shows under it over Reveal; the engine's parts fade
over Away.

### Close (the Elevator: gilded doors glide shut, the car sinks in champagne)

The family's pattern (Genie, Glaze): the engine's Sheet (the body lattice in Chrome, with the crest) fades in over the
panel, the panel vanishes under it (Vanish), and only then (Check: Doors start no earlier than Vanish's end) do two door
leaves (doorfill lattice, a stile at each leading edge, a fan half each) slide in from the jambs as pocket doors
(texcoords cropped, never stretched), meeting exactly at the middle, the fan halves joining; a seam glow flashes as they
meet (Check: no earlier than half FADE_TIME before the doors' end). The floor dial fades in above the doors and its needle
sweeps down; the car (doors, frame, studs, dial) sinks `Depth` and fades by time (on a full bag, or one at the screen's
bottom, there is no room below and it fades in place); champagne bubbles rise from the car with a wobble, growing,
shimmering with sparks, fading by time. Every part is drawn at the panel's strength as the close began.

### Shipped numbers

Open: Reveal {0.72, 0.88}, Away {0.88, 1.06}, Margin 120; Rays Count 13, Spread 180, Length 150, Width 30, Alpha 0.7,
Time {0, 0.4}; Rise Columns 5, Lag 2, Time {0.06, 0.5}; Step Height 10; Chrome Time {0.3, 0.5}; Crown Size 96, Small
{X 64, Y 6}, Full {X 229, Y -100}, Time {0.5, 0.72}; Glint Count 4, Size 26, Life {0.24, 0.3}, Time {0.72, 1.02}.
Close: Hide 0.27, Vanish {0.12, 0.27}, Margin 160; Sheet In {0, 0.12}; Crown Time {0.42, 0.6}; Doors Width 12, Size 96,
Time {0.27, 0.62}; Seam Alpha 0.9, Width 24, Time {0.58, 0.84}; Dial Size 110, Sweep 150, Small Y 16, Full Y -60, Time
{0.5, 1.2}; Sink Depth 140, Time {0.75, 1.4}; Bubbles Count 32, Size 22, Life {0.45, 0.7}, Rise 220, Wobble 6, Time
{0.6, 1.5}. Most textures at once (458 x 1000): open 71 (ceiling 96), close 48 (ceiling 67).

### Coverage

`tools/spec/gilt_spec.lua` (written red first; loads `themes/next/ArtDeco.lua` as shipped): Check, the rays, the
ziggurat's grid and times, the crown's hand-off at widths and sizes on both sides, the doors meeting cropped, the seam,
the dial, the sink and bubbles, joint speed caps (needle with the sink, the crown's drop, the bubbles' rise and wobble),
frame steps at 1/60 and 1/30 s, the room on screen edges, odd data, Release and pools, the cost and Begin's time.
`herald_hooks_spec.lua` drives Gilt through the hooks (open, close, a close while the open lingers, a reopen mid-close,
the bank mirrored).

### The independent review (reproduced; fixed test-first, each test seen red)

1. **Bubbles ignored the panel's strength** at the close's start (a part-shown bag closed): champagne brighter than the
   car. Now at the run's strength; the strength test checks every shown texture.
2. **The crest halo did not turn over on a left panel** while the rest glow ornament did (glow.png is not symmetric):
   it cross-faded into its own mirror. Now drawn through the crown's rect, as the fan is, in both phases.
3. **A full bag's glints twinkled at the screen-edge corners**, where its frame has no outer band. Glints now go only at
   banded corners, their count capped by the spots.
4. **The seam glowed over the bare sheet before the leaves met** (Seam from 0.5). Now from 0.58; Check orders it.
5. **The rest frame's studs faded out under the engine's frame** at the close's start (and showed only at Reveal in the
   open). The engine's Chrome now draws them (`Chrome.Studs`) at the ornaments' places.
6. Test gaps closed: the frame and doors at the run's strength, the sheet sinking with the car, a small crest's light
   cross-faded with Vanish, the bubbles growing. A dead line was removed.

The review of the fixes (reproduced; fixed test-first):
1. **A full bag's glint sat on the crown's spire spark** (the top-middle spot). Glints are now at frame corners only;
   a test keeps every glint clear of the spark at both sizes and sides.
2. **Check still allowed a seam lit over a 42-unit gap** (start exactly FADE_TIME before the doors' end); the rule is
   now half FADE_TIME.
3. **Stud data gaps:** a list with holes (only the first drawn) is refused; studs honour `Chrome.Mirror = false` as the
   frame does; the Small/Full fallback works both ways. Surviving mutants (a missing Point/X/Y, the trace's direction,
   size at another scale, the fallback, the flip on the left, a string key, the glint cap) each now have a test.

A later review of the sibling Zephyr engine (§56) found one flaw Gilt shared, fixed test-first: **a small bag's crest
lights doubled over the world through Reveal** (the engine's ADD halo, arch light, rays and spire spark stayed full while
the panel's own crest came in under them). Where the crown stands over the world they now give way over Reveal
(`runProto:handAt`), as the close cross-fades with Vanish; a full bag's spire spark now fades with Away (the open's clear
time 1.06, not 1.08).

**The tiling origin** (found by the Windshaper review, §57; fixed test-first, the test seen red on the left): the body's art (the rise's cells, the sheet) was tiled from the body's top left, while BetterBags tiles `Panel.Fill` from the fill's own corner (`panel:FillRect()`, OVERREACH past a docked full bag's screen edge on the LEFT), so the bank's art jumped at the hand-offs. `runProto:art` now tiles from the fill's corner (else the body's), as Tempest does; a test checks every body-art piece on a docked full bag, both sides, both phases. Its review found no visible bug; the test's fill corner was moved off the body's on both sides and above its top, so a run ignoring the fill's top or getting only the right wrong fails (each mutant seen red).

### Left

- Not seen in game.
- The tiling origin is fixed here (above); Glaze, Genie, Expose and other engines still tile from the body's edge
  (not changed: out of this theme's scope).
- The engine draws on fractional positions and the rest ornaments are snapped to whole pixels, so a sub-pixel step
  may show at the hand-off at scales other than 1 (as in the sibling engines).
- Telescoping door leaves were not built.
- The close draws the crest's sunburst and glow at engine-constant strengths: they cannot follow the rest crest's
  Pulse phase, so the light may step slightly as the panel vanishes.
- The lattices take Tile unscaled, as Glaze does; on a small bag the client may tile the fill at 256 x the scale, so
  the art could shift at the hand-off (not verified; separate from the tiling origin above).
- The frame's chevron studs sit 64 in from the band ends (and one at a small bag's bottom middle), not at the sides'
  middles as designed: ornaments cannot centre either.
- SearchTop 108 and ContentTop 148 are one Layout for both sizes (BetterBags `next/style.lua` reads `L.SearchTop`
  once), so a small bag, whose crown stands above the frame, keeps a taller header gap than it needs.
- The small bag's crown is near the inner corner, not centred, at every width, the default (458) included: the
  price of never hanging off a narrow bag.
- Surviving mutant: the bubbles' rise and wobble caps not shared. It cannot fail with sane data (the two motions are
  at right angles, so their sum stays under TRAVEL_SPEED until the wobble's share passes about 0.9).
- The open halo's flip has its test, but its mutant was malformed and never ran.
