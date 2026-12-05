-- hex_spec.lua -- ns.Hex (themes/next/Hex.lua): a Next theme's panel opening as a carved voodoo mask swells in out of
-- smoke, cackles and spits the bag out of its mouth in green smoke, and closing as hex glyphs whirl in, the bag wobbles
-- and squashes into a burst of green smoke and becomes a frog that sits, blinks and hops away out into the world
-- (Panel.Hex; the Races - Troll theme).
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Hex.lua"))("BetterBags-Themes", ns)
local hex = ns.Hex

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

-- The test hex: a Margin of 100, roomy enough that nothing is held in but where a test says so; the body's art tiled
-- every 200 (not the shipped 256) so a test of where the art lies sees the tile.
local HEX = {
  Open = {
    Reveal = { 0.7, 0.88 },
    Away = { 0.88, 1.0 },
    Margin = 100,
    Mask = { Texture = "Mask", Jaw = "Jaw", Eyes = "Eyes", Color = "White", EyeColor = "Mojo", Size = 150,
      MaxShare = 0.6, In = { 0, 0.12 }, Out = { 0.62, 0.8 } },
    Cackle = { Time = { 0.12, 0.45 }, Chomps = 4, Open = 0.18, Shake = 4, Tilt = 6 },
    Spit = { Texture = "Body", Color = "White", Tile = 200, Time = { 0.45, 0.68 }, Overshoot = 0.05, Open = 0.3 },
    Smoke = { Texture = "Smoke", Colors = { "Mojo", "White" }, Alpha = 0.6, Count = 20, Size = { 40, 80 },
      Life = { 0.5, 0.8 }, Rise = 60, Drift = 50, Growth = 1.7 },
    Sparks = { Texture = "Spark", Colors = { "Mojo" }, BlendMode = "ADD", Count = 10, Size = { 8, 14 }, Life = 0.45,
      Speed = { 200, 360 } },
  },
  Close = {
    Hide = 0.2,
    Vanish = { 0.12, 0.18 },
    Margin = 100,
    Body = { Texture = "Body", Color = "White", Tile = 200, In = { 0, 0.12 } },
    Hex = { Texture = "Glyph", Frames = 4, Colors = { "Mojo", "Voodoo" }, Alpha = 0.9, BlendMode = "ADD", Count = 8,
      Size = { 18, 30 }, Time = { 0.04, 0.42 }, Spin = 360, Radius = 1.2 },
    Morph = { Time = { 0.3, 0.9 }, Squash = 0.5, Wobble = 8, Color = "Mojo", To = 0.5 },
    Frog = { Texture = "Frog", Frames = 4, Color = "White", Size = 56, MaxShare = 0.35, Hops = 3, Height = 0.25,
      Time = { 0.9, 1.8 }, Blink = 0.12 },
    Smoke = { Texture = "Smoke", Colors = { "Mojo" }, Alpha = 0.6, Count = 18, Size = { 50, 100 }, Life = { 0.5, 0.7 },
      Rise = 40, Drift = 50, Growth = 1.6 },
  },
}

-- The shipped numbers: the Races - Troll theme's own Panel.Hex (themes/next/Troll.lua), with its palette, art and fill.
local TROLL
assert(loadfile(THEMES .. "themes/next/Troll.lua"))("BetterBags-Themes",
  { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\", RegisterNextTheme = function(t) TROLL = t end })
local SHIPPED = TROLL.Panel.Hex

-- The body: left 1000, top 900, 400 x 600 (to 300), its middle 1200, 600.
local L, T, B, R, CX, CY = 1000, 900, 300, 1400, 1200, 600
local WHITE, MOJO, VOODOO = { 1, 1, 1, 1 }, { 0.45, 0.95, 0.40, 1 }, { 0.52, 0.28, 0.66, 1 }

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

-- A texture's strength: its vertex color's alpha, or the larger of its gradient's two.
local function alpha(t)
  local g = t._gradient
  if g ~= nil then
    return math.max(g.min.a, g.max.a)
  end
  return (select(4, t:GetVertexColor()))
end

-- A texture's strength at each tenth of the way across it (a gradient's lerped from its left to its right end, else its
-- one strength everywhere).
local function across(t)
  local g, out = t._gradient, {}
  for i = 0, 10 do
    out[i + 1] = g ~= nil and g.min.a + (g.max.a - g.min.a) * i / 10 or (select(4, t:GetVertexColor()))
  end
  return out
end

-- The alpha at a corner (1 UL, 2 LL, 3 UR, 4 LR): HORIZONTAL, the first color on UL and LL.
local function cornerAlpha(t, k)
  local g = t._gradient
  if g ~= nil then
    return k <= 2 and g.min.a or g.max.a
  end
  return (select(4, t:GetVertexColor()))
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

-- The corner of a quad nearest a point, its texture coordinates and how far it is.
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

-- The least u of a quad's texture coordinates (which frame of a sheet it shows).
local function leastU(t)
  local uv = { t:GetTexCoord() }
  return math.min(uv[1], uv[3], uv[5], uv[7]), math.max(uv[1], uv[3], uv[5], uv[7])
end

describe("ns.Hex", function()
  local savedRandom

  local function theme(spec, palette)
    UseNextTheme({
      Palette = palette or { White = WHITE, Mojo = MOJO, Voodoo = VOODOO },
      Textures = { Mask = "mask.png", Jaw = "jaw.png", Eyes = "eyes.png", Body = "body.png", Smoke = "smoke.png",
        Spark = "spark.png", Glyph = "glyph.png", Frog = "frog.png" },
      Panel = { Hex = spec },
    })
  end

  local function panelOn(side, scale, strength, h, w)
    local s = scale or 1
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, h or 600 * s, w or 400 * s, s end,
      frame = strength and { GetAlpha = function() return strength end } or nil }
  end

  local function driver()
    return hex:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded(start)
    local seed = start or 11
    hex.Random = function()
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

  -- Every corner of every shown quad inside the body (h x w from 1000, 900) grown by margin; every quad wound both
  -- ways alike and finite.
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
  -- 0.06, or a quad more than a unit across showing or hiding at more than 0.06 of strength.
  local function smooth(run, t0, t1, dt, most, what)
    local was = {}
    local worst, worstA = 0, 0
    local function size(t)
      local l, r, b, tp = box(t)
      return math.min(r - l, tp - b)
    end
    for at = t0, t1, dt do
      run:Draw(at)
      for _, t in ipairs(run.taken) do
        local w = was[t]
        if t:IsShown() then
          local tex = tostring(t:GetTexture())
          assert.is_true(finiteQuad(t), what .. " " .. tex .. " not finite at " .. at)
          local x, y = middle(t)
          local a = alpha(t)
          if w then
            local d = math.sqrt((x - w[1]) ^ 2 + (y - w[2]) ^ 2)
            worst, worstA = math.max(worst, d), math.max(worstA, math.abs(a - w[3]))
            assert.is_true(d <= most, string.format("%s %s at %.4f moved %.2f", what, tex, at, d))
            assert.is_true(math.abs(a - w[3]) <= 0.06,
              string.format("%s %s at %.4f strength %.3f to %.3f", what, tex, at, w[3], a))
          else
            assert.is_true(a <= 0.06 or size(t) < 1,
              string.format("%s %s at %.4f showed at %.3f, %.2f across", what, tex, at, a, size(t)))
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
    return worst, worstA
  end

  local function strongest(run, list, t0, t1, dt)
    local most = {}
    for at = t0, t1, dt do
      run:Draw(at)
      for i, p in ipairs(list) do
        local t = p.texture or p
        most[i] = math.max(most[i] or 0, t:IsShown() and alpha(t) or 0)
      end
    end
    return most
  end

  local function shippedTheme(spec)
    UseNextTheme({ Palette = TROLL.Palette, Textures = TROLL.Textures, Panel = { Hex = spec } })
  end

  local function shipped()
    shippedTheme(copy(SHIPPED))
    return copy(SHIPPED)
  end

  local function bodyOn(side, h, w, sc)
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, h, w, sc or 1 end }
  end

  before_each(function()
    savedRandom = hex.Random
    seeded()
    hex:Init()
    theme(copy(HEX))
  end)

  after_each(function()
    hex:Init()
    hex.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Hex.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Hex)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive, after those loaded before it", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Hex.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Hex }, with.PanelEngines)
    end)

    it("keeps the family's contract", function()
      assert.are.equal(0.95, hex.BUDGET)
      assert.are.equal(0.03, hex.MIN_SPAN)
      for _, name in ipairs({ "Init", "Random", "Spec", "Opens", "Closes", "OpenLock", "OpenTime", "CloseTime",
        "ClearTime", "Layer", "Begin", "ReleasePanel", "Step", "Check" }) do
        assert.are.equal("function", type(hex[name]), name)
      end
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = hex:Begin(panelOn(), phase)
        for _, name in ipairs({ "Draw", "Unfold", "Raise", "Linger", "Release" }) do
          assert.are.equal("function", type(run[name]), name)
        end
        assert.are.equal("table", type(run.taken))
        run:Release()
      end
    end)
  end)

  describe("Check", function()
    it("finds nothing wrong with a whole hex, or the shipped numbers", function()
      assert.are.same({}, hex:Check(copy(HEX)))
      assert.are.same({}, hex:Check(copy(SHIPPED), TROLL))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(HEX)
      s.Open.Mask.Colour = "White"
      s.Close.Frog.Speed = 3
      s.Close.Smoke = 4
      s.Open.Sparks = "yes"
      local problems = hex:Check(s)
      assert.is_true(has(problems, "Panel.Hex.Open.Mask.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Hex.Close.Frog.Speed: no such part"))
      assert.is_true(has(problems, "Panel.Hex.Close.Smoke: a table"))
      assert.is_true(has(problems, "Panel.Hex.Open.Sparks: a table"))
      assert.are.same({ "Panel.Hex: a table" }, hex:Check(4))
      s = copy(HEX)
      s.Middle = {}
      assert.is_true(has(hex:Check(s), "Panel.Hex.Middle: no such part"))
    end)

    it("needs a Reveal inside the bank's second, a Hide, and the panel faded out by it", function()
      local s = copy(HEX)
      s.Open.Reveal = { 0.7, 1.2 }
      s.Close.Hide = nil
      local problems = hex:Check(s)
      assert.is_true(has(problems, "Panel.Hex.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Hex.Close.Hide: more than nothing"))
      s = copy(HEX)
      s.Close.Vanish = { 0.1, 0.5 }
      assert.is_true(has(hex:Check(s), "Panel.Hex.Close.Vanish: ends by Hide"))
      s = copy(HEX)
      s.Open.Reveal = nil
      assert.is_true(has(hex:Check(s), "Panel.Hex.Open.Reveal: two numbers from 0, the first earlier"))
    end)

    it("orders the open: the spit after the mask is in, the cackle between, the bag at rest by Reveal, Away after",
      function()
      local s = copy(HEX)
      s.Open.Spit.Time = { 0.1, 0.5 }
      local problems = hex:Check(s)
      assert.is_true(has(problems, "Panel.Hex.Open.Spit.Time: from the mask's In end"))
      s = copy(HEX)
      s.Open.Cackle.Time = { 0.1, 0.5 }
      assert.is_true(has(hex:Check(s), "Panel.Hex.Open.Cackle.Time: done by the spit's start"))
      s.Open.Mask.In = { 0.2, 0.3 }
      s.Open.Cackle.Time = { 0.1, 0.4 }
      assert.is_true(has(hex:Check(s), "Panel.Hex.Open.Cackle.Time: from the mask's In start"))
      s = copy(HEX)
      s.Open.Spit.Time = { 0.4, 0.75 }
      assert.is_true(has(hex:Check(s), "Panel.Hex.Open.Spit.Time: at rest by Reveal's start"))
      s = copy(HEX)
      s.Open.Mask.Out = { 0.3, 0.8 }
      assert.is_true(has(hex:Check(s), "Panel.Hex.Open.Mask.Out: from the spit's start"))
      s = copy(HEX)
      s.Open.Away = { 0.8, 0.95 }
      assert.is_true(has(hex:Check(s), "Panel.Hex.Open.Away: from no earlier than Reveal's end"))
      s.Open.Away = nil
      assert.is_true(has(hex:Check(s), "Panel.Hex.Open.Away: two numbers from 0, the first earlier"))
      s = copy(HEX)
      s.Open.Mask.In = { 0, 0.02 }
      s.Open.Away = { 0.88, 0.9 }
      problems = hex:Check(s)
      assert.is_true(has(problems, "Panel.Hex.Open.Mask.In: at least 0.03 long"))
      assert.is_true(has(problems, "Panel.Hex.Open.Away: at least " .. hex.FADE_TIME .. " long"))
    end)

    it("needs a cackle long enough for its chomps, each at least two of MIN_SPAN", function()
      local s = copy(HEX)
      s.Open.Cackle.Chomps = 6
      s.Open.Cackle.Time = { 0.1, 0.4 }
      local least = 6 * 2 * hex.MIN_SPAN / hex.CHOMP_LEAST
      assert.is_true(least > 0.3)
      assert.is_true(has(hex:Check(s), "Panel.Hex.Open.Cackle.Time: at least"))
      s.Open.Cackle.Chomps = 4
      s.Open.Cackle.Time = { 0.12, 0.45 }
      assert.are.same({}, hex:Check(s))
    end)

    it("orders the close: the body up by Vanish, the hex before and into the morph, the morph after Vanish, the frog "
      .. "after the morph's middle", function()
      local s = copy(HEX)
      s.Close.Body.In = { 0, 0.15 }
      assert.is_true(has(hex:Check(s), "Panel.Hex.Close.Body.In: up by Vanish's start"))
      -- Over FADE_TIME at least: the panel's items and title go under it, and they went in a frame (review 2).
      s.Close.Body.In, s.Close.Vanish = { 0, 0.06 }, { 0.06, 0.18 }
      assert.is_true(has(hex:Check(s), "Panel.Hex.Close.Body.In: at least " .. hex.FADE_TIME .. " long"))
      s = copy(HEX)
      s.Close.Hex.Time = { 0.35, 0.6 }
      assert.is_true(has(hex:Check(s), "Panel.Hex.Close.Hex.Time: from before the morph"))
      s.Close.Hex.Time = { 0.04, 0.25 }
      assert.is_true(has(hex:Check(s), "Panel.Hex.Close.Hex.Time: into the morph"))
      s = copy(HEX)
      s.Close.Morph.Time = { 0.08, 0.9 }
      s.Close.Hex.Time = { 0.04, 0.3 }
      assert.is_true(has(hex:Check(s), "Panel.Hex.Close.Morph.Time: from Vanish's end"))
      s = copy(HEX)
      s.Close.Frog.Time = { 0.5, 1.6 }
      assert.is_true(has(hex:Check(s), "Panel.Hex.Close.Frog.Time: from the morph's middle"))
      s = copy(HEX)
      s.Close.Frog.Hops = 6
      s.Close.Frog.Time = { 0.9, 1.2 }
      assert.is_true(has(hex:Check(s), "Panel.Hex.Close.Frog.Time: at least"))
    end)

    it("needs what a run needs of each part, and art for every part it draws", function()
      local s = copy(HEX)
      s.Open.Mask.Jaw, s.Open.Mask.Size = nil, nil
      s.Open.Cackle.Chomps = nil
      s.Open.Spit.Time = nil
      s.Open.Smoke.Life = nil
      s.Open.Sparks.Speed = nil
      s.Close.Body.In = nil
      s.Close.Hex.Count = nil
      s.Close.Morph.Time = nil
      s.Close.Frog.Hops = nil
      s.Close.Smoke.Size = nil
      local problems = hex:Check(s)
      for _, want in ipairs({ "Open.Mask.Jaw: a texture", "Open.Mask.Size: more than nothing",
        "Open.Cackle.Chomps: a whole number more than nothing", "Open.Spit.Time: two numbers from 0",
        "Open.Smoke.Life: more than nothing", "Open.Sparks.Speed: two numbers more than nothing",
        "Close.Body.In: two numbers from 0", "Close.Hex.Count: a whole number from 0",
        "Close.Morph.Time: two numbers from 0", "Close.Frog.Hops: a whole number more than nothing",
        "Close.Smoke.Size: two numbers more than nothing" }) do
        assert.is_true(has(problems, "Panel.Hex." .. want), want)
      end
      s = copy(HEX)
      for _, P in ipairs({ s.Open.Mask, s.Open.Spit, s.Open.Smoke, s.Open.Sparks, s.Close.Body, s.Close.Hex,
        s.Close.Frog, s.Close.Smoke }) do
        P.Texture = nil
      end
      s.Open.Mask.Eyes = nil
      problems = hex:Check(s)
      for _, path in ipairs({ "Open.Mask", "Open.Spit", "Open.Smoke", "Open.Sparks", "Close.Body", "Close.Hex",
        "Close.Frog", "Close.Smoke" }) do
        assert.is_true(has(problems, "Panel.Hex." .. path .. ".Texture: a texture"), path)
      end
      assert.is_true(has(problems, "Panel.Hex.Open.Mask.Eyes: a texture"))
    end)

    it("refuses what the runtime cannot run: counts, shares, sizes, frames and hops out of range", function()
      local s = copy(HEX)
      s.Open.Smoke.Count = 2.5
      s.Open.Sparks.Count = -1
      s.Open.Mask.MaxShare = 0
      s.Open.Mask.Mouth = 1.2
      s.Open.Cackle.Chomps = 0
      s.Open.Cackle.Open = 1
      s.Open.Cackle.Shake = -1
      s.Open.Spit.Overshoot = 1
      s.Close.Hex.Frames = 0
      s.Close.Hex.Size = { 30, 18 }
      s.Close.Hex.Radius = 0
      s.Close.Morph.Squash = 1
      s.Close.Morph.Wobble = -2
      s.Close.Morph.To = 1.5
      s.Close.Frog.Height = 0
      s.Close.Frog.MaxShare = 1.5
      s.Close.Frog.Frames = 2.5
      s.Close.Smoke.Life = { 0.7, 0.5 }
      local problems = hex:Check(s)
      for _, want in ipairs({ "Open.Smoke.Count: a whole number from 0", "Open.Sparks.Count: a whole number from 0",
        "Open.Mask.MaxShare: a share more than nothing, at most 1", "Open.Mask.Mouth: a share from 0 to 1",
        "Open.Cackle.Chomps: a whole number more than nothing", "Open.Cackle.Open: a share from 0, below 1",
        "Open.Cackle.Shake: no less than nothing", "Open.Spit.Overshoot: a share from 0, below 1",
        "Close.Hex.Frames: a whole number more than nothing", "Close.Hex.Size: two numbers more than nothing",
        "Close.Hex.Radius: more than nothing", "Close.Morph.Squash: a share from 0, below 1",
        "Close.Morph.Wobble: no less than nothing", "Close.Morph.To: a share from 0 to 1",
        "Close.Frog.Height: a share more than nothing, at most 1",
        "Close.Frog.MaxShare: a share more than nothing, at most 1",
        "Close.Frog.Frames: a whole number more than nothing", "Close.Smoke.Life: more than nothing" }) do
        assert.is_true(has(problems, "Panel.Hex." .. want), want)
      end
    end)

    it("names a mask's EyeColor, Jaw or Eyes its theme does not have, as BetterBags names what it walks (review 3)",
      function()
      local s = copy(HEX)
      s.Open.Mask.EyeColor, s.Open.Mask.Jaw, s.Open.Mask.Eyes = "Nope", "NoJaw", "NoEyes"
      local problems = hex:Check(s)
      assert.is_true(has(problems, "Panel.Hex.Open.Mask.EyeColor: no color named Nope"))
      assert.is_true(has(problems, "Panel.Hex.Open.Mask.Jaw: no texture named NoJaw"))
      assert.is_true(has(problems, "Panel.Hex.Open.Mask.Eyes: no texture named NoEyes"))
      -- A file by path or ID, and a color given outright, are what they are.
      s.Open.Mask.EyeColor, s.Open.Mask.Jaw, s.Open.Mask.Eyes = { 1, 0, 0, 1 }, "Interface\\jaw.png", 12345
      assert.are.same({}, hex:Check(s))
      -- Against a theme given (its Palette and Textures), else the one in use.
      assert.are.same({}, hex:Check(copy(SHIPPED), TROLL))
      assert.is_true(has(hex:Check(copy(SHIPPED)), "Panel.Hex.Open.Mask.Jaw: no texture named TrollJaw"))
      -- What Check refuses, Begin cannot draw.
      s = copy(HEX)
      s.Open.Mask.EyeColor = "Nope"
      theme(s)
      assert.is_false(pcall(hex.Begin, hex, panelOn(), "Open"))
    end)

    it("caps what a run makes: smoke, sparks, glyphs and hops", function()
      local s = copy(HEX)
      s.Open.Smoke.Count = hex.MAX_SMOKE + 1
      s.Open.Sparks.Count = hex.MAX_SPARKS + 1
      s.Close.Hex.Count = hex.MAX_GLYPHS + 1
      s.Close.Smoke.Count = hex.MAX_SMOKE + 1
      s.Close.Frog.Hops = hex.MAX_HOPS + 1
      s.Close.Frog.Time = { 0.9, 9 }
      local problems = hex:Check(s)
      for _, want in ipairs({ "Open.Smoke.Count: at most " .. hex.MAX_SMOKE,
        "Open.Sparks.Count: at most " .. hex.MAX_SPARKS, "Close.Hex.Count: at most " .. hex.MAX_GLYPHS,
        "Close.Smoke.Count: at most " .. hex.MAX_SMOKE, "Close.Frog.Hops: at most " .. hex.MAX_HOPS }) do
        assert.is_true(has(problems, "Panel.Hex." .. want), want)
      end
    end)

    it("needs the part each part belongs to", function()
      local s = copy(HEX)
      s.Open.Mask = nil
      s.Close.Morph = nil
      local problems = hex:Check(s)
      assert.is_true(has(problems, "Panel.Hex.Open.Cackle: needs Mask"))
      assert.is_true(has(problems, "Panel.Hex.Open.Spit: needs Mask"))
      assert.is_true(has(problems, "Panel.Hex.Open.Smoke: needs Mask"))
      assert.is_true(has(problems, "Panel.Hex.Close.Body: needs Morph"))
      assert.is_true(has(problems, "Panel.Hex.Close.Frog: needs Morph"))
      assert.is_true(has(problems, "Panel.Hex.Close.Smoke: needs Morph"))
      s = copy(HEX)
      s.Open.Spit = nil
      s.Close.Body = nil
      problems = hex:Check(s)
      assert.is_true(has(problems, "Panel.Hex.Open.Sparks: needs Spit"))
      assert.is_true(has(problems, "Panel.Hex.Close.Hex: needs Body"))
      assert.is_true(has(problems, "Panel.Hex.Close.Morph: needs Body"))
    end)

    it("needs every window and life long enough, and numbers that are finite", function()
      local s = copy(HEX)
      s.Open.Mask.Out = { 0.62, 0.64 }
      s.Open.Spit.Time = { 0.4, 0.42 }
      s.Open.Smoke.Life = 0.02
      s.Open.Sparks.Life = 0.02
      s.Close.Hex.Time = { 0.04, 0.06 }
      s.Close.Frog.Blink = 0.01
      local problems = hex:Check(s)
      for _, want in ipairs({ "Open.Mask.Out: at least 0.03 long", "Open.Spit.Time: at least 0.03 long",
        "Open.Smoke.Life: at least 0.03 long", "Open.Sparks.Life: at least 0.03 long",
        "Close.Hex.Time: at least 0.03 long", "Close.Frog.Blink: at least 0.03 long" }) do
        assert.is_true(has(problems, "Panel.Hex." .. want), want)
      end
      s = copy(HEX)
      s.Open.Cackle.Tilt = math.huge
      s.Open.Smoke.Rise = 0 / 0
      s.Close.Hex.Time = { 0.04, math.huge }
      s.Close.Frog.Size = math.huge
      problems = hex:Check(s)
      for _, path in ipairs({ "Open.Cackle.Tilt", "Open.Smoke.Rise", "Close.Hex.Time", "Close.Frog.Size" }) do
        assert.is_true(has(problems, "Panel.Hex." .. path), path)
      end
    end)

    it("takes counts of nothing, and a hex with only the parts it has", function()
      local s = copy(HEX)
      s.Open.Smoke.Count, s.Open.Sparks.Count, s.Close.Hex.Count, s.Close.Smoke.Count = 0, 0, 0, 0
      s.Open.Cackle.Shake, s.Open.Cackle.Tilt, s.Open.Spit.Overshoot, s.Close.Morph.Wobble = 0, 0, 0, 0
      s.Close.Morph.Squash, s.Close.Frog.Blink = 0, 0
      assert.are.same({}, hex:Check(s))
      assert.are.same({}, hex:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3, Vanish = { 0, 0.3 } } }))
      s = copy(HEX)
      s.Open.Cackle, s.Open.Spit, s.Open.Smoke, s.Open.Sparks = nil, nil, nil, nil
      s.Close.Hex, s.Close.Frog, s.Close.Smoke = nil, nil, nil
      assert.are.same({}, hex:Check(s))
    end)

    it("names in its shipped numbers only palette colors and textures there are, the art design.md names", function()
      local default = FreshNextThemes():Resolve("Default")
      FreshNextThemes()
      local NAMES = { Palette = setmetatable(copy(TROLL.Palette), { __index = default.Palette }),
        Textures = setmetatable(copy(TROLL.Textures), { __index = default.Textures }) }
      local O, C = SHIPPED.Open, SHIPPED.Close
      for _, M in ipairs({ O.Smoke, O.Sparks, C.Hex, C.Smoke }) do
        for _, n in ipairs(M.Colors) do assert.is_not_nil(NAMES.Palette[n], n) end
      end
      for _, M in ipairs({ O.Mask, O.Spit, O.Smoke, O.Sparks, C.Body, C.Hex, C.Frog, C.Smoke }) do
        assert.is_not_nil(NAMES.Textures[M.Texture], M.Texture)
        if M.Color then assert.is_not_nil(NAMES.Palette[M.Color], M.Color) end
      end
      assert.is_not_nil(NAMES.Textures[O.Mask.Jaw])
      assert.is_not_nil(NAMES.Textures[O.Mask.Eyes])
      assert.is_not_nil(NAMES.Palette[O.Mask.EyeColor])
      assert.is_not_nil(NAMES.Palette[C.Morph.Color])
      for _, name in ipairs({ "TrollMask", "TrollJaw", "TrollMaskEyes", "TrollSmoke", "TrollSpark", "TrollHexGlyph",
        "TrollFrog", "TrollBody" }) do
        assert.is_not_nil(NAMES.Textures[name], name)
      end
    end)

    it("lists in its key tables every key the test hex gives, and every key design.md names", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      local O, C = HEX.Open, HEX.Close
      each(HEX, hex.KEYS, "Hex")
      each(O, hex.OPEN_KEYS, "Open")
      each(O.Mask, hex.MASK_KEYS, "Mask")
      each(O.Cackle, hex.CACKLE_KEYS, "Cackle")
      each(O.Spit, hex.SPIT_KEYS, "Spit")
      each(O.Smoke, hex.SMOKE_KEYS, "Open.Smoke")
      each(O.Sparks, hex.SPARKS_KEYS, "Sparks")
      each(C, hex.CLOSE_KEYS, "Close")
      each(C.Body, hex.BODY_KEYS, "Body")
      each(C.Hex, hex.GLYPH_KEYS, "Close.Hex")
      each(C.Morph, hex.MORPH_KEYS, "Morph")
      each(C.Frog, hex.FROG_KEYS, "Frog")
      each(C.Smoke, hex.SMOKE_KEYS, "Close.Smoke")
      local named = {
        { hex.OPEN_KEYS, { "Reveal", "Away", "Margin", "Mask", "Cackle", "Spit", "Smoke", "Sparks" } },
        { hex.MASK_KEYS, { "Texture", "Jaw", "Eyes", "Color", "Size", "In", "Out" } },
        { hex.CACKLE_KEYS, { "Time", "Chomps", "Open", "Shake", "Tilt" } },
        { hex.SPIT_KEYS, { "Time", "Overshoot" } },
        { hex.SMOKE_KEYS, { "Texture", "Colors", "Alpha", "BlendMode", "Count", "Size", "Life", "Rise", "Drift",
          "Growth" } },
        { hex.SPARKS_KEYS, { "Texture", "Colors", "Count", "Size", "Life", "Speed" } },
        { hex.CLOSE_KEYS, { "Hide", "Vanish", "Margin", "Body", "Hex", "Morph", "Frog", "Smoke" } },
        { hex.BODY_KEYS, { "Texture", "Tile", "In" } },
        { hex.GLYPH_KEYS, { "Texture", "Frames", "Colors", "Count", "Size", "Time", "Spin", "Radius" } },
        { hex.MORPH_KEYS, { "Time", "Squash", "Wobble", "To" } },
        { hex.FROG_KEYS, { "Texture", "Frames", "Size", "Hops", "Height", "Time", "Blink" } },
      }
      for _, n in ipairs(named) do
        for _, k in ipairs(n[2]) do assert.is_true(n[1][k] == true, k) end
      end
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(hex:Spec())
      assert.is_false(hex:Opens())
      assert.is_false(hex:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.is_true(hex:Opens() and hex:Closes())
      assert.are.equal(0.88, hex:OpenTime())
      assert.are.equal(0.88, hex:OpenLock())
      assert.are.equal(0.2, hex:CloseTime())
    end)

    it("knows when the open's last part has gone, and a run's own covers its smoke and sparks", function()
      -- The last puff born by the spit's end, living up to 0.8.
      assert.is_true(near(hex:ClearTime("Open"), 0.68 + 0.8), hex:ClearTime("Open"))
      local s = copy(HEX)
      s.Open.Smoke, s.Open.Sparks = nil, nil
      theme(s)
      -- Away's end.
      assert.is_true(near(hex:ClearTime("Open"), 1.0), hex:ClearTime("Open"))
      s.Open = { Reveal = { 0.2, 0.5 } }
      theme(s)
      assert.is_true(near(hex:ClearTime("Open"), 0.5), hex:ClearTime("Open"))
      theme(copy(HEX))
      local run = hex:Begin(panelOn(), "Open")
      local last = 0
      for _, p in ipairs(run.puffs) do last = math.max(last, p.born + p.life) end
      for _, p in ipairs(run.sparks) do last = math.max(last, p.born + p.life) end
      assert.is_true(run.clear >= last - 1e-9 and run.clear <= hex:ClearTime("Open") + 1e-9)
      run:Release()
    end)

    it("knows the close's least clear time from its numbers; a run's own covers its frog's hops and smoke", function()
      -- The frog's end and the last landing puff's life.
      assert.is_true(near(hex:ClearTime("Close"), 1.8 + 0.7), hex:ClearTime("Close"))
      local s = copy(HEX)
      s.Close.Smoke = nil
      theme(s)
      assert.is_true(near(hex:ClearTime("Close"), 1.8), hex:ClearTime("Close"))
      s.Close = { Hide = 0.3, Vanish = { 0, 0.3 } }
      theme(s)
      assert.is_true(near(hex:ClearTime("Close"), 0.3), hex:ClearTime("Close"))
      theme(copy(HEX))
      for _, size in ipairs({ { 600, 400, 1 }, { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        local run = hex:Begin(panelOn(nil, size[3], nil, size[1], size[2]), "Close")
        local last = 0
        for _, h in ipairs(run.hops) do last = math.max(last, h.t1) end
        for _, p in ipairs(run.puffs) do last = math.max(last, p.born + p.life) end
        assert.is_true(run.clear >= last - 1e-9 and run.clear >= hex:ClearTime("Close") - 1e-9)
        run:Draw(run.clear)
        for _, t in ipairs(run.taken) do
          assert.is_false(t:IsShown() and alpha(t) > 1e-6, tostring(t:GetTexture()))
        end
        run:Release()
      end
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels and Stampede's, taking no mouse", function()
      local layer = hex:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(47, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = hex:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(hex:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("a voodoo mask cackling and spitting the bag out", function()
    it("shows the panel over its Reveal, none before", function()
      local run = hex:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.5))
      assert.is_true(near(run:Unfold(0.79), smoothstep(0.7, 0.88, 0.79)))
      assert.are.equal(1, run:Unfold(0.88))
      run:Release()
    end)

    it("swells the mask in over the body's middle out of smoke, its eyes lighting after its face", function()
      local run = hex:Begin(panelOn(), "Open")
      run:Draw(0)
      assert.is_false(run.mask.face:IsShown() and alpha(run.mask.face) > 0)
      local m0 = run:maskAt(0.015)
      local m1 = run:maskAt(0.12)
      assert.is_true(m0.scale < 0.8 and near(m1.scale, 1, 1e-6), m0.scale .. " " .. m1.scale)
      assert.is_true(m0.alpha > 0 and m0.alpha < 0.5 and near(m1.alpha, 1))
      assert.is_true(m0.eyes < m0.alpha and m1.eyes > m0.eyes, m0.eyes)
      -- Lit whole FADE_TIME from half way through In (the cackle's flare aside).
      assert.is_true(near(run:eyesAt(0.06 + hex.FADE_TIME), 1) and near(run:eyesAt(0.06), 0))
      -- Over the body's middle.
      assert.is_true(near(m1.x, CX, 1e-6) and near(m1.y, CY, 1e-6), m1.x .. " " .. m1.y)
      run:Draw(0.12)
      local x = middle(run.mask.face)
      assert.is_true(near(x, CX, 0.5), x)
      assert.is_true(near(alpha(run.mask.face), 1) and alpha(run.mask.eyes) > 0.4)
      assert.are.equal("ADD", run.mask.eyes:GetBlendMode())
      -- Smoke puffs round it as it comes in.
      local early = 0
      for _, p in ipairs(run.puffs) do
        if p.born < 0.12 then early = early + 1 end
      end
      assert.is_true(early >= 2, early)
      run:Release()
    end)

    it("sizes the mask by Size, at most MaxShare of a small bag's least side", function()
      local run = hex:Begin(panelOn(), "Open")
      assert.is_true(near(run.ms, 150))
      run:Release()
      run = hex:Begin(panelOn(nil, 0.7, nil, 210, 151.2), "Open")
      assert.is_true(near(run.ms, 0.6 * 151.2), run.ms)
      run:Release()
    end)

    it("cackles: the jaw drops and snaps shut Chomps times, quick and uneven", function()
      local run = hex:Begin(panelOn(), "Open")
      assert.are.equal(4, #run.chomps)
      local spans = {}
      for i, c in ipairs(run.chomps) do
        spans[i] = c.b - c.a
        assert.is_true(spans[i] >= hex.CHOMP_LEAST * 0.33 / 4 - 1e-9)
        assert.is_true(near(run:jawAt(c.a), 0, 1e-6) and near(run:jawAt(c.b), 0, 1e-6))
        local top = 0
        for at = c.a, c.b, 0.001 do top = math.max(top, run:jawAt(at)) end
        assert.is_true(top > 0.5 * 0.18 and top <= 0.18 + 1e-9, top)
      end
      assert.is_true(near(run.chomps[1].a, 0.12) and near(run.chomps[4].b, 0.45))
      table.sort(spans)
      assert.is_true(spans[4] - spans[1] > 0.005, "even chomps")
      -- Counted as the jaw drops past half of Open and shuts again.
      local n, open = 0, false
      for at = 0.12, 0.45, 0.0005 do
        local j = run:jawAt(at)
        if not open and j > 0.09 then n, open = n + 1, true elseif open and j < 0.02 then open = false end
      end
      assert.are.equal(4, n)
      -- The jaw drawn that far below the face.
      local c = run.chomps[2]
      local peak = (c.a + c.b) / 2
      local m = run:maskAt(peak)
      assert.is_true(m.drop > 0.5 * 0.18 * 150, m.drop)
      run:Release()
    end)

    it("leans and shakes into each laugh, both dying away, its eyes flaring with each", function()
      local run = hex:Begin(panelOn(), "Open")
      local function most(c, key)
        local top = 0
        for at = c.a, c.b, 0.0005 do top = math.max(top, math.abs(run:maskAt(at)[key])) end
        return top
      end
      local first, last = run.chomps[1], run.chomps[4]
      assert.is_true(most(first, "tilt") > 0.5 * math.rad(6) and most(first, "tilt") <= math.rad(6) + 1e-9)
      assert.is_true(most(last, "tilt") < 0.6 * most(first, "tilt"), most(last, "tilt") .. " " .. most(first, "tilt"))
      assert.is_true(most(first, "shake") > 1 and most(first, "shake") <= 4 + 1e-9, most(first, "shake"))
      assert.is_true(most(last, "shake") < 0.6 * most(first, "shake"))
      -- Leaning one way, then the other.
      local function lean(c)
        local m = run:maskAt((c.a + c.b) / 2)
        return m.tilt
      end
      assert.is_true(lean(run.chomps[1]) * lean(run.chomps[2]) < 0)
      local c = run.chomps[2]
      assert.is_true(run:maskAt((c.a + c.b) / 2).eyes > run:maskAt(c.a).eyes + 0.1)
      -- None of it once the cackle is done.
      local m = run:maskAt(0.45)
      assert.is_true(near(m.tilt, 0) and near(m.shake, 0) and near(m.drop, 0))
      run:Release()
    end)

    it("pops a puff of laughing smoke from its mouth with each chomp", function()
      local run = hex:Begin(panelOn(), "Open")
      local laughs = 0
      for _, p in ipairs(run.puffs) do
        if p.laugh then
          laughs = laughs + 1
          local ok = false
          for _, c in ipairs(run.chomps) do
            if p.born >= c.a - 1e-9 and p.born <= c.b + 1e-9 then ok = true end
          end
          assert.is_true(ok)
        end
      end
      assert.are.equal(4, laughs)
      run:Release()
    end)

    it("spits the bag from its mouth to the body's rect, the jaw wide, overshooting within Margin and settling",
      function()
      local run = hex:Begin(panelOn(), "Open")
      -- Wide open for the spit.
      assert.is_true(near(run:jawAt(0.45 + 0.3 * 0.23), 0.3, 1e-6), run:jawAt(0.45 + 0.3 * 0.23))
      local l, r, b, tp = run:bagRect(0.45)
      assert.is_true(r - l <= 0.3 * run.ms + 1e-6 and tp - b <= 0.3 * run.ms + 1e-6)
      assert.is_true(near((l + r) / 2, CX, 1e-6) and near((b + tp) / 2, run:mouthY(0.45), 1e-6))
      -- Overshooting by Overshoot of its growth (inside Margin here), then at rest on the body.
      local over = 0
      for at = 0.45, 0.68, 0.001 do
        l, r, b, tp = run:bagRect(at)
        over = math.max(over, L - l, r - R, B - b, tp - T)
      end
      assert.is_true(over > 0.5 * 0.05 * 180 and over <= 100, over)
      l, r, b, tp = run:bagRect(0.68)
      assert.is_true(near(l, L) and near(r, R) and near(b, B) and near(tp, T))
      -- Held to Margin.
      local s = copy(HEX)
      s.Open.Margin = 3
      theme(s)
      local held = hex:Begin(panelOn(), "Open")
      for at = 0.45, 0.68, 0.001 do
        l, r, b, tp = held:bagRect(at)
        assert.is_true(l >= L - 3 - 1e-6 and r <= R + 3 + 1e-6 and b >= B - 3 - 1e-6 and tp <= T + 3 + 1e-6, at)
      end
      held:Release()
      run:Release()
    end)

    it("draws the bag's own art over the mask, where it lies at rest, tiled at Tile", function()
      local run = hex:Begin(panelOn(), "Open")
      run:Draw(0.7)
      local t = run.bag
      assert.is_true(t:IsShown())
      local _, sub = t:GetDrawLayer()
      local _, faceSub = run.mask.face:GetDrawLayer()
      assert.is_true(sub > faceSub)
      for _, c in ipairs({ { L, T, 0, 0 }, { L, B, 0, 3 }, { R, T, 2, 0 }, { R, B, 2, 3 } }) do
        local _, u, v, d = cornerAt(t, c[1], c[2])
        assert.is_true(d < 1e-6 and near(u, c[3]) and near(v, c[4]), u .. " " .. v)
      end
      assert.is_true(near(area(t), 400 * 600, 1e-3))
      -- Its art the same as it grows: the art moves with it.
      run:Draw(0.5)
      local uv = { t:GetTexCoord() }
      for k = 1, 4 do
        assert.is_true((near(uv[2 * k - 1], 0) or near(uv[2 * k - 1], 2)) and (near(uv[2 * k], 0) or near(uv[2 * k], 3)))
      end
      run:Release()
    end)

    it("fades the bag in from the mouth over time, never at once, and out over Away", function()
      local run = hex:Begin(panelOn(), "Open")
      run:Draw(0.45 + 1 / 60)
      assert.is_true(alpha(run.bag) <= 0.35, alpha(run.bag))
      run:Draw(0.45 + hex.FADE_TIME)
      assert.is_true(near(alpha(run.bag), 1))
      run:Draw(0.88)
      assert.is_true(near(alpha(run.bag), 1))
      -- Over Away, linear, at least FADE_TIME: the panel's title and buttons show from under it (review 2).
      run:Draw(0.94)
      assert.is_true(near(alpha(run.bag), 0.5, 1e-6), alpha(run.bag))
      run:Draw(1.0)
      assert.is_false(run.bag:IsShown() and alpha(run.bag) > 0)
      run:Release()
    end)

    it("shrinks and fades the mask away behind the bag over Out", function()
      local run = hex:Begin(panelOn(), "Open")
      local m = run:maskAt(0.71)
      assert.is_true(m.scale < 0.85 and m.alpha > 0 and m.alpha < 1, m.scale .. " " .. m.alpha)
      run:Draw(0.8)
      for _, part in pairs(run.mask) do
        assert.is_false(part:IsShown() and alpha(part) > 0)
      end
      run:Release()
    end)

    it("billows smoke from the mouth as it spits and sparks fly out with the bag, each seen and held in", function()
      local run = hex:Begin(panelOn(), "Open")
      local spat = 0
      for _, p in ipairs(run.puffs) do
        if p.born >= 0.45 then spat = spat + 1 end
      end
      assert.is_true(spat >= 20 / 2, spat)
      for _, p in ipairs(run.sparks) do
        assert.is_true(p.born >= 0.45 and p.born <= 0.68)
      end
      local margin = 100
      for _, list in ipairs({ run.puffs, run.sparks }) do
        for i, a in ipairs(strongest(run, list, 0, run.clear, 0.004)) do
          local want = list == run.sparks and 1 or 0.6
          assert.is_true(a / want > 0.5, string.format("%d at most %.3f", i, a))
        end
      end
      for at = 0, run.clear, 0.01 do
        run:Draw(at)
        inside(run, 600, 400, margin, "open " .. at)
      end
      -- A spark flies out from the mouth.
      local p = run.sparks[1]
      run:Draw(p.born + 0.01)
      local x0, y0 = middle(p.texture)
      run:Draw(p.born + 0.6 * p.life)
      local x1, y1 = middle(p.texture)
      local my = run:mouthY(p.born)
      assert.is_true(math.sqrt((x1 - CX) ^ 2 + (y1 - my) ^ 2) > math.sqrt((x0 - CX) ^ 2 + (y0 - my) ^ 2))
      run:Release()
    end)

    it("stays inside the body grown by Margin, moving smoothly, every quad the right way round, on either side and at a "
      .. "scale", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, sc in ipairs({ 1, 0.7 }) do
          local run = hex:Begin(panelOn(side, sc), "Open")
          for at = 0, run.clear, 0.005 do
            run:Draw(at)
            inside(run, 600 * sc, 400 * sc, 100 * sc, side .. " " .. sc .. " " .. at)
          end
          smooth(run, 0, run.clear, 0.0005, 3, side .. " " .. sc)
          run:Release()
        end
      end
    end)

    it("draws the mirror image on a panel on the left of the screen, the body's art the right way round", function()
      seeded(5)
      local right = hex:Begin(panelOn("RIGHT"), "Open")
      seeded(5)
      local left = hex:Begin(panelOn("LEFT"), "Open")
      for _, at in ipairs({ 0.05, 0.2, 0.33, 0.45, 0.6, 0.75 }) do
        right:Draw(at)
        left:Draw(at)
        assert.are.same(shapes(right), shapes(left, true, CX), at)
      end
      left:Draw(0.7)
      local _, u = cornerAt(left.bag, R, T)
      assert.is_true(near(u, 2), u)
      right:Release()
      left:Release()
    end)

    it("lingers its smoke after its Reveal, then lets it go", function()
      local run = hex:Begin(panelOn(), "Open")
      run:Linger()
      assert.is_true(near(run.elapsed, 0.88))
      assert.is_true(hex.living[run] == true)
      for _ = 1, 100 do step(0.01) end
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)

  describe("hexed into a frog that hops away", function()
    it("fades the panel over Vanish and hides it at Hide", function()
      local run = hex:Begin(panelOn(), "Close")
      assert.are.equal(1, run:Raise(0.02))
      assert.is_true(near(run:Raise(0.15), 1 - smoothstep(0.12, 0.18, 0.15)))
      assert.are.equal(0, run:Raise(0.2))
      run:Release()
    end)

    it("lays the body's art over the panel over In, as cells that tile it exactly, each where it lies", function()
      local run = hex:Begin(panelOn(), "Close")
      -- In, linear over In (at least FADE_TIME): a third of the way at a third.
      run:Draw(0.04)
      assert.is_true(near(alpha(run.cells[1].texture), 1 / 3, 1e-6), alpha(run.cells[1].texture))
      run:Draw(0.12)
      local total = 0
      for _, c in ipairs(run.cells) do
        local t = c.texture
        assert.is_true(t:IsShown() and near(alpha(t), 1))
        total = total + area(t)
        local cs, uv = corners(t), { t:GetTexCoord() }
        for k = 1, 4 do
          assert.is_true(near(uv[2 * k - 1], (cs[k][1] - L) / 200, 1e-9) and near(uv[2 * k], (T - cs[k][2]) / 200, 1e-9))
        end
      end
      assert.is_true(near(total, 400 * 600, 1e-3))
      run:Release()
    end)

    it("cuts one cell for a body of nothing, and no more than JELLY_MOST across or down", function()
      local run = hex:Begin(panelOn(nil, 1, nil, 0, 0), "Close")
      assert.are.equal(1, #run.cells)
      run:Release()
      run = hex:Begin(panelOn(nil, 1, nil, 4000, 4000), "Close")
      assert.is_true(run.cols <= hex.JELLY_MOST and run.rows <= hex.JELLY_MOST)
      run:Release()
    end)

    it("whirls hex glyphs in round the body, spiralling to its middle, spinning, each a frame of the sheet", function()
      local run = hex:Begin(panelOn(), "Close")
      assert.are.equal(8, #run.glyphs)
      local frames = {}
      for i, g in ipairs(run.glyphs) do
        local d0 = math.huge
        local turned = 0
        local lastA
        for at = g.t0 + 0.02, g.t1 - 0.02, 0.02 do
          local x, y, _, _, a = run:glyphAt(g, at)
          -- Its share of the way out to its ellipse.
          local d = math.sqrt(((x - CX) / run.ex) ^ 2 + ((y - CY) / run.ey) ^ 2)
          assert.is_true(d <= d0 + 1e-6, i .. " out at " .. at)
          d0 = d
          local ang = math.atan2(y - CY, x - CX)
          if lastA then turned = turned + ((ang - lastA + math.pi) % (2 * math.pi) - math.pi) end
          lastA = ang
          assert.is_true(a ~= nil)
        end
        assert.is_true(math.abs(turned) > 1, i .. " turned " .. turned)
        local x, y = run:glyphAt(g, g.t1)
        assert.is_true(math.sqrt((x - CX) ^ 2 + (y - CY) ^ 2) < 1, i)
        run:Draw((g.t0 + g.t1) / 2)
        assert.is_true(g.texture:IsShown() and alpha(g.texture) > 0.5 * 0.9)
        assert.are.equal("ADD", g.texture:GetBlendMode())
        local u0, u1 = leastU(g.texture)
        assert.is_true(near(u1 - u0, 0.25))
        frames[math.floor(u0 * 4 + 0.5)] = true
        -- Spinning: its top edge turns.
        local c1 = corners(g.texture)
        run:Draw((g.t0 + g.t1) / 2 + 0.05)
        local c2 = corners(g.texture)
        local a1 = math.atan2(c1[3][2] - c1[1][2], c1[3][1] - c1[1][1])
        local a2 = math.atan2(c2[3][2] - c2[1][2], c2[3][1] - c2[1][1])
        assert.is_true(math.abs(a2 - a1) > 0.1, i)
      end
      for f = 0, 3 do assert.is_true(frames[f], f) end
      run:Release()
    end)

    it("flashes the body toward the glyphs' green as they meet, then darkens it toward Morph's Color", function()
      local run = hex:Begin(panelOn(), "Close")
      local function red(at)
        run:Draw(at)
        return (run.cells[1].texture:GetVertexColor())
      end
      assert.is_true(near(red(0.05), 1))
      assert.is_true(red(0.42) < 0.85, red(0.42))
      assert.is_true(red(0.3 + 0.6 * 0.4) < 0.75)
      run:Release()
    end)

    it("wobbles the body like jelly, its corners out of phase, and squashes it down and in toward the frog's spot",
      function()
      local run = hex:Begin(panelOn(), "Close")
      local spot = run.spot
      assert.is_true(near(spot.x, CX) and near(spot.y, B))
      local M1, span = 0.3, 0.6
      local l, r, b, tp = run:morphRect(M1 + span * hex.SQUASH_AT)
      assert.is_true(near(b, B) and near(tp - b, 600 * 0.5, 1e-6), tp - b)
      assert.is_true(r - l > 400)
      l, r, b, tp = run:morphRect(M1 + span * hex.SHRINK[2])
      assert.is_true(near(l, CX - run.fs / 2) and near(r, CX + run.fs / 2) and near(b, B) and near(tp, B + run.fs))
      -- Out of phase: the body's four corners pushed different ways at the wobble's height.
      local at = M1 + span * 0.15
      local offs = run:wobbleAt(at)
      local differ = false
      for k = 2, #offs do
        if not (near(offs[k][1], offs[1][1], 0.3) and near(offs[k][2], offs[1][2], 0.3)) then differ = true end
      end
      assert.is_true(differ)
      local biggest = 0
      for _, o in ipairs(offs) do biggest = math.max(biggest, math.sqrt(o[1] ^ 2 + o[2] ^ 2)) end
      assert.is_true(biggest > 1 and biggest <= 8 * math.sqrt(2) + 1e-6, biggest)
      run:Release()
    end)

    it("hides the swap in a burst of smoke at the frog's spot, the body gone as the frog appears", function()
      local run = hex:Begin(panelOn(), "Close")
      local mid = (run.swap[1] + run.swap[2]) / 2
      run:Draw(mid)
      local cover = 0
      for _, p in ipairs(run.puffs) do
        if p.texture:IsShown() then
          local l, r, b, tp = box(p.texture)
          if run.spot.x >= l and run.spot.x <= r and run.spot.y + run.fs / 2 >= b and run.spot.y + run.fs / 2 <= tp then
            cover = cover + alpha(p.texture)
          end
        end
      end
      assert.is_true(cover > 0.5, cover)
      assert.is_true(run.swap[2] - run.swap[1] >= hex.FADE_TIME - 1e-9)
      run:Draw(run.swap[2])
      for _, c in ipairs(run.cells) do
        assert.is_false(c.texture:IsShown() and alpha(c.texture) > 0)
      end
      assert.is_true(run.frogIn >= run.swap[1] - 1e-9 and run.frogIn < run.swap[2])
      run:Draw(run.frogIn + hex.FADE_TIME)
      local f = run:frogAt(run.frogIn + hex.FADE_TIME)
      assert.is_true(near(f.appear, 1))
      run:Release()
    end)

    it("sits, blinks, then hops: crouch, leap, land, each pose a frame of the sheet", function()
      local run = hex:Begin(panelOn(), "Close")
      local h1 = run.hops[1]
      local function frame(at)
        run:Draw(at)
        local f = run:frogAt(at)
        for _, part in ipairs(run.frog.parts) do
          if part:IsShown() then
            local u0, u1 = leastU(part)
            assert.is_true(near(u0, (f.frame - 1) / 4) and near(u1, f.frame / 4), u0 .. " " .. f.frame)
          end
        end
        return f.frame
      end
      assert.are.equal(1, frame(run.frogIn + 0.15))
      -- A blink: the frog's eyes shut for Blink (its height dips: a gulp), before the hops.
      assert.is_true(run.blink >= 0.9 - 1e-9 and run.blink + 0.12 <= h1.t0 + 1e-9)
      assert.is_true(run:frogAt(run.blink + 0.06).sy < 0.97)
      assert.are.equal(2, frame(h1.t0 + 0.5 * (h1.up - h1.t0)))
      assert.are.equal(3, frame((h1.up + h1.land) / 2))
      assert.are.equal(4, frame(h1.land + 0.01))
      assert.is_true(run:frogAt(h1.t0 + 0.8 * (h1.up - h1.t0)).sy < 0.95)
      run:Release()
    end)

    it("hops toward the inner side in arcs, each a little longer, landing on the body's bottom line with a squash",
      function()
      local run = hex:Begin(panelOn(), "Close")
      assert.are.equal(3, #run.hops)
      local lastLen = 0
      for i, h in ipairs(run.hops) do
        local len = h.x0 - h.x1
        assert.is_true(len > lastLen, i)
        lastLen = len
        local mid = run:frogAt((h.up + h.land) / 2)
        assert.is_true(mid.y > B + 0.5 * h.height, i)
        assert.is_true(h.height <= 0.25 * 600 + 1e-9)
        local landed = run:frogAt(h.land)
        assert.is_true(near(landed.y, B) and near(landed.x, h.x1), i)
        assert.is_true(run:frogAt(h.land + 0.2 * (h.t1 - h.land)).sy < 0.9, i)
        for at = h.up, h.land, 0.005 do
          local f = run:frogAt(at)
          assert.is_true(f.y >= B - 1e-9 and f.y + run.fs * f.sy <= T + 100 + 1e-6)
        end
      end
      -- Every hop but the last lands it whole inside the body (at its widest squash); the last ends where it has gone,
      -- its leading edge at its widest on the body grown by Margin on its inner side.
      for i = 1, #run.hops - 1 do
        assert.is_true(run.hops[i].x1 - run.fs * hex.FROG_WIDE / 2 >= L - 1e-6, i)
      end
      local last = run.hops[3]
      assert.is_true(near(last.x1 - run.fs * hex.FROG_WIDE / 2, L - 100, 1e-6), last.x1)
      assert.is_true(run.hops[1].x0 == run.spot.x)
      run:Release()
      -- A Margin wider than the last hop's share: the last at least Margin long, so the landings before it stay whole
      -- inside the body all the same.
      local wide = copy(HEX)
      wide.Close.Margin = 300
      theme(wide)
      run = hex:Begin(panelOn(), "Close")
      assert.is_true(run.hops[3].x0 - run.hops[3].x1 >= 300 - 1e-6)
      for i = 1, 2 do
        assert.is_true(run.hops[i].x1 - run.fs * hex.FROG_WIDE / 2 >= L - 1e-6, "Margin 300, hop " .. i)
      end
      run:Release()
    end)

    it("fades the frog out whole by time from the top of its last arc, gone as it reaches the body grown by Margin, "
      .. "never drawn past it (third review)", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = hex:Begin(panelOn(side), "Close")
        local last = run.hops[#run.hops]
        assert.is_true(near(run.leaveAt, (last.up + last.land) / 2, 1e-9), run.leaveAt)
        assert.is_true(near(run.leaveEnd, last.land, 1e-9) and run.leaveEnd - run.leaveAt >= hex.FADE_TIME - 1e-9)
        for at = run.hops[1].t0, run.clear, 0.002 do
          run:Draw(at)
          local part = run.frog.parts[1]
          if part:IsShown() and alpha(part) > 0 then
            -- One strength over all of it, never cut.
            assert.is_nil(part._gradient)
            within(part, L - 100, R + 100, B - 100, T + 100, side .. " " .. at)
            local want = 1 - clamp((at - run.leaveAt) / (run.leaveEnd - run.leaveAt), 0, 1)
            assert.is_true(near(alpha(part), math.min(want, run:frogAt(at).appear), 1e-6), side .. " " .. at)
          end
        end
        local f = run:frogAt(run.leaveEnd)
        assert.is_true(near(f.x - run.fs * hex.FROG_WIDE / 2, L - 100, 1e-6), f.x)
        run:Draw(run.leaveEnd)
        assert.is_false(run.frog.parts[1]:IsShown() and alpha(run.frog.parts[1]) > 0)
        run:Release()
      end
    end)

    it("puffs smoke where the frog lands inside the body", function()
      local run = hex:Begin(panelOn(), "Close")
      local puffs = 0
      for _, p in ipairs(run.puffs) do
        if p.landing then
          puffs = puffs + 1
          local ok = false
          for _, h in ipairs(run.hops) do
            if near(p.born, h.land) and h.x1 - run.fs / 2 >= L then ok = true end
          end
          assert.is_true(ok)
        end
      end
      assert.is_true(puffs >= 2, puffs)
      run:Release()
    end)

    it("moves nothing travelling to a target faster than TRAVEL_SPEED, across and down together", function()
      local s = copy(HEX)
      s.Close.Morph.Wobble = 0
      s.Open.Cackle.Shake, s.Open.Cackle.Tilt = 0, 0
      theme(s)
      for _, size in ipairs({ { 1000, 458, 1 }, { 2000, 900, 1 }, { 210, 151.2, 0.7 } }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = hex:Begin(panelOn(nil, size[3], nil, size[1], size[2]), phase)
          local most = hex.TRAVEL_SPEED * size[3] * 0.0005 * 1.001 + 1e-6
          local list = phase == "Open" and { run.bag } or {}
          for _, c in ipairs(run.cells or {}) do table.insert(list, c.texture) end
          for _, g in ipairs(run.glyphs or {}) do table.insert(list, g.texture) end
          local was = {}
          for at = 0, run.clear, 0.0005 do
            run:Draw(at)
            for _, t in ipairs(list) do
              if t:IsShown() then
                local c = corners(t)
                if was[t] then
                  for k = 1, 4 do
                    local d = math.sqrt((c[k][1] - was[t][k][1]) ^ 2 + (c[k][2] - was[t][k][2]) ^ 2)
                    -- A glyph's corners spin round its middle too: its middle is what travels.
                    if run.glyphs and t ~= run.bag then
                      local x, y = middle(t)
                      d = math.sqrt((x - was[t].mx) ^ 2 + (y - was[t].my) ^ 2)
                    end
                    assert.is_true(d <= most, string.format("%s %s %s at %.4f: %.3f", size[2], phase,
                      tostring(t:GetTexture()), at, d))
                  end
                end
                was[t] = c
                was[t].mx, was[t].my = middle(t)
              else
                was[t] = nil
              end
            end
            if phase == "Close" then
              local f = run:frogAt(at)
              if was.frog then
                assert.is_true(math.sqrt((f.x - was.frog[1]) ^ 2 + (f.y - was.frog[2]) ^ 2) <= most, at)
              end
              was.frog = { f.x, f.y }
            end
          end
          run:Release()
        end
      end
    end)

    it("stays inside the body grown by Margin, moving smoothly, every quad the right way round, on either side and at a "
      .. "scale", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, sc in ipairs({ 1, 0.7 }) do
          local run = hex:Begin(panelOn(side, sc), "Close")
          for at = 0, run.clear, 0.005 do
            run:Draw(at)
            inside(run, 600 * sc, 400 * sc, 100 * sc, side .. " " .. sc .. " " .. at)
          end
          smooth(run, 0, run.clear, 0.0005, 3, side .. " " .. sc)
          run:Release()
        end
      end
    end)

    it("draws every part at the panel's strength as it began", function()
      local run = hex:Begin(panelOn(nil, 1, 0.5), "Close")
      run:Draw(0.12)
      assert.is_true(near(alpha(run.cells[1].texture), 0.5))
      run:Draw(run.hops[1].t0)
      assert.is_true(near(alpha(run.frog.parts[1]), 0.5))
      run:Release()
    end)

    it("draws the mirror image on a panel on the left of the screen, the body's art the right way round", function()
      seeded(5)
      local right = hex:Begin(panelOn("RIGHT"), "Close")
      seeded(5)
      local left = hex:Begin(panelOn("LEFT"), "Close")
      for _, at in ipairs({ 0.04, 0.2, 0.4, 0.5, 0.6, 0.8, 1.0, 1.3, 1.6 }) do
        right:Draw(at)
        left:Draw(at)
        assert.are.same(shapes(right), shapes(left, true, CX), at)
      end
      left:Draw(0.04)
      local found = false
      for _, c in ipairs(left.cells) do
        local _, u, v, d = cornerAt(c.texture, L, B)
        if d < 1e-6 then
          found = true
          assert.is_true(near(u, 0) and near(v, 3), u .. " " .. v)
        end
      end
      assert.is_true(found)
      right:Release()
      left:Release()
    end)

    it("tiles the spat bag and the body's cells from where the panel's own fill starts (its FillRect: past a docked "
      .. "body's edge)", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local panel = panelOn(side)
          local fl, ft = side == "LEFT" and L - 37 or L - 3, T - 5
          panel.FillRect = function() return fl, ft, 400 + 40, 600 end
          local run = hex:Begin(panel, phase)
          local textures = {}
          if phase == "Open" then
            run:Draw(0.75)
            table.insert(textures, run.bag)
          else
            run:Draw(0.12)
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
    it("Check clean, drawing the spit bag and the hexed body at the body art's file size, as the fill tiles it, "
      .. "both sides (Tauren review 1)", function()
      local fill = TROLL.Panel.Fill
      assert.is_true(fill.HorizTile and fill.VertTile)
      assert.are.equal(fill.Texture, SHIPPED.Open.Spit.Texture)
      assert.are.equal(fill.Texture, SHIPPED.Close.Body.Texture)
      assert.are.equal(256, SHIPPED.Open.Spit.Tile)
      assert.are.equal(256, SHIPPED.Close.Body.Tile)
      shipped()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = hex:Begin(bodyOn(side, 1000, 458), phase)
          run:Draw(phase == "Open" and 0.75 or 0.05)
          local found = false
          for _, t in ipairs(phase == "Open" and { run.bag } or (function()
            local l = {}
            for _, c in ipairs(run.cells) do table.insert(l, c.texture) end
            return l
          end)()) do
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

    it("never draw the frog past the body grown by Margin, seen while it acts in the body, every point of it at most "
      .. "0.35 of its alpha a frame at 60 and 30 a second, both sides, every width, Margin 0 too (Tauren reviews 2 and "
      .. "second 1, third review)", function()
      for _, margin in ipairs({ false, 0 }) do
        local s = copy(SHIPPED)
        if margin then s.Close.Margin = margin end
        shippedTheme(s)
        for _, size in ipairs({ { 1000, 458, 1 }, { 300, 220, 1 }, { 210, 151.2, 0.7 } }) do
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            local run = hex:Begin(bodyOn(side, size[1], size[2], size[3]), "Close")
            local m = s.Close.Margin * size[3]
            local what = string.format("%s %s m %s", size[2], side, tostring(margin))
            local c = run.frog.color[4]
            local acting = false
            for at = run.frogIn, run.clear, 0.002 do
              run:Raise(at)
              local part = run.frog.parts[1]
              local seen = part:IsShown() and alpha(part) or 0
              if seen > 0 then
                within(part, L - m, L + size[2] + m, 900 - size[1] - m, 900 + m, what .. " " .. at)
              end
              -- Never invisible while it acts inside the body.
              local f = run:frogAt(at)
              if f.appear >= 1 and f.x - run.fs / 2 >= L and at < run.leaveAt then
                assert.is_true(seen / c > 0.5, string.format("%s unseen at %.3f", what, at))
                acting = true
              end
            end
            assert.is_true(acting, what)
            for _, fps in ipairs({ 60, 30 }) do
              for _, offset in ipairs({ 0, 0.5 }) do
                local was
                for at = run.frogIn + offset / fps, run.clear, 1 / fps do
                  run:Raise(at)
                  local part = run.frog.parts[1]
                  local now = part:IsShown() and across(part) or { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
                  if was then
                    for i = 1, 11 do
                      assert.is_true(math.abs(now[i] - was[i]) / c <= 0.35 + 1e-9, string.format("%s %d fps at %.3f, "
                        .. "point %d: %.3f to %.3f", what, fps, at, i - 1, was[i] / c, now[i] / c))
                    end
                  end
                  was = now
                end
              end
            end
            run:Release()
          end
        end
      end
    end)

    it("show the frog whole as it leaps out, to the top of its last hop's arc, small and full, both sides, Margin 0 "
      .. "too, and Hops 1 on a narrow body (second review 1)", function()
      local function check(s, size, side, what)
        shippedTheme(s)
        local run = hex:Begin(bodyOn(side, size[1], size[2], size[3]), "Close")
        local last = run.hops[#run.hops]
        local c = run.frog.color[4]
        for _, a in ipairs({ 0.1, 0.25, 0.4, 0.5 }) do
          local at = last.up + (last.land - last.up) * a
          run:Draw(at)
          local seen = 0
          local part = run.frog.parts[1]
          if part:IsShown() then
            seen = math.huge
            for _, v in ipairs(across(part)) do seen = math.min(seen, v) end
          end
          assert.is_true(seen / c >= 0.9, string.format("%s at %.2f of its air: %.3f", what, a, seen / c))
        end
        run:Release()
      end
      for _, margin in ipairs({ false, 0 }) do
        local s = copy(SHIPPED)
        if margin then s.Close.Margin = margin end
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 300, 220, 1 }, { 1000, 458, 1 } }) do
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            check(s, size, side, string.format("%s %s m %s", size[2], side, tostring(margin)))
          end
        end
      end
      local s = copy(SHIPPED)
      s.Close.Frog.Hops = 1
      check(s, { 300, 40, 1 }, "RIGHT", "Hops 1 on 40")
    end)

    it("keep a landed frog whole before its last hop, clear of the cut's fade, Margin 0 and 40, both sides, every "
      .. "width (second review 2)", function()
      for _, margin in ipairs({ false, 0 }) do
        local s = copy(SHIPPED)
        if margin then s.Close.Margin = margin end
        shippedTheme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 300, 220, 1 }, { 1000, 458, 1 } }) do
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            local run = hex:Begin(bodyOn(side, size[1], size[2], size[3]), "Close")
            local c = run.frog.color[4]
            for i = 1, #run.hops - 1 do
              local h = run.hops[i]
              for _, at in ipairs({ h.land, h.land + 0.2 * (h.t1 - h.land), h.t1, run.hops[i + 1].up }) do
                run:Draw(at)
                for _, part in ipairs(run.frog.parts) do
                  if part:IsShown() then
                    for k = 1, 4 do
                      assert.is_true(cornerAlpha(part, k) / c >= 0.95, string.format("%s %s m %s hop %d at %.3f: %.3f",
                        size[2], side, tostring(margin), i, at, cornerAlpha(part, k) / c))
                    end
                  end
                end
              end
            end
            run:Release()
          end
        end
      end
    end)

    it("give every hop room, each a little longer than the one before, whatever To, Margin, width or side (second "
      .. "review 3 and 4, third review)", function()
      for _, to in ipairs({ 0, 0.2, 0.5, 1 }) do
        for _, margin in ipairs({ false, 0 }) do
          for _, hops in ipairs({ 3, 5 }) do
            local s = copy(SHIPPED)
            s.Close.Morph.To, s.Close.Frog.Hops = to, hops
            s.Close.Frog.Time = { 0.94, 2.6 }
            if margin then s.Close.Margin = margin end
            assert.are.same({}, hex:Check(s, TROLL))
            shippedTheme(s)
            for _, size in ipairs({ { 210, 151.2, 0.7 }, { 300, 220, 1 }, { 1000, 458, 1 } }) do
              for _, side in ipairs({ "RIGHT", "LEFT" }) do
                local run = hex:Begin(bodyOn(side, size[1], size[2], size[3]), "Close")
                local what = string.format("To %s m %s Hops %d %s %s", to, tostring(margin), hops, size[2], side)
                -- MIN_HOP of the frog the first, where the body has the room for it (a spot no nearer its outer side
                -- than keeps the frog in it); each longer than the one before.
                local sum, w = 0, 1
                for _ = 1, hops do sum, w = sum + w, w * hex.HOP_GROW end
                local half = run.fs * hex.FROG_WIDE / 2
                local room = (run.spot.x - run.gone) / (sum * run.fs)
                local least = math.min(hex.MIN_HOP, room) * run.fs
                local was = 0
                for i, h in ipairs(run.hops) do
                  local len = h.x0 - h.x1
                  assert.is_true(len >= least - 1e-6, string.format("%s hop %d: %.1f", what, i, len))
                  assert.is_true(len > was - 1e-6, string.format("%s hop %d: %.1f after %.1f", what, i, len, was))
                  was = len
                end
                assert.is_true(run.spot.x - half >= L - 1e-6 and run.spot.x + half <= L + size[2] + 1e-6, what)
                if run.spot.x + half < L + size[2] - 1e-6 then
                  assert.is_true(room >= hex.MIN_HOP - 1e-9, what .. " room " .. room)
                end
                run:Release()
              end
            end
          end
        end
      end
      -- A body 12 or 40 wide: the frog sits in it, MIN_HOP giving way, everything inside it grown by Margin.
      for _, width in ipairs({ 12, 40 }) do
        for _, margin in ipairs({ false, 0 }) do
          for _, hops in ipairs({ 3, 5 }) do
            local s = copy(SHIPPED)
            s.Close.Frog.Hops, s.Close.Frog.Time = hops, { 0.94, 2.6 }
            if margin then s.Close.Margin = margin end
            shippedTheme(s)
            for _, side in ipairs({ "RIGHT", "LEFT" }) do
              local run = hex:Begin(bodyOn(side, 300, width), "Close")
              local half = run.fs * hex.FROG_WIDE / 2
              local what = string.format("%d m %s Hops %d %s", width, tostring(margin), hops, side)
              assert.is_true(run.spot.x - half >= L - 1e-6 and run.spot.x + half <= L + width + 1e-6, what)
              for at = 0, run.clear, 0.01 do
                run:Draw(at)
                inside(run, 300, width, s.Close.Margin, what .. " " .. at)
              end
              run:Release()
            end
          end
        end
      end
    end)

    it("show the frog on the ground inside the body and as its last hop starts, small and full, both sides, Margin 0 "
      .. "too (review 1)", function()
      for _, margin in ipairs({ false, 0 }) do
        local s = copy(SHIPPED)
        if margin then s.Close.Margin = margin end
        shippedTheme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 300, 220, 1 }, { 1000, 458, 1 } }) do
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            local run = hex:Begin(bodyOn(side, size[1], size[2], size[3]), "Close")
            local c = run.frog.color[4]
            local function seen(at)
              run:Draw(at)
              local a = 0
              for _, part in ipairs(run.frog.parts) do
                if part:IsShown() then a = math.max(a, alpha(part)) end
              end
              return a / c
            end
            local what = string.format("%s %s m %s", size[2], side, tostring(margin))
            local grounded = 0
            for at = run.frogIn + hex.FADE_TIME, run.frogEnd, 0.002 do
              local f = run:frogAt(at)
              if near(f.y, run.ground, 1e-9) and f.x >= L and f.x <= L + size[2] then
                grounded = grounded + 1
                assert.is_true(seen(at) >= 0.5, string.format("%s on the ground at %.3f: %.3f", what, at, seen(at)))
              end
            end
            assert.is_true(grounded > 10, what)
            local last = run.hops[#run.hops]
            assert.is_true(seen(last.t0) >= 0.5 and seen(last.up) >= 0.5, what .. " at its last hop")
            run:Release()
          end
        end
      end
    end)

    it("fade every part over several frames at 60 and 30 a second, both sizes and sides, each part on its own "
      .. "(Tauren third and fourth reviews)", function()
      shipped()
      local report = {}
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, phase in ipairs({ "Open", "Close" }) do
            for _, fps in ipairs({ 60, 30 }) do
              for _, offset in ipairs({ 0, 0.37, 0.71 }) do
                local run = hex:Begin(bodyOn(side, size[1], size[2], size[3]), phase)
                -- Each part's strength as a share of its own alpha.
                local own = {}
                local function share(t)
                  local o = own[t]
                  if o == nil then
                    o = 1
                    for _, list in ipairs({ run.puffs, run.sparks, run.glyphs }) do
                      for _, p in ipairs(list or {}) do
                        if p.texture == t then o = p.color[4] end
                      end
                    end
                    own[t] = o
                  end
                  local out = across(t)
                  for i = 1, #out do out[i] = out[i] / math.max(o, 1e-9) end
                  return out
                end
                -- A part may only switch on or off while no wider than a frame's travel (the frog's parts as it crosses
                -- into its fade by the cut).
                local travel = hex.TRAVEL_SPEED * size[3] / fps + 1e-6
                local was, wide, worst = {}, {}, 0
                for at = offset / fps, run.clear + 1 / fps, 1 / fps do
                  run:Draw(at)
                  for _, t in ipairs(run.taken) do
                    -- Nothing left out: the bag over Away and the body over In cover the panel's title, buttons and
                    -- items, which are not the art under them (review 2).
                    local skip = false
                    -- At each tenth of the way across it (a gradient's ends alone hid a point dropping half its
                    -- strength in a frame: the third review).
                    local a = t:IsShown() and share(t) or { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
                    local wd = 0
                    if t:IsShown() then
                      local l, r = box(t)
                      wd = r - l
                    end
                    local before = was[t] or { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
                    local switched = (math.max(unpack(a)) > 0) ~= (math.max(unpack(before)) > 0)
                    local narrow = switched and math.min(wd > 0 and wd or math.huge,
                      (wide[t] or 0) > 0 and wide[t] or math.huge) <= travel
                    if not skip and not narrow then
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
                table.insert(report, string.format("%s %s %s %d: %.3f", size[2], side, phase, fps, worst))
              end
            end
          end
        end
      end
      print("largest strength steps a frame: " .. table.concat(report, "; "))
    end)

    it("stay inside a small bag and a full one grown by Margin, smoothly, both sides, both phases", function()
      local H = shipped()
      assert.are.same({}, hex:Check(H))
      local report = {}
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 } }) do
        local h, w, sc = size[1], size[2], size[3]
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, phase in ipairs({ "Open", "Close" }) do
            local run = hex:Begin(bodyOn(side, h, w, sc), phase)
            local margin = H[phase].Margin * sc
            for at = 0, run.clear, 0.0025 do
              run:Draw(at)
              inside(run, h, w, margin, w .. " " .. side .. " " .. phase .. " " .. at)
            end
            local d, a = smooth(run, 0, run.clear, 0.0005, 3, w .. " " .. side .. " " .. phase)
            table.insert(report, string.format("%s %s %s: %.2f units, %.3f strength", w, side, phase, d, a))
            run:Release()
          end
        end
      end
      print("largest steps: " .. table.concat(report, "; "))
    end)

    it("bring the bag to rest by Reveal's start and the spit within TRAVEL_SPEED, on a small bag and a full one",
      function()
      local H = shipped()
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 } }) do
        local run = hex:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Open")
        assert.is_true(run.spitEnd <= H.Open.Reveal[1] + 1e-9, run.spitEnd)
        local l, r, b, tp = run:bagRect(H.Open.Reveal[1])
        assert.is_true(near(l, L) and near(r, L + size[2]) and near(tp, T) and near(b, T - size[1]))
        run:Release()
      end
    end)

    it("show every puff, spark and glyph, on a small bag and a full one, whatever the seed", function()
      shipped()
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 } }) do
        for seed = 1, 3 do
          for _, phase in ipairs({ "Open", "Close" }) do
            seeded(seed * 7919)
            local run = hex:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), phase)
            local lists = phase == "Open" and { puffs = run.puffs, sparks = run.sparks }
              or { puffs = run.puffs, glyphs = run.glyphs }
            for name, list in pairs(lists) do
              for i, a in ipairs(strongest(run, list, 0, run.clear, 0.004)) do
                assert.is_true(a / list[i].color[4] > 0.5, string.format("%s %s %d seed %d at most %.3f", size[2], name,
                  i, seed, a))
              end
            end
            run:Release()
          end
        end
      end
    end)

    it("keep under the cost ceiling on a full bag", function()
      shipped()
      local most = { Open = 0, Close = 0 }
      for seed = 1, 4 do
        for _, phase in ipairs({ "Open", "Close" }) do
          seeded(seed * 104729)
          local run = hex:Begin(bodyOn("RIGHT", 1000, 458), phase)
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
      assert.is_true(most.Open < 120 and most.Close < 160, most.Open .. " " .. most.Close)
    end)

    it("take odd numbers Check takes without error, smoothly, inside the body grown by Margin, a body of nothing too",
      function()
      local cases = {
        function(s)
          s.Open.Cackle, s.Open.Smoke, s.Open.Sparks = nil, nil, nil
          s.Close.Hex, s.Close.Smoke, s.Close.Frog = nil, nil, nil
        end,
        function(s)
          s.Open.Smoke.Count, s.Open.Sparks.Count, s.Close.Hex.Count, s.Close.Smoke.Count = 0, 0, 0, 0
          s.Open.Cackle.Shake, s.Open.Cackle.Tilt, s.Open.Spit.Overshoot, s.Close.Morph.Wobble = 0, 0, 0, 0
          s.Close.Morph.Squash, s.Close.Frog.Blink = 0, 0
        end,
        function(s)
          s.Open.Margin, s.Close.Margin = 0, 0
        end,
        function(s)
          s.Open.Mask.Size, s.Open.Mask.MaxShare, s.Close.Frog.Size, s.Close.Frog.MaxShare = 900, 1, 900, 1
          s.Close.Frog.Height = 1
          s.Open.Smoke.Size, s.Close.Smoke.Size, s.Close.Hex.Size = { 600, 900 }, { 600, 900 }, { 600, 900 }
          s.Open.Sparks.Size = { 300, 400 }
          s.Close.Hex.Radius = 9
        end,
        function(s)
          s.Close.Morph.To, s.Close.Frog.Hops = 0, 1
          s.Close.Hex.Frames, s.Close.Frog.Frames = 1, 1
          s.Close.Hex.Spin = -2000
          s.Open.Cackle.Chomps = 1
        end,
        function(s)
          s.Close.Morph.To = 1
          s.Close.Frog.Hops = 8
          s.Close.Frog.Time = { 0.9, 4.5 }
        end,
      }
      for n, change in ipairs(cases) do
        local s = copy(SHIPPED)
        change(s)
        assert.are.same({}, hex:Check(s, TROLL), n)
        shippedTheme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 30, 20, 1 }, { 0, 400, 1 }, { 600, 0, 1 }, { 0, 0, 1 } }) do
          local h, w, sc = size[1], size[2], size[3]
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            for _, phase in ipairs({ "Open", "Close" }) do
              local run = hex:Begin(bodyOn(side, h, w, sc), phase)
              local margin = (s[phase].Margin or 0) * sc
              for at = 0, run.clear, 0.01 do
                run:Draw(at)
                inside(run, h, w, margin, n .. " " .. w .. "x" .. h .. " " .. side .. " " .. phase .. " " .. at)
              end
              if w > 100 and h > 100 then
                smooth(run, 0, run.clear, 0.0005, 3, n .. " " .. side .. " " .. phase)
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
      local run = hex:Begin(panelOn(), "Close")
      run:Linger(0.12)
      assert.is_true(hex.living[run] == true)
      for _ = 1, math.ceil((run.clear - 0.12) / 0.01) + 2 do step(0.01) end
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)

    it("gives every texture back to the pool on Release, once", function()
      local run = hex:Begin(panelOn(), "Close")
      local n = #run.taken
      local before = #hex.pool
      run:Raise(1.2)
      run:Release()
      assert.are.equal(before + n, #hex.pool)
      run:Release()
      assert.are.equal(before + n, #hex.pool)
    end)

    it("hands a pooled texture out with no gradient, texture coordinates or corners left from its last run", function()
      local run = hex:Begin(panelOn(), "Close")
      run:Draw(1.2)
      -- Every texture handed back with a gradient on it (BetterBags' fades leave one: next/panel.lua).
      for _, t in ipairs(run.taken) do
        t:SetGradient("HORIZONTAL", { r = 1, g = 1, b = 1, a = 1 }, { r = 1, g = 1, b = 1, a = 0 })
      end
      run:Release()
      for _, phase in ipairs({ "Open", "Close" }) do
        local next = hex:Begin(panelOn(), phase)
        for _, t in ipairs(next.taken) do
          assert.is_nil(t._gradient)
          assert.are.same({ 0, 0, 0, 1, 1, 0, 1, 1 }, { t:GetTexCoord() })
          for k = 1, 4 do
            assert.are.same({ 0, 0 }, { t:GetVertexOffset(k) })
          end
        end
        next:Release()
      end
    end)

    it("gives back what it took when its Begin fails part way", function()
      local s = copy(HEX)
      s.Close.Smoke.Colors = { "NoSuchColor" }
      theme(s)
      local function out()
        local pooled, n = {}, 0
        for _, t in ipairs(hex.pool) do pooled[t] = true end
        for _, r in ipairs({ hex:Layer():GetRegions() }) do
          if not pooled[r] then n = n + 1 end
        end
        return n
      end
      local before = out()
      assert.is_false(pcall(hex.Begin, hex, panelOn(), "Close"))
      assert.are.equal(before, out())
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = hex:Begin(panel, "Close")
      run:Linger(0.2)
      local other = hex:Begin(panelOn(), "Close")
      other:Linger(0.2)
      hex:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(hex.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      hex.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = hex:Begin(panelOn(), "Close")
      local good = hex:Begin(panelOn(), "Close")
      bad:Linger(0.2)
      good:Linger(0.2)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(hex.living[good] == true)
      hex.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = hex:Begin(panelOn(), "Close")
      run:Linger(0.2)
      hex:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)
end)
