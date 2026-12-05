local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no hatch then, and HeraldHooks, finding no engine, leaves every panel
-- alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Hatch opens a Next panel as it hatches out of a cracking dragon egg, and closes it as a blast of evoker flame chars
-- it to embers that scatter like scales (Panel.Hatch; the Races - Dracthyr theme; asked: "maybe open is the window
-- hatching out of a cracking dragon egg, and close is a blast of evoker flame that chars it to embers that scatter like
-- scales? be super creative here. go nuts."). The sibling of Herald.lua ... Brush.lua: the same contract, driven by
-- HeraldHooks, the same means (pooled 1 x 1 quads on its own layer over every panel, their corners moved with
-- SetVertexOffset).
--
-- Opening (Unfold): an egg (Egg) Size across appears in the body's middle (at most HOLD of the body each way), growing
-- from 0.6 of its size and fading in over Appear. It is drawn as Shell's Across x Down pieces of its own art, tiling it
-- exactly, so nothing is handed over when it breaks. It rocks about its bottom middle (Rock: degrees, swings a second),
-- the swing growing in and dying out again by Burst. Cracks run through it a stage at a time (Cracks: Frames stages side
-- by side in its art, each only the new cracks, each fading in over its share of Time and staying), each stage kicking
-- the egg KICK larger and back over KICK_TIME; a light (Glow) beats behind it, a halo round it, brighter with every
-- stage, and goes out as it bursts. At Burst the pieces fly apart from its middle (Speed), turning (Spin), falling
-- (Gravity), fading over the shell's Life, their cracks with them; a flash of light (Flash) swells once from its middle
-- over Time; sparks (Sparks) burst out of it. The body's own art (Emerge) grows out of where the egg was to the whole
-- body over Grow, fading in as it grows (EMERGE_IN), laid where it lies on the body (never stretched); the panel shows
-- under it over Reveal, and it fades over Away.
--
-- Closing (Raise): the body turns to Across x Down cells of its own art (Cells) over In as the panel fades (Vanish) and
-- hides (Hide). A wall of flame (Flame) crosses the body from its outer side to its inner over Sweep, its art flowing up
-- (Scroll), its colour swirling through Colors to the last (Pyre's prismatic swirl, turning red). Each cell, Stagger at
-- most after the front reaches its middle, burns over Burn: it chars toward Char by CHAR of it, its embers (Embers, a
-- glowing crack network over it, added) flaring and dying, and from FLAKE of it flakes away (shrinking to three tenths,
-- turning Turn degrees, fading as (1 - g)^3: at (1 - g)^2 from 0.4, dim squares lingered in the storyboard),
-- shedding Each glowing scales (Scales) between SHED's shares of Burn. A
-- scale rises (Lift) and drifts toward the inner side (Drift), swaying (Sway) and fluttering (turning at Spin, its width
-- the cosine of its turn), cooling over its Life. Sparks rise from the front.
--
-- Nothing leaves the body but by its inner side, the side open to the world, by up to a part's Reach, fading as its
-- leading edge crosses it; against the other sides a part is held in and fades as its leading edge nears them (over half
-- its larger half extent). A run keeps the theme's spec, its art and its colors as it began. A panel on the left of the
-- screen draws everything mirrored about the middle of its body, the art of what tiles the body kept the right way round
-- (u straight from art, never reordered).
local hatch = {}
ns.Hatch = hatch
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, hatch)

hatch.Random = math.random
hatch.BUDGET = 0.95
-- The egg is at most this share of the body each way.
hatch.HOLD = 0.7
-- Each crack stage kicks the egg this much larger and back over KICK_TIME seconds.
hatch.KICK = 0.04
hatch.KICK_TIME = 0.1
-- The egg rocks at most this many degrees either way (Check), so held to HOLD and kicked it stays inside the body.
hatch.MAX_ROCK = 10
-- The light through the cracks: GLOW of the egg across (at most the body), beating BEAT times a second between 0.85 and
-- 1 of its strength (a small light, never the whole body: no strobe), out from GLOW_OUT[1] before Burst to GLOW_OUT[2]
-- after it.
hatch.GLOW = 1.5
-- The body's art fades in as it grows out of the egg, whole by this share of Grow: faint while it is small (under the
-- flash), so it never shows as a hard-edged square (seen in the first storyboard).
hatch.EMERGE_IN = 0.7
hatch.BEAT = 3
hatch.GLOW_OUT = { 0.04, 0.16 }
-- A burning cell: charred by CHAR of its Burn, flaking from FLAKE, shrinking to 1 - SHRINK, shedding its scales between
-- SHED's shares.
hatch.CHAR = 0.3
hatch.FLAKE = 0.3
hatch.SHRINK = 0.7
hatch.SHED = { 0.4, 0.8 }
-- Against a side it may not leave by, a part fades over at least this many units as its leading edge nears it.
hatch.FADE = 12

hatch.KEYS = { Open = true, Close = true }
hatch.OPEN_KEYS = { Reveal = true, Away = true, Egg = true, Cracks = true, Shell = true, Flash = true, Emerge = true,
  Sparks = true }
hatch.EGG_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Appear = true, Rock = true,
  Burst = true }
hatch.CRACKS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Frames = true, Time = true,
  Glow = true, GlowColor = true }
hatch.SHELL_KEYS = { Across = true, Down = true, Speed = true, Spin = true, Gravity = true, Life = true, Reach = true }
hatch.FLASH_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Time = true }
hatch.EMERGE_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, Grow = true }
hatch.SPARKS_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Born = true, Life = true, Speed = true, Lift = true, Reach = true }
hatch.CLOSE_KEYS = { Hide = true, Vanish = true, Cells = true, Flame = true, Scales = true, Sparks = true }
hatch.CELLS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, Across = true,
  Down = true, In = true, Sweep = true, Stagger = true, Burn = true, Turn = true, Char = true, Embers = true,
  EmberColor = true, EmberTile = true }
hatch.FLAME_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Width = true, Tile = true,
  Scroll = true }
hatch.SCALES_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Each = true, Size = true,
  Life = true, Drift = true, Lift = true, Sway = true, Spin = true, Reach = true }

local N, SIZE, WINDOW, NAMES, RANGE = "number", "size", "window", "names", "range"
local SPARK_KINDS = { Colors = NAMES, Alpha = N, Count = N, Size = SIZE, Born = WINDOW, Life = N, Speed = RANGE,
  Lift = N, Reach = N }
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Egg = "Open.Egg", Cracks = "Open.Cracks", Shell = "Open.Shell",
    Flash = "Open.Flash", Emerge = "Open.Emerge", Sparks = "Open.Sparks" }, kinds = { Reveal = WINDOW, Away = WINDOW } },
  ["Open.Egg"] = { keys = "EGG_KEYS", kinds = { Alpha = N, Size = N, Appear = WINDOW, Rock = "sway", Burst = N } },
  ["Open.Cracks"] = { keys = "CRACKS_KEYS", kinds = { Alpha = N, Frames = N, Time = WINDOW, Glow = "texture?",
    GlowColor = "name?" } },
  ["Open.Shell"] = { keys = "SHELL_KEYS", kinds = { Across = N, Down = N, Speed = RANGE, Spin = N, Gravity = N,
    Life = N, Reach = N } },
  ["Open.Flash"] = { keys = "FLASH_KEYS", kinds = { Alpha = N, Size = N, Time = WINDOW } },
  ["Open.Emerge"] = { keys = "EMERGE_KEYS", kinds = { Alpha = N, Tile = N, Grow = WINDOW } },
  ["Open.Sparks"] = { keys = "SPARKS_KEYS", kinds = SPARK_KINDS },
  Close = { keys = "CLOSE_KEYS", parts = { Cells = "Close.Cells", Flame = "Close.Flame", Scales = "Close.Scales",
    Sparks = "Close.Sparks" }, kinds = { Hide = N, Vanish = WINDOW } },
  ["Close.Cells"] = { keys = "CELLS_KEYS", kinds = { Alpha = N, Tile = N, Across = N, Down = N, In = WINDOW,
    Sweep = WINDOW, Stagger = N, Burn = N, Turn = N, Char = "name?", Embers = "texture?", EmberColor = "name?",
    EmberTile = N } },
  ["Close.Flame"] = { keys = "FLAME_KEYS", kinds = { Colors = NAMES, Alpha = N, Width = N, Tile = N, Scroll = N } },
  ["Close.Scales"] = { keys = "SCALES_KEYS", kinds = { Colors = NAMES, Alpha = N, Each = N, Size = SIZE, Life = N,
    Drift = N, Lift = N, Sway = "sway", Spin = N, Reach = N } },
  ["Close.Sparks"] = { keys = "SPARKS_KEYS", kinds = SPARK_KINDS },
}

local function sparkNeeds(path, list)
  for _, need in ipairs({ { "Texture", "texture" }, { "Count", "whole" }, { "Size", SIZE }, { "Born", WINDOW },
    { "Life", "positive" }, { "Speed", RANGE }, { "Lift", "number?" }, { "Reach", "nonnegative?" } }) do
    table.insert(list, { path .. "." .. need[1], need[2] })
  end
  return list
end

local NEEDS = {
  { "Open.Reveal", WINDOW },
  { "Open.Egg.Texture", "texture" }, { "Open.Egg.Size", "positive" }, { "Open.Egg.Appear", WINDOW },
  { "Open.Egg.Rock", "sway?" }, { "Open.Egg.Burst", "positive" },
  { "Open.Cracks.Texture", "texture" }, { "Open.Cracks.Frames", "whole" }, { "Open.Cracks.Time", WINDOW },
  { "Open.Shell.Across", "whole" }, { "Open.Shell.Down", "whole" }, { "Open.Shell.Speed", RANGE },
  { "Open.Shell.Spin", "number?" }, { "Open.Shell.Gravity", "number?" }, { "Open.Shell.Life", "positive" },
  { "Open.Shell.Reach", "nonnegative?" },
  { "Open.Flash.Texture", "texture" }, { "Open.Flash.Size", "positive" }, { "Open.Flash.Time", WINDOW },
  { "Open.Emerge.Texture", "texture" }, { "Open.Emerge.Tile", "positive?" }, { "Open.Emerge.Grow", WINDOW },
  { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW },
  { "Close.Cells.Texture", "texture" }, { "Close.Cells.Tile", "positive?" }, { "Close.Cells.Across", "whole" },
  { "Close.Cells.Down", "whole" }, { "Close.Cells.In", WINDOW }, { "Close.Cells.Sweep", WINDOW },
  { "Close.Cells.Stagger", "nonnegative?" }, { "Close.Cells.Burn", "positive" }, { "Close.Cells.Turn", "number?" },
  { "Close.Cells.EmberTile", "positive?" },
  { "Close.Flame.Texture", "texture" }, { "Close.Flame.Width", "positive" }, { "Close.Flame.Tile", "positive?" },
  { "Close.Flame.Scroll", "number?" },
  { "Close.Scales.Texture", "texture" }, { "Close.Scales.Each", "whole" }, { "Close.Scales.Size", SIZE },
  { "Close.Scales.Life", "positive" }, { "Close.Scales.Drift", "nonnegative?" }, { "Close.Scales.Lift", "number?" },
  { "Close.Scales.Sway", "sway?" }, { "Close.Scales.Spin", "number?" }, { "Close.Scales.Reach", "nonnegative?" },
}
sparkNeeds("Open.Sparks", NEEDS)
sparkNeeds("Close.Sparks", NEEDS)

local MESSAGES = {
  [N] = "a number",
  [SIZE] = "two numbers more than nothing, the first no larger",
  [WINDOW] = "two numbers from 0, the first earlier",
  [NAMES] = "palette names",
  [RANGE] = "two numbers no less than nothing, the first no larger",
  sway = "how far and how many a second, neither below 0",
  ["sway?"] = "how far and how many a second, neither below 0",
  whole = "a whole number more than nothing",
  positive = "more than nothing",
  ["positive?"] = "more than nothing",
  ["nonnegative?"] = "no less than nothing",
  ["number?"] = "a number",
  ["name?"] = "a palette name",
  texture = "a texture",
  ["texture?"] = "a texture",
}

local EPS = 1e-6

local function fits(kind, v)
  local two = type(v) == "table" and type(v[1]) == "number" and type(v[2]) == "number"
  if kind == N then
    return type(v) == "number"
  elseif kind == SIZE then
    return two and v[1] > 0 and v[1] <= v[2]
  elseif kind == RANGE then
    return two and v[1] >= 0 and v[1] <= v[2]
  elseif kind == WINDOW then
    -- From 0 (found by the bug review: an Appear from -0.1 drew the egg at half strength on the first frame).
    return two and v[1] >= 0 and v[1] < v[2]
  elseif kind == "sway" or kind == "sway?" then
    if v == nil then
      return kind == "sway?"
    end
    return two and v[1] >= 0 and v[2] >= 0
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

-- Check returns what a Panel.Hatch gets wrong, each as "Panel.Hatch.<path>: problem" (unknown keys, non-tables, kinds,
-- what a run needs, parts without what they belong to, the open's Reveal by BUDGET, the egg grown before it bursts and
-- cracked by then, the body grown from the burst before the panel shows, the cells over the panel before it fades and the
-- flame after it, sparks born where the flame is); empty for one with nothing wrong. Bad data is refused here rather
-- than drawn some way: the hooks turn themselves off for the session on any failure in a run. BetterBags' own Check
-- walks Texture and Color names, not the Colors lists or the other color names: tools/spec/hatch_spec.lua resolves every
-- shipped theme's.
---@param spec table
---@return string[]
function hatch:Check(spec)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Hatch." .. path .. ": " .. text)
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
    return { "Panel.Hatch: a table" }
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
  local O = part(spec, "Open")
  if O and fits(WINDOW, O.Reveal) and O.Reveal[2] > self.BUDGET then
    problem("Open.Reveal", "ends by " .. self.BUDGET .. ", the second a bank waits for its panel")
  end
  for _, name in ipairs({ "Cracks", "Shell", "Flash", "Emerge", "Sparks" }) do
    needs(O, name, "Egg", "Open." .. name, "it comes out of the egg")
  end
  needs(O, "Egg", "Shell", "Open.Egg", "the egg is drawn as the pieces it breaks into")
  local Eg, Cr, Em, Sp = part(O, "Egg"), part(O, "Cracks"), part(O, "Emerge"), part(O, "Sparks")
  local lasts = Eg or Em or part(O, "Flash") or Sp
  if lasts and not named["Open.Away"] and not fits(WINDOW, O.Away) then
    problem("Open.Away", MESSAGES[WINDOW])
  end
  local revealed = O and fits(WINDOW, O.Reveal)
  local burst = ok(Eg, "Burst", "positive") and Eg.Burst or nil
  if burst and ok(Eg, "Appear", WINDOW) and Eg.Appear[2] > burst + EPS then
    problem("Open.Egg.Appear", "ends by Burst")
  end
  -- Found by the bug review: rocked 60 degrees the egg was pressed against the body's sides, drawn with holes.
  if ok(Eg, "Rock", "sway") and Eg.Rock[1] > self.MAX_ROCK then
    problem("Open.Egg.Rock", "at most " .. self.MAX_ROCK .. " degrees")
  end
  local Fl = part(O, "Flash")
  if ok(Eg, "Appear", WINDOW) and ok(Fl, "Time", WINDOW) and Fl.Time[1] < Eg.Appear[2] - EPS then
    problem("Open.Flash.Time", "from no earlier than the egg's Appear end")
  end
  if burst and revealed and burst > O.Reveal[1] + EPS then
    problem("Open.Egg.Burst", "by Reveal's start: the egg gone before the panel shows")
  end
  if burst and ok(Cr, "Time", WINDOW) and Cr.Time[2] > burst + EPS then
    problem("Open.Cracks.Time", "ends by the egg's Burst")
  end
  if burst and ok(Em, "Grow", WINDOW) and Em.Grow[1] < burst - EPS then
    problem("Open.Emerge.Grow", "from no earlier than the egg's Burst")
  end
  if revealed and ok(Em, "Grow", WINDOW) and Em.Grow[2] > O.Reveal[1] + EPS then
    problem("Open.Emerge.Grow", "ends by Reveal's start: the panel is handed the body's art whole")
  end
  if burst and ok(Sp, "Born", WINDOW) and Sp.Born[1] < burst - EPS then
    problem("Open.Sparks.Born", "from no earlier than the egg's Burst")
  end
  if lasts and revealed and fits(WINDOW, O.Away) and O.Away[1] < O.Reveal[2] - EPS then
    problem("Open.Away", "from no earlier than Reveal's end")
  end
  local C = part(spec, "Close")
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide + EPS then
    problem("Close.Vanish", "ends by Hide")
  end
  for _, name in ipairs({ "Flame", "Scales", "Sparks" }) do
    needs(C, name, "Cells", "Close." .. name, "it follows the flame front over the cells")
  end
  local Ce, CS = part(C, "Cells"), part(C, "Sparks")
  if ok(Ce, "In", WINDOW) and fits(WINDOW, C.Vanish) and Ce.In[2] > C.Vanish[1] + EPS then
    problem("Close.Cells.In", "up by Vanish's start")
  end
  if ok(Ce, "In", WINDOW) and ok(Ce, "Sweep", WINDOW) and Ce.Sweep[1] < Ce.In[2] - EPS then
    problem("Close.Cells.Sweep", "from no earlier than In's end")
  end
  if ok(Ce, "Sweep", WINDOW) and fits(WINDOW, C.Vanish) and Ce.Sweep[1] < C.Vanish[2] - EPS then
    problem("Close.Cells.Sweep", "from no earlier than Vanish's end: the panel gone from under the cells")
  end
  if ok(Ce, "Sweep", WINDOW) and ok(CS, "Born", WINDOW)
    and (CS.Born[1] < Ce.Sweep[1] - EPS or CS.Born[2] > Ce.Sweep[2] + EPS) then
    problem("Close.Sparks.Born", "inside the cells' Sweep: they rise from the flame front")
  end
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4

---@class NextHatchRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesHatchRun')
end

function hatch:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function hatch:Spec()
  return style.Theme.Panel.Hatch or nil
end

function hatch:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function hatch:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

function hatch:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function hatch:OpenTime()
  return self:OpenLock()
end

function hatch:CloseTime()
  return self:Spec().Close.Hide
end

local function span(w)
  return w[2] - w[1]
end

local function clearOf(S, phase)
  local O = S[phase]
  local clear = 0
  local function last(at)
    clear = math.max(clear, at)
  end
  if phase == "Open" then
    last(O.Reveal[2])
    if O.Egg or O.Emerge or O.Flash or O.Sparks then last(O.Away[2]) end
    if O.Egg ~= nil then
      last(O.Egg.Burst + O.Shell.Life)
      if O.Cracks and O.Cracks.Glow then last(O.Egg.Burst + hatch.GLOW_OUT[2]) end
    end
    if O.Flash ~= nil then last(O.Flash.Time[2]) end
    if O.Sparks ~= nil then last(O.Sparks.Born[2] + O.Sparks.Life) end
    return clear
  end
  last(O.Hide)
  local Ce = O.Cells
  if Ce ~= nil then
    local lastStart = Ce.Sweep[2] + (Ce.Stagger or 0)
    last(lastStart + Ce.Burn)
    if O.Scales ~= nil then last(lastStart + hatch.SHED[2] * Ce.Burn + O.Scales.Life) end
    if O.Flame ~= nil then last(Ce.Sweep[2]) end
  end
  if O.Sparks ~= nil then last(O.Sparks.Born[2] + O.Sparks.Life) end
  return clear
end

function hatch:ClearTime(phase)
  return clearOf(self:Spec(), phase)
end

function hatch:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(35)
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
  return range[1] + (range[2] - range[1]) * hatch.Random()
end

local function smoothstep(e0, e1, x)
  local t = clamp((x - e0) / (e1 - e0), 0, 1)
  return t * t * (3 - 2 * t)
end

local function lerp(a, b, f)
  return a + (b - a) * f
end

local function take(drawLayer, sublevel)
  local t = table.remove(hatch.pool)
  if t == nil then
    local layer = hatch:Layer()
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

function runProto:take(drawLayer, sublevel)
  local t = take(drawLayer, sublevel)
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
-- The light through the cracks is a halo behind the egg (over it, it tinted the whole shell copper).
local LAYERS = { emerge = 0, glow = 1, piece = 2, crack = 3, spark = 4, flash = 5, cell = 0, ember = 1, flame = 2,
  scale = 3 }

function hatch:Begin(panel, phase)
  local S = self:Spec()
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    bottom = top - height, right = left + width,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, clear = clearOf(S, phase), elapsed = 0,
    pieces = {}, sparks = {}, cells = {}, scales = {}, taken = {},
    -- The panel's strength as it begins: a panel closed part shown is charred at that strength.
    strength = phase == "Close" and panel.frame and panel.frame:GetAlpha() or 1,
  }, { __index = runProto })
  -- Where the panel's own fill starts, the origin of its art's tiling (BetterBags next/panel.lua FillRect), before the
  -- pieces' art is worked out.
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

-- art returns a point's place on art tiling the body: tile units to a repeat from where the panel's own fill starts on
-- the screen, its top left (BetterBags next/panel.lua panelProto:FillRect: it reaches past a docked body's screen-edge
-- side, past the theme's fill inset, and the client tiles the fill's art from its own corner), else from the body's, so
-- what carries the body's art hands over to the fill without a jump on the bank; with no tile, the body's share from
-- its corner. x is measured on the screen, so a mirrored panel's art is the right way round (the fill's never mirrors).
function runProto:art(x, y, tile)
  local sx = self.mirrored and 2 * self.axis - x or x
  if tile then
    return (sx - (self.fillLeft or self.bodyLeft)) / tile, ((self.fillTop or self.bodyTop) - y) / tile
  end
  return (sx - self.bodyLeft) / self.w, (self.bodyTop - y) / self.h
end

function runProto:beginSparks(Sp, origin)
  local names = Sp.Colors or { "White" }
  for i = 1, Sp.Count do
    local t = self:take("ARTWORK", LAYERS.spark)
    local sp = { texture = t, color = paint(t, Sp, "ADD", names[(i - 1) % #names + 1]), born = between(Sp.Born),
      size = between(Sp.Size) * self.s }
    local speed = between(Sp.Speed) * self.s
    local angle
    sp.x, sp.y, angle = origin(sp)
    sp.vx, sp.vy = speed * math.cos(angle), speed * math.sin(angle)
    table.insert(self.sparks, sp)
  end
end

function runProto:beginOpen()
  local O = self.timing
  local Eg, Cr, Sh, Fl, Em, Sp = O.Egg, O.Cracks, O.Shell, O.Flash, O.Emerge, O.Sparks
  if Em ~= nil then
    self.emerge = self:take("ARTWORK", LAYERS.emerge)
    self.emergeColor = paint(self.emerge, Em, "BLEND", nil, true)
  end
  if Eg == nil then
    return
  end
  local E = math.min(Eg.Size * self.s, hatch.HOLD * self.w, hatch.HOLD * self.h)
  self.egg = E
  self.pivotY = self.cy - E / 2
  local A, D = Sh.Across, Sh.Down
  local F = Cr and Cr.Frames or 0
  local cracks = Cr and { style:RGBA(Cr.Color or "White", Cr.Alpha) }
  for j = 1, D do
    for i = 1, A do
      local x0, y1 = self.cx - E / 2 + (i - 1) * E / A, self.cy + E / 2 - (j - 1) * E / D
      local p = { i = i, j = j, x0 = x0, x1 = x0 + E / A, y0 = y1 - E / D, y1 = y1, cracks = {},
        texture = self:take("ARTWORK", LAYERS.piece) }
      self.eggColor = paint(p.texture, Eg, "BLEND")
      for _ = 1, F do
        local c = self:take("ARTWORK", LAYERS.crack)
        paint(c, Cr, "ADD")
        table.insert(p.cracks, c)
      end
      -- Out from the egg's middle through its own, at its own speed (any way at all from the very middle).
      local dx, dy = (p.x0 + p.x1) / 2 - self.cx, (p.y0 + p.y1) / 2 - self.cy
      local len = math.sqrt(dx * dx + dy * dy)
      local angle = 2 * math.pi * hatch.Random()
      if len > EPS then
        dx, dy = dx / len, dy / len
      else
        dx, dy = math.cos(angle), math.sin(angle)
      end
      local speed = between(Sh.Speed) * self.s
      p.vx, p.vy = dx * speed, dy * speed
      p.turn = ((i + j) % 2 == 0 and 1 or -1) * (0.6 + 0.4 * hatch.Random())
      table.insert(self.pieces, p)
    end
  end
  self.crackColor = cracks
  if Cr and Cr.Glow ~= nil then
    self.glow = self:take("ARTWORK", LAYERS.glow)
    self.glowColor = paint(self.glow, Cr, "ADD", Cr.GlowColor or Cr.Color, false, Cr.Glow, "ADD")
  end
  if Fl ~= nil then
    self.flash = self:take("ARTWORK", LAYERS.flash)
    self.flashColor = paint(self.flash, Fl, "ADD")
  end
  if Sp ~= nil then
    self:beginSparks(Sp, function()
      return self.cx + (hatch.Random() - 0.5) * E / 4, self.cy + (hatch.Random() - 0.5) * E / 4,
        2 * math.pi * hatch.Random()
    end)
  end
end

-- front returns where the flame front is (unmirrored: from the body's right, its outer side, to its left) at time t.
function runProto:front(t)
  local Sw = self.timing.Cells.Sweep
  return self.right - self.w * (t - Sw[1]) / span(Sw)
end

function runProto:beginClose()
  local C = self.timing
  local Ce, Fl, Sc, Sp = C.Cells, C.Flame, C.Scales, C.Sparks
  if Ce == nil then
    return
  end
  local A, D = Ce.Across, Ce.Down
  local cw, ch = self.w / A, self.h / D
  local tile = Ce.Tile and Ce.Tile * self.s
  local etile = (Ce.EmberTile or Ce.Tile) and (Ce.EmberTile or Ce.Tile) * self.s
  self.charColor = Ce.Char and { style:RGBA(Ce.Char) }
  for j = 1, D do
    for i = 1, A do
      local x0, y1 = self.bodyLeft + (i - 1) * cw, self.bodyTop - (j - 1) * ch
      local c = { x0 = x0, x1 = x0 + cw, y0 = y1 - ch, y1 = y1, cx = x0 + cw / 2, cy = y1 - ch / 2,
        sign = ((j - 1) * A + i) % 2 == 0 and 1 or -1, texture = self:take("ARTWORK", LAYERS.cell), uv = {}, euv = {} }
      -- The flame from the outer side: a cell's start by how far in from the outer side its middle is.
      c.start = Ce.Sweep[1] + span(Ce.Sweep) * (1 - (c.cx - self.bodyLeft) / self.w) + (Ce.Stagger or 0) * hatch.Random()
      for k, pt in ipairs({ { x0, y1 }, { x0, y1 - ch }, { x0 + cw, y1 }, { x0 + cw, y1 - ch } }) do
        local u, v = self:art(pt[1], pt[2], tile)
        c.uv[k] = { u = u, v = v }
        u, v = self:art(pt[1], pt[2], etile)
        c.euv[k] = { u = u, v = v }
      end
      self.cellColor = paint(c.texture, Ce, "BLEND", nil, true)
      if Ce.Embers ~= nil then
        c.embers = self:take("ARTWORK", LAYERS.ember)
        self.emberColor = paint(c.embers, Ce, "ADD", Ce.EmberColor or Ce.Color, true, Ce.Embers, "ADD")
      end
      table.insert(self.cells, c)
    end
  end
  if Fl ~= nil then
    self.flame = self:take("ARTWORK", LAYERS.flame)
    paint(self.flame, Fl, "ADD", (Fl.Colors or { "White" })[1], true)
    self.flameColors = {}
    for _, name in ipairs(Fl.Colors or { "White" }) do
      table.insert(self.flameColors, { style:RGBA(name, Fl.Alpha) })
    end
  end
  if Sc ~= nil then
    local names = Sc.Colors or { "White" }
    local n = 0
    for _, c in ipairs(self.cells) do
      for _ = 1, Sc.Each do
        n = n + 1
        local t = self:take("ARTWORK", LAYERS.scale)
        table.insert(self.scales, {
          cell = c, texture = t, color = paint(t, Sc, "ADD", names[(n - 1) % #names + 1]),
          x = c.x0 + (c.x1 - c.x0) * hatch.Random(), y = c.y0 + (c.y1 - c.y0) * hatch.Random(),
          born = c.start + Ce.Burn * lerp(hatch.SHED[1], hatch.SHED[2], hatch.Random()),
          size = between(Sc.Size) * self.s, phase = 2 * math.pi * hatch.Random(),
          turn = hatch.Random() < 0.5 and -1 or 1,
        })
      end
    end
  end
  if Sp ~= nil then
    -- Rising from the front where it is as each is born, up and toward the inner side.
    self:beginSparks(Sp, function(sp)
      return self:front(sp.born), self.bottom + self.h * hatch.Random(), math.rad(100 + 50 * hatch.Random())
    end)
  end
end

-- quad draws a texture with its corners UL a, LL b, UR c, LR d (mirrored), turned over when both triangles the client
-- draws (UL LL UR, LR UR LL) together come out the wrong way round (one alone has no area when two corners meet).
function runProto:quad(t, a, b, c, d)
  if self.mirrored then
    local m = 2 * self.axis
    a = { x = m - a.x, y = a.y, u = a.u, v = a.v }
    b = { x = m - b.x, y = b.y, u = b.u, v = b.v }
    c = { x = m - c.x, y = c.y, u = c.u, v = c.v }
    d = { x = m - d.x, y = d.y, u = d.u, v = d.v }
  end
  local first = (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x)
  local second = (c.x - d.x) * (b.y - d.y) - (c.y - d.y) * (b.x - d.x)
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

-- tiledBox draws a texture over a rectangle of the body, its art tiling the body from the panel's fill's corner (u and
-- v straight from art, never reordered: a mirrored panel's art then reads the right way round).
function runProto:tiledBox(t, x0, x1, y0, y1, tile)
  local u0, v0 = self:art(x0, y1, tile)
  local u1, v1 = self:art(x1, y0, tile)
  self:box(t, x0, x1, y0, y1, u0, u1, v0, v1)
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

-- held keeps something at x, y, ex and ey its half extents, inside the body but by its inner side: against the outer
-- side, the top and the bottom it is held in, fading as its leading edge nears them (over half its larger half extent,
-- at least FADE units: a small spark fading over a unit or two blinked out); past the inner side it fades over reach
-- (reachOf). Returns its place and how strongly it shows.
function runProto:held(x, y, ex, ey, reach)
  local band = math.max(math.max(ex, ey) * 0.5, hatch.FADE * self.s)
  local shows = clamp((self.right - (x + ex)) / band, 0, 1) * clamp((self.bodyTop - (y + ey)) / band, 0, 1)
    * clamp(((y - ey) - self.bottom) / band, 0, 1) * self:reachOf(reach or 0, x, ex)
  x = math.min(x, self.right - ex)
  y = clamp(y, self.bottom + ey, math.max(self.bottom + ey, self.bodyTop - ey))
  return x, y, shows
end

-- place draws a texture over four points (UL, LL, UR, LR: x, y each) about their middle moved to x, y, its art from u0
-- to u1 across and v0 to v1 down.
function runProto:place(t, pts, x, y, u0, u1, v0, v1)
  local function at(k, u, v)
    return { x = x + pts[k][1], y = y + pts[k][2], u = u, v = v }
  end
  self:quad(t, at(1, u0, v0), at(2, u0, v1), at(3, u1, v0), at(4, u1, v1))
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

-- kick returns how much larger the crack stages have kicked the egg at time t: the largest kick under way, never their
-- sum (found by the bug review: forty stages over 0.1 s summed to an egg wider than the body).
function runProto:kick(t)
  local Cr = self.timing.Cracks
  if Cr == nil then
    return 0
  end
  local slot = span(Cr.Time) / Cr.Frames
  local k = 0
  for n = 1, Cr.Frames do
    local d = (t - (Cr.Time[1] + slot * (n - 1))) / hatch.KICK_TIME
    if d > 0 then
      k = math.max(k, hatch.KICK * math.sin(math.pi * math.min(d, 1)))
    end
  end
  return k
end

-- stage returns how far crack stage n has come in at time t.
local function stage(Cr, n, t)
  local slot = span(Cr.Time) / Cr.Frames
  return smoothstep(Cr.Time[1] + slot * (n - 1), Cr.Time[1] + slot * n, t)
end

-- pose returns how the egg is grown (and kicked) about its middle and turned about its bottom middle at time t (never
-- past its Burst: the pieces fly from where it was then).
function runProto:pose(t)
  local Eg = self.timing.Egg
  t = math.min(t, Eg.Burst)
  local g = (0.6 + 0.4 * smoothstep(Eg.Appear[1], Eg.Appear[2], t)) * (1 + self:kick(t))
  local angle = 0
  local R = Eg.Rock
  local still = Eg.Burst - Eg.Appear[2]
  if R ~= nil and still > EPS then
    local u = clamp((t - Eg.Appear[2]) / still, 0, 1)
    angle = math.rad(R[1]) * math.sin(math.pi * u) * math.sin(2 * math.pi * R[2] * (t - Eg.Appear[2]))
  end
  return g, angle
end

function runProto:drawSparks(Sp, t, strength)
  for _, sp in ipairs(self.sparks) do
    local age = t - sp.born
    if age < 0 or age >= Sp.Life - EPS then
      sp.texture:Hide()
    else
      local x = sp.x + sp.vx * age
      local y = sp.y + sp.vy * age + 0.5 * (Sp.Lift or 0) * self.s * age * age
      local half = sp.size / 2
      local shows
      x, y, shows = self:held(x, y, half, half, (Sp.Reach or 0) * self.s)
      local a = math.sin(math.pi * age / Sp.Life) * shows * strength
      if a <= 0 then
        sp.texture:Hide()
      else
        self:box(sp.texture, x - half, x + half, y - half, y + half)
        tint(sp.texture, sp.color, a)
      end
    end
  end
end

function runProto:drawOpen(t)
  local O, s = self.timing, self.s
  local away = O.Away and 1 - smoothstep(O.Away[1], O.Away[2], t) or 1
  local Eg, Cr, Sh, Fl, Em, Sp = O.Egg, O.Cracks, O.Shell, O.Flash, O.Emerge, O.Sparks
  local E = self.egg
  if Em ~= nil then
    local G = Em.Grow
    local shown = smoothstep(G[1], G[1] + hatch.EMERGE_IN * span(G), t) * away
    if t <= G[1] or shown <= 0 then
      self.emerge:Hide()
    else
      -- From the egg's square to the whole body; its art where it lies on the body.
      local p = smoothstep(G[1], G[2], t)
      local e = E or 0
      self:tiledBox(self.emerge, lerp(self.cx - e / 2, self.bodyLeft, p), lerp(self.cx + e / 2, self.right, p),
        lerp(self.cy - e / 2, self.bottom, p), lerp(self.cy + e / 2, self.bodyTop, p), Em.Tile and Em.Tile * s)
      tint(self.emerge, self.emergeColor, shown)
    end
  end
  if Eg ~= nil then
    local g, angle = self:pose(t)
    local appear = smoothstep(Eg.Appear[1], Eg.Appear[2], t)
    local cs, sn = math.cos(angle), math.sin(angle)
    local function posed(x, y)
      x, y = self.cx + (x - self.cx) * g, self.cy + (y - self.cy) * g
      local dx, dy = x - self.cx, y - self.pivotY
      return self.cx + dx * cs - dy * sn, self.pivotY + dx * sn + dy * cs
    end
    local flown = t - Eg.Burst
    local reach = (Sh.Reach or 0) * s
    local fade = flown > 0 and 1 - smoothstep(0, 0.5 * Sh.Life, flown) or 1
    for _, p in ipairs(self.pieces) do
      local live = appear * (1 - smoothstep(0.4 * Sh.Life, Sh.Life, flown))
      if live <= 0 or flown >= Sh.Life - EPS then
        p.texture:Hide()
        for _, c in ipairs(p.cracks) do c:Hide() end
      else
        -- Its corners about its middle as the egg holds it (at most at its Burst), then flown and turned.
        local pts, mx, my = {}, 0, 0
        for k, pt in ipairs({ { p.x0, p.y1 }, { p.x0, p.y0 }, { p.x1, p.y1 }, { p.x1, p.y0 } }) do
          local x, y = posed(pt[1], pt[2])
          pts[k] = { x, y }
          mx, my = mx + x / 4, my + y / 4
        end
        local a = 0
        if flown > 0 then
          a = p.turn * math.rad(Sh.Spin or 0) * flown
          mx = mx + p.vx * flown
          my = my + p.vy * flown - 0.5 * (Sh.Gravity or 0) * s * flown * flown
        end
        local c2, s2 = math.cos(a), math.sin(a)
        local ex, ey = 0, 0
        -- Its corners relative to its middle as posed, then turned.
        local ox, oy = 0, 0
        for k = 1, 4 do
          ox, oy = ox + pts[k][1] / 4, oy + pts[k][2] / 4
        end
        for k = 1, 4 do
          local dx, dy = pts[k][1] - ox, pts[k][2] - oy
          pts[k] = { dx * c2 - dy * s2, dx * s2 + dy * c2 }
          ex, ey = math.max(ex, math.abs(pts[k][1])), math.max(ey, math.abs(pts[k][2]))
        end
        local shows
        mx, my, shows = self:held(mx, my, ex, ey, reach)
        local strength = live * shows
        if strength <= 0 then
          p.texture:Hide()
          for _, c in ipairs(p.cracks) do c:Hide() end
        else
          local A, D = Sh.Across, Sh.Down
          self:place(p.texture, pts, mx, my, (p.i - 1) / A, p.i / A, (p.j - 1) / D, p.j / D)
          tint(p.texture, self.eggColor, strength)
          local F = #p.cracks
          for n, c in ipairs(p.cracks) do
            local on = stage(Cr, n, t) * strength * fade
            if on <= 0 then
              c:Hide()
            else
              self:place(c, pts, mx, my, ((n - 1) + (p.i - 1) / A) / F, ((n - 1) + p.i / A) / F, (p.j - 1) / D,
                p.j / D)
              tint(c, self.crackColor, on)
            end
          end
        end
      end
    end
    if self.glow ~= nil then
      local lit = 0
      for n = 1, Cr.Frames do
        lit = lit + stage(Cr, n, t) / Cr.Frames
      end
      local beat = 0.85 + 0.15 * math.sin(2 * math.pi * hatch.BEAT * (t - Cr.Time[1]))
      local out = 1 - smoothstep(Eg.Burst - hatch.GLOW_OUT[1], Eg.Burst + hatch.GLOW_OUT[2], t)
      local a = lit * beat * out * appear
      if a <= 0 then
        self.glow:Hide()
      else
        local size = math.min(hatch.GLOW * E * g, self.w, self.h)
        self:box(self.glow, self.cx - size / 2, self.cx + size / 2, self.cy - size / 2, self.cy + size / 2)
        tint(self.glow, self.glowColor, a)
      end
    end
  end
  if Fl ~= nil then
    local u = (t - Fl.Time[1]) / span(Fl.Time)
    if u <= 0 or u >= 1 then
      self.flash:Hide()
    else
      local size = math.min(E * lerp(1, Fl.Size, smoothstep(0, 1, u)), self.w, self.h)
      self:box(self.flash, self.cx - size / 2, self.cx + size / 2, self.cy - size / 2, self.cy + size / 2)
      tint(self.flash, self.flashColor, math.sin(math.pi * u))
    end
  end
  if Sp ~= nil then
    self:drawSparks(Sp, t, 1)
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

function runProto:drawClose(t)
  local C, s = self.timing, self.s
  local strength = self.strength
  local Ce, Fl, Sc, Sp = C.Cells, C.Flame, C.Scales, C.Sparks
  if Ce == nil then
    return
  end
  local come = smoothstep(Ce.In[1], Ce.In[2], t)
  for _, c in ipairs(self.cells) do
    if come <= 0 or t >= c.start + Ce.Burn - EPS then
      c.texture:Hide()
      if c.embers then c.embers:Hide() end
    else
      local f = clamp((t - c.start) / Ce.Burn, 0, 1)
      local g = clamp((f - hatch.FLAKE) / (1 - hatch.FLAKE), 0, 1)
      local k = 1 - hatch.SHRINK * g
      local angle = c.sign * math.rad(Ce.Turn or 0) * g
      local hw, hh = (c.x1 - c.x0) * k / 2, (c.y1 - c.y0) * k / 2
      local cs, sn = math.cos(angle), math.sin(angle)
      -- Kept in by its turned extent, and no larger, turned, than the body; at rest it already fits.
      local ex, ey = hw * math.abs(cs) + hh * math.abs(sn), hw * math.abs(sn) + hh * math.abs(cs)
      local fit = math.min(1, (self.w / 2) / ex, (self.h / 2) / ey)
      hw, hh, ex, ey = hw * fit, hh * fit, ex * fit, ey * fit
      local x = clamp(c.cx, self.bodyLeft + ex, math.max(self.bodyLeft + ex, self.right - ex))
      local y = clamp(c.cy, self.bottom + ey, math.max(self.bottom + ey, self.bodyTop - ey))
      local function at(dx, dy, uv)
        return { x = x + dx * cs - dy * sn, y = y + dx * sn + dy * cs, u = uv.u, v = uv.v }
      end
      self:quad(c.texture, at(-hw, hh, c.uv[1]), at(-hw, -hh, c.uv[2]), at(hw, hh, c.uv[3]), at(hw, -hh, c.uv[4]))
      local col = self.cellColor
      local charred = self.charColor and smoothstep(0, hatch.CHAR, f) or 0
      local ch = self.charColor or col
      c.texture:SetVertexColor(lerp(col[1], ch[1], charred), lerp(col[2], ch[2], charred),
        lerp(col[3], ch[3], charred), col[4] * come * (1 - g) ^ 3 * strength)
      if c.embers then
        -- Fading with their cell, (1 - g)^2, never brighter than a cell nearly gone (the bug review's side note).
        local glow = smoothstep(0.05, 0.3, f) * (1 - smoothstep(0.45, 0.9, f)) * come * (1 - g) ^ 2 * strength
        if glow <= 0 then
          c.embers:Hide()
        else
          self:quad(c.embers, at(-hw, hh, c.euv[1]), at(-hw, -hh, c.euv[2]), at(hw, hh, c.euv[3]),
            at(hw, -hh, c.euv[4]))
          tint(c.embers, self.emberColor, glow)
        end
      end
    end
  end
  if Fl ~= nil then
    local p = (t - Ce.Sweep[1]) / span(Ce.Sweep)
    local W = Fl.Width * s
    local fx = self:front(t)
    local x0, x1 = math.max(self.bodyLeft, fx - W / 2), math.min(self.right, fx + W / 2)
    local on = smoothstep(0, 0.1, p) * (1 - smoothstep(0.9, 1, p)) * strength
    if p <= 0 or p >= 1 or x1 - x0 < 0.5 or on <= 0 then
      self.flame:Hide()
    else
      -- Its art cut where the body cuts it, flowing up Scroll of a tile a second.
      local tile = (Fl.Tile or self.h / s) * s
      local v0 = (Fl.Scroll or 0) * t
      self:box(self.flame, x0, x1, self.bottom, self.bodyTop, (x0 - (fx - W / 2)) / W, (x1 - (fx - W / 2)) / W, v0,
        v0 + self.h / tile)
      tint(self.flame, ramp(self.flameColors, p), on)
    end
  end
  if Sc ~= nil then
    local reach = (Sc.Reach or 0) * s
    local sway = Sc.Sway or { 0, 0 }
    for _, sc in ipairs(self.scales) do
      local age = t - sc.born
      local half = sc.size * math.sqrt(2) / 2
      if age < 0 or age >= Sc.Life - EPS then
        sc.texture:Hide()
      else
        local x = sc.x - (Sc.Drift or 0) * s * age + sway[1] * s * math.sin(2 * math.pi * sway[2] * age + sc.phase)
        local y = sc.y + (Sc.Lift or 0) * s * age
        local shows
        x, y, shows = self:held(x, y, half, half, reach)
        local life = age / Sc.Life
        local a = smoothstep(0, 0.1, life) * (1 - smoothstep(0.5, 1, life)) * shows * strength
        if a <= 0 then
          sc.texture:Hide()
        else
          -- Fluttering: turning at Spin, its width the cosine of a slower turn (never under a third).
          local flip = 0.35 + 0.65 * math.abs(math.cos(math.pi * 1.1 * age + sc.phase))
          local turn = sc.turn * math.rad(Sc.Spin or 0) * age + sc.phase
          local c2, s2 = math.cos(turn), math.sin(turn)
          local w, h = sc.size * flip / 2, sc.size / 2
          local function at(dx, dy, u, v)
            return { x = x + dx * c2 - dy * s2, y = y + dx * s2 + dy * c2, u = u, v = v }
          end
          self:quad(sc.texture, at(-w, h, 0, 0), at(-w, -h, 0, 1), at(w, h, 1, 0), at(w, -h, 1, 1))
          tint(sc.texture, sc.color, a)
        end
      end
    end
  end
  if Sp ~= nil then
    self:drawSparks(Sp, t, strength)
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
  hatch.living[self] = true
  local driver = hatch:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      hatch:Step(elapsed)
    end)
  end
end

function hatch:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

hatch.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = hatch.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function hatch:Step(elapsed)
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
  hatch.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(hatch.pool, t)
  end
  self.emerge, self.glow, self.flash, self.flame = nil, nil, nil, nil
  self.pieces, self.sparks, self.cells, self.scales, self.taken = {}, {}, {}, {}, {}
end

hatch:Init()
