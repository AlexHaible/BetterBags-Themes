---
paths:
  - "themes/next/Gizmo.lua"
  - "themes/next/Gnome.lua"
  - "tools/next_gnome.py"
  - "tools/spec/gizmo_spec.lua"
  - "tools/spec/gizmo_dump.lua"
---

## 29. The Races - Gnome theme and its engine (`themes/next/Gnome.lua`, `themes/next/Gizmo.lua`)

Asked (the user): "we need to make another really, really fancy theme for gnomes. do some research on gnome
architecture (gnomeregan, tinker town, cogs and pipes everywhere), and make it really glam like the others, with cool
open and close animations (maybe open is the window assembling itself from springing gears and pistons, and close is a
comically overengineered contraption folding it up until it short-circuits and sparks out with a puff of smoke?) be
super creative here. go nuts."

A new theme, key `RacesGnome` ("Races - Gnome"; the classic Sonata theme of that key is in another registry). Its
engine is this addon's own, the fourth `HeraldHooks.lua` drives through `ns.PanelEngines` (TOC order: Herald, Forge,
Bloom, Gizmo, then Prism for Races - Draenei, next-themes-draenei.md §30, and Howl for Races - Worgen, next-themes-worgen.md
§31, then the hooks; next-themes-human.md §26 for the family's contract).

### The look (`themes/next/Gnome.lua`, `tools/next_gnome.py`, `textures/next/Gnome/`)

Gnomeregan, per the Warcraft wiki: the gnomes' subterranean techno-city of seemingly eternal industrialization; Tinker
Town their quarter of Ironforge. Drawn from that and the game's look: blued steel, rivets, copper pipes with valves and
gauges, cogs everywhere, hazard stripes, teal glow and the gnomes' pink.

- **The gunmetal** (`body.png`, every surface): dark blued steel panels with faint seams and rivets, averaging (0.11,
  0.13, 0.17) exactly (the generator scales it; its seams sit at 64 and 192 so none falls on the tile's edge).
- **Frame**: a copper pipe down the inner side (`pipe.png`, 24 wide, a tile every 192: brass flanges, a teal valve
  wheel, a small pressure gauge); a riveted rail with brass cogs peeking down along the top (`rail.png`, 24 tall); a
  hazard-striped strip along the bottom (`trim.png`, 10); by the title the gnomish emblem (`crest.png`: a cog ring, a
  wrench and screwdriver crossed, a pink gem) with a brass cog turning slowly behind it and a steel cog the other way
  below it (ornaments' `Motion.Spin`), a teal glow breathing. A small bag: pipes down both sides, a cog turning at each
  corner, brass and steel alternately, each the other way round from its neighbours.
- **Text**: a cool white (`Text`, `TextSoft`, `Muted`), accents brass (`Gold`), links teal; display roles in Righteous
  (`fonts/gnome`, Astigmatic, SIL OFL, `Righteous_OFL.txt`; one weight). Its `cmap`, read with a stdlib reader: all of
  Latin-1, 127 of Latin Extended-A's 128, no Cyrillic: `Locales` the eight Latin locales.
- **Light and controls**: electric sparks for sparkles (`mote.png`, teal and pink); the title's ribbon brass with a
  spark gliding in; tabs of gunmetal edged in brass, the chosen one teal-lit with a pink gem light at its outer end;
  buttons of teal enamel (Primary), gunmetal (Plain), magenta (Danger); sections snap in with an overshoot
  (`Motion.Ease.Cascade = "outBack"`).

### The data (`Panel.Gizmo`)

```lua
Gizmo = {
  Open = {
    Reveal = { from, to },        -- the panel shown (smoothstep); `to` is OpenTime, by BUDGET (0.95)
    Plates = { Texture, Color, Alpha, Count, Start, Slide, Stagger, Overshoot, Away = { , } },
    Pistons = { Texture, Color, Alpha, Thickness, Reach, Length },  -- Length: the whole art's length in units
    Gears = { Texture, Alternate, Color, Alpha, Count, Size = { , }, Born = { , }, Pop, Spin, Away = { , } },
  },
  Close = {
    Hide, Vanish = { , }, Fade = { , },
    Plates = { Texture, Color, Alpha, Count, In = { , }, Fold = { , }, Stagger, Bar, Squeeze, Wobble },
    Gears = { Texture, Alternate, Color, Alpha, Count, Size = { , }, Born = { , }, Pop, Spin,
      Fling = { Speed = { , }, Gravity, Spin } },
    Fizzle = { At, Shake, Decay, Rate,
      Arcs = { Texture, Color, Alpha, BlendMode, Count, Length, Width, Flicker, Time },
      Sparks = { Texture, Colors, Alpha, BlendMode, Count, Speed = { , }, Life = { , }, Length, Width, Gravity, Angle,
        Spread },
      Smoke = { Texture, Color, Alpha, BlendMode, Count, Size = { , }, Growth, Rise = { , }, Life = { , }, Spread } },
  },
}
```

Keys: `ns.Gizmo.KEYS`, `OPEN_KEYS`, `OPEN_PLATES_KEYS`, `PISTONS_KEYS`, `GEARS_KEYS` (an opening's), `CLOSE_GEARS_KEYS`, `CLOSE_KEYS`,
`CLOSE_PLATES_KEYS`, `FLING_KEYS`, `FIZZLE_KEYS`, `ARCS_KEYS`, `SPARKS_KEYS`, `SMOKE_KEYS`. **`ns.Gizmo:Check(spec)`**
as the siblings': unknown keys, non-tables, each value's kind, what a run needs (whole plate `Count`s, a `Slide`, the
plates' and gears' `Away`, the gears' `Born`, `Size` and `Pop`, `Hide`, `Vanish` ending by `Hide`, `Fade`, the close's
`In` and `Fold`, a fling's `Speed`, the fizzle's `At`, the arcs' `Time`, the sparks' and smoke's ranges) the fold's `Stagger` steps ending before `Fold` does, and `Reveal`
by `BUDGET` — the lessons of the forge's and bloom's reviews built in from the start. `Alternate` (a second gear's art)
and `Colors` are names BetterBags' `Check` does not walk; `tools/spec/gizmo_spec.lua` resolves every shipped theme's
`Colors`.

### The engine (`ns.Gizmo`, `themes/next/Gizmo.lua`)

**Assembling** (`Unfold`):
- The plate in `Count` bands down the body, band `i` its slice of the art (v from `i / Count`), the first from the inner
  side and then alternately; each starts `Start + Stagger i`, its offset across `(1 - e) w` (`e` an ease out and back of
  how far through `Slide` it is, `Overshoot` its spring), so it shoots in from just past its side, passes its place and
  settles. Gone over `Away`.
- A piston per band: from the band's trailing edge to its cylinder `Reach` past the side it came from (the art's right
  end, the cylinder, there: the art turned over on the inner side), hidden while the band is still past it, pulled back
  to the cylinder over `Away`. Drawn at its own scale (`Length` units for the whole art), cut from the cylinder's end:
  a shorter rod shows less of its chrome, never a squashed cylinder.
- Gears: each on an edge of the body at random, popping in springily (an ease out and back past its size) from its
  birth over `Pop`, turning `Spin` degrees a second, each the other way from the last, its art alternating `Texture` and
  `Alternate`; faded over `Away`.

**Folding up and fizzling out** (`Raise`, then `Linger`):
- The plate comes up over the panel over `In` as the panel fades over `Vanish`, hidden at `Hide`.
- Its bands fold toward the body's middle over `Fold`, the outer ones first (`Stagger` per step in from the edge): each
  band's middle moves to the body's, its height to `Bar / Count`, its width to `Squeeze` of the body's, wobbling up to
  `Wobble` degrees (the sine of how far through, each band the other way).
- Gears pop in along the bar, spinning; from `Fizzle.At` they are flung off (straight up give or take 35 degrees, at
  their speed, falling under `Gravity`), from the turn they had then tumbling at `Fling.Spin`, alternately either way.
- At `Fizzle.At`: the plate and the gears still on it shaken across (`Shake`, dying over `Decay`, `Rate` a second);
  arcs over the bar, each at a place and angle of its own, flickering at `Flicker` a second (shown only while the sine
  is up), fading over `Time`; sparks from the bar along `Angle` give or take `Spread`, streaked and falling; a puff of
  smoke (`Count` puffs born over 0.1 s, across `Spread`, rising, swelling to `Growth`, thinning). Over `Fade` the plate
  and gears fade; sparks and smoke keep their own lives.

**Races - Gnome's numbers**: open five plates 0.06 apart over 0.24 each, pistons 46 out, ten gears by 0.35, the panel
shown 0.5 to 0.85, all gone by 0.95; close hidden at 0.2, folded by 0.62 into a bar 36 tall and 0.62 wide, short-circuit
at 0.66, faded by 1.3, the last smoke by 1.86. **Flashes**: the arcs flicker about three times in their 0.32 s, each
120 x 30 over the bar, never the bag: local, as the forge's flashes are (the copied rule "Count Every Flash a Theme Can
Make").

### Coverage

- `tools/spec/gizmo_spec.lua` (42): loading; `Check` (whole, unknown keys and non-tables, the budget and `Vanish` by
  `Hide`, whole plates and every window, range and time, few parts, every shipped theme and its palette names); the
  say, times, clear times, keys; the layer; assembling (the reveal, the bands and their slices, sliding from alternate
  sides one after another and springing past, the pistons from `Reach` past their side, their cylinder outward and
  pulled back, the plates fading, gears on the edges popping past their size and spinning each their way, fading, the
  panel's scale, mirrored exactly, quads the right way round, lingering, a theme going); folding and fizzling (covering
  and the vanish, folding into the bar outer first, squeezed and wobbling, gears along the bar flung off, shaking,
  flickering arcs, sparks, smoke, the fade, mirrored, lingering); runs (pool, a failed Begin, ReleasePanel, a failing
  lingering run, Init).
- `tools/spec/herald_hooks_spec.lua` (45, 3 new): on BetterBags' real backpack and bank, assembling in place and saying
  it has shown at its Reveal's end; folding where it stands, hidden at `Hide`, the contraption lingering and given back
  as it opens again; mirrored on the bank; the engines in TOC order and `OnError` on all four.
- BetterBags' own checks of this addon's themes, all four (Check, panels, pixels); luacheck clean.
- Storyboards from the real engine (`tools/spec/gizmo_dump.lua`): full and small, open and close. Seen there and
  changed: the arcs and sparks were too small to read (now 120 x 30 arcs, 30 sparks 6 wide).

### The bug review

An independent review of `Gizmo.lua` and its theme data (each finding reproduced by a failing spec) found no error the
hooks could hit; each finding was fixed test-first:

1. **F1 (seen with the shipped numbers)**: the piston's art was stretched over the rod's length, so its brass cylinder
   squashed to nothing as the piston pulled back and stretched in the overshoot; now drawn at its own scale (`Length`),
   cut from the cylinder's end.
2. **F2**: a fold whose `Stagger` steps start a band after `Fold` ends folded it backwards (no error: smoothstep with
   its ends reversed); now refused by `Check`.
3. **F3**: a flung gear's tumble was scaled from its spin, so a gear that did not spin before never tumbled; now it
   tumbles at `Fling.Spin` from the turn it had.
4. Minor: `Check` took `Away` on a closing's gears and `Fling` on an opening's, which nothing reads; now each phase's
   gears have their own keys.

Left as it is: sparks and smoke are not faded by `Fade` (they keep their own lives, so smoke can outlive the
contraption, on purpose).

### Not done, not known

- **Not seen in game**: the look, the font, the cost of a run (an open about 25 quads, a close about 55).
