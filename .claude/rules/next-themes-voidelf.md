---
paths:
  - "themes/next/Rift.lua"
  - "themes/next/VoidElf.lua"
  - "tools/next_voidelf.py"
  - "tools/spec/rift_spec.lua"
  - "tools/spec/rift_dump.lua"
---

## 32. The Races - Void Elf theme and its engine (`themes/next/VoidElf.lua`, `themes/next/Rift.lua`)

Asked (the user): "we need to make another really, really fancy theme for void elves. do some research on void elf
architecture (telogrus rift, ren'dorei twisted quel'dorei styling), and make it really glam like the others, with cool
open and close animations (maybe open is the window tearing out of a void rift with whispering tendrils, and close is it
collapsing into a singularity and being swallowed by a black hole?) be super creative here. go nuts."

A new theme, key `RacesVoidElf` ("Races - Void Elf"; the classic Sonata theme of that key is in another registry). Its
engine is this addon's own, the seventh `HeraldHooks.lua` drives through `ns.PanelEngines` (TOC order: Herald, Forge,
Bloom, Gizmo, Prism, Howl, Rift, then Beacon for Races - Lightforged Draenei, next-themes-lightforged.md §33, then the
hooks; next-themes-human.md §26 for the family's contract).

### The look (`themes/next/VoidElf.lua`, `tools/next_voidelf.py`, `textures/next/VoidElf/`)

Per the Warcraft wiki: the ren'dorei ("children of the Void") are Magister Umbric's exiled blood elves, transformed in an
encounter with Void ethereals, who made the Telogrus Rift their base; the wiki does not describe its buildings. Their
look in game and in their heritage armor: quel'dorei (Silvermoon) elegance in tarnished silver, deep blues, blacks and
purples, a "galaxy" sheen, tentacles. Drawn from that.

- **The void** (`body.png`, every surface): indigo-black space with faint violet and teal nebulae and pinprick stars,
  dark so text reads.
- **Frame**: a quel'dorei silver rail of sweeping leaf curls set with void gems, a tendril winding round it, down the
  inner side (`filigree.png`, 24 wide, a tile every 192); Silvermoon's sweeping elven arches along the top (`arch.png`,
  24 tall, a tile every 96); a silver band with glowing void runes along the bottom (`trim.png`); by the title the
  ren'dorei crest, a silver leaf-crest cradling a void orb (`crest.png`, 56), its violet light breathing (`Pulse`). In
  the feather (a full bag): a small rift turning slowly (`swirl.png`, `Spin`) in a breathing glow, and two void
  tentacles (`curl.png`) swaying at the bottom (`Sway`, out of step). A small bag: the rail down both sides and silver
  filigree at each corner, each corner's its own image lit from the top left (`corner_tl.png` ... `corner_br.png`).
- **Text**: a pale lavender (`Text`, `TextSoft`, `Muted`), accents void violet (`Gold`), links starlight teal; display
  roles in Uncial Antiqua (`fonts/voidelf`, Astigmatic, SIL OFL, `UncialAntiqua_OFL.txt`; one weight). Its `cmap`, read
  with a stdlib reader: all of Latin-1, 127 of Latin Extended-A's 128; no Cyrillic: `Locales` the eight Latin locales.
- **Light and controls**: stars in violet, starlight and silver for sparkles; a silver ribbon with a star gliding in;
  tabs of indigo plate, the chosen one void violet; buttons of void violet (Primary), indigo (Plain), crimson-magenta
  (Danger).

### The data (`Panel.Rift`)

```lua
Rift = {
  Open = {
    Reveal = { from, to },        -- the panel shown (smoothstep); `to` is OpenTime, by BUDGET (0.95)
    Rift = { Texture, Color, Alpha, BlendMode, Width, Height (a share of the body), Tear = { , }, Light = { , , , } },
    Strips = { Texture, Color, Alpha, BlendMode, Count, Tile, Unfurl = { , }, Stagger, Away = { , } },     -- need Rift
    Tendrils = { Texture, Color, Alpha, BlendMode, Count, Length = { , }, Width, Segments, Born = { , }, Grow, Curl,
      Wave, Speed, Away = { , } },                                                                       -- need Rift
    Whispers = { Texture, Frames, Colors, Alpha, BlendMode, Count, Size = { , }, Born = { , }, Life, Drift },  -- Rift
  },
  Close = {
    Hide, Vanish = { , },
    Pieces = { Texture, Color, Alpha, BlendMode, Cells, Jitter, Tile, In = { , }, Pull = { , }, Stagger, Swirl,
      Stretch },
    Hole = { Texture, Color, Alpha, BlendMode, Size, Light = { , , , } },
    Disk = { Texture, Color, Alpha, BlendMode, Size, Spin, Light = { , , , } },
    Flash = { Texture, Color, Alpha, BlendMode, At, Size, Time },
  },
}
```

Keys: `ns.Rift.KEYS`, `OPEN_KEYS`, `TEAR_KEYS` (the open's `Rift`), `STRIPS_KEYS`, `TENDRILS_KEYS`, `WHISPERS_KEYS`,
`CLOSE_KEYS`, `PIECES_KEYS`, `HOLE_KEYS`, `DISK_KEYS`, `FLASH_KEYS`. **`ns.Rift:Check(spec)`** as the siblings': unknown
keys, non-tables, each value's kind, what a run needs (whole counts, sizes, the rift's `Height` a share from more than
nothing to 1, every window, range and envelope, `Jitter` from 0 to under 0.45 of a cell, cells of at least 8, `Tile`
more than nothing, `Stretch` nothing or more, every stagger nothing or more and shorter than its time, art for every
part), what comes out of the rift without one, the strips there until `Reveal`'s end, the pieces up from no later than `Vanish`'s start to no later than `Hide` and pulled no earlier than they are up, `Vanish`
ending by `Hide` and `Reveal` by `BUDGET`. `Colors` lists are names BetterBags' `Check` does not walk;
`tools/spec/rift_spec.lua` resolves every shipped theme's.

### The engine (`ns.Rift`, `themes/next/Rift.lua`)

- **Torn out of a rift** (`Unfold`): the rift at the body's middle, `Height` of its height tall and `Width` across, both
  growing over `Tear` (its height by its smoothstep, its width by that squared: a slit first, then a tear), in and out
  over its `Light`. The strips: the body cut into `Count` upright strips, each pulled out of the slit to its place over
  `Unfurl` (eased out), from `Unfurl[1]` plus `Stagger` times how far its middle is from the body's over half the body
  (the nearest first): across from the middle line and from the rift's height to the body's; the body's art on them
  (`Tile` units to a repeat from where the panel's own fill starts on the screen, `panel:FillRect()`, else the body's
  top left, as drawn, loaded `REPEAT`), faded over `Away`. The tendrils: each from a
  place at random on as much of the rift's line as has torn by its birth, out to one side (leaning up to 25 degrees), growing to its `Length` (shortened until it stays inside
  the body, half its width in, at every phase of its wave) over `Grow` (eased out) from its `Born`, as wide as it has
  grown, drawn as `Segments` quads along a curve, each turned further (`Curl` degrees by its tip,
  curling either way) and a wave running down it (`Wave` degrees at the tip, `Speed` a second, 0.7 of a radian a
  segment), tapering from `Width` to 0.15 of it at the tip (never a point: a quad of no shape has no way round), its art
  upright (base, v 1, at its root), faded over `Away`. The whispers: each from a place on as much of the
  rift's line as has torn by its birth, drifting out to
  one side (give or take 40 degrees) at `Drift` a second from its `Born`, one of the art's `Frames` side by side, in and
  out over its `Life` (half a sine). The panel's alpha is `smoothstep(Reveal)`.
- **Swallowed by a black hole** (`Raise`, then `Linger`): the body cut into triangles (`Cells`, `Jitter`, as Prism's mesh,
  the art the right way round on either side) that come up over `In` at the panel's strength as it began to close, as
  the panel fades over `Vanish`, hidden at `Hide`. Each falls into the hole at the body's middle from `Pull[1]` plus
  `Stagger` times its distance over the farthest's (the nearest first), over the rest of `Pull`: `e = x²` of the way in,
  `Swirl` degrees round by the end, stretched toward the hole (`(1 - e)(1 + Stretch e)`) and shrunk across (`1 - e`),
  darkening, fading over its last 0.15. The disk: `Size` across at the middle, turning `Spin` degrees a second, in and
  out over its `Light`; the hole over it, `Size` times its light across (so it collapses as it goes out); the flash at
  `At`, `Size` across, up over its first 0.15 of `Time` and dying away. The hole, disk and flash, like the pieces, at
  the panel's strength as the close began.

**Races - Void Elf's numbers**: open the rift (70 across, 85% of the bag tall) torn by 0.18; ten tendrils from 0.04
(110 to 210 long); fourteen runes up to 0.55, each for 0.45; twelve strips from 0.18, the last out by 0.62; the bag shown
0.5 to 0.85; the rift and tendrils faded by 0.86, the strips from 0.68 to 0.92 (over the panel as it comes in: the two
together cover the body), the last rune gone by 1.0. Close: the pieces (cells about 64) up by 0.12; the bag hidden
at 0.3; the hole (110) and disk (320, turning 230 degrees a second) up by 0.3; the pieces spiralling in from 0.14, 600
degrees round, the last by 1.2; the hole collapsed by 1.28; the flash 1.22 to 1.52.

### Coverage

- `tools/spec/rift_spec.lua` (57): loading; `Check` (whole, unknown keys and non-tables, the budget and `Vanish` by
  `Hide`, every window, range, envelope, count, share and size, staggers, what needs the rift, the pieces' times against
  the panel's, art for every part, few parts, every shipped theme and its palette names); the say, times, clear times,
  keys; the layer; torn out of a rift (the reveal, the rift tearing open, the strips pulled out of the slit nearest first
  to their places tiling the body, their art unflipped on either side, tendrils rooted on the rift growing to their
  length, reaching out and waving, whispers drifting out, one rune each, mirrored, the right way round, the panel's
  scale, lingering, a theme going); swallowed by a black hole (the fade, the pieces tiling the body with the art at its
  scale, spiralling in nearest first by `Swirl`, stretched and shrunk exactly, the hole growing and collapsing, the disk
  turning at `Spin`, the flash, a bag closed part shown, mirrored, the art unflipped on the left, the right way round,
  the panel's scale, lingering); the bug review's (below); runs.
- `tools/spec/herald_hooks_spec.lua` (54, 3 new): on BetterBags' real backpack and bank: torn out of the rift where it
  rests and saying it has shown at its Reveal's end; swallowed where it stands, hidden at `Hide`, the pieces lingering and
  given back as it opens again; mirrored on the bank; the engines in TOC order and `OnError` on all seven.
- BetterBags' own checks of this addon's themes, all seven; luacheck clean.
- Storyboards from the real engine (`tools/spec/rift_dump.lua`): full and small, open and close.

### The bug review

An independent review of `Rift.lua` and its theme data (each finding reproduced; 17 mutants) found; each fixed
test-first:

1. Tendrils and runes born before the rift had torn to their place (from 0.04, the tear growing until 0.18) came out of
   empty void, up to 471 past its tip. Now rooted within what has torn by their birth.
2. Tendrils reached past a small bag (up to 146 above a 300 x 218 one), over the world and a bag beside it. Now each is
   shortened to stay inside the body at every phase of its wave.
3. The strips faded over the panel coming in, together letting a quarter of the world through for 0.15 s; now they fade
   later (0.68 to 0.92), and `Check` refuses strips gone before `Reveal`'s end (the bag would blink).
4. A tendril's first frames drew full width on a sliver of length, its segments folding over. Its width now grows with
   it.
5. `Check` took a `Stretch` below nothing (pieces turned inside out) and cells of any size (millions of triangles); now
   `Stretch` nothing or more and cells at least 8.
6. A bag closed part shown got a full-strength hole, disk and flash; now at the panel's strength, as the pieces.
7. Tests that could not fail, each now caught by its mutant: both staggers (equal starts passed), each half of the pieces'
   `In` rule, the tendrils' curl, lean and taper, a whisper's rise, the flash's rise, a piece darkening and fading, the
   mesh's jitter.

Left as they are: about 1,300 tables a frame while the pieces fall (garbage, as the siblings'); the runes, rift, disk and
flash mirrored on a panel on the left, the spiral turning the other way there (everything mirrors).

### The tiling origin

The strips' and pieces' void now tiles from the panel's own fill's corner (`panel:FillRect()`, read once in `Begin`; it
reaches OVERREACH past a docked full bag's screen edge, and a `Panel.Fill` inset moves it), else the body's top left,
as Tempest (next-themes-windshaperskyborne.md §57) does, so on a docked bank the art no longer jumps where the strips
hand over to the panel or the pieces take over from it (`runProto:art`). A panel without `FillRect`, or with it
returning nil, keeps the body's corner. Covered by `tools/spec/rift_spec.lua` ("tiles the strips' and pieces' art from
where the panel's own fill starts"): a docked full bag on both sides, both phases, its fill's corner off the body's on
both sides and above its top; seen red on the left first, and a run ignoring the fill's top, using the body's left, or
not mirroring fails it.

### Not done, not known

- **Not seen in game**: the look, the font, the cost of a run.
