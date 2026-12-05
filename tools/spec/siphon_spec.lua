-- siphon_spec.lua -- ns.Siphon (themes/next/Siphon.lua): a Next theme's panel opening as a point of violet light at
-- the body's bottom middle splits into two ley-line tracers that run round the window's outline and meet at its top
-- middle in a flare where the crescent-and-lily sigil blooms, ley veins sweeping down and the body's art filling in from
-- the traced lines inward; and closing as the body's cells are siphoned in a swirling vortex into a goblet of arcwine
-- that fills, glows and fades into motes (Panel.Siphon; the Races - Nightborne theme).
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Siphon.lua"))("BetterBags-Themes", ns)
local siphon = ns.Siphon

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

-- The test siphon: a Margin of 100, roomy enough that nothing is held in but where a test says so; the body's art tiled
-- every 200 (not the shipped 256) so a test of where the art lies sees the tile.
local SIPH = {
  Open = {
    Reveal = { 0.76, 0.95 },
    Away = { 0.95, 1.1 },
    Margin = 100,
    Spark = { Texture = "Head", Color = "Arcane", Size = 48, Time = { 0, 0.1 } },
    Lines = { Texture = "Trail", Head = "Head", Color = "Arcane", Width = 12, Trail = 1, Time = { 0.03, 0.42 },
      Glow = 0.7, HeadSize = 40 },
    Flare = { Texture = "Flare", Sigil = "Sigil", Color = "Arcane", SigilColor = "Gold", Size = 120,
      Time = { 0.42, 0.62 } },
    Veins = { Texture = "Trail", Color = "Ley", Count = 5, Width = 8, Time = { 0.42, 0.64 } },
    Fill = { Texture = "Body", Color = "White", Tile = 200, Cell = 64, Time = { 0.3, 0.74 }, Tint = "Violet" },
    Motes = { Texture = "Mote", Colors = { "Arcane", "Ley", "Gold" }, Count = 28, Size = { 8, 18 },
      Life = { 0.4, 0.8 }, Drift = 60 },
  },
  Close = {
    Hide = 0.3,
    Vanish = { 0.12, 0.3 },
    Margin = 100,
    Body = { Texture = "Body", Color = "White", Tile = 200, In = { 0, 0.12 }, Cell = 56, Jitter = 0.25 },
    Goblet = { Texture = "Goblet", Glow = "GobletGlow", Color = "White", GlowColor = "Arcane", Size = 120,
      MaxShare = 0.5, Mouth = { 0.16, 0.08, 0.84 }, Bowl = { 0.10, 0.46 }, Foot = 0.96, In = { 0, 0.2 },
      Out = { 1.35, 1.55 } },
    Siphon = { Time = { 0.3, 1.1 }, Turns = 1.25, Stretch = 1.8, Tint = "Wine", Wisp = "Mote" },
    Stream = { Texture = "Stream", Color = "Wine", Width = 10, Time = { 0.32, 1.15 } },
    Wine = { Texture = "Wine", Meniscus = "Meniscus", Color = "White", MeniscusColor = "Moon" },
    Glow = { Time = { 1.1, 1.35 }, Shimmer = 0.3, Gleam = "Head", GleamColor = "Moon" },
    Motes = { Texture = "Mote", Colors = { "Arcane", "Wine", "Gold" }, Count = 30, Size = { 5, 12 },
      Life = { 0.4, 0.8 }, Rise = 70 },
  },
}

-- The shipped numbers: the Races - Nightborne theme's own Panel.Siphon (themes/next/Nightborne.lua), with its palette,
-- art and fill.
local NIGHTBORNE
assert(loadfile(THEMES .. "themes/next/Nightborne.lua"))("BetterBags-Themes",
  { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\", RegisterNextTheme = function(t) NIGHTBORNE = t end })
local SHIPPED = NIGHTBORNE.Panel.Siphon

-- The body: left 1000, top 900, 400 x 600 (to 300), its middle 1200, 600.
local L, T, B, R, CX, CY = 1000, 900, 300, 1400, 1200, 600
local PALETTE = NIGHTBORNE.Palette

local function near(a, b, eps)
  return math.abs(a - b) <= (eps or 1e-6)
end

local function clamp(x, a, b)
  return math.max(a, math.min(b, x))
end

local function smoothstep(e0, e1, x)
  local t = clamp((x - e0) / (e1 - e0), 0, 1)
  return t * t * (3 - 2 * t)
end

local function corners(t)
  local ulx, uly = t:GetVertexOffset(1)
  local llx, lly = t:GetVertexOffset(2)
  local urx, ury = t:GetVertexOffset(3)
  local lrx, lry = t:GetVertexOffset(4)
  return { { ulx, uly + 1 }, { llx, lly }, { urx + 1, ury + 1 }, { lrx + 1, lry } }
end

local function box(t)
  local l, r, b, tp = math.huge, -math.huge, math.huge, -math.huge
  for _, p in ipairs(corners(t)) do
    l, r = math.min(l, p[1]), math.max(r, p[1])
    b, tp = math.min(b, p[2]), math.max(tp, p[2])
  end
  return l, r, b, tp
end

local function middle(t)
  local x, y = 0, 0
  for _, p in ipairs(corners(t)) do
    x, y = x + p[1] / 4, y + p[2] / 4
  end
  return x, y
end

local function alpha(t)
  local g = t._gradient
  if g ~= nil then
    return math.max(g.min.a, g.max.a)
  end
  return (select(4, t:GetVertexColor()))
end

local function seen(t)
  return t:IsShown() and alpha(t) or 0
end

local function across(t)
  local g, out = t._gradient, {}
  for i = 0, 10 do
    out[i + 1] = g ~= nil and g.min.a + (g.max.a - g.min.a) * i / 10 or (select(4, t:GetVertexColor()))
  end
  return out
end

local function area(t)
  local c = corners(t)
  local p = { c[1], c[2], c[4], c[3] }
  local a = 0
  for i = 1, 4 do
    local q, r = p[i], p[i % 4 + 1]
    a = a + q[1] * r[2] - r[1] * q[2]
  end
  return math.abs(a) / 2
end

local function cornerAt(t, x, y)
  local c, uv = corners(t), { t:GetTexCoord() }
  local best, k0 = math.huge, 1
  for k = 1, 4 do
    local d = (c[k][1] - x) ^ 2 + (c[k][2] - y) ^ 2
    if d < best then best, k0 = d, k end
  end
  return c[k0], uv[2 * k0 - 1], uv[2 * k0], math.sqrt(best)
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

local function spanV(t)
  local uv = { t:GetTexCoord() }
  return math.min(uv[2], uv[4], uv[6], uv[8]), math.max(uv[2], uv[4], uv[6], uv[8])
end

-- The distance from a point to the rect l, r, b, t's outline.
local function toOutline(x, y, l, r, b, t)
  local dx = math.max(l - x, 0, x - r)
  local dy = math.max(b - y, 0, y - t)
  if dx > 0 or dy > 0 then
    return math.sqrt(dx * dx + dy * dy)
  end
  return math.min(x - l, r - x, y - b, t - y)
end

describe("ns.Siphon", function()
  local savedRandom

  local function theme(spec, palette)
    UseNextTheme({
      Palette = palette or PALETTE,
      Textures = { Head = "head.png", Trail = "trail.png", Flare = "flare.png", Sigil = "sigil.png", Body = "body.png",
        Mote = "mote.png", Goblet = "goblet.png", GobletGlow = "goblet_glow.png", Stream = "stream.png",
        Wine = "wine.png", Meniscus = "meniscus.png" },
      Panel = { Siphon = spec },
    })
  end

  local function panelOn(side, scale, strength, h, w)
    local s = scale or 1
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, h or 600 * s, w or 400 * s, s end,
      frame = strength and { GetAlpha = function() return strength end } or nil }
  end

  local function bodyOn(side, h, w, sc)
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, h, w, sc or 1 end }
  end

  local function driver()
    return siphon:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded(start)
    local seed = start or 11
    siphon.Random = function()
      seed = (seed * 16807) % 2147483647
      return seed / 2147483647
    end
  end

  local function shapes(run, mirror, axis)
    local out = {}
    for _, t in ipairs(run.taken) do
      if t:IsShown() then
        local c = corners(t)
        local pts = {}
        for k = 1, 4 do
          local x = mirror and 2 * axis - c[k][1] or c[k][1]
          table.insert(pts, string.format("%.3f,%.3f", x, c[k][2]))
        end
        table.sort(pts)
        table.insert(out, table.concat(pts, " ") .. " " .. tostring(t:GetTexture()))
      end
    end
    table.sort(out)
    return out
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
        string.format("%s %s at %.3f, %.3f", what, tostring(t:GetTexture()), p[1], p[2]))
    end
  end

  local function inside(run, h, w, margin, what)
    for _, t in ipairs(run.taken) do
      if t:IsShown() then
        assert.is_true(finiteQuad(t), what .. " " .. tostring(t:GetTexture()) .. " not finite")
        within(t, L - margin, L + w + margin, T - h - margin, T + margin, what)
        assert.is_true(bothRound(t), what .. " " .. tostring(t:GetTexture()))
      end
    end
  end

  -- No shown quad's middle moving more than most units between two draws dt apart, its strength changing by more than
  -- 0.06, or a quad of more than a few units' area showing or hiding at more than 0.06 of strength (a line growing out of
  -- its end shows at its width and no length).
  local function smooth(run, t0, t1, dt, most, what)
    local was = {}
    -- A line growing out of its end shows at its width and one step's length.
    local Ln = run.timing.Lines
    local lineWidth = (run.phase == "Open" and Ln and Ln.Width or 3) * run.s + 2
    for at = t0, t1, dt do
      run:Draw(at)
      for _, t in ipairs(run.taken) do
        local w = was[t]
        if t:IsShown() then
          local tex = tostring(t:GetTexture())
          assert.is_true(finiteQuad(t), what .. " " .. tex .. " not finite at " .. at)
          local x, y = middle(t)
          local a = alpha(t) / math.max(run:owns()[t] or 1, 1e-9)
          if w then
            local d = math.sqrt((x - w[1]) ^ 2 + (y - w[2]) ^ 2)
            assert.is_true(d <= most, string.format("%s %s at %.4f moved %.2f", what, tex, at, d))
            assert.is_true(math.abs(a - w[3]) <= 0.06,
              string.format("%s %s at %.4f strength %.3f to %.3f", what, tex, at, w[3], a))
          else
            assert.is_true(a <= 0.06 or area(t) <= 25 + 2 * most * lineWidth,
              string.format("%s %s at %.4f showed at %.3f, %.2f units square", what, tex, at, a, area(t)))
          end
          was[t] = { x, y, a, area(t) }
        else
          if w then
            assert.is_true(w[3] <= 0.06 or w[4] <= 25 + 2 * most * lineWidth,
              string.format("%s %s at %.4f hid at %.3f", what, tostring(t:GetTexture()), at, w[3]))
          end
          was[t] = nil
        end
      end
    end
  end

  local function shippedTheme(spec)
    UseNextTheme({ Palette = NIGHTBORNE.Palette, Textures = NIGHTBORNE.Textures,
      Panel = { Fill = NIGHTBORNE.Panel.Fill, Siphon = spec } })
  end

  local function shipped()
    shippedTheme(copy(SHIPPED))
    return copy(SHIPPED)
  end

  -- How fast a texture's strength (of its own) rises or falls at most, a share a second, sampled every dt.
  local function steepest(run, t, t0, t1, dt)
    local own = run:owns()[t] or 1
    local was, most = nil, 0
    for at = t0, t1, dt do
      run:Draw(at)
      local a = seen(t) / own
      if was then most = math.max(most, math.abs(a - was) / dt) end
      was = a
    end
    return most
  end

  before_each(function()
    savedRandom = siphon.Random
    seeded()
    siphon:Init()
    theme(copy(SIPH))
  end)

  after_each(function()
    siphon:Init()
    siphon.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Siphon.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Siphon)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive, after those loaded before it", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Siphon.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Siphon }, with.PanelEngines)
    end)

    it("keeps the family's contract", function()
      assert.are.equal(0.95, siphon.BUDGET)
      assert.are.equal(0.03, siphon.MIN_SPAN)
      assert.are.equal(0.12, siphon.FADE_TIME)
      assert.are.equal(0.15, siphon.PANEL_FADE)
      assert.are.equal(5000, siphon.TRAVEL_SPEED)
      for _, name in ipairs({ "Init", "Random", "Spec", "Opens", "Closes", "OpenLock", "OpenTime", "CloseTime",
        "ClearTime", "Layer", "Begin", "ReleasePanel", "Step", "Check" }) do
        assert.are.equal("function", type(siphon[name]), name)
      end
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = siphon:Begin(panelOn(), phase)
        for _, name in ipairs({ "Draw", "Unfold", "Raise", "Linger", "Release" }) do
          assert.are.equal("function", type(run[name]), name)
        end
        assert.are.equal("table", type(run.taken))
        run:Release()
      end
    end)
  end)

  describe("Check", function()
    it("finds nothing wrong with a whole siphon, or the shipped numbers", function()
      assert.are.same({}, siphon:Check(copy(SIPH)))
      assert.are.same({}, siphon:Check(copy(SHIPPED), NIGHTBORNE))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(SIPH)
      s.Open.Lines.Colour = "White"
      s.Close.Goblet.Speed = 3
      s.Close.Motes = 4
      s.Open.Veins = "yes"
      local problems = siphon:Check(s)
      assert.is_true(has(problems, "Panel.Siphon.Open.Lines.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Siphon.Close.Goblet.Speed: no such part"))
      assert.is_true(has(problems, "Panel.Siphon.Close.Motes: a table"))
      assert.is_true(has(problems, "Panel.Siphon.Open.Veins: a table"))
      assert.are.same({ "Panel.Siphon: a table" }, siphon:Check(4))
      s = copy(SIPH)
      s.Middle = {}
      assert.is_true(has(siphon:Check(s), "Panel.Siphon.Middle: no such part"))
    end)

    it("needs a Reveal inside the bank's second, a Hide, the panel faded out by it, Away long and after Reveal, and "
      .. "Reveal and Vanish at least PANEL_FADE", function()
      local s = copy(SIPH)
      s.Open.Reveal = { 0.7, 1.2 }
      s.Close.Hide = nil
      local problems = siphon:Check(s)
      assert.is_true(has(problems, "Panel.Siphon.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Siphon.Close.Hide: more than nothing"))
      s = copy(SIPH)
      s.Close.Vanish = { 0.1, 0.5 }
      assert.is_true(has(siphon:Check(s), "Panel.Siphon.Close.Vanish: ends by Hide"))
      s = copy(SIPH)
      s.Open.Away = { 0.85, 1.0 }
      assert.is_true(has(siphon:Check(s), "Panel.Siphon.Open.Away: from no earlier than Reveal's end"))
      s.Open.Away = { 0.95, 1.0 }
      assert.is_true(has(siphon:Check(s), "Panel.Siphon.Open.Away: at least " .. siphon.FADE_TIME .. " long"))
      s.Open.Away = nil
      assert.is_true(has(siphon:Check(s), "Panel.Siphon.Open.Away: two numbers from 0, the first earlier"))
      s = copy(SIPH)
      s.Open.Reveal, s.Close.Vanish = { 0.85, 0.95 }, { 0.2, 0.3 }
      problems = siphon:Check(s)
      assert.is_true(has(problems, "Panel.Siphon.Open.Reveal: at least 0.15 long"))
      assert.is_true(has(problems, "Panel.Siphon.Close.Vanish: at least 0.15 long"))
    end)

    it("orders the open: the lines after the spark starts, the flare and veins from the lines' end, the fill after the "
      .. "lines start and in by Reveal's start", function()
      local s = copy(SIPH)
      s.Open.Lines.Time = { 0, 0.42 }
      s.Open.Spark.Time = { 0.02, 0.1 }
      assert.is_true(has(siphon:Check(s), "Panel.Siphon.Open.Lines.Time: from the spark's start"))
      s = copy(SIPH)
      s.Open.Flare.Time = { 0.4, 0.62 }
      s.Open.Veins.Time = { 0.38, 0.62 }
      local problems = siphon:Check(s)
      assert.is_true(has(problems, "Panel.Siphon.Open.Flare.Time: from the lines' end"))
      assert.is_true(has(problems, "Panel.Siphon.Open.Veins.Time: from the lines' end"))
      s = copy(SIPH)
      s.Open.Fill.Time = { 0.02, 0.8 }
      problems = siphon:Check(s)
      assert.is_true(has(problems, "Panel.Siphon.Open.Fill.Time: from the lines' start"))
      assert.is_true(has(problems, "Panel.Siphon.Open.Fill.Time: in by Reveal's start"))
      s = copy(SIPH)
      s.Open.Fill.Time = { 0.5, 0.55 }
      assert.is_true(has(siphon:Check(s), "Panel.Siphon.Open.Fill.Time: at least " .. siphon.FILL_IN .. " long"))
      assert.is_true(siphon.FILL_IN >= siphon.FADE_TIME)
    end)

    it("orders the close: the body up by Vanish over FADE_TIME, the goblet in before the siphon, the siphon from "
      .. "Vanish's end and long enough to travel, the stream in it, the glow after it, Out after the glow", function()
      local s = copy(SIPH)
      s.Close.Body.In = { 0, 0.15 }
      s.Close.Goblet.In = { 0, 0.35 }
      s.Close.Siphon.Time = { 0.25, 1.1 }
      local problems = siphon:Check(s)
      assert.is_true(has(problems, "Panel.Siphon.Close.Body.In: up by Vanish's start"))
      assert.is_true(has(problems, "Panel.Siphon.Close.Goblet.In: in by the siphon's start"))
      assert.is_true(has(problems, "Panel.Siphon.Close.Siphon.Time: from Vanish's end"))
      s = copy(SIPH)
      s.Close.Body.In = { 0, 0.08 }
      s.Close.Goblet.In = { 0, 0.1 }
      s.Close.Goblet.Out = { 1.35, 1.4 }
      s.Close.Siphon.Time = { 0.3, 0.6 }
      problems = siphon:Check(s)
      assert.is_true(has(problems, "Panel.Siphon.Close.Body.In: at least 0.12 long"))
      assert.is_true(has(problems, "Panel.Siphon.Close.Goblet.In: at least 0.12 long"))
      assert.is_true(has(problems, "Panel.Siphon.Close.Goblet.Out: at least 0.12 long"))
      assert.is_true(has(problems, "Panel.Siphon.Close.Siphon.Time: at least "
        .. math.floor(2 * siphon.FADE_TIME / siphon.SIPHON_TRAVEL * 1000 + 0.5) / 1000 .. " long"))
      s = copy(SIPH)
      s.Close.Stream.Time = { 0.2, 1.1 }
      s.Close.Glow.Time = { 1.0, 1.35 }
      s.Close.Goblet.Out = { 1.3, 1.55 }
      problems = siphon:Check(s)
      assert.is_true(has(problems, "Panel.Siphon.Close.Stream.Time: from the siphon's start"))
      assert.is_true(has(problems, "Panel.Siphon.Close.Glow.Time: from the siphon's end"))
      assert.is_true(has(problems, "Panel.Siphon.Close.Goblet.Out: from the glow's end"))
      -- The goblet stays until the siphon has done and the stream has stopped, with a glow or without (bug review 3).
      s = copy(SIPH)
      s.Close.Glow = nil
      s.Close.Goblet.Out = { 0.4, 0.6 }
      assert.is_true(has(siphon:Check(s), "Panel.Siphon.Close.Goblet.Out: from the siphon's end"))
      s = copy(SIPH)
      s.Close.Stream.Time = { 0.32, 1.7 }
      assert.is_true(has(siphon:Check(s), "Panel.Siphon.Close.Stream.Time: ends by the goblet's Out"))
    end)

    it("needs what a run needs of each part, and art for every part it draws", function()
      local s = copy(SIPH)
      s.Open.Spark.Time = nil
      s.Open.Lines.Width = nil
      s.Open.Flare.Size = nil
      s.Open.Veins.Count = nil
      s.Open.Fill.Cell = nil
      s.Open.Motes.Life = nil
      s.Close.Body.Cell = nil
      s.Close.Goblet.Mouth = nil
      s.Close.Siphon.Time = nil
      s.Close.Stream.Width = nil
      s.Close.Glow.Time = nil
      s.Close.Motes.Size = nil
      local problems = siphon:Check(s)
      for _, want in ipairs({ "Open.Spark.Time: two numbers from 0", "Open.Lines.Width: more than nothing",
        "Open.Flare.Size: more than nothing", "Open.Veins.Count: a whole number from 0",
        "Open.Fill.Cell: more than nothing", "Open.Motes.Life: more than nothing", "Close.Body.Cell: more than nothing",
        "Close.Goblet.Mouth: three shares", "Close.Siphon.Time: two numbers from 0",
        "Close.Stream.Width: more than nothing", "Close.Glow.Time: two numbers from 0",
        "Close.Motes.Size: two numbers more than nothing" }) do
        assert.is_true(has(problems, "Panel.Siphon." .. want), want)
      end
      s = copy(SIPH)
      for _, P in ipairs({ s.Open.Spark, s.Open.Lines, s.Open.Flare, s.Open.Veins, s.Open.Fill, s.Open.Motes,
        s.Close.Body, s.Close.Goblet, s.Close.Stream, s.Close.Wine, s.Close.Motes }) do
        P.Texture = nil
      end
      s.Open.Lines.Head, s.Open.Flare.Sigil, s.Close.Goblet.Glow, s.Close.Wine.Meniscus = nil, nil, nil, nil
      problems = siphon:Check(s)
      for _, path in ipairs({ "Open.Spark.Texture", "Open.Lines.Texture", "Open.Flare.Texture", "Open.Veins.Texture",
        "Open.Fill.Texture", "Open.Motes.Texture", "Close.Body.Texture", "Close.Goblet.Texture", "Close.Stream.Texture",
        "Close.Wine.Texture", "Close.Motes.Texture", "Open.Lines.Head", "Open.Flare.Sigil", "Close.Goblet.Glow",
        "Close.Wine.Meniscus" }) do
        assert.is_true(has(problems, "Panel.Siphon." .. path .. ": a texture"), path)
      end
    end)

    it("refuses what the runtime cannot run: counts, shares, the goblet's canvas, sizes out of range", function()
      local s = copy(SIPH)
      s.Open.Veins.Count = 2.5
      s.Open.Motes.Count = -1
      s.Open.Lines.Trail = 0
      s.Open.Lines.Glow = 1.5
      s.Open.Motes.Size = { 14, 6 }
      s.Close.Goblet.MaxShare = 0
      s.Close.Goblet.Mouth = { 0.84, 0.08, 0.16 }
      s.Close.Goblet.Bowl = { 0.46, 0.1 }
      s.Close.Goblet.Foot = 1.2
      s.Close.Body.Jitter = 0.5
      s.Close.Siphon.Turns = -1
      s.Close.Siphon.Stretch = 0.5
      s.Close.Glow.Shimmer = 1
      local problems = siphon:Check(s)
      for _, want in ipairs({ "Open.Veins.Count: a whole number from 0", "Open.Motes.Count: a whole number from 0",
        "Open.Lines.Trail: a share more than nothing, at most 1", "Open.Lines.Glow: a share from 0 to 1",
        "Open.Motes.Size: two numbers more than nothing", "Close.Goblet.MaxShare: a share more than nothing",
        "Close.Goblet.Mouth: three shares", "Close.Goblet.Bowl: two shares", "Close.Goblet.Foot: a share from 0 to 1",
        "Close.Body.Jitter: a share from 0, below a half", "Close.Siphon.Turns: no less than nothing",
        "Close.Siphon.Stretch: at least 1", "Close.Glow.Shimmer: a share from 0, below 1" }) do
        assert.is_true(has(problems, "Panel.Siphon." .. want), want)
      end
      -- The wine's full line inside the bowl, the bowl under the mouth.
      s = copy(SIPH)
      s.Close.Wine.Full = 0.5
      assert.is_true(has(siphon:Check(s), "Panel.Siphon.Close.Wine.Full: inside the goblet's Bowl"))
      s = copy(SIPH)
      s.Close.Goblet.Bowl = { 0.05, 0.46 }
      assert.is_true(has(siphon:Check(s), "Panel.Siphon.Close.Goblet.Bowl: below its Mouth"))
    end)

    it("names a colour or texture its theme does not have, every one a part names (Troll review 3)", function()
      local s = copy(SIPH)
      s.Open.Lines.Head, s.Open.Flare.Sigil, s.Open.Flare.SigilColor = "NoHead", "NoSigil", "Nope"
      s.Open.Fill.Tint, s.Open.Motes.Colors = "Nope2", { "Arcane", "Nope3" }
      s.Close.Goblet.Glow, s.Close.Goblet.GlowColor = "NoGlow", "Nope4"
      s.Close.Siphon.Tint, s.Close.Wine.Meniscus, s.Close.Wine.MeniscusColor = "Nope5", "NoMen", "Nope6"
      s.Close.Glow.Gleam, s.Close.Glow.GleamColor, s.Close.Stream.Color = "NoGleam", "Nope7", "Nope8"
      local problems = siphon:Check(s)
      for _, want in ipairs({ "Open.Lines.Head: no texture named NoHead", "Open.Flare.Sigil: no texture named NoSigil",
        "Open.Flare.SigilColor: no color named Nope", "Open.Fill.Tint: no color named Nope2",
        "Open.Motes.Colors: no color named Nope3", "Close.Goblet.Glow: no texture named NoGlow",
        "Close.Goblet.GlowColor: no color named Nope4", "Close.Siphon.Tint: no color named Nope5",
        "Close.Wine.Meniscus: no texture named NoMen", "Close.Wine.MeniscusColor: no color named Nope6",
        "Close.Glow.Gleam: no texture named NoGleam", "Close.Glow.GleamColor: no color named Nope7",
        "Close.Stream.Color: no color named Nope8" }) do
        assert.is_true(has(problems, "Panel.Siphon." .. want), want)
      end
      s = copy(SIPH)
      s.Open.Flare.SigilColor, s.Open.Lines.Head, s.Close.Stream.Texture = { 1, 0, 0, 1 }, "Interface\\h.png", 12345
      assert.are.same({}, siphon:Check(s))
      assert.are.same({}, siphon:Check(copy(SHIPPED), NIGHTBORNE))
      assert.is_true(has(siphon:Check(copy(SHIPPED)), "Panel.Siphon.Open.Spark.Texture: no texture named NightborneHead"))
      -- What Check refuses, Begin cannot draw.
      s = copy(SIPH)
      s.Close.Siphon.Tint = "Nope"
      theme(s)
      assert.is_false(pcall(siphon.Begin, siphon, panelOn(), "Close"))
    end)

    it("names a colour or texture as BetterBags resolves it: the theme's own, else what it inherits from Default",
      function()
      -- White is Default's (sonata/themes/next/default.lua), and so is Glow; a theme without them inherits them.
      local raw = { Palette = {}, Textures = {} }
      local only = { Open = { Reveal = { 0.76, 0.95 }, Away = { 0.95, 1.1 },
        Spark = { Texture = "Glow", Color = "White", Size = 48, Time = { 0, 0.1 } } } }
      local problems = siphon:Check(only, raw)
      assert.is_false(has(problems, "Open.Spark.Color"))
      assert.is_false(has(problems, "Open.Spark.Texture"))
      only.Open.Spark.Color = "NoSuchColour"
      assert.is_true(has(siphon:Check(only, raw), "Panel.Siphon.Open.Spark.Color: no color named NoSuchColour"))
    end)

    it("caps what a run makes: veins and motes; the fill and the body's cells", function()
      local s = copy(SIPH)
      s.Open.Veins.Count = siphon.MAX_VEINS + 1
      s.Open.Motes.Count = siphon.MAX_MOTES + 1
      s.Close.Motes.Count = siphon.MAX_MOTES + 1
      local problems = siphon:Check(s)
      for _, want in ipairs({ "Open.Veins.Count: at most " .. siphon.MAX_VEINS,
        "Open.Motes.Count: at most " .. siphon.MAX_MOTES, "Close.Motes.Count: at most " .. siphon.MAX_MOTES }) do
        assert.is_true(has(problems, "Panel.Siphon." .. want), want)
      end
      assert.is_true(siphon.MAX_CELLS <= 72)
      assert.is_true(siphon.FILL_CELLS <= 72)
      -- The open's veins (VEIN_SEGS quads each) and motes together, so its whole run stays under 100 (bug review 2).
      s = copy(SIPH)
      s.Open.Veins.Count = siphon.MAX_VEINS
      s.Open.Motes.Count = siphon.OPEN_EXTRA - siphon.VEIN_SEGS * siphon.MAX_VEINS + 1
      assert.is_true(has(siphon:Check(s), "Panel.Siphon.Open.Motes.Count: at most " .. siphon.OPEN_EXTRA
        .. " with " .. siphon.VEIN_SEGS .. " a vein"))
      s.Open.Motes.Count = s.Open.Motes.Count - 1
      assert.are.same({}, siphon:Check(s))
    end)

    it("takes fewer textures than the cost ceiling for any data Check takes, by construction: the open under 100, the "
      .. "close under 164 (bug review 1 and 2)", function()
      -- The open: the spark, two heads and their six line quads each, the flare and sigil, the fill, the veins and motes.
      assert.is_true(siphon.OPEN_PARTS + siphon.FILL_CELLS + siphon.OPEN_EXTRA < 100)
      -- The close: each cell and its wisp, the goblet's six parts (goblet, glow, wine, meniscus, stream, gleam), motes.
      assert.is_true(2 * siphon.MAX_CELLS + siphon.CLOSE_PARTS + siphon.MAX_MOTES < 164)
      local s = copy(SHIPPED)
      s.Open.Veins.Count = siphon.MAX_VEINS
      s.Open.Motes.Count = siphon.OPEN_EXTRA - siphon.VEIN_SEGS * siphon.MAX_VEINS
      s.Close.Motes.Count = siphon.MAX_MOTES
      assert.are.same({}, siphon:Check(s, NIGHTBORNE))
      shippedTheme(s)
      for _, size in ipairs({ { 800, 900, 0.75 }, { 600, 800, 1 }, { 1000, 458, 1 }, { 210, 151.2, 0.7 },
        { 1400, 2000, 1 } }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = siphon:Begin(bodyOn("RIGHT", size[1] * size[3], size[2] * size[3], size[3]), phase)
          local cap = phase == "Open" and 100 or 164
          assert.is_true(#run.taken < cap, string.format("%s %s x %s takes %d", phase, size[2], size[1], #run.taken))
          if phase == "Open" then
            assert.are.equal(siphon.OPEN_PARTS + #run.fill + siphon.VEIN_SEGS * #run.veins + #run.motes, #run.taken)
          else
            assert.are.equal(2 * #run.cells + siphon.CLOSE_PARTS + #run.motes, #run.taken)
          end
          run:Release()
        end
      end
    end)

    it("needs the part each part belongs to", function()
      local s = copy(SIPH)
      s.Open.Spark, s.Close.Goblet = nil, nil
      local problems = siphon:Check(s)
      for _, want in ipairs({ "Open.Lines: needs Spark", "Close.Siphon: needs Goblet" }) do
        assert.is_true(has(problems, "Panel.Siphon." .. want), want)
      end
      s = copy(SIPH)
      s.Open.Lines, s.Close.Siphon = nil, nil
      problems = siphon:Check(s)
      for _, want in ipairs({ "Open.Flare: needs Lines", "Open.Fill: needs Lines", "Open.Motes: needs Lines",
        "Close.Body: needs Siphon", "Close.Stream: needs Siphon", "Close.Wine: needs Siphon",
        "Close.Glow: needs Siphon" }) do
        assert.is_true(has(problems, "Panel.Siphon." .. want), want)
      end
      s = copy(SIPH)
      s.Open.Flare, s.Close.Body = nil, nil
      problems = siphon:Check(s)
      assert.is_true(has(problems, "Panel.Siphon.Open.Veins: needs Flare"))
      assert.is_true(has(problems, "Panel.Siphon.Close.Goblet: needs Body"))
      -- A phase with only its panel's part, or only some parts, is a phase.
      assert.are.same({}, siphon:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3, Vanish = { 0, 0.3 } } }))
      s = copy(SIPH)
      s.Open.Veins, s.Open.Motes, s.Open.Fill, s.Close.Stream, s.Close.Wine, s.Close.Glow, s.Close.Motes =
        nil, nil, nil, nil, nil, nil, nil
      assert.are.same({}, siphon:Check(s))
    end)

    it("needs every window and life long enough, and numbers that are finite", function()
      local s = copy(SIPH)
      s.Open.Spark.Time = { 0, 0.02 }
      s.Open.Flare.Time = { 0.42, 0.44 }
      s.Open.Lines.Time = { 0.03, 0.05 }
      local problems = siphon:Check(s)
      for _, want in ipairs({ "Open.Spark.Time: at least 0.03 long", "Open.Flare.Time: at least 0.03 long",
        "Open.Lines.Time: at least 0.03 long" }) do
        assert.is_true(has(problems, "Panel.Siphon." .. want), want)
      end
      s = copy(SIPH)
      s.Open.Motes.Life = 0.05
      s.Close.Motes.Life = { 0.2, 0.3 }
      problems = siphon:Check(s)
      assert.is_true(has(problems, "Panel.Siphon.Open.Motes.Life: at least 0.24 long"))
      assert.is_true(has(problems, "Panel.Siphon.Close.Motes.Life: at least 0.24 long"))
      s = copy(SIPH)
      s.Open.Lines.Width = math.huge
      s.Close.Siphon.Turns = 0 / 0
      s.Close.Stream.Time = { 0.32, math.huge }
      s.Close.Goblet.Size = math.huge
      problems = siphon:Check(s)
      for _, path in ipairs({ "Open.Lines.Width", "Close.Siphon.Turns", "Close.Stream.Time", "Close.Goblet.Size" }) do
        assert.is_true(has(problems, "Panel.Siphon." .. path), path)
      end
    end)

    it("names in its shipped numbers only palette colours and textures there are, the art design.md names", function()
      local P, X = NIGHTBORNE.Palette, NIGHTBORNE.Textures
      local O, C = SHIPPED.Open, SHIPPED.Close
      for _, part in ipairs({ O.Spark, O.Lines, O.Flare, O.Veins, O.Fill, O.Motes, C.Body, C.Goblet, C.Siphon, C.Stream,
        C.Wine, C.Glow, C.Motes }) do
        for _, k in ipairs({ "Texture", "Head", "Sigil", "Glow", "Meniscus", "Gleam" }) do
          if type(part[k]) == "string" then assert.is_not_nil(X[part[k]], k .. " " .. part[k]) end
        end
        for _, k in ipairs({ "Color", "SigilColor", "GlowColor", "MeniscusColor", "GleamColor", "Tint" }) do
          if part[k] then assert.is_not_nil(P[part[k]], k .. " " .. part[k]) end
        end
        for _, n in ipairs(part.Colors or {}) do assert.is_not_nil(P[n], n) end
      end
      for _, name in ipairs({ "NightborneGoblet", "NightborneWine", "NightborneMeniscus", "NightborneGobletGlow",
        "NightborneTrail", "NightborneHead", "NightborneFlare", "NightborneSigil", "NightborneStream", "NightborneMote",
        "NightborneBody" }) do
        assert.is_not_nil(X[name], name)
      end
    end)

    it("lists in its key tables every key the test siphon gives, and every key design.md names", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      local O, C = SIPH.Open, SIPH.Close
      each(SIPH, siphon.KEYS, "Siphon")
      each(O, siphon.OPEN_KEYS, "Open")
      each(O.Spark, siphon.SPARK_KEYS, "Spark")
      each(O.Lines, siphon.LINES_KEYS, "Lines")
      each(O.Flare, siphon.FLARE_KEYS, "Flare")
      each(O.Veins, siphon.VEINS_KEYS, "Veins")
      each(O.Fill, siphon.FILL_KEYS, "Fill")
      each(O.Motes, siphon.MOTES_KEYS, "Open.Motes")
      each(C, siphon.CLOSE_KEYS, "Close")
      each(C.Body, siphon.BODY_KEYS, "Body")
      each(C.Goblet, siphon.GOBLET_KEYS, "Goblet")
      each(C.Siphon, siphon.SIPHON_KEYS, "Close.Siphon")
      each(C.Stream, siphon.STREAM_KEYS, "Stream")
      each(C.Wine, siphon.WINE_KEYS, "Wine")
      each(C.Glow, siphon.GLOW_KEYS, "Glow")
      each(C.Motes, siphon.CLOSE_MOTES_KEYS, "Close.Motes")
      local named = {
        { siphon.OPEN_KEYS, { "Reveal", "Away", "Margin", "Spark", "Lines", "Flare", "Veins", "Fill", "Motes" } },
        { siphon.SPARK_KEYS, { "Texture", "Color", "Size", "Time" } },
        { siphon.LINES_KEYS, { "Texture", "Head", "Color", "Width", "Trail", "Time", "Glow" } },
        { siphon.FLARE_KEYS, { "Texture", "Sigil", "Color", "Size", "Time" } },
        { siphon.VEINS_KEYS, { "Texture", "Color", "Count", "Width", "Time" } },
        { siphon.FILL_KEYS, { "Texture", "Tile", "Cell", "Time", "Tint" } },
        { siphon.MOTES_KEYS, { "Texture", "Colors", "Count", "Size", "Life", "Drift" } },
        { siphon.CLOSE_KEYS, { "Hide", "Vanish", "Margin", "Body", "Goblet", "Siphon", "Wine", "Stream", "Glow",
          "Motes" } },
        { siphon.BODY_KEYS, { "Texture", "Tile", "In", "Cell", "Jitter" } },
        { siphon.GOBLET_KEYS, { "Texture", "Glow", "Color", "Size", "MaxShare", "Mouth", "Bowl", "Foot", "In", "Out" } },
        { siphon.SIPHON_KEYS, { "Time", "Turns", "Stretch", "Tint" } },
        { siphon.STREAM_KEYS, { "Texture", "Color", "Width", "Time" } },
        { siphon.WINE_KEYS, { "Texture", "Meniscus", "Color" } },
        { siphon.GLOW_KEYS, { "Time", "Shimmer" } },
        { siphon.CLOSE_MOTES_KEYS, { "Texture", "Colors", "Count", "Size", "Life", "Rise" } },
      }
      for _, n in ipairs(named) do
        for _, k in ipairs(n[2]) do assert.is_true(n[1][k] == true, k) end
      end
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(siphon:Spec())
      assert.is_false(siphon:Opens())
      assert.is_false(siphon:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.is_true(siphon:Opens() and siphon:Closes())
      assert.are.equal(0.95, siphon:OpenTime())
      assert.are.equal(0.95, siphon:OpenLock())
      assert.are.equal(0.3, siphon:CloseTime())
    end)

    it("knows when each phase's last part has gone, for a body given or the tallest the screen holds: no run lingers "
      .. "past it", function()
      for _, which in ipairs({ "test", "shipped" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          for seed = 1, 3 do
            for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 }, { 600, 400, 1 }, { 30, 20, 1 }, { 0, 0, 1 },
              { 4000, 3000, 1 } }) do
              if which == "test" then theme(copy(SIPH)) else shipped() end
              seeded(seed * 31)
              local panel = bodyOn("RIGHT", size[1], size[2], size[3])
              local run = siphon:Begin(panel, phase)
              local bound = siphon:ClearTime(phase, panel)
              assert.is_true(run.clear <= bound + 1e-9, string.format("%s %s %s %s x %s: lingers %.3f past %.3f", which,
                phase, seed, size[2], size[1], run.clear, bound))
              assert.is_true(bound <= run.clear + 1.5, string.format("%s %s %s: %.3f for %.3f", which, phase, size[2],
                bound, run.clear))
              if size[1] <= UIParent:GetHeight() and size[2] <= UIParent:GetWidth() then
                assert.is_true(run.clear <= siphon:ClearTime(phase) + 1e-9, which .. " " .. phase .. " no body " .. size[2])
              end
              run:Draw(run.clear)
              for _, t in ipairs(run.taken) do
                assert.is_false(t:IsShown() and alpha(t) > 1e-6, phase .. " " .. tostring(t:GetTexture()))
              end
              run:Release()
            end
          end
        end
      end
      -- Without its motes, the goblet's own end bounds it.
      local bare = copy(SHIPPED)
      bare.Open.Motes, bare.Close.Motes = nil, nil
      shippedTheme(bare)
      for _, phase in ipairs({ "Open", "Close" }) do
        for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 }, { 4000, 3000, 1 } }) do
          local panel = bodyOn("RIGHT", size[1], size[2], size[3])
          local run = siphon:Begin(panel, phase)
          assert.is_true(run.clear <= siphon:ClearTime(phase, panel) + 1e-9, "without motes " .. phase .. " " .. size[2])
          run:Release()
        end
      end
      local s = copy(SIPH)
      s.Open = { Reveal = { 0.2, 0.5 } }
      s.Close = { Hide = 0.3, Vanish = { 0, 0.3 } }
      theme(s)
      assert.is_true(near(siphon:ClearTime("Open"), 0.5))
      assert.is_true(near(siphon:ClearTime("Close"), 0.3))
      -- A small bag at Bag Scale 50% stretched to UIParent's height: within the bound with no body.
      shipped()
      for _, size in ipairs({ { UIParent:GetHeight(), 458, 0.5 }, { UIParent:GetHeight(), 300, 0.5 } }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = siphon:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), phase)
          assert.is_true(run.clear <= siphon:ClearTime(phase) + 1e-9, phase)
          run:Release()
        end
      end
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels and Jackpot's, taking no mouse", function()
      local layer = siphon:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(51, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = siphon:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(siphon:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("ley lines tracing the window into being", function()
    it("shows the panel over its Reveal, none before", function()
      local run = siphon:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.5))
      assert.are.equal(0, run:Unfold(0.76))
      assert.is_true(near(run:Unfold(0.855), smoothstep(0.76, 0.95, 0.855)))
      assert.are.equal(1, run:Unfold(0.95))
      run:Release()
    end)

    it("kindles a spark at the body's bottom middle, swelling and fading in and out by time", function()
      local run = siphon:Begin(panelOn(), "Open")
      local t = run.spark
      run:Draw(0.05)
      local x, y = middle(t)
      assert.is_true(near(x, CX, 1e-6) and near(y, B, 1e-6), x .. " " .. y)
      local _, r0 = box(t)
      run:Draw(0.09)
      local _, r1 = box(t)
      assert.is_true(r1 > r0)
      -- In and out over FADE_TIME at least: never faster than a share a FADE_TIME.
      assert.is_true(steepest(run, t, 0, 0.4, 0.001) <= 1 / siphon.FADE_TIME + 1e-6)
      run:Draw(0.001)
      assert.is_true(seen(t) / run:owns()[t] < 0.05)
      run:Draw(0.4)
      assert.is_false(t:IsShown() and alpha(t) > 0)
      run:Release()
    end)

    it("runs two tracers round the outline exactly, opposite ways, from the bottom middle to meet at the top middle at "
      .. "the lines' end", function()
      local run = siphon:Begin(panelOn(), "Open")
      local L0, L1 = 0.03, 0.42
      assert.is_true(near(run.lineTo, L1))
      for i = 1, 2 do
        local x, y = run:headAt(i, L0)
        assert.is_true(near(x, CX) and near(y, B), "start " .. i)
        x, y = run:headAt(i, L1)
        assert.is_true(near(x, CX) and near(y, T), "meet " .. i)
      end
      local d1, d2
      for at = L0, L1, 0.002 do
        local x1, y1, p1 = run:headAt(1, at)
        local x2, y2, p2 = run:headAt(2, at)
        -- On the outline itself, the mirror of each other about the body's middle.
        assert.is_true(toOutline(x1, y1, L, R, B, T) < 1e-6 and toOutline(x2, y2, L, R, B, T) < 1e-6, tostring(at))
        assert.is_true(x1 >= CX - 1e-6 and x2 <= CX + 1e-6 and near(x1 - CX, CX - x2) and near(y1, y2), tostring(at))
        -- Ever onward along its way.
        if d1 then assert.is_true(p1 >= d1 - 1e-9 and p2 >= d2 - 1e-9) end
        d1, d2 = p1, p2
      end
      -- Its head is drawn there.
      run:Draw(0.2)
      local hx, hy = run:headAt(1, 0.2)
      local mx, my = middle(run.heads[1])
      assert.is_true(near(mx, hx) and near(my, hy))
      run:Release()
    end)

    it("turns the corners without a jump, speeding up then easing in to meet, never faster than TRAVEL_SPEED", function()
      local run = siphon:Begin(panelOn(), "Open")
      local dt = 0.0005
      local fastest, first, last = 0, nil, nil
      local px, py
      for at = 0.03, 0.42 + 1e-9, dt do
        local x, y = run:headAt(1, at)
        if px then
          local v = math.sqrt((x - px) ^ 2 + (y - py) ^ 2) / dt
          fastest = math.max(fastest, v)
          first = first or v
          last = v
        end
        px, py = x, y
      end
      assert.is_true(fastest <= siphon.TRAVEL_SPEED + 1e-6)
      assert.is_true(first < fastest * 0.7 and last < fastest * 0.7, first .. " " .. last .. " " .. fastest)
      run:Release()
    end)

    it("draws out the tracing on a huge body, and everything after it, keeping TRAVEL_SPEED", function()
      local run = siphon:Begin(bodyOn("RIGHT", 4000, 3000), "Open")
      assert.is_true(run.lineTo > 0.42 + 0.1)
      local delay = run.lineTo - 0.42
      assert.is_true(near(run.delay, delay))
      local px, py
      for at = 0.03, run.lineTo, 0.0005 do
        local x, y = run:headAt(1, at)
        if px then assert.is_true(math.sqrt((x - px) ^ 2 + (y - py) ^ 2) <= siphon.TRAVEL_SPEED * 0.0005 + 1e-6) end
        px, py = x, y
      end
      -- The flare from the lines' end.
      assert.are.equal(0, run:flareAt(run.lineTo - 0.001))
      assert.is_true(run:flareAt(run.lineTo + 0.05) > 0)
      run:Release()
    end)

    it("draws the traced line from the source to each head, its bright end at the head, and keeps it drawn", function()
      local run = siphon:Begin(panelOn(), "Open")
      local W = SIPH.Open.Lines.Width
      for _, at in ipairs({ 0.1, 0.25, 0.4 }) do
        run:Draw(at)
        for i = 1, 2 do
          local hx, hy, d = run:headAt(i, at)
          -- The line quads of this tracer cover its way from 0 to d: their lengths add up to it (the ends reaching a
          -- half width past each corner).
          local total, bright = 0, nil
          for _, t in ipairs(run.tracers[i].quads) do
            if t:IsShown() then
              local l, r, b, tp = box(t)
              total = total + math.max(r - l, tp - b)
              local c, u = cornerAt(t, hx, hy)
              if math.sqrt((c[1] - hx) ^ 2 + (c[2] - hy) ^ 2) <= W then bright = math.max(bright or 0, u) end
            end
          end
          local corners_passed = (d > 200 and 1 or 0) + (d > 800 and 1 or 0)
          assert.is_true(total >= d - 1e-6 and total <= d + W * (corners_passed + 1) + 1e-6,
            string.format("at %.2f tracer %d: %.2f drawn for %.2f", at, i, total, d))
          assert.is_true(bright and near(bright, 1, 1e-6), "the head's end " .. tostring(bright))
        end
      end
      -- Its tail no darker than TRAIL_FLOOR of the art: it stays drawn.
      run:Draw(0.4)
      for i = 1, 2 do
        for _, t in ipairs(run.tracers[i].quads) do
          if t:IsShown() then
            local uv = { t:GetTexCoord() }
            for k = 1, 7, 2 do assert.is_true(uv[k] >= siphon.TRAIL_FLOOR - 1e-6) end
          end
        end
      end
      run:Release()
    end)

    it("keeps the traced outline glowing, settling to Glow, then fades it by time after Reveal, after the fill", function()
      local run = siphon:Begin(panelOn(), "Open")
      run:Draw(0.9)
      local n, total = 0, 0
      for i = 1, 2 do
        for _, t in ipairs(run.tracers[i].quads) do
          if t:IsShown() then
            n = n + 1
            local l, r, b, tp = box(t)
            total = total + math.max(r - l, tp - b)
            local a = alpha(t) / run:owns()[t]
            assert.is_true(a > 0.4 and a <= SIPH.Open.Lines.Glow + 1e-6, tostring(a))
            local uv = { t:GetTexCoord() }
            for k = 1, 7, 2 do assert.is_true(near(uv[k], siphon.TRAIL_FLOOR)) end
          end
        end
      end
      -- The whole outline: twice the half perimeter.
      assert.is_true(total >= 2 * (400 + 600) - 1e-6, tostring(total))
      local q = run.tracers[1].quads[1]
      assert.is_true(steepest(run, q, 0.9, 1.4, 0.001) <= 1 / siphon.FADE_TIME + 1e-6)
      -- The outline last: shown after the fill has gone.
      run:Draw(1.1 + 0.01)
      local fillShown = false
      for _, c in ipairs(run.fill) do fillShown = fillShown or c.texture:IsShown() end
      assert.is_false(fillShown)
      assert.is_true(seen(q) > 0)
      run:Draw(1.1 + siphon.FADE_TIME + 0.001)
      assert.are.equal(0, seen(q))
      run:Release()
    end)

    it("bursts a flare at the convergence and blooms the sigil over the top middle, each in and out by time", function()
      local run = siphon:Begin(panelOn(), "Open")
      run:Draw(0.5)
      local x, y = middle(run.flare)
      assert.is_true(near(x, CX) and near(y, T), x .. " " .. y)
      local sx, sy = middle(run.sigil)
      assert.is_true(near(sx, CX) and sy < T and sy > CY)
      for _, t in ipairs({ run.flare, run.sigil }) do
        assert.is_true(steepest(run, t, 0.3, 1.2, 0.001) <= 1 / siphon.FADE_TIME + 1e-6, tostring(t:GetTexture()))
        run:Draw(0.42)
        assert.is_true(seen(t) < 0.01)
      end
      local best = 0
      for at = 0.42, 1.2, 0.005 do
        run:Draw(at)
        best = math.max(best, seen(run.flare) / run:owns()[run.flare])
      end
      assert.is_true(best > 0.95)
      run:Draw(1.2)
      assert.are.equal(0, seen(run.flare))
      assert.are.equal(0, seen(run.sigil))
      run:Release()
    end)

    it("sweeps Count ley veins down across the body from the convergence, inside it, traced head first", function()
      local run = siphon:Begin(panelOn(), "Open")
      assert.are.equal(5, #run.veins)
      for _, v in ipairs(run.veins) do
        assert.is_true(near(v.pts[1].x, CX) and near(v.pts[1].y, T))
        for _, p in ipairs(v.pts) do
          assert.is_true(p.x >= L and p.x <= R and p.y >= B and p.y <= T, p.x .. " " .. p.y)
        end
        assert.is_true(v.pts[#v.pts].y < CY + 200)
        -- Its reach grows, never back, from nothing to all of it.
        local was = -1
        for at = 0.4, 0.8, 0.005 do
          local reach = run:veinAt(v, at)
          assert.is_true(reach >= was - 1e-9)
          was = reach
        end
        assert.are.equal(0, run:veinAt(v, 0.42))
        assert.are.equal(1, run:veinAt(v, 0.7))
      end
      -- Part way, the tip's end of its last drawn piece is the art's bright end.
      local v = run.veins[3]
      local at = 0.5
      run:Draw(at)
      local tip
      for _, t in ipairs(v.quads) do
        if t:IsShown() then tip = t end
      end
      assert.is_not_nil(tip)
      local uv = { tip:GetTexCoord() }
      assert.is_true(near(math.max(uv[1], uv[3], uv[5], uv[7]), 1))
      run:Release()
    end)

    it("fills the body with its own art as cells that tile it exactly, at the art's Tile, both sides", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = siphon:Begin(panelOn(side), "Open")
        assert.is_true(#run.fill <= siphon.FILL_CELLS and #run.fill > 1)
        run:Draw(0.8)
        local sum = 0
        for _, c in ipairs(run.fill) do
          local t = c.texture
          assert.is_true(t:IsShown())
          sum = sum + area(t)
          within(t, L, R, B, T, side)
        end
        assert.is_true(near(sum, 400 * 600, 1e-3), tostring(sum))
        local found = false
        for _, c in ipairs(run.fill) do
          local _, u, v, d = cornerAt(c.texture, R, B)
          if d < 1e-6 then
            found = true
            assert.is_true(near(u, 400 / 200) and near(v, 600 / 200), side .. " " .. u .. " " .. v)
          end
        end
        assert.is_true(found, side)
        run:Release()
      end
    end)

    it("brings each cell in by time from the Tint to its colour, in order of its distance from the traced lines, all "
      .. "in by Reveal's start", function()
      local run = siphon:Begin(panelOn(), "Open")
      local edge, mid
      for _, c in ipairs(run.fill) do
        assert.is_true(c.start >= 0.3 - 1e-9 and c.start + siphon.FILL_IN <= 0.74 + 1e-9)
        local d = toOutline(c.mx, c.my, L, R, B, T)
        if edge == nil or d < edge.d then edge = { c = c, d = d } end
        if mid == nil or d > mid.d then mid = { c = c, d = d } end
        assert.is_true(steepest(run, c.texture, 0.2, 0.9, 0.002) <= 1 / siphon.FILL_IN + 1e-6)
        -- Never before the line nearest it (the outline's or a vein's) was traced there.
        assert.is_true(c.start >= math.min(c.when, 0.74 - siphon.FILL_IN) - 1e-9)
      end
      -- Nearer the traced lines, sooner: the nearer half of the cells in before the farther half, on average.
      local byNear = {}
      for _, c in ipairs(run.fill) do table.insert(byNear, c) end
      table.sort(byNear, function(a, b) return a.d < b.d end)
      local half, sooner, later = math.floor(#byNear / 2), 0, 0
      for i, c in ipairs(byNear) do
        if i <= half then sooner = sooner + c.start / half elseif i > #byNear - half then later = later + c.start / half end
      end
      assert.is_true(sooner < later, sooner .. " " .. later)
      run:Draw(0.76)
      local tint = PALETTE.Violet
      for _, c in ipairs(run.fill) do
        local r, g, b, a = c.texture:GetVertexColor()
        assert.is_true(near(a, 1) and near(r, 1) and near(g, 1) and near(b, 1))
      end
      -- Coming in, tinted.
      local c = mid.c
      run:Draw(c.start + siphon.FILL_IN / 2)
      local r, g = c.texture:GetVertexColor()
      assert.is_true(near(r, (tint[1] + 1) / 2, 1e-3) and near(g, (tint[2] + 1) / 2, 1e-3), r .. " " .. g)
      run:Release()
    end)

    it("fades the fill over Away", function()
      local run = siphon:Begin(panelOn(), "Open")
      local c = run.fill[1]
      run:Draw(1.025)
      assert.is_true(near(seen(c.texture), 0.5, 1e-6), tostring(seen(c.texture)))
      run:Draw(1.1)
      assert.are.equal(0, seen(c.texture))
      run:Release()
    end)

    it("cuts one fill cell for a body of nothing, and no more than FILL_CELLS", function()
      local run = siphon:Begin(bodyOn("RIGHT", 0, 0), "Open")
      assert.are.equal(1, #run.fill)
      run:Release()
      run = siphon:Begin(bodyOn("RIGHT", 3000, 2000), "Open")
      assert.is_true(#run.fill <= siphon.FILL_CELLS)
      run:Release()
    end)

    it("sheds motes from the heads and the flare, drifting, faded in and out by time, never cut", function()
      local run = siphon:Begin(panelOn(), "Open")
      assert.are.equal(28, #run.motes)
      for _, m in ipairs(run.motes) do
        assert.is_true(m.stop - m.born >= 2 * siphon.FADE_TIME - 1e-9)
        assert.is_true(steepest(run, m.texture, m.born - 0.01, m.stop + 0.01, 0.002) <= 1 / siphon.FADE_TIME + 1e-6)
        local x0, y0 = run:moteAt(m, m.born)
        local x1, y1 = run:moteAt(m, m.stop)
        assert.is_true(math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2) > 1)
      end
      run:Release()
    end)

    it("draws the mirror image on a panel on the left of the screen", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        seeded(5)
        local right = siphon:Begin(panelOn("RIGHT"), phase)
        seeded(5)
        local left = siphon:Begin(panelOn("LEFT"), phase)
        for _, at in ipairs({ 0.1, 0.3, 0.5, 0.7, 0.9, 1.2 }) do
          right:Draw(at)
          left:Draw(at)
          assert.are.same(shapes(right, false), shapes(left, true, CX), phase .. " " .. at)
        end
        right:Release()
        left:Release()
      end
    end)
  end)

  describe("siphoned into a goblet of arcwine", function()
    it("fades the panel over Vanish and hides it at Hide", function()
      local run = siphon:Begin(panelOn(), "Close")
      assert.are.equal(1, run:Raise(0.1))
      assert.is_true(near(run:Raise(0.21), 1 - smoothstep(0.12, 0.3, 0.21)))
      assert.are.equal(0, run:Raise(0.3))
      run:Release()
    end)

    it("lays the body's art over the panel over In, as cells that tile it exactly, each where it lies, both sides",
      function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = siphon:Begin(panelOn(side), "Close")
        assert.is_true(#run.cells <= siphon.MAX_CELLS and #run.cells > 1)
        run:Draw(0.06)
        local sum = 0
        for _, c in ipairs(run.cells) do
          assert.is_true(near(seen(c.texture), 0.5))
          sum = sum + area(c.texture)
        end
        assert.is_true(near(sum, 400 * 600, 1e-3))
        run:Draw(0.2)
        local found = false
        for _, c in ipairs(run.cells) do
          local _, u, v, d = cornerAt(c.texture, R, B)
          if d < 1e-6 then
            found = true
            assert.is_true(near(u, 2) and near(v, 3), side)
          end
        end
        assert.is_true(found)
        run:Release()
      end
      local run = siphon:Begin(bodyOn("RIGHT", 0, 0), "Close")
      assert.are.equal(1, #run.cells)
      run:Release()
      run = siphon:Begin(bodyOn("RIGHT", 3000, 2000), "Close")
      assert.is_true(#run.cells <= siphon.MAX_CELLS)
      run:Release()
    end)

    it("raises the goblet standing on the body's bottom middle, Size tall, rising and fading in by time", function()
      local run = siphon:Begin(panelOn(), "Close")
      local g = run:gobletAt(0.25)
      assert.is_true(near(g.t - g.b, 120) and near(g.r - g.l, 60))
      assert.is_true(near((g.l + g.r) / 2, CX))
      -- Its foot on the bottom line.
      assert.is_true(near(g.b + (1 - 0.96) * 120, B), tostring(g.b))
      assert.is_true(near(run.mouth.x, CX) and near(run.mouth.y, g.t - 0.08 * 120))
      local g0 = run:gobletAt(0.02)
      assert.is_true(g0.b < g.b)
      assert.is_true(steepest(run, run.goblet, 0, 0.3, 0.001) <= 1 / siphon.FADE_TIME + 1e-6)
      run:Draw(0.25)
      local l, r, b, tp = box(run.goblet)
      assert.is_true(near(l, g.l) and near(r, g.r) and near(b, g.b) and near(tp, g.t))
      run:Release()
    end)

    it("sizes the goblet by MaxShare on a small bag, inside the body grown by Margin always", function()
      local run = siphon:Begin(bodyOn("RIGHT", 210, 151.2, 0.7), "Close")
      local g = run:gobletAt(0.25)
      assert.is_true(near(g.t - g.b, 0.5 * 151.2), tostring(g.t - g.b))
      run:Release()
      local s = copy(SIPH)
      s.Close.Margin = 0
      theme(s)
      run = siphon:Begin(panelOn(), "Close")
      for at = 0, 1.6, 0.01 do
        local gg = run:gobletAt(at)
        assert.is_true(gg.b >= B - 1e-6 and gg.t <= T + 1e-6 and gg.l >= L - 1e-6 and gg.r <= R + 1e-6, tostring(at))
      end
      run:Release()
    end)

    it("siphons each cell from where it lies along a swirling path ending at the goblet's mouth, the bag draining "
      .. "along a whirlpool's arm",
      function()
      local run = siphon:Begin(panelOn(), "Close")
      local M = run.mouth
      local crossed = 0
      local byDepart = {}
      for _, c in ipairs(run.cells) do
        table.insert(byDepart, c)
        -- Where it lies as it leaves: no jump.
        local pts = run:cellAt(c, c.depart)
        for k = 1, 4 do
          assert.is_true(near(pts[k].x, c.c[k].x) and near(pts[k].y, c.c[k].y))
        end
        -- Its path ends at the mouth.
        local _, _, x, y = run:cellAt(c, c.arrive)
        assert.is_true(near(x, M.x, 1e-6) and near(y, M.y, 1e-6), x .. " " .. y)
        -- Round the axis: a cell off it passes over to the other side of it.
        local side0 = c.mx - M.x
        if math.abs(side0) > 40 then
          for at = c.depart, c.arrive, 0.004 do
            local _, _, px = run:cellAt(c, at)
            if (px - M.x) * side0 < -1 then
              crossed = crossed + 1
              break
            end
          end
        end
      end
      assert.is_true(crossed >= 0.5 * #run.cells, crossed .. " of " .. #run.cells)
      table.sort(byDepart, function(a, b) return a.depart < b.depart end)
      local first, last = byDepart[1], byDepart[#byDepart]
      local function far(c) return math.sqrt((c.mx - M.x) ^ 2 + (c.my - M.y) ^ 2) end
      assert.is_true(far(first) > far(last))
      -- In order along a spiral sweeping round the mouth from the top the way they swirl (counterclockwise as drawn
      -- for the right of the screen), SWEEP turns from the farthest in to the nearest.
      local farMost = 0
      for _, c in ipairs(byDepart) do farMost = math.max(farMost, far(c)) end
      local function key(c)
        local share = ((math.atan2(c.my - M.y, c.mx - M.x) - math.pi / 2) / (2 * math.pi)) % 1
        return share + siphon.SWEEP * (1 - far(c) / farMost)
      end
      for i = 2, #byDepart do
        assert.is_true(key(byDepart[i]) >= key(byDepart[i - 1]) - 1e-9, "out of the arm's order at " .. i)
      end
      -- The first to leave are at the top, sweeping round to the left first (counterclockwise from the top).
      assert.is_true(first.my > CY)
      run:Release()
    end)

    it("fades each travelling cell evenly by time over FADE_TIME before the mouth, never invisible while it travels, "
      .. "tinting to wine and stretching", function()
      local run = siphon:Begin(panelOn(), "Close")
      local FT = siphon.FADE_TIME
      local wine = PALETTE.Wine
      for _, c in ipairs(run.cells) do
        assert.is_true(c.arrive - c.depart >= 2 * FT - 1e-9)
        local own = c.color[4]
        for at = c.depart, c.arrive + 0.002, 0.002 do
          run:Draw(at)
          local want = clamp((c.arrive - at) / FT, 0, 1)
          assert.is_true(near(seen(c.texture) / own, want, 1e-6), string.format("%.3f: %.3f not %.3f", at,
            seen(c.texture) / own, want))
        end
        run:Draw(c.arrive - FT - 0.001)
        local r, g = c.texture:GetVertexColor()
        assert.is_true(math.abs(r - wine[1]) < 0.5 and math.abs(g - wine[2]) < 0.5)
        assert.is_false(near(r, 1) and near(g, 1))
      end
      -- Stretched along its way part way: one side of its box longer than its shrunk size.
      local c = run.cells[1]
      local _, _, _, _, x = run:cellAt(c, (c.depart + c.arrive) / 2)
      assert.is_true(x > 0 and x < 1)
      run:Release()
    end)

    it("keeps every travelling cell inside the body grown by Margin and under TRAVEL_SPEED, drawn out where it would "
      .. "be faster and the glow with it", function()
      for _, size in ipairs({ { 600, 400, 1 }, { 4000, 3000, 1 } }) do
        local run = siphon:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Close")
        for _, c in ipairs(run.cells) do
          local px, py
          for at = c.depart, c.arrive, 0.0005 do
            local _, _, x, y = run:cellAt(c, at)
            assert.is_true(x >= L - 100 and x <= L + size[2] + 100 and y >= 900 - size[1] - 100 and y <= 900 + 100)
            if px then
              assert.is_true(math.sqrt((x - px) ^ 2 + (y - py) ^ 2) <= siphon.TRAVEL_SPEED * 0.0005 + 1e-6,
                string.format("%s at %.4f", size[2], at))
            end
            px, py = x, y
          end
        end
        if size[2] > 1000 then
          assert.is_true(run.delay > 0)
          assert.is_true(run.lastArrive > 1.1)
        else
          assert.are.equal(0, run.delay)
        end
        run:Release()
      end
    end)

    it("lights a wisp about each flying cell, coming up as it flies, never stronger than it; the cell behind the "
      .. "goblet's glass once it has left, under it before, whatever time it is drawn at", function()
      local run = siphon:Begin(panelOn(), "Close")
      local c = run.cells[1]
      assert.is_not_nil(c.wisp)
      run:Draw(c.depart - 0.01)
      assert.is_false(c.wisp:IsShown() and alpha(c.wisp) > 0)
      local _, cellLayer = c.texture:GetDrawLayer()
      local _, gobletLayer = run.goblet:GetDrawLayer()
      local _, wineLayer = run.wine:GetDrawLayer()
      assert.is_true(cellLayer < gobletLayer)
      local was = 0
      for at = c.depart, c.arrive, 0.004 do
        run:Draw(at)
        local _, _, _, _, x = run:cellAt(c, at)
        local w = seen(c.wisp) / run:owns()[c.wisp]
        local cell = seen(c.texture) / run:owns()[c.texture]
        assert.is_true(w <= cell + 1e-9 and w <= siphon.WISP * math.sqrt(x) + 1e-9)
        if at < c.arrive - siphon.FADE_TIME then
          assert.is_true(w >= was - 1e-9)
          was = w
        end
        local _, flying = c.texture:GetDrawLayer()
        assert.is_true(flying > wineLayer and flying < gobletLayer)
        local _, wl = c.wisp:GetDrawLayer()
        assert.is_true(wl > gobletLayer)
      end
      assert.is_true(was > 0.5)
      -- Drawn late, then early again: under the goblet's glass again, lying where it was.
      run:Draw(1.0)
      run:Draw(0.2)
      _, cellLayer = c.texture:GetDrawLayer()
      assert.is_true(cellLayer < wineLayer)
      run:Release()
    end)

    it("pours a glowing ribbon of arcwine into the mouth while the siphon runs, flowing, in and out by time", function()
      local run = siphon:Begin(panelOn(), "Close")
      local t = run.stream
      run:Draw(0.6)
      local l, r, b, tp = box(t)
      assert.is_true(near((l + r) / 2, CX, 1) and tp > run.mouth.y and b < run.mouth.y)
      local v0 = spanV(t)
      run:Draw(0.65)
      local v1 = spanV(t)
      assert.is_false(near(v0, v1))
      assert.is_true(steepest(run, t, 0.2, 1.4, 0.001) <= 1 / siphon.FADE_TIME + 1e-6)
      run:Draw(0.32)
      assert.is_true(seen(t) < 0.01)
      run:Draw(1.15 + siphon.FADE_TIME + 0.001)
      assert.are.equal(0, seen(t))
      run:Release()
    end)

    it("raises the wine's level with the arrivals, never back, to full, the meniscus on it, in by time", function()
      local run = siphon:Begin(panelOn(), "Close")
      -- Level until the first cell arrives: it sloshes only after each arrival (bug review 4).
      for at = 0, run.firstArrive - 1e-6, 0.002 do
        assert.are.equal(0, run:sloshAt(at))
        run:Draw(at)
        if run.wine:IsShown() then
          local c = corners(run.wine)
          assert.is_true(near(c[1][2], c[3][2], 1e-9), string.format("tilted at %.3f", at))
        end
      end
      local sloshed = false
      for at = run.firstArrive, run.firstArrive + siphon.SLOSH_TIME, 0.002 do
        sloshed = sloshed or run:sloshAt(at) ~= 0
      end
      assert.is_true(sloshed)
      -- Never a jump: each arrival's slosh comes in over FADE_TIME (bug review 2: it leapt from level to full).
      local dt = 1 / 600
      local most = siphon.SLOSH * dt * (1 / siphon.FADE_TIME + 2 * math.pi * siphon.SLOSH_RATE) * 1.01
      for at = 0, run.lastArrive + siphon.SLOSH_TIME, dt do
        local moved = math.abs(run:sloshAt(at + dt) - run:sloshAt(at))
        assert.is_true(moved <= most, string.format("the surface jumps %.4f at %.3f", moved, at))
      end
      local was = -1
      for at = 0, 1.6, 0.002 do
        local level = run:levelAt(at)
        assert.is_true(level >= was - 1e-12 and level >= 0 and level <= 1)
        was = level
      end
      assert.are.equal(0, run:levelAt(run.firstArrive - siphon.FADE_TIME - 0.001))
      assert.are.equal(1, run:levelAt(run.lastArrive + 0.001))
      local half
      for at = 0.3, 1.2, 0.002 do
        if run:levelAt(at) >= 0.5 then half = at break end
      end
      -- Half full when about half the cells have arrived.
      local n = 0
      for _, c in ipairs(run.cells) do if c.arrive <= half then n = n + 1 end end
      assert.is_true(math.abs(n / #run.cells - 0.5) <= 0.2, n .. " of " .. #run.cells)
      run:Draw(half)
      local g = run:gobletAt(half)
      local h = g.t - g.b
      local surface = g.t - (0.46 - (0.46 - 0.12) * run:levelAt(half)) * h
      local _, _, mb, mt = box(run.meniscus)
      assert.is_true(math.abs((mb + mt) / 2 - surface) < 3, (mb + mt) / 2 .. " " .. surface)
      local _, _, wb, wt = box(run.wine)
      assert.is_true(near(wb, g.t - 0.46 * h, 1e-6) and math.abs(wt - surface) < 3)
      assert.is_true(steepest(run, run.meniscus, 0.2, 1.6, 0.001) <= 1 / siphon.FADE_TIME + 1e-6)
      run:Release()
    end)

    it("glows full, a gleam running round its rim, then fades the goblet over Out", function()
      local run = siphon:Begin(panelOn(), "Close")
      run:Draw(0.8)
      local before = seen(run.glow)
      run:Draw(1.3)
      assert.is_true(seen(run.glow) > before + 0.25, before .. " " .. seen(run.glow))
      local xs = {}
      for _, at in ipairs({ 1.15, 1.2, 1.25 }) do
        run:Draw(at)
        assert.is_true(run.gleam:IsShown())
        local x, y = middle(run.gleam)
        assert.is_true(math.abs(y - run.mouth.y) < 6)
        table.insert(xs, x)
      end
      assert.is_true(xs[1] < xs[2] and xs[2] < xs[3])
      for _, t in ipairs({ run.goblet, run.glow, run.gleam, run.wine }) do
        assert.is_true(steepest(run, t, 0.9, 1.7, 0.001) <= 1 / siphon.FADE_TIME + 1e-6, tostring(t:GetTexture()))
      end
      run:Draw(1.55)
      assert.are.equal(0, seen(run.goblet))
      assert.are.equal(0, seen(run.wine))
      run:Release()
    end)

    it("shimmers motes about the goblet, the vortex and its glow, inside, by time", function()
      local run = siphon:Begin(panelOn(), "Close")
      assert.are.equal(30, #run.motes)
      for _, m in ipairs(run.motes) do
        assert.is_true(m.stop - m.born >= 2 * siphon.FADE_TIME - 1e-9)
        assert.is_true(steepest(run, m.texture, m.born - 0.01, m.stop + 0.01, 0.002) <= 1 / siphon.FADE_TIME + 1e-6)
      end
      run:Release()
    end)

    it("draws every part at the panel's strength as it began", function()
      local run = siphon:Begin(panelOn(nil, nil, 0.5), "Close")
      run:Draw(0.2)
      for _, c in ipairs(run.cells) do
        assert.is_true(near(seen(c.texture), 0.5))
      end
      run:Release()
    end)

    it("tiles the fill's cells and the body's cells from where the panel's own fill starts (its FillRect: past a "
      .. "docked body's edge)", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local panel = panelOn(side)
          local fl, ft = side == "LEFT" and L - 37 or L - 3, T - 5
          panel.FillRect = function() return fl, ft, 400 + 40, 600 end
          local run = siphon:Begin(panel, phase)
          local textures = {}
          if phase == "Open" then
            run:Draw(0.8)
            for _, c in ipairs(run.fill) do table.insert(textures, c.texture) end
          else
            run:Draw(0.2)
            for _, c in ipairs(run.cells) do table.insert(textures, c.texture) end
          end
          assert.is_true(#textures > 0)
          for _, t in ipairs(textures) do
            assert.is_true(t:IsShown(), side .. " " .. phase)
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
  end)

  describe("the shipped numbers", function()
    it("Check clean, drawing the fill and the siphoned body at the body art's file size, as the fill tiles it, both "
      .. "sides (Tauren review 1)", function()
      local fill = NIGHTBORNE.Panel.Fill
      assert.is_true(fill.HorizTile and fill.VertTile)
      assert.are.equal(fill.Texture, SHIPPED.Open.Fill.Texture)
      assert.are.equal(fill.Texture, SHIPPED.Close.Body.Texture)
      assert.are.equal(256, SHIPPED.Open.Fill.Tile)
      assert.are.equal(256, SHIPPED.Close.Body.Tile)
      shipped()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = siphon:Begin(bodyOn(side, 1000, 458), phase)
          run:Draw(phase == "Open" and 0.85 or 0.2)
          local list = {}
          for _, c in ipairs(phase == "Open" and run.fill or run.cells) do table.insert(list, c.texture) end
          local found = false
          for _, t in ipairs(list) do
            local _, u, v, d = cornerAt(t, 1458, -100)
            if d < 1e-6 then
              found = true
              assert.is_true(near(u, 458 / 256) and near(v, 1000 / 256), side .. " " .. phase .. " " .. u .. " " .. v)
            end
          end
          assert.is_true(found, side .. " " .. phase)
          run:Release()
        end
      end
    end)

    it("trace a full bag without drawing it out, the fill all in by Reveal's start", function()
      shipped()
      local run = siphon:Begin(bodyOn("RIGHT", 1000, 458), "Open")
      assert.are.equal(0, run.delay)
      run:Draw(0.76)
      for _, c in ipairs(run.fill) do
        assert.is_true(near(seen(c.texture), 1))
      end
      run:Release()
    end)

    it("end every siphoned cell's path at the mouth inside the body grown by Margin, fading evenly by time before it, "
      .. "on three sizes, both sides, Margin 0 and 40 (Tauren reviews 2 and second 1, the Troll frog's rule)", function()
      local FT = siphon.FADE_TIME
      for _, margin in ipairs({ false, 0 }) do
        local s = copy(SHIPPED)
        if margin then s.Close.Margin = margin end
        shippedTheme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 300, 220, 1 }, { 1000, 458, 1 } }) do
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            local run = siphon:Begin(bodyOn(side, size[1], size[2], size[3]), "Close")
            local m = s.Close.Margin * size[3]
            local what = string.format("%s %s m %s", size[2], side, tostring(margin))
            for i, c in ipairs(run.cells) do
              local own = c.color[4]
              assert.is_true(c.arrive - c.depart >= 2 * FT - 1e-9, what)
              for at = c.depart, c.arrive, 0.004 do
                local _, _, x, y = run:cellAt(c, at)
                assert.is_true(x >= L - m - 1e-6 and x <= L + size[2] + m + 1e-6 and y >= 900 - size[1] - m - 1e-6
                  and y <= 900 + m + 1e-6, string.format("%s cell %d's path at %.3f: %.1f, %.1f", what, i, at, x, y))
                run:Raise(at)
                if c.texture:IsShown() then
                  within(c.texture, L - m, L + size[2] + m, 900 - size[1] - m, 900 + m, what .. " " .. at)
                end
                local want = clamp((c.arrive - at) / FT, 0, 1)
                assert.is_true(near(seen(c.texture) / own, want, 1e-6), string.format("%s cell %d at %.3f: %.3f, not "
                  .. "%.3f", what, i, at, seen(c.texture) / own, want))
              end
            end
            run:Release()
          end
        end
      end
    end)

    it("fade every part over several frames at 60 and 30 a second, both sizes and sides, each part on its own, "
      .. "nothing left out, the panel's own alpha too (Tauren third and fourth reviews, Troll review 2)", function()
      shipped()
      local report = {}
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, phase in ipairs({ "Open", "Close" }) do
            for _, fps in ipairs({ 60, 30 }) do
              local worst = 0
              for _, offset in ipairs({ 0, 0.37, 0.71 }) do
                local run = siphon:Begin(bodyOn(side, size[1], size[2], size[3]), phase)
                local own = run:owns()
                local function share(t)
                  local out = across(t)
                  for i = 1, #out do out[i] = out[i] / math.max(own[t] or 1, 1e-9) end
                  return out
                end
                -- A part may switch on or off at strength only while its area is no more than a line's growing over
                -- a frame's travel (a line growing out of its end).
                local travel = siphon.TRAVEL_SPEED * size[3] / fps * (SHIPPED.Open.Lines.Width * size[3] + 2) + 1e-6
                local was, wide = {}, {}
                local panelWas
                -- Only what grows out of nothing may switch on or off at strength: the traced lines and veins (at their
                -- ends) and the wine (from the bowl's bottom). Nothing else is exempt.
                local grows = {}
                for _, tr in ipairs(run.tracers) do
                  for _, q in ipairs(tr.quads) do grows[q] = true end
                end
                for _, v in ipairs(run.veins) do
                  for _, q in ipairs(v.quads) do grows[q] = true end
                end
                if run.wine then grows[run.wine] = true end
                for at = offset / fps, run.clear + 1 / fps, 1 / fps do
                  local panelNow = run:Draw(at)
                  if panelWas ~= nil then
                    worst = math.max(worst, math.abs(panelNow - panelWas))
                    assert.is_true(math.abs(panelNow - panelWas) <= 0.35 + 1e-9, string.format("%s %s %s %d fps the "
                      .. "panel at %.4f: %.3f to %.3f", size[2], side, phase, fps, at, panelWas, panelNow))
                  end
                  panelWas = panelNow
                  for _, t in ipairs(run.taken) do
                    local a = t:IsShown() and share(t) or { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
                    local wd = t:IsShown() and area(t) or 0
                    local before = was[t] or { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
                    local switched = (math.max(unpack(a)) > 0) ~= (math.max(unpack(before)) > 0)
                    local narrow = switched and grows[t] and math.min(wd > 0 and wd or math.huge,
                      (wide[t] or 0) > 0 and wide[t] or math.huge) <= travel
                    if not narrow then
                      for i = 1, 11 do
                        local d = math.abs(a[i] - before[i])
                        worst = math.max(worst, d)
                        assert.is_true(d <= 0.35 + 1e-9, string.format("%s %s %s %d fps %s at %.4f, point %d: %.3f to "
                          .. "%.3f", size[2], side, phase, fps, tostring(t:GetTexture()), at, i - 1, before[i], a[i]))
                      end
                    end
                    was[t], wide[t] = a, wd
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

    it("stay inside a small bag and a full one grown by Margin, smoothly, every quad the right way round, both sides, "
      .. "both phases; Margin 0 too", function()
      for _, margin in ipairs({ false, 0 }) do
        local s = copy(SHIPPED)
        if margin then s.Open.Margin, s.Close.Margin = margin, margin end
        shippedTheme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 } }) do
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            for _, phase in ipairs({ "Open", "Close" }) do
              local run = siphon:Begin(bodyOn(side, size[1], size[2], size[3]), phase)
              local m = s[phase].Margin * size[3]
              local what = string.format("%s %s %s m %s", size[2], side, phase, tostring(margin))
              for at = 0, run.clear, 0.01 do
                run:Draw(at)
                inside(run, size[1], size[2], m, what .. " " .. at)
              end
              smooth(run, 0, run.clear, 0.0005, siphon.TRAVEL_SPEED * size[3] * 0.0005 + 1e-6, what)
              run:Release()
            end
          end
        end
      end
    end)

    it("show every mote, on a small bag and a full one, whatever the seed", function()
      shipped()
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 } }) do
        for seed = 1, 3 do
          for _, phase in ipairs({ "Open", "Close" }) do
            seeded(seed * 7919)
            local run = siphon:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), phase)
            for i, m in ipairs(run.motes) do
              local most = 0
              for at = m.born, m.stop, 0.004 do
                run:Draw(at)
                most = math.max(most, seen(m.texture) / m.color[4])
              end
              assert.is_true(most > 0.5, string.format("%s %s mote %d seed %d: %.3f", size[2], phase, i, seed, most))
            end
            run:Release()
          end
        end
      end
    end)

    it("keep under the cost ceiling: the open under 100, the close under 164 on a full bag; Begin quick", function()
      shipped()
      local most = { Open = 0, Close = 0 }
      for seed = 1, 4 do
        for _, phase in ipairs({ "Open", "Close" }) do
          seeded(seed * 104729)
          local run = siphon:Begin(bodyOn("RIGHT", 1000, 458), phase)
          for at = 0, run.clear, 0.002 do
            run:Draw(at)
            local n = 0
            for _, t in ipairs(run.taken) do
              if t:IsShown() then n = n + 1 end
            end
            most[phase] = math.max(most[phase], n)
          end
          run:Release()
        end
      end
      print(string.format("most at once on 458 x 1000: open %d textures, close %d", most.Open, most.Close))
      assert.is_true(most.Open < 100 and most.Close < 164, most.Open .. " " .. most.Close)
      local times = {}
      for _, phase in ipairs({ "Open", "Close" }) do
        -- Averaged over 20 (the clock steps a millisecond at a time on Windows).
        siphon:Init()
        local clock = os.clock()
        for _ = 1, 20 do
          local run = siphon:Begin(bodyOn("RIGHT", 1000, 458), phase)
          run:Release()
        end
        times[phase] = (os.clock() - clock) / 20 * 1000
      end
      print(string.format("Begin on 458 x 1000: open %.2f ms, close %.2f ms", times.Open, times.Close))
      assert.is_true(times.Open < 3 and times.Close < 3)
    end)

    it("keep everything travelling within TRAVEL_SPEED: the heads, the cells, the motes, small and full", function()
      shipped()
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 }, { 3000, 2000, 1 } }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = siphon:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), phase)
          local most = siphon.TRAVEL_SPEED * size[3] * 0.0005 + 1e-6
          if phase == "Open" then
            for i = 1, 2 do
              local px, py
              for at = 0, run.lineTo, 0.0005 do
                local x, y = run:headAt(i, at)
                if px then assert.is_true(math.sqrt((x - px) ^ 2 + (y - py) ^ 2) <= most) end
                px, py = x, y
              end
            end
          end
          for _, v in ipairs(run.veins) do
            local was
            for at = v.from, v.to, 0.0005 do
              local tip = run:veinAt(v, at) * v.total
              if was then assert.is_true(tip - was <= most, string.format("vein tip %.2f", tip - was)) end
              was = tip
            end
          end
          for _, m in ipairs(run.motes) do
            local px, py
            for at = m.born, m.stop, 0.0005 do
              local x, y = run:moteAt(m, at)
              if px then assert.is_true(math.sqrt((x - px) ^ 2 + (y - py) ^ 2) <= most) end
              px, py = x, y
            end
          end
          run:Release()
        end
      end
    end)

    it("hold every cell's way itself inside the body grown by Margin, however many Turns, at Margin 0: its swirl's tilt "
      .. "held in, not left to the backstop", function()
      for _, turns in ipairs({ 1.25, 6 }) do
        local s = copy(SHIPPED)
        s.Close.Margin, s.Close.Siphon.Turns = 0, turns
        shippedTheme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 } }) do
          local run = siphon:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Close")
          for i, c in ipairs(run.cells) do
            for at = c.depart, c.arrive, 0.002 do
              local _, _, x, y = run:cellAt(c, at)
              assert.is_true(x >= L - 1e-6 and x <= L + size[2] + 1e-6 and y >= 900 - size[1] - 1e-6 and y <= 900 + 1e-6,
                string.format("turns %s %s cell %d at %.3f: %.1f, %.1f", turns, size[2], i, at, x, y))
            end
          end
          run:Release()
        end
      end
    end)

    it("throw no mote faster than TRAVEL_SPEED, however fast its Drift or Rise, on a huge body", function()
      local s = copy(SHIPPED)
      s.Open.Motes.Drift, s.Close.Motes.Rise = 40000, 40000
      shippedTheme(s)
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = siphon:Begin(bodyOn("RIGHT", 4000, 3000), phase)
        local m0 = s[phase].Margin
        local fastest = 0
        for _, m in ipairs(run.motes) do
          fastest = math.max(fastest, math.sqrt(m.vx * m.vx + m.vy * m.vy))
          local px, py
          for at = m.born, m.stop, 0.0005 do
            local x, y = run:moteAt(m, at)
            -- Its way itself ends inside the body grown by Margin, less its reach (the Troll frog's rule), not held
            -- there by the draw.
            local reach = m.half * math.sqrt(2)
            assert.is_true(x >= L - m0 + reach - 1e-6 and x <= L + 3000 + m0 - reach + 1e-6
              and y >= 900 - 4000 - m0 + reach - 1e-6 and y <= 900 + m0 - reach + 1e-6, phase .. " mote's way")
            if px then assert.is_true(math.sqrt((x - px) ^ 2 + (y - py) ^ 2) <= siphon.TRAVEL_SPEED * 0.0005 + 1e-6) end
            px, py = x, y
          end
        end
        assert.is_true(fastest > 0.4 * siphon.TRAVEL_SPEED, phase .. " " .. fastest)
        run:Release()
      end
    end)

    it("take odd numbers Check takes without error, smoothly, inside the body grown by Margin, a body of nothing too",
      function()
      local cases = {
        function(s)
          s.Open.Veins, s.Open.Motes, s.Open.Fill = nil, nil, nil
          s.Close.Stream, s.Close.Wine, s.Close.Glow, s.Close.Motes = nil, nil, nil, nil
        end,
        function(s)
          s.Open.Veins.Count, s.Open.Motes.Count, s.Close.Motes.Count = 0, 0, 0
          s.Close.Body.Jitter, s.Close.Siphon.Turns, s.Close.Glow.Shimmer = 0, 0, 0
          s.Open.Lines.Glow, s.Close.Siphon.Stretch = 0, 1
        end,
        function(s)
          s.Open.Margin, s.Close.Margin = 0, 0
        end,
        function(s)
          s.Open.Lines.Trail = 0.2
          s.Open.Lines.Width, s.Open.Lines.HeadSize = 40, 200
          s.Open.Spark.Size, s.Open.Flare.Size = 900, 900
          s.Close.Goblet.Size, s.Close.Goblet.MaxShare = 900, 1
          s.Open.Motes.Size, s.Close.Motes.Size = { 300, 400 }, { 300, 400 }
          s.Close.Stream.Width = 300
        end,
        function(s)
          s.Close.Body.Cell = 4
          s.Open.Fill.Cell = 3
          s.Close.Siphon.Turns = 6
          s.Open.Motes.Drift, s.Close.Motes.Rise = 4000, 4000
        end,
      }
      for n, change in ipairs(cases) do
        local s = copy(SHIPPED)
        change(s)
        assert.are.same({}, siphon:Check(s, NIGHTBORNE), n)
        shippedTheme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 30, 20, 1 }, { 0, 400, 1 }, { 600, 0, 1 }, { 0, 0, 1 } }) do
          local h, w, sc = size[1], size[2], size[3]
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            for _, phase in ipairs({ "Open", "Close" }) do
              local run = siphon:Begin(bodyOn(side, h, w, sc), phase)
              local margin = (s[phase].Margin or 0) * sc
              for at = 0, run.clear, 0.01 do
                run:Draw(at)
                inside(run, h, w, margin, n .. " " .. w .. "x" .. h .. " " .. side .. " " .. phase .. " " .. at)
              end
              if w > 100 and h > 100 then
                smooth(run, 0, run.clear, 0.0005, siphon.TRAVEL_SPEED * sc * 0.0005 + 1e-6, n .. " " .. side .. " "
                  .. phase)
              end
              run:Release()
            end
          end
        end
      end
    end)
  end)

  describe("runs", function()
    it("lingers on the layer's driver until its last part has gone, then stops it", function()
      local run = siphon:Begin(panelOn(), "Close")
      run:Linger(0.2)
      assert.is_true(siphon.living[run] == true)
      for _ = 1, math.ceil((run.clear - 0.2) / 0.01) + 2 do step(0.01) end
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)

    it("gives every texture back to the pool on Release, once", function()
      local run = siphon:Begin(panelOn(), "Close")
      local n = #run.taken
      local before = #siphon.pool
      run:Raise(0.7)
      run:Release()
      assert.are.equal(before + n, #siphon.pool)
      run:Release()
      assert.are.equal(before + n, #siphon.pool)
    end)

    it("hands a pooled texture out with no gradient, texture coordinates, corners or draw layer left from its last run",
      function()
      for _, first in ipairs({ "Open", "Close" }) do
        local run = siphon:Begin(panelOn(), first)
        run:Draw(0.7)
        for _, t in ipairs(run.taken) do
          t:SetGradient("HORIZONTAL", { r = 1, g = 1, b = 1, a = 1 }, { r = 1, g = 1, b = 1, a = 0 })
        end
        run:Release()
        for _, phase in ipairs({ "Open", "Close" }) do
          local nxt = siphon:Begin(panelOn(), phase)
          for _, t in ipairs(nxt.taken) do
            assert.is_nil(t._gradient)
            assert.are.same({ 0, 0, 0, 1, 1, 0, 1, 1 }, { t:GetTexCoord() })
            for k = 1, 4 do
              assert.are.same({ 0, 0 }, { t:GetVertexOffset(k) })
            end
          end
          nxt:Release()
        end
      end
    end)

    it("gives back what it took when its Begin fails part way", function()
      local s = copy(SIPH)
      s.Close.Motes.Colors = { "NoSuchColor" }
      theme(s)
      local function out()
        local pooled, n = {}, 0
        for _, t in ipairs(siphon.pool) do pooled[t] = true end
        for _, r in ipairs({ siphon:Layer():GetRegions() }) do
          if not pooled[r] then n = n + 1 end
        end
        return n
      end
      local before = out()
      assert.is_false(pcall(siphon.Begin, siphon, panelOn(), "Close"))
      assert.are.equal(before, out())
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = siphon:Begin(panel, "Close")
      run:Linger(0.2)
      local other = siphon:Begin(panelOn(), "Close")
      other:Linger(0.2)
      siphon:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(siphon.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      siphon.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = siphon:Begin(panelOn(), "Close")
      local good = siphon:Begin(panelOn(), "Close")
      bad:Linger(0.2)
      good:Linger(0.2)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(siphon.living[good] == true)
      siphon.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = siphon:Begin(panelOn(), "Close")
      run:Linger(0.2)
      siphon:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)
end)
