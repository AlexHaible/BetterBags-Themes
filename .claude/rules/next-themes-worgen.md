---
paths:
  - "themes/next/Howl.lua"
  - "themes/next/Worgen.lua"
  - "tools/next_worgen.py"
  - "tools/spec/howl_spec.lua"
  - "tools/spec/howl_dump.lua"
---

## 31. The Races - Worgen theme and its engine (`themes/next/Worgen.lua`, `themes/next/Howl.lua`)

Asked (the user): "we need to make another really, really fancy theme for worgen. do some research on worgen/gilnean
architecture (gilneas city, victorian gothic, wrought iron, gaslamps), and make it really glam like the others, with cool
open and close animations (maybe open is fog rolling in and parting under a full moon, and close is giant claw marks
raking across the window and tearing it to shreds?) be super creative here. go nuts."

A new theme, key `RacesWorgen` ("Races - Worgen"; the classic Sonata theme of that key is in another registry). Its
engine is this addon's own, the sixth `HeraldHooks.lua` drives through `ns.PanelEngines` (TOC order: Herald, Forge,
Bloom, Gizmo, Prism, Howl, then Rift for Races - Void Elf, next-themes-voidelf.md §32, then the hooks; next-themes-human.md §26 for the family's contract).

### The look (`themes/next/Worgen.lua`, `tools/next_worgen.py`, `textures/next/Worgen/`)

Gilneas City, per the Warcraft wiki and the lore: the capital of Gilneas, Victorian England in its architecture, dress
and accent; narrow cobbled streets of crowded gothic houses, iron lampposts, stone arches, the Light's Dawn Cathedral at
its heart. The kingdom's emblem, per the wiki's Gilneans page: a red circle bisected by a line with three upright lances,
on a grey field; the Icon of Gilneas is that rune on a shield scored by wolf claws.

- **The wallpaper** (`body.png`, every surface): faded Victorian damask on a near-black charcoal green, dark so text
  reads.
- **Frame**: a wrought-iron rail of scrolls with a fleur-de-lis bracket down the inner side (`rail.png`, 24 wide, a tile
  every 192); gothic tracery along the top, lancet arches with trefoils (`arch.png`, 24 tall, a tile every 96); a
  wrought-iron fence of spear-topped pickets along the bottom (`fence.png`), ground mist drifting through it on every bag
  (`mist.png`, a `Scroll` of 7 a second); by the title the Gilnean crest (`crest.png`, 56: the rune in red on grey in an
  iron roundel, scored by claws), a cold moonlight breathing round it (`Pulse`). In the feather (a full bag): a full moon
  (`moon.png`) above and a gas lamp post (`lamppost.png`) at the bottom, its light flickering (`Flicker`), and rain falling
  past it and faintly behind the items (BetterBags' `Panel.Snow`, `rain.png`, no spin; the Animation switch Snow, Leaves
  and Stars turns it off). A small bag: the rail down both sides and a wrought-iron bracket at each corner, each corner's
  its own image lit from the top left (`corner_tl.png` ... `corner_br.png`; Draenei's turned art flipped its light, §30).
  On a panel on the left of the screen BetterBags mirrors the art, so there the brackets' light is mirrored too.
- **Text**: a pale parchment (`Text`, `TextSoft`, `Muted`), accents gaslight amber (`Gold`), links moonlight; display
  roles in IM Fell English (`fonts/worgen`, Igino Marini, SIL OFL, `IMFellEnglish_OFL.txt`; one weight). Its `cmap`, read
  with a stdlib reader: all of Latin-1, 90 of Latin Extended-A's 128 (œ, Œ and Ÿ among them), the curly quotes, the
  ellipsis and the euro; no Cyrillic: `Locales` the eight Latin locales.
- **Light and controls**: embers of gaslight and motes of moonlight for sparkles; an iron ribbon with an ember gliding in;
  tabs of iron plate, the chosen one Gilnean wine-red; buttons of bottle green (Primary), iron (Plain), Gilnean red
  (Danger).

### The data (`Panel.Howl`)

```lua
Howl = {
  Open = {
    Reveal = { from, to },        -- the panel shown (smoothstep); `to` is OpenTime, by BUDGET (0.95)
    Fog = { Texture, Colors, Alpha, BlendMode, Count, Size = { , }, Roll = { , }, Part = { , }, Reach, Spread,
      Stagger, Spin, Grow },
    Moon = { Texture, Color, Alpha, BlendMode, Size, Down, Lift, Light = { up, full, fading, gone } },
    Beam = { Texture, Color, Alpha, BlendMode, Width, Light = { , , , } },   -- needs Moon
    Eyes = { Texture, Color, Alpha, BlendMode, Size, Gap, Down, Light = { , , , } },
  },
  Close = {
    Hide, Vanish = { , },
    Eyes = { ... as above },
    Claws = { Texture, Color, Alpha, BlendMode, Count, Gap, Width, Reach, Stagger, Linger = { , } },  -- needs Rakes
    Rakes = { { At, Time, Angle, Shift }, ... },                                                     -- needs Claws
    Shreds = { Texture, Color, Alpha, BlendMode, Length, Jitter, Tile, In = { , }, Fall = { , }, Push, Gravity, Spin,
      Stagger },                                                                                     -- needs both
  },
}
```

Keys: `ns.Howl.KEYS`, `OPEN_KEYS`, `FOG_KEYS`, `MOON_KEYS`, `BEAM_KEYS`, `EYES_KEYS`, `CLOSE_KEYS`, `CLAWS_KEYS`,
`RAKE_KEYS`, `SHREDS_KEYS`. **`ns.Howl:Check(spec)`** as the siblings': unknown keys (in each rake too), non-tables, each
value's kind, what a run needs (whole counts, sizes more than nothing, every window, range and envelope, `Jitter` from 0
to under 0.45 of a Length, `Tile` more than nothing, every stagger nothing or more and shorter than the time it is spread
over, art for every part), the shreds up from no later than `Vanish`'s start to no later than `Hide` and falling no earlier
than they are up, the rakes a list of tables each with an `At` of nothing or more, a `Time` more than nothing and an `Angle`, what
each part hangs on, `Vanish` ending by `Hide` and `Reveal` by `BUDGET`. `Colors` lists are names BetterBags' `Check`
does not walk; `tools/spec/howl_spec.lua` resolves every shipped theme's.

### The engine (`ns.Howl`, `themes/next/Howl.lua`)

- **Out of the fog** (`Unfold`): the moon at the body's middle across, `Down` below its top, rising `Lift` as its light
  comes up over `Light[1..2]` and going out over `Light[3..4]`. The fog: `Count` puffs on a jittered grid over the body
  (about as many across as down for its shape), each `Size` across, one of `Colors` in turn, turned at random and turning
  `Spin` degrees a second either way; each rolls in from `Reach` beyond the nearer side to its place (eased out), from
  `Roll[1]` plus up to `Stagger`, over the rest of `Roll`, up to its strength over the first 0.4 of it; then parts, from
  `Part[1]` plus `Stagger` times how far it is from the middle over half the body (the nearer the middle the sooner), over
  the rest of `Part`: pushed `Spread` away from the middle, growing by `Grow`, thinning to nothing. The beam: from the
  body's bottom up to the moon, `Width` across, its art's top (its brightest) at the moon, in and out over its `Light`.
  The eyes: two, `Gap` apart about the middle, `Down` below the top (kept inside a body shorter than that), `Size` across, the second's art flipped across, in
  and out over their `Light`. The panel's alpha is `smoothstep(Reveal)`.
- **Torn to shreds** (`Raise`, then `Linger`): the eyes as above. Each rake draws `Count` marks along its `Angle`
  (degrees, drawn for a bag whose inner side is on the left), `Gap` apart about a line `Shift` across from the body's
  middle, each from where its line enters the body, `Reach` before it, to `Reach` past where it leaves (a line that misses
  the body draws nothing), its art upright (base, v 1, where the claw strikes), drawn in over the rake's `Time` (eased
  out), `Stagger` after the claw before it; faded over `Linger`. The shreds: the body cut into strips between the first
  rake's lines (its marks on them, `Gap` apart, on beyond the marks across the body), each strip cut across every
  `Length` from a place of its own, each cut's two ends moved up to `Jitter` of a Length along the strip, every piece
  cut to the body (Sutherland-Hodgman, a corner on the one before dropped): convex pieces tiling the body exactly, drawn
  as a quad when four-cornered, else as triangles from the first corner, the body's art on them (`Tile` units to a
  repeat from where the panel's own fill starts on the screen, `panel:FillRect()`, else the body's top left, as drawn,
  so not flipped on a mirrored panel; loaded `REPEAT` both ways). They come up over
  `In`, at the strength the panel had as it began to close (a bag closed part shown), as the panel fades over `Vanish`,
  hidden at `Hide`. From
  `Fall[1]` plus up to `Stagger`, each flies away from the first rake's middle line (at least 0.6 of `Push`, and up to
  0.3 of it along its strip either way), falls under `Gravity`, turns about its middle at up to `Spin` degrees a second
  either way, all fading over the last 0.3 of `Fall`, gone at its end.

**Races - Worgen's numbers**: open the moon (220 across, 150 below the top, rising 40) up by 0.2; thirty puffs (260 to
420 across) rolled in by 0.34; the eyes 0.14 to 0.46; the fog parting from 0.42, gone by 0.92; the beam 0.3 to 0.88;
the bag shown 0.45 to 0.85; the moon set by 0.82. Close: the eyes 0 to 0.34; two rakes of four claws 40 apart at 0.07 (down from the top
inner side) and 0.18 (crossing it); the bag hidden at 0.36; its shreds (150 long) falling from 0.36, the last gone by
1.45. No flashes.

### Coverage

- `tools/spec/howl_spec.lua` (53): loading; `Check` (whole, unknown keys and non-tables, the budget and `Vanish` by
  `Hide`, every window, range, envelope, count and size, staggers, the rakes, what each part hangs on, the shreds' times
  against the panel's, art for every part, few parts, every shipped theme and its palette names); the say, times, clear times, keys; the layer; out of the fog (the reveal, the
  puffs over the whole body, rolling in from beyond the nearer side, parting from the middle out, their colors, the moon
  rising, the beam from the moon to the bottom, the eyes, mirrored, quads the right way round, the panel's scale,
  lingering, a theme going); torn to shreds (the fade, the eyes before the claws, each rake's marks along it, Gap apart,
  Reach past the body, drawn in and fading, the shreds tiling the body between the rake's lines with no corner twice,
  their art at its own scale, flying apart and falling, turning about their middles, mirrored, the right way round, the
  panel's scale, lingering; eyes kept inside a short body; a bag closed part shown; the art unflipped on the left; the
  art tiled from the panel's own fill's corner); runs
  (a failed `Begin` giving back what it took, counted against the layer).
- `tools/spec/herald_hooks_spec.lua` (51, 3 new): on BetterBags' real backpack and bank: out of the fog where it rests
  and saying it has shown at its Reveal's end; torn where it stands, hidden at `Hide`, the shreds lingering and given back
  as it opens again; mirrored on the bank; the engines in TOC order and `OnError` on all six.
- BetterBags' own checks of this addon's themes, all six; luacheck clean.
- Storyboards from the real engine (`tools/spec/howl_dump.lua`): full and small, open and close. Seen there and
  changed: the fog puff (thin tufts hid nothing: redrawn a dense billow, 260 to 420 across), the claw (a hairline read as
  a plain line: redrawn a dark torn gash with bright rims, drawn BLEND 44 wide), the moon (lowered to 150 below the top,
  where a full bag's top is the screen's, and set by 0.82 so it is gone from over the bag as it shows), the eyes larger.

### The bug review

An independent review of `Howl.lua` and its theme data (each finding reproduced) found; each fixed test-first:

1. The opening's eyes, `Down` 360, glinted below a small bag as short as 218 (its least height under this theme), over
   the world. Now kept inside the body.
2. A bag closed while still coming in (its alpha part way) was covered by shreds at full strength: a faint bag became a
   solid slab. The shreds now take the panel's alpha as the close began.
3. On a panel on the left of the screen the shreds' art was mirrored with them, flipped against the panel's fill. Now
   read from the body's left as drawn.
4. `Check` took shreds that came up after the panel had started to fade or after it hid (the bag blinked out), and a
   fall that began before they were up. Now refused.
5. `Check` took a part with no `Texture` (drawn as nothing, silently). Now refused.
6. Tests: the failed-`Begin` test could not fail (every pooled texture is hidden anyway; now it counts the layer's
   textures out of the pool, and fails with the release removed), and nothing read the art's coordinates on the left
   (now it does).

Left as they are: the shreds' corners are new tables each frame (measured with the textures stubbed: about 130 KB a frame
on the right and 250 KB on the left for about 1.1 s: garbage, not a bug, as Prism's). Not ours, noted: Prism's shards
likely share finding 2 (unchecked).

### The tiling origin

The shreds' damask now tiles from the panel's own fill's corner (`panel:FillRect()`, read once in `Begin`; it reaches
OVERREACH past a docked full bag's screen edge, and a `Panel.Fill` inset moves it), else the body's top left, as
Tempest (next-themes-windshaperskyborne.md §57) does, so on a docked bank the art no longer jumps where the shreds take
over from the panel. A panel without `FillRect`, or with it returning nil, keeps the body's corner. Covered by
`tools/spec/howl_spec.lua` ("tiles the shreds' art from where the panel's own fill starts"): a docked full bag on
both sides, its fill's corner off the body's on both sides and above its top; seen red on the left first, and a run
ignoring the fill's top, using the body's left, or not mirroring fails it.

### Not done, not known

- **Not seen in game**: the look, the font, the cost of a run, the rain through `Panel.Snow` on a race theme.
- **The cost of a run**: a full bag's close takes about 160 to 220 textures (110 to 160 shreds), its open about 35.
