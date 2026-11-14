local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no gizmo then, and HeraldHooks, finding no engine, leaves every panel alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Gizmo opens a Next panel assembling itself from springing gears and pistons and closes it folded up by an
-- overengineered contraption that short-circuits (Panel.Gizmo; the Races - Gnome theme; asked: "maybe open is the window
-- assembling itself from springing gears and pistons, and close is a comically overengineered contraption folding it up
-- until it short-circuits and sparks out with a puff of smoke? be super creative here. go nuts."). The herald's, forge's
-- and bloom's sibling (Herald.lua, Forge.lua, Bloom.lua): the same contract, driven by HeraldHooks, the same means (a
-- run's parts are pooled 1 x 1 quads on its own layer over every panel, their corners moved with SetVertexOffset).
--
-- Opening (Open, Unfold): the plate (Plates) comes in as Count bands down the body, each slid in from alternate sides
-- on a piston (Pistons), springing past its place and back (Overshoot), one after another (Stagger); gears (Gears) pop in
-- round the body's edges, springing past their size and spinning each its own way. The panel shows under the plates over
-- its Reveal as they fade, the pistons pull back and the gears fade (Away); the run lingers on the layer's driver.
--
-- Closing (Raise): the plate comes up over the panel (Plates.In) as the panel fades (Vanish) and hides (Hide). Then,
-- alone on the driver (Linger): its bands fold toward the body's middle into a bar (Fold), the outer ones first,
-- squeezed and wobbling, as gears pop in along it, spinning; at Fizzle.At it short-circuits: it shakes across, arcs
-- flicker over it (Arcs), sparks fly (Sparks), the gears are flung off tumbling (Fling), and a puff of smoke rises
-- (Smoke) as the contraption fades (Fade).
--
-- A run keeps the theme's spec, its art and its colors as it began. A panel on the left of the screen draws everything
-- mirrored about the middle of its body.
local gizmo = {}
ns.Gizmo = gizmo
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, gizmo)

gizmo.Random = math.random
gizmo.BUDGET = 0.95

gizmo.KEYS = { Open = true, Close = true }
gizmo.OPEN_KEYS = { Reveal = true, Plates = true, Pistons = true, Gears = true }
gizmo.OPEN_PLATES_KEYS = { Texture = true, Color = true, Alpha = true, Count = true, Start = true, Slide = true,
  Stagger = true, Overshoot = true, Away = true }
gizmo.PISTONS_KEYS = { Texture = true, Color = true, Alpha = true, Thickness = true, Reach = true, Length = true }
-- An opening's gears go over Away; a closing's are flung off (Fling) and fade with the contraption.
gizmo.GEARS_KEYS = { Texture = true, Alternate = true, Color = true, Alpha = true, Count = true, Size = true, Born = true,
  Pop = true, Spin = true, Away = true }
gizmo.CLOSE_GEARS_KEYS = { Texture = true, Alternate = true, Color = true, Alpha = true, Count = true, Size = true,
  Born = true, Pop = true, Spin = true, Fling = true }
gizmo.CLOSE_KEYS = { Hide = true, Vanish = true, Fade = true, Plates = true, Gears = true, Fizzle = true }
gizmo.CLOSE_PLATES_KEYS = { Texture = true, Color = true, Alpha = true, Count = true, In = true, Fold = true,
  Stagger = true, Bar = true, Squeeze = true, Wobble = true }
gizmo.FLING_KEYS = { Speed = true, Gravity = true, Spin = true }
gizmo.FIZZLE_KEYS = { At = true, Shake = true, Decay = true, Rate = true, Arcs = true, Sparks = true, Smoke = true }
gizmo.ARCS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Length = true,
  Width = true, Flicker = true, Time = true }
gizmo.SPARKS_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Speed = true,
  Life = true, Length = true, Width = true, Gravity = true, Angle = true, Spread = true }
gizmo.SMOKE_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Growth = true, Rise = true, Life = true, Spread = true }

-- Each part's keys, parts and value kinds (as Forge.lua's): "number"; "window", two numbers, the first earlier; "pair",
-- two numbers in order; "names", palette names.
local N, PAIR, WINDOW, NAMES = "number", "pair", "window", "names"
local GEAR_KINDS = { Alpha = N, Count = N, Size = PAIR, Born = WINDOW, Pop = N, Spin = N, Away = WINDOW }
local CLOSE_GEAR_KINDS = { Alpha = N, Count = N, Size = PAIR, Born = WINDOW, Pop = N, Spin = N }
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Plates = "Open.Plates", Pistons = "Open.Pistons", Gears = "Open.Gears" },
    kinds = { Reveal = WINDOW } },
  ["Open.Plates"] = { keys = "OPEN_PLATES_KEYS", kinds = { Alpha = N, Count = N, Start = N, Slide = N, Stagger = N,
    Overshoot = N, Away = WINDOW } },
  ["Open.Pistons"] = { keys = "PISTONS_KEYS", kinds = { Alpha = N, Thickness = N, Reach = N, Length = N } },
  ["Open.Gears"] = { keys = "GEARS_KEYS", kinds = GEAR_KINDS },
  Close = { keys = "CLOSE_KEYS", parts = { Plates = "Close.Plates", Gears = "Close.Gears", Fizzle = "Close.Fizzle" },
    kinds = { Hide = N, Vanish = WINDOW, Fade = WINDOW } },
  ["Close.Plates"] = { keys = "CLOSE_PLATES_KEYS", kinds = { Alpha = N, Count = N, In = WINDOW, Fold = WINDOW,
    Stagger = N, Bar = N, Squeeze = N, Wobble = N } },
  ["Close.Gears"] = { keys = "CLOSE_GEARS_KEYS", kinds = CLOSE_GEAR_KINDS, parts = { Fling = "Close.Gears.Fling" } },
  ["Close.Gears.Fling"] = { keys = "FLING_KEYS", kinds = { Speed = PAIR, Gravity = N, Spin = N } },
  ["Close.Fizzle"] = { keys = "FIZZLE_KEYS", parts = { Arcs = "Close.Fizzle.Arcs", Sparks = "Close.Fizzle.Sparks",
    Smoke = "Close.Fizzle.Smoke" }, kinds = { At = N, Shake = N, Decay = N, Rate = N } },
  ["Close.Fizzle.Arcs"] = { keys = "ARCS_KEYS", kinds = { Alpha = N, Count = N, Length = N, Width = N, Flicker = N,
    Time = N } },
  ["Close.Fizzle.Sparks"] = { keys = "SPARKS_KEYS", kinds = { Colors = NAMES, Alpha = N, Count = N, Speed = PAIR,
    Life = PAIR, Length = N, Width = N, Gravity = N, Angle = N, Spread = N } },
  ["Close.Fizzle.Smoke"] = { keys = "SMOKE_KEYS", kinds = { Alpha = N, Count = N, Size = PAIR, Growth = N, Rise = PAIR,
    Life = PAIR, Spread = N } },
}

-- What a run cannot do without, where its part is given.
local NEEDS = {
  { "Open.Reveal", WINDOW },
  { "Open.Plates.Count", "whole" }, { "Open.Plates.Slide", "positive" }, { "Open.Plates.Away", WINDOW },
  { "Open.Gears.Born", WINDOW }, { "Open.Gears.Size", PAIR }, { "Open.Gears.Pop", "positive" },
  { "Open.Gears.Away", WINDOW },
  { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW }, { "Close.Fade", WINDOW },
  { "Close.Plates.Count", "whole" }, { "Close.Plates.In", WINDOW }, { "Close.Plates.Fold", WINDOW },
  { "Close.Gears.Born", WINDOW }, { "Close.Gears.Size", PAIR }, { "Close.Gears.Pop", "positive" },
  { "Close.Gears.Fling.Speed", PAIR },
  { "Close.Fizzle.At", N }, { "Close.Fizzle.Decay", "positive?" },
  { "Close.Fizzle.Arcs.Time", "positive" },
  { "Close.Fizzle.Sparks.Speed", PAIR }, { "Close.Fizzle.Sparks.Life", PAIR },
  { "Close.Fizzle.Smoke.Size", PAIR }, { "Close.Fizzle.Smoke.Rise", PAIR }, { "Close.Fizzle.Smoke.Life", PAIR },
}

local MESSAGES = {
  [N] = "a number",
  [PAIR] = "two numbers, the first no later",
  [WINDOW] = "two numbers, the first earlier",
  [NAMES] = "palette names",
  whole = "a whole number more than nothing",
  positive = "more than nothing",
  ["positive?"] = "more than nothing",
}

local function fits(kind, v)
  local two = type(v) == "table" and type(v[1]) == "number" and type(v[2]) == "number"
  if kind == N then
    return type(v) == "number"
  elseif kind == PAIR then
    return two and v[1] <= v[2]
  elseif kind == WINDOW then
    return two and v[1] < v[2]
  elseif kind == "whole" then
    return type(v) == "number" and v >= 1 and v == math.floor(v)
  elseif kind == "positive" then
    return type(v) == "number" and v > 0
  elseif kind == "positive?" then
    return v == nil or (type(v) == "number" and v > 0)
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

-- Check returns what a Panel.Gizmo gets wrong, each as "Panel.Gizmo.<path>: problem" (a key no part has, a part that is
-- no table, a value of the wrong kind, what a run needs and lacks, the open's Reveal by BUDGET, the panel faded out by
-- Hide); empty for one with nothing wrong. Bad data is refused here rather than drawn some way: the hooks turn themselves
-- off for the session on any failure in a run. BetterBags' own Check walks its Texture and Color names (not Alternate,
-- nor Colors: tools/spec/gizmo_spec.lua resolves every shipped theme's).
---@param spec table
---@return string[]
function gizmo:Check(spec)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Gizmo." .. path .. ": " .. text)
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
    return { "Panel.Gizmo: a table" }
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
  local C = type(spec.Close) == "table" and spec.Close or nil
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide then
    problem("Close.Vanish", "ends by Hide")
  end
  -- Found by the bug review: a band whose steps in from the edge start it after Fold ends folds backwards (smoothstep
  -- with its ends the wrong way round).
  local P = C and type(C.Plates) == "table" and C.Plates or nil
  if P and type(P.Stagger) == "number" and fits("whole", P.Count) and fits(WINDOW, P.Fold)
    and P.Stagger * math.floor((P.Count - 1) / 2) >= P.Fold[2] - P.Fold[1] then
    problem("Close.Plates.Stagger", "its steps in from the edge end before Fold does")
  end
  table.sort(problems)
  return problems
end

-- Blizzard's vertex indices (Blizzard_FrameXMLBase/Constants.lua, every client).
local UL, LL, UR, LR = 1, 2, 3, 4
-- How far past its size a gear pops in (an ease out and back's overshoot): springier than a plate.
local POP = 3
-- How long after Fizzle.At the puffs of smoke are born over.
local PUFF_SPREAD = 0.1
-- How much of its life a puff takes to come up.
local PUFF_IN = 0.15
-- How far off straight up a flung gear's way is, at most, either way.
local FLING_SPREAD = math.rad(35)
local EPS = 1e-6

---@class NextGizmoRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesGizmoRun')
end

function gizmo:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function gizmo:Spec()
  return style.Theme.Panel.Gizmo or nil
end

function gizmo:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function gizmo:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

function gizmo:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function gizmo:OpenTime()
  return self:OpenLock()
end

function gizmo:CloseTime()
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
    if O.Plates ~= nil then last(O.Plates.Away[2]) end
    if O.Gears ~= nil then last(O.Gears.Away[2]) end
    return clear
  end
  last(O.Hide)
  last(O.Fade[2])
  local F = O.Fizzle
  if F ~= nil then
    last(F.At + (F.Decay or 0))
    if F.Arcs ~= nil then last(F.At + F.Arcs.Time) end
    if F.Sparks ~= nil then last(F.At + F.Sparks.Life[2]) end
    if F.Smoke ~= nil then last(F.At + PUFF_SPREAD + F.Smoke.Life[2]) end
  end
  return clear
end

function gizmo:ClearTime(phase)
  return clearOf(self:Spec(), phase)
end

function gizmo:Layer()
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
  return range[1] + (range[2] - range[1]) * gizmo.Random()
end

local function smoothstep(e0, e1, x)
  local t = clamp01((x - e0) / (e1 - e0))
  return t * t * (3 - 2 * t)
end

local function outQuad(x)
  return 1 - (1 - x) * (1 - x)
end

-- outBack goes past 1 by an amount k sets and settles on it: a spring.
local function outBack(x, k)
  local u = x - 1
  return 1 + (k + 1) * u * u * u + k * u * u
end

local function take(drawLayer, sublevel)
  local t = table.remove(gizmo.pool)
  if t == nil then
    local layer = gizmo:Layer()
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

-- paint gives a texture its art (a Textures name or a file) and blend mode (both wrap modes CLAMP, set every time) and
-- returns its part's color, read now.
local function paint(t, texture, spec, blend)
  t:SetTexture(style:TexturePath(texture or spec.Texture), "CLAMP", "CLAMP")
  t:SetBlendMode(spec.BlendMode or blend)
  return { style:RGBA(spec.Color or "White", spec.Alpha) }
end

local function tint(t, c, strength)
  t:SetVertexColor(c[1], c[2], c[3], c[4] * strength)
end

function gizmo:Begin(panel, phase)
  local S = self:Spec()
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, clear = clearOf(S, phase), elapsed = 0,
    plates = {}, gears = {}, arcs = {}, sparks = {}, smoke = {}, taken = {},
  }, { __index = runProto })
  local ok, err = pcall(phase == "Open" and run.beginOpen or run.beginClose, run)
  if not ok then
    run:Release()
    error(err, 0)
  end
  return run
end

-- plates readies Count bands of the plate, each with a piston when given one.
function runProto:beginPlates(P, pistons)
  for i = 1, P.Count do
    local t = self:take("ARTWORK", 0)
    local plate = { texture = t, color = paint(t, nil, P, "BLEND"), index = i - 1,
      -- Alternate sides, the first from the inner side.
      dir = (i % 2 == 1) and -1 or 1 }
    if pistons ~= nil then
      plate.rod = self:take("ARTWORK", 1)
      plate.rodColor = paint(plate.rod, nil, pistons, "BLEND")
    end
    table.insert(self.plates, plate)
  end
end

-- gearsOf readies Count gears, alternating their art and their way round, each its size and time; where returns each
-- one's place.
function runProto:beginGears(G, where)
  local spin = math.rad(G.Spin or 0)
  for i = 1, G.Count or 0 do
    local t = self:take("OVERLAY", 2)
    local x, y = where()
    table.insert(self.gears, { texture = t,
      color = paint(t, (i % 2 == 0 and G.Alternate) and G.Alternate or G.Texture, G, "BLEND"),
      x = x, y = y, size = between(G.Size) * self.s, born = between(G.Born), way = i % 2 == 1 and 1 or -1,
      spin = (i % 2 == 1 and 1 or -1) * spin, turn = 2 * math.pi * gizmo.Random() })
  end
end

function runProto:beginOpen()
  local O = self.timing
  if O.Plates ~= nil then
    self:beginPlates(O.Plates, O.Pistons)
  end
  if O.Gears ~= nil then
    -- On the body's edges: an edge at random (top, right, bottom, left), somewhere along it.
    self:beginGears(O.Gears, function()
      local edge, along = math.floor(gizmo.Random() * 4), gizmo.Random()
      local l, r, t, b = self.bodyLeft, self.bodyLeft + self.w, self.bodyTop, self.bodyTop - self.h
      if edge == 0 then
        return l + along * self.w, t
      elseif edge == 1 then
        return r, b + along * self.h
      elseif edge == 2 then
        return l + along * self.w, b
      end
      return l, b + along * self.h
    end)
  end
end

function runProto:beginClose()
  local C, s = self.timing, self.s
  local P = C.Plates
  if P ~= nil then
    self:beginPlates(P, nil)
  end
  local half = self.w * (P and P.Squeeze or 1) / 2
  local barHalf = (P and P.Bar or 0) * s / 2
  local G = C.Gears
  if G ~= nil then
    -- Along the bar the plate folds into.
    self:beginGears(G, function()
      return self.cx + (2 * gizmo.Random() - 1) * half, self.cy + (2 * gizmo.Random() - 1) * barHalf
    end)
    local Fl = G.Fling
    for _, gear in ipairs(self.gears) do
      if Fl ~= nil then
        gear.fling = math.pi / 2 + (2 * gizmo.Random() - 1) * FLING_SPREAD
        gear.speed = between(Fl.Speed) * s
      end
    end
  end
  local F = C.Fizzle
  if F == nil then
    return
  end
  self.lean = 1
  local A = F.Arcs
  if A ~= nil then
    for _ = 1, A.Count or 0 do
      local t = self:take("OVERLAY", 4)
      table.insert(self.arcs, { texture = t, color = paint(t, nil, A, "ADD"),
        x = self.cx + (2 * gizmo.Random() - 1) * half, y = self.cy + (2 * gizmo.Random() - 1) * barHalf,
        angle = math.pi * gizmo.Random(), phase = 2 * math.pi * gizmo.Random() })
    end
  end
  local Sp = F.Sparks
  if Sp ~= nil then
    local colors = {}
    for _, name in ipairs(Sp.Colors or { "White" }) do
      table.insert(colors, { style:RGBA(name, Sp.Alpha) })
    end
    for i = 1, Sp.Count or 0 do
      local t = self:take("OVERLAY", 3)
      t:SetTexture(style:TexturePath(Sp.Texture), "CLAMP", "CLAMP")
      t:SetBlendMode(Sp.BlendMode or "ADD")
      table.insert(self.sparks, { texture = t, color = colors[(i - 1) % #colors + 1],
        x = self.cx + (2 * gizmo.Random() - 1) * half, y = self.cy,
        angle = math.rad((Sp.Angle or 90) + (Sp.Spread or 0) * (2 * gizmo.Random() - 1)),
        speed = between(Sp.Speed) * s, life = between(Sp.Life) })
    end
  end
  local Sm = F.Smoke
  if Sm ~= nil then
    for _ = 1, Sm.Count or 0 do
      local t = self:take("OVERLAY", 5)
      table.insert(self.smoke, { texture = t, color = paint(t, nil, Sm, "BLEND"),
        born = F.At + PUFF_SPREAD * gizmo.Random(), x = self.cx + (Sm.Spread or 0) * s * (2 * gizmo.Random() - 1),
        y = self.cy, size = between(Sm.Size) * s, rise = between(Sm.Rise) * s, life = between(Sm.Life) })
    end
  end
end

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

-- box draws a texture as a rect w x h about (x, y), turned angle radians, its art from (u0, v0) to (u1, v1).
function runProto:box(t, x, y, w, h, angle, u0, u1, v0, v1)
  local c, s = math.cos(angle or 0), math.sin(angle or 0)
  local hw, hh = w / 2, h / 2
  u0, u1, v0, v1 = u0 or 0, u1 or 1, v0 or 0, v1 or 1
  local function at(dx, dy, u, v)
    return { x = x + dx * c - dy * s, y = y + dx * s + dy * c, u = u, v = v }
  end
  self:quad(t, at(-hw, hh, u0, v0), at(-hw, -hh, u0, v1), at(hw, hh, u1, v0), at(hw, -hh, u1, v1))
end

function runProto:Draw(t)
  local O = self.timing
  if self.phase == "Open" then
    if not self.released then
      self:drawAssembly(t)
    end
    return smoothstep(O.Reveal[1], O.Reveal[2], t)
  end
  if not self.released then
    self:drawContraption(t)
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

-- drawGear draws a gear at (x, y), popped in from its birth (springing past its size), turned by its spin (or by angle
-- when given), at a strength.
function runProto:drawGear(gear, t, x, y, Pop, strength, angle)
  local age = t - gear.born
  if age < 0 or strength <= 0 then
    gear.texture:Hide()
    return
  end
  local size = gear.size * math.max(0, outBack(clamp01(age / Pop), POP))
  if size < 0.5 then
    gear.texture:Hide()
    return
  end
  self:box(gear.texture, x, y, size, size, angle or (gear.turn + gear.spin * age))
  tint(gear.texture, gear.color, strength)
end

function runProto:drawAssembly(t)
  local O, s = self.timing, self.s
  local P = O.Plates
  if P ~= nil then
    local away = smoothstep(P.Away[1], P.Away[2], t)
    local band = self.h / P.Count
    local L, R = self.bodyLeft, self.bodyLeft + self.w
    local Pi = O.Pistons
    for _, plate in ipairs(self.plates) do
      local start = (P.Start or 0) + (P.Stagger or 0) * plate.index
      local tex, rod = plate.texture, plate.rod
      local top = self.bodyTop - band * plate.index
      if t < start or away >= 1 - EPS then
        tex:Hide()
        if rod then rod:Hide() end
      else
        -- From just outside its side, springing past its place and back.
        local e = outBack(clamp01((t - start) / P.Slide), P.Overshoot or 1.70158)
        local offset = plate.dir * (1 - e) * self.w
        self:box(tex, self.cx + offset, top - band / 2, self.w, band, 0, 0, 1, plate.index / P.Count,
          (plate.index + 1) / P.Count)
        tint(tex, plate.color, 1 - away)
        if rod then
          -- From the plate's trailing edge to its cylinder, Reach past the side it came from; pulled back over Away.
          local reach = (Pi.Reach or 0) * s
          local edge = plate.dir > 0 and R + offset or L + offset
          local anchor = plate.dir > 0 and R + reach or L - reach
          edge = edge + away * (anchor - edge)
          local length = (anchor - edge) * plate.dir
          if length < 0.5 then
            rod:Hide()
          else
            -- Its art's right end (the cylinder) at the anchor, at its own scale (Length units for the whole art): a
            -- shorter rod shows less of its chrome, its cylinder never squashed (found by the bug review: stretched
            -- over the rod's length, the cylinder squashed to nothing as the piston pulled back).
            local x0, x1 = math.min(edge, anchor), math.max(edge, anchor)
            local art = (Pi.Length or 0) * s
            local share = art > 0 and math.min(1, (x1 - x0) / art) or 1
            local u0, u1 = 1 - share, 1
            if plate.dir < 0 then
              u0, u1 = 1, 1 - share
            end
            self:box(rod, (x0 + x1) / 2, top - band / 2, x1 - x0, (Pi.Thickness or 0) * s, 0, u0, u1, 0, 1)
            tint(rod, plate.rodColor, 1)
          end
        end
      end
    end
  end
  local G = O.Gears
  if G ~= nil then
    local strength = 1 - smoothstep(G.Away[1], G.Away[2], t)
    for _, gear in ipairs(self.gears) do
      self:drawGear(gear, t, gear.x, gear.y, G.Pop, strength)
    end
  end
end

-- shake is how far the contraption is shaken across t seconds in: less and less over Decay from Fizzle.At.
local function shake(F, t, s)
  if F == nil or (F.Shake or 0) == 0 or (F.Decay or 0) <= 0 then
    return 0
  end
  local since = t - F.At
  if since < 0 or since >= F.Decay - EPS then
    return 0
  end
  return F.Shake * s * (1 - since / F.Decay) * math.sin(2 * math.pi * (F.Rate or 25) * since)
end

function runProto:drawContraption(t)
  local C, s = self.timing, self.s
  local fade = 1 - smoothstep(C.Fade[1], C.Fade[2], t)
  local F = C.Fizzle
  local dx = shake(F, t, s)
  local P = C.Plates
  if P ~= nil then
    local band = self.h / P.Count
    local middle = (P.Count - 1) / 2
    local strength = smoothstep(P.In[1], P.In[2], t) * fade
    for _, plate in ipairs(self.plates) do
      local tex = plate.texture
      if strength <= 0 then
        tex:Hide()
      else
        -- The outer bands fold first.
        local order = middle - math.abs(plate.index - middle)
        local e = smoothstep(P.Fold[1] + (P.Stagger or 0) * order, P.Fold[2], t)
        local y0 = self.bodyTop - band * (plate.index + 0.5)
        local y = y0 + (self.cy - y0) * e
        local h = band + ((P.Bar or 0) * s / P.Count - band) * e
        local w = self.w * (1 - (1 - (P.Squeeze or 1)) * e)
        local wobble = math.rad(P.Wobble or 0) * math.sin(math.pi * e) * (plate.index % 2 == 0 and 1 or -1)
        self:box(tex, self.cx + dx, y, w, h, wobble, 0, 1, plate.index / P.Count, (plate.index + 1) / P.Count)
        tint(tex, plate.color, strength)
      end
    end
  end
  local G = C.Gears
  if G ~= nil then
    local Fl = G.Fling
    for _, gear in ipairs(self.gears) do
      local since = F and t - F.At or -1
      if Fl ~= nil and F ~= nil and since >= 0 then
        -- Flung off tumbling: along its way, falling, spinning faster.
        local g = (Fl.Gravity or 0) * s
        local x = gear.x + math.cos(gear.fling) * gear.speed * since
        local y = gear.y + math.sin(gear.fling) * gear.speed * since - 0.5 * g * since * since
        -- Turned as it was at At, then tumbling at Fling.Spin its own way round (found by the bug review: scaled from its
        -- own spin, a gear that did not spin never tumbled).
        local angle = gear.turn + gear.spin * (F.At - gear.born) + gear.way * math.rad(Fl.Spin or 0) * since
        self:drawGear(gear, t, x, y, G.Pop, fade, angle)
      else
        self:drawGear(gear, t, gear.x + dx, gear.y, G.Pop, fade)
      end
    end
  end
  if F == nil then
    return
  end
  local A = F.Arcs
  for _, arc in ipairs(self.arcs) do
    local tex = arc.texture
    local since = t - F.At
    local x = since / A.Time
    local flick = math.sin(2 * math.pi * (A.Flicker or 0) * since + arc.phase)
    if since < 0 or x >= 1 - EPS or flick <= 0 or fade <= 0 then
      tex:Hide()
    else
      self:box(tex, arc.x + dx, arc.y, (A.Length or 0) * s, (A.Width or 0) * s, arc.angle)
      tint(tex, arc.color, (1 - x) * flick * fade)
    end
  end
  local Sp = F.Sparks
  for _, spark in ipairs(self.sparks) do
    local tex = spark.texture
    local age = t - F.At
    if age < 0 or age >= spark.life - EPS then
      tex:Hide()
    else
      local g = (Sp.Gravity or 0) * s
      local vx, vy0 = math.cos(spark.angle) * spark.speed, math.sin(spark.angle) * spark.speed
      local x = spark.x + vx * age
      local y = spark.y + vy0 * age - 0.5 * g * age * age
      local vy = vy0 - g * age
      local streak = Sp.Length or 0.04
      local x0, y0 = x - vx * streak, y - vy * streak
      local length = math.sqrt((x - x0) ^ 2 + (y - y0) ^ 2)
      if length < EPS then
        tex:Hide()
      else
        self:box(tex, (x + x0) / 2, (y + y0) / 2, length, (Sp.Width or 4) * s, math.atan2(y - y0, x - x0))
        tint(tex, spark.color, 1 - age / spark.life)
      end
    end
  end
  local Sm = F.Smoke
  for _, puff in ipairs(self.smoke) do
    local tex = puff.texture
    local age = t - puff.born
    if age < 0 or age >= puff.life - EPS then
      tex:Hide()
    else
      local f = age / puff.life
      local size = puff.size * (1 + ((Sm.Growth or 1) - 1) * outQuad(f))
      self:box(tex, puff.x, puff.y + puff.rise * age, size, size)
      tint(tex, puff.color, smoothstep(0, PUFF_IN, f) * (1 - f))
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
  gizmo.living[self] = true
  local driver = gizmo:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      gizmo:Step(elapsed)
    end)
  end
end

function gizmo:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

gizmo.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = gizmo.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function gizmo:Step(elapsed)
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
  gizmo.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(gizmo.pool, t)
  end
  self.plates, self.gears, self.arcs, self.sparks, self.smoke, self.taken = {}, {}, {}, {}, {}, {}
end

gizmo:Init()
