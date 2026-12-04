local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no herald then, and HeraldHooks, finding none, leaves every panel alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Herald opens a Next panel under a herald's banner and closes it behind a castle's gate (Panel.Herald; the Races - Human
-- theme; asked: "maybe open is a heraldic banner unfurling with a trumpet-flare of gold light, and close is the
-- drawbridge slamming shut and the portcullis dropping? be super creative here. go nuts."). The client cannot draw a
-- frame's content into a texture, so a run draws its own parts on the herald layer, a frame over the screen above every
-- panel; HeraldHooks.lua drives it from BetterBags' panels (this addon adds no code to BetterBags). Every part is a
-- pooled 1 x 1 texture at the layer's bottom left whose four corners are moved where they go (SetVertexOffset, as
-- BetterBags' NextPaper's sheet), so a strip can ripple, a drawbridge lean and a ray turn without the client's rotation.
--
-- Opening (Open, Unfold): the banner (Banner) unrolls down over the body from a rod at its top, a strip of Rows quads
-- revealed from the top, the still-rolled cloth a cylinder riding the reveal line; a ripple runs down it, dying away, and
-- it sways. Then a trumpet flare of light (Flare) bursts from the lion: a core, a ring thrown out, a fan of turning rays
-- and a burst of motes. The panel shows under it over its Reveal while the banner lifts and fades away (Away); the panel's
-- part ends with the Reveal, and the rest lingers on the layer's driver (Linger).
--
-- Closing (Close, Raise): the drawbridge swings up from the body's bottom edge, hinged there, until it stands over the
-- body, and the panel hides (Hide). Then the run carries on alone on the driver (Linger): the portcullis drops out of its
-- slot at the top with gravity and slams, overshooting and bouncing once; the gate shakes a little, dust puffs out along
-- its foot and a glint runs along its spikes; then the gate fades.
--
-- A run keeps the theme's spec, its art and its colors as it began, so a theme going under it is no error. A panel on the
-- left of the screen draws everything mirrored about the middle of its body, art and all: its inner side is on its right.
-- ns.Herald: this addon's own, not a BetterBags module. It reads the theme in use through BetterBags' NextStyle
-- (style.Theme, the resolved theme with the player's Animation switches laid over it, next/style.lua's Use).
local herald = {}
ns.Herald = herald
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, herald)

-- Where the herald takes its randomness (a source of numbers in [0, 1)): replaced by the specs.
herald.Random = math.random

-- The longest a panel's part of an open may be: a bank waits a second for its panel to have shown before it loads
-- (data/refresh.lua), and a frame or two of slack is left under it.
herald.BUDGET = 0.95

-- The keys of Panel.Herald and its parts, for SonataNext:Check.
herald.KEYS = { Open = true, Close = true }
herald.OPEN_KEYS = { Reveal = true, Banner = true, Flare = true }
herald.BANNER_KEYS = { Texture = true, Color = true, Alpha = true, Rows = true, In = true, Lift = true, Inset = true,
  Roll = true, Rod = true, Ripple = true, Sway = true, Unfurl = true, Away = true }
herald.INSET_KEYS = { Inner = true, Outer = true, Top = true, Bottom = true }
herald.ROLL_KEYS = { Texture = true, Color = true, Alpha = true, Height = true, Shrink = true }
herald.ROD_KEYS = { Texture = true, Color = true, Alpha = true, Height = true, Overhang = true }
herald.RIPPLE_KEYS = { Amplitude = true, Waves = true, Speed = true, Decay = true, Shade = true }
herald.SWAY_KEYS = { Amount = true, Rate = true }
herald.FLARE_KEYS = { At = true, Center = true, Core = true, Ring = true, Rays = true, Motes = true }
herald.CORE_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Time = true }
herald.RING_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, From = true, To = true, Time = true }
herald.RAYS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Length = true,
  Width = true, Spin = true, Time = true, Vary = true }
herald.MOTES_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Speed = true,
  Life = true, Size = true, Gravity = true }
herald.CLOSE_KEYS = { Hide = true, Fade = true, Drawbridge = true, Portcullis = true, Slam = true }
herald.DRAWBRIDGE_KEYS = { Texture = true, Color = true, Alpha = true, Raise = true, Lean = true, Lit = true,
  Margin = true }
herald.PORTCULLIS_KEYS = { Texture = true, Color = true, Alpha = true, Drop = true, Bounce = true, Overshoot = true,
  Margin = true }
herald.SLAM_KEYS = { Shake = true, Decay = true, Rate = true, Dust = true, Glint = true }
herald.DUST_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Drift = true, Life = true }
herald.GLINT_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Time = true }

-- Each part's keys, by the part's path, its parts' paths, and what each of its values must be: "number"; "window", two
-- numbers, the first earlier (the engine divides by its length: smoothstep, or a share through it); "pair", two numbers in
-- order (a range a value is picked from: one number twice is fine); "point", two numbers in any order (a place). What
-- Check walks.
local N, PAIR, WINDOW, POINT = "number", "pair", "window", "point"
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Banner = "Open.Banner", Flare = "Open.Flare" }, kinds = { Reveal = WINDOW } },
  ["Open.Banner"] = { keys = "BANNER_KEYS", parts = { Inset = "Open.Banner.Inset", Roll = "Open.Banner.Roll",
    Rod = "Open.Banner.Rod", Ripple = "Open.Banner.Ripple", Sway = "Open.Banner.Sway" },
    kinds = { Alpha = N, Rows = N, In = N, Lift = N, Unfurl = WINDOW, Away = WINDOW } },
  ["Open.Banner.Inset"] = { keys = "INSET_KEYS", kinds = { Inner = N, Outer = N, Top = N, Bottom = N } },
  ["Open.Banner.Roll"] = { keys = "ROLL_KEYS", kinds = { Alpha = N, Height = N, Shrink = N } },
  ["Open.Banner.Rod"] = { keys = "ROD_KEYS", kinds = { Alpha = N, Height = N, Overhang = N } },
  ["Open.Banner.Ripple"] = { keys = "RIPPLE_KEYS",
    kinds = { Amplitude = N, Waves = N, Speed = N, Decay = N, Shade = N } },
  ["Open.Banner.Sway"] = { keys = "SWAY_KEYS", kinds = { Amount = N, Rate = N } },
  ["Open.Flare"] = { keys = "FLARE_KEYS", parts = { Core = "Open.Flare.Core", Ring = "Open.Flare.Ring",
    Rays = "Open.Flare.Rays", Motes = "Open.Flare.Motes" }, kinds = { At = N, Center = POINT } },
  ["Open.Flare.Core"] = { keys = "CORE_KEYS", kinds = { Alpha = N, Size = N, Time = N } },
  ["Open.Flare.Ring"] = { keys = "RING_KEYS", kinds = { Alpha = N, From = N, To = N, Time = N } },
  ["Open.Flare.Rays"] = { keys = "RAYS_KEYS",
    kinds = { Alpha = N, Count = N, Length = N, Width = N, Spin = N, Time = N, Vary = N } },
  ["Open.Flare.Motes"] = { keys = "MOTES_KEYS",
    kinds = { Alpha = N, Count = N, Gravity = N, Speed = PAIR, Life = PAIR, Size = PAIR } },
  Close = { keys = "CLOSE_KEYS", parts = { Drawbridge = "Close.Drawbridge", Portcullis = "Close.Portcullis",
    Slam = "Close.Slam" }, kinds = { Hide = N, Fade = WINDOW } },
  ["Close.Drawbridge"] = { keys = "DRAWBRIDGE_KEYS", kinds = { Alpha = N, Lean = N, Lit = N, Margin = N, Raise = WINDOW } },
  ["Close.Portcullis"] = { keys = "PORTCULLIS_KEYS",
    kinds = { Alpha = N, Bounce = N, Overshoot = N, Margin = N, Drop = WINDOW } },
  ["Close.Slam"] = { keys = "SLAM_KEYS", parts = { Dust = "Close.Slam.Dust", Glint = "Close.Slam.Glint" },
    kinds = { Shake = N, Decay = N, Rate = N } },
  ["Close.Slam.Dust"] = { keys = "DUST_KEYS", kinds = { Alpha = N, Count = N, Size = PAIR, Drift = PAIR, Life = PAIR } },
  ["Close.Slam.Glint"] = { keys = "GLINT_KEYS", kinds = { Alpha = N, Size = N, Time = N } },
}

-- What a run cannot do without, by path, or what more a value needs: a pair of numbers in order ("pair"), a number
-- ("number"), one more than nothing ("positive"; "positive?" when it may be left out). A "?" kind is only checked when
-- given; its type is PARTS' to check.
local NEEDS = {
  { "Open.Reveal", "window" },
  { "Open.Banner.Unfurl", "window" },
  { "Open.Flare.At", "number" },
  { "Open.Flare.Core.Time", "positive" }, { "Open.Flare.Ring.Time", "positive" }, { "Open.Flare.Rays.Time", "positive" },
  { "Open.Flare.Motes.Speed", "pair" }, { "Open.Flare.Motes.Life", "pair" },
  { "Close.Hide", "positive" },
  { "Close.Portcullis.Drop", "window" }, { "Close.Portcullis.Bounce", "positive?" },
  { "Close.Slam.Decay", "positive?" },
  { "Close.Slam.Dust.Size", "pair" }, { "Close.Slam.Dust.Drift", "pair" }, { "Close.Slam.Dust.Life", "pair" },
  { "Close.Slam.Glint.Time", "positive" },
}

-- Check returns what a Panel.Herald gets wrong, each as "Panel.Herald.<path>: problem": a key no part has, and what a
-- run needs and lacks (its windows and ranges, two numbers in order; each flash's time; the open's Reveal ending inside
-- BUDGET; the close's Hide). Empty for a herald with nothing wrong. Only the parts it has are checked: a part left out is
-- no problem. BetterBags' own Check (sonata/next.lua) checks its Texture and Color names.
---@param spec table
---@return string[]
function herald:Check(spec)
  local problems = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Herald." .. path .. ": " .. text)
  end
  local function twoNumbers(v)
    return type(v) == "table" and type(v[1]) == "number" and type(v[2]) == "number"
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
      elseif kind == N and type(v) ~= "number" then
        problem(here, "a number")
      elseif kind == PAIR and not (twoNumbers(v) and v[1] <= v[2]) then
        problem(here, "two numbers, the first no later")
      elseif kind == WINDOW and not (twoNumbers(v) and v[1] < v[2]) then
        problem(here, "two numbers, the first earlier")
      elseif kind == POINT and not twoNumbers(v) then
        problem(here, "two numbers")
      end
    end
  end
  if type(spec) ~= "table" then
    return { "Panel.Herald: a table" }
  end
  walk(spec, "")
  -- What is at a path, or nil when a part on the way is left out (no problem).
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
    local parentPath = path:match("^(.*)%.[^.]+$")
    local parent = parentPath and at(parentPath)
    if type(parent) == "table" then
      local v = parent[path:match("([^.]+)$")]
      if v == nil and kind == "window" then
        problem(path, "two numbers, the first earlier")
      elseif v == nil and kind == "pair" then
        problem(path, "two numbers, the first no later")
      elseif v == nil and kind == "number" then
        problem(path, "a number")
      elseif (v == nil and kind == "positive") or (type(v) == "number" and v <= 0 and kind:find("^positive")) then
        problem(path, "more than nothing")
      end
    end
  end
  local reveal = type(spec.Open) == "table" and spec.Open.Reveal
  if type(reveal) == "table" and type(reveal[2]) == "number" and reveal[2] > self.BUDGET then
    problem("Open.Reveal", "ends by " .. self.BUDGET .. ", the second a bank waits for its panel")
  end
  table.sort(problems)
  return problems
end

-- Blizzard's vertex indices (Blizzard_FrameXMLBase/Constants.lua, every client).
local UL, LL, UR, LR = 1, 2, 3, 4
-- How much of its Time a flash of light (the core, the rays) rises over before it dies away.
local FLASH_RISE = 0.15
-- How much of their Time the rays grow out over.
local RAY_GROW = 0.3
-- How far a puff of dust leaves the ground at most: within this of level, outward.
local DUST_RISE = math.pi / 3
-- How far from upright the gate shakes at most, either way: a slam shakes it mostly up and down.
local SHAKE_LEAN = math.pi / 4
-- Float slack for "done": a part at the very end of its time is gone.
local EPS = 1e-6

---@class (exact) NextHeraldCorner
---@field x number Where it is on the layer (UIParent's units, y up), before mirroring.
---@field y number
---@field u number Where it is on its art.
---@field v number

---@class NextHeraldRun
---@field spec table The theme's Panel.Herald it began with.
---@field timing table Its phase's: Panel.Herald.Open or Close.
---@field phase string "Open" or "Close".
---@field mirrored boolean Drawn mirrored about the body's middle: a panel on the left of the screen.
---@field axis number The body's middle across, what it mirrors about.
---@field part number The panel's part of its phase, in seconds.
---@field clear number When its last part has gone out.
---@field elapsed number How long it has lived, once on its own.
---@field rows table[] The banner's strips.
---@field rays table[] The flare's rays.
---@field motes table[] The flare's motes.
---@field dust table[] The slam's puffs.
---@field shakeX number How far the gate is shaken now, across (before mirroring) and up.
---@field shakeY number
local runProto = {}
-- BetterBags' profiler measures its methods, when it has one (Perf:RegisterPrototype, debug/perf/engine.lua).
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesHeraldRun')
end

function herald:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

-- Spec returns the theme's Panel.Herald, nil without one.
---@return table?
function herald:Spec()
  return style.Theme.Panel.Herald or nil
end

-- Opens says whether the theme's panels open under a banner instead of sliding in.
---@return boolean
function herald:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

-- Closes says whether the theme's panels close behind a gate instead of sliding out.
---@return boolean
function herald:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

-- OpenLock is when the panel is whole under the banner (its threads draw in and its sections cascade from then); OpenTime
-- is the panel's part of the open, until then (it says it has shown); the banner going and the flare's last light linger
-- on the layer after it. CloseTime is the panel's part of the close: until the drawbridge stands and the panel hides.
---@return number
function herald:OpenLock()
  return self:Spec().Open.Reveal[2]
end

---@return number
function herald:OpenTime()
  return self:OpenLock()
end

---@return number
function herald:CloseTime()
  return self:Spec().Close.Hide
end

-- slamAt is when a close's gate slams: the portcullis landing, or the drawbridge standing without one.
---@param C table
---@return number
local function slamAt(C)
  if C.Portcullis ~= nil then
    return C.Portcullis.Drop[2]
  end
  return C.Drawbridge and (C.Drawbridge.Raise or { 0, C.Hide })[2] or C.Hide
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
    if O.Banner ~= nil then
      last(O.Banner.Away and O.Banner.Away[2] or O.Banner.Unfurl[2])
    end
    local F = O.Flare
    if F ~= nil then
      for _, key in ipairs({ "Core", "Ring", "Rays" }) do
        if F[key] ~= nil then
          last(F.At + F[key].Time)
        end
      end
      if F.Motes ~= nil then
        last(F.At + F.Motes.Life[2])
      end
    end
    return clear
  end
  last(O.Hide)
  if O.Fade ~= nil then
    last(O.Fade[2])
  end
  if O.Portcullis ~= nil then
    last(O.Portcullis.Drop[2] + (O.Portcullis.Bounce or 0))
  end
  local K = O.Slam
  if K ~= nil then
    local at = slamAt(O)
    last(at + (K.Decay or 0))
    if K.Dust ~= nil then
      last(at + K.Dust.Life[2])
    end
    if K.Glint ~= nil then
      last(at + K.Glint.Time)
    end
  end
  return clear
end

-- ClearTime is when a phase's last part has gone out, under the theme in use.
---@param phase string "Open" or "Close".
---@return number
function herald:ClearTime(phase)
  return clearOf(self:Spec(), phase)
end

-- Layer returns the herald layer, made the first time: a frame over the whole screen, in the DIALOG strata (above the
-- panels, HIGH) and over the other engines' layers in it (smoke 10, beam 15, paper and bats 20), taking no mouse, with the
-- driver that carries a run on once the panel's part is done.
---@return Frame
function herald:Layer()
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
  return range[1] + (range[2] - range[1]) * herald.Random()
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
  local t = table.remove(herald.pool)
  if t == nil then
    local layer = herald:Layer()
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

-- paint gives a texture a part's art (a theme Textures name, a file or a file ID) and blend mode, its art repeating down
-- its height when it scrolls (wrapV), and returns the part's color: both read now, so a theme going under a run in flight
-- is no error (style:RGBA raises on a color the theme in use lacks).
---@param t Texture
-- Both wrap modes are set every time (SetTexture(textureAsset, wrapModeHorizontal, wrapModeVertical, filterMode),
-- SimpleTextureBaseAPIDocumentation; CLAMP and REPEAT are the client's WRAPMODE values, Blizzard_SharedXML/UI.xsd): a
-- pooled texture that last drew the roll must not keep its REPEAT, and what a nil leaves is not documented.
---@param spec table
---@param blend string The blend mode unless the part names one.
---@param wrapV? boolean
---@return number[]
local function paint(t, spec, blend, wrapV)
  t:SetTexture(style:TexturePath(spec.Texture), "CLAMP", wrapV and "REPEAT" or "CLAMP")
  t:SetBlendMode(spec.BlendMode or blend)
  return { style:RGBA(spec.Color or "White", spec.Alpha) }
end

-- tint colors a texture by a part's color, shaded, at a share of its strength.
---@param t Texture
---@param c number[]
---@param shade number
---@param strength number
local function tint(t, c, shade, strength)
  t:SetVertexColor(c[1] * shade, c[2] * shade, c[3] * shade, c[4] * strength)
end

-- Begin readies a panel's banner ("Open") or gate ("Close") on the herald layer over its body (panel:BodyRect, at its
-- scale), unseen until it draws.
---@param panel table
---@param phase string
---@return NextHeraldRun
function herald:Begin(panel, phase)
  local S = self:Spec()
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  ---@type NextHeraldRun
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    left = left, top = top, w = width, h = height, s = scale,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, clear = clearOf(S, phase), elapsed = 0,
    rows = {}, rays = {}, motes = {}, dust = {}, taken = {}, shakeX = 0, shakeY = 0,
  }, { __index = runProto })
  -- A begin that fails part way (a theme's part it cannot read) gives back what it took before the error goes on.
  local ok, err = pcall(phase == "Open" and run.beginOpen or run.beginClose, run)
  if not ok then
    run:Release()
    error(err, 0)
  end
  return run
end

-- beginOpen readies the banner, its roll and rod, and the flare.
---@private
function runProto:beginOpen()
  local O, s = self.timing, self.s
  local B = O.Banner
  -- The banner's rect, Inset in from the body (Inner on the left, before mirroring); the body without one.
  self.bl, self.br, self.bt, self.bb = self.left, self.left + self.w, self.top, self.top - self.h
  if B ~= nil then
    local I = B.Inset or {}
    self.bl = self.left + (I.Inner or 0) * s
    self.br = self.left + self.w - (I.Outer or 0) * s
    self.bt = self.top - (I.Top or 0) * s
    self.bb = self.top - self.h + (I.Bottom or 0) * s
    for _ = 1, B.Rows or 12 do
      local t = self:take("ARTWORK", 0)
      table.insert(self.rows, { texture = t, color = paint(t, B, "BLEND") })
    end
    if B.Roll ~= nil then
      self.roll = self:take("ARTWORK", 1)
      self.rollColor = paint(self.roll, B.Roll, "BLEND", true)
    end
    if B.Rod ~= nil then
      self.rod = self:take("ARTWORK", 2)
      self.rodColor = paint(self.rod, B.Rod, "BLEND")
    end
  end
  local F = O.Flare
  if F == nil then
    return
  end
  local c = F.Center or { 0.5, 0.5 }
  self.cx = self.bl + c[1] * (self.br - self.bl)
  self.cy = self.bt - c[2] * (self.bt - self.bb)
  if F.Ring ~= nil then
    self.ring = self:take("OVERLAY", 0)
    self.ringColor = paint(self.ring, F.Ring, "ADD")
  end
  if F.Core ~= nil then
    self.core = self:take("OVERLAY", 2)
    self.coreColor = paint(self.core, F.Core, "ADD")
  end
  local R = F.Rays
  if R ~= nil then
    local count = R.Count or 12
    local offset = herald.Random() * 2 * math.pi / count
    for i = 1, count do
      local t = self:take("OVERLAY", 1)
      table.insert(self.rays, { texture = t, color = paint(t, R, "ADD"), angle = offset + 2 * math.pi * (i - 1) / count,
        vary = 1 - (R.Vary or 0) * herald.Random() })
    end
  end
  local M = F.Motes
  if M ~= nil then
    for _ = 1, M.Count or 0 do
      local t = self:take("OVERLAY", 3)
      table.insert(self.motes, { texture = t, color = paint(t, M, "ADD"), angle = 2 * math.pi * herald.Random(),
        speed = between(M.Speed) * s, life = between(M.Life), size = between(M.Size or { 6, 6 }) * s })
    end
  end
end

-- beginClose readies the drawbridge, the portcullis and the slam's dust and glint.
---@private
function runProto:beginClose()
  local C, s = self.timing, self.s
  local function rect(spec)
    local m = (spec and spec.Margin or 0) * s
    return { l = self.left - m, r = self.left + self.w + m, t = self.top + m, b = self.top - self.h - m }
  end
  if C.Drawbridge ~= nil then
    self.bridge = self:take("ARTWORK", 0)
    self.bridgeColor = paint(self.bridge, C.Drawbridge, "BLEND")
    self.bridgeRect = rect(C.Drawbridge)
  end
  if C.Portcullis ~= nil then
    self.gate = self:take("ARTWORK", 1)
    self.gateColor = paint(self.gate, C.Portcullis, "BLEND")
    self.gateRect = rect(C.Portcullis)
  end
  -- The gate's foot: where it slams, dust rises and the glint runs.
  self.foot = self.gateRect or self.bridgeRect or rect(nil)
  self.slam = slamAt(C)
  local K = C.Slam
  if K == nil then
    return
  end
  self.lean = (2 * herald.Random() - 1) * SHAKE_LEAN
  local D = K.Dust
  if D ~= nil then
    local foot = self.foot
    local mid = (foot.l + foot.r) / 2
    for i = 1, D.Count or 0 do
      -- Its two corners first, then along it.
      local x = i == 1 and foot.l or i == 2 and foot.r or foot.l + (foot.r - foot.l) * herald.Random()
      local angle = DUST_RISE * herald.Random()
      local speed = between(D.Drift) * s
      local out = x < mid and -1 or 1
      local t = self:take("OVERLAY", 0)
      table.insert(self.dust, { texture = t, color = paint(t, D, "BLEND"), x = x, vx = out * speed * math.cos(angle),
        vy = speed * math.sin(angle), life = between(D.Life), size = between(D.Size) * s })
    end
  end
  if K.Glint ~= nil then
    self.glint = self:take("OVERLAY", 1)
    self.glintColor = paint(self.glint, K.Glint, "ADD")
  end
end

-- quad moves a texture's corners, each { x, y, u, v } (upper left, lower left, upper right, lower right), mirrored about
-- the body's middle for a panel on the left of the screen. A quad turned the other way round (mirrored) may not be drawn
-- by the client: left and right swap, each corner taking its place on the art along, so the art turns over with it.
---@private
---@param t Texture
---@param a NextHeraldCorner
---@param b NextHeraldCorner
---@param c NextHeraldCorner
---@param d NextHeraldCorner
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
---@private
function runProto:square(t, x, y, size)
  local h = size / 2
  self:quad(t, { x = x - h, y = y + h, u = 0, v = 0 }, { x = x - h, y = y - h, u = 0, v = 1 },
    { x = x + h, y = y + h, u = 1, v = 0 }, { x = x + h, y = y - h, u = 1, v = 1 })
end

-- Draw draws the run t seconds into its phase, and returns the panel's alpha: opening, none until its Reveal, then shown
-- over it; closing, fading under the drawbridge as it rises, none once it stands. A released run draws nothing.
---@param t number
---@return number alpha The panel's.
function runProto:Draw(t)
  local O = self.timing
  if self.phase == "Open" then
    if not self.released then
      self:drawBanner(t)
      self:drawFlare(t)
    end
    return smoothstep(O.Reveal[1], O.Reveal[2], t)
  end
  if not self.released then
    self:drawGate(t)
  end
  local D = O.Drawbridge
  if D == nil then
    return t >= O.Hide - EPS and 0 or 1
  end
  local R = D.Raise or { 0, O.Hide }
  local x = clamp01((t - R[1]) / (R[2] - R[1]))
  return 1 - x * x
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

-- drawBanner draws the banner t seconds into the open: unrolled down to its reveal line, rippling and swaying, its roll on
-- the line and its rod at its top, lifting and fading over its Away.
---@private
---@param t number
function runProto:drawBanner(t)
  local B = self.timing.Banner
  if B == nil then
    return
  end
  local s = self.s
  local bl, br, bt, bb = self.bl, self.br, self.bt, self.bb
  local away = B.Away and smoothstep(B.Away[1], B.Away[2], t) or 0
  local strength = (1 - away) * ((B.In or 0) > 0 and clamp01(t / B.In) or 1)
  local lift = (B.Lift or 0) * s * away
  local U = B.Unfurl
  local u = outQuad(clamp01((t - U[1]) / (U[2] - U[1])))
  local tau = math.max(0, t - U[1])
  local R = B.Ripple or {}
  local decay = math.exp(-(R.Decay or 0) * tau)
  local amp = (R.Amplitude or 0) * s * decay
  local waves, speed, shadeBy = R.Waves or 1, R.Speed or 0, R.Shade or 0
  local W = B.Sway or {}
  local sway = (W.Amount or 0) * s * math.sin(2 * math.pi * (W.Rate or 0) * tau)
  -- Where the cloth lies across and up at v down it: still at the rod, more and more toward the hem.
  local function across(v)
    return amp * v * math.sin(2 * math.pi * (waves * v - speed * tau)) + sway * v
  end
  local function down(v)
    return bt - v * (bt - bb) + lift
  end
  local shown = strength > 0
  local n = #self.rows
  for k, row in ipairs(self.rows) do
    local va, vb = (k - 1) / n, math.min(k / n, u)
    local tex = row.texture
    if shown and vb - va > EPS then
      local da, db = across(va), across(vb)
      self:quad(tex, { x = bl + da, y = down(va), u = 0, v = va }, { x = bl + db, y = down(vb), u = 0, v = vb },
        { x = br + da, y = down(va), u = 1, v = va }, { x = br + db, y = down(vb), u = 1, v = vb })
      local phase = 2 * math.pi * (waves * (va + vb) / 2 - speed * tau)
      tint(tex, row.color, 1 - shadeBy * decay * (0.5 + 0.5 * math.cos(phase)), strength)
    else
      tex:Hide()
    end
  end
  if self.roll ~= nil then
    if shown and u < 1 - EPS then
      local Ro = B.Roll
      local base = (Ro.Height or 0) * s
      local half = base * (1 - (Ro.Shrink or 0) * u) / 2
      local y, d = down(u), across(u)
      -- Turned round once for each length of its own round it has let out: its art scrolls down it.
      local turns = base > 0 and u * (bt - bb) / (math.pi * base) or 0
      self:quad(self.roll, { x = bl + d, y = y + half, u = 0, v = -turns }, { x = bl + d, y = y - half, u = 0, v = 1 - turns },
        { x = br + d, y = y + half, u = 1, v = -turns }, { x = br + d, y = y - half, u = 1, v = 1 - turns })
      tint(self.roll, self.rollColor, 1, strength)
    else
      self.roll:Hide()
    end
  end
  if self.rod ~= nil then
    if shown then
      local Rd = B.Rod
      local over, half = (Rd.Overhang or 0) * s, (Rd.Height or 0) * s / 2
      local y = bt + lift
      self:quad(self.rod, { x = bl - over, y = y + half, u = 0, v = 0 }, { x = bl - over, y = y - half, u = 0, v = 1 },
        { x = br + over, y = y + half, u = 1, v = 0 }, { x = br + over, y = y - half, u = 1, v = 1 })
      tint(self.rod, self.rodColor, 1, strength)
    else
      self.rod:Hide()
    end
  end
end

-- drawFlare draws the trumpet flare t seconds into the open: from its At, its core, ring, rays and motes from the lion
-- (Center: across the banner from its inner side, down it), each over its own Time.
---@private
---@param t number
function runProto:drawFlare(t)
  local F = self.timing.Flare
  if F == nil then
    return
  end
  local s = self.s
  local age = t - F.At
  local cx, cy = self.cx, self.cy
  -- How far through a part's time it is, or nil before or after it.
  local function through(time)
    local x = age / time
    if age < 0 or x >= 1 - EPS then
      return nil
    end
    return x
  end
  if self.core ~= nil then
    local x = through(F.Core.Time)
    if x == nil then
      self.core:Hide()
    else
      self:square(self.core, cx, cy, (F.Core.Size or 0) * s)
      tint(self.core, self.coreColor, 1, flash(x))
    end
  end
  if self.ring ~= nil then
    local G = F.Ring
    local x = through(G.Time)
    if x == nil then
      self.ring:Hide()
    else
      self:square(self.ring, cx, cy, ((G.From or 0) + ((G.To or 0) - (G.From or 0)) * outQuad(x)) * s)
      tint(self.ring, self.ringColor, 1, 1 - x)
    end
  end
  local R = F.Rays
  if R ~= nil then
    local x = through(R.Time)
    local spin = math.rad(R.Spin or 0) * math.max(0, age)
    local grow = x and outQuad(clamp01(x / RAY_GROW)) or 0
    local hw = (R.Width or 0) * s / 2
    for _, ray in ipairs(self.rays) do
      local tex = ray.texture
      if x == nil then
        tex:Hide()
      else
        -- Its art upright: its foot (v 1) on the core, its tip (v 0) out along it.
        local angle = ray.angle + spin
        local dx, dy = math.cos(angle), math.sin(angle)
        local nx, ny = -dy, dx
        local length = (R.Length or 0) * s * ray.vary * grow
        local tx, ty = cx + dx * length, cy + dy * length
        self:quad(tex, { x = tx + nx * hw, y = ty + ny * hw, u = 0, v = 0 }, { x = cx + nx * hw, y = cy + ny * hw, u = 0, v = 1 },
          { x = tx - nx * hw, y = ty - ny * hw, u = 1, v = 0 }, { x = cx - nx * hw, y = cy - ny * hw, u = 1, v = 1 })
        tint(tex, ray.color, 1, flash(x))
      end
    end
  end
  local M = F.Motes
  if M ~= nil then
    local gravity = (M.Gravity or 0) * s
    for _, mote in ipairs(self.motes) do
      local tex = mote.texture
      if age < 0 or age >= mote.life - EPS then
        tex:Hide()
      else
        local f = age / mote.life
        local x = cx + math.cos(mote.angle) * mote.speed * age
        local y = cy + math.sin(mote.angle) * mote.speed * age - 0.5 * gravity * age * age
        self:square(tex, x, y, mote.size * (1 - 0.5 * f))
        tint(tex, mote.color, 1, 1 - f)
      end
    end
  end
end

-- drawGate draws the gate t seconds into the close: the drawbridge swinging up and standing, the portcullis dropping and
-- slamming, the shake, dust and glint of the slam, all of the gate fading over Fade.
---@private
---@param t number
function runProto:drawGate(t)
  local C, s = self.timing, self.s
  local fade = C.Fade and 1 - smoothstep(C.Fade[1], C.Fade[2], t) or 1
  local K = C.Slam
  local since = t - self.slam
  -- The shake: less and less from the slam over Decay, along a line Lean off upright, at most Shake.
  self.shakeX, self.shakeY = 0, 0
  if K ~= nil and since >= 0 and since < (K.Decay or 0) - EPS then
    local amp = (K.Shake or 0) * s * (1 - since / K.Decay) * math.sin(2 * math.pi * (K.Rate or 25) * since)
    self.shakeX, self.shakeY = amp * math.sin(self.lean), amp * math.cos(self.lean)
  end
  local sx, sy = self.shakeX, self.shakeY
  if self.bridge ~= nil then
    local D = C.Drawbridge
    local r = self.bridgeRect
    local R = D.Raise or { 0, C.Hide }
    local x = clamp01((t - R[1]) / (R[2] - R[1]))
    -- Hauled up, faster and faster: phi from lying flat toward the viewer (its far end nearer, so wider by Lean) to upright.
    local phi = (1 - x * x) * math.pi / 2
    local p = 1 + (D.Lean or 0) * math.sin(phi)
    local height = (r.t - r.b) * math.cos(phi) * p
    if fade <= 0 or height < 0.5 then
      self.bridge:Hide()
    else
      local mid, half = (r.l + r.r) / 2, (r.r - r.l) / 2 * p
      local top = r.b + height
      self:quad(self.bridge, { x = mid - half + sx, y = top + sy, u = 0, v = 0 }, { x = r.l + sx, y = r.b + sy, u = 0, v = 1 },
        { x = mid + half + sx, y = top + sy, u = 1, v = 0 }, { x = r.r + sx, y = r.b + sy, u = 1, v = 1 })
      local lit = D.Lit or 1
      tint(self.bridge, self.bridgeColor, lit + (1 - lit) * math.cos(phi), fade)
    end
  end
  if self.gate ~= nil then
    local P = C.Portcullis
    local r = self.gateRect
    local full = r.t - r.b
    local x = clamp01((t - P.Drop[1]) / (P.Drop[2] - P.Drop[1]))
    -- Falling out of its slot at the top: down by gravity, then past its rest by up to Overshoot and back up once.
    local bounce = 0
    local after = t - P.Drop[2]
    local B = P.Bounce or 0
    if after >= 0 and after < B then
      bounce = -(P.Overshoot or 0) * s * math.sin(2 * math.pi * after / B) * (1 - after / B)
    end
    local bottom = r.t - full * x * x + bounce
    local shown = math.min(full, r.t - bottom)
    if t < P.Drop[1] or fade <= 0 or shown < 0.5 then
      self.gate:Hide()
    else
      local top, v0 = bottom + shown, 1 - shown / full
      self:quad(self.gate, { x = r.l + sx, y = top + sy, u = 0, v = v0 }, { x = r.l + sx, y = bottom + sy, u = 0, v = 1 },
        { x = r.r + sx, y = top + sy, u = 1, v = v0 }, { x = r.r + sx, y = bottom + sy, u = 1, v = 1 })
      tint(self.gate, self.gateColor, 1, fade)
    end
  end
  local foot = self.foot
  for _, puff in ipairs(self.dust) do
    local tex = puff.texture
    if since < 0 or since >= puff.life - EPS then
      tex:Hide()
    else
      local f = since / puff.life
      self:square(tex, puff.x + puff.vx * since, foot.b + puff.vy * since, puff.size * (0.6 + 0.4 * f))
      tint(tex, puff.color, 1, 1 - f)
    end
  end
  if self.glint ~= nil then
    local G = K.Glint
    local x = since / G.Time
    if since < 0 or x >= 1 - EPS or fade <= 0 then
      self.glint:Hide()
    else
      -- Along the spikes from the inner side across.
      self:square(self.glint, foot.l + (foot.r - foot.l) * x, foot.b + sy, (G.Size or 0) * s)
      tint(self.glint, self.glintColor, 1, math.sin(math.pi * x) * fade)
    end
  end
end

-- Linger lets the run live on by itself on the herald layer's driver from t seconds into it (the panel's part by
-- default): the banner going and the flare's light dying after an open, the portcullis falling after a close. A run
-- already past its last part is given back at once.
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
  herald.living[self] = true
  local driver = herald:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      herald:Step(elapsed)
    end)
  end
end

-- ReleasePanel gives back every lingering run of a panel: it opens or closes again, and its new run takes the place
-- (the last close's gate is not drawn over a new open, nor a lingering banner over a close).
---@param panel table
function herald:ReleasePanel(panel)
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
herald.OnError = nil

-- fail gives back a run whose draw failed and reports it.
---@param run NextHeraldRun
---@param err any
local function fail(run, err)
  pcall(run.Release, run)
  local report = herald.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

-- Step lives every lingering run on elapsed seconds, giving back those that have gone out, and stops the driver when
-- none is left. A run whose draw fails (a theme's number that is no number) is given back and reported, once, and the
-- rest go on: the driver runs every frame, and an error there would repeat on every one.
---@param elapsed number
function herald:Step(elapsed)
  -- Over a list made first, as NextTween's Step is: a failure's report may give back every run (HeraldHooks' Fail runs
  -- Init) while the table is being walked.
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
  herald.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  -- Every texture it took, whatever holds it: a begin that failed part way may have taken one it never kept.
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(herald.pool, t)
  end
  for _, key in ipairs({ "roll", "rod", "core", "ring", "bridge", "gate", "glint" }) do
    self[key] = nil
  end
  self.rows, self.rays, self.motes, self.dust, self.taken = {}, {}, {}, {}, {}
end

herald:Init()
