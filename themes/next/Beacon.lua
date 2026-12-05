local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no beacon then, and HeraldHooks, finding no engine, leaves every panel
-- alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Beacon opens a Next panel forged in gold under a beam of holy light and closes it taken up a pillar of light
-- (Panel.Beacon; the Races - Lightforged Draenei theme; asked: "maybe open is a beam of holy light slamming down and
-- forging the window in gold, and close is it ascending into a pillar of light like a lightforged teleport? be super
-- creative here. go nuts."). The sibling of Herald.lua, Forge.lua, Bloom.lua, Gizmo.lua, Prism.lua, Howl.lua and
-- Rift.lua: the same contract, driven by HeraldHooks, the same means (pooled 1 x 1 quads on its own layer over every
-- panel, their corners moved with SetVertexOffset).
--
-- Opening (Unfold): a beam (Beam) slams down from Above the body onto its bottom over Drop, faster and faster; a sigil
-- (Ring) flares at the body's middle as it lands, growing and turning; molten gold (Trace) runs round the body's edge
-- from its bottom middle up both sides to meet at its top over Run; the body is stamped down in Count plates of its own
-- art (Plates) from the bottom up, each falling Drop to its place, glowing hot (Heat) and cooling once it lands; motes
-- (Motes) rise in the beam; the panel shows over its Reveal as the plates, trace and beam fade (Away, Light).
--
-- Closing (Raise): the body turns to slices of its own art (Slices) over In as the panel fades (Vanish) and hides
-- (Hide); a sigil (Sigil) turns at its middle and a pillar of light (Pillar) comes up from its bottom to Above its top.
-- Then, alone on the driver: each slice rises into the pillar, the lowest first (Stagger), faster and faster (Lift),
-- squeezed toward the pillar (Squeeze) and stretched tall (Stretch), turning to Glow and fading; motes rise in the
-- pillar; the pillar narrows to nothing (Narrow) and a flash (Flash) at the body's top marks it gone.
--
-- A run keeps the theme's spec, its art and its colors as it began. A panel on the left of the screen draws everything
-- mirrored about the middle of its body, the art of what tiles the body kept the right way round. Nothing is drawn
-- past the body's sides or below it; above it, on purpose, only the beam and the pillar (Above its top: light from the
-- sky), the flash at its top and the slices rising into the pillar.
local beacon = {}
ns.Beacon = beacon
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, beacon)

beacon.Random = math.random
beacon.BUDGET = 0.95

beacon.KEYS = { Open = true, Close = true }
beacon.OPEN_KEYS = { Reveal = true, Beam = true, Ring = true, Trace = true, Plates = true, Motes = true }
beacon.BEAM_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Width = true, Above = true,
  Drop = true, Light = true }
beacon.RING_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, At = true, Time = true, Size = true,
  Spin = true }
beacon.TRACE_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Width = true, Run = true,
  Away = true }
beacon.PLATES_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Tile = true,
  Forge = true, Stagger = true, Drop = true, Heat = true, Away = true }
beacon.HEAT_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Cool = true, Tile = true }
beacon.MOTES_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Born = true, Life = true, Rise = true }
beacon.CLOSE_KEYS = { Hide = true, Vanish = true, Slices = true, Pillar = true, Sigil = true, Motes = true,
  Flash = true }
beacon.SLICES_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Tile = true,
  In = true, Rise = true, Stagger = true, Lift = true, Squeeze = true, Stretch = true, Glow = true }
beacon.PILLAR_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Width = true, Above = true,
  Light = true, Narrow = true }
beacon.SIGIL_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Spin = true,
  Light = true }
beacon.FLASH_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, At = true, Size = true, Time = true }

local N, SIZE, WINDOW, NAMES, ENVELOPE = "number", "size", "window", "names", "envelope"
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Beam = "Open.Beam", Ring = "Open.Ring", Trace = "Open.Trace",
    Plates = "Open.Plates", Motes = "Open.Motes" }, kinds = { Reveal = WINDOW } },
  ["Open.Beam"] = { keys = "BEAM_KEYS", kinds = { Alpha = N, Width = N, Above = N, Drop = WINDOW, Light = ENVELOPE } },
  ["Open.Ring"] = { keys = "RING_KEYS", kinds = { Alpha = N, At = N, Time = N, Size = SIZE, Spin = N } },
  ["Open.Trace"] = { keys = "TRACE_KEYS", kinds = { Alpha = N, Width = N, Run = WINDOW, Away = WINDOW } },
  ["Open.Plates"] = { keys = "PLATES_KEYS", parts = { Heat = "Open.Plates.Heat" }, kinds = { Alpha = N, Count = N,
    Tile = N, Forge = WINDOW, Stagger = N, Drop = N, Away = WINDOW } },
  ["Open.Plates.Heat"] = { keys = "HEAT_KEYS", kinds = { Alpha = N, Cool = N, Tile = N } },
  ["Open.Motes"] = { keys = "MOTES_KEYS", kinds = { Colors = NAMES, Alpha = N, Count = N, Size = SIZE, Born = WINDOW,
    Life = N, Rise = N } },
  Close = { keys = "CLOSE_KEYS", parts = { Slices = "Close.Slices", Pillar = "Close.Pillar", Sigil = "Close.Sigil",
    Motes = "Close.Motes", Flash = "Close.Flash" }, kinds = { Hide = N, Vanish = WINDOW } },
  ["Close.Slices"] = { keys = "SLICES_KEYS", kinds = { Alpha = N, Count = N, Tile = N, In = WINDOW, Rise = WINDOW,
    Stagger = N, Lift = N, Squeeze = N, Stretch = N } },
  ["Close.Pillar"] = { keys = "PILLAR_KEYS", kinds = { Alpha = N, Width = N, Above = N, Light = ENVELOPE,
    Narrow = WINDOW } },
  ["Close.Sigil"] = { keys = "SIGIL_KEYS", kinds = { Alpha = N, Size = N, Spin = N, Light = ENVELOPE } },
  ["Close.Motes"] = { keys = "MOTES_KEYS", kinds = { Colors = NAMES, Alpha = N, Count = N, Size = SIZE, Born = WINDOW,
    Life = N, Rise = N } },
  ["Close.Flash"] = { keys = "FLASH_KEYS", kinds = { Alpha = N, At = N, Size = N, Time = N } },
}

local NEEDS = {
  { "Open.Reveal", WINDOW },
  { "Open.Beam.Texture", "texture" }, { "Open.Beam.Width", "positive" }, { "Open.Beam.Above", "nonnegative" },
  { "Open.Beam.Drop", WINDOW }, { "Open.Beam.Light", ENVELOPE },
  { "Open.Ring.Texture", "texture" }, { "Open.Ring.At", "nonnegative" }, { "Open.Ring.Time", "positive" },
  { "Open.Ring.Size", SIZE },
  { "Open.Trace.Texture", "texture" }, { "Open.Trace.Width", "positive" }, { "Open.Trace.Run", WINDOW },
  { "Open.Trace.Away", WINDOW },
  { "Open.Plates.Texture", "texture" }, { "Open.Plates.Count", "whole" }, { "Open.Plates.Tile", "positive?" },
  { "Open.Plates.Forge", WINDOW }, { "Open.Plates.Stagger", "nonnegative?" }, { "Open.Plates.Drop", "nonnegative?" },
  { "Open.Plates.Away", WINDOW },
  { "Open.Plates.Heat.Texture", "texture" }, { "Open.Plates.Heat.Cool", "positive" },
  { "Open.Plates.Heat.Tile", "positive?" },
  { "Open.Motes.Texture", "texture" }, { "Open.Motes.Count", "whole" }, { "Open.Motes.Size", SIZE },
  { "Open.Motes.Born", WINDOW }, { "Open.Motes.Life", "positive" },
  { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW },
  { "Close.Slices.Texture", "texture" }, { "Close.Slices.Count", "whole" }, { "Close.Slices.Tile", "positive?" },
  { "Close.Slices.In", WINDOW }, { "Close.Slices.Rise", WINDOW }, { "Close.Slices.Stagger", "nonnegative?" },
  { "Close.Slices.Lift", N }, { "Close.Slices.Squeeze", "share0?" }, { "Close.Slices.Stretch", "nonnegative?" },
  { "Close.Slices.Glow", "name?" },
  { "Close.Pillar.Texture", "texture" }, { "Close.Pillar.Width", "positive" }, { "Close.Pillar.Above", "nonnegative" },
  { "Close.Pillar.Light", ENVELOPE }, { "Close.Pillar.Narrow", WINDOW },
  { "Close.Sigil.Texture", "texture" }, { "Close.Sigil.Size", "positive" }, { "Close.Sigil.Light", ENVELOPE },
  { "Close.Motes.Texture", "texture" }, { "Close.Motes.Count", "whole" }, { "Close.Motes.Size", SIZE },
  { "Close.Motes.Born", WINDOW }, { "Close.Motes.Life", "positive" },
  { "Close.Flash.Texture", "texture" }, { "Close.Flash.At", "nonnegative" }, { "Close.Flash.Size", "positive" },
  { "Close.Flash.Time", "positive" },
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
  nonnegative = "no less than nothing",
  ["nonnegative?"] = "no less than nothing",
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

-- Check returns what a Panel.Beacon gets wrong, each as "Panel.Beacon.<path>: problem" (unknown keys, non-tables,
-- kinds, what a run needs, motes without the light they rise in, the open's Reveal by BUDGET, the plates covering the
-- body until the panel has shown and landed before they fade, the panel faded out by Hide, the slices covering the
-- panel before it fades and up before they rise, each stagger shorter than its time); empty for one with nothing wrong.
-- Bad data is refused here rather than drawn some way: the hooks turn themselves off for the session on any failure in
-- a run. BetterBags' own Check walks Texture and Color names, not the Colors lists or Glow: tools/spec/beacon_spec.lua
-- resolves every shipped theme's.
---@param spec table
---@return string[]
function beacon:Check(spec)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Beacon." .. path .. ": " .. text)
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
    return { "Panel.Beacon: a table" }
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
  if O and O.Motes ~= nil and O.Beam == nil then
    problem("Open.Motes", "needs Beam: they rise in it")
  end
  -- Each mote is gone by the time the light it rises in has gone out (found by the bug review: motes rose on in the dark).
  local function motesGone(M, light, path, name)
    if type(M) == "table" and type(light) == "table" and fits(WINDOW, M.Born) and type(M.Life) == "number"
      and fits(ENVELOPE, light.Light) and M.Born[2] + M.Life > light.Light[4] + EPS then
      problem(path, "gone, with its Life, by the " .. name .. "'s light's end")
    end
  end
  motesGone(O and O.Motes, O and O.Beam, "Open.Motes.Born", "beam")
  local Pl = O and type(O.Plates) == "table" and O.Plates or nil
  -- The plates cover the body until the panel has shown, and all have landed before they fade (else the bag blinks).
  -- (found by the bug review: fading while the panel came in, the two together let the world through.)
  if Pl and fits(WINDOW, Pl.Away) and fits(WINDOW, O.Reveal) and Pl.Away[1] < O.Reveal[2] then
    problem("Open.Plates.Away", "from no earlier than Reveal's end")
  end
  if Pl and fits(WINDOW, Pl.Away) and fits(WINDOW, Pl.Forge) and Pl.Forge[2] > Pl.Away[1] then
    problem("Open.Plates.Forge", "ends by Away's start")
  end
  if Pl and type(Pl.Stagger) == "number" and Pl.Stagger >= 0 and fits(WINDOW, Pl.Forge)
    and Pl.Stagger >= span(Pl.Forge) then
    problem("Open.Plates.Stagger", "shorter than Forge: each plate needs time of its own")
  end
  local C = type(spec.Close) == "table" and spec.Close or nil
  if C and C.Motes ~= nil and C.Pillar == nil then
    problem("Close.Motes", "needs Pillar: they rise in it")
  end
  motesGone(C and C.Motes, C and C.Pillar, "Close.Motes.Born", "pillar")
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide then
    problem("Close.Vanish", "ends by Hide")
  end
  local Sl = C and type(C.Slices) == "table" and C.Slices or nil
  -- The slices are all up before the panel starts to fade, and none rises before they are (else the bag fades with
  -- too little over it, the world showing through: found by the bug review, or goes while it still shows).
  if Sl and fits(WINDOW, Sl.In) and fits(WINDOW, C.Vanish) and Sl.In[2] > C.Vanish[1] then
    problem("Close.Slices.In", "up by Vanish's start")
  end
  if Sl and fits(WINDOW, Sl.In) and fits(WINDOW, Sl.Rise) and Sl.Rise[1] < Sl.In[2] then
    problem("Close.Slices.Rise", "from no earlier than In's end")
  end
  if Sl and type(Sl.Stagger) == "number" and Sl.Stagger >= 0 and fits(WINDOW, Sl.Rise)
    and Sl.Stagger >= span(Sl.Rise) then
    problem("Close.Slices.Stagger", "shorter than Rise: each slice needs time of its own to rise")
  end
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4
-- How much of its Time a flash takes to come up.
local FLASH_RISE = 0.15
-- How much of its fall a plate takes to come in, and its heat to come up.
local PLATE_IN = 0.25
-- How much of its rise a slice keeps its strength over, then fades into the light.
local FADE_FROM = 0.6

---@class NextBeaconRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesBeaconRun')
end

function beacon:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function beacon:Spec()
  return style.Theme.Panel.Beacon or nil
end

function beacon:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function beacon:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

function beacon:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function beacon:OpenTime()
  return self:OpenLock()
end

function beacon:CloseTime()
  return self:Spec().Close.Hide
end

local function clearOf(S, phase)
  local O = S[phase]
  local clear = 0
  local function last(at)
    clear = math.max(clear, at)
  end
  if O.Motes ~= nil then last(O.Motes.Born[2] + O.Motes.Life) end
  if phase == "Open" then
    last(O.Reveal[2])
    if O.Beam ~= nil then last(O.Beam.Light[4]) end
    if O.Ring ~= nil then last(O.Ring.At + O.Ring.Time) end
    if O.Trace ~= nil then last(O.Trace.Away[2]) end
    if O.Plates ~= nil then last(O.Plates.Away[2]) end
    return clear
  end
  last(O.Hide)
  if O.Slices ~= nil then last(O.Slices.Rise[2]) end
  if O.Pillar ~= nil then last(O.Pillar.Light[4]) end
  if O.Sigil ~= nil then last(O.Sigil.Light[4]) end
  if O.Flash ~= nil then last(O.Flash.At + O.Flash.Time) end
  return clear
end

function beacon:ClearTime(phase)
  return clearOf(self:Spec(), phase)
end

function beacon:Layer()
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
  return range[1] + (range[2] - range[1]) * beacon.Random()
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

-- flash is how strong a flash of light is x of the way through its time: up swiftly, then dying away.
local function flash(x)
  if x < FLASH_RISE then
    return x / FLASH_RISE
  end
  local f = (1 - x) / (1 - FLASH_RISE)
  return f * f
end

local function take(drawLayer, sublevel)
  local t = table.remove(beacon.pool)
  if t == nil then
    local layer = beacon:Layer()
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

function beacon:Begin(panel, phase)
  local S = self:Spec()
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    bottom = top - height,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, clear = clearOf(S, phase), elapsed = 0,
    trace = {}, plates = {}, motes = {}, slices = {}, taken = {},
    -- The panel's strength as it begins: a panel closed part shown is taken up at that strength.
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

-- bands cuts the body into Count bands across it from the bottom up, each with its corners' places on the art and when
-- it starts: Stagger after the first by how far its middle is up the body.
function runProto:bands(spec, first, stagger)
  local out = {}
  local tile = spec.Tile and spec.Tile * self.s
  for i = 1, spec.Count do
    local y0 = self.bottom + (i - 1) * self.h / spec.Count
    local y1 = self.bottom + i * self.h / spec.Count
    local band = { y0 = y0, y1 = y1, y = (y0 + y1) / 2, corners = {} }
    band.start = first + (stagger or 0) * (band.y - self.bottom) / self.h
    local right = self.bodyLeft + self.w
    for _, c in ipairs({ { self.bodyLeft, y1 }, { self.bodyLeft, y0 }, { right, y1 }, { right, y0 } }) do
      local u, v = self:art(c[1], c[2], tile)
      table.insert(band.corners, { x = c[1], y = c[2], u = u, v = v })
    end
    table.insert(out, band)
  end
  return out
end

-- motes lays out Count motes in a column of light Width across at the body's middle (no wider than the body), each
-- born somewhere up the body.
function runProto:addMotes(M, width)
  local names = M.Colors or { "White" }
  for i = 1, M.Count do
    local t = self:take("OVERLAY", 0)
    local size = math.min(between(M.Size) * self.s, self.w, self.h)
    -- Inside the body all its Life (found by the bug review: light rose on past a small bag's top and sides).
    local reach = math.max(0, math.min(width * self.s, self.w) - size) / 2
    local room = math.max(0, self.h - size - (M.Rise or 0) * self.s * M.Life)
    table.insert(self.motes, {
      texture = t, color = paint(t, M, "ADD", names[(i - 1) % #names + 1]),
      x = self.cx + (2 * beacon.Random() - 1) * reach, y = self.bottom + size / 2 + beacon.Random() * room,
      size = size, born = between(M.Born),
    })
  end
end

function runProto:beginOpen()
  local O = self.timing
  if O.Plates ~= nil then
    local Pl = O.Plates
    for _, band in ipairs(self:bands(Pl, Pl.Forge[1], Pl.Stagger)) do
      band.texture = self:take("ARTWORK", 0)
      band.color = paint(band.texture, Pl, "BLEND")
      if Pl.Heat ~= nil then
        band.heat = self:take("ARTWORK", 1)
        band.heatColor = paint(band.heat, Pl.Heat, "ADD")
        -- The heat's own art: every Tile where the plate lies (from the body's left as drawn), else once across it.
        local tile = Pl.Heat.Tile and Pl.Heat.Tile * self.s
        band.heatCorners = {}
        for i, p in ipairs(band.corners) do
          local u, v
          if tile then
            u, v = self:art(p.x, p.y, tile)
          else
            u, v = (i <= 2) and 0 or 1, (i % 2 == 1) and 0 or 1
          end
          band.heatCorners[i] = { x = p.x, y = p.y, u = u, v = v }
        end
      end
      table.insert(self.plates, band)
    end
  end
  if O.Trace ~= nil then
    for i = 1, 6 do
      local t = self:take("ARTWORK", 2)
      self.traceColor = paint(t, O.Trace, "ADD")
      self.trace[i] = t
    end
  end
  if O.Beam ~= nil then
    self.beam = self:take("ARTWORK", 4)
    self.beamColor = paint(self.beam, O.Beam, "ADD")
  end
  if O.Ring ~= nil then
    self.ring = self:take("ARTWORK", 5)
    self.ringColor = paint(self.ring, O.Ring, "ADD")
  end
  if O.Motes ~= nil and O.Beam ~= nil then
    self:addMotes(O.Motes, O.Beam.Width)
  end
end

function runProto:beginClose()
  local C = self.timing
  if C.Slices ~= nil then
    local Sl = C.Slices
    local glow = Sl.Glow and { style:RGBA(Sl.Glow) }
    for _, band in ipairs(self:bands(Sl, Sl.Rise[1], Sl.Stagger)) do
      band.texture = self:take("ARTWORK", 0)
      band.color = paint(band.texture, Sl, "BLEND")
      band.glow = glow or band.color
      table.insert(self.slices, band)
    end
  end
  if C.Sigil ~= nil then
    self.sigil = self:take("ARTWORK", 2)
    self.sigilColor = paint(self.sigil, C.Sigil, "ADD")
  end
  if C.Pillar ~= nil then
    self.pillar = self:take("ARTWORK", 3)
    self.pillarColor = paint(self.pillar, C.Pillar, "ADD")
  end
  if C.Motes ~= nil and C.Pillar ~= nil then
    self:addMotes(C.Motes, C.Pillar.Width)
  end
  if C.Flash ~= nil then
    self.flash = self:take("OVERLAY", 2)
    self.flashColor = paint(self.flash, C.Flash, "ADD")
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

-- rect draws a texture as a rectangle w across and h tall about (x, y), turned by angle (radians).
function runProto:rect(t, x, y, w, h, angle)
  local c, s = math.cos(angle or 0), math.sin(angle or 0)
  local function at(px, py, u, v)
    px, py = px * w / 2, py * h / 2
    return { x = x + px * c - py * s, y = y + px * s + py * c, u = u, v = v }
  end
  self:quad(t, at(-1, 1, 0, 0), at(-1, -1, 0, 1), at(1, 1, 1, 0), at(1, -1, 1, 1))
end

-- band draws a band's texture over its corners (or `corners`, the same places with other art) moved by place(x, y),
-- its art where the band lies at rest.
function runProto:band(t, band, place, corners)
  local c = {}
  for i, p in ipairs(corners or band.corners) do
    local x, y = place(p.x, p.y)
    c[i] = { x = x, y = y, u = p.u, v = p.v }
  end
  self:quad(t, c[1], c[2], c[3], c[4])
end

function runProto:Draw(t)
  local O = self.timing
  if self.phase == "Open" then
    if not self.released then
      self:drawForge(t)
    end
    return smoothstep(O.Reveal[1], O.Reveal[2], t)
  end
  if not self.released then
    self:drawAscent(t)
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

function runProto:drawMotes(M, t)
  for _, m in ipairs(self.motes) do
    local age = t - m.born
    if age < 0 or age >= M.Life - EPS then
      m.texture:Hide()
    else
      self:rect(m.texture, m.x, m.y + (M.Rise or 0) * self.s * age, m.size, m.size)
      tint(m.texture, m.color, math.sin(math.pi * age / M.Life) * self.strength)
    end
  end
end

-- drawTrace draws the molten gold run d along each side of the body's edge, Width in: from the bottom's middle along
-- the bottom, up the side and along the top to its middle.
function runProto:drawTrace(Tr, t)
  local m = Tr.Width * self.s / 2
  -- Along each side's half of the band: half the bottom, the side between, half the top.
  local d = smoothstep(Tr.Run[1], Tr.Run[2], t) * (self.w + self.h - 4 * m)
  local away = 1 - smoothstep(Tr.Away[1], Tr.Away[2], t)
  local top, bottom = self.bodyTop - m, self.bottom + m
  for side = 0, 1 do
    local outer = side == 0 and self.bodyLeft or self.bodyLeft + self.w
    local edge = side == 0 and self.bodyLeft + m or self.bodyLeft + self.w - m
    -- Along the bottom out to the body's edge, up the side between the two, along the top in from the edge: the band
    -- Width in, each point once (found by the bug review: the corners were left out and the inner squares lit twice).
    local legs = { { { self.cx, bottom }, { outer, bottom } }, { { edge, bottom + m }, { edge, top - m } },
      { { outer, top }, { self.cx, top } } }
    local left = d
    for k = 1, 3 do
      local tex = self.trace[side * 3 + k]
      local a, b = legs[k][1], legs[k][2]
      local dx, dy = b[1] - a[1], b[2] - a[2]
      local length = math.sqrt(dx * dx + dy * dy)
      local run = math.min(math.max(left, 0), length)
      left = left - length
      if away <= 0 or run < 0.5 then
        tex:Hide()
      else
        local ux, uy = dx / length, dy / length
        self:rect(tex, a[1] + ux * run / 2, a[2] + uy * run / 2, run, 2 * m, math.atan2(dy, dx))
        tint(tex, self.traceColor, away)
      end
    end
  end
end

function runProto:drawForge(t)
  local O, s = self.timing, self.s
  local Pl = O.Plates
  if Pl ~= nil then
    local dur = span(Pl.Forge) - (Pl.Stagger or 0)
    local away = 1 - smoothstep(Pl.Away[1], Pl.Away[2], t)
    for _, p in ipairs(self.plates) do
      local x = (t - p.start) / dur
      if x < 0 or away <= 0 then
        p.texture:Hide()
        if p.heat then p.heat:Hide() end
      else
        -- Coming down from Drop above, faster and faster, to its place.
        local k = clamp01(x)
        -- No higher than the body's top (found by the bug review: the top plate fell in over the world above it).
        local dy = math.min((Pl.Drop or 0) * s, self.bodyTop - p.y1) * (1 - k * k)
        -- Its foot where it lands, its top dy above its place: stretched as it slams down, so no gap opens under it
        -- (a plate slid down left the world showing between it and the one below).
        local place = function(px, py) return px, py + dy * (py - p.y0) / (p.y1 - p.y0) end
        self:band(p.texture, p, place)
        local come = smoothstep(0, PLATE_IN, x)
        tint(p.texture, p.color, come * away)
        if p.heat then
          local landed = p.start + dur
          local heat = come * (1 - smoothstep(landed, landed + Pl.Heat.Cool, t)) * away
          if heat <= 0 then
            p.heat:Hide()
          else
            self:band(p.heat, p, place, p.heatCorners)
            tint(p.heat, p.heatColor, heat)
          end
        end
      end
    end
  end
  if O.Trace ~= nil then
    self:drawTrace(O.Trace, t)
  end
  local Bm = O.Beam
  if Bm ~= nil then
    local light = envelope(Bm.Light, t)
    local top = self.bodyTop + Bm.Above * s
    local x = clamp01((t - Bm.Drop[1]) / span(Bm.Drop))
    -- Slamming down: x cubed of the way from its top to the body's bottom.
    local foot = top - (top - self.bottom) * x * x * x
    if light <= 0 or top - foot < 0.5 then
      self.beam:Hide()
    else
      self:rect(self.beam, self.cx, (top + foot) / 2, math.min(Bm.Width * s, self.w), top - foot)
      tint(self.beam, self.beamColor, light)
    end
  end
  local R = O.Ring
  if R ~= nil then
    local x = (t - R.At) / R.Time
    if x < 0 or x >= 1 - EPS then
      self.ring:Hide()
    else
      -- No wider or taller than the body (found by the bug review: past a small bag's sides, over a bag beside it).
      local size = math.min((R.Size[1] + (R.Size[2] - R.Size[1]) * outCubic(x)) * s, self.w, self.h)
      self:rect(self.ring, self.cx, self.cy, size, size, math.rad(R.Spin or 0) * (t - R.At))
      tint(self.ring, self.ringColor, flash(x))
    end
  end
  if O.Motes ~= nil then
    self:drawMotes(O.Motes, t)
  end
end

function runProto:drawAscent(t)
  local C, s = self.timing, self.s
  local Sl = C.Slices
  if Sl ~= nil then
    local come = smoothstep(Sl.In[1], Sl.In[2], t)
    local dur = span(Sl.Rise) - (Sl.Stagger or 0)
    local squeeze, stretch = Sl.Squeeze or 1, Sl.Stretch or 0
    for _, sl in ipairs(self.slices) do
      local x = (t - sl.start) / dur
      if come <= 0 or x >= 1 - EPS then
        sl.texture:Hide()
      else
        -- Faster and faster: e of the way up, squeezed toward the middle and stretched tall about its own middle.
        local e = x > 0 and x * x or 0
        local up = Sl.Lift * s * e
        local across = 1 - (1 - squeeze) * e
        local tall = 1 + stretch * e
        self:band(sl.texture, sl, function(px, py)
          return self.cx + (px - self.cx) * across, sl.y + up + (py - sl.y) * tall
        end)
        local c, g = sl.color, sl.glow
        local color = { c[1] + (g[1] - c[1]) * e, c[2] + (g[2] - c[2]) * e, c[3] + (g[3] - c[3]) * e, c[4] }
        tint(sl.texture, color, come * self.strength * (1 - smoothstep(FADE_FROM, 1, x)))
      end
    end
  end
  local Sg = C.Sigil
  if Sg ~= nil then
    local light = envelope(Sg.Light, t)
    if light <= 0 then
      self.sigil:Hide()
    else
      local size = math.min(Sg.Size * s, self.w, self.h)
      self:rect(self.sigil, self.cx, self.cy, size, size, math.rad(Sg.Spin or 0) * t)
      tint(self.sigil, self.sigilColor, light * self.strength)
    end
  end
  local P = C.Pillar
  if P ~= nil then
    local light = envelope(P.Light, t)
    local width = math.min(P.Width * s, self.w) * (1 - smoothstep(P.Narrow[1], P.Narrow[2], t))
    local top = self.bodyTop + P.Above * s
    if light <= 0 or width < 0.5 then
      self.pillar:Hide()
    else
      self:rect(self.pillar, self.cx, (top + self.bottom) / 2, width, top - self.bottom)
      tint(self.pillar, self.pillarColor, light * self.strength)
    end
  end
  if C.Motes ~= nil then
    self:drawMotes(C.Motes, t)
  end
  local F = C.Flash
  if F ~= nil then
    local x = (t - F.At) / F.Time
    if x < 0 or x >= 1 - EPS then
      self.flash:Hide()
    else
      local size = math.min(F.Size * s, self.w)
      self:rect(self.flash, self.cx, self.bodyTop, size, size)
      tint(self.flash, self.flashColor, flash(x) * self.strength)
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
  beacon.living[self] = true
  local driver = beacon:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      beacon:Step(elapsed)
    end)
  end
end

function beacon:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

beacon.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = beacon.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function beacon:Step(elapsed)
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
  beacon.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(beacon.pool, t)
  end
  self.beam, self.ring, self.pillar, self.sigil, self.flash = nil, nil, nil, nil, nil
  self.trace, self.plates, self.motes, self.slices, self.taken = {}, {}, {}, {}, {}
end

beacon:Init()
