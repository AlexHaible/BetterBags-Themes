---
paths:
  - "themes/next/Forge.lua"
  - "themes/next/Dwarf.lua"
  - "themes/next/HeraldHooks.lua"
  - "tools/next_dwarf.py"
  - "tools/spec/forge_spec.lua"
  - "tools/spec/forge_dump.lua"
---

## 27. The Races - Dwarf theme and its engine (`themes/next/Dwarf.lua`, `themes/next/Forge.lua`)

Asked (the user): "we need to make another really, really fancy theme for dwarves. do some research on dwarf
architecture (ironforge, the great forge, runic stonework), and make it really glam like the others, with cool open and
close animations (maybe open is the window being hammered out of glowing molten metal on an anvil, and close is it
getting quenched in a burst of steam and clanking shut like a vault door?) be super creative here. go nuts."

Like Races - Human (next-themes-human.md §26), the theme lives in this addon and its engine is this addon's own,
driven from BetterBags' panels by `HeraldHooks.lua`. Key `RacesDwarf` (the classic Sonata theme of the same key is in
another registry), display name "Races - Dwarf".

### The look (`themes/next/Dwarf.lua`, `tools/next_dwarf.py`, `textures/next/Dwarf/`)

Ironforge, per the Warcraft wiki: a city carved inside the mountain in rings round the Great Forge and the Great Anvil,
foundries pouring molten metal, massive granite, bronze and dark iron, runic inscription.

- **The granite** (`body.png`, every surface): dark and warm, its blocks faint, averaging (0.201, 0.181, 0.171), the
  palette's `Body` and `Stone`. Started dark on purpose: Races - Human's first pale stone was hard to read.
- **Text**: parchment ivory (`Ivory`, `IvorySoft`, `IvoryMuted`), accents bronze-gold (`Gold`), each line with a dark
  shadow; display roles in Metamorphous (`fonts/dwarf`, Sorkin Type, SIL OFL, `Metamorphous_OFL.txt` beside it; one
  weight). Its `cmap`, read with a stdlib reader: all of Latin-1, 126 of Latin Extended-A's 128, no Cyrillic: `Locales`
  lists the eight Latin locales, others draw the client's font. The bronze Primary button carries dark `Ink` text.
- **Frame** (ornaments, drawn for the backpack and mirrored): a bronze key-work band over dark iron down the inner side
  (`band.png`, 24 wide, a tile every 256 with a rune slot at its middle, rows 118 to 138); its runes (`runes.png`,
  white, tinted `Forge`, added) over it, breathing (`Pulse` 0.35 to 1 over 3.2 s); a granite lintel trimmed in bronze
  along the top (`lintel.png`, 22 tall) and a bronze trim along the bottom (`trim.png`, 10); by the title the anvil
  and crossed hammers on a hexagonal bronze shield (`crest.png`, 56) over the forge's glow (`Pulse`). A small bag is
  banded on both sides (the runes on the inner side only), a corner cap over each corner (`corner.png`, 40 square: a
  block of dark iron framed in bronze, riveted, a ruby boss), covering where the band meets the lintel or trim. Placed
  by numbers: the band spans 12 either side of its edge and stops 22 short of each corner, the lintel 8 above the top to
  14 below it and the trim 4 below the bottom to 6 above it, each stopping 18 short; the cap stands 17 out past the side
  and 13 past the top or bottom, so its drawn part (the art's margins are about 2 units on its top left, 4 on its
  bottom right, its shadow) covers every end. **Failure mode (fixed, seen in game):** the first version was a thin L of
  bronze at the very corner (four pictures, one per corner); the band and lintel never met under it, leaving a hollow of
  bare granite inside the L, the band's end showing beside it.
- **Light**: embers for sparkles (`ember.png`, Forge, Molten, GoldLight), the title's glow and cloud in forge light, a
  bronze ribbon with a molten ember gliding in, a warm `Wash` blended at the top.
- **Controls**: tabs of dark iron edged in bronze, the chosen one ember-lit; buttons of iron (Plain), bronze (Primary)
  and ruby (Danger) in three pieces; fields of darker granite edged in dark bronze; menus, dialogs, dock cards and the
  tracker slabs of the granite; item buttons in dark niches with a bronze edge.
- **Art**: `tools/next_dwarf.py` (standard library only, after `next_human.py`: height fields shaded from the top left,
  material ramps, seam and edge checks; `python3 tools/next_dwarf.py`, "checks passed"). 30 power-of-two RGBA files.
- **Checked**: mockups of a full and small backpack from the real textures and font
  (scratch `dwarf/mockup.py`); BetterBags' theme checks (below). **Not seen in game.**

### The data (`Panel.Forge`)

Kept in the theme, as `Panel.Herald` is (next-themes-human.md §26 says why BetterBags keeps unknown keys and only walks
`Texture` and `Color` names). Every texture is a `Textures` name or a file, every color a palette name; lengths in the
body's units at the panel's scale, times in seconds from the phase's start; `BlendMode` ADD for light parts unless set.

```lua
Forge = {
  Open = {
    Reveal = { from, to },        -- the panel shown (smoothstep); `to` is OpenLock and OpenTime, by BUDGET (0.95)
    Blows = { t1, t2, ... },      -- when the hammer lands, each later than the one before
    Plate = { Texture, Alpha, Start = { w, h },   -- shares of the body, before the first blow
      Shapes = { { w, h }, ... },                  -- one per blow: what that blow spreads it to
      Spread,                                      -- seconds a blow spreads it over (out and back past its shape)
      In, Away = { , },                            -- fading in, fading away
      Heat = { "WhiteHot", ... }, Cool = { , } },  -- palette names it cools through over Cool
    Glow = { Texture, Alpha, BlendMode, Spread },  -- round the plate, Spread past it, in its heat, dying as it cools
    Hammer = { Texture, Color, Alpha, Length, Width, Head, Raise, Fall, In, Away = { , } },
    Strike = { Shake, Decay, Rate,                 -- the plate shaken up and down after each blow
      Flash = { Texture, Color, Alpha, BlendMode, Size, Time },
      Ring = { Texture, Color, Alpha, BlendMode, From, To, Time },
      Sparks = { Texture, Colors, Alpha, BlendMode, Count, Speed = { , }, Life = { , }, Length, Width, Gravity,
        Angle, Spread } },                         -- Count per blow, Angle degrees (90 up) give or take Spread
  },
  Close = {
    Hide,                          -- the panel's part: it hides then (CloseTime)
    Vanish = { , }, Fade = { , },  -- the panel fading under the steam; the vault fading
    Quench = { Texture, Color, Alpha, BlendMode, Time = { , } },
    Steam = { Texture, Color, Alpha, BlendMode, Count, Burst = { , }, Size = { , }, Growth, Rise = { , }, Drift,
      Life = { , } },
    Doors = { Shut = { , }, Margin, Tile, Left = { Texture, Color, Alpha }, Right = { ... } },
    Clank = { Shake, Decay, Rate, Sparks = { ... }, Glint = { Texture, Color, Alpha, BlendMode, Size, Time } },
    Bolts = { Texture, Color, Alpha, At = { shares down }, Length, Thickness, Start, Slide, Stagger },
    Wheel = { Texture, Color, Alpha, Size, Spin = { , }, Turn },
    Lock = { Texture, Color, Alpha, BlendMode, Size, At, Time },
  },
}
```

The keys of each part are `ns.Forge.KEYS`, `OPEN_KEYS`, `PLATE_KEYS`, `GLOW_KEYS`, `HAMMER_KEYS`, `STRIKE_KEYS`,
`FLASH_KEYS` (the strike's flash and the clank's glint), `RING_KEYS`, `SPARKS_KEYS`, `CLOSE_KEYS`, `QUENCH_KEYS`,
`STEAM_KEYS`, `DOORS_KEYS`, `LEAF_KEYS`, `CLANK_KEYS`, `BOLTS_KEYS`, `WHEEL_KEYS`, `LOCK_KEYS`.

**`ns.Forge:Check(spec)`**, as the herald's: a key no part has, a part that is no table, each value's kind (a number; a
window, two numbers the first earlier; a range, two in order; a shape, two numbers; times, each later; shapes; palette
names; numbers), what a run needs (`Open.Reveal`, `Blows`; a plate's `Shapes`, `Heat`, `Cool`, `Spread`; the hammer's
`Fall`; each flash's `Time`; sparks' `Speed` and `Life`; `Close.Hide`; the quench's `Time`; the steam's `Burst`,
`Size`, `Rise`, `Life`; the doors' `Shut`; the bolts' `At` and `Slide`; the wheel's `Spin`; the lock's `At` and
`Time`; a clank's or strike's `Decay` when given), one shape per blow, a hammer whose `Fall` fits before each blow, and
`Reveal` ending by `BUDGET`. BetterBags' `Check` does not walk `Heat` and `Colors` (lists, not `Color` keys):
`tools/spec/forge_spec.lua` resolves every shipped theme's and fails on a name its palette lacks.

### The engine (`ns.Forge`, `themes/next/Forge.lua`)

The herald's contract and means (next-themes-human.md §26: `Init`, `Random`, `Spec`, `Opens`, `Closes`, `OpenLock`,
`OpenTime`, `CloseTime`, `ClearTime`, `BUDGET`, `Layer`, `Begin`, `ReleasePanel`, `Step` guarded, `OnError`, `Check`,
`living`, `pool`; a run's `Draw`, `Unfold`, `Raise`, `Linger`, `Release`, every texture it takes noted in `taken`;
pooled 1 x 1 quads moved with `SetVertexOffset`, both wrap modes set on every paint, a quad turned the wrong way round
swapped; its own layer, DIALOG level 25; mirrored about the body's middle on a panel on the left; a run keeps its
theme's spec and colors from `Begin`; nothing defined without BetterBags' NextStyle). It joins `ns.PanelEngines`.

**Forging** (`Unfold`):
- The plate is centered on the body, `Start` of it until the first blow; each blow spreads it toward its shape over
  `Spread`, an ease out and back (past its shape and settling), the last shape the body's size. Its color goes through
  `Heat` over `Cool` (piecewise, first color before), faded in over `In` and out over `Away`. The glow is a rect
  `Spread` past it in the same color, at `Alpha` times how hot it still is.
- The hammer turns about its grip (its art's left end) on the inner side: at a blow its striking face (the bottom of its
  head, `Head` wide at the art's right end) lies on the body's middle, `Length` long, `Width` thick. Its angle is
  `Raise` degrees before the first blow, falls as `Raise * (1 - x^2)` over the `Fall` before each blow, rises
  (`outQuad`) between blows, lifts away over `Away` while fading; it fades in over `In`.
- Each blow: a flash `Size` across at the strike point (up over 0.15 of its `Time`, dying away), a ring from `From` to
  `To` (eased out, fading), `Count` sparks from the strike point along `Angle` give or take `Spread`, each a streak
  `Length` seconds of its way long, its head (the art's right end) where it is, falling under `Gravity`, fading over its
  life, colored by `Colors` in turn; the plate and glow shaken up and down by `Shake` dying over `Decay`.
- The panel's alpha is `smoothstep(Reveal)`.

**Quenching and shutting** (`Raise`, then `Linger`):
- The quench: the body flushed with heat, `sin(pi x)` over `Time`. Steam: `Count` puffs born over `Burst` at random
  across the body, more of them low (`y = bottom + h r^2`), rising at their `Rise`, drifting up to `Drift` either way,
  swelling to `Growth` of their size (eased out), up over the first 0.15 of their life and thinning to nothing.
- The panel's alpha is `1 - smoothstep(Vanish)`, none from `Hide`.
- The doors: the vault is the body and `Margin` past it; each leaf comes in from its side, hauled faster and faster
  (`x^2` of its half over `Shut`), showing its leading edge first (as if slid out of a slot: the left leaf's art from
  `1 - e` to 1 across, the right's from 0 to `e`), its art repeating down it every `Tile` (REPEAT, loaded down its
  height). They meet in the middle at `Shut[2]`, the clank (`Hide` without doors).
- The wheel: before the clank its halves ride the leaves' edges, each cut to its leaf (never past the vault's sides;
  seen in a storyboard of the first version, each half reaching past them while the leaves were narrow); from the clank
  it is whole at the seam's middle, turning `Turn` degrees over `Spin` (smoothstep).
- From the clank: the vault (leaves, wheel, bolts, lock, glint) shaken across by `Shake` over `Decay` along a random
  share of it; sparks from random points down the seam; a glint running down the seam over its `Time`. Each bolt, at
  its `At` share down, home in the left leaf (its right end on the seam), thrown half its `Length` across the seam
  (eased out) over `Slide` from `Start + Stagger * (i - 1)` after the clank. The lock's runes flash at `At` over `Time`.
  Over `Fade` the vault fades; steam and sparks keep their own lives.

**The budget and flashes.** Races - Dwarf: three blows at 0.12, 0.37, 0.62 (a quarter second apart), the panel shown
from 0.62 to 0.92 (the bank waits a second); closing, shut and hidden at 0.32, the last steam gone by 1.3. Each blow's
flash is local (130 across at the strike point, never the body), a deliberate choice under the copied rule "Count
Every Flash a Theme Can Make": three small flashes in half a second, not a whole-window flicker. A player cannot turn
the forge off but by another theme (no Animation switch from outside BetterBags, as for the herald).

### The hooks drive any of this addon's engines (`themes/next/HeraldHooks.lua`)

The hooks were the herald's alone; they now drive whichever engine the theme in use has. Each engine file appends its
engine to `ns.PanelEngines` as the TOC loads it (`Herald.lua`, then `Forge.lua`, then `Bloom.lua` for Races - Night Elf, next-themes-nightelf.md §28, all before `HeraldHooks.lua`), and
`wants(phase)` returns the first engine whose `Opens()` (or `Closes()`) is true, unless one of BetterBags' own engines
takes the phase; `open`, `close` and their runs use that engine. Every panel opening or closing gives back its lingering
runs on every engine (`releaseAll`); `Fail` runs every engine's `Init`; `InstallOn` sets `OnError` on every engine and
`UninstallFrom` takes off those that are its own. A theme with both a herald and a forge for a phase gets the herald
(first in the TOC); no shipped theme has both. Everything in next-themes-human.md §26 about the hooks holds for both
engines.

### Coverage

- `tools/spec/forge_spec.lua` (56): loading without NextStyle, joining the engines; `Check` (a whole forge, unknown keys
  and non-tables, the budget, blows and their order, a shape per blow, the hammer's fall, every window, range, list
  and time, a forge with few parts, every shipped theme's forge and its palette names); the say, times, clear times,
  keys; the layer, unseen until drawn; forging (the reveal, the plate's start, fade in, spreading past and to each
  shape, cooling through its heat and fading, the glow, the hammer raised, landing exactly on each blow, falling
  faster, rising between, fading in and lifting away, flashes and rings and sparks per blow, sparks within their spread,
  falling, streaked and fading, their colors, the shake, the panel's scale, mirrored exactly, quads the right way round,
  lingering and stopping, without a hammer, glow or strike, a theme going); quenching and shutting (the vanish, the
  quench, the steam, the leaves sliding and meeting, tiled, the clank's shake, sparks and glint, the bolts, the wheel's
  halves and spin, each half cut to its leaf, the lock and fade, mirrored, lingering); runs (pool, a failed Begin,
  ReleasePanel, a failing lingering run reported once, Init).
- `tools/spec/herald_hooks_spec.lua` (39, 9 new): on BetterBags' real backpack and bank, a forge theme forging in place
  and saying it has shown at its Reveal's end (the herald never begun), quenching and hiding as the vault shuts with the
  vault lingering, mirrored on the bank, the last close's vault given back on a reopen, a lingering forge run's error
  turning the hooks off, `Fail` giving back what the forge has lingering, the herald taking a theme with both, `OnError`
  on and off both engines. The herald's 30 earlier cases pass unchanged.
- `tools/spec/herald_spec.lua` (72) unchanged. BetterBags' own checks of this addon's themes (`tools/next_theme_check/`
  there): Check clean on every client for RacesDwarf, RacesHuman, RacesNightElf (3/0/0), every theme drawn on the panels
  (182/0/0), on whole pixels (103/0/0). luacheck 0 warnings.
- Storyboards from the real engine: `tools/spec/forge_dump.lua` dumps every quad it draws at chosen times for the
  theme's own spec (its header gives the format); a throwaway PIL script painted each quad's art over a mockup of the bag
  drawn from the real textures (the affine map through three of its corners, cut to the quad, tinted, added or
  blended). It found the wheel's halves reaching past the vault's sides, which no spec had. Full and small, open and
  close, were looked at.

### The bug review

An independent review of `Forge.lua` and the hooks' change (each finding reproduced by a failing spec) found
nothing a player can hit with Races - Dwarf's numbers, and four things other data `Check` passed would draw wrong. Each
was fixed test-first:

R1, R2 and the doors' case are refused by `Check` rather than drawn some way: the hooks turn themselves off for the
session on any failure in a run, so bad data is better stopped before a run than handled inside one.

1. **R1**: a wheel with no doors drew its halves over the open panel from the start (no leaves to ride). Now `Check`
   names a `Wheel` or `Bolts` without `Doors`.
2. **R2**: a hammer or plate without `Away` was drawn whole until the run ended and vanished in a frame. Now `Check`
   needs both `Away`s.
3. **R3**: the lock's runes did not fade with the vault (with this theme's numbers, about 0.27 strong over a vault at
   0.8); now they fade with it.
4. **R4**: a heat color's own alpha counted with one color but not between two; now it is interpolated too.
5. Also from its trace: doors shutting after `Hide` would leave the world showing between them as the panel hid; `Check`
   needs `Doors.Shut` to end by `Hide`.

Left: the cases it listed as missing from the hooks' spec (a theme with a herald's close and a forge's open; a theme
switching from a forge to a herald mid-phase) were checked by its trace, not by a test; no shipped theme mixes them.

### Not done, not known

- **Not seen in game**: the look, the font at the UI scales the pixel rules cover, `SetVertexOffset` turning the hammer
  and wheel on every client, the cost of a run (an open takes about 90 quads with this theme's numbers: three blows of
  18 sparks; a close about 50), the bank saying it has shown under its second.
- The doors' art is stretched across each leaf (half the body's width) and repeats down it every 512 units: a full bag
  cuts its last repeat part way.
