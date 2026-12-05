local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no brush then, and HeraldHooks, finding no engine, leaves every panel
-- alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Brush opens a Next panel as a handscroll unrolled and painted on with a brush, and closes it as it scatters into
-- cherry blossom petals carried off on the wind (Panel.Brush; the Races - Pandaren theme; asked: "maybe open is a scroll
-- unrolling with ink brushing itself onto the window, and close is it scattering into cherry blossom petals carried off
-- on the wind? be super creative here. go nuts."). The sibling of Herald.lua ... Scrap.lua: the same contract, driven by
-- HeraldHooks, the same means (pooled 1 x 1 quads on its own layer over every panel, their corners moved with
-- SetVertexOffset).
--
-- Opening (Unfold): two rollers (Rollers, capped at both ends: Cap) part from the body's middle to its sides over Unroll,
-- rice paper (Paper) between them. (Not the Human theme's banner, one roller unrolling down from a rod: a handscroll
-- opened from its middle.) Then a brush paints the body's own art (Ink) across the paper in Rows, back and forth (the
-- first from the inner side), each over Each, one after another over Paint, its art laid where it lies on the body and
-- cut at the stroke's head, never stretched, dry bristles (Edge) fraying past its top and bottom (Spread of a row) until
-- the next row covers them, the brush's tip (Tip) riding the head, turned to the way it goes. A seal
-- (Seal) is stamped in the outer bottom corner, pressed down from half again its size. The panel shows under it over
-- Reveal: by then the ink is the body's own art, so it hands over seamlessly; the scroll, ink and seal fade over Away.
--
-- Closing (Raise): the body turns to Across x Down cells of its own art (Cells) over In as the panel fades (Vanish) and
-- hides (Hide). A wind front crosses the body from its outer side to its inner over Sweep; each cell, Stagger at most
-- after the front reaches its middle, crumbles over Crumble (shrinking to three tenths, turning Turn degrees, fading faster, (1 - f)^2, so its petals take over),
-- shedding Each petals (Petals) from where it was over the first six tenths of it. A petal tumbles (turning at Spin,
-- flipping as it goes: its width the cosine of its flip) toward the inner side at Drift, falling at Fall, swaying (Sway:
-- how far, how many a second), fading in quickly and out over its last four tenths of Life. Streaks of wind (Gusts) blow
-- the same way. Petals and streaks may leave the body by its inner side, the side open to the world, by up to Reach,
-- fading as they cross it; never by its top, bottom or outer side.
--
-- A run keeps the theme's spec, its art and its colors as it began. A panel on the left of the screen draws everything
-- mirrored about the middle of its body, the art of what tiles the body kept the right way round (u straight from art,
-- never reordered).
local brush = {}
ns.Brush = brush
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, brush)

brush.Random = math.random
brush.BUDGET = 0.95
-- A crumbling cell shrinks to this share of its size; its petals are shed over this share of Crumble.
brush.SHRINK = 0.7
brush.SHED = 0.6

brush.KEYS = { Open = true, Close = true }
brush.OPEN_KEYS = { Reveal = true, Away = true, Paper = true, Rollers = true, Ink = true, Seal = true }
brush.PAPER_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, Unroll = true }
brush.ROLLERS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Width = true, Tile = true,
  Cap = true, Foot = true, CapHeight = true }
brush.INK_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, Rows = true, Paint = true,
  Each = true, Tip = true, TipColor = true, TipSize = true, Edge = true, EdgeColor = true, EdgeTile = true, Spread = true }
brush.SEAL_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Inset = true, Time = true }
brush.CLOSE_KEYS = { Hide = true, Vanish = true, Cells = true, Petals = true, Gusts = true }
brush.CELLS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, Across = true,
  Down = true, In = true, Sweep = true, Stagger = true, Crumble = true, Turn = true }
brush.PETALS_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Each = true, Size = true,
  Life = true, Drift = true, Fall = true, Sway = true, Spin = true, Reach = true }
brush.GUSTS_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Stretch = true, Born = true, Life = true, Drift = true, Reach = true }

local N, SIZE, WINDOW, NAMES = "number", "size", "window", "names"
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Paper = "Open.Paper", Rollers = "Open.Rollers", Ink = "Open.Ink",
    Seal = "Open.Seal" }, kinds = { Reveal = WINDOW, Away = WINDOW } },
  ["Open.Paper"] = { keys = "PAPER_KEYS", kinds = { Alpha = N, Tile = N, Unroll = WINDOW } },
  ["Open.Rollers"] = { keys = "ROLLERS_KEYS", kinds = { Alpha = N, Width = N, Tile = N, CapHeight = N } },
  ["Open.Ink"] = { keys = "INK_KEYS", kinds = { Alpha = N, Tile = N, Rows = N, Paint = WINDOW, Each = N,
    TipSize = N, EdgeTile = N, Spread = N } },
  ["Open.Seal"] = { keys = "SEAL_KEYS", kinds = { Alpha = N, Size = N, Inset = N, Time = WINDOW } },
  Close = { keys = "CLOSE_KEYS", parts = { Cells = "Close.Cells", Petals = "Close.Petals", Gusts = "Close.Gusts" },
    kinds = { Hide = N, Vanish = WINDOW } },
  ["Close.Cells"] = { keys = "CELLS_KEYS", kinds = { Alpha = N, Tile = N, Across = N, Down = N, In = WINDOW,
    Sweep = WINDOW, Stagger = N, Crumble = N, Turn = N } },
  ["Close.Petals"] = { keys = "PETALS_KEYS", kinds = { Colors = NAMES, Alpha = N, Each = N, Size = SIZE, Life = N,
    Drift = N, Fall = N, Sway = "sway", Spin = N, Reach = N } },
  ["Close.Gusts"] = { keys = "GUSTS_KEYS", kinds = { Colors = NAMES, Alpha = N, Count = N, Size = SIZE,
    Stretch = N, Born = WINDOW, Life = N, Drift = N, Reach = N } },
}

local NEEDS = {
  { "Open.Reveal", WINDOW },
  { "Open.Paper.Texture", "texture" }, { "Open.Paper.Tile", "positive?" }, { "Open.Paper.Unroll", WINDOW },
  { "Open.Rollers.Texture", "texture" }, { "Open.Rollers.Width", "positive" }, { "Open.Rollers.Tile", "positive?" },
  { "Open.Rollers.Cap", "texture?" }, { "Open.Rollers.Foot", "texture?" }, { "Open.Rollers.CapHeight", "positive?" },
  { "Open.Ink.Texture", "texture" }, { "Open.Ink.Tile", "positive?" }, { "Open.Ink.Rows", "whole" },
  { "Open.Ink.Paint", WINDOW }, { "Open.Ink.Each", "positive" }, { "Open.Ink.Tip", "texture?" },
  { "Open.Ink.TipColor", "name?" }, { "Open.Ink.TipSize", "positive?" }, { "Open.Ink.Edge", "texture?" },
  { "Open.Ink.EdgeColor", "name?" }, { "Open.Ink.EdgeTile", "positive?" }, { "Open.Ink.Spread", "share0?" },
  { "Open.Seal.Texture", "texture" }, { "Open.Seal.Size", "positive" }, { "Open.Seal.Inset", "nonnegative?" },
  { "Open.Seal.Time", WINDOW },
  { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW },
  { "Close.Cells.Texture", "texture" }, { "Close.Cells.Tile", "positive?" }, { "Close.Cells.Across", "whole" },
  { "Close.Cells.Down", "whole" }, { "Close.Cells.In", WINDOW }, { "Close.Cells.Sweep", WINDOW },
  { "Close.Cells.Stagger", "nonnegative?" }, { "Close.Cells.Crumble", "positive" }, { "Close.Cells.Turn", "number?" },
  { "Close.Petals.Texture", "texture" }, { "Close.Petals.Each", "whole" }, { "Close.Petals.Size", SIZE },
  { "Close.Petals.Life", "positive" }, { "Close.Petals.Drift", "nonnegative?" }, { "Close.Petals.Fall", "number?" },
  { "Close.Petals.Sway", "sway?" }, { "Close.Petals.Spin", "number?" }, { "Close.Petals.Reach", "nonnegative?" },
  { "Close.Gusts.Texture", "texture" }, { "Close.Gusts.Count", "whole" }, { "Close.Gusts.Size", SIZE },
  { "Close.Gusts.Stretch", "atleast1?" }, { "Close.Gusts.Born", WINDOW }, { "Close.Gusts.Life", "positive" },
  { "Close.Gusts.Drift", "nonnegative?" }, { "Close.Gusts.Reach", "nonnegative?" },
}

local MESSAGES = {
  [N] = "a number",
  [SIZE] = "two numbers more than nothing, the first no larger",
  [WINDOW] = "two numbers, the first earlier",
  [NAMES] = "palette names",
  sway = "how far and how many a second, neither below 0",
  ["sway?"] = "how far and how many a second, neither below 0",
  whole = "a whole number more than nothing",
  positive = "more than nothing",
  ["positive?"] = "more than nothing",
  ["nonnegative?"] = "no less than nothing",
  ["number?"] = "a number",
  ["atleast1?"] = "1 or more",
  ["share0?"] = "from 0 to 1",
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
  elseif kind == WINDOW then
    return two and v[1] < v[2]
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
  elseif kind == "share0?" then
    return v == nil or (type(v) == "number" and v >= 0 and v <= 1)
  elseif kind == "atleast1?" then
    return v == nil or (type(v) == "number" and v >= 1)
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

-- Check returns what a Panel.Brush gets wrong, each as "Panel.Brush.<path>: problem" (unknown keys, non-tables, kinds,
-- what a run needs, parts without what they belong to, the open's Reveal by BUDGET, the scroll open before the ink and
-- the ink and seal done before the panel shows, the cells over the panel before it fades and the wind after them); empty
-- for one with nothing wrong. Bad data is refused here rather than drawn some way: the hooks turn themselves off for the
-- session on any failure in a run. BetterBags' own Check walks Texture and Color names, not the Colors lists or
-- TipColor: tools/spec/brush_spec.lua resolves every shipped theme's.
---@param spec table
---@return string[]
function brush:Check(spec)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Brush." .. path .. ": " .. text)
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
    return { "Panel.Brush: a table" }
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
  needs(O, "Rollers", "Paper", "Open.Rollers", "the paper is rolled on them")
  local Pa, In, Se = part(O, "Paper"), part(O, "Ink"), part(O, "Seal")
  local lasts = Pa or part(O, "Rollers") or In or Se
  if lasts and not named["Open.Away"] and not fits(WINDOW, O.Away) then
    problem("Open.Away", MESSAGES[WINDOW])
  end
  local revealed = O and fits(WINDOW, O.Reveal)
  if ok(In, "Paint", WINDOW) and ok(Pa, "Unroll", WINDOW) and In.Paint[1] < Pa.Unroll[2] - EPS then
    problem("Open.Ink.Paint", "from no earlier than the paper's Unroll end")
  end
  if revealed and ok(In, "Paint", WINDOW) and In.Paint[2] > O.Reveal[1] + EPS then
    problem("Open.Ink.Paint", "ends by Reveal's start: the panel is handed the body's art whole")
  end
  if ok(In, "Paint", WINDOW) and ok(In, "Each", "positive") and In.Each > span(In.Paint) + EPS then
    problem("Open.Ink.Each", "no longer than Paint")
  end
  if revealed and ok(Pa, "Unroll", WINDOW) and Pa.Unroll[2] > O.Reveal[2] + EPS then
    problem("Open.Paper.Unroll", "ends by Reveal's end")
  end
  if revealed and ok(Se, "Time", WINDOW) and Se.Time[2] > O.Reveal[2] + EPS then
    problem("Open.Seal.Time", "ends by Reveal's end")
  end
  if lasts and revealed and fits(WINDOW, O.Away) and O.Away[1] < O.Reveal[2] - EPS then
    problem("Open.Away", "from no earlier than Reveal's end")
  end
  local C = part(spec, "Close")
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide + EPS then
    problem("Close.Vanish", "ends by Hide")
  end
  needs(C, "Petals", "Cells", "Close.Petals", "the cells shed them")
  local Ce = part(C, "Cells")
  if ok(Ce, "In", WINDOW) and fits(WINDOW, C.Vanish) and Ce.In[2] > C.Vanish[1] + EPS then
    problem("Close.Cells.In", "up by Vanish's start")
  end
  if ok(Ce, "In", WINDOW) and ok(Ce, "Sweep", WINDOW) and Ce.Sweep[1] < Ce.In[2] - EPS then
    problem("Close.Cells.Sweep", "from no earlier than In's end")
  end
  -- Found by the bug review: cells crumbling over a panel still fading out showed its items through them.
  if ok(Ce, "Sweep", WINDOW) and fits(WINDOW, C.Vanish) and Ce.Sweep[1] < C.Vanish[2] - EPS then
    problem("Close.Cells.Sweep", "from no earlier than Vanish's end: the panel gone from under the cells")
  end
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4

---@class NextBrushRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesBrushRun')
end

function brush:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function brush:Spec()
  return style.Theme.Panel.Brush or nil
end

function brush:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function brush:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

function brush:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function brush:OpenTime()
  return self:OpenLock()
end

function brush:CloseTime()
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
    if O.Paper or O.Rollers or O.Ink or O.Seal then last(O.Away[2]) end
    return clear
  end
  last(O.Hide)
  local Ce = O.Cells
  if Ce ~= nil then
    local lastStart = Ce.Sweep[2] + (Ce.Stagger or 0)
    last(lastStart + Ce.Crumble)
    if O.Petals ~= nil then last(lastStart + brush.SHED * Ce.Crumble + O.Petals.Life) end
  end
  if O.Gusts ~= nil then last(O.Gusts.Born[2] + O.Gusts.Life) end
  return clear
end

function brush:ClearTime(phase)
  return clearOf(self:Spec(), phase)
end

function brush:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(33)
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
  return range[1] + (range[2] - range[1]) * brush.Random()
end

local function smoothstep(e0, e1, x)
  local t = clamp((x - e0) / (e1 - e0), 0, 1)
  return t * t * (3 - 2 * t)
end

local function lerp(a, b, f)
  return a + (b - a) * f
end

local function take(drawLayer, sublevel)
  local t = table.remove(brush.pool)
  if t == nil then
    local layer = brush:Layer()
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

-- paint gives a texture its art (file, the part's Texture unless named) and blend mode and returns its color, read now
-- (colorName names one in place of the part's Color). Art that tiles repeats both ways; everything else clamps (both
-- set every time: a pooled texture keeps nothing).
local function paint(t, spec, blend, colorName, tiled, file)
  local wrap = tiled and "REPEAT" or "CLAMP"
  t:SetTexture(style:TexturePath(file or spec.Texture), wrap, wrap)
  t:SetBlendMode(spec.BlendMode or blend)
  return { style:RGBA(colorName or spec.Color or "White", spec.Alpha) }
end

local function tint(t, c, strength)
  t:SetVertexColor(c[1], c[2], c[3], c[4] * strength)
end

-- Draw layers (ARTWORK sublevels), back to front.
local LAYERS = { paper = 0, ink = 1, edge = 2, tip = 3, roller = 4, cap = 5, seal = 6, cell = 0, petal = 2, gust = 3 }

function brush:Begin(panel, phase)
  local S = self:Spec()
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    bottom = top - height, right = left + width,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, clear = clearOf(S, phase), elapsed = 0,
    rollers = {}, caps = {}, rows = {}, cells = {}, petals = {}, gusts = {}, taken = {},
    -- The panel's strength as it begins: a panel closed part shown is scattered at that strength.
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

function runProto:beginOpen()
  local O = self.timing
  local Pa, Ro, In, Se = O.Paper, O.Rollers, O.Ink, O.Seal
  if Pa ~= nil then
    self.paper = self:take("ARTWORK", LAYERS.paper)
    self.paperColor = paint(self.paper, Pa, "BLEND", nil, true)
  end
  if Ro ~= nil then
    for _ = 1, 2 do
      local t = self:take("ARTWORK", LAYERS.roller)
      self.rollerColor = paint(t, Ro, "BLEND", nil, Ro.Tile ~= nil)
      table.insert(self.rollers, t)
      if Ro.Cap ~= nil then
        for k = 1, 2 do
          local c = self:take("ARTWORK", LAYERS.cap)
          paint(c, Ro, "BLEND", nil, false, k == 2 and Ro.Foot or Ro.Cap)
          table.insert(self.caps, c)
        end
      end
    end
  end
  if In ~= nil then
    local tipColor = In.Tip and { style:RGBA(In.TipColor or In.Color or "White") }
    for k = 1, In.Rows do
      local row = { k = k, texture = self:take("ARTWORK", LAYERS.ink) }
      self.inkColor = paint(row.texture, In, "BLEND", nil, true)
      if In.Edge ~= nil then
        row.edge = self:take("ARTWORK", LAYERS.edge)
        row.edgeColor = paint(row.edge, In, "BLEND", In.EdgeColor or In.Color, true, In.Edge)
      end
      if In.Tip ~= nil then
        row.tip = self:take("ARTWORK", LAYERS.tip)
        paint(row.tip, In, "BLEND", nil, false, In.Tip)
        row.tipColor = tipColor
      end
      table.insert(self.rows, row)
    end
  end
  if Se ~= nil then
    self.seal = self:take("ARTWORK", LAYERS.seal)
    self.sealColor = paint(self.seal, Se, "BLEND")
  end
end

function runProto:beginClose()
  local C = self.timing
  local Ce, Pe, Gu = C.Cells, C.Petals, C.Gusts
  if Ce ~= nil then
    local A, D = Ce.Across, Ce.Down
    local cw, ch = self.w / A, self.h / D
    local tile = Ce.Tile and Ce.Tile * self.s
    for j = 1, D do
      for i = 1, A do
        local x0, y1 = self.bodyLeft + (i - 1) * cw, self.bodyTop - (j - 1) * ch
        local c = { x0 = x0, x1 = x0 + cw, y0 = y1 - ch, y1 = y1, cx = x0 + cw / 2, cy = y1 - ch / 2,
          sign = ((j - 1) * A + i) % 2 == 0 and 1 or -1, texture = self:take("ARTWORK", LAYERS.cell), uv = {} }
        -- The wind from the outer side: a cell's front time by how far in from the outer side its middle is.
        c.start = Ce.Sweep[1] + span(Ce.Sweep) * (1 - (c.cx - self.bodyLeft) / self.w) + (Ce.Stagger or 0) * brush.Random()
        for k, pt in ipairs({ { x0, y1 }, { x0, y1 - ch }, { x0 + cw, y1 }, { x0 + cw, y1 - ch } }) do
          local u, v = self:art(pt[1], pt[2], tile)
          c.uv[k] = { u = u, v = v }
        end
        self.cellColor = paint(c.texture, Ce, "BLEND", nil, true)
        table.insert(self.cells, c)
      end
    end
    if Pe ~= nil then
      local names = Pe.Colors or { "White" }
      local n = 0
      for _, c in ipairs(self.cells) do
        for _ = 1, Pe.Each do
          n = n + 1
          local t = self:take("ARTWORK", LAYERS.petal)
          table.insert(self.petals, {
            cell = c, texture = t, color = paint(t, Pe, "BLEND", names[(n - 1) % #names + 1]),
            x = c.x0 + (c.x1 - c.x0) * brush.Random(), y = c.y0 + (c.y1 - c.y0) * brush.Random(),
            born = c.start + brush.SHED * Ce.Crumble * brush.Random(), size = between(Pe.Size) * self.s,
            phase = 2 * math.pi * brush.Random(), turn = brush.Random() < 0.5 and -1 or 1,
          })
        end
      end
    end
  end
  if Gu ~= nil then
    local names = Gu.Colors or { "White" }
    for i = 1, Gu.Count do
      local t = self:take("ARTWORK", LAYERS.gust)
      table.insert(self.gusts, {
        texture = t, color = paint(t, Gu, "ADD", names[(i - 1) % #names + 1]),
        x = self.bodyLeft + self.w * brush.Random(), y = self.bottom + self.h * brush.Random(),
        born = between(Gu.Born), size = between(Gu.Size) * self.s,
      })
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

-- tiledBox draws a texture over a rectangle of the body, its art tiling the body from the panel's fill's corner (u and
-- v straight from art, never reordered: a mirrored panel's art then reads the right way round).
function runProto:tiledBox(t, x0, x1, y0, y1, tile)
  local u0, v0 = self:art(x0, y1, tile)
  local u1, v1 = self:art(x1, y0, tile)
  self:box(t, x0, x1, y0, y1, u0, u1, v0, v1)
end

-- turned draws a texture w x h about x, y, turned by angle (radians, counterclockwise), its art from u0 to u1 across.
function runProto:turned(t, x, y, w, h, angle, u0, u1)
  local c, s = math.cos(angle), math.sin(angle)
  local function at(dx, dy, u, v)
    return { x = x + dx * c - dy * s, y = y + dx * s + dy * c, u = u, v = v }
  end
  self:quad(t, at(-w / 2, h / 2, u0 or 0, 0), at(-w / 2, -h / 2, u0 or 0, 1), at(w / 2, h / 2, u1 or 1, 0),
    at(w / 2, -h / 2, u1 or 1, 1))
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

function runProto:drawOpen(t)
  local O, s = self.timing, self.s
  local away = O.Away and 1 - smoothstep(O.Away[1], O.Away[2], t) or 1
  local Pa, Ro, In, Se = O.Paper, O.Rollers, O.Ink, O.Seal
  if Pa ~= nil then
    -- The rollers' middles, from either side of the body's middle out to its sides.
    local rw = Ro and math.min(Ro.Width * s, self.w / 4) or 0
    local e = smoothstep(Pa.Unroll[1], Pa.Unroll[2], t)
    local xi = lerp(self.cx - rw / 2, self.bodyLeft + rw / 2, e)
    local xo = lerp(self.cx + rw / 2, self.right - rw / 2, e)
    -- Faded in over the first fifth of Unroll (the pop-in the bug review's continuity check found).
    local shown = smoothstep(Pa.Unroll[1], Pa.Unroll[1] + 0.2 * span(Pa.Unroll), t) * away
    local on = t > Pa.Unroll[1] - EPS and shown > 0
    if on and xo - xi >= 0.5 then
      self:tiledBox(self.paper, xi, xo, self.bottom, self.bodyTop, Pa.Tile and Pa.Tile * s)
      tint(self.paper, self.paperColor, shown)
    else
      self.paper:Hide()
    end
    if Ro ~= nil then
      -- Found by the bug review: the width (already scaled) was scaled again as the height when CapHeight was left out.
      local capH = Ro.Cap and math.min(Ro.CapHeight and Ro.CapHeight * s or rw, self.h / 4) or 0
      -- The foot's own art is drawn for the foot; without it the top's is turned over.
      local footV0, footV1 = Ro.Foot and 0 or 1, Ro.Foot and 1 or 0
      local tile = Ro.Tile and Ro.Tile * s
      for k, roller in ipairs(self.rollers) do
        local x = k == 1 and xi or xo
        if on then
          self:box(roller, x - rw / 2, x + rw / 2, self.bottom, self.bodyTop, 0, 1, 0, tile and self.h / tile or 1)
          tint(roller, self.rollerColor, shown)
        else
          roller:Hide()
        end
        local top, foot = self.caps[2 * k - 1], self.caps[2 * k]
        if top then
          if on then
            self:box(top, x - rw / 2, x + rw / 2, self.bodyTop - capH, self.bodyTop, 0, 1, 0, 1)
            self:box(foot, x - rw / 2, x + rw / 2, self.bottom, self.bottom + capH, 0, 1, footV0, footV1)
            tint(top, self.rollerColor, shown)
            tint(foot, self.rollerColor, shown)
          else
            top:Hide()
            foot:Hide()
          end
        end
      end
    end
  end
  if In ~= nil then
    local R = In.Rows
    local rowH = self.h / R
    local step = R > 1 and (span(In.Paint) - In.Each) / (R - 1) or 0
    local tipSize = In.Tip ~= nil and math.min((In.TipSize or rowH / s) * s, self.w / 2, self.h / 2) or 0
    for _, row in ipairs(self.rows) do
      local start = In.Paint[1] + (row.k - 1) * step
      local p = smoothstep(start, start + In.Each, t)
      local fromInner = row.k % 2 == 1
      local y1 = self.bodyTop - (row.k - 1) * rowH
      local y0 = y1 - rowH
      local head = fromInner and self.bodyLeft + self.w * p or self.right - self.w * p
      local x0, x1 = fromInner and self.bodyLeft or head, fromInner and head or self.right
      if p <= 0 or x1 - x0 < 0.5 or away <= 0 then
        row.texture:Hide()
      else
        self:tiledBox(row.texture, x0, x1, y0, y1, In.Tile and In.Tile * s)
        tint(row.texture, self.inkColor, away)
      end
      if row.edge then
        -- Dry bristles past the row each way, cut at the body; their art laid along the stroke from its start.
        local spread = (In.Spread or 0) * rowH
        local tall = rowH + 2 * spread
        local e0, e1 = math.max(self.bottom, y0 - spread), math.min(self.bodyTop, y1 + spread)
        local along = (x1 - x0) / ((In.EdgeTile or rowH / s) * s)
        -- Needed only until the next row is painted over where they reach (the last row's until the scroll fades).
        local nextStart = start + step
        local keep = row.k < R and 1 - smoothstep(nextStart, nextStart + In.Each, t) or 1
        if p <= 0 or x1 - x0 < 0.5 or away <= 0 or keep <= 0 or e1 - e0 < 0.5 then
          row.edge:Hide()
        else
          self:box(row.edge, x0, x1, e0, e1, fromInner and 0 or along, fromInner and along or 0,
            (y1 + spread - e1) / tall, (y1 + spread - e0) / tall)
          tint(row.edge, row.edgeColor, away * keep)
        end
      end
      if row.tip then
        if p <= 0 or p >= 1 or away <= 0 then
          row.tip:Hide()
        else
          -- The tip's art drawn for a stroke toward the outer side; turned for one coming back.
          local x = clamp(head, self.bodyLeft + tipSize / 2, self.right - tipSize / 2)
          local y = clamp((y0 + y1) / 2, self.bottom + tipSize / 2, self.bodyTop - tipSize / 2)
          self:box(row.tip, x - tipSize / 2, x + tipSize / 2, y - tipSize / 2, y + tipSize / 2, fromInner and 0 or 1,
            fromInner and 1 or 0)
          -- Faded in and out at the stroke's ends (found by the bug review: it blinked on and off at full strength).
          tint(row.tip, row.tipColor, smoothstep(0, 0.25, p) * (1 - smoothstep(0.75, 1, p)) * away)
        end
      end
    end
  end
  if Se ~= nil then
    if t <= Se.Time[1] or away <= 0 then
      self.seal:Hide()
    else
      local f = smoothstep(Se.Time[1], Se.Time[2], t)
      local size = math.min(Se.Size * s, self.w / 3, self.h / 3)
      local inset = (Se.Inset or 0) * s
      local x = clamp(self.right - inset - size / 2, self.bodyLeft + size * 0.75, self.right - size * 0.75)
      local y = clamp(self.bottom + inset + size / 2, self.bottom + size * 0.75, self.bodyTop - size * 0.75)
      local now = size * (1.5 - 0.5 * f)
      self:box(self.seal, x - now / 2, x + now / 2, y - now / 2, y + now / 2)
      tint(self.seal, self.sealColor, smoothstep(Se.Time[1], Se.Time[1] + 0.4 * span(Se.Time), t) * away)
    end
  end
end

-- reachOf returns how strongly something at x, half its size half, shows past the body's inner side (unmirrored: its
-- left): fully while its leading edge is in the body, fading over the reach, nothing once that edge has passed it.
function runProto:reachOf(reach, x, half)
  local edge = self.bodyLeft - reach
  local lead = x - half
  if lead >= self.bodyLeft or reach <= 0 then
    return lead >= self.bodyLeft - EPS and 1 or 0
  end
  -- By its leading edge, so it has faded to nothing as it is hidden (found by the bug review: measured by its middle, it
  -- blinked out at a fifth of its strength).
  return clamp((lead - edge) / reach, 0, 1)
end

function runProto:drawClose(t)
  local C, s = self.timing, self.s
  local strength = self.strength
  local Ce, Pe, Gu = C.Cells, C.Petals, C.Gusts
  if Ce ~= nil then
    local come = smoothstep(Ce.In[1], Ce.In[2], t)
    for _, c in ipairs(self.cells) do
      local f = (t - c.start) / Ce.Crumble
      if come <= 0 or t >= c.start + Ce.Crumble - EPS then
        c.texture:Hide()
      else
        f = clamp(f, 0, 1)
        local k = 1 - brush.SHRINK * f
        local angle = c.sign * math.rad(Ce.Turn or 0) * f
        local hw, hh = (c.x1 - c.x0) * k / 2, (c.y1 - c.y0) * k / 2
        local cs, sn = math.cos(angle), math.sin(angle)
        -- Kept in by its turned extent; unturned it moves nothing.
        local ex, ey = hw * math.abs(cs) + hh * math.abs(sn), hw * math.abs(sn) + hh * math.abs(cs)
        -- And no larger, turned, than the body (one cell to the body); at rest it already fits.
        local fit = math.min(1, (self.w / 2) / ex, (self.h / 2) / ey)
        hw, hh, ex, ey = hw * fit, hh * fit, ex * fit, ey * fit
        local x = clamp(c.cx, self.bodyLeft + ex, math.max(self.bodyLeft + ex, self.right - ex))
        local y = clamp(c.cy, self.bottom + ey, math.max(self.bottom + ey, self.bodyTop - ey))
        local function at(dx, dy, uv)
          return { x = x + dx * cs - dy * sn, y = y + dx * sn + dy * cs, u = uv.u, v = uv.v }
        end
        self:quad(c.texture, at(-hw, hh, c.uv[1]), at(-hw, -hh, c.uv[2]), at(hw, hh, c.uv[3]), at(hw, -hh, c.uv[4]))
        tint(c.texture, self.cellColor, come * (1 - f) * (1 - f) * strength)
      end
    end
    if Pe ~= nil then
      local reach = (Pe.Reach or 0) * s
      local sway = Pe.Sway or { 0, 0 }
      for _, p in ipairs(self.petals) do
        local age = t - p.born
        local half = p.size * math.sqrt(2) / 2
        if age < 0 or age >= Pe.Life - EPS then
          p.texture:Hide()
        else
          local x = p.x - (Pe.Drift or 0) * s * age + sway[1] * s * math.sin(2 * math.pi * sway[2] * age + p.phase)
          local y = clamp(p.y - (Pe.Fall or 0) * s * age, self.bottom + half, self.bodyTop - half)
          x = math.min(x, self.right - half)
          local shows = self:reachOf(reach, x, half)
          if shows <= 0 then
            p.texture:Hide()
          else
            -- Tumbling: turning at Spin, flipping as it goes (its width the cosine of its flip, never under a quarter).
            local flip = 0.25 + 0.75 * math.abs(math.cos(math.pi * 1.3 * age + p.phase))
            self:turned(p.texture, x, y, p.size * flip, p.size, p.turn * math.rad(Pe.Spin or 0) * age + p.phase)
            local life = age / Pe.Life
            tint(p.texture, p.color, smoothstep(0, 0.1, life) * (1 - smoothstep(0.6, 1, life)) * shows * strength)
          end
        end
      end
    end
  end
  if Gu ~= nil then
    local reach = (Gu.Reach or 0) * s
    for _, g in ipairs(self.gusts) do
      local age = t - g.born
      local long = math.min(g.size * (Gu.Stretch or 1), self.w)
      if age < 0 or age >= Gu.Life - EPS then
        g.texture:Hide()
      else
        local x = math.min(g.x - (Gu.Drift or 0) * s * age, self.right - long / 2)
        local y = clamp(g.y, self.bottom + g.size / 2, self.bodyTop - g.size / 2)
        local shows = self:reachOf(reach, x, long / 2)
        if shows <= 0 then
          g.texture:Hide()
        else
          self:box(g.texture, x - long / 2, x + long / 2, y - g.size / 2, y + g.size / 2)
          tint(g.texture, g.color, math.sin(math.pi * age / Gu.Life) * shows * strength)
        end
      end
    end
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
  brush.living[self] = true
  local driver = brush:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      brush:Step(elapsed)
    end)
  end
end

function brush:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

brush.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = brush.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function brush:Step(elapsed)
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
  brush.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(brush.pool, t)
  end
  self.paper, self.seal = nil, nil
  self.rollers, self.caps, self.rows, self.cells, self.petals, self.gusts, self.taken = {}, {}, {}, {}, {}, {}, {}
end

brush:Init()
