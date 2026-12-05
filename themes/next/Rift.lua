local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no rift then, and HeraldHooks, finding no engine, leaves every panel alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Rift opens a Next panel torn out of a void rift and closes it swallowed by a black hole (Panel.Rift; the Races -
-- Void Elf theme; asked: "maybe open is the window tearing out of a void rift with whispering tendrils, and close is it
-- collapsing into a singularity and being swallowed by a black hole? be super creative here. go nuts."). The sibling of
-- Herald.lua, Forge.lua, Bloom.lua, Gizmo.lua, Prism.lua and Howl.lua: the same contract, driven by HeraldHooks, the
-- same means (pooled 1 x 1 quads on its own layer over every panel, their corners moved with SetVertexOffset; a triangle
-- is a quad with its fourth corner on its third, as BetterBags' NextShatter draws its shards).
--
-- Opening (Unfold): a rift (Rift) tears open down the body's middle over Tear, Height of the body tall and Width across;
-- tendrils (Tendrils) reach out of it to either side, growing to their length, curling (Curl) and waving (Wave, Speed);
-- whispers (Whispers: runes, one of Frames each) drift out of it, each in and out over its Life; and the window is pulled
-- out of it in Count strips of its own art (Strips), each unrolling from the slit to its place over Unfurl, the nearest
-- the middle first (Stagger), as the panel shows over its Reveal and the strips, tendrils and rift fade (Away, Light).
--
-- Closing (Raise): the body turns to pieces of its own art (Pieces: triangles tiling it) over In as the panel fades
-- (Vanish) and hides (Hide); a black hole (Hole) opens at its middle, a disk (Disk) spinning round it. Then, alone on the
-- driver: each piece spirals into the hole over Pull (Swirl degrees round, faster and faster), the nearest first
-- (Stagger), stretched toward it (Stretch) and shrinking across, gone as it arrives; the hole collapses with its light and
-- a flash (Flash) marks it.
--
-- A run keeps the theme's spec, its art and its colors as it began. A panel on the left of the screen draws everything
-- mirrored about the middle of its body, the art of what tiles the body kept the right way round.
local rift = {}
ns.Rift = rift
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, rift)

rift.Random = math.random
rift.BUDGET = 0.95

rift.KEYS = { Open = true, Close = true }
rift.OPEN_KEYS = { Reveal = true, Rift = true, Strips = true, Tendrils = true, Whispers = true }
rift.TEAR_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Width = true, Height = true, Tear = true,
  Light = true }
rift.STRIPS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Tile = true,
  Unfurl = true, Stagger = true, Away = true }
rift.TENDRILS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Length = true,
  Width = true, Segments = true, Born = true, Grow = true, Curl = true, Wave = true, Speed = true, Away = true }
rift.WHISPERS_KEYS = { Texture = true, Frames = true, Colors = true, Alpha = true, BlendMode = true, Count = true,
  Size = true, Born = true, Life = true, Drift = true }
rift.CLOSE_KEYS = { Hide = true, Vanish = true, Pieces = true, Hole = true, Disk = true, Flash = true }
rift.PIECES_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Cells = true, Jitter = true,
  Tile = true, In = true, Pull = true, Stagger = true, Swirl = true, Stretch = true }
rift.HOLE_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Light = true }
rift.DISK_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Spin = true, Light = true }
rift.FLASH_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, At = true, Size = true, Time = true }

local N, SIZE, WINDOW, NAMES, ENVELOPE = "number", "size", "window", "names", "envelope"
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Rift = "Open.Rift", Strips = "Open.Strips", Tendrils = "Open.Tendrils",
    Whispers = "Open.Whispers" }, kinds = { Reveal = WINDOW } },
  ["Open.Rift"] = { keys = "TEAR_KEYS", kinds = { Alpha = N, Width = N, Height = N, Tear = WINDOW, Light = ENVELOPE } },
  ["Open.Strips"] = { keys = "STRIPS_KEYS", kinds = { Alpha = N, Count = N, Tile = N, Unfurl = WINDOW, Stagger = N,
    Away = WINDOW } },
  ["Open.Tendrils"] = { keys = "TENDRILS_KEYS", kinds = { Alpha = N, Count = N, Length = SIZE, Width = N, Segments = N,
    Born = WINDOW, Grow = N, Curl = N, Wave = N, Speed = N, Away = WINDOW } },
  ["Open.Whispers"] = { keys = "WHISPERS_KEYS", kinds = { Frames = N, Colors = NAMES, Alpha = N, Count = N, Size = SIZE,
    Born = WINDOW, Life = N, Drift = N } },
  Close = { keys = "CLOSE_KEYS", parts = { Pieces = "Close.Pieces", Hole = "Close.Hole", Disk = "Close.Disk",
    Flash = "Close.Flash" }, kinds = { Hide = N, Vanish = WINDOW } },
  ["Close.Pieces"] = { keys = "PIECES_KEYS", kinds = { Alpha = N, Cells = N, Jitter = N, Tile = N, In = WINDOW,
    Pull = WINDOW, Stagger = N, Swirl = N, Stretch = N } },
  ["Close.Hole"] = { keys = "HOLE_KEYS", kinds = { Alpha = N, Size = N, Light = ENVELOPE } },
  ["Close.Disk"] = { keys = "DISK_KEYS", kinds = { Alpha = N, Size = N, Spin = N, Light = ENVELOPE } },
  ["Close.Flash"] = { keys = "FLASH_KEYS", kinds = { Alpha = N, At = N, Size = N, Time = N } },
}

local NEEDS = {
  { "Open.Reveal", WINDOW },
  { "Open.Rift.Texture", "texture" }, { "Open.Rift.Width", "positive" }, { "Open.Rift.Height", "share" },
  { "Open.Rift.Tear", WINDOW }, { "Open.Rift.Light", ENVELOPE },
  { "Open.Strips.Texture", "texture" }, { "Open.Strips.Count", "whole" }, { "Open.Strips.Tile", "positive?" },
  { "Open.Strips.Unfurl", WINDOW }, { "Open.Strips.Stagger", "nonnegative?" }, { "Open.Strips.Away", WINDOW },
  { "Open.Tendrils.Texture", "texture" }, { "Open.Tendrils.Count", "whole" }, { "Open.Tendrils.Length", SIZE },
  { "Open.Tendrils.Width", "positive" }, { "Open.Tendrils.Segments", "whole" }, { "Open.Tendrils.Born", WINDOW },
  { "Open.Tendrils.Grow", "positive" }, { "Open.Tendrils.Away", WINDOW },
  { "Open.Whispers.Texture", "texture" }, { "Open.Whispers.Frames", "whole?" }, { "Open.Whispers.Count", "whole" },
  { "Open.Whispers.Size", SIZE }, { "Open.Whispers.Born", WINDOW }, { "Open.Whispers.Life", "positive" },
  { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW },
  { "Close.Pieces.Texture", "texture" }, { "Close.Pieces.Cells", "cells" }, { "Close.Pieces.Jitter", "jitter" },
  { "Close.Pieces.Tile", "positive?" }, { "Close.Pieces.In", WINDOW }, { "Close.Pieces.Pull", WINDOW },
  { "Close.Pieces.Stagger", "nonnegative?" }, { "Close.Pieces.Stretch", "nonnegative?" },
  { "Close.Hole.Texture", "texture" }, { "Close.Hole.Size", "positive" }, { "Close.Hole.Light", ENVELOPE },
  { "Close.Disk.Texture", "texture" }, { "Close.Disk.Size", "positive" }, { "Close.Disk.Light", ENVELOPE },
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
  ["whole?"] = "a whole number more than nothing",
  positive = "more than nothing",
  ["positive?"] = "more than nothing",
  nonnegative = "no less than nothing",
  ["nonnegative?"] = "no less than nothing",
  share = "a share of the body, more than nothing, up to 1",
  cells = "at least 8",
  jitter = "from 0 to under 0.45 of a cell",
  texture = "a texture",
}

-- A cell's inner corners move at most this share of a cell: further, and its triangles could fold over (as NextShatter).
local MAX_JITTER = 0.45
-- The least cell a mesh is cut in: a full bag in cells of 8 is about 14,000 triangles.
local MIN_CELLS = 8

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
  elseif kind == "whole?" then
    return v == nil or (type(v) == "number" and v >= 1 and v == math.floor(v))
  elseif kind == "positive" then
    return type(v) == "number" and v > 0
  elseif kind == "positive?" then
    return v == nil or (type(v) == "number" and v > 0)
  elseif kind == "nonnegative" then
    return type(v) == "number" and v >= 0
  elseif kind == "nonnegative?" then
    return v == nil or (type(v) == "number" and v >= 0)
  elseif kind == "cells" then
    -- Smaller cells cut the body into more triangles than any client should draw (found by the bug review).
    return type(v) == "number" and v >= MIN_CELLS
  elseif kind == "share" then
    return type(v) == "number" and v > 0 and v <= 1
  elseif kind == "jitter" then
    return v == nil or (type(v) == "number" and v >= 0 and v < MAX_JITTER)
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

-- Check returns what a Panel.Rift gets wrong, each as "Panel.Rift.<path>: problem" (unknown keys, non-tables, kinds,
-- what a run needs, what comes out of the rift without one, the open's Reveal by BUDGET, the panel faded out by Hide,
-- the pieces covering the panel before it fades and up before they fall, each stagger shorter than its time); empty for
-- one with nothing wrong. Bad data is refused here rather than drawn some way: the hooks turn themselves off for the
-- session on any failure in a run. BetterBags' own Check walks Texture and Color names, not the Colors lists:
-- tools/spec/rift_spec.lua resolves every shipped theme's.
---@param spec table
---@return string[]
function rift:Check(spec)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Rift." .. path .. ": " .. text)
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
    return { "Panel.Rift: a table" }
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
  if O and O.Rift == nil then
    for _, part in ipairs({ "Strips", "Tendrils", "Whispers" }) do
      if O[part] ~= nil then
        problem("Open." .. part, "needs Rift: it comes out of the rift")
      end
    end
  end
  local St = O and type(O.Strips) == "table" and O.Strips or nil
  -- The strips cover the body until the panel has shown (found by the bug review: gone sooner, the bag blinks).
  if St and fits(WINDOW, St.Away) and fits(WINDOW, O.Reveal) and St.Away[2] < O.Reveal[2] then
    problem("Open.Strips.Away", "ends no earlier than Reveal")
  end
  if St and type(St.Stagger) == "number" and St.Stagger >= 0 and fits(WINDOW, St.Unfurl)
    and St.Stagger >= span(St.Unfurl) then
    problem("Open.Strips.Stagger", "shorter than Unfurl: each strip needs time of its own")
  end
  local C = type(spec.Close) == "table" and spec.Close or nil
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide then
    problem("Close.Vanish", "ends by Hide")
  end
  local P = C and type(C.Pieces) == "table" and C.Pieces or nil
  -- The pieces cover the panel before it starts to fade and are all there by the time it hides, and none is pulled in
  -- before they are (else the bag blinks out, fades with nothing over it, or goes while it still shows).
  if P and fits(WINDOW, P.In) and fits(WINDOW, C.Vanish) and type(C.Hide) == "number"
    and (P.In[1] > C.Vanish[1] or P.In[2] > C.Hide) then
    problem("Close.Pieces.In", "from no later than Vanish's start to no later than Hide")
  end
  if P and fits(WINDOW, P.In) and fits(WINDOW, P.Pull) and P.Pull[1] < P.In[2] then
    problem("Close.Pieces.Pull", "from no earlier than In's end")
  end
  if P and type(P.Stagger) == "number" and P.Stagger >= 0 and fits(WINDOW, P.Pull) and P.Stagger >= span(P.Pull) then
    problem("Close.Pieces.Stagger", "shorter than Pull: each piece needs time of its own to fall in")
  end
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4
-- How much of its Time a flash takes to come up.
local FLASH_RISE = 0.15
-- How much of its pull a piece keeps its strength over, then fades into the hole.
local FADE_FROM = 0.85
-- How dark a piece grows as it falls in (its color times 1 less this at the hole).
local DARKEN = 0.6
-- A tendril's tip, as a share of its Width (never a point: a quad that is no shape has no way round).
local TIP = 0.15
-- How far a tendril leans either way of straight out, in degrees, and a whisper's way from it.
local LEAN, WHISPER_LEAN = 25, 40
-- How fast a wave runs down a tendril: radians of phase from one segment to the next.
local WAVE_STEP = 0.7
-- How many phases of its wave a tendril is fitted inside the body at (the wave's place between them is near enough).
local FIT_PHASES = 24
local EPS = 1e-6

---@class NextRiftRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesRiftRun')
end

function rift:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function rift:Spec()
  return style.Theme.Panel.Rift or nil
end

function rift:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function rift:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

function rift:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function rift:OpenTime()
  return self:OpenLock()
end

function rift:CloseTime()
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
    if O.Rift ~= nil then last(O.Rift.Light[4]) end
    if O.Strips ~= nil then last(O.Strips.Away[2]) end
    if O.Tendrils ~= nil then last(O.Tendrils.Away[2]) end
    if O.Whispers ~= nil then last(O.Whispers.Born[2] + O.Whispers.Life) end
    return clear
  end
  last(O.Hide)
  if O.Pieces ~= nil then last(O.Pieces.Pull[2]) end
  if O.Hole ~= nil then last(O.Hole.Light[4]) end
  if O.Disk ~= nil then last(O.Disk.Light[4]) end
  if O.Flash ~= nil then last(O.Flash.At + O.Flash.Time) end
  return clear
end

function rift:ClearTime(phase)
  return clearOf(self:Spec(), phase)
end

function rift:Layer()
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
  return range[1] + (range[2] - range[1]) * rift.Random()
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
  local t = table.remove(rift.pool)
  if t == nil then
    local layer = rift:Layer()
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

local function tint(t, c, strength, light)
  local l = light or 1
  t:SetVertexColor(c[1] * l, c[2] * l, c[3] * l, c[4] * strength)
end

function rift:Begin(panel, phase)
  local S = self:Spec()
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, clear = clearOf(S, phase), elapsed = 0,
    strips = {}, tendrils = {}, whispers = {}, pieces = {}, taken = {},
    -- The panel's strength as it begins: a panel closed part shown is swallowed at that strength.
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

-- art returns a point's place on art tiling the body: Tile units to a repeat (else the body's share) from where the
-- panel's own fill starts on the screen, its top left (BetterBags next/panel.lua panelProto:FillRect: it reaches
-- OVERREACH past a docked body's screen-edge side, and the client tiles the fill's art from its own corner), else the
-- body's, as drawn, so a mirrored panel's art is the right way round and the strips and pieces hand over to the fill
-- seamlessly.
function runProto:art(x, y, tile)
  local fl, ft = self.fillLeft or self.bodyLeft, self.fillTop or self.bodyTop
  local fromLeft = (self.mirrored and 2 * self.axis - x or x) - fl
  return fromLeft / (tile or self.w), (ft - y) / (tile or self.h)
end

-- onRift returns a place on the rift's line, at random along as much of it as has torn by `born` (found by the bug
-- review: rooted along its whole height, tendrils and runes born early came out of the void past its tips).
function runProto:onRift(Rf, born)
  local torn = Rf.Height * smoothstep(Rf.Tear[1], Rf.Tear[2], born)
  return self.cx, self.cy + (2 * rift.Random() - 1) * torn * self.h / 2
end

-- spine returns a tendril's joints as offsets from its root, grown to `length`, its wave at phase `wave` (radians).
local function spine(td, Td, length, wave)
  local n = Td.Segments
  local base = (td.way > 0 and 0 or math.pi) + td.lean
  local pts, x, y = {}, 0, 0
  for j = 1, n do
    local share = j / n
    local angle = base + td.way * td.curl * math.rad(Td.Curl or 0) * share
      + math.rad(Td.Wave or 0) * share * math.sin(wave - j * WAVE_STEP)
    x, y = x + math.cos(angle) * length / n, y + math.sin(angle) * length / n
    pts[j] = { x, y }
  end
  return pts
end

-- fit shortens a tendril until its spine stays inside the body, half its width in, at every phase of its wave (found
-- by the bug review: on a small bag they reached over the world and the bag beside it).
function runProto:fit(td, Td)
  local margin = Td.Width * self.s / 2
  local l, r = self.bodyLeft + margin, self.bodyLeft + self.w - margin
  local b, t = self.bodyTop - self.h + margin, self.bodyTop - margin
  local k = 1
  for q = 0, FIT_PHASES - 1 do
    for _, p in ipairs(spine(td, Td, td.length, 2 * math.pi * q / FIT_PHASES)) do
      if p[1] > EPS then k = math.min(k, (r - td.x) / p[1]) end
      if p[1] < -EPS then k = math.min(k, (l - td.x) / p[1]) end
      if p[2] > EPS then k = math.min(k, (t - td.y) / p[2]) end
      if p[2] < -EPS then k = math.min(k, (b - td.y) / p[2]) end
    end
  end
  td.length = td.length * math.max(0, k)
end

function runProto:beginOpen()
  local O, s = self.timing, self.s
  local Rf = O.Rift
  if Rf == nil then
    return
  end
  self.rift = self:take("ARTWORK", 3)
  self.riftColor = paint(self.rift, Rf, "ADD")
  local St = O.Strips
  if St ~= nil then
    local tile = St.Tile and St.Tile * s
    local stagger = St.Stagger or 0
    for i = 1, St.Count do
      local x0 = self.bodyLeft + (i - 1) * self.w / St.Count
      local x1 = self.bodyLeft + i * self.w / St.Count
      local t = self:take("ARTWORK", 0)
      local strip = { texture = t, color = paint(t, St, "BLEND"), x0 = x0, x1 = x1, x = (x0 + x1) / 2 }
      -- The nearer the middle, the sooner it comes out.
      strip.start = St.Unfurl[1] + stagger * math.abs(strip.x - self.cx) / (self.w / 2)
      strip.corners = {}
      for _, c in ipairs({ { x0, self.bodyTop }, { x0, self.bodyTop - self.h }, { x1, self.bodyTop },
        { x1, self.bodyTop - self.h } }) do
        local u, v = self:art(c[1], c[2], tile)
        table.insert(strip.corners, { x = c[1], y = c[2], u = u, v = v })
      end
      table.insert(self.strips, strip)
    end
  end
  local Td = O.Tendrils
  if Td ~= nil then
    for _ = 1, Td.Count do
      local born = between(Td.Born)
      local x, y = self:onRift(Rf, born)
      local way = rift.Random() < 0.5 and -1 or 1
      local tendril = {
        x = x, y = y, way = way, length = between(Td.Length) * s, born = born,
        lean = math.rad(LEAN) * (2 * rift.Random() - 1), curl = rift.Random() < 0.5 and -1 or 1,
        phase = rift.Random(), segments = {},
      }
      self:fit(tendril, Td)
      local color
      for _ = 1, Td.Segments do
        local t = self:take("ARTWORK", 2)
        color = paint(t, Td, "BLEND")
        table.insert(tendril.segments, t)
      end
      tendril.color = color
      table.insert(self.tendrils, tendril)
    end
  end
  local Wh = O.Whispers
  if Wh ~= nil then
    local names = Wh.Colors or { "White" }
    for i = 1, Wh.Count do
      local born = between(Wh.Born)
      local x, y = self:onRift(Rf, born)
      local way = rift.Random() < 0.5 and -1 or 1
      local t = self:take("OVERLAY", 0)
      table.insert(self.whispers, {
        texture = t, color = paint(t, Wh, "ADD", names[(i - 1) % #names + 1]), x = x, y = y, way = way,
        angle = (way > 0 and 0 or math.pi) + math.rad(WHISPER_LEAN) * (2 * rift.Random() - 1),
        size = between(Wh.Size) * s, born = born,
        frame = math.floor(rift.Random() * (Wh.Frames or 1)) + 1,
      })
    end
  end
end

-- mesh cuts the body into a grid of cells about Cells across (at the panel's scale), its inner corners moved up to
-- Jitter of a cell (those on an edge only along it, the four corners still), each cell into two triangles across
-- alternate diagonals: triangles tiling the body exactly, each corner with its place on the art.
function runProto:mesh(P)
  local cell = P.Cells * self.s
  local cols = math.max(1, math.floor(self.w / cell + 0.5))
  local rows = math.max(1, math.floor(self.h / cell + 0.5))
  local cw, ch = self.w / cols, self.h / rows
  local jitter = P.Jitter or 0
  local tile = P.Tile and P.Tile * self.s
  local grid = {}
  for j = 0, rows do
    grid[j] = {}
    for i = 0, cols do
      local x, y = self.bodyLeft + i * cw, self.bodyTop - j * ch
      if i > 0 and i < cols then
        x = x + (2 * rift.Random() - 1) * jitter * cw
      end
      if j > 0 and j < rows then
        y = y + (2 * rift.Random() - 1) * jitter * ch
      end
      local u, v = self:art(x, y, tile)
      grid[j][i] = { x = x, y = y, u = u, v = v }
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

function runProto:beginClose()
  local C = self.timing
  if C.Disk ~= nil then
    self.disk = self:take("ARTWORK", 5)
    self.diskColor = paint(self.disk, C.Disk, "ADD")
  end
  if C.Hole ~= nil then
    self.hole = self:take("OVERLAY", 0)
    self.holeColor = paint(self.hole, C.Hole, "BLEND")
  end
  if C.Flash ~= nil then
    self.flash = self:take("OVERLAY", 2)
    self.flashColor = paint(self.flash, C.Flash, "ADD")
  end
  local P = C.Pieces
  if P ~= nil then
    local far = 0
    for _, tri in ipairs(self:mesh(P)) do
      local t = self:take("ARTWORK", 0)
      local x = (tri[1].x + tri[2].x + tri[3].x) / 3
      local y = (tri[1].y + tri[2].y + tri[3].y) / 3
      local r = math.sqrt((x - self.cx) ^ 2 + (y - self.cy) ^ 2)
      far = math.max(far, r)
      table.insert(self.pieces, { texture = t, color = paint(t, P, "BLEND"), tri = tri, x = x, y = y, r = r,
        th = math.atan2(y - self.cy, x - self.cx) })
    end
    -- The nearest the hole falls in first.
    for _, p in ipairs(self.pieces) do
      p.start = P.Pull[1] + (P.Stagger or 0) * (far > EPS and p.r / far or 0)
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

-- rect draws a texture as a rectangle w across and h tall about (x, y), turned by angle (radians), its art across u0 to
-- u1.
function runProto:rect(t, x, y, w, h, angle, u0, u1)
  local c, s = math.cos(angle or 0), math.sin(angle or 0)
  u0, u1 = u0 or 0, u1 or 1
  local function at(px, py, u, v)
    px, py = px * w / 2, py * h / 2
    return { x = x + px * c - py * s, y = y + px * s + py * c, u = u, v = v }
  end
  self:quad(t, at(-1, 1, u0, 0), at(-1, -1, u0, 1), at(1, 1, u1, 0), at(1, -1, u1, 1))
end

function runProto:Draw(t)
  local O = self.timing
  if self.phase == "Open" then
    if not self.released then
      self:drawTear(t)
    end
    return smoothstep(O.Reveal[1], O.Reveal[2], t)
  end
  if not self.released then
    self:drawHole(t)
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

function runProto:drawTear(t)
  local O, s = self.timing, self.s
  local Rf = O.Rift
  if Rf == nil then
    return
  end
  local light = envelope(Rf.Light, t)
  local e = smoothstep(Rf.Tear[1], Rf.Tear[2], t)
  local height, width = Rf.Height * self.h * e, Rf.Width * s * e * e
  if light <= 0 or height < 0.5 or width < 0.5 then
    self.rift:Hide()
  else
    self:rect(self.rift, self.cx, self.cy, width, height)
    tint(self.rift, self.riftColor, light)
  end
  local St = O.Strips
  if St ~= nil then
    local dur = span(St.Unfurl) - (St.Stagger or 0)
    local away = 1 - smoothstep(St.Away[1], St.Away[2], t)
    for _, strip in ipairs(self.strips) do
      local x = (t - strip.start) / dur
      local ex = outCubic(clamp01(x))
      if x < 0 or away <= 0 or (strip.x1 - strip.x0) * ex < 0.5 then
        strip.texture:Hide()
      else
        -- Pulled out of the slit: across from the middle line, and from the rift's height to the body's.
        local ey = Rf.Height + (1 - Rf.Height) * ex
        local c = {}
        for i, p in ipairs(strip.corners) do
          c[i] = { x = self.cx + (p.x - self.cx) * ex, y = self.cy + (p.y - self.cy) * ey, u = p.u, v = p.v }
        end
        self:quad(strip.texture, c[1], c[2], c[3], c[4])
        tint(strip.texture, strip.color, away)
      end
    end
  end
  local Td = O.Tendrils
  if Td ~= nil then
    local away = 1 - smoothstep(Td.Away[1], Td.Away[2], t)
    for _, td in ipairs(self.tendrils) do
      local grown = outCubic(clamp01((t - td.born) / Td.Grow))
      if t < td.born or away <= 0 or td.length * grown < 0.5 then
        for _, seg in ipairs(td.segments) do seg:Hide() end
      else
        self:drawTendril(td, Td, t, grown, away)
      end
    end
  end
  local Wh = O.Whispers
  if Wh ~= nil then
    local frames = Wh.Frames or 1
    for _, w in ipairs(self.whispers) do
      local age = t - w.born
      if age < 0 or age >= Wh.Life - EPS then
        w.texture:Hide()
      else
        local d = (Wh.Drift or 0) * s * age
        self:rect(w.texture, w.x + math.cos(w.angle) * d, w.y + math.sin(w.angle) * d, w.size, w.size, 0,
          (w.frame - 1) / frames, w.frame / frames)
        tint(w.texture, w.color, math.sin(math.pi * age / Wh.Life))
      end
    end
  end
end

-- drawTendril draws a tendril as Segments quads along a curve from its root out to its side: each segment turned a little
-- more (Curl over its length), a wave running down it (Wave degrees at its tip, Speed a second), tapering from Width to
-- a tip, its art upright (base, v 1, at its root).
function runProto:drawTendril(td, Td, t, grown, away)
  local n = Td.Segments
  local offsets = spine(td, Td, td.length * grown, 2 * math.pi * ((Td.Speed or 0) * t + td.phase))
  local pts = { { x = td.x, y = td.y } }
  local dirs = {}
  for j = 1, n do
    pts[j + 1] = { x = td.x + offsets[j][1], y = td.y + offsets[j][2] }
    local dx, dy = pts[j + 1].x - pts[j].x, pts[j + 1].y - pts[j].y
    local l = math.sqrt(dx * dx + dy * dy)
    dirs[j] = l > EPS and { dx / l, dy / l } or { td.way, 0 }
  end
  -- Across each joint: the mean of the segments either side of it.
  local function across(k)
    local a, b = dirs[math.max(1, k)], dirs[math.min(n, k + 1)]
    local dx, dy = a[1] + b[1], a[2] + b[2]
    local l = math.sqrt(dx * dx + dy * dy)
    if l < EPS then
      dx, dy, l = a[1], a[2], 1
    end
    return -dy / l, dx / l
  end
  -- As wide as it has grown (found by the bug review: full width on a sliver of length, its segments folded over).
  local width = Td.Width * self.s * grown
  local function half(k)
    return width * (1 - (1 - TIP) * k / n) / 2
  end
  for j = 1, n do
    local seg = td.segments[j]
    local ax, ay = across(j - 1)
    local bx, by = across(j)
    local p, q = pts[j], pts[j + 1]
    local hp, hq = half(j - 1), half(j)
    local vp, vq = 1 - (j - 1) / n, 1 - j / n
    self:quad(seg, { x = q.x + bx * hq, y = q.y + by * hq, u = 0, v = vq },
      { x = p.x + ax * hp, y = p.y + ay * hp, u = 0, v = vp },
      { x = q.x - bx * hq, y = q.y - by * hq, u = 1, v = vq },
      { x = p.x - ax * hp, y = p.y - ay * hp, u = 1, v = vp })
    tint(seg, td.color, away)
  end
end

function runProto:drawHole(t)
  local C, s = self.timing, self.s
  local P = C.Pieces
  if P ~= nil then
    local come = smoothstep(P.In[1], P.In[2], t)
    local dur = span(P.Pull) - (P.Stagger or 0)
    local swirl = math.rad(P.Swirl or 0)
    local stretch = P.Stretch or 0
    for _, p in ipairs(self.pieces) do
      local x = (t - p.start) / dur
      if come <= 0 or x >= 1 - EPS then
        p.texture:Hide()
      else
        -- Faster and faster: e of the way in, Swirl round; stretched toward the hole and shrinking across.
        local e = x > 0 and x * x or 0
        local th = p.th + swirl * e
        local r = p.r * (1 - e)
        local px, py = self.cx + r * math.cos(th), self.cy + r * math.sin(th)
        local c0, s0 = math.cos(p.th), math.sin(p.th)
        local c1, s1 = math.cos(th), math.sin(th)
        local along, across = (1 - e) * (1 + stretch * e), 1 - e
        local function at(q)
          local dx, dy = q.x - p.x, q.y - p.y
          local a = (dx * c0 + dy * s0) * along
          local b = (-dx * s0 + dy * c0) * across
          return { x = px + a * c1 - b * s1, y = py + a * s1 + b * c1, u = q.u, v = q.v }
        end
        self:tri(p.texture, at(p.tri[1]), at(p.tri[2]), at(p.tri[3]))
        tint(p.texture, p.color, come * self.strength * (1 - smoothstep(FADE_FROM, 1, x)), 1 - DARKEN * e)
      end
    end
  end
  local D = C.Disk
  if D ~= nil then
    local light = envelope(D.Light, t)
    if light <= 0 then
      self.disk:Hide()
    else
      self:rect(self.disk, self.cx, self.cy, D.Size * s, D.Size * s, math.rad(D.Spin or 0) * t)
      tint(self.disk, self.diskColor, light * self.strength)
    end
  end
  local H = C.Hole
  if H ~= nil then
    local light = envelope(H.Light, t)
    local size = H.Size * s * light
    if light <= 0 or size < 0.5 then
      self.hole:Hide()
    else
      self:rect(self.hole, self.cx, self.cy, size, size)
      tint(self.hole, self.holeColor, light * self.strength)
    end
  end
  local F = C.Flash
  if F ~= nil then
    local x = (t - F.At) / F.Time
    if x < 0 or x >= 1 - EPS then
      self.flash:Hide()
    else
      self:rect(self.flash, self.cx, self.cy, F.Size * s, F.Size * s)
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
  rift.living[self] = true
  local driver = rift:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      rift:Step(elapsed)
    end)
  end
end

function rift:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

rift.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = rift.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function rift:Step(elapsed)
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
  rift.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(rift.pool, t)
  end
  self.rift, self.hole, self.disk, self.flash = nil, nil, nil, nil
  self.strips, self.tendrils, self.whispers, self.pieces, self.taken = {}, {}, {}, {}, {}
end

rift:Init()
