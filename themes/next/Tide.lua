local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no tide then, and HeraldHooks, finding no engine, leaves every panel
-- alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Tide opens a Next panel as a sail shaken out of its reefs and catching the wind, and closes it as a great wave
-- crashes down over it and drags it under (Panel.Tide; the Races - Kul Tiran theme; asked: "maybe open is sails
-- unfurling and catching the wind, and close is a huge wave crashing over the window and dragging it under? be super
-- creative here. go nuts."). The sibling of Herald.lua ... Magma.lua: the same contract, driven by HeraldHooks, the same
-- means (pooled 1 x 1 quads on its own layer over every panel, their corners moved with SetVertexOffset).
--
-- Opening (Unfold): a yard (Yard) across the body's top; under it the sail (Sail), Across x Down cells of canvas,
-- gathered in folds (each row Fold of its height, its art squashed), shaken out row by row from the top over Unfurl, each
-- row over Each, the folds pleated light and dark (Pleat: every other one darker) until open. (Not rolled down: the
-- Human theme's banner unrolls from a rod.) Then the wind fills it (Billow, its strength the envelope Time): its foot
-- lifts in the middle (Lift), its sides draw in (Pinch), it shades toward its edges (Shade) and ripples run across it
-- toward the inner side (Ripple, Waves, Speed), each vertex once, shared by the cells round it; wind streaks past (Wind).
-- It has settled flat by Reveal's start; the panel shows under it over Reveal, and the canvas and yard fade over Away.
--
-- Closing (Raise): the body turns to Count columns of its own art (Drag) over In as the panel fades (Vanish) and hides
-- (Hide). A breaking wave (Wave, a strip Height tall tiling across, its crest leading: the art's top rows, spray and lip,
-- at the strip's bottom, its deep rows at its top where the sea behind meets it) crashes down over the body from its top
-- over Sweep, faster and faster; the sea (Sea, Count columns of tiled water flowing toward the inner side) fills
-- in behind it from half way into it; spray (Spray) is thrown up only where it has passed. Then, alone on the driver:
-- from Sink each boundary between the columns goes down from its own time (smoothed noise over Stagger), the art cut off
-- at the body's bottom, not squashed: the bag dragged down into the deep, turning to Deep. From Recede the sea drains
-- from above the body's top to below its bottom, its surface a travelling wave (Amp, Length, Speed), foam (Foam) along
-- it; bubbles (Bubbles) rise in the sea, never above its lowest trough.
--
-- A run keeps the theme's spec, its art and its colors as it began. A panel on the left of the screen draws everything
-- mirrored about the middle of its body, the art of what tiles the body kept the right way round. Nothing is drawn past
-- the body, and no cell of the sail ever folds over: each of the wind's pulls is capped to the body's size.
local tide = {}
ns.Tide = tide
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, tide)

tide.Random = math.random
tide.BUDGET = 0.95

tide.KEYS = { Open = true, Close = true }
tide.OPEN_KEYS = { Reveal = true, Away = true, Yard = true, Sail = true, Billow = true, Wind = true }
tide.YARD_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Height = true, Tile = true }
tide.SAIL_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, Across = true, Down = true,
  Unfurl = true, Each = true, Fold = true, Pleat = true }
tide.BILLOW_KEYS = { Time = true, Lift = true, Pinch = true, Shade = true, Ripple = true, Waves = true, Speed = true }
tide.MOTES_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Born = true, Life = true, Rise = true, Drift = true, Stretch = true, Growth = true }
tide.CLOSE_KEYS = { Hide = true, Vanish = true, Drag = true, Wave = true, Sea = true, Foam = true, Spray = true,
  Bubbles = true }
tide.DRAG_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Tile = true, In = true,
  Sink = true, Stagger = true, Deep = true }
tide.WAVE_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Height = true, Tile = true,
  Sweep = true }
tide.SEA_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Tile = true, Flow = true,
  Recede = true, Amp = true, Length = true, Speed = true }
tide.FOAM_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Height = true }

local N, SIZE, WINDOW, NAMES, ENVELOPE = "number", "size", "window", "names", "envelope"
local MOTES = { keys = "MOTES_KEYS", kinds = { Colors = NAMES, Alpha = N, Count = N, Size = SIZE, Born = WINDOW,
  Life = N, Rise = N, Drift = N, Stretch = N, Growth = N } }
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Yard = "Open.Yard", Sail = "Open.Sail", Billow = "Open.Billow",
    Wind = "Open.Wind" }, kinds = { Reveal = WINDOW, Away = WINDOW } },
  ["Open.Yard"] = { keys = "YARD_KEYS", kinds = { Alpha = N, Height = N, Tile = N } },
  ["Open.Sail"] = { keys = "SAIL_KEYS", kinds = { Alpha = N, Tile = N, Across = N, Down = N, Unfurl = WINDOW, Each = N,
    Fold = N, Pleat = N } },
  ["Open.Billow"] = { keys = "BILLOW_KEYS", kinds = { Time = ENVELOPE, Lift = N, Pinch = N, Shade = N, Ripple = N,
    Waves = N, Speed = N } },
  ["Open.Wind"] = MOTES,
  Close = { keys = "CLOSE_KEYS", parts = { Drag = "Close.Drag", Wave = "Close.Wave", Sea = "Close.Sea",
    Foam = "Close.Foam", Spray = "Close.Spray", Bubbles = "Close.Bubbles" }, kinds = { Hide = N, Vanish = WINDOW } },
  ["Close.Drag"] = { keys = "DRAG_KEYS", kinds = { Alpha = N, Count = N, Tile = N, In = WINDOW, Sink = WINDOW,
    Stagger = N } },
  ["Close.Wave"] = { keys = "WAVE_KEYS", kinds = { Alpha = N, Height = N, Tile = N, Sweep = WINDOW } },
  ["Close.Sea"] = { keys = "SEA_KEYS", kinds = { Alpha = N, Count = N, Tile = N, Flow = N, Recede = WINDOW, Amp = N,
    Length = N, Speed = N } },
  ["Close.Foam"] = { keys = "FOAM_KEYS", kinds = { Alpha = N, Height = N } },
  ["Close.Spray"] = MOTES,
  ["Close.Bubbles"] = MOTES,
}

local NEEDS = {
  { "Open.Reveal", WINDOW },
  { "Open.Yard.Texture", "texture" }, { "Open.Yard.Height", "positive" }, { "Open.Yard.Tile", "positive?" },
  { "Open.Sail.Texture", "texture" }, { "Open.Sail.Tile", "positive?" }, { "Open.Sail.Across", "whole" },
  { "Open.Sail.Down", "whole" }, { "Open.Sail.Unfurl", WINDOW }, { "Open.Sail.Each", "positive" },
  { "Open.Sail.Fold", "share0?" }, { "Open.Sail.Pleat", "share0?" },
  { "Open.Billow.Time", ENVELOPE }, { "Open.Billow.Lift", "nonnegative?" }, { "Open.Billow.Pinch", "nonnegative?" },
  { "Open.Billow.Shade", "share0?" }, { "Open.Billow.Ripple", "nonnegative?" }, { "Open.Billow.Waves", "number?" },
  { "Open.Billow.Speed", "number?" },
  { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW },
  { "Close.Drag.Texture", "texture" }, { "Close.Drag.Count", "whole" }, { "Close.Drag.Tile", "positive?" },
  { "Close.Drag.In", WINDOW }, { "Close.Drag.Sink", WINDOW }, { "Close.Drag.Stagger", "nonnegative?" },
  { "Close.Drag.Deep", "name?" },
  { "Close.Wave.Texture", "texture" }, { "Close.Wave.Height", "positive" }, { "Close.Wave.Tile", "positive?" },
  { "Close.Wave.Sweep", WINDOW },
  { "Close.Sea.Texture", "texture" }, { "Close.Sea.Count", "whole" }, { "Close.Sea.Tile", "positive?" },
  { "Close.Sea.Flow", N }, { "Close.Sea.Recede", WINDOW }, { "Close.Sea.Amp", "nonnegative?" },
  { "Close.Sea.Length", "positive" }, { "Close.Sea.Speed", "number?" },
  { "Close.Foam.Texture", "texture" }, { "Close.Foam.Height", "positive" },
}
for _, path in ipairs({ "Open.Wind", "Close.Spray", "Close.Bubbles" }) do
  for _, need in ipairs({ { ".Texture", "texture" }, { ".Count", "whole" }, { ".Size", SIZE }, { ".Born", WINDOW },
    { ".Life", "positive" }, { ".Rise", "nonnegative?" }, { ".Drift", "nonnegative?" }, { ".Stretch", "atleast1?" },
    { ".Growth", "nonnegative?" } }) do
    table.insert(NEEDS, { path .. need[1], need[2] })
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
  ["nonnegative?"] = "no less than nothing",
  ["number?"] = "a number",
  ["share0?"] = "from 0 to 1",
  ["atleast1?"] = "1 or more",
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
  elseif kind == "nonnegative?" then
    return v == nil or (type(v) == "number" and v >= 0)
  elseif kind == "number?" then
    return v == nil or type(v) == "number"
  elseif kind == "share0?" then
    return v == nil or (type(v) == "number" and v >= 0 and v <= 1)
  elseif kind == "atleast1?" then
    return v == nil or (type(v) == "number" and v >= 1)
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

-- Check returns what a Panel.Tide gets wrong, each as "Panel.Tide.<path>: problem" (unknown keys, non-tables, kinds,
-- what a run needs, parts without what they belong to, the open's Reveal by BUDGET, the sail shaken out before the panel
-- shows and there until it has, the wind after it and settled flat by then, the panel faded out by Hide, the columns
-- over the panel before it fades and sinking only once the wave has passed, the sea draining after it, each stagger
-- shorter than its time); empty for one with nothing wrong. Bad data is refused here rather than drawn some way: the
-- hooks turn themselves off for the session on any failure in a run. BetterBags' own Check walks Texture and Color
-- names, not the Colors lists or Deep: tools/spec/tide_spec.lua resolves every shipped theme's.
---@param spec table
---@return string[]
function tide:Check(spec)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Tide." .. path .. ": " .. text)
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
    return { "Panel.Tide: a table" }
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
  local O = part(spec, "Open")
  if O and fits(WINDOW, O.Reveal) and O.Reveal[2] > self.BUDGET then
    problem("Open.Reveal", "ends by " .. self.BUDGET .. ", the second a bank waits for its panel")
  end
  needs(O, "Yard", "Sail", "Open.Yard", "the sail hangs from it")
  needs(O, "Billow", "Sail", "Open.Billow", "the wind fills it")
  local Sa, Bi = part(O, "Sail"), part(O, "Billow")
  if Sa and not named["Open.Away"] and not fits(WINDOW, O.Away) then
    problem("Open.Away", MESSAGES[WINDOW])
  end
  if Sa and fits(WINDOW, Sa.Unfurl) and fits(WINDOW, O.Reveal) and Sa.Unfurl[2] > O.Reveal[1] + EPS then
    problem("Open.Sail.Unfurl", "ends by Reveal's start")
  end
  if Sa and fits(WINDOW, Sa.Unfurl) and type(Sa.Each) == "number" and Sa.Each > 0
    and Sa.Each > span(Sa.Unfurl) + EPS then
    problem("Open.Sail.Each", "no longer than Unfurl")
  end
  if Sa and fits(WINDOW, O.Away) and fits(WINDOW, O.Reveal) and O.Away[1] < O.Reveal[2] - EPS then
    problem("Open.Away", "from no earlier than Reveal's end")
  end
  -- The wind fills a sail shaken out (its pulls are capped by the whole body), and has let go of it before the panel
  -- shows: the foot's lift and the sides' pinch leave the world showing under them.
  if Sa and Bi and fits(ENVELOPE, Bi.Time) and fits(WINDOW, Sa.Unfurl) and Bi.Time[1] < Sa.Unfurl[2] - EPS then
    problem("Open.Billow.Time", "from no earlier than Unfurl's end")
  end
  if Bi and fits(ENVELOPE, Bi.Time) and fits(WINDOW, O.Reveal) and Bi.Time[4] > O.Reveal[1] + EPS then
    problem("Open.Billow.Time", "settled by Reveal's start")
  end
  local C = part(spec, "Close")
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide + EPS then
    problem("Close.Vanish", "ends by Hide")
  end
  needs(C, "Sea", "Wave", "Close.Sea", "it fills in behind it")
  needs(C, "Spray", "Wave", "Close.Spray", "it is thrown up where it crashes")
  needs(C, "Foam", "Sea", "Close.Foam", "it edges its surface")
  needs(C, "Bubbles", "Sea", "Close.Bubbles", "they rise in it")
  local Dr, Wv, Se = part(C, "Drag"), part(C, "Wave"), part(C, "Sea")
  if Dr and fits(WINDOW, Dr.In) and fits(WINDOW, C.Vanish) and Dr.In[2] > C.Vanish[1] + EPS then
    problem("Close.Drag.In", "up by Vanish's start")
  end
  if Dr and fits(WINDOW, Dr.In) and fits(WINDOW, Dr.Sink) and Dr.Sink[1] < Dr.In[2] - EPS then
    problem("Close.Drag.Sink", "from no earlier than In's end")
  end
  -- The wave is what drags it under: no column goes down before it has crashed over the whole body.
  if Dr and Wv and fits(WINDOW, Dr.Sink) and fits(WINDOW, Wv.Sweep) and Dr.Sink[1] < Wv.Sweep[2] - EPS then
    problem("Close.Drag.Sink", "from no earlier than the wave's Sweep end")
  end
  if Dr and type(Dr.Stagger) == "number" and Dr.Stagger >= 0 and fits(WINDOW, Dr.Sink)
    and Dr.Stagger >= span(Dr.Sink) then
    problem("Close.Drag.Stagger", "shorter than Sink: each column needs time of its own to sink")
  end
  if Se and Wv and fits(WINDOW, Se.Recede) and fits(WINDOW, Wv.Sweep) and Se.Recede[1] < Wv.Sweep[2] - EPS then
    problem("Close.Sea.Recede", "from no earlier than the wave's Sweep end")
  end
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4
-- An odd row's fold is this much as dark as an even one's (folds pleat light and dark).
local LIGHT_FOLD = 0.35

---@class NextTideRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesTideRun')
end

function tide:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function tide:Spec()
  return style.Theme.Panel.Tide or nil
end

function tide:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function tide:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

function tide:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function tide:OpenTime()
  return self:OpenLock()
end

function tide:CloseTime()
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
    if O.Sail ~= nil then last(O.Away[2]) end
    motes(O.Wind)
    return clear
  end
  last(O.Hide)
  if O.Drag ~= nil then last(O.Drag.Sink[2]) end
  if O.Wave ~= nil then last(O.Wave.Sweep[2]) end
  if O.Sea ~= nil then last(O.Sea.Recede[2]) end
  motes(O.Spray)
  motes(O.Bubbles)
  return clear
end

function tide:ClearTime(phase)
  return clearOf(self:Spec(), phase)
end

function tide:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(29)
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
  return range[1] + (range[2] - range[1]) * tide.Random()
end

local function smoothstep(e0, e1, x)
  local t = clamp01((x - e0) / (e1 - e0))
  return t * t * (3 - 2 * t)
end

local function envelope(L, t)
  return smoothstep(L[1], L[2], t) * (1 - smoothstep(L[3], L[4], t))
end

local function mix(a, b, f)
  return { a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f, a[4] + (b[4] - a[4]) * f }
end

local function take(drawLayer, sublevel)
  local t = table.remove(tide.pool)
  if t == nil then
    local layer = tide:Layer()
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
-- place of the part's Color). Art that tiles repeats both ways; everything else clamps (both set every time: a pooled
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

local function shaded(c, by, strength)
  return { c[1] * by, c[2] * by, c[3] * by, c[4] * strength }
end

function tide:Begin(panel, phase)
  local S = self:Spec()
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, bottom = top - height,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, clear = clearOf(S, phase), elapsed = 0,
    cells = {}, wind = {}, columns = {}, bounds = {}, sea = {}, spray = {}, bubbles = {}, taken = {},
    -- The panel's strength as it begins: a panel closed part shown is dragged under at that strength.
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

-- addMotes lays out Count motes across the body into list: each no larger than the body, drawn out Stretch times as wide
-- (no wider than the body), born where it can rise its Life (at Rise) and drift its Life toward the inner side (at
-- Drift) without leaving it, both slowed to the room there is.
function runProto:addMotes(M, list, blend, sublevel)
  local names = M.Colors or { "White" }
  local grow = 1 + (M.Growth or 0)
  for i = 1, M.Count do
    local t = self:take("OVERLAY", sublevel)
    local most = math.min(between(M.Size) * self.s * grow, self.w, self.h)
    local wide = math.min(most * (M.Stretch or 1), self.w)
    local rise = math.min((M.Rise or 0) * self.s, math.max(0, self.h - most) / M.Life)
    local drift = math.min((M.Drift or 0) * self.s, math.max(0, self.w - wide) / M.Life)
    table.insert(list, {
      texture = t, color = paint(t, M, blend, names[(i - 1) % #names + 1]),
      x = self.bodyLeft + wide / 2 + drift * M.Life + tide.Random() * math.max(0, self.w - wide - drift * M.Life),
      y = self.bottom + most / 2 + tide.Random() * math.max(0, self.h - most - rise * M.Life),
      size = most / grow, stretch = wide / most, rise = rise, drift = drift, born = between(M.Born),
    })
  end
end

function runProto:beginOpen()
  local O = self.timing
  local Sa = O.Sail
  if Sa ~= nil then
    for _ = 1, Sa.Down * Sa.Across do
      local c = { texture = self:take("ARTWORK", 0) }
      self.sailColor = paint(c.texture, Sa, "BLEND")
      table.insert(self.cells, c)
    end
    if O.Yard ~= nil then
      self.yard = self:take("ARTWORK", 1)
      self.yardColor = paint(self.yard, O.Yard, "BLEND")
    end
  end
  if O.Wind ~= nil then
    self:addMotes(O.Wind, self.wind, "ADD", 0)
  end
end

-- smoothNoise returns Count + 1 starts spread over Stagger from first: noise smoothed four times over its neighbours and
-- spread from 0 to 1, so neighbours go down together.
local function smoothNoise(count, first, stagger)
  local noise = {}
  for i = 0, count do
    noise[i] = tide.Random()
  end
  for _ = 1, 4 do
    local was = {}
    for i = 0, count do
      was[i] = noise[i]
    end
    for i = 0, count do
      noise[i] = (was[math.max(0, i - 1)] + 2 * was[i] + was[math.min(count, i + 1)]) / 4
    end
  end
  local least, most = math.huge, -math.huge
  for i = 0, count do
    least, most = math.min(least, noise[i]), math.max(most, noise[i])
  end
  local out = {}
  for i = 0, count do
    out[i] = first + stagger * (most > least and (noise[i] - least) / (most - least) or 0)
  end
  return out
end

function runProto:beginClose()
  local C = self.timing
  local Dr = C.Drag
  if Dr ~= nil then
    local starts = smoothNoise(Dr.Count, Dr.Sink[1], Dr.Stagger or 0)
    for i = 0, Dr.Count do
      table.insert(self.bounds, { x = self.bodyLeft + i * self.w / Dr.Count, start = starts[i] })
    end
    local deep = Dr.Deep and { style:RGBA(Dr.Deep) }
    for _ = 1, Dr.Count do
      local col = { texture = self:take("ARTWORK", 0) }
      col.color = paint(col.texture, Dr, "BLEND")
      col.deep = deep or col.color
      table.insert(self.columns, col)
    end
  end
  if C.Wave ~= nil then
    local Se = C.Sea
    if Se ~= nil then
      for _ = 1, Se.Count do
        local s = { texture = self:take("ARTWORK", 1) }
        -- Always repeating: its art flows (found by the bug review: without a Tile it smeared clamped edge texels).
        self.seaColor = paint(s.texture, Se, "BLEND", nil, true)
        if C.Foam ~= nil then
          s.foam = self:take("ARTWORK", 2)
          self.foamColor = paint(s.foam, C.Foam, "ADD")
        end
        table.insert(self.sea, s)
      end
    end
    self.wave = self:take("ARTWORK", 3)
    self.waveColor = paint(self.wave, C.Wave, "BLEND")
    if C.Spray ~= nil then
      self:addMotes(C.Spray, self.spray, "ADD", 1)
    end
    if Se ~= nil and C.Bubbles ~= nil then
      self:addMotes(C.Bubbles, self.bubbles, "BLEND", 0)
    end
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

function runProto:Draw(t)
  local O = self.timing
  if self.phase == "Open" then
    if not self.released then
      self:drawSail(t)
    end
    return smoothstep(O.Reveal[1], O.Reveal[2], t)
  end
  if not self.released then
    self:drawWave(t)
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

-- drawMotes draws a list of motes at time t, none with any of it below floor or above ceiling.
function runProto:drawMotes(M, list, t, floor, ceiling)
  local grow = M.Growth or 0
  for _, m in ipairs(list) do
    local age = t - m.born
    local size = m.size * (1 + grow * math.max(0, age) / M.Life)
    local x, y = m.x - m.drift * age, m.y + m.rise * age
    if age < 0 or age >= M.Life - EPS or (floor and y - size / 2 < floor - EPS)
      or (ceiling and y + size / 2 > ceiling + EPS) then
      m.texture:Hide()
    else
      local wide = size * m.stretch
      self:box(m.texture, x - wide / 2, x + wide / 2, y - size / 2, y + size / 2)
      tint(m.texture, m.color, math.sin(math.pi * age / M.Life) * self.strength)
    end
  end
end

function runProto:drawSail(t)
  local O, s = self.timing, self.s
  local Sa = O.Sail
  if Sa ~= nil then
    local away = 1 - smoothstep(O.Away[1], O.Away[2], t)
    local shown = t >= Sa.Unfurl[1] and away > 0
    if not shown then
      for _, c in ipairs(self.cells) do c.texture:Hide() end
      if self.yard then self.yard:Hide() end
    else
      local A, D = Sa.Across, Sa.Down
      local rowH = self.h / D
      local fold = Sa.Fold or 0
      local step = D > 1 and (span(Sa.Unfurl) - Sa.Each) / (D - 1) or 0
      -- Each row's height (shaken out from the top, row by row) and how open it is.
      local opened, ys = {}, { [0] = self.bodyTop }
      for k = 1, D do
        local start = Sa.Unfurl[1] + (k - 1) * step
        opened[k] = smoothstep(start, start + Sa.Each, t)
        ys[k] = ys[k - 1] - rowH * (fold + (1 - fold) * opened[k])
      end
      -- The wind's pulls, each capped so no cell folds over: the sides in at most w / 8, the foot up at most h / 16, the
      -- ripples at most h / (4 pi (1 + 2 Waves)).
      local Bi = O.Billow
      local b = Bi and envelope(Bi.Time, t) or 0
      local waves = Bi and math.abs(Bi.Waves or 0) or 0
      local pinch = Bi and math.min((Bi.Pinch or 0) * s, self.w / 8) * b or 0
      local lift = Bi and math.min((Bi.Lift or 0) * s, self.h / 16) * b or 0
      local ripple = Bi and math.min((Bi.Ripple or 0) * s, self.h / (4 * math.pi * (1 + 2 * waves))) * b or 0
      local speed = Bi and Bi.Speed or 0
      local tile = Sa.Tile and Sa.Tile * s
      -- Every vertex once, shared by the cells round it: where it is, and its place on the canvas (squashed into a
      -- fold, laid from the body's left as drawn).
      local verts = {}
      for k = 0, D do
        verts[k] = {}
        local v = (self.bodyTop - ys[k]) / self.h
        for i = 0, A do
          local u = i / A
          local x = self.bodyLeft + u * self.w
          local y = ys[k]
          x = x - (2 * u - 1) * pinch * math.sin(math.pi * v)
          y = y + lift * math.sin(math.pi * u) * v * v
            + ripple * math.sin(math.pi * u) * math.sin(math.pi * v) * math.sin(2 * math.pi * (waves * u + speed * t))
          local au, av = self:art(self.bodyLeft + u * self.w, self.bodyTop - k * rowH, tile)
          verts[k][i] = { x = x, y = y, u = au, v = av }
        end
      end
      local shade = Bi and (Bi.Shade or 0) * b or 0
      local pleat = Sa.Pleat or 0
      for k = 1, D do
        local folds = 1 - pleat * (1 - opened[k]) * (k % 2 == 0 and 1 or LIGHT_FOLD)
        for i = 1, A do
          local c = self.cells[(k - 1) * A + i]
          self:quad(c.texture, verts[k - 1][i - 1], verts[k][i - 1], verts[k - 1][i], verts[k][i])
          local lit = 1 - shade * (1 - math.sin(math.pi * (i - 0.5) / A))
          tint(c.texture, shaded(self.sailColor, folds * lit, 1), away)
        end
      end
      local Y = O.Yard
      if Y ~= nil then
        local tall = math.min(Y.Height * s, self.h)
        local u0, _ = self:art(self.bodyLeft, self.bodyTop, Y.Tile and Y.Tile * s)
        local u1, _ = self:art(self.bodyLeft + self.w, self.bodyTop, Y.Tile and Y.Tile * s)
        self:box(self.yard, self.bodyLeft, self.bodyLeft + self.w, self.bodyTop - tall, self.bodyTop,
          math.min(u0, u1), math.max(u0, u1))
        tint(self.yard, self.yardColor, away)
      end
    end
  end
  if O.Wind ~= nil then
    self:drawMotes(O.Wind, self.wind, t)
  end
end

-- boundTop is how far down a boundary between columns has sunk at time t: from its start, smoothly.
function runProto:boundTop(bound, t)
  local Dr = self.timing.Drag
  return self.bodyTop - self.h * smoothstep(bound.start, bound.start + span(Dr.Sink) - (Dr.Stagger or 0), t)
end

function runProto:drawWave(t)
  local C, s = self.timing, self.s
  local Dr = C.Drag
  if Dr ~= nil then
    local come = smoothstep(Dr.In[1], Dr.In[2], t)
    local tile = Dr.Tile and Dr.Tile * s
    for j, col in ipairs(self.columns) do
      local a, b = self.bounds[j], self.bounds[j + 1]
      local ta, tb = self:boundTop(a, t), self:boundTop(b, t)
      if come <= 0 or math.max(ta, tb) - self.bottom < 0.5 then
        col.texture:Hide()
      else
        -- Its art cut off at the bottom: what was at the body's top is at its top now.
        local function at(x, y, sunk)
          local u, v = self:art(x, y + sunk, tile)
          return { x = x, y = y, u = u, v = v }
        end
        local da, db = self.bodyTop - ta, self.bodyTop - tb
        self:quad(col.texture, at(a.x, ta, da), at(a.x, self.bottom, da), at(b.x, tb, db), at(b.x, self.bottom, db))
        local c = mix(col.color, col.deep, (da + db) / (2 * self.h))
        c[4] = col.color[4]
        tint(col.texture, c, come * self.strength)
      end
    end
  end
  local W = C.Wave
  if W == nil then
    return
  end
  -- The wave's strip from Height above the body's top down past its bottom, faster and faster (front is its top edge).
  -- Its crest leads: the art's top (spray, the lip) at the strip's bottom, its deep rows at its top (found by the bug
  -- review: the art the other way round brought a hard edge of dark water down first, the crest showing a third in).
  local H = math.min(W.Height * s, self.h)
  local x = clamp01((t - W.Sweep[1]) / span(W.Sweep))
  local front = self.bodyTop + H - (self.h + H) * x * x
  local y0, y1 = math.max(self.bottom, front - H), math.min(self.bodyTop, front)
  if x <= 0 or x >= 1 or y1 - y0 < 0.5 then
    self.wave:Hide()
  else
    local wt = W.Tile and W.Tile * s
    local u0 = self:art(self.bodyLeft, self.bodyTop, wt)
    local u1 = self:art(self.bodyLeft + self.w, self.bodyTop, wt)
    self:box(self.wave, self.bodyLeft, self.bodyLeft + self.w, y0, y1, math.min(u0, u1), math.max(u0, u1),
      (y1 - front + H) / H, (y0 - front + H) / H)
    tint(self.wave, self.waveColor, self.strength)
  end
  -- Where the sea reaches down to: nowhere before the wave, half way into it as it crashes, the bottom once it has.
  local filled = x <= 0 and math.huge or (x >= 1 and -math.huge or front - H / 2)
  local Se = C.Sea
  local amp, level = 0, self.bodyTop
  if Se ~= nil then
    amp = math.min((Se.Amp or 0) * s, self.h / 8)
    level = self.bodyTop + amp - (self.h + 2 * amp) * smoothstep(Se.Recede[1], Se.Recede[2], t)
    local n = Se.Count
    local tile = Se.Tile and Se.Tile * s
    local flow = (self.mirrored and -1 or 1) * (Se.Flow or 0) * t / (Se.Tile or self.w / s)
    local receding = t > Se.Recede[1]
    local function surface(px)
      return level + amp * math.sin(2 * math.pi * ((px - self.bodyLeft) / (Se.Length * s) + (Se.Speed or 0) * t))
    end
    local F = C.Foam
    for j, sea in ipairs(self.sea) do
      local xa, xb = self.bodyLeft + (j - 1) * self.w / n, self.bodyLeft + j * self.w / n
      local sa, sb = surface(xa), surface(xb)
      -- From its surface (no higher than the body's top) down to where the wave has filled it to.
      local floor = math.max(self.bottom, filled)
      local ya, yb = math.max(math.min(self.bodyTop, sa), floor), math.max(math.min(self.bodyTop, sb), floor)
      local dry = floor >= self.bodyTop
      if dry or math.max(ya, yb) - floor < 0.5 then
        sea.texture:Hide()
      else
        local function at(px, py)
          local u, v = self:art(px, py, tile)
          return { x = px, y = py, u = u + flow, v = v }
        end
        self:quad(sea.texture, at(xa, ya), at(xa, floor), at(xb, yb), at(xb, floor))
        tint(sea.texture, self.seaColor, self.strength)
      end
      if sea.foam then
        -- Along the surface as it drains, Height deep, its art from the surface down.
        local deep = math.min(F.Height * s, self.h)
        local fa, fb = math.min(ya, math.max(floor, sa - deep)), math.min(yb, math.max(floor, sb - deep))
        if dry or not receding or math.max(ya - fa, yb - fb) < 0.5 then
          sea.foam:Hide()
        else
          self:quad(sea.foam, { x = xa, y = ya, u = 0, v = (sa - ya) / deep }, { x = xa, y = fa, u = 0, v = (sa - fa) / deep },
            { x = xb, y = yb, u = 1, v = (sb - yb) / deep }, { x = xb, y = fb, u = 1, v = (sb - fb) / deep })
          tint(sea.foam, self.foamColor, self.strength)
        end
      end
    end
  end
  if C.Spray ~= nil then
    self:drawMotes(C.Spray, self.spray, t, filled)
  end
  if Se ~= nil and C.Bubbles ~= nil then
    -- In the sea only: below its lowest trough and where the wave has reached (found by the bug review: bubbles born
    -- early rose in the dry body).
    self:drawMotes(C.Bubbles, self.bubbles, t, filled, math.min(level - amp, self.bodyTop))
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
  tide.living[self] = true
  local driver = tide:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      tide:Step(elapsed)
    end)
  end
end

function tide:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

tide.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = tide.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function tide:Step(elapsed)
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
  tide.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(tide.pool, t)
  end
  self.yard, self.wave = nil, nil
  self.cells, self.wind, self.columns, self.sea, self.spray, self.bubbles, self.taken = {}, {}, {}, {}, {}, {}, {}
end

tide:Init()
