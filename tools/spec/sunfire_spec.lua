-- sunfire_spec.lua -- ns.Sunfire (themes/next/Sunfire.lua): a Next theme's panel opening as golden arcane runes trace its
-- frame while a phoenix sweeps across and the bag shimmers into place in its wake, and closing as it bursts into phoenix
-- fire and burns down to embers drawn up into a sunwell's radiance (Panel.Sunfire; the Races - Blood Elf theme; asked:
-- "maybe open is golden arcane runes tracing the window's filigree frame while a phoenix sweeps across and leaves it
-- shimmering into place in its wake, and close is the window bursting into phoenix fire and burning down to glowing
-- embers that drift up toward a sunwell-style radiance? floating mana crystals orbiting the frame and gold leaf peeling
-- and reforming would be cool touches too.").
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Sunfire.lua"))("BetterBags-Themes", ns)
local sunfire = ns.Sunfire

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

local SUNFIRE = {
  Open = {
    Reveal = { 0.64, 0.84 },
    Away = { 0.84, 0.94 },
    Trace = { Texture = "Line", Color = "Gold", Width = 8, Tile = 64, Time = { 0.02, 0.3 }, Spark = "Spark",
      SparkColor = "White", SparkSize = 24 },
    Burst = { Texture = "Glow", Color = "Gold", Size = 200, Time = { 0, 0.3 }, Spin = 90 },
    Phoenix = { Texture = "Phoenix", Color = "White", Frames = 4, Rate = 12, Size = 80, Time = { 0.08, 0.7 }, Turns = 1,
      Trail = "Trail", TrailColor = "Gold", TrailWidth = 24, TrailLag = 0.12, Segments = 8, Reach = 60 },
    Gild = { Texture = "Body", Color = "White", Tile = 200, Leaf = "GoldLeaf", LeafColor = "White", LeafTile = 100,
      Across = 4, Down = 6, Sweep = { 0.2, 0.44 }, Stagger = 0.04, Each = 0.16 },
    Crystals = { Texture = "Crystal", Colors = { "Blue", "Red" }, Count = 5, Size = 20, Orbit = { 0.7, 0.4 }, Turns = 0.5,
      Time = { 0, 0.94 } },
  },
  Close = {
    Hide = 0.3,
    Vanish = { 0.12, 0.28 },
    Burn = { Texture = "Body", Color = "White", Tile = 200, In = { 0.04, 0.12 }, Time = { 0.28, 0.7 }, Columns = 8,
      Ragged = 20, Edge = "Edge", EdgeColor = "Gold", EdgeHeight = 8 },
    Ignite = { Texture = "Glow", Color = "Gold", Time = { 0.28, 0.45 } },
    Flames = { Texture = "Flame", Colors = { "Gold", "Red" }, Height = 60, Tile = 100, Scroll = 2 },
    Embers = { Texture = "Ember", Colors = { "Gold" }, Count = 20, Size = { 4, 8 }, Life = 0.6, Sway = { 6, 1.5 },
      Reach = 0 },
    Leaf = { Texture = "Leaf", Colors = { "Gold" }, Count = 6, Size = { 8, 12 }, Life = 0.8, Sway = { 8, 1 }, Spin = 200 },
    Radiance = { Texture = "Glow", Color = "White", Size = 160, Time = { 0.28, 1.5 } },
  },
}

-- The open's last part: the trace, the gilded cells and the crystals fading by Away's end. The close's: the last leaf, born by 0.7,
-- lives 0.8, and the radiance stays lit until then.
local OPEN_CLEAR, CLOSE_CLEAR = 0.94, 1.5
-- The body: left 1000, top 900, 400 x 600 (to 300), its middle 1200, 600.
local L, T, B, R, CX, CY = 1000, 900, 300, 1400, 1200, 600
local WHITE, GOLD, RED, BLUE = { 1, 1, 1, 1 }, { 1, 0.8, 0.3, 1 }, { 0.9, 0.2, 0.2, 1 }, { 0.3, 0.7, 1, 1 }

local function near(a, b, eps)
  return math.abs(a - b) <= (eps or 1e-6)
end

local function smoothstep(e0, e1, x)
  local t = math.max(0, math.min(1, (x - e0) / (e1 - e0)))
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

local function color(t)
  return { t:GetVertexColor() }
end

local function alpha(t)
  return (select(4, t:GetVertexColor()))
end

-- The u of a texture's corner drawn furthest left.
local function uLeft(t)
  local c, uv = corners(t), { t:GetTexCoord() }
  local best, u = math.huge, nil
  for k = 1, 4 do
    if c[k][1] < best - 1e-9 then best, u = c[k][1], uv[2 * k - 1] end
  end
  return u
end

-- Which way a quad's art faces on screen, read from its corners and their coordinates: head, from the middle of its
-- right edge in the art (u 1) to its left (u 0); up, from its bottom (v 1) to its top (v 0). The phoenix is drawn flying
-- toward u 0, upright: head x up is negative for art drawn as it is, positive for art turned over.
local function artAxes(t)
  local c, uv = corners(t), { t:GetTexCoord() }
  local lo, hi, top, bottom = { 0, 0 }, { 0, 0 }, { 0, 0 }, { 0, 0 }
  local us = {}
  for k = 1, 4 do us[k] = uv[2 * k - 1] end
  local umin = math.min(us[1], us[2], us[3], us[4])
  for k = 1, 4 do
    local side = (math.abs(us[k] - umin) < 1e-9) and lo or hi
    side[1], side[2] = side[1] + c[k][1] / 2, side[2] + c[k][2] / 2
    local edge = uv[2 * k] < 0.5 and top or bottom
    edge[1], edge[2] = edge[1] + c[k][1] / 2, edge[2] + c[k][2] / 2
  end
  local head = { lo[1] - hi[1], lo[2] - hi[2] }
  local up = { top[1] - bottom[1], top[2] - bottom[2] }
  return head, up, head[1] * up[2] - head[2] * up[1]
end

-- Both triangles the client draws, UL LL UR and LR UR LL, each wound the same way.
local function bothRound(t)
  local c = corners(t)
  local function cross(o, p, q)
    return (p[1] - o[1]) * (q[2] - o[2]) - (p[2] - o[2]) * (q[1] - o[1])
  end
  return cross(c[1], c[2], c[3]) >= -1e-6 and cross(c[4], c[3], c[2]) >= -1e-6
end

describe("ns.Sunfire", function()
  local savedRandom

  local function theme(spec)
    UseNextTheme({
      Palette = { White = WHITE, Gold = GOLD, Red = RED, Blue = BLUE },
      Textures = { Line = "line.png", Spark = "spark.png", Phoenix = "phoenix.png", Trail = "trail.png", Body = "body.png",
        Shimmer = "shimmer.png", Crystal = "crystal.png", Edge = "edge.png", Glow = "glow.png", Flame = "flame.png",
        Ember = "ember.png", Leaf = "leaf.png", GoldLeaf = "goldleaf.png" },
      Panel = { Sunfire = spec },
    })
  end

  local function panelOn(side, scale, strength)
    local s = scale or 1
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, 600 * s, 400 * s, s end,
      frame = strength and { GetAlpha = function() return strength end } or nil }
  end

  local function driver()
    return sunfire:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded()
    local seed = 11
    sunfire.Random = function()
      seed = (seed * 16807) % 2147483647
      return seed / 2147483647
    end
  end

  -- Each shown quad's corners, mirrored back when asked, sorted.
  local function shapes(run, mirror)
    local out = {}
    for _, t in ipairs(run.taken) do
      if t:IsShown() then
        local c = corners(t)
        local pts = {}
        for k = 1, 4 do
          local x = mirror and 2 * CX - c[k][1] or c[k][1]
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

  -- Every corner of every shown quad inside the body (h x w from 1000, 900), or past its inner side by up to reach; every
  -- quad wound both ways alike. side "LEFT" has its inner side on the right.
  local function inside(run, h, w, reach, side, what)
    local lo, hi = L, L + w
    if side == "LEFT" then hi = hi + reach else lo = lo - reach end
    for _, t in ipairs(run.taken) do
      if t:IsShown() then
        for _, p in ipairs(corners(t)) do
          assert.is_true(p[1] >= lo - 1e-6 and p[1] <= hi + 1e-6 and p[2] >= T - h - 1e-6 and p[2] <= T + 1e-6,
            string.format("%s %s at %.3f, %.3f", what, tostring(t:GetTexture()), p[1], p[2]))
        end
        assert.is_true(bothRound(t), what .. " " .. tostring(t:GetTexture()))
      end
    end
  end

  -- No shown quad's middle moving more than most units between two draws dt apart, its strength changing by more than
  -- 0.06, or a quad more than a unit across showing or hiding at more than 0.06 of strength.
  local function smooth(run, t0, t1, dt, most, what)
    local was = {}
    local function size(t)
      local l, r, b, tp = box(t)
      return math.min(r - l, tp - b)
    end
    for at = t0, t1, dt do
      run:Draw(at)
      for _, t in ipairs(run.taken) do
        local w = was[t]
        if t:IsShown() then
          local x, y = middle(t)
          local a = alpha(t)
          local tex = tostring(t:GetTexture())
          if w then
            local d = math.sqrt((x - w[1]) ^ 2 + (y - w[2]) ^ 2)
            assert.is_true(d <= most, string.format("%s %s at %.4f moved %.2f", what, tex, at, d))
            assert.is_true(math.abs(a - w[3]) <= 0.06,
              string.format("%s %s at %.4f strength %.3f to %.3f", what, tex, at, w[3], a))
          else
            assert.is_true(a <= 0.06 or size(t) < 1,
              string.format("%s %s at %.4f showed at %.3f", what, tex, at, a))
          end
          was[t] = { x, y, a, size(t) }
        else
          if w then
            assert.is_true(w[3] <= 0.06 or w[4] < 1,
              string.format("%s %s at %.4f hid at %.3f", what, tostring(t:GetTexture()), at, w[3]))
          end
          was[t] = nil
        end
      end
    end
  end

  local function shipped()
    local found
    local tns = { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\", RegisterNextTheme = function(t) found = t end }
    assert(loadfile(THEMES .. "themes/next/BloodElf.lua"))("BetterBags-Themes", tns)
    UseNextTheme({ Palette = found.Palette, Textures = found.Textures, Panel = { Sunfire = found.Panel.Sunfire } })
    return found.Panel.Sunfire
  end

  before_each(function()
    savedRandom = sunfire.Random
    seeded()
    sunfire:Init()
    theme(copy(SUNFIRE))
  end)

  after_each(function()
    sunfire:Init()
    sunfire.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Sunfire.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Sunfire)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Sunfire.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Sunfire }, with.PanelEngines)
    end)
  end)

  describe("Check", function()
    it("finds nothing wrong with a whole sunfire", function()
      assert.are.same({}, sunfire:Check(copy(SUNFIRE)))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(SUNFIRE)
      s.Open.Phoenix.Colour = "White"
      s.Close.Embers.Wings = 2
      s.Close.Leaf = 4
      local problems = sunfire:Check(s)
      assert.is_true(has(problems, "Panel.Sunfire.Open.Phoenix.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Sunfire.Close.Embers.Wings: no such part"))
      assert.is_true(has(problems, "Panel.Sunfire.Close.Leaf: a table"))
    end)

    it("needs a Reveal inside the bank's second, a Hide, and the panel faded out by it", function()
      local s = copy(SUNFIRE)
      s.Open.Reveal = { 0.6, 1.2 }
      s.Close.Hide = nil
      local problems = sunfire:Check(s)
      assert.is_true(has(problems, "Panel.Sunfire.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Sunfire.Close.Hide: more than nothing"))
      s = copy(SUNFIRE)
      s.Close.Vanish = { 0.1, 0.5 }
      assert.is_true(has(sunfire:Check(s), "Panel.Sunfire.Close.Vanish: ends by Hide"))
    end)

    it("needs every window, range, count and size a run reads", function()
      local s = copy(SUNFIRE)
      s.Open.Trace.Width = 0
      s.Open.Trace.Time = { -0.1, 0.2 }
      s.Open.Phoenix.Frames = 1.5
      s.Open.Phoenix.Rate = -1
      s.Open.Phoenix.TrailColor = 4
      s.Open.Phoenix.Segments = 0.5
      s.Open.Gild.Each = 0
      s.Open.Burst.Size = 0
      s.Open.Crystals.Count = 0
      s.Open.Crystals.Orbit = { 1.2, 0.5 }
      s.Close.Burn.Columns = 0
      s.Close.Burn.Ragged = -3
      s.Close.Flames.Height = 0
      s.Close.Flames.Colors = { 3 }
      s.Close.Embers.Size = { 0, 2 }
      s.Close.Leaf.Sway = { -1, 2 }
      s.Close.Radiance.Size = 0
      local problems = sunfire:Check(s)
      assert.is_true(has(problems, "Panel.Sunfire.Open.Trace.Width: more than nothing"))
      assert.is_true(has(problems, "Panel.Sunfire.Open.Trace.Time: two numbers from 0, the first earlier"))
      assert.is_true(has(problems, "Panel.Sunfire.Open.Phoenix.Frames: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Sunfire.Open.Phoenix.Rate: no less than nothing"))
      assert.is_true(has(problems, "Panel.Sunfire.Open.Phoenix.TrailColor: a palette name"))
      assert.is_true(has(problems, "Panel.Sunfire.Open.Phoenix.Segments: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Sunfire.Open.Gild.Each: more than nothing"))
      assert.is_true(has(problems, "Panel.Sunfire.Open.Burst.Size: more than nothing"))
      assert.is_true(has(problems, "Panel.Sunfire.Open.Crystals.Count: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Sunfire.Open.Crystals.Orbit: two shares from 0 to 1"))
      assert.is_true(has(problems, "Panel.Sunfire.Close.Burn.Columns: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Sunfire.Close.Burn.Ragged: no less than nothing"))
      assert.is_true(has(problems, "Panel.Sunfire.Close.Flames.Height: more than nothing"))
      assert.is_true(has(problems, "Panel.Sunfire.Close.Flames.Colors: palette names"))
      assert.is_true(has(problems, "Panel.Sunfire.Close.Embers.Size: two numbers more than nothing, the first no larger"))
      assert.is_true(has(problems, "Panel.Sunfire.Close.Leaf.Sway: how far and how many a second, neither below 0"))
      assert.is_true(has(problems, "Panel.Sunfire.Close.Radiance.Size: more than nothing"))
    end)

    it("needs the part each part belongs to", function()
      local s = copy(SUNFIRE)
      s.Close.Burn = nil
      local problems = sunfire:Check(s)
      for _, name in ipairs({ "Ignite", "Flames", "Embers", "Leaf", "Radiance" }) do
        assert.is_true(has(problems, "Panel.Sunfire.Close." .. name .. ": needs Burn"), name)
      end
    end)

    it("needs the bag gilded and the frame traced before the panel shows, the phoenix gone by Away's end, each window "
      .. "long enough", function()
      local s = copy(SUNFIRE)
      s.Open.Phoenix.Time = { 0.3, 0.99 }
      s.Open.Trace.Time = { 0.3, 0.9 }
      s.Open.Crystals.Time = { 0, 0.99 }
      s.Open.Away = { 0.8, 0.94 }
      s.Open.Burst.Time = { 0.5, 0.9 }
      s.Open.Gild.Sweep = { 0.3, 0.5 }
      s.Open.Gild.Stagger = 0.3
      local problems = sunfire:Check(s)
      assert.is_true(has(problems, "Panel.Sunfire.Open.Phoenix.Time: ends by Away's end"))
      assert.is_true(has(problems, "Panel.Sunfire.Open.Burst.Time: ends by Reveal's end"))
      assert.is_true(has(problems, "Panel.Sunfire.Open.Gild.Sweep: every cell turned by Reveal's start"))
      assert.is_true(has(problems, "Panel.Sunfire.Open.Gild.Stagger: no longer than Sweep"))
      assert.is_true(has(problems, "Panel.Sunfire.Open.Trace.Time: ends by Reveal's end"))
      assert.is_true(has(problems, "Panel.Sunfire.Open.Crystals.Time: ends by Away's end"))
      assert.is_true(has(problems, "Panel.Sunfire.Open.Away: from no earlier than Reveal's end"))
      s = copy(SUNFIRE)
      s.Open.Away = { 0.84, 0.8401 }
      s.Open.Crystals.Time = { 0, 0.84 }
      s.Close.Burn.In = { 0.04, 0.0401 }
      problems = sunfire:Check(s)
      assert.is_true(has(problems, "Panel.Sunfire.Open.Away: at least " .. sunfire.MIN_SPAN), "review 2")
      assert.is_true(has(problems, "Panel.Sunfire.Close.Burn.In: at least " .. sunfire.MIN_SPAN), "review 2")
      s = copy(SUNFIRE)
      s.Open.Trace.Time = { 0.1, 0.11 }
      assert.is_true(has(sunfire:Check(s), "Panel.Sunfire.Open.Trace.Time: at least " .. sunfire.MIN_SPAN))
      -- The open's reworked parts (the second review: none of these was tested).
      s = copy(SUNFIRE)
      s.Open.Burst.Time = { 0, 0.01 }
      s.Open.Phoenix.Time = { 0.1, 0.11 }
      s.Open.Gild.Each = 0.01
      problems = sunfire:Check(s)
      assert.is_true(has(problems, "Panel.Sunfire.Open.Burst.Time: at least " .. sunfire.MIN_SPAN))
      assert.is_true(has(problems, "Panel.Sunfire.Open.Phoenix.Time: at least " .. sunfire.MIN_SPAN))
      assert.is_true(has(problems, "Panel.Sunfire.Open.Gild.Each: at least " .. sunfire.MIN_SPAN))
      s = copy(SUNFIRE)
      s.Open.Away = nil
      assert.is_true(has(sunfire:Check(s), "Panel.Sunfire.Open.Away: two numbers from 0, the first earlier"))
    end)

    it("needs a phoenix that flies, and numbers that are finite (review 2 of the open)", function()
      -- With no turns the bird stood still from 0.3 to 0.8 of its flight, then turned a quarter in one frame.
      local s = copy(SUNFIRE)
      s.Open.Phoenix.Turns = 0
      assert.is_true(has(sunfire:Check(s), "Panel.Sunfire.Open.Phoenix.Turns: a number other than 0"))
      -- Infinities made corners and texture coordinates NaN.
      s = copy(SUNFIRE)
      s.Open.Phoenix.Rate = math.huge
      s.Open.Phoenix.Reach = math.huge
      s.Open.Burst.Spin = -math.huge
      s.Open.Gild.Sweep = { 0.2, math.huge }
      local problems = sunfire:Check(s)
      assert.is_true(has(problems, "Panel.Sunfire.Open.Phoenix.Rate"))
      assert.is_true(has(problems, "Panel.Sunfire.Open.Phoenix.Reach"))
      assert.is_true(has(problems, "Panel.Sunfire.Open.Burst.Spin"))
      assert.is_true(has(problems, "Panel.Sunfire.Open.Gild.Sweep"))
      s = copy(SUNFIRE)
      s.Open.Phoenix.Turns = -1
      assert.are.same({}, sunfire:Check(s))
    end)

    it("needs the body over the panel before it fades, burning after it has gone, the radiance up for every ember",
      function()
        local s = copy(SUNFIRE)
        s.Close.Burn.In = { 0.1, 0.2 }
        s.Close.Burn.Time = { 0.2, 0.7 }
        s.Close.Ignite.Time = { 0.2, 0.4 }
        s.Close.Radiance.Time = { 0.1, 1.2 }
        local problems = sunfire:Check(s)
        assert.is_true(has(problems, "Panel.Sunfire.Close.Burn.In: up by Vanish's start"))
        assert.is_true(has(problems, "Panel.Sunfire.Close.Burn.Time: from no earlier than Vanish's end"))
        assert.is_true(has(problems, "Panel.Sunfire.Close.Ignite.Time: from no earlier than Vanish's end"))
        assert.is_true(has(problems, "Panel.Sunfire.Close.Radiance.Time: from no earlier than the burn's start"))
        assert.is_true(has(problems, "Panel.Sunfire.Close.Radiance.Time: lit until the last ember and leaf reach it"))
      end)

    it("needs art for every part it draws", function()
      local s = copy(SUNFIRE)
      s.Open.Trace.Texture = nil
      s.Open.Trace.Spark = {}
      s.Close.Burn.Edge = {}
      s.Close.Flames.Texture = nil
      local problems = sunfire:Check(s)
      assert.is_true(has(problems, "Panel.Sunfire.Open.Trace.Texture: a texture"))
      assert.is_true(has(problems, "Panel.Sunfire.Open.Trace.Spark: a texture"))
      assert.is_true(has(problems, "Panel.Sunfire.Close.Burn.Edge: a texture"))
      assert.is_true(has(problems, "Panel.Sunfire.Close.Flames.Texture: a texture"))
    end)

    it("takes a sunfire with only the parts it has", function()
      assert.are.same({}, sunfire:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3, Vanish = { 0, 0.3 } } }))
    end)

    it("finds nothing wrong with the sunfire of any theme the addon ships, its palette names all there", function()
      local sonataNext = FreshNextThemes()
      local loader = dofile("tools/next_theme_check/themes.lua")
      local keys = loader.Load()
      local checked = {}
      for _, key in ipairs(keys) do
        local resolved = sonataNext:Resolve(key)
        local P = resolved.Panel and resolved.Panel.Sunfire
        if P ~= nil then
          table.insert(checked, key)
          assert.are.same({}, sunfire:Check(P), key)
          local names = {}
          local O, C = P.Open or {}, P.Close or {}
          for _, M in ipairs({ O.Crystals, C.Flames, C.Embers, C.Leaf }) do
            for _, n in ipairs(M and M.Colors or {}) do table.insert(names, n) end
          end
          for _, n in ipairs({ O.Trace and O.Trace.SparkColor, O.Phoenix and O.Phoenix.TrailColor,
            O.Gild and O.Gild.LeafColor, C.Burn and C.Burn.EdgeColor }) do
            table.insert(names, n)
          end
          for _, n in ipairs(names) do
            assert.is_not_nil(resolved.Palette[n], key .. " names no color " .. n)
          end
        end
      end
      print("themes with a sunfire: " .. (#checked > 0 and table.concat(checked, ", ") or "none yet"))
      FreshNextThemes()
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(sunfire:Spec())
      assert.is_false(sunfire:Opens())
      assert.is_false(sunfire:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.are.equal(0.84, sunfire:OpenTime())
      assert.are.equal(0.84, sunfire:OpenLock())
      assert.are.equal(0.3, sunfire:CloseTime())
    end)

    it("knows when each phase's last part has gone", function()
      assert.is_true(near(sunfire:ClearTime("Open"), OPEN_CLEAR), sunfire:ClearTime("Open"))
      assert.is_true(near(sunfire:ClearTime("Close"), CLOSE_CLEAR), sunfire:ClearTime("Close"))
      local s = copy(SUNFIRE)
      s.Close.Radiance = nil
      s.Close.Leaf = nil
      theme(s)
      -- The last ember born by 0.7 lives 0.6.
      assert.is_true(near(sunfire:ClearTime("Close"), 1.3), sunfire:ClearTime("Close"))
      s.Open = { Reveal = { 0.2, 0.5 } }
      theme(s)
      assert.is_true(near(sunfire:ClearTime("Open"), 0.5), sunfire:ClearTime("Open"))
    end)

    it("lists in its key tables every key the test sunfire gives", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      local O, C = SUNFIRE.Open, SUNFIRE.Close
      each(SUNFIRE, sunfire.KEYS, "Sunfire")
      each(O, sunfire.OPEN_KEYS, "Open")
      each(O.Trace, sunfire.TRACE_KEYS, "Trace")
      each(O.Burst, sunfire.BURST_KEYS, "Burst")
      each(O.Phoenix, sunfire.PHOENIX_KEYS, "Phoenix")
      each(O.Gild, sunfire.GILD_KEYS, "Gild")
      each(O.Crystals, sunfire.CRYSTALS_KEYS, "Crystals")
      each(C, sunfire.CLOSE_KEYS, "Close")
      each(C.Burn, sunfire.BURN_KEYS, "Burn")
      each(C.Ignite, sunfire.GLOW_KEYS, "Ignite")
      each(C.Radiance, sunfire.GLOW_KEYS, "Radiance")
      each(C.Flames, sunfire.FLAMES_KEYS, "Flames")
      each(C.Embers, sunfire.MOTE_KEYS, "Embers")
      each(C.Leaf, sunfire.MOTE_KEYS, "Leaf")
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels, taking no mouse", function()
      local layer = sunfire:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(39, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = sunfire:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(sunfire:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("held in by the body's sides", function()
    it("fades a small part as its leading edge nears the outer side, the top or the bottom, and holds it in", function()
      local run = sunfire:Begin(panelOn(), "Open")
      local band = math.max(8 * 0.5, sunfire.FADE)
      local function at(x, y, wantX, wantY, wantShows)
        local hx, hy, shows = run:held(x, y, 8, 8, 0)
        assert.is_true(near(hx, wantX) and near(hy, wantY) and near(shows, wantShows),
          string.format("%.2f, %.2f: %.2f, %.2f, %.3f", x, y, hx, hy, shows))
      end
      at(R - 10, CY, R - 10, CY, 2 / band)
      at(CX, T - 9, CX, T - 9, 1 / band)
      at(CX, B + 11, CX, B + 11, 3 / band)
      at(R + 5, T + 5, R - 8, T - 8, 0)
      at(CX, CY, CX, CY, 1)
      at(L + 10, CY, L + 10, CY, 2 / band)
      at(L - 5, CY, L + 8, CY, 0)
      -- With a reach, past the inner side it fades by its leading edge over it (review 4).
      local hx, _, shows = run:held(L - 10, CY, 8, 8, 40)
      assert.is_true(near(hx, L - 10) and near(shows, (L - 18 - (L - 40)) / 40), shows)
      run:Release()
    end)
  end)

  describe("a sunburst, a phoenix's loop, the frame traced, the bag gilded in", function()
    -- Where the phoenix is at time t (unmirrored), as the engine puts it: out of the middle, round an ellipse held in by
    -- half its diagonal, one turn, then out past the inner side by its reach.
    local function bird(t)
      local u = (t - 0.08) / 0.62
      local k = smoothstep(0, 0.3, u)
      local angle = -math.pi / 2 + 2 * math.pi * smoothstep(0, 1, u)
      local d = 40 * math.sqrt(2)
      local rx, ry = 200 - d, 300 - d
      local x, y = CX + rx * k * math.cos(angle), CY + ry * k * math.sin(angle)
      return x + (L - 60 + d - x) * smoothstep(0.8, 1, u), y
    end

    it("shows the panel over its Reveal, none before", function()
      local run = sunfire:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.5))
      assert.is_true(near(run:Unfold(0.74), smoothstep(0.64, 0.84, 0.74)))
      assert.are.equal(1, run:Unfold(0.84))
      run:Release()
    end)

    it("ignites a sunburst in the body's middle, turning, swelling once over its Time, inside the body", function()
      local run = sunfire:Begin(panelOn(), "Open")
      run:Unfold(0.15)
      local x, y = middle(run.burst)
      assert.is_true(near(x, CX) and near(y, CY))
      local c = corners(run.burst)
      assert.is_true(near(math.sqrt((c[3][1] - c[1][1]) ^ 2 + (c[3][2] - c[1][2]) ^ 2), 200, 1e-6))
      assert.is_true(near(alpha(run.burst), GOLD[4] * math.sin(math.pi * 0.5), 1e-6))
      -- Turned Spin degrees a second.
      local angle = math.atan2(c[3][2] - c[1][2], c[3][1] - c[1][1])
      assert.is_true(near(angle, math.rad(90 * 0.15), 1e-6), angle)
      assert.are.equal("ADD", run.burst:GetBlendMode())
      run:Unfold(0.3)
      assert.is_false(run.burst:IsShown())
      run:Release()
    end)

    it("brings the phoenix out of the middle small and grows it to its size", function()
      local run = sunfire:Begin(panelOn(), "Open")
      run:Unfold(0.09)
      local x, y = middle(run.phoenix)
      local bx, by = bird(0.09)
      assert.is_true(near(x, bx, 1e-6) and near(y, by, 1e-6))
      assert.is_true(math.abs(x - CX) < 5 and math.abs(y - CY) < 5)
      local c = corners(run.phoenix)
      local side = math.sqrt((c[3][1] - c[1][1]) ^ 2 + (c[3][2] - c[1][2]) ^ 2)
      assert.is_true(side < 0.5 * 80, side)
      run:Release()
    end)

    it("flies the phoenix once round the bag inside it, facing the way it flies, flapping", function()
      local run = sunfire:Begin(panelOn(), "Open")
      -- Half way: at the top of its loop, flying toward the inner side, upright, full size.
      run:Unfold(0.39)
      local x, y = middle(run.phoenix)
      local bx, by = bird(0.39)
      assert.is_true(near(x, bx, 1e-6) and near(y, by, 1e-6) and near(x, CX, 1e-6) and near(y, CY + 300 - 40 * math.sqrt(2), 1e-6))
      local l, r, b, tp = box(run.phoenix)
      assert.is_true(near(r - l, 80, 1e-3) and near(tp - b, 80, 1e-3))
      local frame = math.floor((0.39 - 0.08) * 12) % 4 + 1
      assert.is_true(near(uLeft(run.phoenix), (frame - 1) / 4, 1e-6), "drawn as it is when flying toward the inner side")
      assert.is_false(run.flipped)
      local head, _, turned = artAxes(run.phoenix)
      assert.is_true(head[1] < 0 and turned < 0, "flying toward the inner side, upright, as drawn")
      -- Low on the inner side of its loop, flying toward the outer side: its art turned over.
      local lo, hi = 0.39, 0.7
      for _ = 1, 40 do
        local mid = (lo + hi) / 2
        if smoothstep(0, 1, (mid - 0.08) / 0.62) < 0.875 then lo = mid else hi = mid end
      end
      run:Unfold(lo)
      assert.is_true(run.flipped, "its art turned over flying toward the outer side")
      head, _, turned = artAxes(run.phoenix)
      assert.is_true(turned > 0, "its art turned over, still upright (review 2)")
      -- Its head toward its heading, down and toward the outer side. On an ellipse taller than wide (rx 143.4,
      -- ry 243.4) the way down and out at 225 degrees round it.
      local angle = math.atan2(head[2], head[1])
      local want = math.atan2(-(300 - 40 * math.sqrt(2)), 200 - 40 * math.sqrt(2))
      assert.is_true(math.abs(angle - want) < 0.01, angle .. " " .. want)
      run:Release()
    end)

    it("turns the phoenix's art over through edge-on as it crosses upright, never at once (review 2)", function()
      -- Its art was mirrored in one frame at full strength each time its heading crossed upright (three times a flight).
      local run = sunfire:Begin(panelOn(), "Open")
      local was, crossings = nil, 0
      for k = 0, math.floor(0.62 / 0.0005) do
        local t = 0.08 + k * 0.0005
        run:Unfold(t)
        if run.phoenix:IsShown() then
          local _, up, turned = artAxes(run.phoenix)
          local tall = math.sqrt(up[1] ^ 2 + up[2] ^ 2)
          local sign = turned > 1e-9 and 1 or turned < -1e-9 and -1 or 0
          if was and sign ~= 0 and was[1] ~= 0 and sign ~= was[1] then
            crossings = crossings + 1
            assert.is_true(tall < 8 and was[2] < 8, "turned over at " .. t .. " from " .. was[2] .. " to " .. tall .. " tall")
          end
          if sign ~= 0 then was = { sign, tall } end
        end
      end
      assert.is_true(crossings >= 2, crossings)
      run:Release()
    end)

    it("sends the phoenix out past the inner side at the end, fading by its leading edge over its reach", function()
      local run = sunfire:Begin(panelOn(), "Open")
      run:Unfold(0.68)
      local x = middle(run.phoenix)
      local bx = bird(0.68)
      assert.is_true(near(x, bx, 1e-6))
      local u = (0.68 - 0.08) / 0.62
      local d = 40 * math.sqrt(2)
      local want = smoothstep(0, 0.1, u) * (1 - smoothstep(0.9, 1, u)) * math.max(0, math.min(1, (x - d - (L - 60)) / 60))
      assert.is_true(near(alpha(run.phoenix), want, 1e-6), alpha(run.phoenix) .. " " .. want)
      run:Unfold(0.7)
      assert.is_false(run.phoenix:IsShown())
      run:Release()
    end)

    it("trails a ribbon of fire along the phoenix's path behind it, tapering, its art from the bird back", function()
      local run = sunfire:Begin(panelOn(), "Open")
      assert.are.equal(8, #run.trail)
      run:Unfold(0.45)
      for j, seg in ipairs(run.trail) do
        local x, y = middle(seg)
        local x0, y0 = bird(0.45 - 0.12 * (j - 1) / 8)
        local x1, y1 = bird(0.45 - 0.12 * j / 8)
        assert.is_true(near(x, (x0 + x1) / 2, 1e-6) and near(y, (y0 + y1) / 2, 1e-6), j)
        assert.are.equal("ADD", seg:GetBlendMode())
        local uv = { seg:GetTexCoord() }
        assert.is_true(near(math.min(uv[1], uv[3], uv[5], uv[7]), (j - 1) / 8, 1e-6), "u from the bird back")
      end
      -- Tapering: the first segment wider at its head than the last at its tail.
      local c1, c8 = corners(run.trail[1]), corners(run.trail[8])
      local function ends(c)
        local a = math.sqrt((c[1][1] - c[2][1]) ^ 2 + (c[1][2] - c[2][2]) ^ 2)
        local b = math.sqrt((c[3][1] - c[4][1]) ^ 2 + (c[3][2] - c[4][2]) ^ 2)
        return math.max(a, b), math.min(a, b)
      end
      local w1 = ends(c1)
      local _, w8 = ends(c8)
      assert.is_true(near(w1, 24, 1e-6) and w8 < 1e-6, w1 .. " " .. w8)
      run:Release()
    end)

    it("traces the frame both ways from the top inner corner, inside the body, never doubled at a corner", function()
      local run = sunfire:Begin(panelOn(), "Open")
      run:Unfold(0.16)
      -- Half way: the top whole and 96 down the outer side; 488 down the inner side, none of the bottom.
      local top, outer, inner, bottom = run.strips[1], run.strips[2], run.strips[3], run.strips[4]
      local l, r, b, tp = box(top)
      assert.is_true(near(l, L) and near(r, R) and near(b, T - 8) and near(tp, T))
      l, r, b, tp = box(outer)
      assert.is_true(near(l, R - 8) and near(r, R) and near(tp, T - 8) and near(b, T - 8 - 96, 1e-6), b)
      l, r, b, tp = box(inner)
      assert.is_true(near(l, L) and near(r, L + 8) and near(tp, T - 8) and near(b, T - 8 - 488, 1e-6), b)
      local bl, br, bb, bt = box(bottom)
      assert.is_true(near(bl, br) or near(bb, bt))
      assert.are.equal("ADD", top:GetBlendMode())
      local uv = { outer:GetTexCoord() }
      assert.is_true(near(math.min(uv[1], uv[3], uv[5], uv[7]), 400 / 64, 1e-6))
      run:Unfold(0.3)
      l, r, b, tp = box(bottom)
      assert.is_true(near(l, L + 8) and near(r, R - 8) and near(b, B) and near(tp, B + 8))
      run:Unfold(0.89)
      assert.is_true(near(alpha(top), 1 - smoothstep(0.84, 0.94, 0.89)))
      run:Release()
    end)

    it("rides a spark on each tracer's head, inside the body, fading in and out", function()
      local run = sunfire:Begin(panelOn(), "Open")
      run:Unfold(0.16)
      local x, y = middle(run.sparks[1])
      assert.is_true(near(x, R - 12) and near(y, T - 8 - 96, 1e-6), x .. " " .. y)
      x, y = middle(run.sparks[2])
      assert.is_true(near(x, L + 12) and near(y, T - 8 - 488, 1e-6), x .. " " .. y)
      assert.is_true(near(alpha(run.sparks[1]), 1))
      run:Unfold(0.3)
      assert.is_false(run.sparks[1]:IsShown())
      run:Release()
    end)

    it("runs each spark along the trace's middle line, never cutting a corner, whatever its size (review 1)", function()
      local s = copy(SUNFIRE)
      s.Open.Trace.SparkSize = 4
      s.Open.Trace.Width = 10
      theme(s)
      local run = sunfire:Begin(panelOn(), "Open")
      local was = {}
      for at = 0.021, 0.3, 0.0005 do
        run:Unfold(at)
        for k, spark in ipairs(run.sparks) do
          if spark:IsShown() then
            local x, y = middle(spark)
            if was[k] then
              local d = math.sqrt((x - was[k][1]) ^ 2 + (y - was[k][2]) ^ 2)
              assert.is_true(d < 3, k .. " " .. at .. " " .. d)
            end
            was[k] = { x, y }
          end
        end
      end
      run:Release()
    end)

    it("gilds the bag in from its middle: each cell flips in as gold leaf, then turns over to the body's art", function()
      local run = sunfire:Begin(panelOn(), "Open")
      assert.are.equal(24, #run.gild)
      local far = math.sqrt(150 ^ 2 + 250 ^ 2)
      for _, c in ipairs(run.gild) do
        local share = math.sqrt((c.x - CX) ^ 2 + (c.y - CY) ^ 2) / far
        local due = 0.2 + (0.24 - 0.04) * share
        assert.is_true(c.start >= due - 1e-9 and c.start <= due + 0.04 + 1e-9, c.start .. " " .. due)
      end
      local c = run.gild[10]
      local function at(f)
        run:Unfold(c.start + 0.16 * f)
      end
      at(0.0001)
      assert.is_true(not c.gold:IsShown() or (function() local l, r = box(c.gold); return r - l < 1 end)())
      at(1 / 3)
      assert.is_true(near(alpha(c.gold), 1), "face on, at full strength")
      local l, r, b, tp = box(c.gold)
      assert.is_true(near(r - l, 100, 1e-6) and near(tp - b, 100, 1e-6) and near((l + r) / 2, c.x, 1e-6))
      assert.is_false(c.art:IsShown())
      local guv = { c.gold:GetTexCoord() }
      assert.is_true(near(math.max(guv[1], guv[5]) - math.min(guv[1], guv[5]), 100 / 100, 1e-6), "a cell of gold leaf")
      at(0.5)
      l, r = box(c.gold)
      assert.is_true(near(r - l, 100 * math.abs(math.sin(1.5 * math.pi * 0.5)), 1e-6))
      at(5 / 6)
      assert.is_false(c.gold:IsShown())
      l, r = box(c.art)
      assert.is_true(near(r - l, 100 * math.abs(math.sin(1.5 * math.pi * 5 / 6)), 1e-6))
      at(1)
      l, r, b, tp = box(c.art)
      assert.is_true(near(r - l, 100) and near(tp - b, 100))
      assert.is_true(near(uLeft(c.art), (l - L) / 200, 1e-6))
      run:Unfold(0.89)
      assert.is_true(near(alpha(c.art), 1 - smoothstep(0.84, 0.94, 0.89)))
      run:Release()
    end)

    it("has every cell turned to the body's art, tiling it, by the time the panel shows", function()
      local run = sunfire:Begin(panelOn(), "Open")
      run:Unfold(0.64)
      local area = 0
      for _, c in ipairs(run.gild) do
        assert.is_false(c.gold:IsShown())
        local l, r, b, tp = box(c.art)
        area = area + (r - l) * (tp - b)
      end
      assert.is_true(near(area, 400 * 600, 1e-3), area)
      run:Release()
    end)

    it("orbits the mana crystals round the body's middle, inside it, larger at the front of the orbit", function()
      local run = sunfire:Begin(panelOn(), "Open")
      assert.are.equal(5, #run.crystals)
      run:Unfold(0.5)
      for _, c in ipairs(run.crystals) do
        local angle = 2 * math.pi * ((c.i - 1) / 5 + 0.5 * 0.5)
        local x, y = middle(c.texture)
        -- A crystal is twice as tall as wide: held in by its half height, 20.
        assert.is_true(near(x, CX + 130 * math.cos(angle), 1e-6) and near(y, CY + 100 * math.sin(angle), 1e-6))
        local l, r = box(c.texture)
        assert.is_true(near(r - l, 20 * (0.8 + 0.2 * math.sin(angle)), 1e-6))
      end
      run:Release()
    end)

    it("stays inside the body or its inner side's reach, moving smoothly, every quad the right way round, on either "
      .. "side and at a scale", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, s in ipairs({ 1, 0.5 }) do
          local run = sunfire:Begin(panelOn(side, s), "Open")
          for at = 0, OPEN_CLEAR, 0.005 do
            run:Unfold(at)
            inside(run, 600 * s, 400 * s, 60 * s, side, side .. " " .. s .. " " .. at)
          end
          smooth(run, 0, OPEN_CLEAR, 0.0005, 3, side .. " " .. s)
          run:Release()
        end
      end
    end)

    it("draws the mirror image on a panel on the left of the screen, its tiled art the right way round", function()
      for _, at in ipairs({ 0.1, 0.25, 0.39, 0.5, 0.6, 0.68, 0.9 }) do
        seeded()
        local right = sunfire:Begin(panelOn("RIGHT"), "Open")
        right:Unfold(at)
        seeded()
        local left = sunfire:Begin(panelOn("LEFT"), "Open")
        left:Unfold(at)
        assert.are.same(shapes(right), shapes(left, true), tostring(at))
        right:Release()
        left:Release()
      end
      local left = sunfire:Begin(panelOn("LEFT"), "Open")
      left:Unfold(0.7)
      -- The cell drawn leftmost on a mirrored panel is the outer column, its art from 0.
      assert.is_true(near(uLeft(left.gild[4].art), 0))
      left:Release()
    end)
  end)

  describe("burnt down in phoenix fire, its embers drawn up into a radiance", function()
    it("fades the panel over Vanish and hides it at Hide", function()
      local run = sunfire:Begin(panelOn(), "Close")
      assert.are.equal(1, run:Raise(0.1))
      assert.is_true(near(run:Raise(0.2), 1 - smoothstep(0.12, 0.28, 0.2)))
      assert.are.equal(0, run:Raise(0.3))
      run:Release()
    end)

    it("shows the body's art as columns over In, tiling it, their art where it lies", function()
      local run = sunfire:Begin(panelOn(), "Close")
      run:Raise(0.08)
      assert.are.equal(8, #run.columns)
      for k, c in ipairs(run.columns) do
        local l, r, b, tp = box(c.texture)
        assert.is_true(near(l, L + 50 * (k - 1)) and near(r, L + 50 * k) and near(b, B) and near(tp, T))
        assert.is_true(near(alpha(c.texture), smoothstep(0.04, 0.12, 0.08)))
        assert.is_true(near(uLeft(c.texture), (l - L) / 200))
      end
      run:Release()
    end)

    it("burns them down from the top, each column's front ragged by up to Ragged, even at the burn's ends", function()
      local run = sunfire:Begin(panelOn(), "Close")
      run:Raise(0.49)
      local e = smoothstep(0.28, 0.7, 0.49)
      local base = T - 600 * e
      local ragged = false
      for _, c in ipairs(run.columns) do
        local _, _, b, tp = box(c.texture)
        assert.is_true(near(b, B) and math.abs(tp - base) <= 20 + 1e-6, tp .. " " .. base)
        if math.abs(tp - base) > 1 then ragged = true end
        local _, _, eb, et = box(c.edge)
        assert.is_true(near(et, tp) and near(eb, tp - 8))
        local ev = { c.edge:GetTexCoord() }
        assert.is_true(near(math.max(ev[2], ev[4]), 1, 1e-6), "the edge's art whole down it (review 4)")
        local _, _, fb, ft = box(c.flame)
        assert.is_true(near(fb, tp) and near(ft, math.min(T, tp + 60)))
      end
      assert.is_true(ragged)
      run:Raise(0.7)
      for _, c in ipairs(run.columns) do
        assert.is_false(c.texture:IsShown())
      end
      run:Release()
    end)

    it("colours the flames along the burn to the last, their art drifting along the front", function()
      local run = sunfire:Begin(panelOn(), "Close")
      run:Raise(0.49)
      local f = run.columns[1].flame
      local p = (0.49 - 0.28) / 0.42
      assert.is_true(near(color(f)[1], 1 + (0.9 - 1) * p, 1e-6), color(f)[1])
      local u1 = math.min((f:GetTexCoord()))
      run:Raise(0.5)
      local u2 = math.min((f:GetTexCoord()))
      assert.is_true(near(math.abs(u2 - u1), 2 * 0.01, 1e-6), u2 - u1)
      run:Release()
    end)

    it("drifts the flames toward the inner side on either side of the screen (review 3)", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = sunfire:Begin(panelOn(side), "Close")
        run:Raise(0.49)
        local u1 = uLeft(run.columns[1].flame)
        run:Raise(0.5)
        local u2 = uLeft(run.columns[1].flame)
        -- The art's u grows rightward on screen on either side: drifting toward the inner side is +u on the backpack
        -- (inner side left) and -u on the bank (inner side right).
        assert.is_true(near(u2 - u1, side == "RIGHT" and 0.02 or -0.02, 1e-6), side .. " " .. (u2 - u1))
        run:Release()
      end
    end)

    it("swells one soft ignition over the body as the burn starts", function()
      local run = sunfire:Begin(panelOn(), "Close")
      run:Raise(0.365)
      local l, r, b, tp = box(run.ignite)
      assert.is_true(near(l, L) and near(r, R) and near(b, B) and near(tp, T))
      assert.is_true(near(alpha(run.ignite), math.sin(math.pi * 0.5) * GOLD[4], 1e-6))
      run:Raise(0.45)
      assert.is_false(run.ignite:IsShown())
      run:Release()
    end)

    it("draws each ember from where the front was as it was born to the radiance, swaying", function()
      local run = sunfire:Begin(panelOn(), "Close")
      assert.are.equal(20, #run.embers)
      local rx, ry = CX, T - 80
      for _, m in ipairs(run.embers) do
        assert.is_true(m.born >= 0.28 and m.born <= 0.7)
        assert.is_true(math.abs(m.tx - rx) <= 24 + 1e-6 and math.abs(m.ty - ry) <= 24 + 1e-6)
      end
      local m = run.embers[3]
      run:Raise(m.born + 0.0001)
      local x0, y0 = middle(m.texture)
      assert.is_true(math.abs(x0 - m.x0) < 1 and math.abs(y0 - m.y0) < 1)
      run:Raise(m.born + 0.3)
      local x1, y1 = middle(m.texture)
      -- Closing on its target (it may go down to it from near the top).
      assert.is_true((x1 - m.tx) ^ 2 + (y1 - m.ty) ^ 2 < (x0 - m.tx) ^ 2 + (y0 - m.ty) ^ 2)
      run:Raise(m.born + 0.6)
      assert.is_false(m.texture:IsShown())
      run:Release()
    end)

    it("lights the radiance at the body's top middle, inside it, over its Time", function()
      local run = sunfire:Begin(panelOn(), "Close")
      run:Raise(0.89)
      local l, r, b, tp = box(run.radiance)
      assert.is_true(near(l, CX - 80) and near(r, CX + 80) and near(tp, T) and near(b, T - 160))
      assert.is_true(near(alpha(run.radiance), math.sin(math.pi * 0.5), 1e-6))
      run:Raise(1.5)
      assert.is_false(run.radiance:IsShown())
      run:Release()
    end)

    it("burns every part at the panel's strength as it began", function()
      seeded()
      local full = sunfire:Begin(panelOn(), "Close")
      seeded()
      local half = sunfire:Begin(panelOn(nil, nil, 0.5), "Close")
      local seen = {}
      for at = 0.05, CLOSE_CLEAR, 0.01 do
        full:Raise(at)
        half:Raise(at)
        for k, t in ipairs(full.taken) do
          if t:IsShown() then
            seen[tostring(t:GetTexture())] = true
            assert.is_true(near(alpha(half.taken[k]), 0.5 * alpha(t), 1e-9), at .. " " .. tostring(t:GetTexture()))
          end
        end
      end
      for _, file in ipairs({ "body.png", "edge.png", "flame.png", "glow.png", "ember.png", "leaf.png" }) do
        assert.is_true(seen[file], file)
      end
      full:Release()
      half:Release()
    end)

    it("stays inside the body or its inner side's reach, moving smoothly, every quad the right way round", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, s in ipairs({ 1, 0.5 }) do
          local run = sunfire:Begin(panelOn(side, s), "Close")
          for at = 0, CLOSE_CLEAR, 0.01 do
            run:Raise(at)
            inside(run, 600 * s, 400 * s, 0, side, side .. " " .. s .. " " .. at)
          end
          smooth(run, 0, CLOSE_CLEAR, 0.0005, 3, side .. " " .. s)
          run:Release()
        end
      end
    end)

    it("draws the mirror image on a panel on the left of the screen, its tiled art the right way round", function()
      for _, at in ipairs({ 0.12, 0.35, 0.5, 0.65, 0.9, 1.2 }) do
        seeded()
        local right = sunfire:Begin(panelOn("RIGHT"), "Close")
        right:Raise(at)
        seeded()
        local left = sunfire:Begin(panelOn("LEFT"), "Close")
        left:Raise(at)
        assert.are.same(shapes(right), shapes(left, true), tostring(at))
        right:Release()
        left:Release()
      end
      local left = sunfire:Begin(panelOn("LEFT"), "Close")
      left:Raise(0.12)
      -- The column drawn leftmost on a mirrored panel is the outer one, its art from 0.
      assert.is_true(near(uLeft(left.columns[8].texture), 0))
      left:Release()
    end)

    it("tiles the gilded cells and the burning columns from where the panel's own fill starts (its FillRect: past a "
      .. "docked body's edge)", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local panel = panelOn(side)
          local fl, ft = side == "LEFT" and L - 37 or L - 3, T - 5
          panel.FillRect = function() return fl, ft, 400 + 40, 600 end
          local run = sunfire:Begin(panel, phase)
          local textures = {}
          if phase == "Open" then
            run:Unfold(0.64)
            for _, c in ipairs(run.gild) do table.insert(textures, c.art) end
          else
            run:Raise(0.08)
            for _, c in ipairs(run.columns) do table.insert(textures, c.texture) end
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
  end)

  describe("the shipped numbers", function()
    it("stay inside a small bag and two full ones and their reach, smoothly, both sides, both phases", function()
      local H = shipped()
      local reach = 0
      for _, M in ipairs({ H.Open.Phoenix, H.Close.Embers, H.Close.Leaf }) do
        reach = math.max(reach, M and M.Reach or 0)
      end
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 900, 458, 1 }, { 1000, 458, 1 } }) do
        local h, w, sc = size[1], size[2], size[3]
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, phase in ipairs({ "Open", "Close" }) do
            local run = sunfire:Begin({ side = side, BodyRect = function() return 1000, 900, h, w, sc end }, phase)
            local clear = sunfire:ClearTime(phase)
            -- Every half a millisecond (review 4: every hundredth hid nothing, but could).
            for at = 0, clear, 0.0005 do
              run:Draw(at)
              inside(run, h, w, sc * reach, side, w .. " " .. side .. " " .. phase .. " " .. at)
            end
            smooth(run, 0, clear, 0.0005, 3, w .. " " .. side .. " " .. phase)
            run:Release()
          end
        end
      end
    end)

    it("take odd numbers Check takes without error, smoothly, or leaving the body", function()
      local cases = {
        function(s) s.Open.Trace, s.Open.Crystals, s.Close.Ignite, s.Close.Radiance = nil, nil, nil, nil end,
        function(s)
          s.Open.Phoenix.Frames, s.Open.Phoenix.Rate, s.Close.Burn.Columns, s.Open.Crystals.Count = 1, 0, 1, 1
          s.Open.Phoenix.Trail, s.Open.Phoenix.Segments, s.Open.Trace.Spark, s.Open.Burst.Spin = nil, nil, nil, nil
          s.Open.Gild.Across, s.Open.Gild.Down, s.Open.Gild.Stagger = 1, 1, nil
        end,
        function(s)
          s.Open.Phoenix.Reach, s.Close.Embers.Reach, s.Close.Leaf.Reach, s.Close.Burn.Ragged = nil, nil, nil, nil
          s.Open.Phoenix.Turns, s.Close.Embers.Sway, s.Close.Leaf.Spin, s.Close.Burn.Edge = nil, nil, nil, nil
          s.reach = 0
        end,
        function(s) s.Close.Flames, s.Close.Embers, s.Close.Leaf, s.Open.Gild = nil, nil, nil, nil end,
        function(s)
          s.Open.Phoenix.Size, s.Close.Radiance.Size, s.Open.Crystals.Orbit, s.Open.Burst.Size = 900, 900, { 1, 1 }, 900
          s.Open.Phoenix.TrailWidth, s.Open.Phoenix.Turns = 900, 3
        end,
      }
      for n, change in ipairs(cases) do
        local s = copy(SUNFIRE)
        change(s)
        local reach = s.reach or 42
        s.reach = nil
        assert.are.same({}, sunfire:Check(s), n)
        theme(s)
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, phase in ipairs({ "Open", "Close" }) do
            local run = sunfire:Begin({ side = side, BodyRect = function() return 1000, 900, 210, 151.2, 0.7 end }, phase)
            for at = 0, sunfire:ClearTime(phase), 0.01 do
              run:Draw(at)
              inside(run, 210, 151.2, reach, side, n .. " " .. side .. " " .. phase .. " " .. at)
            end
            smooth(run, 0, sunfire:ClearTime(phase), 0.0005, 3, n .. " " .. side .. " " .. phase)
            run:Release()
          end
        end
      end
    end)
  end)

  describe("runs", function()
    it("lingers on the layer's driver until its last part has gone, then stops it", function()
      local run = sunfire:Begin(panelOn(), "Close")
      run:Linger(0.3)
      assert.is_true(sunfire.living[run] == true)
      for _ = 1, 170 do step(0.01) end
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)

    it("gives every texture back to the pool on Release, once", function()
      local run = sunfire:Begin(panelOn(), "Close")
      local n = #run.taken
      local before = #sunfire.pool
      run:Raise(0.6)
      run:Release()
      assert.are.equal(before + n, #sunfire.pool)
      run:Release()
      assert.are.equal(before + n, #sunfire.pool)
    end)

    it("gives back what it took when its Begin fails part way", function()
      local s = copy(SUNFIRE)
      s.Close.Leaf.Colors = { "NoSuchColor" }
      theme(s)
      local function out()
        local pooled, n = {}, 0
        for _, t in ipairs(sunfire.pool) do pooled[t] = true end
        for _, r in ipairs({ sunfire:Layer():GetRegions() }) do
          if not pooled[r] then n = n + 1 end
        end
        return n
      end
      local before = out()
      assert.is_false(pcall(sunfire.Begin, sunfire, panelOn(), "Close"))
      assert.are.equal(before, out())
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = sunfire:Begin(panel, "Close")
      run:Linger(0.3)
      local other = sunfire:Begin(panelOn(), "Close")
      other:Linger(0.3)
      sunfire:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(sunfire.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      sunfire.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = sunfire:Begin(panelOn(), "Close")
      local good = sunfire:Begin(panelOn(), "Close")
      bad:Linger(0.3)
      good:Linger(0.3)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(sunfire.living[good] == true)
      sunfire.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = sunfire:Begin(panelOn(), "Close")
      run:Linger(0.3)
      sunfire:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)
end)
