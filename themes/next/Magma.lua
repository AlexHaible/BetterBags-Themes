local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no magma then, and HeraldHooks, finding no engine, leaves every panel
-- alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Magma opens a Next panel cooling out of flowing lava into cracked obsidian and closes it melting back down into
-- magma that drips and pools away (Panel.Magma; the Races - Dark Iron Dwarf theme; asked: "maybe open is the window
-- cooling from flowing lava into cracked obsidian, and close is it melting back down into magma that drips and pools
-- away? be super creative here. go nuts."). The sibling of Herald.lua, Forge.lua, Bloom.lua, Gizmo.lua, Prism.lua,
-- Howl.lua, Rift.lua and Beacon.lua: the same contract, driven by HeraldHooks, the same means (pooled 1 x 1 quads on
-- its own layer over every panel, their corners moved with SetVertexOffset).
--
-- Opening (Unfold): lava (Lava) pours down over the body from its top over Pour, a bright lip (Lip) at its front, its
-- art flowing down at Flow. The body is Across x Down cells (Crust); each cools over Each from its own time in Cool,
-- the cells at the body's edges first (Spread of it at random): its lava runs through the Ramp's colours and stops
-- flowing, a crust of obsidian forms over it and its cracks (Cracks) glow on, dying to nothing over Embers once it has
-- cooled. Steam (Steam) rises and sparks (Sparks) spit. The panel shows under the obsidian over its Reveal, and the
-- lava, crust and cracks fade over Away.
--
-- Closing (Raise): the body turns to Count columns of its own art (Columns) over In as the panel fades (Vanish) and hides
-- (Hide), heat (Heat) rising in them from the body's bottom (in the columns, so it never glows over the world once they
-- have melted down: its art by height in the body, strongest at its bottom). Then, alone on the driver: from Melt the body melts
-- down, each boundary between columns from its own time spread over Stagger (Sag of it by how far from the middle, the
-- middle first, the rest smoothed noise, so neighbours stay close), slumping into the pool, so its top sags in one soft line,
-- its art squashed into what is left and turning to Glow, a molten rim (Rim) glowing along it; drops (Drips) fall from
-- the melting top,
-- stretching; a pool (Pool) rises at the body's bottom over Fill, then drains to its middle, cooling to Cold, over
-- Drain; smoke (Smoke) and embers (Embers) rise.
--
-- A run keeps the theme's spec, its art and its colors as it began. A panel on the left of the screen draws everything
-- mirrored about the middle of its body, the art of what tiles the body kept the right way round. Nothing is drawn past
-- the body: no lava over the world, no pool below the bag.
local magma = {}
ns.Magma = magma
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, magma)

magma.Random = math.random
magma.BUDGET = 0.95

magma.KEYS = { Open = true, Close = true }
magma.OPEN_KEYS = { Reveal = true, Away = true, Lava = true, Lip = true, Crust = true, Cracks = true, Steam = true,
  Sparks = true }
magma.LAVA_KEYS = { Texture = true, Alpha = true, BlendMode = true, Tile = true, Flow = true, Pour = true, Ramp = true }
magma.LIP_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Height = true }
magma.CRUST_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, Across = true,
  Down = true, Cool = true, Each = true, Spread = true }
magma.CRACKS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, Embers = true }
magma.MOTES_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Born = true, Life = true, Rise = true, Growth = true }
magma.CLOSE_KEYS = { Hide = true, Vanish = true, Heat = true, Columns = true, Rim = true, Drips = true, Pool = true,
  Smoke = true, Embers = true }
magma.HEAT_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Light = true }
magma.COLUMNS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Tile = true,
  In = true, Melt = true, Stagger = true, Sag = true, Glow = true }
magma.RIM_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Height = true }
magma.DRIPS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Born = true, Life = true, Fall = true, Stretch = true }
magma.POOL_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Height = true, Fill = true,
  Drain = true, Cold = true }

local N, SIZE, WINDOW, NAMES, ENVELOPE = "number", "size", "window", "names", "envelope"
local MOTES = { keys = "MOTES_KEYS", kinds = { Colors = NAMES, Alpha = N, Count = N, Size = SIZE, Born = WINDOW,
  Life = N, Rise = N, Growth = N } }
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Lava = "Open.Lava", Lip = "Open.Lip", Crust = "Open.Crust",
    Cracks = "Open.Cracks", Steam = "Open.Steam", Sparks = "Open.Sparks" }, kinds = { Reveal = WINDOW, Away = WINDOW } },
  ["Open.Lava"] = { keys = "LAVA_KEYS", kinds = { Alpha = N, Tile = N, Flow = N, Pour = WINDOW, Ramp = NAMES } },
  ["Open.Lip"] = { keys = "LIP_KEYS", kinds = { Alpha = N, Height = N } },
  ["Open.Crust"] = { keys = "CRUST_KEYS", kinds = { Alpha = N, Tile = N, Across = N, Down = N, Cool = WINDOW, Each = N,
    Spread = N } },
  ["Open.Cracks"] = { keys = "CRACKS_KEYS", kinds = { Alpha = N, Tile = N, Embers = N } },
  ["Open.Steam"] = MOTES,
  ["Open.Sparks"] = MOTES,
  Close = { keys = "CLOSE_KEYS", parts = { Heat = "Close.Heat", Columns = "Close.Columns", Rim = "Close.Rim",
    Drips = "Close.Drips",
    Pool = "Close.Pool", Smoke = "Close.Smoke", Embers = "Close.Embers" }, kinds = { Hide = N, Vanish = WINDOW } },
  ["Close.Heat"] = { keys = "HEAT_KEYS", kinds = { Alpha = N, Light = ENVELOPE } },
  ["Close.Columns"] = { keys = "COLUMNS_KEYS", kinds = { Alpha = N, Count = N, Tile = N, In = WINDOW, Melt = WINDOW,
    Stagger = N, Sag = N } },
  ["Close.Rim"] = { keys = "RIM_KEYS", kinds = { Alpha = N, Height = N } },
  ["Close.Drips"] = { keys = "DRIPS_KEYS", kinds = { Alpha = N, Count = N, Size = SIZE, Born = WINDOW, Life = N,
    Fall = N, Stretch = N } },
  ["Close.Pool"] = { keys = "POOL_KEYS", kinds = { Alpha = N, Height = N, Fill = WINDOW, Drain = WINDOW } },
  ["Close.Smoke"] = MOTES,
  ["Close.Embers"] = MOTES,
}

local function motesNeeds(path)
  return { { path .. ".Texture", "texture" }, { path .. ".Count", "whole" }, { path .. ".Size", SIZE },
    { path .. ".Born", WINDOW }, { path .. ".Life", "positive" }, { path .. ".Rise", "nonnegative?" },
    { path .. ".Growth", "nonnegative?" } }
end

local NEEDS = {
  { "Open.Reveal", WINDOW },
  { "Open.Lava.Texture", "texture" }, { "Open.Lava.Tile", "positive" }, { "Open.Lava.Flow", N },
  { "Open.Lava.Pour", WINDOW }, { "Open.Lava.Ramp", NAMES },
  { "Open.Lip.Texture", "texture" }, { "Open.Lip.Height", "positive" },
  { "Open.Crust.Texture", "texture" }, { "Open.Crust.Tile", "positive" }, { "Open.Crust.Across", "whole" },
  { "Open.Crust.Down", "whole" }, { "Open.Crust.Cool", WINDOW }, { "Open.Crust.Each", "positive" },
  { "Open.Crust.Spread", "share0?" },
  { "Open.Cracks.Texture", "texture" }, { "Open.Cracks.Tile", "positive?" }, { "Open.Cracks.Embers", "nonnegative?" },
  { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW },
  { "Close.Heat.Texture", "texture" }, { "Close.Heat.Light", ENVELOPE },
  { "Close.Columns.Texture", "texture" }, { "Close.Columns.Count", "whole" }, { "Close.Columns.Tile", "positive?" },
  { "Close.Columns.In", WINDOW }, { "Close.Columns.Melt", WINDOW }, { "Close.Columns.Stagger", "nonnegative?" },
  { "Close.Columns.Sag", "share0?" }, { "Close.Columns.Glow", "name?" },
  { "Close.Rim.Texture", "texture" }, { "Close.Rim.Height", "positive" },
  { "Close.Drips.Texture", "texture" }, { "Close.Drips.Count", "whole" }, { "Close.Drips.Size", SIZE },
  { "Close.Drips.Born", WINDOW }, { "Close.Drips.Life", "positive" }, { "Close.Drips.Fall", "nonnegative" },
  { "Close.Drips.Stretch", "nonnegative?" },
  { "Close.Pool.Texture", "texture" }, { "Close.Pool.Height", "positive" }, { "Close.Pool.Fill", WINDOW },
  { "Close.Pool.Drain", WINDOW }, { "Close.Pool.Cold", "name?" },
}
for _, path in ipairs({ "Open.Steam", "Open.Sparks", "Close.Smoke", "Close.Embers" }) do
  for _, need in ipairs(motesNeeds(path)) do
    table.insert(NEEDS, need)
  end
end

local MESSAGES = {
  [N] = "a number",
  [SIZE] = "two numbers more than nothing, the first no larger",
  [WINDOW] = "two numbers, the first earlier",
  [NAMES] = "palette names",
  [ENVELOPE] = "four times in order, rising and falling over time",
  whole = "a whole number more than nothing",
  positive = "more than nothing",
  ["positive?"] = "more than nothing",
  nonnegative = "no less than nothing",
  ["nonnegative?"] = "no less than nothing",
  ["number?"] = "a number",
  ["share0?"] = "from 0 to 1",
  ["name?"] = "a palette name",
  texture = "a texture",
}

local EPS = 1e-6

local function fits(kind, v)
  local two = type(v) == "table" and type(v[1]) == "number" and type(v[2]) == "number"
  if kind == N then
    return type(v) == "number"
  elseif kind == SIZE then
    return two and v[1] > 0 and v[1] <= v[2]
  elseif kind == WINDOW then
    return two and v[1] < v[2]
  elseif kind == ENVELOPE then
    return two and type(v[3]) == "number" and type(v[4]) == "number" and v[1] < v[2] and v[2] <= v[3] and v[3] < v[4]
  elseif kind == "whole" then
    return type(v) == "number" and v >= 1 and v == math.floor(v)
  elseif kind == "positive" then
    return type(v) == "number" and v > 0
  elseif kind == "positive?" then
    return v == nil or (type(v) == "number" and v > 0)
  elseif kind == "nonnegative" then
    return type(v) == "number" and v >= 0
  elseif kind == "nonnegative?" then
    return v == nil or (type(v) == "number" and v >= 0)
  elseif kind == "number?" then
    return v == nil or type(v) == "number"
  elseif kind == "share0?" then
    return v == nil or (type(v) == "number" and v >= 0 and v <= 1)
  elseif kind == "name?" then
    return v == nil or type(v) == "string"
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

-- Check returns what a Panel.Magma gets wrong, each as "Panel.Magma.<path>: problem" (unknown keys, non-tables, kinds,
-- what a run needs, parts without what they form on or fall from, the open's Reveal by BUDGET, the lava over the body
-- before the panel shows and there until it has, every cell cooled before it fades, the panel faded out by Hide, the
-- columns over the panel before it fades and melting after, the pool full before it drains, each stagger shorter than
-- its time); empty for one with nothing wrong. Bad data is refused here rather than drawn some way: the hooks turn
-- themselves off for the session on any failure in a run. BetterBags' own Check walks Texture and Color names, not the
-- Ramp, the Colors lists, Glow or Cold: tools/spec/magma_spec.lua resolves every shipped theme's.
---@param spec table
---@return string[]
function magma:Check(spec)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Magma." .. path .. ": " .. text)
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
    return { "Panel.Magma: a table" }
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
  local O = part(spec, "Open")
  if O and fits(WINDOW, O.Reveal) and O.Reveal[2] > self.BUDGET then
    problem("Open.Reveal", "ends by " .. self.BUDGET .. ", the second a bank waits for its panel")
  end
  local Lv, Cr = part(O, "Lava"), part(O, "Crust")
  if O and O.Lip ~= nil and Lv == nil then
    problem("Open.Lip", "needs Lava: it is the front of its pour")
  end
  if O and O.Crust ~= nil and Lv == nil then
    problem("Open.Crust", "needs Lava: it forms on it")
  end
  if O and O.Cracks ~= nil and Cr == nil then
    problem("Open.Cracks", "needs Crust: they are its cracks")
  end
  if Lv and not named["Open.Away"] and not fits(WINDOW, O.Away) then
    problem("Open.Away", MESSAGES[WINDOW])
  end
  -- The lava covers the body before the panel starts to show and stays until it has (else the world shows through).
  if Lv and fits(WINDOW, Lv.Pour) and fits(WINDOW, O.Reveal) and Lv.Pour[2] > O.Reveal[1] + EPS then
    problem("Open.Lava.Pour", "ends by Reveal's start")
  end
  if Lv and fits(WINDOW, O.Away) and fits(WINDOW, O.Reveal) and O.Away[1] < O.Reveal[2] - EPS then
    problem("Open.Away", "from no earlier than Reveal's end")
  end
  -- Every cell has cooled before the obsidian fades, and each has its Each inside Cool (its latest start is Cool's end
  -- less Each).
  if Cr and fits(WINDOW, Cr.Cool) and fits(WINDOW, O.Away) and Cr.Cool[2] > O.Away[1] + EPS then
    problem("Open.Crust.Cool", "ends by Away's start")
  end
  if Cr and fits(WINDOW, Cr.Cool) and type(Cr.Each) == "number" and Cr.Each > 0 and Cr.Each > span(Cr.Cool) + EPS then
    problem("Open.Crust.Each", "no longer than Cool")
  end
  local C = part(spec, "Close")
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide + EPS then
    problem("Close.Vanish", "ends by Hide")
  end
  local Co = part(C, "Columns")
  if C and C.Drips ~= nil and Co == nil then
    problem("Close.Drips", "needs Columns: they fall from them")
  end
  if C and C.Heat ~= nil and Co == nil then
    problem("Close.Heat", "needs Columns: it glows in them")
  end
  if C and C.Rim ~= nil and Co == nil then
    problem("Close.Rim", "needs Columns: it glows along their top")
  end
  -- The columns are all up before the panel starts to fade, and none melts before they are.
  if Co and fits(WINDOW, Co.In) and fits(WINDOW, C.Vanish) and Co.In[2] > C.Vanish[1] + EPS then
    problem("Close.Columns.In", "up by Vanish's start")
  end
  if Co and fits(WINDOW, Co.In) and fits(WINDOW, Co.Melt) and Co.Melt[1] < Co.In[2] - EPS then
    problem("Close.Columns.Melt", "from no earlier than In's end")
  end
  if Co and type(Co.Stagger) == "number" and Co.Stagger >= 0 and fits(WINDOW, Co.Melt)
    and Co.Stagger >= span(Co.Melt) then
    problem("Close.Columns.Stagger", "shorter than Melt: each column needs time of its own to melt")
  end
  local Po = part(C, "Pool")
  if Po and fits(WINDOW, Po.Fill) and fits(WINDOW, Po.Drain) and Po.Drain[1] < Po.Fill[2] - EPS then
    problem("Close.Pool.Drain", "from no earlier than Fill's end")
  end
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4
-- A cell's crust comes in over this share of its cooling; its cracks light over this.
local CRUST_FROM, CRUST_TO = 0.15, 0.85
local CRACKS_FROM, CRACKS_TO = 0.1, 0.5
-- The lip fades out over the last of the pour; a drip over the last of its life; the pool over the last of its drain.
local LIP_FADE, DRIP_FADE, POOL_FADE = 0.8, 0.8, 0.5

---@class NextMagmaRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesMagmaRun')
end

function magma:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function magma:Spec()
  return style.Theme.Panel.Magma or nil
end

function magma:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function magma:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

function magma:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function magma:OpenTime()
  return self:OpenLock()
end

function magma:CloseTime()
  return self:Spec().Close.Hide
end

local function clearOf(S, phase)
  local O = S[phase]
  local clear = 0
  local function last(at)
    clear = math.max(clear, at)
  end
  local function motes(M)
    if M ~= nil then last(M.Born[2] + M.Life) end
  end
  if phase == "Open" then
    last(O.Reveal[2])
    if O.Lava ~= nil then last(O.Away[2]) end
    motes(O.Steam)
    motes(O.Sparks)
    return clear
  end
  last(O.Hide)
  if O.Columns ~= nil then last(O.Columns.Melt[2]) end
  if O.Heat ~= nil then last(O.Heat.Light[4]) end
  if O.Drips ~= nil then last(O.Drips.Born[2] + O.Drips.Life) end
  if O.Pool ~= nil then last(O.Pool.Drain[2]) end
  motes(O.Smoke)
  motes(O.Embers)
  return clear
end

function magma:ClearTime(phase)
  return clearOf(self:Spec(), phase)
end

function magma:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(27)
    layer:EnableMouse(false)
    layer.driver = CreateFrame("Frame", nil, layer)
    self.layer = layer
  end
  return self.layer
end

local function clamp01(x)
  return math.max(0, math.min(1, x))
end

local function between(range)
  return range[1] + (range[2] - range[1]) * magma.Random()
end

local function smoothstep(e0, e1, x)
  local t = clamp01((x - e0) / (e1 - e0))
  return t * t * (3 - 2 * t)
end

local function envelope(L, t)
  return smoothstep(L[1], L[2], t) * (1 - smoothstep(L[3], L[4], t))
end

-- fadeAfter is how much is left of something fading out over len seconds from at: all of it before, none after (len 0:
-- gone at once).
local function fadeAfter(at, len, t)
  if len <= 0 then
    return t < at and 1 or 0
  end
  return 1 - smoothstep(at, at + len, t)
end

local function mix(a, b, f)
  return { a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f, a[4] + (b[4] - a[4]) * f }
end

local function take(drawLayer, sublevel)
  local t = table.remove(magma.pool)
  if t == nil then
    local layer = magma:Layer()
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

-- paint gives a texture its art and blend mode and returns its color, read now (colorName names one of a Colors list in
-- place of the part's Color). Tiled art repeats both ways; everything else clamps (both set every time: a pooled
-- texture keeps nothing).
local function paint(t, spec, blend, colorName, tiled)
  local wrap = (tiled or spec.Tile) and "REPEAT" or "CLAMP"
  t:SetTexture(style:TexturePath(spec.Texture), wrap, wrap)
  t:SetBlendMode(spec.BlendMode or blend)
  return { style:RGBA(colorName or spec.Color or "White", spec.Alpha) }
end

local function tint(t, c, strength)
  t:SetVertexColor(c[1], c[2], c[3], c[4] * strength)
end

function magma:Begin(panel, phase)
  local S = self:Spec()
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, bottom = top - height,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, clear = clearOf(S, phase), elapsed = 0,
    cells = {}, steam = {}, sparks = {}, columns = {}, bounds = {}, drips = {}, smoke = {}, embers = {}, taken = {},
    -- The panel's strength as it begins: a panel closed part shown melts at that strength.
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

-- addMotes lays out Count motes across the body into list, each born somewhere low enough in it to rise its Life (at
-- most to the body's top) without leaving it, grown by its Growth (no larger than the body).
function runProto:addMotes(M, list, blend, sublevel)
  local names = M.Colors or { "White" }
  local grow = 1 + (M.Growth or 0)
  for i = 1, M.Count do
    local t = self:take("OVERLAY", sublevel)
    local most = math.min(between(M.Size) * self.s * grow, self.w, self.h)
    local rise = math.min((M.Rise or 0) * self.s, math.max(0, self.h - most) / M.Life)
    local reach = math.max(0, self.w - most) / 2
    local room = math.max(0, self.h - most - rise * M.Life)
    table.insert(list, {
      texture = t, color = paint(t, M, blend, names[(i - 1) % #names + 1]),
      x = self.cx + (2 * magma.Random() - 1) * reach, y = self.bottom + most / 2 + magma.Random() * room,
      size = most / grow, rise = rise, born = between(M.Born),
    })
  end
end

function runProto:beginOpen()
  local O = self.timing
  local Lv, Cr, Ck = O.Lava, O.Crust, O.Cracks
  if Lv ~= nil then
    self.ramp = {}
    for i, name in ipairs(Lv.Ramp) do
      self.ramp[i] = { style:RGBA(name, Lv.Alpha) }
    end
    local across, down = Cr and Cr.Across or 1, Cr and Cr.Down or 1
    local half = math.min(self.w, self.h) / 2
    for j = 1, down do
      for i = 1, across do
        local c = {
          x0 = self.bodyLeft + (i - 1) * self.w / across, x1 = self.bodyLeft + i * self.w / across,
          y1 = self.bodyTop - (j - 1) * self.h / down, y0 = self.bodyTop - j * self.h / down,
        }
        c.lava = self:take("ARTWORK", 0)
        paint(c.lava, Lv, "BLEND")
        if Cr ~= nil then
          -- The body's edges cool first: how far in its middle is, as a share of half the body's smaller side, with
          -- Spread of its start at random; the latest start is Cool's end less Each.
          local mx, my = (c.x0 + c.x1) / 2, (c.y0 + c.y1) / 2
          local inward = clamp01(math.min(mx - self.bodyLeft, self.bodyLeft + self.w - mx, my - self.bottom,
            self.bodyTop - my) / half)
          local spread = Cr.Spread or 0
          c.start = Cr.Cool[1] + (span(Cr.Cool) - Cr.Each) * ((1 - spread) * inward + spread * magma.Random())
          c.crust = self:take("ARTWORK", 1)
          self.crustColor = paint(c.crust, Cr, "BLEND")
          if Ck ~= nil then
            c.cracks = self:take("ARTWORK", 2)
            self.cracksColor = paint(c.cracks, Ck, "ADD", nil, true)
          end
        end
        table.insert(self.cells, c)
      end
    end
    if O.Lip ~= nil then
      self.lip = self:take("ARTWORK", 3)
      self.lipColor = paint(self.lip, O.Lip, "ADD")
    end
  end
  if O.Steam ~= nil then
    self:addMotes(O.Steam, self.steam, "BLEND", 0)
  end
  if O.Sparks ~= nil then
    self:addMotes(O.Sparks, self.sparks, "ADD", 1)
  end
end

-- meltTop is where the body's melting top is at x at time t: between the tops of the boundaries either side of it.
function runProto:meltTop(x, t)
  local n = #self.bounds - 1
  local i = math.max(1, math.min(n, math.floor((x - self.bodyLeft) / (self.w / n)) + 1))
  local a, b = self.bounds[i], self.bounds[i + 1]
  local f = clamp01((x - a.x) / (b.x - a.x))
  local ta, tb = self:boundTop(a, t), self:boundTop(b, t)
  return ta + (tb - ta) * f
end

-- boundTop is how far down a boundary between columns has melted at time t: from its start, slumping slowly, then
-- faster, then easing into the pool (smoothstep: a melt that sped up to its end left the last columns as spikes, neighbours
-- a moment apart far apart in height, seen in the storyboards).
function runProto:boundTop(bound, t)
  local Co = self.timing.Columns
  return self.bodyTop - self.h * smoothstep(bound.start, bound.start + span(Co.Melt) - (Co.Stagger or 0), t)
end

function runProto:beginClose()
  local C = self.timing
  local Co = C.Columns
  if Co ~= nil then
    -- Noise smoothed four times over its neighbours and spread from 0 to 1, so the front is soft; the middle first by Sag.
    local noise = {}
    for i = 0, Co.Count do
      noise[i] = magma.Random()
    end
    for _ = 1, 4 do
      local was = {}
      for i = 0, Co.Count do
        was[i] = noise[i]
      end
      for i = 0, Co.Count do
        noise[i] = (was[math.max(0, i - 1)] + 2 * was[i] + was[math.min(Co.Count, i + 1)]) / 4
      end
    end
    local least, most = math.huge, -math.huge
    for i = 0, Co.Count do
      least, most = math.min(least, noise[i]), math.max(most, noise[i])
    end
    local sag = Co.Sag or 0
    for i = 0, Co.Count do
      local n = most > least and (noise[i] - least) / (most - least) or 0
      local edge = math.abs(i / Co.Count - 0.5) * 2
      table.insert(self.bounds, { x = self.bodyLeft + i * self.w / Co.Count,
        start = Co.Melt[1] + (Co.Stagger or 0) * ((1 - sag) * n + sag * edge) })
    end
    local glow = Co.Glow and { style:RGBA(Co.Glow) }
    for _ = 1, Co.Count do
      local col = { texture = self:take("ARTWORK", 0) }
      col.color = paint(col.texture, Co, "BLEND")
      col.glow = glow or col.color
      if C.Heat ~= nil then
        col.heat = self:take("ARTWORK", 1)
        self.heatColor = paint(col.heat, C.Heat, "ADD")
      end
      if C.Rim ~= nil then
        col.rim = self:take("ARTWORK", 2)
        self.rimColor = paint(col.rim, C.Rim, "ADD")
      end
      table.insert(self.columns, col)
    end
  end
  if C.Drips ~= nil and Co ~= nil then
    local D = C.Drips
    for _ = 1, D.Count do
      local d = { texture = self:take("ARTWORK", 3) }
      d.color = paint(d.texture, D, "BLEND")
      d.size = math.min(between(D.Size) * self.s, self.w)
      d.x = self.bodyLeft + d.size / 2 + magma.Random() * (self.w - d.size)
      d.born = between(D.Born)
      table.insert(self.drips, d)
    end
  end
  if C.Pool ~= nil then
    self.pool = self:take("ARTWORK", 4)
    self.poolColor = paint(self.pool, C.Pool, "BLEND")
    self.coldColor = C.Pool.Cold and { style:RGBA(C.Pool.Cold, C.Pool.Alpha) } or self.poolColor
  end
  if C.Smoke ~= nil then
    self:addMotes(C.Smoke, self.smoke, "BLEND", 0)
  end
  if C.Embers ~= nil then
    self:addMotes(C.Embers, self.embers, "ADD", 1)
  end
end

-- quad draws a texture with its corners UL a, LL b, UR c, LR d (mirrored, and turned over when the mirror leaves it the
-- wrong way round).
function runProto:quad(t, a, b, c, d)
  if self.mirrored then
    local m = 2 * self.axis
    a = { x = m - a.x, y = a.y, u = a.u, v = a.v }
    b = { x = m - b.x, y = b.y, u = b.u, v = b.v }
    c = { x = m - c.x, y = c.y, u = c.u, v = c.v }
    d = { x = m - d.x, y = d.y, u = d.u, v = d.v }
  end
  -- Both triangles the client draws (UL LL UR, LR UR LL) together decide (found by the bug review: a column with one
  -- boundary fully down has no first triangle, so the first alone left a mirrored one's second wound backwards).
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

-- box draws a texture over the rectangle from x0 to x1 and y0 to y1, its art from v0 to v1 down it.
function runProto:box(t, x0, x1, y0, y1, v0, v1)
  self:quad(t, { x = x0, y = y1, u = 0, v = v0 or 0 }, { x = x0, y = y0, u = 0, v = v1 or 1 },
    { x = x1, y = y1, u = 1, v = v0 or 0 }, { x = x1, y = y0, u = 1, v = v1 or 1 })
end

-- tiled draws a texture over the rectangle from x0 to x1 and y0 to y1 carrying art that tiles the body every tile
-- units, moved dv tiles down it.
function runProto:tiled(t, x0, x1, y0, y1, tile, dv)
  local function at(x, y)
    local u, v = self:art(x, y, tile)
    return { x = x, y = y, u = u, v = v - (dv or 0) }
  end
  self:quad(t, at(x0, y1), at(x0, y0), at(x1, y1), at(x1, y0))
end

function runProto:Draw(t)
  local O = self.timing
  if self.phase == "Open" then
    if not self.released then
      self:drawCool(t)
    end
    return smoothstep(O.Reveal[1], O.Reveal[2], t)
  end
  if not self.released then
    self:drawMelt(t)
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

-- drawMotes draws a list of motes at time t; none below floor (the lava's front: found by the bug review, sparks spat
-- over the bare world before the lava reached them).
function runProto:drawMotes(M, list, t, floor)
  local grow = M.Growth or 0
  for _, m in ipairs(list) do
    local age = t - m.born
    local size = m.size * (1 + grow * math.max(0, age) / M.Life)
    local y = m.y + m.rise * age
    if age < 0 or age >= M.Life - EPS or (floor and y - size / 2 < floor - EPS) then
      m.texture:Hide()
    else
      self:box(m.texture, m.x - size / 2, m.x + size / 2, y - size / 2, y + size / 2)
      tint(m.texture, m.color, math.sin(math.pi * age / M.Life) * self.strength)
    end
  end
end

-- ramp is the lava's colour a share k of the way through its cooling: along the Ramp's colours, evenly.
function runProto:rampAt(k)
  local n = #self.ramp
  if n == 1 then
    return self.ramp[1]
  end
  local at = clamp01(k) * (n - 1)
  local i = math.min(n - 1, math.floor(at) + 1)
  return mix(self.ramp[i], self.ramp[i + 1], at - (i - 1))
end

function runProto:drawCool(t)
  local O, s = self.timing, self.s
  local Lv, Cr, Ck = O.Lava, O.Crust, O.Cracks
  if Lv ~= nil then
    local front = self.bodyTop - self.h * smoothstep(Lv.Pour[1], Lv.Pour[2], t)
    local away = 1 - smoothstep(O.Away[1], O.Away[2], t)
    local lavaTile = Lv.Tile * s
    for _, c in ipairs(self.cells) do
      if away <= 0 or front >= c.y1 - EPS then
        c.lava:Hide()
        if c.crust then c.crust:Hide() end
        if c.cracks then c.cracks:Hide() end
      else
        local y0 = math.max(c.y0, front)
        local k = Cr and clamp01((t - c.start) / Cr.Each) or 0
        -- Its art flows down until it is half cooled.
        local flowed = Cr and math.min(t, c.start + Cr.Each / 2) or t
        self:tiled(c.lava, c.x0, c.x1, y0, c.y1, lavaTile, Lv.Flow * flowed / Lv.Tile)
        tint(c.lava, self:rampAt(k), away)
        if Cr ~= nil then
          local crust = smoothstep(CRUST_FROM, CRUST_TO, k) * away
          if crust <= 0 then
            c.crust:Hide()
          else
            self:tiled(c.crust, c.x0, c.x1, y0, c.y1, Cr.Tile * s)
            tint(c.crust, self.crustColor, crust)
          end
          if c.cracks then
            local glow = smoothstep(CRACKS_FROM, CRACKS_TO, k) * fadeAfter(c.start + Cr.Each, Ck.Embers or 0, t) * away
            if glow <= 0 then
              c.cracks:Hide()
            else
              self:tiled(c.cracks, c.x0, c.x1, y0, c.y1, (Ck.Tile or Cr.Tile) * s)
              tint(c.cracks, self.cracksColor, glow)
            end
          end
        end
      end
    end
    local Lp = O.Lip
    if Lp ~= nil then
      local x = (t - Lv.Pour[1]) / span(Lv.Pour)
      local half = math.min(Lp.Height * s, self.h) / 2
      local y0, y1 = math.max(self.bottom, front - half), math.min(self.bodyTop, front + half)
      if x <= 0 or x >= 1 - EPS or y1 - y0 < 0.5 then
        self.lip:Hide()
      else
        self:box(self.lip, self.bodyLeft, self.bodyLeft + self.w, y0, y1)
        tint(self.lip, self.lipColor, 1 - smoothstep(LIP_FADE, 1, x))
      end
    end
  end
  local front = Lv and self.bodyTop - self.h * smoothstep(Lv.Pour[1], Lv.Pour[2], t)
  if O.Steam ~= nil then
    self:drawMotes(O.Steam, self.steam, t, front)
  end
  if O.Sparks ~= nil then
    self:drawMotes(O.Sparks, self.sparks, t, front)
  end
end

function runProto:drawMelt(t)
  local C, s = self.timing, self.s
  local Co, H, Rm = C.Columns, C.Heat, C.Rim
  if Co ~= nil then
    local come = smoothstep(Co.In[1], Co.In[2], t)
    local light = H and envelope(H.Light, t) * self.strength or 0
    local risen = H and self.bottom + self.h * smoothstep(H.Light[1], H.Light[2], t)
    local tile = Co.Tile and Co.Tile * s
    for j, col in ipairs(self.columns) do
      local a, b = self.bounds[j], self.bounds[j + 1]
      local ta, tb = self:boundTop(a, t), self:boundTop(b, t)
      if come <= 0 or math.max(ta, tb) - self.bottom < 0.5 then
        col.texture:Hide()
      else
        -- Its art squashed into what is left of it, from the body's top to its bottom.
        local function at(x, y, artY)
          local u, v = self:art(x, artY, tile)
          return { x = x, y = y, u = u, v = v }
        end
        self:quad(col.texture, at(a.x, ta, self.bodyTop), at(a.x, self.bottom, self.bottom), at(b.x, tb, self.bodyTop),
          at(b.x, self.bottom, self.bottom))
        local melted = ((self.bodyTop - ta) + (self.bodyTop - tb)) / (2 * self.h)
        local c = mix(col.color, col.glow, melted)
        c[4] = col.color[4]
        tint(col.texture, c, come * self.strength)
      end
      if col.rim then
        -- Height deep along its melting top, its art from its top, once it has started to melt.
        local deep = Rm.Height * s
        local ba, bb = math.max(self.bottom, ta - deep), math.max(self.bottom, tb - deep)
        if come <= 0 or (ta >= self.bodyTop - EPS and tb >= self.bodyTop - EPS) or math.max(ta, tb) - self.bottom < 0.5 then
          col.rim:Hide()
        else
          self:quad(col.rim, { x = a.x, y = ta, u = 0, v = 0 }, { x = a.x, y = ba, u = 0, v = (ta - ba) / deep },
            { x = b.x, y = tb, u = 1, v = 0 }, { x = b.x, y = bb, u = 1, v = (tb - bb) / deep })
          tint(col.rim, self.rimColor, come * self.strength)
        end
      end
      if col.heat then
        -- Up to the heat's front or the column's top, whichever is lower; its art by height in the body.
        local ha, hb = math.min(ta, risen), math.min(tb, risen)
        if light <= 0 or math.max(ha, hb) - self.bottom < 0.5 then
          col.heat:Hide()
        else
          local function at(x, y)
            return { x = x, y = y, u = 0, v = (self.bodyTop - y) / self.h }
          end
          self:quad(col.heat, at(a.x, ha), at(a.x, self.bottom), at(b.x, hb), at(b.x, self.bottom))
          tint(col.heat, self.heatColor, light)
        end
      end
    end
  end
  local D = C.Drips
  if D ~= nil then
    for _, d in ipairs(self.drips) do
      local age = t - d.born
      -- Hung from the melting top at its x as it is now, sinking with it (found by the bug review: hung from where the
      -- top was as it was born, the surface fell away faster and left it in the air over the world).
      local top = math.min(self:meltTop(d.x, t), self.bodyTop) - 0.5 * D.Fall * s * age * age
      local tall = d.size * (1 + (D.Stretch or 0) * age / D.Life)
      if age < 0 or age >= D.Life - EPS or top - tall < self.bottom then
        d.texture:Hide()
      else
        self:box(d.texture, d.x - d.size / 2, d.x + d.size / 2, top - tall, top)
        tint(d.texture, d.color, self.strength * (1 - smoothstep(DRIP_FADE, 1, age / D.Life)))
      end
    end
  end
  local P = C.Pool
  if P ~= nil then
    local tall = math.min(P.Height * s, self.h) * smoothstep(P.Fill[1], P.Fill[2], t)
    local drained = smoothstep(P.Drain[1], P.Drain[2], t)
    local wide = self.w * (1 - drained)
    if tall < 0.5 or wide < 0.5 then
      self.pool:Hide()
    else
      self:box(self.pool, self.cx - wide / 2, self.cx + wide / 2, self.bottom, self.bottom + tall)
      tint(self.pool, mix(self.poolColor, self.coldColor, drained),
        self.strength * (1 - smoothstep(POOL_FADE, 1, drained)))
    end
  end
  if C.Smoke ~= nil then
    self:drawMotes(C.Smoke, self.smoke, t)
  end
  if C.Embers ~= nil then
    self:drawMotes(C.Embers, self.embers, t)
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
  magma.living[self] = true
  local driver = magma:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      magma:Step(elapsed)
    end)
  end
end

function magma:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

magma.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = magma.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function magma:Step(elapsed)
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
  magma.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(magma.pool, t)
  end
  self.lip, self.pool = nil, nil
  self.cells, self.steam, self.sparks, self.columns, self.drips, self.smoke, self.embers, self.taken =
    {}, {}, {}, {}, {}, {}, {}, {}
end

magma:Init()
