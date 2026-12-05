-- wardrum_spec.lua -- ns.Wardrum (themes/next/Wardrum.lua): a Next theme's panel opening as war drum beats shake it into
-- place while timber beams slam onto its edges and iron spikes slam out of them, and closing as a giant axe cleaves it in
-- half (Panel.Wardrum; the Races - Orc theme).
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Wardrum.lua"))("BetterBags-Themes", ns)
local wardrum = ns.Wardrum

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

-- The test war drum: a Margin so roomy (400) that nothing is held in, for the exact geometry.
local WARDRUM = {
  Open = {
    Reveal = { 0.7, 0.86 },
    Away = { 0.86, 0.95 },
    Margin = 400,
    Beats = { 0.06, 0.24, 0.42, 0.6 },
    Strengths = { 0.5, 0.7, 0.8, 1 },
    Snap = 0.08,
    Body = { Texture = "Body", Color = "White", Tile = 200, Scale = 0.8, Shake = 10, Decay = 0.16, Rate = 20 },
    Beams = { Texture = "Beam", Color = "White", Width = 16, Tile = 100, Order = { 1, 1, 2, 2 }, Throw = 40 },
    Spikes = { Texture = "Spike", Color = "White", Spacing = 100, Length = 20, Width = 12, Beat = 4, Overshoot = 6,
      Stagger = 0.08 },
    Shock = { Texture = "Shock", Color = "Red", BlendMode = "ADD", Size = 300, Time = 0.3 },
    Dust = { Texture = "Dust", Colors = { "White", "Brown" }, Count = 8, Size = { 10, 20 }, Life = 0.3, Rise = 40,
      Drift = 30 },
  },
  Close = {
    Hide = 0.38,
    Vanish = { 0.2, 0.36 },
    Margin = 400,
    Split = { Texture = "Body", Color = "White", Tile = 200, In = { 0.02, 0.1 }, Rows = 6, Jag = 10, Fall = { 0.5, 1.0 },
      Gap = 30, Drop = 40, Tilt = 8 },
    Axe = { Texture = "Axe", Color = "White", Size = 200, Swing = { 0.08, 0.36 }, Cut = 0.3, Through = 0.8, Arc = 60,
      Trail = { Texture = "Trail", Color = "Gold", Width = 40, Lag = 0.06, Segments = 6 } },
    Gash = { Texture = "Gash", Color = "Gold", Width = 8 },
    Sparks = { Texture = "Spark", Colors = { "Gold" }, Count = 10, Size = { 4, 8 }, Life = 0.4, Speed = { 100, 200 },
      Gravity = 400 },
    Chips = { Texture = "Chip", Colors = { "White" }, Count = 8, Size = { 8, 12 }, Life = 0.5, Speed = { 60, 120 },
      Gravity = 500, Spin = 360 },
    Shake = { Amount = 6, Decay = 0.25, Rate = 20 },
  },
}

-- The shipped numbers: the Races - Orc theme's own Panel.Wardrum (themes/next/Orc.lua), with its palette and art.
local ORC
assert(loadfile(THEMES .. "themes/next/Orc.lua"))("BetterBags-Themes",
  { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\", RegisterNextTheme = function(t) ORC = t end })
local SHIPPED = ORC.Panel.Wardrum

-- The open's last part: everything fading by Away's end. The close's: the last chip, born by the axe's end (0.36 + 0.3),
-- lives 0.5.
local OPEN_CLEAR, CLOSE_CLEAR = 0.95, 1.16
-- The body: left 1000, top 900, 400 x 600 (to 300), its middle 1200, 600.
local L, T, B, R, CX, CY = 1000, 900, 300, 1400, 1200, 600
local WHITE, GOLD, RED, BROWN = { 1, 1, 1, 1 }, { 1, 0.8, 0.3, 1 }, { 0.9, 0.2, 0.2, 0.8 }, { 0.5, 0.35, 0.2, 1 }
local C1, C3 = 1.70158, 2.70158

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

local function outBack(x)
  x = clamp(x, 0, 1)
  return 1 + C3 * (x - 1) ^ 3 + C1 * (x - 1) ^ 2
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

-- The corner of a quad nearest a point, and its texture coordinates.
local function cornerAt(t, x, y)
  local c, uv = corners(t), { t:GetTexCoord() }
  local best, k0 = math.huge, 1
  for k = 1, 4 do
    local d = (c[k][1] - x) ^ 2 + (c[k][2] - y) ^ 2
    if d < best then best, k0 = d, k end
  end
  return c[k0], uv[2 * k0 - 1], uv[2 * k0], math.sqrt(best)
end

-- Both triangles the client draws, UL LL UR and LR UR LL, each wound the same way.
local function bothRound(t)
  local c = corners(t)
  local function cross(o, p, q)
    return (p[1] - o[1]) * (q[2] - o[2]) - (p[2] - o[2]) * (q[1] - o[1])
  end
  local a, b = cross(c[1], c[2], c[3]), cross(c[4], c[3], c[2])
  return a >= -1e-6 and b >= -1e-6
end

-- The body's pose at time t (unmirrored, the roomy fixture: nothing held in): its middle and half extents.
local function pose(O, t, s, w, h)
  local Bd = O.Body
  local n = #O.Beats
  local sc = Bd.Scale
  for k = 1, n do
    local now, was = 1 - (1 - Bd.Scale) * (1 - k / n), 1 - (1 - Bd.Scale) * (1 - (k - 1) / n)
    sc = sc + (now - was) * outBack((t - O.Beats[k]) / O.Snap)
  end
  local sx, sy = 0, 0
  for k = 1, n do
    local tau = t - O.Beats[k]
    if tau > 0 and tau < Bd.Decay then
      local v = Bd.Shake * s * O.Strengths[k] * (1 - tau / Bd.Decay) ^ 2 * math.sin(2 * math.pi * Bd.Rate * tau)
      if k % 2 == 1 then sx = sx + v else sy = sy + v end
    end
  end
  return L + w / 2 + sx, T - h / 2 + sy, w / 2 * sc, h / 2 * sc
end

describe("ns.Wardrum", function()
  local savedRandom

  local function theme(spec, palette)
    UseNextTheme({
      Palette = palette or { White = WHITE, Gold = GOLD, Red = RED, Brown = BROWN, Ember = RED, Bone = WHITE },
      Textures = { Body = "body.png", Beam = "beam.png", Spike = "spike.png", Shock = "shock.png", Dust = "dust.png",
        Axe = "axe.png", Trail = "trail.png", Gash = "gash.png", Spark = "spark.png", Chip = "chip.png" },
      Panel = { Wardrum = spec },
    })
  end

  local function panelOn(side, scale, strength, h, w)
    local s = scale or 1
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, h or 600 * s, w or 400 * s, s end,
      frame = strength and { GetAlpha = function() return strength end } or nil }
  end

  local function driver()
    return wardrum:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded()
    local seed = 11
    wardrum.Random = function()
      seed = (seed * 16807) % 2147483647
      return seed / 2147483647
    end
  end

  -- Each shown quad's corners, mirrored back when asked, sorted.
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

  -- Every corner of every shown quad inside the body (h x w from 1000, 900) grown by margin on every side; every quad
  -- wound both ways alike.
  local function inside(run, h, w, margin, what)
    for _, t in ipairs(run.taken) do
      if t:IsShown() then
        for _, p in ipairs(corners(t)) do
          assert.is_true(p[1] >= L - margin - 1e-6 and p[1] <= L + w + margin + 1e-6 and p[2] >= T - h - margin - 1e-6
            and p[2] <= T + margin + 1e-6,
            string.format("%s %s at %.3f, %.3f", what, tostring(t:GetTexture()), p[1], p[2]))
        end
        assert.is_true(bothRound(t), what .. " " .. tostring(t:GetTexture()))
      end
    end
  end

  -- No shown quad's middle moving more than most units between two draws dt apart, its strength changing by more than
  -- 0.06, or a quad more than a unit across showing or hiding at more than 0.06 of strength. Returns the largest step
  -- and strength change seen.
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
          local x, y = middle(t)
          local a = alpha(t)
          local tex = tostring(t:GetTexture())
          assert.is_true(x == x and y == y and a == a, what .. " " .. tex .. " NaN at " .. at)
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

  -- The shipped numbers, drawn with the theme's own palette and art.
  local function orcTheme(spec)
    UseNextTheme({ Palette = ORC.Palette, Textures = ORC.Textures, Panel = { Wardrum = spec } })
  end

  local function shipped()
    orcTheme(copy(SHIPPED))
    return copy(SHIPPED)
  end

  before_each(function()
    savedRandom = wardrum.Random
    seeded()
    wardrum:Init()
    theme(copy(WARDRUM))
  end)

  after_each(function()
    wardrum:Init()
    wardrum.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Wardrum.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Wardrum)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Wardrum.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Wardrum }, with.PanelEngines)
    end)
  end)

  describe("Check", function()
    it("finds nothing wrong with a whole war drum, or the shipped numbers", function()
      assert.are.same({}, wardrum:Check(copy(WARDRUM)))
      assert.are.same({}, wardrum:Check(copy(SHIPPED)))
    end)

    it("refuses design.md's first dust Life and axe Cut only as its rules say", function()
      local s = copy(SHIPPED)
      s.Open.Dust.Life = 0.5
      assert.is_true(has(wardrum:Check(s), "Panel.Wardrum.Open.Dust.Life: ends by Away's end"))
      s = copy(SHIPPED)
      s.Close.Axe.Cut = 0.16
      assert.are.same({}, wardrum:Check(s))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(WARDRUM)
      s.Open.Body.Colour = "White"
      s.Close.Axe.Trail.Wings = 2
      s.Close.Gash = 4
      s.Open.Beams = "yes"
      local problems = wardrum:Check(s)
      assert.is_true(has(problems, "Panel.Wardrum.Open.Body.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Wardrum.Close.Axe.Trail.Wings: no such part"))
      assert.is_true(has(problems, "Panel.Wardrum.Close.Gash: a table"))
      assert.is_true(has(problems, "Panel.Wardrum.Open.Beams: a table"))
      assert.are.same({ "Panel.Wardrum: a table" }, wardrum:Check(4))
    end)

    it("needs a Reveal inside the bank's second, from the last beat, a Hide, and the panel faded out by it", function()
      local s = copy(WARDRUM)
      s.Open.Reveal = { 0.7, 1.2 }
      s.Close.Hide = nil
      local problems = wardrum:Check(s)
      assert.is_true(has(problems, "Panel.Wardrum.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Wardrum.Close.Hide: more than nothing"))
      s = copy(WARDRUM)
      s.Open.Reveal = { 0.5, 0.86 }
      assert.is_true(has(wardrum:Check(s), "Panel.Wardrum.Open.Reveal: from no earlier than the last beat"))
      s = copy(WARDRUM)
      s.Close.Vanish = { 0.1, 0.5 }
      assert.is_true(has(wardrum:Check(s), "Panel.Wardrum.Close.Vanish: ends by Hide"))
    end)

    it("needs beats ascending from 0, strengths as many from 0 to 1, a snap each done by Reveal's start", function()
      local s = copy(WARDRUM)
      s.Open.Beats = { 0.2, 0.1 }
      s.Open.Strengths = { 0.5, 1.5 }
      local problems = wardrum:Check(s)
      assert.is_true(has(problems, "Panel.Wardrum.Open.Beats: times from 0, each later than the one before"))
      assert.is_true(has(problems, "Panel.Wardrum.Open.Strengths: shares from 0 to 1"))
      s = copy(WARDRUM)
      s.Open.Beats = { -0.1, 0.2 }
      assert.is_true(has(wardrum:Check(s), "Panel.Wardrum.Open.Beats: times from 0"))
      s = copy(WARDRUM)
      s.Open.Beats = {}
      assert.is_true(has(wardrum:Check(s), "Panel.Wardrum.Open.Beats: times from 0"))
      s = copy(WARDRUM)
      s.Open.Strengths = { 1, 1 }
      assert.is_true(has(wardrum:Check(s), "Panel.Wardrum.Open.Strengths: one for each beat"))
      s = copy(WARDRUM)
      s.Open.Snap = 0.01
      assert.is_true(has(wardrum:Check(s), "Panel.Wardrum.Open.Snap: at least " .. wardrum.MIN_SPAN))
      s = copy(WARDRUM)
      s.Open.Snap = 0.2
      assert.is_true(has(wardrum:Check(s), "Panel.Wardrum.Open.Snap: every beat snapped by Reveal's start"))
      s = copy(WARDRUM)
      s.Open.Beats, s.Open.Strengths, s.Open.Snap = nil, nil, nil
      problems = wardrum:Check(s)
      assert.is_true(has(problems, "Panel.Wardrum.Open.Beats: times from 0"))
      assert.is_true(has(problems, "Panel.Wardrum.Open.Strengths: shares from 0 to 1"))
      assert.is_true(has(problems, "Panel.Wardrum.Open.Snap: more than nothing"))
    end)

    it("needs every window, range, count and size a run reads", function()
      local s = copy(WARDRUM)
      s.Open.Body.Scale = 0
      s.Open.Body.Rate = -1
      s.Open.Beams.Width = 0
      s.Open.Beams.Order = { 1, 1, 2 }
      s.Open.Spikes.Spacing = 0
      s.Open.Spikes.Beat = 1.5
      s.Open.Shock.Size = 0
      s.Open.Dust.Count = 0
      s.Open.Dust.Size = { 0, 2 }
      s.Open.Dust.Colors = { 3 }
      s.Open.Margin = -1
      s.Close.Split.Rows = 0
      s.Close.Split.Jag = -3
      s.Close.Split.Tilt = 50
      s.Close.Axe.Through = 1.5
      s.Close.Axe.Trail.Segments = 0.5
      s.Close.Axe.Trail.Color = 4
      s.Close.Gash.Width = 0
      s.Close.Sparks.Speed = { 200, 100 }
      s.Close.Chips.Count = 0
      local problems = wardrum:Check(s)
      assert.is_true(has(problems, "Panel.Wardrum.Open.Body.Scale: a share more than nothing, up to 1"))
      assert.is_true(has(problems, "Panel.Wardrum.Open.Body.Rate: no less than nothing"))
      assert.is_true(has(problems, "Panel.Wardrum.Open.Beams.Width: more than nothing"))
      assert.is_true(has(problems, "Panel.Wardrum.Open.Beams.Order: four beats by number"))
      assert.is_true(has(problems, "Panel.Wardrum.Open.Spikes.Spacing: more than nothing"))
      assert.is_true(has(problems, "Panel.Wardrum.Open.Spikes.Beat: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Wardrum.Open.Shock.Size: more than nothing"))
      assert.is_true(has(problems, "Panel.Wardrum.Open.Dust.Count: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Wardrum.Open.Dust.Size: two numbers more than nothing, the first no larger"))
      assert.is_true(has(problems, "Panel.Wardrum.Open.Dust.Colors: palette names"))
      assert.is_true(has(problems, "Panel.Wardrum.Open.Margin: no less than nothing"))
      assert.is_true(has(problems, "Panel.Wardrum.Close.Split.Rows: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Wardrum.Close.Split.Jag: no less than nothing"))
      assert.is_true(has(problems, "Panel.Wardrum.Close.Split.Tilt: degrees from 0 to 45"))
      assert.is_true(has(problems, "Panel.Wardrum.Close.Axe.Through: a share more than nothing, up to 1"))
      assert.is_true(has(problems, "Panel.Wardrum.Close.Axe.Trail.Segments: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Wardrum.Close.Axe.Trail.Color: a palette name"))
      assert.is_true(has(problems, "Panel.Wardrum.Close.Gash.Width: more than nothing"))
      assert.is_true(has(problems, "Panel.Wardrum.Close.Sparks.Speed: two numbers from 0, the first no larger"))
      assert.is_true(has(problems, "Panel.Wardrum.Close.Chips.Count: a whole number more than nothing"))
    end)

    it("needs each beat a part is given to be a beat there is", function()
      local s = copy(WARDRUM)
      s.Open.Beams.Order = { 1, 5, 2, 2 }
      s.Open.Spikes.Beat = 5
      local problems = wardrum:Check(s)
      assert.is_true(has(problems, "Panel.Wardrum.Open.Beams.Order: beats there are (1 to 4)"))
      assert.is_true(has(problems, "Panel.Wardrum.Open.Spikes.Beat: a beat there is (1 to 4)"))
    end)

    it("keeps the shake, the beams' throw and the spikes inside Margin", function()
      local s = copy(WARDRUM)
      s.Open.Margin = 20
      s.Open.Body.Shake = 21
      s.Open.Beams.Throw = 21
      s.Open.Spikes.Length, s.Open.Spikes.Overshoot = 16, 5
      local problems = wardrum:Check(s)
      assert.is_true(has(problems, "Panel.Wardrum.Open.Body.Shake: within Margin"))
      assert.is_true(has(problems, "Panel.Wardrum.Open.Beams.Throw: within Margin"))
      assert.is_true(has(problems, "Panel.Wardrum.Open.Spikes.Length: with Overshoot, within Margin"))
      s.Open.Margin = nil
      s.Open.Body.Shake, s.Open.Beams.Throw, s.Open.Spikes.Length, s.Open.Spikes.Overshoot = 0, 0, 1, 0
      problems = wardrum:Check(s)
      assert.is_true(has(problems, "Panel.Wardrum.Open.Spikes.Length: with Overshoot, within Margin"))
    end)

    it("needs the spikes settled by Away's start, the shocks and dust gone by Away's end, Away after Reveal", function()
      local s = copy(WARDRUM)
      s.Open.Spikes.Stagger = 0.2
      s.Open.Shock.Time = 0.4
      s.Open.Dust.Life = 0.4
      s.Open.Away = { 0.8, 0.95 }
      local problems = wardrum:Check(s)
      assert.is_true(has(problems, "Panel.Wardrum.Open.Spikes.Stagger: every spike settled by Away's start"))
      assert.is_true(has(problems, "Panel.Wardrum.Open.Shock.Time: ends by Away's end"))
      assert.is_true(has(problems, "Panel.Wardrum.Open.Dust.Life: ends by Away's end"))
      assert.is_true(has(problems, "Panel.Wardrum.Open.Away: from no earlier than Reveal's end"))
      s = copy(WARDRUM)
      s.Open.Away = nil
      assert.is_true(has(wardrum:Check(s), "Panel.Wardrum.Open.Away: two numbers from 0, the first earlier"))
    end)

    it("needs every window a part lights or moves over at least MIN_SPAN long", function()
      local s = copy(WARDRUM)
      s.Open.Away = { 0.86, 0.8601 }
      s.Open.Body.Decay = 0.01
      s.Open.Shock.Time = 0.01
      s.Open.Dust.Life = 0.01
      s.Close.Split.In = { 0.02, 0.0201 }
      s.Close.Split.Fall = { 0.5, 0.51 }
      s.Close.Axe.Swing = { 0.35, 0.36 }
      s.Close.Axe.Cut = 0.01
      s.Close.Shake.Decay = 0.01
      s.Close.Sparks.Life = 0.01
      s.Close.Chips.Life = 0.01
      s.Close.Axe.Trail.Lag = 0
      local problems = wardrum:Check(s)
      for _, path in ipairs({ "Open.Away", "Open.Body.Decay", "Open.Shock.Time", "Open.Dust.Life", "Close.Split.In",
        "Close.Split.Fall", "Close.Axe.Swing", "Close.Axe.Cut", "Close.Shake.Decay", "Close.Sparks.Life",
        "Close.Chips.Life" }) do
        assert.is_true(has(problems, "Panel.Wardrum." .. path .. ": at least " .. wardrum.MIN_SPAN), path)
      end
      assert.is_true(has(problems, "Panel.Wardrum.Close.Axe.Trail.Lag: more than nothing"))
    end)

    it("needs the split over the panel before it fades, the panel gone by the strike, the halves falling after it",
      function()
        local s = copy(WARDRUM)
        s.Close.Split.In = { 0.1, 0.25 }
        s.Close.Axe.Swing = { 0.08, 0.3 }
        s.Close.Split.Fall = { 0.2, 1.0 }
        local problems = wardrum:Check(s)
        assert.is_true(has(problems, "Panel.Wardrum.Close.Split.In: up by Vanish's start"))
        assert.is_true(has(problems, "Panel.Wardrum.Close.Vanish: ends by the axe's strike"))
        assert.is_true(has(problems, "Panel.Wardrum.Close.Split.Fall: from no earlier than the axe's strike"))
      end)

    it("keeps the halves' gap and drop and the shake inside Margin", function()
      local s = copy(WARDRUM)
      s.Close.Margin = 20
      s.Close.Split.Gap = 21
      s.Close.Split.Drop = 21
      s.Close.Shake.Amount = 21
      local problems = wardrum:Check(s)
      assert.is_true(has(problems, "Panel.Wardrum.Close.Split.Gap: within Margin"))
      assert.is_true(has(problems, "Panel.Wardrum.Close.Split.Drop: within Margin"))
      assert.is_true(has(problems, "Panel.Wardrum.Close.Shake.Amount: within Margin"))
    end)

    it("needs the part each part belongs to", function()
      local s = copy(WARDRUM)
      s.Close.Axe = nil
      local problems = wardrum:Check(s)
      for _, name in ipairs({ "Gash", "Sparks", "Chips", "Shake" }) do
        assert.is_true(has(problems, "Panel.Wardrum.Close." .. name .. ": needs Axe"), name)
      end
      s = copy(WARDRUM)
      s.Close.Split = nil
      assert.is_true(has(wardrum:Check(s), "Panel.Wardrum.Close.Axe: needs Split"))
    end)

    it("needs numbers that are finite", function()
      local s = copy(WARDRUM)
      s.Open.Body.Rate = math.huge
      s.Open.Beats = { 0.06, 0 / 0 }
      s.Close.Axe.Arc = -math.huge
      s.Close.Split.Fall = { 0.5, math.huge }
      s.Close.Sparks.Gravity = math.huge
      local problems = wardrum:Check(s)
      assert.is_true(has(problems, "Panel.Wardrum.Open.Body.Rate"))
      assert.is_true(has(problems, "Panel.Wardrum.Open.Beats"))
      assert.is_true(has(problems, "Panel.Wardrum.Close.Axe.Arc"))
      assert.is_true(has(problems, "Panel.Wardrum.Close.Split.Fall"))
      assert.is_true(has(problems, "Panel.Wardrum.Close.Sparks.Gravity"))
    end)

    it("needs art for every part it draws", function()
      local s = copy(WARDRUM)
      s.Open.Body.Texture = nil
      s.Open.Spikes.Texture = {}
      s.Close.Axe.Trail.Texture = nil
      s.Close.Chips.Texture = nil
      local problems = wardrum:Check(s)
      assert.is_true(has(problems, "Panel.Wardrum.Open.Body.Texture: a texture"))
      assert.is_true(has(problems, "Panel.Wardrum.Open.Spikes.Texture: a texture"))
      assert.is_true(has(problems, "Panel.Wardrum.Close.Axe.Trail.Texture: a texture"))
      assert.is_true(has(problems, "Panel.Wardrum.Close.Chips.Texture: a texture"))
    end)

    it("takes a war drum with only the parts it has", function()
      assert.are.same({}, wardrum:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3, Vanish = { 0, 0.3 } } }))
      local s = copy(WARDRUM)
      s.Close.Axe, s.Close.Gash, s.Close.Sparks, s.Close.Chips, s.Close.Shake = nil, nil, nil, nil, nil
      s.Close.Split.Fall = { 0.38, 0.8 }
      assert.are.same({}, wardrum:Check(s))
    end)

    it("finds nothing wrong with the war drum of any theme the addon ships, its palette names all there", function()
      local sonataNext = FreshNextThemes()
      local loader = dofile("tools/next_theme_check/themes.lua")
      local keys = loader.Load()
      local checked = {}
      for _, key in ipairs(keys) do
        local resolved = sonataNext:Resolve(key)
        local P = resolved.Panel and resolved.Panel.Wardrum
        if P ~= nil then
          table.insert(checked, key)
          assert.are.same({}, wardrum:Check(P), key)
          local names = {}
          local O, C = P.Open or {}, P.Close or {}
          for _, M in ipairs({ O.Dust, C.Sparks, C.Chips }) do
            for _, n in ipairs(M and M.Colors or {}) do table.insert(names, n) end
          end
          table.insert(names, C.Axe and C.Axe.Trail and C.Axe.Trail.Color)
          for _, n in ipairs(names) do
            assert.is_not_nil(resolved.Palette[n], key .. " names no color " .. n)
          end
        end
      end
      print("themes with a war drum: " .. (#checked > 0 and table.concat(checked, ", ") or "none yet"))
      FreshNextThemes()
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(wardrum:Spec())
      assert.is_false(wardrum:Opens())
      assert.is_false(wardrum:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.is_true(wardrum:Opens() and wardrum:Closes())
      assert.are.equal(0.86, wardrum:OpenTime())
      assert.are.equal(0.86, wardrum:OpenLock())
      assert.are.equal(0.38, wardrum:CloseTime())
    end)

    it("knows when each phase's last part has gone", function()
      assert.is_true(near(wardrum:ClearTime("Open"), OPEN_CLEAR), wardrum:ClearTime("Open"))
      assert.is_true(near(wardrum:ClearTime("Close"), CLOSE_CLEAR), wardrum:ClearTime("Close"))
      local s = copy(WARDRUM)
      s.Close.Chips = nil
      theme(s)
      -- The halves gone by Fall's end.
      assert.is_true(near(wardrum:ClearTime("Close"), 1.0), wardrum:ClearTime("Close"))
      s.Close.Split.Fall = { 0.4, 0.6 }
      theme(s)
      -- The axe's end, 0.66, and the last spark's, 0.76.
      assert.is_true(near(wardrum:ClearTime("Close"), 0.76), wardrum:ClearTime("Close"))
      s.Open = { Reveal = { 0.2, 0.5 } }
      theme(s)
      assert.is_true(near(wardrum:ClearTime("Open"), 0.5), wardrum:ClearTime("Open"))
    end)

    it("lists in its key tables every key the test war drum gives", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      local O, C = WARDRUM.Open, WARDRUM.Close
      each(WARDRUM, wardrum.KEYS, "Wardrum")
      each(O, wardrum.OPEN_KEYS, "Open")
      each(O.Body, wardrum.BODY_KEYS, "Body")
      each(O.Beams, wardrum.BEAMS_KEYS, "Beams")
      each(O.Spikes, wardrum.SPIKES_KEYS, "Spikes")
      each(O.Shock, wardrum.SHOCK_KEYS, "Shock")
      each(O.Dust, wardrum.DUST_KEYS, "Dust")
      each(C, wardrum.CLOSE_KEYS, "Close")
      each(C.Split, wardrum.SPLIT_KEYS, "Split")
      each(C.Axe, wardrum.AXE_KEYS, "Axe")
      each(C.Axe.Trail, wardrum.TRAIL_KEYS, "Trail")
      each(C.Gash, wardrum.GASH_KEYS, "Gash")
      each(C.Sparks, wardrum.SPARKS_KEYS, "Sparks")
      each(C.Chips, wardrum.CHIPS_KEYS, "Chips")
      each(C.Shake, wardrum.SHAKE_KEYS, "Shake")
      -- And every key design.md names.
      for _, k in ipairs({ "Texture", "Color", "Alpha", "Tile", "Scale", "Shake", "Decay", "Rate" }) do
        assert.is_true(wardrum.BODY_KEYS[k], k)
      end
      for _, k in ipairs({ "Texture", "Colors", "Count", "Size", "Life", "Speed", "Gravity", "Spin" }) do
        assert.is_true(wardrum.CHIPS_KEYS[k], k)
      end
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels, taking no mouse", function()
      local layer = wardrum:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(41, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = wardrum:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(wardrum:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("held in by the body's sides", function()
    it("fades a small part as its leading edge nears a side, and holds it in", function()
      local run = wardrum:Begin(panelOn(), "Open")
      local band = math.max(8 * 0.5, wardrum.FADE)
      local function at(x, y, wantX, wantY, wantShows)
        local hx, hy, shows = run:held(x, y, 8, 8)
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
      run:Release()
    end)
  end)

  describe("opened by war drums", function()
    local O = WARDRUM.Open

    it("shows the panel over its Reveal, none before", function()
      local run = wardrum:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.5))
      assert.is_true(near(run:Unfold(0.78), smoothstep(0.7, 0.86, 0.78)))
      assert.are.equal(1, run:Unfold(0.86))
      run:Release()
    end)

    it("shows nothing of the body before the first beat, then brings it in over the snap after it", function()
      local run = wardrum:Begin(panelOn(), "Open")
      run:Unfold(0.05)
      assert.is_false(run.body:IsShown())
      run:Unfold(0.1)
      assert.is_true(near(alpha(run.body), smoothstep(0.06, 0.14, 0.1)))
      run:Release()
    end)

    it("snaps the body up a step on each beat, holding each pose between, full size on the last", function()
      local run = wardrum:Begin(panelOn(), "Open")
      for k, b in ipairs(O.Beats) do
        -- Held from the end of a beat's snap to the next beat: 1 - 0.2 * (1 - k / 4) of its size.
        local at = b + O.Snap + 0.02
        run:Unfold(at)
        local l, r, bt, tp = box(run.body)
        local want = 1 - 0.2 * (1 - k / 4)
        assert.is_true(near(r - l, 400 * want, 1e-6) and near(tp - bt, 600 * want, 1e-6), k .. " " .. (r - l))
        local px, py = pose(O, at, 1, 400, 600)
        assert.is_true(near((l + r) / 2, px, 1e-6) and near((bt + tp) / 2, py, 1e-6), k)
      end
      -- Part way through a snap, overshooting (outBack).
      run:Unfold(0.06 + 0.06)
      local l, r = box(run.body)
      local want = 0.8 + 0.05 * outBack(0.75)
      assert.is_true(near(r - l, 400 * want, 1e-6) and want > 0.85, r - l)
      run:Release()
    end)

    it("draws the body's own art where it lies at rest, scaled with it", function()
      local run = wardrum:Begin(panelOn(), "Open")
      run:Unfold(0.8)
      local l, r, b, tp = box(run.body)
      assert.is_true(near(l, L) and near(r, R) and near(b, B) and near(tp, T))
      local _, u, v = cornerAt(run.body, L, T)
      assert.is_true(near(u, 0) and near(v, 0))
      local _, u2, v2 = cornerAt(run.body, R, B)
      assert.is_true(near(u2, 400 / 200) and near(v2, 600 / 200))
      run:Unfold(0.3)
      _, u2, v2 = cornerAt(run.body, R, B)
      assert.is_true(near(u2, 2, 1e-9) and near(v2, 3, 1e-9), "the same art, scaled")
      run:Release()
    end)

    it("shakes after each beat by its strength, across on odd beats and up on even, dying over Decay", function()
      local run = wardrum:Begin(panelOn(), "Open")
      -- A quarter swing after beat 1: across only, Shake x Strength x (1 - u)^2.
      local at = 0.06 + 1 / (4 * 20)
      run:Unfold(at)
      local x, y = middle(run.body)
      local want = 10 * 0.5 * (1 - (at - 0.06) / 0.16) ^ 2
      assert.is_true(near(x - CX, want, 1e-6) and near(y, CY, 1e-6), (x - CX) .. " " .. want)
      -- After beat 2: up.
      at = 0.24 + 1 / (4 * 20)
      run:Unfold(at)
      x, y = middle(run.body)
      want = 10 * 0.7 * (1 - (at - 0.24) / 0.16) ^ 2
      assert.is_true(near(y - CY, want, 1e-6) and near(x, CX, 1e-6), (y - CY) .. " " .. want)
      -- Dead by Decay.
      run:Unfold(0.24 + 0.17)
      x, y = middle(run.body)
      assert.is_true(near(x, CX, 1e-9) and near(y, CY, 1e-9))
      run:Release()
    end)

    it("slams each beam in on its beat from Throw outside its edge to lie inside the body along it", function()
      local run = wardrum:Begin(panelOn(), "Open")
      assert.are.equal(4, #run.beams)
      local names = {}
      for _, beam in ipairs(run.beams) do names[beam.edge] = beam end
      -- Before its beat, nothing; half way through its snap, coming in from outside.
      run:Unfold(0.2)
      assert.is_false(names.TOP.texture:IsShown())
      assert.is_true(names.INNER.texture:IsShown())
      local at = 0.24 + 0.04
      run:Unfold(at)
      local px, py, hw, hh = pose(O, at, 1, 400, 600)
      local off = 40 * (1 - outBack(0.5))
      local l, r, b, tp = box(names.TOP.texture)
      assert.is_true(near(l, px - hw) and near(r, px + hw) and near(tp, py + hh + off, 1e-6) and near(b, py + hh - 16 + off,
        1e-6), tp .. " " .. (py + hh + off))
      assert.is_true(near(alpha(names.TOP.texture), smoothstep(0.24, 0.32, at)))
      -- At rest along each edge, the sides between the top and bottom beams.
      at = 0.5
      run:Unfold(at)
      px, py, hw, hh = pose(O, at, 1, 400, 600)
      l, r, b, tp = box(names.INNER.texture)
      assert.is_true(near(l, px - hw) and near(r, px - hw + 16) and near(tp, py + hh - 16) and near(b, py - hh + 16))
      l, r, b, tp = box(names.OUTER.texture)
      assert.is_true(near(r, px + hw) and near(l, px + hw - 16) and near(tp, py + hh - 16) and near(b, py - hh + 16))
      l, r, b, tp = box(names.BOTTOM.texture)
      assert.is_true(near(b, py - hh) and near(tp, py - hh + 16) and near(l, px - hw) and near(r, px + hw))
      -- Its art along it from its start, across it from the edge.
      local _, u, v = cornerAt(names.TOP.texture, px - hw, py + hh)
      assert.is_true(near(u, 0) and near(v, 0))
      _, u, v = cornerAt(names.TOP.texture, px + hw, py + hh - 16)
      assert.is_true(near(u, 1) and near(v, 2 * hw / 100, 1e-6))
      run:Unfold(0.9)
      assert.is_true(near(alpha(names.TOP.texture), 1 - smoothstep(0.86, 0.95, 0.9)))
      run:Release()
    end)

    it("fits spikes along each edge evenly, none at the corners, pointing outward", function()
      local run = wardrum:Begin(panelOn(), "Open")
      local per = {}
      for _, sp in ipairs(run.spikes) do
        per[sp.edge] = per[sp.edge] or {}
        table.insert(per[sp.edge], sp)
      end
      -- 400 / 100 - 1 along the top and bottom, 600 / 100 - 1 down the sides.
      assert.are.equal(3, #per.TOP)
      assert.are.equal(3, #per.BOTTOM)
      assert.are.equal(5, #per.INNER)
      assert.are.equal(5, #per.OUTER)
      local at = 0.85
      run:Unfold(at)
      local px, py, hw, hh = pose(O, at, 1, 400, 600)
      for i, sp in ipairs(per.TOP) do
        local l, r, b, tp = box(sp.texture)
        local x = px - hw + 2 * hw * i / 4
        assert.is_true(near((l + r) / 2, x, 1e-6) and near(r - l, 12, 1e-6), i)
        assert.is_true(near(b, py + hh, 1e-6) and near(tp, py + hh + 20, 1e-6), i .. " " .. tp)
        -- The tip, v 0, outward.
        local _, _, v = cornerAt(sp.texture, l, tp)
        assert.is_true(near(v, 0))
      end
      for i, sp in ipairs(per.INNER) do
        local l, r, b, tp = box(sp.texture)
        assert.is_true(near(r, px - hw, 1e-6) and near(l, px - hw - 20, 1e-6), i)
        assert.is_true(near((b + tp) / 2, py + hh - 2 * hh * i / 6, 1e-6), i)
      end
      run:Release()
    end)

    it("shoots each spike out on its beat, the middle first, overshooting, settling, drawing back over Away", function()
      local run = wardrum:Begin(panelOn(), "Open")
      local top = {}
      for _, sp in ipairs(run.spikes) do
        if sp.edge == "TOP" then table.insert(top, sp) end
      end
      -- The middle one starts on the beat, the outer ones Stagger x 0.5 after (a quarter of the edge from the middle).
      assert.is_true(near(top[2].start, 0.6) and near(top[1].start, 0.6 + 0.08 * 0.5) and near(top[3].start, 0.6 + 0.04))
      local function ext(sp, at)
        run:Unfold(at)
        local _, py, _, ph = pose(O, at, 1, 400, 600)
        local _, _, _, tp = box(sp.texture)
        return tp - (py + ph), sp.texture:IsShown()
      end
      local _, shown = ext(top[2], 0.59)
      assert.is_false(shown)
      local e = ext(top[2], 0.6 + 0.04)
      assert.is_true(near(e, 26 * (1 - 0.5 ^ 3), 1e-6), e)
      e = ext(top[2], 0.6 + 0.08)
      assert.is_true(near(e, 26, 1e-6), "overshot " .. e)
      e = ext(top[2], 0.6 + 0.12)
      assert.is_true(near(e, 26 - 6 * 0.5, 1e-6), e)
      e = ext(top[2], 0.6 + 0.16)
      assert.is_true(near(e, 20, 1e-6), "settled " .. e)
      -- The outer ones later.
      _, shown = ext(top[1], 0.6 + 0.04)
      assert.is_false(shown, "not yet")
      e = ext(top[2], 0.9)
      local away = 1 - smoothstep(0.86, 0.95, 0.9)
      assert.is_true(near(e, 20 * away, 1e-6), e)
      assert.is_true(near(alpha(top[2].texture), away, 1e-6))
      run:Release()
    end)

    it("draws only the spike's tip while it comes out, its art never stretched short of its length", function()
      local run = wardrum:Begin(panelOn(), "Open")
      local sp
      for _, x in ipairs(run.spikes) do
        if x.edge == "TOP" and sp == nil then sp = x end
      end
      run:Unfold(sp.start + 0.02)
      local l, _, b, tp = box(sp.texture)
      local _, _, v = cornerAt(sp.texture, l, b)
      assert.is_true(near(v, (tp - b) / 20, 1e-6) or near(v, (tp - b) / 20, 1e-3), v)
      run:Release()
    end)

    it("rings a shock out of the middle on each beat, as big as its beat is strong, fading", function()
      local run = wardrum:Begin(panelOn(), "Open")
      assert.are.equal(4, #run.shocks)
      for k, b in ipairs(O.Beats) do
        local at = b + 0.15
        run:Unfold(at)
        local t = run.shocks[k]
        local l, r, bt, tp = box(t)
        local size = 300 * O.Strengths[k] * 0.75
        assert.is_true(near((l + r) / 2, CX) and near((bt + tp) / 2, CY) and near(r - l, size, 1e-6) and near(tp - bt, size,
          1e-6), k .. " " .. (r - l))
        assert.is_true(near(alpha(t), RED[4] * 0.5, 1e-6), alpha(t))
        assert.are.equal("ADD", t:GetBlendMode())
      end
      run:Unfold(0.06 + 0.3)
      assert.is_false(run.shocks[1]:IsShown())
      run:Release()
    end)

    it("raises dust along the bottom on each beat, as much as the beat is strong, rising and drifting out", function()
      local run = wardrum:Begin(panelOn(), "Open")
      -- 8 x 0.5, 0.7, 0.8, 1, rounded.
      local per = {}
      for _, d in ipairs(run.dust) do
        per[d.beat] = (per[d.beat] or 0) + 1
        assert.is_true(near(d.born, O.Beats[d.beat]))
        assert.is_true(d.x0 >= L and d.x0 <= R)
      end
      assert.are.same({ 4, 6, 6, 8 }, per)
      local d
      for _, x in ipairs(run.dust) do
        if d == nil and math.abs(x.x0 - CX) > 20 and math.abs(x.x0 - CX) < 120 then d = x end
      end
      run:Unfold(d.born + 0.15)
      local x1, y1 = middle(d.texture)
      run:Unfold(d.born + 0.2)
      local x2, y2 = middle(d.texture)
      assert.is_true(y2 > y1, "rising")
      assert.is_true(math.abs(x2 - CX) > math.abs(x1 - CX), "drifting out")
      run:Unfold(d.born + 0.3)
      assert.is_false(d.texture:IsShown())
      run:Release()
    end)

    it("stays inside the body grown by Margin, moving smoothly, every quad the right way round, on either side and at a "
      .. "scale", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, s in ipairs({ 1, 0.5 }) do
          local run = wardrum:Begin(panelOn(side, s), "Open")
          for at = 0, OPEN_CLEAR, 0.005 do
            run:Unfold(at)
            inside(run, 600 * s, 400 * s, 400 * s, side .. " " .. s .. " " .. at)
          end
          smooth(run, 0, OPEN_CLEAR, 0.0005, 3, side .. " " .. s)
          run:Release()
        end
      end
    end)

    it("draws the mirror image on a panel on the left of the screen, the body's art the right way round", function()
      for _, at in ipairs({ 0.1, 0.25, 0.3, 0.5, 0.65, 0.7, 0.9 }) do
        seeded()
        local right = wardrum:Begin(panelOn("RIGHT"), "Open")
        right:Unfold(at)
        seeded()
        local left = wardrum:Begin(panelOn("LEFT"), "Open")
        left:Unfold(at)
        assert.are.same(shapes(right), shapes(left, true, CX), tostring(at))
        right:Release()
        left:Release()
      end
      local left = wardrum:Begin(panelOn("LEFT"), "Open")
      left:Unfold(0.8)
      assert.is_true(near(uLeft(left.body), 0))
      left:Release()
    end)
  end)

  describe("cleft in half by a giant axe", function()
    -- Where the axe's edge is at time t (unmirrored): swinging about its pivot (its haft's end, Size above the top
    -- middle) through Arc to upright, striking the top middle, then driven down the cut.
    local function edge(t)
      if t <= 0.36 then
        local u = clamp((t - 0.08) / 0.28, 0, 1)
        local th = math.rad(60) * (1 - u * u)
        return CX + 200 * math.sin(th), T + 200 - 200 * math.cos(th), th
      end
      return CX, T - 0.8 * 600 * smoothstep(0.36, 0.66, t), 0
    end

    local function shakeAt(t)
      local tau = t - 0.36
      if tau <= 0 or tau >= 0.25 then return 0, 0 end
      local d = 6 * (1 - tau / 0.25) ^ 2
      return d * math.sin(2 * math.pi * 20 * tau), 0.5 * d * math.sin(3 * math.pi * 20 * tau)
    end

    it("fades the panel over Vanish and hides it at Hide", function()
      local run = wardrum:Begin(panelOn(), "Close")
      assert.are.equal(1, run:Raise(0.1))
      assert.is_true(near(run:Raise(0.3), 1 - smoothstep(0.2, 0.36, 0.3)))
      assert.are.equal(0, run:Raise(0.38))
      run:Release()
    end)

    it("lays the body's art over the panel in rows of two pieces over In, cut down its middle along a jagged line", function()
      local run = wardrum:Begin(panelOn(), "Close")
      assert.are.equal(6, #run.rows)
      assert.are.equal(7, #run.cuts)
      assert.are.equal(0, run.cuts[1])
      run:Raise(0.06)
      for r, row in ipairs(run.rows) do
        local y0, y1 = T - 100 * (r - 1), T - 100 * r
        local x0, x1 = CX + run.cuts[r], CX + run.cuts[r + 1]
        assert.is_true(math.abs(run.cuts[r + 1]) <= 10 + 1e-9)
        -- The cut shared: the left piece's right corners are the right piece's left corners.
        local p = cornerAt(row.left, x0, y0)
        local q = cornerAt(row.right, x0, y0)
        assert.is_true(near(p[1], x0) and near(p[2], y0) and near(q[1], x0) and near(q[2], y0), r)
        p = cornerAt(row.left, x1, y1)
        q = cornerAt(row.right, x1, y1)
        assert.is_true(near(p[1], x1) and near(p[2], y1) and near(q[1], x1) and near(q[2], y1), r)
        local l, _, b, tp = box(row.left)
        assert.is_true(near(l, L) and near(b, y1) and near(tp, y0))
        local _, rr = box(row.right)
        assert.is_true(near(rr, R))
        -- Its art where it lies.
        local _, u, v = cornerAt(row.right, x1, y1)
        assert.is_true(near(u, (x1 - L) / 200, 1e-9) and near(v, (T - y1) / 200, 1e-9))
        assert.is_true(near(alpha(row.left), smoothstep(0.02, 0.1, 0.06)))
      end
      local jagged = false
      for j = 2, 6 do
        if math.abs(run.cuts[j]) > 1 then jagged = true end
      end
      assert.is_true(jagged)
      run:Release()
    end)

    it("swings the axe down about its pivot through Arc to upright, its head striking the top middle", function()
      local run = wardrum:Begin(panelOn(), "Close")
      run:Raise(0.08)
      assert.is_false(run.axe:IsShown())
      for _, at in ipairs({ 0.15, 0.25, 0.3, 0.36 }) do
        run:Raise(at)
        local ex, ey, th = edge(at)
        -- The edge's middle at the head (v 1), the haft's end at the pivot (v 0).
        local c, uv = corners(run.axe), { run.axe:GetTexCoord() }
        local bx, by, tx, ty = 0, 0, 0, 0
        for k = 1, 4 do
          if uv[2 * k] > 0.5 then bx, by = bx + c[k][1] / 2, by + c[k][2] / 2 else tx, ty = tx + c[k][1] / 2, ty + c[k][2] / 2 end
        end
        assert.is_true(near(bx, ex, 1e-6) and near(by, ey, 1e-6), at .. ": " .. bx .. ", " .. by)
        assert.is_true(near(tx, CX, 1e-6) and near(ty, T + 200, 1e-6), "about its pivot " .. at)
        -- Turned th from upright.
        local angle = math.atan2(tx - bx, ty - by)
        assert.is_true(near(angle, -th, 1e-6), angle .. " " .. th)
      end
      run:Raise(0.36)
      local l, r, b = box(run.axe)
      assert.is_true(near(b, T) and near((l + r) / 2, CX) and near(r - l, 200))
      assert.is_true(near(alpha(run.axe), 1))
      run:Raise(0.1)
      assert.is_true(near(alpha(run.axe), smoothstep(0.08, 0.08 + 0.2 * 0.28, 0.1)))
      run:Release()
    end)

    it("drives the axe straight down the cut to Through of the height, fading over the last third", function()
      local run = wardrum:Begin(panelOn(), "Close")
      for _, at in ipairs({ 0.45, 0.55, 0.62 }) do
        run:Raise(at)
        local l, r, b = box(run.axe)
        local sx, sy = shakeAt(at)
        local _, ey = edge(at)
        assert.is_true(near(b, ey + sy, 1e-6) and near((l + r) / 2, CX + sx, 1e-6), at)
      end
      run:Raise(0.62)
      assert.is_true(near(alpha(run.axe), 1 - smoothstep(0.36 + 0.2, 0.66, 0.62), 1e-6))
      run:Raise(0.66)
      assert.is_false(run.axe:IsShown())
      run:Release()
    end)

    it("trails a ribbon behind the axe's head along the way it went, tapering, its art from the head back", function()
      local run = wardrum:Begin(panelOn(), "Close")
      assert.are.equal(6, #run.trail)
      run:Raise(0.3)
      for j, seg in ipairs(run.trail) do
        local x, y = middle(seg)
        local x0, y0 = edge(0.3 - 0.06 * (j - 1) / 6)
        local x1, y1 = edge(0.3 - 0.06 * j / 6)
        assert.is_true(near(x, (x0 + x1) / 2, 1e-6) and near(y, (y0 + y1) / 2, 1e-6), j)
        assert.are.equal("ADD", seg:GetBlendMode())
        local uv = { seg:GetTexCoord() }
        assert.is_true(near(math.min(uv[1], uv[3], uv[5], uv[7]), (j - 1) / 6, 1e-6))
      end
      run:Release()
    end)

    it("opens the cut only above the axe's head, the pieces below still whole", function()
      local run = wardrum:Begin(panelOn(), "Close")
      -- 0.45: the head about 0.8 x 600 x smoothstep(0.3) = 104 down; row 1 cut through, rows 3 to 6 whole.
      local at = 0.45
      run:Raise(at)
      local _, ey = edge(at)
      assert.is_true(ey < T - 100 and ey > T - 200, ey)
      local function gapOf(r)
        local row = run.rows[r]
        local y = T - 100 * r
        local p = cornerAt(row.left, CX + run.cuts[r + 1], y)
        local q = cornerAt(row.right, CX + run.cuts[r + 1], y)
        return q[1] - p[1]
      end
      assert.is_true(near(gapOf(1), 2 * 30 * wardrum.OPEN, 1e-6), gapOf(1))
      for r = 3, 6 do
        assert.is_true(near(gapOf(r), 0, 1e-6), r .. " " .. gapOf(r))
      end
      run:Release()
    end)

    it("parts the rows the axe never reached as the halves fall, continuously", function()
      -- Through 0.8: row 6 is never cut; with Fall from 0.5 rows 4 to 6 part as the halves move, from nothing.
      local run = wardrum:Begin(panelOn(), "Close")
      local was
      for at = 0.36, 1.0, 0.0005 do
        run:Raise(at)
        local row = run.rows[6]
        local p = cornerAt(row.left, CX + run.cuts[7], B)
        local q = cornerAt(row.right, CX + run.cuts[7], B)
        local g = q[1] - p[1]
        if was then assert.is_true(math.abs(g - was) < 0.15, at .. " " .. g .. " " .. was) end
        was = g
        if at < 0.5 then assert.is_true(near(g, 0, 1e-6), at) end
      end
      -- At Fall's end, the full Gap each way, as the rows the axe cut (review 1: 0.8 of it went unnoticed). At the bottom
      -- each half turned 8 degrees about its bottom middle (100 and 300 in) and moved 30 out: the cut's two corners
      -- 200 (1 - cos 8) + 2 x 30 apart.
      run:Raise(1.0)
      local never = run.rows[6]
      local p6 = cornerAt(never.left, CX + run.cuts[7], B)
      local q6 = cornerAt(never.right, CX + run.cuts[7], B)
      local want = 200 * (1 - math.cos(math.rad(8))) + 60
      assert.is_true(near(q6[1] - p6[1], want, 1e-3), (q6[1] - p6[1]) .. " " .. want)
      run:Release()
    end)

    it("moves each half away from the cut by Gap, sinks it by Drop, tilts it outward by Tilt about its bottom middle, "
      .. "fading over the last half of Fall", function()
      local run = wardrum:Begin(panelOn(), "Close")
      run:Raise(0.99)
      local e = smoothstep(0.5, 1.0, 0.99)
      local th = math.rad(8) * e
      -- Row 1 was cut through: OPEN of Gap as the axe passed it, the rest as the halves fall.
      local function moved(x, y, side)
        local px = side < 0 and L + 100 or L + 300
        local a = -side * th
        local dx, dy = x - px, y - B
        return px + dx * math.cos(a) - dy * math.sin(a) + side * 30 * (wardrum.OPEN + (1 - wardrum.OPEN) * e),
          B + dx * math.sin(a) + dy * math.cos(a) - 40 * e
      end
      local row = run.rows[1]
      local wx, wy = moved(L, T, -1)
      local p, _, _, d = cornerAt(row.left, wx, wy)
      assert.is_true(d < 1e-4, d .. " " .. p[1] .. "," .. p[2] .. " " .. wx .. "," .. wy)
      wx, wy = moved(R, T, 1)
      _, _, _, d = cornerAt(row.right, wx, wy)
      assert.is_true(d < 1e-4, d)
      -- The outer top corner out, tilted outward.
      assert.is_true(wx > R + 29)
      run:Raise(0.875)
      assert.is_true(near(alpha(row.left), 1 - smoothstep(0.75, 1.0, 0.875)))
      run:Raise(0.75)
      assert.is_true(near(alpha(row.left), 1))
      run:Release()
    end)

    it("glows a gash along the cut from the top to the axe's head, between the pieces, fading over Fall", function()
      local run = wardrum:Begin(panelOn(), "Close")
      run:Raise(0.3)
      for _, g in ipairs(run.gashes) do assert.is_false(g:IsShown()) end
      -- Below the edge, no length.
      run:Raise(0.45)
      local _, _, gb, gt = box(run.gashes[5])
      assert.is_true(near(gb, gt, 1e-9), gb .. " " .. gt)
      local at = 0.5
      run:Raise(at)
      local _, ey = edge(at)
      local deepest = math.huge
      for r, g in ipairs(run.gashes) do
        local l, rr, b, tp = box(g)
        if g:IsShown() and tp - b > 1e-9 then
          deepest = math.min(deepest, b)
          assert.is_true(tp <= T + 6 and rr - l >= 8 - 1e-6, r)
          assert.are.equal("ADD", g:GetBlendMode())
        end
      end
      local sx, sy = shakeAt(at)
      assert.is_true(near(deepest, ey + sy, 1e-6) or math.abs(deepest - ey) < 1, deepest .. " " .. ey .. " " .. sx)
      run:Raise(0.75)
      assert.is_true(near(alpha(run.gashes[1]), GOLD[4] * (1 - smoothstep(0.5, 1.0, 0.75)), 1e-6))
      run:Release()
    end)

    it("throws sparks from the top middle at the strike, out and falling", function()
      local run = wardrum:Begin(panelOn(), "Close")
      assert.are.equal(10, #run.sparks)
      for _, sp in ipairs(run.sparks) do
        assert.is_true(near(sp.born, 0.36))
      end
      run:Raise(0.35)
      for _, sp in ipairs(run.sparks) do assert.is_false(sp.texture:IsShown()) end
      -- Born just under the top middle (held in, half its size and the fade band down), one flying down.
      for _, x in ipairs(run.sparks) do
        assert.is_true(near(x.y0, T - x.size / 2 - math.max(x.size / 4, wardrum.FADE), 1e-9))
      end
      local sp
      for _, x in ipairs(run.sparks) do
        if sp == nil and x.vy < -40 then sp = x end
      end
      local function at(t)
        run:Raise(t)
        return middle(sp.texture)
      end
      local x1, y1 = at(0.36 + 0.1)
      local x2 = at(0.36 + 0.15)
      assert.is_true(math.abs(x2 - CX) > math.abs(x1 - CX), "flying out")
      -- Where it is, unheld: from the top middle by its velocity, falling.
      local tau = 0.1
      assert.is_true(near(x1, CX + sp.vx * tau, 1e-6) and near(y1, sp.y0 + sp.vy * tau - 0.5 * 400 * tau * tau, 1e-6),
        x1 .. " " .. y1)
      run:Raise(0.36 + sp.life)
      assert.is_false(sp.texture:IsShown())
      run:Release()
    end)

    it("throws every spark out and down from the strike, each one seen (review 1)", function()
      -- A spark thrown up from the top middle was held at the top, faded, and never seen: 10 of 30 at the shipped numbers.
      local run = wardrum:Begin(panelOn(), "Close")
      local most = {}
      for at = 0.36, 0.36 + 0.5, 0.005 do
        run:Raise(at)
        for i, sp in ipairs(run.sparks) do
          most[i] = math.max(most[i] or 0, sp.texture:IsShown() and alpha(sp.texture) or 0)
        end
      end
      for i, sp in ipairs(run.sparks) do
        assert.is_true(sp.vy <= 0, i .. " flies up: " .. sp.vy)
        assert.is_true(most[i] > 0.3, i .. " seen at most at " .. most[i])
      end
      run:Release()
    end)

    it("throws chips from along the cut as the axe goes down, out sideways, falling, turning", function()
      local run = wardrum:Begin(panelOn(), "Close")
      assert.are.equal(8, #run.chips)
      for _, c in ipairs(run.chips) do
        assert.is_true(c.born >= 0.36 and c.born <= 0.66)
        local _, ey = edge(c.born)
        assert.is_true(near(c.y0, ey, 1e-6), c.y0 .. " " .. ey)
      end
      local c = run.chips[1]
      run:Raise(c.born + 0.1)
      local x1 = middle(c.texture)
      local cs = corners(c.texture)
      local a1 = math.atan2(cs[3][2] - cs[1][2], cs[3][1] - cs[1][1])
      run:Raise(c.born + 0.2)
      local x2 = middle(c.texture)
      cs = corners(c.texture)
      local a2 = math.atan2(cs[3][2] - cs[1][2], cs[3][1] - cs[1][1])
      assert.is_true(math.abs(x2 - c.x0) > math.abs(x1 - c.x0), "out sideways")
      assert.is_true(math.abs(a2 - a1) > 0.1, "turning")
      run:Raise(c.born + c.life)
      assert.is_false(c.texture:IsShown())
      run:Release()
    end)

    it("shakes the pieces and the axe at the strike, dying over Decay", function()
      local run = wardrum:Begin(panelOn(), "Close")
      local at = 0.36 + 1 / (4 * 20)
      run:Raise(at)
      local sx, sy = shakeAt(at)
      assert.is_true(math.abs(sx) > 1)
      local row = run.rows[6]
      local p = cornerAt(row.left, L + sx, B + sy)
      assert.is_true(near(p[1], L + sx, 1e-6) and near(p[2], B + sy, 1e-6), p[1] .. " " .. p[2])
      run:Release()
    end)

    it("draws every part at the panel's strength as it began", function()
      seeded()
      local full = wardrum:Begin(panelOn(), "Close")
      seeded()
      local half = wardrum:Begin(panelOn(nil, nil, 0.5), "Close")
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
      for _, file in ipairs({ "body.png", "axe.png", "trail.png", "gash.png", "spark.png", "chip.png" }) do
        assert.is_true(seen[file], file)
      end
      full:Release()
      half:Release()
    end)

    it("stays inside the body grown by Margin, moving smoothly, every quad the right way round", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, s in ipairs({ 1, 0.5 }) do
          local run = wardrum:Begin(panelOn(side, s), "Close")
          for at = 0, CLOSE_CLEAR, 0.005 do
            run:Raise(at)
            inside(run, 600 * s, 400 * s, 400 * s, side .. " " .. s .. " " .. at)
          end
          smooth(run, 0, CLOSE_CLEAR, 0.0005, 3, side .. " " .. s)
          run:Release()
        end
      end
    end)

    it("draws the mirror image on a panel on the left of the screen, the body's art the right way round", function()
      for _, at in ipairs({ 0.06, 0.2, 0.33, 0.45, 0.55, 0.7, 0.9, 1.1 }) do
        seeded()
        local right = wardrum:Begin(panelOn("RIGHT"), "Close")
        right:Raise(at)
        seeded()
        local left = wardrum:Begin(panelOn("LEFT"), "Close")
        left:Raise(at)
        assert.are.same(shapes(right), shapes(left, true, CX), tostring(at))
        right:Release()
        left:Release()
      end
      local left = wardrum:Begin(panelOn("LEFT"), "Close")
      left:Raise(0.06)
      -- The piece drawn leftmost on a mirrored panel is the outer one, its art from 0.
      assert.is_true(near(uLeft(left.rows[1].right), 0))
      left:Release()
    end)

    it("tiles the body and the split's pieces from where the panel's own fill starts (its FillRect: past a docked "
      .. "body's edge)", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local panel = panelOn(side)
          local fl, ft = side == "LEFT" and L - 37 or L - 3, T - 5
          panel.FillRect = function() return fl, ft, 400 + 40, 600 end
          local run = wardrum:Begin(panel, phase)
          local textures = {}
          if phase == "Open" then
            run:Unfold(0.8)
            table.insert(textures, run.body)
          else
            run:Raise(0.06)
            for _, row in ipairs(run.rows) do
              table.insert(textures, row.left)
              table.insert(textures, row.right)
            end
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

  describe("held in by Margin", function()
    it("cuts the axe to what fits and keeps it on its swing, continuously", function()
      local s = copy(WARDRUM)
      s.Close.Margin = 40
      s.Close.Split.Gap, s.Close.Split.Drop, s.Close.Shake.Amount = 30, 40, 6
      theme(s)
      local run = wardrum:Begin(panelOn(), "Close")
      run:Raise(0.36)
      local l, r, b, tp = box(run.axe)
      assert.is_true(near(b, T) and near(tp, T + 40) and near(r - l, 200), tp)
      local uv = { run.axe:GetTexCoord() }
      assert.is_true(near(math.min(uv[2], uv[4], uv[6], uv[8]), 1 - 40 / 200, 1e-6), "cut, not squeezed")
      -- Driven down the cut: as much of it as is under the top grown by Margin.
      run:Raise(0.4)
      local _, _, b2, tp2 = box(run.axe)
      local shown = math.min(200, T + 40 - b2)
      assert.is_true(shown > 40 and shown < 200, shown)
      assert.is_true(near(tp2 - b2, shown, 1e-6) and near(tp2, T + 40, 1e-6))
      uv = { run.axe:GetTexCoord() }
      assert.is_true(near(math.min(uv[2], uv[4], uv[6], uv[8]), 1 - shown / 200, 1e-6))
      run:Release()
    end)

    it("sizes the axe so its swing never leaves Margin sideways", function()
      local s = copy(WARDRUM)
      s.Close.Margin = 40
      s.Close.Split.Gap, s.Close.Split.Drop = 30, 20
      theme(s)
      -- 100 wide: its edge's far corner is size * (sin + cos / 2) of 60 degrees out from the middle, at most half the body
      -- and Margin less the shake.
      local run = wardrum:Begin(panelOn(nil, nil, nil, 600, 100), "Close")
      local want = (50 + 40 - 6) / (math.sin(math.rad(60)) + 0.5 * math.cos(math.rad(60)))
      assert.is_true(near(run.axeSize, want, 1e-9), run.axeSize .. " " .. want)
      run:Release()
      -- Past atan(2) (63.4 degrees) the most it reaches: the square root of 1.25 of its size.
      s.Close.Axe.Arc = 80
      theme(s)
      run = wardrum:Begin(panelOn(nil, nil, nil, 600, 100), "Close")
      assert.is_true(near(run.axeSize, (50 + 40 - 6) / math.sqrt(1.25), 1e-9), run.axeSize)
      for at = 0.08, 0.66, 0.0025 do
        run:Raise(at)
        inside(run, 600, 100, 40, tostring(at))
      end
      run:Release()
    end)

    it("brings the axe in as its edge comes inside Margin, over AXE_IN units or AXE_IN_SHARE of its size", function()
      local s = copy(WARDRUM)
      s.Close.Margin = wardrum.AXE_IN / 2
      s.Close.Split.Gap, s.Close.Split.Drop, s.Close.Shake.Amount = 5, 5, 5
      theme(s)
      assert.are.same({}, wardrum:Check(s))
      local run = wardrum:Begin(panelOn(), "Close")
      run:Raise(0.36)
      local _, _, b, tp = box(run.axe)
      assert.is_true(near(tp - b, wardrum.AXE_IN / 2, 1e-6))
      -- Its edge on the body's top, Margin below the line it is cut at.
      local over = math.max(wardrum.AXE_IN, wardrum.AXE_IN_SHARE * run.axeSize)
      assert.is_true(near(alpha(run.axe), (wardrum.AXE_IN / 2) / over, 1e-6), alpha(run.axe))
      run:Release()
    end)

    it("keeps the axe's trail as dark as the axe while it is not yet in (review 1)", function()
      local s = copy(WARDRUM)
      s.Close.Margin = wardrum.AXE_IN / 2
      s.Close.Split.Gap, s.Close.Split.Drop, s.Close.Shake.Amount = 5, 5, 5
      theme(s)
      local run = wardrum:Begin(panelOn(), "Close")
      for at = 0.1, 0.3, 0.01 do
        run:Raise(at)
        local a = run.axe:IsShown() and alpha(run.axe) or 0
        for j, seg in ipairs(run.trail) do
          local b = seg:IsShown() and alpha(seg) or 0
          assert.is_true(b <= a + 1e-9, at .. " " .. j .. " " .. b .. " over " .. a)
        end
      end
      run:Release()
    end)

    it("caps the halves' tilt to what Margin leaves, and holds them in", function()
      local s = copy(WARDRUM)
      s.Close.Margin = 40
      s.Close.Split.Drop = 20
      theme(s)
      local run = wardrum:Begin(panelOn(), "Close")
      assert.is_true(run.tilt < math.rad(8) and run.tilt > 0, run.tilt)
      -- With Drop at Margin, the outer bottom corner can sink no further: no tilt is left.
      s.Close.Split.Drop = 40
      theme(s)
      local full = wardrum:Begin(panelOn(), "Close")
      assert.is_true(full.tilt < 1e-6, full.tilt)
      full:Release()
      for at = 0.36, 1.0, 0.01 do
        run:Raise(at)
        inside(run, 600, 400, 40, tostring(at))
      end
      run:Release()
    end)

    it("holds the body's overshoot and shake and the spikes inside Margin", function()
      local s = copy(WARDRUM)
      s.Open.Margin = 12
      s.Open.Body.Shake, s.Open.Beams.Throw, s.Open.Spikes.Length, s.Open.Spikes.Overshoot = 12, 12, 8, 4
      theme(s)
      assert.are.same({}, wardrum:Check(s))
      local run = wardrum:Begin(panelOn(), "Open")
      for at = 0, OPEN_CLEAR, 0.0025 do
        run:Unfold(at)
        inside(run, 600, 400, 12, tostring(at))
      end
      run:Release()
    end)
  end)

  describe("the shipped numbers", function()
    it("stay inside a small bag and a full one grown by Margin, smoothly, both sides, both phases", function()
      local H = shipped()
      assert.are.same({}, wardrum:Check(H))
      local report = {}
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 } }) do
        local h, w, sc = size[1], size[2], size[3]
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, phase in ipairs({ "Open", "Close" }) do
            local run = wardrum:Begin({ side = side, BodyRect = function() return 1000, 900, h, w, sc end }, phase)
            local clear = wardrum:ClearTime(phase)
            local margin = H[phase].Margin * sc
            for at = 0, clear, 0.0005 do
              run:Draw(at)
              inside(run, h, w, margin, w .. " " .. side .. " " .. phase .. " " .. at)
            end
            local d, a = smooth(run, 0, clear, 0.0005, 3, w .. " " .. side .. " " .. phase)
            table.insert(report, string.format("%s %s %s: %.2f units, %.3f strength", w, side, phase, d, a))
            if phase == "Close" then
              table.insert(report, string.format("  tilt %.2f degrees", math.deg(run.tilt)))
            end
            run:Release()
          end
        end
      end
      print("largest steps: " .. table.concat(report, "; "))
    end)

    it("take odd numbers Check takes without error, smoothly, or leaving the body grown by Margin", function()
      local cases = {
        function(s) s.Open.Shock, s.Open.Dust, s.Close.Gash, s.Close.Sparks = nil, nil, nil, nil end,
        function(s)
          s.Open.Beats, s.Open.Strengths = { 0 }, { 1 }
          s.Open.Beams.Order, s.Open.Spikes.Beat = { 1, 1, 1, 1 }, 1
          s.Close.Split.Rows, s.Close.Split.Jag, s.Close.Axe.Trail = 1, nil, nil
        end,
        function(s)
          s.Open.Margin, s.Close.Margin = 0, 0
          s.Open.Body.Shake, s.Open.Beams.Throw, s.Open.Spikes = 0, 0, nil
          s.Close.Split.Gap, s.Close.Split.Drop, s.Close.Shake.Amount = 0, 0, 0
          s.Close.Split.Tilt = 45
        end,
        function(s)
          s.Close.Axe, s.Close.Gash, s.Close.Sparks, s.Close.Chips, s.Close.Shake = nil, nil, nil, nil, nil
          s.Open.Body = nil
        end,
        function(s)
          s.Close.Axe.Size, s.Open.Shock.Size, s.Open.Spikes.Width = 3000, 3000, 900
          s.Close.Axe.Trail.Width, s.Close.Split.Jag, s.Close.Split.Tilt = 900, 900, 45
          s.Close.Axe.Through, s.Close.Axe.Arc = 0.05, -120
          s.Open.Spikes.Spacing = 1000
          -- Review 1: a gash wider than the body and its Margin.
          s.Close.Gash.Width = 900
        end,
        function(s)
          -- Review 1: the gap and the shake each Margin, together past it, held in sideways.
          s.Close.Margin, s.Close.Split.Gap, s.Close.Split.Drop, s.Close.Split.Tilt = 40, 40, 0, 0
          s.Close.Shake.Amount, s.Close.Shake.Decay = 40, 2
        end,
      }
      for n, change in ipairs(cases) do
        local s = copy(SHIPPED)
        change(s)
        assert.are.same({}, wardrum:Check(s), n)
        orcTheme(s)
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, phase in ipairs({ "Open", "Close" }) do
            local run = wardrum:Begin({ side = side, BodyRect = function() return 1000, 900, 210, 151.2, 0.7 end }, phase)
            local margin = (s[phase].Margin or 0) * 0.7
            for at = 0, wardrum:ClearTime(phase), 0.01 do
              run:Draw(at)
              inside(run, 210, 151.2, margin, n .. " " .. side .. " " .. phase .. " " .. at)
            end
            smooth(run, 0, wardrum:ClearTime(phase), 0.0005, 3, n .. " " .. side .. " " .. phase)
            run:Release()
          end
        end
      end
    end)
  end)

  describe("runs", function()
    it("lingers on the layer's driver until its last part has gone, then stops it", function()
      local run = wardrum:Begin(panelOn(), "Close")
      run:Linger(0.38)
      assert.is_true(wardrum.living[run] == true)
      for _ = 1, 90 do step(0.01) end
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)

    it("gives every texture back to the pool on Release, once", function()
      local run = wardrum:Begin(panelOn(), "Close")
      local n = #run.taken
      local before = #wardrum.pool
      run:Raise(0.6)
      run:Release()
      assert.are.equal(before + n, #wardrum.pool)
      run:Release()
      assert.are.equal(before + n, #wardrum.pool)
    end)

    it("gives back what it took when its Begin fails part way", function()
      local s = copy(WARDRUM)
      s.Close.Chips.Colors = { "NoSuchColor" }
      theme(s)
      local function out()
        local pooled, n = {}, 0
        for _, t in ipairs(wardrum.pool) do pooled[t] = true end
        for _, r in ipairs({ wardrum:Layer():GetRegions() }) do
          if not pooled[r] then n = n + 1 end
        end
        return n
      end
      local before = out()
      assert.is_false(pcall(wardrum.Begin, wardrum, panelOn(), "Close"))
      assert.are.equal(before, out())
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = wardrum:Begin(panel, "Close")
      run:Linger(0.38)
      local other = wardrum:Begin(panelOn(), "Close")
      other:Linger(0.38)
      wardrum:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(wardrum.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      wardrum.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = wardrum:Begin(panelOn(), "Close")
      local good = wardrum:Begin(panelOn(), "Close")
      bad:Linger(0.38)
      good:Linger(0.38)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(wardrum.living[good] == true)
      wardrum.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = wardrum:Begin(panelOn(), "Close")
      run:Linger(0.38)
      wardrum:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)
end)
