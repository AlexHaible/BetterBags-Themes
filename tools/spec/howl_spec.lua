-- howl_spec.lua -- ns.Howl (themes/next/Howl.lua): a Next theme's panel coming out of the fog under a full moon as it
-- opens and torn to shreds by a worgen's claws as it closes (Panel.Howl; the Races - Worgen theme; asked: "maybe open is
-- fog rolling in and parting under a full moon, and close is giant claw marks raking across the window and tearing it to
-- shreds?"). Opening, a full moon rises over the body, fog rolls in over it from both sides, a pair of eyes glints in it,
-- and the fog parts from the middle out as a shaft of moonlight falls through and the panel shows. Closing, eyes open
-- over the panel, claws rake across it (marks drawn in along each rake), and it is torn along the first rake's marks into
-- shreds of its own art that fall apart, turning and fading.
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Howl.lua"))("BetterBags-Themes", ns)
local howl = ns.Howl

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

local HOWL = {
  Open = {
    Reveal = { 0.45, 0.85 },
    Fog = { Texture = "Puff", Colors = { "Fog", "Mist" }, Alpha = 0.8, Count = 20, Size = { 100, 160 },
      Roll = { 0, 0.3 }, Part = { 0.4, 0.9 }, Reach = 100, Spread = 200, Stagger = 0.15, Spin = 30, Grow = 0.4 },
    Moon = { Texture = "Moon", Color = "White", Size = 160, Down = 60, Lift = 30, Light = { 0, 0.25, 0.75, 1.0 } },
    Beam = { Texture = "Beam", Color = "Moon", Alpha = 0.5, Width = 120, Light = { 0.3, 0.5, 0.7, 0.95 } },
    Eyes = { Texture = "Eye", Color = "Amber", Size = 24, Gap = 40, Down = 250, Light = { 0.1, 0.2, 0.35, 0.5 } },
  },
  Close = {
    Hide = 0.35,
    Vanish = { 0.24, 0.34 },
    Eyes = { Texture = "Eye", Color = "Amber", Size = 24, Gap = 40, Down = 120, Light = { 0, 0.06, 0.2, 0.35 } },
    Claws = { Texture = "Claw", Color = "Moon", BlendMode = "ADD", Count = 4, Gap = 30, Width = 16, Reach = 20,
      Stagger = 0.02, Linger = { 0.38, 0.6 } },
    Rakes = { { At = 0.08, Time = 0.1, Angle = -60, Shift = 0 }, { At = 0.2, Time = 0.1, Angle = -120, Shift = 40 } },
    Shreds = { Texture = "Body", Color = "White", Length = 120, Jitter = 0.3, Tile = 200, In = { 0.22, 0.32 },
      Fall = { 0.36, 1.4 }, Push = 60, Gravity = 900, Spin = 90, Stagger = 0.25 },
  },
}

local OPEN_CLEAR, CLOSE_CLEAR = 1.0, 1.4
-- The body: left 1000, top 900, 400 x 600 (to 300), its middle 1200, 600.
local L, R, T, B, CX, CY = 1000, 1400, 900, 300, 1200, 600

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

local function rightWayRound(t)
  local c = corners(t)
  local ax, ay = c[2][1] - c[1][1], c[2][2] - c[1][2]
  local bx, by = c[3][1] - c[1][1], c[3][2] - c[1][2]
  return ax * by - ay * bx >= -1e-6
end

-- The middle of the art's bottom (v 1) and of its top (v 0), of a quad drawn whole.
local function ends(t)
  local c = corners(t)
  local uv = { t:GetTexCoord() }
  local bx, by, tx, ty = 0, 0, 0, 0
  for i = 1, 4 do
    if uv[2 * i] > 0.5 then
      bx, by = bx + c[i][1] / 2, by + c[i][2] / 2
    else
      tx, ty = tx + c[i][1] / 2, ty + c[i][2] / 2
    end
  end
  return bx, by, tx, ty
end

local function shoelace(poly)
  local a = 0
  for i = 1, #poly do
    local p, q = poly[i], poly[i % #poly + 1]
    a = a + p.x * q.y - q.x * p.y
  end
  return a / 2
end

describe("ns.Howl", function()
  local savedRandom

  local function theme(spec)
    UseNextTheme({
      Palette = { Fog = { 0.7, 0.72, 0.75, 1 }, Mist = { 0.55, 0.6, 0.65, 1 }, Moon = { 0.75, 0.8, 0.9, 1 },
        Amber = { 1, 0.7, 0.3, 1 } },
      Textures = { Puff = "puff.png", Moon = "moon.png", Beam = "beam.png", Eye = "eye.png", Claw = "claw.png",
        Body = "body.png" },
      Panel = { Howl = spec },
    })
  end

  local function panelOn(side, scale)
    local s = scale or 1
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, 600 * s, 400 * s, s end }
  end

  local function driver()
    return howl:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded()
    local seed = 11
    howl.Random = function()
      seed = (seed * 16807) % 2147483647
      return seed / 2147483647
    end
  end

  -- Every shown texture's corners (each once: a triangle's third is drawn twice, and which of its corners is third
  -- depends on its winding), sorted, for comparing a run with its mirror.
  local function shapes(run, mirror)
    local out = {}
    for _, t in ipairs(run.taken) do
      if t:IsShown() then
        local pts, seen = {}, {}
        for _, p in ipairs(corners(t)) do
          local x = mirror and 2 * CX - p[1] or p[1]
          local key = string.format("%.3f,%.3f", x, p[2])
          if not seen[key] then
            seen[key] = true
            table.insert(pts, key)
          end
        end
        table.sort(pts)
        table.insert(out, table.concat(pts, " "))
      end
    end
    table.sort(out)
    return out
  end

  before_each(function()
    savedRandom = howl.Random
    seeded()
    howl:Init()
    theme(copy(HOWL))
  end)

  after_each(function()
    howl:Init()
    howl.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Howl.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Howl)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Howl.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Howl }, with.PanelEngines)
    end)
  end)

  describe("Check", function()
    local function has(problems, text)
      for _, p in ipairs(problems) do
        if p:find(text, 1, true) then return true end
      end
      return false, table.concat(problems, "; ")
    end

    it("finds nothing wrong with a whole howl", function()
      assert.are.same({}, howl:Check(copy(HOWL)))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(HOWL)
      s.Open.Fog.Colour = "Fog"
      s.Close.Claws.Sharp = true
      s.Close.Rakes[2].Speed = 3
      s.Open.Moon = 4
      local problems = howl:Check(s)
      assert.is_true(has(problems, "Panel.Howl.Open.Fog.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Howl.Close.Claws.Sharp: no such part"))
      assert.is_true(has(problems, "Panel.Howl.Close.Rakes.2.Speed: no such part"))
      assert.is_true(has(problems, "Panel.Howl.Open.Moon: a table"))
    end)

    it("needs a Reveal inside the bank's second, a Hide, and the panel faded out by it", function()
      local s = copy(HOWL)
      s.Open.Reveal = { 0.5, 1.2 }
      s.Close.Hide = nil
      local problems = howl:Check(s)
      assert.is_true(has(problems, "Panel.Howl.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Howl.Close.Hide: more than nothing"))
      s = copy(HOWL)
      s.Close.Vanish = { 0, 0.5 }
      assert.is_true(has(howl:Check(s), "Panel.Howl.Close.Vanish: ends by Hide"))
    end)

    it("needs every window, range, envelope, count and size a run reads", function()
      local s = copy(HOWL)
      s.Open.Fog.Count = 2.5
      s.Open.Fog.Size = { 160, 100 }
      s.Open.Fog.Part = nil
      s.Open.Fog.Colors = { 3 }
      s.Open.Moon.Size = 0
      s.Open.Moon.Light = { 0, 0.5, 0.4, 1 }
      s.Open.Beam.Width = -1
      s.Open.Eyes.Light = nil
      s.Close.Claws.Count = 0
      s.Close.Claws.Gap = 0
      s.Close.Claws.Linger = { 0.6, 0.4 }
      s.Close.Shreds.Length = 0
      s.Close.Shreds.Jitter = 0.5
      s.Close.Shreds.Fall = nil
      s.Close.Shreds.Tile = 0
      local problems = howl:Check(s)
      assert.is_true(has(problems, "Panel.Howl.Open.Fog.Count: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Howl.Open.Fog.Size: two numbers more than nothing, the first no larger"))
      assert.is_true(has(problems, "Panel.Howl.Open.Fog.Part: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Howl.Open.Fog.Colors: palette names"))
      assert.is_true(has(problems, "Panel.Howl.Open.Moon.Size: more than nothing"))
      assert.is_true(has(problems, "Panel.Howl.Open.Moon.Light: four times in order"))
      assert.is_true(has(problems, "Panel.Howl.Open.Beam.Width: more than nothing"))
      assert.is_true(has(problems, "Panel.Howl.Open.Eyes.Light: four times in order"))
      assert.is_true(has(problems, "Panel.Howl.Close.Claws.Count: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Howl.Close.Claws.Gap: more than nothing"))
      assert.is_true(has(problems, "Panel.Howl.Close.Claws.Linger: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Howl.Close.Shreds.Length: more than nothing"))
      assert.is_true(has(problems, "Panel.Howl.Close.Shreds.Jitter: from 0 to under 0.45"))
      assert.is_true(has(problems, "Panel.Howl.Close.Shreds.Fall: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Howl.Close.Shreds.Tile: more than nothing"))
    end)

    it("needs each stagger nothing or more and shorter than the time it is spread over", function()
      local s = copy(HOWL)
      s.Open.Fog.Stagger = 0.3
      s.Close.Shreds.Stagger = 1.1
      s.Close.Claws.Stagger = -0.1
      local problems = howl:Check(s)
      assert.is_true(has(problems, "Panel.Howl.Open.Fog.Stagger: shorter than Roll and Part"))
      assert.is_true(has(problems, "Panel.Howl.Close.Shreds.Stagger: shorter than Fall"))
      assert.is_true(has(problems, "Panel.Howl.Close.Claws.Stagger: no less than nothing"))
      s = copy(HOWL)
      s.Open.Fog.Stagger = -0.1
      assert.is_true(has(howl:Check(s), "Panel.Howl.Open.Fog.Stagger: no less than nothing"))
    end)

    it("needs its rakes a list of strokes, each with its time and angle", function()
      local s = copy(HOWL)
      s.Close.Rakes = {}
      assert.is_true(has(howl:Check(s), "Panel.Howl.Close.Rakes: a list of rakes"))
      s.Close.Rakes = { 4 }
      assert.is_true(has(howl:Check(s), "Panel.Howl.Close.Rakes.1: a table"))
      s.Close.Rakes = { { At = -0.1, Time = 0, Angle = "down", Shift = "x" } }
      local problems = howl:Check(s)
      assert.is_true(has(problems, "Panel.Howl.Close.Rakes.1.At: no less than nothing"))
      assert.is_true(has(problems, "Panel.Howl.Close.Rakes.1.Time: more than nothing"))
      assert.is_true(has(problems, "Panel.Howl.Close.Rakes.1.Angle: a number"))
      assert.is_true(has(problems, "Panel.Howl.Close.Rakes.1.Shift: a number"))
    end)

    it("needs what each part hangs on: claws their rakes, shreds both, a beam its moon", function()
      local s = copy(HOWL)
      s.Close.Rakes = nil
      local problems = howl:Check(s)
      assert.is_true(has(problems, "Panel.Howl.Close.Claws: needs Rakes"))
      assert.is_true(has(problems, "Panel.Howl.Close.Shreds: needs Claws and Rakes"))
      s = copy(HOWL)
      s.Close.Claws = nil
      problems = howl:Check(s)
      assert.is_true(has(problems, "Panel.Howl.Close.Rakes: needs Claws"))
      assert.is_true(has(problems, "Panel.Howl.Close.Shreds: needs Claws and Rakes"))
      s = copy(HOWL)
      s.Open.Moon = nil
      assert.is_true(has(howl:Check(s), "Panel.Howl.Open.Beam: needs Moon"))
    end)

    it("needs the shreds to cover the panel before it fades and to wait for it to hide (review 4)", function()
      local s = copy(HOWL)
      s.Close.Shreds.In = { 0.3, 0.4 }
      s.Close.Shreds.Fall = { 0.38, 1.4 }
      local problems = howl:Check(s)
      assert.is_true(has(problems, "Panel.Howl.Close.Shreds.In: from no later than Vanish's start to no later than Hide"))
      assert.is_true(has(problems, "Panel.Howl.Close.Shreds.Fall: from no earlier than In's end"))
      s = copy(HOWL)
      s.Close.Shreds.Fall = { 0.3, 1.4 }
      assert.is_true(has(howl:Check(s), "Panel.Howl.Close.Shreds.Fall: from no earlier than In's end"))
    end)

    it("needs art for every part it draws (review 5)", function()
      local s = copy(HOWL)
      s.Open.Fog.Texture, s.Open.Moon.Texture, s.Open.Beam.Texture, s.Open.Eyes.Texture = nil, nil, nil, nil
      s.Close.Claws.Texture, s.Close.Shreds.Texture, s.Close.Eyes.Texture = nil, nil, nil
      local problems = howl:Check(s)
      for _, path in ipairs({ "Open.Fog", "Open.Moon", "Open.Beam", "Open.Eyes", "Close.Claws", "Close.Shreds",
        "Close.Eyes" }) do
        assert.is_true(has(problems, "Panel.Howl." .. path .. ".Texture: a texture"), path)
      end
    end)

    it("takes a howl with only the parts it has", function()
      assert.are.same({}, howl:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3, Vanish = { 0, 0.3 } } }))
    end)

    it("finds nothing wrong with the howl of any theme the addon ships, its palette names all there", function()
      local sonataNext = FreshNextThemes()
      local loader = dofile("tools/next_theme_check/themes.lua")
      local keys = loader.Load()
      local checked = {}
      for _, key in ipairs(keys) do
        local resolved = sonataNext:Resolve(key)
        local P = resolved.Panel and resolved.Panel.Howl
        if P ~= nil then
          table.insert(checked, key)
          assert.are.same({}, howl:Check(P), key)
          for _, n in ipairs(P.Open and P.Open.Fog and P.Open.Fog.Colors or {}) do
            assert.is_not_nil(resolved.Palette[n], key .. " names no color " .. n)
          end
        end
      end
      print("themes with a howl: " .. (#checked > 0 and table.concat(checked, ", ") or "none yet"))
      FreshNextThemes()
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(howl:Spec())
      assert.is_false(howl:Opens())
      assert.is_false(howl:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.are.equal(0.85, howl:OpenTime())
      assert.are.equal(0.85, howl:OpenLock())
      assert.are.equal(0.35, howl:CloseTime())
    end)

    it("knows when each phase's last part has gone out", function()
      assert.is_true(near(howl:ClearTime("Open"), OPEN_CLEAR), howl:ClearTime("Open"))
      assert.is_true(near(howl:ClearTime("Close"), CLOSE_CLEAR), howl:ClearTime("Close"))
      local s = copy(HOWL)
      s.Open.Moon, s.Open.Beam = nil, nil
      s.Close.Shreds = nil
      theme(s)
      assert.is_true(near(howl:ClearTime("Open"), 0.9), "the fog parted")
      assert.is_true(near(howl:ClearTime("Close"), 0.6), "the claw marks gone")
    end)

    it("lists in its key tables every key the test howl gives", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      local O, C = HOWL.Open, HOWL.Close
      each(HOWL, howl.KEYS, "Howl")
      each(O, howl.OPEN_KEYS, "Open")
      each(O.Fog, howl.FOG_KEYS, "Fog")
      each(O.Moon, howl.MOON_KEYS, "Moon")
      each(O.Beam, howl.BEAM_KEYS, "Beam")
      each(O.Eyes, howl.EYES_KEYS, "Eyes")
      each(C, howl.CLOSE_KEYS, "Close")
      each(C.Eyes, howl.EYES_KEYS, "Close.Eyes")
      each(C.Claws, howl.CLAWS_KEYS, "Claws")
      each(C.Rakes[1], howl.RAKE_KEYS, "Rake")
      each(C.Shreds, howl.SHREDS_KEYS, "Shreds")
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels, taking no mouse", function()
      local layer = howl:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(25, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = howl:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(howl:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("out of the fog", function()
    it("shows the panel over its Reveal, none before", function()
      local run = howl:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.3))
      assert.is_true(near(run:Unfold(0.7), smoothstep(0.45, 0.85, 0.7)))
      assert.are.equal(1, run:Unfold(0.85))
      run:Release()
    end)

    it("lays Count puffs over the whole body, each at a size of its own", function()
      local run = howl:Begin(panelOn(), "Open")
      assert.are.equal(20, #run.fog)
      local quarters = {}
      for _, p in ipairs(run.fog) do
        assert.is_true(p.x >= L and p.x <= R and p.y >= B and p.y <= T, "resting inside the body")
        assert.is_true(p.size >= 100 and p.size <= 160)
        quarters[(p.x < CX and "l" or "r") .. (p.y < CY and "b" or "t")] = true
      end
      assert.are.same({ lb = true, lt = true, rb = true, rt = true }, quarters)
      run:Release()
    end)

    it("rolls each puff in from beyond the nearer side to its place over Roll, fading in", function()
      local run = howl:Begin(panelOn(), "Open")
      for _, p in ipairs(run.fog) do
        assert.is_true(p.born >= 0 and p.born <= 0.15)
        assert.are.equal(p.x < CX and L - 100 or R + 100, p.from)
      end
      local p = run.fog[1]
      run:Unfold(p.born - 0.001)
      assert.is_false(p.texture:IsShown() and alpha(p.texture) > 0)
      run:Unfold(p.born + 0.001)
      local x, y = middle(p.texture)
      assert.is_true(near(x, p.from, 0.05 * math.abs(p.x - p.from)) and near(y, p.y, 1e-6),
        "setting out from beyond the side")
      run:Unfold(0.3)
      x, y = middle(p.texture)
      assert.is_true(near(x, p.x, 1e-6) and near(y, p.y, 1e-6), "at its place once rolled in")
      assert.is_true(near(alpha(p.texture), 0.8, 1e-6), "at its full strength")
      local l, r = box(p.texture)
      assert.is_true(r - l >= p.size - 1e-6, "turned, a square at least its size across")
      run:Release()
    end)

    it("parts from the middle out over Part, each pushed away from the middle, growing and fading", function()
      local run = howl:Begin(panelOn(), "Open")
      for _, a in ipairs(run.fog) do
        for _, b in ipairs(run.fog) do
          if math.abs(a.x - CX) < math.abs(b.x - CX) then
            assert.is_true(a.part <= b.part, "the nearer the middle the sooner")
          end
        end
        assert.is_true(a.part >= 0.4 and a.part <= 0.55)
      end
      local p = run.fog[1]
      run:Unfold(p.part)
      local x0 = middle(p.texture)
      local l0, r0 = box(p.texture)
      run:Unfold(p.part + 0.2)
      local x1 = middle(p.texture)
      local l1, r1 = box(p.texture)
      assert.is_true((x1 - x0) * (p.x - CX) > 0, "pushed away from the middle")
      assert.is_true(r1 - l1 > r0 - l0, "growing")
      assert.is_true(alpha(p.texture) < 0.8, "fading")
      run:Unfold(0.9)
      for _, q in ipairs(run.fog) do
        assert.is_false(q.texture:IsShown(), "parted")
      end
      run:Release()
    end)

    it("draws each puff in one of its Colors", function()
      local run = howl:Begin(panelOn(), "Open")
      local seen = {}
      run:Unfold(0.3)
      for _, p in ipairs(run.fog) do
        local r = p.texture:GetVertexColor()
        seen[string.format("%.2f", r)] = true
      end
      assert.is_true(seen["0.70"] and seen["0.55"])
      run:Release()
    end)

    it("raises a full moon Lift over its light, Down from the body's top, its light in and out", function()
      local run = howl:Begin(panelOn(), "Open")
      run:Unfold(0.0001)
      local x, y = middle(run.moon)
      assert.is_true(near(x, CX) and near(y, T - 60, 1e-2))
      run:Unfold(0.25)
      x, y = middle(run.moon)
      assert.is_true(near(x, CX), "straight above the middle")
      assert.is_true(near(y, T - 60 + 30, 1e-6), "risen Lift")
      local l, r = box(run.moon)
      assert.is_true(near(r - l, 160))
      assert.is_true(near(alpha(run.moon), 1))
      run:Unfold(0.875)
      assert.is_true(near(alpha(run.moon), 0.5, 1e-6), "going out")
      run:Unfold(1.0)
      assert.is_false(run.moon:IsShown())
      run:Release()
    end)

    it("lets a shaft of moonlight fall from the moon to the body's bottom", function()
      local run = howl:Begin(panelOn(), "Open")
      run:Unfold(0.2)
      assert.is_false(run.beam:IsShown(), "dark before its light")
      run:Unfold(0.6)
      local bx, by, tx, ty = ends(run.beam)
      local mx, my = middle(run.moon)
      assert.is_true(near(tx, mx) and near(ty, my), "its art's top at the moon")
      assert.is_true(near(bx, CX) and near(by, B), "its bottom at the body's bottom")
      local l, r = box(run.beam)
      assert.is_true(near(r - l, 120))
      assert.is_true(near(alpha(run.beam), 0.5))
      run:Release()
    end)

    it("keeps the eyes inside a body shorter than their Down (review 1)", function()
      local short = { side = "RIGHT", BodyRect = function() return 1000, 900, 218, 300, 1 end }
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = howl:Begin(short, phase)
        run:Draw(phase == "Open" and 0.3 or 0.1)
        for _, eye in ipairs(run.eyes) do
          local _, _, b, t = box(eye)
          assert.is_true(b >= 900 - 218 - 1e-6 and t <= 900 + 1e-6, phase)
        end
        run:Release()
      end
    end)

    it("glints a pair of eyes in the fog, Gap apart, Down from the body's top", function()
      local run = howl:Begin(panelOn(), "Open")
      run:Unfold(0.05)
      assert.is_false(run.eyes[1]:IsShown())
      run:Unfold(0.3)
      local x1, y1 = middle(run.eyes[1])
      local x2, y2 = middle(run.eyes[2])
      assert.is_true(near(math.min(x1, x2), CX - 20) and near(math.max(x1, x2), CX + 20))
      assert.is_true(near(y1, T - 250) and near(y2, T - 250))
      local l, r = box(run.eyes[1])
      assert.is_true(near(r - l, 24))
      assert.is_true(near(alpha(run.eyes[1]), 1))
      run:Unfold(0.5)
      assert.is_false(run.eyes[1]:IsShown())
      run:Release()
    end)

    it("mirrors everything about the body's middle on a panel on the left of the screen", function()
      for _, at in ipairs({ 0.1, 0.3, 0.6 }) do
        seeded()
        local a = howl:Begin(panelOn("RIGHT"), "Open")
        seeded()
        local b = howl:Begin(panelOn("LEFT"), "Open")
        a:Unfold(at)
        b:Unfold(at)
        assert.are.same(shapes(a), shapes(b, true))
        a:Release()
        b:Release()
      end
    end)

    it("turns every quad the right way round", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = howl:Begin(panelOn(side), "Open")
        run:Unfold(0.6)
        for _, t in ipairs(run.taken) do
          if t:IsShown() then
            assert.is_true(rightWayRound(t), side)
          end
        end
        run:Release()
      end
    end)

    it("is drawn at the panel's scale", function()
      local run = howl:Begin(panelOn("RIGHT", 0.5), "Open")
      run:Unfold(0.25)
      local l, r = box(run.moon)
      assert.is_true(near(r - l, 80))
      local _, y = middle(run.moon)
      assert.is_true(near(y, T - 30 + 15, 1e-6))
      for _, p in ipairs(run.fog) do
        assert.are.equal(p.x < 1100 and L - 50 or 1200 + 50, p.from)
      end
      run:Release()
    end)

    it("lingers until the moon has set, then gives everything back", function()
      local run = howl:Begin(panelOn(), "Open")
      run:Unfold(0.85)
      run:Linger()
      step(0.1)
      assert.is_true(howl.living[run] == true)
      step(0.06)
      assert.is_nil(howl.living[run])
    end)

    it("keeps its theme: a theme going under it is no error", function()
      local run = howl:Begin(panelOn(), "Open")
      UseNextTheme()
      run:Unfold(0.3)
      run:Linger(0.85)
      for _ = 1, 20 do step(0.01) end
      run:Release()
    end)
  end)

  describe("torn to shreds", function()
    it("fades the panel over Vanish, gone at Hide", function()
      local run = howl:Begin(panelOn(), "Close")
      assert.are.equal(1, run:Raise(0.1))
      assert.is_true(near(run:Raise(0.3), 1 - smoothstep(0.24, 0.34, 0.3)))
      assert.are.equal(0, run:Raise(0.35))
      run:Release()
    end)

    it("opens a pair of eyes over the panel before the claws strike", function()
      local run = howl:Begin(panelOn(), "Close")
      run:Raise(0.07)
      local _, y = middle(run.eyes[1])
      assert.is_true(near(y, T - 120))
      assert.is_true(near(alpha(run.eyes[1]), 1))
      for _, c in ipairs(run.claws) do assert.is_false(c.texture:IsShown()) end
      run:Raise(0.36)
      assert.is_false(run.eyes[1]:IsShown())
      run:Release()
    end)

    it("rakes Count claws along each rake, Gap apart about its Shift, across the body and Reach past it", function()
      local run = howl:Begin(panelOn(), "Close")
      assert.are.equal(8, #run.claws)
      for _, c in ipairs(run.claws) do
        local rake = HOWL.Close.Rakes[c.rake]
        local th = math.rad(rake.Angle)
        local dx, dy = math.cos(th), math.sin(th)
        local len = math.sqrt((c.bx - c.ax) ^ 2 + (c.by - c.ay) ^ 2)
        assert.is_true(near((c.bx - c.ax) / len, dx) and near((c.by - c.ay) / len, dy), "along its rake")
        local q = (c.ax - CX) * -dy + (c.ay - CY) * dx
        assert.is_true(near(q, rake.Shift + (c.claw - 2.5) * 30, 1e-6), "Gap apart about the Shift")
        -- Reach in from each end, it meets the body's edge.
        for _, e in ipairs({ { c.ax + dx * 20, c.ay + dy * 20 }, { c.bx - dx * 20, c.by - dy * 20 } }) do
          local onEdge = near(e[1], L, 1e-6) or near(e[1], R, 1e-6) or near(e[2], T, 1e-6) or near(e[2], B, 1e-6)
          assert.is_true(onEdge and e[1] >= L - 1e-6 and e[1] <= R + 1e-6 and e[2] >= B - 1e-6 and e[2] <= T + 1e-6)
        end
        assert.are.equal(rake.At + (c.claw - 1) * 0.02, c.at)
      end
      run:Release()
    end)

    it("draws each mark in from where its claw strikes over its rake's Time, then fades it over Linger", function()
      local run = howl:Begin(panelOn(), "Close")
      local c = run.claws[2]
      local full = math.sqrt((c.bx - c.ax) ^ 2 + (c.by - c.ay) ^ 2)
      run:Raise(c.at - 0.001)
      assert.is_false(c.texture:IsShown())
      run:Raise(c.at + 0.05)
      local bx, by, tx, ty = ends(c.texture)
      local drawn = math.sqrt((tx - bx) ^ 2 + (ty - by) ^ 2)
      assert.is_true(near(bx, c.ax, 1e-6) and near(by, c.ay, 1e-6), "from where it strikes")
      assert.is_true(drawn > 0.3 * full and drawn < full, "part drawn")
      run:Raise(c.at + 0.1)
      bx, by, tx, ty = ends(c.texture)
      assert.is_true(near(bx, c.ax, 1e-6) and near(by, c.ay, 1e-6), "still from where it struck")
      assert.is_true(near(tx, c.bx, 1e-6) and near(ty, c.by, 1e-6), "all the way across")
      local l, r, b, t = box(c.texture)
      assert.is_true(r - l > 0 and t - b > 0)
      assert.is_true(near(alpha(c.texture), 1))
      run:Raise(0.49)
      assert.is_true(near(alpha(c.texture), 1 - smoothstep(0.38, 0.6, 0.49)))
      run:Raise(0.6)
      assert.is_false(c.texture:IsShown())
      run:Release()
    end)

    it("cuts the body into shreds along the first rake's marks, tiling it exactly", function()
      local run = howl:Begin(panelOn(), "Close")
      local th = math.rad(-60)
      local nx, ny = -math.sin(th), math.cos(th)
      local total = 0
      for _, piece in ipairs(run.shreds) do
        total = total + math.abs(shoelace(piece.poly))
        local lo = (piece.strip - 2.5) * 30
        for i, p in ipairs(piece.poly) do
          local nxt = piece.poly[i % #piece.poly + 1]
          assert.is_true(math.abs(p.x - nxt.x) + math.abs(p.y - nxt.y) > 1e-6, "no corner drawn twice")
          assert.is_true(p.x >= L - 1e-6 and p.x <= R + 1e-6 and p.y >= B - 1e-6 and p.y <= T + 1e-6, "inside")
          local q = (p.x - CX) * nx + (p.y - CY) * ny
          assert.is_true(q >= lo - 1e-6 and q <= lo + 30 + 1e-6, "between two of the rake's lines")
        end
      end
      assert.is_true(near(total, 400 * 600, 1e-3))
      assert.is_true(#run.shreds > 20)
      run:Release()
    end)

    it("tears a panel closed part shown at the strength it had (review 2)", function()
      local panel = panelOn()
      panel.frame = { GetAlpha = function() return 0.3 end }
      local run = howl:Begin(panel, "Close")
      run:Raise(0.33)
      assert.is_true(near(alpha(run.shreds[1].textures[1]), 0.3))
      run:Release()
    end)

    it("keeps the shreds' art the right way round on a panel on the left of the screen (review 3)", function()
      local run = howl:Begin(panelOn("LEFT"), "Close")
      run:Raise(0.33)
      for _, piece in ipairs(run.shreds) do
        for _, t in ipairs(piece.textures) do
          local c = corners(t)
          local uv = { t:GetTexCoord() }
          for i = 1, 4 do
            assert.is_true(near(uv[2 * i - 1], (c[i][1] - L) / 200, 1e-6) and near(uv[2 * i], (T - c[i][2]) / 200, 1e-6))
          end
        end
      end
      run:Release()
    end)

    -- A full bag docked at either screen edge (the bank on the left): the panel's fill reaches past the body's edge
    -- (BetterBags next/panel.lua panelProto:FillRect), and the client tiles its art from its own corner.
    it("tiles the shreds' art from where the panel's own fill starts (its FillRect: past a docked body's edge)",
      function()
      local SW, SH = 1920, 1200
      for _, side in ipairs({ "LEFT", "RIGHT" }) do
        local left = side == "LEFT" and 0 or SW - 458
        local panel = { side = side, BodyRect = function() return left, SH, SH, 458, 1 end }
        local fl, ft = side == "LEFT" and -37 or SW - 461, SH - 5
        panel.FillRect = function() return fl, ft, 458 + 40, SH end
        local run = howl:Begin(panel, "Close")
        run:Raise(0.33)
        assert.is_true(#run.shreds > 0)
        for _, piece in ipairs(run.shreds) do
          for _, t in ipairs(piece.textures) do
            local c, uv = corners(t), { t:GetTexCoord() }
            for i = 1, 4 do
              assert.is_true(near(uv[2 * i - 1], (c[i][1] - fl) / 200, 1e-6), side)
              assert.is_true(near(uv[2 * i], (ft - c[i][2]) / 200, 1e-6), side)
            end
          end
        end
        run:Release()
      end
    end)

    it("shows the shreds over In where the body is, carrying its art at its own scale", function()
      local run = howl:Begin(panelOn(), "Close")
      run:Raise(0.27)
      for _, piece in ipairs(run.shreds) do
        for _, t in ipairs(piece.textures) do
          assert.is_true(near(alpha(t), smoothstep(0.22, 0.32, 0.27)))
          local c = corners(t)
          local uv = { t:GetTexCoord() }
          for i = 1, 4 do
            assert.is_true(near(uv[2 * i - 1], (c[i][1] - L) / 200, 1e-6) and near(uv[2 * i], (T - c[i][2]) / 200, 1e-6))
          end
          local _, h, v = t:GetTexture()
          if h ~= nil then
            assert.are.equal("REPEAT", h)
            assert.are.equal("REPEAT", v)
          end
        end
      end
      run:Release()
    end)

    it("tears them apart from the marks, each falling, turning and fading in its own time", function()
      local run = howl:Begin(panelOn(), "Close")
      local th = math.rad(-60)
      local nx, ny = -math.sin(th), math.cos(th)
      local piece
      for _, p in ipairs(run.shreds) do
        assert.is_true(p.start >= 0.36 and p.start <= 0.61)
        local q = (p.cx - CX) * nx + (p.cy - CY) * ny
        if math.abs(q) > 1 then
          assert.is_true((p.vx * nx + p.vy * ny) * q > 0, "pushed away from the tear")
        end
        assert.is_true(math.abs(p.w) <= math.rad(90) + 1e-9)
        if #p.poly == 4 and piece == nil then piece = p end
      end
      assert.is_not_nil(piece)
      local t1 = piece.start + 0.3
      run:Raise(t1)
      local tau = t1 - piece.start
      local x, y = middle(piece.textures[1])
      assert.is_true(near(x, piece.cx + piece.vx * tau, 1e-6), "flying apart")
      assert.is_true(near(y, piece.cy + piece.vy * tau - 0.5 * 900 * tau * tau, 1e-6), "falling")
      run:Raise(1.39)
      for _, p in ipairs(run.shreds) do
        for _, t in ipairs(p.textures) do
          if t:IsShown() then assert.is_true(alpha(t) < 0.2, "fading out") end
        end
      end
      run:Raise(1.4)
      for _, p in ipairs(run.shreds) do
        for _, t in ipairs(p.textures) do assert.is_false(t:IsShown()) end
      end
      run:Release()
    end)

    it("turns each shred about its middle by its spin", function()
      local run = howl:Begin(panelOn(), "Close")
      local piece
      for _, p in ipairs(run.shreds) do
        if #p.poly == 4 and math.abs(p.w) > 0.1 then piece = p break end
      end
      run:Raise(piece.start + 0.4)
      local c = corners(piece.textures[1])
      local x, y = middle(piece.textures[1])
      -- One corner's place about the middle, against where it lay.
      local p0 = piece.poly[1]
      local angle0 = math.atan2(p0.y - piece.cy, p0.x - piece.cx)
      local best = math.huge
      for i = 1, 4 do
        local a = math.atan2(c[i][2] - y, c[i][1] - x)
        local d = math.abs((a - angle0 - piece.w * 0.4 + math.pi) % (2 * math.pi) - math.pi)
        best = math.min(best, d)
      end
      assert.is_true(best < 1e-6)
      run:Release()
    end)

    it("mirrors on a panel on the left of the screen", function()
      for _, at in ipairs({ 0.15, 0.3, 0.7 }) do
        seeded()
        local a = howl:Begin(panelOn("RIGHT"), "Close")
        seeded()
        local b = howl:Begin(panelOn("LEFT"), "Close")
        a:Raise(at)
        b:Raise(at)
        assert.are.same(shapes(a), shapes(b, true))
        a:Release()
        b:Release()
      end
    end)

    it("turns every quad the right way round", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = howl:Begin(panelOn(side), "Close")
        for _, at in ipairs({ 0.15, 0.3, 0.8 }) do
          run:Raise(at)
          for _, t in ipairs(run.taken) do
            if t:IsShown() then assert.is_true(rightWayRound(t), side .. " " .. at) end
          end
        end
        run:Release()
      end
    end)

    it("is drawn at the panel's scale", function()
      local run = howl:Begin(panelOn("RIGHT", 0.5), "Close")
      local c = run.claws[1]
      run:Raise(0.3)
      local bx, by, tx, ty = ends(c.texture)
      local q1 = c.texture
      local cs = corners(q1)
      local w = math.sqrt((cs[1][1] - cs[3][1]) ^ 2 + (cs[1][2] - cs[3][2]) ^ 2)
      assert.is_true(near(w, 8, 1e-6), "Width at its scale")
      assert.is_true(bx ~= tx or by ~= ty)
      local total = 0
      for _, piece in ipairs(run.shreds) do total = total + math.abs(shoelace(piece.poly)) end
      assert.is_true(near(total, 200 * 300, 1e-3))
      run:Release()
    end)

    it("lingers until the last shred has fallen, then gives everything back", function()
      local run = howl:Begin(panelOn(), "Close")
      run:Raise(0.35)
      run:Linger()
      for _ = 1, 100 do step(0.01) end
      assert.is_true(howl.living[run] == true)
      for _ = 1, 10 do step(0.01) end
      assert.is_nil(howl.living[run])
    end)
  end)

  describe("runs", function()
    it("gives every texture back to the pool on Release, once", function()
      local run = howl:Begin(panelOn(), "Close")
      local n = #run.taken
      local before = #howl.pool
      run:Raise(0.6)
      run:Release()
      assert.are.equal(before + n, #howl.pool)
      run:Release()
      assert.are.equal(before + n, #howl.pool)
    end)

    it("gives back what it took when its Begin fails part way", function()
      local s = copy(HOWL)
      s.Close.Shreds.Color = "NoSuchColor"
      theme(s)
      -- The layer's textures out of the pool, before and after (review T1: hidden alone, as take leaves them, proved
      -- nothing): what the failed Begin took is all back.
      local function out()
        local pooled, n = {}, 0
        for _, t in ipairs(howl.pool) do pooled[t] = true end
        for _, r in ipairs({ howl:Layer():GetRegions() }) do
          if not pooled[r] then n = n + 1 end
        end
        return n
      end
      local before = out()
      assert.is_false(pcall(howl.Begin, howl, panelOn(), "Close"))
      assert.are.equal(before, out())
      for _, t in ipairs(howl.pool) do assert.is_false(t:IsShown()) end
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = howl:Begin(panel, "Close")
      run:Linger(0.35)
      local other = howl:Begin(panelOn(), "Close")
      other:Linger(0.35)
      howl:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(howl.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      howl.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = howl:Begin(panelOn(), "Close")
      local good = howl:Begin(panelOn(), "Close")
      bad:Linger(0.35)
      good:Linger(0.35)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(howl.living[good] == true)
      howl.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = howl:Begin(panelOn(), "Close")
      run:Linger(0.35)
      howl:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)
end)
