local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no bloom then, and HeraldHooks, finding no engine, leaves every panel alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Bloom opens a Next panel blooming like a moonlit flower and closes it dissolving into fireflies and owl feathers
-- under a crescent moon (Panel.Bloom; the Races - Night Elf theme; asked: "maybe open is the window blooming like a
-- moonlit flower with wisps drifting out, and close is it dissolving into fireflies and owl feathers that drift away
-- under a crescent moon? be super creative here. go nuts."). The herald's and the forge's sibling (Herald.lua,
-- Forge.lua): the same contract, so HeraldHooks drives it from BetterBags' panels (this addon adds no code to
-- BetterBags), and the same means: a run draws its own parts on the bloom layer, a frame over the screen above every
-- panel, each a pooled 1 x 1 texture whose four corners are moved where they go (SetVertexOffset).
--
-- Opening (Open, Unfold): moonlight swells at the body's heart (Core); rings of petals (Petals) unfold out of it, each
-- turning into place as it reaches past the body's corners, the inner rings later, shorter and shaded; wisps (Wisps)
-- drift out of the heart, curling. The panel shows under the open flower over its Reveal as the petals fade, swelling
-- a little (Away); the panel's part ends with the Reveal, the last wisps linger on the layer's driver (Linger).
--
-- Closing (Raise): moonlight shimmers over the body (Shimmer) as the panel fades (Vanish) and hides (Hide). Fireflies
-- (Fireflies) rise blinking and wandering out of where it was, owl feathers (Feathers) fall rocking, and a crescent moon
-- (Moon) with its halo rises a little over it, then sinks back as it fades; the run carries on alone on the driver.
--
-- A run keeps the theme's spec, its art and its colors as it began, so a theme going under it is no error. A panel on the
-- left of the screen draws everything mirrored about the middle of its body: its inner side is on its right.
local bloom = {}
ns.Bloom = bloom
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, bloom)

-- Where the bloom takes its randomness (a source of numbers in [0, 1)): replaced by the specs.
bloom.Random = math.random

-- The longest a panel's part of an open may be: a bank waits a second for its panel to have shown before it loads.
bloom.BUDGET = 0.95

bloom.KEYS = { Open = true, Close = true }
bloom.OPEN_KEYS = { Reveal = true, Core = true, Petals = true, Wisps = true }
bloom.CORE_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, From = true, To = true, Time = true }
bloom.PETALS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Rings = true,
  Reach = true, Aspect = true, Unfold = true, Stagger = true, Turn = true, Shade = true, Away = true, Swell = true }
bloom.WISPS_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Born = true,
  Life = true, Speed = true, Size = true, Curl = true }
bloom.CLOSE_KEYS = { Hide = true, Vanish = true, Shimmer = true, Fireflies = true, Feathers = true, Moon = true }
bloom.SHIMMER_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Time = true }
bloom.FIREFLIES_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Born = true,
  Life = true, Size = true, Speed = true, Wander = true, Blink = true }
bloom.FEATHERS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Born = true,
  Life = true, Size = true, Fall = true, Sway = true, Rate = true, Tilt = true, Drift = true }
bloom.MOON_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Across = true,
  Down = true, Rise = true, Light = true, Halo = true }
bloom.HALO_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true }

-- Each part's keys, its parts, and what each value must be (as Forge.lua's): "number"; "window", two numbers, the first
-- earlier; "pair", two numbers in order; "names", palette names; "envelope", four times in order, the first two apart
-- and the last two apart (rising over the first two, falling over the last two).
local N, PAIR, WINDOW, NAMES, ENVELOPE = "number", "pair", "window", "names", "envelope"
local MAX_RINGS = 4
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Core = "Open.Core", Petals = "Open.Petals", Wisps = "Open.Wisps" },
    kinds = { Reveal = WINDOW } },
  ["Open.Core"] = { keys = "CORE_KEYS", kinds = { Alpha = N, From = N, To = N, Time = WINDOW } },
  ["Open.Petals"] = { keys = "PETALS_KEYS", kinds = { Alpha = N, Count = N, Rings = N, Reach = N, Aspect = N,
    Unfold = WINDOW, Stagger = N, Turn = N, Shade = N, Away = WINDOW, Swell = N } },
  ["Open.Wisps"] = { keys = "WISPS_KEYS", kinds = { Colors = NAMES, Alpha = N, Count = N, Born = WINDOW, Life = PAIR,
    Speed = PAIR, Size = PAIR, Curl = N } },
  Close = { keys = "CLOSE_KEYS", parts = { Shimmer = "Close.Shimmer", Fireflies = "Close.Fireflies",
    Feathers = "Close.Feathers", Moon = "Close.Moon" }, kinds = { Hide = N, Vanish = WINDOW } },
  ["Close.Shimmer"] = { keys = "SHIMMER_KEYS", kinds = { Alpha = N, Time = WINDOW } },
  ["Close.Fireflies"] = { keys = "FIREFLIES_KEYS", kinds = { Colors = NAMES, Alpha = N, Count = N, Born = WINDOW,
    Life = PAIR, Size = PAIR, Speed = PAIR, Wander = N, Blink = N } },
  ["Close.Feathers"] = { keys = "FEATHERS_KEYS", kinds = { Alpha = N, Count = N, Born = WINDOW, Life = PAIR,
    Size = PAIR, Fall = PAIR, Sway = N, Rate = N, Tilt = N, Drift = N } },
  ["Close.Moon"] = { keys = "MOON_KEYS", parts = { Halo = "Close.Moon.Halo" }, kinds = { Alpha = N, Size = N,
    Across = N, Down = N, Rise = N, Light = ENVELOPE } },
  ["Close.Moon.Halo"] = { keys = "HALO_KEYS", kinds = { Alpha = N, Size = N } },
}

-- What a run cannot do without, by path, where its part is given.
local NEEDS = {
  { "Open.Reveal", WINDOW },
  { "Open.Core.Time", WINDOW },
  { "Open.Petals.Unfold", WINDOW }, { "Open.Petals.Away", WINDOW }, { "Open.Petals.Count", "positive" },
  { "Open.Petals.Reach", "positive" },
  { "Open.Wisps.Born", WINDOW }, { "Open.Wisps.Life", PAIR }, { "Open.Wisps.Speed", PAIR }, { "Open.Wisps.Size", PAIR },
  { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW },
  { "Close.Shimmer.Time", WINDOW },
  { "Close.Fireflies.Born", WINDOW }, { "Close.Fireflies.Life", PAIR }, { "Close.Fireflies.Size", PAIR },
  { "Close.Fireflies.Speed", PAIR },
  { "Close.Feathers.Born", WINDOW }, { "Close.Feathers.Life", PAIR }, { "Close.Feathers.Size", PAIR },
  { "Close.Feathers.Fall", PAIR },
  { "Close.Moon.Light", ENVELOPE }, { "Close.Moon.Size", "positive" },
}

local MESSAGES = {
  [N] = "a number",
  [PAIR] = "two numbers, the first no later",
  [WINDOW] = "two numbers, the first earlier",
  [NAMES] = "palette names",
  [ENVELOPE] = "four times in order, rising and falling over time",
}

---@param kind string
---@param v any
---@return boolean
local function fits(kind, v)
  local two = type(v) == "table" and type(v[1]) == "number" and type(v[2]) == "number"
  if kind == N then
    return type(v) == "number"
  elseif kind == PAIR then
    return two and v[1] <= v[2]
  elseif kind == WINDOW then
    return two and v[1] < v[2]
  elseif kind == ENVELOPE then
    return two and type(v[3]) == "number" and type(v[4]) == "number" and v[1] < v[2] and v[2] <= v[3] and v[3] < v[4]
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

-- Check returns what a Panel.Bloom gets wrong, each as "Panel.Bloom.<path>: problem" (a key no part has, a part that is
-- no table, a value of the wrong kind, what a run needs and lacks, the open's Reveal ending inside BUDGET); empty for
-- one with nothing wrong. BetterBags' own Check walks its Texture and Color names; its Colors lists are palette names it
-- does not walk, so tools/spec/bloom_spec.lua resolves every shipped theme's.
---@param spec table
---@return string[]
function bloom:Check(spec)
  local problems = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Bloom." .. path .. ": " .. text)
  end
  local named = {}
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
        named[here] = true
      end
    end
  end
  if type(spec) ~= "table" then
    return { "Panel.Bloom: a table" }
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
    if type(parent) == "table" and not named[path] then
      local v = parent[path:match("([^.]+)$")]
      if kind == "positive" then
        if type(v) ~= "number" or v <= 0 then
          problem(path, "more than nothing")
        end
      elseif not fits(kind, v) then
        problem(path, MESSAGES[kind])
      end
    end
  end
  local O = type(spec.Open) == "table" and spec.Open or nil
  if O and fits(WINDOW, O.Reveal) and O.Reveal[2] > self.BUDGET then
    problem("Open.Reveal", "ends by " .. self.BUDGET .. ", the second a bank waits for its panel")
  end
  -- Found by the bug review: petals laid by a fractional Count leave a gap; a fifth ring is shorter than nothing and
  -- points back through the heart; a shade past a whole turns colors negative; a panel still showing at Hide vanishes
  -- in a frame.
  local P = O and type(O.Petals) == "table" and O.Petals or nil
  if P then
    if type(P.Count) == "number" and P.Count > 0 and P.Count ~= math.floor(P.Count) then
      problem("Open.Petals.Count", "a whole number")
    end
    local rings = P.Rings
    if rings ~= nil and (type(rings) ~= "number" or rings ~= math.floor(rings) or rings < 1 or rings > MAX_RINGS) then
      problem("Open.Petals.Rings", "a whole number from 1 to " .. MAX_RINGS)
    elseif type(P.Shade) == "number" and P.Shade * ((rings or 1) - 1) >= 1 then
      problem("Open.Petals.Shade", "less than a whole across its rings")
    end
  end
  local C = type(spec.Close) == "table" and spec.Close or nil
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide then
    problem("Close.Vanish", "ends by Hide")
  end
  table.sort(problems)
  return problems
end

-- Blizzard's vertex indices (Blizzard_FrameXMLBase/Constants.lua, every client).
local UL, LL, UR, LR = 1, 2, 3, 4
-- How short each ring of petals is against the one outside it, and how wide a petal is at first against at last.
-- (MAX_RINGS, 4, is with Check: a fifth ring would be shorter than nothing.)
local RING_SHORTEN = 0.22
local CLOSED = 0.12
local NARROW = 0.35
-- How much of its life a wisp or firefly takes to come up and to go out; a feather the same.
local IN, OUT = 0.15, 0.6
-- How much of its unfolding a petal takes to come up.
local PETAL_IN = 0.25
-- How far a firefly wanders up and down against across, and how often it wanders.
local WANDER_UP = 0.6
-- Float slack for "done".
local EPS = 1e-6

---@class NextBloomRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesBloomRun')
end

function bloom:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

---@return table?
function bloom:Spec()
  return style.Theme.Panel.Bloom or nil
end

---@return boolean
function bloom:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

---@return boolean
function bloom:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

-- OpenLock and OpenTime are the panel's part of the open (its Reveal's end); CloseTime the close's (its Hide).
---@return number
function bloom:OpenLock()
  return self:Spec().Open.Reveal[2]
end

---@return number
function bloom:OpenTime()
  return self:OpenLock()
end

---@return number
function bloom:CloseTime()
  return self:Spec().Close.Hide
end

-- clearOf is when a phase's last part has gone out.
---@param S table
---@param phase string
---@return number
local function clearOf(S, phase)
  local O = S[phase]
  local clear = 0
  local function last(at)
    clear = math.max(clear, at)
  end
  if phase == "Open" then
    last(O.Reveal[2])
    if O.Core ~= nil then last(O.Core.Time[2]) end
    if O.Petals ~= nil then last(O.Petals.Away[2]) end
    if O.Wisps ~= nil then last(O.Wisps.Born[2] + O.Wisps.Life[2]) end
    return clear
  end
  last(O.Hide)
  if O.Shimmer ~= nil then last(O.Shimmer.Time[2]) end
  if O.Fireflies ~= nil then last(O.Fireflies.Born[2] + O.Fireflies.Life[2]) end
  if O.Feathers ~= nil then last(O.Feathers.Born[2] + O.Feathers.Life[2]) end
  if O.Moon ~= nil then last(O.Moon.Light[4]) end
  return clear
end

---@param phase string
---@return number
function bloom:ClearTime(phase)
  return clearOf(self:Spec(), phase)
end

-- Layer returns the bloom layer, made the first time: over the whole screen in the DIALOG strata, taking no mouse, with
-- its driver.
---@return Frame
function bloom:Layer()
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
  return range[1] + (range[2] - range[1]) * bloom.Random()
end

local function smoothstep(e0, e1, x)
  local t = clamp01((x - e0) / (e1 - e0))
  return t * t * (3 - 2 * t)
end

local function outQuad(x)
  return 1 - (1 - x) * (1 - x)
end

-- life is how strong something living over its life is f of the way through it: up over its first IN, out over its
-- last part (from OUT).
local function life(f)
  return smoothstep(0, IN, f) * (1 - smoothstep(OUT, 1, f))
end

-- take gets a texture from the pool, or makes one: a unit square at the layer's bottom left, drawn without the client's
-- sharpening, hidden until drawn.
local function take(drawLayer, sublevel)
  local t = table.remove(bloom.pool)
  if t == nil then
    local layer = bloom:Layer()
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

---@private
function runProto:take(drawLayer, sublevel)
  local t = take(drawLayer, sublevel)
  table.insert(self.taken, t)
  return t
end

-- paint gives a texture a part's art and blend mode (both wrap modes CLAMP, set every time) and returns its color, read
-- now: a theme going under a run is no error.
---@return number[]
local function paint(t, spec, blend, colorName)
  t:SetTexture(style:TexturePath(spec.Texture), "CLAMP", "CLAMP")
  t:SetBlendMode(spec.BlendMode or blend)
  return { style:RGBA(colorName or spec.Color or "White", spec.Alpha) }
end

local function tint(t, c, strength, shade)
  shade = shade or 1
  t:SetVertexColor(c[1] * shade, c[2] * shade, c[3] * shade, c[4] * strength)
end

-- colorsOf reads a list of palette names at an alpha, for the parts that take one each in turn.
local function colorsOf(P)
  local out = {}
  for _, name in ipairs(P.Colors or { "White" }) do
    table.insert(out, { style:RGBA(name, P.Alpha) })
  end
  return out
end

---@param panel table
---@param phase string
---@return NextBloomRun
function bloom:Begin(panel, phase)
  local S = self:Spec()
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, clear = clearOf(S, phase), elapsed = 0,
    petals = {}, wisps = {}, fireflies = {}, feathers = {}, taken = {},
  }, { __index = runProto })
  local ok, err = pcall(phase == "Open" and run.beginOpen or run.beginClose, run)
  if not ok then
    run:Release()
    error(err, 0)
  end
  return run
end

-- beginOpen readies the heart's light, the rings of petals and the wisps.
---@private
function runProto:beginOpen()
  local O, s = self.timing, self.s
  if O.Core ~= nil then
    self.core = self:take("BACKGROUND", 0)
    self.coreColor = paint(self.core, O.Core, "ADD")
  end
  local P = O.Petals
  if P ~= nil then
    local count = P.Count
    local offset = bloom.Random() * 2 * math.pi / count
    for k = 0, (P.Rings or 1) - 1 do
      for i = 1, count do
        local t = self:take("ARTWORK", math.min(7, k))
        table.insert(self.petals, { texture = t, color = paint(t, P, "BLEND"), ring = k,
          angle = offset + 2 * math.pi * (i - 1 + 0.5 * k) / count })
      end
    end
  end
  local Wi = O.Wisps
  if Wi ~= nil then
    local colors = colorsOf(Wi)
    for i = 1, Wi.Count or 0 do
      local t = self:take("OVERLAY", 0)
      paint(t, Wi, "ADD")
      table.insert(self.wisps, { texture = t, color = colors[(i - 1) % #colors + 1], born = between(Wi.Born),
        life = between(Wi.Life), speed = between(Wi.Speed) * s, size = between(Wi.Size) * s,
        angle = 2 * math.pi * bloom.Random(), curl = math.rad(Wi.Curl or 0) * (bloom.Random() < 0.5 and -1 or 1) })
    end
  end
end

-- beginClose readies the shimmer, the fireflies, the feathers and the moon with its halo.
---@private
function runProto:beginClose()
  local C, s = self.timing, self.s
  if C.Shimmer ~= nil then
    self.shimmer = self:take("ARTWORK", 0)
    self.shimmerColor = paint(self.shimmer, C.Shimmer, "ADD")
  end
  local M = C.Moon
  if M ~= nil then
    if M.Halo ~= nil then
      self.halo = self:take("BACKGROUND", 0)
      self.haloColor = paint(self.halo, M.Halo, "ADD")
    end
    self.moon = self:take("BACKGROUND", 1)
    self.moonColor = paint(self.moon, M, "ADD")
  end
  local Fe = C.Feathers
  if Fe ~= nil then
    for _ = 1, Fe.Count or 0 do
      local t = self:take("ARTWORK", 2)
      table.insert(self.feathers, { texture = t, color = paint(t, Fe, "BLEND"), born = between(Fe.Born),
        life = between(Fe.Life), size = between(Fe.Size) * s, fall = between(Fe.Fall) * s,
        x = self.bodyLeft + self.w * bloom.Random(), y = self.bodyTop - self.h * bloom.Random(),
        drift = (Fe.Drift or 0) * s * (2 * bloom.Random() - 1), phase = 2 * math.pi * bloom.Random() })
    end
  end
  local Ff = C.Fireflies
  if Ff ~= nil then
    local colors = colorsOf(Ff)
    for i = 1, Ff.Count or 0 do
      local t = self:take("OVERLAY", 0)
      paint(t, Ff, "ADD")
      local speed = between(Ff.Speed) * s
      table.insert(self.fireflies, { texture = t, color = colors[(i - 1) % #colors + 1], born = between(Ff.Born),
        life = between(Ff.Life), size = between(Ff.Size) * s, rise = speed,
        drift = speed * 0.5 * (2 * bloom.Random() - 1),
        x = self.bodyLeft + self.w * bloom.Random(), y = self.bodyTop - self.h * bloom.Random(),
        r1 = 0.3 + 0.5 * bloom.Random(), r2 = 0.3 + 0.5 * bloom.Random(),
        p1 = 2 * math.pi * bloom.Random(), p2 = 2 * math.pi * bloom.Random(), p3 = 2 * math.pi * bloom.Random() })
    end
  end
end

-- quad moves a texture's corners, each { x, y, u, v } (upper left, lower left, upper right, lower right), mirrored about
-- the body's middle for a panel on the left of the screen, turned the right way round so the client draws it.
---@private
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

-- box draws a texture as a rect w x h about (x, y), turned angle radians (its art upright when none).
---@private
function runProto:box(t, x, y, w, h, angle)
  local c, s = math.cos(angle or 0), math.sin(angle or 0)
  local hw, hh = w / 2, h / 2
  local function at(dx, dy, u, v)
    return { x = x + dx * c - dy * s, y = y + dx * s + dy * c, u = u, v = v }
  end
  self:quad(t, at(-hw, hh, 0, 0), at(-hw, -hh, 0, 1), at(hw, hh, 1, 0), at(hw, -hh, 1, 1))
end

-- Draw draws the run t seconds into its phase and returns the panel's alpha: opening, none until its Reveal, then shown
-- over it; closing, fading over Vanish, none at Hide. A released run draws nothing.
---@param t number
---@return number
function runProto:Draw(t)
  local O = self.timing
  if self.phase == "Open" then
    if not self.released then
      self:drawBloom(t)
    end
    return smoothstep(O.Reveal[1], O.Reveal[2], t)
  end
  if not self.released then
    self:drawDissolve(t)
  end
  if t >= O.Hide - EPS then
    return 0
  end
  return O.Vanish and 1 - smoothstep(O.Vanish[1], O.Vanish[2], t) or 1
end

---@param t number
---@return number
function runProto:Unfold(t)
  return self:Draw(t)
end

---@param t number
---@return number
function runProto:Raise(t)
  return self:Draw(t)
end

-- drawBloom draws the open t seconds in: the heart's light, the petals unfolding and fading, the wisps.
---@private
function runProto:drawBloom(t)
  local O, s = self.timing, self.s
  if self.core ~= nil then
    local Co = O.Core
    local x = (t - Co.Time[1]) / (Co.Time[2] - Co.Time[1])
    if x < 0 or x >= 1 - EPS then
      self.core:Hide()
    else
      local size = ((Co.From or 0) + ((Co.To or 0) - (Co.From or 0)) * outQuad(x)) * s
      self:box(self.core, self.cx, self.cy, size, size)
      tint(self.core, self.coreColor, math.sin(math.pi * x))
    end
  end
  local P = O.Petals
  if P ~= nil then
    local half = math.sqrt(self.w * self.w + self.h * self.h) / 2
    local away = smoothstep(P.Away[1], P.Away[2], t)
    for _, petal in ipairs(self.petals) do
      local tex = petal.texture
      local start = P.Unfold[1] + (P.Stagger or 0) * petal.ring
      local x = clamp01((t - start) / (P.Unfold[2] - P.Unfold[1]))
      if t <= start or away >= 1 - EPS then
        tex:Hide()
      else
        -- Eased out (it opens fast and settles), turning into place as it opens.
        local e = 1 - (1 - x) ^ 3
        local length = (P.Reach or 1) * half * (1 - RING_SHORTEN * petal.ring) * (CLOSED + (1 - CLOSED) * e)
          * (1 + (P.Swell or 0) * away)
        local width = length * (P.Aspect or 0.5) * (NARROW + (1 - NARROW) * e)
        local angle = petal.angle + math.rad(P.Turn or 0) * (1 - e)
        local dx, dy = math.cos(angle), math.sin(angle)
        local nx, ny = -dy * width / 2, dx * width / 2
        local tx, ty = self.cx + dx * length, self.cy + dy * length
        -- Its art upright: its base (v 1) on the heart, its tip (v 0) out along it.
        self:quad(tex, { x = tx + nx, y = ty + ny, u = 0, v = 0 }, { x = self.cx + nx, y = self.cy + ny, u = 0, v = 1 },
          { x = tx - nx, y = ty - ny, u = 1, v = 0 }, { x = self.cx - nx, y = self.cy - ny, u = 1, v = 1 })
        tint(tex, petal.color, clamp01(x / PETAL_IN) * (1 - away), 1 - (P.Shade or 0) * petal.ring)
      end
    end
  end
  for _, wisp in ipairs(self.wisps) do
    local tex = wisp.texture
    local age = t - wisp.born
    if age < 0 or age >= wisp.life - EPS then
      tex:Hide()
    else
      -- Along a curve turning at its curl, at its speed: an arc, from the heart.
      local a0, w = wisp.angle, wisp.curl
      local x, y
      if math.abs(w) < EPS then
        x, y = self.cx + math.cos(a0) * wisp.speed * age, self.cy + math.sin(a0) * wisp.speed * age
      else
        local r = wisp.speed / w
        x = self.cx + r * (math.sin(a0 + w * age) - math.sin(a0))
        y = self.cy - r * (math.cos(a0 + w * age) - math.cos(a0))
      end
      self:box(tex, x, y, wisp.size, wisp.size)
      tint(tex, wisp.color, life(age / wisp.life))
    end
  end
end

-- drawDissolve draws the close t seconds in: the shimmer, the fireflies, the feathers and the moon.
---@private
function runProto:drawDissolve(t)
  local C, s = self.timing, self.s
  if self.shimmer ~= nil then
    local Sh = C.Shimmer
    local x = (t - Sh.Time[1]) / (Sh.Time[2] - Sh.Time[1])
    if x < 0 or x >= 1 - EPS then
      self.shimmer:Hide()
    else
      self:box(self.shimmer, self.cx, self.cy, self.w, self.h)
      tint(self.shimmer, self.shimmerColor, math.sin(math.pi * x))
    end
  end
  local Ff = C.Fireflies
  for _, f in ipairs(self.fireflies) do
    local tex = f.texture
    local age = t - f.born
    if age < 0 or age >= f.life - EPS then
      tex:Hide()
    else
      local wander = (Ff.Wander or 0) * s
      local x = f.x + f.drift * age + wander * math.sin(2 * math.pi * f.r1 * age + f.p1)
      local y = f.y + f.rise * age + wander * WANDER_UP * math.sin(2 * math.pi * f.r2 * age + f.p2)
      self:box(tex, x, y, f.size, f.size)
      local blink = 0.55 + 0.45 * math.sin(2 * math.pi * (Ff.Blink or 0) * age + f.p3)
      tint(tex, f.color, life(age / f.life) * blink)
    end
  end
  local Fe = C.Feathers
  for _, f in ipairs(self.feathers) do
    local tex = f.texture
    local age = t - f.born
    if age < 0 or age >= f.life - EPS then
      tex:Hide()
    else
      -- Falling, swinging side to side, rocking as it swings (its tilt a quarter turn behind its swing).
      local swing = 2 * math.pi * (Fe.Rate or 0) * age + f.phase
      local x = f.x + f.drift * age + (Fe.Sway or 0) * s * math.sin(swing)
      local y = f.y - f.fall * age
      self:box(tex, x, y, f.size * 0.5, f.size, math.rad(Fe.Tilt or 0) * math.sin(swing + math.pi / 2))
      tint(tex, f.color, life(age / f.life))
    end
  end
  local M = C.Moon
  if M ~= nil then
    local L = M.Light
    local light = smoothstep(L[1], L[2], t) * (1 - smoothstep(L[3], L[4], t))
    if light <= 0 then
      self.moon:Hide()
      if self.halo ~= nil then self.halo:Hide() end
    else
      -- Rising as it comes up and sinking back as it sets (found by the bug review: it only rose, fading out).
      local x = self.bodyLeft + (M.Across or 0.5) * self.w
      local y = self.bodyTop - (M.Down or 0) * s
        + (M.Rise or 0) * s * (smoothstep(L[1], L[2], t) - smoothstep(L[3], L[4], t))
      local size = (M.Size or 0) * s
      self:box(self.moon, x, y, size, size)
      tint(self.moon, self.moonColor, light)
      if self.halo ~= nil then
        local h = (M.Halo.Size or 0) * s
        self:box(self.halo, x, y, h, h)
        tint(self.halo, self.haloColor, light)
      end
    end
  end
end

-- Linger lets the run live on by itself on the bloom layer's driver from t seconds into it (the panel's part by
-- default); a run already past its last part is given back at once.
---@param t? number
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
  bloom.living[self] = true
  local driver = bloom:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      bloom:Step(elapsed)
    end)
  end
end

-- ReleasePanel gives back every lingering run of a panel: it opens or closes again, and its new run takes the place.
---@param panel table
function bloom:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

-- OnError is told of a lingering run whose draw failed (HeraldHooks turns itself off with it).
bloom.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = bloom.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

-- Step lives every lingering run on elapsed seconds, giving back those gone out, and stops the driver when none is left;
-- a run whose draw fails is given back and reported once, the rest going on.
---@param elapsed number
function bloom:Step(elapsed)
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

-- Release gives the run's textures back, hidden, at once; again does nothing.
function runProto:Release()
  bloom.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(bloom.pool, t)
  end
  for _, key in ipairs({ "core", "shimmer", "moon", "halo" }) do
    self[key] = nil
  end
  self.petals, self.wisps, self.fireflies, self.feathers, self.taken = {}, {}, {}, {}, {}
end

bloom:Init()
