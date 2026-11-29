-- zephyr_spec.lua -- ns.Zephyr (themes/next/Zephyr.lua): a Next theme's panel opening as a Skyborne descent (two cloud
-- banks parting like curtains, mirror images, as the window, the body's own lattice in its frame, descends straight down
-- into place; four sigils flying in a mirrored formation along true arcs and locking into the frame's banded corners
-- with a ring flash and a glint; a violet ley line tracing the frame from the top middle down both sides; the crest
-- settling with a crystal flash), and closing as an ascension (the body's sheet in its frame laid over the panel as it
-- fades, then the window's two halves folding toward the vertical middle in true perspective as two ceremonial wings
-- sweep in over them and meet at the middle; the folded column rising straight up and fading before the room's edge; a
-- column of light; wind streaks, motes and shed feathers in mirrored pairs) (Panel.Zephyr; the High Order Skyborne theme).
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Zephyr.lua"))("BetterBags-Themes", ns)
local zephyr = ns.Zephyr

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

-- SHIPPED: design.md's provisional numbers (themes/next/HighOrderSkyborne.lua is loaded in their place once it gives a
-- Panel.Zephyr, as gilt_spec.lua loads ArtDeco.lua).
local ART = "ART\\"
-- The rest pieces the frame's slices do not hold ($S/skyborne/crest_place.txt): winglets, a full bag's side crystals,
-- and (the close only: the open's sigils fly in to take their place) the corner sigils, never flipped.
local function stud(file, point, w, h, x, y, mirror)
  return { Texture = file, Color = "White", Point = point, Width = w, Height = h, X = x, Y = y, Mirror = mirror }
end
local function studs(sigils)
  local W = "HighOrderSkyborneWinglet"
  local full = { stud(W .. "R", "TOPINNER", 48, 12, 4, -14), stud(W .. "D", "TOPINNER", 12, 48, -14, 4),
    stud(W .. "R", "BOTTOMINNER", 48, 12, 4, 14), stud(W .. "U", "BOTTOMINNER", 12, 48, -14, -4),
    stud("HighOrderSkyborneSideCrystal", "TOPINNER", 64, 16, 197, -16),
    stud("HighOrderSkyborneSideCrystal", "BOTTOMINNER", 64, 16, 197, 16) }
  local small = { stud(W .. "R", "TOPINNER", 48, 12, 4, -14), stud(W .. "D", "TOPINNER", 12, 48, -14, 4),
    stud(W .. "R", "BOTTOMINNER", 48, 12, 4, 14), stud(W .. "U", "BOTTOMINNER", 12, 48, -14, -4),
    stud(W .. "L", "TOPOUTER", 48, 12, 4, -14), stud(W .. "D", "TOPOUTER", 12, 48, -14, 4),
    stud(W .. "L", "BOTTOMOUTER", 48, 12, 4, 14), stud(W .. "U", "BOTTOMOUTER", 12, 48, -14, -4) }
  if sigils then
    local S = "HighOrderSkyborneSigil"
    for _, list in ipairs({ full, small }) do
      table.insert(list, stud(S, "TOPINNER", 28, 28, -18, -18, false))
      table.insert(list, stud(S, "BOTTOMINNER", 28, 28, -18, 18, false))
    end
    table.insert(small, stud(S, "TOPOUTER", 28, 28, -18, -18, false))
    table.insert(small, stud(S, "BOTTOMOUTER", 28, 28, -18, 18, false))
  end
  return { Full = full, Small = small }
end
local function chrome(sigils)
  -- window.png's bands, each 16 out of the body and 8 in (design.md "Engine art").
  local function band() return { Out = 16, Width = 24 } end
  -- (a full bag's outer side is the screen's edge: an Outer side of no width)
  return { Texture = "HighOrderSkyborneWindow", Color = "White", Slice = { 24, 24, 24, 24 }, Canvas = 256,
    Full = { Inner = band(), Outer = { Out = 16, Width = 0 }, Top = band(), Bottom = band() },
    Small = { Inner = band(), Outer = band(), Top = band(), Bottom = band() }, Studs = studs(sigils) }
end
local function crest(time)
  -- (design.md "Shared crest data"; the art agent's $S/skyborne/crest_place.txt may move them)
  -- (the rest glow 72 across and the crystal's glint 32, both on the crystal, 80 above the base: their pulses' middles)
  return { Texture = "HighOrderSkyborneCrest", Color = "White", Size = 96, Small = { X = 64, Y = 6 },
    Full = { X = 229, Y = -100 }, Halo = "HighOrderSkyborneGlow",
    Glow = { Size = 72 / 96, Rise = 80 / 96, Alpha = 0.425, Color = "Violet" }, Light = "VioletPale", Time = time }
end
local SKY = {
  Palette = { Dusk = { 0.065, 0.06, 0.095, 1 }, Marble = { 0.92, 0.9, 0.85, 1 }, Gold = { 0.81, 0.63, 0.28, 1 },
    GoldPale = { 1.0, 0.9, 0.59, 1 }, Violet = { 0.59, 0.27, 0.92, 1 }, VioletPale = { 0.92, 0.8, 1.0, 1 },
    Cerulean = { 0.17, 0.44, 0.67, 1 }, Cloud = { 0.93, 0.94, 0.98, 1 }, White = { 1, 1, 1, 1 } },
  Textures = { HighOrderSkyborneWindow = ART .. "window.png", HighOrderSkyborneBody = ART .. "body.png",
    HighOrderSkyborneCloud = ART .. "cloud.png", HighOrderSkyborneSigil = ART .. "sigil.png",
    HighOrderSkyborneRing = ART .. "ring.png", HighOrderSkyborneWing = ART .. "wing.png",
    HighOrderSkyborneBeam = ART .. "beam.png", HighOrderSkyborneStreak = ART .. "streak.png",
    HighOrderSkyborneCrest = ART .. "crest.png", HighOrderSkyborneCrystal = ART .. "crystal.png",
    HighOrderSkyborneGlow = ART .. "glow.png", HighOrderSkyborneMote = ART .. "mote.png",
    HighOrderSkyborneFeather = ART .. "feather.png", HighOrderSkyborneWingletR = ART .. "winglet_r.png",
    HighOrderSkyborneWingletL = ART .. "winglet_l.png", HighOrderSkyborneWingletU = ART .. "winglet_u.png",
    HighOrderSkyborneWingletD = ART .. "winglet_d.png", HighOrderSkyborneSideCrystal = ART .. "sidecrystal.png" },
  Panel = {
    Fill = { Texture = "HighOrderSkyborneBody", HorizTile = true, VertTile = true },
    Zephyr = {
      Open = {
        Reveal = { 0.72, 0.88 }, Away = { 0.88, 1.06 }, Margin = 120,
        Clouds = { Texture = "HighOrderSkyborneCloud", Color = "Cloud", Alpha = 0.95, Rows = 14, Thin = 0.35,
          Time = { 0, 0.5 } },
        Descent = { Texture = "HighOrderSkyborneBody", Color = "White", Tile = 256, Columns = 3, Drop = 100, Short = 40,
          Time = { 0.04, 0.4 } },
        Chrome = chrome(false),
        -- (the corner medallion's middle in window.png's corner slice, and sigil.png's drawn size: provisional until
        -- the art agent reports them)
        Sigils = { Texture = "HighOrderSkyborneSigil", Color = "White", Size = 28, Center = { X = 12, Y = 12 }, Mirror = false,
          Reach = 90, Sweep = 70, Stagger = 0.08, Ring = "HighOrderSkyborneRing", Glint = "HighOrderSkyborneCrystal",
          Light = "GoldPale", Life = 0.3, Time = { 0.4, 0.7 } },
        Ley = { Texture = "HighOrderSkyborneBeam", Color = "Violet", Alpha = 1, Width = 10, Time = { 0.4, 0.88 } },
        Crest = (function()
          local c = crest({ 0.46, 0.72 })
          c.Rise, c.Spark, c.Crystal = 24, "HighOrderSkyborneCrystal", { X = 0.5, Y = 80 / 96 }
          -- (landed, and its crystal flashed to its full, before Reveal's start)
          c.Time = { 0.4, 0.58 }
          return c
        end)(),
      },
      Close = {
        Hide = 0.27, Vanish = { 0.12, 0.27 }, Margin = 160,
        Sheet = { Texture = "HighOrderSkyborneBody", Color = "White", Tile = 256, In = { 0, 0.12 } },
        Chrome = chrome(true),
        Crest = (function()
          local c = crest({ 0.27, 0.45 })
          c.Spark, c.Shine = "HighOrderSkyborneCrystal", { Size = 32 / 96, Rise = 80 / 96, Alpha = 0.375 }
          return c
        end)(),
        Fold = { Columns = 4, Angle = 66, Time = { 0.27, 0.66 } },
        Wings = { Texture = "HighOrderSkyborneWing", Color = "White", Height = 1 },
        Ascend = { Rise = 600, Short = 60, Time = { 0.66, 1.3 } },
        Beam = { Texture = "HighOrderSkyborneBeam", Color = "VioletPale", Alpha = 0.8, Width = 90, Time = { 0.55, 1.45 } },
        Streaks = { Texture = "HighOrderSkyborneStreak", Color = "Cloud", Alpha = 0.7, Count = 6, Width = 12,
          Length = 220, Rise = 520, Spread = 70, Life = { 0.35, 0.5 }, Time = { 0.6, 1.4 } },
        Feathers = { Texture = "HighOrderSkyborneFeather", Color = "White", Count = 3, Size = 44, Fall = 120, Drift = 40,
          Sway = 25, Life = { 0.6, 0.85 }, Time = { 0.6, 1.5 } },
        Motes = { Texture = "HighOrderSkyborneMote", Color = "GoldPale", Count = 6, Size = 12, Rise = 180, Spread = 40,
          Life = { 0.4, 0.6 }, Time = { 0.6, 1.5 } },
      },
    },
  },
}
do
  local file = loadfile(THEMES .. "themes/next/HighOrderSkyborne.lua")
  if file ~= nil then
    local found
    pcall(file, "BetterBags-Themes", { NEXT_TEXTURES = ART, FONTS = "FONTS\\",
      RegisterNextTheme = function(t) found = t end })
    if found and found.Panel and found.Panel.Zephyr then
      SKY = found
      print("zephyr_spec: SHIPPED from themes/next/HighOrderSkyborne.lua")
    end
  end
end
SKY.Palette.White = SKY.Palette.White or { 1, 1, 1, 1 }
local SHIPPED = SKY.Panel.Zephyr
local PALETTE, TEXTURES = SKY.Palette, SKY.Textures
local FILL = SKY.Panel.Fill

-- The test numbers: the shipped ones with the body's art tiled every 200 (not 256), so a test of where the art lies
-- sees the tile.
local TEST = copy(SHIPPED)
TEST.Open.Descent.Tile, TEST.Close.Sheet.Tile = 200, 200

-- The body: left 1000, top 900, 400 x 600 (to 300).
local L, T = 1000, 900

local function near(a, b, eps)
  return math.abs(a - b) <= (eps or 1e-6)
end

-- A texture's corners on the screen: UL, LL, UR, LR (the client's slots), x and y each.
local function corners(t)
  local ulx, uly = t:GetVertexOffset(1)
  local llx, lly = t:GetVertexOffset(2)
  local urx, ury = t:GetVertexOffset(3)
  local lrx, lry = t:GetVertexOffset(4)
  return { { ulx, uly + 1 }, { llx, lly }, { urx + 1, ury + 1 }, { lrx + 1, lry } }
end

local function bounds(t)
  local l, r, b, tp = math.huge, -math.huge, math.huge, -math.huge
  for _, p in ipairs(corners(t)) do
    l, r, b, tp = math.min(l, p[1]), math.max(r, p[1]), math.min(b, p[2]), math.max(tp, p[2])
  end
  return l, r, b, tp
end

local function middle(t)
  local l, r, b, tp = bounds(t)
  return (l + r) / 2, (b + tp) / 2
end

-- The texture coordinate at the screen's corners of an upright quad: u at its left and right, v at its top and bottom.
local function uvBox(t)
  local c, uv = corners(t), { t:GetTexCoord() }
  local l, tp = math.huge, -math.huge
  for _, p in ipairs(c) do l, tp = math.min(l, p[1]), math.max(tp, p[2]) end
  local out = {}
  for k = 1, 4 do
    local x = near(c[k][1], l, 1e-6) and "l" or "r"
    local y = near(c[k][2], tp, 1e-6) and "t" or "b"
    out[x .. y] = { uv[2 * k - 1], uv[2 * k] }
  end
  return out
end

local function alpha(t)
  local g = t._gradient
  if g ~= nil then
    return math.max(g.min.a, g.max.a)
  end
  return (select(4, t:GetVertexColor()))
end

local function luma(r, g, b)
  return (r + g + b) / 3
end

-- A texture's strength (alpha) and light (luma of its colour) at 11 points across its gradient, else flat.
local function across(t)
  local g, a, l = t._gradient, {}, {}
  for i = 0, 10 do
    if g ~= nil then
      a[i + 1] = g.min.a + (g.max.a - g.min.a) * i / 10
      l[i + 1] = luma(g.min.r, g.min.g, g.min.b) + (luma(g.max.r, g.max.g, g.max.b) - luma(g.min.r, g.min.g, g.min.b))
        * i / 10
    else
      local r, gg, b, aa = t:GetVertexColor()
      a[i + 1], l[i + 1] = aa, luma(r, gg, b)
    end
  end
  return a, l
end

-- Each vertex slot's light as the client draws a gradient (HORIZONTAL the first colour on UL and LL; VERTICAL the first
-- at the bottom, LL and LR), else the vertex colour's.
local function slotLight(t)
  local g = t._gradient
  if g == nil then
    local r, gg, b = t:GetVertexColor()
    local l = luma(r, gg, b)
    return { l, l, l, l }
  end
  local lo, hi = luma(g.min.r, g.min.g, g.min.b), luma(g.max.r, g.max.g, g.max.b)
  if g.orientation == "HORIZONTAL" then
    return { lo, lo, hi, hi }
  end
  return { hi, lo, hi, lo }
end

local function area(t)
  local c = corners(t)
  local function tri(a, b, d)
    return math.abs((b[1] - a[1]) * (d[2] - a[2]) - (b[2] - a[2]) * (d[1] - a[1])) / 2
  end
  return tri(c[1], c[2], c[3]) + tri(c[4], c[3], c[2])
end

local function bothRound(t)
  local c = corners(t)
  local function cross(o, p, q)
    return (p[1] - o[1]) * (q[2] - o[2]) - (p[2] - o[2]) * (q[1] - o[1])
  end
  local a, b = cross(c[1], c[2], c[3]), cross(c[4], c[3], c[2])
  return a >= -1e-6 and b >= -1e-6
end

local function finiteQuad(t)
  for _, p in ipairs(corners(t)) do
    if not (p[1] == p[1] and p[2] == p[2] and math.abs(p[1]) < 1e7 and math.abs(p[2]) < 1e7) then return false end
  end
  for _, n in ipairs({ t:GetTexCoord() }) do
    if not (n == n and n > -math.huge and n < math.huge) then return false end
  end
  local a = alpha(t)
  return a == a
end

-- Each vertex slot's alpha as the client draws a gradient, else the vertex colour's.
local function slotAlpha(t)
  local g = t._gradient
  if g == nil then
    local a = select(4, t:GetVertexColor())
    return { a, a, a, a }
  end
  if g.orientation == "HORIZONTAL" then
    return { g.min.a, g.min.a, g.max.a, g.max.a }
  end
  return { g.max.a, g.min.a, g.max.a, g.min.a }
end

-- Where on the screen an upright quad draws the middle of its art (u and v 0.5), wherever it is cut.
local function artMiddle(t)
  local l, r, b, tp = bounds(t)
  local uv = uvBox(t)
  local u0, u1, v0, v1 = uv.lt[1], uv.rt[1], uv.lt[2], uv.lb[2]
  return l + (0.5 - u0) / (u1 - u0) * (r - l), tp - (0.5 - v0) / (v1 - v0) * (tp - b)
end

local function lerp(a, b, u)
  return a + (b - a) * u
end

local function shown(t)
  return t:IsShown() and alpha(t) > 1e-9
end

describe("ns.Zephyr", function()
  local savedRandom

  local function theme(spec, palette)
    UseNextTheme({ Palette = palette or PALETTE, Textures = TEXTURES, Panel = { Fill = FILL, Zephyr = spec } })
  end

  local function shipped()
    theme(copy(SHIPPED))
    return copy(SHIPPED)
  end

  local function panelOn(side, scale, strength, small)
    local s = scale or 1
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, 600 * s, 400 * s, s end,
      frame = strength and { GetAlpha = function() return strength end } or nil,
      IsSmall = function() return small == true end }
  end

  local function bodyOn(side, h, w, sc, small, left, top)
    return { side = side or "RIGHT", BodyRect = function() return left or 1000, top or 900, h, w, sc or 1 end,
      IsSmall = function() return small == true end }
  end

  local SW, SH = 1920, 1200
  local function full(side)
    local left = side == "LEFT" and 0 or SW - 458
    return { side = side, BodyRect = function() return left, SH, SH, 458, 1 end, IsSmall = function() return false end }
  end

  local function driver()
    return zephyr:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded(start)
    local seed = start or 11
    zephyr.Random = function()
      seed = (seed * 16807) % 2147483647
      return seed / 2147483647
    end
  end

  local function has(problems, text)
    for _, p in ipairs(problems) do
      if p:find(text, 1, true) then return true end
    end
    return false, table.concat(problems, "; ")
  end

  local function within(t, l, r, b, tp, what)
    for _, p in ipairs(corners(t)) do
      assert.is_true(p[1] >= l - 1e-6 and p[1] <= r + 1e-6 and p[2] >= b - 1e-6 and p[2] <= tp + 1e-6,
        string.format("%s %s at %.3f, %.3f (room %.1f %.1f %.1f %.1f)", what, tostring(t:GetTexture()), p[1], p[2],
          l, r, b, tp))
    end
  end

  -- The room on the screen (the body grown by Margin, on the screen).
  local function room(run)
    local l, r = run.xl, run.xr
    if run.mirrored then l, r = 2 * run.axis - run.xr, 2 * run.axis - run.xl end
    return l, r, run.yb, run.yt
  end

  -- Every shown quad inside the room, finite, the right way round.
  local function inside(run, what)
    local l, r, b, tp = room(run)
    for _, t in ipairs(run.taken) do
      if t:IsShown() then
        assert.is_true(finiteQuad(t), what .. " " .. tostring(t:GetTexture()) .. " not finite")
        within(t, l, r, b, tp, what)
        assert.is_true(bothRound(t), what .. " " .. tostring(t:GetTexture()) .. " turned over")
      end
    end
  end

  -- Every corner of every shown quad within TRAVEL_SPEED (scaled) between draws dt apart, followed by its texture
  -- coordinates to whichever slot it is drawn in.
  local function corneredSpeed(run, from, to, dt, scale, what)
    local most = zephyr.TRAVEL_SPEED * scale * dt + 1e-6
    local was = {}
    for when = from, to, dt do
      run:Draw(when)
      for _, t in ipairs(run.taken) do
        if t:IsShown() then
          local c, uv = corners(t), { t:GetTexCoord() }
          for k = 1, 4 do c[k].u, c[k].v = uv[2 * k - 1], uv[2 * k] end
          local w = was[t]
          if w then
            local map, whole, used = {}, true, {}
            for k = 1, 4 do
              for m = 1, 4 do
                if near(w[m].u, c[k].u, 1e-9) and near(w[m].v, c[k].v, 1e-9) and not used[m] then map[k] = m end
              end
              whole = whole and map[k] ~= nil
              if map[k] then used[map[k]] = true end
            end
            for k = 1, 4 do
              local j = whole and map[k] or k
              local d = math.sqrt((c[k][1] - w[j][1]) ^ 2 + (c[k][2] - w[j][2]) ^ 2)
              assert.is_true(d <= most, string.format("%s %s at %.4f: a corner went %.0f a second", what,
                tostring(t:GetTexture()), when, d / dt))
            end
          end
          was[t] = area(t) > 1e-6 and c or nil
        else
          was[t] = nil
        end
      end
    end
  end

  -- The shown textures of a list of parts (each { texture = t }).
  local function textures(list, key)
    local out = {}
    for _, p in ipairs(list) do
      local t = p[key or "texture"]
      if t and t:IsShown() then table.insert(out, t) end
    end
    return out
  end

  before_each(function()
    savedRandom = zephyr.Random
    seeded()
    zephyr:Init()
    theme(copy(TEST))
  end)

  after_each(function()
    zephyr:Init()
    zephyr.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Zephyr.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Zephyr)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive, after those loaded before it", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Zephyr.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Zephyr }, with.PanelEngines)
    end)

    it("keeps the family's contract", function()
      assert.are.equal(0.95, zephyr.BUDGET)
      assert.are.equal(0.03, zephyr.MIN_SPAN)
      assert.are.equal(0.12, zephyr.FADE_TIME)
      assert.are.equal(0.15, zephyr.PANEL_FADE)
      assert.are.equal(5000, zephyr.TRAVEL_SPEED)
      for _, name in ipairs({ "Init", "Random", "Spec", "Opens", "Closes", "OpenLock", "OpenTime", "CloseTime",
        "ClearTime", "Layer", "Begin", "ReleasePanel", "Step", "Check" }) do
        assert.are.equal("function", type(zephyr[name]), name)
      end
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = zephyr:Begin(panelOn(), phase)
        for _, name in ipairs({ "Draw", "Unfold", "Raise", "Linger", "Release" }) do
          assert.are.equal("function", type(run[name]), name)
        end
        assert.are.equal("table", type(run.taken))
        run:Release()
      end
    end)
  end)

  describe("Check", function()
    it("names no part Frame, which BetterBags' theme check reads as its own frame spec", function()
      local function walk(t, path)
        for k, v in pairs(t) do
          assert.are_not.equal("Frame", k, "at " .. path)
          if type(v) == "table" then walk(v, path .. "." .. tostring(k)) end
        end
      end
      walk(SHIPPED, "Panel.Zephyr")
      assert.is_nil(zephyr.OPEN_KEYS.Frame)
      assert.is_nil(zephyr.CLOSE_KEYS.Frame)
    end)

    it("finds nothing wrong with the test numbers or the shipped ones, nor does BetterBags' own check", function()
      assert.are.same({}, zephyr:Check(copy(TEST), SKY))
      assert.are.same({}, zephyr:Check(copy(SHIPPED), SKY))
      shipped()
      local sonataNext = LibStub("AceAddon-3.0"):GetAddon("BetterBags"):GetModule("SonataNext")
      for _, p in ipairs(sonataNext:Check("Spec")) do
        assert.is_nil(p:find("Zephyr", 1, true), p)
      end
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(TEST)
      s.Open.Clouds.Colour = "White"
      s.Close.Wings.Span = 2
      s.Open.Crest.Small.Z = 3
      s.Close.Streaks = 4
      s.Open.Chrome.Full.Left = { Out = 0, Width = 4 }
      s.Close.Shimmer = {}
      s.Open.Sigils.Center.Z = 1
      local problems = zephyr:Check(s, SKY)
      assert.is_true(has(problems, "Panel.Zephyr.Open.Clouds.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Zephyr.Close.Wings.Span: no such part"))
      assert.is_true(has(problems, "Panel.Zephyr.Open.Crest.Small.Z: no such part"))
      assert.is_true(has(problems, "Panel.Zephyr.Close.Streaks: a table"))
      assert.is_true(has(problems, "Panel.Zephyr.Open.Chrome.Full.Left: no such part"))
      assert.is_true(has(problems, "Panel.Zephyr.Close.Shimmer: no such part"))
      assert.is_true(has(problems, "Panel.Zephyr.Open.Sigils.Center.Z: no such part"))
      assert.are.same({ "Panel.Zephyr: a table" }, zephyr:Check(5, SKY))
    end)

    it("needs a Reveal inside the bank's second, a Hide, the panel faded out by it, every panel fade PANEL_FADE "
      .. "long, Away from Reveal's end and FADE_TIME long", function()
      local cases = {
        { function(s) s.Open.Reveal = { 0.8, 0.96 } end, "Open.Reveal: ends by 0.95" },
        { function(s) s.Open.Reveal = { 0.8, 0.9 } end, "Open.Reveal: at least 0.15 long" },
        { function(s) s.Open.Away = { 0.8, 1.0 } end, "Open.Away: from no earlier than Reveal's end" },
        { function(s) s.Open.Away = { 0.88, 0.95 } end, "Open.Away: at least 0.12 long" },
        { function(s) s.Open.Away = nil end, "Open.Away: two numbers" },
        { function(s) s.Close.Hide = nil end, "Close.Hide: more than nothing" },
        { function(s) s.Close.Vanish = { 0.12, 0.3 } end, "Close.Vanish: ends by Hide" },
        { function(s) s.Close.Vanish = { 0.17, 0.27 } end, "Close.Vanish: at least 0.15 long" },
        { function(s) s.Close.Sheet.In = { 0, 0.1 } end, "Close.Sheet.In: at least 0.12 long" },
        { function(s) s.Close.Sheet.In = { 0.05, 0.17 } end, "Close.Sheet.In: up by Vanish's start" },
      }
      for _, c in ipairs(cases) do
        local s = copy(TEST)
        c[1](s)
        assert.is_true(has(zephyr:Check(s, SKY), "Panel.Zephyr." .. c[2]))
      end
    end)

    it("orders the open: everything landed by Reveal's start, nothing riding the descent (the sigils, the ley line and "
      .. "the crest from its end), the ley line gone by Away's end, every eased growth PANEL_FADE long",
      function()
      local cases = {
        { function(s) s.Open.Clouds.Time = { 0, 0.8 } end, "Open.Clouds.Time: landed by Reveal's start" },
        { function(s) s.Open.Descent.Time = { 0.04, 0.8 } end, "Open.Descent.Time: landed by Reveal's start" },
        { function(s) s.Open.Sigils.Time = { 0.4, 0.8 } end, "Open.Sigils.Time: landed by Reveal's start" },
        { function(s) s.Open.Ley.Time = { 0.4, 1.2 } end, "Open.Ley.Time: gone by Away's end" },
        { function(s) s.Open.Crest.Time = { 0.5, 0.8 } end, "Open.Crest.Time: landed by Reveal's start" },
        { function(s) s.Open.Sigils.Time = { 0.3, 0.7 } end, "Open.Sigils.Time: from the descent's end" },
        { function(s) s.Open.Ley.Time = { 0.3, 0.7 } end, "Open.Ley.Time: from the descent's end" },
        { function(s) s.Open.Crest.Time = { 0.3, 0.7 } end, "Open.Crest.Time: from the descent's end" },
        { function(s) s.Open.Clouds.Time = { 0, 0.1 } end, "Open.Clouds.Time: at least 0.15 long" },
        { function(s) s.Open.Descent.Time = { 0.04, 0.15 } end, "Open.Descent.Time: at least 0.15 long" },
        { function(s) s.Open.Crest.Time = { 0.5, 0.6 } end, "Open.Crest.Time: at least 0.15 long" },
        { function(s) s.Open.Ley.Time = { 0.5, 0.6 } end, "Open.Ley.Time: at least 0.24 long" },
        -- (each pair flies over Time less Stagger: at least PANEL_FADE)
        { function(s) s.Open.Sigils.Time = { 0.4, 0.62 } end, "Open.Sigils.Time: at least 0.23 long" },
        { function(s) s.Open.Sigils.Life = 0.2 end, "Open.Sigils.Life: at least 0.24 long" },
      }
      for _, c in ipairs(cases) do
        local s = copy(TEST)
        c[1](s)
        assert.is_true(has(zephyr:Check(s, SKY), "Panel.Zephyr." .. c[2]))
      end
    end)

    it("orders the close: nothing moved or lit over the sheet before Vanish's end, the fold and wings first, the ascent "
      .. "from the fold's end, the feathers from the wings', every fade by time", function()
      local cases = {
        { function(s) s.Close.Fold.Time = { 0.2, 0.66 } end, "Close.Fold.Time: from Vanish's end" },
        { function(s) s.Close.Crest.Time = { 0.2, 0.45 } end, "Close.Crest.Time: from Vanish's end" },
        { function(s) s.Close.Ascend.Time = { 0.2, 1.3 } end, "Close.Ascend.Time: from Vanish's end" },
        { function(s) s.Close.Ascend.Time = { 0.6, 1.3 } end, "Close.Ascend.Time: from the fold's end" },
        { function(s) s.Close.Beam.Time = { 0.2, 1.3 } end, "Close.Beam.Time: from Vanish's end" },
        { function(s) s.Close.Streaks.Time = { 0.2, 1.3 } end, "Close.Streaks.Time: from Vanish's end" },
        { function(s) s.Close.Motes.Time = { 0.2, 1.3 } end, "Close.Motes.Time: from Vanish's end" },
        { function(s) s.Close.Feathers.Time = { 0.2, 1.5 } end, "Close.Feathers.Time: from the fold's start" },
        { function(s) s.Close.Fold.Time = { 0.27, 0.4 } end, "Close.Fold.Time: at least 0.15 long" },
        { function(s) s.Close.Crest.Time = { 0.27, 0.35 } end, "Close.Crest.Time: at least 0.12 long" },
        { function(s) s.Close.Ascend.Time = { 0.66, 0.85 } end, "Close.Ascend.Time: at least 0.24 long" },
        { function(s) s.Close.Beam.Time = { 0.6, 0.8 } end, "Close.Beam.Time: at least 0.24 long" },
        { function(s) s.Close.Streaks.Life = 0.2 end, "Close.Streaks.Life: at least 0.24 long" },
        { function(s) s.Close.Feathers.Life = { 0.6, 1.2 } end, "Close.Feathers.Life: no longer than its Time" },
        { function(s) s.Close.Motes.Time = { 0.6, 0.8 } end, "Close.Motes.Time: at least 0.24 long" },
      }
      for _, c in ipairs(cases) do
        local s = copy(TEST)
        c[1](s)
        assert.is_true(has(zephyr:Check(s, SKY), "Panel.Zephyr." .. c[2]))
      end
    end)

    it("needs the part each part belongs to, and an ascent for a sheet", function()
      local cases = {
        { function(s) s.Open.Descent = nil end, "Open.Chrome: needs Descent" },
        { function(s) s.Open.Descent = nil end, "Open.Crest: needs Descent" },
        { function(s) s.Open.Chrome = nil end, "Open.Sigils: needs Chrome" },
        { function(s) s.Open.Chrome = nil end, "Open.Ley: needs Chrome" },
        { function(s) s.Close.Sheet = nil end, "Close.Chrome: needs Sheet" },
        { function(s) s.Close.Sheet = nil end, "Close.Crest: needs Sheet" },
        { function(s) s.Close.Sheet = nil end, "Close.Fold: needs Sheet" },
        { function(s) s.Close.Sheet = nil end, "Close.Beam: needs Sheet" },
        { function(s) s.Close.Fold = nil end, "Close.Wings: needs Fold" },
        { function(s) s.Close.Wings = nil end, "Close.Feathers: needs Wings" },
        { function(s) s.Close.Ascend = nil end, "Close.Sheet: needs Ascend" },
        { function(s) s.Close.Sheet = nil end, "Close.Ascend: needs Sheet" },
      }
      for _, c in ipairs(cases) do
        local s = copy(TEST)
        c[1](s)
        assert.is_true(has(zephyr:Check(s, SKY), "Panel.Zephyr." .. c[2]))
      end
    end)

    it("refuses what the runtime cannot run: counts, columns, angles, slices, bands, places, lives, non-finite "
      .. "numbers", function()
      local cases = {
        { function(s) s.Open.Clouds.Rows = 0 end, "Open.Clouds.Rows" },
        { function(s) s.Open.Clouds.Rows = zephyr.MAX_CLOUD_ROWS + 1 end, "Open.Clouds.Rows" },
        { function(s) s.Open.Clouds.Thin = 1.2 end, "Open.Clouds.Thin" },
        { function(s) s.Open.Descent.Columns = 0 end, "Open.Descent.Columns" },
        { function(s) s.Open.Descent.Columns = 2.5 end, "Open.Descent.Columns" },
        { function(s) s.Open.Descent.Drop = -1 end, "Open.Descent.Drop" },
        { function(s) s.Open.Sigils.Size = 0 end, "Open.Sigils.Size" },
        { function(s) s.Open.Sigils.Sweep = 200 end, "Open.Sigils.Sweep" },
        { function(s) s.Open.Sigils.Stagger = -0.1 end, "Open.Sigils.Stagger" },
        { function(s) s.Open.Sigils.Center = { X = "x", Y = 1 } end, "Open.Sigils.Center.X" },
        { function(s) s.Open.Sigils.Center = nil end, "Open.Sigils.Center" },
        { function(s) s.Open.Ley.Width = 0 end, "Open.Ley.Width" },
        { function(s) s.Open.Crest.Size = 0 end, "Open.Crest.Size" },
        { function(s) s.Open.Crest.Small = { Y = "up" } end, "Open.Crest.Small.Y" },
        { function(s) s.Close.Crest.Full.X = 0 / 0 end, "Close.Crest.Full.X" },
        { function(s) s.Open.Crest.Full = nil end, "Open.Crest.Full" },
        { function(s) s.Open.Crest.Glow.Size = 0 end, "Open.Crest.Glow.Size" },
        { function(s) s.Open.Chrome.Slice = { 24, 24, 24 } end, "Open.Chrome.Slice" },
        { function(s) s.Open.Chrome.Slice = { 130, 130, 24, 24 } end, "Open.Chrome.Slice" },
        { function(s) s.Open.Chrome.Small.Top = { Out = 4 } end, "Open.Chrome.Small.Top.Width" },
        { function(s) s.Open.Margin = -1 end, "Open.Margin" },
        { function(s) s.Close.Fold.Columns = 0 end, "Close.Fold.Columns" },
        { function(s) s.Close.Fold.Columns = zephyr.MAX_FOLD + 1 end, "Close.Fold.Columns" },
        { function(s) s.Close.Fold.Angle = 90 end, "Close.Fold.Angle" },
        { function(s) s.Close.Wings.Height = 1.5 end, "Close.Wings.Height" },
        { function(s) s.Close.Ascend.Rise = -1 end, "Close.Ascend.Rise" },
        { function(s) s.Close.Beam.Width = 0 end, "Close.Beam.Width" },
        { function(s) s.Close.Streaks.Count = zephyr.MAX_PAIRS + 1 end, "Close.Streaks.Count" },
        { function(s) s.Close.Feathers.Count = 1.5 end, "Close.Feathers.Count" },
        { function(s) s.Close.Feathers.Sway = 120 end, "Close.Feathers.Sway" },
        { function(s) s.Close.Motes.Count = zephyr.MAX_PAIRS + 1 end, "Close.Motes.Count" },
        { function(s) s.Close.Motes.Rise = -3 end, "Close.Motes.Rise" },
        { function(s) s.Close.Beam.Alpha = 0 / 0 end, "Close.Beam.Alpha" },
        { function(s) s.Close.Streaks.Width = math.huge end, "Close.Streaks.Width" },
        { function(s) s.Close.Ascend.Time = { 0.66, 1 / 0 } end, "Close.Ascend.Time" },
        { function(s) s.Open.Chrome.Studs.Small[2] = nil end, "Open.Chrome.Studs.Small: a list with no holes" },
        { function(s)
          local list = s.Close.Chrome.Studs.Small
          for k = #list + 1, zephyr.MAX_STUDS + 1 do list[k] = copy(list[1]) end
        end, "Close.Chrome.Studs.Small: at most" },
        { function(s) s.Close.Chrome.Studs.Full[1].Point = "MIDDLE" end, "Close.Chrome.Studs.Full.1.Point" },
        { function(s) s.Close.Chrome.Studs.Full[1].Width = nil end, "Close.Chrome.Studs.Full.1.Width" },
        { function(s) s.Open.Chrome.Studs.Small.top = copy(s.Open.Chrome.Studs.Small[1]) end,
          "Open.Chrome.Studs.Small.top: no such part" },
        { function(s) s.Open.Crest.Glow = nil end, "Open.Crest.Glow" },
        { function(s) s.Open.Descent.Alpha = 0.5 end, "Open.Descent.Alpha: 1" },
        { function(s) s.Close.Sheet.Alpha = 0.8 end, "Close.Sheet.Alpha: 1" },
      }
      for _, c in ipairs(cases) do
        local s = copy(TEST)
        c[1](s)
        assert.is_true(has(zephyr:Check(s, SKY), "Panel.Zephyr." .. c[2]), c[2])
      end
    end)

    it("needs what a run needs of each part, and art for every part it draws", function()
      local cases = {
        { function(s) s.Open.Clouds.Texture = nil end, "Open.Clouds.Texture" },
        { function(s) s.Open.Descent.Columns = nil end, "Open.Descent.Columns" },
        { function(s) s.Open.Sigils.Ring = nil end, "Open.Sigils.Ring" },
        { function(s) s.Open.Sigils.Glint = nil end, "Open.Sigils.Glint" },
        { function(s) s.Open.Sigils.Life = nil end, "Open.Sigils.Life" },
        { function(s) s.Open.Ley.Time = nil end, "Open.Ley.Time" },
        { function(s) s.Open.Crest.Spark = nil end, "Open.Crest.Spark" },
        { function(s) s.Close.Wings.Texture = nil end, "Close.Wings.Texture" },
        { function(s) s.Close.Fold.Angle = nil end, "Close.Fold.Angle" },
        { function(s) s.Close.Ascend.Time = nil end, "Close.Ascend.Time" },
        { function(s) s.Close.Sheet.In = nil end, "Close.Sheet.In" },
        { function(s) s.Close.Feathers.Life = nil end, "Close.Feathers.Life" },
      }
      for _, c in ipairs(cases) do
        local s = copy(TEST)
        c[1](s)
        assert.is_true(has(zephyr:Check(s, SKY), "Panel.Zephyr." .. c[2]), c[2])
      end
    end)

    it("names a colour or texture its theme does not have, every one a part names", function()
      local s = copy(TEST)
      s.Open.Clouds.Color = "Neon"
      s.Open.Sigils.Light = "Glare"
      s.Open.Sigils.Ring = "Nothing"
      s.Open.Crest.Spark = "NoSpark"
      s.Close.Crest.Halo = "NoHalo"
      s.Close.Wings.Texture = "NoWing"
      local problems = zephyr:Check(s, SKY)
      assert.is_true(has(problems, "Panel.Zephyr.Open.Clouds.Color: no color named Neon"))
      assert.is_true(has(problems, "Panel.Zephyr.Open.Sigils.Light: no color named Glare"))
      assert.is_true(has(problems, "Panel.Zephyr.Open.Sigils.Ring: no texture named Nothing"))
      assert.is_true(has(problems, "Panel.Zephyr.Open.Crest.Spark: no texture named NoSpark"))
      assert.is_true(has(problems, "Panel.Zephyr.Close.Crest.Halo: no texture named NoHalo"))
      assert.is_true(has(problems, "Panel.Zephyr.Close.Wings.Texture: no texture named NoWing"))
      s = copy(TEST)
      s.Close.Wings.Texture = "Interface\\Some\\wing.png"
      assert.are.same({}, zephyr:Check(s, SKY))
    end)

    it("names a colour or texture as BetterBags resolves it: the theme's own, else its Parent's, else Default's",
      function()
      local s = copy(TEST)
      s.Open.Clouds.Color = "Violet"
      local own = { Palette = { Violet = { 1, 1, 1, 1 } }, Textures = TEXTURES }
      assert.is_false((has(zephyr:Check(s, own), "no color named White")))
      local Default = LibStub("AceAddon-3.0"):GetAddon("BetterBags"):GetModule("SonataNext"):Resolve("Default")
      if Default.Palette.Violet == nil then
        local palette = copy(PALETTE)
        palette.Violet = nil
        assert.is_true(has(zephyr:Check(s, { Palette = palette, Textures = TEXTURES }), "no color named Violet"))
      end
    end)

    it("takes fewer textures than the cost ceiling for any data Check takes, by construction", function()
      assert.is_true(zephyr.OPEN_MOST < 100, tostring(zephyr.OPEN_MOST))
      assert.is_true(zephyr.CLOSE_MOST < 164, tostring(zephyr.CLOSE_MOST))
    end)

    it("lists in its key tables every key the shipped numbers give", function()
      for phase, P in pairs(SHIPPED) do
        local keys = phase == "Open" and zephyr.OPEN_KEYS or zephyr.CLOSE_KEYS
        for k, v in pairs(P) do
          assert.is_true(keys[k] == true, phase .. "." .. k)
          if type(v) == "table" and zephyr.PART_KEYS[phase .. "." .. k] then
            for kk in pairs(v) do
              assert.is_true(zephyr.PART_KEYS[phase .. "." .. k][kk] == true, phase .. "." .. k .. "." .. kk)
            end
          end
        end
      end
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme({ Palette = PALETTE, Textures = TEXTURES, Panel = { Fill = FILL } })
      assert.is_false(zephyr:Opens())
      assert.is_false(zephyr:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.is_true(zephyr:Opens() and zephyr:Closes())
      assert.are.equal(TEST.Open.Reveal[2], zephyr:OpenTime())
      assert.are.equal(TEST.Open.Reveal[2], zephyr:OpenLock())
      assert.are.equal(TEST.Close.Hide, zephyr:CloseTime())
    end)

    it("knows when each phase's last part has gone, for a body given or the largest the screen holds: no run lingers "
      .. "past it", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        for seed = 1, 3 do
          for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 }, { 600, 400, 1 }, { 30, 20, 1 }, { 0, 0, 1 },
            { 4000, 3000, 1 } }) do
            shipped()
            seeded(seed * 31)
            local panel = bodyOn("RIGHT", size[1], size[2], size[3])
            local run = zephyr:Begin(panel, phase)
            local bound = zephyr:ClearTime(phase, panel)
            assert.is_true(run.clear <= bound + 1e-9, string.format("%s %s x %s: lingers %.3f past %.3f", phase,
              size[2], size[1], run.clear, bound))
            if size[1] <= UIParent:GetHeight() and size[2] <= UIParent:GetWidth() then
              assert.is_true(run.clear <= zephyr:ClearTime(phase) + 1e-9, phase .. " no body " .. size[2])
            end
            run:Draw(run.clear)
            for _, t in ipairs(run.taken) do
              assert.is_false(shown(t), phase .. " " .. tostring(t:GetTexture()))
            end
            if size[1] > 0 and size[2] > 0 then
              run:Draw(run.clear - 0.02)
              local any = false
              for _, t in ipairs(run.taken) do
                if shown(t) then any = true end
              end
              assert.is_true(any, phase .. " clear time no tighter than its parts " .. size[2])
            end
            run:Release()
          end
        end
      end
    end)
  end)

  describe("the layer", function()
    it("is over the screen, in the DIALOG strata at level 71, taking no mouse", function()
      local layer = zephyr:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(71, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = zephyr:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.is_false(t:IsShown())
          assert.are.equal(zephyr:Layer(), t:GetParent())
        end
        run:Release()
      end
    end)
  end)

  describe("the descent: through parting clouds, in formation", function()
    it("shows the panel over its Reveal, none before", function()
      local run = zephyr:Begin(panelOn(), "Open")
      local R = TEST.Open.Reveal
      assert.are.equal(0, run:Draw(0))
      assert.are.equal(0, run:Draw(R[1]))
      assert.is_true(near(run:Draw((R[1] + R[2]) / 2), 0.5))
      assert.are.equal(1, run:Draw(R[2]))
      run:Release()
    end)

    it("parts two cloud banks over the body as mirror images, meeting at its middle, the light never mirrored",
      function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = zephyr:Begin(panelOn(side), "Open")
        local C = TEST.Open.Clouds
        assert.is_true(#run.clouds >= 4 and #run.clouds <= 2 * C.Rows and #run.clouds % 2 == 0)
        for _, when in ipairs({ 0.05, 0.2, 0.35, 0.45 }) do
          run:Draw(when)
          for _, c in ipairs(run.clouds) do
            local m = run.clouds[c.twin]
            assert.is_true(c.texture:IsShown() and m.texture:IsShown(), side .. " " .. when)
            local a, b = corners(c.texture), corners(m.texture)
            local l1, r1, b1, t1 = bounds(c.texture)
            local l2, r2, b2, t2 = bounds(m.texture)
            assert.is_true(near(l1 + r2, 2 * 1200, 1e-6) and near(r1 + l2, 2 * 1200, 1e-6), "mirror about the middle")
            assert.is_true(near(b1, b2) and near(t1, t2))
            assert.is_true(near(alpha(c.texture), alpha(m.texture)))
            assert.is_true(#a == 4 and #b == 4)
            -- The bank on the screen's right draws the art of its twin on the left turned over, on both sides; the
            -- left one's art as the row says, the same on both sides.
            local uv, uvm = uvBox(c.texture), uvBox(m.texture)
            assert.is_true(near(uv.lt[1], uvm.rt[1]) and near(uv.rt[1], uvm.lt[1]), side .. " turned over")
            if c.screenLeft then
              assert.are.equal(c.turn == true, uv.lt[1] > uv.rt[1], side .. " the left bank's art")
            end
          end
        end
        -- At first they meet over the body's middle and cover it.
        run:Draw(0.001)
        local lmost, rmost = math.huge, -math.huge
        for _, c in ipairs(run.clouds) do
          local l, r = bounds(c.texture)
          if c.screenLeft then assert.is_true(r >= 1200 - 1e-6, "the left bank past the middle") end
          lmost, rmost = math.min(lmost, l), math.max(rmost, r)
        end
        assert.is_true(lmost <= 1000 and rmost >= 1400)
        run:Release()
      end
    end)

    it("parts the clouds at the same speed on both sides, lit from the start over FADE_TIME, faded evenly by time "
      .. "before their path reaches the room's edge", function()
      local run = zephyr:Begin(panelOn(), "Open")
      local C = TEST.Open.Clouds.Time
      run:Draw(C[1])
      for _, c in ipairs(run.clouds) do assert.is_false(shown(c.texture) and alpha(c.texture) >= 0.35) end
      run:Draw(C[1] + zephyr.FADE_TIME)
      for _, c in ipairs(run.clouds) do assert.is_true(alpha(c.texture) > 0.9 * TEST.Open.Clouds.Alpha) end
      -- The outer edges reach the body grown by Margin exactly as they go.
      local was
      for when = C[1], C[2], 0.01 do
        run:Draw(when)
        local l, r = math.huge, -math.huge
        for _, c in ipairs(run.clouds) do
          if c.texture:IsShown() then
            local a, b = bounds(c.texture)
            l, r = math.min(l, a), math.max(r, b)
          end
        end
        -- (each bank's art whole across: never cut at the body grown by Margin; at its art's aspect, gathering)
        for _, c in ipairs(run.clouds) do
          if c.texture:IsShown() then
            local cl, cr, cb, ct = bounds(c.texture)
            assert.is_true(near((ct - cb) / (cr - cl), 0.5, 1e-6), "a bank at its art's aspect at " .. when)
            local uv = uvBox(c.texture)
            assert.is_true((near(uv.lt[1], 0) or near(uv.lt[1], 1)) and (near(uv.rt[1], 0) or near(uv.rt[1], 1)),
              "a bank's art cut at " .. when)
          end
        end
        if l < math.huge then
          assert.is_true(l >= 1000 - 120 - 1e-6 and r <= 1400 + 120 + 1e-6)
          assert.is_true(near(1200 - l, r - 1200, 1e-6), "the same way on both sides")
          if was then assert.is_true(l <= was + 1e-9, "never back") end
          was = l
        end
      end
      run:Draw(C[2])
      for _, c in ipairs(run.clouds) do assert.is_false(shown(c.texture)) end
      run:Draw(C[2] - 0.02)
      local lmost = math.huge
      for _, c in ipairs(run.clouds) do
        if shown(c.texture) and c.screenLeft then lmost = math.min(lmost, (bounds(c.texture))) end
      end
      assert.is_true(lmost < 1000 - 60, "still parting near its end, out past the body")
      run:Release()
    end)

    it("fades the clouds by the gentler of their two fades where they meet, never their product", function()
      local s = copy(TEST)
      s.Open.Clouds.Time = { 0, 0.2 }
      theme(s)
      local run = zephyr:Begin(panelOn(), "Open")
      local _, a = run:cloudAt(0.09)
      local inA, outA = 0.09 / zephyr.FADE_TIME, 1 - (0.09 - 0.06) / (0.2 - 0.06)
      assert.is_true(inA < 1 and outA < 1)
      assert.is_true(near(a, math.min(inA, outA), 1e-9))
      run:Release()
    end)

    it("lowers the window straight down from above as the body's own lattice, tiled at Tile from the screen's left on "
      .. "both sides, cells sharing their corners, eased, landing exactly with no overshoot", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = zephyr:Begin(panelOn(side), "Open")
        local D = TEST.Open.Descent
        assert.is_true(#run.cells >= D.Columns)
        local rest = {}
        run:Draw(D.Time[2])
        for _, c in ipairs(run.cells) do
          rest[c] = corners(c.texture)
          local uv = { c.texture:GetTexCoord() }
          for k = 1, 4 do
            assert.is_true(near(uv[2 * k - 1], (rest[c][k][1] - L) / 200, 1e-6), side .. " u")
            assert.is_true(near(uv[2 * k], (T - rest[c][k][2]) / 200, 1e-6), side .. " v")
          end
        end
        -- Neighbours share corners: every vertex of the lattice is one place.
        local seen = {}
        for _, c in ipairs(run.cells) do
          for k = 1, 4 do
            local p = rest[c][k]
            local key = string.format("%.3f,%.3f", p[1], p[2])
            seen[key] = (seen[key] or 0) + 1
          end
        end
        for key, n in pairs(seen) do assert.is_true(n == 1 or n == 2 or n == 4, key) end
        local l, r, b, tp = math.huge, -math.huge, math.huge, -math.huge
        for _, c in ipairs(run.cells) do
          local a1, a2, a3, a4 = bounds(c.texture)
          l, r, b, tp = math.min(l, a1), math.max(r, a2), math.min(b, a3), math.max(tp, a4)
        end
        assert.is_true(near(l, 1000) and near(r, 1400) and near(b, 300) and near(tp, 900))
        local last = math.huge
        for when = D.Time[1], D.Time[2], 0.005 do
          run:Draw(when)
          local dy
          for _, c in ipairs(run.cells) do
            if c.texture:IsShown() then
              local p = corners(c.texture)
              for k = 1, 4 do
                assert.is_true(near(p[k][1], rest[c][k][1], 1e-6), "straight down")
                local d = p[k][2] - rest[c][k][2]
                dy = dy or d
                assert.is_true(near(d, dy, 1e-6), "all together")
              end
            end
          end
          if dy then
            assert.is_true(dy >= -1e-9, "no overshoot")
            assert.is_true(dy <= last + 1e-9, "down only")
            last = dy
          end
        end
        assert.is_true(near(run:descentAt(D.Time[2]), 0, 1e-12))
        run:Release()
      end
    end)

    it("lowers it from Drop above, fading in by time; a full bag, with no room above, a short Drop cut by the screen",
      function()
      local run = zephyr:Begin(panelOn(), "Open")
      local D = TEST.Open.Descent
      assert.is_true(near(run:descentAt(D.Time[1]), D.Drop, 1e-6))
      local _, a0 = run:descentAt(D.Time[1])
      assert.are.equal(0, a0)
      local _, a1 = run:descentAt(D.Time[1] + zephyr.FADE_TIME / 2)
      assert.is_true(a1 > 0 and a1 < 1)
      run:Release()
      shipped()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        run = zephyr:Begin(full(side), "Open")
        assert.is_true(near(run:descentAt(SHIPPED.Open.Descent.Time[1]), SHIPPED.Open.Descent.Short, 1e-6), side)
        run:Release()
      end
      -- A small bag whose room's top is Margin above it: never cut there.
      local s = copy(SHIPPED)
      s.Open.Descent.Drop = 300
      theme(s)
      run = zephyr:Begin(bodyOn("RIGHT", 300, 216, 1, true, 600, 700), "Open")
      local R = run.frameRect
      local top = R.t + run:descentAt(SHIPPED.Open.Descent.Time[1])
      assert.is_true(top <= run.yt + 1e-6 and top > R.t + 50, "as far as the room's top, no further")
      run:Release()
    end)

    it("frames the window where the rest chrome lies, descending with it", function()
      local run = zephyr:Begin(panelOn("RIGHT", 1, nil, true), "Open")
      local D = TEST.Open.Descent
      run:Draw(D.Time[2])
      local l, r, b, tp = math.huge, -math.huge, math.huge, -math.huge
      for _, q in ipairs(run.frame.pieces) do
        if q.texture:IsShown() then
          local a1, a2, a3, a4 = bounds(q.texture)
          l, r, b, tp = math.min(l, a1), math.max(r, a2), math.min(b, a3), math.max(tp, a4)
        end
      end
      assert.is_true(near(l, 984) and near(r, 1416) and near(b, 284) and near(tp, 916))
      local mid = (D.Time[1] + D.Time[2]) / 2
      run:Draw(mid)
      local dy = run:descentAt(mid)
      assert.is_true(dy > 1)
      tp = -math.huge
      for _, q in ipairs(run.frame.pieces) do
        if q.texture:IsShown() then tp = math.max(tp, select(4, bounds(q.texture))) end
      end
      assert.is_true(near(tp, 916 + dy, 1e-6))
      run:Release()
    end)

    it("draws the frame's rest pieces where the rest ornaments put them, descending with the window, flipped on the "
      .. "left unless they say Mirror false", function()
      local s = copy(TEST)
      s.Open.Chrome.Studs.Small[1].Mirror = false
      s.Open.Chrome.Studs.Full[2].Mirror = false
      theme(s)
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, small in ipairs({ true, false }) do
          local run = zephyr:Begin(panelOn(side, 1, nil, small), "Open")
          local list = small and s.Open.Chrome.Studs.Small or s.Open.Chrome.Studs.Full
          assert.are.equal(#list, #run.studs)
          run:Draw(TEST.Open.Descent.Time[2])
          for i, p in ipairs(list) do
            local t = run.studs[i].texture
            local l, r, b, tp = bounds(t)
            local inner = p.Point:find("INNER") ~= nil
            local wl = inner and 1000 + p.X or 1400 - p.X - p.Width
            if side == "LEFT" then wl = 2400 - wl - p.Width end
            local wb = p.Point:find("TOP") == 1 and 900 - p.Y - p.Height or 300 - p.Y
            assert.is_true(near(l, wl) and near(r, wl + p.Width) and near(b, wb) and near(tp, wb + p.Height),
              side .. " " .. i)
            local uv = uvBox(t)
            local flipped = uv.lt[1] > uv.rt[1]
            assert.are.equal(side == "LEFT" and p.Mirror ~= false, flipped, side .. " " .. i)
          end
          local mid = (TEST.Open.Descent.Time[1] + TEST.Open.Descent.Time[2]) / 2
          run:Draw(mid)
          local dy = run:descentAt(mid)
          for i, p in ipairs(list) do
            local _, _, b = bounds(run.studs[i].texture)
            local wb = p.Point:find("TOP") == 1 and 900 - p.Y - p.Height or 300 - p.Y
            assert.is_true(near(b, wb + dy, 1e-6))
          end
          run:Release()
        end
      end
    end)

    it("places the rest pieces, the sigils and the crest at the panel's scale; each size's studs its own, else the "
      .. "other's", function()
      local sc = 0.7
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = zephyr:Begin(panelOn(side, sc, nil, true), "Open")
        run:Draw(0.8)
        local w = 400 * sc
        for i, p in ipairs(TEST.Open.Chrome.Studs.Small) do
          local l, r, b, tp = bounds(run.studs[i].texture)
          local inner = p.Point:find("INNER") ~= nil
          local wl = inner and 1000 + p.X * sc or 1000 + w - (p.X + p.Width) * sc
          if side == "LEFT" then wl = 2 * (1000 + w / 2) - wl - p.Width * sc end
          local wb = p.Point:find("TOP") == 1 and 900 - (p.Y + p.Height) * sc or 900 - 600 * sc - p.Y * sc
          assert.is_true(near(l, wl) and near(r - l, p.Width * sc) and near(b, wb) and near(tp - b, p.Height * sc),
            side .. " stud " .. i)
        end
        for _, sg in ipairs(run.sigils) do
          local l, r = bounds(sg.texture)
          assert.is_true(near(r - l, TEST.Open.Sigils.Size * sc), "sigil size")
        end
        local l, r, b = bounds(run.crest.texture)
        local mid = side == "RIGHT" and 1000 + 64 * sc or 1000 + w - 64 * sc
        assert.is_true(near((l + r) / 2, mid) and near(r - l, 96 * sc) and near(b, 900 + 6 * sc), side .. " crest")
        run:Release()
      end
      local s = copy(TEST)
      s.Open.Chrome.Studs.Small = nil
      theme(s)
      local run = zephyr:Begin(panelOn("RIGHT", 1, nil, true), "Open")
      assert.are.equal(#s.Open.Chrome.Studs.Full, #run.studs)
      run:Release()
      s = copy(TEST)
      s.Open.Chrome.Studs.Full = nil
      theme(s)
      run = zephyr:Begin(panelOn("RIGHT", 1, nil, false), "Open")
      assert.are.equal(#s.Open.Chrome.Studs.Small, #run.studs)
      run:Release()
    end)

    it("lands the sigils as the rest corner sigils draw them: never turned over on a panel on the left when they say "
      .. "Mirror false", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = zephyr:Begin(panelOn(side, 1, nil, true), "Open")
        for _, sg in ipairs(run.sigils) do
          run:Draw(sg.land)
          local uv = uvBox(sg.texture)
          assert.is_true(uv.lt[1] < uv.rt[1], side)
        end
        run:Release()
      end
      local s = copy(TEST)
      s.Open.Sigils.Mirror = nil
      theme(s)
      local run = zephyr:Begin(panelOn("LEFT", 1, nil, true), "Open")
      run:Draw(run.sigils[1].land)
      local uv = uvBox(run.sigils[1].texture)
      assert.is_true(uv.lt[1] > uv.rt[1], "turned over with the frame")
      run:Release()
    end)

    it("turns the sigils' art over at the right and bottom corners when FlipX and FlipY say", function()
      local s = copy(TEST)
      s.Open.Sigils.FlipX, s.Open.Sigils.FlipY = true, true
      theme(s)
      local run = zephyr:Begin(panelOn("RIGHT", 1, nil, true), "Open")
      for _, sg in ipairs(run.sigils) do
        run:Draw(sg.land)
        local uv = uvBox(sg.texture)
        assert.are.equal(sg.side > 0, uv.lt[1] > uv.rt[1], sg.corner)
        assert.are.equal(not sg.top, uv.lt[2] > uv.lb[2], sg.corner)
      end
      run:Release()
    end)

    it("flies four sigils in a mirrored formation along true arcs, the top pair first, landing exactly on the rest "
      .. "frame's corner medallions", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = zephyr:Begin(panelOn(side, 1, nil, true), "Open")
        local S = TEST.Open.Sigils
        assert.are.equal(4, #run.sigils)
        -- The medallion's middle as window.png's corner slice puts it: X and Y pixels of the 24 in, on a band 24 wide
        -- whose outer edge is 16 past the body.
        local fx, fy = S.Center.X / 24 * 24, S.Center.Y / 24 * 24
        local want = { { 984 + fx, 916 - fy }, { 1416 - fx, 916 - fy }, { 984 + fx, 284 + fy }, { 1416 - fx, 284 + fy } }
        for _, sg in ipairs(run.sigils) do
          run:Draw(sg.land)
          local x, y = middle(sg.texture)
          local l, r = bounds(sg.texture)
          assert.is_true(near(r - l, S.Size, 1e-6))
          local hit = false
          for _, w in ipairs(want) do
            if near(x, w[1], 1e-6) and near(y, w[2], 1e-6) then hit = true end
          end
          assert.is_true(hit, string.format("%s landed at %.2f %.2f", side, x, y))
        end
        -- In step: each one's twin across the middle at the same place mirrored at every moment; the top pair lands
        -- first.
        for _, sg in ipairs(run.sigils) do
          local tw = run.sigils[sg.twin]
          assert.are.equal(sg.land, tw.land)
          for when = sg.from, sg.land, 0.02 do
            run:Draw(when)
            local x1, y1 = middle(sg.texture)
            local x2, y2 = middle(tw.texture)
            assert.is_true(near(x1 + x2, 2400, 1e-6) and near(y1, y2, 1e-6))
            assert.is_true(near(alpha(sg.texture), alpha(tw.texture)))
          end
          if sg.top then
            assert.is_true(sg.land < run.sigils[sg.below].land)
          end
        end
        -- On a true arc: every drawn middle the same distance from the arc's centre.
        for _, sg in ipairs(run.sigils) do
          for when = sg.from, sg.land, 0.01 do
            run:Draw(when)
            local x, y = middle(sg.texture)
            local cx = run:screenX(sg.arc.cx)
            assert.is_true(near(math.sqrt((x - cx) ^ 2 + (y - sg.arc.cy) ^ 2), sg.arc.r, 1e-6), "on its arc")
          end
          assert.is_true(sg.arc.r > 0 and sg.arc.r < math.huge)
        end
        run:Release()
      end
    end)

    it("keeps the formation a mirror image where one side has less room than the other", function()
      shipped()
      -- (30 from the screen's right edge: the outer side's room is 30, the inner side's Margin)
      local run = zephyr:Begin(bodyOn("RIGHT", 300, 216, 1, true, SW - 30 - 216, 700), "Open")
      local axis = SW - 30 - 108
      assert.are.equal(4, #run.sigils)
      for _, sg in ipairs(run.sigils) do
        local tw = run.sigils[sg.twin]
        for when = sg.from, sg.land, 0.02 do
          local x1, y1 = run:sigilAt(sg, when)
          local x2, y2 = run:sigilAt(tw, when)
          assert.is_true(near(x1 + x2, 2 * axis, 1e-6) and near(y1, y2, 1e-6), "mirror images at " .. when)
        end
      end
      run:Release()
    end)

    it("never shows a rest piece the screen leaves nothing of at rest, though the window comes down past it", function()
      local s = copy(SHIPPED)
      -- (a bottom band wholly under a full bag's bottom: the screen's)
      s.Open.Chrome.Full.Bottom = { Out = 30, Width = 12 }
      theme(s)
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = zephyr:Begin(full(side), "Open")
        local off = 0
        for _, q in ipairs(run.frame.pieces) do if q.off then off = off + 1 end end
        assert.is_true(off >= 3, side .. " " .. off)
        for when = 0, run.clear, 0.01 do
          run:Draw(when)
          for _, q in ipairs(run.frame.pieces) do
            -- (the pieces the screen leaves nothing of at rest: the bottom band's)
            assert.is_false(q.off == true and q.texture:IsShown(), side .. " a band under the screen at " .. when)
          end
          for _, st in ipairs(run.studs) do
            if st.texture:IsShown() then
              assert.is_true(st.b + 1e-6 >= 0 or st.t > 1e-6, side .. " a stud under the screen at " .. when)
            end
          end
        end
        run:Release()
      end
    end)

    it("lands sigils only at corners with a band: a full bag's two at its inner corners, cut by the screen with their "
      .. "art", function()
      shipped()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = zephyr:Begin(full(side), "Open")
        assert.are.equal(2, #run.sigils)
        for _, sg in ipairs(run.sigils) do
          run:Draw(sg.land)
          local x = middle(sg.texture)
          if side == "RIGHT" then
            assert.is_true(x < SW - 458 + 1, "the inner side")
          else
            assert.is_true(x > 457, "the inner side")
          end
          within(sg.texture, 0, SW, 0, SH, side)
        end
        run:Release()
      end
    end)

    it("turns a glint where it fits in the room, its art the right way round where it cannot", function()
      shipped()
      local run = zephyr:Begin(bodyOn("RIGHT", 300, 216, 1, true, 600, 700), "Open")
      local sg = run.sigils[1]
      run:Draw(sg.land + 0.1)
      local c = corners(sg.glint)
      assert.is_false(near(c[1][1], c[2][1], 1e-6), "turned")
      run:Release()
      run = zephyr:Begin(full("RIGHT"), "Open")
      for _, g in ipairs(run.sigils) do
        run:Draw(g.land + 0.1)
        local uv = uvBox(g.glint)
        assert.is_true(uv.lt[1] < uv.rt[1] and uv.lt[2] < uv.lb[2], "upright, as drawn")
      end
      run:Release()
    end)

    it("turns a glint only where all its turning corners stay in the room: a bag 25 from the screen's edge", function()
      shipped()
      -- (the outer medallions 4 past the body, the screen's edge 25 beyond them: a glint of half 22.4 turns 31.7 out)
      local run = zephyr:Begin(bodyOn("RIGHT", 300, 216, 1, true, SW - 29 - 216, 700), "Open")
      for when = 0.4, run.clear, 0.01 do
        run:Draw(when)
        for _, sg in ipairs(run.sigils) do
          if sg.glint:IsShown() then within(sg.glint, 0, SW, 0, SH, "glint at " .. when) end
        end
      end
      run:Release()
    end)

    it("centres a full bag's ring and glint on its sigil where the screen cuts them, on both sides", function()
      shipped()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = zephyr:Begin(full(side), "Open")
        for _, sg in ipairs(run.sigils) do
          run:Draw(sg.land + 0.1)
          local rx, ry = artMiddle(sg.ring)
          local gx, gy = artMiddle(sg.glint)
          local sx, sy = run:screenX(sg.arc.px), sg.arc.py
          assert.is_true(near(gx, rx, 1e-6) and near(gy, ry, 1e-6), side .. " " .. sg.corner .. " the glint on the ring")
          assert.is_true(math.abs(rx - sx) <= 4 + 1e-6 and math.abs(ry - sy) <= 4 + 1e-6, side .. " the ring on its sigil")
        end
        run:Release()
      end
    end)

    it("locks each sigil with a ring flash and a glint at its landing, never before, both fading by time", function()
      local run = zephyr:Begin(panelOn("RIGHT", 1, nil, true), "Open")
      for _, sg in ipairs(run.sigils) do
        run:Draw(sg.land - 0.01)
        assert.is_false(shown(sg.ring))
        assert.is_false(shown(sg.glint))
        run:Draw(sg.land + zephyr.FADE_TIME / 2)
        assert.is_true(shown(sg.ring) and shown(sg.glint))
        local x, y = middle(sg.texture)
        local rx, ry = middle(sg.ring)
        assert.is_true(near(x, rx, 1e-6) and near(y, ry, 1e-6), "the ring round its sigil")
        run:Draw(sg.land + TEST.Open.Sigils.Life)
        assert.is_false(shown(sg.ring))
        assert.is_false(shown(sg.glint))
      end
      run:Release()
    end)

    it("traces a violet ley line round the frame from the top middle down both sides, symmetric, by time", function()
      local run = zephyr:Begin(panelOn("RIGHT", 1, nil, true), "Open")
      local Ly = TEST.Open.Ley
      assert.is_true(#run.ley > 0)
      local early = Ly.Time[1] + 0.3 * (Ly.Time[2] - Ly.Time[1])
      run:Draw(early)
      local topLit, bottomLit = 0, 0
      for _, p in ipairs(run.ley) do
        local tw = run.ley[p.twin]
        if shown(p.texture) then
          local _, _, b, tp = bounds(p.texture)
          if b > 700 then topLit = topLit + 1 end
          if tp < 400 then bottomLit = bottomLit + 1 end
        end
        assert.are.equal(shown(p.texture), shown(tw.texture))
        if shown(p.texture) then
          local l1, r1, b1, t1 = bounds(p.texture)
          local l2, r2, b2, t2 = bounds(tw.texture)
          assert.is_true(near(l1 + r2, 2400, 1e-6) and near(r1 + l2, 2400, 1e-6) and near(b1, b2) and near(t1, t2))
          assert.is_true(near(alpha(p.texture), alpha(tw.texture)))
        end
      end
      assert.is_true(topLit > 0 and bottomLit == 0, "from the top down")
      -- Each piece lit from its end nearer the start of the path (its s0 end), never the other way round.
      local any = 0
      for _, p in ipairs(run.ley) do
        if shown(p.texture) then
          local c, a = corners(p.texture), slotAlpha(p.texture)
          local function near0(k)
            local d0 = math.abs(c[k][1] - run:screenX(p.x0)) + math.abs(c[k][2] - p.y0)
            local d1 = math.abs(c[k][1] - run:screenX(p.x1)) + math.abs(c[k][2] - p.y1)
            return d0 < d1
          end
          local first, last = 0, 1
          for k = 1, 4 do
            if near0(k) then first = math.max(first, a[k]) else last = math.min(last, a[k]) end
          end
          assert.is_true(first >= last - 1e-9, "lit from its start")
          if first > last + 1e-3 then any = any + 1 end
        end
      end
      assert.is_true(any > 0)
      run:Draw(Ly.Time[2])
      for _, p in ipairs(run.ley) do assert.is_false(shown(p.texture)) end
      run:Release()
      -- A ley line still lit into Away goes with the window.
      local s = copy(TEST)
      s.Open.Ley.Time = { 0.4, s.Open.Away[2] }
      theme(s)
      run = zephyr:Begin(panelOn("RIGHT", 1, nil, true), "Open")
      local A = s.Open.Away
      local when = A[1] + 0.03
      run:Draw(when)
      local lit = 0
      for _, p in ipairs(run.ley) do
        if shown(p.texture) then
          lit = lit + 1
          assert.is_true(alpha(p.texture) <= (1 - (when - A[1]) / (A[2] - A[1])) * s.Open.Ley.Alpha + 1e-6, "under Away")
        end
      end
      assert.is_true(lit > 0)
      run:Release()
    end)

    it("settles the crest from above into its rest place exactly, small and full, at any width, on either side, its "
      .. "crystal flashing once it has landed", function()
      shipped()
      local C = SHIPPED.Open.Crest
      for _, case in ipairs({ { 216, 300, true }, { 300, 400, true }, { 458, 1000, false } }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          local w, h, small = case[1], case[2], case[3]
          local run = zephyr:Begin(bodyOn(side, h, w, 1, small, 600, 900), "Open")
          local place = small and C.Small or C.Full
          run:Draw(C.Time[2])
          local K = run.crest
          local l, r, b, tp = bounds(K.texture)
          local mid = side == "RIGHT" and 600 + place.X or 600 + w - place.X
          assert.is_true(near((l + r) / 2, mid, 1e-6), side .. " " .. w)
          assert.is_true(near(r - l, C.Size, 1e-6) and near(b, 900 + place.Y, 1e-6) and near(tp - b, C.Size, 1e-6))
          -- Flipped on the left as the rest crest is.
          local uv = uvBox(K.texture)
          if side == "RIGHT" then assert.is_true(uv.lt[1] < uv.rt[1]) else assert.is_true(uv.lt[1] > uv.rt[1]) end
          -- No jump at the hand-off: the same place through Away.
          run:Draw(SHIPPED.Open.Away[1] + 0.05)
          local l2, r2, b2 = bounds(K.texture)
          assert.is_true(near(l, l2) and near(r, r2) and near(b, b2))
          -- From above, never below.
          run:Draw((C.Time[1] + C.Time[2]) / 2)
          if K.texture:IsShown() then
            local _, _, b3 = bounds(K.texture)
            assert.is_true(b3 >= b - 1e-6)
          end
          -- Its glow in its own colour (the rest glow's), flipped with it.
          local r1, g1, b1 = K.halo:GetVertexColor()
          local want = PALETTE[C.Glow.Color or C.Light]
          assert.is_true(near(r1, want[1]) and near(g1, want[2]) and near(b1, want[3]), "the glow's colour")
          local huv = uvBox(K.halo)
          assert.are.equal(side == "LEFT", huv.lt[1] > huv.rt[1], "the glow flipped with the crest")
          run:Draw(C.Time[2] - 0.01)
          assert.is_false(shown(K.spark))
          run:Draw(C.Time[2] + zephyr.FADE_TIME)
          assert.is_true(shown(K.spark))
          run:Release()
        end
      end
    end)

    it("keeps the frame's art and the crest's unflipped on the left when they say Mirror false", function()
      local s = copy(TEST)
      s.Open.Chrome.Mirror, s.Open.Crest.Mirror = false, false
      s.Close.Chrome.Mirror, s.Close.Crest.Mirror = false, false
      theme(s)
      for _, phase in ipairs({ "Open", "Close" }) do
        for _, mirror in ipairs({ true, false }) do
          local spec = copy(s)
          if mirror then
            spec.Open.Chrome.Mirror, spec.Open.Crest.Mirror, spec.Close.Chrome.Mirror, spec.Close.Crest.Mirror = nil, nil,
              nil, nil
          end
          theme(spec)
          local run = zephyr:Begin(panelOn("LEFT", 1, nil, true), phase)
          run:Draw(phase == "Open" and 0.8 or TEST.Close.Sheet.In[2])
          -- The frame's top left corner piece on the screen: its art's top left corner, or the top right's turned over.
          local corner = run.frame.pieces[1].texture
          local uv = uvBox(corner)
          assert.are.equal(mirror, uv.lt[1] > uv.rt[1], phase .. " frame " .. tostring(mirror))
          local K = run.crest
          local t = phase == "Open" and K.texture or K.pieces[1].texture
          if not t:IsShown() then t = K.pieces[2].texture end
          local cuv = uvBox(t)
          assert.are.equal(mirror, cuv.lt[1] > cuv.rt[1], phase .. " crest " .. tostring(mirror))
          run:Release()
        end
      end
    end)

    -- The rest crest's own lights (themes/next/HighOrderSkyborne.lua's crest(): the glow pulsing 0.25 to 0.6, the
    -- crystal's glint 0.05 to 0.7) come in with the panel over Reveal: where the crest stands over the world, the
    -- engine's lights go as they come, the two together never more than the larger of either alone.
    it("flashes the crystal where the crest's art has it, its art turned over on the left", function()
      local s = copy(TEST)
      s.Open.Crest.Crystal = { X = 0.3, Y = 80 / 96 }
      theme(s)
      local at = {}
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = zephyr:Begin(panelOn(side, 1, nil, true), "Open")
        run:Draw(s.Open.Crest.Time[2] + zephyr.FADE_TIME)
        at[side] = { middle(run.crest.spark) }
        run:Release()
      end
      assert.is_true(near(at.RIGHT[1], 1000 + 64 + (0.3 - 0.5) * 96, 1e-6))
      assert.is_true(near(at.LEFT[1], 2400 - at.RIGHT[1], 1e-6) and near(at.LEFT[2], at.RIGHT[2], 1e-6))
    end)

    it("keeps a full bag's crest glow over its window through Reveal: the window hides the panel's own", function()
      local s = shipped()
      local run = zephyr:Begin(full("RIGHT"), "Open")
      local R = s.Open.Reveal
      run:Draw((R[1] + R[2]) / 2)
      assert.is_true(near(alpha(run.crest.halo), s.Open.Crest.Glow.Alpha, 1e-6))
      run:Release()
    end)

    it("flashes a small bag's crystal to its full strength before the panel comes in under it", function()
      local s = shipped()
      local run = zephyr:Begin(panelOn("RIGHT", 1, nil, true), "Open")
      local most, at = 0, 0
      for when = s.Open.Crest.Time[2], s.Open.Reveal[2], 0.005 do
        run:Draw(when)
        local a = run.crest.spark:IsShown() and alpha(run.crest.spark) or 0
        if a > most then most, at = a, when end
      end
      assert.is_true(near(most, run.crest.sparkColor[4], 1e-6), "its full: " .. most)
      assert.is_true(at <= s.Open.Reveal[1] + 1e-9, "before Reveal: " .. at)
      run:Release()
    end)

    it("keeps the crystal's flash on the crystal where the screen cuts it: upright, cut with its art, or not at all",
      function()
      local s = shipped()
      local C = s.Open.Crest
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, top in ipairs({ SH, SH - 90 }) do
          local run = zephyr:Begin(bodyOn(side, 300, 216, 1, true, 600, top), "Open")
          local cx = side == "RIGHT" and 600 + C.Small.X or 600 + 216 - C.Small.X
          local cy = top + C.Small.Y + C.Crystal.Y * C.Size
          local seen = false
          for when = C.Time[2], C.Time[2] + zephyr.SPARK_LIFE, 0.01 do
            run:Draw(when)
            if run.crest.spark:IsShown() then
              seen = true
              local x, y = artMiddle(run.crest.spark)
              assert.is_true(near(x, cx, 1e-6) and near(y, cy, 1e-6), side .. " on the crystal at " .. when)
            end
          end
          assert.are.equal(top ~= SH, seen, side .. " " .. top)
          run:Release()
        end
      end
    end)

    it("hands a small bag's crest lights over to the rest ones through Reveal and Away, never adding up", function()
      local s = shipped()
      local C = s.Open.Crest
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = zephyr:Begin(panelOn(side, 1, nil, true), "Open")
        local K = run.crest
        local function lit(t) return t:IsShown() and alpha(t) or 0 end
        -- (the crystal's own flash at its full is the most its light may be: the larger of it and the rest glint's)
        local spark0 = K.sparkColor[4]
        for when = s.Open.Reveal[1], s.Open.Away[2], 0.01 do
          local panel = run:Draw(when)
          local halo = lit(K.halo)
          assert.is_true(halo + 0.6 * panel <= math.max(0.6, C.Glow.Alpha) + 1e-6, side .. " the glow at " .. when)
          assert.is_true(lit(K.spark) + 0.7 * panel <= math.max(0.7, spark0) + 1e-6, side .. " the spark at " .. when)
        end
        run:Release()
      end
    end)

    it("fades the window, its frame, the sigils and the crest over Away, the panel's own in their place", function()
      local run = zephyr:Begin(panelOn(), "Open")
      local A = TEST.Open.Away
      run:Draw(A[1])
      local any = 0
      for _, t in ipairs(run.taken) do if shown(t) then any = any + 1 end end
      assert.is_true(any > 10)
      run:Draw((A[1] + A[2]) / 2)
      for _, c in ipairs(run.cells) do assert.is_true(near(alpha(c.texture), 0.5, 1e-6)) end
      run:Draw(A[2])
      for _, c in ipairs(run.cells) do assert.is_false(shown(c.texture)) end
      for _, q in ipairs(run.frame.pieces) do assert.is_false(shown(q.texture)) end
      for _, sg in ipairs(run.sigils) do assert.is_false(shown(sg.texture)) end
      assert.is_false(shown(run.crest.texture))
      run:Release()
    end)

    it("draws the mirror image on a panel on the left of the screen", function()
      local right = zephyr:Begin(panelOn("RIGHT"), "Open")
      local left = zephyr:Begin(panelOn("LEFT"), "Open")
      for _, when in ipairs({ 0.2, 0.5, 0.65 }) do
        right:Draw(when)
        left:Draw(when)
        for i, c in ipairs(right.cells) do
          local a, b = corners(c.texture), corners(left.cells[i].texture)
          local l1, r1, b1, t1 = bounds(c.texture)
          local l2, r2, b2, t2 = bounds(left.cells[i].texture)
          assert.is_true(near(l1 + r2, 2400) and near(r1 + l2, 2400) and near(b1, b2) and near(t1, t2))
          assert.is_true(#a == #b)
        end
        for i, sg in ipairs(right.sigils) do
          assert.are.equal(sg.texture:IsShown(), left.sigils[i].texture:IsShown())
          if sg.texture:IsShown() then
            local x1, y1 = middle(sg.texture)
            local x2, y2 = middle(left.sigils[i].texture)
            assert.is_true(near(x1 + x2, 2400, 1e-6) and near(y1, y2, 1e-6))
          end
        end
      end
      right:Release()
      left:Release()
    end)
  end)

  describe("the ascension: folding into wings, rising in a column of light and wind", function()
    it("fades the panel over Vanish and hides it at Hide; its first frame is the panel at rest", function()
      local run = zephyr:Begin(panelOn(), "Close")
      local C = TEST.Close
      assert.are.equal(1, run:Draw(0))
      assert.are.equal(1, run:Draw(C.Vanish[1]))
      assert.is_true(near(run:Draw((C.Vanish[1] + C.Vanish[2]) / 2), 0.5))
      assert.are.equal(0, run:Draw(C.Hide))
      run:Draw(0)
      for _, t in ipairs(run.taken) do assert.is_false(shown(t)) end
      run:Release()
    end)

    it("lays the body's art over the panel over In, tiled at Tile as the fill, with its frame and its crest where they "
      .. "rest", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = zephyr:Begin(panelOn(side, 1, nil, true), "Close")
        local C = TEST.Close
        run:Draw(C.Sheet.In[2])
        local l, r, b, tp = math.huge, -math.huge, math.huge, -math.huge
        for _, c in ipairs(run.cells) do
          assert.is_true(near(alpha(c.texture), 1, 1e-9))
          local cc, uv = corners(c.texture), { c.texture:GetTexCoord() }
          for k = 1, 4 do
            assert.is_true(near(uv[2 * k - 1], (cc[k][1] - L) / 200, 1e-6) and near(uv[2 * k], (T - cc[k][2]) / 200,
              1e-6))
          end
          local a1, a2, a3, a4 = bounds(c.texture)
          l, r, b, tp = math.min(l, a1), math.max(r, a2), math.min(b, a3), math.max(tp, a4)
        end
        assert.is_true(near(l, 1000) and near(r, 1400) and near(b, 300) and near(tp, 900))
        l, r, b, tp = math.huge, -math.huge, math.huge, -math.huge
        for _, q in ipairs(run.frame.pieces) do
          if q.texture:IsShown() then
            local a1, a2, a3, a4 = bounds(q.texture)
            l, r, b, tp = math.min(l, a1), math.max(r, a2), math.min(b, a3), math.max(tp, a4)
          end
        end
        assert.is_true(near(l, 984) and near(r, 1416) and near(b, 284) and near(tp, 916))
        local cl, cr, cb = math.huge, -math.huge, math.huge
        for _, p in ipairs(run.crest.pieces) do
          if p.texture:IsShown() then
            local a1, a2, a3 = bounds(p.texture)
            cl, cr, cb = math.min(cl, a1), math.max(cr, a2), math.min(cb, a3)
          end
        end
        local mid = side == "RIGHT" and 1000 + 64 or 1400 - 64
        assert.is_true(near((cl + cr) / 2, mid, 1e-6) and near(cb, 906, 1e-6), side)
        -- Its glow in its own colour, flipped with the crest as the rest glow is.
        run:Draw(TEST.Close.Vanish[2])
        local want = PALETTE[TEST.Close.Crest.Glow.Color]
        local g = run.crest.halo[1].texture._gradient
        assert.is_true(near(g.min.r, want[1]) and near(g.min.g, want[2]) and near(g.min.b, want[3]), "the glow's colour")
        for _, h in ipairs(run.crest.halo) do
          if h.texture:IsShown() then
            local huv = uvBox(h.texture)
            assert.are.equal(side == "LEFT", huv.lt[1] > huv.rt[1], side .. " the glow flipped")
          end
        end
        run:Release()
      end
    end)

    it("carries the frame's rest pieces, the corner sigils among them, on the sheet where they rest, folding with it",
      function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = zephyr:Begin(panelOn(side, 1, nil, true), "Close")
        local list = TEST.Close.Chrome.Studs.Small
        run:Draw(TEST.Close.Sheet.In[2])
        local boxes = {}
        for _, p in ipairs(run.studs) do
          if p.texture:IsShown() then
            local l, r, b, tp = bounds(p.texture)
            table.insert(boxes, { l, r, b, tp })
          end
        end
        for i, p in ipairs(list) do
          local inner = p.Point:find("INNER") ~= nil
          local wl = inner and 1000 + p.X or 1400 - p.X - p.Width
          if side == "LEFT" then wl = 2400 - wl - p.Width end
          local wb = p.Point:find("TOP") == 1 and 900 - p.Y - p.Height or 300 - p.Y
          local found = false
          for _, bx in ipairs(boxes) do
            if near(bx[1], wl) and near(bx[2], wl + p.Width) and near(bx[3], wb) and near(bx[4], wb + p.Height) then
              found = true
            end
          end
          assert.is_true(found, side .. " " .. i)
        end
        -- Folding with the sheet: nearer the middle as the halves turn.
        run:Draw(TEST.Close.Fold.Time[2])
        for _, p in ipairs(run.studs) do
          if p.texture:IsShown() then
            local l, r = bounds(p.texture)
            assert.is_true(l >= 1000 and r <= 1400)
          end
        end
        run:Release()
      end
    end)

    it("moves nothing before Vanish's end: the panel is gone before the fold starts", function()
      local run = zephyr:Begin(panelOn("RIGHT", 1, nil, true), "Close")
      -- (from just after Vanish's start: a small bag's crest glow takes the panel's place as it vanishes)
      local from = TEST.Close.Vanish[1] + 0.02
      run:Draw(from)
      local rest = {}
      for _, t in ipairs(run.taken) do if t:IsShown() then rest[t] = corners(t) end end
      for when = from, TEST.Close.Vanish[2], 0.01 do
        run:Draw(when)
        for _, t in ipairs(run.taken) do
          if t:IsShown() then
            assert.is_not_nil(rest[t], "nothing new before Vanish's end: " .. tostring(t:GetTexture()))
            local c = corners(t)
            for k = 1, 4 do
              assert.is_true(near(c[k][1], rest[t][k][1]) and near(c[k][2], rest[t][k][2]))
            end
          end
        end
      end
      run:Release()
    end)

    it("folds the window's halves toward its middle in true perspective: vertical edges straight, neighbours sharing "
      .. "their corners, symmetric, nearer the middle never smaller", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = zephyr:Begin(panelOn(side, 1, nil, true), "Close")
        local F = TEST.Close.Fold
        local cols = 2 * F.Columns
        assert.are.equal(cols, run.sheet.cols)
        for _, when in ipairs({ 0.35, 0.45, 0.55, F.Time[2] }) do
          run:Draw(when)
          local at = {}
          for _, c in ipairs(run.cells) do
            local p = corners(c.texture)
            -- On the screen, whatever slots the corners landed in: its left pair, its right pair.
            table.sort(p, function(a, b) return a[1] < b[1] or (a[1] == b[1] and a[2] > b[2]) end)
            assert.is_true(near(p[1][1], p[2][1], 1e-6) and near(p[3][1], p[4][1], 1e-6), "vertical edges")
            -- (by its place on the screen: on the left, the first column is the screen's right)
            at[c.j * 100 + (side == "LEFT" and cols + 1 - c.i or c.i)] = p
          end
          for key, p in pairs(at) do
            local i, j = key % 100, math.floor(key / 100)
            local right = at[j * 100 + i + 1]
            if right then
              assert.is_true(near(p[3][1], right[1][1], 1e-6) and near(p[3][2], right[1][2], 1e-6)
                and near(p[4][2], right[2][2], 1e-6), "no seam across")
            end
            local below = at[(j + 1) * 100 + i]
            if below then
              assert.is_true(near(p[2][2], below[1][2], 1e-6) and near(p[4][2], below[3][2], 1e-6), "no seam down")
            end
          end
          for key, p in pairs(at) do
            local i, j = key % 100, math.floor(key / 100)
            local twin = at[j * 100 + (cols + 1 - i)]
            assert.is_true(near(p[1][1] + twin[3][1], 2400, 1e-6) and near(p[1][2], twin[3][2], 1e-6), "symmetric")
          end
          -- Receding: a column further from the middle is no taller than one nearer it (the screen's left half).
          for j = 1, run.sheet.rows do
            for i = 1, F.Columns - 1 do
              local outer, inner = at[j * 100 + i], at[j * 100 + i + 1]
              if outer and inner then
                assert.is_true(outer[1][2] - outer[2][2] <= inner[1][2] - inner[2][2] + 1e-6)
              end
            end
          end
        end
        -- Folded: a narrow column at the middle.
        run:Draw(F.Time[2])
        local l, r = math.huge, -math.huge
        for _, c in ipairs(run.cells) do
          local a1, a2 = bounds(c.texture)
          l, r = math.min(l, a1), math.max(r, a2)
        end
        assert.is_true(near(l + r, 2400, 1e-6) and r - l < 0.4 * 400, side)
        -- In perspective: its outer edges, further back, drawn shorter than its middle.
        local function topAt(c, far)
          local best, y
          for _, q in ipairs(corners(c.texture)) do
            local d = math.abs(q[1] - 1200)
            if best == nil or (far and d > best + 1e-6) or (not far and d < best - 1e-6) then
              best, y = d, q[2]
            elseif math.abs(d - best) <= 1e-6 then
              y = math.max(y, q[2])
            end
          end
          return y
        end
        local outer, inner
        for _, c in ipairs(run.cells) do
          if c.j == 1 and c.i == 1 then outer = topAt(c, true) end
          if c.j == 1 and c.i == F.Columns then inner = topAt(c, false) end
        end
        assert.is_true(outer < inner - 5, "receding")
        run:Release()
      end
    end)

    it("shades the folding halves by their vertex slots, lit from the top left on both sides, never mirrored",
      function()
      local function lights(side)
        local run = zephyr:Begin(panelOn(side, 1, nil, true), "Close")
        run:Draw(0.5)
        local out = {}
        for _, c in ipairs(run.cells) do
          local l, r = bounds(c.texture)
          local s = slotLight(c.texture)
          local p = corners(c.texture)
          local lightAt = {}
          for k = 1, 4 do lightAt[k] = { p[k][1], s[k] } end
          out[string.format("%.3f", (l + r) / 2) .. ":" .. c.j] = lightAt
        end
        run:Release()
        return out
      end
      local R, Lf = lights("RIGHT"), lights("LEFT")
      local leftDark, n = 0, 0
      for key, list in pairs(R) do
        local other = Lf[key]
        assert.is_not_nil(other, key)
        for k = 1, 4 do
          -- The same light at the same place on the screen, whatever side the panel is on.
          local found = false
          for m = 1, 4 do
            if near(other[m][1], list[k][1], 1e-6) and near(other[m][2], list[k][2], 1e-6) then found = true end
          end
          assert.is_true(found, key)
        end
        local x = tonumber(key:match("^([^:]+)"))
        n = n + 1
        if x < 1200 then leftDark = leftDark + list[1][2] else leftDark = leftDark - list[1][2] end
      end
      assert.is_true(n > 0 and leftDark < 0, "the half turned from the top left light darker")
    end)

    it("sweeps two wings in over the folding halves as mirror images, meeting exactly at the middle", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = zephyr:Begin(panelOn(side, 1, nil, true), "Close")
        local F = TEST.Close.Fold
        assert.are.equal(2, #run.wings)
        for _, when in ipairs({ 0.3, 0.4, 0.5, 0.6, F.Time[2] }) do
          run:Draw(when)
          local lt, rt = textures(run.wings[1].strips), textures(run.wings[2].strips)
          assert.are.equal(#lt, #rt)
          local l1, r1 = math.huge, -math.huge
          local l2, r2 = math.huge, -math.huge
          for _, t in ipairs(lt) do
            local a, b = bounds(t)
            l1, r1 = math.min(l1, a), math.max(r1, b)
          end
          for _, t in ipairs(rt) do
            local a, b = bounds(t)
            l2, r2 = math.min(l2, a), math.max(r2, b)
          end
          if #lt > 0 then
            assert.is_true(near(l1 + r2, 2400, 1e-6) and near(r1 + l2, 2400, 1e-6), "mirror images " .. when)
            assert.is_true((r1 <= 1200 + 1e-6 and l2 >= 1200 - 1e-6) or (r2 <= 1200 + 1e-6 and l1 >= 1200 - 1e-6),
              "never past the middle")
          end
        end
        run:Draw(F.Time[2])
        local edges = {}
        for _, w in ipairs(run.wings) do
          local l, r = math.huge, -math.huge
          for _, t in ipairs(textures(w.strips)) do
            local a, b = bounds(t)
            l, r = math.min(l, a), math.max(r, b)
          end
          table.insert(edges, { l, r })
        end
        assert.is_true(near(math.min(edges[1][2], edges[2][2]), 1200, 1e-6) or near(math.max(edges[1][1], edges[2][1]),
          1200, 1e-6), "meeting at the middle")
        -- Drawn over the folded window.
        local wl = select(2, run.wings[1].strips[1].texture:GetDrawLayer())
        local cl = select(2, run.cells[1].texture:GetDrawLayer())
        assert.is_true(wl > cl)
        run:Release()
      end
    end)

    it("raises the folded column straight up, accelerating, speed-bounded, faded evenly by time before its path "
      .. "reaches the room's edge; a full bag a short rise cut by the screen", function()
      local run = zephyr:Begin(panelOn("RIGHT", 1, nil, true), "Close")
      local A = TEST.Close.Ascend.Time
      local was = 0
      for when = A[1], A[2], 0.01 do
        local dy, a = run:ascendAt(when)
        assert.is_true(dy >= was - 1e-9)
        assert.is_true((dy - was) / 0.01 <= zephyr.TRAVEL_SPEED + 1e-6)
        assert.is_true(near(a, 1 - (when - A[1]) / (A[2] - A[1]), 1e-6))
        was = dy
      end
      local dy = run:ascendAt(A[2])
      assert.is_true(dy > 50)
      assert.is_true(run.colTop + dy <= run.yt + 1e-6, "its path ends in the room")
      run:Release()
      shipped()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        run = zephyr:Begin(full(side), "Close")
        assert.is_true(near(run:ascendAt(SHIPPED.Close.Ascend.Time[2]), SHIPPED.Close.Ascend.Short, 1e-6), side)
        for when = 0, run.clear, 0.02 do
          run:Draw(when)
          inside(run, side .. " " .. when)
        end
        run:Release()
      end
    end)

    it("stands a column of light where the window was, centred, inside the room, rising and fading by time", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = zephyr:Begin(panelOn(side), "Close")
        local B = TEST.Close.Beam
        run:Draw(B.Time[1])
        assert.is_false(shown(run.beam.texture))
        run:Draw((B.Time[1] + B.Time[2]) / 2)
        local l, r, b, tp = bounds(run.beam.texture)
        assert.is_true(near((l + r) / 2, 1200, 1e-6) and near(r - l, B.Width, 1e-6))
        assert.is_true(b >= run.yb - 1e-6 and tp <= run.yt + 1e-6 and tp > 900)
        run:Draw(B.Time[2])
        assert.is_false(shown(run.beam.texture))
        run:Release()
      end
    end)

    it("raises wind streaks and motes in symmetric pairs, and sheds feathers in mirrored pairs that drift down, all "
      .. "fading by time", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = zephyr:Begin(panelOn(side), "Close")
        local C = TEST.Close
        assert.are.equal(2 * C.Streaks.Count, #run.streaks)
        assert.are.equal(2 * C.Feathers.Count, #run.feathers)
        assert.are.equal(2 * C.Motes.Count, #run.motes)
        for _, list in ipairs({ run.streaks, run.feathers, run.motes }) do
          for _, p in ipairs(list) do
            local tw = list[p.twin]
            assert.are.equal(p.born, tw.born)
            local lowest
            for when = p.born, p.born + p.life, 0.02 do
              run:Draw(when)
              assert.are.equal(shown(p.texture), shown(tw.texture))
              if shown(p.texture) then
                local x1, y1 = middle(p.texture)
                local x2, y2 = middle(tw.texture)
                assert.is_true(near(x1 + x2, 2400, 1e-6) and near(y1, y2, 1e-6), "mirrored")
                assert.is_true(near(alpha(p.texture), alpha(tw.texture), 1e-9))
                if list == run.feathers then
                  assert.is_true(lowest == nil or y1 <= lowest + 1e-6, "drifting down")
                  lowest = y1
                end
                -- Every corner mirrored (a feather's sway too), its art turned over with it.
                local c2, uv1, uv2 = corners(tw.texture), { p.texture:GetTexCoord() }, { tw.texture:GetTexCoord() }
                for k, q in ipairs(corners(p.texture)) do
                  local found = false
                  for m, o in ipairs(c2) do
                    if near(q[1] + o[1], 2400, 1e-6) and near(q[2], o[2], 1e-6)
                      and near(uv1[2 * k - 1], uv2[2 * m - 1], 1e-9) and near(uv1[2 * k], uv2[2 * m], 1e-9) then
                      found = true
                    end
                  end
                  assert.is_true(found, "a mirrored corner")
                end
              end
            end
            run:Draw(p.born)
            assert.is_false(shown(p.texture))
            run:Draw(p.born + p.life)
            assert.is_false(shown(p.texture))
          end
        end
        run:Release()
      end
    end)

    it("lingers until its last feather has gone", function()
      local s = copy(TEST)
      s.Close.Motes, s.Close.Streaks = nil, nil
      s.Close.Beam.Time = { 0.55, 1.2 }
      theme(s)
      local run = zephyr:Begin(panelOn(), "Close")
      local last = 0
      for _, p in ipairs(run.feathers) do last = math.max(last, p.born + p.life) end
      assert.is_true(last > 1.3)
      assert.is_true(run.clear >= last - 1e-9)
      run:Release()
    end)

    it("raises streaks and motes no further than the room's top, never cut there", function()
      local s = copy(TEST)
      s.Close.Margin = 40
      s.Close.Streaks.Rise, s.Close.Motes.Rise = 3000, 3000
      s.Close.Streaks.Life, s.Close.Motes.Life = { 0.7, 0.8 }, { 0.7, 0.8 }
      theme(s)
      local run = zephyr:Begin(panelOn(), "Close")
      for when = 0.6, run.clear, 0.01 do
        run:Draw(when)
        for _, list in ipairs({ run.streaks, run.motes }) do
          for _, p in ipairs(list) do
            if p.texture:IsShown() then
              local uv = uvBox(p.texture)
              assert.is_true(near(math.abs(uv.lt[2] - uv.lb[2]), 1, 1e-9), "cut at " .. when)
            end
          end
        end
      end
      run:Release()
    end)

    -- (the close's crystal shine, as the rest crest's glint: over the body on a full bag, coming with the sheet)
    it("draws the crest's glow and its crystal's shine where the rest crest draws them, a full bag's with the sheet",
      function()
      local s = shipped()
      local C = s.Close.Crest
      local run = zephyr:Begin(bodyOn("RIGHT", 1000, 458, 1, false, 1000, 1100), "Close")
      run:Draw(s.Close.Sheet.In[2])
      local l, r, b, tp, a = math.huge, -math.huge, math.huge, -math.huge, 0
      for _, p in ipairs(run.crest.shine) do
        if p.texture:IsShown() then
          local a1, a2, a3, a4 = bounds(p.texture)
          l, r, b, tp, a = math.min(l, a1), math.max(r, a2), math.min(b, a3), math.max(tp, a4), alpha(p.texture)
        end
      end
      local base = 1100 + C.Full.Y
      local cy = base + C.Shine.Rise * C.Size
      assert.is_true(near((l + r) / 2, 1000 + C.Full.X, 1e-6) and near((b + tp) / 2, cy, 1e-6), "in its place")
      assert.is_true(near(r - l, C.Shine.Size * C.Size, 1e-6) and near(a, C.Shine.Alpha, 1e-6), "its size and strength")
      run:Release()
    end)

    it("draws every part at the panel's strength as it began: every texture shown", function()
      seeded(5)
      local whole = zephyr:Begin(panelOn("RIGHT", 1, 1), "Close")
      seeded(5)
      local part = zephyr:Begin(panelOn("RIGHT", 1, 0.5), "Close")
      local seenAny = 0
      for when = 0.05, part.clear, 0.05 do
        whole:Draw(when)
        part:Draw(when)
        for i, t in ipairs(whole.taken) do
          local u = part.taken[i]
          if shown(t) then
            seenAny = seenAny + 1
            assert.is_true(near(alpha(u), 0.5 * alpha(t), 1e-6), tostring(t:GetTexture()) .. " at " .. when)
          end
        end
      end
      assert.is_true(seenAny > 50)
      whole:Release()
      part:Release()
    end)

    it("cross-fades a small bag's crest glow with the panel as it vanishes, the two together as at rest", function()
      local run = zephyr:Begin(panelOn("RIGHT", 1, nil, true), "Close")
      local V = TEST.Close.Vanish
      for when = V[1], V[2], 0.01 do
        run:Draw(when)
        local panel = 1 - (run:Draw(when))
        local h = 0
        for _, p in ipairs(run.crest.halo) do
          if p.texture:IsShown() then h = math.max(h, alpha(p.texture)) end
        end
        assert.is_true(near(h, panel * TEST.Close.Crest.Glow.Alpha, 1e-6), "at " .. when)
      end
      run:Release()
    end)

    it("draws the mirror image on a panel on the left of the screen", function()
      local right = zephyr:Begin(panelOn("RIGHT"), "Close")
      local left = zephyr:Begin(panelOn("LEFT"), "Close")
      for _, when in ipairs({ 0.4, 0.6, 0.9 }) do
        right:Draw(when)
        left:Draw(when)
        for i, c in ipairs(right.cells) do
          local l1, r1, b1, t1 = bounds(c.texture)
          local l2, r2, b2, t2 = bounds(left.cells[i].texture)
          assert.is_true(near(l1 + r2, 2400) and near(r1 + l2, 2400) and near(b1, b2) and near(t1, t2))
        end
      end
      right:Release()
      left:Release()
    end)
  end)

  describe("on the screen", function()
    it("tiles the window's cells from where the panel's own fill starts (its FillRect: past a docked body's edge)",
      function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local panel = full(side)
          local fl, ft = side == "LEFT" and -37 or SW - 461, SH - 5
          panel.FillRect = function() return fl, ft, 458 + 40, SH end
          local run = zephyr:Begin(panel, phase)
          run:Draw(phase == "Open" and TEST.Open.Descent.Time[2] or TEST.Close.Sheet.In[2])
          assert.is_true(#run.cells > 0)
          for _, c in ipairs(run.cells) do
            local cc, uv = corners(c.texture), { c.texture:GetTexCoord() }
            for k = 1, 4 do
              assert.is_true(near(uv[2 * k - 1], (cc[k][1] - fl) / 200, 1e-6), side .. " " .. phase)
              assert.is_true(near(uv[2 * k], (ft - cc[k][2]) / 200, 1e-6), side .. " " .. phase)
            end
          end
          run:Release()
        end
      end
    end)

    it("keeps every moving part in the room: a full bag on either side, small bags against each screen edge, both "
      .. "sides, both phases", function()
      shipped()
      local panels = { full("RIGHT"), full("LEFT") }
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, at in ipairs({ { 0, SH }, { SW - 151.2, SH }, { 0, 210 }, { SW - 151.2, 210 }, { 600, 210 },
          { 600, SH } }) do
          table.insert(panels, { side = side, BodyRect = function() return at[1], at[2], 210, 151.2, 0.7 end,
            IsSmall = function() return true end })
        end
      end
      for n, panel in ipairs(panels) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = zephyr:Begin(panel, phase)
          for when = 0, run.clear, 0.01 do
            run:Draw(when)
            inside(run, n .. " " .. phase .. " " .. when)
            for _, t in ipairs(run.taken) do
              if t:IsShown() then within(t, 0, SW, 0, SH, n .. " " .. phase .. " " .. when) end
            end
          end
          run:Release()
        end
      end
    end)

    -- A fixed point of the screen near each edge of the room, watched every frame: what passes over it is drawn at
    -- full only where its art is, never cut off at a line of the room it reaches (the Troll frog's rule).
    it("ends every path at the room's edge with nothing lit there: a small bag's room, each side", function()
      shipped()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = zephyr:Begin(bodyOn(side, 300, 216, 1, true, 800, 700), phase)
          local l, r, b, tp = room(run)
          for when = 0, run.clear, 0.01 do
            run:Draw(when)
            for _, t in ipairs(run.taken) do
              if shown(t) and t:GetBlendMode() ~= "ADD" then
                local a, bb, c, d = bounds(t)
                -- Nothing that is not light sits against the room's edge but where the screen cuts it.
                local against = (near(a, l, 1e-6) and l > 0) or (near(bb, r, 1e-6) and r < SW)
                  or (near(c, b, 1e-6) and b > 0) or (near(d, tp, 1e-6) and tp < SH)
                assert.is_false(against and alpha(t) > 0.35, string.format("%s %s %s at %.2f against the room's edge",
                  side, phase, tostring(t:GetTexture()), when))
              end
            end
          end
          run:Release()
        end
      end
    end)

    -- A fixed point of the screen watched every frame (Expose's test): on the ley line's path, and on the folding sheet
    -- near its middle (always covered as it folds); its strength and light never step more than 0.35 a frame.
    it("steps evenly at every fixed point of the ley line and of the folding sheet, at 60 and 30 a second", function()
      shipped()
      local function weights(t, x, y)
        local c = corners(t)
        for _, tri in ipairs({ { 1, 2, 3 }, { 4, 3, 2 } }) do
          local A, B, C = c[tri[1]], c[tri[2]], c[tri[3]]
          local d = (B[2] - C[2]) * (A[1] - C[1]) + (C[1] - B[1]) * (A[2] - C[2])
          if math.abs(d) > 1e-9 then
            local l1 = ((B[2] - C[2]) * (x - C[1]) + (C[1] - B[1]) * (y - C[2])) / d
            local l2 = ((C[2] - A[2]) * (x - C[1]) + (A[1] - C[1]) * (y - C[2])) / d
            local l3 = 1 - l1 - l2
            if l1 >= -1e-9 and l2 >= -1e-9 and l3 >= -1e-9 then return tri, { l1, l2, l3 } end
          end
        end
      end
      local function alltex(list)
        local out = {}
        for _, p in ipairs(list) do table.insert(out, p.texture) end
        return out
      end
      local function at(list, x, y)
        local most, light = 0, 0
        for _, t in ipairs(list) do
          if t:IsShown() then
            local tri, w = weights(t, x, y)
            if tri then
              local g = t._gradient
              local a
              local lt = slotLight(t)
              if g then
                a = g.orientation == "HORIZONTAL" and { g.min.a, g.min.a, g.max.a, g.max.a }
                  or { g.max.a, g.min.a, g.max.a, g.min.a }
              else
                local v = alpha(t)
                a = { v, v, v, v }
              end
              local sa, sl = 0, 0
              for k = 1, 3 do sa, sl = sa + w[k] * a[tri[k]], sl + w[k] * lt[tri[k]] end
              most, light = math.max(most, sa), math.max(light, sl)
            end
          end
        end
        return most, light
      end
      for _, small in ipairs({ true, false }) do
        for _, fps in ipairs({ 60, 30 }) do
          for offset = 0, 0.9, 0.3 do
            local open = zephyr:Begin(panelOn("RIGHT", 1, nil, small), "Open")
            local close = zephyr:Begin(panelOn("RIGHT", 1, nil, small), "Close")
            local R = open.frameRect
            local pts = {}
            for k = 0, 12 do
              table.insert(pts, { open, alltex(open.ley), lerp(R.l + 12, R.r - 12, k / 12), R.t - 12 })
              table.insert(pts, { open, alltex(open.ley), R.l + 12, lerp(R.b + 12, R.t - 12, k / 12) })
              table.insert(pts, { close, alltex(close.cells), 1200 + (k - 6) * 2, lerp(600, 800, k / 12) })
            end
            local was = {}
            for _, run in ipairs({ open, close }) do
              for when = offset / fps, run.clear, 1 / fps do
                run:Draw(when)
                for n, p in ipairs(pts) do
                  if p[1] == run then
                    local a, l = at(p[2], p[3], p[4])
                    local own = run == open and SHIPPED.Open.Ley.Alpha or 1
                    a = a / own
                    if was[n] then
                      assert.is_true(math.abs(a - was[n][1]) <= 0.35 + 1e-9 and math.abs(a * l - was[n][2]) <= 0.35
                        + 1e-9, string.format("%s point %d at %.3f: %.3f to %.3f", run.phase, n, when, was[n][1], a))
                    end
                    was[n] = { a, a * l }
                  end
                end
              end
            end
            open:Release()
            close:Release()
          end
        end
      end
    end)

    it("keeps every corner within TRAVEL_SPEED for every body, scale and screen, never shifting Reveal or Away",
      function()
      local s = shipped()
      local R, A = s.Open.Reveal, s.Open.Away
      local cases = {}
      for _, height in ipairs({ 1200, 2160 }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          local left = side == "LEFT" and 0 or height * 16 / 9 - 458
          table.insert(cases, { height, side, left, height, 458, 1 })
        end
      end
      table.insert(cases, { 1440, "RIGHT", 100, 1300, 2400, 1 })
      for _, scale in ipairs({ 0.5, 1 }) do
        local h = 0.9 * 1440
        table.insert(cases, { 1440, "RIGHT", 100, h, 0.4 * h, scale })
      end
      local ok, err = pcall(function()
        for _, c in ipairs(cases) do
          local height, side, left, h, w, scale = c[1], c[2], c[3], c[4], c[5], c[6]
          UIParent:SetSize(height * 16 / 9, height)
          local what = string.format("%d %s %.0f x %.0f at %.1f", height, side, w, h, scale)
          for _, phase in ipairs({ "Open", "Close" }) do
            local run = zephyr:Begin({ side = side, BodyRect = function() return left, height, h, w, scale end }, phase)
            if phase == "Open" then
              assert.are.equal(R[2], zephyr:OpenTime(), what)
              assert.are.same({ A[1], A[2] }, run.away, what)
            end
            corneredSpeed(run, 0, run.clear, 0.004, scale, what .. " " .. phase)
            run:Release()
          end
        end
      end)
      UIParent:SetSize(1920, 1200)
      assert.is_true(ok, tostring(err))
    end)
  end)

  describe("the shipped numbers", function()
    it("tile the descent and the sheet at the body art's file size, as the fill does, on both sides", function()
      local s = shipped()
      assert.are.equal(256, s.Open.Descent.Tile)
      assert.are.equal(256, s.Close.Sheet.Tile)
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = zephyr:Begin(panelOn(side), phase)
          run:Draw(phase == "Open" and s.Open.Descent.Time[2] or s.Close.Sheet.In[2])
          for _, c in ipairs(run.cells) do
            local cc, uv = corners(c.texture), { c.texture:GetTexCoord() }
            for k = 1, 4 do
              assert.is_true(near(uv[2 * k - 1], (cc[k][1] - L) / 256, 1e-6) and near(uv[2 * k], (T - cc[k][2]) / 256,
                1e-6))
            end
          end
          run:Release()
        end
      end
    end)

    it("fade and light every part over several frames at 60 and 30 a second, sampled at every tenth, both sizes and "
      .. "sides, nothing exempt, sizes and angles too, the panel's own alpha too", function()
      shipped()
      local report = {}
      for _, size in ipairs({ { 1000, 458, 1, false }, { 210, 151.2, 0.7, true } }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, phase in ipairs({ "Open", "Close" }) do
            for _, fps in ipairs({ 60, 30 }) do
              local worst = 0
              for offset = 0, 0.9, 0.1 do
                local run = zephyr:Begin(bodyOn(side, size[1], size[2], size[3], size[4]), phase)
                local own, lum = run:owns()
                local was, panelWas = {}, nil
                local sizes = {}
                for when = offset / fps, run.clear + 1 / fps, 1 / fps do
                  local panelNow = run:Draw(when)
                  if panelWas ~= nil then
                    assert.is_true(math.abs(panelNow - panelWas) <= 0.35 + 1e-9, string.format("%s %s %s %d fps the "
                      .. "panel at %.4f", size[2], side, phase, fps, when))
                  end
                  panelWas = panelNow
                  for _, t in ipairs(run.taken) do
                    local a, l = across(t)
                    local before = was[t] or {}
                    for i = 1, 11 do
                      a[i] = t:IsShown() and a[i] / math.max(own[t] or 1, 1e-9) or 0
                      l[i] = t:IsShown() and a[i] * l[i] / math.max(lum[t] or 1, 1e-9) or 0
                      local d = math.max(math.abs(a[i] - (before[i] or 0)), math.abs(l[i] - (before[11 + i] or 0)))
                      worst = math.max(worst, d)
                      if d > 0.35 + 1e-9 then
                        error(string.format("%s %s %s %d fps %s at %.4f, point %d: %.3f to %.3f (light %.3f to %.3f)",
                          size[2], side, phase, fps, tostring(t:GetTexture()), when, i - 1, before[i] or 0, a[i],
                          before[11 + i] or 0, l[i]))
                      end
                    end
                    for i = 1, 11 do a[11 + i] = l[i] end
                    was[t] = a
                  end
                  for name, v in pairs(run:sizes(when)) do
                    local w = sizes[name]
                    if w then
                      assert.is_true(math.abs(v[1] - w) <= 0.35 * v[2] + 1e-9, string.format("%s %s %s %d fps %s "
                        .. "size %.3f to %.3f of %.3f at %.4f", size[2], side, phase, fps, name, w, v[1], v[2], when))
                    end
                    sizes[name] = v[1]
                  end
                end
                run:Release()
              end
              table.insert(report, string.format("%s %s %s %d: %.3f", size[2], side, phase, fps, worst))
            end
          end
        end
      end
      print("largest strength steps a frame: " .. table.concat(report, "; "))
    end)

    it("fade and light every part over several frames on a full bag and a small bag at the screen's edges, both sides",
      function()
      shipped()
      local panels = { full("RIGHT"), full("LEFT") }
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, at in ipairs({ { 0, SH }, { SW - 151.2, 210 } }) do
          table.insert(panels, { side = side, BodyRect = function() return at[1], at[2], 210, 151.2, 0.7 end,
            IsSmall = function() return true end })
        end
      end
      for n, panel in ipairs(panels) do
        for _, phase in ipairs({ "Open", "Close" }) do
          for _, fps in ipairs({ 60, 30 }) do
            for offset = 0, 0.9, 0.3 do
              local run = zephyr:Begin(panel, phase)
              local own = run:owns()
              local was = {}
              for when = offset / fps, run.clear + 1 / fps, 1 / fps do
                run:Draw(when)
                for _, t in ipairs(run.taken) do
                  local a = t:IsShown() and alpha(t) / math.max(own[t] or 1, 1e-9) or 0
                  assert.is_true(math.abs(a - (was[t] or 0)) <= 0.35 + 1e-9, string.format("%d %s %d fps %s at %.4f: "
                    .. "%.3f to %.3f", n, phase, fps, tostring(t:GetTexture()), when, was[t] or 0, a))
                  was[t] = a
                end
              end
              run:Release()
            end
          end
        end
      end
    end)

    it("report a size for every part that grows, travels or turns", function()
      shipped()
      local run = zephyr:Begin(bodyOn("RIGHT", 1000, 458), "Open")
      local names = run:sizes(0.5)
      for _, want in ipairs({ "clouds", "cloudsThin", "descent", "sigil1", "ring1", "glint1", "crest", "spark" }) do
        assert.is_true(names[want] ~= nil, want)
      end
      run:Release()
      run = zephyr:Begin(bodyOn("RIGHT", 1000, 458), "Close")
      names = run:sizes(0.6)
      for _, want in ipairs({ "fold", "wings", "ascend", "beam", "streak1", "feather1", "featherTurn1", "mote1" }) do
        assert.is_true(names[want] ~= nil, want)
      end
      run:Release()
    end)

    it("keep every corner within TRAVEL_SPEED, across and down together: small, full and huge", function()
      shipped()
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 }, { 3000, 2000, 1 }, { 500, 1400, 1 },
        { 1400, 300, 1 } }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = zephyr:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), phase)
          corneredSpeed(run, 0, run.clear, 0.001, size[3], phase .. " " .. size[2] .. " x " .. size[1])
          run:Release()
        end
      end
    end)

    -- Where two motions add, each is capped so their sum stays in TRAVEL_SPEED: a feather falling, drifting and swaying,
    -- the sigils' arcs, the clouds' edges, the fold. A tall room so no cap is the room's.
    it("keep every corner within TRAVEL_SPEED where motions add, given far and fast numbers", function()
      local s = copy(SHIPPED)
      s.Open.Margin, s.Close.Margin = 3000, 3000
      s.Open.Sigils.Reach, s.Open.Sigils.Sweep = 3000, 170
      s.Open.Descent.Drop = 4000
      s.Open.Crest.Rise = 3000
      s.Close.Feathers.Fall, s.Close.Feathers.Drift, s.Close.Feathers.Sway, s.Close.Feathers.Size = 9000, 9000, 90, 900
      s.Close.Streaks.Rise, s.Close.Motes.Rise = 9000, 9000
      s.Close.Ascend.Rise = 9000
      s.Close.Fold.Angle = 85
      -- (a short fold over a wide body: the wings' tips would come too fast spread from nothing)
      s.Close.Fold.Time = { 0.27, 0.42 }
      assert.are.same({}, zephyr:Check(s, SKY))
      theme(s)
      UIParent:SetSize(8000, 8000)
      local ok, err = pcall(function()
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = zephyr:Begin(bodyOn("RIGHT", 2000, 2400, 1, true, 3000, 5000), phase)
          corneredSpeed(run, 0, run.clear, 0.002, 1, "joint " .. phase)
          run:Release()
        end
      end)
      UIParent:SetSize(1920, 1200)
      assert.is_true(ok, tostring(err))
    end)

    it("keep under the cost ceiling: the open under 100, the close under 164 on a full bag; Begin quick", function()
      shipped()
      local most = { Open = 0, Close = 0 }
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = zephyr:Begin(bodyOn("RIGHT", 1000, 458), phase)
        for when = 0, run.clear, 0.002 do
          run:Draw(when)
          local n = 0
          for _, t in ipairs(run.taken) do
            if t:IsShown() then n = n + 1 end
          end
          most[phase] = math.max(most[phase], n)
        end
        run:Release()
      end
      print(string.format("most at once on 458 x 1000: open %d textures, close %d", most.Open, most.Close))
      assert.is_true(most.Open < 100 and most.Close < 164, most.Open .. " " .. most.Close)
      local times = {}
      for _, phase in ipairs({ "Open", "Close" }) do
        zephyr:Init()
        local clock = os.clock()
        for _ = 1, 20 do
          local run = zephyr:Begin(bodyOn("RIGHT", 1000, 458), phase)
          run:Release()
        end
        times[phase] = (os.clock() - clock) / 20 * 1000
      end
      print(string.format("Begin on 458 x 1000: open %.2f ms, close %.2f ms", times.Open, times.Close))
      assert.is_true(times.Open < 3 and times.Close < 3)
    end)

    it("take odd numbers Check takes without error, inside the room, a body of nothing too", function()
      local cases = {
        function(s)
          s.Open.Sigils, s.Open.Ley, s.Open.Chrome, s.Open.Clouds, s.Open.Crest = nil, nil, nil, nil, nil
          s.Close.Beam, s.Close.Streaks, s.Close.Motes, s.Close.Feathers, s.Close.Wings = nil, nil, nil, nil, nil
          s.Close.Chrome, s.Close.Crest, s.Close.Fold = nil, nil, nil
        end,
        function(s)
          s.Close.Streaks.Count, s.Close.Feathers.Count, s.Close.Motes.Count = 0, 0, 0
          s.Open.Descent.Tile, s.Close.Sheet.Tile = nil, nil
          s.Open.Descent.Drop, s.Open.Descent.Short, s.Close.Ascend.Rise, s.Close.Ascend.Short = 0, 0, 0, 0
          s.Open.Sigils.Reach, s.Open.Sigils.Sweep, s.Open.Sigils.Stagger, s.Open.Crest.Rise = 0, 0, 0, 0
          s.Close.Fold.Angle, s.Open.Clouds.Thin = 0, 1
        end,
        function(s)
          s.Open.Margin, s.Close.Margin = 0, 0
        end,
        function(s)
          s.Open.Sigils.Size, s.Open.Crest.Size, s.Close.Crest.Size = 900, 900, 900
          s.Open.Descent.Columns, s.Close.Fold.Columns, s.Open.Clouds.Rows = zephyr.MAX_COLS, zephyr.MAX_FOLD,
            zephyr.MAX_CLOUD_ROWS
          s.Close.Beam.Width, s.Close.Streaks.Length, s.Close.Feathers.Size = 4000, 4000, 2000
          s.Open.Chrome.Full.Top = { Out = 300, Width = 200 }
          s.Close.Chrome.Small.Inner = { Out = 400, Width = 600 }
          s.Close.Ascend.Rise, s.Close.Fold.Angle = 5000, 89
          s.Open.Ley.Width = 500
        end,
        function(s)
          s.Open.Margin, s.Close.Margin = 0, 0
          s.Open.Crest.Small.Y, s.Open.Crest.Full.Y = 2000, -2000
          s.Close.Crest.Small.X, s.Close.Crest.Full.X = -500, 3000
        end,
      }
      for n, change in ipairs(cases) do
        local s = copy(SHIPPED)
        change(s)
        assert.are.same({}, zephyr:Check(s, SKY), n)
        theme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 30, 20, 1 }, { 0, 400, 1 }, { 600, 0, 1 }, { 0, 0, 1 } }) do
          local h, w, sc = size[1], size[2], size[3]
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            for _, small in ipairs({ false, true }) do
              for _, phase in ipairs({ "Open", "Close" }) do
                local run = zephyr:Begin(bodyOn(side, h, w, sc, small), phase)
                for when = 0, run.clear, 0.02 do
                  run:Draw(when)
                  inside(run, n .. " " .. w .. "x" .. h .. " " .. side .. " " .. phase .. " " .. when)
                end
                run:Release()
              end
            end
          end
        end
      end
    end)
  end)

  describe("runs", function()
    it("lingers on the layer's driver until its last part has gone, then stops it", function()
      local run = zephyr:Begin(panelOn(), "Close")
      run:Linger(TEST.Close.Hide)
      assert.is_true(zephyr.living[run] == true)
      assert.is_not_nil(driver():GetScript("OnUpdate"))
      for _ = 1, 400 do step(0.01) end
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)

    it("gives every texture back to the pool on Release, once", function()
      local before = #zephyr.pool
      local run = zephyr:Begin(panelOn(), "Open")
      local n = #run.taken
      assert.are.equal(before - math.min(before, n), #zephyr.pool)
      run:Release()
      assert.are.equal(before - math.min(before, n) + n, #zephyr.pool)
      run:Release()
      assert.are.equal(before - math.min(before, n) + n, #zephyr.pool)
      for _, t in ipairs(zephyr.pool) do assert.is_false(t:IsShown()) end
    end)

    it("hands a pooled texture out with no gradient, texture coordinates, corners or draw layer left from its last run",
      function()
      local run = zephyr:Begin(panelOn(), "Close")
      run:Draw(0.5)
      run:Release()
      local again = zephyr:Begin(panelOn(), "Open")
      for _, t in ipairs(again.taken) do
        assert.is_nil(t._gradient)
        assert.is_false(t:IsShown())
        assert.are.same({ 0, 0, 0, 1, 1, 0, 1, 1 }, { t:GetTexCoord() })
        for k = 1, 4 do assert.are.same({ 0, 0 }, { t:GetVertexOffset(k) }) end
      end
      again:Release()
    end)

    it("gives back what it took when its Begin fails part way", function()
      local s = copy(TEST)
      s.Close.Motes.Color = "NoSuchColour"
      theme(s)
      local warm = zephyr:Begin(panelOn(), "Open")
      warm:Release()
      local before = #zephyr.pool
      assert.is_false(pcall(zephyr.Begin, zephyr, panelOn(), "Close"))
      assert.is_true(#zephyr.pool >= before)
      for _, t in ipairs(zephyr.pool) do assert.is_false(t:IsShown()) end
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = zephyr:Begin(panel, "Close")
      run:Linger(0.3)
      local other = zephyr:Begin(panelOn(), "Close")
      other:Linger(0.3)
      zephyr:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(zephyr.living[other] == true)
      other:Release()
    end)

    it("hands a close begun while the open still lingers a clean layer: the open given back, nothing of it drawn",
      function()
      local panel = panelOn()
      local open = zephyr:Begin(panel, "Open")
      open:Linger(TEST.Open.Reveal[2])
      step(0.05)
      assert.is_true(zephyr.living[open] == true)
      -- HeraldHooks' releaseAll gives back every engine's lingering runs of the panel before the close begins.
      for _, engine in ipairs(ns.PanelEngines) do engine:ReleasePanel(panel) end
      assert.is_true(open.released)
      local close = zephyr:Begin(panel, "Close")
      close:Draw(0.3)
      for _, t in ipairs(open.taken) do assert.is_false(t:IsShown()) end
      local mine = {}
      for _, t in ipairs(close.taken) do mine[t] = true end
      for _, t in ipairs(zephyr.pool) do assert.is_nil(mine[t]) end
      close:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      zephyr.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = zephyr:Begin(panelOn(), "Close")
      local good = zephyr:Begin(panelOn(), "Close")
      bad:Linger(0.3)
      good:Linger(0.3)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(zephyr.living[good] == true)
      zephyr.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = zephyr:Begin(panelOn(), "Open")
      run:Linger(0.8)
      zephyr:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)
end)
