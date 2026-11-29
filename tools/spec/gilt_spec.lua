-- gilt_spec.lua -- ns.Gilt (themes/next/Gilt.lua): a Next theme's panel opening as a skyscraper crown in gold leaf on
-- black lacquer (gold sunburst rays fanning open from the crown's base, the window rising as a stepped ziggurat of the
-- body's own lattice, gold step trims riding each tier's top, the crown rising into its crest place with a glint on its
-- spire, the gold frame tracing in from the bottom corners, glints at its corners), and closing as gilded elevator
-- doors (the body's sheet in its frame laid over the panel as it fades, two gilded leaves sliding in from the jambs as
-- pocket doors and meeting at the centre with a seam glow, the floor dial's needle sweeping down, the closed car sinking
-- away and fading as champagne bubbles rise) (Panel.Gilt; the Art Deco theme).
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Gilt.lua"))("BetterBags-Themes", ns)
local gilt = ns.Gilt

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

-- SHIPPED: design.md's provisional numbers (the Art Deco theme's themes/next/ArtDeco.lua is loaded in their place once
-- it gives a Panel.Gilt, as glaze_spec.lua loads AeroGlass.lua).
local ART = "ART\\"
local function chrome(time)
  -- window.png's bands, each 16 out of the body and 8 in (design.md "Engine art").
  local band = { Out = 16, Width = 24 }
  -- (a full bag's top and bottom bands run 16 past its outer side, the screen's edge: an Outer side of no width)
  return { Time = time, Texture = "ArtDecoWindow", Color = "White", Slice = { 24, 24, 24, 24 }, Canvas = 256,
    Studs = { Texture = "ArtDecoStud", Color = "White", Size = 12,
      Full = { { Point = "TOPINNER", X = -16, Y = 58 }, { Point = "BOTTOMINNER", X = -16, Y = -58 } },
      Small = { { Point = "TOPINNER", X = -16, Y = 58 }, { Point = "BOTTOMINNER", X = -16, Y = -58 },
        { Point = "TOPOUTER", X = -16, Y = 58 }, { Point = "BOTTOMOUTER", X = -16, Y = -58 },
        { Point = "BOTTOMINNER", X = 223, Y = 16 } } },
    Full = { Inner = copy(band), Outer = { Out = 16, Width = 0 }, Top = copy(band), Bottom = copy(band) },
    Small = { Inner = copy(band), Outer = copy(band), Top = copy(band), Bottom = copy(band) } }
end
local DECO = {
  Palette = { Lacquer = { 0.035, 0.035, 0.045, 1 }, Gold = { 0.83, 0.66, 0.34, 1 }, GoldPale = { 0.96, 0.87, 0.62, 1 },
    Champagne = { 0.97, 0.91, 0.74, 1 }, Steel = { 0.80, 0.82, 0.84, 1 }, White = { 1, 1, 1, 1 } },
  Textures = { ArtDecoWindow = ART .. "window.png", ArtDecoBody = ART .. "body.png", ArtDecoRay = ART .. "ray.png",
    ArtDecoCrown = ART .. "crown.png", ArtDecoStep = ART .. "step.png", ArtDecoDoorFill = ART .. "doorfill.png",
    ArtDecoStile = ART .. "stile.png", ArtDecoFan = ART .. "fan.png", ArtDecoSeam = ART .. "seam.png",
    ArtDecoDial = ART .. "dial.png", ArtDecoNeedle = ART .. "needle.png", ArtDecoBubble = ART .. "bubble.png",
    ArtDecoSparkle = ART .. "sparkle.png", ArtDecoGlow = ART .. "glow.png", ArtDecoMote = ART .. "mote.png",
    ArtDecoCrestRays = ART .. "crestrays.png", ArtDecoStud = ART .. "stud.png" },
  Panel = {
    Fill = { Texture = "ArtDecoBody", HorizTile = true, VertTile = true },
    Gilt = {
      Open = {
        Reveal = { 0.72, 0.88 }, Away = { 0.88, 1.06 }, Margin = 120,
        Rays = { Texture = "ArtDecoRay", Color = "Gold", Alpha = 0.7, Count = 13, Spread = 180, Length = 150,
          Width = 30, Time = { 0, 0.4 } },
        Rise = { Texture = "ArtDecoBody", Color = "White", Tile = 256, Columns = 5, Lag = 2, Time = { 0.06, 0.5 } },
        Step = { Texture = "ArtDecoStep", Color = "White", Height = 10 },
        -- (the rest crest's place, $S/deco/crest_place.txt: its middle 64 from the inner side on a small bag, 229 on
        -- a full one)
        Crown = { Texture = "ArtDecoCrown", Color = "White", Size = 96, Small = { X = 64, Y = 6 },
          Full = { X = 229, Y = -100 }, Halo = "ArtDecoGlow", Spark = "ArtDecoSparkle", Light = "Gold",
          Time = { 0.5, 0.72 } },
        Chrome = chrome({ 0.3, 0.5 }),
        Glint = { Texture = "ArtDecoSparkle", Color = "GoldPale", Count = 4, Size = 26, Life = { 0.24, 0.3 },
          Time = { 0.72, 1.02 } },
      },
      Close = {
        Hide = 0.27, Vanish = { 0.12, 0.27 }, Margin = 160,
        Sheet = { Texture = "ArtDecoBody", Color = "White", Tile = 256, In = { 0, 0.12 } },
        Chrome = chrome(),
        Crown = { Texture = "ArtDecoCrown", Color = "White", Size = 96, Small = { X = 64, Y = 6 },
          Full = { X = 229, Y = -100 }, Rays = "ArtDecoCrestRays", Halo = "ArtDecoGlow", Light = "Gold", Time = { 0.42, 0.6 } },
        Doors = { Texture = "ArtDecoDoorFill", Color = "White", Tile = 256, Stile = "ArtDecoStile", Width = 12,
          Fan = "ArtDecoFan", Size = 96, Time = { 0.27, 0.62 } },
        Seam = { Texture = "ArtDecoSeam", Color = "Champagne", Alpha = 0.9, Width = 24, Time = { 0.58, 0.84 } },
        Dial = { Texture = "ArtDecoDial", Needle = "ArtDecoNeedle", Color = "White", Size = 110, Sweep = 150,
          Small = { Y = 16 }, Full = { Y = -60 }, Time = { 0.5, 1.2 } },
        Sink = { Depth = 140, Time = { 0.75, 1.4 } },
        Bubbles = { Texture = "ArtDecoBubble", Spark = "ArtDecoSparkle", Color = "Champagne", Alpha = 0.85, Count = 32,
          Size = 22, Life = { 0.45, 0.7 }, Rise = 220, Wobble = 6, Time = { 0.6, 1.5 } },
      },
    },
  },
}
do
  local file = loadfile(THEMES .. "themes/next/ArtDeco.lua")
  if file ~= nil then
    local found
    pcall(file, "BetterBags-Themes", { NEXT_TEXTURES = ART, FONTS = "FONTS\\",
      RegisterNextTheme = function(t) found = t end })
    if found and found.Panel and found.Panel.Gilt then
      DECO = found
      print("gilt_spec: SHIPPED from themes/next/ArtDeco.lua")
    end
  end
end
-- (the provisional numbers name Gold, which Default's palette may not have)
DECO.Palette.Gold = DECO.Palette.Gold or { 0.83, 0.66, 0.34, 1 }
local SHIPPED = DECO.Panel.Gilt
local PALETTE, TEXTURES = DECO.Palette, DECO.Textures
local FILL = DECO.Panel.Fill

-- The test numbers: the shipped ones with the body's art tiled every 200 (not 256), so a test of where the art lies
-- sees the tile.
local TEST = copy(SHIPPED)
TEST.Open.Rise.Tile, TEST.Close.Sheet.Tile = 200, 200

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

-- The texture coordinate at the screen's corners of an upright quad: u at its left and right, v at its top and bottom.
local function uvBox(t)
  local c, uv = corners(t), { t:GetTexCoord() }
  local l = math.huge
  for _, p in ipairs(c) do l = math.min(l, p[1]) end
  local tp = -math.huge
  for _, p in ipairs(c) do tp = math.max(tp, p[2]) end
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

-- Each vertex slot's alpha as the client draws a gradient (HORIZONTAL the first colour on UL and LL; VERTICAL the first
-- at the bottom, LL and LR), else the vertex colour's.
local function slots(t)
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

local function file(t)
  return tostring(t:GetTexture()):match("([^\\/]+)$")
end

describe("ns.Gilt", function()
  local savedRandom

  local function theme(spec, palette)
    UseNextTheme({ Palette = palette or PALETTE, Textures = TEXTURES, Panel = { Fill = FILL, Gilt = spec } })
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

  local function driver()
    return gilt:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded(start)
    local seed = start or 11
    gilt.Random = function()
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
    local most = gilt.TRAVEL_SPEED * scale * dt + 1e-6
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

  before_each(function()
    savedRandom = gilt.Random
    seeded()
    gilt:Init()
    theme(copy(TEST))
  end)

  after_each(function()
    gilt:Init()
    gilt.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Gilt.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Gilt)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive, after those loaded before it", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Gilt.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Gilt }, with.PanelEngines)
    end)

    it("keeps the family's contract", function()
      assert.are.equal(0.95, gilt.BUDGET)
      assert.are.equal(0.03, gilt.MIN_SPAN)
      assert.are.equal(0.12, gilt.FADE_TIME)
      assert.are.equal(0.15, gilt.PANEL_FADE)
      assert.are.equal(5000, gilt.TRAVEL_SPEED)
      for _, name in ipairs({ "Init", "Random", "Spec", "Opens", "Closes", "OpenLock", "OpenTime", "CloseTime",
        "ClearTime", "Layer", "Begin", "ReleasePanel", "Step", "Check" }) do
        assert.are.equal("function", type(gilt[name]), name)
      end
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = gilt:Begin(panelOn(), phase)
        for _, name in ipairs({ "Draw", "Unfold", "Raise", "Linger", "Release" }) do
          assert.are.equal("function", type(run[name]), name)
        end
        assert.are.equal("table", type(run.taken))
        run:Release()
      end
    end)
  end)

  describe("Check", function()
    -- BetterBags' theme check (sonata/next.lua: "a Layout or Pieces") reads every key named Frame anywhere in a theme
    -- as one of its own frame specs.
    it("names no part Frame, which BetterBags' theme check reads as its own frame spec", function()
      local function walk(t, path)
        for k, v in pairs(t) do
          assert.are_not.equal("Frame", k, "at " .. path)
          if type(v) == "table" then walk(v, path .. "." .. tostring(k)) end
        end
      end
      walk(SHIPPED, "Panel.Gilt")
      assert.is_nil(gilt.OPEN_KEYS.Frame)
      assert.is_nil(gilt.CLOSE_KEYS.Frame)
    end)

    it("finds nothing wrong with the test numbers or the shipped ones, nor does BetterBags' own check", function()
      assert.are.same({}, gilt:Check(copy(TEST), DECO))
      assert.are.same({}, gilt:Check(copy(SHIPPED), DECO))
      shipped()
      local sonataNext = LibStub("AceAddon-3.0"):GetAddon("BetterBags"):GetModule("SonataNext")
      for _, p in ipairs(sonataNext:Check("Spec")) do
        assert.is_nil(p:find("Gilt", 1, true), p)
      end
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(TEST)
      s.Open.Rays.Colour = "White"
      s.Close.Doors.Leaves = 2
      s.Open.Crown.Small.Z = 3
      s.Close.Bubbles = 4
      s.Open.Chrome.Full.Left = { Out = 0, Width = 4 }
      s.Close.Shimmer = {}
      local problems = gilt:Check(s, DECO)
      assert.is_true(has(problems, "Panel.Gilt.Open.Rays.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Gilt.Close.Doors.Leaves: no such part"))
      assert.is_true(has(problems, "Panel.Gilt.Open.Crown.Small.Z: no such part"))
      assert.is_true(has(problems, "Panel.Gilt.Close.Bubbles: a table"))
      assert.is_true(has(problems, "Panel.Gilt.Open.Chrome.Full.Left: no such part"))
      assert.is_true(has(problems, "Panel.Gilt.Close.Shimmer: no such part"))
      assert.are.same({ "Panel.Gilt: a table" }, gilt:Check(5, DECO))
    end)

    it("needs a Reveal inside the bank's second, a Hide, the panel faded out by it, every panel fade PANEL_FADE "
      .. "long, Away from Reveal's end", function()
      local s = copy(TEST)
      s.Open.Reveal = { 0.8, 0.96 }
      assert.is_true(has(gilt:Check(s, DECO), "Panel.Gilt.Open.Reveal: ends by 0.95"))
      s = copy(TEST)
      s.Open.Reveal = { 0.8, 0.9 }
      assert.is_true(has(gilt:Check(s, DECO), "Panel.Gilt.Open.Reveal: at least 0.15 long"))
      s = copy(TEST)
      s.Open.Away = { 0.8, 1.0 }
      assert.is_true(has(gilt:Check(s, DECO), "Panel.Gilt.Open.Away: from no earlier than Reveal's end"))
      s = copy(TEST)
      s.Open.Away = { 0.88, 0.95 }
      assert.is_true(has(gilt:Check(s, DECO), "Panel.Gilt.Open.Away: at least 0.12 long"))
      s = copy(TEST)
      s.Open.Away = nil
      assert.is_true(has(gilt:Check(s, DECO), "Panel.Gilt.Open.Away: two numbers"))
      s = copy(TEST)
      s.Close.Hide = nil
      assert.is_true(has(gilt:Check(s, DECO), "Panel.Gilt.Close.Hide: more than nothing"))
      s = copy(TEST)
      s.Close.Vanish = { 0.12, 0.3 }
      assert.is_true(has(gilt:Check(s, DECO), "Panel.Gilt.Close.Vanish: ends by Hide"))
      s = copy(TEST)
      s.Close.Vanish = { 0.17, 0.27 }
      assert.is_true(has(gilt:Check(s, DECO), "Panel.Gilt.Close.Vanish: at least 0.15 long"))
      s = copy(TEST)
      s.Close.Sheet.In = { 0, 0.1 }
      assert.is_true(has(gilt:Check(s, DECO), "Panel.Gilt.Close.Sheet.In: at least 0.12 long"))
      s = copy(TEST)
      s.Close.Sheet.In = { 0.05, 0.17 }
      assert.is_true(has(gilt:Check(s, DECO), "Panel.Gilt.Close.Sheet.In: up by Vanish's start"))
    end)

    it("orders the open: every part landed by Reveal's start, the crown and frame from the rise's start, the glints "
      .. "from the frame's end, every eased growth PANEL_FADE long", function()
      local cases = {
        { function(s) s.Open.Rays.Time = { 0, 0.8 } end, "Open.Rays.Time: landed by Reveal's start" },
        { function(s) s.Open.Rise.Time = { 0.1, 0.8 } end, "Open.Rise.Time: landed by Reveal's start" },
        { function(s) s.Open.Crown.Time = { 0.5, 0.8 } end, "Open.Crown.Time: landed by Reveal's start" },
        { function(s) s.Open.Chrome.Time = { 0.5, 0.8 } end, "Open.Chrome.Time: landed by Reveal's start" },
        { function(s) s.Open.Crown.Time = { 0.05, 0.6 } end, "Open.Crown.Time: from the rise's start" },
        { function(s) s.Open.Chrome.Time = { 0.04, 0.6 } end, "Open.Chrome.Time: from the rise's start" },
        { function(s) s.Open.Glint.Time = { 0.45, 1.0 } end, "Open.Glint.Time: from the frame's end" },
        -- (the crown rises out of the frame's top band on a small bag: never out of a band not yet traced in)
        { function(s) s.Open.Crown.Time = { 0.45, 0.72 } end, "Open.Crown.Time: from the frame's end" },
        { function(s) s.Open.Rays.Time = { 0, 0.1 } end, "Open.Rays.Time: at least 0.15 long" },
        { function(s) s.Open.Rise.Time = { 0.1, 0.2 } end, "Open.Rise.Time: at least 0.15 long" },
        { function(s) s.Open.Crown.Time = { 0.5, 0.6 } end, "Open.Crown.Time: at least 0.15 long" },
        { function(s) s.Open.Chrome.Time = { 0.6, 0.7 } end, "Open.Chrome.Time: at least 0.12 long" },
        { function(s) s.Open.Glint.Time = { 0.72, 0.8 } end, "Open.Glint.Time: at least 0.24 long" },
      }
      for _, c in ipairs(cases) do
        local s = copy(TEST)
        c[1](s)
        assert.is_true(has(gilt:Check(s, DECO), "Panel.Gilt." .. c[2]))
      end
    end)

    it("orders the close: nothing moved or lit over the sheet before Vanish's end, the doors before the seam, the car "
      .. "sinking only once shut, every fade by time", function()
      local cases = {
        { function(s) s.Close.Doors.Time = { 0.2, 0.62 } end, "Close.Doors.Time: from Vanish's end" },
        { function(s) s.Close.Seam.Time = { 0.2, 0.6 } end, "Close.Seam.Time: from the doors' start" },
        { function(s) s.Close.Dial.Time = { 0.2, 1.2 } end, "Close.Dial.Time: from Vanish's end" },
        { function(s) s.Close.Bubbles.Time = { 0.2, 1.5 } end, "Close.Bubbles.Time: from Vanish's end" },
        { function(s) s.Close.Crown.Time = { 0.2, 0.5 } end, "Close.Crown.Time: from Vanish's end" },
        { function(s) s.Close.Sink.Time = { 0.6, 1.4 } end, "Close.Sink.Time: from the doors' end" },
        { function(s) s.Close.Doors.Time = { 0.27, 0.4 } end, "Close.Doors.Time: at least 0.15 long" },
        { function(s) s.Close.Seam.Time = { 0.6, 0.78 } end, "Close.Seam.Time: at least 0.24 long" },
        -- (review 4: lit over a gap 41.6 wide at a third of its strength: never more than FADE_TIME before the meet)
        -- (and second review 2: from Doors' end less FADE_TIME it still glowed over a gap 42 wide on a body 400 wide)
        { function(s) s.Close.Seam.Time = { 0.49, 0.76 } end, "Close.Seam.Time: from half FADE_TIME before the doors' end" },
        { function(s) s.Close.Seam.Time = { 0.5, 0.76 } end, "Close.Seam.Time: from half FADE_TIME before the doors' end" },
        { function(s) s.Close.Dial.Time = { 0.5, 0.7 } end, "Close.Dial.Time: at least 0.24 long" },
        { function(s) s.Close.Sink.Time = { 0.75, 0.9 } end, "Close.Sink.Time: at least 0.24 long" },
        { function(s) s.Close.Crown.Time = { 0.42, 0.5 } end, "Close.Crown.Time: at least 0.12 long" },
        { function(s) s.Close.Bubbles.Time = { 0.6, 0.65 } end, "Close.Bubbles.Time: at least 0.24 long" },
      }
      for _, c in ipairs(cases) do
        local s = copy(TEST)
        c[1](s)
        assert.is_true(has(gilt:Check(s, DECO), "Panel.Gilt." .. c[2]))
      end
    end)

    it("needs the part each part belongs to, and a sink for a sheet", function()
      local cases = {
        { function(s) s.Open.Rise = nil end, "Open.Step: needs Rise" },
        { function(s) s.Open.Rise = nil end, "Open.Crown: needs Rise" },
        { function(s) s.Open.Rise = nil end, "Open.Chrome: needs Rise" },
        { function(s) s.Open.Crown = nil end, "Open.Rays: needs Crown" },
        { function(s) s.Open.Chrome = nil end, "Open.Glint: needs Chrome" },
        { function(s) s.Close.Sheet = nil end, "Close.Doors: needs Sheet" },
        { function(s) s.Close.Sheet = nil end, "Close.Chrome: needs Sheet" },
        { function(s) s.Close.Sheet = nil end, "Close.Crown: needs Sheet" },
        { function(s) s.Close.Sheet = nil end, "Close.Dial: needs Sheet" },
        { function(s) s.Close.Doors = nil end, "Close.Seam: needs Doors" },
        { function(s) s.Close.Sink = nil end, "Close.Sheet: needs Sink" },
        { function(s) s.Close.Sheet = nil end, "Close.Sink: needs Sheet" },
      }
      for _, c in ipairs(cases) do
        local s = copy(TEST)
        c[1](s)
        assert.is_true(has(gilt:Check(s, DECO), "Panel.Gilt." .. c[2]))
      end
    end)

    it("refuses what the runtime cannot run: counts, columns, angles, slices, bands, places, lives, non-finite "
      .. "numbers", function()
      local cases = {
        { function(s) s.Open.Rays.Count = 2.5 end, "Open.Rays.Count" },
        { function(s) s.Open.Rays.Count = gilt.MAX_RAYS + 1 end, "Open.Rays.Count" },
        { function(s) s.Open.Rays.Spread = 200 end, "Open.Rays.Spread" },
        { function(s) s.Open.Rays.Length = 0 end, "Open.Rays.Length" },
        { function(s) s.Open.Rise.Columns = 0 end, "Open.Rise.Columns" },
        { function(s) s.Open.Rise.Columns = gilt.MAX_COLS + 1 end, "Open.Rise.Columns" },
        { function(s) s.Open.Rise.Lag = -1 end, "Open.Rise.Lag" },
        { function(s) s.Open.Step.Height = 0 end, "Open.Step.Height" },
        { function(s) s.Open.Crown.Size = 0 end, "Open.Crown.Size" },
        { function(s) s.Open.Crown.Small = { Y = "up" } end, "Open.Crown.Small.Y" },
        { function(s) s.Open.Crown.Small.X = "left" end, "Open.Crown.Small.X" },
        { function(s) s.Close.Crown.Full.X = 0 / 0 end, "Close.Crown.Full.X" },
        { function(s) s.Open.Chrome.Studs.Small[2].Point = "MIDDLE" end, "Open.Chrome.Studs.Small.2.Point" },
        { function(s) s.Close.Chrome.Studs.Full[1].X = "x" end, "Close.Chrome.Studs.Full.1.X" },
        { function(s) s.Close.Chrome.Studs.Size = 0 end, "Close.Chrome.Studs.Size" },
        { function(s) s.Open.Chrome.Studs.Full[1].Colour = 1 end, "Open.Chrome.Studs.Full.1.Colour" },
        { function(s) s.Open.Chrome.Studs.Full[1].Point = nil end, "Open.Chrome.Studs.Full.1.Point" },
        { function(s) s.Close.Chrome.Studs.Small[2].X = nil end, "Close.Chrome.Studs.Small.2.X" },
        { function(s) s.Close.Chrome.Studs.Small[3].Y = nil end, "Close.Chrome.Studs.Small.3.Y" },
        { function(s) s.Open.Chrome.Studs.Small.top = { Point = "TOPINNER", X = 0, Y = 0 } end,
          "Open.Chrome.Studs.Small.top: no such part" },
        { function(s) s.Open.Chrome.Studs.Small[2] = nil end, "Open.Chrome.Studs.Small: a list with no holes" },
        { function(s)
          local list = s.Open.Chrome.Studs.Small
          for k = #list + 1, gilt.MAX_STUDS + 1 do list[k] = { Point = "TOPINNER", X = 0, Y = 0 } end
        end, "Open.Chrome.Studs.Small" },
        { function(s) s.Open.Crown.Full = nil end, "Open.Crown.Full" },
        { function(s) s.Open.Chrome.Slice = { 24, 24, 24 } end, "Open.Chrome.Slice" },
        { function(s) s.Open.Chrome.Slice = { 130, 130, 24, 24 } end, "Open.Chrome.Slice" },
        { function(s) s.Open.Chrome.Small.Top = { Out = 4 } end, "Open.Chrome.Small.Top.Width" },
        { function(s) s.Open.Glint.Count = gilt.MAX_GLINTS + 1 end, "Open.Glint.Count" },
        { function(s) s.Open.Glint.Life = { 0.2, 0.3 } end, "Open.Glint.Life: at least 0.24 long" },
        { function(s) s.Open.Margin = -1 end, "Open.Margin" },
        { function(s) s.Close.Doors.Width = -1 end, "Close.Doors.Width" },
        { function(s) s.Close.Dial.Sweep = 200 end, "Close.Dial.Sweep" },
        { function(s) s.Close.Dial.Size = 0 end, "Close.Dial.Size" },
        { function(s) s.Close.Sink.Depth = -1 end, "Close.Sink.Depth" },
        { function(s) s.Close.Bubbles.Count = gilt.MAX_BUBBLES + 1 end, "Close.Bubbles.Count" },
        { function(s) s.Close.Bubbles.Life = 0.2 end, "Close.Bubbles.Life: at least 0.24 long" },
        { function(s) s.Close.Bubbles.Rise = -3 end, "Close.Bubbles.Rise" },
        { function(s) s.Close.Seam.Width = 0 end, "Close.Seam.Width" },
        { function(s) s.Close.Seam.Alpha = 0 / 0 end, "Close.Seam.Alpha" },
        { function(s) s.Open.Rays.Width = math.huge end, "Open.Rays.Width" },
        { function(s) s.Close.Sink.Time = { 0.75, 1 / 0 } end, "Close.Sink.Time" },
      }
      for _, c in ipairs(cases) do
        local s = copy(TEST)
        c[1](s)
        assert.is_true(has(gilt:Check(s, DECO), "Panel.Gilt." .. c[2]))
      end
    end)

    it("needs what a run needs of each part, and art for every part it draws", function()
      local cases = {
        { function(s) s.Open.Rays.Texture = nil end, "Open.Rays.Texture" },
        { function(s) s.Open.Rays.Count = nil end, "Open.Rays.Count" },
        { function(s) s.Open.Rays.Time = nil end, "Open.Rays.Time" },
        { function(s) s.Open.Rise.Columns = nil end, "Open.Rise.Columns" },
        { function(s) s.Open.Crown.Halo = nil end, "Open.Crown.Halo" },
        { function(s) s.Open.Crown.Spark = nil end, "Open.Crown.Spark" },
        { function(s) s.Close.Doors.Stile = nil end, "Close.Doors.Stile" },
        { function(s) s.Close.Doors.Fan = nil end, "Close.Doors.Fan" },
        { function(s) s.Close.Dial.Needle = nil end, "Close.Dial.Needle" },
        { function(s) s.Close.Bubbles.Spark = nil end, "Close.Bubbles.Spark" },
        { function(s) s.Close.Sink.Time = nil end, "Close.Sink.Time" },
        { function(s) s.Close.Sheet.In = nil end, "Close.Sheet.In" },
      }
      for _, c in ipairs(cases) do
        local s = copy(TEST)
        c[1](s)
        assert.is_true(has(gilt:Check(s, DECO), "Panel.Gilt." .. c[2]))
      end
    end)

    it("names a colour or texture its theme does not have, every one a part names", function()
      local s = copy(TEST)
      s.Open.Rays.Color = "Neon"
      s.Open.Crown.Light = "Glare"
      s.Open.Crown.Halo = "Nothing"
      s.Close.Doors.Fan = "NoFan"
      s.Close.Dial.Needle = "NoNeedle"
      s.Close.Bubbles.Spark = "NoSpark"
      local problems = gilt:Check(s, DECO)
      assert.is_true(has(problems, "Panel.Gilt.Open.Rays.Color: no color named Neon"))
      assert.is_true(has(problems, "Panel.Gilt.Open.Crown.Light: no color named Glare"))
      assert.is_true(has(problems, "Panel.Gilt.Open.Crown.Halo: no texture named Nothing"))
      assert.is_true(has(problems, "Panel.Gilt.Close.Doors.Fan: no texture named NoFan"))
      assert.is_true(has(problems, "Panel.Gilt.Close.Dial.Needle: no texture named NoNeedle"))
      assert.is_true(has(problems, "Panel.Gilt.Close.Bubbles.Spark: no texture named NoSpark"))
      -- A file by path is what it is.
      s = copy(TEST)
      s.Close.Doors.Fan = "Interface\\Some\\fan.png"
      assert.are.same({}, gilt:Check(s, DECO))
    end)

    it("names a colour or texture as BetterBags resolves it: the theme's own, else its Parent's, else Default's",
      function()
      local s = copy(TEST)
      s.Open.Rays.Color = "Gold"
      -- Default's palette has White; a theme without it inherits it.
      local own = { Palette = { GoldPale = { 1, 1, 1, 1 } }, Textures = TEXTURES }
      local problems = gilt:Check(s, own)
      assert.is_false(has(problems, "no color named White"))
      local palette = copy(PALETTE)
      palette.Gold = nil
      local Default = LibStub("AceAddon-3.0"):GetAddon("BetterBags"):GetModule("SonataNext"):Resolve("Default")
      if Default.Palette.Gold == nil then
        assert.is_true(has(gilt:Check(s, { Palette = palette, Textures = TEXTURES }), "no color named Gold"))
      end
    end)

    it("takes fewer textures than the cost ceiling for any data Check takes, by construction", function()
      assert.is_true(gilt.OPEN_MOST < 100, tostring(gilt.OPEN_MOST))
      assert.is_true(gilt.CLOSE_MOST < 164, tostring(gilt.CLOSE_MOST))
    end)

    it("needs every life long enough, and lists in its key tables every key the shipped numbers give", function()
      for phase, P in pairs(SHIPPED) do
        local keys = phase == "Open" and gilt.OPEN_KEYS or gilt.CLOSE_KEYS
        for k, v in pairs(P) do
          assert.is_true(keys[k] == true, phase .. "." .. k)
          if type(v) == "table" and gilt.PART_KEYS[phase .. "." .. k] then
            for kk in pairs(v) do
              assert.is_true(gilt.PART_KEYS[phase .. "." .. k][kk] == true, phase .. "." .. k .. "." .. kk)
            end
          end
        end
      end
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme({ Palette = PALETTE, Textures = TEXTURES, Panel = { Fill = FILL } })
      assert.is_false(gilt:Opens())
      assert.is_false(gilt:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.is_true(gilt:Opens() and gilt:Closes())
      assert.are.equal(TEST.Open.Reveal[2], gilt:OpenTime())
      assert.are.equal(TEST.Open.Reveal[2], gilt:OpenLock())
      assert.are.equal(TEST.Close.Hide, gilt:CloseTime())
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
            local run = gilt:Begin(panel, phase)
            local bound = gilt:ClearTime(phase, panel)
            assert.is_true(run.clear <= bound + 1e-9, string.format("%s %s x %s: lingers %.3f past %.3f", phase,
              size[2], size[1], run.clear, bound))
            if size[1] <= UIParent:GetHeight() and size[2] <= UIParent:GetWidth() then
              assert.is_true(run.clear <= gilt:ClearTime(phase) + 1e-9, phase .. " no body " .. size[2])
            end
            -- Nothing is left lit at its clear time, and something is still lit a little before it.
            run:Draw(run.clear)
            for _, t in ipairs(run.taken) do
              assert.is_false(t:IsShown() and alpha(t) > 1e-6, phase .. " " .. tostring(t:GetTexture()))
            end
            if size[1] > 0 and size[2] > 0 then
              run:Draw(run.clear - 0.02)
              local any = false
              for _, t in ipairs(run.taken) do
                if t:IsShown() and alpha(t) > 1e-6 then any = true end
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
    it("is over the screen, in the DIALOG strata at level 69, taking no mouse", function()
      local layer = gilt:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(69, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = gilt:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.is_false(t:IsShown())
          assert.are.equal(gilt:Layer(), t:GetParent())
        end
        run:Release()
      end
    end)
  end)

  describe("the crown: a sunburst opening, the tower stepping up", function()
    it("shows the panel over its Reveal, none before", function()
      local run = gilt:Begin(panelOn(), "Open")
      local R = TEST.Open.Reveal
      assert.are.equal(0, run:Draw(0))
      assert.are.equal(0, run:Draw(R[1]))
      assert.is_true(near(run:Draw((R[1] + R[2]) / 2), 0.5))
      assert.are.equal(1, run:Draw(R[2]))
      run:Release()
    end)

    it("fans the rays open from the crown's base: each pivoting at its root, from upright to its full spread, "
      .. "symmetric, the middle lit first", function()
      for _, small in ipairs({ true, false }) do
        local run = gilt:Begin(panelOn("RIGHT", 1, nil, small), "Open")
        local Ra = TEST.Open.Rays
        local n = Ra.Count
        local rootY = 900 + (small and TEST.Open.Crown.Small.Y or TEST.Open.Crown.Full.Y)
        assert.are.equal(n, #run.rays)
        local function angles(t)
          local out = {}
          for i = 1, n do
            local x, y, ang = run:rayAt(i, t)
            local mid = 1000 + (small and TEST.Open.Crown.Small.X or TEST.Open.Crown.Full.X)
            assert.is_true(near(x, mid, 1e-9) and near(y, rootY, 1e-9), "the root at the crown's base")
            out[i] = ang
          end
          return out
        end
        local a0 = angles(Ra.Time[1])
        for i = 1, n do assert.is_true(math.abs(a0[i]) <= 1e-9, "upright at first " .. i) end
        local a1 = angles(Ra.Time[2])
        for i = 1, n do
          assert.is_true(near(a1[i], -a1[n + 1 - i], 1e-9), "symmetric")
          local want = math.rad(Ra.Spread) * ((i - 1) / (n - 1) - 0.5)
          assert.is_true(near(a1[i], want, 1e-9), "its full spread " .. i)
        end
        -- Each drawn ray's root edge is centred on the root, its quad pivoting there.
        run:Draw((Ra.Time[1] + Ra.Time[2]) / 2)
        for i, ray in ipairs(run.rays) do
          if ray.texture:IsShown() then
            local c = corners(ray.texture)
            local uv = { ray.texture:GetTexCoord() }
            local root = {}
            for k = 1, 4 do
              if near(uv[2 * k], 1, 1e-9) then table.insert(root, c[k]) end
            end
            assert.are.equal(2, #root, "the root edge " .. i)
            local mid = 1000 + (small and TEST.Open.Crown.Small.X or TEST.Open.Crown.Full.X)
            assert.is_true(near((root[1][1] + root[2][1]) / 2, mid, 1e-6), "pivot x " .. i)
            assert.is_true(near((root[1][2] + root[2][2]) / 2, rootY, 1e-6), "pivot y " .. i)
          end
        end
        -- The middle ray lights first, the outer ones last.
        local mid = (n + 1) / 2
        local t = Ra.Time[1] + 0.06
        run:Draw(t)
        assert.is_true(alpha(run.rays[mid].texture) > 0)
        assert.is_true(not run.rays[1].texture:IsShown() or alpha(run.rays[1].texture) < alpha(run.rays[mid].texture))
        run:Release()
      end
    end)

    it("shortens a ray reaching the room's edge, never cuts it: the whole ray art, every corner inside", function()
      -- A full bag at the screen's top: only 70 units over the crown's base.
      local panel = bodyOn("RIGHT", 1200, 458, 1, false, 1920 - 458, 1200)
      local run = gilt:Begin(panel, "Open")
      local Ra = TEST.Open.Rays
      run:Draw(Ra.Time[2])
      local short = 0
      for i, ray in ipairs(run.rays) do
        local _, _, _, len = run:rayAt(i, Ra.Time[2])
        if len < Ra.Length - 1e-6 then short = short + 1 end
        local uv = { ray.texture:GetTexCoord() }
        local vs = {}
        for k = 1, 4 do vs[#vs + 1] = uv[2 * k] end
        table.sort(vs)
        assert.is_true(near(vs[1], 0) and near(vs[4], 1), "the whole ray's art " .. i)
      end
      assert.is_true(short > 0, "some shortened")
      inside(run, "full at the top")
      run:Release()
    end)

    it("lights the rays the same on the screen on either side: light from the top left, never mirrored", function()
      local A = gilt:Begin(panelOn("RIGHT"), "Open")
      local B = gilt:Begin(panelOn("LEFT"), "Open")
      local t = 0.25
      A:Draw(t)
      B:Draw(t)
      -- (each rooted at the crown's middle: 229 from the inner side, the left on the right panel, the right on the
      -- left one)
      assert.is_true(near(A.rootX, 1000 + 229, 1e-9) and near(B.rootX, 1400 - 229, 1e-9))
      local dx = B.rootX - A.rootX
      for i = 1, #A.rays do
        local ca, cb = corners(A.rays[i].texture), corners(B.rays[i].texture)
        local ua, ub = { A.rays[i].texture:GetTexCoord() }, { B.rays[i].texture:GetTexCoord() }
        for k = 1, 4 do
          assert.is_true(near(ca[k][1] + dx, cb[k][1], 1e-6) and near(ca[k][2], cb[k][2], 1e-6), "ray " .. i)
        end
        for k = 1, 8 do assert.is_true(near(ua[k], ub[k], 1e-9)) end
      end
      A:Release()
      B:Release()
    end)

    it("raises the window as a ziggurat of the body's own lattice: tiled at Tile from the screen's left on both "
      .. "sides, each cell on the body's grid sharing its corners, never moving", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = gilt:Begin(panelOn(side), "Open")
        local cells = run.cells
        assert.is_true(#cells >= 2 and #cells <= gilt.MAX_RISE)
        assert.are.equal(TEST.Open.Rise.Columns, run.lattice.cols)
        local seen = {}
        local Ri = TEST.Open.Rise.Time
        for _, when in ipairs({ Ri[1] + 0.1, (Ri[1] + Ri[2]) / 2, Ri[2] }) do
          run:Draw(when)
          for n, c in ipairs(cells) do
            if c.texture:IsShown() then
              local cc, uv = corners(c.texture), { c.texture:GetTexCoord() }
              for k = 1, 4 do
                -- On the grid: every corner at a column and a row line of the body.
                local onX, onY = false, false
                for i = 0, run.lattice.cols do
                  if near(cc[k][1], side == "LEFT" and 2 * 1200 - run.lattice.xs[i] or run.lattice.xs[i], 1e-9) then
                    onX = true
                  end
                end
                for j = 0, run.lattice.rows do
                  if near(cc[k][2], run.lattice.ys[j], 1e-9) then onY = true end
                end
                assert.is_true(onX and onY, side .. " on the grid")
                -- The art where it lies: Tile units from the body's screen left and top.
                assert.is_true(near(uv[2 * k - 1], (cc[k][1] - L) / 200, 1e-9), side .. " u")
                assert.is_true(near(uv[2 * k], (T - cc[k][2]) / 200, 1e-9), side .. " v")
              end
              local key = table.concat({ cc[1][1], cc[1][2], cc[4][1], cc[4][2] }, " ")
              if seen[n] then assert.are.equal(seen[n], key, "never moving") end
              seen[n] = key
            end
          end
        end
        -- The cells tile the body exactly: their areas add to it.
        local sum = 0
        for _, c in ipairs(cells) do sum = sum + area(c.texture) end
        assert.is_true(near(sum, 400 * 600, 1e-6))
        run:Release()
      end
    end)

    it("lights its cells bottom-up and centre-out by time, each fading in over FADE_TIME or more, the whole body "
      .. "shown by the rise's end", function()
      local run = gilt:Begin(panelOn(), "Open")
      local Ri = TEST.Open.Rise.Time
      local cols, rows = run.lattice.cols, run.lattice.rows
      local mid = (cols + 1) / 2
      local starts = {}
      for _, c in ipairs(run.cells) do
        starts[c] = run:cellStart(c)
        assert.is_true(starts[c] >= Ri[1] - 1e-9)
        assert.is_true(starts[c] + run.cellFade <= Ri[2] + 1e-9)
      end
      assert.is_true(run.cellFade >= gilt.FADE_TIME - 1e-9)
      for _, a in ipairs(run.cells) do
        for _, b in ipairs(run.cells) do
          local ra, rb = rows - a.j, rows - b.j
          local da, db = math.abs(a.i - mid), math.abs(b.i - mid)
          if ra < rb and da == db then assert.is_true(starts[a] < starts[b], "lower rows first") end
          if ra == rb and da < db then assert.is_true(starts[a] < starts[b], "the middle first") end
        end
      end
      run:Draw(Ri[2])
      for _, c in ipairs(run.cells) do
        assert.is_true(c.texture:IsShown() and near(alpha(c.texture), 1, 1e-9))
      end
      run:Draw(Ri[1])
      for _, c in ipairs(run.cells) do
        assert.is_false(c.texture:IsShown() and alpha(c.texture) > 0)
      end
      run:Release()
    end)

    it("rides a gold step trim on each column's lit top, at the front and never ahead of it, fading in and out by "
      .. "time", function()
      local run = gilt:Begin(panelOn(), "Open")
      local Ri = TEST.Open.Rise.Time
      assert.are.equal(run.lattice.cols, #run.steps)
      for when = Ri[1], Ri[2] + 0.2, 0.01 do
        run:Draw(when)
        for i, st in ipairs(run.steps) do
          if st.texture:IsShown() and alpha(st.texture) > 0 then
            local l, r, b, tp = bounds(st.texture)
            local y = (b + tp) / 2
            -- Across its column.
            assert.is_true(near(l, run.lattice.xs[i - 1], 1e-6) and near(r, run.lattice.xs[i], 1e-6))
            -- Never above a cell of its column that is not yet half lit.
            for _, c in ipairs(run.cells) do
              if c.i == i then
                local ct = run.lattice.ys[c.j - 1]
                if ct <= y - 1e-6 then
                  assert.is_true(c.texture:IsShown() and alpha(c.texture) >= 0.5 - 1e-6,
                    string.format("step %d at %.1f over a cell at %.1f, %.2f", i, y, ct, alpha(c.texture)))
                end
              end
            end
          end
        end
      end
      run:Release()
    end)

    it("raises the crown out of the tower's top into its crest place exactly, small and full, cut never stretched, "
      .. "its halo cut per side with its art", function()
      for _, small in ipairs({ true, false }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          local run = gilt:Begin(panelOn(side, 0.8, nil, small), "Open")
          local C = TEST.Open.Crown
          local Y = (small and C.Small.Y or C.Full.Y) * 0.8
          local size = C.Size * 0.8
          local base = 900 + Y
          -- Rising: cut at its base line, its art cut with it.
          run:Draw((C.Time[1] + C.Time[2]) / 2)
          local cr = run.crown.texture
          if cr:IsShown() then
            local l, r, b, tp = bounds(cr)
            assert.is_true(near(b, base, 1e-6), "cut at its base line")
            local uv = uvBox(cr)
            assert.is_true(near((uv.lb[2] - uv.lt[2]) * size, tp - b, 1e-6), "never stretched")
            assert.is_true(near(r - l, size, 1e-6))
          end
          -- Landed exactly.
          run:Draw(C.Time[2])
          local l, r, b, tp = bounds(cr)
          -- Its middle C.X from the inner side, as the rest crest's (the left on the right panel, the right on the
          -- left one: the body 320 wide at 0.8).
          local X = small and C.Small.X or C.Full.X
          local mx = side == "LEFT" and 1000 + 320 - X * 0.8 or 1000 + X * 0.8
          assert.is_true(near(l, mx - size / 2, 1e-6) and near(r, mx + size / 2, 1e-6), side)
          assert.is_true(near(b, base, 1e-6) and near(tp, base + size, 1e-6), side .. " on its crest place")
          local uv = uvBox(cr)
          local flip = side == "LEFT" and C.Mirror ~= false
          assert.is_true(near(uv.lt[2], 0) and near(uv.lb[2], 1), "its whole art down")
          assert.is_true(near(uv.lt[1], flip and 1 or 0) and near(uv.rt[1], flip and 0 or 1),
            "its art across, flipped on the left as the rest crest is unless Mirror false")
          assert.is_true(near(alpha(cr), 1, 1e-9))
          -- Still there through the Reveal (the hand-off: no jump), gone over Away.
          for _, when in ipairs({ TEST.Open.Reveal[1], TEST.Open.Reveal[2], TEST.Open.Away[1] }) do
            run:Draw(when)
            assert.is_true(near(alpha(cr), 1, 1e-9))
            local l2, _, b2 = bounds(cr)
            assert.is_true(near(l2, l, 1e-9) and near(b2, b, 1e-9))
          end
          run:Draw(TEST.Open.Away[2])
          assert.is_false(cr:IsShown() and alpha(cr) > 0)
          run:Release()
        end
      end
      -- A small bag at the screen's top: its halo cut by the room, each side on its own, its art cut to match.
      local run = gilt:Begin(bodyOn("RIGHT", 210, 151.2, 0.7, true, 600, 1200), "Open")
      run:Draw(TEST.Open.Crown.Time[2])
      inside(run, "at the top")
      local h = run.crown.halo
      if h:IsShown() then
        local l, r, b, tp = bounds(h)
        local uv = uvBox(h)
        local want = run.crown.haloSize
        assert.is_true(near((uv.rt[1] - uv.lt[1]) * want, r - l, 1e-6))
        assert.is_true(near((uv.lb[2] - uv.lt[2]) * want, tp - b, 1e-6))
      end
      run:Release()
    end)

    -- The rest crest (themes/next/ArtDeco.lua's crest(), $S/deco/crest_place.txt): TOPINNER pieces, the crown 96 square,
    -- its middle 64 from the body's inner side on a small bag (so it stays on the frame at any small width) and 229 on a
    -- full one; its base 6 above the body's top (small) or 100 below it (full); the sunburst 224 x 112 rooted on its
    -- base's middle, the glow 128 square, its middle 40 over the base. The hand-off never jumps at any width.
    it("lands the crown on the rest crest at any width, on either side, small and full, the fan rooted under it",
      function()
      local s = shipped()
      for _, case in ipairs({ { 216, true }, { 300, true }, { 458, false }, { 300, false } }) do
        local w, small = case[1], case[2]
        do
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            local run = gilt:Begin(bodyOn(side, 600, w, 1, small, 500, 900), "Open")
            run:Draw(s.Open.Crown.Time[2])
            local l, r, b, tp = bounds(run.crown.texture)
            local mid = small and 64 or 229
            local inner = side == "LEFT" and 500 + w - mid - 48 or 500 + mid - 48
            local base = 900 + (small and 6 or -100)
            local what = w .. " " .. side .. (small and " small" or " full")
            assert.is_true(near(l, inner, 1e-6) and near(r, inner + 96, 1e-6), what)
            assert.is_true(near(b, base, 1e-6) and near(tp, base + 96, 1e-6), what)
            assert.is_true(near(run.rootX, inner + 48, 1e-9) and near(run.rootY, base, 1e-9), what .. " the fan's root")
            run:Release()
            run = gilt:Begin(bodyOn(side, 600, w, 1, small, 500, 900), "Close")
            run:Draw(s.Close.Sheet.In[2])
            l, r, b = bounds(run.crown.texture)
            assert.is_true(near(l, inner, 1e-6) and near(r, inner + 96, 1e-6) and near(b, base, 1e-6), what .. " close")
            -- The crest's sunburst (224 x 112, its left 117 from the inner side, its bottom on the base) and glow (128
            -- square, its left 165 from the inner side, its middle 40 over the base), once the panel has gone.
            run:Draw(s.Close.Hide + 0.02)
            local fl, fr, fb, ft = bounds(run.crown.fan)
            local fan = side == "LEFT" and 500 + w - (mid - 112) - 224 or 500 + mid - 112
            assert.is_true(near(fl, fan, 1e-6) and near(fr, fan + 224, 1e-6), what .. " the sunburst across")
            assert.is_true(near(fb, base, 1e-6) and near(ft, base + 112, 1e-6), what .. " the sunburst down")
            local gl, gr, gb, gt = bounds(run.crown.halo)
            local glow = side == "LEFT" and 500 + w - (mid - 64) - 128 or 500 + mid - 64
            assert.is_true(near(gl, glow, 1e-6) and near(gr, glow + 128, 1e-6), what .. " the glow across")
            assert.is_true(near((gb + gt) / 2, base + 40, 1e-6) and near(gt - gb, 128, 1e-6), what .. " the glow down")
            run:Release()
          end
        end
      end
    end)

    it("flashes a glint on the spire's tip once the crown has landed, never before", function()
      local run = gilt:Begin(panelOn("RIGHT", 1, nil, true), "Open")
      local C = TEST.Open.Crown
      run:Draw(C.Time[2] - 0.01)
      assert.is_false(run.crown.spark:IsShown() and alpha(run.crown.spark) > 0)
      run:Draw(C.Time[2] + 0.1)
      assert.is_true(run.crown.spark:IsShown() and alpha(run.crown.spark) > 0)
      local l, r, b, tp = bounds(run.crown.spark)
      assert.is_true(near((l + r) / 2, 1000 + C.Small.X, 1e-6))
      local top = 900 + C.Small.Y + C.Size
      assert.is_true(b < top and tp > top - C.Size * 0.2, "at the spire's tip")
      run:Release()
    end)

    it("traces the gold frame in from the bottom corners up both sides, by time, exactly where the rest chrome lies",
      function()
      for _, small in ipairs({ true, false }) do
        local run = gilt:Begin(panelOn("RIGHT", 1, nil, small), "Open")
        local Ch = TEST.Open.Chrome
        local B = small and Ch.Small or Ch.Full
        run:Draw(Ch.Time[2])
        local l, r, b, tp = math.huge, -math.huge, math.huge, -math.huge
        for _, q in ipairs(run.frame.pieces) do
          if q.texture:IsShown() then
            local a, bb, c, d = bounds(q.texture)
            l, r, b, tp = math.min(l, a), math.max(r, bb), math.min(b, c), math.max(tp, d)
            assert.is_true(near(alpha(q.texture), 1, 1e-9))
          end
        end
        assert.is_true(near(l, 1000 - B.Inner.Out), "inner band out")
        assert.is_true(near(tp, 900 + B.Top.Out), "top band out")
        assert.is_true(near(b, 300 - B.Bottom.Out), "bottom band out")
        assert.is_true(near(r, 1400 + (B.Outer and B.Outer.Out or 0)), "outer")
        -- Half way: the bottom lit more than the top.
        run:Draw((Ch.Time[1] + Ch.Time[2]) / 2)
        local lo, hi = 0, 0
        for _, q in ipairs(run.frame.pieces) do
          if q.texture:IsShown() then
            local sa = slots(q.texture)
            local c = corners(q.texture)
            for k = 1, 4 do
              if c[k][2] < 400 then lo = math.max(lo, sa[k]) end
              if c[k][2] > 850 then hi = math.max(hi, sa[k]) end
            end
          end
        end
        assert.is_true(lo > hi, string.format("bottom %.2f, top %.2f", lo, hi))
        run:Draw(Ch.Time[1])
        for _, q in ipairs(run.frame.pieces) do
          assert.is_false(q.texture:IsShown() and alpha(q.texture) > 0)
        end
        run:Release()
      end
    end)

    it("twinkles a full bag's glints only at corners of sides that have a band, never at the screen's edge",
      function()
      local sw, sh = UIParent:GetWidth(), UIParent:GetHeight()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local left = side == "LEFT" and 0 or sw - 458
        local run = gilt:Begin(bodyOn(side, sh, 458, 1, false, left, sh), "Open")
        assert.is_true(#run.glints > 0)
        for _, g in ipairs(run.glints) do
          local outer = side == "LEFT" and left or left + 458
          assert.is_true(math.abs(g.x - outer) > 60, side .. " a glint at " .. g.x)
        end
        -- (its two inner corners: the count it asks for capped by them)
        assert.are.equal(2, #run.glints)
        run:Release()
      end
    end)

    -- Second review 1: a glint at the top band's middle landed on the spire's spark on a full bag.
    it("never twinkles a glint on the crown's spire spark, at both sizes and on both sides", function()
      local sw, sh = UIParent:GetWidth(), UIParent:GetHeight()
      for _, small in ipairs({ true, false }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          local run = small and gilt:Begin(bodyOn(side, 210, 151.2, 0.7, true, 600, 700), "Open")
            or gilt:Begin(bodyOn(side, sh, 458, 1, false, side == "LEFT" and 0 or sw - 458, sh), "Open")
          local K = run.crown
          for _, g in ipairs(run.glints) do
            local d = math.sqrt((g.x - K.sparkX) ^ 2 + (g.y - K.sparkY) ^ 2)
            assert.is_true(d > 2 * (g.half + K.sparkHalf), string.format("%s %s glint %.1f from the spark",
              small and "small" or "full", side, d))
          end
          run:Release()
        end
      end
    end)

    it("twinkles glints at the frame's corners once it stands, growing and fading by time", function()
      local run = gilt:Begin(panelOn("RIGHT", 1, nil, true), "Open")
      local G = TEST.Open.Glint
      assert.are.equal(G.Count, #run.glints)
      for _, g in ipairs(run.glints) do
        assert.is_true(g.born >= G.Time[1] - 1e-9 and g.born + g.life <= G.Time[2] + 1e-9)
        run:Draw(g.born)
        assert.is_false(g.texture:IsShown() and alpha(g.texture) > 0)
        run:Draw(g.born + g.life / 2)
        assert.is_true(g.texture:IsShown() and alpha(g.texture) > 0)
        local x = (bounds(g.texture) + select(2, bounds(g.texture))) / 2
        assert.is_true(math.abs(x - 1000) < 40 or math.abs(x - 1400) < 40, "at a corner")
        run:Draw(g.born + g.life)
        assert.is_false(g.texture:IsShown() and alpha(g.texture) > 0)
      end
      run:Release()
    end)

    it("fades the window, its trims, frame, crown and rays over Away, the panel's own in their place", function()
      local run = gilt:Begin(panelOn(), "Open")
      local A = TEST.Open.Away
      run:Draw(A[1])
      for _, c in ipairs(run.cells) do assert.is_true(near(alpha(c.texture), 1, 1e-9)) end
      run:Draw((A[1] + A[2]) / 2)
      for _, c in ipairs(run.cells) do assert.is_true(near(alpha(c.texture), 0.5, 1e-6)) end
      run:Draw(A[2])
      for _, t in ipairs(run.taken) do
        if t:IsShown() and alpha(t) > 0 then
          assert.is_true(file(t) == "sparkle.png", "only a glint lives on: " .. file(t))
        end
      end
      run:Release()
    end)

    it("draws the mirror image on a panel on the left of the screen, its frame and crown unflipped as Mirror false "
      .. "says", function()
      local A = gilt:Begin(panelOn("RIGHT"), "Open")
      local B = gilt:Begin(panelOn("LEFT"), "Open")
      local t = 0.6
      A:Draw(t)
      B:Draw(t)
      for n, c in ipairs(A.cells) do
        local ca, cb = { bounds(c.texture) }, { bounds(B.cells[n].texture) }
        assert.is_true(near(ca[1], 2400 - cb[2], 1e-6) and near(ca[3], cb[3], 1e-6))
        assert.is_true(near(alpha(c.texture), alpha(B.cells[n].texture), 1e-9))
      end
      local ua, ub = uvBox(A.crown.texture), uvBox(B.crown.texture)
      local flip = TEST.Open.Crown.Mirror ~= false
      assert.is_true(near(ua.lt[1], flip and ub.rt[1] or ub.lt[1], 1e-9), "the crown flipped as the rest crest is")
      A:Release()
      B:Release()
    end)
  end)

  describe("the elevator: gilded doors gliding shut, the car sinking in champagne", function()
    it("fades the panel over Vanish and hides it at Hide; its first frame is the panel at rest", function()
      local run = gilt:Begin(panelOn(), "Close")
      local V = TEST.Close.Vanish
      assert.are.equal(1, run:Draw(0))
      for _, t in ipairs(run.taken) do
        assert.is_false(t:IsShown() and alpha(t) > 0, "nothing over the panel at its first frame")
      end
      assert.are.equal(1, run:Draw(V[1]))
      assert.is_true(near(run:Draw((V[1] + V[2]) / 2), 0.5))
      assert.are.equal(0, run:Draw(TEST.Close.Hide))
      run:Release()
    end)

    it("lays the body's art over the panel over In, tiled at Tile as the fill, with its frame and its crown where "
      .. "they rest", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = gilt:Begin(panelOn(side, 1, nil, true), "Close")
        local In = TEST.Close.Sheet.In
        run:Draw(In[2])
        local sh = run.sheet.texture
        local cc, uv = corners(sh), { sh:GetTexCoord() }
        for k = 1, 4 do
          assert.is_true(near(uv[2 * k - 1], (cc[k][1] - L) / 200, 1e-9) and near(uv[2 * k], (T - cc[k][2]) / 200, 1e-9))
        end
        assert.is_true(near(area(sh), 400 * 600, 1e-6))
        assert.is_true(near(alpha(sh), 1, 1e-9))
        run:Draw((In[1] + In[2]) / 2)
        assert.is_true(near(alpha(sh), 0.5, 1e-6))
        local cr = run.crown.texture
        local l, r, b, tp = bounds(cr)
        local C = TEST.Close.Crown
        assert.is_true(near(b, 900 + C.Small.Y) and near(tp, 900 + C.Small.Y + C.Size) and near(r - l, C.Size))
        local mx = side == "LEFT" and 1400 - C.Small.X or 1000 + C.Small.X
        assert.is_true(near((l + r) / 2, mx, 1e-6), side .. " where the crest rests")
        assert.is_true(near(alpha(cr), 0.5, 1e-6), "the crown with the sheet")
        run:Release()
      end
    end)

    it("moves nothing before Vanish's end: the panel is gone before the doors start", function()
      local run = gilt:Begin(panelOn(), "Close")
      local V = TEST.Close.Vanish
      local was
      for when = 0.01, V[2], 0.01 do
        run:Draw(when)
        local now = {}
        for n, t in ipairs(run.taken) do
          if t:IsShown() and alpha(t) > 0 then now[n] = table.concat({ bounds(t) }, " ") end
        end
        if was then
          for n, v in pairs(now) do
            if was[n] then assert.are.equal(was[n], v, "moved at " .. when) end
          end
        end
        was = now
      end
      for _, part in ipairs({ run.leaves[1], run.leaves[2] }) do
        assert.is_false(part.fill:IsShown() and area(part.fill) > 1e-9)
      end
      run:Release()
    end)

    it("slides two gilded leaves in from the jambs as pocket doors, their art cropped never stretched, eased to a soft "
      .. "meet exactly at the centre, on both sides of the screen", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = gilt:Begin(panelOn(side), "Close")
        local D = TEST.Close.Doors
        local lastGap
        for when = D.Time[1] + 0.05, D.Time[2], 0.05 do
          run:Draw(when)
          local left, right = run.leaves[1], run.leaves[2]
          local la, lb = { bounds(left.fill) }, { bounds(right.fill) }
          assert.is_true(near(la[1], 1000, 1e-6), side .. " the left leaf from its jamb")
          assert.is_true(near(lb[2], 1400, 1e-6), side .. " the right leaf from its jamb")
          -- Cropped: its art as many tiles across as it is wide, its leading edge's art the same at every step.
          for _, lf in ipairs({ left, right }) do
            local uv = uvBox(lf.fill)
            local l, r = bounds(lf.fill)
            assert.is_true(near((uv.rt[1] - uv.lt[1]) * D.Tile, r - l, 1e-6), side .. " never stretched")
            assert.is_true(near((uv.lb[2] - uv.lt[2]) * D.Tile, 600, 1e-6), side .. " never stretched down")
          end
          -- Each leaf's leading edge shows the art the closed doors show at the middle, at every step.
          local uvl, uvr = uvBox(left.fill), uvBox(right.fill)
          assert.is_true(near(uvl.rt[1], 200 / D.Tile, 1e-9), side .. " the left leaf's leading edge")
          assert.is_true(near(uvr.lt[1], 200 / D.Tile, 1e-9), side .. " the right leaf's leading edge")
          local gap = lb[1] - la[2]
          if lastGap then assert.is_true(gap <= lastGap + 1e-9) end
          lastGap = gap
        end
        run:Draw(D.Time[2])
        local la, lb = { bounds(run.leaves[1].fill) }, { bounds(run.leaves[2].fill) }
        assert.is_true(near(la[2], 1200, 1e-9) and near(lb[1], 1200, 1e-9), side .. " meeting exactly")
        -- A soft meet: the last hundredth moves the leaves less than a unit.
        local e1 = run:doorsAt(D.Time[2] - 0.01)
        assert.is_true((1 - e1) * 200 < 1, "eased into the meet")
        run:Release()
      end
    end)

    it("leads each leaf with its stile and carries a fan half that joins the other at the seam", function()
      local run = gilt:Begin(panelOn(), "Close")
      local D = TEST.Close.Doors
      run:Draw((D.Time[1] + D.Time[2]) / 2)
      local left, right = run.leaves[1], run.leaves[2]
      local _, lr = bounds(left.fill)
      local rl = bounds(right.fill)
      local sl, sr = bounds(left.stile)
      assert.is_true(near(sr, lr, 1e-6) and near(sr - sl, math.min(D.Width, lr - 1000), 1e-6), "its stile leading")
      local tl = bounds(right.stile)
      assert.is_true(near(tl, rl, 1e-6))
      run:Draw(D.Time[2])
      local fl, fr = { bounds(left.fan) }, { bounds(right.fan) }
      assert.is_true(near(fl[2], 1200, 1e-9) and near(fr[1], 1200, 1e-9), "the halves meeting at the seam")
      assert.is_true(near(fl[2] - fl[1], D.Size / 2, 1e-9) and near(fr[2] - fr[1], D.Size / 2, 1e-9))
      local ul, ur = uvBox(left.fan), uvBox(right.fan)
      assert.is_true(near(ul.lt[1], 0) and near(ul.rt[1], 0.5) and near(ur.lt[1], 0.5) and near(ur.rt[1], 1),
        "one fan, its two halves")
      assert.is_true(near(fl[3], fr[3]) and near(fl[4], fr[4]))
      assert.is_true(near((fl[3] + fl[4]) / 2, 600, 1e-6), "at mid-height")
      run:Release()
    end)

    it("flashes a soft seam glow at the centre where they meet, gentle by time", function()
      local run = gilt:Begin(panelOn(), "Close")
      local S = TEST.Close.Seam
      run:Draw(S.Time[1])
      assert.is_false(run.seam:IsShown() and alpha(run.seam) > 0)
      run:Draw((S.Time[1] + S.Time[2]) / 2)
      assert.is_true(run.seam:IsShown() and alpha(run.seam) > 0.5 * S.Alpha)
      local l, r, b, tp = bounds(run.seam)
      assert.is_true(near((l + r) / 2, 1200, 1e-6) and near(r - l, S.Width, 1e-6))
      assert.is_true(b >= 300 - 1e-6 and tp <= 900 + 1e-6)
      run:Draw(S.Time[2])
      assert.is_false(run.seam:IsShown() and alpha(run.seam) > 0)
      run:Release()
    end)

    it("never leaves the seam or the dial lit past the car that holds them", function()
      local s = copy(TEST)
      s.Close.Seam.Time = { 0.5, 1.3 }
      theme(s)
      local run = gilt:Begin(panelOn(), "Close")
      local Si = s.Close.Sink.Time
      for when = Si[1], Si[2], 0.02 do
        run:Draw(when)
        local _, car = run:sinkAt(when)
        local seen = run.seam:IsShown() and alpha(run.seam) or 0
        assert.is_true(seen <= s.Close.Seam.Alpha * car + 1e-9, "the seam at " .. when)
        seen = run.dial.texture:IsShown() and alpha(run.dial.texture) or 0
        assert.is_true(seen <= car + 1e-9, "the dial at " .. when)
      end
      -- The gentler of its flash and the car's fade, never their product.
      run:Draw(1.0)
      local _, car = run:sinkAt(1.0)
      local flash = math.min(1, 1 - (1.0 - 0.9) / 0.4)
      assert.is_true(near(alpha(run.seam), s.Close.Seam.Alpha * math.min(flash, car), 1e-9))
      run:Release()
    end)

    it("fades the floor dial in above the doors and sweeps its needle down about its pivot at the bottom", function()
      for _, small in ipairs({ true, false }) do
        local run = gilt:Begin(panelOn("RIGHT", 1, nil, small), "Close")
        local D = TEST.Close.Dial
        local base = 900 + (small and D.Small.Y or D.Full.Y)
        local was
        for when = D.Time[1] + 0.13, math.min(D.Time[2], TEST.Close.Sink.Time[1]), 0.04 do
          run:Draw(when)
          local l, r, b, tp = bounds(run.dial.texture)
          assert.is_true(near(b, base, 1e-6) and near(tp - b, D.Size / 2, 1e-6) and near((l + r) / 2, 1200, 1e-6))
          -- The needle's bottom edge (its pivot) on the dial's base, at its middle.
          local c, uv = corners(run.dial.needle), { run.dial.needle:GetTexCoord() }
          local px, py, n = 0, 0, 0
          for k = 1, 4 do
            if near(uv[2 * k], 1, 1e-9) then px, py, n = px + c[k][1], py + c[k][2], n + 1 end
          end
          assert.are.equal(2, n)
          assert.is_true(near(px / 2, 1200, 1e-6) and near(py / 2, base, 1e-6), "pivot at the bottom")
          local ang = run:needleAt(when)
          if was then assert.is_true(ang <= was + 1e-12, "sweeping one way") end
          was = ang
        end
        assert.is_true(near(run:needleAt(D.Time[1]), math.rad(D.Sweep) / 2, 1e-9))
        assert.is_true(near(run:needleAt(D.Time[2]), -math.rad(D.Sweep) / 2, 1e-9))
        run:Draw(D.Time[1])
        assert.is_false(run.dial.texture:IsShown() and alpha(run.dial.texture) > 0)
        run:Release()
      end
    end)

    it("sinks the closed car down, speed-bounded, faded evenly by time before its path reaches the room's edge, every "
      .. "part riding it", function()
      for _, case in ipairs({ { panelOn("RIGHT", 1, nil, true), "small" }, { panelOn(), "full" },
        { bodyOn("RIGHT", 1200, 458, 1, false, 1920 - 458, 1200), "screen" } }) do
        local run = gilt:Begin(case[1], "Close")
        local Si = TEST.Close.Sink.Time
        for when = Si[1], Si[2], 0.01 do
          local dy, a = run:sinkAt(when)
          assert.is_true(dy <= 1e-9)
          assert.is_true(near(a, 1 - (when - Si[1]) / (Si[2] - Si[1]), 1e-9), case[2] .. " evenly by time")
          run:Draw(when)
          inside(run, case[2] .. " sinking " .. when)
          -- Every part of the car rides it: the dial's base where it was, sunk.
          if run.dial.texture:IsShown() then
            local _, _, b = bounds(run.dial.texture)
            local base = 900 + (case[2] == "small" and TEST.Close.Dial.Small.Y or TEST.Close.Dial.Full.Y)
            if case[2] == "screen" then base = 1200 + TEST.Close.Dial.Full.Y end
            assert.is_true(near(b, base + dy, 1e-6), case[2] .. " the dial rides it")
          end
        end
        local dy, a = run:sinkAt(Si[2])
        assert.is_true(near(a, 0))
        assert.is_true(near(run.carBottom + dy, run.yb, 1e-6) or dy > -gilt.TRAVEL_SPEED,
          case[2] .. " its path ends at the room's edge or short of it")
        assert.is_true(run.carBottom + dy >= run.yb - 1e-6, case[2] .. " never past the room's edge")
        corneredSpeed(run, Si[1], Si[2], 0.002, 1, case[2] .. " sinking")
        run:Release()
      end
    end)

    it("streams champagne bubbles up from the car's bottom and seam, wobbling, growing, shimmering, fading by time, "
      .. "some of them sparkles, seeded, inside the room", function()
      local run = gilt:Begin(panelOn("RIGHT", 1, nil, true), "Close")
      local B = TEST.Close.Bubbles
      assert.are.equal(B.Count, #run.bubbles)
      local sparks = 0
      for _, b in ipairs(run.bubbles) do
        if b.spark then sparks = sparks + 1 end
        assert.is_true(b.born >= B.Time[1] - 1e-9 and b.born + b.life <= B.Time[2] + 1e-9)
        run:Draw(b.born)
        assert.is_false(b.texture:IsShown() and alpha(b.texture) > 0)
        run:Draw(b.born + b.life)
        assert.is_false(b.texture:IsShown() and alpha(b.texture) > 0)
        local x0, y0 = run:bubbleAt(b, b.born + 0.05)
        local x1, y1, half1 = run:bubbleAt(b, b.born + b.life * 0.9)
        -- (its size once it has faded in: before that it grows out of nothing)
        local _, _, half0 = run:bubbleAt(b, b.born + b.fade + 0.001)
        assert.is_true(y1 > y0, "rising")
        assert.is_true(math.abs(x1 - x0) <= B.Wobble * 2 + 1e-6, "a gentle wobble")
        assert.is_true(half1 > half0, "growing")
      end
      assert.is_true(sparks > 0 and sparks < B.Count)
      for when = B.Time[1], B.Time[2], 0.01 do
        run:Draw(when)
        inside(run, "bubbles " .. when)
      end
      -- Seeded: the same seed, the same bubbles.
      seeded(5)
      local a = gilt:Begin(panelOn("RIGHT", 1, nil, true), "Close")
      seeded(5)
      local b = gilt:Begin(panelOn("RIGHT", 1, nil, true), "Close")
      for n = 1, #a.bubbles do
        assert.are.equal(a.bubbles[n].born, b.bubbles[n].born)
        assert.are.equal(a.bubbles[n].x, b.bubbles[n].x)
      end
      a:Release()
      b:Release()
      run:Release()
    end)

    it("draws every part at the panel's strength as it began: every texture shown, the bubbles too", function()
      for _, small in ipairs({ true, false }) do
        seeded(3)
        local run = gilt:Begin(panelOn("RIGHT", 1, 0.5, small), "Close")
        seeded(3)
        local full = gilt:Begin(panelOn("RIGHT", 1, 1, small), "Close")
        local own = run:owns()
        for when = 0, run.clear, 0.01 do
          run:Draw(when)
          full:Draw(when)
          for n, t in ipairs(run.taken) do
            local f = full.taken[n]
            local a = t:IsShown() and alpha(t) or 0
            local b = f:IsShown() and alpha(f) or 0
            assert.is_true(a <= 0.5 * (own[t] or 1) + 1e-9, tostring(t:GetTexture()) .. " at " .. when)
            assert.is_true(near(a, 0.5 * b, 1e-9), tostring(t:GetTexture()) .. " half the strength at " .. when)
          end
        end
        run:Release()
        full:Release()
      end
    end)

    -- M14: the sheet goes down with its frame and doors.
    it("sinks the sheet with its frame, the doors and the dial", function()
      local run = gilt:Begin(panelOn("RIGHT", 1, nil, true), "Close")
      local Si = TEST.Close.Sink.Time
      local when = (Si[1] + Si[2]) / 2
      run:Draw(when)
      local dy = run:sinkAt(when)
      assert.is_true(dy < -1)
      local _, _, b, tp = bounds(run.sheet.texture)
      assert.is_true(near(b, 300 + dy, 1e-6) and near(tp, 900 + dy, 1e-6), "the sheet")
      local _, _, lb, lt = bounds(run.leaves[1].fill)
      assert.is_true(near(lb, 300 + dy, 1e-6) and near(lt, 900 + dy, 1e-6), "a leaf")
      run:Release()
    end)

    -- M8: over the world, the crest's light takes the panel's place as it vanishes: the two together stay at rest.
    -- A sibling engine's review: on a small bag the crest stands over the world, and the panel's own pulsing glow and
    -- sunburst come in under the engine's as it shows over Reveal. The engine's crest lights (its glow, rays, arch light
    -- and spark) take the panel's place as it comes, so the two together never pass the rest's own. On a full bag the
    -- crest lies on the body, the rest's under the engine's opaque cells until Away.
    it("hands the open's crest lights over to the rest's: engine and rest together never past the rest's own, through "
      .. "Reveal and Away, small and full, both sides", function()
      local s = shipped()
      for _, small in ipairs({ true, false }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          local run = gilt:Begin(panelOn(side, 1, nil, small), "Open")
          local own = run:owns()
          local K = run.crown
          local lights = { K.halo, K.light, K.spark }
          for _, ray in ipairs(run.rays) do table.insert(lights, ray.texture) end
          local full = { [K.halo] = gilt.HALO_ALPHA }
          for when = s.Open.Reveal[1] - 0.05, s.Open.Away[2] + 0.02, 0.005 do
            local panel = run:Draw(when)
            -- (what of the panel's crest shows: over the world all of it, on the body what the cells leave)
            local rest = small and panel or panel * (1 - run:awayAt(when))
            for _, t in ipairs(lights) do
              local share = t:IsShown() and alpha(t) / ((own[t] or 1) * (full[t] or 1)) or 0
              assert.is_true(share + rest <= 1 + 1e-6, string.format("%s %s %s at %.3f: engine %.3f + rest %.3f",
                small and "small" or "full", side, tostring(t:GetTexture()), when, share, rest))
            end
          end
          run:Release()
        end
      end
    end)

    it("cross-fades a small bag's crest light with the panel as it vanishes, the two together as at rest", function()
      local run = gilt:Begin(panelOn("RIGHT", 1, nil, true), "Close")
      local V = TEST.Close.Vanish
      for when = V[1], TEST.Close.Hide, 0.01 do
        local panel = run:Draw(when)
        assert.is_true(near(alpha(run.crown.fan) / gilt.FAN_ALPHA + panel, 1, 1e-9) or
          (not run.crown.fan:IsShown() and near(panel, 1, 1e-9)), "the sunburst at " .. when)
        if run.crown.halo:IsShown() then
          assert.is_true(near(alpha(run.crown.halo) / gilt.HALO_ALPHA + panel, 1, 1e-9), "the glow at " .. when)
        end
      end
      run:Release()
    end)

    -- Review 2: the glow is asymmetric art, and the rest glow ornament flips on a panel on the left.
    it("flips the crest's glow on a panel on the left as the rest glow ornament does, open and close", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local A = gilt:Begin(panelOn("RIGHT", 1, 1, true), phase)
        local B = gilt:Begin(panelOn("LEFT", 1, 1, true), phase)
        local when = phase == "Open" and TEST.Open.Crown.Time[2] or 0.2
        A:Draw(when)
        B:Draw(when)
        local ua, ub = uvBox(A.crown.halo), uvBox(B.crown.halo)
        assert.is_true(near(ub.lt[1], 1 - ua.lt[1], 1e-9) and near(ub.rt[1], 1 - ua.rt[1], 1e-9), phase)
        A:Release()
        B:Release()
      end
    end)

    it("draws a full bag's studs from its Full list, at the panel's scale, traced in from the bottom, flipped on the left "
      .. "as the frame is unless Mirror is false", function()
      -- A full bag: its own two (not the small bag's five).
      local run = gilt:Begin(panelOn("RIGHT", 1, 1, false), "Open")
      assert.are.equal(#TEST.Open.Chrome.Studs.Full, #run.studs)
      run:Release()
      -- At 0.8: 12 units square becomes 9.6, placed at 0.8 of its offsets.
      run = gilt:Begin(panelOn("RIGHT", 0.8, 1, true), "Open")
      run:Draw(TEST.Open.Chrome.Time[2])
      local l, r, b, tp = bounds(run.studs[1].texture)
      assert.is_true(near(r - l, 9.6, 1e-6) and near(tp - b, 9.6, 1e-6), "scaled")
      assert.is_true(near(l, 1000 - 16 * 0.8, 1e-6) and near(tp, 900 - 58 * 0.8, 1e-6), "placed at its scale")
      -- Traced from the bottom: part way, its bottom lit more than its top.
      local Ch = TEST.Open.Chrome.Time
      local found = false
      for when = Ch[1], Ch[2], 0.005 do
        run:Draw(when)
        local st = run.studs[2].texture
        if st:IsShown() then
          local sa, c = slots(st), corners(st)
          local lo, hi = 0, 0
          local yb, yt = math.huge, -math.huge
          for k = 1, 4 do yb, yt = math.min(yb, c[k][2]), math.max(yt, c[k][2]) end
          for k = 1, 4 do
            if near(c[k][2], yb, 1e-9) then lo = math.max(lo, sa[k]) end
            if near(c[k][2], yt, 1e-9) then hi = math.max(hi, sa[k]) end
          end
          if lo > 0 and lo < 1 then
            assert.is_true(lo > hi, string.format("its bottom %.3f, its top %.3f at %.3f", lo, hi, when))
            found = true
          end
        end
      end
      assert.is_true(found, "traced part way")
      run:Release()
      -- On the left: flipped as the frame's art is, unless Chrome.Mirror is false.
      for _, mirror in ipairs({ true, false }) do
        local s = copy(TEST)
        if mirror == false then s.Open.Chrome.Mirror = false end
        theme(s)
        run = gilt:Begin(panelOn("LEFT", 1, 1, true), "Open")
        run:Draw(TEST.Open.Chrome.Time[2])
        local uv = uvBox(run.studs[1].texture)
        local flipped = mirror ~= false
        assert.is_true(near(uv.lt[1], flipped and 1 or 0, 1e-9) and near(uv.rt[1], flipped and 0 or 1, 1e-9),
          "Mirror " .. tostring(mirror))
        run:Release()
      end
    end)

    it("puts the frame's studs where the rest ornaments do, traced in with the frame, sinking with the car", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = gilt:Begin(panelOn(side, 1, 1, true), phase)
          run:Draw(phase == "Open" and TEST.Open.Chrome.Time[2] or TEST.Close.Sheet.In[2])
          local want = { { 984, 996, 830, 842 }, { 984, 996, 358, 370 }, { 1404, 1416, 830, 842 },
            { 1404, 1416, 358, 370 }, { 1223, 1235, 284, 296 } }
          assert.are.equal(#want, #run.studs)
          for k, st in ipairs(run.studs) do
            local l, r, b, tp = bounds(st.texture)
            local w = want[k]
            if side == "LEFT" then w = { 2400 - w[2], 2400 - w[1], w[3], w[4] } end
            assert.is_true(near(l, w[1], 1e-6) and near(r, w[2], 1e-6) and near(b, w[3], 1e-6) and near(tp, w[4], 1e-6),
              side .. " " .. phase .. " stud " .. k)
            assert.is_true(near(alpha(st.texture), 1, 1e-9))
          end
          if phase == "Close" then
            local Si = TEST.Close.Sink.Time
            run:Draw((Si[1] + Si[2]) / 2)
            local dy = run:sinkAt((Si[1] + Si[2]) / 2)
            local _, _, b = bounds(run.studs[1].texture)
            assert.is_true(near(b, 830 + dy, 1e-6), "riding the car")
          else
            run:Draw(TEST.Open.Chrome.Time[1])
            for _, st in ipairs(run.studs) do assert.is_false(st.texture:IsShown() and alpha(st.texture) > 0) end
          end
          run:Release()
        end
      end
    end)

    it("draws the mirror image on a panel on the left of the screen, its doors' light unflipped", function()
      local A = gilt:Begin(panelOn("RIGHT"), "Close")
      local B = gilt:Begin(panelOn("LEFT"), "Close")
      local t = 0.5
      A:Draw(t)
      B:Draw(t)
      for k = 1, 2 do
        local fa, fb = { bounds(A.leaves[k].fill) }, { bounds(B.leaves[k].fill) }
        assert.is_true(near(fa[1], fb[1], 1e-6) and near(fa[2], fb[2], 1e-6), "symmetric doors the same on screen")
        local ua, ub = uvBox(A.leaves[k].fill), uvBox(B.leaves[k].fill)
        assert.is_true(near(ua.lt[1], ub.lt[1], 1e-9) and near(ua.rt[1], ub.rt[1], 1e-9), "unflipped " .. k)
      end
      A:Release()
      B:Release()
    end)
  end)

  describe("on the screen", function()
    local SW, SH = 1920, 1200
    local function full(side)
      local left = side == "LEFT" and 0 or SW - 458
      return { side = side, BodyRect = function() return left, SH, SH, 458, 1 end,
        IsSmall = function() return false end }
    end

    it("tiles the window's cells and the sheet from where the panel's own fill starts (its FillRect: past a docked "
      .. "body's edge)", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local panel = full(side)
          local fl, ft = side == "LEFT" and -37 or SW - 461, SH - 5
          panel.FillRect = function() return fl, ft, 458 + 40, SH end
          local run = gilt:Begin(panel, phase)
          run:Draw(phase == "Open" and TEST.Open.Away[1] or TEST.Close.Sheet.In[2])
          local textures = {}
          if phase == "Open" then
            for _, c in ipairs(run.cells) do table.insert(textures, c.texture) end
          else
            table.insert(textures, run.sheet.texture)
          end
          assert.is_true(#textures > 0)
          for _, t in ipairs(textures) do
            local cc, uv = corners(t), { t:GetTexCoord() }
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
          local run = gilt:Begin(panel, phase)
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

    it("keeps every corner within TRAVEL_SPEED for every body, scale and screen, never shifting Reveal or Away",
      function()
      local s = shipped()
      local R, A = s.Open.Reveal, s.Open.Away
      local cases = {}
      for _, height in ipairs({ 1200, 2160, 4320 }) do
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
            local run = gilt:Begin({ side = side, BodyRect = function() return left, height, h, w, scale end }, phase)
            if phase == "Open" then
              assert.are.equal(R[2], gilt:OpenTime(), what)
              assert.are.same({ A[1], A[2] }, run.away, what)
            end
            corneredSpeed(run, 0, run.clear, 0.002, scale, what .. " " .. phase)
            run:Release()
          end
        end
      end)
      UIParent:SetSize(1920, 1200)
      assert.is_true(ok, tostring(err))
    end)
  end)

  describe("the shipped numbers", function()
    it("tile the rise and the sheet at the body art's file size, as the fill does, on both sides", function()
      local s = shipped()
      assert.are.equal(256, s.Open.Rise.Tile)
      assert.are.equal(256, s.Close.Sheet.Tile)
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = gilt:Begin(panelOn(side), "Open")
        run:Draw(s.Open.Rise.Time[2])
        for _, c in ipairs(run.cells) do
          local cc, uv = corners(c.texture), { c.texture:GetTexCoord() }
          for k = 1, 4 do
            assert.is_true(near(uv[2 * k - 1], (cc[k][1] - L) / 256, 1e-6) and near(uv[2 * k], (T - cc[k][2]) / 256,
              1e-6))
          end
        end
        run:Release()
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
                local run = gilt:Begin(bodyOn(side, size[1], size[2], size[3], size[4]), phase)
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

    it("report a size for every part that grows or turns", function()
      shipped()
      local run = gilt:Begin(bodyOn("RIGHT", 1000, 458), "Open")
      local names = run:sizes(0.3)
      for _, want in ipairs({ "ray1", "ray13", "rayLength1", "crown", "glint1", "step1" }) do
        assert.is_true(names[want] ~= nil, want)
      end
      run:Release()
      run = gilt:Begin(bodyOn("RIGHT", 1000, 458), "Close")
      names = run:sizes(0.6)
      for _, want in ipairs({ "doors", "needle", "sink", "bubble1" }) do
        assert.is_true(names[want] ~= nil, want)
      end
      run:Release()
    end)

    it("keep every corner within TRAVEL_SPEED, across and down together: small, full and huge", function()
      shipped()
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 }, { 3000, 2000, 1 }, { 500, 1400, 1 },
        { 1400, 300, 1 } }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = gilt:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), phase)
          corneredSpeed(run, 0, run.clear, 0.001, size[3], phase .. " " .. size[2] .. " x " .. size[1])
          run:Release()
        end
      end
    end)

    -- Where two motions add, each is capped so their sum stays in TRAVEL_SPEED: the needle's tip riding the sinking
    -- car (each held to half), the crown rising (its drop), a bubble rising and wobbling (most of it and a fifth). A tall
    -- room so no cap is the room's.
    it("keep every corner within TRAVEL_SPEED where motions add: the needle on the sinking car, the crown's rise, a "
      .. "bubble's rise and wobble", function()
      local s = copy(SHIPPED)
      s.Open.Margin, s.Close.Margin = 3000, 3000
      s.Open.Crown.Size, s.Open.Crown.Time = 2000, { 0.5, 0.65 }
      s.Close.Dial.Size, s.Close.Dial.Sweep, s.Close.Dial.Time = 900, 180, { 0.5, 0.9 }
      s.Close.Sink.Depth, s.Close.Sink.Time = 5000, { 0.62, 0.86 }
      s.Close.Bubbles.Rise, s.Close.Bubbles.Wobble, s.Close.Bubbles.Size = 9000, 400, 40
      assert.are.same({}, gilt:Check(s, DECO))
      theme(s)
      UIParent:SetSize(8000, 8000)
      local ok, err = pcall(function()
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = gilt:Begin(bodyOn("RIGHT", 300, 400, 1, true, 3600, 4000), phase)
          assert.is_true(phase == "Open" or run.sinkDist > 0.2 * gilt.TRAVEL_SPEED * 0.24, "the car sinks far")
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
        local run = gilt:Begin(bodyOn("RIGHT", 1000, 458), phase)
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
        gilt:Init()
        local clock = os.clock()
        for _ = 1, 20 do
          local run = gilt:Begin(bodyOn("RIGHT", 1000, 458), phase)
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
          s.Open.Glint, s.Open.Step, s.Open.Chrome, s.Open.Rays = nil, nil, nil, nil
          s.Close.Seam, s.Close.Dial, s.Close.Bubbles, s.Close.Chrome, s.Close.Crown = nil, nil, nil, nil, nil
        end,
        function(s)
          s.Open.Rays.Count, s.Open.Glint.Count, s.Close.Bubbles.Count = 0, 0, 0
          s.Open.Rise.Tile, s.Close.Sheet.Tile, s.Close.Doors.Tile = nil, nil, nil
          s.Open.Rise.Lag, s.Close.Doors.Width, s.Close.Sink.Depth = 0, 0, 0
        end,
        function(s)
          s.Open.Margin, s.Close.Margin = 0, 0
        end,
        function(s)
          s.Open.Rays.Count, s.Open.Rays.Length, s.Open.Rays.Width = 1, 3000, 400
          s.Open.Crown.Size, s.Close.Dial.Size, s.Close.Doors.Size = 900, 900, 2000
          s.Open.Rise.Columns = gilt.MAX_COLS
          s.Close.Bubbles.Size, s.Close.Bubbles.Wobble, s.Close.Bubbles.Rise = 300, 400, 9000
          s.Open.Chrome.Full.Top = { Out = 300, Width = 200 }
          s.Close.Chrome.Small.Inner = { Out = 400, Width = 600 }
          s.Close.Sink.Depth = 5000
        end,
        function(s)
          s.Open.Margin, s.Close.Margin, s.Open.Rays.Spread, s.Close.Dial.Sweep = 0, 0, 0, 0
          s.Open.Crown.Small.Y, s.Open.Crown.Full.Y = 2000, -2000
        end,
      }
      for n, change in ipairs(cases) do
        local s = copy(SHIPPED)
        change(s)
        assert.are.same({}, gilt:Check(s, DECO), n)
        theme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 30, 20, 1 }, { 0, 400, 1 }, { 600, 0, 1 }, { 0, 0, 1 } }) do
          local h, w, sc = size[1], size[2], size[3]
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            for _, small in ipairs({ false, true }) do
              for _, phase in ipairs({ "Open", "Close" }) do
                local run = gilt:Begin(bodyOn(side, h, w, sc, small), phase)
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
      local run = gilt:Begin(panelOn(), "Close")
      run:Linger(TEST.Close.Hide)
      assert.is_true(gilt.living[run] == true)
      assert.is_not_nil(driver():GetScript("OnUpdate"))
      for _ = 1, 400 do step(0.01) end
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)

    it("gives every texture back to the pool on Release, once", function()
      local before = #gilt.pool
      local run = gilt:Begin(panelOn(), "Open")
      local n = #run.taken
      assert.are.equal(before - math.min(before, n), #gilt.pool)
      run:Release()
      assert.are.equal(before - math.min(before, n) + n, #gilt.pool)
      run:Release()
      assert.are.equal(before - math.min(before, n) + n, #gilt.pool)
      for _, t in ipairs(gilt.pool) do assert.is_false(t:IsShown()) end
    end)

    it("hands a pooled texture out with no gradient, texture coordinates, corners or draw layer left from its last run",
      function()
      local run = gilt:Begin(panelOn(), "Open")
      run:Draw(0.6)
      run:Release()
      local again = gilt:Begin(panelOn(), "Close")
      for _, t in ipairs(again.taken) do
        assert.is_nil(t._gradient)
        assert.is_false(t:IsShown())
      end
      again:Release()
    end)

    it("gives back what it took when its Begin fails part way", function()
      local s = copy(TEST)
      -- (a colour its theme lacks: style:RGBA raises, after the sheet, frame, doors and dial were taken)
      s.Close.Bubbles.Color = "NoSuchColour"
      theme(s)
      local function out()
        return #gilt.pool
      end
      local warm = gilt:Begin(panelOn(), "Open")
      warm:Release()
      local before = out()
      assert.is_false(pcall(gilt.Begin, gilt, panelOn(), "Close"))
      assert.is_true(out() >= before)
      for _, t in ipairs(gilt.pool) do assert.is_false(t:IsShown()) end
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = gilt:Begin(panel, "Close")
      run:Linger(0.3)
      local other = gilt:Begin(panelOn(), "Close")
      other:Linger(0.3)
      gilt:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(gilt.living[other] == true)
      other:Release()
    end)

    it("hands a close begun while the open still lingers a clean layer: the open given back, nothing of it drawn",
      function()
      local panel = panelOn()
      local open = gilt:Begin(panel, "Open")
      open:Linger(TEST.Open.Reveal[2])
      step(0.05)
      assert.is_true(gilt.living[open] == true)
      -- HeraldHooks' releaseAll gives back every engine's lingering runs of the panel before the close begins.
      for _, engine in ipairs(ns.PanelEngines) do engine:ReleasePanel(panel) end
      assert.is_true(open.released)
      local close = gilt:Begin(panel, "Close")
      close:Draw(0.3)
      for _, t in ipairs(open.taken) do assert.is_false(t:IsShown()) end
      local mine = {}
      for _, t in ipairs(close.taken) do mine[t] = true end
      for _, t in ipairs(gilt.pool) do assert.is_nil(mine[t]) end
      close:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      gilt.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = gilt:Begin(panelOn(), "Close")
      local good = gilt:Begin(panelOn(), "Close")
      bad:Linger(0.3)
      good:Linger(0.3)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(gilt.living[good] == true)
      gilt.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = gilt:Begin(panelOn(), "Open")
      run:Linger(0.8)
      gilt:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)
end)
