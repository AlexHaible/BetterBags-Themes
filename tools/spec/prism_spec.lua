-- prism_spec.lua -- ns.Prism (themes/next/Prism.lua): a Next theme's panel growing out of crystal as it opens and
-- shattering into prismatic shards pulled up into a naaru's light as it closes (Panel.Prism; the Races - Draenei theme;
-- asked: "maybe open is crystals growing and refracting into the window shape with a holy chime, and close is it
-- shattering into prismatic shards that get pulled up into a naaru-like light?"). Opening, crystals grow in from the
-- body's edges as a wave of prismatic facets (triangles tiling the body, each its own hue) lights up from the bottom to
-- the top; a holy chime (a ring and a gleam) sounds at the heart and the panel shows as the facets and crystals fade.
-- Closing, the panel turns to crystal shards as it fades and hides (the panel's part); they crack apart and are pulled up
-- into a naaru's light, the nearest first, shrinking and turning as they go, the naaru's rays wheeling round it.
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Prism.lua"))("BetterBags-Themes", ns)
local prism = ns.Prism

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

local PRISM = {
  Open = {
    Reveal = { 0.5, 0.85 },
    Facets = { Texture = "Facet", Colors = { "Blue", "Violet", "Gold" }, Alpha = 0.8, Cells = 100, Jitter = 0.3,
      Tile = 200, Wave = { 0, 0.4 }, Flash = 0.25, Hold = 0.4, Away = { 0.55, 0.9 } },
    Crystals = { Texture = "Crystal", Colors = { "Blue", "Violet" }, Count = 8, Length = { 60, 120 }, Width = { 16, 28 },
      Born = { 0, 0.3 }, Grow = 0.25, Lean = 25, Away = { 0.6, 0.92 } },
    Chime = { Texture = "Ring", Color = "Gold", At = 0.5, From = 40, To = 300, Time = 0.4 },
    Gleam = { Texture = "Glow", Color = "Gold", At = 0.5, Size = 200, Time = 0.5 },
  },
  Close = {
    Hide = 0.25,
    Vanish = { 0.05, 0.22 },
    Shards = { Texture = "Facet", Colors = { "Blue", "Violet", "Gold" }, Cells = 100, Jitter = 0.3, In = { 0, 0.2 },
      Crack = { 0.25, 0.45 }, Drift = 20, Pull = { 0.45, 1.3 }, Stagger = 0.4, Spin = 180 },
    Naaru = { Texture = "Naaru", Color = "White", Size = 140, Down = 120, Light = { 0.2, 0.5, 1.25, 1.6 }, Pulse = 1.5,
      Rays = { Texture = "Ray", Color = "Gold", Alpha = 0.6, Count = 6, Length = 160, Width = 30, Spin = 30 } },
  },
}

local OPEN_CLEAR, CLOSE_CLEAR = 1.0, 1.6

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
  local l, r, b, tp = box(t)
  return (l + r) / 2, (b + tp) / 2
end

-- A triangle's middle: its three corners' (the fourth is on the third).
local function centroid(t)
  local c = corners(t)
  return (c[1][1] + c[2][1] + c[3][1]) / 3, (c[1][2] + c[2][2] + c[3][2]) / 3
end

local function area(t)
  local c = corners(t)
  return ((c[2][1] - c[1][1]) * (c[3][2] - c[1][2]) - (c[2][2] - c[1][2]) * (c[3][1] - c[1][1])) / 2
end

local function alpha(t)
  return (select(4, t:GetVertexColor()))
end

local function rightWayRound(t)
  local c = corners(t)
  local ax, ay = c[2][1] - c[1][1], c[2][2] - c[1][2]
  local bx, by = c[3][1] - c[1][1], c[3][2] - c[1][2]
  return ax * by - ay * bx >= -1e-6
end

describe("ns.Prism", function()
  local savedRandom

  local function theme(spec)
    UseNextTheme({
      Palette = { Blue = { 0.4, 0.7, 1, 1 }, Violet = { 0.7, 0.5, 1, 1 }, Gold = { 1, 0.9, 0.6, 1 } },
      Textures = { Facet = "facet.png", Crystal = "crystal.png", Ring = "ring.png", Glow = "glow.png",
        Naaru = "naaru.png", Ray = "ray.png" },
      Panel = { Prism = spec },
    })
  end

  -- The body: left 1000, top 900, 400 x 600 (to 300), its middle 1200, 600.
  local function panelOn(side, scale)
    local s = scale or 1
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, 600 * s, 400 * s, s end }
  end

  local function driver()
    return prism:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded()
    local seed = 11
    prism.Random = function()
      seed = (seed * 16807) % 2147483647
      return seed / 2147483647
    end
  end

  before_each(function()
    savedRandom = prism.Random
    seeded()
    prism:Init()
    theme(copy(PRISM))
  end)

  after_each(function()
    prism:Init()
    prism.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Prism.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Prism)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Prism.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Prism }, with.PanelEngines)
    end)
  end)

  describe("Check", function()
    local function has(problems, text)
      for _, p in ipairs(problems) do
        if p:find(text, 1, true) then return true end
      end
      return false, table.concat(problems, "; ")
    end

    it("finds nothing wrong with a whole prism", function()
      assert.are.same({}, prism:Check(copy(PRISM)))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(PRISM)
      s.Open.Facets.Colour = "Blue"
      s.Close.Naaru.Rays.Turn = 3
      s.Close.Shards = 4
      local problems = prism:Check(s)
      assert.is_true(has(problems, "Panel.Prism.Open.Facets.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Prism.Close.Naaru.Rays.Turn: no such part"))
      assert.is_true(has(problems, "Panel.Prism.Close.Shards: a table"))
    end)

    it("needs a Reveal inside the bank's second, a Hide, and the panel faded out by it", function()
      local s = copy(PRISM)
      s.Open.Reveal = { 0.5, 1.2 }
      s.Close.Hide = nil
      local problems = prism:Check(s)
      assert.is_true(has(problems, "Panel.Prism.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Prism.Close.Hide: more than nothing"))
      s = copy(PRISM)
      s.Close.Vanish = { 0, 0.4 }
      assert.is_true(has(prism:Check(s), "Panel.Prism.Close.Vanish: ends by Hide"))
    end)

    it("needs every window, range, envelope, count and size a run reads, and a pull longer than its stagger", function()
      local s = copy(PRISM)
      s.Open.Facets.Cells = 0
      s.Open.Facets.Jitter = 0.5
      s.Open.Facets.Away = nil
      s.Open.Crystals.Count = 2.5
      s.Open.Crystals.Length = { 120, 60 }
      s.Open.Chime.Time = 0
      s.Close.Shards.Stagger = 0.9
      s.Close.Shards.Crack = nil
      s.Close.Naaru.Light = { 0, 0.5, 0.4, 1 }
      s.Close.Naaru.Rays.Count = 1.5
      s.Close.Shards.Colors = { 3 }
      local problems = prism:Check(s)
      assert.is_true(has(problems, "Panel.Prism.Open.Facets.Cells: more than nothing"))
      assert.is_true(has(problems, "Panel.Prism.Open.Facets.Jitter: from 0 to under 0.45"))
      assert.is_true(has(problems, "Panel.Prism.Open.Facets.Away: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Prism.Open.Crystals.Count: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Prism.Open.Crystals.Length: two numbers, the first no later"))
      assert.is_true(has(problems, "Panel.Prism.Open.Chime.Time: more than nothing"))
      assert.is_true(has(problems, "Panel.Prism.Close.Shards.Stagger: shorter than Pull"))
      assert.is_true(has(problems, "Panel.Prism.Close.Shards.Crack: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Prism.Close.Naaru.Light: four times in order"))
      assert.is_true(has(problems, "Panel.Prism.Close.Naaru.Rays.Count: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Prism.Close.Shards.Colors: palette names"))
    end)

    it("needs a stagger of nothing or more: shards pulled in no later than Pull's end (review 1)", function()
      local s = copy(PRISM)
      s.Close.Shards.Stagger = -0.4
      assert.is_true(has(prism:Check(s), "Panel.Prism.Close.Shards.Stagger: no less than nothing"))
      s.Close.Shards.Tile = 0
      assert.is_true(has(prism:Check(s), "Panel.Prism.Close.Shards.Tile: more than nothing"))
    end)

    it("takes a prism with only the parts it has", function()
      assert.are.same({}, prism:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3, Vanish = { 0, 0.3 } } }))
    end)

    it("finds nothing wrong with the prism of any theme the addon ships, its palette names all there", function()
      local sonataNext = FreshNextThemes()
      local loader = dofile("tools/next_theme_check/themes.lua")
      local keys = loader.Load()
      local checked = {}
      for _, key in ipairs(keys) do
        local resolved = sonataNext:Resolve(key)
        local P = resolved.Panel and resolved.Panel.Prism
        if P ~= nil then
          table.insert(checked, key)
          assert.are.same({}, prism:Check(P), key)
          for _, part in ipairs({ P.Open and P.Open.Facets, P.Open and P.Open.Crystals, P.Close and P.Close.Shards }) do
            for _, n in ipairs(part and part.Colors or {}) do
              assert.is_not_nil(resolved.Palette[n], key .. " names no color " .. n)
            end
          end
        end
      end
      print("themes with a prism: " .. (#checked > 0 and table.concat(checked, ", ") or "none yet"))
      FreshNextThemes()
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(prism:Spec())
      assert.is_false(prism:Opens())
      assert.is_false(prism:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.are.equal(0.85, prism:OpenTime())
      assert.are.equal(0.85, prism:OpenLock())
      assert.are.equal(0.25, prism:CloseTime())
    end)

    it("knows when each phase's last part has gone out", function()
      assert.is_true(near(prism:ClearTime("Open"), OPEN_CLEAR), prism:ClearTime("Open"))
      assert.is_true(near(prism:ClearTime("Close"), CLOSE_CLEAR), prism:ClearTime("Close"))
      local s = copy(PRISM)
      s.Open.Gleam, s.Open.Chime = nil, nil
      s.Close.Naaru = nil
      theme(s)
      assert.is_true(near(prism:ClearTime("Open"), 0.92), "the crystals gone")
      assert.is_true(near(prism:ClearTime("Close"), 1.3), "the last shard pulled in")
    end)

    it("lists in its key tables every key the test prism gives", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      local O, C = PRISM.Open, PRISM.Close
      each(PRISM, prism.KEYS, "Prism")
      each(O, prism.OPEN_KEYS, "Open")
      each(O.Facets, prism.FACETS_KEYS, "Facets")
      each(O.Crystals, prism.CRYSTALS_KEYS, "Crystals")
      each(O.Chime, prism.CHIME_KEYS, "Chime")
      each(O.Gleam, prism.GLEAM_KEYS, "Gleam")
      each(C, prism.CLOSE_KEYS, "Close")
      each(C.Shards, prism.SHARDS_KEYS, "Shards")
      each(C.Naaru, prism.NAARU_KEYS, "Naaru")
      each(C.Naaru.Rays, prism.RAYS_KEYS, "Rays")
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels, taking no mouse", function()
      local layer = prism:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(25, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = prism:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(prism:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("growing out of crystal", function()
    it("shows the panel over its Reveal, none before", function()
      local run = prism:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.3))
      assert.is_true(near(run:Unfold(0.7), smoothstep(0.5, 0.85, 0.7)))
      assert.are.equal(1, run:Unfold(0.85))
      run:Release()
    end)

    it("tiles the body with its facets exactly, a grid of cells about Cells across, two triangles to each", function()
      local run = prism:Begin(panelOn(), "Open")
      -- 400 / 100 = 4 across, 600 / 100 = 6 down: 48 triangles.
      assert.are.equal(48, #run.facets)
      run:Unfold(0.5)
      local total = 0
      for _, f in ipairs(run.facets) do
        total = total + math.abs(area(f.texture))
        local x, y = centroid(f.texture)
        assert.is_true(x > 1000 and x < 1400 and y > 300 and y < 900)
      end
      assert.is_true(near(total, 400 * 600, 1e-3), "tiling the body exactly: " .. total)
      run:Release()
    end)

    it("keeps its art at its own scale, Tile units to a repeat, the same at every corner (review 2)", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = prism:Begin(panelOn(side), "Open")
        run:Unfold(0.5)
        for _, f in ipairs(run.facets) do
          local c = corners(f.texture)
          local uv = { f.texture:GetTexCoord() }
          for i = 1, 3 do
            -- Its place on the body (from the inner side: the left on the backpack, the right on the bank) over Tile.
            local x = side == "RIGHT" and c[i][1] - 1000 or 1400 - c[i][1]
            assert.is_true(near(uv[2 * i - 1], x / 200, 1e-6) and near(uv[2 * i], (900 - c[i][2]) / 200, 1e-6), side)
          end
          local _, h, v = f.texture:GetTexture()
          if h ~= nil then
            assert.are.equal("REPEAT", h)
            assert.are.equal("REPEAT", v)
          end
        end
        run:Release()
      end
    end)

    it("lights its facets in a wave from the bottom to the top over Wave, flashing then holding", function()
      local run = prism:Begin(panelOn(), "Open")
      run:Unfold(0.2)
      local low, high
      for _, f in ipairs(run.facets) do
        local _, y = centroid(f.texture)
        if f.texture:IsShown() then low = math.min(low or y, y) end
        if not f.texture:IsShown() then high = math.max(high or -1, f.lit) end
      end
      assert.is_true(low ~= nil and low < 450, "the bottom lit")
      for _, f in ipairs(run.facets) do
        local frac = (f.y - 300) / 600
        assert.is_true(near(f.lit, 0.4 * frac, 1e-9), "lit as the wave reaches its middle")
      end
      local f = run.facets[1]
      run:Unfold(f.lit + 0.25 * 0.15)
      assert.is_true(near(alpha(f.texture), 0.8), "at its flash's height")
      run:Unfold(f.lit + 0.3)
      assert.is_true(near(alpha(f.texture), 0.8 * 0.4 * (1 - smoothstep(0.55, 0.9, f.lit + 0.3)), 1e-9), "holding")
      run:Unfold(0.9)
      assert.is_false(f.texture:IsShown())
      run:Release()
    end)

    it("colors each facet one of its Colors", function()
      local run = prism:Begin(panelOn(), "Open")
      run:Unfold(0.5)
      local seen = {}
      for _, f in ipairs(run.facets) do
        local r, g = f.texture:GetVertexColor()
        seen[string.format("%.2f %.2f", r, g)] = true
      end
      local n = 0
      for _ in pairs(seen) do n = n + 1 end
      assert.are.equal(3, n)
      run:Release()
    end)

    it("grows its crystals in from the body's edges toward its middle, springing to their length", function()
      local run = prism:Begin(panelOn(), "Open")
      assert.are.equal(8, #run.crystals)
      local c = run.crystals[1]
      local onEdge = near(c.x, 1000) or near(c.x, 1400) or near(c.y, 900) or near(c.y, 300)
      assert.is_true(onEdge, "rooted on an edge")
      run:Unfold(c.born - 0.001)
      assert.is_false(c.texture:IsShown())
      local longest = 0
      for k = 1, 20 do
        run:Unfold(c.born + 0.25 * k / 20)
        local q = corners(c.texture)
        local bx, by = (q[2][1] + q[4][1]) / 2, (q[2][2] + q[4][2]) / 2
        local tx, ty = (q[1][1] + q[3][1]) / 2, (q[1][2] + q[3][2]) / 2
        longest = math.max(longest, math.sqrt((tx - bx) ^ 2 + (ty - by) ^ 2))
        -- Its base (the art's bottom, v 1) on its root.
        local uv = { c.texture:GetTexCoord() }
        local baseX, baseY = 0, 0
        for i = 1, 4 do
          if uv[2 * i] > 0.5 then baseX, baseY = baseX + q[i][1] / 2, baseY + q[i][2] / 2 end
        end
        assert.is_true(near(baseX, c.x, 1e-3) and near(baseY, c.y, 1e-3), "its base on its root")
      end
      assert.is_true(longest > c.length, "springing past its length")
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local r2 = prism:Begin(panelOn(side), "Open")
        r2:Unfold(0.56)
        for _, cr in ipairs(r2.crystals) do
          local q = corners(cr.texture)
          local mx = (q[1][1] + q[2][1] + q[3][1] + q[4][1]) / 4
          local my = (q[1][2] + q[2][2] + q[3][2] + q[4][2]) / 4
          local rx = side == "RIGHT" and cr.x or 2400 - cr.x
          assert.is_true((1200 - rx) * (mx - rx) + (600 - cr.y) * (my - cr.y) > 0, "pointing into the body")
        end
        r2:Release()
      end
      run:Unfold(0.92)
      assert.is_false(c.texture:IsShown())
      run:Release()
    end)

    it("chimes at its At: a ring thrown out and a gleam at the heart", function()
      local run = prism:Begin(panelOn(), "Open")
      run:Unfold(0.49)
      assert.is_false(run.chime:IsShown())
      run:Unfold(0.5 + 0.4 * 0.05)
      assert.is_true(near(alpha(run.chime), 0.5 * 0.95, 1e-6), "coming up, never popping on")
      run:Unfold(0.7)
      local x, y = middle(run.chime)
      assert.is_true(near(x, 1200) and near(y, 600))
      local l, r = box(run.chime)
      assert.is_true(near(r - l, 40 + 260 * (1 - 0.5 * 0.5)))
      assert.is_true(near(alpha(run.chime), 0.5))
      run:Unfold(0.5 + 0.5 * 0.15)
      assert.is_true(near(alpha(run.gleam), 1))
      run:Release()
    end)

    it("mirrors everything about the body's middle on a panel on the left of the screen", function()
      seeded()
      local a = prism:Begin(panelOn("RIGHT"), "Open")
      seeded()
      local b = prism:Begin(panelOn("LEFT"), "Open")
      for _, t in ipairs({ 0.2, 0.4 }) do
        a:Unfold(t)
        b:Unfold(t)
        for i, f in ipairs(a.facets) do
          if f.texture:IsShown() then
            local xa, ya = centroid(f.texture)
            local xb, yb = centroid(b.facets[i].texture)
            assert.is_true(near(xa, 2400 - xb, 1e-3) and near(ya, yb, 1e-3))
            assert.is_true(rightWayRound(b.facets[i].texture))
          end
        end
      end
      a:Release()
      b:Release()
    end)

    it("turns every quad the right way round", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = prism:Begin(panelOn(side), "Open")
        for _, t in ipairs({ 0.1, 0.3, 0.6 }) do
          run:Unfold(t)
          for _, tex in ipairs(run.taken) do
            if tex:IsShown() then assert.is_true(rightWayRound(tex), side .. " " .. t) end
          end
        end
        run:Release()
      end
    end)

    it("is drawn at the panel's scale", function()
      local run = prism:Begin(panelOn("RIGHT", 0.5), "Open")
      assert.are.equal(48, #run.facets, "the same cells, at its scale")
      run:Unfold(0.7)
      local l, r = box(run.chime)
      assert.is_true(near(r - l, (40 + 260 * 0.75) * 0.5))
      run:Release()
    end)

    it("lingers until its chime has died, then gives everything back", function()
      local run = prism:Begin(panelOn(), "Open")
      run:Unfold(0.85)
      run:Linger()
      step(0.1)
      assert.is_true(prism.living[run] == true)
      step(0.06)
      assert.is_nil(prism.living[run])
    end)

    it("keeps its theme: a theme going under it is no error", function()
      local run = prism:Begin(panelOn(), "Open")
      UseNextTheme()
      run:Unfold(0.3)
      run:Linger(0.85)
      for _ = 1, 20 do step(0.01) end
      run:Release()
    end)
  end)

  describe("shattering into the light", function()
    it("turns the panel to shards over In as it fades over Vanish, gone at Hide", function()
      local run = prism:Begin(panelOn(), "Close")
      run:Raise(0.1)
      assert.is_true(near(alpha(run.shards[1].texture), smoothstep(0, 0.2, 0.1)))
      assert.is_true(near(run:Raise(0.1), 1 - smoothstep(0.05, 0.22, 0.1)))
      assert.are.equal(0, run:Raise(0.25))
      local total = 0
      run:Raise(0.2)
      for _, sh in ipairs(run.shards) do total = total + math.abs(area(sh.texture)) end
      assert.is_true(near(total, 400 * 600, 1e-3), "tiling the body until it cracks")
      run:Release()
    end)

    it("cracks its shards apart, each Drift out from the body's middle over Crack", function()
      local run = prism:Begin(panelOn(), "Close")
      local sh = run.shards[1]
      run:Raise(0.25)
      local x0, y0 = centroid(sh.texture)
      run:Raise(0.45)
      local x1, y1 = centroid(sh.texture)
      local d = math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2)
      assert.is_true(near(d, 20, 1e-3), "Drift out: " .. d)
      local out = (x1 - x0) * (x0 - 1200) + (y1 - y0) * (y0 - 600)
      assert.is_true(out > 0, "away from the middle")
      run:Release()
    end)

    it("pulls its shards up into the naaru, the nearest first, shrinking and turning, gone as they arrive", function()
      local run = prism:Begin(panelOn(), "Close")
      local nearest, farthest
      for _, sh in ipairs(run.shards) do
        if nearest == nil or sh.start < nearest.start then nearest = sh end
        if farthest == nil or sh.start > farthest.start then farthest = sh end
      end
      assert.is_true(nearest.start >= 0.45 - 1e-9 and farthest.start <= 0.45 + 0.4 + 1e-9)
      run:Raise(0.45)
      local _, ny = centroid(nearest.texture)
      local _, fy = centroid(farthest.texture)
      assert.is_true(ny > fy, "the nearest is the highest, nearest the naaru")
      local dur = 0.85 - 0.4
      run:Raise(nearest.start + dur * 0.5)
      local a1 = math.abs(area(nearest.texture))
      local x, y = centroid(nearest.texture)
      local e = 0.5 ^ 3
      local sx, sy = nearest.cx, nearest.cy
      assert.is_true(near(x, sx + (1200 - sx) * e, 1e-3) and near(y, sy + (780 - sy) * e, 1e-3), "toward the naaru")
      assert.is_true(near(a1, nearest.area * (1 - e) ^ 2, 1e-3), "shrinking")
      run:Raise(nearest.start + dur)
      assert.is_false(nearest.texture:IsShown())
      run:Release()
    end)

    it("shines the naaru over the body, Down from its top, pulsing, its rays wheeling, in and out over Light", function()
      local run = prism:Begin(panelOn(), "Close")
      run:Raise(0.35)
      local x, y = middle(run.naaru)
      assert.is_true(near(x, 1200) and near(y, 780))
      local l, r = box(run.naaru)
      assert.is_true(near(r - l, 140 * (1 + 0.06 * math.sin(2 * math.pi * 1.5 * 0.35)), 1e-6))
      assert.is_true(near(alpha(run.naaru), smoothstep(0.2, 0.5, 0.35)))
      assert.are.equal(6, #run.rays)
      local function rayAngle(t)
        local q = corners(t)
        local bx, by = (q[2][1] + q[4][1]) / 2, (q[2][2] + q[4][2]) / 2
        local tx, ty = (q[1][1] + q[3][1]) / 2, (q[1][2] + q[3][2]) / 2
        return math.deg(math.atan2(ty - by, tx - bx))
      end
      local a1 = rayAngle(run.rays[1].texture)
      run:Raise(0.45)
      local a2 = rayAngle(run.rays[1].texture)
      assert.is_true(near(math.abs((a2 - a1 + 180) % 360 - 180), 3, 1e-3), "Spin degrees a second")
      run:Raise(1.6)
      assert.is_false(run.naaru:IsShown())
      run:Release()
    end)

    it("mirrors on a panel on the left of the screen", function()
      seeded()
      local a = prism:Begin(panelOn("RIGHT"), "Close")
      seeded()
      local b = prism:Begin(panelOn("LEFT"), "Close")
      a:Raise(0.6)
      b:Raise(0.6)
      local xa = centroid(a.shards[3].texture)
      local xb = centroid(b.shards[3].texture)
      assert.is_true(near(xa, 2400 - xb, 1e-3))
      assert.is_true(rightWayRound(b.shards[3].texture))
      a:Release()
      b:Release()
    end)

    it("lingers until the naaru's light is gone, then gives everything back", function()
      local run = prism:Begin(panelOn(), "Close")
      run:Raise(0.25)
      run:Linger()
      for _ = 1, 130 do step(0.01) end
      assert.is_true(prism.living[run] == true)
      for _ = 1, 10 do step(0.01) end
      assert.is_nil(prism.living[run])
    end)
  end)

  describe("runs", function()
    it("gives every texture back to the pool on Release, once", function()
      local run = prism:Begin(panelOn(), "Close")
      local n = #run.taken
      local before = #prism.pool
      run:Raise(0.6)
      run:Release()
      assert.are.equal(before + n, #prism.pool)
      run:Release()
      assert.are.equal(before + n, #prism.pool)
    end)

    it("gives back what it took when its Begin fails part way", function()
      local s = copy(PRISM)
      s.Close.Naaru.Rays.Color = "NoSuchColor"
      theme(s)
      assert.is_false(pcall(prism.Begin, prism, panelOn(), "Close"))
      for _, t in ipairs(prism.pool) do assert.is_false(t:IsShown()) end
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = prism:Begin(panel, "Close")
      run:Linger(0.25)
      local other = prism:Begin(panelOn(), "Close")
      other:Linger(0.25)
      prism:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(prism.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      prism.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = prism:Begin(panelOn(), "Close")
      local good = prism:Begin(panelOn(), "Close")
      bad:Linger(0.25)
      good:Linger(0.25)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(prism.living[good] == true)
      prism.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = prism:Begin(panelOn(), "Close")
      run:Linger(0.25)
      prism:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)
end)
