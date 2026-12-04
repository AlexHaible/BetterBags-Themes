-- forge_spec.lua -- ns.Forge (themes/next/Forge.lua): a Next theme's panel hammered out of molten metal as it opens and
-- quenched and shut like a vault as it closes (Panel.Forge; the Races - Dwarf theme; asked: "maybe open is the window
-- being hammered out of glowing molten metal on an anvil, and close is it getting quenched in a burst of steam and
-- clanking shut like a vault door?"). A run is one panel's forging or quench on the forge layer, over every panel: pooled
-- quads whose corners are moved where they go (SetVertexOffset). Opening, a molten plate glows where the body will be, a
-- hammer swings in from the inner side and strikes it at each blow (a flash, a shockwave, sparks, the plate shaking and
-- spreading toward the body's size), then it cools from white-hot to dark iron as the panel shows under it. Closing, the
-- body flushes with heat and steam bursts up over it as the panel fades and hides (the panel's part), then, alone on the
-- layer, the vault's two leaves slide in and clank shut, bolts slide across, the wheel spins and locks, and it fades.
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Forge.lua"))("BetterBags-Themes", ns)
local forge = ns.Forge

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

local SPARKS = { Texture = "Spark", Colors = { "Molten", "WhiteHot" }, Count = 6, Speed = { 100, 200 },
  Life = { 0.3, 0.5 }, Length = 0.05, Width = 4, Gravity = 400, Angle = 90, Spread = 60 }

local FORGE = {
  Open = {
    Reveal = { 0.62, 0.92 },
    Blows = { 0.12, 0.37, 0.62 },
    Plate = { Texture = "Plate", Start = { 0.3, 0.1 }, Shapes = { { 0.6, 0.4 }, { 0.85, 0.75 }, { 1, 1 } },
      Spread = 0.08, In = 0.06, Away = { 0.7, 0.95 }, Heat = { "WhiteHot", "Molten", "Ember", "Iron" },
      Cool = { 0.5, 1.0 } },
    Glow = { Texture = "Glow", Alpha = 0.8, Spread = 40 },
    Hammer = { Texture = "Hammer", Length = 260, Width = 64, Head = 44, Raise = 70, Fall = 0.09, In = 0.08,
      Away = { 0.66, 0.86 } },
    Strike = {
      Shake = 4, Decay = 0.12, Rate = 30,
      Flash = { Texture = "Glow", Color = "WhiteHot", Size = 120, Time = 0.18 },
      Ring = { Texture = "Ring", Color = "Molten", From = 20, To = 200, Time = 0.25 },
      Sparks = copy(SPARKS),
    },
  },
  Close = {
    Hide = 0.32,
    Vanish = { 0.05, 0.3 },
    Fade = { 0.85, 1.1 },
    Quench = { Texture = "Glow", Color = "Molten", Alpha = 0.6, Time = { 0, 0.2 } },
    Steam = { Texture = "Steam", Color = "White", Alpha = 0.7, Count = 12, Burst = { 0.02, 0.25 }, Size = { 60, 120 },
      Growth = 2, Rise = { 60, 120 }, Drift = 30, Life = { 0.5, 0.9 } },
    Doors = { Shut = { 0.1, 0.32 }, Margin = 0, Tile = 300, Left = { Texture = "DoorLeft" },
      Right = { Texture = "DoorRight" } },
    Clank = { Shake = 3, Decay = 0.15, Rate = 25, Sparks = copy(SPARKS),
      Glint = { Texture = "Glow", Color = "WhiteHot", Size = 50, Time = 0.2 } },
    Bolts = { Texture = "Bolt", At = { 0.2, 0.8 }, Length = 80, Thickness = 16, Start = 0.04, Slide = 0.08,
      Stagger = 0.06 },
    Wheel = { Texture = "Wheel", Size = 120, Spin = { 0.5, 0.8 }, Turn = 180 },
    Lock = { Texture = "Runes", Color = "Molten", Size = 160, At = 0.8, Time = 0.3 },
  },
}

-- When a Spec forge's open has gone out (the last blow's sparks, 0.62 + 0.5; the plate gone at 0.95; the hammer at
-- 0.86), and its close (the last puff, 0.25 + 0.9).
local OPEN_CLEAR, CLOSE_CLEAR = 1.12, 1.15

local function near(a, b, eps)
  return math.abs(a - b) <= (eps or 1e-6)
end

local function smoothstep(e0, e1, x)
  local t = math.max(0, math.min(1, (x - e0) / (e1 - e0)))
  return t * t * (3 - 2 * t)
end

-- A texture's corners on the layer, from where its offsets moved a unit square at its bottom left: y up. UL, LL, UR, LR.
local function corners(t)
  local ulx, uly = t:GetVertexOffset(1)
  local llx, lly = t:GetVertexOffset(2)
  local urx, ury = t:GetVertexOffset(3)
  local lrx, lry = t:GetVertexOffset(4)
  return { { ulx, uly + 1 }, { llx, lly }, { urx + 1, ury + 1 }, { lrx + 1, lry } }
end

-- Its extent: left, right, bottom, top.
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

local function alpha(t)
  return (select(4, t:GetVertexColor()))
end

local function color(t)
  local r, g, b = t:GetVertexColor()
  return { r, g, b }
end

-- The texture coordinates each corner has: UL, LL, UR, LR, each { u, v }.
local function uvs(t)
  local c = { t:GetTexCoord() }
  return { { c[1], c[2] }, { c[3], c[4] }, { c[5], c[6] }, { c[7], c[8] } }
end

-- Where across a quad's art's two ends are: its left end (u 0) and its right end (u 1), each its corners' middle.
local function ends(t)
  local c, uv = corners(t), uvs(t)
  local sums = { [0] = 0, [1] = 0 }
  for i = 1, 4 do
    sums[uv[i][1] < 0.5 and 0 or 1] = sums[uv[i][1] < 0.5 and 0 or 1] + c[i][1] / 2
  end
  return sums[0], sums[1]
end

-- Turned the right way round: the client may cull a reversed quad.
local function rightWayRound(t)
  local c = corners(t)
  local ax, ay = c[2][1] - c[1][1], c[2][2] - c[1][2]
  local bx, by = c[3][1] - c[1][1], c[3][2] - c[1][2]
  return ax * by - ay * bx >= -1e-6
end

-- The angle (degrees, up from level) of a quad's top edge, from its upper left to its upper right corner.
local function angleOf(t)
  local c = corners(t)
  return math.deg(math.atan2(c[3][2] - c[1][2], c[3][1] - c[1][1]))
end

describe("ns.Forge", function()
  local savedRandom

  local PALETTE = { WhiteHot = { 1, 0.95, 0.8, 1 }, Molten = { 1, 0.5, 0.1, 1 }, Ember = { 0.6, 0.15, 0.05, 1 },
    Iron = { 0.2, 0.1, 0.08, 1 } }

  local function theme(spec)
    UseNextTheme({
      Palette = PALETTE,
      Textures = { Plate = "plate.png", Glow = "glow.png", Hammer = "hammer.png", Ring = "ring.png", Spark = "spark.png",
        Steam = "steam.png", DoorLeft = "door_left.png", DoorRight = "door_right.png", Bolt = "bolt.png",
        Wheel = "wheel.png", Runes = "runes.png" },
      Panel = { Forge = spec },
    })
  end

  -- What the forge reads of a panel: its body's rect on the screen (left 1000, top 900, 400 x 600, so down to 300; its
  -- middle at 1200, 600), at a scale, and the side of the screen it belongs to.
  local function panelOn(side, scale)
    local s = scale or 1
    return {
      side = side or "RIGHT",
      BodyRect = function() return 1000, 900, 600 * s, 400 * s, s end,
    }
  end

  local function driver()
    return forge:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  -- Every texture a run holds.
  local function textures(run)
    return run.taken
  end

  before_each(function()
    savedRandom = forge.Random
    local seed = 11
    forge.Random = function()
      seed = (seed * 16807) % 2147483647
      return seed / 2147483647
    end
    forge:Init()
    theme(copy(FORGE))
  end)

  after_each(function()
    forge:Init()
    forge.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Forge.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Forge)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive, once", function()
      local other = {}
      assert(loadfile(THEMES .. "themes/next/Forge.lua"))("BetterBags-Themes", other)
      assert.are.same({ other.Forge }, other.PanelEngines)
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Forge.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Forge }, with.PanelEngines)
    end)
  end)

  describe("Check", function()
    local function has(problems, text)
      for _, p in ipairs(problems) do
        if p:find(text, 1, true) then return true end
      end
      return false, table.concat(problems, "; ")
    end

    it("finds nothing wrong with a whole forge", function()
      assert.are.same({}, forge:Check(copy(FORGE)))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(FORGE)
      s.Open.Time = 1
      s.Open.Hammer.Colour = "Gold"
      s.Close.Clank.Sparks.Size = 3
      s.Close.Wheel = true
      local problems = forge:Check(s)
      assert.is_true(has(problems, "Panel.Forge.Open.Time: no such part"))
      assert.is_true(has(problems, "Panel.Forge.Open.Hammer.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Forge.Close.Clank.Sparks.Size: no such part"))
      assert.is_true(has(problems, "Panel.Forge.Close.Wheel: a table"))
    end)

    it("needs a Reveal inside the bank's second, blows, and a Hide", function()
      local s = copy(FORGE)
      s.Open.Reveal = { 0.5, 1.2 }
      s.Open.Blows = nil
      s.Close.Hide = nil
      local problems = forge:Check(s)
      assert.is_true(has(problems, "Panel.Forge.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Forge.Open.Blows: times, each later than the one before"))
      assert.is_true(has(problems, "Panel.Forge.Close.Hide: more than nothing"))
    end)

    it("needs blows in order, and a shape for each", function()
      local s = copy(FORGE)
      s.Open.Blows = { 0.3, 0.2 }
      s.Open.Plate.Shapes = { { 0.5, 0.5 } }
      local problems = forge:Check(s)
      assert.is_true(has(problems, "Panel.Forge.Open.Blows: times, each later than the one before"))
      assert.is_true(has(problems, "Panel.Forge.Open.Plate.Shapes: one shape for each blow"))
    end)

    it("needs a hammer that falls in the time before each blow", function()
      local s = copy(FORGE)
      s.Open.Hammer.Fall = 0.3
      assert.is_true(has(forge:Check(s), "Panel.Forge.Open.Hammer.Fall: shorter than the time before each blow"))
      s.Open.Hammer.Fall = 0
      assert.is_true(has(forge:Check(s), "Panel.Forge.Open.Hammer.Fall: more than nothing"))
    end)

    it("needs every window, range, list and time a run reads", function()
      local s = copy(FORGE)
      s.Open.Plate.Cool = { 1, 0.5 }
      s.Open.Plate.Heat = {}
      s.Open.Strike.Sparks.Speed = { 200, 100 }
      s.Open.Strike.Flash.Time = 0
      s.Close.Steam.Life = nil
      s.Close.Doors.Shut = { 0.3, 0.3 }
      s.Close.Wheel.Spin = 5
      s.Close.Bolts.At = { "top" }
      s.Close.Lock.Time = -1
      s.Open.Plate.Start = { 0.5 }
      local problems = forge:Check(s)
      assert.is_true(has(problems, "Panel.Forge.Open.Plate.Cool: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Forge.Open.Plate.Heat: palette names"))
      assert.is_true(has(problems, "Panel.Forge.Open.Strike.Sparks.Speed: two numbers, the first no later"))
      assert.is_true(has(problems, "Panel.Forge.Open.Strike.Flash.Time: more than nothing"))
      assert.is_true(has(problems, "Panel.Forge.Close.Steam.Life: two numbers, the first no later"))
      assert.is_true(has(problems, "Panel.Forge.Close.Doors.Shut: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Forge.Close.Wheel.Spin: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Forge.Close.Bolts.At: numbers"))
      assert.is_true(has(problems, "Panel.Forge.Close.Lock.Time: more than nothing"))
      assert.is_true(has(problems, "Panel.Forge.Open.Plate.Start: two numbers"))
    end)

    -- The bug review's findings R1, R2 and its trace: data Check took that the engine drew wrongly.
    it("needs doors for a wheel or bolts, a vault shut by Hide, and a way out for the plate and hammer", function()
      local s = copy(FORGE)
      s.Close.Doors = nil
      local problems = forge:Check(s)
      assert.is_true(has(problems, "Panel.Forge.Close.Wheel: needs Doors"))
      assert.is_true(has(problems, "Panel.Forge.Close.Bolts: needs Doors"))
      s = copy(FORGE)
      s.Close.Doors.Shut = { 0.1, 0.4 }
      assert.is_true(has(forge:Check(s), "Panel.Forge.Close.Doors.Shut: ends by Hide"))
      s = copy(FORGE)
      s.Open.Plate.Away = nil
      s.Open.Hammer.Away = nil
      problems = forge:Check(s)
      assert.is_true(has(problems, "Panel.Forge.Open.Plate.Away: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Forge.Open.Hammer.Away: two numbers, the first earlier"))
    end)

    it("takes a forge with only the parts it has", function()
      assert.are.same({}, forge:Check({ Open = { Reveal = { 0.2, 0.5 }, Blows = { 0.1 } }, Close = { Hide = 0.3 } }))
    end)

    it("finds nothing wrong with the forge of any theme the addon ships", function()
      local sonataNext = FreshNextThemes()
      local loader = dofile("tools/next_theme_check/themes.lua")
      local keys = loader.Load()
      local checked = {}
      for _, key in ipairs(keys) do
        local resolved = sonataNext:Resolve(key)
        local F = resolved.Panel and resolved.Panel.Forge
        if F ~= nil then
          table.insert(checked, key)
          assert.are.same({}, forge:Check(F), key)
          -- Its lists of palette names, which BetterBags' Check does not walk (it reads Color keys).
          local names = {}
          for _, n in ipairs(F.Open and F.Open.Plate and F.Open.Plate.Heat or {}) do table.insert(names, n) end
          for _, part in ipairs({ F.Open and F.Open.Strike, F.Close and F.Close.Clank }) do
            for _, n in ipairs(part and part.Sparks and part.Sparks.Colors or {}) do table.insert(names, n) end
          end
          for _, n in ipairs(names) do
            assert.is_not_nil(resolved.Palette[n], key .. " names no color " .. n)
          end
        end
      end
      print("themes with a forge: " .. (#checked > 0 and table.concat(checked, ", ") or "none yet"))
      FreshNextThemes()
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(forge:Spec())
      assert.is_false(forge:Opens())
      assert.is_false(forge:Closes())
    end)

    it("opens with an Open, closes with a Close", function()
      local s = copy(FORGE)
      s.Open = nil
      theme(s)
      assert.is_false(forge:Opens())
      assert.is_true(forge:Closes())
      s = copy(FORGE)
      s.Close = nil
      theme(s)
      assert.is_true(forge:Opens())
      assert.is_false(forge:Closes())
    end)

    it("shows the panel at the end of its Reveal, inside the bank's second; hides it at Hide", function()
      assert.are.equal(0.92, forge:OpenLock())
      assert.are.equal(0.92, forge:OpenTime())
      assert.are.equal(0.32, forge:CloseTime())
      assert.is_true(forge:OpenTime() <= forge.BUDGET)
    end)

    it("knows when each phase's last part has gone out", function()
      assert.is_true(near(forge:ClearTime("Open"), OPEN_CLEAR), forge:ClearTime("Open"))
      assert.is_true(near(forge:ClearTime("Close"), CLOSE_CLEAR), forge:ClearTime("Close"))
      local s = copy(FORGE)
      s.Open.Strike = nil
      s.Close.Steam = nil
      theme(s)
      assert.is_true(near(forge:ClearTime("Open"), 0.95), "the plate gone")
      assert.is_true(near(forge:ClearTime("Close"), 1.1), "the vault faded")
    end)

    it("lists in its key tables every key the test forge gives", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      local O, C = FORGE.Open, FORGE.Close
      each(FORGE, forge.KEYS, "Forge")
      each(O, forge.OPEN_KEYS, "Open")
      each(O.Plate, forge.PLATE_KEYS, "Plate")
      each(O.Glow, forge.GLOW_KEYS, "Glow")
      each(O.Hammer, forge.HAMMER_KEYS, "Hammer")
      each(O.Strike, forge.STRIKE_KEYS, "Strike")
      each(O.Strike.Flash, forge.FLASH_KEYS, "Flash")
      each(O.Strike.Ring, forge.RING_KEYS, "Ring")
      each(O.Strike.Sparks, forge.SPARKS_KEYS, "Sparks")
      each(C, forge.CLOSE_KEYS, "Close")
      each(C.Quench, forge.QUENCH_KEYS, "Quench")
      each(C.Steam, forge.STEAM_KEYS, "Steam")
      each(C.Doors, forge.DOORS_KEYS, "Doors")
      each(C.Doors.Left, forge.LEAF_KEYS, "Left")
      each(C.Clank, forge.CLANK_KEYS, "Clank")
      each(C.Clank.Glint, forge.FLASH_KEYS, "Glint")
      each(C.Bolts, forge.BOLTS_KEYS, "Bolts")
      each(C.Wheel, forge.WHEEL_KEYS, "Wheel")
      each(C.Lock, forge.LOCK_KEYS, "Lock")
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels and the other engines' layers, taking no mouse", function()
      local layer = forge:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(25, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
      assert.are.equal(layer, forge:Layer())
      assert.is_not_nil(layer.driver)
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = forge:Begin(panelOn(), phase)
        assert.is_true(#textures(run) > 0)
        for _, t in ipairs(textures(run)) do
          assert.are.equal(forge:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("forging", function()
    it("shows the panel over its Reveal, none before", function()
      local run = forge:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.3))
      assert.is_true(near(run:Unfold(0.77), smoothstep(0.62, 0.92, 0.77)))
      assert.are.equal(1, run:Unfold(0.92))
      run:Release()
    end)

    it("starts as a small molten plate in the body's middle, fading in", function()
      local run = forge:Begin(panelOn(), "Open")
      run:Unfold(0.03)
      local l, r, b, t = box(run.plate)
      assert.is_true(near(r - l, 0.3 * 400) and near(t - b, 0.1 * 600))
      local x, y = middle(run.plate)
      assert.is_true(near(x, 1200) and near(y, 600))
      assert.is_true(near(alpha(run.plate), 0.5), "half way through its In")
      run:Unfold(0.1)
      assert.is_true(near(alpha(run.plate), 1))
      run:Release()
    end)

    it("spreads to each blow's shape once struck, passing it a little first", function()
      local run = forge:Begin(panelOn(), "Open")
      run:Unfold(0.12 + 0.08 + 0.01)
      local l, r, b, t = box(run.plate)
      assert.is_true(near(r - l, 0.6 * 400, 1e-3) and near(t - b, 0.4 * 600, 1e-3))
      local widest = 0
      for k = 1, 20 do
        run:Unfold(0.12 + 0.08 * k / 20)
        local l2, r2 = box(run.plate)
        widest = math.max(widest, r2 - l2)
      end
      assert.is_true(widest > 0.6 * 400 + 1, "spreads past its shape and back")
      run:Unfold(0.37 + 0.09)
      l, r, b, t = box(run.plate)
      assert.is_true(near(r - l, 0.85 * 400, 1e-3) and near(t - b, 0.75 * 600, 1e-3))
      run:Unfold(0.62 + 0.09)
      l, r, b, t = box(run.plate)
      assert.is_true(near(r - l, 400, 1e-3) and near(t - b, 600, 1e-3), "the body's size at the last blow")
      run:Release()
    end)

    it("cools through its heat colors over Cool, and fades away over Away", function()
      local run = forge:Begin(panelOn(), "Open")
      run:Unfold(0.3)
      assert.are.same({ 1, 0.95, 0.8 }, color(run.plate))
      run:Unfold(0.5 + 0.5 / 3)
      local c = color(run.plate)
      assert.is_true(near(c[1], 1) and near(c[2], 0.5) and near(c[3], 0.1), "Molten a third of the way")
      run:Unfold(0.75)
      c = color(run.plate)
      assert.is_true(near(c[1], 0.8) and near(c[2], 0.325) and near(c[3], 0.075), "between Molten and Ember")
      assert.is_true(near(alpha(run.plate), 1 - smoothstep(0.7, 0.95, 0.75)))
      run:Unfold(0.95)
      assert.is_false(run.plate:IsShown())
      run:Release()
    end)

    it("keeps each heat color's own alpha as it cools (review R4)", function()
      UseNextTheme({
        Palette = { WhiteHot = { 1, 1, 1, 0.5 }, Molten = { 1, 0.5, 0.1, 1 } },
        Textures = { Plate = "plate.png" },
        Panel = { Forge = { Open = { Reveal = { 0.6, 0.9 }, Blows = { 0.1 },
          Plate = { Texture = "Plate", Shapes = { { 1, 1 } }, Spread = 0.1, Away = { 0.9, 1 },
            Heat = { "WhiteHot", "Molten" }, Cool = { 0.5, 0.7 } } } } },
      })
      local run = forge:Begin(panelOn(), "Open")
      run:Unfold(0.3)
      assert.is_true(near(alpha(run.plate), 0.5))
      run:Unfold(0.6)
      assert.is_true(near(alpha(run.plate), 0.75))
      run:Release()
    end)

    it("glows round the plate, Spread past it, in its heat, fading as it cools", function()
      local run = forge:Begin(panelOn(), "Open")
      run:Unfold(0.3)
      local pl, pr, pb, pt = box(run.plate)
      local gl, gr, gb, gt = box(run.glow)
      assert.is_true(near(pl - gl, 40) and near(gr - pr, 40) and near(pt - pb + 80, gt - gb))
      assert.are.same({ 1, 0.95, 0.8 }, color(run.glow))
      assert.is_true(near(alpha(run.glow), 0.8))
      run:Unfold(0.75)
      assert.is_true(alpha(run.glow) < 0.8 * 0.5)
      run:Release()
    end)

    it("swings the hammer in from the inner side, raised by Raise before the first blow", function()
      local run = forge:Begin(panelOn(), "Open")
      run:Unfold(0.01)
      assert.is_true(near(angleOf(run.hammer), 70, 1e-3))
      local grip, head = ends(run.hammer)
      assert.is_true(grip < head, "the grip on the inner side (left on the backpack)")
      run:Release()
    end)

    it("lands the hammer's head on the plate's middle at each blow", function()
      local run = forge:Begin(panelOn(), "Open")
      for _, at in ipairs({ 0.12, 0.37, 0.62 }) do
        run:Unfold(at)
        assert.is_true(near(angleOf(run.hammer), 0, 1e-3), at)
        local c = corners(run.hammer)
        -- Its striking face (the bottom of its head, the lower right corner) on the plate's middle line.
        assert.is_true(near(c[4][2], 600, 1e-3), at)
        assert.is_true(near(c[4][1] - 44 / 2, 1200, 1e-3), "its head centered on the middle")
        assert.is_true(near(c[4][1] - c[2][1], 260, 1e-3), "Length long")
        assert.is_true(near(c[1][2] - c[2][2], 64, 1e-3), "Width thick")
      end
      run:Release()
    end)

    it("falls faster and faster onto each blow, and rises again between them", function()
      local run = forge:Begin(panelOn(), "Open")
      run:Unfold(0.37 - 0.09 / 2)
      assert.is_true(near(angleOf(run.hammer), 70 * 0.75, 1e-3), "a quarter of its fall's angle half way through it")
      run:Unfold(0.12 + 0.01)
      local a1 = angleOf(run.hammer)
      run:Unfold(0.2)
      local a2 = angleOf(run.hammer)
      assert.is_true(a1 > 0 and a2 > a1, "rising after the blow")
      run:Unfold(0.37 - 0.09)
      assert.is_true(near(angleOf(run.hammer), 70, 1e-3), "raised fully as its fall begins")
      run:Release()
    end)

    it("fades the hammer in and lifts it away after the last blow", function()
      local run = forge:Begin(panelOn(), "Open")
      run:Unfold(0.04)
      assert.is_true(near(alpha(run.hammer), 0.5))
      run:Unfold(0.76)
      assert.is_true(angleOf(run.hammer) > 0)
      assert.is_true(near(alpha(run.hammer), 1 - smoothstep(0.66, 0.86, 0.76)))
      run:Unfold(0.86)
      assert.is_false(run.hammer:IsShown())
      run:Release()
    end)

    it("flashes, throws a ring and sparks where it strikes, at each blow alone", function()
      local run = forge:Begin(panelOn(), "Open")
      run:Unfold(0.1)
      for _, blow in ipairs(run.blows) do
        assert.is_false(blow.flash:IsShown())
        assert.is_false(blow.ring:IsShown())
        for _, spark in ipairs(blow.sparks) do assert.is_false(spark.texture:IsShown()) end
      end
      run:Unfold(0.12 + 0.18 * 0.15)
      local first = run.blows[1]
      local x, y = middle(first.flash)
      assert.is_true(near(x, 1200) and near(y, 600))
      local l, r = box(first.flash)
      assert.is_true(near(r - l, 120), "local: Size across, never the body")
      assert.is_true(near(alpha(first.flash), 1), "at its peak")
      assert.is_false(run.blows[2].flash:IsShown())
      run:Unfold(0.12 + 0.125)
      l, r = box(first.ring)
      assert.is_true(near(r - l, 20 + 180 * (1 - 0.5 * 0.5)), "half way out, eased")
      assert.is_true(near(alpha(first.ring), 0.5))
      assert.are.equal(6, #first.sparks)
      run:Release()
    end)

    it("throws its sparks up within Spread, falling, each a streak along its way, fading", function()
      local run = forge:Begin(panelOn(), "Open")
      local blow = run.blows[1]
      for _, spark in ipairs(blow.sparks) do
        local deg = math.deg(spark.angle)
        assert.is_true(deg >= 30 - 1e-6 and deg <= 150 + 1e-6, deg)
        assert.is_true(spark.speed >= 100 and spark.speed <= 200)
      end
      local spark = blow.sparks[1]
      local age = 0.1
      run:Unfold(0.12 + age)
      local vx = math.cos(spark.angle) * spark.speed
      local vy = math.sin(spark.angle) * spark.speed - 400 * age
      local hx = 1200 + math.cos(spark.angle) * spark.speed * age
      local hy = 600 + math.sin(spark.angle) * spark.speed * age - 200 * age * age
      local c = corners(spark.texture)
      local uv = uvs(spark.texture)
      -- Its head (the art's right end, u 1) at where it is, its tail back along its way by Length seconds.
      local head = uv[3][1] == 1 and { (c[3][1] + c[4][1]) / 2, (c[3][2] + c[4][2]) / 2 }
        or { (c[1][1] + c[2][1]) / 2, (c[1][2] + c[2][2]) / 2 }
      assert.is_true(near(head[1], hx, 1e-3) and near(head[2], hy, 1e-3))
      local l = math.sqrt(vx * vx + vy * vy) * 0.05
      local tail = uv[3][1] == 1 and { (c[1][1] + c[2][1]) / 2, (c[1][2] + c[2][2]) / 2 }
        or { (c[3][1] + c[4][1]) / 2, (c[3][2] + c[4][2]) / 2 }
      assert.is_true(near(math.sqrt((head[1] - tail[1]) ^ 2 + (head[2] - tail[2]) ^ 2), l, 1e-3))
      assert.is_true(near(alpha(spark.texture), 1 - age / spark.life))
      run:Unfold(0.12 + spark.life)
      assert.is_false(spark.texture:IsShown())
      run:Release()
    end)

    it("colors its sparks from its Colors", function()
      local run = forge:Begin(panelOn(), "Open")
      run:Unfold(0.15)
      local seen = {}
      for _, spark in ipairs(run.blows[1].sparks) do
        local c = color(spark.texture)
        seen[c[2] > 0.9 and "WhiteHot" or "Molten"] = true
      end
      assert.is_true(seen.WhiteHot and seen.Molten)
      run:Release()
    end)

    it("shakes the plate up and down after a blow, less and less, still after Decay", function()
      local run = forge:Begin(panelOn(), "Open")
      local most = 0
      for k = 1, 40 do
        run:Unfold(0.12 + 0.12 * k / 41)
        local _, y = middle(run.plate)
        most = math.max(most, math.abs(y - 600))
      end
      assert.is_true(most > 0.5 and most <= 4 + 1e-6, most)
      run:Unfold(0.12 + 0.13)
      local _, y = middle(run.plate)
      assert.is_true(near(y, 600))
      run:Release()
    end)

    it("is drawn at the panel's scale", function()
      local run = forge:Begin(panelOn("RIGHT", 0.5), "Open")
      run:Unfold(0.12)
      local c = corners(run.hammer)
      assert.is_true(near(c[4][1] - c[2][1], 130, 1e-3))
      run:Unfold(0.12 + 0.18 * 0.15)
      local l, r = box(run.blows[1].flash)
      assert.is_true(near(r - l, 60))
      run:Release()
    end)

    it("mirrors everything about the body's middle on a panel on the left of the screen", function()
      local function seeded()
        local seed = 11
        forge.Random = function()
          seed = (seed * 16807) % 2147483647
          return seed / 2147483647
        end
      end
      seeded()
      local a = forge:Begin(panelOn("RIGHT"), "Open")
      seeded()
      local b = forge:Begin(panelOn("LEFT"), "Open")
      for _, t in ipairs({ 0.15, 0.2, 0.3 }) do
        a:Unfold(t)
        b:Unfold(t)
        for _, pair in ipairs({ { a.hammer, b.hammer }, { a.plate, b.plate }, { a.blows[1].sparks[1].texture,
          b.blows[1].sparks[1].texture } }) do
          local la, ra, ba, ta = box(pair[1])
          local lb, rb, bb, tb = box(pair[2])
          assert.is_true(near(la, 2400 - rb, 1e-3) and near(ra, 2400 - lb, 1e-3), t)
          assert.is_true(near(ba, bb, 1e-3) and near(ta, tb, 1e-3), t)
          assert.is_true(rightWayRound(pair[2]))
        end
      end
      local grip, head = ends(b.hammer)
      assert.is_true(grip > head, "the grip on the inner side: the right")
      a:Release()
      b:Release()
    end)

    it("turns every quad the right way round", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = forge:Begin(panelOn(side), "Open")
        for _, t in ipairs({ 0.05, 0.13, 0.3, 0.63, 0.8 }) do
          run:Unfold(t)
          for _, tex in ipairs(textures(run)) do
            if tex:IsShown() then assert.is_true(rightWayRound(tex), side .. " " .. t) end
          end
        end
        run:Release()
      end
    end)

    it("lingers on the driver until its last spark, then gives everything back and stops", function()
      local run = forge:Begin(panelOn(), "Open")
      run:Unfold(0.92)
      run:Linger()
      assert.is_true(forge.living[run])
      assert.is_not_nil(driver():GetScript("OnUpdate"))
      for _ = 1, 15 do step(0.01) end
      assert.is_true(forge.living[run] == true)
      for _ = 1, 10 do step(0.01) end
      assert.is_nil(forge.living[run])
      assert.is_nil(driver():GetScript("OnUpdate"))
      assert.is_true(run.released)
    end)

    it("draws a forge without a hammer, glow or strike", function()
      local s = copy(FORGE)
      s.Open.Hammer, s.Open.Glow, s.Open.Strike = nil, nil, nil
      theme(s)
      local run = forge:Begin(panelOn(), "Open")
      run:Unfold(0.3)
      assert.is_true(run.plate:IsShown())
      run:Release()
    end)

    it("keeps its theme: a theme going under it is no error", function()
      local run = forge:Begin(panelOn(), "Open")
      UseNextTheme()
      run:Unfold(0.3)
      run:Linger(0.92)
      for _ = 1, 40 do step(0.01) end
      run:Release()
    end)
  end)

  describe("quenching and shutting", function()
    it("fades the panel under the steam over Vanish, gone at Hide", function()
      local run = forge:Begin(panelOn(), "Close")
      assert.are.equal(1, run:Raise(0))
      assert.is_true(near(run:Raise(0.2), 1 - smoothstep(0.05, 0.3, 0.2)))
      assert.are.equal(0, run:Raise(0.32))
      run:Release()
    end)

    it("flushes the body with heat over Quench, up and back", function()
      local run = forge:Begin(panelOn(), "Close")
      run:Raise(0.1)
      local l, r, b, t = box(run.quench)
      assert.is_true(near(l, 1000) and near(r, 1400) and near(b, 300) and near(t, 900))
      assert.is_true(near(alpha(run.quench), 0.6), "at its height half way")
      run:Raise(0.05)
      assert.is_true(near(alpha(run.quench), 0.6 * math.sin(math.pi * 0.25)))
      run:Raise(0.2)
      assert.is_false(run.quench:IsShown())
      run:Release()
    end)

    it("bursts steam up over the body: born in Burst, rising, swelling, fading", function()
      local run = forge:Begin(panelOn(), "Close")
      assert.are.equal(12, #run.steam)
      for _, puff in ipairs(run.steam) do
        assert.is_true(puff.born >= 0.02 and puff.born <= 0.25)
        assert.is_true(puff.x >= 1000 and puff.x <= 1400 and puff.y >= 300 and puff.y <= 900)
      end
      local puff = run.steam[1]
      run:Raise(puff.born - 0.001)
      assert.is_false(puff.texture:IsShown())
      run:Raise(puff.born + puff.life * 0.5)
      local _, y = middle(puff.texture)
      assert.is_true(y > puff.y, "risen")
      local l, r = box(puff.texture)
      assert.is_true(r - l > puff.size, "swollen")
      run:Raise(puff.born + puff.life * 0.9)
      local late = alpha(puff.texture)
      run:Raise(puff.born + puff.life * 0.5)
      assert.is_true(late < alpha(puff.texture), "thinning")
      run:Raise(puff.born + puff.life)
      assert.is_false(puff.texture:IsShown())
      run:Release()
    end)

    it("slides the leaves in from the body's sides, faster and faster, meeting in its middle at Shut's end", function()
      local run = forge:Begin(panelOn(), "Close")
      run:Raise(0.1)
      assert.is_false(run.left:IsShown())
      assert.is_false(run.right:IsShown())
      run:Raise(0.21)
      local x = (0.21 - 0.1) / 0.22
      local l, r = box(run.left)
      assert.is_true(near(l, 1000) and near(r, 1000 + 200 * x * x, 1e-3), "a quarter of the way at half its time")
      local uv = uvs(run.left)
      assert.is_true(near(math.min(uv[1][1], uv[3][1]), 1 - x * x, 1e-3), "its leading edge first")
      l, r = box(run.right)
      assert.is_true(near(r, 1400) and near(l, 1400 - 200 * x * x, 1e-3))
      run:Raise(0.32)
      l, r = box(run.left)
      local l2, r2 = box(run.right)
      assert.is_true(near(r, 1200, 1e-3) and near(l2, 1200, 1e-3) and near(l, 1000) and near(r2, 1400))
      run:Release()
    end)

    it("tiles its leaves down the body every Tile", function()
      local run = forge:Begin(panelOn(), "Close")
      run:Raise(0.32)
      local uv = uvs(run.left)
      assert.is_true(near(math.max(uv[2][2], uv[4][2]) - math.min(uv[1][2], uv[3][2]), 600 / 300, 1e-6))
      run:Release()
    end)

    it("clanks shut: the vault shakes, sparks fly from the seam and a glint runs down it", function()
      local run = forge:Begin(panelOn(), "Close")
      run:Raise(0.31)
      for _, spark in ipairs(run.clankSparks) do assert.is_false(spark.texture:IsShown()) end
      -- Shaken across, as the leaves meet.
      local most = 0
      for k = 1, 30 do
        run:Draw(0.32 + 0.15 * k / 31)
        local l = box(run.left)
        most = math.max(most, math.abs(l - 1000))
      end
      assert.is_true(most > 0.5 and most <= 3 + 1e-6, most)
      run:Draw(0.32 + 0.05)
      for _, spark in ipairs(run.clankSparks) do
        local x = middle(spark.texture)
        assert.is_true(math.abs(spark.x - 1200) < 1e-6)
        assert.is_true(spark.y >= 300 and spark.y <= 900)
        assert.is_true(x ~= nil)
      end
      run:Draw(0.32 + 0.1)
      local gx, gy = middle(run.glint)
      assert.is_true(near(gx, 1200, 3.01) and near(gy, 900 - 600 * 0.5), "half way down the seam")
      run:Draw(0.32 + 0.16)
      local l = box(run.left)
      assert.is_true(near(l, 1000), "still after Decay")
      run:Release()
    end)

    it("slides each bolt across the seam at its height, one after another", function()
      local s = copy(FORGE)
      s.Close.Clank.Shake = 0
      theme(s)
      local run = forge:Begin(panelOn(), "Close")
      assert.are.equal(2, #run.bolts)
      run:Draw(0.32 + 0.04)
      local l, r, b, t = box(run.bolts[1].texture)
      assert.is_true(near(l, 1200 - 80) and near(r, 1200), "home in the left leaf")
      assert.is_true(near((b + t) / 2, 900 - 0.2 * 600) and near(t - b, 16))
      run:Draw(0.32 + 0.04 + 0.08)
      l, r = box(run.bolts[1].texture)
      assert.is_true(near(l, 1200 - 40) and near(r, 1200 + 40), "thrown across")
      r = select(2, box(run.bolts[2].texture))
      assert.is_true(r < 1200 + 40 - 1, "the second still going")
      run:Draw(0.32 + 0.1 + 0.08)
      r = select(2, box(run.bolts[2].texture))
      assert.is_true(near(r, 1240))
      run:Release()
    end)

    it("joins the wheel's halves on the leaves' edges, then spins it Turn degrees over Spin", function()
      local s = copy(FORGE)
      s.Close.Clank.Shake = 0
      theme(s)
      local run = forge:Begin(panelOn(), "Close")
      run:Raise(0.254)
      local _, lr = box(run.left)
      local hl, hr = box(run.wheelLeft)
      assert.is_true(near(hr, lr, 1e-3) and near(hr - hl, 60, 1e-3), "its left half on the left leaf's edge")
      run:Draw(0.4)
      assert.is_false(run.wheelLeft:IsShown())
      assert.is_true(run.wheel:IsShown())
      local x, y = middle(run.wheel)
      assert.is_true(near(x, 1200, 1e-3) and near(y, 600, 1e-3))
      assert.is_true(near(angleOf(run.wheel), 0, 1e-3))
      run:Draw(0.65)
      assert.is_true(near(math.abs(angleOf(run.wheel)), 90, 1e-3), "half turned at half its Spin")
      run:Release()
    end)

    it("cuts each half of the wheel to its leaf: never past the vault's sides (seen in a storyboard)", function()
      local s = copy(FORGE)
      s.Close.Clank.Shake = 0
      theme(s)
      local run = forge:Begin(panelOn(), "Close")
      -- A tenth of the way in, each leaf 20 wide: half a wheel (60) would reach 40 past the body's side.
      run:Raise(0.1 + 0.22 * math.sqrt(0.1))
      local _, lr = box(run.left)
      local hl, hr = box(run.wheelLeft)
      assert.is_true(near(hl, 1000, 1e-3) and near(hr, lr, 1e-3), "from the vault's side to the leaf's edge")
      local uv = uvs(run.wheelLeft)
      assert.is_true(near(math.min(uv[1][1], uv[3][1]), 0.5 - 20 / 120, 1e-3), "its art cut where the leaf begins")
      local rl, rr = box(run.wheelRight)
      assert.is_true(near(rr, 1400, 1e-3) and near(rl, 1380, 1e-3))
      run:Release()
    end)

    it("flashes its lock's runes, and fades the vault over Fade", function()
      local run = forge:Begin(panelOn(), "Close")
      run:Draw(0.8 + 0.3 * 0.15)
      assert.is_true(near(alpha(run.lock), 1))
      run:Draw(0.95)
      assert.is_true(near(alpha(run.left), 1 - smoothstep(0.85, 1.1, 0.95)))
      run:Draw(1.1)
      assert.is_false(run.left:IsShown())
      assert.is_false(run.wheel:IsShown())
      run:Release()
    end)

    it("fades its lock's runes with the vault (review R3)", function()
      local s = copy(FORGE)
      s.Close.Lock.At = 0.95
      theme(s)
      local run = forge:Begin(panelOn(), "Close")
      run:Draw(0.95 + 0.3 * 0.15)
      assert.is_true(near(alpha(run.lock), 1 - smoothstep(0.85, 1.1, 0.95 + 0.045)))
      run:Draw(1.1)
      assert.is_false(run.lock:IsShown())
      run:Release()
    end)

    it("mirrors the vault on a panel on the left of the screen", function()
      local run = forge:Begin(panelOn("LEFT"), "Close")
      run:Raise(0.21)
      local x = (0.21 - 0.1) / 0.22
      local l, r = box(run.left)
      assert.is_true(near(r, 1400) and near(l, 1400 - 200 * x * x, 1e-3), "the left leaf on the right")
      assert.is_true(rightWayRound(run.left) and rightWayRound(run.right))
      run:Release()
    end)

    it("lingers until its last puff, then gives everything back", function()
      local run = forge:Begin(panelOn(), "Close")
      run:Raise(0.32)
      run:Linger()
      for _ = 1, 80 do step(0.01) end
      assert.is_true(forge.living[run] == true)
      for _ = 1, 5 do step(0.01) end
      assert.is_nil(forge.living[run])
    end)
  end)

  describe("runs", function()
    it("gives every texture back to the pool on Release, once", function()
      local run = forge:Begin(panelOn(), "Close")
      local n = #run.taken
      local before = #forge.pool
      run:Raise(0.2)
      run:Release()
      assert.are.equal(before + n, #forge.pool)
      run:Release()
      assert.are.equal(before + n, #forge.pool)
      for _, t in ipairs(forge.pool) do assert.is_false(t:IsShown()) end
      assert.are.equal(0, run:Raise(0.4), "a released run draws nothing but still says the panel's alpha")
    end)

    it("gives back what it took when its Begin fails part way", function()
      local s = copy(FORGE)
      s.Close.Bolts.Color = "NoSuchColor"
      theme(s)
      local before = #forge.pool
      local fresh = {}
      local ok = pcall(forge.Begin, forge, panelOn(), "Close")
      assert.is_false(ok)
      for _, t in ipairs(forge.pool) do fresh[t] = true end
      assert.is_true(#forge.pool >= before)
      for t in pairs(fresh) do assert.is_false(t:IsShown()) end
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = forge:Begin(panel, "Close")
      run:Linger(0.32)
      local other = forge:Begin(panelOn(), "Close")
      other:Linger(0.32)
      forge:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_nil(forge.living[run])
      assert.is_true(forge.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      forge.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = forge:Begin(panelOn(), "Close")
      local good = forge:Begin(panelOn(), "Close")
      bad:Linger(0.32)
      good:Linger(0.32)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(forge.living[good] == true)
      forge.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = forge:Begin(panelOn(), "Close")
      run:Linger(0.32)
      forge:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)
end)
