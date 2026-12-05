local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no tangle then, and HeraldHooks, finding no engine, leaves every panel
-- alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Tangle opens a Next panel as roots and vines weave the window together with bioluminescent spores: two thick roots
-- burst up out of the ground at the body's bottom corners (a puff of crumbs and spores) and grow, tapering, up its two
-- sides and arch along its top to meet over its middle, their bark tiled along them by their length (it never slides as
-- they grow), their growing tips leading, fast then easing, swaying a little as living things do and settling still;
-- from the roots thinner vines shoot diagonally across the body both ways, crossing over and under each other in a woven
-- diamond trellis, their tips leading, a soft glowing node flaring where two cross; the window itself, the body's art,
-- knits in diamond by diamond behind the trellis, each diamond once the vines bounding it have passed, growing in from
-- its vine edges (each half a chevron filling from its outer corner to the diamond's middle line); glowing flowers open
-- at some crossings and pulse once, small glowing caps pop up along the roots, bioluminescent spores rise from the
-- flowers and the roots with a lazy wobble, twinkling; a soft light breathes from the woven window as it completes; then
-- the panel shows under the weave over Reveal and the roots, the trellis and the weave fade over Away. It closes the
-- panel as it decomposes into the soil and is pulled underground by roots: the window (the body's art as a sheet of
-- cells) withers as decay creeps up from the bottom behind glowing mycelium threads, each cell darkening toward loam,
-- the rot's art eating it in patches, its glow dying; a root erupts up each column from below the body's bottom, reaches
-- its top cell and curls its tip round it, then hauls the column down: each cell sinks into a band of loam heaving up
-- along the bottom, shrinking and darkening and fading by time as it goes under; crumbs and dead leaves tumble down into
-- the soil, the last spores dim and drift down, going out one by one, and the soil settles and fades (Panel.Tangle; the
-- Races - Haranir theme).
-- The sibling of Herald.lua ... Caravan.lua: the same contract, driven by HeraldHooks, the same means (pooled 1 x 1 quads
-- on its own layer, DIALOG level 61, over every panel, their corners moved with SetVertexOffset; the calls Caravan makes:
-- style:TexturePath and style:RGBA (BetterBags next/style.lua: RGBA at line 172, TexturePath at 202), SetTexture with
-- both wrap modes (CLAMP and REPEAT, the client's WRAPMODE values, Blizzard_SharedXML/UI.xsd), SetBlendMode,
-- SetVertexColor, SetVertexOffset, SetTexCoord's eight numbers, SetDrawLayer, SetSnapToPixelGrid and
-- SetTexelSnappingBias; the body's rect only through panel:BodyRect(), its side through panel.side). Every turned or
-- bent part (a root's segments round its arch, a tip, a cap, a leaf) is turned by moving its four corners. One kind of
-- gradient: the soil's soft edges (SetGradient with style:CreateColor, BetterBags next/style.lua line 188, as Stampede's
-- drawKodo and Caravan's haze), their orientation read from the vertex slots quad reports (on a panel on the left the
-- slots fall elsewhere: Mag'har review 1 and 2). take hands a pooled texture out with SetVertexColor, which clears any
-- gradient (warcraft.wiki.gg Region:SetVertexColor). quad is Hunt's: it says which corner landed in which vertex slot,
-- and keeps a concave quad's split (a knitting chevron's) as it turns it over.
--
-- Art is drawn for a panel on the right of the screen, whose inner side (away from its screen edge) is the body's left.
-- On a panel on the left everything is mirrored about the middle of the body, the art of what tiles the body (from
-- where the panel's own fill starts, FillRect) kept the right way round. Every canvas position is data: the tip's base
-- (TipBase, on tip.png, which points right), the bloom's stem (Stem, on each of its Frames square drawings side by
-- side), the cap's base (Base).
--
-- Every fade is by time (at least FADE_TIME, over several frames at 30 a second: the Tauren reviews), never from nothing
-- to full in a frame; where two fades meet the gentler is taken (their least), never their product. A part growing out
-- of nothing (a root's next segment, a vine's over-pass, a thread's next segment) is drawn from the first as a quad of
-- no size at its head, at its part's strength, so nothing switches on at strength. Every eased growth is at least
-- PANEL_FADE long. Everything travelling (a root's and a vine's growing tip and every corner of their art as it bends
-- round the arch, a cell's every corner as it sinks and shrinks, a hauling root's tip, spores, crumbs, leaves, the
-- soil's edge) is bounded in its whole speed, across and down together, by TRAVEL_SPEED (scaled): what cannot travel its
-- whole way in its time starts nearer (a root or vine already part grown, fading in there; a sinking cell ending its way
-- higher); nothing is ever drawn out (Reveal and Away are the data's: Soar review A1). Nothing is cut at the body grown
-- by Margin: what moves ends its path inside it and fades evenly by time before its path ends (the Troll frog's rule);
-- going under the ground is a fade by time behind the soil, never a clip at a line. A body of nothing draws nothing out
-- of it and divides by nothing (the Undead review). Every part moves in the body grown by Margin clipped to the screen
-- (Soar and Hunt reviews).
--
-- Opening (Weave):
--   The roots (Roots): two roots (root.png, seamless along, its bark tiled every ROOT_ASPECT of its Width along the path
--     by length) Width wide at the ground, tapering to ROOT_TAPER of it at the top, each on a path from a bottom corner
--     of the body up its side, round an arch (ROOT_ARCH of the body's least side) and along its top to its middle (inset
--     by half its width where the room would not hold it), drawn as ROOT_SEGS segments between fixed knots on the path
--     (the arch two of them), sharing their corners. Each grows over Time from its corner, fast then easing (its tip's
--     speed held within ROOT_SHARE of TRAVEL_SPEED with every corner of its art round the arch, and to a size step a
--     frame), from part grown where its whole way would pass it, fading in over FADE_TIME; tip.png (TipBase on its
--     canvas at the head, ROOT_TIP of the root's width there) leads it, fading out over 2 FADE_TIME once it is up. It
--     sways (Sway of its Width across, waves running up it at SWAY_RATE, rooted at the ground) and settles still over
--     ROOT_SETTLE after Time, by Reveal's start. With Crumb, Crumbs crumbs (CrumbColor) burst from each corner as it
--     breaks the ground.
--   The vines (Vines): the trellis is the body's art cut into diamonds: m across and n down (the most a Count of vines
--     makes, as near TRELLIS_ASPECT as the body allows), its lines the vines, 2 (m + n - 1) of them, half each way. Each
--     vine (vine.png, Width wide, tiled every VINE_ASPECT of its width by length) shoots from the end of its line a root
--     reaches first, from once the root has reached it (VINE_LAG after), to its other end by Time's end, fast then
--     easing (within VINE_SHARE of TRAVEL_SPEED; from part grown where that would pass it), its tip (tip.png, VINE_TIP of
--     its width) leading. Over and under: one way of vines over the other, and at every other crossing along each line a
--     short piece of the vine under drawn over (its art where it lies), so each vine passes over, under, over. At each
--     crossing with a Halo, a soft node (Glow, ADD, HALO of the vine's width across) flares once both vines have passed,
--     over FADE_TIME, and dims to HALO_REST.
--   The window (Weave): the body's own art (Texture, Tile: the body art's file size, as the panel's fill tiles it) on
--     the trellis's diamonds and the half diamonds at its edges, a piece for each vine edge of each (8 m n at most). A
--     cell knits once every vine bounding it has passed it (from Time's start), over Knit (at least PANEL_FADE, done by
--     Time's end: Check), fading in over FADE_TIME: each piece a band growing in from its vine edge, its inner corners
--     moving from the edge's ends toward the cell's middle (smoothstep), soft where it grows (its inner corners KNIT_SOFT
--     of its strength at first, a gradient by the slots), so the art fills from the vines inward and a smaller and
--     smaller hole of the cell's own shape closes in its middle; done, the pieces meet exactly, whole.
--   The flowers (Blooms): at Count crossings spread over the trellis (in place of their nodes), bloom.png (Frames square
--     drawings side by side, its Stem on the crossing) Size across opens from a bud, a frame at most FrameRate a second
--     from BLOOM_DELAY after the crossing, and pulses once (BLOOM_PULSE); its spores rise BLOOM_SPORE after it is open.
--   The caps (Caps): Count small caps (cap.png, Base on the root's outer bark) Size across, standing out from the roots
--     and up, popping up (overshooting CAP_OVER, settling over CAP_POP) once a root has grown past them.
--   The spores (Spores): Count spores (Texture, ADD, Colors in turn) Size across rising from the flowers as they open
--     and from the roots as they break the ground, at Rise a second (slowing), wobbling (SPORE_WOBBLE across at
--     SPORE_SWAY a second) and twinkling (down to 1 - TWINKLE of their strength, the gentler of that and their fades),
--     faded in and out by time inside the room.
--   The light (Glow): Texture (ADD) over the body grown by GLOW_SPREAD of its least side (held inside the room, never
--     cut), rising from the weave's middle to its end and breathing (GLOW_BREATH of its strength, Pulse a second).
--   The panel shows under the weave over Reveal; the roots, the trellis, the flowers, the caps, the light and the weave
--     fade over Away.
--
-- Closing (Rot; the panel fades over Vanish and hides at Hide):
--   The sheet (Sheet): the body's art (Texture, Tile) as a lattice of at most MAX_SHEET cells about Cell across, over In
--     (linear, at least FADE_TIME).
--   The rot (Rot): a soft front (ROT_BAND of the body's height deep, deeper where Time is short, so a point it passes
--     darkens at most SIZE_STEP a frame) rises from the body's bottom past its top over Time (smoothstep); under it the
--     rot's art (Texture, white in its alpha, turned ROT_TURN and every ROT_TILE from the body, so its patches never
--     line up in a repeat) is drawn over each cell in Color at Alpha, by a gradient on the cell's corners (the slots,
--     each the gentler of the front's share there and the cell's fades, never their product), eating it in patches; as the front reaches a cell's bottom the cell withers over ROT_WITHER, tinted ROT_DARK of the
--     way toward Color.
--   The threads (Threads): Count glowing mycelium threads (Texture, ADD, Width wide, THREAD_SEGS segments) creeping up
--     across the sheet over the first THREAD_RISE of Time, wandering (THREAD_WANDER), unevenly spaced from the bottom,
--     every third branching off the one before from partway up once that has crept there; brightest at their creeping
--     tips (a gradient along them, THREAD_DIM THREAD_GLOW of the body's height behind); fading out evenly over Time's
--     last THREAD_FADE.
--   The sinking (Sink): the sheet's columns, gathered into a group for each root (Roots.Count, else every column), each
--     group grabbed at its own time in the first SINK_SPREAD of Time, from FADE_TIME after Vanish's end (Check), hauled
--     down as one joined piece (its cells share their corners; it narrows as a whole about its middle, where its root
--     holds it, to Shrink of its width by Time's end), eased in over SINK_EASE then steady, so it is swallowed by the
--     soil: each cell's way ends wholly under the soil's top line (as far as the room lets it; nearer where TRAVEL_SPEED
--     would not let it go further in its time, SINK_SHARE of it for every corner), and from when its lower edge reaches
--     that line (at the grab for one already reaching under it) it darkens SINK_DARK of the way toward SINK_SOIL of the
--     rot's colour and fades evenly by time over at least FADE_TIME, by its way's end (resting there under the line
--     where its way is shorter), the cell itself over the first CRUMBLE of that, its rot's patches as clods over the
--     last. Without a sink the sheet fades where it lies from Hide.
--   The roots (Roots): with Sink, a root (Texture, Width at the ground, tapering to CLOSE_TAPER) for each group, beside
--     its top cell's column (HOLD_ASIDE of its width out, inside the room and the soil's solid part), from its foot in
--     the soil's solid part (ROOT_FOOT of its width faded from nothing at its base by the slots: never cut) up, waving
--     gently (HOLD_WAVE of its width every HOLD_WAVELENGTH), to HOLD_BELOW of the cell under its top, then over the cell
--     in an arc of CURL radians to its middle, pointing down onto it; it grows over Time (from part grown where
--     TRAVEL_SPEED would not let it, its corners round the arc counted), fading in, so its tip curls over its cell by
--     Time's end (Check: by the sink's start); then hauls: its way goes down with the cell, the root sliding into the
--     ground (its bark with it), fading as its cell fades. Its tip (Tip, TipBase) is as wide as its end.
--   The soil (Soil): a band of loam (Texture, tiled every SOIL_TILE; Height at most SOIL_BODY of the body's height)
--     along the body's bottom, from SOIL_DOWN of Height
--     under it, SOIL_PAD of Height past each side or past the hauling roots (their wave and width) and its soft end,
--     inside the room, its top mounded (six knots each its own height, up
--     to SOIL_BUMP of Height), soft at every edge (a middle, three strips under its top, a strip at its foot and each
--     end, and four corners of two triangles each, gradients by the slots), over what sinks; fading in over SOIL_IN from
--     Time's start, then heaving up (its top from SOIL_LOW to SOIL_HIGH of Height above its foot), settling to
--     SOIL_SETTLE of it as it fades evenly over its last SOIL_OUT (from 1.5 FADE_TIME to SOIL_OUT_MOST), from FADE_TIME
--     after the sink's end (Check), once everything going under it has gone.
--   The litter (Litter): Count crumbs and dead leaves (Textures in turn, else Texture; Colors in turn), each popping
--     from a cell's lower edge as it goes under the soil's top line (spread over the sheet), falling into the soil,
--     spinning, faded in and out by time, their fall ending in the soil.
--   The spores (Spores): Count spores (ADD, Colors in turn) over the sheet drifting down at Fall, going out one by one.
--
-- A run keeps the theme's spec, its art and its colors as it began; the close draws at the panel's strength as it began.
-- ClearTime(phase, panel) is an upper bound on when the phase's last part has gone for that panel's body (closed form);
-- a run lingers until its own clear time (run.clear).
local tangle = {}
ns.Tangle = tangle
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, tangle)

tangle.Style = style
tangle.Random = math.random
tangle.BUDGET = 0.95
-- A window a part lights or moves over is at least this long (shorter, it went from nothing to full in one frame).
tangle.MIN_SPAN = 0.03
-- Every fade by time takes at least this long: linear, under 0.3 of a part's strength a frame at 30 frames a second.
tangle.FADE_TIME = 0.12
-- The panel's own alpha (Draw's return) comes and goes by smoothstep over Reveal and Vanish, at least this long:
-- smoothstep's steepest is 1.5 a span, 0.333 of it a frame at 30 a second. Every eased growth is held to it too.
tangle.PANEL_FADE = 0.15
-- Anything travelling, across and down together, at most this many units a second (scaled).
tangle.TRAVEL_SPEED = 5000
-- The least Bag Scale BetterBags allows (its slider, config/catalog.lua: min = 50): ClearTime with no body assumes it.
tangle.LEAST_SCALE = 0.5
-- A growth's size steps at most this share of its whole a frame at 30 a second.
tangle.SIZE_STEP = 0.3

-- The open's parts.
tangle.MAX_VINES = 6
tangle.MAX_BLOOMS = 5
tangle.MAX_CAPS = 6
tangle.MAX_SPORES = 16
tangle.MAX_CRUMBS = 6
tangle.ROOT_SEGS = 8
tangle.TRELLIS_ASPECT = 1.6
tangle.ROOT_ASPECT = 4
tangle.ROOT_TAPER = 0.45
tangle.ROOT_ARCH = 0.25
tangle.ROOT_TIP = 1
tangle.KNIT_SOFT = 0.35
tangle.ROOT_SHARE = 0.85
tangle.ROOT_EASE = 1
tangle.ROOT_SETTLE = 0.3
tangle.SWAY_WAVE = 6
tangle.SWAY_RATE = 1.2
tangle.CRUMB_SIZE = { 4, 9 }
tangle.CRUMB_LIFE = { 0.35, 0.6 }
tangle.CRUMB_KICK = 160
tangle.VINE_ASPECT = 8
tangle.VINE_TIP = 2
tangle.VINE_SHARE = 0.85
tangle.VINE_LAG = 0.03
tangle.PATCH = 0.3
tangle.HALO = 5
tangle.HALO_REST = 0.45
tangle.HALO_DIM = 0.3
tangle.HALO_GROW = 0.25
tangle.BLOOM_DELAY = 0.04
tangle.BLOOM_PULSE = 0.1
tangle.BLOOM_PULSE_TIME = 0.35
tangle.BLOOM_SPORE = 0.1
tangle.CAP_DELAY = 0.05
tangle.CAP_POP = 0.24
tangle.CAP_OVER = 0.12
tangle.CAP_REACH = 0.7
tangle.CAP_SIT = 0.35
tangle.SPORE_SPREAD = 40
tangle.SPORE_WOBBLE = 6
tangle.SPORE_SWAY = 0.8
tangle.TWINKLE = 0.3
tangle.TWINKLE_RATE = 2.5
tangle.GLOW_SPREAD = 0.3
tangle.GLOW_BREATH = 0.25

-- The close's parts.
tangle.MAX_SHEET = 40
tangle.MAX_THREADS = 6
tangle.THREAD_SEGS = 3
tangle.MAX_ROOTS = 4
tangle.HOLD_SEGS = 5
tangle.ROOT_FOOT = 2
tangle.MAX_LITTER = 16
tangle.MAX_FALL = 10
tangle.SOIL_PIECES = 15
tangle.ROT_WITHER = 0.3
tangle.ROT_DARK = 0.35
tangle.ROT_TILE = 512
tangle.ROT_TURN = 0.43
tangle.ROT_BAND = 0.45
tangle.ROT_LEAST = 0.3
tangle.THREAD_ASPECT = 8
tangle.THREAD_RISE = 0.7
tangle.THREAD_FADE = 0.3
tangle.THREAD_WANDER = 0.5
tangle.THREAD_GLOW = 0.45
tangle.THREAD_DIM = 0.4
tangle.SINK_SPREAD = 0.1
tangle.SINK_EASE = 0.12
tangle.SINK_SHARE = 0.85
tangle.SINK_FADE = 0.3
tangle.CRUMBLE = 0.6
tangle.SINK_DARK = 0.9
tangle.SINK_SOIL = 0.15
tangle.CLOSE_TAPER = 0.45
tangle.CURL = 2.4
tangle.HOLD_BELOW = 0.1
tangle.HOLD_ASIDE = 0.6
tangle.HOLD_WAVE = 0.5
tangle.HOLD_WAVELENGTH = 12
tangle.ROOT_BELOW = 0.5
tangle.SOIL_TILE = 192
tangle.SOIL_DOWN = 0.4
tangle.SOIL_PAD = 0.4
tangle.SOIL_BODY = 0.14
tangle.SOIL_END = 0.8
tangle.SOIL_BUMP = 0.35
tangle.SOIL_LOW = 0.8
tangle.SOIL_HIGH = 1.4
tangle.SOIL_SETTLE = 1.25
tangle.SOIL_TOP = 0.55
tangle.SOIL_FOOT = 0.2
tangle.SOIL_IN = 0.18
tangle.SOIL_HEAVE = 0.3
tangle.SOIL_OUT = 0.25
tangle.SOIL_OUT_MOST = 0.2
tangle.SOIL_LEAST = 0.6
tangle.LITTER_G = 900
tangle.LITTER_DRIFT = 60

-- What a run takes, worst case, for any data Check takes. The trellis of a Count of vines is m by n diamonds with
-- 2 (m + n - 1) vines: 8 m n pieces, 2 m n - m - n + 1 crossings (each a node or a flower), (m - 1) (n - 1) over-passes;
-- the most for MAX_VINES worked out here. The open: two roots of ROOT_SEGS segments and a tip each, the pieces, a vine and
-- a tip for each vine, the over-passes, the crossings, MAX_CAPS caps, MAX_SPORES spores, MAX_CRUMBS crumbs and the light.
-- The close: MAX_SHEET cells with the rot over each, MAX_THREADS threads of THREAD_SEGS segments, MAX_ROOTS roots of HOLD_SEGS segments and
-- their tips, the soil's SOIL_PIECES, MAX_LITTER bits of litter and MAX_FALL spores.
do
  local pieces, crossings, passes = 0, 0, 0
  for m = 1, tangle.MAX_VINES do
    for n = 1, tangle.MAX_VINES do
      if 2 * (m + n - 1) <= tangle.MAX_VINES then
        pieces = math.max(pieces, 8 * m * n)
        crossings = math.max(crossings, 2 * m * n - m - n + 1)
        passes = math.max(passes, (m - 1) * (n - 1))
      end
    end
  end
  tangle.MAX_PIECES, tangle.MAX_CROSSINGS, tangle.MAX_PASSES = pieces, crossings, passes
  tangle.OPEN_MOST = 2 * (tangle.ROOT_SEGS + 1) + pieces + 2 * tangle.MAX_VINES + passes + crossings + tangle.MAX_CAPS
    + tangle.MAX_SPORES + tangle.MAX_CRUMBS + 1
  tangle.CLOSE_MOST = 2 * tangle.MAX_SHEET + tangle.MAX_THREADS * tangle.THREAD_SEGS
    + (tangle.HOLD_SEGS + 1) * tangle.MAX_ROOTS + tangle.SOIL_PIECES + tangle.MAX_LITTER + tangle.MAX_FALL
end

tangle.KEYS = { Open = true, Close = true }
tangle.OPEN_KEYS = { Reveal = true, Away = true, Margin = true, Roots = true, Vines = true, Weave = true, Blooms = true,
  Caps = true, Spores = true, Glow = true }
tangle.CLOSE_KEYS = { Hide = true, Vanish = true, Margin = true, Sheet = true, Rot = true, Threads = true, Roots = true,
  Sink = true, Soil = true, Litter = true, Spores = true }
local function keys(list)
  local out = {}
  for _, k in ipairs(list) do out[k] = true end
  return out
end
local LOOK = { "Texture", "Color", "Alpha", "BlendMode" }
local function with(list)
  for _, k in ipairs(LOOK) do table.insert(list, k) end
  return keys(list)
end
tangle.PART_KEYS = {
  ["Open.Roots"] = with({ "Tip", "Width", "Time", "Sway", "TipBase", "Crumb", "CrumbColor", "Crumbs" }),
  ["Open.Vines"] = with({ "Tip", "Halo", "Glow", "Width", "Count", "Time" }),
  ["Open.Weave"] = with({ "Tile", "Time", "Knit" }),
  ["Open.Blooms"] = with({ "Size", "Frames", "FrameRate", "Count", "Stem" }),
  ["Open.Caps"] = with({ "Size", "Count", "Base" }),
  ["Open.Spores"] = with({ "Colors", "Count", "Size", "Life", "Rise" }),
  ["Open.Glow"] = with({ "Pulse" }),
  ["Close.Sheet"] = with({ "Tile", "Cell", "In" }),
  ["Close.Rot"] = with({ "Time" }),
  ["Close.Threads"] = with({ "Count", "Width", "Time" }),
  ["Close.Roots"] = with({ "Tip", "TipBase", "Width", "Count", "Time" }),
  ["Close.Sink"] = keys({ "Time", "Shrink" }),
  ["Close.Soil"] = with({ "Height", "Time" }),
  ["Close.Litter"] = with({ "Textures", "Colors", "Count", "Size", "Life" }),
  ["Close.Spores"] = with({ "Colors", "Count", "Size", "Life", "Fall" }),
}

local N, SIZE, WINDOW, NAMES = "number", "size", "window", "names"
local PARTS = {
  [""] = { parts = { Open = "Open", Close = "Close" } },
  Open = { parts = { Roots = "Open.Roots", Vines = "Open.Vines", Weave = "Open.Weave", Blooms = "Open.Blooms",
    Caps = "Open.Caps", Spores = "Open.Spores", Glow = "Open.Glow" },
    kinds = { Reveal = WINDOW, Away = WINDOW, Margin = "nonnegative?" } },
  ["Open.Roots"] = { kinds = { Texture = "texture", Tip = "texture", Alpha = N, Width = "positive", Time = WINDOW,
    Sway = "half?", TipBase = "point?", Crumb = "texture?", Crumbs = "count?" } },
  ["Open.Vines"] = { kinds = { Texture = "texture", Tip = "texture", Halo = "texture?", Alpha = N, Width = "positive",
    Count = "vines", Time = WINDOW } },
  ["Open.Weave"] = { kinds = { Texture = "texture", Alpha = N, Tile = "positive?", Time = WINDOW,
    Knit = "nonnegative?" } },
  ["Open.Blooms"] = { kinds = { Texture = "texture", Alpha = N, Size = "positive", Frames = "count1?",
    FrameRate = "positive", Count = "count", Stem = "point?" } },
  ["Open.Caps"] = { kinds = { Texture = "texture", Alpha = N, Size = "positive", Count = "count", Base = "point?" } },
  ["Open.Spores"] = { kinds = { Texture = "texture", Colors = NAMES, Alpha = N, Count = "count", Size = SIZE,
    Life = "life", Rise = "nonnegative?" } },
  ["Open.Glow"] = { kinds = { Texture = "texture", Alpha = "unit?", Pulse = "nonnegative?" } },
  Close = { parts = { Sheet = "Close.Sheet", Rot = "Close.Rot", Threads = "Close.Threads", Roots = "Close.Roots",
    Sink = "Close.Sink", Soil = "Close.Soil", Litter = "Close.Litter", Spores = "Close.Spores" },
    kinds = { Hide = N, Vanish = WINDOW, Margin = "nonnegative?" } },
  ["Close.Sheet"] = { kinds = { Texture = "texture", Alpha = N, Tile = "positive?", Cell = "positive", In = WINDOW } },
  ["Close.Rot"] = { kinds = { Texture = "texture", Alpha = "unit?", Time = WINDOW } },
  ["Close.Threads"] = { kinds = { Texture = "texture", Alpha = N, Count = "count", Width = "positive",
    Time = WINDOW } },
  ["Close.Roots"] = { kinds = { Texture = "texture", Tip = "texture", Alpha = N, TipBase = "point?",
    Width = "positive", Count = "count1", Time = WINDOW } },
  ["Close.Sink"] = { kinds = { Time = WINDOW, Shrink = "unit?" } },
  ["Close.Soil"] = { kinds = { Texture = "texture", Alpha = N, Height = "positive", Time = WINDOW } },
  ["Close.Litter"] = { kinds = { Texture = "texture?", Textures = "textures?", Colors = NAMES, Alpha = N,
    Count = "count", Size = SIZE, Life = "life" } },
  ["Close.Spores"] = { kinds = { Texture = "texture", Colors = NAMES, Alpha = N, Count = "count", Size = SIZE,
    Life = "life", Fall = "nonnegative?" } },
}

local function add(list, path, needs)
  for _, need in ipairs(needs) do
    table.insert(list, { path .. "." .. need[1], need[2] })
  end
end

local NEEDS = { { "Open.Reveal", WINDOW }, { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW } }
add(NEEDS, "Open.Roots", { { "Texture", "texture" }, { "Tip", "texture" }, { "Width", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Open.Vines", { { "Texture", "texture" }, { "Tip", "texture" }, { "Width", "positive" }, { "Count", "vines" },
  { "Time", WINDOW } })
add(NEEDS, "Open.Weave", { { "Texture", "texture" }, { "Time", WINDOW } })
add(NEEDS, "Open.Blooms", { { "Texture", "texture" }, { "Size", "positive" }, { "FrameRate", "positive" },
  { "Count", "count" } })
add(NEEDS, "Open.Caps", { { "Texture", "texture" }, { "Size", "positive" }, { "Count", "count" } })
add(NEEDS, "Open.Spores", { { "Texture", "texture" }, { "Colors", NAMES }, { "Count", "count" }, { "Size", SIZE },
  { "Life", "life" } })
add(NEEDS, "Open.Glow", { { "Texture", "texture" } })
add(NEEDS, "Close.Sheet", { { "Texture", "texture" }, { "Cell", "positive" }, { "In", WINDOW } })
add(NEEDS, "Close.Rot", { { "Texture", "texture" }, { "Time", WINDOW } })
add(NEEDS, "Close.Threads", { { "Texture", "texture" }, { "Count", "count" }, { "Width", "positive" },
  { "Time", WINDOW } })
add(NEEDS, "Close.Roots", { { "Texture", "texture" }, { "Tip", "texture" }, { "Width", "positive" },
  { "Count", "count1" }, { "Time", WINDOW } })
add(NEEDS, "Close.Sink", { { "Time", WINDOW } })
add(NEEDS, "Close.Soil", { { "Texture", "texture" }, { "Height", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Close.Litter", { { "Colors", NAMES }, { "Count", "count" }, { "Size", SIZE }, { "Life", "life" } })
add(NEEDS, "Close.Spores", { { "Texture", "texture" }, { "Colors", NAMES }, { "Count", "count" }, { "Size", SIZE },
  { "Life", "life" } })

local MESSAGES = {
  [N] = "a number",
  [SIZE] = "two numbers more than nothing, the first no larger",
  [WINDOW] = "two numbers from 0, the first earlier",
  [NAMES] = "palette names",
  ["unit?"] = "a share from 0 to 1",
  ["half?"] = "a share from 0 to 0.5",
  vines = "a whole number from 2 to " .. tangle.MAX_VINES,
  count = "a whole number from 0",
  ["count?"] = "a whole number from 0",
  count1 = "a whole number from 1",
  ["count1?"] = "a whole number from 1",
  positive = "more than nothing",
  ["positive?"] = "more than nothing",
  ["nonnegative?"] = "no less than nothing",
  life = "more than nothing, or two numbers more than nothing, the first no larger",
  texture = "a texture",
  ["texture?"] = "a texture",
  ["textures?"] = "a list of textures",
  ["point?"] = "a point on its canvas (two shares from 0 to 1)",
}

local EPS = 1e-6

-- Infinities and NaN pass as numbers but leave corners and texture coordinates NaN (Sunfire's second review).
local function finite(x)
  return type(x) ~= "number" or (x == x and x > -math.huge and x < math.huge)
end

local function count(v)
  return type(v) == "number" and finite(v) and v >= 0 and v == math.floor(v)
end

local function unit(v)
  return type(v) == "number" and finite(v) and v >= 0 and v <= 1
end

local function isTexture(v)
  -- A Textures name or a file by path or ID: a part with none would draw nothing, silently.
  return type(v) == "string" or type(v) == "number"
end

local function textures(v)
  if type(v) ~= "table" or #v == 0 then return false end
  for _, item in ipairs(v) do
    if not isTexture(item) then return false end
  end
  return true
end

local function point(v)
  return type(v) == "table" and unit(v[1]) and unit(v[2])
end

local function fits(kind, v)
  if not finite(v) then
    return false
  end
  if type(v) == "table" then
    for _, x in ipairs(v) do
      if not finite(x) then return false end
    end
  end
  local two = type(v) == "table" and type(v[1]) == "number" and type(v[2]) == "number"
  local function num(x) return type(x) == "number" end
  if kind == N then
    return num(v)
  elseif kind == SIZE then
    return two and v[1] > 0 and v[1] <= v[2]
  elseif kind == WINDOW then
    return two and v[1] >= 0 and v[1] < v[2]
  elseif kind == "unit?" then
    return v == nil or unit(v)
  elseif kind == "half?" then
    return v == nil or (num(v) and v >= 0 and v <= 0.5)
  elseif kind == "vines" then
    return count(v) and v >= 2 and v <= tangle.MAX_VINES
  elseif kind == "point?" then
    return v == nil or point(v)
  elseif kind == "life" then
    return (num(v) and v > 0) or (two and v[1] > 0 and v[1] <= v[2])
  elseif kind == "count" then
    return count(v)
  elseif kind == "count?" then
    return v == nil or count(v)
  elseif kind == "count1" then
    return count(v) and v >= 1
  elseif kind == "count1?" then
    return v == nil or (count(v) and v >= 1)
  elseif kind == "positive" then
    return num(v) and v > 0
  elseif kind == "positive?" then
    return v == nil or (num(v) and v > 0)
  elseif kind == "nonnegative?" then
    return v == nil or (num(v) and v >= 0)
  elseif kind == "texture" then
    return isTexture(v)
  elseif kind == "texture?" then
    return v == nil or isTexture(v)
  elseif kind == "textures?" then
    return v == nil or textures(v)
  end
  if type(v) ~= "table" or #v == 0 then
    return false
  end
  for _, item in ipairs(v) do
    if type(item) ~= "string" then
      return false
    end
  end
  return true
end

local function span(w)
  return w[2] - w[1]
end

-- The longest and shortest a Life (a range, or one number: 0.8 to 1 of it, lifeOf) gives.
local function lifeMost(L)
  return type(L) == "table" and L[2] or L
end

local function lifeLeast(L)
  return type(L) == "table" and L[1] or 0.8 * L
end

-- The keys naming art and colours in each part (BetterBags' own Check walks Texture, Color and Colors; this one names
-- every one its theme lacks, in the lists of art too).
local ART_KEYS = { "Texture", "Tip", "Halo", "Crumb" }
local ART_LISTS = { "Textures" }
local COLOR_KEYS = { "Color", "Glow", "CrumbColor" }

-- Check returns what a Panel.Tangle gets wrong, each as "Panel.Tangle.<path>: problem" (unknown keys, non-tables,
-- kinds, what a run needs, parts without what they belong to, art and colours its theme lacks; the open's Reveal by
-- BUDGET and at least PANEL_FADE, Away from Reveal's end and at least FADE_TIME; the roots' growth at least PANEL_FADE
-- and up before the vines cross the middle; the vines from the roots' start, at least PANEL_FADE after the roots are up
-- (VINE_LAG after); the weave ending at least PANEL_FADE after the vines and by Reveal's start, its Knit at least
-- PANEL_FADE; the close's Vanish by Hide and at least PANEL_FADE, the sheet up by Vanish's start over at least
-- FADE_TIME, the sink from FADE_TIME after Vanish's end and at least 2 PANEL_FADE long, the roots at their cells by its start and
-- growing at least PANEL_FADE, the rot at least PANEL_FADE, the threads at least 2 FADE_TIME, the soil at least
-- SOIL_LEAST; the caps; MIN_SPAN for every window a part lights or moves over; lives of 2 FADE_TIME); empty for one with
-- nothing wrong. Bad data is refused here rather than drawn some way: the hooks turn themselves off for the session on
-- any failure in a run. Names are read against theme's Palette and Textures (the theme in use, NextStyle's, when none is
-- given); a file by path or ID, or a colour given outright, is what it is.
---@param spec table
---@param theme? table
---@return string[]
function tangle:Check(spec, theme)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Tangle." .. path .. ": " .. text)
    named[path] = true
  end
  -- Names are read as the runtime reads them. style.Theme is already resolved; a theme given as written inherits what
  -- it does not set from its Parent, else Default (BetterBags: sonata/resolve.lua resolve:Chain, "a theme without a
  -- Parent inherits from base"; sonata/next.lua BASE = "Default", sonataNext:Resolve), so a name it lacks is looked up
  -- there too.
  local names = theme or style.Theme or {}
  local palette, arts = names.Palette or {}, names.Textures or {}
  if theme ~= nil then
    local registry = addon:GetModule('SonataNext', true)
    local found, base = pcall(function() return registry and registry:Resolve(theme.Parent or "Default") end)
    if found and type(base) == "table" then
      local function over(own, inherited)
        return setmetatable({}, { __index = function(_, k)
          local v = own[k]
          if v == nil then v = inherited[k] end
          return v
        end })
      end
      palette, arts = over(palette, base.Palette or {}), over(arts, base.Textures or {})
    end
  end
  local function art(path, v)
    if type(v) == "string" and arts[v] == nil and not v:find("[\\/]") then
      problem(path, "no texture named " .. v)
    end
  end
  local function walk(node, path)
    local P = PARTS[path]
    local allowed = path == "" and self.KEYS or path == "Open" and self.OPEN_KEYS or path == "Close" and self.CLOSE_KEYS
      or self.PART_KEYS[path]
    for k, v in pairs(node) do
      local here = path == "" and tostring(k) or path .. "." .. tostring(k)
      local kind = P.kinds and P.kinds[k]
      if not allowed[k] then
        problem(here, "no such part")
      elseif P.parts and P.parts[k] then
        if type(v) == "table" then
          walk(v, P.parts[k])
        else
          problem(here, "a table")
        end
      elseif kind ~= nil and not fits(kind, v) then
        problem(here, MESSAGES[kind])
      end
    end
    if P.parts == nil then
      for _, k in ipairs(ART_KEYS) do
        if allowed[k] then art(path .. "." .. k, node[k]) end
      end
      for _, k in ipairs(ART_LISTS) do
        if allowed[k] and type(node[k]) == "table" then
          for _, v in ipairs(node[k]) do art(path .. "." .. k, v) end
        end
      end
      for _, k in ipairs(COLOR_KEYS) do
        local v = node[k]
        if allowed[k] and type(v) == "string" and palette[v] == nil then
          problem(path .. "." .. k, "no color named " .. v)
        end
      end
      if allowed.Colors and type(node.Colors) == "table" then
        for _, v in ipairs(node.Colors) do
          if type(v) == "string" and palette[v] == nil then
            problem(path .. ".Colors", "no color named " .. v)
          end
        end
      end
    end
  end
  if type(spec) ~= "table" then
    return { "Panel.Tangle: a table" }
  end
  walk(spec, "")
  local function at(path)
    local node = spec
    for name in path:gmatch("[^.]+") do
      if type(node) ~= "table" then
        return nil
      end
      node = node[name]
    end
    return node
  end
  for _, need in ipairs(NEEDS) do
    local path, kind = need[1], need[2]
    local parent = at(path:match("^(.*)%.[^.]+$"))
    if type(parent) == "table" and not named[path] and not fits(kind, parent[path:match("([^.]+)$")]) then
      problem(path, MESSAGES[kind])
    end
  end
  local function part(node, name)
    return type(node) == "table" and type(node[name]) == "table" and node[name] or nil
  end
  local function needs(node, name, base, path, why)
    if node and node[name] ~= nil and part(node, base) == nil then
      problem(path, "needs " .. base .. ": " .. why)
    end
  end
  local function ok(node, name, kind)
    return node ~= nil and fits(kind, node[name])
  end
  local function win(node, name)
    return ok(node, name, WINDOW) and node[name] or nil
  end
  local function long(node, name, path, least)
    least = least or self.MIN_SPAN
    if ok(node, name, WINDOW) and span(node[name]) < least - EPS then
      problem(path, "at least " .. math.floor(least * 1000 + 0.5) / 1000 .. " long")
    end
  end
  local function short(node, name, path, least)
    if ok(node, name, "life") and lifeLeast(node[name]) < least - EPS then
      problem(path, "at least " .. least .. " long")
    end
  end
  local function most(node, name, path, top)
    if ok(node, name, "count") and node[name] > top then
      problem(path, "at most " .. top)
    end
  end
  local FT, PF = self.FADE_TIME, self.PANEL_FADE

  local O = part(spec, "Open")
  local reveal = O and win(O, "Reveal")
  if reveal and reveal[2] > self.BUDGET then
    problem("Open.Reveal", "ends by " .. self.BUDGET .. ", the second a bank waits for its panel")
  end
  local Ro, Vi, We, Bl, Ca, Sp = part(O, "Roots"), part(O, "Vines"), part(O, "Weave"), part(O, "Blooms"),
    part(O, "Caps"), part(O, "Spores")
  if Ro and not named["Open.Away"] and not fits(WINDOW, O.Away) then
    problem("Open.Away", MESSAGES[WINDOW])
  end
  needs(O, "Vines", "Roots", "Open.Vines", "they grow from them")
  needs(O, "Caps", "Roots", "Open.Caps", "they pop up along them")
  needs(O, "Spores", "Roots", "Open.Spores", "they rise from them")
  needs(O, "Weave", "Vines", "Open.Weave", "it knits behind them")
  needs(O, "Blooms", "Vines", "Open.Blooms", "they open where they cross")
  needs(O, "Glow", "Weave", "Open.Glow", "it breathes from it")
  local roots, vines, weave = win(Ro, "Time"), win(Vi, "Time"), win(We, "Time")
  long(Ro, "Time", "Open.Roots.Time", PF)
  long(Vi, "Time", "Open.Vines.Time", PF)
  long(We, "Time", "Open.Weave.Time", PF)
  if We and type(We.Knit) == "number" and finite(We.Knit) and We.Knit < PF - EPS then
    problem("Open.Weave.Knit", "at least " .. PF)
  end
  if roots and vines then
    if roots[2] > (vines[1] + vines[2]) / 2 + EPS then
      problem("Open.Roots.Time", "up before the vines cross the middle")
    end
    if vines[1] < roots[1] - EPS then
      problem("Open.Vines.Time", "from the roots' start")
    end
    if vines[2] - math.max(vines[1], roots[2] + self.VINE_LAG) < PF - EPS then
      problem("Open.Vines.Time", "at least " .. PF .. " after the roots are up")
    end
  end
  if weave and vines and weave[2] - vines[2] < PF - EPS then
    problem("Open.Weave.Time", "ending at least " .. PF .. " after the vines")
  end
  if weave and reveal and weave[2] > reveal[1] + EPS then
    problem("Open.Weave.Time", "done by Reveal's start")
  end
  most(Ro, "Crumbs", "Open.Roots.Crumbs", self.MAX_CRUMBS)
  most(Bl, "Count", "Open.Blooms.Count", self.MAX_BLOOMS)
  most(Ca, "Count", "Open.Caps.Count", self.MAX_CAPS)
  most(Sp, "Count", "Open.Spores.Count", self.MAX_SPORES)
  short(Sp, "Life", "Open.Spores.Life", 2 * FT)
  if reveal and fits(WINDOW, O.Away) and O.Away[1] < reveal[2] - EPS then
    problem("Open.Away", "from no earlier than Reveal's end")
  end
  -- The panel's title, buttons and items come out from under the weave over Away (Troll review 2).
  long(O, "Away", "Open.Away", FT)
  long(O, "Reveal", "Open.Reveal", PF)

  local C = part(spec, "Close")
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide + EPS then
    problem("Close.Vanish", "ends by Hide")
  end
  long(C, "Vanish", "Close.Vanish", PF)
  local Sh, Rt, Th, Cr, Sk, So, Li, Cs = part(C, "Sheet"), part(C, "Rot"), part(C, "Threads"), part(C, "Roots"),
    part(C, "Sink"), part(C, "Soil"), part(C, "Litter"), part(C, "Spores")
  needs(C, "Rot", "Sheet", "Close.Rot", "it withers its cells")
  needs(C, "Threads", "Sheet", "Close.Threads", "they creep across it")
  needs(C, "Sink", "Sheet", "Close.Sink", "its cells sink")
  needs(C, "Litter", "Sheet", "Close.Litter", "it falls from its cells")
  needs(C, "Roots", "Sink", "Close.Roots", "they haul the cells under")
  needs(C, "Soil", "Sheet", "Close.Soil", "its cells sink into it")
  needs(C, "Spores", "Sheet", "Close.Spores", "they drift over it")
  if Li and Li.Texture == nil and Li.Textures == nil then
    problem("Close.Litter.Textures", "a texture or a list of them")
  end
  local vanish = C and win(C, "Vanish")
  local inW, sink, reach = win(Sh, "In"), win(Sk, "Time"), win(Cr, "Time")
  long(Sh, "In", "Close.Sheet.In", FT)
  if inW and vanish and inW[2] > vanish[1] + EPS then
    problem("Close.Sheet.In", "up by Vanish's start")
  end
  long(Sk, "Time", "Close.Sink.Time", 2 * PF)
  if sink and vanish and sink[1] < vanish[2] + FT - EPS then
    -- A cell dragged away (or fading as it goes under) would uncover the panel under it while it still shows
    -- (Avalanche's rule): its fade may begin up to FADE_TIME before its column is grabbed.
    problem("Close.Sink.Time", "from FADE_TIME after Vanish's end")
  end
  long(Cr, "Time", "Close.Roots.Time", PF)
  if reach and sink and reach[2] > sink[1] + EPS then
    problem("Close.Roots.Time", "at their cells by the sink's start")
  end
  long(Rt, "Time", "Close.Rot.Time", self.ROT_LEAST)
  long(Th, "Time", "Close.Threads.Time", 2 * FT)
  long(So, "Time", "Close.Soil.Time", self.SOIL_LEAST)
  local soil = win(So, "Time")
  -- Everything going under it (the cells, then the litter) is under it before it goes (review 2, 2.3).
  local after = Li and 2 * FT or FT
  if soil and sink and soil[2] - self:SoilOut(span(soil)) < sink[2] + after - EPS then
    problem("Close.Soil.Time", "fading out from " .. (Li and "2 FADE_TIME" or "FADE_TIME") .. " after the sink's end")
  end
  most(Th, "Count", "Close.Threads.Count", self.MAX_THREADS)
  most(Cr, "Count", "Close.Roots.Count", self.MAX_ROOTS)
  most(Li, "Count", "Close.Litter.Count", self.MAX_LITTER)
  most(Cs, "Count", "Close.Spores.Count", self.MAX_FALL)
  short(Li, "Life", "Close.Litter.Life", 2 * FT)
  short(Cs, "Life", "Close.Spores.Life", 2 * FT)
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4

---@class NextTangleRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesTangleRun')
end

function tangle:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function tangle:Spec()
  return style.Theme.Panel.Tangle or nil
end

function tangle:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function tangle:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

local newRun

function tangle:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function tangle:OpenTime()
  return self:OpenLock()
end

function tangle:CloseTime()
  return self:Spec().Close.Hide
end

-- ClearTime(phase, panel) is when the phase's last part has gone, for the panel's body: no run lingers past it. With no
-- panel, for a body as tall and as wide as UIParent (the most a panel's body can be), at full scale and at LEAST_SCALE.
function tangle:ClearTime(phase, panel)
  local S = self:Spec()
  if panel ~= nil then
    return newRun(S, phase, panel):bound()
  end
  local clear = 0
  for _, scale in ipairs({ 1, tangle.LEAST_SCALE }) do
    local body = { BodyRect = function()
      return 0, UIParent:GetHeight(), UIParent:GetHeight(), UIParent:GetWidth(), scale
    end }
    clear = math.max(clear, newRun(S, phase, body):bound())
  end
  return clear
end

function tangle:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(61)
    layer:EnableMouse(false)
    layer.driver = CreateFrame("Frame", nil, layer)
    self.layer = layer
  end
  return self.layer
end

local function clamp(x, a, b)
  return math.max(a, math.min(b, x))
end

local function between(range)
  return range[1] + (range[2] - range[1]) * tangle.Random()
end

local function smooth(x)
  x = clamp(x, 0, 1)
  return x * x * (3 - 2 * x)
end

local function smoothstep(e0, e1, x)
  if e1 - e0 <= 0 then
    return x >= e0 and 1 or 0
  end
  return smooth((x - e0) / (e1 - e0))
end

-- unsmooth returns where smoothstep reaches e (closed form: u = 1/2 - sin(asin(1 - 2 e) / 3)).
local function unsmooth(e)
  if e <= 0 then return 0 end
  if e >= 1 then return 1 end
  return 0.5 - math.sin(math.asin(1 - 2 * e) / 3)
end

-- ramp is a linear fade from a to b (a window of nothing steps at a).
local function ramp(a, b, x)
  if b - a <= 0 then
    return x >= a and 1 or 0
  end
  return clamp((x - a) / (b - a), 0, 1)
end

local function lerp(a, b, k)
  return a + (b - a) * k
end

local function lifeOf(L)
  if type(L) == "table" then
    return between(L)
  end
  return L * (0.8 + 0.2 * tangle.Random())
end

local function hyp(x, y)
  return math.sqrt(x * x + y * y)
end

-- settle returns how far into place a thing popping up over its time is u of the way through (1 its place): REACH of
-- it by smoothstep to 1 + ov, then back onto 1 (Hunt's hide).
local function settle(u, ov)
  local R = tangle.CAP_REACH
  u = clamp(u, 0, 1)
  if u <= R then
    return (1 + ov) * smooth(u / R)
  end
  return 1 + ov * (1 - smooth((u - R) / (1 - R)))
end

-- A growth: length L over dur seconds from t0, its speed at most v, its size step a frame within SIZE_STEP: it starts
-- part grown (L0) where the whole way would pass v, else eases out by k (g(u) = (1 + k) u - k u^2, fastest 1 + k at its
-- start). grownAt returns its length at t; grownWhen when it reaches d (closed form).
local function plan(L, dur, v, ease)
  local G = { L = math.max(L, 0), dur = math.max(dur, EPS), L0 = 0, k = 0 }
  local lin = math.max(v, 0) * G.dur
  if G.L <= EPS then
    return G
  end
  if G.L > lin then
    G.L0 = G.L - lin
    return G
  end
  G.k = clamp(math.min(ease, lin / G.L - 1, tangle.SIZE_STEP * 30 * G.dur - 1), 0, 1)
  return G
end

local function grownAt(G, t0, t)
  local u = clamp((t - t0) / G.dur, 0, 1)
  return G.L0 + (G.L - G.L0) * ((1 + G.k) * u - G.k * u * u)
end

local function grownWhen(G, t0, d)
  if d <= G.L0 or G.L - G.L0 <= EPS then
    return t0
  end
  local g = clamp((d - G.L0) / (G.L - G.L0), 0, 1)
  local u = g
  if G.k > 1e-9 then
    local a = 1 + G.k
    u = (a - math.sqrt(math.max(0, a * a - 4 * G.k * g))) / (2 * G.k)
  end
  return t0 + clamp(u, 0, 1) * G.dur
end

-- take hands out a pooled texture with nothing left of its last run: no gradient (SetVertexColor replaces one, as the
-- client does: warcraft.wiki.gg Region:SetVertexColor; BetterBags' mock likewise), the whole of its art, its corners
-- where its rect puts them, hidden.
local function take(drawLayer, sublevel)
  local t = table.remove(tangle.pool)
  if t == nil then
    local layer = tangle:Layer()
    t = layer:CreateTexture(nil, "ARTWORK")
    t:SetPoint("BOTTOMLEFT", layer, "BOTTOMLEFT", 0, 0)
    t:SetSize(1, 1)
    t:SetSnapToPixelGrid(false)
    t:SetTexelSnappingBias(0)
  end
  t:SetVertexColor(1, 1, 1, 1)
  t:SetTexCoord(0, 0, 0, 1, 1, 0, 1, 1)
  for k = 1, 4 do
    t:SetVertexOffset(k, 0, 0)
  end
  t:SetDrawLayer(drawLayer, sublevel)
  t:Hide()
  return t
end

function runProto:take(sublevel, drawLayer)
  local t = take(drawLayer or "ARTWORK", sublevel)
  table.insert(self.taken, t)
  return t
end

-- paint gives a texture its art (the part's Texture, or art in its place), its wrap modes (CLAMP unless told: both are
-- set every time, a pooled texture keeps nothing) and blend mode (the part's, else blend) and returns its color, read
-- now (colorName names one in place of the part's Color), remembering its own alpha.
function runProto:paint(t, spec, blend, colorName, art, wrapH, wrapV)
  t:SetTexture(style:TexturePath(art or spec.Texture), wrapH or "CLAMP", wrapV or "CLAMP")
  t:SetBlendMode(spec.BlendMode or blend)
  local c = { style:RGBA(colorName or spec.Color or "White", spec.Alpha) }
  self.own[t] = c[4]
  return c
end

-- owns returns each texture the run took and the alpha it is drawn at full strength.
function runProto:owns()
  return self.own
end

local function tint(t, c, strength)
  t:SetVertexColor(c[1], c[2], c[3], c[4] * strength)
end

-- shade lights a texture quad drew with a gradient between its corners' own strengths (each corner's g, times mul), by
-- the vertex slots quad reports (UL, LL, UR, LR): HORIZONTAL when the two left slots match and the two right ones do
-- (its first colour on UL and LL), else VERTICAL (its first colour at the bottom, LL and LR), so the gradient lights the
-- right way on the screen whichever way the corners landed (Mag'har review 1 and 2). TextureBase:SetGradient with
-- style:CreateColor, as Stampede's drawKodo.
local function shade(t, c, a, b, cc, d, mul)
  local rgb = { c[1], c[2], c[3] }
  if math.abs(a.g - b.g) <= 1e-9 and math.abs(cc.g - d.g) <= 1e-9 then
    t:SetGradient("HORIZONTAL", style:CreateColor(rgb, c[4] * a.g * mul), style:CreateColor(rgb, c[4] * cc.g * mul))
  else
    t:SetGradient("VERTICAL", style:CreateColor(rgb, c[4] * b.g * mul), style:CreateColor(rgb, c[4] * a.g * mul))
  end
end

-- Draw layers: the woven window behind, its light over it, the vines under and over, their over-passes, the nodes, the
-- roots and their tips, the caps and the flowers; the crumbs and spores over all (OVERLAY). The close: the sheet, the
-- rot over it, the threads, the hauling roots and their tips, the litter, the soil over all of them, the spores over all.
local LAYERS = { piece = -6, glow = -5, vineA = -4, vineB = -3, pass = -2, halo = -1, vineTip = -1, root = 0,
  rootTip = 1, cap = 2, bloom = 3, crumb = 1, spore = 2,
  cell = -6, rot = -5, thread = -4, hold = -2, holdTip = -1, litter = 0, soil = 2, fall = 1 }

-- newRun makes a run of a phase over a panel's body, nothing taken or drawn yet.
newRun = function(S, phase, panel)
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    bottom = top - height, right = left + width, margin = (S[phase].Margin or 0) * scale,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, elapsed = 0,
    roots = {}, vines = {}, crossings = {}, passes = {}, cells = {}, pieces = {}, blooms = {}, caps = {}, motes = {},
    spores = {}, crumbs = {}, groups = {}, threads = {}, litter = {}, taken = {}, own = {},
    -- The panel's strength as it begins: a panel closed part shown is drawn away at that strength.
    strength = phase == "Close" and panel.frame and panel.frame:GetAlpha() or 1,
  }, { __index = runProto })
  run.clear = run.part
  -- The room every part moves in: the body grown by Margin, on the screen (UIParent's rect, in the units BodyRect
  -- gives: a full panel's body is the screen's height against its edge, BetterBags next/panel.lua BodyRect), worked out
  -- unmirrored (a panel on the left sees the screen mirrored about its body's middle).
  local sw, sh = UIParent:GetWidth(), UIParent:GetHeight()
  local sl, sr = 0, sw
  if run.mirrored then
    sl, sr = 2 * run.axis - sw, 2 * run.axis
  end
  run.xl = math.min(left, math.max(left - run.margin, sl))
  run.xr = math.max(left + width, math.min(left + width + run.margin, sr))
  -- (where the screen, not Margin, ends the room: a full panel docked at the screen's edge)
  run.screenL, run.screenR = left - run.margin < sl, left + width + run.margin > sr
  run.yb = math.min(top - height, math.max(top - height - run.margin, 0))
  run.yt = math.max(top, math.min(top + run.margin, sh))
  run.most = tangle.TRAVEL_SPEED * scale
  run.room = math.max(0, math.min(run.xr - run.xl, run.yt - run.yb))
  -- Where the panel's own fill starts, the origin of its art's tiling (BetterBags next/panel.lua FillRect).
  if type(panel.FillRect) == "function" then
    local fl, ft = panel:FillRect()
    if type(fl) == "number" and type(ft) == "number" then
      run.fillLeft, run.fillTop = fl, ft
    end
  end
  return run
end

function tangle:Begin(panel, phase)
  local run = newRun(self:Spec(), phase, panel)
  local ok, err = pcall(phase == "Open" and run.beginOpen or run.beginClose, run)
  if not ok then
    run:Release()
    error(err, 0)
  end
  return run
end

-- art returns a point's place on art tiling the body: tile units to a repeat (else the body's share) from where the
-- panel's own fill starts on the screen, its top left (BetterBags next/panel.lua panelProto:FillRect: it reaches
-- OVERREACH past a docked body's screen-edge side, and the client tiles the fill's art from its own corner), else the
-- body's, measured on the screen so a mirrored panel's art is the right way round and hands over to the fill
-- seamlessly on both sides, as Tempest's. A body of nothing takes a share of 0.
function runProto:art(x, y, tile)
  local fl, ft = self.fillLeft or self.bodyLeft, self.fillTop or self.bodyTop
  local fromLeft = (self.mirrored and 2 * self.axis - x or x) - fl
  local across, down = tile or self.w, tile or self.h
  return across > 0 and fromLeft / across or 0, down > 0 and (ft - y) / down or 0
end

-- fit holds points (x, y) whole inside the body grown by Margin, in place: drawn smaller about their middle where they
-- are larger than it, then moved in (a backstop; continuous in the points, so it never jumps).
function runProto:fit(pts)
  local l, r, b, tp = math.huge, -math.huge, math.huge, -math.huge
  for _, p in ipairs(pts) do
    l, r, b, tp = math.min(l, p.x), math.max(r, p.x), math.min(b, p.y), math.max(tp, p.y)
  end
  local k = 1
  if r - l > self.xr - self.xl then k = math.min(k, (self.xr - self.xl) / (r - l)) end
  if tp - b > self.yt - self.yb then k = math.min(k, (self.yt - self.yb) / (tp - b)) end
  local mx, my = (l + r) / 2, (b + tp) / 2
  l, r, b, tp = mx + (l - mx) * k, mx + (r - mx) * k, my + (b - my) * k, my + (tp - my) * k
  local ox = (l < self.xl and self.xl - l or 0) + (r > self.xr and self.xr - r or 0)
  local oy = (b < self.yb and self.yb - b or 0) + (tp > self.yt and self.yt - tp or 0)
  for _, p in ipairs(pts) do
    p.x, p.y = mx + (p.x - mx) * k + ox, my + (p.y - my) * k + oy
  end
  return pts
end

-- hold keeps a part at x, y, ex and ey its half extents, inside the body grown by Margin (by its size: never faded
-- against a side, Chisel's lesson).
function runProto:hold(x, y, ex, ey)
  return clamp(x, self.xl + ex, math.max(self.xl + ex, self.xr - ex)),
    clamp(y, self.yb + ey, math.max(self.yb + ey, self.yt - ey))
end

-- ===== Motes (the open's spores and crumbs, the close's spores) =====

-- drift returns how far along its way a mote is x of its life through: it slows to a stop (x - x^2 / 2, at most a half).
local function drift(x)
  x = clamp(x, 0, 1)
  return x - x * x / 2
end

-- driftExit returns how long a mote from x, y at vx, vy living life stays reach inside the body grown by Margin
-- (math.huge for ever).
function runProto:driftExit(x, y, vx, vy, life, reach)
  local best = math.huge
  local function axis(p, v, lo, hi)
    if math.abs(v) < 1e-9 then return end
    local room = v > 0 and hi - p or p - lo
    local frac = math.max(0, room) / (math.abs(v) * life)
    if frac < 0.5 then
      best = math.min(best, life * (1 - math.sqrt(1 - 2 * frac)))
    end
  end
  axis(x, vx, self.xl + reach, self.xr - reach)
  axis(y, vy, self.yb + reach, self.yt - reach)
  return best
end

-- throw returns how a thing from x0, y0 setting off at vx, vy and living life goes: held in by reach, slowed until its
-- way stays inside for at least 2 FADE_TIME (or its life), else still; and when it stops. Nothing is thrown near
-- TRAVEL_SPEED: spores rise at most 1.3 Rise and crumbs 1.2 CRUMB_KICK a second, both scaled as it is.
function runProto:throw(x0, y0, vx, vy, life, reach, born)
  local FT = tangle.FADE_TIME
  x0, y0 = self:hold(x0, y0, reach, reach)
  local least = math.min(life, 2 * FT)
  local te = life > 0 and self:driftExit(x0, y0, vx, vy, life, reach) or math.huge
  local tries = 0
  while te < least and tries < 12 do
    vx, vy = vx * 0.6, vy * 0.6
    te = self:driftExit(x0, y0, vx, vy, life, reach)
    tries = tries + 1
  end
  if te < least then
    vx, vy, te = 0, 0, life
  end
  return x0, y0, vx, vy, born + math.min(life, te)
end

-- makeMote makes a mote (its colour cycled by i, its art art or M's) born at born from x0, y0, setting off at vx, vy;
-- with wobble, it wobbles across and twinkles.
function runProto:makeMote(M, i, born, x0, y0, vx, vy, blend, layer, art, drawLayer, wobble)
  local names = M.Colors or { M.Color or "White" }
  local t = self:take(layer, drawLayer)
  local m = { texture = t, color = self:paint(t, M, blend, names[(i - 1) % #names + 1], art), born = born,
    life = lifeOf(M.Life), turn = 2 * math.pi * tangle.Random(), spin = (tangle.Random() - 0.5) * 4,
    phase = 2 * math.pi * tangle.Random() }
  m.half = math.min(between(M.Size) * self.s / 2, self.room / (2 * math.sqrt(2)))
  m.wobble = wobble and math.min(wobble, self.room / 4) or 0
  local reach = m.half * math.sqrt(2)
  m.x0, m.y0, m.vx, m.vy, m.stop = self:throw(x0, y0, vx, vy, m.life, reach, born)
  table.insert(self.motes, m)
  self.clear = math.max(self.clear, m.stop)
  return m
end

-- moteAt returns a mote's middle at t (unmirrored), its half size and its strength (of its own): faded in and out by
-- time, twinkling (the gentler of the two).
function runProto:moteAt(m, t)
  local FT = tangle.FADE_TIME
  local tau = clamp(t, m.born, m.stop) - m.born
  local k = m.life > 0 and drift(tau / m.life) * m.life or 0
  local a = 0
  if t >= m.born and t < m.stop then
    a = math.min(ramp(m.born, m.born + FT, t), 1 - ramp(m.stop - FT, m.stop, t))
    if m.wobble > 0 then
      a = math.min(a, 1 - tangle.TWINKLE * (0.5 - 0.5 * math.sin(2 * math.pi * tangle.TWINKLE_RATE * tau + m.phase)))
    end
  end
  local x = m.x0 + m.vx * k
  if m.wobble > 0 then
    local w = 2 * math.pi * tangle.SPORE_SWAY
    x = x + m.wobble * (math.sin(w * tau + m.phase) - math.sin(m.phase))
  end
  local f = clamp((t - m.born) / math.max(m.stop - m.born, EPS), 0, 1)
  return x, m.y0 + m.vy * k, m.half * (0.75 + 0.25 * math.sin(math.pi * f)), a
end

function runProto:drawMotes(t, strength)
  for _, m in ipairs(self.motes) do
    local x, y, half, a = self:moteAt(m, t)
    if a <= 0 or half <= 0 then
      m.texture:Hide()
    else
      local reach = half * math.sqrt(2)
      x, y = self:hold(x, y, reach, reach)
      self:turned(m.texture, x, y, half, half, m.turn + m.spin * (t - m.born))
      tint(m.texture, m.color, a * strength)
    end
  end
end

-- ===== Drawing =====

-- windings returns the signed doubled areas of the two triangles the client draws of a quad (UL LL UR, LR UR LL).
local function windings(a, b, c, d)
  return (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x), (c.x - d.x) * (b.y - d.y) - (c.y - d.y) * (b.x - d.x)
end

-- quad draws a texture with its corners UL a, LL b, UR c, LR d (mirrored). A quad with a corner across the diagonal the
-- client splits it along is named round by one, split along its other diagonal (Chisel's review); then it is turned
-- over when both triangles come out the wrong way round, keeping the diagonal it is split along (b to c): a and d stay,
-- b and c trade places (Hunt's fix: a concave quad, a knitting chevron, keeps its split through its inner corner). A
-- corner's g (its strength, for shade) goes with it.
function runProto:quad(t, a, b, c, d)
  if self.mirrored then
    local m = 2 * self.axis
    a = { x = m - a.x, y = a.y, u = a.u, v = a.v, g = a.g }
    b = { x = m - b.x, y = b.y, u = b.u, v = b.v, g = b.g }
    c = { x = m - c.x, y = c.y, u = c.u, v = c.v, g = c.g }
    d = { x = m - d.x, y = d.y, u = d.u, v = d.v, g = d.g }
  end
  local first, second = windings(a, b, c, d)
  if first * second < 0 then
    a, b, c, d = b, d, a, c
    first, second = windings(a, b, c, d)
  end
  -- (a quad of no area at all is turned as one with area would be here, so its slots, and a gradient read by them,
  -- never flip as it opens)
  if first + second < 0 or (self.mirrored and math.abs(first) + math.abs(second) <= 1e-9) then
    b, c = c, b
  end
  t:SetVertexOffset(UL, a.x, a.y - 1)
  t:SetVertexOffset(LL, b.x, b.y)
  t:SetVertexOffset(UR, c.x - 1, c.y - 1)
  t:SetVertexOffset(LR, d.x - 1, d.y)
  t:SetTexCoord(a.u, a.v, b.u, b.v, c.u, c.v, d.u, d.v)
  t:Show()
  -- Where each corner landed, by the client's slots (UL, LL, UR, LR), as drawn on the screen (mirrored).
  return a, b, c, d
end

-- turned draws a rectangle hx by hy (half extents) about x, y, turned by ang, its art from u0 to u1 across.
function runProto:turned(t, x, y, hx, hy, ang, u0, u1, v0, v1)
  u0, u1, v0, v1 = u0 or 0, u1 or 1, v0 or 0, v1 or 1
  local c, s = math.cos(ang), math.sin(ang)
  local function at(dx, dy, u, v)
    return { x = x + dx * c - dy * s, y = y + dx * s + dy * c, u = u, v = v }
  end
  self:quad(t, at(-hx, hy, u0, v0), at(-hx, -hy, u0, v1), at(hx, hy, u1, v0), at(hx, -hy, u1, v1))
end

-- canvas returns the corners of a square drawing S across whose canvas point (bu, bv) is at ox, oy, its canvas's
-- across (u) along tx, ty (a unit) and its up (less v) along the left of it, its art from u0 to u1.
local function canvas(ox, oy, tx, ty, S, bu, bv, u0, u1)
  local q = {}
  for n, p in ipairs({ { 0, 0 }, { 0, 1 }, { 1, 0 }, { 1, 1 } }) do
    local along, up = (p[1] - bu) * S, (bv - p[2]) * S
    q[n] = { x = ox + along * tx - up * ty, y = oy + along * ty + up * tx, u = lerp(u0 or 0, u1 or 1, p[1]), v = p[2] }
  end
  return q
end

-- strip draws a band from x0, y0 to x1, y1 (unmirrored), w0 and w1 wide at its ends across n0 and n1 (units, the left
-- of the way), its art from u0 to u1 along and from 0 (left) to 1 across, its ends' strengths g0 and g1 (for shade).
function runProto:strip(t, x0, y0, x1, y1, w0, w1, u0, u1, n0x, n0y, n1x, n1y, g0, g1)
  local h0, h1 = w0 / 2, w1 / 2
  -- Each corner held inside the room (a backstop where the room is no wider than the body: continuous, and the same
  -- for every strip sharing the corner).
  local function at(x, y, u, v, g)
    x, y = self:hold(x, y, 0, 0)
    return { x = x, y = y, u = u, v = v, g = g }
  end
  return self:quad(t, at(x0 + n0x * h0, y0 + n0y * h0, u0, 0, g0), at(x0 - n0x * h0, y0 - n0y * h0, u0, 1, g0),
    at(x1 + n1x * h1, y1 + n1y * h1, u1, 0, g1), at(x1 - n1x * h1, y1 - n1y * h1, u1, 1, g1))
end

-- lattice returns vertices about size apart over the body (at most most cells, larger when needed; one for a body of
-- nothing) and its cells, carrying the art where it lies (tile units, else the body's share): verts[j][i] from the top
-- left, cells { i, j } from 1.
function runProto:lattice(size, most, tile)
  local cols, rows = 1, 1
  if self.w > 0 and self.h > 0 then
    cols, rows = math.max(1, math.floor(self.w / size + 0.5)), math.max(1, math.floor(self.h / size + 0.5))
    if cols * rows > most then
      size = math.sqrt(self.w * self.h / most)
      -- A body so small its area is nothing would grow a size of nothing forever: start from the whole body.
      if size ~= size or size <= 0 then
        size = math.max(self.w, self.h)
      end
      repeat
        cols, rows = math.max(1, math.floor(self.w / size)), math.max(1, math.floor(self.h / size))
        size = size * 1.02
      until cols * rows <= most
    end
  end
  local cw, ch = self.w / cols, self.h / rows
  local verts = {}
  for j = 0, rows do
    verts[j] = {}
    for i = 0, cols do
      local x, y = self.bodyLeft + i * cw, self.bodyTop - j * ch
      local u, v = self:art(x, y, tile)
      verts[j][i] = { x = x, y = y, u = u, v = v }
    end
  end
  local cells = {}
  for j = 1, rows do
    for i = 1, cols do
      local c = { i = i, j = j }
      c.v = { verts[j - 1][i - 1], verts[j][i - 1], verts[j - 1][i], verts[j][i] }
      c.mx, c.my = self.bodyLeft + (i - 0.5) * cw, self.bodyTop - (j - 0.5) * ch
      c.cw, c.ch = cw, ch
      table.insert(cells, c)
    end
  end
  return verts, cells, cols, rows, cw, ch
end

function runProto:awayAt(t)
  return 1 - ramp(self.away[1], self.away[2], t)
end

-- ===== The open: the roots =====

-- planRoots lays the two roots' paths out: from a bottom corner of the body up its side (inset by half the root's width
-- where the room would not hold it), round an arch of ROOT_ARCH of the body's least side, along its top to its middle;
-- ROOT_SEGS fixed knots on it (two round the arch); its growth within ROOT_SHARE of TRAVEL_SPEED with the tip's corners
-- round the arch counted.
function runProto:planRoots()
  local R = self.timing.Roots
  local s = self.s
  local W0 = math.max(0, math.min(R.Width * s, (self.xr - self.xl) / 2, (self.yt - self.yb) / 2))
  -- (inset by its half width and its sway where the room would not hold it)
  local hw = W0 / 2 + (R.Sway or 0) * W0
  local yTop = math.max(self.bottom, math.min(self.bodyTop, self.yt - hw))
  local Wd = W0
  for i = 1, 2 do
    local sg = i == 1 and 1 or -1
    local xs = i == 1 and math.min(self.cx, math.max(self.bodyLeft, self.xl + hw))
      or math.max(self.cx, math.min(self.right, self.xr - hw))
    local vh, hx = math.max(0, yTop - self.bottom), math.abs(self.cx - xs)
    -- (never tighter than the root is wide, or its inner corners would cross round the arch)
    local r = math.max(0, math.min(math.max(tangle.ROOT_ARCH * math.min(self.w, self.h), 1.05 * hw), vh, hx))
    if r > EPS then Wd = math.min(Wd, 2 * r / 1.05) end
    local P = { i = i, sg = sg, xs = xs, yTop = yTop, r = r, l1 = vh - r, l2 = math.pi * r / 2, l3 = hx - r, Wd = Wd,
      rep = math.max(tangle.ROOT_ASPECT * Wd, EPS), base = { x = xs, y = self.bottom } }
    P.L = P.l1 + P.l2 + P.l3
    -- The knots: the side, two round the arch, the top, each part its share of the rest.
    local n = tangle.ROOT_SEGS
    local arcN = r > EPS and 2 or 0
    local rest = n - arcN
    local side = P.l1 + P.l3 > EPS and math.floor(rest * P.l1 / (P.l1 + P.l3) + 0.5) or rest
    side = clamp(side, P.l1 > EPS and 1 or 0, P.l3 > EPS and rest - 1 or rest)
    local topN = rest - side
    local knots = { 0 }
    for k = 1, side do table.insert(knots, P.l1 * k / side) end
    for k = 1, arcN do table.insert(knots, P.l1 + P.l2 * k / arcN) end
    for k = 1, topN do table.insert(knots, P.l1 + P.l2 + P.l3 * k / topN) end
    while #knots < n + 1 do table.insert(knots, P.L) end
    P.knots = knots
    -- Its growth: the tip's farthest corner (ROOT_TIP of the width there, 1.118 of it from the head) turns with the
    -- way round the arch, so a corner goes (1 + reach / r) of the head's speed there; the sway adds its own.
    local wArc = Wd * (1 - (1 - tangle.ROOT_TAPER) * (P.L > EPS and P.l1 / P.L or 0))
    local reach = math.max(1.118 * tangle.ROOT_TIP * wArc, 0.5 * wArc)
    local turn = r > EPS and 1 + reach / r or 1
    local swayV = (R.Sway or 0) * Wd * 2 * math.pi * tangle.SWAY_RATE
    local v = math.max(0, tangle.ROOT_SHARE * self.most - swayV) / turn
    P.G = plan(P.L, span(R.Time), v, tangle.ROOT_EASE)
    P.t0, P.t1 = R.Time[1], R.Time[2]
    self.roots[i] = P
    P.L0 = P.G.L0
  end
  self.sway = { A = (R.Sway or 0) * Wd, wave = math.max(tangle.SWAY_WAVE * Wd, EPS),
    settle = { R.Time[2], math.max(R.Time[2], math.min(self.reveal[1], R.Time[2] + tangle.ROOT_SETTLE)) } }
end

-- rootPath returns a root's path at p (unmirrored, unswayed), its tangent and its outer normal (away from the body).
function runProto:rootPath(i, p)
  local P = self.roots[i]
  local sg = P.sg
  p = clamp(p, 0, P.L)
  if P.l1 > EPS and p <= P.l1 then
    return P.xs, self.bottom + p, 0, 1, -sg, 0
  elseif P.r > EPS and p <= P.l1 + P.l2 then
    local th = (p - P.l1) / P.r
    local ox, oy = P.xs + sg * P.r, P.yTop - P.r
    local cs, sn = math.cos(th), math.sin(th)
    return ox - sg * P.r * cs, oy + P.r * sn, sg * sn, cs, -sg * cs, sn
  end
  return P.xs + sg * (P.r + p - P.l1 - P.l2), P.yTop, sg, 0, 0, 1
end

-- rootPoint returns a root's point at p at t (unmirrored): its path, swayed across (rooted at the ground, settling).
function runProto:rootPoint(i, p, t)
  local x, y, _, _, nx, ny = self:rootPath(i, p)
  local W = self.sway
  if W.A > 0 then
    local env = 1 - smoothstep(W.settle[1], W.settle[2], t)
    if env > 0 then
      local off = W.A * env * smoothstep(0, W.wave / 2, p) * math.sin(2 * math.pi * (p / W.wave - tangle.SWAY_RATE * t))
      x, y = x + nx * off, y + ny * off
    end
  end
  return x, y
end

function runProto:rootTangent(i, p)
  local _, _, tx, ty = self:rootPath(i, p)
  return tx, ty
end

-- rootWidth returns a root's width at p: Width at the ground, tapering to ROOT_TAPER of it at its end.
function runProto:rootWidth(i, p)
  local P = self.roots[i]
  return P.Wd * (1 - (1 - tangle.ROOT_TAPER) * (P.L > EPS and clamp(p / P.L, 0, 1) or 0))
end

-- rootLength returns how long a root has grown at t and its strength (of its own).
function runProto:rootLength(i, t)
  local P = self.roots[i]
  local a = t >= P.t0 and math.min(ramp(P.t0, P.t0 + tangle.FADE_TIME, t), self:awayAt(t)) or 0
  return grownAt(P.G, P.t0, t), a
end

-- rootWhen returns when a root reaches p.
function runProto:rootWhen(i, p)
  local P = self.roots[i]
  return grownWhen(P.G, P.t0, p)
end

-- ===== The open: the trellis =====

-- planTrellis cuts the body into the trellis: m by n diamonds, the most a Count of vines makes (2 (m + n - 1) of them),
-- as near TRELLIS_ASPECT (tall over wide) as the body allows; one by one for a body of nothing.
function runProto:planTrellis(vines)
  local best, bm, bn = math.huge, 1, 1
  if self.w > EPS and self.h > EPS then
    local most = 0
    for m = 1, vines do
      for n = 1, vines do
        if 2 * (m + n - 1) <= vines then most = math.max(most, m + n) end
      end
    end
    for m = 1, vines do
      local n = most - m
      if n >= 1 and 2 * (m + n - 1) <= vines then
        local score = math.abs(math.log((self.h / (2 * n)) / (self.w / (2 * m))) - math.log(tangle.TRELLIS_ASPECT))
        if score < best - 1e-12 then best, bm, bn = score, m, n end
      end
    end
  end
  self.m, self.n = bm, bn
  self.da, self.db = self.w / (2 * bm), self.h / (2 * bn)
end

-- node returns the trellis's point i across, j up (unmirrored).
function runProto:node(i, j)
  return { x = self.bodyLeft + i * self.da, y = self.bottom + j * self.db, i = i, j = j }
end

-- reachOf returns which root reaches a point of the trellis's edge, and how far along it: none on the body's bottom.
function runProto:reachOf(i, j)
  local m2, n2 = 2 * self.m, 2 * self.n
  local root, x, y
  if i == 0 and j < n2 then
    root = 1
  elseif i == m2 and j < n2 then
    root = 2
  elseif j == n2 then
    root = (self.bodyLeft + i * self.da <= self.cx + EPS) and 1 or 2
  else
    return nil
  end
  x, y = self.bodyLeft + i * self.da, self.bottom + j * self.db
  local P = self.roots[root]
  -- Along its path: up the side, round the arch, along the top.
  local p
  if j < n2 then
    local up = y - self.bottom
    if up <= P.l1 then
      p = up
    else
      p = P.l1 + P.l2 * clamp((up - P.l1) / math.max(P.r, EPS), 0, 1)
    end
  else
    local across = math.abs(x - P.xs)
    if across >= P.r then
      p = P.l1 + P.l2 + math.min(across - P.r, P.l3)
    else
      p = P.l1 + P.l2 * clamp(across / math.max(P.r, EPS), 0, 1)
    end
  end
  return root, clamp(p, 0, P.L)
end

function runProto:planVines()
  local V = self.timing.Vines
  local s = self.s
  self:planTrellis(V.Count)
  local m2, n2 = 2 * self.m, 2 * self.n
  local Wv = math.max(0, math.min(V.Width * s, self.room / 4))
  self.vineWidth = Wv
  local lines = {}
  -- A: up and right (i - j = c), B: up and left (i + j = c).
  for c = -(n2 - 2), m2 - 2, 2 do
    local lo = c >= 0 and { c, 0 } or { 0, -c }
    local hi = c + n2 <= m2 and { c + n2, n2 } or { m2, m2 - c }
    table.insert(lines, { family = "A", c = c, ends = { lo, hi } })
  end
  for c = 2, m2 + n2 - 2, 2 do
    local lo = c <= m2 and { c, 0 } or { m2, c - m2 }
    local hi = c >= n2 and { c - n2, n2 } or { 0, c }
    table.insert(lines, { family = "B", c = c, ends = { lo, hi } })
  end
  self.vineOf = { A = {}, B = {} }
  local tipBase = self.timing.Roots.TipBase or { 0, 0.5 }
  for _, ln in ipairs(lines) do
    -- From the end a root reaches first.
    local best, from
    for e = 1, 2 do
      local root, p = self:reachOf(ln.ends[e][1], ln.ends[e][2])
      if root then
        local when = self:rootWhen(root, p)
        if best == nil or when < best.when - 1e-12 then
          best, from = { root = root, p = p, when = when }, e
        end
      end
    end
    local a, b = ln.ends[from], ln.ends[3 - from]
    local p0, p1 = self:node(a[1], a[2]), self:node(b[1], b[2])
    local L = hyp(p1.x - p0.x, p1.y - p0.y)
    local dx, dy
    if L > EPS then
      dx, dy = (p1.x - p0.x) / L, (p1.y - p0.y) / L
    else
      dx, dy = 1 / math.sqrt(2), (ln.family == "A" and 1 or -1) / math.sqrt(2)
    end
    local v = { family = ln.family, c = ln.c, x0 = p0.x, y0 = p0.y, x1 = p1.x, y1 = p1.y, dx = dx, dy = dy, L = L,
      i0 = a[1], j0 = a[2], root = best.root, reach = best.p, rep = math.max(tangle.VINE_ASPECT * Wv, EPS),
      tipBase = tipBase }
    v.start = math.max(V.Time[1], best.when + tangle.VINE_LAG)
    v.stop = V.Time[2]
    v.G = plan(L, v.stop - v.start, tangle.VINE_SHARE * self.most, 1)
    v.L0 = v.G.L0
    table.insert(self.vines, v)
    self.vineOf[ln.family][ln.c] = v
  end
  -- The crossings: inside the body, i + j even; over and under in turn along every vine.
  for i = 1, m2 - 1 do
    for j = 1, n2 - 1 do
      if (i + j) % 2 == 0 then
        local A, B = self.vineOf.A[i - j], self.vineOf.B[i + j]
        local P = self:node(i, j)
        local c = { x = P.x, y = P.y, i = i, j = j, A = A, B = B, dA = hyp(P.x - A.x0, P.y - A.y0),
          dB = hyp(P.x - B.x0, P.y - B.y0), over = i % 2 == 0 and "A" or "B" }
        c.time = math.max(self:passAt(A, c.dA), self:passAt(B, c.dB))
        table.insert(self.crossings, c)
      end
    end
  end
end

-- vineLength returns how far a vine has grown at t and its strength (of its own).
function runProto:vineLength(v, t)
  local a = t >= v.start and math.min(ramp(v.start, v.start + tangle.FADE_TIME, t), self:awayAt(t)) or 0
  return grownAt(v.G, v.start, t), a
end

-- passAt returns when a vine's tip passes d along it.
function runProto:passAt(v, d)
  return grownWhen(v.G, v.start, d)
end

-- haloAt returns a crossing's node's half size and strength (of its own): flaring over FADE_TIME once both vines have
-- passed, dimming to HALO_REST, fading over Away.
function runProto:haloAt(c, t)
  if t < c.time then
    return 0, 0
  end
  local FT = tangle.FADE_TIME
  local full = tangle.HALO * self.vineWidth / 2
  local grow = smoothstep(c.time, c.time + tangle.HALO_GROW, t)
  local a = math.min(ramp(c.time, c.time + FT, t),
    1 - (1 - tangle.HALO_REST) * ramp(c.time + FT, c.time + FT + tangle.HALO_DIM, t), self:awayAt(t))
  return full * grow, a
end

-- ===== The open: the weave =====

-- planWeave cuts the window into the trellis's diamonds and the half diamonds at the body's edges, each into a piece
-- for every vine edge of it, the triangle from that edge to the cell's middle (a diamond's centre; a half diamond's
-- middle on the body's edge). A cell knits once every vine bounding it has passed it: each piece grows in from its
-- edge as a band whose inner corners move toward the middle, so the art fills from the vines inward and a smaller and
-- smaller hole of the cell's own shape closes in its middle.
function runProto:planWeave()
  local We = self.timing.Weave
  local m2, n2 = 2 * self.m, 2 * self.n
  local tile = We.Tile and We.Tile * self.s
  local knit = math.max(tangle.PANEL_FADE, We.Knit or 0.28)
  local function vertex(P)
    P.u, P.v = self:art(P.x, P.y, tile)
    return P
  end
  local function node(i, j)
    return vertex(self:node(i, j))
  end
  for i = 0, m2 do
    for j = 0, n2 do
      if (i + j) % 2 == 1 then
        local cell = { i = i, j = j, edges = {}, pieces = {} }
        local center = node(i, j)
        local function piece(i1, j1, i2, j2)
          local e1, e2 = node(i1, j1), node(i2, j2)
          local p = { e1 = e1, e2 = e2, center = center, cell = cell }
          p.mid = vertex({ x = (e1.x + e2.x) / 2, y = (e1.y + e2.y) / 2 })
          -- The vine along the edge, and the farther of its two ends along it.
          local v = (i2 - i1) * (j2 - j1) > 0 and self.vineOf.A[i1 - j1] or self.vineOf.B[i1 + j1]
          local d1 = hyp(e1.x - v.x0, e1.y - v.y0)
          local d2 = hyp(e2.x - v.x0, e2.y - v.y0)
          table.insert(cell.edges, { vine = v, far = math.max(d1, d2) })
          table.insert(cell.pieces, p)
        end
        -- Its vine edges, each from its corner on the left or below.
        local L, R, T, B = i > 0, i < m2, j < n2, j > 0
        if L and T then piece(i - 1, j, i, j + 1) end
        if T and R then piece(i, j + 1, i + 1, j) end
        if R and B then piece(i + 1, j, i, j - 1) end
        if B and L then piece(i, j - 1, i - 1, j) end
        local start = We.Time[1]
        for _, e in ipairs(cell.edges) do
          start = math.max(start, self:passAt(e.vine, e.far))
        end
        cell.start = start
        cell.stop = math.max(start + tangle.PANEL_FADE, math.min(start + knit, We.Time[2]))
        -- Its inner corners within VINE_SHARE of TRAVEL_SPEED (smoothstep's fastest 1.5 of the way over the knit):
        -- from partway in where the whole way would pass it, fading in there.
        local far = 0
        for _, p in ipairs(cell.pieces) do
          far = math.max(far, hyp(p.center.x - p.e1.x, p.center.y - p.e1.y), hyp(p.center.x - p.e2.x, p.center.y - p.e2.y))
        end
        cell.from = far > EPS and clamp(1 - tangle.VINE_SHARE * self.most * (cell.stop - start) / (1.5 * far), 0, 1)
          or 0
        table.insert(self.cells, cell)
        for _, p in ipairs(cell.pieces) do table.insert(self.pieces, p) end
      end
    end
  end
end

-- pieceAt returns a piece's corners at t (unmirrored: its edge's two ends, then its inner corners, each prog of the
-- way from its end toward the cell's middle), its strength (of its own), how far it has knit in and how strong its
-- inner corners are (soft as it grows, KNIT_SOFT at first, whole once knit).
function runProto:pieceAt(p, t)
  local cell = p.cell
  local prog = lerp(cell.from, 1, smoothstep(cell.start, cell.stop, t))
  local a = t >= cell.start and math.min(ramp(cell.start, cell.start + tangle.FADE_TIME, t), self:awayAt(t)) or 0
  local function inward(e)
    return { x = lerp(e.x, p.center.x, prog), y = lerp(e.y, p.center.y, prog), u = lerp(e.u, p.center.u, prog),
      v = lerp(e.v, p.center.v, prog) }
  end
  local soft = lerp(tangle.KNIT_SOFT, 1, prog)
  return { p.e1, p.e2, inward(p.e1), inward(p.e2) }, a, prog, soft
end

-- ===== The open: flowers, caps, spores, light =====

function runProto:planBlooms()
  local B = self.timing.Blooms
  local n = math.min(B.Count, #self.crossings)
  local used = {}
  for k = 1, n do
    local idx = math.floor(((k * 0.6180339887 + 0.37) % 1) * #self.crossings) + 1
    while used[idx] do idx = idx % #self.crossings + 1 end
    used[idx] = true
    local c = self.crossings[idx]
    local b = { crossing = c, open = c.time + tangle.BLOOM_DELAY, frames = B.Frames or 4, stem = B.Stem or { 0.5, 0.9 } }
    b.S = math.min(B.Size * self.s, self.room)
    b.full = b.open + (b.frames - 1) / B.FrameRate
    b.texture = self:take(LAYERS.bloom)
    b.color = self:paint(b.texture, B, "BLEND")
    c.bloom = b
    table.insert(self.blooms, b)
  end
end

-- bloomAt returns a flower's stem (unmirrored), its half size, its frame and its strength (of its own).
function runProto:bloomAt(b, t)
  local B = self.timing.Blooms
  local frame = t < b.open and 1 or math.min(b.frames, math.floor((t - b.open) * B.FrameRate) + 1)
  local pulse = 1 + tangle.BLOOM_PULSE * math.sin(math.pi * ramp(b.full, b.full + tangle.BLOOM_PULSE_TIME, t))
  local a = t >= b.open and math.min(ramp(b.open, b.open + tangle.FADE_TIME, t), self:awayAt(t)) or 0
  return b.crossing.x, b.crossing.y, b.S * pulse / 2, frame, a
end

function runProto:planCaps()
  local Cp = self.timing.Caps
  for k = 1, Cp.Count do
    local root = (k - 1) % 2 + 1
    local P = self.roots[root]
    local frac = 0.12 + 0.76 * ((math.floor((k - 1) / 2) * 0.6180339887 + (root == 1 and 0.21 or 0.53)) % 1)
    local c = { root = root, p = frac * P.L, base = Cp.Base or { 0.5, 0.95 } }
    c.born = self:rootWhen(root, c.p) + tangle.CAP_DELAY
    c.S = math.min(Cp.Size * self.s, self.room / 2)
    c.texture = self:take(LAYERS.cap)
    c.color = self:paint(c.texture, Cp, "BLEND")
    table.insert(self.caps, c)
  end
end

-- capAt returns a cap's base (unmirrored, on its root's outer bark), its half size, its strength (of its own) and its
-- up (a unit: out from the root and up).
function runProto:capAt(c, t)
  local x, y = self:rootPoint(c.root, c.p, t)
  local _, _, _, _, nx, ny = self:rootPath(c.root, c.p)
  local sit = tangle.CAP_SIT * self:rootWidth(c.root, c.p)
  local ux, uy = nx, ny + 1
  local l = hyp(ux, uy)
  ux, uy = ux / l, uy / l
  local pop = t >= c.born and settle((t - c.born) / tangle.CAP_POP, tangle.CAP_OVER) or 0
  local a = t >= c.born and math.min(ramp(c.born, c.born + tangle.FADE_TIME, t), self:awayAt(t)) or 0
  return x + nx * sit, y + ny * sit, c.S * pop / 2, a, ux, uy
end

function runProto:planMotes()
  local O, FT = self.timing, tangle.FADE_TIME
  local R, Sp = O.Roots, O.Spores
  local s = self.s
  if R.Crumb ~= nil and (R.Crumbs or 0) > 0 then
    local M = { Texture = R.Crumb, Color = R.CrumbColor or R.Color, Alpha = R.Alpha, Size = tangle.CRUMB_SIZE,
      Life = tangle.CRUMB_LIFE }
    for k = 1, R.Crumbs do
      local root = (k - 1) % 2 + 1
      local P = self.roots[root]
      local kick = tangle.CRUMB_KICK * s
      local m = self:makeMote(M, k, R.Time[1] + 0.01 * k, P.xs, self.bottom, -P.sg * kick * (0.2 + 0.8 * tangle.Random()),
        kick * (0.6 + 0.6 * tangle.Random()), "BLEND", LAYERS.crumb, nil, "OVERLAY")
      table.insert(self.crumbs, m)
    end
  end
  if Sp ~= nil then
    local rise = (Sp.Rise or 70) * s
    for k = 1, Sp.Count do
      local x, y, born, source
      local frac = (k * 0.6180339887) % 1
      if #self.blooms > 0 and k % 3 ~= 1 then
        local b = self.blooms[(k - 1) % #self.blooms + 1]
        local bx, by, half = self:bloomAt(b, b.full)
        x, y = bx, by + (b.stem[2] - 0.5) * 2 * half
        born, source = b.full + tangle.BLOOM_SPORE + 0.2 * frac, "bloom"
      else
        local P = self.roots[k % 2 + 1]
        x, y = P.xs, self.bottom + 0.5 * P.Wd
        born, source = R.Time[1] + 0.02 + 0.1 * frac, "root"
      end
      local m = self:makeMote(Sp, k, born, x, y, (tangle.Random() - 0.5) * tangle.SPORE_SPREAD * s,
        rise * (0.7 + 0.6 * tangle.Random()), "ADD", LAYERS.spore, nil, "OVERLAY", tangle.SPORE_WOBBLE * s)
      m.source = source
      table.insert(self.spores, m)
    end
  end
  self.clear = math.max(self.clear, R.Time[1] + FT)
end

-- glowAt returns the light's strength (of its own): rising over the weave's second half, breathing, fading over Away.
function runProto:glowAt(t)
  local W = self.timing.Weave.Time
  local G = self.timing.Glow
  local rise = smoothstep(lerp(W[1], W[2], 0.4), W[2], t)
  local breath = 1
  if t > W[2] then
    breath = 1 - tangle.GLOW_BREATH * (0.5 - 0.5 * math.cos(2 * math.pi * (G.Pulse or 0) * (t - W[2])))
  end
  return math.min(rise, breath, self:awayAt(t))
end

function runProto:beginOpen()
  local O = self.timing
  self.reveal = { O.Reveal[1], O.Reveal[2] }
  self.away = O.Away and { O.Away[1], O.Away[2] } or { math.huge, math.huge }
  local R = O.Roots
  if R == nil then
    return
  end
  self.clear = math.max(self.clear, self.away[2])
  self:planRoots()
  for i = 1, 2 do
    local P = self.roots[i]
    P.segs = {}
    for k = 1, tangle.ROOT_SEGS do
      P.segs[k] = self:take(LAYERS.root)
      P.color = self:paint(P.segs[k], R, "BLEND", nil, nil, "REPEAT", "CLAMP")
    end
    P.tip = self:take(LAYERS.rootTip)
    P.tipColor = self:paint(P.tip, R, "BLEND", nil, R.Tip)
  end
  if O.Vines then
    self:planVines()
    local V = O.Vines
    for _, v in ipairs(self.vines) do
      v.texture = self:take(v.family == "A" and LAYERS.vineA or LAYERS.vineB)
      v.color = self:paint(v.texture, V, "BLEND", nil, nil, "REPEAT", "CLAMP")
      v.tip = self:take(LAYERS.vineTip)
      v.tipColor = self:paint(v.tip, V, "BLEND", nil, V.Tip)
    end
    for _, c in ipairs(self.crossings) do
      if c.over == "A" then
        local sin = math.abs(c.A.dx * c.B.dy - c.A.dy * c.B.dx)
        local half = self.vineWidth * (0.6 / math.max(sin, 0.2) + tangle.PATCH)
        local p = { crossing = c, vine = c.A, lo = c.dA - half, hi = c.dA + half, texture = self:take(LAYERS.pass) }
        p.color = self:paint(p.texture, V, "BLEND", nil, nil, "REPEAT", "CLAMP")
        table.insert(self.passes, p)
      end
    end
    self.patches = self.passes
    if O.Blooms then
      self:planBlooms()
    end
    if V.Halo ~= nil then
      for _, c in ipairs(self.crossings) do
        if c.bloom == nil then
          c.halo = self:take(LAYERS.halo)
          c.haloColor = self:paint(c.halo, V, "ADD", V.Glow, V.Halo)
        end
      end
    end
    if O.Weave then
      self:planWeave()
      for _, p in ipairs(self.pieces) do
        p.texture = self:take(LAYERS.piece)
        p.color = self:paint(p.texture, O.Weave, "BLEND", nil, nil, "REPEAT", "REPEAT")
      end
      if O.Glow then
        local G = O.Glow
        local grow = tangle.GLOW_SPREAD * math.min(self.w, self.h)
        local q = self:fit({ { x = self.bodyLeft - grow, y = self.bodyTop + grow }, { x = self.bodyLeft - grow,
          y = self.bottom - grow }, { x = self.right + grow, y = self.bodyTop + grow }, { x = self.right + grow,
          y = self.bottom - grow } })
        q[1].u, q[1].v, q[2].u, q[2].v, q[3].u, q[3].v, q[4].u, q[4].v = 0, 0, 0, 1, 1, 0, 1, 1
        self.glow = { q = q, texture = self:take(LAYERS.glow) }
        self.glow.color = self:paint(self.glow.texture, G, "ADD")
      end
    end
  end
  if O.Caps then
    self:planCaps()
  end
  self:planMotes()
end

-- sizes returns, for the frame tests, every part that grows: its size now and its full size.
function runProto:sizes(t)
  local out = {}
  if self.phase == "Open" then
    for i, P in ipairs(self.roots) do
      out["root" .. i] = { (self:rootLength(i, t)), math.max(P.L, EPS) }
    end
    for n, v in ipairs(self.vines) do
      out["vine" .. n] = { (self:vineLength(v, t)), math.max(v.L, EPS) }
    end
    for n, p in ipairs(self.pieces) do
      out["piece" .. n] = { select(3, self:pieceAt(p, t)), 1 }
    end
    for n, c in ipairs(self.caps) do
      out["cap" .. n] = { (select(3, self:capAt(c, t))), math.max(c.S / 2, EPS) }
    end
    for n, c in ipairs(self.crossings) do
      if c.halo then out["halo" .. n] = { (self:haloAt(c, t)), math.max(tangle.HALO * self.vineWidth / 2, EPS) } end
    end
    for n, b in ipairs(self.blooms) do
      out["bloom" .. n] = { (select(3, self:bloomAt(b, t))), math.max(b.S / 2, EPS) }
    end
    if self.glow then out.glow = { 1, 1 } end
  else
    if self.sheet then
      for n, c in ipairs(self.sheet.cells) do
        out["cell" .. n] = { select(3, self:sheetAt(c, t)), 1 }
      end
    end
    for n, g in ipairs(self.groups) do
      if g.root then out["hold" .. n] = { select(5, self:rootHold(g, t)), math.max(g.Lfull, EPS) } end
    end
    for n, th in ipairs(self.threads) do
      out["thread" .. n] = { (self:threadAt(th, t)), math.max(th.L, EPS) }
    end
    if self.soil then
      local lo, hi = self:soilAt(t)
      out.soil = { hi - lo, math.max(self.soil.H * tangle.SOIL_HIGH, EPS) }
    end
  end
  return out
end

-- drawRoot draws a root at t: its segments from knot to knot up to its head (those not reached yet drawn as nothing at
-- its head, at its strength), tapering, swayed; its tip leading.
function runProto:drawRoot(i, t)
  local P = self.roots[i]
  local len, a = self:rootLength(i, t)
  if a <= 0 or P.Wd <= EPS then
    for _, seg in ipairs(P.segs) do seg:Hide() end
    P.tip:Hide()
    return
  end
  local function corner(p)
    local x, y = self:rootPoint(i, p, t)
    local _, _, tx, ty = self:rootPath(i, p)
    return x, y, -ty, tx, self:rootWidth(i, p)
  end
  for k, seg in ipairs(P.segs) do
    local pa, pb = math.min(P.knots[k], len), math.min(P.knots[k + 1], len)
    local x0, y0, n0x, n0y, w0 = corner(pa)
    local x1, y1, n1x, n1y, w1 = corner(pb)
    self:strip(seg, x0, y0, x1, y1, w0, w1, pa / P.rep, pb / P.rep, n0x, n0y, n1x, n1y)
    tint(seg, P.color, a)
  end
  local hx, hy = self:rootPoint(i, len, t)
  local tx, ty = self:rootTangent(i, len)
  local tb = self.timing.Roots.TipBase or { 0, 0.5 }
  local ta = math.min(a, 1 - ramp(P.t1, P.t1 + 2 * tangle.FADE_TIME, t))
  if ta <= 0 then
    P.tip:Hide()
  else
    local q = self:fit(canvas(hx, hy, tx, ty, tangle.ROOT_TIP * self:rootWidth(i, len), tb[1], tb[2]))
    self:quad(P.tip, q[1], q[2], q[3], q[4])
    tint(P.tip, P.tipColor, ta)
  end
end

function runProto:drawOpen(t)
  if #self.roots == 0 then
    return
  end
  for i = 1, 2 do self:drawRoot(i, t) end
  local Wv = self.vineWidth or 0
  for _, v in ipairs(self.vines) do
    local d, a = self:vineLength(v, t)
    if a <= 0 or Wv <= EPS then
      v.texture:Hide()
      v.tip:Hide()
    else
      local nx, ny = -v.dy, v.dx
      self:strip(v.texture, v.x0, v.y0, v.x0 + v.dx * d, v.y0 + v.dy * d, Wv, Wv, 0, d / v.rep, nx, ny, nx, ny)
      tint(v.texture, v.color, a)
      local ta = math.min(a, 1 - ramp(v.stop, v.stop + 2 * tangle.FADE_TIME, t))
      if ta <= 0 then
        v.tip:Hide()
      else
        local q = self:fit(canvas(v.x0 + v.dx * d, v.y0 + v.dy * d, v.dx, v.dy, tangle.VINE_TIP * Wv, v.tipBase[1],
          v.tipBase[2]))
        self:quad(v.tip, q[1], q[2], q[3], q[4])
        tint(v.tip, v.tipColor, ta)
      end
    end
  end
  -- The over-passes: the vine under drawn over again where it lies, as far as it has grown (nothing at its tip before).
  for _, p in ipairs(self.passes) do
    local v = p.vine
    local d, a = self:vineLength(v, t)
    if a <= 0 or Wv <= EPS then
      p.texture:Hide()
    else
      local lo, hi = clamp(p.lo, 0, d), clamp(p.hi, 0, d)
      local nx, ny = -v.dy, v.dx
      self:strip(p.texture, v.x0 + v.dx * lo, v.y0 + v.dy * lo, v.x0 + v.dx * hi, v.y0 + v.dy * hi, Wv, Wv,
        lo / v.rep, hi / v.rep, nx, ny, nx, ny)
      tint(p.texture, p.color, a)
    end
  end
  for _, c in ipairs(self.crossings) do
    if c.halo then
      local half, a = self:haloAt(c, t)
      if a <= 0 or half <= EPS then
        c.halo:Hide()
      else
        local q = self:fit(canvas(c.x, c.y, 1, 0, 2 * half, 0.5, 0.5))
        self:quad(c.halo, q[1], q[2], q[3], q[4])
        tint(c.halo, c.haloColor, a)
      end
    end
  end
  for _, p in ipairs(self.pieces) do
    local q, a, prog, soft = self:pieceAt(p, t)
    if a <= 0 or prog <= 0 then
      p.texture:Hide()
    else
      -- Soft where it grows in: its inner corners fainter (a gradient by the slots) until it is whole, the gentler of
      -- that and its fade.
      local e1 = { x = q[1].x, y = q[1].y, u = q[1].u, v = q[1].v, g = a }
      local e2 = { x = q[2].x, y = q[2].y, u = q[2].u, v = q[2].v, g = a }
      q[3].g, q[4].g = math.min(a, soft), math.min(a, soft)
      local a1, b1, c1, d1 = self:quad(p.texture, e1, e2, q[3], q[4])
      shade(p.texture, p.color, a1, b1, c1, d1, 1)
    end
  end
  if self.glow then
    local a = self:glowAt(t)
    local q = self.glow.q
    if a <= 0 then
      self.glow.texture:Hide()
    else
      self:quad(self.glow.texture, q[1], q[2], q[3], q[4])
      tint(self.glow.texture, self.glow.color, a)
    end
  end
  for _, b in ipairs(self.blooms) do
    local x, y, half, frame, a = self:bloomAt(b, t)
    if a <= 0 or half <= EPS then
      b.texture:Hide()
    else
      local q = self:fit(canvas(x, y, 1, 0, 2 * half, b.stem[1], b.stem[2], (frame - 1) / b.frames, frame / b.frames))
      self:quad(b.texture, q[1], q[2], q[3], q[4])
      tint(b.texture, b.color, a)
    end
  end
  for _, c in ipairs(self.caps) do
    local x, y, half, a, ux, uy = self:capAt(c, t)
    if a <= 0 or half <= EPS then
      c.texture:Hide()
    else
      local q = self:fit(canvas(x, y, uy, -ux, 2 * half, c.base[1], c.base[2]))
      self:quad(c.texture, q[1], q[2], q[3], q[4])
      tint(c.texture, c.color, a)
    end
  end
  self:drawMotes(t, 1)
end

-- ===== The close =====

-- rotBand returns how deep the rot's soft front is (a share of the body's height): deep enough that a point it passes
-- darkens at most SIZE_STEP a frame at 30 a second (the front's fastest is 1.5 (1 + band) of the body over Time).
function runProto:rotBand()
  local Rt = self.timing.Rot
  local k = 1.5 / (tangle.SIZE_STEP * 30 * math.max(span(Rt.Time), EPS))
  return math.max(tangle.ROT_BAND, k < 0.95 and k / (1 - k) or 19)
end

-- frontAt returns the rot's front at t (unmirrored, up the body): from the body's bottom to a band over its top over
-- Rot's Time (smoothstep); rotShare how rotten the sheet is at y then (0 above the front, 1 a band under it).
function runProto:frontAt(t)
  local Rt = self.timing.Rot
  if Rt == nil then return self.bottom end
  return self.bottom + self.h * (1 + self:rotBand()) * smoothstep(Rt.Time[1], Rt.Time[2], t)
end

function runProto:rotShare(y, t)
  local band = self:rotBand() * self.h
  return band > EPS and clamp((self:frontAt(t) - y) / band, 0, 1) or (self:frontAt(t) > y and 1 or 0)
end

-- rotArt returns where the rot's art lies at a point (unmirrored) of the sheet as it rests: turned ROT_TURN and every
-- ROT_TILE, so its patches never line up in a repeat across the sheet.
function runProto:rotArt(x, y)
  local fx = self.mirrored and self.bodyLeft + self.w - x or x - self.bodyLeft
  local fy = self.bodyTop - y
  local tile = math.max(tangle.ROT_TILE * self.s, EPS)
  local c, s = math.cos(tangle.ROT_TURN), math.sin(tangle.ROT_TURN)
  return (fx * c - fy * s) / tile, (fx * s + fy * c) / tile
end

function runProto:planSheet()
  local C, s, FT = self.timing, self.s, tangle.FADE_TIME
  local Sht, Sk, Cr, Rt = C.Sheet, C.Sink, C.Roots, C.Rot
  local verts, cells, cols, rows = self:lattice(Sht.Cell * s, tangle.MAX_SHEET, Sht.Tile and Sht.Tile * s)
  self.sheet = { verts = verts, cells = cells, cols = cols, rows = rows }
  local function fades(c, start, arrive)
    -- The cell itself goes first (over CRUMBLE of its fade, at least FADE_TIME), the rot's patches on it last: it
    -- crumbles into the soil.
    local F = arrive - start
    local part = math.min(F, math.max(FT, tangle.CRUMBLE * F))
    c.fadeOut = { start, arrive }
    c.cellFade = { start, start + part }
    c.rotFade = { arrive - part, arrive }
  end
  for _, c in ipairs(cells) do
    c.rotUV = {}
    for n, p in ipairs(c.v) do
      local u, v = self:rotArt(p.x, p.y)
      c.rotUV[n] = { u = u, v = v }
    end
    -- Withering once the rot's front reaches its bottom.
    if Rt then
      local e = self.h > 0 and (c.my - c.ch / 2 - self.bottom) / (self.h * (1 + self:rotBand())) or 0
      c.wither = Rt.Time[1] + unsmooth(e) * span(Rt.Time)
    else
      c.wither = math.huge
    end
    -- Without a sink the sheet fades where it lies over 2 FADE_TIME from Hide.
    c.arrive = self.timing.Hide + 2 * FT
    fades(c, self.timing.Hide, c.arrive)
    self.clear = math.max(self.clear, c.arrive)
  end
  if Sk == nil then
    return
  end
  local narrow = Sk.Shrink or 1
  -- The soil's top line: what goes under it is swallowed.
  self.line = self:soilLine()
  -- The groups: a root's columns each (every column without roots).
  local G = Cr and math.min(Cr.Count, cols) or cols
  local spreadSpan = math.min(tangle.SINK_SPREAD * span(Sk.Time), span(Sk.Time) - 2 * FT)
  for g = 1, G do
    local from, to = math.floor((g - 1) * cols / G) + 1, math.floor(g * cols / G)
    local grp = { cells = {}, cols = { from, to }, index = g }
    grp.grab = Sk.Time[1] + spreadSpan * ((g * 0.6180339887 + 0.17) % 1)
    grp.D = Sk.Time[2] - grp.grab
    local mid = (from + to) / 2
    local l, r = math.huge, -math.huge
    for _, c in ipairs(cells) do
      if c.i >= from and c.i <= to then
        table.insert(grp.cells, c)
        c.group = grp
        l, r = math.min(l, c.mx - c.cw / 2), math.max(r, c.mx + c.cw / 2)
        if grp.top == nil or c.j < grp.top.j or (c.j == grp.top.j and math.abs(c.i - mid) < math.abs(grp.top.i - mid))
        then
          grp.top = c
        end
      end
    end
    -- It narrows as a whole toward its middle (where its root holds it), to Shrink of its width by the sink's end.
    grp.axis, grp.narrow = (l + r) / 2, narrow
    -- The column goes down as one: S(tau) eased in over E, then steady at v, so it goes under the line steadily. Each
    -- cell's way ends with it wholly under the line (as far as the room lets it); the column's speed held so the longest
    -- way ends by the sink's end, every corner (its narrowing too) within SINK_SHARE of TRAVEL_SPEED.
    local narrowV = (1 - narrow) * (r - l) / 2 * 1.5 / math.max(grp.D, EPS)
    local far = 0
    for _, c in ipairs(grp.cells) do
      local low = c.my - c.ch / 2
      c.endLow = math.min(low, math.max(self.yb, self.line - c.ch))
      far = math.max(far, low - c.endLow)
    end
    grp.E = math.min(tangle.SINK_EASE, grp.D / 2)
    local v = far / math.max(grp.D - grp.E / 2, EPS)
    grp.v = math.min(v, math.max(0, tangle.SINK_SHARE * self.most - narrowV))
    local reach = grp.v * (grp.D - grp.E / 2)
    for _, c in ipairs(grp.cells) do
      local low = c.my - c.ch / 2
      c.d = math.min(low - c.endLow, reach)
      c.arrive = self:sunkWhen(grp, c.d)
      c.pathEnd = c.arrive
      -- Under from when its lower edge reaches the line (at once for a cell already reaching under it), over at least
      -- FADE_TIME by its way's end.
      -- (a cell the column cannot bring to the line in time goes under where its way ends)
      c.swallow = math.min(self:sunkWhen(grp, math.max(0, low - self.line)), c.arrive)
      if low - self.line <= 0 then c.swallow = grp.grab - math.max(0, self.line - low) / math.max(grp.v, EPS) end
      -- It fades from then over at least FADE_TIME, resting under the line where its way ends before that is done.
      local start = math.max(c.swallow, grp.grab)
      c.arrive = math.max(c.arrive, start + FT)
      fades(c, start, c.arrive)
      self.clear = math.max(self.clear, c.arrive)
    end
    table.insert(self.groups, grp)
  end
end

-- sunkWhen returns when a group's column has gone d down (closed form: eased in over E, then steady).
function runProto:sunkWhen(g, d)
  if g.v <= EPS then return g.grab end
  local ease = g.v * g.E / 2
  if d <= ease then
    return g.grab + math.sqrt(2 * g.E * d / g.v)
  end
  return g.grab + d / g.v + g.E / 2
end

-- narrowAt returns how wide a group's column is at t (1 its own).
function runProto:narrowAt(g, t)
  return lerp(1, g.narrow, smoothstep(g.grab, g.grab + g.D, t))
end

-- sinkOf returns how far a cell has sunk at t: its column's way, until its own ends.
local function sinkOf(c, t)
  local g = c.group
  if g == nil or t <= g.grab then return 0 end
  local tau = t - g.grab
  local S
  if tau <= g.E then
    S = g.E > 0 and g.v * tau * tau / (2 * g.E) or 0
  else
    S = g.v * (tau - g.E / 2)
  end
  return math.min(S, c.d)
end

-- sheetAt returns a sheet cell's corners at t (unmirrored), its own strength (of its own), its column's width (1 its
-- own) and how far it has withered. A column's cells share their corners as it goes: it narrows as a whole about its
-- middle, never a cell on its own.
function runProto:sheetAt(c, t)
  local Sht = self.timing.Sheet
  local a = math.min(ramp(Sht.In[1], Sht.In[2], t), 1 - ramp(c.cellFade[1], c.cellFade[2], t))
  local w = ramp(c.wither, c.wither + tangle.ROT_WITHER, t)
  local g = c.group
  local sc = g and self:narrowAt(g, t) or 1
  local dy = sinkOf(c, t)
  local q = {}
  for n, p in ipairs(c.v) do
    local x = g and g.axis + (p.x - g.axis) * sc or p.x
    q[n] = { x = x, y = p.y - dy, u = p.u, v = p.v }
  end
  return q, a, sc, w
end

-- holdShape returns a group's root's way at t (unmirrored): up beside its top cell's column from below the body's
-- bottom (a gentle wave across it), then over the cell's top in an arc, its end on the cell; the way's lengths.
function runProto:holdShape(g, t)
  local R, top = g.root, g.top
  local dy = sinkOf(top, t)
  local ttop = top.my + top.ch / 2 - dy
  -- (its arc held under the room's top)
  local yh = math.max(R.base.y, math.min(ttop - tangle.HOLD_BELOW * top.ch, self.yt - R.r - R.Wd / 2))
  local Lv = math.max(0, yh - R.base.y)
  -- (its foot ROOT_FOOT of its width, at most 0.3 of its way up)
  return { x = R.x, yh = yh, Lv = Lv, L = Lv + R.r * tangle.CURL, r = R.r, foot = math.min(tangle.ROOT_FOOT * R.Wd, 0.3 * Lv) }
end

-- holdPoint returns a point p along a group's root (unmirrored) and its direction there.
function runProto:holdPoint(g, p, S)
  local R = g.root
  if p <= S.Lv or S.r <= EPS then
    p = math.min(p, S.Lv)
    local env = smoothstep(0, R.wave, p) * (1 - smoothstep(S.Lv - R.wave, S.Lv, p))
    local ph = 2 * math.pi * p / R.wave
    local off = R.A * env * math.sin(ph)
    local slope = R.A * env * math.cos(ph) * 2 * math.pi / R.wave
    local l = hyp(slope * R.dir, 1)
    return R.x + R.dir * off, R.base.y + p, R.dir * slope / l, 1 / l
  end
  local th = math.min((p - S.Lv) / S.r, tangle.CURL)
  -- Round a centre beside the way's top, toward the cell: from straight up, over the top, to pointing down onto it.
  local cx, cy = R.x + R.dir * S.r, S.yh
  return cx - R.dir * S.r * math.cos(th), cy + S.r * math.sin(th), R.dir * math.sin(th), math.cos(th)
end

-- gripOf returns where a group's root holds its top cell at t (unmirrored): its tip, curled over the cell's top.
function runProto:gripOf(g, t)
  local S = self:holdShape(g, t)
  local x, y = self:holdPoint(g, S.L, S)
  return x, y
end

-- holdPath returns points along a group's root at t (unmirrored), for the specs.
function runProto:holdPath(g, t)
  local S = self:holdShape(g, t)
  local _, _, _, _, len = self:rootHold(g, t)
  local pts = {}
  for k = 0, 12 do
    local x, y = self:holdPoint(g, len * k / 12, S)
    table.insert(pts, { x = x, y = y })
  end
  return pts
end

function runProto:planRoots2()
  local Cr = self.timing.Roots
  local s, FT = self.s, tangle.FADE_TIME
  local Wd = math.max(0, math.min(Cr.Width * s, (self.xr - self.xl) / 4, (self.yt - self.yb) / 4))
  for _, g in ipairs(self.groups) do
    local top = g.top
    -- On its own group's side: the left half's roots on their columns' left, the right half's on their right, so no
    -- two cross (review 2.4).
    local dir = g.index <= math.ceil(#self.groups / 2) and 1 or -1
    -- Beside its column, toward the room's inside where the room would not hold it there.
    local side = top.mx - dir * (top.cw / 2 + tangle.HOLD_ASIDE * Wd)
    local A = tangle.HOLD_WAVE * Wd
    -- (inside the room, and inside the soil's solid part where the soil's end would meet the room's)
    local keepL, keepR = Wd / 2 + A, Wd / 2 + A
    if self.timing.Soil then
      -- (the soil's soft end only where Margin, not the screen, ends the room: review 2.1)
      local soft = Wd / 2 + tangle.SOIL_END * (self:soilHeight())
      if not self.screenL then keepL = keepL + soft end
      if not self.screenR then keepR = keepR + soft end
    end
    local x = clamp(side, self.xl + keepL, math.max(self.xl + keepL, self.xr - keepR))
    -- The arc from beside it over its top to its middle.
    local r = math.max(0, math.abs(top.mx - x) / (1 - math.cos(tangle.CURL)))
    -- Its base in the soil's solid part as the soil comes up (else just under the body's bottom).
    local base = { x = x, y = math.max(self.yb, self.bottom - tangle.ROOT_BELOW * Wd) }
    if self.timing.Soil then
      local H, lo = self:soilHeight()
      base.y = lo + 0.5 * (tangle.SOIL_FOOT + tangle.SOIL_LOW - tangle.SOIL_TOP) * H
    end
    -- (never wider round its arc than the arc is round, or its inner corners would cross)
    local R = { base = base, x = x, dir = top.mx >= x and 1 or -1, r = r, A = A, Wd = r > EPS and math.min(Wd, 1.8 * r) or Wd,
      rep = math.max(tangle.ROOT_ASPECT * Wd, EPS), segs = {} }
    R.wave = math.max(tangle.HOLD_WAVELENGTH * Wd, EPS)
    g.root = R
    local S = self:holdShape(g, 0)
    R.Lhome = S.L
    g.Lfull = S.L
    -- Its tip within ROOT_SHARE of TRAVEL_SPEED, its corners turning round the arc counted.
    local turn = r > EPS and 1 + tangle.ROOT_TIP * Wd * 1.2 / r or 1
    R.G = plan(S.L, span(Cr.Time), math.max(0, tangle.ROOT_SHARE * self.most) / turn, tangle.ROOT_EASE)
    for n = 1, tangle.HOLD_SEGS do
      R.segs[n] = self:take(LAYERS.hold)
      R.color = self:paint(R.segs[n], Cr, "BLEND", nil, nil, "REPEAT", "CLAMP")
    end
    R.texture = R.segs[1]
    R.tip = self:take(LAYERS.holdTip)
    R.tipColor = self:paint(R.tip, Cr, "BLEND", nil, Cr.Tip)
    self.clear = math.max(self.clear, Cr.Time[1] + FT)
  end
end

-- rootHold returns a group's root at t (unmirrored): its base, its tip, its strength (of its own), its tip's heading
-- (radians, pi / 2 up) and its length: rising beside its column from below the bottom over Time, curling over its top
-- cell by Time's end (Check: by the sink's start), then going down with it.
function runProto:rootHold(g, t)
  local Cr, R = self.timing.Roots, g.root
  local S = self:holdShape(g, t)
  local len = t < Cr.Time[2] and math.min(grownAt(R.G, Cr.Time[1], t), S.L) or S.L
  local x, y, dx, dy = self:holdPoint(g, len, S)
  local a = t >= Cr.Time[1] and math.min(ramp(Cr.Time[1], Cr.Time[1] + tangle.FADE_TIME, t),
    1 - ramp(g.top.fadeOut[1], g.top.fadeOut[2], t)) or 0
  return R.base, { x = x, y = y }, a, math.atan2(dy, dx), len
end

function runProto:planThreads()
  local Th = self.timing.Threads
  local s = self.s
  local Wt = math.max(0, math.min(Th.Width * s, self.room / 8))
  local rise = tangle.THREAD_RISE * span(Th.Time)
  local function path(x0, y0, n)
    local wander = tangle.THREAD_WANDER * math.max(self.w / math.max(Th.Count, 1), Wt)
    local pts = { { x = x0, y = y0 } }
    local x = x0
    for k = 1, n do
      x = clamp(x + wander * (2 * tangle.Random() - 1), self.bodyLeft, self.right)
      table.insert(pts, { x = x, y = lerp(y0, self.bodyTop, k / n) })
    end
    return pts
  end
  for k = 1, Th.Count do
    local th = { Wt = Wt, rep = math.max(tangle.THREAD_ASPECT * Wt, EPS), segs = {}, index = k }
    local parent = k % 3 == 0 and self.threads[k - 1] or nil
    if parent then
      -- A branch, from partway up the thread before it, once that has crept there.
      th.parent = parent
      th.fork = parent.L * (0.3 + 0.3 * tangle.Random())
      local fx, fy = self:threadPoint(parent, th.fork)
      th.t0 = self:threadWhen(parent, th.fork)
      th.pts = path(fx, fy, tangle.THREAD_SEGS)
    else
      -- Spread unevenly along the bottom.
      local x0 = self.bodyLeft + self.w * clamp((k - 0.5 + 0.8 * (tangle.Random() - 0.5)) / Th.Count, 0, 1)
      th.t0 = Th.Time[1]
      th.pts = path(x0, self.bottom, tangle.THREAD_SEGS)
    end
    local knots = { 0 }
    for n = 2, #th.pts do
      knots[n] = knots[n - 1] + hyp(th.pts[n].x - th.pts[n - 1].x, th.pts[n].y - th.pts[n - 1].y)
    end
    th.knots, th.L = knots, knots[#knots]
    th.glow = math.max(tangle.THREAD_GLOW * self.h, EPS)
    th.G = plan(th.L, math.max(Th.Time[1] + rise - th.t0, EPS), 0.9 * self.most, 1)
    for n = 1, tangle.THREAD_SEGS do
      th.segs[n] = self:take(LAYERS.thread)
      th.color = self:paint(th.segs[n], Th, "ADD", nil, nil, "REPEAT", "CLAMP")
    end
    table.insert(self.threads, th)
  end
  self.clear = math.max(self.clear, Th.Time[2])
end

-- threadPoint returns a thread's point d along it (unmirrored) and its direction there.
function runProto:threadPoint(th, d)
  local k = 1
  while k < #th.knots - 1 and d > th.knots[k + 1] do k = k + 1 end
  local a, b = th.pts[k], th.pts[k + 1]
  local l = th.knots[k + 1] - th.knots[k]
  local f = l > EPS and clamp((d - th.knots[k]) / l, 0, 1) or 0
  local dx, dy = 0, 1
  if l > EPS then dx, dy = (b.x - a.x) / l, (b.y - a.y) / l end
  return lerp(a.x, b.x, f), lerp(a.y, b.y, f), dx, dy
end

-- threadWhen returns when a thread's tip reaches d along it.
function runProto:threadWhen(th, d)
  return grownWhen(th.G, th.t0, d)
end

-- threadAt returns how far a thread has crept at t and its strength (of its own).
function runProto:threadAt(th, t)
  local Th, FT = self.timing.Threads, tangle.FADE_TIME
  local out = math.max(FT, tangle.THREAD_FADE * span(Th.Time))
  local a = 0
  if t >= th.t0 and t < Th.Time[2] then
    a = math.min(ramp(th.t0, th.t0 + FT, t), 1 - ramp(Th.Time[2] - out, Th.Time[2], t))
  end
  return grownAt(th.G, th.t0, t), a
end

-- threadGlow returns how bright a thread is p along it when its tip is d along it: brightest at the tip, THREAD_DIM
-- THREAD_GLOW behind it.
local function threadGlow(th, p, d)
  return lerp(tangle.THREAD_DIM, 1, clamp(1 - (d - p) / th.glow, 0, 1))
end

-- soilHeight returns the soil's Height (scaled, at most SOIL_BODY of the body's height and what the room holds) and
-- its foot.
function runProto:soilHeight()
  local So = self.timing.Soil
  local H = math.max(0, math.min(So.Height * self.s, tangle.SOIL_BODY * self.h,
    (self.yt - self.yb) / (tangle.SOIL_HIGH + tangle.SOIL_BUMP)))
  return H, math.max(self.yb, self.bottom - tangle.SOIL_DOWN * H)
end

-- soilLine returns the soil's top line once it has heaved (the body's bottom without soil).
function runProto:soilLine()
  if self.timing.Soil == nil then return self.bottom end
  local H, lo = self:soilHeight()
  return math.min(self.yt - tangle.SOIL_BUMP * H, lo + tangle.SOIL_HIGH * H)
end

function runProto:planSoil()
  local So = self.timing.Soil
  local s = self.s
  local H, foot = self:soilHeight()
  local pad = tangle.SOIL_PAD * H
  -- Its solid part reaching past the hauling roots on either side (and their wave and width), its soft ends beyond.
  local l, r = self.bodyLeft - pad, self.right + pad
  for _, g in ipairs(self.groups) do
    local R = g.root
    if R then
      l = math.min(l, R.x - R.A - R.Wd - tangle.SOIL_END * H)
      r = math.max(r, R.x + R.A + R.Wd + tangle.SOIL_END * H)
    end
  end
  local Z = { H = H, l = math.max(self.xl, l), r = math.min(self.xr, r), lo = foot,
    tile = math.max(tangle.SOIL_TILE * s, EPS) }
  Z.ew = math.min(tangle.SOIL_END * H, 0.3 * (Z.r - Z.l))
  -- An end the screen cuts is solid to it (nothing is seen past the screen's edge): no soft part (review 2.1).
  Z.ewL = (self.screenL and l <= self.xl + EPS) and 0 or Z.ew
  Z.ewR = (self.screenR and r >= self.xr - EPS) and 0 or Z.ew
  Z.st, Z.sb = tangle.SOIL_TOP * H, tangle.SOIL_FOOT * H
  -- Its mounded top: a height over its top line at each of its knots (its ends, its soft ends' inner edges and two
  -- between), each its own.
  Z.bumps = {}
  for k = 1, 6 do Z.bumps[k] = tangle.SOIL_BUMP * H * (0.15 + 0.85 * tangle.Random()) end
  local T1, T2 = So.Time[1], So.Time[2]
  local sp = T2 - T1
  Z.inW = { T1, T1 + tangle.SOIL_IN }
  Z.heave = { Z.inW[2], Z.inW[2] + math.max(0.2, tangle.SOIL_HEAVE * sp) }
  Z.out = { T2 - self:soilOut(), T2 }
  Z.pieces = {}
  for n = 1, tangle.SOIL_PIECES do
    Z.pieces[n] = self:take(LAYERS.soil)
    Z.color = self:paint(Z.pieces[n], So, "BLEND", nil, nil, "REPEAT", "REPEAT")
  end
  Z.body = Z.pieces[1]
  self.soil = Z
  self.clear = math.max(self.clear, T2)
end

-- soilOut returns how long the soil fades out over at its Time's end: SOIL_OUT of its Time, from 1.5 FADE_TIME to
-- SOIL_OUT_MOST.
function tangle:SoilOut(span_)
  return clamp(tangle.SOIL_OUT * span_, 1.5 * tangle.FADE_TIME, tangle.SOIL_OUT_MOST)
end

function runProto:soilOut()
  return tangle:SoilOut(span(self.timing.Soil.Time))
end

-- soilAt returns the soil band's foot and top line at t (unmirrored; its mounds rise over it) and its strength.
function runProto:soilAt(t)
  local Z = self.soil
  local H = Z.H
  local hb = lerp(tangle.SOIL_LOW, tangle.SOIL_HIGH, smoothstep(Z.heave[1], Z.heave[2], t))
  hb = lerp(hb, tangle.SOIL_SETTLE, smoothstep(Z.out[1], Z.out[2], t))
  local hi = math.min(self.yt - tangle.SOIL_BUMP * H, Z.lo + hb * H)
  local a = 0
  if t >= Z.inW[1] and t < Z.out[2] then
    a = math.min(ramp(Z.inW[1], Z.inW[2], t), 1 - ramp(Z.out[1], Z.out[2], t))
  end
  return Z.lo, hi, a
end

-- soilKnots returns the across of each of the soil's top knots.
function runProto:soilKnots()
  local Z = self.soil
  local A, B = Z.l + Z.ewL, Z.r - Z.ewR
  return { Z.l, A, lerp(A, B, 1 / 3), lerp(A, B, 2 / 3), B, Z.r }
end

-- soilTopAt returns the soil's mounded top at x (unmirrored) as last drawn.
function runProto:soilTopAt(x)
  local Z = self.soil
  local X = self:soilKnots()
  for k = 1, #X - 1 do
    if x <= X[k + 1] or k == #X - 1 then
      local f = X[k + 1] - X[k] > EPS and clamp((x - X[k]) / (X[k + 1] - X[k]), 0, 1) or 0
      return Z.rect.t + lerp(Z.bumps[k], Z.bumps[k + 1], f)
    end
  end
  return Z.rect.t
end

-- soilShare returns the soil's own share at a point (unmirrored) of the band as last drawn: nothing at its outline,
-- whole inside its soft edges.
function runProto:soilShare(x, y)
  local Z, B = self.soil, self.soil.rect
  local sx = math.min(Z.ewL > 0 and ramp(B.l, B.l + Z.ewL, x) or 1, Z.ewR > 0 and 1 - ramp(B.r - Z.ewR, B.r, x) or 1)
  local sy = math.min(ramp(B.b, B.b + Z.sb, y), 1 - ramp(B.t - Z.st, self:soilTopAt(x), y))
  return math.min(sx, sy)
end

function runProto:drawSoil(t, strength)
  local Z = self.soil
  local lo, hi, a = self:soilAt(t)
  Z.rect = { l = Z.l, r = Z.r, b = lo, t = hi }
  if a <= 0 or Z.H <= EPS or Z.r - Z.l <= EPS then
    for _, p in ipairs(Z.pieces) do p:Hide() end
    return
  end
  local m = a * strength
  local function at(x, y, g)
    return { x = x, y = y, u = (x - Z.l) / Z.tile, v = (hi - y) / Z.tile, g = g }
  end
  -- (an end with no soft part is whole to its edge)
  local gL, gR = Z.ewL > 0 and 0 or 1, Z.ewR > 0 and 0 or 1
  local X = self:soilKnots()
  local function top(k) return at(X[k], hi + Z.bumps[k], 0) end
  local L, R, A, B = Z.l, Z.r, X[2], X[5]
  local up, dn = hi - Z.st, lo + Z.sb
  local P = Z.pieces
  self:quad(P[1], at(A, up, 1), at(A, dn, 1), at(B, up, 1), at(B, dn, 1))
  tint(P[1], Z.color, m)
  local function piece(t2, q1, q2, q3, q4)
    local a1, b1, c1, d1 = self:quad(t2, q1, q2, q3, q4)
    shade(t2, Z.color, a1, b1, c1, d1, m)
  end
  -- The mounded top: three strips from the top line's knots down to its solid part.
  for k = 2, 4 do
    piece(P[k], top(k), at(X[k], up, 1), top(k + 1), at(X[k + 1], up, 1))
  end
  piece(P[5], at(A, dn, 1), at(A, lo, 0), at(B, dn, 1), at(B, lo, 0))
  piece(P[6], at(L, up, gL), at(L, dn, gL), at(A, up, 1), at(A, dn, 1))
  piece(P[7], at(B, up, 1), at(B, dn, 1), at(R, up, gR), at(R, dn, gR))
  -- Each corner: the triangles (edge, edge, inner point) on either side of its diagonal.
  local tris = {
    { top(1), at(L, up, gL), at(A, up, 1) }, { top(1), top(2), at(A, up, 1) },
    { at(L, dn, gL), at(L, lo, 0), at(A, dn, 1) }, { at(L, lo, 0), at(A, lo, 0), at(A, dn, 1) },
    { top(6), at(R, up, gR), at(B, up, 1) }, { top(6), top(5), at(B, up, 1) },
    { at(R, dn, gR), at(R, lo, 0), at(B, dn, 1) }, { at(R, lo, 0), at(B, lo, 0), at(B, dn, 1) },
  }
  for n, tri in ipairs(tris) do
    local pt = tri[3]
    piece(P[7 + n], tri[1], tri[2], pt, { x = pt.x, y = pt.y, u = pt.u, v = pt.v, g = pt.g })
  end
end

function runProto:planLitter()
  local Li = self.timing.Litter
  local s, FT = self.s, tangle.FADE_TIME
  local arts = Li.Textures or { Li.Texture }
  local names = Li.Colors
  local cells = self.sheet.cells
  for k = 1, Li.Count do
    -- From a cell as it goes under the soil's top line, spread over the sheet.
    local c = cells[math.floor(((k * 0.6180339887 + 0.13) % 1) * #cells) + 1]
    local born = c.group and math.max(c.swallow, c.group.grab) or c.fadeOut[1]
    local l = { born = born, cell = c, life = lifeOf(Li.Life), art = arts[(k - 1) % #arts + 1],
      turn = 2 * math.pi * tangle.Random(), spin = (tangle.Random() < 0.5 and -1 or 1) * (1 + 2 * tangle.Random()) }
    l.half = math.min(between(Li.Size) * s / 2, self.room / (2 * math.sqrt(2)))
    local reach = l.half * math.sqrt(2)
    local q = self:sheetAt(c, born)
    local cx = (q[1].x + q[4].x) / 2
    -- (at the line, popping from the cell's lower edge as it goes under; the edge itself where it is already under)
    l.x0 = cx + (tangle.Random() - 0.5) * 0.6 * c.cw
    l.y0 = math.min(q[2].y, self.line or q[2].y) + tangle.Random() * 0.2 * c.ch
    l.x0, l.y0 = self:hold(l.x0, l.y0, reach, reach)
    local floor = math.max(self.yb + reach, math.min(self.bottom, l.y0 - 0.25 * c.ch, l.y0 - 0.5 * (self.line - self.bottom)))
    -- Its fall into the soil, within its life and 0.4 of TRAVEL_SPEED (twice its mean at its fastest).
    local d = math.max(0, math.min(l.y0 - floor, 0.2 * self.most * l.life))
    local tau = clamp(math.sqrt(2 * d / (tangle.LITTER_G * s)), 2 * FT, l.life)
    -- (gone by FADE_TIME after the sink's end, or 2 FADE_TIME after it is born, while the soil is whole: review 2.3)
    local Sk = self.timing.Sink
    if Sk then tau = math.min(tau, math.max(2 * FT, Sk.Time[2] + FT - born)) end
    l.d, l.tau, l.stop = d, tau, born + tau
    l.vx = (tangle.Random() - 0.5) * tangle.LITTER_DRIFT * s
    l.fade = math.max(FT, 0.4 * tau)
    l.texture = self:take(LAYERS.litter)
    l.color = self:paint(l.texture, Li, "BLEND", names[(k - 1) % #names + 1], l.art)
    table.insert(self.litter, l)
    self.clear = math.max(self.clear, l.stop)
  end
end

-- litterAt returns a crumb's or leaf's middle at t (unmirrored), its half size, its turn and its strength (of its own).
function runProto:litterAt(l, t)
  local tau = clamp(t - l.born, 0, l.tau)
  local u = tau / l.tau
  local a = 0
  if t >= l.born and t < l.stop then
    a = math.min(ramp(l.born, l.born + tangle.FADE_TIME, t), 1 - ramp(l.stop - l.fade, l.stop, t))
  end
  local reach = l.half * math.sqrt(2)
  local x, y = self:hold(l.x0 + l.vx * tau, l.y0 - l.d * u * u, reach, reach)
  return x, y, l.half, l.turn + l.spin * tau, a
end

function runProto:beginClose()
  local C = self.timing
  local Sht = C.Sheet
  if Sht == nil then
    return
  end
  local s = self.s
  self:planSheet()
  for _, c in ipairs(self.sheet.cells) do
    c.texture = self:take(LAYERS.cell)
    c.color = self:paint(c.texture, Sht, "BLEND", nil, nil, "REPEAT", "REPEAT")
    c.rot = self:take(LAYERS.rot)
    if C.Rot then
      c.rotColor = self:paint(c.rot, C.Rot, "BLEND", nil, nil, "REPEAT", "REPEAT")
    end
  end
  if C.Rot then
    self.rotTint = { style:RGBA(C.Rot.Color or "White") }
  end
  if C.Roots and C.Sink then
    self:planRoots2()
  end
  if C.Threads then
    self:planThreads()
  end
  if C.Soil then
    self:planSoil()
  end
  if C.Litter then
    self:planLitter()
  end
  if C.Spores then
    local Sp = C.Spores
    local fall = (Sp.Fall or 40) * s
    for k = 1, Sp.Count do
      local x = self.bodyLeft + self.w * ((k * 0.6180339887 + 0.11) % 1)
      local y = self.bottom + self.h * ((k * 0.4142135624 + 0.29) % 1)
      local m = self:makeMote(Sp, k, 0.01 + 0.08 * ((k * 0.7548776662) % 1), x, y,
        (tangle.Random() - 0.5) * 0.5 * fall, -fall * (0.6 + 0.8 * tangle.Random()), "ADD", LAYERS.fall, nil, "OVERLAY",
        0.5 * tangle.SPORE_WOBBLE * s)
      table.insert(self.spores, m)
    end
  end
end

function runProto:drawClose(t)
  local strength = self.strength
  local C = self.timing
  if self.sheet == nil then
    return
  end
  local rt = self.rotTint
  for _, c in ipairs(self.sheet.cells) do
    local q, a, _, w = self:sheetAt(c, t)
    -- Held inside the room (a backstop: the cell's way ends inside it).
    self:fit(q)
    if a <= 0 then
      c.texture:Hide()
    else
      self:quad(c.texture, q[1], q[2], q[3], q[4])
      -- Withered toward the rot's colour, then darkened toward the soil's (SINK_SOIL of it) as it goes under.
      local dark = rt and tangle.ROT_DARK * w or 0
      local under = tangle.SINK_DARK * ramp(c.fadeOut[1], c.fadeOut[2], t)
      local cc, to = c.color, rt or { 1, 1, 1 }
      local rgb = {}
      for k = 1, 3 do
        rgb[k] = lerp(lerp(cc[k], to[k], dark), to[k] * tangle.SINK_SOIL, under)
      end
      c.texture:SetVertexColor(rgb[1], rgb[2], rgb[3], cc[4] * a * strength)
    end
    -- The rot over it: a soft front by the slots (how rotten each corner of the sheet is where it rested), its patches
    -- the last of the cell to go under.
    local ra = math.min(ramp(C.Sheet.In[1], C.Sheet.In[2], t), 1 - ramp(c.rotFade[1], c.rotFade[2], t))
    local r, most = {}, 0
    for n = 1, 4 do
      -- (the gentler of the front's share there and the cell's fades, never their product)
      local g = c.rotColor and math.min(self:rotShare(c.v[n].y, t), ra) or 0
      most = math.max(most, g)
      r[n] = { x = q[n].x, y = q[n].y, u = c.rotUV[n].u, v = c.rotUV[n].v, g = g }
    end
    if c.rotColor == nil or ra <= 0 or most <= 0 then
      c.rot:Hide()
    else
      -- (its patches darkening toward the soil's colour as the cell goes under: clods, not a box)
      local under = tangle.SINK_DARK * ramp(c.fadeOut[1], c.fadeOut[2], t)
      local rc = c.rotColor
      local clod = { lerp(rc[1], rc[1] * tangle.SINK_SOIL, under), lerp(rc[2], rc[2] * tangle.SINK_SOIL, under),
        lerp(rc[3], rc[3] * tangle.SINK_SOIL, under), rc[4] }
      local a1, b1, c1, d1 = self:quad(c.rot, r[1], r[2], r[3], r[4])
      shade(c.rot, clod, a1, b1, c1, d1, strength)
    end
  end
  for _, th in ipairs(self.threads) do
    local d, a = self:threadAt(th, t)
    if a <= 0 or th.Wt <= EPS then
      for _, seg in ipairs(th.segs) do seg:Hide() end
    else
      for n, seg in ipairs(th.segs) do
        local pa, pb = math.min(th.knots[n], d), math.min(th.knots[n + 1], d)
        local x0, y0 = self:threadPoint(th, pa)
        local x1, y1 = self:threadPoint(th, pb)
        local _, _, dx, dy = self:threadPoint(th, (th.knots[n] + th.knots[n + 1]) / 2)
        -- Brightest at its creeping tip (a gradient along it, by the slots).
        local q1, q2, q3, q4 = self:strip(seg, x0, y0, x1, y1, th.Wt, th.Wt, pa / th.rep, pb / th.rep, -dy, dx, -dy, dx,
          threadGlow(th, pa, d), threadGlow(th, pb, d))
        shade(seg, th.color, q1, q2, q3, q4, a * strength)
      end
    end
  end
  for _, g in ipairs(self.groups) do
    local R = g.root
    if R then
      local _, tip, a, ang, len = self:rootHold(g, t)
      if a <= 0 or R.Wd <= EPS then
        for _, seg in ipairs(R.segs) do seg:Hide() end
        R.tip:Hide()
      else
        local S = self:holdShape(g, t)
        -- Its bark slides into the ground with it: art measured from where its tip was when it reached its cell.
        local slid = math.max(0, R.Lhome - S.L)
        -- (its foot, ROOT_FOOT of its width, faded from nothing at its base by the slots: never cut at a line)
        local foot = S.foot
        local knots = { 0, foot, (foot + S.Lv) / 2, S.Lv, S.Lv + (S.L - S.Lv) / 2, S.L }
        local function width(p)
          return R.Wd * lerp(1, tangle.CLOSE_TAPER, S.L > EPS and clamp(p / S.L, 0, 1) or 1)
        end
        for n, seg in ipairs(R.segs) do
          local pa, pb = math.min(knots[n], len), math.min(knots[n + 1], len)
          local x0, y0, t0x, t0y = self:holdPoint(g, pa, S)
          local x1, y1, t1x, t1y = self:holdPoint(g, pb, S)
          local g0 = n == 1 and 0 or 1
          local g1 = n == 1 and (foot > EPS and clamp(pb / foot, 0, 1) or 1) or 1
          local q1, q2, q3, q4 = self:strip(seg, x0, y0, x1, y1, width(pa), width(pb), (pa + slid) / R.rep,
            (pb + slid) / R.rep, -t0y, t0x, -t1y, t1x, g0, g1)
          shade(seg, R.color, q1, q2, q3, q4, a * strength)
        end
        local tb = C.Roots.TipBase or { 0, 0.5 }
        local tq = self:fit(canvas(tip.x, tip.y, math.cos(ang), math.sin(ang), tangle.ROOT_TIP * width(len), tb[1],
          tb[2]))
        self:quad(R.tip, tq[1], tq[2], tq[3], tq[4])
        tint(R.tip, R.tipColor, a * strength)
      end
    end
  end
  for _, l in ipairs(self.litter) do
    local x, y, half, ang, a = self:litterAt(l, t)
    if a <= 0 or half <= EPS then
      l.texture:Hide()
    else
      self:turned(l.texture, x, y, half, half, ang)
      tint(l.texture, l.color, a * strength)
    end
  end
  if self.soil then
    self:drawSoil(t, strength)
  end
  self:drawMotes(t, strength)
end

-- bound returns when the run's last part will have gone at the latest, from its numbers alone (nothing taken).
function runProto:bound()
  local O, FT = self.timing, tangle.FADE_TIME
  local last = self.part
  local function at(t)
    last = math.max(last, t)
  end
  if self.phase == "Open" then
    local R, V, B, Sp = O.Roots, O.Vines, O.Blooms, O.Spores
    if R == nil then
      return last
    end
    if O.Away ~= nil then at(O.Away[2]) end
    at(R.Time[1] + FT)
    if R.Crumb ~= nil and (R.Crumbs or 0) > 0 then
      at(R.Time[1] + 0.01 * R.Crumbs + tangle.CRUMB_LIFE[2])
    end
    if Sp ~= nil then
      at(R.Time[1] + 0.12 + lifeMost(Sp.Life))
      if V ~= nil and B ~= nil then
        at(V.Time[2] + tangle.BLOOM_DELAY + ((B.Frames or 4) - 1) / B.FrameRate + tangle.BLOOM_SPORE + 0.2
          + lifeMost(Sp.Life))
      end
    end
    return last
  end
  local Sht, Sk, Th, So, Li, Sp = O.Sheet, O.Sink, O.Threads, O.Soil, O.Litter, O.Spores
  if Sht == nil then
    return last
  end
  if Sk ~= nil then at(Sk.Time[2] + FT) else at(O.Hide + 2 * FT) end
  if O.Roots ~= nil then at(O.Roots.Time[1] + FT) end
  if Th ~= nil then at(Th.Time[2]) end
  if So ~= nil then at(So.Time[2]) end
  if Li ~= nil then
    -- (each as its cell crumbles: by the sink's end, else at Hide)
    at((Sk and Sk.Time[2] or O.Hide) + lifeMost(Li.Life))
  end
  if Sp ~= nil then at(0.09 + lifeMost(Sp.Life)) end
  return last
end

function runProto:Draw(t)
  local O = self.timing
  if self.phase == "Open" then
    if not self.released then
      self:drawOpen(t)
    end
    return smoothstep(self.reveal[1], self.reveal[2], t)
  end
  if not self.released then
    self:drawClose(t)
  end
  if t >= O.Hide - EPS then
    return 0
  end
  return 1 - smoothstep(O.Vanish[1], O.Vanish[2], t)
end

function runProto:Unfold(t)
  return self:Draw(t)
end

function runProto:Raise(t)
  return self:Draw(t)
end

function runProto:Linger(t)
  self.elapsed = t or self.part
  if self.released then
    return
  end
  if self.elapsed >= self.clear then
    self:Release()
    return
  end
  self:Draw(self.elapsed)
  tangle.living[self] = true
  local driver = tangle:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      tangle:Step(elapsed)
    end)
  end
end

function tangle:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

tangle.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = tangle.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function tangle:Step(elapsed)
  local due = {}
  for run in pairs(self.living) do
    table.insert(due, run)
  end
  for _, run in ipairs(due) do
    if self.living[run] then
      run.elapsed = run.elapsed + elapsed
      if run.elapsed >= run.clear then
        run:Release()
      else
        local ok, err = pcall(run.Draw, run, run.elapsed)
        if not ok then
          fail(run, err)
        end
      end
    end
  end
  if next(self.living) == nil then
    self:Layer().driver:SetScript("OnUpdate", nil)
  end
end

function runProto:Release()
  tangle.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(tangle.pool, t)
  end
  self.taken, self.motes, self.spores, self.crumbs, self.litter = {}, {}, {}, {}, {}
  for _, P in ipairs(self.roots) do P.segs, P.tip = {}, nil end
  self.vines, self.passes, self.patches, self.crossings, self.pieces, self.cells = {}, {}, {}, {}, {}, {}
  self.blooms, self.caps, self.threads, self.groups, self.glow, self.soil = {}, {}, {}, {}, nil, nil
  if self.sheet then
    self.sheet.cells = {}
  end
  self.own = {}
end

tangle:Init()
