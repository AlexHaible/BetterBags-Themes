-- tempest_spec.lua -- ns.Tempest (themes/next/Tempest.lua): a Next theme's panel opening as a Windshaper gathering (gust
-- ribbons curling in from the outer side, lit from the start; the window's own cells scattered round the body spiralling
-- in on one rotation, turning upright and landing exactly; feathers and wisps whirling in and dissipating; the frame lit
-- by a gust running round it once, each banded corner's windstone flaring as it passes; the crest swooping in on a
-- curling arc, its windstone flashing), and closing as a cyclone (the body's sheet in its frame laid over the panel as
-- it fades; storm clouds rolling across the room's top, lightning striking; a funnel of stacked swirling rings spinning
-- up; the window's cells, the frame's pieces and the crest torn off outer and top first, orbiting the funnel's axis,
-- tumbling and flung out on tangents, faded before the room's edge; rain slanting with the wind; feathers and debris
-- whipping round) (Panel.Tempest; the Windshaper Skyborne theme).
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Tempest.lua"))("BetterBags-Themes", ns)
local tempest = ns.Tempest

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

-- SHIPPED: design.md's provisional numbers (themes/next/WindshaperSkyborne.lua is loaded in their place once it gives a
-- Panel.Tempest, as zephyr_spec.lua loads HighOrderSkyborne.lua).
local ART = "ART\\"
local W = "WindshaperSkyborne"
local function stud(file, point, w, h, x, y, mirror)
  return { Texture = file, Color = "White", Point = point, Width = w, Height = h, X = x, Y = y, Mirror = mirror }
end
-- The rest pieces the frame's slices do not hold ($S/windshaper/crest_place.txt): the corner sigils (sigil.png drawn 28
-- across on the medallions, never flipped), the feathers caught on the bands, the windstone mount and its glint (at its
-- pulse's middle).
local function studs()
  local S = W .. "Sigil"
  local function common(mount)
    local list = { stud(S, "TOPINNER", 28, 28, -18, -18, false), stud(S, "BOTTOMINNER", 28, 28, -18, 18, false),
      stud(W .. "CaughtH", "TOPINNER", 40, 20, 40, -18), stud(W .. "CaughtV", "BOTTOMINNER", 20, 40, -18, -96),
      stud(W .. "Mount", "BOTTOMINNER", 64, 16, mount, 16) }
    local glint = stud(W .. "Windstone", "BOTTOMINNER", 24, 24, mount + 11, 20)
    glint.Color, glint.BlendMode, glint.Alpha = "Windstone", "ADD", 0.325
    table.insert(list, glint)
    return list
  end
  local full, small = common(197), common(32)
  table.insert(small, stud(S, "TOPOUTER", 28, 28, -18, -18, false))
  table.insert(small, stud(S, "BOTTOMOUTER", 28, 28, -18, 18, false))
  return { Full = full, Small = small }
end
-- The current: silver wind curls over the bands, repeating every 128 along them (the rest ornaments' tiled spans).
local function span(file, point, finish)
  local across = point == "TOP" or point == "BOTTOM"
  return { Texture = W .. file, Color = "White", Point = point, Width = (not across) and 16 or nil,
    Height = across and 16 or nil, X = (not across) and -16 or nil,
    Y = point == "TOP" and -16 or (point == "BOTTOM" and 16 or nil), Start = 8, End = finish, Tile = 128 }
end
local function spans()
  return { Full = { span("CurrentU", "INNER", 8), span("CurrentR", "TOP", -16), span("CurrentL", "BOTTOM", -16) },
    Small = { span("CurrentU", "INNER", 8), span("CurrentR", "TOP", 8), span("CurrentL", "BOTTOM", 8),
      span("CurrentD", "OUTER", 8) } }
end
local function frame()
  -- window.png's bands, each 16 out of the body and 8 in (design.md "Engine art"); a full bag's outer side is the
  -- screen's edge: no band.
  local function band() return { Out = 16, Width = 24 } end
  -- (its bands' middles drawn from 0.4 to 0.6 of their slice, as the rest ornaments crop them)
  return { Texture = W .. "Window", Color = "White", Slice = { 24, 24, 24, 24 }, Canvas = 256, Along = { 0.4, 0.6 },
    Full = { Inner = band(), Outer = { Out = 16, Width = 0 }, Top = band(), Bottom = band() },
    Small = { Inner = band(), Outer = band(), Top = band(), Bottom = band() }, Studs = studs(), Spans = spans() }
end
local function crest()
  -- (the family's crest place, $S/windshaper/crest_place.txt: its windstone 3 left of its middle and 48 above its base;
  -- the rest glow 48 across and glint 24 on it, at their pulses' middles)
  return { Texture = W .. "Crest", Color = "White", Size = 96, Small = { X = 64, Y = 6 }, Full = { X = 229, Y = -100 },
    Halo = W .. "Glow", Glow = { Size = 0.5, Rise = 0.5, Alpha = 0.45, Color = "Windstone" }, Light = "Windstone",
    Crystal = { X = 45 / 96, Y = 0.5 } }
end
local SKY = {
  Palette = { Storm = { 0.055, 0.085, 0.13, 1 }, Cerulean = { 0.22, 0.5, 0.7, 1 }, Silver = { 0.59, 0.63, 0.68, 1 },
    SilverPale = { 0.96, 0.98, 1.0, 1 }, Cloud = { 0.91, 0.93, 0.96, 1 }, CloudDark = { 0.45, 0.5, 0.58, 1 },
    Windstone = { 0.69, 0.93, 1.0, 1 }, Lightning = { 0.86, 0.95, 1.0, 1 }, White = { 1, 1, 1, 1 } },
  Textures = {},
  Panel = {
    Fill = { Texture = W .. "Body", HorizTile = true, VertTile = true },
    Tempest = {
      Open = {
        Reveal = { 0.72, 0.88 }, Away = { 0.88, 1.06 }, Margin = 140,
        Gust = { Texture = W .. "Gust", Color = "Windstone", Alpha = 1, Count = 3, Width = 40, Length = 0.4,
          Turns = 1.2, Time = { 0, 0.45 } },
        Pieces = { Texture = W .. "Body", Color = "White", Tile = 256, Columns = 3, Radius = 0.8, Turns = 0.6,
          Spin = 200, Flip = 60, Stagger = 0.16, Time = { 0.04, 0.6 } },
        Feathers = { Texture = W .. "Feather", Color = "White", Count = 4, Size = 34, Turns = 0.9,
          Life = { 0.38, 0.5 }, Time = { 0.02, 0.6 } },
        Wisps = { Texture = W .. "Wisp", Color = "Cloud", Alpha = 0.85, Count = 4, Size = 120, Turns = 0.7,
          Life = { 0.4, 0.55 }, Time = { 0, 0.62 } },
        Chrome = (function()
          local f = frame()
          f.Glow, f.Light, f.Width, f.Length, f.Time = W .. "Gust", "Windstone", 16, 180, { 0.2, 0.66 }
          return f
        end)(),
        Flares = { Texture = W .. "Flash", Glint = W .. "Windstone", Color = "Windstone", Size = 44,
          Center = { X = 12, Y = 12 }, Life = 0.3 },
        Crest = (function()
          local c = crest()
          c.Spark = W .. "Windstone"
          c.Reach, c.Rise, c.Sweep, c.Tilt, c.Time = 140, 70, 110, 30, { 0.38, 0.58 }
          return c
        end)(),
      },
      Close = {
        Hide = 0.27, Vanish = { 0.12, 0.27 }, Margin = 320,
        Sheet = { Texture = W .. "Body", Color = "White", Tile = 256, Columns = 4, In = { 0, 0.12 } },
        Chrome = frame(),
        Crest = (function()
          local c = crest()
          c.Spark, c.Shine = W .. "Windstone", { Size = 0.25, Rise = 0.5, Alpha = 0.375 }
          return c
        end)(),
        Storm = { Texture = W .. "Cloud", Color = "Cloud", Dark = "CloudDark", Alpha = 0.92, Count = 6, Size = 340,
          Drift = 50, Time = { 0.27, 1.5 } },
        Bolts = { Texture = W .. "Bolt", Flash = W .. "Flash", Color = "Lightning", Count = 3, Width = 44,
          Length = 420, Life = { 0.26, 0.32 }, Time = { 0.36, 1.3 } },
        Funnel = { Texture = W .. "Swirl", Ring = W .. "Ring", Color = "Windstone", Alpha = 0.7, Count = 10,
          Height = 72, Bottom = 0.22, Top = 0.9, Sway = 16, Spin = 1.6, Time = { 0.27, 1.42 } },
        Tear = { Stagger = 0.3, Orbit = 3.5, Spin = 280, Tumble = 380, Rise = 160, Fling = 3000, Kick = 400,
          Time = { 0.3, 1.45 } },
        Rain = { Texture = W .. "Rain", Color = "Cloud", Alpha = 0.7, Count = 20, Width = 7, Length = 90, Fall = 1100,
          Slant = 18, Life = { 0.28, 0.42 }, Time = { 0.3, 1.45 } },
        Feathers = { Texture = W .. "Feather", Color = "White", Count = 4, Size = 30, Orbit = 1.1, Rise = 140,
          Life = { 0.5, 0.8 }, Time = { 0.3, 1.5 } },
        Debris = { Texture = W .. "Wisp", Mote = W .. "Mote", Color = "Cloud", Light = "Windstone", Count = 8,
          Size = 60, Orbit = 0.9, Rise = 160, Life = { 0.45, 0.75 }, Time = { 0.3, 1.5 } },
      },
    },
  },
}
for name, file in pairs({ Window = "window", Body = "body", Sigil = "sigil", Cloud = "cloud", Wisp = "wisp",
  Gust = "gust", Swirl = "swirl", Feather = "feather", Bolt = "bolt", Flash = "flash", Rain = "rain", Ring = "ring",
  Crest = "crest", Windstone = "windstone", Glow = "glow", Mote = "mote", CurrentU = "current_u", CurrentD = "current_d",
  CurrentR = "current_r", CurrentL = "current_l", CaughtH = "caught_h", CaughtV = "caught_v", Mount = "mount" }) do
  SKY.Textures[W .. name] = ART .. file .. ".png"
end
do
  local file = loadfile(THEMES .. "themes/next/WindshaperSkyborne.lua")
  if file ~= nil then
    local found
    pcall(file, "BetterBags-Themes", { NEXT_TEXTURES = ART, FONTS = "FONTS\\",
      RegisterNextTheme = function(t) found = t end })
    if found and found.Panel and found.Panel.Tempest then
      SKY = found
      print("tempest_spec: SHIPPED from themes/next/WindshaperSkyborne.lua")
    end
  end
end
SKY.Palette.White = SKY.Palette.White or { 1, 1, 1, 1 }
local SHIPPED = SKY.Panel.Tempest
local PALETTE, TEXTURES = SKY.Palette, SKY.Textures
local FILL = SKY.Panel.Fill

-- The test numbers: the shipped ones with the body's art tiled every 200 (not 256), so a test of where the art lies
-- sees the tile.
local TEST = copy(SHIPPED)
TEST.Open.Pieces.Tile, TEST.Close.Sheet.Tile = 200, 200

-- The body: left 1000, top 900, 400 x 600 (to 300).
local L, T = 1000, 900
local FT = 0.12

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
  local c = corners(t)
  return (c[1][1] + c[2][1] + c[3][1] + c[4][1]) / 4, (c[1][2] + c[2][2] + c[3][2] + c[4][2]) / 4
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
  return cross(c[1], c[2], c[3]) >= -1e-6 and cross(c[4], c[3], c[2]) >= -1e-6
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

local function lerp(a, b, u)
  return a + (b - a) * u
end

local function shown(t)
  return t:IsShown() and alpha(t) > 1e-9
end

local function smooth(e0, e1, x)
  local u = math.max(0, math.min(1, (x - e0) / (e1 - e0)))
  return u * u * (3 - 2 * u)
end

describe("ns.Tempest", function()
  local savedRandom

  local function theme(spec, palette)
    UseNextTheme({ Palette = palette or PALETTE, Textures = TEXTURES, Panel = { Fill = FILL, Tempest = spec } })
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
    return tempest:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded(start)
    local seed = start or 11
    tempest.Random = function()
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
    local most = tempest.TRAVEL_SPEED * scale * dt + 1e-6
    local was = {}
    for when = from, to, dt do
      run:Draw(when)
      for _, t in ipairs(run.taken) do
        if t:IsShown() then
          local c, uv = corners(t), { t:GetTexCoord() }
          for k = 1, 4 do c[k].u, c[k].v = uv[2 * k - 1], uv[2 * k] end
          local w = was[t]
          if w and w.file == t:GetTexture() then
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
          c.file = t:GetTexture()
          was[t] = area(t) > 1e-6 and c or nil
        else
          was[t] = nil
        end
      end
    end
  end

  local function each(list, key)
    local out = {}
    for _, p in ipairs(list) do
      local t = p[key or "texture"]
      if t then table.insert(out, t) end
    end
    return out
  end

  before_each(function()
    savedRandom = tempest.Random
    seeded()
    tempest:Init()
    theme(copy(TEST))
  end)

  after_each(function()
    tempest:Init()
    tempest.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Tempest.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Tempest)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive, after those loaded before it", function()
      local with = { PanelEngines = { "zephyr" } }
      assert(loadfile(THEMES .. "themes/next/Tempest.lua"))("BetterBags-Themes", with)
      assert.are.same({ "zephyr", with.Tempest }, with.PanelEngines)
    end)

    it("keeps the family's contract", function()
      assert.are.equal(0.95, tempest.BUDGET)
      assert.are.equal(0.03, tempest.MIN_SPAN)
      assert.are.equal(0.12, tempest.FADE_TIME)
      assert.are.equal(0.15, tempest.PANEL_FADE)
      assert.are.equal(5000, tempest.TRAVEL_SPEED)
      for _, name in ipairs({ "Init", "Random", "Spec", "Opens", "Closes", "OpenLock", "OpenTime", "CloseTime",
        "ClearTime", "Layer", "Begin", "ReleasePanel", "Step", "Check" }) do
        assert.are.equal("function", type(tempest[name]), name)
      end
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = tempest:Begin(panelOn(), phase)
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
      walk(SHIPPED, "Panel.Tempest")
      assert.is_nil(tempest.OPEN_KEYS.Frame)
      assert.is_nil(tempest.CLOSE_KEYS.Frame)
    end)

    it("finds nothing wrong with the test numbers or the shipped ones, nor does BetterBags' own check", function()
      assert.are.same({}, tempest:Check(copy(TEST), SKY))
      assert.are.same({}, tempest:Check(copy(SHIPPED), SKY))
      shipped()
      local sonataNext = LibStub("AceAddon-3.0"):GetAddon("BetterBags"):GetModule("SonataNext")
      for _, p in ipairs(sonataNext:Check("Spec")) do
        assert.is_nil(p:find("Tempest", 1, true), p)
      end
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(TEST)
      s.Open.Gust.Colour = "White"
      s.Close.Funnel.Span = 2
      s.Open.Crest.Small.Z = 3
      s.Close.Rain = 4
      s.Open.Chrome.Full.Left = { Out = 0, Width = 4 }
      s.Close.Shimmer = {}
      s.Open.Flares.Center.Z = 1
      local problems = tempest:Check(s, SKY)
      assert.is_true(has(problems, "Panel.Tempest.Open.Gust.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Tempest.Close.Funnel.Span: no such part"))
      assert.is_true(has(problems, "Panel.Tempest.Open.Crest.Small.Z: no such part"))
      assert.is_true(has(problems, "Panel.Tempest.Close.Rain: a table"))
      assert.is_true(has(problems, "Panel.Tempest.Open.Chrome.Full.Left: no such part"))
      assert.is_true(has(problems, "Panel.Tempest.Close.Shimmer: no such part"))
      assert.is_true(has(problems, "Panel.Tempest.Open.Flares.Center.Z: no such part"))
      assert.are.same({ "Panel.Tempest: a table" }, tempest:Check(5, SKY))
    end)

    it("needs a Reveal inside the bank's second, a Hide, the panel faded out by it, every panel fade PANEL_FADE "
      .. "long, Away from Reveal's end and FADE_TIME long, the sheet up by Vanish's start", function()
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
        assert.is_true(has(tempest:Check(s, SKY), "Panel.Tempest." .. c[2]))
      end
    end)

    it("orders the open: everything landed by Reveal's start, the crest's flash full by then, what dissipates gone "
      .. "by Away's end, every flight PANEL_FADE long, every fade by time", function()
      local cases = {
        { function(s) s.Open.Pieces.Time = { 0.04, 0.8 } end, "Open.Pieces.Time: landed by Reveal's start" },
        { function(s) s.Open.Chrome.Time = { 0.2, 0.8 } end, "Open.Chrome.Time: landed by Reveal's start" },
        { function(s) s.Open.Crest.Time = { 0.4, 0.8 } end, "Open.Crest.Time: landed by Reveal's start" },
        { function(s) s.Open.Crest.Time = { 0.4, 0.66 } end, "Open.Crest.Time: its flash full by Reveal's start" },
        { function(s) s.Open.Gust.Time = { 0, 1.2 } end, "Open.Gust.Time: gone by Away's end" },
        { function(s) s.Open.Feathers.Time = { 0.2, 1.2 } end, "Open.Feathers.Time: gone by Away's end" },
        { function(s) s.Open.Wisps.Time = { 0.2, 1.2 } end, "Open.Wisps.Time: gone by Away's end" },
        { function(s) s.Open.Pieces.Time = { 0.04, 0.3 } end, "Open.Pieces.Time: at least 0.31 long" },
        { function(s) s.Open.Pieces.Stagger = 0.6 end, "Open.Pieces.Stagger: less than its Time by 0.15" },
        { function(s) s.Open.Crest.Time = { 0.5, 0.6 } end, "Open.Crest.Time: at least 0.15 long" },
        { function(s) s.Open.Gust.Time = { 0, 0.2 } end, "Open.Gust.Time: at least 0.24 long" },
        { function(s) s.Open.Chrome.Time = { 0.4, 0.6 } end, "Open.Chrome.Time: at least 0.27 long" },
        { function(s) s.Open.Chrome.Time = { 0.02, 0.6 } end, "Open.Chrome.Time: from the pieces' start" },
        { function(s) s.Open.Feathers.Life = 0.2 end, "Open.Feathers.Life: at least 0.24 long" },
        { function(s) s.Open.Wisps.Life = { 0.4, 0.8 } end, "Open.Wisps.Life: no longer than its Time" },
        { function(s) s.Open.Flares.Life = 0.2 end, "Open.Flares.Life: at least 0.24 long" },
      }
      for _, c in ipairs(cases) do
        local s = copy(TEST)
        c[1](s)
        assert.is_true(has(tempest:Check(s, SKY), "Panel.Tempest." .. c[2]), c[2])
      end
    end)

    it("lights nothing but the gust before its part exists: what crosses the world before it lands is never added "
      .. "light", function()
      for _, path in ipairs({ { "Pieces" }, { "Feathers" }, { "Wisps" }, { "Crest" } }) do
        local s = copy(TEST)
        s.Open[path[1]].BlendMode = "ADD"
        assert.is_true(has(tempest:Check(s, SKY), "Panel.Tempest.Open." .. path[1] .. ".BlendMode: BLEND"), path[1])
      end
      local s = copy(TEST)
      s.Open.Gust.BlendMode = "ADD"
      assert.are.same({}, tempest:Check(s, SKY))
    end)

    it("orders the close: nothing moved or lit before Vanish's end, the bolts within the storm, every life by time",
      function()
      local cases = {}
      for _, name in ipairs({ "Storm", "Bolts", "Funnel", "Tear", "Rain", "Feathers", "Debris" }) do
        table.insert(cases, { function(s) s.Close[name].Time = { 0.2, 1.3 } end, "Close." .. name .. ".Time: from "
          .. "Vanish's end" })
      end
      table.insert(cases, { function(s) s.Close.Bolts.Time = { 0.36, 1.6 } end, "Close.Bolts.Time: within the storm's" })
      table.insert(cases, { function(s) s.Close.Tear.Stagger = 1.1 end, "Close.Tear.Stagger: less than its Time by" })
      table.insert(cases, { function(s) s.Close.Funnel.Time = { 0.3, 0.5 } end, "Close.Funnel.Time: at least 0.24" })
      table.insert(cases, { function(s) s.Close.Bolts.Life = 0.2 end, "Close.Bolts.Life: at least 0.24 long" })
      table.insert(cases, { function(s) s.Close.Rain.Life = { 0.3, 2 } end, "Close.Rain.Life: no longer than its Time" })
      table.insert(cases, { function(s) s.Close.Feathers.Life = 0.1 end, "Close.Feathers.Life: at least 0.24 long" })
      for _, c in ipairs(cases) do
        local s = copy(TEST)
        c[1](s)
        assert.is_true(has(tempest:Check(s, SKY), "Panel.Tempest." .. c[2]), c[2])
      end
    end)

    it("needs the part each part belongs to", function()
      local cases = {
        { function(s) s.Open.Pieces = nil end, "Open.Chrome: needs Pieces" },
        { function(s) s.Open.Pieces = nil end, "Open.Crest: needs Pieces" },
        { function(s) s.Open.Chrome = nil end, "Open.Flares: needs Chrome" },
        { function(s) s.Close.Sheet = nil end, "Close.Chrome: needs Sheet" },
        { function(s) s.Close.Sheet = nil end, "Close.Crest: needs Sheet" },
        { function(s) s.Close.Sheet = nil end, "Close.Tear: needs Sheet" },
        { function(s) s.Close.Tear = nil end, "Close.Sheet: needs Tear" },
        { function(s) s.Close.Storm = nil end, "Close.Bolts: needs Storm" },
        -- (a close is the sheet's: without one it would draw nothing)
        { function(s) s.Close = { Hide = 0.27, Vanish = { 0.12, 0.27 }, Rain = s.Close.Rain } end, "Close.Sheet: a table" },
      }
      for _, c in ipairs(cases) do
        local s = copy(TEST)
        c[1](s)
        assert.is_true(has(tempest:Check(s, SKY), "Panel.Tempest." .. c[2]), c[2])
      end
    end)

    it("refuses what the runtime cannot run: counts, columns, angles, shares, slices, bands, places, lives, "
      .. "non-finite numbers", function()
      local cases = {
        { function(s) s.Open.Gust.Count = tempest.MAX_GUSTS + 1 end, "Open.Gust.Count" },
        { function(s) s.Open.Gust.Width = 0 end, "Open.Gust.Width" },
        { function(s) s.Open.Gust.Length = 1.5 end, "Open.Gust.Length" },
        { function(s) s.Open.Pieces.Columns = 0 end, "Open.Pieces.Columns" },
        { function(s) s.Open.Pieces.Columns = 2.5 end, "Open.Pieces.Columns" },
        { function(s) s.Open.Pieces.Radius = 1.4 end, "Open.Pieces.Radius" },
        { function(s) s.Open.Pieces.Flip = 200 end, "Open.Pieces.Flip" },
        { function(s) s.Open.Pieces.Turns = -1 end, "Open.Pieces.Turns" },
        { function(s) s.Open.Feathers.Count = tempest.MAX_FEATHERS + 1 end, "Open.Feathers.Count" },
        { function(s) s.Open.Wisps.Count = 1.5 end, "Open.Wisps.Count" },
        { function(s) s.Open.Flares.Center = { X = "x", Y = 1 } end, "Open.Flares.Center.X" },
        { function(s) s.Open.Flares.Center = nil end, "Open.Flares.Center" },
        { function(s) s.Open.Crest.Size = 0 end, "Open.Crest.Size" },
        { function(s) s.Open.Crest.Sweep = 200 end, "Open.Crest.Sweep" },
        { function(s) s.Open.Crest.Small = { Y = "up" } end, "Open.Crest.Small.Y" },
        { function(s) s.Close.Crest.Full.X = 0 / 0 end, "Close.Crest.Full.X" },
        { function(s) s.Open.Crest.Glow.Size = 0 end, "Open.Crest.Glow.Size" },
        { function(s) s.Open.Chrome.Slice = { 24, 24, 24 } end, "Open.Chrome.Slice" },
        { function(s) s.Open.Chrome.Slice = { 130, 130, 24, 24 } end, "Open.Chrome.Slice" },
        { function(s) s.Open.Chrome.Small.Top = { Out = 4 } end, "Open.Chrome.Small.Top.Width" },
        { function(s) s.Open.Margin = -1 end, "Open.Margin" },
        { function(s) s.Close.Sheet.Columns = tempest.MAX_SHEET_COLS + 1 end, "Close.Sheet.Columns" },
        { function(s) s.Close.Storm.Count = tempest.MAX_CLOUDS + 1 end, "Close.Storm.Count" },
        { function(s) s.Close.Bolts.Count = tempest.MAX_BOLTS + 1 end, "Close.Bolts.Count" },
        { function(s) s.Close.Funnel.Count = 1 end, "Close.Funnel.Count" },
        { function(s) s.Close.Funnel.Top = 2 end, "Close.Funnel.Top" },
        { function(s) s.Close.Tear.Orbit = -1 end, "Close.Tear.Orbit" },
        { function(s) s.Close.Rain.Count = tempest.MAX_RAIN + 1 end, "Close.Rain.Count" },
        { function(s) s.Close.Rain.Slant = 95 end, "Close.Rain.Slant" },
        { function(s) s.Close.Debris.Count = tempest.MAX_DEBRIS + 1 end, "Close.Debris.Count" },
        { function(s) s.Close.Funnel.Alpha = 0 / 0 end, "Close.Funnel.Alpha" },
        { function(s) s.Close.Rain.Width = math.huge end, "Close.Rain.Width" },
        { function(s) s.Close.Tear.Time = { 0.3, 1 / 0 } end, "Close.Tear.Time" },
        { function(s) s.Open.Chrome.Studs.Small[2] = nil end, "Open.Chrome.Studs.Small: a list with no holes" },
        { function(s)
          local list = s.Close.Chrome.Studs.Small
          for k = #list + 1, tempest.MAX_STUDS + 1 do list[k] = copy(list[1]) end
        end, "Close.Chrome.Studs.Small: at most" },
        { function(s) s.Close.Chrome.Studs.Full[1].Point = "MIDDLE" end, "Close.Chrome.Studs.Full.1.Point" },
        { function(s) s.Open.Crest.Glow = nil end, "Open.Crest.Glow" },
        { function(s) s.Open.Pieces.Alpha = 0.5 end, "Open.Pieces.Alpha: 1" },
        { function(s) s.Close.Sheet.Alpha = 0.8 end, "Close.Sheet.Alpha: 1" },
      }
      for _, c in ipairs(cases) do
        local s = copy(TEST)
        c[1](s)
        assert.is_true(has(tempest:Check(s, SKY), "Panel.Tempest." .. c[2]), c[2])
      end
    end)

    it("needs what a run needs of each part, and art for every part it draws", function()
      local cases = {
        { function(s) s.Open.Gust.Texture = nil end, "Open.Gust.Texture" },
        { function(s) s.Open.Pieces.Columns = nil end, "Open.Pieces.Columns" },
        { function(s) s.Open.Flares.Glint = nil end, "Open.Flares.Glint" },
        { function(s) s.Open.Chrome.Glow = nil end, "Open.Chrome.Glow" },
        { function(s) s.Open.Chrome.Time = nil end, "Open.Chrome.Time" },
        { function(s) s.Open.Crest.Spark = nil end, "Open.Crest.Spark" },
        { function(s) s.Close.Funnel.Texture = nil end, "Close.Funnel.Texture" },
        { function(s) s.Close.Bolts.Flash = nil end, "Close.Bolts.Flash" },
        { function(s) s.Close.Tear.Time = nil end, "Close.Tear.Time" },
        { function(s) s.Close.Sheet.In = nil end, "Close.Sheet.In" },
        { function(s) s.Close.Debris.Life = nil end, "Close.Debris.Life" },
      }
      for _, c in ipairs(cases) do
        local s = copy(TEST)
        c[1](s)
        assert.is_true(has(tempest:Check(s, SKY), "Panel.Tempest." .. c[2]), c[2])
      end
    end)

    it("names a colour or texture its theme does not have, every one a part names", function()
      local s = copy(TEST)
      s.Open.Gust.Color = "Neon"
      s.Open.Chrome.Light = "Glare"
      s.Open.Flares.Glint = "Nothing"
      s.Open.Crest.Spark = "NoSpark"
      s.Close.Storm.Dark = "Pitch"
      s.Close.Bolts.Flash = "NoFlash"
      s.Close.Funnel.Ring = "NoRing"
      s.Close.Debris.Mote = "NoMote"
      local problems = tempest:Check(s, SKY)
      assert.is_true(has(problems, "Panel.Tempest.Open.Gust.Color: no color named Neon"))
      assert.is_true(has(problems, "Panel.Tempest.Open.Chrome.Light: no color named Glare"))
      assert.is_true(has(problems, "Panel.Tempest.Open.Flares.Glint: no texture named Nothing"))
      assert.is_true(has(problems, "Panel.Tempest.Open.Crest.Spark: no texture named NoSpark"))
      assert.is_true(has(problems, "Panel.Tempest.Close.Storm.Dark: no color named Pitch"))
      assert.is_true(has(problems, "Panel.Tempest.Close.Bolts.Flash: no texture named NoFlash"))
      assert.is_true(has(problems, "Panel.Tempest.Close.Funnel.Ring: no texture named NoRing"))
      assert.is_true(has(problems, "Panel.Tempest.Close.Debris.Mote: no texture named NoMote"))
      s = copy(TEST)
      s.Close.Funnel.Texture = "Interface\\Some\\swirl.png"
      assert.are.same({}, tempest:Check(s, SKY))
    end)

    it("names a colour or texture as BetterBags resolves it: the theme's own, else its Parent's, else Default's",
      function()
      local s = copy(TEST)
      s.Open.Gust.Color = "Lavender"
      local Default = LibStub("AceAddon-3.0"):GetAddon("BetterBags"):GetModule("SonataNext"):Resolve("Default")
      assert.is_not_nil(Default.Palette.Lavender)
      -- (the theme lacks it; BetterBags' Default has it)
      assert.is_false((has(tempest:Check(s, { Palette = PALETTE, Textures = TEXTURES }), "no color named Lavender")))
      s.Open.Gust.Color = "Nowhere"
      assert.is_true(has(tempest:Check(s, { Palette = PALETTE, Textures = TEXTURES }), "no color named Nowhere"))
    end)

    it("takes fewer textures than the cost ceiling for any data Check takes, by construction", function()
      assert.is_true(tempest.OPEN_MOST < 100, tostring(tempest.OPEN_MOST))
      assert.is_true(tempest.CLOSE_MOST < 164, tostring(tempest.CLOSE_MOST))
    end)

    it("lists in its key tables every key the shipped numbers give", function()
      for phase, P in pairs(SHIPPED) do
        local keys = phase == "Open" and tempest.OPEN_KEYS or tempest.CLOSE_KEYS
        for k, v in pairs(P) do
          assert.is_true(keys[k] == true, phase .. "." .. k)
          if type(v) == "table" and tempest.PART_KEYS[phase .. "." .. k] then
            for kk in pairs(v) do
              assert.is_true(tempest.PART_KEYS[phase .. "." .. k][kk] == true, phase .. "." .. k .. "." .. kk)
            end
          end
        end
      end
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme({ Palette = PALETTE, Textures = TEXTURES, Panel = { Fill = FILL } })
      assert.is_false(tempest:Opens())
      assert.is_false(tempest:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.is_true(tempest:Opens() and tempest:Closes())
      assert.are.equal(TEST.Open.Reveal[2], tempest:OpenTime())
      assert.are.equal(TEST.Open.Reveal[2], tempest:OpenLock())
      assert.are.equal(TEST.Close.Hide, tempest:CloseTime())
    end)

    it("knows when each phase's last part has gone, for a body given or the largest the screen holds: no run lingers "
      .. "past it", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        for seed = 1, 3 do
          for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 }, { 600, 400, 1 }, { 30, 20, 1 }, { 0, 0, 1 },
            { 4000, 3000, 1 } }) do
            -- (and a close of a sheet torn alone, its tear the last part)
            local s = shipped()
            if seed == 3 then
              s.Close.Storm, s.Close.Bolts, s.Close.Funnel, s.Close.Rain = nil, nil, nil, nil
              s.Close.Feathers, s.Close.Debris = nil, nil
              theme(s)
            end
            seeded(seed * 31)
            local panel = bodyOn("RIGHT", size[1], size[2], size[3])
            local run = tempest:Begin(panel, phase)
            local bound = tempest:ClearTime(phase, panel)
            assert.is_true(run.clear <= bound + 1e-9, string.format("%s %s x %s: lingers %.3f past %.3f", phase,
              size[2], size[1], run.clear, bound))
            if size[1] <= UIParent:GetHeight() and size[2] <= UIParent:GetWidth() then
              assert.is_true(run.clear <= tempest:ClearTime(phase) + 1e-9, phase .. " no body " .. size[2])
            end
            run:Draw(run.clear)
            for _, t in ipairs(run.taken) do
              assert.is_false(shown(t), phase .. " " .. tostring(t:GetTexture()))
            end
            if size[1] > 0 and size[2] > 0 then
              run:Draw(run.clear - 0.03)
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
    it("is over the screen, in the DIALOG strata at level 73, taking no mouse", function()
      local layer = tempest:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(73, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = tempest:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.is_false(t:IsShown())
          assert.are.equal(tempest:Layer(), t:GetParent())
        end
        run:Release()
      end
    end)
  end)

  describe("the gathering", function()
    it("shows the panel over its Reveal, none before", function()
      local run = tempest:Begin(panelOn(), "Open")
      local R = TEST.Open.Reveal
      assert.are.equal(0, run:Draw(0))
      assert.are.equal(0, run:Draw(R[1]))
      assert.is_true(near(run:Draw((R[1] + R[2]) / 2), 0.5))
      assert.are.equal(1, run:Draw(R[2]))
      run:Release()
    end)

    it("curls gust ribbons in from the outer side (a full bag's inner side) round the body's middle, lit from the "
      .. "start by time and gone by their Time's end", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, case in ipairs({ { panelOn(side), 1 }, { full(side), -1 } }) do
          local run = tempest:Begin(case[1], "Open")
          local G = TEST.Open.Gust
          assert.are.equal(G.Count, #run.gusts)
          assert.are.equal(case[2], run.source)
          run:Draw(0)
          for _, g in ipairs(run.gusts) do
            for _, t in ipairs(g.segs) do assert.is_false(shown(t)) end
          end
          -- (lit by FADE_TIME, never at once)
          run:Draw(0.03)
          local lit = 0
          for _, g in ipairs(run.gusts) do
            for _, t in ipairs(g.segs) do
              if shown(t) then lit = math.max(lit, alpha(t) / G.Alpha) end
            end
          end
          assert.is_true(lit > 0 and lit <= 0.03 / FT + 1e-6, tostring(lit))
          -- Each ribbon's head starts on the source side of the body's middle and ends near it.
          for _, g in ipairs(run.gusts) do
            local x0 = run:gustPoint(g, 0)
            local x1, y1 = run:gustPoint(g, 1)
            assert.is_true((x0 - run.cx) * case[2] > 0, "from the source side")
            assert.is_true(math.abs(x1 - run.cx) < run.w / 2 and math.abs(y1 - run.cy) < run.h / 2, "round the middle")
          end
          run:Draw(G.Time[2])
          for _, g in ipairs(run.gusts) do
            for _, t in ipairs(g.segs) do assert.is_false(shown(t)) end
          end
          run:Release()
        end
      end
    end)

    it("draws each ribbon as a strip whose segments share their corners", function()
      local run = tempest:Begin(panelOn(), "Open")
      run:Draw(0.25)
      for _, g in ipairs(run.gusts) do
        local prev
        for _, t in ipairs(g.segs) do
          if t:IsShown() then
            local uv, c = { t:GetTexCoord() }, corners(t)
            local at = {}
            for k = 1, 4 do at[k] = { c[k][1], c[k][2], uv[2 * k - 1] } end
            if prev then
              -- (the tail edge of this one is the head edge of the one before: the same two points)
              local shared = 0
              for _, p in ipairs(at) do
                for _, q in ipairs(prev) do
                  if near(p[1], q[1], 1e-6) and near(p[2], q[2], 1e-6) then shared = shared + 1 end
                end
              end
              assert.is_true(shared >= 2, "shared " .. shared)
            end
            prev = at
          end
        end
      end
      run:Release()
    end)

    it("tiles the window's cells at Tile from the screen's left as the fill does, on both sides, sharing their corners "
      .. "once landed", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = tempest:Begin(panelOn(side), "Open")
        run:Draw(TEST.Open.Pieces.Time[2])
        local seen = {}
        for _, c in ipairs(run.cells) do
          local cc, uv = corners(c.texture), { c.texture:GetTexCoord() }
          for k = 1, 4 do
            assert.is_true(near(uv[2 * k - 1], (cc[k][1] - L) / 200, 1e-6), side .. " u")
            assert.is_true(near(uv[2 * k], (T - cc[k][2]) / 200, 1e-6), side .. " v")
            local key = string.format("%.4f,%.4f", cc[k][1], cc[k][2])
            seen[key] = (seen[key] or 0) + 1
          end
          local l, r, b, tp = bounds(c.texture)
          assert.is_true(l >= L - 1e-6 and r <= L + 400 + 1e-6 and b >= 300 - 1e-6 and tp <= T + 1e-6)
        end
        -- (an inner corner of the lattice is shared by four cells)
        local four = 0
        for _, n in pairs(seen) do if n == 4 then four = four + 1 end end
        assert.is_true(four > 0)
        run:Release()
      end
    end)

    it("scatters the cells round the body and spirals them in on one rotation, faded in by time, landing exactly "
      .. "with no overshoot", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = tempest:Begin(panelOn(side), "Open")
        local P = TEST.Open.Pieces
        local spread, turning = 0, 0
        for _, c in ipairs(run.cells) do
          assert.is_true(c.land <= P.Time[2] + 1e-9 and c.from >= P.Time[1] - 1e-9)
          assert.is_true(c.land - c.from >= tempest.PANEL_FADE - 1e-9)
          local rx, ry = c.restX, c.restY
          local was, wasAng
          for when = c.from, c.land + 0.05, 0.005 do
            local x, y, a = run:cellAt(c, when)
            local d = math.sqrt((x - rx) ^ 2 + (y - ry) ^ 2)
            if was then assert.is_true(d <= was + 1e-6, "never past its place") end
            was = d
            if when <= c.from + 1e-9 then
              spread = math.max(spread, d)
              assert.is_true(a <= 1e-9, "unseen at its start")
            end
            if when > c.from and when < c.from + FT - 0.01 then assert.is_true(a < 1, "faded in by time") end
            local ang = math.atan2(y - run.cy, x - run.cx)
            if wasAng and d > 1 then
              local da = math.atan2(math.sin(ang - wasAng), math.cos(ang - wasAng))
              assert.is_true(da * run.spin >= -1e-6, "one rotation")
              turning = math.max(turning, math.abs(da))
            end
            wasAng = ang
          end
          local x, y, a = run:cellAt(c, c.land)
          -- (exactly its place: no float left of its flight)
          assert.are.equal(rx, x)
          assert.are.equal(ry, y)
          assert.is_true(near(a, 1, 1e-9))
        end
        assert.is_true(spread > 100, "scattered " .. spread)
        assert.is_true(turning > 0, "turning")
        run:Release()
      end
    end)

    it("turns the cells upright and flips them back to face the viewer as they land", function()
      local run = tempest:Begin(panelOn(), "Open")
      local turned, flipped = false, false
      for _, c in ipairs(run.cells) do
        local _, _, _, spin, flip = run:cellAt(c, c.from)
        if math.abs(spin) > 0.3 then turned = true end
        if math.abs(flip) > 0.3 then flipped = true end
        local _, _, _, spin1, flip1 = run:cellAt(c, c.land)
        assert.are.equal(0, spin1)
        assert.are.equal(0, flip1)
      end
      assert.is_true(turned and flipped)
      run:Release()
    end)

    it("lands the outer cells and those the wind reaches first earlier: a wave the way it blows", function()
      local run = tempest:Begin(panelOn(), "Open")
      local first, last = math.huge, -math.huge
      local upwind, downwind
      for _, c in ipairs(run.cells) do
        if c.restX * run.source > (upwind and upwind.restX * run.source or -math.huge) then upwind = c end
        if c.restX * run.source < (downwind and downwind.restX * run.source or math.huge) then downwind = c end
        first, last = math.min(first, c.land), math.max(last, c.land)
      end
      assert.is_true(upwind.land < downwind.land)
      assert.is_true(last - first > 0.05)
      run:Release()
    end)

    it("whirls feathers and wisps in on the vortex and dissipates them by time, inside the room", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = tempest:Begin(panelOn(side), "Open")
        assert.are.equal(TEST.Open.Feathers.Count, #run.feathers)
        assert.are.equal(TEST.Open.Wisps.Count, #run.wisps)
        for _, list in ipairs({ run.feathers, run.wisps }) do
          for _, p in ipairs(list) do
            local _, _, a0 = run:whirlAt(p, p.born)
            local _, _, a1 = run:whirlAt(p, p.born + p.life)
            assert.are.equal(0, a0)
            assert.are.equal(0, a1)
            local x0, y0 = run:whirlAt(p, p.born)
            local x1, y1 = run:whirlAt(p, p.born + p.life * 0.9)
            local d0 = math.sqrt((x0 - run.cx) ^ 2 + (y0 - run.cy) ^ 2)
            local d1 = math.sqrt((x1 - run.cx) ^ 2 + (y1 - run.cy) ^ 2)
            assert.is_true(d1 < d0, "in toward the middle")
          end
        end
        for when = 0, run.clear, 0.01 do
          run:Draw(when)
          inside(run, side .. " " .. when)
        end
        run:Release()
      end
    end)

    it("frames the window where the rest chrome lies, lighting it by a gust run round it once the way its current "
      .. "flows, from the outer top corner (a full bag's from its bottom band's outer end)", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, small in ipairs({ true, false }) do
          local run = tempest:Begin(panelOn(side, 1, nil, small), "Open")
          local R = run.frameRect
          assert.is_true(near(R.l, L - 16) and near(R.t, T + 16))
          assert.is_true(near(R.r, L + 400 + 16))
          -- Each piece lit as the gust passes it: in order along the frame from the top outer corner.
          local list = {}
          for _, q in ipairs(run.frame.pieces) do table.insert(list, q) end
          table.sort(list, function(a, b) return a.d < b.d end)
          for k = 2, #list do assert.is_true(list[k].pass >= list[k - 1].pass - 1e-9) end
          local C = TEST.Open.Chrome.Time
          for _, q in ipairs(list) do
            assert.is_true(q.pass >= C[1] - 1e-9 and q.pass + FT <= C[2] + 1e-9)
            run:Draw(q.pass)
            assert.is_false(shown(q.texture))
            run:Draw(q.pass + FT)
            assert.is_true(near(alpha(q.texture), 1, 1e-6))
          end
          -- The first piece lit is at the outer top corner (a full bag's at its bottom's outer end); then down the
          -- outer side and along the bottom toward the inner side (the current's way); the top's last.
          local first, last = list[1], list[#list]
          assert.is_true(first.x >= run.cx)
          assert.is_true((first.y >= run.cy) == small, "starts at the top on a small bag, the bottom on a full one")
          assert.is_true(last.y >= run.cy and last.x >= run.cx, "ends at the top toward the outer side")
          run:Release()
        end
      end
    end)

    it("runs the frame's light within TRAVEL_SPEED, starting nearer on a frame too long for its time", function()
      local s = copy(TEST)
      s.Open.Chrome.Time = { 0.32, 0.66 }
      theme(s)
      local run = tempest:Begin(bodyOn("RIGHT", 1000, 458), "Open")
      assert.is_true(run.lightFrom > 0)
      corneredSpeed(run, 0.3, 0.7, 0.004, 1, "light")
      run:Release()
    end)

    it("lights the crest's windstone where the rest ornaments put its glow and glint, both phases, both sides",
      function()
      local Cr = TEST.Open.Crest
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        -- (a full bag: its crest on the body, its lights not giving way to the panel's)
        local open = tempest:Begin(bodyOn(side, 1000, 458, 1, false, 1000, 1100), "Open")
        local close = tempest:Begin(bodyOn(side, 1000, 458, 1, false, 1000, 1100), "Close")
        local mid = side == "LEFT" and 1000 + 458 - Cr.Full.X or 1000 + Cr.Full.X
        local stone = mid + (side == "LEFT" and 3 or -3)
        local base = 1100 + Cr.Full.Y
        open:Draw(Cr.Time[2] + 0.15)
        close:Draw(TEST.Close.Sheet.In[2])
        for _, t in ipairs({ open.crest.halo, open.crest.spark, close.crest.halo[1], close.crest.shine[1] }) do
          assert.is_true(shown(t))
          local x, y = middle(t)
          assert.is_true(near(x, stone, 1e-6) and near(y, base + 48, 1e-6), string.format("%s %.3f %.3f", side, x, y))
        end
        open:Release()
        close:Release()
      end
    end)

    it("carries the frame's spans (its current) and rest pieces where the rest ornaments put them, the spans' art "
      .. "repeating every Tile from their inner end or top, both phases, mirrored on the left", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = tempest:Begin(panelOn(side, 1, nil, true), phase)
          run:Draw(phase == "Open" and TEST.Open.Away[1] or TEST.Close.Sheet.In[2])
          local list = phase == "Open" and run.studs or run.pieces
          local tops, kinds = {}, {}
          for _, p in ipairs(list) do
            kinds[p.kind] = (kinds[p.kind] or 0) + 1
            if p.kind == "span" and p.side == "top" then table.insert(tops, p) end
          end
          assert.is_true((kinds.span or 0) >= 4, phase .. " spans")
          assert.are.equal(#TEST.Open.Chrome.Studs.Small, kinds.stud)
          -- The top span: from 8 past the inner corner to 8 short of the outer, the body's top to 16 above it.
          local l, r = math.huge, -math.huge
          for _, p in ipairs(tops) do
            local t = p.texture
            assert.is_true(shown(t))
            assert.are.equal("REPEAT", t._wrapH)
            local cl, cr, cb, ct = bounds(t)
            l, r = math.min(l, cl), math.max(r, cr)
            assert.is_true(near(cb, T, 1e-6) and near(ct, T + 16, 1e-6))
            local cc, uv = corners(t), { t:GetTexCoord() }
            for k = 1, 4 do
              -- (u along from the inner end, on the screen's right on the left side)
              local fromInner = side == "LEFT" and (L + 400 - 8) - cc[k][1] or cc[k][1] - (L + 8)
              assert.is_true(near(uv[2 * k - 1], fromInner / 128, 1e-6), side .. " " .. phase)
            end
          end
          assert.is_true(near(l, L + 8, 1e-6) and near(r, L + 400 - 8, 1e-6))
          run:Release()
        end
      end
    end)

    it("flares a windstone only at banded corners, on the medallion, after the gust has lit that corner", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, case in ipairs({ { panelOn(side, 1, nil, true), 4 }, { full(side), 2 } }) do
          local run = tempest:Begin(case[1], "Open")
          assert.are.equal(case[2], #run.flares)
          local R = run.frameRect
          for _, f in ipairs(run.flares) do
            assert.is_true(f.corner:find("INNER") ~= nil or case[2] == 4)
            -- (the medallion's middle: 4 out of the body's corner)
            local bx = f.corner:find("INNER") and run.bodyLeft or run.right
            local by = f.corner:find("TOP") and run.bodyTop or run.bottom
            assert.is_true(near(math.abs(f.x - bx), 4, 1e-6) and near(math.abs(f.y - by), 4, 1e-6))
            assert.is_true(f.born >= f.piece.pass + FT - 1e-9)
            run:Draw(f.born + 0.1)
            if shown(f.flash) then
              local mx, my = middle(f.flash)
              assert.is_true(near(mx, run:screenX(f.x), 1e-6) or not f.turns)
              assert.is_true(near(my, f.y, 1e-6) or not f.turns)
            end
          end
          run:Release()
          assert.is_true(R ~= nil)
        end
      end
    end)

    it("lights nothing over the world before it lands but the gust and the frame's light: flares after their "
      .. "corner, the crest's lights after it lands", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, panel in ipairs({ panelOn(side, 1, nil, true), full(side) }) do
          local run = tempest:Begin(panel, "Open")
          local ok = {}
          for _, g in ipairs(run.gusts) do for _, t in ipairs(g.segs) do ok[t] = true end end
          for _, t in ipairs(run.light) do ok[t] = true end
          local rested = {}
          for _, p in ipairs(run.studs) do rested[p.texture] = p end
          for when = 0, run.clear, 0.005 do
            run:Draw(when)
            for _, t in ipairs(run.taken) do
              if shown(t) and t:GetBlendMode() == "ADD" and not ok[t] then
                local fine = false
                for _, f in ipairs(run.flares) do
                  if (t == f.flash or t == f.glint) and when >= f.piece.pass + FT - 1e-9 then fine = true end
                end
                if rested[t] and when >= rested[t].pass - 1e-9 then fine = true end
                local K = run.crest
                if K and (t == K.halo or t == K.spark) and when >= TEST.Open.Crest.Time[2] - 1e-9 then fine = true end
                assert.is_true(fine, string.format("%s lit at %.3f", tostring(t:GetTexture()), when))
              end
            end
          end
          run:Release()
        end
      end
    end)

    it("swoops the crest in on a curling arc and lands it exactly on its rest place, small and full, at any width, "
      .. "on either side, with no jump as the panel's own takes over", function()
      local Cr = TEST.Open.Crest
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, case in ipairs({ { 216, 300, true }, { 300, 300, true }, { 458, 1000, false } }) do
          local w, h, small = case[1], case[2], case[3]
          local run = tempest:Begin(bodyOn(side, h, w, 1, small, 800, 900), "Open")
          local place = small and Cr.Small or Cr.Full
          local inner = side == "LEFT" and 800 + w or 800
          local wantX = side == "LEFT" and inner - place.X or inner + place.X
          local wantB = 900 + place.Y
          local K = run.crest
          for _, when in ipairs({ Cr.Time[2], TEST.Open.Reveal[1], TEST.Open.Away[1] }) do
            run:Draw(when)
            local l, r, b, tp = bounds(K.texture)
            if near(tp - b, Cr.Size, 1e-6) then
              assert.is_true(near((l + r) / 2, wantX, 1e-6), string.format("%s %d x: %.3f, %.3f", side, w,
                (l + r) / 2, wantX))
              assert.is_true(near(b, wantB, 1e-6), string.format("%s %d base", side, w))
            else
              -- (cut by the screen's top: its middle still there)
              assert.is_true(near(b, wantB, 1e-6) or near(tp, UIParent:GetHeight(), 1e-6))
            end
          end
          -- Off its place before it lands, along a curl.
          local x0, y0 = run:crestAt(Cr.Time[1])
          local xm, ym = run:crestAt((Cr.Time[1] + Cr.Time[2]) / 2)
          assert.is_true(math.abs(x0) + math.abs(y0) > 1, "from off its place")
          assert.is_true(math.abs(xm) + math.abs(ym) > 0)
          run:Release()
        end
      end
    end)

    it("flashes the crest's windstone at its landing, fully before Reveal, and gives its lights way over Reveal where "
      .. "it stands over the world", function()
      local run = tempest:Begin(panelOn("RIGHT", 1, nil, true), "Open")
      local K, Cr, R = run.crest, TEST.Open.Crest, TEST.Open.Reveal
      local peak = 0
      for when = Cr.Time[2], R[1], 0.005 do
        run:Draw(when)
        if shown(K.spark) then peak = math.max(peak, alpha(K.spark)) end
      end
      local own = run.own[K.spark]
      assert.is_true(near(peak, own, 1e-6), tostring(peak))
      for when = R[1], R[2], 0.01 do
        run:Draw(when)
        local give = 1 - smooth(R[1], R[2], when)
        for _, t in ipairs({ K.halo, K.spark }) do
          if shown(t) then
            assert.is_true(alpha(t) <= give * (run.own[t] or 1) + 1e-6, string.format("at %.2f", when))
          end
        end
      end
      run:Release()
    end)

    it("fades its parts over Away, nothing left by its end", function()
      local run = tempest:Begin(panelOn(), "Open")
      local A = TEST.Open.Away
      run:Draw(A[1])
      for _, c in ipairs(run.cells) do assert.is_true(near(alpha(c.texture), 1, 1e-6)) end
      run:Draw((A[1] + A[2]) / 2)
      for _, c in ipairs(run.cells) do assert.is_true(near(alpha(c.texture), 0.5, 1e-6)) end
      run:Draw(A[2])
      for _, t in ipairs(run.taken) do assert.is_false(shown(t)) end
      run:Release()
    end)

    it("draws the mirror image on a panel on the left of the screen", function()
      seeded(5)
      local right = tempest:Begin(panelOn("RIGHT"), "Open")
      seeded(5)
      local left = tempest:Begin(panelOn("LEFT"), "Open")
      assert.are.equal(#right.taken, #left.taken)
      for _, when in ipairs({ 0.1, 0.3, 0.5 }) do
        right:Draw(when)
        left:Draw(when)
        for k, c in ipairs(right.cells) do
          local d = left.cells[k]
          assert.are.equal(c.texture:IsShown(), d.texture:IsShown())
          if c.texture:IsShown() then
            local x1, y1 = middle(c.texture)
            local x2, y2 = middle(d.texture)
            assert.is_true(near(x1, 2400 - x2, 1e-6) and near(y1, y2, 1e-6), string.format("%.3f %.3f", x1, x2))
          end
        end
      end
      right:Release()
      left:Release()
    end)
  end)

  describe("the cyclone", function()
    it("fades the panel over Vanish and hides it at Hide; its first frame is the panel at rest", function()
      local run = tempest:Begin(panelOn(), "Close")
      assert.are.equal(1, run:Draw(0))
      for _, t in ipairs(run.taken) do assert.is_false(shown(t)) end
      assert.is_true(near(run:Draw(0.195), 0.5))
      assert.are.equal(0, run:Draw(TEST.Close.Hide))
      run:Release()
    end)

    it("lays the body's art over the panel over In, tiled at Tile as the fill, its frame and crest where they rest, "
      .. "and moves nothing before Vanish's end", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = tempest:Begin(panelOn(side, 1, nil, true), "Close")
        run:Draw(TEST.Close.Sheet.In[2])
        local rest = {}
        for _, p in ipairs(run.pieces) do
          assert.is_true(shown(p.texture), p.kind)
          rest[p] = corners(p.texture)
          if p.kind == "cell" then
            local cc, uv = corners(p.texture), { p.texture:GetTexCoord() }
            for k = 1, 4 do
              assert.is_true(near(uv[2 * k - 1], (cc[k][1] - L) / 200, 1e-6))
              assert.is_true(near(uv[2 * k], (T - cc[k][2]) / 200, 1e-6))
            end
          end
        end
        for when = TEST.Close.Sheet.In[2], TEST.Close.Vanish[2], 0.01 do
          run:Draw(when)
          for _, p in ipairs(run.pieces) do
            local c = corners(p.texture)
            for k = 1, 4 do
              assert.is_true(near(c[k][1], rest[p][k][1], 1e-9) and near(c[k][2], rest[p][k][2], 1e-9))
            end
          end
        end
        -- Every other part dark until then.
        local sheet = {}
        for _, p in ipairs(run.pieces) do sheet[p.texture] = true end
        for _, l in ipairs({ run.crest and run.crest.halo or {}, run.crest and run.crest.shine or {} }) do
          for _, t in ipairs(l) do sheet[t] = true end
        end
        run:Draw(TEST.Close.Vanish[2] - 0.001)
        for _, t in ipairs(run.taken) do
          if not sheet[t] then assert.is_false(shown(t), tostring(t:GetTexture())) end
        end
        run:Release()
      end
    end)

    it("rolls torn storm clouds in across the room's top, darkening, inside the room on a full bag too", function()
      for _, panel in ipairs({ panelOn(), full("RIGHT"), full("LEFT") }) do
        local run = tempest:Begin(panel, "Close")
        local S = TEST.Close.Storm
        assert.are.equal(S.Count, #run.clouds)
        local l, r, b, tp = room(run)
        local lumas = {}
        for _, when in ipairs({ S.Time[1] + 0.2, S.Time[1] + 0.7 }) do
          run:Draw(when)
          local sum = 0
          for _, c in ipairs(run.clouds) do
            assert.is_true(shown(c.texture))
            local cl, cr, cb, ct = bounds(c.texture)
            assert.is_true(cl >= l - 1e-6 and cr <= r + 1e-6 and ct <= tp + 1e-6 and cb >= b - 1e-6)
            assert.is_true(cb > (tp + b) / 2, "across the top")
            local rr, gg, bb = c.texture:GetVertexColor()
            sum = sum + luma(rr, gg, bb)
          end
          table.insert(lumas, sum)
        end
        assert.is_true(lumas[2] < lumas[1], "darkening")
        run:Release()
      end
    end)

    it("strikes lightning inside the room, each flash a ramp of at least FADE_TIME up and down", function()
      local run = tempest:Begin(panelOn(), "Close")
      local B = TEST.Close.Bolts
      assert.are.equal(B.Count, #run.bolts)
      local l, r, b, tp = room(run)
      for _, bolt in ipairs(run.bolts) do
        assert.is_true(bolt.born >= B.Time[1] - 1e-9 and bolt.born + bolt.life <= B.Time[2] + 1e-9)
        for _, t in ipairs({ bolt.texture, bolt.flash }) do
          run:Draw(bolt.born + FT * 0.5)
          assert.is_true(alpha(t) <= 0.5 * run.own[t] + 1e-6)
          run:Draw(bolt.born + bolt.life / 2)
          assert.is_true(shown(t))
          within(t, l, r, b, tp, "bolt")
          run:Draw(bolt.born + bolt.life - FT * 0.5)
          assert.is_true(alpha(t) <= 0.5 * run.own[t] + 1e-6)
        end
      end
      run:Release()
    end)

    it("stands a funnel of swirling rings over the body's middle, wider toward the top, scrolled sideways on art that "
      .. "repeats, inside the room", function()
      for _, panel in ipairs({ panelOn(), full("RIGHT") }) do
        local run = tempest:Begin(panel, "Close")
        local F = TEST.Close.Funnel
        assert.are.equal(F.Count, #run.rings)
        local mid = (F.Time[1] + F.Time[2]) / 2
        run:Draw(mid)
        local was
        local l, r, b, tp = room(run)
        for _, ring in ipairs(run.rings) do
          local t = ring.texture
          assert.are.equal("REPEAT", t._wrapH)
          assert.is_true(shown(t))
          within(t, l, r, b, tp, "ring")
          local cl, cr, cb = bounds(t)
          if was then
            assert.is_true(cb > was[2], "stacked upward")
            assert.is_true(cr - cl >= was[1] - 1e-6, "wider toward the top")
          end
          was = { cr - cl, cb }
        end
        local u1 = ({ run.rings[1].texture:GetTexCoord() })[1]
        run:Draw(mid + 0.05)
        local u2 = ({ run.rings[1].texture:GetTexCoord() })[1]
        assert.is_false(near(u1, u2, 1e-6), "scrolling")
        run:Release()
      end
    end)

    it("tears the pieces off outer and top first, each its own, orbiting the funnel's axis on one rotation, "
      .. "tumbling, flung out and faded by time before the room's edge, all gone by the tear's end", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = tempest:Begin(panelOn(side, 1, nil, true), "Close")
        local Tr = TEST.Close.Tear
        local top, low
        local spins = {}
        for _, p in ipairs(run.pieces) do
          assert.is_true(p.tear >= Tr.Time[1] - 1e-9 and p.tear <= Tr.Time[1] + Tr.Stagger + 1e-9)
          assert.is_true(p.stop <= Tr.Time[2] + 1e-9)
          if p.kind == "cell" then
            if top == nil or p.y0 > top.y0 then top = p end
            if low == nil or p.y0 < low.y0 then low = p end
          end
          spins[string.format("%.4f", p.spin)] = true
          local _, _, a = run:pieceAt(p, p.stop)
          assert.are.equal(0, a)
          -- (faded evenly by time: at least FADE_TIME from full to nothing)
          local _, _, a2 = run:pieceAt(p, p.stop - FT)
          local _, _, a3 = run:pieceAt(p, p.stop - FT / 2)
          assert.is_true(a2 > 0 and a3 > 0 and a3 < 1, string.format("%.3f %.3f", a2, a3))
        end
        assert.is_true(top.tear < low.tear, "top first")
        local n = 0
        for _ in pairs(spins) do n = n + 1 end
        assert.is_true(n > #run.pieces / 2, "each its own")
        -- Round the axis one way, while it orbits.
        local orbiting = 0
        for _, p in ipairs(run.pieces) do
          if not p.still then
            local was
            for when = p.tear, p.fling, 0.005 do
              local _, _, _, theta = run:pieceAt(p, when)
              if was then assert.is_true((theta - was) * run.spin >= -1e-9) end
              was = theta
            end
            orbiting = orbiting + 1
          end
        end
        assert.is_true(orbiting > #run.pieces / 2, "orbiting " .. orbiting)
        for when = 0, run.clear, 0.01 do
          run:Draw(when)
          inside(run, side .. " " .. when)
        end
        run:Release()
      end
    end)

    -- Asked: "a howling cyclone tearing it apart and flinging the pieces off into a storm": each flung piece leaves the
    -- window at full strength, outward on its own side and up, before it fades.
    it("flings torn pieces out of the window, outward and up into the storm, at full strength as they leave it, small "
      .. "bags and a full bag (toward its inner side)", function()
      local s = shipped()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, panel in ipairs({ panelOn(side, 1, nil, true), bodyOn(side, 210, 151.2, 0.7, true, 600, 700),
          full(side) }) do
          local run = tempest:Begin(panel, "Close")
          local flung, outward, out, up = 0, 0, 0, 0
          for _, p in ipairs(run.pieces) do
            if not p.still then
              flung = flung + 1
              local xf, yf = run:pieceAt(p, p.fling)
              local xs, ys, a = run:pieceAt(p, p.stop - p.fade)
              assert.is_true(near(a, 1, 1e-9))
              if (xs - xf) * p.toward > 0 then outward = outward + 1 end
              -- (its middle past the body's side it was flung toward)
              if (p.toward < 0 and xs < run.bodyLeft) or (p.toward > 0 and xs > run.right) then out = out + 1 end
              if ys > yf then up = up + 1 end
              -- (with room both ways, flung the way it is on as it leaves its orbit)
              if p.free and math.abs(xf - run.cx) > 0.1 * run.w then
                assert.are.equal(xf > run.cx and 1 or -1, p.toward)
              end
            end
          end
          local what = string.format("%s %.0f: %d flung of %d, %d outward, %d out, %d up", side, run.w, flung,
            #run.pieces, outward, out, up)
          assert.is_true(flung >= 0.6 * #run.pieces, what)
          assert.is_true(outward >= 0.9 * flung, what)
          -- (every one: none creeps out and fades inside the window)
          assert.is_true(out == flung, what)
          if run.yt > run.bodyTop + 1 then assert.is_true(up >= 0.6 * flung, what) end
          run:Release()
        end
      end
      assert.is_true(s.Close.Margin >= 240)
    end)

    it("throws each flung piece over a few frames: its speed never jumps as it leaves its orbit", function()
      shipped()
      local run = tempest:Begin(panelOn("RIGHT", 1, nil, true), "Close")
      local checked = 0
      for _, p in ipairs(run.pieces) do
        if not p.still and p.fling - p.tear > 0.01 then
          local h = 0.002
          local x0, y0 = run:pieceAt(p, p.fling - 2 * h)
          local x1, y1 = run:pieceAt(p, p.fling - h)
          local x2, y2 = run:pieceAt(p, p.fling + h)
          local x3, y3 = run:pieceAt(p, p.fling + 2 * h)
          local jump = math.sqrt(((x3 - x2) - (x1 - x0)) ^ 2 + ((y3 - y2) - (y1 - y0)) ^ 2) / h
          local kick = math.sqrt((p.kx or 0) ^ 2 + (p.ky or 0) ^ 2)
          assert.is_true(jump < 0.2 * kick + 50, string.format("%.0f against a throw of %.0f", jump, kick))
          checked = checked + 1
        end
      end
      assert.is_true(checked > 10)
      run:Release()
    end)

    it("blows a piece the room's edge holds (too near it to orbit or tumble) off flat, out past the body's edge before "
      .. "it fades: full bags on both sides, small bags against the screen's top and bottom, several draws", function()
      shipped()
      for seed = 1, 3 do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          local panels = { { full(side), true } }
          for _, top in ipairs({ SH, 210 }) do
            table.insert(panels, { { side = side, BodyRect = function() return 600, top, 210, 151.2, 0.7 end,
              IsSmall = function() return true end }, false })
          end
          for _, case in ipairs(panels) do
            seeded(seed * 17)
            local run = tempest:Begin(case[1], "Close")
            local flat = 0
            for _, p in ipairs(run.pieces) do
              if p.flat then
                flat = flat + 1
                local xs, _, a = run:pieceAt(p, p.stop - p.fade)
                assert.is_true(near(a, 1, 1e-9))
                assert.is_true((p.toward < 0 and xs < run.bodyLeft) or (p.toward > 0 and xs > run.right),
                  string.format("seed %d %s %s %s at %.0f, body %.0f to %.0f", seed, side, p.kind, tostring(p.side),
                    xs, run.bodyLeft, run.right))
              end
            end
            if case[2] then assert.is_true(flat > 0, "a full bag's edge pieces are blown off flat") end
            -- (hardly any left to fade where they rest)
            local still = 0
            for _, p in ipairs(run.pieces) do if p.still then still = still + 1 end end
            assert.is_true(still <= 0.05 * #run.pieces, string.format("seed %d %s: %d of %d left where they rest",
              seed, side, still, #run.pieces))
            run:Release()
          end
        end
      end
    end)

    it("tumbles torn pieces in three dimensions, lit from the top left of the screen on both sides, never mirrored",
      function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = tempest:Begin(panelOn(side), "Close")
        -- Torn pieces tumble: their normals turn from the viewer and back.
        local tumbling = 0
        for _, p in ipairs(run.pieces) do
          local least = 1
          for when = p.tear, p.stop, 0.02 do
            local n = run:shadeAt(p, when)
            least = math.min(least, n[3])
          end
          if least < 0.5 then tumbling = tumbling + 1 end
        end
        assert.is_true(tumbling > #run.pieces / 2, "tumbling " .. tumbling)
        -- A piece turned toward the top left of the screen is lit more than one turned as far the other way, on both
        -- sides: the light is the screen's (n the normal of the side seen: x right, y up, toward the viewer).
        local compared = 0
        for phi = 0.15, 1.2, 0.15 do
          for beta = 0, math.pi, math.pi / 8 do
            local n1, b1 = run:normal(phi, beta)
            local n2, b2 = run:normal(-phi, beta)
            local k1, k2 = n1[2] - n1[1], n2[2] - n2[1]
            if math.abs(k1 - k2) > 0.2 then
              compared = compared + 1
              assert.is_true((k1 > k2) == (b1 > b2) or near(b1, b2, 1e-9), string.format("%s %.2f %.2f: %.3f %.3f",
                side, phi, beta, b1, b2))
              assert.is_true(math.abs(b1 - b2) > 1e-3, "lit differently")
            end
          end
        end
        assert.is_true(compared > 10)
        -- The same tumble on the other side is seen mirrored: its normal across turned over, its light by the screen's.
        local other = tempest:Begin(panelOn(side == "RIGHT" and "LEFT" or "RIGHT"), "Close")
        local differ = false
        for phi = 0.3, 1.2, 0.3 do
          local n1, b1 = run:normal(phi, 0.4)
          local n2, b2 = other:normal(phi, 0.4)
          assert.is_true(near(n1[1], -n2[1], 1e-9) and near(n1[2], n2[2], 1e-9))
          if not near(b1, b2, 1e-6) then differ = true end
        end
        assert.is_true(differ, "lit by the screen's light, not mirrored with the panel")
        other:Release()
        run:Release()
      end
    end)

    it("slants the rain with the wind, inside the room, faded in and out by time", function()
      local run = tempest:Begin(panelOn(), "Close")
      local Ra = TEST.Close.Rain
      assert.are.equal(Ra.Count, #run.rain)
      for _, p in ipairs(run.rain) do
        local x0, y0, a0 = run:rainAt(p, p.born)
        local x1, y1, a1 = run:rainAt(p, p.born + p.life)
        assert.are.equal(0, a0)
        assert.are.equal(0, a1)
        assert.is_true(y1 < y0 and (x1 - x0) * run.wind > 0, "falling with the wind")
      end
      run:Release()
    end)

    it("whips feathers and debris round the funnel's axis on its rotation, inside the room", function()
      for _, panel in ipairs({ panelOn(), full("LEFT") }) do
        local run = tempest:Begin(panel, "Close")
        assert.are.equal(TEST.Close.Feathers.Count, #run.feathers)
        assert.are.equal(TEST.Close.Debris.Count, #run.debris)
        for _, list in ipairs({ run.feathers, run.debris }) do
          for _, p in ipairs(list) do
            local was
            for when = p.born, p.born + p.life, 0.01 do
              local _, _, a, theta = run:orbitAt(p, when)
              if was then assert.is_true((theta - was) * run.spin >= -1e-9) end
              was = theta
              assert.is_true(a >= 0 and a <= 1)
            end
          end
        end
        run:Release()
      end
    end)

    it("draws every part at the panel's strength as it began: every texture shown", function()
      for _, strength in ipairs({ 1, 0.5 }) do
        local run = tempest:Begin(panelOn("RIGHT", 1, strength), "Close")
        for when = 0, run.clear, 0.01 do
          run:Draw(when)
          for _, t in ipairs(run.taken) do
            if shown(t) then
              assert.is_true(alpha(t) <= strength * (run.own[t] or 1) + 1e-6, string.format("%s at %.2f: %.3f",
                tostring(t:GetTexture()), when, alpha(t)))
            end
          end
        end
        run:Release()
      end
    end)

    it("cross-fades a small bag's crest lights with the panel as it vanishes: the two together as at rest", function()
      local run = tempest:Begin(panelOn("RIGHT", 1, nil, true), "Close")
      local K = run.crest
      local V = TEST.Close.Vanish
      for when = 0, V[2], 0.01 do
        local panel = run:Draw(when)
        for _, t in ipairs(K.halo) do
          if t:IsShown() then
            assert.is_true(near(alpha(t) / run.own[t] + panel, 1, 1e-6), string.format("at %.2f", when))
          end
        end
      end
      run:Release()
    end)

    -- (the crest's windstone glint: the panel's own, uncovered by the engine's crest, and the engine's, together)
    it("keeps a small bag's crest windstone lit as the sheet comes over it: its shine comes with the crest", function()
      local run = tempest:Begin(panelOn("RIGHT", 1, nil, true), "Close")
      local K = run.crest
      local V = TEST.Close.Vanish
      for when = 0, V[2] + 1e-9, 0.01 do
        local panel = run:Draw(when)
        local covered = K.piece.texture:IsShown() and alpha(K.piece.texture) or 0
        local shine = shown(K.shine[1]) and alpha(K.shine[1]) / run.own[K.shine[1]] or 0
        local seen = panel * (1 - covered) + shine
        assert.is_true(seen > 0.9, string.format("at %.2f: %.3f", when, seen))
      end
      run:Release()
    end)

    it("lights the torn crest as long as it shows: its lights at its own strength, by how far it faces the viewer",
      function()
      for _, panel in ipairs({ panelOn("RIGHT", 1, nil, true), full("RIGHT"), panelOn("LEFT", 1, nil, true) }) do
        local run = tempest:Begin(panel, "Close")
        local K = run.crest
        local lit = false
        for when = TEST.Close.Vanish[2], K.piece.stop, 0.01 do
          run:Draw(when)
          local ca = K.piece.texture:IsShown() and alpha(K.piece.texture) / run.own[K.piece.texture] or 0
          -- (its windstone on its face: none seen edge on or from behind)
          local phi = select(6, run:pieceAt(K.piece, when))
          local facing = math.max(math.cos(phi), 0)
          local s = K.shine[1]
          local sa = shown(s) and alpha(s) / run.own[s] or 0
          assert.is_true(near(sa, ca * facing, 1e-6), string.format("%.2f: shine %.3f, crest %.3f facing %.3f", when,
            sa, ca, facing))
          if when > K.piece.tear + 0.1 and sa > 0.3 then lit = true end
          local h = K.halo[1]
          local ha = shown(h) and alpha(h) / run.own[h] or 0
          assert.is_true(ha <= ca * facing + 1e-6, string.format("%.2f: glow %.4f, crest %.4f facing %.4f", when, ha,
            ca, facing))
        end
        assert.is_true(lit or K.piece.stop < K.piece.tear + 0.2, "lit as it flies")
        run:Release()
      end
    end)

    it("keeps lights the room cuts at rest (a crest past the screen's top) where they rest, fading them from the tear",
      function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = tempest:Begin({ side = side, BodyRect = function() return 600, SH - 40, 210, 151.2, 0.7 end,
          IsSmall = function() return true end }, "Close")
        local K = run.crest
        assert.is_false(K.lightsInside)
        local tear = K.piece.tear
        run:Draw(tear)
        local rest = {}
        for _, t in ipairs({ K.halo[1], K.shine[1] }) do
          if shown(t) then rest[t] = { middle(t) } end
        end
        assert.is_true(next(rest) ~= nil, "lit at rest, cut by the screen")
        for when = tear, tear + 3 * FT, 0.01 do
          run:Draw(when)
          for t, at in pairs(rest) do
            if shown(t) then
              local x, y = middle(t)
              assert.is_true(near(x, at[1], 1e-6) and near(y, at[2], 1e-6), "where it rests")
              local fade = 1 - math.max(0, math.min(1, (when - tear) / (2 * FT)))
              assert.is_true(alpha(t) <= fade * run.own[t] + 1e-6, string.format("%.2f", when))
            end
          end
        end
        run:Release()
      end
    end)

    it("draws a torn piece over every untorn one, the crest between its glow and its shine, as it goes", function()
      for seed = 1, 3 do
        for _, panel in ipairs({ panelOn("RIGHT", 1, nil, true), full("RIGHT"), full("LEFT") }) do
          seeded(seed * 13)
          local run = tempest:Begin(panel, "Close")
          local K = run.crest
          local function rank(t)
            local layer, sub = t:GetDrawLayer()
            return (layer == "OVERLAY" and 100 or 0) + sub
          end
          for when = TEST.Close.Tear.Time[1], TEST.Close.Tear.Time[2], 0.01 do
            run:Draw(when)
            local untorn, torn = -math.huge, math.huge
            for _, p in ipairs(run.pieces) do
              if shown(p.texture) then
                if when > p.tear then torn = math.min(torn, rank(p.texture))
                else untorn = math.max(untorn, rank(p.texture)) end
              end
            end
            assert.is_true(torn > untorn, string.format("%.2f: torn %s, untorn %s", when, torn, untorn))
            if shown(K.piece.texture) then
              local c = rank(K.piece.texture)
              -- (the torn crest has a level of its own: no other torn piece between it and its shine)
              if when > K.piece.tear then
                for _, p in ipairs(run.pieces) do
                  if p ~= K.piece and shown(p.texture) and when > p.tear then
                    assert.are_not.equal(c, rank(p.texture), string.format("%.2f: the crest's level", when))
                  end
                end
              end
              if shown(K.halo[1]) then
                assert.is_true(rank(K.halo[1]) < c, "glow under the crest")
                -- (its lights fly with it, over what is still on the sheet)
                if when > K.piece.tear then assert.is_true(rank(K.halo[1]) > untorn, "glow over the sheet") end
              end
              if shown(K.shine[1]) then assert.is_true(rank(K.shine[1]) > c, "shine over the crest") end
            end
          end
          run:Release()
        end
      end
    end)

    it("flies each flung piece a while at full strength before it fades, even one already out of the window", function()
      for _, panel in ipairs({ panelOn("RIGHT", 1, nil, true), full("RIGHT"), full("LEFT") }) do
        local run = tempest:Begin(panel, "Close")
        for _, p in ipairs(run.pieces) do
          if not p.still then
            assert.is_true(p.stop - p.fade >= p.fling + FT - 1e-9, string.format("%s fades %.3f after its fling",
              p.kind, p.stop - p.fade - p.fling))
          end
        end
        run:Release()
      end
    end)

    it("carries the crest's lights with the crest as it is torn away, faded as they go", function()
      for _, panel in ipairs({ panelOn("RIGHT", 1, nil, true), full("RIGHT"), panelOn("LEFT", 1, nil, true) }) do
        local run = tempest:Begin(panel, "Close")
        local K = run.crest
        local Cr = TEST.Close.Crest
        local off = math.sqrt(((Cr.Crystal.X - 0.5) * K.size) ^ 2 + ((Cr.Glow.Rise - 0.5) * K.size) ^ 2)
        local moved = false
        for when = K.piece.tear, K.piece.tear + 0.3, 0.005 do
          run:Draw(when)
          if K.piece.texture:IsShown() then
            local cx, cy = middle(K.piece.texture)
            for _, t in ipairs({ K.halo[1], K.shine[1] }) do
              if shown(t) then
                local lx, ly = middle(t)
                local d = math.sqrt((cx - lx) ^ 2 + (cy - ly) ^ 2)
                assert.is_true(d <= off + 0.05 * K.size, string.format("%.3f: %.1f apart", when, d))
                if when > K.piece.tear + 0.02 then moved = true end
              end
            end
          end
        end
        assert.is_true(moved)
        run:Release()
      end
    end)

    it("draws the frame's rest pieces in the rest ornaments' order: the current under the sigils, feathers and "
      .. "mount, the lights and the crest over them, no two that overlap at one level, both phases", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        for _, panel in ipairs({ panelOn("RIGHT", 1, nil, true), full("RIGHT") }) do
          local run = tempest:Begin(panel, phase)
          run:Draw(phase == "Open" and 0.8 or 0.2)
          local list = {}
          for _, p in ipairs(phase == "Open" and run.studs or run.pieces) do
            if p.kind == "span" or p.kind == "stud" then table.insert(list, { p.texture, p.kind == "span" and 1
              or (p.spec and p.spec.BlendMode == "ADD" and 3 or 2) }) end
          end
          local K = run.crest
          table.insert(list, { phase == "Open" and K.texture or K.piece.texture, 4 })
          for _, l in ipairs({ phase == "Open" and { K.spark } or K.shine }) do
            for _, t in ipairs(l) do table.insert(list, { t, 5 }) end
          end
          for i = 1, #list do
            for j = i + 1, #list do
              local a, b = list[i][1], list[j][1]
              if shown(a) and shown(b) then
                local la, sa = a:GetDrawLayer()
                local lb, sb = b:GetDrawLayer()
                local al, ar, ab, at = bounds(a)
                local bl, br, bb, bt = bounds(b)
                if math.min(ar, br) - math.max(al, bl) > 0.5 and math.min(at, bt) - math.max(ab, bb) > 0.5 then
                  local ra = (la == "OVERLAY" and 100 or 0) + sa
                  local rb = (lb == "OVERLAY" and 100 or 0) + sb
                  assert.are_not.equal(ra, rb, phase .. " a tie: " .. tostring(a:GetTexture()) .. " " .. tostring(b:GetTexture()))
                  if list[i][2] ~= list[j][2] then
                    assert.is_true((ra < rb) == (list[i][2] < list[j][2]), phase .. " out of order")
                  end
                end
              end
            end
          end
          run:Release()
        end
      end
    end)

    it("tiles the sheet from where the panel's own fill starts (its FillRect: past a docked body's edge)", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local panel = full(side)
          local fl = side == "LEFT" and -37 or SW - 458
          panel.FillRect = function() return fl, SH, 458 + 37, SH end
          local run = tempest:Begin(panel, phase)
          run:Draw(phase == "Open" and TEST.Open.Pieces.Time[2] or TEST.Close.Sheet.In[2])
          for _, c in ipairs(phase == "Open" and run.cells or run.pieces) do
            if c.kind == "cell" then
              local cc, uv = corners(c.texture), { c.texture:GetTexCoord() }
              for k = 1, 4 do
                assert.is_true(near(uv[2 * k - 1], (cc[k][1] - fl) / 200, 1e-6), side .. " " .. phase)
                assert.is_true(near(uv[2 * k], (SH - cc[k][2]) / 200, 1e-6))
              end
            end
          end
          run:Release()
        end
      end
    end)

    it("draws the mirror image on a panel on the left of the screen", function()
      seeded(5)
      local right = tempest:Begin(panelOn("RIGHT"), "Close")
      seeded(5)
      local left = tempest:Begin(panelOn("LEFT"), "Close")
      assert.are.equal(#right.taken, #left.taken)
      for _, when in ipairs({ 0.2, 0.5, 0.9 }) do
        right:Draw(when)
        left:Draw(when)
        for k, p in ipairs(right.pieces) do
          local q = left.pieces[k]
          assert.are.equal(p.texture:IsShown(), q.texture:IsShown())
          if p.texture:IsShown() then
            local x1, y1 = middle(p.texture)
            local x2, y2 = middle(q.texture)
            assert.is_true(near(x1, 2400 - x2, 1e-6) and near(y1, y2, 1e-6))
          end
        end
      end
      right:Release()
      left:Release()
    end)
  end)

  describe("on the screen", function()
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
          local run = tempest:Begin(panel, phase)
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

    it("scatters and flings only toward the inner side on a full bag, which has room only there", function()
      shipped()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local open = tempest:Begin(full(side), "Open")
        local close = tempest:Begin(full(side), "Close")
        assert.are.equal(-1, open.source)
        for _, p in ipairs(close.pieces) do
          if not p.still then assert.are.equal(-1, p.toward) end
        end
        open:Release()
        close:Release()
      end
    end)

    it("ends every path at the room's edge with nothing lit there: a small bag's room, each side", function()
      shipped()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = tempest:Begin(bodyOn(side, 300, 216, 1, true, 800, 700), phase)
          local l, r, b, tp = room(run)
          for when = 0, run.clear, 0.01 do
            run:Draw(when)
            for _, t in ipairs(run.taken) do
              if shown(t) and t:GetBlendMode() ~= "ADD" then
                local a, bb, c, d = bounds(t)
                local against = near(a, l, 1e-6) or near(bb, r, 1e-6) or near(c, b, 1e-6) or near(d, tp, 1e-6)
                assert.is_false(against and alpha(t) > 0.35, string.format("%s %s %s at %.2f against the room's edge",
                  side, phase, tostring(t:GetTexture()), when))
              end
            end
          end
          run:Release()
        end
      end
    end)

    -- A fixed point of the screen watched every frame: on the frame's bands as the gust lights them, and on the sheet
    -- as the cyclone tears it; its strength never steps more than 0.35 a frame.
    it("steps evenly at every fixed point of the frame and of the sheet, at 60 and 30 a second", function()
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
            if l1 >= -1e-9 and l2 >= -1e-9 and l3 >= -1e-9 then return true end
          end
        end
      end
      local function at(list, x, y)
        local most = 0
        for _, t in ipairs(list) do
          if t:IsShown() and weights(t, x, y) then most = math.max(most, alpha(t)) end
        end
        return most
      end
      for _, fps in ipairs({ 60, 30 }) do
        for offset = 0, 0.9, 0.3 do
          local open = tempest:Begin(panelOn("RIGHT", 1, nil, true), "Open")
          local close = tempest:Begin(panelOn("RIGHT", 1, nil, true), "Close")
          local R = open.frameRect
          local pts = {}
          for k = 0, 12 do
            table.insert(pts, { open, each(open.frame.pieces), lerp(R.l + 12, R.r - 12, k / 12), R.t - 12 })
            table.insert(pts, { open, each(open.frame.pieces), R.l + 12, lerp(R.b + 12, R.t - 12, k / 12) })
            table.insert(pts, { close, each(close.pieces), lerp(1010, 1390, k / 12), lerp(310, 890, k / 12) })
          end
          local was = {}
          for _, run in ipairs({ open, close }) do
            for when = offset / fps, run.clear, 1 / fps do
              run:Draw(when)
              for n, p in ipairs(pts) do
                if p[1] == run then
                  local a = at(p[2], p[3], p[4])
                  if was[n] then
                    -- (a piece tearing off a point leaves it at once only where another piece still covers it, or
                    -- the piece itself is going by time)
                    assert.is_true(a - was[n] <= 0.35 + 1e-9 or run == close, string.format("%s point %d at %.3f: "
                      .. "%.3f to %.3f", run.phase, n, when, was[n], a))
                  end
                  was[n] = a
                end
              end
            end
          end
          open:Release()
          close:Release()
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
            local run = tempest:Begin({ side = side, BodyRect = function() return left, height, h, w, scale end }, phase)
            if phase == "Open" then
              assert.are.equal(R[2], tempest:OpenTime(), what)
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
    it("tile the cells at the body art's file size, as the fill does, on both sides", function()
      local s = shipped()
      assert.are.equal(256, s.Open.Pieces.Tile)
      assert.are.equal(256, s.Close.Sheet.Tile)
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = tempest:Begin(panelOn(side), phase)
          run:Draw(phase == "Open" and s.Open.Pieces.Time[2] or s.Close.Sheet.In[2])
          for _, c in ipairs(phase == "Open" and run.cells or run.pieces) do
            if c.kind == nil or c.kind == "cell" then
              local cc, uv = corners(c.texture), { c.texture:GetTexCoord() }
              for k = 1, 4 do
                assert.is_true(near(uv[2 * k - 1], (cc[k][1] - L) / 256, 1e-6) and near(uv[2 * k],
                  (T - cc[k][2]) / 256, 1e-6))
              end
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
                local run = tempest:Begin(bodyOn(side, size[1], size[2], size[3], size[4]), phase)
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
              local run = tempest:Begin(panel, phase)
              local own, lum = run:owns()
              local was = {}
              for when = offset / fps, run.clear + 1 / fps, 1 / fps do
                run:Draw(when)
                for _, t in ipairs(run.taken) do
                  local a, l = across(t)
                  local av = t:IsShown() and a[1] / math.max(own[t] or 1, 1e-9) or 0
                  local lv = t:IsShown() and av * l[1] / math.max(lum[t] or 1, 1e-9) or 0
                  local w = was[t] or { 0, 0 }
                  assert.is_true(math.abs(av - w[1]) <= 0.35 + 1e-9 and math.abs(lv - w[2]) <= 0.35 + 1e-9,
                    string.format("%d %s %d fps %s at %.4f: %.3f to %.3f", n, phase, fps, tostring(t:GetTexture()),
                      when, w[1], av))
                  was[t] = { av, lv }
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
      local run = tempest:Begin(bodyOn("RIGHT", 1000, 458), "Open")
      local names = run:sizes(0.3)
      for _, want in ipairs({ "gust1", "cell1", "cellSpin1", "cellFlip1", "feather1", "wisp1", "light", "flare1",
        "crest", "crestTilt", "spark" }) do
        assert.is_true(names[want] ~= nil, want)
      end
      run:Release()
      run = tempest:Begin(bodyOn("RIGHT", 1000, 458), "Close")
      names = run:sizes(0.8)
      for _, want in ipairs({ "cloud1", "ring1", "ringWidth1", "piece1", "pieceSpin1", "pieceTumble1", "rain1",
        "feather1", "debris1" }) do
        assert.is_true(names[want] ~= nil, want)
      end
      run:Release()
    end)

    it("keep every corner within TRAVEL_SPEED, across and down together: small, full and huge", function()
      shipped()
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 }, { 3000, 2000, 1 }, { 500, 1400, 1 },
        { 1400, 300, 1 } }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = tempest:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), phase)
          corneredSpeed(run, 0, run.clear, 0.002, size[3], phase .. " " .. size[2] .. " x " .. size[1])
          run:Release()
        end
      end
    end)

    -- Where motions add (orbit, spin, tumble and fling; a spiral, a turn and a flip), each piece's whole is capped.
    it("keep every corner within TRAVEL_SPEED where motions add, given far and fast numbers", function()
      local s = copy(SHIPPED)
      s.Open.Margin, s.Close.Margin = 3000, 3000
      s.Open.Pieces.Turns, s.Open.Pieces.Spin, s.Open.Pieces.Flip, s.Open.Pieces.Radius = 6, 3000, 180, 1
      s.Open.Gust.Turns, s.Open.Feathers.Turns, s.Open.Wisps.Turns = 8, 8, 8
      s.Open.Crest.Reach, s.Open.Crest.Rise, s.Open.Crest.Sweep, s.Open.Crest.Tilt = 3000, 3000, 170, 180
      s.Close.Tear.Orbit, s.Close.Tear.Spin, s.Close.Tear.Tumble = 40, 5000, 5000
      s.Close.Tear.Rise, s.Close.Tear.Fling = 9000, 90000
      s.Close.Rain.Fall, s.Close.Feathers.Orbit, s.Close.Debris.Orbit = 90000, 9, 9
      s.Close.Feathers.Rise, s.Close.Debris.Rise = 9000, 9000
      s.Close.Funnel.Sway = 900
      assert.are.same({}, tempest:Check(s, SKY))
      theme(s)
      UIParent:SetSize(8000, 8000)
      local ok, err = pcall(function()
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = tempest:Begin(bodyOn("RIGHT", 2000, 2400, 1, true, 3000, 5000), phase)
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
        local run = tempest:Begin(bodyOn("RIGHT", 1000, 458), phase)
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
        tempest:Init()
        -- (Begin's own time, not the collection of what the tests before it left: the best of three rounds)
        local best = math.huge
        for _ = 1, 3 do
          collectgarbage("collect")
          local clock = os.clock()
          for _ = 1, 20 do
            local run = tempest:Begin(bodyOn("RIGHT", 1000, 458), phase)
            run:Release()
          end
          best = math.min(best, (os.clock() - clock) / 20 * 1000)
        end
        times[phase] = best
      end
      print(string.format("Begin on 458 x 1000: open %.2f ms, close %.2f ms", times.Open, times.Close))
      -- (about 3 ms: alone about 2, after the heavier tests about 3 to 3.5 in the same Lua, the mock's cost included)
      assert.is_true(times.Open < 4 and times.Close < 4)
    end)

    it("take odd numbers Check takes without error, inside the room, a body of nothing too", function()
      local cases = {
        function(s)
          s.Open.Flares, s.Open.Chrome, s.Open.Crest, s.Open.Feathers, s.Open.Wisps, s.Open.Gust = nil, nil, nil, nil,
            nil, nil
          s.Close.Storm, s.Close.Bolts, s.Close.Funnel, s.Close.Rain, s.Close.Feathers, s.Close.Debris = nil, nil, nil,
            nil, nil, nil
          s.Close.Chrome, s.Close.Crest = nil, nil
        end,
        function(s)
          s.Open.Gust.Count, s.Open.Feathers.Count, s.Open.Wisps.Count = 0, 0, 0
          s.Close.Storm.Count, s.Close.Bolts.Count, s.Close.Rain.Count = 0, 0, 0
          s.Close.Feathers.Count, s.Close.Debris.Count = 0, 0
          s.Open.Pieces.Tile, s.Close.Sheet.Tile = nil, nil
          s.Open.Pieces.Turns, s.Open.Pieces.Spin, s.Open.Pieces.Flip, s.Open.Pieces.Radius = 0, 0, 0, 0
          s.Open.Pieces.Stagger = 0
          s.Open.Crest.Reach, s.Open.Crest.Rise, s.Open.Crest.Sweep, s.Open.Crest.Tilt = 0, 0, 0, 0
          s.Close.Tear.Orbit, s.Close.Tear.Spin, s.Close.Tear.Tumble, s.Close.Tear.Rise = 0, 0, 0, 0
          s.Close.Tear.Fling, s.Close.Tear.Stagger = 0, 0
        end,
        function(s)
          s.Open.Margin, s.Close.Margin = 0, 0
        end,
        function(s)
          s.Open.Crest.Size, s.Close.Crest.Size, s.Open.Flares.Size = 900, 900, 900
          s.Open.Pieces.Columns, s.Close.Sheet.Columns = tempest.MAX_COLS, tempest.MAX_SHEET_COLS
          s.Open.Gust.Count, s.Open.Gust.Width = tempest.MAX_GUSTS, 900
          s.Close.Storm.Size, s.Close.Bolts.Length, s.Close.Bolts.Width = 4000, 4000, 900
          s.Close.Funnel.Height, s.Close.Rain.Length, s.Close.Feathers.Size, s.Close.Debris.Size = 900, 900, 900, 900
          s.Open.Chrome.Full.Top = { Out = 300, Width = 200 }
          s.Close.Chrome.Small.Inner = { Out = 400, Width = 600 }
          s.Open.Feathers.Size, s.Open.Wisps.Size = 900, 900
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
        assert.are.same({}, tempest:Check(s, SKY), n)
        theme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 30, 20, 1 }, { 0, 400, 1 }, { 600, 0, 1 }, { 0, 0, 1 } }) do
          local h, w, sc = size[1], size[2], size[3]
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            for _, small in ipairs({ false, true }) do
              for _, phase in ipairs({ "Open", "Close" }) do
                local run = tempest:Begin(bodyOn(side, h, w, sc, small), phase)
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
      local run = tempest:Begin(panelOn(), "Close")
      run:Linger(TEST.Close.Hide)
      assert.is_true(tempest.living[run] == true)
      assert.is_not_nil(driver():GetScript("OnUpdate"))
      for _ = 1, 400 do step(0.01) end
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)

    it("gives every texture back to the pool on Release, once", function()
      local before = #tempest.pool
      local run = tempest:Begin(panelOn(), "Open")
      local n = #run.taken
      assert.are.equal(before - math.min(before, n), #tempest.pool)
      run:Release()
      assert.are.equal(before - math.min(before, n) + n, #tempest.pool)
      run:Release()
      assert.are.equal(before - math.min(before, n) + n, #tempest.pool)
      for _, t in ipairs(tempest.pool) do assert.is_false(t:IsShown()) end
    end)

    it("hands a pooled texture out with no gradient, texture coordinates, corners, wrap or draw layer left from its "
      .. "last run", function()
      local run = tempest:Begin(panelOn(), "Close")
      run:Draw(0.8)
      run:Release()
      local again = tempest:Begin(panelOn(), "Open")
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
      s.Close.Debris.Color = "NoSuchColour"
      theme(s)
      local warm = tempest:Begin(panelOn(), "Open")
      warm:Release()
      local before = #tempest.pool
      assert.is_false(pcall(tempest.Begin, tempest, panelOn(), "Close"))
      assert.is_true(#tempest.pool >= before)
      for _, t in ipairs(tempest.pool) do assert.is_false(t:IsShown()) end
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = tempest:Begin(panel, "Close")
      run:Linger(0.3)
      local other = tempest:Begin(panelOn(), "Close")
      other:Linger(0.3)
      tempest:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(tempest.living[other] == true)
      other:Release()
    end)

    it("hands a close begun while the open still lingers a clean layer: the open given back, nothing of it drawn",
      function()
      local panel = panelOn()
      local open = tempest:Begin(panel, "Open")
      open:Linger(TEST.Open.Reveal[2])
      step(0.05)
      assert.is_true(tempest.living[open] == true)
      -- HeraldHooks' releaseAll gives back every engine's lingering runs of the panel before the close begins.
      for _, engine in ipairs(ns.PanelEngines) do engine:ReleasePanel(panel) end
      assert.is_true(open.released)
      local close = tempest:Begin(panel, "Close")
      close:Draw(0.3)
      for _, t in ipairs(open.taken) do assert.is_false(t:IsShown()) end
      local mine = {}
      for _, t in ipairs(close.taken) do mine[t] = true end
      for _, t in ipairs(tempest.pool) do assert.is_nil(mine[t]) end
      close:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      tempest.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = tempest:Begin(panelOn(), "Close")
      local good = tempest:Begin(panelOn(), "Close")
      bad:Linger(0.3)
      good:Linger(0.3)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(tempest.living[good] == true)
      tempest.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = tempest:Begin(panelOn(), "Open")
      run:Linger(0.8)
      tempest:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)
end)
