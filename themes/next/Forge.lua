local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no forge then, and HeraldHooks, finding no engine, leaves every panel alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Forge hammers a Next panel out of molten metal as it opens and quenches it and shuts it like a vault as it closes
-- (Panel.Forge; the Races - Dwarf theme; asked: "maybe open is the window being hammered out of glowing molten metal on
-- an anvil, and close is it getting quenched in a burst of steam and clanking shut like a vault door? be super creative
-- here. go nuts."). It is the herald's sibling (Herald.lua): the same contract, so HeraldHooks drives either from
-- BetterBags' panels (this addon adds no code to BetterBags), and the same means: the client cannot draw a frame's
-- content into a texture, so a run draws its own parts on the forge layer, a frame over the screen above every panel,
-- each a pooled 1 x 1 texture at the layer's bottom left whose four corners are moved where they go (SetVertexOffset),
-- so a hammer can swing and a spark streak along its way without the client's rotation.
--
-- Opening (Open, Unfold): a plate of molten metal (Plate) glows white-hot in the body's middle, a soft heat (Glow) round
-- it. A hammer (Hammer) swings in from the inner side and strikes it at each of its Blows: a flash and a ring of light
-- where it lands, sparks flying up and falling (Strike), the plate shaking and spreading toward that blow's Shape, the
-- last the body's size. Then the plate cools through its Heat colors (Cool) and fades (Away) as the panel shows under it
-- over its Reveal; the panel's part ends with the Reveal, and the last sparks linger on the layer's driver (Linger).
--
-- Closing (Close, Raise): the body flushes with heat (Quench) and steam bursts up over it (Steam) as the panel fades
-- (Vanish); the vault's two leaves (Doors) slide in from the body's sides, faster and faster, and meet in its middle,
-- and the panel hides (Hide). Then the run carries on alone on the driver (Linger): the leaves clank (Clank: the vault
-- shaken across, sparks from the seam, a glint down it), bolts slide across the seam one after another (Bolts), the
-- wheel the leaves' halves made spins and locks (Wheel), its runes flash (Lock), and the vault fades (Fade).
--
-- A run keeps the theme's spec, its art and its colors as it began, so a theme going under it is no error. A panel on the
-- left of the screen draws everything mirrored about the middle of its body, art and all: its inner side is on its right.
-- ns.Forge: this addon's own, not a BetterBags module. It reads the theme in use through BetterBags' NextStyle
-- (style.Theme, the resolved theme with the player's Animation switches laid over it, next/style.lua's Use).
local forge = {}
ns.Forge = forge
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, forge)

-- Where the forge takes its randomness (a source of numbers in [0, 1)): replaced by the specs.
forge.Random = math.random

-- The longest a panel's part of an open may be: a bank waits a second for its panel to have shown before it loads
-- (data/refresh.lua), and a frame or two of slack is left under it.
forge.BUDGET = 0.95

-- The keys of Panel.Forge and its parts.
forge.KEYS = { Open = true, Close = true }
forge.OPEN_KEYS = { Reveal = true, Blows = true, Plate = true, Glow = true, Hammer = true, Strike = true }
forge.PLATE_KEYS = { Texture = true, Alpha = true, Start = true, Shapes = true, Spread = true, In = true, Away = true,
  Heat = true, Cool = true }
forge.GLOW_KEYS = { Texture = true, Alpha = true, BlendMode = true, Spread = true }
forge.HAMMER_KEYS = { Texture = true, Color = true, Alpha = true, Length = true, Width = true, Head = true, Raise = true,
  Fall = true, In = true, Away = true }
forge.STRIKE_KEYS = { Shake = true, Decay = true, Rate = true, Flash = true, Ring = true, Sparks = true }
forge.FLASH_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Time = true }
forge.RING_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, From = true, To = true, Time = true }
forge.SPARKS_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Speed = true,
  Life = true, Length = true, Width = true, Gravity = true, Angle = true, Spread = true }
forge.CLOSE_KEYS = { Hide = true, Vanish = true, Fade = true, Quench = true, Steam = true, Doors = true, Clank = true,
  Bolts = true, Wheel = true, Lock = true }
forge.QUENCH_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Time = true }
forge.STEAM_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Burst = true, Size = true,
  Growth = true, Rise = true, Drift = true, Life = true }
forge.DOORS_KEYS = { Shut = true, Margin = true, Tile = true, Left = true, Right = true }
forge.LEAF_KEYS = { Texture = true, Color = true, Alpha = true }
forge.CLANK_KEYS = { Shake = true, Decay = true, Rate = true, Sparks = true, Glint = true }
forge.BOLTS_KEYS = { Texture = true, Color = true, Alpha = true, At = true, Length = true, Thickness = true, Start = true,
  Slide = true, Stagger = true }
forge.WHEEL_KEYS = { Texture = true, Color = true, Alpha = true, Size = true, Spin = true, Turn = true }
forge.LOCK_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, At = true, Time = true }

-- Each part's keys, its parts, and what each of its values must be: "number"; "window", two numbers, the first earlier
-- (the engine divides by its length); "pair", two numbers in order (a range a value is picked from); "point", two
-- numbers (a shape's width and height, shares of the body); "times", numbers each later than the one before; "shapes",
-- a list of points; "names", palette names (at least one); "numbers", a list of numbers. What Check walks.
local N, PAIR, WINDOW, POINT = "number", "pair", "window", "point"
local TIMES, SHAPES, NAMES, NUMBERS = "times", "shapes", "names", "numbers"
local SPARKS_KINDS = { Alpha = N, Count = N, Speed = PAIR, Life = PAIR, Length = N, Width = N, Gravity = N, Angle = N,
  Spread = N, Colors = NAMES }
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Plate = "Open.Plate", Glow = "Open.Glow", Hammer = "Open.Hammer",
    Strike = "Open.Strike" }, kinds = { Reveal = WINDOW, Blows = TIMES } },
  ["Open.Plate"] = { keys = "PLATE_KEYS", kinds = { Alpha = N, Start = POINT, Shapes = SHAPES, Spread = N, In = N,
    Away = WINDOW, Heat = NAMES, Cool = WINDOW } },
  ["Open.Glow"] = { keys = "GLOW_KEYS", kinds = { Alpha = N, Spread = N } },
  ["Open.Hammer"] = { keys = "HAMMER_KEYS", kinds = { Alpha = N, Length = N, Width = N, Head = N, Raise = N, Fall = N,
    In = N, Away = WINDOW } },
  ["Open.Strike"] = { keys = "STRIKE_KEYS", parts = { Flash = "Open.Strike.Flash", Ring = "Open.Strike.Ring",
    Sparks = "Open.Strike.Sparks" }, kinds = { Shake = N, Decay = N, Rate = N } },
  ["Open.Strike.Flash"] = { keys = "FLASH_KEYS", kinds = { Alpha = N, Size = N, Time = N } },
  ["Open.Strike.Ring"] = { keys = "RING_KEYS", kinds = { Alpha = N, From = N, To = N, Time = N } },
  ["Open.Strike.Sparks"] = { keys = "SPARKS_KEYS", kinds = SPARKS_KINDS },
  Close = { keys = "CLOSE_KEYS", parts = { Quench = "Close.Quench", Steam = "Close.Steam", Doors = "Close.Doors",
    Clank = "Close.Clank", Bolts = "Close.Bolts", Wheel = "Close.Wheel", Lock = "Close.Lock" },
    kinds = { Hide = N, Vanish = WINDOW, Fade = WINDOW } },
  ["Close.Quench"] = { keys = "QUENCH_KEYS", kinds = { Alpha = N, Time = WINDOW } },
  ["Close.Steam"] = { keys = "STEAM_KEYS", kinds = { Alpha = N, Count = N, Burst = WINDOW, Size = PAIR, Growth = N,
    Rise = PAIR, Drift = N, Life = PAIR } },
  ["Close.Doors"] = { keys = "DOORS_KEYS", parts = { Left = "Close.Doors.Left", Right = "Close.Doors.Right" },
    kinds = { Shut = WINDOW, Margin = N, Tile = N } },
  ["Close.Doors.Left"] = { keys = "LEAF_KEYS", kinds = { Alpha = N } },
  ["Close.Doors.Right"] = { keys = "LEAF_KEYS", kinds = { Alpha = N } },
  ["Close.Clank"] = { keys = "CLANK_KEYS", parts = { Sparks = "Close.Clank.Sparks", Glint = "Close.Clank.Glint" },
    kinds = { Shake = N, Decay = N, Rate = N } },
  ["Close.Clank.Sparks"] = { keys = "SPARKS_KEYS", kinds = SPARKS_KINDS },
  ["Close.Clank.Glint"] = { keys = "FLASH_KEYS", kinds = { Alpha = N, Size = N, Time = N } },
  ["Close.Bolts"] = { keys = "BOLTS_KEYS", kinds = { Alpha = N, At = NUMBERS, Length = N, Thickness = N, Start = N,
    Slide = N, Stagger = N } },
  ["Close.Wheel"] = { keys = "WHEEL_KEYS", kinds = { Alpha = N, Size = N, Spin = WINDOW, Turn = N } },
  ["Close.Lock"] = { keys = "LOCK_KEYS", kinds = { Alpha = N, Size = N, At = N, Time = N } },
}

-- What a run cannot do without, by path: "window", "pair", "times", "names"; "positive", a number more than nothing;
-- "positive?", the same when given. Only checked where its part is given.
local NEEDS = {
  { "Open.Reveal", WINDOW }, { "Open.Blows", TIMES },
  { "Open.Plate.Shapes", SHAPES }, { "Open.Plate.Heat", NAMES }, { "Open.Plate.Cool", WINDOW },
  { "Open.Plate.Spread", "positive" }, { "Open.Plate.Away", WINDOW },
  { "Open.Hammer.Fall", "positive" }, { "Open.Hammer.Away", WINDOW },
  { "Open.Strike.Decay", "positive?" },
  { "Open.Strike.Flash.Time", "positive" }, { "Open.Strike.Ring.Time", "positive" },
  { "Open.Strike.Sparks.Speed", PAIR }, { "Open.Strike.Sparks.Life", PAIR },
  { "Close.Hide", "positive" },
  { "Close.Quench.Time", WINDOW },
  { "Close.Steam.Burst", WINDOW }, { "Close.Steam.Size", PAIR }, { "Close.Steam.Rise", PAIR },
  { "Close.Steam.Life", PAIR },
  { "Close.Doors.Shut", WINDOW },
  { "Close.Clank.Decay", "positive?" },
  { "Close.Clank.Sparks.Speed", PAIR }, { "Close.Clank.Sparks.Life", PAIR },
  { "Close.Clank.Glint.Time", "positive" },
  { "Close.Bolts.At", NUMBERS }, { "Close.Bolts.Slide", "positive" },
  { "Close.Wheel.Spin", WINDOW },
  { "Close.Lock.At", N }, { "Close.Lock.Time", "positive" },
}

local MESSAGES = {
  [N] = "a number",
  [PAIR] = "two numbers, the first no later",
  [WINDOW] = "two numbers, the first earlier",
  [POINT] = "two numbers",
  [TIMES] = "times, each later than the one before",
  [SHAPES] = "a list of shapes, each two numbers",
  [NAMES] = "palette names",
  [NUMBERS] = "numbers",
}

---@param v any
---@return boolean
local function twoNumbers(v)
  return type(v) == "table" and type(v[1]) == "number" and type(v[2]) == "number"
end

-- fits says whether a value is of a kind.
---@param kind string
---@param v any
---@return boolean
local function fits(kind, v)
  if kind == N then
    return type(v) == "number"
  elseif kind == PAIR then
    return twoNumbers(v) and v[1] <= v[2]
  elseif kind == WINDOW then
    return twoNumbers(v) and v[1] < v[2]
  elseif kind == POINT then
    return twoNumbers(v)
  end
  if type(v) ~= "table" or #v == 0 then
    return false
  end
  for i, item in ipairs(v) do
    if kind == TIMES and (type(item) ~= "number" or (i > 1 and item <= v[i - 1])) then
      return false
    elseif kind == SHAPES and not twoNumbers(item) then
      return false
    elseif kind == NAMES and type(item) ~= "string" then
      return false
    elseif kind == NUMBERS and type(item) ~= "number" then
      return false
    end
  end
  return true
end

-- Check returns what a Panel.Forge gets wrong, each as "Panel.Forge.<path>: problem": a key no part has, a part that is
-- no table, a value of the wrong kind, what a run needs and lacks, a shape for each blow, a hammer that falls in the
-- time before each blow, and the open's Reveal ending inside BUDGET. Empty for a forge with nothing wrong. Only the parts
-- it has are checked. BetterBags' own Check (sonata/next.lua) checks its Texture and Color names; the Heat and Colors
-- lists are palette names it does not walk, so a theme's spec (tools/spec/forge_spec.lua) resolves them.
---@param spec table
---@return string[]
function forge:Check(spec)
  local problems = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Forge." .. path .. ": " .. text)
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
    return { "Panel.Forge: a table" }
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
  local named = {}
  for _, p in ipairs(problems) do
    named[p:match("^Panel%.Forge%.([^:]+):")] = true
  end
  for _, need in ipairs(NEEDS) do
    local path, kind = need[1], need[2]
    local parent = at(path:match("^(.*)%.[^.]+$"))
    if type(parent) == "table" and not named[path] then
      local v = parent[path:match("([^.]+)$")]
      if kind == "positive" or kind == "positive?" then
        if (v == nil and kind == "positive") or (type(v) == "number" and v <= 0) then
          problem(path, "more than nothing")
        end
      elseif not fits(kind, v) then
        problem(path, MESSAGES[kind])
      end
    end
  end
  local O = type(spec.Open) == "table" and spec.Open or nil
  local blows = O and fits(TIMES, O.Blows) and O.Blows or nil
  if O and twoNumbers(O.Reveal) and O.Reveal[2] > self.BUDGET then
    problem("Open.Reveal", "ends by " .. self.BUDGET .. ", the second a bank waits for its panel")
  end
  if O and type(O.Blows) == "table" and type(O.Plate) == "table" and fits(SHAPES, O.Plate.Shapes)
    and #O.Plate.Shapes ~= #O.Blows then
    problem("Open.Plate.Shapes", "one shape for each blow")
  end
  local H = O and type(O.Hammer) == "table" and O.Hammer or nil
  if blows and H and type(H.Fall) == "number" and H.Fall > 0 then
    local room = blows[1] >= H.Fall
    for i = 2, #blows do
      room = room and blows[i] - blows[i - 1] > H.Fall
    end
    if not room then
      problem("Open.Hammer.Fall", "shorter than the time before each blow")
    end
  end
  -- The vault's parts ride and lock its doors, and the doors shut over the panel before it hides (found by the bug
  -- review: a wheel without doors drew its halves over the open panel; doors shutting after Hide left the world showing
  -- between them).
  local C = type(spec.Close) == "table" and spec.Close or nil
  if C and C.Doors == nil then
    for _, part in ipairs({ "Wheel", "Bolts" }) do
      if C[part] ~= nil then
        problem("Close." .. part, "needs Doors")
      end
    end
  end
  if C and type(C.Doors) == "table" and twoNumbers(C.Doors.Shut) and type(C.Hide) == "number"
    and C.Doors.Shut[2] > C.Hide then
    problem("Close.Doors.Shut", "ends by Hide")
  end
  table.sort(problems)
  return problems
end

-- Blizzard's vertex indices (Blizzard_FrameXMLBase/Constants.lua, every client).
local UL, LL, UR, LR = 1, 2, 3, 4
-- How much of its Time a flash of light rises over before it dies away.
local FLASH_RISE = 0.15
-- How much of its life a puff of steam takes to come up.
local STEAM_IN = 0.15
-- How far past its shape a blow spreads the plate before it settles (an ease out and back's overshoot).
local OVERSHOOT = 1.70158
-- Float slack for "done": a part at the very end of its time is gone.
local EPS = 1e-6

---@class NextForgeRun
---@field spec table The theme's Panel.Forge it began with.
---@field timing table Its phase's: Panel.Forge.Open or Close.
---@field phase string "Open" or "Close".
---@field mirrored boolean Drawn mirrored about the body's middle: a panel on the left of the screen.
---@field axis number The body's middle across, what it mirrors about.
---@field part number The panel's part of its phase, in seconds.
---@field clear number When its last part has gone out.
---@field elapsed number How long it has lived, once on its own.
---@field taken Texture[] Every texture it took.
local runProto = {}
-- BetterBags' profiler measures its methods, when it has one (Perf:RegisterPrototype, debug/perf/engine.lua).
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesForgeRun')
end

function forge:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

-- Spec returns the theme's Panel.Forge, nil without one.
---@return table?
function forge:Spec()
  return style.Theme.Panel.Forge or nil
end

-- Opens says whether the theme's panels are forged as they open instead of sliding in.
---@return boolean
function forge:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

-- Closes says whether the theme's panels are quenched and shut as they close instead of sliding out.
---@return boolean
function forge:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

-- OpenLock and OpenTime are the panel's part of the open: until it has shown under the cooling plate (its Reveal's end).
-- CloseTime is the panel's part of the close: until the vault shuts over it.
---@return number
function forge:OpenLock()
  return self:Spec().Open.Reveal[2]
end

---@return number
function forge:OpenTime()
  return self:OpenLock()
end

---@return number
function forge:CloseTime()
  return self:Spec().Close.Hide
end

-- shutAt is when a close's vault clanks shut: its leaves meeting, or its Hide without leaves.
---@param C table
---@return number
local function shutAt(C)
  return C.Doors and C.Doors.Shut[2] or C.Hide
end

-- clearOf is when a phase's last part has gone out: the latest end of its parts.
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
    if O.Plate ~= nil then
      last(O.Plate.Away and O.Plate.Away[2] or O.Reveal[2])
    end
    if O.Hammer ~= nil then
      last(O.Hammer.Away and O.Hammer.Away[2] or O.Blows[#O.Blows])
    end
    local K = O.Strike
    if K ~= nil then
      local final = O.Blows[#O.Blows]
      last(final + (K.Decay or 0))
      if K.Flash ~= nil then last(final + K.Flash.Time) end
      if K.Ring ~= nil then last(final + K.Ring.Time) end
      if K.Sparks ~= nil then last(final + K.Sparks.Life[2]) end
    end
    return clear
  end
  last(O.Hide)
  if O.Fade ~= nil then last(O.Fade[2]) end
  if O.Quench ~= nil then last(O.Quench.Time[2]) end
  if O.Steam ~= nil then last(O.Steam.Burst[2] + O.Steam.Life[2]) end
  local shut = shutAt(O)
  local K = O.Clank
  if K ~= nil then
    last(shut + (K.Decay or 0))
    if K.Sparks ~= nil then last(shut + K.Sparks.Life[2]) end
    if K.Glint ~= nil then last(shut + K.Glint.Time) end
  end
  local B = O.Bolts
  if B ~= nil then
    last(shut + (B.Start or 0) + (B.Stagger or 0) * (#B.At - 1) + B.Slide)
  end
  if O.Wheel ~= nil then last(O.Wheel.Spin[2]) end
  if O.Lock ~= nil then last(O.Lock.At + O.Lock.Time) end
  return clear
end

-- ClearTime is when a phase's last part has gone out, under the theme in use.
---@param phase string "Open" or "Close".
---@return number
function forge:ClearTime(phase)
  return clearOf(self:Spec(), phase)
end

-- Layer returns the forge layer, made the first time: a frame over the whole screen, in the DIALOG strata (above the
-- panels, HIGH) and over BetterBags' engines' layers in it (smoke 10, beam 15, paper and bats 20), taking no mouse, with
-- the driver that carries a run on once the panel's part is done.
---@return Frame
function forge:Layer()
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

---@param x number
---@return number
local function clamp01(x)
  return math.max(0, math.min(1, x))
end

---@param range number[]
---@return number
local function between(range)
  return range[1] + (range[2] - range[1]) * forge.Random()
end

---@param e0 number
---@param e1 number
---@param x number
---@return number
local function smoothstep(e0, e1, x)
  local t = clamp01((x - e0) / (e1 - e0))
  return t * t * (3 - 2 * t)
end

---@param x number
---@return number
local function outQuad(x)
  return 1 - (1 - x) * (1 - x)
end

-- outBack goes past 1 and settles back on it: a blow spreading the metal a little past its shape.
---@param x number
---@return number
local function outBack(x)
  local u = x - 1
  return 1 + (OVERSHOOT + 1) * u * u * u + OVERSHOOT * u * u
end

-- flash is how strong a flash of light is x of the way through its time: up swiftly, then dying away.
---@param x number
---@return number
local function flash(x)
  if x < FLASH_RISE then
    return x / FLASH_RISE
  end
  local f = (1 - x) / (1 - FLASH_RISE)
  return f * f
end

-- take gets a texture from the pool, or makes one: a unit square at the layer's bottom left that its corners are moved
-- off, drawn without the client's sharpening (texture-sharpening.md), hidden until it is drawn.
---@param drawLayer string
---@param sublevel number
---@return Texture
local function take(drawLayer, sublevel)
  local t = table.remove(forge.pool)
  if t == nil then
    local layer = forge:Layer()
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

-- take takes a texture for the run, and keeps a note of it: Release gives back every texture the run took.
---@private
---@param drawLayer string
---@param sublevel number
---@return Texture
function runProto:take(drawLayer, sublevel)
  local t = take(drawLayer, sublevel)
  table.insert(self.taken, t)
  return t
end

-- paint gives a texture a part's art and blend mode, its art repeating down its height when it tiles (wrapV), and
-- returns the part's color: both read now, so a theme going under a run is no error (style:RGBA raises on a color the
-- theme in use lacks). Both wrap modes are set every time (SetTexture(textureAsset, wrapModeHorizontal,
-- wrapModeVertical), SimpleTextureBaseAPIDocumentation): a pooled texture that last tiled must not keep its REPEAT.
---@param t Texture
---@param spec table
---@param blend string The blend mode unless the part names one.
---@param wrapV? boolean
---@param colorName? string The color unless the part names one.
---@return number[]
local function paint(t, spec, blend, wrapV, colorName)
  t:SetTexture(style:TexturePath(spec.Texture), "CLAMP", wrapV and "REPEAT" or "CLAMP")
  t:SetBlendMode(spec.BlendMode or blend)
  return { style:RGBA(spec.Color or colorName or "White", spec.Alpha) }
end

-- tint colors a texture by a color at a share of its strength.
---@param t Texture
---@param c number[]
---@param strength number
local function tint(t, c, strength)
  t:SetVertexColor(c[1], c[2], c[3], c[4] * strength)
end

-- sparksOf readies a burst of sparks: Count of them flying from (x, y) along Angle, give or take Spread degrees, each
-- its own speed and life, its color the next of Colors.
---@param run NextForgeRun
---@param P table The Sparks spec.
---@param at number When they are thrown.
---@param place fun(): number, number Where each starts.
---@return table[]
local function sparksOf(run, P, at, place)
  local colors = {}
  for _, name in ipairs(P.Colors or { "White" }) do
    table.insert(colors, { style:RGBA(name, P.Alpha) })
  end
  local out = {}
  for i = 1, P.Count or 0 do
    local t = run:take("OVERLAY", 3)
    t:SetTexture(style:TexturePath(P.Texture), "CLAMP", "CLAMP")
    t:SetBlendMode(P.BlendMode or "ADD")
    local x, y = place()
    local angle = math.rad((P.Angle or 90) + (P.Spread or 0) * (2 * forge.Random() - 1))
    table.insert(out, { texture = t, color = colors[(i - 1) % #colors + 1], at = at, x = x, y = y, angle = angle,
      speed = between(P.Speed) * run.s, life = between(P.Life) })
  end
  return out
end

-- Begin readies a panel's forging ("Open") or quench ("Close") on the forge layer over its body (panel:BodyRect, at its
-- scale), unseen until it draws.
---@param panel table
---@param phase string
---@return NextForgeRun
function forge:Begin(panel, phase)
  local S = self:Spec()
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  ---@type NextForgeRun
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, clear = clearOf(S, phase), elapsed = 0,
    blows = {}, steam = {}, bolts = {}, clankSparks = {}, taken = {},
  }, { __index = runProto })
  -- A begin that fails part way (a theme's part it cannot read) gives back what it took before the error goes on.
  local ok, err = pcall(phase == "Open" and run.beginOpen or run.beginClose, run)
  if not ok then
    run:Release()
    error(err, 0)
  end
  return run
end

-- beginOpen readies the plate, its glow, the hammer, and each blow's flash, ring and sparks.
---@private
function runProto:beginOpen()
  local O = self.timing
  local P = O.Plate
  if P ~= nil then
    if O.Glow ~= nil then
      self.glow = self:take("BACKGROUND", 0)
      paint(self.glow, O.Glow, "ADD")
    end
    self.plate = self:take("ARTWORK", 0)
    paint(self.plate, P, "BLEND")
    self.plateAlpha = P.Alpha or 1
    self.heat = {}
    for _, name in ipairs(P.Heat or { "White" }) do
      table.insert(self.heat, { style:RGBA(name) })
    end
  end
  if O.Hammer ~= nil then
    self.hammer = self:take("ARTWORK", 2)
    self.hammerColor = paint(self.hammer, O.Hammer, "BLEND")
  end
  local K = O.Strike
  for _, at in ipairs(O.Blows) do
    local blow = { at = at, sparks = {} }
    if K ~= nil then
      if K.Ring ~= nil then
        blow.ring = self:take("OVERLAY", 0)
        blow.ringColor = paint(blow.ring, K.Ring, "ADD")
      end
      if K.Flash ~= nil then
        blow.flash = self:take("OVERLAY", 1)
        blow.flashColor = paint(blow.flash, K.Flash, "ADD")
      end
      if K.Sparks ~= nil then
        blow.sparks = sparksOf(self, K.Sparks, at, function() return self.cx, self.cy end)
      end
    end
    table.insert(self.blows, blow)
  end
end

-- beginClose readies the quench, the steam, the leaves, the clank's sparks and glint, the bolts, the wheel and its lock.
---@private
function runProto:beginClose()
  local C, s = self.timing, self.s
  if C.Quench ~= nil then
    self.quench = self:take("ARTWORK", 0)
    self.quenchColor = paint(self.quench, C.Quench, "ADD")
  end
  local D = C.Doors
  local m = (D and D.Margin or 0) * s
  self.vault = { l = self.bodyLeft - m, r = self.bodyLeft + self.w + m, t = self.bodyTop + m, b = self.bodyTop - self.h - m }
  local V = self.vault
  self.seam = (V.l + V.r) / 2
  self.shut = shutAt(C)
  if D ~= nil then
    if D.Left ~= nil then
      self.left = self:take("ARTWORK", 2)
      self.leftColor = paint(self.left, D.Left, "BLEND", true)
    end
    if D.Right ~= nil then
      self.right = self:take("ARTWORK", 2)
      self.rightColor = paint(self.right, D.Right, "BLEND", true)
    end
  end
  local B = C.Bolts
  if B ~= nil then
    for i, share in ipairs(B.At) do
      local t = self:take("ARTWORK", 3)
      table.insert(self.bolts, { texture = t, color = paint(t, B, "BLEND"), share = share,
        start = self.shut + (B.Start or 0) + (B.Stagger or 0) * (i - 1) })
    end
  end
  local W = C.Wheel
  if W ~= nil then
    self.wheelLeft = self:take("ARTWORK", 4)
    self.wheelRight = self:take("ARTWORK", 4)
    self.wheel = self:take("ARTWORK", 4)
    self.wheelColor = paint(self.wheel, W, "BLEND")
    paint(self.wheelLeft, W, "BLEND")
    paint(self.wheelRight, W, "BLEND")
  end
  if C.Lock ~= nil then
    self.lock = self:take("OVERLAY", 2)
    self.lockColor = paint(self.lock, C.Lock, "ADD")
  end
  local K = C.Clank
  if K ~= nil then
    self.lean = (2 * forge.Random() - 1)
    if K.Sparks ~= nil then
      self.clankSparks = sparksOf(self, K.Sparks, self.shut, function()
        return self.seam, V.b + (V.t - V.b) * forge.Random()
      end)
    end
    if K.Glint ~= nil then
      self.glint = self:take("OVERLAY", 1)
      self.glintColor = paint(self.glint, K.Glint, "ADD")
    end
  end
  local St = C.Steam
  if St ~= nil then
    for _ = 1, St.Count or 0 do
      local t = self:take("OVERLAY", 0)
      local r = forge.Random()
      -- More of it low in the body, where the quench meets it first.
      table.insert(self.steam, { texture = t, color = paint(t, St, "BLEND"), born = between(St.Burst),
        x = self.bodyLeft + self.w * forge.Random(), y = self.bodyTop - self.h + self.h * r * r,
        size = between(St.Size) * s, rise = between(St.Rise) * s, drift = (St.Drift or 0) * s * (2 * forge.Random() - 1),
        life = between(St.Life) })
    end
  end
end

-- quad moves a texture's corners, each { x, y, u, v } (upper left, lower left, upper right, lower right), mirrored about
-- the body's middle for a panel on the left of the screen. A quad turned the other way round may not be drawn by the
-- client: left and right swap, each corner taking its place on the art along, so the art turns over with it.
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

-- rect draws a texture over a rect (left, right, bottom, top) with its art from (u0, v0) to (u1, v1).
---@private
function runProto:rect(t, l, r, b, top, u0, u1, v0, v1)
  self:quad(t, { x = l, y = top, u = u0 or 0, v = v0 or 0 }, { x = l, y = b, u = u0 or 0, v = v1 or 1 },
    { x = r, y = top, u = u1 or 1, v = v0 or 0 }, { x = r, y = b, u = u1 or 1, v = v1 or 1 })
end

-- square draws a texture as a square of its whole art, size across, about (x, y), turned angle radians.
---@private
function runProto:square(t, x, y, size, angle)
  local h = size / 2
  if angle == nil or angle == 0 then
    self:rect(t, x - h, x + h, y - h, y + h)
    return
  end
  local c, s = math.cos(angle) * h, math.sin(angle) * h
  -- The corners of a square turned about its middle: (-h, h), (-h, -h), (h, h), (h, -h), each turned.
  self:quad(t, { x = x - c - s, y = y - s + c, u = 0, v = 0 }, { x = x - c + s, y = y - s - c, u = 0, v = 1 },
    { x = x + c - s, y = y + s + c, u = 1, v = 0 }, { x = x + c + s, y = y + s - c, u = 1, v = 1 })
end

-- bar draws a texture along a line from (x0, y0) to (x1, y1), width across: its art's left end (u 0) at the first point.
---@private
function runProto:bar(t, x0, y0, x1, y1, width)
  local dx, dy = x1 - x0, y1 - y0
  local length = math.sqrt(dx * dx + dy * dy)
  if length < EPS then
    t:Hide()
    return
  end
  local nx, ny = -dy / length * width / 2, dx / length * width / 2
  self:quad(t, { x = x0 + nx, y = y0 + ny, u = 0, v = 0 }, { x = x0 - nx, y = y0 - ny, u = 0, v = 1 },
    { x = x1 + nx, y = y1 + ny, u = 1, v = 0 }, { x = x1 - nx, y = y1 - ny, u = 1, v = 1 })
end

-- Draw draws the run t seconds into its phase, and returns the panel's alpha: opening, none until its Reveal, then shown
-- over it; closing, fading under the steam over Vanish, none at Hide. A released run draws nothing.
---@param t number
---@return number alpha The panel's.
function runProto:Draw(t)
  local O = self.timing
  if self.phase == "Open" then
    if not self.released then
      self:drawForging(t)
    end
    return smoothstep(O.Reveal[1], O.Reveal[2], t)
  end
  if not self.released then
    self:drawQuench(t)
    self:drawVault(t)
  end
  if t >= O.Hide - EPS then
    return 0
  end
  return O.Vanish and 1 - smoothstep(O.Vanish[1], O.Vanish[2], t) or 1
end

-- Unfold draws the open t seconds in and returns the panel's alpha (Draw): the panel's part of an open.
---@param t number
---@return number
function runProto:Unfold(t)
  return self:Draw(t)
end

-- Raise draws the close t seconds in and returns the panel's alpha (Draw): the panel's part of a close.
---@param t number
---@return number
function runProto:Raise(t)
  return self:Draw(t)
end

-- shake is how far a part is shaken t seconds in by shocks at each of times: less and less over Decay after each.
---@param K table? A Strike or Clank.
---@param times number[]
---@param t number
---@return number
local function shake(K, times, t)
  if K == nil or (K.Shake or 0) == 0 or (K.Decay or 0) <= 0 then
    return 0
  end
  local most = 0
  for _, at in ipairs(times) do
    local since = t - at
    if since >= 0 and since < K.Decay - EPS then
      most = most + K.Shake * (1 - since / K.Decay) * math.sin(2 * math.pi * (K.Rate or 25) * since)
    end
  end
  return most
end

-- heatAt is the plate's color t seconds in: its first Heat color until it starts cooling, then through each in turn
-- over Cool, its last at Cool's end; and how hot it still is (1 to 0 over Cool).
---@private
---@param t number
---@return number[] color
---@return number hot
function runProto:heatAt(t)
  local P = self.timing.Plate
  local heat = self.heat
  local x = P.Cool and clamp01((t - P.Cool[1]) / (P.Cool[2] - P.Cool[1])) or 0
  if #heat == 1 then
    return heat[1], 1 - x
  end
  local at = x * (#heat - 1)
  local i = math.min(#heat - 1, math.floor(at) + 1)
  local f = at - (i - 1)
  local a, b = heat[i], heat[i + 1]
  -- Each color's own alpha too (found by the bug review: it was dropped between two colors).
  return { a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f, a[4] + (b[4] - a[4]) * f },
    1 - x
end

-- plateSize is the plate's width and height t seconds in, shares of the body: its Start until the first blow, then
-- spread toward each blow's shape (past it a little and back) over Spread.
---@private
---@param t number
---@return number w
---@return number h
function runProto:plateSize(t)
  local O = self.timing
  local P = O.Plate
  local w, h = P.Start and P.Start[1] or 1, P.Start and P.Start[2] or 1
  for i, at in ipairs(O.Blows) do
    if t < at then
      break
    end
    local to = P.Shapes and P.Shapes[i] or { 1, 1 }
    local e = outBack(clamp01((t - at) / P.Spread))
    w, h = w + (to[1] - w) * e, h + (to[2] - h) * e
  end
  return w, h
end

-- hammerAngle is the hammer's angle (radians, its head up from level) t seconds in: raised before the first blow,
-- falling faster and faster onto each over Fall, rising again between them, lifting away after the last.
---@private
---@param t number
---@return number
function runProto:hammerAngle(t)
  local O = self.timing
  local H = O.Hammer
  local raise = math.rad(H.Raise or 0)
  local fall = H.Fall
  local blows = O.Blows
  local after = 0
  for i, at in ipairs(blows) do
    if t <= at then
      local from = at - fall
      if t >= from then
        local x = (t - from) / fall
        return raise * (1 - x * x)
      end
      if i == 1 then
        return raise
      end
      return raise * outQuad(clamp01((t - after) / (from - after)))
    end
    after = at
  end
  local away = H.Away and H.Away[2] or after + fall
  return raise * outQuad(clamp01((t - after) / math.max(away - after, EPS)))
end

-- drawSparks draws a burst of sparks t seconds in: each from where it was thrown along its way, falling under Gravity, a
-- streak Length seconds of its way long with its head (the art's right end) where it is, fading over its life.
---@private
function runProto:drawSparks(sparks, P, t)
  if P == nil then
    return
  end
  local s = self.s
  local gravity = (P.Gravity or 0) * s
  local width = (P.Width or 4) * s
  for _, spark in ipairs(sparks) do
    local tex = spark.texture
    local age = t - spark.at
    if age < 0 or age >= spark.life - EPS then
      tex:Hide()
    else
      local vx = math.cos(spark.angle) * spark.speed
      local vy0 = math.sin(spark.angle) * spark.speed
      local x = spark.x + vx * age
      local y = spark.y + vy0 * age - 0.5 * gravity * age * age
      local vy = vy0 - gravity * age
      local streak = P.Length or 0.04
      self:bar(tex, x - vx * streak, y - vy * streak, x, y, width)
      tint(tex, spark.color, 1 - age / spark.life)
    end
  end
end

-- drawForging draws the open t seconds in: the plate and its glow, the hammer, and each blow's flash, ring and sparks.
---@private
---@param t number
function runProto:drawForging(t)
  local O, s = self.timing, self.s
  local K = O.Strike
  local dy = shake(K, O.Blows, t) * s
  local P = O.Plate
  if self.plate ~= nil then
    local fade = (P.In and P.In > 0 and clamp01(t / P.In) or 1) * (P.Away and 1 - smoothstep(P.Away[1], P.Away[2], t) or 1)
    if fade <= 0 then
      self.plate:Hide()
      if self.glow then self.glow:Hide() end
    else
      local w, h = self:plateSize(t)
      local hw, hh = w * self.w / 2, h * self.h / 2
      local c, hot = self:heatAt(t)
      self:rect(self.plate, self.cx - hw, self.cx + hw, self.cy - hh + dy, self.cy + hh + dy)
      tint(self.plate, c, self.plateAlpha * fade)
      if self.glow ~= nil then
        local G = O.Glow
        local g = (G.Spread or 0) * s
        local strength = (G.Alpha or 1) * hot * fade
        if strength <= 0 then
          self.glow:Hide()
        else
          self:rect(self.glow, self.cx - hw - g, self.cx + hw + g, self.cy - hh - g + dy, self.cy + hh + g + dy)
          tint(self.glow, c, strength)
        end
      end
    end
  end
  if self.hammer ~= nil then
    local H = O.Hammer
    local fade = (H.In and H.In > 0 and clamp01(t / H.In) or 1) * (H.Away and 1 - smoothstep(H.Away[1], H.Away[2], t) or 1)
    if fade <= 0 then
      self.hammer:Hide()
    else
      -- Its striking face (its art's bottom at its head) on the plate's middle at a blow, its head centered there; it
      -- turns about its grip (its art's left end, on the inner side).
      local L, W, head = (H.Length or 0) * s, (H.Width or 0) * s, (H.Head or 0) * s
      local gx, gy = self.cx - L + head / 2, self.cy + W / 2
      local a = self:hammerAngle(t)
      local cx, cy = math.cos(a), math.sin(a)
      local nx, ny = -cy * W / 2, cx * W / 2
      self:quad(self.hammer, { x = gx + nx, y = gy + ny, u = 0, v = 0 }, { x = gx - nx, y = gy - ny, u = 0, v = 1 },
        { x = gx + cx * L + nx, y = gy + cy * L + ny, u = 1, v = 0 },
        { x = gx + cx * L - nx, y = gy + cy * L - ny, u = 1, v = 1 })
      tint(self.hammer, self.hammerColor, fade)
    end
  end
  if K == nil then
    return
  end
  for _, blow in ipairs(self.blows) do
    local age = t - blow.at
    if blow.flash ~= nil then
      local x = age / K.Flash.Time
      if age < 0 or x >= 1 - EPS then
        blow.flash:Hide()
      else
        self:square(blow.flash, self.cx, self.cy, (K.Flash.Size or 0) * s)
        tint(blow.flash, blow.flashColor, flash(x))
      end
    end
    if blow.ring ~= nil then
      local R = K.Ring
      local x = age / R.Time
      if age < 0 or x >= 1 - EPS then
        blow.ring:Hide()
      else
        self:square(blow.ring, self.cx, self.cy, ((R.From or 0) + ((R.To or 0) - (R.From or 0)) * outQuad(x)) * s)
        tint(blow.ring, blow.ringColor, 1 - x)
      end
    end
    self:drawSparks(blow.sparks, K.Sparks, t)
  end
end

-- drawQuench draws the heat flushing the body and the steam bursting up over it t seconds into the close.
---@private
---@param t number
function runProto:drawQuench(t)
  local C = self.timing
  if self.quench ~= nil then
    local Q = C.Quench
    local x = (t - Q.Time[1]) / (Q.Time[2] - Q.Time[1])
    if x < 0 or x >= 1 - EPS then
      self.quench:Hide()
    else
      self:rect(self.quench, self.bodyLeft, self.bodyLeft + self.w, self.bodyTop - self.h, self.bodyTop)
      tint(self.quench, self.quenchColor, math.sin(math.pi * x))
    end
  end
  local St = C.Steam
  for _, puff in ipairs(self.steam) do
    local tex = puff.texture
    local age = t - puff.born
    if age < 0 or age >= puff.life - EPS then
      tex:Hide()
    else
      local f = age / puff.life
      local size = puff.size * (1 + ((St.Growth or 1) - 1) * outQuad(f))
      self:square(tex, puff.x + puff.drift * age, puff.y + puff.rise * age, size)
      tint(tex, puff.color, smoothstep(0, STEAM_IN, f) * (1 - f))
    end
  end
end

-- drawVault draws the vault t seconds into the close: its leaves sliding in and meeting, the wheel's halves on their
-- edges, the clank (the vault shaken across, sparks, a glint down the seam), the bolts, the wheel spinning, its lock's
-- runes, and the vault fading over Fade.
---@private
---@param t number
function runProto:drawVault(t)
  local C, s = self.timing, self.s
  local V, seam = self.vault, self.seam
  local fade = C.Fade and 1 - smoothstep(C.Fade[1], C.Fade[2], t) or 1
  local K = C.Clank
  local dx = shake(K, { self.shut }, t) * s * (self.lean or 0)
  local D = C.Doors
  local shut = D and clamp01((t - D.Shut[1]) / (D.Shut[2] - D.Shut[1])) or 1
  -- Hauled in faster and faster: the share of each half each leaf covers.
  local e = shut * shut
  local reach = (seam - V.l) * e
  local vTop, vBottom = 0, 1
  if D and (D.Tile or 0) > 0 then
    vBottom = (V.t - V.b) / (D.Tile * s)
  end
  local function leaf(tex, color, l, r, u0, u1)
    if tex == nil then
      return
    end
    if fade <= 0 or r - l < 0.5 then
      tex:Hide()
    else
      self:rect(tex, l + dx, r + dx, V.b, V.t, u0, u1, vTop, vBottom)
      tint(tex, color, fade)
    end
  end
  -- Each leaf shows its leading edge first, as if slid out of a slot in the frame.
  leaf(self.left, self.leftColor, V.l, V.l + reach, 1 - e, 1)
  leaf(self.right, self.rightColor, V.r - reach, V.r, 0, e)
  local closed = t >= self.shut - EPS
  local W = C.Wheel
  if W ~= nil then
    local size = (W.Size or 0) * s
    local cy = (V.t + V.b) / 2
    if fade <= 0 or reach < 0.5 then
      self.wheelLeft:Hide()
      self.wheelRight:Hide()
      self.wheel:Hide()
    elseif not closed then
      -- Its halves ride the leaves' edges until they meet, each cut to its leaf: never past the vault's sides.
      local half = math.min(size / 2, reach)
      local cut = half / size
      self:rect(self.wheelLeft, V.l + reach - half + dx, V.l + reach + dx, cy - size / 2, cy + size / 2, 0.5 - cut, 0.5)
      self:rect(self.wheelRight, V.r - reach + dx, V.r - reach + half + dx, cy - size / 2, cy + size / 2, 0.5, 0.5 + cut)
      tint(self.wheelLeft, self.wheelColor, fade)
      tint(self.wheelRight, self.wheelColor, fade)
      self.wheel:Hide()
    else
      self.wheelLeft:Hide()
      self.wheelRight:Hide()
      local turn = math.rad(W.Turn or 0) * smoothstep(W.Spin[1], W.Spin[2], t)
      self:square(self.wheel, seam + dx, cy, size, -turn)
      tint(self.wheel, self.wheelColor, fade)
    end
  end
  local B = C.Bolts
  for _, bolt in ipairs(self.bolts) do
    local tex = bolt.texture
    if not closed or fade <= 0 then
      tex:Hide()
    else
      -- Home in the left leaf, then thrown across the seam: half its length past it.
      local L, T = (B.Length or 0) * s, (B.Thickness or 0) * s
      local x = outQuad(clamp01((t - bolt.start) / B.Slide))
      local y = V.t - bolt.share * (V.t - V.b)
      local l = seam - L + x * L / 2
      self:rect(tex, l + dx, l + L + dx, y - T / 2, y + T / 2)
      tint(tex, bolt.color, fade)
    end
  end
  if self.lock ~= nil then
    local Lk = C.Lock
    local x = (t - Lk.At) / Lk.Time
    -- With the vault it is on (found by the bug review: the runes flared on over a vault faded away).
    if x < 0 or x >= 1 - EPS or fade <= 0 then
      self.lock:Hide()
    else
      self:square(self.lock, seam + dx, (V.t + V.b) / 2, (Lk.Size or 0) * s)
      tint(self.lock, self.lockColor, flash(x) * fade)
    end
  end
  if K == nil then
    return
  end
  self:drawSparks(self.clankSparks, K.Sparks, t)
  if self.glint ~= nil then
    local G = K.Glint
    local x = (t - self.shut) / G.Time
    if x < 0 or x >= 1 - EPS or fade <= 0 then
      self.glint:Hide()
    else
      self:square(self.glint, seam + dx, V.t - (V.t - V.b) * x, (G.Size or 0) * s)
      tint(self.glint, self.glintColor, math.sin(math.pi * x) * fade)
    end
  end
end

-- Linger lets the run live on by itself on the forge layer's driver from t seconds into it (the panel's part by
-- default): the plate cooling and the last sparks after an open, the vault clanking shut after a close. A run already
-- past its last part is given back at once.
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
  forge.living[self] = true
  local driver = forge:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      forge:Step(elapsed)
    end)
  end
end

-- ReleasePanel gives back every lingering run of a panel: it opens or closes again, and its new run takes the place.
---@param panel table
function forge:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

-- OnError is told of a lingering run whose draw failed (HeraldHooks turns itself off with it); without one the client's
-- error handler is.
forge.OnError = nil

-- fail gives back a run whose draw failed and reports it.
---@param run NextForgeRun
---@param err any
local function fail(run, err)
  pcall(run.Release, run)
  local report = forge.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

-- Step lives every lingering run on elapsed seconds, giving back those that have gone out, and stops the driver when
-- none is left. A run whose draw fails is given back and reported, once, and the rest go on.
---@param elapsed number
function forge:Step(elapsed)
  -- Over a list made first: a failure's report may give back every run (HeraldHooks' Fail runs Init) while the table
  -- is being walked.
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

-- Release gives the run's textures back, hidden, at once; a run released again does nothing.
function runProto:Release()
  forge.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  -- Every texture it took, whatever holds it: a begin that failed part way may have taken one it never kept.
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(forge.pool, t)
  end
  for _, key in ipairs({ "plate", "glow", "hammer", "quench", "left", "right", "wheel", "wheelLeft", "wheelRight", "lock",
    "glint" }) do
    self[key] = nil
  end
  self.blows, self.steam, self.bolts, self.clankSparks, self.taken = {}, {}, {}, {}, {}
end

forge:Init()
