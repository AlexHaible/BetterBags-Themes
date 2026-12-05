---
paths:
  - "themes/next/Genie.lua"
  - "themes/next/MacOSLight.lua"
  - "tools/next_macoslight.py"
  - "tools/spec/genie_spec.lua"
  - "tools/spec/genie_dump.lua"
---

## 53. The MacOS - Light theme and its engine (`themes/next/MacOSLight.lua`, `themes/next/Genie.lua`)

Asked (the user): "just like we had other snazzy themes in betterbags for glitch, frozen, papercraft, etc, we need to make
another really, really fancy theme for macos light mode. do some research on modern macos design (big sur and later:
frosted vibrancy, rounded corners, soft shadows, traffic-light buttons, sf-style typography, light sidebars), and make it
really glam like the others, with cool open and close animations (maybe open is a springy pop-in with that soft macos
bounce, and close is the genie effect sucking the window down into a dock?) be super creative here. go nuts."

A new Next theme, key `MacOSLight` ("MacOS - Light", not a race). The classic theme `themes/MacOSLight.lua` (Sonata,
same key and name) is a separate registry. Its engine is this addon's own, the twenty-eighth `HeraldHooks.lua` drives
through `ns.PanelEngines` (layer level 65). TOC order: ... Tangle, Glaze, Genie, Expose (MacOS - Dark, next-themes-macosdark.md §54), Gilt (Art Deco, next-themes-artdeco.md §55), Zephyr (Races - High Order Skyborne, next-themes-highorderskyborne.md §56), Tempest (Races - Windshaper Skyborne, next-themes-windshaperskyborne.md §57), then the hooks;
`themes/next/MacOSLight.lua` after `AeroGlass.lua`, in both TOCs. next-themes-human.md §26 has the family's contract;
the hooks needed only their header comment. It was built after Aero Glass (§52) with every finding of its reviews as a
requirement.

**The first light theme in this addon.** A pale body with dark text, its palette and fonts redefined as BetterBags' own
light theme does (`sonata/themes/next/papercraft.lua` in the BetterBags checkout): every part BetterBags draws (section
headers, tabs, item text, controls, menus, settings) reads dark on light.

### The look (`themes/next/MacOSLight.lua`, `tools/next_macoslight.py`, `textures/next/MacOSLight/`)

Sources (read 2026-11-23; quotes in the theme's header): Apple's Human Interface Guidelines (materials, color, windows,
typography, sidebars, through their JSON pages), Wikipedia's "macOS Big Sur", eclecticlight.co on the minimise effects.
They say: a material "creates a sense of depth, layering, and hierarchy"; macOS has "vibrant versions of all system
colors"; "the key window uses color in the title bar options for closing, minimizing, and zooming"; windows use
"specular reflections and shadows to communicate the window's scale and position"; an accent colour customises
"buttons, selection highlighting, and sidebar icons"; Big Sur's icons are "distinctly more round". HIG's light-mode
system colours give the traffic lights and accent: Red #FF383C, Yellow #FFCC00, Green #34C759, Blue #0088FF.
- **Not in the sources:** the corner radius, the traffic lights' own colours, size or spacing, shadow size or opacity,
  any material's blur, the sidebar's light colour, the Dock's look, the genie's timing or shape. Those are this theme's
  own reading.
- **No marks copied:** no Apple logo, no app icon, no wallpaper, no SF font, no word "Apple" or "macOS" in any art. The
  first Dock icons included a teal compass rose and a white grid of pastel tiles; both read as copies of well-known
  icons and were redrawn. The four icons are a violet folder, a backpack (the bag app: frame 2, the one that launches and
  receives the genie), a coral note and a mint sparkle.
- **Font:** `fonts/HelveticaNeueRoman.otf`, already shipped for the classic MacOS themes (Helvetica Neue was the Mac's
  system font before San Francisco; SF is not redistributable: its licence says "You may not embed the Apple Font in any
  software programs or other products."). Covers basic Latin and the accented letters of the eight Latin locales; only
  one weight; Cyrillic not checked.
- **The body is opaque** (§52's reasons): near-white frosted vibrancy with a barely-there pastel blur.
- **The chrome:** a 28-unit flat title bar inside the body's top with a hairline at its foot, thin 12-unit bands outside
  the sides and below in the body's colour, corners rounded 10, a 1-pixel grey outline; a big soft shadow on small bags
  (24 units out, stronger below; light from above, not mirrored).
- **Traffic lights:** separate textures (MacOSLightClose, MacOSLightYellow, MacOSLightGreen; in a 9-slice they would
  stretch): drawn 16 square, centres 20, 40 and 60 in from the body's inner edge and 14 down. The red one is BetterBags'
  close button (pinned at TOPINNER, `RowStart = 14`); yellow and green are ornaments. On mirrored panels the order flips
  so red stays nearest the inner side. `TitleInset` 58 keeps the centred title clear of them (it also insets the footer).
- **The feather:** a light sidebar under the tabs (the selected tab an Accent rounded highlight with white text), a
  frosted widget card holding a soft abstract landscape of colour waves (the theme's own), a few pastel orbs.
- **Known:** the search field is white with a square hairline (BetterBags stretches the search fill, so its corners
  cannot be rounded).

### The engine (`themes/next/Genie.lua`, `ns.Genie`, `Panel.Genie`)

Same contract, pooling, layer, minimums, TRAVEL_SPEED bounding and room as Glaze. Its header comment describes every
part. Data keys: `Chrome`, never `Frame` (§52); the launched icon is `Dock.App`, not `Launch.Frame`, for the same
reason (BetterBags' check reads every key named Frame as its own frame spec).

**Open (Pop):** a frosted Dock rises at the room's bottom (on a full bag the screen's bottom, over the body's foot), its
four icons on the art's visible slab (rows 5 to 51 of 64); the bag's icon does the launch bounce (two decaying hops) and
its dot fades in; the window (the body lattice in its chrome) springs in at its place (0.86, a damped overshoot, settled
at exactly 1 by Reveal's start), its shadow blooming with it on small bags; the traffic lights pop in one by one; the
panel shows under it over Reveal; window, Dock and shadow fade over Away; two twinkles at the top corners.

**Close (Genie):** the window as a sheet of 3 columns by 13 rows in its chrome (rows share corners: no seams); the Dock
rises; the lower part bends into a curved funnel toward the bag's icon, then the whole sheet slides down through it,
compressing at the neck, until all of it is in the icon; it fades into the icon over Slot (not left as a thumbnail), the
dot appears and the icons hop, the bag's first; the Dock slides down and fades, what sits on it fading over the first
0.4 of Fade before the room's edge cuts the Dock.

**Speed bound by slowing, not clipping:** a genie whose points would pass TRAVEL_SPEED is slowed from the bend's start
(`run.slow`); a full bag on a 1200-tall screen is not slowed.

**The shadow** draws only outside the window (its Edge 48 equals its Spread), so the part under the opaque window never
comes and goes at a screen edge; with `Sizes = "Small"` a full bag gets none, as at rest.

**Genie also closes MacOS - Dark (§54):** it runs with a Panel.Genie holding only `Close` (`Opens()` false), and has an
optional `Close.Trail` (glow streaks, motes and a pulse on the icon). A Panel.Genie without Trail draws exactly what it
drew before; a test compares every texture.

### Shipped numbers

Open: Reveal {0.72, 0.88}, Away {0.88, 1.06}, Margin 120; Dock Height 72, Icon 44, Count 4, App 2, Time {0, 0.22};
Launch {0.12, 0.5}, Hops 2; Pop {0.3, 0.72}, From 0.86; Window Cell 128; Lights Size 16, Step 20, X 20, Y 14, Time
{0.42, 0.86}; Sparkles Count 2, Time {0.72, 0.84}. Close: Hide 0.27, Vanish {0.12, 0.27}, Margin 160; Sheet 3 x 13, In
{0, 0.12}; Dock Time {0, 0.25}; Genie Bend {0.27, 0.55}, Suck {0.45, 1.0}, Shade 0.25; Slot {1.0, 1.22}, Hop 10; Fade
{1.22, 1.5}. Most textures at once (458 x 1000): open 48, close 67 (ceilings 82 and 150 by construction). Begin: open
about 0.55 ms, close about 1.35 ms idle (up to 3.15 ms measured under load against the spec's 3 ms).

### Coverage

`tools/spec/genie_spec.lua` (88 tests), written red first, loads `themes/next/MacOSLight.lua`'s Panel.Genie as shipped
and also runs BetterBags' own `SonataNext:Check` over it. 16 mutants were run during the build.
`herald_hooks_spec.lua` drives Genie through the hooks.

### The independent review (reproduced; fixed test-first, each test seen red)

No bug a player sees with the shipped numbers. Found:
1. **Check accepted data that pushed a Dock icon past TRAVEL_SPEED:** the launch hop could overlap the Dock still rising,
   and the slot hop the Dock falling; each was capped alone, so together they reached about 1.8 times the limit (7346/s on
   data Check passed). Now each hop's height is capped jointly with the Dock's motion where they overlap. The Slot/Fade
   The review of the fixes found the first joint cap too strict (it took the Dock's PEAK speed, so a Dock at its own
   cap zeroed the hop even when nearly still by then): each hop now gives up only the Dock's speed over the part of it
   that is seen (the rise's steepest point within the overlap; the fall up to the earliest of the Slot's end, the Fade's
   end and the moment what sits on the Dock has faded). A test with four overlapping cases asserts the hop stays visible
   and every corner within TRAVEL_SPEED; shipped heights unchanged (full bag: hops 26.4 and 11.88, slot bounce 10).
2. **A sliver of world at the window's top corner during the bend** (up to 0.85 units): the chrome's side band had a
   corner at the title bar's foot that the sheet's top row lacked, and in the curved map the two edges parted. Everything
   the close draws now goes through `placeAt`, which puts a point between two sheet row lines on the straight line
   between where those lines map, so shared edges coincide. Speed sampling and `run:warp` still use the exact map.
3. Two test gaps closed (the thumbnail's alpha under Fade with no Slot; the Dock's fall cap on a tall Dock with a short
   Fade).

Left as is (cosmetic): a mouse close starts with the close button's hover "x" showing while the sheet's plain red light
fades in over it during In (0.12 s).

**The tiling origin** (found by the Windshaper review, §57; fixed test-first, the test seen red on the left): Genie's
body art (the window's and the sheet's cells; the same `art` draws MacOS - Dark's close sheet) was tiled from the body's
top left (its screen left on a mirrored panel), while BetterBags tiles `Panel.Fill` from the fill's own corner
(`panel:FillRect()`: OVERREACH past a docked full bag's screen edge, moved by a Fill inset), so the bank's art jumped at
the hand-overs. `runProto:art` now tiles from the fill's corner (else the body's: no `FillRect`, or none yet), as
Tempest does, so a docked bank's art no longer jumps. Test: `tools/spec/genie_spec.lua` "the bank's fill": every shown
piece with the body's art, at rest, on a full bag on both sides, both phases, and MacOS - Dark's close, the fill's
corner off the body's on both sides and below its top; ignoring the fill's top, using the body's left, or keeping the
old mirrored sum on the LEFT each fails it (seen red).

### Left

- Not seen in game.
