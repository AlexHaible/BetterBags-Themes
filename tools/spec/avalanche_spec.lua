-- avalanche_spec.lua -- ns.Avalanche (themes/next/Avalanche.lua): a Next theme's panel opening as a giant moose antler
-- grows into the window's frame (its burr pushing up at the body's bottom inner corner, its beam growing up the inner
-- side, round the top inner corner and along the top, tines budding off it, its palm unfolding over the top outer
-- corner, its runes lighting river-turquoise, the body's art growing in from the antler outward, bone dust drifting);
-- and closing as an avalanche rolls down and buries it (the bag shuddering and snow sifting from its top, a wall of
-- billowing snow rolling down knocking the body's cells loose and carrying them down, boulders bouncing ahead of it, a
-- drift piling up at the bottom, a powder cloud blowing up, ice glinting, drift and powder fading away)
-- (Panel.Avalanche; the Races - Highmountain theme).
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Avalanche.lua"))("BetterBags-Themes", ns)
local avalanche = ns.Avalanche

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

-- The shipped numbers: the Races - Highmountain theme's own Panel.Avalanche (themes/next/Highmountain.lua), with its
-- palette, art and fill.
local HIGHMOUNTAIN
assert(loadfile(THEMES .. "themes/next/Highmountain.lua"))("BetterBags-Themes",
  { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\", RegisterNextTheme = function(t) HIGHMOUNTAIN = t end })
local SHIPPED = HIGHMOUNTAIN.Panel.Avalanche
local PALETTE, TEXTURES = HIGHMOUNTAIN.Palette, HIGHMOUNTAIN.Textures

-- The test avalanche: the shipped numbers with a Margin of 100 and the body's art tiled every 200 (not 256), so a test
-- of where the art lies sees the tile.
local TEST = copy(SHIPPED)
TEST.Open.Margin, TEST.Close.Margin = 100, 100
TEST.Open.Fill.Tile, TEST.Close.Body.Tile = 200, 200

-- The body: left 1000, top 900, 400 x 600 (to 300).
local L, T = 1000, 900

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

-- A texture's strength at eleven points across it (a gradient's, left to right; else its one alpha).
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

-- How far a quad reaches: its longest side.
local function extent(t)
  local l, r, b, tp = box(t)
  return math.max(r - l, tp - b)
end

describe("ns.Avalanche", function()
  local savedRandom

  local function theme(spec, palette)
    UseNextTheme({ Palette = palette or PALETTE, Textures = TEXTURES, Panel = { Fill = HIGHMOUNTAIN.Panel.Fill,
      Avalanche = spec } })
  end

  local function shipped()
    theme(copy(SHIPPED))
    return copy(SHIPPED)
  end

  local function panelOn(side, scale, strength)
    local s = scale or 1
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, 600 * s, 400 * s, s end,
      frame = strength and { GetAlpha = function() return strength end } or nil }
  end

  local function bodyOn(side, h, w, sc)
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, h, w, sc or 1 end }
  end

  local function driver()
    return avalanche:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded(start)
    local seed = start or 11
    avalanche.Random = function()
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

  -- No shown quad's middle moving more than most units between two draws dt apart and no quad's strength changing by
  -- more than 0.06 (every part fades by time; nothing switches on or off at strength).
  local function smooth(run, t0, t1, dt, most, what)
    local was = {}
    for at = t0, t1, dt do
      run:Draw(at)
      for _, t in ipairs(run.taken) do
        local w = was[t]
        local a = t:IsShown() and alpha(t) / math.max(run:owns()[t] or 1, 1e-9) or 0
        local tex = tostring(t:GetTexture())
        if t:IsShown() then
          assert.is_true(finiteQuad(t), what .. " " .. tex .. " not finite at " .. at)
          local x, y = middle(t)
          if w and w[3] > 0 then
            local d = math.sqrt((x - w[1]) ^ 2 + (y - w[2]) ^ 2)
            assert.is_true(d <= most, string.format("%s %s at %.4f moved %.2f", what, tex, at, d))
          end
          was[t] = { x, y, a }
        else
          was[t] = { 0, 0, 0 }
        end
        if w then
          assert.is_true(math.abs(a - w[3]) <= 0.06, string.format("%s %s at %.4f strength %.3f to %.3f", what, tex,
            at, w[3], a))
        end
      end
    end
  end

  before_each(function()
    savedRandom = avalanche.Random
    seeded()
    avalanche:Init()
    theme(copy(TEST))
  end)

  after_each(function()
    avalanche:Init()
    avalanche.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Avalanche.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Avalanche)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive, after those loaded before it", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Avalanche.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Avalanche }, with.PanelEngines)
    end)

    it("keeps the family's contract", function()
      assert.are.equal(0.95, avalanche.BUDGET)
      assert.are.equal(0.03, avalanche.MIN_SPAN)
      assert.are.equal(0.12, avalanche.FADE_TIME)
      assert.are.equal(0.15, avalanche.PANEL_FADE)
      assert.are.equal(5000, avalanche.TRAVEL_SPEED)
      for _, name in ipairs({ "Init", "Random", "Spec", "Opens", "Closes", "OpenLock", "OpenTime", "CloseTime",
        "ClearTime", "Layer", "Begin", "ReleasePanel", "Step", "Check" }) do
        assert.are.equal("function", type(avalanche[name]), name)
      end
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = avalanche:Begin(panelOn(), phase)
        for _, name in ipairs({ "Draw", "Unfold", "Raise", "Linger", "Release" }) do
          assert.are.equal("function", type(run[name]), name)
        end
        assert.are.equal("table", type(run.taken))
        run:Release()
      end
    end)
  end)

  describe("Check", function()
    it("finds nothing wrong with the test avalanche, or the shipped numbers", function()
      assert.are.same({}, avalanche:Check(copy(TEST), HIGHMOUNTAIN))
      assert.are.same({}, avalanche:Check(copy(SHIPPED), HIGHMOUNTAIN))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(TEST)
      s.Open.Beam.Colour = "White"
      s.Close.Front.Speed = 3
      s.Close.Glints = 4
      s.Open.Tines = "yes"
      local problems = avalanche:Check(s, HIGHMOUNTAIN)
      assert.is_true(has(problems, "Panel.Avalanche.Open.Beam.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Avalanche.Close.Front.Speed: no such part"))
      assert.is_true(has(problems, "Panel.Avalanche.Close.Glints: a table"))
      assert.is_true(has(problems, "Panel.Avalanche.Open.Tines: a table"))
      assert.are.same({ "Panel.Avalanche: a table" }, avalanche:Check(4))
    end)

    it("needs a Reveal inside the bank's second, a Hide, the panel faded out by it, Away long and after Reveal, and "
      .. "Reveal and Vanish at least PANEL_FADE", function()
      local s = copy(TEST)
      s.Open.Reveal = { 0.7, 1.2 }
      s.Close.Hide = nil
      local problems = avalanche:Check(s, HIGHMOUNTAIN)
      assert.is_true(has(problems, "Panel.Avalanche.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Avalanche.Close.Hide: more than nothing"))
      s = copy(TEST)
      s.Close.Vanish = { 0.1, 0.5 }
      assert.is_true(has(avalanche:Check(s, HIGHMOUNTAIN), "Panel.Avalanche.Close.Vanish: ends by Hide"))
      s = copy(TEST)
      s.Open.Away = { 0.85, 1.0 }
      assert.is_true(has(avalanche:Check(s, HIGHMOUNTAIN), "Panel.Avalanche.Open.Away: from no earlier than Reveal's end"))
      s.Open.Away = { 0.95, 1.0 }
      assert.is_true(has(avalanche:Check(s, HIGHMOUNTAIN), "Panel.Avalanche.Open.Away: at least 0.12 long"))
      s = copy(TEST)
      s.Open.Reveal, s.Close.Vanish = { 0.85, 0.95 }, { 0.2, 0.3 }
      problems = avalanche:Check(s, HIGHMOUNTAIN)
      assert.is_true(has(problems, "Panel.Avalanche.Open.Reveal: at least 0.15 long"))
      assert.is_true(has(problems, "Panel.Avalanche.Close.Vanish: at least 0.15 long"))
    end)

    it("orders the open: the beam from the burr, tines grown by Reveal, the palm and runes from the beam's end, the "
      .. "fill from the beam's start and in by Reveal's start", function()
      local s = copy(TEST)
      s.Open.Burr.Time = { 0.06, 0.22 }
      s.Open.Palm.Time = { 0.48, 0.66 }
      s.Open.Runes.Time = { 0.5, 0.8 }
      local problems = avalanche:Check(s, HIGHMOUNTAIN)
      assert.is_true(has(problems, "Panel.Avalanche.Open.Beam.Time: from the burr's start"))
      assert.is_true(has(problems, "Panel.Avalanche.Open.Palm.Time: from the beam's end"))
      assert.is_true(has(problems, "Panel.Avalanche.Open.Runes.Time: from the beam's end"))
      s = copy(TEST)
      s.Open.Tines.Time = 0.3
      assert.is_true(has(avalanche:Check(s, HIGHMOUNTAIN), "Panel.Avalanche.Open.Tines.Time: grown by Reveal's start"))
      s = copy(TEST)
      s.Open.Fill.Time = { 0.02, 0.8 }
      problems = avalanche:Check(s, HIGHMOUNTAIN)
      assert.is_true(has(problems, "Panel.Avalanche.Open.Fill.Time: from the beam's start"))
      assert.is_true(has(problems, "Panel.Avalanche.Open.Fill.Time: in by Reveal's start"))
      s = copy(TEST)
      s.Open.Fill.Time = { 0.5, 0.55 }
      assert.is_true(has(avalanche:Check(s, HIGHMOUNTAIN), "Panel.Avalanche.Open.Fill.Time: at least "
        .. avalanche.FILL_IN .. " long"))
      assert.is_true(avalanche.FILL_IN >= avalanche.FADE_TIME)
    end)

    it("holds every eased growth to PANEL_FADE or more (a size change under 0.35 a frame at 30 a second)", function()
      local s = copy(TEST)
      s.Open.Burr.Time = { 0, 0.12 }
      s.Open.Tines.Time = 0.1
      s.Open.Palm.Time = { 0.52, 0.62 }
      s.Close.Front.Time = { 0.3, 0.4 }
      s.Close.Drift.Time = { 0.85, 0.95 }
      local problems = avalanche:Check(s, HIGHMOUNTAIN)
      for _, path in ipairs({ "Open.Burr.Time", "Open.Tines.Time", "Open.Palm.Time", "Close.Front.Time",
        "Close.Drift.Time" }) do
        assert.is_true(has(problems, "Panel.Avalanche." .. path .. ": at least 0.15 long"), path)
      end
      -- smoothstep's steepest, 1.5 a span: at PANEL_FADE under 0.35 of the part a frame at 30 a second.
      assert.is_true(1.5 / avalanche.PANEL_FADE / 30 <= 0.35)
    end)

    it("orders the close: the body up by Vanish over FADE_TIME, the front from Vanish's end and the rumble's start, the "
      .. "drift from the front's start and full no sooner than its end, Out from the drift full", function()
      local s = copy(TEST)
      s.Close.Body.In = { 0, 0.15 }
      s.Close.Front.Time = { 0.25, 0.85 }
      local problems = avalanche:Check(s, HIGHMOUNTAIN)
      assert.is_true(has(problems, "Panel.Avalanche.Close.Body.In: up by Vanish's start"))
      assert.is_true(has(problems, "Panel.Avalanche.Close.Front.Time: from Vanish's end"))
      s = copy(TEST)
      s.Close.Body.In = { 0, 0.08 }
      assert.is_true(has(avalanche:Check(s, HIGHMOUNTAIN), "Panel.Avalanche.Close.Body.In: at least 0.12 long"))
      s = copy(TEST)
      s.Close.Rumble.Time = { 0.35, 0.5 }
      assert.is_true(has(avalanche:Check(s, HIGHMOUNTAIN), "Panel.Avalanche.Close.Front.Time: from the rumble's start"))
      s = copy(TEST)
      s.Close.Drift.Time = { 0.2, 0.7 }
      problems = avalanche:Check(s, HIGHMOUNTAIN)
      assert.is_true(has(problems, "Panel.Avalanche.Close.Drift.Time: from the front's start"))
      assert.is_true(has(problems, "Panel.Avalanche.Close.Drift.Time: full no sooner than the front's end"))
      s = copy(TEST)
      s.Close.Drift.Out = { 0.9, 1.2 }
      assert.is_true(has(avalanche:Check(s, HIGHMOUNTAIN), "Panel.Avalanche.Close.Drift.Out: from the drift full"))
      s.Close.Drift.Out = { 1.0, 1.05 }
      assert.is_true(has(avalanche:Check(s, HIGHMOUNTAIN), "Panel.Avalanche.Close.Drift.Out: at least 0.12 long"))
    end)

    it("needs what a run needs of each part, and art for every part it draws", function()
      local s = copy(TEST)
      s.Open.Burr.Size = nil
      s.Open.Beam.Width = nil
      s.Open.Tines.Length = nil
      s.Open.Palm.Time = nil
      s.Open.Runes.Time = nil
      s.Open.Fill.Cell = nil
      s.Open.Dust.Life = nil
      s.Close.Body.Cell = nil
      s.Close.Front.Size = nil
      s.Close.Rocks.Count = nil
      s.Close.Drift.Height = nil
      s.Close.Drift.Out = nil
      s.Close.Powder.Life = nil
      s.Close.Glints.Size = nil
      s.Close.Rumble.Time = nil
      local problems = avalanche:Check(s, HIGHMOUNTAIN)
      for _, want in ipairs({ "Open.Burr.Size: more than nothing", "Open.Beam.Width: two numbers more than nothing",
        "Open.Tines.Length: two numbers more than nothing", "Open.Palm.Time: two numbers from 0",
        "Open.Runes.Time: two numbers from 0", "Open.Fill.Cell: more than nothing", "Open.Dust.Life: more than nothing",
        "Close.Body.Cell: more than nothing", "Close.Front.Size: two numbers more than nothing",
        "Close.Rocks.Count: a whole number from 0", "Close.Drift.Height: a share more than nothing, at most 1",
        "Close.Drift.Out: two numbers from 0", "Close.Powder.Life: more than nothing",
        "Close.Glints.Size: two numbers more than nothing", "Close.Rumble.Time: two numbers from 0" }) do
        assert.is_true(has(problems, "Panel.Avalanche." .. want), want)
      end
      s = copy(TEST)
      for _, P in ipairs({ s.Open.Burr, s.Open.Beam, s.Open.Tines, s.Open.Palm, s.Open.Runes, s.Open.Fill, s.Open.Dust,
        s.Close.Body, s.Close.Drift, s.Close.Powder, s.Close.Glints }) do
        P.Texture = nil
      end
      s.Open.Beam.Tip, s.Close.Front.Textures, s.Close.Rocks.Textures = nil, nil, nil
      problems = avalanche:Check(s, HIGHMOUNTAIN)
      for _, path in ipairs({ "Open.Burr.Texture", "Open.Beam.Texture", "Open.Tines.Texture", "Open.Palm.Texture",
        "Open.Runes.Texture", "Open.Fill.Texture", "Open.Dust.Texture", "Close.Body.Texture", "Close.Drift.Texture",
        "Close.Powder.Texture", "Close.Glints.Texture", "Open.Beam.Tip" }) do
        assert.is_true(has(problems, "Panel.Avalanche." .. path .. ": a texture"), path)
      end
      assert.is_true(has(problems, "Panel.Avalanche.Close.Front.Textures: a texture or a list of them"))
      assert.is_true(has(problems, "Panel.Avalanche.Close.Rocks.Textures: a list of textures"))
      -- A sift needs its art.
      s = copy(TEST)
      s.Close.Rumble.Texture = nil
      assert.is_true(has(avalanche:Check(s, HIGHMOUNTAIN), "Panel.Avalanche.Close.Rumble.Texture: a texture"))
      s.Close.Rumble.Sift = 0
      assert.is_false(has(avalanche:Check(s, HIGHMOUNTAIN), "Close.Rumble.Texture"))
    end)

    it("refuses what the runtime cannot run: counts, shares, sizes out of range", function()
      local s = copy(TEST)
      s.Open.Tines.Count = 2.5
      s.Open.Dust.Count = -1
      s.Open.Beam.Band = { 0.8, 0.2 }
      s.Open.Beam.TipEnd = 0
      s.Open.Beam.Width = { 30, 0 }
      s.Open.Tines.Lean = 1
      s.Open.Tines.Length = { 64, 28 }
      s.Close.Body.Jitter = 0.5
      s.Close.Drift.Height = 1.5
      s.Close.Drift.Settle = 1
      s.Close.Rocks.Bounce = 1.5
      s.Close.Front.Billow = -1
      s.Close.Rumble.Tremble = -2
      local problems = avalanche:Check(s, HIGHMOUNTAIN)
      for _, want in ipairs({ "Open.Tines.Count: a whole number from 0", "Open.Dust.Count: a whole number from 0",
        "Open.Beam.Band: two shares", "Open.Beam.TipEnd: a share more than nothing, at most 1",
        "Open.Beam.Width: two numbers more than nothing", "Open.Tines.Lean: a share from 0, below 1",
        "Open.Tines.Length: two numbers more than nothing, the first no larger",
        "Close.Body.Jitter: a share from 0, below a half", "Close.Drift.Height: a share more than nothing, at most 1",
        "Close.Drift.Settle: a share from 0, below 1", "Close.Rocks.Bounce: a share from 0, below 1",
        "Close.Front.Billow: no less than nothing", "Close.Rumble.Tremble: no less than nothing" }) do
        assert.is_true(has(problems, "Panel.Avalanche." .. want), want)
      end
    end)

    it("names a colour or texture its theme does not have, every one a part names, in lists too (Troll review 3)",
      function()
      local s = copy(TEST)
      s.Open.Beam.Tip, s.Open.Runes.Color, s.Open.Fill.Tint = "NoTip", "Nope", "Nope2"
      s.Open.Dust.Colors = { "Antler", "Nope3" }
      s.Close.Front.Textures = { "HighmountainPuff", "NoPuff" }
      s.Close.Rocks.Textures = { "NoRock" }
      s.Close.Front.Colors = { "Nope4" }
      s.Close.Rumble.Color = "Nope5"
      s.Close.Drift.Color = "Nope6"
      local problems = avalanche:Check(s, HIGHMOUNTAIN)
      for _, want in ipairs({ "Open.Beam.Tip: no texture named NoTip", "Open.Runes.Color: no color named Nope",
        "Open.Fill.Tint: no color named Nope2", "Open.Dust.Colors: no color named Nope3",
        "Close.Front.Textures: no texture named NoPuff", "Close.Rocks.Textures: no texture named NoRock",
        "Close.Front.Colors: no color named Nope4", "Close.Rumble.Color: no color named Nope5",
        "Close.Drift.Color: no color named Nope6" }) do
        assert.is_true(has(problems, "Panel.Avalanche." .. want), want)
      end
      s = copy(TEST)
      s.Open.Runes.Color, s.Open.Beam.Tip, s.Close.Drift.Texture = { 1, 0, 0, 1 }, "Interface\\t.png", 12345
      assert.are.same({}, avalanche:Check(s, HIGHMOUNTAIN))
      assert.is_true(has(avalanche:Check(copy(SHIPPED), { Palette = {}, Textures = {} }),
        "Panel.Avalanche.Open.Burr.Texture: no texture named HighmountainBurr"))
      -- What Check refuses, Begin cannot draw.
      s = copy(TEST)
      s.Close.Front.Colors = { "Nope" }
      theme(s)
      assert.is_false(pcall(avalanche.Begin, avalanche, panelOn(), "Close"))
    end)

    it("names a colour or texture as BetterBags resolves it: the theme's own, else what it inherits from Default",
      function()
      local raw = { Palette = {}, Textures = {} }
      local only = { Open = { Reveal = { 0.76, 0.95 }, Away = { 0.95, 1.1 },
        Burr = { Texture = "Glow", Color = "White", Size = 48, Time = { 0, 0.16 } } } }
      local problems = avalanche:Check(only, raw)
      assert.is_false(has(problems, "Open.Burr.Color"))
      assert.is_false(has(problems, "Open.Burr.Texture"))
      only.Open.Burr.Color = "NoSuchColour"
      assert.is_true(has(avalanche:Check(only, raw), "Panel.Avalanche.Open.Burr.Color: no color named NoSuchColour"))
    end)

    it("caps what a run makes, each part and together", function()
      local s = copy(TEST)
      s.Open.Tines.Count = avalanche.MAX_TINES + 1
      s.Open.Dust.Count = avalanche.MAX_MOTES + 1
      s.Close.Front.Count = avalanche.MAX_PUFFS + 1
      s.Close.Rocks.Count = avalanche.MAX_ROCKS + 1
      s.Close.Powder.Count = avalanche.MAX_MOTES + 1
      s.Close.Glints.Count = avalanche.MAX_MOTES + 1
      s.Close.Rumble.Sift = avalanche.MAX_MOTES + 1
      local problems = avalanche:Check(s, HIGHMOUNTAIN)
      for _, want in ipairs({ "Open.Tines.Count: at most " .. avalanche.MAX_TINES,
        "Open.Dust.Count: at most " .. avalanche.MAX_MOTES, "Close.Front.Count: at most " .. avalanche.MAX_PUFFS,
        "Close.Rocks.Count: at most " .. avalanche.MAX_ROCKS, "Close.Powder.Count: at most " .. avalanche.MAX_MOTES,
        "Close.Glints.Count: at most " .. avalanche.MAX_MOTES, "Close.Rumble.Sift: at most " .. avalanche.MAX_MOTES }) do
        assert.is_true(has(problems, "Panel.Avalanche." .. want), want)
      end
      assert.is_true(avalanche.MAX_CELLS <= 64)
      -- Together: tines and dust, and the close's puffs, rocks, sift, powder and glints.
      s = copy(TEST)
      s.Open.Tines.Count = avalanche.MAX_TINES
      s.Open.Dust.Count = avalanche.OPEN_EXTRA - avalanche.MAX_TINES + 1
      assert.is_true(has(avalanche:Check(s, HIGHMOUNTAIN), "Panel.Avalanche.Open.Dust.Count: at most "
        .. avalanche.OPEN_EXTRA .. " with the tines"))
      s.Open.Dust.Count = s.Open.Dust.Count - 1
      assert.are.same({}, avalanche:Check(s, HIGHMOUNTAIN))
      s = copy(TEST)
      s.Close.Front.Count, s.Close.Rocks.Count = avalanche.MAX_PUFFS, avalanche.MAX_ROCKS
      s.Close.Rumble.Sift, s.Close.Powder.Count = 20, 20
      s.Close.Glints.Count = avalanche.CLOSE_EXTRA - avalanche.MAX_PUFFS - avalanche.MAX_ROCKS - 40 + 1
      assert.is_true(has(avalanche:Check(s, HIGHMOUNTAIN), "Panel.Avalanche.Close.Glints.Count: at most "
        .. avalanche.CLOSE_EXTRA .. " with the puffs, rocks, sift, powder and glints"))
      s.Close.Glints.Count = s.Close.Glints.Count - 1
      assert.are.same({}, avalanche:Check(s, HIGHMOUNTAIN))
    end)

    it("takes fewer textures than the cost ceiling for any data Check takes, by construction: the open under 100, the "
      .. "close under 164", function()
      assert.is_true(avalanche.OPEN_PARTS + avalanche.FILL_CELLS + avalanche.OPEN_EXTRA < 100)
      assert.is_true(avalanche.MAX_CELLS + avalanche.CLOSE_PARTS + avalanche.CLOSE_EXTRA < 164)
      local s = copy(SHIPPED)
      s.Open.Tines.Count = avalanche.MAX_TINES
      s.Open.Dust.Count = avalanche.OPEN_EXTRA - avalanche.MAX_TINES
      s.Close.Front.Count, s.Close.Rocks.Count = avalanche.MAX_PUFFS, avalanche.MAX_ROCKS
      s.Close.Rumble.Sift, s.Close.Powder.Count = 20, 20
      s.Close.Glints.Count = avalanche.CLOSE_EXTRA - avalanche.MAX_PUFFS - avalanche.MAX_ROCKS - 40
      assert.are.same({}, avalanche:Check(s, HIGHMOUNTAIN))
      theme(s)
      for _, size in ipairs({ { 800, 900, 0.75 }, { 1000, 458, 1 }, { 210, 151.2, 0.7 }, { 1400, 2000, 1 } }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = avalanche:Begin(bodyOn("RIGHT", size[1] * size[3], size[2] * size[3], size[3]), phase)
          local cap = phase == "Open" and 100 or 164
          assert.is_true(#run.taken < cap, string.format("%s %s x %s takes %d", phase, size[2], size[1], #run.taken))
          run:Release()
        end
      end
    end)

    it("needs the part each part belongs to", function()
      local s = copy(TEST)
      s.Open.Burr, s.Close.Front = nil, nil
      local problems = avalanche:Check(s, HIGHMOUNTAIN)
      for _, want in ipairs({ "Open.Beam: needs Burr", "Close.Body: needs Front", "Close.Rocks: needs Front",
        "Close.Drift: needs Front" }) do
        assert.is_true(has(problems, "Panel.Avalanche." .. want), want)
      end
      s = copy(TEST)
      s.Open.Beam, s.Close.Body, s.Close.Drift = nil, nil, nil
      problems = avalanche:Check(s, HIGHMOUNTAIN)
      for _, want in ipairs({ "Open.Tines: needs Beam", "Open.Palm: needs Beam", "Open.Runes: needs Beam",
        "Open.Fill: needs Beam", "Open.Dust: needs Beam", "Close.Front: needs Body", "Close.Rumble: needs Body",
        "Close.Powder: needs Drift", "Close.Glints: needs Drift" }) do
        assert.is_true(has(problems, "Panel.Avalanche." .. want), want)
      end
      assert.are.same({}, avalanche:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3,
        Vanish = { 0, 0.3 } } }, HIGHMOUNTAIN))
      s = copy(TEST)
      s.Open.Tines, s.Open.Palm, s.Open.Runes, s.Open.Fill, s.Open.Dust = nil, nil, nil, nil, nil
      s.Close.Rumble, s.Close.Rocks, s.Close.Powder, s.Close.Glints = nil, nil, nil, nil
      assert.are.same({}, avalanche:Check(s, HIGHMOUNTAIN))
    end)

    it("needs every window and life long enough, and numbers that are finite", function()
      local s = copy(TEST)
      s.Open.Beam.Time = { 0.04, 0.06 }
      s.Open.Runes.Time = { 0.54, 0.55 }
      local problems = avalanche:Check(s, HIGHMOUNTAIN)
      assert.is_true(has(problems, "Panel.Avalanche.Open.Beam.Time: at least 0.03 long"))
      assert.is_true(has(problems, "Panel.Avalanche.Open.Runes.Time: at least 0.03 long"))
      s = copy(TEST)
      s.Open.Dust.Life = 0.05
      s.Close.Powder.Life = { 0.2, 0.3 }
      s.Close.Glints.Life = 0.2
      problems = avalanche:Check(s, HIGHMOUNTAIN)
      assert.is_true(has(problems, "Panel.Avalanche.Open.Dust.Life: at least 0.24 long"))
      assert.is_true(has(problems, "Panel.Avalanche.Close.Powder.Life: at least 0.24 long"))
      assert.is_true(has(problems, "Panel.Avalanche.Close.Glints.Life: at least 0.24 long"))
      s = copy(TEST)
      s.Open.Burr.Size = math.huge
      s.Close.Front.Billow = 0 / 0
      s.Close.Drift.Time = { 0.6, math.huge }
      s.Open.Beam.Width = { 30, math.huge }
      problems = avalanche:Check(s, HIGHMOUNTAIN)
      for _, path in ipairs({ "Open.Burr.Size", "Close.Front.Billow", "Close.Drift.Time", "Open.Beam.Width" }) do
        assert.is_true(has(problems, "Panel.Avalanche." .. path), path)
      end
    end)

    it("lists in its key tables every key the shipped numbers give, and every key design.md names", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      local O, C = SHIPPED.Open, SHIPPED.Close
      each(SHIPPED, avalanche.KEYS, "Avalanche")
      each(O, avalanche.OPEN_KEYS, "Open")
      for _, n in ipairs({ "Burr", "Beam", "Tines", "Palm", "Runes", "Fill", "Dust" }) do
        each(O[n], avalanche[n:upper() .. "_KEYS"], n)
      end
      each(C, avalanche.CLOSE_KEYS, "Close")
      for _, n in ipairs({ "Rumble", "Body", "Front", "Rocks", "Drift", "Powder", "Glints" }) do
        each(C[n], avalanche[n:upper() .. "_KEYS"], n)
      end
      local named = {
        { avalanche.OPEN_KEYS, { "Reveal", "Away", "Margin", "Burr", "Beam", "Tines", "Palm", "Runes", "Fill", "Dust" } },
        { avalanche.BURR_KEYS, { "Texture", "Color", "Size", "Time" } },
        { avalanche.BEAM_KEYS, { "Texture", "Tip", "Color", "Width", "Time", "Band", "TipEnd" } },
        { avalanche.TINES_KEYS, { "Texture", "Color", "Count", "Length", "Width", "Time", "Lean" } },
        { avalanche.PALM_KEYS, { "Texture", "Color", "Size", "Time" } },
        { avalanche.RUNES_KEYS, { "Texture", "Color", "Time" } },
        { avalanche.FILL_KEYS, { "Texture", "Tile", "Cell", "Time", "Tint" } },
        { avalanche.DUST_KEYS, { "Texture", "Colors", "Count", "Size", "Life", "Drift" } },
        { avalanche.CLOSE_KEYS, { "Hide", "Vanish", "Margin", "Rumble", "Body", "Front", "Rocks", "Drift", "Powder",
          "Glints" } },
        { avalanche.RUMBLE_KEYS, { "Time", "Tremble", "Sift" } },
        { avalanche.BODY_KEYS, { "Texture", "Tile", "In", "Cell", "Jitter" } },
        { avalanche.FRONT_KEYS, { "Texture", "Textures", "Colors", "Count", "Size", "Time", "Billow" } },
        { avalanche.ROCKS_KEYS, { "Textures", "Count", "Size", "Bounce", "Spin" } },
        { avalanche.DRIFT_KEYS, { "Texture", "Color", "Height", "Time", "Settle" } },
        { avalanche.POWDER_KEYS, { "Texture", "Count", "Size", "Life", "Rise", "Drift" } },
        { avalanche.GLINTS_KEYS, { "Texture", "Colors", "Count", "Size", "Life" } },
      }
      for _, n in ipairs(named) do
        for _, k in ipairs(n[2]) do assert.is_true(n[1][k] == true, k) end
      end
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(avalanche:Spec())
      assert.is_false(avalanche:Opens())
      assert.is_false(avalanche:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.is_true(avalanche:Opens() and avalanche:Closes())
      assert.are.equal(0.95, avalanche:OpenTime())
      assert.are.equal(0.95, avalanche:OpenLock())
      assert.are.equal(0.3, avalanche:CloseTime())
    end)

    it("knows when each phase's last part has gone, for a body given or the largest the screen holds: no run lingers "
      .. "past it", function()
      for _, which in ipairs({ "test", "shipped" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          for seed = 1, 3 do
            for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 }, { 600, 400, 1 }, { 30, 20, 1 }, { 0, 0, 1 },
              { 4000, 3000, 1 } }) do
              if which == "test" then theme(copy(TEST)) else shipped() end
              seeded(seed * 31)
              local panel = bodyOn("RIGHT", size[1], size[2], size[3])
              local run = avalanche:Begin(panel, phase)
              local bound = avalanche:ClearTime(phase, panel)
              assert.is_true(run.clear <= bound + 1e-9, string.format("%s %s %s %s x %s: lingers %.3f past %.3f", which,
                phase, seed, size[2], size[1], run.clear, bound))
              assert.is_true(bound <= run.clear + 1.5, string.format("%s %s %s: %.3f for %.3f", which, phase, size[2],
                bound, run.clear))
              if size[1] <= UIParent:GetHeight() and size[2] <= UIParent:GetWidth() then
                assert.is_true(run.clear <= avalanche:ClearTime(phase) + 1e-9, which .. " " .. phase .. " no body "
                  .. size[2])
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
      local s = copy(TEST)
      s.Open = { Reveal = { 0.2, 0.5 } }
      s.Close = { Hide = 0.3, Vanish = { 0, 0.3 } }
      theme(s)
      assert.is_true(near(avalanche:ClearTime("Open"), 0.5))
      assert.is_true(near(avalanche:ClearTime("Close"), 0.3))
      shipped()
      for _, size in ipairs({ { UIParent:GetHeight(), 458, 0.5 }, { UIParent:GetHeight(), 300, 0.5 } }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = avalanche:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), phase)
          assert.is_true(run.clear <= avalanche:ClearTime(phase) + 1e-9, phase)
          run:Release()
        end
      end
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels and Siphon's, taking no mouse", function()
      local layer = avalanche:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(53, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = avalanche:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(avalanche:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("a moose antler growing into the window's frame", function()
    it("shows the panel over its Reveal, none before", function()
      local run = avalanche:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.5))
      assert.are.equal(0, run:Unfold(0.76))
      assert.is_true(near(run:Unfold(0.855), smoothstep(0.76, 0.95, 0.855)))
      assert.are.equal(1, run:Unfold(0.95))
      run:Release()
    end)

    it("pushes the burr up at the body's bottom inner corner, growing and fading in by time", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = avalanche:Begin(panelOn(side), "Open")
        local cornerX = side == "RIGHT" and 1000 or 1400
        local lastY, lastSize
        for at = 0.005, 0.16, 0.005 do
          run:Draw(at)
          local x, y = middle(run.burr)
          assert.is_true(math.abs(x - cornerX) <= 1, side .. " " .. x)
          if lastY then
            assert.is_true(y >= lastY - 1e-6, "rises")
            assert.is_true(extent(run.burr) >= lastSize - 1e-6, "grows")
          end
          lastY, lastSize = y, extent(run.burr)
        end
        assert.is_true(near(lastY, 300, 1), "at the bottom: " .. lastY)
        run:Draw(0.06)
        assert.is_true(near(seen(run.burr) / run:owns()[run.burr], 0.5, 1e-6))
        run:Release()
      end
    end)

    it("grows the beam's way up the inner side, round the top inner corner and along the top, no jump in place or "
      .. "direction", function()
      local run = avalanche:Begin(panelOn(), "Open")
      local P = run.path
      local x0, y0, tx0, ty0 = run:pathAt(0)
      assert.is_true(near(x0, 1000) and near(y0, 300))
      assert.is_true(near(tx0, 0) and near(ty0, 1))
      local xe, ye, txe, tye = run:pathAt(P.total)
      assert.is_true(near(ye, 900) and near(txe, 1) and near(tye, 0))
      assert.is_true(xe > 1200 and xe < 1400, xe)
      local px, py, ptx, pty
      for d = 0, P.total, P.total / 2000 do
        local x, y, tx, ty = run:pathAt(d)
        assert.is_true(near(tx * tx + ty * ty, 1, 1e-9))
        assert.is_true(x >= 1000 - 1e-6 and y <= 900 + 1e-6)
        if px then
          assert.is_true(math.sqrt((x - px) ^ 2 + (y - py) ^ 2) <= P.total / 2000 + 1e-6, "no jump at " .. d)
          assert.is_true(tx * ptx + ty * pty >= math.cos(0.05), "no turn at " .. d)
        end
        px, py, ptx, pty = x, y, tx, ty
      end
      run:Release()
    end)

    it("grows fast then eases, its tip never faster than TRAVEL_SPEED, drawn out on a huge body with everything after "
      .. "it", function()
      local run = avalanche:Begin(panelOn(), "Open")
      assert.are.equal(0, run.delay)
      local early = run:tipAt(0.04 + 0.48 * 0.25) - run:tipAt(0.04)
      local late = run:tipAt(0.52) - run:tipAt(0.52 - 0.48 * 0.25)
      assert.is_true(early > 1.5 * late, early .. " " .. late)
      assert.is_true(near(run:tipAt(0.52), run.path.total))
      run:Release()
      run = avalanche:Begin(bodyOn("RIGHT", 4000, 3000), "Open")
      assert.is_true(run.delay > 0)
      local most = avalanche.TRAVEL_SPEED * 0.0005 + 1e-6
      local was
      for at = 0, run.beamTo, 0.0005 do
        local x, y = run:pathAt(run:tipAt(at))
        if was then assert.is_true(math.sqrt((x - was[1]) ^ 2 + (y - was[2]) ^ 2) <= most) end
        was = { x, y }
      end
      assert.is_true(near(run:palmAt(0.52 + run.delay), 0))
      assert.is_true(run:palmAt(0.53 + run.delay) > 0)
      run:Release()
    end)

    it("tapers the beam from its base to its end, tiling its bone along the length at the art's aspect, no seam "
      .. "moving as it grows", function()
      local run = avalanche:Begin(panelOn(), "Open")
      assert.is_true(run:widthAt(0) > run:widthAt(run.path.total))
      assert.is_true(near(run:widthAt(0), 40) and near(run:widthAt(run.path.total), 24))
      -- The art's u runs one repeat for every BEAM_ASPECT of the canvas's height along it (the bone is Band of it).
      for _, d in ipairs({ 10, 200, 600 }) do
        local du = (run:uAt(d + 1) - run:uAt(d - 1)) / 2
        local tall = run:widthAt(d) / (0.8 - 0.2)
        assert.is_true(near(du, 1 / (avalanche.BEAM_ASPECT * tall), 1e-4), d .. " " .. du)
      end
      -- A segment's art where it starts does not move as the beam grows.
      run:Draw(0.2)
      local seg = run.segs[1]
      local a = { seg.quad:GetTexCoord() }
      run:Draw(0.3)
      local b = { seg.quad:GetTexCoord() }
      assert.is_true(near(a[1], b[1]) and near(a[3], b[3]))
      run:Draw(0.5)
      for _, sg in ipairs(run.segs) do
        if sg.quad:IsShown() then
          local uv = { sg.quad:GetTexCoord() }
          assert.is_true(near(uv[1], run:uAt(sg.s0), 1e-6))
        end
      end
      run:Release()
    end)

    it("fades the chain in by time where it reached, evenly along it: from its start's strength to nothing at its "
      .. "growing end", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = avalanche:Begin(panelOn(side), "Open")
        local checked = 0
        for at = 0.1, 0.5, 0.05 do
          run:Draw(at)
          local reach = run:chainAt(at)
          for _, sg in ipairs(run.segs) do
            if sg.quad:IsShown() and reach < sg.s1 then
              local g = sg.quad._gradient
              assert.is_not_nil(g, side)
              -- Unmirrored the gradient runs from the segment's start (left) to its growing end (right); mirrored the
              -- other way round.
              local start, grow = g.min.a, g.max.a
              if side == "LEFT" then start, grow = grow, start end
              local own = run:owns()[sg.quad]
              assert.is_true(near(grow / own, 0, 1e-6), side .. " " .. at .. " " .. grow)
              local want = math.min(clamp((at - sg.from) / avalanche.FADE_TIME, 0, 1), 1)
              assert.is_true(near(start / own, want, 1e-6), side .. " " .. at)
              checked = checked + 1
            end
          end
        end
        assert.is_true(checked > 3)
        run:Release()
      end
    end)

    it("buds each tine as the tip passes its root, growing it smoothly, pointing out from the body and up, inside the "
      .. "body grown by Margin", function()
      for _, margin in ipairs({ 100, 0 }) do
        local s = copy(TEST)
        s.Open.Margin = margin
        theme(s)
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          local run = avalanche:Begin(panelOn(side), "Open")
          assert.are.equal(9, #run.tines)
          for i, n in ipairs(run.tines) do
            assert.is_true(near(n.born, run:tipTime(n.s), 1e-6), "budding as the tip passes " .. i)
            local len = run:tineAt(n, n.born - 0.001)
            assert.are.equal(0, len)
            local was = 0
            for at = n.born, n.born + n.grow, 1 / 60 do
              local l = run:tineAt(n, at)
              assert.is_true(l >= was - 1e-9 and l - was <= 0.35 * n.len + 1e-9, "smoothly " .. i)
              was = l
            end
            -- Out and up: away from the body's inner side and toward its top, unmirrored.
            assert.is_true(math.cos(n.ang) <= 1e-6 and math.sin(n.ang) > 0, "tine " .. i .. " " .. n.ang)
            -- Its length itself cut where it would leave the body grown by Margin (not left to the draw's backstop).
            local tx, ty = n.x + math.cos(n.ang) * n.len, n.y + math.sin(n.ang) * n.len
            assert.is_true(tx >= L - margin - 1e-6 and tx <= L + 400 + margin + 1e-6 and ty >= T - 600 - margin - 1e-6
              and ty <= T + margin + 1e-6, string.format("tine %d's tip at %.1f, %.1f", i, tx, ty))
          end
          for at = 0, run.clear, 0.01 do
            run:Draw(at)
            for _, n in ipairs(run.tines) do
              if n.texture:IsShown() then
                within(n.texture, L - margin, L + 400 + margin, T - 600 - margin, T + margin, side .. " tine")
              end
            end
          end
          run:Release()
        end
      end
      -- The crown: longest near the top inner corner.
      local run = avalanche:Begin(bodyOn("RIGHT", 1000, 458), "Open")
      local best, at = 0, nil
      for _, n in ipairs(run.tines) do
        if n.len > best then best, at = n.len, n end
      end
      local x, y = run:pathAt(at.s)
      assert.is_true(x < 1000 + 458 / 2 and y > 900 - 1000 / 2, x .. " " .. y)
      run:Release()
    end)

    it("unfolds the palm from its root at the beam's end, over the top outer corner, inside the body grown by Margin",
      function()
      for _, margin in ipairs({ 100, 0 }) do
        local s = copy(TEST)
        s.Open.Margin = margin
        theme(s)
        local run = avalanche:Begin(panelOn(), "Open")
        local ex, ey = run:pathAt(run.path.total)
        local was = 0
        for at = 0.52, 0.8, 1 / 60 do
          run:Draw(at)
          local k = run:palmAt(at)
          assert.is_true(k >= was - 1e-9 and k - was <= 0.35, "unfolds smoothly")
          was = k
          if run.palm:IsShown() then
            within(run.palm, L - margin, L + 400 + margin, T - 600 - margin, T + margin, "palm")
            local _, u, _, d = cornerAt(run.palm, ex, ey)
            assert.is_true(near(u, 0, 1e-6) and d <= 40, "from its root " .. d)
          end
        end
        local l, r = box(run.palm)
        assert.is_true(r > 1400 - 1e-6 or margin == 0, "over the outer corner " .. r)
        assert.is_true(l < 1400, l)
        run:Release()
      end
    end)

    it("takes the gentler of two fades, never their product: a late palm coming in as the antler goes", function()
      local s = copy(TEST)
      s.Open.Palm.Time = { 0.9, 1.05 }
      assert.are.same({}, avalanche:Check(s, HIGHMOUNTAIN))
      theme(s)
      local run = avalanche:Begin(panelOn(), "Open")
      for _, at in ipairs({ 0.96, 1.0, 1.04 }) do
        local _, a = run:palmAt(at)
        local fadeIn, away = clamp((at - 0.9) / avalanche.FADE_TIME, 0, 1), 1 - clamp((at - 0.95) / 0.17, 0, 1)
        assert.is_true(near(a, math.min(fadeIn, away), 1e-9), at .. " " .. a)
      end
      run:Release()
    end)

    it("lights the runes in a wave from the burr to the palm after the beam has grown, fading out after Reveal",
      function()
      local run = avalanche:Begin(panelOn(), "Open")
      run:Draw(0.53)
      for _, sg in ipairs(run.segs) do assert.is_false(sg.rune:IsShown() and alpha(sg.rune) > 0) end
      local first, last = run.segs[1], run.segs[#run.segs]
      run:Draw(0.62)
      assert.is_true(seen(first.rune) > seen(last.rune))
      run:Draw(0.9)
      assert.is_true(seen(last.rune) > 0 and seen(first.rune) > 0)
      run:Draw(1.12 + 1e-6)
      for _, sg in ipairs(run.segs) do assert.is_true(seen(sg.rune) <= 1e-9) end
      run:Release()
    end)

    it("grows the body's own art in as cells that tile it exactly, at the art's Tile, both sides", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = avalanche:Begin(panelOn(side), "Open")
        run:Draw(0.9)
        local sum = 0
        for _, c in ipairs(run.fill) do
          sum = sum + area(c.texture)
          local p, u, v, d = cornerAt(c.texture, side == "RIGHT" and c.c[1].x or 2400 - c.c[1].x, c.c[1].y)
          assert.is_true(d < 1e-6)
          -- The art the right way round on either side: u from the body's left as drawn.
          assert.is_true(near(u, (p[1] - 1000) / 200, 1e-6) and near(v, (900 - p[2]) / 200, 1e-6), side)
        end
        assert.is_true(near(sum, 400 * 600, 1e-3), sum)
        assert.is_true(#run.fill <= avalanche.FILL_CELLS)
        run:Release()
      end
    end)

    it("brings each cell in by time from the Tint, ordered by its distance from the antler, all in by Reveal's start, "
      .. "settling from a little smaller", function()
      local run = avalanche:Begin(panelOn(), "Open")
      local function far(c)
        local best = math.huge
        for d = 0, run.path.total, 2 do
          local x, y = run:pathAt(d)
          best = math.min(best, math.sqrt((c.mx - x) ^ 2 + (c.my - y) ^ 2))
        end
        return best
      end
      local nearest, farthest
      for _, c in ipairs(run.fill) do
        if not nearest or far(c) < far(nearest) then nearest = c end
        if not farthest or far(c) > far(farthest) then farthest = c end
      end
      assert.is_true(nearest.start < farthest.start)
      for _, c in ipairs(run.fill) do
        assert.is_true(c.start >= 0.3 - 1e-9 and c.start + avalanche.FILL_IN <= 0.74 + 1e-9)
        run:Draw(c.start + avalanche.FILL_IN / 2)
        assert.is_true(near(seen(c.texture) / c.color[4], 0.5, 1e-6))
      end
      run:Draw(0.76)
      for _, c in ipairs(run.fill) do assert.is_true(near(seen(c.texture), 1)) end
      -- Smaller as it comes in, its size by time.
      local c = run.fill[1]
      run:Draw(c.start + 0.01)
      local small = area(c.texture)
      run:Draw(c.start + avalanche.FILL_IN)
      assert.is_true(small < area(c.texture))
      run:Release()
    end)

    it("sheds dust from the burr and the growing tip, drifting, faded in and out by time, never cut", function()
      local run = avalanche:Begin(panelOn(), "Open")
      assert.are.equal(22, #run.motes)
      for _, m in ipairs(run.motes) do
        assert.is_true(m.stop - m.born >= 2 * avalanche.FADE_TIME - 1e-9)
        run:Draw(m.born + avalanche.FADE_TIME / 2)
        assert.is_true(near(seen(m.texture) / m.color[4], 0.5, 1e-6))
        run:Draw(m.stop - avalanche.FADE_TIME / 2)
        assert.is_true(near(seen(m.texture) / m.color[4], 0.5, 1e-6))
      end
      run:Release()
    end)

    it("draws the mirror image on a panel on the left of the screen", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        seeded(5)
        local right = avalanche:Begin(panelOn("RIGHT"), phase)
        seeded(5)
        local left = avalanche:Begin(panelOn("LEFT"), phase)
        for _, at in ipairs({ 0.1, 0.4, 0.6, 0.9, 1.2 }) do
          right:Draw(at)
          left:Draw(at)
          assert.are.same(shapes(right, false), shapes(left, true, 1200), phase .. " " .. at)
        end
        right:Release()
        left:Release()
      end
    end)
  end)

  describe("an avalanche burying it", function()
    it("fades the panel over Vanish and hides it at Hide", function()
      local run = avalanche:Begin(panelOn(), "Close")
      assert.are.equal(1, run:Raise(0.1))
      assert.is_true(near(run:Raise(0.21), 1 - smoothstep(0.12, 0.3, 0.21)))
      assert.are.equal(0, run:Raise(0.3))
      run:Release()
    end)

    it("lays the body's art over the panel over In, as at most MAX_CELLS cells that tile it exactly, both sides",
      function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = avalanche:Begin(panelOn(side), "Close")
        run:Draw(0.06)
        local sum = 0
        for _, c in ipairs(run.cells) do
          assert.is_true(near(seen(c.texture) / c.color[4], 0.5, 1e-6))
        end
        -- Laid where they lie (no rumble yet at 0): the lattice tiles the body.
        for _, c in ipairs(run.cells) do
          local p = c.c
          local q = { p[1], p[2], p[4], p[3] }
          local a = 0
          for i = 1, 4 do
            local m, n = q[i], q[i % 4 + 1]
            a = a + m.x * n.y - n.x * m.y
          end
          sum = sum + math.abs(a) / 2
          local fromLeft = side == "RIGHT" and p[1].x - 1000 or 1400 - p[1].x
          assert.is_true(near(p[1].u, fromLeft / 200, 1e-6) and near(p[1].v, (900 - p[1].y) / 200, 1e-6))
        end
        assert.is_true(near(sum, 400 * 600, 1e-3), sum)
        assert.is_true(#run.cells <= avalanche.MAX_CELLS)
        run:Release()
      end
      local run = avalanche:Begin(bodyOn("RIGHT", 2000, 1400), "Close")
      assert.is_true(#run.cells <= avalanche.MAX_CELLS)
      run:Release()
    end)

    it("shudders the cells in place as the mountain rumbles, more and more, and sifts snow from the top", function()
      local run = avalanche:Begin(panelOn(), "Close")
      local function shake(t0, t1)
        local most = 0
        for at = t0, t1, 0.004 do
          for _, c in ipairs(run.cells) do
            if at < c.knock then
              local _, _, x, y = run:cellAt(c, at)
              most = math.max(most, math.sqrt((x - c.mx) ^ 2 + (y - c.my) ^ 2))
            end
          end
        end
        return most
      end
      local early, late = shake(0, 0.06), shake(0.24, 0.3)
      assert.is_true(early < late, early .. " " .. late)
      assert.is_true(late <= 3 * math.sqrt(2) + 1e-6)
      local sift = 0
      for _, m in ipairs(run.motes) do
        if m.kind == "sift" then
          sift = sift + 1
          assert.is_true(m.y0 >= 900 - 30 and m.vy <= 0)
          assert.is_true(m.born >= 0 and m.born <= 0.3)
        end
      end
      assert.are.equal(12, sift)
      run:Release()
    end)

    it("rolls the front down from the top, never back, gathering speed but no faster than TRAVEL_SPEED", function()
      for _, size in ipairs({ { 600, 400 }, { 4000, 3000 } }) do
        local run = avalanche:Begin(bodyOn("RIGHT", size[1], size[2]), "Close")
        assert.is_true(near(run:frontAt(0.3), 900))
        local was, speeds = nil, {}
        for at = 0.3, run.frontTo, 0.0005 do
          local y = run:frontAt(at)
          if was then
            assert.is_true(y <= was + 1e-9)
            assert.is_true(was - y <= avalanche.TRAVEL_SPEED * 0.0005 + 1e-6)
            table.insert(speeds, was - y)
          end
          was = y
        end
        assert.is_true(near(was, 900 - size[1], 1e-6))
        assert.is_true(speeds[#speeds] > 2 * speeds[2], "gathers speed")
        if size[1] == 4000 then assert.is_true(run.delay > 0) else assert.are.equal(0, run.delay) end
        run:Release()
      end
    end)

    it("billows its puffs, born along the top, swelling smoothly, inside the body grown by Margin across", function()
      for _, margin in ipairs({ 100, 0 }) do
        local s = copy(TEST)
        s.Close.Margin = margin
        theme(s)
        local run = avalanche:Begin(panelOn(), "Close")
        assert.are.equal(26, #run.puffs)
        for _, p in ipairs(run.puffs) do
          local _, y0 = run:puffAt(p, p.born)
          -- Its top at the body's top or above, give or take its bob.
          assert.is_true(y0 + p.half * avalanche.PUFF_REACH + run.bob >= 900 - 1e-6,
            "born along the top " .. y0)
          local was
          for at = p.born, p.stop, 1 / 60 do
            local _, _, half = run:puffAt(p, at)
            if was then assert.is_true(math.abs(half - was) <= 0.35 * p.half + 1e-9) end
            was = half
          end
        end
        for at = 0.3, run.clear, 0.01 do
          run:Draw(at)
          for _, p in ipairs(run.puffs) do
            if p.texture:IsShown() then
              within(p.texture, L - margin, L + 400 + margin, T - 600 - margin, T + margin, "puff")
            end
          end
        end
        run:Release()
      end
    end)

    it("knocks each cell loose only once the front reaches it, then carries it down tumbling, tinting to snow, fading "
      .. "evenly by time before its way ends, inside the body grown by Margin", function()
      local FT = avalanche.FADE_TIME
      for _, margin in ipairs({ 100, 0 }) do
        local s = copy(TEST)
        s.Close.Margin = margin
        theme(s)
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          local run = avalanche:Begin(panelOn(side), "Close")
          for i, c in ipairs(run.cells) do
            local top = math.max(c.c[1].y, c.c[3].y)
            assert.is_true(run:frontAt(c.knock) <= top + 1e-6, "not before the front " .. i)
            assert.is_true(c.knock <= run:frontTime(top) + 1e-6, "as it reaches " .. i)
            assert.is_true(c.stop - c.knock >= 2 * FT - 1e-9)
            local own = c.color[4]
            for at = c.knock, c.stop, 0.01 do
              run:Raise(at)
              local want = clamp((c.stop - at) / FT, 0, 1)
              assert.is_true(near(seen(c.texture) / own, want, 1e-6), string.format("cell %d at %.3f: %.3f not %.3f",
                i, at, seen(c.texture) / own, want))
              if c.texture:IsShown() then
                within(c.texture, L - margin, L + 400 + margin, T - 600 - margin, T + margin, side .. " cell")
              end
            end
            -- Its way itself ends inside (its middle no lower than the body's bottom, its corners than the body grown by
            -- Margin), not held there by the draw's backstop (the Troll frog's rule).
            -- (A cell lower than that already, on the bottom row at Margin 0, stays where it is.)
            local _, _, _, from = run:cellAt(c, c.knock)
            local floor = math.min(from, math.max(T - 600, T - 600 - margin + c.reach))
            for at = c.knock, c.stop, 0.01 do
              local _, _, _, y = run:cellAt(c, at)
              assert.is_true(y >= floor - 1e-6, string.format("cell %d's way at %.3f: %.1f", i, at, y))
            end
            local _, _, _, y1 = run:cellAt(c, c.stop)
            local _, _, _, y0 = run:cellAt(c, c.knock)
            assert.is_true(y1 <= y0 + 1e-6, "carried down")
          end
          run:Release()
        end
      end
    end)

    it("bounces boulders ahead of the front, once, rolling out and fading by time before body+Margin", function()
      local FT = avalanche.FADE_TIME
      local run = avalanche:Begin(panelOn(), "Close")
      assert.are.equal(6, #run.rocks)
      for i, r in ipairs(run.rocks) do
        local _, y0 = run:rockAt(r, r.born)
        assert.is_true(y0 <= run:frontAt(r.born) + 1e-6, "ahead of the front " .. i)
        local ups, wasY, wasUp = 0, nil, nil
        for at = r.born, r.stop, 0.001 do
          local _, y = run:rockAt(r, at)
          if wasY then
            local up = y > wasY + 1e-9
            if up and not wasUp then ups = ups + 1 end
            wasUp = up
          end
          wasY = y
        end
        assert.is_true(ups <= 1, "bounces once " .. i)
        assert.is_true(r.stop - r.born >= 2 * FT - 1e-9)
        local _, _, _, _, a = run:rockAt(r, r.stop - FT / 2)
        assert.is_true(near(a, 0.5, 1e-6))
      end
      run:Release()
    end)

    it("piles the drift up from the bottom, never back while it rises, no higher than Height of the body, inside the "
      .. "body grown by Margin", function()
      for _, margin in ipairs({ 100, 0 }) do
        local s = copy(TEST)
        s.Close.Margin = margin
        theme(s)
        local run = avalanche:Begin(panelOn(), "Close")
        local was = 0
        for at = 0.6, 1.0, 1 / 60 do
          local level = run:driftAt(at)
          assert.is_true(level >= was - 1e-9 and level - was <= 0.35 * 0.3 * 600 + 1e-9)
          assert.is_true(level <= 0.3 * 600 + 1e-9)
          was = level
          run:Draw(at)
          if run.drift:IsShown() then
            within(run.drift, L - margin, L + 400 + margin, T - 600 - margin, T + margin, "drift")
            local _, _, b, tp = box(run.drift)
            assert.is_true(tp - b <= 0.3 * 600 + 1e-6)
          end
        end
        assert.are.equal(0, (run:driftAt(0.59)))
        run:Release()
      end
    end)

    it("blows a powder cloud up from the front's end and glints ice in it, gone with the drift over Out", function()
      local run = avalanche:Begin(panelOn(), "Close")
      local powder, glints = 0, 0
      for _, m in ipairs(run.motes) do
        if m.kind == "powder" then
          powder = powder + 1
          assert.is_true(m.born >= 0.85 - 1e-9 and m.vy >= 0)
        elseif m.kind == "glint" then
          glints = glints + 1
          assert.is_true(m.born >= 0.85 - 1e-9)
        end
        if m.kind ~= "sift" then assert.is_true(m.stop <= 1.6 + 1e-9) end
      end
      assert.are.equal(14, powder)
      assert.are.equal(14, glints)
      local _, a = run:driftAt(1.475)
      assert.is_true(near(a, 0.5, 1e-6))
      run:Draw(1.6 + 1e-6)
      for _, t in ipairs(run.taken) do assert.is_false(t:IsShown() and alpha(t) > 1e-9) end
      run:Release()
    end)

    it("draws every part at the panel's strength as it began", function()
      seeded(3)
      local full = avalanche:Begin(panelOn(nil, nil, 1), "Close")
      seeded(3)
      local half = avalanche:Begin(panelOn(nil, nil, 0.5), "Close")
      for _, at in ipairs({ 0.2, 0.6, 1.0 }) do
        full:Draw(at)
        half:Draw(at)
        for i, t in ipairs(full.taken) do
          assert.is_true(near(seen(half.taken[i]), seen(t) * 0.5, 1e-6))
        end
      end
      full:Release()
      half:Release()
    end)
  end)

  describe("the shipped numbers", function()
    it("Check clean, drawing the fill and the buried body at the body art's file size, as the fill tiles it, both "
      .. "sides (Tauren review 1)", function()
      local fill = HIGHMOUNTAIN.Panel.Fill
      assert.is_true(fill.HorizTile and fill.VertTile)
      assert.are.equal(fill.Texture, SHIPPED.Open.Fill.Texture)
      assert.are.equal(fill.Texture, SHIPPED.Close.Body.Texture)
      assert.are.equal(256, SHIPPED.Open.Fill.Tile)
      assert.are.equal(256, SHIPPED.Close.Body.Tile)
      shipped()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = avalanche:Begin(bodyOn(side, 1000, 458), phase)
          -- The close's cells shudder a unit or so by then: their art stays where it lies.
          run:Draw(phase == "Open" and 0.85 or 0.11)
          local found = false
          for _, c in ipairs(phase == "Open" and run.fill or run.cells) do
            local _, u, v, d = cornerAt(c.texture, 1458, -100)
            if d < 3 then
              found = true
              assert.is_true(near(u, 458 / 256) and near(v, 1000 / 256), side .. " " .. phase .. " " .. u .. " " .. v)
            end
          end
          assert.is_true(found, side .. " " .. phase)
          run:Release()
        end
      end
    end)

    it("grow a full bag's antler without drawing it out, the fill all in by Reveal's start", function()
      shipped()
      local run = avalanche:Begin(bodyOn("RIGHT", 1000, 458), "Open")
      assert.are.equal(0, run.delay)
      run:Draw(0.76)
      for _, c in ipairs(run.fill) do assert.is_true(near(seen(c.texture), 1)) end
      run:Release()
    end)

    it("fade every part over several frames at 60 and 30 a second, both sizes and sides, each part on its own, "
      .. "nothing exempt, sizes too, the panel's own alpha too (Tauren third and fourth reviews, Troll review 2)",
      function()
      shipped()
      local report = {}
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, phase in ipairs({ "Open", "Close" }) do
            for _, fps in ipairs({ 60, 30 }) do
              local worst = 0
              for _, offset in ipairs({ 0, 0.53 }) do
                local run = avalanche:Begin(bodyOn(side, size[1], size[2], size[3]), phase)
                local own = run:owns()
                local was, panelWas = {}, nil
                for at = offset / fps, run.clear + 1 / fps, 1 / fps do
                  local panelNow = run:Draw(at)
                  if panelWas ~= nil then
                    worst = math.max(worst, math.abs(panelNow - panelWas))
                    assert.is_true(math.abs(panelNow - panelWas) <= 0.35 + 1e-9, string.format("%s %s %s %d fps the "
                      .. "panel at %.4f", size[2], side, phase, fps, at))
                  end
                  panelWas = panelNow
                  -- Every point across each texture (a gradient's too), on its own.
                  for _, t in ipairs(run.taken) do
                    local a = across(t)
                    local before = was[t] or {}
                    for i = 1, 11 do
                      a[i] = t:IsShown() and a[i] / math.max(own[t] or 1, 1e-9) or 0
                      local d = math.abs(a[i] - (before[i] or 0))
                      worst = math.max(worst, d)
                      if d > 0.35 + 1e-9 then
                        error(string.format("%s %s %s %d fps %s at %.4f, point %d: %.3f to %.3f", size[2], side, phase,
                          fps, tostring(t:GetTexture()), at, i - 1, before[i] or 0, a[i]))
                      end
                    end
                    was[t] = a
                  end
                end
                -- Sizes: every tine, the palm, the burr, each puff and the drift.
                if phase == "Open" then
                  local bw = select(3, run:burrAt(offset / fps))
                  for at = offset / fps, run.clear, 1 / fps do
                    local half = select(3, run:burrAt(at))
                    assert.is_true(math.abs(half - bw) <= 0.35 * run.burrHalf + 1e-9, "burr size")
                    bw = half
                  end
                  for _, n in ipairs(run.tines) do
                    local w = 0
                    for at = offset / fps, run.clear, 1 / fps do
                      local l = run:tineAt(n, at)
                      assert.is_true(math.abs(l - w) <= 0.35 * math.max(n.len, 1e-9) + 1e-9, "tine size")
                      w = l
                    end
                  end
                  -- The tip, coming out of the burr (review: it grew 0.96 of itself in one frame).
                  local tw = 0
                  for at = offset / fps, run.clear, 1 / fps do
                    local d = at < run.beamFrom and 0 or run:tipAt(at)
                    local l = at < run.beamFrom and 0 or run:tipLength(d, at)
                    local full = run:widthAt(d) / run.band * avalanche.TIP_ASPECT
                    assert.is_true(math.abs(l - tw) <= 0.35 * full + 1e-9, string.format("tip size %.3f to %.3f of %.3f "
                      .. "at %.4f", tw, l, full, at))
                    tw = l
                  end
                  local w = 0
                  for at = offset / fps, run.clear, 1 / fps do
                    local k = run:palmAt(at)
                    assert.is_true(math.abs(k - w) <= 0.35 + 1e-9, "palm size")
                    w = k
                  end
                else
                  for _, p in ipairs(run.puffs) do
                    local w = select(3, run:puffAt(p, offset / fps))
                    for at = offset / fps, run.clear, 1 / fps do
                      local half = select(3, run:puffAt(p, at))
                      assert.is_true(math.abs(half - w) <= 0.35 * p.half + 1e-9, "puff size")
                      w = half
                    end
                  end
                  local w = 0
                  local H = 0.3 * size[1]
                  for at = offset / fps, run.clear, 1 / fps do
                    local l = run:driftAt(at)
                    assert.is_true(math.abs(l - w) <= 0.35 * H + 1e-9, "drift size")
                    w = l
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
        theme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 } }) do
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            for _, phase in ipairs({ "Open", "Close" }) do
              local run = avalanche:Begin(bodyOn(side, size[1], size[2], size[3]), phase)
              local m = s[phase].Margin * size[3]
              local what = string.format("%s %s %s m %s", size[2], side, phase, tostring(margin))
              for at = 0, run.clear, 0.01 do
                run:Draw(at)
                inside(run, size[1], size[2], m, what .. " " .. at)
              end
              -- Every 2 ms (a frame at 500 a second): nothing moves past TRAVEL_SPEED or changes by 0.06 of its strength.
              if not margin then
                smooth(run, 0, run.clear, 0.002, avalanche.TRAVEL_SPEED * size[3] * 0.002 + 1e-6, what)
              end
              run:Release()
            end
          end
        end
      end
    end)

    it("show every mote, cell, puff and rock at half its strength or more, on a small bag and a full one, whatever "
      .. "the seed", function()
      shipped()
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 } }) do
        for seed = 1, 3 do
          for _, phase in ipairs({ "Open", "Close" }) do
            seeded(seed * 7919)
            local run = avalanche:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), phase)
            -- Each one's own strength as Draw draws it (moteAt, puffAt and rockAt are what Draw draws by).
            local function strongest(fn, thing)
              local best = 0
              for at = thing.born, thing.stop, 0.004 do
                local r = { run[fn .. "At"](run, thing, at) }
                best = math.max(best, fn == "mote" and r[4] or r[5])
              end
              return best
            end
            for i, m in ipairs(run.motes) do
              assert.is_true(strongest("mote", m) > 0.5, phase .. " mote " .. i)
            end
            for i, p in ipairs(run.puffs) do
              assert.is_true(strongest("puff", p) > 0.5, "puff " .. i)
            end
            for i, r in ipairs(run.rocks) do
              assert.is_true(strongest("rock", r) > 0.5, "rock " .. i)
            end
            -- And Draw draws them so: one of each at its strongest.
            for _, list in ipairs({ run.motes, run.puffs, run.rocks }) do
              local x = list[1]
              if x then
                run:Draw((x.born + x.stop) / 2)
                assert.is_true(seen(x.texture) > 0)
              end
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
          local run = avalanche:Begin(bodyOn("RIGHT", 1000, 458), phase)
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
        avalanche:Init()
        local clock = os.clock()
        for _ = 1, 20 do
          local run = avalanche:Begin(bodyOn("RIGHT", 1000, 458), phase)
          run:Release()
        end
        times[phase] = (os.clock() - clock) / 20 * 1000
      end
      print(string.format("Begin on 458 x 1000: open %.2f ms, close %.2f ms", times.Open, times.Close))
      assert.is_true(times.Open < 3 and times.Close < 3)
    end)

    it("keep everything travelling within TRAVEL_SPEED, across and down together: the tip, tines, cells, puffs, "
      .. "rocks, motes, small, full and huge", function()
      shipped()
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 }, { 3000, 2000, 1 } }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = avalanche:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), phase)
          local most = avalanche.TRAVEL_SPEED * size[3] * 0.001 + 1e-6
          local function track(fn, from, to, what)
            local px, py
            for at = from, to, 0.001 do
              local x, y = fn(at)
              if px then
                assert.is_true(math.sqrt((x - px) ^ 2 + (y - py) ^ 2) <= most, string.format("%s %s at %.4f: %.2f",
                  phase, what, at, math.sqrt((x - px) ^ 2 + (y - py) ^ 2)))
              end
              px, py = x, y
            end
          end
          if phase == "Open" then
            track(function(at) return run:pathAt(run:tipAt(at)) end, 0, run.beamTo, "tip")
            for _, n in ipairs(run.tines) do
              track(function(at)
                local l = run:tineAt(n, at)
                return n.x + math.cos(n.ang) * l, n.y + math.sin(n.ang) * l
              end, n.born, n.born + n.grow, "tine")
            end
          else
            for _, c in ipairs(run.cells) do
              track(function(at) local _, _, x, y = run:cellAt(c, at) return x, y end, c.knock, c.stop, "cell")
            end
            for _, p in ipairs(run.puffs) do
              track(function(at) return run:puffAt(p, at) end, p.born, p.stop, "puff")
            end
            for _, r in ipairs(run.rocks) do
              track(function(at) return run:rockAt(r, at) end, r.born, r.stop, "rock")
            end
          end
          for _, m in ipairs(run.motes) do
            track(function(at) return run:moteAt(m, at) end, m.born, m.stop, "mote")
          end
          run:Release()
        end
      end
    end)

    it("throw no mote faster than TRAVEL_SPEED, however fast its Drift or Rise, on a huge body", function()
      local s = copy(SHIPPED)
      s.Open.Dust.Drift, s.Close.Powder.Rise, s.Close.Powder.Drift = 40000, 40000, 40000
      theme(s)
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = avalanche:Begin(bodyOn("RIGHT", 4000, 3000), phase)
        local fastest = 0
        for _, m in ipairs(run.motes) do
          fastest = math.max(fastest, math.sqrt(m.vx * m.vx + m.vy * m.vy))
          assert.is_true(math.sqrt(m.vx * m.vx + m.vy * m.vy) <= 0.5 * avalanche.TRAVEL_SPEED + 1e-6, phase)
        end
        assert.is_true(fastest > 0.4 * avalanche.TRAVEL_SPEED, phase .. " " .. fastest)
        run:Release()
      end
    end)

    it("take odd numbers Check takes without error, smoothly, inside the body grown by Margin, a body of nothing too",
      function()
      local cases = {
        function(s)
          s.Open.Tines, s.Open.Palm, s.Open.Runes, s.Open.Fill, s.Open.Dust = nil, nil, nil, nil, nil
          s.Close.Rumble, s.Close.Rocks, s.Close.Powder, s.Close.Glints = nil, nil, nil, nil
        end,
        function(s)
          s.Open.Tines.Count, s.Open.Dust.Count, s.Close.Front.Count, s.Close.Rocks.Count = 0, 0, 0, 0
          s.Close.Powder.Count, s.Close.Glints.Count, s.Close.Rumble.Sift = 0, 0, 0
          s.Close.Body.Jitter, s.Open.Tines.Lean, s.Close.Drift.Settle, s.Close.Rocks.Bounce = 0, 0, 0, 0
        end,
        function(s)
          s.Open.Margin, s.Close.Margin = 0, 0
        end,
        function(s)
          s.Open.Beam.Width = { 120, 10 }
          s.Open.Beam.Band = { 0.45, 0.5 }
          s.Open.Burr.Size, s.Open.Palm.Size = 900, 900
          s.Open.Tines.Length, s.Open.Tines.Width = { 300, 900 }, 200
          s.Close.Front.Size, s.Close.Rocks.Size = { 300, 400 }, { 300, 400 }
          s.Close.Drift.Height = 1
        end,
        function(s)
          s.Close.Body.Cell = 4
          s.Open.Fill.Cell = 3
          s.Open.Dust.Drift, s.Close.Powder.Rise, s.Close.Powder.Drift = 4000, 4000, 4000
          s.Close.Front.Billow, s.Close.Rocks.Spin, s.Close.Rumble.Tremble = 400, 400, 40
        end,
      }
      for n, change in ipairs(cases) do
        local s = copy(SHIPPED)
        change(s)
        assert.are.same({}, avalanche:Check(s, HIGHMOUNTAIN), n)
        theme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 30, 20, 1 }, { 0, 400, 1 }, { 600, 0, 1 }, { 0, 0, 1 } }) do
          local h, w, sc = size[1], size[2], size[3]
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            for _, phase in ipairs({ "Open", "Close" }) do
              local run = avalanche:Begin(bodyOn(side, h, w, sc), phase)
              local margin = (s[phase].Margin or 0) * sc
              for at = 0, run.clear, 0.02 do
                run:Draw(at)
                inside(run, h, w, margin, n .. " " .. w .. "x" .. h .. " " .. side .. " " .. phase .. " " .. at)
              end
              if w > 100 and h > 100 and side == "RIGHT" then
                smooth(run, 0, run.clear, 0.002, avalanche.TRAVEL_SPEED * sc * 0.002 + 1e-6, n .. " " .. phase)
              end
              run:Release()
            end
          end
        end
      end
    end)
  end)

  -- The bank: a full bag docked at the screen's left edge, whose fill BetterBags reaches OVERREACH past the body's
  -- left (next/panel.lua SetDocked), and a theme's Fill inset moves it; the client tiles the fill's art from the
  -- fill's own corner (FillRect), so the body's art the run draws must too, or it jumps at the hand-over.
  describe("the bank's fill", function()
    local function texturesOf(list, ...)
      local keys, out = { ... }, {}
      if #keys == 0 then keys = { "texture" } end
      for _, c in ipairs(list) do
        for _, k in ipairs(keys) do table.insert(out, c[k]) end
      end
      return out
    end

    -- fromFill checks every shown piece carrying the known pieces' art (all of them, found by their file in what the
    -- run took) against the fill's tiling: u from the fill's left on the screen, v from its top, every tile.
    local function fromFill(run, known, fl, ft, tile, what)
      assert.is_true(#known > 0, what)
      local arts = {}
      for _, t in ipairs(known) do arts[t:GetTexture()] = true end
      local n = 0
      for _, t in ipairs(run.taken) do
        if t:IsShown() and arts[t:GetTexture()] then
          n = n + 1
          local cc, uv = corners(t), { t:GetTexCoord() }
          for k = 1, 4 do
            assert.is_true(near(uv[2 * k - 1], (cc[k][1] - fl) / tile, 1e-6), what .. " u")
            assert.is_true(near(uv[2 * k], (ft - cc[k][2]) / tile, 1e-6), what .. " v")
          end
        end
      end
      assert.is_true(n >= #known, what)
    end

    it("tiles the body's art from where the panel's own fill starts (its FillRect: past a docked body's edge), both "
      .. "sides, both phases", function()
      for _, side in ipairs({ "LEFT", "RIGHT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local panel = panelOn(side)
          -- The fill's corner off the body's on both sides: past its left on the LEFT, inset on the RIGHT, below its top.
          local fl, ft = side == "LEFT" and L - 37 or L + 3, T - 5
          panel.FillRect = function() return fl, ft, 400 + 40, 600 end
          local run = avalanche:Begin(panel, phase)
          -- (The close as it begins: the rumble shakes the cells from 0, by less than a millionth of a unit here.)
          run:Draw(phase == "Open" and 0.9 or 1e-6)
          fromFill(run, phase == "Open" and texturesOf(run.fill) or texturesOf(run.cells), fl, ft, 200, side .. " " .. phase)
          run:Release()
        end
      end
    end)

    it("keeps the body's own corner without a FillRect, or with one that has no rect yet", function()
      for _, side in ipairs({ "LEFT", "RIGHT" }) do
        local panel = panelOn(side)
        panel.FillRect = function() return nil end
        local run = avalanche:Begin(panel, "Open")
        run:Draw(0.9)
        fromFill(run, texturesOf(run.fill), L, T, 200, side .. " nil")
        run:Release()
      end
    end)
  end)

  describe("runs", function()
    it("lingers on the layer's driver until its last part has gone, then stops it", function()
      local run = avalanche:Begin(panelOn(), "Close")
      run:Linger(0.3)
      assert.is_true(avalanche.living[run] == true)
      for _ = 1, math.ceil((run.clear - 0.3) / 0.01) + 2 do step(0.01) end
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)

    it("gives every texture back to the pool on Release, once", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = avalanche:Begin(panelOn(), phase)
        local n = #run.taken
        local before = #avalanche.pool
        run:Draw(0.7)
        run:Release()
        assert.are.equal(before + n, #avalanche.pool)
        run:Release()
        assert.are.equal(before + n, #avalanche.pool)
      end
    end)

    it("hands a pooled texture out with no gradient, texture coordinates or corners left from its last run", function()
      for _, first in ipairs({ "Open", "Close" }) do
        local run = avalanche:Begin(panelOn(), first)
        run:Draw(0.7)
        for _, t in ipairs(run.taken) do
          t:SetGradient("HORIZONTAL", { r = 1, g = 1, b = 1, a = 1 }, { r = 1, g = 1, b = 1, a = 0 })
        end
        run:Release()
        for _, phase in ipairs({ "Open", "Close" }) do
          local nxt = avalanche:Begin(panelOn(), phase)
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
      local s = copy(TEST)
      s.Close.Glints.Colors = { "NoSuchColor" }
      theme(s)
      local function out()
        local pooled, n = {}, 0
        for _, t in ipairs(avalanche.pool) do pooled[t] = true end
        for _, r in ipairs({ avalanche:Layer():GetRegions() }) do
          if not pooled[r] then n = n + 1 end
        end
        return n
      end
      local before = out()
      assert.is_false(pcall(avalanche.Begin, avalanche, panelOn(), "Close"))
      assert.are.equal(before, out())
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = avalanche:Begin(panel, "Close")
      run:Linger(0.3)
      local other = avalanche:Begin(panelOn(), "Close")
      other:Linger(0.3)
      avalanche:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(avalanche.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      avalanche.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = avalanche:Begin(panelOn(), "Close")
      local good = avalanche:Begin(panelOn(), "Close")
      bad:Linger(0.3)
      good:Linger(0.3)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(avalanche.living[good] == true)
      avalanche.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = avalanche:Begin(panelOn(), "Close")
      run:Linger(0.3)
      avalanche:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)

  describe("the bug review", function()
    it("caps the close's puffs, rocks, sift, powder and glints together whichever of them it has (Glints left out "
      .. "too), and the open's tines and dust", function()
      local s = copy(SHIPPED)
      s.Close.Glints = nil
      s.Close.Front.Count, s.Close.Rocks.Count = avalanche.MAX_PUFFS, avalanche.MAX_ROCKS
      s.Close.Rumble.Sift, s.Close.Powder.Count = avalanche.MAX_MOTES, avalanche.MAX_MOTES
      local problems = avalanche:Check(s, HIGHMOUNTAIN)
      assert.is_true(has(problems, "Panel.Avalanche.Close.Powder.Count: at most " .. avalanche.CLOSE_EXTRA
        .. " with the puffs, rocks, sift"))
      -- Without the powder too, the sift is the last of them.
      s.Close.Powder = nil
      s.Close.Front.Count = avalanche.MAX_PUFFS
      s.Close.Rumble.Sift = avalanche.MAX_MOTES
      s.Close.Rocks.Count = avalanche.MAX_ROCKS
      assert.is_true(avalanche.MAX_PUFFS + avalanche.MAX_ROCKS + avalanche.MAX_MOTES <= avalanche.CLOSE_EXTRA)
      assert.are.same({}, avalanche:Check(s, HIGHMOUNTAIN))
      -- At the cap with Glints left out: a run takes under 164, on any body.
      s = copy(SHIPPED)
      s.Close.Glints = nil
      s.Close.Front.Count, s.Close.Rocks.Count = avalanche.MAX_PUFFS, avalanche.MAX_ROCKS
      s.Close.Rumble.Sift = avalanche.MAX_MOTES
      s.Close.Powder.Count = avalanche.CLOSE_EXTRA - avalanche.MAX_PUFFS - avalanche.MAX_ROCKS - avalanche.MAX_MOTES
      assert.are.same({}, avalanche:Check(s, HIGHMOUNTAIN))
      theme(s)
      for _, b in ipairs({ { 800, 900 }, { 1000, 458 }, { 1200, 2000 } }) do
        local run = avalanche:Begin(bodyOn("RIGHT", b[1], b[2]), "Close")
        assert.is_true(#run.taken < 164, b[2] .. " takes " .. #run.taken)
        run:Release()
      end
      -- The open: dust alone is held to OPEN_EXTRA too (the tines alone never reach it).
      s = copy(SHIPPED)
      s.Open.Tines = nil
      s.Open.Dust.Count = avalanche.OPEN_EXTRA + 1
      assert.is_true(has(avalanche:Check(s, HIGHMOUNTAIN), "Panel.Avalanche.Open.Dust.Count: at most "
        .. avalanche.OPEN_EXTRA))
      assert.is_true(avalanche.MAX_TINES <= avalanche.OPEN_EXTRA)
    end)

    it("keeps every corner of the beam's tip and its chain within TRAVEL_SPEED, round the top inner corner too, on "
      .. "wide short bodies", function()
      shipped()
      local report = {}
      for _, b in ipairs({ { 1000, 458, 1 }, { 600, 400, 1 }, { 300, 900, 1 }, { 500, 1400, 1 }, { 100, 3000, 1 },
        { 210, 151.2, 0.7 }, { 2000, 458, 1 }, { 120, 80, 1 }, { 60, 60, 0.5 }, { 140, 2400, 1 }, { 1150, 458, 1 },
        { 1600, 458, 1 } }) do
        local run = avalanche:Begin(bodyOn("RIGHT", b[1], b[2], b[3]), "Open")
        local most = avalanche.TRAVEL_SPEED * b[3]
        local dt = 0.0005
        local was = {}
        local worst = 0
        local quads = { run.tip }
        for _, sg in ipairs(run.segs) do
          table.insert(quads, sg.quad)
        end
        for at = run.beamFrom, run.beamTo + 0.01, dt do
          run:Draw(at)
          for _, q in ipairs(quads) do
            if q:IsShown() then
              local c = corners(q)
              local w = was[q]
              if w then
                for k = 1, 4 do
                  local v = math.sqrt((c[k][1] - w[k][1]) ^ 2 + (c[k][2] - w[k][2]) ^ 2) / dt
                  worst = math.max(worst, v)
                  assert.is_true(v <= most * (1 + 1e-6), string.format("%s x %s: a corner at %.4f went %.0f a second "
                    .. "(%s)", b[2], b[1], at, v, q == run.tip and "the tip" or "the chain"))
                end
              end
              was[q] = c
            else
              was[q] = nil
            end
          end
        end
        table.insert(report, string.format("%s x %s: %.0f of %.0f", b[2], b[1], worst, most))
        run:Release()
      end
      print("fastest beam corner: " .. table.concat(report, "; "))
    end)

    it("shudders the still cells with their shared corners together: no seam opens between neighbours before they "
      .. "are knocked loose, the rumble still seen", function()
      shipped()
      for _, b in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        local run = avalanche:Begin(bodyOn("RIGHT", b[1], b[2], b[3]), "Close")
        local worst, moved = 0, 0
        for at = 0, run.frontTo, 0.002 do
          local placed = {}
          for _, c in ipairs(run.cells) do
            if at < c.knock then
              local out, _, x, y = run:cellAt(c, at)
              moved = math.max(moved, math.sqrt((x - c.mx) ^ 2 + (y - c.my) ^ 2))
              for i = 1, 4 do
                local v = c.c[i]
                local p = placed[v]
                if p then
                  worst = math.max(worst, math.sqrt((p[1] - out[i].x) ^ 2 + (p[2] - out[i].y) ^ 2))
                else
                  placed[v] = { out[i].x, out[i].y }
                end
              end
            end
          end
        end
        assert.is_true(worst <= 1e-9, string.format("%s: a seam %.3f wide", b[2], worst))
        assert.is_true(moved >= 0.5 * run.tremble, string.format("%s: shook %.3f of %.3f", b[2], moved, run.tremble))
        run:Release()
      end
    end)

    it("finishes a lattice on a body so small its area is nothing, with a Cell smaller still, all finite", function()
      local s = copy(SHIPPED)
      s.Open.Fill.Cell, s.Close.Body.Cell = 1e-300, 1e-300
      theme(s)
      local n = 0
      debug.sethook(function()
        n = n + 1
        if n > 2000 then
          debug.sethook()
          error("hung")
        end
      end, "", 100000)
      local ok, err = pcall(function()
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = avalanche:Begin(bodyOn("RIGHT", 1e-162, 1e-162, 1), phase)
          for at = 0, run.clear, 0.05 do
            run:Draw(at)
            for _, t in ipairs(run.taken) do
              if t:IsShown() then
                assert.is_true(finiteQuad(t), phase .. " not finite")
              end
            end
          end
          run:Release()
        end
      end)
      debug.sethook()
      assert.is_true(ok, tostring(err))
    end)

    it("refuses a beam that widens toward its end (its tip, sized from the base, would outrun TRAVEL_SPEED)", function()
      local s = copy(SHIPPED)
      s.Open.Beam.Width = { 10, 80 }
      assert.is_true(has(avalanche:Check(s, HIGHMOUNTAIN), "Panel.Avalanche.Open.Beam.Width"))
      s.Open.Beam.Width = { 30, 30 }
      assert.are.same({}, avalanche:Check(s, HIGHMOUNTAIN))
    end)
  end)
end)
