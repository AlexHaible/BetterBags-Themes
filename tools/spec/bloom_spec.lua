-- bloom_spec.lua -- ns.Bloom (themes/next/Bloom.lua): a Next theme's panel blooming open like a moonlit flower and
-- dissolving into fireflies and owl feathers under a crescent moon (Panel.Bloom; the Races - Night Elf theme; asked:
-- "maybe open is the window blooming like a moonlit flower with wisps drifting out, and close is it dissolving into
-- fireflies and owl feathers that drift away under a crescent moon?"). A run is one panel's bloom or dissolve on the bloom
-- layer, over every panel: pooled quads whose corners are moved where they go (SetVertexOffset). Opening, moonlight swells
-- at the body's heart, rings of petals unfold out of it past the body's corners and fade as the panel shows under them,
-- and wisps drift out, curling. Closing, moonlight shimmers over the body as it fades and hides (the panel's part);
-- fireflies rise blinking out of where it was, owl feathers fall rocking, and a crescent moon rises and fades over it.
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Bloom.lua"))("BetterBags-Themes", ns)
local bloom = ns.Bloom

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

local BLOOM = {
  Open = {
    Reveal = { 0.45, 0.85 },
    Core = { Texture = "Glow", Color = "Moonlight", Alpha = 0.8, From = 40, To = 300, Time = { 0, 0.6 } },
    Petals = { Texture = "Petal", Color = "White", Alpha = 0.9, Count = 8, Rings = 2, Reach = 1.1, Aspect = 0.5,
      Unfold = { 0.05, 0.5 }, Stagger = 0.1, Turn = 40, Shade = 0.2, Away = { 0.5, 0.9 }, Swell = 0.15 },
    Wisps = { Texture = "Wisp", Colors = { "Wisp", "Moonlight" }, Alpha = 0.9, Count = 6, Born = { 0.15, 0.5 },
      Life = { 0.6, 1.0 }, Speed = { 60, 120 }, Size = { 14, 24 }, Curl = 90 },
  },
  Close = {
    Hide = 0.4,
    Vanish = { 0, 0.38 },
    Shimmer = { Texture = "Glow", Color = "Moonlight", Alpha = 0.5, Time = { 0, 0.4 } },
    Fireflies = { Texture = "Firefly", Colors = { "Firefly", "Wisp" }, Alpha = 1, Count = 10, Born = { 0, 0.35 },
      Life = { 0.8, 1.2 }, Size = { 8, 14 }, Speed = { 20, 50 }, Wander = 12, Blink = 3 },
    Feathers = { Texture = "Feather", Count = 5, Born = { 0.05, 0.4 }, Life = { 1.0, 1.4 }, Size = { 30, 44 },
      Fall = { 40, 80 }, Sway = 18, Rate = 0.8, Tilt = 25, Drift = 10 },
    Moon = { Texture = "Moon", Color = "Moonlight", Size = 90, Across = 0.5, Down = 120, Rise = 20,
      Light = { 0, 0.3, 1.3, 1.7 }, Halo = { Texture = "Glow", Color = "Moonlight", Alpha = 0.5, Size = 220 } },
  },
}

-- When a Spec bloom's open has gone out (its last wisp, 0.5 + 1.0) and its close (the moon gone, 1.7).
local OPEN_CLEAR, CLOSE_CLEAR = 1.5, 1.8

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
  local c = corners(t)
  return (c[1][1] + c[2][1] + c[3][1] + c[4][1]) / 4, (c[1][2] + c[2][2] + c[3][2] + c[4][2]) / 4
end

local function alpha(t)
  return (select(4, t:GetVertexColor()))
end

local function color(t)
  local r, g, b = t:GetVertexColor()
  return { r, g, b }
end

local function uvs(t)
  local c = { t:GetTexCoord() }
  return { { c[1], c[2] }, { c[3], c[4] }, { c[5], c[6] }, { c[7], c[8] } }
end

local function rightWayRound(t)
  local c = corners(t)
  local ax, ay = c[2][1] - c[1][1], c[2][2] - c[1][2]
  local bx, by = c[3][1] - c[1][1], c[3][2] - c[1][2]
  return ax * by - ay * bx >= -1e-6
end

-- Where a petal's base (its art's bottom, v 1) and tip (v 0) are: each its two corners' middle.
local function baseAndTip(t)
  local c, uv = corners(t), uvs(t)
  local base, tip = { 0, 0 }, { 0, 0 }
  for i = 1, 4 do
    local into = uv[i][2] > 0.5 and base or tip
    into[1], into[2] = into[1] + c[i][1] / 2, into[2] + c[i][2] / 2
  end
  return base, tip
end

local function dist(a, b)
  return math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2)
end

describe("ns.Bloom", function()
  local savedRandom

  local function theme(spec)
    UseNextTheme({
      Palette = { Moonlight = { 0.85, 0.88, 1, 1 }, Wisp = { 0.45, 0.78, 1, 1 }, Firefly = { 0.85, 1, 0.55, 1 } },
      Textures = { Glow = "glow.png", Petal = "petal.png", Wisp = "wisp.png", Firefly = "firefly.png",
        Feather = "feather.png", Moon = "moon.png" },
      Panel = { Bloom = spec },
    })
  end

  -- The body: left 1000, top 900, 400 x 600 (its middle 1200, 600; half its diagonal sqrt(200^2 + 300^2)).
  local HALF = math.sqrt(200 * 200 + 300 * 300)

  local function panelOn(side, scale)
    local s = scale or 1
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, 600 * s, 400 * s, s end }
  end

  local function driver()
    return bloom:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded()
    local seed = 11
    bloom.Random = function()
      seed = (seed * 16807) % 2147483647
      return seed / 2147483647
    end
  end

  before_each(function()
    savedRandom = bloom.Random
    seeded()
    bloom:Init()
    theme(copy(BLOOM))
  end)

  after_each(function()
    bloom:Init()
    bloom.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Bloom.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Bloom)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Bloom.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Bloom }, with.PanelEngines)
    end)
  end)

  describe("Check", function()
    local function has(problems, text)
      for _, p in ipairs(problems) do
        if p:find(text, 1, true) then return true end
      end
      return false, table.concat(problems, "; ")
    end

    it("finds nothing wrong with a whole bloom", function()
      assert.are.same({}, bloom:Check(copy(BLOOM)))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(BLOOM)
      s.Open.Petals.Colour = "White"
      s.Close.Moon.Halo.Spin = 3
      s.Close.Feathers = 5
      local problems = bloom:Check(s)
      assert.is_true(has(problems, "Panel.Bloom.Open.Petals.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Bloom.Close.Moon.Halo.Spin: no such part"))
      assert.is_true(has(problems, "Panel.Bloom.Close.Feathers: a table"))
    end)

    it("needs a Reveal inside the bank's second, and a Hide", function()
      local s = copy(BLOOM)
      s.Open.Reveal = { 0.5, 1.2 }
      s.Close.Hide = nil
      local problems = bloom:Check(s)
      assert.is_true(has(problems, "Panel.Bloom.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Bloom.Close.Hide: more than nothing"))
    end)

    it("needs every window, range, envelope and count a run reads", function()
      local s = copy(BLOOM)
      s.Open.Petals.Unfold = { 0.5, 0.5 }
      s.Open.Petals.Away = nil
      s.Open.Petals.Count = 0
      s.Open.Wisps.Life = { 1, 0.5 }
      s.Open.Wisps.Colors = { 3 }
      s.Close.Fireflies.Born = nil
      s.Close.Feathers.Fall = { 80 }
      s.Close.Moon.Light = { 0, 0.3, 0.2, 1 }
      s.Close.Shimmer.Time = { 0.4, 0 }
      local problems = bloom:Check(s)
      assert.is_true(has(problems, "Panel.Bloom.Open.Petals.Unfold: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Bloom.Open.Petals.Away: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Bloom.Open.Petals.Count: more than nothing"))
      assert.is_true(has(problems, "Panel.Bloom.Open.Wisps.Life: two numbers, the first no later"))
      assert.is_true(has(problems, "Panel.Bloom.Open.Wisps.Colors: palette names"))
      assert.is_true(has(problems, "Panel.Bloom.Close.Fireflies.Born: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Bloom.Close.Feathers.Fall: two numbers, the first no later"))
      assert.is_true(has(problems, "Panel.Bloom.Close.Moon.Light: four times in order, rising and falling over time"))
      assert.is_true(has(problems, "Panel.Bloom.Close.Shimmer.Time: two numbers, the first earlier"))
    end)

    -- The bug review's findings F1 to F3: data Check took that drew wrong.
    it("needs the panel to fade out by Hide, whole rings and petals, shade that stays a shade", function()
      local s = copy(BLOOM)
      s.Close.Vanish = { 0, 0.8 }
      s.Open.Petals.Rings = 6
      s.Open.Petals.Count = 7.5
      local problems = bloom:Check(s)
      assert.is_true(has(problems, "Panel.Bloom.Close.Vanish: ends by Hide"))
      assert.is_true(has(problems, "Panel.Bloom.Open.Petals.Rings: a whole number from 1 to 4"))
      assert.is_true(has(problems, "Panel.Bloom.Open.Petals.Count: a whole number"))
      s = copy(BLOOM)
      s.Close.Vanish = nil
      s.Open.Petals.Shade = 1
      problems = bloom:Check(s)
      assert.is_true(has(problems, "Panel.Bloom.Close.Vanish: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Bloom.Open.Petals.Shade: less than a whole across its rings"))
    end)

    it("takes a bloom with only the parts it has", function()
      assert.are.same({}, bloom:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3, Vanish = { 0, 0.3 } } }))
    end)

    it("finds nothing wrong with the bloom of any theme the addon ships, its palette names all there", function()
      local sonataNext = FreshNextThemes()
      local loader = dofile("tools/next_theme_check/themes.lua")
      local keys = loader.Load()
      local checked = {}
      for _, key in ipairs(keys) do
        local resolved = sonataNext:Resolve(key)
        local B = resolved.Panel and resolved.Panel.Bloom
        if B ~= nil then
          table.insert(checked, key)
          assert.are.same({}, bloom:Check(B), key)
          for _, part in ipairs({ B.Open and B.Open.Wisps, B.Close and B.Close.Fireflies }) do
            for _, n in ipairs(part and part.Colors or {}) do
              assert.is_not_nil(resolved.Palette[n], key .. " names no color " .. n)
            end
          end
        end
      end
      print("themes with a bloom: " .. (#checked > 0 and table.concat(checked, ", ") or "none yet"))
      FreshNextThemes()
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(bloom:Spec())
      assert.is_false(bloom:Opens())
      assert.is_false(bloom:Closes())
    end)

    it("opens with an Open, closes with a Close", function()
      local s = copy(BLOOM)
      s.Open = nil
      theme(s)
      assert.is_false(bloom:Opens())
      assert.is_true(bloom:Closes())
    end)

    it("shows the panel at the end of its Reveal, inside the bank's second; hides it at Hide", function()
      assert.are.equal(0.85, bloom:OpenLock())
      assert.are.equal(0.85, bloom:OpenTime())
      assert.are.equal(0.4, bloom:CloseTime())
      assert.is_true(bloom:OpenTime() <= bloom.BUDGET)
    end)

    it("knows when each phase's last part has gone out", function()
      assert.is_true(near(bloom:ClearTime("Open"), OPEN_CLEAR), bloom:ClearTime("Open"))
      assert.is_true(near(bloom:ClearTime("Close"), CLOSE_CLEAR), bloom:ClearTime("Close"))
      local s = copy(BLOOM)
      s.Open.Wisps = nil
      s.Close.Feathers = nil
      theme(s)
      assert.is_true(near(bloom:ClearTime("Open"), 0.9), "the petals gone")
      assert.is_true(near(bloom:ClearTime("Close"), 1.7), "the moon set")
    end)

    it("lists in its key tables every key the test bloom gives", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      local O, C = BLOOM.Open, BLOOM.Close
      each(BLOOM, bloom.KEYS, "Bloom")
      each(O, bloom.OPEN_KEYS, "Open")
      each(O.Core, bloom.CORE_KEYS, "Core")
      each(O.Petals, bloom.PETALS_KEYS, "Petals")
      each(O.Wisps, bloom.WISPS_KEYS, "Wisps")
      each(C, bloom.CLOSE_KEYS, "Close")
      each(C.Shimmer, bloom.SHIMMER_KEYS, "Shimmer")
      each(C.Fireflies, bloom.FIREFLIES_KEYS, "Fireflies")
      each(C.Feathers, bloom.FEATHERS_KEYS, "Feathers")
      each(C.Moon, bloom.MOON_KEYS, "Moon")
      each(C.Moon.Halo, bloom.HALO_KEYS, "Halo")
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels, taking no mouse", function()
      local layer = bloom:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(25, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
      assert.is_not_nil(layer.driver)
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = bloom:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(bloom:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("blooming", function()
    it("shows the panel over its Reveal, none before", function()
      local run = bloom:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.3))
      assert.is_true(near(run:Unfold(0.65), smoothstep(0.45, 0.85, 0.65)))
      assert.are.equal(1, run:Unfold(0.85))
      run:Release()
    end)

    it("swells moonlight at the body's heart over its Time, up and back", function()
      local run = bloom:Begin(panelOn(), "Open")
      run:Unfold(0.3)
      local x, y = middle(run.core)
      assert.is_true(near(x, 1200) and near(y, 600))
      local l, r = box(run.core)
      assert.is_true(near(r - l, 40 + 260 * (1 - 0.5 * 0.5)), "half way out, eased")
      assert.is_true(near(alpha(run.core), 0.8), "at its height half way")
      run:Unfold(0.6)
      assert.is_false(run.core:IsShown())
      run:Release()
    end)

    it("lays Count petals in each of its Rings, the inner ring between the outer's, each from the heart", function()
      local run = bloom:Begin(panelOn(), "Open")
      assert.are.equal(16, #run.petals)
      local outer, inner = run.petals[1], run.petals[9]
      assert.are.equal(0, outer.ring)
      assert.are.equal(1, inner.ring)
      assert.is_true(near(math.abs(run.petals[2].angle - outer.angle), 2 * math.pi / 8, 1e-9))
      assert.is_true(near(inner.angle - outer.angle, math.pi / 8, 1e-9))
      run:Release()
    end)

    it("hides each petal until its ring begins to unfold, the inner ring Stagger later", function()
      local run = bloom:Begin(panelOn(), "Open")
      run:Unfold(0.1)
      assert.is_true(run.petals[1].texture:IsShown())
      assert.is_false(run.petals[9].texture:IsShown())
      run:Unfold(0.16)
      assert.is_true(run.petals[9].texture:IsShown())
      run:Release()
    end)

    it("unfolds each petal out of the heart to Reach of half the body's diagonal, turning Turn into place", function()
      local run = bloom:Begin(panelOn(), "Open")
      local p = run.petals[1]
      run:Unfold(0.5)
      local base, tip = baseAndTip(p.texture)
      assert.is_true(near(base[1], 1200, 1e-3) and near(base[2], 600, 1e-3), "its base on the heart")
      assert.is_true(near(dist(base, tip), 1.1 * HALF, 1e-3), "Reach of half the diagonal, opened")
      local angle = math.atan2(tip[2] - base[2], tip[1] - base[1])
      local d = (angle - p.angle) % (2 * math.pi)
      assert.is_true(d < 1e-6 or d > 2 * math.pi - 1e-6, "at its own angle")
      local l2, r2 = box(p.texture)
      assert.is_true(r2 - l2 > 0)
      run:Unfold(0.05 + 0.45 * 0.5)
      base, tip = baseAndTip(p.texture)
      local x = 0.5
      local e = 1 - (1 - x) ^ 3
      assert.is_true(near(dist(base, tip), 1.1 * HALF * (0.12 + 0.88 * e), 1e-3), "part way, eased")
      angle = math.atan2(tip[2] - base[2], tip[1] - base[1])
      d = (angle - p.angle - math.rad(40) * (1 - e)) % (2 * math.pi)
      assert.is_true(d < 1e-6 or d > 2 * math.pi - 1e-6, "still turning into place")
      run:Release()
    end)

    it("draws the inner ring shorter, shaded, above the outer", function()
      local run = bloom:Begin(panelOn(), "Open")
      run:Unfold(0.7 - 0.2)
      local outer, inner = run.petals[1], run.petals[9]
      local b1, t1 = baseAndTip(outer.texture)
      local b2, t2 = baseAndTip(inner.texture)
      assert.is_true(dist(b2, t2) < dist(b1, t1))
      assert.is_true(color(inner.texture)[1] < color(outer.texture)[1])
      local _, s1 = outer.texture:GetDrawLayer()
      local _, s2 = inner.texture:GetDrawLayer()
      assert.is_true(s2 > s1)
      run:Release()
    end)

    it("fades the petals away over Away, swelling a little, gone at its end", function()
      local run = bloom:Begin(panelOn(), "Open")
      local p = run.petals[1]
      run:Unfold(0.7)
      local away = smoothstep(0.5, 0.9, 0.7)
      assert.is_true(near(alpha(p.texture), 0.9 * (1 - away), 1e-6))
      local base, tip = baseAndTip(p.texture)
      assert.is_true(near(dist(base, tip), 1.1 * HALF * (1 + 0.15 * away), 1e-3))
      run:Unfold(0.9)
      assert.is_false(p.texture:IsShown())
      run:Release()
    end)

    it("sends its wisps out from the heart, curling, fading in and out over their lives", function()
      local run = bloom:Begin(panelOn(), "Open")
      assert.are.equal(6, #run.wisps)
      local w = run.wisps[1]
      assert.is_true(w.born >= 0.15 and w.born <= 0.5)
      run:Unfold(w.born - 0.001)
      assert.is_false(w.texture:IsShown())
      run:Unfold(w.born + w.life * 0.5)
      local x, y = middle(w.texture)
      local age = w.life * 0.5
      local rr = w.speed / w.curl
      assert.is_true(near(x, 1200 + rr * (math.sin(w.angle + w.curl * age) - math.sin(w.angle)), 1e-3), "on its arc")
      assert.is_true(near(y, 600 - rr * (math.cos(w.angle + w.curl * age) - math.cos(w.angle)), 1e-3), "on its arc")
      local r = math.sqrt((x - 1200) ^ 2 + (y - 600) ^ 2)
      assert.is_true(r > 5 and r < w.speed * age - 1e-3, "out from the heart, curling (shorter than straight)")
      assert.is_true(alpha(w.texture) > 0.5)
      run:Unfold(w.born + w.life)
      assert.is_false(w.texture:IsShown())
      run:Release()
    end)

    it("is drawn at the panel's scale", function()
      local run = bloom:Begin(panelOn("RIGHT", 0.5), "Open")
      run:Unfold(0.5)
      local base, tip = baseAndTip(run.petals[1].texture)
      assert.is_true(near(dist(base, tip), 1.1 * HALF * 0.5, 1e-3))
      run:Release()
    end)

    it("mirrors everything about the body's middle on a panel on the left of the screen", function()
      seeded()
      local a = bloom:Begin(panelOn("RIGHT"), "Open")
      seeded()
      local b = bloom:Begin(panelOn("LEFT"), "Open")
      for _, t in ipairs({ 0.2, 0.4, 0.6 }) do
        a:Unfold(t)
        b:Unfold(t)
        for i, p in ipairs(a.petals) do
          local la, ra, ba, ta = box(p.texture)
          local lb, rb, bb, tb = box(b.petals[i].texture)
          assert.is_true(near(la, 2400 - rb, 1e-3) and near(ra, 2400 - lb, 1e-3), t)
          assert.is_true(near(ba, bb, 1e-3) and near(ta, tb, 1e-3), t)
          assert.is_true(rightWayRound(b.petals[i].texture))
        end
      end
      a:Release()
      b:Release()
    end)

    it("turns every quad the right way round", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = bloom:Begin(panelOn(side), "Open")
        for _, t in ipairs({ 0.1, 0.3, 0.5, 0.7 }) do
          run:Unfold(t)
          for _, tex in ipairs(run.taken) do
            if tex:IsShown() then assert.is_true(rightWayRound(tex), side .. " " .. t) end
          end
        end
        run:Release()
      end
    end)

    it("lingers on the driver until its last wisp, then gives everything back and stops", function()
      local run = bloom:Begin(panelOn(), "Open")
      run:Unfold(0.85)
      run:Linger()
      for _ = 1, 60 do step(0.01) end
      assert.is_true(bloom.living[run] == true)
      for _ = 1, 6 do step(0.01) end
      assert.is_nil(bloom.living[run])
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)

    it("draws a bloom with only its petals", function()
      local s = copy(BLOOM)
      s.Open.Core, s.Open.Wisps = nil, nil
      theme(s)
      local run = bloom:Begin(panelOn(), "Open")
      run:Unfold(0.3)
      assert.is_true(run.petals[1].texture:IsShown())
      run:Release()
    end)

    it("keeps its theme: a theme going under it is no error", function()
      local run = bloom:Begin(panelOn(), "Open")
      UseNextTheme()
      run:Unfold(0.3)
      run:Linger(0.85)
      for _ = 1, 80 do step(0.01) end
      run:Release()
    end)
  end)

  describe("dissolving", function()
    it("fades the panel over Vanish, gone at Hide", function()
      local run = bloom:Begin(panelOn(), "Close")
      assert.are.equal(1, run:Raise(0))
      assert.is_true(near(run:Raise(0.2), 1 - smoothstep(0, 0.38, 0.2)))
      assert.are.equal(0, run:Raise(0.4))
      run:Release()
    end)

    it("shimmers moonlight over the body over its Time, up and back", function()
      local run = bloom:Begin(panelOn(), "Close")
      run:Raise(0.2)
      local l, r, b, t = box(run.shimmer)
      assert.is_true(near(l, 1000) and near(r, 1400) and near(b, 300) and near(t, 900))
      assert.is_true(near(alpha(run.shimmer), 0.5))
      run:Raise(0.4)
      assert.is_false(run.shimmer:IsShown())
      run:Release()
    end)

    it("lets fireflies out of where the body was, rising, wandering no more than Wander, blinking", function()
      local run = bloom:Begin(panelOn(), "Close")
      assert.are.equal(10, #run.fireflies)
      for _, f in ipairs(run.fireflies) do
        assert.is_true(f.born >= 0 and f.born <= 0.35)
        assert.is_true(f.x >= 1000 and f.x <= 1400 and f.y >= 300 and f.y <= 900)
      end
      local f = run.fireflies[1]
      run:Raise(f.born - 0.001)
      assert.is_false(f.texture:IsShown())
      local age = f.life * 0.5
      run:Raise(f.born + age)
      local x, y = middle(f.texture)
      assert.is_true(near(y, f.y + f.rise * age + 12 * 0.6 * math.sin(2 * math.pi * f.r2 * age + f.p2), 1e-3), "risen")
      assert.is_true(math.abs(x - (f.x + f.drift * age)) <= 12 + 1e-6, "within Wander of its drift")
      local seen = {}
      for k = 0, 20 do
        run:Raise(f.born + f.life * 0.3 + k * 0.02)
        seen[#seen + 1] = alpha(f.texture)
      end
      table.sort(seen)
      assert.is_true(seen[#seen] - seen[1] > 0.3, "blinking")
      run:Raise(f.born + f.life)
      assert.is_false(f.texture:IsShown())
      run:Release()
    end)

    it("lets owl feathers fall rocking from where the body was, fading", function()
      local run = bloom:Begin(panelOn(), "Close")
      assert.are.equal(5, #run.feathers)
      local f = run.feathers[1]
      run:Raise(f.born + f.life * 0.5)
      local _, y = middle(f.texture)
      assert.is_true(y < f.y, "fallen")
      assert.is_true(near(y, f.y - f.fall * f.life * 0.5, 1e-3))
      local tilts = {}
      for k = 0, 10 do
        run:Raise(f.born + 0.05 + k * 0.1)
        local c = corners(f.texture)
        tilts[#tilts + 1] = math.deg(math.atan2(c[3][2] - c[1][2], c[3][1] - c[1][1]))
      end
      table.sort(tilts)
      assert.is_true(tilts[#tilts] - tilts[1] > 10 and tilts[#tilts] <= 25 + 1e-6 and tilts[1] >= -25 - 1e-6, "rocking")
      run:Raise(f.born + f.life)
      assert.is_false(f.texture:IsShown())
      run:Release()
    end)

    it("raises a crescent moon over it, its halo round it, in and out over Light, sinking as it sets (review T2)",
      function()
      local run = bloom:Begin(panelOn(), "Close")
      run:Raise(0.15)
      local x, y = middle(run.moon)
      assert.is_true(near(x, 1200) and near(y, 900 - 120 + 20 * smoothstep(0, 0.3, 0.15), 1e-6))
      run:Raise(1.0)
      local _, high = middle(run.moon)
      assert.is_true(near(high, 900 - 120 + 20), "risen")
      run:Raise(1.6)
      local _, low = middle(run.moon)
      assert.is_true(near(low, 900 - 120 + 20 - 20 * smoothstep(1.3, 1.7, 1.6), 1e-6), "sinking as it sets")
      run:Raise(0.15)
      local l, r = box(run.moon)
      assert.is_true(near(r - l, 90))
      assert.is_true(near(alpha(run.moon), smoothstep(0, 0.3, 0.15)))
      local hl, hr = box(run.halo)
      assert.is_true(near(hr - hl, 220))
      assert.is_true(near(alpha(run.halo), 0.5 * smoothstep(0, 0.3, 0.15)))
      run:Raise(1.5)
      assert.is_true(near(alpha(run.moon), 1 - smoothstep(1.3, 1.7, 1.5)))
      run:Raise(1.7)
      assert.is_false(run.moon:IsShown())
      assert.is_false(run.halo:IsShown())
      run:Release()
    end)

    it("mirrors on a panel on the left of the screen", function()
      local s = copy(BLOOM)
      s.Close.Moon.Across = 0.25
      theme(s)
      local run = bloom:Begin(panelOn("LEFT"), "Close")
      run:Raise(0.5)
      local x = middle(run.moon)
      assert.is_true(near(x, 1300), "a quarter in from its inner side, the right")
      run:Release()
    end)

    it("lingers until its moon has set, then gives everything back", function()
      local run = bloom:Begin(panelOn(), "Close")
      run:Raise(0.4)
      run:Linger()
      for _ = 1, 135 do step(0.01) end
      assert.is_true(bloom.living[run] == true)
      for _ = 1, 10 do step(0.01) end
      assert.is_nil(bloom.living[run])
    end)
  end)

  describe("runs", function()
    it("gives every texture back to the pool on Release, once", function()
      local run = bloom:Begin(panelOn(), "Close")
      local n = #run.taken
      local before = #bloom.pool
      run:Raise(0.2)
      run:Release()
      assert.are.equal(before + n, #bloom.pool)
      run:Release()
      assert.are.equal(before + n, #bloom.pool)
      for _, t in ipairs(bloom.pool) do assert.is_false(t:IsShown()) end
    end)

    it("gives back what it took when its Begin fails part way", function()
      local s = copy(BLOOM)
      s.Close.Moon.Color = "NoSuchColor"
      theme(s)
      local ok = pcall(bloom.Begin, bloom, panelOn(), "Close")
      assert.is_false(ok)
      for _, t in ipairs(bloom.pool) do assert.is_false(t:IsShown()) end
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = bloom:Begin(panel, "Close")
      run:Linger(0.4)
      local other = bloom:Begin(panelOn(), "Close")
      other:Linger(0.4)
      bloom:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(bloom.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      bloom.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = bloom:Begin(panelOn(), "Close")
      local good = bloom:Begin(panelOn(), "Close")
      bad:Linger(0.4)
      good:Linger(0.4)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(bloom.living[good] == true)
      bloom.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = bloom:Begin(panelOn(), "Close")
      run:Linger(0.4)
      bloom:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)

    it("sets both wrap modes on every texture it paints, so a pooled one keeps nothing of its last part", function()
      local run = bloom:Begin(panelOn(), "Open")
      for _, t in ipairs(run.taken) do
        local _, h, v = t:GetTexture()
        assert.are.equal("CLAMP", h or "CLAMP")
        assert.are.equal("CLAMP", v or "CLAMP")
      end
      run:Release()
    end)
  end)
end)
