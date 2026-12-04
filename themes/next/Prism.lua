local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no prism then, and HeraldHooks, finding no engine, leaves every panel alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Prism opens a Next panel growing out of crystal with a holy chime and closes it shattering into prismatic shards
-- pulled up into a naaru's light (Panel.Prism; the Races - Draenei theme; asked: "maybe open is crystals growing and
-- refracting into the window shape with a holy chime, and close is it shattering into prismatic shards that get pulled
-- up into a naaru-like light? be super creative here. go nuts."). The sibling of Herald.lua, Forge.lua, Bloom.lua and
-- Gizmo.lua: the same contract, driven by HeraldHooks, the same means (pooled 1 x 1 quads on its own layer over every
-- panel, their corners moved with SetVertexOffset; a triangle is a quad with its fourth corner on its third, as
-- BetterBags' NextShatter draws its shards).
--
-- Opening (Open, Unfold): crystals (Crystals) grow in from the body's edges toward its middle, springing to their length,
-- as a wave (Facets.Wave) sweeps up the body from its bottom lighting its facets (triangles tiling it, each a hue of
-- Colors: the light refracting into the window's shape), each flashing then holding (Hold); a holy chime sounds at the
-- heart (Chime: a ring thrown out; Gleam: a flash of light); the panel shows over its Reveal as the facets and crystals
-- fade (Away), and the rest lingers on the layer's driver.
--
-- Closing (Raise): the body turns to crystal shards (Shards, the same tiling) over In as the panel fades (Vanish) and
-- hides (Hide). Then, alone on the driver: they crack apart (Crack, Drift), and are pulled up into a naaru (Naaru, Down
-- below the body's top, its light in and out over Light, pulsing, its rays wheeling) over Pull, the nearest first
-- (Stagger), each accelerating, shrinking and turning (Spin) until it is gone into the light.
--
-- A run keeps the theme's spec, its art and its colors as it began. A panel on the left of the screen draws everything
-- mirrored about the middle of its body.
local prism = {}
ns.Prism = prism
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, prism)

prism.Random = math.random
prism.BUDGET = 0.95

prism.KEYS = { Open = true, Close = true }
prism.OPEN_KEYS = { Reveal = true, Facets = true, Crystals = true, Chime = true, Gleam = true }
prism.FACETS_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Cells = true, Jitter = true,
  Tile = true, Wave = true, Flash = true, Hold = true, Away = true }
prism.CRYSTALS_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Length = true,
  Width = true, Born = true, Grow = true, Lean = true, Away = true }
prism.CHIME_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, At = true, From = true, To = true,
  Time = true }
prism.GLEAM_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, At = true, Size = true, Time = true }
prism.CLOSE_KEYS = { Hide = true, Vanish = true, Shards = true, Naaru = true }
prism.SHARDS_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Cells = true, Jitter = true,
  Tile = true, In = true, Crack = true, Drift = true, Pull = true, Stagger = true, Spin = true }
prism.NAARU_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Down = true,
  Light = true, Pulse = true, Rays = true }
prism.RAYS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Length = true,
  Width = true, Spin = true }

local N, PAIR, WINDOW, NAMES, ENVELOPE = "number", "pair", "window", "names", "envelope"
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Facets = "Open.Facets", Crystals = "Open.Crystals", Chime = "Open.Chime",
    Gleam = "Open.Gleam" }, kinds = { Reveal = WINDOW } },
  ["Open.Facets"] = { keys = "FACETS_KEYS", kinds = { Colors = NAMES, Alpha = N, Cells = N, Jitter = N, Tile = N,
    Wave = WINDOW,
    Flash = N, Hold = N, Away = WINDOW } },
  ["Open.Crystals"] = { keys = "CRYSTALS_KEYS", kinds = { Colors = NAMES, Alpha = N, Count = N, Length = PAIR,
    Width = PAIR, Born = WINDOW, Grow = N, Lean = N, Away = WINDOW } },
  ["Open.Chime"] = { keys = "CHIME_KEYS", kinds = { Alpha = N, At = N, From = N, To = N, Time = N } },
  ["Open.Gleam"] = { keys = "GLEAM_KEYS", kinds = { Alpha = N, At = N, Size = N, Time = N } },
  Close = { keys = "CLOSE_KEYS", parts = { Shards = "Close.Shards", Naaru = "Close.Naaru" },
    kinds = { Hide = N, Vanish = WINDOW } },
  ["Close.Shards"] = { keys = "SHARDS_KEYS", kinds = { Colors = NAMES, Alpha = N, Cells = N, Jitter = N, Tile = N,
    In = WINDOW,
    Crack = WINDOW, Drift = N, Pull = WINDOW, Stagger = N, Spin = N } },
  ["Close.Naaru"] = { keys = "NAARU_KEYS", parts = { Rays = "Close.Naaru.Rays" }, kinds = { Alpha = N, Size = N,
    Down = N, Light = ENVELOPE, Pulse = N } },
  ["Close.Naaru.Rays"] = { keys = "RAYS_KEYS", kinds = { Alpha = N, Count = N, Length = N, Width = N, Spin = N } },
}

local NEEDS = {
  { "Open.Reveal", WINDOW },
  { "Open.Facets.Cells", "positive" }, { "Open.Facets.Jitter", "jitter" }, { "Open.Facets.Tile", "positive?" }, { "Open.Facets.Wave", WINDOW },
  { "Open.Facets.Flash", "positive" }, { "Open.Facets.Away", WINDOW },
  { "Open.Crystals.Count", "whole" }, { "Open.Crystals.Length", PAIR }, { "Open.Crystals.Width", PAIR },
  { "Open.Crystals.Born", WINDOW }, { "Open.Crystals.Grow", "positive" }, { "Open.Crystals.Away", WINDOW },
  { "Open.Chime.At", N }, { "Open.Chime.Time", "positive" },
  { "Open.Gleam.At", N }, { "Open.Gleam.Time", "positive" },
  { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW },
  { "Close.Shards.Cells", "positive" }, { "Close.Shards.Jitter", "jitter" }, { "Close.Shards.Tile", "positive?" },
  { "Close.Shards.Stagger", "nonnegative?" }, { "Close.Shards.In", WINDOW },
  { "Close.Shards.Crack", WINDOW }, { "Close.Shards.Pull", WINDOW },
  { "Close.Naaru.Size", "positive" }, { "Close.Naaru.Light", ENVELOPE },
  { "Close.Naaru.Rays.Count", "whole" },
}

local MESSAGES = {
  [N] = "a number",
  [PAIR] = "two numbers, the first no later",
  [WINDOW] = "two numbers, the first earlier",
  [NAMES] = "palette names",
  [ENVELOPE] = "four times in order, rising and falling over time",
  whole = "a whole number more than nothing",
  positive = "more than nothing",
  ["positive?"] = "more than nothing",
  ["nonnegative?"] = "no less than nothing",
  jitter = "from 0 to under 0.45 of a cell",
}

-- A cell's inner corners move at most this share of a cell: further, and its triangles could fold over (as NextShatter).
local MAX_JITTER = 0.45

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
  elseif kind == "whole" then
    return type(v) == "number" and v >= 1 and v == math.floor(v)
  elseif kind == "positive" then
    return type(v) == "number" and v > 0
  elseif kind == "positive?" then
    return v == nil or (type(v) == "number" and v > 0)
  elseif kind == "nonnegative?" then
    return v == nil or (type(v) == "number" and v >= 0)
  elseif kind == "jitter" then
    return v == nil or (type(v) == "number" and v >= 0 and v < MAX_JITTER)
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

-- Check returns what a Panel.Prism gets wrong, each as "Panel.Prism.<path>: problem" (unknown keys, non-tables, kinds,
-- what a run needs, the open's Reveal by BUDGET, the panel faded out by Hide, a pull longer than its stagger); empty for
-- one with nothing wrong. Bad data is refused here rather than drawn some way: the hooks turn themselves off for the
-- session on any failure in a run. BetterBags' own Check walks Texture and Color names, not the Colors lists:
-- tools/spec/prism_spec.lua resolves every shipped theme's.
---@param spec table
---@return string[]
function prism:Check(spec)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Prism." .. path .. ": " .. text)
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
    return { "Panel.Prism: a table" }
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
  local S = C and type(C.Shards) == "table" and C.Shards or nil
  if S and type(S.Stagger) == "number" and S.Stagger >= 0 and fits(WINDOW, S.Pull) and S.Stagger >= S.Pull[2] - S.Pull[1] then
    problem("Close.Shards.Stagger", "shorter than Pull: each shard needs time of its own to be pulled in")
  end
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4
-- How much of its Flash a facet's light rises over before it settles to its Hold.
local FLASH_RISE = 0.15
-- How far past its length a crystal springs as it grows.
local SPRING = 1.70158
-- How much of its Time a chime's ring takes to come up.
local CHIME_IN = 0.1
-- How much of its pull a shard keeps its strength over, then fades into the light.
local FADE_FROM = 0.85
-- How much a naaru swells and shrinks as it pulses.
local PULSE = 0.06
local EPS = 1e-6

---@class NextPrismRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesPrismRun')
end

function prism:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function prism:Spec()
  return style.Theme.Panel.Prism or nil
end

function prism:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function prism:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

function prism:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function prism:OpenTime()
  return self:OpenLock()
end

function prism:CloseTime()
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
    if O.Facets ~= nil then last(O.Facets.Away[2]) end
    if O.Crystals ~= nil then last(O.Crystals.Away[2]) end
    if O.Chime ~= nil then last(O.Chime.At + O.Chime.Time) end
    if O.Gleam ~= nil then last(O.Gleam.At + O.Gleam.Time) end
    return clear
  end
  last(O.Hide)
  if O.Shards ~= nil then last(O.Shards.Pull[2]) end
  if O.Naaru ~= nil then last(O.Naaru.Light[4]) end
  return clear
end

function prism:ClearTime(phase)
  return clearOf(self:Spec(), phase)
end

function prism:Layer()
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
  return range[1] + (range[2] - range[1]) * prism.Random()
end

local function smoothstep(e0, e1, x)
  local t = clamp01((x - e0) / (e1 - e0))
  return t * t * (3 - 2 * t)
end

local function outQuad(x)
  return 1 - (1 - x) * (1 - x)
end

local function outBack(x, k)
  local u = x - 1
  return 1 + (k + 1) * u * u * u + k * u * u
end

-- flash is how strong a flash of light is x of the way through its time: up swiftly, then dying away.
local function flash(x)
  if x < FLASH_RISE then
    return x / FLASH_RISE
  end
  local f = (1 - x) / (1 - FLASH_RISE)
  return f * f
end

local function take(drawLayer, sublevel)
  local t = table.remove(prism.pool)
  if t == nil then
    local layer = prism:Layer()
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

-- paint gives a texture its art and blend mode (both wrap modes CLAMP, set every time) and returns its color, read now
-- (colorName names one of a Colors list in place of the part's Color).
local function paint(t, spec, blend, colorName)
  -- Tiled art repeats both ways; everything else clamps (both set every time: a pooled texture keeps nothing).
  local wrap = spec.Tile and "REPEAT" or "CLAMP"
  t:SetTexture(style:TexturePath(spec.Texture), wrap, wrap)
  t:SetBlendMode(spec.BlendMode or blend)
  return { style:RGBA(colorName or spec.Color or "White", spec.Alpha) }
end

local function tint(t, c, strength)
  t:SetVertexColor(c[1], c[2], c[3], c[4] * strength)
end

function prism:Begin(panel, phase)
  local S = self:Spec()
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, clear = clearOf(S, phase), elapsed = 0,
    facets = {}, crystals = {}, shards = {}, rays = {}, taken = {},
  }, { __index = runProto })
  local ok, err = pcall(phase == "Open" and run.beginOpen or run.beginClose, run)
  if not ok then
    run:Release()
    error(err, 0)
  end
  return run
end

-- mesh cuts the body into a grid of cells about Cells across (at the panel's scale), its inner corners moved up to
-- Jitter of a cell either way (those on an edge only along it, the four corners still), each cell into two triangles
-- across alternate diagonals: triangles tiling the body exactly. Each is three { x, y, u, v }, u and v its place on the
-- art: its distance from the body's inner side and top over Tile (the art repeating at its own scale, whatever the
-- body's shape; found by the bug review: stretched over the body, it was squashed to half its height on a full bag),
-- else its share of the body.
function runProto:mesh(P)
  local cell = P.Cells * self.s
  local cols = math.max(1, math.floor(self.w / cell + 0.5))
  local rows = math.max(1, math.floor(self.h / cell + 0.5))
  local cw, ch = self.w / cols, self.h / rows
  local jitter = P.Jitter or 0
  local grid = {}
  for j = 0, rows do
    grid[j] = {}
    for i = 0, cols do
      local x, y = self.bodyLeft + i * cw, self.bodyTop - j * ch
      if i > 0 and i < cols then
        x = x + (2 * prism.Random() - 1) * jitter * cw
      end
      if j > 0 and j < rows then
        y = y + (2 * prism.Random() - 1) * jitter * ch
      end
      local tile = P.Tile and P.Tile * self.s
      grid[j][i] = { x = x, y = y, u = (x - self.bodyLeft) / (tile or self.w), v = (self.bodyTop - y) / (tile or self.h) }
    end
  end
  local tris = {}
  for j = 0, rows - 1 do
    for i = 0, cols - 1 do
      local a, b, c, d = grid[j][i], grid[j][i + 1], grid[j + 1][i], grid[j + 1][i + 1]
      if (i + j) % 2 == 0 then
        table.insert(tris, { a, c, d })
        table.insert(tris, { a, d, b })
      else
        table.insert(tris, { a, c, b })
        table.insert(tris, { b, c, d })
      end
    end
  end
  return tris
end

-- pieces readies a texture for each triangle of the mesh, each in one of Colors at random.
function runProto:pieces(P, into, drawLayer)
  for _, tri in ipairs(self:mesh(P)) do
    local t = self:take(drawLayer, 0)
    local names = P.Colors or { "White" }
    local name = names[math.floor(prism.Random() * #names) + 1]
    local cxp = (tri[1].x + tri[2].x + tri[3].x) / 3
    local cyp = (tri[1].y + tri[2].y + tri[3].y) / 3
    local area = math.abs((tri[2].x - tri[1].x) * (tri[3].y - tri[1].y) - (tri[2].y - tri[1].y) * (tri[3].x - tri[1].x)) / 2
    table.insert(into, { texture = t, color = paint(t, P, "ADD", name), tri = tri, x = cxp, y = cyp, area = area })
  end
end

function runProto:beginOpen()
  local O, s = self.timing, self.s
  local F = O.Facets
  if F ~= nil then
    self:pieces(F, self.facets, "ARTWORK")
    for _, f in ipairs(self.facets) do
      -- Lit as the wave, up from the body's bottom, reaches its middle.
      f.lit = F.Wave[1] + (F.Wave[2] - F.Wave[1]) * clamp01((f.y - (self.bodyTop - self.h)) / self.h)
    end
  end
  local Cr = O.Crystals
  if Cr ~= nil then
    local names = Cr.Colors or { "White" }
    for i = 1, Cr.Count do
      local t = self:take("ARTWORK", 2)
      -- Rooted on an edge of the body at random, pointing into it, give or take Lean degrees.
      local edge, along = math.floor(prism.Random() * 4), prism.Random()
      local l, r, top, b = self.bodyLeft, self.bodyLeft + self.w, self.bodyTop, self.bodyTop - self.h
      local x, y, normal
      if edge == 0 then
        x, y, normal = l + along * self.w, top, -math.pi / 2
      elseif edge == 1 then
        x, y, normal = r, b + along * self.h, math.pi
      elseif edge == 2 then
        x, y, normal = l + along * self.w, b, math.pi / 2
      else
        x, y, normal = l, b + along * self.h, 0
      end
      table.insert(self.crystals, { texture = t, color = paint(t, Cr, "BLEND", names[(i - 1) % #names + 1]),
        x = x, y = y, angle = normal + math.rad(Cr.Lean or 0) * (2 * prism.Random() - 1),
        length = between(Cr.Length) * s, width = between(Cr.Width) * s, born = between(Cr.Born) })
    end
  end
  if O.Chime ~= nil then
    self.chime = self:take("OVERLAY", 0)
    self.chimeColor = paint(self.chime, O.Chime, "ADD")
  end
  if O.Gleam ~= nil then
    self.gleam = self:take("OVERLAY", 1)
    self.gleamColor = paint(self.gleam, O.Gleam, "ADD")
  end
end

function runProto:beginClose()
  local C, s = self.timing, self.s
  local Na = C.Naaru
  self.nx, self.ny = self.cx, self.bodyTop - (Na and Na.Down or 0) * s
  if Na ~= nil then
    local R = Na.Rays
    if R ~= nil then
      local offset = prism.Random() * 2 * math.pi
      for i = 1, R.Count do
        local t = self:take("BACKGROUND", 0)
        table.insert(self.rays, { texture = t, color = paint(t, R, "ADD"), angle = offset + 2 * math.pi * (i - 1) / R.Count })
      end
    end
    self.naaru = self:take("OVERLAY", 2)
    self.naaruColor = paint(self.naaru, Na, "BLEND")
  end
  local Sh = C.Shards
  if Sh ~= nil then
    self:pieces(Sh, self.shards, "ARTWORK")
    -- Each shard's place once cracked apart, and when it starts to be pulled in: the nearest the naaru first.
    local far = 0
    for _, sh in ipairs(self.shards) do
      local dx, dy = sh.x - self.cx, sh.y - self.cy
      local d = math.sqrt(dx * dx + dy * dy)
      sh.ox, sh.oy = d > EPS and dx / d or 0, d > EPS and dy / d or 0
      sh.cx = sh.x + sh.ox * (Sh.Drift or 0) * s
      sh.cy = sh.y + sh.oy * (Sh.Drift or 0) * s
      sh.dist = math.sqrt((sh.cx - self.nx) ^ 2 + (sh.cy - self.ny) ^ 2)
      sh.way = prism.Random() < 0.5 and -1 or 1
      far = math.max(far, sh.dist)
    end
    for _, sh in ipairs(self.shards) do
      sh.start = Sh.Pull[1] + (Sh.Stagger or 0) * (far > EPS and sh.dist / far or 0)
    end
  end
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

-- square draws a texture as a square of its whole art, size across, about (x, y).
function runProto:square(t, x, y, size)
  local h = size / 2
  self:quad(t, { x = x - h, y = y + h, u = 0, v = 0 }, { x = x - h, y = y - h, u = 0, v = 1 },
    { x = x + h, y = y + h, u = 1, v = 0 }, { x = x + h, y = y - h, u = 1, v = 1 })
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
      self:drawGrowth(t)
    end
    return smoothstep(O.Reveal[1], O.Reveal[2], t)
  end
  if not self.released then
    self:drawShatter(t)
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

function runProto:drawGrowth(t)
  local O, s = self.timing, self.s
  local F = O.Facets
  if F ~= nil then
    local away = smoothstep(F.Away[1], F.Away[2], t)
    local hold = F.Hold or 0
    for _, f in ipairs(self.facets) do
      local tex = f.texture
      local x = (t - f.lit) / F.Flash
      if x < 0 or away >= 1 - EPS then
        tex:Hide()
      else
        -- Up to full as the wave reaches it, then settling to its Hold.
        local strength
        if x < FLASH_RISE then
          strength = x / FLASH_RISE
        elseif x < 1 then
          strength = hold + (1 - hold) * ((1 - x) / (1 - FLASH_RISE)) ^ 2
        else
          strength = hold
        end
        self:tri(tex, f.tri[1], f.tri[2], f.tri[3])
        tint(tex, f.color, strength * (1 - away))
      end
    end
  end
  local Cr = O.Crystals
  if Cr ~= nil then
    local away = smoothstep(Cr.Away[1], Cr.Away[2], t)
    for _, c in ipairs(self.crystals) do
      local tex = c.texture
      local x = (t - c.born) / Cr.Grow
      if x < 0 or away >= 1 - EPS then
        tex:Hide()
      else
        local grown = outBack(clamp01(x), SPRING)
        if grown * c.length < 0.5 then
          tex:Hide()
        else
          self:spike(tex, c.x, c.y, c.angle, c.length * grown, c.width)
          tint(tex, c.color, 1 - away)
        end
      end
    end
  end
  local Ch = O.Chime
  if self.chime ~= nil then
    local x = (t - Ch.At) / Ch.Time
    if x < 0 or x >= 1 - EPS then
      self.chime:Hide()
    else
      self:square(self.chime, self.cx, self.cy, ((Ch.From or 0) + ((Ch.To or 0) - (Ch.From or 0)) * outQuad(x)) * s)
      -- Coming up over its first tenth, never popping on (found by the bug review), then fading as it spreads.
      tint(self.chime, self.chimeColor, math.min(1, x / CHIME_IN) * (1 - x))
    end
  end
  local G = O.Gleam
  if self.gleam ~= nil then
    local x = (t - G.At) / G.Time
    if x < 0 or x >= 1 - EPS then
      self.gleam:Hide()
    else
      self:square(self.gleam, self.cx, self.cy, (G.Size or 0) * s)
      tint(self.gleam, self.gleamColor, flash(x))
    end
  end
end

function runProto:drawShatter(t)
  local C, s = self.timing, self.s
  local Sh = C.Shards
  if Sh ~= nil then
    local strength = smoothstep(Sh.In[1], Sh.In[2], t)
    local crack = smoothstep(Sh.Crack[1], Sh.Crack[2], t) * (Sh.Drift or 0) * s
    local dur = (Sh.Pull[2] - Sh.Pull[1]) - (Sh.Stagger or 0)
    for _, sh in ipairs(self.shards) do
      local tex = sh.texture
      local x = (t - sh.start) / dur
      if strength <= 0 or x >= 1 - EPS then
        tex:Hide()
      else
        -- Cracked apart, then pulled in faster and faster, shrinking and turning, fading into the light at the last.
        local e = x > 0 and x * x * x or 0
        local ox, oy = sh.ox * crack, sh.oy * crack
        local px = sh.x + ox + (self.nx - sh.x - ox) * e
        local py = sh.y + oy + (self.ny - sh.y - oy) * e
        local scale = 1 - e
        local turn = math.rad(Sh.Spin or 0) * e * sh.way
        local c, sn = math.cos(turn) * scale, math.sin(turn) * scale
        local function at(p)
          local dx, dy = p.x - sh.x, p.y - sh.y
          return { x = px + dx * c - dy * sn, y = py + dx * sn + dy * c, u = p.u, v = p.v }
        end
        self:tri(tex, at(sh.tri[1]), at(sh.tri[2]), at(sh.tri[3]))
        tint(tex, sh.color, strength * (1 - smoothstep(FADE_FROM, 1, x)))
      end
    end
  end
  local Na = C.Naaru
  if Na ~= nil then
    local L = Na.Light
    local light = smoothstep(L[1], L[2], t) * (1 - smoothstep(L[3], L[4], t))
    if light <= 0 then
      self.naaru:Hide()
      for _, ray in ipairs(self.rays) do ray.texture:Hide() end
    else
      self:square(self.naaru, self.nx, self.ny, (Na.Size or 0) * s * (1 + PULSE * math.sin(2 * math.pi * (Na.Pulse or 0) * t)))
      tint(self.naaru, self.naaruColor, light)
      local R = Na.Rays
      for _, ray in ipairs(self.rays) do
        self:spike(ray.texture, self.nx, self.ny, ray.angle + math.rad(R.Spin or 0) * t, (R.Length or 0) * s,
          (R.Width or 0) * s)
        tint(ray.texture, ray.color, light)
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
  prism.living[self] = true
  local driver = prism:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      prism:Step(elapsed)
    end)
  end
end

function prism:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

prism.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = prism.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function prism:Step(elapsed)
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
  prism.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(prism.pool, t)
  end
  self.chime, self.gleam, self.naaru = nil, nil, nil
  self.facets, self.crystals, self.shards, self.rays, self.taken = {}, {}, {}, {}, {}
end

prism:Init()
