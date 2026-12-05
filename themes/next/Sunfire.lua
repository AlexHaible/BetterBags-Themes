local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no sunfire then, and HeraldHooks, finding no engine, leaves every panel
-- alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Sunfire opens a Next panel as a sunburst ignites in its middle, a phoenix bursts out of it and loops once round the bag
-- as golden light traces its frame, and the bag gilds itself in, gold leaf turning over to its own crimson; and closes it
-- as it bursts into phoenix fire and burns down to embers drawn up into a sunwell's radiance (Panel.Sunfire; the Races -
-- Blood Elf theme; asked: "maybe open is golden arcane runes tracing the window's filigree frame while a phoenix sweeps
-- across and leaves it shimmering into place in its wake, and close is the window bursting into phoenix fire and burning
-- down to glowing embers that drift up toward a sunwell-style radiance? floating mana crystals orbiting the frame and gold
-- leaf peeling and reforming would be cool touches too."; then, seeing the first open, a single pass of the phoenix over
-- a wake: "the opening animation isn't all that visually interesting"). The sibling of Herald.lua ... Chisel.lua: the
-- same contract, driven by HeraldHooks, the same means (pooled 1 x 1 quads on its own layer over every panel, their
-- corners moved with SetVertexOffset).
--
-- Opening (Unfold):
--   The sunburst (Burst): Size across (at most what keeps it inside the body however it turns) in the body's middle,
--     turning Spin degrees a second, added, swelling once over Time (sin).
--   The phoenix (Phoenix): Size across (at most half the body each way), its frames side by side (Frames, Rate a
--     second), drawn flying toward the inner side. Over Time it comes out of the middle (from 0.3 of its size to its
--     size over the first fifth), spirals out over the first three tenths onto an ellipse held in by half its diagonal,
--     flies Turns times round it (counterclockwise from below, eased), and over the last fifth leaves past the inner
--     side by Reach, fading by its leading edge (with none, held in there). It is turned to the way it flies, its art
--     turned over when it flies toward the outer side; in and out over the first and last tenth of Time. Its trail
--     (Trail) is a ribbon of Segments quads along the path it flew over the last TrailLag seconds, TrailWidth wide at the
--     bird tapering to nothing, its art laid from the bird back, added.
--   The trace (Trace): two tracers leave the top inner corner over Time (smoothstep), one along the top and down the
--     outer side, the other down the inner side and along the bottom, meeting at the bottom outer corner. Behind each a
--     line of light (added) Width wide is drawn inside the body along its edge, its art laid along the path from the
--     corner, cut at the head; each side's line stops short of the one before it, so no corner is drawn twice (added,
--     it would double); each shows from the trace's start at no length. A spark (Spark) rides each head along the lines'
--     middle, kept inside the body by its size, in and out over the first and last tenth of Time. The lines fade over
--     Away.
--   The gilding (Gild): the body as Across x Down cells. Over Sweep they turn in from the body's middle outward (each by
--     its middle's distance from the body's, plus up to Stagger): over Each a cell flips in edge-on as gold leaf (Leaf,
--     tiled every LeafTile, LeafColor), full face on at a third, edge-on again at two thirds, where it turns over to the
--     body's own art (laid where it lies), full face on by its end: its width the |sin| of one and a half half-turns. The
--     panel shows under the art over Reveal; it fades over Away.
--   The crystals (Crystals): Count mana crystals orbit the body's middle on an ellipse (Orbit shares of its half width
--     and height, held inside by their size), Turns a second, evenly spaced, larger and brighter at the front of their
--     orbit, twinkling, in and out over the first and last fifth of Time.
--
-- Closing (Raise): the body turns to Columns columns of its own art over In as the panel fades (Vanish) and hides (Hide).
--   Over Time a burn front goes down from the top: each column cut at the front plus its own offset, up to Ragged, none
--   at the burn's ends (sin), so the front is ragged and the columns still tile the body at both ends. Above the front
--   the body is gone; a glowing char edge (Edge, added) EdgeHeight under it; a band of flame (Flames) Height above it,
--   cut at the body's top, its art drifting along the front Scroll tiles a second (its art fades out at its top, so it
--   cannot flow up), its colour along Colors by how far the burn has come. One soft ignition (Ignite) swells over the
--   body as the burn starts. Embers (Embers) and gold leaf (Leaf) are born along the front as it passes, each drawn from
--   where the front was to the sunwell's radiance (Radiance, at the body's top middle) over its Life, swaying, the leaf
--   turning and flipping, sin-faded; the radiance swells in and out over its Time and stays lit until the last arrives.
--
-- Small parts (embers, leaf) are held in by the body's outer side, top and bottom, fading as their leading edge nears them;
-- past the inner side they fade over their Reach, or with none they are held in there too. A run keeps the theme's spec,
-- its art and its colors as it began; the close draws at the panel's strength as it began. A panel on the left of the
-- screen draws everything mirrored about the middle of its body, the art of what tiles the body kept the right way round.
-- The body's art tiles from where the panel's own fill starts (its top left, panel:FillRect(): past a docked body's
-- screen edge), else the body's, as the fill tiles it, so the pieces hand over to the panel with no jump on the bank.
local sunfire = {}
ns.Sunfire = sunfire
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, sunfire)

sunfire.Random = math.random
sunfire.BUDGET = 0.95
-- A window a part lights or moves over is at least this long (shorter, it went from nothing to full in one frame).
sunfire.MIN_SPAN = 0.03
-- Against a side it may not leave by, a small part fades over at least this many units as its leading edge nears it.
sunfire.FADE = 12
-- A crystal twinkles this many times a second.
sunfire.TWINKLE = 3

sunfire.KEYS = { Open = true, Close = true }
sunfire.OPEN_KEYS = { Reveal = true, Away = true, Trace = true, Burst = true, Phoenix = true, Gild = true,
  Crystals = true }
sunfire.TRACE_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Width = true, Tile = true,
  Time = true, Spark = true, SparkColor = true, SparkSize = true }
sunfire.BURST_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Time = true,
  Spin = true }
sunfire.PHOENIX_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Frames = true, Rate = true,
  Size = true, Time = true, Turns = true, Trail = true, TrailColor = true, TrailWidth = true, TrailLag = true,
  Segments = true, Reach = true }
sunfire.GILD_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, Leaf = true,
  LeafColor = true, LeafTile = true, Across = true, Down = true, Sweep = true, Stagger = true, Each = true }
sunfire.CRYSTALS_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Orbit = true, Turns = true, Time = true }
sunfire.CLOSE_KEYS = { Hide = true, Vanish = true, Burn = true, Ignite = true, Flames = true, Embers = true,
  Leaf = true, Radiance = true }
sunfire.BURN_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, In = true, Time = true,
  Columns = true, Ragged = true, Edge = true, EdgeColor = true, EdgeHeight = true }
sunfire.GLOW_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Time = true }
sunfire.FLAMES_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Height = true, Tile = true,
  Scroll = true }
sunfire.MOTE_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Life = true, Sway = true, Spin = true, Reach = true }

local N, SIZE, WINDOW, NAMES = "number", "size", "window", "names"
local MOTE_KINDS = { Colors = NAMES, Alpha = N, Count = N, Size = SIZE, Life = N, Sway = "sway", Spin = N, Reach = N }
local GLOW_KINDS = { Alpha = N, Size = N, Time = WINDOW }
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Trace = "Open.Trace", Burst = "Open.Burst", Phoenix = "Open.Phoenix",
    Gild = "Open.Gild", Crystals = "Open.Crystals" }, kinds = { Reveal = WINDOW, Away = WINDOW } },
  ["Open.Trace"] = { keys = "TRACE_KEYS", kinds = { Alpha = N, Width = N, Tile = N, Time = WINDOW, Spark = "texture?",
    SparkColor = "name?", SparkSize = N } },
  ["Open.Burst"] = { keys = "BURST_KEYS", kinds = { Alpha = N, Size = N, Time = WINDOW, Spin = N } },
  ["Open.Phoenix"] = { keys = "PHOENIX_KEYS", kinds = { Alpha = N, Frames = N, Rate = N, Size = N, Time = WINDOW,
    Turns = N, Trail = "texture?", TrailColor = "name?", TrailWidth = N, TrailLag = N, Segments = N, Reach = N } },
  ["Open.Gild"] = { keys = "GILD_KEYS", kinds = { Alpha = N, Tile = N, Leaf = "texture", LeafColor = "name?",
    LeafTile = N, Across = N, Down = N, Sweep = WINDOW, Stagger = N, Each = N } },
  ["Open.Crystals"] = { keys = "CRYSTALS_KEYS", kinds = { Colors = NAMES, Alpha = N, Count = N, Size = N,
    Orbit = "shares", Turns = N, Time = WINDOW } },
  Close = { keys = "CLOSE_KEYS", parts = { Burn = "Close.Burn", Ignite = "Close.Ignite", Flames = "Close.Flames",
    Embers = "Close.Embers", Leaf = "Close.Leaf", Radiance = "Close.Radiance" }, kinds = { Hide = N, Vanish = WINDOW } },
  ["Close.Burn"] = { keys = "BURN_KEYS", kinds = { Alpha = N, Tile = N, In = WINDOW, Time = WINDOW, Columns = N,
    Ragged = N, Edge = "texture?", EdgeColor = "name?", EdgeHeight = N } },
  ["Close.Ignite"] = { keys = "GLOW_KEYS", kinds = GLOW_KINDS },
  ["Close.Radiance"] = { keys = "GLOW_KEYS", kinds = GLOW_KINDS },
  ["Close.Flames"] = { keys = "FLAMES_KEYS", kinds = { Colors = NAMES, Alpha = N, Height = N, Tile = N, Scroll = N } },
  ["Close.Embers"] = { keys = "MOTE_KEYS", kinds = MOTE_KINDS },
  ["Close.Leaf"] = { keys = "MOTE_KEYS", kinds = MOTE_KINDS },
}

local function add(list, path, needs)
  for _, need in ipairs(needs) do
    table.insert(list, { path .. "." .. need[1], need[2] })
  end
end

local NEEDS = { { "Open.Reveal", WINDOW }, { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW } }
add(NEEDS, "Open.Trace", { { "Texture", "texture" }, { "Width", "positive" }, { "Tile", "positive?" }, { "Time", WINDOW },
  { "SparkSize", "positive?" } })
add(NEEDS, "Open.Burst", { { "Texture", "texture" }, { "Size", "positive" }, { "Time", WINDOW }, { "Spin", "number?" } })
add(NEEDS, "Open.Phoenix", { { "Texture", "texture" }, { "Frames", "whole" }, { "Rate", "nonnegative?" },
  { "Size", "positive" }, { "Time", WINDOW }, { "Turns", "turns?" }, { "TrailWidth", "positive?" },
  { "TrailLag", "positive?" }, { "Segments", "whole?" }, { "Reach", "nonnegative?" } })
add(NEEDS, "Open.Gild", { { "Texture", "texture" }, { "Tile", "positive?" }, { "Leaf", "texture" },
  { "LeafTile", "positive?" }, { "Across", "whole" }, { "Down", "whole" }, { "Sweep", WINDOW },
  { "Stagger", "nonnegative?" }, { "Each", "positive" } })
add(NEEDS, "Open.Crystals", { { "Texture", "texture" }, { "Count", "whole" }, { "Size", "positive" },
  { "Orbit", "shares?" }, { "Turns", "number?" }, { "Time", WINDOW } })
add(NEEDS, "Close.Burn", { { "Texture", "texture" }, { "Tile", "positive?" }, { "In", WINDOW }, { "Time", WINDOW },
  { "Columns", "whole" }, { "Ragged", "nonnegative?" }, { "EdgeHeight", "positive?" } })
add(NEEDS, "Close.Ignite", { { "Texture", "texture" }, { "Time", WINDOW } })
add(NEEDS, "Close.Radiance", { { "Texture", "texture" }, { "Size", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Close.Flames", { { "Texture", "texture" }, { "Height", "positive" }, { "Tile", "positive?" },
  { "Scroll", "number?" } })
for _, path in ipairs({ "Close.Embers", "Close.Leaf" }) do
  add(NEEDS, path, { { "Texture", "texture" }, { "Count", "whole" }, { "Size", SIZE }, { "Life", "positive" },
    { "Sway", "sway?" }, { "Spin", "number?" }, { "Reach", "nonnegative?" } })
end

local MESSAGES = {
  [N] = "a number",
  [SIZE] = "two numbers more than nothing, the first no larger",
  [WINDOW] = "two numbers from 0, the first earlier",
  [NAMES] = "palette names",
  shares = "two shares from 0 to 1",
  ["shares?"] = "two shares from 0 to 1",
  sway = "how far and how many a second, neither below 0",
  ["sway?"] = "how far and how many a second, neither below 0",
  whole = "a whole number more than nothing",
  ["whole?"] = "a whole number more than nothing",
  positive = "more than nothing",
  ["positive?"] = "more than nothing",
  ["nonnegative?"] = "no less than nothing",
  ["number?"] = "a number",
  ["turns?"] = "a number other than 0",
  ["name?"] = "a palette name",
  texture = "a texture",
  ["texture?"] = "a texture",
}

local EPS = 1e-6

-- Infinities and NaN pass as numbers but leave corners and texture coordinates NaN (the second review of the open).
local function finite(x)
  return type(x) ~= "number" or (x == x and x > -math.huge and x < math.huge)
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
  elseif kind == "shares" or kind == "shares?" then
    if v == nil then
      return kind == "shares?"
    end
    return two and v[1] >= 0 and v[1] <= 1 and v[2] >= 0 and v[2] <= 1
  elseif kind == "sway" or kind == "sway?" then
    if v == nil then
      return kind == "sway?"
    end
    return two and v[1] >= 0 and v[2] >= 0
  elseif kind == "whole?" then
    return v == nil or (type(v) == "number" and v >= 1 and v == math.floor(v))
  elseif kind == "whole" then
    return type(v) == "number" and v >= 1 and v == math.floor(v)
  elseif kind == "positive" then
    return type(v) == "number" and v > 0
  elseif kind == "positive?" then
    return v == nil or (type(v) == "number" and v > 0)
  elseif kind == "nonnegative?" then
    return v == nil or (type(v) == "number" and v >= 0)
  elseif kind == "number?" then
    return v == nil or type(v) == "number"
  elseif kind == "turns?" then
    return v == nil or (type(v) == "number" and v ~= 0)
  elseif kind == "name?" then
    return v == nil or type(v) == "string"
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

-- Check returns what a Panel.Sunfire gets wrong, each as "Panel.Sunfire.<path>: problem" (unknown keys, non-tables,
-- kinds, what a run needs, parts without what they belong to, the open's Reveal by BUDGET, the phoenix gone and the frame
-- traced before the panel shows, the crystals out by Away's end, the body over the panel before it fades and burning after
-- it has gone, the radiance lit from the burn's start until every ember and leaf has reached it, MIN_SPAN for the windows
-- a part lights or moves over); empty for one with nothing wrong. Bad data is refused here rather than drawn some way:
-- the hooks turn themselves off for the session on any failure in a run. BetterBags' own Check walks Texture and Color
-- names, not the Colors lists or the other color names: tools/spec/sunfire_spec.lua resolves every shipped theme's.
---@param spec table
---@return string[]
function sunfire:Check(spec)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Sunfire." .. path .. ": " .. text)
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
    return { "Panel.Sunfire: a table" }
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
  local function long(node, name, path)
    if ok(node, name, WINDOW) and span(node[name]) < self.MIN_SPAN - EPS then
      problem(path, "at least " .. self.MIN_SPAN .. " long")
    end
  end
  local O = part(spec, "Open")
  if O and fits(WINDOW, O.Reveal) and O.Reveal[2] > self.BUDGET then
    problem("Open.Reveal", "ends by " .. self.BUDGET .. ", the second a bank waits for its panel")
  end
  local Tr, Bs, Ph = part(O, "Trace"), part(O, "Burst"), part(O, "Phoenix")
  local Gi, Cr = part(O, "Gild"), part(O, "Crystals")
  local lasts = Tr or Bs or Ph or Gi or Cr
  if lasts and not named["Open.Away"] and not fits(WINDOW, O.Away) then
    problem("Open.Away", MESSAGES[WINDOW])
  end
  local revealed = O and fits(WINDOW, O.Reveal)
  local away = fits(WINDOW, O and O.Away)
  if away and ok(Ph, "Time", WINDOW) and Ph.Time[2] > O.Away[2] + EPS then
    problem("Open.Phoenix.Time", "ends by Away's end")
  end
  if revealed and ok(Bs, "Time", WINDOW) and Bs.Time[2] > O.Reveal[2] + EPS then
    problem("Open.Burst.Time", "ends by Reveal's end")
  end
  if ok(Gi, "Sweep", WINDOW) and ok(Gi, "Stagger", "positive") and Gi.Stagger > span(Gi.Sweep) + EPS then
    problem("Open.Gild.Stagger", "no longer than Sweep")
  end
  -- The last cell starts by Sweep's end and turns over Each.
  if revealed and ok(Gi, "Sweep", WINDOW) and ok(Gi, "Each", "positive") and Gi.Sweep[2] + Gi.Each > O.Reveal[1] + EPS then
    problem("Open.Gild.Sweep", "every cell turned by Reveal's start: the panel is handed the body's art whole")
  end
  if ok(Gi, "Each", "positive") and Gi.Each < self.MIN_SPAN - EPS then
    problem("Open.Gild.Each", "at least " .. self.MIN_SPAN .. " long")
  end
  if revealed and ok(Tr, "Time", WINDOW) and Tr.Time[2] > O.Reveal[2] + EPS then
    problem("Open.Trace.Time", "ends by Reveal's end")
  end
  if away and ok(Cr, "Time", WINDOW) and Cr.Time[2] > O.Away[2] + EPS then
    problem("Open.Crystals.Time", "ends by Away's end")
  end
  if lasts and revealed and away and O.Away[1] < O.Reveal[2] - EPS then
    problem("Open.Away", "from no earlier than Reveal's end")
  end
  -- Found by the bug review: an Away or an In of a ten-thousandth popped the lines and the columns.
  long(O, "Away", "Open.Away")
  long(Tr, "Time", "Open.Trace.Time")
  long(Bs, "Time", "Open.Burst.Time")
  long(Ph, "Time", "Open.Phoenix.Time")
  long(Cr, "Time", "Open.Crystals.Time")
  local C = part(spec, "Close")
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide + EPS then
    problem("Close.Vanish", "ends by Hide")
  end
  for _, name in ipairs({ "Ignite", "Flames", "Embers", "Leaf", "Radiance" }) do
    needs(C, name, "Burn", "Close." .. name, "it comes from the burn")
  end
  local Bu, Ig, Ra = part(C, "Burn"), part(C, "Ignite"), part(C, "Radiance")
  local vanished = C and fits(WINDOW, C.Vanish)
  if ok(Bu, "In", WINDOW) and vanished and Bu.In[2] > C.Vanish[1] + EPS then
    problem("Close.Burn.In", "up by Vanish's start")
  end
  if ok(Bu, "Time", WINDOW) and vanished and Bu.Time[1] < C.Vanish[2] - EPS then
    problem("Close.Burn.Time", "from no earlier than Vanish's end: the panel gone from under the fire")
  end
  if ok(Ig, "Time", WINDOW) and vanished and Ig.Time[1] < C.Vanish[2] - EPS then
    problem("Close.Ignite.Time", "from no earlier than Vanish's end")
  end
  if ok(Bu, "Time", WINDOW) and ok(Ra, "Time", WINDOW) then
    if Ra.Time[1] < Bu.Time[1] - EPS then
      problem("Close.Radiance.Time", "from no earlier than the burn's start")
    end
    local life = 0
    for _, name in ipairs({ "Embers", "Leaf" }) do
      local M = part(C, name)
      if ok(M, "Life", "positive") then life = math.max(life, M.Life) end
    end
    if Ra.Time[2] < Bu.Time[2] + life - EPS then
      problem("Close.Radiance.Time", "lit until the last ember and leaf reach it")
    end
  end
  long(Bu, "In", "Close.Burn.In")
  long(Bu, "Time", "Close.Burn.Time")
  long(Ig, "Time", "Close.Ignite.Time")
  long(Ra, "Time", "Close.Radiance.Time")
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4

---@class NextSunfireRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesSunfireRun')
end

function sunfire:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function sunfire:Spec()
  return style.Theme.Panel.Sunfire or nil
end

function sunfire:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function sunfire:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

function sunfire:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function sunfire:OpenTime()
  return self:OpenLock()
end

function sunfire:CloseTime()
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
    if O.Trace or O.Burst or O.Phoenix or O.Gild or O.Crystals then last(O.Away[2]) end
    for _, name in ipairs({ "Burst", "Phoenix" }) do
      if O[name] ~= nil then last(O[name].Time[2]) end
    end
    if O.Crystals ~= nil then last(O.Crystals.Time[2]) end
    return clear
  end
  last(O.Hide)
  local Bu = O.Burn
  if Bu ~= nil then
    last(Bu.Time[2])
    for _, name in ipairs({ "Embers", "Leaf" }) do
      if O[name] ~= nil then last(Bu.Time[2] + O[name].Life) end
    end
    for _, name in ipairs({ "Ignite", "Radiance" }) do
      if O[name] ~= nil then last(O[name].Time[2]) end
    end
  end
  return clear
end

function sunfire:ClearTime(phase)
  return clearOf(self:Spec(), phase)
end

function sunfire:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(39)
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
  return range[1] + (range[2] - range[1]) * sunfire.Random()
end

local function smoothstep(e0, e1, x)
  local t = clamp((x - e0) / (e1 - e0), 0, 1)
  return t * t * (3 - 2 * t)
end

local function lerp(a, b, f)
  return a + (b - a) * f
end

-- ends returns how strongly something shows a share u through its window: in over the first tenth, out over the last.
local function ends(u)
  return smoothstep(0, 0.1, u) * (1 - smoothstep(0.9, 1, u))
end

local function take(drawLayer, sublevel)
  local t = table.remove(sunfire.pool)
  if t == nil then
    local layer = sunfire:Layer()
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

-- paint gives a texture its art (file, the part's Texture unless named) and blend mode (the part's, else blend; forced
-- when force is set) and returns its color, read now (colorName names one in place of the part's Color). Art that tiles
-- repeats both ways; everything else clamps (both set every time: a pooled texture keeps nothing).
local function paint(t, spec, blend, colorName, tiled, file, force)
  local wrap = tiled and "REPEAT" or "CLAMP"
  t:SetTexture(style:TexturePath(file or spec.Texture), wrap, wrap)
  t:SetBlendMode(force or spec.BlendMode or blend)
  return { style:RGBA(colorName or spec.Color or "White", spec.Alpha) }
end

local function tint(t, c, strength)
  t:SetVertexColor(c[1], c[2], c[3], c[4] * strength)
end

-- Draw layers (ARTWORK sublevels), back to front.
-- How far from upright the phoenix's heading is when its art starts squeezing to turn over: |cos| of the heading.
local FLIP = 0.5

local LAYERS = { art = 0, gold = 1, strip = 2, crystal = 3, burst = 4, trail = 5, phoenix = 6, spark = 7,
  column = 0, edge = 1, flame = 2, ignite = 3, radiance = 4, leaf = 5, ember = 6 }

function sunfire:Begin(panel, phase)
  local S = self:Spec()
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    bottom = top - height, right = left + width,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, clear = clearOf(S, phase), elapsed = 0,
    strips = {}, sparks = {}, crystals = {}, trail = {}, gild = {}, columns = {}, embers = {}, leaves = {}, taken = {},
    -- The panel's strength as it begins: a panel closed part shown burns at that strength.
    strength = phase == "Close" and panel.frame and panel.frame:GetAlpha() or 1,
  }, { __index = runProto })
  -- Where the panel's own fill starts, the origin of its art's tiling (BetterBags next/panel.lua FillRect).
  if type(panel.FillRect) == "function" then
    local fl, ft = panel:FillRect()
    if type(fl) == "number" and type(ft) == "number" then
      run.fillLeft, run.fillTop = fl, ft
    end
  end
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
-- body's, so a mirrored panel's art is the right way round and the pieces hand over to the fill seamlessly.
function runProto:art(x, y, tile)
  local fl, ft = self.fillLeft or self.bodyLeft, self.fillTop or self.bodyTop
  local fromLeft = (self.mirrored and 2 * self.axis - x or x) - fl
  return fromLeft / (tile or self.w), (ft - y) / (tile or self.h)
end

function runProto:beginOpen()
  local O = self.timing
  local Tr, Bs, Ph, Gi, Cr = O.Trace, O.Burst, O.Phoenix, O.Gild, O.Crystals
  if Gi ~= nil then
    local A, D = Gi.Across, Gi.Down
    local cw, ch = self.w / A, self.h / D
    -- From the middle outward: by a cell's middle's distance from the body's, the farthest last.
    local far = math.sqrt((self.w / 2 - cw / 2) ^ 2 + (self.h / 2 - ch / 2) ^ 2)
    local stagger = math.min(Gi.Stagger or 0, span(Gi.Sweep))
    for j = 1, D do
      for i = 1, A do
        local c = { i = i, j = j, x = self.bodyLeft + cw * (i - 0.5), y = self.bodyTop - ch * (j - 0.5), cw = cw, ch = ch,
          art = self:take(LAYERS.art), gold = self:take(LAYERS.gold) }
        local share = far > 0 and math.sqrt((c.x - self.cx) ^ 2 + (c.y - self.cy) ^ 2) / far or 0
        c.start = Gi.Sweep[1] + (span(Gi.Sweep) - stagger) * share + stagger * sunfire.Random()
        self.artColor = paint(c.art, Gi, "BLEND", nil, true)
        self.goldColor = paint(c.gold, Gi, "BLEND", Gi.LeafColor or Gi.Color, true, Gi.Leaf)
        table.insert(self.gild, c)
      end
    end
  end
  if Tr ~= nil then
    for k = 1, 4 do
      self.strips[k] = self:take(LAYERS.strip)
      self.traceColor = paint(self.strips[k], Tr, "ADD", nil, true)
    end
    if Tr.Spark ~= nil then
      for k = 1, 2 do
        self.sparks[k] = self:take(LAYERS.spark)
        self.sparkColor = paint(self.sparks[k], Tr, "ADD", Tr.SparkColor or Tr.Color, false, Tr.Spark, "ADD")
      end
    end
  end
  if Bs ~= nil then
    self.burst = self:take(LAYERS.burst)
    self.burstColor = paint(self.burst, Bs, "ADD")
  end
  if Ph ~= nil then
    self.phoenix = self:take(LAYERS.phoenix)
    self.phoenixColor = paint(self.phoenix, Ph, "BLEND")
    if Ph.Trail ~= nil then
      for k = 1, Ph.Segments or 8 do
        self.trail[k] = self:take(LAYERS.trail)
        self.trailColor = paint(self.trail[k], Ph, "ADD", Ph.TrailColor or Ph.Color, false, Ph.Trail, "ADD")
      end
    end
  end
  if Cr ~= nil then
    local names = Cr.Colors or { "White" }
    for i = 1, Cr.Count do
      local t = self:take(LAYERS.crystal)
      table.insert(self.crystals, { i = i, texture = t, color = paint(t, Cr, "BLEND", names[(i - 1) % #names + 1]),
        phase = 2 * math.pi * sunfire.Random() })
    end
  end
end

-- frontOf returns where a column's burn front is at time t (from the body's top at the burn's start to its bottom at its
-- end, offset by the column's own share of Ragged, none at either end).
function runProto:frontOf(c, t)
  local Bu = self.timing.Burn
  local e = smoothstep(Bu.Time[1], Bu.Time[2], t)
  local base = self.bodyTop - self.h * e
  return clamp(base + (Bu.Ragged or 0) * self.s * c.off * math.sin(math.pi * e), self.bottom, self.bodyTop)
end

-- radiance returns the radiance's middle and size: at the body's top middle, at most the body (without one, a point a
-- quarter of the smaller side below the top middle).
function runProto:radianceAt()
  local Ra = self.timing.Radiance
  local size = Ra and math.min(Ra.Size * self.s, self.w, self.h) or math.min(self.w, self.h) / 2
  return self.cx, self.bodyTop - size / 2, size
end

function runProto:beginMotes(M, list, sublevel, blend)
  local names = M.Colors or { "White" }
  local rx, ry, rsize = self:radianceAt()
  local Bu = self.timing.Burn
  local margin = M.Size[2] * self.s
  for i = 1, M.Count do
    local t = self:take(sublevel)
    local m = { texture = t, color = paint(t, M, blend, names[(i - 1) % #names + 1]), born = between(Bu.Time),
      size = between(M.Size) * self.s, phase = 2 * math.pi * sunfire.Random(), turn = sunfire.Random() < 0.5 and -1 or 1 }
    local x = self.bodyLeft + self.w * sunfire.Random()
    local column = self.columns[clamp(math.floor((x - self.bodyLeft) / self.w * #self.columns) + 1, 1, #self.columns)]
    m.x0 = clamp(x, self.bodyLeft + margin, math.max(self.bodyLeft + margin, self.right - margin))
    m.y0 = clamp(self:frontOf(column, m.born), self.bottom + margin, math.max(self.bottom + margin, self.bodyTop - margin))
    m.tx = rx + (2 * sunfire.Random() - 1) * 0.3 * rsize / 2
    m.ty = ry + (2 * sunfire.Random() - 1) * 0.3 * rsize / 2
    table.insert(list, m)
  end
end

function runProto:beginClose()
  local C = self.timing
  local Bu, Ig, Fl, Em, Le, Ra = C.Burn, C.Ignite, C.Flames, C.Embers, C.Leaf, C.Radiance
  if Bu == nil then
    return
  end
  local n = Bu.Columns
  for k = 1, n do
    local c = { k = k, x0 = self.bodyLeft + self.w * (k - 1) / n, x1 = self.bodyLeft + self.w * k / n,
      off = 2 * sunfire.Random() - 1, texture = self:take(LAYERS.column) }
    self.burnColor = paint(c.texture, Bu, "BLEND", nil, true)
    if Bu.Edge ~= nil then
      c.edge = self:take(LAYERS.edge)
      self.edgeColor = paint(c.edge, Bu, "ADD", Bu.EdgeColor or Bu.Color, true, Bu.Edge, "ADD")
    end
    if Fl ~= nil then
      c.flame = self:take(LAYERS.flame)
      paint(c.flame, Fl, "ADD", (Fl.Colors or { "White" })[1], true)
    end
    table.insert(self.columns, c)
  end
  if Fl ~= nil then
    self.flameColors = {}
    for _, name in ipairs(Fl.Colors or { "White" }) do
      table.insert(self.flameColors, { style:RGBA(name, Fl.Alpha) })
    end
  end
  if Ig ~= nil then
    self.ignite = self:take(LAYERS.ignite)
    self.igniteColor = paint(self.ignite, Ig, "ADD")
  end
  if Ra ~= nil then
    self.radiance = self:take(LAYERS.radiance)
    self.radianceColor = paint(self.radiance, Ra, "ADD")
  end
  if Em ~= nil then
    self:beginMotes(Em, self.embers, LAYERS.ember, "ADD")
  end
  if Le ~= nil then
    self:beginMotes(Le, self.leaves, LAYERS.leaf, "BLEND")
  end
end

-- windings returns the signed doubled areas of the two triangles the client draws of a quad (UL LL UR, LR UR LL).
local function windings(a, b, c, d)
  return (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x), (c.x - d.x) * (b.y - d.y) - (c.y - d.y) * (b.x - d.x)
end

-- quad draws a texture with its corners UL a, LL b, UR c, LR d (mirrored), turned over when both triangles the client
-- draws together come out the wrong way round (one alone has no area when two corners meet).
function runProto:quad(t, a, b, c, d)
  if self.mirrored then
    local m = 2 * self.axis
    a = { x = m - a.x, y = a.y, u = a.u, v = a.v }
    b = { x = m - b.x, y = b.y, u = b.u, v = b.v }
    c = { x = m - c.x, y = c.y, u = c.u, v = c.v }
    d = { x = m - d.x, y = d.y, u = d.u, v = d.v }
  end
  local first, second = windings(a, b, c, d)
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

-- tiledBox draws a texture over a rectangle of the body, its art tiling the body from its top left (u and v straight
-- from art, never reordered: a mirrored panel's art then reads the right way round).
function runProto:tiledBox(t, x0, x1, y0, y1, tile)
  local u0, v0 = self:art(x0, y1, tile)
  local u1, v1 = self:art(x1, y0, tile)
  self:box(t, x0, x1, y0, y1, u0, u1, v0, v1)
end

-- turned draws a texture w x h about x, y, turned by angle (radians, counterclockwise).
function runProto:turned(t, x, y, w, h, angle)
  local c, s = math.cos(angle), math.sin(angle)
  local function at(dx, dy, u, v)
    return { x = x + dx * c - dy * s, y = y + dx * s + dy * c, u = u, v = v }
  end
  self:quad(t, at(-w / 2, h / 2, 0, 0), at(-w / 2, -h / 2, 0, 1), at(w / 2, h / 2, 1, 0), at(w / 2, -h / 2, 1, 1))
end

-- reachOf returns how strongly something at x, half its size half, shows past the body's inner side (unmirrored: its
-- left): fully while its leading edge is in the body, fading over the reach, nothing once that edge has passed it.
function runProto:reachOf(reach, x, half)
  local edge = self.bodyLeft - reach
  local lead = x - half
  if lead >= self.bodyLeft or reach <= 0 then
    return lead >= self.bodyLeft - EPS and 1 or 0
  end
  return clamp((lead - edge) / reach, 0, 1)
end

-- held keeps a small part at x, y, ex and ey its half extents, inside the body but by its inner side: against the outer
-- side, the top and the bottom it is held in, fading as its leading edge nears them (over half its larger half extent,
-- at least FADE units); past the inner side it fades over reach (reachOf), or with no reach it is held in there too.
-- Returns its place and how strongly it shows.
function runProto:held(x, y, ex, ey, reach)
  local band = math.max(math.max(ex, ey) * 0.5, sunfire.FADE * self.s)
  local shows = clamp((self.right - (x + ex)) / band, 0, 1) * clamp((self.bodyTop - (y + ey)) / band, 0, 1)
    * clamp(((y - ey) - self.bottom) / band, 0, 1)
  if (reach or 0) > 0 then
    shows = shows * self:reachOf(reach, x, ex)
  else
    shows = shows * clamp(((x - ex) - self.bodyLeft) / band, 0, 1)
    x = math.max(x, self.bodyLeft + ex)
  end
  x = math.min(x, self.right - ex)
  y = clamp(y, self.bottom + ey, math.max(self.bottom + ey, self.bodyTop - ey))
  return x, y, shows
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

-- strip draws a line of light from p0 to p1 along an edge of the body, Width in from it (n, the way in), its art from
-- u0 to u1 along it and across it from the edge.
function runProto:strip(t, p0, p1, n, width, u0, u1)
  self:quad(t, { x = p0[1], y = p0[2], u = u0, v = 0 }, { x = p0[1] + n[1] * width, y = p0[2] + n[2] * width, u = u0, v = 1 },
    { x = p1[1], y = p1[2], u = u1, v = 0 }, { x = p1[1] + n[1] * width, y = p1[2] + n[2] * width, u = u1, v = 1 })
end

function runProto:drawTrace(Tr, t, away)
  local s = self.s
  local W = math.min(Tr.Width * s, self.w / 2, self.h / 2)
  local tile = (Tr.Tile or Tr.Width) * s
  local L, R, T, B = self.bodyLeft, self.right, self.bodyTop, self.bottom
  -- Two paths from the top inner corner: the top then the outer side; the inner side then the bottom. Each segment:
  -- where it starts, its way, its length, the way in, how far along its path it starts.
  local paths = {
    { { { L, T }, { 1, 0 }, self.w, { 0, -1 }, 0 }, { { R, T - W }, { 0, -1 }, self.h - W, { -1, 0 }, self.w } },
    { { { L, T - W }, { 0, -1 }, self.h - W, { 1, 0 }, 0 },
      { { L + W, B }, { 1, 0 }, math.max(0, self.w - 2 * W), { 0, 1 }, self.h - W } },
  }
  local p = smoothstep(Tr.Time[1], Tr.Time[2], t)
  local u = (t - Tr.Time[1]) / span(Tr.Time)
  local strength = away
  -- The heads run along the lines' middle (the body inset half a line), each the same share of its way as its lines
  -- are of theirs: found by the bug review, a head put on each line's middle jumped about a line's width across each
  -- corner as its tracer turned it.
  local mids = {
    { { L + W / 2, T - W / 2 }, { R - W / 2, T - W / 2 }, { R - W / 2, B + W / 2 } },
    { { L + W / 2, T - W / 2 }, { L + W / 2, B + W / 2 }, { R - W / 2, B + W / 2 } },
  }
  local k = 0
  for n, path in ipairs(paths) do
    local length = path[1][3] + path[2][3]
    local traced = p * length
    local m = mids[n]
    local first = math.abs(m[2][1] - m[1][1]) + math.abs(m[2][2] - m[1][2])
    local second = math.abs(m[3][1] - m[2][1]) + math.abs(m[3][2] - m[2][2])
    local along = p * (first + second)
    local head
    if along <= first then
      local f = first > 0 and along / first or 0
      head = { lerp(m[1][1], m[2][1], f), lerp(m[1][2], m[2][2], f) }
    else
      local f = second > 0 and (along - first) / second or 1
      head = { lerp(m[2][1], m[3][1], f), lerp(m[2][2], m[3][2], f) }
    end
    for _, seg in ipairs(path) do
      k = k + 1
      local drawn = clamp(traced - seg[5], 0, seg[3])
      local strip = self.strips[k]
      local x0, y0 = seg[1][1], seg[1][2]
      local x1, y1 = x0 + seg[2][1] * drawn, y0 + seg[2][2] * drawn
      -- Shown from the trace's start at no length (a line growing from its corner, not popping on as it turns it).
      if u <= 0 or strength <= 0 then
        strip:Hide()
      else
        self:strip(strip, { x0, y0 }, { x1, y1 }, seg[4], W, seg[5] / tile, (seg[5] + drawn) / tile)
        tint(strip, self.traceColor, strength)
      end
    end
    local spark = self.sparks[n]
    if spark then
      local a = (u > 0 and u < 1) and ends(u) or 0
      if a <= 0 then
        spark:Hide()
      else
        local size = math.min((Tr.SparkSize or Tr.Width * 3) * s, self.w, self.h)
        local x = clamp(head[1], L + size / 2, R - size / 2)
        local y = clamp(head[2], B + size / 2, T - size / 2)
        self:box(spark, x - size / 2, x + size / 2, y - size / 2, y + size / 2)
        tint(spark, self.sparkColor, a)
      end
    end
  end
end

-- birdAt returns where the phoenix is a share u through its flight (unmirrored), its size and half its diagonal: out of
-- the body's middle, spiralling out over the first three tenths onto an ellipse held in by half its diagonal, Turns
-- times round it counterclockwise from below (eased), and over the last fifth out past the inner side by its reach.
function runProto:birdAt(Ph, u)
  local s = self.s
  local size = math.min(Ph.Size * s, self.w / 2, self.h / 2)
  local d = size / 2 * math.sqrt(2)
  local rx, ry = math.max(0, self.w / 2 - d), math.max(0, self.h / 2 - d)
  local k = smoothstep(0, 0.3, u)
  local angle = -math.pi / 2 + 2 * math.pi * (Ph.Turns or 1) * smoothstep(0, 1, u)
  local x, y = self.cx + rx * k * math.cos(angle), self.cy + ry * k * math.sin(angle)
  local exit = self.bodyLeft - (Ph.Reach or 0) * s + d
  return lerp(x, exit, smoothstep(0.8, 1, u)), y, size, d
end

-- drawPhoenix draws the phoenix where it is, turned to the way it flies (its art, drawn flying toward the inner side,
-- turned over when it flies toward the outer side), growing out of the middle, and its trail: a ribbon along the path it
-- flew over the last TrailLag seconds, tapering from TrailWidth at the bird to nothing.
function runProto:drawPhoenix(Ph, t)
  local span0 = span(Ph.Time)
  local u = (t - Ph.Time[1]) / span0
  local x, y, size, d = self:birdAt(Ph, clamp(u, 0, 1))
  local reach = (Ph.Reach or 0) * self.s
  local shows = reach > 0 and self:reachOf(reach, x, d) or 1
  local a = (u > 0 and u < 1) and ends(u) * shows or 0
  if a <= 0 then
    self.phoenix:Hide()
    for _, seg in ipairs(self.trail) do seg:Hide() end
    return
  end
  local x0, y0 = self:birdAt(Ph, clamp(u - 1e-4, 0, 1))
  local x1, y1 = self:birdAt(Ph, clamp(u + 1e-4, 0, 1))
  local dx, dy = x1 - x0, y1 - y0
  if math.abs(dx) + math.abs(dy) > 1e-9 then
    self.heading = math.atan2(dy, dx)
  end
  local heading = self.heading or math.pi
  -- Turned to its heading, its art (drawn flying toward the inner side) turned over across its length when it flies
  -- toward the outer side, so it stays upright: squeezed through edge-on as its heading comes within FLIP's 30 degrees
  -- of upright, never mirrored at once (the second review: it turned over in one frame at full strength,
  -- three times a flight).
  local turn = heading - math.pi
  local upright = clamp(-math.cos(heading) / FLIP, -1, 1)
  self.flipped = upright < 0
  local now = size * (0.3 + 0.7 * smoothstep(0, 0.2, u))
  local F = Ph.Frames
  local frame = math.floor((t - Ph.Time[1]) * (Ph.Rate or 0)) % F + 1
  local u0, u1 = (frame - 1) / F, frame / F
  local c, sn = math.cos(turn), math.sin(turn)
  local function at(px, py, uu, vv)
    py = py * upright
    return { x = x + px * c - py * sn, y = y + px * sn + py * c, u = uu, v = vv }
  end
  local h = now / 2
  self:quad(self.phoenix, at(-h, h, u0, 0), at(-h, -h, u0, 1), at(h, h, u1, 0), at(h, -h, u1, 1))
  tint(self.phoenix, self.phoenixColor, a)
  local n = #self.trail
  if n > 0 then
    local lag = Ph.TrailLag or 0.15
    local width = math.min((Ph.TrailWidth or Ph.Size / 3) * self.s, size)
    local pts = {}
    for j = 0, n do
      local px, py = self:birdAt(Ph, clamp(u - lag / span0 * j / n, 0, 1))
      pts[j] = { px, py }
    end
    local nx, ny = 0, 1
    for j = 1, n do
      local p0, p1 = pts[j - 1], pts[j]
      local ex, ey = p0[1] - p1[1], p0[2] - p1[2]
      local len = math.sqrt(ex * ex + ey * ey)
      if len > 1e-9 then
        nx, ny = -ey / len, ex / len
      end
      local w0, w1 = width * (1 - (j - 1) / n) / 2, width * (1 - j / n) / 2
      self:quad(self.trail[j], { x = p0[1] + nx * w0, y = p0[2] + ny * w0, u = (j - 1) / n, v = 0 },
        { x = p0[1] - nx * w0, y = p0[2] - ny * w0, u = (j - 1) / n, v = 1 },
        { x = p1[1] + nx * w1, y = p1[2] + ny * w1, u = j / n, v = 0 },
        { x = p1[1] - nx * w1, y = p1[2] - ny * w1, u = j / n, v = 1 })
      tint(self.trail[j], self.trailColor, a)
    end
  end
end

-- drawGild draws each cell turning in from edge-on: gold leaf face on at a third of Each, edge-on at two thirds where it
-- turns over to the body's art, face on by its end; its art squeezed across it as it turns, faded in and out near
-- edge-on.
function runProto:drawGild(Gi, t, away)
  local s = self.s
  for _, c in ipairs(self.gild) do
    local f = (t - c.start) / Gi.Each
    if f <= 0 then
      c.gold:Hide()
      c.art:Hide()
    else
      f = math.min(f, 1)
      local width = c.cw * math.abs(math.sin(1.5 * math.pi * f))
      local x0, x1 = c.x - width / 2, c.x + width / 2
      local y0, y1 = c.y - c.ch / 2, c.y + c.ch / 2
      local gold = f < 2 / 3
      local face, other = gold and c.gold or c.art, gold and c.art or c.gold
      local tile = gold and (Gi.LeafTile or Gi.Tile) or Gi.Tile
      tile = tile and tile * s
      local ua, va = self:art(c.x - c.cw / 2, y1, tile)
      local ub, vb = self:art(c.x + c.cw / 2, y0, tile)
      other:Hide()
      -- In from edge-on and out to it again, the art in from where it turned over: a card a pixel or two wide at full
      -- strength popped on and off as it turned (the smoothness check).
      local strength = gold and smoothstep(0, 0.15, f) * (1 - smoothstep(0.55, 2 / 3, f)) or smoothstep(2 / 3, 0.8, f) * away
      if strength <= 0 then
        face:Hide()
      else
        self:box(face, x0, x1, y0, y1, ua, ub, va, vb)
        tint(face, gold and self.goldColor or self.artColor, strength)
      end
    end
  end
end

function runProto:drawOpen(t)
  local O, s = self.timing, self.s
  local away = O.Away and 1 - smoothstep(O.Away[1], O.Away[2], t) or 1
  local Tr, Bs, Ph, Gi, Cr = O.Trace, O.Burst, O.Phoenix, O.Gild, O.Crystals
  if Tr ~= nil then
    self:drawTrace(Tr, t, away)
  end
  if Gi ~= nil then
    self:drawGild(Gi, t, away)
  end
  if Bs ~= nil then
    local u = (t - Bs.Time[1]) / span(Bs.Time)
    if u <= 0 or u >= 1 then
      self.burst:Hide()
    else
      -- Inside the body however it turns.
      local size = math.min(Bs.Size * s, math.min(self.w, self.h) / math.sqrt(2))
      self:turned(self.burst, self.cx, self.cy, size, size, math.rad(Bs.Spin or 0) * t)
      tint(self.burst, self.burstColor, math.sin(math.pi * u))
    end
  end
  if Ph ~= nil then
    self:drawPhoenix(Ph, t)
  end
  if Cr ~= nil then
    local size0 = math.min(Cr.Size * s, self.w / 4, self.h / 4)
    local orbit = Cr.Orbit or { 0.6, 0.4 }
    local rx = math.max(0, orbit[1] * self.w / 2 - size0 / 2)
    -- A crystal is twice as tall as it is wide.
    local ry = math.max(0, orbit[2] * self.h / 2 - size0)
    local env = smoothstep(Cr.Time[1], Cr.Time[1] + 0.2 * span(Cr.Time), t)
      * (1 - smoothstep(Cr.Time[2] - 0.2 * span(Cr.Time), Cr.Time[2], t))
    for _, c in ipairs(self.crystals) do
      local angle = 2 * math.pi * ((c.i - 1) / Cr.Count + (Cr.Turns or 0) * (t - Cr.Time[1]))
      local depth = math.sin(angle)
      local a = env * (0.65 + 0.35 * depth) * (0.85 + 0.15 * math.sin(2 * math.pi * sunfire.TWINKLE * t + c.phase))
      if t <= Cr.Time[1] or t >= Cr.Time[2] or a <= 0 then
        c.texture:Hide()
      else
        local size = size0 * (0.8 + 0.2 * depth)
        local x, y = self.cx + rx * math.cos(angle), self.cy + ry * math.sin(angle)
        self:box(c.texture, x - size / 2, x + size / 2, y - size, y + size)
        tint(c.texture, c.color, a)
      end
    end
  end
end

-- ramp returns the color a share p of the way along colors (each a color), the last from p = 1.
local function ramp(colors, p)
  local n = #colors
  if n == 1 then
    return colors[1]
  end
  local at = clamp(p, 0, 1) * (n - 1)
  local i = math.min(math.floor(at) + 1, n - 1)
  local f = at - (i - 1)
  local a, b = colors[i], colors[i + 1]
  return { lerp(a[1], b[1], f), lerp(a[2], b[2], f), lerp(a[3], b[3], f), lerp(a[4], b[4], f) }
end

function runProto:drawMotes(M, list, t, strength, flutter)
  local reach = (M.Reach or 0) * self.s
  local sway = M.Sway or { 0, 0 }
  for _, m in ipairs(list) do
    local age = t - m.born
    if age < 0 or age >= M.Life - EPS then
      m.texture:Hide()
    else
      local life = age / M.Life
      local k = smoothstep(0, 1, life)
      local x = lerp(m.x0, m.tx, k) + sway[1] * self.s * math.sin(2 * math.pi * sway[2] * age + m.phase)
        * math.sin(math.pi * life)
      local y = lerp(m.y0, m.ty, k)
      local half = flutter and m.size * math.sqrt(2) / 2 or m.size / 2
      local shows
      x, y, shows = self:held(x, y, half, half, reach)
      local a = math.sin(math.pi * life) * shows * strength
      if a <= 0 then
        m.texture:Hide()
      elseif flutter then
        -- Gold leaf: turning at Spin, flipping (its width the cosine of a slower turn, never under a third).
        local flip = 0.35 + 0.65 * math.abs(math.cos(math.pi * 1.2 * age + m.phase))
        self:turned(m.texture, x, y, m.size * flip, m.size, m.turn * math.rad(M.Spin or 0) * age + m.phase)
        tint(m.texture, m.color, a)
      else
        self:box(m.texture, x - half, x + half, y - half, y + half)
        tint(m.texture, m.color, a)
      end
    end
  end
end

function runProto:drawClose(t)
  local C, s = self.timing, self.s
  local strength = self.strength
  local Bu, Ig, Fl, Em, Le, Ra = C.Burn, C.Ignite, C.Flames, C.Embers, C.Leaf, C.Radiance
  if Bu == nil then
    return
  end
  local come = smoothstep(Bu.In[1], Bu.In[2], t)
  local p = (t - Bu.Time[1]) / span(Bu.Time)
  local burning = (p > 0 and p < 1) and ends(p) * strength or 0
  local tile = Bu.Tile and Bu.Tile * s
  for _, c in ipairs(self.columns) do
    local front = self:frontOf(c, t)
    if come <= 0 or front - self.bottom < 0.5 then
      c.texture:Hide()
    else
      self:tiledBox(c.texture, c.x0, c.x1, self.bottom, front, tile)
      tint(c.texture, self.burnColor, come * strength)
    end
    if c.edge then
      local eh = (Bu.EdgeHeight or 8) * s
      local y0 = math.max(self.bottom, front - eh)
      if burning <= 0 or front - y0 < 0.5 then
        c.edge:Hide()
      else
        local u0 = self:art(c.x0, 0, 4 * eh)
        local u1 = self:art(c.x1, 0, 4 * eh)
        self:box(c.edge, c.x0, c.x1, y0, front, u0, u1, 0, (front - y0) / eh)
        tint(c.edge, self.edgeColor, burning)
      end
    end
    if c.flame then
      local fh = Fl.Height * s
      local y1 = math.min(self.bodyTop, front + fh)
      if burning <= 0 or y1 - front < 0.5 then
        c.flame:Hide()
      else
        -- Its art drifting along the front Scroll tiles a second, cut at the body's top (its bottom on the front).
        local ftile = (Fl.Tile or Fl.Height) * s
        -- Toward the inner side on either side of the screen (found by the bug review: not mirrored on the bank).
        local drift = (self.mirrored and -1 or 1) * (Fl.Scroll or 0) * t
        local u0 = self:art(c.x0, 0, ftile) + drift
        local u1 = self:art(c.x1, 0, ftile) + drift
        self:box(c.flame, c.x0, c.x1, front, y1, u0, u1, 1 - (y1 - front) / fh, 1)
        tint(c.flame, ramp(self.flameColors, p), burning)
      end
    end
  end
  if self.ignite then
    local u = (t - Ig.Time[1]) / span(Ig.Time)
    if u <= 0 or u >= 1 then
      self.ignite:Hide()
    else
      self:box(self.ignite, self.bodyLeft, self.right, self.bottom, self.bodyTop)
      tint(self.ignite, self.igniteColor, math.sin(math.pi * u) * strength)
    end
  end
  if self.radiance then
    local u = (t - Ra.Time[1]) / span(Ra.Time)
    if u <= 0 or u >= 1 then
      self.radiance:Hide()
    else
      local x, y, size = self:radianceAt()
      self:box(self.radiance, x - size / 2, x + size / 2, y - size / 2, y + size / 2)
      tint(self.radiance, self.radianceColor, math.sin(math.pi * u) * strength)
    end
  end
  if Le ~= nil then
    self:drawMotes(Le, self.leaves, t, strength, true)
  end
  if Em ~= nil then
    self:drawMotes(Em, self.embers, t, strength, false)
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
  sunfire.living[self] = true
  local driver = sunfire:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      sunfire:Step(elapsed)
    end)
  end
end

function sunfire:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

sunfire.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = sunfire.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function sunfire:Step(elapsed)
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
  sunfire.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(sunfire.pool, t)
  end
  self.burst, self.phoenix, self.ignite, self.radiance = nil, nil, nil, nil
  self.strips, self.sparks, self.crystals, self.trail, self.gild = {}, {}, {}, {}, {}
  self.columns, self.embers, self.leaves, self.taken = {}, {}, {}, {}
end

sunfire:Init()
