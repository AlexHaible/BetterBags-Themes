local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no caravan then, and HeraldHooks, finding no engine, leaves every panel
-- alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Caravan opens a Next panel as a caravan wagon rolls in and the window unfurls like a tent canopy: a vulpera wagon
-- rolls in along the body's bottom from the outer side, its alpacas walking ahead in harness, its wheels turning exactly
-- as far as it rolls, and eases to a stop at the body's middle, bouncing on its springs; dust and sand kick up from its
-- wheels; two tent poles spring up at the body's sides, brass caps on top, and cords snap taut from the caps to the
-- wagon's roof; the rolled canopy rises from the roof up the body, widening to its width, and below it the body's art
-- unrolls row by row, billowing as it catches the air, then pulling taut, warm at the roll; the lantern glows while the
-- wagon waits; then it rolls on toward the inner side and fades, and the panel shows under the pitched canopy. It closes
-- the panel as a sandstorm sweeps it away while a fox tail flicks out of frame: a wall of blowing sand sweeps across
-- from the outer side, its leading edge soft, its art racing with the wind; the window (the body's art as a sheet of
-- cells) flutters as the front passes, then tears loose cell by cell from the outer column inward, each lifting and
-- tumbling down-wind and up, spinning about its middle and foreshortened as it turns, carried off and fading; sand
-- streaks race across and grains whirl along; as the storm clears a fluffy fennec tail flicks into view at the bottom
-- inner corner and whisks up and out of frame: the fox has scampered off with the caravan (Panel.Caravan; the Races -
-- Vulpera theme).
-- The sibling of Herald.lua ... Soar.lua: the same contract, driven by HeraldHooks, the same means (pooled 1 x 1 quads on
-- its own layer, DIALOG level 59, over every panel, their corners moved with SetVertexOffset; the calls Soar makes:
-- style:TexturePath and style:RGBA (BetterBags next/style.lua: RGBA at line 172, TexturePath at 202), SetTexture with
-- both wrap modes (CLAMP and REPEAT, the client's WRAPMODE values, Blizzard_SharedXML/UI.xsd), SetBlendMode,
-- SetVertexColor, SetVertexOffset, SetTexCoord's eight numbers, SetDrawLayer, SetSnapToPixelGrid and
-- SetTexelSnappingBias; the body's rect only through panel:BodyRect(), its side through panel.side). The wheels, the
-- tumbling cells and every turned part are turned by moving their four corners (SetVertexOffset), as Soar turns its
-- seal's wheels. One gradient: the haze's leading band (SetGradient with style:CreateColor, BetterBags next/style.lua
-- line 188, as Stampede's drawKodo and Avalanche's chain), its orientation read from the vertex slots quad reports (on a
-- panel on the left the slots fall elsewhere: Mag'har review 1 and 2). take hands a pooled texture out with
-- SetVertexColor, which clears any gradient (warcraft.wiki.gg Region:SetVertexColor). quad is Hunt's: it says which
-- corner landed in which vertex slot, and keeps a concave quad's split as it turns it over.
--
-- Art is drawn for a panel on the right of the screen, whose inner side (away from its screen edge) is the body's left:
-- the outer side is the body's right. On a panel on the left everything is mirrored about the middle of the body, the
-- art of what tiles the body (from where the panel's own fill starts, FillRect) kept the right way round. Every canvas
-- position is data: the wagon's Hubs, WheelRadius, Roof, Lamp, Hitch and Ground, the alpacas' Harness, the tail's Root,
-- the frame counts. The wheel's rim is WHEEL_RIM of its canvas (wheel.png).
--
-- Every fade is by time (at least FADE_TIME, over several frames at 30 a second: the Tauren reviews), never from nothing
-- to full in a frame; where two fades meet the gentler is taken (their least), never their product. Every eased growth
-- is at least PANEL_FADE long. Everything travelling (the wagon and every corner of its wheels, the alpacas, a pole's top,
-- a cord's end, the roll and every corner of a canopy cell as it unrolls and billows, the haze's front, every corner of a
-- fluttering or torn cell, a streak, a grain, the tail) is bounded in its whole speed, across and down together, by
-- TRAVEL_SPEED (scaled): what cannot travel its whole way in its time starts nearer (the wagon, a pole, a cord, the
-- roll, the haze), fading in there by time; nothing is ever drawn out (Reveal and Away are the data's: Soar review A1).
-- Nothing is cut at the body grown by Margin: what moves ends its path inside it and fades evenly by time before its
-- path ends (the Troll frog's rule). A body of nothing draws nothing out of it and divides by nothing (the Undead review).
-- Every part moves in the body grown by Margin clipped to the screen (Soar and Hunt reviews).
--
-- Opening (Pitch):
--   The wagon (Wagon): wagon.png (512 x 256, facing right, its wheels drawn apart) Size across (the convoy, wagon and
--     team, held to CONVOY of the room's width and the room's height), its canvas's Ground line on the body's bottom.
--     Time = { arrive, stop, leave, gone }: from where its rear is at the room's outer edge (nearer where that is too far
--     to roll in its time within TRAVEL_SPEED, its wheels' corners counted: WHEEL_SPEED), fading in over FADE_TIME, it
--     rolls toward the inner side, eased out to a stop with its middle on the body's middle; there it bounces on its
--     springs (BOUNCE of its height, ROCK radians, BOUNCE_RATE a second, damped by BOUNCE_DAMP and settled by the
--     leave: the body rocks, the wheels do not); it waits; then rolls on toward the inner side, eased in, as far as the
--     room and TRAVEL_SPEED let its convoy, fading evenly over the longer of FADE_TIME and LEAVE_FADE of its way by its
--     end. It faces its way. Its wheels (Wheel, one at each of Hubs, WheelRadius of its height) turn exactly as far as it
--     rolls: the distance over the radius.
--   The team (Team): Count (1 or 2) alpacas (alpaca.png, Frames square drawings side by side, facing right) Size across,
--     ahead of the wagon, the first's Harness at the hitch across (Hitch on the wagon's canvas), each Gap ahead of the
--     last, standing on the ground, bobbing as they walk; their frames step FrameRate a second on a clock that runs only
--     while the wagon moves.
--   The poles (Poles): two tent poles (pole.png, seamless along) Width wide in the body's two sides, springing up from
--     its bottom to its top over Time (overshooting POLE_OVERSHOOT and settling, eased like Hunt's hide; from partway up
--     where the whole way would pass TRAVEL_SPEED), a brass Cap (2 Width across) on each; in over FADE_TIME, out over
--     Away. With Cord, a cord (cord.png) from each cap to the wagon's roof, snapping out from the cap over the longer of
--     PANEL_FADE and what TRAVEL_SPEED needs from when the poles are up and the wagon still, fading by the leave.
--   The canopy (Canopy): the body's own art (Texture, Tile: the body art's file size, as the panel's fill tiles it) as a
--     lattice of cells about Cell across (at most MAX_CANOPY) on shared vertices. The roll (Roll, roll.png) rises from the
--     wagon's roof (Roof) to the body's top over Time less Stagger (smoothstep; from higher up where the climb would pass
--     TRAVEL_SPEED), widening from ROLL_FROM of the wagon's width to the body's, thinning as it unrolls; the art unrolls
--     behind it, and below the roof down to the body's bottom (behind the wagon) together with it. What lies between the
--     two fronts and within the roll's width shows, each cell fading in over FADE_TIME from when it first shows. The
--     unrolled cloth billows (a wave trailing the roll, Billow of a cell's height, damped below it, held to BILLOW_SHARE
--     of TRAVEL_SPEED) and is tinted Tint near the roll, settling to its own colour; both are pulled taut (to nothing) over
--     the canopy's last Stagger (at least PANEL_FADE), so every cell is in place and still by Time's end (Reveal's start:
--     Check). The roll fades at the top. Cells fade over Away.
--   The dust (Dust): Count puffs (Texture; every third a Grain where it has one) kicked up from the wheels as it rolls in
--     and stops, thrown back and up (DUST_KICK), drifting and fading by time inside the room.
--   The lamp (Lamp): the lantern's glow (ADD) at the wagon's Lamp, Size across, lit as it stops, pulsing Pulse a second,
--     gone with the wagon.
--   The panel shows under the pitched canopy over Reveal; the canopy and poles fade over Away.
--
-- Closing (Storm; the panel fades over Vanish and hides at Hide):
--   The haze (Haze): a wall of blowing sand (storm.png, tiled at HAZE_TILE from the world, its art racing toward the inner
--     side at Speed) over the room's height from its front to the room's outer edge, soft all round (a tent across: up
--     from nothing at its front over HAZE_BAND, down to nothing at the room's outer edge over the same; its top and
--     bottom HAZE_FADE of the room's height soft toward the room's edges; corners of two triangles each; gradients by
--     the slots), its front sweeping from the outer
--     edge to the inner by smoothstep over Time's first part (from nearer where that would pass TRAVEL_SPEED), its leading
--     HAZE_BAND soft (a gradient from nothing at the front); thickening to Alpha by smoothstep at Time's peak, thinning
--     to nothing by its end.
--   The sheet (Sheet): the body's art (Texture, Tile) as a lattice of at most MAX_SHEET cells about Cell across, over In
--     (linear, at least FADE_TIME). Once Vanish has ended (the panel gone: Check holds Strip from it) and the front has
--     passed, its vertices flutter (Flutter of a cell's least side, FLUTTER_RATE a second, a ripple down it, in over
--     FLUTTER_IN, held to a share of TRAVEL_SPEED). Each cell tears loose at its time in Strip, the outer column first,
--     each column within its own share; then flies SHEET_FLY: down-wind toward the room's inner edge and up (as far as
--     the room lets it), accelerating, tumbling (turning Tumble turns a second about an axis of its own in its plane, so
--     it is foreshortened by the turn's cosine, eased in) and spinning, held inside the room, fading evenly
--     from FLY_FADE of its flight to FLY_GONE of it (well before its way's end), receding as it goes (its size eased
--     toward RECEDE), scattered (each its own share, FLY_REACH, of the way to the inner edge, and its own lift anywhere up
--     to the room's top), its middle held so the whole of it stays inside the room as it turns.
--   The streaks (Streaks): Count sand streaks (streak.png, its head the art's right end) born evenly over Time inside the
--     haze, Length long, racing head first toward the inner side at Speed for STREAK_LIFE, in and out over FADE_TIME,
--     their way inside the room.
--   The grains (Grains): Count grains and specks (Textures in turn, else Texture; Colors in turn) whirled down-wind from
--     inside the haze, in and out over FADE_TIME, their way inside the room.
--   The tail (Tail): tail.png (Frames square drawings, its Root on each) Size across. Over Time it flicks into view at
--     the body's bottom inner corner and whisks up and out toward the room's inner edge on a playful arc, turning as it
--     goes, its frames played once at FrameRate; in over FADE_TIME, out evenly over the longer of FADE_TIME and
--     TAIL_FADE of its time by its end.
--
-- A run keeps the theme's spec, its art and its colors as it began; the close draws at the panel's strength as it began.
-- ClearTime(phase, panel) is an upper bound on when the phase's last part has gone for that panel's body (closed form);
-- a run lingers until its own clear time (run.clear).
local caravan = {}
ns.Caravan = caravan
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, caravan)

caravan.Random = math.random
caravan.BUDGET = 0.95
-- A window a part lights or moves over is at least this long (shorter, it went from nothing to full in one frame).
caravan.MIN_SPAN = 0.03
-- Every fade by time takes at least this long: linear, under 0.3 of a part's strength a frame at 30 frames a second.
caravan.FADE_TIME = 0.12
-- The panel's own alpha (Draw's return) comes and goes by smoothstep over Reveal and Vanish, at least this long:
-- smoothstep's steepest is 1.5 a span, 0.333 of it a frame at 30 a second. Every eased growth is held to it too.
caravan.PANEL_FADE = 0.15
-- Anything travelling, across and down together, at most this many units a second (scaled).
caravan.TRAVEL_SPEED = 5000
-- The least Bag Scale BetterBags allows (its slider, config/catalog.lua: min = 50): ClearTime with no body assumes it.
caravan.LEAST_SCALE = 0.5
-- What a run takes, worst case, for any data Check takes: the open, OPEN_PARTS (the wagon, MAX_HUBS wheels, MAX_TEAM
-- alpacas, the lamp, two poles, two caps, two cords, the roll), at most MAX_CANOPY cells and MAX_DUST puffs:
-- 15 + 48 + 30 = 93, under 100; the close, CLOSE_PARTS (the haze's middle, four edge pieces and eight
-- corner triangles, the tail), at most MAX_SHEET cells,
-- MAX_STREAKS streaks and MAX_GRAINS grains: 14 + 40 + 20 + 40 = 114, under 164.
caravan.MAX_HUBS = 4
caravan.MAX_TEAM = 2
caravan.MAX_CANOPY = 48
caravan.MAX_DUST = 30
caravan.MAX_SHEET = 40
caravan.MAX_STREAKS = 20
caravan.MAX_GRAINS = 40
caravan.OPEN_PARTS = 1 + 4 + 2 + 1 + 2 + 2 + 2 + 1
caravan.CLOSE_PARTS = 14
-- The wagon: wagon.png is 512 x 256; the wheel's rim is this share of wheel.png's side from its middle.
caravan.WAGON_ASPECT = 0.5
caravan.WHEEL_RIM = 0.47
caravan.GROUND = 0.98
-- The convoy (wagon and team) takes at most this share of the room's width, and its height this share of the room's.
caravan.CONVOY = 0.6
caravan.CONVOY_TALL = 0.85
-- Of TRAVEL_SPEED, what the wagon's fastest wheel corner may take.
caravan.WAGON_SHARE = 0.9
caravan.BOUNCE = 0.035
caravan.ROCK = 0.035
caravan.BOUNCE_RATE = 3.2
caravan.BOUNCE_DAMP = 6
caravan.LEAVE_FADE = 0.5
-- The least the wagon rolls on, of its width (where TRAVEL_SPEED allows): it stops off the middle for it.
caravan.LEAVE_ROOM = 0.45
-- The team: a walking alpaca bobs this share of its size.
caravan.TEAM_BOB = 0.02
caravan.TEAM_HOOVES = 0.97
-- The poles: overshoot, and their share of TRAVEL_SPEED; the eased settle's reach (Soar's TIER_REACH).
caravan.POLE_OVERSHOOT = 0.05
caravan.SETTLE_REACH = 0.7
caravan.POLE_SHARE = 0.9
caravan.CORD_THICK = 0.5
-- The canopy: the roll starts this share of the wagon's width wide, roll.png is 256 x 32, it thins to ROLL_THIN as it
-- unrolls; the billow's wave length and damping in cells' heights, its share of TRAVEL_SPEED; the tint's reach.
caravan.ROLL_FROM = 0.55
caravan.ROLL_ASPECT = 8
caravan.ROLL_THICK = 0.4
caravan.ROLL_THIN = 0.7
caravan.RISE_SHARE = 0.8
-- (not a whole number of cells: the wave would lie still at every vertex once the roll is up)
caravan.BILLOW_WAVE = 2.6
caravan.BILLOW_DAMP = 1.5
caravan.BILLOW_SHARE = 0.1
caravan.BILLOW_FOLD = 0.5
caravan.TINT_REACH = 1.5
-- The dust.
caravan.DUST_KICK = 220
-- The haze: its art's tile, its soft band, its share of TRAVEL_SPEED.
caravan.HAZE_TILE = 256
caravan.HAZE_BAND = 120
caravan.HAZE_STEP = 0.3
caravan.HAZE_ROOM = 0.4
caravan.HAZE_FADE = 0.22
caravan.HAZE_SHARE = 0.9
-- The sheet: the flutter, the flight, the tumble.
caravan.FLUTTER_RATE = 5
caravan.FLUTTER_IN = 0.12
caravan.FLUTTER_SHARE = 0.1
caravan.SHEET_FLY = 0.7
-- A torn cell fades evenly from FLY_FADE of its flight to FLY_GONE of it (gone well before its way's end), receding to
-- RECEDE of its size; it goes FLY_REACH (least, most) of the way to the room's inner edge.
caravan.FLY_FADE = 0.3
caravan.FLY_GONE = 0.8
caravan.RECEDE = 0.35
caravan.FLY_REACH = { 0.15, 1 }
caravan.FLY_SHARE = 0.55
caravan.TUMBLE_IN = 0.08
caravan.SPIN = 0.5
caravan.MAX_TUMBLE = 1.6
-- The streaks and grains.
caravan.STREAK_LIFE = 0.32
caravan.STREAK_DROP = 0.08
caravan.GRAIN_SPEED = 520
-- The tail.
caravan.TAIL_FADE = 0.35
caravan.TAIL_RISE = 0.9
caravan.TAIL_ARC = 0.25
caravan.TAIL_FROM = -0.35
caravan.TAIL_TO = 0.55

caravan.KEYS = { Open = true, Close = true }
caravan.OPEN_KEYS = { Reveal = true, Away = true, Margin = true, Wagon = true, Team = true, Poles = true, Canopy = true,
  Dust = true, Lamp = true }
caravan.WAGON_KEYS = { Texture = true, Wheel = true, Color = true, Alpha = true, BlendMode = true, Size = true,
  Hubs = true, WheelRadius = true, Roof = true, Lamp = true, Hitch = true, Ground = true, Time = true }
caravan.TEAM_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Frames = true,
  FrameRate = true, Harness = true, Count = true, Gap = true }
caravan.POLES_KEYS = { Texture = true, Cap = true, Cord = true, Color = true, Alpha = true, BlendMode = true,
  Width = true, Time = true }
caravan.CANOPY_KEYS = { Texture = true, Roll = true, Color = true, Alpha = true, BlendMode = true, Tile = true,
  Cell = true, Time = true, Stagger = true, Billow = true, Tint = true }
caravan.DUST_KEYS = { Texture = true, Grain = true, Colors = true, Alpha = true, BlendMode = true, Count = true,
  Size = true, Life = true }
caravan.LAMP_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Pulse = true }
caravan.CLOSE_KEYS = { Hide = true, Vanish = true, Margin = true, Haze = true, Sheet = true, Streaks = true,
  Grains = true, Tail = true }
caravan.HAZE_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Speed = true, Time = true }
caravan.SHEET_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, Cell = true,
  In = true, Strip = true, Tumble = true, Flutter = true }
caravan.STREAKS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Length = true,
  Speed = true, Time = true }
caravan.GRAINS_KEYS = { Texture = true, Textures = true, Colors = true, Alpha = true, BlendMode = true, Count = true,
  Size = true, Life = true }
caravan.TAIL_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Frames = true,
  FrameRate = true, Root = true, Time = true }

local N, SIZE, WINDOW, NAMES = "number", "size", "window", "names"
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Wagon = "Open.Wagon", Team = "Open.Team", Poles = "Open.Poles",
    Canopy = "Open.Canopy", Dust = "Open.Dust", Lamp = "Open.Lamp" },
    kinds = { Reveal = WINDOW, Away = WINDOW, Margin = "nonnegative?" } },
  ["Open.Wagon"] = { keys = "WAGON_KEYS", kinds = { Texture = "texture", Wheel = "texture", Alpha = N,
    Size = "positive", Hubs = "hubs?", WheelRadius = "radius?", Roof = "point?", Lamp = "point?", Hitch = "point?",
    Ground = "unit?", Time = "times4" } },
  ["Open.Team"] = { keys = "TEAM_KEYS", kinds = { Texture = "texture", Alpha = N, Size = "positive",
    Frames = "count1?", FrameRate = "positive", Harness = "point?", Count = "count?", Gap = "nonnegative?" } },
  ["Open.Poles"] = { keys = "POLES_KEYS", kinds = { Texture = "texture", Cap = "texture", Cord = "texture?", Alpha = N,
    Width = "positive", Time = WINDOW } },
  ["Open.Canopy"] = { keys = "CANOPY_KEYS", kinds = { Texture = "texture", Roll = "texture", Alpha = N,
    Tile = "positive?", Cell = "positive", Time = WINDOW, Stagger = "nonnegative?", Billow = "half?" } },
  ["Open.Dust"] = { keys = "DUST_KEYS", kinds = { Texture = "texture", Grain = "texture?", Colors = NAMES, Alpha = N,
    Count = "count", Size = SIZE, Life = "life" } },
  ["Open.Lamp"] = { keys = "LAMP_KEYS", kinds = { Texture = "texture", Alpha = N, Size = "positive",
    Pulse = "nonnegative?" } },
  Close = { keys = "CLOSE_KEYS", parts = { Haze = "Close.Haze", Sheet = "Close.Sheet", Streaks = "Close.Streaks",
    Grains = "Close.Grains", Tail = "Close.Tail" },
    kinds = { Hide = N, Vanish = WINDOW, Margin = "nonnegative?" } },
  ["Close.Haze"] = { keys = "HAZE_KEYS", kinds = { Texture = "texture", Alpha = "unit?", Speed = "nonnegative?",
    Time = "times3" } },
  ["Close.Sheet"] = { keys = "SHEET_KEYS", kinds = { Texture = "texture", Alpha = N, Tile = "positive?",
    Cell = "positive", In = WINDOW, Strip = WINDOW, Tumble = "tumble?", Flutter = "flutter?" } },
  ["Close.Streaks"] = { keys = "STREAKS_KEYS", kinds = { Texture = "texture", Alpha = N, Count = "count",
    Length = "positive", Speed = "speed", Time = WINDOW } },
  ["Close.Grains"] = { keys = "GRAINS_KEYS", kinds = { Texture = "texture?", Textures = "textures?", Colors = NAMES,
    Alpha = N, Count = "count", Size = SIZE, Life = "life" } },
  ["Close.Tail"] = { keys = "TAIL_KEYS", kinds = { Texture = "texture", Alpha = N, Size = "positive",
    Frames = "count1?", FrameRate = "positive", Root = "point?", Time = WINDOW } },
}

local function add(list, path, needs)
  for _, need in ipairs(needs) do
    table.insert(list, { path .. "." .. need[1], need[2] })
  end
end

local NEEDS = { { "Open.Reveal", WINDOW }, { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW } }
add(NEEDS, "Open.Wagon", { { "Texture", "texture" }, { "Wheel", "texture" }, { "Size", "positive" },
  { "Time", "times4" } })
add(NEEDS, "Open.Team", { { "Texture", "texture" }, { "Size", "positive" }, { "FrameRate", "positive" } })
add(NEEDS, "Open.Poles", { { "Texture", "texture" }, { "Cap", "texture" }, { "Width", "positive" },
  { "Time", WINDOW } })
add(NEEDS, "Open.Canopy", { { "Texture", "texture" }, { "Roll", "texture" }, { "Cell", "positive" },
  { "Time", WINDOW } })
add(NEEDS, "Open.Dust", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE }, { "Life", "life" } })
add(NEEDS, "Open.Lamp", { { "Texture", "texture" }, { "Size", "positive" } })
add(NEEDS, "Close.Haze", { { "Texture", "texture" }, { "Time", "times3" } })
add(NEEDS, "Close.Sheet", { { "Texture", "texture" }, { "Cell", "positive" }, { "In", WINDOW }, { "Strip", WINDOW } })
add(NEEDS, "Close.Streaks", { { "Texture", "texture" }, { "Count", "count" }, { "Length", "positive" },
  { "Speed", "speed" }, { "Time", WINDOW } })
add(NEEDS, "Close.Grains", { { "Count", "count" }, { "Size", SIZE }, { "Life", "life" } })
add(NEEDS, "Close.Tail", { { "Texture", "texture" }, { "Size", "positive" }, { "FrameRate", "positive" },
  { "Time", WINDOW } })

local MESSAGES = {
  [N] = "a number",
  [SIZE] = "two numbers more than nothing, the first no larger",
  [WINDOW] = "two numbers from 0, the first earlier",
  times3 = "three numbers from 0, each later",
  times4 = "four numbers from 0, each later",
  [NAMES] = "palette names",
  ["hubs?"] = "from 1 to 4 points on its canvas (two shares from 0 to 1 each)",
  ["radius?"] = "a share more than nothing, at most 0.5",
  ["unit?"] = "a share from 0 to 1",
  ["half?"] = "a share from 0 to 0.5",
  ["flutter?"] = "a share from 0 to 0.3",
  ["tumble?"] = "turns a second from 0 to " .. caravan.MAX_TUMBLE,
  speed = "more than nothing, at most " .. caravan.TRAVEL_SPEED,
  count = "a whole number from 0",
  ["count?"] = "a whole number from 0",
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
  elseif kind == "times3" then
    return two and num(v[3]) and v[1] >= 0 and v[1] < v[2] and v[2] < v[3]
  elseif kind == "times4" then
    return two and num(v[3]) and num(v[4]) and v[1] >= 0 and v[1] < v[2] and v[2] < v[3] and v[3] < v[4]
  elseif kind == "hubs?" then
    if v == nil then return true end
    if type(v) ~= "table" or #v < 1 or #v > caravan.MAX_HUBS then return false end
    for _, p in ipairs(v) do
      if not point(p) then return false end
    end
    return true
  elseif kind == "radius?" then
    return v == nil or (num(v) and v > 0 and v <= 0.5)
  elseif kind == "unit?" then
    return v == nil or unit(v)
  elseif kind == "half?" then
    return v == nil or (num(v) and v >= 0 and v <= 0.5)
  elseif kind == "flutter?" then
    return v == nil or (num(v) and v >= 0 and v <= 0.3)
  elseif kind == "tumble?" then
    return v == nil or (num(v) and v >= 0 and v <= caravan.MAX_TUMBLE)
  elseif kind == "speed" then
    return num(v) and v > 0 and v <= caravan.TRAVEL_SPEED
  elseif kind == "point?" then
    return v == nil or point(v)
  elseif kind == "life" then
    return (num(v) and v > 0) or (two and v[1] > 0 and v[1] <= v[2])
  elseif kind == "count" then
    return count(v)
  elseif kind == "count?" then
    return v == nil or count(v)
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
local ART_KEYS = { "Texture", "Wheel", "Cap", "Cord", "Roll", "Grain" }
local ART_LISTS = { "Textures" }
local COLOR_KEYS = { "Color", "Tint" }

-- Check returns what a Panel.Caravan gets wrong, each as "Panel.Caravan.<path>: problem" (unknown keys, non-tables,
-- kinds, what a run needs, parts without what they belong to, art and colours its theme lacks; the open's Reveal by
-- BUDGET and at least PANEL_FADE, Away from Reveal's end and at least FADE_TIME; the wagon's times in order, its roll in
-- at least PANEL_FADE and its roll out at least 2 FADE_TIME; the canopy from the wagon's stop, its rise at least
-- PANEL_FADE and done by Reveal's start; the poles at least PANEL_FADE and up by the canopy's end; the wagon leaving no
-- earlier than the canopy's end; the close's Vanish by Hide and at least PANEL_FADE, the sheet up by Vanish's start over
-- at least FADE_TIME, no cell torn before Vanish's end, the haze's times in order with each part at least PANEL_FADE, the
-- tail after the haze's peak and at least 2 FADE_TIME; the caps; MIN_SPAN for every window a part lights or moves over;
-- lives of 2 FADE_TIME); empty for one with nothing wrong. Bad data is refused here rather than drawn some way: the hooks
-- turn themselves off for the session on any failure in a run. Names are read against theme's Palette and Textures
-- (the theme in use, NextStyle's, when none is given); a file by path or ID, or a colour given outright, is what it is.
---@param spec table
---@param theme? table
---@return string[]
function caravan:Check(spec, theme)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Caravan." .. path .. ": " .. text)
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
    return { "Panel.Caravan: a table" }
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
  local function number(node, name)
    return node ~= nil and type(node[name]) == "number" and finite(node[name]) and node[name] or 0
  end
  local FT, PF = self.FADE_TIME, self.PANEL_FADE

  local O = part(spec, "Open")
  local reveal = O and win(O, "Reveal")
  if reveal and reveal[2] > self.BUDGET then
    problem("Open.Reveal", "ends by " .. self.BUDGET .. ", the second a bank waits for its panel")
  end
  local Wg, Tm, Po, Ca, Du = part(O, "Wagon"), part(O, "Team"), part(O, "Poles"), part(O, "Canopy"), part(O, "Dust")
  if (Po or Ca) and not named["Open.Away"] and not fits(WINDOW, O.Away) then
    problem("Open.Away", MESSAGES[WINDOW])
  end
  needs(O, "Team", "Wagon", "Open.Team", "it pulls the wagon")
  needs(O, "Canopy", "Wagon", "Open.Canopy", "it unfurls from its roof")
  needs(O, "Dust", "Wagon", "Open.Dust", "its wheels kick it up")
  needs(O, "Lamp", "Wagon", "Open.Lamp", "it hangs on it")
  needs(O, "Poles", "Wagon", "Open.Poles", "their cords tie to its roof")
  local times = Wg and ok(Wg, "Time", "times4") and Wg.Time or nil
  if times then
    if times[2] - times[1] < PF - EPS then
      problem("Open.Wagon.Time", "the roll in at least " .. PF .. " long")
    end
    if times[4] - times[3] < 2 * FT - EPS then
      problem("Open.Wagon.Time", "the roll out at least " .. 2 * FT .. " long")
    end
  end
  local canopy, poles = win(Ca, "Time"), win(Po, "Time")
  long(Po, "Time", "Open.Poles.Time", PF)
  if canopy then
    if times and canopy[1] < times[2] - EPS then
      problem("Open.Canopy.Time", "from the wagon's stop")
    end
    if reveal and canopy[2] > reveal[1] + EPS then
      problem("Open.Canopy.Time", "done by Reveal's start")
    end
    if not named["Open.Canopy.Stagger"] and span(canopy) - number(Ca, "Stagger") < PF - EPS then
      problem("Open.Canopy.Stagger", "leaves the rise at least " .. PF)
    end
    if poles and poles[2] > canopy[2] + EPS then
      problem("Open.Poles.Time", "up by the canopy's end")
    end
    if times and times[3] < canopy[2] - EPS then
      problem("Open.Wagon.Time", "leaving no earlier than the canopy's end")
    end
  end
  if poles and reveal and poles[2] > reveal[1] + EPS then
    problem("Open.Poles.Time", "up by Reveal's start")
  end
  most(Tm, "Count", "Open.Team.Count", self.MAX_TEAM)
  most(Du, "Count", "Open.Dust.Count", self.MAX_DUST)
  short(Du, "Life", "Open.Dust.Life", 2 * FT)
  if reveal and fits(WINDOW, O.Away) and O.Away[1] < reveal[2] - EPS then
    problem("Open.Away", "from no earlier than Reveal's end")
  end
  -- The panel's title, buttons and items come out from under the canopy over Away (Troll review 2).
  long(O, "Away", "Open.Away", FT)
  long(O, "Reveal", "Open.Reveal", PF)

  local C = part(spec, "Close")
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide + EPS then
    problem("Close.Vanish", "ends by Hide")
  end
  long(C, "Vanish", "Close.Vanish", PF)
  local Hz, Sh, St, Gr, Tl = part(C, "Haze"), part(C, "Sheet"), part(C, "Streaks"), part(C, "Grains"), part(C, "Tail")
  needs(C, "Sheet", "Haze", "Close.Sheet", "the storm tears it away")
  needs(C, "Streaks", "Haze", "Close.Streaks", "they race in it")
  needs(C, "Grains", "Haze", "Close.Grains", "they whirl in it")
  needs(C, "Tail", "Haze", "Close.Tail", "it flicks out as the storm clears")
  if Gr and Gr.Texture == nil and Gr.Textures == nil then
    problem("Close.Grains.Textures", "a texture or a list of them")
  end
  local vanish = C and win(C, "Vanish")
  local inW, strip = win(Sh, "In"), win(Sh, "Strip")
  long(Sh, "In", "Close.Sheet.In", FT)
  long(Sh, "Strip", "Close.Sheet.Strip")
  if inW and vanish and inW[2] > vanish[1] + EPS then
    problem("Close.Sheet.In", "up by Vanish's start")
  end
  if strip and vanish and strip[1] < vanish[2] - EPS then
    -- A torn cell would uncover the panel under it while it still shows (Avalanche's rule).
    problem("Close.Sheet.Strip", "from Vanish's end")
  end
  local haze = Hz and ok(Hz, "Time", "times3") and Hz.Time or nil
  if haze and (haze[2] - haze[1] < PF - EPS or haze[3] - haze[2] < PF - EPS) then
    problem("Close.Haze.Time", "each part at least " .. PF .. " long")
  end
  local tail = win(Tl, "Time")
  long(Tl, "Time", "Close.Tail.Time", 2 * FT)
  if tail and haze and tail[1] < haze[2] - EPS then
    problem("Close.Tail.Time", "after the haze's peak")
  end
  long(St, "Time", "Close.Streaks.Time")
  most(St, "Count", "Close.Streaks.Count", self.MAX_STREAKS)
  most(Gr, "Count", "Close.Grains.Count", self.MAX_GRAINS)
  short(Gr, "Life", "Close.Grains.Life", 2 * FT)
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4

---@class NextCaravanRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesCaravanRun')
end

function caravan:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function caravan:Spec()
  return style.Theme.Panel.Caravan or nil
end

function caravan:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function caravan:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

local newRun

function caravan:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function caravan:OpenTime()
  return self:OpenLock()
end

function caravan:CloseTime()
  return self:Spec().Close.Hide
end

-- ClearTime(phase, panel) is when the phase's last part has gone, for the panel's body: no run lingers past it. With no
-- panel, for a body as tall and as wide as UIParent (the most a panel's body can be), at full scale and at LEAST_SCALE.
function caravan:ClearTime(phase, panel)
  local S = self:Spec()
  if panel ~= nil then
    return newRun(S, phase, panel):bound()
  end
  local clear = 0
  for _, scale in ipairs({ 1, caravan.LEAST_SCALE }) do
    local body = { BodyRect = function()
      return 0, UIParent:GetHeight(), UIParent:GetHeight(), UIParent:GetWidth(), scale
    end }
    clear = math.max(clear, newRun(S, phase, body):bound())
  end
  return clear
end

function caravan:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(59)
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
  return range[1] + (range[2] - range[1]) * caravan.Random()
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
  return L * (0.8 + 0.2 * caravan.Random())
end

local function hyp(x, y)
  return math.sqrt(x * x + y * y)
end

-- settle returns how far into place a thing settling over its time is u of the way through (1 its place): REACH of it
-- by smoothstep to 1 + ov, then back onto 1 (Hunt's hide). Its steepest is 1.5 (1 + ov) / REACH a time.
local function settle(u, ov)
  local R = caravan.SETTLE_REACH
  u = clamp(u, 0, 1)
  if u <= R then
    return (1 + ov) * smooth(u / R)
  end
  return 1 + ov * (1 - smooth((u - R) / (1 - R)))
end

local SETTLE_STEEP = 1.5 * (1 + caravan.POLE_OVERSHOOT) / caravan.SETTLE_REACH
-- A wheel's farthest corner from its hub, over its rim's radius, and so how much faster than the wagon it goes.
local WHEEL_CORNER = 0.5 * math.sqrt(2) / caravan.WHEEL_RIM
local WHEEL_SPEED = 1 + WHEEL_CORNER

-- invert returns where in [0, 1] a rising f reaches y (bisected; f(0) and f(1) bound it).
local function invert(f, y)
  local lo, hi = 0, 1
  if f(0) >= y then return 0 end
  if f(1) < y then return 1 end
  for _ = 1, 32 do
    local mid = (lo + hi) / 2
    if f(mid) < y then lo = mid else hi = mid end
  end
  return hi
end

-- take hands out a pooled texture with nothing left of its last run: no gradient (SetVertexColor replaces one, as the
-- client does: warcraft.wiki.gg Region:SetVertexColor; BetterBags' mock likewise), the whole of its art, its corners
-- where its rect puts them, hidden.
local function take(drawLayer, sublevel)
  local t = table.remove(caravan.pool)
  if t == nil then
    local layer = caravan:Layer()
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

-- Draw layers: the canopy behind (its cells, the cords, the roll, the poles and their caps), the team and the wagon over
-- it, its wheels over the wagon, the lamp and the dust over all (OVERLAY); the close's sheet under the haze, the
-- streaks, grains and tail over it.
local LAYERS = { cell = -4, cord = -3, roll = -2, pole = -1, cap = 0, team = 1, wagon = 2, wheel = 3,
  lamp = 1, dust = 2,
  sheet = -2, haze = 1, band = 1, streak = 1, grain = 2, tail = 3 }

-- newRun makes a run of a phase over a panel's body, nothing taken or drawn yet.
newRun = function(S, phase, panel)
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    bottom = top - height, right = left + width, margin = (S[phase].Margin or 0) * scale,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, elapsed = 0,
    cells = {}, motes = {}, streaks = {}, team = {}, poles = {}, cords = {}, taken = {}, own = {},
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
  run.yb = math.min(top - height, math.max(top - height - run.margin, 0))
  run.yt = math.max(top, math.min(top + run.margin, sh))
  run.most = caravan.TRAVEL_SPEED * scale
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

function caravan:Begin(panel, phase)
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

-- ===== Motes (the open's dust and the close's grains) =====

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
-- TRAVEL_SPEED: the dust at most DUST_KICK and the grains 1.2 GRAIN_SPEED a second, both scaled as it is.
function runProto:throw(x0, y0, vx, vy, life, reach, born)
  local FT = caravan.FADE_TIME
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

-- makeMote makes a mote (its colour cycled by i, its art art or M's, its size share of Size) born at born from x0, y0,
-- setting off at vx, vy.
function runProto:makeMote(M, i, born, x0, y0, vx, vy, blend, layer, art, drawLayer, share)
  local names = M.Colors or { M.Color or "White" }
  local t = self:take(layer, drawLayer)
  local m = { texture = t, color = self:paint(t, M, blend, names[(i - 1) % #names + 1], art), born = born,
    life = lifeOf(M.Life), turn = 2 * math.pi * caravan.Random(), spin = (caravan.Random() - 0.5) * 4 }
  m.half = math.min(between(M.Size) * (share or 1) * self.s / 2, self.room / (2 * math.sqrt(2)))
  local reach = m.half * math.sqrt(2)
  m.x0, m.y0, m.vx, m.vy, m.stop = self:throw(x0, y0, vx, vy, m.life, reach, born)
  table.insert(self.motes, m)
  self.clear = math.max(self.clear, m.stop)
  return m
end

-- moteAt returns a mote's middle at t (unmirrored), its half size and its strength (of its own).
function runProto:moteAt(m, t)
  local FT = caravan.FADE_TIME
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
-- b and c trade places (Hunt's fix: turned over by c, d, a, b, a concave quad drew one triangle inside out). A corner's
-- g (its strength, for shade) goes with it.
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

-- ===== The open =====

-- extents returns how far the convoy reaches from the wagon's middle and its ground, for a wagon W wide and its team
-- Sa across: behind (its rear), ahead (its front alpaca's nose), above and below, its wheels' turning corners (each
-- hub's box, WHEEL_CORNER of the radius from it), its body's bounce and rock and its alpacas' walk included.
local function extents(P, W, Sa)
  local H = W * caravan.WAGON_ASPECT
  local r = P.radius * H
  local box = r * WHEEL_CORNER
  local A = caravan.BOUNCE * H + caravan.ROCK * W / 2
  local rear, ahead = W / 2, W / 2
  local up, down = P.ground * H + A, (1 - P.ground) * H + A
  for _, hub in ipairs(P.hubs) do
    rear = math.max(rear, (0.5 - hub[1]) * W + box)
    ahead = math.max(ahead, (hub[1] - 0.5) * W + box)
    up = math.max(up, (P.ground - hub[2]) * H + box)
    down = math.max(down, (hub[2] - P.ground) * H + box)
  end
  if P.n > 0 then
    local pitch = Sa * (1 - 2 * P.hx) + P.gap0 * W / P.W0
    ahead = math.max(ahead, (P.hitch[1] - 0.5) * W + (P.n - 1) * pitch + (1 - P.hx) * Sa)
    up = math.max(up, (caravan.TEAM_HOOVES + caravan.TEAM_BOB) * Sa)
    down = math.max(down, (1 - caravan.TEAM_HOOVES) * Sa)
  end
  return rear, ahead, up, down
end

-- planWagon sizes the convoy (the wagon and its team) to the room (held to CONVOY of its width and CONVOY_TALL of its
-- height, all of it: its wheels' corners as they turn, its bounce, its alpacas), lays its ground (on the body's bottom,
-- raised where the room below would not hold the convoy), where it stops (the body's middle, nearer the outer side where
-- the room on the inner side would not leave it LEAVE_ROOM of its width to roll on), and its way in and out.
function runProto:planWagon()
  local Wg, Tm = self.timing.Wagon, self.timing.Team
  local s = self.s
  local W0 = Wg.Size * s
  local P = { n = Tm and math.min(Tm.Count or 1, caravan.MAX_TEAM) or 0,
    hx = Tm and (Tm.Harness or { 0.12, 0.56 })[1] or 0, hy = Tm and (Tm.Harness or { 0.12, 0.56 })[2] or 0,
    hitch = Wg.Hitch or { 0.98, 0.66 }, ground = Wg.Ground or caravan.GROUND,
    hubs = Wg.Hubs or { { 0.28, 0.80 }, { 0.72, 0.80 } }, radius = Wg.WheelRadius or 0.18,
    arrive = Wg.Time[1], stop = Wg.Time[2], leave = Wg.Time[3], gone = Wg.Time[4], W0 = math.max(W0, EPS),
    gap0 = Tm and (Tm.Gap or 0) * s or 0 }
  local Sa0 = Tm and Tm.Size * s or 0
  local rear, ahead, up, down = extents(P, W0, Sa0)
  local k = 1
  if rear + ahead > EPS then k = math.min(k, caravan.CONVOY * (self.xr - self.xl) / (rear + ahead)) end
  if up + down > EPS then k = math.min(k, caravan.CONVOY_TALL * (self.yt - self.yb) / (up + down)) end
  k = math.max(0, k)
  P.k, P.W, P.Sa, P.gap = k, W0 * k, Sa0 * k, P.gap0 * k
  P.H = P.W * caravan.WAGON_ASPECT
  P.r = P.radius * P.H
  P.pitch = P.Sa * (1 - 2 * P.hx) + P.gap
  P.A = caravan.BOUNCE * P.H
  P.rear, P.ahead, P.up, P.down = rear * k, ahead * k, up * k, down * k
  P.groundY = math.max(self.bottom, self.yb + P.down)
  P.groundY = math.min(P.groundY, math.max(self.yb + P.down, self.yt - P.up))
  self.wagon = P
  -- Where it stops: the body's middle, unless the room on the inner side would not let it roll on visibly.
  local vmost = caravan.WAGON_SHARE * self.most / WHEEL_SPEED
  local Tin, Tout = P.stop - P.arrive, P.gone - P.leave
  local roll = math.min(caravan.LEAVE_ROOM * P.W, vmost * Tout / 2)
  P.Xs = math.min(math.max(self.cx, self.xl + P.ahead + roll), math.max(self.xl + P.ahead, self.xr - P.rear))
  -- The way in: from its rear at the room's outer edge, eased out (fastest 2 D / T at its start), its wheels' corners
  -- WHEEL_SPEED of its speed within WAGON_SHARE of TRAVEL_SPEED.
  P.Din = math.max(0, math.min(self.xr - P.rear - P.Xs, vmost * Tin / 2))
  -- The way out: on toward the inner side, eased in, until its front alpaca's nose is at the room's inner edge.
  P.Dout = math.max(0, math.min(P.Xs - P.ahead - self.xl, vmost * Tout / 2))
  P.fadeOut = { P.gone - math.max(caravan.FADE_TIME, caravan.LEAVE_FADE * Tout), P.gone }
end

-- convoyAhead returns how far the convoy's front reaches ahead of the wagon's middle.
function runProto:convoyAhead()
  return self.wagon.ahead
end

-- convoyFront returns where the convoy's front is across at t (unmirrored).
function runProto:convoyFront(t)
  return self:wagonAt(t) - self:convoyAhead()
end

-- wagonAt returns the wagon's middle across at t (unmirrored), its body's bounce (up) and rock (radians), its strength
-- (of its own) and how far it has rolled.
function runProto:wagonAt(t)
  local P = self.wagon
  local x0 = P.Xs + P.Din
  local x
  if t <= P.stop then
    local u = ramp(P.arrive, P.stop, t)
    x = x0 - P.Din * (1 - (1 - u) * (1 - u))
  else
    local u = ramp(P.leave, P.gone, t)
    x = P.Xs - P.Dout * u * u
  end
  local dy, ang = 0, 0
  if t > P.stop and t < P.leave then
    local tau = t - P.stop
    local env = math.exp(-caravan.BOUNCE_DAMP * tau) * (1 - smoothstep(P.stop, P.leave, t))
    local w = 2 * math.pi * caravan.BOUNCE_RATE * tau
    dy = -P.A * math.sin(w) * env
    ang = caravan.ROCK * math.sin(w + 0.6) * env - caravan.ROCK * math.sin(0.6) * env * math.exp(-8 * tau)
  end
  local a = math.min(ramp(P.arrive, P.arrive + caravan.FADE_TIME, t), 1 - ramp(P.fadeOut[1], P.fadeOut[2], t))
  if t < P.arrive then a = 0 end
  return x, dy, ang, a, x0 - x
end

-- wheelAngle returns how far the wheels have turned at t (radians, anticlockwise as drawn unmirrored): the distance
-- rolled over their radius.
function runProto:wheelAngle(t)
  local P = self.wagon
  local _, _, _, _, dist = self:wagonAt(t)
  return P.r > EPS and dist / P.r or 0
end

-- wagonPoint returns a point of the wagon's canvas (across, down) at t (unmirrored), on its body (bouncing and rocking
-- about its axles' height): it faces left, its way, so its canvas runs right to left.
function runProto:wagonPoint(t, cu, cv)
  local P = self.wagon
  local x, dy, ang = self:wagonAt(t)
  local px, py = x + (0.5 - cu) * P.W, P.groundY + (P.ground - cv) * P.H
  local hubV = P.hubs[1][2]
  local ox, oy = x, P.groundY + (P.ground - hubV) * P.H
  local c, s = math.cos(ang), math.sin(ang)
  local lx, ly = px - ox, py - oy
  return ox + lx * c - ly * s, oy + lx * s + ly * c + dy
end

function runProto:roofAt(t)
  local roof = self.timing.Wagon.Roof or { 0.5, 0.14 }
  return self:wagonPoint(t, roof[1], roof[2])
end

function runProto:hitchAt(t)
  local P = self.wagon
  return self:wagonPoint(t, P.hitch[1], P.hitch[2])
end

function runProto:lampAt(t)
  local P, La = self.wagon, self.timing.Lamp
  local spot = self.timing.Wagon.Lamp or { 0.86, 0.40 }
  local x, y = self:wagonPoint(t, spot[1], spot[2])
  local half = math.min(La.Size * self.s * P.k / 2, P.W / 2)
  local pulse = La.Pulse or 0
  local wob = math.sin(2 * math.pi * pulse * t)
  local _, _, _, a = self:wagonAt(t)
  local lit = ramp(P.stop - caravan.FADE_TIME, P.stop, t)
  return x, y, half * (0.94 + 0.06 * wob), math.min(a, lit) * (0.82 + 0.18 * wob)
end

-- wagonQuad returns the wagon's corners at t (unmirrored), carrying its art.
function runProto:wagonQuad(t)
  local q = {}
  for n, p in ipairs({ { 0, 0 }, { 0, 1 }, { 1, 0 }, { 1, 1 } }) do
    local x, y = self:wagonPoint(t, p[1], p[2])
    q[n] = { x = x, y = y, u = p[1], v = p[2] }
  end
  return q
end

-- teamAt returns an alpaca's harness at t (unmirrored), its frame and its strength (of its own): the first's harness at
-- the hitch across, standing on the ground, each ahead of the last, bobbing as it walks; its frames on a clock that
-- runs only while the wagon moves.
function runProto:teamAt(i, t)
  local P, Tm = self.wagon, self.timing.Team
  local hx = self:hitchAt(t)
  local x = hx - (i - 1) * P.pitch
  -- (a way of nothing is no walking)
  local moving = (P.Din > EPS and clamp(t, P.arrive, P.stop) - P.arrive or 0)
    + (P.Dout > EPS and clamp(t, P.leave, P.gone) - P.leave or 0)
  local frames = Tm.Frames or 4
  local frame = math.floor(moving * Tm.FrameRate + (i - 1) * 0.5) % frames + 1
  local bob = caravan.TEAM_BOB * P.Sa * math.sin(math.pi * moving * Tm.FrameRate * 2 / frames) ^ 2
  local y = P.groundY + (caravan.TEAM_HOOVES - P.hy) * P.Sa + bob
  local _, _, _, a = self:wagonAt(t)
  return x, y, frame, a
end

function runProto:teamQuad(i, t)
  local P, Tm = self.wagon, self.timing.Team
  local x, y, frame = self:teamAt(i, t)
  local frames = Tm.Frames or 4
  local q = {}
  for n, p in ipairs({ { 0, 0 }, { 0, 1 }, { 1, 0 }, { 1, 1 } }) do
    q[n] = { x = x + (P.hx - p[1]) * P.Sa, y = y + (P.hy - p[2]) * P.Sa, u = (frame - 1 + p[1]) / frames, v = p[2] }
  end
  return q
end

-- planPoles lays the poles out: each Width wide in a side of the body, from its bottom up to its top (lower where the
-- room over it would not hold the cap), from partway up where the whole way would pass POLE_SHARE of TRAVEL_SPEED.
function runProto:planPoles()
  local Po = self.timing.Poles
  local Wd = math.min(Po.Width * self.s, self.w / 4)
  local cap = Wd
  local top = math.max(self.bottom, math.min(self.bodyTop, self.yt - cap))
  local L = top - self.bottom
  local dur = span(Po.Time)
  local reach = caravan.POLE_SHARE * self.most * dur / SETTLE_STEEP
  local L0 = math.max(0, L - reach)
  local over = L - L0 > EPS and math.min(caravan.POLE_OVERSHOOT, math.max(0, self.yt - cap - top) / (L - L0)) or 0
  self.poleP = { Wd = Wd, cap = cap, L = L, L0 = L0, over = over }
  self.poleTop = top
end

-- poleAt returns the poles' tops at t and their strength (of their own).
function runProto:poleAt(t)
  local Po, P = self.timing.Poles, self.poleP
  local dur = span(Po.Time)
  local u = dur > 0 and (t - Po.Time[1]) / dur or 1
  local len = P.L0 + (P.L - P.L0) * settle(u, P.over)
  local a = t >= Po.Time[1] and math.min(ramp(Po.Time[1], Po.Time[1] + caravan.FADE_TIME, t), self:awayAt(t)) or 0
  return self.bottom + len, a
end

-- planCords: from when the poles are up and the wagon is still, a cord snaps out from each cap to the roof, over the
-- longer of PANEL_FADE and what TRAVEL_SPEED needs (from partway along where even that is too slow), gone by the leave.
function runProto:planCords()
  local Po, P = self.timing.Poles, self.wagon
  local s0 = math.max(Po.Time[2], P.stop)
  local rx, ry = self:roofAt(s0)
  local far = 0
  for _, x in ipairs({ self.bodyLeft + self.poleP.Wd / 2, self.right - self.poleP.Wd / 2 }) do
    far = math.max(far, hyp(rx - x, ry - self.poleTop))
  end
  local dur = math.max(caravan.PANEL_FADE, math.min(P.leave - s0, far > 0 and 1.5 * far / (0.8 * self.most) or 0))
  local f0 = far > EPS and math.max(0, 1 - 0.8 * self.most * dur / (1.5 * far)) or 0
  self.cordSnap = { s0, s0 + dur }
  self.cordFrom = f0
end

-- cordAt returns cord i's two ends at t (unmirrored: from the cap toward the roof) and its strength (of its own).
function runProto:cordAt(i, t)
  local P = self.wagon
  local x = i == 1 and self.bodyLeft + self.poleP.Wd / 2 or self.right - self.poleP.Wd / 2
  local from = { x = x, y = self.poleTop }
  local rx, ry = self:roofAt(t)
  local f = lerp(self.cordFrom, 1, smoothstep(self.cordSnap[1], self.cordSnap[2], t))
  local to = { x = lerp(x, rx, f), y = lerp(self.poleTop, ry, f) }
  local FT = caravan.FADE_TIME
  local a = t >= self.cordSnap[1] and math.min(ramp(self.cordSnap[1], self.cordSnap[1] + FT, t),
    1 - ramp(P.leave - FT, P.leave, t)) or 0
  return from, to, a, f
end

-- planCanopy lays the canopy's cells out and its rise: the roll from the roof (higher where the climb would pass
-- RISE_SHARE of TRAVEL_SPEED) to the body's top over Time less Stagger, widening; the art below the roof unrolling down
-- with it; the billow's strength; each cell's first showing.
function runProto:planCanopy(textured)
  local Ca, P = self.timing.Canopy, self.wagon
  local verts, cells, _, _, _, ch = self:lattice(Ca.Cell * self.s, caravan.MAX_CANOPY, Ca.Tile and Ca.Tile * self.s)
  local roof = self.timing.Wagon.Roof or { 0.5, 0.14 }
  local roofY = clamp(P.groundY + (P.ground - roof[2]) * P.H, self.bottom, self.bodyTop)
  local t0, t2 = Ca.Time[1], Ca.Time[2]
  local done = math.max(t0 + caravan.PANEL_FADE, t2 - (Ca.Stagger or 0))
  done = math.min(done, t2)
  local riseT = math.max(done - t0, EPS)
  local hwEnd = self.w / 2
  local hw0 = math.min(hwEnd, caravan.ROLL_FROM * P.W / 2)
  local th0 = math.min(caravan.ROLL_THICK * ch, self.h)
  local dy, dw = self.bodyTop - roofY, hwEnd - hw0
  -- It starts over the roof (the wagon may stop off the body's middle) and ends over the body's middle.
  local roofX = P.Xs + (0.5 - roof[1]) * P.W
  local dx = math.abs(self.cx - roofX)
  -- The roll's corners: its rise, its widening and moving across and its thinning together, eased by smoothstep (1.5
  -- at its steepest).
  local fastest = 1.5 * (hyp(dy, dw + dx) + 0.5 * (1 - caravan.ROLL_THIN) * th0) / riseT
  local f = 1
  if fastest > caravan.RISE_SHARE * self.most then
    f = caravan.RISE_SHARE * self.most / fastest
  end
  local R = { roofY = roofY, y0 = self.bodyTop - dy * f, hw0 = hwEnd - dw * f, hwEnd = hwEnd, t0 = t0, done = done,
    t2 = t2, th0 = th0, ch = ch, x0 = self.cx + (roofX - self.cx) * f }
  -- Below the roof the art unrolls down to the body's bottom with the same ease, from partway where that is too far.
  -- Its corners go down and out together (the roll's widening), within RISE_SHARE of TRAVEL_SPEED.
  local reachAll = caravan.RISE_SHARE * self.most * riseT / 1.5
  local downMost = math.sqrt(math.max(0, reachAll * reachAll - ((dw + dx) * f) ^ 2))
  R.d0 = math.max(self.bottom, math.min(R.y0, self.bottom + downMost))
  R.dDown = R.d0 - self.bottom
  -- The billow trails the roll: its corners within BILLOW_SHARE of TRAVEL_SPEED as the wave passes them.
  local vroll = 1.5 * dy * f / riseT
  local lambda = caravan.BILLOW_WAVE * ch
  local amp = (Ca.Billow or 0) * ch
  if vroll > EPS and lambda > EPS then
    amp = math.min(amp, caravan.BILLOW_SHARE * self.most * lambda / (2 * math.pi * vroll * 1.3))
  end
  -- Never folding a row over the next: the field's slope down the cloth held under BILLOW_FOLD.
  if lambda > EPS and ch > EPS then
    amp = math.min(amp, caravan.BILLOW_FOLD / (2 * math.pi / lambda + 1 / (caravan.BILLOW_DAMP * ch)))
  end
  R.amp, R.lambda = amp, lambda
  R.taut = { math.max(t0, t2 - math.max(Ca.Stagger or 0, caravan.PANEL_FADE)), t2 }
  R.rollOut = { done, done + math.max(caravan.FADE_TIME, t2 - done) }
  self.rise = R
  -- Each cell's first showing: when the fronts reach it and the roll is wide enough for it. The roll's top, its half
  -- width and its middle across and the lower front all go linearly in e, the rise's smoothstep, so each condition is
  -- solved for e (past where a + b e first exceeds nothing) and the smoothstep inverted once (closed form).
  local function past(a, b)
    if a > EPS then return 0 end
    if b <= 1e-12 then return 1 end
    return clamp((EPS - a) / b, 0, 1)
  end
  local dTop, dHw, dX = self.bodyTop - R.y0, R.hwEnd - R.hw0, self.cx - R.x0
  for _, c in ipairs(cells) do
    c.left, c.right = c.v[1].x, c.v[4].x
    c.top, c.bottom = c.v[1].y, c.v[4].y
    -- Shown once the roll is above its bottom, the lower front below its top, and the roll wide enough to reach it
    -- from either side.
    local e = math.max(past(R.y0 - c.bottom, dTop), past(c.top - R.d0, R.dDown),
      past(R.hw0 - (R.x0 - c.right), dHw - dX), past(R.hw0 - (c.left - R.x0), dHw + dX))
    -- smooth(u) = e: u = 1/2 - sin(asin(1 - 2 e) / 3).
    local u = e <= 0 and 0 or e >= 1 and 1 or 0.5 - math.sin(math.asin(1 - 2 * e) / 3)
    c.reveal = t0 + u * riseT
  end
  if textured then
    self.cells = cells
  end
  self.canopyVerts = verts
  return cells
end

-- rollAt returns the reveal's top (the roll's middle) at t (unmirrored), the roll's half width and thickness and its
-- strength (of its own).
function runProto:rollAt(t)
  local R = self.rise
  local e = smoothstep(R.t0, R.done, t)
  local y = lerp(R.y0, self.bodyTop, e)
  local hw = lerp(R.hw0, R.hwEnd, e)
  local th = R.th0 * lerp(1, caravan.ROLL_THIN, e)
  local FT = caravan.FADE_TIME
  local a = t >= R.t0 and math.min(ramp(R.t0, R.t0 + FT, t), 1 - ramp(R.rollOut[1], R.rollOut[2], t)) or 0
  return y, hw, th, a, lerp(R.x0, self.cx, e)
end

-- downAt returns the reveal's bottom at t: unrolling from the roll's start down to the body's bottom, with it.
function runProto:downAt(t)
  local R = self.rise
  return R.d0 - R.dDown * smoothstep(R.t0, R.done, t)
end

-- billowAt returns how far the cloth at x, y is moved at t: a wave trailing the roll (damped below it, faded in above
-- the roof), all of it pulled taut over the canopy's last part.
function runProto:billowAt(x, y, t)
  local R = self.rise
  if R.amp <= EPS or t <= R.t0 then
    return 0, 0
  end
  local up = self:rollAt(t)
  local d = up - y
  if d <= 0 then
    return 0, 0
  end
  local env = 1 - smoothstep(R.taut[1], R.taut[2], t)
  local above = smoothstep(R.roofY - 0.5 * R.ch, R.roofY, y)
  local wave = math.sin(2 * math.pi * d / R.lambda) * math.exp(-d / (caravan.BILLOW_DAMP * R.ch))
  local across = self.w > 0 and (x - self.cx) / (self.w / 2) or 0
  local A = R.amp * env * above * wave
  return 0.25 * A * across, A * (0.7 + 0.3 * math.sin(2 * math.pi * across * 0.65 + 1))
end

-- canopyAt returns a cell's corners at t (unmirrored; what of it has unrolled, nil before any), its strength (of its
-- own) and how warm it is (1 the roll's tint).
function runProto:canopyAt(c, t)
  local R = self.rise
  local Ca = self.timing.Canopy
  local tile = Ca.Tile and Ca.Tile * self.s
  local up, hw, _, _, rx = self:rollAt(t)
  local lo = self:downAt(t)
  local y1, y0 = math.min(c.top, up), math.max(c.bottom, lo)
  local x0, x1 = math.max(c.left, rx - hw), math.min(c.right, rx + hw)
  local env = 1 - smoothstep(R.taut[1], R.taut[2], t)
  local warm = env * math.exp(-math.max(0, up - (c.top + c.bottom) / 2) / (caravan.TINT_REACH * math.max(R.ch, EPS)))
  local a = t >= c.reveal and math.min(ramp(c.reveal, c.reveal + caravan.FADE_TIME, t), self:awayAt(t)) or 0
  if y1 < y0 or x1 < x0 then
    return nil, a, warm
  end
  local q = {}
  for n, p in ipairs({ { x0, y1 }, { x0, y0 }, { x1, y1 }, { x1, y0 } }) do
    local u, v = self:art(p[1], p[2], tile)
    local dx, dy = self:billowAt(p[1], p[2], t)
    -- Held inside the room as it billows (a backstop: continuous, the same for every cell sharing the point).
    local x, y = self:hold(p[1] + dx, p[2] + dy, 0, 0)
    q[n] = { x = x, y = y, u = u, v = v }
  end
  return q, a, warm
end

function runProto:awayAt(t)
  return 1 - ramp(self.away[1], self.away[2], t)
end

function runProto:beginOpen()
  local O = self.timing
  local Wg, Tm, Po, Ca, Du, La = O.Wagon, O.Team, O.Poles, O.Canopy, O.Dust, O.Lamp
  local FT = caravan.FADE_TIME
  self.reveal = { O.Reveal[1], O.Reveal[2] }
  self.away = O.Away and { O.Away[1], O.Away[2] } or { math.huge, math.huge }
  if Po ~= nil or Ca ~= nil then
    self.clear = math.max(self.clear, self.away[2])
  end
  if Wg == nil then
    return
  end
  self:planWagon()
  local P = self.wagon
  self.clear = math.max(self.clear, P.gone)
  -- The canopy, behind everything.
  if Ca ~= nil then
    self:planCanopy(true)
    for _, c in ipairs(self.cells) do
      c.texture = self:take(LAYERS.cell)
      c.color = self:paint(c.texture, Ca, "BLEND", nil, nil, "REPEAT", "REPEAT")
      c.tint = { style:RGBA(Ca.Tint or Ca.Color or "White") }
    end
    self.roll = { texture = self:take(LAYERS.roll) }
    self.roll.color = self:paint(self.roll.texture, Ca, "BLEND", nil, Ca.Roll, "REPEAT", "CLAMP")
    self.clear = math.max(self.clear, self.rise.rollOut[2])
  end
  if Po ~= nil then
    self:planPoles()
    for i = 1, 2 do
      local p = { texture = self:take(LAYERS.pole), cap = self:take(LAYERS.cap) }
      p.color = self:paint(p.texture, Po, "BLEND", nil, nil, "CLAMP", "REPEAT")
      p.capColor = self:paint(p.cap, Po, "BLEND", nil, Po.Cap)
      self.poles[i] = p
    end
    if Po.Cord ~= nil then
      self:planCords()
      for i = 1, 2 do
        local c = { texture = self:take(LAYERS.cord) }
        c.color = self:paint(c.texture, Po, "BLEND", nil, Po.Cord, "REPEAT", "CLAMP")
        self.cords[i] = c
      end
    end
  end
  if Tm ~= nil then
    for i = 1, P.n do
      local a = { texture = self:take(LAYERS.team) }
      a.color = self:paint(a.texture, Tm, "BLEND")
      self.team[i] = a
    end
  end
  P.texture = self:take(LAYERS.wagon)
  P.color = self:paint(P.texture, Wg, "BLEND")
  P.wheels = {}
  for i, hub in ipairs(P.hubs) do
    local wheel = { texture = self:take(LAYERS.wheel), hub = hub }
    wheel.color = self:paint(wheel.texture, Wg, "BLEND", nil, Wg.Wheel)
    P.wheels[i] = wheel
  end
  if La ~= nil then
    self.lamp = { texture = self:take(LAYERS.lamp, "OVERLAY") }
    self.lamp.color = self:paint(self.lamp.texture, La, "ADD")
  end
  -- The dust, kicked up from the wheels as it rolls in and stops.
  if Du ~= nil then
    local kick = caravan.DUST_KICK * self.s
    for i = 1, Du.Count do
      local born = P.arrive + FT * 0.5 + (P.stop + 0.04 - P.arrive - FT * 0.5) * (i - 0.5) / Du.Count
      local hub = P.hubs[(i - 1) % #P.hubs + 1]
      local x = self:wagonAt(born) + (0.5 - hub[1]) * P.W
      local grain = Du.Grain ~= nil and i % 3 == 0
      self:makeMote(Du, i, born, x, P.groundY, kick * (0.4 + 0.6 * caravan.Random()),
        kick * (0.25 + 0.5 * caravan.Random()), "BLEND", LAYERS.dust, grain and Du.Grain or Du.Texture, "OVERLAY",
        grain and 0.25 or 1)
    end
  end
end

-- sizes returns, for the frame tests, every part that grows: its size now and its full size.
function runProto:sizes(t)
  local out = {}
  if self.phase == "Open" then
    if self.poleP then
      out.poles = { self:poleAt(t) - self.bottom, math.max(self.poleP.L, EPS) }
    end
    if self.cordSnap then
      local _, _, _, f = self:cordAt(1, t)
      out.cords = { f, 1 }
    end
    if self.rise then
      local _, hw, th = self:rollAt(t)
      out.roll = { hw, math.max(self.rise.hwEnd, EPS) }
      out.rollThick = { th, math.max(self.rise.th0, EPS) }
    end
    if self.lamp then
      local _, _, half = self:lampAt(t)
      out.lamp = { half, math.max(self.timing.Lamp.Size * self.s / 2, EPS) }
    end
  elseif self.sheet then
    for i, c in ipairs(self.sheet.cells) do
      local _, _, k, sc = self:sheetAt(c, t)
      out["cell" .. i] = { k, 1 }
      out["recede" .. i] = { sc, 1 }
    end
  end
  return out
end

function runProto:drawOpen(t)
  local P = self.wagon
  if P == nil then
    return
  end
  -- The canopy.
  for _, c in ipairs(self.cells) do
    local q, a, warm = self:canopyAt(c, t)
    if q == nil or a <= 0 then
      c.texture:Hide()
    else
      self:quad(c.texture, q[1], q[2], q[3], q[4])
      local cc, tc = c.color, c.tint
      c.texture:SetVertexColor(lerp(cc[1], tc[1], warm), lerp(cc[2], tc[2], warm), lerp(cc[3], tc[3], warm), cc[4] * a)
    end
  end
  if self.roll then
    local y, hw, th, a, rx = self:rollAt(t)
    if a <= 0 or hw <= EPS or th <= EPS then
      self.roll.texture:Hide()
    else
      local mx, my = self:hold(rx, y, hw, th / 2)
      local rep = caravan.ROLL_ASPECT * th
      local function at(x, yy, v)
        return { x = x, y = yy, u = (x - self.cx) / rep + 0.5, v = v }
      end
      self:quad(self.roll.texture, at(mx - hw, my + th / 2, 0), at(mx - hw, my - th / 2, 1),
        at(mx + hw, my + th / 2, 0), at(mx + hw, my - th / 2, 1))
      tint(self.roll.texture, self.roll.color, a)
    end
  end
  -- The poles and their caps, the cords.
  if self.poleP then
    local top, a = self:poleAt(t)
    local Pp = self.poleP
    local len = top - self.bottom
    for i, p in ipairs(self.poles) do
      local x = i == 1 and self.bodyLeft + Pp.Wd / 2 or self.right - Pp.Wd / 2
      if a <= 0 or len <= EPS or Pp.Wd <= EPS then
        p.texture:Hide()
        p.cap:Hide()
      else
        local rep = 16 * Pp.Wd
        self:quad(p.texture, { x = x - Pp.Wd / 2, y = top, u = 0, v = 0 }, { x = x - Pp.Wd / 2, y = self.bottom, u = 0,
          v = len / rep }, { x = x + Pp.Wd / 2, y = top, u = 1, v = 0 }, { x = x + Pp.Wd / 2, y = self.bottom, u = 1,
          v = len / rep })
        tint(p.texture, p.color, a)
        local cx, cy = self:hold(x, top, Pp.cap, Pp.cap)
        self:turned(p.cap, cx, cy, Pp.cap, Pp.cap, 0)
        tint(p.cap, p.capColor, a)
      end
    end
    for i, c in ipairs(self.cords) do
      local from, to, ca = self:cordAt(i, t)
      local dx, dy = to.x - from.x, to.y - from.y
      local len2 = hyp(dx, dy)
      local thick = caravan.CORD_THICK * Pp.Wd
      if ca <= 0 or len2 <= EPS or thick <= EPS then
        c.texture:Hide()
      else
        local nx, ny = -dy / len2 * thick / 2, dx / len2 * thick / 2
        local rep = 8 * thick
        local q = self:fit({ { x = from.x + nx, y = from.y + ny, u = 0, v = 0 },
          { x = from.x - nx, y = from.y - ny, u = 0, v = 1 }, { x = to.x + nx, y = to.y + ny, u = len2 / rep, v = 0 },
          { x = to.x - nx, y = to.y - ny, u = len2 / rep, v = 1 } })
        self:quad(c.texture, q[1], q[2], q[3], q[4])
        tint(c.texture, c.color, ca)
      end
    end
  end
  -- The team, the wagon and its wheels.
  local _, _, _, wa = self:wagonAt(t)
  for i, al in ipairs(self.team) do
    if wa <= 0 or P.Sa <= EPS then
      al.texture:Hide()
    else
      local q = self:fit(self:teamQuad(i, t))
      self:quad(al.texture, q[1], q[2], q[3], q[4])
      tint(al.texture, al.color, wa)
    end
  end
  if wa <= 0 or P.W <= EPS then
    P.texture:Hide()
    for _, wheel in ipairs(P.wheels) do wheel.texture:Hide() end
  else
    local q = self:fit(self:wagonQuad(t))
    self:quad(P.texture, q[1], q[2], q[3], q[4])
    tint(P.texture, P.color, wa)
    local x = self:wagonAt(t)
    local ang = self:wheelAngle(t)
    local half = P.r * 0.5 / caravan.WHEEL_RIM
    for _, wheel in ipairs(P.wheels) do
      local hx, hy = x + (0.5 - wheel.hub[1]) * P.W, P.groundY + (P.ground - wheel.hub[2]) * P.H
      if half <= EPS then
        wheel.texture:Hide()
      else
        hx, hy = self:hold(hx, hy, half * math.sqrt(2), half * math.sqrt(2))
        self:turned(wheel.texture, hx, hy, half, half, ang)
        tint(wheel.texture, wheel.color, wa)
      end
    end
  end
  if self.lamp then
    local x, y, half, a = self:lampAt(t)
    if a <= 0 or half <= EPS then
      self.lamp.texture:Hide()
    else
      x, y = self:hold(x, y, half, half)
      self:turned(self.lamp.texture, x, y, half, half, 0)
      tint(self.lamp.texture, self.lamp.color, a)
    end
  end
  self:drawMotes(t, 1)
end

-- ===== The close =====

-- frontAt returns the haze's front across at t (unmirrored): from its start to the room's inner edge by Time's peak.
function runProto:frontAt(t)
  local Hz, Z = self.timing.Haze, self.haze
  return lerp(Z.x0, self.xl, smoothstep(Hz.Time[1], Hz.Time[2], t))
end

-- hazeAt returns the haze's strength (of its own) at t: thickening to its peak, thinning away by its end.
function runProto:hazeAt(t)
  local Hz = self.timing.Haze
  return smoothstep(Hz.Time[1], Hz.Time[2], t) * (1 - smoothstep(Hz.Time[2], Hz.Time[3], t))
end

-- passedAt returns when the front passes x (unmirrored).
function runProto:passedAt(x)
  local Hz, Z = self.timing.Haze, self.haze
  local u = invert(function(k) return Z.x0 - self:frontAt(Hz.Time[1] + k * (Hz.Time[2] - Hz.Time[1])) end, Z.x0 - x)
  return Hz.Time[1] + u * (Hz.Time[2] - Hz.Time[1])
end

-- flutterAt returns how far the sheet at a vertex (x, y) is moved at t: nothing until Vanish has ended and the front has
-- passed it, then a ripple running down the sheet, in over FLUTTER_IN.
function runProto:flutterAt(x, y, t, from)
  local S = self.sheet
  if S.amp <= EPS then
    return 0, 0
  end
  local f = math.max(from or self:passedAt(x), self.timing.Vanish[2])
  if t <= f then
    return 0, 0
  end
  local tau = t - f
  local env = smooth(tau / caravan.FLUTTER_IN)
  local depth = self.h > 0 and (self.bodyTop - y) / self.h or 0
  local w = 2 * math.pi * (caravan.FLUTTER_RATE * tau - 1.5 * depth)
  return 0.4 * S.amp * env * math.cos(w + 0.7), S.amp * env * math.sin(w)
end

-- sheetAt returns a sheet cell's corners at t (unmirrored), its strength (of its own) and its foreshortening (the turn's
-- cosine, 1 face on).
function runProto:sheetAt(c, t)
  local Sht = self.timing.Sheet
  local a = math.min(ramp(Sht.In[1], Sht.In[2], t), 1 - ramp(c.fadeOut[1], c.fadeOut[2], t))
  local q = {}
  local when = math.min(t, c.tear)
  for n, p in ipairs(c.v) do
    -- Each vertex held inside the room as it flutters (a backstop: continuous, the same for every cell sharing it).
    local dx, dy = self:flutterAt(p.x, p.y, when, p.passed)
    local x, y = self:hold(p.x + dx, p.y + dy, 0, 0)
    q[n] = { x = x, y = y, u = p.u, v = p.v }
  end
  if t <= c.tear then
    return q, a, 1, 1
  end
  local tau = math.min(t - c.tear, c.fly)
  local u = tau / c.fly
  local mx, my = 0, 0
  for _, p in ipairs(q) do mx, my = mx + p.x / 4, my + p.y / 4 end
  -- Receding into the distance: its size eased out from 1 to RECEDE (perspective, as Soar's recede).
  local sc = 1 - (1 - caravan.RECEDE) * (1 - (1 - u) * (1 - u))
  local eased = tau * tau / (tau + caravan.TUMBLE_IN)
  local phi = 2 * math.pi * c.tumble * eased
  local psi = c.spin * eased
  local k = math.cos(phi)
  local ax, ay = math.cos(c.axis), math.sin(c.axis)
  local cs, sn = math.cos(psi), math.sin(psi)
  -- Snatched away down-wind and up, slowing as it recedes (far things move slowly).
  local px = c.ex * (1 - (1 - u) * (1 - u))
  local py = c.ey * (1 - (1 - u) * (1 - u))
  local l, r, b, tp = 0, 0, 0, 0
  for _, p in ipairs(q) do
    local lx, ly = (p.x - mx) * sc, (p.y - my) * sc
    local along = lx * ax + ly * ay
    local perp = (-lx * ay + ly * ax) * k
    lx, ly = along * ax - perp * ay, along * ay + perp * ax
    p.lx, p.ly = lx * cs - ly * sn, lx * sn + ly * cs
    l, r, b, tp = math.min(l, p.lx), math.max(r, p.lx), math.min(b, p.ly), math.max(tp, p.ly)
  end
  -- Its middle held so the whole of it, as it turns now, stays inside the room (continuous: at the tear it lies inside
  -- already), so nothing of it is ever pressed against the room's edge.
  local cx = clamp(mx + px, self.xl - l, math.max(self.xl - l, self.xr - r))
  local cy = clamp(my + py, self.yb - b, math.max(self.yb - b, self.yt - tp))
  for _, p in ipairs(q) do
    p.x, p.y, p.lx, p.ly = cx + p.lx, cy + p.ly, nil, nil
  end
  return q, a, k, sc
end

-- streakAt returns a streak's head at t (unmirrored) and its strength (of its own).
function runProto:streakAt(g, t)
  local FT = caravan.FADE_TIME
  local u = ramp(g.born, g.stop, t)
  local a = 0
  if t >= g.born and t < g.stop then
    a = math.min(ramp(g.born, g.born + FT, t), 1 - ramp(g.stop - FT, g.stop, t))
  end
  return lerp(g.x0, g.x1, u), lerp(g.y0, g.y1, u), a
end

-- tailAt returns the tail's root at t (unmirrored), its turn, its frame and its strength (of its own).
function runProto:tailAt(t)
  local Tl, Q = self.timing.Tail, self.tail
  local u = ramp(Tl.Time[1], Tl.Time[2], t)
  local e = smooth(u)
  local x = lerp(Q.x0, Q.x1, e)
  local y = lerp(Q.y0, Q.y1, u * u * (3 - 2 * u)) + Q.arc * math.sin(math.pi * u)
  local ang = lerp(caravan.TAIL_FROM, caravan.TAIL_TO, e) + 0.25 * math.sin(3 * math.pi * u) * (1 - u)
  local frames = Tl.Frames or 4
  local frame = t < Tl.Time[1] and 1 or math.min(frames, math.floor((t - Tl.Time[1]) * Tl.FrameRate) + 1)
  local a = t >= Tl.Time[1] and math.min(ramp(Tl.Time[1], Tl.Time[1] + caravan.FADE_TIME, t),
    1 - ramp(Q.fadeOut[1], Q.fadeOut[2], t)) or 0
  return x, y, ang * Q.turn, frame, a
end

function runProto:tailQuad(t)
  local Tl, Q = self.timing.Tail, self.tail
  local x, y, ang, frame = self:tailAt(t)
  local root = Tl.Root or { 0.12, 0.88 }
  local frames = Tl.Frames or 4
  local c, s = math.cos(ang), math.sin(ang)
  local q = {}
  for n, p in ipairs({ { 0, 0 }, { 0, 1 }, { 1, 0 }, { 1, 1 } }) do
    local lx, ly = (p[1] - root[1]) * Q.S, (root[2] - p[2]) * Q.S
    q[n] = { x = x + lx * c - ly * s, y = y + lx * s + ly * c, u = (frame - 1 + p[1]) / frames, v = p[2] }
  end
  return q
end

function runProto:beginClose()
  local C = self.timing
  local Hz, Sht, St, Gr, Tl = C.Haze, C.Sheet, C.Streaks, C.Grains, C.Tail
  if Hz == nil then
    return
  end
  local s, FT = self.s, caravan.FADE_TIME
  -- The haze: its front from the room's outer edge (nearer where that would pass TRAVEL_SPEED) to its inner by its peak.
  local Z = { band = nil }
  local reach = caravan.HAZE_SHARE * self.most * (Hz.Time[2] - Hz.Time[1]) / 1.5
  Z.x0 = math.min(self.xr, self.xl + reach)
  -- Its soft bands wide enough that a point under the moving front lights no faster than HAZE_STEP of its strength a
  -- frame at 30 a second (the front's fastest is 1.5 of its way over its time), within HAZE_ROOM of the room.
  local frontFast = 1.5 * (Z.x0 - self.xl) / math.max(Hz.Time[2] - Hz.Time[1], EPS)
  Z.bandW = math.min(math.max(caravan.HAZE_BAND * s, frontFast / (30 * caravan.HAZE_STEP)),
    caravan.HAZE_ROOM * (self.xr - self.xl))
  Z.trailW = Z.bandW
  Z.rep = caravan.HAZE_TILE * s
  self.haze = Z
  self.clear = math.max(self.clear, Hz.Time[3])
  -- The sheet: the body's art in cells, fluttering once Vanish has ended and the front has passed, torn loose from the
  -- outer column in.
  if Sht ~= nil then
    local verts, cells, cols, rows = self:lattice(Sht.Cell * s, caravan.MAX_SHEET, Sht.Tile and Sht.Tile * s)
    local least = math.huge
    for _, c in ipairs(cells) do least = math.min(least, c.cw, c.ch) end
    if least == math.huge then least = 0 end
    local amp = (Sht.Flutter or 0) * least
    amp = math.min(amp, caravan.FLUTTER_SHARE * self.most / (2 * math.pi * caravan.FLUTTER_RATE * 1.1
      + 1.5 / caravan.FLUTTER_IN))
    self.sheet = { verts = verts, cells = cells, cols = cols, rows = rows, amp = amp }
    for j = 0, rows do
      for i = 0, cols do
        verts[j][i].passed = self:passedAt(verts[j][i].x)
      end
    end
    local strip = Sht.Strip
    local fly = caravan.SHEET_FLY
    local tumble = Sht.Tumble or 0
    for n, c in ipairs(cells) do
      local share = ((cols - c.i) + 0.85 * caravan.Random()) / cols
      c.tear = strip[1] + span(strip) * share
      c.fly = fly
      c.tumble = tumble * (0.75 + 0.25 * caravan.Random())
      c.axis = math.pi * caravan.Random()
      c.spin = (caravan.Random() < 0.5 and -1 or 1) * caravan.SPIN * 2 * math.pi * tumble
      -- Where it goes: down-wind to the room's inner edge and up, its whole self inside (as it turns, its half
      -- diagonal), no faster than FLY_SHARE of TRAVEL_SPEED less what its turning takes.
      local r = hyp(c.cw, c.ch) / 2
      local mx, my = c.mx, c.my
      -- Scattered: each its own share of the way to the room's inner edge, and lifted to its own height anywhere
      -- between where it lies and the room's top.
      -- (spread evenly over the cells, a low-discrepancy sequence with a little noise, so no column or band of them
      -- goes alike)
      local spread = (n * 0.6180339887 + 0.15 * caravan.Random()) % 1
      local lift = (n * 0.4142135624 + 0.15 * caravan.Random()) % 1
      -- (to where the whole of it, receded, still fits)
      local far = r * caravan.RECEDE
      local ex = math.min(0, self.xl + far - mx) * lerp(caravan.FLY_REACH[1], caravan.FLY_REACH[2], spread)
      local ey = math.max(0, self.yt - far - my) * lift
      local turn = r * (2 * math.pi * tumble + math.abs(c.spin))
      local most = math.max(0, caravan.FLY_SHARE * self.most - turn)
      local fast = 2 * hyp(ex, ey) / fly
      if fast > most then
        local k = most / fast
        ex, ey = ex * k, ey * k
      end
      c.ex, c.ey = ex, ey
      local gone = c.tear + caravan.FLY_GONE * fly
      c.fadeOut = { math.min(c.tear + caravan.FLY_FADE * fly, gone - FT), gone }
      c.texture = self:take(LAYERS.sheet)
      c.color = self:paint(c.texture, Sht, "BLEND", nil, nil, "REPEAT", "REPEAT")
      self.clear = math.max(self.clear, gone)
    end
  end
  Z.body = self:take(LAYERS.haze)
  Z.color = self:paint(Z.body, Hz, "BLEND", nil, nil, "REPEAT", "REPEAT")
  Z.top = self:take(LAYERS.haze)
  self:paint(Z.top, Hz, "BLEND", nil, nil, "REPEAT", "REPEAT")
  Z.foot = self:take(LAYERS.haze)
  self:paint(Z.foot, Hz, "BLEND", nil, nil, "REPEAT", "REPEAT")
  Z.fade = math.max(0, caravan.HAZE_FADE * (self.yt - self.yb))
  -- The front's corners, where the soft band meets the soft top and foot: two triangles each (a quad with two corners
  -- on one point), strongest at the inner corner, so the leading edge is soft over the whole height.
  Z.corners = {}
  for i = 1, 8 do
    Z.corners[i] = self:take(LAYERS.band)
    self:paint(Z.corners[i], Hz, "BLEND", nil, nil, "REPEAT", "REPEAT")
  end
  Z.band = self:take(LAYERS.band)
  self:paint(Z.band, Hz, "BLEND", nil, nil, "REPEAT", "REPEAT")
  Z.trail = self:take(LAYERS.band)
  self:paint(Z.trail, Hz, "BLEND", nil, nil, "REPEAT", "REPEAT")
  -- The streaks, racing down-wind inside the haze.
  if St ~= nil then
    local L = math.min(St.Length * s, 0.45 * (self.xr - self.xl))
    local life = math.max(caravan.STREAK_LIFE, 2 * FT)
    local v = math.min(St.Speed * s, 0.9 * self.most)
    for i = 1, St.Count do
      local born = St.Time[1] + span(St.Time) * (i - 0.5) / St.Count
      local thick = math.min(L / 8, (self.yt - self.yb) / 2)
      local lo = math.min(self.xl + thick, self.cx)
      local hi = math.max(lo, self.xr - L - thick)
      local x0 = clamp(lerp(math.max(self:frontAt(born), lo), hi, caravan.Random()), lo, hi)
      local x1 = math.max(lo, x0 - v * life)
      local y0 = lerp(self.yb + thick, math.max(self.yb + thick, self.yt - thick), caravan.Random())
      local y1 = math.max(self.yb + thick, y0 - caravan.STREAK_DROP * (x0 - x1))
      local g = { born = born, stop = born + life, L = L, thick = thick, x0 = x0, x1 = x1, y0 = y0, y1 = y1 }
      g.texture = self:take(LAYERS.streak, "OVERLAY")
      g.color = self:paint(g.texture, St, "ADD")
      table.insert(self.streaks, g)
      self.clear = math.max(self.clear, g.stop)
    end
  end
  -- The grains, whirled down-wind from inside the haze.
  if Gr ~= nil then
    local arts = Gr.Textures or { Gr.Texture }
    local Hs = Hz.Time
    for i = 1, Gr.Count do
      local born = Hs[1] + (Hs[2] + 0.5 * (Hs[3] - Hs[2]) - Hs[1]) * caravan.Random()
      local x = lerp(self:frontAt(born), self.xr, caravan.Random())
      local y = lerp(self.yb, self.yt, caravan.Random())
      local v = caravan.GRAIN_SPEED * s
      self:makeMote(Gr, i, born, x, y, -v * (0.5 + 0.7 * caravan.Random()), v * (caravan.Random() - 0.4) * 0.5,
        "BLEND", LAYERS.grain, arts[(i - 1) % #arts + 1], "OVERLAY")
    end
  end
  -- The tail: from the body's bottom inner corner up and out to the room's inner edge.
  if Tl ~= nil then
    local root = Tl.Root or { 0.12, 0.88 }
    local S = math.min(Tl.Size * s, 0.9 * (self.yt - self.yb), 0.9 * (self.xr - self.xl))
    local Q = { S = S, turn = 1 }
    Q.x0 = clamp(self.bodyLeft + root[1] * S, self.xl + root[1] * S, math.max(self.xl + root[1] * S,
      self.xr - (1 - root[1]) * S))
    Q.y0 = clamp(self.bottom + (1 - root[2]) * S, self.yb + (1 - root[2]) * S, math.max(self.yb + (1 - root[2]) * S,
      self.yt - root[2] * S))
    Q.x1 = math.min(Q.x0, self.xl + root[1] * S)
    Q.y1 = clamp(Q.y0 + caravan.TAIL_RISE * S, Q.y0, math.max(Q.y0, self.yt - root[2] * S))
    Q.arc = math.max(0, math.min(caravan.TAIL_ARC * S, self.yt - root[2] * S - Q.y1))
    local dur = span(Tl.Time)
    local far = hyp(Q.x0 - Q.x1, Q.y1 - Q.y0) + Q.arc * math.pi
    local turnFast = 2 * S * (caravan.TAIL_TO - caravan.TAIL_FROM + 1) / dur
    local fast = 1.5 * far / dur + turnFast
    if fast > 0.9 * self.most then
      local k = 0.9 * self.most / fast
      Q.x1, Q.y1, Q.arc, Q.turn = Q.x0 + (Q.x1 - Q.x0) * k, Q.y0 + (Q.y1 - Q.y0) * k, Q.arc * k, k
    end
    Q.fadeOut = { Tl.Time[2] - math.max(FT, caravan.TAIL_FADE * dur), Tl.Time[2] }
    Q.texture = self:take(LAYERS.tail, "OVERLAY")
    Q.color = self:paint(Q.texture, Tl, "BLEND")
    self.tail = Q
    self.clear = math.max(self.clear, Tl.Time[2])
  end
end

function runProto:drawClose(t)
  local Z = self.haze
  if Z == nil then
    return
  end
  local strength = self.strength
  -- The sheet.
  if self.sheet then
    for _, c in ipairs(self.sheet.cells) do
      local q, a = self:sheetAt(c, t)
      if a <= 0 then
        c.texture:Hide()
      else
        if t > c.tear then self:fit(q) end
        self:quad(c.texture, q[1], q[2], q[3], q[4])
        tint(c.texture, c.color, a * strength)
      end
    end
  end
  -- The haze: soft all round, as a tent across (from nothing at its front up over HAZE_BAND, down to nothing at the
  -- room's outer edge over its trailing band; its peak lower where the two meet) and soft toward the room's top and
  -- bottom (HAZE_FADE of its height): a middle piece, four edge pieces (gradients by the slots) and four corners of two
  -- triangles each (strongest at their inner point), so no hard line or notch crosses the room. Every piece shows from
  -- nothing across, so none comes on at strength.
  local hz = self:hazeAt(t)
  local F = self:frontAt(t)
  local scroll = (self.timing.Haze.Speed or 0) * self.s * t / Z.rep
  local function at(x, y, g)
    return { x = x, y = y, u = (x - self.xl) / Z.rep + scroll, v = (self.yt - y) / Z.rep, g = g }
  end
  local bw, tw = math.max(Z.bandW, EPS), math.max(Z.trailW, EPS)
  local A, B, pk = F + Z.bandW, self.xr - Z.trailW, 1
  if A > B then
    A = (F * tw + self.xr * bw) / (bw + tw)
    B, pk = A, clamp((A - F) / bw, 0, 1)
  end
  local hi, lo = self.yt - Z.fade, self.yb + Z.fade
  local pieces = { Z.body, Z.top, Z.foot, Z.band, Z.trail }
  if hz <= 0 then
    for _, t2 in ipairs(pieces) do t2:Hide() end
    for _, t2 in ipairs(Z.corners) do t2:Hide() end
  else
    local m = hz * strength
    self:quad(Z.body, at(A, hi), at(A, lo), at(B, hi), at(B, lo))
    tint(Z.body, Z.color, m)
    local a, b, c, d = self:quad(Z.top, at(A, self.yt, 0), at(A, hi, 1), at(B, self.yt, 0), at(B, hi, 1))
    shade(Z.top, Z.color, a, b, c, d, m)
    a, b, c, d = self:quad(Z.foot, at(A, lo, 1), at(A, self.yb, 0), at(B, lo, 1), at(B, self.yb, 0))
    shade(Z.foot, Z.color, a, b, c, d, m)
    a, b, c, d = self:quad(Z.band, at(F, hi, 0), at(F, lo, 0), at(A, hi, pk), at(A, lo, pk))
    shade(Z.band, Z.color, a, b, c, d, m)
    a, b, c, d = self:quad(Z.trail, at(B, hi, pk), at(B, lo, pk), at(self.xr, hi, 0), at(self.xr, lo, 0))
    shade(Z.trail, Z.color, a, b, c, d, m)
    -- Each corner: the triangles (edge, edge, inner point) on either side of its diagonal.
    local X, yt, yb = self.xr, self.yt, self.yb
    local tris = {
      { at(F, yt, 0), at(F, hi, 0), at(A, hi, pk) }, { at(F, yt, 0), at(A, yt, 0), at(A, hi, pk) },
      { at(F, lo, 0), at(F, yb, 0), at(A, lo, pk) }, { at(F, yb, 0), at(A, yb, 0), at(A, lo, pk) },
      { at(X, yt, 0), at(X, hi, 0), at(B, hi, pk) }, { at(X, yt, 0), at(B, yt, 0), at(B, hi, pk) },
      { at(X, lo, 0), at(X, yb, 0), at(B, lo, pk) }, { at(X, yb, 0), at(B, yb, 0), at(B, lo, pk) },
    }
    for i, tri in ipairs(tris) do
      local pt = tri[3]
      local q = { x = pt.x, y = pt.y, u = pt.u, v = pt.v, g = pt.g }
      a, b, c, d = self:quad(Z.corners[i], tri[1], tri[2], pt, q)
      shade(Z.corners[i], Z.color, a, b, c, d, m)
    end
  end
  -- The streaks, head first.
  for _, g in ipairs(self.streaks) do
    local x, y, a = self:streakAt(g, t)
    if a <= 0 or g.L <= EPS then
      g.texture:Hide()
    else
      local dx, dy = g.x1 - g.x0, g.y1 - g.y0
      local len = hyp(dx, dy)
      local ux, uy = -1, 0
      if len > EPS then ux, uy = dx / len, dy / len end
      local nx, ny = -uy * g.thick / 2, ux * g.thick / 2
      local tx, ty = x - ux * g.L, y - uy * g.L
      local q = self:fit({ { x = tx + nx, y = ty + ny, u = 0, v = 0 }, { x = tx - nx, y = ty - ny, u = 0, v = 1 },
        { x = x + nx, y = y + ny, u = 1, v = 0 }, { x = x - nx, y = y - ny, u = 1, v = 1 } })
      self:quad(g.texture, q[1], q[2], q[3], q[4])
      tint(g.texture, g.color, a * strength)
    end
  end
  self:drawMotes(t, strength)
  -- The tail.
  local Q = self.tail
  if Q then
    local _, _, _, _, a = self:tailAt(t)
    if a <= 0 or Q.S <= EPS then
      Q.texture:Hide()
    else
      local q = self:fit(self:tailQuad(t))
      self:quad(Q.texture, q[1], q[2], q[3], q[4])
      tint(Q.texture, Q.color, a * strength)
    end
  end
end

-- bound returns when the run's last part will have gone at the latest, from its numbers alone (nothing taken).
function runProto:bound()
  local O, FT = self.timing, caravan.FADE_TIME
  local last = self.part
  local function at(t)
    last = math.max(last, t)
  end
  if self.phase == "Open" then
    local Wg, Po, Ca, Du = O.Wagon, O.Poles, O.Canopy, O.Dust
    if (Po ~= nil or Ca ~= nil) and O.Away ~= nil then at(O.Away[2]) end
    if Wg ~= nil then
      at(Wg.Time[4])
      if Ca ~= nil then
        local done = math.min(Ca.Time[2], math.max(Ca.Time[1] + caravan.PANEL_FADE, Ca.Time[2] - (Ca.Stagger or 0)))
        at(done + math.max(FT, Ca.Time[2] - done))
      end
      if Du ~= nil then at(Wg.Time[2] + 0.04 + lifeMost(Du.Life)) end
    end
    return last
  end
  local Hz, Sht, St, Gr, Tl = O.Haze, O.Sheet, O.Streaks, O.Grains, O.Tail
  if Hz == nil then
    return last
  end
  at(Hz.Time[3])
  if Sht ~= nil then at(Sht.Strip[2] + caravan.FLY_GONE * caravan.SHEET_FLY) end
  if St ~= nil then at(St.Time[2] + math.max(caravan.STREAK_LIFE, 2 * FT)) end
  if Gr ~= nil then at(Hz.Time[2] + 0.5 * (Hz.Time[3] - Hz.Time[2]) + lifeMost(Gr.Life)) end
  if Tl ~= nil then at(Tl.Time[2]) end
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
  caravan.living[self] = true
  local driver = caravan:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      caravan:Step(elapsed)
    end)
  end
end

function caravan:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

caravan.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = caravan.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function caravan:Step(elapsed)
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
  caravan.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(caravan.pool, t)
  end
  self.cells, self.motes, self.streaks, self.team, self.poles, self.cords, self.taken = {}, {}, {}, {}, {}, {}, {}
  self.roll, self.lamp, self.tail = nil, nil, nil
  if self.wagon then
    self.wagon.texture, self.wagon.wheels = nil, {}
  end
  if self.haze then
    self.haze.body, self.haze.band, self.haze.top, self.haze.foot, self.haze.trail = nil, nil, nil, nil, nil
    self.haze.corners = {}
  end
  if self.sheet then
    self.sheet.cells = {}
  end
  self.own = {}
end

caravan:Init()
