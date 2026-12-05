local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no stampede then, and HeraldHooks, finding no engine, leaves every panel
-- alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Stampede opens a Next panel as a carved totem pole rises out of the ground at its inner edge and the bag's painted
-- hide stretches out from it, laced taut to its frame, a band of sunlight sweeping it; and closes it as a stampede of
-- spirit kodos thunders across it and tramples it into the dust (Panel.Stampede; the Races - Tauren theme). The sibling
-- of Herald.lua ... Grave.lua: the same contract, driven by HeraldHooks, the same means (pooled 1 x 1 quads on its own
-- layer, DIALOG level 45, over every panel, their corners moved with SetVertexOffset, the calls Grave makes:
-- style:TexturePath and style:RGBA (BetterBags next/style.lua), SetTexture with both wrap modes, SetBlendMode,
-- SetVertexColor, SetVertexOffset, SetTexCoord's eight numbers, SetDrawLayer, SetSnapToPixelGrid and
-- SetTexelSnappingBias; the body's rect only through panel:BodyRect(), its side through panel.side).
--
-- Art is drawn for a panel on the right of the screen (the backpack: its inner side on the left); on a panel on the
-- left of the screen everything is mirrored about the middle of the body, the art of what tiles the body kept the right
-- way round. The totem rises at the inner side; the kodos run from the outer side to the inner one, out into the world.
-- The body's art tiles from where the panel's own fill starts (its top left, panel:FillRect(): past a docked body's
-- screen edge), else the body's, as the fill tiles it, so the pieces hand over to the panel with no jump on the bank.
--
-- Opening (Unfold):
--   The totem (Totem): a carved pole Width wide straddling the body's inner edge (where the frame's own carved pole
--     stands at rest, so it fades into it over Away), standing in from it by what keeps it and its cap inside the body
--     grown by Margin. Over Time it rises from wholly below the body's bottom line until its cap's top is at the body's
--     top: over RISE_SHARE of Time it is hauled up, smoothstep, to Overshoot past its rest (at most Margin; a cap
--     coming out of the ground fast at full strength popped a strip in a frame), then over the rest of Time it drops
--     back under its weight, x^2, onto its rest: a thud. It is cut at the bottom line, the quad and its art together
--     (never drawn below it, never squeezed). The shaft's art (Texture) tiles down it every Tile (Width * 4 unset) from
--     under the cap; the cap (Cap, CapHeight tall, at most half the body) is one quad on top, Width wide while the pole
--     rises (its wings folded) and spreading to CapWidth, smoothstep, as it settles.
--   The hide (Pelt): the body's own art (Texture, where it lies, Tile) as columns about Cell across (at most
--     MAX_COLUMNS), each keeping its art; only their corners move. From the totem the hide's free edge travels out:
--     over STRETCH_AT of Time to Stretch past the outer edge (a share of the width, at most Margin), 1 - (1 - x)^1.5,
--     then it springs back, 1 + Stretch * cos(2 pi y) * (1 - y)^2 (back past its rest a quarter as far, then flat),
--     each place across stretched as far as its share of the way out. Over that spring the columns farther from the
--     totem lag up to Lag seconds behind (at most LAG_MOST of Time), so the hide ripples. Its top and bottom edges bow
--     in, Bow * sin(pi * share across) (at most a quarter of the height), pulling flat from SLACK_FROM of Time to its
--     end. Faded over Away.
--   The laces (Laces): Count leather thongs along the top and along the bottom, each from a hole at the body's edge
--     where the hide will lie (its end Width in) to as far in under the hide's bowed edge, shrinking as the hide pulls
--     taut; Width thick, the art along it every Width * 4; in over LACE_IN of Time, out over its last LACE_OUT (each at
--     least MIN_SPAN), and over Away. Its Time is within the hide's, so it is gone before it shrinks to nothing.
--   The dust (Dust): two thirds of Count puffs born over the totem's Time where it breaks the ground (across its foot),
--     the rest along the bottom over SNAP_SPREAD of the hide's Time from where it snaps back (STRETCH_AT); each sitting
--     on the bottom line, living 0.7 to 1 of Life, swelling to Growth of its Size (outQuad), rising Rise and drifting
--     Drift (most into the body), sin-faded; kept in the body grown by Margin by its size (never faded against it).
--   The sun (Sun): over Time a band Width wide (ADD unset) sweeps the body from beyond its inner edge to beyond its
--     outer one (smoothstep), cut to the body, quad and art together; in and out over SUN_EDGE of Time (at least
--     MIN_SPAN).
--   The panel shows under all of it over Reveal (smoothstep).
--
-- Closing (Raise; the panel fades over Vanish and hides at Hide):
--   The slab (Slab): over In the body's own art (Tile) as a lattice of pieces about Cell across at the panel's scale
--     (at most MAX_PIECES: larger pieces, near square, when the grid would hold more; one for a body of nothing), its
--     inner corners moved up to Jitter of a piece either way (those on an edge only along it, the body's corners
--     still), as BetterBags' shatter mesh moves its vertices (next/shatter.lua, NextShatter:Mesh): irregular
--     quadrilaterals that tile the body exactly, each carrying its art where it lies.
--   The herd (Kodos): lanes down the body's height, as many as kodos MaxShare (0.45 unset) of its height or Size's
--     largest tall need to cover it (at most MAX_KODOS), each with its first kodo starting over the first half of Time
--     and PerLane (2 unset) in all (at most MAX_KODOS kodos), the rest starting after their lane's first. A kodo is one
--     of Frames square drawings side by side (the art runs toward the left), between Size tall (at most MaxShare of the
--     height and the body's width), its lane's middle (moved in so it stays, bobbing, inside the body), running from
--     the outer cut (the body grown by Margin) to past the inner one at between Speed units a second, its drawing
--     turning FrameRate a second, bobbing up to Bob once a stride (Frames drawings). It comes in from nothing over
--     START_TIME from its start and goes out over START_TIME before its end (by time: over a few units it popped in
--     between two frames); where the body grown by Margin cuts it, it is at nothing on the line, up to its whole
--     strength over FADE_SHARE of its length in from it (the gentler of the two): drawn in three parts (that fade by
--     each line and between), each a gradient. Trail streams up to Length behind it (at most TRAIL_ROOM of the way to
--     that line: its whole art drawn into the room), its art's right end (its head) at the kodo, a gradient from the
--     kodo's rear strength at its head to the strength there at its tail, coming on over twice START_TIME once the rear
--     is in, against its own Alpha. Both are ADD unset and are cut, quad and art together, to the body grown by Margin.
--   The trampling (Trample): every piece is trampled once, by the first kodo to reach it of its lane's and of those drawn
--     over its middle (a later, faster one can overtake its lane's first; a kodo is taller than its lane), as its front
--     reaches a seeded place from the piece's middle up to TRAMPLE_REACH of the way to its outer edge, no farther out
--     than where that kodo shows at SEEN of its strength (so the outer column waits for it to show, a fainter kodo coming
--     in perhaps passing over it first). Until then it lies where it is, trembling up to TREMBLE as that
--     front nears (over TREMBLE_AHEAD of the kodo's length; never out of the
--     body); then it is knocked forward along the run (0.6 to 1.4 of Fly), turned (0.6 to 1.4 of Spin degrees a second,
--     either way), squashed (its height to 1 - Squash over SQUASH_IN of its life), crumpled (each corner drawn in its
--     own share, up to CRUMPLE, over half its life), and falls to the body's bottom under Gravity, landing by
--     LAND_SHARE of Life: faster from rest when gravity alone would land it late, and never across and down together
--     faster than TRAMPLE_SPEED (scaled; its life longer when that cannot land it in time). It rests with its lowest
--     corner on the bottom line (the body's art is opaque to its edges: that corner is its visible bottom), shrinking
--     to PIECE_END and fading from FADE_FROM of its life; held in the body sideways (so none lies in a heap beside the
--     bag) and the body grown by Margin above.
--   The dust (Dust): Count puffs (at most MAX_DUST), every other one where a trampled piece lands (on the bottom), the
--     rest kicked up behind a seeded kodo's hooves (HOOF of its length behind its front) as it passes a seeded place
--     across the body; swelling to Growth (1.5 unset), rising Rise, drifting Drift back against the run (outQuad),
--     sin-faded, kept in the body by their size, never more than half the body's least side across (a small bag's puffs
--     grew as large as it).
--   The settle (Settle): over Time a bank of dust (its art's top a soft edge) rises from the bottom line to Height (at
--     most half the body) over SETTLE_IN of Time, its art rolling along the run SETTLE_ROLL units a second, and thins
--     away over its last SETTLE_OUT (each at least MIN_SPAN).
--
-- A run keeps the theme's spec, its art and its colors as it began; the close draws at the panel's strength as it
-- began. ClearTime(phase) is when the phase's last part has gone by its numbers alone; a close's run lingers until its
-- own clear time (run.clear), which also covers its herd crossing its body and every trampled piece's life.
local herd = {}
ns.Stampede = herd
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, herd)

herd.Random = math.random
herd.BUDGET = 0.95
-- A window a part lights or moves over is at least this long (shorter, it went from nothing to full in one frame).
herd.MIN_SPAN = 0.03
-- The share of Totem.Time the pole bursts up over; it drops back onto its rest over the rest.
herd.RISE_SHARE = 0.8
-- The share of Pelt.Time the hide's free edge reaches its overshoot by; it springs back over the rest.
herd.STRETCH_AT = 0.5
-- Columns lag at most this share of Pelt.Time (so each still springs over a tenth of it).
herd.LAG_MOST = 0.4
-- The hide's edges pull flat from this share of Pelt.Time.
herd.SLACK_FROM = 0.3
-- The dust as the hide snaps is born over this share of Pelt.Time from its snap.
herd.SNAP_SPREAD = 0.15
herd.MAX_COLUMNS = 48
herd.LACE_IN = 0.2
herd.LACE_OUT = 0.3
herd.SUN_EDGE = 0.1
-- At most this many slab pieces, and kodos (and lanes).
herd.MAX_PIECES = 120
herd.MAX_KODOS = 14
herd.MAX_SHARE = 0.45
-- At most this many dust puffs in a close (the cost ceiling: at most 40 alive).
herd.MAX_DUST = 40
herd.PER_LANE = 2
-- A piece is trampled as a kodo's front reaches a seeded place between its middle and up to this share of the way to
-- its outer edge (never past its middle unseen), no farther out than where that kodo shows at SEEN of its strength.
herd.TRAMPLE_REACH = 0.8
herd.SEEN = 0.5
-- A trampled piece's speed, across and down together, at most (units a second, scaled), and the share of its life it
-- lands by.
herd.TRAMPLE_SPEED = 3600
herd.LAND_SHARE = 0.75
herd.SQUASH_IN = 0.3
herd.CRUMPLE = 0.5
herd.PIECE_END = 0.4
herd.FADE_FROM = 0.55
-- A piece trembles up to this many units (scaled), TREMBLE_RATE times a second, as its lane's first kodo's front nears it
-- over TREMBLE_AHEAD of the kodo's length.
herd.TREMBLE = 1.5
herd.TREMBLE_RATE = 25
herd.TREMBLE_AHEAD = 1.5
-- A kodo's hooves are this share of its length behind its front.
herd.HOOF = 0.7
-- A kodo fades in and out over this share of its length, from where the body grown by Margin cuts it.
herd.FADE_SHARE = 0.3
-- A kodo comes in from nothing over this many seconds from its start, its front at the outer cut (12 units, crossed
-- in under a hundredth of a second, came on whole between two frames: the third review).
herd.START_TIME = 0.12
-- A trail reaches at most this share of the way from its kodo to the body grown by Margin behind it.
herd.TRAIL_ROOM = 0.9
herd.SETTLE_IN = 0.3
herd.SETTLE_OUT = 0.5
herd.SETTLE_ROLL = 40

herd.KEYS = { Open = true, Close = true }
herd.OPEN_KEYS = { Reveal = true, Away = true, Margin = true, Totem = true, Pelt = true, Laces = true, Dust = true,
  Sun = true }
herd.TOTEM_KEYS = { Texture = true, Cap = true, Color = true, Alpha = true, BlendMode = true, Width = true,
  CapWidth = true, CapHeight = true, Time = true, Overshoot = true, Tile = true }
herd.PELT_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, Cell = true, Time = true,
  Stretch = true, Bow = true, Lag = true }
herd.LACES_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Width = true,
  Time = true }
herd.DUST_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Life = true, Rise = true, Drift = true, Growth = true }
herd.SUN_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Width = true, Time = true }
herd.CLOSE_KEYS = { Hide = true, Vanish = true, Margin = true, Slab = true, Kodos = true, Trample = true, Dust = true,
  Settle = true }
herd.SLAB_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, In = true, Cell = true,
  Jitter = true }
herd.KODOS_KEYS = { Texture = true, Frames = true, FrameRate = true, Color = true, Alpha = true, BlendMode = true,
  Size = true, Speed = true, Time = true, Bob = true, MaxShare = true, PerLane = true, Trail = true }
herd.TRAIL_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Length = true }
herd.TRAMPLE_KEYS = { Fly = true, Spin = true, Gravity = true, Squash = true, Life = true }
herd.SETTLE_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Height = true, Time = true }

local TRAMPLE = { Gravity = 1600 }
local GROWTH = 1.5

local N, SIZE, WINDOW, NAMES = "number", "size", "window", "names"
local DUST_KINDS = { Colors = NAMES, Alpha = N, Count = "count", Size = SIZE, Life = "positive", Rise = "number?",
  Drift = "number?", Growth = "positive?" }
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Totem = "Open.Totem", Pelt = "Open.Pelt", Laces = "Open.Laces",
    Dust = "Open.Dust", Sun = "Open.Sun" }, kinds = { Reveal = WINDOW, Away = WINDOW, Margin = "nonnegative?" } },
  ["Open.Totem"] = { keys = "TOTEM_KEYS", kinds = { Cap = "texture", Alpha = N, Width = "positive",
    CapWidth = "positive", CapHeight = "positive", Time = WINDOW, Overshoot = "nonnegative?", Tile = "positive?" } },
  ["Open.Pelt"] = { keys = "PELT_KEYS", kinds = { Alpha = N, Tile = "positive?", Cell = "positive", Time = WINDOW,
    Stretch = "share?", Bow = "nonnegative?", Lag = "nonnegative?" } },
  ["Open.Laces"] = { keys = "LACES_KEYS", kinds = { Alpha = N, Count = "count", Width = "positive", Time = WINDOW } },
  ["Open.Dust"] = { keys = "DUST_KEYS", kinds = DUST_KINDS },
  ["Open.Sun"] = { keys = "SUN_KEYS", kinds = { Alpha = N, Width = "positive", Time = WINDOW } },
  Close = { keys = "CLOSE_KEYS", parts = { Slab = "Close.Slab", Kodos = "Close.Kodos", Trample = "Close.Trample",
    Dust = "Close.Dust", Settle = "Close.Settle" }, kinds = { Hide = N, Vanish = WINDOW, Margin = "nonnegative?" } },
  ["Close.Slab"] = { keys = "SLAB_KEYS", kinds = { Alpha = N, Tile = "positive?", In = WINDOW, Cell = "positive",
    Jitter = "jitter?" } },
  ["Close.Kodos"] = { keys = "KODOS_KEYS", parts = { Trail = "Close.Kodos.Trail" }, kinds = { Frames = "whole?",
    FrameRate = "nonnegative?", Alpha = N, Size = SIZE, Speed = SIZE, Time = WINDOW, Bob = "nonnegative?",
    MaxShare = "most?", PerLane = "whole?" } },
  ["Close.Kodos.Trail"] = { keys = "TRAIL_KEYS", kinds = { Alpha = N, Length = "positive" } },
  ["Close.Trample"] = { keys = "TRAMPLE_KEYS", kinds = { Fly = "nonnegative?", Spin = "number?",
    Gravity = "positive?", Squash = "share?", Life = "positive" } },
  ["Close.Dust"] = { keys = "DUST_KEYS", kinds = DUST_KINDS },
  ["Close.Settle"] = { keys = "SETTLE_KEYS", kinds = { Alpha = N, Height = "positive", Time = WINDOW } },
}

local function add(list, path, needs)
  for _, need in ipairs(needs) do
    table.insert(list, { path .. "." .. need[1], need[2] })
  end
end

local NEEDS = { { "Open.Reveal", WINDOW }, { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW } }
add(NEEDS, "Open.Totem", { { "Texture", "texture" }, { "Cap", "texture" }, { "Width", "positive" },
  { "CapWidth", "positive" }, { "CapHeight", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Open.Pelt", { { "Texture", "texture" }, { "Cell", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Open.Laces", { { "Texture", "texture" }, { "Count", "count" }, { "Width", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Open.Dust", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE }, { "Life", "positive" } })
add(NEEDS, "Open.Sun", { { "Texture", "texture" }, { "Width", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Close.Slab", { { "Texture", "texture" }, { "In", WINDOW }, { "Cell", "positive" } })
add(NEEDS, "Close.Kodos", { { "Texture", "texture" }, { "Size", SIZE }, { "Speed", SIZE }, { "Time", WINDOW } })
add(NEEDS, "Close.Kodos.Trail", { { "Texture", "texture" }, { "Length", "positive" } })
add(NEEDS, "Close.Trample", { { "Life", "positive" } })
add(NEEDS, "Close.Dust", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE }, { "Life", "positive" } })
add(NEEDS, "Close.Settle", { { "Texture", "texture" }, { "Height", "positive" }, { "Time", WINDOW } })

local MESSAGES = {
  [N] = "a number",
  [SIZE] = "two numbers more than nothing, the first no larger",
  [WINDOW] = "two numbers from 0, the first earlier",
  [NAMES] = "palette names",
  ["share?"] = "a share from 0, below 1",
  ["jitter?"] = "a share from 0, below 0.5",
  ["most?"] = "a share more than nothing, at most 1",
  count = "a whole number from 0",
  whole = "a whole number more than nothing",
  ["whole?"] = "a whole number more than nothing",
  positive = "more than nothing",
  ["positive?"] = "more than nothing",
  ["nonnegative?"] = "no less than nothing",
  ["number?"] = "a number",
  texture = "a texture",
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

local function fits(kind, v)
  if not finite(v) or (type(v) == "table" and not (finite(v[1]) and finite(v[2]))) then
    return false
  end
  local two = type(v) == "table" and type(v[1]) == "number" and type(v[2]) == "number"
  if kind == N then
    return type(v) == "number"
  elseif kind == SIZE then
    return two and v[1] > 0 and v[1] <= v[2]
  elseif kind == WINDOW then
    return two and v[1] >= 0 and v[1] < v[2]
  elseif kind == "share?" then
    return v == nil or (type(v) == "number" and v >= 0 and v < 1)
  elseif kind == "jitter?" then
    return v == nil or (type(v) == "number" and v >= 0 and v < 0.5)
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

-- Check returns what a Panel.Stampede gets wrong, each as "Panel.Stampede.<path>: problem" (unknown keys, non-tables,
-- kinds, what a run needs, parts without what they belong to, the open's Reveal by BUDGET, the totem up and the hide
-- taut by Reveal's start, the hide from the totem's start and the laces from the hide's, Away from Reveal's end, the
-- overshoot within Margin, the lag at most LAG_MOST of the hide's Time; the slab up by Vanish's start, the herd from
-- its In end and from Vanish's end, at most MAX_DUST dust puffs, the panel gone by Hide; MIN_SPAN for the windows and
-- lives a part lights or moves over, twice it for those split in and out); empty for one with nothing wrong. Bad data
-- is refused here rather than drawn some way: the hooks turn themselves off for the session on any failure in a run.
-- BetterBags' own Check walks Texture and Color names, not the Colors lists: tools/spec/stampede_spec.lua resolves
-- every shipped theme's.
---@param spec table
---@return string[]
function herd:Check(spec)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Stampede." .. path .. ": " .. text)
    named[path] = true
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
  end
  if type(spec) ~= "table" then
    return { "Panel.Stampede: a table" }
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
      problem(path, "at least " .. least .. " long")
    end
  end
  local function short(node, name, path)
    if ok(node, name, "positive") and node[name] < self.MIN_SPAN - EPS then
      problem(path, "at least " .. self.MIN_SPAN .. " long")
    end
  end

  local O = part(spec, "Open")
  if O and fits(WINDOW, O.Reveal) and O.Reveal[2] > self.BUDGET then
    problem("Open.Reveal", "ends by " .. self.BUDGET .. ", the second a bank waits for its panel")
  end
  local Tm, Pt, Lc, Du, Sn = part(O, "Totem"), part(O, "Pelt"), part(O, "Laces"), part(O, "Dust"), part(O, "Sun")
  if (Tm or Pt or Lc or Du or Sn) and not named["Open.Away"] and not fits(WINDOW, O.Away) then
    problem("Open.Away", MESSAGES[WINDOW])
  end
  needs(O, "Pelt", "Totem", "Open.Pelt", "it stretches from the totem")
  needs(O, "Dust", "Totem", "Open.Dust", "it bursts where the totem breaks the ground")
  needs(O, "Laces", "Pelt", "Open.Laces", "they lace the hide")
  needs(O, "Sun", "Pelt", "Open.Sun", "it sweeps the hide")
  local reveal = O and fits(WINDOW, O.Reveal) and O.Reveal or nil
  local margin = O and fits("nonnegative?", O.Margin) and O.Margin or 0
  long(Tm, "Time", "Open.Totem.Time")
  if reveal and ok(Tm, "Time", WINDOW) and Tm.Time[2] > reveal[1] + EPS then
    problem("Open.Totem.Time", "up by Reveal's start")
  end
  if ok(Tm, "Overshoot", "positive") and Tm.Overshoot > margin + EPS then
    problem("Open.Totem.Overshoot", "within Margin")
  end
  long(Pt, "Time", "Open.Pelt.Time")
  if ok(Pt, "Time", WINDOW) then
    if reveal and Pt.Time[2] > reveal[1] + EPS then
      problem("Open.Pelt.Time", "taut by Reveal's start")
    end
    if ok(Tm, "Time", WINDOW) and Pt.Time[1] < Tm.Time[1] - EPS then
      problem("Open.Pelt.Time", "from no earlier than the totem")
    end
    if ok(Pt, "Lag", "positive") and Pt.Lag > self.LAG_MOST * span(Pt.Time) + EPS then
      problem("Open.Pelt.Lag", "at most " .. self.LAG_MOST .. " of Time")
    end
    if ok(Lc, "Time", WINDOW) and Lc.Time[1] < Pt.Time[1] - EPS then
      problem("Open.Laces.Time", "from no earlier than the hide")
    end
    if ok(Lc, "Time", WINDOW) and Lc.Time[2] > Pt.Time[2] + EPS then
      problem("Open.Laces.Time", "gone by the hide's end")
    end
  end
  long(Lc, "Time", "Open.Laces.Time", 2 * self.MIN_SPAN)
  long(Sn, "Time", "Open.Sun.Time", 2 * self.MIN_SPAN)
  short(Du, "Life", "Open.Dust.Life")
  if reveal and fits(WINDOW, O.Away) and O.Away[1] < reveal[2] - EPS then
    problem("Open.Away", "from no earlier than Reveal's end")
  end
  long(O, "Away", "Open.Away")

  local C = part(spec, "Close")
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide + EPS then
    problem("Close.Vanish", "ends by Hide")
  end
  needs(C, "Slab", "Kodos", "Close.Slab", "the herd tramples it")
  needs(C, "Kodos", "Slab", "Close.Kodos", "they trample it")
  needs(C, "Kodos", "Trample", "Close.Kodos", "they trample the slab")
  needs(C, "Trample", "Kodos", "Close.Trample", "the herd tramples")
  needs(C, "Dust", "Kodos", "Close.Dust", "the herd kicks it up")
  local Sl, Kd, Tr, Cd, St = part(C, "Slab"), part(C, "Kodos"), part(C, "Trample"), part(C, "Dust"), part(C, "Settle")
  long(Sl, "In", "Close.Slab.In")
  if ok(Sl, "In", WINDOW) and C and fits(WINDOW, C.Vanish) and Sl.In[2] > C.Vanish[1] + EPS then
    problem("Close.Slab.In", "up by Vanish's start")
  end
  long(Kd, "Time", "Close.Kodos.Time")
  if ok(Kd, "Time", WINDOW) and ok(Sl, "In", WINDOW) and Kd.Time[1] < Sl.In[2] - EPS then
    problem("Close.Kodos.Time", "from the slab's In end")
  end
  -- The panel gone under the slab before a piece is trampled away from over it.
  if ok(Kd, "Time", WINDOW) and C and fits(WINDOW, C.Vanish) and Kd.Time[1] < C.Vanish[2] - EPS then
    problem("Close.Kodos.Time", "from Vanish's end")
  end
  if ok(Cd, "Count", "count") and Cd.Count > self.MAX_DUST then
    problem("Close.Dust.Count", "at most " .. self.MAX_DUST)
  end
  short(Tr, "Life", "Close.Trample.Life")
  short(Cd, "Life", "Close.Dust.Life")
  long(St, "Time", "Close.Settle.Time", 2 * self.MIN_SPAN)
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4

---@class NextStampedeRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesStampedeRun')
end

function herd:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function herd:Spec()
  return style.Theme.Panel.Stampede or nil
end

function herd:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function herd:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

function herd:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function herd:OpenTime()
  return self:OpenLock()
end

function herd:CloseTime()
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
    if O.Totem or O.Pelt or O.Laces or O.Dust or O.Sun then
      last(O.Away[2])
    end
    if O.Sun ~= nil then last(O.Sun.Time[2]) end
    local Tm, Pt, Du = O.Totem, O.Pelt, O.Dust
    if Du ~= nil and Tm ~= nil then
      last(Tm.Time[2] + Du.Life)
      if Pt ~= nil then
        last(Pt.Time[1] + span(Pt.Time) * (herd.STRETCH_AT + herd.SNAP_SPREAD) + Du.Life)
      end
    end
    return clear
  end
  last(O.Hide)
  if O.Settle ~= nil then last(O.Settle.Time[2]) end
  if O.Kodos ~= nil and O.Trample ~= nil then last(O.Kodos.Time[2] + O.Trample.Life) end
  return clear
end

function herd:ClearTime(phase)
  return clearOf(self:Spec(), phase)
end

function herd:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(45)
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
  return range[1] + (range[2] - range[1]) * herd.Random()
end

local function smoothstep(e0, e1, x)
  local t = clamp((x - e0) / (e1 - e0), 0, 1)
  return t * t * (3 - 2 * t)
end

local function take(drawLayer, sublevel)
  local t = table.remove(herd.pool)
  if t == nil then
    local layer = herd:Layer()
    t = layer:CreateTexture(nil, "ARTWORK")
    t:SetPoint("BOTTOMLEFT", layer, "BOTTOMLEFT", 0, 0)
    t:SetSize(1, 1)
    t:SetSnapToPixelGrid(false)
    t:SetTexelSnappingBias(0)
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

-- paint gives a texture its art (the part's Texture) and blend mode (the part's, else blend) and returns its color,
-- read now (colorName names one in place of the part's Color). Art that tiles repeats both ways; everything else clamps
-- (both set every time: a pooled texture keeps nothing).
local function paint(t, spec, blend, colorName, tiled)
  local wrap = tiled and "REPEAT" or "CLAMP"
  t:SetTexture(style:TexturePath(spec.Texture), wrap, wrap)
  t:SetBlendMode(spec.BlendMode or blend)
  return { style:RGBA(colorName or spec.Color or "White", spec.Alpha) }
end

local function tint(t, c, strength)
  t:SetVertexColor(c[1], c[2], c[3], c[4] * strength)
end

-- Draw layers (ARTWORK sublevels), back to front.
local LAYERS = { pelt = 0, lace = 1, sun = 2, totem = 3, cap = 4, mote = 5,
  piece = 0, trail = 1, kodo = 2, dust = 3, settle = 4 }

function herd:Begin(panel, phase)
  local S = self:Spec()
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    bottom = top - height, right = left + width, margin = (S[phase].Margin or 0) * scale,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, clear = clearOf(S, phase), elapsed = 0,
    columns = {}, laces = {}, dust = {}, pieces = {}, lanes = {}, kodos = {}, taken = {},
    -- The panel's strength as it begins: a panel closed part shown is trampled at that strength.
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
  run.ground = run.bottom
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

-- makeDust makes a dust puff for a part (its colors cycled by i) and returns it.
function runProto:makeDust(Du, i, sublevel)
  local names = Du.Colors or { "White" }
  local t = self:take(sublevel)
  local d = { texture = t, color = paint(t, Du, "BLEND", names[(i - 1) % #names + 1]) }
  d.size = between(Du.Size) * self.s
  d.life = Du.Life * (0.7 + 0.3 * herd.Random())
  table.insert(self.dust, d)
  return d
end

function runProto:beginOpen()
  local O = self.timing
  local Tm, Pt, Lc, Du, Sn = O.Totem, O.Pelt, O.Laces, O.Dust, O.Sun
  if Tm == nil then
    return
  end
  local s = self.s
  -- No wider than the body grown by Margin, standing in from the inner edge by what keeps it inside that.
  local room = math.max(0, self.w + 2 * self.margin)
  local cw, pw = math.min(Tm.CapWidth * s, room), math.min(Tm.Width * s, room)
  local half = math.max(cw, pw) / 2
  self.pole = { x = clamp(self.bodyLeft, self.xl + half, self.xr - half), w = pw, cw = cw,
    capH = math.min(Tm.CapHeight * s, self.h / 2), tile = (Tm.Tile or Tm.Width * 4) * s,
    over = math.min((Tm.Overshoot or 0) * s, self.margin) }
  self.totem = self:take(LAYERS.totem)
  self.totemColor = paint(self.totem, Tm, "BLEND", nil, true)
  self.cap = self:take(LAYERS.cap)
  self.capColor = paint(self.cap, { Texture = Tm.Cap, Color = Tm.Color, Alpha = Tm.Alpha, BlendMode = Tm.BlendMode },
    "BLEND")
  if Pt ~= nil then
    local n = self.w > 0 and math.floor(self.w / (Pt.Cell * s) + 0.5) or 1
    n = clamp(n, 1, herd.MAX_COLUMNS)
    -- The overshoot past the outer edge at most Margin; the bow at most a quarter of the height.
    self.stretch = self.w > 0 and math.min(Pt.Stretch or 0, self.margin / self.w) or 0
    self.bow = math.min((Pt.Bow or 0) * s, self.h / 4)
    self.lag = (Pt.Lag or 0) / span(Pt.Time)
    for k = 1, n do
      local t = self:take(LAYERS.pelt)
      table.insert(self.columns, { texture = t, color = paint(t, Pt, "BLEND", nil, true), q0 = (k - 1) / n, q1 = k / n })
    end
    if Lc ~= nil then
      for _, top in ipairs({ true, false }) do
        for i = 1, Lc.Count do
          local t = self:take(LAYERS.lace)
          table.insert(self.laces, { texture = t, color = paint(t, Lc, "BLEND", nil, true), q = (i - 0.5) / Lc.Count,
            top = top })
        end
      end
    end
    if Sn ~= nil then
      self.sun = self:take(LAYERS.sun)
      self.sunColor = paint(self.sun, Sn, "ADD")
    end
  end
  if Du ~= nil then
    local atTotem = Pt ~= nil and Du.Count - math.floor(Du.Count / 3) or Du.Count
    local snap = Pt ~= nil and Pt.Time[1] + span(Pt.Time) * herd.STRETCH_AT or 0
    for i = 1, Du.Count do
      local d = self:makeDust(Du, i, LAYERS.mote)
      d.y0 = self.bottom
      if i <= atTotem then
        d.born = Tm.Time[1] + span(Tm.Time) * herd.Random()
        d.x0 = self.pole.x + (herd.Random() - 0.5) * self.pole.w
        d.out = herd.Random() < 0.3 and -1 or 1
      else
        d.snap = true
        d.born = snap + span(Pt.Time) * herd.SNAP_SPREAD * herd.Random()
        d.x0 = self.bodyLeft + self.w * herd.Random()
        d.out = herd.Random() < 0.5 and -1 or 1
      end
    end
  end
end

-- lattice returns the slab lattice's vertices, verts[j][i] i across and j down (0 to cols, 0 to rows): each jittered up
-- to J of a piece when inner, only along the edge it is on, the corners still.
local function lattice(run, cols, rows, J)
  local cw, ch = run.w / cols, run.h / rows
  local verts = {}
  for j = 0, rows do
    verts[j] = {}
    for i = 0, cols do
      local x, y = run.bodyLeft + i * cw, run.bodyTop - j * ch
      if i > 0 and i < cols then
        x = x + (2 * herd.Random() - 1) * J * cw
      end
      if j > 0 and j < rows then
        y = y + (2 * herd.Random() - 1) * J * ch
      end
      verts[j][i] = { x = x, y = y }
    end
  end
  return verts
end

-- arrival returns when a kodo's front reaches x (unmirrored).
function runProto:arrival(k, x)
  return k.t0 + (self.xr - x) / k.v
end

-- frontAt returns where a kodo's front is at time t (unmirrored: it runs from the outer cut, the body grown by Margin,
-- toward the inner one).
function runProto:frontAt(k, t)
  return self.xr - k.v * (t - k.t0)
end

function runProto:beginClose()
  local C = self.timing
  local Sl, Kd, Tr, Du, St = C.Slab, C.Kodos, C.Trample, C.Dust, C.Settle
  local s = self.s
  local least = math.min(self.w, self.h)
  if St ~= nil then
    self.settleH = math.min(St.Height * s, self.h / 2)
    self.settle = self:take(LAYERS.settle)
    self.settleColor = paint(self.settle, St, "BLEND", nil, true)
    self.clear = math.max(self.clear, St.Time[2])
  end
  if Sl == nil or Kd == nil or Tr == nil then
    return
  end
  -- The lattice: about Cell across, at most MAX_PIECES (larger, near square), one piece for a body of nothing.
  local cols, rows
  if self.w <= 0 or self.h <= 0 then
    cols, rows = 1, 1
  else
    local size = Sl.Cell * s
    cols, rows = math.max(1, math.floor(self.w / size + 0.5)), math.max(1, math.floor(self.h / size + 0.5))
    if cols * rows > herd.MAX_PIECES then
      size = math.sqrt(self.w * self.h / herd.MAX_PIECES)
      repeat
        cols, rows = math.max(1, math.floor(self.w / size)), math.max(1, math.floor(self.h / size))
        size = size * 1.02
      until cols * rows <= herd.MAX_PIECES
    end
  end
  self.cols, self.rows = cols, rows
  local verts = lattice(self, cols, rows, Sl.Jitter or 0)
  -- The lanes: as many as kodos at most MaxShare of the height (or Size's largest) tall cover it, at most MAX_KODOS.
  local share = Kd.MaxShare or herd.MAX_SHARE
  local tallest = math.min(Kd.Size[2] * s, share * self.h)
  local nl = (self.h > 0 and tallest > 0) and math.ceil(self.h / tallest - 1e-9) or 1
  nl = clamp(nl, 1, herd.MAX_KODOS)
  local lh = self.h / nl
  self.laneH = lh
  local T1, T2 = Kd.Time[1], Kd.Time[2]
  local function kodo(lane, t0)
    local t = self:take(LAYERS.kodo)
    local k = { texture = t, color = paint(t, Kd, "ADD"), lane = lane, t0 = t0, inner = self:take(LAYERS.kodo),
      outer = self:take(LAYERS.kodo),
      -- No wider than the body (a narrow tall one drew kodos past both its sides).
      size = math.min(between(Kd.Size) * s, share * self.h, self.w), v = between(Kd.Speed) * s,
      cy = self.bodyTop - lh * (lane - 0.5), phase = herd.Random() }
    -- Kept (bobbing) inside the body: a kodo taller than its lane was cut at a Margin of 0 at full strength.
    local bob = (Kd.Bob or 0) * s
    k.cy = clamp(k.cy, math.min(self.cy, self.bottom + k.size / 2), math.max(self.cy, self.bodyTop - k.size / 2 - bob))
    paint(k.inner, Kd, "ADD")
    paint(k.outer, Kd, "ADD")
    -- Drawn in three parts: within its fade of the inner cut, between, within its fade of the outer cut.
    k.parts = { k.inner, k.texture, k.outer }
    if Kd.Trail ~= nil then
      k.trail = self:take(LAYERS.trail)
      k.trailColor = paint(k.trail, Kd.Trail, "ADD")
    end
    -- Run until its rear is out past the inner cut.
    k.tEnd = t0 + (self.xr - self.xl + k.size) / k.v
    self.clear = math.max(self.clear, k.tEnd)
    table.insert(self.kodos, k)
    return k
  end
  for i = 1, nl do
    local lane = { y1 = self.bodyTop - lh * (i - 1), y0 = self.bodyTop - lh * i }
    self.lanes[i] = lane
    lane.first = kodo(i, T1 + span(Kd.Time) * 0.5 * herd.Random())
  end
  local per = Kd.PerLane or herd.PER_LANE
  for _ = 2, per do
    for i = 1, nl do
      if #self.kodos < herd.MAX_KODOS then
        local first = self.lanes[i].first
        kodo(i, first.t0 + (T2 - first.t0) * herd.Random())
      end
    end
  end
  -- The pieces, each trampled when its lane's first kodo's front reaches its middle, a little later at random.
  local most = herd.TRAMPLE_SPEED * s
  for r = 1, rows do
    for c = 1, cols do
      local t = self:take(LAYERS.piece)
      local p = { texture = t, color = paint(t, Sl, "BLEND", nil, true), row = r, col = c,
        c = { { x = verts[r - 1][c - 1].x, y = verts[r - 1][c - 1].y }, { x = verts[r][c - 1].x, y = verts[r][c - 1].y },
          { x = verts[r - 1][c].x, y = verts[r - 1][c].y }, { x = verts[r][c].x, y = verts[r][c].y } } }
      p.mx = (p.c[1].x + p.c[2].x + p.c[3].x + p.c[4].x) / 4
      p.my = (p.c[1].y + p.c[2].y + p.c[3].y + p.c[4].y) / 4
      p.lane = lh > 0 and clamp(math.floor((self.bodyTop - p.my) / lh) + 1, 1, nl) or 1
      -- Trampled by the first front to reach it of the kodos of its lane and of those drawn over its middle (bobbing
      -- included): a faster later kodo overtook its lane's first, and a kodo taller than its lane ran over the next
      -- lane's pieces (the reviews). Each reaches it at a seeded place from its middle out toward its outer edge, but
      -- no farther out than where that kodo shows at SEEN of its strength (the outer column was trampled before any kodo
      -- showed: the second review).
      local outerX = math.max(p.c[1].x, p.c[2].x, p.c[3].x, p.c[4].x)
      local reach = herd.TRAMPLE_REACH * herd.Random()
      p.tp = math.huge
      local bobMost = (Kd.Bob or 0) * s
      for _, k in ipairs(self.kodos) do
        local over = p.my >= k.cy - k.size / 2 and p.my <= k.cy + k.size / 2 + bobMost
        if k.lane == p.lane or over then
          local hit = math.min(p.mx + reach * (outerX - p.mx), self:seenFrom(k))
          local at = self:arrival(k, hit)
          if at < p.tp then
            p.tp, p.by, p.hit = at, k, hit
          end
        end
      end
      p.reach = p.tp
      p.shake = 2 * math.pi * herd.Random()
      p.j = {}
      for k = 1, 4 do
        p.j[k] = 0.4 + 0.6 * herd.Random()
      end
      p.spin = (herd.Random() < 0.5 and -1 or 1) * math.rad(Tr.Spin or 0) * (0.6 + 0.8 * herd.Random())
      -- Across and down together never faster than TRAMPLE_SPEED: across at most half of it.
      p.fly = math.min((Tr.Fly or 0) * s * (0.6 + 0.8 * herd.Random()), 0.5 * most)
      local down = math.sqrt(most * most - p.fly * p.fly)
      p.drop = math.max(0, p.my - self.ground)
      local g = (Tr.Gravity or TRAMPLE.Gravity) * s
      local T = herd.LAND_SHARE * Tr.Life
      local v0, fall = 0, 0
      if p.drop > 0 then
        if math.sqrt(2 * p.drop / g) <= T then
          -- Gravity alone lands it in time; slower gravity when that lands it too fast.
          fall = math.sqrt(2 * p.drop / g)
          if g * fall > down then
            g = down * down / (2 * p.drop)
            fall = 2 * p.drop / down
          end
        else
          -- Thrown down to land by LAND_SHARE of its life, gravity eased when that lands it too fast, and its life
          -- longer when even a steady fall at the most speed down cannot (TRAMPLE_SPEED held).
          fall = T
          v0 = p.drop / T - g * T / 2
          if v0 + g * T > down then
            g = math.max(0, 2 * (down - p.drop / T) / T)
            v0 = p.drop / T - g * T / 2
            if p.drop / T > down then
              g, v0, fall = 0, down, p.drop / down
            end
          end
        end
      end
      p.g, p.v0, p.fall = g, v0, fall
      p.land = p.tp + fall
      p.life = math.max(Tr.Life, fall / herd.LAND_SHARE)
      self.clear = math.max(self.clear, p.tp + p.life)
      table.insert(self.pieces, p)
    end
  end
  if Du ~= nil then
    for i = 1, math.min(Du.Count, herd.MAX_DUST) do
      local d = self:makeDust(Du, i, LAYERS.dust)
      d.size = math.min(d.size, least / 4)
      if #self.pieces > 0 and i % 2 == 0 then
        local p = self.pieces[math.min(#self.pieces, math.floor(herd.Random() * #self.pieces) + 1)]
        d.piece = true
        d.born, d.x0, d.y0 = p.land, p.mx - p.fly * p.fall, self.ground
      else
        local k = self.kodos[math.min(#self.kodos, math.floor(herd.Random() * #self.kodos) + 1)]
        d.x0 = self.bodyLeft + self.w * herd.Random()
        d.born = self:arrival(k, d.x0 - herd.HOOF * k.size)
        d.y0 = k.cy - k.size * 0.4
      end
      d.out = 1
      self.clear = math.max(self.clear, d.born + d.life)
    end
  end
end

-- windings returns the signed doubled areas of the two triangles the client draws of a quad (UL LL UR, LR UR LL).
local function windings(a, b, c, d)
  return (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x), (c.x - d.x) * (b.y - d.y) - (c.y - d.y) * (b.x - d.x)
end

-- quad draws a texture with its corners UL a, LL b, UR c, LR d (mirrored). A quad with a corner across the diagonal the
-- client splits it along is named round by one, split along its other diagonal (Chisel's review); then it is turned
-- over when both triangles come out the wrong way round (one alone has no area when two corners meet).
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

-- box draws a texture over the rectangle from x0 to x1 and y0 to y1, its art from u0 to u1 across and v0 to v1 down.
function runProto:box(t, x0, x1, y0, y1, u0, u1, v0, v1)
  u0, u1, v0, v1 = u0 or 0, u1 or 1, v0 or 0, v1 or 1
  self:quad(t, { x = x0, y = y1, u = u0, v = v0 }, { x = x0, y = y0, u = u0, v = v1 },
    { x = x1, y = y1, u = u1, v = v0 }, { x = x1, y = y0, u = u1, v = v1 })
end

-- cropped draws a box cut to the rect from l to r and b to tp, its art cut with it (never squeezed); false, hidden, when
-- nothing of it is inside.
function runProto:cropped(t, x0, x1, y0, y1, u0, u1, v0, v1, l, r, b, tp)
  local cx0, cx1, cy0, cy1 = math.max(x0, l), math.min(x1, r), math.max(y0, b), math.min(y1, tp)
  if cx1 - cx0 <= 1e-9 or cy1 - cy0 <= 1e-9 then
    t:Hide()
    return false
  end
  local function u(x) return u0 + (u1 - u0) * (x - x0) / (x1 - x0) end
  local function v(y) return v0 + (v1 - v0) * (y1 - y) / (y1 - y0) end
  self:box(t, cx0, cx1, cy0, cy1, u(cx0), u(cx1), v(cy1), v(cy0))
  return true
end

-- hold keeps a part at x, y, ex and ey its half extents, inside the rect from l to r and b to tp (by its size: never
-- faded against a side, Chisel's lesson).
local function hold(x, y, ex, ey, l, r, b, tp)
  return clamp(x, l + ex, math.max(l + ex, r - ex)), clamp(y, b + ey, math.max(b + ey, tp - ey))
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

-- poleAt returns, at time t, how far the totem is above its rest (below it, negative) and its cap's width.
function runProto:poleAt(t)
  local Tm, P = self.timing.Totem, self.pole
  local u = (t - Tm.Time[1]) / span(Tm.Time)
  local a = herd.RISE_SHARE
  local off
  if u <= 0 then
    off = -self.h
  elseif u < a then
    off = -self.h + (self.h + P.over) * smoothstep(0, 1, u / a)
  elseif u < 1 then
    local x = (u - a) / (1 - a)
    off = P.over * (1 - x * x)
  else
    off = 0
  end
  return off, P.w + (P.cw - P.w) * smoothstep(a, 1, u)
end

-- stretchAt returns how far out the hide is at rest share q across (from the inner edge) at time t, as a share of its
-- rest distance, and how far through the hide's Time it is.
function runProto:stretchAt(q, t)
  local Pt = self.timing.Pelt
  local u = (t - Pt.Time[1]) / span(Pt.Time)
  if u <= 0 then
    return 0, u
  end
  local A, S = herd.STRETCH_AT, self.stretch
  if u < A then
    return (1 + S) * (1 - (1 - u / A) ^ 1.5), u
  end
  local y = clamp((u - A - self.lag * q) / (1 - A - self.lag), 0, 1)
  return 1 + S * math.cos(2 * math.pi * y) * (1 - y) ^ 2, u
end

-- edgeAt returns where the hide's rest share q across is at time t (unmirrored), and how far its edges bow in there.
function runProto:edgeAt(q, t)
  local F, u = self:stretchAt(q, t)
  local slack = 1 - smoothstep(herd.SLACK_FROM, 1, u)
  return self.bodyLeft + self.w * q * F, self.bow * math.sin(math.pi * q) * slack
end

function runProto:drawTotem(t, away)
  local P = self.pole
  local off, capW = self:poleAt(t)
  local base = self.bottom + off
  local shaftTop = self.bodyTop + off - P.capH
  local capTop = self.bodyTop + off
  local y0 = math.max(self.bottom, base)
  if away <= 0 or shaftTop - y0 <= 1e-9 then
    self.totem:Hide()
  else
    -- Its art down from under the cap, cut at the line.
    self:box(self.totem, P.x - P.w / 2, P.x + P.w / 2, y0, shaftTop, 0, 1, 0, (shaftTop - y0) / P.tile)
    tint(self.totem, self.totemColor, away)
  end
  local c0 = math.max(self.bottom, shaftTop)
  if away <= 0 or P.capH <= 0 or capTop - c0 <= 1e-9 then
    self.cap:Hide()
  else
    self:box(self.cap, P.x - capW / 2, P.x + capW / 2, c0, capTop, 0, 1, 0, (capTop - c0) / P.capH)
    tint(self.cap, self.capColor, away)
  end
end

function runProto:drawPelt(t, away)
  local Pt = self.timing.Pelt
  if t <= Pt.Time[1] or away <= 0 then
    for _, c in ipairs(self.columns) do c.texture:Hide() end
    return
  end
  local tile = Pt.Tile and Pt.Tile * self.s
  local top, bottom = self.bodyTop, self.bottom
  local _, va = self:art(self.bodyLeft, top, tile)
  local _, vb = self:art(self.bodyLeft, bottom, tile)
  local x0, b0 = self:edgeAt(self.columns[1].q0, t)
  local ua = self:art(self.bodyLeft + self.w * self.columns[1].q0, top, tile)
  for _, c in ipairs(self.columns) do
    local x1, b1 = self:edgeAt(c.q1, t)
    local ub = self:art(self.bodyLeft + self.w * c.q1, top, tile)
    self:quad(c.texture, { x = x0, y = top - b0, u = ua, v = va }, { x = x0, y = bottom + b0, u = ua, v = vb },
      { x = x1, y = top - b1, u = ub, v = va }, { x = x1, y = bottom + b1, u = ub, v = vb })
    tint(c.texture, c.color, away)
    x0, b0, ua = x1, b1, ub
  end
end

function runProto:drawLaces(t, away)
  local Lc = self.timing.Laces
  local L0, L1 = Lc.Time[1], Lc.Time[2]
  local sp = L1 - L0
  local a = smoothstep(L0, L0 + math.max(herd.MIN_SPAN, herd.LACE_IN * sp), t)
    * (1 - smoothstep(L1 - math.max(herd.MIN_SPAN, herd.LACE_OUT * sp), L1, t)) * away
  local hw = math.max(0, math.min(Lc.Width * self.s / 2, self.w / 2, self.h / 2))
  local tile = Lc.Width * self.s * 4
  for _, lc in ipairs(self.laces) do
    local shown = false
    if a > 0 and t > L0 then
      -- From its hole at the frame (its end Width in) to the hide's bowed edge, both held in.
      local px = clamp(self.bodyLeft + self.w * lc.q, self.bodyLeft + hw, math.max(self.bodyLeft + hw, self.right - hw))
      local qx, bow = self:edgeAt(lc.q, t)
      qx = clamp(qx, self.xl + hw, math.max(self.xl + hw, self.xr - hw))
      local py, qy
      -- Its hide end tied in under the hide's edge, as far in as the frame end is.
      if lc.top then
        py, qy = self.bodyTop - hw, self.bodyTop - hw - bow
      else
        py, qy = self.bottom + hw, self.bottom + hw + bow
      end
      local dx, dy = qx - px, qy - py
      local len = math.sqrt(dx * dx + dy * dy)
      if len > 1e-6 then
        local nx, ny = -dy / len * hw, dx / len * hw
        local u1 = len / tile
        self:quad(lc.texture, { x = px + nx, y = py + ny, u = 0, v = 0 }, { x = px - nx, y = py - ny, u = 0, v = 1 },
          { x = qx + nx, y = qy + ny, u = u1, v = 0 }, { x = qx - nx, y = qy - ny, u = u1, v = 1 })
        tint(lc.texture, lc.color, a)
        shown = true
      end
    end
    if not shown then
      lc.texture:Hide()
    end
  end
end

function runProto:drawSun(t)
  local Sn = self.timing.Sun
  local S0, S1 = Sn.Time[1], Sn.Time[2]
  if t <= S0 or t >= S1 then
    self.sun:Hide()
    return
  end
  local W = Sn.Width * self.s
  local mid = self.bodyLeft - W / 2 + (self.w + W) * smoothstep(S0, S1, t)
  local edge = math.max(herd.MIN_SPAN, herd.SUN_EDGE * (S1 - S0))
  local a = smoothstep(S0, S0 + edge, t) * (1 - smoothstep(S1 - edge, S1, t))
  if a <= 0 then
    self.sun:Hide()
    return
  end
  if self:cropped(self.sun, mid - W / 2, mid + W / 2, self.bottom, self.bodyTop, 0, 1, 0, 1, self.bodyLeft, self.right,
    self.bottom, self.bodyTop) then
    tint(self.sun, self.sunColor, a)
  end
end

-- drawDust draws dust puffs: swelling to Growth, rising and drifting out, sin-faded, kept in the rect from l to r and b
-- to tp by their size.
function runProto:drawDust(Du, t, strength, l, r, b, tp, largest)
  local s = self.s
  local most = math.max(0, largest or math.min(r - l, tp - b) / 2)
  local growth = Du.Growth or GROWTH
  for _, d in ipairs(self.dust) do
    local f = (t - d.born) / d.life
    if f <= 0 or f >= 1 then
      d.texture:Hide()
    else
      local k = 1 - (1 - f) ^ 2
      local half = math.min(d.size * (1 + (growth - 1) * k) / 2, most)
      local x, y = hold(d.x0 + d.out * (Du.Drift or 0) * s * k, d.y0 + half + (Du.Rise or 0) * s * k, half, half,
        l, r, b, tp)
      local a = math.sin(math.pi * f) * strength
      if a <= 0 or half <= 0 then
        d.texture:Hide()
      else
        self:box(d.texture, x - half, x + half, y - half, y + half)
        tint(d.texture, d.color, a)
      end
    end
  end
end

function runProto:drawOpen(t)
  local O = self.timing
  if O.Totem == nil then
    return
  end
  local away = O.Away and 1 - smoothstep(O.Away[1], O.Away[2], t) or 1
  self:drawTotem(t, away)
  if O.Pelt ~= nil then
    self:drawPelt(t, away)
    if O.Laces ~= nil then
      self:drawLaces(t, away)
    end
    if O.Sun ~= nil then
      self:drawSun(t)
    end
  end
  if O.Dust ~= nil then
    self:drawDust(O.Dust, t, 1, self.xl, self.xr, self.yb, self.yt)
  end
end

-- drawPiece draws a slab piece: where it lies (trembling as the herd nears), then trampled: knocked forward, turned,
-- squashed and crumpled, falling to the bottom line and resting on it, shrinking and fading.
function runProto:drawPiece(p, t, base)
  local Tr = self.timing.Trample
  local s = self.s
  local pts = {}
  local a = base
  if t < p.tp then
    local first = p.by
    local ox, oy = 0, 0
    if t > first.t0 and first.size > 0 then
      local near = 1 - clamp((self:frontAt(first, t) - p.mx) / (herd.TREMBLE_AHEAD * first.size), 0, 1)
      local amp = herd.TREMBLE * s * near
      local ph = 2 * math.pi * herd.TREMBLE_RATE * t + p.shake
      ox, oy = amp * 0.8 * math.sin(ph), amp * 0.6 * math.cos(ph)
      -- Never shaken out of the body (a bottom row shook under the line, an edge one past a Margin of 0).
      local lo, hi = math.min(p.c[1].x, p.c[2].x), math.max(p.c[3].x, p.c[4].x)
      local bot, top = math.min(p.c[2].y, p.c[4].y), math.max(p.c[1].y, p.c[3].y)
      ox = clamp(ox, math.min(0, self.bodyLeft - lo), math.max(0, self.right - hi))
      oy = clamp(oy, math.min(0, self.ground - bot), math.max(0, self.bodyTop - top))
    end
    for k = 1, 4 do
      pts[k] = { x = p.c[k].x + ox, y = p.c[k].y + oy, rx = p.c[k].x, ry = p.c[k].y }
    end
  else
    local age = t - p.tp
    local l = age / p.life
    if l >= 1 then
      p.texture:Hide()
      return
    end
    local tf = math.min(age, p.fall)
    local dx, dy = -p.fly * tf, -(p.v0 * tf + 0.5 * p.g * tf * tf)
    local th = p.spin * tf
    local sq = 1 - (Tr.Squash or 0) * smoothstep(0, herd.SQUASH_IN, l)
    local cr = herd.CRUMPLE * smoothstep(0, 0.5, l)
    local f = 1 - (1 - herd.PIECE_END) * smoothstep(0.4, 1, l)
    local c, sn = math.cos(th), math.sin(th)
    local lo, hi, bot, top = math.huge, -math.huge, math.huge, -math.huge
    for k = 1, 4 do
      local in1 = (1 - cr * p.j[k]) * f
      local ox, oy = (p.c[k].x - p.mx) * in1, (p.c[k].y - p.my) * in1 * sq
      local x, y = p.mx + dx + ox * c - oy * sn, p.my + dy + ox * sn + oy * c
      lo, hi, bot, top = math.min(lo, x), math.max(hi, x), math.min(bot, y), math.max(top, y)
      pts[k] = { x = x, y = y, rx = p.c[k].x, ry = p.c[k].y }
    end
    -- A piece wider or taller than its room (one piece on a tiny body) is drawn smaller about its middle to fit.
    local fit = math.min(1, self.w / math.max(hi - lo, 1e-9), (self.yt - self.ground) / math.max(top - bot, 1e-9))
    if fit < 1 then
      local px, py = p.mx + dx, p.my + dy
      lo, hi, bot, top = math.huge, -math.huge, math.huge, -math.huge
      for _, pt in ipairs(pts) do
        pt.x, pt.y = px + (pt.x - px) * fit, py + (pt.y - py) * fit
        lo, hi, bot, top = math.min(lo, pt.x), math.max(hi, pt.x), math.min(bot, pt.y), math.max(top, pt.y)
      end
    end
    -- Resting with its lowest corner on the line; held in sideways by the body itself (knocked past the inner edge, a
    -- small bag's pieces lay in a heap beside it: the storyboard), above by the body grown by Margin.
    local fx = (lo < self.bodyLeft and self.bodyLeft - lo or 0) - (hi > self.right and hi - self.right or 0)
    local fy = (bot < self.ground and self.ground - bot or 0) - (top > self.yt and top - self.yt or 0)
    for _, pt in ipairs(pts) do
      pt.x, pt.y = pt.x + fx, pt.y + fy
    end
    a = a * (1 - smoothstep(herd.FADE_FROM, 1, l))
  end
  if a <= 0 then
    p.texture:Hide()
    return
  end
  local Sl = self.timing.Slab
  local tile = Sl.Tile and Sl.Tile * s
  local q = {}
  for k, pt in ipairs(pts) do
    local u, v = self:art(pt.rx, pt.ry, tile)
    q[k] = { x = pt.x, y = pt.y, u = u, v = v }
  end
  self:quad(p.texture, q[1], q[2], q[3], q[4])
  tint(p.texture, p.color, a)
end

-- kodoFade returns how far in from a cut a kodo comes to its whole strength: FADE_SHARE of its length.
function runProto:kodoFade(k)
  return math.max(herd.FADE_SHARE * k.size, 1e-6)
end

-- kodoAt returns how strongly a kodo shows at x (unmirrored) at time t (the panel's strength in it, not its Alpha):
-- from nothing over START_TIME from its start, its front at the outer cut, to nothing over START_TIME before its end,
-- its rear at the inner cut (over its fade as its rear passed the inner edge, it went out between two frames); and at
-- nothing on the lines the body grown by Margin cuts it at, up to its whole strength over its fade in from each. (Faded
-- whole over its length from the body's edges, it was cut at the Margin line still half seen; faded whole until its
-- rear was past that line, the outer column was trampled before any kodo showed: the reviews.)
function runProto:kodoAt(k, t, x)
  if t <= k.t0 or t >= k.tEnd or k.size <= 0 then
    return 0
  end
  local fade = self:kodoFade(k)
  local base = math.min(clamp((t - k.t0) / herd.START_TIME, 0, 1), clamp((k.tEnd - t) / herd.START_TIME, 0, 1))
  -- The gentler of the time fade and the cut fades, not their product (multiplied, the fade out and the inner cut's
  -- fade together dropped it 0.42 in a frame at 30 a second: the fourth review).
  return math.min(base, clamp((x - self.xl) / fade, 0, 1), clamp((self.xr - x) / fade, 0, 1)) * self.strength
end

-- seenFrom returns the farthest place out (unmirrored) at which a kodo's front shows at SEEN of its strength as it
-- comes in (found going in from the outer cut a twentieth of its fade at a time, then halved down); the body's inner
-- edge when it never does before it.
function runProto:seenFrom(k)
  if k.seen == nil then
    local function shows(x)
      return self.strength <= 0 or self:kodoAt(k, self:arrival(k, x), x) >= herd.SEEN * self.strength
    end
    local step = math.max(self:kodoFade(k) / 20, 1e-3)
    local hi, lo = self.xr, nil
    for x = self.xr, self.bodyLeft, -step do
      if shows(x) then
        lo = x
        break
      end
      hi = x
    end
    if lo == nil then
      k.seen = self.bodyLeft
    else
      for _ = 1, 30 do
        local mid = (lo + hi) / 2
        if shows(mid) then lo = mid else hi = mid end
      end
      k.seen = lo
    end
  end
  return k.seen
end

-- kodoAlphas returns the alpha a kodo is drawn at on its front and its rear at time t (unmirrored).
function runProto:kodoAlphas(k, t)
  local front = self:frontAt(k, t)
  return self:kodoAt(k, t, front) * k.color[4], self:kodoAt(k, t, front + k.size) * k.color[4]
end

function runProto:drawKodo(k, t)
  local Kd = self.timing.Kodos
  local s = self.s
  local front = self:frontAt(k, t)
  local x1 = front + k.size
  local fRear = self:kodoAt(k, t, x1)
  local frames = Kd.Frames or 1
  local stride = k.phase + (t - k.t0) * (Kd.FrameRate or 0) / frames
  local f = math.floor(stride * frames) % frames
  local bob = (Kd.Bob or 0) * s * 0.5 * (1 - math.cos(2 * math.pi * stride))
  local y0, y1 = k.cy - k.size / 2 + bob, k.cy + k.size / 2 + bob
  -- Three parts, each over its own stretch of the way (the fade in from the inner cut, between, the fade in from the
  -- outer cut), each a gradient between how strongly it shows at its two ends (TextureBase:SetGradient: HORIZONTAL, the
  -- first color on the UL and LL corners; BetterBags' own fades use it with style:CreateColor, next/panel.lua and
  -- next/content.lua): its strength is linear over each, so a cut edge is drawn at nothing. Mirrored, quad turns the
  -- corners over, so the first color is the right end's.
  local fade = self:kodoFade(k)
  local stops = { self.xl, self.xl + fade, self.xr - fade, self.xr }
  local c = k.color
  for i, part in ipairs(k.parts) do
    local l, r = math.max(front, stops[i]), math.min(x1, stops[i + 1])
    local al, ar = self:kodoAt(k, t, l), self:kodoAt(k, t, r)
    if t <= k.t0 or t >= k.tEnd or k.size <= 0 or r - l <= 1e-9 or (al <= 0 and ar <= 0) then
      part:Hide()
    elseif self:cropped(part, front, x1, y0, y1, f / frames, (f + 1) / frames, 0, 1, l, r, self.yb, self.yt) then
      if self.mirrored then
        al, ar = ar, al
      end
      part:SetGradient("HORIZONTAL", style:CreateColor(c, c[4] * al), style:CreateColor(c, c[4] * ar))
    end
  end
  if k.trail ~= nil then
    local Tl = Kd.Trail
    local th = k.size / 4
    if fRear <= 0 or x1 >= self.xr then
      k.trail:Hide()
    -- Never cut at the outer line: no longer than TRAIL_ROOM of the room behind the kodo, its whole art (its tail
    -- soft) drawn into it.
    else
      local x2 = x1 + math.min(Tl.Length * s, herd.TRAIL_ROOM * (self.xr - x1))
      if self:cropped(k.trail, x1, x2, k.cy + bob - th, k.cy + bob + th, 1, 0, 0, 1, self.xl, self.xr, self.yb, self.yt) then
        -- A gradient as the kodo's parts are, from the kodo's rear strength at its head to the strength there at its
        -- tail (tinted all at once by its head's, it came on whole in a frame as the rear crossed the outer cut: the
        -- fourth review), against its own Alpha.
        -- Coming on over twice START_TIME from when the rear is in past the outer cut.
        local ease = clamp((t - self:arrival(k, self.xr - k.size)) / (2 * herd.START_TIME), 0, 1)
        local head, tail = fRear * ease, self:kodoAt(k, t, x2) * ease
        if self.mirrored then
          head, tail = tail, head
        end
        local tc = k.trailColor
        k.trail:SetGradient("HORIZONTAL", style:CreateColor(tc, tc[4] * head), style:CreateColor(tc, tc[4] * tail))
      end
    end
  end
end

function runProto:drawSettle(t)
  local St = self.timing.Settle
  local S0, S1 = St.Time[1], St.Time[2]
  local sp = S1 - S0
  local tall = self.settleH * smoothstep(S0, S0 + math.max(herd.MIN_SPAN, herd.SETTLE_IN * sp), t)
  local a = (1 - smoothstep(S1 - math.max(herd.MIN_SPAN, herd.SETTLE_OUT * sp), S1, t)) * self.strength
  if t <= S0 or t >= S1 or tall <= 1e-9 or a <= 0 then
    self.settle:Hide()
    return
  end
  local tile = St.Height * 4 * self.s
  local roll = herd.SETTLE_ROLL * self.s * (t - S0) / tile
  local u0 = self:art(self.bodyLeft, 0, tile) + roll
  local u1 = self:art(self.right, 0, tile) + roll
  self:box(self.settle, self.bodyLeft, self.right, self.bottom, self.bottom + tall, u0, u1, 0, tall / self.settleH)
  tint(self.settle, self.settleColor, a)
end

function runProto:drawClose(t)
  local C = self.timing
  if C.Slab ~= nil and C.Kodos ~= nil and C.Trample ~= nil then
    local base = smoothstep(C.Slab.In[1], C.Slab.In[2], t) * self.strength
    for _, p in ipairs(self.pieces) do
      self:drawPiece(p, t, base)
    end
    for _, k in ipairs(self.kodos) do
      self:drawKodo(k, t)
    end
    if C.Dust ~= nil then
      self:drawDust(C.Dust, t, self.strength, self.bodyLeft, self.right, self.bottom, self.bodyTop,
        math.min(self.w, self.h) / 4)
    end
  end
  if self.settle ~= nil then
    self:drawSettle(t)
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
  herd.living[self] = true
  local driver = herd:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      herd:Step(elapsed)
    end)
  end
end

function herd:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

herd.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = herd.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function herd:Step(elapsed)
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
  herd.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(herd.pool, t)
  end
  self.totem, self.cap, self.sun, self.settle = nil, nil, nil, nil
  self.columns, self.laces, self.dust, self.pieces, self.kodos, self.lanes, self.taken = {}, {}, {}, {}, {}, {}, {}
end

herd:Init()
