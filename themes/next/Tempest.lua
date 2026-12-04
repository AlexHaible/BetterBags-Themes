local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no tempest then, and HeraldHooks, finding no engine, leaves every panel
-- alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Tempest opens a Next panel as a Windshaper gathering: a few wind ribbons (Gust) curl in from the outer side (from
-- the inner side on a bag with no room beyond its outer side, a full one) on spirals round the body's middle, lit from
-- the start (the declared herald, as Zephyr's clouds are); the window's own cells (the body's art, tiled at Tile as the
-- panel's fill, its cells sharing their corners once landed) start scattered round the body, toward where the room has
-- space, each turned, flipped over in depth and faded out, and spiral in on one rotation (the wind's), turning upright,
-- facing the viewer again and landing exactly, never past their place, in a wave the way the wind blows; feathers and
-- wisps whirl in on the same vortex and dissipate; the frame (Chrome) is lit by a gust of light running round it once
-- the way the frame's current flows (from its outer top corner down the outer side, along the bottom, up the inner
-- side and along the top), each piece of it fading in as the light passes, and the windstone of each
-- banded corner flares (Flares: a flash and a turning glint on the medallion) once the light has lit that corner; the
-- crest swoops in on a curling arc from the wind's side, tilted and settling upright, its glow coming up and its
-- windstone flashing once it has landed; the panel shows under it over Reveal while the window, its frame and the crest
-- fade over Away.
-- It closes the panel as a cyclone: the engine's own sheet (the body's art in its frame, the frame's rest pieces and
-- the crest where they rest; a Close always has a Sheet) fades in over the panel, the panel vanishes under it, and only
-- then: torn storm clouds
-- roll across the room's top the wind's way, darkening (Storm); lightning strikes from them a few times (Bolts), each
-- bolt and its light a ramp of at least FADE_TIME up and down, inside the room; a funnel of stacked rings of rushing
-- wind (Funnel: swirl.png scrolled sideways on art that repeats, each ring wider toward the top, its axis swaying)
-- forms down from the clouds over the body's middle, spins up, then thins and fades; the window's cells, the frame's
-- pieces, its rest pieces and the crest are torn off (Tear), outer and top first, each its own: lifted into an orbit
-- round the funnel's axis on one rotation, accelerating, spinning and tumbling in depth (their light from the top left
-- of the screen, never mirrored), spiralling up, then flung out on their tangent toward where the room has space and
-- faded evenly by time before their path leaves the room; rain slants down with the wind (Rain); feathers and debris
-- (wisps and motes) whip round the funnel (Feathers, Debris). The untamed sibling of Zephyr.lua (the High Order
-- Skyborne theme's engine), whose structure it keeps (Panel.Tempest; the Windshaper Skyborne theme).
--
-- The same contract, driven by HeraldHooks, the same means (pooled 1 x 1 quads on its own layer, DIALOG level 73, over
-- every panel, their corners moved with SetVertexOffset; the calls Zephyr makes: style:TexturePath and style:RGBA
-- (BetterBags next/style.lua: RGBA at line 172, TexturePath at 202), style:CreateColor (line 188), SetTexture with both
-- wrap modes (CLAMP and REPEAT, the client's WRAPMODE values, Blizzard_SharedXML/UI.xsd), SetBlendMode, SetVertexColor,
-- SetVertexOffset (a quad's four corners anywhere: a cell turned, flipped in depth, its back shown turned over),
-- SetTexCoord's eight numbers, SetDrawLayer (a torn piece behind the funnel or before it), SetSnapToPixelGrid and
-- SetTexelSnappingBias; the body's rect only through panel:BodyRect(), its side through panel.side, its size through
-- panel:IsSmall() (BetterBags next/panel.lua)). take hands a pooled texture out reset; quad is Zephyr's (it says which
-- corner landed in which vertex slot).
--
-- Geometry is worked out for a panel on the right of the screen and mirrored about the body's middle on a panel on the
-- left (the wind's side and its rotation with it). What tiles the body carries the body's art at Tile
-- units a repeat from where the panel's own fill starts (its top left on the screen, FillRect: past a docked body's
-- edge), as the fill does; the frame's art flips as the rest ornaments do
-- unless Chrome.Mirror is false, the crest's unless Crest.Mirror is false, a rest piece's unless its Mirror is false.
-- The light never mirrors: a piece's shading in depth is worked out from its normal on the screen, lit from the top
-- left, and the feathers, wisps, clouds, bolts, rain and lights are drawn on the screen, their art as drawn.
--
-- (Named Chrome, not Frame: BetterBags' theme check, sonata/next.lua, reads every key named Frame as its own frame
-- spec.) The frame (Chrome): window.png as its nine slices (Slice, Canvas; a band's middle drawn from Along of its
-- slice, as the rest ornaments crop it), cut into its four corners and its bands in pieces about BAND_SEG long (at most
-- MAX_BAND), each piece's art where it lies at rest; where the bands lie is data (Full and Small, each side { Out,
-- Width }), as Zephyr's; its tiled spans (Spans: the current) and rest pieces (Studs) where the rest ornaments put
-- them, drawn in their order (spans, rest pieces, their lights, the crest, its windstone).
-- The crest's rest place is data (Size, Small and Full: X its middle from the inner side, Y its base above the top).
--
-- Every fade is by time (at least FADE_TIME), never from nothing to full in a frame; where two fades meet the gentler is
-- taken. Every eased motion is at least PANEL_FADE long. Everything travelling is bounded in its whole speed, every
-- corner across and down together, by TRAVEL_SPEED (scaled), its motions added (a cell's spiral, turn and flip; a torn
-- piece's orbit, spin, tumble, depth and fling): what cannot travel its whole way in its time starts nearer, turns
-- less or is flung less hard, never later. Every part moves in the room, the body grown by Margin clipped to the screen
-- (UIParent's rect, mirrored on the left): a path ends inside the room and what travels it has faded by then; nothing
-- is cut at the body grown by Margin. A full bag's room is only on its inner side: its gusts come from there, its cells
-- scatter there, its pieces are flung there, its funnel and clouds stand inside. A body of nothing draws nothing out of
-- it and divides by nothing.
--
-- Opening (the Gathering):
--   Gust: Count ribbons (up to MAX_GUSTS) of Texture (gust.png, drawn travelling to the right: its head at u 1; ADD
--     unless BlendMode says), Width across, each a strip of GUST_SEGS quads sharing their corners, its head running
--     (smoothstep) along a spiral of Turns turns from the room's edge on the wind's side in to about a fifth of the way
--     to it, Length of its path behind it; lit over FADE_TIME from Time's start, faded over the larger of FADE_TIME and
--     GUST_FADE of Time to its end.
--   Pieces: the body's art (Texture, Tile) as Columns columns and rows about as tall as wide (at most MAX_CELLS). Each
--     starts Radius of the way out to the room's edge (toward where the room has most space, of the ways at most a
--     half turn TURN_MOST behind its place), turned Spin degrees and flipped Flip degrees in depth (each its own), and
--     spirals in to its place over Time less Stagger (smoothstep), the cells the wind reaches first first, its radius
--     and its angle round the body's middle together (so it never comes past its place), faded in over the larger of
--     FADE_TIME and CELL_FADE of its flight; landed exactly at its end, upright, facing the viewer.
--   Feathers and Wisps: Count each (up to MAX_FEATHERS, MAX_WISPS), Size, born one after another over Time, each
--     living Life, spiralling Turns turns in from near the room's edge to near the middle, faded in over FADE_TIME and
--     out over the larger of FADE_TIME and WHIRL_FADE of their life (a wisp swelling as it thins).
--   Chrome: its pieces, each fading in over FADE_TIME as a gust of light (Glow, ADD, in Light, Width across, Length
--     long) running round the frame's bands once the way the frame's current flows (from its outer top corner down the
--     outer side, along the bottom toward the inner side, up it and along the top toward the outer side; a frame with no
--     outer band, a full bag's, from its bottom's outer end) reaches it, over Time less FADE_TIME; the light fades over
--     the last FADE_TIME. Where the light cannot
--     run the whole way within TRAVEL_SPEED it starts nearer (lightFrom), what lies before it fading in at once.
--   Flares: at each banded corner (a full bag's outer side has no band), once the light has lit its corner piece, a
--     flash (Texture, ADD, in Color) on the medallion (Center: its middle in pixels from the corner of the corner
--     slice) grows and fades, and a glint (Glint) turns and fades, each living Life; the glint turning where it fits in
--     the room, else upright and cut by the screen.
--   Crest: Texture Size square at its rest place, swooping in (smoothstep) along a true arc of Sweep degrees from Reach
--     to the wind's side and Rise above, tilted Tilt degrees and settling upright (where it fits turned in the room;
--     else upright, cut by the screen as the rest crest is), faded in over FADE_TIME; from its landing its glow (Halo,
--     Glow) and its windstone's flash (Spark at Crystal, living SPARK_LIFE); where it stands over the world they give
--     way over Reveal as the panel's own come in.
--   The panel shows under it over Reveal; the window, its frame, its flares and the crest fade over Away.
--
-- Closing (the Cyclone; the panel fades over Vanish and hides at Hide):
--   Sheet: the body's art (Texture, Tile) as Columns columns (up to MAX_SHEET_COLS) and rows about as tall (at most
--     MAX_SHEET cells), with the frame's pieces (Chrome), its rest pieces and the crest (Crest, its glow and its
--     windstone's shine where the rest crest draws them), shown over In (linear): the close's first frame is the panel
--     at rest. The windstone's shine comes with the crest that covers the panel's; where the crest stands over the
--     world its glow takes the panel's place as it vanishes. Both ride the crest as it is torn away, fading.
--   Storm: Count clouds (cloud.png, Size wide, half as tall), across the room's top, rolling in the wind's way over
--     Time (smoothstep) and drifting Drift a second, faded in and out by time, darkening toward Dark over its first half
--     and lit toward the lightning's Color as a bolt strikes.
--   Bolts: Count strikes over Time, each living Life: a bolt (Texture, ADD, Width by up to Length, from the clouds'
--     base down) and its light (Flash), each up over FADE_TIME and down over the larger of FADE_TIME and half its life.
--   Funnel: Count rings (2 to MAX_RINGS) of Texture (swirl.png, repeating across: REPEAT), Height tall, stacked from
--     below the body's middle up to the clouds, their widths from Bottom to Top of the body's width (inside the room,
--     Sway kept free on both sides), each formed (FADE_TIME at least) from the top down over FUNNEL_FORM of Time,
--     scrolled sideways the rotation's way, spinning up to Spin repeats a second over FUNNEL_SPIN of Time, its axis
--     swaying, thinning and fading over the last FUNNEL_END of Time; a flattened Ring at its foot.
--   Tear: every piece of the sheet torn off between Time's start and Stagger after it, the top and outer ones first:
--     from rest (every motion starting from nothing) round the funnel's axis on one rotation at Orbit radians a second
--     and faster, rising Rise (at most a quarter of the room above it), spinning Spin and tumbling Tumble degrees a
--     second (in depth, about an axis of its own), nearer and farther as it orbits (drawn behind the funnel or before
--     it); a moment later (of a few, the one its orbit carries it most that way) it is flung off along its tangent
--     toward where the room has space (a full bag's inner side; with room both ways, the side it is on), thrown Kick a
--     second outward and a little up (coming in over KICK_EASE) and pushed on outward just hard enough, up to Fling a
--     second a second, to leave the room about FLING_TIME later, no faster than TRAVEL_SPEED leaves it with its turn.
--     Once its middle is out of the window (past the body's side) it fades over the larger of FADE_TIME and TEAR_FADE
--     of its flight, before its path leaves the room. One the room's edge holds, that cannot orbit at full strength,
--     is blown off flat at full strength; else it orbits slower, spins less, is flung less hard, then flat at half;
--     one that still cannot get out in its time fades where it rests.
--   Rain: Count streaks (Texture, Width by Length) born over Time, each living Life, falling Fall a second slanted
--     Slant degrees the wind's way, no further than the room lets them, faded in and out by time.
--   Feathers and Debris: Count each (Debris: every other one a Mote in Light, ADD), Size, born over Time, each living
--     Life, orbiting the funnel's axis Orbit turns on its rotation and rising Rise, inside the room, faded by time.
--
-- A run keeps the theme's spec, its art and its colors as it began; the close draws at the panel's strength as it began.
-- ClearTime(phase, panel) is an upper bound on when the phase's last part has gone; a run lingers until its own clear
-- time (run.clear).
local tempest = {}
ns.Tempest = tempest
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, tempest)

tempest.Style = style
tempest.Random = math.random
tempest.BUDGET = 0.95
tempest.MIN_SPAN = 0.03
tempest.FADE_TIME = 0.12
tempest.PANEL_FADE = 0.15
tempest.TRAVEL_SPEED = 5000
tempest.LEAST_SCALE = 0.5
-- The share of TRAVEL_SPEED a planned motion aims for, measured from samples (the rest is room for its sampling).
tempest.SHARE = 0.85
tempest.DEFAULT_TILE = 256
tempest.DEFAULT_CANVAS = 256

-- The open's parts.
tempest.MAX_GUSTS = 3
tempest.GUST_SEGS = 6
tempest.GUST_FADE = 0.35
tempest.GUST_POINTS = 48
tempest.MAX_COLS = 4
tempest.MAX_CELLS = 18
tempest.TURN_MOST = 0.5
tempest.CELL_FADE = 0.35
tempest.MAX_FEATHERS = 4
tempest.MAX_WISPS = 4
tempest.WHIRL_FADE = 0.4
tempest.MAX_BAND = 12
-- The frame's spans (Chrome.Spans: the rest ornaments' tiled spans along its bands) at most this many a size, cut
-- into at most MAX_SPAN pieces in all.
tempest.MAX_SPANS = 6
tempest.MAX_SPAN = 12
tempest.BAND_SEG = 90
tempest.MAX_STUDS = 8
tempest.LIGHT_SEGS = 6
tempest.FLARE_GROW = { 0.5, 1.4 }
tempest.GLINT_SIZE = 0.9
tempest.GLINT_SPIN = 1.4
tempest.SPARK_LIFE = 0.36
tempest.SPARK_SIZE = 0.35
-- A flip in depth turns at most this many radians a second (its light then steps under 0.35 a frame at 30 a second).
tempest.FLIP_MOST = 7

-- The close's parts.
tempest.MAX_SHEET_COLS = 5
tempest.MAX_SHEET = 30
tempest.MAX_CLOUDS = 8
tempest.MAX_BOLTS = 3
tempest.MAX_RINGS = 10
tempest.MAX_RAIN = 24
tempest.MAX_DEBRIS = 10
tempest.FUNNEL_FORM = 0.25
tempest.FUNNEL_SPIN = 0.35
tempest.FUNNEL_END = 0.25
tempest.FUNNEL_THIN = 0.3
tempest.SWAY_RATE = 0.7
tempest.TEAR_FADE = 0.2
-- How long a flung piece's throw (Kick) takes to come in.
tempest.KICK_EASE = 0.08
-- How long a flung piece aims to fly before it leaves the room.
tempest.FLING_TIME = 0.5
-- How far nearer and farther a piece orbiting the axis is drawn (of its size, at the room's half width).
tempest.DEPTH = 0.14
tempest.DEPTH_DARK = 0.15
-- A tumbling piece's perspective: its focal length in its own half diagonals.
tempest.PERSP = 4
-- The light on the screen (x right, y up, toward the viewer): from the top left.
tempest.LIGHT = { -0.5, 0.5, 0.7071 }
tempest.LIGHT_FLOOR = 0.55
tempest.EDGE_DARK = 1.2

local OPEN_FRAME = 4 + tempest.MAX_BAND + tempest.MAX_SPAN + tempest.MAX_STUDS
tempest.OPEN_MOST = tempest.MAX_GUSTS * tempest.GUST_SEGS + tempest.MAX_CELLS + OPEN_FRAME + tempest.MAX_FEATHERS
  + tempest.MAX_WISPS + 2 * 4 + tempest.LIGHT_SEGS + 3
tempest.CLOSE_MOST = tempest.MAX_SHEET + OPEN_FRAME + 3 + tempest.MAX_CLOUDS + 2 * tempest.MAX_BOLTS
  + tempest.MAX_RINGS + 1 + tempest.MAX_RAIN + tempest.MAX_FEATHERS + tempest.MAX_DEBRIS

local function keys(list)
  local out = {}
  for _, k in ipairs(list) do out[k] = true end
  return out
end
local LOOK = { "Texture", "Color", "Alpha", "BlendMode" }
local function with(list, more)
  local all = {}
  for _, k in ipairs(list) do table.insert(all, k) end
  for _, k in ipairs(more or {}) do table.insert(all, k) end
  for _, k in ipairs(LOOK) do table.insert(all, k) end
  return keys(all)
end
local FRAME = { "Slice", "Canvas", "Mirror", "Along", "Full", "Small", "Studs", "Spans" }
tempest.KEYS = { Open = true, Close = true }
tempest.OPEN_KEYS = keys({ "Reveal", "Away", "Margin", "Gust", "Pieces", "Feathers", "Wisps", "Chrome", "Flares",
  "Crest" })
tempest.CLOSE_KEYS = keys({ "Hide", "Vanish", "Margin", "Sheet", "Chrome", "Crest", "Storm", "Bolts", "Funnel", "Tear",
  "Rain", "Feathers", "Debris" })
tempest.PART_KEYS = {
  ["Open.Gust"] = with({ "Count", "Width", "Length", "Turns", "Time" }),
  ["Open.Pieces"] = with({ "Tile", "Columns", "Radius", "Turns", "Spin", "Flip", "Stagger", "Time" }),
  ["Open.Feathers"] = with({ "Count", "Size", "Turns", "Life", "Time" }),
  ["Open.Wisps"] = with({ "Count", "Size", "Turns", "Life", "Time" }),
  ["Open.Chrome"] = with(FRAME, { "Glow", "Light", "Width", "Length", "Time" }),
  ["Open.Flares"] = with({ "Glint", "Size", "Center", "Life" }),
  ["Open.Crest"] = with({ "Size", "Small", "Full", "Mirror", "Reach", "Rise", "Sweep", "Tilt", "Halo", "Glow", "Spark",
    "Crystal", "Light", "Time" }),
  ["Close.Sheet"] = with({ "Tile", "Columns", "In" }),
  ["Close.Chrome"] = with(FRAME),
  ["Close.Crest"] = with({ "Size", "Small", "Full", "Mirror", "Halo", "Glow", "Spark", "Shine", "Crystal", "Light" }),
  ["Close.Storm"] = with({ "Dark", "Count", "Size", "Drift", "Time" }),
  ["Close.Bolts"] = with({ "Flash", "Count", "Width", "Length", "Life", "Time" }),
  ["Close.Funnel"] = with({ "Ring", "Count", "Height", "Bottom", "Top", "Sway", "Spin", "Time" }),
  ["Close.Tear"] = keys({ "Stagger", "Orbit", "Spin", "Tumble", "Rise", "Fling", "Kick", "Time" }),
  ["Close.Rain"] = with({ "Count", "Width", "Length", "Fall", "Slant", "Life", "Time" }),
  ["Close.Feathers"] = with({ "Count", "Size", "Orbit", "Rise", "Life", "Time" }),
  ["Close.Debris"] = with({ "Mote", "Light", "Count", "Size", "Orbit", "Rise", "Life", "Time" }),
}
local SIDES = keys({ "Inner", "Outer", "Top", "Bottom" })
local BAND = keys({ "Out", "Width" })
local PLACE = keys({ "X", "Y" })

local N, WINDOW = "number", "window"
local LOOKS = { Texture = "texture", Alpha = N }
local function kinds(more)
  local out = {}
  for k, v in pairs(LOOKS) do out[k] = v end
  for k, v in pairs(more) do out[k] = v end
  return out
end
local FRAME_KINDS = kinds({ Slice = "slice", Canvas = "positive?", Mirror = "boolean?", Along = "along?" })
local FRAME_PARTS = { Full = "Chrome.Size", Small = "Chrome.Size", Studs = "Chrome.Studs", Spans = "Chrome.Spans" }
local CREST_PARTS = { Small = "Place", Full = "Place", Glow = "Glow", Shine = "Glow", Crystal = "Point" }
local SCHEMA = {
  [""] = { keys = tempest.KEYS, parts = { Open = "Open", Close = "Close" } },
  Open = { keys = tempest.OPEN_KEYS, parts = { Gust = "Open.Gust", Pieces = "Open.Pieces", Feathers = "Open.Feathers",
    Wisps = "Open.Wisps", Chrome = "Open.Chrome", Flares = "Open.Flares", Crest = "Open.Crest" },
    kinds = { Reveal = WINDOW, Away = WINDOW, Margin = "nonnegative?" } },
  ["Open.Gust"] = { kinds = kinds({ Count = "gusts", Width = "positive", Length = "share?", Turns = "nonnegative?",
    Time = WINDOW }) },
  ["Open.Pieces"] = { kinds = kinds({ Tile = "positive?", Columns = "columns", Radius = "share?",
    Turns = "nonnegative?", Spin = "nonnegative?", Flip = "flip?", Stagger = "nonnegative?", Time = WINDOW }) },
  ["Open.Feathers"] = { kinds = kinds({ Count = "feathers", Size = "positive", Turns = "nonnegative?", Life = "life",
    Time = WINDOW }) },
  ["Open.Wisps"] = { kinds = kinds({ Count = "wisps", Size = "positive", Turns = "nonnegative?", Life = "life",
    Time = WINDOW }) },
  ["Open.Chrome"] = { parts = FRAME_PARTS, kinds = (function()
    local k = kinds({ Slice = "slice", Canvas = "positive?", Mirror = "boolean?", Along = "along?", Glow = "texture",
      Width = "positive",
      Length = "positive", Time = WINDOW })
    return k
  end)() },
  ["Open.Flares"] = { parts = { Center = "Point" }, kinds = kinds({ Glint = "texture", Size = "positive",
    Life = "life" }) },
  ["Open.Crest"] = { parts = CREST_PARTS, kinds = kinds({ Size = "positive", Mirror = "boolean?",
    Reach = "nonnegative?", Rise = "nonnegative?", Sweep = "sweep?", Tilt = "flip?", Halo = "texture",
    Spark = "texture", Time = WINDOW }) },
  Close = { keys = tempest.CLOSE_KEYS, parts = { Sheet = "Close.Sheet", Chrome = "Close.Chrome", Crest = "Close.Crest",
    Storm = "Close.Storm", Bolts = "Close.Bolts", Funnel = "Close.Funnel", Tear = "Close.Tear", Rain = "Close.Rain",
    Feathers = "Close.Feathers", Debris = "Close.Debris" },
    kinds = { Hide = N, Vanish = WINDOW, Margin = "nonnegative?" } },
  ["Close.Sheet"] = { kinds = kinds({ Tile = "positive?", Columns = "sheetcols", In = WINDOW }) },
  ["Close.Chrome"] = { parts = FRAME_PARTS, kinds = FRAME_KINDS },
  ["Close.Crest"] = { parts = CREST_PARTS, kinds = kinds({ Size = "positive", Mirror = "boolean?", Halo = "texture",
    Spark = "texture" }) },
  ["Close.Storm"] = { kinds = kinds({ Count = "clouds", Size = "positive", Drift = "nonnegative?", Time = WINDOW }) },
  ["Close.Bolts"] = { kinds = kinds({ Flash = "texture", Count = "bolts", Width = "positive", Length = "positive",
    Life = "life", Time = WINDOW }) },
  ["Close.Funnel"] = { kinds = kinds({ Ring = "texture?", Count = "rings", Height = "positive", Bottom = "share",
    Top = "share", Sway = "nonnegative?", Spin = "nonnegative?", Time = WINDOW }) },
  ["Close.Tear"] = { kinds = { Stagger = "nonnegative?", Orbit = "nonnegative?", Spin = "nonnegative?",
    Tumble = "nonnegative?", Rise = "nonnegative?", Fling = "nonnegative?", Kick = "nonnegative?", Time = WINDOW } },
  ["Close.Rain"] = { kinds = kinds({ Count = "rain", Width = "positive", Length = "positive", Fall = "nonnegative",
    Slant = "angle?", Life = "life", Time = WINDOW }) },
  ["Close.Feathers"] = { kinds = kinds({ Count = "feathers", Size = "positive", Orbit = "nonnegative?",
    Rise = "nonnegative?", Life = "life", Time = WINDOW }) },
  ["Close.Debris"] = { kinds = kinds({ Mote = "texture?", Count = "debris", Size = "positive", Orbit = "nonnegative?",
    Rise = "nonnegative?", Life = "life", Time = WINDOW }) },
  ["Chrome.Size"] = { keys = SIDES, parts = { Inner = "Chrome.Band", Outer = "Chrome.Band", Top = "Chrome.Band",
    Bottom = "Chrome.Band" } },
  ["Chrome.Band"] = { keys = BAND, kinds = { Out = N, Width = "nonnegative" },
    required = { { "Out", N }, { "Width", "nonnegative" } } },
  Place = { keys = PLACE, kinds = { X = "number?", Y = N }, required = { { "Y", N } } },
  Point = { keys = PLACE, kinds = { X = N, Y = N }, required = { { "X", N }, { "Y", N } } },
  Glow = { keys = keys({ "Size", "Rise", "Alpha", "Color" }), kinds = { Size = "positive", Rise = N, Alpha = N },
    required = { { "Size", "positive" }, { "Rise", N }, { "Alpha", N } } },
  ["Chrome.Studs"] = { keys = keys({ "Full", "Small" }), parts = { Full = "Studs.List", Small = "Studs.List" } },
  ["Studs.List"] = { list = "Studs.Stud", most = tempest.MAX_STUDS },
  ["Chrome.Spans"] = { keys = keys({ "Full", "Small" }), parts = { Full = "Spans.List", Small = "Spans.List" } },
  ["Spans.List"] = { list = "Spans.Span", most = tempest.MAX_SPANS },
  ["Spans.Span"] = { keys = with({ "Point", "X", "Y", "Width", "Height", "Start", "End", "Tile" }), kinds = {
    Texture = "texture", Alpha = N, Point = "side", X = "number?", Y = "number?", Width = "positive?",
    Height = "positive?", Start = "number?", End = "number?", Tile = "positive?" },
    required = { { "Texture", "texture" }, { "Point", "side" } } },
  ["Studs.Stud"] = { keys = with({ "Point", "X", "Y", "Width", "Height", "Mirror" }), kinds = { Texture = "texture",
    Alpha = N, Point = "corner", X = N, Y = N, Width = "positive", Height = "positive", Mirror = "boolean?" },
    required = { { "Texture", "texture" }, { "Point", "corner" }, { "X", N }, { "Y", N }, { "Width", "positive" },
      { "Height", "positive" } } },
}

local function add(list, path, needs)
  for _, need in ipairs(needs) do
    table.insert(list, { path .. "." .. need[1], need[2] })
  end
end

local NEEDS = { { "Open.Reveal", WINDOW }, { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW } }
add(NEEDS, "Open.Gust", { { "Texture", "texture" }, { "Count", "gusts" }, { "Width", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Open.Pieces", { { "Texture", "texture" }, { "Columns", "columns" }, { "Time", WINDOW } })
for _, name in ipairs({ "Feathers", "Wisps" }) do
  add(NEEDS, "Open." .. name, { { "Texture", "texture" }, { "Count", name:lower() }, { "Size", "positive" },
    { "Life", "life" }, { "Time", WINDOW } })
end
add(NEEDS, "Open.Chrome", { { "Texture", "texture" }, { "Slice", "slice" }, { "Glow", "texture" },
  { "Width", "positive" }, { "Length", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Open.Flares", { { "Texture", "texture" }, { "Glint", "texture" }, { "Size", "positive" },
  { "Center", "table" }, { "Life", "life" } })
add(NEEDS, "Open.Crest", { { "Texture", "texture" }, { "Size", "positive" }, { "Small", "table" }, { "Full", "table" },
  { "Spark", "texture" }, { "Time", WINDOW } })
-- (a close is the sheet's: every other part of it goes with it, and without one it would draw nothing)
add(NEEDS, "Close", { { "Sheet", "table" } })
add(NEEDS, "Close.Sheet", { { "Texture", "texture" }, { "Columns", "sheetcols" }, { "In", WINDOW } })
add(NEEDS, "Close.Chrome", { { "Texture", "texture" }, { "Slice", "slice" } })
add(NEEDS, "Close.Crest", { { "Texture", "texture" }, { "Size", "positive" }, { "Small", "table" },
  { "Full", "table" } })
add(NEEDS, "Close.Storm", { { "Texture", "texture" }, { "Count", "clouds" }, { "Size", "positive" },
  { "Time", WINDOW } })
add(NEEDS, "Close.Bolts", { { "Texture", "texture" }, { "Flash", "texture" }, { "Count", "bolts" },
  { "Width", "positive" }, { "Length", "positive" }, { "Life", "life" }, { "Time", WINDOW } })
add(NEEDS, "Close.Funnel", { { "Texture", "texture" }, { "Count", "rings" }, { "Height", "positive" },
  { "Bottom", "share" }, { "Top", "share" }, { "Time", WINDOW } })
add(NEEDS, "Close.Tear", { { "Time", WINDOW } })
add(NEEDS, "Close.Rain", { { "Texture", "texture" }, { "Count", "rain" }, { "Width", "positive" },
  { "Length", "positive" }, { "Fall", "nonnegative" }, { "Life", "life" }, { "Time", WINDOW } })
add(NEEDS, "Close.Feathers", { { "Texture", "texture" }, { "Count", "feathers" }, { "Size", "positive" },
  { "Life", "life" }, { "Time", WINDOW } })
add(NEEDS, "Close.Debris", { { "Texture", "texture" }, { "Count", "debris" }, { "Size", "positive" },
  { "Life", "life" }, { "Time", WINDOW } })

local function upTo(most) return "a whole number from 0 to " .. most end
local MESSAGES = {
  [N] = "a number",
  ["number?"] = "a number",
  corner = "TOPINNER, TOPOUTER, BOTTOMINNER or BOTTOMOUTER",
  side = "INNER, OUTER, TOP or BOTTOM",
  ["along?"] = "two numbers from 0 to 1, the first smaller",
  [WINDOW] = "two numbers from 0, the first earlier",
  sweep = "degrees from 0 to 180",
  ["sweep?"] = "degrees from 0 to 180",
  ["flip?"] = "degrees from 0 to 180",
  ["angle?"] = "degrees from 0 to below 90",
  gusts = upTo(tempest.MAX_GUSTS),
  feathers = upTo(tempest.MAX_FEATHERS),
  wisps = upTo(tempest.MAX_WISPS),
  clouds = upTo(tempest.MAX_CLOUDS),
  bolts = upTo(tempest.MAX_BOLTS),
  rain = upTo(tempest.MAX_RAIN),
  debris = upTo(tempest.MAX_DEBRIS),
  rings = "a whole number from 2 to " .. tempest.MAX_RINGS,
  columns = "a whole number from 1 to " .. tempest.MAX_COLS,
  sheetcols = "a whole number from 1 to " .. tempest.MAX_SHEET_COLS,
  share = "from 0 to 1",
  ["share?"] = "from 0 to 1",
  positive = "more than nothing",
  ["positive?"] = "more than nothing",
  nonnegative = "no less than nothing",
  ["nonnegative?"] = "no less than nothing",
  ["boolean?"] = "true or false",
  life = "more than nothing, or two numbers more than nothing, the first no larger",
  texture = "a texture",
  ["texture?"] = "a texture",
  table = "a table",
  slice = "four numbers no less than nothing (Left, Right, Top, Bottom), each two across less than its Canvas",
}

local EPS = 1e-6

local function finite(x)
  return type(x) ~= "number" or (x == x and x > -math.huge and x < math.huge)
end

local function count(v)
  return type(v) == "number" and finite(v) and v >= 0 and v == math.floor(v)
end

local COUNTS = { gusts = tempest.MAX_GUSTS, feathers = tempest.MAX_FEATHERS, wisps = tempest.MAX_WISPS,
  clouds = tempest.MAX_CLOUDS, bolts = tempest.MAX_BOLTS, rain = tempest.MAX_RAIN, debris = tempest.MAX_DEBRIS }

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
  if kind:sub(-1) == "?" and v == nil then
    return true
  end
  local k = kind:gsub("%?$", "")
  if k == N then
    return num(v)
  elseif k == "corner" then
    return v == "TOPINNER" or v == "TOPOUTER" or v == "BOTTOMINNER" or v == "BOTTOMOUTER"
  elseif k == "side" then
    return v == "INNER" or v == "OUTER" or v == "TOP" or v == "BOTTOM"
  elseif k == "along" then
    return two and v[1] >= 0 and v[1] < v[2] and v[2] <= 1
  elseif k == WINDOW then
    return two and v[1] >= 0 and v[1] < v[2]
  elseif k == "sweep" or k == "flip" then
    return num(v) and v >= 0 and v <= 180
  elseif k == "angle" then
    return num(v) and v >= 0 and v < 90
  elseif COUNTS[k] then
    return count(v) and v <= COUNTS[k]
  elseif k == "rings" then
    return count(v) and v >= 2 and v <= tempest.MAX_RINGS
  elseif k == "columns" then
    return count(v) and v >= 1 and v <= tempest.MAX_COLS
  elseif k == "sheetcols" then
    return count(v) and v >= 1 and v <= tempest.MAX_SHEET_COLS
  elseif k == "share" then
    return num(v) and v >= 0 and v <= 1
  elseif k == "life" then
    return (num(v) and v > 0) or (two and v[1] > 0 and v[1] <= v[2])
  elseif k == "positive" then
    return num(v) and v > 0
  elseif k == "nonnegative" then
    return num(v) and v >= 0
  elseif k == "boolean" then
    return type(v) == "boolean"
  elseif k == "texture" then
    -- A Textures name or a file by path or ID: a part with none would draw nothing, silently.
    return type(v) == "string" or type(v) == "number"
  elseif k == "table" then
    return type(v) == "table"
  elseif k == "slice" then
    if type(v) ~= "table" or #v ~= 4 then return false end
    for i = 1, 4 do
      if not num(v[i]) or v[i] < 0 then return false end
    end
    return true
  end
  return false
end

local function span(w)
  return w[2] - w[1]
end

local function lifeMost(Lf)
  return type(Lf) == "table" and Lf[2] or Lf
end

local function lifeLeast(Lf)
  return type(Lf) == "table" and Lf[1] or 0.8 * Lf
end

-- The keys naming art and colours in each part (every one its theme lacks is named).
local ART_KEYS = { "Texture", "Glint", "Glow", "Halo", "Spark", "Flash", "Ring", "Mote" }
local COLOR_KEYS = { "Color", "Light", "Dark" }

-- Check returns what a Panel.Tempest gets wrong, each as "Panel.Tempest.<path>: problem" (unknown keys, non-tables,
-- kinds, what a run needs, parts without what they belong to, art and colours its theme lacks; the open's Reveal by
-- BUDGET and at least PANEL_FADE, Away from Reveal's end and at least FADE_TIME; the pieces, the frame and the crest
-- landed by Reveal's start and the crest's flash full by then, the gust, feathers and wisps gone by Away's end; the
-- pieces' flight (Time less Stagger) and the crest at least PANEL_FADE, the frame's light FADE_TIME and PANEL_FADE,
-- the gust 2 FADE_TIME; the frame from the pieces' start; nothing that crosses the world before it lands drawn as
-- added light (only the gust is lit before its part exists); the close's Vanish by Hide and at least PANEL_FADE, the
-- sheet up by Vanish's start over at least FADE_TIME; everything else from Vanish's end, the bolts within the storm,
-- the tear's Stagger leaving it PANEL_FADE; every part 2 FADE_TIME long, lives of 2 FADE_TIME within their Time; a
-- slice inside its canvas); empty for one with nothing wrong. Names are read against theme's Palette and Textures as
-- the runtime reads them (the theme's own, else its Parent's, else Default's: BetterBags sonata/resolve.lua
-- resolve:Chain, sonata/next.lua sonataNext:Resolve).
---@param spec table
---@param theme? table
---@return string[]
function tempest:Check(spec, theme)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Tempest." .. path .. ": " .. text)
    named[path] = true
  end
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
  local walk
  walk = function(node, path, id)
    local P = SCHEMA[id]
    if P.list then
      local n, most = 0, 0
      for k, v in pairs(node) do
        local here = path .. "." .. tostring(k)
        if type(k) ~= "number" or k < 1 or k ~= math.floor(k) then
          problem(here, "no such part")
        elseif type(v) ~= "table" then
          problem(here, "a table")
        else
          n, most = n + 1, math.max(most, k)
          walk(v, here, P.list)
        end
      end
      if n > P.most then
        problem(path, "at most " .. P.most)
      elseif most ~= n then
        problem(path, "a list with no holes")
      end
      return
    end
    local allowed = P.keys or tempest.PART_KEYS[id]
    for k, v in pairs(node) do
      local here = path == "" and tostring(k) or path .. "." .. tostring(k)
      local kind = P.kinds and P.kinds[k]
      if not allowed[k] then
        problem(here, "no such part")
      elseif P.parts and P.parts[k] then
        if type(v) == "table" then
          walk(v, here, P.parts[k])
        else
          problem(here, "a table")
        end
      elseif kind ~= nil and not fits(kind, v) then
        problem(here, MESSAGES[kind])
      end
    end
    for _, need in ipairs(P.required or {}) do
      local here = path .. "." .. need[1]
      if not named[here] and not fits(need[2], node[need[1]]) then
        problem(here, MESSAGES[need[2]])
      end
    end
    for _, k in ipairs(ART_KEYS) do
      if allowed[k] and not named[path .. "." .. k] then art(path .. "." .. k, node[k]) end
    end
    for _, k in ipairs(COLOR_KEYS) do
      local v = node[k]
      if allowed[k] and type(v) == "string" and palette[v] == nil then
        problem(path .. "." .. k, "no color named " .. v)
      end
    end
  end
  if type(spec) ~= "table" then
    return { "Panel.Tempest: a table" }
  end
  walk(spec, "", "")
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
    if part(node, name) ~= nil and part(node, base) == nil then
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
    if ok(node, name, WINDOW) and span(node[name]) < least - EPS then
      problem(path, "at least " .. math.floor(least * 1000 + 0.5) / 1000 .. " long")
    end
  end
  local function order(cond, path, text)
    if cond then problem(path, text) end
  end
  local function lives(node, path, least, within)
    if ok(node, "Life", "life") then
      if lifeLeast(node.Life) < least - EPS then
        problem(path .. ".Life", "at least " .. least .. " long")
      elseif within and ok(node, "Time", WINDOW) and lifeMost(node.Life) > span(node.Time) + EPS then
        problem(path .. ".Life", "no longer than its Time")
      end
    end
  end
  local FT, PF = self.FADE_TIME, self.PANEL_FADE

  -- The cells are the body's art, opaque, as the fill they hand over to.
  for _, path in ipairs({ { "Open", "Pieces" }, { "Close", "Sheet" } }) do
    local P = part(part(spec, path[1]), path[2])
    if P and P.Alpha ~= nil and P.Alpha ~= 1 and not named[path[1] .. "." .. path[2] .. ".Alpha"] then
      problem(path[1] .. "." .. path[2] .. ".Alpha", "1 (opaque, as the fill)")
    end
  end
  for _, phase in ipairs({ "Open", "Close" }) do
    local Fr = part(part(spec, phase), "Chrome")
    if Fr and fits("slice", Fr.Slice) and not named[phase .. ".Chrome.Slice"] then
      local cv = fits("positive", Fr.Canvas) and Fr.Canvas or self.DEFAULT_CANVAS
      if Fr.Slice[1] + Fr.Slice[2] >= cv or Fr.Slice[3] + Fr.Slice[4] >= cv then
        problem(phase .. ".Chrome.Slice", MESSAGES.slice)
      end
    end
  end

  local O = part(spec, "Open")
  local reveal = O and win(O, "Reveal")
  if reveal and reveal[2] > self.BUDGET then
    problem("Open.Reveal", "ends by " .. self.BUDGET .. ", the second a bank waits for its panel")
  end
  local Gu, Pi, Fe, Wi, Ch, Fl, Cr = part(O, "Gust"), part(O, "Pieces"), part(O, "Feathers"), part(O, "Wisps"),
    part(O, "Chrome"), part(O, "Flares"), part(O, "Crest")
  if (Gu or Pi or Fe or Wi) and not named["Open.Away"] and not fits(WINDOW, O.Away) then
    problem("Open.Away", MESSAGES[WINDOW])
  end
  needs(O, "Chrome", "Pieces", "Open.Chrome", "it frames the window")
  needs(O, "Crest", "Pieces", "Open.Crest", "it lands on the window")
  needs(O, "Flares", "Chrome", "Open.Flares", "they flare at its corners")
  local gu, pi, fe, wi, ch, cr = win(Gu, "Time"), win(Pi, "Time"), win(Fe, "Time"), win(Wi, "Time"), win(Ch, "Time"),
    win(Cr, "Time")
  local stagger = Pi and ok(Pi, "Stagger", "nonnegative") and Pi.Stagger or 0
  long(Pi, "Time", "Open.Pieces.Time", PF + stagger)
  if pi and stagger > span(pi) - PF + EPS then
    problem("Open.Pieces.Stagger", "less than its Time by " .. PF)
  end
  long(Cr, "Time", "Open.Crest.Time", PF)
  long(Gu, "Time", "Open.Gust.Time", 2 * FT)
  long(Ch, "Time", "Open.Chrome.Time", FT + PF)
  long(Fe, "Time", "Open.Feathers.Time", 2 * FT)
  long(Wi, "Time", "Open.Wisps.Time", 2 * FT)
  for _, landed in ipairs({ { pi, "Open.Pieces.Time" }, { ch, "Open.Chrome.Time" }, { cr, "Open.Crest.Time" } }) do
    order(landed[1] and reveal and landed[1][2] > reveal[1] + EPS, landed[2], "landed by Reveal's start")
  end
  if cr and reveal and cr[2] <= reveal[1] + EPS and cr[2] + FT > reveal[1] + EPS then
    problem("Open.Crest.Time", "its flash full by Reveal's start (FADE_TIME after its end)")
  end
  order(ch and pi and ch[1] < pi[1] - EPS, "Open.Chrome.Time", "from the pieces' start")
  for _, gone in ipairs({ { gu, "Open.Gust.Time" }, { fe, "Open.Feathers.Time" }, { wi, "Open.Wisps.Time" } }) do
    if gone[1] and fits(WINDOW, O.Away) and gone[1][2] > O.Away[2] + EPS then
      problem(gone[2], "gone by Away's end")
    end
  end
  -- Only the gust is lit before its part exists: what crosses the world before it lands is never added light.
  for _, p in ipairs({ { Pi, "Pieces" }, { Fe, "Feathers" }, { Wi, "Wisps" }, { Cr, "Crest" } }) do
    if p[1] and p[1].BlendMode ~= nil and p[1].BlendMode ~= "BLEND" then
      problem("Open." .. p[2] .. ".BlendMode", "BLEND (only the gust is lit before its part exists)")
    end
  end
  lives(Fe, "Open.Feathers", 2 * FT, true)
  lives(Wi, "Open.Wisps", 2 * FT, true)
  lives(Fl, "Open.Flares", 2 * FT, false)
  if reveal and fits(WINDOW, O.Away) and O.Away[1] < reveal[2] - EPS then
    problem("Open.Away", "from no earlier than Reveal's end")
  end
  long(O, "Away", "Open.Away", FT)
  long(O, "Reveal", "Open.Reveal", PF)
  if Cr and type(Cr.Halo) ~= "nil" and Cr.Glow == nil then
    problem("Open.Crest.Glow", "a table: it places the glow")
  end

  local C = part(spec, "Close")
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide + EPS then
    problem("Close.Vanish", "ends by Hide")
  end
  long(C, "Vanish", "Close.Vanish", PF)
  local Sh, Cc, St, Bo, Fu, Te, Ra, Cf, De = part(C, "Sheet"), part(C, "Crest"), part(C, "Storm"), part(C, "Bolts"),
    part(C, "Funnel"), part(C, "Tear"), part(C, "Rain"), part(C, "Feathers"), part(C, "Debris")
  needs(C, "Chrome", "Sheet", "Close.Chrome", "it frames it")
  needs(C, "Crest", "Sheet", "Close.Crest", "it stands on it")
  needs(C, "Tear", "Sheet", "Close.Tear", "it tears it")
  needs(C, "Sheet", "Tear", "Close.Sheet", "it goes by it")
  needs(C, "Bolts", "Storm", "Close.Bolts", "they strike from it")
  if Cc and type(Cc.Halo) ~= "nil" and Cc.Glow == nil then
    problem("Close.Crest.Glow", "a table: it places the glow")
  end
  local vanish = C and win(C, "Vanish")
  local inW = win(Sh, "In")
  long(Sh, "In", "Close.Sheet.In", FT)
  order(inW and vanish and inW[2] > vanish[1] + EPS, "Close.Sheet.In", "up by Vanish's start")
  local parts = { { St, "Storm" }, { Bo, "Bolts" }, { Fu, "Funnel" }, { Te, "Tear" }, { Ra, "Rain" },
    { Cf, "Feathers" }, { De, "Debris" } }
  -- Nothing moves or lights over the sheet before the panel under it has gone.
  for _, p in ipairs(parts) do
    local w = win(p[1], "Time")
    order(w and vanish and w[1] < vanish[2] - EPS, "Close." .. p[2] .. ".Time", "from Vanish's end")
    if p[2] ~= "Tear" then long(p[1], "Time", "Close." .. p[2] .. ".Time", 2 * FT) end
  end
  local st, bo = win(St, "Time"), win(Bo, "Time")
  order(st and bo and (bo[1] < st[1] - EPS or bo[2] > st[2] + EPS), "Close.Bolts.Time", "within the storm's Time")
  local te = win(Te, "Time")
  local tst = Te and ok(Te, "Stagger", "nonnegative") and Te.Stagger or 0
  if te and tst > span(te) - PF + EPS then
    problem("Close.Tear.Stagger", "less than its Time by " .. PF)
  end
  long(Te, "Time", "Close.Tear.Time", PF + tst)
  lives(Bo, "Close.Bolts", 2 * FT, true)
  lives(Ra, "Close.Rain", 2 * FT, true)
  lives(Cf, "Close.Feathers", 2 * FT, true)
  lives(De, "Close.Debris", 2 * FT, true)
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4

---@class NextTempestRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesTempestRun')
end

function tempest:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function tempest:Spec()
  return style.Theme.Panel.Tempest or nil
end

function tempest:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function tempest:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

local newRun

function tempest:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function tempest:OpenTime()
  return self:OpenLock()
end

function tempest:CloseTime()
  return self:Spec().Close.Hide
end

-- ClearTime(phase, panel) is when the phase's last part has gone, for the panel's body: no run lingers past it. With no
-- panel, the bound of the run's own numbers (it never depends on the body).
function tempest:ClearTime(phase, panel)
  local S = self:Spec()
  if panel ~= nil then
    return newRun(S, phase, panel):bound()
  end
  local body = { BodyRect = function()
    return 0, UIParent:GetHeight(), UIParent:GetHeight(), UIParent:GetWidth(), 1
  end }
  return newRun(S, phase, body):bound()
end

function tempest:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(73)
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
  return range[1] + (range[2] - range[1]) * tempest.Random()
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

local function ramp(a, b, x)
  if b - a <= 0 then
    return x >= a and 1 or 0
  end
  return clamp((x - a) / (b - a), 0, 1)
end

local function lifeOf(Lf)
  if type(Lf) == "table" then
    return between(Lf)
  end
  return Lf * (0.8 + 0.2 * tempest.Random())
end

local function hyp(x, y)
  return math.sqrt(x * x + y * y)
end

local function lerp(a, b, u)
  return a + (b - a) * u
end

-- take hands out a pooled texture with nothing left of its last run: no gradient (SetVertexColor replaces one,
-- warcraft.wiki.gg Region:SetVertexColor), the whole of its art, its corners where its rect puts them, hidden.
local function take(drawLayer, sublevel)
  local t = table.remove(tempest.pool)
  if t == nil then
    local layer = tempest:Layer()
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

-- paint gives a texture its art, its wrap modes (CLAMP unless told), blend mode (the part's, else blend) and returns its
-- colour (colorName in place of the part's Color; times share, a light's own strength), remembering its own alpha and
-- light.
function runProto:paint(t, spec, blend, colorName, art, wrapH, wrapV, share)
  t:SetTexture(style:TexturePath(art or spec.Texture), wrapH or "CLAMP", wrapV or "CLAMP")
  t:SetBlendMode(spec.BlendMode or blend)
  local c = { style:RGBA(colorName or spec.Color or "White", spec.Alpha) }
  c[4] = c[4] * (share or 1)
  self.own[t] = c[4]
  self.lum[t] = (c[1] + c[2] + c[3]) / 3
  return c
end

function runProto:owns()
  return self.own, self.lum
end

-- tint colours a texture at a strength (and a light, scaling its colour), at the run's strength.
function runProto:tint(t, c, strength, light)
  local l = light or 1
  t:SetVertexColor(c[1] * l, c[2] * l, c[3] * l, c[4] * strength * self.strength)
end

-- Draw layers, the rest pieces in the rest ornaments' order (the current, then the sigils, caught feathers and mount,
-- then the lights among them and the crest, then the crest's windstone). The open: the cells, the frame, its spans,
-- its rest pieces, their lights, wisps, feathers, the crest's glow and the crest, the gusts and the frame's light over
-- them, the flashes; the glints and the crest's spark over all (OVERLAY). The close: the untorn sheet under all that
-- moves (its cells, frame, the crest's glow, spans, rest pieces, their lights, the crest, its shine), then torn pieces
-- behind the funnel (the torn crest a level over them), the funnel, torn pieces before it (the torn crest a level over
-- them), each torn crest between its own glow and shine, debris and feathers, bolts; the clouds, the bolts' light and the rain over all (OVERLAY).
local OPEN_LAYERS = { cell = 0, frame = 1, span = 2, stud = 3, studLight = 4, wisp = 3, feather = 4, halo = 4, crest = 5,
  gust = 6, light = 6, flare = 7, glint = 0, spark = 1 }
local CLOSE_LAYERS = { cell = -8, frame = -7, halo = -6, span = -5, stud = -4, studLight = -3, crest = -2, shine = -1,
  back = 0, crestBack = 1, ring = 2, front = 3, crestFront = 4, debris = 6, feather = 6, bolt = 7, cloud = -1, flash = 0,
  rain = 1 }

newRun = function(S, phase, panel)
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local small = false
  if type(panel.IsSmall) == "function" then
    small = panel:IsSmall() == true
  end
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    bottom = top - height, right = left + width, margin = (S[phase].Margin or 0) * scale, small = small,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, elapsed = 0,
    gusts = {}, cells = {}, feathers = {}, wisps = {}, flares = {}, light = {}, pieces = {}, clouds = {}, bolts = {},
    rings = {}, rain = {}, debris = {}, studs = {}, taken = {}, own = {}, lum = {},
    strength = phase == "Close" and panel.frame and panel.frame:GetAlpha() or 1,
  }, { __index = runProto })
  -- The room every part moves in: the body grown by Margin, on the screen (UIParent's rect, in the units BodyRect
  -- gives), worked out unmirrored.
  local sw, sh = UIParent:GetWidth(), UIParent:GetHeight()
  local sl, sr = 0, sw
  if run.mirrored then
    sl, sr = 2 * run.axis - sw, 2 * run.axis
  end
  run.xl = math.min(left, math.max(left - run.margin, sl))
  run.xr = math.max(left + width, math.min(left + width + run.margin, sr))
  run.yb = math.min(top - height, math.max(top - height - run.margin, 0))
  run.yt = math.max(top, math.min(top + run.margin, sh))
  run.sxl, run.sxr = run.xl, run.xr
  if run.mirrored then
    run.sxl, run.sxr = 2 * run.axis - run.xr, 2 * run.axis - run.xl
  end
  run.roomW, run.roomH = run.xr - run.xl, run.yt - run.yb
  -- Where the panel's own fill starts, the origin of its art's tiling (BetterBags next/panel.lua FillRect).
  if type(panel.FillRect) == "function" then
    local fl, ft = panel:FillRect()
    if type(fl) == "number" and type(ft) == "number" then
      run.fillLeft, run.fillTop = fl, ft
    end
  end
  run.most = tempest.TRAVEL_SPEED * scale
  run.vmax = run.most * tempest.SHARE
  -- The wind's side: the outer (+1), unless the room beyond it is too little, a full bag's, then the inner (-1).
  local inner, outer = left - run.xl, run.xr - (left + width)
  run.source = outer >= 0.5 * math.max(run.margin, EPS) and outer >= 0.5 * inner and 1 or -1
  run.clear = run.part
  return run
end

function tempest:Begin(panel, phase)
  local run = newRun(self:Spec(), phase, panel)
  local ok, err = pcall(phase == "Open" and run.beginOpen or run.beginClose, run)
  if not ok then
    run:Release()
    error(err, 0)
  end
  run.begun = true
  run.clear = run:bound()
  return run
end

-- art returns a point's place on art tiling the body: tile units to a repeat (else the body's share) from where the
-- panel's own fill starts on the screen, its top left (BetterBags next/panel.lua panelProto:FillRect: it reaches
-- OVERREACH past a docked body's screen-edge side, and the client tiles the fill's art from its own corner, as
-- next/shatter.lua maps the fill's art over it), else the body's, so the cells hand over to the fill seamlessly on
-- both sides. A body of nothing takes a share of 0.
function runProto:art(x, y, tile)
  local fl, ft = self.fillLeft or self.bodyLeft, self.fillTop or self.bodyTop
  local fromLeft = self:screenX(x) - fl
  local across, down = tile or self.w, tile or self.h
  return across > 0 and fromLeft / across or 0, down > 0 and (ft - y) / down or 0
end

function runProto:screenX(x)
  return self.mirrored and 2 * self.axis - x or x
end

local function windings(a, b, c, d)
  return (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x), (c.x - d.x) * (b.y - d.y) - (c.y - d.y) * (b.x - d.x)
end

-- quad draws a texture with its corners UL a, LL b, UR c, LR d (mirrored), as Zephyr's: a quad with a corner across
-- the diagonal the client splits it along is named round by one; then it is turned over when both triangles come out
-- the wrong way round (a piece showing its back). Returns where each corner landed by the client's slots.
function runProto:quad(t, a, b, c, d)
  if self.mirrored then
    local m = 2 * self.axis
    a = { x = m - a.x, y = a.y, u = a.u, v = a.v }
    b = { x = m - b.x, y = b.y, u = b.u, v = b.v }
    c = { x = m - c.x, y = c.y, u = c.u, v = c.v }
    d = { x = m - d.x, y = d.y, u = d.u, v = d.v }
  end
  local first, second = windings(a, b, c, d)
  if first * second < 0 then
    a, b, c, d = b, d, a, c
    first, second = windings(a, b, c, d)
  end
  if first + second < 0 or (self.mirrored and math.abs(first) + math.abs(second) <= 1e-9) then
    b, c = c, b
  end
  t:SetVertexOffset(UL, a.x, a.y - 1)
  t:SetVertexOffset(LL, b.x, b.y)
  t:SetVertexOffset(UR, c.x - 1, c.y - 1)
  t:SetVertexOffset(LR, d.x - 1, d.y)
  t:SetTexCoord(a.u, a.v, b.u, b.v, c.u, c.v, d.u, d.v)
  t:Show()
  return a, b, c, d
end

-- sq draws a quad whose corners are given on the screen (its art as given on both sides).
function runProto:sq(t, a, b, c, d)
  local function back(p)
    return { x = self:screenX(p.x), y = p.y, u = p.u, v = p.v }
  end
  return self:quad(t, back(a), back(b), back(c), back(d))
end

-- rect draws an upright rectangle from l to r and b to tp, its art u0 to u1 across and v0 (top) to v1 down, cut to the
-- box clip with its art cut to match; on the screen (screen true) or unmirrored. Hidden (nil) when nothing is left.
function runProto:rect(t, l, r, b, tp, u0, u1, v0, v1, clip, screen)
  local cl, cr = math.max(l, clip[1]), math.min(r, clip[2])
  local cb, ct = math.max(b, clip[3]), math.min(tp, clip[4])
  if cr - cl <= EPS or ct - cb <= EPS then
    t:Hide()
    return nil
  end
  local function U(x) return r - l > EPS and u0 + (u1 - u0) * (x - l) / (r - l) or u0 end
  local function V(y) return tp - b > EPS and v0 + (v1 - v0) * (tp - y) / (tp - b) or v0 end
  local A = { x = cl, y = ct, u = U(cl), v = V(ct) }
  local B = { x = cl, y = cb, u = U(cl), v = V(cb) }
  local Cc = { x = cr, y = ct, u = U(cr), v = V(ct) }
  local D = { x = cr, y = cb, u = U(cr), v = V(cb) }
  if screen then
    return self:sq(t, A, B, Cc, D)
  end
  return self:quad(t, A, B, Cc, D)
end

-- turned draws a rectangle hx by hy about x, y on the screen, turned by ang (its art u0 to u1 across, upright).
function runProto:turned(t, x, y, hx, hy, ang, u0, u1)
  local c, s = math.cos(ang), math.sin(ang)
  u0, u1 = u0 or 0, u1 or 1
  local function at(dx, dy, u, v)
    return { x = x + dx * c - dy * s, y = y + dx * s + dy * c, u = u, v = v }
  end
  return self:sq(t, at(-hx, hy, u0, 0), at(-hx, -hy, u0, 1), at(hx, hy, u1, 0), at(hx, -hy, u1, 1))
end

-- sprite draws art lit on the screen at an unmirrored place, turned by an unmirrored angle (its turn mirrored with
-- the place, its art never).
function runProto:sprite(t, x, y, hx, hy, ang, u0, u1)
  return self:turned(t, self:screenX(x), y, hx, hy, self.mirrored and -ang or ang, u0, u1)
end

function runProto:roomBox(screen)
  if screen then
    return { self.sxl, self.sxr, self.yb, self.yt }
  end
  return { self.xl, self.xr, self.yb, self.yt }
end

-- walls returns how far the room reaches from x, y to its left, right, top and bottom, less pad (never below nothing).
function runProto:walls(x, y, pad)
  pad = pad or 0
  return math.max(x - self.xl - pad, 0), math.max(self.xr - x - pad, 0), math.max(self.yt - y - pad, 0),
    math.max(y - self.yb - pad, 0)
end

-- reach returns how far the room reaches from x, y along the angle a, less pad.
function runProto:reach(x, y, a, pad)
  local l, r, tp, b = self:walls(x, y, pad)
  local c, s = math.cos(a), math.sin(a)
  local most = math.huge
  if c > 1e-9 then most = math.min(most, r / c) elseif c < -1e-9 then most = math.min(most, l / -c) end
  if s > 1e-9 then most = math.min(most, tp / s) elseif s < -1e-9 then most = math.min(most, b / -s) end
  return most == math.huge and 0 or most
end

-- grid returns the body cut into cols by rows cells: its vertices and cells { i, j, v } (v its corners UL, LL, UR, LR,
-- carrying the art where it lies).
function runProto:grid(cols, rows, tile)
  local cw, ch = self.w / cols, self.h / rows
  local xs, ys, verts = {}, {}, {}
  for i = 0, cols do xs[i] = i == cols and self.right or self.bodyLeft + i * cw end
  for j = 0, rows do ys[j] = j == rows and self.bottom or self.bodyTop - j * ch end
  for j = 0, rows do
    verts[j] = {}
    for i = 0, cols do
      local u, v = self:art(xs[i], ys[j], tile)
      verts[j][i] = { x = xs[i], y = ys[j], u = u, v = v }
    end
  end
  local cells = {}
  for j = 1, rows do
    for i = 1, cols do
      table.insert(cells, { i = i, j = j, v = { verts[j - 1][i - 1], verts[j][i - 1], verts[j - 1][i], verts[j][i] } })
    end
  end
  return { cells = cells, cols = cols, rows = rows, xs = xs, ys = ys, verts = verts }
end

-- lattice returns the rows a body cut into cols columns takes, about as tall as a column is wide, at most most cells.
function runProto:lattice(cols, most)
  if self.w > 0 and self.h > 0 then
    return cols, clamp(math.floor(self.h / (self.w / cols) + 0.5), 1, math.floor(most / cols))
  end
  return 1, 1
end

-- ===== The frame =====

-- frameOf lays a frame out at rest (Zephyr's): its rect (l, r, t, b), its bands (bl, br, bt, bb), its slices' texture
-- coordinates. Without a Chrome, the body's rect with no bands.
function runProto:frameOf(F)
  local s = self.s
  local R = { l = self.bodyLeft, r = self.right, t = self.bodyTop, b = self.bottom, bl = 0, br = 0, bt = 0, bb = 0 }
  if F ~= nil then
    local B = (self.small and F.Small or F.Full) or F.Full or F.Small or {}
    local function band(side)
      local b = B[side]
      if type(b) ~= "table" then return 0, 0 end
      return b.Out * s, b.Width * s
    end
    local oi, wi = band("Inner")
    local oo, wo = band("Outer")
    local ot, wt = band("Top")
    local ob, wb = band("Bottom")
    R.l, R.r, R.t, R.b = self.bodyLeft - oi, self.right + oo, self.bodyTop + ot, self.bottom - ob
    if R.r < R.l then R.l, R.r = (R.l + R.r) / 2, (R.l + R.r) / 2 end
    if R.t < R.b then R.t, R.b = (R.t + R.b) / 2, (R.t + R.b) / 2 end
    local kx = (wi + wo > R.r - R.l and wi + wo > 0) and (R.r - R.l) / (wi + wo) or 1
    local ky = (wt + wb > R.t - R.b and wt + wb > 0) and (R.t - R.b) / (wt + wb) or 1
    R.bl, R.br, R.bt, R.bb = wi * kx, wo * kx, wt * ky, wb * ky
    local cv = F.Canvas or tempest.DEFAULT_CANVAS
    R.slice = F.Slice
    R.sl, R.sr, R.st, R.sb = F.Slice[1] / cv, F.Slice[2] / cv, F.Slice[3] / cv, F.Slice[4] / cv
    R.flip = self.mirrored and F.Mirror == false
    -- (a band's middle drawn from Along of its slice, as the rest ornaments crop and stretch it; else all of it)
    local A = F.Along
    R.ua, R.ub = A and A[1] or R.sl, A and A[2] or 1 - R.sr
    R.va, R.vb = A and A[1] or R.st, A and A[2] or 1 - R.sb
  end
  return R
end

local function sliceU(R, x)
  local bl, br = R.bl, R.br
  local a, b = R.l + bl, R.r - br
  local u
  if x < a and bl > 0 then
    u = (x - R.l) / bl * R.sl
  elseif x > b and br > 0 then
    u = 1 - R.sr + (x - b) / br * R.sr
  elseif b - a > 0 then
    u = lerp(R.ua, R.ub, clamp((x - a) / (b - a), 0, 1))
  else
    u = R.sl
  end
  return R.flip and 1 - u or u
end

local function sliceV(R, y)
  local bt, bb = R.bt, R.bb
  local a, b = R.t - bt, R.b + bb
  if y > a and bt > 0 then
    return (R.t - y) / bt * R.st
  elseif y < b and bb > 0 then
    return 1 - R.sb + (b - y) / bb * R.sb
  elseif a - b > 0 then
    return lerp(R.va, R.vb, clamp((a - y) / (a - b), 0, 1))
  end
  return R.st
end

-- piece makes a part of the sheet or the frame from its rest rectangle (unmirrored), cut to the room with its art cut
-- to match (by uv(x, y)), with its corners about its middle; off when the room leaves nothing of it.
function runProto:piece(l, r, b, tp, uv, kind)
  local box = self:roomBox(false)
  local cl, cr = clamp(l, box[1], box[2]), clamp(r, box[1], box[2])
  local cb, ct = clamp(b, box[3], box[4]), clamp(tp, box[3], box[4])
  local p = { kind = kind, x0 = (cl + cr) / 2, y0 = (cb + ct) / 2, hx = (cr - cl) / 2, hy = (ct - cb) / 2,
    off = cr - cl <= EPS or ct - cb <= EPS }
  p.rest = {}
  for k, c in ipairs({ { cl, ct }, { cl, cb }, { cr, ct }, { cr, cb } }) do
    local u, v = uv(c[1], c[2])
    p.rest[k] = { x = c[1], y = c[2], u = u, v = v }
  end
  p.lx = { cl - p.x0, cl - p.x0, cr - p.x0, cr - p.x0 }
  p.ly = { ct - p.y0, cb - p.y0, ct - p.y0, cb - p.y0 }
  p.hd = hyp(p.hx, p.hy)
  return p
end

-- bandPieces cuts a frame into its corners and its bands in pieces about BAND_SEG long (at most MAX_BAND), each its
-- art where it lies at rest; each says where along the frame's path (from its outer top corner, the wind's way) it
-- lies: its side and how far along it.
function runProto:bandPieces(R)
  local out = {}
  local function uv(x, y) return sliceU(R, x), sliceV(R, y) end
  local X = { R.l, R.l + R.bl, R.r - R.br, R.r }
  local Y = { R.t, R.t - R.bt, R.b + R.bb, R.b }
  local lens = { top = X[3] - X[2], inner = Y[2] - Y[3], bottom = X[3] - X[2], outer = Y[2] - Y[3] }
  local has = { top = R.bt > EPS, inner = R.bl > EPS, bottom = R.bb > EPS, outer = R.br > EPS }
  local total = 0
  for k, v in pairs(lens) do if has[k] then total = total + math.max(v, 0) end end
  local seg = math.max(tempest.BAND_SEG * self.s, total / (tempest.MAX_BAND - 4), EPS)
  local function cut(len) return math.max(1, math.ceil(len / seg - 1e-9)) end
  local function addPiece(l, r, b, tp, side)
    if r - l > EPS and tp - b > EPS then
      local p = self:piece(l, r, b, tp, uv, "frame")
      p.side = side
      table.insert(out, p)
    end
  end
  -- The corners.
  addPiece(X[3], X[4], Y[2], Y[1], "TOPOUTER")
  addPiece(X[1], X[2], Y[2], Y[1], "TOPINNER")
  addPiece(X[1], X[2], Y[4], Y[3], "BOTTOMINNER")
  addPiece(X[3], X[4], Y[4], Y[3], "BOTTOMOUTER")
  if has.top then
    local n = cut(lens.top)
    for k = 1, n do addPiece(lerp(X[2], X[3], (k - 1) / n), lerp(X[2], X[3], k / n), Y[2], Y[1], "top") end
  end
  if has.inner then
    local n = cut(lens.inner)
    for k = 1, n do addPiece(X[1], X[2], lerp(Y[2], Y[3], k / n), lerp(Y[2], Y[3], (k - 1) / n), "inner") end
  end
  if has.bottom then
    local n = cut(lens.bottom)
    for k = 1, n do addPiece(lerp(X[2], X[3], (k - 1) / n), lerp(X[2], X[3], k / n), Y[4], Y[3], "bottom") end
  end
  if has.outer then
    local n = cut(lens.outer)
    for k = 1, n do addPiece(X[3], X[4], lerp(Y[2], Y[3], k / n), lerp(Y[2], Y[3], (k - 1) / n), "outer") end
  end
  return out
end

-- spansOf lays out the frame's spans where the rest ornaments put them (BetterBags next/ornaments.lua: INNER or OUTER a
-- span down that side, Width wide, Start from the top and End from the bottom, X toward the body's middle; TOP or
-- BOTTOM along that edge, Height tall, Start from the inner end and End from the outer, Y down; its art repeating every
-- Tile along it from its inner end or its top, REPEAT along), each cut into pieces (at most MAX_SPAN in all).
function runProto:spansOf(F)
  local out = {}
  local Sp = F and F.Spans
  if Sp == nil then
    return out
  end
  local list = (self.small and Sp.Small or Sp.Full) or Sp.Full or Sp.Small or {}
  local s = self.s
  local lay = {}
  local total = 0
  for _, p in ipairs(list) do
    local across = p.Point == "TOP" or p.Point == "BOTTOM"
    local l, r, b, tp
    local start, finish = (p.Start or 0) * s, (p.End or 0) * s
    if across then
      local h = (p.Height or 0) * s
      l, r = self.bodyLeft + start, self.right - finish
      tp = p.Point == "TOP" and self.bodyTop - (p.Y or 0) * s or self.bottom + h - (p.Y or 0) * s
      b = tp - h
    else
      local w = (p.Width or 0) * s
      l = p.Point == "INNER" and self.bodyLeft + (p.X or 0) * s or self.right - (p.X or 0) * s - w
      r = l + w
      tp, b = self.bodyTop - start, self.bottom + finish
    end
    if r - l > EPS and tp - b > EPS then
      table.insert(lay, { spec = p, across = across, l = l, r = r, b = b, t = tp })
      total = total + (across and r - l or tp - b)
    end
  end
  local seg = math.max(tempest.BAND_SEG * s, total / math.max(tempest.MAX_SPAN - #lay, 1), EPS)
  for _, q in ipairs(lay) do
    local p = q.spec
    local tile = (p.Tile or 0) * s
    local len = q.across and q.r - q.l or q.t - q.b
    local n = math.min(math.max(1, math.ceil(len / seg - 1e-9)), tempest.MAX_SPAN - #out)
    local function uv(x, y)
      local fx = q.r - q.l > EPS and (x - q.l) / (q.r - q.l) or 0
      local fy = q.t - q.b > EPS and (q.t - y) / (q.t - q.b) or 0
      if q.across then
        return tile > EPS and (x - q.l) / tile or fx, fy
      end
      return fx, tile > EPS and (q.t - y) / tile or fy
    end
    for k = 1, n do
      local piece
      if q.across then
        piece = self:piece(lerp(q.l, q.r, (k - 1) / n), lerp(q.l, q.r, k / n), q.b, q.t, uv, "span")
      else
        piece = self:piece(q.l, q.r, lerp(q.t, q.b, k / n), lerp(q.t, q.b, (k - 1) / n), uv, "span")
      end
      piece.spec, piece.side = p, p.Point:lower()
      table.insert(out, piece)
    end
  end
  return out
end

-- studsOf lays out the frame's rest pieces where the rest ornaments put them (BetterBags next/ornaments.lua: a corner
-- piece Width x Height by its own corner, X toward the body's middle, Y down), as pieces.
function runProto:studsOf(F)
  local out = {}
  local St = F and F.Studs
  if St == nil then
    return out
  end
  local list = (self.small and St.Small or St.Full) or St.Full or St.Small or {}
  local s = self.s
  for _, p in ipairs(list) do
    local inner, top = p.Point:find("INNER") ~= nil, p.Point:find("TOP") == 1
    local w, h = p.Width * s, p.Height * s
    local l = inner and self.bodyLeft + p.X * s or self.right - p.X * s - w
    local b = top and self.bodyTop - p.Y * s - h or self.bottom - p.Y * s
    local u0, u1 = 0, 1
    if self.mirrored and p.Mirror == false then u0, u1 = 1, 0 end
    local q = self:piece(l, l + w, b, b + h, function(x, y)
      return w > EPS and lerp(u0, u1, (x - l) / w) or u0, h > EPS and (b + h - y) / h or 0
    end, "stud")
    q.spec = p
    table.insert(out, q)
  end
  return out
end

-- crestOf lays a crest out where it rests (Zephyr's): its size, its middle (unmirrored, x; on the screen, sx), its base
-- line, whether its art flips.
function runProto:crestOf(Cr)
  local size = Cr.Size * self.s
  local place = (self.small and Cr.Small or Cr.Full) or Cr.Full or Cr.Small
  local x = place.X and self.bodyLeft + place.X * self.s or self.cx
  return { size = size, x = x, sx = self:screenX(x), base = self.bodyTop + place.Y * self.s,
    flip = self.mirrored and Cr.Mirror ~= false }
end

-- ===== Depth and light =====

-- corners returns a piece's four corners (UL, LL, UR, LR, unmirrored) about x, y, turned psi in its plane, then
-- tumbled phi about the axis beta (across its plane) in perspective, scaled m: with its art where it rests.
local function corners(p, x, y, psi, phi, beta, m)
  local cp, sp = math.cos(psi), math.sin(psi)
  local cb, sb = math.cos(beta), math.sin(beta)
  local cf, sf = math.cos(phi), math.sin(phi)
  local F = tempest.PERSP * math.max(p.hd, EPS)
  local out = {}
  for k = 1, 4 do
    local lx, ly = p.lx[k], p.ly[k]
    local x1, y1 = lx * cp - ly * sp, lx * sp + ly * cp
    local a, b = x1 * cb + y1 * sb, -x1 * sb + y1 * cb
    local z = b * sf
    local b2 = b * cf
    local k2 = F / (F - z) * m
    local r = p.rest[k]
    out[k] = { x = x + (a * cb - b2 * sb) * k2, y = y + (a * sb + b2 * cb) * k2, u = r.u, v = r.v }
  end
  return out
end

-- normal returns a piece's normal on the screen (x right, y up, toward the viewer) tumbled phi about beta (mirrored on
-- the left: the light never is), and its light: the part of it facing the viewer lit from the top left, never above its
-- rest, darkening toward nothing seen edge on.
function runProto:normal(phi, beta)
  local sf = math.sin(phi)
  local n = { math.sin(beta) * sf, -math.cos(beta) * sf, math.cos(phi) }
  if self.mirrored then n[1] = -n[1] end
  local Lt = tempest.LIGHT
  local seen = n[3] >= 0 and 1 or -1
  local dot = seen * (n[1] * Lt[1] + n[2] * Lt[2] + n[3] * Lt[3])
  local f = clamp(dot / Lt[3], 0, 1) * math.min(1, tempest.EDGE_DARK * math.abs(n[3]))
  -- (the normal of the side seen)
  return { seen * n[1], seen * n[2], seen * n[3] }, tempest.LIGHT_FLOOR + (1 - tempest.LIGHT_FLOOR) * f
end

-- inside returns whether corners lie in the room shrunk by slack.
function runProto:inside(cs, slack)
  for k = 1, 4 do
    local c = cs[k]
    if c.x < self.xl + slack - EPS or c.x > self.xr - slack + EPS or c.y < self.yb + slack - EPS
      or c.y > self.yt - slack + EPS then
      return false
    end
  end
  return true
end

-- ===== Paths =====

-- A path is a dense line of points with their distances along it; at(d) and dir(d, h) read it.
local function pathOf(pts)
  local cum, len = { 0 }, 0
  for i = 2, #pts do
    len = len + hyp(pts[i][1] - pts[i - 1][1], pts[i][2] - pts[i - 1][2])
    cum[i] = len
  end
  return { pts = pts, cum = cum, len = len }
end

local function pathAt(P, d)
  local pts, cum = P.pts, P.cum
  local n = #pts
  if n == 1 or d <= 0 then return pts[1][1], pts[1][2] end
  if d >= P.len then return pts[n][1], pts[n][2] end
  local lo, hi = 1, n
  while hi - lo > 1 do
    local mid = math.floor((lo + hi) / 2)
    if cum[mid] <= d then lo = mid else hi = mid end
  end
  local seg = cum[hi] - cum[lo]
  local f = seg > 0 and (d - cum[lo]) / seg or 0
  return lerp(pts[lo][1], pts[hi][1], f), lerp(pts[lo][2], pts[hi][2], f)
end

local function pathDir(P, d, h)
  local x0, y0 = pathAt(P, d - h)
  local x1, y1 = pathAt(P, d + h)
  local l = hyp(x1 - x0, y1 - y0)
  if l <= EPS then return 1, 0 end
  return (x1 - x0) / l, (y1 - y0) / l
end

-- tightest returns the least radius a path turns on (its points three by three).
local function tightest(P)
  local most = math.huge
  local pts = P.pts
  for i = 2, #pts - 1 do
    local a, b, c = pts[i - 1], pts[i], pts[i + 1]
    local A, B, C = hyp(b[1] - c[1], b[2] - c[2]), hyp(a[1] - c[1], a[2] - c[2]), hyp(a[1] - b[1], a[2] - b[2])
    local area2 = math.abs((b[1] - a[1]) * (c[2] - a[2]) - (b[2] - a[2]) * (c[1] - a[1]))
    if area2 > 1e-9 then most = math.min(most, A * B * C / (2 * area2)) end
  end
  return most
end

-- emergence returns, for a ribbon of n segments whose head runs at head(t) (never back) from t0 to t1, when each
-- segment first has a length (the head past its share of the tail): it fades in by time from then, never at once.
local function emergence(n, tail, head, t0, t1)
  local out = {}
  for j = 1, n do
    local need = tail * (1 - j / n)
    if head(t0) > need then
      out[j] = t0
    elseif head(t1) <= need then
      out[j] = math.huge
    else
      local lo, hi = t0, t1
      for _ = 1, 30 do
        local mid = (lo + hi) / 2
        if head(mid) > need then hi = mid else lo = mid end
      end
      out[j] = lo
    end
  end
  return out
end

-- ribbon draws a strip of quads sharing their corners along a path: its head at head, tail behind it, width across, its
-- art from u 0 at the tail to 1 at the head; each segment at a, faded in over FADE_TIME from when it emerges (at t).
function runProto:ribbon(segs, P, head, tail, width, color, a, emerge, t)
  local n = #segs
  local from = head - tail
  local hw = width / 2
  local prev
  for j = 0, n do
    local d = clamp(from + tail * j / n, 0, P.len)
    local x, y = pathAt(P, d)
    local tx, ty = pathDir(P, d, math.max(hw, EPS))
    local nx, ny = -ty, tx
    local u = tail > EPS and (d - from) / tail or j / n
    local here = { d = d, a = { x = x + nx * hw, y = y + ny * hw, u = u, v = 0 },
      b = { x = x - nx * hw, y = y - ny * hw, u = u, v = 1 } }
    if j > 0 then
      local sa = math.min(a, ramp(emerge[j], emerge[j] + tempest.FADE_TIME, t))
      local tex = segs[j]
      if sa <= 0 or d - prev.d <= EPS then
        tex:Hide()
      else
        self:quad(tex, prev.a, prev.b, here.a, here.b)
        self:tint(tex, color, sa)
      end
    end
    prev = here
  end
end

-- ===== The open =====

function runProto:awayAt(t)
  if self.away[1] == math.huge then
    return 1
  end
  return 1 - ramp(self.away[1], self.away[2], t)
end

function runProto:beginOpen()
  local O = self.timing
  -- (one rotation for the whole theme: the frame's current's, clockwise as drawn for a panel on the right)
  self.spin = -1
  self.reveal = { O.Reveal[1], O.Reveal[2] }
  self.away = O.Away and { O.Away[1], O.Away[2] } or { math.huge, math.huge }
  if O.Gust then self:planGusts(O.Gust) end
  if O.Pieces then self:planCells(O.Pieces) end
  if O.Feathers then self:planWhirl(O.Feathers, self.feathers, OPEN_LAYERS.feather, false) end
  if O.Wisps then self:planWhirl(O.Wisps, self.wisps, OPEN_LAYERS.wisp, true) end
  self.frameRect = self:frameOf(O.Chrome)
  if O.Chrome and O.Pieces then
    self:planChrome(O.Chrome)
    if O.Flares then self:planFlares(O.Flares) end
  end
  if O.Crest and O.Pieces then self:planCrest(O.Crest) end
end

-- ===== The gust =====

function runProto:planGusts(G)
  local T = G.Time
  local FT = tempest.FADE_TIME
  local L, R, Tp, B = self:walls(self.cx, self.cy, 0)
  local least = math.min(L, R, Tp, B)
  local width = math.min(G.Width * self.s, 0.8 * least)
  local hw = width / 2
  L, R, Tp, B = math.max(L - hw, 0), math.max(R - hw, 0), math.max(Tp - hw, 0), math.max(B - hw, 0)
  local n = G.Count
  local base = self.source > 0 and 0 or math.pi
  for k = 1, n do
    local g = { segs = {}, from = T[1] + 0.05 * (k - 1) * span(T) / math.max(n, 1) }
    local a0 = base + (k - (n + 1) / 2) * 0.55 * self.spin
    local r0, r1 = 1 - 0.1 * (k - 1), 0.18 + 0.06 * tempest.Random()
    local turns = (G.Turns or 1) * (0.85 + 0.3 * tempest.Random())
    local scale = 1
    local dur = math.max(T[2] - g.from, EPS)
    local P, w
    for pass = 1, 14 do
      local pts = {}
      for i = 0, tempest.GUST_POINTS do
        local u = i / tempest.GUST_POINTS
        local rho = lerp(r0, r1, u) * scale
        local a = a0 + self.spin * 2 * math.pi * turns * u
        local c, s = math.cos(a), math.sin(a)
        pts[i + 1] = { self.cx + rho * c * (c < 0 and L or R), self.cy + rho * s * (s > 0 and Tp or B) }
      end
      P = pathOf(pts)
      local bend = tightest(P)
      w = math.min(width, bend)
      local speed = 1.5 * P.len / dur * (1 + (bend < math.huge and w / (2 * bend) or 0))
      if speed <= self.vmax or pass == 14 then
        if pass == 14 and speed > self.vmax then scale = 0 end
        if scale == 0 then
          P = pathOf({ { self.cx, self.cy } })
        end
        break
      end
      local cut = math.max(0.3, math.min(0.9, self.vmax / speed))
      scale, turns = scale * cut, turns * math.sqrt(cut)
    end
    -- (a gust in a room too small to curl in draws nothing)
    if w < 2 * self.s then
      P, w = pathOf({ { self.cx, self.cy } }), 0
    end
    g.path, g.width = P, w
    -- (each segment no longer than the tightest bend, so no quad of it folds over)
    g.tail = math.min((G.Length or 0.4) * P.len, 1.2 * tempest.GUST_SEGS * tightest(P))
    g.fade = math.max(FT, tempest.GUST_FADE * span(T))
    local len = P.len
    g.emerge = emergence(tempest.GUST_SEGS, g.tail, function(x) return smoothstep(g.from, T[2], x) * len end, g.from,
      T[2])
    for j = 1, tempest.GUST_SEGS do
      local t = self:take(OPEN_LAYERS.gust)
      g.color = self:paint(t, G, "ADD")
      g.segs[j] = t
    end
    self.gusts[k] = g
  end
end

-- gustPoint returns where on its path a gust's head is s of the way along it (unmirrored).
function runProto:gustPoint(g, s)
  return pathAt(g.path, s * g.path.len)
end

function runProto:gustAt(g, t)
  local T = self.timing.Gust.Time
  -- (lit from its start by its segments emerging, each over FADE_TIME)
  local a = 1 - ramp(T[2] - g.fade, T[2], t)
  return smoothstep(g.from, T[2], t) * g.path.len, a
end

function runProto:drawGusts(t)
  for _, g in ipairs(self.gusts) do
    local head, a = self:gustAt(g, t)
    self:ribbon(g.segs, g.path, head, g.tail, g.width, g.color, a, g.emerge, t)
  end
end

-- ===== The cells =====

-- flightAt returns a flight's centre (unmirrored), its turn and its flip e of the way in.
local function flightAt(c, e)
  if e >= 1 then
    return c.restX, c.restY, 0, 0
  end
  local r = lerp(c.r0, c.ri, e)
  local a = lerp(c.a0, c.ai, e)
  return c.cx + r * math.cos(a), c.cy + r * math.sin(a), c.psi * (1 - e), c.phi * (1 - e)
end

function runProto:planCells(P)
  local cols, rows = self:lattice(P.Columns, tempest.MAX_CELLS)
  local lattice = self:grid(cols, rows, P.Tile)
  local T = P.Time
  local stagger = math.min(P.Stagger or 0, math.max(span(T) - tempest.PANEL_FADE, 0))
  local flight = span(T) - stagger
  local turnMost = math.min(P.Turns or 0, tempest.TURN_MOST)
  local xs = {}
  for _, cell in ipairs(lattice.cells) do
    local v = cell.v
    local c = self:piece(v[1].x, v[3].x, v[2].y, v[1].y, function(x, y) return self:art(x, y, P.Tile) end, "cell")
    c.texture = self:take(OPEN_LAYERS.cell)
    c.color = self:paint(c.texture, P, "BLEND", nil, nil, "REPEAT", "REPEAT")
    c.restX, c.restY, c.cx, c.cy = c.x0, c.y0, self.cx, self.cy
    table.insert(self.cells, c)
    table.insert(xs, c.x0)
  end
  local lo, hi = math.huge, -math.huge
  for _, x in ipairs(xs) do lo, hi = math.min(lo, x), math.max(hi, x) end
  for _, c in ipairs(self.cells) do
    -- (the wind reaches the cells on its side first)
    local down = hi - lo > EPS and (self.source > 0 and (hi - c.x0) or (c.x0 - lo)) / (hi - lo) or 0
    local lag = stagger * clamp(0.8 * down + 0.2 * tempest.Random(), 0, 1)
    c.from, c.land = T[1] + lag, T[1] + lag + flight
    c.fade = math.max(tempest.FADE_TIME, tempest.CELL_FADE * flight)
    local dx, dy = c.x0 - self.cx, c.y0 - self.cy
    c.ri = hyp(dx, dy)
    local ai = c.ri > EPS and math.atan2(dy, dx) or 2 * math.pi * tempest.Random()
    -- Its start: of a few ways at most TURN_MOST behind its place, the one with the most room.
    local best, bestRoom = 0, -1
    for k = 0, 4 do
      local back = turnMost * 2 * math.pi * (0.35 + 0.65 * k / 4)
      local room = self:reach(self.cx, self.cy, ai - self.spin * back, c.hd) * (0.5 + tempest.Random())
      if room > bestRoom then best, bestRoom = back, room end
    end
    local radius = (P.Radius or 0) * (0.85 + 0.3 * tempest.Random())
    local spin = math.rad(P.Spin or 0) * (0.7 + 0.6 * tempest.Random())
    local flip = math.min(math.rad(P.Flip or 0) * (0.7 + 0.6 * tempest.Random()), tempest.FLIP_MOST * flight / 1.5)
    local beta = math.pi * tempest.Random()
    local flipSign = tempest.Random() < 0.5 and -1 or 1
    local f, g, h = 1, 1, 1
    for pass = 1, 8 do
      if pass >= 7 then f, g, h = 0, 0, 0 end
      c.ai = ai
      c.a0 = ai - self.spin * best * g
      c.r0 = lerp(c.ri, math.max(c.ri, radius * self:reach(self.cx, self.cy, c.a0, c.hd)), f)
      -- (at last, one the room's edge holds flies straight out from nearer the middle, upright; else it fades in place)
      if pass == 7 then c.r0 = (1 - 0.6 * math.min(radius, 1)) * c.ri end
      c.psi, c.phi, c.beta = self.spin * spin * h, flipSign * flip * h, beta
      if pass == 8 or self:flightFits(c) then break end
      -- (it turns and flips less first, so a cell against the screen's edge still flies in upright; then it winds
      -- less, then starts nearer)
      if pass == 1 then h = h * 0.4 elseif pass == 2 then h = 0 elseif pass == 3 then g = g * 0.5 else g, f = g * 0.5,
        f * 0.6 end
    end
  end
end

-- flightFits samples a cell's flight: every corner in the room and within TRAVEL_SPEED.
function runProto:flightFits(c)
  local n = 16
  return self:sweep(c, n, (c.land - c.from) / n, function(k)
    local x, y, psi, phi = flightAt(c, smooth(k / n))
    return x, y, psi, phi, 1
  end) == nil
end

-- sweep samples a piece's path at steps 0 to n, dt apart (at(k) its middle, turn, tumble and scale there): the first
-- step whose corners leave the room or go past TRAVEL_SPEED, else nil. Between samples a corner may stray from its
-- chord by what its turning adds (half its step beyond its middle's) and by how its middle's path bends (half the
-- middle's last change of step): the room is shrunk by that much (a piece sliding straight along the room's edge keeps
-- to it).
local was, now = {}, {}
function runProto:sweep(p, n, dt, at, accel, turning)
  -- (a step's chord under its sampled speed by up to half what its acceleration adds over it)
  local most = self.vmax * dt - 0.5 * (accel or 0) * dt * dt
  -- (where the piece also turns, its middle's chord and the most its turn can add, every corner: the turn's speed in
  -- perspective peaks between samples)
  local mid = turning and self.vmax * dt - turning * dt - 0.5 * (accel or 0) * dt * dt
  local px, py, qx, qy
  local xl, xr, yb, yt = self.xl, self.xr, self.yb, self.yt
  local F = tempest.PERSP * math.max(p.hd, EPS)
  local cb, sb = math.cos(p.beta or 0), math.sin(p.beta or 0)
  for k = 0, n do
    local x, y, psi, phi, m = at(k)
    local centre, bend = 0, 0
    if px then
      centre = math.sqrt((x - px) ^ 2 + (y - py) ^ 2)
      if mid and centre > mid then
        return k
      end
      -- (its bend across its way: a piece speeding up along a straight line strays from it nowhere)
      if qx and centre > EPS then
        bend = math.abs((x - 2 * px + qx) * (y - py) - (y - 2 * py + qy) * (x - px)) / centre
      end
    end
    qx, qy, px, py = px, py, x, y
    local cp, sp = math.cos(psi), math.sin(psi)
    local cf, sf = math.cos(phi), math.sin(phi)
    local step = 0
    for j = 1, 4 do
      local lx, ly = p.lx[j], p.ly[j]
      local x1, y1 = lx * cp - ly * sp, lx * sp + ly * cp
      local a, b = x1 * cb + y1 * sb, -x1 * sb + y1 * cb
      local k2 = F / (F - b * sf) * m
      local b2 = b * cf
      local X, Y = x + (a * cb - b2 * sb) * k2, y + (a * sb + b2 * cb) * k2
      now[2 * j - 1], now[2 * j] = X, Y
      if k > 0 then
        local dx, dy = X - was[2 * j - 1], Y - was[2 * j]
        local d = math.sqrt(dx * dx + dy * dy)
        if d > step then step = d end
      end
    end
    if step > most then
      return k
    end
    local slack = 0.5 * math.max(step - centre, 0) + 0.5 * bend
    for j = 1, 4 do
      local X, Y = now[2 * j - 1], now[2 * j]
      if X < xl + slack - EPS or X > xr - slack + EPS or Y < yb + slack - EPS or Y > yt - slack + EPS then
        return k
      end
    end
    was, now = now, was
  end
  return nil
end

-- cellAt returns a cell's centre (unmirrored), its strength, turn and flip at t.
function runProto:cellAt(c, t)
  local e = smoothstep(c.from, c.land, t)
  local x, y, psi, phi = flightAt(c, e)
  return x, y, math.min(ramp(c.from, c.from + c.fade, t), self:awayAt(t)), psi, phi
end

function runProto:drawCells(t)
  for _, c in ipairs(self.cells) do
    local x, y, a, psi, phi = self:cellAt(c, t)
    if a <= 0 or c.off then
      c.texture:Hide()
    else
      local cs = corners(c, x, y, psi, phi, c.beta, 1)
      self:quad(c.texture, cs[1], cs[2], cs[3], cs[4])
      local _, light = self:normal(phi, c.beta)
      self:tint(c.texture, c.color, a, light)
    end
  end
end

-- ===== Feathers and wisps =====

function runProto:planWhirl(W, list, sublevel, wisp)
  local n = W.Count
  local T = W.Time
  local s = self.s
  for k = 1, n do
    local p = { life = math.min(lifeOf(W.Life), span(T)), wisp = wisp }
    p.born = n > 1 and T[1] + (span(T) - p.life) * (k - 1) / (n - 1) or T[1]
    p.born = math.min(p.born + 0.1 * (span(T) - p.life) / n * tempest.Random(), T[2] - p.life)
    local size = W.Size * s
    p.hx, p.hy = wisp and size / 2 or size / 4, wisp and size / 4 or size / 2
    local grow = wisp and 1.25 or 1
    -- (it fits in the room turned any way at its largest)
    local pad = hyp(p.hx, p.hy) * grow
    local L, R, Tp, B = self:walls(self.cx, self.cy, pad)
    local least = math.min(self:walls(self.cx, self.cy, 0))
    if pad > least then
      local k2 = least / math.max(pad, EPS)
      p.hx, p.hy, pad = p.hx * k2, p.hy * k2, least
      L, R, Tp, B = self:walls(self.cx, self.cy, pad)
    end
    p.L, p.R, p.T, p.B = L, R, Tp, B
    p.a0 = 2 * math.pi * tempest.Random()
    p.r0, p.r1 = 0.85 + 0.15 * tempest.Random(), 0.12 + 0.12 * tempest.Random()
    p.turns = (W.Turns or 0) * (0.8 + 0.4 * tempest.Random())
    p.tilt = 2 * math.pi * tempest.Random()
    p.fade = math.max(tempest.FADE_TIME, tempest.WHIRL_FADE * p.life)
    -- Within TRAVEL_SPEED: its path's speed and its corners' turn together.
    for _ = 1, 14 do
      local fast = 0
      local px, py
      for i = 0, 24 do
        local x, y = self:whirlPlace(p, i / 24)
        if px then fast = math.max(fast, hyp(x - px, y - py) * 24 / p.life) end
        px, py = x, y
      end
      local spinning = (wisp and 0.3 or 1) * 2 * math.pi * p.turns / p.life
      fast = fast + spinning * pad + (grow - 1) * pad / p.life
      if fast <= self.vmax then break end
      p.r0, p.turns = math.max(p.r1, p.r0 * 0.8), p.turns * 0.8
    end
    p.texture = self:take(sublevel)
    p.color = self:paint(p.texture, W, "BLEND")
    table.insert(list, p)
  end
end

function runProto:whirlPlace(p, u)
  local r = lerp(p.r0, p.r1, u)
  local a = p.a0 + self.spin * 2 * math.pi * p.turns * u
  local c, s = math.cos(a), math.sin(a)
  return self.cx + r * c * (c < 0 and p.L or p.R), self.cy + r * s * (s > 0 and p.T or p.B), a
end

-- whirlAt returns a feather's or a wisp's centre (unmirrored), its strength, its turn and its swell at t.
function runProto:whirlAt(p, t)
  local u = clamp((t - p.born) / p.life, 0, 1)
  local x, y, a = self:whirlPlace(p, u)
  local alpha = math.min(ramp(p.born, p.born + tempest.FADE_TIME, t), 1 - ramp(p.born + p.life - p.fade,
    p.born + p.life, t))
  local turn = p.wisp and 0.3 * (a - p.a0) + p.tilt or a + self.spin * math.pi / 2 + p.tilt
  return x, y, alpha, turn, p.wisp and lerp(1, 1.25, u) or 1
end

function runProto:drawWhirl(list, t)
  for _, p in ipairs(list) do
    local x, y, a, turn, swell = self:whirlAt(p, t)
    if a <= 0 then
      p.texture:Hide()
    else
      self:sprite(p.texture, x, y, p.hx * swell, p.hy * swell, turn)
      self:tint(p.texture, p.color, a)
    end
  end
end

-- ===== The frame and its light =====

-- framePath returns the frame's bands' middle lines as a path the way its current flows (down the outer side, along the
-- bottom toward the inner side, up it, along the top toward the outer side: once round from the outer top corner; from
-- the bottom's outer end on a frame with no outer band, a full bag's), rounded at its corners.
function runProto:framePath(R, width)
  local xo = R.br > EPS and R.r - R.br / 2 or R.r
  local xi = R.bl > EPS and R.l + R.bl / 2 or R.l
  local yt = R.bt > EPS and R.t - R.bt / 2 or R.t
  local yb = R.bb > EPS and R.b + R.bb / 2 or R.b
  local knots = {}
  local legs = { { R.br, { xo, yt }, { xo, yb } }, { R.bb, { xo, yb }, { xi, yb } }, { R.bl, { xi, yb }, { xi, yt } },
    { R.bt, { xi, yt }, { xo, yt } } }
  for _, leg in ipairs(legs) do
    if leg[1] > EPS then
      local last = knots[#knots]
      if last == nil or hyp(last[1] - leg[2][1], last[2] - leg[2][2]) > EPS then table.insert(knots, leg[2]) end
      table.insert(knots, leg[3])
    end
  end
  if #knots < 2 then
    return pathOf({ { xo, yt } }), 1
  end
  -- (each corner rounded with a curve of radius about the light's width, no more than half its shorter leg)
  local pts = { knots[1] }
  local bend = math.huge
  for i = 2, #knots do
    local p, q = knots[i - 1], knots[i]
    local r = knots[i + 1]
    if r then
      local l1, l2 = hyp(q[1] - p[1], q[2] - p[2]), hyp(r[1] - q[1], r[2] - q[2])
      local rc = math.min(1.5 * width, l1 / 2, l2 / 2)
      bend = math.min(bend, rc)
      local ax, ay = q[1] - (q[1] - p[1]) / math.max(l1, EPS) * rc, q[2] - (q[2] - p[2]) / math.max(l1, EPS) * rc
      local bx, by = q[1] + (r[1] - q[1]) / math.max(l2, EPS) * rc, q[2] + (r[2] - q[2]) / math.max(l2, EPS) * rc
      for j = 0, 8 do
        local f = j / 8
        local x = (1 - f) * (1 - f) * ax + 2 * f * (1 - f) * q[1] + f * f * bx
        local y = (1 - f) * (1 - f) * ay + 2 * f * (1 - f) * q[2] + f * f * by
        table.insert(pts, { x, y })
      end
    else
      table.insert(pts, q)
    end
  end
  -- (held in the room by half the light's width: a full bag's top band runs past the screen's edge)
  local hw = width / 2
  for _, q in ipairs(pts) do
    q[1] = clamp(q[1], self.xl + hw, math.max(self.xr - hw, self.xl + hw))
    q[2] = clamp(q[2], self.yb + hw, math.max(self.yt - hw, self.yb + hw))
  end
  -- (a frame the room folds flat, its bands closer than two widths of light, has none: it would run back on itself)
  local lo, hi, bo, to = math.huge, -math.huge, math.huge, -math.huge
  for _, q in ipairs(pts) do
    lo, hi, bo, to = math.min(lo, q[1]), math.max(hi, q[1]), math.min(bo, q[2]), math.max(to, q[2])
  end
  if (hi - lo < 2 * width and R.bt + R.bb > EPS) or (to - bo < 2 * width and R.bl + R.br > EPS) then
    return pathOf({ pts[1] }), 1
  end
  return pathOf(pts), bend
end

-- nearest returns how far along a path the point nearest x, y lies.
local function nearest(P, x, y)
  local best, at = math.huge, 0
  local pts, cum = P.pts, P.cum
  for i = 1, #pts - 1 do
    local ax, ay, bx, by = pts[i][1], pts[i][2], pts[i + 1][1], pts[i + 1][2]
    local dx, dy = bx - ax, by - ay
    local l2 = dx * dx + dy * dy
    local f = l2 > 0 and clamp(((x - ax) * dx + (y - ay) * dy) / l2, 0, 1) or 0
    local d = hyp(ax + dx * f - x, ay + dy * f - y)
    if d < best then best, at = d, cum[i] + (cum[i + 1] - cum[i]) * f end
  end
  return at
end

function runProto:planChrome(Ch)
  local R = self.frameRect
  local T = Ch.Time
  local FT = tempest.FADE_TIME
  local width = math.min(Ch.Width * self.s, math.max(math.min(R.bl, R.br, R.bt, R.bb) > 0 and 2 *
    math.max(R.bl, R.bt) or Ch.Width * self.s, EPS))
  local P, bend = self:framePath(R, width)
  -- (held in the room, a frame past the screen's edge may fold its path tighter: its light no wider than the bend, and
  -- none on a frame too small to run round)
  bend = math.min(bend, tightest(P))
  width = math.min(width, bend)
  if width < 2 * self.s then
    P, width, bend = pathOf({ { self.cx, self.cy } }), 0, 1
  end
  self.lightPath, self.lightWidth = P, width
  local travel = math.max(T[2] - FT - T[1], EPS)
  local v = self.vmax / (1 + width / (2 * math.max(bend, EPS)))
  local speed = math.min(P.len / travel, v)
  self.lightSpeed = speed
  self.lightFrom = math.max(P.len - speed * travel, 0)
  self.lightTail = math.min(Ch.Length * self.s, 1.2 * tempest.LIGHT_SEGS * bend)
  self.frame = { pieces = {} }
  local function passAt(d)
    return T[1] + math.max(d - self.lightFrom, 0) / math.max(speed, EPS)
  end
  for _, p in ipairs(self:bandPieces(R)) do
    -- (where the light first reaches it: its middle's place along the path, less half its length)
    local d = math.max(nearest(P, p.x0, p.y0) - math.max(p.hx, p.hy), 0)
    p.d, p.pass, p.x, p.y = d, passAt(d), p.x0, p.y0
    p.texture = self:take(OPEN_LAYERS.frame)
    p.color = self:paint(p.texture, Ch, "BLEND")
    table.insert(self.frame.pieces, p)
  end
  for _, list in ipairs({ { self:spansOf(Ch), OPEN_LAYERS.span, "REPEAT" }, { self:studsOf(Ch), OPEN_LAYERS.stud } }) do
    for _, p in ipairs(list[1]) do
      local d = math.max(nearest(P, p.x0, p.y0) - math.max(p.hx, p.hy), 0)
      p.d, p.pass, p.x, p.y = d, passAt(d), p.x0, p.y0
      p.texture = self:take(p.spec.BlendMode == "ADD" and OPEN_LAYERS.studLight or list[2])
      p.color = self:paint(p.texture, p.spec, "BLEND", nil, nil, list[3], list[3])
      table.insert(self.studs, p)
    end
  end
  self.lightEmerge = emergence(tempest.LIGHT_SEGS, self.lightTail, function(x) return (self:lightAt(x)) end, T[1],
    T[2] - FT)
  for j = 1, tempest.LIGHT_SEGS do
    local t = self:take(OPEN_LAYERS.light)
    self.lightColor = self:paint(t, Ch, "ADD", Ch.Light or Ch.Color, Ch.Glow)
    self.light[j] = t
  end
end

function runProto:lightAt(t)
  local T = self.timing.Chrome.Time
  local FT = tempest.FADE_TIME
  local head = self.lightFrom + self.lightSpeed * clamp(t - T[1], 0, T[2] - FT - T[1])
  return head, math.min(ramp(T[1], T[1] + FT, t), 1 - ramp(T[2] - FT, T[2], t))
end

function runProto:drawChrome(t)
  local away = self:awayAt(t)
  for _, list in ipairs({ self.frame.pieces, self.studs }) do
    for _, p in ipairs(list) do
      local a = math.min(ramp(p.pass, p.pass + tempest.FADE_TIME, t), away)
      if a <= 0 or p.off then
        p.texture:Hide()
      else
        local r = p.rest
        self:quad(p.texture, r[1], r[2], r[3], r[4])
        self:tint(p.texture, p.color, a)
      end
    end
  end
  local head, a = self:lightAt(t)
  self:ribbon(self.light, self.lightPath, head, self.lightTail, self.lightWidth, self.lightColor, a, self.lightEmerge, t)
end

-- ===== The flares =====

function runProto:planFlares(Fl)
  local R = self.frameRect
  local sl = R.slice or { 1, 1, 1, 1 }
  local function k(px, w) return sl[px] > 0 and w / sl[px] or 0 end
  local cvx, cvy = Fl.Center.X, Fl.Center.Y
  local size = Fl.Size * self.s
  local life = lifeMost(Fl.Life)
  local list = {
    { "TOPINNER", R.bl > EPS and R.bt > EPS, R.l + cvx * k(1, R.bl), R.t - cvy * k(3, R.bt) },
    { "TOPOUTER", R.br > EPS and R.bt > EPS, R.r - cvx * k(2, R.br), R.t - cvy * k(3, R.bt) },
    { "BOTTOMINNER", R.bl > EPS and R.bb > EPS, R.l + cvx * k(1, R.bl), R.b + cvy * k(4, R.bb) },
    { "BOTTOMOUTER", R.br > EPS and R.bb > EPS, R.r - cvx * k(2, R.br), R.b + cvy * k(4, R.bb) },
  }
  local box = self:roomBox(false)
  for _, c in ipairs(list) do
    local piece
    for _, p in ipairs(self.frame.pieces) do
      if p.side == c[1] then piece = p end
    end
    -- (a corner piece is there only where both its bands are: its banded corners)
    if piece then
      local f = { corner = c[1], x = c[3], y = c[4], piece = piece, born = piece.pass + tempest.FADE_TIME, life = life,
        half = size / 2, turn = math.pi / 4 * tempest.Random(), flash = self:take(OPEN_LAYERS.flare),
        glint = self:take(OPEN_LAYERS.glint, "OVERLAY") }
      f.flashColor = self:paint(f.flash, Fl, "ADD")
      f.glintColor = self:paint(f.glint, Fl, "ADD", nil, Fl.Glint)
      f.glintHalf = math.min(tempest.GLINT_SIZE * size / 2, math.min(self.roomW, self.roomH) / (2 * math.sqrt(2)))
      -- (drawn about the medallion held in the room: one the screen cuts would hide a flash still small, then show it
      -- at once)
      f.rx, f.ry = clamp(f.x, box[1], box[2]), clamp(f.y, box[3], box[4])
      local spin = f.glintHalf * math.sqrt(2)
      f.turns = f.x - spin >= box[1] - EPS and f.x + spin <= box[2] + EPS and f.y - spin >= box[3] - EPS
        and f.y + spin <= box[4] + EPS
      table.insert(self.flares, f)
    end
  end
end

-- flareAt returns a flare's flash's half size and strength, its glint's half size, turn and strength at t.
function runProto:flareAt(f, t)
  local age = t - f.born
  if age < 0 or age >= f.life then
    return 0, 0, 0, 0, 0
  end
  local FT = tempest.FADE_TIME
  local u = age / f.life
  local away = self:awayAt(t)
  local a = math.min(ramp(f.born, f.born + FT, t), 1 - ramp(f.born + FT, f.born + f.life, t), away)
  local ga = math.min(ramp(f.born, f.born + FT, t), 1 - ramp(f.born + f.life - FT, f.born + f.life, t), away)
  local half = f.half * lerp(tempest.FLARE_GROW[1], tempest.FLARE_GROW[2], u) * math.min(ramp(f.born, f.born + FT, t),
    1 - ramp(f.born + f.life - FT, f.born + f.life, t))
  local gh = f.glintHalf * math.min(ga, 0.25 + 0.75 * math.sin(math.pi * u))
  return half, a, gh, f.turn + tempest.GLINT_SPIN * age, ga
end

function runProto:drawFlares(t)
  local box = self:roomBox(false)
  for _, f in ipairs(self.flares) do
    local half, a, gh, ang, ga = self:flareAt(f, t)
    if a <= 0 or half <= EPS or not self:rect(f.flash, f.rx - half, f.rx + half, f.ry - half, f.ry + half, 0, 1, 0, 1,
      box, false) then
      f.flash:Hide()
    else
      self:tint(f.flash, f.flashColor, a)
    end
    if ga <= 0 or gh <= EPS then
      f.glint:Hide()
    elseif f.turns then
      self:sprite(f.glint, f.x, f.y, gh, gh, ang)
      self:tint(f.glint, f.glintColor, ga)
    elseif self:rect(f.glint, f.rx - gh, f.rx + gh, f.ry - gh, f.ry + gh, 0, 1, 0, 1, box, false) then
      self:tint(f.glint, f.glintColor, ga)
    else
      f.glint:Hide()
    end
  end
end

-- ===== The crest =====

-- arcOf returns a true arc from S to P of sweep radians bulging toward side (Zephyr's).
local function arcOf(S, P, sweep, side)
  local dx, dy = P.x - S.x, P.y - S.y
  local d = hyp(dx, dy)
  if d <= EPS or sweep <= 1e-4 then
    return { straight = true, sx = S.x, sy = S.y, px = P.x, py = P.y }
  end
  local nx, ny = -dy / d, dx / d
  if ny * side < 0 or (math.abs(ny) <= EPS and nx < 0) then nx, ny = -nx, -ny end
  local r = d / (2 * math.sin(sweep / 2))
  local mx, my = (S.x + P.x) / 2, (S.y + P.y) / 2
  local back = r * math.cos(sweep / 2)
  local cx, cy = mx - nx * back, my - ny * back
  local a0 = math.atan2(S.y - cy, S.x - cx)
  local bx, by = mx + nx * (r - back), my + ny * (r - back)
  local turn = sweep
  local x1, y1 = cx + r * math.cos(a0 + sweep / 2), cy + r * math.sin(a0 + sweep / 2)
  local x2, y2 = cx + r * math.cos(a0 - sweep / 2), cy + r * math.sin(a0 - sweep / 2)
  if hyp(x2 - bx, y2 - by) < hyp(x1 - bx, y1 - by) then turn = -sweep end
  return { cx = cx, cy = cy, r = r, a0 = a0, turn = turn, px = P.x, py = P.y }
end

local function arcAt(A, e)
  if e >= 1 then
    return A.px, A.py
  end
  if A.straight then
    return lerp(A.sx, A.px, e), lerp(A.sy, A.py, e)
  end
  return A.cx + A.r * math.cos(A.a0 + A.turn * e), A.cy + A.r * math.sin(A.a0 + A.turn * e)
end

function runProto:planCrest(Cr)
  local K = self:crestOf(Cr)
  local T = Cr.Time
  local h = K.size / 2
  K.px, K.py = K.x, K.base + h
  K.texture = self:take(OPEN_LAYERS.crest)
  K.color = self:paint(K.texture, Cr, "BLEND")
  -- It turns only where it fits turned in the room all its way; else upright, the screen cutting it as the rest crest.
  local rest = { lx = { -h, -h, h, h }, ly = { h, -h, h, -h }, hd = h * math.sqrt(2), rest = {} }
  for k = 1, 4 do rest.rest[k] = { u = 0, v = 0 } end
  local fitsRest = self:inside(corners(rest, K.px, K.py, 0, 0, 0, 1), 0)
  local tilt = fitsRest and math.rad(Cr.Tilt or 0) or 0
  local sweep = math.rad(Cr.Sweep or 0)
  local f = 1
  local dur = span(T)
  for pass = 1, 14 do
    if pass == 14 then f, sweep, tilt = 0, 0, 0 end
    local S = { x = K.px + self.source * (Cr.Reach or 0) * self.s * f, y = K.py + (Cr.Rise or 0) * self.s * f }
    local A = arcOf(S, { x = K.px, y = K.py }, sweep, 1)
    local fine = true
    local prior
    for i = 0, 30 do
      local e = smooth(i / 30)
      local x, y = arcAt(A, e)
      local psi = self.source * tilt * (1 - e)
      local cs = corners(rest, x, y, psi, 0, 0, 1)
      local step = 0
      if prior then
        for m = 1, 4 do step = math.max(step, hyp(cs[m].x - prior[m].x, cs[m].y - prior[m].y)) end
        if step > self.vmax * dur / 30 then fine = false end
      end
      if tilt > 0 then
        if not self:inside(cs, 0.5 * step) then fine = false end
      else
        -- (upright: no further out than its rest place, which the screen may cut)
        if x < math.min(self.xl + h, K.px) - EPS or x > math.max(self.xr - h, K.px) + EPS
          or y < math.min(self.yb + h, K.py) - EPS or y > math.max(self.yt - h, K.py) + EPS then
          fine = false
        end
      end
      prior = cs
    end
    if fine or pass == 14 then
      K.arc, K.tilt = A, tilt
      break
    end
    if pass % 2 == 1 then f = f * 0.7 else sweep, tilt = sweep * 0.7, tilt * 0.7 end
  end
  K.shape = rest
  if Cr.Halo and Cr.Glow then
    K.halo = self:take(OPEN_LAYERS.halo)
    K.haloColor = self:paint(K.halo, Cr, "ADD", Cr.Glow.Color or Cr.Light or Cr.Color, Cr.Halo, nil, nil, Cr.Glow.Alpha)
  end
  K.spark = self:take(OPEN_LAYERS.spark, "OVERLAY")
  K.sparkColor = self:paint(K.spark, Cr, "ADD", Cr.Light or Cr.Color, Cr.Spark)
  K.sparkHalf = math.min(tempest.SPARK_SIZE * K.size / 2, math.min(self.roomW, self.roomH) / (2 * math.sqrt(2)))
  local cx, cy = 0.5, 1
  if Cr.Crystal then cx, cy = Cr.Crystal.X, Cr.Crystal.Y end
  -- (the windstone where the rest ornaments put its lights: Crystal's share across from the crest's left, placed
  -- mirrored with the panel as they are)
  K.sparkX = K.x + (cx - 0.5) * K.size
  K.lightX = K.sparkX
  K.sparkY = K.base + cy * K.size
  local spin = K.sparkHalf * math.sqrt(2)
  K.sparkTurns = K.sparkX - spin >= self.xl - EPS and K.sparkX + spin <= self.xr + EPS
    and K.sparkY - spin >= self.yb - EPS and K.sparkY + spin <= self.yt + EPS
  K.turn = math.pi / 4 * tempest.Random()
  self.crest = K
end

-- crestAt returns how far off its place the crest is at t (unmirrored, across and up), its tilt and its strength.
function runProto:crestAt(t)
  local K = self.crest
  local T = self.timing.Crest.Time
  local e = smoothstep(T[1], T[2], t)
  local x, y = arcAt(K.arc, e)
  return x - K.px, y - K.py, self.source * K.tilt * (1 - e), math.min(ramp(T[1], T[1] + tempest.FADE_TIME, t),
    self:awayAt(t))
end

function runProto:sparkAt(t)
  local K = self.crest
  local born = self.timing.Crest.Time[2]
  local life = tempest.SPARK_LIFE
  if t < born or t >= born + life then
    return 0, 0, 0
  end
  local FT = tempest.FADE_TIME
  local a = math.min(ramp(born, born + FT, t), 1 - ramp(born + life - FT, born + life, t), self:awayAt(t))
  local f = (t - born) / life
  return K.sparkHalf * math.min(a, 0.25 + 0.75 * math.sin(math.pi * f)), K.turn + tempest.GLINT_SPIN * (t - born), a
end

function runProto:drawCrest(t)
  local K = self.crest
  local Cr = self.timing.Crest
  local dx, dy, psi, a = self:crestAt(t)
  local h = K.size / 2
  local x, y = K.px + dx, K.py + dy
  -- (its art turned over on the left unless Mirror is false)
  local u0, u1 = 0, 1
  if self.mirrored and not K.flip then u0, u1 = 1, 0 end
  if a <= 0 then
    K.texture:Hide()
  elseif K.tilt > 0 then
    local c, s = math.cos(psi), math.sin(psi)
    local function at(lx, ly, u, v) return { x = x + lx * c - ly * s, y = y + lx * s + ly * c, u = u, v = v } end
    self:quad(K.texture, at(-h, h, u0, 0), at(-h, -h, u0, 1), at(h, h, u1, 0), at(h, -h, u1, 1))
    self:tint(K.texture, K.color, a)
  elseif self:rect(K.texture, x - h, x + h, y - h, y + h, u0, u1, 0, 1, self:roomBox(false), false) then
    self:tint(K.texture, K.color, a)
  end
  -- Its lights from its landing; where it stands over the world they give way over Reveal as the panel's come in.
  local own = 1
  if K.base >= self.bodyTop - EPS then
    own = 1 - smoothstep(self.reveal[1], self.reveal[2], t)
  end
  local T = Cr.Time
  if K.halo then
    local G = Cr.Glow
    local hh = G.Size * K.size / 2
    local my = K.base + G.Rise * K.size
    local ha = math.min(ramp(T[2], T[2] + 2 * tempest.FADE_TIME, t), self:awayAt(t), own)
    if ha <= 0 or not self:rect(K.halo, K.lightX - hh, K.lightX + hh, my - hh, my + hh, 0, 1, 0, 1, self:roomBox(false),
      false) then
      K.halo:Hide()
    else
      self:tint(K.halo, K.haloColor, ha)
    end
  end
  local half, ang, sa = self:sparkAt(t)
  sa = math.min(sa, own)
  if sa <= 0 or half <= EPS then
    K.spark:Hide()
  elseif K.sparkTurns then
    self:sprite(K.spark, K.sparkX, K.sparkY, half, half, ang)
    self:tint(K.spark, K.sparkColor, sa)
  elseif self:rect(K.spark, K.sparkX - half, K.sparkX + half, K.sparkY - half, K.sparkY + half, 0, 1, 0, 1,
    self:roomBox(false), false) then
    self:tint(K.spark, K.sparkColor, sa)
  else
    K.spark:Hide()
  end
end

function runProto:drawOpen(t)
  if #self.cells > 0 then self:drawCells(t) end
  if self.frame then self:drawChrome(t) end
  if #self.flares > 0 then self:drawFlares(t) end
  if self.crest then self:drawCrest(t) end
  if #self.gusts > 0 then self:drawGusts(t) end
  self:drawWhirl(self.feathers, t)
  self:drawWhirl(self.wisps, t)
end

-- ===== The close =====

function runProto:beginClose()
  local C = self.timing
  local Sh = C.Sheet
  self.spin = -1
  self.wind = -1
  if Sh == nil then
    return
  end
  local cols, rows = self:lattice(Sh.Columns, tempest.MAX_SHEET)
  local sheet = self:grid(cols, rows, Sh.Tile)
  for _, cell in ipairs(sheet.cells) do
    local v = cell.v
    local p = self:piece(v[1].x, v[3].x, v[2].y, v[1].y, function(x, y) return self:art(x, y, Sh.Tile) end, "cell")
    p.texture = self:take(CLOSE_LAYERS.cell)
    p.color = self:paint(p.texture, Sh, "BLEND", nil, nil, "REPEAT", "REPEAT")
    table.insert(self.pieces, p)
  end
  if C.Chrome then
    local R = self:frameOf(C.Chrome)
    self.frameRect = R
    for _, p in ipairs(self:bandPieces(R)) do
      p.texture = self:take(CLOSE_LAYERS.frame)
      p.color = self:paint(p.texture, C.Chrome, "BLEND")
      table.insert(self.pieces, p)
    end
    for _, list in ipairs({ { self:spansOf(C.Chrome), CLOSE_LAYERS.span, "REPEAT" },
      { self:studsOf(C.Chrome), CLOSE_LAYERS.stud } }) do
      for _, p in ipairs(list[1]) do
        p.texture = self:take(p.spec.BlendMode == "ADD" and CLOSE_LAYERS.studLight or list[2])
        p.color = self:paint(p.texture, p.spec, "BLEND", nil, nil, list[3], list[3])
        table.insert(self.pieces, p)
      end
    end
  end
  if C.Crest then
    self:planCloseCrest(C.Crest)
  end
  -- The funnel's reach (shared by what orbits it).
  self:planFunnelPlace(C)
  if C.Tear then
    self:planTear(C.Tear)
  end
  if C.Storm then self:planStorm(C.Storm) end
  if C.Bolts and C.Storm then self:planBolts(C.Bolts) end
  if C.Funnel then self:planFunnel(C.Funnel) end
  if C.Rain then self:planRain(C.Rain) end
  if C.Feathers then self:planOrbits(C.Feathers, self.feathers, CLOSE_LAYERS.feather, false) end
  if C.Debris then self:planOrbits(C.Debris, self.debris, CLOSE_LAYERS.debris, true) end
end

function runProto:planCloseCrest(Cr)
  local K = self:crestOf(Cr)
  local l, r = K.x - K.size / 2, K.x + K.size / 2
  local u0, u1 = 0, 1
  if self.mirrored and not K.flip then u0, u1 = 1, 0 end
  local b, tp = K.base, K.base + K.size
  local p = self:piece(l, r, b, tp, function(x, y)
    return lerp(u0, u1, K.size > EPS and (x - l) / K.size or 0), K.size > EPS and (tp - y) / K.size or 0
  end, "crest")
  p.texture = self:take(CLOSE_LAYERS.crest)
  p.color = self:paint(p.texture, Cr, "BLEND")
  table.insert(self.pieces, p)
  K.piece = p
  -- Its lights as the rest crest draws them: the glow (Halo, Glow) and the windstone's shine (Spark, Shine), on the
  -- windstone (Crystal's share across, else the middle).
  local lx = K.x + ((Cr.Crystal and Cr.Crystal.X or 0.5) - 0.5) * K.size
  local function light(G, art, layer)
    if not (art and G) then
      return {}
    end
    local hh = G.Size * K.size / 2
    local my = K.base + G.Rise * K.size
    local t = self:take(layer)
    local c = self:paint(t, Cr, "ADD", G.Color or Cr.Light or Cr.Color, art, nil, nil, G.Alpha)
    return { t }, { { l = lx - hh, r = lx + hh, b = my - hh, t = my + hh, color = c, u0 = u0, u1 = u1 } }
  end
  K.halo, K.haloAt = light(Cr.Glow, Cr.Halo, CLOSE_LAYERS.halo)
  K.shine, K.shineAt = light(Cr.Shine, Cr.Spark, CLOSE_LAYERS.shine)
  K.lightsInside = not p.off and p.hx > 0 and math.abs(p.hx - K.size / 2) <= EPS and math.abs(p.hy - K.size / 2) <= EPS
  for _, q in ipairs(K.haloAt or {}) do
    if q.l < self.xl or q.r > self.xr or q.b < self.yb or q.t > self.yt then K.lightsInside = false end
  end
  for _, q in ipairs(K.shineAt or {}) do
    if q.l < self.xl or q.r > self.xr or q.b < self.yb or q.t > self.yt then K.lightsInside = false end
  end
  self.crest = K
end

-- planFunnelPlace lays the funnel's column out: from below the body's middle to the clouds (or the room's top), its
-- axis over the body's middle, and how far it may reach to each side.
function runProto:planFunnelPlace(C)
  local F = C.Funnel
  local S = C.Storm
  local cloudH = 0
  if S then
    cloudH = math.min(S.Size * self.s, 0.9 * self.roomW) * 0.5
    cloudH = math.min(cloudH, 0.45 * self.roomH)
  end
  self.cloudH = cloudH
  local top = self.yt - 0.45 * cloudH
  local low = self.cy - 0.3 * self.h
  self.funnelLow, self.funnelTop = math.min(low, top), math.max(low, top)
  self.funnelLeft, self.funnelRight = self.cx - self.xl, self.xr - self.cx
  local bottom, topShare = F and F.Bottom or 0.3, F and F.Top or 0.9
  self.funnelWidth = function(y)
    local f = self.funnelTop - self.funnelLow > EPS and clamp((y - self.funnelLow) / (self.funnelTop - self.funnelLow),
      0, 1) or 0
    return lerp(bottom, topShare, f) * self.w
  end
end

-- ===== The tear =====

-- tornAt returns a torn piece's centre (unmirrored), its turn, tumble, depth (its orbit's cos) and scale a seconds
-- after its tear.
local function tornAt(p, a)
  if a <= 0 or p.still then
    return p.x0, p.y0, 0, 0, p.theta0 or 0, 1, 0
  end
  local s2 = p.spinRamp
  local ramped = a < s2 and a * a / (2 * s2) or a - s2 / 2
  local psi, phi = p.spin * ramped, p.tumble * ramped
  local af = p.flingAt
  if a <= af then
    local theta = p.theta0 + p.dir * (p.omega * a + 0.5 * p.omegaAcc * a * a)
    local sn, cs = math.sin(theta), math.cos(theta)
    local grow = smooth(a / p.settle)
    local R = sn >= 0 and p.R0r + (p.Rr - p.R0r) * grow or p.R0l + (p.Rl - p.R0l) * grow
    -- (nearer and farther coming in as it settles: from nothing, so a piece resting against the room's edge never grows
    -- past it before it has moved in)
    local depth = cs * math.min(R / p.Rref, 1) * grow
    return p.ax + sn * R, p.y0 + p.lift * a * a, psi, phi, theta, 1 + tempest.DEPTH * depth, depth
  end
  -- (thrown over KICK_EASE, never in one frame; pushed until it reaches its top speed, then flying on at it)
  local da = a - af
  local ts = math.min(da, p.pushFor or math.huge)
  local after = da - ts
  local e = tempest.KICK_EASE
  local thrown = da < e and da * da / (2 * e) or da - e / 2
  local pushed = 0.5 * ts * ts + ts * after
  return p.fx + p.vx * da + (p.kx or 0) * thrown + p.Ax * pushed, p.fy + p.vy * da + (p.ky or 0) * thrown
    + p.Ay * pushed, psi, phi, p.ftheta, p.fm, p.fdepth
end

function runProto:planTear(Te)
  local T = Te.Time
  local n = #self.pieces
  local FT = tempest.FADE_TIME
  local stagger = math.min(Te.Stagger or 0, math.max(span(T) - tempest.PANEL_FADE, 0))
  -- Outer and top first.
  local E = { l = self.bodyLeft, r = self.right, t = self.bodyTop, b = self.bottom }
  for _, p in ipairs(self.pieces) do
    E.l, E.r = math.min(E.l, p.x0), math.max(E.r, p.x0)
    E.t, E.b = math.max(E.t, p.y0), math.min(E.b, p.y0)
  end
  local order = {}
  for _, p in ipairs(self.pieces) do
    local up = E.t - E.b > EPS and (p.y0 - E.b) / (E.t - E.b) or 0
    local out = E.r - E.l > EPS and math.abs(p.x0 - self.cx) / ((E.r - E.l) / 2) or 0
    p.score = 0.6 * up + 0.4 * out + (p.kind == "cell" and 0 or 0.25) + 0.08 * tempest.Random()
    table.insert(order, p)
  end
  table.sort(order, function(a, b) return a.score > b.score end)
  -- Where the room has space: the inner side, the outer, or either by how much.
  local inner, outer = self.bodyLeft - self.xl, self.xr - self.right
  local roomL, roomR = self.cx - self.xl, self.xr - self.cx
  self.funnelR = math.max(self.w / 2, EPS)
  for rank, p in ipairs(order) do
    p.tear = T[1] + (n > 1 and stagger * (rank - 1) / (n - 1) or 0)
    if outer < 0.25 * inner or outer < 8 * self.s then
      p.toward = -1
    elseif inner < 0.25 * outer or inner < 8 * self.s then
      p.toward = 1
    else
      -- (room both ways: the way it is on when it is flung, else by how much)
      p.toward, p.free = tempest.Random() * (inner + outer) < inner and -1 or 1, true
    end
    p.dir = self.spin
    p.ax = self.cx
    local d = p.x0 - p.ax
    p.theta0 = math.abs(d) > EPS and (d > 0 and math.pi / 2 or -math.pi / 2) or 0
    p.R0 = math.abs(d)
    p.Rref = math.max(self.w / 2, EPS)
    p.spinRamp = 0.25
    p.settle = 0.4
    p.spin = math.rad(Te.Spin or 0) * (0.6 + 0.6 * tempest.Random()) * (tempest.Random() < 0.5 and -1 or 1)
    p.tumble = math.min(math.rad(Te.Tumble or 0) * (0.6 + 0.6 * tempest.Random()), tempest.FLIP_MOST)
      * (tempest.Random() < 0.5 and -1 or 1)
    p.beta = math.pi * tempest.Random()
    local omega = (Te.Orbit or 0) * (0.8 + 0.4 * tempest.Random())
    local rise = (Te.Rise or 0) * self.s * (0.7 + 0.5 * tempest.Random())
    local fling = (Te.Fling or 0) * self.s * (0.8 + 0.4 * tempest.Random())
    local kick = (Te.Kick or 0) * self.s * (0.8 + 0.4 * tempest.Random())
    local orbitR = self.funnelWidth(p.y0) / 2 * (0.8 + 0.4 * tempest.Random())
    local soon = 0.18 + 0.2 * tempest.Random()
    local limit = T[2] - p.tear
    local k, soft, spin0, tumble0 = 1, 1, p.spin, p.tumble
    for pass = 1, 9 do
      if pass == 9 then
        p.still, p.flat = true, false
        break
      end
      -- (one that cannot orbit at full strength, held by the room's edge, is blown off flat at full strength, straight
      -- toward where the room has space; else it orbits less and less, and at last is blown off flat at half)
      local flat = pass == 2 or pass == 8
      local kk = flat and (pass == 2 and 1 or 0.5) or k
      p.flat = flat
      p.omega, p.omegaAcc = flat and 0 or omega * k, flat and 0 or omega * k * 0.8
      -- (top pieces cannot rise past the room's top: they sink into the funnel)
      p.spin, p.tumble = flat and 0 or spin0 * soft, flat and 0 or tumble0 * soft
      local Rt = orbitR * k
      p.R0r = d > 0 and p.R0 or math.min(p.R0, math.max(roomR - p.hd, 0))
      p.R0l = d <= 0 and p.R0 or math.min(p.R0, math.max(roomL - p.hd, 0))
      p.Rr, p.Rl = math.min(Rt, math.max(roomR - p.hd, 0)), math.min(Rt, math.max(roomL - p.hd, 0))
      if flat then p.Rr, p.Rl = p.R0r, p.R0l end
      -- It is flung a moment after it is torn, along its tangent, then pushed toward where the room has space.
      -- (of a few moments soon after, the one its orbit carries it most the way it is flung, the way it is on where the
      -- room has space both ways)
      p.flingAt, p.lift = math.huge, 0
      local best, af = -math.huge, soon
      for i = 0, 3 do
        local at = math.min(soon + 0.07 * i, limit)
        local xa = tornAt(p, at)
        local xb = tornAt(p, math.max(at - 1e-3, 0))
        local way = p.free and math.abs(xa - self.cx) > 0.1 * self.w and (xa > self.cx and 1 or -1) or p.toward
        local carried = (xa - xb) * way - 0.002 * i
        if carried > best then best, af = carried, at end
      end
      af = math.max(af, 0)
      p.flingAt = af
      -- (rising no further than the room lets it by its fling, its top kept in: top pieces sink into the funnel)
      local pad = 1.2 * p.hd
      -- (a quarter of the room above it at most, the rest left for its flight out into the storm)
      local room = math.max(self.yt - pad - p.y0, self.yb + pad - p.y0)
      p.lift = clamp(rise * kk, self.yb + pad - p.y0, room > 0 and 0.25 * room or room) / math.max(af, 0.4) ^ 2
      -- Its place, tangent and depth there.
      -- (still on its orbit there: its place and its tangent)
      p.flingAt = math.huge
      p.fx, p.fy, _, _, p.ftheta, p.fm, p.fdepth = tornAt(p, af)
      local h = 1e-3
      local x1, y1 = tornAt(p, math.max(af - h, 0))
      p.flingAt = af
      p.vx, p.vy = (p.fx - x1) / h, (p.fy - y1) / h
      if af <= h then p.vx, p.vy = 0, 0 end
      -- Flung: off its orbit along its tangent, thrown outward toward where the room has space and up into the storm
      -- (where there is room above), and pushed on outward.
      if p.free and math.abs(p.fx - self.cx) > 0.1 * self.w then p.toward = p.fx > self.cx and 1 or -1 end
      local above = self.yt - p.hd - p.fy > 2 * p.hd and 1 or -0.15
      p.kx, p.ky = p.toward * kick * kk, 0.25 * kick * kk * above
      -- (pushed just hard enough, up to Fling, to leave the room about FLING_TIME after it is flung, or as its time
      -- allows: far enough to be seen leaving the window, never so fast it is gone at once)
      local far = p.toward > 0 and self.xr - p.fx or p.fx - self.xl
      local when = clamp(0.9 * (limit - af), 0.2, tempest.FLING_TIME)
      local need = math.max(2 * (far - p.toward * (p.vx + p.kx) * when) / (when * when), 0)
      local push = math.min(1.15 * need, fling * kk)
      p.Ax, p.Ay = p.toward * push, 0
      -- (pushed no faster than TRAVEL_SPEED leaves it, its turning added)
      local pushing = hyp(p.Ax, p.Ay)
      local top = 0.9 * (self.vmax - self:turningOf(p))
      p.pushFor = pushing > EPS and math.max(top - hyp(p.vx + p.kx, p.vy + p.ky), 0) / pushing or 0
      -- It fades once it is out of the window (its middle past the body's side it is flung toward), over the larger of
      -- FADE_TIME and TEAR_FADE of its flight, before its path leaves the room: one that cannot get out in its time
      -- tries again, and at last fades where it rests. (Its path is checked only as far as it is seen.)
      local out = self:outAt(p, limit)
      if out then
        -- (flown at least FADE_TIME at full strength, though it was out of the window as it was flung)
        local from = math.max(out, p.flingAt + FT)
        local reach = math.min(limit, from + math.max(FT, tempest.TEAR_FADE * (from - p.flingAt)))
        local gone = self:tearFits(p, reach)
        if gone ~= nil and gone >= 2 * FT and from + FT <= gone + 1e-9 then
          p.gone, p.fade, p.passes = gone, gone - from, pass
          break
        end
      end
      if not flat then k, soft = k * 0.6, soft * 0.75 end
    end
    if p.still then
      p.gone = math.min(2 * FT, limit)
      p.stop = p.tear + p.gone
      p.fade = p.gone
      p.fling = p.tear
    else
      p.stop = p.tear + p.gone
      -- (faded from when it is out of the window: it leaves the window at full strength)
      p.fling = p.tear + p.flingAt
    end
  end
end

-- turningOf returns the most a torn piece's turn adds to a corner's speed: its spin, and its tumble at the nearest it
-- comes in perspective, at its largest.
function runProto:turningOf(p)
  return p.hd * (1 + tempest.DEPTH) * (math.abs(p.spin) + math.abs(p.tumble) * (tempest.PERSP / (tempest.PERSP - 1)) ^ 2)
end

-- outAt returns when, flung, a torn piece's middle has passed the body's side it is flung toward (by a tenth of its
-- size), before gone; nil if it never does.
function runProto:outAt(p, gone)
  local edge = p.toward > 0 and self.right + 0.1 * p.hd or self.bodyLeft - 0.1 * p.hd
  local a = p.flingAt
  while a <= gone + 1e-9 do
    local x = tornAt(p, a)
    if (x - edge) * p.toward > 0 then
      return a
    end
    a = a + 1 / 30
  end
  return nil
end

-- tearFits samples a torn piece's path: nil where it leaves the room or passes TRAVEL_SPEED before it is flung, else
-- how long it keeps in the room and within TRAVEL_SPEED after (up to limit).
function runProto:tearFits(p, limit)
  local dt = math.min(1 / 10, math.max(limit, EPS) / 12)
  -- (its last sample at limit itself: nothing of its path left unseen)
  local k = self:sweep(p, math.ceil(limit / dt - 1e-9), dt, function(i)
    local x, y, psi, phi, _, m = tornAt(p, math.min(i * dt, limit))
    return x, y, psi, phi, m
  end, hyp(p.Ax or 0, p.Ay or 0) + hyp(p.kx or 0, p.ky or 0) / tempest.KICK_EASE + 2 * math.abs(p.lift or 0)
    + p.hd * (math.abs(p.omegaAcc or 0) + (math.abs(p.spin) + math.abs(p.tumble)) / p.spinRamp),
    -- (a corner's speed about the middle: its spin, and its tumble at the nearest it comes in perspective, scaled)
    self:turningOf(p))
  if k == nil then
    return limit
  end
  if k * dt <= p.flingAt + 1e-9 then
    return nil
  end
  return (k - 1) * dt
end

-- pieceAt returns a piece's centre (unmirrored), its strength, its angle round the axis, its turn, tumble, scale and
-- depth at t.
function runProto:pieceAt(p, t)
  local T = self.timing
  local a0 = ramp(T.Sheet.In[1], T.Sheet.In[2], t)
  if p.tear == nil then
    return p.x0, p.y0, a0, 0, 0, 0, 1, 0
  end
  local x, y, psi, phi, theta, m, depth = tornAt(p, math.min(t, p.stop) - p.tear)
  local alpha = math.min(a0, 1 - ramp(p.stop - p.fade, p.stop, t))
  return x, y, alpha, theta, psi, phi, m, depth
end

-- shadeAt returns a torn piece's normal on the screen and its light at t.
function runProto:shadeAt(p, t)
  local _, _, _, _, _, phi = self:pieceAt(p, t)
  return self:normal(phi, p.beta or 0)
end

function runProto:drawPieces(t)
  for _, p in ipairs(self.pieces) do
    local x, y, a, _, psi, phi, m, depth = self:pieceAt(p, t)
    if a <= 0 or p.off then
      p.texture:Hide()
    else
      local cs = corners(p, x, y, psi, phi, p.beta or 0, m)
      local torn = p.tear ~= nil and t > p.tear
      -- (the torn crest a level of its own over the pieces at its depth, its glow under it and its shine over it)
      local crest = p.kind == "crest"
      local layer = torn and (depth >= 0 and (crest and CLOSE_LAYERS.crestFront or CLOSE_LAYERS.front)
        or (crest and CLOSE_LAYERS.crestBack or CLOSE_LAYERS.back)) or p.layer
      if layer ~= p.drawn then
        p.texture:SetDrawLayer("ARTWORK", layer or CLOSE_LAYERS[p.kind] or 0)
        p.drawn = layer
      end
      self:quad(p.texture, cs[1], cs[2], cs[3], cs[4])
      local _, light = self:normal(phi, p.beta or 0)
      light = light * (1 - tempest.DEPTH_DARK * (1 - (depth or 0)) / 2 * math.min(1, math.abs(depth or 0) * 4 + 0))
      self:tint(p.texture, p.color, a, light)
    end
  end
end

-- ===== The crest's lights in the close =====

function runProto:drawCloseCrest(t)
  local K = self.crest
  local C = self.timing
  local car = ramp(C.Sheet.In[1], C.Sheet.In[2], t)
  -- The shine over the windstone comes with the crest that covers the panel's; the glow, under the crest, where it
  -- stands over the world takes the panel's place as the panel vanishes. Both ride the crest as it is torn away, at its
  -- strength, drawn under it and over it in whatever layer it flies in.
  local px, py, crest, _, _, phi = self:pieceAt(K.piece, t)
  -- (its windstone on its face: dimmed as it turns edge on, none from behind)
  crest = crest * math.max(math.cos(phi or 0), 0)
  -- (lights the room cuts at rest, a crest past the screen's edge, stay where they were and fade as it is torn: carried,
  -- they would come into the room at once)
  if not K.lightsInside then
    local tear = K.piece.tear or math.huge
    px, py = K.piece.x0, K.piece.y0
    crest = math.min(crest, 1 - ramp(tear, tear + 2 * tempest.FADE_TIME, t))
  end
  local shine = math.min(car, crest)
  local glow = shine
  if K.base >= self.bodyTop - EPS then
    glow = math.min(shine, smoothstep(C.Vanish[1], C.Vanish[2], t))
  end
  local layer = K.piece.drawn
  if layer ~= K.lightLayer then
    for _, t2 in ipairs(K.halo) do t2:SetDrawLayer("ARTWORK", layer and layer - 1 or CLOSE_LAYERS.halo) end
    for _, t2 in ipairs(K.shine) do t2:SetDrawLayer("ARTWORK", layer and layer + 1 or CLOSE_LAYERS.shine) end
    K.lightLayer = layer
  end
  local dx, dy = px - K.piece.x0, py - K.piece.y0
  local box = self:roomBox(false)
  for _, l in ipairs({ { K.halo, K.haloAt, glow }, { K.shine, K.shineAt, shine } }) do
    local over = l[3]
    for i, t2 in ipairs(l[1]) do
      local q = l[2][i]
      if over <= 0 or not self:rect(t2, q.l + dx, q.r + dx, q.b + dy, q.t + dy, q.u0, q.u1, 0, 1, box, false) then
        t2:Hide()
      else
        self:tint(t2, q.color, over)
      end
    end
  end
end

-- ===== The storm =====

function runProto:planStorm(S)
  local n = S.Count
  local T = S.Time
  local cw = math.min(S.Size * self.s, 0.9 * self.roomW)
  local ch = math.min(cw * 0.5, 0.45 * self.roomH)
  cw = ch * 2
  local yc = self.yt - ch / 2 - 0.04 * ch
  local free = math.max(self.roomW - cw, 0)
  local dur = span(T)
  for k = 1, n do
    local c = { w = cw, h = ch * (0.85 + 0.15 * tempest.Random()), turn = tempest.Random() < 0.5 }
    c.y = math.min(yc - 0.35 * ch * tempest.Random(), self.yt - c.h / 2)
    local at = self.xl + cw / 2 + free * clamp((k - 0.5) / n + 0.15 * (tempest.Random() - 0.5) / n, 0, 1)
    -- (rolling in the wind's way: from upwind, drifting on, both inside the room)
    local roll = 0.6 * cw + (S.Drift or 0) * self.s * dur
    local lo, hi = self.xl + cw / 2, self.xr - cw / 2
    c.x1 = clamp(at + self.wind * roll * 0.35, lo, hi)
    c.x0 = clamp(c.x1 - self.wind * roll, lo, hi)
    if math.abs(c.x1 - c.x0) * 1.5 / dur > self.vmax then
      c.x0 = c.x1 - (c.x1 - c.x0) * self.vmax * dur / (1.5 * math.abs(c.x1 - c.x0))
    end
    c.from = T[1] + 0.06 * dur * (k - 1) / math.max(n, 1)
    c.texture = self:take(CLOSE_LAYERS.cloud, "OVERLAY")
    c.color = self:paint(c.texture, S, "BLEND")
    c.dark = S.Dark and { style:RGBA(S.Dark) } or c.color
    table.insert(self.clouds, c)
  end
  self.cloudFade = { math.max(tempest.FADE_TIME, 0.15 * dur), math.max(tempest.FADE_TIME, 0.2 * dur) }
end

-- flashAt returns how lit the sky is at t by the bolts (the strongest strike now).
function runProto:flashAt(t)
  local most = 0
  for _, b in ipairs(self.bolts) do
    most = math.max(most, self:boltAt(b, t))
  end
  return most
end

function runProto:drawStorm(t)
  local T = self.timing.Storm.Time
  local box = self:roomBox(true)
  local dark = smoothstep(T[1], T[1] + 0.5 * span(T), t)
  local flash = self:flashAt(t)
  local Lc = self.boltColor
  for _, c in ipairs(self.clouds) do
    local a = math.min(ramp(c.from, c.from + self.cloudFade[1], t), 1 - ramp(T[2] - self.cloudFade[2], T[2], t))
    local x = lerp(c.x0, c.x1, smoothstep(T[1], T[2], t))
    local sx = self:screenX(x)
    local u0, u1 = 0, 1
    if c.turn then u0, u1 = 1, 0 end
    if a <= 0 or not self:rect(c.texture, sx - c.w / 2, sx + c.w / 2, c.y - c.h / 2, c.y + c.h / 2, u0, u1, 0, 1, box,
      true) then
      c.texture:Hide()
    else
      local col = {}
      for i = 1, 3 do
        col[i] = lerp(c.color[i], c.dark[i], dark)
        if Lc then col[i] = lerp(col[i], Lc[i], 0.35 * flash) end
      end
      c.texture:SetVertexColor(col[1], col[2], col[3], c.color[4] * a * self.strength)
    end
  end
end

-- ===== The bolts =====

function runProto:planBolts(B)
  local n = B.Count
  local T = B.Time
  for k = 1, n do
    local b = { life = math.min(lifeOf(B.Life), span(T)) }
    local free = span(T) - b.life
    b.born = T[1] + free * clamp((k - 0.5) / n + 0.3 * (tempest.Random() - 0.5) / n, 0, 1)
    local w = math.min(B.Width * self.s, 0.5 * self.roomW)
    local top = self.yt - 0.35 * (self.cloudH or 0)
    local len = math.min(B.Length * self.s, top - self.yb)
    b.w, b.top, b.bottom = w, top, top - len
    local spread = 0.6 * self.w
    b.x = clamp(self.cx + spread * (tempest.Random() - 0.5), self.xl + w / 2, math.max(self.xr - w / 2, self.xl + w / 2))
    b.turn = tempest.Random() < 0.5
    local fs = math.min(3.5 * w, self.roomW, self.roomH)
    b.fs = fs
    b.fy = clamp(top - 0.25 * len, self.yb + fs / 2, math.max(self.yt - fs / 2, self.yb + fs / 2))
    b.fx = clamp(b.x, self.xl + fs / 2, math.max(self.xr - fs / 2, self.xl + fs / 2))
    b.texture = self:take(CLOSE_LAYERS.bolt)
    b.color = self:paint(b.texture, B, "ADD")
    self.boltColor = b.color
    b.flash = self:take(CLOSE_LAYERS.flash, "OVERLAY")
    b.flashColor = self:paint(b.flash, B, "ADD", nil, B.Flash)
    table.insert(self.bolts, b)
  end
end

function runProto:boltAt(b, t)
  local FT = tempest.FADE_TIME
  local down = math.max(FT, 0.5 * b.life)
  return math.min(ramp(b.born, b.born + FT, t), 1 - ramp(b.born + b.life - down, b.born + b.life, t))
end

function runProto:drawBolts(t)
  local box = self:roomBox(true)
  for _, b in ipairs(self.bolts) do
    local a = self:boltAt(b, t)
    local sx = self:screenX(b.x)
    local u0, u1 = 0, 1
    if b.turn then u0, u1 = 1, 0 end
    if a <= 0 or not self:rect(b.texture, sx - b.w / 2, sx + b.w / 2, b.bottom, b.top, u0, u1, 0, 1, box, true) then
      b.texture:Hide()
    else
      self:tint(b.texture, b.color, a)
    end
    local fx = self:screenX(b.fx)
    local h = b.fs / 2
    if a <= 0 or not self:rect(b.flash, fx - h, fx + h, b.fy - h, b.fy + h, 0, 1, 0, 1, box, true) then
      b.flash:Hide()
    else
      self:tint(b.flash, b.flashColor, a)
    end
  end
end

-- ===== The funnel =====

function runProto:planFunnel(F)
  local n = F.Count
  local s = self.s
  local sway = (F.Sway or 0) * s
  local side = math.min(self.funnelLeft, self.funnelRight)
  -- (its sway no faster than a third of TRAVEL_SPEED, so it adds to the rings' growing)
  sway = math.min(sway, 0.25 * side, 0.3 * self.vmax / (2 * math.pi * tempest.SWAY_RATE))
  local most = math.max(2 * (side - sway), 0)
  self.funnelSway = sway
  for k = 1, n do
    local f = (k - 1) / (n - 1)
    local y = lerp(self.funnelLow, self.funnelTop, f)
    -- (at least half again the rings' spacing, so they overlap into one funnel)
    local gap = (self.funnelTop - self.funnelLow) / (n - 1)
    local H = math.min(math.max(F.Height * s, 1.5 * gap), 2 * math.max(math.min(y - self.yb, self.yt - y), 0))
    local r = { y = y, H = H, W = math.min(self.funnelWidth(y), most), f = f, phase = tempest.Random() }
    -- (its edges within TRAVEL_SPEED as it forms and as it thins: smoothstep at most 1.5 a span)
    local dur = span(F.Time)
    r.grow = math.max(tempest.FADE_TIME, 0.12 * dur, 1.5 * 0.65 * r.W / 2 / (0.6 * self.vmax))
    r.thin = math.max(tempest.FUNNEL_THIN, 1 - 0.6 * self.vmax * tempest.FUNNEL_END * dur / (1.5 * math.max(r.W / 2,
      EPS)))
    r.texture = self:take(CLOSE_LAYERS.ring)
    r.color = self:paint(r.texture, F, "ADD", nil, nil, "REPEAT", "CLAMP")
    table.insert(self.rings, r)
  end
  if F.Ring then
    local r1 = self.rings[1]
    local W = math.min(r1.W * 1.3, most)
    local H = math.min(W * 0.3, 2 * math.max(math.min(r1.y - self.yb, self.yt - r1.y), 0))
    self.base = { W = W, H = H, y = r1.y, texture = self:take(CLOSE_LAYERS.ring) }
    self.base.color = self:paint(self.base.texture, F, "ADD", nil, F.Ring, nil, nil, 0.8)
  end
end

-- ringAt returns a ring's middle (unmirrored), its width, height, strength and how far its art has scrolled at t.
function runProto:ringAt(r, t)
  local F = self.timing.Funnel
  local T = F.Time
  local dur = span(T)
  local born = T[1] + (1 - r.f) * tempest.FUNNEL_FORM * dur
  local grow = r.grow
  local form = ramp(born, born + grow, t)
  local ending = smoothstep(T[2] - tempest.FUNNEL_END * dur, T[2], t)
  local a = math.min(form, 1 - ramp(T[2] - tempest.FUNNEL_END * dur, T[2], t))
  local W = r.W * lerp(0.35, 1, smooth(form)) * lerp(1, r.thin, ending)
  local x = self.cx + self.funnelSway * r.f * math.sin(2 * math.pi * tempest.SWAY_RATE * (t - T[1]) + 2.2 * r.f)
  local tau = math.max(tempest.FUNNEL_SPIN * dur, EPS)
  local d = math.max(t - T[1], 0)
  local scroll = (F.Spin or 0) * (d < tau and d * d / (2 * tau) or d - tau / 2) * (1 + 0.2 * r.f)
  return x, W, r.H, a, scroll
end

function runProto:drawFunnel(t)
  local box = self:roomBox(false)
  for _, r in ipairs(self.rings) do
    local x, W, H, a, scroll = self:ringAt(r, t)
    local rep = H > EPS and math.max(W / (4 * H), 1) or 1
    local u0 = r.phase - self.spin * scroll
    if a <= 0 or W <= EPS or not self:rect(r.texture, x - W / 2, x + W / 2, r.y - H / 2, r.y + H / 2, u0, u0 + rep,
      0, 1, box, false) then
      r.texture:Hide()
    else
      self:tint(r.texture, r.color, a)
    end
  end
  local B = self.base
  if B then
    local r1 = self.rings[1]
    local x, W, _, a = self:ringAt(r1, t)
    local w = B.W * W / math.max(r1.W, EPS)
    if a <= 0 or w <= EPS or not self:rect(B.texture, x - w / 2, x + w / 2, B.y - B.H / 2, B.y + B.H / 2, 0, 1, 0, 1,
      box, false) then
      B.texture:Hide()
    else
      self:tint(B.texture, B.color, a)
    end
  end
end

-- ===== The rain =====

function runProto:planRain(Ra)
  local n = Ra.Count
  local T = Ra.Time
  local slant = math.rad(Ra.Slant or 0)
  local sn, cs = math.sin(slant), math.cos(slant)
  for k = 1, n do
    local p = { life = math.min(lifeOf(Ra.Life), span(T)) }
    p.born = T[1] + (span(T) - p.life) * (n > 1 and (k - 1) / (n - 1) or 0)
    p.born = math.min(p.born + 0.5 * (span(T) - p.life) / n * tempest.Random(), T[2] - p.life)
    local w, len = Ra.Width * self.s, math.min(Ra.Length * self.s, 0.5 * self.roomH)
    local ex, ey = math.abs(len / 2 * sn) + w / 2 * cs, len / 2 * cs + math.abs(w / 2 * sn)
    -- (no larger than the room either way)
    local k2 = math.min(1, self.roomW / math.max(2 * ex, EPS), self.roomH / math.max(2 * ey, EPS))
    w, len, ex, ey = w * k2, len * k2, ex * k2, ey * k2
    local D = math.min(Ra.Fall * self.s * p.life, self.vmax * p.life, math.max(self.roomH - 2 * ey, 0) / math.max(cs,
      EPS), math.max(self.roomW - 2 * ex, 0) / math.max(sn, 1e-9))
    p.dx, p.dy = self.wind * sn * D, -cs * D
    local xlo, xhi = self.xl + ex - math.min(p.dx, 0), self.xr - ex - math.max(p.dx, 0)
    local ylo, yhi = self.yb + ey - p.dy, self.yt - ey
    p.x = lerp(xlo, math.max(xhi, xlo), tempest.Random())
    p.y = lerp(math.min(ylo, yhi), yhi, 0.4 + 0.6 * tempest.Random())
    p.hx, p.hy, p.ang = w / 2, len / 2, self.wind * slant
    p.texture = self:take(CLOSE_LAYERS.rain, "OVERLAY")
    p.color = self:paint(p.texture, Ra, "ADD")
    table.insert(self.rain, p)
  end
end

-- rainAt returns a streak's middle (unmirrored) and its strength at t.
function runProto:rainAt(p, t)
  local u = clamp((t - p.born) / p.life, 0, 1)
  local FT = tempest.FADE_TIME
  local a = math.min(ramp(p.born, p.born + FT, t), 1 - ramp(p.born + p.life - FT, p.born + p.life, t))
  return p.x + p.dx * u, p.y + p.dy * u, a
end

function runProto:drawRain(t)
  for _, p in ipairs(self.rain) do
    local x, y, a = self:rainAt(p, t)
    if a <= 0 then
      p.texture:Hide()
    else
      self:sprite(p.texture, x, y, p.hx, p.hy, p.ang)
      self:tint(p.texture, p.color, a)
    end
  end
end

-- ===== Feathers and debris round the funnel =====

function runProto:planOrbits(O, list, sublevel, debris)
  local n = O.Count
  local T = O.Time
  for k = 1, n do
    local p = { life = math.min(lifeOf(O.Life), span(T)), mote = debris and k % 2 == 0, feather = not debris }
    p.born = n > 1 and T[1] + (span(T) - p.life) * (k - 1) / (n - 1) or T[2] - p.life
    local size = O.Size * self.s * (p.mote and 0.35 or 1)
    p.hx, p.hy = debris and size / 2 or size / 4, debris and (p.mote and size / 2 or size / 4) or size / 2
    local pad = hyp(p.hx, p.hy)
    local least = math.min(self.cx - self.xl, self.xr - self.cx, self.roomH / 2)
    if pad > least then
      local k2 = least / pad
      p.hx, p.hy, pad = p.hx * k2, p.hy * k2, least
    end
    local rise = math.min((O.Rise or 0) * self.s, math.max(self.roomH - 2 * pad, 0))
    local lo = clamp(self.funnelLow, self.yb + pad, self.yt - pad - rise)
    local hi = math.max(self.funnelTop - rise, lo)
    p.y0 = clamp(lerp(lo, hi, tempest.Random()), self.yb + pad, math.max(self.yt - pad - rise, self.yb + pad))
    p.rise = rise
    local R = self.funnelWidth(p.y0) / 2 * (0.9 + 0.5 * tempest.Random())
    p.Rr = math.min(R, math.max(self.xr - self.cx - pad, 0))
    p.Rl = math.min(R, math.max(self.cx - self.xl - pad, 0))
    p.theta0 = 2 * math.pi * tempest.Random()
    p.turns = (O.Orbit or 0) * (0.8 + 0.4 * tempest.Random())
    p.tilt = 2 * math.pi * tempest.Random()
    -- Within TRAVEL_SPEED: its orbit, rise and turn together.
    for _ = 1, 20 do
      local R2 = math.max(p.Rr, p.Rl)
      local turnRate = 2 * math.pi * p.turns / p.life
      local fast = R2 * turnRate + p.rise / p.life + turnRate * (p.feather and 1.3 or 0.3) * pad
      if fast <= self.vmax then break end
      p.turns, p.rise = p.turns * 0.8, p.rise * 0.8
    end
    p.fade = math.max(tempest.FADE_TIME, 0.35 * p.life)
    p.texture = self:take(p.mote and CLOSE_LAYERS.feather or sublevel)
    if p.mote then
      p.color = self:paint(p.texture, O, "ADD", O.Light or O.Color, O.Mote or O.Texture)
    else
      p.color = self:paint(p.texture, O, "BLEND")
    end
    table.insert(list, p)
  end
end

-- orbitAt returns a feather's or debris' middle (unmirrored), its strength and its angle round the axis at t.
function runProto:orbitAt(p, t)
  local u = clamp((t - p.born) / p.life, 0, 1)
  local theta = p.theta0 + self.spin * 2 * math.pi * p.turns * u
  local sn = math.sin(theta)
  local x = self.cx + sn * (sn >= 0 and p.Rr or p.Rl)
  local y = p.y0 + p.rise * u
  local a = math.min(ramp(p.born, p.born + tempest.FADE_TIME, t), 1 - ramp(p.born + p.life - p.fade, p.born + p.life, t))
  return x, y, a, theta
end

function runProto:drawOrbits(list, t)
  for _, p in ipairs(list) do
    local x, y, a, theta = self:orbitAt(p, t)
    if a <= 0 then
      p.texture:Hide()
    else
      self:sprite(p.texture, x, y, p.hx, p.hy, (p.feather and 1.3 or 0.3) * (theta - p.theta0) + p.tilt)
      self:tint(p.texture, p.color, a)
    end
  end
end

function runProto:drawClose(t)
  if #self.pieces == 0 and self.crest == nil and #self.clouds == 0 and #self.rings == 0 then
    return
  end
  self:drawPieces(t)
  if self.crest then self:drawCloseCrest(t) end
  if #self.clouds > 0 then self:drawStorm(t) end
  if #self.bolts > 0 then self:drawBolts(t) end
  if #self.rings > 0 then self:drawFunnel(t) end
  if #self.rain > 0 then self:drawRain(t) end
  self:drawOrbits(self.feathers, t)
  self:drawOrbits(self.debris, t)
end

-- ===== Both =====

-- sizes returns, for the frame tests, every part that grows, travels or turns: its size now and its whole.
function runProto:sizes(t)
  local out = {}
  local function put(name, v, whole) out[name] = { v, math.max(whole, EPS) } end
  if self.phase == "Open" then
    for i, g in ipairs(self.gusts) do put("gust" .. i, (self:gustAt(g, t)), g.path.len) end
    for i, c in ipairs(self.cells) do
      local x, y, _, psi, phi = self:cellAt(c, t)
      local x0, y0 = flightAt(c, 0)
      put("cell" .. i, hyp(x - c.restX, y - c.restY), hyp(x0 - c.restX, y0 - c.restY))
      put("cellSpin" .. i, psi, math.abs(c.psi))
      put("cellFlip" .. i, phi, math.abs(c.phi))
    end
    for _, l in ipairs({ { self.feathers, "feather" }, { self.wisps, "wisp" } }) do
      for i, p in ipairs(l[1]) do
        put(l[2] .. i, clamp((t - p.born) / p.life, 0, 1), 1)
      end
    end
    if self.frame then put("light", (self:lightAt(t)), self.lightPath.len) end
    for i, f in ipairs(self.flares) do
      local half, _, gh = self:flareAt(f, t)
      put("flare" .. i, half, f.half * tempest.FLARE_GROW[2])
      put("flareGlint" .. i, gh, f.glintHalf)
    end
    if self.crest then
      local dx, dy, psi = self:crestAt(t)
      local x0, y0 = arcAt(self.crest.arc, 0)
      put("crest", hyp(dx, dy), hyp(x0 - self.crest.px, y0 - self.crest.py))
      put("crestTilt", psi, self.crest.tilt)
      put("spark", (self:sparkAt(t)), self.crest.sparkHalf)
    end
  else
    for i, c in ipairs(self.clouds) do
      local T = self.timing.Storm.Time
      put("cloud" .. i, lerp(c.x0, c.x1, smoothstep(T[1], T[2], t)) - c.x0, math.abs(c.x1 - c.x0))
    end
    for i, r in ipairs(self.rings) do
      local x, W = self:ringAt(r, t)
      put("ring" .. i, x - self.cx, self.funnelSway)
      put("ringWidth" .. i, W, r.W)
    end
    for i, p in ipairs(self.pieces) do
      if p.tear then
        local x, y, _, _, psi, phi = self:pieceAt(p, t)
        put("piece" .. i, hyp(x - p.x0, y - p.y0), hyp(self.roomW, self.roomH))
        local whole = select(5, self:pieceAt(p, p.stop))
        put("pieceSpin" .. i, psi, math.abs(whole))
        put("pieceTumble" .. i, phi, math.abs(select(6, self:pieceAt(p, p.stop))))
      end
    end
    for i, p in ipairs(self.rain) do put("rain" .. i, clamp((t - p.born) / p.life, 0, 1), 1) end
    for _, l in ipairs({ { self.feathers, "feather" }, { self.debris, "debris" } }) do
      for i, p in ipairs(l[1]) do put(l[2] .. i, clamp((t - p.born) / p.life, 0, 1), 1) end
    end
  end
  return out
end

-- bound returns when the run's last part will have gone at the latest, from its numbers alone.
function runProto:bound()
  local O = self.timing
  local last = self.part
  local function later(x) last = math.max(last, x) end
  if self.phase == "Open" then
    if O.Away ~= nil and (O.Pieces ~= nil or O.Gust ~= nil) then later(O.Away[2]) end
    for _, name in ipairs({ "Gust", "Feathers", "Wisps" }) do
      if O[name] then later(O[name].Time[2]) end
    end
    if O.Pieces then
      if O.Crest then later(O.Crest.Time[2] + tempest.SPARK_LIFE) end
      if O.Chrome and O.Flares then later(O.Chrome.Time[2] + lifeMost(O.Flares.Life)) end
    end
    return last
  end
  if O.Sheet ~= nil then
    for _, name in ipairs({ "Storm", "Funnel", "Rain", "Feathers", "Debris" }) do
      if O[name] then later(O[name].Time[2]) end
    end
    -- (the tear by its own pieces once begun: each gone by its stop, no later than its Time's end)
    if O.Tear and self.begun then
      for _, p in ipairs(self.pieces) do
        if p.stop and not p.off then later(p.stop) end
      end
    elseif O.Tear then
      later(O.Tear.Time[2])
    end
    if O.Storm and O.Bolts then later(O.Bolts.Time[2]) end
  end
  return last
end

function runProto:Draw(t)
  local O = self.timing
  if self.phase == "Open" then
    if not self.released then
      self:drawOpen(t)
    end
    return smoothstep(O.Reveal[1], O.Reveal[2], t)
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
  tempest.living[self] = true
  local driver = tempest:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      tempest:Step(elapsed)
    end)
  end
end

function tempest:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

tempest.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = tempest.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function tempest:Step(elapsed)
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
  tempest.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(tempest.pool, t)
  end
  self.taken, self.gusts, self.cells, self.feathers, self.wisps, self.flares, self.light = {}, {}, {}, {}, {}, {}, {}
  self.pieces, self.clouds, self.bolts, self.rings, self.rain, self.debris, self.studs = {}, {}, {}, {}, {}, {}, {}
  self.frame, self.crest, self.base = nil, nil, nil
  self.own, self.lum = {}, {}
end

tempest:Init()
