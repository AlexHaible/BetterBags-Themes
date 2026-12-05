local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no genie then, and HeraldHooks, finding no engine, leaves every panel
-- alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Genie opens a Next panel as a desktop window launched from a Dock, and closes it in the genie effect (Panel.Genie;
-- the MacOS - Light theme; MacOS - Dark's close, a Panel.Genie with no Open, with a glow trail).
-- The sibling of Herald.lua ... Glaze.lua: the same contract, driven by HeraldHooks, the same means (pooled 1 x 1 quads
-- on its own layer, DIALOG level 65, over every panel and Glaze's, their corners moved with SetVertexOffset; the calls
-- Glaze makes: style:TexturePath and style:RGBA (BetterBags next/style.lua: RGBA at line 172, TexturePath at 202),
-- style:CreateColor (line 188) for gradients (TextureBase:SetGradient, as Stampede's drawKodo and Glaze's depth shade),
-- SetTexture with both wrap modes (CLAMP and REPEAT, the client's WRAPMODE values, Blizzard_SharedXML/UI.xsd),
-- SetBlendMode, SetVertexColor, SetVertexOffset, SetTexCoord's eight numbers, SetDrawLayer, SetSnapToPixelGrid and
-- SetTexelSnappingBias; the body's rect only through panel:BodyRect(), its side through panel.side, its size through
-- panel:IsSmall() (BetterBags next/panel.lua)). take hands a pooled texture out with SetVertexColor, which clears any
-- gradient (warcraft.wiki.gg Region:SetVertexColor). quad is Glaze's: it says which corner landed in which vertex slot,
-- and every gradient is set by those slots, so it lights the right way on the screen on both sides (Mag'har review 1
-- and 2).
--
-- Geometry is worked out for a panel on the right of the screen, whose inner side (away from its screen edge) is the
-- body's left, and mirrored about the body's middle on a panel on the left. The window's frame (Chrome) flips its art
-- with it as the rest ornaments do (Chrome.Mirror = false keeps it unflipped), and so do the lights' (the rest's light
-- ornaments flip too; red always nearest the inner side); everything else keeps its art the right way round on both
-- sides (the Dock's icons, the dots, the shadow: light from above, the shadow never mirrors). What tiles the body (the window's and the sheet's cells) carries
-- the body's art at Tile units a repeat from where the panel's own fill starts (its top left on the screen, FillRect:
-- past a docked body's edge), as the panel's fill does.
--
-- (Named Chrome, not Frame: BetterBags' theme check, sonata/next.lua, reads every key named Frame as its own frame
-- spec, §52; so the Dock's bag icon is App, the icon art's frame of the bag's own app, not Frame.) The frame (Chrome, in each phase) is Glaze's: window.png drawn as its nine slices (Slice: Left, Right,
-- Top, Bottom in pixels of a Canvas-pixel square), each band a quad of its own, where the rest chrome lies (Full and
-- Small, each side { Out, Width }); cut with its art where the screen cuts the room.
--
-- Every fade is by time (at least FADE_TIME); where two fades meet the gentler is taken, never their product. Every
-- eased growth is at least PANEL_FADE long; no size steps more than SIZE_STEP of its whole a frame at 30 a second.
-- Everything travelling is bounded in its whole speed by TRAVEL_SPEED (scaled): what cannot travel its whole way in its
-- time springs less far (the pop, each light, each hop) or, for the genie, goes slower from the bend's start (its
-- later parts after it; Reveal, Away and Hide are the data's and never move). Every part stays in the room: the body
-- grown by Margin clipped to the screen (a full bag's body is the screen's height: its Dock at the screen's bottom,
-- over the body's foot). A body of nothing draws nothing out of it and divides by nothing.
--
-- Opening (Pop):
--   The Dock (Dock): Texture (dock.png: 256 x 64; its caps 0..31 and 224..255, its seamless middle 32..223 stretched
--     between them; its frosted slab on rows DOCK_TOP to DOCK_BOTTOM of the art) Height tall at the room's bottom,
--     sliding up over Time (its top line climbing from the room's bottom, the art's top rows first) and fading in over
--     FADE_TIME; Count (up to MAX_ICONS) icons (Icons: icon.png, ICON_FRAMES square frames, each icon ICON_INSET in from
--     its frame) Icon across on the slab, the bag's own (frame App) under the body's middle, the others' frames in
--     order round it; its running dot (Dot) under it.
--   The launch (Launch): over Time the bag's icon bounces Hops decaying hops (each HOP_DECAY of the one before, its time
--     by the square root of its height), up to Height (else HOP_HEIGHT of an icon), squashing SQUASH as it lands
--     (GROUND of a hop's time on the slab); its dot fades in over the launch's second half.
--   The pop (Pop, Window, Chrome): the window (the body's art, Window.Texture at Tile, a lattice of at most MAX_WINDOW
--     cells about Cell across, in its frame) appears at its place, scaled about the body's middle on a damped spring:
--     from From (else DEFAULT_FROM) past 1 once (about 1.03), under it once (about 0.995), resting exactly at 1 with
--     no speed by Pop's end (Check: by Reveal's start); 1 - A e^(-a u) cos(b u) (1 - u^p)^2, A = 1 - From less where
--     SIZE_STEP, TRAVEL_SPEED or the room (where Margin, not the screen, ends it) would not allow it. It fades in over
--     FADE_TIME; what the screen cuts is cut with its art.
--   The shadow (Shadow; at its Sizes only, as the rest's): shadow.png's art outside its window edge (Edge pixels in from the file's edge) round the
--     window, Spread units out from it (the part under the opaque window is not drawn), scaled with the window, fading in over 2 FADE_TIME, handed over to the panel's own over Reveal (1 - the
--     panel's alpha). Never mirrored.
--   The lights (Lights): three discs (Textures, one each, Size square), their middles X, X + Step, X + 2 Step in from
--     the body's inner edge and Y down from its top, riding the window's pose, popping in one after another (each over
--     1 - 2 LIGHT_STAGGER of Time, LIGHT_STAGGER of it apart) on a tiny spring from LIGHT_FROM, fading in over FADE_TIME.
--   The panel shows under the window over Reveal; the window, its frame, its lights, the Dock, its icons and dot fade
--     over Away.
--   The twinkles (Sparkles): Count (up to MAX_SPARKLES) four-point stars Size across at the window's top corners (on
--     the screen: top left, top right, bottom left, bottom right), born one after another over Time (Check: once it has
--     landed), living Life, growing and fading by time, turning SPARK_SPIN a second.
--
-- Closing (Genie; the panel fades over Vanish and hides at Hide):
--   The sheet (Sheet): the body's art (Texture, Tile) as Columns x Rows cells (at most MAX_SHEET: few columns, many rows,
--     for the genie bends rows), with its frame (Chrome) and lights (Lights, no Time), shown over In: the close's first
--     frame is the panel at rest. Its shadow (Shadow) comes up as the panel's goes (over Vanish).
--   The Dock (Dock) rises as in the open over Time (Check: up by the bend's start); the target is the bag's own icon
--     (frame App, under the body's middle): the window's shape fitted to an icon.
--   The genie (Genie): one map of every point of the window's rect (the body and its frame as the screen shows them,
--     the extent) to the screen, so neighbours share every corner. The funnel: f(y) = smoothstep of how far y is from
--     the extent's top toward the target's top; a row at y spans from lerp(left, target left, B f(y)) to lerp(right,
--     target right, B f(y)) (an S-curve on each side), B the bend (smoothstep over Bend: the top stays still, the lower
--     part curving in toward the target). The slide (over Suck): the extent's bottom edge moves from its place to the
--     target's bottom (smoothstep over the first 1 - LAG of it), its top edge to the target's top (over the last 1 - LAG:
--     the bottom leads), each row evenly between them (so rows never cross), its edges by the funnel where it is now:
--     the sheet pours down the funnel, narrowing at its neck, and ends as the window at the target's size inside the
--     target. Shaded darker toward the neck (1 - Shade B f) by the vertex slots, lit again over Slot.
--   The slot (Slot): the thumbnail sinks into the bag's icon (fading over Time), the icon's running dot appears, and the
--     Dock's icons bounce softly (a hop of up to Hop, the bag's first and highest, each further one later and lower).
--   The fade (Fade): the Dock slides down (its top line falling to the room's bottom, slowly at first: 1 - u^2) and
--     fades; what still sits on it goes down with it, cut where the room ends, faded out over CONTENT_OUT of the fade
--     before the room cuts it (everything on the Dock also comes and goes with how far it is up: the gentler of the two).
--   The shadow goes with the window through the same map, narrowing with it, fading out over the suck's first
--     SHADOW_OUT.
--   The glow trail (Trail, optional: none, and nothing else draws or takes anything different): soft streaks (Texture,
--     ADD, along its length) on the window's left, right and bottom edges (Count on each, each on its share of the
--     lower TRAIL_REACH of its side or of its foot, Size thick, TRAIL_THIN of that where the funnel has drawn it in),
--     where the edge was TRAIL_LAG n seconds before (the further up, the further behind: light smeared on glass), lit
--     over Time (Check: from Vanish's end to the suck's end or later), in and out over TRAIL_EASE of it, each further
--     one TRAIL_FADE fainter; Motes motes (Mote) born at the window's foot over the suck's first MOTE_BIRTH, falling
--     faster and faster into the bag's icon over MOTE_LIFE, faded in and out over FADE_TIME; and a glow (Glow) GLOW_SPREAD
--     of an icon across on the icon, a half sine over GLOW_TIME either side of the suck's end, cut by the room with its
--     art. All of it rides the Dock down and fades with what sits on it as it falls. Taken after everything else.
--   The genie's own speed: every point the map moves is sampled at Begin over the bend and the suck; where any would
--     pass TRAVEL_SPEED (scaled), the run goes slower from the bend's start by that much (run.slow; its Slot and Fade
--     after it), ClearTime with it. A full bag on a 1200-tall screen is not slowed.
--
-- A run keeps the theme's spec, its art and its colors as it began; the close draws at the panel's strength as it began.
-- ClearTime(phase, panel) is an upper bound on when the phase's last part has gone for that panel's body; a run lingers
-- until its own clear time (run.clear).
local genie = {}
ns.Genie = genie
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, genie)

genie.Style = style
genie.Random = math.random
genie.BUDGET = 0.95
-- A window a part lights or moves over is at least this long.
genie.MIN_SPAN = 0.03
-- Every fade by time takes at least this long.
genie.FADE_TIME = 0.12
-- The panel's own alpha (Draw's return) comes and goes by smoothstep over Reveal and Vanish, at least this long. Every
-- eased growth is held to it too.
genie.PANEL_FADE = 0.15
-- Anything travelling, across and down together, at most this many units a second (scaled).
genie.TRAVEL_SPEED = 5000
-- The least Bag Scale BetterBags allows (its slider, config/catalog.lua: min = 50): ClearTime with no body assumes it.
genie.LEAST_SCALE = 0.5
-- A growth's size steps at most this share of its whole a frame at 30 a second.
genie.SIZE_STEP = 0.3
-- The share of TRAVEL_SPEED a planned motion aims for.
genie.SHARE = 0.9

-- The open's parts.
genie.MAX_WINDOW = 48
genie.MAX_ICONS = 4
genie.MAX_HOPS = 4
genie.MAX_SPARKLES = 4
genie.LIGHTS = 3
genie.LIGHT_STAGGER = 0.2
genie.LIGHT_FROM = 0.35
genie.DEFAULT_FROM = 0.86
genie.SPRING_FREQ = 10.5
genie.SPRING_DECAY = 5.15
genie.SPRING_TAPER = 6
genie.SHADOW_IN = 2
genie.LAUNCH_LEAST = 0.3
genie.HOP_HEIGHT = 0.6
genie.HOP_DECAY = 0.45
genie.GROUND = 0.25
genie.SQUASH = 0.08
genie.SPARK_SPIN = 1.2
genie.SPARK_GROW = 0.25
genie.SPARK_IN = 0.25
-- The Dock's art (dock.png 256 x 64): its caps 32 of 256 wide (half its height), its frosted slab rows 5 to 51.
genie.DOCK_TOP = 5 / 64
genie.DOCK_BOTTOM = 52 / 64
genie.CAP_U = 32 / 256
genie.CAP_ASPECT = 0.5
genie.CAP_PAD = 0.75
-- icon.png: four 128-pixel frames side by side, each icon 104 across in the middle of its frame.
genie.ICON_FRAMES = 4
genie.ICON_INSET = 12 / 128
genie.ICON_SHARE = 0.86
genie.ICON_GAP = 0.2
genie.ICON_RAISE = 0.6
genie.DOT_SIZE = 0.12
genie.DOT_RAISE = 0.3
genie.DEFAULT_APP = 2

-- The close's parts.
genie.MAX_SHEET = 40
genie.MAX_COLS = 6
genie.MAX_ROWS = 16
genie.LAG = 0.22
genie.DEFAULT_SHADE = 0.2
genie.SHADOW_OUT = 0.6
genie.CONTENT_OUT = 0.4
genie.SLOT_HOP = 0.25
genie.HOP_FALL = 0.6
genie.HOP_STAGGER = 0.12
genie.DEFAULT_SLICE = { 12, 12, 28, 12 }
genie.DEFAULT_CANVAS = 256
genie.SHADOW_EDGE = 48
genie.DEFAULT_SPREAD = 24
-- The glow trail (Close.Trail): at most MAX_STREAKS streaks on each of the window's three lower edges (left, right,
-- bottom), the nth TRAIL_LAG n seconds behind; each on its share of the lower TRAIL_REACH of its side; TRAIL_THIN of its
-- Size at the neck; fading in and out over TRAIL_EASE of its Time (at least FADE_TIME); at most MAX_MOTES motes, each
-- MOTE_SIZE of the trail's Size, born over the suck's first MOTE_BIRTH while the window's foot is still above the icon,
-- living MOTE_LIFE (give or take a fifth), falling MOTE_FALL where the icon is not below it; the glow GLOW_SPREAD of an
-- icon across, a half sine over GLOW_TIME either side of the suck's end.
genie.MAX_STREAKS = 3
genie.MAX_MOTES = 6
genie.TRAIL_LAG = 0.045
genie.TRAIL_REACH = 0.5
genie.TRAIL_THIN = 0.35
genie.TRAIL_EASE = 0.25
genie.TRAIL_FADE = 0.25
genie.MOTE_SIZE = 0.5
genie.MOTE_BIRTH = 0.45
genie.MOTE_LIFE = 0.4
genie.MOTE_FALL = 24
genie.GLOW_SPREAD = 2.2
genie.GLOW_TIME = 0.2

-- The most a sheet's frame or shadow is cut into: its four corners, its top and bottom bands at every column line (and
-- the body's edges), its sides at every row line (and the bands' edges): over every Columns x Rows Check takes.
local function ringMost()
  local most = 0
  for c = 1, genie.MAX_COLS do
    local r = math.min(genie.MAX_ROWS, math.floor(genie.MAX_SHEET / c))
    most = math.max(most, 4 + 2 * (c + 2) + 2 * (r + 2))
  end
  return most
end
genie.RING_MOST = ringMost()

-- What a run takes, worst case, for any data Check takes. The open: its window's cells, the frame's and the shadow's
-- eight pieces each, the Dock's three, its icons and dot, the lights and the twinkles. The close: its sheet's cells,
-- its frame and shadow cut at its lines, the Dock's three, its icons and dot, the lights, and the trail's streaks, motes
-- and glow.
genie.OPEN_MOST = genie.MAX_WINDOW + 8 + 8 + 3 + genie.MAX_ICONS + 1 + genie.LIGHTS + genie.MAX_SPARKLES
genie.CLOSE_MOST = genie.MAX_SHEET + 2 * genie.RING_MOST + 3 + genie.MAX_ICONS + 1 + genie.LIGHTS
  + 3 * genie.MAX_STREAKS + genie.MAX_MOTES + 1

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
genie.KEYS = { Open = true, Close = true }
genie.OPEN_KEYS = keys({ "Reveal", "Away", "Margin", "Dock", "Launch", "Pop", "Window", "Chrome", "Shadow", "Lights",
  "Sparkles" })
genie.CLOSE_KEYS = keys({ "Hide", "Vanish", "Margin", "Sheet", "Chrome", "Shadow", "Lights", "Dock", "Genie", "Slot",
  "Fade", "Trail" })
local FRAME_KEYS = with({ "Slice", "Canvas", "Mirror", "Full", "Small" })
local SHADOW_KEYS = with({ "Spread", "Edge", "Canvas", "Sizes" })
local DOCK_KEYS = with({ "Icons", "Dot", "Height", "Icon", "Count", "App", "Time" })
genie.PART_KEYS = {
  ["Open.Dock"] = DOCK_KEYS,
  ["Open.Launch"] = keys({ "Time", "Hops", "Height" }),
  ["Open.Pop"] = keys({ "Time", "From" }),
  ["Open.Window"] = with({ "Tile", "Cell" }),
  ["Open.Chrome"] = FRAME_KEYS,
  ["Open.Shadow"] = SHADOW_KEYS,
  ["Open.Lights"] = keys({ "Textures", "Color", "Alpha", "BlendMode", "Size", "Step", "X", "Y", "Time" }),
  ["Open.Sparkles"] = with({ "Count", "Size", "Life", "Time" }),
  ["Close.Sheet"] = with({ "Tile", "Columns", "Rows", "In" }),
  ["Close.Chrome"] = FRAME_KEYS,
  ["Close.Shadow"] = SHADOW_KEYS,
  ["Close.Lights"] = keys({ "Textures", "Color", "Alpha", "BlendMode", "Size", "Step", "X", "Y" }),
  ["Close.Dock"] = DOCK_KEYS,
  ["Close.Genie"] = keys({ "Bend", "Suck", "Shade" }),
  ["Close.Slot"] = keys({ "Time", "Hop" }),
  ["Close.Fade"] = keys({ "Time" }),
  ["Close.Trail"] = with({ "Glow", "Mote", "Time", "Count", "Motes", "Size" }),
}
local SIDES = keys({ "Inner", "Outer", "Top", "Bottom" })
local BAND = keys({ "Out", "Width" })

local N, WINDOW = "number", "window"
local FRAME = { keys = FRAME_KEYS, parts = { Full = "Chrome.Size", Small = "Chrome.Size" },
  kinds = { Texture = "texture", Alpha = N, Slice = "slice", Canvas = "positive?", Mirror = "boolean?" } }
local SHADOW = { kinds = { Texture = "texture", Alpha = N, Spread = "nonnegative?", Edge = "positive?",
  Canvas = "positive?", Sizes = "sizes?" } }
local DOCK = { kinds = { Texture = "texture", Icons = "texture?", Dot = "texture?", Alpha = N, Height = "positive",
  Icon = "positive?", Count = "icons?", App = "frame?", Time = WINDOW } }
local LIGHTS = { kinds = { Textures = "lights", Alpha = N, Size = "positive", Step = "number?", X = "number?",
  Y = "number?", Time = WINDOW } }
local SCHEMA = {
  [""] = { keys = genie.KEYS, parts = { Open = "Open", Close = "Close" } },
  Open = { keys = genie.OPEN_KEYS, parts = { Dock = "Open.Dock", Launch = "Open.Launch", Pop = "Open.Pop",
    Window = "Open.Window", Chrome = "Open.Chrome", Shadow = "Open.Shadow", Lights = "Open.Lights",
    Sparkles = "Open.Sparkles" },
    kinds = { Reveal = WINDOW, Away = WINDOW, Margin = "nonnegative?" } },
  ["Open.Dock"] = DOCK,
  ["Open.Launch"] = { kinds = { Time = WINDOW, Hops = "hops?", Height = "nonnegative?" } },
  ["Open.Pop"] = { kinds = { Time = WINDOW, From = "from?" } },
  ["Open.Window"] = { kinds = { Texture = "texture", Alpha = N, Tile = "positive?", Cell = "positive?" } },
  ["Open.Chrome"] = FRAME,
  ["Open.Shadow"] = SHADOW,
  ["Open.Lights"] = LIGHTS,
  ["Open.Sparkles"] = { kinds = { Texture = "texture", Alpha = N, Count = "sparkles", Size = "positive",
    Life = "life", Time = WINDOW } },
  Close = { keys = genie.CLOSE_KEYS, parts = { Sheet = "Close.Sheet", Chrome = "Close.Chrome", Shadow = "Close.Shadow",
    Lights = "Close.Lights", Dock = "Close.Dock", Genie = "Close.Genie", Slot = "Close.Slot", Fade = "Close.Fade",
    Trail = "Close.Trail" },
    kinds = { Hide = N, Vanish = WINDOW, Margin = "nonnegative?" } },
  ["Close.Sheet"] = { kinds = { Texture = "texture", Alpha = N, Tile = "positive?", Columns = "columns",
    Rows = "rows", In = WINDOW } },
  ["Close.Chrome"] = FRAME,
  ["Close.Shadow"] = SHADOW,
  ["Close.Lights"] = LIGHTS,
  ["Close.Dock"] = DOCK,
  ["Close.Genie"] = { kinds = { Bend = WINDOW, Suck = WINDOW, Shade = "unit?" } },
  ["Close.Slot"] = { kinds = { Time = WINDOW, Hop = "nonnegative?" } },
  ["Close.Fade"] = { kinds = { Time = WINDOW } },
  ["Close.Trail"] = { kinds = { Texture = "texture", Glow = "texture?", Mote = "texture?", Alpha = N, Time = WINDOW,
    Count = "streaks", Motes = "motes?", Size = "positive?" } },
  ["Chrome.Size"] = { keys = SIDES, parts = { Inner = "Chrome.Band", Outer = "Chrome.Band", Top = "Chrome.Band",
    Bottom = "Chrome.Band" } },
  ["Chrome.Band"] = { keys = BAND, kinds = { Out = N, Width = "nonnegative" },
    required = { { "Out", N }, { "Width", "nonnegative" } } },
}

local function add(list, path, needs)
  for _, need in ipairs(needs) do
    table.insert(list, { path .. "." .. need[1], need[2] })
  end
end

local NEEDS = { { "Open.Reveal", WINDOW }, { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW } }
add(NEEDS, "Open.Dock", { { "Texture", "texture" }, { "Height", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Open.Launch", { { "Time", WINDOW } })
add(NEEDS, "Open.Pop", { { "Time", WINDOW } })
add(NEEDS, "Open.Window", { { "Texture", "texture" } })
add(NEEDS, "Open.Chrome", { { "Texture", "texture" }, { "Slice", "slice" } })
add(NEEDS, "Open.Shadow", { { "Texture", "texture" } })
add(NEEDS, "Open.Lights", { { "Textures", "lights" }, { "Size", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Open.Sparkles", { { "Texture", "texture" }, { "Count", "sparkles" }, { "Size", "positive" },
  { "Life", "life" }, { "Time", WINDOW } })
add(NEEDS, "Close.Sheet", { { "Texture", "texture" }, { "Columns", "columns" }, { "Rows", "rows" }, { "In", WINDOW } })
add(NEEDS, "Close.Chrome", { { "Texture", "texture" }, { "Slice", "slice" } })
add(NEEDS, "Close.Shadow", { { "Texture", "texture" } })
add(NEEDS, "Close.Lights", { { "Textures", "lights" }, { "Size", "positive" } })
add(NEEDS, "Close.Dock", { { "Texture", "texture" }, { "Height", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Close.Genie", { { "Bend", WINDOW }, { "Suck", WINDOW } })
add(NEEDS, "Close.Slot", { { "Time", WINDOW } })
add(NEEDS, "Close.Fade", { { "Time", WINDOW } })
add(NEEDS, "Close.Trail", { { "Texture", "texture" }, { "Time", WINDOW }, { "Count", "streaks" } })

local MESSAGES = {
  [N] = "a number",
  [WINDOW] = "two numbers from 0, the first earlier",
  ["number?"] = "a number",
  ["unit?"] = "a share from 0 to 1",
  ["from?"] = "a share from 0.5 to below 1",
  ["icons?"] = "a whole number from 0 to " .. genie.MAX_ICONS,
  ["frame?"] = "a whole number from 1 to " .. genie.ICON_FRAMES,
  ["hops?"] = "a whole number from 1 to " .. genie.MAX_HOPS,
  sparkles = "a whole number from 0 to " .. genie.MAX_SPARKLES,
  streaks = "a whole number from 0 to " .. genie.MAX_STREAKS,
  ["motes?"] = "a whole number from 0 to " .. genie.MAX_MOTES,
  columns = "a whole number from 1 to " .. genie.MAX_COLS,
  rows = "a whole number from 1 to " .. genie.MAX_ROWS,
  lights = "a list of " .. genie.LIGHTS .. " textures",
  positive = "more than nothing",
  ["positive?"] = "more than nothing",
  nonnegative = "no less than nothing",
  ["nonnegative?"] = "no less than nothing",
  ["boolean?"] = "true or false",
  ["sizes?"] = "Full or Small",
  life = "more than nothing, or two numbers more than nothing, the first no larger",
  texture = "a texture",
  ["texture?"] = "a texture",
  slice = "four numbers no less than nothing (Left, Right, Top, Bottom), each two across less than its Canvas",
}

local EPS = 1e-6

-- Infinities and NaN pass as numbers but leave corners and texture coordinates NaN (Sunfire's second review).
local function finite(x)
  return type(x) ~= "number" or (x == x and x > -math.huge and x < math.huge)
end

local function whole(v, least, most)
  return type(v) == "number" and finite(v) and v >= least and v <= most and v == math.floor(v)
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
  elseif kind == WINDOW then
    return two and v[1] >= 0 and v[1] < v[2]
  elseif kind == "number?" then
    return v == nil or num(v)
  elseif kind == "unit?" then
    return v == nil or (num(v) and v >= 0 and v <= 1)
  elseif kind == "from?" then
    return v == nil or (num(v) and v >= 0.5 and v < 1)
  elseif kind == "icons?" then
    return v == nil or whole(v, 0, genie.MAX_ICONS)
  elseif kind == "frame?" then
    return v == nil or whole(v, 1, genie.ICON_FRAMES)
  elseif kind == "hops?" then
    return v == nil or whole(v, 1, genie.MAX_HOPS)
  elseif kind == "streaks" then
    return whole(v, 0, genie.MAX_STREAKS)
  elseif kind == "motes?" then
    return v == nil or whole(v, 0, genie.MAX_MOTES)
  elseif kind == "sparkles" then
    return whole(v, 0, genie.MAX_SPARKLES)
  elseif kind == "columns" then
    return whole(v, 1, genie.MAX_COLS)
  elseif kind == "rows" then
    return whole(v, 1, genie.MAX_ROWS)
  elseif kind == "lights" then
    if type(v) ~= "table" or #v ~= genie.LIGHTS then return false end
    for k = 1, genie.LIGHTS do
      if not isTexture(v[k]) then return false end
    end
    return true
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
  elseif kind == "sizes?" then
    return v == nil or v == "Full" or v == "Small"
  elseif kind == "boolean?" then
    return v == nil or type(v) == "boolean"
  elseif kind == "texture" then
    return isTexture(v)
  elseif kind == "texture?" then
    return v == nil or isTexture(v)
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

-- The keys naming art and colours in each part.
local ART_KEYS = { "Texture", "Icons", "Dot", "Glow", "Mote" }
local COLOR_KEYS = { "Color" }

-- Check returns what a Panel.Genie gets wrong, each as "Panel.Genie.<path>: problem" (unknown keys, non-tables, kinds,
-- what a run needs, parts without what they belong to, art and colours its theme lacks; the open's Reveal by BUDGET
-- and at least PANEL_FADE, Away from Reveal's end and at least FADE_TIME; the launch from FADE_TIME after the Dock's
-- start and at least LAUNCH_LEAST, the pop settled by Reveal's start, the lights from FADE_TIME after the pop's start
-- and popped by Away's start, each light's pop at least PANEL_FADE, the twinkles only once the pop has landed; the
-- close's Vanish by Hide and at least PANEL_FADE, the sheet up by Vanish's start over at least FADE_TIME, the bend from
-- Vanish's end (nothing moved before the panel has gone), the Dock up by the bend's start, the suck from the bend's
-- start to its end or later and at least 2 PANEL_FADE, the slot and the fade from the suck's end; every eased growth at
-- least PANEL_FADE; a sheet of at most MAX_SHEET cells; a slice inside its canvas); empty for one with nothing wrong.
-- Names are read against theme's Palette and Textures (the theme in use, NextStyle's, when none is given), resolved as
-- the runtime does; a file by path or ID, or a colour given outright, is what it is.
---@param spec table
---@param theme? table
---@return string[]
function genie:Check(spec, theme)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Genie." .. path .. ": " .. text)
    named[path] = true
  end
  -- Names are read as the runtime reads them. style.Theme is already resolved; a theme given as written inherits what
  -- it does not set from its Parent, else Default (BetterBags: sonata/resolve.lua resolve:Chain; sonata/next.lua BASE =
  -- "Default", sonataNext:Resolve), so a name it lacks is looked up there too.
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
    local allowed = P.keys or genie.PART_KEYS[id]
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
      if allowed[k] then art(path .. "." .. k, node[k]) end
    end
    if allowed.Textures and type(node.Textures) == "table" then
      for _, v in ipairs(node.Textures) do art(path .. ".Textures", v) end
    end
    for _, k in ipairs(COLOR_KEYS) do
      local v = node[k]
      if allowed[k] and type(v) == "string" and palette[v] == nil then
        problem(path .. "." .. k, "no color named " .. v)
      end
    end
  end
  if type(spec) ~= "table" then
    return { "Panel.Genie: a table" }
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
  local function short(node, name, path, least)
    if ok(node, name, "life") and lifeLeast(node[name]) < least - EPS then
      problem(path, "at least " .. least .. " long")
    end
  end
  local function order(cond, path, text)
    if cond then problem(path, text) end
  end
  local FT, PF = self.FADE_TIME, self.PANEL_FADE

  -- Each frame's slice inside its canvas; each shadow's edge less than half its canvas.
  for _, phase in ipairs({ "Open", "Close" }) do
    local Fr = part(part(spec, phase), "Chrome")
    if Fr and fits("slice", Fr.Slice) and not named[phase .. ".Chrome.Slice"] then
      local cv = fits("positive", Fr.Canvas) and Fr.Canvas or self.DEFAULT_CANVAS
      if Fr.Slice[1] + Fr.Slice[2] >= cv or Fr.Slice[3] + Fr.Slice[4] >= cv then
        problem(phase .. ".Chrome.Slice", MESSAGES.slice)
      end
    end
    local Sh = part(part(spec, phase), "Shadow")
    if Sh and fits("positive?", Sh.Edge) and fits("positive?", Sh.Canvas)
      and 2 * (Sh.Edge or self.SHADOW_EDGE) >= (Sh.Canvas or self.DEFAULT_CANVAS) then
      problem(phase .. ".Shadow.Edge", "less than half its Canvas")
    end
  end

  local O = part(spec, "Open")
  local reveal = O and win(O, "Reveal")
  if reveal and reveal[2] > self.BUDGET then
    problem("Open.Reveal", "ends by " .. self.BUDGET .. ", the second a bank waits for its panel")
  end
  local Dk, La, Po, Li, Sp = part(O, "Dock"), part(O, "Launch"), part(O, "Pop"), part(O, "Lights"),
    part(O, "Sparkles")
  if (Dk or Po) and not named["Open.Away"] and not fits(WINDOW, O.Away) then
    problem("Open.Away", MESSAGES[WINDOW])
  end
  needs(O, "Launch", "Dock", "Open.Launch", "it bounces on it")
  if La and Dk and Dk.Icons == nil then
    problem("Open.Launch", "needs Dock.Icons: it bounces one")
  end
  needs(O, "Window", "Pop", "Open.Window", "it pops in by it")
  needs(O, "Pop", "Window", "Open.Pop", "it pops it in")
  needs(O, "Chrome", "Window", "Open.Chrome", "it frames it")
  needs(O, "Shadow", "Pop", "Open.Shadow", "it blooms with it")
  needs(O, "Lights", "Pop", "Open.Lights", "they ride the window")
  needs(O, "Sparkles", "Pop", "Open.Sparkles", "they twinkle once it has landed")
  local away = O and win(O, "Away")
  local dk, la, po, li, sp = win(Dk, "Time"), win(La, "Time"), win(Po, "Time"), win(Li, "Time"), win(Sp, "Time")
  long(Dk, "Time", "Open.Dock.Time", PF)
  long(La, "Time", "Open.Launch.Time", self.LAUNCH_LEAST)
  long(Po, "Time", "Open.Pop.Time", PF)
  long(Li, "Time", "Open.Lights.Time", PF / (1 - 2 * self.LIGHT_STAGGER))
  long(Sp, "Time", "Open.Sparkles.Time")
  order(dk and la and la[1] < dk[1] + FT - EPS, "Open.Launch.Time", "from FADE_TIME after the dock's start")
  order(po and reveal and po[2] > reveal[1] + EPS, "Open.Pop.Time", "settled by Reveal's start")
  order(po and li and li[1] < po[1] + FT - EPS, "Open.Lights.Time", "from FADE_TIME after the pop's start")
  order(li and away and li[2] > away[1] + EPS, "Open.Lights.Time", "popped by Away's start")
  -- (never lit over what is not there yet: §52 reviews 3 and 4)
  order(sp and po and sp[1] < po[2] - EPS, "Open.Sparkles.Time", "from the pop's end")
  short(Sp, "Life", "Open.Sparkles.Life", 2 * FT)
  if reveal and away and away[1] < reveal[2] - EPS then
    problem("Open.Away", "from no earlier than Reveal's end")
  end
  long(O, "Away", "Open.Away", FT)
  long(O, "Reveal", "Open.Reveal", PF)

  local C = part(spec, "Close")
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide + EPS then
    problem("Close.Vanish", "ends by Hide")
  end
  long(C, "Vanish", "Close.Vanish", PF)
  local Sh, Ge, Cd, Sl, Fa = part(C, "Sheet"), part(C, "Genie"), part(C, "Dock"), part(C, "Slot"), part(C, "Fade")
  needs(C, "Chrome", "Sheet", "Close.Chrome", "it frames it")
  needs(C, "Genie", "Sheet", "Close.Genie", "it pours it")
  needs(C, "Shadow", "Sheet", "Close.Shadow", "it goes with it")
  needs(C, "Lights", "Sheet", "Close.Lights", "they are on it")
  needs(C, "Sheet", "Genie", "Close.Sheet", "it goes by it")
  needs(C, "Slot", "Genie", "Close.Slot", "it settles what it pours")
  needs(C, "Genie", "Dock", "Close.Genie", "it pours into it")
  needs(C, "Dock", "Fade", "Close.Dock", "it goes by it")
  if Sh and fits("columns", Sh.Columns) and fits("rows", Sh.Rows) and Sh.Columns * Sh.Rows > self.MAX_SHEET then
    problem("Close.Sheet", "at most " .. self.MAX_SHEET .. " cells")
  end
  local vanish = C and win(C, "Vanish")
  local inW, bend, suck = win(Sh, "In"), win(Ge, "Bend"), win(Ge, "Suck")
  local cd, sl, fa = win(Cd, "Time"), win(Sl, "Time"), win(Fa, "Time")
  long(Sh, "In", "Close.Sheet.In", FT)
  order(inW and vanish and inW[2] > vanish[1] + EPS, "Close.Sheet.In", "up by Vanish's start")
  long(Ge, "Bend", "Close.Genie.Bend", PF)
  -- Nothing moves before the panel under it has gone (Avalanche's rule).
  order(bend and vanish and bend[1] < vanish[2] - EPS, "Close.Genie.Bend", "from Vanish's end")
  long(Ge, "Suck", "Close.Genie.Suck", 2 * PF)
  order(suck and bend and suck[1] < bend[1] - EPS, "Close.Genie.Suck", "from the bend's start")
  order(suck and bend and suck[2] < bend[2] - EPS, "Close.Genie.Suck", "to the bend's end or later")
  long(Cd, "Time", "Close.Dock.Time", PF)
  order(cd and bend and cd[2] > bend[1] + EPS, "Close.Dock.Time", "up by the bend's start")
  long(Sl, "Time", "Close.Slot.Time", PF)
  order(sl and suck and sl[1] < suck[2] - EPS, "Close.Slot.Time", "from the suck's end")
  long(Fa, "Time", "Close.Fade.Time", 2 * FT)
  -- The trail: never lit before the panel has gone, and lit until the last of the window is in.
  local Tr = part(C, "Trail")
  needs(C, "Trail", "Genie", "Close.Trail", "it follows it")
  local tr = win(Tr, "Time")
  long(Tr, "Time", "Close.Trail.Time", 2 * FT)
  order(tr and vanish and tr[1] < vanish[2] - EPS, "Close.Trail.Time", "from Vanish's end")
  order(tr and suck and tr[2] < suck[2] - EPS, "Close.Trail.Time", "to the suck's end or later")
  order(fa and suck and fa[1] < suck[2] - EPS, "Close.Fade.Time", "from the suck's end")
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4

---@class NextGenieRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesGenieRun')
end

function genie:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function genie:Spec()
  return style.Theme.Panel.Genie or nil
end

function genie:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function genie:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

local newRun

function genie:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function genie:OpenTime()
  return self:OpenLock()
end

function genie:CloseTime()
  return self:Spec().Close.Hide
end

-- ClearTime(phase, panel) is when the phase's last part has gone, for the panel's body: no run lingers past it. With no
-- panel, for a body as tall and as wide as UIParent (the most a panel's body can be), at full scale and at LEAST_SCALE.
function genie:ClearTime(phase, panel)
  local S = self:Spec()
  if panel ~= nil then
    return newRun(S, phase, panel):bound()
  end
  local clear = 0
  for _, scale in ipairs({ 1, genie.LEAST_SCALE }) do
    local body = { BodyRect = function()
      return 0, UIParent:GetHeight(), UIParent:GetHeight(), UIParent:GetWidth(), scale
    end }
    clear = math.max(clear, newRun(S, phase, body):bound())
  end
  return clear
end

function genie:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(65)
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
  return range[1] + (range[2] - range[1]) * genie.Random()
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

local function lerp(a, b, k)
  return a + (b - a) * k
end

local function lifeOf(L)
  if type(L) == "table" then
    return between(L)
  end
  return L * (0.8 + 0.2 * genie.Random())
end

local function hyp(x, y)
  return math.sqrt(x * x + y * y)
end

-- spring is the pop's settling: e^(-a u) cos(b u) (1 - u^p)^2 from 1 at u = 0 to exactly 0, with no slope, at u = 1;
-- past nothing once (about 0.21 under), back over it once (about 0.05), then still. SPRING_PEAK is its steepest
-- (sampled once, a little over), SPRING_OVER how far it goes under nothing.
local function spring(u)
  if u >= 1 then return 0 end
  if u <= 0 then return 1 end
  local taper = 1 - u ^ genie.SPRING_TAPER
  return math.exp(-genie.SPRING_DECAY * u) * math.cos(genie.SPRING_FREQ * u) * taper * taper
end
do
  local peak, over, was = 0, 0, spring(0)
  local n = 4000
  for i = 1, n do
    local s = spring(i / n)
    peak = math.max(peak, math.abs(s - was) * n)
    over = math.max(over, -s)
    was = s
  end
  genie.SPRING_PEAK = peak * 1.02
  genie.SPRING_OVER = over
end

-- take hands out a pooled texture with nothing left of its last run: no gradient (SetVertexColor replaces one, as the
-- client does: warcraft.wiki.gg Region:SetVertexColor; BetterBags' mock likewise), the whole of its art, its corners
-- where its rect puts them, hidden.
local function take(drawLayer, sublevel)
  local t = table.remove(genie.pool)
  if t == nil then
    local layer = genie:Layer()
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

function runProto:take(drawLayer, sublevel)
  local t = take(drawLayer, sublevel)
  table.insert(self.taken, t)
  return t
end

-- paint gives a texture its art (the part's Texture, or art in its place), its wrap modes (CLAMP unless told: both are
-- set every time, a pooled texture keeps nothing) and blend mode (the part's, else blend) and returns its color, read
-- now, remembering its own alpha and light.
function runProto:paint(t, spec, blend, art, wrapH, wrapV)
  t:SetTexture(style:TexturePath(art or spec.Texture), wrapH or "CLAMP", wrapV or "CLAMP")
  t:SetBlendMode(spec.BlendMode or blend)
  local c = { style:RGBA(spec.Color or "White", spec.Alpha) }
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

-- lit lights a texture quad drew with a gradient of its corners' light (each corner's l: its colour darkened, its alpha
-- the same everywhere), by the vertex slots quad reports: HORIZONTAL when the two left slots match and the two right
-- ones do, else VERTICAL (its first colour at the bottom), so it lights the right way on the screen whichever way the
-- corners landed (Mag'har review 1 and 2).
local function lit(t, c, a, b, cc, d, alpha)
  local function col(l)
    return style:CreateColor({ c[1] * l, c[2] * l, c[3] * l }, c[4] * alpha)
  end
  if math.abs(a.l - b.l) <= 1e-9 and math.abs(cc.l - d.l) <= 1e-9 then
    t:SetGradient("HORIZONTAL", col(a.l), col(cc.l))
  else
    t:SetGradient("VERTICAL", col(b.l), col(a.l))
  end
end

-- Draw layers. The open: the shadow under all, then the window's cells, its frame and lights, the Dock over the window
-- (a full bag's Dock lies over its foot), its icons and dot, the twinkles over all. The close: the Dock under all (the
-- window pours into it, drawn over it), the shadow, the sheet's cells, its frame and lights.
local OPEN = { shadow = { "BACKGROUND", 0 }, cell = { "BORDER", 0 }, frame = { "BORDER", 2 }, light = { "BORDER", 4 },
  dock = { "ARTWORK", 0 }, icon = { "ARTWORK", 2 }, dot = { "ARTWORK", 3 }, sparkle = { "OVERLAY", 0 } }
local CLOSE = { trail = { "OVERLAY", 0 }, mote = { "OVERLAY", 1 }, glow = { "OVERLAY", 2 },
  dock = { "BACKGROUND", 0 }, icon = { "BACKGROUND", 2 }, dot = { "BACKGROUND", 3 },
  shadow = { "BORDER", 0 }, cell = { "ARTWORK", 0 }, frame = { "ARTWORK", 2 }, light = { "ARTWORK", 4 } }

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
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, elapsed = 0, slow = 1,
    sparkles = {}, lights = {}, taken = {}, own = {}, lum = {},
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
  -- (where Margin, not the screen, ends the room: the pop springs within those sides, and is cut where the screen cuts)
  run.marginL, run.marginR = left - run.margin >= sl, left + width + run.margin <= sr
  run.marginB, run.marginT = top - height - run.margin >= 0, top + run.margin <= sh
  run.most = genie.TRAVEL_SPEED * scale
  run.vmax = run.most * genie.SHARE
  run.clear = run.part
  -- Where the panel's own fill starts, the origin of its art's tiling (BetterBags next/panel.lua FillRect).
  if type(panel.FillRect) == "function" then
    local fl, ft = panel:FillRect()
    if type(fl) == "number" and type(ft) == "number" then
      run.fillLeft, run.fillTop = fl, ft
    end
  end
  return run
end

function genie:Begin(panel, phase)
  local run = newRun(self:Spec(), phase, panel)
  local ok, err = pcall(phase == "Open" and run.beginOpen or run.beginClose, run)
  if not ok then
    run:Release()
    error(err, 0)
  end
  run.clear = run:bound()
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

-- hold keeps a part at x, y, ex and ey its half extents, inside the room.
function runProto:hold(x, y, ex, ey)
  return clamp(x, self.xl + ex, math.max(self.xl + ex, self.xr - ex)),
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
-- b and c trade places (Hunt's fix). A corner's l (its light, for lit) goes with it.
function runProto:quad(t, a, b, c, d)
  if self.mirrored then
    local m = 2 * self.axis
    a = { x = m - a.x, y = a.y, u = a.u, v = a.v, l = a.l }
    b = { x = m - b.x, y = b.y, u = b.u, v = b.v, l = b.l }
    c = { x = m - c.x, y = c.y, u = c.u, v = c.v, l = c.l }
    d = { x = m - d.x, y = d.y, u = d.u, v = d.v, l = d.l }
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
  return a, b, c, d
end

-- turned draws a square hx by hy (half extents) about x, y, turned by ang.
function runProto:turned(t, x, y, hx, hy, ang)
  local c, s = math.cos(ang), math.sin(ang)
  local function at(dx, dy, u, v)
    return { x = x + dx * c - dy * s, y = y + dx * s + dy * c, u = u, v = v }
  end
  return self:quad(t, at(-hx, hy, 0, 0), at(-hx, -hy, 0, 1), at(hx, hy, 1, 0), at(hx, -hy, 1, 1))
end

-- cut draws an upright rectangle from l to r and b to tp (unmirrored), its art u0 at l to u1 at r and v0 at its top to
-- v1, its light lt at its top to lb, cut to the room with its art and light cut to match. It returns the slots quad
-- reports (nothing drawn, and none, when the room leaves nothing).
function runProto:cut(t, l, r, b, tp, u0, u1, v0, v1, lt, lb)
  lt, lb = lt or 1, lb or 1
  local cl, cr = math.max(l, self.xl), math.min(r, self.xr)
  local cb, ct = math.max(b, self.yb), math.min(tp, self.yt)
  if r - l <= 0 or tp - b <= 0 or cr - cl <= 0 or ct - cb <= 0 then
    t:Hide()
    return nil
  end
  local function U(x) return u0 + (u1 - u0) * (x - l) / (r - l) end
  local function V(y) return v0 + (v1 - v0) * (tp - y) / (tp - b) end
  local function Lt(y) return lt + (lb - lt) * (tp - y) / (tp - b) end
  return self:quad(t, { x = cl, y = ct, u = U(cl), v = V(ct), l = Lt(ct) },
    { x = cl, y = cb, u = U(cl), v = V(cb), l = Lt(cb) }, { x = cr, y = ct, u = U(cr), v = V(ct), l = Lt(ct) },
    { x = cr, y = cb, u = U(cr), v = V(cb), l = Lt(cb) })
end

-- lattice returns vertices about size apart over the body (at most most cells, larger when needed; one for a body of
-- nothing) and its cells, carrying the art where it lies (tile units, else the body's share).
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
  return self:grid(cols, rows, tile)
end

-- grid returns the body cut into cols by rows cells: its column and row lines (xs from the left, ys from the top), its
-- vertices and cells ({ i, j, v }, v its corners UL, LL, UR, LR).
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

-- ===== The frame and the shadow =====

-- frameOf lays a phase's frame out at rest: its rect (unmirrored, uncut: l, r, t, b), its bands (bl, br, bt, bb), the
-- rect the room leaves of it (cl, cr, ct, cb), and its slices. Without a Chrome, the body's rect with no bands.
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
    local cv = F.Canvas or genie.DEFAULT_CANVAS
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

-- ring cuts a ring of bands into pieces: X (outer left, inner left, inner right, outer right) and Y (outer top, inner
-- top, inner bottom, outer bottom), each line clamped to the room; the top and bottom rows' middles split at xs, the
-- side bands at ys (the sheet's lines, so they bend with its rows); empty pieces left out. uv(x, y) gives a point's art.
function runProto:ring(X, Y, uv, xs, ys)
  local cx, cy = {}, {}
  for k = 1, 4 do
    cx[k] = clamp(X[k], self.xl, self.xr)
    cy[k] = clamp(Y[k], self.yb, self.yt)
  end
  local out = {}
  local function corner(x, y)
    local u, v = uv(x, y)
    return { x = x, y = y, u = u, v = v }
  end
  local function piece(x0, x1, y0, y1)
    if x1 - x0 > EPS and y0 - y1 > EPS then
      table.insert(out, { corner(x0, y0), corner(x0, y1), corner(x1, y0), corner(x1, y1) })
    end
  end
  local function cuts(a, b, lines)
    local list = { a }
    for _, z in pairs(lines or {}) do
      if z > a + EPS and z < b - EPS then table.insert(list, z) end
    end
    table.insert(list, b)
    table.sort(list)
    return list
  end
  for row = 1, 3 do
    local y0, y1 = cy[row], cy[row + 1]
    if row == 2 then
      local ysl = cuts(y1, y0, ys)
      for _, col in ipairs({ 1, 3 }) do
        for k = 1, #ysl - 1 do piece(cx[col], cx[col + 1], ysl[k + 1], ysl[k]) end
      end
    else
      piece(cx[1], cx[2], y0, y1)
      local xsl = cuts(cx[2], cx[3], xs)
      for k = 1, #xsl - 1 do piece(xsl[k], xsl[k + 1], y0, y1) end
      piece(cx[3], cx[4], y0, y1)
    end
  end
  return out
end

-- framePieces cuts the phase's frame at rest into its bands (the nine slices but the middle), cut to the room.
function runProto:framePieces(R, xs, ys)
  return self:ring({ R.l, R.l + R.bl, R.r - R.br, R.r }, { R.t, R.t - R.bt, R.b + R.bb, R.b }, function(x, y)
    return sliceU(R, x, R.bl, R.br), sliceV(R, y, R.bt, R.bb)
  end, xs, ys)
end

-- shadows says whether a phase's shadow is drawn for this panel: at its Sizes only (Full or Small, as the rest
-- ornaments' Sizes; unset, both), so it hands over to the rest's own shadow where the rest has one.
function runProto:shadows(Sd)
  return Sd ~= nil and (Sd.Sizes == nil or (Sd.Sizes == "Small") == self.small)
end

-- shadowPieces lays the shadow's slices round the extent E: its art's window edge (Edge pixels in from the file's
-- edge) on the extent's edge, its art out from there Spread units, the art never flipped (light from above). Only what
-- lies outside the window is drawn: the window is opaque, and a piece under it at a screen edge would come and go as
-- the window springs.
function runProto:shadowPieces(Sd, E, xs, ys)
  local sp = (Sd.Spread or genie.DEFAULT_SPREAD) * self.s
  local e = (Sd.Edge or genie.SHADOW_EDGE) / (Sd.Canvas or genie.DEFAULT_CANVAS)
  local X = { E.l - sp, E.l, E.r, E.r + sp }
  local Y = { E.t + sp, E.t, E.b, E.b - sp }
  local function along(z, Z, rev)
    local u
    if z <= Z[2] then
      u = Z[2] - Z[1] > 0 and e * (z - Z[1]) / (Z[2] - Z[1]) or e
    elseif z >= Z[3] then
      u = Z[4] - Z[3] > 0 and 1 - e + e * (z - Z[3]) / (Z[4] - Z[3]) or 1 - e
    else
      u = Z[3] - Z[2] > 0 and e + (1 - 2 * e) * (z - Z[2]) / (Z[3] - Z[2]) or 0.5
    end
    return rev and 1 - u or u
  end
  local Yd = { -Y[1], -Y[2], -Y[3], -Y[4] }
  return self:ring(X, Y, function(x, y)
    return along(x, X, self.mirrored), along(-y, Yd, false)
  end, xs, ys)
end

-- ===== The Dock =====

-- dockOf lays the Dock out at the room's bottom: its art Height tall (less where the room or TRAVEL_SPEED would not let
-- it rise or fall in its time), its slab on the art's rows DOCK_TOP to DOCK_BOTTOM, Count icons across it (the bag's,
-- frame App, under the body's middle, as far as the room allows; one place for it when there are none), the row
-- within the room.
function runProto:dockOf(D, fall)
  local s = self.s
  local qh = D.Height * s
  qh = math.min(qh, math.max(self.yt - self.yb, 0), self.vmax * span(D.Time) / 1.5)
  if fall then qh = math.min(qh, self.vmax * fall / 2) end
  local Hs = qh * (genie.DOCK_BOTTOM - genie.DOCK_TOP)
  local I = math.min((D.Icon or 0.78 * D.Height) * s, Hs * genie.ICON_SHARE)
  local n = D.Icons and (D.Count or genie.MAX_ICONS) or 0
  local slots = math.max(n, 1)
  local m = math.floor(slots / 2) + 1
  local gap = I * genie.ICON_GAP
  local capW = qh * genie.CAP_ASPECT
  local pad = capW * genie.CAP_PAD
  local width = slots * I + (slots - 1) * gap + 2 * pad
  local rw = self.xr - self.xl
  if width > rw then
    local k = width > 0 and rw / width or 0
    I, gap, pad, width = I * k, gap * k, pad * k, rw
  end
  capW = math.min(capW, width / 2)
  -- The bag's icon under the body's middle: the row's left from it, then the row held in the room.
  local left = self.cx - pad - (m - 1) * (I + gap) - I / 2
  left = clamp(left, self.xl, math.max(self.xl, self.xr - width))
  local shelfBottom = self.yb + qh * (1 - genie.DOCK_BOTTOM)
  local dock = { quadH = qh, shelfH = Hs, shelfBottom = shelfBottom, left = left, right = left + width, capW = capW,
    iconSize = I, iconBottom = shelfBottom + (Hs - I) * genie.ICON_RAISE, dotY = shelfBottom + (Hs - I) * genie.DOT_RAISE,
    dotSize = I * genie.DOT_SIZE, mid = m, pieces = {}, icons = {} }
  dock.slotX = left + pad + (m - 1) * (I + gap) + I / 2
  local bag = D.App or genie.DEFAULT_APP
  local others = {}
  for f = 1, genie.ICON_FRAMES do
    if f ~= bag then table.insert(others, f) end
  end
  local other = 1
  for k = 1, n do
    local frame = bag
    if k ~= m then
      frame = others[(other - 1) % #others + 1]
      other = other + 1
    end
    dock.icons[k] = { x = left + pad + (k - 1) * (I + gap) + I / 2, frame = frame,
      launch = (self.phase == "Open" and k == m) or nil }
  end
  return dock
end

-- takeDock takes the Dock's textures: its three pieces, its icons, its dot.
function runProto:takeDock(D, layers)
  local dock = self.dock
  for k = 1, 3 do
    local p = { texture = self:take(layers.dock[1], layers.dock[2]) }
    p.color = self:paint(p.texture, D, "BLEND")
    dock.pieces[k] = p
  end
  for _, icon in ipairs(dock.icons) do
    icon.texture = self:take(layers.icon[1], layers.icon[2])
    icon.color = self:paint(icon.texture, D, "BLEND", D.Icons)
  end
  if D.Dot and (#dock.icons > 0 or self.phase == "Close") then
    dock.dot = { texture = self:take(layers.dot[1], layers.dot[2]) }
    dock.dot.color = self:paint(dock.dot.texture, D, "BLEND", D.Dot)
  end
end

-- drawDock draws the Dock risen e of its height (its top line from the room's bottom, its art's top rows first) at
-- strength a: its pieces, each icon (where iconAt puts it, sunk with the Dock), its dot at strength da. What sits on it
-- comes and goes with how far it has risen too (the gentler of that and its own fade), so nothing cut where the room
-- ends ever goes from seen to unseen at once.
function runProto:drawDock(t, e, a, da)
  local dock = self.dock
  local qh = dock.quadH
  local top = self.yb + qh * e
  local xs = { dock.left, dock.left + dock.capW, dock.right - dock.capW, dock.right }
  local us = { 0, genie.CAP_U, 1 - genie.CAP_U, 1 }
  for k, p in ipairs(dock.pieces) do
    if a <= 0 or e <= 0 or xs[k + 1] - xs[k] <= EPS then
      p.texture:Hide()
    else
      self:quad(p.texture, { x = xs[k], y = top, u = us[k], v = 0 }, { x = xs[k], y = self.yb, u = us[k], v = e },
        { x = xs[k + 1], y = top, u = us[k + 1], v = 0 }, { x = xs[k + 1], y = self.yb, u = us[k + 1], v = e })
      tint(p.texture, p.color, a)
    end
  end
  local dy = -(1 - e) * qh
  local up = e * self.strength
  if self.phase == "Close" then up = math.min(up, self:held(self:te(t)) * self.strength) end
  a, da = math.min(a, up), math.min(da, up)
  local I = dock.iconSize
  for n, icon in ipairs(dock.icons) do
    local x, y, sx, sy = self:iconAt(n, t)
    local w, h = I * sx, I * sy
    local inset = genie.ICON_INSET
    local u0, u1 = (icon.frame - 1 + inset) / genie.ICON_FRAMES, (icon.frame - inset) / genie.ICON_FRAMES
    -- (the art the right way round on both sides)
    if self.mirrored then u0, u1 = u1, u0 end
    if a > 0 and self:cut(icon.texture, x - w / 2, x + w / 2, y + dy, y + dy + h, u0, u1, inset, 1 - inset) then
      tint(icon.texture, icon.color, a)
    else
      icon.texture:Hide()
    end
  end
  if dock.dot then
    local ds = dock.dotSize
    if da > 0 and self:cut(dock.dot.texture, dock.slotX - ds / 2, dock.slotX + ds / 2, dock.dotY + dy - ds / 2,
      dock.dotY + dy + ds / 2, 0, 1, 0, 1) then
      tint(dock.dot.texture, dock.dot.color, da)
    else
      dock.dot.texture:Hide()
    end
  end
end

-- ===== The open =====

function runProto:awayAt(t)
  return 1 - ramp(self.away[1], self.away[2], t)
end

-- pose returns where a point of the window at rest is at the pop's scale k (about the body's middle).
function runProto:pose(x, y, k)
  if k == 1 then return x, y end
  return self.cx + k * (x - self.cx), self.cy + k * (y - self.cy)
end

function runProto:beginOpen()
  local O, s = self.timing, self.s
  self.reveal = { O.Reveal[1], O.Reveal[2] }
  self.away = O.Away and { O.Away[1], O.Away[2] } or { math.huge, math.huge }
  local Wi, Po = O.Window, O.Pop
  local R = self:frameOf(O.Chrome)
  self.frameRect = R
  local E = { l = math.min(self.bodyLeft, R.cl), r = math.max(self.right, R.cr), t = math.max(self.bodyTop, R.ct),
    b = math.min(self.bottom, R.cb) }
  self.extent = E
  if Wi and Po then
    local L = self:lattice((Wi.Cell or 128) * s, genie.MAX_WINDOW, Wi.Tile)
    self.window = L
    for _, c in ipairs(L.cells) do
      c.texture = self:take(OPEN.cell[1], OPEN.cell[2])
      c.color = self:paint(c.texture, Wi, "BLEND", nil, "REPEAT", "REPEAT")
    end
    self.frame = { pieces = {} }
    if O.Chrome then
      for _, q in ipairs(self:framePieces(R)) do
        q.texture = self:take(OPEN.frame[1], OPEN.frame[2])
        q.color = self:paint(q.texture, O.Chrome, "BLEND")
        table.insert(self.frame.pieces, q)
      end
    end
    -- The outermost rect drawn round the window (the shadow's, else the extent).
    local outer = { l = E.l, r = E.r, t = E.t, b = E.b }
    if self:shadows(O.Shadow) then
      self.shadow = { pieces = {} }
      for _, q in ipairs(self:shadowPieces(O.Shadow, E)) do
        q.texture = self:take(OPEN.shadow[1], OPEN.shadow[2])
        q.color = self:paint(q.texture, O.Shadow, "BLEND")
        table.insert(self.shadow.pieces, q)
      end
      local sp = (O.Shadow.Spread or genie.DEFAULT_SPREAD) * s
      outer = { l = E.l - sp, r = E.r + sp, t = E.t + sp, b = E.b - sp }
    end
    -- The spring's reach: From, less where a size step, a corner's speed or the room (where Margin ends it) would not
    -- allow it (closed form).
    local dur = span(Po.Time)
    local A = 1 - (Po.From or genie.DEFAULT_FROM)
    A = math.min(A, genie.SIZE_STEP * 30 * dur / genie.SPRING_PEAK)
    local dist = 0
    for _, x in ipairs({ outer.l, outer.r }) do
      for _, y in ipairs({ outer.t, outer.b }) do dist = math.max(dist, hyp(x - self.cx, y - self.cy)) end
    end
    if dist > EPS then A = math.min(A, self.vmax * dur / (genie.SPRING_PEAK * dist)) end
    local function room(free, edge, reach)
      if free and reach > EPS then
        A = math.min(A, (edge / reach - 1) / genie.SPRING_OVER)
      end
    end
    room(self.marginL, self.cx - self.xl, self.cx - outer.l)
    room(self.marginR, self.xr - self.cx, outer.r - self.cx)
    room(self.marginB, self.cy - self.yb, self.cy - outer.b)
    room(self.marginT, self.yt - self.cy, outer.t - self.cy)
    self.pop = { A = math.max(A, 0), from = Po.Time[1], to = Po.Time[2] }
    local Li = O.Lights
    if Li then
      local D = span(Li.Time) * (1 - 2 * genie.LIGHT_STAGGER)
      local half = Li.Size * s / 2
      half = math.min(half, (E.r - E.l) / 2, (E.t - E.b) / 2)
      local Al = math.min(1 - genie.LIGHT_FROM, genie.SIZE_STEP * 30 * D / genie.SPRING_PEAK)
      if half > EPS then Al = math.min(Al, 0.1 * self.vmax * D / (genie.SPRING_PEAK * half * math.sqrt(2))) end
      self.lightPop = { A = math.max(Al, 0), D = D, step = span(Li.Time) * genie.LIGHT_STAGGER, from = Li.Time[1] }
      self:planLights(Li, E, half, OPEN.light)
    end
  end
  if O.Dock then
    self.dock = self:dockOf(O.Dock)
    self:takeDock(O.Dock, OPEN)
    if O.Launch and #self.dock.icons > 0 then self:planLaunch(O.Launch) end
  end
  if O.Sparkles and self.pop then
    self:planSparkles(O.Sparkles)
  end
end

-- planLights places the three lights at rest (in the extent) and takes their textures.
function runProto:planLights(Li, E, half, layer)
  local s = self.s
  for n = 1, genie.LIGHTS do
    local x = self.bodyLeft + ((Li.X or 20) + (n - 1) * (Li.Step or 20)) * s
    local y = self.bodyTop - (Li.Y or 14) * s
    x = clamp(x, E.l + half, math.max(E.l + half, E.r - half))
    y = clamp(y, E.b + half, math.max(E.b + half, E.t - half))
    local light = { x = x, y = y, half = half, texture = self:take(layer[1], layer[2]) }
    light.color = self:paint(light.texture, Li, "BLEND", Li.Textures[n])
    self.lights[n] = light
  end
end

-- popAt returns the window's scale at t: From (as far as it may spring) before the pop, 1 from its end, exactly.
function runProto:popAt(t)
  local P = self.pop
  if P == nil or t >= P.to then
    return 1
  end
  return 1 - P.A * spring((t - P.from) / (P.to - P.from))
end

-- lightAt returns light n's own scale at t (its tiny spring), and its strength.
function runProto:lightAt(n, t)
  local P = self.lightPop
  if P == nil then return 1, 1 end
  local from = P.from + (n - 1) * P.step
  local a = math.min(ramp(from, from + genie.FADE_TIME, t), self:awayAt(t))
  if t >= from + P.D then
    return 1, a
  end
  return 1 - P.A * spring((t - from) / P.D), a
end

-- planLaunch plans the bag's icon's hops: Hops of them, each HOP_DECAY as high as the one before, its time in the air
-- by the square root of its height, then GROUND of the first hop's time on the slab, squashing; the first as high as
-- Height (else HOP_HEIGHT of an icon) as far as the room and TRAVEL_SPEED allow.
function runProto:planLaunch(La)
  local dock = self.dock
  local I = dock.iconSize
  local hops = La.Hops or 2
  local weights, total = {}, 0
  for k = 1, hops do
    weights[k] = math.sqrt(genie.HOP_DECAY ^ (k - 1))
    total = total + weights[k] + genie.GROUND
  end
  local dur = span(La.Time)
  local unit = dur / total
  local h0 = La.Height and La.Height * self.s or genie.HOP_HEIGHT * I
  -- (with the Dock still rising under it, the two speeds together: the hop gets what the Dock's rise leaves, its
  -- fastest over the hops' time: smoothstep's slope 6 u (1 - u) at the u nearest a half in it)
  local free = self.vmax
  local D = self.timing.Dock.Time
  local a0, a1 = math.max(La.Time[1], D[1]), math.min(La.Time[2], D[2])
  if a1 > a0 then
    local u = clamp(0.5, (a0 - D[1]) / span(D), (a1 - D[1]) / span(D))
    free = math.max(free - dock.quadH * 6 * u * (1 - u) / span(D), 0)
  end
  h0 = math.min(h0, math.max(self.yt - dock.iconBottom - I, 0), free * weights[1] * unit / 4)
  local list, at = {}, La.Time[1]
  for k = 1, hops do
    local air = weights[k] * unit
    list[k] = { from = at, air = air, ground = genie.GROUND * unit, h = h0 * genie.HOP_DECAY ^ (k - 1),
      squash = genie.SQUASH * genie.HOP_DECAY ^ ((k - 1) / 2) }
    at = at + air + genie.GROUND * unit
  end
  self.launch = { hops = list, from = La.Time[1], to = La.Time[2] }
end

-- iconAt returns icon n's middle across, its foot (at rest on the slab, unsunk) and its squash across and down at t:
-- the open's bag icon hopping as it launches, the close's icons bouncing softly as the thumbnail sinks in.
function runProto:iconAt(n, t)
  local dock = self.dock
  local icon = dock.icons[n]
  local y = dock.iconBottom
  if self.phase == "Open" then
    local L = self.launch
    if L and n == dock.mid and t > L.from and t < L.to then
      for _, hop in ipairs(L.hops) do
        local into = t - hop.from
        if into >= 0 and into < hop.air then
          local u = into / hop.air
          return icon.x, y + hop.h * 4 * u * (1 - u), 1, 1
        elseif into >= hop.air and into < hop.air + hop.ground then
          local w = math.sin(math.pi * (into - hop.air) / hop.ground)
          return icon.x, y, 1 + hop.squash * w, 1 - 0.8 * hop.squash * w
        end
      end
    end
    return icon.x, y, 1, 1
  end
  local S = self.slotHop
  if S then
    local te = self:te(t)
    local rank = math.abs(n - dock.mid)
    local from = S.from + rank * S.step
    local u = (te - from) / S.dur
    if u > 0 and u < 1 then
      return icon.x, y + S.h * genie.HOP_FALL ^ rank * 0.5 * (1 - math.cos(2 * math.pi * u)), 1, 1
    end
  end
  return icon.x, y, 1, 1
end

-- planSparkles lays the twinkles out at the window's corners on the screen (top left, top right, bottom left, bottom
-- right), born one after another over Time.
function runProto:planSparkles(Sp)
  if Sp.Count <= 0 then return end
  local E = self.extent
  local half = math.min(Sp.Size * self.s / 2, math.min(self.xr - self.xl, self.yt - self.yb) / (2 * math.sqrt(2)))
  local l, r = math.min(self:screenX(E.l), self:screenX(E.r)), math.max(self:screenX(E.l), self:screenX(E.r))
  local inset = genie.SPARK_IN * half
  local spots = { { l + inset, E.t - inset }, { r - inset, E.t - inset }, { l + inset, E.b + inset },
    { r - inset, E.b + inset } }
  for k = 1, Sp.Count do
    local ux, uy = self:hold(self:screenX(spots[k][1]), spots[k][2], half * math.sqrt(2), half * math.sqrt(2))
    local born = Sp.Time[1] + (Sp.Count > 1 and (k - 1) / (Sp.Count - 1) or 0) * span(Sp.Time)
    local sp = { ux = ux, y = uy, half = half, born = born, life = lifeOf(Sp.Life),
      turn = math.pi / 4 * genie.Random(), texture = self:take(OPEN.sparkle[1], OPEN.sparkle[2]) }
    sp.color = self:paint(sp.texture, Sp, "ADD")
    table.insert(self.sparkles, sp)
  end
end

-- sparkleAt returns a twinkle's half size, its turn and its strength at t.
function runProto:sparkleAt(sp, t)
  local FT = genie.FADE_TIME
  local stop = sp.born + sp.life
  if t < sp.born or t >= stop then
    return 0, 0, 0
  end
  local f = (t - sp.born) / sp.life
  local a = math.min(ramp(sp.born, sp.born + FT, t), 1 - ramp(stop - FT, stop, t))
  return sp.half * math.min(a, genie.SPARK_GROW + (1 - genie.SPARK_GROW) * math.sin(math.pi * f)), sp.turn
    + genie.SPARK_SPIN * (t - sp.born), a
end

-- dockAt returns how far the Dock has risen (a share of its height) and its strength at t (the close's in its own time).
function runProto:dockAt(t)
  local D = self.timing.Dock.Time
  if self.phase == "Open" then
    return smoothstep(D[1], D[2], t), math.min(ramp(D[1], D[1] + genie.FADE_TIME, t), self:awayAt(t))
  end
  -- (falling, it starts slowly, 1 - u^2, so what sits on it has faded, over CONTENT_OUT of the fade, before the room
  -- cuts it)
  local Fa = self.timing.Fade.Time
  local u = ramp(Fa[1], Fa[2], t)
  return smoothstep(D[1], D[2], t) * (1 - u * u), math.min(ramp(D[1], D[1] + genie.FADE_TIME, t), 1 - u)
end

-- held returns how much of what sits on the Dock is still seen as it starts to fall at t (the genie's own time): out
-- over CONTENT_OUT of the fade, at least FADE_TIME.
function runProto:held(t)
  local Fa = self.timing.Fade and self.timing.Fade.Time
  if Fa == nil then return 1 end
  return 1 - ramp(Fa[1], Fa[1] + math.max(genie.FADE_TIME, genie.CONTENT_OUT * span(Fa)), t)
end

-- sizes returns, for the frame tests, every part that grows: its size now and its full size.
function runProto:sizes(t)
  local out = {}
  if self.dock then out.dock = { self.dock.quadH * self:dockAt(self:te(t)), math.max(self.dock.quadH, EPS) } end
  if self.phase == "Open" then
    if self.window then out.window = { self:popAt(t), 1 } end
    if self.launch then out.launch = { select(3, self:iconAt(self.dock.mid, t)), 1 } end
    for n = 1, #self.lights do out["light" .. n] = { (self:lightAt(n, t)), 1 } end
    for n, sp in ipairs(self.sparkles) do
      out["sparkle" .. n] = { (self:sparkleAt(sp, t)), math.max(sp.half, EPS) }
    end
  elseif self.sheet then
    local st = self:state(self:te(t))
    local E = self.extent
    local lx = self:warpAt(st, E.l, E.b)
    local rx = self:warpAt(st, E.r, E.b)
    local _, ty = self:warpAt(st, E.l, E.t)
    local _, by = self:warpAt(st, E.l, E.b)
    out.width = { rx - lx, math.max(E.r - E.l, EPS) }
    out.height = { ty - by, math.max(E.t - E.b, EPS) }
  end
  return out
end

function runProto:drawOpen(t)
  local O = self.timing
  if self.window then
    local k = self:popAt(t)
    local P = self.pop
    local a = t < P.from and 0 or math.min(ramp(P.from, P.from + genie.FADE_TIME, t), self:awayAt(t))
    local function box(tex, q, alpha, color)
      if alpha <= 0 then
        tex:Hide()
        return
      end
      local l, tp = self:pose(q[1].x, q[1].y, k)
      local r, b = self:pose(q[4].x, q[4].y, k)
      if self:cut(tex, l, r, b, tp, q[1].u, q[4].u, q[1].v, q[4].v) then
        tint(tex, color, alpha)
      end
    end
    for _, c in ipairs(self.window.cells) do box(c.texture, c.v, a, c.color) end
    for _, q in ipairs(self.frame.pieces) do box(q.texture, q, a, q.color) end
    if self.shadow then
      local sa = t < P.from and 0 or math.min(ramp(P.from, P.from + genie.SHADOW_IN * genie.FADE_TIME, t),
        1 - smoothstep(self.reveal[1], self.reveal[2], t))
      for _, q in ipairs(self.shadow.pieces) do box(q.texture, q, sa, q.color) end
    end
    for n, light in ipairs(self.lights) do
      local m, la = self:lightAt(n, t)
      if la <= 0 then
        light.texture:Hide()
      else
        local x, y = self:pose(light.x, light.y, k)
        local h = light.half * k * m
        if self:cut(light.texture, x - h, x + h, y - h, y + h, 0, 1, 0, 1) then
          tint(light.texture, light.color, la)
        end
      end
    end
  end
  if self.dock then
    local e, a = self:dockAt(t)
    local La = O.Launch
    local da = 0
    if self.launch then
      local half = (La.Time[1] + La.Time[2]) / 2
      da = math.min(ramp(half, math.max(La.Time[2], half + genie.FADE_TIME), t), a)
    end
    self:drawDock(t, e, a, da)
  end
  for _, sp in ipairs(self.sparkles) do
    local half, ang, sa = self:sparkleAt(sp, t)
    if sa <= 0 or half <= EPS then
      sp.texture:Hide()
    else
      self:turned(sp.texture, sp.ux, sp.y, half, half, self.mirrored and -ang or ang)
      tint(sp.texture, sp.color, sa)
    end
  end
end

-- ===== The close =====

-- te turns the run's time into the genie's own (slowed from the bend's start by run.slow); after turns it back.
function runProto:te(t)
  local g = self.g0
  if g == nil or t <= g then return t end
  return g + (t - g) / self.slow
end

function runProto:after(te)
  local g = self.g0
  if g == nil or te <= g then return te end
  return g + (te - g) * self.slow
end

-- planClose lays the close out with nothing taken: the sheet's frame, extent, Dock and target, the funnel, and how much
-- slower the genie must go to keep every point it moves within TRAVEL_SPEED.
function runProto:planClose()
  if self.planned then return end
  self.planned = true
  local C, s = self.timing, self.s
  local R = self:frameOf(C.Chrome)
  self.frameRect = R
  local E = { l = math.min(self.bodyLeft, R.cl), r = math.max(self.right, R.cr), t = math.max(self.bodyTop, R.ct),
    b = math.min(self.bottom, R.cb) }
  self.extent = E
  if C.Dock then
    self.dock = self:dockOf(C.Dock, C.Fade and span(C.Fade.Time))
  end
  local G = C.Genie
  if not (C.Sheet and G and self.dock) then return end
  local cols, rows = C.Sheet.Columns, C.Sheet.Rows
  self.sheet = self:grid(cols, rows, C.Sheet.Tile)
  -- The target: the window's shape fitted to the bag's icon, in its middle.
  local dock = self.dock
  local I = dock.iconSize
  local EW, EH = E.r - E.l, E.t - E.b
  local tw, th = I, I
  if EW < EH then
    tw = EH > 0 and I * EW / EH or 0
  elseif EH < EW then
    th = EW > 0 and I * EH / EW or 0
  end
  local my = dock.iconBottom + I / 2
  self.target = { l = dock.slotX - tw / 2, r = dock.slotX + tw / 2, b = my - th / 2, t = my + th / 2 }
  self.shade = G.Shade or genie.DEFAULT_SHADE
  self.g0 = G.Bend[1]
  -- Every point the map moves: the outermost across (its speed is straight in how far across a point is) at every line
  -- down (the sheet's rows, the frame's and the shadow's bands), sampled over the bend and the suck.
  local sp = self:shadows(C.Shadow) and (C.Shadow.Spread or genie.DEFAULT_SPREAD) * s or 0
  local xsAt = { clamp(E.l - sp, self.xl, self.xr), clamp(E.r + sp, self.xl, self.xr) }
  local ysAt = { clamp(E.t + sp, self.yb, self.yt), clamp(E.b - sp, self.yb, self.yt), R.t - R.bt, R.b + R.bb }
  for j = 0, rows do table.insert(ysAt, self.sheet.ys[j]) end
  local from, to = G.Bend[1], math.max(G.Bend[2], G.Suck[2])
  local steps = 16
  local dt = (to - from) / steps
  local was, peak = {}, 0
  for k = 0, steps do
    local st = self:state(from + k * dt)
    for i, x in ipairs(xsAt) do
      for j, y in ipairs(ysAt) do
        local wx, wy = self:warpAt(st, x, y)
        local key = i * 100 + j
        if was[key] then peak = math.max(peak, hyp(wx - was[key][1], wy - was[key][2]) / dt) end
        was[key] = { wx, wy }
      end
    end
  end
  self.slow = math.max(1, peak / self.vmax)
  -- The Slot's soft bounce: each icon's hop by how far it is from the bag's, staggered, as high as Hop (else SLOT_HOP of
  -- an icon) as far as the room and TRAVEL_SPEED allow.
  if C.Slot and #dock.icons > 0 then
    local Sl = C.Slot.Time
    local stepT = span(Sl) * genie.HOP_STAGGER
    local dur = span(Sl) - stepT * math.max(dock.mid - 1, #dock.icons - dock.mid)
    dur = math.max(dur, span(Sl) * 0.4)
    local h = C.Slot.Hop and C.Slot.Hop * s or genie.SLOT_HOP * I
    -- (with the Dock falling under it, the two speeds together: the bounce gets what the Dock's fall leaves, its
    -- fastest while the bounce is seen: 1 - u^2 falls 2 u a span, u as far as the bounce reaches into the fade before
    -- what sits on the Dock has faded, over CONTENT_OUT of it)
    local free = self.vmax
    local Fa = C.Fade and C.Fade.Time
    if Fa and Sl[2] > Fa[1] and Sl[1] < Fa[2] then
      local seen = Fa[1] + math.max(genie.FADE_TIME, genie.CONTENT_OUT * span(Fa))
      local u = ramp(Fa[1], Fa[2], math.min(Sl[2], Fa[2], seen))
      free = math.max(free - dock.quadH * 2 * u / span(Fa), 0)
    end
    h = math.min(h, math.max(self.yt - dock.iconBottom - I, 0), free * dur / math.pi)
    self.slotHop = { from = Sl[1], step = stepT, dur = math.min(dur, span(Sl)), h = h }
  end
end

-- funnel returns how far the funnel has drawn a row at y in toward the target: smoothstep from the extent's top (0) to
-- the target's top (1).
function runProto:funnel(y)
  local E, Tg = self.extent, self.target
  local depth = E.t - Tg.t
  if depth <= EPS then return 1 end
  return smooth((E.t - y) / depth)
end

-- state returns the genie at its own time te: the bend, where the extent's top and bottom edges are, the light given
-- back over Slot.
function runProto:state(te)
  local G, E, Tg = self.timing.Genie, self.extent, self.target
  local B = smoothstep(G.Bend[1], G.Bend[2], te)
  local v = (te - G.Suck[1]) / span(G.Suck)
  local lag = genie.LAG
  local eB, eT = smooth(v / (1 - lag)), smooth((v - lag) / (1 - lag))
  local back = 0
  if self.timing.Slot then
    local Sl = self.timing.Slot.Time
    back = ramp(Sl[1], Sl[2], te)
  end
  return { B = B, top = lerp(E.t, Tg.t, eT), bottom = lerp(E.b, Tg.b, eB), back = back, te = te }
end

-- warpAt maps a point of the window at rest (unmirrored) to where the genie has it, and its light: down evenly between
-- the extent's top and bottom edges as they are now, across between the funnel's edges where it now is; held in the
-- room.
function runProto:warpAt(st, x, y)
  local E, Tg = self.extent, self.target
  local EW, EH = E.r - E.l, E.t - E.b
  local px = EW > EPS and (x - E.l) / EW or 0.5
  local py = EH > EPS and (E.t - y) / EH or 0.5
  local wy = st.top - (st.top - st.bottom) * py
  local g = st.B * self:funnel(wy)
  local lx, rx = lerp(E.l, Tg.l, g), lerp(E.r, Tg.r, g)
  local wx = lx + px * (rx - lx)
  return clamp(wx, self.xl, self.xr), clamp(wy, self.yb, self.yt), 1 - self.shade * g * (1 - st.back)
end

-- placeAt is warpAt for what is drawn: a point between two of the sheet's row lines is put on the straight line between
-- where those lines cross its x, as the sheet's own cells are, so a band's corner at the title bar's foot lies on the
-- sheet's edge (no gap opens between them as the funnel curves: the bug review's 2).
function runProto:placeAt(st, x, y)
  local ys, rows = self.sheet.ys, self.sheet.rows
  if y < ys[0] - EPS and y > ys[rows] + EPS then
    local j = 0
    while ys[j + 1] > y + EPS do j = j + 1 end
    if math.abs(ys[j + 1] - y) > EPS and ys[j] - ys[j + 1] > EPS then
      local ax, ay, al = self:warpAt(st, x, ys[j])
      local bx, by, bl = self:warpAt(st, x, ys[j + 1])
      local f = (ys[j] - y) / (ys[j] - ys[j + 1])
      return lerp(ax, bx, f), lerp(ay, by, f), lerp(al, bl, f)
    end
  end
  return self:warpAt(st, x, y)
end

-- warp is warpAt at the run's time t (for the specs and the dump).
function runProto:warp(x, y, t)
  return self:warpAt(self:state(self:te(t)), x, y)
end

function runProto:beginClose()
  local C = self.timing
  self:planClose()
  if self.sheet then
    for _, c in ipairs(self.sheet.cells) do
      c.texture = self:take(CLOSE.cell[1], CLOSE.cell[2])
      c.color = self:paint(c.texture, C.Sheet, "BLEND", nil, "REPEAT", "REPEAT")
    end
    local xs, ys = self.sheet.xs, self.sheet.ys
    self.frame = { pieces = {} }
    if C.Chrome then
      for _, q in ipairs(self:framePieces(self.frameRect, xs, ys)) do
        q.texture = self:take(CLOSE.frame[1], CLOSE.frame[2])
        q.color = self:paint(q.texture, C.Chrome, "BLEND")
        table.insert(self.frame.pieces, q)
      end
    end
    if self:shadows(C.Shadow) then
      self.shadow = { pieces = {} }
      for _, q in ipairs(self:shadowPieces(C.Shadow, self.extent, xs, ys)) do
        q.texture = self:take(CLOSE.shadow[1], CLOSE.shadow[2])
        q.color = self:paint(q.texture, C.Shadow, "BLEND")
        table.insert(self.shadow.pieces, q)
      end
    end
    if C.Lights then
      local E = self.extent
      local half = math.min(C.Lights.Size * self.s / 2, (E.r - E.l) / 2, (E.t - E.b) / 2)
      self:planLights(C.Lights, E, half, CLOSE.light)
      for _, light in ipairs(self.lights) do
        local h = light.half
        light.piece = { { x = light.x - h, y = light.y + h, u = 0, v = 0 }, { x = light.x - h, y = light.y - h, u = 0,
          v = 1 }, { x = light.x + h, y = light.y + h, u = 1, v = 0 }, { x = light.x + h, y = light.y - h, u = 1, v = 1 } }
      end
    end
  end
  if self.dock then
    self:takeDock(C.Dock, CLOSE)
  end
  -- (the trail's textures after everything else: a close without one takes and draws exactly the same)
  if C.Trail and self.sheet then
    self:planTrail(C.Trail)
  end
end

function runProto:drawClose(t)
  local C = self.timing
  local str = self.strength
  local te = self:te(t)
  local e = 1
  if self.dock then
    local da
    e, da = self:dockAt(te)
    local dot = 0
    if C.Slot then
      local Sl = C.Slot.Time
      dot = math.min(ramp(Sl[1], Sl[1] + math.max(genie.FADE_TIME, span(Sl) / 2), te), da)
    end
    self:drawDock(t, e, da * str, dot * str)
  end
  local S = self.sheet
  if S == nil then
    return
  end
  local st = self:state(te)
  local a = ramp(C.Sheet.In[1], C.Sheet.In[2], t)
  if C.Slot then a = math.min(a, 1 - ramp(C.Slot.Time[1], C.Slot.Time[2], te)) end
  a = math.min(a, 1 - ramp(C.Fade.Time[1], C.Fade.Time[2], te)) * str
  -- All of it in the target: upright boxes riding the Dock down, cut where the room ends.
  local inside = te >= C.Genie.Suck[2]
  local dy = self.dock and -(1 - e) * self.dock.quadH or 0
  local seen = {}
  local function at(p)
    local key = p
    local w = seen[key]
    if w == nil then
      local x, y, l = self:placeAt(st, p.x, p.y)
      w = { x = x, y = y, u = p.u, v = p.v, l = l }
      seen[key] = w
    end
    return w
  end
  local function draw(tex, q, alpha, color, flat)
    if alpha <= 0 then
      tex:Hide()
      return
    end
    local p1, p2, p3, p4 = at(q[1]), at(q[2]), at(q[3]), at(q[4])
    if inside then
      -- (riding the Dock down: the gentler of its own fade and how far the Dock is up, as what sits on the Dock)
      alpha = math.min(alpha, e * str, self:held(te) * str)
      local A1, B1, C1, D1 = self:cut(tex, p1.x, p4.x, p4.y + dy, p1.y + dy, p1.u, p4.u, p1.v, p4.v, p1.l, p4.l)
      if A1 then
        if flat then tint(tex, color, alpha) else lit(tex, color, A1, B1, C1, D1, alpha) end
      end
      return
    end
    local A1, B1, C1, D1 = self:quad(tex, p1, p2, p3, p4)
    if flat then tint(tex, color, alpha) else lit(tex, color, A1, B1, C1, D1, alpha) end
  end
  -- The sheet's vertices are shared: each warped once and handed to every cell that has it.
  for _, c in ipairs(S.cells) do draw(c.texture, c.v, a, c.color) end
  for _, q in ipairs(self.frame.pieces) do draw(q.texture, q, a, q.color) end
  for _, light in ipairs(self.lights) do draw(light.texture, light.piece, a, light.color) end
  if self.shadow then
    local Su = C.Genie.Suck
    local sa = math.min(smoothstep(C.Vanish[1], C.Vanish[2], t),
      1 - ramp(Su[1], Su[1] + math.max(genie.FADE_TIME, genie.SHADOW_OUT * span(Su)), te)) * str
    for _, q in ipairs(self.shadow.pieces) do draw(q.texture, q, sa, q.color, true) end
  end
  if self.streaks then
    self:drawTrail(t, te, dy)
  end
end

-- ===== The glow trail (Close.Trail) =====

-- planTrail takes the trail's textures and lays out its streaks (Count on each of the left, right and bottom edges of
-- the window, each a stretch of its edge, lagging behind it), its motes (born at the window's foot as it pours, falling
-- into the bag's icon) and the glow on the icon.
function runProto:planTrail(Tr)
  local n = Tr.Count
  self.streaks, self.motes = {}, {}
  for _, edge in ipairs({ "left", "right", "bottom" }) do
    for k = 1, n do
      local from, to
      if edge == "bottom" then
        from, to = (k - 1) / n, k / n
      else
        from, to = 1 - genie.TRAIL_REACH * k / n, 1 - genie.TRAIL_REACH * (k - 1) / n
      end
      local st = { edge = edge, from = from, to = to, k = k, n = n,
        lag = genie.TRAIL_LAG * (edge == "bottom" and 1 or k), texture = self:take(CLOSE.trail[1], CLOSE.trail[2]) }
      st.color = self:paint(st.texture, Tr, "ADD")
      table.insert(self.streaks, st)
    end
  end
  local Su = self.timing.Genie.Suck
  local Tg = self.target
  local a = math.max(Tr.Time[1], Su[1])
  local b = math.max(a, Su[1] + genie.MOTE_BIRTH * span(Su))
  local size = (Tr.Size or 10) * self.s * genie.MOTE_SIZE
  local half = math.min(size / 2, (self.xr - self.xl) / 4, (self.yt - self.yb) / 4)
  for k = 1, Tr.Motes or 0 do
    local born = lerp(a, b, (k - 0.5) / Tr.Motes)
    local st = self:state(born)
    local E = self.extent
    local lx, ly = self:warpAt(st, E.l, E.b)
    local rx = self:warpAt(st, E.r, E.b)
    local m = { born = born, life = genie.MOTE_LIFE * (0.8 + 0.4 * genie.Random()), half = half,
      x0 = lerp(lx, rx, 0.2 + 0.6 * genie.Random()), y0 = ly,
      x1 = lerp(Tg.l, Tg.r, 0.25 + 0.5 * genie.Random()), y1 = lerp(Tg.b, Tg.t, 0.3 + 0.4 * genie.Random()),
      turn = math.pi / 2 * genie.Random(), texture = self:take(CLOSE.mote[1], CLOSE.mote[2]) }
    -- (where the window's foot is already at or under the icon, as on a full bag whose Dock lies over its foot, it
    -- falls a little straight down)
    if m.y1 > m.y0 - EPS then
      m.x1, m.y1 = m.x0, math.max(self.yb + half, m.y0 - genie.MOTE_FALL * self.s)
    end
    -- (falling faster and faster, 2 its way a life at its fastest: what would pass TRAVEL_SPEED starts nearer)
    local way = hyp(m.x1 - m.x0, m.y1 - m.y0)
    if way > EPS and 2 * way / m.life > self.vmax then
      local keep = self.vmax * m.life / (2 * way)
      m.x0, m.y0 = lerp(m.x1, m.x0, keep), lerp(m.y1, m.y0, keep)
    end
    m.x0, m.y0 = self:hold(m.x0, m.y0, half * math.sqrt(2), half * math.sqrt(2))
    m.x1, m.y1 = self:hold(m.x1, m.y1, half * math.sqrt(2), half * math.sqrt(2))
    m.color = self:paint(m.texture, Tr, "ADD", Tr.Mote or Tr.Texture)
    table.insert(self.motes, m)
  end
  local I = self.dock.iconSize
  self.glow = { half = genie.GLOW_SPREAD * I / 2, texture = self:take(CLOSE.glow[1], CLOSE.glow[2]) }
  self.glow.color = self:paint(self.glow.texture, Tr, "ADD", Tr.Glow or Tr.Texture)
end

-- edgeAt returns where a point of a streak's edge (from 0 to 1 along it: down a side, across the foot) is at the run's
-- time t (the genie's map, its own time).
function runProto:edgeAt(st, along, t)
  local E = self.extent
  local x, y
  if st.edge == "bottom" then
    x, y = lerp(E.l, E.r, along), E.b
  else
    x, y = st.edge == "left" and E.l or E.r, lerp(E.t, E.b, along)
  end
  local wx, wy = self:warpAt(self:state(self:te(t)), x, y)
  return wx, wy
end

-- trailAt returns the trail's strength at the genie's own time te: in and out over TRAIL_EASE of its Time.
function runProto:trailAt(te)
  local T = self.timing.Trail.Time
  local ease = math.max(genie.FADE_TIME, genie.TRAIL_EASE * span(T))
  return math.min(ramp(T[1], T[1] + ease, te), 1 - ramp(T[2] - ease, T[2], te))
end

function runProto:drawTrail(t, te, dy)
  local Tr, Su = self.timing.Trail, self.timing.Genie.Suck
  local str = self.strength
  local env = self:trailAt(te)
  local Tg, E = self.target, self.extent
  local EW = E.r - E.l
  local thick = (Tr.Size or 10) * self.s
  -- (what sits on the Dock fades as it falls: the streaks too, riding it down)
  local held = self:held(te) * str
  for _, st in ipairs(self.streaks) do
    local a = math.min(env * (1 - genie.TRAIL_FADE * (st.k - 1) / math.max(st.n, 1)) * str, held)
    local ax, ay = self:edgeAt(st, st.from, t - st.lag)
    local bx, by = self:edgeAt(st, st.to, t - st.lag)
    local len = hyp(bx - ax, by - ay)
    if a <= 0 or len <= EPS then
      st.texture:Hide()
    else
      -- (thinner where the funnel has drawn it in)
      local sw = self:state(self:te(t - st.lag))
      local g = sw.B * self:funnel((ay + by) / 2)
      local width = EW > EPS and lerp(EW, Tg.r - Tg.l, g) / EW or 1
      local h = thick / 2 * (genie.TRAIL_THIN + (1 - genie.TRAIL_THIN) * width)
      local nx, ny = -(by - ay) / len * h, (bx - ax) / len * h
      local function at(x, y, u, v)
        return { x = clamp(x, self.xl, self.xr), y = clamp(y + dy, self.yb, self.yt), u = u, v = v }
      end
      -- (its head, the art's right end, leads toward the bag's icon: down a side; across the foot, toward its middle)
      local u0, u1 = 0, 1
      if st.edge == "bottom" and st.from + st.to > 1 + EPS then u0, u1 = 1, 0 end
      self:quad(st.texture, at(ax + nx, ay + ny, u0, 0), at(ax - nx, ay - ny, u0, 1), at(bx + nx, by + ny, u1, 0),
        at(bx - nx, by - ny, u1, 1))
      tint(st.texture, st.color, a)
    end
  end
  for _, m in ipairs(self.motes) do
    local stop = m.born + m.life
    if te <= m.born or te >= stop then
      m.texture:Hide()
    else
      local u = (te - m.born) / m.life
      local a = math.min(ramp(m.born, m.born + genie.FADE_TIME, te), 1 - ramp(stop - genie.FADE_TIME, stop, te), held)
      local x, y = lerp(m.x0, m.x1, u * u), lerp(m.y0, m.y1, u * u)
      self:turned(m.texture, x, y, m.half, m.half, m.turn)
      tint(m.texture, m.color, a)
    end
  end
  local G = self.glow
  local u = (te - (Su[2] - genie.GLOW_TIME)) / (2 * genie.GLOW_TIME)
  local ga = (u > 0 and u < 1) and math.min(math.sin(math.pi * u), held / math.max(str, EPS)) * str or 0
  local cx, cy = (Tg.l + Tg.r) / 2, (Tg.b + Tg.t) / 2 + dy
  local h = G.half
  if ga <= 0 or h <= EPS or not self:cut(G.texture, cx - h, cx + h, cy - h, cy + h, 0, 1, 0, 1) then
    G.texture:Hide()
  else
    tint(G.texture, G.color, ga)
  end
end

-- bound returns when the run's last part will have gone at the latest, from its numbers alone (nothing taken).
function runProto:bound()
  local O = self.timing
  local last = self.part
  if self.phase == "Open" then
    if (O.Dock or O.Pop) and O.Away then last = math.max(last, O.Away[2]) end
    if O.Sparkles and O.Pop then last = math.max(last, O.Sparkles.Time[2] + lifeMost(O.Sparkles.Life)) end
    return last
  end
  self:planClose()
  local te = 0
  for _, w in pairs({ O.Fade and O.Fade.Time or false, O.Slot and O.Slot.Time or false,
    O.Genie and O.Genie.Suck or false, O.Dock and O.Dock.Time or false }) do
    if w then te = math.max(te, w[2]) end
  end
  if O.Trail and O.Genie then
    local Su = O.Genie.Suck
    te = math.max(te, O.Trail.Time[2], Su[2] + genie.GLOW_TIME,
      math.max(math.max(O.Trail.Time[1], Su[1]), Su[1] + genie.MOTE_BIRTH * span(Su)) + 1.2 * genie.MOTE_LIFE)
  end
  if O.Sheet or O.Dock then
    last = math.max(last, self:after(te))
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
  genie.living[self] = true
  local driver = genie:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      genie:Step(elapsed)
    end)
  end
end

function genie:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

genie.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = genie.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function genie:Step(elapsed)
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
  genie.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(genie.pool, t)
  end
  self.taken, self.sparkles, self.lights = {}, {}, {}
  self.streaks, self.motes, self.glow = nil, nil, nil
  self.window, self.frame, self.shadow, self.dock = nil, nil, nil, nil
  if self.sheet then
    self.sheet.cells = {}
  end
  self.own, self.lum = {}, {}
end

genie:Init()
