---
paths:
  - "themes/next/Soar.lua"
  - "themes/next/Zandalari.lua"
  - "tools/next_zandalari.py"
  - "tools/spec/soar_spec.lua"
  - "tools/spec/soar_dump.lua"
---

## 49. The Races - Zandalari Troll theme and its engine (`themes/next/Zandalari.lua`, `themes/next/Soar.lua`)

Asked (the user): "just like we had other snazzy themes in betterbags for glitch, frozen, papercraft, etc, we need to make
another really, really fancy theme for zandalari trolls. do some research on zandalari architecture (dazar'alor, golden
ziggurats, loa idols, jade and gold), and make it really glam like the others, with cool open and close animations (maybe
open is the window rising from the top of a golden pyramid in a burst of loa light, and close is a pterrordax swooping in
and carrying it off into the sky?) be super creative here. go nuts."

A new theme, key `RacesZandalari` ("Races - Zandalari Troll"; the classic theme `themes/ZandalariTroll.lua` is Sonata's, a
separate registry). Its engine is this addon's own, the twenty-fourth `HeraldHooks.lua` drives through
`ns.PanelEngines`. TOC order: ... Jackpot, Siphon, Avalanche, Hunt, Soar, Caravan (Races - Vulpera, next-themes-vulpera.md §50), Tangle (Races - Haranir, next-themes-haranir.md §51), Glaze (Aero Glass, next-themes-aeroglass.md §52), Genie (MacOS - Light, next-themes-macoslight.md §53), Expose (MacOS - Dark, next-themes-macosdark.md §54), Gilt (Art Deco, next-themes-artdeco.md §55), Zephyr (Races - High Order Skyborne, next-themes-highorderskyborne.md §56), Tempest (Races - Windshaper Skyborne, next-themes-windshaperskyborne.md §57), then the hooks; `themes/next/Zandalari.lua`
after `Maghar.lua`, in both TOCs. next-themes-human.md §26 has the family's contract. The hooks needed no code change,
only their header comment. It was built after Mag'har (§48) with every finding of its and Highmountain's bug reviews as a
requirement.

**Kept apart from its neighbours:** Races - Troll (§44) is Darkspear: jungle-teal palm matting, bamboo, thatch, voodoo
masks, mojo green, a frog, Kavoon and Gudea. Races - Blood Elf is gold and crimson elven filigree. Here: royal Zandalar,
gold ziggurats, polished jade, the South Seas, loa light, a gilded pterrordax.

### The look (`themes/next/Zandalari.lua`, `tools/next_zandalari.py`, `textures/next/Zandalari/`)

Per the Warcraft wiki (warcraft.wiki.gg: Zandalari troll, Dazar'alor, Zuldazar, Great Seal, Loa, Pa'ku, Pterrordax,
Rezan; read 2026-11-20; the quotes are in the theme's header): Zuldazar is a "massive, golden temple city" built "in a
series of giant ziggurats"; Dazar'alor is "The glorious city of gold"; the Great Seal's "Giant concentric wheels used to
turn around the outside of the palace"; Pa'ku is "a pterrordax loa", "de master of de skies"; "The Zandalari paint and
adorn some Pterrordaxes with gold".
- **Not on the pages read:** jade (none mentions it), any palette beyond gold, an idol's carving, the city's stone. The
  jade, the palette, the glyphs (the theme's own simple geometric marks), the emblem (a stepped pyramid under a rayed sun
  disc with a jade eye, in a gold ring of steps) and both animations are this theme's own. No game crest, statue or art is
  copied, no real people's sacred designs (no Maya, Aztec or Inca glyphs or calendars); no banners, cloth, skulls or
  blood.

**At rest** (39 power-of-two RGBA PNGs, seeded, byte-identical reruns):
- **Body:** polished dark jade stone (`body.png`, 256, average 0.060, 0.100, 0.090), faint veins and gold flecks.
- **Frame:** a gold column of stacked stepped blocks down the inner side with a jade inlay channel and glyphs
  (`frame.png`, `frame_outer.png`); a stepped gold cornice with jade discs along the top, glinting (`top.png`,
  `discs.png`, Pulse); a limestone terrace step edged in gold (`base.png`); stepped gold corner blocks with jade bosses.
- **By the title:** the emblem (`crest.png`) and warm loa light pulsing behind it (`glow.png`).
- **In the feather:** the Great Seal's wheel turning slowly as faint light (`wheel.png`, Spin); a gilded pterrordax
  gliding (`glider.png`, 84, Bob; brightened after the first mockup: it read dark); at the foot the pyramid of Dazar'alor,
  six tiers with a stair and its shrine, 100 wide, 27 to 109 out from the inner edge (clear of the corner block), its
  apex light pulsing (`pyramid.png`, `apex_glow.png`). BetterBags' `Panel.Snow`: jungle leaves and gold flecks on a warm
  breeze with gusts.
- **Small parts:** tabs of jade stone edged in gold, the chosen one gold with a jade line; buttons of gold, jade stone and
  scarlet lacquer.

**Text:** Aboreto (titles; light, regal capitals, reads on the dark body with its shadow at 24) and Fjalla One (sections,
tabs), SIL Open Font License, from google/fonts, in `fonts/zandalari` with their licenses. A standard-library `cmap`
reader found basic Latin and every accented letter of the eight Latin locales in both; drawn in the Latin locales only.
Rejected: Federant (no Ÿ, …), Josefin Sans and Sora (variable fonts only), Marcellus SC (too near Marcellus, used).
Graduate (unused, full coverage) is the heavier fallback if Aboreto reads too thin in game.

### The engine (`ns.Soar`, `themes/next/Soar.lua`)

Its header comment describes every part; in short:
- **Opening (Ascend):** a stepped gold pyramid (trapezoid tiers of `tier.png`, tiled from the body's middle at the art's
  aspect, treads of `tier_top.png`) rises into the lower body tier by tier, overshooting and settling, the apex shrine
  dropping onto it; the Great Seal's two wheels grow in behind the doorway and turn opposite ways; loa light bursts from
  the doorway (a sunburst, a fan of rays turning and flickering, a column to the body's top); the window rises out of
  the light, the body's art (tiled at 256 as `Panel.Fill`) cell by cell, each born small and sun-tinted at the doorway
  and flying to its place, the bottom rows first; the pyramid sinks away (`Pyramid.Sink`), gold motes spin up. The panel
  shows under the risen window over Reveal; the rest fades over Away.
- **Closing (Carry):** the pterrordax's shadow (Alpha 0.95, Size 340) starts over the world where there is room and sweeps
  onto the bag; the gilded pterrordax (a four-frame flap, gliding on its level frame) dives in from the top outer corner,
  flares and grips the sheet (the body's art, cells shown over In; the panel fades under it over Vanish and hides at
  Hide; the grab after Vanish's end) at its top middle; it climbs away, the sheet swinging below its talons like a heavy
  tapestry and rippling; the two recede together (scale 1 over distance, toward Recede, the sheet foreshortened by Tilt,
  the climb tied to the recede), fading evenly before the room's edge; wind streaks off the wingbeats, leaves and gold
  flecks whirling in its wake.
- **On screen:** every part moves in the body grown by Margin clipped to the screen (UIParent's rect, mirrored on the
  left; BetterBags `next/panel.lua` `BodyRect` gives a full panel's body the screen's height, so above a full bag is off
  screen). Where the room over the body is too small for the pterrordax it keeps `GRIP_SIZE` (0.75) of its size and its
  grip is lowered down the sheet's middle (at most `GRIP_MOST`, 0.3) until the whole bird fits: a full bag at
  1920 x 1200 grips about 255 down at size 210; a small bag is unchanged. This found the same blind spot in Hunt (§48).
- **New keys** beyond the design: `Pyramid.Sink`, `Shrine.Base` and `Shrine.Door`, `Rays.Root`, `Motes.Textures`.
- **Cost:** most at once at 458 x 1000, open 83, close 46. Begin about 0.6 to 1.3 ms in desktop Lua 5.1.

### The bug reviews

**First review** (independent; each finding reproduced in throwaway specs and mutants; with it, Hunt's on-screen room,
§48, came back clean over 614,666 quad-frames):
1. **On a full bag with a tall UI the rising cells were not home by Reveal's start** (pixel-perfect scales on 1440p and
   4K screens): the far cells' flights were drawn out to keep TRAVEL_SPEED and the delay shifted Away but not Reveal, so
   the panel faded in under cells still flying (at a UIParent height of 2160, 12 of 45 cells, the farthest 740 away).
   A first fix shifted Reveal by the delay and took OpenTime from the tallest body at scale 1; its own review found a
   tall small bag at a Bag Scale under 1 cut to full strength (the hooks clamp to OpenTime and set alpha 1) and the
   bank's 1 s wait broken above 2160. **Now no delay ever:** the rows' starts close up (down to half of Stagger), and a
   cell that still cannot fly home within TRAVEL_SPEED is born further along its own line from the doorway, where the
   rest of its flight fits, small and sun-tinted, fading in by time there. Reveal, Away and OpenTime (0.92) are the
   data's on every body, scale and screen. Tests: full bags 1200 to 4320 tall and small bags 0.9 of the screen tall at
   scales 0.5 to 1, both sides. **Left:** at 2160 and above the top cells appear high near the column rather than out
   of the burst: it reads, less cleanly.
2. **Test gaps:** the pitch-turn bound and the ripple's bound were pinned by no test; each now is (a short swoop's corner
   at 5021 a second without the first; the ripple cut on bodies over 534 units). Fitting the bird apart after the joint
   fit is equivalent and survives.
- Held under stress (four screens, full and small bags at every corner, odd data Check takes): no corner over
  TRAVEL_SPEED, no strength step over 0.3, no quad inside out, no NaN, nothing off screen or outside the room,
  ClearTime an upper bound, the grab never before Vanish's end.

**The tiling origin** (found by the Windshaper review, §57; fixed test-first, the test seen red on the left): Soar's
body art (the rising window's cells, the sheet's) was tiled from the body's top left (its screen left on a mirrored
panel), while BetterBags tiles `Panel.Fill` from the fill's own corner (`panel:FillRect()`: OVERREACH past a docked full
bag's screen edge, moved by a Fill inset), so the bank's art jumped at the hand-overs. `runProto:art` now tiles from the
fill's corner (else the body's: no `FillRect`, or none yet), as Tempest does, so a docked bank's art no longer jumps.
Test: `tools/spec/soar_spec.lua` "the bank's fill": every shown piece with the body's art, at rest, on a full bag on
both sides, both phases, the fill's corner off the body's on both sides and below its top; ignoring the fill's top,
using the body's left, or keeping the old mirrored sum on the LEFT each fails it (seen red).

### Coverage

- `tools/spec/soar_spec.lua` (81): Check; the pyramid, shrine, seal, burst, rays, column, rise and motes; Reveal, Away,
  linger, ClearTime; the shadow, the flyer (its path, frames, grip, fade), the sheet (swing, ripple, recede, never
  folding), gusts and leaves; on screen (a full bag on both sides, a small bag near a screen corner, the flyer fully seen
  from the grab until it fades); mirroring; odd data; frame tests at 1/60 and 1/30 s for every part and Draw's return;
  cost and Begin's time. Written first and seen failing. Mutants: the survivors are a lift before the grab (equivalent: the carry's pose before it is the rest pose)
  and the bird fitted apart (equivalent).
- `tools/spec/herald_hooks_spec.lua` (119 in all): Soar through the hooks.
- Storyboards from the real engine and art (`tools/spec/soar_dump.lua`): full and small, open and close, and a full bag
  against a screen rect.
- **Not seen in game.**
