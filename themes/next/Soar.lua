local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no soar then, and HeraldHooks, finding no engine, leaves every panel alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Soar opens a Next panel as the window rises from the top of a golden pyramid in a burst of loa light: a stepped gold
-- pyramid rises into the lower body tier by tier, each tier sliding up from below and settling, its apex shrine settling
-- on top; the Great Seal's two concentric gold wheels grow in behind the shrine's doorway and turn opposite ways; loa
-- light bursts from the doorway (a swelling sunburst, a fan of rays turning and flickering, a column shooting up to the
-- body's top); the window rises out of the light, its own art cell by cell, each cell born small and sun-tinted at the
-- doorway and flying up and out to its place, the bottom rows first, so the window builds upward out of the apex; the
-- pyramid sinks away and gold motes spin up. It closes the panel as a gilded pterrordax swoops in and carries it off into
-- the sky: the pterrordax's shadow sweeps over the bag, a warning; the pterrordax dives in from the top outer corner on a
-- smooth curve (gliding on its level frame), flares nose up and grips the window's top middle in its talons; it climbs
-- away beating its wings, the window (the body's art as a sheet of cells) swinging below its talons like a heavy tapestry
-- and rippling in the wind; the two recede into the distance together (shrinking toward Recede, the sheet foreshortened
-- by Tilt, their way bending up toward the way they fly), and fade evenly before the body grown by Margin; wind streaks
-- come off the wingbeats; leaves and gold flecks whirl loose in its wake (Panel.Soar; the Races - Zandalari Troll theme).
-- The sibling of Herald.lua ... Hunt.lua: the same contract, driven by HeraldHooks, the same means (pooled 1 x 1 quads on
-- its own layer, DIALOG level 57, over every panel, their corners moved with SetVertexOffset; the calls Hunt makes:
-- style:TexturePath and style:RGBA (BetterBags next/style.lua: RGBA at line 172, TexturePath at 202), SetTexture with
-- both wrap modes (CLAMP and REPEAT, the client's WRAPMODE values, Blizzard_SharedXML/UI.xsd), SetBlendMode,
-- SetVertexColor, SetVertexOffset, SetTexCoord's eight numbers, SetDrawLayer, SetSnapToPixelGrid and
-- SetTexelSnappingBias; the body's rect only through panel:BodyRect(), its side through panel.side). It draws no
-- gradient. take hands a pooled texture out with SetVertexColor, which clears any gradient (warcraft.wiki.gg
-- Region:SetVertexColor). quad is Hunt's: it says which corner landed in which vertex slot, and keeps a concave quad's
-- split as it turns it over.
--
-- Art is drawn for a panel on the right of the screen, whose inner side (away from its screen edge) is the body's left.
-- On a panel on the left everything is mirrored about the middle of the body, the art of what tiles the body (from
-- where the panel's own fill starts, FillRect) kept the right way round. Every canvas position is data: the shrine's
-- Base and Door, the rays' Root, the pterrordax's Talons and its Frames.
--
-- Every fade is by time (at least FADE_TIME, over several frames at 30 a second: the Tauren reviews), never from nothing
-- to full in a frame; where two fades meet the gentler is taken (their least), never their product. Every eased growth
-- (the seal, the burst, a ray, the column, a rising cell, the shadow, the sheet's recede) is at least PANEL_FADE long, so
-- no part grows by more than 0.35 of its size a frame at 30 a second. Everything travelling (a tier, the shrine, every
-- corner of a rising cell, a ray's tip, the column's top, the pterrordax's every corner, every vertex of the carried sheet,
-- a streak, a mote) is bounded in its whole speed, across and down together, by TRAVEL_SPEED (scaled): distances and
-- amplitudes are held in where their time is fixed; a rising cell too far to fly home in its time is born further along
-- its way (nothing is ever drawn out: Reveal and Away are the data's). Nothing is cut at the body grown by Margin: what
-- moves ends its path inside it and fades evenly
-- by time before its path ends (the Troll frog's rule). A body of nothing draws nothing out of it and divides by nothing.
--
-- Opening (Ascend):
--   The pyramid (Pyramid): Tiers trapezoids (Texture, tier.png 256 x 64, its art tiled along a tier at its aspect from
--     the body's middle, so no seam moves; Top, tier_top.png 256 x 16, a tread over each tier's top, under the tier above),
--     Height of the body tall from its bottom, the bottom tier Base of its width, each narrower (TAPER of the base in all,
--     SLOPE of each step the face's slant, the rest its tread), centred. Each rises from below where it rests (by the
--     pyramid's height, held in: never below the body grown by Margin, and no faster than a share of TRAVEL_SPEED) over
--     Time, Stagger after the one under it, overshooting TIER_OVERSHOOT of its rise and settling (eased like Hunt's hide);
--     in over FADE_TIME. The tiers further back are drawn behind the ones in front and never stronger than them, so no tier
--     shows through the one in front of it. Over Sink it sinks back (by its height, held in) and fades over the longer of
--     FADE_TIME and half of Sink; without Sink it fades over Away.
--   The shrine (Shrine): Size across, its canvas's Base on the top tier's middle, dropping onto it from SHRINE_DROP of its
--     size above (held in) over Time with the tier's settle, in over FADE_TIME; it sinks and fades with the pyramid. Its
--     canvas's Door is the doorway every light comes from.
--   The seal (Seal): Textures (the outer wheel, the inner), Colors, Size of the body's width across, centred on the
--     doorway, behind everything; growing by smoothstep over the longest of PANEL_FADE and SEAL_GROW of Time, turning Spin
--     turns a second (the inner the other way), in over FADE_TIME, out over the longer of FADE_TIME and SEAL_OUT of Time
--     by its end (the light outshines it).
--   The burst (Burst): a sunburst (ADD) at the doorway, swelling from Size's least to its most over BURST_GROW of Time,
--     in over FADE_TIME, out by its end over the longer of FADE_TIME and BURST_OUT of Time.
--   The rays (Rays): Count rays (ADD), each from its canvas's Root at the doorway, Width wide, fanned over RAY_FAN radians
--     about straight up (opening from RAY_CLOSED of it), turning Spin turns a second, each flickering between Length's
--     least and its most RAY_FLICKER times a second from a phase of its own, grown in by smoothstep; each held to what the
--     body grown by Margin holds over its whole sweep.
--   The column (Column): a column of light (ADD) Width wide from the doorway up to the body's top, shooting up by
--     smoothstep, its art (seamless top to bottom) tiled at its aspect and flowing up.
--   The rise (Rise): the body's own art (Texture, Tile: the body art's file size, as the panel's fill tiles it) as a
--     lattice of cells about Cell across (at most MAX_RISE), each born at the doorway, RISE_FROM of its size, tinted Tint,
--     the bottom rows first (Stagger from the bottom row to the top), flying up and out to its place by smoothstep, its
--     tint going to its Color; in over FADE_TIME; all home by Time's end (Reveal's start: Check) on any body at any scale:
--     where a far cell's corners would pass TRAVEL_SPEED the rows start closer (down to RISE_STAGGER of Stagger), and a
--     cell that still cannot fly home in time is born further along its own way, out of the light (Review A1).
--   The motes (Motes): Count gold motes and glints (ADD; Textures in turn, else Texture; Colors in turn) spun up out of the
--     doorway as the light bursts (over MOTE_SPREAD from the burst's start), rising Rise and slowing, turning, in and out
--     over FADE_TIME, their way ending inside the body grown by Margin.
--   The panel shows under the risen window over Reveal; the window fades over Away, the panel's own art in its place.
--
-- Closing (Carry; the panel fades over Vanish and hides at Hide):
--   The shadow (Shadow): the pterrordax's shadow (shadow.png, 256 x 128) Size across, swept from the From side's upper body
--     toward the top middle, growing from SHADOW_FROM of its size, in over the longer of FADE_TIME and SHADOW_IN of Time
--     (sharpening), out over the longer of FADE_TIME and SHADOW_OUT of Time by its end, over the sheet.
--   The pterrordax (Flyer): Frames square drawings side by side (pterrordax.png, facing right: wings up, level, down, half
--     up), Size across (held in: its art above its Talons fits the Margin over the body's top with FLYER_ROOM to spare, on a
--     body of no Margin nothing), facing its way. From From (TOPOUTER: the panel's screen-edge side; TOPINNER the other) it
--     flies Time = { swoop, grab, away }: from just inside the body grown by Margin at that top corner (in over FADE_TIME)
--     it dives along a curve (a cubic dipping DIP of the body's height, held in) on its level frame, then from FLARE of
--     the swoop before the grab it beats its wings (FrameRate a second) and flares nose up (pitched DIVE_PITCH down in the
--     dive, FLARE_PITCH up at the grab, CLIMB_PITCH as it climbs; turned no faster than a share of TRAVEL_SPEED at its far
--     corner), its talons reaching the body's top middle at the grab, moving as fast as they will set off after it (no
--     corner in its way); the dive held to a share of TRAVEL_SPEED (its start drawn in toward the grab where faster).
--   The sheet (Sheet): the body's own art (Texture, Tile) as a lattice of at most MAX_SHEET cells about Cell across on
--     shared vertices, over In (linear, at least FADE_TIME), lying where the body lies until the grab (no earlier than
--     Vanish's end: Check). From the grab its top middle is in the talons: it hangs below them, swinging like a pendulum
--     (Sway radians, SWING_RATE swings a second, damped by SWING_DAMP, held to TRAVEL_SPEED and to half the room beside
--     it), rippling (a wave down it, RIPPLE of its least side, top pinned), foreshortened (its foot narrowed by Tilt of
--     its width as it recedes), never folding.
--   The carry: the pterrordax and the sheet recede into the distance together, scaled from 1 toward Recede by smoothstep
--     over the carry (drawn out where a corner would pass a share of TRAVEL_SPEED), their talons climbing (eased out: far
--     things slow) and bending toward the way they fly (eased in), each only into the room the body grown by Margin leaves
--     the group at its scale; the whole group held inside it (fit, as one: the talons stay on the sheet). Both fade
--     evenly over the longer of FADE_TIME and CARRY_FADE of the carry, by away.
--   The gust (Gust): Count wind streaks (ADD; streak.png, its head the art's right end) off the wing tips, born evenly over
--     Time, Length long at the group's scale then, blown back and down, slowing, in and out over FADE_TIME, their way
--     ending inside the body grown by Margin.
--   The leaves (Leaves): Count leaves and gold flecks (Textures in turn, else Texture; Colors in turn) shaken loose along
--     the sheet's top over LEAF_SPREAD from the grab, whirled back and spinning, in and out over FADE_TIME, inside.
--
-- A run keeps the theme's spec, its art and its colors as it began; the close draws at the panel's strength as it began.
-- ClearTime(phase, panel) is an upper bound on when the phase's last part has gone for that panel's body (closed form);
-- a run lingers until its own clear time (run.clear), which also covers whatever a speed bound drew out.
local soar = {}
ns.Soar = soar
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, soar)

soar.Random = math.random
soar.BUDGET = 0.95
-- A window a part lights or moves over is at least this long (shorter, it went from nothing to full in one frame).
soar.MIN_SPAN = 0.03
-- Every fade by time takes at least this long: linear, under 0.3 of a part's strength a frame at 30 frames a second.
soar.FADE_TIME = 0.12
-- The panel's own alpha (Draw's return) comes and goes by smoothstep over Reveal and Vanish, at least this long:
-- smoothstep's steepest is 1.5 a span, 0.333 of it a frame at 30 a second. Every eased growth is held to it too.
soar.PANEL_FADE = 0.15
-- Anything travelling, across and down together, at most this many units a second (scaled).
soar.TRAVEL_SPEED = 5000
-- The least Bag Scale BetterBags allows (its slider, config/catalog.lua: min = 50): ClearTime with no body assumes it.
soar.LEAST_SCALE = 0.5
-- What a run takes, worst case, for any data Check takes: the open, OPEN_PARTS (a face and a tread a tier at most
-- MAX_TIERS, the shrine, two wheels, the burst, the column), at most MAX_RISE cells, MAX_RAYS rays and MAX_MOTES motes:
-- 17 + 48 + 12 + 22 = 99, under 100; the close, CLOSE_PARTS (the shadow and the pterrordax), at most MAX_SHEET cells,
-- MAX_GUSTS streaks and MAX_LEAVES leaves: 2 + 32 + 12 + 40 = 86, under 164.
soar.MIN_TIERS = 3
soar.MAX_TIERS = 6
soar.MAX_RISE = 48
soar.MAX_RAYS = 12
soar.MAX_MOTES = 22
soar.MAX_SHEET = 32
soar.MAX_GUSTS = 12
soar.MAX_LEAVES = 40
soar.OPEN_PARTS = 2 * 6 + 5
soar.CLOSE_PARTS = 2
-- The pyramid: tier.png is 256 x 64, tier_top.png 256 x 16.
soar.TIER_ASPECT = 4
soar.TREAD_ASPECT = 16
soar.TREAD = 0.3
soar.TAPER = 0.75
soar.SLOPE = 0.45
soar.TIER_REACH = 0.7
soar.TIER_OVERSHOOT = 0.05
-- Of TRAVEL_SPEED: the tiers, the shrine's drop (together what the doorway may move), the sink.
soar.TIER_SHARE = 0.3
soar.SHRINE_SHARE = 0.2
soar.SHRINE_DROP = 0.6
-- The seal, the burst, the rays, the column.
soar.SEAL_GROW = 0.4
soar.SEAL_OUT = 0.3
soar.BURST_GROW = 0.5
soar.BURST_OUT = 0.4
soar.RAY_FAN = 1.1 * math.pi
soar.RAY_CLOSED = 0.3
soar.RAY_FLICKER = 2.5
soar.RAY_OUT = 0.3
soar.COLUMN_GROW = 0.25
soar.COLUMN_OUT = 0.3
soar.COLUMN_ASPECT = 4
soar.COLUMN_FLOW = 0.8
-- The rise: a cell is born this share of its size.
soar.RISE_FROM = 0.12
-- The rows' stagger is given up to the flights down to this share of it before a far cell is born along its way.
soar.RISE_STAGGER = 0.5
-- The motes.
soar.MOTE_SPREAD = 0.3
soar.MOTE_OUT = 0.6
-- The shadow.
soar.SHADOW_FROM = 0.6
soar.SHADOW_IN = 0.4
soar.SHADOW_OUT = 0.3
soar.SHADOW_SWEEP = 0.3
-- The pterrordax: its talons' art above them fits the Margin over the body's top with this much to spare.
soar.FLYER_ROOM = 0.8
-- The grip lowered down the sheet at most this share of the body's height (FLYER_ROOM over it).
soar.GRIP_MOST = 0.3
soar.GRIP_SIZE = 0.75
soar.GLIDE_FRAME = 2
soar.FLARE = 0.45
soar.DIVE_PITCH = 0.35
soar.FLARE_PITCH = 0.45
soar.CLIMB_PITCH = 0.2
soar.CLIMB_IN = 0.3
soar.DIP = 0.35
-- Of TRAVEL_SPEED: the dive's way, the pterrordax's turning at its far corner.
soar.DIVE_SHARE = 0.65
soar.PITCH_SHARE = 0.3
-- The carry: the swing, the ripple, the recede (shares of TRAVEL_SPEED their corners may take).
soar.SWING_RATE = 1.1
soar.SWING_DAMP = 1.6
soar.SWING_SHARE = 0.2
soar.RIPPLE = 0.035
soar.RIPPLE_RATE = 1.6
soar.RIPPLE_IN = 0.3
soar.RIPPLE_SHARE = 0.05
soar.RECEDE_SHARE = 0.25
soar.CARRY_FADE = 0.25
-- The gust and the leaves.
soar.GUST_LIFE = 0.35
soar.GUST_SPEED = 500
soar.LEAF_SPREAD = 0.4
soar.LEAF_KICK = 260

soar.KEYS = { Open = true, Close = true }
soar.OPEN_KEYS = { Reveal = true, Away = true, Margin = true, Pyramid = true, Shrine = true, Seal = true, Burst = true,
  Rays = true, Column = true, Rise = true, Motes = true }
soar.PYRAMID_KEYS = { Texture = true, Top = true, Color = true, Alpha = true, BlendMode = true, Tiers = true,
  Base = true, Height = true, Time = true, Stagger = true, Sink = true }
soar.SHRINE_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Time = true,
  Base = true, Door = true }
soar.SEAL_KEYS = { Textures = true, Colors = true, Alpha = true, BlendMode = true, Size = true, Spin = true,
  Time = true }
soar.BURST_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Time = true }
soar.RAYS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Length = true,
  Width = true, Spin = true, Time = true, Root = true }
soar.COLUMN_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Width = true, Time = true }
soar.RISE_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, Cell = true, Time = true,
  Stagger = true, Tint = true }
soar.MOTES_KEYS = { Texture = true, Textures = true, Colors = true, Alpha = true, BlendMode = true, Count = true,
  Size = true, Life = true, Rise = true }
soar.CLOSE_KEYS = { Hide = true, Vanish = true, Margin = true, Shadow = true, Flyer = true, Sheet = true, Gust = true,
  Leaves = true }
soar.SHADOW_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Time = true }
soar.FLYER_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Frames = true,
  FrameRate = true, Talons = true, From = true, Time = true }
soar.SHEET_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, Cell = true, In = true,
  Sway = true, Recede = true, Tilt = true }
soar.GUST_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Length = true,
  Time = true }
soar.LEAVES_KEYS = { Texture = true, Textures = true, Colors = true, Alpha = true, BlendMode = true, Count = true,
  Size = true, Life = true }

local N, SIZE, WINDOW, NAMES = "number", "size", "window", "names"
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Pyramid = "Open.Pyramid", Shrine = "Open.Shrine", Seal = "Open.Seal",
    Burst = "Open.Burst", Rays = "Open.Rays", Column = "Open.Column", Rise = "Open.Rise", Motes = "Open.Motes" },
    kinds = { Reveal = WINDOW, Away = WINDOW, Margin = "nonnegative?" } },
  ["Open.Pyramid"] = { keys = "PYRAMID_KEYS", kinds = { Texture = "texture", Top = "texture?", Alpha = N,
    Tiers = "tiers", Base = "most", Height = "height", Time = WINDOW, Stagger = "nonnegative?", Sink = "window?" } },
  ["Open.Shrine"] = { keys = "SHRINE_KEYS", kinds = { Texture = "texture", Alpha = N, Size = "positive",
    Time = WINDOW, Base = "point?", Door = "point?" } },
  ["Open.Seal"] = { keys = "SEAL_KEYS", kinds = { Textures = "textures", Colors = NAMES, Alpha = N, Size = "most",
    Spin = "number?", Time = WINDOW } },
  ["Open.Burst"] = { keys = "BURST_KEYS", kinds = { Texture = "texture", Alpha = N, Size = SIZE, Time = WINDOW } },
  ["Open.Rays"] = { keys = "RAYS_KEYS", kinds = { Texture = "texture", Alpha = N, Count = "count", Length = SIZE,
    Width = "positive", Spin = "number?", Time = WINDOW, Root = "point?" } },
  ["Open.Column"] = { keys = "COLUMN_KEYS", kinds = { Texture = "texture", Alpha = N, Width = "positive",
    Time = WINDOW } },
  ["Open.Rise"] = { keys = "RISE_KEYS", kinds = { Texture = "texture", Alpha = N, Tile = "positive?",
    Cell = "positive", Time = WINDOW, Stagger = "nonnegative?" } },
  ["Open.Motes"] = { keys = "MOTES_KEYS", kinds = { Texture = "texture?", Textures = "textures?", Colors = NAMES,
    Alpha = N, Count = "count", Size = SIZE, Life = "life", Rise = "number?" } },
  Close = { keys = "CLOSE_KEYS", parts = { Shadow = "Close.Shadow", Flyer = "Close.Flyer", Sheet = "Close.Sheet",
    Gust = "Close.Gust", Leaves = "Close.Leaves" },
    kinds = { Hide = N, Vanish = WINDOW, Margin = "nonnegative?" } },
  ["Close.Shadow"] = { keys = "SHADOW_KEYS", kinds = { Texture = "texture", Alpha = N, Size = "positive",
    Time = WINDOW } },
  ["Close.Flyer"] = { keys = "FLYER_KEYS", kinds = { Texture = "texture", Alpha = N, Size = "positive",
    Frames = "count1?", FrameRate = "positive", Talons = "point?", From = "from?", Time = "times3" } },
  ["Close.Sheet"] = { keys = "SHEET_KEYS", kinds = { Texture = "texture", Alpha = N, Tile = "positive?",
    Cell = "positive", In = WINDOW, Sway = "sway?", Recede = "most?", Tilt = "share?" } },
  ["Close.Gust"] = { keys = "GUST_KEYS", kinds = { Texture = "texture", Alpha = N, Count = "count",
    Length = "positive", Time = WINDOW } },
  ["Close.Leaves"] = { keys = "LEAVES_KEYS", kinds = { Texture = "texture?", Textures = "textures?", Colors = NAMES,
    Alpha = N, Count = "count", Size = SIZE, Life = "life" } },
}

local function add(list, path, needs)
  for _, need in ipairs(needs) do
    table.insert(list, { path .. "." .. need[1], need[2] })
  end
end

local NEEDS = { { "Open.Reveal", WINDOW }, { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW } }
add(NEEDS, "Open.Pyramid", { { "Texture", "texture" }, { "Tiers", "tiers" }, { "Base", "most" },
  { "Height", "height" }, { "Time", WINDOW } })
add(NEEDS, "Open.Shrine", { { "Texture", "texture" }, { "Size", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Open.Seal", { { "Textures", "textures" }, { "Size", "most" }, { "Time", WINDOW } })
add(NEEDS, "Open.Burst", { { "Texture", "texture" }, { "Size", SIZE }, { "Time", WINDOW } })
add(NEEDS, "Open.Rays", { { "Texture", "texture" }, { "Count", "count" }, { "Length", SIZE }, { "Width", "positive" },
  { "Time", WINDOW } })
add(NEEDS, "Open.Column", { { "Texture", "texture" }, { "Width", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Open.Rise", { { "Texture", "texture" }, { "Cell", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Open.Motes", { { "Count", "count" }, { "Size", SIZE }, { "Life", "life" } })
add(NEEDS, "Close.Shadow", { { "Texture", "texture" }, { "Size", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Close.Flyer", { { "Texture", "texture" }, { "Size", "positive" }, { "FrameRate", "positive" },
  { "Time", "times3" } })
add(NEEDS, "Close.Sheet", { { "Texture", "texture" }, { "Cell", "positive" }, { "In", WINDOW } })
add(NEEDS, "Close.Gust", { { "Texture", "texture" }, { "Count", "count" }, { "Length", "positive" },
  { "Time", WINDOW } })
add(NEEDS, "Close.Leaves", { { "Count", "count" }, { "Size", SIZE }, { "Life", "life" } })

local MESSAGES = {
  [N] = "a number",
  [SIZE] = "two numbers more than nothing, the first no larger",
  [WINDOW] = "two numbers from 0, the first earlier",
  ["window?"] = "two numbers from 0, the first earlier",
  times3 = "three numbers from 0, each later",
  [NAMES] = "palette names",
  tiers = "from 3 to 6",
  height = "a share more than nothing, at most 0.6",
  ["share?"] = "a share from 0, below 1",
  ["sway?"] = "radians from 0 to 0.6",
  most = "a share more than nothing, at most 1",
  ["most?"] = "a share more than nothing, at most 1",
  count = "a whole number from 0",
  ["count1?"] = "a whole number from 1",
  positive = "more than nothing",
  ["positive?"] = "more than nothing",
  ["nonnegative?"] = "no less than nothing",
  ["number?"] = "a number",
  life = "more than nothing, or two numbers more than nothing, the first no larger",
  texture = "a texture",
  ["texture?"] = "a texture",
  textures = "a list of textures",
  ["textures?"] = "a list of textures",
  ["point?"] = "a point on its canvas (two shares from 0 to 1)",
  ["from?"] = "TOPOUTER or TOPINNER",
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
  elseif kind == "window?" then
    return v == nil or (two and v[1] >= 0 and v[1] < v[2])
  elseif kind == "times3" then
    return two and type(v[3]) == "number" and v[1] >= 0 and v[1] < v[2] and v[2] < v[3]
  elseif kind == "tiers" then
    return count(v) and v >= soar.MIN_TIERS and v <= soar.MAX_TIERS
  elseif kind == "height" then
    return type(v) == "number" and v > 0 and v <= 0.6
  elseif kind == "point?" then
    return v == nil or (type(v) == "table" and unit(v[1]) and unit(v[2]))
  elseif kind == "life" then
    return (type(v) == "number" and v > 0) or (two and v[1] > 0 and v[1] <= v[2])
  elseif kind == "share?" then
    return v == nil or (type(v) == "number" and v >= 0 and v < 1)
  elseif kind == "sway?" then
    return v == nil or (type(v) == "number" and v >= 0 and v <= 0.6)
  elseif kind == "most" then
    return type(v) == "number" and v > 0 and v <= 1
  elseif kind == "most?" then
    return v == nil or (type(v) == "number" and v > 0 and v <= 1)
  elseif kind == "count" then
    return count(v)
  elseif kind == "count1?" then
    return v == nil or (count(v) and v >= 1)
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
    return textures(v)
  elseif kind == "textures?" then
    return v == nil or textures(v)
  elseif kind == "from?" then
    return v == nil or v == "TOPOUTER" or v == "TOPINNER"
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
local ART_KEYS = { "Texture", "Top" }
local ART_LISTS = { "Textures" }
local COLOR_KEYS = { "Color", "Tint" }

-- Check returns what a Panel.Soar gets wrong, each as "Panel.Soar.<path>: problem" (unknown keys, non-tables, kinds,
-- what a run needs, parts without what they belong to, art and colours its theme lacks; the open's Reveal by BUDGET and
-- at least PANEL_FADE, Away from Reveal's end and at least FADE_TIME; the shrine from the pyramid's start, the seal, the
-- burst, the rays and the column from the shrine's, the rise from the burst's and done by Reveal's start, the sink from
-- the last tier's landing and done by Away's end; the close's Vanish by Hide and at least PANEL_FADE, the sheet up by
-- Vanish's start over at least FADE_TIME, the pterrordax's times in order, the grab after the shadow's start and no
-- earlier than Vanish's end, the swoop at least PANEL_FADE and the carry at least 2 FADE_TIME and PANEL_FADE; every eased
-- growth at least PANEL_FADE; the caps; MIN_SPAN for every window a part lights or moves over; lives of 2 FADE_TIME);
-- empty for one with nothing wrong. Bad data is refused here rather than drawn some way: the hooks turn themselves off
-- for the session on any failure in a run. Names are read against theme's Palette and Textures (the theme in use,
-- NextStyle's, when none is given); a file by path or ID, or a colour given outright, is what it is.
---@param spec table
---@param theme? table
---@return string[]
function soar:Check(spec, theme)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Soar." .. path .. ": " .. text)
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
    return { "Panel.Soar: a table" }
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
  local Py, Sh, Se, Bu, Ra, Co, Ri, Mo = part(O, "Pyramid"), part(O, "Shrine"), part(O, "Seal"), part(O, "Burst"),
    part(O, "Rays"), part(O, "Column"), part(O, "Rise"), part(O, "Motes")
  if (Py or Ri) and not named["Open.Away"] and not fits(WINDOW, O.Away) then
    problem("Open.Away", MESSAGES[WINDOW])
  end
  needs(O, "Shrine", "Pyramid", "Open.Shrine", "it stands on its top")
  needs(O, "Seal", "Shrine", "Open.Seal", "it turns behind its door")
  needs(O, "Burst", "Shrine", "Open.Burst", "from its door")
  needs(O, "Rays", "Shrine", "Open.Rays", "from its door")
  needs(O, "Column", "Shrine", "Open.Column", "from its door")
  needs(O, "Rise", "Shrine", "Open.Rise", "from its door")
  needs(O, "Motes", "Burst", "Open.Motes", "spun up in its light")
  if Mo and Mo.Texture == nil and Mo.Textures == nil then
    problem("Open.Motes.Textures", "a texture or a list of them")
  end
  local pyramid, shrine, burst, rise = win(Py, "Time"), win(Sh, "Time"), win(Bu, "Time"), win(Ri, "Time")
  for _, n in ipairs({ { Py, "Pyramid" }, { Sh, "Shrine" }, { Se, "Seal" }, { Bu, "Burst" }, { Ra, "Rays" },
    { Co, "Column" } }) do
    long(n[1], "Time", "Open." .. n[2] .. ".Time", PF)
  end
  long(Py, "Sink", "Open.Pyramid.Sink", PF)
  long(Ri, "Time", "Open.Rise.Time", PF)
  if rise and span(rise) - number(Ri, "Stagger") < PF - EPS and not named["Open.Rise.Stagger"] then
    problem("Open.Rise.Stagger", "leaves each row at least " .. PF)
  end
  if shrine and pyramid and before(shrine[1], pyramid[1]) then
    problem("Open.Shrine.Time", "from the pyramid's start")
  end
  for _, n in ipairs({ { Se, "Seal" }, { Bu, "Burst" }, { Ra, "Rays" }, { Co, "Column" }, { Ri, "Rise" } }) do
    local w = win(n[1], "Time")
    if w and shrine and before(w[1], shrine[1]) then
      problem("Open." .. n[2] .. ".Time", "from the shrine's start")
    end
  end
  if rise then
    if burst and before(rise[1], burst[1]) then
      problem("Open.Rise.Time", "from the burst's start")
    end
    if reveal and rise[2] > reveal[1] + EPS then
      problem("Open.Rise.Time", "done by Reveal's start")
    end
  end
  local sink = Py and ok(Py, "Sink", WINDOW) and Py.Sink or nil
  if sink and pyramid then
    local landed = pyramid[2] + (ok(Py, "Tiers", "tiers") and Py.Tiers - 1 or 0) * number(Py, "Stagger")
    if sink[1] < landed - EPS then
      problem("Open.Pyramid.Sink", "from the last tier's landing")
    end
    if fits(WINDOW, O.Away) and sink[2] > O.Away[2] + EPS then
      problem("Open.Pyramid.Sink", "done by Away's end")
    end
  end
  most(Ra, "Count", "Open.Rays.Count", self.MAX_RAYS)
  most(Mo, "Count", "Open.Motes.Count", self.MAX_MOTES)
  short(Mo, "Life", "Open.Motes.Life", 2 * FT)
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
  local Sd, Fl, Sht, Gu, Lv = part(C, "Shadow"), part(C, "Flyer"), part(C, "Sheet"), part(C, "Gust"), part(C, "Leaves")
  needs(C, "Sheet", "Flyer", "Close.Sheet", "it carries the sheet")
  needs(C, "Flyer", "Sheet", "Close.Flyer", "it carries the sheet")
  needs(C, "Shadow", "Flyer", "Close.Shadow", "it is its shadow")
  needs(C, "Gust", "Flyer", "Close.Gust", "its wings beat it")
  needs(C, "Leaves", "Flyer", "Close.Leaves", "its grab shakes them loose")
  if Lv and Lv.Texture == nil and Lv.Textures == nil then
    problem("Close.Leaves.Textures", "a texture or a list of them")
  end
  local vanish = C and win(C, "Vanish")
  local inW = win(Sht, "In")
  long(Sht, "In", "Close.Sheet.In", FT)
  if inW and vanish and inW[2] > vanish[1] + EPS then
    problem("Close.Sheet.In", "up by Vanish's start")
  end
  long(Sd, "Time", "Close.Shadow.Time", 2 * FT)
  long(Gu, "Time", "Close.Gust.Time")
  local times = Fl and ok(Fl, "Time", "times3") and Fl.Time or nil
  if times then
    if vanish and before(times[2], vanish[2]) then
      -- The sheet lifted would uncover the panel under it while it still shows (Avalanche's rule).
      problem("Close.Flyer.Time", "the grab no earlier than Vanish's end")
    end
    local shadow = win(Sd, "Time")
    if shadow and shadow[1] > times[2] - EPS then
      problem("Close.Flyer.Time", "the grab after the shadow's start")
    end
    if times[2] - times[1] < PF - EPS then
      problem("Close.Flyer.Time", "the swoop at least " .. PF .. " long")
    end
    local carry = 2 * FT + PF
    if times[3] - times[2] < carry - EPS then
      problem("Close.Flyer.Time", "the carry at least " .. math.floor(carry * 1000 + 0.5) / 1000 .. " long")
    end
  end
  most(Gu, "Count", "Close.Gust.Count", self.MAX_GUSTS)
  most(Lv, "Count", "Close.Leaves.Count", self.MAX_LEAVES)
  short(Lv, "Life", "Close.Leaves.Life", 2 * FT)
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4

---@class NextSoarRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesSoarRun')
end

function soar:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function soar:Spec()
  return style.Theme.Panel.Soar or nil
end

function soar:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function soar:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

local newRun

function soar:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function soar:OpenTime()
  return self:OpenLock()
end

function soar:CloseTime()
  return self:Spec().Close.Hide
end

-- ClearTime(phase, panel) is when the phase's last part has gone, for the panel's body: no run lingers past it. With no
-- panel, for a body as tall and as wide as UIParent (the most a panel's body can be), at full scale and at LEAST_SCALE.
function soar:ClearTime(phase, panel)
  local S = self:Spec()
  if panel ~= nil then
    return newRun(S, phase, panel):bound()
  end
  local clear = 0
  for _, scale in ipairs({ 1, soar.LEAST_SCALE }) do
    local body = { BodyRect = function()
      return 0, UIParent:GetHeight(), UIParent:GetHeight(), UIParent:GetWidth(), scale
    end }
    clear = math.max(clear, newRun(S, phase, body):bound())
  end
  return clear
end

function soar:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(57)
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
  return range[1] + (range[2] - range[1]) * soar.Random()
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
  return L * (0.8 + 0.2 * soar.Random())
end

local function hyp(x, y)
  return math.sqrt(x * x + y * y)
end

-- settle returns how far into place a thing settling over its time is u of the way through (1 its place): REACH of it
-- by smoothstep to 1 + ov, then back onto 1 (Hunt's hide). Its steepest is 1.5 (1 + ov) / REACH a time.
local function settle(u, ov)
  local R = soar.TIER_REACH
  u = clamp(u, 0, 1)
  if u <= R then
    return (1 + ov) * smooth(u / R)
  end
  return 1 + ov * (1 - smooth((u - R) / (1 - R)))
end

local SETTLE_STEEP = 1.5 * (1 + soar.TIER_OVERSHOOT) / soar.TIER_REACH

-- take hands out a pooled texture with nothing left of its last run: no gradient (SetVertexColor replaces one, as the
-- client does: warcraft.wiki.gg Region:SetVertexColor; BetterBags' mock likewise), the whole of its art, its corners
-- where its rect puts them, hidden.
local function take(drawLayer, sublevel)
  local t = table.remove(soar.pool)
  if t == nil then
    local layer = soar:Layer()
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

-- Draw layers: the seal behind the rising window (ARTWORK below 0), the pyramid over it (its treads at 0, each face
-- over the tiers behind it), the shrine and the light (rays, column, burst, motes) over all (OVERLAY); the close's sheet, shadow, leaves, streaks and
-- the pterrordax over them.
local LAYERS = { seal = -6, sealInner = -5, cell = -2, tread = 0, face = 1,
  shrine = 0, ray = 1, column = 2, burst = 3, mote = 4,
  sheet = 0, shadow = 2, leaf = 3, gust = 4, flyer = 6 }

-- newRun makes a run of a phase over a panel's body, nothing taken or drawn yet.
newRun = function(S, phase, panel)
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    bottom = top - height, right = left + width, margin = (S[phase].Margin or 0) * scale,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, elapsed = 0, delay = 0,
    tiers = {}, cells = {}, rays = {}, motes = {}, gusts = {}, taken = {}, own = {},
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
  run.most = soar.TRAVEL_SPEED * scale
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

function soar:Begin(panel, phase)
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

-- reach returns how far from x, y a point may go along the way (dx, dy) and stay in the body grown by Margin less pad.
function runProto:reach(x, y, dx, dy, pad)
  local best = math.huge
  if dx > EPS then best = math.min(best, (self.xr - pad - x) / dx) end
  if dx < -EPS then best = math.min(best, (self.xl + pad - x) / dx) end
  if dy > EPS then best = math.min(best, (self.yt - pad - y) / dy) end
  if dy < -EPS then best = math.min(best, (self.yb + pad - y) / dy) end
  return math.max(0, best)
end

-- ===== Motes (the open's motes and the close's leaves) =====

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

-- throw returns how a thing from x0, y0 setting off at vx, vy and living life goes: held in by reach, thrown no faster
-- than half TRAVEL_SPEED, slowed until its way stays inside for at least 2 FADE_TIME (or its life), else still; and when
-- it stops.
function runProto:throw(x0, y0, vx, vy, life, reach, born)
  local FT = soar.FADE_TIME
  x0, y0 = self:hold(x0, y0, reach, reach)
  local v = hyp(vx, vy)
  if v > 0.5 * self.most then
    vx, vy = vx * 0.5 * self.most / v, vy * 0.5 * self.most / v
  end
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

-- makeMote makes a mote of a kind (its colour cycled by i, its art art or M's) born at born from x0, y0, setting off at
-- vx, vy.
function runProto:makeMote(M, kind, i, born, x0, y0, vx, vy, blend, layer, art, drawLayer)
  local names = M.Colors or { M.Color or "White" }
  local t = self:take(layer, drawLayer)
  local m = { kind = kind, texture = t, color = self:paint(t, M, blend, names[(i - 1) % #names + 1], art), born = born,
    life = lifeOf(M.Life), turn = 2 * math.pi * soar.Random(), spin = (soar.Random() - 0.5) * 4 }
  m.half = math.min(between(M.Size) * self.s / 2, self.room / (2 * math.sqrt(2)))
  local reach = m.half * math.sqrt(2)
  m.x0, m.y0, m.vx, m.vy, m.stop = self:throw(x0, y0, vx, vy, m.life, reach, born)
  table.insert(self.motes, m)
  self.clear = math.max(self.clear, m.stop)
  return m
end

-- moteAt returns a mote's middle at t (unmirrored), its half size and its strength (of its own).
function runProto:moteAt(m, t)
  local FT = soar.FADE_TIME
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
-- b and c trade places (Hunt's fix: turned over by c, d, a, b, a concave quad drew one triangle inside out).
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
      table.insert(cells, { i = i, j = j })
    end
  end
  return verts, cells, cols, rows, cw, ch
end

-- ===== The open =====

-- planPyramid lays the tiers out (unmirrored): each's rest bottom, its widths at its bottom and top, its rise (held in
-- by Margin and to TIER_SHARE of TRAVEL_SPEED), its start and landing; the sink and its fade.
function runProto:planPyramid()
  local P = self.timing.Pyramid
  local n = P.Tiers
  local Hh = P.Height * self.h
  local th = Hh / n
  local Bw = P.Base * self.w
  local dur = span(P.Time)
  local fastest = SETTLE_STEEP / math.max(dur, EPS)
  self.th, self.treadH = th, soar.TREAD * th
  local list = {}
  for i = 1, n do
    local b = { i = i, restB = self.bottom + (i - 1) * th }
    b.wb = Bw * (1 - soar.TAPER * (i - 1) / n)
    b.wt = Bw * (1 - soar.TAPER * (i - 1 + soar.SLOPE) / n)
    b.drop = clamp(Hh, 0, math.max(0, b.restB - self.yb))
    b.drop = math.min(b.drop, soar.TIER_SHARE * self.most / fastest)
    b.b0 = P.Time[1] + (i - 1) * (P.Stagger or 0)
    b.dur = dur
    b.landed = b.b0 + dur
    list[i] = b
  end
  for i, b in ipairs(list) do
    local nb = list[i + 1] and list[i + 1].wb or 0.7 * b.wt
    b.treadTop = b.wt - 0.6 * (b.wt - nb)
  end
  self.tiers = list
  self.restTop = self.bottom + Hh
  local landed = list[n].landed
  if P.Sink ~= nil then
    self.sink = { P.Sink[1], P.Sink[2] }
    self.sinkDrop = math.min(Hh, self.bottom - self.yb, soar.TIER_SHARE * self.most * span(P.Sink) / 1.5)
    self.sinkFade = math.max(soar.FADE_TIME, 0.5 * span(P.Sink))
  else
    local A = self.away
    self.sink = { A[1], A[2] }
    self.sinkDrop = 0
    self.sinkFade = A[2] - A[1]
  end
  self.pyramidLanded = landed
  self.pyramidGone = self.sink[2]
  return list
end

-- sinkAt returns how far the pyramid has sunk at t and its strength (of its own) by the sink.
function runProto:sinkAt(t)
  local d = self.sinkDrop * smoothstep(self.sink[1], self.sink[2], t)
  return d, 1 - ramp(self.sink[2] - self.sinkFade, self.sink[2], t)
end

-- tierAt returns a tier's middle across, its bottom at t (unmirrored) and its strength (of its own).
function runProto:tierAt(i, t)
  local b = self.tiers[i]
  local u = b.dur > 0 and (t - b.b0) / b.dur or (t >= b.b0 and 1 or 0)
  local e = settle(u, soar.TIER_OVERSHOOT)
  local sunk, out = self:sinkAt(t)
  local a = math.min(ramp(b.b0, b.b0 + soar.FADE_TIME, t), out)
  return self.cx, b.restB - b.drop * (1 - e) - sunk, a
end

-- planShrine sizes the shrine (held to what the body grown by Margin holds over the top tier) and its drop.
function runProto:planShrine()
  local Sh = self.timing.Shrine
  local base, door = Sh.Base or { 0.5, 1 }, Sh.Door or { 0.5, 0.7 }
  self.shrineBase, self.shrineDoor = base, door
  local S = math.min(Sh.Size * self.s, self.room)
  if base[2] > 0 then
    S = math.min(S, math.max(0, self.yt - self.restTop) / base[2])
  end
  local across = math.max(base[1], 1 - base[1])
  if across > 0 then
    S = math.min(S, (self.xr - self.xl) / 2 / across)
  end
  self.shrineS = S
  local dur = span(Sh.Time)
  self.shrineDrop = clamp(soar.SHRINE_DROP * S, 0, math.max(0, self.yt - self.restTop - base[2] * S))
  self.shrineDrop = math.min(self.shrineDrop, soar.SHRINE_SHARE * self.most * dur / SETTLE_STEEP)
  -- The doorway is still once the top tier and the shrine have landed.
  self.doorStill = math.max(self.pyramidLanded or 0, Sh.Time[2])
end

-- shrineAt returns the shrine's left, top (unmirrored), size and strength (of its own) at t.
function runProto:shrineAt(t)
  local Sh = self.timing.Shrine
  local n = #self.tiers
  local _, yb = self:tierAt(n, t)
  local top = yb + self.th
  local dur = span(Sh.Time)
  local u = dur > 0 and (t - Sh.Time[1]) / dur or 1
  local by = top + self.shrineDrop * (1 - settle(u, soar.TIER_OVERSHOOT))
  local S = self.shrineS
  local left, ttop = self.cx - self.shrineBase[1] * S, by + self.shrineBase[2] * S
  -- A backstop: held inside the body grown by Margin by its size.
  local mx, my = self:hold(left + S / 2, ttop - S / 2, S / 2, S / 2)
  local _, out = self:sinkAt(t)
  return mx - S / 2, my + S / 2, S, math.min(ramp(Sh.Time[1], Sh.Time[1] + soar.FADE_TIME, t), out)
end

-- doorAt returns the shrine's doorway at t (unmirrored): where all the light comes from.
function runProto:doorAt(t)
  if self.timing.Shrine == nil or self.shrineS == nil then
    return self.cx, self.bottom
  end
  local left, top, S = self:shrineAt(t)
  return left + self.shrineDoor[1] * S, top - self.shrineDoor[2] * S
end

-- doorShare returns what of TRAVEL_SPEED is left to a part starting at from beside the doorway's own motion.
function runProto:doorShare(from)
  if from >= (self.doorStill or 0) - EPS then
    return 0.95 * self.most
  end
  return (0.95 - soar.TIER_SHARE - soar.SHRINE_SHARE) * self.most
end

-- room returns how far the doorway at rest is from the body grown by Margin on its nearest side.
function runProto:doorRoom()
  local x, y = self:doorAt(self.doorStill or 0)
  return math.max(0, math.min(x - self.xl, self.xr - x, y - self.yb, self.yt - y)), x, y
end

function runProto:planSeal()
  local Se = self.timing.Seal
  local room = self:doorRoom()
  local half = math.min(Se.Size * self.w / 2, room / math.sqrt(2))
  local share = self:doorShare(Se.Time[1])
  local reachC = half * math.sqrt(2)
  -- Its turning takes at most a fifth of what is left, its growth the rest.
  local spin = Se.Spin or 0
  if reachC > EPS then
    local most = 0.2 * share / (2 * math.pi * reachC)
    spin = clamp(spin, -most, most)
  end
  local grow = math.max(soar.PANEL_FADE, soar.SEAL_GROW * span(Se.Time),
    share > 0 and 1.5 * reachC / (0.75 * share) or 0)
  self.seal = { half = half, spin = spin, grow = grow, out = math.max(soar.FADE_TIME, soar.SEAL_OUT * span(Se.Time)) }
end

function runProto:sealAt(t)
  local Se, S = self.timing.Seal, self.seal
  local g = smoothstep(Se.Time[1], Se.Time[1] + S.grow, t)
  local a = math.min(ramp(Se.Time[1], Se.Time[1] + soar.FADE_TIME, t), 1 - ramp(Se.Time[2] - S.out, Se.Time[2], t))
  return S.half * g, a, 2 * math.pi * S.spin * (t - Se.Time[1])
end

function runProto:planBurst()
  local B = self.timing.Burst
  local room = self:doorRoom()
  local h1 = math.min(B.Size[2] * self.s / 2, room)
  local h0 = math.min(B.Size[1] * self.s / 2, h1)
  local share = self:doorShare(B.Time[1])
  local grow = math.max(soar.PANEL_FADE, soar.BURST_GROW * span(B.Time),
    share > 0 and 1.5 * (h1 - h0) * math.sqrt(2) / share or 0)
  self.burst = { h0 = h0, h1 = h1, grow = grow, out = math.max(soar.FADE_TIME, soar.BURST_OUT * span(B.Time)) }
end

function runProto:burstAt(t)
  local B, P = self.timing.Burst, self.burst
  local half = lerp(P.h0, P.h1, smoothstep(B.Time[1], B.Time[1] + P.grow, t))
  local a = math.min(ramp(B.Time[1], B.Time[1] + soar.FADE_TIME, t), 1 - ramp(B.Time[2] - P.out, B.Time[2], t))
  return half, a
end

function runProto:planRays()
  local R = self.timing.Rays
  local dur = span(R.Time)
  local share = self:doorShare(R.Time[1])
  local _, dx0, dy0 = self:doorRoom()
  local W = math.min(R.Width * self.s, 2 * math.max(0, math.min(dx0 - self.xl, self.xr - dx0, dy0 - self.yb,
    self.yt - dy0)))
  local root = R.Root or { 0, 0.5 }
  local L2 = R.Length[2] * self.s
  -- Its spin and flicker take at most a tenth of what is left each.
  local spin = R.Spin or 0
  if L2 > EPS then
    local most = 0.1 * share / (2 * math.pi * L2)
    spin = clamp(spin, -most, most)
  end
  local swing = math.abs(spin) * 2 * math.pi * dur
  self.raysW, self.rayRoot = W, root
  for i = 1, R.Count do
    local r = { i = i, phase = 2 * math.pi * soar.Random(), off = soar.RAY_FAN * ((i - 0.5) / R.Count - 0.5) }
    -- The longest it may be anywhere over its sweep: its tip and its sides inside the body grown by Margin.
    local least = math.huge
    for k = 0, 8 do
      local ang = math.pi / 2 + r.off * lerp(soar.RAY_CLOSED, 1, k / 8) + (spin >= 0 and 1 or -1) * swing * k / 8
      least = math.min(least, self:reach(dx0, dy0, math.cos(ang), math.sin(ang), W / 2))
    end
    local long = 1 - root[1]
    r.L2 = math.min(L2, least * long)
    r.L1 = math.min(R.Length[1] * self.s, r.L2)
    local flick = soar.RAY_FLICKER
    if r.L2 - r.L1 > EPS then
      flick = math.min(flick, 0.1 * share / (math.pi * (r.L2 - r.L1)))
    end
    r.flick = flick
    -- Grown in so its tip (along and across as it fans open) takes at most what is left.
    r.grow = math.max(soar.PANEL_FADE, 0.3 * dur, share > 0 and 1.5 * r.L2 * (1 + 0.7 * math.abs(r.off)) / (0.7 * share)
      or 0)
    r.texture = self:take(LAYERS.ray, "OVERLAY")
    r.color = self:paint(r.texture, R, "ADD")
    table.insert(self.rays, r)
  end
  self.raySpin = spin
  self.rayOut = math.max(soar.FADE_TIME, soar.RAY_OUT * dur)
end

-- rayAt returns a ray's way (radians), its length now and its strength (of its own) at t.
function runProto:rayAt(r, t)
  local R = self.timing.Rays
  local g = smoothstep(R.Time[1], R.Time[1] + r.grow, t)
  local ang = math.pi / 2 + r.off * lerp(soar.RAY_CLOSED, 1, g) + 2 * math.pi * self.raySpin * math.max(0, t - R.Time[1])
  local L = lerp(r.L1, r.L2, 0.5 + 0.5 * math.sin(2 * math.pi * r.flick * t + r.phase)) * g
  local a = math.min(ramp(R.Time[1], R.Time[1] + soar.FADE_TIME, t), 1 - ramp(R.Time[2] - self.rayOut, R.Time[2], t))
  return ang, L, a
end

function runProto:planColumn()
  local C = self.timing.Column
  local _, dx, dy = self:doorRoom()
  local W = math.min(C.Width * self.s, 2 * math.max(0, math.min(dx - self.xl, self.xr - dx)))
  local full = math.max(0, self.bodyTop - dy)
  local share = self:doorShare(C.Time[1])
  self.column = { W = W, full = full, grow = math.max(soar.PANEL_FADE, soar.COLUMN_GROW * span(C.Time),
    share > 0 and 1.5 * full / share or 0), out = math.max(soar.FADE_TIME, soar.COLUMN_OUT * span(C.Time)) }
end

function runProto:columnAt(t)
  local C, P = self.timing.Column, self.column
  local x, y = self:doorAt(t)
  local L = math.max(0, self.bodyTop - y) * smoothstep(C.Time[1], C.Time[1] + P.grow, t)
  local a = math.min(ramp(C.Time[1], C.Time[1] + soar.FADE_TIME, t), 1 - ramp(C.Time[2] - P.out, C.Time[2], t))
  return x, y, L, a
end

-- planRise lays the rising window's cells out, each with its birth (the bottom rows first), its flight and where it is
-- born (the doorway, else along its way where its flight fits TRAVEL_SPEED in its time).
function runProto:planRise(textured)
  local Ri = self.timing.Rise
  local verts, cells, _, rows, cw, ch = self:lattice(Ri.Cell * self.s, soar.MAX_RISE, Ri.Tile and Ri.Tile * self.s)
  local whole = span(Ri.Time)
  local halfDiag = hyp(cw, ch) / 2
  local function need(c, born)
    c.dx, c.dy = self:doorAt(born)
    local dist = hyp(c.mx - c.dx, c.my - c.dy) + (1 - soar.RISE_FROM) * halfDiag
    return self.most > 0 and 1.5 * dist / (0.95 * self.most) or 0
  end
  -- Every cell is home by Time's end (Reveal's start: Check), on any body at any scale (Review A1). Where a far cell
  -- needs longer to fly home within TRAVEL_SPEED than its row's start leaves it, the rows first start closer together,
  -- down to RISE_STAGGER of Stagger (the bottom rows still first); a cell that still cannot fly home in time is born
  -- further along its own way from the doorway toward its place, where the flight left fits (out of the loa light, small
  -- and sun-tinted, fading in there by time).
  local stagger = Ri.Stagger or 0
  local least = soar.RISE_STAGGER * stagger
  for _, c in ipairs(cells) do
    c.v = { verts[c.j - 1][c.i - 1], verts[c.j][c.i - 1], verts[c.j - 1][c.i], verts[c.j][c.i] }
    c.mx = (c.v[1].x + c.v[4].x) / 2
    c.my = (c.v[1].y + c.v[4].y) / 2
    c.row = rows - c.j
    c.area = cw * ch
    c.f = rows > 1 and c.row / (rows - 1) or 0
    local n = need(c, Ri.Time[1] + stagger * c.f)
    if c.f > 0 and n > whole - stagger * c.f then
      stagger = math.max(least, (whole - n) / c.f)
    end
  end
  local dur0 = math.max(whole - stagger, EPS)
  for _, c in ipairs(cells) do
    c.born = Ri.Time[1] + stagger * c.f
    local window = math.max(Ri.Time[2] - c.born, EPS)
    local n = need(c, c.born)
    c.dur = math.max(dur0, math.min(n, window))
    if n > window then
      -- Its middle may go this far in its window (its corners also grow out from it).
      local reach = math.max(0, window * 0.95 * self.most / 1.5 - (1 - soar.RISE_FROM) * halfDiag)
      local far = hyp(c.mx - c.dx, c.my - c.dy)
      if far > reach then
        c.dx, c.dy = c.mx + (c.dx - c.mx) * reach / far, c.my + (c.dy - c.my) * reach / far
      end
    end
  end
  self.stagger = stagger
  self.delay = 0
  if textured then
    self.cells = cells
  end
  return cells
end

function runProto:cellAt(c, t)
  local u = c.dur > 0 and clamp((t - c.born) / c.dur, 0, 1) or 1
  local e = smooth(u)
  local mx, my = lerp(c.dx, c.mx, e), lerp(c.dy, c.my, e)
  local k = soar.RISE_FROM + (1 - soar.RISE_FROM) * e
  local q = {}
  for n, p in ipairs(c.v) do
    q[n] = { x = mx + (p.x - c.mx) * k, y = my + (p.y - c.my) * k, u = p.u, v = p.v }
  end
  local a = t >= c.born and math.min(ramp(c.born, c.born + soar.FADE_TIME, t), self:awayAt(t)) or 0
  return q, e, a, k
end

function runProto:awayAt(t)
  return 1 - ramp(self.away[1], self.away[2], t)
end

-- planOpenTiming lays out what the open's timing hangs on (the pyramid, the shrine, the rise's flights); the panel's
-- Reveal is the data's (every cell home by its start: planRise).
function runProto:planOpenTiming(textured)
  local O = self.timing
  local Py, Sh, Ri = O.Pyramid, O.Shrine, O.Rise
  if Py ~= nil then
    self.away = { O.Away[1], O.Away[2] }
    self:planPyramid()
  end
  if Sh ~= nil and Py ~= nil then
    self:planShrine()
  end
  if Ri ~= nil then
    self:planRise(textured)
  end
  self.reveal = { O.Reveal[1], O.Reveal[2] }
end

function runProto:beginOpen()
  local O = self.timing
  local Py, Se, Bu, Ra, Co, Ri, Mo = O.Pyramid, O.Seal, O.Burst, O.Rays, O.Column, O.Rise, O.Motes
  local Sh = O.Shrine
  local s = self.s
  self:planOpenTiming(true)
  self.clear = math.max(self.clear, self.part)
  self.away = O.Away and { O.Away[1], O.Away[2] } or { math.huge, math.huge }
  if Py ~= nil and Py.Sink == nil then
    self.sink, self.sinkFade = { self.away[1], self.away[2] }, self.away[2] - self.away[1]
  end
  if Py ~= nil or Ri ~= nil then
    self.clear = math.max(self.clear, self.away[2])
  end
  -- The seal, behind everything.
  if Se ~= nil and self.shrineS ~= nil then
    self:planSeal()
    local colors = Se.Colors or {}
    self.seal.outer = self:take(LAYERS.seal)
    self.seal.outerColor = self:paint(self.seal.outer, Se, "BLEND", colors[1], Se.Textures[1])
    self.seal.inner = self:take(LAYERS.sealInner)
    self.seal.innerColor = self:paint(self.seal.inner, Se, "BLEND", colors[2] or colors[1],
      Se.Textures[2] or Se.Textures[1])
    self.clear = math.max(self.clear, Se.Time[2])
  end
  if Ra ~= nil and self.shrineS ~= nil then
    self:planRays()
    self.clear = math.max(self.clear, Ra.Time[2])
  end
  -- The rising window.
  for _, c in ipairs(self.cells) do
    c.texture = self:take(LAYERS.cell)
    c.color = self:paint(c.texture, Ri, "BLEND", nil, nil, "REPEAT", "REPEAT")
    c.tint = { style:RGBA(Ri.Tint or Ri.Color or "White") }
  end
  -- The pyramid: each face over the tiers behind it, their treads under every face.
  for i, b in ipairs(self.tiers) do
    b.tread = self:take(LAYERS.tread)
    b.treadColor = self:paint(b.tread, Py, "BLEND", nil, Py.Top or Py.Texture, "REPEAT", "CLAMP")
    b.face = self:take(LAYERS.face + #self.tiers - i)
    b.color = self:paint(b.face, Py, "BLEND", nil, nil, "REPEAT", "CLAMP")
  end
  if self.shrineS ~= nil then
    self.shrine = { texture = self:take(LAYERS.shrine, "OVERLAY") }
    self.shrine.color = self:paint(self.shrine.texture, Sh, "BLEND")
  end
  if Co ~= nil and self.shrineS ~= nil then
    self:planColumn()
    self.column.texture = self:take(LAYERS.column, "OVERLAY")
    self.column.color = self:paint(self.column.texture, Co, "ADD", nil, nil, "CLAMP", "REPEAT")
    self.clear = math.max(self.clear, Co.Time[2])
  end
  if Bu ~= nil and self.shrineS ~= nil then
    self:planBurst()
    self.burst.texture = self:take(LAYERS.burst, "OVERLAY")
    self.burst.color = self:paint(self.burst.texture, Bu, "ADD")
    self.clear = math.max(self.clear, Bu.Time[2])
  end
  -- The motes, spun up out of the doorway as the light bursts.
  if Mo ~= nil and Bu ~= nil and self.shrineS ~= nil then
    local arts = Mo.Textures or { Mo.Texture }
    local rise = (Mo.Rise or 0) * s
    for i = 1, Mo.Count do
      local born = Bu.Time[1] + soar.MOTE_SPREAD * soar.Random()
      local x, y = self:doorAt(born)
      local v = math.abs(rise) * (0.6 + 0.6 * soar.Random())
      self:makeMote(Mo, "mote", i, born, x, y, (soar.Random() - 0.5) * 2 * soar.MOTE_OUT * v, v, "ADD", LAYERS.mote,
        arts[(i - 1) % #arts + 1], "OVERLAY")
    end
  end
  if Py ~= nil then
    self.clear = math.max(self.clear, self.sink[2])
  end
end

-- sizes returns, for the frame tests, every part that grows: its size now and its full size.
function runProto:sizes(t)
  local out = {}
  if self.phase == "Open" then
    if self.seal and self.seal.outer then
      out.seal = { (self:sealAt(t)), self.seal.half }
    end
    if self.burst and self.burst.texture then
      out.burst = { (self:burstAt(t)), self.burst.h1 }
    end
    for i, r in ipairs(self.rays) do
      local _, L = self:rayAt(r, t)
      out["ray" .. i] = { L, r.L2 }
    end
    if self.column and self.column.texture then
      local _, _, L = self:columnAt(t)
      out.column = { L, self.column.full }
    end
    for i, c in ipairs(self.cells) do
      local _, _, _, k = self:cellAt(c, t)
      out["cell" .. i] = { k, 1 }
    end
  elseif self.flyer ~= nil then
    local k = self:scaleAt(t)
    out.sheet = { k, 1 }
    out.flyer = { k * self.flyer.S, self.flyer.S }
    if self.shadow then
      local _, _, sc = self:shadowAt(t)
      out.shadow = { sc, 1 }
    end
  end
  return out
end

-- trap draws a trapezoid from its bottom (y, bw wide) to its top (y + ht, tw wide) about the body's middle, its art's u
-- where it lies across the body (a repeat every rep), v 0 at its top.
function runProto:trap(t, y, ht, bw, tw, rep)
  local cx = self.cx
  local function at(x, yy, v)
    return { x = x, y = yy, u = rep > EPS and (x - cx) / rep + 0.5 or 0.5, v = v }
  end
  self:quad(t, at(cx - tw / 2, y + ht, 0), at(cx - bw / 2, y, 1), at(cx + tw / 2, y + ht, 0), at(cx + bw / 2, y, 1))
end

function runProto:drawOpen(t)
  local O = self.timing
  -- The seal: two wheels turning opposite ways.
  if self.seal and self.seal.outer then
    local half, a, ang = self:sealAt(t)
    if a <= 0 or half <= EPS then
      self.seal.outer:Hide()
      self.seal.inner:Hide()
    else
      local x, y = self:doorAt(t)
      x, y = self:hold(x, y, half * math.sqrt(2), half * math.sqrt(2))
      self:turned(self.seal.outer, x, y, half, half, ang)
      tint(self.seal.outer, self.seal.outerColor, a)
      self:turned(self.seal.inner, x, y, half, half, -ang)
      tint(self.seal.inner, self.seal.innerColor, a)
    end
  end
  -- The rays, from the doorway.
  if #self.rays > 0 then
    local x, y = self:doorAt(t)
    local W, root = self.raysW, self.rayRoot
    for _, r in ipairs(self.rays) do
      local ang, L, a = self:rayAt(r, t)
      if a <= 0 or L <= EPS or W <= EPS then
        r.texture:Hide()
      else
        local dx, dy = math.cos(ang), math.sin(ang)
        local nx, ny = -dy, dx
        local total = L / (1 - root[1])
        local bx, by = x - dx * root[1] * total, y - dy * root[1] * total
        local ex, ey = bx + dx * total, by + dy * total
        local up, down = root[2] * W, (1 - root[2]) * W
        local q = self:fit({ { x = bx + nx * up, y = by + ny * up, u = 0, v = 0 },
          { x = bx - nx * down, y = by - ny * down, u = 0, v = 1 }, { x = ex + nx * up, y = ey + ny * up, u = 1, v = 0 },
          { x = ex - nx * down, y = ey - ny * down, u = 1, v = 1 } })
        self:quad(r.texture, q[1], q[2], q[3], q[4])
        tint(r.texture, r.color, a)
      end
    end
  end
  -- The rising window.
  for _, c in ipairs(self.cells) do
    local q, e, a = self:cellAt(c, t)
    if a <= 0 then
      c.texture:Hide()
    else
      self:quad(c.texture, q[1], q[2], q[3], q[4])
      local cc, tc = c.color, c.tint
      c.texture:SetVertexColor(lerp(tc[1], cc[1], e), lerp(tc[2], cc[2], e), lerp(tc[3], cc[3], e), cc[4] * a)
    end
  end
  -- The pyramid. A tier further back is never stronger than the one in front of it: each comes in over the same
  -- FADE_TIME no sooner than the one under it (Stagger from 0), and they sink and fade together.
  local front = 1
  for i, b in ipairs(self.tiers) do
    local _, y, a = self:tierAt(i, t)
    front = a
    if a <= 0 then
      b.face:Hide()
      b.tread:Hide()
    else
      self:trap(b.face, y, self.th, b.wb, b.wt, soar.TIER_ASPECT * self.th)
      tint(b.face, b.color, a)
      if self.treadH > EPS then
        self:trap(b.tread, y + self.th, self.treadH, b.wt, b.treadTop, soar.TREAD_ASPECT * self.treadH)
        tint(b.tread, b.treadColor, a)
      else
        b.tread:Hide()
      end
    end
  end
  if self.shrine then
    local left, top, S, a = self:shrineAt(t)
    a = math.min(a, front > 0 and 1 or 0)
    if a <= 0 or S <= EPS then
      self.shrine.texture:Hide()
    else
      self:quad(self.shrine.texture, { x = left, y = top, u = 0, v = 0 }, { x = left, y = top - S, u = 0, v = 1 },
        { x = left + S, y = top, u = 1, v = 0 }, { x = left + S, y = top - S, u = 1, v = 1 })
      tint(self.shrine.texture, self.shrine.color, a)
    end
  end
  -- The column, flowing up from the doorway to the body's top.
  if self.column and self.column.texture then
    local x, y, L, a = self:columnAt(t)
    local W = self.column.W
    if a <= 0 or L <= EPS or W <= EPS then
      self.column.texture:Hide()
    else
      local rep = soar.COLUMN_ASPECT * W
      local v0 = -soar.COLUMN_FLOW * (t - O.Column.Time[1])
      local v1 = v0 + L / rep
      self:quad(self.column.texture, { x = x - W / 2, y = y + L, u = 0, v = v0 }, { x = x - W / 2, y = y, u = 0, v = v1 },
        { x = x + W / 2, y = y + L, u = 1, v = v0 }, { x = x + W / 2, y = y, u = 1, v = v1 })
      tint(self.column.texture, self.column.color, a)
    end
  end
  if self.burst and self.burst.texture then
    local half, a = self:burstAt(t)
    if a <= 0 or half <= EPS then
      self.burst.texture:Hide()
    else
      local x, y = self:doorAt(t)
      x, y = self:hold(x, y, half, half)
      self:turned(self.burst.texture, x, y, half, half, 0)
      tint(self.burst.texture, self.burst.color, a)
    end
  end
  self:drawMotes(t, 1)
end

-- ===== The close =====

-- The pterrordax's canvas round its talons (y up, in its size): its corners UL, LL, UR, LR.
function runProto:flyerCorners()
  local F = self.flyer
  local tx, ty = F.tx, F.ty
  return { { -tx, ty }, { -tx, ty - 1 }, { 1 - tx, ty }, { 1 - tx, ty - 1 } }
end

-- extents returns how far the pterrordax (of size 1) turned by ang reaches up, down and to either side of its talons.
function runProto:extents(ang)
  local c, s = math.cos(ang), math.sin(ang)
  local up, down, left, right = -math.huge, -math.huge, -math.huge, -math.huge
  for _, p in ipairs(self:flyerCorners()) do
    local x, y = p[1] * c - p[2] * s, p[1] * s + p[2] * c
    up, down, left, right = math.max(up, y), math.max(down, -y), math.max(left, -x), math.max(right, x)
  end
  return up, down, left, right
end

-- pitchAt returns how far the pterrordax's nose is up (radians) at t: down in the dive, up in the flare, then climbing.
function runProto:pitchAt(t)
  local F = self.flyer
  local p = -soar.DIVE_PITCH + (soar.DIVE_PITCH + soar.FLARE_PITCH) * smoothstep(F.flare, F.grab, t)
    - (soar.FLARE_PITCH - soar.CLIMB_PITCH) * smoothstep(F.grab, F.grab + soar.CLIMB_IN, t)
  return p * F.pitchScale
end

-- angleAt returns how far the pterrordax is turned at t (radians, unmirrored): its nose up in its way of travel.
function runProto:angleAt(t)
  return self.flyer.dir * self:pitchAt(t)
end

-- scaleAt returns the carried group's scale at t: 1 to the grab, then receding as one over its distance (perspective),
-- the distance growing by smoothstep from 1 to 1 / Recede.
function runProto:scaleAt(t)
  local F = self.flyer
  return 1 / (1 + (1 / F.recede - 1) * smoothstep(F.grab, F.grab + F.recedeT, t))
end

-- swingAt returns the sheet's swing (radians) at t and the most it may swing then.
function runProto:swingAt(t, k)
  local F = self.flyer
  if t <= F.grab or F.sway <= 0 then
    return 0, 0
  end
  local room = 0.5 * math.max(0, math.min(self.cx - self.xl, self.xr - self.cx) - self.w * k / 2)
  local m = math.min(1, room / math.max(self.h * k * math.sin(F.sway), EPS))
  local tau = t - F.grab
  local most = F.sway * m
  return -F.dir * most * math.sin(2 * math.pi * soar.SWING_RATE * tau) * math.exp(-soar.SWING_DAMP * tau), most
end

-- carryAt returns the talons at t from the grab on (unmirrored).
function runProto:carryAt(t)
  local F = self.flyer
  local Tc = F.away - F.grab
  local u = Tc > 0 and clamp((t - F.grab) / Tc, 0, 1) or 1
  local k = self:scaleAt(t)
  local up, _, left, right = self:extents(self:angleAt(t))
  -- Up into the room over the grip that the pterrordax leaves at its scale; along its way into the room on that side.
  local Y = 0.95 * math.max(0, self.yt - F.gy - up * F.S * k)
  local _, most = self:swingAt(t, k)
  local side = math.max(self.w * k / 2, math.max(left, right) * F.S * k)
  local ahead = F.dir < 0 and self.cx - self.xl or self.xr - self.cx
  local X = 0.9 * math.max(0, ahead - side - self.h * k * math.sin(most) - F.ripple * k)
  -- Climbing as it recedes (far things rise toward the horizon as they go), eased out; bending its way, eased in.
  local far = F.kEnd < 1 - EPS and (1 - k) / (1 - F.kEnd) or u
  local c = 0.5 * (1 - (1 - u) * (1 - u)) + 0.5 * far
  local c2 = 0.3 * u + 0.7 * smooth(u)
  return self.cx + F.dir * c2 * X, F.gy + c * Y, k
end

-- hermite returns a cubic from p0 to p1 (tangents m0, m1 per its whole way) u of the way, and its rate per u.
local function hermite(p0, p1, m0, m1, u)
  local u2, u3 = u * u, u * u * u
  local v = (2 * u3 - 3 * u2 + 1) * p0 + (u3 - 2 * u2 + u) * m0 + (-2 * u3 + 3 * u2) * p1 + (u3 - u2) * m1
  local d = (6 * u2 - 6 * u) * p0 + (3 * u2 - 4 * u + 1) * m0 + (-6 * u2 + 6 * u) * p1 + (3 * u2 - 2 * u) * m1
  return v, d
end

-- diveAt returns the dive's talons u of the way through it and their rate per u: a cubic across from the corner to the
-- grab (in fast, out at the carry's first pace), and down: a cubic from the corner's height to the grab's (setting off
-- level, out at the carry's pace) less the dip, 16 u^2 (1 - u)^2 of it (deepest half way, level at both ends).
local function diveAt(D, u)
  local x, dx = hermite(D.x0, D.x1, D.mx0, D.mx1, u)
  local y, dy = hermite(D.y0, D.y1, 0, D.my1, u)
  local g = 16 * u * u * (1 - u) * (1 - u)
  local dg = 32 * u * (1 - u) * (1 - 2 * u)
  return x, y - D.dip * g, dx, dy - D.dip * dg
end

-- talonsAt returns where the pterrordax's talons are at t (unmirrored).
function runProto:talonsAt(t)
  local F = self.flyer
  if t >= F.grab then
    local x, y = self:carryAt(math.min(t, F.away))
    return x, y
  end
  local x, y = diveAt(F.dive, clamp((t - F.swoop) / math.max(F.grab - F.swoop, EPS), 0, 1))
  return x, y
end

-- planDive lays the dive out: from the From corner just inside the body grown by Margin to the body's top middle, its
-- end moving as the carry sets off; drawn in toward the grab where its way would pass DIVE_SHARE of TRAVEL_SPEED.
function runProto:planDive()
  local F = self.flyer
  local Dt = math.max(F.grab - F.swoop, EPS)
  -- The carry's first moment: the talons' way as they set off.
  local e = 1e-4
  local x1, y1 = self.cx, F.gy
  local xa, ya = self:carryAt(F.grab + e)
  local vx, vy = (xa - x1) / e, (ya - y1) / e
  local up, down, left, right = self:extents(F.dir * -soar.DIVE_PITCH * F.pitchScale)
  local x0 = F.dir < 0 and self.xr - right * F.S or self.xl + left * F.S
  local y0 = self.yt - up * F.S
  -- Deepest half way, where it is lowest: its art below its talons above the body grown by Margin.
  local dip = clamp(soar.DIP * self.h, 0, math.max(0, (y0 + y1) / 2 - self.yb - down * F.S))
  local D
  for _ = 1, 24 do
    D = { x0 = x0, y0 = y0, x1 = x1, y1 = y1, mx0 = 1.2 * (x1 - x0), mx1 = vx * Dt, my1 = vy * Dt, dip = dip }
    local fastest = 0
    for n = 0, 32 do
      local _, _, dx, dy = diveAt(D, n / 32)
      fastest = math.max(fastest, hyp(dx, dy) / Dt)
    end
    if fastest <= soar.DIVE_SHARE * self.most then
      break
    end
    local f = 0.85 * soar.DIVE_SHARE * self.most / fastest
    x0, y0, dip = x1 + (x0 - x1) * f, y1 + (y0 - y1) * f, dip * f
  end
  F.dive = D
end

-- flyerQuad returns the pterrordax's corners at t (unmirrored), carrying its frame's art, facing its way.
function runProto:flyerQuad(t)
  local F = self.flyer
  local x, y = self:talonsAt(t)
  local k = self:scaleAt(t)
  local ang = self:angleAt(t)
  local c, s = math.cos(ang), math.sin(ang)
  local frame = self:frameAt(t)
  local u0, u1 = (frame - 1) / F.frames, frame / F.frames
  if F.dir < 0 then u0, u1 = u1, u0 end
  local uv = { { u0, 0 }, { u0, 1 }, { u1, 0 }, { u1, 1 } }
  local q = {}
  for n, p in ipairs(self:flyerCorners()) do
    local px, py = p[1] * F.S * k, p[2] * F.S * k
    q[n] = { x = x + px * c - py * s, y = y + px * s + py * c, u = uv[n][1], v = uv[n][2] }
  end
  return q
end

-- frameAt returns the pterrordax's frame at t: its level frame down the dive, then beating FrameRate a second from it.
function runProto:frameAt(t)
  local F = self.flyer
  local glide = math.min(soar.GLIDE_FRAME, F.frames)
  if t < F.flare then
    return glide
  end
  return (math.floor((t - F.flare) * F.rate) + glide - 1) % F.frames + 1
end

-- sheetAt returns every vertex of the sheet at t (unmirrored), [row][column] = { x, y, u, v }.
function runProto:sheetAt(t)
  local F, sh = self.flyer, self.sheet
  local out = {}
  if t < F.grab then
    for j = 0, sh.rows do
      out[j] = {}
      for i = 0, sh.cols do
        local p = sh.verts[j][i]
        out[j][i] = { x = p.x, y = p.y, u = p.u, v = p.v }
      end
    end
    return out
  end
  local tx, ty, k = self:carryAt(math.min(t, F.away))
  local tau = t - F.grab
  local theta = self:swingAt(math.min(t, F.away), k)
  local c, s = math.cos(theta), math.sin(theta)
  local A = F.ripple * smoothstep(F.grab, F.grab + soar.RIPPLE_IN, t)
  local tilt = F.tilt * smoothstep(F.grab, F.away, t)
  local w = 2 * math.pi * soar.RIPPLE_RATE * tau
  for j = 0, sh.rows do
    out[j] = {}
    for i = 0, sh.cols do
      local p = sh.verts[j][i]
      -- About the grip (the top middle, lowered where the screen leaves no room over the body): foreshortened from the
      -- top, rippling below the grip only (what is above it held stiff by the talons).
      local xl, yl = p.x - self.cx, p.y - F.gy
      local depth = self.h > 0 and (self.bodyTop - p.y) / self.h or 0
      local rd = self.h > 0 and math.max(0, -yl / self.h) or 0
      local lx = xl * (1 - tilt * depth) + A * rd * math.sin(2 * math.pi * depth - w)
      local ly = yl + 0.25 * A * rd * math.sin(2 * math.pi * (self.w > 0 and xl / self.w or 0) - w + 1)
      out[j][i] = { x = tx + (lx * c - ly * s) * k, y = ty + (lx * s + ly * c) * k, u = p.u, v = p.v }
    end
  end
  return out
end

function runProto:shadowAt(t)
  local Sd, P = self.timing.Shadow, self.shadow
  local e = smoothstep(Sd.Time[1], Sd.Time[2], t)
  local x, y = lerp(P.x0, P.x1, e), lerp(P.y0, P.y1, e)
  local sc = soar.SHADOW_FROM + (1 - soar.SHADOW_FROM) * e
  local a = math.min(ramp(Sd.Time[1], Sd.Time[1] + P.inT, t), 1 - ramp(Sd.Time[2] - P.outT, Sd.Time[2], t))
  return x, y, sc, a
end

-- gustAt returns a streak's head at t (unmirrored) and its strength (of its own).
function runProto:gustAt(g, t)
  local FT = soar.FADE_TIME
  local tau = clamp(t, g.born, g.stop) - g.born
  local k = g.life > 0 and drift(tau / g.life) * g.life or 0
  local a = 0
  if t >= g.born and t < g.stop then
    a = math.min(ramp(g.born, g.born + FT, t), 1 - ramp(g.stop - FT, g.stop, t))
  end
  return g.x0 + g.vx * k, g.y0 + g.vy * k, a
end

-- flyerPoint returns a point of the pterrordax's canvas (across, down) at t (unmirrored).
function runProto:flyerPoint(t, cu, cv)
  local q = self:flyerQuad(t)
  local F = self.flyer
  -- Its art faces its way: a canvas point across is mirrored when it flies to the left.
  local fu = F.dir < 0 and 1 - cu or cu
  local top = { x = lerp(q[1].x, q[3].x, fu), y = lerp(q[1].y, q[3].y, fu) }
  local bot = { x = lerp(q[2].x, q[4].x, fu), y = lerp(q[2].y, q[4].y, fu) }
  return lerp(top.x, bot.x, cv), lerp(top.y, bot.y, cv)
end

function runProto:beginClose()
  local C = self.timing
  local Sd, Fl, Sht, Gu, Lv = C.Shadow, C.Flyer, C.Sheet, C.Gust, C.Leaves
  if Fl == nil or Sht == nil then
    return
  end
  local s, FT = self.s, soar.FADE_TIME
  local talons = Fl.Talons or { 0.5, 0.86 }
  local F = { swoop = Fl.Time[1], grab = Fl.Time[2], away = Fl.Time[3], dir = Fl.From == "TOPINNER" and 1 or -1,
    frames = Fl.Frames or 4, rate = Fl.FrameRate, pitchScale = 1, ty = talons[2], recede = Sht.Recede or 0.3,
    tilt = Sht.Tilt or 0 }
  -- Its art faces right: flying left, it is drawn flipped, its talons' place across with it.
  F.tx = F.dir < 0 and 1 - talons[1] or talons[1]
  F.flare = F.grab - soar.FLARE * (F.grab - F.swoop)
  self.flyer = F
  -- Its size: its art above its talons fits the Margin over the body's top (with FLYER_ROOM to spare) at every pitch it
  -- has over the grab and the climb, and the room.
  local reachUp = 0
  for n = 0, 8 do
    local p = soar.FLARE_PITCH + (soar.CLIMB_PITCH - soar.FLARE_PITCH) * n / 8
    reachUp = math.max(reachUp, (self:extents(F.dir * p)))
  end
  -- Its talons grip the sheet's top middle. Where the room over the body (the Margin, on the screen) holds its art over
  -- them (with FLYER_ROOM to spare) at less than GRIP_SIZE of its size, it is that size and the grip is lowered down the
  -- sheet (at most GRIP_MOST of the body's height) until it fits.
  local over = self.yt - self.bodyTop
  local size = math.min(Fl.Size * s, self.room)
  local free = reachUp > 0 and soar.FLYER_ROOM * over / reachUp or 0
  local lowered = reachUp > 0 and (soar.FLYER_ROOM * over + soar.GRIP_MOST * self.h) / reachUp or 0
  F.S = math.min(size, math.max(free, math.min(soar.GRIP_SIZE * size, lowered)))
  F.grip = clamp(reachUp * F.S / soar.FLYER_ROOM - over, 0, soar.GRIP_MOST * self.h / soar.FLYER_ROOM)
  F.gy = self.bodyTop - F.grip
  -- Turned no faster than PITCH_SHARE of TRAVEL_SPEED at its far corner.
  local flareT = math.max(F.grab - F.flare, EPS)
  local turn = 1.5 * (soar.DIVE_PITCH + soar.FLARE_PITCH) / flareT * F.S * 1.2
  if turn > soar.PITCH_SHARE * self.most then
    F.pitchScale = soar.PITCH_SHARE * self.most / turn
  end
  -- The recede: its far corner no faster than RECEDE_SHARE of TRAVEL_SPEED (drawn out where faster).
  local ext = hyp(self.w / 2, self.h) + F.S
  local steep = 0
  for n = 0, 32 do
    local u = n / 32
    steep = math.max(steep, (1 / F.recede - 1) * 6 * u * (1 - u) / (1 + (1 / F.recede - 1) * smooth(u)) ^ 2)
  end
  F.recedeT = math.max(F.away - F.grab, self.most > 0 and steep * ext / (soar.RECEDE_SHARE * self.most) or 0)
  F.kEnd = self:scaleAt(F.away)
  -- The swing and the ripple: their corners no faster than their shares of TRAVEL_SPEED.
  local swingRate = 2 * math.pi * soar.SWING_RATE
  F.sway = math.min(Sht.Sway or 0, self.h > 0 and soar.SWING_SHARE * self.most / (self.h * (swingRate
    + soar.SWING_DAMP)) or 0)
  F.ripple = math.min(soar.RIPPLE * math.min(self.w, self.h),
    soar.RIPPLE_SHARE * self.most / (2 * math.pi * soar.RIPPLE_RATE + 1 / soar.RIPPLE_IN))
  local fadeT = math.max(FT, soar.CARRY_FADE * (F.away - F.grab))
  self.carryFade = { F.away - fadeT, F.away }
  self:planDive()
  self.clear = math.max(self.clear, F.away)
  -- The sheet: the body's art on shared vertices.
  local verts, cells, cols, rows = self:lattice(Sht.Cell * s, soar.MAX_SHEET, Sht.Tile and Sht.Tile * s)
  self.sheet = { verts = verts, cells = cells, cols = cols, rows = rows }
  for _, c in ipairs(cells) do
    c.texture = self:take(LAYERS.sheet)
    c.color = self:paint(c.texture, Sht, "BLEND", nil, nil, "REPEAT", "REPEAT")
  end
  -- The shadow, swept from the From side's upper body toward the top middle.
  if Sd ~= nil then
    local W = math.min(Sd.Size * s, 0.9 * self.room)
    local P = { W = W, H = W / 2, inT = math.max(FT, soar.SHADOW_IN * span(Sd.Time)),
      outT = math.max(FT, soar.SHADOW_OUT * span(Sd.Time)) }
    P.x1, P.y1 = self.cx, self.bodyTop - 0.15 * self.h
    -- From off the body on the From side where the room goes past it, onto the stone.
    P.x0, P.y0 = self.cx - F.dir * (self.w / 2 + soar.SHADOW_SWEEP * W), self.bodyTop - 0.4 * self.h
    local d = hyp(P.x1 - P.x0, P.y1 - P.y0)
    local most = 0.6 * self.most * span(Sd.Time) / 1.5
    if d > most then
      P.x0, P.y0 = P.x1 + (P.x0 - P.x1) * most / d, P.y1 + (P.y0 - P.y1) * most / d
    end
    P.texture = self:take(LAYERS.shadow)
    P.color = self:paint(P.texture, Sd, "BLEND")
    self.shadow = P
    self.clear = math.max(self.clear, Sd.Time[2])
  end
  -- The gust: streaks off the wing tips, blown back and down.
  if Gu ~= nil then
    for i = 1, Gu.Count do
      local born = Gu.Time[1] + span(Gu.Time) * (i - 0.5) / Gu.Count
      local x, y = self:flyerPoint(born, i % 2 == 0 and 0.15 or 0.85, 0.45)
      local L = math.min(Gu.Length * s * self:scaleAt(born), 0.45 * self.room)
      local life = math.max(soar.GUST_LIFE, 2 * FT)
      local v = math.min(soar.GUST_SPEED * s, 0.4 * self.most)
      local g = { born = born, life = life, L = L }
      g.x0, g.y0, g.vx, g.vy, g.stop = self:throw(x, y, -F.dir * v * 0.94, -v * 0.34, life, L, born)
      g.texture = self:take(LAYERS.gust)
      g.color = self:paint(g.texture, Gu, "ADD")
      table.insert(self.gusts, g)
      self.clear = math.max(self.clear, g.stop)
    end
  end
  -- The leaves: shaken loose along the sheet's top from the grab, whirled back.
  if Lv ~= nil then
    local arts = Lv.Textures or { Lv.Texture }
    for i = 1, Lv.Count do
      local born = F.grab + soar.LEAF_SPREAD * soar.Random()
      local x, y, k = self:carryAt(math.min(born, F.away))
      x = x + (2 * soar.Random() - 1) * 0.5 * self.w * k
      y = y - 0.1 * self.h * k * soar.Random()
      local kick = soar.LEAF_KICK * s
      self:makeMote(Lv, "leaf", i, born, x, y, -F.dir * kick * (0.3 + 0.7 * soar.Random()),
        kick * (soar.Random() - 0.6), "BLEND", LAYERS.leaf, arts[(i - 1) % #arts + 1])
    end
  end
  -- The pterrordax, over all.
  F.texture = self:take(LAYERS.flyer)
  F.color = self:paint(F.texture, Fl, "BLEND")
end

-- carryFadeAt returns the carried group's strength (of its own) at t: whole, then fading evenly by its way's end.
function runProto:carryFadeAt(t)
  return 1 - ramp(self.carryFade[1], self.carryFade[2], t)
end

function runProto:drawClose(t)
  local F = self.flyer
  if F == nil then
    return
  end
  local strength = self.strength
  local Sht = self.timing.Sheet
  local group = self:carryFadeAt(t)
  -- The sheet and the pterrordax, held inside the body grown by Margin as one (the talons stay on the sheet).
  local verts = self:sheetAt(t)
  local fq = F.S > EPS and self:flyerQuad(t) or nil
  if t >= F.grab then
    local pts = {}
    for j = 0, self.sheet.rows do
      for i = 0, self.sheet.cols do
        table.insert(pts, verts[j][i])
      end
    end
    if fq then
      for _, p in ipairs(fq) do table.insert(pts, p) end
    end
    self:fit(pts)
  elseif fq then
    self:fit(fq)
  end
  local sa = math.min(ramp(Sht.In[1], Sht.In[2], t), group)
  for _, c in ipairs(self.sheet.cells) do
    if sa <= 0 then
      c.texture:Hide()
    else
      local a, b = verts[c.j - 1][c.i - 1], verts[c.j][c.i - 1]
      local cc, d = verts[c.j - 1][c.i], verts[c.j][c.i]
      self:quad(c.texture, a, b, cc, d)
      tint(c.texture, c.color, sa * strength)
    end
  end
  -- The shadow, over the sheet.
  if self.shadow then
    local P = self.shadow
    local x, y, sc, a = self:shadowAt(t)
    if a <= 0 or P.W <= EPS then
      P.texture:Hide()
    else
      local hx, hy = P.W * sc / 2, P.H * sc / 2
      x, y = self:hold(x, y, hx, hy)
      local u0, u1 = 0, 1
      if F.dir < 0 then u0, u1 = 1, 0 end
      self:turned(P.texture, x, y, hx, hy, 0, u0, u1)
      tint(P.texture, P.color, a * strength)
    end
  end
  -- The streaks, head first along their way.
  for _, g in ipairs(self.gusts) do
    local x, y, a = self:gustAt(g, t)
    if a <= 0 or g.L <= EPS then
      g.texture:Hide()
    else
      local v = hyp(g.vx, g.vy)
      local dx, dy = -F.dir, 0
      if v > EPS then dx, dy = g.vx / v, g.vy / v end
      local mx, my = self:hold(x - dx * g.L / 2, y - dy * g.L / 2, g.L / 2, g.L / 2)
      self:turned(g.texture, mx, my, g.L / 2, g.L / 16, math.atan2(dy, dx))
      tint(g.texture, g.color, a * strength)
    end
  end
  self:drawMotes(t, strength)
  -- The pterrordax.
  local fa = math.min(ramp(F.swoop, F.swoop + soar.FADE_TIME, t), group)
  if fq == nil or fa <= 0 then
    F.texture:Hide()
  else
    self:quad(F.texture, fq[1], fq[2], fq[3], fq[4])
    tint(F.texture, F.color, fa * strength)
  end
end

-- bound returns when the run's last part will have gone at the latest, from its body and numbers alone (nothing taken;
-- closed form but for the rise's flights, laid out without art).
function runProto:bound()
  local O, FT = self.timing, soar.FADE_TIME
  local last = self.part
  local function at(t)
    last = math.max(last, t)
  end
  if self.phase == "Open" then
    local Py, Se, Bu, Ra, Co, Ri, Mo = O.Pyramid, O.Seal, O.Burst, O.Rays, O.Column, O.Rise, O.Motes
    self:planOpenTiming(false)
    if Py ~= nil and Py.Sink then at(Py.Sink[2]) end
    if (Py ~= nil or Ri ~= nil) and O.Away ~= nil then
      at(O.Away[2])
    end
    for _, n in pairs({ Se or false, Ra or false, Co or false, Bu or false }) do
      if n then at(n.Time[2]) end
    end
    if Mo ~= nil and Bu ~= nil then
      at(Bu.Time[1] + soar.MOTE_SPREAD + lifeMost(Mo.Life))
    end
    return last
  end
  local Sd, Fl, Gu, Lv = O.Shadow, O.Flyer, O.Gust, O.Leaves
  if Fl == nil or O.Sheet == nil then
    return last
  end
  at(Fl.Time[3])
  if Sd ~= nil then at(Sd.Time[2]) end
  if Gu ~= nil then at(Gu.Time[2] + math.max(soar.GUST_LIFE, 2 * FT)) end
  if Lv ~= nil then at(Fl.Time[2] + soar.LEAF_SPREAD + lifeMost(Lv.Life)) end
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
  soar.living[self] = true
  local driver = soar:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      soar:Step(elapsed)
    end)
  end
end

function soar:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

soar.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = soar.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function soar:Step(elapsed)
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
  soar.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(soar.pool, t)
  end
  self.tiers, self.cells, self.rays, self.motes, self.gusts, self.taken = {}, {}, {}, {}, {}, {}
  self.seal, self.burst, self.column, self.shrine, self.shadow = nil, nil, nil, nil, nil
  if self.flyer then
    self.flyer.texture = nil
  end
  self.own = {}
end

soar:Init()
