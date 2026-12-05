local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no glaze then, and HeraldHooks, finding no engine, leaves every panel
-- alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Glaze opens a Next panel as an Aero glass window zooming up from the taskbar: a glass taskbar rises along the
-- bottom of the room (the body grown by Margin, on the screen: a full bag's is the screen's bottom), its art tiled along
-- it by length, soft at both ends but where the screen cuts it; a glossy taskbar button lights under the body's middle,
-- its hot-track glow coming up behind it, and presses as if clicked (it dips and the glow flares, then rests); a small
-- live thumbnail of the window (the window's own lattice of the body's art in its own glass frame, at a small scale)
-- pops up out of the button and settles above it; then the thumbnail zooms up into the window with the Aero
-- fade-and-scale, fast then easing to rest, every corner on a straight path, landing exactly on the body (the same
-- textures all the way: never a second copy swapped in); the panel shows under it over Reveal and the window, its frame,
-- the taskbar and the button fade over Away; a diagonal specular glint sweeps across the glass from the top left to the
-- bottom right, sparkles twinkling at the frame's corners as its middle passes them. It closes the panel in a Flip 3D
-- tilt: the window (the body's art as a sheet of cells in its glass frame, laid over the panel as it fades) turns in true
-- perspective about a vertical axis through its middle, its outer side receding (every corner a point in space seen
-- through one camera, each cell a trapezoid whose corners are its neighbours'), the far side shaded darker, into the
-- front slot of a cascading stack of ghost glass windows fading in behind it toward the inner side and up, each further
-- one smaller and dimmer; then the stack scrolls: the window slides back through the stack to its rear slot while the
-- ghosts step forward a slot each (each unseen as it is passed, so no window ever jumps in front of another); then the
-- whole stack fades away (Panel.Glaze; the Aero Glass theme).
-- The sibling of Herald.lua ... Tangle.lua: the same contract, driven by HeraldHooks, the same means (pooled 1 x 1 quads
-- on its own layer, DIALOG level 63, over every panel, their corners moved with SetVertexOffset; the calls Tangle makes:
-- style:TexturePath and style:RGBA (BetterBags next/style.lua: RGBA at line 172, TexturePath at 202), style:CreateColor
-- (line 188) for gradients (TextureBase:SetGradient, as Stampede's drawKodo and Tangle's soil), SetTexture with both
-- wrap modes (CLAMP and REPEAT, the client's WRAPMODE values, Blizzard_SharedXML/UI.xsd), SetBlendMode, SetVertexColor,
-- SetVertexOffset, SetTexCoord's eight numbers, SetDrawLayer, SetSnapToPixelGrid and SetTexelSnappingBias; the body's
-- rect only through panel:BodyRect(), its side through panel.side, its size through panel:IsSmall() (BetterBags
-- next/panel.lua: a panel is small when its size is "small")). take hands a pooled texture out with SetVertexColor,
-- which clears any gradient (warcraft.wiki.gg Region:SetVertexColor). quad is Hunt's and Tangle's: it says which corner
-- landed in which vertex slot, and every gradient is set by those slots, so it lights the right way on the screen on
-- both sides (Mag'har review 1 and 2).
--
-- Geometry is worked out for a panel on the right of the screen, whose inner side (away from its screen edge) is the
-- body's left, and mirrored about the body's middle on a panel on the left, as the rest ornaments are: the frame's art
-- is flipped with it as theirs is (Chrome.Mirror = false keeps it unflipped, for a theme whose frame ornaments say
-- Mirror = false), so the frame the engine draws is the frame the panel shows. The light does not mirror: the glint and
-- its sparkles are worked out on the screen, from its top left, on both sides; the depth shade follows depth (the far
-- side darker wherever it is). What tiles the body (the window's and the sheet's cells) carries the body's art at Tile
-- units a repeat from where the panel's own fill starts (its top left on the screen, FillRect: past a docked body's
-- edge), as the panel's fill does.
--
-- (Named Chrome, not Frame: BetterBags' theme check, sonata/next.lua, reads every key named Frame as its own frame
-- spec.) The frame (Chrome, in each phase): window.png drawn as its nine slices (Slice: the Left, Right, Top and
-- Bottom margins of the art in pixels of a Canvas-pixel square), never with the client's slice margins: each band is a
-- quad of its own (split into strips at the sheet's columns where perspective needs them), its texture coordinates by the
-- slice it lies in. Where the bands lie at rest is data, so they match the rest chrome: Full and Small (by
-- panel:IsSmall()), each giving its sides (Inner, Outer, Top, Bottom; a side left out has no band) as { Out, Width }: its
-- outer edge Out units past the body's edge (less than nothing: inside it), Width units thick. A band the screen cuts is
-- cut there with its art (texture coordinates cut with it), so it shows exactly the part the screen shows of the
-- panel's own.
--
-- Every fade is by time (at least FADE_TIME, over several frames at 30 a second: the Tauren reviews), never from nothing
-- to full in a frame; where two fades meet the gentler is taken (their least), never their product. Every eased growth
-- is at least PANEL_FADE long. Everything travelling (every corner of the thumbnail and the window as they zoom, of the
-- taskbar's rising edge, of each window of the stack as it turns and scrolls, the glint's band, the sparkles' corners)
-- is bounded in its whole speed, across and down together, by TRAVEL_SPEED (scaled): what cannot travel its whole way in
-- its time starts nearer (the thumbnail larger and higher, the glint's band partly over the glass), or travels less far
-- (the stack's turn and depth) and never later (Reveal and Away are the data's: Soar review A1). Every part moves in the
-- body grown by Margin clipped to the screen (UIParent's rect, mirrored on the left; Soar and Hunt reviews): the
-- thumbnail and the zoom are held in it (straight paths between poses inside it stay inside it), and the stack is seen
-- through a camera whose principal point is inside it, every point of every window between the room's point it would
-- rest on and that principal point, so it cannot leave it. A body of nothing draws nothing out of it and divides by
-- nothing (the Undead review).
--
-- Opening (Zoom):
--   The taskbar (Taskbar): Texture (taskbar.png: 256 x 64, seamless along, its glass in the top TASK_CONTENT of its
--     rows) along the room's bottom, Height tall, tiled every TASK_TILE of its height along it by length, rising over
--     Time (its top line climbing from the room's bottom, smoothstep, its art's top rows first, as an auto-hidden taskbar
--     slides up from the screen's edge), fading in over FADE_TIME; soft at each end over TASK_SOFT of its height (a
--     gradient by the slots), but solid to an end the screen cuts (a docked bag's screen edge).
--   The button (Button): Texture (taskbutton.png, BUTTON_ASPECT as tall as wide) Width across on the taskbar's glass
--     under the body's middle, popping up from BUTTON_POP of its size over Time and fading in over FADE_TIME; Hot
--     (hot.png, ADD, in Glow) HOT_SPREAD of its width behind it, at HOT_REST of its strength, flaring to all of it and
--     the button dipping PRESS_DIP as it is pressed (at the thumbnail's start, over PRESS_TIME either side, smoothstep).
--   The thumbnail (Thumb): the window (Window: the body's art, Texture, tiled at Tile, as a lattice of at most MAX_WINDOW
--     cells about Cell across) in its frame, scaled so its frame is Width across, its foot THUMB_GAP above the taskbar's
--     glass over the button, popping out of the button (from THUMB_POP of that size at the button's middle) over Time,
--     easing (1 - (1 - u)^p, p up to THUMB_EASE, less where TRAVEL_SPEED or SIZE_STEP would not allow it), fading in
--     over FADE_TIME at THUMB_ALPHA of its strength.
--   The zoom (Zoom): from the thumbnail's last pose, over Time, every corner on a straight line to its place on the
--     body (one eased share for all: 1 - (1 - u)^p, p up to ZOOM_EASE: fast, then easing to rest), coming up to its full
--     strength; landed exactly by its end (Check: by Reveal's start).
--   The panel shows under the window over Reveal; the window, its frame, the taskbar, the button and its glow fade over
--     Away.
--   The glint (Glint): Texture (sweep.png, ADD: a band through its middle at Angle degrees, its soft half-width Soft of
--     the canvas, nothing at the canvas's edges) on one quad over the body, its texture coordinates sliding so its band
--     crosses the body from the top left to the bottom right over Time at an even speed; the canvas is drawn large enough
--     that a point the band passes brightens at most GLINT_STEP a frame at 30 a second (its band's half-width at least
--     its frame's travel over GLINT_STEP). It comes up over FADE_TIME before Time with its band waiting off the glass,
--     and goes over FADE_TIME after.
--   The sparkles (Sparkles): Count (up to MAX_SPARKLES) four-point stars (Texture, ADD) Size across at the frame's
--     corners (top left, bottom right, top right, bottom left on the screen), each born as the band's middle passes it,
--     living Life: growing from SPARK_GROW of its size and back (a half sine; the lesser of that and its fade),
--     turning SPARK_SPIN a second, faded in and out over FADE_TIME.
--
-- Closing (Flip; the panel fades over Vanish and hides at Hide):
--   The sheet (Sheet): the body's art (Texture, Tile) as a lattice of at most MAX_SHEET cells, at most MAX_COLS columns,
--     about Cell across, with its frame (Chrome), shown over In (linear, at least FADE_TIME): the close's first frame is
--     the panel at rest.
--   The camera: one for every window: a principal point STACK_IN of the way from the body's middle to the room's inner
--     side and STACK_UP of the way to its top (so each slot further back is seen nearer it: the stack cascades toward
--     the inner side and up, as far as the room lets it), FOCAL times the body's larger side away. A window is a
--     flat rect (the body and its frame) turned about the vertical line through the body's middle by an angle, its outer
--     side away, pushed back z: a point dx from that line and dy up lies at x = dx cos a, depth z + dx sin a, and is seen
--     at the principal point plus its offset from it times F / (F + depth). Vertical lines stay vertical; each cell's
--     corners are shared with its neighbours' (no seam, no overlap). Its light is 1 less FAR_DARK of how far its depth
--     reaches past its middle's (a gradient by the slots across each cell and strip).
--   The tilt (Tilt): over Time (from Vanish's end: Check), smoothstep, the window turns to Angle degrees and goes back to
--     the front slot (the deeper of TILT_SHRINK of its size and as deep as its near side never comes nearer than the
--     screen).
--   The stack (Stack): Count (up to MAX_GHOSTS) ghost windows (Texture, ghost.png, nine-sliced as the frame, GHOST_COLS
--     strips across its middle, Alpha) in the slots behind (each SLOT_SHRINK of the one before, its light DIM of it),
--     turned as the window is, fading in one after another over Time.
--   The flip (Flip): over Time (smoothstep), the window goes back through the stack to its rear slot (Count slots back)
--     while every ghost comes forward one; each window is drawn behind those in front of it (its draw layer by its slot),
--     and as the window passes a ghost (where their slots meet) that ghost is unseen (within SWAP_HOLD of that time,
--     going and coming back over FADE_TIME), so the swap of which is drawn over which shows nothing and the bag's window
--     is seen all the way back.
--   The fade (Fade): every window fades evenly by time over Time.
--   The stack's turn and depth (and the slots' step) travel less far where TRAVEL_SPEED would not let them go in their
--     time.
--
-- A run keeps the theme's spec, its art and its colors as it began; the close draws at the panel's strength as it began.
-- ClearTime(phase, panel) is an upper bound on when the phase's last part has gone for that panel's body (closed form);
-- a run lingers until its own clear time (run.clear).
local glaze = {}
ns.Glaze = glaze
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, glaze)

glaze.Style = style
glaze.Random = math.random
glaze.BUDGET = 0.95
-- A window a part lights or moves over is at least this long (shorter, it went from nothing to full in one frame).
glaze.MIN_SPAN = 0.03
-- Every fade by time takes at least this long: linear, under 0.3 of a part's strength a frame at 30 frames a second.
glaze.FADE_TIME = 0.12
-- The panel's own alpha (Draw's return) comes and goes by smoothstep over Reveal and Vanish, at least this long:
-- smoothstep's steepest is 1.5 a span, 0.333 of it a frame at 30 a second. Every eased growth is held to it too.
glaze.PANEL_FADE = 0.15
-- Anything travelling, across and down together, at most this many units a second (scaled).
glaze.TRAVEL_SPEED = 5000
-- The least Bag Scale BetterBags allows (its slider, config/catalog.lua: min = 50): ClearTime with no body assumes it.
glaze.LEAST_SCALE = 0.5
-- A growth's size steps at most this share of its whole a frame at 30 a second.
glaze.SIZE_STEP = 0.3
-- The share of TRAVEL_SPEED a planned motion aims for (the rest is room for its sampling).
glaze.SHARE = 0.9

-- The open's parts.
glaze.MAX_WINDOW = 48
glaze.MAX_SPARKLES = 4
glaze.TASK_CONTENT = 0.75
glaze.TASK_TILE = 4
glaze.TASK_SOFT = 2
glaze.BUTTON_ASPECT = 0.5
glaze.BUTTON_POP = 0.85
glaze.PRESS_DIP = 0.1
glaze.PRESS_TIME = 0.12
glaze.HOT_SPREAD = 1.7
glaze.HOT_REST = 0.5
glaze.HOT_SWELL = 0.15
glaze.THUMB_GAP = 8
glaze.THUMB_POP = 0.6
glaze.THUMB_ALPHA = 0.85
glaze.THUMB_EASE = 2
glaze.ZOOM_EASE = 3
glaze.GLINT_LEAST = 0.3
glaze.GLINT_STEP = 0.3
glaze.SPARK_SPIN = 1.2
glaze.SPARK_GROW = 0.25
glaze.SPARK_IN = 0.25

-- The close's parts.
glaze.MAX_SHEET = 40
glaze.MAX_COLS = 8
glaze.MAX_GHOSTS = 3
glaze.GHOST_COLS = 4
glaze.MAX_ANGLE = 60
glaze.TILT_SHRINK = 0.9
glaze.SLOT_SHRINK = 0.8
glaze.FOCAL = 2.2
glaze.STACK_IN = 0.9
glaze.STACK_UP = 0.9
glaze.DIM = 0.8
glaze.FAR_DARK = 0.45
glaze.SWAP_HOLD = 0.02
glaze.DEFAULT_SLICE = { 12, 12, 28, 12 }
glaze.DEFAULT_CANVAS = 256

-- What a run takes, worst case, for any data Check takes. The open: its window's cells, the frame's eight pieces, the
-- taskbar's three, the button and its glow, the glint and the sparkles. The close: its sheet's cells; the frame's top
-- and bottom bands split at every column line (at most MAX_COLS + 1 of them, and the bands' own three pieces across) and
-- its two side bands; each ghost's three rows of GHOST_COLS + 2 pieces.
glaze.OPEN_MOST = glaze.MAX_WINDOW + 8 + 3 + 2 + 1 + glaze.MAX_SPARKLES
glaze.CLOSE_MOST = glaze.MAX_SHEET + 2 * (glaze.MAX_COLS + 4) + 2 + glaze.MAX_GHOSTS * 3 * (glaze.GHOST_COLS + 2)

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
glaze.KEYS = { Open = true, Close = true }
glaze.OPEN_KEYS = keys({ "Reveal", "Away", "Margin", "Taskbar", "Button", "Thumb", "Zoom", "Window", "Chrome", "Glint",
  "Sparkles" })
glaze.CLOSE_KEYS = keys({ "Hide", "Vanish", "Margin", "Sheet", "Chrome", "Tilt", "Stack", "Flip", "Fade" })
local FRAME_KEYS = with({ "Slice", "Canvas", "Mirror", "Full", "Small" })
glaze.PART_KEYS = {
  ["Open.Taskbar"] = with({ "Height", "Time" }),
  ["Open.Button"] = with({ "Hot", "Glow", "Width", "Time" }),
  ["Open.Thumb"] = keys({ "Width", "Time" }),
  ["Open.Zoom"] = keys({ "Time" }),
  ["Open.Window"] = with({ "Tile", "Cell" }),
  ["Open.Chrome"] = FRAME_KEYS,
  ["Open.Glint"] = with({ "Time", "Angle", "Soft" }),
  ["Open.Sparkles"] = with({ "Count", "Size", "Life" }),
  ["Close.Sheet"] = with({ "Tile", "Cell", "In" }),
  ["Close.Chrome"] = FRAME_KEYS,
  ["Close.Tilt"] = keys({ "Time", "Angle" }),
  ["Close.Stack"] = with({ "Count", "Time" }),
  ["Close.Flip"] = keys({ "Time" }),
  ["Close.Fade"] = keys({ "Time" }),
}
local SIDES = keys({ "Inner", "Outer", "Top", "Bottom" })
local BAND = keys({ "Out", "Width" })

local N, WINDOW = "number", "window"
local FRAME = { keys = FRAME_KEYS, parts = { Full = "Chrome.Size", Small = "Chrome.Size" },
  kinds = { Texture = "texture", Alpha = N, Slice = "slice", Canvas = "positive?", Mirror = "boolean?" } }
local SCHEMA = {
  [""] = { keys = glaze.KEYS, parts = { Open = "Open", Close = "Close" } },
  Open = { keys = glaze.OPEN_KEYS, parts = { Taskbar = "Open.Taskbar", Button = "Open.Button", Thumb = "Open.Thumb",
    Zoom = "Open.Zoom", Window = "Open.Window", Chrome = "Open.Chrome", Glint = "Open.Glint",
    Sparkles = "Open.Sparkles" },
    kinds = { Reveal = WINDOW, Away = WINDOW, Margin = "nonnegative?" } },
  ["Open.Taskbar"] = { kinds = { Texture = "texture", Alpha = N, Height = "positive", Time = WINDOW } },
  ["Open.Button"] = { kinds = { Texture = "texture", Hot = "texture", Alpha = N, Width = "positive", Time = WINDOW } },
  ["Open.Thumb"] = { kinds = { Width = "positive", Time = WINDOW } },
  ["Open.Zoom"] = { kinds = { Time = WINDOW } },
  ["Open.Window"] = { kinds = { Texture = "texture", Alpha = N, Tile = "positive?", Cell = "positive?" } },
  ["Open.Chrome"] = FRAME,
  ["Open.Glint"] = { kinds = { Texture = "texture", Alpha = N, Time = WINDOW, Angle = "angle?", Soft = "soft?" } },
  ["Open.Sparkles"] = { kinds = { Texture = "texture", Alpha = N, Count = "sparkles", Size = "positive",
    Life = "life" } },
  Close = { keys = glaze.CLOSE_KEYS, parts = { Sheet = "Close.Sheet", Chrome = "Close.Chrome", Tilt = "Close.Tilt",
    Stack = "Close.Stack", Flip = "Close.Flip", Fade = "Close.Fade" },
    kinds = { Hide = N, Vanish = WINDOW, Margin = "nonnegative?" } },
  ["Close.Sheet"] = { kinds = { Texture = "texture", Alpha = N, Tile = "positive?", Cell = "positive", In = WINDOW } },
  ["Close.Chrome"] = FRAME,
  ["Close.Tilt"] = { kinds = { Time = WINDOW, Angle = "tilt" } },
  ["Close.Stack"] = { kinds = { Texture = "texture", Alpha = "unit?", Count = "ghosts", Time = WINDOW } },
  ["Close.Flip"] = { kinds = { Time = WINDOW } },
  ["Close.Fade"] = { kinds = { Time = WINDOW } },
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
add(NEEDS, "Open.Taskbar", { { "Texture", "texture" }, { "Height", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Open.Button", { { "Texture", "texture" }, { "Hot", "texture" }, { "Width", "positive" },
  { "Time", WINDOW } })
add(NEEDS, "Open.Thumb", { { "Width", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Open.Zoom", { { "Time", WINDOW } })
add(NEEDS, "Open.Window", { { "Texture", "texture" } })
add(NEEDS, "Open.Chrome", { { "Texture", "texture" }, { "Slice", "slice" } })
add(NEEDS, "Open.Glint", { { "Texture", "texture" }, { "Time", WINDOW } })
add(NEEDS, "Open.Sparkles", { { "Texture", "texture" }, { "Count", "sparkles" }, { "Size", "positive" },
  { "Life", "life" } })
add(NEEDS, "Close.Sheet", { { "Texture", "texture" }, { "Cell", "positive" }, { "In", WINDOW } })
add(NEEDS, "Close.Chrome", { { "Texture", "texture" }, { "Slice", "slice" } })
add(NEEDS, "Close.Tilt", { { "Time", WINDOW }, { "Angle", "tilt" } })
add(NEEDS, "Close.Stack", { { "Texture", "texture" }, { "Count", "ghosts" }, { "Time", WINDOW } })
add(NEEDS, "Close.Flip", { { "Time", WINDOW } })
add(NEEDS, "Close.Fade", { { "Time", WINDOW } })

local MESSAGES = {
  [N] = "a number",
  [WINDOW] = "two numbers from 0, the first earlier",
  ["unit?"] = "a share from 0 to 1",
  ["angle?"] = "degrees from -90 to 90",
  ["soft?"] = "a share more than 0, at most 0.25",
  tilt = "degrees from 0 to " .. glaze.MAX_ANGLE,
  ghosts = "a whole number from 0 to " .. glaze.MAX_GHOSTS,
  sparkles = "a whole number from 0 to " .. glaze.MAX_SPARKLES,
  positive = "more than nothing",
  ["positive?"] = "more than nothing",
  nonnegative = "no less than nothing",
  ["nonnegative?"] = "no less than nothing",
  ["boolean?"] = "true or false",
  life = "more than nothing, or two numbers more than nothing, the first no larger",
  texture = "a texture",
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

local function unit(v)
  return type(v) == "number" and finite(v) and v >= 0 and v <= 1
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
  elseif kind == "unit?" then
    return v == nil or unit(v)
  elseif kind == "angle?" then
    return v == nil or (num(v) and v >= -90 and v <= 90)
  elseif kind == "soft?" then
    return v == nil or (num(v) and v > 0 and v <= 0.25)
  elseif kind == "tilt" then
    return num(v) and v >= 0 and v <= glaze.MAX_ANGLE
  elseif kind == "ghosts" then
    return count(v) and v <= glaze.MAX_GHOSTS
  elseif kind == "sparkles" then
    return count(v) and v <= glaze.MAX_SPARKLES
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
local ART_KEYS = { "Texture", "Hot" }
local COLOR_KEYS = { "Color", "Glow" }

-- Check returns what a Panel.Glaze gets wrong, each as "Panel.Glaze.<path>: problem" (unknown keys, non-tables, kinds,
-- what a run needs, parts without what they belong to, art and colours its theme lacks; the open's Reveal by BUDGET and
-- at least PANEL_FADE, Away from Reveal's end and at least FADE_TIME; the button from the taskbar's start, the thumbnail
-- from FADE_TIME after the button's (lit before it is pressed), the zoom from the thumbnail's end and landed by Reveal's
-- start, the glint from FADE_TIME after the zoom's end and Reveal's start (it comes up over FADE_TIME before its Time),
-- at least GLINT_LEAST; every eased growth at least PANEL_FADE; the close's Vanish by Hide and at least PANEL_FADE, the
-- sheet up by Vanish's start over at least FADE_TIME, the tilt from Vanish's end and at least PANEL_FADE, the stack
-- from the tilt's start and at least FADE_TIME, the flip from the tilt's and the stack's ends and at least 2 PANEL_FADE,
-- the fade at least 2 FADE_TIME from the flip's start (else the tilt's end, else Vanish's) to the flip's end or later;
-- a slice inside its canvas; lives of 2 FADE_TIME); empty for one with nothing wrong. Bad data is refused here rather
-- than drawn some way: the hooks turn themselves off for the session on any failure in a run. Names are read against
-- theme's Palette and Textures (the theme in use, NextStyle's, when none is given); a file by path or ID, or a colour
-- given outright, is what it is.
---@param spec table
---@param theme? table
---@return string[]
function glaze:Check(spec, theme)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Glaze." .. path .. ": " .. text)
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
    local allowed = P.keys or glaze.PART_KEYS[id]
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
    for _, k in ipairs(COLOR_KEYS) do
      local v = node[k]
      if allowed[k] and type(v) == "string" and palette[v] == nil then
        problem(path .. "." .. k, "no color named " .. v)
      end
    end
  end
  if type(spec) ~= "table" then
    return { "Panel.Glaze: a table" }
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
  local Tb, Bu, Th, Zo, Gl = part(O, "Taskbar"), part(O, "Button"), part(O, "Thumb"), part(O, "Zoom"), part(O, "Glint")
  if Tb and not named["Open.Away"] and not fits(WINDOW, O.Away) then
    problem("Open.Away", MESSAGES[WINDOW])
  end
  needs(O, "Button", "Taskbar", "Open.Button", "it lights on it")
  needs(O, "Thumb", "Button", "Open.Thumb", "it pops up out of it")
  needs(O, "Thumb", "Window", "Open.Thumb", "it is the window, small")
  needs(O, "Zoom", "Thumb", "Open.Zoom", "it zooms up from it")
  needs(O, "Window", "Zoom", "Open.Window", "it zooms up into place")
  needs(O, "Chrome", "Window", "Open.Chrome", "it frames it")
  needs(O, "Sparkles", "Glint", "Open.Sparkles", "they twinkle as it passes")
  local tb, bu, th, zo, gl = win(Tb, "Time"), win(Bu, "Time"), win(Th, "Time"), win(Zo, "Time"), win(Gl, "Time")
  long(Tb, "Time", "Open.Taskbar.Time", PF)
  long(Bu, "Time", "Open.Button.Time", PF)
  long(Th, "Time", "Open.Thumb.Time", PF)
  long(Zo, "Time", "Open.Zoom.Time", PF)
  long(Gl, "Time", "Open.Glint.Time", self.GLINT_LEAST)
  order(tb and bu and bu[1] < tb[1] - EPS, "Open.Button.Time", "from the taskbar's start")
  order(bu and th and th[1] < bu[1] + FT - EPS, "Open.Thumb.Time", "from FADE_TIME after the button's start")
  order(th and zo and zo[1] < th[2] - EPS, "Open.Zoom.Time", "from the thumb's end")
  order(zo and reveal and zo[2] > reveal[1] + EPS, "Open.Zoom.Time", "landed by Reveal's start")
  -- (it comes up over FADE_TIME before its Time: never over what is not there yet, the window still zooming or the
  -- panel not begun to show; review 3, 4)
  if gl then
    local ready = math.max(zo and zo[2] or 0, reveal and reveal[1] or 0)
    order(gl[1] < ready + FT - EPS, "Open.Glint.Time", "from FADE_TIME after the zoom's end and Reveal's start")
  end
  short(part(O, "Sparkles"), "Life", "Open.Sparkles.Life", 2 * FT)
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
  local Sh, Ti, St, Fl, Fa = part(C, "Sheet"), part(C, "Tilt"), part(C, "Stack"), part(C, "Flip"), part(C, "Fade")
  needs(C, "Chrome", "Sheet", "Close.Chrome", "it frames it")
  needs(C, "Tilt", "Sheet", "Close.Tilt", "it turns it")
  needs(C, "Fade", "Sheet", "Close.Fade", "it fades it")
  needs(C, "Sheet", "Fade", "Close.Sheet", "it goes by it")
  needs(C, "Stack", "Tilt", "Close.Stack", "its ghosts turn with it")
  needs(C, "Flip", "Stack", "Close.Flip", "it scrolls it")
  local vanish = C and win(C, "Vanish")
  local inW, ti, st, fl, fa = win(Sh, "In"), win(Ti, "Time"), win(St, "Time"), win(Fl, "Time"), win(Fa, "Time")
  long(Sh, "In", "Close.Sheet.In", FT)
  order(inW and vanish and inW[2] > vanish[1] + EPS, "Close.Sheet.In", "up by Vanish's start")
  long(Ti, "Time", "Close.Tilt.Time", PF)
  -- Nothing moves before the panel under it has gone (Avalanche's rule).
  order(ti and vanish and ti[1] < vanish[2] - EPS, "Close.Tilt.Time", "from Vanish's end")
  long(St, "Time", "Close.Stack.Time", FT)
  order(st and ti and st[1] < ti[1] - EPS, "Close.Stack.Time", "from the tilt's start")
  long(Fl, "Time", "Close.Flip.Time", 2 * PF)
  order(fl and ti and fl[1] < ti[2] - EPS, "Close.Flip.Time", "from the tilt's end")
  order(fl and st and fl[1] < st[2] - EPS, "Close.Flip.Time", "from the stack's end")
  long(Fa, "Time", "Close.Fade.Time", 2 * FT)
  if fa then
    if fl then
      order(fa[1] < fl[1] - EPS, "Close.Fade.Time", "from the flip's start")
      order(fa[2] < fl[2] - EPS, "Close.Fade.Time", "to the flip's end or later")
    elseif ti then
      order(fa[1] < ti[2] - EPS, "Close.Fade.Time", "from the tilt's end")
    elseif vanish then
      order(fa[1] < vanish[2] - EPS, "Close.Fade.Time", "from Vanish's end")
    end
  end
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4

---@class NextGlazeRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesGlazeRun')
end

function glaze:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function glaze:Spec()
  return style.Theme.Panel.Glaze or nil
end

function glaze:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function glaze:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

local newRun

function glaze:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function glaze:OpenTime()
  return self:OpenLock()
end

function glaze:CloseTime()
  return self:Spec().Close.Hide
end

-- ClearTime(phase, panel) is when the phase's last part has gone, for the panel's body: no run lingers past it. With no
-- panel, for a body as tall and as wide as UIParent (the most a panel's body can be), at full scale and at LEAST_SCALE.
function glaze:ClearTime(phase, panel)
  local S = self:Spec()
  if panel ~= nil then
    return newRun(S, phase, panel):bound()
  end
  local clear = 0
  for _, scale in ipairs({ 1, glaze.LEAST_SCALE }) do
    local body = { BodyRect = function()
      return 0, UIParent:GetHeight(), UIParent:GetHeight(), UIParent:GetWidth(), scale
    end }
    clear = math.max(clear, newRun(S, phase, body):bound())
  end
  return clear
end

function glaze:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(63)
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
  return range[1] + (range[2] - range[1]) * glaze.Random()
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
  return L * (0.8 + 0.2 * glaze.Random())
end

local function hyp(x, y)
  return math.sqrt(x * x + y * y)
end

-- ease is the open's easing out: 1 - (1 - u)^p (its steepest p, at its start; landing still for p over 1).
local function ease(u, p)
  u = clamp(u, 0, 1)
  return 1 - (1 - u) ^ p
end

-- take hands out a pooled texture with nothing left of its last run: no gradient (SetVertexColor replaces one, as the
-- client does: warcraft.wiki.gg Region:SetVertexColor; BetterBags' mock likewise), the whole of its art, its corners
-- where its rect puts them, hidden.
local function take(drawLayer, sublevel)
  local t = table.remove(glaze.pool)
  if t == nil then
    local layer = glaze:Layer()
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

-- lit lights a texture quad drew with a gradient of its corners' light (each corner's l, times dim: its colour darkened,
-- its alpha the same everywhere), by the vertex slots as shade does.
local function lit(t, c, a, b, cc, d, alpha, dim)
  local function col(l)
    return style:CreateColor({ c[1] * l * dim, c[2] * l * dim, c[3] * l * dim }, c[4] * alpha)
  end
  if math.abs(a.l - b.l) <= 1e-9 and math.abs(cc.l - d.l) <= 1e-9 then
    t:SetGradient("HORIZONTAL", col(a.l), col(cc.l))
  else
    t:SetGradient("VERTICAL", col(b.l), col(a.l))
  end
end

-- Draw layers. The open: the taskbar, the button, its glow, the window's cells, its frame; the glint and the sparkles
-- over all (OVERLAY). The close: each window on a layer of its own by its slot (the front OVERLAY ... the back
-- BACKGROUND), its cells under its frame.
local OPEN_LAYERS = { taskbar = 0, hot = 1, button = 2, cell = 4, frame = 6, glint = 0, sparkle = 2 }
local DEPTH_LAYERS = { "OVERLAY", "ARTWORK", "BORDER", "BACKGROUND" }
local CELL_SUB, FRAME_SUB = 0, 2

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
    sparkles = {}, ghosts = {}, taken = {}, own = {}, lum = {},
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
  -- (where the screen, not Margin, ends the room: a full panel docked at the screen's edge)
  run.screenL, run.screenR = left - run.margin < sl, left + width + run.margin > sr
  run.yb = math.min(top - height, math.max(top - height - run.margin, 0))
  run.yt = math.max(top, math.min(top + run.margin, sh))
  run.most = glaze.TRAVEL_SPEED * scale
  run.vmax = run.most * glaze.SHARE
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

function glaze:Begin(panel, phase)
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

-- hold keeps a part at x, y, ex and ey its half extents, inside the body grown by Margin.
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
-- b and c trade places (Hunt's fix). A corner's g and l (its strength and light, for shade and lit) go with it.
function runProto:quad(t, a, b, c, d)
  if self.mirrored then
    local m = 2 * self.axis
    a = { x = m - a.x, y = a.y, u = a.u, v = a.v, g = a.g, l = a.l }
    b = { x = m - b.x, y = b.y, u = b.u, v = b.v, g = b.g, l = b.l }
    c = { x = m - c.x, y = c.y, u = c.u, v = c.v, g = c.g, l = c.l }
    d = { x = m - d.x, y = d.y, u = d.u, v = d.v, g = d.g, l = d.l }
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
function runProto:turned(t, x, y, hx, hy, ang)
  local c, s = math.cos(ang), math.sin(ang)
  local function at(dx, dy, u, v)
    return { x = x + dx * c - dy * s, y = y + dx * s + dy * c, u = u, v = v }
  end
  return self:quad(t, at(-hx, hy, 0, 0), at(-hx, -hy, 0, 1), at(hx, hy, 1, 0), at(hx, -hy, 1, 1))
end

-- box draws an upright rectangle from l to r and b to tp, its art u0 to u1 and v0 (top) to v1.
function runProto:box(t, l, r, b, tp, u0, u1, v0, v1)
  return self:quad(t, { x = l, y = tp, u = u0, v = v0 }, { x = l, y = b, u = u0, v = v1 },
    { x = r, y = tp, u = u1, v = v0 }, { x = r, y = b, u = u1, v = v1 })
end

-- lattice returns vertices about size apart over the body (at most most cells, larger when needed; one for a body of
-- nothing) and its cells, carrying the art where it lies (tile units, else the body's share): cells { i, j, v } from 1,
-- v its corners UL, LL, UR, LR.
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
-- vertices and cells (as lattice).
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

-- ===== The frame =====

-- frameOf lays a phase's frame out at rest: its rect (unmirrored, uncut: l, r, t, b), its bands (bl, br, bt, bb), the
-- rect the screen and the room leave of it (cl, cr, ct, cb), and its texture coordinates by the nine slices (uv(x, y)).
-- Without a Chrome, the body's rect with no bands.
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
    local cv = F.Canvas or glaze.DEFAULT_CANVAS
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

-- framePieces cuts a frame's bands into pieces: the nine slices but the middle (or with it, for a ghost), the top and
-- bottom rows split at xs (column lines) where given, each cut to the room; each piece its four corners (UL, LL, UR, LR:
-- x, y, u, v).
local function framePieces(R, bl, br, bt, bb, xs, middle, cols)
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
    local splits = {}
    for col = 1, 3 do
      local x0, x1 = cx[col], cx[col + 1]
      local list = { x0 }
      if col == 2 and (row ~= 2 or middle) then
        if xs then
          for _, x in ipairs(xs) do
            if x > x0 + EPS and x < x1 - EPS then table.insert(list, x) end
          end
        elseif cols and cols > 1 then
          for k = 1, cols - 1 do table.insert(list, x0 + (x1 - x0) * k / cols) end
        end
      end
      table.insert(list, x1)
      table.sort(list)
      if not (row == 2 and col == 2 and not middle) then
        for k = 1, #list - 1 do table.insert(splits, { list[k], list[k + 1] }) end
      end
    end
    local y0, y1 = cy[row], cy[row + 1]
    for _, sp in ipairs(splits) do
      table.insert(out, { corner(sp[1], y0), corner(sp[1], y1), corner(sp[2], y0), corner(sp[2], y1),
        empty = sp[2] - sp[1] <= EPS or y0 - y1 <= EPS })
    end
  end
  return out
end

-- ===== The open =====

function runProto:awayAt(t)
  return 1 - ramp(self.away[1], self.away[2], t)
end

-- mapRect returns a pose's rect (the frame's and the body's together, posed: x, y the body's middle's place, k its
-- scale).
function runProto:mapRect(p)
  local R = self.extent
  return p.x + p.k * (R.l - self.cx), p.x + p.k * (R.r - self.cx), p.y + p.k * (R.b - self.cy),
    p.y + p.k * (R.t - self.cy)
end

-- holdPose keeps a pose's rect inside the room: smaller about its middle where it is larger than it, then moved in.
function runProto:holdPose(p)
  local l, r, b, t = self:mapRect(p)
  local k = 1
  if r - l > self.xr - self.xl then k = math.min(k, (self.xr - self.xl) / (r - l)) end
  if t - b > self.yt - self.yb then k = math.min(k, (self.yt - self.yb) / (t - b)) end
  local mx, my = (l + r) / 2, (b + t) / 2
  l, r, b, t = mx + (l - mx) * k, mx + (r - mx) * k, my + (b - my) * k, my + (t - my) * k
  local ox = (l < self.xl and self.xl - l or 0) + (r > self.xr and self.xr - r or 0)
  local oy = (b < self.yb and self.yb - b or 0) + (t > self.yt and self.yt - t or 0)
  return { x = mx + (p.x - mx) * k + ox, y = my + (p.y - my) * k + oy, k = p.k * k }
end

local function lerpPose(a, b, e)
  return { x = lerp(a.x, b.x, e), y = lerp(a.y, b.y, e), k = lerp(a.k, b.k, e) }
end

-- chord returns the furthest any corner of the rect goes between two poses (straight).
function runProto:chord(a, b)
  local al, ar, ab, at = self:mapRect(a)
  local bl, br, bb, bt = self:mapRect(b)
  return math.max(hyp(al - bl, at - bt), hyp(ar - br, at - bt), hyp(al - bl, ab - bb), hyp(ar - br, ab - bb))
end

-- glide plans a move from pose a to pose b over dur: its ease's power (up to most) within TRAVEL_SPEED (its steepest p
-- times its chord) and SIZE_STEP (p times its change of scale, a frame at 30 a second); where even a steady move would
-- pass either, it starts nearer (a moved toward b) and goes steadily. Closed form.
function runProto:glide(a, b, dur, most)
  local D = self:chord(a, b)
  local dk = math.abs(b.k - a.k)
  local lim = D > EPS and self.vmax * dur / D or math.huge
  local size = dk > EPS and glaze.SIZE_STEP * 30 * dur / dk or math.huge
  local least = math.min(lim, size)
  if least < 1 then
    return lerpPose(a, b, 1 - least), 1
  end
  return a, math.min(most, least)
end

function runProto:beginOpen()
  local O, s = self.timing, self.s
  self.reveal = { O.Reveal[1], O.Reveal[2] }
  self.away = O.Away and { O.Away[1], O.Away[2] } or { math.huge, math.huge }
  local Tb, Bu, Th, Zo, Wi, Gl = O.Taskbar, O.Button, O.Thumb, O.Zoom, O.Window, O.Glint
  self.frameRect = self:frameOf(O.Chrome)
  local R = self.frameRect
  self.extent = { l = math.min(self.bodyLeft, R.cl), r = math.max(self.right, R.cr), t = math.max(self.bodyTop, R.ct),
    b = math.min(self.bottom, R.cb) }
  local roomH = self.yt - self.yb
  if Tb then
    local H = math.min(Tb.Height * s, roomH)
    local soft = math.min(glaze.TASK_SOFT * H, (self.xr - self.xl) / 2)
    self.taskbar = { H = H, top = self.yb + H, softL = self.screenL and 0 or soft,
      softR = self.screenR and 0 or soft, pieces = {} }
    for k = 1, 3 do
      local p = { texture = self:take(OPEN_LAYERS.taskbar) }
      p.color = self:paint(p.texture, Tb, "BLEND", nil, nil, "REPEAT", "CLAMP")
      self.taskbar.pieces[k] = p
    end
    if Bu then
      local bw = math.min(Bu.Width * s, self.xr - self.xl, roomH / glaze.BUTTON_ASPECT)
      local bh = bw * glaze.BUTTON_ASPECT
      local bx, by = self:hold(self.cx, self.yb + H * (1 - glaze.TASK_CONTENT / 2), bw / 2, bh / 2)
      self.button = { x = bx, y = by, w = bw, h = bh, texture = self:take(OPEN_LAYERS.button),
        hot = self:take(OPEN_LAYERS.hot) }
      self.button.color = self:paint(self.button.texture, Bu, "BLEND")
      self.button.hotColor = self:paint(self.button.hot, Bu, "ADD", Bu.Glow or Bu.Color, Bu.Hot)
      self.press = Th and Th.Time[1] or (Bu.Time[1] + Bu.Time[2]) / 2
    end
  end
  if Wi and Zo and Th and self.button then
    local L = self:lattice((Wi.Cell or 128) * s, glaze.MAX_WINDOW, Wi.Tile)
    self.window = L
    for _, c in ipairs(L.cells) do
      c.texture = self:take(OPEN_LAYERS.cell)
      c.color = self:paint(c.texture, Wi, "BLEND", nil, nil, "REPEAT", "REPEAT")
    end
    if O.Chrome then
      self.frame = { pieces = {} }
      for _, q in ipairs(framePieces(R, R.bl, R.br, R.bt, R.bb, nil, false)) do
        q.texture = self:take(OPEN_LAYERS.frame)
        q.color = self:paint(q.texture, O.Chrome, "BLEND")
        table.insert(self.frame.pieces, q)
      end
    end
    -- The thumbnail's pose: its frame Thumb.Width across, its foot THUMB_GAP over the taskbar's glass over the button;
    -- popping out of the button. Each move planned in closed form (glide): what would pass TRAVEL_SPEED starts nearer.
    local ew = self.extent.r - self.extent.l
    local fw = R.r - R.l
    local k = fw > EPS and math.min(1, Th.Width * s / fw) or 1
    local rest = { x = self.cx, y = self.cy, k = 1 }
    local thumb = self:holdPose({ x = self.button.x, y = self.taskbar.top + glaze.THUMB_GAP * s
      + k * (self.cy - self.extent.b), k = k })
    local zoomFrom, pz = self:glide(thumb, rest, span(Zo.Time), glaze.ZOOM_EASE)
    local start = self:holdPose({ x = self.button.x, y = self.button.y, k = zoomFrom.k * glaze.THUMB_POP })
    local thumbFrom, pt = self:glide(start, zoomFrom, span(Th.Time), glaze.THUMB_EASE)
    self.poses = { from = thumbFrom, thumb = zoomFrom, rest = rest, pt = pt, pz = pz }
    self.extentW = ew
  end
  if Gl then
    self:planGlint()
  end
end

-- poseAt returns the window's pose at t (unmirrored): its body's middle's place and its scale, and how far it has
-- zoomed (0 the thumbnail, 1 landed).
function runProto:poseAt(t)
  local P = self.poses
  if P == nil then
    return self.cx, self.cy, 1, 1
  end
  local O = self.timing
  local Th, Zo = O.Thumb.Time, O.Zoom.Time
  local p, z = P.from, 0
  if t >= Zo[2] then
    return self.cx, self.cy, 1, 1
  elseif t >= Zo[1] then
    z = ease((t - Zo[1]) / span(Zo), P.pz)
    p = lerpPose(P.thumb, P.rest, z)
  elseif t >= Th[1] then
    p = lerpPose(P.from, P.thumb, ease((t - Th[1]) / span(Th), P.pt))
  end
  return p.x, p.y, p.k, z
end

-- taskbarAt returns how far the taskbar has risen (a share of its height) and its strength.
function runProto:taskbarAt(t)
  local Tb = self.timing.Taskbar.Time
  local a = math.min(ramp(Tb[1], Tb[1] + glaze.FADE_TIME, t), self:awayAt(t))
  return smoothstep(Tb[1], Tb[2], t), a
end

-- buttonAt returns the button's middle, its scale and strength, its glow's size and strength.
function runProto:buttonAt(t)
  local B, Bt = self.button, self.timing.Button.Time
  local bump = 1 - smoothstep(0, glaze.PRESS_TIME, math.abs(t - self.press))
  local a = math.min(ramp(Bt[1], Bt[1] + glaze.FADE_TIME, t), self:awayAt(t))
  local pop = glaze.BUTTON_POP + (1 - glaze.BUTTON_POP) * smoothstep(Bt[1], Bt[2], t)
  local scale = pop * (1 - glaze.PRESS_DIP * bump)
  local hot = glaze.HOT_SPREAD * B.w * (1 + glaze.HOT_SWELL * bump)
  -- (the glow the gentler of its fade and its flare, never their product)
  return B.x, B.y, scale, a, hot, math.min(a, glaze.HOT_REST + (1 - glaze.HOT_REST) * bump)
end

-- planGlint lays the glint's way out on the screen: its band's middle line (at Angle) moving along its normal (toward
-- the bottom right) from just off the body to just off it again, steadily; its canvas Size units across, so the band's
-- soft half-width (Soft of it) is at least its travel a frame at 30 a second over GLINT_STEP; its way no longer than
-- TRAVEL_SPEED allows (then partly over the body at its ends, where it waits as it fades in and out). Closed form.
function runProto:glintPath()
  local G = self.timing.Glint
  local th = math.rad(G.Angle or 50)
  local nx, ny = math.sin(th), -math.cos(th)
  if nx - ny < 0 then nx, ny = -nx, -ny end
  local soft = G.Soft or 0.12
  local dur = span(G.Time)
  local Lh = (self.w * math.abs(nx) + self.h * math.abs(ny)) / 2
  local frames = glaze.GLINT_STEP * 30 * dur
  local Wb = 2 * Lh / math.max(frames - 2, EPS)
  local way = math.min(2 * Lh + 2 * Wb, self.vmax * dur)
  Wb = math.max(Wb, way / math.max(frames, EPS))
  local diag = hyp(self.w, self.h)
  local size = math.max(Wb / soft, 2 * (way / 2 + diag) / (1 - 2 * soft), EPS)
  -- How far along its way the furthest of the frame's corners lies (the last a sparkle is born).
  local R = self:frameOf(self.timing.Chrome)
  local most = -math.huge
  for _, x in ipairs({ math.min(self.bodyLeft, R.cl), math.max(self.right, R.cr) }) do
    for _, y in ipairs({ math.max(self.bodyTop, R.ct), math.min(self.bottom, R.cb) }) do
      most = math.max(most, (self:screenX(x) - self.axis) * nx + (y - self.cy) * ny)
    end
  end
  return { nx = nx, ny = ny, size = size, s0 = -way / 2, s1 = way / 2, dur = dur, from = G.Time[1], to = G.Time[2],
    last = G.Time[1] + dur * clamp((most + way / 2) / math.max(way, EPS), 0, 1) }
end

function runProto:planGlint()
  local G = self.timing.Glint
  local dur = span(G.Time)
  self.glint = self:glintPath()
  self.glint.texture = self:take(OPEN_LAYERS.glint, "OVERLAY")
  local nx, ny = self.glint.nx, self.glint.ny
  self.glint.color = self:paint(self.glint.texture, G, "ADD")
  local Sp = self.timing.Sparkles
  if Sp and Sp.Count > 0 then
    -- At the frame's corners as it rests, on the screen (top left, bottom right, top right, bottom left).
    local R = self.frameRect
    local half = math.min(Sp.Size * self.s / 2, math.min(self.xr - self.xl, self.yt - self.yb) / (2 * math.sqrt(2)))
    local l, r = math.min(self:screenX(R.cl), self:screenX(R.cr)), math.max(self:screenX(R.cl), self:screenX(R.cr))
    local inset = glaze.SPARK_IN * half
    local spots = { { l + inset, R.ct - inset }, { r - inset, R.cb + inset }, { r - inset, R.ct - inset },
      { l + inset, R.cb + inset } }
    for k = 1, Sp.Count do
      local ux, uy = self:hold(self:screenX(spots[k][1]), spots[k][2], half * math.sqrt(2), half * math.sqrt(2))
      local x = self:screenX(ux)
      local sc = (x - self.axis) * nx + (uy - self.cy) * ny
      local born = math.min(self.glint.last, G.Time[1] + dur * clamp((sc - self.glint.s0)
        / math.max(self.glint.s1 - self.glint.s0, EPS), 0, 1))
      local sp = { x = x, y = uy, ux = ux, half = half, born = born, life = lifeOf(Sp.Life),
        turn = math.pi / 4 * glaze.Random(), texture = self:take(OPEN_LAYERS.sparkle, "OVERLAY") }
      sp.color = self:paint(sp.texture, Sp, "ADD")
      table.insert(self.sparkles, sp)
    end
  end
end

-- glintAt returns the glint's band's middle on the screen at t, and its strength (fading in over FADE_TIME before its
-- Time and out over FADE_TIME after, its band waiting at its ends meanwhile).
function runProto:glintAt(t)
  local g = self.glint
  local s = lerp(g.s0, g.s1, ramp(g.from, g.to, t))
  local a = math.min(ramp(g.from - glaze.FADE_TIME, g.from, t), 1 - ramp(g.to, g.to + glaze.FADE_TIME, t))
  return self.axis + g.nx * s, self.cy + g.ny * s, a
end

-- sparkleAt returns a sparkle's half size, its turn and its strength at t.
function runProto:sparkleAt(sp, t)
  local FT = glaze.FADE_TIME
  local stop = sp.born + sp.life
  if t < sp.born or t >= stop then
    return 0, 0, 0
  end
  local f = (t - sp.born) / sp.life
  local a = math.min(ramp(sp.born, sp.born + FT, t), 1 - ramp(stop - FT, stop, t))
  -- (growing out of nothing and back as it fades: no size jumps at either end)
  return sp.half * math.min(a, glaze.SPARK_GROW + (1 - glaze.SPARK_GROW) * math.sin(math.pi * f)), sp.turn
    + glaze.SPARK_SPIN * (t - sp.born), a
end

-- sizes returns, for the frame tests, every part that grows: its size now and its full size.
function runProto:sizes(t)
  local out = {}
  if self.phase == "Open" then
    if self.window then out.window = { select(3, self:poseAt(t)), 1 } end
    if self.taskbar then out.taskbar = { self.taskbar.H * self:taskbarAt(t), math.max(self.taskbar.H, EPS) } end
    if self.button then
      local _, _, sc, _, hot = self:buttonAt(t)
      out.button = { sc, 1 }
      out.hot = { hot, math.max(glaze.HOT_SPREAD * self.button.w * (1 + glaze.HOT_SWELL), EPS) }
    end
    for n, sp in ipairs(self.sparkles) do
      out["sparkle" .. n] = { (self:sparkleAt(sp, t)), math.max(sp.half, EPS) }
    end
  elseif self.sheet then
    local st = self:stateAt(t)
    out.mover = { self.camera.F / (self.camera.F + st.z[0]), 1 }
    for i = 1, #self.ghosts do
      out["ghost" .. i] = { self.camera.F / (self.camera.F + st.z[i]), 1 }
    end
  end
  return out
end

function runProto:drawOpen(t)
  if self.taskbar then
    local T = self.taskbar
    local e, a = self:taskbarAt(t)
    local H = T.H
    local top = self.yb + H * e
    local xs = { self.xl, self.xl + T.softL, self.xr - T.softR, self.xr }
    local tile = glaze.TASK_TILE * H
    for k, p in ipairs(T.pieces) do
      local x0, x1 = xs[k], xs[k + 1]
      if a <= 0 or e <= 0 or x1 - x0 <= EPS or tile <= EPS then
        p.texture:Hide()
      else
        local g0 = k == 1 and 0 or 1
        local g1 = k == 3 and 0 or 1
        local q = { { x = x0, y = top, u = (x0 - self.xl) / tile, v = 0, g = g0 },
          { x = x0, y = self.yb, u = (x0 - self.xl) / tile, v = e, g = g0 },
          { x = x1, y = top, u = (x1 - self.xl) / tile, v = 0, g = g1 },
          { x = x1, y = self.yb, u = (x1 - self.xl) / tile, v = e, g = g1 } }
        local a1, b1, c1, d1 = self:quad(p.texture, q[1], q[2], q[3], q[4])
        if k == 2 then
          tint(p.texture, p.color, a)
        else
          shade(p.texture, p.color, a1, b1, c1, d1, a)
        end
      end
    end
  end
  if self.button then
    local B = self.button
    local x, y, sc, a, hot, ha = self:buttonAt(t)
    if a <= 0 or B.w <= EPS then
      B.texture:Hide()
      B.hot:Hide()
    else
      self:box(B.texture, x - B.w * sc / 2, x + B.w * sc / 2, y - B.h * sc / 2, y + B.h * sc / 2, 0, 1, 0, 1)
      tint(B.texture, B.color, a)
      -- (its whole size about the button, the room cutting it with its art, each side on its own: review 1)
      local h = hot / 2
      if h <= EPS then
        B.hot:Hide()
      else
        local l, r = math.max(x - h, self.xl), math.min(x + h, self.xr)
        local b, tp = math.max(y - h, self.yb), math.min(y + h, self.yt)
        self:box(B.hot, l, r, b, tp, (l - x + h) / hot, (r - x + h) / hot, (y + h - tp) / hot, (y + h - b) / hot)
      end
      tint(B.hot, B.hotColor, ha)
    end
  end
  if self.window then
    local Th = self.timing.Thumb.Time
    local px, py, k, z = self:poseAt(t)
    local a = math.min(ramp(Th[1], Th[1] + glaze.FADE_TIME, t), self:awayAt(t))
      * lerp(glaze.THUMB_ALPHA, 1, z)
    local landed = t >= self.timing.Zoom.Time[2]
    local function at(c)
      if landed then return c end
      return { x = px + k * (c.x - self.cx), y = py + k * (c.y - self.cy), u = c.u, v = c.v }
    end
    for _, c in ipairs(self.window.cells) do
      if a <= 0 or t < Th[1] then
        c.texture:Hide()
      else
        self:quad(c.texture, at(c.v[1]), at(c.v[2]), at(c.v[3]), at(c.v[4]))
        tint(c.texture, c.color, a)
      end
    end
    if self.frame then
      for _, q in ipairs(self.frame.pieces) do
        if a <= 0 or t < Th[1] or q.empty then
          q.texture:Hide()
        else
          self:quad(q.texture, at(q[1]), at(q[2]), at(q[3]), at(q[4]))
          tint(q.texture, q.color, a)
        end
      end
    end
  end
  if self.glint then
    local g = self.glint
    local bx, by, a = self:glintAt(t)
    if a <= 0 then
      g.texture:Hide()
    else
      local function corner(x, y)
        return { x = x, y = y, u = 0.5 + (self:screenX(x) - bx) / g.size, v = 0.5 - (y - by) / g.size }
      end
      self:quad(g.texture, corner(self.bodyLeft, self.bodyTop), corner(self.bodyLeft, self.bottom),
        corner(self.right, self.bodyTop), corner(self.right, self.bottom))
      tint(g.texture, g.color, a)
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
end

-- ===== The close =====

-- beginClose lays the sheet, its frame and the stack out, and the camera they are seen through; then plans the turn and
-- the scroll within TRAVEL_SPEED (sampled: what is too fast travels less far).
function runProto:beginClose()
  local C, s = self.timing, self.s
  local Sh = C.Sheet
  if Sh == nil then
    return
  end
  local cols, rows = 1, 1
  if self.w > 0 and self.h > 0 then
    local cell = Sh.Cell * s
    cols = clamp(math.floor(self.w / cell + 0.5), 1, glaze.MAX_COLS)
    rows = clamp(math.floor(self.h / cell + 0.5), 1, math.floor(glaze.MAX_SHEET / cols))
  end
  self.sheet = self:grid(cols, rows, Sh.Tile)
  for _, c in ipairs(self.sheet.cells) do
    c.texture = self:take(CELL_SUB)
    c.color = self:paint(c.texture, Sh, "BLEND", nil, nil, "REPEAT", "REPEAT")
  end
  local R = self:frameOf(C.Chrome)
  self.frameRect = R
  self.frame = { pieces = {} }
  if C.Chrome then
    local xs = {}
    for i = 0, cols do xs[#xs + 1] = self.sheet.xs[i] end
    for _, q in ipairs(framePieces(R, R.bl, R.br, R.bt, R.bb, xs, false)) do
      q.texture = self:take(FRAME_SUB)
      q.color = self:paint(q.texture, C.Chrome, "BLEND")
      table.insert(self.frame.pieces, q)
    end
  end
  -- The drawn rect (the body and its frame, cut to the room): what every window of the stack is.
  local E = { l = math.min(self.bodyLeft, R.cl), r = math.max(self.right, R.cr), t = math.max(self.bodyTop, R.ct),
    b = math.min(self.bottom, R.cb) }
  self.extent = E
  local St = C.Stack
  if St and C.Tilt then
    local G = { l = E.l, r = E.r, t = E.t, b = E.b, cl = E.l, cr = E.r, ct = E.t, cb = E.b }
    local slice = C.Chrome and C.Chrome.Slice or glaze.DEFAULT_SLICE
    local cv = C.Chrome and C.Chrome.Canvas or glaze.DEFAULT_CANVAS
    G.sl, G.sr, G.st, G.sb = slice[1] / cv, slice[2] / cv, slice[3] / cv, slice[4] / cv
    local function band(w, px)
      return w > EPS and w or px * s
    end
    local bl, br = band(R.bl, slice[1]), band(R.br, slice[2])
    local bt, bb = band(R.bt, slice[3]), band(R.bb, slice[4])
    local kx = bl + br > G.r - G.l and bl + br > 0 and (G.r - G.l) / (bl + br) or 1
    local ky = bt + bb > G.t - G.b and bt + bb > 0 and (G.t - G.b) / (bt + bb) or 1
    for i = 1, St.Count do
      local g = { pieces = {} }
      for _, q in ipairs(framePieces(G, bl * kx, br * kx, bt * ky, bb * ky, nil, true, glaze.GHOST_COLS)) do
        q.texture = self:take(CELL_SUB)
        q.color = self:paint(q.texture, St, "BLEND")
        table.insert(g.pieces, q)
      end
      self.ghosts[i] = g
    end
  end
  -- The camera: its principal point toward the inner side and up, inside the room; FOCAL times the larger side away.
  local F = math.max(glaze.FOCAL * math.max(self.w, self.h), 1)
  local px, py = self:hold(lerp(self.cx, self.xl, glaze.STACK_IN), lerp(self.cy, self.yt, glaze.STACK_UP), 0, 0)
  self.camera = { F = F, x = px, y = py }
  self.half = math.max(self.cx - E.l, E.r - self.cx, EPS)
  local A = C.Tilt and math.rad(C.Tilt.Angle) or 0
  -- The front slot: TILT_SHRINK of its size, and never so near its near side comes nearer than the screen (its depth
  -- at least half its width times its angle: every point between its place and the principal point, in the room).
  self.angle = A
  self.z0 = math.max(F / glaze.TILT_SHRINK - F, self.half * A)
  self.lnShrink = math.log(glaze.SLOT_SHRINK)
  self:planStack()
end

-- depth returns how far back a slot is (slot 0 the front, each further one SLOT_SHRINK of the size of the one before).
function runProto:depth(slot)
  local F = self.camera.F
  local k0 = F / (F + self.z0)
  return F / (k0 * math.exp(self.lnShrink * slot)) - F
end

-- stateAt returns the stack at t: the turn (radians), each window's slot and depth (0 the bag's window, then the
-- ghosts), the flip's share.
function runProto:stateAt(t)
  local C = self.timing
  local et = C.Tilt and smoothstep(C.Tilt.Time[1], C.Tilt.Time[2], t) or 0
  local n = #self.ghosts
  local phi = (C.Flip and n > 0) and smoothstep(C.Flip.Time[1], C.Flip.Time[2], t) or 0
  local st = { a = self.angle * et, slot = {}, z = {}, phi = phi }
  st.slot[0] = n * phi
  st.z[0] = phi > 0 and self:depth(st.slot[0]) or self.z0 * et
  for i = 1, n do
    st.slot[i] = i - phi
    st.z[i] = self:depth(st.slot[i])
  end
  return st
end

-- slotOf returns which slot a window is in at t ("mover" the bag's window, else a ghost's number).
function runProto:slotOf(who, t)
  local st = self:stateAt(t)
  return st.slot[who == "mover" and 0 or who]
end

-- project returns where a point of a window turned by a and pushed back z is seen (unmirrored), and its light.
function runProto:project(x, y, a, z)
  local cam = self.camera
  local dx = x - self.cx
  local back = dx * math.sin(a)
  local k = cam.F / (cam.F + z + back)
  local l = 1 - glaze.FAR_DARK * clamp(back / self.half, 0, 1)
  return cam.x + (self.cx + dx * math.cos(a) - cam.x) * k, cam.y + (y - cam.y) * k, l
end

-- planStack holds the turn and the scroll within TRAVEL_SPEED: each sampled over its time at every corner of every
-- window; what is too fast travels less far (the turn's angle and depth together; the slots' step), so nothing is
-- drawn later.
function runProto:planStack()
  local C = self.timing
  local E = self.extent
  local corners = { { E.l, E.t }, { E.l, E.b }, { E.r, E.t }, { E.r, E.b } }
  local n = #self.ghosts
  local function peak(w)
    local steps = 16
    local dt = span(w) / steps
    local was, most = {}, 0
    for k = 0, steps do
      local st = self:stateAt(w[1] + k * dt)
      for i = 0, n do
        for m, p in ipairs(corners) do
          local x, y = self:project(p[1], p[2], st.a, st.z[i])
          local key = i * 4 + m
          if was[key] then most = math.max(most, hyp(x - was[key][1], y - was[key][2]) / dt) end
          was[key] = { x, y }
        end
      end
    end
    return most
  end
  -- (each again only while it was too fast: the turn's change moves the slots too)
  local again = true
  for _ = 1, 3 do
    if not again then break end
    again = false
    if C.Tilt and span(C.Tilt.Time) > 0 then
      local v = peak(C.Tilt.Time)
      if v > self.vmax then
        local r = self.vmax / v
        self.angle, self.z0, again = self.angle * r, self.z0 * r, true
      end
    end
    if C.Flip and n > 0 then
      local v = peak(C.Flip.Time)
      if v > self.vmax then
        self.lnShrink, again = self.lnShrink * self.vmax / v, true
      end
    end
  end
  -- When each ghost is passed (their slots meet: phi = i / (n + 1)).
  self.swaps = {}
  if C.Flip and n > 0 then
    for i = 1, n do
      self.swaps[i] = C.Flip.Time[1] + span(C.Flip.Time) * unsmooth(i / (n + 1))
    end
  end
end

-- moverAlpha returns the bag's window's strength at t: in over In, out over Fade (the gentler of the two).
function runProto:moverAlpha(t)
  local C = self.timing
  return math.min(ramp(C.Sheet.In[1], C.Sheet.In[2], t), 1 - ramp(C.Fade.Time[1], C.Fade.Time[2], t))
end

-- ghostAlpha returns a ghost's strength at t: in one after another over the stack's Time, unseen as the bag's window
-- passes it (so the swap of which is drawn over which shows nothing, and the bag's window is seen all the way back),
-- out over Fade (the gentlest of them).
function runProto:ghostAlpha(i, t)
  local C = self.timing
  local St = C.Stack.Time
  local n = #self.ghosts
  local from = St[1] + (i - 1) / n * math.max(span(St) - glaze.FADE_TIME, 0)
  local a = math.min(ramp(from, St[2], t), 1 - ramp(C.Fade.Time[1], C.Fade.Time[2], t))
  if self.swaps[i] then
    a = math.min(a, clamp((math.abs(t - self.swaps[i]) - glaze.SWAP_HOLD) / glaze.FADE_TIME, 0, 1))
  end
  return a
end

function runProto:drawClose(t)
  local strength = self.strength
  local S = self.sheet
  if S == nil then
    return
  end
  local st = self:stateAt(t)
  local n = #self.ghosts
  -- Each window on the layer of its place in the stack: the front over all.
  local order = {}
  for i = 0, n do order[#order + 1] = i end
  table.sort(order, function(a, b)
    if math.abs(st.slot[a] - st.slot[b]) > 1e-12 then return st.slot[a] < st.slot[b] end
    return a < b
  end)
  local layerOf = {}
  for rank, i in ipairs(order) do layerOf[i] = DEPTH_LAYERS[rank] end
  local function put(list, layer, sub, a, z, dim)
    for _, q in ipairs(list) do
      local tex = q.texture
      tex:SetDrawLayer(layer, sub)
      if a <= 0 or q.empty then
        tex:Hide()
      else
        local p = {}
        for k = 1, 4 do
          local x, y, l = self:project(q[k].x, q[k].y, st.a, z)
          p[k] = { x = x, y = y, u = q[k].u, v = q[k].v, l = l }
        end
        local a1, b1, c1, d1 = self:quad(tex, p[1], p[2], p[3], p[4])
        lit(tex, q.color, a1, b1, c1, d1, a * strength, dim)
      end
    end
  end
  -- The bag's window: its lattice's vertices seen once and shared by its cells.
  local ma = self:moverAlpha(t)
  local mdim = glaze.DIM ^ st.slot[0]
  local seen = {}
  for j = 0, S.rows do
    seen[j] = {}
    for i = 0, S.cols do
      local v = S.verts[j][i]
      local x, y, l = self:project(v.x, v.y, st.a, st.z[0])
      seen[j][i] = { x = x, y = y, u = v.u, v = v.v, l = l }
    end
  end
  for _, c in ipairs(S.cells) do
    local tex = c.texture
    tex:SetDrawLayer(layerOf[0], CELL_SUB)
    if ma <= 0 then
      tex:Hide()
    else
      local a1, b1, c1, d1 = self:quad(tex, seen[c.j - 1][c.i - 1], seen[c.j][c.i - 1], seen[c.j - 1][c.i],
        seen[c.j][c.i])
      lit(tex, c.color, a1, b1, c1, d1, ma * strength, mdim)
    end
  end
  put(self.frame.pieces, layerOf[0], FRAME_SUB, ma, st.z[0], mdim)
  for i, g in ipairs(self.ghosts) do
    put(g.pieces, layerOf[i], CELL_SUB, self:ghostAlpha(i, t), st.z[i], glaze.DIM ^ st.slot[i])
  end
end

-- bound returns when the run's last part will have gone at the latest, from its numbers alone (nothing taken).
function runProto:bound()
  local O, FT = self.timing, glaze.FADE_TIME
  local last = self.part
  if self.phase == "Open" then
    if O.Taskbar ~= nil and O.Away ~= nil then last = math.max(last, O.Away[2]) end
    if O.Glint ~= nil then
      last = math.max(last, O.Glint.Time[2] + FT)
      -- (the last sparkle born as the band passes the furthest of the frame's corners)
      if O.Sparkles ~= nil then last = math.max(last, self:glintPath().last + lifeMost(O.Sparkles.Life)) end
    end
    return last
  end
  if O.Sheet ~= nil and O.Fade ~= nil then
    last = math.max(last, O.Fade.Time[2])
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
  glaze.living[self] = true
  local driver = glaze:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      glaze:Step(elapsed)
    end)
  end
end

function glaze:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

glaze.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = glaze.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function glaze:Step(elapsed)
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
  glaze.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(glaze.pool, t)
  end
  self.taken, self.sparkles, self.ghosts = {}, {}, {}
  self.window, self.frame, self.taskbar, self.button, self.glint = nil, nil, nil, nil, nil
  if self.sheet then
    self.sheet.cells = {}
  end
  self.own, self.lum = {}, {}
end

glaze:Init()
