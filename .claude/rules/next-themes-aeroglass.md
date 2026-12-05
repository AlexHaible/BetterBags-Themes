---
paths:
  - "themes/next/Glaze.lua"
  - "themes/next/AeroGlass.lua"
  - "tools/next_aeroglass.py"
  - "tools/spec/glaze_spec.lua"
  - "tools/spec/glaze_dump.lua"
---

## 52. The Aero Glass theme and its engine (`themes/next/AeroGlass.lua`, `themes/next/Glaze.lua`)

Asked (the user): "just like we had other snazzy themes in betterbags for glitch, frozen, papercraft, etc, we need to make
another really, really fancy theme for windows aero glass. do some research on the windows vista / windows 7 aero design
language (translucent blurred glass frames, glossy reflections, glowing caption buttons, that teal-to-blue sheen), and
make it really glam like the others, with cool open and close animations (maybe open is the window zooming up from the
taskbar with that aero fade-and-scale and a glass glint sweeping across, and close is it doing a flip-3d tilt and sliding
back into a stack of windows?) be super creative here. go nuts."

A new Next theme, key `AeroGlass` ("Aero Glass", not a race: no "Races - " prefix). The classic theme
`themes/AeroGlass.lua` (Sonata key `WinAeroGlass`, also "Aero Glass") is a separate registry. Its engine is this addon's
own, the twenty-seventh `HeraldHooks.lua` drives through `ns.PanelEngines` (layer level 63). TOC order: ... Caravan,
Tangle, Glaze, Genie (MacOS - Light, next-themes-macoslight.md §53), Expose (MacOS - Dark, next-themes-macosdark.md §54), Gilt (Art Deco, next-themes-artdeco.md §55), Zephyr (Races - High Order Skyborne, next-themes-highorderskyborne.md §56), Tempest (Races - Windshaper Skyborne, next-themes-windshaperskyborne.md §57), then the hooks; `themes/next/AeroGlass.lua` after `Haranir.lua`, in both TOCs. next-themes-human.md §26
has the family's contract. The hooks needed no code change, only their header comment. The engine is named Glaze, not
Pane (a substring of Panel, which the wiring scripts' plain-text replaces would hit) and not Cascade (a word in many
theme comments). It was built after Haranir (§51) with every finding of its reviews as a requirement.

### The look (`themes/next/AeroGlass.lua`, `tools/next_aeroglass.py`, `textures/next/AeroGlass/`)

Sources (read 2026-11-22; the quotes are in the theme's header): Wikipedia's Windows Aero, Features new to Windows Vista
and Windows Flip 3D; Microsoft Learn's DWM overview and blur overview. They say: "an emphasis on animation, glass, and
translucency", "blurred, translucent glass window frames; dynamic light effects", users can "change the color it is
tinted", "Segoe UI typeface is the default font for Aero", Windows 7's "larger window buttons", a taskbar button that
"glows the dominant RGB color of its icon", Flip 3D "cascades windows with a 3D effect".
- **Not in the sources:** any colour value, frame thickness, corner radius, glossy streaks, a red close-button glow,
  Flip 3D's angles or spacing, animation durations. So the palette, geometry, streaks, glows and both animations are
  this theme's own reading of the style.
- **No marks copied:** no Microsoft logo, flag, four-pane mark, Start orb with a flag, wallpaper or the word "Windows"
  in any art or theme string (comments quote the sources verbatim, which name it). The crest is a plain glossy glass orb
  with an aurora swirl.
- **Fonts:** `fonts/SegoeUI.ttf`, already shipped for the classic theme (no new download; Selawik, Microsoft's OFL
  replacement, ships only as a release zip). It covers basic Latin and the accented letters of the eight Latin locales
  (checked with a cmap reader); Cyrillic was not checked.
- **The body is opaque**, painted as frosted glass over a blurred dark desktop (mean about 0.06, 0.13, 0.19). A
  translucent body was rejected: the engine's sheet and the panel cross-fade at Reveal and Vanish, and two see-through
  layers would stack and pop; WoW cannot blur, so the world would show sharp behind items; and a seam between projected
  cells would show the world.
- **The chrome:** a 28-unit glossy caption inside the body's top, 12-unit glass bands outside the body on the sides and
  below, rounded corners, 1-pixel dark outer and light inner lines, a faint aqua light along the caption (Pulse). The
  glossy red close and glass settings caption buttons are art icons (Scale 1.3, ADD highlights). Layout moves the title
  and header buttons into the caption (TitleTop 6, TitleInset 6, HeaderButtonTop 3, SearchTop 40, ContentTop 80).
- **The feather:** a glass clock gadget whose hands turn with ornament Motion `Spin` (BetterBags `next/ornaments.lua`:
  "a turn every Period about its middle"; Periods 60, 3600 and 43200 pass the theme check). It is decorative: the hands
  start from load and do not tell the time. Below it a faint aurora ribbon and bokeh lights; Snow is soft bokeh drifting
  down.
- **Known:** on mirrored panels (bank, vendor, guild bank) the clock's hands turn counter-clockwise, because
  `ornaments.lua` multiplies Spin by the mirror. The theme cannot change that; changing it would be a BetterBags change.

### The engine (`themes/next/Glaze.lua`, `ns.Glaze`, `Panel.Glaze`)

Same contract, pooling, layer, FADE_TIME, PANEL_FADE, TRAVEL_SPEED bounding and room (the body grown by Margin clipped to
the screen) as Tangle. Its header comment describes every part.

**Open (Zoom):** a glass taskbar band rises along the room's bottom (on a full bag that is the screen's bottom, over the
body's foot); a glossy taskbar button lights with the hot-track glow and pulses as if clicked; a thumbnail (the body
lattice at small scale in a glass frame) pops up above it; the same lattice, never a second copy, zooms up into the
window with a fade-and-scale and lands exactly on the body; the panel shows under it over Reveal while the window,
taskbar and button fade over Away; then a diagonal specular sweep crosses the glass from the top left, and sparkles
twinkle at the frame's corners as it passes. The open clears at about 1.56 s (the panel itself is shown at 0.8).

**Close (Flip):** the window as a sheet of cells in a glass frame turns in true perspective about a vertical axis (every
cell's corners projected, trapezoids via SetVertexOffset, the far side shaded by a gradient on the vertex slots) into the
front slot of a cascading stack of three ghost glass windows that fade in behind it, receding toward the inner side and
up; the stack then scrolls, the bag's window sliding back to the rear slot while the ghosts step forward; then the whole
stack fades.

**The frame the engine draws matches the rest chrome** (`Chrome`: Slice 12/12/28/12 of window.png, Full draws the inner
band and caption, Small all four), so the hand-offs at Reveal, Away and the close's first frame show one frame, not two.
The frame art mirrors on the LEFT side as the ornaments do (so the hand-off matches); the sweep and sparkles are
screen-space and do not mirror (light from the top left on both sides).

**The sweep's width is set by the frame-step rule, not by taste.** At 30 fps no point may brighten more than 0.35 a
frame, so the band's soft half-width must be at least about (travel per frame) / 0.3: crossing a 1000-tall body in
0.72 s, about 0.35 of its diagonal. A narrow streak needs a longer sweep (about 1.1 s for 0.12 of the diagonal, taking the
open to about 1.9 s). Chosen: a broad, faint sheen (Alpha 0.2, Sheen) within a 1.6 s open. The art (`sweep()`) is a
raised-cosine band (full at its middle line, nothing past 0.12 of the canvas, even along it): an earlier sharp core with
long tails forced Soft down to 0.025 and spread its tails over the whole body as a grey wash. With the raised-cosine art,
Soft is 0.076.

**Storyboard lesson:** the first storyboards showed the sweep as a blocky staircase. It was the rasteriser sampling the
very magnified art at the nearest pixel, not the engine (one quad with sliding texcoords); the rasteriser now samples
smoothly, and a test checks the sweep is one quad whose art moves evenly across the body.

**The frame's key is `Chrome`, never `Frame`.** BetterBags' theme check (`sonata/next.lua`, "a Layout or Pieces")
reads every key named `Frame` anywhere in a theme as one of its own frame specs; the first wiring failed `check_spec` on
every client with `Panel.Glaze.Open.Frame: a Layout or Pieces`. A test now walks the shipped Panel.Glaze for any key
named Frame.

### Shipped numbers

Open: Reveal {0.64, 0.8}, Away {0.8, 1.0}, Margin 120; Taskbar Height 40, Time {0, 0.22}; Button Width 64, Time
{0.04, 0.26}; Thumb Width 120, Time {0.16, 0.34}; Zoom {0.34, 0.64}; Window Cell 128; Glint Alpha 0.2, Time {0.76,
1.36}, Angle 50, Soft 0.076; Sparkles Count 4, Size 22, Life {0.24, 0.3}. Close: Hide 0.27, Vanish {0.12, 0.27}, Margin
160; Sheet Cell 100, In {0, 0.12}; Tilt {0.27, 0.6}, Angle 38; Stack Count 3, Alpha 0.75, Time {0.3, 0.6}; Flip {0.6,
1.0}; Fade {0.92, 1.2}. Most textures at once (458 x 1000): open 42, close 101 (ceilings 66 and 120 by construction).

### Coverage

`tools/spec/glaze_spec.lua` (72 tests), written red first, loads `themes/next/AeroGlass.lua`'s Panel.Glaze as shipped. About 37
mutants were run; each survivor got its own test. `herald_hooks_spec.lua` drives Glaze through the hooks.

### The independent review (all reproduced; fixed test-first, each test seen red)

1. **The hot-track glow was clipped to the button.** Its square half-size was clamped by its height above the room's
   floor, which always won: drawn about 50 wide where 110 to 125 were wanted. Now it keeps its full size and the room cuts
   each side separately, its art cut to match.
2. **The thumbnail stood on the button.** It took the taskbar's glass top as `yb + 0.75 H`, but `taskbar.png`'s glass is
   rows 0 to 47 of 64 with the rest transparent: the glass top is `yb + Height`. Its foot is now THUMB_GAP (scaled) above
   the glass and the button.
3. **The glint lit the world above the window before it landed.** It fades in over FADE_TIME before `Glint.Time`, while
   the zoom still ran. Check now requires `Glint.Time[1] >= max(Zoom's end, Reveal's start) + FADE_TIME`; shipped Glint
   Time moved from {0.64, 1.36} to {0.76, 1.36}.
4. **Check accepted a glint popping in at full strength over a panel not shown** (no Zoom, Glint from 0). The same rule
   refuses it.
5. **Left as is: the frame bands are drawn twice during the hand-offs.** `window.png`'s bands are translucent (inner
   about 0.87), and during Reveal to Away and In to Vanish the engine's band and the rest chrome are both at full, so
   the world behind a band goes from 13% to under 2% and back, smoothly, never a pop. A fix (fading the engine's frame
   against the panel's alpha) would touch the first-frame and alpha tests; not worth it for a smooth 2% change.

**The review of the fixes** found no bugs (probed on a 1920x1200 screen, 13 bodies, every frame at 30 fps: the cut
glow's art never flipped or stretched, the thumbnail's path speed-bounded and landing exactly, ClearTime still an upper
bound). Five mutants of the fixes survived (the glow's u and v cut, and the order rule's Reveal and max); tests were
tightened until each failed.

Out of scope, as for every engine: a close started mid-open cuts the open's parts in one frame (HeraldHooks `rest()`);
the open's glint and sparkles stay where the body was at Begin if the bag moves during the linger.

**The tiling origin** (found by the Windshaper review, §57; fixed test-first, the test seen red on the left): Glaze's
body art (the window's and the sheet's cells) was tiled from the body's top left (its screen left on a mirrored panel),
while BetterBags tiles `Panel.Fill` from the fill's own corner (`panel:FillRect()`: OVERREACH past a docked full bag's
screen edge, moved by a Fill inset), so the bank's art jumped at the hand-overs. `runProto:art` now tiles from the
fill's corner (else the body's: no `FillRect`, or none yet), as Tempest does, so a docked bank's art no longer jumps.
Test: `tools/spec/glaze_spec.lua` "the bank's fill": every shown piece with the body's art, at rest, on a full bag on
both sides, both phases, the fill's corner off the body's on both sides and below its top; ignoring the fill's top,
using the body's left, or keeping the old mirrored sum on the LEFT each fails it (seen red).

### Left

- Reflect (a floor reflection under the stack) is not built.
- On a docked full bag the stack is cramped: there is no room above the body.
- Each ghost is briefly unseen as the bag's window passes through it.
- Not seen in game.
