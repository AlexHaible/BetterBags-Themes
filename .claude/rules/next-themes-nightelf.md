---
paths:
  - "themes/next/Bloom.lua"
  - "themes/next/NightElf.lua"
  - "tools/next_nightelf.py"
  - "tools/spec/bloom_spec.lua"
  - "tools/spec/bloom_dump.lua"
---

## 28. The Races - Night Elf theme and its engine (`themes/next/NightElf.lua`, `themes/next/Bloom.lua`)

Asked (the user): "we need to make another really, really fancy theme for night elves. do some research on night elf
architecture (darnassus, teldrassil, moonwells, kaldorei ruins), and make it really glam like the others, with cool
open and close animations (maybe open is the window blooming like a moonlit flower with wisps drifting out, and close
is it dissolving into fireflies and owl feathers that drift away under a crescent moon?) be super creative here. go
nuts."

**Built on the existing Races - Night Elf** (key `RacesNightElf`, its roots, back roots, bough, fronds and corner roots
from `tools/next_ornaments.py`, refined round by round before): upgraded in place rather than a second Night Elf theme,
so a player who picked it keeps it and the roots stay. Its engine is this addon's own, as Races - Human's and Races -
Dwarf's are (next-themes-human.md §26, next-themes-dwarf.md §27), driven by `HeraldHooks.lua` through
`ns.PanelEngines` (TOC order: Herald, Forge, Bloom, then Gizmo for Races - Gnome, next-themes-gnome.md §29, then the hooks).

### The look (`themes/next/NightElf.lua`, `tools/next_nightelf.py`)

Darnassus, per the sources found: classical Kaldorei stone with untouched nature round a lake in perpetual twilight;
circular pavilions with carved columns round the Temple of the Moon and its fountain of Elune; moonwells, stone pools of
silvery glowing water; white marble with vines, gems and star-and-constellation rune markings.

- **The twilight** (`body.png`, every surface): deep violet, averaging (0.085, 0.07, 0.14) exactly (the generator
  scales it to that), faint moonlight mottling and a scatter of faint stars; no blocks or joints, dark so text reads.
- **Frame**: the roots as before (full: under, roots, bough, fronds; small: two thirds, corner roots); now also a
  moonsilver colonnade along the top (`arch.png`, 16 tall, two arches every 64, a moonstone at each keystone, a rail
  above), from 28 in past the roots that sink into the body (21 on a small bag); a moonsilver rail with a vine along
  the bottom (`trim.png`, 8); by the title Elune's crescent cradling a moonstone between two leaf blades (`crest.png`,
  56), moonlight breathing round it (`Pulse`).
- **Text**: moonlit white (`Text`, `TextSoft`, `Muted`), accents the leaves' teal-jade (`Gold`), dark shadows; display
  roles in Philosopher (`fonts/nightelf`, Regular and Bold, SIL OFL, `Philosopher_OFL.txt`). Its `cmap`, read with a
  stdlib reader: all of Latin-1 and Cyrillic, 21 of Latin Extended-A's 128: `Locales` lists the eight Latin locales and
  ruRU; Korean and Chinese draw the client's font.
- **Light and controls**: the wisps among the roots (`Sparkles.Edge`, as before) now in a star mote (`mote.png`); the
  title's glow lavender, still no ribbon, cloud or spark (the roots are its flourish); tabs of violet enamel edged in
  moonsilver, the chosen one lit; buttons of violet enamel (Primary), twilight stone (Plain), rose (Danger); round
  switches as before; fields, menus, dialogs, dock cards and the tracker in the twilight; item buttons in dark niches
  with a moonsilver edge.
- `Motion.Ease.Cascade` is `outCubic`: BetterBags has no `outQuad` (`next/tween.lua`'s `Ease`), and its `Check` named it.

### The data (`Panel.Bloom`)

As `Panel.Herald` and `Panel.Forge` are kept (next-themes-human.md §26). Lengths in the body's units at the panel's
scale; times in seconds from the phase's start; light parts ADD unless `BlendMode` says.

```lua
Bloom = {
  Open = {
    Reveal = { from, to },        -- the panel shown (smoothstep); `to` is OpenTime, by BUDGET (0.95)
    Core = { Texture, Color, Alpha, BlendMode, From, To, Time = { , } },   -- moonlight at the heart, sin over Time
    Petals = { Texture, Color, Alpha, BlendMode, Count, Rings, Reach, Aspect, Unfold = { , }, Stagger, Turn, Shade,
      Away = { , }, Swell },
    Wisps = { Texture, Colors, Alpha, BlendMode, Count, Born = { , }, Life = { , }, Speed = { , }, Size = { , }, Curl },
  },
  Close = {
    Hide, Vanish = { , },
    Shimmer = { Texture, Color, Alpha, BlendMode, Time = { , } },
    Fireflies = { Texture, Colors, Alpha, BlendMode, Count, Born = { , }, Life = { , }, Size = { , }, Speed = { , },
      Wander, Blink },
    Feathers = { Texture, Color, Alpha, BlendMode, Count, Born = { , }, Life = { , }, Size = { , }, Fall = { , }, Sway,
      Rate, Tilt, Drift },
    Moon = { Texture, Color, Alpha, BlendMode, Size, Across, Down, Rise, Light = { up, full, fading, gone },
      Halo = { Texture, Color, Alpha, BlendMode, Size } },
  },
}
```

Keys: `ns.Bloom.KEYS`, `OPEN_KEYS`, `CORE_KEYS`, `PETALS_KEYS`, `WISPS_KEYS`, `CLOSE_KEYS`, `SHIMMER_KEYS`,
`FIREFLIES_KEYS`, `FEATHERS_KEYS`, `MOON_KEYS`, `HALO_KEYS`. **`ns.Bloom:Check(spec)`**, as the forge's: unknown keys,
parts that are no table, each value's kind (number, window, range, palette names, an envelope of four times in order,
the first two and last two apart), what a run needs (`Reveal`; the core's `Time`; the petals' `Unfold`, `Away`, a
`Count` and `Reach` more than nothing; each swarm's `Born`, `Life`, `Speed`, `Size`, the feathers' `Fall`; `Hide`; the
shimmer's `Time`; the moon's `Light` and `Size`; `Vanish`, ending by `Hide`), whole petal `Count` and `Rings` from 1 to 4,
a `Shade` under a whole across the rings, and `Reveal` by `BUDGET`. Petals need `Away` (a part with no way out
would vanish at once when its run ends: the lesson of the forge's review). `tools/spec/bloom_spec.lua` resolves every
shipped theme's `Colors` names.

### The engine (`ns.Bloom`, `themes/next/Bloom.lua`)

The family's contract and means (next-themes-human.md §26; its own layer, DIALOG 25; joins `ns.PanelEngines`).

**Blooming** (`Unfold`):
- The core: a square at the body's heart, `From` to `To` across (eased out), `sin(pi x)` strong over `Time`.
- The petals: `Rings` rings of `Count`, ring `k` (0 outermost) turned half a petal from the last, `0.22 k` shorter,
  shaded by `Shade k`, starting `Stagger k` later and drawn above the ring outside it. Each grows from the heart along its
  angle: its length `Reach` of half the body's diagonal times `0.12 + 0.88 e` (`e` an ease out of how far through
  `Unfold` it is), its width `Aspect` of its length times `0.35 + 0.65 e`, turned `Turn (1 - e)` degrees short of its
  angle; its art upright (base, v 1, on the heart; tip, v 0, out), up over the first quarter of its unfolding. Over
  `Away` it fades and swells by `Swell`; gone at `Away`'s end.
- The wisps: born at the heart over `Born`, each at its speed along an arc turning `Curl` degrees a second (either way),
  `(r (sin(a0 + w t) - sin a0), -r (cos(a0 + w t) - cos a0))` with `r = speed / w` (straight when `w` is nothing), up
  over the first 0.15 of its life and out from 0.6.
- The panel's alpha is `smoothstep(Reveal)`; Races - Night Elf shows it under the open flower from 0.45 to 0.85.

**Dissolving** (`Raise`, then `Linger`):
- The shimmer: moonlight over the body, `sin(pi x)` over `Time`; the panel fades over `Vanish` and is gone at `Hide`.
- Fireflies: born at random over the body over `Born`, rising at their speed, drifting across up to half of it either
  way, wandering `Wander` across and 0.6 of it up and down (each its own rates and phases), blinking at `Blink` a second
  between 0.1 and 1 of their strength, up and out over their lives.
- Feathers: born at random over the body, falling at their `Fall`, swinging `Sway` either way `Rate` times a second,
  rocking `Tilt` degrees a quarter turn behind their swing, drifting up to `Drift` a second; `Size` tall, half as wide.
- The moon and its halo: at `Across` of the body from its inner side and `Down` below its top, rising `Rise` as it comes
  up over `Light[1..2]` and sinking back as it fades over `Light[3..4]`.

**Races - Night Elf's numbers**: open two rings of seven petals over 0.04 to 0.58, reaching 0.72 of half the body's
diagonal (first 1.15, past the corners; asked: "somewhere between 50% to 75% the current size", so about 63%, the
core's light with it, 360 to 230 across), 16 wisps, the panel shown by 0.85, the
petals gone by 0.92, the last wisp by 1.9; close hidden at 0.4, 40 fireflies and 7 feathers, the moon set by 1.8, the
last feather by 2.0. No flashes: the core and the shimmer rise and fall over most of a second.

### Coverage

- `tools/spec/bloom_spec.lua` (43): loading; `Check` (whole, unknown keys and non-tables, the budget, every window,
  range, list, envelope and count, few parts, every shipped theme and its palette names); the say, times, clear times,
  keys; the layer; blooming (the reveal, the core, petals laid in rings and offset, hidden until their ring starts,
  unfolding from the heart to `Reach` exactly and turning into place, the inner ring shorter, shaded and above, fading
  and swelling over `Away`, wisps from the heart within their speed, the panel's scale, mirrored exactly, quads the
  right way round, lingering, petals alone, a theme going); dissolving (the vanish, the shimmer, fireflies rising,
  wandering and blinking, feathers falling and rocking, the moon and halo in and out, mirrored, lingering); runs (pool,
  a failed Begin, ReleasePanel, a failing lingering run, Init, wrap modes).
- `tools/spec/herald_hooks_spec.lua` (42, 3 new): on BetterBags' real backpack, blooming in place and saying it has shown
  at its Reveal's end with the petals lingering; dissolving where it stands, hidden at `Hide`, the fireflies and moon
  lingering and given back as it opens again; the engines in TOC order. No hook code changed for it.
- BetterBags' own checks of this addon's themes (Check 3/0/0 for all three themes, panels 182/0/0, pixels 103/0/0);
  luacheck clean.
- Storyboards from the real engine (`tools/spec/bloom_dump.lua`, as the forge's): full and small, open and close. Seen
  there and changed: the wisps were too small and slow to read (now 150 to 280 a second, 26 to 44 across), the
  fireflies specks (now 20 to 34 across, 40 of them), the feathers a little larger.

### The bug review

An independent review of `Bloom.lua` and its theme data (each finding reproduced by a failing spec) found nothing a
player can hit with Races - Night Elf's numbers. Each finding was fixed test-first:

1. **F1**: a `Vanish` ending after `Hide`, or none, left the panel half or fully shown until it vanished in a frame; now
   `Check` needs `Vanish`, ending by `Hide`.
2. **F2**: a fifth ring of petals was shorter than nothing (pointing back through the heart), and a `Shade` past a whole
   across the rings turned colors negative; now `Rings` is a whole number from 1 to 4 and `Shade` under a whole.
3. **F3**: a fractional `Count` laid whole petals spaced for the fraction, leaving a gap; now it must be whole.
4. **T2**: the moon only rose, setting by fading alone, where the comments said it sets; now it sinks back as it fades.
5. **T1**: the wisps' test could not tell a curl from a straight line; now it asserts the arc exactly and a chord
   shorter than the path.
6. The hooks' spec now covers the bloom on the mirrored bank and `OnError` on every engine.

As for the forge, bad data is refused by `Check` rather than drawn some way: the hooks turn themselves off for the
session on any failure in a run.

### Not done, not known

- **Not seen in game**: the look, the font at the pixel rules' UI scales, the cost of a run (an open about 31 quads, a
  close about 50), the bank saying it has shown under its second.
- On a full bag the petals reach about three quarters of the way to its corners; they no longer cover the whole bag as
  it shows under them.
