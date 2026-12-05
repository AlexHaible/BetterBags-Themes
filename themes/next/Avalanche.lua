local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no avalanche then, and HeraldHooks, finding no engine, leaves every panel
-- alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Avalanche opens a Next panel as a giant moose antler grows into the window's frame: its burr pushes up at the
-- body's bottom inner corner with a puff of bone dust, its beam grows up the inner side, sweeps round the top inner
-- corner and along the top, tapering, tines budding off it and growing out (a crown), its palm unfolding over the top
-- outer corner; then its carved runes light river-turquoise from burr to palm, and the body's own art grows in from the
-- antler outward. It closes the panel as an avalanche rolls down and buries it: the bag shudders as the mountain rumbles
-- and snow sifts from its top; a wall of billowing snow rolls down from the top gathering speed, knocking the body's
-- cells loose and carrying them down, drogbar boulders bouncing ahead of it; snow piles up into a drift at the bottom
-- that buries the last of it; a powder cloud blows up and hangs, ice glinting, and drift and powder fade away
-- (Panel.Avalanche; the Races - Highmountain theme).
-- The sibling of Herald.lua ... Siphon.lua: the same contract, driven by HeraldHooks, the same means (pooled 1 x 1
-- quads on its own layer, DIALOG level 53, over every panel, their corners moved with SetVertexOffset; the calls
-- Siphon makes: style:TexturePath and style:RGBA (BetterBags next/style.lua: RGBA at line 172, TexturePath at 202),
-- SetTexture with both wrap modes (CLAMP and REPEAT, the client's WRAPMODE values, Blizzard_SharedXML/UI.xsd),
-- SetBlendMode, SetVertexColor, SetVertexOffset, SetTexCoord's eight numbers, SetDrawLayer, SetSnapToPixelGrid and
-- SetTexelSnappingBias; the body's rect only through panel:BodyRect(), its side through panel.side). Its one gradient
-- (SetGradient with style:CreateColor, BetterBags next/style.lua line 188, as Stampede's kodo) fades the beam's chain in
-- along its length; a pooled texture's gradient is cleared by SetVertexColor. Nothing is cut: every moving thing's path
-- ends inside the body grown by Margin.
--
-- Art is drawn for a panel on the right of the screen, whose inner side (away from its screen edge) is the body's left:
-- the antler grows from the body's bottom left, up its left side and along its top to the right. On a panel on the left
-- everything is mirrored about the middle of the body, the art of what tiles the body (from where the panel's own fill
-- starts, FillRect) kept the right way round.
--
-- Every fade is by time (at least FADE_TIME, over several frames at 30 a second: the Tauren reviews), never from
-- nothing to full in a frame; where two fades meet the gentler is taken (their least), never their product. Every eased
-- growth (the burr, a tine, the palm, the front's puffs, the drift) is at least PANEL_FADE long (Check), so no part
-- grows by more than 0.35 of its size a frame at 30 a second. Everything travelling (the beam's tip, a tine's tip, a
-- knocked cell, a puff, a boulder, a mote) is bounded in its whole speed, across and down together, by TRAVEL_SPEED
-- (scaled): the beam's growth and the front are drawn out when they would be faster (and everything after them with
-- them: the run's delay), the rest thrown slower. Nothing is cut at the body grown by Margin: what moves ends its path
-- inside it and fades evenly by time over FADE_TIME before its path ends (the Troll frog's rule). A body of nothing
-- draws nothing out of it and divides by nothing.
--
-- Opening (Grow):
--   The way: from the body's bottom inner corner up its inner side, round its top inner corner on a quarter circle
--     BEAM_ARC across (scaled; less on a small body), along its top to where the palm takes over (short of the top outer
--     corner by the palm's width, inside the body grown by Margin); held in by what of the beam's art would leave the
--     body grown by Margin (and the beam drawn no wider than the room left).
--   The burr (Burr): Texture, Size across, at the way's start, pushing up from BURR_RISE of its half size below it and
--     swelling from BURR_FROM of its size by smoothstep over Time, in over FADE_TIME from Time's start.
--   The beam (Beam): Texture (beam.png: bone running left to right, tiled along the way; Band its bone's share of the
--     canvas's height) as a chain of BEAM_SEGS quads along the way (SIDE_SEGS up the side, ARC_SEGS round the corner,
--     TOP_SEGS along the top), Width wide from its base to its end (tapering, the canvas Width / Band tall), the art's u a
--     fixed function of the distance along the way (a repeat every BEAM_ASPECT of the canvas's height), so no seam moves
--     as it grows; the tip (Tip, tip.png, a square canvas whose point is TipEnd across) at the growing end, its back on
--     the way over the chain's end (bending round the corner with it), growing out by smoothstep over at least
--     PANEL_FADE from Time's start and less while it comes out of the burr. The tip goes p(u) = (1 - BEAM_EASE) u +
--     BEAM_EASE (1 - (1 - u)^2) of the way u of the way through Time: fast, then easing; drawn out where any corner of
--     the tip or the chain would pass TRAVEL_SPEED (its fastest 1 + BEAM_EASE times its mean along the side and top;
--     round the corner, where the corners swing round the arc faster than the way's point, from where it reaches the
--     arc), and everything after with it (the run's delay). The chain fades in by time where it reached, evenly along its length:
--     each quad a gradient from its start's strength to its drawn end's, each point in over FADE_TIME from when the
--     chain reached it.
--   The tines (Tines): Count of them, rooted along the way from TINE_FROM to TINE_TO of it, each budding as the tip
--     passes its root and growing over Time (smoothstep: longer where its tip would pass TRAVEL_SPEED) to its length, from
--     Length's least to its most by CROWN (longest about the top inner corner: a crown), from TINE_W0 of its Width; each
--     points out from the way (out from the inner side, up from the top) turned Lean of a right angle toward up the side
--     and back along the top (turning evenly round the corner, give or take TINE_JITTER), its length cut where it would
--     leave the body grown by Margin; in over FADE_TIME.
--   The palm (Palm): Texture (a canvas twice as wide as tall, its root on its left middle), Size wide (at most what the
--     body grown by Margin holds), at the way's end over the top outer corner, unfolding from its root by smoothstep over
--     Time (by its texture coordinates: its art shown from its root out; from PALM_FROM of its height) and turning
--     PALM_TURN into place; in over FADE_TIME.
--   The runes (Runes): Texture (ADD: the carvings alone on the beam's band) over each quad of the chain once grown, lit
--     in a wave from the burr to the palm over Time (longer where it would run faster than TRAVEL_SPEED), each in over
--     FADE_TIME as the wave reaches its middle, breathing (RUNE_BREATH deep, RUNE_RATE a second).
--   The fill (Fill): the body's own art (Texture, where it lies at rest, Tile: the body art's file size, as the panel's
--     fill tiles it) as a grid of cells about Cell across (at most FILL_CELLS, larger when needed; one for a body of
--     nothing) that tile the body exactly. Each comes in over FILL_IN (at least FADE_TIME) from Tint to its Color and from
--     FILL_FROM of its size, from the later of when the antler nearest it grew there and FILL_SHAPE of its distance from
--     the antler through Time, never past Time's end less FILL_IN.
--   The dust (Dust): a third puffed out of the burr as it pushes up, the rest shed from the growing tip, drifting down;
--     each Size across, in a colour of Colors, drifting at Drift and slowing to a stop over its Life (p0 + v Life
--     (x - x^2 / 2), x its share of its life), turning, in over FADE_TIME and out over the FADE_TIME before its path ends
--     where it would leave the body grown by Margin (thrown slower where that would come within 2 FADE_TIME).
--   The panel shows under it over Reveal; the antler and the fill fade over Away (shifted by the run's delay).
--
-- Closing (Bury; the panel fades over Vanish and hides at Hide):
--   The body (Body): its own art (Tile) over In (linear, at least FADE_TIME: it covers the panel's items), where it lies,
--     as a lattice of cells about Cell across (at most MAX_CELLS, larger when needed; one for a body of nothing), their
--     inner corners moved up to Jitter of a cell (those on an edge only along it), so they tile the body exactly.
--   The rumble (Rumble): over Time the cells shudder where they lie, as one (every cell still in place by the same
--     offset, so the corners neighbours share stay shared: shaking each its own way, even a little out of step, opened
--     seams the world showed through once the panel hid), Tremble across (scaled; no faster than keeps TRAVEL_SPEED),
--     more and more, TREMBLE_RATE a second, until knocked loose; Sift flakes of snow (Texture, Color,
--     Size, else SIFT_SIZE) trickle from the top edge over Time, falling SIFT_FALL a second and slowing, living SIFT_LIFE.
--   The front (Front): its leading line comes down from the body's top to its bottom over Time, slow off the top and
--     gathering speed: (1 - FRONT_EASE) u + FRONT_EASE u^2 of the way u of the way through Time, drawn out where its
--     fastest (or a puff's) would pass TRAVEL_SPEED (and everything after with it: the run's delay). Count puffs
--     (Textures in turn, else Texture) spread evenly across what holds them, each between Size across, from up to PUFF_LAG of its half size
--     above the top (rising a little behind the line) down onto the drift's crest at the front's end, those across the
--     sides spilling PUFF_SPILL of their half size out past them (inside the body grown by Margin), bobbing Billow
--     (BILLOW_RATE a second), rocking up to PUFF_TILT either way (so each reaches PUFF_REACH of its half size), swelling
--     from PUFF_FROM of their size; those lowest in the wall (under SHADOW_LAG of it) in Colors' second colour (the
--     shadowed churn at its foot), the rest in its first; in over FADE_TIME from Time's start; spent on the drift, each
--     fades over the PUFF_OUT after the front's end (into the powder).
--   The cells: each knocked loose as the front's line reaches its top and carried down with it from where it shook (under
--     its wall, swallowed), tumbling (CELL_SPIN), tinting to snow (Front's first colour), its path ending CELL_LIFE later
--     or where its middle would pass the body's bottom (under the drift) or its corners the body grown by Margin (drawn
--     out to 2 FADE_TIME where that is sooner: it slows; one already lower stays), fading evenly over the FADE_TIME
--     before.
--   The boulders (Rocks): Count, Textures in turn, each between Size across, set off ahead of the front's line from
--     ROCK_FROM to ROCK_TO of its time, falling (ROCK_G, no faster than ROCK_FALL of TRAVEL_SPEED), bouncing once on the
--     drift (landing a little into its soft crest, where the drift is as it lands) (Bounce of its speed) and rolling out toward the nearer side (ROCK_ROLL a second), turning Spin a second; its
--     path ending where it would leave the body grown by Margin or ROCK_LIFE after it set off, fading over the FADE_TIME
--     before.
--   The drift (Drift): Texture (drift.png, twice as wide as tall, its crest along its top, tiled across), across the body
--     grown by Margin from the body's bottom up to its level: Height of the body's height by smoothstep over Time (from
--     the front's start, full no sooner than its end: Check), then settling Settle of it over DRIFT_SETTLE; its crest
--     always at its top (texture coordinates); in over FADE_TIME, out over Out.
--   The powder (Powder): Count puffs blown up off the drift's crest as the front ends, rising at Rise and drifting at
--     Drift, as motes, gone by Out's end. The glints (Glints): Count ice crystals sparkling in it, as motes.
--   Everything after the front is later by the run's delay.
--
-- A run keeps the theme's spec, its art and its colors as it began; the close draws at the panel's strength as it began.
-- ClearTime(phase, panel) is an upper bound on when the phase's last part has gone for that panel's body (see it below);
-- a run lingers until its own clear time (run.clear), which also covers whatever a speed bound drew out.
local avalanche = {}
ns.Avalanche = avalanche
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, avalanche)

avalanche.Random = math.random
avalanche.BUDGET = 0.95
-- A window a part lights or moves over is at least this long (shorter, it went from nothing to full in one frame).
avalanche.MIN_SPAN = 0.03
-- Every fade by time takes at least this long: linear, under 0.3 of a part's strength a frame at 30 frames a second.
avalanche.FADE_TIME = 0.12
-- The panel's own alpha (Draw's return) comes and goes by smoothstep over Reveal and Vanish, at least this long:
-- smoothstep's steepest is 1.5 a span, 0.333 of it a frame at 30 a second. Every eased growth is held to it too.
avalanche.PANEL_FADE = 0.15
-- Anything travelling, across and down together, at most this many units a second (scaled).
avalanche.TRAVEL_SPEED = 5000
avalanche.MAX_MOTES = 40
avalanche.MAX_TINES = 10
avalanche.MAX_PUFFS = 32
avalanche.MAX_ROCKS = 8
-- What a run takes, worst case, for any data Check takes: the open, OPEN_PARTS (the burr, the tip, the palm, a beam
-- quad and a rune quad for each of BEAM_SEGS), at most FILL_CELLS fill cells and the tines and dust together at most
-- OPEN_EXTRA (Check), 31 + 36 + 32 = 99, under 100; the close, at most MAX_CELLS cells, CLOSE_PARTS (the drift) and
-- the puffs, boulders, sift, powder and glints together at most CLOSE_EXTRA (Check, whichever of them it has),
-- 64 + 1 + 98 = 163, under 164.
avalanche.SIDE_SEGS = 6
avalanche.ARC_SEGS = 4
avalanche.TOP_SEGS = 4
avalanche.BEAM_SEGS = 14
avalanche.OPEN_PARTS = 31
avalanche.FILL_CELLS = 36
avalanche.OPEN_EXTRA = 32
avalanche.MAX_CELLS = 64
avalanche.CLOSE_PARTS = 1
avalanche.CLOSE_EXTRA = 98
-- The least Bag Scale BetterBags allows (its slider, config/catalog.lua: min = 50): ClearTime with no body assumes it.
avalanche.LEAST_SCALE = 0.5
-- The burr.
avalanche.BURR_FROM = 0.4
avalanche.BURR_RISE = 0.6
-- The beam: beam.png is 256 x 64 (a repeat every 4 of its height along it), tip.png 64 x 64.
avalanche.BEAM_EASE = 0.5
avalanche.BEAM_ARC = 44
avalanche.BEAM_ASPECT = 4
avalanche.TIP_ASPECT = 1
-- The chain runs on under the tip by this share of the tip's length past its back.
avalanche.TIP_LEAD = 0.1
-- The tines.
avalanche.TINE_FROM = 0.2
avalanche.TINE_TO = 0.86
avalanche.TINE_W0 = 0.4
avalanche.TINE_JITTER = 0.08
avalanche.CROWN = 0.3
-- The palm (palm.png is 256 x 128).
avalanche.PALM_ASPECT = 2
avalanche.PALM_FROM = 0.55
avalanche.PALM_TURN = 0.15
-- The runes.
avalanche.RUNE_BREATH = 0.25
avalanche.RUNE_RATE = 1.2
-- The fill.
avalanche.FILL_IN = 0.14
avalanche.FILL_SHAPE = 0.8
avalanche.FILL_FROM = 0.9
-- The rumble.
avalanche.TREMBLE_RATE = 17
avalanche.SIFT_FALL = 60
avalanche.SIFT_LIFE = { 0.5, 0.9 }
avalanche.SIFT_SIZE = { 4, 9 }
-- The front (drift.png is 256 x 128).
avalanche.FRONT_EASE = 0.7
avalanche.PUFF_FROM = 0.6
avalanche.PUFF_LAG = 2.5
avalanche.PUFF_SPILL = 0.25
avalanche.PUFF_SPIN = 0.5
-- A puff rocks no more than this either way (radians), so its quad reaches PUFF_REACH of its half size from its middle.
avalanche.PUFF_TILT = 0.25
avalanche.PUFF_REACH = math.cos(0.25) + math.sin(0.25)
avalanche.BILLOW_RATE = 1.3
avalanche.SHADOW_LAG = 0.3
-- Spent, a puff lies on the drift this long after the front's end, fading over all of it (into the powder).
avalanche.PUFF_OUT = 0.3
-- The cells.
avalanche.CELL_LIFE = 0.4
avalanche.CELL_SPIN = 2.5
-- The boulders.
avalanche.ROCK_G = 2600
avalanche.ROCK_FALL = 0.6
avalanche.ROCK_ROLL = 420
avalanche.ROCK_LIFE = 0.9
avalanche.ROCK_FROM = 0.05
avalanche.ROCK_TO = 0.55
-- The drift.
avalanche.DRIFT_ASPECT = 2
avalanche.DRIFT_SETTLE = 0.25

avalanche.KEYS = { Open = true, Close = true }
avalanche.OPEN_KEYS = { Reveal = true, Away = true, Margin = true, Burr = true, Beam = true, Tines = true, Palm = true,
  Runes = true, Fill = true, Dust = true }
avalanche.BURR_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Time = true }
avalanche.BEAM_KEYS = { Texture = true, Tip = true, Color = true, Alpha = true, BlendMode = true, Width = true,
  Time = true, Band = true, TipEnd = true }
avalanche.TINES_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Length = true,
  Width = true, Time = true, Lean = true }
avalanche.PALM_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Time = true }
avalanche.RUNES_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Time = true }
avalanche.FILL_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, Cell = true,
  Time = true, Tint = true }
avalanche.DUST_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Life = true, Drift = true }
avalanche.CLOSE_KEYS = { Hide = true, Vanish = true, Margin = true, Rumble = true, Body = true, Front = true,
  Rocks = true, Drift = true, Powder = true, Glints = true }
avalanche.RUMBLE_KEYS = { Time = true, Tremble = true, Sift = true, Texture = true, Color = true, Alpha = true,
  BlendMode = true, Size = true }
avalanche.BODY_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, In = true, Cell = true,
  Jitter = true }
avalanche.FRONT_KEYS = { Texture = true, Textures = true, Colors = true, Alpha = true, BlendMode = true, Count = true,
  Size = true, Time = true, Billow = true }
avalanche.ROCKS_KEYS = { Textures = true, Color = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Bounce = true, Spin = true }
avalanche.DRIFT_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Height = true, Time = true,
  Settle = true, Out = true }
avalanche.POWDER_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Life = true, Rise = true, Drift = true }
avalanche.GLINTS_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Life = true }

local N, SIZE, WINDOW, NAMES = "number", "size", "window", "names"
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Burr = "Open.Burr", Beam = "Open.Beam", Tines = "Open.Tines",
    Palm = "Open.Palm", Runes = "Open.Runes", Fill = "Open.Fill", Dust = "Open.Dust" },
    kinds = { Reveal = WINDOW, Away = WINDOW, Margin = "nonnegative?" } },
  ["Open.Burr"] = { keys = "BURR_KEYS", kinds = { Texture = "texture", Alpha = N, Size = "positive", Time = WINDOW } },
  ["Open.Beam"] = { keys = "BEAM_KEYS", kinds = { Texture = "texture", Tip = "texture", Alpha = N, Width = "pair",
    Time = WINDOW, Band = "band?", TipEnd = "most?" } },
  ["Open.Tines"] = { keys = "TINES_KEYS", kinds = { Texture = "texture", Alpha = N, Count = "count", Length = SIZE,
    Width = "positive", Time = "positive", Lean = "share?" } },
  ["Open.Palm"] = { keys = "PALM_KEYS", kinds = { Texture = "texture", Alpha = N, Size = "positive", Time = WINDOW } },
  ["Open.Runes"] = { keys = "RUNES_KEYS", kinds = { Texture = "texture", Alpha = N, Time = WINDOW } },
  ["Open.Fill"] = { keys = "FILL_KEYS", kinds = { Texture = "texture", Alpha = N, Tile = "positive?",
    Cell = "positive", Time = WINDOW } },
  ["Open.Dust"] = { keys = "DUST_KEYS", kinds = { Texture = "texture", Colors = NAMES, Alpha = N, Count = "count",
    Size = SIZE, Life = "life", Drift = "nonnegative?" } },
  Close = { keys = "CLOSE_KEYS", parts = { Rumble = "Close.Rumble", Body = "Close.Body", Front = "Close.Front",
    Rocks = "Close.Rocks", Drift = "Close.Drift", Powder = "Close.Powder", Glints = "Close.Glints" },
    kinds = { Hide = N, Vanish = WINDOW, Margin = "nonnegative?" } },
  ["Close.Rumble"] = { keys = "RUMBLE_KEYS", kinds = { Time = WINDOW, Tremble = "nonnegative?", Sift = "count?",
    Texture = "texture?", Alpha = N, Size = "size?" } },
  ["Close.Body"] = { keys = "BODY_KEYS", kinds = { Texture = "texture", Alpha = N, Tile = "positive?", In = WINDOW,
    Cell = "positive", Jitter = "jitter?" } },
  ["Close.Front"] = { keys = "FRONT_KEYS", kinds = { Texture = "texture?", Textures = "textures", Colors = NAMES,
    Alpha = N, Count = "count", Size = SIZE, Time = WINDOW, Billow = "nonnegative?" } },
  ["Close.Rocks"] = { keys = "ROCKS_KEYS", kinds = { Textures = "textures", Alpha = N, Count = "count", Size = SIZE,
    Bounce = "share?", Spin = "nonnegative?" } },
  ["Close.Drift"] = { keys = "DRIFT_KEYS", kinds = { Texture = "texture", Alpha = N, Height = "most", Time = WINDOW,
    Settle = "share?", Out = WINDOW } },
  ["Close.Powder"] = { keys = "POWDER_KEYS", kinds = { Texture = "texture", Colors = NAMES, Alpha = N,
    Count = "count", Size = SIZE, Life = "life", Rise = "number?", Drift = "nonnegative?" } },
  ["Close.Glints"] = { keys = "GLINTS_KEYS", kinds = { Texture = "texture", Colors = NAMES, Alpha = N,
    Count = "count", Size = SIZE, Life = "life" } },
}

local function add(list, path, needs)
  for _, need in ipairs(needs) do
    table.insert(list, { path .. "." .. need[1], need[2] })
  end
end

local NEEDS = { { "Open.Reveal", WINDOW }, { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW } }
add(NEEDS, "Open.Burr", { { "Texture", "texture" }, { "Size", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Open.Beam", { { "Texture", "texture" }, { "Tip", "texture" }, { "Width", "pair" }, { "Time", WINDOW } })
add(NEEDS, "Open.Tines", { { "Texture", "texture" }, { "Count", "count" }, { "Length", SIZE }, { "Width", "positive" },
  { "Time", "positive" } })
add(NEEDS, "Open.Palm", { { "Texture", "texture" }, { "Size", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Open.Runes", { { "Texture", "texture" }, { "Time", WINDOW } })
add(NEEDS, "Open.Fill", { { "Texture", "texture" }, { "Cell", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Open.Dust", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE }, { "Life", "life" } })
add(NEEDS, "Close.Rumble", { { "Time", WINDOW } })
add(NEEDS, "Close.Body", { { "Texture", "texture" }, { "In", WINDOW }, { "Cell", "positive" } })
add(NEEDS, "Close.Front", { { "Count", "count" }, { "Size", SIZE }, { "Time", WINDOW } })
add(NEEDS, "Close.Rocks", { { "Textures", "textures" }, { "Count", "count" }, { "Size", SIZE } })
add(NEEDS, "Close.Drift", { { "Texture", "texture" }, { "Height", "most" }, { "Time", WINDOW }, { "Out", WINDOW } })
add(NEEDS, "Close.Powder", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE }, { "Life", "life" } })
add(NEEDS, "Close.Glints", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE }, { "Life", "life" } })

local MESSAGES = {
  [N] = "a number",
  [SIZE] = "two numbers more than nothing, the first no larger",
  ["size?"] = "two numbers more than nothing, the first no larger",
  [WINDOW] = "two numbers from 0, the first earlier",
  [NAMES] = "palette names",
  pair = "two numbers more than nothing",
  ["band?"] = "two shares (top and bottom of its canvas), each from 0 to 1, the first smaller",
  ["share?"] = "a share from 0, below 1",
  ["jitter?"] = "a share from 0, below a half",
  most = "a share more than nothing, at most 1",
  ["most?"] = "a share more than nothing, at most 1",
  count = "a whole number from 0",
  ["count?"] = "a whole number from 0",
  positive = "more than nothing",
  ["positive?"] = "more than nothing",
  ["nonnegative?"] = "no less than nothing",
  ["number?"] = "a number",
  life = "more than nothing, or two numbers more than nothing, the first no larger",
  texture = "a texture",
  ["texture?"] = "a texture",
  textures = "a list of textures",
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
  if kind == N then
    return type(v) == "number"
  elseif kind == SIZE then
    return two and v[1] > 0 and v[1] <= v[2]
  elseif kind == "size?" then
    return v == nil or (two and v[1] > 0 and v[1] <= v[2])
  elseif kind == WINDOW then
    return two and v[1] >= 0 and v[1] < v[2]
  elseif kind == "pair" then
    return two and v[1] > 0 and v[2] > 0
  elseif kind == "band?" then
    return v == nil or (type(v) == "table" and unit(v[1]) and unit(v[2]) and v[1] < v[2])
  elseif kind == "life" then
    return (type(v) == "number" and v > 0) or (two and v[1] > 0 and v[1] <= v[2])
  elseif kind == "share?" then
    return v == nil or (type(v) == "number" and v >= 0 and v < 1)
  elseif kind == "jitter?" then
    return v == nil or (type(v) == "number" and v >= 0 and v < 0.5)
  elseif kind == "most" then
    return type(v) == "number" and v > 0 and v <= 1
  elseif kind == "most?" then
    return v == nil or (type(v) == "number" and v > 0 and v <= 1)
  elseif kind == "count" then
    return count(v)
  elseif kind == "count?" then
    return v == nil or count(v)
  elseif kind == "positive" then
    return type(v) == "number" and v > 0
  elseif kind == "positive?" then
    return v == nil or (type(v) == "number" and v > 0)
  elseif kind == "nonnegative?" then
    return v == nil or (type(v) == "number" and v >= 0)
  elseif kind == "number?" then
    return v == nil or type(v) == "number"
  elseif kind == "texture" then
    return isTexture(v)
  elseif kind == "texture?" then
    return v == nil or isTexture(v)
  elseif kind == "textures" then
    if type(v) ~= "table" or #v == 0 then return false end
    for _, item in ipairs(v) do
      if not isTexture(item) then return false end
    end
    return true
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
local ART_KEYS = { "Texture", "Tip" }
local ART_LISTS = { "Textures" }
local COLOR_KEYS = { "Color", "Tint" }

-- Check returns what a Panel.Avalanche gets wrong, each as "Panel.Avalanche.<path>: problem" (unknown keys, non-tables,
-- kinds, what a run needs, parts without what they belong to, art and colours its theme lacks; the open's Reveal by
-- BUDGET and at least PANEL_FADE, Away from Reveal's end and at least FADE_TIME, the beam from the burr's start, the
-- tines grown by Reveal's start, the palm and runes from the beam's end, the fill from the beam's start and in by
-- Reveal's start and at least FILL_IN; the close's Vanish by Hide and at least PANEL_FADE, the body up by Vanish's start
-- over at least FADE_TIME, the front from Vanish's end and the rumble's start, the drift from the front's start and full
-- no sooner than its end, Out from the drift full and at least FADE_TIME; every eased growth at least PANEL_FADE; the
-- caps, each part's and together; MIN_SPAN for every window a part lights or moves over; lives of 2 FADE_TIME); empty for
-- one with nothing wrong. Bad data is refused here rather than drawn some way: the hooks turn themselves off for the
-- session on any failure in a run. Names are read against theme's Palette and Textures (the theme in use, NextStyle's,
-- when none is given); a file by path or ID, or a colour given outright, is what it is.
---@param spec table
---@param theme? table
---@return string[]
function avalanche:Check(spec, theme)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Avalanche." .. path .. ": " .. text)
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
  local function art(path, v)
    if type(v) == "string" and textures[v] == nil and not v:find("[\\/]") then
      problem(path, "no texture named " .. v)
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
        if keys[k] then art(path .. "." .. k, node[k]) end
      end
      for _, k in ipairs(ART_LISTS) do
        if keys[k] and type(node[k]) == "table" then
          for _, v in ipairs(node[k]) do art(path .. "." .. k, v) end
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
    return { "Panel.Avalanche: a table" }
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
  local function number(node, name)
    return node ~= nil and type(node[name]) == "number" and finite(node[name]) and node[name] or 0
  end
  local FT, PF = self.FADE_TIME, self.PANEL_FADE

  local O = part(spec, "Open")
  local reveal = O and win(O, "Reveal")
  if reveal and reveal[2] > self.BUDGET then
    problem("Open.Reveal", "ends by " .. self.BUDGET .. ", the second a bank waits for its panel")
  end
  local Bu, Be, Ti, Pa, Ru, Fi, Du = part(O, "Burr"), part(O, "Beam"), part(O, "Tines"), part(O, "Palm"),
    part(O, "Runes"), part(O, "Fill"), part(O, "Dust")
  if (Bu or Be) and not named["Open.Away"] and not fits(WINDOW, O.Away) then
    problem("Open.Away", MESSAGES[WINDOW])
  end
  needs(O, "Beam", "Burr", "Open.Beam", "it grows out of the burr")
  needs(O, "Tines", "Beam", "Open.Tines", "they bud off the beam")
  needs(O, "Palm", "Beam", "Open.Palm", "it unfolds at the beam's end")
  needs(O, "Runes", "Beam", "Open.Runes", "they are carved on the beam")
  needs(O, "Fill", "Beam", "Open.Fill", "it grows in from the antler")
  needs(O, "Dust", "Beam", "Open.Dust", "the growing antler sheds it")
  local burr, beam, palm, runes, fill = win(Bu, "Time"), win(Be, "Time"), win(Pa, "Time"), win(Ru, "Time"),
    win(Fi, "Time")
  long(Bu, "Time", "Open.Burr.Time", PF)
  long(Be, "Time", "Open.Beam.Time")
  -- The beam tapers: the speed bound sizes the tip from the base's width (the second bug review: widening, its tip
  -- outran TRAVEL_SPEED).
  if type(Be) == "table" and type(Be.Width) == "table" and type(Be.Width[1]) == "number"
    and type(Be.Width[2]) == "number" and Be.Width[2] > Be.Width[1] then
    problem("Open.Beam.Width", "no wider at its end than at its base")
  end
  long(Pa, "Time", "Open.Palm.Time", PF)
  long(Ru, "Time", "Open.Runes.Time")
  if beam and burr and before(beam[1], burr[1]) then
    problem("Open.Beam.Time", "from the burr's start")
  end
  if ok(Ti, "Time", "positive") then
    if Ti.Time < PF - EPS then
      problem("Open.Tines.Time", "at least " .. PF .. " long")
    end
    if beam and reveal and beam[2] + Ti.Time > reveal[1] + EPS then
      problem("Open.Tines.Time", "grown by Reveal's start")
    end
  end
  if palm and beam and before(palm[1], beam[2]) then
    problem("Open.Palm.Time", "from the beam's end")
  end
  if runes and beam and before(runes[1], beam[2]) then
    problem("Open.Runes.Time", "from the beam's end")
  end
  if fill then
    if beam and before(fill[1], beam[1]) then
      problem("Open.Fill.Time", "from the beam's start")
    end
    if reveal and before(reveal[1], fill[2]) then
      problem("Open.Fill.Time", "in by Reveal's start")
    end
    if span(fill) < self.FILL_IN - EPS then
      problem("Open.Fill.Time", "at least " .. self.FILL_IN .. " long")
    end
  end
  most(Ti, "Count", "Open.Tines.Count", self.MAX_TINES)
  most(Du, "Count", "Open.Dust.Count", self.MAX_MOTES)
  if ok(Du, "Count", "count") and not named["Open.Dust.Count"] then
    local tines = ok(Ti, "Count", "count") and Ti.Count or 0
    if tines + Du.Count > self.OPEN_EXTRA then
      problem("Open.Dust.Count", "at most " .. self.OPEN_EXTRA .. " with the tines")
    end
  end
  short(Du, "Life", "Open.Dust.Life", 2 * FT)
  if reveal and fits(WINDOW, O.Away) and O.Away[1] < reveal[2] - EPS then
    problem("Open.Away", "from no earlier than Reveal's end")
  end
  -- The panel's title, buttons and items come out from under the fill over Away (Troll review 2).
  long(O, "Away", "Open.Away", FT)
  long(O, "Reveal", "Open.Reveal", PF)

  local C = part(spec, "Close")
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide + EPS then
    problem("Close.Vanish", "ends by Hide")
  end
  long(C, "Vanish", "Close.Vanish", PF)
  local Rm, Bd, Fr, Rk, Dr, Pw, Gl = part(C, "Rumble"), part(C, "Body"), part(C, "Front"), part(C, "Rocks"),
    part(C, "Drift"), part(C, "Powder"), part(C, "Glints")
  needs(C, "Body", "Front", "Close.Body", "the front knocks it loose")
  needs(C, "Front", "Body", "Close.Front", "it buries the body")
  needs(C, "Rumble", "Body", "Close.Rumble", "the body shudders")
  needs(C, "Rocks", "Front", "Close.Rocks", "they tumble ahead of the front")
  needs(C, "Drift", "Front", "Close.Drift", "the front piles it up")
  needs(C, "Powder", "Drift", "Close.Powder", "it blows up off the drift")
  needs(C, "Glints", "Drift", "Close.Glints", "they sparkle in the powder over the drift")
  if Fr and Fr.Texture == nil and Fr.Textures == nil then
    problem("Close.Front.Textures", "a texture or a list of them")
  end
  if Rm and number(Rm, "Sift") > 0 and Rm.Texture == nil then
    problem("Close.Rumble.Texture", "a texture")
  end
  local vanish = C and win(C, "Vanish")
  local rumble, front, drift = win(Rm, "Time"), win(Fr, "Time"), win(Dr, "Time")
  long(Bd, "In", "Close.Body.In", FT)
  if win(Bd, "In") and vanish and Bd.In[2] > vanish[1] + EPS then
    problem("Close.Body.In", "up by Vanish's start")
  end
  long(Rm, "Time", "Close.Rumble.Time")
  long(Fr, "Time", "Close.Front.Time", PF)
  long(Dr, "Time", "Close.Drift.Time", PF)
  long(Dr, "Out", "Close.Drift.Out", FT)
  if front and vanish and before(front[1], vanish[2]) then
    -- A cell knocked loose would uncover the panel under it while it still shows (the advisor's finding).
    problem("Close.Front.Time", "from Vanish's end")
  end
  if front and rumble and before(front[1], rumble[1]) then
    problem("Close.Front.Time", "from the rumble's start")
  end
  if drift and front then
    if before(drift[1], front[1]) then
      problem("Close.Drift.Time", "from the front's start")
    end
    if before(drift[2], front[2]) then
      problem("Close.Drift.Time", "full no sooner than the front's end")
    end
  end
  if drift and win(Dr, "Out") and before(Dr.Out[1], drift[2]) then
    problem("Close.Drift.Out", "from the drift full")
  end
  most(Fr, "Count", "Close.Front.Count", self.MAX_PUFFS)
  most(Rk, "Count", "Close.Rocks.Count", self.MAX_ROCKS)
  most(Rm, "Sift", "Close.Rumble.Sift", self.MAX_MOTES)
  most(Pw, "Count", "Close.Powder.Count", self.MAX_MOTES)
  most(Gl, "Count", "Close.Glints.Count", self.MAX_MOTES)
  -- Together, whichever of them the close has (left out, a part counts nothing): named on the last of them it has.
  local extra, lastExtra = 0, nil
  for _, n in ipairs({ { Fr, "Count", "Close.Front.Count" }, { Rk, "Count", "Close.Rocks.Count" },
    { Rm, "Sift", "Close.Rumble.Sift" }, { Pw, "Count", "Close.Powder.Count" }, { Gl, "Count", "Close.Glints.Count" } }) do
    if ok(n[1], n[2], "count") then
      extra, lastExtra = extra + n[1][n[2]], n[3]
    end
  end
  if lastExtra ~= nil and not named[lastExtra] and extra > self.CLOSE_EXTRA then
    problem(lastExtra, "at most " .. self.CLOSE_EXTRA .. " with the puffs, rocks, sift, powder and glints")
  end
  short(Pw, "Life", "Close.Powder.Life", 2 * FT)
  short(Gl, "Life", "Close.Glints.Life", 2 * FT)
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4

---@class NextAvalancheRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesAvalancheRun')
end

function avalanche:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function avalanche:Spec()
  return style.Theme.Panel.Avalanche or nil
end

function avalanche:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function avalanche:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

function avalanche:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function avalanche:OpenTime()
  return self:OpenLock()
end

function avalanche:CloseTime()
  return self:Spec().Close.Hide
end

local newRun

-- ClearTime(phase, panel) is when the phase's last part has gone, for the panel's body: no run lingers past it (its
-- growth and front drawn out as a run draws them, its motes living their longest). With no panel, for a body as tall
-- and as wide as UIParent (the most a panel's body can be), at full scale and at LEAST_SCALE.
function avalanche:ClearTime(phase, panel)
  local S = self:Spec()
  if panel ~= nil then
    return newRun(S, phase, panel):bound()
  end
  local clear = 0
  for _, scale in ipairs({ 1, avalanche.LEAST_SCALE }) do
    local body = { BodyRect = function()
      return 0, UIParent:GetHeight(), UIParent:GetHeight(), UIParent:GetWidth(), scale
    end }
    clear = math.max(clear, newRun(S, phase, body):bound())
  end
  return clear
end

function avalanche:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(53)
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
  return range[1] + (range[2] - range[1]) * avalanche.Random()
end

local function smoothstep(e0, e1, x)
  if e1 - e0 <= 0 then
    return x >= e0 and 1 or 0
  end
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
  return L * (0.8 + 0.2 * avalanche.Random())
end

-- take hands out a pooled texture with nothing left of its last run: no gradient (SetVertexColor replaces one, as the
-- client does: warcraft.wiki.gg Region:SetVertexColor; BetterBags' mock likewise), the whole of its art, its corners
-- where its rect puts them, hidden.
local function take(drawLayer, sublevel)
  local t = table.remove(avalanche.pool)
  if t == nil then
    local layer = avalanche:Layer()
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
local LAYERS = { fill = 0, tine = 1, beam = 2, rune = 3, tip = 3, palm = 4, burr = 5, dust = 6,
  cell = 0, sift = 1, drift = 2, rock = 3, shadow = 4, puff = 5, powder = 6, glint = 7 }

-- newRun makes a run of a phase over a panel's body, nothing taken or drawn yet.
newRun = function(S, phase, panel)
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    bottom = top - height, right = left + width, margin = (S[phase].Margin or 0) * scale,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, elapsed = 0, delay = 0,
    segs = {}, tines = {}, fill = {}, motes = {}, cells = {}, puffs = {}, rocks = {}, taken = {}, own = {},
    -- The panel's strength as it begins: a panel closed part shown is drawn away at that strength.
    strength = phase == "Close" and panel.frame and panel.frame:GetAlpha() or 1,
  }, { __index = runProto })
  run.clear = run.part
  run.xl, run.xr = left - run.margin, left + width + run.margin
  run.yb, run.yt = top - height - run.margin, top + run.margin
  run.least = math.max(0, math.min(width, height))
  run.most = avalanche.TRAVEL_SPEED * scale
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

function avalanche:Begin(panel, phase)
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

-- ===== Motes (the dust, the sift, the powder and the glints) =====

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

-- makeMote makes a mote of a kind (its colour cycled by i) born at born from x0, y0, setting off at vx, vy, gone by
-- untilT at the latest (its life cut there, its fade before it).
function runProto:makeMote(M, kind, i, born, x0, y0, vx, vy, blend, untilT, layer)
  local FT = avalanche.FADE_TIME
  local names = M.Colors or { M.Color or "White" }
  local t = self:take(layer)
  local m = { kind = kind, texture = t, color = self:paint(t, M, blend, names[(i - 1) % #names + 1]), born = born,
    life = lifeOf(M.Life), turn = 2 * math.pi * avalanche.Random(), spin = (avalanche.Random() - 0.5) * 4 }
  if untilT ~= nil then
    m.life = math.max(math.min(m.life, untilT - born), 0)
  end
  m.half = math.min(between(M.Size) * self.s / 2, self.room / (2 * math.sqrt(2)))
  local reach = m.half * math.sqrt(2)
  m.x0, m.y0 = self:hold(x0, y0, reach, reach)
  -- Thrown no faster than TRAVEL_SPEED keeps it (it only slows from there).
  local v = math.sqrt(vx * vx + vy * vy)
  if v > 0.5 * self.most then
    vx, vy = vx * 0.5 * self.most / v, vy * 0.5 * self.most / v
  end
  local least = math.min(m.life, 2 * FT)
  local te = m.life > 0 and self:driftExit(m.x0, m.y0, vx, vy, m.life, reach) or math.huge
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
  local FT = avalanche.FADE_TIME
  local tau = clamp(t, m.born, m.stop) - m.born
  local k = m.life > 0 and drift(tau / m.life) * m.life or 0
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

-- ===== Drawing =====

-- windings returns the signed doubled areas of the two triangles the client draws of a quad (UL LL UR, LR UR LL).
local function windings(a, b, c, d)
  return (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x), (c.x - d.x) * (b.y - d.y) - (c.y - d.y) * (b.x - d.x)
end

-- quad draws a texture with its corners UL a, LL b, UR c, LR d (mirrored). A quad with a corner across the diagonal the
-- client splits it along is named round by one, split along its other diagonal (Chisel's review); then it is turned
-- over when both triangles come out the wrong way round. It returns true when its ends were swapped so (as a mirrored
-- quad's are): a HORIZONTAL gradient's colours go the other way then.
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
  local swapped = false
  if first + second < 0 then
    a, b, c, d = c, d, a, b
    swapped = true
  end
  t:SetVertexOffset(UL, a.x, a.y - 1)
  t:SetVertexOffset(LL, b.x, b.y)
  t:SetVertexOffset(UR, c.x - 1, c.y - 1)
  t:SetVertexOffset(LR, d.x - 1, d.y)
  t:SetTexCoord(a.u, a.v, b.u, b.v, c.u, c.v, d.u, d.v)
  t:Show()
  return swapped
end

-- turned draws a square half across about x, y, turned by ang, its whole art.
function runProto:turned(t, x, y, half, ang)
  local c, s = math.cos(ang), math.sin(ang)
  local function at(dx, dy, u, v)
    return { x = x + dx * c - dy * s, y = y + dx * s + dy * c, u = u, v = v }
  end
  self:quad(t, at(-half, half, 0, 0), at(-half, -half, 0, 1), at(half, half, 1, 0), at(half, -half, 1, 1))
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
      if jitter > 0 and i > 0 and i < cols then x = x + (2 * avalanche.Random() - 1) * jitter * cw end
      if jitter > 0 and j > 0 and j < rows then y = y + (2 * avalanche.Random() - 1) * jitter * ch end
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

-- ===== The open =====

-- planOpen works out the antler's way (unmirrored), the beam's canvas, the palm's width and how long the growth takes
-- (drawn out where the tip would go faster than TRAVEL_SPEED): the run's delay, by which every part after it is later.
function runProto:planOpen()
  local O = self.timing
  local Bu, Be, Pa = O.Burr, O.Beam, O.Palm
  local s = self.s
  local band = Be.Band or { 0.2, 0.8 }
  local tall = band[2] - band[1]
  local mid = (band[1] + band[2]) / 2
  self.band, self.mid = tall, mid
  local wb, we = Be.Width[1] * s, Be.Width[2] * s
  -- How far the beam's canvas reaches from its way, either side, at its widest.
  local reach = math.max(wb, we) / tall * math.max(mid, 1 - mid)
  local need = math.max(0, reach - self.margin)
  local ix, iy = math.min(need, self.w / 2), math.min(need, self.h / 2)
  local room = self.margin + math.min(ix, iy)
  -- On a body too small for it, the beam drawn no wider than the room left.
  local k = reach > room and (room > 0 and room / reach or 0) or 1
  self.wb, self.we = wb * k, we * k
  local pl, pb, pt, pr = self.bodyLeft + ix, self.bottom + iy, self.bodyTop - iy, self.right - ix
  local wp = 0
  local pe = pr
  if Pa ~= nil then
    wp = math.max(0, math.min(Pa.Size * s, 0.6 * (self.xr - self.xl), 4 * (self.yt - pt), 4 * (pt - self.yb)))
    pe = math.min(pr, self.xr - wp)
  end
  pe = math.max(pe, pl)
  if Pa ~= nil then
    wp = math.max(0, math.min(wp, self.xr - pe))
  end
  local r = math.max(0, math.min(avalanche.BEAM_ARC * s, pt - pb, pe - pl))
  local P = { pl = pl, pb = pb, pt = pt, pe = pe, r = r, wp = wp }
  P.L1 = math.max(0, pt - r - pb)
  P.La = r * math.pi / 2
  P.L3 = math.max(0, pe - pl - r)
  P.total = P.L1 + P.La + P.L3
  self.path = P
  -- The growth: no corner of the tip or the chain faster than TRAVEL_SPEED (the bug review: the path point alone was
  -- bounded, and round the top inner corner the corners swing round it faster). A corner n out from the way and a ahead
  -- of its point goes sqrt((r + n)^2 + a^2) / r times the point's speed round the arc (r is the arc's radius), 1 times it
  -- along the side and the top; give or take the taper's c (the canvas narrowing as it grows); and, while the tip grows
  -- out over PANEL_FADE from the beam's start, its growth's g of its fastest Lp more.
  local E = avalanche.BEAM_EASE
  local tipEnd = Be.TipEnd or 0.9
  local m = math.max(mid, 1 - mid)
  local tipFull = self.wb / tall * avalanche.TIP_ASPECT
  local n = m * math.max(tipFull, self.wb / tall)
  local a = (1 - tipEnd) * tipFull
  local c = P.total > EPS and math.abs(self.wb - self.we) / tall / P.total * math.max(1, avalanche.TIP_ASPECT)
    * (m + 1 - tipEnd) or 0
  local most = self.most
  -- The tip grows out over tipGrow (PANEL_FADE, longer where its corners would grow faster than half TRAVEL_SPEED).
  local g = 1.5 * tipFull * (1 - tipEnd + m)
  self.tipGrow = math.max(avalanche.PANEL_FADE, most > 0 and g / (0.5 * most) or 0)
  local growth = g / self.tipGrow
  local dur = span(Be.Time)
  if most > 0 then
    local free = most - growth
    -- Along the side and top: the point's speed falling as the tip's growth rises, their sum at its most over the
    -- growth (x of tipGrow through it); the least D (bisected) that keeps it within most.
    local function fastest(D)
      local A = (1 + E) * (1 + c) * P.total / D
      local B = 2 * E * (1 + c) * P.total * self.tipGrow / (D * D)
      local K = 4 * growth
      local x = K > 0 and clamp((1 - B / K) / 2, 0, 1) or 0
      return math.max(A, A - B * x + K * x * (1 - x), growth)
    end
    local lo, hi = (1 + E) * (1 + c) * P.total / most, (1 + E) * (1 + c) * P.total / free
    if hi > 0 then
      for _ = 1, 40 do
        local mid2 = (lo + hi) / 2
        if fastest(mid2) <= most then hi = mid2 else lo = mid2 end
      end
    end
    dur = math.max(dur, hi)
    if r > EPS and P.La > 0 then
      local f = math.sqrt((r + n) ^ 2 + a ^ 2) / r + c
      -- The ease is fastest first: round the arc, fastest as the way's point reaches it (u1 of the way through).
      local q = P.total > EPS and clamp(P.L1 / P.total, 0, 1) or 0
      local u1 = ((1 + E) - math.sqrt(math.max(0, (1 + E) ^ 2 - 4 * E * q))) / (2 * E)
      local pu = (1 + E) - 2 * E * u1
      local arc = pu * f * P.total / most
      if u1 * arc < self.tipGrow then
        arc = pu * f * P.total / free
      end
      dur = math.max(dur, arc)
    end
  end
  self.beamFrom, self.beamDur, self.beamTo = Be.Time[1], dur, Be.Time[1] + dur
  self.delay = dur - span(Be.Time)
  self.burrHalf = Bu and math.min(Bu.Size * s / 2, self.room / 2) or 0
  local A = O.Away
  self.away = { A[1] + self.delay, A[2] + self.delay }
end

-- pathAt returns the point d along the way (unmirrored) and the way's direction there (a unit vector, never from a
-- chord: a body of nothing has one too).
function runProto:pathAt(d)
  local P = self.path
  d = clamp(d, 0, P.total)
  -- Up the side; on a body with no side to go up (none tall), its start already along the top.
  if P.L1 > 0 and d <= P.L1 or P.L1 + P.La + P.L3 <= 0 then
    return P.pl, P.pb + d, 0, 1
  end
  if P.La > 0 and d <= P.L1 + P.La then
    local th = math.pi - (d - P.L1) / P.r
    local cx, cy = P.pl + P.r, P.pt - P.r
    return cx + P.r * math.cos(th), cy + P.r * math.sin(th), math.sin(th), -math.cos(th)
  end
  return P.pl + P.r + (d - P.L1 - P.La), P.pt, 1, 0
end

-- tipAt returns how far along the way the beam's tip is at t: fast, then easing.
function runProto:tipAt(t)
  local u = clamp((t - self.beamFrom) / self.beamDur, 0, 1)
  local E = avalanche.BEAM_EASE
  return self.path.total * ((1 - E) * u + E * (1 - (1 - u) * (1 - u)))
end

-- tipTime returns when the tip reached d along the way (its inverse).
function runProto:tipTime(d)
  local total = self.path.total
  if total <= EPS then
    return self.beamFrom
  end
  local q = clamp(d / total, 0, 1)
  local E = avalanche.BEAM_EASE
  -- (1 - E) u + E (2u - u^2) = q.
  local u = ((1 + E) - math.sqrt(math.max(0, (1 + E) ^ 2 - 4 * E * q))) / (2 * E)
  return self.beamFrom + self.beamDur * clamp(u, 0, 1)
end

-- tipLength returns the tip's length (its canvas's) at t with the tip d along the way (t, when not given, when the tip
-- reached d): its art's size grown out by smoothstep over tipGrow from the beam's start (at least PANEL_FADE: by d alone
-- it grew 0.96 of itself in one frame, the bug review), less while it is still coming out of the burr.
function runProto:tipLength(d, t)
  local tipEnd = self.timing.Beam.TipEnd or 0.9
  local grown = smoothstep(self.beamFrom, self.beamFrom + self.tipGrow, t or self:tipTime(d))
  return math.min(self:widthAt(d) / self.band * avalanche.TIP_ASPECT * grown, d / tipEnd)
end

-- chainAt returns how far along the way the chain is drawn at t: up under the tip's back.
function runProto:chainAt(t)
  if t < self.beamFrom then
    return 0
  end
  local d = self:tipAt(t)
  local tipEnd = self.timing.Beam.TipEnd or 0.9
  return math.max(0, d - math.max(0, tipEnd - avalanche.TIP_LEAD) * self:tipLength(d, t))
end

-- reached returns when the chain first reached d along the way (it only grows: bisected).
function runProto:reached(d)
  local lo, hi = self.beamFrom, self.beamTo
  if self:chainAt(hi) <= d then
    return hi
  end
  for _ = 1, 30 do
    local m = (lo + hi) / 2
    if self:chainAt(m) > d then hi = m else lo = m end
  end
  return lo
end

-- widthAt returns the bone's width d along the way (tapering from its base to its end).
function runProto:widthAt(d)
  local total = self.path.total
  return total > EPS and lerp(self.wb, self.we, clamp(d / total, 0, 1)) or self.wb
end

-- uAt returns the beam art's u d along the way: a repeat every BEAM_ASPECT of the canvas's height, the canvas Width /
-- Band tall, integrated along the taper (so it is fixed in place as the beam grows).
function runProto:uAt(d)
  local total, wb, we = self.path.total, self.wb, self.we
  local k = self.band / avalanche.BEAM_ASPECT
  if wb <= EPS then
    return 0
  end
  if math.abs(we - wb) <= EPS or total <= EPS then
    return k * d / wb
  end
  return k * total / (we - wb) * math.log(math.max(self:widthAt(d), EPS) / wb)
end

-- awayAt returns how much of the antler and fill is left at t (the fade over Away).
function runProto:awayAt(t)
  return 1 - ramp(self.away[1], self.away[2], t)
end

-- edge returns the beam canvas's corners at d along the way: above (v 0) and below (v 1) it.
function runProto:edge(d, u)
  local x, y, tx, ty = self:pathAt(d)
  local H = self:widthAt(d) / self.band
  local nx, ny = -ty, tx
  local up, dn = H * self.mid, H * (1 - self.mid)
  return { x = x + nx * up, y = y + ny * up, u = u, v = 0 }, { x = x - nx * dn, y = y - ny * dn, u = u, v = 1 }
end

-- tineAt returns tine n's length, its half width and its strength (of its own) at t.
function runProto:tineAt(n, t)
  if t < n.born then
    return 0, 0, 0
  end
  local g = smoothstep(n.born, n.born + n.grow, t)
  local a = math.min(ramp(n.born, n.born + avalanche.FADE_TIME, t), self:awayAt(t))
  return n.len * g, n.half * (avalanche.TINE_W0 + (1 - avalanche.TINE_W0) * g), a
end

-- burrAt returns the burr's middle at t (unmirrored), its half size and its strength (of its own): pushing up from
-- below the way's start and swelling.
function runProto:burrAt(t)
  local Bu = self.timing.Burr
  local B0, B1 = Bu.Time[1], Bu.Time[2]
  local g = smoothstep(B0, B1, t)
  local half = self.burrHalf * (avalanche.BURR_FROM + (1 - avalanche.BURR_FROM) * g)
  local x, y = self:hold(self.path.pl, self.path.pb - avalanche.BURR_RISE * self.burrHalf * (1 - g), half, half)
  return x, y, half, math.min(ramp(B0, B0 + avalanche.FADE_TIME, t), self:awayAt(t))
end

-- palmAt returns how far the palm has unfolded at t (0 to 1) and its strength (of its own).
function runProto:palmAt(t)
  local Pa = self.timing.Palm
  if Pa == nil then
    return 0, 0
  end
  local P0, P1 = Pa.Time[1] + self.delay, Pa.Time[2] + self.delay
  return smoothstep(P0, P1, t), math.min(ramp(P0, P0 + avalanche.FADE_TIME, t), self:awayAt(t))
end

function runProto:beginOpen()
  local O = self.timing
  local Bu, Be, Ti, Pa, Ru, Fi, Du = O.Burr, O.Beam, O.Tines, O.Palm, O.Runes, O.Fill, O.Dust
  if Bu == nil or Be == nil then
    return
  end
  local s = self.s
  self:planOpen()
  local D = self.delay
  local P = self.path
  self.clear = math.max(self.clear, self.away[2])
  self.burr = self:take(LAYERS.burr)
  self.burrColor = self:paint(self.burr, Bu, "BLEND")
  self.tip = self:take(LAYERS.tip)
  self.tipColor = self:paint(self.tip, Be, "BLEND", nil, Be.Tip)
  -- The chain: up the side, round the corner, along the top.
  local cuts = { 0 }
  local function run(from, length, n)
    for k = 1, n do table.insert(cuts, from + length * k / n) end
  end
  run(0, P.L1, avalanche.SIDE_SEGS)
  run(P.L1, P.La, avalanche.ARC_SEGS)
  run(P.L1 + P.La, P.L3, avalanche.TOP_SEGS)
  for k = 1, #cuts - 1 do
    local sg = { s0 = cuts[k], s1 = cuts[k + 1], quad = self:take(LAYERS.beam) }
    sg.color = self:paint(sg.quad, Be, "BLEND", nil, nil, "REPEAT", "CLAMP")
    sg.from, sg.fromEnd = self:reached(sg.s0), self:reached(sg.s1)
    if Ru ~= nil then
      sg.rune = self:take(LAYERS.rune)
      sg.runeColor = self:paint(sg.rune, Ru, "ADD", nil, nil, "REPEAT", "CLAMP")
    end
    table.insert(self.segs, sg)
  end
  -- The runes' wave, no faster than TRAVEL_SPEED along the way.
  if Ru ~= nil then
    local R0 = Ru.Time[1] + D
    local Rd = math.max(span(Ru.Time), self.most > 0 and P.total / self.most or 0)
    for _, sg in ipairs(self.segs) do
      sg.lit = R0 + (P.total > EPS and Rd * (sg.s0 + sg.s1) / 2 / P.total or 0)
    end
  end
  -- The tines.
  if Ti ~= nil then
    local n = Ti.Count
    local lean = (Ti.Lean or 0) * math.pi / 2
    local sc = P.L1 + P.La / 2
    for i = 1, n do
      local d = P.total * (avalanche.TINE_FROM + (avalanche.TINE_TO - avalanche.TINE_FROM) * (i - 0.5) / n)
      local ang
      if d <= P.L1 or P.La <= 0 and d <= P.L1 then
        ang = math.pi - lean
      elseif d <= P.L1 + P.La then
        local f = (d - P.L1) / P.La
        ang = math.pi - f * math.pi / 2 + lean * (2 * f - 1)
      else
        ang = math.pi / 2 + lean
      end
      ang = clamp(ang + (2 * avalanche.Random() - 1) * avalanche.TINE_JITTER, math.pi / 2 + 0.05, math.pi - 0.05)
      local wgt = math.exp(-((d - sc) / (avalanche.CROWN * math.max(P.total, EPS))) ^ 2)
      local full = (Ti.Length[1] + (Ti.Length[2] - Ti.Length[1]) * wgt) * s
      local x, y = self:pathAt(d)
      local half = math.min(Ti.Width * s / 2, self.room / 4)
      -- Cut where its tip, half its width either side, would leave the body grown by Margin.
      local dx, dy = math.cos(ang), math.sin(ang)
      local ex, ey = math.abs(dy) * half, math.abs(dx) * half
      local len = full
      if dx > EPS then len = math.min(len, (self.xr - ex - x) / dx) end
      if dx < -EPS then len = math.min(len, (self.xl + ex - x) / dx) end
      if dy > EPS then len = math.min(len, (self.yt - ey - y) / dy) end
      if dy < -EPS then len = math.min(len, (self.yb + ey - y) / dy) end
      len = math.max(0, len)
      local tn = { s = d, x = x, y = y, ang = ang, len = len, half = half, born = self:tipTime(d),
        texture = self:take(LAYERS.tine) }
      -- Its tip no faster than TRAVEL_SPEED (smoothstep's steepest is 1.5 a span).
      tn.grow = math.max(Ti.Time, self.most > 0 and 1.5 * 1.05 * len / self.most or 0)
      tn.color = self:paint(tn.texture, Ti, "BLEND")
      table.insert(self.tines, tn)
    end
  end
  if Pa ~= nil then
    self.palm = self:take(LAYERS.palm)
    self.palmColor = self:paint(self.palm, Pa, "BLEND")
  end
  -- The fill: cells coming in from the antler outward.
  if Fi ~= nil then
    local F0, F1 = Fi.Time[1] + D, Fi.Time[2] + D
    local tile = Fi.Tile and Fi.Tile * s
    local cells = self:lattice(Fi.Cell * s, avalanche.FILL_CELLS, 0, tile)
    -- The antler's pieces: the way's chords, and each tine at its full length; when each grew where.
    local pieces = {}
    for k = 1, #cuts - 1 do
      local ax, ay = self:pathAt(cuts[k])
      local bx, by = self:pathAt(cuts[k + 1])
      table.insert(pieces, { a = { x = ax, y = ay }, b = { x = bx, y = by }, from = cuts[k], to = cuts[k + 1] })
    end
    local far = 0
    for _, c in ipairs(cells) do
      local best, when = math.huge, F0
      for _, pc in ipairs(pieces) do
        local dd, kk = segDistance(c.mx, c.my, pc.a, pc.b)
        if dd < best then
          best, when = dd, self:tipTime(lerp(pc.from, pc.to, kk))
        end
      end
      for _, tn in ipairs(self.tines) do
        local tip = { x = tn.x + math.cos(tn.ang) * tn.len, y = tn.y + math.sin(tn.ang) * tn.len }
        local dd, kk = segDistance(c.mx, c.my, tn, tip)
        if dd < best then
          best, when = dd, tn.born + tn.grow * kk
        end
      end
      c.d, c.when = best, when
      far = math.max(far, best)
    end
    local latest = F1 - avalanche.FILL_IN
    for _, c in ipairs(cells) do
      local base = F0 + (latest - F0) * (far > 0 and (c.d / far) ^ avalanche.FILL_SHAPE or 0)
      c.start = clamp(math.max(base, c.when), F0, latest)
      c.texture = self:take(LAYERS.fill)
      c.color = self:paint(c.texture, Fi, "BLEND", nil, nil, "REPEAT", "REPEAT")
      table.insert(self.fill, c)
    end
    self.fillTint = { style:RGBA(Fi.Tint or Fi.Color or "White") }
  end
  -- The dust: a third out of the burr as it pushes up, the rest shed from the growing tip, drifting down.
  if Du ~= nil then
    local fromBurr = math.floor(Du.Count / 3 + 0.5)
    local rest = Du.Count - fromBurr
    local speed = (Du.Drift or 0) * s
    for i = 1, Du.Count do
      if i <= fromBurr then
        local born = Bu.Time[1] + span(Bu.Time) * avalanche.Random()
        local ang = math.pi / 2 + (avalanche.Random() - 0.5) * 2.2
        local v = speed * (1 + avalanche.Random())
        self:makeMote(Du, "dust", i, born, P.pl, P.pb, math.cos(ang) * v, math.sin(ang) * v, "BLEND", nil,
          LAYERS.dust)
      else
        local born = self.beamFrom + self.beamDur * (i - fromBurr - 0.5) / rest
        local x, y = self:pathAt(self:tipAt(born))
        local v = speed * (0.5 + 0.5 * avalanche.Random())
        self:makeMote(Du, "dust", i, born, x, y, (avalanche.Random() - 0.5) * 0.8 * v, -v, "BLEND", nil, LAYERS.dust)
      end
    end
  end
end

function runProto:drawOpen(t)
  if self.burr == nil then
    return
  end
  local FT = avalanche.FADE_TIME
  local away = self:awayAt(t)
  local O = self.timing
  local P = self.path
  -- The burr: pushing up and swelling.
  local rx, ry, half, ba = self:burrAt(t)
  if ba <= 0 or half <= 0 then
    self.burr:Hide()
  else
    self:quad(self.burr, { x = rx - half, y = ry + half, u = 0, v = 0 }, { x = rx - half, y = ry - half, u = 0, v = 1 },
      { x = rx + half, y = ry + half, u = 1, v = 0 }, { x = rx + half, y = ry - half, u = 1, v = 1 })
    tint(self.burr, self.burrColor, ba)
  end
  -- The beam: the chain up to the tip's back, the tip at the growing end.
  local d = t < self.beamFrom and 0 or self:tipAt(t)
  local tipEnd = O.Beam.TipEnd or 0.9
  local lt = self:tipLength(d, t)
  local reach = self:chainAt(t)
  for _, sg in ipairs(self.segs) do
    local to = math.min(sg.s1, reach)
    -- In by time where the chain reached it, evenly along it: a gradient from its start's strength to its end's
    -- (TextureBase:SetGradient, HORIZONTAL, the first color on UL and LL; with style:CreateColor, as Stampede's kodo and
    -- BetterBags' own fades, next/panel.lua; quad swaps its ends on a mirrored panel, and the colours with them).
    local a0 = math.min(ramp(sg.from, sg.from + FT, t), away)
    if t < self.beamFrom or a0 <= 0 or to - sg.s0 <= EPS then
      sg.quad:Hide()
    else
      local reachedTo = to >= sg.s1 - EPS and sg.fromEnd or self:reached(to)
      local a1 = math.min(ramp(reachedTo, reachedTo + FT, t), away)
      local ua, la = self:edge(sg.s0, self:uAt(sg.s0))
      local ub, lb = self:edge(to, self:uAt(to))
      if self:quad(sg.quad, ua, la, ub, lb) then
        a0, a1 = a1, a0
      end
      local c = sg.color
      sg.quad:SetGradient("HORIZONTAL", style:CreateColor(c, c[4] * a0), style:CreateColor(c, c[4] * a1))
    end
    if sg.rune ~= nil then
      local ra = math.min(ramp(sg.lit, sg.lit + FT, t), away) * (1 - avalanche.RUNE_BREATH * 0.5
        * (1 - math.cos(2 * math.pi * avalanche.RUNE_RATE * math.max(0, t - sg.lit - FT))))
      if ra <= 0 or sg.s1 - sg.s0 <= EPS then
        sg.rune:Hide()
      else
        local ua, la = self:edge(sg.s0, self:uAt(sg.s0))
        local ub, lb = self:edge(sg.s1, self:uAt(sg.s1))
        self:quad(sg.rune, ua, la, ub, lb)
        tint(sg.rune, sg.runeColor, ra)
      end
    end
  end
  local ta = math.min(ramp(self.beamFrom, self.beamFrom + FT, t), away)
  if t < self.beamFrom or ta <= 0 or lt <= EPS then
    self.tip:Hide()
  else
    -- Its back on the way where the chain ends, as the chain's edge is there (so it bends round the corner with it);
    -- its point ahead along the way's direction at the tip.
    local x, y, tx, ty = self:pathAt(d)
    local bx, by, btx, bty = self:pathAt(math.max(0, d - tipEnd * lt))
    local nx, ny, bnx, bny = -ty, tx, -bty, btx
    local up, dn = lt * self.mid, lt * (1 - self.mid)
    local fx, fy = x + tx * (1 - tipEnd) * lt, y + ty * (1 - tipEnd) * lt
    local q = self:fit({ { x = bx + bnx * up, y = by + bny * up, u = 0, v = 0 },
      { x = bx - bnx * dn, y = by - bny * dn, u = 0, v = 1 }, { x = fx + nx * up, y = fy + ny * up, u = 1, v = 0 },
      { x = fx - nx * dn, y = fy - ny * dn, u = 1, v = 1 } })
    self:quad(self.tip, q[1], q[2], q[3], q[4])
    tint(self.tip, self.tipColor, ta)
  end
  -- The tines.
  for _, tn in ipairs(self.tines) do
    local len, hw, a = self:tineAt(tn, t)
    if a <= 0 or len <= EPS then
      tn.texture:Hide()
    else
      local dx, dy = math.cos(tn.ang), math.sin(tn.ang)
      local px, py = -dy * hw, dx * hw
      local ex, ey = tn.x + dx * len, tn.y + dy * len
      local q = self:fit({ { x = ex + px, y = ey + py, u = 0, v = 0 }, { x = tn.x + px, y = tn.y + py, u = 0, v = 1 },
        { x = ex - px, y = ey - py, u = 1, v = 0 }, { x = tn.x - px, y = tn.y - py, u = 1, v = 1 } })
      self:quad(tn.texture, q[1], q[2], q[3], q[4])
      tint(tn.texture, tn.color, a)
    end
  end
  -- The palm: unfolding from its root at the way's end, turning into place.
  if self.palm ~= nil then
    local k, a = self:palmAt(t)
    local w = P.wp * k
    if a <= 0 or w <= EPS then
      self.palm:Hide()
    else
      local hh = P.wp / avalanche.PALM_ASPECT / 2 * (avalanche.PALM_FROM + (1 - avalanche.PALM_FROM) * k)
      local turn = avalanche.PALM_TURN * (1 - k)
      local c, sn = math.cos(turn), math.sin(turn)
      local function at(lx, ly, u, v)
        return { x = P.pe + lx * c - ly * sn, y = P.pt + lx * sn + ly * c, u = u, v = v }
      end
      local q = self:fit({ at(0, hh, 0, 0), at(0, -hh, 0, 1), at(w, hh, k, 0), at(w, -hh, k, 1) })
      self:quad(self.palm, q[1], q[2], q[3], q[4])
      tint(self.palm, self.palmColor, a)
    end
  end
  -- The fill: each cell from the tint and a little smaller, by time.
  local tc = self.fillTint
  for _, c in ipairs(self.fill) do
    local k = ramp(c.start, c.start + avalanche.FILL_IN, t)
    local a = math.min(k, away)
    if a <= 0 then
      c.texture:Hide()
    else
      local sc = avalanche.FILL_FROM + (1 - avalanche.FILL_FROM) * k
      local q = {}
      for i, p in ipairs(c.c) do
        q[i] = { x = c.mx + (p.x - c.mx) * sc, y = c.my + (p.y - c.my) * sc, u = p.u, v = p.v }
      end
      self:quad(c.texture, q[1], q[2], q[3], q[4])
      local cc = c.color
      c.texture:SetVertexColor(lerp(tc[1], cc[1], k), lerp(tc[2], cc[2], k), lerp(tc[3], cc[3], k), cc[4] * a)
    end
  end
  self:drawMotes(t, 1)
end

-- ===== The close =====

-- frontEase returns how far down the front is u of the way through its time: slow off the top, gathering speed.
local function frontEase(u)
  local E = avalanche.FRONT_EASE
  u = clamp(u, 0, 1)
  return (1 - E) * u + E * u * u
end

-- frontAt returns the front's leading line at t (unmirrored y).
function runProto:frontAt(t)
  return self.bodyTop - self.h * frontEase((t - self.frontFrom) / self.frontDur)
end

-- frontTime returns when the front's line reached y (its inverse).
function runProto:frontTime(y)
  if self.h <= EPS then
    return self.frontFrom
  end
  local q = clamp((self.bodyTop - y) / self.h, 0, 1)
  local E = avalanche.FRONT_EASE
  local u = (-(1 - E) + math.sqrt((1 - E) ^ 2 + 4 * E * q)) / (2 * E)
  return self.frontFrom + self.frontDur * clamp(u, 0, 1)
end

-- frontSpeed returns how fast the front's line comes down at t.
function runProto:frontSpeed(t)
  local u = clamp((t - self.frontFrom) / self.frontDur, 0, 1)
  local E = avalanche.FRONT_EASE
  return self.h * ((1 - E) + 2 * E * u) / self.frontDur
end

-- driftShape returns the drift's level as a share of its most at t on its own time (from, to), before any delay.
local function driftShape(Dr, t, from, to)
  local rise = smoothstep(from, to, t)
  return rise * (1 - (Dr.Settle or 0) * ramp(to, to + avalanche.DRIFT_SETTLE, t))
end

-- driftAt returns the drift's level over the body's bottom at t and its strength (of its own).
function runProto:driftAt(t)
  local Dr = self.timing.Drift
  if Dr == nil then
    return 0, 0
  end
  local D = self.delay
  local D0, D1 = Dr.Time[1] + D, Dr.Time[2] + D
  local level = self.driftMost * driftShape(Dr, t, D0, D1)
  return level, math.min(ramp(D0, D0 + avalanche.FADE_TIME, t), 1 - ramp(Dr.Out[1] + D, Dr.Out[2] + D, t))
end

-- planFront works out the puffs' ways (unmirrored) and how long the front takes: drawn out where its line or a puff's
-- fastest (1 + FRONT_EASE times its mean, a bob on top) would pass TRAVEL_SPEED; the run's delay.
function runProto:planFront()
  local C = self.timing
  local Fr, Dr = C.Front, C.Drift
  local s = self.s
  local F0, F1 = Fr.Time[1], Fr.Time[2]
  self.driftMost = Dr and Dr.Height * self.h or 0
  -- The drift's crest as the front ends (both are later by the same delay, so this needs none).
  local crest = Dr and self.driftMost * driftShape(Dr, F1, Dr.Time[1], Dr.Time[2]) or 0
  local names = Fr.Textures or { Fr.Texture }
  local n = Fr.Count
  local far = self.h
  self.bob = math.min((Fr.Billow or 0) * s, 0.08 * self.most / (2 * math.pi * avalanche.BILLOW_RATE))
  for i = 1, n do
    local half = math.min(between(Fr.Size) * s / 2, self.room / (2 * avalanche.PUFF_REACH))
    local reach = half * avalanche.PUFF_REACH
    local lag = avalanche.Random()
    -- Spread evenly across what holds it, give or take, spilling out toward the nearer side.
    local lo, hi = self.xl + reach, math.max(self.xl + reach, self.xr - reach)
    local x0 = lo + (hi - lo) * ((i - 0.5) / n + (avalanche.Random() - 0.5) * 0.6 / n)
    local out = x0 < self.cx and -1 or 1
    local x1 = x0 + out * avalanche.PUFF_SPILL * half
    x0, x1 = clamp(x0, lo, hi), clamp(x1, lo, hi)
    local blo, bhi = self.yb + reach, math.max(self.yb + reach, self.yt - reach)
    local up = lag * avalanche.PUFF_LAG * half
    local y0 = clamp(self.bodyTop + up, blo, bhi)
    local y1 = math.min(y0, clamp(self.bottom + crest + up, blo, bhi))
    local p = { half = half, x0 = x0, x1 = x1, y0 = y0, y1 = y1, lag = lag, art = names[(i - 1) % #names + 1],
      phase = 2 * math.pi * avalanche.Random(), turn = 2 * math.pi * avalanche.Random(),
      spin = (avalanche.Random() < 0.5 and -1 or 1) * avalanche.PUFF_SPIN * (0.5 + avalanche.Random()) }
    far = math.max(far, math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2))
    table.insert(self.puffs, p)
  end
  local E = avalanche.FRONT_EASE
  -- The line's and each puff's fastest, with the bob, within 0.85 of TRAVEL_SPEED.
  local dur = math.max(span(Fr.Time), self.most > 0 and (1 + E) * far / (0.85 * self.most) or 0)
  self.frontFrom, self.frontDur, self.frontTo = F0, dur, F0 + dur
  self.delay = dur - span(Fr.Time)
end

-- puffAt returns a puff's middle at t (unmirrored), its half size, its turn and its strength (of its own).
function runProto:puffAt(p, t)
  local FT = avalanche.FADE_TIME
  local k = frontEase((t - self.frontFrom) / self.frontDur)
  local half = p.half * (avalanche.PUFF_FROM + (1 - avalanche.PUFF_FROM) * smoothstep(self.frontFrom, self.frontTo, t))
  local reach = half * avalanche.PUFF_REACH
  local x, y = lerp(p.x0, p.x1, k), lerp(p.y0, p.y1, k)
  y = y + self.bob * math.sin(2 * math.pi * avalanche.BILLOW_RATE * t + p.phase)
  x, y = self:hold(x, y, reach, reach)
  local a = 0
  if t >= p.born and t < p.stop then
    a = math.min(ramp(p.born, p.born + FT, t), 1 - ramp(p.stop - math.max(FT, avalanche.PUFF_OUT), p.stop, t))
  end
  return x, y, half, avalanche.PUFF_TILT * math.sin(p.turn + p.spin * (t - self.frontFrom)), a
end

-- shudder returns how far a cell still in place has shaken from where it lies at t (the rumble building): every one
-- alike.
function runProto:shudder(_, t)
  local Rm = self.timing.Rumble
  if Rm == nil then
    return 0, 0
  end
  local amp = self.tremble * ramp(Rm.Time[1], Rm.Time[2], t)
  local w = 2 * math.pi * avalanche.TREMBLE_RATE
  -- One offset for every cell still in place (the run's own phases), so the corners neighbours share stay shared.
  return amp * math.sin(w * t + self.shake1), 0.6 * amp * math.sin(w * 1.13 * t + self.shake2)
end

-- planCell works out when the front knocks a cell loose and its fall: its way ends CELL_LIFE later or where it would
-- leave the body grown by Margin, drawn out to 2 FADE_TIME (slower) where that is sooner.
function runProto:planCell(c)
  local FT = avalanche.FADE_TIME
  c.top = math.max(c.c[1].y, c.c[3].y)
  c.knock = self:frontTime(c.top)
  -- The bag shudders as one: cells shaking each their own way, even a little out of step, opened seams between
  -- neighbours still in place (the bug review: up to 0.87 units, the world showing through once the panel hid).
  c.ox, c.oy = self:shudder(c, c.knock)
  local reach = 0
  for _, p in ipairs(c.c) do
    reach = math.max(reach, math.sqrt((p.x - c.mx) ^ 2 + (p.y - c.my) ^ 2))
  end
  c.reach = reach
  -- Carried down with the front (under its wall): its way the front's from the knock, ending where it would leave the
  -- body grown by Margin (the front only goes as far as the body's bottom).
  -- Its middle no lower than the body's bottom (under the drift there), nor its corners than the body grown by Margin.
  local room = math.max(0, c.my + c.oy - math.max(self.bottom, self.yb + reach))
  local line = self:frontAt(c.knock)
  local tb = line - room >= self.bottom - EPS and self:frontTime(line - room) - c.knock or math.huge
  c.room = room
  local life = math.max(2 * FT, math.min(tb, avalanche.CELL_LIFE))
  c.pace = tb < life and tb / life or 1
  c.stop = c.knock + life
  -- Tumbling no faster than keeps its corners within a quarter of TRAVEL_SPEED.
  local spin = (avalanche.Random() < 0.5 and -1 or 1) * avalanche.CELL_SPIN * (0.5 + 0.5 * avalanche.Random())
  if reach > EPS then
    spin = clamp(spin, -0.25 * self.most / (reach * (1 + 2 * life)), 0.25 * self.most / (reach * (1 + 2 * life)))
  end
  c.spin = spin
end

-- cellAt returns a cell's corners at t (unmirrored; UL, LL, UR, LR of its art), its strength (of its own), its middle
-- and how far toward snow it has tinted (0 to 1).
function runProto:cellAt(c, t)
  local FT = avalanche.FADE_TIME
  if t < c.knock then
    local sx, sy = self:shudder(c, t)
    local out = c.out or {}
    c.out = out
    for i = 1, 4 do
      local p = c.c[i]
      local o = out[i] or {}
      o.x, o.y, o.u, o.v = p.x + sx, p.y + sy, p.u, p.v
      out[i] = o
    end
    return out, ramp(self.timing.Body.In[1], self.timing.Body.In[2], t), c.mx + sx, c.my + sy, 0
  end
  local tau = math.min(t, c.stop) - c.knock
  local px = c.mx + c.ox
  local py = c.my + c.oy - math.min(c.room, self:frontAt(c.knock) - self:frontAt(c.knock + tau * c.pace))
  local ang = c.spin * (tau + tau * tau)
  local cr, sr = math.cos(ang), math.sin(ang)
  local out = c.out or {}
  c.out = out
  for i = 1, 4 do
    local p = c.c[i]
    local dx, dy = p.x - c.mx, p.y - c.my
    local o = out[i] or {}
    o.x, o.y, o.u, o.v = px + dx * cr - dy * sr, py + dx * sr + dy * cr, p.u, p.v
    out[i] = o
  end
  return out, clamp((c.stop - t) / FT, 0, 1), px, py, ramp(c.knock, c.stop, t)
end

-- planRock works out a boulder's way (unmirrored): set off ahead of the front, falling onto the drift, bouncing once and
-- rolling out toward the nearer side; its way ending where it would leave the body grown by Margin or ROCK_LIFE later.
function runProto:planRock(r, i, n)
  local Rk = self.timing.Rocks
  local FT = avalanche.FADE_TIME
  local s = self.s
  r.half = math.min(between(Rk.Size) * s / 2, self.room / (2 * math.sqrt(2)))
  local reach = r.half * math.sqrt(2)
  r.reach = reach
  local share = avalanche.ROCK_FROM + (avalanche.ROCK_TO - avalanche.ROCK_FROM) * (i - 0.5) / n
  r.born = self.frontFrom + self.frontDur * share + FT * 0.25 * avalanche.Random()
  local lo, hi = self.xl + reach, math.max(self.xl + reach, self.xr - reach)
  r.x0 = clamp(self.bodyLeft + self.w * avalanche.Random(), lo, hi)
  local blo, bhi = self.yb + reach, math.max(self.yb + reach, self.yt - reach)
  r.y0 = clamp(self:frontAt(r.born) - reach, blo, bhi)
  local most = avalanche.ROCK_FALL * self.most
  local v0 = math.min(self:frontSpeed(r.born), 0.5 * most)
  local g = avalanche.ROCK_G * s
  -- Where it lands: on the drift's crest as it is when it lands (found in a few rounds: where it lands, when).
  local g0 = g
  r.tl = 0
  for _ = 1, 4 do
    local level = self.timing.Drift and self:driftAt(r.born + r.tl) or 0
    -- drift.png's crest is soft and bumpy: a boulder sits a little into it.
    r.yl = math.min(r.y0, clamp(self.bottom + 0.85 * level + reach * 0.3, blo, bhi))
    local dy = r.y0 - r.yl
    g = g0
    if dy > EPS and v0 * v0 + 2 * g * dy > most * most then
      g = math.max(EPS, (most * most - v0 * v0) / (2 * dy))
    end
    r.tl = dy > EPS and (-v0 + math.sqrt(v0 * v0 + 2 * g * dy)) / g or 0
  end
  r.v0, r.g = v0, g
  r.vb = (Rk.Bounce or 0) * (v0 + g * r.tl)
  r.ta = r.vb > 0 and 2 * r.vb / g or 0
  r.vx = (r.x0 < self.cx and -1 or 1) * avalanche.ROCK_ROLL * s
  local edge = r.vx < 0 and lo or hi
  local tx = r.tl + (math.abs(r.vx) > EPS and math.abs(edge - r.x0) / math.abs(r.vx) or math.huge)
  local life = math.max(2 * FT, math.min(tx, avalanche.ROCK_LIFE))
  r.stop = r.born + life
  r.edge = edge
  local spin = (Rk.Spin or 0) * (0.6 + 0.4 * avalanche.Random()) * (r.vx < 0 and 1 or -1)
  if reach > EPS then spin = clamp(spin, -0.2 * self.most / reach, 0.2 * self.most / reach) end
  r.spin = spin
end

-- rockAt returns a boulder's middle at t (unmirrored), its half size, its turn and its strength (of its own).
function runProto:rockAt(r, t)
  local FT = avalanche.FADE_TIME
  local tau = clamp(t, r.born, r.stop) - r.born
  local x, y = r.x0, r.yl
  if tau < r.tl then
    y = r.y0 - (r.v0 * tau + r.g * tau * tau / 2)
  else
    local after = tau - r.tl
    if after < r.ta then
      y = r.yl + r.vb * after - r.g * after * after / 2
    end
    x = r.x0 + r.vx * after
    x = r.vx < 0 and math.max(x, r.edge) or math.min(x, r.edge)
  end
  local a = 0
  if t >= r.born and t < r.stop then
    a = math.min(ramp(r.born, r.born + FT, t), 1 - ramp(r.stop - FT, r.stop, t))
  end
  return x, y, r.half, r.spin * tau, a
end

function runProto:beginClose()
  local C = self.timing
  local Rm, Bd, Fr, Rk, Dr, Pw, Gl = C.Rumble, C.Body, C.Front, C.Rocks, C.Drift, C.Powder, C.Glints
  if Bd == nil or Fr == nil then
    return
  end
  local s, FT = self.s, avalanche.FADE_TIME
  self:planFront()
  local D = self.delay
  self.shake1, self.shake2 = 2 * math.pi * avalanche.Random(), 2 * math.pi * avalanche.Random()
  self.tremble = Rm and math.min((Rm.Tremble or 0) * s, 0.3 * self.most / (2 * math.pi * avalanche.TREMBLE_RATE * 1.2))
    or 0
  local tile = Bd.Tile and Bd.Tile * s
  self.cells = self:lattice(Bd.Cell * s, avalanche.MAX_CELLS, Bd.Jitter or 0, tile)
  local snow = Fr.Colors and Fr.Colors[1] or "White"
  self.snow = { style:RGBA(snow) }
  for _, c in ipairs(self.cells) do
    self:planCell(c)
    c.texture = self:take(LAYERS.cell)
    c.color = self:paint(c.texture, Bd, "BLEND", nil, nil, "REPEAT", "REPEAT")
    self.clear = math.max(self.clear, c.stop)
  end
  for _, p in ipairs(self.puffs) do
    local shadow = p.lag < avalanche.SHADOW_LAG and Fr.Colors and Fr.Colors[2]
    p.texture = self:take(shadow and LAYERS.shadow or LAYERS.puff)
    p.color = self:paint(p.texture, Fr, "BLEND", shadow or snow, p.art)
    p.born = self.frontFrom
    p.stop = self.frontTo + avalanche.PUFF_OUT
    self.clear = math.max(self.clear, p.stop)
  end
  if Dr ~= nil then
    self.drift = self:take(LAYERS.drift)
    self.driftColor = self:paint(self.drift, Dr, "BLEND", nil, nil, "REPEAT", "CLAMP")
    self.clear = math.max(self.clear, Dr.Out[2] + D)
  end
  if Rk ~= nil then
    for i = 1, Rk.Count do
      local r = {}
      self:planRock(r, i, Rk.Count)
      r.texture = self:take(LAYERS.rock)
      r.color = self:paint(r.texture, Rk, "BLEND", nil, Rk.Textures[(i - 1) % #Rk.Textures + 1])
      table.insert(self.rocks, r)
      self.clear = math.max(self.clear, r.stop)
    end
  end
  -- The sift: flakes trickling from the top edge as the mountain rumbles.
  if Rm ~= nil and (Rm.Sift or 0) > 0 then
    local M = { Texture = Rm.Texture, Color = Rm.Color, Alpha = Rm.Alpha, BlendMode = Rm.BlendMode,
      Size = Rm.Size or avalanche.SIFT_SIZE, Life = avalanche.SIFT_LIFE }
    for i = 1, Rm.Sift do
      local born = Rm.Time[1] + span(Rm.Time) * avalanche.Random()
      local x = self.bodyLeft + self.w * avalanche.Random()
      local v = avalanche.SIFT_FALL * s * (0.6 + 0.6 * avalanche.Random())
      self:makeMote(M, "sift", i, born, x, self.bodyTop, (avalanche.Random() - 0.5) * 0.3 * v, -v, "BLEND", nil,
        LAYERS.sift)
    end
  end
  -- The powder off the drift's crest as the front ends, and the glints in it; gone by Out's end.
  if Dr ~= nil then
    local until1 = Dr.Out[2] + D
    local crest = self:driftAt(self.frontTo)
    if Pw ~= nil then
      for i = 1, Pw.Count do
        local born = math.min(self.frontTo + FT * avalanche.Random(), until1 - 2 * FT)
        local x = self.bodyLeft + self.w * avalanche.Random()
        local rise = (Pw.Rise or 0) * s * (0.6 + 0.6 * avalanche.Random())
        local across = (Pw.Drift or 0) * s * (2 * avalanche.Random() - 1)
        self:makeMote(Pw, "powder", i, born, x, self.bottom + crest, across, math.max(0, rise), "BLEND", until1,
          LAYERS.powder)
      end
    end
    if Gl ~= nil then
      local from = self.frontTo
      local to = math.max(from, math.min(Dr.Out[1] + D, until1 - 2 * FT))
      for i = 1, Gl.Count do
        local born = from + (to - from) * avalanche.Random()
        local x = self.bodyLeft + self.w * avalanche.Random()
        local y = self.bottom + crest + 0.35 * self.h * avalanche.Random()
        self:makeMote(Gl, "glint", i, born, x, y, 0, 0, "ADD", until1, LAYERS.glint)
      end
    end
  end
end

function runProto:drawClose(t)
  if self.timing.Front == nil or self.timing.Body == nil then
    return
  end
  local strength = self.strength
  -- The cells: shaking where they lie, then carried down.
  local snow = self.snow
  for _, c in ipairs(self.cells) do
    local pts, a, _, _, k = self:cellAt(c, t)
    if a <= 0 then
      c.texture:Hide()
    else
      local q = {}
      for i, p in ipairs(pts) do
        q[i] = { x = p.x, y = p.y, u = p.u, v = p.v }
      end
      self:fit(q)
      self:quad(c.texture, q[1], q[2], q[3], q[4])
      local cc = c.color
      c.texture:SetVertexColor(lerp(cc[1], snow[1], k), lerp(cc[2], snow[2], k), lerp(cc[3], snow[3], k),
        cc[4] * a * strength)
    end
  end
  -- The front's puffs.
  for _, p in ipairs(self.puffs) do
    local x, y, half, ang, a = self:puffAt(p, t)
    if a <= 0 or half <= 0 then
      p.texture:Hide()
    else
      self:turned(p.texture, x, y, half, ang)
      tint(p.texture, p.color, a * strength)
    end
  end
  -- The boulders.
  for _, r in ipairs(self.rocks) do
    local x, y, half, ang, a = self:rockAt(r, t)
    if a <= 0 or half <= 0 then
      r.texture:Hide()
    else
      local reach = half * math.sqrt(2)
      x, y = self:hold(x, y, reach, reach)
      self:turned(r.texture, x, y, half, ang)
      tint(r.texture, r.color, a * strength)
    end
  end
  -- The drift: from the body's bottom up to its level, its crest at its top, tiled across.
  if self.drift ~= nil then
    local level, a = self:driftAt(t)
    if a <= 0 or level <= EPS or self.driftMost <= EPS then
      self.drift:Hide()
    else
      local tile = avalanche.DRIFT_ASPECT * self.driftMost
      local y0, y1 = self.bottom, self.bottom + level
      local u0, u1 = (self.xl - self.bodyLeft) / tile, (self.xr - self.bodyLeft) / tile
      local v1 = level / self.driftMost
      self:quad(self.drift, { x = self.xl, y = y1, u = u0, v = 0 }, { x = self.xl, y = y0, u = u0, v = v1 },
        { x = self.xr, y = y1, u = u1, v = 0 }, { x = self.xr, y = y0, u = u1, v = v1 })
      tint(self.drift, self.driftColor, a * strength)
    end
  end
  self:drawMotes(t, strength)
end

-- bound returns when the run's last part will have gone at the latest, from its body and numbers alone (nothing taken;
-- closed form): the growth and the front drawn out as they would be, every cell, boulder and mote its longest.
function runProto:bound()
  local O, FT = self.timing, avalanche.FADE_TIME
  local last = self.part
  local function at(t)
    last = math.max(last, t)
  end
  if self.phase == "Open" then
    local Bu, Be, Du = O.Burr, O.Beam, O.Dust
    if Bu == nil or Be == nil then
      return last
    end
    self:planOpen()
    at(self.away[2])
    if Du ~= nil then
      at(math.max(self.beamTo, Bu.Time[2]) + lifeMost(Du.Life))
    end
    return last
  end
  local Rm, Bd, Fr, Rk, Dr = O.Rumble, O.Body, O.Front, O.Rocks, O.Drift
  if Bd == nil or Fr == nil then
    return last
  end
  -- The front at its slowest: no puff's way is longer than the body grown by Margin corner to corner.
  local E = avalanche.FRONT_EASE
  local far = math.max(self.h, math.sqrt((self.xr - self.xl) ^ 2 + (self.yt - self.yb) ^ 2))
  local dur = math.max(span(Fr.Time), self.most > 0 and (1 + E) * far / (0.85 * self.most) or 0)
  local D = dur - span(Fr.Time)
  local frontTo = Fr.Time[1] + dur
  at(frontTo + math.max(2 * FT, avalanche.CELL_LIFE, avalanche.PUFF_OUT))
  if Rk ~= nil then
    at(Fr.Time[1] + dur * avalanche.ROCK_TO + 0.25 * FT + math.max(2 * FT, avalanche.ROCK_LIFE))
  end
  if Dr ~= nil then
    at(Dr.Out[2] + D)
  end
  if Rm ~= nil and (Rm.Sift or 0) > 0 then
    at(Rm.Time[2] + avalanche.SIFT_LIFE[2])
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
  avalanche.living[self] = true
  local driver = avalanche:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      avalanche:Step(elapsed)
    end)
  end
end

function avalanche:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

avalanche.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = avalanche.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function avalanche:Step(elapsed)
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
  avalanche.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(avalanche.pool, t)
  end
  self.burr, self.tip, self.palm, self.drift = nil, nil, nil, nil
  self.segs, self.tines, self.fill, self.motes, self.cells, self.puffs, self.rocks, self.taken =
    {}, {}, {}, {}, {}, {}, {}, {}
  self.own = {}
end

avalanche:Init()
