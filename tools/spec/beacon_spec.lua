-- beacon_spec.lua -- ns.Beacon (themes/next/Beacon.lua): a Next theme's panel forged in gold under a beam of holy light
-- as it opens, and taken up a pillar of light as it closes (Panel.Beacon; the Races - Lightforged Draenei theme; asked:
-- "maybe open is a beam of holy light slamming down and forging the window in gold, and close is it ascending into a
-- pillar of light like a lightforged teleport?"). Opening, a beam slams down onto the body from above; a sigil flares
-- where it lands; molten gold runs round the body's edge from its bottom middle to its top; the body is stamped down in
-- plates of its own art from the bottom up, each glowing hot as it lands and cooling; motes rise in the beam; the panel
-- shows. Closing, a sigil and a pillar of light come up over the body as it fades; the body, in slices of its own art,
-- rises into the pillar from the bottom up, squeezed thin and stretched tall, turning gold; motes rise; the pillar
-- narrows to a thread and a flash marks it gone.
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Beacon.lua"))("BetterBags-Themes", ns)
local beacon = ns.Beacon

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

local BEACON = {
  Open = {
    Reveal = { 0.5, 0.85 },
    Beam = { Texture = "Beam", Color = "Gold", BlendMode = "ADD", Width = 100, Above = 200, Drop = { 0, 0.2 },
      Light = { 0, 0.05, 0.6, 0.9 } },
    Ring = { Texture = "Ring", Color = "Gold", BlendMode = "ADD", At = 0.2, Time = 0.4, Size = { 50, 400 }, Spin = 90 },
    Trace = { Texture = "Line", Color = "Gold", Width = 10, Run = { 0.2, 0.4 }, Away = { 0.6, 0.9 } },
    Plates = { Texture = "Body", Color = "White", Count = 6, Tile = 200, Forge = { 0.2, 0.6 }, Stagger = 0.12, Drop = 30,
      Heat = { Texture = "Glow", Color = "Gold", BlendMode = "ADD", Cool = 0.2 }, Away = { 0.85, 0.95 } },
    Motes = { Texture = "Mote", Colors = { "Gold", "Pale" }, BlendMode = "ADD", Count = 8, Size = { 10, 20 },
      Born = { 0.1, 0.5 }, Life = 0.4, Rise = 100 },
  },
  Close = {
    Hide = 0.3,
    Vanish = { 0.12, 0.28 },
    Slices = { Texture = "Body", Color = "White", Count = 8, Tile = 200, In = { 0.05, 0.12 }, Rise = { 0.15, 1.0 },
      Stagger = 0.3, Lift = 200, Squeeze = 0.1, Stretch = 1.5, Glow = "Gold" },
    Pillar = { Texture = "Beam", Color = "Gold", BlendMode = "ADD", Width = 120, Above = 200,
      Light = { 0.02, 0.2, 1.0, 1.25 }, Narrow = { 1.0, 1.2 } },
    Sigil = { Texture = "Ring", Color = "Gold", BlendMode = "ADD", Size = 300, Spin = 60,
      Light = { 0.05, 0.25, 0.9, 1.15 } },
    Motes = { Texture = "Mote", Colors = { "Gold" }, BlendMode = "ADD", Count = 10, Size = { 10, 20 },
      Born = { 0.1, 0.85 }, Life = 0.4, Rise = 150 },
    Flash = { Texture = "Glow", Color = "Pale", BlendMode = "ADD", At = 1.1, Size = 260, Time = 0.3 },
  },
}

local OPEN_CLEAR, CLOSE_CLEAR = 0.95, 1.4
-- The body: left 1000, top 900, 400 x 600 (to 300), its middle 1200, 600.
local L, T, B, CX, CY = 1000, 900, 300, 1200, 600
local GOLD = { 1, 0.8, 0.3, 1 }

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

local function flash(x)
  if x < 0.15 then
    return x / 0.15
  end
  local f = (1 - x) / 0.85
  return f * f
end

describe("ns.Beacon", function()
  local savedRandom

  local function theme(spec)
    UseNextTheme({
      Palette = { Gold = GOLD, Pale = { 1, 0.97, 0.85, 1 } },
      Textures = { Beam = "beam.png", Ring = "ring.png", Line = "line.png", Body = "body.png", Glow = "glow.png",
        Mote = "mote.png" },
      Panel = { Beacon = spec },
    })
  end

  local function panelOn(side, scale)
    local s = scale or 1
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, 600 * s, 400 * s, s end }
  end

  local function driver()
    return beacon:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded()
    local seed = 11
    beacon.Random = function()
      seed = (seed * 16807) % 2147483647
      return seed / 2147483647
    end
  end

  -- Every shown texture's corners, each once, sorted, for comparing a run with its mirror.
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

  local function has(problems, text)
    for _, p in ipairs(problems) do
      if p:find(text, 1, true) then return true end
    end
    return false, table.concat(problems, "; ")
  end

  before_each(function()
    savedRandom = beacon.Random
    seeded()
    beacon:Init()
    theme(copy(BEACON))
  end)

  after_each(function()
    beacon:Init()
    beacon.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Beacon.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Beacon)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Beacon.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Beacon }, with.PanelEngines)
    end)
  end)

  describe("Check", function()
    it("finds nothing wrong with a whole beacon", function()
      assert.are.same({}, beacon:Check(copy(BEACON)))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(BEACON)
      s.Open.Beam.Colour = "Gold"
      s.Open.Plates.Heat.Tilt = 1
      s.Close.Sigil = 4
      local problems = beacon:Check(s)
      assert.is_true(has(problems, "Panel.Beacon.Open.Beam.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Beacon.Open.Plates.Heat.Tilt: no such part"))
      assert.is_true(has(problems, "Panel.Beacon.Close.Sigil: a table"))
    end)

    it("needs a Reveal inside the bank's second, a Hide, and the panel faded out by it", function()
      local s = copy(BEACON)
      s.Open.Reveal = { 0.5, 1.2 }
      s.Close.Hide = nil
      local problems = beacon:Check(s)
      assert.is_true(has(problems, "Panel.Beacon.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Beacon.Close.Hide: more than nothing"))
      s = copy(BEACON)
      s.Close.Vanish = { 0.1, 0.5 }
      assert.is_true(has(beacon:Check(s), "Panel.Beacon.Close.Vanish: ends by Hide"))
    end)

    it("needs every window, range, envelope, count and size a run reads", function()
      local s = copy(BEACON)
      s.Open.Beam.Width = 0
      s.Open.Beam.Above = -1
      s.Open.Beam.Drop = { 0.2, 0.1 }
      s.Open.Beam.Light = { 0, 0.5, 0.4, 1 }
      s.Open.Ring.Size = { 400, 50 }
      s.Open.Ring.Time = 0
      s.Open.Trace.Run = nil
      s.Open.Plates.Count = 2.5
      s.Open.Plates.Drop = -5
      s.Open.Plates.Heat.Cool = 0
      s.Open.Plates.Heat.Tile = 0
      s.Open.Motes.Life = 0
      s.Open.Motes.Colors = { 3 }
      s.Close.Slices.Count = 0
      s.Close.Slices.Squeeze = 1.5
      s.Close.Slices.Stretch = -1
      s.Close.Slices.Lift = nil
      s.Close.Pillar.Narrow = { 1.2, 1.0 }
      s.Close.Sigil.Light = nil
      s.Close.Flash.Time = 0
      local problems = beacon:Check(s)
      assert.is_true(has(problems, "Panel.Beacon.Open.Beam.Width: more than nothing"))
      assert.is_true(has(problems, "Panel.Beacon.Open.Beam.Above: no less than nothing"))
      assert.is_true(has(problems, "Panel.Beacon.Open.Beam.Drop: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Beacon.Open.Beam.Light: four times in order"))
      assert.is_true(has(problems, "Panel.Beacon.Open.Ring.Size: two numbers more than nothing, the first no larger"))
      assert.is_true(has(problems, "Panel.Beacon.Open.Ring.Time: more than nothing"))
      assert.is_true(has(problems, "Panel.Beacon.Open.Trace.Run: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Beacon.Open.Plates.Count: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Beacon.Open.Plates.Drop: no less than nothing"))
      assert.is_true(has(problems, "Panel.Beacon.Open.Plates.Heat.Cool: more than nothing"))
      assert.is_true(has(problems, "Panel.Beacon.Open.Plates.Heat.Tile: more than nothing"))
      assert.is_true(has(problems, "Panel.Beacon.Open.Motes.Life: more than nothing"))
      assert.is_true(has(problems, "Panel.Beacon.Open.Motes.Colors: palette names"))
      assert.is_true(has(problems, "Panel.Beacon.Close.Slices.Count: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Beacon.Close.Slices.Squeeze: from 0 to 1"))
      assert.is_true(has(problems, "Panel.Beacon.Close.Slices.Stretch: no less than nothing"))
      assert.is_true(has(problems, "Panel.Beacon.Close.Slices.Lift: a number"))
      assert.is_true(has(problems, "Panel.Beacon.Close.Pillar.Narrow: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Beacon.Close.Sigil.Light: four times in order"))
      assert.is_true(has(problems, "Panel.Beacon.Close.Flash.Time: more than nothing"))
    end)

    it("needs each stagger nothing or more and shorter than the time it is spread over", function()
      local s = copy(BEACON)
      s.Open.Plates.Stagger = 0.4
      s.Close.Slices.Stagger = 0.85
      local problems = beacon:Check(s)
      assert.is_true(has(problems, "Panel.Beacon.Open.Plates.Stagger: shorter than Forge"))
      assert.is_true(has(problems, "Panel.Beacon.Close.Slices.Stagger: shorter than Rise"))
      s = copy(BEACON)
      s.Open.Plates.Stagger = -0.1
      s.Close.Slices.Stagger = -0.1
      problems = beacon:Check(s)
      assert.is_true(has(problems, "Panel.Beacon.Open.Plates.Stagger: no less than nothing"))
      assert.is_true(has(problems, "Panel.Beacon.Close.Slices.Stagger: no less than nothing"))
    end)

    it("needs the beam or the pillar for the motes rising in it", function()
      local s = copy(BEACON)
      s.Open.Beam = nil
      s.Close.Pillar = nil
      local problems = beacon:Check(s)
      assert.is_true(has(problems, "Panel.Beacon.Open.Motes: needs Beam"))
      assert.is_true(has(problems, "Panel.Beacon.Close.Motes: needs Pillar"))
    end)

    it("needs the plates there until the panel has shown", function()
      local s = copy(BEACON)
      s.Open.Plates.Away = { 0.6, 0.9 }
      assert.is_true(has(beacon:Check(s), "Panel.Beacon.Open.Plates.Away: from no earlier than Reveal's end"))
      s = copy(BEACON)
      s.Open.Plates.Forge = { 0.2, 0.9 }
      s.Open.Plates.Away = { 0.85, 0.92 }
      assert.is_true(has(beacon:Check(s), "Panel.Beacon.Open.Plates.Forge: ends by Away's start"))
    end)

    it("needs the slices to cover the panel before it fades and to wait for it", function()
      local s = copy(BEACON)
      s.Close.Slices.In = { 0.13, 0.2 }
      s.Close.Slices.Rise = { 0.2, 1.0 }
      assert.is_true(has(beacon:Check(s), "Panel.Beacon.Close.Slices.In: up by Vanish's start"))
      -- Coming in as the panel fades out (found by the bug review: a quarter of the world showed through).
      s = copy(BEACON)
      s.Close.Slices.In = { 0, 0.3 }
      s.Close.Vanish = { 0, 0.3 }
      s.Close.Slices.Rise = { 0.3, 1.0 }
      assert.is_true(has(beacon:Check(s), "Panel.Beacon.Close.Slices.In: up by Vanish's start"))
      s = copy(BEACON)
      s.Close.Slices.Rise = { 0.1, 1.0 }
      assert.is_true(has(beacon:Check(s), "Panel.Beacon.Close.Slices.Rise: from no earlier than In's end"))
    end)

    it("needs art for every part it draws, and a Glow that is a name", function()
      local s = copy(BEACON)
      for _, part in ipairs({ s.Open.Beam, s.Open.Ring, s.Open.Trace, s.Open.Plates, s.Open.Plates.Heat, s.Open.Motes,
        s.Close.Slices, s.Close.Pillar, s.Close.Sigil, s.Close.Motes, s.Close.Flash }) do
        part.Texture = nil
      end
      s.Close.Slices.Glow = 3
      local problems = beacon:Check(s)
      for _, path in ipairs({ "Open.Beam", "Open.Ring", "Open.Trace", "Open.Plates", "Open.Plates.Heat", "Open.Motes",
        "Close.Slices", "Close.Pillar", "Close.Sigil", "Close.Motes", "Close.Flash" }) do
        assert.is_true(has(problems, "Panel.Beacon." .. path .. ".Texture: a texture"), path)
      end
      assert.is_true(has(problems, "Panel.Beacon.Close.Slices.Glow: a palette name"))
    end)

    it("takes a beacon with only the parts it has", function()
      assert.are.same({}, beacon:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3, Vanish = { 0, 0.3 } } }))
    end)

    it("finds nothing wrong with the beacon of any theme the addon ships, its palette names all there", function()
      local sonataNext = FreshNextThemes()
      local loader = dofile("tools/next_theme_check/themes.lua")
      local keys = loader.Load()
      local checked = {}
      for _, key in ipairs(keys) do
        local resolved = sonataNext:Resolve(key)
        local P = resolved.Panel and resolved.Panel.Beacon
        if P ~= nil then
          table.insert(checked, key)
          assert.are.same({}, beacon:Check(P), key)
          local names = {}
          for _, phase in ipairs({ "Open", "Close" }) do
            for _, n in ipairs(P[phase] and P[phase].Motes and P[phase].Motes.Colors or {}) do
              table.insert(names, n)
            end
          end
          if P.Close and P.Close.Slices and P.Close.Slices.Glow then
            table.insert(names, P.Close.Slices.Glow)
          end
          for _, n in ipairs(names) do
            assert.is_not_nil(resolved.Palette[n], key .. " names no color " .. n)
          end
        end
      end
      print("themes with a beacon: " .. (#checked > 0 and table.concat(checked, ", ") or "none yet"))
      FreshNextThemes()
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(beacon:Spec())
      assert.is_false(beacon:Opens())
      assert.is_false(beacon:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.are.equal(0.85, beacon:OpenTime())
      assert.are.equal(0.85, beacon:OpenLock())
      assert.are.equal(0.3, beacon:CloseTime())
    end)

    it("knows when each phase's last part has gone out", function()
      assert.is_true(near(beacon:ClearTime("Open"), OPEN_CLEAR), beacon:ClearTime("Open"))
      assert.is_true(near(beacon:ClearTime("Close"), CLOSE_CLEAR), beacon:ClearTime("Close"))
      local s = copy(BEACON)
      s.Open.Beam, s.Open.Ring, s.Open.Trace, s.Open.Plates, s.Open.Motes = nil, nil, nil, nil, nil
      s.Close.Flash, s.Close.Motes = nil, nil
      theme(s)
      assert.is_true(near(beacon:ClearTime("Open"), 0.85), "only the reveal")
      assert.is_true(near(beacon:ClearTime("Close"), 1.25), "the pillar gone")
    end)

    it("lists in its key tables every key the test beacon gives", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      local O, C = BEACON.Open, BEACON.Close
      each(BEACON, beacon.KEYS, "Beacon")
      each(O, beacon.OPEN_KEYS, "Open")
      each(O.Beam, beacon.BEAM_KEYS, "Beam")
      each(O.Ring, beacon.RING_KEYS, "Ring")
      each(O.Trace, beacon.TRACE_KEYS, "Trace")
      each(O.Plates, beacon.PLATES_KEYS, "Plates")
      each(O.Plates.Heat, beacon.HEAT_KEYS, "Heat")
      each(O.Motes, beacon.MOTES_KEYS, "Motes")
      each(C, beacon.CLOSE_KEYS, "Close")
      each(C.Slices, beacon.SLICES_KEYS, "Slices")
      each(C.Pillar, beacon.PILLAR_KEYS, "Pillar")
      each(C.Sigil, beacon.SIGIL_KEYS, "Sigil")
      each(C.Motes, beacon.MOTES_KEYS, "Motes")
      each(C.Flash, beacon.FLASH_KEYS, "Flash")
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels, taking no mouse", function()
      local layer = beacon:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(25, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = beacon:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(beacon:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("forged under a beam of light", function()
    it("shows the panel over its Reveal, none before", function()
      local run = beacon:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.3))
      assert.is_true(near(run:Unfold(0.7), smoothstep(0.5, 0.85, 0.7)))
      assert.are.equal(1, run:Unfold(0.85))
      run:Release()
    end)

    it("slams a beam down from Above the body onto its bottom over Drop, faster and faster", function()
      local run = beacon:Begin(panelOn(), "Open")
      run:Unfold(0.1)
      local l, r, b, t = box(run.beam)
      -- Half way through its drop, an eighth of the way down (x cubed): its foot at 1100 - 800 / 8.
      assert.is_true(near(l, 1150) and near(r, 1250) and near(t, 1100) and near(b, 1000), string.format("%g %g", b, t))
      assert.is_true(near(alpha(run.beam), 1))
      local uv = { run.beam:GetTexCoord() }
      assert.is_true(near(uv[2], 0) and near(uv[4], 1), "its art from its top to its foot")
      run:Unfold(0.2)
      l, r, b, t = box(run.beam)
      assert.is_true(near(l, 1150) and near(r, 1250) and near(b, B) and near(t, 1100), "landed on the body's bottom")
      run:Unfold(0.75)
      assert.is_true(near(alpha(run.beam), 1 - smoothstep(0.6, 0.9, 0.75)))
      run:Unfold(0.9)
      assert.is_false(run.beam:IsShown())
      run:Release()
    end)

    it("flares a sigil at the body's middle as the beam lands, growing over Time and turning", function()
      local run = beacon:Begin(panelOn(), "Open")
      run:Unfold(0.19)
      assert.is_false(run.ring:IsShown())
      run:Unfold(0.4)
      local c = corners(run.ring)
      local side = math.sqrt((c[3][1] - c[1][1]) ^ 2 + (c[3][2] - c[1][2]) ^ 2)
      assert.is_true(near(side, 50 + 350 * (1 - 0.5 ^ 3)), side)
      local x, y = middle(run.ring)
      assert.is_true(near(x, CX) and near(y, CY))
      local turn = math.atan2(c[3][2] - c[1][2], c[3][1] - c[1][1])
      assert.is_true(near(turn, math.rad(90) * 0.2), "Spin a second since it landed")
      assert.is_true(near(alpha(run.ring), flash(0.5)))
      run:Unfold(0.2 + 0.4 * 0.15)
      assert.is_true(near(alpha(run.ring), 1), "up over its first 0.15")
      run:Unfold(0.6)
      assert.is_false(run.ring:IsShown())
      run:Release()
    end)

    it("runs molten gold round the body's edge from its bottom middle up both sides over Run", function()
      local run = beacon:Begin(panelOn(), "Open")
      assert.are.equal(6, #run.trace)
      run:Unfold(0.2)
      for _, t in ipairs(run.trace) do assert.is_false(t:IsShown()) end
      -- Half way: 490 of each side's 980 (200 along the bottom, 580 up the side between, 200 along the top).
      run:Unfold(0.3)
      local l, r, b, t = box(run.trace[1])
      assert.is_true(near(l, 1000) and near(r, 1200) and near(b, 300) and near(t, 310), "the bottom, left")
      l, r, b, t = box(run.trace[2])
      assert.is_true(near(l, 1000) and near(r, 1010) and near(b, 310) and near(t, 600), "part way up the left")
      assert.is_false(run.trace[3]:IsShown())
      l, r, b, t = box(run.trace[4])
      assert.is_true(near(l, 1200) and near(r, 1400) and near(b, 300) and near(t, 310), "the bottom, right")
      l, r, b, t = box(run.trace[5])
      assert.is_true(near(l, 1390) and near(r, 1400) and near(b, 310) and near(t, 600), "part way up the right")
      run:Unfold(0.4)
      l, r, b, t = box(run.trace[3])
      assert.is_true(near(l, 1000) and near(r, 1200) and near(b, 890) and near(t, 900), "met at the top")
      -- Every point of the band Width in from the edge lit exactly once (its corners too).
      local area = 0
      for _, tr in ipairs(run.trace) do
        local tl, tr_, tb, tt = box(tr)
        area = area + (tr_ - tl) * (tt - tb)
      end
      assert.is_true(near(area, 400 * 600 - 380 * 580, 1e-6), "the band, once: " .. area)
      for _, tr in ipairs(run.trace) do
        assert.is_true(tr:IsShown())
        assert.is_true(near(alpha(tr), 1))
      end
      run:Unfold(0.75)
      assert.is_true(near(alpha(run.trace[1]), 1 - smoothstep(0.6, 0.9, 0.75)))
      run:Unfold(0.9)
      assert.is_false(run.trace[1]:IsShown())
      run:Release()
    end)

    it("stamps the body down in Count plates from the bottom up, each from Drop above to its place", function()
      local run = beacon:Begin(panelOn(), "Open")
      assert.are.equal(6, #run.plates)
      for i, p in ipairs(run.plates) do
        assert.is_true(near(p.start, 0.2 + 0.12 * (100 * i - 50) / 600), i)
        if i > 1 then assert.is_true(p.start > run.plates[i - 1].start, "the lower the sooner") end
      end
      local p = run.plates[1]
      run:Unfold(p.start - 0.001)
      assert.is_false(p.texture:IsShown())
      run:Unfold(p.start + 0.14)
      local l, r, b, t = box(p.texture)
      -- Its foot where it lands, its top still Drop * (1 - x^2) above its place: stretched as it slams, leaving no gap
      -- under it for the world to show through (seen in the storyboards: a slid plate left one).
      assert.is_true(near(l, L) and near(r, 1400) and near(b, 300) and near(t, 422.5), "half way down from Drop")
      assert.is_true(near(alpha(p.texture), 1))
      run:Unfold(p.start + 0.28 * 0.1)
      assert.is_true(near(alpha(p.texture), smoothstep(0, 0.25, 0.1)), "coming in over its first quarter")
      run:Unfold(0.6)
      local total = 0
      for i, q in ipairs(run.plates) do
        l, r, b, t = box(q.texture)
        assert.is_true(near(l, L) and near(r, 1400) and near(b, B + (i - 1) * 100) and near(t, B + i * 100), i)
        total = total + (r - l) * (t - b)
      end
      assert.is_true(near(total, 400 * 600, 1e-3), "tiling the body")
      run:Unfold(0.9)
      assert.is_true(near(alpha(p.texture), 1 - smoothstep(0.85, 0.95, 0.9)))
      run:Unfold(0.95)
      assert.is_false(p.texture:IsShown())
      run:Release()
    end)

    it("carries the body's art on the plates at its own scale, unflipped on either side", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = beacon:Begin(panelOn(side), "Open")
        run:Unfold(0.6)
        for _, p in ipairs(run.plates) do
          local c = corners(p.texture)
          local uv = { p.texture:GetTexCoord() }
          for i = 1, 4 do
            assert.is_true(near(uv[2 * i - 1], (c[i][1] - L) / 200) and near(uv[2 * i], (T - c[i][2]) / 200), side)
          end
          local _, h, v = p.texture:GetTexture()
          if h ~= nil then
            assert.are.equal("REPEAT", h)
            assert.are.equal("REPEAT", v)
          end
        end
        run:Release()
      end
    end)

    it("heats each plate as it is stamped and cools it over Cool once it lands", function()
      local run = beacon:Begin(panelOn(), "Open")
      local p = run.plates[1]
      local landed = p.start + 0.28
      run:Unfold(p.start + 0.14)
      assert.are.same({ box(p.texture) }, { box(p.heat) })
      assert.is_true(near(alpha(p.heat), 1), "hot as it falls")
      local r, g, b = p.heat:GetVertexColor()
      assert.is_true(near(r, 1) and near(g, 0.8) and near(b, 0.3), "in its Heat's color")
      run:Unfold(landed + 0.1)
      assert.is_true(near(alpha(p.heat), 1 - smoothstep(landed, landed + 0.2, landed + 0.1)), "cooling")
      run:Unfold(landed + 0.2)
      assert.is_false(p.heat:IsShown())
      run:Release()
    end)

    it("lays the heat's own art over a plate: once across it, or every Tile where the plate lies", function()
      local function uvs(t)
        local c, uv = corners(t), { t:GetTexCoord() }
        local out = {}
        for i = 1, 4 do out[i] = { c[i][1], c[i][2], uv[2 * i - 1], uv[2 * i] } end
        return out
      end
      local run = beacon:Begin(panelOn(), "Open")
      local p = run.plates[2]
      run:Unfold(p.start + 0.28)
      for _, q in ipairs(uvs(p.heat)) do
        assert.is_true(near(q[3], (q[1] - L) / 400) and near(q[4], (B + 200 - q[2]) / 100), "once across the plate")
      end
      run:Release()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local s = copy(BEACON)
        s.Open.Plates.Heat.Tile = 50
        theme(s)
        run = beacon:Begin(panelOn(side), "Open")
        p = run.plates[2]
        run:Unfold(p.start + 0.28)
        for _, q in ipairs(uvs(p.heat)) do
          assert.is_true(near(q[3], (q[1] - L) / 50) and near(q[4], (T - q[2]) / 50), side .. ": every Tile")
        end
        local _, h, v = p.heat:GetTexture()
        if h ~= nil then
          assert.are.equal("REPEAT", h)
          assert.are.equal("REPEAT", v)
        end
        run:Release()
      end
    end)

    it("raises motes in the beam, each in and out over its Life", function()
      local run = beacon:Begin(panelOn(), "Open")
      assert.are.equal(8, #run.motes)
      for _, m in ipairs(run.motes) do
        assert.is_true(math.abs(m.x - CX) <= 50 and m.y >= B and m.y <= T and m.born >= 0.1 and m.born <= 0.5)
      end
      local m = run.motes[1]
      run:Unfold(m.born - 0.001)
      assert.is_false(m.texture:IsShown())
      run:Unfold(m.born + 0.2)
      local x, y = middle(m.texture)
      assert.is_true(near(x, m.x) and near(y, m.y + 100 * 0.2), "Rise a second")
      assert.is_true(near(alpha(m.texture), 1), "at its strongest half way")
      run:Unfold(m.born + 0.4)
      assert.is_false(m.texture:IsShown())
      run:Release()
    end)

    it("mirrors everything about the body's middle on a panel on the left of the screen", function()
      for _, at in ipairs({ 0.1, 0.3, 0.45, 0.6 }) do
        seeded()
        local a = beacon:Begin(panelOn("RIGHT"), "Open")
        seeded()
        local b = beacon:Begin(panelOn("LEFT"), "Open")
        a:Unfold(at)
        b:Unfold(at)
        assert.are.same(shapes(a), shapes(b, true))
        a:Release()
        b:Release()
      end
    end)

    it("turns every quad the right way round", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = beacon:Begin(panelOn(side), "Open")
        for _, at in ipairs({ 0.1, 0.3, 0.45, 0.6 }) do
          run:Unfold(at)
          for _, t in ipairs(run.taken) do
            if t:IsShown() then assert.is_true(rightWayRound(t), side .. " " .. at) end
          end
        end
        run:Release()
      end
    end)

    it("is drawn at the panel's scale", function()
      local run = beacon:Begin(panelOn("RIGHT", 0.5), "Open")
      run:Unfold(0.2)
      local l, r, b, t = box(run.beam)
      assert.is_true(near(r - l, 50) and near(t, 1000) and near(b, 600))
      run:Unfold(0.6)
      local p = run.plates[1]
      l, r, b, t = box(p.texture)
      assert.is_true(near(r - l, 200) and near(t - b, 50))
      run:Release()
    end)

    it("lingers until its last part is gone, then gives everything back", function()
      local run = beacon:Begin(panelOn(), "Open")
      run:Unfold(0.85)
      run:Linger()
      step(0.09)
      assert.is_true(beacon.living[run] == true)
      step(0.02)
      assert.is_nil(beacon.living[run])
    end)

    it("keeps its theme: a theme going under it is no error", function()
      local run = beacon:Begin(panelOn(), "Open")
      UseNextTheme()
      run:Unfold(0.3)
      run:Linger(0.85)
      for _ = 1, 20 do step(0.01) end
      run:Release()
    end)
  end)

  describe("taken up a pillar of light", function()
    it("fades the panel over Vanish, gone at Hide", function()
      local run = beacon:Begin(panelOn(), "Close")
      assert.is_true(near(run:Raise(0.2), 1 - smoothstep(0.12, 0.28, 0.2)))
      assert.are.equal(0, run:Raise(0.3))
      run:Release()
    end)

    it("turns the body to slices of its art over In, tiling it exactly", function()
      local run = beacon:Begin(panelOn(), "Close")
      assert.are.equal(8, #run.slices)
      run:Raise(0.04)
      for _, sl in ipairs(run.slices) do assert.is_false(sl.texture:IsShown()) end
      run:Raise(0.1)
      assert.is_true(near(alpha(run.slices[1].texture), smoothstep(0.05, 0.12, 0.1)))
      run:Raise(0.12)
      local total = 0
      for i, sl in ipairs(run.slices) do
        local l, r, b, t = box(sl.texture)
        assert.is_true(near(l, L) and near(r, 1400) and near(b, B + (i - 1) * 75) and near(t, B + i * 75), i)
        total = total + (r - l) * (t - b)
      end
      assert.is_true(near(total, 400 * 600, 1e-3))
      run:Release()
    end)

    it("takes the slices up from the bottom first, rising faster and faster, squeezed thin and stretched tall", function()
      local run = beacon:Begin(panelOn(), "Close")
      for i, sl in ipairs(run.slices) do
        assert.is_true(near(sl.start, 0.15 + 0.3 * (75 * i - 37.5) / 600), i)
        if i > 1 then assert.is_true(sl.start > run.slices[i - 1].start, "the lower the sooner") end
      end
      local sl = run.slices[1]
      run:Raise(sl.start + 0.55 * 0.5)
      -- e = 0.25: up 200 * 0.25, 1 - 0.9 * 0.25 of its width, 1 + 1.5 * 0.25 of its height.
      local l, r, b, t = box(sl.texture)
      local x, y = middle(sl.texture)
      assert.is_true(near(x, CX) and near(y, B + 37.5 + 50), string.format("%g %g", x, y))
      assert.is_true(near(r - l, 400 * (1 - 0.9 * 0.25)) and near(t - b, 75 * (1 + 1.5 * 0.25)))
      local cr, cg, cb = sl.texture:GetVertexColor()
      assert.is_true(near(cr, 1) and near(cg, 1 - 0.2 * 0.25) and near(cb, 1 - 0.7 * 0.25), "turning gold")
      assert.is_true(near(alpha(sl.texture), 1))
      run:Raise(sl.start + 0.55 * 0.8)
      assert.is_true(near(alpha(sl.texture), 1 - smoothstep(0.6, 1, 0.8)), "fading as it goes up")
      run:Raise(sl.start + 0.55)
      assert.is_false(sl.texture:IsShown())
      run:Release()
    end)

    it("keeps the slices' art unflipped on either side", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = beacon:Begin(panelOn(side), "Close")
        run:Raise(0.12)
        for _, sl in ipairs(run.slices) do
          local c = corners(sl.texture)
          local uv = { sl.texture:GetTexCoord() }
          for i = 1, 4 do
            assert.is_true(near(uv[2 * i - 1], (c[i][1] - L) / 200) and near(uv[2 * i], (T - c[i][2]) / 200), side)
          end
        end
        run:Release()
      end
    end)

    it("raises a pillar of light from the body's bottom to Above its top, narrowing to nothing", function()
      local run = beacon:Begin(panelOn(), "Close")
      run:Raise(0.5)
      local l, r, b, t = box(run.pillar)
      assert.is_true(near(l, 1140) and near(r, 1260) and near(b, B) and near(t, 1100))
      assert.is_true(near(alpha(run.pillar), 1))
      run:Raise(1.1)
      l, r = box(run.pillar)
      assert.is_true(near(r - l, 120 * (1 - smoothstep(1.0, 1.2, 1.1))))
      assert.is_true(near(alpha(run.pillar), 1 - smoothstep(1.0, 1.25, 1.1)))
      run:Raise(1.2)
      assert.is_false(run.pillar:IsShown())
      run:Release()
    end)

    it("turns a sigil at the body's middle at Spin, in and out with its light", function()
      local run = beacon:Begin(panelOn(), "Close")
      run:Raise(0.5)
      local c = corners(run.sigil)
      local side = math.sqrt((c[3][1] - c[1][1]) ^ 2 + (c[3][2] - c[1][2]) ^ 2)
      assert.is_true(near(side, 300))
      assert.is_true(near(math.atan2(c[3][2] - c[1][2], c[3][1] - c[1][1]), math.rad(60) * 0.5))
      local x, y = middle(run.sigil)
      assert.is_true(near(x, CX) and near(y, CY))
      run:Raise(1.0)
      assert.is_true(near(alpha(run.sigil), 1 - smoothstep(0.9, 1.15, 1.0)))
      run:Raise(1.15)
      assert.is_false(run.sigil:IsShown())
      run:Release()
    end)

    it("raises motes in the pillar", function()
      local run = beacon:Begin(panelOn(), "Close")
      assert.are.equal(10, #run.motes)
      for _, m in ipairs(run.motes) do
        assert.is_true(math.abs(m.x - CX) <= 60 and m.y >= B and m.y <= T)
      end
      local m = run.motes[1]
      run:Raise(m.born + 0.1)
      local _, y = middle(m.texture)
      assert.is_true(near(y, m.y + 150 * 0.1))
      run:Release()
    end)

    it("flashes at the body's top as the pillar goes, Size across, over Time", function()
      local run = beacon:Begin(panelOn(), "Close")
      run:Raise(1.09)
      assert.is_false(run.flash:IsShown())
      run:Raise(1.1 + 0.3 * 0.15)
      local l, r = box(run.flash)
      local x, y = middle(run.flash)
      assert.is_true(near(r - l, 260) and near(x, CX) and near(y, T))
      assert.is_true(near(alpha(run.flash), 1))
      run:Raise(1.4)
      assert.is_false(run.flash:IsShown())
      run:Release()
    end)

    it("takes up a panel closed part shown at the strength it had", function()
      local panel = panelOn()
      panel.frame = { GetAlpha = function() return 0.3 end }
      local run = beacon:Begin(panel, "Close")
      run:Raise(0.13)
      assert.is_true(near(alpha(run.slices[1].texture), 0.3))
      run:Raise(0.5)
      assert.is_true(near(alpha(run.pillar), 0.3) and near(alpha(run.sigil), 0.3))
      local m = run.motes[1]
      run:Raise(m.born + 0.2)
      assert.is_true(near(alpha(m.texture), 0.3))
      run:Raise(1.1 + 0.3 * 0.15)
      assert.is_true(near(alpha(run.flash), 0.3))
      run:Release()
    end)

    it("mirrors on a panel on the left of the screen", function()
      for _, at in ipairs({ 0.1, 0.4, 0.8, 1.15 }) do
        seeded()
        local a = beacon:Begin(panelOn("RIGHT"), "Close")
        seeded()
        local b = beacon:Begin(panelOn("LEFT"), "Close")
        a:Raise(at)
        b:Raise(at)
        assert.are.same(shapes(a), shapes(b, true))
        a:Release()
        b:Release()
      end
    end)

    it("turns every quad the right way round", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = beacon:Begin(panelOn(side), "Close")
        for _, at in ipairs({ 0.1, 0.5, 0.9, 1.15 }) do
          run:Raise(at)
          for _, t in ipairs(run.taken) do
            if t:IsShown() then assert.is_true(rightWayRound(t), side .. " " .. at) end
          end
        end
        run:Release()
      end
    end)

    it("is drawn at the panel's scale", function()
      local run = beacon:Begin(panelOn("RIGHT", 0.5), "Close")
      run:Raise(0.5)
      local l, r, b, t = box(run.pillar)
      assert.is_true(near(r - l, 60) and near(b, 600) and near(t, 1000))
      local total = 0
      run:Raise(0.12)
      for _, sl in ipairs(run.slices) do
        local sl_l, sl_r, sl_b, sl_t = box(sl.texture)
        total = total + (sl_r - sl_l) * (sl_t - sl_b)
      end
      assert.is_true(near(total, 200 * 300, 1e-3))
      run:Release()
    end)

    it("lingers until the flash has died, then gives everything back", function()
      local run = beacon:Begin(panelOn(), "Close")
      run:Raise(0.3)
      run:Linger()
      for _ = 1, 105 do step(0.01) end
      assert.is_true(beacon.living[run] == true)
      for _ = 1, 10 do step(0.01) end
      assert.is_nil(beacon.living[run])
    end)
  end)

  describe("the bug review", function()
    local SMALL = { 1000, 900, 300, 218 }

    local function small(side)
      return { side = side or "RIGHT", BodyRect = function() return 1000, 900, 300, 218, 1 end }
    end

    local function side(t)
      local c = corners(t)
      return math.sqrt((c[3][1] - c[1][1]) ^ 2 + (c[3][2] - c[1][2]) ^ 2)
    end

    it("draws nothing past a small bag's sides or below it, only its light and what rises into it above (review 2, 3)",
      function()
        local l0, r0, b0, t0 = SMALL[1], SMALL[1] + SMALL[4], SMALL[2] - SMALL[3], SMALL[2]
        local s = copy(BEACON)
        s.Open.Ring.Size = { 50, 900 }
        s.Close.Sigil.Size = 900
        s.Close.Flash.Size = 900
        s.Open.Beam.Width = 900
        s.Close.Pillar.Width = 900
        theme(s)
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = beacon:Begin(small(), phase)
          local above = { [run.beam or 0] = true, [run.pillar or 0] = true, [run.flash or 0] = true }
          for _, sl in ipairs(run.slices) do above[sl.texture] = true end
          for at = 0.02, 1.4, 0.02 do
            run:Draw(at)
            for _, tex in ipairs(run.taken) do
              if tex:IsShown() then
                local x, y = middle(tex)
                if tex == run.ring or tex == run.sigil then
                  -- Round art in a square: inside if the square's side fits the body.
                  assert.is_true(side(tex) <= 218 + 1e-6 and near(x, 1109) and near(y, 750), phase .. " ring " .. at)
                else
                  local l, r, b, t = box(tex)
                  local what = string.format("%s %.2f %.1f %.1f %.1f %.1f", phase, at, l, r, b, t)
                  assert.is_true(l >= l0 - 1e-6 and r <= r0 + 1e-6 and b >= b0 - 1e-6, what)
                  if not above[tex] then assert.is_true(t <= t0 + 1e-6, what) end
                end
              end
            end
          end
          run:Release()
        end
      end)

    it("keeps each mote's light inside the beam or pillar it rises in, inside the body (review 4)", function()
      local s = copy(BEACON)
      s.Open.Beam.Width = 2000
      s.Open.Motes.Rise = 400
      theme(s)
      local run = beacon:Begin(panelOn(), "Open")
      for _, m in ipairs(run.motes) do
        run:Unfold(m.born + 0.399)
        local l, r, b, t = box(m.texture)
        assert.is_true(l >= L - 1e-6 and r <= 1400 + 1e-6 and b >= B - 1e-6 and t <= T + 1e-6,
          string.format("%.1f %.1f %.1f %.1f", l, r, b, t))
      end
      run:Release()
    end)

    it("needs each mote gone by the end of the light it rises in (review 4)", function()
      local s = copy(BEACON)
      s.Open.Motes.Born = { 0.1, 0.6 }
      s.Close.Motes.Born = { 0.1, 0.9 }
      local problems = beacon:Check(s)
      assert.is_true(has(problems, "Panel.Beacon.Open.Motes.Born: gone, with its Life, by the beam's light's end"))
      assert.is_true(has(problems, "Panel.Beacon.Close.Motes.Born: gone, with its Life, by the pillar's light's end"))
    end)

    it("counts the motes in when the last part goes out", function()
      local s = copy(BEACON)
      s.Open.Motes.Born = { 0.1, 0.8 }
      theme(s)
      assert.is_true(near(beacon:ClearTime("Open"), 1.2), beacon:ClearTime("Open"))
    end)

    it("needs the plates' stagger shorter than Forge, not equal to it", function()
      local s = copy(BEACON)
      s.Open.Plates.Stagger = 0.4
      assert.is_true(has(beacon:Check(s), "Panel.Beacon.Open.Plates.Stagger: shorter than Forge"))
    end)

    it("fades the heat with the plates", function()
      local s = copy(BEACON)
      s.Open.Plates.Heat.Cool = 0.4
      theme(s)
      local run = beacon:Begin(panelOn(), "Open")
      local p = run.plates[6]
      local landed = p.start + 0.28
      run:Unfold(0.9)
      assert.is_true(near(alpha(p.heat), (1 - smoothstep(landed, landed + 0.4, 0.9)) * (1 - smoothstep(0.85, 0.95, 0.9))))
      run:Release()
    end)

    it("draws the motes' rise, the ring and the plates' and slices' art at the panel's scale", function()
      local run = beacon:Begin(panelOn("RIGHT", 0.5), "Open")
      local m = run.motes[1]
      run:Unfold(m.born + 0.2)
      local _, y = middle(m.texture)
      assert.is_true(near(y, m.y + 100 * 0.5 * 0.2), "rising at the panel's scale")
      run:Unfold(0.4)
      assert.is_true(near(side(run.ring), (50 + 350 * (1 - 0.5 ^ 3)) * 0.5), "the ring at the panel's scale")
      run:Unfold(0.6)
      for _, p in ipairs(run.plates) do
        local c, uv = corners(p.texture), { p.texture:GetTexCoord() }
        for i = 1, 4 do
          assert.is_true(near(uv[2 * i - 1], (c[i][1] - L) / 100) and near(uv[2 * i], (T - c[i][2]) / 100), "plates")
        end
      end
      run:Release()
      run = beacon:Begin(panelOn("RIGHT", 0.5), "Close")
      run:Raise(0.12)
      for _, sl in ipairs(run.slices) do
        local c, uv = corners(sl.texture), { sl.texture:GetTexCoord() }
        for i = 1, 4 do
          assert.is_true(near(uv[2 * i - 1], (c[i][1] - L) / 100) and near(uv[2 * i], (T - c[i][2]) / 100), "slices")
        end
      end
      run:Release()
    end)
  end)

  describe("runs", function()
    it("gives every texture back to the pool on Release, once", function()
      local run = beacon:Begin(panelOn(), "Close")
      local n = #run.taken
      local before = #beacon.pool
      run:Raise(0.6)
      run:Release()
      assert.are.equal(before + n, #beacon.pool)
      run:Release()
      assert.are.equal(before + n, #beacon.pool)
    end)

    it("gives back what it took when its Begin fails part way", function()
      local s = copy(BEACON)
      s.Close.Flash.Color = "NoSuchColor"
      theme(s)
      local function out()
        local pooled, n = {}, 0
        for _, t in ipairs(beacon.pool) do pooled[t] = true end
        for _, r in ipairs({ beacon:Layer():GetRegions() }) do
          if not pooled[r] then n = n + 1 end
        end
        return n
      end
      local before = out()
      assert.is_false(pcall(beacon.Begin, beacon, panelOn(), "Close"))
      assert.are.equal(before, out())
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = beacon:Begin(panel, "Close")
      run:Linger(0.3)
      local other = beacon:Begin(panelOn(), "Close")
      other:Linger(0.3)
      beacon:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(beacon.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      beacon.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = beacon:Begin(panelOn(), "Close")
      local good = beacon:Begin(panelOn(), "Close")
      bad:Linger(0.3)
      good:Linger(0.3)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(beacon.living[good] == true)
      beacon.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = beacon:Begin(panelOn(), "Close")
      run:Linger(0.3)
      beacon:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)

  -- The bank: a full bag docked at the screen's left edge has its fill (panel.fill, which BetterBags tiles with
  -- Panel.Fill) reaching past the body's edge (BetterBags next/panel.lua panelProto:FillRect), and the client tiles the
  -- fill's art from the fill's own top left: what carries the body's art tiles from there too, or it jumps at the
  -- handover. Without a FillRect (or one that says nil) it tiles from the body's corner.
  describe("on the bank", function()
    it("tiles the plates and slices from where the panel's own fill starts (its FillRect: past a docked body's edge), "
      .. "else from the body's corner", function()
      for _, side in ipairs({ "LEFT", "RIGHT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          for _, rect in ipairs({ "fill", "none", "nil" }) do
            local panel = panelOn(side)
            local fl, ft = side == "LEFT" and L - 37 or L - 3, T - 5
            if rect == "fill" then
              panel.FillRect = function() return fl, ft, 400 + 40, 600 end
            else
              fl, ft = L, T
              if rect == "nil" then
                panel.FillRect = function() return nil end
              end
            end
            local run = beacon:Begin(panel, phase)
            local function body()
              local out = {}
              if phase == "Open" then
                run:Unfold(0.6)
                for _, p in ipairs(run.plates) do table.insert(out, p.texture) end
              else
                run:Raise(0.12)
                for _, sl in ipairs(run.slices) do table.insert(out, sl.texture) end
              end
              return out
            end
            local seen = 0
            for _, t in ipairs(body()) do
              if t:IsShown() then
                seen = seen + 1
                local c, uv = corners(t), { t:GetTexCoord() }
                for k = 1, 4 do
                  local what = side .. " " .. phase .. " " .. rect .. " corner " .. k
                  assert.is_true(near(uv[2 * k - 1], (c[k][1] - fl) / 200, 1e-6), what .. " across")
                  assert.is_true(near(uv[2 * k], (ft - c[k][2]) / 200, 1e-6), what .. " down")
                end
              end
            end
            assert.is_true(seen > 0, side .. " " .. phase .. " " .. rect .. ": something drawn")
            run:Release()
          end
        end
      end
    end)
  end)
end)
