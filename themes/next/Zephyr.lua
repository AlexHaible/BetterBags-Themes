local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no zephyr then, and HeraldHooks, finding no engine, leaves every panel
-- alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Zephyr opens a Next panel as a Skyborne descent: two banks of cloud cover the body's place, meeting at its middle,
-- and part like curtains (mirror images at one speed, each gathering toward its side as it slides out, faded evenly by
-- time so it is gone as its path reaches the room's edge); behind them the window (the body's own lattice, tiled at
-- Tile as the panel's fill, its cells sharing their corners, in its frame) descends straight down from above, eased in
-- and out, landing exactly and never past its place, fading in by time; then four sigils fly in a mirrored formation
-- (two from each side, in step, the top pair first) along true arcs from beside the body's middle to the frame's
-- banded corners, and lock onto the rest frame's corner medallions exactly, each with a ring flash and a glint; a
-- violet ley line traces the frame from its top middle down both sides to its bottom middle and fades; the crest
-- settles from a little above into its rest place, its glow behind it, its crystal flashing once it has landed; the
-- panel shows under it over Reveal while the window, its frame, the sigils, the ley line and the crest fade over Away.
-- It closes the panel as an ascension: the engine's own sheet (the body's art in its frame, the crest where it rests)
-- fades in over the panel, the panel vanishes under it, and only then do the window's two halves fold toward its
-- vertical middle in true perspective (each half turned about the middle line, its outer side receding, every point
-- seen through one camera on the body's middle, so its vertical lines stay vertical and neighbouring cells share their
-- corners) while two ceremonial wings unfold over them from the outer edges (each lying on its half, its art spreading
-- from the edge to the middle), meeting exactly at the middle as the fold ends; the folded column then rises straight
-- up, setting off gently, and fades evenly by time, its path ending at the room's edge; a column of light stands where
-- the window was; wind streaks and motes rise in mirrored pairs beside it; a few feathers shed from the wings in
-- mirrored pairs drift down, swaying, and fade (Panel.Zephyr; the High Order Skyborne theme, and any Skyborne theme
-- after it with its own numbers).
-- The sibling of Gilt.lua (the Art Deco theme's engine), whose structure it keeps: the same contract, driven by
-- HeraldHooks, the same means (pooled 1 x 1 quads on its own layer, DIALOG level 71, over every panel, their corners
-- moved with SetVertexOffset; the calls Gilt makes: style:TexturePath and style:RGBA (BetterBags next/style.lua: RGBA
-- at line 172, TexturePath at 202), style:CreateColor (line 188) for gradients (TextureBase:SetGradient), SetTexture
-- with both wrap modes (CLAMP and REPEAT, the client's WRAPMODE values, Blizzard_SharedXML/UI.xsd), SetBlendMode,
-- SetVertexColor, SetVertexOffset, SetTexCoord's eight numbers, SetDrawLayer, SetSnapToPixelGrid and
-- SetTexelSnappingBias; the body's rect only through panel:BodyRect(), its side through panel.side, its size through
-- panel:IsSmall() (BetterBags next/panel.lua: a panel is small when its size is "small")). take hands a pooled texture
-- out with SetVertexColor, which clears any gradient (warcraft.wiki.gg Region:SetVertexColor). quad is Gilt's (Glaze's,
-- Hunt's and Tangle's): it says which corner landed in which vertex slot, and every gradient is set by those slots, so
-- it lights the right way on the screen on both sides (Mag'har review 1 and 2). The fold's camera is Glaze's flip's,
-- its principal point on the body's middle so the fold is symmetric.
--
-- Geometry is worked out for a panel on the right of the screen and mirrored about the body's middle on a panel on the
-- left. What tiles the body (the descent's cells, the sheet's) carries the body's art at Tile units a repeat from
-- where the panel's own fill starts (its top left on the screen, FillRect: past a docked body's edge), as the fill
-- does; the frame's art flips as the rest ornaments do unless
-- Chrome.Mirror is false, the crest's unless Crest.Mirror is false, and the sigils' with the frame. The light never
-- mirrors: the clouds, the folding halves' shading, the wings, the beam, the streaks, the motes and the feathers are
-- worked out on the screen, their art lit from the top left on both sides (cloud.png is drawn for the bank on the
-- screen's left and turned over for the other, as wing.png and feather.png are).
--
-- (Named Chrome, not Frame: BetterBags' theme check, sonata/next.lua, reads every key named Frame as its own frame
-- spec.) The frame (Chrome, in each phase): window.png drawn as its nine slices (Slice: the Left, Right, Top and Bottom
-- margins of the art in pixels of a Canvas-pixel square), each band a quad of its own (the close's top and bottom bands
-- cut at the sheet's columns, so each piece lies on one half), its texture coordinates by the slice it lies in. Where
-- the bands lie at rest is data, so they match the rest chrome: Full and Small (by panel:IsSmall()), each giving its
-- sides (Inner, Outer, Top, Bottom; a side left out has no band) as { Out, Width }: its outer edge Out units past the
-- body's edge, Width units thick. A band the room cuts is cut there with its art. The crest's rest place is data too,
-- shared with the rest crest: Size units square, its middle X units from the body's inner side and its base line Y units
-- above the body's top (Small and Full; less than nothing: inside the body).
--
-- Every fade is by time (at least FADE_TIME, over several frames at 30 a second), never from nothing to full in a frame;
-- where two fades meet the gentler is taken (their least), never their product. Every eased motion is at least
-- PANEL_FADE long. Everything travelling (a cloud bank's edges, the window as it descends, a sigil on its arc, the
-- crest as it settles, the fold's corners and the wings' tips, the column as it rises, the beam's top, a streak, a mote,
-- a feather falling, drifting and swaying) is bounded in its whole speed, across and down together, by TRAVEL_SPEED
-- (scaled): what cannot travel its whole way in its time starts nearer (the window, the sigils, the crest, the wings
-- part open, the beam part tall) or travels less far (the clouds, the fold's angle, the column, a streak, a mote, a
-- feather), never later. Every part moves in the room, the body grown by Margin clipped to the screen (UIParent's rect,
-- mirrored on the left): a path ends at the room's edge and what travels it is gone by then; nothing is cut at the body
-- grown by Margin, only where the screen cuts the room (a full bag's body is the screen's height: its window descends a
-- Short way from above the screen, its column rises a Short way off it). A body of nothing draws nothing out of it and
-- divides by nothing (the Undead review).
--
-- Opening (the Descent):
--   The clouds (Clouds): Rows rows (up to MAX_CLOUD_ROWS) of two banks (Texture, cloud.png, BLEND unless BlendMode
--     says), each bank from CLOUD_PAD of the body's half width past its side to CLOUD_OVER of it past its middle, the
--     rows overlapping by CLOUD_STEP, every other row in by CLOUD_SHIFT; over Time (smoothstep) each bank's outer edge
--     slides out to the body grown by Margin and its inner edge after it, the bank gathering to Thin of its width; lit
--     from Time's start over FADE_TIME (the deliberate exception to "nothing lit over the world before its part is
--     there", as Expose's veil and Gilt's rays are: the open's herald), faded evenly by time from CLOUD_HOLD of Time to
--     nothing at its end. Drawn over everything but the glints.
--   The descent (Descent): the body's art (Texture, Tile) as a lattice of Columns columns (up to MAX_COLS) and rows
--     about as tall as a column is wide (at most MAX_CELLS), in its frame (Chrome), Drop units above its place at Time's
--     start (smoothstep) and exactly in its place at its end, fading in over the larger of FADE_TIME and DESCENT_FADE of
--     Time; no further than the room's top lets its frame's top go, unless the screen cuts the room there (a full bag),
--     when it comes a Short way, the screen cutting what is above it.
--   The sigils (Sigils): a sigil (Texture, sigil.png, Size units across, its medallion in the middle of the canvas) for
--     each banded corner of the frame (a corner whose side and top or bottom both have a band: a full bag's outer side
--     has none), landing exactly on the rest frame's corner medallion (Center: its middle X and Y pixels in from the
--     corner of window.png's corner slice, mapped as the slice maps to its bands); each flies from beside the body's
--     middle (Reach out from its corner, SIGIL_GAP of its size above or below the middle) along a true arc of Sweep
--     degrees bulging outward, smoothstep, the top pair over Time less Stagger and the bottom pair Stagger later, each
--     fading in over FADE_TIME; the pairs are mirror images in step. At its landing a ring (Ring, ADD, in Light) grows
--     from RING_FROM to RING_TO of its size and fades, and a glint (Glint, ADD, in Light) GLINT_SIZE of its size grows
--     and fades turning, each living Life. FlipX and FlipY turn the art over at the right and bottom corners, as the
--     frame's corner slices may draw their medallions.
--   The ley line (Ley): a line of light (Texture, ADD unless BlendMode says, its art's middle band LEY_V along it)
--     Width units across along the middle of the frame's bands, traced from the top middle down both sides to the
--     bottom middle (each point fading in over FADE_TIME as its share of the path comes), the whole fading over the last
--     FADE_TIME of Time.
--   The crest (Crest): Texture Size square at its rest place, settling over Time (smoothstep) from Rise above it (less
--     where the room's top or TRAVEL_SPEED would not allow it), fading in over FADE_TIME; its glow (Halo, ADD, in Light)
--     Glow.Size of its size, its middle Glow.Rise of it above the base, at Glow.Alpha, fading in over 2 FADE_TIME; its
--     crystal's flash (Spark, ADD, in Light) at Crystal (shares of its size across and up) from Time's end, living
--     SPARK_LIFE.
--   The panel shows under it over Reveal; the window, its frame, the sigils, the ley line and the crest fade over Away.
--
-- Closing (the Ascension; the panel fades over Vanish and hides at Hide):
--   The sheet (Sheet): the body's art (Texture, Tile) as a lattice of twice Fold.Columns columns (up to MAX_FOLD a half)
--     and rows about as tall as a column is wide (at most MAX_SHEET cells), with its frame (Chrome) and its crest (Crest:
--     as the open's, where it rests, with its glow), shown over In (linear, at least FADE_TIME): the close's first frame
--     is the panel at rest. The crest fades over its Time (from Vanish's end); its glow comes with the sheet where the
--     crest lies on the body (a full bag's), else takes the panel's place as it vanishes (added to the panel's own, the
--     two stay as the rest showed them).
--   The fold (Fold): over Time (smoothstep, from Vanish's end), each half of the sheet (and of its frame and crest)
--     turns about the body's vertical middle line to Angle degrees, its outer side receding: a point dx from the middle
--     line lies at dx cos a across and |dx| sin a deep, seen from FOCAL times the body's larger side away through the
--     body's middle (it scales toward it by F / (F + depth)); its light (by its vertex slots) is the half's turn from a
--     light at the top left of the screen (the half on the screen's left darkens, down to FOLD_FLOOR; never above its
--     rest), less FAR_DARK of its depth. The angle is less where TRAVEL_SPEED would not allow it.
--   The wings (Wings): on each half's plane, from its outer edge (the nearer of the two sides' edges, so they are mirror
--     images) toward the middle, Height of the frame's height tall, an art (Texture, wing.png, its root at its left
--     middle, turned over for the right wing) spread from the edge (WING_STRIPS strips) over the fold's Time
--     (smoothstep), meeting exactly at the middle at its end; fading in over FADE_TIME; drawn over the sheet, shaded as
--     the half under it. They start part spread where TRAVEL_SPEED would not let their tips come the whole way.
--   The ascent (Ascend): from the fold's end, over Time, the folded column (sheet, frame, crest, wings) rises Rise
--     (u squared: setting off) and fades evenly by time to nothing at its end, no further than its top can go in the
--     room, unless the screen cuts the room there (a full bag), when it rises Short, and no faster than its share of
--     TRAVEL_SPEED; nothing on it outlives it.
--   The beam (Beam): a column of light (Texture, ADD) Width across down the room's middle, its top rising from
--     BEAM_FROM of the room's height to all of it over BEAM_RISE of Time (less far where TRAVEL_SPEED would not allow
--     it), coming up over the larger of FADE_TIME and BEAM_IN of Time and going over the larger of FADE_TIME and
--     BEAM_OUT of it.
--   The streaks (Streaks) and motes (Motes): Count pairs (up to MAX_PAIRS) of streaks (Texture, ADD, Width across,
--     Length long) beside the beam, Spread out from its sides at random, and of motes (Size across) within Spread of the
--     middle, born one pair after another over Time, each living Life, rising at Rise (less where the room's top would
--     come first, no faster than STREAM_SHARE of TRAVEL_SPEED), fading in and out by time; each pair mirror images.
--   The feathers (Feathers): Count pairs (up to MAX_FEATHERS) of feathers (Texture, feather.png, quill down, Size tall,
--     half as wide), born one pair after another over Time at the wings' outer edges where the column is at their
--     birth, drifting out at Drift, falling at Fall and swaying Sway degrees either way, no further than the room lets
--     them by their death and no faster than TRAVEL_SPEED, fading in and out by time; each pair mirror images.
--
-- A run keeps the theme's spec, its art and its colors as it began; the close draws at the panel's strength as it began.
-- ClearTime(phase, panel) is an upper bound on when the phase's last part has gone for that panel's body (closed form:
-- the latest births and longest lives); a run lingers until its own clear time (run.clear).
local zephyr = {}
ns.Zephyr = zephyr
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, zephyr)

zephyr.Style = style
zephyr.Random = math.random
zephyr.BUDGET = 0.95
-- A window a part lights or moves over is at least this long (shorter, it went from nothing to full in one frame).
zephyr.MIN_SPAN = 0.03
-- Every fade by time takes at least this long: linear, under 0.3 of a part's strength a frame at 30 frames a second.
zephyr.FADE_TIME = 0.12
-- The panel's own alpha (Draw's return) comes and goes by smoothstep over Reveal and Vanish, at least this long:
-- smoothstep's steepest is 1.5 a span, 0.333 of it a frame at 30 a second. Every eased motion is held to it too.
zephyr.PANEL_FADE = 0.15
-- Anything travelling, across and down together, at most this many units a second (scaled).
zephyr.TRAVEL_SPEED = 5000
-- The least Bag Scale BetterBags allows (its slider, config/catalog.lua: min = 50): ClearTime with no body assumes it.
zephyr.LEAST_SCALE = 0.5
-- The share of TRAVEL_SPEED a planned motion aims for (the rest is room for its sampling).
zephyr.SHARE = 0.9

-- The open's parts.
zephyr.MAX_CLOUD_ROWS = 14
zephyr.MAX_COLS = 4
zephyr.MAX_CELLS = 12
zephyr.MAX_LEY = 16
-- The frame's rest pieces its slices do not hold (Chrome.Studs: winglets, side crystals, corner sigils), at most
-- this many a size.
zephyr.MAX_STUDS = 14
zephyr.CLOUD_PAD = 0.12
zephyr.CLOUD_OVER = 0.18
zephyr.CLOUD_STEP = 0.42
zephyr.CLOUD_SHIFT = 0.1
-- The rows' looks in turn: a size (of the bank's) and how far in (of the body's half width).
zephyr.CLOUD_LOOKS = { { 1, 0 }, { 0.86, 0.12 }, { 0.94, 0.05 } }
-- cloud.png's height over its width.
zephyr.CLOUD_ASPECT = 0.5
zephyr.CLOUD_VPAD = 0.15
zephyr.CLOUD_HOLD = 0.3
zephyr.DESCENT_FADE = 0.35
zephyr.SIGIL_GAP = 0.6
zephyr.RING_FROM = 0.8
zephyr.RING_TO = 2.2
zephyr.GLINT_SIZE = 1.6
zephyr.GLINT_GROW = 0.25
zephyr.GLINT_SPIN = 1.2
zephyr.LEY_V = { 0.4, 0.6 }
zephyr.SPARK_LIFE = 0.36
zephyr.SPARK_SIZE = 0.3

-- The close's parts.
zephyr.MAX_FOLD = 4
zephyr.MAX_SHEET = 56
zephyr.WING_STRIPS = 4
-- wing.png's height over its width.
zephyr.WING_ASPECT = 2
zephyr.MAX_PAIRS = 6
zephyr.MAX_FEATHERS = 4
zephyr.FOCAL = 2.5
zephyr.FOLD_FLOOR = 0.3
zephyr.FAR_DARK = 0.25
-- The light's slant across the screen against its fall onto it (from the top left: the half turned toward the left
-- catches it, the other turns from it).
zephyr.LIGHT_SLANT = 0.625
zephyr.BEAM_FROM = 0.35
zephyr.BEAM_RISE = 0.3
zephyr.BEAM_IN = 0.15
zephyr.BEAM_OUT = 0.3
zephyr.STREAM_SHARE = 0.9
zephyr.STREAM_LOW = 0.35
zephyr.DEFAULT_TILE = 256
zephyr.DEFAULT_CANVAS = 256

-- What a run takes, worst case, for any data Check takes. The open: two banks a row of clouds, the window's cells, the
-- frame's eight pieces and its studs, a sigil, its ring and its glint at each corner, the ley line's pieces, the crest,
-- its glow and its spark. The close: the sheet's cells, the frame's pieces (its four corners, its sides, its top and
-- bottom cut at each column) and its studs (each cut at the middle), the crest, its glow and its shine each cut there, the wings' strips, the beam, the streaks, the feathers
-- and the motes.
zephyr.OPEN_MOST = 2 * zephyr.MAX_CLOUD_ROWS + zephyr.MAX_CELLS + 8 + zephyr.MAX_STUDS + 3 * 4 + zephyr.MAX_LEY + 3
zephyr.CLOSE_MOST = zephyr.MAX_SHEET + (4 + 2 + 2 * 2 * zephyr.MAX_FOLD) + 2 * zephyr.MAX_STUDS + 6
  + 2 * zephyr.WING_STRIPS + 1 + 2 * zephyr.MAX_PAIRS + 2 * zephyr.MAX_FEATHERS + 2 * zephyr.MAX_PAIRS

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
zephyr.KEYS = { Open = true, Close = true }
zephyr.OPEN_KEYS = keys({ "Reveal", "Away", "Margin", "Clouds", "Descent", "Chrome", "Sigils", "Ley", "Crest" })
zephyr.CLOSE_KEYS = keys({ "Hide", "Vanish", "Margin", "Sheet", "Chrome", "Crest", "Fold", "Wings", "Ascend", "Beam",
  "Streaks", "Feathers", "Motes" })
local FRAME_KEYS = with({ "Slice", "Canvas", "Mirror", "Full", "Small", "Studs" })
zephyr.PART_KEYS = {
  ["Open.Clouds"] = with({ "Rows", "Thin", "Time" }),
  ["Open.Descent"] = with({ "Tile", "Columns", "Drop", "Short", "Time" }),
  ["Open.Chrome"] = FRAME_KEYS,
  ["Open.Sigils"] = with({ "Size", "Center", "Reach", "Sweep", "Stagger", "Ring", "Glint", "Light", "Life", "FlipX",
    "FlipY", "Mirror", "Time" }),
  ["Open.Ley"] = with({ "Width", "Time" }),
  ["Open.Crest"] = with({ "Size", "Small", "Full", "Rise", "Halo", "Glow", "Spark", "Crystal", "Light", "Mirror",
    "Time" }),
  ["Close.Sheet"] = with({ "Tile", "In" }),
  ["Close.Chrome"] = FRAME_KEYS,
  ["Close.Crest"] = with({ "Size", "Small", "Full", "Halo", "Glow", "Spark", "Shine", "Light", "Mirror", "Time" }),
  ["Close.Fold"] = keys({ "Columns", "Angle", "Time" }),
  ["Close.Wings"] = with({ "Height" }),
  ["Close.Ascend"] = keys({ "Rise", "Short", "Time" }),
  ["Close.Beam"] = with({ "Width", "Time" }),
  ["Close.Streaks"] = with({ "Count", "Width", "Length", "Rise", "Spread", "Life", "Time" }),
  ["Close.Feathers"] = with({ "Count", "Size", "Fall", "Drift", "Sway", "Life", "Time" }),
  ["Close.Motes"] = with({ "Count", "Size", "Rise", "Spread", "Life", "Time" }),
}
local SIDES = keys({ "Inner", "Outer", "Top", "Bottom" })
local BAND = keys({ "Out", "Width" })
local PLACE = keys({ "X", "Y" })

local N, WINDOW = "number", "window"
local FRAME_KINDS = { Texture = "texture", Alpha = N, Slice = "slice", Canvas = "positive?", Mirror = "boolean?" }
local FRAME_PARTS = { Full = "Chrome.Size", Small = "Chrome.Size", Studs = "Chrome.Studs" }
local CREST_PARTS = { Small = "Place", Full = "Place", Glow = "Glow", Shine = "Glow", Crystal = "Point" }
local CREST_KINDS = { Texture = "texture", Alpha = N, Size = "positive", Rise = "nonnegative?", Halo = "texture",
  Spark = "texture", Mirror = "boolean?", Time = WINDOW }
local LIFE_KINDS = { Texture = "texture", Alpha = N, Life = "life", Time = WINDOW }
local function kinds(base, more)
  local out = {}
  for k, v in pairs(base) do out[k] = v end
  for k, v in pairs(more) do out[k] = v end
  return out
end
local SCHEMA = {
  [""] = { keys = zephyr.KEYS, parts = { Open = "Open", Close = "Close" } },
  Open = { keys = zephyr.OPEN_KEYS, parts = { Clouds = "Open.Clouds", Descent = "Open.Descent",
    Chrome = "Open.Chrome", Sigils = "Open.Sigils", Ley = "Open.Ley", Crest = "Open.Crest" },
    kinds = { Reveal = WINDOW, Away = WINDOW, Margin = "nonnegative?" } },
  ["Open.Clouds"] = { kinds = { Texture = "texture", Alpha = N, Rows = "rows", Thin = "share?", Time = WINDOW } },
  ["Open.Descent"] = { kinds = { Texture = "texture", Alpha = N, Tile = "positive?", Columns = "columns",
    Drop = "nonnegative", Short = "nonnegative?", Time = WINDOW } },
  ["Open.Chrome"] = { parts = FRAME_PARTS, kinds = FRAME_KINDS },
  ["Open.Sigils"] = { parts = { Center = "Point" }, kinds = { Texture = "texture", Alpha = N, Size = "positive",
    Reach = "nonnegative?", Sweep = "sweep?", Stagger = "nonnegative?", Ring = "texture", Glint = "texture",
    Life = "life", FlipX = "boolean?", FlipY = "boolean?", Mirror = "boolean?", Time = WINDOW } },
  ["Open.Ley"] = { kinds = { Texture = "texture", Alpha = N, Width = "positive", Time = WINDOW } },
  ["Open.Crest"] = { parts = CREST_PARTS, kinds = CREST_KINDS },
  Close = { keys = zephyr.CLOSE_KEYS, parts = { Sheet = "Close.Sheet", Chrome = "Close.Chrome", Crest = "Close.Crest",
    Fold = "Close.Fold", Wings = "Close.Wings", Ascend = "Close.Ascend", Beam = "Close.Beam",
    Streaks = "Close.Streaks", Feathers = "Close.Feathers", Motes = "Close.Motes" },
    kinds = { Hide = N, Vanish = WINDOW, Margin = "nonnegative?" } },
  ["Close.Sheet"] = { kinds = { Texture = "texture", Alpha = N, Tile = "positive?", In = WINDOW } },
  ["Close.Chrome"] = { parts = FRAME_PARTS, kinds = FRAME_KINDS },
  ["Close.Crest"] = { parts = CREST_PARTS, kinds = CREST_KINDS },
  ["Close.Fold"] = { kinds = { Columns = "fold", Angle = "angle", Time = WINDOW } },
  ["Close.Wings"] = { kinds = { Texture = "texture", Alpha = N, Height = "height?" } },
  ["Close.Ascend"] = { kinds = { Rise = "nonnegative", Short = "nonnegative?", Time = WINDOW } },
  ["Close.Beam"] = { kinds = { Texture = "texture", Alpha = N, Width = "positive", Time = WINDOW } },
  ["Close.Streaks"] = { kinds = kinds(LIFE_KINDS, { Count = "pairs", Width = "positive", Length = "positive",
    Rise = "nonnegative", Spread = "nonnegative?" }) },
  ["Close.Feathers"] = { kinds = kinds(LIFE_KINDS, { Count = "feathers", Size = "positive", Fall = "nonnegative?",
    Drift = "nonnegative?", Sway = "sway?" }) },
  ["Close.Motes"] = { kinds = kinds(LIFE_KINDS, { Count = "pairs", Size = "positive", Rise = "nonnegative",
    Spread = "nonnegative?" }) },
  ["Chrome.Size"] = { keys = SIDES, parts = { Inner = "Chrome.Band", Outer = "Chrome.Band", Top = "Chrome.Band",
    Bottom = "Chrome.Band" } },
  ["Chrome.Band"] = { keys = BAND, kinds = { Out = N, Width = "nonnegative" },
    required = { { "Out", N }, { "Width", "nonnegative" } } },
  Place = { keys = PLACE, kinds = { X = "number?", Y = N }, required = { { "Y", N } } },
  Point = { keys = PLACE, kinds = { X = N, Y = N }, required = { { "X", N }, { "Y", N } } },
  Glow = { keys = keys({ "Size", "Rise", "Alpha", "Color" }), kinds = { Size = "positive", Rise = N, Alpha = N },
    required = { { "Size", "positive" }, { "Rise", N }, { "Alpha", N } } },
  ["Chrome.Studs"] = { keys = keys({ "Full", "Small" }), parts = { Full = "Studs.List", Small = "Studs.List" } },
  ["Studs.List"] = { list = "Studs.Stud" },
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
add(NEEDS, "Open.Clouds", { { "Texture", "texture" }, { "Rows", "rows" }, { "Time", WINDOW } })
add(NEEDS, "Open.Descent", { { "Texture", "texture" }, { "Columns", "columns" }, { "Drop", "nonnegative" },
  { "Time", WINDOW } })
add(NEEDS, "Open.Chrome", { { "Texture", "texture" }, { "Slice", "slice" } })
add(NEEDS, "Open.Sigils", { { "Texture", "texture" }, { "Size", "positive" }, { "Center", "table" },
  { "Ring", "texture" }, { "Glint", "texture" }, { "Life", "life" }, { "Time", WINDOW } })
add(NEEDS, "Open.Ley", { { "Texture", "texture" }, { "Width", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Open.Crest", { { "Texture", "texture" }, { "Size", "positive" }, { "Small", "table" }, { "Full", "table" },
  { "Spark", "texture" }, { "Time", WINDOW } })
add(NEEDS, "Close.Sheet", { { "Texture", "texture" }, { "In", WINDOW } })
add(NEEDS, "Close.Chrome", { { "Texture", "texture" }, { "Slice", "slice" } })
add(NEEDS, "Close.Crest", { { "Texture", "texture" }, { "Size", "positive" }, { "Small", "table" },
  { "Full", "table" }, { "Time", WINDOW } })
add(NEEDS, "Close.Fold", { { "Columns", "fold" }, { "Angle", "angle" }, { "Time", WINDOW } })
add(NEEDS, "Close.Wings", { { "Texture", "texture" } })
add(NEEDS, "Close.Ascend", { { "Rise", "nonnegative" }, { "Time", WINDOW } })
add(NEEDS, "Close.Beam", { { "Texture", "texture" }, { "Width", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Close.Streaks", { { "Texture", "texture" }, { "Count", "pairs" }, { "Width", "positive" },
  { "Length", "positive" }, { "Rise", "nonnegative" }, { "Life", "life" }, { "Time", WINDOW } })
add(NEEDS, "Close.Feathers", { { "Texture", "texture" }, { "Count", "feathers" }, { "Size", "positive" },
  { "Life", "life" }, { "Time", WINDOW } })
add(NEEDS, "Close.Motes", { { "Texture", "texture" }, { "Count", "pairs" }, { "Size", "positive" },
  { "Rise", "nonnegative" }, { "Life", "life" }, { "Time", WINDOW } })

local MESSAGES = {
  [N] = "a number",
  ["number?"] = "a number",
  corner = "TOPINNER, TOPOUTER, BOTTOMINNER or BOTTOMOUTER",
  [WINDOW] = "two numbers from 0, the first earlier",
  sweep = "degrees from 0 to 180",
  ["sweep?"] = "degrees from 0 to 180",
  angle = "degrees from 0 to below 90",
  ["sway?"] = "degrees from 0 to 90",
  rows = "a whole number from 1 to " .. zephyr.MAX_CLOUD_ROWS,
  columns = "a whole number from 1 to " .. zephyr.MAX_COLS,
  fold = "a whole number from 1 to " .. zephyr.MAX_FOLD,
  pairs = "a whole number from 0 to " .. zephyr.MAX_PAIRS,
  feathers = "a whole number from 0 to " .. zephyr.MAX_FEATHERS,
  ["share?"] = "from 0 to 1",
  ["height?"] = "more than nothing, at most 1",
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
  if kind:sub(-1) == "?" and v == nil then
    return true
  end
  local k = kind:gsub("%?$", "")
  if k == N then
    return num(v)
  elseif k == "corner" then
    return v == "TOPINNER" or v == "TOPOUTER" or v == "BOTTOMINNER" or v == "BOTTOMOUTER"
  elseif k == WINDOW then
    return two and v[1] >= 0 and v[1] < v[2]
  elseif k == "sweep" then
    return num(v) and v >= 0 and v <= 180
  elseif k == "angle" then
    return num(v) and v >= 0 and v < 90
  elseif k == "sway" then
    return num(v) and v >= 0 and v <= 90
  elseif k == "rows" then
    return count(v) and v >= 1 and v <= zephyr.MAX_CLOUD_ROWS
  elseif k == "columns" then
    return count(v) and v >= 1 and v <= zephyr.MAX_COLS
  elseif k == "fold" then
    return count(v) and v >= 1 and v <= zephyr.MAX_FOLD
  elseif k == "pairs" then
    return count(v) and v <= zephyr.MAX_PAIRS
  elseif k == "feathers" then
    return count(v) and v <= zephyr.MAX_FEATHERS
  elseif k == "share" then
    return num(v) and v >= 0 and v <= 1
  elseif k == "height" then
    return num(v) and v > 0 and v <= 1
  elseif k == "life" then
    return (num(v) and v > 0) or (two and v[1] > 0 and v[1] <= v[2])
  elseif k == "positive" then
    return num(v) and v > 0
  elseif k == "nonnegative" then
    return num(v) and v >= 0
  elseif k == "boolean" then
    return type(v) == "boolean"
  elseif k == "texture" then
    return isTexture(v)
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

-- The keys naming art and colours in each part (BetterBags' own Check walks Texture, Color and Colors; this one names
-- every one its theme lacks).
local ART_KEYS = { "Texture", "Ring", "Glint", "Halo", "Spark" }
local COLOR_KEYS = { "Color", "Light" }

-- Check returns what a Panel.Zephyr gets wrong, each as "Panel.Zephyr.<path>: problem" (unknown keys, non-tables,
-- kinds, what a run needs, parts without what they belong to, art and colours its theme lacks; the open's Reveal by
-- BUDGET and at least PANEL_FADE, Away from Reveal's end and at least FADE_TIME; the clouds, the descent and the crest
-- at least PANEL_FADE, each pair of sigils PANEL_FADE (Time less Stagger), the ley line 2 FADE_TIME; the clouds, the
-- descent, the sigils and the crest landed by Reveal's start, the ley line gone by Away's end; the sigils, the ley line
-- and the crest from the descent's end, so nothing rides it; the close's Vanish by Hide and at least PANEL_FADE, the
-- sheet up by Vanish's start over at least FADE_TIME; the fold, the crest's fade, the ascent, the beam, the streaks and
-- the motes from Vanish's end, the ascent from the fold's end, the feathers from the fold's start; the fold at least
-- PANEL_FADE, the crest's fade FADE_TIME, the rest 2 FADE_TIME; lives of 2 FADE_TIME, within their Time; a slice inside
-- its canvas); empty for one with nothing wrong. Bad data is refused here rather than drawn some way: the hooks turn
-- themselves off for the session on any failure in a run. Names are read against theme's Palette and Textures (the
-- theme in use, NextStyle's, when none is given); a file by path or ID, or a colour given outright, is what it is.
---@param spec table
---@param theme? table
---@return string[]
function zephyr:Check(spec, theme)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Zephyr." .. path .. ": " .. text)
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
  local walk
  walk = function(node, path, id)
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
      if n > zephyr.MAX_STUDS then
        problem(path, "at most " .. zephyr.MAX_STUDS)
      elseif most ~= n then
        -- (drawn by ipairs: a hole would drop every stud after it)
        problem(path, "a list with no holes")
      end
      return
    end
    local allowed = P.keys or zephyr.PART_KEYS[id]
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
    return { "Panel.Zephyr: a table" }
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
  -- A life at least least long, and (within) no longer than its part's Time (it is born and dies within it).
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

  -- The window and the sheet are the body's art, opaque, as the fill they hand over to: drawn see-through, the world
  -- would show through them and the panel would brighten under them at the hand-offs (MacOS - Dark review 2).
  for _, path in ipairs({ { "Open", "Descent" }, { "Close", "Sheet" } }) do
    local P = part(part(spec, path[1]), path[2])
    if P and P.Alpha ~= nil and P.Alpha ~= 1 and not named[path[1] .. "." .. path[2] .. ".Alpha"] then
      problem(path[1] .. "." .. path[2] .. ".Alpha", "1 (opaque, as the fill)")
    end
  end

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
  local Cl, De, Si, Le, Cr = part(O, "Clouds"), part(O, "Descent"), part(O, "Sigils"), part(O, "Ley"), part(O, "Crest")
  if (Cl or De) and not named["Open.Away"] and not fits(WINDOW, O.Away) then
    problem("Open.Away", MESSAGES[WINDOW])
  end
  needs(O, "Chrome", "Descent", "Open.Chrome", "it frames the window")
  needs(O, "Crest", "Descent", "Open.Crest", "it settles on the window")
  needs(O, "Sigils", "Chrome", "Open.Sigils", "they lock into its corners")
  needs(O, "Ley", "Chrome", "Open.Ley", "it traces it")
  local cl, de, si, le, cr = win(Cl, "Time"), win(De, "Time"), win(Si, "Time"), win(Le, "Time"), win(Cr, "Time")
  long(Cl, "Time", "Open.Clouds.Time", PF)
  long(De, "Time", "Open.Descent.Time", PF)
  long(Cr, "Time", "Open.Crest.Time", PF)
  long(Le, "Time", "Open.Ley.Time", 2 * FT)
  local stagger = Si and ok(Si, "Stagger", "nonnegative") and Si.Stagger or 0
  long(Si, "Time", "Open.Sigils.Time", PF + stagger)
  for _, landed in ipairs({ { cl, "Open.Clouds.Time" }, { de, "Open.Descent.Time" }, { si, "Open.Sigils.Time" },
    { cr, "Open.Crest.Time" } }) do
    order(landed[1] and reveal and landed[1][2] > reveal[1] + EPS, landed[2], "landed by Reveal's start")
  end
  -- (nothing rides the window as it descends: what is on it comes once it has landed)
  for _, after in ipairs({ { si, "Open.Sigils.Time" }, { le, "Open.Ley.Time" }, { cr, "Open.Crest.Time" } }) do
    order(after[1] and de and after[1][1] < de[2] - EPS, after[2], "from the descent's end")
  end
  if le and fits(WINDOW, O.Away) and le[2] > O.Away[2] + EPS then
    problem("Open.Ley.Time", "gone by Away's end")
  end
  lives(Si, "Open.Sigils", 2 * FT, false)
  if reveal and fits(WINDOW, O.Away) and O.Away[1] < reveal[2] - EPS then
    problem("Open.Away", "from no earlier than Reveal's end")
  end
  -- The panel's title, buttons and items come out from under the window over Away (Troll review 2).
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
  local Sh, Cc, Fo, As, Be, St, Fe, Mo = part(C, "Sheet"), part(C, "Crest"), part(C, "Fold"), part(C, "Ascend"),
    part(C, "Beam"), part(C, "Streaks"), part(C, "Feathers"), part(C, "Motes")
  needs(C, "Chrome", "Sheet", "Close.Chrome", "it frames it")
  needs(C, "Crest", "Sheet", "Close.Crest", "it stands on it")
  needs(C, "Fold", "Sheet", "Close.Fold", "it folds it")
  needs(C, "Beam", "Sheet", "Close.Beam", "it stands where the window was")
  needs(C, "Streaks", "Sheet", "Close.Streaks", "they rise with it")
  needs(C, "Motes", "Sheet", "Close.Motes", "they rise with it")
  needs(C, "Wings", "Fold", "Close.Wings", "they fold with it")
  needs(C, "Feathers", "Wings", "Close.Feathers", "they shed from them")
  needs(C, "Sheet", "Ascend", "Close.Sheet", "it goes by it")
  needs(C, "Ascend", "Sheet", "Close.Ascend", "it raises the window")
  if Cc and type(Cc.Halo) ~= "nil" and Cc.Glow == nil then
    problem("Close.Crest.Glow", "a table: it places the glow")
  end
  local vanish = C and win(C, "Vanish")
  local inW, cc, fo, as, be, st, fe, mo = win(Sh, "In"), win(Cc, "Time"), win(Fo, "Time"), win(As, "Time"),
    win(Be, "Time"), win(St, "Time"), win(Fe, "Time"), win(Mo, "Time")
  long(Sh, "In", "Close.Sheet.In", FT)
  order(inW and vanish and inW[2] > vanish[1] + EPS, "Close.Sheet.In", "up by Vanish's start")
  -- Nothing moves or lights over the sheet before the panel under it has gone (Avalanche's rule).
  for _, after in ipairs({ { fo, "Close.Fold.Time" }, { cc, "Close.Crest.Time" }, { as, "Close.Ascend.Time" },
    { be, "Close.Beam.Time" }, { st, "Close.Streaks.Time" }, { mo, "Close.Motes.Time" } }) do
    order(after[1] and vanish and after[1][1] < vanish[2] - EPS, after[2], "from Vanish's end")
  end
  order(as and fo and not named["Close.Ascend.Time"] and as[1] < fo[2] - EPS, "Close.Ascend.Time",
    "from the fold's end")
  order(fe and fo and fe[1] < fo[1] - EPS, "Close.Feathers.Time", "from the fold's start")
  long(Fo, "Time", "Close.Fold.Time", PF)
  long(Cc, "Time", "Close.Crest.Time", FT)
  for _, p in ipairs({ { As, "Ascend" }, { Be, "Beam" }, { St, "Streaks" }, { Fe, "Feathers" }, { Mo, "Motes" } }) do
    long(p[1], "Time", "Close." .. p[2] .. ".Time", 2 * FT)
  end
  lives(St, "Close.Streaks", 2 * FT, true)
  lives(Fe, "Close.Feathers", 2 * FT, true)
  lives(Mo, "Close.Motes", 2 * FT, true)
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4

---@class NextZephyrRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesZephyrRun')
end

function zephyr:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function zephyr:Spec()
  return style.Theme.Panel.Zephyr or nil
end

function zephyr:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function zephyr:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

local newRun

function zephyr:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function zephyr:OpenTime()
  return self:OpenLock()
end

function zephyr:CloseTime()
  return self:Spec().Close.Hide
end

-- ClearTime(phase, panel) is when the phase's last part has gone, for the panel's body: no run lingers past it. With no
-- panel, for a body as tall and as wide as UIParent (the most a panel's body can be), at full scale and at LEAST_SCALE.
function zephyr:ClearTime(phase, panel)
  local S = self:Spec()
  if panel ~= nil then
    return newRun(S, phase, panel):bound()
  end
  local clear = 0
  for _, scale in ipairs({ 1, zephyr.LEAST_SCALE }) do
    local body = { BodyRect = function()
      return 0, UIParent:GetHeight(), UIParent:GetHeight(), UIParent:GetWidth(), scale
    end }
    clear = math.max(clear, newRun(S, phase, body):bound())
  end
  return clear
end

function zephyr:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(71)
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
  return range[1] + (range[2] - range[1]) * zephyr.Random()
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

local function lifeOf(Lf)
  if type(Lf) == "table" then
    return between(Lf)
  end
  return Lf * (0.8 + 0.2 * zephyr.Random())
end

local function hyp(x, y)
  return math.sqrt(x * x + y * y)
end

local function lerp(a, b, u)
  return a + (b - a) * u
end

-- take hands out a pooled texture with nothing left of its last run: no gradient (SetVertexColor replaces one, as the
-- client does: warcraft.wiki.gg Region:SetVertexColor; BetterBags' mock likewise), the whole of its art, its corners
-- where its rect puts them, hidden.
local function take(drawLayer, sublevel)
  local t = table.remove(zephyr.pool)
  if t == nil then
    local layer = zephyr:Layer()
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

-- shade gives a texture quad drew a gradient between its corners' own strengths (each corner's g, times mul), by the
-- vertex slots quad reports (UL, LL, UR, LR): HORIZONTAL when the two left slots match and the two right ones do (its
-- first colour on UL and LL), else VERTICAL (its first colour at the bottom, LL and LR), so the gradient lights the
-- right way on the screen whichever way the corners landed (Mag'har review 1 and 2).
local function shade(t, c, a, b, cc, d, mul)
  local rgb = { c[1], c[2], c[3] }
  if math.abs(a.g - b.g) <= 1e-9 and math.abs(cc.g - d.g) <= 1e-9 then
    t:SetGradient("HORIZONTAL", style:CreateColor(rgb, c[4] * a.g * mul), style:CreateColor(rgb, c[4] * cc.g * mul))
  else
    t:SetGradient("VERTICAL", style:CreateColor(rgb, c[4] * b.g * mul), style:CreateColor(rgb, c[4] * a.g * mul))
  end
end

-- lit gives a texture quad drew its light by the vertex slots (each corner's l scaling its colour), at alpha, as Glaze's
-- flip lights its windows.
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

-- Draw layers. The open: the window's cells, its frame, the ley line, the sigils and their rings, the crest's glow and
-- the crest, the clouds over them; the glints and the crest's spark over all (OVERLAY). The close: the beam behind
-- (BORDER), the sheet, its frame, the crest's glow and the crest, the wings, the feathers; the streaks and motes over
-- all (OVERLAY).
local OPEN_LAYERS = { cell = 0, frame = 1, stud = 2, ley = 2, sigil = 3, ring = 4, halo = 4, crest = 5, cloud = 7, glint = 0,
  spark = 1 }
local CLOSE_LAYERS = { beam = 0, cell = 0, frame = 1, stud = 2, halo = 2, crest = 3, shine = 4, wing = 5, feather = 6, streak = 0,
  mote = 1 }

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
    clouds = {}, cells = {}, sigils = {}, ley = {}, wings = {}, streaks = {}, feathers = {}, motes = {}, taken = {},
    own = {}, lum = {},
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
  -- Whether the screen, not Margin, bounds the room above the body (a full bag's body is the screen's height).
  run.screenTop = run.yt < top + run.margin - EPS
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
  run.most = zephyr.TRAVEL_SPEED * scale
  run.vmax = run.most * zephyr.SHARE
  run.clear = run.part
  return run
end

function zephyr:Begin(panel, phase)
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

-- sq draws a quad whose corners are given on the screen (its art as given on both sides: the light never mirrors).
function runProto:sq(t, a, b, c, d)
  local function back(p)
    return { x = self:screenX(p.x), y = p.y, u = p.u, v = p.v, g = p.g, l = p.l }
  end
  return self:quad(t, back(a), back(b), back(c), back(d))
end

-- rect draws an upright rectangle from l to r and b to tp, its art u0 to u1 across and v0 (top) to v1 down, cut to the
-- box clip (l, r, b, t) with its art cut to match (never stretched); on the screen (screen true) or unmirrored. Hidden
-- (nil returned) when nothing of it is left.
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
    local cv = F.Canvas or zephyr.DEFAULT_CANVAS
    R.slice = F.Slice
    R.sl, R.sr, R.st, R.sb = F.Slice[1] / cv, F.Slice[2] / cv, F.Slice[3] / cv, F.Slice[4] / cv
    R.flip = self.mirrored and F.Mirror == false
  end
  R.cl, R.cr = clamp(R.l, self.xl, self.xr), clamp(R.r, self.xl, self.xr)
  R.cb, R.ct = clamp(R.b, self.yb, self.yt), clamp(R.t, self.yb, self.yt)
  return R
end

-- sliceU and sliceV map a point of a rect with bands to the nine slices' texture coordinates: a band to its slice, the
-- middle to the middle (piecewise linear: exact on every piece, each lying within one slice).
local function sliceU(R, x)
  local bl, br = R.bl, R.br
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

local function sliceV(R, y)
  local bt, bb = R.bt, R.bb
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

-- framePieces cuts a frame's bands into the nine slices but the middle, each cut to the room, dy above its rest (its
-- texture coordinates where it lies at rest); the top and bottom bands' middles cut again at each of cuts (the sheet's
-- column lines), so each piece lies on one half. Each piece its four corners (UL, LL, UR, LR: x, y, u, v). Always as
-- many pieces for a frame and its cuts, in the same order.
local function framePieces(R, box, dy, cuts)
  dy = dy or 0
  local X = { R.l, R.l + R.bl, R.r - R.br, R.r }
  local Y = { R.t, R.t - R.bt, R.b + R.bb, R.b }
  local out = {}
  local function corner(x, y)
    return { x = x, y = y + dy, u = sliceU(R, x), v = sliceV(R, y) }
  end
  local function piece(x0, x1, y0, y1)
    -- (cut to the box where it lies now: dy above its rest)
    local cx0, cx1 = clamp(x0, box[1], box[2]), clamp(x1, box[1], box[2])
    local cy0, cy1 = clamp(y0 + dy, box[3], box[4]) - dy, clamp(y1 + dy, box[3], box[4]) - dy
    table.insert(out, { corner(cx0, cy0), corner(cx0, cy1), corner(cx1, cy0), corner(cx1, cy1),
      empty = cx1 - cx0 <= EPS or cy0 - cy1 <= EPS })
  end
  for row = 1, 3 do
    for col = 1, 3 do
      if not (row == 2 and col == 2) then
        local x0, x1, y0, y1 = X[col], X[col + 1], Y[row], Y[row + 1]
        if col == 2 and cuts then
          local before = #out
          local at = x0
          for _, x in ipairs(cuts) do
            if x > x0 + EPS and x < x1 - EPS then
              piece(at, x, y0, y1)
              at = x
            end
          end
          piece(at, x1, y0, y1)
          -- (as many pieces whatever the bands: the rest are empty)
          for _ = 1, #cuts + 1 - (#out - before) do
            table.insert(out, { corner(x1, y0), corner(x1, y1), corner(x1, y0), corner(x1, y1), empty = true })
          end
        else
          piece(x0, x1, y0, y1)
        end
      end
    end
  end
  return out
end

-- studsOf lays out the frame's rest pieces at this size where the rest ornaments put them (BetterBags
-- next/ornaments.lua: a corner piece Width x Height by its own corner, X toward the body's middle, Y down, a bottom
-- piece's too), unmirrored (each one's art flips on a panel on the left as the ornament's does, unless its Mirror is
-- false), each with a texture taken when sublevel is given.
function runProto:studsOf(F, sublevel)
  local out = {}
  local St = F and F.Studs
  if St == nil then
    return out
  end
  -- (each size falls back on the other only when it has none)
  local list = (self.small and St.Small or St.Full) or St.Full or St.Small or {}
  local s = self.s
  for _, p in ipairs(list) do
    local inner, top = p.Point:find("INNER") ~= nil, p.Point:find("TOP") == 1
    local w, h = p.Width * s, p.Height * s
    local l = inner and self.bodyLeft + p.X * s or self.right - p.X * s - w
    local b = top and self.bodyTop - p.Y * s - h or self.bottom - p.Y * s
    local st = { l = l, r = l + w, b = b, t = b + h, u0 = 0, u1 = 1, spec = p }
    if self.mirrored and p.Mirror == false then st.u0, st.u1 = 1, 0 end
    if sublevel then
      st.texture = self:take(sublevel)
      st.color = self:paint(st.texture, p, "BLEND")
    end
    table.insert(out, st)
  end
  return out
end

-- ===== The crest's place (shared by both phases) =====

-- crestOf lays a crest out where it rests: its size, its middle (its place's X units from the body's inner side, as the
-- rest crest is placed: BetterBags' ornaments place a piece by a corner; the body's middle without X), unmirrored (x)
-- and on the screen (sx), its base line, whether its art flips (a panel on the left, unless Mirror is false, as the
-- ornaments' does).
function runProto:crestOf(Cr)
  local size = Cr.Size * self.s
  local place = (self.small and Cr.Small or Cr.Full) or Cr.Full or Cr.Small
  local x = place.X and self.bodyLeft + place.X * self.s or self.cx
  return { size = size, x = x, sx = self:screenX(x), base = self.bodyTop + place.Y * self.s,
    flip = self.mirrored and Cr.Mirror ~= false }
end

-- crestRect returns where a crest's art goes (l, r; unmirrored when it flips, else on the screen, its art as drawn)
-- and whether it is drawn on the screen.
function runProto:crestRect(K)
  if K.flip or not self.mirrored then
    return K.x - K.size / 2, K.x + K.size / 2, false
  end
  return K.sx - K.size / 2, K.sx + K.size / 2, true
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
  self.reveal = { O.Reveal[1], O.Reveal[2] }
  self.away = O.Away and { O.Away[1], O.Away[2] } or { math.huge, math.huge }
  local De, Ch, Si, Le, Cr, Cl = O.Descent, O.Chrome, O.Sigils, O.Ley, O.Crest, O.Clouds
  if De then
    local cols, rows = 1, 1
    if self.w > 0 and self.h > 0 then
      cols = De.Columns
      rows = clamp(math.floor(self.h / (self.w / cols) + 0.5), 1, math.floor(zephyr.MAX_CELLS / cols))
    end
    self.lattice = self:grid(cols, rows, De.Tile)
    self.cells = self.lattice.cells
    for _, c in ipairs(self.cells) do
      c.texture = self:take(OPEN_LAYERS.cell)
      c.color = self:paint(c.texture, De, "BLEND", nil, nil, "REPEAT", "REPEAT")
    end
    self.frameRect = self:frameOf(Ch)
    self:planDescent(De)
    if Ch then
      self.frame = { pieces = {} }
      -- (a piece the room leaves nothing of at rest, past the screen's edge, is never drawn: it would only show a
      -- sliver as the window comes down past that edge, and pop away as it lands)
      for k, q0 in ipairs(framePieces(self.frameRect, self:roomBox(false), 0)) do
        local q = { texture = self:take(OPEN_LAYERS.frame), off = q0.empty }
        q.color = self:paint(q.texture, Ch, "BLEND")
        self.frame.pieces[k] = q
      end
      self.studs = {}
      local box = self:roomBox(false)
      for _, st in ipairs(self:studsOf(Ch, OPEN_LAYERS.stud)) do
        st.off = math.min(st.r, box[2]) - math.max(st.l, box[1]) <= EPS
          or math.min(st.t, box[4]) - math.max(st.b, box[3]) <= EPS
        table.insert(self.studs, st)
      end
    end
  end
  if Cl then
    self:planClouds(Cl)
  end
  if Si and self.frame then
    self:planSigils(Si)
  end
  if Le and self.frame then
    self:planLey(Le)
  end
  if Cr and De then
    self:planCrest(Cr)
  end
end

-- ===== The clouds =====

function runProto:planClouds(Cl)
  local half = self.w / 2
  local rows = Cl.Rows
  local pad = math.min(zephyr.CLOUD_PAD * half, self.margin)
  local over = zephyr.CLOUD_OVER * half
  local Wb = half + pad + over
  -- Each bank's outer edge slides to the body grown by Margin (the same on both sides: the screen cuts what is past
  -- it), its inner edge after it, the bank gathering to Thin of its width; both within TRAVEL_SPEED (smoothstep).
  local D = math.max(self.margin - pad, 0)
  local gather = Wb * (1 - (Cl.Thin or 0.35))
  local need = 1.5 * (D + gather) / span(Cl.Time)
  if need > self.vmax then
    D, gather = D * self.vmax / need, gather * self.vmax / need
  end
  self.cloud = { D = D, gather = gather, Wb = Wb, pad = pad, over = over,
    hold = math.min(Cl.Time[1] + zephyr.CLOUD_HOLD * span(Cl.Time), Cl.Time[2] - zephyr.FADE_TIME) }
  -- The rows: banks at the art's own aspect (never stretched into columns), from vpad above the body's top to as far
  -- below its bottom, each overlapping the one before by CLOUD_STEP (as many as that takes, up to Rows; spread to
  -- cover the body when fewer), every other one CLOUD_VARY of the size and CLOUD_SHIFT of the half width in.
  local vpad = math.min(zephyr.CLOUD_VPAD * half, self.margin)
  -- (above, as far as the window comes down from, so it comes down out of the clouds)
  local above = vpad
  if self.drop then
    above = math.min(math.max(vpad, math.max(self.frameRect.t - self.bodyTop, 0) + self.drop), self.margin)
  end
  local tall = self.h + vpad + above
  local Hp = Wb * zephyr.CLOUD_ASPECT
  local stepY = Hp * zephyr.CLOUD_STEP
  if stepY > EPS and tall > Hp then
    rows = math.min(rows, math.ceil((tall - Hp) / stepY - 1e-9) + 1)
    stepY = rows > 1 and (tall - Hp) / (rows - 1) or 0
  else
    rows, stepY = 1, 0
  end
  local first = rows > 1 and self.bodyTop + above - Hp / 2 or self.cy
  for k = 1, rows do
    -- (a row in three of each look: its size, how far in, and every other one its art turned over, lit from above
    -- either way)
    local look = zephyr.CLOUD_LOOKS[(k - 1) % #zephyr.CLOUD_LOOKS + 1]
    local vary = look[1]
    local y = first - (k - 1) * stepY
    local inward = look[2] * half
    for _, left in ipairs({ true, false }) do
      local c = { row = k, screenLeft = left, top = y + Hp * vary / 2, bottom = y - Hp * vary / 2, vary = vary,
        outer = inward + (1 - vary) * Wb, inner = inward, turn = k % 2 == 0, texture = self:take(OPEN_LAYERS.cloud) }
      c.color = self:paint(c.texture, Cl, "BLEND")
      -- When it has gone wholly past the room's edge (the screen's: a bag against it), if it does: sliding past its side,
      -- or gathered smaller past its top or bottom. It fades out over FADE_TIME to then, never popping out.
      local soonest
      local function past(e)
        if e > 0 and e < 1 and (soonest == nil or e < soonest) then soonest = e end
      end
      local edge = left and self.sxl or 2 * self.axis - self.sxr
      local inner0, rate = self.axis + over + c.inner, D + gather * vary
      if rate > EPS and inner0 > edge then past((inner0 - edge) / rate) end
      -- (its half height: hh0 (1 - gather e / Wb))
      local hh0 = Hp * vary / 2
      if gather > EPS and hh0 > EPS then
        if y > self.yt and y - hh0 < self.yt then past((1 - (y - self.yt) / hh0) * Wb / gather) end
        if y < self.yb and y + hh0 > self.yb then past((1 - (self.yb - y) / hh0) * Wb / gather) end
      end
      if soonest then
        local lo, hi = 0, 1
        for _ = 1, 30 do
          local m = (lo + hi) / 2
          if smooth(m) < soonest then lo = m else hi = m end
        end
        c.gone = Cl.Time[1] + lo * span(Cl.Time)
      end
      table.insert(self.clouds, c)
      c.twin = left and #self.clouds + 1 or #self.clouds - 1
    end
  end
end

-- cloudAt returns how far the banks have parted at t (0 to 1) and their strength.
function runProto:cloudAt(t)
  local T = self.timing.Clouds.Time
  local FT = zephyr.FADE_TIME
  local e = smoothstep(T[1], T[2], t)
  local a = math.min(ramp(T[1], T[1] + FT, t), 1 - ramp(self.cloud.hold, T[2], t))
  return e, a
end

function runProto:drawClouds(t)
  local e, a = self:cloudAt(t)
  local K = self.cloud
  local box = self:roomBox(true)
  local mid = self.axis
  for _, c in ipairs(self.clouds) do
    -- The left bank on the screen; the right its mirror image.
    local outer = mid - (self.w / 2 + K.pad) + c.outer - K.D * e
    local inner = mid + K.over + c.inner - (K.D + K.gather * c.vary) * e
    local l, r, u0, u1 = outer, inner, 0, 1
    if c.turn then u0, u1 = 1, 0 end
    if not c.screenLeft then
      l, r, u0, u1 = 2 * mid - inner, 2 * mid - outer, u1, u0
    end
    -- (gathering, a bank keeps its art's aspect: it grows smaller, never a column)
    local my, hh = (c.top + c.bottom) / 2, (c.top - c.bottom) / 2 * (r - l) / math.max(K.Wb * c.vary, EPS)
    local ca = c.gone and math.min(a, 1 - ramp(c.gone - zephyr.FADE_TIME, c.gone, t)) or a
    if ca <= 0 or r - l <= EPS or not self:rect(c.texture, l, r, my - hh, my + hh, u0, u1, 0, 1, box, true) then
      c.texture:Hide()
    else
      tint(c.texture, c.color, ca)
    end
  end
end

-- ===== The descent =====

function runProto:planDescent(De)
  local s, R = self.s, self.frameRect
  local top = math.max(R.t, self.bodyTop)
  local room = math.max(self.yt - top, 0)
  local drop = De.Drop * s
  if drop > room then
    -- (a full bag: the screen cuts the room above it, and it comes a Short way; else no further than the room)
    drop = self.screenTop and math.min(drop, math.max(room, (De.Short or 0) * s)) or room
  end
  -- (smoothstep: 1.5 a span at its steepest)
  self.drop = math.min(drop, self.vmax * span(De.Time) / 1.5)
  self.descentFade = math.max(zephyr.FADE_TIME, zephyr.DESCENT_FADE * span(De.Time))
end

-- descentAt returns how far above its place the window is at t, and its strength.
function runProto:descentAt(t)
  local T = self.timing.Descent.Time
  local dy = self.drop * (1 - smoothstep(T[1], T[2], t))
  return dy, math.min(ramp(T[1], T[1] + self.descentFade, t), self:awayAt(t))
end

-- entering returns how a piece whose bottom rests at b comes into the room as the window comes down: it is past the
-- room's top (the screen's, on a full bag) until its bottom comes under it, then fades in over FADE_TIME from that
-- moment (the gentler of that and the window's own fade): a sliver the screen's edge cuts never pops in.
function runProto:entering(b, t)
  local T = self.timing.Descent.Time
  local need = self.yt - b
  if self.drop <= need then
    return 1
  end
  -- When the window is need above its place: dy = drop (1 - smoothstep), solved by halving.
  local want = 1 - need / math.max(self.drop, EPS)
  local lo, hi = 0, 1
  for _ = 1, 30 do
    local mid = (lo + hi) / 2
    if smooth(mid) < want then lo = mid else hi = mid end
  end
  local from = T[1] + hi * span(T)
  return ramp(from, from + zephyr.FADE_TIME, t)
end

function runProto:drawDescent(t)
  local dy, a = self:descentAt(t)
  local box = self:roomBox(false)
  for _, c in ipairs(self.cells) do
    local v = c.v
    local ca = math.min(a, self:entering(v[2].y, t))
    if ca <= 0 or not self:rect(c.texture, v[1].x, v[3].x, v[2].y + dy, v[1].y + dy, v[1].u, v[3].u, v[1].v, v[2].v,
      box, false) then
      c.texture:Hide()
    else
      tint(c.texture, c.color, ca)
    end
  end
  if self.frame then
    for k, q in ipairs(framePieces(self.frameRect, box, dy)) do
      local piece = self.frame.pieces[k]
      local pa = math.min(a, self:entering(q[2].y - dy, t))
      if pa <= 0 or q.empty or piece.off then
        piece.texture:Hide()
      else
        self:quad(piece.texture, q[1], q[2], q[3], q[4])
        tint(piece.texture, piece.color, pa)
      end
    end
  end
  for _, st in ipairs(self.studs or {}) do
    local sa = math.min(a, self:entering(st.b, t))
    if sa <= 0 or st.off or not self:rect(st.texture, st.l, st.r, st.b + dy, st.t + dy, st.u0, st.u1, 0, 1, box, false) then
      st.texture:Hide()
    else
      tint(st.texture, st.color, sa)
    end
  end
end

-- ===== The sigils =====

-- arcOf returns a true arc from S to P (each { x, y }) of sweep radians bulging toward side (-1 left, 1 right): its
-- centre, radius, start angle and signed turn; a straight line (r huge) when it has no sweep or no length.
local function arcOf(S, P, sweep, side)
  local dx, dy = P.x - S.x, P.y - S.y
  local d = hyp(dx, dy)
  if d <= EPS or sweep <= 1e-4 then
    return { straight = true, sx = S.x, sy = S.y, px = P.x, py = P.y, r = math.huge }
  end
  local nx, ny = -dy / d, dx / d
  if nx * side < 0 or (math.abs(nx) <= EPS and ny < 0) then nx, ny = -nx, -ny end
  local r = d / (2 * math.sin(sweep / 2))
  local mx, my = (S.x + P.x) / 2, (S.y + P.y) / 2
  local back = r * math.cos(sweep / 2)
  local cx, cy = mx - nx * back, my - ny * back
  local a0 = math.atan2(S.y - cy, S.x - cx)
  -- The turn's way: the one whose middle is the bulge.
  local bx, by = mx + nx * (r - back), my + ny * (r - back)
  local turn = sweep
  local function at(tn)
    return cx + r * math.cos(a0 + tn / 2), cy + r * math.sin(a0 + tn / 2)
  end
  local x1, y1 = at(sweep)
  local x2, y2 = at(-sweep)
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

function runProto:planSigils(Si)
  local R, s = self.frameRect, self.s
  local size = Si.Size * s
  local half = size / 2
  local cvx, cvy = Si.Center.X, Si.Center.Y
  local sl = R.slice or { 1, 1, 1, 1 }
  local function sx(px, w) return sl[px] > 0 and w / sl[px] or 0 end
  -- The banded corners (unmirrored: the inner side on the left), top pair first, each with the medallion's middle.
  local list = {}
  local function corner(name, has, x, y, side, top)
    if has then table.insert(list, { name = name, px = x, py = y, side = side, top = top }) end
  end
  corner("TOPINNER", R.bl > EPS and R.bt > EPS, R.l + cvx * sx(1, R.bl), R.t - cvy * sx(3, R.bt), -1, true)
  corner("TOPOUTER", R.br > EPS and R.bt > EPS, R.r - cvx * sx(2, R.br), R.t - cvy * sx(3, R.bt), 1, true)
  corner("BOTTOMINNER", R.bl > EPS and R.bb > EPS, R.l + cvx * sx(1, R.bl), R.b + cvy * sx(4, R.bb), -1, false)
  corner("BOTTOMOUTER", R.br > EPS and R.bb > EPS, R.r - cvx * sx(2, R.br), R.b + cvy * sx(4, R.bb), 1, false)
  local T = Si.Time
  local stagger = math.min(Si.Stagger or 0, span(T) - zephyr.MIN_SPAN)
  local gap = zephyr.SIGIL_GAP * size
  local reach = (Si.Reach or 0) * s
  local sweep = math.rad(Si.Sweep or 0)
  -- One reach for every sigil (the lesser side's room), so the formation is a mirror image.
  for _, c in ipairs(list) do
    local room = c.side < 0 and c.px - half - self.xl or self.xr - half - c.px
    reach = math.max(0, math.min(reach, room))
  end
  local flight = span(T) - stagger
  -- Each start nearer (f) where its arc would leave the room or pass TRAVEL_SPEED; the sweep less where the room
  -- still cannot hold it.
  local f = 1
  local arcs
  for pass = 1, 12 do
    arcs = {}
    local fine = true
    for k, c in ipairs(list) do
      local S0 = { x = c.px + c.side * reach, y = self.cy + (c.top and gap or -gap) }
      local S = { x = lerp(c.px, S0.x, f), y = lerp(c.py, S0.y, f) }
      local A = arcOf(S, { x = c.px, y = c.py }, sweep, c.side)
      arcs[k] = A
      local len = A.straight and hyp(c.px - S.x, c.py - S.y) or A.r * math.abs(A.turn)
      if 1.5 * len / math.max(flight, EPS) > self.vmax then fine = false end
      -- Inside the room (or no further out than its landing, which the room may cut: a full bag's top corner).
      local lo, hi = math.min(self.xl + half, c.px), math.max(self.xr - half, c.px)
      local bo, to = math.min(self.yb + half, c.py), math.max(self.yt - half, c.py)
      for n = 0, 12 do
        local x, y = arcAt(A, n / 12)
        if x < lo - EPS or x > hi + EPS or y < bo - EPS or y > to + EPS then fine = false end
      end
    end
    if fine then break end
    if pass == 12 then
      f = 0
    elseif pass % 2 == 0 then
      sweep = sweep * 0.6
    else
      f = f * 0.6
    end
  end
  if f == 0 then
    for k, c in ipairs(list) do arcs[k] = arcOf({ x = c.px, y = c.py }, { x = c.px, y = c.py }, 0, c.side) end
  end
  local FX, FY = Si.FlipX == true, Si.FlipY == true
  for k, c in ipairs(list) do
    local from = c.top and T[1] or T[1] + stagger
    local sg = { corner = c.name, top = c.top, side = c.side, arc = arcs[k], from = from, land = from + flight,
      size = size, life = lifeMost(Si.Life), turn = math.pi / 4 * zephyr.Random(),
      texture = self:take(OPEN_LAYERS.sigil), ring = self:take(OPEN_LAYERS.ring),
      glint = self:take(OPEN_LAYERS.glint, "OVERLAY") }
    sg.color = self:paint(sg.texture, Si, "BLEND")
    sg.ringColor = self:paint(sg.ring, Si, "ADD", Si.Light or Si.Color, Si.Ring)
    sg.glintColor = self:paint(sg.glint, Si, "ADD", Si.Light or Si.Color, Si.Glint)
    sg.u0, sg.u1 = 0, 1
    -- (turned over with the frame on a panel on the left, unless Mirror is false, as the rest overlays say)
    local unflip = (self.mirrored and Si.Mirror == false) or R.flip == true
    if (FX and c.side > 0) ~= unflip then sg.u0, sg.u1 = 1, 0 end
    sg.v0, sg.v1 = 0, 1
    if FY and not c.top then sg.v0, sg.v1 = 1, 0 end
    sg.glintHalf = math.min(zephyr.GLINT_SIZE * size / 2, math.min(self.roomW, self.roomH) / (2 * math.sqrt(2)))
    -- The lock's middle: the sigil's, held in the room (a corner the screen cuts); the glint turns only where its
    -- turning corners stay in the room.
    local box = self:roomBox(false)
    sg.rx, sg.ry = clamp(c.px, box[1], box[2]), clamp(c.py, box[3], box[4])
    local spin = sg.glintHalf * math.sqrt(2)
    sg.glintTurns = sg.rx - spin >= box[1] - EPS and sg.rx + spin <= box[2] + EPS and sg.ry - spin >= box[3] - EPS
      and sg.ry + spin <= box[4] + EPS
    self.sigils[k] = sg
  end
  -- Twins across the middle, and the sigil below each top one.
  for k, sg in ipairs(self.sigils) do
    sg.twin, sg.below = k, k
    for m, other in ipairs(self.sigils) do
      if other.top == sg.top and other.side ~= sg.side then sg.twin = m end
      if other.side == sg.side and sg.top and not other.top then sg.below = m end
    end
  end
end

-- sigilAt returns a sigil's middle (unmirrored) at t, how far along it is and its strength.
function runProto:sigilAt(sg, t)
  local e = smoothstep(sg.from, sg.land, t)
  local x, y = arcAt(sg.arc, e)
  return x, y, e, math.min(ramp(sg.from, sg.from + zephyr.FADE_TIME, t), self:awayAt(t))
end

-- lockAt returns a sigil's ring's half size and strength, and its glint's half size, turn and strength, at t.
function runProto:lockAt(sg, t)
  local FT = zephyr.FADE_TIME
  local age = t - sg.land
  if age < 0 then
    return 0, 0, 0, 0, 0
  elseif age >= sg.life then
    -- (gone at its full size: no size jump at its death)
    return sg.size / 2 * zephyr.RING_TO, 0, 0, 0, 0
  end
  local f = age / sg.life
  -- (growing out of nothing as it comes up: no size jump at its birth)
  local ring = sg.size / 2 * lerp(zephyr.RING_FROM, zephyr.RING_TO, f) * ramp(sg.land, sg.land + FT, t)
  local ra = math.min(ramp(sg.land, sg.land + FT, t), 1 - ramp(sg.land + FT, sg.land + sg.life, t))
  local ga = math.min(ramp(sg.land, sg.land + FT, t), 1 - ramp(sg.land + sg.life - FT, sg.land + sg.life, t))
  local gh = sg.glintHalf * math.min(ga, zephyr.GLINT_GROW + (1 - zephyr.GLINT_GROW) * math.sin(math.pi * f))
  return ring, ra, gh, sg.turn + zephyr.GLINT_SPIN * age, ga
end

-- turned draws a square half by half about x, y on the screen, turned by ang (its art u0 to u1 across).
function runProto:turned(t, x, y, hx, hy, ang, u0, u1)
  local c, s = math.cos(ang), math.sin(ang)
  u0, u1 = u0 or 0, u1 or 1
  local function at(dx, dy, u, v)
    return { x = x + dx * c - dy * s, y = y + dx * s + dy * c, u = u, v = v }
  end
  return self:sq(t, at(-hx, hy, u0, 0), at(-hx, -hy, u0, 1), at(hx, hy, u1, 0), at(hx, -hy, u1, 1))
end

function runProto:drawSigils(t)
  local box = self:roomBox(false)
  for _, sg in ipairs(self.sigils) do
    local x, y, _, a = self:sigilAt(sg, t)
    local h = sg.size / 2
    if a <= 0 or not self:rect(sg.texture, x - h, x + h, y - h, y + h, sg.u0, sg.u1, sg.v0, sg.v1, box, false) then
      sg.texture:Hide()
    else
      tint(sg.texture, sg.color, a)
    end
    local ring, ra, gh, ang, ga = self:lockAt(sg, t)
    -- (round its sigil, its middle held in the room: a corner the screen cuts would hide a ring still small)
    local rx, ry = sg.rx, sg.ry
    if ra <= 0 or not self:rect(sg.ring, rx - ring, rx + ring, ry - ring, ry + ring, 0, 1, 0, 1, box, false) then
      sg.ring:Hide()
    else
      tint(sg.ring, sg.ringColor, ra)
    end
    if ga <= 0 or gh <= EPS then
      sg.glint:Hide()
    else
      -- (on the ring's middle: turning where it fits in the room, else upright, the screen cutting it with its art)
      if sg.glintTurns then
        self:turned(sg.glint, self:screenX(rx), ry, gh, gh, ang)
        tint(sg.glint, sg.glintColor, ga)
      elseif self:rect(sg.glint, rx - gh, rx + gh, ry - gh, ry + gh, 0, 1, 0, 1, box, false) then
        tint(sg.glint, sg.glintColor, ga)
      else
        sg.glint:Hide()
      end
    end
  end
end

-- ===== The ley line =====

function runProto:planLey(Le)
  local R = self.frameRect
  local W = Le.Width * self.s
  local yt, yb = R.t - R.bt / 2, R.b + R.bb / 2
  local xl, xr = R.l + R.bl / 2, R.r - R.br / 2
  -- Each half's path from the top middle down its side to the bottom middle, along the bands it has.
  local function half(x, has)
    local segs = {}
    if R.bt > EPS then table.insert(segs, { self.cx, yt, x, yt }) end
    if has then table.insert(segs, { x, yt, x, yb }) end
    if R.bb > EPS then table.insert(segs, { x, yb, self.cx, yb }) end
    return segs
  end
  local halves = { half(xl, R.bl > EPS), half(xr, R.br > EPS) }
  local per = math.floor(zephyr.MAX_LEY / 2) - 3
  for _, segs in ipairs(halves) do
    local total = 0
    for _, g in ipairs(segs) do total = total + hyp(g[3] - g[1], g[4] - g[2]) end
    local s0 = 0
    for _, g in ipairs(segs) do
      local len = hyp(g[3] - g[1], g[4] - g[2])
      local n = math.max(1, math.floor(total > 0 and len / total * per or 1))
      for k = 1, n do
        local p = { x0 = lerp(g[1], g[3], (k - 1) / n), y0 = lerp(g[2], g[4], (k - 1) / n), x1 = lerp(g[1], g[3], k / n),
          y1 = lerp(g[2], g[4], k / n), s0 = total > 0 and (s0 + len * (k - 1) / n) / total or 0,
          s1 = total > 0 and (s0 + len * k / n) / total or 0, w = W, texture = self:take(OPEN_LAYERS.ley) }
        p.color = self:paint(p.texture, Le, "ADD")
        table.insert(self.ley, p)
      end
      s0 = s0 + len
    end
  end
  -- Twins across the middle (where both halves have the same pieces).
  local n = #self.ley
  for k, p in ipairs(self.ley) do
    p.twin = k
    if n % 2 == 0 then p.twin = k <= n / 2 and k + n / 2 or k - n / 2 end
  end
  local T = Le.Time
  self.leyTrace = math.max(span(T) - 2 * zephyr.FADE_TIME, 0)
end

-- leyAt returns how lit a point of the ley line s of the way along its half is at t.
function runProto:leyAt(s, t)
  local T = self.timing.Ley.Time
  local FT = zephyr.FADE_TIME
  local from = T[1] + s * self.leyTrace
  return math.min(ramp(from, from + FT, t), 1 - ramp(T[2] - FT, T[2], t), self:awayAt(t))
end

function runProto:drawLey(t)
  local box = self:roomBox(false)
  local V0, V1 = zephyr.LEY_V[1], zephyr.LEY_V[2]
  for _, p in ipairs(self.ley) do
    local g0, g1 = self:leyAt(p.s0, t), self:leyAt(p.s1, t)
    local horizontal = math.abs(p.y1 - p.y0) <= EPS
    local w = p.w / 2
    -- Along the line: from (x0, y0) to (x1, y1), cut to the room, its light and art cut with it.
    local a0, a1 = 0, 1
    local function cut(lo, hi, from, to)
      if math.abs(to - from) <= EPS then
        if from < lo - EPS or from > hi + EPS then a0, a1 = 1, 0 end
        return
      end
      local f0, f1 = (lo - from) / (to - from), (hi - from) / (to - from)
      if f0 > f1 then f0, f1 = f1, f0 end
      a0, a1 = math.max(a0, f0), math.min(a1, f1)
    end
    cut(box[1], box[2], p.x0, p.x1)
    cut(box[3], box[4], p.y0, p.y1)
    local hidden = math.max(g0, g1) <= 0 or a1 - a0 <= EPS
    local q
    if not hidden then
      local x0, y0 = lerp(p.x0, p.x1, a0), lerp(p.y0, p.y1, a0)
      local x1, y1 = lerp(p.x0, p.x1, a1), lerp(p.y0, p.y1, a1)
      local h0, h1 = lerp(g0, g1, a0), lerp(g0, g1, a1)
      local va, vb = lerp(V0, V1, a0), lerp(V0, V1, a1)
      if horizontal then
        local l, r = math.min(x0, x1), math.max(x0, x1)
        local gl, gr = x0 <= x1 and h0 or h1, x0 <= x1 and h1 or h0
        local vl, vr = x0 <= x1 and va or vb, x0 <= x1 and vb or va
        local tp, bt = math.min(y0 + w, box[4]), math.max(y0 - w, box[3])
        local u0, u1 = (y0 + w - tp) / (2 * w), (y0 + w - bt) / (2 * w)
        if tp - bt > EPS and r - l > EPS then
          q = { { x = l, y = tp, u = u0, v = vl, g = gl }, { x = l, y = bt, u = u1, v = vl, g = gl },
            { x = r, y = tp, u = u0, v = vr, g = gr }, { x = r, y = bt, u = u1, v = vr, g = gr } }
        end
      else
        local tp, bt = math.max(y0, y1), math.min(y0, y1)
        local gt, gb = y0 >= y1 and h0 or h1, y0 >= y1 and h1 or h0
        local vt, vbb = y0 >= y1 and va or vb, y0 >= y1 and vb or va
        local l, r = math.max(x0 - w, box[1]), math.min(x0 + w, box[2])
        local u0, u1 = (l - (x0 - w)) / (2 * w), (r - (x0 - w)) / (2 * w)
        if tp - bt > EPS and r - l > EPS then
          q = { { x = l, y = tp, u = u0, v = vt, g = gt }, { x = l, y = bt, u = u0, v = vbb, g = gb },
            { x = r, y = tp, u = u1, v = vt, g = gt }, { x = r, y = bt, u = u1, v = vbb, g = gb } }
        end
      end
    end
    if q == nil then
      p.texture:Hide()
    else
      local a, b, c, d = self:quad(p.texture, q[1], q[2], q[3], q[4])
      shade(p.texture, p.color, a, b, c, d, 1)
    end
  end
end

-- ===== The crest =====

function runProto:planCrest(Cr)
  local K = self:crestOf(Cr)
  local FT = zephyr.FADE_TIME
  local top = K.base + K.size
  local rise = (Cr.Rise or 0) * self.s
  if not self.screenTop then
    rise = math.min(rise, math.max(self.yt - top, 0))
  end
  -- (smoothstep: 1.5 a span at its steepest)
  K.rise = math.min(rise, self.vmax * span(Cr.Time) / 1.5)
  K.texture = self:take(OPEN_LAYERS.crest)
  K.color = self:paint(K.texture, Cr, "BLEND")
  if Cr.Halo and Cr.Glow then
    K.halo = self:take(OPEN_LAYERS.halo)
    K.haloColor = self:paint(K.halo, Cr, "ADD", Cr.Glow.Color or Cr.Light or Cr.Color, Cr.Halo)
  end
  K.spark = self:take(OPEN_LAYERS.spark, "OVERLAY")
  K.sparkColor = self:paint(K.spark, Cr, "ADD", Cr.Light or Cr.Color, Cr.Spark)
  K.sparkHalf = math.min(zephyr.SPARK_SIZE * K.size / 2, math.min(self.roomW, self.roomH) / (2 * math.sqrt(2)))
  local cx, cy = 0.5, 1
  if Cr.Crystal then cx, cy = Cr.Crystal.X, Cr.Crystal.Y end
  -- (the crystal on the screen: on the art as the art is drawn there)
  local across = (cx - 0.5) * K.size
  local sx = K.flip and self:screenX(K.x + across) or K.sx + across
  if not self.mirrored then sx = K.x + across end
  -- (on the crystal, wherever the screen puts it: turning where its turning corners stay in the room, else upright,
  -- the screen cutting it with its art, as the rest crystal is cut)
  K.sparkX, K.sparkY = sx, K.base + cy * K.size
  local spin = K.sparkHalf * math.sqrt(2)
  K.sparkTurns = K.sparkX - spin >= self.sxl - EPS and K.sparkX + spin <= self.sxr + EPS
    and K.sparkY - spin >= self.yb - EPS and K.sparkY + spin <= self.yt + EPS
  K.turn = math.pi / 4 * zephyr.Random()
  K.fade = FT
  self.crest = K
end

-- crestAt returns how far above its place the crest is at t, its strength and its glow's.
function runProto:crestAt(t)
  local T = self.timing.Crest.Time
  local FT = zephyr.FADE_TIME
  local away = self:awayAt(t)
  return self.crest.rise * (1 - smoothstep(T[1], T[2], t)), math.min(ramp(T[1], T[1] + FT, t), away),
    math.min(ramp(T[1], T[1] + 2 * FT, t), away)
end

-- sparkAt returns the crystal's flash's half size, turn and strength at t.
function runProto:sparkAt(t)
  local K = self.crest
  local born = self.timing.Crest.Time[2]
  local life = zephyr.SPARK_LIFE
  if t < born or t >= born + life then
    return 0, 0, 0
  end
  local FT = zephyr.FADE_TIME
  local a = math.min(ramp(born, born + FT, t), 1 - ramp(born + life - FT, born + life, t))
  local f = (t - born) / life
  return K.sparkHalf * math.min(a, zephyr.GLINT_GROW + (1 - zephyr.GLINT_GROW) * math.sin(math.pi * f)),
    K.turn + zephyr.GLINT_SPIN * (t - born), a
end

function runProto:drawCrest(t)
  local K = self.crest
  local Cr = self.timing.Crest
  local off, a, halo = self:crestAt(t)
  local l, r, screen = self:crestRect(K)
  local box = self:roomBox(screen)
  local b = K.base + off
  -- Where the crest stands over the world (a small bag's, above its frame), its lights go as the panel's own come over
  -- Reveal (the rest crest's glow and glint are added light too): the two together never more than either alone.
  local own = 1
  if K.base >= self.bodyTop - EPS then
    own = 1 - smoothstep(self.reveal[1], self.reveal[2], t)
  end
  halo = math.min(halo, own)
  if a <= 0 or not self:rect(K.texture, l, r, b, b + K.size, 0, 1, 0, 1, box, screen) then
    K.texture:Hide()
  else
    tint(K.texture, K.color, a)
  end
  if K.halo then
    local G = Cr.Glow
    local hh = G.Size * K.size / 2
    local my, mx = b + G.Rise * K.size, (l + r) / 2
    if halo <= 0 or not self:rect(K.halo, mx - hh, mx + hh, my - hh, my + hh, 0, 1, 0, 1, box, screen) then
      K.halo:Hide()
    else
      tint(K.halo, K.haloColor, G.Alpha * halo)
    end
  end
  local half, ang, sa = self:sparkAt(t)
  sa = math.min(sa, own)
  if sa <= 0 or half <= EPS then
    K.spark:Hide()
  elseif K.sparkTurns then
    self:turned(K.spark, K.sparkX, K.sparkY, half, half, ang)
    tint(K.spark, K.sparkColor, sa)
  elseif self:rect(K.spark, K.sparkX - half, K.sparkX + half, K.sparkY - half, K.sparkY + half, 0, 1, 0, 1,
    self:roomBox(true), true) then
    tint(K.spark, K.sparkColor, sa)
  else
    K.spark:Hide()
  end
end

function runProto:drawOpen(t)
  if self.lattice then
    self:drawDescent(t)
  end
  if self.cloud then
    self:drawClouds(t)
  end
  if #self.sigils > 0 then
    self:drawSigils(t)
  end
  if #self.ley > 0 then
    self:drawLey(t)
  end
  if self.crest then
    self:drawCrest(t)
  end
end

-- ===== The close =====

function runProto:beginClose()
  local C = self.timing
  local Sh = C.Sheet
  if Sh == nil then
    return
  end
  local Fo = C.Fold
  local cols, rows = 2 * (Fo and Fo.Columns or 1), 1
  if self.w > 0 and self.h > 0 then
    rows = clamp(math.floor(self.h / (self.w / cols) + 0.5), 1, math.floor(zephyr.MAX_SHEET / cols))
  end
  self.sheet = self:grid(cols, rows, Sh.Tile)
  self.cells = self.sheet.cells
  for _, c in ipairs(self.cells) do
    c.texture = self:take(CLOSE_LAYERS.cell)
    c.color = self:paint(c.texture, Sh, "BLEND", nil, nil, "REPEAT", "REPEAT")
  end
  local R = self:frameOf(C.Chrome)
  self.frameRect = R
  self.frame = { pieces = {} }
  self.studs = {}
  for _, st in ipairs(self:studsOf(C.Chrome)) do
    for _, piece in ipairs(self:split(st.l, st.r, st.b, st.t, st.u0, st.u1, CLOSE_LAYERS.stud, st.spec, "BLEND")) do
      table.insert(self.studs, piece)
    end
  end
  if C.Chrome then
    local cuts = {}
    for i = 1, cols - 1 do cuts[i] = self.sheet.xs[i] end
    for _, q in ipairs(framePieces(R, self:roomBox(false), 0, cuts)) do
      q.texture = self:take(CLOSE_LAYERS.frame)
      q.color = self:paint(q.texture, C.Chrome, "BLEND")
      table.insert(self.frame.pieces, q)
    end
  end
  -- The extent of what folds (unmirrored, cut to the room): the body, its frame and its crest.
  local E = { l = math.min(self.bodyLeft, R.cl), r = math.max(self.right, R.cr), t = math.max(self.bodyTop, R.ct),
    b = math.min(self.bottom, R.cb) }
  if C.Crest then
    self:planCloseCrest(C.Crest)
    local K = self.crest
    E.t = math.max(E.t, K.haloTop)
  end
  self.extent = E
  -- The camera: on the body's middle, FOCAL times the body's larger side away.
  self.F = math.max(zephyr.FOCAL * math.max(self.w, self.h), 1)
  self.half = math.max(self.cx - E.l, E.r - self.cx, EPS)
  self.angle = Fo and math.rad(Fo.Angle) or 0
  if C.Wings and Fo then
    self:planWings(C.Wings)
  end
  if Fo then
    self:planFold()
  end
  self:planAscend()
  if C.Beam then
    self:planBeam(C.Beam)
  end
  if C.Streaks then
    self:planStream(C.Streaks, self.streaks, CLOSE_LAYERS.streak, true)
  end
  if C.Motes then
    self:planStream(C.Motes, self.motes, CLOSE_LAYERS.mote, false)
  end
  if C.Feathers and #self.wings > 0 then
    self:planFeathers(C.Feathers)
  end
end

-- split cuts an upright piece of the sheet (unmirrored, its art u0 to u1 across) at the body's middle, so each half
-- folds with its half of the sheet, each with a texture taken.
function runProto:split(lo, hi, bot, tp, u0, u1, layer, spec, blend, colorName, art)
  local out = {}
  for _, side in ipairs({ { lo, math.min(hi, self.cx) }, { math.max(lo, self.cx), hi } }) do
    local p = { l = side[1], r = side[2], b = bot, t = tp, u0 = lerp(u0, u1, hi - lo > EPS and (side[1] - lo) /
      (hi - lo) or 0), u1 = lerp(u0, u1, hi - lo > EPS and (side[2] - lo) / (hi - lo) or 1),
      texture = self:take(layer) }
    p.color = self:paint(p.texture, spec, blend, colorName, art)
    table.insert(out, p)
  end
  return out
end

function runProto:planCloseCrest(Cr)
  local K = self:crestOf(Cr)
  local l, r = K.x - K.size / 2, K.x + K.size / 2
  local u0, u1 = 0, 1
  if self.mirrored and not K.flip then u0, u1 = 1, 0 end
  K.pieces = self:split(l, r, K.base, K.base + K.size, u0, u1, CLOSE_LAYERS.crest, Cr, "BLEND")
  -- Its lights as the rest crest draws them (at about the middle of their pulses): the glow (Halo, Glow) and the
  -- crystal's shine (Spark, Shine), each in its own Color, else Light.
  K.top = K.base + K.size
  local function light(G, art, layer)
    if not (art and G) then
      return {}
    end
    local hh = G.Size * K.size / 2
    local my = K.base + G.Rise * K.size
    K.top = math.max(K.top, my + hh)
    return self:split(K.x - hh, K.x + hh, my - hh, my + hh, u0, u1, layer, Cr, "ADD", G.Color or Cr.Light or Cr.Color,
      art)
  end
  K.halo = light(Cr.Glow, Cr.Halo, CLOSE_LAYERS.halo)
  K.shine = light(Cr.Shine, Cr.Spark, CLOSE_LAYERS.shine)
  K.haloTop = clamp(K.top, self.yb, self.yt)
  self.crest = K
end

-- project returns where a point of the sheet is seen with its halves turned by a (unmirrored), and its light on the
-- half side is (-1 the unmirrored left, 1 the right; a point on the middle line lies on both): the half's turn from the
-- light at the top left of the screen (by the screen's side it is on: the light never mirrors), less its depth's.
function runProto:project(x, y, a, side)
  local dx = x - self.cx
  local depth = math.abs(dx) * math.sin(a)
  local k = self.F / (self.F + depth)
  local leftOnScreen = (side < 0) ~= self.mirrored
  local sn, cs = math.sin(a), math.cos(a)
  local turn = leftOnScreen and cs - zephyr.LIGHT_SLANT * sn or cs + zephyr.LIGHT_SLANT * sn
  local l = clamp(turn, zephyr.FOLD_FLOOR, 1) * (1 - zephyr.FAR_DARK * clamp(depth / self.half, 0, 1))
  return self.cx + dx * cs * k, self.cy + (y - self.cy) * k, l
end

-- foldAt returns the halves' turn at t (radians).
function runProto:foldAt(t)
  local Fo = self.timing.Fold
  if Fo == nil then
    return 0
  end
  return self.angle * smoothstep(Fo.Time[1], Fo.Time[2], t)
end

function runProto:planWings(Wi)
  local E = self.extent
  -- From the nearer of the two sides' edges, so the wings are mirror images.
  self.wingE = math.max(math.min(self.cx - E.l, E.r - self.cx), 0)
  -- (the frame's height: the crest above a small bag's frame has gone by the ascent)
  local R = self.frameRect
  local ft, fb = math.max(self.bodyTop, R.ct), math.min(self.bottom, R.cb)
  -- (no taller than its art's own aspect over the half: a wing, not a curtain)
  local hw = math.min((Wi.Height or 1) * (ft - fb), zephyr.WING_ASPECT * self.wingE) / 2
  local my = (ft + fb) / 2
  self.wingB, self.wingT = my - hw, my + hw
  local Fo = self.timing.Fold
  -- Part spread where the tips could not come the whole way within half of TRAVEL_SPEED (smoothstep).
  local need = self.wingE * 1.5 / span(Fo.Time)
  self.wingF0 = need > 0.5 * self.vmax and 1 - 0.5 * self.vmax / need or 0
  for k, side in ipairs({ -1, 1 }) do
    local w = { side = side, strips = {} }
    for n = 1, zephyr.WING_STRIPS do
      local st = { texture = self:take(CLOSE_LAYERS.wing), n = n }
      st.color = self:paint(st.texture, Wi, "BLEND")
      w.strips[n] = st
    end
    self.wings[k] = w
  end
end

-- wingAt returns how far the wings have spread toward the middle at t (1 met) and their strength.
function runProto:wingAt(t)
  local Fo = self.timing.Fold.Time
  return self.wingF0 + (1 - self.wingF0) * smoothstep(Fo[1], Fo[2], t),
    ramp(Fo[1], Fo[1] + zephyr.FADE_TIME, t)
end

-- planFold holds every corner of the fold (the extent's, the wings' tips) within TRAVEL_SPEED over its time; where it
-- is not, the halves turn less far.
function runProto:planFold()
  local Fo = self.timing.Fold
  local E = self.extent
  for _ = 1, 4 do
    local steps, dt = 16, span(Fo.Time) / 16
    local was, most = {}, 0
    for k = 0, steps do
      local t = Fo.Time[1] + k * dt
      local a = self:foldAt(t)
      local pts = { { E.l, E.t }, { E.l, E.b }, { E.r, E.t }, { E.r, E.b } }
      if self.wingE then
        local f = self:wingAt(t)
        local tip = self.wingE * (1 - f)
        table.insert(pts, { self.cx - tip, self.wingT })
        table.insert(pts, { self.cx - tip, self.wingB })
      end
      for m, p in ipairs(pts) do
        local x, y = self:project(p[1], p[2], a, -1)
        if was[m] then most = math.max(most, hyp(x - was[m][1], y - was[m][2]) / dt) end
        was[m] = { x, y }
      end
    end
    if most <= self.vmax then break end
    self.angle = self.angle * self.vmax / most * 0.95
  end
end

function runProto:planAscend()
  local As = self.timing.Ascend
  local E = self.extent
  self.colTop = E.t
  if self.crest and As and self.timing.Crest.Time[2] <= As.Time[1] + EPS then
    self.colTop = math.max(self.bodyTop, self.frameRect.ct)
  end
  if As == nil then
    self.dist = 0
    return
  end
  local s = self.s
  local room = math.max(self.yt - self.colTop, 0)
  local dist = As.Rise * s
  if dist > room then
    dist = self.screenTop and math.min(dist, math.max(room, (As.Short or 0) * s)) or room
  end
  -- (u squared: twice its distance a span at its fastest)
  self.dist = math.max(0, math.min(dist, 0.5 * self.vmax * span(As.Time)))
end

-- ascendAt returns how far the column has risen at t and its strength: in over In, out evenly over the ascent's Time
-- (the gentler of the two).
function runProto:ascendAt(t)
  local C = self.timing
  local u = C.Ascend and ramp(C.Ascend.Time[1], C.Ascend.Time[2], t) or 0
  return self.dist * u * u, math.min(ramp(C.Sheet.In[1], C.Sheet.In[2], t), 1 - u)
end

function runProto:planBeam(Be)
  local w = math.min(Be.Width * self.s, 2 * math.min(self.axis - self.xl, self.xr - self.axis))
  local T = Be.Time
  local riseT = math.max(zephyr.PANEL_FADE, zephyr.BEAM_RISE * span(T))
  local from = zephyr.BEAM_FROM
  if self.roomH > 0 and (1 - from) * self.roomH * 1.5 / riseT > self.vmax then
    from = 1 - self.vmax * riseT / (1.5 * self.roomH)
  end
  self.beam = { w = w, riseT = riseT, from = from, texture = self:take(CLOSE_LAYERS.beam, "BORDER") }
  self.beam.color = self:paint(self.beam.texture, Be, "ADD")
end

-- beamAt returns the beam's height share at t and its strength.
function runProto:beamAt(t)
  local B = self.beam
  local T = self.timing.Beam.Time
  local FT = zephyr.FADE_TIME
  local g = B.from + (1 - B.from) * smoothstep(T[1], T[1] + B.riseT, t)
  local inT, outT = math.max(FT, zephyr.BEAM_IN * span(T)), math.max(FT, zephyr.BEAM_OUT * span(T))
  return g, math.min(ramp(T[1], T[1] + inT, t), 1 - ramp(T[2] - outT, T[2], t))
end

-- planStream lays out Count pairs of streaks (wide) or motes, born one pair after another over Time, each pair mirror
-- images about the body's middle, rising no further than the room's top by their death.
function runProto:planStream(P, list, sublevel, streak)
  local s = self.s
  local T = P.Time
  local n = P.Count
  local sideRoom = math.max(math.min(self.axis - self.xl, self.xr - self.axis), 0)
  local hw, hh
  if streak then
    hw = math.min(P.Width * s, 2 * sideRoom) / 2
    hh = math.min(P.Length * s, self.roomH) / 2
  else
    hw = math.min(P.Size * s, 2 * sideRoom, self.roomH) / 2
    hh = hw
  end
  local inner = streak and self.beam and self.beam.w / 2 or 0
  for k = 1, n do
    local life = math.min(lifeOf(P.Life), span(T))
    local born = T[1] + (n > 1 and (k - 1) / (n - 1) or 0) * (span(T) - life)
    local off = inner + hw + (P.Spread or 0) * s * zephyr.Random()
    off = clamp(off, 0, math.max(sideRoom - hw, 0))
    local y = self.yb + hh + zephyr.Random() * zephyr.STREAM_LOW * self.roomH
    y = math.min(y, math.max(self.yb + hh, self.yt - hh))
    local rise = math.max(0, math.min(P.Rise * s, zephyr.STREAM_SHARE * self.vmax, (self.yt - hh - y) / math.max(life,
      EPS)))
    local fade = math.max(zephyr.FADE_TIME, 0.25 * life)
    for _, side in ipairs({ -1, 1 }) do
      local p = { born = born, life = life, x = self.axis + side * off, y = y, hw = hw, hh = hh, rise = rise, fade = fade,
        side = side, texture = self:take(sublevel, "OVERLAY") }
      p.color = self:paint(p.texture, P, "ADD")
      table.insert(list, p)
      p.twin = side < 0 and #list + 1 or #list - 1
    end
  end
end

-- streamAt returns a streak's or mote's middle height at t and its strength.
function runProto:streamAt(p, t)
  local age = clamp(t - p.born, 0, p.life)
  return p.y + p.rise * age, math.min(ramp(p.born, p.born + p.fade, t), 1 - ramp(p.born + p.life - p.fade,
    p.born + p.life, t))
end

function runProto:planFeathers(Fe)
  local s = self.s
  local T = Fe.Time
  local n = Fe.Count
  local cap = math.min(self.roomW, self.roomH) / 2
  local hy0 = Fe.Size * s / 2
  local hx0 = hy0 / 2
  local ext0 = hyp(hx0, hy0)
  local k0 = ext0 > cap and cap / ext0 or 1
  local hx, hy = hx0 * k0, hy0 * k0
  local ext = hyp(hx, hy)
  for k = 1, n do
    local life = math.min(lifeOf(Fe.Life), span(T))
    local born = T[1] + (n > 1 and (k - 1) / (n - 1) or 0) * (span(T) - life)
    -- Where the wings' outer edges are at its birth, on the column as it is then.
    local a = self:foldAt(born)
    local dy = self:ascendAt(born)
    local x0 = self:project(self.cx - self.wingE, self.cy, a, -1)
    local off = self.axis - (x0 - self.cx + self.axis)
    local y0 = lerp(self.wingB, self.wingT, 0.25 + 0.5 * zephyr.Random())
    local _, py = self:project(self.cx - self.wingE, y0, a, -1)
    py = py + dy
    -- Held in the room on both sides (the lesser side's room, so the pair are mirror images).
    local sideRoom = math.max(math.min(self.axis - self.xl, self.xr - self.axis) - ext, 0)
    off = clamp(off, 0, sideRoom)
    py = clamp(py, self.yb + ext, math.max(self.yb + ext, self.yt - ext))
    local drift = math.max(0, math.min((Fe.Drift or 0) * s, (sideRoom - off) / math.max(life, EPS)))
    local fall = math.max(0, math.min((Fe.Fall or 0) * s, (py - ext - self.yb) / math.max(life, EPS)))
    -- Falling and drifting within most of TRAVEL_SPEED, swaying within the rest.
    local v = hyp(drift, fall)
    if v > 0.6 * self.vmax then drift, fall = drift * 0.6 * self.vmax / v, fall * 0.6 * self.vmax / v end
    local rate = 0.5 + 0.4 * zephyr.Random()
    local sway = math.rad(Fe.Sway or 0)
    if ext * sway * 2 * math.pi * rate > 0.3 * self.vmax then sway = 0.3 * self.vmax / (ext * 2 * math.pi * rate) end
    local phase = 2 * math.pi * zephyr.Random()
    local fade = math.max(zephyr.FADE_TIME, 0.25 * life)
    for _, side in ipairs({ -1, 1 }) do
      local p = { born = born, life = life, x = self.axis + side * off, y = py, side = side, hx = hx, hy = hy,
        drift = drift, fall = fall, sway = sway, rate = rate, phase = phase, fade = fade,
        texture = self:take(CLOSE_LAYERS.feather) }
      p.color = self:paint(p.texture, Fe, "BLEND")
      table.insert(self.feathers, p)
      p.twin = side < 0 and #self.feathers + 1 or #self.feathers - 1
    end
  end
end

-- featherAt returns a feather's middle on the screen at t, its turn and its strength.
function runProto:featherAt(p, t)
  local age = clamp(t - p.born, 0, p.life)
  local ang = p.sway * math.sin(2 * math.pi * p.rate * age + p.phase)
  return p.x + p.side * p.drift * age, p.y - p.fall * age, -p.side * ang,
    math.min(ramp(p.born, p.born + p.fade, t), 1 - ramp(p.born + p.life - p.fade, p.born + p.life, t))
end

-- clipped clips a quad whose left (a, b) and right (c, d) edges are vertical to the room's top and bottom, each edge on
-- its own (its art and light along it), nil when nothing of it is left.
function runProto:clipped(a, b, c, d)
  local lo, hi = self.yb, self.yt
  local function edge(top, bot)
    local h = top.y - bot.y
    local function at(y)
      local f = h > EPS and (top.y - y) / h or 0
      return { x = top.x, y = y, u = lerp(top.u, bot.u, f), v = lerp(top.v, bot.v, f), l = lerp(top.l, bot.l, f) }
    end
    local ty, by = math.min(top.y, hi), math.max(bot.y, lo)
    if ty < by then
      local y = clamp(top.y, lo, hi)
      return at(y), at(y), false
    end
    return at(ty), at(by), true
  end
  local a2, b2, any1 = edge(a, b)
  local c2, d2, any2 = edge(c, d)
  if not any1 and not any2 then
    return nil
  end
  return a2, b2, c2, d2
end

-- leaving returns how a piece of the column whose lowest point is at low (lifted dy) is still there as it rises: it
-- fades out over FADE_TIME to the moment that point passes the room's top (the screen's, on a full bag), so a sliver
-- the screen's edge cuts never pops out.
function runProto:leaving(low, dy, t)
  local As = self.timing.Ascend
  if As == nil or self.dist <= 0 then
    return 1
  end
  local need = self.yt - (low - dy)
  if need >= self.dist then
    return 1
  end
  local gone = As.Time[1] + math.sqrt(math.max(need, 0) / self.dist) * span(As.Time)
  return 1 - ramp(gone - zephyr.FADE_TIME, gone, t)
end

function runProto:drawClose(t)
  local S = self.sheet
  if S == nil then
    return
  end
  local C = self.timing
  local strength = self.strength
  local a = self:foldAt(t)
  local dy, car = self:ascendAt(t)
  -- Each point of the sheet seen once, lifted, shared by the cells that meet there (its light the half's each lies on).
  local function see(p, side)
    local x, y, l = self:project(p.x, p.y, a, side)
    return { x = x, y = y + dy, u = p.u, v = p.v, l = l }
  end
  local seen = {}
  local mid = S.cols / 2
  for j = 0, S.rows do
    seen[j] = {}
    for i = 0, S.cols do
      local p = see(S.verts[j][i], i <= mid and -1 or 1)
      seen[j][i] = p
      if i == mid then
        -- (on the middle line: the right half's light there)
        local _, _, l = self:project(S.verts[j][i].x, S.verts[j][i].y, a, 1)
        p.r = l
      end
    end
  end
  local function right(p)
    return p.r and { x = p.x, y = p.y, u = p.u, v = p.v, l = p.r } or p
  end
  local function put(tex, color, p1, p2, p3, p4, alpha)
    local q1, q2, q3, q4
    alpha = math.min(alpha, self:leaving(math.min(p2.y, p4.y), dy, t))
    if alpha > 0 then q1, q2, q3, q4 = self:clipped(p1, p2, p3, p4) end
    if q1 == nil then
      tex:Hide()
    else
      local a1, b1, c1, d1 = self:quad(tex, q1, q2, q3, q4)
      lit(tex, color, a1, b1, c1, d1, alpha * strength)
    end
  end
  for _, c in ipairs(self.cells) do
    put(c.texture, c.color, right(seen[c.j - 1][c.i - 1]), right(seen[c.j][c.i - 1]), seen[c.j - 1][c.i],
      seen[c.j][c.i], car)
  end
  -- A piece on a half: lit as it.
  local function half(lo, hi)
    return (lo + hi) / 2 < self.cx and -1 or 1
  end
  for _, q in ipairs(self.frame.pieces) do
    if q.empty then
      q.texture:Hide()
    else
      local side = half(q[1].x, q[3].x)
      put(q.texture, q.color, see(q[1], side), see(q[2], side), see(q[3], side), see(q[4], side), car)
    end
  end
  local box = self:roomBox(false)
  local function pieces(list, alpha)
      for _, p in ipairs(list) do
        local l, r = math.max(p.l, box[1]), math.min(p.r, box[2])
        local bb, tp = math.max(p.b, box[3]), math.min(p.t, box[4])
        if alpha <= 0 or r - l <= EPS or tp - bb <= EPS then
          p.texture:Hide()
        else
          local function U(x) return p.r - p.l > EPS and lerp(p.u0, p.u1, (x - p.l) / (p.r - p.l)) or p.u0 end
          local function V(y) return p.t - p.b > EPS and (p.t - y) / (p.t - p.b) or 0 end
          local side = half(l, r)
          put(p.texture, p.color, see({ x = l, y = tp, u = U(l), v = V(tp) }, side),
            see({ x = l, y = bb, u = U(l), v = V(bb) }, side), see({ x = r, y = tp, u = U(r), v = V(tp) }, side),
            see({ x = r, y = bb, u = U(r), v = V(bb) }, side), alpha)
        end
      end
  end
  pieces(self.studs, car)
  if self.crest then
    local K = self.crest
    local gone = 1 - ramp(C.Crest.Time[1], C.Crest.Time[2], t)
    local ca = math.min(car, gone)
    pieces(K.pieces, ca)
    -- Its glow over the sheet comes with the sheet; over the world it takes the panel's place as the panel goes (the
    -- two added together stay as the rest showed them).
    local over = ca
    if K.base >= self.bodyTop - EPS then
      over = math.min(gone, car, smoothstep(C.Vanish[1], C.Vanish[2], t))
    end
    if #K.halo > 0 then
      pieces(K.halo, over * C.Crest.Glow.Alpha)
    end
    if #K.shine > 0 then
      pieces(K.shine, over * C.Crest.Shine.Alpha)
    end
  end
  if #self.wings > 0 then
    local f, wa = self:wingAt(t)
    local alpha = math.min(wa, car)
    local E = self.wingE
    for _, w in ipairs(self.wings) do
      local root, tip = self.cx + w.side * E, self.cx + w.side * E * (1 - f)
      for n, st in ipairs(w.strips) do
        local x0, x1 = lerp(root, tip, (n - 1) / zephyr.WING_STRIPS), lerp(root, tip, n / zephyr.WING_STRIPS)
        local u0, u1 = (n - 1) / zephyr.WING_STRIPS, n / zephyr.WING_STRIPS
        -- (left to right on the unmirrored sheet: the right wing's root on its right, its art turned over)
        local l, r, ul, ur = x0, x1, u0, u1
        if w.side > 0 then l, r, ul, ur = x1, x0, u1, u0 end
        if math.abs(x1 - x0) <= EPS then
          st.texture:Hide()
        else
          put(st.texture, st.color, see({ x = l, y = self.wingT, u = ul, v = 0 }, w.side),
            see({ x = l, y = self.wingB, u = ul, v = 1 }, w.side), see({ x = r, y = self.wingT, u = ur, v = 0 }, w.side),
            see({ x = r, y = self.wingB, u = ur, v = 1 }, w.side), alpha)
        end
      end
    end
  end
  local sbox = self:roomBox(true)
  if self.beam then
    local B = self.beam
    local g, ba = self:beamAt(t)
    local top = self.yb + self.roomH * g
    if ba <= 0 or not self:rect(B.texture, self.axis - B.w / 2, self.axis + B.w / 2, self.yb, top, 0, 1, 0, 1, sbox,
      true) then
      B.texture:Hide()
    else
      tint(B.texture, B.color, ba * strength)
    end
  end
  for _, list in ipairs({ self.streaks, self.motes }) do
    for _, p in ipairs(list) do
      local y, pa = self:streamAt(p, t)
      local u0, u1 = 0, 1
      if p.side > 0 then u0, u1 = 1, 0 end
      if pa <= 0 or not self:rect(p.texture, p.x - p.hw, p.x + p.hw, y - p.hh, y + p.hh, u0, u1, 0, 1, sbox, true) then
        p.texture:Hide()
      else
        tint(p.texture, p.color, pa * strength)
      end
    end
  end
  for _, p in ipairs(self.feathers) do
    local x, y, ang, fa = self:featherAt(p, t)
    if fa <= 0 then
      p.texture:Hide()
    else
      local u0, u1 = 0, 1
      if p.side > 0 then u0, u1 = 1, 0 end
      self:turned(p.texture, x, y, p.hx, p.hy, ang, u0, u1)
      tint(p.texture, p.color, fa * strength)
    end
  end
end

-- ===== Both =====

-- sizes returns, for the frame tests, every part that grows, travels or turns: its size now and its whole.
function runProto:sizes(t)
  local out = {}
  if self.phase == "Open" then
    if self.cloud then
      local e = self:cloudAt(t)
      out.clouds = { e, 1 }
      out.cloudsThin = { e * (self.cloud.D + self.cloud.gather), math.max(self.cloud.D + self.cloud.gather, EPS) }
    end
    if self.lattice then out.descent = { (self:descentAt(t)), math.max(self.drop, EPS) } end
    for i, sg in ipairs(self.sigils) do
      local _, _, e = self:sigilAt(sg, t)
      out["sigil" .. i] = { e, 1 }
      local ring, _, gh = self:lockAt(sg, t)
      out["ring" .. i] = { ring, sg.size / 2 * zephyr.RING_TO }
      out["glint" .. i] = { gh, math.max(sg.glintHalf, EPS) }
    end
    if self.crest then
      out.crest = { (self:crestAt(t)), math.max(self.crest.rise, EPS) }
      out.spark = { (self:sparkAt(t)), math.max(self.crest.sparkHalf, EPS) }
    end
  elseif self.sheet then
    out.fold = { self:foldAt(t), math.max(self.angle, EPS) }
    if #self.wings > 0 then out.wings = { (self:wingAt(t)), 1 } end
    out.ascend = { (self:ascendAt(t)), math.max(self.dist, EPS) }
    if self.beam then out.beam = { (self:beamAt(t)), 1 } end
    for i, p in ipairs(self.streaks) do out["streak" .. i] = { (self:streamAt(p, t)), math.max(p.rise * p.life, EPS) } end
    for i, p in ipairs(self.motes) do out["mote" .. i] = { (self:streamAt(p, t)), math.max(p.rise * p.life, EPS) } end
    for i, p in ipairs(self.feathers) do
      local _, y, ang = self:featherAt(p, t)
      out["feather" .. i] = { y, math.max(p.fall * p.life, EPS) }
      out["featherTurn" .. i] = { ang, math.max(p.sway, EPS) }
    end
  end
  return out
end

-- bound returns when the run's last part will have gone at the latest, from its numbers alone (and, once begun, its
-- own streaks, motes and feathers' births and lives).
function runProto:bound()
  local O = self.timing
  local last = self.part
  if self.phase == "Open" then
    if O.Away ~= nil and (O.Descent ~= nil or O.Clouds ~= nil) then last = math.max(last, O.Away[2]) end
    if O.Clouds ~= nil then last = math.max(last, O.Clouds.Time[2]) end
    if O.Descent ~= nil then
      if O.Crest ~= nil then last = math.max(last, O.Crest.Time[2] + zephyr.SPARK_LIFE) end
      if O.Chrome ~= nil and O.Ley ~= nil then last = math.max(last, O.Ley.Time[2]) end
      if O.Chrome ~= nil and O.Sigils ~= nil then last = math.max(last, O.Sigils.Time[2] + lifeMost(O.Sigils.Life)) end
    end
    return last
  end
  if O.Sheet ~= nil and O.Ascend ~= nil then
    last = math.max(last, O.Ascend.Time[2])
    if O.Beam ~= nil then last = math.max(last, O.Beam.Time[2]) end
    for _, p in ipairs({ { O.Streaks, self.streaks }, { O.Motes, self.motes },
      { O.Fold and O.Wings and O.Feathers, self.feathers } }) do
      if p[1] then
        if self.begun then
          for _, q in ipairs(p[2]) do last = math.max(last, q.born + q.life) end
        else
          last = math.max(last, p[1].Time[2])
        end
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
  zephyr.living[self] = true
  local driver = zephyr:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      zephyr:Step(elapsed)
    end)
  end
end

function zephyr:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

zephyr.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = zephyr.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function zephyr:Step(elapsed)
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
  zephyr.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(zephyr.pool, t)
  end
  self.taken, self.clouds, self.cells, self.sigils, self.ley, self.wings, self.studs = {}, {}, {}, {}, {}, {}, {}
  self.streaks, self.feathers, self.motes = {}, {}, {}
  self.frame, self.crest, self.sheet, self.beam, self.cloud, self.lattice = nil, nil, nil, nil, nil, nil
  self.own, self.lum = {}, {}
end

zephyr:Init()
