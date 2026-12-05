---
paths:
  - "themes/next/Beacon.lua"
  - "themes/next/Lightforged.lua"
  - "tools/next_lightforged.py"
  - "tools/spec/beacon_spec.lua"
  - "tools/spec/beacon_dump.lua"
---

## 33. The Races - Lightforged Draenei theme and its engine (`themes/next/Lightforged.lua`, `themes/next/Beacon.lua`)

Asked (the user): "we need to make another really, really fancy theme for lightforged draenei. do some research on
lightforged architecture (the vindicaar, light-infused armor, golden runic plating), and make it really glam like the
others, with cool open and close animations (maybe open is a beam of holy light slamming down and forging the window in
gold, and close is it ascending into a pillar of light like a lightforged teleport?) be super creative here. go nuts."

A new theme, key `RacesLightforgedDraenei` ("Races - Lightforged Draenei"; the classic Sonata theme of that key,
`themes/LightforgedDraenei.lua`, is in another registry). Its engine is this addon's own, the eighth `HeraldHooks.lua`
drives through `ns.PanelEngines` (TOC order: Herald, Forge, Bloom, Gizmo, Prism, Howl, Rift, Beacon, then Magma for Races - Dark Iron Dwarf,
next-themes-darkiron.md §34, then the hooks;
next-themes-human.md §26 for the family's contract).

### The look (`themes/next/Lightforged.lua`, `tools/next_lightforged.py`, `textures/next/Lightforged/`)

Per the Warcraft wiki: Lightforged draenei are draenei infused with the Light at the Lightforge, alabaster-skinned and
white-haired with radiant gold eyes and glowing golden runes; the Vindicaar's hull was changed from purple to "holy
gold"; the Army of the Light's armor is empyrium; the Gift of the Naaru shows as a golden sigil. The wiki describes no
beams or rune circles: those are this theme's own.

- **Empyrium** (`body.png`, every surface): burnished dark bronze-gold plating with faint engraved runes, dark so text
  reads.
- **Frame**: a slim gold rail of lightforged plates with naaru crystals down the inner side (`rail.png`, 24 wide, a tile
  every 192); a gold cornice of pointed arches with faint rays along the top (`crown.png`, 24 tall, a tile every 96); a
  gold band with glowing runes along the bottom (`trim.png`); by the title the Army of the Light's sigil, a naaru star
  with crescent wings and a crystal heart (`crest.png`, 56), its light breathing. In the feather (a full bag): shafts of
  holy light (`shaft.png`, `Pulse`), a rune halo turning slowly (`halo.png`, `Spin`) in a glow, a naaru crystal floating
  (`crystal.png`, `Bob`). A small bag: the rail down both sides and gold brackets at each corner, each corner's its own
  image lit from the top left (`corner_tl.png` ... `corner_br.png`).
- **Text**: ivory (`Text`, `TextSoft`, `Muted`), accents lightforged gold (`Gold`), links naaru blue; display roles in
  Cinzel Decorative Bold (`fonts/lightforged`, Natanael Gama, SIL OFL, `CinzelDecorative_OFL.txt`, from Google Fonts'
  repository). Its `cmap`, read with a stdlib reader: basic Latin and Latin-1 but the no-break space and the micro sign,
  103 of Latin Extended-A's 128; no Cyrillic: `Locales` the eight Latin locales.
- **Light and controls**: motes of holy light, gold and naaru blue for sparkles; a gold ribbon with a mote gliding in;
  tabs of bronze plate, the chosen one gold; buttons of gold (Primary), bronze (Plain), crimson (Danger).

### The data (`Panel.Beacon`)

```lua
Beacon = {
  Open = {
    Reveal = { from, to },        -- the panel shown (smoothstep); `to` is OpenTime, by BUDGET (0.95)
    Beam = { Texture, Color, Alpha, BlendMode, Width, Above, Drop = { , }, Light = { , , , } },
    Ring = { Texture, Color, Alpha, BlendMode, At, Time, Size = { , }, Spin },
    Trace = { Texture, Color, Alpha, BlendMode, Width, Run = { , }, Away = { , } },
    Plates = { Texture, Color, Alpha, BlendMode, Count, Tile, Forge = { , }, Stagger, Drop, Away = { , },
      Heat = { Texture, Color, Alpha, BlendMode, Cool, Tile } },
    Motes = { Texture, Colors, Alpha, BlendMode, Count, Size = { , }, Born = { , }, Life, Rise },   -- need Beam
  },
  Close = {
    Hide, Vanish = { , },
    Slices = { Texture, Color, Alpha, BlendMode, Count, Tile, In = { , }, Rise = { , }, Stagger, Lift, Squeeze,
      Stretch, Glow },
    Pillar = { Texture, Color, Alpha, BlendMode, Width, Above, Light = { , , , }, Narrow = { , } },
    Sigil = { Texture, Color, Alpha, BlendMode, Size, Spin, Light = { , , , } },
    Motes = { ... as the open's },                                                                  -- need Pillar
    Flash = { Texture, Color, Alpha, BlendMode, At, Size, Time },
  },
}
```

Keys: `ns.Beacon.KEYS`, `OPEN_KEYS`, `BEAM_KEYS`, `RING_KEYS`, `TRACE_KEYS`, `PLATES_KEYS`, `HEAT_KEYS`, `MOTES_KEYS`,
`CLOSE_KEYS`, `SLICES_KEYS`, `PILLAR_KEYS`, `SIGIL_KEYS`, `FLASH_KEYS`. **`ns.Beacon:Check(spec)`** as the siblings':
unknown keys, non-tables, each value's kind, what a run needs (whole counts, sizes, `Above` and `Drop` nothing or more,
every window, range and envelope, `Squeeze` from 0 to 1, `Stretch` nothing or more, `Lift` a number, `Glow` a name,
every stagger nothing or more and shorter than its time, art for every part), motes without the light they rise in and
motes outliving it (`Born[2] + Life` by its `Light[4]`), the plates fading only from `Reveal`'s end and all landed by
their `Away`'s start, the slices all up by `Vanish`'s start and rising no earlier than they are up, `Vanish` ending by `Hide` and `Reveal` by
`BUDGET`. `Colors` lists and `Glow` are names BetterBags' `Check` does not walk; `tools/spec/beacon_spec.lua` resolves
every shipped theme's.

### The engine (`ns.Beacon`, `themes/next/Beacon.lua`)

- **Forged under a beam of light** (`Unfold`): the beam, `Width` across at the body's middle, from `Above` its top down
  to its foot, which falls to the body's bottom over `Drop` (x cubed of the way: a slam), its art from its top (v 0) to
  its foot (v 1), in and out over its `Light`. The ring at the body's middle from `At`: from `Size[1]` to `Size[2]`
  across (eased out) over `Time`, turning `Spin` degrees a second, up over its first 0.15 and dying away. The trace: six
  quads, `Width` thick, `Width` / 2 in from the body's edge, run from the bottom's middle along the bottom, up the side
  and along the top to its middle on each side, as far as `smoothstep(Run)` of that path (the bottom and top legs out
  to the body's edge, the side leg between them: the band `Width` in, each point once); faded over `Away`. The plates:
  the body cut into `Count` bands across it, each from `Forge[1]` plus `Stagger` times how far its middle is up the body
  (the lowest first) over the rest of `Forge`, its foot where it lands and its top `Drop` above its place, coming down
  (`1 - x²` of `Drop` left; stretched, so no gap opens under it; the top plate's `Drop` no higher than the body's top),
  coming in over its first quarter, the body's art on it at rest (`Tile` units to a repeat from the panel's own fill's corner, else the body's left, loaded
  `REPEAT`), faded over `Away`; its `Heat` over it (its own art, every `Heat.Tile` where the plate lies, else once across the
  plate), coming in with it, cooling over `Cool` once it lands and fading with it. The motes:
  each at a place at random across the beam (no wider than the body) and up the body, low enough to rise its `Life`
  inside it, rising `Rise` a second from its
  `Born`, in and out over its `Life` (half a sine). The panel's alpha is `smoothstep(Reveal)`.
- **Taken up a pillar of light** (`Raise`, then `Linger`): the slices (the same bands) come up over `In` at the panel's
  strength as it began to close, as the panel fades over `Vanish`, hidden at `Hide`. Each rises from `Rise[1]` plus
  `Stagger` times how far its middle is up the body (the lowest first) over the rest of `Rise`: `e = x²` of the way, up
  `Lift`, squeezed toward the body's middle to `Squeeze` of its width, stretched about its own middle to `1 + Stretch`
  of its height, its color going to `Glow`, fading over its last 0.4. The sigil: `Size` across at the body's middle,
  turning `Spin` degrees a second, in and out over its `Light`. The pillar: from the body's bottom to `Above` its top,
  `Width` across narrowing to nothing over `Narrow`, in and out over its `Light`. The motes, as the open's, across the
  pillar. The flash at the body's top middle, `Size` across, at `At`, up over its first 0.15 of `Time` and dying away.
  All of the close at the panel's strength as it began.
- Nothing is drawn past the body's sides or below it: the beam, pillar, ring, sigil and flash are no wider than the
  body (the ring and sigil no taller). Above it, on purpose: the beam and the pillar (`Above` its top: light from the
  sky), the flash's upper half at its top, and the slices rising into the pillar.

**Races - Lightforged Draenei's numbers**: open, the beam (150 across, from 360 above) lands by 0.14; the sigil flares
from 0.14 for 0.5 (80 to 520 across); the gold edge runs round by 0.42; ten plates from 0.16, the last landed by 0.62,
each cooling over 0.25; eighteen motes, the last gone by 0.86; the bag shown 0.5 to 0.85; the beam out by 0.86, the
edge by 0.88, the plates (over the bag once it has shown) from 0.85 to 0.93. Close: sixteen slices up by 0.12; the bag hidden at 0.3; the sigil (320)
and the pillar (160 across, to 360 above) up by 0.24 and 0.2; the slices rising from 0.14, 240 up, the last by 1.0; the
pillar narrowing from 0.95 to 1.22; twenty-four motes, the last gone by 1.25; the flash 1.08 to 1.43.

### Coverage

- `tools/spec/beacon_spec.lua` (58): loading; `Check` (whole, unknown keys and non-tables, the budget and `Vanish` by
  `Hide`, every window, range, envelope, count and size, staggers, motes needing their light, the plates against the
  panel's reveal, the slices' times against the panel's, art for every part and `Glow` a name, few parts, every shipped
  theme and its palette names); the say, times, clear times, keys; the layer; forged under a beam (the reveal, the beam
  slamming down x cubed and landing, the ring growing, turning and flashing, the trace exactly along the path Width in on
  both sides, the plates bottom first falling from `Drop` and tiling the body, their art unflipped on either side, the
  heat and its cooling, motes rising, mirrored, the right way round, the panel's scale, lingering, a theme going); taken
  up a pillar (the fade, the slices tiling the body, rising bottom first, squeezed, stretched and gilded exactly, fading,
  their art unflipped, the pillar and its narrowing, the sigil turning, motes, the flash at the top, a bag closed part
  shown, mirrored, the right way round, the panel's scale, lingering); the heat's own art; the bug review's (below);
  runs.
- `tools/spec/herald_hooks_spec.lua` (57, 3 new): on BetterBags' real backpack and bank: forged where it rests and saying
  it has shown at its Reveal's end; taken up where it stands, hidden at `Hide`, the slices lingering and given back as it
  opens again; mirrored on the bank; the engines in TOC order and `OnError` on all eight.
- BetterBags' own checks of this addon's themes; luacheck clean.
- Storyboards from the real engine (`tools/spec/beacon_dump.lua`): full and small, open and close.

### The bug review

An independent review of `Beacon.lua` and its theme data (each finding reproduced; 51 mutants) found no error and no
hand-off gap on the shipped numbers; each finding was fixed test-first:

1. The trace left the outer square at each of the body's corners uncovered and lit the inner one twice (its legs ended
   `Width` / 2 in, `Width` thick). Now the bottom and top legs run out to the edge and the side leg lies between.
2. On a small bag the ring (up to 520 across) and the sigil and flash (320) reached past its sides, over a bag beside
   it. Now the ring, sigil, flash, beam and pillar are no wider than the body (the ring and sigil no taller).
3. The top plate fell in above the bag, its art over the world. Now no plate's `Drop` reaches past the body's top.
4. Motes rose on after the beam or pillar had gone out (up to 71 above the top). Now `Check` needs them gone by the
   light's end, the theme's numbers do so, and each is born low enough to rise its `Life` inside the body.
5. `Check` took slices coming in while the panel faded (a quarter of the world through) and plates fading while it came
   in. Now the slices are up by `Vanish`'s start and the plates fade only from `Reveal`'s end.
6. Tests that could not fail, each now caught: the plates' stagger equal to `Forge`, the motes in the clear time, the
   motes' spread, the motes' rise, the ring and the art's tile at the panel's scale, the heat fading with the plates;
   and four mutants of the caps in finding 2 and 3, each caught.

Also fixed from the art's report: the heat was drawn with the plate's coordinates on the body's art, past 0 to 1 on
art loaded clamped; it now has its own (`Heat.Tile`). From the storyboards: a plate slid down left the world showing in
a line under it; plates now stretch down from their foot.

Left as they are: the close's `t >= Hide` and `ReleasePanel` stopping the driver (mutants with no effect: `Check` and
`Step` cover them); per-frame garbage tables (as the siblings').

### The tiling origin

The body's art on the plates and the slices now tiles from the panel's own fill's corner (`panel:FillRect()`, read once in `Begin`
before any piece's art is laid; it reaches OVERREACH past a docked full bag's screen edge, and a `Panel.Fill` inset moves
it), else the body's top left, as Tempest (next-themes-windshaperskyborne.md §57) does, so on a docked bank the art no
longer jumps where the plates hand over to the panel or the slices take over from it (`runProto:art`, measured on the screen). Only tiled art moves: with no tile, `art` keeps
the body's share. The engine's other tiled parts (the plates' heat) tile from the same corner, so they stay on the art they lie
over; none hands over to a rest ornament. A panel without `FillRect`, or with it returning nil, keeps the body's corner.
Covered by `tools/spec/beacon_spec.lua` ("on the bank tiles the plates and the slices from where the panel's own fill starts"): both sides,
both phases, the fill's corner off the body's on both sides and above its top, and with no `FillRect` or a nil one; seen
red on the left first, and mutants ignoring the fill's top, using the body's left, or getting only the left wrong each
fail.

### Not done, not known

- **Not seen in game**: the look, the font, the cost of a run (an open about 45 quads with the theme's numbers, a close
  about 45).
