local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no gilt then, and HeraldHooks, finding no engine, leaves every panel
-- alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Gilt opens a Next panel as a skyscraper crown in gold leaf on black lacquer: gold sunburst rays fan open from the
-- crown's base (folded upright, opening to a semicircle, the middle lit first and the outer ones after, each a quad
-- turned about its root, shortened where the room would cut it, never cut); the window rises as a stepped ziggurat (the
-- body's own lattice, tiled at Tile as the panel's fill, its cells on the body's grid sharing their corners and never
-- moving, each fading in by time by its row from the bottom and its column's distance from the middle, so a stepped
-- tower front climbs and widens until the whole rectangle stands), a gold step trim riding each column's lit top and
-- fading once it has reached the top; the crown rises out of its base line into its crest place (cut at that line with
-- its art, never stretched, landing exactly where the rest crest stands), a glow behind it, its arches lighting from
-- the bottom up, and a glint flashing on its spire's tip once it has landed; the gold frame traces in from the bottom
-- corners up both sides (a gradient by the vertex slots, each point by time); glints twinkle at the frame's corners
-- once it stands; the panel shows under it over Reveal while the window, its trims, frame, crown and rays fade over
-- Away. It closes the panel as gilded elevator doors: the engine's own sheet (the body's art in its frame, the crown
-- where it rests) fades in over the panel, the panel vanishes under it, and only then do two gilded leaves slide in
-- from the jambs as pocket doors (each growing from its jamb with its leading edge showing first, its art moving with
-- it, cropped and never stretched), eased to a soft meet exactly at the centre, a stile along each leading edge and a
-- fan half on each at mid-height joining into one fan; a soft seam glow flashes where they meet; the crown fades as the
-- floor dial fades in above the doors and its needle sweeps down from the top floor; the closed car (sheet, doors,
-- frame, dial) sinks and fades evenly by time, its path ending at the room's edge as it goes; champagne bubbles rise
-- from the car's bottom and seam, wobbling, growing a little, shimmering, some of them sparkles, fading by time
-- (Panel.Gilt; the Art Deco theme).
-- The sibling of Glaze.lua (the Aero Glass theme's engine), whose structure it keeps: the same contract, driven by
-- HeraldHooks, the same means (pooled 1 x 1 quads on its own layer, DIALOG level 69, over every panel, their corners
-- moved with SetVertexOffset; the calls Glaze makes: style:TexturePath and style:RGBA (BetterBags next/style.lua: RGBA
-- at line 172, TexturePath at 202), style:CreateColor (line 188) for gradients (TextureBase:SetGradient), SetTexture
-- with both wrap modes (CLAMP and REPEAT, the client's WRAPMODE values, Blizzard_SharedXML/UI.xsd), SetBlendMode,
-- SetVertexColor, SetVertexOffset, SetTexCoord's eight numbers, SetDrawLayer, SetSnapToPixelGrid and
-- SetTexelSnappingBias; the body's rect only through panel:BodyRect(), its side through panel.side, its size through
-- panel:IsSmall() (BetterBags next/panel.lua: a panel is small when its size is "small")). take hands a pooled texture
-- out with SetVertexColor, which clears any gradient (warcraft.wiki.gg Region:SetVertexColor). quad is Glaze's (Hunt's
-- and Tangle's): it says which corner landed in which vertex slot, and every gradient is set by those slots, so it
-- lights the right way on the screen on both sides (Mag'har review 1 and 2).
--
-- Geometry is worked out for a panel on the right of the screen and mirrored about the body's middle on a panel on the
-- left. What tiles the body (the rise's cells, the sheet) carries the body's art at Tile units a repeat from where the
-- panel's own fill starts (its top left on the screen, FillRect: past a docked body's edge), as the fill does; the frame's art flips as the rest ornaments do unless
-- Chrome.Mirror is false, and the crown's unless Crown.Mirror is false. The light never mirrors: the rays, the step
-- trims, the doors (their fill, stiles and fans), the seam, the dial and its needle, the glints and the bubbles are
-- worked out on the screen, their art lit from the top left on both sides (doorfill.png serves both leaves).
--
-- (Named Chrome, not Frame: BetterBags' theme check, sonata/next.lua, reads every key named Frame as its own frame
-- spec.) The frame (Chrome, in each phase): window.png drawn as its nine slices (Slice: the Left, Right, Top and Bottom
-- margins of the art in pixels of a Canvas-pixel square), each band a quad of its own, its texture coordinates by the
-- slice it lies in. Where the bands lie at rest is data, so they match the rest chrome: Full and Small (by
-- panel:IsSmall()), each giving its sides (Inner, Outer, Top, Bottom; a side left out has no band) as { Out, Width }:
-- its outer edge Out units past the body's edge, Width units thick. A band the room cuts is cut there with its art.
-- The crown's rest place is data too, shared with the rest crest: Size units square, its middle X units from the body's
-- inner side and its base line Y units above the body's top (Small and Full; less than nothing: inside the body).
--
-- Every fade is by time (at least FADE_TIME, over several frames at 30 a second), never from nothing to full in a frame;
-- where two fades meet the gentler is taken (their least), never their product. Every eased growth is at least
-- PANEL_FADE long. Everything travelling (every corner of a ray as it turns and grows, a trim as it climbs, the crown
-- as it rises, a leaf's leading edge, the needle's tip, the car as it sinks, a bubble) is bounded in its whole speed,
-- across and down together, by TRAVEL_SPEED (scaled): what cannot travel its whole way in its time starts nearer (the
-- fan part open, the doors part shut, the crown less far below) or travels less far (the needle's sweep, the car's
-- sink, a bubble's rise), never later. Every part moves in the room, the body grown by Margin clipped to the screen
-- (UIParent's rect, mirrored on the left): a ray reaching its edge is shortened, a trim, the crown, its halo, the dial
-- and a glint are held in it or cut there with their art (each side on its own), the car sinks only as far as the room
-- lets its lowest point go and is gone as it gets there, a bubble rises only as far as the room's top by its death. A
-- body of nothing draws nothing out of it and divides by nothing (the Undead review).
--
-- Opening (Crown):
--   The rays (Rays): Count (up to MAX_RAYS) rays (Texture, ray.png, ADD unless BlendMode says: its root at the bottom
--     middle of its canvas) Width across and Length long (RAY_GROW of it at first, growing with the fan), rooted at the
--     crown's base (the middle of the body at Crown.Small.Y or Crown.Full.Y above its top), fanning from upright to
--     Spread degrees across over Time (smoothstep, all at one share: ray i's angle its share of the spread from the
--     left), each lit from the middle outward (RAY_STAGGER of Time later at the ends), fading in over the larger of
--     FADE_TIME and RAY_FADE of Time; a ray whose corners would leave the room is shortened to it. The rays are lit
--     from the open's first frame: the deliberate exception to "nothing lit over the world before its part is there"
--     (as Expose's veil is), the open's herald.
--   The rise (Rise): the body's art (Texture, Tile) as a lattice of Columns columns (up to MAX_COLS) and rows about as
--     tall as a column is wide (at most MAX_RISE cells), each cell fading in over CELL_FADE of Time (at least
--     FADE_TIME) from its start: its row from the bottom plus Lag rows for each column it is from the middle, spread
--     evenly over Time, so the whole body stands by its end. The step trims (Step: Texture, Height tall, across each
--     column) ride each column's front (the top of its rows half lit, never ahead of it), fading in over FADE_TIME as
--     the front leaves the bottom and out over FADE_TIME once it reaches the top.
--   The crown (Crown): Texture Size square, its middle Small.X or Full.X units from the body's inner side (the rest
--     crest's place: BetterBags' ornaments place a piece by a corner; the body's middle without X), its base Small.Y or
--     Full.Y above the body's top, rising (from the frame's end: a small bag's stands on its top band) over Time (smoothstep) from Size below its rest place (less where
--     TRAVEL_SPEED would not allow it) to exactly its rest place, cut at its base line with its art (it rises out of
--     the tower's top), fading in over FADE_TIME; its halo (Halo, ADD, in Light) HALO_SPREAD of its size behind it at
--     HALO_ALPHA, fading in over 2 FADE_TIME; its arches lit (its own art again, ADD, in Light) from the bottom up over
--     the last 1.5 FADE_TIME of Time, dimming to LIGHT_REST after; and a glint (Spark, ADD, in Light) on its spire's
--     tip (SPIRE of its height) from Time's end, living SPARK_LIFE.
--   The frame (Chrome): traced in over Time from the bottom up, each point fading in over FADE_TIME as its height's
--     share of Time comes (a gradient by the vertex slots).
--   The glints (Glint): Count (up to MAX_GLINTS) four-point stars (Texture, ADD) Size across at the frame's corners
--     whose side has a band (as many as there are such corners)
--     (top left, bottom right, top right, bottom left on the screen), born one after another over Time, each living
--     Life: growing from GLINT_GROW of its size and back, turning GLINT_SPIN a second, faded in and out over FADE_TIME.
--   The panel shows under it over Reveal; the window, its trims, frame, crown and its lights and rays fade over Away.
--     Where the crown stands over the world (a small bag's), its lights (halo, arch light, spark) and the rays give
--     way to the panel's own crest over Reveal (the gentler of that and their own: the two together never past the
--     rest's).
--
-- Closing (Elevator; the panel fades over Vanish and hides at Hide):
--   The sheet (Sheet): the body's art (Texture, Tile) over the body, with its frame (Chrome) and its crown (Crown: as
--     the open's, where it rests), shown over In (linear, at least FADE_TIME): the close's first frame is the panel at
--     rest. The crown fades over its Time (from Vanish's end), the dial taking its place; with it the crest's
--     sunburst (Rays, FAN_SPREAD of its size across, half as tall, its root on the crown's base) and glow (Halo,
--     HALO_SPREAD of its size, its middle HALO_RISE of it above the base), both in Light, ADD, at FAN_ALPHA and
--     HALO_ALPHA: coming with the sheet where the crest lies on the body (a full bag's, under the sheet), else taking
--     the panel's place as it vanishes (added to the panel's own, the two stay as the rest showed them).
--   The doors (Doors): over Time (from Vanish's end), two leaves (Texture, doorfill.png, Tile units a repeat, from the
--     body's screen left as one picture when shut) slide in from the body's two sides to meet at its middle
--     (smoothstep: a soft final meet), each its leading part showing first (its art moving with it, cropped at its
--     jamb), fading in over FADE_TIME; a stile (Stile, Width across, tiled down it every STILE_TILE of its width) along
--     each leading edge, and a fan (Fan, Size across, half as tall) at mid-height, the left leaf carrying its art's left
--     half up to its leading edge and the right its right half, so they join into one fan at the meet. The doors start
--     part shut where TRAVEL_SPEED would not let them come the whole way.
--   The seam (Seam): a glow (Texture, ADD) Width across down the body's middle, up and down evenly over Time (from the
--     doors' start), riding the car.
--   The dial (Dial): the floor indicator (Texture, Size across, half as tall, its base line at Small.Y or Full.Y above
--     the body's top) fading in over FADE_TIME from Time's start, its needle (Needle, NEEDLE_LEN of its height, pivoting
--     at its bottom middle on the dial's base) sweeping (smoothstep) from Sweep / 2 degrees on one side of upright to
--     as far on the other over the rest of Time, riding the car.
--   The sink (Sink): from the doors' end, over Time, the car (sheet, doors, frame, crown, seam, dial) goes down Depth
--     (u squared: setting off) and fades evenly by time to nothing at Time's end, no further than its lowest point can
--     go in the room (nothing on a full bag) and no faster than its share of TRAVEL_SPEED; nothing on the car outlives
--     it.
--   The bubbles (Bubbles): Count (up to MAX_BUBBLES) champagne bubbles (Texture; every SPARK_EVERY-th a sparkle, Spark,
--     ADD) Size across, each born at random in Time and living Life within it, from the car's bottom or its seam where
--     the car is at its birth, rising at Rise (less where the room's top would come first), wobbling Wobble across,
--     growing from BUBBLE_FROM to BUBBLE_TO of its size, shimmering by up to SHIMMER, fading in and out by time.
--
-- A run keeps the theme's spec, its art and its colors as it began; the close draws at the panel's strength as it began.
-- ClearTime(phase, panel) is an upper bound on when the phase's last part has gone for that panel's body (closed form:
-- the latest births and longest lives); a run lingers until its own clear time (run.clear: its own glints and bubbles).
local gilt = {}
ns.Gilt = gilt
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, gilt)

gilt.Style = style
gilt.Random = math.random
gilt.BUDGET = 0.95
-- A window a part lights or moves over is at least this long (shorter, it went from nothing to full in one frame).
gilt.MIN_SPAN = 0.03
-- Every fade by time takes at least this long: linear, under 0.3 of a part's strength a frame at 30 frames a second.
gilt.FADE_TIME = 0.12
-- The panel's own alpha (Draw's return) comes and goes by smoothstep over Reveal and Vanish, at least this long:
-- smoothstep's steepest is 1.5 a span, 0.333 of it a frame at 30 a second. Every eased growth is held to it too.
gilt.PANEL_FADE = 0.15
-- Anything travelling, across and down together, at most this many units a second (scaled).
gilt.TRAVEL_SPEED = 5000
-- The least Bag Scale BetterBags allows (its slider, config/catalog.lua: min = 50): ClearTime with no body assumes it.
gilt.LEAST_SCALE = 0.5
-- The share of TRAVEL_SPEED a planned motion aims for (the rest is room for its sampling).
gilt.SHARE = 0.9

-- The open's parts.
gilt.MAX_RAYS = 17
gilt.MAX_COLS = 9
gilt.MAX_RISE = 48
gilt.MAX_GLINTS = 4
-- The frame's studs (Chrome.Studs: the rest ornaments' chevron studs on its outer bar), at most this many a size.
gilt.MAX_STUDS = 6
gilt.RAY_GROW = 0.35
gilt.RAY_STAGGER = 0.5
gilt.RAY_FADE = 0.3
gilt.CELL_FADE = 0.2
-- The crest's glow and sunburst as the rest ornaments draw them (themes/next/ArtDeco.lua's crest): the glow 4/3 of the
-- crown's size across, its middle 40/96 of it above the crown's base; the sunburst 224/96 across, half as tall, its
-- root on the crown's base; at about the middle of their pulses.
gilt.HALO_SPREAD = 4 / 3
gilt.HALO_RISE = 40 / 96
gilt.HALO_ALPHA = 0.32
gilt.FAN_SPREAD = 224 / 96
gilt.FAN_ALPHA = 0.55
gilt.LIGHT_REST = 0.35
gilt.SPIRE = 0.96
gilt.SPARK_LIFE = 0.36
gilt.SPARK_SIZE = 0.34
gilt.GLINT_GROW = 0.25
gilt.GLINT_SPIN = 1.2
gilt.GLINT_IN = 0.25

-- The close's parts.
gilt.MAX_BUBBLES = 40
gilt.STILE_TILE = 8
gilt.NEEDLE_LEN = 0.88
gilt.NEEDLE_WIDTH = 0.125
gilt.SPARK_EVERY = 4
gilt.BUBBLE_FROM = 0.8
gilt.BUBBLE_TO = 1.3
gilt.SHIMMER = 0.15
gilt.SHIMMER_RATE = 2
gilt.SEAM_SHARE = 0.45
gilt.FOOT = 40
gilt.DEFAULT_TILE = 256
gilt.DEFAULT_CANVAS = 256

-- What a run takes, worst case, for any data Check takes. The open: its rays, the rise's cells and a trim a column, the
-- frame's eight pieces and its studs, the crown, its halo, its light and its spark, the glints. The close: its sheet, the frame's
-- eight pieces and its studs, the crown, its sunburst and glow, each leaf's fill, stile and fan half, the seam, the dial and its
-- needle, the bubbles.
gilt.OPEN_MOST = gilt.MAX_RAYS + gilt.MAX_RISE + gilt.MAX_COLS + 8 + gilt.MAX_STUDS + 4 + gilt.MAX_GLINTS
gilt.CLOSE_MOST = 1 + 8 + gilt.MAX_STUDS + 3 + 6 + 1 + 2 + gilt.MAX_BUBBLES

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
gilt.KEYS = { Open = true, Close = true }
gilt.OPEN_KEYS = keys({ "Reveal", "Away", "Margin", "Rays", "Rise", "Step", "Crown", "Chrome", "Glint" })
gilt.CLOSE_KEYS = keys({ "Hide", "Vanish", "Margin", "Sheet", "Chrome", "Crown", "Doors", "Seam", "Dial", "Sink",
  "Bubbles" })
local FRAME_KEYS = with({ "Slice", "Canvas", "Mirror", "Full", "Small", "Studs" })
gilt.PART_KEYS = {
  ["Open.Rays"] = with({ "Count", "Spread", "Length", "Width", "Time" }),
  ["Open.Rise"] = with({ "Tile", "Columns", "Lag", "Time" }),
  ["Open.Step"] = with({ "Height" }),
  ["Open.Crown"] = with({ "Size", "Small", "Full", "Halo", "Spark", "Light", "Mirror", "Time" }),
  ["Open.Chrome"] = with({ "Slice", "Canvas", "Mirror", "Full", "Small", "Studs", "Time" }),
  ["Open.Glint"] = with({ "Count", "Size", "Life", "Time" }),
  ["Close.Sheet"] = with({ "Tile", "In" }),
  ["Close.Chrome"] = FRAME_KEYS,
  ["Close.Crown"] = with({ "Size", "Small", "Full", "Rays", "Halo", "Light", "Mirror", "Time" }),
  ["Close.Doors"] = with({ "Tile", "Stile", "Width", "Fan", "Size", "Time" }),
  ["Close.Seam"] = with({ "Width", "Time" }),
  ["Close.Dial"] = with({ "Needle", "Size", "Sweep", "Small", "Full", "Time" }),
  ["Close.Sink"] = keys({ "Depth", "Time" }),
  ["Close.Bubbles"] = with({ "Spark", "Count", "Size", "Life", "Rise", "Wobble", "Time" }),
}
local SIDES = keys({ "Inner", "Outer", "Top", "Bottom" })
local BAND = keys({ "Out", "Width" })
local PLACE = keys({ "X", "Y" })

local N, WINDOW = "number", "window"
local FRAME_KINDS = { Texture = "texture", Alpha = N, Slice = "slice", Canvas = "positive?", Mirror = "boolean?" }
local FRAME_PARTS = { Full = "Chrome.Size", Small = "Chrome.Size", Studs = "Chrome.Studs" }
local OPEN_FRAME_KINDS = { Texture = "texture", Alpha = N, Slice = "slice", Canvas = "positive?", Mirror = "boolean?",
  Time = WINDOW }
local CROWN_KINDS = { Texture = "texture", Alpha = N, Size = "positive", Halo = "texture", Spark = "texture",
  Rays = "texture", Mirror = "boolean?", Time = WINDOW }
local PLACES = { Small = "Place", Full = "Place" }
local SCHEMA = {
  [""] = { keys = gilt.KEYS, parts = { Open = "Open", Close = "Close" } },
  Open = { keys = gilt.OPEN_KEYS, parts = { Rays = "Open.Rays", Rise = "Open.Rise", Step = "Open.Step",
    Crown = "Open.Crown", Chrome = "Open.Chrome", Glint = "Open.Glint" },
    kinds = { Reveal = WINDOW, Away = WINDOW, Margin = "nonnegative?" } },
  ["Open.Rays"] = { kinds = { Texture = "texture", Alpha = N, Count = "rays", Spread = "spread", Length = "positive",
    Width = "positive", Time = WINDOW } },
  ["Open.Rise"] = { kinds = { Texture = "texture", Alpha = N, Tile = "positive?", Columns = "columns",
    Lag = "nonnegative?", Time = WINDOW } },
  ["Open.Step"] = { kinds = { Texture = "texture", Alpha = N, Height = "positive" } },
  ["Open.Crown"] = { parts = PLACES, kinds = CROWN_KINDS },
  ["Open.Chrome"] = { parts = FRAME_PARTS, kinds = OPEN_FRAME_KINDS },
  ["Open.Glint"] = { kinds = { Texture = "texture", Alpha = N, Count = "glints", Size = "positive", Life = "life",
    Time = WINDOW } },
  Close = { keys = gilt.CLOSE_KEYS, parts = { Sheet = "Close.Sheet", Chrome = "Close.Chrome", Crown = "Close.Crown",
    Doors = "Close.Doors", Seam = "Close.Seam", Dial = "Close.Dial", Sink = "Close.Sink", Bubbles = "Close.Bubbles" },
    kinds = { Hide = N, Vanish = WINDOW, Margin = "nonnegative?" } },
  ["Close.Sheet"] = { kinds = { Texture = "texture", Alpha = N, Tile = "positive?", In = WINDOW } },
  ["Close.Chrome"] = { parts = FRAME_PARTS, kinds = FRAME_KINDS },
  ["Close.Crown"] = { parts = PLACES, kinds = CROWN_KINDS },
  ["Close.Doors"] = { kinds = { Texture = "texture", Alpha = N, Tile = "positive?", Stile = "texture",
    Width = "nonnegative", Fan = "texture", Size = "positive", Time = WINDOW } },
  ["Close.Seam"] = { kinds = { Texture = "texture", Alpha = N, Width = "positive", Time = WINDOW } },
  ["Close.Dial"] = { parts = PLACES, kinds = { Texture = "texture", Needle = "texture", Alpha = N, Size = "positive",
    Sweep = "sweep", Time = WINDOW } },
  ["Close.Sink"] = { kinds = { Depth = "nonnegative?", Time = WINDOW } },
  ["Close.Bubbles"] = { kinds = { Texture = "texture", Spark = "texture", Alpha = N, Count = "bubbles",
    Size = "positive", Life = "life", Rise = "nonnegative", Wobble = "nonnegative", Time = WINDOW } },
  ["Chrome.Size"] = { keys = SIDES, parts = { Inner = "Chrome.Band", Outer = "Chrome.Band", Top = "Chrome.Band",
    Bottom = "Chrome.Band" } },
  ["Chrome.Band"] = { keys = BAND, kinds = { Out = N, Width = "nonnegative" },
    required = { { "Out", N }, { "Width", "nonnegative" } } },
  ["Chrome.Studs"] = { keys = with({ "Size", "Full", "Small" }), parts = { Full = "Studs.List", Small = "Studs.List" },
    kinds = { Texture = "texture", Alpha = N, Size = "positive" },
    required = { { "Texture", "texture" }, { "Size", "positive" } } },
  ["Studs.List"] = { list = "Studs.Stud" },
  ["Studs.Stud"] = { keys = keys({ "Point", "X", "Y" }), kinds = { Point = "corner", X = N, Y = N },
    required = { { "Point", "corner" }, { "X", N }, { "Y", N } } },
  Place = { keys = PLACE, kinds = { X = "number?", Y = N }, required = { { "Y", N } } },
}

local function add(list, path, needs)
  for _, need in ipairs(needs) do
    table.insert(list, { path .. "." .. need[1], need[2] })
  end
end

local NEEDS = { { "Open.Reveal", WINDOW }, { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW } }
add(NEEDS, "Open.Rays", { { "Texture", "texture" }, { "Count", "rays" }, { "Spread", "spread" },
  { "Length", "positive" }, { "Width", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Open.Rise", { { "Texture", "texture" }, { "Columns", "columns" }, { "Time", WINDOW } })
add(NEEDS, "Open.Step", { { "Texture", "texture" }, { "Height", "positive" } })
add(NEEDS, "Open.Crown", { { "Texture", "texture" }, { "Size", "positive" }, { "Small", "table" }, { "Full", "table" },
  { "Halo", "texture" }, { "Spark", "texture" }, { "Time", WINDOW } })
add(NEEDS, "Open.Chrome", { { "Texture", "texture" }, { "Slice", "slice" }, { "Time", WINDOW } })
add(NEEDS, "Open.Glint", { { "Texture", "texture" }, { "Count", "glints" }, { "Size", "positive" }, { "Life", "life" },
  { "Time", WINDOW } })
add(NEEDS, "Close.Sheet", { { "Texture", "texture" }, { "In", WINDOW } })
add(NEEDS, "Close.Chrome", { { "Texture", "texture" }, { "Slice", "slice" } })
add(NEEDS, "Close.Crown", { { "Texture", "texture" }, { "Size", "positive" }, { "Small", "table" },
  { "Full", "table" }, { "Time", WINDOW } })
add(NEEDS, "Close.Doors", { { "Texture", "texture" }, { "Stile", "texture" }, { "Width", "nonnegative" },
  { "Fan", "texture" }, { "Size", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Close.Seam", { { "Texture", "texture" }, { "Width", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Close.Dial", { { "Texture", "texture" }, { "Needle", "texture" }, { "Size", "positive" },
  { "Sweep", "sweep" }, { "Small", "table" }, { "Full", "table" }, { "Time", WINDOW } })
add(NEEDS, "Close.Sink", { { "Time", WINDOW } })
add(NEEDS, "Close.Bubbles", { { "Texture", "texture" }, { "Spark", "texture" }, { "Count", "bubbles" },
  { "Size", "positive" }, { "Life", "life" }, { "Rise", "nonnegative" }, { "Wobble", "nonnegative" },
  { "Time", WINDOW } })

local MESSAGES = {
  [N] = "a number",
  ["number?"] = "a number",
  corner = "TOPINNER, TOPOUTER, BOTTOMINNER or BOTTOMOUTER",
  [WINDOW] = "two numbers from 0, the first earlier",
  spread = "degrees from 0 to 180",
  sweep = "degrees from 0 to 180",
  rays = "a whole number from 0 to " .. gilt.MAX_RAYS,
  columns = "a whole number from 1 to " .. gilt.MAX_COLS,
  glints = "a whole number from 0 to " .. gilt.MAX_GLINTS,
  bubbles = "a whole number from 0 to " .. gilt.MAX_BUBBLES,
  positive = "more than nothing",
  ["positive?"] = "more than nothing",
  nonnegative = "no less than nothing",
  ["nonnegative?"] = "no less than nothing",
  ["boolean?"] = "true or false",
  life = "more than nothing, or two numbers more than nothing, the first no larger",
  texture = "a texture",
  table = "a table",
  slice = "four numbers no less than nothing (Left, Right, Top, Bottom), each two across less than its Canvas",
}

local EPS = 1e-6

-- Infinities and NaN pass as numbers but leave corners and texture coordinates NaN (Sunfire's second review).
local function finite(x)
  return type(x) ~= "number" or (x == x and x > -math.huge and x < math.huge)
end

local function count(v)
  return type(v) == "number" and finite(v) and v >= 0 and v == math.floor(v)
end

local function isTexture(v)
  -- A Textures name or a file by path or ID: a part with none would draw nothing, silently.
  return type(v) == "string" or type(v) == "number"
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
  elseif kind == "number?" then
    return v == nil or num(v)
  elseif kind == "corner" then
    return v == "TOPINNER" or v == "TOPOUTER" or v == "BOTTOMINNER" or v == "BOTTOMOUTER"
  elseif kind == WINDOW then
    return two and v[1] >= 0 and v[1] < v[2]
  elseif kind == "spread" or kind == "sweep" then
    return num(v) and v >= 0 and v <= 180
  elseif kind == "rays" then
    return count(v) and v <= gilt.MAX_RAYS
  elseif kind == "columns" then
    return count(v) and v >= 1 and v <= gilt.MAX_COLS
  elseif kind == "glints" then
    return count(v) and v <= gilt.MAX_GLINTS
  elseif kind == "bubbles" then
    return count(v) and v <= gilt.MAX_BUBBLES
  elseif kind == "life" then
    return (num(v) and v > 0) or (two and v[1] > 0 and v[1] <= v[2])
  elseif kind == "positive" then
    return num(v) and v > 0
  elseif kind == "positive?" then
    return v == nil or (num(v) and v > 0)
  elseif kind == "nonnegative" then
    return num(v) and v >= 0
  elseif kind == "nonnegative?" then
    return v == nil or (num(v) and v >= 0)
  elseif kind == "boolean?" then
    return v == nil or type(v) == "boolean"
  elseif kind == "texture" then
    return isTexture(v)
  elseif kind == "table" then
    return type(v) == "table"
  elseif kind == "slice" then
    if type(v) ~= "table" or #v ~= 4 then return false end
    for k = 1, 4 do
      if not num(v[k]) or v[k] < 0 then return false end
    end
    return true
  end
  return false
end

local function span(w)
  return w[2] - w[1]
end

local function lifeMost(L)
  return type(L) == "table" and L[2] or L
end

local function lifeLeast(L)
  return type(L) == "table" and L[1] or 0.8 * L
end

-- The keys naming art and colours in each part (BetterBags' own Check walks Texture, Color and Colors; this one names
-- every one its theme lacks).
local ART_KEYS = { "Texture", "Halo", "Spark", "Rays", "Stile", "Fan", "Needle" }
local COLOR_KEYS = { "Color", "Light" }

-- Check returns what a Panel.Gilt gets wrong, each as "Panel.Gilt.<path>: problem" (unknown keys, non-tables, kinds,
-- what a run needs, parts without what they belong to, art and colours its theme lacks; the open's Reveal by BUDGET and
-- at least PANEL_FADE, Away from Reveal's end and at least FADE_TIME; the rays, the rise and the crown at least
-- PANEL_FADE, the frame at least FADE_TIME, each landed by Reveal's start; the crown and the frame from the rise's
-- start; the glints from the frame's end, at least 2 FADE_TIME; the close's Vanish by Hide and at least PANEL_FADE, the
-- sheet up by Vanish's start over at least FADE_TIME; the doors, the crown's fade, the dial and the bubbles from
-- Vanish's end; the seam from the doors' start; the sink from the doors' end; the doors at least PANEL_FADE, the crown's
-- fade FADE_TIME, the seam, the dial, the sink and the bubbles 2 FADE_TIME; lives of 2 FADE_TIME, within their Time; a
-- slice inside its canvas); empty for one with nothing wrong. Bad data is refused here rather than drawn some way: the
-- hooks turn themselves off for the session on any failure in a run. Names are read against theme's Palette and
-- Textures (the theme in use, NextStyle's, when none is given); a file by path or ID, or a colour given outright, is
-- what it is.
---@param spec table
---@param theme? table
---@return string[]
function gilt:Check(spec, theme)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Gilt." .. path .. ": " .. text)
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
  local function walk(node, path, id)
    local P = SCHEMA[id]
    -- A list (the studs): its entries by number, each a part of its own.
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
      if n > gilt.MAX_STUDS then
        problem(path, "at most " .. gilt.MAX_STUDS)
      elseif most ~= n then
        -- (drawn by ipairs: a hole would drop every stud after it)
        problem(path, "a list with no holes")
      end
      return
    end
    local allowed = P.keys or gilt.PART_KEYS[id]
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
    return { "Panel.Gilt: a table" }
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
    least = least or self.MIN_SPAN
    if ok(node, name, WINDOW) and span(node[name]) < least - EPS then
      problem(path, "at least " .. math.floor(least * 1000 + 0.5) / 1000 .. " long")
    end
  end
  local function order(cond, path, text)
    if cond then problem(path, text) end
  end
  -- A life at least least long, and no longer than its part's Time (it is born and dies within it).
  local function lives(node, path, least)
    if ok(node, "Life", "life") then
      if lifeLeast(node.Life) < least - EPS then
        problem(path .. ".Life", "at least " .. least .. " long")
      elseif ok(node, "Time", WINDOW) and lifeMost(node.Life) > span(node.Time) + EPS then
        problem(path .. ".Life", "no longer than its Time")
      end
    end
  end
  local FT, PF = self.FADE_TIME, self.PANEL_FADE

  -- Each frame's slice inside its canvas.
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
  local Ra, Ri, Cr, Ch, Gl = part(O, "Rays"), part(O, "Rise"), part(O, "Crown"), part(O, "Chrome"), part(O, "Glint")
  if (Ra or Ri) and not named["Open.Away"] and not fits(WINDOW, O.Away) then
    problem("Open.Away", MESSAGES[WINDOW])
  end
  needs(O, "Step", "Rise", "Open.Step", "it rides its tiers")
  needs(O, "Crown", "Rise", "Open.Crown", "it rises out of the tower's top")
  needs(O, "Chrome", "Rise", "Open.Chrome", "it frames it")
  needs(O, "Rays", "Crown", "Open.Rays", "they fan from its base")
  needs(O, "Glint", "Chrome", "Open.Glint", "they twinkle at its corners")
  local ra, ri, cr, ch, gl = win(Ra, "Time"), win(Ri, "Time"), win(Cr, "Time"), win(Ch, "Time"), win(Gl, "Time")
  long(Ra, "Time", "Open.Rays.Time", PF)
  long(Ri, "Time", "Open.Rise.Time", PF)
  long(Cr, "Time", "Open.Crown.Time", PF)
  long(Ch, "Time", "Open.Chrome.Time", FT)
  long(Gl, "Time", "Open.Glint.Time", 2 * FT)
  for _, landed in ipairs({ { ra, "Open.Rays.Time" }, { ri, "Open.Rise.Time" }, { cr, "Open.Crown.Time" },
    { ch, "Open.Chrome.Time" } }) do
    order(landed[1] and reveal and landed[1][2] > reveal[1] + EPS, landed[2], "landed by Reveal's start")
  end
  order(cr and ri and cr[1] < ri[1] - EPS, "Open.Crown.Time", "from the rise's start")
  order(ch and ri and ch[1] < ri[1] - EPS, "Open.Chrome.Time", "from the rise's start")
  -- (never at a corner of a frame not yet traced in: its top corners are the last)
  order(gl and ch and gl[1] < ch[2] - EPS, "Open.Glint.Time", "from the frame's end")
  -- (a small bag's crown stands on the frame's top band, the last traced in: it never rises out of a band not there)
  order(cr and ch and cr[1] < ch[2] - EPS, "Open.Crown.Time", "from the frame's end")
  lives(Gl, "Open.Glint", 2 * FT)
  if reveal and fits(WINDOW, O.Away) and O.Away[1] < reveal[2] - EPS then
    problem("Open.Away", "from no earlier than Reveal's end")
  end
  -- The panel's title, buttons and items come out from under the window over Away (Troll review 2).
  long(O, "Away", "Open.Away", FT)
  long(O, "Reveal", "Open.Reveal", PF)

  local C = part(spec, "Close")
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide + EPS then
    problem("Close.Vanish", "ends by Hide")
  end
  long(C, "Vanish", "Close.Vanish", PF)
  local Sh, Cc, Do, Se, Di, Si, Bu = part(C, "Sheet"), part(C, "Crown"), part(C, "Doors"), part(C, "Seam"),
    part(C, "Dial"), part(C, "Sink"), part(C, "Bubbles")
  needs(C, "Chrome", "Sheet", "Close.Chrome", "it frames it")
  needs(C, "Crown", "Sheet", "Close.Crown", "it stands on it")
  needs(C, "Doors", "Sheet", "Close.Doors", "they close over it")
  needs(C, "Dial", "Sheet", "Close.Dial", "it rides the car")
  needs(C, "Seam", "Doors", "Close.Seam", "it glows where they meet")
  needs(C, "Bubbles", "Sheet", "Close.Bubbles", "they rise from the car")
  needs(C, "Sheet", "Sink", "Close.Sheet", "it goes by it")
  needs(C, "Sink", "Sheet", "Close.Sink", "it sinks the car")
  local vanish = C and win(C, "Vanish")
  local inW, cc, dr, se, di, si, bu = win(Sh, "In"), win(Cc, "Time"), win(Do, "Time"), win(Se, "Time"),
    win(Di, "Time"), win(Si, "Time"), win(Bu, "Time")
  long(Sh, "In", "Close.Sheet.In", FT)
  order(inW and vanish and inW[2] > vanish[1] + EPS, "Close.Sheet.In", "up by Vanish's start")
  -- Nothing moves or lights over the sheet before the panel under it has gone (Avalanche's rule).
  for _, after in ipairs({ { dr, "Close.Doors.Time" }, { cc, "Close.Crown.Time" }, { di, "Close.Dial.Time" },
    { bu, "Close.Bubbles.Time" } }) do
    order(after[1] and vanish and after[1][1] < vanish[2] - EPS, after[2], "from Vanish's end")
  end
  order(se and dr and se[1] < dr[1] - EPS, "Close.Seam.Time", "from the doors' start")
  -- (reviews: lit early it glowed over a gap between the leaves, 42 wide on a body 400 wide from FADE_TIME before
  -- they meet: never more than half FADE_TIME before)
  order(se and dr and se[1] < dr[2] - FT / 2 - EPS, "Close.Seam.Time", "from half FADE_TIME before the doors' end")
  if si then
    if dr then
      order(si[1] < dr[2] - EPS, "Close.Sink.Time", "from the doors' end")
    elseif vanish then
      order(si[1] < vanish[2] - EPS, "Close.Sink.Time", "from Vanish's end")
    end
  end
  long(Do, "Time", "Close.Doors.Time", PF)
  long(Cc, "Time", "Close.Crown.Time", FT)
  long(Se, "Time", "Close.Seam.Time", 2 * FT)
  long(Di, "Time", "Close.Dial.Time", 2 * FT)
  long(Si, "Time", "Close.Sink.Time", 2 * FT)
  long(Bu, "Time", "Close.Bubbles.Time", 2 * FT)
  lives(Bu, "Close.Bubbles", 2 * FT)
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4

---@class NextGiltRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesGiltRun')
end

function gilt:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function gilt:Spec()
  return style.Theme.Panel.Gilt or nil
end

function gilt:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function gilt:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

local newRun

function gilt:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function gilt:OpenTime()
  return self:OpenLock()
end

function gilt:CloseTime()
  return self:Spec().Close.Hide
end

-- ClearTime(phase, panel) is when the phase's last part has gone, for the panel's body: no run lingers past it. With no
-- panel, for a body as tall and as wide as UIParent (the most a panel's body can be), at full scale and at LEAST_SCALE.
function gilt:ClearTime(phase, panel)
  local S = self:Spec()
  if panel ~= nil then
    return newRun(S, phase, panel):bound()
  end
  local clear = 0
  for _, scale in ipairs({ 1, gilt.LEAST_SCALE }) do
    local body = { BodyRect = function()
      return 0, UIParent:GetHeight(), UIParent:GetHeight(), UIParent:GetWidth(), scale
    end }
    clear = math.max(clear, newRun(S, phase, body):bound())
  end
  return clear
end

function gilt:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(69)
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
  return range[1] + (range[2] - range[1]) * gilt.Random()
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

-- ramp is a linear fade from a to b (a window of nothing steps at a).
local function ramp(a, b, x)
  if b - a <= 0 then
    return x >= a and 1 or 0
  end
  return clamp((x - a) / (b - a), 0, 1)
end

local function lifeOf(L)
  if type(L) == "table" then
    return between(L)
  end
  return L * (0.8 + 0.2 * gilt.Random())
end

local function hyp(x, y)
  return math.sqrt(x * x + y * y)
end

-- take hands out a pooled texture with nothing left of its last run: no gradient (SetVertexColor replaces one, as the
-- client does: warcraft.wiki.gg Region:SetVertexColor; BetterBags' mock likewise), the whole of its art, its corners
-- where its rect puts them, hidden.
local function take(drawLayer, sublevel)
  local t = table.remove(gilt.pool)
  if t == nil then
    local layer = gilt:Layer()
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
-- now (colorName names one in place of the part's Color), remembering its own alpha and light.
function runProto:paint(t, spec, blend, colorName, art, wrapH, wrapV)
  t:SetTexture(style:TexturePath(art or spec.Texture), wrapH or "CLAMP", wrapV or "CLAMP")
  t:SetBlendMode(spec.BlendMode or blend)
  local c = { style:RGBA(colorName or spec.Color or "White", spec.Alpha) }
  self.own[t] = c[4]
  self.lum[t] = (c[1] + c[2] + c[3]) / 3
  return c
end

-- owns returns each texture the run took and the alpha it is drawn at full strength, and its light (its colour's).
function runProto:owns()
  return self.own, self.lum
end

local function tint(t, c, strength)
  t:SetVertexColor(c[1], c[2], c[3], c[4] * strength)
end

-- shade lights a texture quad drew with a gradient between its corners' own strengths (each corner's g, times mul), by
-- the vertex slots quad reports (UL, LL, UR, LR): HORIZONTAL when the two left slots match and the two right ones do
-- (its first colour on UL and LL), else VERTICAL (its first colour at the bottom, LL and LR), so the gradient lights the
-- right way on the screen whichever way the corners landed (Mag'har review 1 and 2).
local function shade(t, c, a, b, cc, d, mul)
  local rgb = { c[1], c[2], c[3] }
  if math.abs(a.g - b.g) <= 1e-9 and math.abs(cc.g - d.g) <= 1e-9 then
    t:SetGradient("HORIZONTAL", style:CreateColor(rgb, c[4] * a.g * mul), style:CreateColor(rgb, c[4] * cc.g * mul))
  else
    t:SetGradient("VERTICAL", style:CreateColor(rgb, c[4] * b.g * mul), style:CreateColor(rgb, c[4] * a.g * mul))
  end
end

-- Draw layers. The open: the rise's cells, its trims, the rays, the frame, the crown's halo, the crown and its light;
-- the spark and the glints over all (OVERLAY). The close: the sheet, the leaves, their stiles and fans, the seam, the
-- frame, the crown and the dial, the needle; the bubbles over all.
local OPEN_LAYERS = { cell = 0, step = 1, ray = 2, frame = 3, stud = 4, halo = 5, crown = 6, light = 7, spark = 0,
  glint = 1 }
local CLOSE_LAYERS = { sheet = 0, leaf = 1, stile = 2, fan = 3, seam = 4, frame = 5, stud = 6, halo = 6, crown = 7, dial = 7,
  needle = 7, bubble = 0 }

-- newRun makes a run of a phase over a panel's body, nothing taken or drawn yet.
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
    rays = {}, cells = {}, steps = {}, glints = {}, leaves = {}, bubbles = {}, studs = {}, taken = {}, own = {},
    lum = {},
    -- The panel's strength as it begins: a panel closed part shown is drawn away at that strength.
    strength = phase == "Close" and panel.frame and panel.frame:GetAlpha() or 1,
  }, { __index = runProto })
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
  run.yb = math.min(top - height, math.max(top - height - run.margin, 0))
  run.yt = math.max(top, math.min(top + run.margin, sh))
  -- The room on the screen (for what is worked out there: the light).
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
  run.most = gilt.TRAVEL_SPEED * scale
  run.vmax = run.most * gilt.SHARE
  run.clear = run.part
  return run
end

function gilt:Begin(panel, phase)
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

-- holdS keeps a point of the screen at x, y, ex and ey its half extents, inside the room (on the screen).
function runProto:holdS(x, y, ex, ey)
  return clamp(x, self.sxl + ex, math.max(self.sxl + ex, self.sxr - ex)),
    clamp(y, self.yb + ey, math.max(self.yb + ey, self.yt - ey))
end

-- screenX turns an unmirrored x into where it is on the screen, and back (the same both ways).
function runProto:screenX(x)
  return self.mirrored and 2 * self.axis - x or x
end

-- windings returns the signed doubled areas of the two triangles the client draws of a quad (UL LL UR, LR UR LL).
local function windings(a, b, c, d)
  return (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x), (c.x - d.x) * (b.y - d.y) - (c.y - d.y) * (b.x - d.x)
end

-- quad draws a texture with its corners UL a, LL b, UR c, LR d (mirrored). A quad with a corner across the diagonal the
-- client splits it along is named round by one, split along its other diagonal (Chisel's review); then it is turned
-- over when both triangles come out the wrong way round, keeping the diagonal it is split along (b to c): a and d stay,
-- b and c trade places (Hunt's fix). A corner's g (its strength, for shade) goes with it.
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

-- sq draws a quad whose corners are given on the screen (its art as given on both sides: the light never mirrors).
function runProto:sq(t, a, b, c, d)
  local function back(p)
    return { x = self:screenX(p.x), y = p.y, u = p.u, v = p.v, g = p.g }
  end
  return self:quad(t, back(a), back(b), back(c), back(d))
end

-- rect draws an upright rectangle from l to r and b to tp, its art u0 to u1 across and v0 (top) to v1 down (its
-- strength gt at the top and gb at the bottom, for shade), cut to the box clip (l, r, b, t) with its art cut to match
-- (never stretched); on the screen (screen true) or unmirrored. Hidden (nil returned) when nothing of it is left.
function runProto:rect(t, l, r, b, tp, u0, u1, v0, v1, clip, screen, gt, gb)
  local cl, cr = math.max(l, clip[1]), math.min(r, clip[2])
  local cb, ct = math.max(b, clip[3]), math.min(tp, clip[4])
  if cr - cl <= EPS or ct - cb <= EPS then
    t:Hide()
    return nil
  end
  local function U(x) return r - l > EPS and u0 + (u1 - u0) * (x - l) / (r - l) or u0 end
  local function V(y) return tp - b > EPS and v0 + (v1 - v0) * (tp - y) / (tp - b) or v0 end
  local function G(y)
    if gt == nil then return 1 end
    return tp - b > EPS and gb + (gt - gb) * (y - b) / (tp - b) or gt
  end
  local A = { x = cl, y = ct, u = U(cl), v = V(ct), g = G(ct) }
  local B = { x = cl, y = cb, u = U(cl), v = V(cb), g = G(cb) }
  local Cc = { x = cr, y = ct, u = U(cr), v = V(ct), g = G(ct) }
  local D = { x = cr, y = cb, u = U(cr), v = V(cb), g = G(cb) }
  if screen then
    return self:sq(t, A, B, Cc, D)
  end
  return self:quad(t, A, B, Cc, D)
end

-- roomBox returns the room as a clip box, on the screen or unmirrored.
function runProto:roomBox(screen)
  if screen then
    return { self.sxl, self.sxr, self.yb, self.yt }
  end
  return { self.xl, self.xr, self.yb, self.yt }
end

-- grid returns the body cut into cols by rows cells: its column and row lines (xs from the left, ys from the top), its
-- vertices and cells { i, j, v } from 1, v its corners UL, LL, UR, LR, carrying the art where it lies (tile units, else
-- the body's share).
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
  return { cells = cells, cols = cols, rows = rows, xs = xs, ys = ys, verts = verts, ch = ch }
end

-- ===== The frame =====

-- frameOf lays a phase's frame out at rest: its rect (unmirrored, uncut: l, r, t, b), its bands (bl, br, bt, bb), the
-- rect the room leaves of it (cl, cr, ct, cb), and its texture coordinates by the nine slices. Without a Chrome, the
-- body's rect with no bands.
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
    -- (a rect turned inside out by odd data is a line; bands wider than it share it)
    if R.r < R.l then R.l, R.r = (R.l + R.r) / 2, (R.l + R.r) / 2 end
    if R.t < R.b then R.t, R.b = (R.t + R.b) / 2, (R.t + R.b) / 2 end
    local kx = (wi + wo > R.r - R.l and wi + wo > 0) and (R.r - R.l) / (wi + wo) or 1
    local ky = (wt + wb > R.t - R.b and wt + wb > 0) and (R.t - R.b) / (wt + wb) or 1
    R.bl, R.br, R.bt, R.bb = wi * kx, wo * kx, wt * ky, wb * ky
    local cv = F.Canvas or gilt.DEFAULT_CANVAS
    R.sl, R.sr, R.st, R.sb = F.Slice[1] / cv, F.Slice[2] / cv, F.Slice[3] / cv, F.Slice[4] / cv
    R.flip = self.mirrored and F.Mirror == false
  end
  R.cl, R.cr = clamp(R.l, self.xl, self.xr), clamp(R.r, self.xl, self.xr)
  R.cb, R.ct = clamp(R.b, self.yb, self.yt), clamp(R.t, self.yb, self.yt)
  return R
end

-- sliceU and sliceV map a point of a rect with bands to the nine slices' texture coordinates: a band to its slice, the
-- middle to the middle (piecewise linear: exact on every piece, each lying within one slice).
local function sliceU(R, x, bl, br)
  local a, b = R.l + bl, R.r - br
  local u
  if x < a and bl > 0 then
    u = (x - R.l) / bl * R.sl
  elseif x > b and br > 0 then
    u = 1 - R.sr + (x - b) / br * R.sr
  elseif b - a > 0 then
    u = R.sl + clamp((x - a) / (b - a), 0, 1) * (1 - R.sl - R.sr)
  else
    u = R.sl
  end
  return R.flip and 1 - u or u
end

local function sliceV(R, y, bt, bb)
  local a, b = R.t - bt, R.b + bb
  if y > a and bt > 0 then
    return (R.t - y) / bt * R.st
  elseif y < b and bb > 0 then
    return 1 - R.sb + (b - y) / bb * R.sb
  elseif a - b > 0 then
    return R.st + clamp((a - y) / (a - b), 0, 1) * (1 - R.st - R.sb)
  end
  return R.st
end

-- framePieces cuts a frame's bands into the nine slices but the middle, each cut to the room; each piece its four
-- corners (UL, LL, UR, LR: x, y, u, v).
local function framePieces(R)
  local bl, br, bt, bb = R.bl, R.br, R.bt, R.bb
  local X = { R.l, R.l + bl, R.r - br, R.r }
  local Y = { R.t, R.t - bt, R.b + bb, R.b }
  local out = {}
  local function cut(list, lo, hi)
    local c = {}
    for k, v in ipairs(list) do c[k] = clamp(v, lo, hi) end
    return c
  end
  local cx, cy = cut(X, R.cl, R.cr), cut(Y, R.cb, R.ct)
  local function corner(x, y)
    return { x = x, y = y, u = sliceU(R, x, bl, br), v = sliceV(R, y, bt, bb) }
  end
  for row = 1, 3 do
    for col = 1, 3 do
      if not (row == 2 and col == 2) then
        local x0, x1, y0, y1 = cx[col], cx[col + 1], cy[row], cy[row + 1]
        table.insert(out, { corner(x0, y0), corner(x0, y1), corner(x1, y0), corner(x1, y1),
          empty = x1 - x0 <= EPS or y0 - y1 <= EPS })
      end
    end
  end
  return out
end

-- framesOf takes a texture for each of a frame's pieces.
function runProto:framesOf(F, R, sublevel)
  local frame = { pieces = {} }
  if F == nil then
    return frame
  end
  for _, q in ipairs(framePieces(R)) do
    q.texture = self:take(sublevel)
    q.color = self:paint(q.texture, F, "BLEND")
    table.insert(frame.pieces, q)
  end
  return frame
end

-- studsOf takes a texture for each of a frame's studs at this size and lays it out where the rest ornament puts it
-- (BetterBags next/ornaments.lua: a corner piece Size square by its own corner, X toward the body's middle, Y down),
-- unmirrored (its art flips on a panel on the left as the ornament's does).
function runProto:studsOf(F, sublevel)
  local St = F and F.Studs
  if St == nil then
    return
  end
  -- (each size falls back on the other, as the frame's bands do)
  local list = (self.small and St.Small or St.Full) or St.Full or St.Small or {}
  local size = St.Size * self.s
  -- (its art flips on a panel on the left as the frame's does, unless Mirror is false)
  local u0, u1 = 0, 1
  if self.mirrored and F.Mirror == false then u0, u1 = 1, 0 end
  for _, p in ipairs(list) do
    local inner, top = p.Point:find("INNER") ~= nil, p.Point:find("TOP") == 1
    local l = inner and self.bodyLeft + p.X * self.s or self.right - p.X * self.s - size
    local b = top and self.bodyTop - p.Y * self.s - size or self.bottom - p.Y * self.s
    local st = { l = l, r = l + size, b = b, t = b + size, u0 = u0, u1 = u1, texture = self:take(sublevel) }
    st.color = self:paint(st.texture, St, "BLEND")
    table.insert(self.studs, st)
  end
end

-- ===== The crown's place (shared by both phases) =====

-- crownOf lays a crown out where it rests: its size, its middle (its place's X units from the body's inner side, as
-- the rest crest is placed: BetterBags' ornaments place a piece by a corner, so it is not the body's middle but at one
-- width; the body's middle without X), unmirrored (x) and on the screen (sx), its base line, whether its art flips (a
-- panel on the left, unless Mirror is false, as the ornaments' does).
function runProto:crownOf(Cr)
  local size = Cr.Size * self.s
  local place = (self.small and Cr.Small or Cr.Full) or Cr.Full or Cr.Small
  local x = place.X and self.bodyLeft + place.X * self.s or self.cx
  return { size = size, x = x, sx = self:screenX(x), base = self.bodyTop + place.Y * self.s,
    flip = self.mirrored and Cr.Mirror ~= false }
end

-- crownRect returns where a crown's art goes (l, r; unmirrored when it flips, else on the screen), its art's ends
-- across and whether it is drawn on the screen.
function runProto:crownRect(K)
  if K.flip then
    return K.x - K.size / 2, K.x + K.size / 2, 0, 1, false
  end
  return K.sx - K.size / 2, K.sx + K.size / 2, 0, 1, true
end

-- ===== The open =====

function runProto:awayAt(t)
  return 1 - ramp(self.away[1], self.away[2], t)
end

-- handAt returns how much of the crest's light the engine still gives at t: where the crown stands over the world (a
-- small bag's, on the frame), the panel's own glow and sunburst come in under it over Reveal, so the engine's crest
-- lights give way as they come (the two together never past the rest's own); on the body, all of it (the panel's
-- lie under the engine's cells until Away).
function runProto:handAt(t)
  local K = self.crown
  if K == nil or K.base < self.bodyTop - EPS then
    return 1
  end
  return 1 - smoothstep(self.reveal[1], self.reveal[2], t)
end

function runProto:beginOpen()
  local O, s = self.timing, self.s
  self.reveal = { O.Reveal[1], O.Reveal[2] }
  self.away = O.Away and { O.Away[1], O.Away[2] } or { math.huge, math.huge }
  local Ra, Ri, St, Cr, Ch, Gl = O.Rays, O.Rise, O.Step, O.Crown, O.Chrome, O.Glint
  if Ri then
    local cols, rows = 1, 1
    if self.w > 0 and self.h > 0 then
      cols = Ri.Columns
      rows = clamp(math.floor(self.h / (self.w / cols) + 0.5), 1, math.floor(gilt.MAX_RISE / cols))
    end
    local L = self:grid(cols, rows, Ri.Tile)
    self.lattice = L
    self.cells = L.cells
    for _, c in ipairs(L.cells) do
      c.texture = self:take(OPEN_LAYERS.cell)
      c.color = self:paint(c.texture, Ri, "BLEND", nil, nil, "REPEAT", "REPEAT")
    end
    -- Each cell's start: its row from the bottom plus Lag rows a column from the middle, spread over Time.
    local lag = Ri.Lag or 1
    local dmax = (cols - 1) / 2
    self.cellFade = math.max(gilt.FADE_TIME, gilt.CELL_FADE * span(Ri.Time))
    self.riseK = rows - 1 + lag * dmax
    self.riseD = math.max(span(Ri.Time) - self.cellFade, 0)
    self.lag, self.mid = lag, (cols + 1) / 2
    if St then
      local H = math.min(St.Height * s, self.roomH)
      for i = 1, cols do
        local d = math.abs(i - self.mid)
        local st = { i = i, d = d, H = H, texture = self:take(OPEN_LAYERS.step) }
        st.color = self:paint(st.texture, St, "BLEND")
        self:planStep(st)
        table.insert(self.steps, st)
      end
    end
  end
  if Ch then
    self.frameRect = self:frameOf(Ch)
    self.frame = self:framesOf(Ch, self.frameRect, OPEN_LAYERS.frame)
    self:studsOf(Ch, OPEN_LAYERS.stud)
  end
  if Cr then
    local K = self:crownOf(Cr)
    -- Rising from Size below its place, less where TRAVEL_SPEED would not let it come so far (smoothstep: 1.5 a span
    -- at its steepest).
    K.drop = math.min(K.size, self.vmax * span(Cr.Time) / 1.5)
    K.texture = self:take(OPEN_LAYERS.crown)
    K.color = self:paint(K.texture, Cr, "BLEND")
    K.halo = self:take(OPEN_LAYERS.halo)
    K.haloColor = self:paint(K.halo, Cr, "ADD", Cr.Light or Cr.Color, Cr.Halo)
    K.light = self:take(OPEN_LAYERS.light)
    K.lightColor = self:paint(K.light, Cr, "ADD", Cr.Light or Cr.Color)
    K.spark = self:take(OPEN_LAYERS.spark, "OVERLAY")
    K.sparkColor = self:paint(K.spark, Cr, "ADD", Cr.Light or Cr.Color, Cr.Spark)
    K.haloSize = gilt.HALO_SPREAD * K.size
    K.sparkHalf = math.min(gilt.SPARK_SIZE * K.size / 2, math.min(self.roomW, self.roomH) / (2 * math.sqrt(2)))
    K.sparkX, K.sparkY = self:holdS(K.sx, K.base + gilt.SPIRE * K.size, K.sparkHalf * math.sqrt(2),
      K.sparkHalf * math.sqrt(2))
    K.turn = math.pi / 4 * gilt.Random()
    self.crown = K
  end
  if Ra and self.crown then
    self:planRays(Ra)
  end
  if Gl and self.frameRect then
    self:planGlints(Gl)
  end
end

-- ===== The rays =====

function runProto:planRays(Ra)
  local s, n = self.s, Ra.Count
  self.rayW = math.min(Ra.Width * s, self.roomW, self.roomH)
  self.rayLen = Ra.Length * s
  local hw = self.rayW / 2
  self.rootX, self.rootY = self:holdS(self.crown.sx, self.crown.base, hw, hw)
  self.rayE0 = 0
  self.rayFade = math.max(gilt.FADE_TIME, gilt.RAY_FADE * span(Ra.Time))
  local mid = (n + 1) / 2
  for i = 1, n do
    local share = n > 1 and (i - 1) / (n - 1) - 0.5 or 0
    local ray = { angle = math.rad(Ra.Spread) * share, texture = self:take(OPEN_LAYERS.ray) }
    ray.color = self:paint(ray.texture, Ra, "ADD")
    local d = mid > 1 and math.abs(i - mid) / (mid - 1) or 0
    ray.lit = Ra.Time[1] + d * gilt.RAY_STAGGER * span(Ra.Time)
    self.rays[i] = ray
  end
  -- Each corner of every ray within TRAVEL_SPEED (sampled over the fan's time: its turn, its growth and the room's
  -- shortening together); where it is not, the fan starts part open (it travels less far, never later).
  local steps, T1, D = 32, Ra.Time[1], span(Ra.Time)
  for _ = 1, 4 do
    local most, was = 0, {}
    for k = 0, steps do
      local t = T1 + D * k / steps
      for i = 1, n do
        local c = self:rayCorners(i, t)
        local w = was[i]
        if w then
          for m = 1, 4 do most = math.max(most, hyp(c[m][1] - w[m][1], c[m][2] - w[m][2]) * steps / D) end
        end
        was[i] = c
      end
    end
    if most <= self.vmax then break end
    self.rayE0 = 1 - (1 - self.rayE0) * self.vmax / most * 0.95
  end
end

-- rayAt returns ray i's root on the screen, its angle (from upright, toward the screen's right) and its length at t.
function runProto:rayAt(i, t)
  local Ra = self.timing.Rays
  local E = self.rayE0 + (1 - self.rayE0) * smoothstep(Ra.Time[1], Ra.Time[2], t)
  local ang = self.rays[i].angle * E
  local dx, dy = math.sin(ang), math.cos(ang)
  local nx, ny = dy, -dx
  local hw = self.rayW / 2
  local len = self.rayLen * (gilt.RAY_GROW + (1 - gilt.RAY_GROW) * E)
  -- (shortened so both its tip corners stay in the room: its root's are, by where its root is held)
  for side = -1, 1, 2 do
    local px, py = self.rootX + side * nx * hw, self.rootY + side * ny * hw
    if dx > EPS then len = math.min(len, (self.sxr - px) / dx) elseif dx < -EPS then len = math.min(len,
      (self.sxl - px) / dx) end
    if dy > EPS then len = math.min(len, (self.yt - py) / dy) elseif dy < -EPS then len = math.min(len,
      (self.yb - py) / dy) end
  end
  return self.rootX, self.rootY, ang, math.max(len, 0)
end

-- rayCorners returns ray i's corners on the screen at t: UL (tip, left), LL (root, left), UR, LR.
function runProto:rayCorners(i, t)
  local x, y, ang, len = self:rayAt(i, t)
  local dx, dy = math.sin(ang), math.cos(ang)
  local nx, ny = dy, -dx
  local hw = self.rayW / 2
  return { { x - nx * hw + dx * len, y - ny * hw + dy * len }, { x - nx * hw, y - ny * hw },
    { x + nx * hw + dx * len, y + ny * hw + dy * len }, { x + nx * hw, y + ny * hw } }
end

-- ===== The rise =====

-- cellStart returns when a cell begins to light: its row from the bottom plus Lag rows for each column it is from the
-- middle, as a share of the rise's time.
function runProto:cellStart(c)
  local Ri = self.timing.Rise.Time
  local k = (self.lattice.rows - c.j) + self.lag * math.abs(c.i - self.mid)
  return Ri[1] + (self.riseK > 0 and k / self.riseK or 0) * self.riseD
end

-- front returns how many rows of column d's are half lit at t (fractional: its trim's place, in rows from the bottom).
function runProto:front(d, t)
  local Ri = self.timing.Rise.Time
  if self.riseD <= 0 or self.riseK <= 0 then
    return t >= Ri[1] + self.cellFade / 2 and self.lattice.rows or 0
  end
  local u = (t - Ri[1]) * self.riseK / self.riseD - self.lag * d
  local phi = self.cellFade * self.riseK / self.riseD
  return clamp(u - phi / 2 + 1, 0, self.lattice.rows)
end

-- planStep works a trim's way out: from when its front leaves the bottom, at the front's speed or TRAVEL_SPEED's share
-- (the slower: then behind it), to when it reaches the top (closed form).
function runProto:planStep(st)
  local Ri = self.timing.Rise.Time
  local L = self.lattice
  local rows, ch = L.rows, L.ch
  local K, D = self.riseK, self.riseD
  if D > 0 and K > 0 then
    local phi = self.cellFade * K / D
    local rate = ch * K / D
    st.v = math.min(rate, self.vmax)
    st.t0 = math.max(Ri[1], Ri[1] + (self.lag * st.d + phi / 2 - 1) * D / K)
    st.y0 = self:front(st.d, st.t0) * ch
    st.top = st.t0 + (rows * ch - st.y0) / math.max(st.v, EPS)
  else
    st.v, st.t0, st.y0, st.top = 0, Ri[1], 0, Ri[1] + self.cellFade / 2
  end
end

-- stepAt returns a trim's height above the body's bottom at t and its strength.
function runProto:stepAt(st, t)
  local L = self.lattice
  local y = math.min(self:front(st.d, t) * L.ch, st.y0 + st.v * math.max(t - st.t0, 0))
  local FT = gilt.FADE_TIME
  local a = math.min(ramp(st.t0, st.t0 + FT, t), 1 - ramp(st.top, st.top + FT, t), self:awayAt(t))
  return y, a
end

-- ===== The crown =====

-- crownAt returns how far below its place the crown is at t, its strength, its halo's and its light's at its bottom and
-- top.
function runProto:crownAt(t)
  local Cr = self.timing.Crown
  local K = self.crown
  local T1, T2 = Cr.Time[1], Cr.Time[2]
  local FT = gilt.FADE_TIME
  local off = K.drop * (1 - smoothstep(T1, T2, t))
  local away = self:awayAt(t)
  local a = math.min(ramp(T1, T1 + FT, t), away)
  local halo = math.min(ramp(T1, T1 + 2 * FT, t), away)
  local ls = math.max(T1, T2 - 1.5 * FT)
  local dim = 1 - (1 - gilt.LIGHT_REST) * ramp(T2 + FT, T2 + 3 * FT, t)
  local gb = math.min(ramp(ls, ls + FT, t), dim, away)
  local gt = math.min(ramp(ls + FT / 2, ls + 1.5 * FT, t), dim, away)
  return off, a, halo, gb, gt
end

-- sparkAt returns the spire's glint's half size, turn and strength at t.
function runProto:sparkAt(t)
  local K = self.crown
  local born = self.timing.Crown.Time[2]
  local life = gilt.SPARK_LIFE
  if t < born or t >= born + life then
    return 0, 0, 0
  end
  local FT = gilt.FADE_TIME
  local a = math.min(ramp(born, born + FT, t), 1 - ramp(born + life - FT, born + life, t))
  local f = (t - born) / life
  return K.sparkHalf * math.min(a, gilt.GLINT_GROW + (1 - gilt.GLINT_GROW) * math.sin(math.pi * f)),
    K.turn + gilt.GLINT_SPIN * (t - born), a
end

-- ===== The glints =====

function runProto:planGlints(Gl)
  local R = self.frameRect
  local half = math.min(Gl.Size * self.s / 2, math.min(self.roomW, self.roomH) / (2 * math.sqrt(2)))
  local l, r = math.min(self:screenX(R.cl), self:screenX(R.cr)), math.max(self:screenX(R.cl), self:screenX(R.cr))
  local inset = gilt.GLINT_IN * half
  -- (only at corners of sides with a band: a full bag's outer side is the screen's edge, with none: review 3)
  local il, ol = R.bl > EPS, R.br > EPS
  local innerX = self.mirrored and r - inset or l + inset
  local outerX = self.mirrored and l + inset or r - inset
  local spots = {}
  -- (corners only: a spot on the top band's middle met the crown's spire spark on a full bag, second review 1)
  for _, spot in ipairs({ { innerX, R.ct - inset, il }, { outerX, R.cb + inset, ol }, { outerX, R.ct - inset, ol },
    { innerX, R.cb + inset, il } }) do
    if spot[3] then table.insert(spots, spot) end
  end
  local T1, D = Gl.Time[1], span(Gl.Time)
  local n = math.min(Gl.Count, #spots)
  for k = 1, n do
    local x, y = self:holdS(spots[k][1], spots[k][2], half * math.sqrt(2), half * math.sqrt(2))
    local life = math.min(lifeOf(Gl.Life), D)
    local share = n > 1 and (k - 1) / (n - 1) or 0
    local g = { x = x, y = y, half = half, life = life, born = T1 + share * (D - life),
      turn = math.pi / 4 * gilt.Random(), texture = self:take(OPEN_LAYERS.glint, "OVERLAY") }
    g.color = self:paint(g.texture, Gl, "ADD")
    table.insert(self.glints, g)
  end
end

-- glintAt returns a glint's half size, its turn and its strength at t.
function runProto:glintAt(g, t)
  local FT = gilt.FADE_TIME
  local stop = g.born + g.life
  if t < g.born or t >= stop then
    return 0, 0, 0
  end
  local f = (t - g.born) / g.life
  local a = math.min(ramp(g.born, g.born + FT, t), 1 - ramp(stop - FT, stop, t))
  -- (growing out of nothing and back as it fades: no size jumps at either end)
  return g.half * math.min(a, gilt.GLINT_GROW + (1 - gilt.GLINT_GROW) * math.sin(math.pi * f)), g.turn
    + gilt.GLINT_SPIN * (t - g.born), a
end

-- turned draws a square half by half about x, y on the screen, turned by ang.
function runProto:turned(t, x, y, half, ang)
  local c, s = math.cos(ang), math.sin(ang)
  local function at(dx, dy, u, v)
    return { x = x + dx * c - dy * s, y = y + dx * s + dy * c, u = u, v = v }
  end
  return self:sq(t, at(-half, half, 0, 0), at(-half, -half, 0, 1), at(half, half, 1, 0), at(half, -half, 1, 1))
end

-- traceAt returns how far a point at height y of the frame has traced in at t.
function runProto:traceAt(y, t)
  local Ch = self.timing.Chrome.Time
  local R = self.frameRect
  local f = R.t - R.b > EPS and clamp((y - R.b) / (R.t - R.b), 0, 1) or 0
  local from = Ch[1] + f * math.max(span(Ch) - gilt.FADE_TIME, 0)
  return math.min(ramp(from, from + gilt.FADE_TIME, t), self:awayAt(t))
end

function runProto:drawOpen(t)
  local Ri = self.timing.Rise
  if Ri and self.lattice then
    local away = self:awayAt(t)
    for _, c in ipairs(self.cells) do
      local s0 = self:cellStart(c)
      local a = math.min(ramp(s0, s0 + self.cellFade, t), away)
      if a <= 0 then
        c.texture:Hide()
      else
        self:quad(c.texture, c.v[1], c.v[2], c.v[3], c.v[4])
        tint(c.texture, c.color, a)
      end
    end
    local L = self.lattice
    local box = self:roomBox(true)
    for _, st in ipairs(self.steps) do
      local y, a = self:stepAt(st, t)
      if a <= 0 then
        st.texture:Hide()
      else
        local yc = clamp(self.bottom + y, self.yb + st.H / 2, math.max(self.yb + st.H / 2, self.yt - st.H / 2))
        local x0, x1 = self:screenX(L.xs[st.i - 1]), self:screenX(L.xs[st.i])
        if self:rect(st.texture, math.min(x0, x1), math.max(x0, x1), yc - st.H / 2, yc + st.H / 2, 0, 1, 0, 1, box,
          true) then
          tint(st.texture, st.color, a)
        end
      end
    end
  end
  if #self.rays > 0 then
    local away = math.min(self:awayAt(t), self:handAt(t))
    for i, ray in ipairs(self.rays) do
      local a = math.min(ramp(ray.lit, ray.lit + self.rayFade, t), away)
      if a <= 0 then
        ray.texture:Hide()
      else
        local c = self:rayCorners(i, t)
        self:sq(ray.texture, { x = c[1][1], y = c[1][2], u = 0, v = 0 }, { x = c[2][1], y = c[2][2], u = 0, v = 1 },
          { x = c[3][1], y = c[3][2], u = 1, v = 0 }, { x = c[4][1], y = c[4][2], u = 1, v = 1 })
        tint(ray.texture, ray.color, a)
      end
    end
  end
  if self.frame then
    for _, q in ipairs(self.frame.pieces) do
      local g = {}
      for k = 1, 4 do g[k] = self:traceAt(q[k].y, t) end
      if q.empty or math.max(g[1], g[2], g[3], g[4]) <= 0 then
        q.texture:Hide()
      else
        local p = {}
        for k = 1, 4 do p[k] = { x = q[k].x, y = q[k].y, u = q[k].u, v = q[k].v, g = g[k] } end
        local a1, b1, c1, d1 = self:quad(q.texture, p[1], p[2], p[3], p[4])
        shade(q.texture, q.color, a1, b1, c1, d1, 1)
      end
    end
  end
  for _, st in ipairs(self.studs) do
    local gt, gb = self:traceAt(st.t, t), self:traceAt(st.b, t)
    local a1, b1, c1, d1
    if math.max(gt, gb) > 0 then
      a1, b1, c1, d1 = self:rect(st.texture, st.l, st.r, st.b, st.t, st.u0, st.u1, 0, 1, self:roomBox(false), false,
        gt, gb)
    end
    if a1 == nil then
      st.texture:Hide()
    else
      shade(st.texture, st.color, a1, b1, c1, d1, 1)
    end
  end
  if self.crown then
    local K = self.crown
    local off, a, halo, gb, gt = self:crownAt(t)
    -- (its lights give way to the rest crest's where it stands over the world: the gentler, never the product)
    local hand = self:handAt(t)
    halo, gb, gt = math.min(halo, hand), math.min(gb, hand), math.min(gt, hand)
    local l, r, u0, u1, screen = self:crownRect(K)
    local box = self:roomBox(screen)
    local b = K.base - off
    -- (cut at its base line: it rises out of the tower's top)
    local cut = { box[1], box[2], math.max(box[3], K.base), box[4] }
    if a <= 0 or not self:rect(K.texture, l, r, b, b + K.size, u0, u1, 0, 1, cut, screen) then
      K.texture:Hide()
    else
      tint(K.texture, K.color, a)
    end
    -- (its light from the bottom of what shows to its top, by time: never carried up with the art as it rises)
    local vb, vt = math.max(b, cut[3]), math.min(b + K.size, cut[4])
    local a1, b1, c1, d1
    if math.max(gb, gt) > 0 and vt - vb > EPS then
      local k = (gt - gb) / (vt - vb)
      a1, b1, c1, d1 = self:rect(K.light, l, r, b, b + K.size, u0, u1, 0, 1, cut, screen, gb + k * (b + K.size - vb),
        gb - k * (vb - b))
    end
    if a1 == nil then
      K.light:Hide()
    else
      shade(K.light, K.lightColor, a1, b1, c1, d1, 1)
    end
    -- (its art flipped on a panel on the left as the rest glow ornament's is: review 2)
    local hh = K.haloSize / 2
    local my = b + gilt.HALO_RISE * K.size
    local mx = (l + r) / 2
    if halo <= 0 or not self:rect(K.halo, mx - hh, mx + hh, my - hh, my + hh, u0, u1, 0, 1, box, screen) then
      K.halo:Hide()
    else
      tint(K.halo, K.haloColor, gilt.HALO_ALPHA * halo)
    end
    local half, ang, sa = self:sparkAt(t)
    -- (and goes over Away with the crown it stands on: never lit alone over the rest crest)
    sa = math.min(sa, hand, self:awayAt(t))
    if sa <= 0 or half <= EPS then
      K.spark:Hide()
    else
      self:turned(K.spark, K.sparkX, K.sparkY, half, ang)
      tint(K.spark, K.sparkColor, sa)
    end
  end
  for _, g in ipairs(self.glints) do
    local half, ang, a = self:glintAt(g, t)
    if a <= 0 or half <= EPS then
      g.texture:Hide()
    else
      self:turned(g.texture, g.x, g.y, half, ang)
      tint(g.texture, g.color, a)
    end
  end
end

-- ===== The close =====

function runProto:beginClose()
  local C, s = self.timing, self.s
  local Sh = C.Sheet
  if Sh == nil then
    return
  end
  self.sheet = { texture = self:take(CLOSE_LAYERS.sheet) }
  self.sheet.color = self:paint(self.sheet.texture, Sh, "BLEND", nil, nil, "REPEAT", "REPEAT")
  local R = self:frameOf(C.Chrome)
  self.frameRect = R
  self.frame = self:framesOf(C.Chrome, R, CLOSE_LAYERS.frame)
  self:studsOf(C.Chrome, CLOSE_LAYERS.stud)
  -- The car's lowest point at rest, and how far it can go: to the room's bottom, Depth, and its share of TRAVEL_SPEED
  -- (u squared: twice its distance a span at its fastest).
  self.carBottom = math.min(self.bottom, R.cb)
  if C.Sink then
    local Si = C.Sink.Time
    self.sinkDist = math.max(0, math.min((C.Sink.Depth or 0) * s, self.carBottom - self.yb,
      0.25 * self.vmax * span(Si)))
  else
    self.sinkDist = 0
  end
  if C.Crown then
    local Cr = C.Crown
    local K = self:crownOf(Cr)
    K.texture = self:take(CLOSE_LAYERS.crown)
    K.color = self:paint(K.texture, Cr, "BLEND")
    -- The crest's sunburst and glow too: a full bag's lie under the sheet, a small bag's go with the panel.
    if Cr.Rays then
      K.fan = self:take(CLOSE_LAYERS.halo)
      K.fanColor = self:paint(K.fan, Cr, "ADD", Cr.Light or Cr.Color, Cr.Rays)
    end
    if Cr.Halo then
      K.halo = self:take(CLOSE_LAYERS.halo)
      K.haloColor = self:paint(K.halo, Cr, "ADD", Cr.Light or Cr.Color, Cr.Halo)
    end
    self.crown = K
  end
  local Do = C.Doors
  if Do then
    self.half = self.w / 2
    self.doorTile = (Do.Tile or gilt.DEFAULT_TILE)
    -- Part shut where a leaf's leading edge could not come the whole way within TRAVEL_SPEED (smoothstep).
    local need = self.half * 1.5 / span(Do.Time)
    self.doorE0 = need > self.vmax and 1 - self.vmax / need or 0
    for k = 1, 2 do
      local lf = { fill = self:take(CLOSE_LAYERS.leaf), stile = self:take(CLOSE_LAYERS.stile),
        fan = self:take(CLOSE_LAYERS.fan) }
      lf.fillColor = self:paint(lf.fill, Do, "BLEND", nil, nil, "REPEAT", "REPEAT")
      lf.stileColor = self:paint(lf.stile, Do, "BLEND", nil, Do.Stile, "CLAMP", "REPEAT")
      lf.fanColor = self:paint(lf.fan, Do, "BLEND", nil, Do.Fan)
      self.leaves[k] = lf
    end
  end
  if C.Seam then
    self.seam = self:take(CLOSE_LAYERS.seam)
    self.seamColor = self:paint(self.seam, C.Seam, "ADD")
  end
  local Di = C.Dial
  if Di then
    local place = (self.small and Di.Small or Di.Full) or Di.Full or Di.Small
    local dw = Di.Size * s
    local D = { w = dw, h = dw / 2, base = self.bodyTop + place.Y * s, texture = self:take(CLOSE_LAYERS.dial),
      needle = self:take(CLOSE_LAYERS.needle) }
    D.color = self:paint(D.texture, Di, "BLEND")
    D.needleColor = self:paint(D.needle, Di, "BLEND", nil, Di.Needle)
    D.len = gilt.NEEDLE_LEN * D.h
    D.width = math.min(gilt.NEEDLE_WIDTH * D.len, self.roomW, self.roomH)
    -- The needle's sweep, less where its tip would pass half of TRAVEL_SPEED (the other half is the car's).
    local sweep = math.rad(Di.Sweep)
    local rest = math.max(span(Di.Time) - gilt.FADE_TIME, gilt.MIN_SPAN)
    local tip = D.len * sweep * 1.5 / rest
    if tip > 0.5 * self.vmax then sweep = sweep * 0.5 * self.vmax / tip end
    D.sweep = sweep
    self.dial = D
  end
  local Bu = C.Bubbles
  if Bu then
    self:planBubbles(Bu)
  end
end

-- sinkAt returns how far the car has sunk at t (no more than nothing) and its strength: in over In, out evenly over the
-- sink's Time (the gentler of the two).
function runProto:sinkAt(t)
  local C = self.timing
  local Si = C.Sink and C.Sink.Time
  local u = Si and ramp(Si[1], Si[2], t) or 0
  local a = math.min(ramp(C.Sheet.In[1], C.Sheet.In[2], t), 1 - u)
  return -self.sinkDist * u * u, a
end

-- doorsAt returns how far the doors have come at t (0 open, 1 met), smoothstep: a soft final meet.
function runProto:doorsAt(t)
  local D = self.timing.Doors.Time
  return self.doorE0 + (1 - self.doorE0) * smoothstep(D[1], D[2], t)
end

-- needleAt returns the needle's angle at t (from upright, toward the screen's right less than nothing): from Sweep / 2
-- on the left to as far on the right, over the dial's Time after its fade in.
function runProto:needleAt(t)
  local D = self.timing.Dial.Time
  local from = math.min(D[1] + gilt.FADE_TIME, D[2])
  return self.dial.sweep / 2 * (1 - 2 * smoothstep(from, D[2], t))
end

function runProto:planBubbles(Bu)
  local s = self.s
  local T1, D = Bu.Time[1], span(Bu.Time)
  local cap = math.min(self.roomW, self.roomH) / 2
  for k = 1, Bu.Count do
    local b = { k = k, spark = k % gilt.SPARK_EVERY == 0 }
    b.life = math.min(lifeOf(Bu.Life), D)
    b.born = T1 + gilt.Random() * (D - b.life)
    b.half0 = math.min(Bu.Size * s / 2 * (0.8 + 0.4 * gilt.Random()), cap / (gilt.BUBBLE_TO * math.sqrt(2)))
    -- (a sparkle turns: its corners reach its half size times the square root of 2)
    local most = b.half0 * gilt.BUBBLE_TO * (b.spark and math.sqrt(2) or 1)
    b.rate = 1 + gilt.Random()
    -- Wobbling no faster than a fifth of TRAVEL_SPEED, no wider than the room allows.
    b.wobble = math.max(0, math.min(Bu.Wobble * s, 0.2 * self.vmax / (2 * math.pi * b.rate), cap - most))
    b.phase = 2 * math.pi * gilt.Random()
    b.shimmer = 2 * math.pi * gilt.Random()
    local dy = self:sinkAt(b.born)
    local x, y
    if gilt.Random() < gilt.SEAM_SHARE then
      x = self.cx + (gilt.Random() - 0.5) * 24 * s
      y = self.bottom + gilt.Random() * self.h
    else
      x = self.bodyLeft + gilt.Random() * self.w
      y = self.bottom + gilt.Random() * math.min(self.h, gilt.FOOT * s)
    end
    b.x, b.y = self:holdS(x, y + dy, most + b.wobble, most)
    -- Rising no further than the room's top by its death, no faster than most of TRAVEL_SPEED.
    b.rise = math.max(0, math.min(Bu.Rise * s, 0.7 * self.vmax, (self.yt - most - b.y) / math.max(b.life, EPS)))
    b.fade = math.max(gilt.FADE_TIME, 0.25 * b.life)
    b.texture = self:take(CLOSE_LAYERS.bubble, "OVERLAY")
    b.color = self:paint(b.texture, Bu, b.spark and "ADD" or "BLEND", nil, b.spark and Bu.Spark or Bu.Texture)
    table.insert(self.bubbles, b)
  end
end

-- bubbleAt returns a bubble's middle on the screen at t, its half size and its strength.
function runProto:bubbleAt(b, t)
  local age = t - b.born
  if age < 0 then
    return b.x, b.y, 0, 0
  end
  if age >= b.life then
    return b.x, b.y + b.rise * b.life, b.half0 * gilt.BUBBLE_TO, 0
  end
  local x = b.x + b.wobble * math.sin(2 * math.pi * b.rate * age + b.phase)
  local y = b.y + b.rise * age
  -- (growing out of nothing as it fades in: no size jump at its birth)
  local half = b.half0 * math.min(ramp(b.born, b.born + b.fade, t),
    gilt.BUBBLE_FROM + (gilt.BUBBLE_TO - gilt.BUBBLE_FROM) * age / b.life)
  local shimmer = 1 - gilt.SHIMMER * (0.5 + 0.5 * math.sin(2 * math.pi * gilt.SHIMMER_RATE * age + b.shimmer))
  local a = math.min(ramp(b.born, b.born + b.fade, t), 1 - ramp(b.born + b.life - b.fade, b.born + b.life, t),
    shimmer)
  return x, y, half, a
end

function runProto:drawClose(t)
  local S = self.sheet
  if S == nil then
    return
  end
  local C = self.timing
  local strength = self.strength
  local dy, car = self:sinkAt(t)
  local body = { self.bodyLeft, self.right, self.bottom + dy, self.bodyTop + dy }
  local screenBox = self:roomBox(true)
  -- The sheet: the body's art over the body, tiled as the fill.
  if car <= 0 then
    S.texture:Hide()
  else
    local u0, v0 = self:art(self.bodyLeft, self.bodyTop, C.Sheet.Tile)
    local u1, v1 = self:art(self.right, self.bottom, C.Sheet.Tile)
    if self:rect(S.texture, self.bodyLeft, self.right, self.bottom + dy, self.bodyTop + dy, u0, u1, v0, v1,
      self:roomBox(false), false) then
      tint(S.texture, S.color, car * strength)
    end
  end
  for _, q in ipairs(self.frame.pieces) do
    if car <= 0 or q.empty then
      q.texture:Hide()
    else
      local p = {}
      for k = 1, 4 do p[k] = { x = q[k].x, y = q[k].y + dy, u = q[k].u, v = q[k].v } end
      self:quad(q.texture, p[1], p[2], p[3], p[4])
      tint(q.texture, q.color, car * strength)
    end
  end
  for _, st in ipairs(self.studs) do
    if car <= 0 or not self:rect(st.texture, st.l, st.r, st.b + dy, st.t + dy, st.u0, st.u1, 0, 1, self:roomBox(false),
      false) then
      st.texture:Hide()
    else
      tint(st.texture, st.color, car * strength)
    end
  end
  if self.crown then
    local K = self.crown
    local gone = 1 - ramp(C.Crown.Time[1], C.Crown.Time[2], t)
    local a = math.min(car, gone)
    local l, r, u0, u1, screen = self:crownRect(K)
    if a <= 0 or not self:rect(K.texture, l, r, K.base + dy, K.base + K.size + dy, u0, u1, 0, 1, self:roomBox(screen),
      screen) then
      K.texture:Hide()
    else
      tint(K.texture, K.color, a * strength)
    end
    -- Its light over the sheet comes with the sheet; over the world it takes the panel's place as the panel goes (the
    -- two added together stay as the rest showed them).
    local over = a
    if K.base >= self.bodyTop - EPS then
      over = math.min(gone, car, smoothstep(C.Vanish[1], C.Vanish[2], t))
    end
    local fw = gilt.FAN_SPREAD * K.size
    local mx = (l + r) / 2
    if K.fan then
      if over <= 0 or not self:rect(K.fan, mx - fw / 2, mx + fw / 2, K.base + dy, K.base + fw / 2 + dy, u0, u1, 0, 1,
        self:roomBox(screen), screen) then
        K.fan:Hide()
      else
        tint(K.fan, K.fanColor, gilt.FAN_ALPHA * over * strength)
      end
    end
    if K.halo then
      local hh = gilt.HALO_SPREAD * K.size / 2
      local my = K.base + gilt.HALO_RISE * K.size + dy
      if over <= 0 or not self:rect(K.halo, mx - hh, mx + hh, my - hh, my + hh, u0, u1, 0, 1, self:roomBox(screen),
        screen) then
        K.halo:Hide()
      else
        tint(K.halo, K.haloColor, gilt.HALO_ALPHA * over * strength)
      end
    end
  end
  if C.Doors then
    local e = self:doorsAt(t)
    local a = math.min(car, ramp(C.Doors.Time[1], C.Doors.Time[1] + gilt.FADE_TIME, t)) * strength
    local Do = C.Doors
    local tile = self.doorTile
    local Ls, Rs = self.bodyLeft, self.right
    local xL, xR = Ls + self.half * e, Rs - self.half * e
    local sw = Do.Width * self.s
    local fw = Do.Size * self.s
    local fb, ft = self.cy - fw / 4 + dy, self.cy + fw / 4 + dy
    local v0, v1 = 0, self.h / tile
    -- Each leaf: its art as one picture from the body's left when shut, moved with it (its leading part first).
    local function leaf(lf, l, r, off, stileL, stileR, fanL, fanR, fu0, fu1)
      local clip = { math.max(body[1], screenBox[1]), math.min(body[2], screenBox[2]),
        math.max(body[3], screenBox[3]), math.min(body[4], screenBox[4]) }
      if a <= 0 or r - l <= EPS or not self:rect(lf.fill, l, r, body[3], body[4], (l - off - Ls) / tile,
        (r - off - Ls) / tile, v0, v1, clip, true) then
        lf.fill:Hide()
        lf.stile:Hide()
        lf.fan:Hide()
        return
      end
      tint(lf.fill, lf.fillColor, a)
      local leafClip = { math.max(l, clip[1]), math.min(r, clip[2]), clip[3], clip[4] }
      if sw > EPS and self:rect(lf.stile, stileL, stileR, body[3], body[4], 0, 1, 0,
        self.h / math.max(gilt.STILE_TILE * sw, EPS), leafClip, true) then
        tint(lf.stile, lf.stileColor, a)
      else
        lf.stile:Hide()
      end
      if self:rect(lf.fan, fanL, fanR, fb, ft, fu0, fu1, 0, 1, leafClip, true) then
        tint(lf.fan, lf.fanColor, a)
      else
        lf.fan:Hide()
      end
    end
    leaf(self.leaves[1], Ls, xL, xL - (Ls + self.half), xL - sw, xL, xL - fw / 2, xL, 0, 0.5)
    leaf(self.leaves[2], xR, Rs, xR - (Ls + self.half), xR, xR + sw, xR, xR + fw / 2, 0.5, 1)
  end
  if self.seam then
    local Se = C.Seam
    local mid = (Se.Time[1] + Se.Time[2]) / 2
    local a = math.min(ramp(Se.Time[1], mid, t), 1 - ramp(mid, Se.Time[2], t), car)
    local hw = Se.Width * self.s / 2
    if a <= 0 or not self:rect(self.seam, self.cx - hw, self.cx + hw, body[3], body[4], 0, 1, 0, 1,
      { math.max(body[1], screenBox[1]), math.min(body[2], screenBox[2]), math.max(body[3], screenBox[3]),
        math.min(body[4], screenBox[4]) }, true) then
      self.seam:Hide()
    else
      tint(self.seam, self.seamColor, a * strength)
    end
  end
  if self.dial then
    local D = self.dial
    local Di = C.Dial.Time
    local a = math.min(ramp(Di[1], Di[1] + gilt.FADE_TIME, t), car) * strength
    local base = D.base + dy
    if a <= 0 or not self:rect(D.texture, self.cx - D.w / 2, self.cx + D.w / 2, base, base + D.h, 0, 1, 0, 1,
      screenBox, true) then
      D.texture:Hide()
      D.needle:Hide()
    else
      tint(D.texture, D.color, a)
      -- The needle about its pivot (its art's bottom middle) on the dial's base, held in the room and shortened to it.
      local ang = self:needleAt(t)
      local hw = D.width / 2
      local px, py = self:holdS(self.cx, base, hw, hw)
      local dx, dy2 = math.sin(ang), math.cos(ang)
      local nx, ny = dy2, -dx
      local len = D.len
      for side = -1, 1, 2 do
        local qx, qy = px + side * nx * hw, py + side * ny * hw
        if dx > EPS then len = math.min(len, (self.sxr - qx) / dx) elseif dx < -EPS then len = math.min(len,
          (self.sxl - qx) / dx) end
        if dy2 > EPS then len = math.min(len, (self.yt - qy) / dy2) elseif dy2 < -EPS then len = math.min(len,
          (self.yb - qy) / dy2) end
      end
      len = math.max(len, 0)
      self:sq(D.needle, { x = px - nx * hw + dx * len, y = py - ny * hw + dy2 * len, u = 0, v = 0 },
        { x = px - nx * hw, y = py - ny * hw, u = 0, v = 1 },
        { x = px + nx * hw + dx * len, y = py + ny * hw + dy2 * len, u = 1, v = 0 },
        { x = px + nx * hw, y = py + ny * hw, u = 1, v = 1 })
      tint(D.needle, D.needleColor, a)
    end
  end
  for _, b in ipairs(self.bubbles) do
    local x, y, half, a = self:bubbleAt(b, t)
    if a <= 0 or half <= EPS then
      b.texture:Hide()
    else
      if b.spark then
        self:turned(b.texture, x, y, half, gilt.GLINT_SPIN * (t - b.born))
      else
        self:rect(b.texture, x - half, x + half, y - half, y + half, 0, 1, 0, 1, screenBox, true)
      end
      tint(b.texture, b.color, a * strength)
    end
  end
end

-- ===== Both =====

-- sizes returns, for the frame tests, every part that grows, travels or turns: its size now and its whole.
function runProto:sizes(t)
  local out = {}
  if self.phase == "Open" then
    for i, ray in ipairs(self.rays) do
      local _, _, ang, len = self:rayAt(i, t)
      out["ray" .. i] = { ang, math.max(math.abs(ray.angle), EPS) }
      out["rayLength" .. i] = { len, math.max(self.rayLen, EPS) }
    end
    if self.crown then
      out.crown = { (self:crownAt(t)), math.max(self.crown.drop, EPS) }
      out.spark = { (self:sparkAt(t)), math.max(self.crown.sparkHalf, EPS) }
    end
    for i, st in ipairs(self.steps) do
      out["step" .. i] = { (self:stepAt(st, t)), math.max(self.h, EPS) }
    end
    for i, g in ipairs(self.glints) do
      out["glint" .. i] = { (self:glintAt(g, t)), math.max(g.half, EPS) }
    end
  elseif self.sheet then
    local C = self.timing
    if C.Doors then out.doors = { self:doorsAt(t), 1 } end
    if self.dial then out.needle = { self:needleAt(t), math.max(self.dial.sweep, EPS) } end
    out.sink = { (self:sinkAt(t)), math.max(self.sinkDist, EPS) }
    for i, b in ipairs(self.bubbles) do
      local _, _, half = self:bubbleAt(b, t)
      out["bubble" .. i] = { half, math.max(b.half0 * gilt.BUBBLE_TO, EPS) }
    end
  end
  return out
end

-- bound returns when the run's last part will have gone at the latest, from its numbers alone (and, once begun, its
-- own glints and bubbles' births and lives).
function runProto:bound()
  local O = self.timing
  local last = self.part
  if self.phase == "Open" then
    if O.Away ~= nil and (O.Rise ~= nil or O.Rays ~= nil) then last = math.max(last, O.Away[2]) end
    -- (the spire's spark goes with Away at the latest)
    if O.Crown ~= nil and O.Rise ~= nil then
      last = math.max(last, math.min(O.Crown.Time[2] + gilt.SPARK_LIFE, O.Away and O.Away[2] or math.huge))
    end
    if O.Glint ~= nil and O.Chrome ~= nil and O.Rise ~= nil then
      if self.begun then
        for _, g in ipairs(self.glints) do last = math.max(last, g.born + g.life) end
      else
        last = math.max(last, O.Glint.Time[2])
      end
    end
    return last
  end
  if O.Sheet ~= nil and O.Sink ~= nil then
    last = math.max(last, O.Sink.Time[2])
    if O.Bubbles ~= nil then
      if self.begun then
        for _, b in ipairs(self.bubbles) do last = math.max(last, b.born + b.life) end
      else
        last = math.max(last, O.Bubbles.Time[2])
      end
    end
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
  gilt.living[self] = true
  local driver = gilt:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      gilt:Step(elapsed)
    end)
  end
end

function gilt:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

gilt.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = gilt.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function gilt:Step(elapsed)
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
  gilt.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(gilt.pool, t)
  end
  self.taken, self.rays, self.cells, self.steps, self.glints, self.leaves, self.bubbles = {}, {}, {}, {}, {}, {}, {}
  self.studs = {}
  self.frame, self.crown, self.sheet, self.seam, self.dial = nil, nil, nil, nil, nil
  self.own, self.lum = {}, {}
end

gilt:Init()
