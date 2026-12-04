---
paths:
  - "themes/next/Prism.lua"
  - "themes/next/Draenei.lua"
  - "tools/next_draenei.py"
  - "tools/spec/prism_spec.lua"
  - "tools/spec/prism_dump.lua"
---

## 30. The Races - Draenei theme and its engine (`themes/next/Draenei.lua`, `themes/next/Prism.lua`)

Asked (the user): "we need to make another really, really fancy theme for draenei. do some research on draenei
architecture (the exodar, shattrath, naaru crystal tech), and make it really glam like the others, with cool open and
close animations (maybe open is crystals growing and refracting into the window shape with a holy chime, and close is it
shattering into prismatic shards that get pulled up into a naaru-like light?) be super creative here. go nuts."

A new theme, key `RacesDraenei` ("Races - Draenei"; the classic Sonata theme of that key is in another registry). Its
engine is this addon's own, the fifth `HeraldHooks.lua` drives through `ns.PanelEngines` (TOC order: Herald, Forge,
Bloom, Gizmo, Prism, then Howl for Races - Worgen, next-themes-worgen.md §31, then the hooks; next-themes-human.md §26 for the
family's contract).

### The look (`themes/next/Draenei.lua`, `tools/next_draenei.py`, `textures/next/Draenei/`)

The Exodar, per the Warcraft wiki: a naaru satellite structure the draenei raised round the husk of their crashed ship,
its districts designed by naaru (the Crystal Hall, the Vault of Lights, the Seat of the Naaru); Shattrath designed by
Exarch Hataaru, its artificers master crystalworkers building its structures, crystals and roadways; naaru technology
seen almost only in the Exodar and Tempest Keep. Drawn from that and the game's look: pale silver-violet metal in
sweeping curves, glowing blue-violet crystal, the naaru's golden-white light.

- **The hull** (`body.png`, every surface): deep indigo-violet with faint sweeping curved panel lines and a soft violet
  mottling, averaging (0.09, 0.08, 0.16) exactly, dark so text reads.
- **Frame**: a slim silver spire rail down the inner side with clusters of crystals in silver cups every 96
  (`spire.png`, 24 wide, a tile every 192); a sweeping silver band along the top, scalloped every 48 with a blue crystal
  hanging at each low point (`arch.png`, 24 tall, a tile every 96); a silver band with a violet inlay along the bottom
  (`trim.png`); by the title the naaru's heart, a faceted golden-white star in a silver triangle-and-crescent setting
  with three violet crystals (`crest.png`, 56), its light breathing (`Pulse`). A small bag: the spire down both sides,
  a crystal cluster at each corner (`cluster.png`, drawn growing up and right from its bottom left; turned for the other
  corners with reversed `TexCoords`, the top corners' hanging down).
- **Text**: a pale lavender-white (`Text`, `TextSoft`, `Muted`), accents naaru gold (`Gold`), links crystal blue;
  display roles in Marcellus (`fonts/draenei`, Astigmatic, SIL OFL, `Marcellus_OFL.txt`; one weight). Its `cmap`, read
  with a stdlib reader: all of Latin-1, 127 of Latin Extended-A's 128, no Cyrillic: `Locales` the eight Latin locales.
- **Light and controls**: star motes in crystal blue, violet and naaru gold for sparkles; a silver ribbon with a mote of
  naaru light gliding in; tabs of violet enamel edged in silver, the chosen one crystal-lit; buttons of crystal violet
  (Primary), indigo (Plain), crimson-violet (Danger).

### The data (`Panel.Prism`)

```lua
Prism = {
  Open = {
    Reveal = { from, to },        -- the panel shown (smoothstep); `to` is OpenTime, by BUDGET (0.95)
    Facets = { Texture, Colors, Alpha, BlendMode, Cells, Jitter, Tile, Wave = { , }, Flash, Hold, Away = { , } },
    Crystals = { Texture, Colors, Alpha, BlendMode, Count, Length = { , }, Width = { , }, Born = { , }, Grow, Lean,
      Away = { , } },
    Chime = { Texture, Color, Alpha, BlendMode, At, From, To, Time },   -- a ring thrown out
    Gleam = { Texture, Color, Alpha, BlendMode, At, Size, Time },       -- a flash of light at the heart
  },
  Close = {
    Hide, Vanish = { , },
    Shards = { Texture, Colors, Alpha, BlendMode, Cells, Jitter, Tile, In = { , }, Crack = { , }, Drift, Pull = { , },
      Stagger, Spin },
    Naaru = { Texture, Color, Alpha, BlendMode, Size, Down, Light = { up, full, fading, gone }, Pulse,
      Rays = { Texture, Color, Alpha, BlendMode, Count, Length, Width, Spin } },
  },
}
```

Keys: `ns.Prism.KEYS`, `OPEN_KEYS`, `FACETS_KEYS`, `CRYSTALS_KEYS`, `CHIME_KEYS`, `GLEAM_KEYS`, `CLOSE_KEYS`,
`SHARDS_KEYS`, `NAARU_KEYS`, `RAYS_KEYS`. **`ns.Prism:Check(spec)`** as the siblings': unknown keys, non-tables, each
value's kind, what a run needs (cells and flashes more than nothing, `Jitter` from 0 to under 0.45 of a cell, whole
crystal and ray counts, every window, range and envelope, `Vanish` ending by `Hide`, a `Stagger` from nothing to under `Pull`'s length, a `Tile` more than nothing)
and `Reveal` by `BUDGET`. `Colors` lists are names BetterBags' `Check` does not walk; `tools/spec/prism_spec.lua`
resolves every shipped theme's.

### The engine (`ns.Prism`, `themes/next/Prism.lua`)

- **The mesh** (`mesh`): the body cut into a grid of cells about `Cells` across (at the panel's scale, at least one),
  its inner corners moved up to `Jitter` of a cell (those on an edge only along it, the four corners still), each cell
  two triangles across alternate diagonals: triangles tiling the body exactly, each corner's art coordinates its
  distance from the body's inner side and top over `Tile` (the art repeating at its own scale, loaded `REPEAT` both ways;
  without `Tile`, stretched over the body). A triangle is drawn as a quad with its fourth corner on its third, as
  BetterBags' NextShatter draws its shards; mirrored first, then two corners swapped if it runs the wrong way round.
  Each triangle is one of `Colors` at random.
- **Growing out of crystal** (`Unfold`): each facet is lit as a wave reaches its middle, sweeping up the body over
  `Wave`: up to full over the first 0.15 of its `Flash`, settling to `Hold` by its end, holding; faded over `Away`.
  Crystals: each rooted on an edge of the body at random, pointing into it give or take `Lean` degrees, growing out
  from its root over `Grow` (an ease out and back: springing past its length), its art upright (base, v 1, at its
  root); faded over `Away`. The chime: a ring at the heart from `From` to `To` across (eased out) over `Time`, up over its first
  tenth and fading;
  the gleam: a flash of light at the heart, `Size` across. The panel's alpha is `smoothstep(Reveal)`.
- **Shattering into the light** (`Raise`, then `Linger`): the shards (the same mesh) come up over `In` as the panel
  fades over `Vanish`, hidden at `Hide`. Over `Crack` each moves `Drift` out from the body's middle (one at the very
  middle stays). Each is pulled to the naaru from its start (`Pull[1]`, plus `Stagger` times its distance from the naaru
  over the farthest's: the nearest first) over the rest of `Pull`, accelerating (`x^3` of the way), shrinking about its
  middle to nothing and turning up to `Spin` degrees either way, fading over its last 0.15. The naaru: at the body's
  middle across and `Down` below its top, `Size` across swelling and shrinking by 6% at `Pulse` a second, its light up
  over `Light[1..2]` and down over `Light[3..4]`; its rays (art upright, root at the naaru) evenly round it, wheeling at
  `Spin` degrees a second, in its light.

**Races - Draenei's numbers**: open fourteen crystals by 0.3, the facets (cells about 70: a full bag about 196
triangles) lit by 0.42, the chime at 0.48, the bag shown 0.5 to 0.85, all gone by 0.98; close hidden at 0.25, cracked
by 0.42, pulled in from 0.42, the last by 1.35, the naaru's light gone by 1.7. No flashes beyond the chime's single
gleam at the heart.

### Coverage

- `tools/spec/prism_spec.lua` (38): loading; `Check` (whole, unknown keys and non-tables, the budget and `Vanish` by
  `Hide`, every window, range, envelope, count, cell size, jitter and the stagger, few parts, every shipped theme and
  its palette names); the say, times, clear times, keys; the layer; growing (the reveal, the facets tiling the body
  exactly, lit in a wave from the bottom up flashing then holding, their colors, crystals rooted on an edge springing
  inward, the chime and gleam, mirrored, quads the right way round, the panel's scale, lingering, a theme going);
  shattering (the shards tiling the body until they crack, cracking out by `Drift`, pulled in nearest first toward the
  naaru, shrinking, gone on arriving, the naaru pulsing and its rays wheeling, mirrored, lingering); runs.
- `tools/spec/herald_hooks_spec.lua` (48, 3 new): on BetterBags' real backpack and bank: growing in place and saying it
  has shown at its Reveal's end; shattering where it stands, hidden at `Hide`, the shards and naaru lingering and given
  back as it opens again; mirrored on the bank; the engines in TOC order and `OnError` on all five.
- BetterBags' own checks of this addon's themes, all five; luacheck clean.
- Storyboards from the real engine (`tools/spec/prism_dump.lua`): full and small, open and close. Seen there and
  changed: the shards a little translucent (`Alpha` 0.78) so they read as crystal.

### The bug review

An independent review of `Prism.lua` and its theme data (each finding reproduced by a failing spec) found nothing a
player can hit beyond the look; each was fixed test-first:

1. `Check` took a negative `Stagger`: the nearest shard then finished after the run's clear time and popped off mid-pull;
   now it must be nothing or more.
2. The facet and shard art was stretched over the body, squashed about 2:1 on a full bag and differently on a small
   one; now it repeats at its own scale (`Tile`, 256 in Races - Draenei).
3. Tests that asserted less than they said: the art's coordinates were never read (now checked against `Tile` on both
   sides of the screen), a crystal drawn backwards passed "its base on its root" (now its base, the art's bottom, is),
   one alpha check could not fail (removed), and only one crystal was checked to point inward (now every one, both sides).
4. The chime's ring popped on at full strength; now it comes up over its first tenth.

Left as they are: the corner clusters turned with reversed coordinates turn their art's light with them (three corners
lit from the wrong side, slightly); the shards' corners are new tables each frame (about 600 a frame for about 1.3 s:
garbage, not a bug); a very small `Cells` makes very many textures, as for the siblings.

### Not done, not known

- **Not seen in game**: the look, the font, triangles drawn as quads on every client (BetterBags' shatter relies on the
  same), the cost of a run (a full bag's open about 215 textures, its close about 205, more than the siblings).
