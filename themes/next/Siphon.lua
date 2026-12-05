local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no siphon then, and HeraldHooks, finding no engine, leaves every panel
-- alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Siphon opens a Next panel as a point of violet light kindles at the body's bottom middle and splits into two
-- glowing ley-line tracers that run round the window's outline in opposite ways and meet at its top middle in a flare
-- where the crescent-and-lily sigil blooms, ley veins sweeping down across the body from there and the body's own art
-- filling in from the traced lines inward; and closes it as an arcwine goblet rises on the body's bottom middle, the
-- body's cells are siphoned into it in a swirling vortex, stretching and tinting to wine, a glowing ribbon of arcwine
-- pouring into its mouth and the wine rising with each arrival, and full, the goblet glows, a gleam runs round its rim,
-- sparkles rise and it fades into motes (Panel.Siphon; the Races - Nightborne theme).
-- The sibling of Herald.lua ... Jackpot.lua: the same contract, driven by HeraldHooks, the same means (pooled 1 x 1
-- quads on its own layer, DIALOG level 51, over every panel, their corners moved with SetVertexOffset; the calls
-- Jackpot makes: style:TexturePath and style:RGBA (BetterBags next/style.lua: RGBA at line 172, TexturePath at 202),
-- SetTexture with both wrap modes (CLAMP and REPEAT, the client's WRAPMODE values, Blizzard_SharedXML/UI.xsd),
-- SetBlendMode, SetVertexColor, SetVertexOffset, SetTexCoord's eight numbers, SetDrawLayer, SetSnapToPixelGrid and
-- SetTexelSnappingBias; the body's rect only through panel:BodyRect(), its side through panel.side). It uses no
-- gradient: nothing is cut, every moving thing's path ends inside the body grown by Margin.
--
-- Art is drawn for a panel on the right of the screen; on a panel on the left everything is mirrored about the middle of
-- the body, the art of what tiles the body kept the right way round.
-- The body's art tiles from where the panel's own fill starts (its top left, panel:FillRect(): past a docked body's
-- screen edge), else the body's, as the fill tiles it, so the pieces hand over to the panel with no jump on the bank.
--
-- Every fade is by time (at least FADE_TIME, over several frames at 30 a second: the Tauren reviews), never from
-- nothing to full in a frame; where two fades meet the gentler is taken (their least), never their product. Everything
-- travelling (a tracer's head, a vein's tip, a siphoned cell, a mote) is bounded in its whole speed, across and down
-- together, by TRAVEL_SPEED (scaled): the tracing and a cell's flight are drawn out when they would be faster (and
-- everything after them with them), a vein's tip and a mote thrown slower. Nothing is cut at the body grown by Margin: a
-- mote's path ends where it would leave it and it fades evenly by time over FADE_TIME before then (the Troll frog's
-- rule); a siphoned cell's path is held inside it by construction and ends at the goblet's mouth, fading evenly over the
-- FADE_TIME before. A body of nothing draws nothing out of it and divides by nothing.
--
-- Opening (Unfold):
--   The spark (Spark): Texture (a soft four-point star), Size across, at the body's bottom middle (on the tracers' way,
--     below), swelling from SPARK_FROM of its size to all of it over Time and turning slowly, in over FADE_TIME from
--     Time's start and out over FADE_TIME from its end.
--   The tracers (Lines): two, one each way, from the body's bottom middle along its outline (along the bottom, up each
--     side, along the top), meeting at the top middle at Time's end. The way is the body's outline, held in by what of
--     the head (HeadSize across, HEAD_SIZE unset, turned) and the line (Width) would leave the body grown by Margin (on
--     a body too small for that, the line and head drawn no larger than the room left). The
--     head goes p(u) = (1 - LINE_EASE) u + LINE_EASE smoothstep(u) of the half perimeter u of the way through Time:
--     setting off at half speed, speeding up, easing in to meet; drawn out when its fastest (1 + LINE_EASE / 2 times
--     the mean) would pass TRAVEL_SPEED, and everything after the meeting with it (the run's delay). Each head (Head,
--     ADD) turns HEAD_SPIN a second, in over FADE_TIME from Time's start and out over FADE_TIME from the meeting. Behind
--     it its traced way: on each edge a quad stretched along it (Texture, ADD, bright at its art's right end), its far
--     end at the head, reaching past a corner it has turned by up to half its width (so the corner is filled, growing
--     out of nothing); the art's u from 1 at the head down to TRAIL_FLOOR Trail of the half perimeter behind it and
--     TRAIL_FLOOR all the way back from there (so the outline stays drawn). From the meeting over SETTLE the whole
--     outline settles to TRAIL_FLOOR at Glow of its strength, breathing (BREATH deep, BREATH_RATE a second), and fades
--     out from half way through Away to FADE_TIME after its end: the outline last.
--   The flare (Flare): at the convergence (Texture, ADD) swelling from FLARE_FROM of Size to all of it over Time, turning
--     slowly, in over FADE_TIME from Time's start (the meeting, drawn out with it) and out over FADE_TIME from Time's end
--     less FADE_TIME (no sooner than it is in); the sigil (Sigil, ADD, in SigilColor) SIGIL_SHARE of Size across,
--     SIGIL_DROP of its size below the convergence, blooming in over SIGIL_IN of Time (at least FADE_TIME) and out over
--     SIGIL_OUT from Time's end.
--   The veins (Veins): Count curves fanning down across the body from the convergence like a leaf's veins (a quadratic
--     curve each, VEIN_SEGS pieces, ending VEIN_REACH of the body's height down, the middle ones longest, held inside the
--     body by what of its Width would leave the body grown by Margin), each traced head first from Time's start
--     (later by up to VEIN_STAGGER of Time) to its end (outQuad; drawn
--     out where its tip would pass TRAVEL_SPEED), its art bright at the tip, settling to TRAIL_FLOOR over SETTLE once
--     traced; in over FADE_TIME and out over VEIN_FADE from Time's end.
--   The fill (Fill): the body's own art (Texture, where it lies at rest, Tile: the body art's file size, as the panel's
--     fill tiles it) as a grid of cells about Cell across (at most FILL_CELLS, larger when needed; one for a body of
--     nothing) that tile the body exactly. Each comes in over FILL_IN (at least FADE_TIME) from Tint to its Color, from
--     the later of when the traced line nearest it (the outline's or a vein's) was traced and FILL_SHAPE of its distance
--     from those lines through Time, never past Time's end less FILL_IN; out over Away.
--   The motes (Motes): two thirds shed from the tracer heads as they go (toward the body's middle, give or take), a third
--     burst from the flare; each Size across, in a colour of Colors, drifting at Drift and slowing to a stop over its
--     Life (its way p0 + v Life (x - x^2 / 2), x its share of its life), turning, in over FADE_TIME and out over the
--     FADE_TIME before its path ends where it would leave the body grown by Margin (thrown slower where that would come
--     within 2 FADE_TIME).
--   The panel shows under it over Reveal.
--
-- Closing (Raise; the panel fades over Vanish and hides at Hide):
--   The body (Body): its own art (Tile) over In (linear, at least FADE_TIME: it covers the panel's items), where it lies,
--     as a lattice of cells about Cell across (at most MAX_CELLS, larger when needed; one for a body of nothing), their
--     inner corners moved up to Jitter of a cell (those on an edge only along it), so they tile the body exactly.
--   The goblet (Goblet): Texture (a goblet facing the viewer on a canvas GOBLET_ASPECT as wide as tall: its Mouth, the
--     bowl's rim, { left, top, right } shares; its Bowl's inside { top, bottom } down; its Foot down), Size tall, at most
--     MaxShare (GOBLET_SHARE unset; at most 1, so the body holds it) of the body's least side; standing
--     on the body's bottom middle (raised where Margin cannot hold what is under its foot), rising GOBLET_RISE of its
--     height into place over In (smoothstep) and fading in over it; its glow (Glow, ADD, in GlowColor) breathing at
--     GLOW_BASE. Over Out (shifted by the run's delay) it shrinks by OUT_SHRINK about its foot and fades.
--   The siphon (Siphon): the cells leave in turn over Time along a whirlpool's arm (SWEEP turns round the mouth from
--     the top the way they swirl, from the farthest in to the nearest; the bag drains in a spiral): each travels
--     SIPHON_TRAVEL of Time (longer where it would pass TRAVEL_SPEED), its middle going round the goblet's axis into the
--     mouth: x = (1 - SIPHON_EASE) tau + SIPHON_EASE tau^2 of the way, across Mx + R (1 - x) cos(th), down
--     My + dy (1 - x) + tilt R (1 - x) sin(th), th turning Turns about the axis as x^2 (faster as it nears), R its
--     distance across from the axis (no more than the room on the far side), tilt TILT at most and no more than keeps it
--     inside the body grown by Margin: a funnel seen a little from above. Its corners shrink to SHRINK about its middle,
--     turn CELL_TURN of the swirl and stretch along its way to Stretch; it tints from its Color to Tint, and fades evenly
--     over the FADE_TIME before it reaches the mouth (never cut, never unseen before). Once it has left it is drawn
--     over the cells still lying and behind the goblet's glass, and its wisp (Wisp, ADD, in Tint), WISP_SCALE of it
--     about its middle, comes up to WISP of its strength as it flies (as sqrt of how far), never stronger than it, over
--     everything: the vortex glows. Every part after the siphon is drawn out with its last arrival (the run's delay).
--   The stream (Stream): a glowing ribbon (Texture, ADD, loaded REPEAT down it, its art flowing STREAM_FLOW a second)
--     Width wide (narrowing to STREAM_TAPER of it) from STREAM_LONG of the goblet's height above its mouth down to the
--     wine, swaying a little, in over FADE_TIME from Time's start and out over FADE_TIME from its end.
--   The wine (Wine): its art (Texture, on the goblet's canvas) shown from the bowl's bottom up to its level by texture
--     coordinates; the level the share of cells arrived (each counted in as it fades into the mouth), from the bowl's
--     bottom to Full (WINE_FULL unset): never back, full once the last has arrived. Its surface tilts as it sloshes after
--     each arrival (SLOSH of the bowl's half width, SLOSH_RATE a second, dying over SLOSH_TIME; the level never moves
--     with it), the meniscus (Meniscus,
--     ADD, in MeniscusColor) on it as wide as the bowl there (a half ellipse under the rim), in over FADE_TIME as the
--     first cell arrives (its art's ellipse MENISCUS_SPAN of it across). Behind the goblet's glass; drawn in its own
--     colours (Color White).
--   The glow (Glow): from Time's start the goblet's glow rises from GLOW_BASE to full over half of Time (at least
--     FADE_TIME), shimmering by Shimmer (SHIMMER_RATE a second); a gleam (Gleam, ADD, in GleamColor, GLEAM_SHARE of the
--     mouth across) runs along the rim from left to right over GLEAM_TIME of Time (at least 2 FADE_TIME), in and out over
--     FADE_TIME. Each no stronger than the goblet (the gentler fade).
--   The motes (Motes): a third shimmering up about the goblet as it rises in, a third sparkling in the vortex above the
--     mouth as the siphon runs, a third rising from the rim from the glow to the goblet's end (Rise a second); each as
--     the open's.
--
-- A run keeps the theme's spec, its art and its colors as it began; the close draws at the panel's strength as it began.
-- ClearTime(phase, panel) is an upper bound on when the phase's last part has gone for that panel's body (see it below);
-- a run lingers until its own clear time (run.clear), which also covers whatever a speed bound drew out.
local siphon = {}
ns.Siphon = siphon
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, siphon)

siphon.Random = math.random
siphon.BUDGET = 0.95
-- A window a part lights or moves over is at least this long (shorter, it went from nothing to full in one frame).
siphon.MIN_SPAN = 0.03
-- Every fade by time takes at least this long: linear, under 0.3 of a part's strength a frame at 30 frames a second.
siphon.FADE_TIME = 0.12
-- The panel's own alpha (Draw's return, which HeraldHooks gives the panel) comes and goes by smoothstep over Reveal and
-- Vanish, at least this long: smoothstep's steepest is 1.5 a span, 0.333 of it a frame at 30 a second.
siphon.PANEL_FADE = 0.15
-- Anything travelling, across and down together, at most this many units a second (scaled).
siphon.TRAVEL_SPEED = 5000
siphon.MAX_MOTES = 40
siphon.MAX_VEINS = 8
-- What a run takes, worst case, for any data Check takes (bug review 1 and 2): the close, two for each of at most
-- MAX_CELLS cells (it and its wisp), CLOSE_PARTS for the goblet (it, its glow, the wine, the meniscus, the stream, the
-- gleam) and MAX_MOTES motes, 2 x 56 + 6 + 40 = 158, under Tauren's 164; the open, OPEN_PARTS (the spark, two heads and
-- their six line quads each, the flare, the sigil), at most FILL_CELLS fill cells, and VEIN_SEGS quads a vein and the
-- motes together at most OPEN_EXTRA (Check), 17 + 36 + 46 = 99, under 100.
siphon.MAX_CELLS = 56
siphon.FILL_CELLS = 36
siphon.CLOSE_PARTS = 6
siphon.OPEN_PARTS = 17
siphon.OPEN_EXTRA = 46
-- The least Bag Scale BetterBags allows (its slider, config/catalog.lua: min = 50): ClearTime with no body assumes it.
siphon.LEAST_SCALE = 0.5
-- The spark.
siphon.SPARK_FROM = 0.35
siphon.SPARK_SPIN = 2
-- The tracers.
siphon.LINE_EASE = 0.6
siphon.HEAD_SIZE = 30
siphon.HEAD_SPIN = 3
siphon.TRAIL_FLOOR = 0.7
siphon.SETTLE = 0.2
siphon.BREATH = 0.25
siphon.BREATH_RATE = 1.1
-- The flare and sigil.
siphon.FLARE_FROM = 0.4
siphon.FLARE_SPIN = 0.6
siphon.SIGIL_SHARE = 0.7
siphon.SIGIL_DROP = 0.5
siphon.SIGIL_IN = 0.35
siphon.SIGIL_OUT = 0.25
-- The veins.
siphon.VEIN_SEGS = 3
siphon.VEIN_SPREAD = 0.85
siphon.VEIN_REACH = { 0.5, 0.82 }
siphon.VEIN_STAGGER = 0.25
siphon.VEIN_FADE = 0.2
-- The fill.
siphon.FILL_IN = 0.14
siphon.FILL_SHAPE = 0.8
-- The goblet.
siphon.GOBLET_ASPECT = 0.5
siphon.GOBLET_SHARE = 0.5
siphon.GOBLET_RISE = 0.08
siphon.OUT_SHRINK = 0.15
siphon.GLOW_BASE = 0.45
-- The siphon.
siphon.SIPHON_TRAVEL = 0.5
siphon.SIPHON_EASE = 0.25
siphon.SHRINK = 0.12
siphon.TILT = 0.5
siphon.CELL_TURN = 0.3
-- The cells leave along a whirlpool's arm: SWEEP turns round the mouth from the farthest in to the nearest.
siphon.SWEEP = 1.5
-- A flying cell's wisp: WISP_SCALE of the cell about its middle, coming up to WISP of its strength as it flies.
siphon.WISP_SCALE = 1.7
siphon.WISP = 0.8
-- The stream and the wine.
siphon.STREAM_LONG = 1.1
siphon.STREAM_TAPER = 0.6
siphon.STREAM_FLOW = 1.5
siphon.STREAM_SWAY = 1.2
siphon.WINE_FULL = 0.12
siphon.SLOSH = 0.08
siphon.SLOSH_RATE = 2.2
siphon.SLOSH_TIME = 0.3
siphon.MENISCUS_SPAN = 118 / 128
-- The glow.
siphon.SHIMMER_RATE = 2
siphon.GLEAM_SHARE = 0.45
siphon.GLEAM_TIME = 0.7
siphon.RIM_SAG = 0.015

siphon.KEYS = { Open = true, Close = true }
siphon.OPEN_KEYS = { Reveal = true, Away = true, Margin = true, Spark = true, Lines = true, Flare = true, Veins = true,
  Fill = true, Motes = true }
siphon.SPARK_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Time = true }
siphon.LINES_KEYS = { Texture = true, Head = true, Color = true, Alpha = true, BlendMode = true, Width = true,
  Trail = true, Time = true, Glow = true, HeadSize = true }
siphon.FLARE_KEYS = { Texture = true, Sigil = true, Color = true, SigilColor = true, Alpha = true, BlendMode = true,
  Size = true, Time = true }
siphon.VEINS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Width = true,
  Time = true }
siphon.FILL_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, Cell = true, Time = true,
  Tint = true }
siphon.MOTES_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Life = true, Drift = true }
siphon.CLOSE_KEYS = { Hide = true, Vanish = true, Margin = true, Body = true, Goblet = true, Siphon = true, Wine = true,
  Stream = true, Glow = true, Motes = true }
siphon.BODY_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, In = true, Cell = true,
  Jitter = true }
siphon.GOBLET_KEYS = { Texture = true, Glow = true, Color = true, GlowColor = true, Alpha = true, BlendMode = true,
  Size = true, MaxShare = true, Mouth = true, Bowl = true, Foot = true, In = true, Out = true }
siphon.SIPHON_KEYS = { Time = true, Turns = true, Stretch = true, Tint = true, Wisp = true }
siphon.STREAM_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Width = true, Time = true }
siphon.WINE_KEYS = { Texture = true, Meniscus = true, Color = true, MeniscusColor = true, Alpha = true,
  BlendMode = true, Full = true }
siphon.GLOW_KEYS = { Time = true, Shimmer = true, Gleam = true, GleamColor = true, Alpha = true }
siphon.CLOSE_MOTES_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Life = true, Rise = true }

local N, SIZE, WINDOW, NAMES = "number", "size", "window", "names"
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Spark = "Open.Spark", Lines = "Open.Lines", Flare = "Open.Flare",
    Veins = "Open.Veins", Fill = "Open.Fill", Motes = "Open.Motes" },
    kinds = { Reveal = WINDOW, Away = WINDOW, Margin = "nonnegative?" } },
  ["Open.Spark"] = { keys = "SPARK_KEYS", kinds = { Texture = "texture", Alpha = N, Size = "positive", Time = WINDOW } },
  ["Open.Lines"] = { keys = "LINES_KEYS", kinds = { Texture = "texture", Head = "texture", Alpha = N,
    Width = "positive", Trail = "most?", Time = WINDOW, Glow = "place?", HeadSize = "positive?" } },
  ["Open.Flare"] = { keys = "FLARE_KEYS", kinds = { Texture = "texture", Sigil = "texture", Alpha = N,
    Size = "positive", Time = WINDOW } },
  ["Open.Veins"] = { keys = "VEINS_KEYS", kinds = { Texture = "texture", Alpha = N, Count = "count",
    Width = "positive", Time = WINDOW } },
  ["Open.Fill"] = { keys = "FILL_KEYS", kinds = { Texture = "texture", Alpha = N, Tile = "positive?",
    Cell = "positive", Time = WINDOW } },
  ["Open.Motes"] = { keys = "MOTES_KEYS", kinds = { Texture = "texture", Colors = NAMES, Alpha = N, Count = "count",
    Size = SIZE, Life = "life", Drift = "nonnegative?" } },
  Close = { keys = "CLOSE_KEYS", parts = { Body = "Close.Body", Goblet = "Close.Goblet", Siphon = "Close.Siphon",
    Wine = "Close.Wine", Stream = "Close.Stream", Glow = "Close.Glow", Motes = "Close.Motes" },
    kinds = { Hide = N, Vanish = WINDOW, Margin = "nonnegative?" } },
  ["Close.Body"] = { keys = "BODY_KEYS", kinds = { Texture = "texture", Alpha = N, Tile = "positive?", In = WINDOW,
    Cell = "positive", Jitter = "jitter?" } },
  ["Close.Goblet"] = { keys = "GOBLET_KEYS", kinds = { Texture = "texture", Glow = "texture", Alpha = N,
    Size = "positive", MaxShare = "most?", Mouth = "mouth", Bowl = "bowl", Foot = "place?", In = WINDOW,
    Out = WINDOW } },
  ["Close.Siphon"] = { keys = "SIPHON_KEYS", kinds = { Time = WINDOW, Turns = "nonnegative?", Stretch = "stretch?",
    Wisp = "texture?" } },
  ["Close.Stream"] = { keys = "STREAM_KEYS", kinds = { Texture = "texture", Alpha = N, Width = "positive",
    Time = WINDOW } },
  ["Close.Wine"] = { keys = "WINE_KEYS", kinds = { Texture = "texture", Meniscus = "texture", Alpha = N,
    Full = "place?" } },
  ["Close.Glow"] = { keys = "GLOW_KEYS", kinds = { Time = WINDOW, Shimmer = "share?", Gleam = "texture?", Alpha = N } },
  ["Close.Motes"] = { keys = "CLOSE_MOTES_KEYS", kinds = { Texture = "texture", Colors = NAMES, Alpha = N,
    Count = "count", Size = SIZE, Life = "life", Rise = "number?" } },
}

local function add(list, path, needs)
  for _, need in ipairs(needs) do
    table.insert(list, { path .. "." .. need[1], need[2] })
  end
end

local NEEDS = { { "Open.Reveal", WINDOW }, { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW } }
add(NEEDS, "Open.Spark", { { "Texture", "texture" }, { "Size", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Open.Lines", { { "Texture", "texture" }, { "Head", "texture" }, { "Width", "positive" },
  { "Time", WINDOW } })
add(NEEDS, "Open.Flare", { { "Texture", "texture" }, { "Sigil", "texture" }, { "Size", "positive" },
  { "Time", WINDOW } })
add(NEEDS, "Open.Veins", { { "Texture", "texture" }, { "Count", "count" }, { "Width", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Open.Fill", { { "Texture", "texture" }, { "Cell", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Open.Motes", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE }, { "Life", "life" } })
add(NEEDS, "Close.Body", { { "Texture", "texture" }, { "In", WINDOW }, { "Cell", "positive" } })
add(NEEDS, "Close.Goblet", { { "Texture", "texture" }, { "Glow", "texture" }, { "Size", "positive" },
  { "Mouth", "mouth" }, { "Bowl", "bowl" }, { "In", WINDOW }, { "Out", WINDOW } })
add(NEEDS, "Close.Siphon", { { "Time", WINDOW } })
add(NEEDS, "Close.Stream", { { "Texture", "texture" }, { "Width", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Close.Wine", { { "Texture", "texture" }, { "Meniscus", "texture" } })
add(NEEDS, "Close.Glow", { { "Time", WINDOW } })
add(NEEDS, "Close.Motes", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE }, { "Life", "life" } })

local MESSAGES = {
  [N] = "a number",
  [SIZE] = "two numbers more than nothing, the first no larger",
  [WINDOW] = "two numbers from 0, the first earlier",
  [NAMES] = "palette names",
  mouth = "three shares (left, top, right of its canvas), each from 0 to 1, the left smaller",
  bowl = "two shares (top, bottom of its canvas), each from 0 to 1, the first smaller",
  ["share?"] = "a share from 0, below 1",
  ["jitter?"] = "a share from 0, below a half",
  ["place?"] = "a share from 0 to 1",
  ["most?"] = "a share more than nothing, at most 1",
  ["stretch?"] = "at least 1",
  count = "a whole number from 0",
  positive = "more than nothing",
  ["positive?"] = "more than nothing",
  ["nonnegative?"] = "no less than nothing",
  ["number?"] = "a number",
  life = "more than nothing, or two numbers more than nothing, the first no larger",
  texture = "a texture",
  ["texture?"] = "a texture",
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
  if kind == N then
    return type(v) == "number"
  elseif kind == SIZE then
    return two and v[1] > 0 and v[1] <= v[2]
  elseif kind == WINDOW then
    return two and v[1] >= 0 and v[1] < v[2]
  elseif kind == "mouth" then
    return type(v) == "table" and unit(v[1]) and unit(v[2]) and unit(v[3]) and v[1] < v[3]
  elseif kind == "bowl" then
    return type(v) == "table" and unit(v[1]) and unit(v[2]) and v[1] < v[2]
  elseif kind == "life" then
    return (type(v) == "number" and v > 0) or (two and v[1] > 0 and v[1] <= v[2])
  elseif kind == "share?" then
    return v == nil or (type(v) == "number" and v >= 0 and v < 1)
  elseif kind == "jitter?" then
    return v == nil or (type(v) == "number" and v >= 0 and v < 0.5)
  elseif kind == "place?" then
    return v == nil or unit(v)
  elseif kind == "most?" then
    return v == nil or (type(v) == "number" and v > 0 and v <= 1)
  elseif kind == "stretch?" then
    return v == nil or (type(v) == "number" and v >= 1)
  elseif kind == "count" then
    return count(v)
  elseif kind == "positive" then
    return type(v) == "number" and v > 0
  elseif kind == "positive?" then
    return v == nil or (type(v) == "number" and v > 0)
  elseif kind == "nonnegative?" then
    return v == nil or (type(v) == "number" and v >= 0)
  elseif kind == "number?" then
    return v == nil or type(v) == "number"
  elseif kind == "texture" then
    -- A Textures name or a file by path or ID: a part with none would draw nothing, silently.
    return type(v) == "string" or type(v) == "number"
  elseif kind == "texture?" then
    return v == nil or type(v) == "string" or type(v) == "number"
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
-- every one its theme lacks).
local ART_KEYS = { "Texture", "Head", "Sigil", "Glow", "Meniscus", "Gleam", "Wisp" }
local COLOR_KEYS = { "Color", "SigilColor", "GlowColor", "MeniscusColor", "GleamColor", "Tint" }

-- Check returns what a Panel.Siphon gets wrong, each as "Panel.Siphon.<path>: problem" (unknown keys, non-tables, kinds,
-- what a run needs, parts without what they belong to, art and colours its theme lacks; the open's Reveal by BUDGET and
-- at least PANEL_FADE, Away from Reveal's end and at least FADE_TIME, the lines from the spark's start, the flare and
-- veins from the lines' end, the fill from the lines' start, in by Reveal's start and at least FILL_IN; the close's
-- Vanish by Hide and at least PANEL_FADE, the body up by Vanish's start over at least FADE_TIME, the goblet in by the
-- siphon's start over at least FADE_TIME and out over at least FADE_TIME from the glow's end, the siphon from Vanish's
-- end and long enough that each cell travels 2 FADE_TIME, the stream from its start, the glow from its end, the wine's
-- full line inside the bowl and the bowl under the mouth; the caps; MIN_SPAN for every window a part lights or moves
-- over; lives of 2 FADE_TIME); empty for one with nothing wrong. Bad data is refused here rather than drawn some way:
-- the hooks turn themselves off for the session on any failure in a run. Names are read against theme's Palette and
-- Textures (the theme in use, NextStyle's, when none is given); a file by path or ID, or a colour given outright, is
-- what it is.
---@param spec table
---@param theme? table
---@return string[]
function siphon:Check(spec, theme)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Siphon." .. path .. ": " .. text)
    named[path] = true
  end
  -- Names are read as the runtime reads them. style.Theme is already resolved; a theme given as written inherits what
  -- it does not set from its Parent, else Default (BetterBags: sonata/resolve.lua resolve:Chain, "a theme without a
  -- Parent inherits from base"; sonata/next.lua BASE = "Default", sonataNext:Resolve), so a name it lacks is looked up
  -- there too.
  local names = theme or style.Theme or {}
  local palette, textures = names.Palette or {}, names.Textures or {}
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
      palette, textures = over(palette, base.Palette or {}), over(textures, base.Textures or {})
    end
  end
  local function walk(node, path)
    local P = PARTS[path]
    local keys = self[P.keys]
    for k, v in pairs(node) do
      local here = path == "" and tostring(k) or path .. "." .. tostring(k)
      local kind = P.kinds and P.kinds[k]
      if not keys[k] then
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
        local v = node[k]
        if keys[k] and type(v) == "string" and textures[v] == nil and not v:find("[\\/]") then
          problem(path .. "." .. k, "no texture named " .. v)
        end
      end
      for _, k in ipairs(COLOR_KEYS) do
        local v = node[k]
        if keys[k] and type(v) == "string" and palette[v] == nil then
          problem(path .. "." .. k, "no color named " .. v)
        end
      end
      if keys.Colors and type(node.Colors) == "table" then
        for _, v in ipairs(node.Colors) do
          if type(v) == "string" and palette[v] == nil then
            problem(path .. ".Colors", "no color named " .. v)
          end
        end
      end
    end
  end
  if type(spec) ~= "table" then
    return { "Panel.Siphon: a table" }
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
  local function before(a, b)
    return a ~= nil and b ~= nil and a < b - EPS
  end
  local FT = self.FADE_TIME

  local O = part(spec, "Open")
  local reveal = O and win(O, "Reveal")
  if reveal and reveal[2] > self.BUDGET then
    problem("Open.Reveal", "ends by " .. self.BUDGET .. ", the second a bank waits for its panel")
  end
  local Sk, Ln, Fl, Vn, Fi, Mo = part(O, "Spark"), part(O, "Lines"), part(O, "Flare"), part(O, "Veins"),
    part(O, "Fill"), part(O, "Motes")
  if Ln and not named["Open.Away"] and not fits(WINDOW, O.Away) then
    problem("Open.Away", MESSAGES[WINDOW])
  end
  needs(O, "Lines", "Spark", "Open.Lines", "they split from the spark")
  needs(O, "Flare", "Lines", "Open.Flare", "it bursts where they meet")
  needs(O, "Veins", "Flare", "Open.Veins", "they sweep down from the convergence")
  needs(O, "Fill", "Lines", "Open.Fill", "it fills in from the traced lines")
  needs(O, "Motes", "Lines", "Open.Motes", "the tracers shed them")
  local spark, lines, flare, veins, fill = win(Sk, "Time"), win(Ln, "Time"), win(Fl, "Time"), win(Vn, "Time"),
    win(Fi, "Time")
  long(Sk, "Time", "Open.Spark.Time")
  long(Ln, "Time", "Open.Lines.Time")
  long(Fl, "Time", "Open.Flare.Time")
  long(Vn, "Time", "Open.Veins.Time")
  if lines and spark and before(lines[1], spark[1]) then
    problem("Open.Lines.Time", "from the spark's start")
  end
  if flare and lines and before(flare[1], lines[2]) then
    problem("Open.Flare.Time", "from the lines' end")
  end
  if veins and lines and before(veins[1], lines[2]) then
    problem("Open.Veins.Time", "from the lines' end")
  end
  if fill then
    if lines and before(fill[1], lines[1]) then
      problem("Open.Fill.Time", "from the lines' start")
    end
    if reveal and before(reveal[1], fill[2]) then
      problem("Open.Fill.Time", "in by Reveal's start")
    end
    if span(fill) < self.FILL_IN - EPS then
      problem("Open.Fill.Time", "at least " .. self.FILL_IN .. " long")
    end
  end
  most(Vn, "Count", "Open.Veins.Count", self.MAX_VEINS)
  most(Mo, "Count", "Open.Motes.Count", self.MAX_MOTES)
  if ok(Mo, "Count", "count") and not named["Open.Motes.Count"] then
    local veinQuads = (Vn and Fl and ok(Vn, "Count", "count")) and self.VEIN_SEGS * Vn.Count or 0
    if veinQuads + Mo.Count > self.OPEN_EXTRA then
      problem("Open.Motes.Count", "at most " .. self.OPEN_EXTRA .. " with " .. self.VEIN_SEGS
        .. " a vein, veins and motes together")
    end
  end
  short(Mo, "Life", "Open.Motes.Life", 2 * FT)
  if reveal and fits(WINDOW, O.Away) and O.Away[1] < reveal[2] - EPS then
    problem("Open.Away", "from no earlier than Reveal's end")
  end
  -- The panel's title, buttons and items come out from under the fill over Away (Troll review 2).
  long(O, "Away", "Open.Away", FT)
  long(O, "Reveal", "Open.Reveal", self.PANEL_FADE)

  local C = part(spec, "Close")
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide + EPS then
    problem("Close.Vanish", "ends by Hide")
  end
  long(C, "Vanish", "Close.Vanish", self.PANEL_FADE)
  needs(C, "Body", "Siphon", "Close.Body", "it is siphoned away")
  needs(C, "Goblet", "Body", "Close.Goblet", "the body is drunk into it")
  needs(C, "Siphon", "Goblet", "Close.Siphon", "it draws the body into the goblet")
  needs(C, "Stream", "Siphon", "Close.Stream", "it pours as the siphon runs")
  needs(C, "Wine", "Siphon", "Close.Wine", "the siphon fills it")
  needs(C, "Glow", "Siphon", "Close.Glow", "the goblet glows once full")
  needs(C, "Motes", "Goblet", "Close.Motes", "they shimmer about the goblet")
  local Bd, Gb, Sp, St, Wn, Gl, Cm = part(C, "Body"), part(C, "Goblet"), part(C, "Siphon"), part(C, "Stream"),
    part(C, "Wine"), part(C, "Glow"), part(C, "Motes")
  local vanish = C and win(C, "Vanish")
  local sip, glow = win(Sp, "Time"), win(Gl, "Time")
  long(Bd, "In", "Close.Body.In", FT)
  if win(Bd, "In") and vanish and Bd.In[2] > vanish[1] + EPS then
    problem("Close.Body.In", "up by Vanish's start")
  end
  long(Gb, "In", "Close.Goblet.In", FT)
  long(Gb, "Out", "Close.Goblet.Out", FT)
  if win(Gb, "In") and sip and Gb.In[2] > sip[1] + EPS then
    problem("Close.Goblet.In", "in by the siphon's start")
  end
  if sip and vanish and before(sip[1], vanish[2]) then
    problem("Close.Siphon.Time", "from Vanish's end")
  end
  -- Each cell travels SIPHON_TRAVEL of it: at least 2 FADE_TIME, seen whole before it fades into the mouth.
  long(Sp, "Time", "Close.Siphon.Time", 2 * FT / self.SIPHON_TRAVEL)
  long(St, "Time", "Close.Stream.Time")
  long(Gl, "Time", "Close.Glow.Time")
  if win(St, "Time") and sip and before(St.Time[1], sip[1]) then
    problem("Close.Stream.Time", "from the siphon's start")
  end
  if glow and sip and before(glow[1], sip[2]) then
    problem("Close.Glow.Time", "from the siphon's end")
  end
  if win(Gb, "Out") and glow and before(Gb.Out[1], glow[2]) then
    problem("Close.Goblet.Out", "from the glow's end")
  elseif win(Gb, "Out") and sip and before(Gb.Out[1], sip[2]) then
    -- With a glow or without, the goblet stays until the siphon is done (bug review 3).
    problem("Close.Goblet.Out", "from the siphon's end")
  end
  if win(St, "Time") and win(Gb, "Out") and St.Time[2] > Gb.Out[1] + EPS then
    problem("Close.Stream.Time", "ends by the goblet's Out")
  end
  if Gb and fits("bowl", Gb.Bowl) and fits("mouth", Gb.Mouth) and Gb.Bowl[1] < Gb.Mouth[2] - EPS then
    problem("Close.Goblet.Bowl", "below its Mouth")
  end
  if Wn and Gb and fits("place?", Wn.Full) and fits("bowl", Gb.Bowl) then
    local full = Wn.Full or self.WINE_FULL
    if full < Gb.Bowl[1] - EPS or full >= Gb.Bowl[2] - EPS then
      problem("Close.Wine.Full", "inside the goblet's Bowl")
    end
  end
  most(Cm, "Count", "Close.Motes.Count", self.MAX_MOTES)
  short(Cm, "Life", "Close.Motes.Life", 2 * FT)
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4

---@class NextSiphonRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesSiphonRun')
end

function siphon:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function siphon:Spec()
  return style.Theme.Panel.Siphon or nil
end

function siphon:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function siphon:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

function siphon:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function siphon:OpenTime()
  return self:OpenLock()
end

function siphon:CloseTime()
  return self:Spec().Close.Hide
end

local newRun

-- ClearTime(phase, panel) is when the phase's last part has gone, for the panel's body: no run lingers past it (its
-- tracing and siphon drawn out as a run draws them, its motes living their longest). With no panel, for a body as tall
-- and as wide as UIParent (the most a panel's body can be), at full scale and at LEAST_SCALE.
function siphon:ClearTime(phase, panel)
  local S = self:Spec()
  if panel ~= nil then
    return newRun(S, phase, panel):bound()
  end
  local clear = 0
  for _, scale in ipairs({ 1, siphon.LEAST_SCALE }) do
    local body = { BodyRect = function()
      return 0, UIParent:GetHeight(), UIParent:GetHeight(), UIParent:GetWidth(), scale
    end }
    clear = math.max(clear, newRun(S, phase, body):bound())
  end
  return clear
end

function siphon:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(51)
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
  return range[1] + (range[2] - range[1]) * siphon.Random()
end

local function smoothstep(e0, e1, x)
  local t = clamp((x - e0) / (e1 - e0), 0, 1)
  return t * t * (3 - 2 * t)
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
  return L * (0.8 + 0.2 * siphon.Random())
end

-- take hands out a pooled texture with nothing left of its last run: no gradient (SetVertexColor replaces one, as the
-- client does: warcraft.wiki.gg Region:SetVertexColor; BetterBags' mock likewise), the whole of its art, its corners
-- where its rect puts them, hidden.
local function take(drawLayer, sublevel)
  local t = table.remove(siphon.pool)
  if t == nil then
    local layer = siphon:Layer()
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

function runProto:take(sublevel)
  local t = take("ARTWORK", sublevel)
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

-- Draw layers (ARTWORK sublevels), back to front.
local LAYERS = { fill = 0, vein = 1, line = 2, spark = 4, head = 5, flare = 5, sigil = 6, mote = 7,
  cell = 0, stream = 1, wine = 2, flying = 3, meniscus = 3, goblet = 4, glow = 5, wisp = 7, gleam = 7 }

-- newRun makes a run of a phase over a panel's body, nothing taken or drawn yet.
newRun = function(S, phase, panel)
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    bottom = top - height, right = left + width, margin = (S[phase].Margin or 0) * scale,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, elapsed = 0, delay = 0,
    tracers = {}, heads = {}, veins = {}, fill = {}, motes = {}, cells = {}, taken = {}, own = {},
    -- The panel's strength as it begins: a panel closed part shown is drawn away at that strength.
    strength = phase == "Close" and panel.frame and panel.frame:GetAlpha() or 1,
  }, { __index = runProto })
  -- Where the panel's own fill starts, the origin of its art's tiling (BetterBags next/panel.lua FillRect).
  if type(panel.FillRect) == "function" then
    local fl, ft = panel:FillRect()
    if type(fl) == "number" and type(ft) == "number" then
      run.fillLeft, run.fillTop = fl, ft
    end
  end
  run.clear = run.part
  run.xl, run.xr = left - run.margin, left + width + run.margin
  run.yb, run.yt = top - height - run.margin, top + run.margin
  run.least = math.max(0, math.min(width, height))
  run.most = siphon.TRAVEL_SPEED * scale
  run.room = math.max(0, math.min(run.xr - run.xl, run.yt - run.yb))
  return run
end

function siphon:Begin(panel, phase)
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
-- body's, so a mirrored panel's art is the right way round and the pieces hand over to the fill seamlessly. A body
-- of nothing takes a share of 0.
function runProto:art(x, y, tile)
  local fl, ft = self.fillLeft or self.bodyLeft, self.fillTop or self.bodyTop
  local fromLeft = (self.mirrored and 2 * self.axis - x or x) - fl
  local across, down = tile or self.w, tile or self.h
  return across > 0 and fromLeft / across or 0, down > 0 and (ft - y) / down or 0
end

-- fit holds points (x, y) whole inside the body grown by Margin, in place: drawn smaller about their middle where they
-- are larger than it, then moved in (a backstop for a stretched, turned cell).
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

-- ===== Motes =====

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

-- makeMote makes a mote (its colour cycled by i) born at born from x0, y0, setting off at vx, vy.
function runProto:makeMote(M, i, born, x0, y0, vx, vy)
  local FT = siphon.FADE_TIME
  local names = M.Colors or { "White" }
  local t = self:take(LAYERS.mote)
  local m = { texture = t, color = self:paint(t, M, "ADD", names[(i - 1) % #names + 1]), born = born,
    life = lifeOf(M.Life), turn = 2 * math.pi * siphon.Random(), spin = (siphon.Random() - 0.5) * 4 }
  m.half = math.min(between(M.Size) * self.s / 2, self.room / (2 * math.sqrt(2)))
  local reach = m.half * math.sqrt(2)
  m.x0, m.y0 = self:hold(x0, y0, reach, reach)
  -- Thrown no faster than TRAVEL_SPEED keeps it (it only slows from there).
  local v = math.sqrt(vx * vx + vy * vy)
  if v > 0.5 * self.most then
    vx, vy = vx * 0.5 * self.most / v, vy * 0.5 * self.most / v
  end
  local least = math.min(m.life, 2 * FT)
  local te = self:driftExit(m.x0, m.y0, vx, vy, m.life, reach)
  local tries = 0
  while te < least and tries < 12 do
    vx, vy = vx * 0.6, vy * 0.6
    te = self:driftExit(m.x0, m.y0, vx, vy, m.life, reach)
    tries = tries + 1
  end
  if te < least then
    vx, vy, te = 0, 0, m.life
  end
  m.vx, m.vy = vx, vy
  m.stop = born + math.min(m.life, te)
  table.insert(self.motes, m)
  self.clear = math.max(self.clear, m.stop)
  return m
end

-- moteAt returns a mote's middle at t (unmirrored), its half size and its strength (of its own).
function runProto:moteAt(m, t)
  local FT = siphon.FADE_TIME
  local tau = clamp(t, m.born, m.stop) - m.born
  local k = drift(tau / m.life) * m.life
  local a = 0
  if t >= m.born and t < m.stop then
    a = math.min(ramp(m.born, m.born + FT, t), 1 - ramp(m.stop - FT, m.stop, t))
  end
  local f = clamp((t - m.born) / math.max(m.stop - m.born, EPS), 0, 1)
  return m.x0 + m.vx * k, m.y0 + m.vy * k, m.half * (0.75 + 0.25 * math.sin(math.pi * f)), a
end

function runProto:drawMotes(t, strength)
  for _, m in ipairs(self.motes) do
    local x, y, half, a = self:moteAt(m, t)
    if a <= 0 or half <= 0 then
      m.texture:Hide()
    else
      local reach = half * math.sqrt(2)
      x, y = self:hold(x, y, reach, reach)
      self:turned(m.texture, x, y, half, m.turn + m.spin * (t - m.born))
      tint(m.texture, m.color, a * strength)
    end
  end
end

-- ===== The open =====

-- planOpen works out the tracers' way and how long they take (drawn out where a head would go faster than
-- TRAVEL_SPEED): the run's delay, by which every part after the meeting is later.
function runProto:planOpen()
  local O = self.timing
  local Ln = O.Lines
  local s = self.s
  local W = Ln.Width * s
  local hh = math.min((Ln.HeadSize or siphon.HEAD_SIZE) * s / 2, self.room / (2 * math.sqrt(2)))
  -- The way: the body's outline, held in by what of the turned head and the line would leave the body grown by Margin;
  -- on a body too small for that, the line and head drawn no larger than the room left.
  local need = math.max(0, math.max(hh * math.sqrt(2), W / 2) - self.margin)
  local ix, iy = math.min(need, self.w / 2), math.min(need, self.h / 2)
  local room = self.margin + math.min(ix, iy)
  self.lineW, self.headHalf = math.min(W, 2 * room), math.min(hh, room / math.sqrt(2))
  local p = { l = self.bodyLeft + ix, r = self.right - ix, b = self.bottom + iy, t = self.bodyTop - iy }
  self.path = p
  self.hw, self.ph = (p.r - p.l) / 2, p.t - p.b
  self.hp = 2 * self.hw + self.ph
  local peak = 1 + 0.5 * siphon.LINE_EASE
  local dur = math.max(span(Ln.Time), self.most > 0 and peak * self.hp / self.most or 0)
  self.lineFrom, self.dur, self.lineTo = Ln.Time[1], dur, Ln.Time[1] + dur
  self.delay = dur - span(Ln.Time)
  self.meet = { x = self.cx, y = p.t }
end

-- progress returns how far along its half of the outline a head is u of the way through its time.
local function progress(u)
  u = clamp(u, 0, 1)
  local E = siphon.LINE_EASE
  return (1 - E) * u + E * u * u * (3 - 2 * u)
end

-- traced returns when a head reached d along its way.
function runProto:traced(d)
  if self.hp <= EPS then
    return self.lineFrom
  end
  local want = clamp(d / self.hp, 0, 1)
  local lo, hi = 0, 1
  for _ = 1, 24 do
    local m = (lo + hi) / 2
    if progress(m) < want then lo = m else hi = m end
  end
  return self.lineFrom + self.dur * (lo + hi) / 2
end

-- pathAt returns the point d along tracer i's way (1 to the right, 2 to the left; unmirrored).
function runProto:pathAt(i, d)
  local p, hw, ph = self.path, self.hw, self.ph
  local dir = i == 1 and 1 or -1
  if d <= hw then
    return self.cx + dir * d, p.b
  elseif d <= hw + ph then
    return self.cx + dir * hw, p.b + (d - hw)
  end
  return self.cx + dir * (hw - (d - hw - ph)), p.t
end

-- headAt returns tracer i's head at t (unmirrored) and how far along its way it is.
function runProto:headAt(i, t)
  local u = self.dur > 0 and (t - self.lineFrom) / self.dur or (t >= self.lineFrom and 1 or 0)
  local d = progress(u) * self.hp
  local x, y = self:pathAt(i, d)
  return x, y, d
end

-- outlineAt returns the traced outline's strength (of its own) and how far it has settled at t.
function runProto:outlineAt(t)
  local O = self.timing
  local L1, D = self.lineTo, self.delay
  local settle = ramp(L1, L1 + siphon.SETTLE, t)
  local breath = 1 - siphon.BREATH * 0.5 * (1 - math.cos(2 * math.pi * siphon.BREATH_RATE * math.max(0, t - L1)))
  local glow = O.Lines.Glow or 0.7
  local a = lerp(1, glow * breath, settle)
  local A0, A1 = O.Away[1] + D, O.Away[2] + D
  return math.min(a, 1 - ramp(A0 + (A1 - A0) / 2, A1 + siphon.FADE_TIME, t)), settle
end

-- flareAt returns the flare's strength (of its own) and half size at t.
function runProto:flareAt(t)
  local Fl = self.timing.Flare
  if Fl == nil then
    return 0, 0
  end
  local FT = siphon.FADE_TIME
  local F0, F1 = Fl.Time[1] + self.delay, Fl.Time[2] + self.delay
  local outFrom = math.max(F0 + FT, F1 - FT)
  local a = math.min(ramp(F0, F0 + FT, t), 1 - ramp(outFrom, outFrom + FT, t))
  local g = ramp(F0, F1, t)
  local grow = siphon.FLARE_FROM + (1 - siphon.FLARE_FROM) * (1 - (1 - g) ^ 2)
  local half = math.min(Fl.Size * self.s / 2 * grow, self.room / (2 * math.sqrt(2)))
  return a, half
end

-- sigilAt returns the sigil's strength (of its own) and half size at t.
function runProto:sigilAt(t)
  local Fl = self.timing.Flare
  local F0, F1 = Fl.Time[1] + self.delay, Fl.Time[2] + self.delay
  local rise = math.max(siphon.FADE_TIME, siphon.SIGIL_IN * span(Fl.Time))
  local a = math.min(ramp(F0, F0 + rise, t), 1 - ramp(F1, F1 + siphon.SIGIL_OUT, t))
  local bloom = 0.7 + 0.3 * smoothstep(F0, F0 + rise, t) + 0.05 * ramp(F0 + rise, F1 + siphon.SIGIL_OUT, t)
  local half = math.min(Fl.Size * self.s * siphon.SIGIL_SHARE / 2 * bloom, self.room / 2)
  return a, half
end

-- veinAt returns how much of vein v is traced at t (0 to 1) and its strength (of its own).
function runProto:veinAt(v, t)
  local r = ramp(v.from, v.to, t)
  local reach = 1 - (1 - r) * (1 - r)
  local a = math.min(ramp(v.from, v.from + siphon.FADE_TIME, t), 1 - ramp(v.out, v.out + siphon.VEIN_FADE, t))
  return reach, a
end

-- fillAt returns a fill cell's strength (of its own) and how far its tint has turned to its colour at t.
function runProto:fillAt(c, t)
  local O = self.timing
  local k = ramp(c.start, c.start + siphon.FILL_IN, t)
  return math.min(k, 1 - ramp(O.Away[1] + self.delay, O.Away[2] + self.delay, t)), k
end

-- sparkAt returns the spark's middle, half size, turn and strength at t (unmirrored).
function runProto:sparkAt(t)
  local Sk = self.timing.Spark
  local FT = siphon.FADE_TIME
  local T0, T1 = Sk.Time[1], Sk.Time[2]
  local half = Sk.Size * self.s / 2 * (siphon.SPARK_FROM + (1 - siphon.SPARK_FROM) * smoothstep(T0, T1, t))
  half = math.min(half, self.room / (2 * math.sqrt(2)))
  local reach = half * math.sqrt(2)
  local x, y = self:hold(self.cx, self.path.b, reach, reach)
  return x, y, half, siphon.SPARK_SPIN * t, math.min(ramp(T0, T0 + FT, t), 1 - ramp(T1, T1 + FT, t))
end

-- lattice returns cells about size across (at most most of them, larger when needed; one for a body of nothing), their
-- inner corners moved up to jitter of a cell (those on an edge only along it), so they tile the body exactly; each with
-- its corners (UL, LL, UR, LR) carrying the art where it lies (tile units, else the body's share).
function runProto:lattice(size, most, jitter, tile)
  local cols, rows = 1, 1
  if self.w > 0 and self.h > 0 then
    cols, rows = math.max(1, math.floor(self.w / size + 0.5)), math.max(1, math.floor(self.h / size + 0.5))
    if cols * rows > most then
      size = math.sqrt(self.w * self.h / most)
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
      if jitter > 0 and i > 0 and i < cols then x = x + (2 * siphon.Random() - 1) * jitter * cw end
      if jitter > 0 and j > 0 and j < rows then y = y + (2 * siphon.Random() - 1) * jitter * ch end
      local u, v = self:art(x, y, tile)
      verts[j][i] = { x = x, y = y, u = u, v = v }
    end
  end
  local cells = {}
  for j = 1, rows do
    for i = 1, cols do
      local c = { c = { verts[j - 1][i - 1], verts[j][i - 1], verts[j - 1][i], verts[j][i] } }
      c.mx = (c.c[1].x + c.c[2].x + c.c[3].x + c.c[4].x) / 4
      c.my = (c.c[1].y + c.c[2].y + c.c[3].y + c.c[4].y) / 4
      table.insert(cells, c)
    end
  end
  return cells
end

-- segDistance returns how far x, y is from the segment a, b and how far along it (0 to 1) its nearest point is.
local function segDistance(x, y, a, b)
  local dx, dy = b.x - a.x, b.y - a.y
  local l2 = dx * dx + dy * dy
  local k = l2 > 0 and clamp(((x - a.x) * dx + (y - a.y) * dy) / l2, 0, 1) or 0
  local px, py = a.x + dx * k, a.y + dy * k
  return math.sqrt((x - px) ^ 2 + (y - py) ^ 2), k
end

function runProto:beginOpen()
  local O = self.timing
  local Sk, Ln, Fl, Vn, Fi, Mo = O.Spark, O.Lines, O.Flare, O.Veins, O.Fill, O.Motes
  if Ln == nil then
    return
  end
  local s, FT = self.s, siphon.FADE_TIME
  self:planOpen()
  local D = self.delay
  self.clear = math.max(self.clear, O.Away[2] + D + FT, self.lineTo + FT)
  if Sk ~= nil then
    self.spark = self:take(LAYERS.spark)
    self.sparkColor = self:paint(self.spark, Sk, "ADD")
    self.clear = math.max(self.clear, Sk.Time[2] + FT)
  end
  -- The tracers: per edge (the bottom half, the side, the top half) a quad for the trail and one for the line behind it.
  for i = 1, 2 do
    local tr = { quads = {}, head = self:take(LAYERS.head) }
    tr.headColor = self:paint(tr.head, Ln, "ADD", nil, Ln.Head)
    for k = 1, 6 do
      local q = self:take(LAYERS.line)
      tr.quads[k] = q
      tr.color = self:paint(q, Ln, "ADD")
    end
    self.tracers[i] = tr
    self.heads[i] = tr.head
  end
  if Fl ~= nil then
    self.flare = self:take(LAYERS.flare)
    self.flareColor = self:paint(self.flare, Fl, "ADD")
    self.sigil = self:take(LAYERS.sigil)
    self.sigilColor = self:paint(self.sigil, Fl, "ADD", Fl.SigilColor, Fl.Sigil)
    local F0, F1 = Fl.Time[1] + D, Fl.Time[2] + D
    self.clear = math.max(self.clear, math.max(F0 + FT, F1 - FT) + FT, F1 + siphon.SIGIL_OUT)
  end
  -- The veins: curves fanning down from the convergence, inside the body.
  if Fl ~= nil and Vn ~= nil then
    local V0, V1 = Vn.Time[1] + D, Vn.Time[2] + D
    local n = Vn.Count
    -- Inside the body, held in by what of its width would leave the body grown by Margin.
    local vin = math.max(0, Vn.Width * s / 2 - self.margin)
    local ix, iy = math.min(vin, self.w / 2), math.min(vin, self.h / 2)
    self.veinHalf = math.min(Vn.Width * s / 2, self.margin + math.min(ix, iy))
    local function inBody(x, y)
      return clamp(x, self.bodyLeft + ix, self.right - ix), clamp(y, self.bottom + iy, self.bodyTop - iy)
    end
    for i = 1, n do
      local f = n > 1 and ((i - 0.5) / n - 0.5) * 2 or 0
      local reach = siphon.VEIN_REACH[2] - (siphon.VEIN_REACH[2] - siphon.VEIN_REACH[1]) * math.abs(f)
      reach = reach + (siphon.Random() - 0.5) * 0.08
      local p0 = {}
      p0.x, p0.y = inBody(self.cx, self.path.t)
      local ex, ey = inBody(self.cx + f * self.w / 2 * siphon.VEIN_SPREAD, self.bodyTop - self.h * reach)
      local qx, qy = inBody(self.cx + f * self.w / 2 * (0.15 + 0.2 * siphon.Random()),
        self.bodyTop - self.h * reach * (0.45 + 0.15 * siphon.Random()))
      local v = { pts = { p0 }, quads = {}, lens = { 0 } }
      for k = 1, siphon.VEIN_SEGS do
        local u = k / siphon.VEIN_SEGS
        local a, b, c = (1 - u) * (1 - u), 2 * u * (1 - u), u * u
        local x, y = inBody(a * p0.x + b * qx + c * ex, a * p0.y + b * qy + c * ey)
        v.pts[k + 1] = { x = x, y = y }
        local prev = v.pts[k]
        v.lens[k + 1] = v.lens[k] + math.sqrt((x - prev.x) ^ 2 + (y - prev.y) ^ 2)
        local q = self:take(LAYERS.vein)
        v.color = self:paint(q, Vn, "ADD")
        v.quads[k] = q
      end
      v.total = v.lens[#v.lens]
      v.from = V0 + siphon.VEIN_STAGGER * span(Vn.Time) * siphon.Random()
      -- Its tip no faster than TRAVEL_SPEED (outQuad's steepest is 2 a span).
      v.to = math.max(V1, self.most > 0 and v.from + 2 * v.total / self.most or V1)
      v.out = math.max(V1, v.to)
      self.veins[i] = v
      self.clear = math.max(self.clear, v.out + siphon.VEIN_FADE)
    end
  end
  -- The fill: cells coming in from the traced lines inward.
  if Fi ~= nil then
    local F0, F1 = Fi.Time[1] + D, Fi.Time[2] + D
    local tile = Fi.Tile and Fi.Tile * s
    local cells = self:lattice(Fi.Cell * s, siphon.FILL_CELLS, 0, tile)
    local p = self.path
    local far = 0
    for _, c in ipairs(cells) do
      -- The nearest traced line: the outline (the way), and when it was traced there.
      local dl, dr, db, dt = c.mx - p.l, p.r - c.mx, c.my - p.b, p.t - c.my
      local d = math.max(0, math.min(dl, dr, db, dt))
      local along
      if d == math.max(0, db) then
        along = math.abs(c.mx - self.cx)
      elseif d == math.max(0, dt) then
        along = self.hw + self.ph + self.hw - math.min(self.hw, math.abs(c.mx - self.cx))
      else
        along = self.hw + clamp(c.my - p.b, 0, self.ph)
      end
      local when = self:traced(along)
      -- Or a vein, nearer.
      for _, v in ipairs(self.veins) do
        for k = 1, #v.pts - 1 do
          local dv, kk = segDistance(c.mx, c.my, v.pts[k], v.pts[k + 1])
          if dv < d then
            d = dv
            local share = v.total > 0 and (v.lens[k] + kk * (v.lens[k + 1] - v.lens[k])) / v.total or 0
            -- reach = 1 - (1 - r)^2: r = 1 - sqrt(1 - share).
            when = v.from + (v.to - v.from) * (1 - math.sqrt(math.max(0, 1 - share)))
          end
        end
      end
      c.d, c.when = d, when
      far = math.max(far, d)
    end
    local latest = F1 - siphon.FILL_IN
    for _, c in ipairs(cells) do
      local base = F0 + (latest - F0) * (far > 0 and (c.d / far) ^ siphon.FILL_SHAPE or 0)
      c.start = clamp(math.max(base, c.when), F0, latest)
      c.texture = self:take(LAYERS.fill)
      c.color = self:paint(c.texture, Fi, "BLEND", nil, nil, "REPEAT", "REPEAT")
      table.insert(self.fill, c)
    end
    self.fillTint = { style:RGBA(Fi.Tint or Fi.Color or "White") }
    self.clear = math.max(self.clear, O.Away[2] + D)
  end
  -- The motes: two thirds shed from the heads, a third burst from the flare.
  if Mo ~= nil then
    local fromHeads = Fl ~= nil and math.floor(Mo.Count * 2 / 3 + 0.5) or Mo.Count
    local speed = (Mo.Drift or 0) * s
    for i = 1, Mo.Count do
      if i <= fromHeads then
        local born = self.lineFrom + self.dur * (i - 0.5) / fromHeads
        local x, y = self:headAt(i % 2 + 1, born)
        local ang = math.atan2(self.cy - y, self.cx - x) + (siphon.Random() - 0.5) * 1.6
        local v = speed * (0.5 + 0.5 * siphon.Random())
        self:makeMote(Mo, i, born, x, y, math.cos(ang) * v, math.sin(ang) * v)
      else
        local born = Fl.Time[1] + D + FT * siphon.Random()
        local ang = 2 * math.pi * siphon.Random()
        local v = speed * (1 + 0.8 * siphon.Random())
        self:makeMote(Mo, i, born, self.meet.x, self.meet.y, math.cos(ang) * v, math.sin(ang) * v)
      end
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
-- over when both triangles come out the wrong way round.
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
  if first + second < 0 then
    a, b, c, d = c, d, a, b
  end
  t:SetVertexOffset(UL, a.x, a.y - 1)
  t:SetVertexOffset(LL, b.x, b.y)
  t:SetVertexOffset(UR, c.x - 1, c.y - 1)
  t:SetVertexOffset(LR, d.x - 1, d.y)
  t:SetTexCoord(a.u, a.v, b.u, b.v, c.u, c.v, d.u, d.v)
  t:Show()
end

-- rect draws an upright box from x0 to x1 and y0 to y1, its art from u0 to u1 across and v0 to v1 down.
function runProto:rect(t, x0, x1, y0, y1, u0, u1, v0, v1)
  self:quad(t, { x = x0, y = y1, u = u0, v = v0 }, { x = x0, y = y0, u = u0, v = v1 }, { x = x1, y = y1, u = u1, v = v0 },
    { x = x1, y = y0, u = u1, v = v1 })
end

-- turned draws a square half across about x, y, turned by ang, its whole art.
function runProto:turned(t, x, y, half, ang)
  local c, s = math.cos(ang), math.sin(ang)
  local function at(dx, dy, u, v)
    return { x = x + dx * c - dy * s, y = y + dx * s + dy * c, u = u, v = v }
  end
  self:quad(t, at(-half, half, 0, 0), at(-half, -half, 0, 1), at(half, half, 1, 0), at(half, -half, 1, 1))
end

-- beam draws a line half wide from p to q along the unit way ax, ay, its art's u from up at p to uq at q (its bright
-- right end toward q), reaching back ep before p and on eq past q.
function runProto:beam(t, px, py, qx, qy, ax, ay, half, up, uq, ep, eq)
  local nx, ny = -ay * half, ax * half
  px, py, qx, qy = px - ax * ep, py - ay * ep, qx + ax * eq, qy + ay * eq
  self:quad(t, { x = px + nx, y = py + ny, u = up, v = 0 }, { x = px - nx, y = py - ny, u = up, v = 1 },
    { x = qx + nx, y = qy + ny, u = uq, v = 0 }, { x = qx - nx, y = qy - ny, u = uq, v = 1 })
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

-- drawTracer draws tracer i's head and its traced way at t.
function runProto:drawTracer(i, t)
  local tr = self.tracers[i]
  local Ln = self.timing.Lines
  local FT = siphon.FADE_TIME
  local hx, hy, d = self:headAt(i, t)
  -- The head.
  local ha = math.min(ramp(self.lineFrom, self.lineFrom + FT, t), 1 - ramp(self.lineTo, self.lineTo + FT, t))
  local half = self.headHalf * (0.85 + 0.15 * math.sin(2 * math.pi * 5 * t))
  if ha <= 0 or half <= 0 then
    tr.head:Hide()
  else
    self:turned(tr.head, hx, hy, half, siphon.HEAD_SPIN * t)
    tint(tr.head, tr.headColor, ha)
  end
  -- The way behind it.
  local a, settle = self:outlineAt(t)
  local hw, ph, hp = self.hw, self.ph, self.hp
  local dir = i == 1 and 1 or -1
  local edges = { { 0, hw, dir, 0 }, { hw, hw + ph, 0, 1 }, { hw + ph, hp, -dir, 0 } }
  local trailLen = (Ln.Trail or 1) * hp
  local floor = siphon.TRAIL_FLOOR
  local function uAt(dd)
    local u = trailLen > EPS and 1 - (1 - floor) * (d - dd) / trailLen or 1
    return lerp(clamp(u, floor, 1), floor, settle)
  end
  local split = d - trailLen
  local W2 = self.lineW / 2
  for e, E in ipairs(edges) do
    local from, to = E[1], math.min(E[2], d)
    local pieces = { { math.max(from, split), to }, { from, math.min(to, split) } }
    for k, piece in ipairs(pieces) do
      local q = tr.quads[e + (k - 1) * 3]
      local p0, p1 = piece[1], piece[2]
      if a <= 0 or p1 - p0 <= EPS or hp <= EPS then
        q:Hide()
      else
        -- Past a corner it has turned, by up to half its width (growing out of nothing as the head turns it); where the
        -- trail's tail passes the corner, its reach handed from the trail's piece to the line's evenly.
        local ep, eq = 0, 0
        if e > 1 then
          ep = math.min(W2, d - from, math.max(0, k == 1 and from + W2 - split or split - from))
        end
        if e < 3 and d > E[2] then
          eq = math.min(W2, d - E[2], math.max(0, k == 1 and E[2] - split or split - math.max(from, E[2] - W2)))
        end
        local x0, y0 = self:pathAt(i, p0)
        local x1, y1 = self:pathAt(i, p1)
        self:beam(q, x0, y0, x1, y1, E[3], E[4], W2, uAt(p0), uAt(p1), ep, eq)
        tint(q, tr.color, a)
      end
    end
  end
end

function runProto:drawVeins(t)
  local floor, W2 = siphon.TRAIL_FLOOR, self.veinHalf
  for _, v in ipairs(self.veins) do
    local reach, a = self:veinAt(v, t)
    local drawn = reach * v.total
    local settle = ramp(v.to, v.to + siphon.SETTLE, t)
    for k, q in ipairs(v.quads) do
      local l0, l1 = v.lens[k], math.min(v.lens[k + 1], drawn)
      if a <= 0 or l1 - l0 <= EPS then
        q:Hide()
      else
        local pa, pb = v.pts[k], v.pts[k + 1]
        local seg = v.lens[k + 1] - v.lens[k]
        local ax, ay = (pb.x - pa.x) / seg, (pb.y - pa.y) / seg
        local qx, qy = pa.x + ax * (l1 - l0), pa.y + ay * (l1 - l0)
        local function uAt(l)
          return lerp(floor + (1 - floor) * l / drawn, floor, settle)
        end
        self:beam(q, pa.x, pa.y, qx, qy, ax, ay, W2, uAt(l0), uAt(l1), 0, 0)
        tint(q, v.color, a)
      end
    end
  end
end

function runProto:drawFlare(t)
  local a, half = self:flareAt(t)
  if a <= 0 or half <= 0 then
    self.flare:Hide()
  else
    local reach = half * math.sqrt(2)
    local x, y = self:hold(self.meet.x, self.meet.y, reach, reach)
    self:turned(self.flare, x, y, half, siphon.FLARE_SPIN * t)
    tint(self.flare, self.flareColor, a)
  end
  local sa, sh = self:sigilAt(t)
  if sa <= 0 or sh <= 0 then
    self.sigil:Hide()
  else
    local x, y = self:hold(self.meet.x, self.meet.y - siphon.SIGIL_DROP * 2 * sh, sh, sh)
    self:rect(self.sigil, x - sh, x + sh, y - sh, y + sh, 0, 1, 0, 1)
    tint(self.sigil, self.sigilColor, sa)
  end
end

function runProto:drawFill(t)
  local tc = self.fillTint
  for _, c in ipairs(self.fill) do
    local a, k = self:fillAt(c, t)
    if a <= 0 then
      c.texture:Hide()
    else
      local x0, x1, y1, y0 = c.c[1].x, c.c[3].x, c.c[1].y, c.c[2].y
      self:rect(c.texture, x0, x1, y0, y1, c.c[1].u, c.c[3].u, c.c[1].v, c.c[2].v)
      local cc = c.color
      c.texture:SetVertexColor(lerp(tc[1], cc[1], k), lerp(tc[2], cc[2], k), lerp(tc[3], cc[3], k), cc[4] * a)
    end
  end
end

function runProto:drawOpen(t)
  if self.timing.Lines == nil then
    return
  end
  if self.spark ~= nil then
    local x, y, half, turn, a = self:sparkAt(t)
    if a <= 0 or half <= 0 then
      self.spark:Hide()
    else
      self:turned(self.spark, x, y, half, turn)
      tint(self.spark, self.sparkColor, a)
    end
  end
  self:drawTracer(1, t)
  self:drawTracer(2, t)
  if self.flare ~= nil then
    self:drawFlare(t)
  end
  if #self.veins > 0 then
    self:drawVeins(t)
  end
  if #self.fill > 0 then
    self:drawFill(t)
  end
  self:drawMotes(t, 1)
end

-- ===== The close =====

-- planGoblet works out the goblet's place over the body (unmirrored): its height and width, its canvas's bottom at rest
-- (its foot on the bottom line, raised where Margin cannot hold what is under its foot), how far it rises in, and where
-- its mouth is.
function runProto:planGoblet()
  local Gb = self.timing.Goblet
  local A = siphon.GOBLET_ASPECT
  -- MaxShare is at most 1 of the least side, so it fits the body across (A under 1) and down.
  local gh = math.max(0, math.min(Gb.Size * self.s, (Gb.MaxShare or siphon.GOBLET_SHARE) * self.least))
  local foot = Gb.Foot or 0.96
  local gb = clamp(self.bottom - (1 - foot) * gh, self.yb, math.max(self.yb, self.yt - gh))
  local M = Gb.Mouth
  self.gob = { h = gh, w = gh * A, b = gb, x = self.cx, rise = math.min(siphon.GOBLET_RISE * gh, gb - self.yb),
    footY = gb + (1 - foot) * gh }
  self.mouth = { x = self.cx + ((M[1] + M[3]) / 2 - 0.5) * gh * A, y = gb + (1 - M[2]) * gh }
end

-- planCells works out each cell's flight (unmirrored): the farthest from the mouth leaves first, each SIPHON_TRAVEL of
-- the siphon's time (longer where it would go faster than TRAVEL_SPEED), and the run's delay: how much later than the
-- siphon's end its last cell arrives.
local function cellBound(R, dy, tilt, turns)
  local swirl = 1 + math.pi * turns
  return (1 + siphon.SIPHON_EASE) * math.sqrt((R * swirl) ^ 2 + (math.abs(dy) + tilt * R * swirl) ^ 2)
end

function runProto:planCells()
  local C = self.timing
  local Sp = C.Siphon
  local S0, S1 = Sp.Time[1], Sp.Time[2]
  local base = siphon.SIPHON_TRAVEL * span(Sp.Time)
  local M = self.mouth
  local turns = Sp.Turns or 1
  local order = {}
  local farMost = 0
  for i, c in ipairs(self.cells) do
    c.far = math.sqrt((c.mx - M.x) ^ 2 + (c.my - M.y) ^ 2)
    farMost = math.max(farMost, c.far)
    c.index = i
    table.insert(order, c)
  end
  -- A whirlpool's arm: the cells leave along a spiral sweeping round the mouth the way they turn, from the top, the
  -- farthest first and the nearest last (its key: the share of a turn round from the top, plus SWEEP turns for each
  -- share of the way in).
  for _, c in ipairs(order) do
    local ang = math.atan2(c.my - M.y, c.mx - M.x)
    local share = ((ang - math.pi / 2) / (2 * math.pi)) % 1
    c.key = share + siphon.SWEEP * (farMost > 0 and 1 - c.far / farMost or 0)
  end
  table.sort(order, function(a, b)
    if a.key ~= b.key then return a.key < b.key end
    return a.index < b.index
  end)
  local n = #order
  local last = S1
  self.firstArrive, self.lastArrive = math.huge, -math.huge
  for r, c in ipairs(order) do
    c.dx, c.dy = c.mx - M.x, c.my - M.y
    c.R = math.abs(c.dx)
    c.th0 = c.dx >= 0 and 0 or math.pi
    -- Across, no farther past the axis than the room on the far side.
    c.Rfar = math.min(c.R, c.dx >= 0 and M.x - self.xl or self.xr - M.x)
    -- Tilted no more than keeps its middle inside the body grown by Margin.
    local tilt = siphon.TILT
    if c.R > EPS then
      tilt = math.max(0, math.min(tilt, (c.my - self.yb) / c.R, (self.yt - c.my) / c.R))
    end
    c.tilt = tilt
    c.depart = S0 + (span(Sp.Time) - base) * (n > 1 and (r - 1) / (n - 1) or 0)
    local travel = math.max(base, self.most > 0 and cellBound(c.R, c.dy, tilt, turns) / self.most or 0)
    c.arrive = c.depart + travel
    last = math.max(last, c.arrive)
    self.firstArrive = math.min(self.firstArrive, c.arrive)
    self.lastArrive = math.max(self.lastArrive, c.arrive)
  end
  self.delay = last - S1
end

-- gobletAt returns the goblet's canvas at t (unmirrored): left, right, bottom, top, its strength and its shrink.
function runProto:gobletAt(t)
  local Gb = self.timing.Goblet
  local g = self.gob
  local O0, O1 = Gb.Out[1] + self.delay, Gb.Out[2] + self.delay
  local k = 1 - siphon.OUT_SHRINK * ramp(O0, O1, t)
  local b = g.b - g.rise * (1 - smoothstep(Gb.In[1], Gb.In[2], t))
  local fy = b + (g.footY - g.b)
  local h, w = g.h * k, g.w * k
  local bb = fy - (g.footY - g.b) * k
  return { l = g.x - w / 2, r = g.x + w / 2, b = bb, t = bb + h, h = h, w = w, k = k,
    alpha = math.min(ramp(Gb.In[1], Gb.In[2], t), 1 - ramp(O0, O1, t)) }
end

-- cellAt returns a cell's corners at t (unmirrored; UL, LL, UR, LR of its art), its strength (of its own), its middle
-- and how far along its flight it is (0 to 1).
function runProto:cellAt(c, t)
  local FT = siphon.FADE_TIME
  if t < c.depart then
    return c.c, ramp(self.timing.Body.In[1], self.timing.Body.In[2], t), c.mx, c.my, 0
  end
  local Sp = self.timing.Siphon
  local M = self.mouth
  local tau = clamp((t - c.depart) / (c.arrive - c.depart), 0, 1)
  local E = siphon.SIPHON_EASE
  local x = (1 - E) * tau + E * tau * tau
  local turn = 2 * math.pi * (Sp.Turns or 1)
  local th = c.th0 + turn * x * x
  local cs, sn = math.cos(th), math.sin(th)
  local R = (cs * math.cos(c.th0) >= 0) and c.R or c.Rfar
  local px = M.x + R * (1 - x) * cs
  local py = M.y + c.dy * (1 - x) + c.tilt * c.R * (1 - x) * sn
  -- Its way (along x): to stretch along.
  local dth = turn * 2 * x
  local vx = R * (-cs - (1 - x) * sn * dth)
  local vy = -c.dy + c.tilt * c.R * (-sn + (1 - x) * cs * dth)
  local vl = math.sqrt(vx * vx + vy * vy)
  local ux, uy = 0, 0
  if vl > EPS then ux, uy = vx / vl, vy / vl end
  local sc = 1 - (1 - siphon.SHRINK) * x
  local k = 1 + ((Sp.Stretch or 1) - 1) * x
  local rot = siphon.CELL_TURN * (th - c.th0)
  local cr, sr = math.cos(rot), math.sin(rot)
  local out = c.out or {}
  c.out = out
  for i = 1, 4 do
    local p = c.c[i]
    local dx, dy = (p.x - c.mx) * sc, (p.y - c.my) * sc
    dx, dy = dx * cr - dy * sr, dx * sr + dy * cr
    local along = dx * ux + dy * uy
    dx, dy = dx + (k - 1) * along * ux, dy + (k - 1) * along * uy
    local o = out[i] or {}
    o.x, o.y, o.u, o.v = px + dx, py + dy, p.u, p.v
    out[i] = o
  end
  return out, clamp((c.arrive - t) / FT, 0, 1), px, py, x
end

-- levelAt returns the wine's level at t: the share of the cells arrived, each counted in as it fades into the mouth.
function runProto:levelAt(t)
  local n = #self.cells
  if n == 0 then
    return 0
  end
  local FT = siphon.FADE_TIME
  local sum = 0
  for _, c in ipairs(self.cells) do
    sum = sum + ramp(c.arrive - FT, c.arrive, t)
  end
  return math.min(1, sum / n)
end

-- sloshAt returns how far the wine's surface tilts at t (a share of the bowl's half width): after each arrival, coming
-- in over FADE_TIME (never a jump from level) and dying over SLOSH_TIME.
function runProto:sloshAt(t)
  local most = 0
  local rise = siphon.SLOSH_TIME / siphon.FADE_TIME
  for _, c in ipairs(self.cells) do
    local f = (t - c.arrive) / siphon.SLOSH_TIME
    if f >= 0 and f < 1 then most = math.max(most, (1 - f) * math.min(1, f * rise)) end
  end
  return siphon.SLOSH * most * math.sin(2 * math.pi * siphon.SLOSH_RATE * t)
end

function runProto:beginClose()
  local C = self.timing
  local Bd, Gb, Sp, St, Wn, Gl, Cm = C.Body, C.Goblet, C.Siphon, C.Stream, C.Wine, C.Glow, C.Motes
  if Bd == nil or Gb == nil or Sp == nil then
    return
  end
  local s, FT = self.s, siphon.FADE_TIME
  local tile = Bd.Tile and Bd.Tile * s
  self.cells = self:lattice(Bd.Cell * s, siphon.MAX_CELLS, Bd.Jitter or 0, tile)
  self:planGoblet()
  self:planCells()
  local D = self.delay
  self.tint = { style:RGBA(Sp.Tint or Bd.Color or "White") }
  for _, c in ipairs(self.cells) do
    c.texture = self:take(LAYERS.cell)
    c.color = self:paint(c.texture, Bd, "BLEND", nil, nil, "REPEAT", "REPEAT")
    if Sp.Wisp ~= nil then
      c.wisp = self:take(LAYERS.wisp)
      c.wispColor = self:paint(c.wisp, { BlendMode = "ADD", Color = Sp.Tint or Bd.Color, Alpha = Bd.Alpha }, "ADD", nil,
        Sp.Wisp)
    end
    self.clear = math.max(self.clear, c.arrive)
  end
  self.goblet = self:take(LAYERS.goblet)
  self.gobletColor = self:paint(self.goblet, Gb, "BLEND")
  self.glow = self:take(LAYERS.glow)
  self.glowColor = self:paint(self.glow, { BlendMode = "ADD", Color = Gb.GlowColor or Gb.Color, Alpha = Gb.Alpha },
    "ADD", nil, Gb.Glow)
  self.clear = math.max(self.clear, Gb.Out[2] + D)
  if St ~= nil then
    self.stream = self:take(LAYERS.stream)
    self.streamColor = self:paint(self.stream, St, "ADD", nil, nil, "CLAMP", "REPEAT")
    self.clear = math.max(self.clear, St.Time[2] + D + FT)
  end
  if Wn ~= nil then
    self.wine = self:take(LAYERS.wine)
    self.wineColor = self:paint(self.wine, Wn, "BLEND")
    self.meniscus = self:take(LAYERS.meniscus)
    self.meniscusColor = self:paint(self.meniscus, Wn, "ADD", Wn.MeniscusColor, Wn.Meniscus)
  end
  if Gl ~= nil and Gl.Gleam ~= nil then
    self.gleam = self:take(LAYERS.gleam)
    self.gleamColor = self:paint(self.gleam, { BlendMode = "ADD", Color = Gl.GleamColor or Gb.GlowColor or Gb.Color,
      Alpha = Gl.Alpha }, "ADD", nil, Gl.Gleam)
  end
  -- The motes: the goblet's shimmer as it rises, the vortex's sparkles, the glow's rising sparkles.
  if Cm ~= nil then
    local g = self.gob
    local rise = (Cm.Rise or 0) * s
    local third = math.floor(Cm.Count / 3 + 0.5)
    local glowFrom = (Gl and Gl.Time[1] or Sp.Time[2]) + D
    local glowTo = Gb.Out[2] + D - FT
    for i = 1, Cm.Count do
      local kind = i % 3
      if third == 0 then kind = 0 end
      if kind == 1 then
        local born = Gb.In[1] + span(Gb.In) * siphon.Random()
        local x = g.x + (siphon.Random() - 0.5) * g.w
        local y = g.b + g.h * (0.2 + 0.7 * siphon.Random())
        self:makeMote(Cm, i, born, x, y, (siphon.Random() - 0.5) * 0.5 * rise, rise * (0.4 + 0.4 * siphon.Random()))
      elseif kind == 2 then
        local born = Sp.Time[1] + (Sp.Time[2] + D - Sp.Time[1]) * siphon.Random()
        local x = self.mouth.x + (siphon.Random() - 0.5) * 0.6 * self.w
        local y = self.mouth.y + siphon.Random() * 0.45 * math.max(0, self.yt - self.mouth.y)
        local ang = 2 * math.pi * siphon.Random()
        self:makeMote(Cm, i, born, x, y, math.cos(ang) * 0.5 * rise, math.sin(ang) * 0.5 * rise)
      else
        local born = glowFrom + math.max(0, glowTo - glowFrom) * siphon.Random()
        local x = self.mouth.x + (siphon.Random() - 0.5) * g.w * 0.7
        self:makeMote(Cm, i, born, x, self.mouth.y, (siphon.Random() - 0.5) * 0.4 * rise,
          rise * (0.7 + 0.6 * siphon.Random()))
      end
    end
  end
end

-- bound returns when the run's last part will have gone at the latest, from its body and numbers alone (nothing taken):
-- the tracing drawn out as it would be, every vein its tip drawn out over the longest way it could have, every cell the
-- slowest it could fly, every mote born its latest living its longest.
function runProto:bound()
  local O, FT = self.timing, siphon.FADE_TIME
  local last = self.part
  local function at(t)
    last = math.max(last, t)
  end
  if self.phase == "Open" then
    local Sk, Ln, Fl, Vn, Fi, Mo = O.Spark, O.Lines, O.Flare, O.Veins, O.Fill, O.Motes
    if Ln == nil then
      return last
    end
    self:planOpen()
    local D = self.delay
    at(O.Away[2] + D + FT)
    at(self.lineTo + FT)
    if Sk ~= nil then at(Sk.Time[2] + FT) end
    if Fl ~= nil then
      local F0, F1 = Fl.Time[1] + D, Fl.Time[2] + D
      at(math.max(F0 + FT, F1 - FT) + FT)
      at(F1 + siphon.SIGIL_OUT)
      if Vn ~= nil then
        local V0, V1 = Vn.Time[1] + D, Vn.Time[2] + D
        -- A vein's curve runs one way across and down (its control points do), so it is no longer than its reach
        -- across and down together.
        local longest = siphon.VEIN_SPREAD * self.w / 2 + (siphon.VEIN_REACH[2] + 0.04) * self.h
        local to = V0 + siphon.VEIN_STAGGER * span(Vn.Time) + (self.most > 0 and 2 * longest / self.most or 0)
        at(math.max(V1, to) + siphon.VEIN_FADE)
      end
    end
    if Fi ~= nil then at(O.Away[2] + D) end
    if Mo ~= nil then
      at(self.lineTo + lifeMost(Mo.Life))
      if Fl ~= nil then at(Fl.Time[1] + D + FT + lifeMost(Mo.Life)) end
    end
    return last
  end
  local Bd, Gb, Sp, St, Gl, Cm = O.Body, O.Goblet, O.Siphon, O.Stream, O.Glow, O.Motes
  if Bd == nil or Gb == nil or Sp == nil then
    return last
  end
  self:planGoblet()
  local M = self.mouth
  local R = math.max(0, M.x - self.xl, self.xr - M.x)
  local dy = math.max(0, self.yt - M.y, M.y - self.yb)
  local base = siphon.SIPHON_TRAVEL * span(Sp.Time)
  local slowest = math.max(base, self.most > 0 and cellBound(R, dy, siphon.TILT, Sp.Turns or 1) / self.most or 0)
  local D = math.max(0, slowest - base)
  at(Sp.Time[2] + D)
  at(Gb.Out[2] + D)
  if St ~= nil then at(St.Time[2] + D + FT) end
  if Cm ~= nil then
    local life = lifeMost(Cm.Life)
    at(Gb.In[2] + life)
    at(Sp.Time[2] + D + life)
    at(Gb.Out[2] + D + life)
    if Gl ~= nil then at(Gl.Time[1] + D + life) end
  end
  return last
end

function runProto:drawGoblet(t)
  local Gl = self.timing.Glow
  local FT = siphon.FADE_TIME
  local g = self:gobletAt(t)
  local strength = self.strength
  if g.alpha <= 0 or g.h <= 0 then
    for _, k in ipairs({ "goblet", "glow", "wine", "meniscus", "gleam" }) do
      if self[k] ~= nil then self[k]:Hide() end
    end
    return g
  end
  self:rect(self.goblet, g.l, g.r, g.b, g.t, 0, 1, 0, 1)
  tint(self.goblet, self.gobletColor, g.alpha * strength)
  -- Its glow: breathing, then full and shimmering; never stronger than the goblet.
  local level = siphon.GLOW_BASE * (1 + 0.2 * math.sin(2 * math.pi * 1.3 * t))
  if Gl ~= nil then
    local G0, G1 = Gl.Time[1] + self.delay, Gl.Time[2] + self.delay
    local env = ramp(G0, G0 + math.max(FT, 0.5 * (G1 - G0)), t)
    local shimmer = 1 - (Gl.Shimmer or 0) * env * 0.5 * (1 - math.cos(2 * math.pi * siphon.SHIMMER_RATE
      * math.max(0, t - G0)))
    level = lerp(level, 1, env) * shimmer
  end
  self:rect(self.glow, g.l, g.r, g.b, g.t, 0, 1, 0, 1)
  tint(self.glow, self.glowColor, math.min(g.alpha, level) * strength)
  -- The wine, from the bowl's bottom up to its level, its surface tilting as it sloshes; the meniscus on it.
  if self.wine ~= nil then
    local Gb, Wn = self.timing.Goblet, self.timing.Wine
    local bowlB, full = Gb.Bowl[2], Wn.Full or siphon.WINE_FULL
    local filled = self:levelAt(t)
    local vs = bowlB - (bowlB - full) * filled
    local M = Gb.Mouth
    local depth = math.max(bowlB - M[2], EPS)
    local half = (M[3] - M[1]) / 2 * math.sqrt(math.max(0, 1 - ((vs - M[2]) / depth) ^ 2))
    local mid = (M[1] + M[3]) / 2
    local tilt = self:sloshAt(t) * half
    local function canvas(u, v)
      return g.l + u * (g.r - g.l), g.t - v * (g.t - g.b)
    end
    if filled <= 0 then
      self.wine:Hide()
      self.meniscus:Hide()
    else
      local vl, vr = clamp(vs - tilt, full, bowlB), clamp(vs + tilt, full, bowlB)
      local x0, y0 = canvas(0, vl)
      local x1, y1 = canvas(1, vr)
      local _, yb = canvas(0, bowlB)
      self:quad(self.wine, { x = x0, y = y0, u = 0, v = vl }, { x = x0, y = yb, u = 0, v = bowlB },
        { x = x1, y = y1, u = 1, v = vr }, { x = x1, y = yb, u = 1, v = bowlB })
      tint(self.wine, self.wineColor, g.alpha * strength)
      local ma = math.min(g.alpha, ramp(self.firstArrive - FT, self.firstArrive, t))
      -- meniscus.png's ellipse spans MENISCUS_SPAN of its width: as wide as the bowl at the level.
      local hu = half / siphon.MENISCUS_SPAN
      if ma <= 0 or hu <= 0 then
        self.meniscus:Hide()
      else
        local lx, ly = canvas(mid - hu, vs)
        local rx = canvas(mid + hu, vs)
        local mh = (rx - lx) / 16
        local dy = tilt * (g.t - g.b)
        self:quad(self.meniscus, { x = lx, y = ly + dy + mh, u = 0, v = 0 }, { x = lx, y = ly + dy - mh, u = 0, v = 1 },
          { x = rx, y = ly - dy + mh, u = 1, v = 0 }, { x = rx, y = ly - dy - mh, u = 1, v = 1 })
        tint(self.meniscus, self.meniscusColor, ma * strength)
      end
    end
  end
  -- The gleam running along the rim.
  if self.gleam ~= nil then
    local Gb = self.timing.Goblet
    local G0 = Gl.Time[1] + self.delay
    local G1 = G0 + math.max(2 * FT, siphon.GLEAM_TIME * span(Gl.Time))
    local a = math.min(ramp(G0, G0 + FT, t), 1 - ramp(G1 - FT, G1, t), g.alpha)
    local M = Gb.Mouth
    local half = math.min(siphon.GLEAM_SHARE * (M[3] - M[1]) * g.w / 2, self.room / (2 * math.sqrt(2)))
    if a <= 0 or half <= 0 then
      self.gleam:Hide()
    else
      local f = smoothstep(G0, G1, t)
      local u = M[1] + (M[3] - M[1]) * f
      local x = g.l + u * g.w
      local y = g.t - M[2] * g.h - siphon.RIM_SAG * g.h * math.sin(math.pi * f)
      local reach = half * math.sqrt(2)
      x, y = self:hold(x, y, reach, reach)
      self:turned(self.gleam, x, y, half, 2 * t)
      tint(self.gleam, self.gleamColor, a * strength)
    end
  end
  return g
end

function runProto:drawStream(t, g)
  local St = self.timing.Stream
  local FT = siphon.FADE_TIME
  local a = math.min(ramp(St.Time[1], St.Time[1] + FT, t), 1 - ramp(St.Time[2] + self.delay,
    St.Time[2] + self.delay + FT, t))
  local M = self.mouth
  local top = math.min(M.y + siphon.STREAM_LONG * self.gob.h, self.yt)
  local Gb = self.timing.Goblet
  local bottom = g.t - Gb.Bowl[2] * g.h
  if self.wine ~= nil then
    local Wn = self.timing.Wine
    local full = Wn.Full or siphon.WINE_FULL
    bottom = g.t - (Gb.Bowl[2] - (Gb.Bowl[2] - full) * self:levelAt(t)) * g.h
  end
  local W2 = math.min(St.Width * self.s / 2, (self.xr - self.xl) / 2)
  if a <= 0 or top - bottom <= EPS or W2 <= 0 then
    self.stream:Hide()
    return
  end
  local sway = siphon.STREAM_SWAY * self.s * math.sin(2 * math.pi * 1.7 * t)
  local tx = clamp(M.x + sway, self.xl + W2, math.max(self.xl + W2, self.xr - W2))
  local bx = clamp(M.x, self.xl + W2, math.max(self.xl + W2, self.xr - W2))
  local bw = W2 * siphon.STREAM_TAPER
  -- Its art flowing down (texture coordinates scrolling; loaded REPEAT down it).
  local len = top - bottom
  local v0 = -siphon.STREAM_FLOW * t
  local v1 = v0 + len / math.max(4 * W2, EPS)
  self:quad(self.stream, { x = tx - W2, y = top, u = 0, v = v0 }, { x = bx - bw, y = bottom, u = 0, v = v1 },
    { x = tx + W2, y = top, u = 1, v = v0 }, { x = bx + bw, y = bottom, u = 1, v = v1 })
  tint(self.stream, self.streamColor, a * self.strength)
end

function runProto:drawCells(t)
  local tc = self.tint
  for _, c in ipairs(self.cells) do
    local pts, a, _, _, x = self:cellAt(c, t)
    if c.wisp ~= nil then
      -- Its wisp: a soft light about it, coming up as it flies, never stronger than it (the gentler fade).
      local wa = math.min(a, siphon.WISP * math.sqrt(x))
      if wa <= 0 or t < c.depart then
        c.wisp:Hide()
      else
        local k = siphon.WISP_SCALE
        local mx, my = 0, 0
        for _, p in ipairs(pts) do mx, my = mx + p.x / 4, my + p.y / 4 end
        local w = {}
        for i, p in ipairs(pts) do
          w[i] = { x = mx + (p.x - mx) * k, y = my + (p.y - my) * k, u = (i == 3 or i == 4) and 1 or 0,
            v = (i == 2 or i == 4) and 1 or 0 }
        end
        self:fit(w)
        self:quad(c.wisp, w[1], w[2], w[3], w[4])
        tint(c.wisp, c.wispColor, wa * self.strength)
      end
    end
    if a <= 0 then
      c.texture:Hide()
    else
      -- Once it has left, over the cells still lying and the wine and behind the goblet's glass (it pours in past the
      -- rim, the goblet always seen); under them before (by its time: a run may be drawn at any time).
      local flying = t >= c.depart
      if flying ~= c.flying then
        c.flying = flying
        c.texture:SetDrawLayer("ARTWORK", flying and LAYERS.flying or LAYERS.cell)
      end
      -- Held whole inside the body grown by Margin (a backstop for its stretched, turned corners).
      local q = {}
      for i, p in ipairs(pts) do
        q[i] = { x = p.x, y = p.y, u = p.u, v = p.v }
      end
      self:fit(q)
      self:quad(c.texture, q[1], q[2], q[3], q[4])
      local cc = c.color
      c.texture:SetVertexColor(lerp(cc[1], tc[1], x), lerp(cc[2], tc[2], x), lerp(cc[3], tc[3], x),
        cc[4] * a * self.strength)
    end
  end
end

function runProto:drawClose(t)
  if self.goblet == nil then
    return
  end
  self:drawCells(t)
  local g = self:drawGoblet(t)
  if self.stream ~= nil then
    self:drawStream(t, g)
  end
  self:drawMotes(t, self.strength)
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
  siphon.living[self] = true
  local driver = siphon:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      siphon:Step(elapsed)
    end)
  end
end

function siphon:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

siphon.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = siphon.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function siphon:Step(elapsed)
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
  siphon.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(siphon.pool, t)
  end
  self.spark, self.flare, self.sigil, self.goblet, self.glow, self.wine, self.meniscus, self.stream, self.gleam =
    nil, nil, nil, nil, nil, nil, nil, nil, nil
  self.tracers, self.heads, self.veins, self.fill, self.motes, self.cells, self.taken = {}, {}, {}, {}, {}, {}, {}
  self.own = {}
end

siphon:Init()
