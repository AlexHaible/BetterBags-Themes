-- jackpot_spec.lua -- ns.Jackpot (themes/next/Jackpot.lua): a Next theme's panel opening as a chrome-and-gold one-armed
-- bandit drops in, its lever yanked, its reels stopping one by one on the gold coin, and the jackpot paying the bag out of
-- its tray in a fountain of coins; and closing as a goblin rocket streaks in and blows the bag apart, gold coins raining
-- down after (Panel.Jackpot; the Races - Goblin theme).
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Jackpot.lua"))("BetterBags-Themes", ns)
local jackpot = ns.Jackpot

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

-- The test jackpot: a Margin of 100, roomy enough that nothing is held in but where a test says so; the body's art tiled
-- every 200 (not the shipped 256) so a test of where the art lies sees the tile.
local JACK = {
  Open = {
    Reveal = { 0.8, 0.95 },
    Away = { 0.95, 1.09 },
    Margin = 100,
    Cabinet = { Texture = "Slot", Bulbs = "Bulbs", BulbsB = "BulbsB", Color = "White", BulbColor = "Gold", Size = 200,
      MaxShare = 0.6, Window = { 0.14, 0.34, 0.72, 0.58 }, Tray = { 0.26, 0.80, 0.62, 0.88 }, In = { 0, 0.14 },
      Out = { 0.62, 0.8 } },
    Lever = { Texture = "Lever", Color = "White", Pivot = { 0.92, 0.52 }, Hub = { 0.5, 0.9 }, Tall = 0.55,
      Time = { 0.04, 0.28 }, Swing = 60 },
    Reels = { Texture = "Reel", Blur = "ReelBlur", Color = "White", Gap = 0.02, Symbols = 8, Jackpot = 1,
      Time = { 0, 0.48 }, Stops = { 0.28, 0.38, 0.48 }, Speed = 24, Bounce = 0.3 },
    Jackpot = { Time = { 0.48, 0.66 }, Flash = "Flash", Color = "Gold", Alpha = 0.9, Shake = 5, Hop = 0.06,
      Glint = "Spark", GlintColor = "White", Glints = 12, GlintSize = { 14, 24 } },
    Coins = { Texture = "Coin", Frames = 4, Color = "White", Count = 20, Size = { 16, 26 }, Life = { 0.5, 0.8 },
      Speed = { 260, 460 }, Gravity = 1400, Spin = 12 },
    Payout = { Texture = "Body", Color = "White", Tile = 200, Time = { 0.5, 0.8 }, Overshoot = 0.04 },
  },
  Close = {
    Hide = 0.3,
    Vanish = { 0.12, 0.3 },
    Margin = 100,
    Body = { Texture = "Body", Color = "White", Tile = 200, In = { 0, 0.12 }, Cell = 80, Jitter = 0.3 },
    Rocket = { Texture = "Rocket", Flame = "Flame", Color = "White", FlameColor = "Gold", Size = 80, MaxShare = 0.5,
      Nose = 0.04, Tail = 0.84, Time = { 0.04, 0.36 }, Wobble = 10 },
    Blast = { Flash = "Flash", Ring = "Ring", Color = "White", RingColor = "Gold", Time = { 0.36, 0.6 }, Size = 1.0,
      Shake = 6 },
    Debris = { Fly = { 200, 420 }, Spin = 540, Gravity = 1500, Life = { 0.35, 0.55 } },
    Rain = { Texture = "Coin", Frames = 4, Color = "White", Glint = "Spark", GlintColor = "White", Count = 20,
      Size = { 16, 26 }, Time = { 0.5, 1.0 }, Gravity = 1600, Bounce = 0.35, Settle = 0.3 },
    Smoke = { Texture = "Smoke", Colors = { "Soot", "White" }, Alpha = 0.6, Count = 18, Size = { 50, 100 },
      Life = { 0.5, 0.7 }, Rise = 50, Drift = 60, Growth = 1.7 },
  },
}

-- The shipped numbers: the Races - Goblin theme's own Panel.Jackpot (themes/next/Goblin.lua), with its palette, art and fill.
local GOBLIN
assert(loadfile(THEMES .. "themes/next/Goblin.lua"))("BetterBags-Themes",
  { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\", RegisterNextTheme = function(t) GOBLIN = t end })
local SHIPPED = GOBLIN.Panel.Jackpot

-- The body: left 1000, top 900, 400 x 600 (to 300), its middle 1200, 600.
local L, T, B, R, CX, CY = 1000, 900, 300, 1400, 1200, 600
local WHITE, GOLD, SOOT = { 1, 1, 1, 1 }, { 0.98, 0.78, 0.28, 1 }, { 0.1, 0.1, 0.1, 1 }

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

local function seen(t)
  return t:IsShown() and alpha(t) or 0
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

-- The least and most u of a quad's texture coordinates (which frame of a sheet it shows).
local function spanU(t)
  local uv = { t:GetTexCoord() }
  return math.min(uv[1], uv[3], uv[5], uv[7]), math.max(uv[1], uv[3], uv[5], uv[7])
end

local function spanV(t)
  local uv = { t:GetTexCoord() }
  return math.min(uv[2], uv[4], uv[6], uv[8]), math.max(uv[2], uv[4], uv[6], uv[8])
end

-- An upright quad: its sides across and down, never turned in its plane.
local function upright(t)
  local c = corners(t)
  return near(c[1][1], c[2][1], 1e-6) and near(c[3][1], c[4][1], 1e-6) and near(c[1][2], c[3][2], 1e-6)
    and near(c[2][2], c[4][2], 1e-6)
end

-- Where a quad's point at (u, v) of its own rect (shares across from its UL corner and down) lies.
local function pointOf(t, fu, fv)
  local c = corners(t)
  local ul, ll, ur = c[1], c[2], c[3]
  return ul[1] + (ur[1] - ul[1]) * fu + (ll[1] - ul[1]) * fv, ul[2] + (ur[2] - ul[2]) * fu + (ll[2] - ul[2]) * fv
end

describe("ns.Jackpot", function()
  local savedRandom

  local function theme(spec, palette)
    UseNextTheme({
      Palette = palette or { White = WHITE, Gold = GOLD, Soot = SOOT },
      Textures = { Slot = "slot.png", Bulbs = "bulbs.png", BulbsB = "bulbs_b.png", Lever = "lever.png",
        Reel = "reel.png", ReelBlur = "reel_blur.png", Flash = "flash.png", Spark = "spark.png", Coin = "coin.png",
        Body = "body.png", Rocket = "rocket.png", Flame = "flame.png", Ring = "ring.png", Smoke = "smoke.png" },
      Panel = { Jackpot = spec },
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
    return jackpot:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded(start)
    local seed = start or 11
    jackpot.Random = function()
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
    UseNextTheme({ Palette = GOBLIN.Palette, Textures = GOBLIN.Textures, Panel = { Jackpot = spec } })
  end

  local function shipped()
    shippedTheme(copy(SHIPPED))
    return copy(SHIPPED)
  end

  -- The run's own place for a point of the cabinet's canvas at t.
  local function canvasAt(run, t, u, v)
    return run:canvas(run:cabinetAt(t), u, v)
  end

  before_each(function()
    savedRandom = jackpot.Random
    seeded()
    jackpot:Init()
    theme(copy(JACK))
  end)

  after_each(function()
    jackpot:Init()
    jackpot.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Jackpot.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Jackpot)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive, after those loaded before it", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Jackpot.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Jackpot }, with.PanelEngines)
    end)

    it("keeps the family's contract", function()
      assert.are.equal(0.95, jackpot.BUDGET)
      assert.are.equal(0.03, jackpot.MIN_SPAN)
      assert.are.equal(0.12, jackpot.FADE_TIME)
      for _, name in ipairs({ "Init", "Random", "Spec", "Opens", "Closes", "OpenLock", "OpenTime", "CloseTime",
        "ClearTime", "Layer", "Begin", "ReleasePanel", "Step", "Check" }) do
        assert.are.equal("function", type(jackpot[name]), name)
      end
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = jackpot:Begin(panelOn(), phase)
        for _, name in ipairs({ "Draw", "Unfold", "Raise", "Linger", "Release" }) do
          assert.are.equal("function", type(run[name]), name)
        end
        assert.are.equal("table", type(run.taken))
        run:Release()
      end
    end)
  end)

  describe("Check", function()
    it("finds nothing wrong with a whole jackpot, or the shipped numbers", function()
      assert.are.same({}, jackpot:Check(copy(JACK)))
      assert.are.same({}, jackpot:Check(copy(SHIPPED), GOBLIN))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(JACK)
      s.Open.Cabinet.Colour = "White"
      s.Close.Rocket.Speed = 3
      s.Close.Smoke = 4
      s.Open.Coins = "yes"
      local problems = jackpot:Check(s)
      assert.is_true(has(problems, "Panel.Jackpot.Open.Cabinet.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Jackpot.Close.Rocket.Speed: no such part"))
      assert.is_true(has(problems, "Panel.Jackpot.Close.Smoke: a table"))
      assert.is_true(has(problems, "Panel.Jackpot.Open.Coins: a table"))
      assert.are.same({ "Panel.Jackpot: a table" }, jackpot:Check(4))
      s = copy(JACK)
      s.Middle = {}
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Middle: no such part"))
    end)

    it("needs a Reveal inside the bank's second, a Hide, the panel faded out by it, and Away long and after Reveal",
      function()
      local s = copy(JACK)
      s.Open.Reveal = { 0.7, 1.2 }
      s.Close.Hide = nil
      local problems = jackpot:Check(s)
      assert.is_true(has(problems, "Panel.Jackpot.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Jackpot.Close.Hide: more than nothing"))
      s = copy(JACK)
      s.Close.Vanish = { 0.1, 0.5 }
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Close.Vanish: ends by Hide"))
      s = copy(JACK)
      s.Open.Reveal = nil
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Open.Reveal: two numbers from 0, the first earlier"))
      s = copy(JACK)
      s.Open.Away = { 0.85, 1.0 }
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Open.Away: from no earlier than Reveal's end"))
      -- The panel's title, buttons and items come out from under the bag: over FADE_TIME (Troll review 2).
      s.Open.Away = { 0.92, 0.98 }
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Open.Away: at least " .. jackpot.FADE_TIME .. " long"))
      s.Open.Away = nil
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Open.Away: two numbers from 0, the first earlier"))
    end)

    it("holds Reveal and Vanish to PANEL_FADE, so the panel's own chrome (its tabs, its feather, what its fill does not "
      .. "cover) comes and goes over several frames (review 2)", function()
      -- smoothstep's steepest is 1.5 a span: at 30 frames a second a step of 1.5 / (30 x 0.15) = 0.333.
      assert.are.equal(0.15, jackpot.PANEL_FADE)
      local s = copy(JACK)
      s.Open.Reveal, s.Open.Away = { 0.85, 0.95 }, { 0.95, 1.09 }
      s.Close.Vanish = { 0.2, 0.3 }
      local problems = jackpot:Check(s)
      assert.is_true(has(problems, "Panel.Jackpot.Open.Reveal: at least 0.15 long"))
      assert.is_true(has(problems, "Panel.Jackpot.Close.Vanish: at least 0.15 long"))
      s.Open.Reveal, s.Close.Vanish = { 0.8, 0.95 }, { 0.15, 0.3 }
      assert.are.same({}, jackpot:Check(s))
    end)

    it("orders the reels: each stop in order, at least STOP_GAP apart, inside Reels.Time, after the lever's yank",
      function()
      assert.are.equal(0.1, jackpot.STOP_GAP)
      local s = copy(JACK)
      s.Open.Reels.Stops = { 0.28, 0.45, 0.4 }
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Open.Reels.Stops: in order, each at least 0.1 after the last"))
      s.Open.Reels.Stops = { 0.28, 0.33, 0.48 }
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Open.Reels.Stops: in order, each at least 0.1 after the last"))
      s.Open.Reels.Stops = { 0.28, 0.38, 0.55 }
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Open.Reels.Stops: inside Reels.Time"))
      s.Open.Reels.Stops = { 0.05, 0.38, 0.48 }
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Open.Reels.Stops: inside Reels.Time"))
      -- The first stop no earlier than the lever's end: the reels stop once the arm is pulled.
      s = copy(JACK)
      s.Open.Lever.Time = { 0.04, 0.32 }
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Open.Reels.Stops: from the lever's end"))
      s = copy(JACK)
      s.Open.Reels.Stops = {}
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Open.Reels.Stops: one to " .. jackpot.MAX_REELS .. " times"))
      s.Open.Reels.Stops = { 0.28, "x" }
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Open.Reels.Stops: one to " .. jackpot.MAX_REELS .. " times"))
      s = copy(JACK)
      s.Open.Reels.Jackpot = 9
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Open.Reels.Jackpot: within Symbols"))
      s.Open.Reels.Jackpot = 0
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Open.Reels.Jackpot: a whole number more than nothing"))
      -- The windows must fit their reels.
      s = copy(JACK)
      s.Open.Reels.Gap = 0.3
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Open.Reels.Gap: leaves room for each reel"))
    end)

    it("orders the open: the jackpot after the last stop, the payout after it starts and at rest by Reveal, the "
      .. "cabinet out after the payout starts", function()
      local s = copy(JACK)
      s.Open.Jackpot.Time = { 0.44, 0.66 }
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Open.Jackpot.Time: from the last stop"))
      s = copy(JACK)
      s.Open.Jackpot.Time = { 0.48, 0.55 }
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Open.Jackpot.Time: at least " .. jackpot.FADE_TIME))
      s = copy(JACK)
      s.Open.Payout.Time = { 0.45, 0.8 }
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Open.Payout.Time: from the jackpot's start"))
      s = copy(JACK)
      s.Open.Payout.Time = { 0.5, 0.85 }
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Open.Payout.Time: at rest by Reveal's start"))
      s = copy(JACK)
      s.Open.Cabinet.Out = { 0.45, 0.8 }
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Open.Cabinet.Out: from the payout's start"))
      s = copy(JACK)
      s.Open.Cabinet.Out = { 0.62, 0.7 }
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Open.Cabinet.Out: at least " .. jackpot.FADE_TIME))
      s = copy(JACK)
      s.Open.Lever.Time = { 0.04, 0.1 }
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Open.Lever.Time: at least"))
    end)

    it("orders the close: the body up by Vanish over FADE_TIME, the rocket ending where the blast starts, the blast "
      .. "after Vanish and long enough to flash, the rain after the blast starts", function()
      local s = copy(JACK)
      s.Close.Body.In = { 0, 0.15 }
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Close.Body.In: up by Vanish's start"))
      s.Close.Body.In, s.Close.Vanish = { 0, 0.06 }, { 0.06, 0.18 }
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Close.Body.In: at least " .. jackpot.FADE_TIME .. " long"))
      s = copy(JACK)
      s.Close.Rocket.Time = { 0.04, 0.3 }
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Close.Rocket.Time: ends where the blast starts"))
      s = copy(JACK)
      s.Close.Rocket.Time = { 0.04, 0.1 }
      s.Close.Blast.Time = { 0.1, 0.4 }
      local problems = jackpot:Check(s)
      assert.is_true(has(problems, "Panel.Jackpot.Close.Blast.Time: from Vanish's end"))
      assert.is_true(has(problems, "Panel.Jackpot.Close.Rocket.Time: at least " .. jackpot.FADE_TIME))
      s = copy(JACK)
      s.Close.Blast.Time = { 0.36, 0.5 }
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Close.Blast.Time: at least " .. 2 * jackpot.FADE_TIME))
      s = copy(JACK)
      s.Close.Rain.Time = { 0.3, 1.0 }
      assert.is_true(has(jackpot:Check(s), "Panel.Jackpot.Close.Rain.Time: from the blast's start"))
    end)

    it("needs what a run needs of each part, and art for every part it draws", function()
      local s = copy(JACK)
      s.Open.Cabinet.Window, s.Open.Cabinet.Size = nil, nil
      s.Open.Lever.Pivot = nil
      s.Open.Reels.Symbols = nil
      s.Open.Jackpot.Time = nil
      s.Open.Coins.Life = nil
      s.Open.Payout.Time = nil
      s.Close.Body.Cell = nil
      s.Close.Rocket.Size = nil
      s.Close.Blast.Time = nil
      s.Close.Debris.Life = nil
      s.Close.Rain.Count = nil
      s.Close.Smoke.Size = nil
      local problems = jackpot:Check(s)
      for _, want in ipairs({ "Open.Cabinet.Window: four shares", "Open.Cabinet.Size: more than nothing",
        "Open.Lever.Pivot: two shares", "Open.Reels.Symbols: a whole number more than nothing",
        "Open.Jackpot.Time: two numbers from 0", "Open.Coins.Life: more than nothing",
        "Open.Payout.Time: two numbers from 0", "Close.Body.Cell: more than nothing",
        "Close.Rocket.Size: more than nothing", "Close.Blast.Time: two numbers from 0",
        "Close.Debris.Life: more than nothing", "Close.Rain.Count: a whole number from 0",
        "Close.Smoke.Size: two numbers more than nothing" }) do
        assert.is_true(has(problems, "Panel.Jackpot." .. want), want)
      end
      s = copy(JACK)
      for _, P in ipairs({ s.Open.Cabinet, s.Open.Lever, s.Open.Reels, s.Open.Coins, s.Open.Payout, s.Close.Body,
        s.Close.Rocket, s.Close.Rain, s.Close.Smoke }) do
        P.Texture = nil
      end
      s.Open.Cabinet.Bulbs, s.Open.Reels.Blur, s.Open.Jackpot.Flash = nil, nil, nil
      s.Close.Rocket.Flame, s.Close.Blast.Flash, s.Close.Blast.Ring = nil, nil, nil
      problems = jackpot:Check(s)
      for _, path in ipairs({ "Open.Cabinet.Texture", "Open.Lever.Texture", "Open.Reels.Texture", "Open.Coins.Texture",
        "Open.Payout.Texture", "Close.Body.Texture", "Close.Rocket.Texture", "Close.Rain.Texture",
        "Close.Smoke.Texture", "Open.Cabinet.Bulbs", "Open.Reels.Blur", "Open.Jackpot.Flash", "Close.Rocket.Flame",
        "Close.Blast.Flash", "Close.Blast.Ring" }) do
        assert.is_true(has(problems, "Panel.Jackpot." .. path .. ": a texture"), path)
      end
    end)

    it("refuses what the runtime cannot run: counts, shares, rects, sizes and frames out of range", function()
      local s = copy(JACK)
      s.Open.Coins.Count = 2.5
      s.Open.Jackpot.Glints = -1
      s.Open.Cabinet.MaxShare = 0
      s.Open.Cabinet.Window = { 0.5, 0.34, 0.3, 0.58 }
      s.Open.Cabinet.Tray = { 0.2, 0.9, 0.6, 0.8 }
      s.Open.Lever.Pivot = { 1.2, 0.5 }
      s.Open.Lever.Hub = { 0.5 }
      s.Open.Reels.Symbols = 0
      s.Open.Reels.Bounce = 1
      s.Open.Reels.Speed = 0
      s.Open.Payout.Overshoot = 1
      s.Open.Coins.Frames = 0
      s.Open.Coins.Size = { 30, 18 }
      s.Close.Body.Jitter = 0.5
      s.Close.Body.Cell = 0
      s.Close.Rocket.Nose = 0.9
      s.Close.Rocket.MaxShare = 1.5
      s.Close.Rain.Bounce = 1
      s.Close.Rain.Frames = 2.5
      s.Close.Debris.Fly = { 420, 200 }
      s.Close.Smoke.Life = { 0.7, 0.5 }
      local problems = jackpot:Check(s)
      for _, want in ipairs({ "Open.Coins.Count: a whole number from 0", "Open.Jackpot.Glints: a whole number from 0",
        "Open.Cabinet.MaxShare: a share more than nothing, at most 1", "Open.Cabinet.Window: four shares",
        "Open.Cabinet.Tray: four shares", "Open.Lever.Pivot: two shares", "Open.Lever.Hub: two shares",
        "Open.Reels.Symbols: a whole number more than nothing", "Open.Reels.Bounce: a share from 0, below 1",
        "Open.Reels.Speed: more than nothing", "Open.Payout.Overshoot: a share from 0, below 1",
        "Open.Coins.Frames: a whole number more than nothing", "Open.Coins.Size: two numbers more than nothing",
        "Close.Body.Jitter: a share from 0, below a half", "Close.Body.Cell: more than nothing",
        "Close.Rocket.Nose: before its Tail", "Close.Rocket.MaxShare: a share more than nothing, at most 1",
        "Close.Rain.Bounce: a share from 0, below 1", "Close.Rain.Frames: a whole number more than nothing",
        "Close.Debris.Fly: two numbers from 0, the first no larger", "Close.Smoke.Life: more than nothing" }) do
        assert.is_true(has(problems, "Panel.Jackpot." .. want), want)
      end
    end)

    it("names a colour or texture its theme does not have, every one a part names (Troll review 3)", function()
      local s = copy(JACK)
      s.Open.Cabinet.BulbColor, s.Open.Cabinet.BulbsB = "Nope", "NoBulbs"
      s.Open.Reels.Blur, s.Open.Jackpot.GlintColor, s.Open.Jackpot.Glint = "NoBlur", "Nope2", "NoGlint"
      s.Close.Rocket.FlameColor, s.Close.Rocket.Flame = "Nope3", "NoFlame"
      s.Close.Blast.RingColor, s.Close.Blast.Ring = "Nope4", "NoRing"
      s.Close.Smoke.Colors = { "Soot", "Nope5" }
      s.Close.Rain.Color = "Nope6"
      local problems = jackpot:Check(s)
      for _, want in ipairs({ "Open.Cabinet.BulbColor: no color named Nope", "Open.Cabinet.BulbsB: no texture named NoBulbs",
        "Open.Reels.Blur: no texture named NoBlur", "Open.Jackpot.GlintColor: no color named Nope2",
        "Open.Jackpot.Glint: no texture named NoGlint", "Close.Rocket.FlameColor: no color named Nope3",
        "Close.Rocket.Flame: no texture named NoFlame", "Close.Blast.RingColor: no color named Nope4",
        "Close.Blast.Ring: no texture named NoRing", "Close.Smoke.Colors: no color named Nope5",
        "Close.Rain.Color: no color named Nope6" }) do
        assert.is_true(has(problems, "Panel.Jackpot." .. want), want)
      end
      -- A file by path or ID, and a color given outright, are what they are.
      s = copy(JACK)
      s.Open.Cabinet.BulbColor, s.Open.Cabinet.BulbsB, s.Close.Blast.Ring = { 1, 0, 0, 1 }, "Interface\\b.png", 12345
      assert.are.same({}, jackpot:Check(s))
      -- Against a theme given (its Palette and Textures), else the one in use.
      assert.are.same({}, jackpot:Check(copy(SHIPPED), GOBLIN))
      assert.is_true(has(jackpot:Check(copy(SHIPPED)), "Panel.Jackpot.Open.Cabinet.Texture: no texture named GoblinSlot"))
      -- What Check refuses, Begin cannot draw.
      s = copy(JACK)
      s.Close.Rocket.FlameColor = "Nope"
      theme(s)
      assert.is_false(pcall(jackpot.Begin, jackpot, panelOn(), "Close"))
    end)

    it("caps what a run makes: coins, glints, rain, smoke and reels", function()
      local s = copy(JACK)
      s.Open.Coins.Count = jackpot.MAX_COINS + 1
      s.Open.Jackpot.Glints = jackpot.MAX_GLINTS + 1
      s.Close.Rain.Count = jackpot.MAX_RAIN + 1
      s.Close.Smoke.Count = jackpot.MAX_SMOKE + 1
      local problems = jackpot:Check(s)
      for _, want in ipairs({ "Open.Coins.Count: at most " .. jackpot.MAX_COINS,
        "Open.Jackpot.Glints: at most " .. jackpot.MAX_GLINTS, "Close.Rain.Count: at most " .. jackpot.MAX_RAIN,
        "Close.Smoke.Count: at most " .. jackpot.MAX_SMOKE }) do
        assert.is_true(has(problems, "Panel.Jackpot." .. want), want)
      end
      assert.is_true(jackpot.MAX_CELLS <= 72)
    end)

    it("needs the part each part belongs to", function()
      local s = copy(JACK)
      s.Open.Cabinet = nil
      s.Close.Body = nil
      local problems = jackpot:Check(s)
      for _, want in ipairs({ "Open.Lever: needs Cabinet", "Open.Reels: needs Cabinet", "Open.Jackpot: needs Cabinet",
        "Open.Payout: needs Cabinet", "Close.Rocket: needs Body" }) do
        assert.is_true(has(problems, "Panel.Jackpot." .. want), want)
      end
      s = copy(JACK)
      s.Open.Jackpot = nil
      s.Close.Blast = nil
      problems = jackpot:Check(s)
      for _, want in ipairs({ "Open.Coins: needs Jackpot", "Close.Debris: needs Blast", "Close.Rain: needs Blast",
        "Close.Smoke: needs Blast" }) do
        assert.is_true(has(problems, "Panel.Jackpot." .. want), want)
      end
      s = copy(JACK)
      s.Close.Rocket, s.Close.Debris = nil, nil
      problems = jackpot:Check(s)
      assert.is_true(has(problems, "Panel.Jackpot.Close.Blast: needs Rocket"))
      assert.is_true(has(problems, "Panel.Jackpot.Close.Body: needs Debris"))
    end)

    it("needs every window and life long enough, and numbers that are finite", function()
      local s = copy(JACK)
      s.Open.Cabinet.In = { 0, 0.02 }
      s.Close.Rain.Time = { 0.5, 0.51 }
      local problems = jackpot:Check(s)
      for _, want in ipairs({ "Open.Cabinet.In: at least 0.03 long", "Close.Rain.Time: at least 0.03 long" }) do
        assert.is_true(has(problems, "Panel.Jackpot." .. want), want)
      end
      -- What fades in and out by time lives long enough for both fades: one that lived less popped, or never showed
      -- (review 5). A Life of one number lives 0.8 to 1 of it.
      s = copy(JACK)
      s.Open.Coins.Life = 0.05
      s.Close.Debris.Life = { 0.05, 0.06 }
      s.Close.Smoke.Life = 0.29
      problems = jackpot:Check(s)
      for _, want in ipairs({ "Open.Coins.Life: at least 0.24 long", "Close.Debris.Life: at least 0.24 long",
        "Close.Smoke.Life: at least 0.24 long" }) do
        assert.is_true(has(problems, "Panel.Jackpot." .. want), want)
      end
      s.Open.Coins.Life, s.Close.Debris.Life, s.Close.Smoke.Life = { 0.24, 0.3 }, { 0.24, 0.3 }, 0.3
      assert.are.same({}, jackpot:Check(s))
      s = copy(JACK)
      s.Open.Lever.Swing = math.huge
      s.Close.Smoke.Rise = 0 / 0
      s.Close.Rain.Time = { 0.5, math.huge }
      s.Close.Rocket.Size = math.huge
      problems = jackpot:Check(s)
      for _, path in ipairs({ "Open.Lever.Swing", "Close.Smoke.Rise", "Close.Rain.Time", "Close.Rocket.Size" }) do
        assert.is_true(has(problems, "Panel.Jackpot." .. path), path)
      end
    end)

    it("takes glints with no count of them as none, and draws them so", function()
      local s = copy(JACK)
      s.Open.Jackpot.Glints = nil
      assert.are.same({}, jackpot:Check(s))
      theme(s)
      local ok, run = pcall(jackpot.Begin, jackpot, panelOn(), "Open")
      assert.is_true(ok, tostring(run))
      assert.are.equal(0, #run.glints)
      run:Release()
    end)

    it("takes counts of nothing, and a jackpot with only the parts it has", function()
      local s = copy(JACK)
      s.Open.Coins.Count, s.Open.Jackpot.Glints, s.Close.Rain.Count, s.Close.Smoke.Count = 0, 0, 0, 0
      s.Open.Jackpot.Shake, s.Open.Jackpot.Hop, s.Open.Reels.Bounce, s.Open.Payout.Overshoot = 0, 0, 0, 0
      s.Close.Rocket.Wobble, s.Close.Blast.Shake, s.Close.Body.Jitter, s.Open.Lever.Swing = 0, 0, 0, 0
      assert.are.same({}, jackpot:Check(s))
      assert.are.same({}, jackpot:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3, Vanish = { 0, 0.3 } } }))
      s = copy(JACK)
      s.Open.Lever, s.Open.Reels, s.Open.Jackpot, s.Open.Coins, s.Open.Payout = nil, nil, nil, nil, nil
      s.Close.Rain, s.Close.Smoke = nil, nil
      assert.are.same({}, jackpot:Check(s))
    end)

    it("names a colour or texture as BetterBags resolves it: the theme's own, else what it inherits from Default "
      .. "(review 1)", function()
      -- White is Default's (sonata/themes/next/default.lua), and so is Glow; a theme without them inherits them.
      local raw = { Palette = {}, Textures = {} }
      local s = copy(JACK)
      s.Open.Cabinet.Color, s.Open.Cabinet.Texture = "White", "Glow"
      local function only(cab)
        return { Open = { Reveal = { 0.8, 0.95 }, Away = { 0.95, 1.1 }, Cabinet = cab } }
      end
      local problems = jackpot:Check(only(s.Open.Cabinet), raw)
      assert.is_false(has(problems, "Open.Cabinet.Color"))
      assert.is_false(has(problems, "Open.Cabinet.Texture"))
      assert.is_true(has(problems, "Panel.Jackpot.Open.Cabinet.Bulbs: no texture named Bulbs"))
      -- A name neither has is still named.
      s.Open.Cabinet.Color = "NoSuchColour"
      problems = jackpot:Check(only(s.Open.Cabinet), raw)
      assert.is_true(has(problems, "Panel.Jackpot.Open.Cabinet.Color: no color named NoSuchColour"))
    end)

    it("names in its shipped numbers only palette colours and textures there are, the art design.md names", function()
      -- The theme's own, else Default's (BetterBags resolves a theme over Default: sonata/resolve.lua Chain).
      local default = FreshNextThemes():Resolve("Default")
      local P = setmetatable(copy(GOBLIN.Palette), { __index = default.Palette })
      local X = setmetatable(copy(GOBLIN.Textures), { __index = default.Textures })
      local O, C = SHIPPED.Open, SHIPPED.Close
      for _, part in ipairs({ O.Cabinet, O.Lever, O.Reels, O.Jackpot, O.Coins, O.Payout, C.Body, C.Rocket, C.Blast,
        C.Rain, C.Smoke }) do
        for _, k in ipairs({ "Texture", "Bulbs", "BulbsB", "Blur", "Flash", "Ring", "Flame", "Glint" }) do
          if part[k] then assert.is_not_nil(X[part[k]], k .. " " .. part[k]) end
        end
        for _, k in ipairs({ "Color", "BulbColor", "FlameColor", "RingColor", "GlintColor" }) do
          if part[k] then assert.is_not_nil(P[part[k]], k .. " " .. part[k]) end
        end
        for _, n in ipairs(part.Colors or {}) do assert.is_not_nil(P[n], n) end
      end
      for _, name in ipairs({ "GoblinSlot", "GoblinSlotBulbs", "GoblinSlotBulbsB", "GoblinLever", "GoblinReel",
        "GoblinReelBlur", "GoblinCoin", "GoblinRocket", "GoblinFlame", "GoblinFlash", "GoblinRing", "GoblinSmoke",
        "GoblinSpark", "GoblinBody" }) do
        assert.is_not_nil(X[name], name)
      end
    end)

    it("lists in its key tables every key the test jackpot gives, and every key design.md names", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      local O, C = JACK.Open, JACK.Close
      each(JACK, jackpot.KEYS, "Jackpot")
      each(O, jackpot.OPEN_KEYS, "Open")
      each(O.Cabinet, jackpot.CABINET_KEYS, "Cabinet")
      each(O.Lever, jackpot.LEVER_KEYS, "Lever")
      each(O.Reels, jackpot.REELS_KEYS, "Reels")
      each(O.Jackpot, jackpot.JACKPOT_KEYS, "Open.Jackpot")
      each(O.Coins, jackpot.COINS_KEYS, "Coins")
      each(O.Payout, jackpot.PAYOUT_KEYS, "Payout")
      each(C, jackpot.CLOSE_KEYS, "Close")
      each(C.Body, jackpot.BODY_KEYS, "Body")
      each(C.Rocket, jackpot.ROCKET_KEYS, "Rocket")
      each(C.Blast, jackpot.BLAST_KEYS, "Blast")
      each(C.Debris, jackpot.DEBRIS_KEYS, "Debris")
      each(C.Rain, jackpot.RAIN_KEYS, "Rain")
      each(C.Smoke, jackpot.SMOKE_KEYS, "Smoke")
      local named = {
        { jackpot.OPEN_KEYS, { "Reveal", "Away", "Margin", "Cabinet", "Lever", "Reels", "Jackpot", "Coins", "Payout" } },
        { jackpot.CABINET_KEYS, { "Texture", "Bulbs", "BulbsB", "Color", "Size", "MaxShare", "Window", "Tray", "In",
          "Out" } },
        { jackpot.LEVER_KEYS, { "Texture", "Pivot", "Time", "Swing" } },
        { jackpot.REELS_KEYS, { "Texture", "Blur", "Symbols", "Jackpot", "Time", "Stops", "Speed", "Bounce" } },
        { jackpot.JACKPOT_KEYS, { "Time", "Flash", "Shake" } },
        { jackpot.COINS_KEYS, { "Texture", "Frames", "Count", "Size", "Life", "Speed", "Gravity", "Spin" } },
        { jackpot.PAYOUT_KEYS, { "Texture", "Tile", "Time", "Overshoot" } },
        { jackpot.CLOSE_KEYS, { "Hide", "Vanish", "Margin", "Body", "Rocket", "Blast", "Debris", "Rain", "Smoke" } },
        { jackpot.BODY_KEYS, { "Texture", "Tile", "In", "Cell", "Jitter" } },
        { jackpot.ROCKET_KEYS, { "Texture", "Flame", "Size", "Time", "Wobble" } },
        { jackpot.BLAST_KEYS, { "Flash", "Ring", "Time", "Size", "Shake" } },
        { jackpot.DEBRIS_KEYS, { "Fly", "Spin", "Gravity", "Life" } },
        { jackpot.RAIN_KEYS, { "Texture", "Frames", "Count", "Size", "Time", "Gravity", "Bounce", "Settle" } },
        { jackpot.SMOKE_KEYS, { "Texture", "Colors", "Alpha", "Count", "Size", "Life", "Rise", "Drift", "Growth" } },
      }
      for _, n in ipairs(named) do
        for _, k in ipairs(n[2]) do assert.is_true(n[1][k] == true, k) end
      end
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(jackpot:Spec())
      assert.is_false(jackpot:Opens())
      assert.is_false(jackpot:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.is_true(jackpot:Opens() and jackpot:Closes())
      assert.are.equal(0.95, jackpot:OpenTime())
      assert.are.equal(0.95, jackpot:OpenLock())
      assert.are.equal(0.3, jackpot:CloseTime())
    end)

    it("knows when each phase's last part has gone, for a body given or the tallest the screen holds: no run lingers "
      .. "past it (review 7)", function()
      local O = JACK.Open
      assert.is_true(jackpot:ClearTime("Open") >= O.Away[2] + 1e-9 - 1e-9)
      assert.is_true(jackpot:ClearTime("Open") >= O.Jackpot.Time[1] + O.Coins.Life[2] - 1e-9)
      for _, which in ipairs({ "test", "shipped" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          for seed = 1, 4 do
            for _, size in ipairs({ { 1000, 458, 1 }, { 1200, 458, 1 }, { 210, 151.2, 0.7 }, { 600, 400, 1 },
              { 30, 20, 1 }, { 0, 0, 1 } }) do
              if which == "test" then theme(copy(JACK)) else shipped() end
              seeded(seed * 31)
              local panel = bodyOn("RIGHT", size[1], size[2], size[3])
              local run = jackpot:Begin(panel, phase)
              local bound = jackpot:ClearTime(phase, panel)
              assert.is_true(run.clear <= bound + 1e-9, string.format("%s %s %s %s x %s: lingers %.3f past %.3f", which,
                phase, seed, size[2], size[1], run.clear, bound))
              assert.is_true(bound <= run.clear + 1.5, string.format("%s %s %s: %.3f for %.3f", which, phase, size[2],
                bound, run.clear))
              -- With no body, the tallest and widest one UIParent holds, at the least Bag Scale (50%) or none.
              if size[1] <= UIParent:GetHeight() then
                assert.is_true(run.clear <= jackpot:ClearTime(phase) + 1e-9, which .. " " .. phase .. " no body " .. size[2])
              end
              run:Release()
            end
          end
        end
      end
      theme(copy(JACK))
      local s = copy(JACK)
      s.Open = { Reveal = { 0.2, 0.5 } }
      s.Close = { Hide = 0.3, Vanish = { 0, 0.3 } }
      theme(s)
      assert.is_true(near(jackpot:ClearTime("Open"), 0.5))
      assert.is_true(near(jackpot:ClearTime("Close"), 0.3))
      -- A small bag at Bag Scale 50% stretched to UIParent's height lingers longest: still within the bound with no body
      -- (second review 4).
      shipped()
      for seed = 1, 4 do
        for _, size in ipairs({ { UIParent:GetHeight(), 458, 0.5 }, { UIParent:GetHeight(), 300, 0.5 },
          { UIParent:GetHeight(), 600, 0.75 } }) do
          seeded(seed * 53)
          local run = jackpot:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Close")
          assert.is_true(run.clear <= jackpot:ClearTime("Close") + 1e-9, string.format("scale %.2f: %.3f past %.3f",
            size[3], run.clear, jackpot:ClearTime("Close")))
          run:Release()
        end
      end
      theme(copy(JACK))
      for _, phase in ipairs({ "Open", "Close" }) do
        for _, size in ipairs({ { 600, 400, 1 }, { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
          local run = jackpot:Begin(panelOn(nil, size[3], nil, size[1], size[2]), phase)
          assert.is_true(run.clear <= jackpot:ClearTime(phase, panelOn(nil, size[3], nil, size[1], size[2])) + 1e-9,
            phase)
          run:Draw(run.clear)
          for _, t in ipairs(run.taken) do
            assert.is_false(t:IsShown() and alpha(t) > 1e-6, phase .. " " .. tostring(t:GetTexture()))
          end
          run:Release()
        end
      end
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels and Hex's, taking no mouse", function()
      local layer = jackpot:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(49, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = jackpot:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(jackpot:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("a one-armed bandit hitting the jackpot", function()
    it("shows the panel over its Reveal, none before", function()
      local run = jackpot:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.5))
      assert.is_true(near(run:Unfold(0.875), smoothstep(0.8, 0.95, 0.875)))
      assert.are.equal(1, run:Unfold(0.95))
      run:Release()
    end)

    it("drops the cabinet in over the body's middle with a bounce, squashing as it lands, fading in by time", function()
      local run = jackpot:Begin(panelOn(), "Open")
      local In = JACK.Open.Cabinet.In
      run:Draw(0)
      assert.is_true(seen(run.slot) < 1e-9)
      run:Draw(jackpot.FADE_TIME / 2)
      assert.is_true(near(alpha(run.slot), 0.5, 0.02), alpha(run.slot))
      local lifted, squashed, top = false, false, -math.huge
      for at = In[1], In[2], 0.002 do
        local st = run:cabinetAt(at)
        if st.lift > 1 then lifted = true end
        if st.sy < 0.97 and st.sx > 1 then squashed = true end
        if at < In[1] + 0.3 * (In[2] - In[1]) then top = math.max(top, st.lift) end
      end
      assert.is_true(lifted and squashed)
      -- It falls: higher at its start than later.
      assert.is_true(run:cabinetAt(In[1]).lift > run:cabinetAt(In[1] + 0.5 * (In[2] - In[1])).lift)
      local rest = run:cabinetAt(In[2])
      assert.is_true(near(rest.lift, 0) and near(rest.sy, 1) and near(rest.sx, 1))
      -- At rest (the lever up, no shake), the cabinet and its lever centered on the body's middle.
      local at = JACK.Open.Lever.Time[2]
      run:Draw(at)
      local l, r, b, tp = box(run.slot)
      local ll, lr, lb, lt = box(run.lever)
      l, r, b, tp = math.min(l, ll), math.max(r, lr), math.min(b, lb), math.max(tp, lt)
      assert.is_true(near((l + r) / 2, CX, 0.5) and near((b + tp) / 2, CY, 0.5), (l + r) / 2 .. " " .. (b + tp) / 2)
      assert.is_true(near(run.cs, 200), run.cs)
      run:Release()
    end)

    it("sizes the cabinet by Size, at most MaxShare of a small bag's least side", function()
      local run = jackpot:Begin(panelOn(nil, 1, nil, 300, 150), "Open")
      assert.is_true(near(run.cs, 0.6 * 150), run.cs)
      run:Release()
      run = jackpot:Begin(panelOn(nil, nil, nil, 600, 1000), "Open")
      assert.is_true(near(run.cs, 200), run.cs)
      run:Release()
    end)

    it("yanks the lever down about its pivot and springs it back with a wobble past upright", function()
      local run = jackpot:Begin(panelOn(), "Open")
      local Lv = JACK.Open.Lever
      local function lever(at)
        run:Draw(at)
        local hx, hy = pointOf(run.lever, Lv.Hub[1], Lv.Hub[2])
        local px, py = canvasAt(run, at, Lv.Pivot[1], Lv.Pivot[2])
        -- The arm's way up the art, from its foot to its top: its angle from upright, toward the outer side positive.
        local tx, ty = pointOf(run.lever, 0.5, 0)
        local fx, fy = pointOf(run.lever, 0.5, 1)
        return math.deg(math.atan2(tx - fx, ty - fy)), hx - px, hy - py
      end
      for _, at in ipairs({ 0.02, 0.06, 0.1, 0.15, 0.2, 0.27 }) do
        local _, dx, dy = lever(at)
        assert.is_true(near(dx, 0, 1e-6) and near(dy, 0, 1e-6), at .. " hub off its pivot " .. dx .. " " .. dy)
      end
      assert.is_true(near(lever(Lv.Time[1]), 0, 1e-6))
      local most, least = -math.huge, math.huge
      for at = Lv.Time[1], Lv.Time[2], 0.001 do
        local a = run:leverAt(at)
        most, least = math.max(most, a), math.min(least, a)
      end
      -- Drawn at its angle where the cabinet is not squashed.
      assert.is_true(near(lever(0.2), run:leverAt(0.2), 1e-6))
      assert.is_true(near(most, Lv.Swing, 0.5), most)
      assert.is_true(least < -5, least)
      assert.is_true(near(lever(Lv.Time[2]), 0, 1e-6))
      assert.is_true(near(lever(0.6), 0, 1e-6))
      run:Release()
    end)

    it("draws the reels under the cabinet, cropped to their windows, following its every move", function()
      local run = jackpot:Begin(panelOn(), "Open")
      local W, n = JACK.Open.Cabinet.Window, #JACK.Open.Reels.Stops
      local gap = JACK.Open.Reels.Gap
      local rw = (W[3] - W[1] - (n - 1) * gap) / n
      local pad = jackpot.REEL_PAD
      local _, slotLevel = run.slot:GetDrawLayer()
      for _, at in ipairs({ 0.02, 0.07, 0.1, 0.2, 0.3, 0.5, 0.55, 0.7 }) do
        run:Draw(at)
        local st = run:cabinetAt(at)
        for i, reel in ipairs(run.reels) do
          local x0 = W[1] + (i - 1) * (rw + gap)
          local l0, t0 = run:canvas(st, x0 - pad, W[2] - pad)
          local r0, b0 = run:canvas(st, x0 + rw + pad, W[4] + pad)
          assert.is_true(reel.crisp:IsShown(), at .. " reel " .. i)
          local l, r, b, tp = box(reel.crisp)
          assert.is_true(near(l, l0) and near(r, r0) and near(b, b0) and near(tp, t0), at .. " reel " .. i)
          local _, level = reel.crisp:GetDrawLayer()
          assert.is_true(level < slotLevel)
          local _, blurLevel = reel.blur:GetDrawLayer()
          assert.is_true(blurLevel < slotLevel)
          assert.are.equal("REPEAT", reel.crisp._wrapV)
          assert.are.equal("CLAMP", reel.crisp._wrapH)
        end
        local l, r, b, tp = box(run.slot)
        local l0, t0 = run:canvas(st, 0, 0)
        local r0, b0 = run:canvas(st, 1, 1)
        assert.is_true(near(l, l0) and near(r, r0) and near(b, b0) and near(tp, t0), at .. " slot")
      end
      run:Release()
    end)

    it("spins the reels at Speed, each stopping at its stop on the jackpot symbol with an overshoot and a clunk",
      function()
      local run = jackpot:Begin(panelOn(), "Open")
      local Rl = JACK.Open.Reels
      local j = Rl.Jackpot - 1
      for i, ts in ipairs(Rl.Stops) do
        local p1, p2 = run:reelAt(i, 0.05), run:reelAt(i, 0.1)
        assert.is_true(near(p1 - p2, Rl.Speed * 0.05, 1e-6), "reel " .. i .. " " .. (p1 - p2))
        -- Past the symbol at its stop (the overshoot), back on it after.
        assert.is_true(near(run:reelAt(i, ts), j - Rl.Bounce, 1e-6), i .. " " .. run:reelAt(i, ts))
        assert.is_true(near(run:reelAt(i, ts + jackpot.SETTLE), j, 1e-6))
        assert.is_true(near(run:reelAt(i, 0.7), j, 1e-6))
        -- The jackpot symbol in the window's middle at rest.
        run:Draw(0.7)
        local v0, v1 = spanV(run.reels[i].crisp)
        local mid = ((v0 + v1) / 2) % 1
        assert.is_true(near(mid, (j + 0.5) / Rl.Symbols, 1e-6), i .. " " .. mid)
        -- A clunk: the cabinet jolts as it stops.
        local off = 0
        for at = ts, ts + 0.05, 0.002 do
          off = math.max(off, math.abs(run:cabinetAt(at).x - run:cabinetAt(ts).x))
        end
        assert.is_true(off > 0.5, "clunk " .. i)
      end
      run:Release()
    end)

    it("crossfades each reel from its blurred strip to its crisp one by time as it slows", function()
      local run = jackpot:Begin(panelOn(), "Open")
      local Rl = JACK.Open.Reels
      for i, ts in ipairs(Rl.Stops) do
        local reel = run.reels[i]
        local tb = ts - jackpot.BRAKE
        run:Draw(tb - 0.01)
        assert.is_true(near(seen(reel.blur), 1, 1e-6) and near(seen(reel.crisp), 1, 1e-6), i)
        run:Draw(tb + jackpot.FADE_TIME / 2)
        assert.is_true(near(seen(reel.blur), 0.5, 0.02), i .. " " .. seen(reel.blur))
        run:Draw(tb + jackpot.FADE_TIME)
        assert.is_true(seen(reel.blur) < 1e-6)
        assert.is_true(near(seen(reel.crisp), 1, 1e-6))
      end
      run:Release()
    end)

    it("wraps each reel's strip without a jump: the symbol's place moves smoothly, its art repeating down", function()
      local run = jackpot:Begin(panelOn(), "Open")
      local Rl = JACK.Open.Reels
      local most = Rl.Speed * 0.0005 + 1e-9
      for i = 1, #Rl.Stops do
        local was, wasV
        for at = 0, 0.7, 0.0005 do
          local p = run:reelAt(i, at)
          run:Draw(at)
          local v0 = run.reels[i].crisp:IsShown() and spanV(run.reels[i].crisp) or nil
          if was and v0 and wasV then
            assert.is_true(math.abs(p - was) <= most, string.format("reel %d at %.4f jumped %.4f", i, at, p - was))
            assert.is_true(math.abs(v0 - wasV) <= most / Rl.Symbols + 1e-9, string.format("reel %d art at %.4f", i, at))
          end
          was, wasV = p, v0
        end
      end
      run:Release()
    end)

    it("flashes a gold glow in the windows at the jackpot, its attack and decay each at least FADE_TIME", function()
      local run = jackpot:Begin(panelOn(), "Open")
      local J = JACK.Open.Jackpot.Time
      local FT = jackpot.FADE_TIME
      local c = run.glowColor[4]
      run:Draw(J[1])
      assert.is_true(seen(run.glow) < 1e-6)
      run:Draw(J[1] + FT / 2)
      assert.is_true(near(seen(run.glow) / c, 0.5, 0.02), seen(run.glow) / c)
      run:Draw(J[1] + FT)
      assert.is_true(near(seen(run.glow) / c, 1, 1e-6))
      run:Draw(J[2] + FT / 2)
      assert.is_true(near(seen(run.glow) / c, math.min(0.5, 1 - (J[2] + FT / 2 - 0.62) / 0.18), 0.02), seen(run.glow) / c)
      run:Draw(J[2] + FT)
      assert.is_true(seen(run.glow) < 1e-6)
      -- Over the windows, under the cabinet's bezels.
      local _, gl = run.glow:GetDrawLayer()
      local _, sl = run.slot:GetDrawLayer()
      assert.is_true(gl < sl)
      run:Release()
    end)

    it("chases its bulbs, a crossfade of two layers, faster at the jackpot; the cabinet shakes and hops for joy",
      function()
      local run = jackpot:Begin(panelOn(), "Open")
      local J = JACK.Open.Jackpot.Time
      local ca, cb = run.bulbColor[4], run.bulbColor[4]
      local function levels(at)
        run:Draw(at)
        return seen(run.bulbs) / ca, seen(run.bulbsB) / cb
      end
      -- A crossfade: as one rises the other falls, their sum the same.
      local sum0
      for at = 0.3, 0.45, 0.01 do
        local a, b = levels(at)
        sum0 = sum0 or a + b
        assert.is_true(near(a + b, sum0, 1e-6), at)
      end
      local function flips(t0, t1)
        local n, was = 0, nil
        for at = t0, t1, 0.002 do
          local a, b = levels(at)
          local now = a > b
          if was ~= nil and now ~= was then n = n + 1 end
          was = now
        end
        return n / (t1 - t0)
      end
      assert.is_true(flips(J[1] + jackpot.FADE_TIME, J[2]) > 1.5 * flips(0.2, J[1]))
      local hop, shook = 0, false
      for at = J[1], J[2], 0.002 do
        local st = run:cabinetAt(at)
        hop = math.max(hop, st.lift)
        if math.abs(st.shake) > 1 then shook = true end
      end
      assert.is_true(hop > 0.5 * JACK.Open.Jackpot.Hop * run.cs and shook, hop)
      assert.is_true(near(run:cabinetAt(J[2] + jackpot.FADE_TIME).lift, 0))
      run:Release()
    end)

    it("bursts a fountain of coins from the tray, flipping by frames, never turned, faded by time", function()
      local run = jackpot:Begin(panelOn(), "Open")
      local Cn, Tr = JACK.Open.Coins, JACK.Open.Cabinet.Tray
      assert.are.equal(Cn.Count, #run.coins)
      local FT = jackpot.FADE_TIME
      for i, c in ipairs(run.coins) do
        local st = run:cabinetAt(c.born)
        local x0, y0 = run:canvas(st, Tr[1], Tr[2])
        local x1, y1 = run:canvas(st, Tr[3], Tr[4])
        assert.is_true(c.x0 >= x0 - 1e-6 and c.x0 <= x1 + 1e-6 and c.y0 <= y0 + 1e-6 and c.y0 >= y1 - 1e-6, i)
        assert.is_true(c.born >= JACK.Open.Jackpot.Time[1] - 1e-9)
        assert.is_true(c.vy > 0, "up out of the tray")
        local frames = {}
        for at = c.born, c.stop, 0.01 do
          run:Draw(at)
          if c.texture:IsShown() then
            assert.is_true(upright(c.texture), i .. " turned at " .. at)
            local u0, u1 = spanU(c.texture)
            assert.is_true(near(u1 - u0, 1 / Cn.Frames, 1e-9))
            frames[math.floor(u0 * Cn.Frames + 0.5)] = true
          end
        end
        local n = 0
        for _ in pairs(frames) do n = n + 1 end
        assert.is_true(n >= 2, i .. " flipped through " .. n)
        -- In over FADE_TIME, out over the FADE_TIME before its path ends.
        local own = c.color[4]
        run:Draw(c.born + FT / 2)
        assert.is_true(near(seen(c.texture) / own, 0.5, 0.02))
        run:Draw(c.stop - FT / 2)
        assert.is_true(near(seen(c.texture) / own, 0.5, 0.02), i .. " " .. seen(c.texture) / own)
        run:Draw(c.stop + 1e-4)
        assert.is_true(seen(c.texture) < 1e-6)
      end
      run:Release()
    end)

    it("ties every glint to its host: none twinkles past its coin or the cabinet it lies on (review 4)", function()
      for _, which in ipairs({ "test", "shipped" }) do
        if which == "test" then theme(copy(JACK)) else shipped() end
        for _, size in ipairs({ { 600, 400, 1 }, { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
          local run = jackpot:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Open")
          local coinGlints = 0
          for at = 0, run.clear, 0.005 do
            run:Draw(at)
            local cab = run:cabinetAt(at).alpha
            for i, g in ipairs(run.glints) do
              local a = seen(g.texture) / g.color[4]
              local host = g.coin and run:coinAt(g.coin, at).alpha or cab
              if g.coin then coinGlints = coinGlints + 1 end
              assert.is_true(a <= host + 1e-6, string.format("%s %s glint %d at %.3f: %.3f over its host's %.3f",
                which, size[2], i, at, a, host))
            end
          end
          assert.is_true(coinGlints > 0)
          run:Release()
        end
      end
    end)

    it("ends every coin's path where it would leave the body grown by Margin, never cut, even at Margin 0", function()
      local s = copy(JACK)
      s.Open.Margin = 0
      s.Open.Coins.Life = { 1.5, 2 }
      theme(s)
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 600, 400, 1 } }) do
        local run = jackpot:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Open")
        local ended = 0
        for _, c in ipairs(run.coins) do
          if c.stop < c.born + c.life - 1e-6 then ended = ended + 1 end
          for at = c.born, c.stop + 0.01, 0.002 do
            run:Draw(at)
            if c.texture:IsShown() then
              within(c.texture, L, L + size[2], T - size[1], T, "coin at " .. at)
            end
          end
        end
        assert.is_true(ended > 0, "some path ended at the edge")
        run:Release()
      end
    end)

    it("pays the bag's art out of the tray to the body's rect, overshooting within Margin and settling", function()
      local run = jackpot:Begin(panelOn(), "Open")
      local P, Tr = JACK.Open.Payout, JACK.Open.Cabinet.Tray
      run:Draw(P.Time[1] + 0.001)
      local l, r, b, tp = box(run.bag)
      local st = run:cabinetAt(P.Time[1])
      local tx0, ty0 = run:canvas(st, Tr[1], Tr[2])
      local tx1, ty1 = run:canvas(st, Tr[3], Tr[4])
      assert.is_true(r - l < 0.5 * run.cs and near((l + r) / 2, (tx0 + tx1) / 2, 2) and near((b + tp) / 2, (ty0 + ty1) / 2, 2),
        string.format("%.1f %.1f %.1f %.1f", l, r, b, tp))
      local over = 0
      for at = P.Time[1], P.Time[2], 0.002 do
        run:Draw(at)
        local l2, r2, b2, t2 = box(run.bag)
        over = math.max(over, r2 - R, L - l2, t2 - T, B - b2)
      end
      assert.is_true(over > 1 and over <= JACK.Open.Margin + 1e-6, over)
      -- Held to a Margin smaller than it would overshoot.
      local s = copy(JACK)
      s.Open.Margin = 2
      theme(s)
      local tight = jackpot:Begin(panelOn(), "Open")
      local most = 0
      for at = P.Time[1], P.Time[2], 0.002 do
        local l2, r2, b2, t2 = tight:payRect(at)
        most = math.max(most, r2 - R, L - l2, t2 - T, B - b2)
      end
      assert.is_true(most > 1 and most <= 2 + 1e-6, most)
      tight:Release()
      run:Draw(P.Time[2])
      l, r, b, tp = box(run.bag)
      assert.is_true(near(l, L) and near(r, R) and near(b, B) and near(tp, T))
      local _, bl = run.bag:GetDrawLayer()
      local _, sl = run.slot:GetDrawLayer()
      assert.is_true(bl > sl)
      run:Release()
    end)

    it("draws the bag's own art where it lies at rest, tiled at Tile, the right way round on either side", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = jackpot:Begin(panelOn(side), "Open")
        run:Draw(0.85)
        local _, u, v, d = cornerAt(run.bag, L, T)
        local _, u2, v2, d2 = cornerAt(run.bag, R, B)
        assert.is_true(d < 1e-6 and d2 < 1e-6)
        -- Never flipped: its left on the screen is its art's left, on either side.
        assert.is_true(near(u, 0) and near(v, 0) and near(u2, 400 / 200) and near(v2, 600 / 200), side)
        assert.are.equal("REPEAT", run.bag._wrapH)
        run:Release()
      end
    end)

    it("fades the bag in from the tray over FADE_TIME and out over Away, the cabinet shrinking away behind it", function()
      local run = jackpot:Begin(panelOn(), "Open")
      local O = JACK.Open
      local FT = jackpot.FADE_TIME
      run:Draw(O.Payout.Time[1] + FT / 2)
      assert.is_true(near(seen(run.bag), 0.5, 0.02))
      run:Draw((O.Away[1] + O.Away[2]) / 2)
      assert.is_true(near(seen(run.bag), 0.5, 0.02))
      run:Draw(O.Away[2])
      assert.is_true(seen(run.bag) < 1e-6)
      local Out = O.Cabinet.Out
      run:Draw(Out[1] - 0.001)
      local before = area(run.slot)
      run:Draw((Out[1] + Out[2]) / 2)
      assert.is_true(near(seen(run.slot), 0.5, 0.02) and area(run.slot) < 0.9 * before)
      run:Draw(Out[2])
      assert.is_true(seen(run.slot) < 1e-6 and seen(run.lever) < 1e-6 and seen(run.reels[1].crisp) < 1e-6)
      run:Release()
    end)

    it("twinkles glints in the burst and on the coins, and keeps the celebration on into the linger", function()
      local run = jackpot:Begin(panelOn(), "Open")
      assert.are.equal(JACK.Open.Jackpot.Glints, #run.glints)
      for i, a in ipairs(strongest(run, run.glints, 0, run.clear, 0.004)) do
        assert.is_true(a / run.glints[i].color[4] > 0.5, i)
      end
      run:Draw(JACK.Open.Reveal[2] + 0.06)
      local flying = 0
      for _, c in ipairs(run.coins) do
        if c.texture:IsShown() and alpha(c.texture) > 0 then flying = flying + 1 end
      end
      assert.is_true(flying > 0)
      run:Linger()
      assert.is_true(jackpot.living[run] == true)
      for _ = 1, math.ceil((run.clear - run.elapsed) / 0.01) + 2 do step(0.01) end
      assert.is_true(run.released)
    end)

    it("stays inside the body grown by Margin, moving smoothly, every quad the right way round, on either side and "
      .. "at a scale", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, sc in ipairs({ 1, 0.7 }) do
          local run = jackpot:Begin(panelOn(side, sc), "Open")
          for at = 0, run.clear, 0.005 do
            run:Draw(at)
            inside(run, 600 * sc, 400 * sc, 100 * sc, side .. " " .. sc .. " " .. at)
          end
          smooth(run, 0, run.clear, 0.0005, 3, side .. " " .. sc)
          run:Release()
        end
      end
    end)

    it("draws the mirror image on a panel on the left of the screen", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        seeded()
        local right = jackpot:Begin(panelOn("RIGHT"), phase)
        seeded()
        local left = jackpot:Begin(panelOn("LEFT"), phase)
        for _, at in ipairs({ 0.05, 0.2, 0.3, 0.45, 0.55, 0.7, 0.9 }) do
          right:Draw(at)
          left:Draw(at)
          assert.are.same(shapes(right, false), shapes(left, true, CX), phase .. " " .. at)
        end
        right:Release()
        left:Release()
      end
    end)
  end)

  describe("blown up by a goblin rocket, raining gold", function()
    it("fades the panel over Vanish and hides it at Hide", function()
      local run = jackpot:Begin(panelOn(), "Close")
      assert.are.equal(1, run:Raise(0.1))
      assert.is_true(near(run:Raise(0.21), 1 - smoothstep(0.12, 0.3, 0.21)))
      assert.are.equal(0, run:Raise(0.3))
      run:Release()
    end)

    it("lays the body's art over the panel over In, as cells that tile it exactly, each where it lies", function()
      local run = jackpot:Begin(panelOn(), "Close")
      run:Draw(JACK.Close.Body.In[1] + jackpot.FADE_TIME / 2)
      assert.is_true(near(seen(run.cells[1].texture), 0.5, 0.02))
      run:Draw(0.2)
      local sum = 0
      for _, c in ipairs(run.cells) do
        local t = c.texture
        assert.is_true(t:IsShown())
        within(t, L, R, B, T, "cell")
        sum = sum + area(t)
        for k, p in ipairs(corners(t)) do
          local uv = { t:GetTexCoord() }
          assert.is_true(near(uv[2 * k - 1], (p[1] - L) / 200, 1e-6) and near(uv[2 * k], (T - p[2]) / 200, 1e-6))
        end
      end
      assert.is_true(near(sum, 400 * 600, 1e-3), sum)
      assert.is_true(#run.cells > 4 and #run.cells <= jackpot.MAX_CELLS)
      run:Release()
    end)

    it("cuts one cell for a body of nothing, and no more than MAX_CELLS", function()
      for _, size in ipairs({ { 0, 400 }, { 600, 0 }, { 0, 0 } }) do
        local run = jackpot:Begin(bodyOn("RIGHT", size[1], size[2]), "Close")
        assert.are.equal(1, #run.cells)
        run:Release()
      end
      local s = copy(JACK)
      s.Close.Body.Cell = 10
      theme(s)
      local run = jackpot:Begin(bodyOn("RIGHT", 1000, 458), "Close")
      assert.is_true(#run.cells <= jackpot.MAX_CELLS and #run.cells >= 0.8 * jackpot.MAX_CELLS, #run.cells)
      run:Release()
    end)

    it("streaks a rocket in from the outer top corner, faded in by time, wobbling, its nose on the body's middle "
      .. "as it hits", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = jackpot:Begin(panelOn(side), "Close")
        local Rk = JACK.Close.Rocket
        local own = run.rocketColor[4]
        local r0 = Rk.Time[1]
        run:Draw(r0)
        assert.is_true(seen(run.rocket) < 1e-6)
        run:Draw(r0 + jackpot.FADE_TIME / 2)
        assert.is_true(near(seen(run.rocket) / own, 0.5, 0.02))
        local s0 = run:rocketAt(r0)
        -- rocketAt is unmirrored, the outer side its right (drawn on the left on a mirrored panel).
        local outer = s0.x > CX
        assert.is_true(outer and s0.y > CY, side)
        local hit = run:rocketAt(run.hit)
        assert.is_true(near(hit.x, CX, 1e-6) and near(hit.y, CY, 1e-6), hit.x .. " " .. hit.y)
        assert.is_true(near(run.hit, Rk.Time[2], 1e-9))
        -- Off the way a rocket with no wobble flies, half way and a quarter way.
        local s = copy(JACK)
        s.Close.Rocket.Wobble = 0
        theme(s)
        local still = jackpot:Begin(panelOn(side), "Close")
        theme(copy(JACK))
        for _, f in ipairs({ 0.25, 0.5 }) do
          local m, n = run:rocketAt(r0 + f * (run.hit - r0)), still:rocketAt(r0 + f * (run.hit - r0))
          assert.is_true(math.sqrt((m.x - n.x) ^ 2 + (m.y - n.y) ^ 2) > 2, "wobble at " .. f)
        end
        still:Release()
        -- Its nose ahead: the art's nose end nearer the middle than its tail.
        run:Draw((r0 + run.hit) / 2)
        local nx, ny = pointOf(run.rocket, Rk.Nose, 0.5)
        local tx, ty = pointOf(run.rocket, Rk.Tail, 0.5)
        if side == "LEFT" then
          nx, ny = pointOf(run.rocket, 1 - Rk.Nose, 0.5)
          tx, ty = pointOf(run.rocket, 1 - Rk.Tail, 0.5)
        end
        assert.is_true((nx - CX) ^ 2 + (ny - CY) ^ 2 < (tx - CX) ^ 2 + (ty - CY) ^ 2, side)
        -- Its flame out of its tail, flickering.
        local fx, fy = pointOf(run.flame, side == "RIGHT" and 0 or 1, 0.5)
        assert.is_true(near(fx, tx, 1e-6) and near(fy, ty, 1e-6), side .. " flame")
        local lo, hi = math.huge, 0
        for at = r0 + 0.13, run.hit - 0.01, 0.005 do
          run:Draw(at)
          lo, hi = math.min(lo, seen(run.flame)), math.max(hi, seen(run.flame))
        end
        assert.is_true(hi - lo > 0.05)
        -- Gone over FADE_TIME after it hits, where it hit.
        run:Draw(run.hit + jackpot.FADE_TIME / 2)
        assert.is_true(near(seen(run.rocket) / own, 0.5, 0.02))
        run:Draw(run.hit + jackpot.FADE_TIME)
        assert.is_true(seen(run.rocket) < 1e-6 and seen(run.flame) < 1e-6)
        run:Release()
      end
    end)

    it("draws the rocket out, and everything after it, when it would fly faster than TRAVEL_SPEED", function()
      local s = copy(JACK)
      s.Close.Rocket.Time = { 0.04, 0.1 }
      s.Close.Blast.Time = { 0.1, 0.4 }
      s.Close.Hide, s.Close.Vanish, s.Close.Body.In = 0.1, { 0.05, 0.1 }, { 0, 0.05 }
      theme(s)
      local run = jackpot:Begin(bodyOn("RIGHT", 1000, 458), "Close")
      assert.is_true(run.hit > 0.1 + 1e-3, run.hit)
      local was = run:rocketAt(0.04)
      for at = 0.04, run.hit, 0.0005 do
        local p = run:rocketAt(at)
        assert.is_true(math.sqrt((p.x - was.x) ^ 2 + (p.y - was.y) ^ 2) <= jackpot.TRAVEL_SPEED * 0.0005 + 1e-6, at)
        was = p
      end
      local delay = run.hit - 0.1
      assert.is_true(near(run.blastFrom, 0.1 + delay) and near(run.rainFrom, s.Close.Rain.Time[1] + delay))
      for _, c in ipairs(run.cells) do assert.is_true(c.tf >= run.hit - 1e-9) end
      run:Release()
    end)

    it("bursts a flash and a shock ring at the hit, each in over FADE_TIME and out over FADE_TIME or more", function()
      local run = jackpot:Begin(panelOn(), "Close")
      local Bl = JACK.Close.Blast.Time
      local FT = jackpot.FADE_TIME
      local fo, ro = run.flashColor[4], run.ringColor[4]
      run:Draw(Bl[1])
      assert.is_true(seen(run.flash) < 1e-6 and seen(run.ring) < 1e-6)
      run:Draw(Bl[1] + FT / 2)
      assert.is_true(near(seen(run.flash) / fo, 0.5, 0.02) and near(seen(run.ring) / ro, 0.5, 0.02))
      run:Draw(Bl[1] + FT)
      assert.is_true(near(seen(run.flash) / fo, 1, 1e-6) and near(seen(run.ring) / ro, 1, 1e-6))
      run:Draw(Bl[2] - FT / 2)
      assert.is_true(seen(run.flash) / fo <= 0.5 + 0.02 and seen(run.flash) > 0)
      run:Draw(Bl[2])
      assert.is_true(seen(run.flash) < 1e-6 and seen(run.ring) < 1e-6)
      -- The ring races out.
      local was = 0
      for at = Bl[1] + 0.01, Bl[2] - 0.01, 0.01 do
        run:Draw(at)
        local l, r = box(run.ring)
        assert.is_true(r - l > was, at)
        was = r - l
        local x, y = middle(run.ring)
        assert.is_true(near(x, CX, 1e-6) and near(y, CY, 1e-6))
      end
      run:Release()
    end)

    it("flings every cell out from the blast, the nearest first, spinning and falling", function()
      local run = jackpot:Begin(panelOn(), "Close")
      local byDist = {}
      for _, c in ipairs(run.cells) do
        table.insert(byDist, { d = math.sqrt((c.mx - CX) ^ 2 + (c.my - CY) ^ 2), c = c })
        assert.is_true(c.tf >= run.hit - 1e-9)
      end
      table.sort(byDist, function(a, b) return a.d < b.d end)
      for i = 2, #byDist do
        assert.is_true(byDist[i].c.tf >= byDist[i - 1].c.tf - 1e-9)
      end
      local moved, turned, fell = 0, 0, 0
      for _, c in ipairs(run.cells) do
        local at = c.tf + 0.6 * (c.stop - c.tf)
        local pts = run:pieceAt(c, at)
        local x, y = 0, 0
        for _, p in ipairs(pts) do x, y = x + p.x / 4, y + p.y / 4 end
        if (x - c.mx) * (c.mx - CX) + (y - c.my) * (c.my - CY) > 0 then moved = moved + 1 end
        local a0 = math.atan2(c.c[3].y - c.c[1].y, c.c[3].x - c.c[1].x)
        local a1 = math.atan2(pts[3].y - pts[1].y, pts[3].x - pts[1].x)
        if math.abs(a1 - a0) > 0.05 then turned = turned + 1 end
        local late = run:pieceAt(c, c.stop - 0.001)
        local y2 = 0
        for _, p in ipairs(late) do y2 = y2 + p.y / 4 end
        if y2 < y then fell = fell + 1 end
      end
      assert.is_true(moved > 0.8 * #run.cells and turned > 0.8 * #run.cells and fell > 0.5 * #run.cells,
        moved .. " " .. turned .. " " .. fell .. " of " .. #run.cells)
      run:Release()
    end)

    it("rains gold coins from the top, flipping, landing on the bottom line, bouncing less each time, settling, "
      .. "fading by time", function()
      local run = jackpot:Begin(panelOn(), "Close")
      local Rn = JACK.Close.Rain
      assert.are.equal(Rn.Count, #run.rain)
      local FT = jackpot.FADE_TIME
      local first
      for i, c in ipairs(run.rain) do
        assert.is_true(c.born >= run.rainFrom - 1e-9)
        -- From the top, faded in there by time.
        local p = run:rainAt(c, c.born)
        assert.is_true(near(p.y + c.half, T + JACK.Close.Margin, 1e-6) or p.y + c.half <= T + JACK.Close.Margin)
        assert.is_true(p.y > T - 0.2 * 600, i)
        assert.is_true(near(run:rainAt(c, c.born + FT / 2).alpha, 0.5, 0.02))
        -- Lands on the bottom line (or the heap on it), never below.
        assert.is_true(c.rest >= B + c.half - 1e-6, i)
        if first == nil or c.land < first.land then first = c end
        local lowest, peaks, was, rising = math.huge, {}, nil, false
        for at = c.born, c.settled, 0.001 do
          local q = run:rainAt(c, at)
          lowest = math.min(lowest, q.y)
          if was and at > c.land then
            if q.y < was and rising then table.insert(peaks, was - c.rest) end
            rising = q.y > was
          end
          was = q.y
        end
        assert.is_true(lowest >= c.rest - 1e-6, i)
        -- It bounces (unless a coin landed on it first: then it stops), less each time.
        assert.is_true(#peaks >= 1 or #c.hops == 0, i .. " bounced")
        for k = 2, #peaks do assert.is_true(peaks[k] < peaks[k - 1], i .. " damped") end
        -- At rest for Settle at least (longer under coins that land on it), then faded by time.
        assert.is_true(c.fadeAt >= c.settled + Rn.Settle - 1e-9)
        assert.is_true(near(run:rainAt(c, c.settled + 0.5 * Rn.Settle).y, c.rest, 1e-9))
        assert.is_true(near(run:rainAt(c, c.fadeAt).alpha, 1, 1e-6))
        assert.is_true(near(run:rainAt(c, c.fadeAt + FT / 2).alpha, 0.5, 0.02))
        assert.is_true(run:rainAt(c, c.fadeAt + FT).alpha < 1e-6)
        -- A glint as it lands.
        run:Draw(c.land + 0.1)
        assert.is_true(seen(c.glint) > 0, i)
      end
      assert.is_true(near(first.rest, B + first.half, 1e-6))
      run:Release()
    end)

    it("stacks a raindrop only on coins at rest under it as it lands, and fades none before a coin it holds up "
      .. "(review 3)", function()
      for _, which in ipairs({ "test", "shipped" }) do
        for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
          for seed = 1, 5 do
            if which == "test" then theme(copy(JACK)) else shipped() end
            seeded(seed * 977)
            local run = jackpot:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Close")
            local stacked = 0
            for i, c in ipairs(run.rain) do
              local what = string.format("%s %s seed %d coin %d", which, size[2], seed, i)
              local floor = run.bottom + c.half
              local top = floor
              for _, u in ipairs(c.under) do
                assert.is_true(u.settled <= c.land + 1e-9, what .. " rests on a coin still bouncing")
                assert.is_true(u.gone >= c.gone - 1e-9, what .. " outlives a coin under it")
                assert.is_true(math.abs(u.x - c.x) < 0.8 * (u.half + c.half), what)
                top = math.max(top, u.rest + jackpot.HEAP * (u.half + c.half))
              end
              if c.rest > floor + 1e-6 then
                stacked = stacked + 1
                assert.is_true(#c.under > 0 and c.rest <= top + 1e-6, what .. " rests on nothing")
              end
              -- Every coin it overlaps that was at rest as it landed (and does not rest on it) is one it rests on.
              for _, o in ipairs(run.rain) do
                local onIt = false
                for _, u in ipairs(o.under) do onIt = onIt or u == c end
                if o ~= c and not onIt and o.settled <= c.land
                  and math.abs(o.x - c.x) < 0.8 * (o.half + c.half)
                  and o.rest + jackpot.HEAP * (o.half + c.half) > c.rest + 1e-6 then
                  assert.is_true(false, what .. " sinks into a coin at rest under it")
                end
              end
            end
            if which == "shipped" and size[2] == 458 then assert.is_true(stacked > 0, "a heap") end
            run:Release()
          end
        end
      end
    end)

    it("never leaves two raindrops at rest inside each other, nor a glint brighter or longer than its coin, whatever "
      .. "the Margin, Settle or Bounce, nor where the heap is at its most (second review 1 and 2, third review 1)", function()
      local pairs_, glints = 0, 0
      for _, variant in ipairs({ "shipped", "settle0", "bounce" }) do
        for _, margin in ipairs({ 40, 0 }) do
          for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 }, { 300, 220, 1 } }) do
            for seed = 1, size[2] == 458 and 10 or 20 do
              local s = copy(SHIPPED)
              s.Close.Margin = margin
              if variant == "settle0" then s.Close.Rain.Settle = 0 end
              if variant == "bounce" then s.Close.Rain.Bounce = 0.5 end
              shippedTheme(s)
              seeded(seed * 977 + margin)
              local run = jackpot:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Close")
              local what = string.format("%s m%d %s seed %d", variant, margin, size[2], seed)
              for i, c in ipairs(run.rain) do
                -- The heap no higher than its most: a coin over a spot at its most falls elsewhere along it.
                assert.is_true(c.rest <= run.bottom + c.half + jackpot.HEAP_MOST * size[1] + 1e-6,
                  string.format("%s coin %d rests %.1f up", what, i, c.rest - run.bottom))
                for j = i + 1, #run.rain do
                  local o = run.rain[j]
                  local apart = math.abs(o.rest - c.rest)
                  -- Side by side within most of a coin, at heights closer than a coin on a coin: inside each other.
                  if math.abs(o.x - c.x) < 0.8 * (o.half + c.half) and apart < jackpot.HEAP * (o.half + c.half) - 1e-6 then
                    local from, to = math.max(c.settled, o.settled), math.min(c.gone, o.gone)
                    pairs_ = pairs_ + 1
                    assert.is_true(to - from <= 0.02, string.format("%s coins %d and %d at rest inside each other for "
                      .. "%.2f s (%.1f apart)", what, i, j, to - from, o.x - c.x))
                  end
                end
                -- Its glint never stronger than its coin, nor after it.
                if c.glint and seed <= 3 then
                  for at = c.land, c.land + jackpot.GLINT_LIFE, 0.01 do
                    run:Draw(at)
                    local a = seen(c.glint) / c.glintColor[4]
                    assert.is_true(a <= run:rainAt(c, at).alpha + 1e-6, string.format("%s coin %d's glint at %.3f: %.3f "
                      .. "over %.3f", what, i, at, a, run:rainAt(c, at).alpha))
                    glints = glints + 1
                  end
                end
              end
              run:Release()
            end
          end
        end
      end
      assert.is_true(glints > 0)
    end)

    it("trails smoke behind the rocket and billows black fumes from the blast", function()
      local run = jackpot:Begin(panelOn(), "Close")
      local trail, fumes = 0, 0
      for _, p in ipairs(run.puffs) do
        if p.born < run.hit then trail = trail + 1 else fumes = fumes + 1 end
      end
      assert.is_true(trail > 0 and fumes > trail)
      for i, a in ipairs(strongest(run, run.puffs, 0, run.clear, 0.004)) do
        assert.is_true(a / run.puffs[i].color[4] > 0.5, i)
      end
      run:Release()
    end)

    it("draws every part at the panel's strength as it began", function()
      local run = jackpot:Begin(panelOn(nil, nil, 0.5), "Close")
      run:Draw(0.2)
      assert.is_true(near(seen(run.cells[1].texture), 0.5, 1e-6))
      run:Release()
    end)

    it("stays inside the body grown by Margin, moving smoothly, every quad the right way round, on either side and "
      .. "at a scale", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, sc in ipairs({ 1, 0.7 }) do
          local run = jackpot:Begin(panelOn(side, sc), "Close")
          for at = 0, run.clear, 0.005 do
            run:Draw(at)
            inside(run, 600 * sc, 400 * sc, 100 * sc, side .. " " .. sc .. " " .. at)
          end
          smooth(run, 0, run.clear, 0.0005, 3, side .. " " .. sc)
          run:Release()
        end
      end
    end)

    it("tiles the payout and the body's cells from where the panel's own fill starts (its FillRect: past a docked "
      .. "body's edge)", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local panel = panelOn(side)
          local fl, ft = side == "LEFT" and L - 37 or L - 3, T - 5
          panel.FillRect = function() return fl, ft, 400 + 40, 600 end
          local run = jackpot:Begin(panel, phase)
          local textures = {}
          if phase == "Open" then
            run:Draw(0.85)
            table.insert(textures, run.bag)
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
    it("Check clean, drawing the payout and the blown-up body at the body art's file size, as the fill tiles it, "
      .. "both sides (Tauren review 1)", function()
      local fill = GOBLIN.Panel.Fill
      assert.is_true(fill.HorizTile and fill.VertTile)
      assert.are.equal(fill.Texture, SHIPPED.Open.Payout.Texture)
      assert.are.equal(fill.Texture, SHIPPED.Close.Body.Texture)
      assert.are.equal(256, SHIPPED.Open.Payout.Tile)
      assert.are.equal(256, SHIPPED.Close.Body.Tile)
      assert.are.same({}, jackpot:Check(copy(SHIPPED), GOBLIN))
      shipped()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = jackpot:Begin(bodyOn(side, 1000, 458), phase)
          run:Draw(phase == "Open" and 0.85 or 0.15)
          local list = { run.bag }
          if phase == "Close" then
            list = {}
            for _, c in ipairs(run.cells) do table.insert(list, c.texture) end
          end
          local found = false
          -- The body's bottom right: its art never flipped, on either side.
          local fx = 1458
          for _, t in ipairs(list) do
            local _, u, v, d = cornerAt(t, fx, -100)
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

    it("end every debris path at the body grown by Margin, fading evenly by time before it, never invisible while it "
      .. "flies, on three sizes, both sides, Margin 0 and 40 (Tauren reviews 2 and second 1, the Troll frog's rule)",
      function()
      local FT = jackpot.FADE_TIME
      for _, margin in ipairs({ false, 0 }) do
        local s = copy(SHIPPED)
        if margin then s.Close.Margin = margin end
        shippedTheme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 300, 220, 1 }, { 1000, 458, 1 } }) do
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            local run = jackpot:Begin(bodyOn(side, size[1], size[2], size[3]), "Close")
            local m = s.Close.Margin * size[3]
            local what = string.format("%s %s m %s", size[2], side, tostring(margin))
            local own = run.cells[1].color[4]
            for i, c in ipairs(run.cells) do
              assert.is_true(c.stop <= c.tf + c.life + 1e-9, what)
              -- Its path itself (not only what is drawn) inside until it ends: every corner, a unit for the steps it is
              -- found in.
              for at = c.tf, c.stop, 0.004 do
                for _, p in ipairs(run:pieceAt(c, at)) do
                  assert.is_true(p.x >= L - m - 1 and p.x <= L + size[2] + m + 1 and p.y >= 900 - size[1] - m - 1
                    and p.y <= 900 + m + 1, string.format("%s cell %d's path at %.3f: %.1f, %.1f", what, i, at, p.x, p.y))
                end
              end
              -- At full strength for FADE_TIME at least once flung (or all its life, when it is that short).
              assert.is_true(c.stop - c.tf >= math.min(c.life, 2 * FT) - 1e-6, what .. " cell " .. i)
              for at = c.tf, c.stop + 0.004, 0.004 do
                run:Raise(at)
                local t = c.texture
                if t:IsShown() then
                  within(t, L - m, L + size[2] + m, 900 - size[1] - m, 900 + m, what .. " " .. at)
                end
                local want = clamp((c.stop - at) / FT, 0, 1)
                assert.is_true(near(seen(t) / own, want, 1e-6), string.format("%s cell %d at %.3f: %.3f, not %.3f", what,
                  i, at, seen(t) / own, want))
              end
            end
            run:Release()
          end
        end
      end
    end)

    it("end each piece's path where a circle round it (to its farthest corner) would leave the body grown by Margin, "
      .. "worked out at once, not stepped (review 6)", function()
      local times = {}
      for _, margin in ipairs({ false, 0 }) do
        local s = copy(SHIPPED)
        if margin then s.Close.Margin = margin end
        shippedTheme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 300, 220, 1 }, { 1000, 458, 1 } }) do
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            local clock = os.clock()
            local run = jackpot:Begin(bodyOn(side, size[1], size[2], size[3]), "Close")
            clock = os.clock() - clock
            if side == "RIGHT" then
              table.insert(times, string.format("%s m %s: %.2f ms", size[2], tostring(margin), clock * 1000))
            end
            local m = s.Close.Margin * size[3]
            local xl, xr, yb, yt = L - m, L + size[2] + m, 900 - size[1] - m, 900 + m
            for i, c in ipairs(run.cells) do
              local r = 0
              for _, p in ipairs(c.c) do r = math.max(r, math.sqrt((p.x - c.mx) ^ 2 + (p.y - c.my) ^ 2)) end
              if c.k > 0 and c.byCircle then
                for at = c.tf, c.stop, 0.004 do
                  local x, y = 0, 0
                  for _, p in ipairs(run:pieceAt(c, at)) do x, y = x + p.x / 4, y + p.y / 4 end
                  assert.is_true(x >= xl + r - 1e-6 and x <= xr - r + 1e-6 and y >= yb + r - 1e-6 and y <= yt - r + 1e-6,
                    string.format("%s %s m %s cell %d at %.3f", size[2], side, tostring(margin), i, at))
                end
              elseif c.k == 0 then
                -- Thrown not at all: it shrinks and turns where it lay, inside, all its life.
                assert.is_true(near(c.stop, c.tf + c.life, 1e-9))
              end
            end
            run:Release()
          end
        end
      end
      print("Begin of a close: " .. table.concat(times, "; "))
    end)

    it("fling the cells on the body's border too, at a small Margin, their way found from their corners (second "
      .. "review 3)", function()
      for _, margin in ipairs({ 20, 0 }) do
        local s = copy(SHIPPED)
        s.Close.Margin = margin
        shippedTheme(s)
        for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
          local run = jackpot:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Close")
          local flying = 0
          for _, c in ipairs(run.cells) do
            if c.k > 0.02 then flying = flying + 1 end
          end
          assert.is_true(flying >= 0.9 * #run.cells, string.format("m %d %s: %d of %d fly", margin, size[2], flying,
            #run.cells))
          run:Release()
        end
      end
    end)

    it("fade every part over several frames at 60 and 30 a second, both sizes and sides, each part on its own, "
      .. "nothing left out (Tauren third and fourth reviews, Troll review 2)", function()
      shipped()
      local report = {}
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, phase in ipairs({ "Open", "Close" }) do
            for _, fps in ipairs({ 60, 30 }) do
              local worst = 0
              for _, offset in ipairs({ 0, 0.37, 0.71 }) do
                local run = jackpot:Begin(bodyOn(side, size[1], size[2], size[3]), phase)
                local own = run:owns()
                local function share(t)
                  local out = across(t)
                  for i = 1, #out do out[i] = out[i] / math.max(own[t] or 1, 1e-9) end
                  return out
                end
                -- A part may only switch on or off while no wider than a frame's travel (a reel's strip as it
                -- wraps; a quad growing out of nothing).
                local travel = jackpot.TRAVEL_SPEED * size[3] / fps + 1e-6
                local was, wide = {}, {}
                local panelWas
                for at = offset / fps, run.clear + 1 / fps, 1 / fps do
                  -- The panel's own alpha (HeraldHooks sets the panel's to it: its tabs and feather have nothing else
                  -- over them; review 2).
                  local panelNow = run:Draw(at)
                  if panelWas ~= nil then
                    worst = math.max(worst, math.abs(panelNow - panelWas))
                    assert.is_true(math.abs(panelNow - panelWas) <= 0.35 + 1e-9, string.format("%s %s %s %d fps the "
                      .. "panel at %.4f: %.3f to %.3f", size[2], side, phase, fps, at, panelWas, panelNow))
                  end
                  panelWas = panelNow
                  for _, t in ipairs(run.taken) do
                    local a = t:IsShown() and share(t) or { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
                    local wd = 0
                    if t:IsShown() then
                      local l, r, b, tp = box(t)
                      wd = math.min(r - l, tp - b)
                    end
                    local before = was[t] or { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
                    local switched = (math.max(unpack(a)) > 0) ~= (math.max(unpack(before)) > 0)
                    local narrow = switched and math.min(wd > 0 and wd or math.huge,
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

    it("stay inside a small bag and a full one grown by Margin, smoothly, both sides, both phases; Margin 0 too",
      function()
      local H = shipped()
      local report = {}
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 } }) do
        local h, w, sc = size[1], size[2], size[3]
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, phase in ipairs({ "Open", "Close" }) do
            local run = jackpot:Begin(bodyOn(side, h, w, sc), phase)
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
      local s = copy(SHIPPED)
      s.Open.Margin, s.Close.Margin = 0, 0
      shippedTheme(s)
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 300, 220, 1 }, { 1000, 458, 1 } }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, phase in ipairs({ "Open", "Close" }) do
            local run = jackpot:Begin(bodyOn(side, size[1], size[2], size[3]), phase)
            for at = 0, run.clear, 0.004 do
              run:Draw(at)
              inside(run, size[1], size[2], 0, "m0 " .. size[2] .. " " .. side .. " " .. phase .. " " .. at)
            end
            run:Release()
          end
        end
      end
    end)

    it("bring the bag to rest by Reveal's start and keep everything travelling within TRAVEL_SPEED, small and full",
      function()
      local H = shipped()
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 } }) do
        local most = jackpot.TRAVEL_SPEED * size[3]
        local run = jackpot:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Open")
        assert.is_true(run.payEnd <= H.Open.Reveal[1] + 1e-9, size[2] .. " " .. run.payEnd)
        local l, r, b, tp = run:payRect(H.Open.Reveal[1])
        assert.is_true(near(l, L) and near(r, L + size[2]) and near(tp, T) and near(b, T - size[1]))
        local dt = 0.0005
        local was = { run:payRect(H.Open.Payout.Time[1]) }
        for at = H.Open.Payout.Time[1], run.payEnd, dt do
          local now = { run:payRect(at) }
          for _, k in ipairs({ { 1, 3 }, { 1, 4 }, { 2, 3 }, { 2, 4 } }) do
            local d = math.sqrt((now[k[1]] - was[k[1]]) ^ 2 + (now[k[2]] - was[k[2]]) ^ 2)
            assert.is_true(d <= most * dt + 1e-6, size[2] .. " payout corner at " .. at)
          end
          was = now
        end
        for _, c in ipairs(run.coins) do
          local p0 = run:coinAt(c, c.born)
          for at = c.born + dt, c.stop, dt * 4 do
            local p = run:coinAt(c, at)
            assert.is_true(math.sqrt((p.x - p0.x) ^ 2 + (p.y - p0.y) ^ 2) <= most * dt * 4 + 1e-6, "coin")
            p0 = p
          end
        end
        run:Release()
        run = jackpot:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Close")
        local r0 = run:rocketAt(H.Close.Rocket.Time[1])
        for at = H.Close.Rocket.Time[1] + dt, run.hit, dt do
          local p = run:rocketAt(at)
          assert.is_true(math.sqrt((p.x - r0.x) ^ 2 + (p.y - r0.y) ^ 2) <= most * dt + 1e-6, "rocket at " .. at)
          r0 = p
        end
        for _, c in ipairs(run.cells) do
          local function mid(at)
            local x, y = 0, 0
            for _, p in ipairs(run:pieceAt(c, at)) do x, y = x + p.x / 4, y + p.y / 4 end
            return x, y
          end
          local x0, y0 = mid(c.tf)
          for at = c.tf + dt * 4, c.stop, dt * 4 do
            local x, y = mid(at)
            assert.is_true(math.sqrt((x - x0) ^ 2 + (y - y0) ^ 2) <= most * dt * 4 + 1e-6, "debris")
            x0, y0 = x, y
          end
        end
        for _, c in ipairs(run.rain) do
          local p0 = run:rainAt(c, c.born)
          for at = c.born + dt * 4, c.settled, dt * 4 do
            local p = run:rainAt(c, at)
            assert.is_true(math.abs(p.y - p0.y) <= most * dt * 4 + 1e-6, "rain")
            p0 = p
          end
        end
        run:Release()
      end
    end)

    it("throw the fountain's coins up out of the tray to fall clearly under gravity, ending low or at the edge, small "
      .. "and full, both sides", function()
      local H = shipped()
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 } }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          local run = jackpot:Begin(bodyOn(side, size[1], size[2], size[3]), "Open")
          local what = size[2] .. " " .. side
          for i, c in ipairs(run.coins) do
            -- Falling at the theme's gravity (not held back by the speed bound), up before it falls.
            assert.is_true(c.g >= 0.95 * H.Open.Coins.Gravity * size[3], what .. " coin " .. i .. " g " .. c.g)
            local apex = c.born + c.vy / c.g
            local atEdge = c.stop < c.born + c.life - 1e-9
            assert.is_true(apex > c.born + 0.05 and (apex < c.stop or atEdge), what .. " coin " .. i .. " never rose and fell")
            -- Its height still changing at gravity's rate after its apex: no hover.
            local d = 0.02
            for at = apex + d, c.stop - d, 0.05 do
              local y0, y1, y2 = run:coinAt(c, at - d).y, run:coinAt(c, at).y, run:coinAt(c, at + d).y
              assert.is_true(near(y2 - 2 * y1 + y0, -c.g * d * d, 1e-6), what .. " coin " .. i .. " at " .. at)
            end
            -- It ends well below where it came from (a quarter of the body down), or where its path leaves the body
            -- grown by Margin.
            local last = run:coinAt(c, c.stop)
            assert.is_true(atEdge or last.y <= c.y0 - 0.25 * size[1], string.format("%s coin %d ends %.1f below its "
              .. "tray", what, i, c.y0 - last.y))
          end
          run:Release()
        end
      end
    end)

    it("draw a hurried payout out and throw nothing faster than TRAVEL_SPEED, whatever the numbers", function()
      local s = copy(SHIPPED)
      s.Open.Payout.Time = { 0.6, 0.65 }
      s.Open.Coins.Speed = { 6000, 8000 }
      s.Close.Debris.Fly = { 6000, 8000 }
      shippedTheme(s)
      local most = jackpot.TRAVEL_SPEED
      local dt = 0.0005
      local run = jackpot:Begin(bodyOn("RIGHT", 1000, 458), "Open")
      assert.is_true(run.payEnd > 0.65 + 1e-3)
      local was = { run:payRect(0.6) }
      for at = 0.6 + dt, run.payEnd, dt do
        local now = { run:payRect(at) }
        for _, k in ipairs({ { 1, 3 }, { 1, 4 }, { 2, 3 }, { 2, 4 } }) do
          assert.is_true(math.sqrt((now[k[1]] - was[k[1]]) ^ 2 + (now[k[2]] - was[k[2]]) ^ 2) <= most * dt + 1e-6, at)
        end
        was = now
      end
      run:Release()
      -- On a body too big for its edge to slow them, as well as a full bag.
      for _, size in ipairs({ { 1000, 458 }, { 5000, 5000 } }) do
        run = jackpot:Begin(bodyOn("RIGHT", size[1], size[2]), "Open")
        for _, c in ipairs(run.coins) do
          local p0 = run:coinAt(c, c.born)
          for at = c.born + dt, c.stop, dt do
            local p = run:coinAt(c, at)
            assert.is_true(math.sqrt((p.x - p0.x) ^ 2 + (p.y - p0.y) ^ 2) <= most * dt + 1e-6, "coin " .. size[2])
            p0 = p
          end
        end
        run:Release()
        run = jackpot:Begin(bodyOn("RIGHT", size[1], size[2]), "Close")
        for _, c in ipairs(run.cells) do
          local function mid(at)
            local x, y = 0, 0
            for _, p in ipairs(run:pieceAt(c, at)) do x, y = x + p.x / 4, y + p.y / 4 end
            return x, y
          end
          local x0, y0 = mid(c.tf)
          for at = c.tf + dt, c.stop, dt do
            local x, y = mid(at)
            assert.is_true(math.sqrt((x - x0) ^ 2 + (y - y0) ^ 2) <= most * dt + 1e-6, "debris " .. size[2])
            x0, y0 = x, y
          end
        end
        run:Release()
      end
    end)

    it("show every coin, glint, puff, piece and raindrop, on a small bag and a full one, whatever the seed", function()
      shipped()
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 } }) do
        for seed = 1, 3 do
          for _, phase in ipairs({ "Open", "Close" }) do
            seeded(seed * 7919)
            local run = jackpot:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), phase)
            local lists = phase == "Open" and { coins = run.coins, glints = run.glints }
              or { puffs = run.puffs, rain = run.rain }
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

    it("keep under the cost ceiling: the close under Tauren's 164 on a full bag", function()
      shipped()
      local most = { Open = 0, Close = 0 }
      for seed = 1, 4 do
        for _, phase in ipairs({ "Open", "Close" }) do
          seeded(seed * 104729)
          local run = jackpot:Begin(bodyOn("RIGHT", 1000, 458), phase)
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
      assert.is_true(most.Open < 120 and most.Close < 164, most.Open .. " " .. most.Close)
    end)

    it("take odd numbers Check takes without error, smoothly, inside the body grown by Margin, a body of nothing too",
      function()
      local cases = {
        function(s)
          s.Open.Lever, s.Open.Reels, s.Open.Jackpot, s.Open.Coins, s.Open.Payout = nil, nil, nil, nil, nil
          s.Close.Rain, s.Close.Smoke = nil, nil
        end,
        function(s)
          s.Open.Coins.Count, s.Open.Jackpot.Glints, s.Close.Rain.Count, s.Close.Smoke.Count = 0, 0, 0, 0
          s.Open.Jackpot.Shake, s.Open.Jackpot.Hop, s.Open.Reels.Bounce, s.Open.Payout.Overshoot = 0, 0, 0, 0
          s.Close.Rocket.Wobble, s.Close.Blast.Shake, s.Close.Body.Jitter, s.Open.Lever.Swing = 0, 0, 0, 0
        end,
        function(s)
          s.Open.Margin, s.Close.Margin = 0, 0
        end,
        function(s)
          s.Open.Cabinet.Size, s.Open.Cabinet.MaxShare, s.Close.Rocket.Size, s.Close.Rocket.MaxShare = 900, 1, 900, 1
          s.Open.Coins.Size, s.Close.Rain.Size, s.Close.Smoke.Size = { 300, 400 }, { 300, 400 }, { 600, 900 }
          s.Open.Jackpot.GlintSize = { 300, 400 }
          s.Close.Blast.Size = 9
          s.Open.Lever.Swing = 170
        end,
        function(s)
          s.Open.Reels.Stops = { 0.44 }
          s.Open.Reels.Symbols, s.Open.Reels.Jackpot = 1, 1
          s.Open.Coins.Frames, s.Close.Rain.Frames = 1, 1
          s.Close.Debris.Spin, s.Close.Debris.Gravity = -2000, 0
          s.Close.Rain.Gravity = 0
        end,
        function(s)
          s.Close.Body.Cell = 4
          s.Close.Debris.Fly = { 3000, 4000 }
          s.Open.Coins.Speed = { 3000, 4000 }
          s.Open.Reels.Speed = 400
        end,
      }
      for n, change in ipairs(cases) do
        local s = copy(SHIPPED)
        change(s)
        assert.are.same({}, jackpot:Check(s, GOBLIN), n)
        shippedTheme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 30, 20, 1 }, { 0, 400, 1 }, { 600, 0, 1 }, { 0, 0, 1 } }) do
          local h, w, sc = size[1], size[2], size[3]
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            for _, phase in ipairs({ "Open", "Close" }) do
              local run = jackpot:Begin(bodyOn(side, h, w, sc), phase)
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
      local run = jackpot:Begin(panelOn(), "Close")
      run:Linger(0.2)
      assert.is_true(jackpot.living[run] == true)
      for _ = 1, math.ceil((run.clear - 0.2) / 0.01) + 2 do step(0.01) end
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)

    it("gives every texture back to the pool on Release, once", function()
      local run = jackpot:Begin(panelOn(), "Close")
      local n = #run.taken
      local before = #jackpot.pool
      run:Raise(0.7)
      run:Release()
      assert.are.equal(before + n, #jackpot.pool)
      run:Release()
      assert.are.equal(before + n, #jackpot.pool)
    end)

    it("hands a pooled texture out with no gradient, texture coordinates or corners left from its last run", function()
      for _, first in ipairs({ "Open", "Close" }) do
        local run = jackpot:Begin(panelOn(), first)
        run:Draw(0.5)
        -- Every texture handed back with a gradient on it (BetterBags' fades leave one: next/panel.lua).
        for _, t in ipairs(run.taken) do
          t:SetGradient("HORIZONTAL", { r = 1, g = 1, b = 1, a = 1 }, { r = 1, g = 1, b = 1, a = 0 })
        end
        run:Release()
        for _, phase in ipairs({ "Open", "Close" }) do
          local nxt = jackpot:Begin(panelOn(), phase)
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
      local s = copy(JACK)
      s.Close.Smoke.Colors = { "NoSuchColor" }
      theme(s)
      local function out()
        local pooled, n = {}, 0
        for _, t in ipairs(jackpot.pool) do pooled[t] = true end
        for _, r in ipairs({ jackpot:Layer():GetRegions() }) do
          if not pooled[r] then n = n + 1 end
        end
        return n
      end
      local before = out()
      assert.is_false(pcall(jackpot.Begin, jackpot, panelOn(), "Close"))
      assert.are.equal(before, out())
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = jackpot:Begin(panel, "Close")
      run:Linger(0.2)
      local other = jackpot:Begin(panelOn(), "Close")
      other:Linger(0.2)
      jackpot:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(jackpot.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      jackpot.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = jackpot:Begin(panelOn(), "Close")
      local good = jackpot:Begin(panelOn(), "Close")
      bad:Linger(0.2)
      good:Linger(0.2)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(jackpot.living[good] == true)
      jackpot.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = jackpot:Begin(panelOn(), "Close")
      run:Linger(0.2)
      jackpot:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)
end)
