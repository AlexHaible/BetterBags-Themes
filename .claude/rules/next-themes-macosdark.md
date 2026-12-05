---
paths:
  - "themes/next/Expose.lua"
  - "themes/next/Genie.lua"
  - "themes/next/MacOSDark.lua"
  - "tools/next_macosdark.py"
  - "tools/spec/expose_spec.lua"
  - "tools/spec/genie_spec.lua"
  - "tools/spec/expose_dump.lua"
---

## 54. The MacOS - Dark theme and its engines (`themes/next/MacOSDark.lua`, `themes/next/Expose.lua`, Genie's close)

Asked (the user): "just like we had other snazzy themes in betterbags for glitch, frozen, papercraft, etc, we need to make
another really, really fancy theme for macos dark mode. do some research on modern macos dark mode (deep graphite
vibrancy, subtle inner borders, accent-color highlights, traffic-light buttons, translucent dark sidebars), and make it
really glam like the others, with cool open and close animations (maybe open is the window fading up out of a dark blur
like mission control spreading it into place, and close is the genie effect pulling it down into a dock with a faint glow
trail?) be super creative here. go nuts."

A new Next theme, key `MacOSDark` ("MacOS - Dark"); the classic `themes/MacOSDark.lua` (Sonata, same key and name) is a
separate registry. The dark sibling of MacOS - Light (§53): the same window, chrome bands, traffic-light placement and
pins, shadow, Dock and icon geometry (its generator checks they equal Light's).

**The first theme with one engine per phase.** HeraldHooks picks the first engine in `ns.PanelEngines` whose theme part
opens, and separately the first whose part closes (`HeraldHooks.lua` `wants(phase)`), so a theme may open with one engine
and close with another:
- **Open:** a new engine, `themes/next/Expose.lua` (`ns.Expose`, `Panel.Expose`, layer level 67, open only:
  `Expose:Closes()` is always false). TOC order: ... Glaze, Genie, Expose, Gilt (Art Deco,
  next-themes-artdeco.md §55), Zephyr (Races - High Order Skyborne, next-themes-highorderskyborne.md §56), Tempest (Races - Windshaper Skyborne, next-themes-windshaperskyborne.md §57), then the hooks.
- **Close:** Genie (§53), with `Panel.Genie` holding only `Close`. Genie gained two things for it: it runs close-only
  (`Opens()` false with no Open; Check accepts it), and an optional `Close.Trail`. MacOS - Light sets no Trail and draws
  exactly what it drew (a test compares every texture with and without it).
`themes/next/MacOSDark.lua` loads after `MacOSLight.lua`, in both TOCs.

### The look (`themes/next/MacOSDark.lua`, `tools/next_macosdark.py`, `textures/next/MacOSDark/`)

Sources (read 2026-11-23; quotes in the theme's header): Apple's HIG (dark-mode, color, materials, sidebars, via their
JSON pages) and Wikipedia's "Mission Control (macOS)". They say: "The color palette in Dark Mode includes dimmer
background colors and brighter foreground colors"; "these colors aren't necessarily inversions of their light
counterparts"; "The system uses vibrancy and increased contrast to maintain the legibility of text on darker
backgrounds"; contrast "no lower than 4.5:1 ... strive for a contrast ratio of 7:1"; the separator is for "thin borders or
divider lines that allows some underlying content to be visible"; Mission Control "Shows all open and unhidden windows
... shrinking their appearance so they all fit on a single screen", over a "dark-grey" then "translucent" background.
- **Not in the sources:** any dark-mode colour value (HIG's dark swatches are images, not read), border thickness,
  radii, shadows, Mission Control's easing, scales or layout. The traffic lights (Red 0.96/0.24/0.25, Yellow
  0.96/0.76/0.05, Green 0.19/0.74/0.33) and Accent (0.04/0.52/1.0) are Light's HIG light-mode values deepened by eye;
  the header says so.
- **Contrast:** Text about 13.8:1 and TextSoft about 7.9:1 on the body; Accent text on the body was only about 4.6:1,
  so accent-coloured text uses `AccentText` (0.38/0.68/1.0). Unselected tab text is about 6.9:1 on the tab fill.
- **The look:** deep graphite vibrancy (opaque body, a barely-there blur of indigo, plum and teal), an elevated title
  bar, the dark-mode double edge (a near-black outer line and a faint white inner line, baked into the art: the
  palette's `Inner` is unused), a deeper shadow on small bags, a translucent dark sidebar under the tabs, a dark widget
  card with a night landscape and stars (Pulse), dim accent orbs. Font and marks as Light (Helvetica Neue; no Apple
  logo, icon, wallpaper or SF).

### Open (Expose: out of a dark blur, Mission Control spreading it into place)

A dark veil fades up over the room (its art dark in the middle, fading unevenly to nothing over its outer band; the
engine adds its own soft edges and crops the art's border so the dimming is even); four ghost windows (`ghost.png`,
9-slice Left 64, Right 12, Top 28, Bottom 12: its title dots and sidebar strip live in the left slices) fade in spread
around the body and drift outward; the bag's window rises from 0.7 scale and 40 low as the BLURRED body lattice
(`blur.png`) in its chrome, then cross-fades to the SHARP body lattice as it lands exactly (no overshoot: Mission Control
glides, it does not spring); the ghosts recede and fade; the shadow blooms (small bags); the traffic lights fade in; an
accent glow breathes once around the window; the veil lifts; the panel shows under the window over Reveal, the window
fades over Away.
- `blur.png`'s colour bloom had to be much stronger than design (about 17 levels from the body, not 5) for the focus to
  be seen at all; on a full bag its 256 tile shows during the brief blurred moment.
- Focus starts only once the window has fully faded in (Window.Time[1] + Window.In); one glow breath is at least
  0.32 s so it steps evenly.

### Close (Genie, with a glow trail)

Exactly MacOS - Light's genie in the dark art, plus `Trail`: as the sheet pours through the funnel's neck, accent-blue
streaks (`trail.png`, its brighter head at the art's right end, leading toward the icon) follow the window's two curved
edges and its bottom edge, where each edge was a moment before (light smeared on glass); motes shed from the neck fall
into the bag's icon (each held inside the room by its turned diagonal); a glow pulses once on the icon as the last of
the window enters, cut by the room with its art. Nothing of it shows before Vanish's end; the close's texture ceiling
rose from 147 to 163 (under 164).

### Shipped numbers

Expose Open: Reveal {0.72, 0.88}, Away {0.88, 1.06}, Margin 120; Veil Alpha 0.6, Soft 40, Crop 0.28, Time {0, 0.22},
Lift {0.62, 0.86}; Ghosts Count 4, Size 0.5, Drift 24, Time {0.02, 0.3}, Out {0.4, 0.68}, Alpha 0.92; Window From 0.7,
Drop 40, Time {0.14, 0.62}, In 0.16; Focus {0.32, 0.66}; Shadow Time {0.3, 0.6}; Lights {0.46, 0.84}; Glow Alpha
0.35, Time {0.56, 0.92}. Genie Close: MacOS - Light's numbers, plus Trail Alpha 0.75, Time {0.4, 1.1}, Count 3, Motes 5,
Size 14. Most textures at once (458 x 1000): open 83 (ceiling 98), close 80 (ceiling 163).

### Coverage

`tools/spec/expose_spec.lua` (written red first) and the "close-only genie with a glow trail" block of
`tools/spec/genie_spec.lua` both load `themes/next/MacOSDark.lua` as shipped. `herald_hooks_spec.lua` drives both
engines through the hooks.

### The independent review (reproduced; fixed test-first, each test seen red)

None a player hits with the shipped numbers; all were data Check accepted:
1. **Streaks ignored the Dock's fall:** a Trail lit into the Fade showed streaks fixed in place after the Dock had gone.
   Each streak is now capped by what sits on the Dock (`held`) and rides its fall (`dy`), as the motes and glow did.
2. **Check accepted a translucent window:** with Window/Focus Alpha 0.5 the world showed through and the cover brightened
   as the layers summed. Window and Focus must now be opaque (Alpha nil or 1, colour alpha 1).
3. **Check let the shadow bloom ahead of the window** (a dark ring round an unseen window). It is now ordered from the
   window's fade-in end, as the lights and glow are.
4. **The glow's reach was clamped by the room's smallest side on every side;** it is now clamped per side, its art cut
   to match, so it keeps its full reach where the room allows.
5. Test gaps closed: the trail's lag, fainter further streaks, thinning at the neck, a mote's speed cap, and a close
   begun while Expose's run still lingers (released through HeraldHooks' `releaseAll`, then Genie takes the close).

The review of the fixes found no bugs (streaks at most 0.516 of TRAVEL_SPEED riding the Dock; the per-side glow never
out of the room, turned over or seamed, its sides sharing one set of lines). Three surviving mutants (the glow's
margins swapped; the glow clamped by the room where the screen ends it; equal lag for every streak) led to tightened
tests that catch each.

**The tiling origin** (found by the Windshaper review, §57; fixed test-first, the test seen red on the left): Expose's
body art (both of the window's lattices, blur and sharp; Genie's close sheet likewise, §53) was tiled from the body's
top left (its screen left on a mirrored panel), while BetterBags tiles `Panel.Fill` from the fill's own corner
(`panel:FillRect()`: OVERREACH past a docked full bag's screen edge, moved by a Fill inset), so the bank's art jumped at
the hand-overs. `runProto:art` now tiles from the fill's corner (else the body's: no `FillRect`, or none yet), as
Tempest does, so a docked bank's art no longer jumps. Test: `tools/spec/expose_spec.lua` "the bank's fill": every shown
piece with the body's art, at rest, on a full bag on both sides, its open (it only opens; Genie's close is in
`tools/spec/genie_spec.lua`'s, MacOS - Dark's theme), the fill's corner off the body's on both sides and below its top;
ignoring the fill's top, using the body's left, or keeping the old mirrored sum on the LEFT each fails it (seen red).

### Left

- A small bag in a screen corner can stack two ghosts in one spot; a full bag's ghosts fit only in the margin on its
  inner side.
- An already-open chained neighbour bag is dimmed by this bag's veil for the open's first half second.
- Not seen in game.
