-- gizmo_spec.lua -- ns.Gizmo (themes/next/Gizmo.lua): a Next theme's panel assembling itself from springing gears and
-- pistons as it opens and folded up by an overengineered contraption that short-circuits as it closes (Panel.Gizmo; the
-- Races - Gnome theme; asked: "maybe open is the window assembling itself from springing gears and pistons, and close is
-- a comically overengineered contraption folding it up until it short-circuits and sparks out with a puff of smoke?").
-- Opening, steel plates slide in from either side on pistons, springing past their place and back, gears pop in round
-- the body spinning, and the panel shows under the plates as they and the gears go and the pistons pull back. Closing,
-- the plates cover the panel as it fades and hides (the panel's part); then, alone on the layer, they fold up toward the
-- middle into a bar, wobbling, gears popping in along it, until it short-circuits: it shakes, arcs flicker, sparks fly,
-- the gears are flung off, and a puff of smoke rises as it fades. Run from a BetterBags checkout with this addon's folder
-- in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Gizmo.lua"))("BetterBags-Themes", ns)
local gizmo = ns.Gizmo

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

local GIZMO = {
  Open = {
    Reveal = { 0.5, 0.85 },
    Plates = { Texture = "Plate", Count = 4, Start = 0, Slide = 0.2, Stagger = 0.08, Overshoot = 1.7,
      Away = { 0.6, 0.9 } },
    Pistons = { Texture = "Rod", Thickness = 16, Reach = 40, Length = 128 },
    Gears = { Texture = "Gear", Alternate = "GearSteel", Count = 6, Size = { 30, 60 }, Born = { 0, 0.3 }, Pop = 0.2,
      Spin = 180, Away = { 0.65, 0.95 } },
  },
  Close = {
    Hide = 0.2,
    Vanish = { 0.04, 0.18 },
    Fade = { 1.0, 1.3 },
    Plates = { Texture = "Plate", Count = 4, In = { 0, 0.15 }, Fold = { 0.2, 0.6 }, Stagger = 0.06, Bar = 40,
      Squeeze = 0.7, Wobble = 6 },
    Gears = { Texture = "Gear", Count = 4, Size = { 30, 50 }, Born = { 0.25, 0.5 }, Pop = 0.15, Spin = 360,
      Fling = { Speed = { 200, 400 }, Gravity = 900, Spin = 720 } },
    Fizzle = { At = 0.65, Shake = 4, Decay = 0.25, Rate = 30,
      Arcs = { Texture = "Arc", Color = "Zap", Count = 3, Length = 60, Width = 16, Flicker = 12, Time = 0.3 },
      Sparks = { Texture = "Spark", Colors = { "Zap", "White" }, Count = 8, Speed = { 100, 250 }, Life = { 0.3, 0.6 },
        Length = 0.04, Width = 4, Gravity = 500, Angle = 90, Spread = 80 },
      Smoke = { Texture = "Smoke", Color = "Smoke", Alpha = 0.8, Count = 5, Size = { 40, 80 }, Growth = 2,
        Rise = { 30, 60 }, Life = { 0.6, 0.9 }, Spread = 60 } },
  },
}

-- When a Spec gizmo's open has gone out (the gears gone, 0.95) and its close (the last puff, 0.65 + 0.1 + 0.9).
local OPEN_CLEAR, CLOSE_CLEAR = 0.95, 1.65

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

local function angleOf(t)
  local c = corners(t)
  return math.deg(math.atan2(c[3][2] - c[1][2], c[3][1] - c[1][1]))
end

local function outBack(x, k)
  local u = x - 1
  return 1 + (k + 1) * u * u * u + k * u * u
end

describe("ns.Gizmo", function()
  local savedRandom

  local function theme(spec)
    UseNextTheme({
      Palette = { Zap = { 0.4, 0.9, 1, 1 }, Smoke = { 0.5, 0.5, 0.52, 1 } },
      Textures = { Plate = "plate.png", Rod = "rod.png", Gear = "gear.png", GearSteel = "gear_steel.png",
        Arc = "arc.png", Spark = "spark.png", Smoke = "smoke.png" },
      Panel = { Gizmo = spec },
    })
  end

  -- The body: left 1000, top 900, 400 x 600, its middle at 1200, 600.
  local function panelOn(side, scale)
    local s = scale or 1
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, 600 * s, 400 * s, s end }
  end

  local function driver()
    return gizmo:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded()
    local seed = 11
    gizmo.Random = function()
      seed = (seed * 16807) % 2147483647
      return seed / 2147483647
    end
  end

  before_each(function()
    savedRandom = gizmo.Random
    seeded()
    gizmo:Init()
    theme(copy(GIZMO))
  end)

  after_each(function()
    gizmo:Init()
    gizmo.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Gizmo.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Gizmo)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Gizmo.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Gizmo }, with.PanelEngines)
    end)
  end)

  describe("Check", function()
    local function has(problems, text)
      for _, p in ipairs(problems) do
        if p:find(text, 1, true) then return true end
      end
      return false, table.concat(problems, "; ")
    end

    it("finds nothing wrong with a whole gizmo", function()
      assert.are.same({}, gizmo:Check(copy(GIZMO)))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(GIZMO)
      s.Open.Plates.Colour = "White"
      s.Close.Fizzle.Arcs.Spin = 3
      s.Close.Gears.Fling = true
      local problems = gizmo:Check(s)
      assert.is_true(has(problems, "Panel.Gizmo.Open.Plates.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Gizmo.Close.Fizzle.Arcs.Spin: no such part"))
      assert.is_true(has(problems, "Panel.Gizmo.Close.Gears.Fling: a table"))
    end)

    it("needs a Reveal inside the bank's second, a Hide, and the panel faded out by it", function()
      local s = copy(GIZMO)
      s.Open.Reveal = { 0.5, 1.2 }
      s.Close.Hide = nil
      local problems = gizmo:Check(s)
      assert.is_true(has(problems, "Panel.Gizmo.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Gizmo.Close.Hide: more than nothing"))
      s = copy(GIZMO)
      s.Close.Vanish = { 0, 0.5 }
      assert.is_true(has(gizmo:Check(s), "Panel.Gizmo.Close.Vanish: ends by Hide"))
      s.Close.Vanish = nil
      assert.is_true(has(gizmo:Check(s), "Panel.Gizmo.Close.Vanish: two numbers, the first earlier"))
    end)

    it("needs whole plates, and every window, range and time a run reads", function()
      local s = copy(GIZMO)
      s.Open.Plates.Count = 2.5
      s.Open.Plates.Slide = 0
      s.Open.Plates.Away = nil
      s.Open.Gears.Size = { 60, 30 }
      s.Open.Gears.Pop = 0
      s.Close.Plates.Fold = { 0.6, 0.2 }
      s.Close.Gears.Fling.Speed = nil
      s.Close.Fizzle.Arcs.Time = 0
      s.Close.Fizzle.Smoke.Life = { 1 }
      s.Close.Fizzle.Sparks.Colors = { 7 }
      s.Close.Fade = nil
      local problems = gizmo:Check(s)
      assert.is_true(has(problems, "Panel.Gizmo.Open.Plates.Count: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Gizmo.Open.Plates.Slide: more than nothing"))
      assert.is_true(has(problems, "Panel.Gizmo.Open.Plates.Away: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Gizmo.Open.Gears.Size: two numbers, the first no later"))
      assert.is_true(has(problems, "Panel.Gizmo.Open.Gears.Pop: more than nothing"))
      assert.is_true(has(problems, "Panel.Gizmo.Close.Plates.Fold: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Gizmo.Close.Gears.Fling.Speed: two numbers, the first no later"))
      assert.is_true(has(problems, "Panel.Gizmo.Close.Fizzle.Arcs.Time: more than nothing"))
      assert.is_true(has(problems, "Panel.Gizmo.Close.Fizzle.Smoke.Life: two numbers, the first no later"))
      assert.is_true(has(problems, "Panel.Gizmo.Close.Fizzle.Sparks.Colors: palette names"))
      assert.is_true(has(problems, "Panel.Gizmo.Close.Fade: two numbers, the first earlier"))
    end)

    -- The bug review's F2 and its minor findings.
    it("needs the fold's stagger to fit in the fold, and names gear keys a phase does not read", function()
      local s = copy(GIZMO)
      s.Close.Plates.Count = 5
      s.Close.Plates.Stagger = 0.3
      s.Close.Gears.Away = { 1, 1.2 }
      s.Open.Gears.Fling = { Speed = { 1, 2 } }
      local problems = gizmo:Check(s)
      assert.is_true(has(problems, "Panel.Gizmo.Close.Plates.Stagger: its steps in from the edge end before Fold does"))
      assert.is_true(has(problems, "Panel.Gizmo.Close.Gears.Away: no such part"))
      assert.is_true(has(problems, "Panel.Gizmo.Open.Gears.Fling: no such part"))
    end)

    it("takes a gizmo with only the parts it has", function()
      assert.are.same({}, gizmo:Check({ Open = { Reveal = { 0.2, 0.5 } },
        Close = { Hide = 0.3, Vanish = { 0, 0.3 }, Fade = { 0.3, 0.5 } } }))
    end)

    it("finds nothing wrong with the gizmo of any theme the addon ships, its palette names all there", function()
      local sonataNext = FreshNextThemes()
      local loader = dofile("tools/next_theme_check/themes.lua")
      local keys = loader.Load()
      local checked = {}
      for _, key in ipairs(keys) do
        local resolved = sonataNext:Resolve(key)
        local G = resolved.Panel and resolved.Panel.Gizmo
        if G ~= nil then
          table.insert(checked, key)
          assert.are.same({}, gizmo:Check(G), key)
          local F = G.Close and G.Close.Fizzle
          for _, n in ipairs(F and F.Sparks and F.Sparks.Colors or {}) do
            assert.is_not_nil(resolved.Palette[n], key .. " names no color " .. n)
          end
        end
      end
      print("themes with a gizmo: " .. (#checked > 0 and table.concat(checked, ", ") or "none yet"))
      FreshNextThemes()
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(gizmo:Spec())
      assert.is_false(gizmo:Opens())
      assert.is_false(gizmo:Closes())
    end)

    it("shows the panel at the end of its Reveal, inside the bank's second; hides it at Hide", function()
      assert.are.equal(0.85, gizmo:OpenTime())
      assert.are.equal(0.85, gizmo:OpenLock())
      assert.are.equal(0.2, gizmo:CloseTime())
    end)

    it("knows when each phase's last part has gone out", function()
      assert.is_true(near(gizmo:ClearTime("Open"), OPEN_CLEAR), gizmo:ClearTime("Open"))
      assert.is_true(near(gizmo:ClearTime("Close"), CLOSE_CLEAR), gizmo:ClearTime("Close"))
      local s = copy(GIZMO)
      s.Open.Gears = nil
      s.Close.Fizzle = nil
      theme(s)
      assert.is_true(near(gizmo:ClearTime("Open"), 0.9), "the plates gone")
      assert.is_true(near(gizmo:ClearTime("Close"), 1.3), "faded")
    end)

    it("lists in its key tables every key the test gizmo gives", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      local O, C = GIZMO.Open, GIZMO.Close
      each(GIZMO, gizmo.KEYS, "Gizmo")
      each(O, gizmo.OPEN_KEYS, "Open")
      each(O.Plates, gizmo.OPEN_PLATES_KEYS, "Open.Plates")
      each(O.Pistons, gizmo.PISTONS_KEYS, "Pistons")
      each(O.Gears, gizmo.GEARS_KEYS, "Open.Gears")
      each(C, gizmo.CLOSE_KEYS, "Close")
      each(C.Plates, gizmo.CLOSE_PLATES_KEYS, "Close.Plates")
      each(C.Gears, gizmo.CLOSE_GEARS_KEYS, "Close.Gears")
      each(C.Gears.Fling, gizmo.FLING_KEYS, "Fling")
      each(C.Fizzle, gizmo.FIZZLE_KEYS, "Fizzle")
      each(C.Fizzle.Arcs, gizmo.ARCS_KEYS, "Arcs")
      each(C.Fizzle.Sparks, gizmo.SPARKS_KEYS, "Sparks")
      each(C.Fizzle.Smoke, gizmo.SMOKE_KEYS, "Smoke")
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels, taking no mouse", function()
      local layer = gizmo:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(25, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = gizmo:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(gizmo:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("assembling", function()
    it("shows the panel over its Reveal, none before", function()
      local run = gizmo:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.3))
      assert.is_true(near(run:Unfold(0.7), smoothstep(0.5, 0.85, 0.7)))
      assert.are.equal(1, run:Unfold(0.85))
      run:Release()
    end)

    it("cuts the plate into Count bands down the body, each its own slice of the art", function()
      local run = gizmo:Begin(panelOn(), "Open")
      assert.are.equal(4, #run.plates)
      run:Unfold(0.5)
      for i, plate in ipairs(run.plates) do
        local l, r, b, t = box(plate.texture)
        assert.is_true(near(l, 1000, 1e-6) and near(r, 1400, 1e-6), "at rest across the body")
        assert.is_true(near(t, 900 - (i - 1) * 150) and near(b, 900 - i * 150))
        local uv = uvs(plate.texture)
        assert.is_true(near(math.min(uv[1][2], uv[3][2]), (i - 1) / 4) and near(math.max(uv[2][2], uv[4][2]), i / 4))
      end
      run:Release()
    end)

    it("slides each plate in from alternate sides, one after another, springing past its place and back", function()
      local run = gizmo:Begin(panelOn(), "Open")
      run:Unfold(0.05)
      assert.is_true(run.plates[1].texture:IsShown())
      assert.is_false(run.plates[2].texture:IsShown(), "Stagger later")
      local x = 0.05 / 0.2
      local l = box(run.plates[1].texture)
      assert.is_true(near(l, 1000 - (1 - outBack(x, 1.7)) * 400, 1e-6), "the first from the inner side")
      run:Unfold(0.08 + 0.1)
      local l2 = box(run.plates[2].texture)
      assert.is_true(near(l2, 1000 + (1 - outBack(0.5, 1.7)) * 400, 1e-6), "the second from the outer side")
      local most = 0
      for k = 1, 20 do
        run:Unfold(0.2 * k / 20)
        local lk = box(run.plates[1].texture)
        most = math.max(most, lk - 1000)
      end
      assert.is_true(most > 5, "past its place")
      run:Release()
    end)

    it("drives each plate on a piston from Reach past the side it comes from, pulling back over Away", function()
      local run = gizmo:Begin(panelOn(), "Open")
      run:Unfold(0.5)
      local rod = run.plates[2].rod
      local l, r, b, t = box(rod)
      assert.is_true(near(l, 1400) and near(r, 1440), "from the plate's edge to its cylinder, Reach past the outer side")
      assert.is_true(near((b + t) / 2, 900 - 1.5 * 150) and near(t - b, 16))
      local uv = uvs(rod)
      local cylinder = (uv[3][1] > uv[1][1]) and "right" or "left"
      assert.are.equal("right", cylinder, "its cylinder (the art's right end) outward")
      l, r = box(run.plates[1].rod)
      assert.is_true(near(l, 960) and near(r, 1000), "the first's on the inner side")
      run:Unfold(0.75)
      l, r = box(rod)
      assert.is_true(near(l, 1400 + 40 * smoothstep(0.6, 0.9, 0.75)) and near(r, 1440), "pulling back")
      run:Unfold(0.9)
      assert.is_false(rod:IsShown())
      run:Release()
    end)

    it("keeps its cylinder its size: a shorter rod shows less of its chrome, never a squashed cylinder (review F1)",
      function()
      local run = gizmo:Begin(panelOn(), "Open")
      for _, t in ipairs({ 0.5, 0.75, 0.85 }) do
        run:Unfold(t)
        local rod = run.plates[2].rod
        if rod:IsShown() then
          local l, r = box(rod)
          local uv = uvs(rod)
          local u0, u1 = math.min(uv[1][1], uv[3][1]), math.max(uv[1][1], uv[3][1])
          assert.are.equal(1, u1, "its cylinder end whole")
          assert.is_true(near(u1 - u0, (r - l) / 128, 1e-6), "a unit of rod is a unit of art: " .. t)
        end
      end
      run:Release()
    end)

    it("fades its plates over Away, gone at its end", function()
      local run = gizmo:Begin(panelOn(), "Open")
      run:Unfold(0.75)
      assert.is_true(near(alpha(run.plates[1].texture), 1 - smoothstep(0.6, 0.9, 0.75)))
      run:Unfold(0.9)
      assert.is_false(run.plates[1].texture:IsShown())
      run:Release()
    end)

    it("pops its gears in round the body's edges, springing past their size, spinning each its own way", function()
      local run = gizmo:Begin(panelOn(), "Open")
      assert.are.equal(6, #run.gears)
      local g = run.gears[1]
      assert.is_true(g.born >= 0 and g.born <= 0.3)
      local x, y = g.x, g.y
      local onEdge = near(x, 1000) or near(x, 1400) or near(y, 900) or near(y, 300)
      assert.is_true(onEdge, "on an edge of the body")
      run:Unfold(g.born - 0.001)
      assert.is_false(g.texture:IsShown())
      local biggest = 0
      for k = 1, 20 do
        run:Unfold(g.born + 0.2 * k / 20)
        local c = corners(g.texture)
        biggest = math.max(biggest, math.sqrt((c[2][1] - c[1][1]) ^ 2 + (c[2][2] - c[1][2]) ^ 2))
      end
      assert.is_true(biggest > g.size, "springs past its size")
      run:Unfold(g.born + 0.3)
      local a1 = angleOf(g.texture)
      run:Unfold(g.born + 0.35)
      local a2 = angleOf(g.texture)
      assert.is_true(near(math.abs((a2 - a1 + 180) % 360 - 180), 180 * 0.05, 1e-3), "Spin degrees a second")
      assert.is_true(run.gears[1].spin ~= run.gears[2].spin, "each its own way")
      run:Release()
    end)

    it("fades its gears over their Away", function()
      local run = gizmo:Begin(panelOn(), "Open")
      local g = run.gears[1]
      run:Unfold(0.8)
      assert.is_true(near(alpha(g.texture), 1 - smoothstep(0.65, 0.95, 0.8)))
      run:Unfold(0.95)
      assert.is_false(g.texture:IsShown())
      run:Release()
    end)

    it("is drawn at the panel's scale", function()
      local run = gizmo:Begin(panelOn("RIGHT", 0.5), "Open")
      run:Unfold(0.5)
      local _, _, b, t = box(run.plates[2].rod)
      assert.is_true(near(t - b, 8))
      run:Release()
    end)

    it("mirrors everything about the body's middle on a panel on the left of the screen", function()
      seeded()
      local a = gizmo:Begin(panelOn("RIGHT"), "Open")
      seeded()
      local b = gizmo:Begin(panelOn("LEFT"), "Open")
      for _, t in ipairs({ 0.1, 0.3, 0.5 }) do
        a:Unfold(t)
        b:Unfold(t)
        for i, p in ipairs(a.plates) do
          for _, pair in ipairs({ { p.texture, b.plates[i].texture }, { p.rod, b.plates[i].rod } }) do
            if pair[1]:IsShown() then
              local la, ra, ba, ta = box(pair[1])
              local lb, rb, bb, tb = box(pair[2])
              assert.is_true(near(la, 2400 - rb, 1e-3) and near(ra, 2400 - lb, 1e-3), t)
              assert.is_true(near(ba, bb, 1e-3) and near(ta, tb, 1e-3))
              assert.is_true(rightWayRound(pair[2]))
            end
          end
        end
      end
      a:Release()
      b:Release()
    end)

    it("turns every quad the right way round", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = gizmo:Begin(panelOn(side), "Open")
        for _, t in ipairs({ 0.05, 0.15, 0.3, 0.7 }) do
          run:Unfold(t)
          for _, tex in ipairs(run.taken) do
            if tex:IsShown() then assert.is_true(rightWayRound(tex), side .. " " .. t) end
          end
        end
        run:Release()
      end
    end)

    it("lingers until its gears have gone, then gives everything back and stops", function()
      local run = gizmo:Begin(panelOn(), "Open")
      run:Unfold(0.85)
      run:Linger()
      step(0.05)
      assert.is_true(gizmo.living[run] == true)
      step(0.06)
      assert.is_nil(gizmo.living[run])
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)

    it("keeps its theme: a theme going under it is no error", function()
      local run = gizmo:Begin(panelOn(), "Open")
      UseNextTheme()
      run:Unfold(0.3)
      run:Linger(0.85)
      for _ = 1, 20 do step(0.01) end
      run:Release()
    end)
  end)

  describe("folding up and fizzling out", function()
    it("covers the panel with its plates over In as the panel fades over Vanish, gone at Hide", function()
      local run = gizmo:Begin(panelOn(), "Close")
      run:Raise(0.075)
      assert.is_true(near(alpha(run.plates[1].texture), smoothstep(0, 0.15, 0.075)))
      local l, r, b, t = box(run.plates[1].texture)
      assert.is_true(near(l, 1000) and near(r, 1400) and near(t, 900) and near(b, 750))
      assert.is_true(near(run:Raise(0.1), 1 - smoothstep(0.04, 0.18, 0.1)))
      assert.are.equal(0, run:Raise(0.2))
      run:Release()
    end)

    it("folds its plates into a bar at the body's middle, the outer ones first, squeezed and wobbling", function()
      local run = gizmo:Begin(panelOn(), "Close")
      run:Raise(0.3)
      local _, _, b1, t1 = box(run.plates[1].texture)
      local _, _, b2, t2 = box(run.plates[2].texture)
      assert.is_true(t1 - b1 < 150 - 1, "the outer plate folding")
      assert.is_true(near(t2 - b2, 150, 1e-6) or (t2 - b2) > (t1 - b1), "the inner one later")
      run:Raise(0.6)
      for _, plate in ipairs(run.plates) do
        local l, r, b, t = box(plate.texture)
        local x, y = middle(plate.texture)
        assert.is_true(near(x, 1200, 1e-3) and near(y, 600, 1e-3), "on the middle")
        assert.is_true(near(t - b, 10, 1e-3), "a quarter of the bar")
        assert.is_true(near(r - l, 280, 1e-3), "squeezed")
      end
      local tilts = 0
      for k = 1, 10 do
        run:Raise(0.2 + 0.4 * k / 10)
        tilts = math.max(tilts, math.abs(angleOf(run.plates[1].texture)))
      end
      assert.is_true(tilts > 1 and tilts <= 6 + 1e-6, "wobbling")
      run:Release()
    end)

    it("pops gears in along the bar, spinning, and flings them off as it fizzles", function()
      local run = gizmo:Begin(panelOn(), "Close")
      local g = run.gears[1]
      assert.is_true(g.born >= 0.25 and g.born <= 0.5)
      assert.is_true(math.abs(g.y - 600) <= 20 + 1e-6, "along the bar")
      run:Raise(0.64)
      local x0, y0 = middle(g.texture)
      run:Raise(0.65 + 0.1)
      local x1, y1 = middle(g.texture)
      local vx = math.cos(g.fling) * g.speed
      local vy = math.sin(g.fling) * g.speed
      assert.is_true(near(x1, g.x + vx * 0.1, 1e-3) and near(y1, g.y + vy * 0.1 - 0.5 * 900 * 0.01, 1e-3), "flung")
      assert.is_true(math.abs(x1 - x0) + math.abs(y1 - y0) > 5)
      run:Release()
    end)

    it("tumbles a flung gear at Fling.Spin even when it did not spin before (review F3)", function()
      local s = copy(GIZMO)
      s.Close.Gears.Spin = 0
      theme(s)
      local run = gizmo:Begin(panelOn(), "Close")
      local g = run.gears[1]
      run:Raise(0.66)
      local c = corners(g.texture)
      local a1 = math.deg(math.atan2(c[3][2] - c[1][2], c[3][1] - c[1][1]))
      run:Raise(0.75)
      c = corners(g.texture)
      local a2 = math.deg(math.atan2(c[3][2] - c[1][2], c[3][1] - c[1][1]))
      local turned = math.abs((a2 - a1 + 180) % 360 - 180)
      assert.is_true(near(turned, (720 * 0.09) % 360 > 180 and 360 - (720 * 0.09) % 360 or (720 * 0.09) % 360, 1e-3),
        "turned " .. turned)
      run:Release()
    end)

    it("short-circuits at its At: the bar shakes across, arcs flicker over it, sparks fly", function()
      local s = copy(GIZMO)
      s.Close.Gears = nil
      theme(s)
      local run = gizmo:Begin(panelOn(), "Close")
      run:Raise(0.64)
      for _, arc in ipairs(run.arcs) do assert.is_false(arc.texture:IsShown()) end
      for _, sp in ipairs(run.sparks) do assert.is_false(sp.texture:IsShown()) end
      local most = 0
      for k = 1, 30 do
        run:Raise(0.65 + 0.25 * k / 31)
        local x = middle(run.plates[1].texture)
        most = math.max(most, math.abs(x - 1200))
      end
      assert.is_true(most > 0.5 and most <= 4 + 1e-6, "shaken across")
      local seen, dark = false, false
      for k = 0, 30 do
        run:Raise(0.65 + 0.3 * k / 31)
        local arc = run.arcs[1].texture
        if arc:IsShown() and alpha(arc) > 0.2 then seen = true else dark = true end
      end
      assert.is_true(seen and dark, "flickering")
      run:Raise(0.65 + 0.3)
      for _, arc in ipairs(run.arcs) do assert.is_false(arc.texture:IsShown()) end
      run:Raise(0.7)
      local shown = 0
      for _, sp in ipairs(run.sparks) do
        if sp.texture:IsShown() then shown = shown + 1 end
      end
      assert.are.equal(8, shown)
      run:Release()
    end)

    it("lets a puff of smoke rise from the bar, swelling and thinning", function()
      local run = gizmo:Begin(panelOn(), "Close")
      assert.are.equal(5, #run.smoke)
      local p = run.smoke[1]
      assert.is_true(p.born >= 0.65 and p.born <= 0.75)
      assert.is_true(math.abs(p.x - 1200) <= 60 + 1e-6 and near(p.y, 600))
      run:Raise(p.born + p.life * 0.5)
      local _, y = middle(p.texture)
      assert.is_true(y > 600)
      local l, r = box(p.texture)
      assert.is_true(r - l > p.size)
      run:Raise(p.born + p.life)
      assert.is_false(p.texture:IsShown())
      run:Release()
    end)

    it("fades the contraption over Fade", function()
      local run = gizmo:Begin(panelOn(), "Close")
      run:Raise(1.15)
      assert.is_true(near(alpha(run.plates[1].texture), 1 - smoothstep(1.0, 1.3, 1.15)))
      run:Raise(1.3)
      assert.is_false(run.plates[1].texture:IsShown())
      run:Release()
    end)

    it("mirrors on a panel on the left of the screen", function()
      seeded()
      local a = gizmo:Begin(panelOn("RIGHT"), "Close")
      seeded()
      local b = gizmo:Begin(panelOn("LEFT"), "Close")
      a:Raise(0.75)
      b:Raise(0.75)
      local xa = middle(a.gears[1].texture)
      local xb = middle(b.gears[1].texture)
      assert.is_true(near(xa, 2400 - xb, 1e-3))
      a:Release()
      b:Release()
    end)

    it("lingers until its last puff, then gives everything back", function()
      local run = gizmo:Begin(panelOn(), "Close")
      run:Raise(0.2)
      run:Linger()
      for _ = 1, 140 do step(0.01) end
      assert.is_true(gizmo.living[run] == true)
      for _ = 1, 10 do step(0.01) end
      assert.is_nil(gizmo.living[run])
    end)
  end)

  describe("runs", function()
    it("gives every texture back to the pool on Release, once", function()
      local run = gizmo:Begin(panelOn(), "Close")
      local n = #run.taken
      local before = #gizmo.pool
      run:Raise(0.7)
      run:Release()
      assert.are.equal(before + n, #gizmo.pool)
      run:Release()
      assert.are.equal(before + n, #gizmo.pool)
      for _, t in ipairs(gizmo.pool) do assert.is_false(t:IsShown()) end
    end)

    it("gives back what it took when its Begin fails part way", function()
      local s = copy(GIZMO)
      s.Close.Fizzle.Smoke.Color = "NoSuchColor"
      theme(s)
      assert.is_false(pcall(gizmo.Begin, gizmo, panelOn(), "Close"))
      for _, t in ipairs(gizmo.pool) do assert.is_false(t:IsShown()) end
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = gizmo:Begin(panel, "Close")
      run:Linger(0.2)
      local other = gizmo:Begin(panelOn(), "Close")
      other:Linger(0.2)
      gizmo:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(gizmo.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      gizmo.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = gizmo:Begin(panelOn(), "Close")
      local good = gizmo:Begin(panelOn(), "Close")
      bad:Linger(0.2)
      good:Linger(0.2)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(gizmo.living[good] == true)
      gizmo.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = gizmo:Begin(panelOn(), "Close")
      run:Linger(0.2)
      gizmo:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)
end)
