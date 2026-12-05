local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no howl then, and HeraldHooks, finding no engine, leaves every panel alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Howl opens a Next panel out of the fog under a full moon and closes it torn to shreds by a worgen's claws
-- (Panel.Howl; the Races - Worgen theme; asked: "maybe open is fog rolling in and parting under a full moon, and close is
-- giant claw marks raking across the window and tearing it to shreds? be super creative here. go nuts."). The sibling of
-- Herald.lua, Forge.lua, Bloom.lua, Gizmo.lua and Prism.lua: the same contract, driven by HeraldHooks, the same means
-- (pooled 1 x 1 quads on its own layer over every panel, their corners moved with SetVertexOffset; a triangle is a quad
-- with its fourth corner on its third, as BetterBags' NextShatter draws its shards).
--
-- Opening (Unfold): a full moon (Moon) comes out Down below the body's top and rises Lift as its light comes up; fog
-- (Fog: Count puffs laid over the body) rolls in over it from beyond the nearer side over Roll; a pair of eyes (Eyes)
-- glints in it; then the fog parts from the middle out over Part (Stagger: the nearer the middle the sooner), each puff
-- pushed Spread away from the middle, growing and thinning away, as a shaft of moonlight (Beam) falls from the moon
-- through it and the panel shows over its Reveal. The rest lingers on the layer's driver.
--
-- Closing (Raise): a pair of eyes opens over the panel; claws rake across it (Rakes: each a stroke At, over Time, along
-- Angle, Shift from the body's middle; Claws: Count marks Gap apart, each drawn in from where its claw strikes across the
-- body and Reach past it, Stagger after the last), the marks fading over Linger. The body is cut along the first rake's
-- lines into shreds (Shreds: strips Gap wide, cut across every Length or so, raggedly by Jitter) of its own art; they
-- come up over In as the panel fades (Vanish) and hides (Hide). Then, alone on the driver, each is torn away from the
-- marks (Push), falls (Gravity), turns (Spin) and fades, Stagger apart, gone by the end of Fall.
--
-- A run keeps the theme's spec, its art and its colors as it began. A panel on the left of the screen draws everything
-- mirrored about the middle of its body.
local howl = {}
ns.Howl = howl
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, howl)

howl.Random = math.random
howl.BUDGET = 0.95

howl.KEYS = { Open = true, Close = true }
howl.OPEN_KEYS = { Reveal = true, Fog = true, Moon = true, Beam = true, Eyes = true }
howl.FOG_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true, Roll = true,
  Part = true, Reach = true, Spread = true, Stagger = true, Spin = true, Grow = true }
howl.MOON_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Down = true, Lift = true,
  Light = true }
howl.BEAM_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Width = true, Light = true }
howl.EYES_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Gap = true, Down = true,
  Light = true }
howl.CLOSE_KEYS = { Hide = true, Vanish = true, Eyes = true, Claws = true, Rakes = true, Shreds = true }
howl.CLAWS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Gap = true, Width = true,
  Reach = true, Stagger = true, Linger = true }
howl.RAKE_KEYS = { At = true, Time = true, Angle = true, Shift = true }
howl.SHREDS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Length = true, Jitter = true,
  Tile = true, In = true, Fall = true, Push = true, Gravity = true, Spin = true, Stagger = true }

local N, SIZE, WINDOW, NAMES, ENVELOPE = "number", "size", "window", "names", "envelope"
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Fog = "Open.Fog", Moon = "Open.Moon", Beam = "Open.Beam", Eyes = "Open.Eyes" },
    kinds = { Reveal = WINDOW } },
  ["Open.Fog"] = { keys = "FOG_KEYS", kinds = { Colors = NAMES, Alpha = N, Count = N, Size = SIZE, Roll = WINDOW,
    Part = WINDOW, Reach = N, Spread = N, Stagger = N, Spin = N, Grow = N } },
  ["Open.Moon"] = { keys = "MOON_KEYS", kinds = { Alpha = N, Size = N, Down = N, Lift = N, Light = ENVELOPE } },
  ["Open.Beam"] = { keys = "BEAM_KEYS", kinds = { Alpha = N, Width = N, Light = ENVELOPE } },
  ["Open.Eyes"] = { keys = "EYES_KEYS", kinds = { Alpha = N, Size = N, Gap = N, Down = N, Light = ENVELOPE } },
  Close = { keys = "CLOSE_KEYS", parts = { Eyes = "Close.Eyes", Claws = "Close.Claws", Shreds = "Close.Shreds" },
    kinds = { Hide = N, Vanish = WINDOW } },
  ["Close.Eyes"] = { keys = "EYES_KEYS", kinds = { Alpha = N, Size = N, Gap = N, Down = N, Light = ENVELOPE } },
  ["Close.Claws"] = { keys = "CLAWS_KEYS", kinds = { Alpha = N, Count = N, Gap = N, Width = N, Reach = N, Stagger = N,
    Linger = WINDOW } },
  ["Close.Shreds"] = { keys = "SHREDS_KEYS", kinds = { Alpha = N, Length = N, Jitter = N, Tile = N, In = WINDOW,
    Fall = WINDOW, Push = N, Gravity = N, Spin = N, Stagger = N } },
}

local NEEDS = {
  { "Open.Reveal", WINDOW },
  { "Open.Fog.Texture", "texture" }, { "Open.Moon.Texture", "texture" }, { "Open.Beam.Texture", "texture" },
  { "Open.Eyes.Texture", "texture" }, { "Close.Eyes.Texture", "texture" }, { "Close.Claws.Texture", "texture" },
  { "Close.Shreds.Texture", "texture" },
  { "Open.Fog.Count", "whole" }, { "Open.Fog.Size", SIZE }, { "Open.Fog.Roll", WINDOW }, { "Open.Fog.Part", WINDOW },
  { "Open.Fog.Stagger", "nonnegative?" },
  { "Open.Moon.Size", "positive" }, { "Open.Moon.Light", ENVELOPE },
  { "Open.Beam.Width", "positive" }, { "Open.Beam.Light", ENVELOPE },
  { "Open.Eyes.Size", "positive" }, { "Open.Eyes.Light", ENVELOPE },
  { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW },
  { "Close.Eyes.Size", "positive" }, { "Close.Eyes.Light", ENVELOPE },
  { "Close.Claws.Count", "whole" }, { "Close.Claws.Gap", "positive" }, { "Close.Claws.Width", "positive" },
  { "Close.Claws.Linger", WINDOW }, { "Close.Claws.Stagger", "nonnegative?" },
  { "Close.Shreds.Length", "positive" }, { "Close.Shreds.Jitter", "jitter" }, { "Close.Shreds.Tile", "positive?" },
  { "Close.Shreds.In", WINDOW }, { "Close.Shreds.Fall", WINDOW }, { "Close.Shreds.Stagger", "nonnegative?" },
}

local MESSAGES = {
  [N] = "a number",
  [SIZE] = "two numbers more than nothing, the first no larger",
  [WINDOW] = "two numbers, the first earlier",
  [NAMES] = "palette names",
  [ENVELOPE] = "four times in order, rising and falling over time",
  whole = "a whole number more than nothing",
  positive = "more than nothing",
  ["positive?"] = "more than nothing",
  ["nonnegative"] = "no less than nothing",
  ["nonnegative?"] = "no less than nothing",
  jitter = "from 0 to under 0.45 of a length",
  texture = "a texture",
}

-- A cut's ends move at most this share of a Length along it: further, and two cuts of a strip could cross.
local MAX_JITTER = 0.45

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
  elseif kind == "jitter" then
    return v == nil or (type(v) == "number" and v >= 0 and v < MAX_JITTER)
  elseif kind == "texture" then
    -- A Textures name or a file by path or ID (found by the bug review: a part with none drew nothing, silently).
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

-- Check returns what a Panel.Howl gets wrong, each as "Panel.Howl.<path>: problem" (unknown keys, non-tables, kinds,
-- what a run needs, the rakes, what each part hangs on, the open's Reveal by BUDGET, the panel faded out by Hide, each
-- stagger shorter than its time); empty for one with nothing wrong. Bad data is refused here rather than drawn some way:
-- the hooks turn themselves off for the session on any failure in a run. BetterBags' own Check walks Texture and Color
-- names, not the Colors lists: tools/spec/howl_spec.lua resolves every shipped theme's.
---@param spec table
---@return string[]
function howl:Check(spec)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Howl." .. path .. ": " .. text)
    named[path] = true
  end
  local function rakes(list)
    if type(list) ~= "table" or #list == 0 then
      problem("Close.Rakes", "a list of rakes")
      return
    end
    for i, rake in ipairs(list) do
      local here = "Close.Rakes." .. i
      if type(rake) ~= "table" then
        problem(here, "a table")
      else
        for k in pairs(rake) do
          if not self.RAKE_KEYS[k] then
            problem(here .. "." .. tostring(k), "no such part")
          end
        end
        if not fits("nonnegative", rake.At) then problem(here .. ".At", MESSAGES.nonnegative) end
        if not fits("positive", rake.Time) then problem(here .. ".Time", MESSAGES.positive) end
        if not fits(N, rake.Angle) then problem(here .. ".Angle", MESSAGES[N]) end
        if rake.Shift ~= nil and not fits(N, rake.Shift) then problem(here .. ".Shift", MESSAGES[N]) end
      end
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
      elseif path == "Close" and k == "Rakes" then
        rakes(v)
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
    return { "Panel.Howl: a table" }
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
  local O = type(spec.Open) == "table" and spec.Open or nil
  if O and fits(WINDOW, O.Reveal) and O.Reveal[2] > self.BUDGET then
    problem("Open.Reveal", "ends by " .. self.BUDGET .. ", the second a bank waits for its panel")
  end
  if O and O.Beam ~= nil and O.Moon == nil then
    problem("Open.Beam", "needs Moon: it falls from the moon")
  end
  local F = O and type(O.Fog) == "table" and O.Fog or nil
  if F and type(F.Stagger) == "number" and F.Stagger >= 0 and fits(WINDOW, F.Roll) and fits(WINDOW, F.Part)
    and (F.Stagger >= span(F.Roll) or F.Stagger >= span(F.Part)) then
    problem("Open.Fog.Stagger", "shorter than Roll and Part: each puff needs time of its own")
  end
  local C = type(spec.Close) == "table" and spec.Close or nil
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide then
    problem("Close.Vanish", "ends by Hide")
  end
  if C and C.Claws ~= nil and C.Rakes == nil then
    problem("Close.Claws", "needs Rakes: the strokes its marks are drawn along")
  end
  if C and C.Rakes ~= nil and C.Claws == nil then
    problem("Close.Rakes", "needs Claws: the marks drawn along them")
  end
  if C and C.Shreds ~= nil and (C.Claws == nil or C.Rakes == nil) then
    problem("Close.Shreds", "needs Claws and Rakes: it tears along the first rake's marks")
  end
  local S = C and type(C.Shreds) == "table" and C.Shreds or nil
  -- The shreds cover the panel before it starts to fade and are all there by the time it hides, and none falls before
  -- they are (found by the bug review: otherwise the bag blinks out, or fades with nothing over it, or tears while it
  -- still shows).
  if S and fits(WINDOW, S.In) and fits(WINDOW, C.Vanish) and type(C.Hide) == "number"
    and (S.In[1] > C.Vanish[1] or S.In[2] > C.Hide) then
    problem("Close.Shreds.In", "from no later than Vanish's start to no later than Hide")
  end
  if S and fits(WINDOW, S.In) and fits(WINDOW, S.Fall) and S.Fall[1] < S.In[2] then
    problem("Close.Shreds.Fall", "from no earlier than In's end")
  end
  if S and type(S.Stagger) == "number" and S.Stagger >= 0 and fits(WINDOW, S.Fall) and S.Stagger >= span(S.Fall) then
    problem("Close.Shreds.Stagger", "shorter than Fall: each shred needs time of its own to fall")
  end
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4
-- How much of its roll a puff takes to come up to its strength.
local FOG_IN = 0.4
-- How much of Fall the shreds fade over at its end.
local FADE = 0.3
-- How far across its strip a shred is pushed at the least, as a share of Push (the rest at random).
local PUSH_LEAST = 0.6
-- How fast a shred flies along its strip at most, as a share of Push.
local ALONG = 0.3
local EPS = 1e-6

---@class NextHowlRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesHowlRun')
end

function howl:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function howl:Spec()
  return style.Theme.Panel.Howl or nil
end

function howl:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function howl:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

function howl:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function howl:OpenTime()
  return self:OpenLock()
end

function howl:CloseTime()
  return self:Spec().Close.Hide
end

local function clearOf(S, phase)
  local O = S[phase]
  local clear = 0
  local function last(at)
    clear = math.max(clear, at)
  end
  if O.Eyes ~= nil then last(O.Eyes.Light[4]) end
  if phase == "Open" then
    last(O.Reveal[2])
    if O.Fog ~= nil then last(O.Fog.Part[2]) end
    if O.Moon ~= nil then last(O.Moon.Light[4]) end
    if O.Beam ~= nil then last(O.Beam.Light[4]) end
    return clear
  end
  last(O.Hide)
  if O.Claws ~= nil then last(O.Claws.Linger[2]) end
  if O.Shreds ~= nil then last(O.Shreds.Fall[2]) end
  return clear
end

function howl:ClearTime(phase)
  return clearOf(self:Spec(), phase)
end

function howl:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(25)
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
  return range[1] + (range[2] - range[1]) * howl.Random()
end

local function smoothstep(e0, e1, x)
  local t = clamp01((x - e0) / (e1 - e0))
  return t * t * (3 - 2 * t)
end

local function outCubic(x)
  local u = 1 - x
  return 1 - u * u * u
end

local function envelope(L, t)
  return smoothstep(L[1], L[2], t) * (1 - smoothstep(L[3], L[4], t))
end

local function take(drawLayer, sublevel)
  local t = table.remove(howl.pool)
  if t == nil then
    local layer = howl:Layer()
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
local function paint(t, spec, blend, colorName)
  local wrap = spec.Tile and "REPEAT" or "CLAMP"
  t:SetTexture(style:TexturePath(spec.Texture), wrap, wrap)
  t:SetBlendMode(spec.BlendMode or blend)
  return { style:RGBA(colorName or spec.Color or "White", spec.Alpha) }
end

local function tint(t, c, strength)
  t:SetVertexColor(c[1], c[2], c[3], c[4] * strength)
end

function howl:Begin(panel, phase)
  local S = self:Spec()
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, clear = clearOf(S, phase), elapsed = 0,
    fog = {}, eyes = {}, claws = {}, shreds = {}, taken = {},
    -- The panel's strength as it begins: a panel closed part shown is torn at that strength (found by the bug review:
    -- its shreds came up solid over a faint bag).
    strength = panel.frame and panel.frame:GetAlpha() or 1,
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

function runProto:beginEyes(E)
  if E == nil then
    return
  end
  for i = 1, 2 do
    local t = self:take("OVERLAY", 1)
    self.eyesColor = paint(t, E, "ADD")
    self.eyes[i] = t
  end
end

function runProto:beginOpen()
  local O, s = self.timing, self.s
  local M = O.Moon
  if M ~= nil then
    self.moon = self:take("BACKGROUND", 0)
    self.moonColor = paint(self.moon, M, "BLEND")
  end
  if O.Beam ~= nil then
    self.beam = self:take("BACKGROUND", 1)
    self.beamColor = paint(self.beam, O.Beam, "ADD")
  end
  local F = O.Fog
  if F ~= nil then
    -- A jittered grid of places, about as many across as down for the body's shape, so the fog covers all of it.
    local cols = math.max(1, math.floor(math.sqrt(F.Count * self.w / self.h) + 0.5))
    local rows = math.ceil(F.Count / cols)
    local names = F.Colors or { "White" }
    local stagger = F.Stagger or 0
    local reach = (F.Reach or 0) * s
    for i = 1, F.Count do
      local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
      local x = self.bodyLeft + (col + howl.Random()) * self.w / cols
      local y = self.bodyTop - (row + howl.Random()) * self.h / rows
      local t = self:take("ARTWORK", 0)
      table.insert(self.fog, {
        texture = t, color = paint(t, F, "BLEND", names[(i - 1) % #names + 1]), x = x, y = y,
        size = between(F.Size) * s, from = x < self.cx and self.bodyLeft - reach or self.bodyLeft + self.w + reach,
        born = F.Roll[1] + howl.Random() * stagger, angle = howl.Random() * 2 * math.pi,
        way = howl.Random() < 0.5 and -1 or 1,
        -- The nearer the middle, the sooner it parts.
        part = F.Part[1] + stagger * math.abs(x - self.cx) / (self.w / 2),
      })
    end
  end
  self:beginEyes(O.Eyes)
end

-- line returns where a line through the body's middle, q across from it, along (dx, dy), runs into and out of the body:
-- the two values of its length from the point q across, or nothing when it misses the body.
function runProto:line(q, dx, dy)
  local px, py = self.cx - dy * q, self.cy + dx * q
  local lo, hi = -math.huge, math.huge
  local function slab(p, d, a, b)
    if math.abs(d) < EPS then
      if p < a or p > b then
        lo, hi = 1, 0
      end
      return
    end
    local t1, t2 = (a - p) / d, (b - p) / d
    lo, hi = math.max(lo, math.min(t1, t2)), math.min(hi, math.max(t1, t2))
  end
  slab(px, dx, self.bodyLeft, self.bodyLeft + self.w)
  slab(py, dy, self.bodyTop - self.h, self.bodyTop)
  if lo >= hi then
    return nil
  end
  return px, py, lo, hi
end

-- clip cuts a polygon (a list of { x, y }) to the body's rect (Sutherland-Hodgman, an edge at a time).
function runProto:clip(poly)
  local l, r, b, t = self.bodyLeft, self.bodyLeft + self.w, self.bodyTop - self.h, self.bodyTop
  local function edge(input, inside, cross)
    local out = {}
    for i = 1, #input do
      local p, q = input[i], input[i % #input + 1]
      local pin, qin = inside(p), inside(q)
      if pin then
        table.insert(out, p)
      end
      if pin ~= qin then
        table.insert(out, cross(p, q))
      end
    end
    return out
  end
  local function atX(x)
    return function(p, q)
      local k = (x - p.x) / (q.x - p.x)
      return { x = x, y = p.y + (q.y - p.y) * k }
    end
  end
  local function atY(y)
    return function(p, q)
      local k = (y - p.y) / (q.y - p.y)
      return { x = p.x + (q.x - p.x) * k, y = y }
    end
  end
  poly = edge(poly, function(p) return p.x >= l end, atX(l))
  poly = edge(poly, function(p) return p.x <= r end, atX(r))
  poly = edge(poly, function(p) return p.y >= b end, atY(b))
  poly = edge(poly, function(p) return p.y <= t end, atY(t))
  -- Drop corners on the one kept before (where a cut meets an edge of the body at a corner of it), the last against
  -- the first too: no piece is drawn with a triangle of no size.
  local out = {}
  local function same(p, q)
    return math.abs(p.x - q.x) <= EPS and math.abs(p.y - q.y) <= EPS
  end
  for _, p in ipairs(poly) do
    if #out == 0 or not same(p, out[#out]) then
      table.insert(out, p)
    end
  end
  while #out > 1 and same(out[1], out[#out]) do
    table.remove(out)
  end
  return out
end

local function area(poly)
  local a = 0
  for i = 1, #poly do
    local p, q = poly[i], poly[i % #poly + 1]
    a = a + p.x * q.y - q.x * p.y
  end
  return a / 2
end

function runProto:beginClose()
  local C, s = self.timing, self.s
  self:beginEyes(C.Eyes)
  local Cl, rakes = C.Claws, C.Rakes
  if Cl ~= nil and rakes ~= nil then
    local reach = (Cl.Reach or 0) * s
    for r, rake in ipairs(rakes) do
      local th = math.rad(rake.Angle)
      local dx, dy = math.cos(th), math.sin(th)
      for k = 1, Cl.Count do
        local q = ((rake.Shift or 0) + (k - (Cl.Count + 1) / 2) * Cl.Gap) * s
        local px, py, lo, hi = self:line(q, dx, dy)
        if px ~= nil then
          local t = self:take("OVERLAY", 2)
          table.insert(self.claws, {
            texture = t, color = paint(t, Cl, "ADD"), rake = r, claw = k, angle = th,
            ax = px + dx * (lo - reach), ay = py + dy * (lo - reach), bx = px + dx * (hi + reach), by = py + dy * (hi + reach),
            at = rake.At + (k - 1) * (Cl.Stagger or 0), time = rake.Time,
          })
        end
      end
    end
  end
  local Sh = C.Shreds
  if Sh ~= nil then
    self:beginShreds(Sh, Cl, rakes[1])
  end
end

-- beginShreds cuts the body into strips between the first rake's lines (Gap apart, its marks on them), each cut across
-- every Length or so from a place of its own, each cut's two ends moved up to Jitter of a Length along the strip: ragged
-- pieces, each a convex polygon cut to the body, tiling it exactly.
function runProto:beginShreds(Sh, Cl, rake)
  local s = self.s
  local th = math.rad(rake.Angle)
  local dx, dy = math.cos(th), math.sin(th)
  local nx, ny = -dy, dx
  local gap, shift = Cl.Gap * s, (rake.Shift or 0) * s
  local half = (Cl.Count + 1) / 2
  local length = Sh.Length * s
  local jitter = (Sh.Jitter or 0) * length
  local tile = Sh.Tile and Sh.Tile * s
  local qmin, qmax, pmin, pmax = math.huge, -math.huge, math.huge, -math.huge
  for _, c in ipairs({ { -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 1 } }) do
    local x, y = c[1] * self.w / 2, c[2] * self.h / 2
    qmin, qmax = math.min(qmin, x * nx + y * ny), math.max(qmax, x * nx + y * ny)
    pmin, pmax = math.min(pmin, x * dx + y * dy), math.max(pmax, x * dx + y * dy)
  end
  local function at(p, q)
    local x, y = self.cx + dx * p + nx * q, self.cy + dy * p + ny * q
    return { x = x, y = y }
  end
  local function shake()
    return (2 * howl.Random() - 1) * jitter
  end
  for j = math.floor((qmin - shift) / gap + half), math.ceil((qmax - shift) / gap + half) - 1 do
    local q0 = shift + (j - half) * gap
    local q1 = q0 + gap
    -- The cuts across, from a Length or more before the body to one past it (no jitter brings either into it).
    local cuts = {}
    local p = pmin - length * (1 + howl.Random())
    while p <= pmax + 2 * length do
      table.insert(cuts, { p + shake(), p + shake() })
      p = p + length
    end
    for m = 1, #cuts - 1 do
      local poly = self:clip({ at(cuts[m][1], q0), at(cuts[m + 1][1], q0), at(cuts[m + 1][2], q1), at(cuts[m][2], q1) })
      if #poly >= 3 and math.abs(area(poly)) > EPS then
        if area(poly) < 0 then
          local flipped = {}
          for i = #poly, 1, -1 do table.insert(flipped, poly[i]) end
          poly = flipped
        end
        self:shred(Sh, poly, j, tile, shift, nx, ny, dx, dy)
      end
    end
  end
end

-- shred readies a piece: its art's coordinates at each corner, its textures (a quad, or triangles from its first
-- corner), its middle, and how it flies: pushed away from the tear's middle line (shift across from the body's middle),
-- along it a little, turning.
function runProto:shred(Sh, poly, strip, tile, shift, nx, ny, dx, dy)
  local s = self.s
  local cx, cy = 0, 0
  for _, p in ipairs(poly) do
    -- From where the panel's own fill starts on the screen (its FillRect: past a docked body's edge), else the body's
    -- top left, as drawn, so a mirrored panel's art is not flipped (found by the bug review) and the shreds take over
    -- from the fill seamlessly.
    local fl, ft = self.fillLeft or self.bodyLeft, self.fillTop or self.bodyTop
    local fromLeft = (self.mirrored and 2 * self.axis - p.x or p.x) - fl
    p.u = fromLeft / (tile or self.w)
    p.v = (ft - p.y) / (tile or self.h)
    cx, cy = cx + p.x / #poly, cy + p.y / #poly
  end
  local textures = {}
  for _ = 1, #poly == 4 and 1 or #poly - 2 do
    local t = self:take("ARTWORK", 0)
    table.insert(textures, t)
  end
  local color
  for _, t in ipairs(textures) do
    color = paint(t, Sh, "BLEND")
  end
  local push = (Sh.Push or 0) * s
  local out = (cx - self.cx) * nx + (cy - self.cy) * ny >= shift and 1 or -1
  local across = push * (PUSH_LEAST + (1 - PUSH_LEAST) * howl.Random()) * out
  local along = push * ALONG * (2 * howl.Random() - 1)
  table.insert(self.shreds, {
    poly = poly, textures = textures, color = color, strip = strip, cx = cx, cy = cy,
    vx = nx * across + dx * along, vy = ny * across + dy * along,
    w = math.rad(Sh.Spin or 0) * (2 * howl.Random() - 1),
    start = Sh.Fall[1] + howl.Random() * (Sh.Stagger or 0),
  })
end

-- tri draws a texture as a triangle of { x, y, u, v } corners (its fourth corner on its third), mirrored about the
-- body's middle for a panel on the left of the screen, its corners in the order the client draws (a triangle the other
-- way round has two swapped).
function runProto:tri(t, a, b, c)
  if self.mirrored then
    local m = 2 * self.axis
    a = { x = m - a.x, y = a.y, u = a.u, v = a.v }
    b = { x = m - b.x, y = b.y, u = b.u, v = b.v }
    c = { x = m - c.x, y = c.y, u = c.u, v = c.v }
  end
  if (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x) < 0 then
    b, c = c, b
  end
  t:SetVertexOffset(UL, a.x, a.y - 1)
  t:SetVertexOffset(LL, b.x, b.y)
  t:SetVertexOffset(UR, c.x - 1, c.y - 1)
  t:SetVertexOffset(LR, c.x - 1, c.y)
  t:SetTexCoord(a.u, a.v, b.u, b.v, c.u, c.v, c.u, c.v)
  t:Show()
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
  if (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x) < 0 then
    a, b, c, d = c, d, a, b
  end
  t:SetVertexOffset(UL, a.x, a.y - 1)
  t:SetVertexOffset(LL, b.x, b.y)
  t:SetVertexOffset(UR, c.x - 1, c.y - 1)
  t:SetVertexOffset(LR, d.x - 1, d.y)
  t:SetTexCoord(a.u, a.v, b.u, b.v, c.u, c.v, d.u, d.v)
  t:Show()
end

-- square draws a texture as a square of its whole art, size across, about (x, y), turned by angle (radians); flip draws
-- its art the other way across.
function runProto:square(t, x, y, size, angle, flip)
  local h = size / 2
  local c, s = math.cos(angle or 0) * h, math.sin(angle or 0) * h
  local u0, u1 = flip and 1 or 0, flip and 0 or 1
  local function at(px, py, u, v)
    return { x = x + px * c - py * s, y = y + px * s + py * c, u = u, v = v }
  end
  self:quad(t, at(-1, 1, u0, 0), at(-1, -1, u0, 1), at(1, 1, u1, 0), at(1, -1, u1, 1))
end

-- spike draws a texture's art upright along an angle from (x, y): its base (v 1) there, its tip (v 0) length out.
function runProto:spike(t, x, y, angle, length, width)
  local dx, dy = math.cos(angle), math.sin(angle)
  local nx, ny = -dy * width / 2, dx * width / 2
  local tx, ty = x + dx * length, y + dy * length
  self:quad(t, { x = tx + nx, y = ty + ny, u = 0, v = 0 }, { x = x + nx, y = y + ny, u = 0, v = 1 },
    { x = tx - nx, y = ty - ny, u = 1, v = 0 }, { x = x - nx, y = y - ny, u = 1, v = 1 })
end

function runProto:Draw(t)
  local O = self.timing
  if self.phase == "Open" then
    if not self.released then
      self:drawFog(t)
    end
    return smoothstep(O.Reveal[1], O.Reveal[2], t)
  end
  if not self.released then
    self:drawClaws(t)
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

function runProto:drawEyes(E, t)
  if E == nil then
    return
  end
  local light = envelope(E.Light, t)
  for i, eye in ipairs(self.eyes) do
    if light <= 0 then
      eye:Hide()
    else
      local x = self.cx + (i == 1 and -1 or 1) * (E.Gap or 0) / 2 * self.s
      -- Down from the top, but never out of a short body (found by the bug review: a small bag 218 tall drew them 125
      -- below it, over the world).
      local size = E.Size * self.s
      local down = math.max(size / 2, math.min((E.Down or 0) * self.s, self.h - size / 2))
      self:square(eye, x, self.bodyTop - down, size, 0, i == 2)
      tint(eye, self.eyesColor, light)
    end
  end
end

function runProto:drawFog(t)
  local O, s = self.timing, self.s
  local M = O.Moon
  local mx, my
  if M ~= nil then
    local light = envelope(M.Light, t)
    mx, my = self.cx, self.bodyTop - (M.Down or 0) * s + (M.Lift or 0) * s * smoothstep(M.Light[1], M.Light[2], t)
    if light <= 0 then
      self.moon:Hide()
    else
      self:square(self.moon, mx, my, M.Size * s)
      tint(self.moon, self.moonColor, light)
    end
  end
  local Bm = O.Beam
  if Bm ~= nil and mx ~= nil then
    local light = envelope(Bm.Light, t)
    local bottom = self.bodyTop - self.h
    if light <= 0 or my - bottom < 0.5 then
      self.beam:Hide()
    else
      -- From the body's bottom up to the moon: the art's top, its brightest, at the moon.
      self:spike(self.beam, mx, bottom, math.pi / 2, my - bottom, Bm.Width * s)
      tint(self.beam, self.beamColor, light)
    end
  end
  local F = O.Fog
  if F ~= nil then
    local stagger = F.Stagger or 0
    local roll, parting = span(F.Roll) - stagger, span(F.Part) - stagger
    for _, p in ipairs(self.fog) do
      local tex = p.texture
      local x = (t - p.born) / roll
      local y = (t - p.part) / parting
      if x < 0 or y >= 1 - EPS then
        tex:Hide()
      else
        local yp = smoothstep(0, 1, y)
        local out = p.x > self.cx and 1 or (p.x < self.cx and -1 or p.way)
        local px = p.from + (p.x - p.from) * outCubic(clamp01(x)) + out * (F.Spread or 0) * s * yp
        self:square(tex, px, p.y, p.size * (1 + (F.Grow or 0) * yp), p.angle + math.rad(F.Spin or 0) * p.way * t)
        tint(tex, p.color, smoothstep(0, FOG_IN, x) * (1 - yp))
      end
    end
  end
  self:drawEyes(O.Eyes, t)
end

function runProto:drawClaws(t)
  local C, s = self.timing, self.s
  self:drawEyes(C.Eyes, t)
  local Cl = C.Claws
  if Cl ~= nil then
    local fade = 1 - smoothstep(Cl.Linger[1], Cl.Linger[2], t)
    for _, c in ipairs(self.claws) do
      local x = (t - c.at) / c.time
      local length = math.sqrt((c.bx - c.ax) ^ 2 + (c.by - c.ay) ^ 2) * outCubic(clamp01(x))
      if x < 0 or fade <= 0 or length < 0.5 then
        c.texture:Hide()
      else
        self:spike(c.texture, c.ax, c.ay, c.angle, length, Cl.Width * s)
        tint(c.texture, c.color, fade)
      end
    end
  end
  local Sh = C.Shreds
  if Sh ~= nil then
    local come = smoothstep(Sh.In[1], Sh.In[2], t)
    local fade = 1 - smoothstep(Sh.Fall[2] - FADE * span(Sh.Fall), Sh.Fall[2], t)
    local gravity = (Sh.Gravity or 0) * s
    for _, sh in ipairs(self.shreds) do
      if come <= 0 or t >= Sh.Fall[2] - EPS then
        for _, tex in ipairs(sh.textures) do tex:Hide() end
      else
        local tau = math.max(0, t - sh.start)
        local ox, oy = sh.vx * tau, sh.vy * tau - 0.5 * gravity * tau * tau
        local c, sn = math.cos(sh.w * tau), math.sin(sh.w * tau)
        local poly = {}
        for i, p in ipairs(sh.poly) do
          local rx, ry = p.x - sh.cx, p.y - sh.cy
          poly[i] = { x = sh.cx + ox + rx * c - ry * sn, y = sh.cy + oy + rx * sn + ry * c, u = p.u, v = p.v }
        end
        if #poly == 4 then
          -- Its corners run round the other way to the client's UL, LL, LR, UR.
          self:quad(sh.textures[1], poly[1], poly[2], poly[4], poly[3])
        else
          for i, tex in ipairs(sh.textures) do
            self:tri(tex, poly[1], poly[i + 1], poly[i + 2])
          end
        end
        for _, tex in ipairs(sh.textures) do
          tint(tex, sh.color, come * fade * self.strength)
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
  howl.living[self] = true
  local driver = howl:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      howl:Step(elapsed)
    end)
  end
end

function howl:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

howl.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = howl.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function howl:Step(elapsed)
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
  howl.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(howl.pool, t)
  end
  self.moon, self.beam = nil, nil
  self.fog, self.eyes, self.claws, self.shreds, self.taken = {}, {}, {}, {}, {}
end

howl:Init()
