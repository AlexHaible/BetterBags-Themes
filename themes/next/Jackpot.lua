local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no jackpot then, and HeraldHooks, finding no engine, leaves every panel
-- alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Jackpot opens a Next panel as a chrome-and-gold one-armed bandit drops in over the body's middle, its lever yanked,
-- its reels spinning and stopping one by one on the gold coin, and the jackpot paying the bag out of its tray in a
-- fountain of flipping coins; and closes it as a sputtering goblin rocket streaks in from the outer top corner and blows
-- the bag apart, gold coins raining down after and settling in a little heap (Panel.Jackpot; the Races - Goblin theme).
-- The sibling of Herald.lua ... Hex.lua: the same contract, driven by HeraldHooks, the same means (pooled 1 x 1 quads on
-- its own layer, DIALOG level 49, over every panel, their corners moved with SetVertexOffset; the calls Hex makes:
-- style:TexturePath and style:RGBA (BetterBags next/style.lua), SetTexture with both wrap modes (CLAMP and REPEAT, the
-- client's WRAPMODE values, Blizzard_SharedXML/UI.xsd; Herald.lua's roll repeats down its art the same way),
-- SetBlendMode, SetVertexColor, SetVertexOffset, SetTexCoord's eight numbers, SetDrawLayer, SetSnapToPixelGrid and
-- SetTexelSnappingBias; the body's rect only through panel:BodyRect(), its side through panel.side). It uses no
-- gradient: nothing is cut, every moving thing's path ends where it would leave the body grown by Margin.
--
-- Art is drawn for a panel on the right of the screen (the backpack: its inner side on the left, the lever and the
-- rocket's corner on the outer side, the right); on a panel on the left of the screen everything is mirrored about the
-- middle of the body, the art of what tiles the body kept the right way round.
-- The body's art tiles from where the panel's own fill starts (its top left, panel:FillRect(): past a docked body's
-- screen edge), else the body's, as the fill tiles it, so the pieces hand over to the panel with no jump on the bank.
--
-- Every fade is by time (at least FADE_TIME, over several frames at 30 a second: the Tauren reviews), never from nothing
-- to full in a frame; where two fades meet the gentler is taken (their least), never their product. Everything
-- travelling (the payout's corners, a coin, the rocket, a piece of debris, a raindrop) is bounded in its whole speed,
-- across and down together, by TRAVEL_SPEED (scaled): the payout and the rocket are drawn out when they would be faster
-- (and everything after the rocket with it), the others thrown slower. Nothing is cut at the body grown by Margin: a
-- coin's or a piece's path ends where it would leave it, and it fades evenly by time over FADE_TIME before then (the
-- Troll frog's rule). A body of nothing draws nothing out of it and divides by nothing.
--
-- Opening (Unfold):
--   The cabinet (Cabinet): Texture (the machine's front on a square canvas, its reel windows holes), Bulbs and BulbsB
--     (its marquee bulbs' glow, two layers on the same canvas, ADD, in BulbColor), Size wide, at most MaxShare
--     (CABINET_SHARE unset) of the body's least side, and no larger than keeps it, its lever at every angle it swings to,
--     squashed, shaken and hopping, inside the body grown by Margin, and centered, its lever upright, on the body's
--     middle. Each squash a sin^2 pulse BUMP of its window long.
--     Over In it drops in from DROP of its size above (faster and faster, stretched), lands with a squash (SQUASH), bounces
--     BOUNCE_UP of the drop and lands again, fading in by time over FADE_TIME; its bulbs light from LIT_AT of In over
--     FADE_TIME and chase: the two layers crossfade (each LOW to full on a sine, the other the other way), CHASE_IDLE
--     times a second, CHASE_FAST at the jackpot (the rate eased over FADE_TIME, the sine's phase continuous). Over Out it
--     shrinks to OUT_SHRINK about its middle and fades, behind the bag.
--   The lever (Lever): Texture (the arm upright, its hub at Hub of its canvas, LEVER_HUB unset, its canvas LEVER_ASPECT as
--     wide as tall), Tall of the cabinet's height (LEVER_TALL unset), turning about the cabinet's Pivot: over YANK of
--     Time yanked Swing degrees down toward the outer side (smoothstep), then springing back with a wobble past upright,
--     (1 - v)^2 cos(WOBBLE_TURNS pi v), at rest by Time's end. Drawn under the cabinet.
--   The reels (Reels): one for each of Stops, side by side across the cabinet's Window, Gap apart; each a strip of
--     Symbols square symbols top to bottom (Texture, and Blur, the strip smeared), drawn under the cabinet in a rect
--     REEL_PAD round its window (the bezel hides the crop), the strip scrolling by its texture coordinates (loaded with
--     REPEAT down it, so its wrap is no seam and no jump), following every move of the cabinet. From Time's start each
--     spins Speed symbols a second (the symbols going down); BRAKE before its stop it brakes evenly to a stop at its
--     stop, Bounce of a symbol past the jackpot symbol (Jackpot, the first is the strip's top), and settles back onto it
--     over SETTLE (smoothstep); the cabinet jolts (a clunk: CLUNK units across and half that down, dying over
--     CLUNK_TIME). The blurred strip is drawn over the crisp one from Time's start (in over FADE_TIME) until the brake,
--     then out over FADE_TIME.
--   The jackpot (Jackpot): from Time's start a glow (Flash, ADD, in Color) bursts in the windows, in over FADE_TIME, held,
--     out over FADE_TIME from Time's end; the bulbs chase fast; the cabinet shakes (Shake units across, SHAKE_RATE times
--     a second, by the glow's strength) and hops twice for joy (Hop of its height, |sin|, a squash at each landing).
--     Glints (Glint, ADD, in GlintColor; Glints of them, none unset, GlintSize across) twinkle in the windows and on the coins, each
--     GLINT_LIFE, in and out over FADE_TIME, never stronger than the coin or the cabinet it lies on.
--   The coins (Coins): Count born over COIN_BURST from the jackpot's start (no later than FADE_TIME before the cabinet is
--     gone), each from a place in the cabinet's Tray, flying up and out (COIN_FAN either way of upright) at Speed, falling
--     under Gravity, flipping through the Frames poses of its sheet Spin times a second (never turned in its plane: that
--     would turn the light), living Life; its path ends where it would leave the body grown by Margin (thrown slower
--     where that would come within 2 FADE_TIME), in over FADE_TIME, out over the FADE_TIME before its end. They fly on
--     into the linger, over the bag.
--   The payout (Payout): the bag's own art (Texture, where it lies at rest, Tile: the body art's file size, as the
--     panel's fill tiles it) as one quad grows from a rect PAY_FROM of the cabinet's size at its tray (the body's shape) to
--     the body's rect: across over PAY_RISE of Time to Overshoot past (a share of its growth, held to Margin), then
--     settling back (smoothstep each), down PAY_LAG behind. Drawn over the cabinet; in over FADE_TIME, out over Away (at
--     least FADE_TIME: the panel's title and buttons come out from under it; it may run past BUDGET, lingering).
--   The panel shows under the bag over Reveal.
--
-- Closing (Raise; the panel fades over Vanish and hides at Hide):
--   The body (Body): its own art (Tile) over In (linear, at least FADE_TIME: it covers the panel's items), where it lies,
--     as a lattice of cells about Cell across (at most MAX_CELLS, larger when needed; one for a body of nothing), their
--     inner corners moved up to Jitter of a cell (those on an edge only along it), so they tile the body exactly.
--   The rocket (Rocket): Texture (a goblin rocket facing left on a canvas ROCKET_ASPECT as tall as wide, its nose at Nose
--     across it, its tail at Tail, its axis across its middle), Size long, at most MaxShare (ROCKET_SHARE unset) of the
--     body's least side and no longer than keeps it, its flame at its longest, wobbling, inside the body grown by Margin
--     as it hits. Over Time it flies from the body's outer top corner (held in by its size) to hit the body's middle with
--     its nose: sputtering (its progress tau - SPUTTER sin(2 pi SPUTTERS tau) / (2 pi SPUTTERS): it stalls and surges),
--     wobbling Wobble units across its way WOBBLES times and tilting with it, both dying away by the hit; in by time
--     over FADE_TIME; drawn out when it would go faster than TRAVEL_SPEED, and the blast, debris, rain and smoke with it.
--     Its flame (Flame, ADD, in FlameColor, pointing out of its tail) flickers in strength and grows and shrinks in
--     length with its thrust. It sits where it hit and fades over FADE_TIME into the blast.
--   The blast (Blast): from the hit, a flash (Flash, ADD, in Color) swelling to FLASH_SHARE of the ring's reach and a
--     shock ring (Ring, ADD, in RingColor) racing out from RING_FROM to Size of the body's half diagonal (held to the body
--     grown by Margin), each in over FADE_TIME and out over the rest of Time (at least FADE_TIME). The cells tremble
--     Shake units as the rocket nears (over RUMBLE before the hit, still again as it hits).
--   The debris (Debris): every cell is flung out from the middle, the nearest first (RING_LAG later at the farthest), at
--     Fly (faster nearer the middle; DEBRIS_UP of it up), turning Spin degrees a second (either way), falling under
--     Gravity, shrinking to DEBRIS_SHRINK over its Life. Its path ends where any corner would leave the body grown by
--     Margin (the Troll frog's rule), and it fades evenly over the FADE_TIME before; where that would come within 2
--     FADE_TIME (a cell on the body's edge at a small Margin), its throw, fall and turn are slowed together until it
--     does not (at none it only shrinks where it lay).
--   The rain (Rain): Count coins born over Time (after the blast's start), from the top of the body grown by Margin, in
--     over FADE_TIME, falling under Gravity, flipping through Frames Spin times a second; each lands on the body's bottom
--     line (or on the coins that landed before it there: a little heap, HEAP of a coin up for each, at most HEAP_MOST of
--     the body's height), bounces Bounce of its speed up (never above where it fell from), RAIN_BOUNCES times at most, settles face up, a glint (Glint,
--     ADD, in GlintColor, never stronger than its coin) twinkling as it lands, and after Settle fades over FADE_TIME. A coin
--     lands on every coin under it, bouncing or not, its fall started later until none of them is in the air; one landing
--     on coins does not bounce; one whose spot is at HEAP_MOST falls instead at the nearest spot where it rests lower; a
--     coin under others fades no sooner than they do.
--   The smoke (Smoke): a third of Count puffs behind the rocket as it flies, the rest black fumes billowing from the hit
--     over FUME_SPREAD; each living Life, swelling to Growth, rising Rise, drifting Drift out its own way, turning, in
--     over FADE_TIME and out over the last half of its life, kept in the body grown by Margin by its size.
--
-- A run keeps the theme's spec, its art and its colors as it began; the close draws at the panel's strength as it began.
-- ClearTime(phase, panel) is an upper bound on when the phase's last part has gone for that panel's body (see it below);
-- a run lingers until its own clear time (run.clear), which also covers whatever a speed bound drew out.
local jackpot = {}
ns.Jackpot = jackpot
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, jackpot)

jackpot.Random = math.random
jackpot.BUDGET = 0.95
-- A window a part lights or moves over is at least this long (shorter, it went from nothing to full in one frame).
jackpot.MIN_SPAN = 0.03
-- Every fade by time takes at least this long: linear, under 0.3 of a part's strength a frame at 30 frames a second.
jackpot.FADE_TIME = 0.12
-- The panel's own alpha (Draw's return, which HeraldHooks gives the panel: its tabs and feather have nothing else over
-- them) comes and goes by smoothstep over Reveal and Vanish, at least this long: smoothstep's steepest is 1.5 a span,
-- so at 30 frames a second a step of 1.5 / (30 x 0.15) = 0.333 of it (review 2).
jackpot.PANEL_FADE = 0.15
-- Anything travelling, across and down together, at most this many units a second (scaled).
jackpot.TRAVEL_SPEED = 5000
jackpot.MAX_COINS = 40
jackpot.MAX_GLINTS = 24
jackpot.MAX_RAIN = 40
jackpot.MAX_SMOKE = 40
jackpot.MAX_REELS = 5
-- At most this many cells: the close's cost stays under Tauren's 164 textures.
jackpot.MAX_CELLS = 72
-- The least Bag Scale BetterBags allows (its slider, config/catalog.lua: min = 50): ClearTime with no body assumes it.
jackpot.LEAST_SCALE = 0.5
-- The cabinet.
jackpot.CABINET_SHARE = 0.6
jackpot.DROP = 0.3
jackpot.DROP_FALL = 0.6
jackpot.BOUNCE_UP = 0.15
jackpot.BOUNCE_END = 0.85
jackpot.SQUASH = 0.14
jackpot.STRETCH = 0.06
jackpot.BUMP = 0.15
jackpot.OUT_SHRINK = 0.5
jackpot.LIT_AT = 0.5
jackpot.LOW = 0.25
jackpot.CHASE_IDLE = 1.2
jackpot.CHASE_FAST = 3.2
jackpot.CLUNK = 2.5
jackpot.CLUNK_RATE = 22
jackpot.CLUNK_TIME = 0.1
jackpot.SHAKE_RATE = 23
jackpot.HOP = 0.06
-- The lever: its canvas (lever.png, 64 x 256), its hub, its height a share of the cabinet's.
jackpot.LEVER_ASPECT = 0.25
jackpot.LEVER_HUB = { 0.5, 0.9 }
jackpot.LEVER_TALL = 0.55
jackpot.YANK = 0.25
jackpot.WOBBLE_TURNS = 2.5
-- The reels.
jackpot.REEL_GAP = 0.02
jackpot.REEL_PAD = 0.01
jackpot.STOP_GAP = 0.1
jackpot.BRAKE = 0.1
jackpot.SETTLE = 0.08
jackpot.GLOW_PAD = 0.06
-- The coins and glints.
jackpot.COIN_BURST = 0.3
jackpot.COIN_FAN = 0.45
jackpot.COIN_SPIN = 12
jackpot.GLINT_LIFE = 0.36
-- The payout.
jackpot.PAY_FROM = 0.3
jackpot.PAY_RISE = 0.7
jackpot.PAY_LAG = 0.08
-- The close.
jackpot.ROCKET_SHARE = 0.5
jackpot.ROCKET_ASPECT = 0.5
jackpot.FLAME_ASPECT = 0.5
jackpot.FLAME_LONG = 0.55
jackpot.NOSE = 0.04
jackpot.TAIL = 0.84
jackpot.SPUTTER = 0.55
jackpot.SPUTTERS = 3
jackpot.WOBBLES = 2.5
jackpot.WOBBLE_TILT = 0.2
jackpot.RING_FROM = 0.1
jackpot.FLASH_SHARE = 0.55
jackpot.RUMBLE = 0.08
jackpot.RING_LAG = 0.12
jackpot.DEBRIS_UP = 0.35
jackpot.DEBRIS_SHRINK = 0.55
jackpot.RAIN_SPEED = { 60, 180 }
jackpot.RAIN_BOUNCES = 2
-- Raindrops fall across the middle, RAIN_SPREAD of the body's width either way at most (more near the middle): a heap.
jackpot.RAIN_SPREAD = 0.3
jackpot.HEAP = 0.35
jackpot.HEAP_MOST = 0.25
jackpot.FUME_SPREAD = 0.15
jackpot.TRAIL = 1 / 3

jackpot.KEYS = { Open = true, Close = true }
jackpot.OPEN_KEYS = { Reveal = true, Away = true, Margin = true, Cabinet = true, Lever = true, Reels = true,
  Jackpot = true, Coins = true, Payout = true }
jackpot.CABINET_KEYS = { Texture = true, Bulbs = true, BulbsB = true, Color = true, BulbColor = true, Alpha = true,
  BlendMode = true, Size = true, MaxShare = true, Window = true, Tray = true, In = true, Out = true }
jackpot.LEVER_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Pivot = true, Hub = true,
  Tall = true, Time = true, Swing = true }
jackpot.REELS_KEYS = { Texture = true, Blur = true, Color = true, Alpha = true, BlendMode = true, Gap = true,
  Symbols = true, Jackpot = true, Time = true, Stops = true, Speed = true, Bounce = true }
jackpot.JACKPOT_KEYS = { Time = true, Flash = true, Color = true, Alpha = true, Shake = true, Hop = true, Glint = true,
  GlintColor = true, Glints = true, GlintSize = true }
jackpot.COINS_KEYS = { Texture = true, Frames = true, Color = true, Alpha = true, BlendMode = true, Count = true,
  Size = true, Life = true, Speed = true, Gravity = true, Spin = true }
jackpot.PAYOUT_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, Time = true,
  Overshoot = true }
jackpot.CLOSE_KEYS = { Hide = true, Vanish = true, Margin = true, Body = true, Rocket = true, Blast = true,
  Debris = true, Rain = true, Smoke = true }
jackpot.BODY_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, In = true, Cell = true,
  Jitter = true }
jackpot.ROCKET_KEYS = { Texture = true, Flame = true, Color = true, FlameColor = true, Alpha = true, BlendMode = true,
  Size = true, MaxShare = true, Nose = true, Tail = true, Time = true, Wobble = true }
jackpot.BLAST_KEYS = { Flash = true, Ring = true, Color = true, RingColor = true, Alpha = true, Time = true, Size = true,
  Shake = true }
jackpot.DEBRIS_KEYS = { Fly = true, Spin = true, Gravity = true, Life = true }
jackpot.RAIN_KEYS = { Texture = true, Frames = true, Color = true, Alpha = true, BlendMode = true, Glint = true,
  GlintColor = true, Count = true, Size = true, Time = true, Gravity = true, Bounce = true, Settle = true, Spin = true }
jackpot.SMOKE_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Life = true, Rise = true, Drift = true, Growth = true }

local GROWTH = 1.5

local N, SIZE, WINDOW, NAMES = "number", "size", "window", "names"
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Cabinet = "Open.Cabinet", Lever = "Open.Lever", Reels = "Open.Reels",
    Jackpot = "Open.Jackpot", Coins = "Open.Coins", Payout = "Open.Payout" },
    kinds = { Reveal = WINDOW, Away = WINDOW, Margin = "nonnegative?" } },
  ["Open.Cabinet"] = { keys = "CABINET_KEYS", kinds = { Texture = "texture", Bulbs = "texture", BulbsB = "texture?",
    Alpha = N, Size = "positive", MaxShare = "most?", Window = "rect", Tray = "rect", In = WINDOW, Out = WINDOW } },
  ["Open.Lever"] = { keys = "LEVER_KEYS", kinds = { Texture = "texture", Alpha = N, Pivot = "point", Hub = "point?",
    Tall = "most?", Time = WINDOW, Swing = "number?" } },
  ["Open.Reels"] = { keys = "REELS_KEYS", kinds = { Texture = "texture", Blur = "texture", Alpha = N, Gap = "share?",
    Symbols = "whole", Jackpot = "whole", Time = WINDOW, Speed = "positive", Bounce = "share?" } },
  ["Open.Jackpot"] = { keys = "JACKPOT_KEYS", kinds = { Time = WINDOW, Flash = "texture", Alpha = N,
    Shake = "nonnegative?", Hop = "share?", Glint = "texture?", Glints = "count", GlintSize = SIZE } },
  ["Open.Coins"] = { keys = "COINS_KEYS", kinds = { Texture = "texture", Frames = "whole?", Alpha = N, Count = "count",
    Size = SIZE, Life = "life", Speed = SIZE, Gravity = "nonnegative?", Spin = "nonnegative?" } },
  ["Open.Payout"] = { keys = "PAYOUT_KEYS", kinds = { Texture = "texture", Alpha = N, Tile = "positive?", Time = WINDOW,
    Overshoot = "share?" } },
  Close = { keys = "CLOSE_KEYS", parts = { Body = "Close.Body", Rocket = "Close.Rocket", Blast = "Close.Blast",
    Debris = "Close.Debris", Rain = "Close.Rain", Smoke = "Close.Smoke" },
    kinds = { Hide = N, Vanish = WINDOW, Margin = "nonnegative?" } },
  ["Close.Body"] = { keys = "BODY_KEYS", kinds = { Texture = "texture", Alpha = N, Tile = "positive?", In = WINDOW,
    Cell = "positive", Jitter = "jitter?" } },
  ["Close.Rocket"] = { keys = "ROCKET_KEYS", kinds = { Texture = "texture", Flame = "texture", Alpha = N,
    Size = "positive", MaxShare = "most?", Nose = "place?", Tail = "place?", Time = WINDOW, Wobble = "nonnegative?" } },
  ["Close.Blast"] = { keys = "BLAST_KEYS", kinds = { Flash = "texture", Ring = "texture", Alpha = N, Time = WINDOW,
    Size = "positive?", Shake = "nonnegative?" } },
  ["Close.Debris"] = { keys = "DEBRIS_KEYS", kinds = { Fly = "range?", Spin = "number?", Gravity = "nonnegative?",
    Life = "life" } },
  ["Close.Rain"] = { keys = "RAIN_KEYS", kinds = { Texture = "texture", Frames = "whole?", Alpha = N, Glint = "texture?",
    Count = "count", Size = SIZE, Time = WINDOW, Gravity = "nonnegative?", Bounce = "share?", Settle = "nonnegative?",
    Spin = "nonnegative?" } },
  ["Close.Smoke"] = { keys = "SMOKE_KEYS", kinds = { Texture = "texture", Colors = NAMES, Alpha = N, Count = "count",
    Size = SIZE, Life = "life", Rise = "number?", Drift = "number?", Growth = "positive?" } },
}

local function add(list, path, needs)
  for _, need in ipairs(needs) do
    table.insert(list, { path .. "." .. need[1], need[2] })
  end
end

local NEEDS = { { "Open.Reveal", WINDOW }, { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW } }
add(NEEDS, "Open.Cabinet", { { "Texture", "texture" }, { "Bulbs", "texture" }, { "Size", "positive" },
  { "Window", "rect" }, { "Tray", "rect" }, { "In", WINDOW }, { "Out", WINDOW } })
add(NEEDS, "Open.Lever", { { "Texture", "texture" }, { "Pivot", "point" }, { "Time", WINDOW } })
add(NEEDS, "Open.Reels", { { "Texture", "texture" }, { "Blur", "texture" }, { "Symbols", "whole" },
  { "Jackpot", "whole" }, { "Time", WINDOW }, { "Speed", "positive" } })
add(NEEDS, "Open.Jackpot", { { "Time", WINDOW }, { "Flash", "texture" } })
add(NEEDS, "Open.Coins", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE }, { "Life", "life" },
  { "Speed", SIZE } })
add(NEEDS, "Open.Payout", { { "Texture", "texture" }, { "Time", WINDOW } })
add(NEEDS, "Close.Body", { { "Texture", "texture" }, { "In", WINDOW }, { "Cell", "positive" } })
add(NEEDS, "Close.Rocket", { { "Texture", "texture" }, { "Flame", "texture" }, { "Size", "positive" },
  { "Time", WINDOW } })
add(NEEDS, "Close.Blast", { { "Flash", "texture" }, { "Ring", "texture" }, { "Time", WINDOW } })
add(NEEDS, "Close.Debris", { { "Life", "life" } })
add(NEEDS, "Close.Rain", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE }, { "Time", WINDOW } })
add(NEEDS, "Close.Smoke", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE }, { "Life", "life" } })

local MESSAGES = {
  [N] = "a number",
  [SIZE] = "two numbers more than nothing, the first no larger",
  [WINDOW] = "two numbers from 0, the first earlier",
  [NAMES] = "palette names",
  rect = "four shares (left, top, right, bottom of its canvas), each from 0 to 1, the first of each pair smaller",
  point = "two shares (across and down its canvas), each from 0 to 1",
  ["point?"] = "two shares (across and down its canvas), each from 0 to 1",
  ["range?"] = "two numbers from 0, the first no larger",
  share = "a share from 0, below 1",
  ["share?"] = "a share from 0, below 1",
  ["jitter?"] = "a share from 0, below a half",
  ["place?"] = "a share from 0 to 1",
  ["most?"] = "a share more than nothing, at most 1",
  count = "a whole number from 0",
  whole = "a whole number more than nothing",
  ["whole?"] = "a whole number more than nothing",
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

local function whole(v)
  return type(v) == "number" and finite(v) and v >= 1 and v == math.floor(v)
end

local function count(v)
  return type(v) == "number" and finite(v) and v >= 0 and v == math.floor(v)
end

local function share(v)
  return type(v) == "number" and v >= 0 and v < 1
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
  elseif kind == "range?" then
    return v == nil or (two and v[1] >= 0 and v[1] <= v[2])
  elseif kind == "rect" then
    return type(v) == "table" and unit(v[1]) and unit(v[2]) and unit(v[3]) and unit(v[4]) and v[1] < v[3]
      and v[2] < v[4]
  elseif kind == "point" then
    return type(v) == "table" and unit(v[1]) and unit(v[2])
  elseif kind == "point?" then
    return v == nil or (type(v) == "table" and unit(v[1]) and unit(v[2]))
  elseif kind == "life" then
    return (type(v) == "number" and v > 0) or (two and v[1] > 0 and v[1] <= v[2])
  elseif kind == "share" then
    return share(v)
  elseif kind == "share?" then
    return v == nil or share(v)
  elseif kind == "jitter?" then
    return v == nil or (type(v) == "number" and v >= 0 and v < 0.5)
  elseif kind == "place?" then
    return v == nil or unit(v)
  elseif kind == "most?" then
    return v == nil or (type(v) == "number" and v > 0 and v <= 1)
  elseif kind == "count" then
    return count(v)
  elseif kind == "whole?" then
    return v == nil or whole(v)
  elseif kind == "whole" then
    return whole(v)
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
local ART_KEYS = { "Texture", "Bulbs", "BulbsB", "Blur", "Flash", "Ring", "Flame", "Glint" }
local COLOR_KEYS = { "Color", "BulbColor", "FlameColor", "RingColor", "GlintColor" }

-- Check returns what a Panel.Jackpot gets wrong, each as "Panel.Jackpot.<path>: problem" (unknown keys, non-tables,
-- kinds, what a run needs, parts without what they belong to, art and colours its theme lacks; the open's Reveal by
-- BUDGET, Away from Reveal's end and at least FADE_TIME, the reels' stops in order STOP_GAP apart inside their Time
-- (BRAKE after its start) and from the lever's end, the jackpot from the last stop and at least FADE_TIME, the payout
-- from the jackpot's start and at rest by Reveal's start, the cabinet's Out from the payout's start and its In end and
-- at least FADE_TIME; the body up by Vanish's start over at least FADE_TIME, the rocket at least FADE_TIME and ending
-- where the blast starts, the blast from Vanish's end and at least two FADE_TIME, the rain from the blast's start; the
-- caps; MIN_SPAN for every window and life a part lights or moves over); empty for one with nothing wrong. Bad data is
-- refused here rather than drawn some way: the hooks turn themselves off for the session on any failure in a run.
-- Names are read against theme's Palette and Textures (the theme in use, NextStyle's, when none is given); a file by
-- path or ID, or a colour given outright, is what it is.
---@param spec table
---@param theme? table
---@return string[]
function jackpot:Check(spec, theme)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Jackpot." .. path .. ": " .. text)
    named[path] = true
  end
  -- Names are read as the runtime reads them. style.Theme is already resolved; a theme given as written inherits what
  -- it does not set from its Parent, else Default (BetterBags: sonata/resolve.lua resolve:Chain, "a theme without a
  -- Parent inherits from base"; sonata/next.lua BASE = "Default", sonataNext:Resolve), so a name it lacks is looked up
  -- there too (review 1).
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
    return { "Panel.Jackpot: a table" }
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
  local function long(node, name, path, least)
    least = least or self.MIN_SPAN
    if ok(node, name, WINDOW) and span(node[name]) < least - EPS then
      problem(path, "at least " .. math.floor(least * 1000 + 0.5) / 1000 .. " long")
    end
  end
  local function short(node, name, path, least)
    least = least or self.MIN_SPAN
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

  local O = part(spec, "Open")
  if O and fits(WINDOW, O.Reveal) and O.Reveal[2] > self.BUDGET then
    problem("Open.Reveal", "ends by " .. self.BUDGET .. ", the second a bank waits for its panel")
  end
  local Cb, Lv, Rl, Jp, Cn, Py = part(O, "Cabinet"), part(O, "Lever"), part(O, "Reels"), part(O, "Jackpot"),
    part(O, "Coins"), part(O, "Payout")
  if Cb and not named["Open.Away"] and not fits(WINDOW, O.Away) then
    problem("Open.Away", MESSAGES[WINDOW])
  end
  needs(O, "Lever", "Cabinet", "Open.Lever", "it is the cabinet's arm")
  needs(O, "Reels", "Cabinet", "Open.Reels", "they spin in its windows")
  needs(O, "Jackpot", "Cabinet", "Open.Jackpot", "the cabinet hits it")
  needs(O, "Payout", "Cabinet", "Open.Payout", "the bag pays out of its tray")
  needs(O, "Coins", "Jackpot", "Open.Coins", "the jackpot throws them")
  local reveal = O and fits(WINDOW, O.Reveal) and O.Reveal or nil
  local In = ok(Cb, "In", WINDOW) and Cb.In or nil
  local Out = ok(Cb, "Out", WINDOW) and Cb.Out or nil
  local lever = ok(Lv, "Time", WINDOW) and Lv.Time or nil
  local reels = ok(Rl, "Time", WINDOW) and Rl.Time or nil
  local jack = ok(Jp, "Time", WINDOW) and Jp.Time or nil
  local pay = ok(Py, "Time", WINDOW) and Py.Time or nil
  long(Cb, "In", "Open.Cabinet.In")
  long(Cb, "Out", "Open.Cabinet.Out", self.FADE_TIME)
  -- The yank at least MIN_SPAN.
  long(Lv, "Time", "Open.Lever.Time", self.MIN_SPAN / self.YANK)
  long(Rl, "Time", "Open.Reels.Time")
  if Rl ~= nil then
    local stops = Rl.Stops
    local good = type(stops) == "table" and #stops >= 1 and #stops <= self.MAX_REELS
    if good then
      for i = 1, #stops do
        if type(stops[i]) ~= "number" or not finite(stops[i]) then good = false end
      end
    end
    if not good then
      problem("Open.Reels.Stops", "one to " .. self.MAX_REELS .. " times, each a number")
    else
      for i = 2, #stops do
        if stops[i] < stops[i - 1] + self.STOP_GAP - EPS then
          problem("Open.Reels.Stops", "in order, each at least " .. self.STOP_GAP .. " after the last")
          break
        end
      end
      if reels and (stops[1] < reels[1] + self.BRAKE - EPS or stops[#stops] > reels[2] + EPS) then
        problem("Open.Reels.Stops", "inside Reels.Time, the first at least " .. self.BRAKE .. " after its start")
      end
      if lever and before(stops[1], lever[2]) then
        problem("Open.Reels.Stops", "from the lever's end")
      end
      if jack and before(jack[1], stops[#stops]) then
        problem("Open.Jackpot.Time", "from the last stop")
      end
    end
    if ok(Rl, "Jackpot", "whole") and ok(Rl, "Symbols", "whole") and Rl.Jackpot > Rl.Symbols then
      problem("Open.Reels.Jackpot", "within Symbols")
    end
    if good and ok(Cb, "Window", "rect") and fits("share?", Rl.Gap) then
      local W = Cb.Window
      if W[3] - W[1] - (#stops - 1) * (Rl.Gap or self.REEL_GAP) <= EPS then
        problem("Open.Reels.Gap", "leaves room for each reel in the Window")
      end
    end
  end
  long(Jp, "Time", "Open.Jackpot.Time", self.FADE_TIME)
  most(Jp, "Glints", "Open.Jackpot.Glints", self.MAX_GLINTS)
  most(Cn, "Count", "Open.Coins.Count", self.MAX_COINS)
  -- What fades in and out by time lives for both fades (shorter, it popped or never showed: review 5).
  short(Cn, "Life", "Open.Coins.Life", 2 * self.FADE_TIME)
  long(Py, "Time", "Open.Payout.Time")
  if pay and jack and before(pay[1], jack[1]) then
    problem("Open.Payout.Time", "from the jackpot's start")
  end
  if pay and reveal and before(reveal[1], pay[2]) then
    problem("Open.Payout.Time", "at rest by Reveal's start")
  end
  if Out and pay and before(Out[1], pay[1]) then
    problem("Open.Cabinet.Out", "from the payout's start")
  elseif Out and In and before(Out[1], In[2]) then
    problem("Open.Cabinet.Out", "from its In end")
  end
  if reveal and fits(WINDOW, O.Away) and O.Away[1] < reveal[2] - EPS then
    problem("Open.Away", "from no earlier than Reveal's end")
  end
  -- The panel's title, buttons and items come out from under the bag over Away: over FADE_TIME (it may run past
  -- BUDGET: the bag lingers), as the body covers them over In (Troll review 2).
  long(O, "Away", "Open.Away", self.FADE_TIME)
  long(O, "Reveal", "Open.Reveal", self.PANEL_FADE)

  local C = part(spec, "Close")
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide + EPS then
    problem("Close.Vanish", "ends by Hide")
  end
  long(C, "Vanish", "Close.Vanish", self.PANEL_FADE)
  needs(C, "Body", "Debris", "Close.Body", "it is blown apart")
  needs(C, "Rocket", "Body", "Close.Rocket", "it blows the body up")
  needs(C, "Blast", "Rocket", "Close.Blast", "the rocket hits")
  needs(C, "Debris", "Blast", "Close.Debris", "the blast flings it")
  needs(C, "Rain", "Blast", "Close.Rain", "the blast pays it out")
  needs(C, "Smoke", "Blast", "Close.Smoke", "the rocket and the blast make it")
  local Bd, Rk, Bl, Db, Rn, Sm = part(C, "Body"), part(C, "Rocket"), part(C, "Blast"), part(C, "Debris"), part(C, "Rain"),
    part(C, "Smoke")
  local vanish = C and fits(WINDOW, C.Vanish) and C.Vanish or nil
  local blast = ok(Bl, "Time", WINDOW) and Bl.Time or nil
  long(Bd, "In", "Close.Body.In", self.FADE_TIME)
  if ok(Bd, "In", WINDOW) and vanish and Bd.In[2] > vanish[1] + EPS then
    problem("Close.Body.In", "up by Vanish's start")
  end
  long(Rk, "Time", "Close.Rocket.Time", self.FADE_TIME)
  if ok(Rk, "Time", WINDOW) and blast and math.abs(Rk.Time[2] - blast[1]) > EPS then
    problem("Close.Rocket.Time", "ends where the blast starts")
  end
  if Rk and fits("place?", Rk.Nose) and fits("place?", Rk.Tail) and (Rk.Nose or self.NOSE) >= (Rk.Tail or self.TAIL) then
    problem("Close.Rocket.Nose", "before its Tail")
  end
  long(Bl, "Time", "Close.Blast.Time", 2 * self.FADE_TIME)
  if blast and vanish and before(blast[1], vanish[2]) then
    problem("Close.Blast.Time", "from Vanish's end")
  end
  short(Db, "Life", "Close.Debris.Life", 2 * self.FADE_TIME)
  long(Rn, "Time", "Close.Rain.Time")
  if ok(Rn, "Time", WINDOW) and blast and before(Rn.Time[1], blast[1]) then
    problem("Close.Rain.Time", "from the blast's start")
  end
  most(Rn, "Count", "Close.Rain.Count", self.MAX_RAIN)
  most(Sm, "Count", "Close.Smoke.Count", self.MAX_SMOKE)
  short(Sm, "Life", "Close.Smoke.Life", 2 * self.FADE_TIME)
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4

---@class NextJackpotRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesJackpotRun')
end

function jackpot:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function jackpot:Spec()
  return style.Theme.Panel.Jackpot or nil
end

function jackpot:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function jackpot:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

function jackpot:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function jackpot:OpenTime()
  return self:OpenLock()
end

function jackpot:CloseTime()
  return self:Spec().Close.Hide
end

local function clearOf(S, phase)
  local O = S[phase]
  local clear = 0
  local function last(at)
    clear = math.max(clear, at)
  end
  if phase == "Open" then
    last(O.Reveal[2])
    local Cb, Jp, Cn, Py = O.Cabinet, O.Jackpot, O.Coins, O.Payout
    if Cb ~= nil then
      last(O.Away[2])
      last(Cb.Out[2])
      if Jp ~= nil then
        last(Jp.Time[2] + jackpot.FADE_TIME)
        if Cn ~= nil then last(Jp.Time[1] + lifeMost(Cn.Life)) end
      end
      if Py ~= nil then last(Py.Time[2]) end
    end
    return clear
  end
  last(O.Hide)
  local Bd, Bl, Db, Rn, Sm = O.Body, O.Blast, O.Debris, O.Rain, O.Smoke
  if Bd ~= nil and Bl ~= nil and Db ~= nil and O.Rocket ~= nil then
    last(Bl.Time[2])
    last(Bl.Time[1] + lifeMost(Db.Life))
    if Rn ~= nil then last(Rn.Time[2] + (Rn.Settle or 0) + jackpot.FADE_TIME) end
    if Sm ~= nil then last(Bl.Time[1] + lifeMost(Sm.Life)) end
  end
  return clear
end

-- ClearTime(phase, panel) is when the phase's last part has gone, for the panel's body: no run lingers past it (its
-- coins, debris and rain bounded by their slowest throws and falls, the rocket drawn out as a run draws it). With no
-- panel, for a body as tall and as wide as UIParent (the most a panel's body can be), at full scale and at LEAST_SCALE. Review 7: by the numbers alone it
-- left out the rain's fall and bounces, 1.3 s for a run that lingered 3.
local newRun
function jackpot:ClearTime(phase, panel)
  local S = self:Spec()
  if panel ~= nil then
    return math.max(clearOf(S, phase), newRun(S, phase, panel):bound())
  end
  -- No body: one as tall and wide as UIParent, at no Bag Scale and at the least BetterBags allows (50%, its Bag Scale
  -- slider: BetterBags config/catalog.lua, min = 50), where everything goes slowest (second review 4).
  local clear = clearOf(S, phase)
  for _, scale in ipairs({ 1, jackpot.LEAST_SCALE }) do
    local body = { BodyRect = function()
      return 0, UIParent:GetHeight(), UIParent:GetHeight(), UIParent:GetWidth(), scale
    end }
    clear = math.max(clear, newRun(S, phase, body):bound())
  end
  return clear
end

function jackpot:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(49)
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
  return range[1] + (range[2] - range[1]) * jackpot.Random()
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

-- rampArea is ramp's integral from far before a to x (how far a rate easing up over a to b has carried).
local function rampArea(a, b, x)
  if x <= a then
    return 0
  elseif x < b then
    return (x - a) ^ 2 / (2 * (b - a))
  end
  return (b - a) / 2 + (x - b)
end

-- bump is a squash's pulse, sin^2 over one width from its start.
local function bump(x)
  if x <= 0 or x >= 1 then
    return 0
  end
  return math.sin(math.pi * x) ^ 2
end

local function lifeOf(L)
  if type(L) == "table" then
    return between(L)
  end
  return L * (0.8 + 0.2 * jackpot.Random())
end

local function heading(a)
  return math.cos(a), math.sin(a)
end

-- take hands out a pooled texture with nothing left of its last run: no gradient (SetVertexColor replaces one, as the
-- client does: warcraft.wiki.gg Region:SetVertexColor; BetterBags' mock likewise), the whole of its art, its corners
-- where its rect puts them, hidden.
local function take(drawLayer, sublevel)
  local t = table.remove(jackpot.pool)
  if t == nil then
    local layer = jackpot:Layer()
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
local LAYERS = { reel = 0, blur = 1, glow = 2, lever = 2, slot = 3, bulbs = 4, bag = 5, coin = 6, glint = 7,
  cell = 0, smoke = 1, rain = 2, flame = 3, rocket = 4, flash = 5, ring = 6, sparkle = 7 }

-- newRun makes a run of a phase over a panel's body, nothing taken or drawn yet.
newRun = function(S, phase, panel)
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    bottom = top - height, right = left + width, margin = (S[phase].Margin or 0) * scale,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, clear = clearOf(S, phase), elapsed = 0,
    reels = {}, coins = {}, glints = {}, cells = {}, rain = {}, puffs = {}, taken = {}, own = {},
    -- The panel's strength as it begins: a panel closed part shown is blown up at that strength.
    strength = phase == "Close" and panel.frame and panel.frame:GetAlpha() or 1,
  }, { __index = runProto })
  -- Where the panel's own fill starts, the origin of its art's tiling (BetterBags next/panel.lua FillRect).
  if type(panel.FillRect) == "function" then
    local fl, ft = panel:FillRect()
    if type(fl) == "number" and type(ft) == "number" then
      run.fillLeft, run.fillTop = fl, ft
    end
  end
  run.xl, run.xr = left - run.margin, left + width + run.margin
  run.yb, run.yt = top - height - run.margin, top + run.margin
  run.least = math.max(0, math.min(width, height))
  run.most = jackpot.TRAVEL_SPEED * scale
  return run
end

function jackpot:Begin(panel, phase)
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

-- hold keeps a part at x, y, ex and ey its half extents, inside the body grown by Margin (by its size: never faded
-- against a side, Chisel's lesson).
function runProto:hold(x, y, ex, ey)
  return clamp(x, self.xl + ex, math.max(self.xl + ex, self.xr - ex)),
    clamp(y, self.yb + ey, math.max(self.yb + ey, self.yt - ey))
end

-- exitTime returns how long a point thrown from x, y at vx, vy, falling under g, stays at least ex across and ey down
-- inside the body grown by Margin (math.huge for ever; 0 when it starts outside).
function runProto:exitTime(x, y, vx, vy, g, ex, ey)
  local l, r, b, tp = self.xl + ex, self.xr - ex, self.yb + ey, self.yt - ey
  if x < l - EPS or x > r + EPS or y < b - EPS or y > tp + EPS then
    return 0
  end
  local best = math.huge
  if vx > 0 then best = math.min(best, (r - x) / vx) elseif vx < 0 then best = math.min(best, (l - x) / vx) end
  -- y + vy t - g t^2 / 2 = edge: the first time it reaches the top on its way up, or the bottom.
  local function first(edge)
    local a, bq, c = -g / 2, vy, y - edge
    if math.abs(a) < 1e-12 then
      if math.abs(bq) < 1e-12 then return math.huge end
      local t = -c / bq
      return t > 0 and t or math.huge
    end
    local disc = bq * bq - 4 * a * c
    if disc < 0 then return math.huge end
    local s = math.sqrt(disc)
    local t1, t2 = (-bq - s) / (2 * a), (-bq + s) / (2 * a)
    local m = math.huge
    if t1 > 1e-9 then m = math.min(m, t1) end
    if t2 > 1e-9 then m = math.min(m, t2) end
    return m
  end
  best = math.min(best, first(tp), first(b))
  return math.max(0, best)
end

-- ===== The open =====

-- leverAt returns the lever's angle at t (degrees, toward the outer side and down positive).
function runProto:leverAt(t)
  local Lv = self.timing.Lever
  if Lv == nil then
    return 0
  end
  local u = (t - Lv.Time[1]) / span(Lv.Time)
  if u <= 0 or u >= 1 then
    return 0
  end
  local sw = Lv.Swing or 0
  if u < jackpot.YANK then
    return sw * smoothstep(0, 1, u / jackpot.YANK)
  end
  local v = (u - jackpot.YANK) / (1 - jackpot.YANK)
  return sw * (1 - v) ^ 2 * math.cos(jackpot.WOBBLE_TURNS * math.pi * v)
end

-- leverCorners returns the lever's corners (UL, LL, UR, LR of its art) at an angle, about its pivot, in the cabinet's
-- canvas units (y up), from the pivot.
function runProto:leverCorners(angle)
  local lw, ll = self.leverTall * jackpot.LEVER_ASPECT, self.leverTall
  local hu, hv = self.hub[1], self.hub[2]
  local a = -math.rad(angle)
  local c, s = math.cos(a), math.sin(a)
  local function at(x, y)
    return { x * c - y * s, x * s + y * c }
  end
  local x0, x1, y0, y1 = -hu * lw, (1 - hu) * lw, -(1 - hv) * ll, hv * ll
  return { at(x0, y1), at(x0, y0), at(x1, y1), at(x1, y0) }
end

-- jackpotEnv returns the jackpot's strength at t: in over FADE_TIME from its start, out over FADE_TIME from its end.
function runProto:jackpotEnv(t)
  local Jp = self.timing.Jackpot
  if Jp == nil then
    return 0
  end
  local FT = jackpot.FADE_TIME
  return math.min(ramp(Jp.Time[1], Jp.Time[1] + FT, t), 1 - ramp(Jp.Time[2], Jp.Time[2] + FT, t))
end

-- cabinetAt returns the cabinet's state at t: where its canvas's bottom middle (x, yb) is, its squash (sx, sy), its
-- shrink (k), its strength, its lift above rest and its shake across.
function runProto:cabinetAt(t)
  local O = self.timing
  local Cb, Jp = O.Cabinet, O.Jackpot
  local s, cs, FT = self.s, self.cs, jackpot.FADE_TIME
  local In, Out = Cb.In, Cb.Out
  local alpha = math.min(ramp(In[1], In[1] + FT, t), 1 - ramp(Out[1], Out[2], t))
  local k = 1 - jackpot.OUT_SHRINK * ramp(Out[1], Out[2], t)
  local u = (t - In[1]) / span(In)
  local D = jackpot.DROP * cs
  local fall, bend = jackpot.DROP_FALL, jackpot.BOUNCE_END
  local lift, stretch = 0, 0
  if u < 0 then
    lift = D
  elseif u < fall then
    lift = D * (1 - (u / fall) ^ 2)
    stretch = math.sin(math.pi * u / fall)
  elseif u < bend then
    local q = (u - fall) / (bend - fall)
    lift = jackpot.BOUNCE_UP * D * 4 * q * (1 - q)
  end
  local width = jackpot.BUMP * span(In)
  local sq = bump((t - (In[1] + fall * span(In))) / width) + 0.4 * bump((t - (In[1] + bend * span(In))) / width)
  local shake = 0
  if Jp ~= nil then
    local J0, Js = Jp.Time[1], span(Jp.Time)
    local uj = (t - J0) / Js
    if uj > 0 and uj < 1 then
      lift = lift + (Jp.Hop or jackpot.HOP) * cs * math.abs(math.sin(2 * math.pi * uj))
    end
    local hw = jackpot.BUMP * Js
    sq = sq + 0.5 * bump((t - (J0 + Js / 2)) / hw) + 0.5 * bump((t - (J0 + Js)) / hw)
    shake = (Jp.Shake or 0) * s * self:jackpotEnv(t) * math.sin(2 * math.pi * jackpot.SHAKE_RATE * (t - J0))
  end
  local drop = 0
  for _, ts in ipairs(self.stops) do
    local tau = t - ts
    if tau > 0 and tau < jackpot.CLUNK_TIME then
      local die = 1 - tau / jackpot.CLUNK_TIME
      shake = shake + jackpot.CLUNK * s * math.sin(2 * math.pi * jackpot.CLUNK_RATE * tau) * die
      drop = drop + 0.5 * jackpot.CLUNK * s * math.sin(math.pi * tau / jackpot.CLUNK_TIME)
    end
  end
  local sy = 1 - jackpot.SQUASH * sq + jackpot.STRETCH * stretch
  local sx = 1 + 0.6 * jackpot.SQUASH * sq
  return { x = self.cx + shake, yb = self.cy - self.yc0 * cs * k + lift - drop, sx = sx, sy = sy, k = k, alpha = alpha,
    lift = lift, shake = shake }
end

-- canvas returns where the cabinet's canvas point u across, v down (shares) is, in its state st.
function runProto:canvas(st, u, v)
  local cs = self.cs * st.k
  return st.x + (u - self.uc) * cs * st.sx, st.yb + (1 - v) * cs * st.sy
end

-- canvasOff returns where a point dx, dy (canvas units, y up) from a canvas point is, in state st.
function runProto:canvasOff(st, x, y, dx, dy)
  local cs = self.cs * st.k
  return x + dx * cs * st.sx, y + dy * cs * st.sy
end

-- reelAt returns reel i's place at t: the strip's symbol (from 0, the first at its top) in the window's middle, falling
-- as the symbols go down; and how far its blur shows.
function runProto:reelAt(i, t)
  local r = self.reels[i]
  local V, t0, tb, ts = self.speed, self.reelFrom, r.tb, r.ts
  local Tb = ts - tb
  local d
  if t <= t0 then
    d = 0
  elseif t < tb then
    d = V * (t - t0)
  elseif t < ts then
    local tau = t - tb
    d = V * (tb - t0) + V * (tau - tau * tau / (2 * Tb))
  else
    d = r.dmax - self.bounce * smoothstep(ts, ts + jackpot.SETTLE, t)
  end
  local FT = jackpot.FADE_TIME
  local blur = math.min(ramp(t0, t0 + FT, t), 1 - ramp(tb, tb + FT, t))
  return r.p0 - d, blur
end

-- coinAt returns a coin's middle at t (unmirrored), its strength (of its own) and pose.
function runProto:coinAt(c, t)
  local tau = clamp(t, c.born, c.stop) - c.born
  local FT = jackpot.FADE_TIME
  local a = 0
  if t >= c.born and t < c.stop then
    a = math.min(ramp(c.born, c.born + FT, t), 1 - ramp(c.stop - FT, c.stop, t))
  end
  return { x = c.x0 + c.vx * tau, y = c.y0 + c.vy * tau - c.g * tau * tau / 2, alpha = a,
    frame = math.floor(c.phase + c.spin * tau) % c.frames }
end

-- payAt returns the payout's growth across and down at t (0 at the tray, 1 at rest, past 1 overshooting).
function runProto:payAt(t)
  local sp = self.pay
  local function g(u)
    local A, o = jackpot.PAY_RISE, sp.over
    if u <= 0 then
      return 0
    elseif u < A then
      return (1 + o) * smoothstep(0, 1, u / A)
    end
    return 1 + o * (1 - smoothstep(A, 1, u))
  end
  local u = (t - sp.t0) / sp.time
  return g(u), g((u - jackpot.PAY_LAG) / (1 - jackpot.PAY_LAG))
end

-- payRect returns the payout's rect at t (unmirrored): left, right, bottom, top.
function runProto:payRect(t)
  local sp = self.pay
  local gx, gy = self:payAt(t)
  local hx = sp.sw / 2 + (self.w / 2 - sp.sw / 2) * gx
  local hy = sp.sh / 2 + (self.h / 2 - sp.sh / 2) * gy
  local mx = sp.mx + (self.cx - sp.mx) * math.min(gx, 1)
  local my = sp.my + (self.cy - sp.my) * math.min(gy, 1)
  return mx - hx, mx + hx, my - hy, my + hy
end

function runProto:beginOpen()
  local O = self.timing
  local Cb, Lv, Rl, Jp, Cn, Py = O.Cabinet, O.Lever, O.Reels, O.Jackpot, O.Coins, O.Payout
  self.stops = {}
  if Cb == nil then
    return
  end
  local s, FT = self.s, jackpot.FADE_TIME
  self.hub = Lv and Lv.Hub or jackpot.LEVER_HUB
  self.leverTall = Lv and Lv.Tall or jackpot.LEVER_TALL
  self.pivot = Lv and Lv.Pivot or { 1, 0.5 }
  -- The cabinet and its lever, upright and at every angle it swings to, in canvas units (the canvas's bottom left at
  -- 0, y up).
  local ea, eb, ec, ed = 0, 1, 0, 1
  local function reach(ang)
    for _, p in ipairs(self:leverCorners(ang)) do
      local x, y = self.pivot[1] + p[1], 1 - self.pivot[2] + p[2]
      ea, eb, ec, ed = math.min(ea, x), math.max(eb, x), math.min(ec, y), math.max(ed, y)
    end
  end
  if Lv ~= nil then
    reach(0)
  end
  -- Centered on the body's middle at rest, the lever upright: across, its middle at uc; down, its middle yc0 above the
  -- canvas's bottom.
  self.uc, self.yc0 = (ea + eb) / 2, (ec + ed) / 2
  if Lv ~= nil then
    for i = 0, 80 do
      reach(self:leverAt(Lv.Time[1] + span(Lv.Time) * i / 80))
    end
  end
  local hx = math.max(self.uc - ea, eb - self.uc)
  local wide = 1 + 0.6 * jackpot.SQUASH * 1.5
  local liftMost = math.max(jackpot.DROP, Jp and (Jp.Hop or jackpot.HOP) or 0)
  local up = ed * (1 + jackpot.STRETCH) - self.yc0 + liftMost
  local down = self.yc0 - ec * (1 - jackpot.SQUASH * 1.5)
  local shake = ((Jp and Jp.Shake or 0) + jackpot.CLUNK) * s
  self.cs = math.max(0, math.min(Cb.Size * s, (Cb.MaxShare or jackpot.CABINET_SHARE) * self.least,
    math.max(0, self.w / 2 + self.margin - shake) / (hx * wide),
    math.max(0, self.h / 2 + self.margin - jackpot.CLUNK * s) / math.max(up, down)))
  self.slot = self:take(LAYERS.slot)
  self.slotColor = self:paint(self.slot, Cb, "BLEND")
  local bulbSpec = { BlendMode = "ADD", Color = Cb.BulbColor or Cb.Color, Alpha = Cb.Alpha }
  self.bulbs = self:take(LAYERS.bulbs)
  self.bulbColor = self:paint(self.bulbs, bulbSpec, "ADD", nil, Cb.Bulbs)
  if Cb.BulbsB ~= nil then
    self.bulbsB = self:take(LAYERS.bulbs)
    self:paint(self.bulbsB, bulbSpec, "ADD", nil, Cb.BulbsB)
  end
  if Lv ~= nil then
    self.lever = self:take(LAYERS.lever)
    self.leverColor = self:paint(self.lever, Lv, "BLEND")
  end
  if Rl ~= nil then
    self.speed = Rl.Speed
    self.bounce = Rl.Bounce or 0
    self.reelFrom = Rl.Time[1]
    local n = #Rl.Stops
    local W, gap = Cb.Window, Rl.Gap or jackpot.REEL_GAP
    local rw = (W[3] - W[1] - (n - 1) * gap) / n
    local j = Rl.Jackpot - 1
    for i, ts in ipairs(Rl.Stops) do
      local tb = math.max(self.reelFrom, ts - jackpot.BRAKE)
      local r = { ts = ts, tb = tb, x0 = W[1] + (i - 1) * (rw + gap), x1 = W[1] + (i - 1) * (rw + gap) + rw }
      r.dmax = self.speed * (tb - self.reelFrom) + self.speed * (ts - tb) / 2
      r.p0 = j + r.dmax - self.bounce
      r.crisp = self:take(LAYERS.reel)
      r.color = self:paint(r.crisp, Rl, "BLEND", nil, nil, "CLAMP", "REPEAT")
      r.blur = self:take(LAYERS.blur)
      self:paint(r.blur, Rl, "BLEND", nil, Rl.Blur, "CLAMP", "REPEAT")
      self.reels[i] = r
      table.insert(self.stops, ts)
    end
    self.reelW = rw
  end
  if Jp ~= nil then
    self.glow = self:take(LAYERS.glow)
    self.glowColor = self:paint(self.glow, { BlendMode = "ADD", Color = Jp.Color, Alpha = Jp.Alpha }, "ADD", nil, Jp.Flash)
  end
  if Jp ~= nil and Cn ~= nil then
    local J0 = Jp.Time[1]
    local burst = clamp(Cb.Out[2] - FT - J0, 0, jackpot.COIN_BURST)
    local Tr = Cb.Tray
    local frames = Cn.Frames or 1
    for i = 1, Cn.Count do
      local t = self:take(LAYERS.coin)
      local born = J0 + burst * (Cn.Count > 1 and (i - 1 + 0.5 * jackpot.Random()) / Cn.Count or 0)
      local st = self:cabinetAt(born)
      local half = math.min(between(Cn.Size) * s / 2, math.max(0, math.min(self.xr - self.xl, self.yt - self.yb) / 2))
      local x0, y0 = self:canvas(st, Tr[1] + (Tr[3] - Tr[1]) * jackpot.Random(), (Tr[2] + Tr[4]) / 2)
      x0, y0 = self:hold(x0, y0, half, half)
      local ang = math.pi / 2 + (jackpot.Random() - 0.5) * 2 * jackpot.COIN_FAN
      local life = lifeOf(Cn.Life)
      -- Thrown no faster, falling no faster, than TRAVEL_SPEED keeps it, across and down together.
      local v = math.min(between(Cn.Speed) * s, 0.5 * self.most)
      local g = math.min((Cn.Gravity or 0) * s, (self.most - v) / life)
      local vx, vy = math.cos(ang) * v, math.sin(ang) * v
      local te = self:exitTime(x0, y0, vx, vy, g, half, half)
      local least = math.min(life, 2 * FT)
      local tries = 0
      while te < least and tries < 12 do
        vx, vy, g = vx * 0.7, vy * 0.7, g * 0.7 * 0.7
        te = self:exitTime(x0, y0, vx, vy, g, half, half)
        tries = tries + 1
      end
      local c = { texture = t, color = self:paint(t, Cn, "BLEND"), born = born, x0 = x0, y0 = y0, vx = vx, vy = vy, g = g,
        half = half, life = life, stop = born + math.min(life, te), frames = frames, phase = frames * jackpot.Random(),
        spin = Cn.Spin or jackpot.COIN_SPIN }
      table.insert(self.coins, c)
      self.clear = math.max(self.clear, c.stop)
    end
  end
  if Jp ~= nil and Jp.Glint ~= nil then
    local spec = { BlendMode = "ADD", Color = Jp.GlintColor, Alpha = Jp.Alpha }
    local W = Cb.Window
    for i = 1, Jp.Glints or 0 do
      local t = self:take(LAYERS.glint)
      local g = { texture = t, color = self:paint(t, spec, "ADD", nil, Jp.Glint),
        size = between(Jp.GlintSize or { 14, 24 }) * s, turn = 2 * math.pi * jackpot.Random() }
      if i % 2 == 0 and #self.coins > 0 then
        -- On a coin as it flies.
        local c = self.coins[(i / 2 - 1) % #self.coins + 1]
        g.coin = c
        g.born = c.born + math.max(0, c.stop - c.born - jackpot.GLINT_LIFE) * jackpot.Random()
      else
        -- In the windows as the jackpot bursts.
        g.born = Jp.Time[1] + span(Jp.Time) * jackpot.Random()
        g.u, g.v = W[1] + (W[3] - W[1]) * jackpot.Random(), W[2] + (W[4] - W[2]) * jackpot.Random()
      end
      table.insert(self.glints, g)
      self.clear = math.max(self.clear, g.born + jackpot.GLINT_LIFE)
    end
  end
  if Py ~= nil then
    local P0 = Py.Time[1]
    local st = self:cabinetAt(P0)
    local Tr = Cb.Tray
    local mx, my = self:canvas(st, (Tr[1] + Tr[3]) / 2, (Tr[2] + Tr[4]) / 2)
    -- The rect it grows from: the body's shape, PAY_FROM of the cabinet's size at most.
    local k = (self.w > 0 and self.h > 0) and math.min(jackpot.PAY_FROM * self.cs / self.w,
      jackpot.PAY_FROM * self.cs / self.h, 1) or 0
    local sp = { t0 = P0, sw = self.w * k, sh = self.h * k, mx = mx, my = my }
    self.pay = sp
    -- The overshoot past the body at most Margin either way.
    local ex, ey = (self.w - sp.sw) / 2, (self.h - sp.sh) / 2
    local o = Py.Overshoot or 0
    if ex > EPS then o = math.min(o, self.margin / ex) end
    if ey > EPS then o = math.min(o, self.margin / ey) end
    sp.over = o
    -- Drawn out when its corners would go faster than TRAVEL_SPEED (the steepest smoothstep is 1.5).
    local far = math.sqrt((math.abs(self.cx - mx) + ex) ^ 2 + (math.abs(self.cy - my) + ey) ^ 2)
    sp.time = math.max(span(Py.Time), far * (1 + o) * 1.5 / (jackpot.PAY_RISE * (1 - jackpot.PAY_LAG) * self.most))
    self.payEnd = P0 + sp.time
    self.clear = math.max(self.clear, self.payEnd)
    self.bag = self:take(LAYERS.bag)
    self.bagColor = self:paint(self.bag, Py, "BLEND", nil, nil, "REPEAT", "REPEAT")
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

-- chaseAt returns how far the bulbs' wave has gone at t (radians): CHASE_IDLE a second, eased up to CHASE_FAST over
-- FADE_TIME from the jackpot's start and back over FADE_TIME from its end.
function runProto:chaseAt(t)
  local Jp = self.timing.Jackpot
  local turns = jackpot.CHASE_IDLE * t
  if Jp ~= nil then
    local FT = jackpot.FADE_TIME
    turns = turns + (jackpot.CHASE_FAST - jackpot.CHASE_IDLE)
      * (rampArea(Jp.Time[1], Jp.Time[1] + FT, t) - rampArea(Jp.Time[2], Jp.Time[2] + FT, t))
  end
  return 2 * math.pi * turns
end

function runProto:drawCabinet(t)
  local O = self.timing
  local Cb = O.Cabinet
  local st = self:cabinetAt(t)
  local parts = { self.slot, self.bulbs, self.bulbsB, self.lever, self.glow }
  for _, r in ipairs(self.reels) do
    table.insert(parts, r.crisp)
    table.insert(parts, r.blur)
  end
  if st.alpha <= 0 or self.cs <= 0 then
    for _, p in pairs(parts) do p:Hide() end
    return
  end
  local x0, y1 = self:canvas(st, 0, 0)
  local x1, y0 = self:canvas(st, 1, 1)
  self:rect(self.slot, x0, x1, y0, y1, 0, 1, 0, 1)
  tint(self.slot, self.slotColor, st.alpha)
  -- The bulbs: lit after the cabinet lands, chasing (the two layers crossfading), the gentler of each fade.
  local FT = jackpot.FADE_TIME
  local litAt = Cb.In[1] + jackpot.LIT_AT * span(Cb.In)
  local lit = math.min(st.alpha, ramp(litAt, litAt + FT, t))
  local w = 0.5 + 0.5 * math.sin(self:chaseAt(t))
  local low = jackpot.LOW
  self:rect(self.bulbs, x0, x1, y0, y1, 0, 1, 0, 1)
  tint(self.bulbs, self.bulbColor, math.min(lit, low + (1 - low) * w))
  if self.bulbsB ~= nil then
    self:rect(self.bulbsB, x0, x1, y0, y1, 0, 1, 0, 1)
    tint(self.bulbsB, self.bulbColor, math.min(lit, low + (1 - low) * (1 - w)))
  end
  if self.lever ~= nil then
    local px, py = self:canvas(st, self.pivot[1], self.pivot[2])
    local pts = {}
    local uv = { { 0, 0 }, { 0, 1 }, { 1, 0 }, { 1, 1 } }
    for k, p in ipairs(self:leverCorners(self:leverAt(t))) do
      local x, y = self:canvasOff(st, px, py, p[1], p[2])
      pts[k] = { x = x, y = y, u = uv[k][1], v = uv[k][2] }
    end
    self:quad(self.lever, pts[1], pts[2], pts[3], pts[4])
    tint(self.lever, self.leverColor, st.alpha)
  end
  local W = Cb.Window
  local pad = jackpot.REEL_PAD
  for i, r in ipairs(self.reels) do
    local p, blur = self:reelAt(i, t)
    local n = self.timing.Reels.Symbols
    local l, tp = self:canvas(st, r.x0 - pad, W[2] - pad)
    local rr, b = self:canvas(st, r.x1 + pad, W[4] + pad)
    -- The strip's symbols square: the window's height in symbols, the jackpot's middle at its middle at rest.
    local hv = (W[4] - W[2] + 2 * pad) / (self.reelW + 2 * pad) / n
    local vc = (p + 0.5) / n
    self:rect(r.crisp, l, rr, b, tp, 0, 1, vc - hv / 2, vc + hv / 2)
    tint(r.crisp, r.color, st.alpha)
    local ba = math.min(st.alpha, blur)
    if ba > 0 then
      self:rect(r.blur, l, rr, b, tp, 0, 1, vc - hv / 2, vc + hv / 2)
      tint(r.blur, r.color, ba)
    else
      r.blur:Hide()
    end
  end
  if self.glow ~= nil then
    local a = math.min(st.alpha, self:jackpotEnv(t))
    if a > 0 then
      local gp = jackpot.GLOW_PAD
      local gl, gt = self:canvas(st, math.max(0, W[1] - gp), math.max(0, W[2] - gp))
      local gr, gb = self:canvas(st, math.min(1, W[3] + gp), math.min(1, W[4] + gp))
      self:rect(self.glow, gl, gr, gb, gt, 0, 1, 0, 1)
      tint(self.glow, self.glowColor, a)
    else
      self.glow:Hide()
    end
  end
end

function runProto:drawCoins(t)
  for _, c in ipairs(self.coins) do
    local p = self:coinAt(c, t)
    if p.alpha <= 0 or c.half <= 0 then
      c.texture:Hide()
    else
      local x, y = self:hold(p.x, p.y, c.half, c.half)
      self:rect(c.texture, x - c.half, x + c.half, y - c.half, y + c.half, p.frame / c.frames, (p.frame + 1) / c.frames, 0,
        1)
      tint(c.texture, c.color, p.alpha)
    end
  end
end

function runProto:drawGlints(t)
  local FT, life = jackpot.FADE_TIME, jackpot.GLINT_LIFE
  local st
  for _, g in ipairs(self.glints) do
    local f = (t - g.born) / life
    if f <= 0 or f >= 1 then
      g.texture:Hide()
    else
      local x, y
      if g.coin ~= nil then
        local p = self:coinAt(g.coin, t)
        x, y = p.x - 0.3 * g.coin.half, p.y + 0.3 * g.coin.half
      else
        st = st or self:cabinetAt(t)
        x, y = self:canvas(st, g.u, g.v)
      end
      local half = g.size / 2 * (0.6 + 0.4 * math.sin(math.pi * f))
      half = math.min(half, math.max(0, math.min(self.xr - self.xl, self.yt - self.yb) / (2 * math.sqrt(2))))
      local reach = half * math.sqrt(2)
      x, y = self:hold(x, y, reach, reach)
      -- Never stronger than what it lies on: its coin, or the cabinet (both fade by time; the gentler is taken).
      local host = g.coin ~= nil and self:coinAt(g.coin, t).alpha or (st or self:cabinetAt(t)).alpha
      local a = math.min(ramp(g.born, g.born + FT, t), 1 - ramp(g.born + life - FT, g.born + life, t), host)
      if half <= 0 or a <= 0 then
        g.texture:Hide()
      else
        self:turned(g.texture, x, y, half, g.turn + 2 * f)
        tint(g.texture, g.color, a)
      end
    end
  end
end

function runProto:drawBag(t)
  local O = self.timing
  local Py = O.Payout
  local a = math.min(ramp(Py.Time[1], Py.Time[1] + jackpot.FADE_TIME, t), 1 - ramp(O.Away[1], O.Away[2], t))
  local l, r, b, tp = self:payRect(t)
  if a <= 0 or r - l <= 1e-9 or tp - b <= 1e-9 then
    self.bag:Hide()
    return
  end
  -- Its art where it lies at rest, carried as it grows (so at rest it is what the panel shows).
  local tile = Py.Tile and Py.Tile * self.s
  local u0, v0 = self:art(self.bodyLeft, self.bodyTop, tile)
  local u1, v1 = self:art(self.right, self.bottom, tile)
  self:quad(self.bag, { x = l, y = tp, u = u0, v = v0 }, { x = l, y = b, u = u0, v = v1 },
    { x = r, y = tp, u = u1, v = v0 }, { x = r, y = b, u = u1, v = v1 })
  tint(self.bag, self.bagColor, a)
end

function runProto:drawOpen(t)
  if self.timing.Cabinet == nil then
    return
  end
  self:drawCabinet(t)
  if self.bag ~= nil then
    self:drawBag(t)
  end
  self:drawCoins(t)
  self:drawGlints(t)
end

-- ===== The close =====

-- rocketAt returns the rocket at t (unmirrored): its nose (x, y), its heading (ang, radians: the way its nose points),
-- its strength and its thrust (1 on average, stalling and surging).
function runProto:rocketAt(t)
  local rk = self.rk
  local tau = clamp((t - rk.t0) / rk.dur, 0, 1)
  local k = jackpot.SPUTTERS
  local p = tau - jackpot.SPUTTER * math.sin(2 * math.pi * k * tau) / (2 * math.pi * k)
  local thrust = 1 - jackpot.SPUTTER * math.cos(2 * math.pi * k * tau)
  local die = 1 - tau
  local wob = rk.wobble * math.sin(2 * math.pi * jackpot.WOBBLES * tau) * die
  local tilt = jackpot.WOBBLE_TILT * math.cos(2 * math.pi * jackpot.WOBBLES * tau) * die * (rk.wobble > 0 and 1 or 0)
  local mx = rk.sx + (rk.ex - rk.sx) * p + rk.nx * wob
  local my = rk.sy + (rk.ey - rk.sy) * p + rk.ny * wob
  local ang = rk.ang + tilt
  local FT = jackpot.FADE_TIME
  return { x = mx + rk.ac * math.cos(ang), y = my + rk.ac * math.sin(ang), ang = ang, thrust = thrust,
    alpha = math.min(ramp(rk.t0, rk.t0 + FT, t), 1 - ramp(self.hit, self.hit + FT, t)) }
end

-- pieceAt returns a cell's four corners at t (unmirrored; UL, LL, UR, LR of its art), trembling before it is flung,
-- then thrown, turning, falling and shrinking until its path ends.
function runProto:pieceAt(c, t)
  local out = {}
  if t < c.tf then
    -- Trembling as the rocket nears, still again as it hits (so a cell flung from rest never jumps).
    local R = jackpot.RUMBLE
    local amp = self.shakeAmp * math.min(ramp(self.hit - R, self.hit - R / 2, t), 1 - ramp(self.hit - R / 2, self.hit, t))
    local ox = amp * math.sin(2 * math.pi * 23 * t + c.phase)
    local oy = amp * math.cos(2 * math.pi * 19 * t + c.phase)
    for k = 1, 4 do
      out[k] = { x = c.c[k].x + ox, y = c.c[k].y + oy, u = c.c[k].u, v = c.c[k].v }
    end
    return out
  end
  return self:flung(c, c.k, math.min(t, c.stop) - c.tf, out)
end

-- flung returns a cell's corners tau after it is flung, its throw, fall and turn slowed by k.
function runProto:flung(c, k, tau, out)
  out = out or {}
  local x = c.mx + k * c.vx * tau
  local y = c.my + k * c.vy * tau - k * c.g * tau * tau / 2
  local a = k * c.spin * tau
  local ca, sa = math.cos(a), math.sin(a)
  local sc = 1 - (1 - jackpot.DEBRIS_SHRINK) * clamp(tau / c.life, 0, 1)
  for i = 1, 4 do
    local dx, dy = (c.c[i].x - c.mx) * sc, (c.c[i].y - c.my) * sc
    -- Into the corner tables already there (reach steps every cell 32 times or more as the close begins).
    local p = out[i] or {}
    p.x, p.y, p.u, p.v = x + dx * ca - dy * sa, y + dx * sa + dy * ca, c.c[i].u, c.c[i].v
    out[i] = p
  end
  return out
end

-- reach returns how long a cell flung with its throw, fall and turn slowed by k keeps every corner inside the body
-- grown by Margin, up to upto: the last of DEBRIS_STEPS steps it was whole inside (for cells on the border only).
local DEBRIS_STEPS = 16
local corners4 = {}
function runProto:reach(c, k, upto)
  for i = 1, DEBRIS_STEPS do
    local tau = upto * i / DEBRIS_STEPS
    self:flung(c, k, tau, corners4)
    for _, p in ipairs(corners4) do
      if p.x < self.xl - EPS or p.x > self.xr + EPS or p.y < self.yb - EPS or p.y > self.yt + EPS then
        return upto * (i - 1) / DEBRIS_STEPS
      end
    end
  end
  return upto
end

-- rainAt returns a raindrop at t (unmirrored): its middle, its strength (of its own) and its pose.
function runProto:rainAt(c, t)
  local FT = jackpot.FADE_TIME
  local a = 0
  if t >= c.born and t < c.gone then
    a = math.min(ramp(c.born, c.born + FT, t), 1 - ramp(c.gone - FT, c.gone, t))
  end
  local y
  if t <= c.land then
    local tau = math.max(0, t - c.born)
    y = c.y0 + c.vy * tau - c.g * tau * tau / 2
  else
    y = c.rest
    for _, h in ipairs(c.hops) do
      if t > h[1] and t < h[2] then
        local tau = t - h[1]
        y = c.rest + h[3] * tau - c.g * tau * tau / 2
      end
    end
  end
  local frame = 0
  if t < c.settled then
    frame = math.floor(c.phase + c.spin * math.max(0, t - c.born)) % c.frames
  end
  return { x = c.x, y = math.max(y, c.rest), alpha = a, frame = frame }
end

-- makePuff makes a smoke puff (its colors cycled by i), born at born from x0, y0, heading dx, dy (a unit), size times
-- its own size.
function runProto:makePuff(Sm, i, born, x0, y0, dx, dy, size)
  local names = Sm.Colors or { "White" }
  local t = self:take(LAYERS.smoke)
  local p = { texture = t, color = self:paint(t, Sm, "BLEND", names[(i - 1) % #names + 1]), born = born, x0 = x0,
    y0 = y0, dx = dx, dy = dy, size = between(Sm.Size) * self.s * (size or 1), life = lifeOf(Sm.Life),
    turn = 2 * math.pi * jackpot.Random(), spin = (jackpot.Random() - 0.5) * 2 }
  table.insert(self.puffs, p)
  self.clear = math.max(self.clear, p.born + p.life)
  return p
end

-- planRocket works out the rocket's flight over the body (unmirrored): its length, where it starts, how long it flies
-- (drawn out where it would go faster than TRAVEL_SPEED) and when it hits; and when the blast is, after it.
function runProto:planRocket()
  local C = self.timing
  local Rk, Bl = C.Rocket, C.Blast
  local s, most = self.s, self.most
  -- The rocket: its length, its flame at its longest, its wobble; flown so it hits the middle with its nose, its whole
  -- reach (from the middle of what it draws) inside the body grown by Margin all the way.
  local A, F = jackpot.ROCKET_ASPECT, jackpot.FLAME_ASPECT
  local nose, tail = Rk.Nose or jackpot.NOSE, Rk.Tail or jackpot.TAIL
  local wob = (Rk.Wobble or 0) * s
  local flameMost = jackpot.FLAME_LONG * 1.1
  -- Along its way from its nose (forward positive), per unit of its length: the art from nose to nose - 1, the flame
  -- from its tail back.
  local front, back = nose, math.min(nose - 1, nose - tail - flameMost)
  local mid = (front + back) / 2
  local reachPer = math.sqrt(((front - back) / 2) ^ 2 + (math.max(A, flameMost * F) / 2) ^ 2) + math.abs(mid)
  local room = math.max(0, math.min(self.w, self.h) / 2 + self.margin - wob)
  local len = math.max(0, math.min(Rk.Size * s, (Rk.MaxShare or jackpot.ROCKET_SHARE) * self.least, room / reachPer))
  local R = math.sqrt(((front - back) / 2 * len) ^ 2 + (math.max(A, flameMost * F) / 2 * len) ^ 2) + wob
  -- Its middle starts at the outer top corner, held in by its reach; its nose ends on the body's middle.
  local sx = clamp(self.right, self.xl + R, math.max(self.xl + R, self.xr - R))
  local sy = clamp(self.bodyTop, self.yb + R, math.max(self.yb + R, self.yt - R))
  if self.xl + R > self.xr - R then sx = self.cx end
  if self.yb + R > self.yt - R then sy = self.cy end
  local dx, dy = self.cx - sx, self.cy - sy
  local dl = math.sqrt(dx * dx + dy * dy)
  if dl < EPS then
    dx, dy, dl = -1, -1, math.sqrt(2)
  end
  dx, dy = dx / dl, dy / dl
  -- Its middle mid of its length behind its nose: it ends there.
  local ac = -mid * len
  local ex, ey = self.cx - ac * dx, self.cy - ac * dy
  local D = math.sqrt((ex - sx) ^ 2 + (ey - sy) ^ 2)
  -- Drawn out when its nose would go faster than TRAVEL_SPEED: its way at the fastest of its sputter, its wobble across
  -- and its tilt turning its nose about its middle.
  local W2 = 2 * math.pi * jackpot.WOBBLES + 1
  local dur = math.max(span(Rk.Time), math.sqrt(((1 + jackpot.SPUTTER) * D) ^ 2
    + (wob * W2 + math.abs(ac) * jackpot.WOBBLE_TILT * W2) ^ 2) / most)
  self.rk = { t0 = Rk.Time[1], dur = dur, sx = sx, sy = sy, ex = ex, ey = ey, nx = -dy, ny = dx, ang = math.atan2(dy, dx),
    ac = ac, len = len, wobble = wob, nose = nose, tail = tail }
  self.hit = Rk.Time[1] + dur
  self.delay = self.hit - Rk.Time[2]
  self.blastFrom, self.blastTo = Bl.Time[1] + self.delay, Bl.Time[2] + self.delay
end

function runProto:beginClose()
  local C = self.timing
  local Bd, Rk, Bl, Db, Rn, Sm = C.Body, C.Rocket, C.Blast, C.Debris, C.Rain, C.Smoke
  if Bd == nil or Rk == nil or Bl == nil or Db == nil then
    return
  end
  local s, FT, most = self.s, jackpot.FADE_TIME, self.most
  -- The lattice: about Cell across, at most MAX_CELLS (larger, near square), one cell for a body of nothing.
  local cols, rows = 1, 1
  if self.w > 0 and self.h > 0 then
    local size = Bd.Cell * s
    cols, rows = math.max(1, math.floor(self.w / size + 0.5)), math.max(1, math.floor(self.h / size + 0.5))
    if cols * rows > jackpot.MAX_CELLS then
      size = math.sqrt(self.w * self.h / jackpot.MAX_CELLS)
      repeat
        cols, rows = math.max(1, math.floor(self.w / size)), math.max(1, math.floor(self.h / size))
        size = size * 1.02
      until cols * rows <= jackpot.MAX_CELLS
    end
  end
  local cw, ch = self.w / cols, self.h / rows
  local J = Bd.Jitter or 0
  local tile = Bd.Tile and Bd.Tile * s
  local verts = {}
  for j = 0, rows do
    verts[j] = {}
    for i = 0, cols do
      local x, y = self.bodyLeft + i * cw, self.bodyTop - j * ch
      if i > 0 and i < cols then x = x + (2 * jackpot.Random() - 1) * J * cw end
      if j > 0 and j < rows then y = y + (2 * jackpot.Random() - 1) * J * ch end
      local u, v = self:art(x, y, tile)
      verts[j][i] = { x = x, y = y, u = u, v = v }
    end
  end
  self:planRocket()
  local delay = self.delay
  self.rocket = self:take(LAYERS.rocket)
  self.rocketColor = self:paint(self.rocket, Rk, "BLEND")
  self.flame = self:take(LAYERS.flame)
  self.flameColor = self:paint(self.flame, { BlendMode = "ADD", Color = Rk.FlameColor or Rk.Color, Alpha = Rk.Alpha },
    "ADD", nil, Rk.Flame)
  -- The blast: its ring's reach Size of the half diagonal, held to the body grown by Margin.
  local diag = math.sqrt(self.w * self.w + self.h * self.h) / 2
  self.ringR = math.max(0, math.min((Bl.Size or 1) * diag, math.min(self.w, self.h) / 2 + self.margin))
  self.flash = self:take(LAYERS.flash)
  self.flashColor = self:paint(self.flash, { BlendMode = "ADD", Color = Bl.Color, Alpha = Bl.Alpha }, "ADD", nil,
    Bl.Flash)
  self.ring = self:take(LAYERS.ring)
  self.ringColor = self:paint(self.ring, { BlendMode = "ADD", Color = Bl.RingColor or Bl.Color, Alpha = Bl.Alpha }, "ADD",
    nil, Bl.Ring)
  self.shakeAmp = (Bl.Shake or 0) * s
  self.clear = math.max(self.clear, self.blastTo, self.hit + FT)
  -- The cells, each flung from the middle as the blast reaches it.
  local far = 0
  local cells = {}
  for j = 1, rows do
    for i = 1, cols do
      local c = { c = { verts[j - 1][i - 1], verts[j][i - 1], verts[j - 1][i], verts[j][i] } }
      c.mx = (c.c[1].x + c.c[2].x + c.c[3].x + c.c[4].x) / 4
      c.my = (c.c[1].y + c.c[2].y + c.c[3].y + c.c[4].y) / 4
      c.dist = math.sqrt((c.mx - self.cx) ^ 2 + (c.my - self.cy) ^ 2)
      far = math.max(far, c.dist)
      table.insert(cells, c)
    end
  end
  local fly = Db.Fly or { 200, 420 }
  for _, c in ipairs(cells) do
    local frac = far > 0 and c.dist / far or 0
    c.texture = self:take(LAYERS.cell)
    c.color = self:paint(c.texture, Bd, "BLEND", nil, nil, "REPEAT", "REPEAT")
    c.tf = self.hit + jackpot.RING_LAG * frac
    c.phase = 2 * math.pi * jackpot.Random()
    local ux, uy = 0, 1
    if c.dist > EPS then ux, uy = (c.mx - self.cx) / c.dist, (c.my - self.cy) / c.dist end
    local v = between(fly) * s * (1.15 - 0.3 * frac)
    local vx, vy = ux * v, uy * v + jackpot.DEBRIS_UP * v
    -- Thrown no faster, falling no faster, than TRAVEL_SPEED keeps it, across and down together.
    local vl = math.sqrt(vx * vx + vy * vy)
    if vl > 0.5 * most then vx, vy = vx * 0.5 * most / vl, vy * 0.5 * most / vl end
    c.life = lifeOf(Db.Life)
    c.vx, c.vy = vx, vy
    c.g = math.min((Db.Gravity or 0) * s, 0.5 * most / c.life)
    c.spin = (jackpot.Random() < 0.5 and -1 or 1) * math.rad(Db.Spin or 0) * (0.6 + 0.8 * jackpot.Random())
    -- Its path ends where a circle round it (to its farthest corner: turned and shrunk, no corner goes past it) would
    -- leave the body grown by Margin; its throw, fall and turn slowed together where that would come within 2
    -- FADE_TIME, so it flies whole at least FADE_TIME (at none it shrinks and turns where it lay). Worked out at once:
    -- the circle's middle goes k (vx t, vy t - g t^2 / 2), so the most k that keeps it in for 2 FADE_TIME is each side's
    -- room over the farthest it goes that way (review 6: stepping every corner took 10 ms as a close began).
    local r = 0
    for _, p in ipairs(c.c) do r = math.max(r, math.sqrt((p.x - c.mx) ^ 2 + (p.y - c.my) ^ 2)) end
    local least = math.min(c.life, 2 * FT)
    local l, rt, b, tp = self.xl + r, self.xr - r, self.yb + r, self.yt - r
    local k = 1
    c.byCircle = not (c.mx < l - EPS or c.mx > rt + EPS or c.my < b - EPS or c.my > tp + EPS)
    if not c.byCircle then
      -- A cell on the border, its circle already past the edge: its corners themselves, stepped, its throw, fall and
      -- turn halved until they stay in for 2 FADE_TIME (second review 3: by the circle alone none of these flew).
      local lo, hi = 0, 1
      if self:reach(c, 1, least) >= least then
        lo = 1
      else
        for _ = 1, 8 do
          local m = (lo + hi) / 2
          if self:reach(c, m, least) >= least then lo = m else hi = m end
        end
      end
      k = lo
    else
      if vx > 0 then k = math.min(k, (rt - c.mx) / (vx * least)) elseif vx < 0 then k = math.min(k, (l - c.mx) / (vx * least)) end
      local apex = c.g > 0 and clamp(vy / c.g, 0, least) or (vy > 0 and least or 0)
      local up = vy * apex - c.g * apex * apex / 2
      local down = math.min(0, vy * least - c.g * least * least / 2)
      if up > 0 then k = math.min(k, (tp - c.my) / up) end
      if down < 0 then k = math.min(k, (b - c.my) / down) end
      k = clamp(k, 0, 1)
    end
    local te = c.life
    if k > 0 and c.byCircle then
      te = math.max(least, self:exitTime(c.mx, c.my, k * vx, k * vy, k * c.g, r, r))
    elseif k > 0 then
      te = math.max(least, self:reach(c, k, c.life))
    end
    c.k, c.stop = k, c.tf + math.min(c.life, te)
    self.clear = math.max(self.clear, c.stop)
    table.insert(self.cells, c)
  end
  -- The rain.
  if Rn ~= nil then
    self.rainFrom, self.rainTo = Rn.Time[1] + delay, Rn.Time[2] + delay
    local frames = Rn.Frames or 1
    local g = (Rn.Gravity or 0) * s
    local glintSpec = Rn.Glint and { BlendMode = "ADD", Color = Rn.GlintColor, Alpha = Rn.Alpha } or nil
    local drops = {}
    for i = 1, Rn.Count do
      local t = self:take(LAYERS.rain)
      local c = { texture = t, color = self:paint(t, Rn, "BLEND"), frames = frames, phase = frames * jackpot.Random(),
        spin = Rn.Spin or jackpot.COIN_SPIN, hops = {} }
      if glintSpec ~= nil then
        c.glint = self:take(LAYERS.sparkle)
        c.glintColor = self:paint(c.glint, glintSpec, "ADD", nil, Rn.Glint)
      end
      c.born = self.rainFrom + (self.rainTo - self.rainFrom) * (i - 1 + jackpot.Random()) / Rn.Count
      c.half = math.max(0, math.min(between(Rn.Size) * s / 2, (self.xr - self.xl) / 2, (self.yt - self.yb) / 4))
      local spread = (jackpot.Random() + jackpot.Random() - 1) * jackpot.RAIN_SPREAD * self.w
      c.x = self.w >= 2 * c.half and clamp(self.cx + spread, self.bodyLeft + c.half, self.right - c.half) or self.cx
      c.y0 = self.yt - c.half
      c.vy = -between(jackpot.RAIN_SPEED) * s
      c.g = g
      table.insert(drops, c)
      table.insert(self.rain, c)
    end
    local heapMost = jackpot.HEAP_MOST * self.h
    local cap = 0.9 * most
    -- fall returns how a raindrop lands to rest at rest: its gravity (eased where it would fall faster than TRAVEL_SPEED
    -- keeps it), when it lands and how fast.
    local function fall(c, rest)
      local drop = math.max(0, c.y0 - rest)
      local gg = g
      if drop > 0 and c.vy * c.vy + 2 * gg * drop > cap * cap then
        gg = math.max(0, (cap * cap - c.vy * c.vy) / (2 * drop))
      end
      local tau = gg > 0 and (c.vy + math.sqrt(c.vy * c.vy + 2 * gg * drop)) / gg or drop / -c.vy
      return gg, c.born + tau, -c.vy + gg * tau
    end
    -- landing returns where and when a raindrop lands among the coins landed so far: on the floor, or on every one of
    -- them under it, still bouncing or not (a little heap, HEAP of a coin up for each). It never lands on a coin in the
    -- air or not yet down: it lands once every bounce of the coins under it has ended (its fall started that much
    -- later); landing on coins it clinks and stays (no bounce), so no wait is longer than one bounce off the floor
    -- (second review 1: a coin landed beside one still bouncing, which then dropped back into it). Where the heap
    -- under it is at its most (HEAP_MOST of the body's height) it falls instead at the nearest spot along the body
    -- where it rests lower, else the lowest, its x moved before its fall starts (third review 1: held at the most, it
    -- rested inside the coin under it); it returns that x too.
    local function landing(c, landed)
      local floor = self.bottom + c.half
      local top = math.min(floor + heapMost, c.y0)
      local function on(x)
        local r, l = math.min(floor, top), {}
        for _, o in ipairs(landed) do
          if math.abs(o.x - x) < 0.8 * (o.half + c.half) then
            table.insert(l, o)
            r = math.max(r, o.rest + jackpot.HEAP * (o.half + c.half))
          end
        end
        return r, l
      end
      local x = c.x
      local rest, list = on(x)
      if rest > top + 1e-9 then
        local lo, hi = self.bodyLeft + c.half, self.right - c.half
        local stride = math.max(0.25 * c.half, (hi - lo) / 400, 1e-3)
        local k, found = 1, false
        while not found and (x - k * stride >= lo - 1e-9 or x + k * stride <= hi + 1e-9) do
          for _, side in ipairs({ -1, 1 }) do
            local sx = x + side * k * stride
            if not found and sx >= lo - 1e-9 and sx <= hi + 1e-9 then
              local r, l = on(sx)
              if r < rest - 1e-9 then
                c.spotX, rest, list = sx, r, l
                found = r <= top + 1e-9
              end
            end
          end
          k = k + 1
        end
        x = c.spotX or x
        c.spotX = nil
      end
      rest = math.min(rest, c.y0)
      local _, at = fall(c, rest)
      -- Again until none of them is in the air then (it only gets later, at most to the end of their bounces).
      local land, moved = at, true
      while moved do
        moved = false
        for _, o in ipairs(list) do
          local t = math.max(land, o.land)
          for _, h in ipairs(o.hops) do
            if t >= h[1] and t < h[2] then
              t = h[2]
              break
            end
          end
          if t > land then land, moved = t, true end
        end
      end
      return rest, list, at, land, x
    end
    -- Settled in the order they land (one landing later never props up one before it).
    local landed, pending = {}, {}
    for _, c in ipairs(drops) do table.insert(pending, c) end
    while #pending > 0 do
      local pick, pickRest, pickUnder, pickAt, pickLand, pickX
      for i, c in ipairs(pending) do
        local rest, list, at, land, x = landing(c, landed)
        if pickLand == nil or land < pickLand then
          pick, pickRest, pickUnder, pickAt, pickLand, pickX = i, rest, list, at, land, x
        end
      end
      local c = table.remove(pending, pick)
      c.rest, c.under, c.x = pickRest, pickUnder, pickX
      c.born = c.born + (pickLand - pickAt)
      local vl
      c.g, c.land, vl = fall(c, c.rest)
      -- Its bounces, Bounce of its speed each, while gravity can bring it back.
      local at, v = c.land, vl
      -- Never higher than it fell from (a heap or a body of nothing near the top).
      local headroom = math.max(0, c.y0 - c.rest)
      for _ = 1, #c.under > 0 and 0 or jackpot.RAIN_BOUNCES do
        v = math.min(v * (Rn.Bounce or 0), math.sqrt(2 * c.g * headroom))
        if c.g <= 0 or v * v / (2 * c.g) < 0.5 * s then break end
        local air = 2 * v / c.g
        table.insert(c.hops, { at, at + air, v })
        at = at + air
      end
      c.settled = at
      c.fadeAt = at + (Rn.Settle or 0)
      c.gone = c.fadeAt + FT
      -- None of the coins under it fades before it (review 3: it hung in the air over them).
      local function lift(o, from)
        if o.fadeAt < from then
          o.fadeAt, o.gone = from, from + FT
          for _, u in ipairs(o.under) do lift(u, from) end
        end
      end
      for _, u in ipairs(c.under) do lift(u, c.fadeAt) end
      table.insert(landed, c)
    end
    for _, c in ipairs(self.rain) do
      self.clear = math.max(self.clear, c.gone, c.land + jackpot.GLINT_LIFE)
    end
  end
  -- The smoke: a trail behind the rocket, then fumes from the blast.
  if Sm ~= nil then
    local trail = math.floor(Sm.Count * jackpot.TRAIL)
    for i = 1, Sm.Count do
      if i <= trail then
        local born = self.rk.t0 + (self.hit - self.rk.t0) * (i - 0.5) / trail
        local r = self:rocketAt(born)
        local tx = r.x - math.cos(r.ang) * (self.rk.nose - self.rk.tail) * -self.rk.len
        local ty = r.y - math.sin(r.ang) * (self.rk.nose - self.rk.tail) * -self.rk.len
        local hx, hy = heading(r.ang + math.pi + (jackpot.Random() - 0.5))
        self:makePuff(Sm, i, born, tx, ty, hx, hy, 0.6)
      else
        local born = self.hit + jackpot.FUME_SPREAD * jackpot.Random()
        local hx, hy = heading(2 * math.pi * jackpot.Random())
        local off = 0.15 * self.least * jackpot.Random()
        self:makePuff(Sm, i, born, self.cx + hx * off, self.cy + hy * off, hx, hy)
      end
    end
  end
end

-- bound returns when the run's last part will have gone at the latest, from its body and numbers alone (nothing taken):
-- coins born by the end of their burst living their longest, the payout drawn out at its farthest, the debris flung
-- last living its longest, the rain's last drop falling its slowest from the top to the bottom line and bouncing its
-- highest.
function runProto:bound()
  local O, FT, s = self.timing, jackpot.FADE_TIME, self.s
  local last = 0
  local function at(t)
    last = math.max(last, t)
  end
  if self.phase == "Open" then
    local Cb, Jp, Cn, Py = O.Cabinet, O.Jackpot, O.Coins, O.Payout
    if Cb == nil then
      return last
    end
    if Jp ~= nil then
      at(Jp.Time[2] + jackpot.GLINT_LIFE)
      if Cn ~= nil then
        local burst = clamp(Cb.Out[2] - FT - Jp.Time[1], 0, jackpot.COIN_BURST)
        at(Jp.Time[1] + burst + math.max(lifeMost(Cn.Life), jackpot.GLINT_LIFE))
      end
    end
    if Py ~= nil then
      at(Py.Time[2])
      if self.most > 0 then
        local m = self.margin
        local far = math.sqrt((self.w + m) ^ 2 + (self.h + m) ^ 2)
        at(Py.Time[1] + far * (1 + (Py.Overshoot or 0)) * 1.5
          / (jackpot.PAY_RISE * (1 - jackpot.PAY_LAG) * self.most))
      end
    end
    return last
  end
  local Bd, Rk, Bl, Db, Rn, Sm = O.Body, O.Rocket, O.Blast, O.Debris, O.Rain, O.Smoke
  if Bd == nil or Rk == nil or Bl == nil or Db == nil then
    return last
  end
  self:planRocket()
  at(self.blastTo)
  at(self.hit + FT)
  at(self.hit + jackpot.RING_LAG + lifeMost(Db.Life))
  if Sm ~= nil then
    at(self.hit + jackpot.FUME_SPREAD + lifeMost(Sm.Life))
  end
  if Rn ~= nil then
    local to = Rn.Time[2] + self.delay
    local drop = math.max(0, self.yt - self.bottom)
    local cap = 0.9 * self.most
    local slowest, glint, bounce = 0, 0, 0
    for _, speed in ipairs(jackpot.RAIN_SPEED) do
      local v = speed * s
      local g = (Rn.Gravity or 0) * s
      if drop > 0 and v * v + 2 * g * drop > cap * cap then
        g = math.max(0, (cap * cap - v * v) / (2 * drop))
      end
      local fall = g > 0 and (-v + math.sqrt(v * v + 2 * g * drop)) / g or (v > 0 and drop / v or 0)
      local air, w = 0, v + g * fall
      for _ = 1, jackpot.RAIN_BOUNCES do
        w = math.min(w * (Rn.Bounce or 0), math.sqrt(2 * g * drop))
        if g > 0 then air = air + 2 * w / g end
      end
      slowest = math.max(slowest, fall + air)
      bounce = math.max(bounce, air)
      glint = math.max(glint, fall)
    end
    -- A drop may start late by as long as the coins under it bounce (it lands as they come to rest).
    at(to + slowest + bounce + (Rn.Settle or 0) + FT)
    at(to + bounce + glint + jackpot.GLINT_LIFE)
  end
  return last
end

-- drawPuffs draws smoke: swelling to Growth, rising and drifting out its own way (outQuad), turning, in over
-- FADE_TIME and out over the last half of its life, kept in the body grown by Margin by its size, no more than largest
-- across.
function runProto:drawPuffs(Sm, t, strength, largest)
  local s = self.s
  local growth = Sm.Growth or GROWTH
  local most = math.max(0, largest / 2)
  local FT = jackpot.FADE_TIME
  for _, p in ipairs(self.puffs) do
    local f = (t - p.born) / p.life
    if f <= 0 or f >= 1 then
      p.texture:Hide()
    else
      local k = 1 - (1 - f) ^ 2
      local half = math.min(p.size * (1 + (growth - 1) * k) / 2, most)
      local reach = half * math.sqrt(2)
      local x, y = self:hold(p.x0 + p.dx * (Sm.Drift or 0) * s * k, p.y0 + p.dy * (Sm.Drift or 0) * s * k
        + (Sm.Rise or 0) * s * k, reach, reach)
      local a = math.min(ramp(p.born, p.born + FT, t), 1 - ramp(p.born + p.life / 2, p.born + p.life, t)) * strength
      if a <= 0 or half <= 0 then
        p.texture:Hide()
      else
        self:turned(p.texture, x, y, half, p.turn + p.spin * f)
        tint(p.texture, p.color, a)
      end
    end
  end
end

function runProto:drawCells(t)
  local Bd = self.timing.Body
  local FT = jackpot.FADE_TIME
  local up = ramp(Bd.In[1], Bd.In[2], t)
  for _, c in ipairs(self.cells) do
    local a = t < c.tf and up or 1 - ramp(c.stop - FT, c.stop, t)
    if a <= 0 or t >= c.stop then
      c.texture:Hide()
    else
      local pts = self:pieceAt(c, t)
      -- Held whole inside the body grown by Margin (its path ends there: a backstop between its steps).
      local l, r, b, tp = math.huge, -math.huge, math.huge, -math.huge
      for _, p in ipairs(pts) do
        l, r, b, tp = math.min(l, p.x), math.max(r, p.x), math.min(b, p.y), math.max(tp, p.y)
      end
      local ox = (l < self.xl and self.xl - l or 0) + (r > self.xr and self.xr - r or 0)
      local oy = (b < self.yb and self.yb - b or 0) + (tp > self.yt and self.yt - tp or 0)
      for _, p in ipairs(pts) do
        p.x, p.y = p.x + ox, p.y + oy
      end
      self:quad(c.texture, pts[1], pts[2], pts[3], pts[4])
      tint(c.texture, c.color, a * self.strength)
    end
  end
end

function runProto:drawRocket(t)
  local rk = self.rk
  local r = self:rocketAt(t)
  if r.alpha <= 0 or rk.len <= 0 then
    self.rocket:Hide()
    self.flame:Hide()
    return
  end
  local fx, fy = math.cos(r.ang), math.sin(r.ang)
  -- The art's up: its left (its nose) along its way, its top to the left of it.
  local ux, uy = fy, -fx
  local len, A = rk.len, jackpot.ROCKET_ASPECT
  local function at(u, v)
    local along, up = (rk.nose - u) * len, (0.5 - v) * len * A
    return { x = r.x + fx * along + ux * up, y = r.y + fy * along + uy * up, u = u, v = v }
  end
  self:quad(self.rocket, at(0, 0), at(0, 1), at(1, 0), at(1, 1))
  tint(self.rocket, self.rocketColor, r.alpha * self.strength)
  -- The flame out of its tail: longer with its thrust, flickering.
  local root = at(rk.tail, 0.5)
  local fl = jackpot.FLAME_LONG * len * (0.75 + 0.25 * r.thrust / (1 + jackpot.SPUTTER) + 0.1 * math.sin(2 * math.pi * 11 * t))
  local flick = 0.78 + 0.1 * math.sin(2 * math.pi * 5.3 * t) + 0.06 * math.sin(2 * math.pi * 8.1 * t + 1)
  local fw = fl * jackpot.FLAME_ASPECT
  local function fat(u, v)
    local back, up = u * fl, (0.5 - v) * fw
    return { x = root.x - fx * back + ux * up, y = root.y - fy * back + uy * up, u = u, v = v }
  end
  self:quad(self.flame, fat(0, 0), fat(0, 1), fat(1, 0), fat(1, 1))
  tint(self.flame, self.flameColor, math.min(r.alpha, flick) * self.strength)
end

-- blastAt returns the blast's strength at t (in over FADE_TIME from its start, out over the rest) and how far it has
-- gone (0 to 1).
function runProto:blastAt(t)
  local FT = jackpot.FADE_TIME
  local b0, b1 = self.blastFrom, self.blastTo
  local x = clamp((t - b0) / (b1 - b0), 0, 1)
  if t <= b0 or t >= b1 then
    return 0, x
  end
  return math.min(ramp(b0, b0 + FT, t), 1 - ramp(b0 + FT, b1, t)), x
end

function runProto:drawBlast(t)
  local a, x = self:blastAt(t)
  if a <= 0 or self.ringR <= 0 then
    self.flash:Hide()
    self.ring:Hide()
    return
  end
  local r = self.ringR * (jackpot.RING_FROM + (1 - jackpot.RING_FROM) * (1 - (1 - x) ^ 2))
  self:rect(self.ring, self.cx - r, self.cx + r, self.cy - r, self.cy + r, 0, 1, 0, 1)
  tint(self.ring, self.ringColor, a * self.strength)
  local f = self.ringR * jackpot.FLASH_SHARE * (0.6 + 0.4 * x)
  self:rect(self.flash, self.cx - f, self.cx + f, self.cy - f, self.cy + f, 0, 1, 0, 1)
  tint(self.flash, self.flashColor, a * self.strength)
end

function runProto:drawRain(t)
  local FT, life = jackpot.FADE_TIME, jackpot.GLINT_LIFE
  for _, c in ipairs(self.rain) do
    local p = self:rainAt(c, t)
    if p.alpha <= 0 or c.half <= 0 then
      c.texture:Hide()
    else
      self:rect(c.texture, c.x - c.half, c.x + c.half, p.y - c.half, p.y + c.half, p.frame / c.frames,
        (p.frame + 1) / c.frames, 0, 1)
      tint(c.texture, c.color, p.alpha * self.strength)
    end
    if c.glint ~= nil then
      local f = (t - c.land) / life
      -- Never stronger than its coin, nor after it (second review 2).
      local a = math.min(ramp(c.land, c.land + FT, t), 1 - ramp(c.land + life - FT, c.land + life, t), p.alpha)
      local half = c.half * 1.1 * (0.6 + 0.4 * math.sin(math.pi * clamp(f, 0, 1)))
      half = math.min(half, math.max(0, math.min(self.xr - self.xl, self.yt - self.yb) / (2 * math.sqrt(2))))
      if f <= 0 or f >= 1 or a <= 0 or half <= 0 then
        c.glint:Hide()
      else
        local reach = half * math.sqrt(2)
        local x, y = self:hold(c.x - 0.35 * c.half, p.y + 0.35 * c.half, reach, reach)
        self:turned(c.glint, x, y, half, 2 * f)
        tint(c.glint, c.glintColor, a * self.strength)
      end
    end
  end
end

function runProto:drawClose(t)
  if self.rk == nil then
    return
  end
  self:drawCells(t)
  self:drawRocket(t)
  self:drawBlast(t)
  self:drawRain(t)
  local Sm = self.timing.Smoke
  if Sm ~= nil then
    self:drawPuffs(Sm, t, self.strength, math.min(self.xr - self.xl, self.yt - self.yb) / 2)
  end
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
  jackpot.living[self] = true
  local driver = jackpot:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      jackpot:Step(elapsed)
    end)
  end
end

function jackpot:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

jackpot.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = jackpot.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function jackpot:Step(elapsed)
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
  jackpot.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(jackpot.pool, t)
  end
  self.slot, self.bulbs, self.bulbsB, self.lever, self.glow, self.bag = nil, nil, nil, nil, nil, nil
  self.rocket, self.flame, self.flash, self.ring, self.rk = nil, nil, nil, nil, nil
  self.reels, self.coins, self.glints, self.cells, self.rain, self.puffs, self.taken = {}, {}, {}, {}, {}, {}, {}
  self.own = {}
end

jackpot:Init()
