---
paths:
  - "themes/next/Hex.lua"
  - "themes/next/Troll.lua"
  - "tools/next_troll.py"
  - "tools/spec/hex_spec.lua"
  - "tools/spec/hex_dump.lua"
---

## 44. The Races - Troll theme and its engine (`themes/next/Troll.lua`, `themes/next/Hex.lua`)

Asked (the user): "make another really, really fancy theme for trolls. do some research on darkspear troll architecture
(echo isles, sen'jin, tiki masks, voodoo fetishes, bamboo), and make it really glam like the others, with cool open and
close animations (maybe open is a voodoo mask that cackles and spits out the window in green smoke, and close is it being
hexed into a frog that hops away?) be super creative here. go nuts."

A new theme, key `RacesTroll` ("Races - Troll"; the classic theme `themes/Troll.lua` is Sonata's, a separate registry).
Its engine is this addon's own, the nineteenth `HeraldHooks.lua` drives through `ns.PanelEngines`. TOC order: Herald,
Forge, Bloom, Gizmo, Prism, Howl, Rift, Beacon, Magma, Tide, Scrap, Brush, Hatch, Chisel, Sunfire, Wardrum, Grave,
Stampede, Hex, Jackpot (Races - Goblin, next-themes-goblin.md §45), Siphon (Races - Nightborne, next-themes-nightborne.md §46), Avalanche (Races - Highmountain, next-themes-highmountain.md §47), Hunt (Races - Mag'har Orc, next-themes-maghar.md §48), Soar (Races - Zandalari Troll, next-themes-zandalari.md §49), Caravan (Races - Vulpera, next-themes-vulpera.md §50), Tangle (Races - Haranir, next-themes-haranir.md §51), Glaze (Aero Glass, next-themes-aeroglass.md §52), Genie (MacOS - Light, next-themes-macoslight.md §53), Expose (MacOS - Dark, next-themes-macosdark.md §54), Gilt (Art Deco, next-themes-artdeco.md §55), Zephyr (Races - High Order Skyborne, next-themes-highorderskyborne.md §56), Tempest (Races - Windshaper Skyborne, next-themes-windshaperskyborne.md §57), then the hooks; next-themes-human.md §26 has the family's contract. The hooks needed no code change, only
their header comment. It was built after Tauren (§43) with every finding of Tauren's four bug reviews as a requirement.

### The look (`themes/next/Troll.lua`, `tools/next_troll.py`, `textures/next/Troll/`)

Per the Warcraft wiki (warcraft.wiki.gg: Echo Isles, Darkspear tribe, Sen'jin Village, Voodoo, Bwonsamdi, Hex, Troll
(playable), Loa, Darkspear Isle; read 2026-11-17, quotes as the page text gives them): Darkspear Isle is "Covered in a
network of huts and bridges, this jungle island"; the Echo Isles a "small cluster of tropical landmasses", Zalazane's
"tainted fetishes, ju-ju heaps"; voodoo "a dark and powerful form of magic", "Enchanted tiki can be created by placing a
soul of the fallen into a mask"; witch doctors "transform their enemies into frogs, raptors, and other animals"; Hex
"Transforms the enemy into a frog for 1 min."; Bwonsamdi keeps "a wall of laughing masks stretching out of sight"; trolls
have "long, protruding tusks", skin "pale, ghostly blue to bruised purple to sickly green".
- **Not on the pages read:** any palette, any emblem (the Troll crest is only an image), bamboo, thatch, a tiki carving
  style, war paint, mask shapes but Bwonsamdi's. Not read: Troll, Durotar, Darkspear Hold. The palette (jungle teal,
  bamboo, palm thatch, carved tiki wood, bone, voodoo purple, mojo green, torch fire), the bamboo and thatch, the masks'
  carving, the emblem and the cackling mask are this theme's own; no game crest or art is copied. No hanging banners or
  cloth: the fetishes stand on stakes, the thatch lies on its rail.

**At rest:**
- **Body:** plaited palm-leaf matting in deep jungle teal (`body.png`, 256, a faint twill weave; average luminance 0.145),
  dark enough for bone text and quiet behind items.
- **Frame:** down the inner side a lashed bamboo pole (raised nodes with dark bands, grain, a highlight on its left, cord at
  every other node) with a thin carved tiki strip (`frame.png`; `frame_outer.png` its outer-side drawing); along the top a
  bamboo rail with three rows of palm blades lying on it, their feet under the rail (`top.png`); along the bottom a lashed
  rail (`base.png`); solid lashed joints with a small tiki face on the corners (`corner_*.png`).
- **By the title:** the emblem, a carved voodoo mask with upturned tusks and mojo-green eyes in a ring of bamboo and bone, a
  soft mojo halo pulsing behind it (96 across; the first was a bright blob over the top left).
- **In the feather:** a tiki totem on a stake, its eyes glowing (`Pulse`); a bamboo torch, its flame flickering (`Flicker`);
  the hex's frog waiting at the foot, blinking now and then (`Blink`: `frog_sit.png` has its lids shut and `frog_eyes.png`
  is its open eyes, so the blink hides the eyes); mojo motes and jungle leaves drifting down the feather and faintly behind
  the items (BetterBags' `Panel.Snow`), gusts now and then. The torch's glow reaches 137 out from the inner edge.
- **Small parts:** tabs of bamboo-lashed dark wood, the chosen one painted voodoo purple with a mojo line; buttons of
  bamboo, plain wood, blood red for danger.
- **The engine's art:** the mask's face (`mask.png`, its mouth an open gap with upper teeth), its separate jaw (`jaw.png`,
  its lip on the face's mouth line, row 150 of 256, when shut) and its eyes' glow on the face's canvas (`mask_eyes.png`);
  the frog (`frog.png`, 512 x 128, four poses facing left: sit, crouch, leap, land; drawn as one silhouette); four hex
  glyphs (`hexglyph.png`); smoke and sparks.

**Text:** Kavoon (Sorkin Type; titles) and Gudea (Agustina Mingote; sections, tabs), SIL Open Font License, from
google/fonts, in `fonts/troll` with their licenses. Both have basic Latin and every accented letter of the eight Latin
locales (the standard-library `cmap` reader), so both are drawn in the Latin locales only.

### The data (`Panel.Hex`)

```
Hex = {
  Open = { Reveal, Away, Margin,
    Mask   = { Texture, Jaw, Eyes, Color, EyeColor, Alpha, BlendMode, Size, MaxShare, Mouth, JawAt, In, Out },
    Cackle = { Time, Chomps, Open, Shake, Tilt },
    Spit   = { Texture, Color, Alpha, BlendMode, Tile, Time, Overshoot, Open },
    Smoke  = { Texture, Colors, Alpha, BlendMode, Count, Size = { , }, Life, Rise, Drift, Growth },
    Sparks = { Texture, Colors, Alpha, BlendMode, Count, Size = { , }, Life, Speed = { , } } },
  Close = { Hide, Vanish, Margin,
    Body  = { Texture, Color, Alpha, BlendMode, Tile, In },
    Hex   = { Texture, Frames, Colors, Alpha, BlendMode, Count, Size = { , }, Time, Spin, Radius },
    Morph = { Time, Squash, Wobble, Color, To },
    Frog  = { Texture, Frames, Color, Alpha, BlendMode, Size, MaxShare, Hops, Height, Time, Blink },
    Smoke = { as the open's } },
}
```

`Smoke.Life` and `Sparks.Life` take one number or a range. The file's header lists every default. **`ns.Hex:Check(spec)`**
works as the siblings' does (unknown keys, kinds, every window from 0, `MIN_SPAN` 0.03, finite numbers, ranges in order).
It also refuses: `Reveal` ending after `BUDGET` (0.95); `Away` or `Body.In` shorter than `FADE_TIME` (0.12); a
`Mask.EyeColor` the theme has no colour for, a `Mask.Jaw` or `Mask.Eyes` it has no texture for (`Check(spec, theme)`,
against the given theme or else the one in use: BetterBags' own `Check` knows none of the three); the cackle too short for its `Chomps`, starting before the mask's
`In`, or not done by the spit's start; the spit starting before the mask is in or not at rest by `Reveal`'s start; the
mask's `Out` before the spit's start or its `In` end; `Away` from before `Reveal`'s end; `Vanish` ending after `Hide`;
`Body.In` not up by `Vanish`'s start; the hex not starting before the morph or not reaching into it; the morph starting
before `Vanish` ends; the frog starting before the morph's middle, too short for its `Hops`; a `Blink` under `MIN_SPAN`.
The spit's `Overshoot` is held to `Margin` where it is drawn (it depends on the body's size).

### The engine (`ns.Hex`, `themes/next/Hex.lua`)

The family's means (pooled 1 x 1 textures on its own layer, `DIALOG` level 47, moved with `SetVertexOffset`, mirrored
about the body's middle on a panel on the left of the screen). Two rules from Tauren's reviews run through it: **every
fade is by time** (at least `FADE_TIME`, over several frames at 30 a second; where two fades meet the gentler is taken),
and **everything travelling to a target** (the spat bag's corners, the morphing body's corners, a glyph, the frog) is
bounded in its whole speed by `TRAVEL_SPEED` (5000 units a second, scaled), its window drawn out when it would be faster.

**Opening** (`Unfold`): the mask swells in over the body's middle out of a few puffs of smoke (`outBack`), its eyes lighting
after its face; at most `MaxShare` (0.6) of the body's least side, and no larger than keeps it, its jaw at its widest,
turned and shaken, inside the body grown by `Margin`. It cackles: `Chomps` laughs, each its own seeded length and strength,
the jaw dropping quickly and snapping shut, the mask leaning into each laugh one way then the other, rising and shaking,
dying away, its eyes flaring with each, a puff of smoke popping from the mouth. Then the jaw drops wide and the bag's own
art (tiled at 256, as the panel's fill) grows out of the mouth to the body's rect, overshooting and settling, its height
lagging (jelly), in a gust of green smoke and sparks; the mask shrinks and fades behind it; the panel shows under it over
`Reveal`.
- **From the storyboards:** at 30 frames a second the jaw is open and shut on alternate frames: it reads as a laugh.

**Closing** (`Raise`): the body's art (tiled at 256) as a grid of cells so it can wobble; the panel fades under it over
`Vanish` and hides at `Hide`. Hex glyphs set off from round the body one after another and spiral in to its middle (0.35
turns: the speed bound), spinning and shrinking, and the body flashes toward mojo green as they meet. It wobbles like
jelly (each corner its own way, out of phase), squashes down on its bottom line, bulges, pinches its corners in and
rounds into a blob as it shrinks to the frog's spot, darkening; a burst of smoke hides the swap and the frog pops up in
its place. The frog sits, gulps (`Blink`: its sheet has no shut-eyed pose, so its height dips), then hops `Hops` times
toward the inner side, each hop longer and a little higher: a crouch, a stretched leap in an arc, a squashed landing on the
bottom line with a puff of smoke; the last hop, at least `Margin` long, takes it out: whole to the top of its arc, then fading
evenly by time (at least `FADE_TIME`) to nothing as its leading edge reaches the body grown by `Margin`, so it is never
cut.
- **From the storyboards:** the first close read as a curtain dropping (the body only squashed); the bulge, the pinched
  corners and the blob were added for it.

### The theme's numbers and why

- **Open:** the mask 230 across (at most 0.6 of the least side), in over 0 to 0.12, out over 0.66 to 0.84; the cackle over
  0.1 to 0.46, four chomps, the jaw dropping 0.22, shaking 5, leaning 10; the spit over 0.46 to 0.72 (moved so it fits under
  the speed bound on a full bag), overshooting 0.04, the jaw open 0.3; 30 puffs in mojo greens (`MojoDeep`, `Mojo`) at 0.45,
  16 sparks; `Margin` 40; `Reveal` 0.72 to 0.9, `Away` 0.9 to 1.02 (in the linger: see the review). Under the 1 s a bank waits for its panel to show.
- **Close:** the body up over 0 to 0.12, the panel fading 0.12 to 0.2 and hidden at 0.2; 12 glyphs 36 to 56 across in mojo and
  voodoo purple over 0.04 to 0.46, spinning 300; the morph over 0.34 to 0.94, squashing 0.45, wobbling 18, toward mojo; the
  frog 80 tall (at most 0.35 of the least side) over 0.94 to 1.84, three hops up to 0.25 of the height, gulping 0.14; 24
  puffs in mojo and purple.
- **Cost:** at most 49 textures shown at once in an open and 69 in a close (on a 458 x 1000 bag). Not measured in game.

### Coverage

- `tools/spec/hex_spec.lua` (73; about 4 minutes): loading the shipped theme; `Check`; the layer; the mask swelling in,
  sized by `MaxShare` on a small bag, its eyes; the cackle's chomps, lean and shake dying, inside the body grown by
  `Margin`; the spit growing from the mouth to the body's rect, overshooting within `Margin`, its art where it lies at rest
  and tiled as the theme's fill, both sides; smoke and sparks seen and held; the reveal; lingering and `ClearTime`; the
  glyphs spiralling in; the morph's wobble, squash and blob toward the frog's spot, the swap under smoke; the frog's poses,
  hops, landings on the bottom line, toward the inner side, every point of it whole to the top of its last arc and
fading at most 0.35 a frame at 1/60 and 1/30 s (sampled every tenth of its width); release and pools (a pooled
  texture's gradient, coordinates and corners reset); the mirror image; odd data (zero counts, `Margin` 0, a body of
  nothing: everything drawn finite); smoothness (largest step 2.49 units and 0.019 of strength a 0.0005 s step) and frames
  at 1/60 and 1/30 s (at most 0.35 of a part's strength a frame at 30 a second at every tenth across each part,
  nothing left out).
  34 mutations (one for each requirement Tauren's reviews left, the rest for this one's), each caught.
- `tools/spec/herald_hooks_spec.lua` (4 new): the test hex checks clean; on BetterBags' real backpack, spat out where it
  rests and saying it has shown at its `Reveal`'s end; hexed where it stands, hidden at `Hide`, lingering and given back as
  it opens again; mirrored on the bank; the engines in TOC order, with `OnError` on all nineteen.
- Storyboards from the real engine (`tools/spec/hex_dump.lua`).

### The bug review

An independent review of `Hex.lua`, its data and specs (probes on a full and a small bag, 220 wide, both sides,
`Margin` 0): the frog's mirrored frames and gradient, the mask's reach, the spit's containment, the morph (it never
folds), release, `Init`, a theme changed mid-run all clean. Fixed test-first, each test failing on its own mutant:

1. **On a small bag the frog dissolved at the bag's edge** and made its last hop unseen: its fade by time began as its
   leading edge crossed the body's inner edge, which on a 151.2- or 220-wide bag happens on the hop before the last, so it
   faded sitting there and leapt out at no strength (0.29 s of hops drawn at 0; the spec asserted the leading edge, on a
   400-wide body only). Every hop but the last now lands it whole inside the body, and the fade falls on the last hop.
   Tests: on the shipped numbers on all three widths, both sides and `Margin` 0, it is drawn at 0.5 of its strength or
   more whenever it is on the ground inside the body and as its last hop starts.
2. **The panel's own title, search box, buttons and ornaments popped within a frame or two**: the spat bag faded over
   `Away` in 0.05 s and the hexed body came up over `Body.In` in 0.04 s, both over what the panel draws on its fill; the
   frame test had left them out ("the panel shows the same art under it": true of its fill only). Both take at least
   0.12 s now (`Check` holds them to it), and the frame test leaves nothing out. Tauren's engine had the same pattern
   and was fixed the same way (§43).
3. **`Check` took a misspelled `Mask.EyeColor`**, and `Begin` then raised "the Next theme has no color named ...", which
   turns the hooks off for the session. Hex's own `Check` names it now, and an unknown `Jaw` or `Eyes`.

A second review of those fixes found the frog still fading too soon, fixed test-first: on a full bag it dissolved while
rising on its last hop (from 0.79 to 0.23 of its strength by the top of its arc), and with `Margin` under about 0.6 of its
size a frog sitting inside the body was half cut by the gradient. Now it is whole to the top of its last arc and fades by
time from there until its back edge is past the cut (the last hop's air time drawn out to give that at least
`FADE_TIME`; on a full bag 1.00 at the top, 0.81, 0.53, 0.25, gone, a frame at 30 a second); every landing before the last
stays clear of the cut's gradient; every hop is longer than the one before (`HOP_GROW`); a `To` near the inner side moves
the frog's spot out so every earlier hop is at least `MIN_HOP` (0.5) of the frog. Tests: whole to the top of the last arc
(all three widths, both sides, `Margin` 0 and 40, one hop on a 40-wide body); a landed frog whole; no hop straight up and
each longer than the last for `To` 0 to 1.

A third review found the last hop's fade still uneven: the cut's gradient took the gentler of the two fades only at
each part's ends, linear between, so a point on the frog fell from 0.99 to 0.47 in one frame at 30 a second, and its
leading part was already cut at the top of the arc. The frog is no longer cut at all: its way ends where its leading edge
meets the body grown by `Margin`, and it fades evenly by time before then (the worst drop now 0.28 a frame). On bodies
12 to 40 wide its spot stays inside the body and `MIN_HOP` gives way. The frame tests sample every tenth of a part (they
compared each part's strongest end before). The fix removed state rather than adding it, and was not reviewed again.

### The tiling origin

Found by the Windshaper review (§57), fixed test-first (the test seen red): the spat bag and the hexed body's cells tiled the body's art from the body's top left, while BetterBags tiles `Panel.Fill` from the fill's own corner (`panel:FillRect()`, BetterBags next/panel.lua; OVERREACH past a docked full bag's screen edge on the LEFT, and moved by `FillInsets`), so on the bank the art jumped as the run handed over to the panel or took over from it. `runProto:art` now tiles from the fill's corner on the screen (never mirrored), else the body's (a panel without `FillRect`, or one returning nil), as Tempest does (§57). The test (`hex_spec.lua`, "tiles the spat bag and the body's cells from where the panel's own fill starts ...") checks every body-art piece's texture coordinates at its corners against a fill corner moved off the body's on both sides and above its top, both sides, both phases; a run ignoring the fill's top, or tiling from the body's left, fails it (each mutant seen red). No other piece uses `art`.

### Not done, not known

- **Not seen in game:** the look, the fonts at the UI scales the pixel rules cover, the cost, the feather's pieces in BetterBags' layout (they were
  placed in the art builder's own mock).
- **On a body 40 wide or less** the hops before the last are shorter than `MIN_HOP`.
- **On a small bag** the frog sits right of the middle, where its hops fit.
- **The frog's blink is a gulp** (its height dips): the sheet has no shut-eyed pose, and a fifth frame would make it no
  power of two.
- **The hex's green flash barely shows** on the dark body art; the swap's smoke billows above the frog's spot more than
  over it; at the spit's widest the jaw stands visibly apart from the face.
- **Mirrored art:** on a panel on the left of the screen the frog and the glyphs are flipped, so they read lit from the
  top right (as Stampede's kodos).
- **Per-frame garbage tables** (as the siblings').
