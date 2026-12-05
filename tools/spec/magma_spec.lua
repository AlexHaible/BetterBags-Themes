-- magma_spec.lua -- ns.Magma (themes/next/Magma.lua): a Next theme's panel cooling out of flowing lava into cracked
-- obsidian as it opens, and melting back down into magma that drips and pools away as it closes (Panel.Magma; the Races -
-- Dark Iron Dwarf theme; asked: "maybe open is the window cooling from flowing lava into cracked obsidian, and close is it
-- melting back down into magma that drips and pools away?"). Opening, lava pours down over the body from its top, a
-- bright lip at its front, flowing; the body cools in cells from its edges in, each running through the lava's colours
-- as a crust of obsidian forms over it and its cracks glow on, dying to embers; steam rises and sparks spit; the panel
-- shows under the obsidian, which fades. Closing, heat rises over the body; the body, in columns of its own art, melts
-- down, its top sagging and turning molten; drops fall from it into a pool rising at its bottom, which drains away
-- toward its middle, cooling; smoke and embers rise.
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Magma.lua"))("BetterBags-Themes", ns)
local magma = ns.Magma

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

local MAGMA = {
  Open = {
    Reveal = { 0.5, 0.8 },
    Away = { 0.8, 0.95 },
    Lava = { Texture = "Lava", Ramp = { "White", "Gold", "Ember", "Dark" }, Tile = 200, Flow = 50, Pour = { 0, 0.3 } },
    Lip = { Texture = "Lip", Color = "Gold", BlendMode = "ADD", Height = 20 },
    Crust = { Texture = "Crust", Color = "White", Tile = 200, Across = 4, Down = 6, Cool = { 0.3, 0.8 }, Each = 0.2,
      Spread = 0.25 },
    Cracks = { Texture = "Cracks", Color = "Ember", BlendMode = "ADD", Embers = 0.1 },
    Steam = { Texture = "Puff", Colors = { "Grey" }, Count = 6, Size = { 20, 40 }, Born = { 0.3, 0.6 }, Life = 0.3,
      Rise = 60, Growth = 1 },
    Sparks = { Texture = "Mote", Colors = { "Gold", "Ember" }, BlendMode = "ADD", Count = 6, Size = { 6, 10 },
      Born = { 0.05, 0.4 }, Life = 0.3, Rise = 120 },
  },
  Close = {
    Hide = 0.3,
    Vanish = { 0.12, 0.28 },
    Heat = { Texture = "Heat", Color = "Ember", BlendMode = "ADD", Light = { 0, 0.15, 0.6, 0.9 } },
    Columns = { Texture = "Body", Color = "White", Count = 8, Tile = 200, In = { 0.04, 0.12 }, Melt = { 0.15, 0.9 },
      Stagger = 0.3, Sag = 0.5, Glow = "Ember" },
    Rim = { Texture = "Heat", Color = "Gold", BlendMode = "ADD", Height = 30 },
    Drips = { Texture = "Drip", Color = "Gold", Count = 6, Size = { 8, 12 }, Born = { 0.2, 0.7 }, Life = 0.4,
      Fall = 1500, Stretch = 1 },
    Pool = { Texture = "Pool", Color = "Ember", Height = 60, Fill = { 0.2, 0.8 }, Drain = { 0.9, 1.3 }, Cold = "Dark" },
    Smoke = { Texture = "Puff", Colors = { "Grey" }, Count = 6, Size = { 20, 40 }, Born = { 0.2, 0.8 }, Life = 0.4,
      Rise = 80, Growth = 1 },
    Embers = { Texture = "Mote", Colors = { "Gold" }, BlendMode = "ADD", Count = 6, Size = { 6, 10 },
      Born = { 0.1, 0.6 }, Life = 0.3, Rise = 150 },
  },
}

local OPEN_CLEAR, CLOSE_CLEAR = 0.95, 1.3
-- The body: left 1000, top 900, 400 x 600 (to 300), its middle 1200, 600.
local L, T, B, R, CX = 1000, 900, 300, 1400, 1200
local WHITE, GOLD, EMBER, DARK = { 1, 1, 1, 1 }, { 1, 0.8, 0.3, 1 }, { 1, 0.4, 0.1, 1 }, { 0.1, 0.05, 0.05, 1 }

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

local function color(t)
  return { t:GetVertexColor() }
end

local function alpha(t)
  return (select(4, t:GetVertexColor()))
end

local function sameColor(a, b, eps)
  for i = 1, 4 do
    if not near(a[i], b[i], eps or 1e-6) then
      return false
    end
  end
  return true
end

local function lerp(a, b, f)
  return { a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f, a[4] + (b[4] - a[4]) * f }
end

local function rightWayRound(t)
  local c = corners(t)
  local ax, ay = c[2][1] - c[1][1], c[2][2] - c[1][2]
  local bx, by = c[3][1] - c[1][1], c[3][2] - c[1][2]
  return ax * by - ay * bx >= -1e-6
end

describe("ns.Magma", function()
  local savedRandom

  local function theme(spec)
    UseNextTheme({
      Palette = { White = WHITE, Gold = GOLD, Ember = EMBER, Dark = DARK, Grey = { 0.5, 0.5, 0.5, 1 } },
      Textures = { Lava = "lava.png", Lip = "lip.png", Crust = "crust.png", Cracks = "cracks.png", Puff = "puff.png",
        Mote = "mote.png", Heat = "heat.png", Body = "body.png", Drip = "drip.png", Pool = "pool.png" },
      Panel = { Magma = spec },
    })
  end

  local function panelOn(side, scale, strength)
    local s = scale or 1
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, 600 * s, 400 * s, s end,
      frame = strength and { GetAlpha = function() return strength end } or nil }
  end

  local function driver()
    return magma:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded()
    local seed = 11
    magma.Random = function()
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

  -- The area the shown textures of a list cover, each a box, summed (they never overlap when they tile).
  local function area(list, field)
    local sum = 0
    for _, item in ipairs(list) do
      local t = item[field]
      if t:IsShown() then
        local l, r, b, tp = box(t)
        sum = sum + (r - l) * (tp - b)
      end
    end
    return sum
  end

  before_each(function()
    savedRandom = magma.Random
    seeded()
    magma:Init()
    theme(copy(MAGMA))
  end)

  after_each(function()
    magma:Init()
    magma.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Magma.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Magma)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Magma.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Magma }, with.PanelEngines)
    end)
  end)

  describe("Check", function()
    it("finds nothing wrong with a whole magma", function()
      assert.are.same({}, magma:Check(copy(MAGMA)))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(MAGMA)
      s.Open.Lava.Colour = "Gold"
      s.Open.Crust.Tilt = 1
      s.Close.Pool = 4
      local problems = magma:Check(s)
      assert.is_true(has(problems, "Panel.Magma.Open.Lava.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Magma.Open.Crust.Tilt: no such part"))
      assert.is_true(has(problems, "Panel.Magma.Close.Pool: a table"))
    end)

    it("needs a Reveal inside the bank's second, a Hide, and the panel faded out by it", function()
      local s = copy(MAGMA)
      s.Open.Reveal = { 0.5, 1.2 }
      s.Close.Hide = nil
      local problems = magma:Check(s)
      assert.is_true(has(problems, "Panel.Magma.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Magma.Close.Hide: more than nothing"))
      s = copy(MAGMA)
      s.Close.Vanish = { 0.1, 0.5 }
      assert.is_true(has(magma:Check(s), "Panel.Magma.Close.Vanish: ends by Hide"))
    end)

    it("needs every window, range, envelope, count and size a run reads", function()
      local s = copy(MAGMA)
      s.Open.Lava.Tile = 0
      s.Open.Lava.Flow = nil
      s.Open.Lava.Pour = { 0.3, 0.1 }
      s.Open.Lava.Ramp = {}
      s.Open.Lip.Height = 0
      s.Open.Crust.Across = 0
      s.Open.Crust.Down = 2.5
      s.Open.Crust.Each = 0
      s.Open.Crust.Spread = 1.5
      s.Open.Cracks.Embers = -1
      s.Open.Steam.Life = 0
      s.Open.Steam.Growth = -1
      s.Open.Sparks.Colors = { 3 }
      s.Close.Heat.Light = { 0, 0.5, 0.4, 1 }
      s.Close.Columns.Count = 0
      s.Close.Columns.Melt = nil
      s.Close.Drips.Size = { 12, 8 }
      s.Close.Drips.Fall = -1
      s.Close.Drips.Stretch = -1
      s.Close.Pool.Height = 0
      s.Close.Columns.Sag = 2
      s.Close.Rim.Height = 0
      s.Close.Pool.Drain = { 1.3, 0.9 }
      s.Close.Smoke.Rise = "up"
      local problems = magma:Check(s)
      assert.is_true(has(problems, "Panel.Magma.Open.Lava.Tile: more than nothing"))
      assert.is_true(has(problems, "Panel.Magma.Open.Lava.Flow: a number"))
      assert.is_true(has(problems, "Panel.Magma.Open.Lava.Pour: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Magma.Open.Lava.Ramp: palette names"))
      assert.is_true(has(problems, "Panel.Magma.Open.Lip.Height: more than nothing"))
      assert.is_true(has(problems, "Panel.Magma.Open.Crust.Across: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Magma.Open.Crust.Down: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Magma.Open.Crust.Each: more than nothing"))
      assert.is_true(has(problems, "Panel.Magma.Open.Crust.Spread: from 0 to 1"))
      assert.is_true(has(problems, "Panel.Magma.Open.Cracks.Embers: no less than nothing"))
      assert.is_true(has(problems, "Panel.Magma.Open.Steam.Life: more than nothing"))
      assert.is_true(has(problems, "Panel.Magma.Open.Steam.Growth: no less than nothing"))
      assert.is_true(has(problems, "Panel.Magma.Open.Sparks.Colors: palette names"))
      assert.is_true(has(problems, "Panel.Magma.Close.Heat.Light: four times in order"))
      assert.is_true(has(problems, "Panel.Magma.Close.Columns.Count: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Magma.Close.Columns.Melt: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Magma.Close.Drips.Size: two numbers more than nothing, the first no larger"))
      assert.is_true(has(problems, "Panel.Magma.Close.Drips.Fall: no less than nothing"))
      assert.is_true(has(problems, "Panel.Magma.Close.Drips.Stretch: no less than nothing"))
      assert.is_true(has(problems, "Panel.Magma.Close.Pool.Height: more than nothing"))
      assert.is_true(has(problems, "Panel.Magma.Close.Columns.Sag: from 0 to 1"))
      assert.is_true(has(problems, "Panel.Magma.Close.Rim.Height: more than nothing"))
      assert.is_true(has(problems, "Panel.Magma.Close.Pool.Drain: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Magma.Close.Smoke.Rise: a number"))
    end)

    it("needs the lava for what forms on it, and the crust for its cracks", function()
      local s = copy(MAGMA)
      s.Open.Lava = nil
      local problems = magma:Check(s)
      assert.is_true(has(problems, "Panel.Magma.Open.Lip: needs Lava"))
      assert.is_true(has(problems, "Panel.Magma.Open.Crust: needs Lava"))
      s = copy(MAGMA)
      s.Open.Crust = nil
      assert.is_true(has(magma:Check(s), "Panel.Magma.Open.Cracks: needs Crust"))
      s = copy(MAGMA)
      s.Close.Columns = nil
      problems = magma:Check(s)
      assert.is_true(has(problems, "Panel.Magma.Close.Drips: needs Columns"))
      assert.is_true(has(problems, "Panel.Magma.Close.Heat: needs Columns"))
      assert.is_true(has(problems, "Panel.Magma.Close.Rim: needs Columns"))
    end)

    it("needs the lava over the body before the panel shows, and there until it has", function()
      local s = copy(MAGMA)
      s.Open.Lava.Pour = { 0, 0.6 }
      assert.is_true(has(magma:Check(s), "Panel.Magma.Open.Lava.Pour: ends by Reveal's start"))
      s = copy(MAGMA)
      s.Open.Away = { 0.7, 0.9 }
      assert.is_true(has(magma:Check(s), "Panel.Magma.Open.Away: from no earlier than Reveal's end"))
      s = copy(MAGMA)
      s.Open.Away = nil
      assert.is_true(has(magma:Check(s), "Panel.Magma.Open.Away: two numbers, the first earlier"))
    end)

    it("needs every cell cooled before the obsidian fades, each in time of its own", function()
      local s = copy(MAGMA)
      s.Open.Crust.Cool = { 0.3, 0.9 }
      assert.is_true(has(magma:Check(s), "Panel.Magma.Open.Crust.Cool: ends by Away's start"))
      s = copy(MAGMA)
      s.Open.Crust.Each = 0.6
      assert.is_true(has(magma:Check(s), "Panel.Magma.Open.Crust.Each: no longer than Cool"))
    end)

    it("needs the columns over the panel before it fades, melting after, each stagger shorter than its time", function()
      local s = copy(MAGMA)
      s.Close.Columns.In = { 0.1, 0.2 }
      s.Close.Columns.Melt = { 0.2, 0.9 }
      assert.is_true(has(magma:Check(s), "Panel.Magma.Close.Columns.In: up by Vanish's start"))
      s = copy(MAGMA)
      s.Close.Columns.Melt = { 0.1, 0.9 }
      assert.is_true(has(magma:Check(s), "Panel.Magma.Close.Columns.Melt: from no earlier than In's end"))
      s = copy(MAGMA)
      s.Close.Columns.Stagger = 0.75
      assert.is_true(has(magma:Check(s), "Panel.Magma.Close.Columns.Stagger: shorter than Melt"))
      s.Close.Columns.Stagger = -0.1
      assert.is_true(has(magma:Check(s), "Panel.Magma.Close.Columns.Stagger: no less than nothing"))
    end)

    it("needs the pool full before it drains", function()
      local s = copy(MAGMA)
      s.Close.Pool.Drain = { 0.7, 1.3 }
      assert.is_true(has(magma:Check(s), "Panel.Magma.Close.Pool.Drain: from no earlier than Fill's end"))
    end)

    it("needs art for every part it draws, and Glow and Cold that are names", function()
      local s = copy(MAGMA)
      local paths = { "Open.Lava", "Open.Lip", "Open.Crust", "Open.Cracks", "Open.Steam", "Open.Sparks", "Close.Heat",
        "Close.Columns", "Close.Rim", "Close.Drips", "Close.Pool", "Close.Smoke", "Close.Embers" }
      for _, path in ipairs(paths) do
        local phase, part = path:match("(%a+)%.(%a+)")
        s[phase][part].Texture = nil
      end
      s.Close.Columns.Glow = 3
      s.Close.Pool.Cold = {}
      local problems = magma:Check(s)
      for _, path in ipairs(paths) do
        assert.is_true(has(problems, "Panel.Magma." .. path .. ".Texture: a texture"), path)
      end
      assert.is_true(has(problems, "Panel.Magma.Close.Columns.Glow: a palette name"))
      assert.is_true(has(problems, "Panel.Magma.Close.Pool.Cold: a palette name"))
    end)

    it("takes a magma with only the parts it has", function()
      assert.are.same({}, magma:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3, Vanish = { 0, 0.3 } } }))
    end)

    it("finds nothing wrong with the magma of any theme the addon ships, its palette names all there", function()
      local sonataNext = FreshNextThemes()
      local loader = dofile("tools/next_theme_check/themes.lua")
      local keys = loader.Load()
      local checked = {}
      for _, key in ipairs(keys) do
        local resolved = sonataNext:Resolve(key)
        local P = resolved.Panel and resolved.Panel.Magma
        if P ~= nil then
          table.insert(checked, key)
          assert.are.same({}, magma:Check(P), key)
          local names = {}
          local function add(list)
            for _, n in ipairs(list or {}) do table.insert(names, n) end
          end
          local O, C = P.Open or {}, P.Close or {}
          add(O.Lava and O.Lava.Ramp)
          for _, M in ipairs({ O.Steam, O.Sparks, C.Smoke, C.Embers }) do add(M and M.Colors) end
          add({ C.Columns and C.Columns.Glow, C.Pool and C.Pool.Cold })
          for _, n in ipairs(names) do
            assert.is_not_nil(resolved.Palette[n], key .. " names no color " .. n)
          end
        end
      end
      print("themes with a magma: " .. (#checked > 0 and table.concat(checked, ", ") or "none yet"))
      FreshNextThemes()
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(magma:Spec())
      assert.is_false(magma:Opens())
      assert.is_false(magma:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.are.equal(0.8, magma:OpenTime())
      assert.are.equal(0.8, magma:OpenLock())
      assert.are.equal(0.3, magma:CloseTime())
    end)

    it("knows when each phase's last part has gone out", function()
      assert.is_true(near(magma:ClearTime("Open"), OPEN_CLEAR), magma:ClearTime("Open"))
      assert.is_true(near(magma:ClearTime("Close"), CLOSE_CLEAR), magma:ClearTime("Close"))
      local s = copy(MAGMA)
      s.Open.Lava, s.Open.Lip, s.Open.Crust, s.Open.Cracks, s.Open.Sparks = nil, nil, nil, nil, nil
      s.Close.Pool, s.Close.Heat = nil, nil
      theme(s)
      assert.is_true(near(magma:ClearTime("Open"), 0.9), "the steam gone")
      assert.is_true(near(magma:ClearTime("Close"), 1.2), "the smoke gone")
      s.Open.Steam, s.Close.Smoke, s.Close.Drips, s.Close.Embers = nil, nil, nil, nil
      theme(s)
      assert.is_true(near(magma:ClearTime("Open"), 0.8), "only the reveal")
      assert.is_true(near(magma:ClearTime("Close"), 0.9), "the columns melted")
    end)

    it("lists in its key tables every key the test magma gives", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      local O, C = MAGMA.Open, MAGMA.Close
      each(MAGMA, magma.KEYS, "Magma")
      each(O, magma.OPEN_KEYS, "Open")
      each(O.Lava, magma.LAVA_KEYS, "Lava")
      each(O.Lip, magma.LIP_KEYS, "Lip")
      each(O.Crust, magma.CRUST_KEYS, "Crust")
      each(O.Cracks, magma.CRACKS_KEYS, "Cracks")
      each(O.Steam, magma.MOTES_KEYS, "Steam")
      each(O.Sparks, magma.MOTES_KEYS, "Sparks")
      each(C, magma.CLOSE_KEYS, "Close")
      each(C.Heat, magma.HEAT_KEYS, "Heat")
      each(C.Columns, magma.COLUMNS_KEYS, "Columns")
      each(C.Rim, magma.RIM_KEYS, "Rim")
      each(C.Drips, magma.DRIPS_KEYS, "Drips")
      each(C.Pool, magma.POOL_KEYS, "Pool")
      each(C.Smoke, magma.MOTES_KEYS, "Smoke")
      each(C.Embers, magma.MOTES_KEYS, "Embers")
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels, taking no mouse", function()
      local layer = magma:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(27, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = magma:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(magma:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("cooling out of lava", function()
    it("shows the panel over its Reveal, none before", function()
      local run = magma:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.3))
      assert.is_true(near(run:Unfold(0.65), smoothstep(0.5, 0.8, 0.65)))
      assert.are.equal(1, run:Unfold(0.8))
      run:Release()
    end)

    it("cuts the body into Across x Down cells, row by row from the top, tiling it", function()
      local run = magma:Begin(panelOn(), "Open")
      assert.are.equal(24, #run.cells)
      local c = run.cells[1]
      assert.is_true(near(c.x0, 1000) and near(c.x1, 1100) and near(c.y0, 800) and near(c.y1, 900))
      c = run.cells[24]
      assert.is_true(near(c.x0, 1300) and near(c.x1, 1400) and near(c.y0, 300) and near(c.y1, 400))
      run:Unfold(0.3)
      assert.is_true(near(area(run.cells, "lava"), 400 * 600, 1e-3), "the lava covers the body once poured")
      run:Release()
    end)

    it("pours the lava down from the body's top over Pour, a bright lip at its front", function()
      local run = magma:Begin(panelOn(), "Open")
      -- Half way through its pour, half way down (smoothstep): its front at 600.
      run:Unfold(0.15)
      local shown = 0
      for _, c in ipairs(run.cells) do
        if c.lava:IsShown() then
          shown = shown + 1
          local _, _, b = box(c.lava)
          assert.is_true(b >= 600 - 1e-6)
        end
      end
      assert.are.equal(12, shown)
      assert.is_true(near(area(run.cells, "lava"), 400 * 300, 1e-3))
      local l, r, b, t = box(run.lip)
      assert.is_true(near(l, L) and near(r, R) and near(b, 590) and near(t, 610), string.format("%g %g", b, t))
      assert.is_true(near(alpha(run.lip), 1))
      -- A cell the front is part way down is drawn down to the front.
      run:Unfold(0.1)
      local front = 900 - 600 * smoothstep(0, 0.3, 0.1)
      local lowest = math.huge
      for _, c in ipairs(run.cells) do
        if c.lava:IsShown() then
          local _, _, cb = box(c.lava)
          lowest = math.min(lowest, cb)
        end
      end
      assert.is_true(near(lowest, front, 1e-6), lowest)
      run:Unfold(0.31)
      assert.is_false(run.lip:IsShown())
      run:Release()
    end)

    it("is opaque lava in its first colour until a cell cools", function()
      local run = magma:Begin(panelOn(), "Open")
      run:Unfold(0.29)
      for _, c in ipairs(run.cells) do
        assert.is_true(sameColor(color(c.lava), WHITE), "white-hot, opaque")
        assert.is_false(c.crust:IsShown())
        assert.is_false(c.cracks:IsShown())
      end
      run:Release()
    end)

    it("flows its art down at Flow, at its Tile, stopping as each cell is half cooled", function()
      local run = magma:Begin(panelOn(), "Open")
      run:Unfold(0.2)
      local c = run.cells[1]
      local uv = { c.lava:GetTexCoord() }
      -- Its top left at 0, 0 on the art less 50 * 0.2 / 200 of a tile; its bottom 100 / 200 down.
      assert.is_true(near(uv[1], 0) and near(uv[2], -0.05), string.format("%g %g", uv[1], uv[2]))
      assert.is_true(near(uv[3], 0) and near(uv[4], 0.45))
      assert.is_true(near(uv[5], 0.5) and near(uv[6], -0.05))
      run:Unfold(0.9)
      local a = { c.lava:GetTexCoord() }
      run:Unfold(0.94)
      local b = { c.lava:GetTexCoord() }
      assert.are.same(a, b)
      assert.is_true(near(a[2], -50 * (c.start + 0.1) / 200), "stopped half way through its cooling")
      run:Release()
    end)

    it("cools the cells from the body's edges in, every one cooled by Cool's end", function()
      local run = magma:Begin(panelOn(), "Open")
      local edge, inner = -math.huge, math.huge
      for _, c in ipairs(run.cells) do
        assert.is_true(c.start >= 0.3 - 1e-6 and c.start + 0.2 <= 0.8 + 1e-6, c.start)
        local mx, my = (c.x0 + c.x1) / 2, (c.y0 + c.y1) / 2
        if mx == 1050 or mx == 1350 or my == 850 or my == 350 then
          edge = math.max(edge, c.start)
        elseif (mx == 1150 or mx == 1250) and (my == 650 or my == 550) then
          inner = math.min(inner, c.start)
        end
      end
      assert.is_true(edge < inner, string.format("%g %g", edge, inner))
      run:Release()
    end)

    it("runs each cell's lava through the Ramp as it cools, a crust forming over it", function()
      local run = magma:Begin(panelOn(), "Open")
      local c = run.cells[10]
      -- Half way through its cooling: half way along the ramp's four colours, between Gold and Ember.
      run:Unfold(c.start + 0.1)
      assert.is_true(sameColor(color(c.lava), lerp(GOLD, EMBER, 0.5)), table.concat(color(c.lava), " "))
      assert.is_true(near(alpha(c.crust), 0.5))
      local uv, lava = { c.crust:GetTexCoord() }, { c.lava:GetTexCoord() }
      assert.is_true(near(uv[1], (c.x0 - L) / 200) and near(uv[2], (T - c.y1) / 200), "the crust's art at its Tile")
      assert.is_true(near(lava[2] - uv[2], -50 * (c.start + 0.1) / 200), "the lava's art flowed past it")
      run:Unfold(c.start + 0.2)
      assert.is_true(sameColor(color(c.lava), DARK))
      assert.is_true(near(alpha(c.crust), 1))
      local l, r, b, t = box(c.crust)
      assert.is_true(near(l, c.x0) and near(r, c.x1) and near(b, c.y0) and near(t, c.y1))
      run:Release()
    end)

    it("lights a cell's cracks as it cools, dying to nothing over Embers once it has", function()
      local run = magma:Begin(panelOn(), "Open")
      local c = run.cells[10]
      run:Unfold(c.start + 0.03)
      assert.is_true(near(alpha(c.cracks), smoothstep(0.1, 0.5, 0.15)))
      run:Unfold(c.start + 0.1)
      assert.is_true(sameColor(color(c.cracks), EMBER))
      run:Unfold(c.start + 0.25)
      assert.is_true(near(alpha(c.cracks), 1 - smoothstep(0, 0.1, 0.05)))
      local uv, crust = { c.cracks:GetTexCoord() }, { c.crust:GetTexCoord() }
      assert.are.same(crust, uv)
      run:Unfold(c.start + 0.31)
      assert.is_false(c.cracks:IsShown())
      run:Release()
    end)

    it("shows the panel under the obsidian, which fades with the lava over Away", function()
      local run = magma:Begin(panelOn(), "Open")
      run:Unfold(0.875)
      for _, c in ipairs(run.cells) do
        assert.is_true(near(alpha(c.lava), 0.5) and near(alpha(c.crust), 0.5))
      end
      run:Unfold(0.95)
      for _, c in ipairs(run.cells) do
        assert.is_false(c.lava:IsShown() or c.crust:IsShown() or c.cracks:IsShown())
      end
      run:Release()
    end)

    it("raises steam and spits sparks inside the body, each in and out over its Life, the steam growing", function()
      local run = magma:Begin(panelOn(), "Open")
      local m = run.steam[1]
      run:Unfold(m.born + 0.15)
      local l, r, b, t = box(m.texture)
      assert.is_true(near(r - l, m.size * 1.5) and near(t - b, m.size * 1.5), "half way through its life, half grown")
      assert.is_true(near((b + t) / 2, m.y + 60 * 0.15))
      assert.is_true(near(alpha(m.texture), math.sin(math.pi / 2)))
      run:Unfold(m.born + 0.31)
      assert.is_false(m.texture:IsShown())
      assert.are.equal(6, #run.sparks)
      run:Release()
    end)

    it("mirrors everything about the body's middle on a panel on the left of the screen", function()
      for _, at in ipairs({ 0.1, 0.3, 0.45, 0.6, 0.85 }) do
        seeded()
        local a = magma:Begin(panelOn("RIGHT"), "Open")
        seeded()
        local b = magma:Begin(panelOn("LEFT"), "Open")
        a:Unfold(at)
        b:Unfold(at)
        assert.are.same(shapes(a), shapes(b, true))
        a:Release()
        b:Release()
      end
    end)

    it("keeps the art the right way round on a mirrored panel", function()
      local a = magma:Begin(panelOn("RIGHT"), "Open")
      local b = magma:Begin(panelOn("LEFT"), "Open")
      a:Unfold(0.2)
      b:Unfold(0.2)
      -- The art is laid from the body's left as drawn: the cell at the mirrored panel's inner side (its right) reads
      -- the art from 300 to 400 in, left to right.
      local ua, ub = { a.cells[1].lava:GetTexCoord() }, { b.cells[1].lava:GetTexCoord() }
      assert.is_true(near(ua[1], 0) and near(ua[5], 0.5))
      assert.is_true(near(ub[1], 1.5) and near(ub[5], 2), string.format("%g %g", ub[1], ub[5]))
      local l = box(b.cells[1].lava)
      assert.is_true(near(l, 1300), "drawn at the mirrored panel's inner side")
      a:Release()
      b:Release()
    end)

    it("turns every quad the right way round", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = magma:Begin(panelOn(side), "Open")
        for _, at in ipairs({ 0.1, 0.3, 0.45, 0.6, 0.85 }) do
          run:Unfold(at)
          for _, t in ipairs(run.taken) do
            if t:IsShown() then assert.is_true(rightWayRound(t), side .. " " .. at) end
          end
        end
        run:Release()
      end
    end)

    it("is drawn at the panel's scale", function()
      local run = magma:Begin(panelOn("RIGHT", 0.5), "Open")
      run:Unfold(0.2)
      local c = run.cells[1]
      local l, r, b, t = box(c.lava)
      assert.is_true(near(r - l, 50) and near(t - b, 50))
      local uv = { c.lava:GetTexCoord() }
      assert.is_true(near(uv[4] - uv[2], 0.5), "the art at its Tile at the panel's scale")
      run:Unfold(0.15)
      l, r, b, t = box(run.lip)
      assert.is_true(near(t - b, 10) and near(r - l, 200))
      run:Release()
    end)

    it("lingers until its last part is gone, then gives everything back", function()
      local run = magma:Begin(panelOn(), "Open")
      run:Unfold(0.8)
      run:Linger()
      step(0.14)
      assert.is_true(magma.living[run] == true)
      step(0.02)
      assert.is_nil(magma.living[run])
    end)

    it("keeps its theme: a theme going under it is no error", function()
      local run = magma:Begin(panelOn(), "Open")
      UseNextTheme()
      run:Unfold(0.3)
      run:Linger(0.8)
      for _ = 1, 20 do step(0.01) end
      run:Release()
    end)
  end)

  describe("melting into magma", function()
    -- The top of the body's melt at a boundary at a time.
    local function top(run, i, t)
      -- Slumping: slow, faster, then easing into the pool (smoothstep), so neighbours meet the bottom together.
      return 900 - 600 * smoothstep(run.bounds[i].start, run.bounds[i].start + 0.45, t)
    end

    it("fades the panel over Vanish, gone at Hide", function()
      local run = magma:Begin(panelOn(), "Close")
      assert.are.equal(1, run:Raise(0.1))
      assert.is_true(near(run:Raise(0.2), 1 - smoothstep(0.12, 0.28, 0.2)))
      assert.are.equal(0, run:Raise(0.3))
      run:Release()
    end)

    it("turns the body to Count columns of its art over In, tiling it", function()
      local run = magma:Begin(panelOn(), "Close")
      assert.are.equal(8, #run.columns)
      assert.are.equal(9, #run.bounds)
      run:Raise(0.08)
      assert.is_true(near(alpha(run.columns[1].texture), 0.5))
      run:Raise(0.12)
      assert.is_true(near(area(run.columns, "texture"), 400 * 600, 1e-3))
      local uv = { run.columns[1].texture:GetTexCoord() }
      assert.is_true(near(uv[1], 0) and near(uv[2], 0) and near(uv[4], 3) and near(uv[5], 0.25))
      run:Release()
    end)

    it("melts each column down from its own time, its top sagging between its neighbours, easing into the pool", function()
      local run = magma:Begin(panelOn(), "Close")
      for i, bd in ipairs(run.bounds) do
        assert.is_true(near(bd.x, 1000 + 50 * (i - 1)))
        assert.is_true(bd.start >= 0.15 - 1e-6 and bd.start <= 0.45 + 1e-6)
      end
      for _, at in ipairs({ 0.35, 0.5, 0.7 }) do
        run:Raise(at)
        for j, col in ipairs(run.columns) do
          if col.texture:IsShown() then
            local c = corners(col.texture)
            assert.is_true(near(c[1][1], 1000 + 50 * (j - 1)) and near(c[1][2], top(run, j, at)), at .. " " .. j)
            assert.is_true(near(c[3][1], 1000 + 50 * j) and near(c[3][2], top(run, j + 1, at)), at .. " " .. j)
            assert.is_true(near(c[2][2], B) and near(c[4][2], B))
            local uv = { col.texture:GetTexCoord() }
            assert.is_true(near(uv[2], 0) and near(uv[4], 3), "its art squashed, not cut")
          end
        end
      end
      run:Raise(0.9)
      for _, col in ipairs(run.columns) do
        assert.is_false(col.texture:IsShown())
      end
      run:Release()
    end)

    it("sags in the middle first by Sag, the rest of each start smoothed noise, spread over Stagger", function()
      local s = copy(MAGMA)
      s.Close.Columns.Sag = 1
      theme(s)
      local run = magma:Begin(panelOn(), "Close")
      for i, bd in ipairs(run.bounds) do
        local edge = math.abs((i - 1) / 8 - 0.5) * 2
        assert.is_true(near(bd.start, 0.15 + 0.3 * edge), i)
      end
      run:Release()
      s.Close.Columns.Sag = 0
      s.Close.Columns.Count = 16
      theme(s)
      run = magma:Begin(panelOn(), "Close")
      local least, most, jump = math.huge, -math.huge, 0
      for i, bd in ipairs(run.bounds) do
        least, most = math.min(least, bd.start), math.max(most, bd.start)
        if i > 1 then jump = math.max(jump, math.abs(bd.start - run.bounds[i - 1].start)) end
      end
      assert.is_true(near(least, 0.15) and near(most, 0.45), "spread over the whole Stagger")
      assert.is_true(jump < 0.3 * 0.5, "neighbours close: a smooth front, " .. jump)
      run:Release()
    end)

    it("glows a rim Height deep along each column's melting top once it has started to melt", function()
      local run = magma:Begin(panelOn(), "Close")
      run:Raise(0.12)
      for _, col in ipairs(run.columns) do
        assert.is_false(col.rim:IsShown(), "none before it melts")
      end
      local at = 0.5
      run:Raise(at)
      local seen = 0
      for j, col in ipairs(run.columns) do
        if col.rim:IsShown() then
          seen = seen + 1
          local c = corners(col.rim)
          local ta, tb = top(run, j, at), top(run, j + 1, at)
          assert.is_true(near(c[1][2], ta) and near(c[3][2], tb))
          assert.is_true(near(c[2][2], math.max(B, ta - 30)) and near(c[4][2], math.max(B, tb - 30)))
          local uv = { col.rim:GetTexCoord() }
          assert.is_true(near(uv[2], 0) and near(uv[4], (ta - math.max(B, ta - 30)) / 30), "its art from its top")
          assert.is_true(sameColor(color(col.rim), GOLD))
        end
      end
      assert.is_true(seen > 0)
      run:Release()
    end)

    it("turns each column to Glow as it melts", function()
      local run = magma:Begin(panelOn(), "Close")
      local at = 0.5
      run:Raise(at)
      local col = run.columns[3]
      local m = ((900 - top(run, 3, at)) + (900 - top(run, 4, at))) / 2 / 600
      assert.is_true(sameColor(color(col.texture), lerp(WHITE, EMBER, m)))
      run:Release()
    end)

    it("drops drips from the melting top, falling faster and faster, stretching, gone at the bottom", function()
      local run = magma:Begin(panelOn(), "Close")
      local d = run.drips[1]
      assert.is_true(d.x - d.size / 2 >= L - 1e-6 and d.x + d.size / 2 <= R + 1e-6)
      local age = 0.1
      run:Raise(d.born + age)
      local l, r, b, t = box(d.texture)
      assert.is_true(near(l, d.x - d.size / 2) and near(r, d.x + d.size / 2))
      -- Hung from where the melting top is at its x now (it sinks with the surface), fallen 1500 / 2 * age squared.
      local i = math.floor((d.x - L) / 50) + 1
      local f = (d.x - run.bounds[i].x) / 50
      local at = d.born + age
      local melt = top(run, i, at) + (top(run, i + 1, at) - top(run, i, at)) * f
      assert.is_true(near(t, melt - 0.5 * 1500 * age * age), string.format("%g %g", t, melt))
      assert.is_true(near(t - b, d.size * (1 + age / 0.4)))
      run:Raise(d.born + 0.4)
      assert.is_false(d.texture:IsShown())
      run:Release()
    end)

    it("rises a pool at the body's bottom over Fill, then drains it to its middle, cooling, over Drain", function()
      local run = magma:Begin(panelOn(), "Close")
      run:Raise(0.5)
      local l, r, b, t = box(run.pool)
      assert.is_true(near(l, L) and near(r, R) and near(b, B) and near(t, B + 30))
      assert.is_true(sameColor(color(run.pool), EMBER))
      run:Raise(1.1)
      l, r, b, t = box(run.pool)
      assert.is_true(near(l, 1100) and near(r, 1300) and near(b, B) and near(t, B + 60))
      local c = lerp(EMBER, DARK, 0.5)
      c[4] = 1
      assert.is_true(sameColor(color(run.pool), c), table.concat(color(run.pool), " "))
      run:Raise(1.3)
      assert.is_false(run.pool:IsShown())
      run:Release()
    end)

    it("raises heat in the columns from the body's bottom over its Light", function()
      local run = magma:Begin(panelOn(), "Close")
      run:Raise(0.075)
      assert.is_true(near(area(run.columns, "heat"), 400 * 300, 1e-3))
      for j, col in ipairs(run.columns) do
        local l, r, b, t = box(col.heat)
        assert.is_true(near(l, 1000 + 50 * (j - 1)) and near(r, 1000 + 50 * j) and near(b, B) and near(t, 600))
        assert.is_true(near(alpha(col.heat), 0.5))
        local uv = { col.heat:GetTexCoord() }
        assert.is_true(near(uv[2], 0.5) and near(uv[4], 1), "the heat's art from its bottom")
      end
      run:Raise(0.9)
      for _, col in ipairs(run.columns) do
        assert.is_false(col.heat:IsShown())
      end
      run:Release()
    end)

    it("keeps the heat inside each column as it melts, its art by height in the body", function()
      local run = magma:Begin(panelOn(), "Close")
      local at = 0.5
      run:Raise(at)
      for j, col in ipairs(run.columns) do
        if col.heat:IsShown() then
          local c = corners(col.heat)
          assert.is_true(near(c[1][2], top(run, j, at)) and near(c[3][2], top(run, j + 1, at)), j)
          local uv = { col.heat:GetTexCoord() }
          assert.is_true(near(uv[2], (T - top(run, j, at)) / 600) and near(uv[6], (T - top(run, j + 1, at)) / 600))
        end
      end
      run:Release()
    end)

    it("raises smoke and embers inside the body", function()
      local run = magma:Begin(panelOn(), "Close")
      assert.are.equal(6, #run.smoke)
      assert.are.equal(6, #run.embers)
      local m = run.embers[1]
      run:Raise(m.born + 0.15)
      local _, _, b, t = box(m.texture)
      assert.is_true(near((b + t) / 2, m.y + 150 * 0.15))
      run:Release()
    end)

    it("melts a panel closed part shown at the strength it had", function()
      local run = magma:Begin(panelOn("RIGHT", 1, 0.5), "Close")
      run:Raise(0.5)
      assert.is_true(near(alpha(run.columns[1].texture), 0.5))
      assert.is_true(near(alpha(run.pool), 0.5))
      run:Raise(0.075)
      assert.is_true(near(alpha(run.columns[1].heat), 0.25))
      local d = run.drips[1]
      run:Raise(d.born + 0.05)
      assert.is_true(near(alpha(d.texture), 0.5))
      run:Release()
    end)

    it("keeps a column's own Alpha as it turns to Glow", function()
      local s = copy(MAGMA)
      s.Close.Columns.Alpha = 0.8
      theme(s)
      local run = magma:Begin(panelOn(), "Close")
      run:Raise(0.6)
      assert.is_true(near(alpha(run.columns[4].texture), 0.8))
      run:Release()
    end)

    it("fades the pool out over the last half of its drain", function()
      local run = magma:Begin(panelOn(), "Close")
      -- Three quarters drained (smoothstep 0.75 at 0.9 + 0.4 * 0.6736).
      local at = 0.9
      while smoothstep(0.9, 1.3, at) < 0.75 do at = at + 1e-5 end
      run:Raise(at)
      assert.is_true(near(alpha(run.pool), 1 - smoothstep(0.5, 1, smoothstep(0.9, 1.3, at)), 1e-6))
      assert.is_true(alpha(run.pool) < 0.6 and alpha(run.pool) > 0.4)
      run:Release()
    end)

    it("mirrors on a panel on the left of the screen", function()
      for _, at in ipairs({ 0.1, 0.3, 0.5, 0.8, 1.1 }) do
        seeded()
        local a = magma:Begin(panelOn("RIGHT"), "Close")
        seeded()
        local b = magma:Begin(panelOn("LEFT"), "Close")
        a:Raise(at)
        b:Raise(at)
        assert.are.same(shapes(a), shapes(b, true))
        a:Release()
        b:Release()
      end
    end)

    it("turns every quad the right way round", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = magma:Begin(panelOn(side), "Close")
        for _, at in ipairs({ 0.1, 0.3, 0.5, 0.8, 1.1 }) do
          run:Raise(at)
          for _, t in ipairs(run.taken) do
            if t:IsShown() then assert.is_true(rightWayRound(t), side .. " " .. at) end
          end
        end
        run:Release()
      end
    end)

    it("is drawn at the panel's scale", function()
      local run = magma:Begin(panelOn("RIGHT", 0.5), "Close")
      run:Raise(0.5)
      local _, _, b, t = box(run.pool)
      assert.is_true(near(t - b, 15))
      local d = run.drips[1]
      run:Raise(d.born + 0.1)
      local _, _, _, dt = box(d.texture)
      assert.is_true(near(dt, run:meltTop(d.x, d.born + 0.1) - 0.5 * 1500 * 0.5 * 0.01))
      run:Release()
    end)

    it("lingers until the pool has drained, then gives everything back", function()
      local run = magma:Begin(panelOn(), "Close")
      run:Raise(0.3)
      run:Linger(0.3)
      step(0.99)
      assert.is_true(magma.living[run] == true)
      step(0.02)
      assert.is_nil(magma.living[run])
    end)
  end)

  describe("kept inside the body", function()
    local function small(side)
      return { side = side or "RIGHT", BodyRect = function() return 1000, 900, 300, 218, 1 end }
    end

    it("draws nothing past a small bag's sides, top or bottom, whatever the sizes", function()
      local s = copy(MAGMA)
      s.Open.Lip.Height = 900
      s.Open.Steam.Size = { 400, 900 }
      s.Open.Steam.Rise = 900
      s.Open.Sparks.Size = { 400, 900 }
      s.Close.Pool.Height = 900
      s.Close.Drips.Size = { 300, 900 }
      s.Close.Smoke.Size = { 400, 900 }
      s.Close.Embers.Rise = 900
      theme(s)
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = magma:Begin(small(side), phase)
          for at = 0.01, 1.3, 0.01 do
            run:Draw(at)
            for _, tex in ipairs(run.taken) do
              if tex:IsShown() then
                local l, r, b, t = box(tex)
                local what = string.format("%s %s %.2f %.1f %.1f %.1f %.1f", side, phase, at, l, r, b, t)
                assert.is_true(l >= 1000 - 1e-6 and r <= 1218 + 1e-6 and b >= 600 - 1e-6 and t <= 900 + 1e-6, what)
              end
            end
          end
          run:Release()
        end
      end
    end)
  end)

  describe("the bug review", function()
    -- Two triangles of a quad, as the client draws it: UL LL UR, and LR UR LL; each wound the same way.
    local function bothRound(t)
      local c = corners(t)
      local function cross(o, p, q)
        return (p[1] - o[1]) * (q[2] - o[2]) - (p[2] - o[2]) * (q[1] - o[1])
      end
      return cross(c[1], c[2], c[3]) >= -1e-6 and cross(c[4], c[3], c[2]) >= -1e-6
    end

    it("hangs each drip from the surface as it melts, never in the air above it (review 1)", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = magma:Begin(panelOn(side), "Close")
        for at = 0.2, 1.1, 0.01 do
          run:Raise(at)
          for _, d in ipairs(run.drips) do
            if d.texture:IsShown() then
              local _, _, _, t = box(d.texture)
              assert.is_true(t <= run:meltTop(d.x, at) + 1e-6, string.format("%s %.2f %g %g", side, at, t,
                run:meltTop(d.x, at)))
            end
          end
        end
        run:Release()
      end
    end)

    it("winds both triangles of every quad the right way round, on either side, a boundary fully down (review 2)",
      function()
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, phase in ipairs({ "Open", "Close" }) do
            local run = magma:Begin(panelOn(side), phase)
            for at = 0.01, 1.3, 0.01 do
              run:Draw(at)
              for _, t in ipairs(run.taken) do
                if t:IsShown() then assert.is_true(bothRound(t), string.format("%s %s %.2f", side, phase, at)) end
              end
            end
            run:Release()
          end
        end
      end)

    it("refuses a mote that falls (review 3)", function()
      local s = copy(MAGMA)
      s.Close.Smoke.Rise = -110
      assert.is_true(has(magma:Check(s), "Panel.Magma.Close.Smoke.Rise: no less than nothing"))
    end)

    it("shows no spark or steam below the lava's front as it pours (review 4)", function()
      local s = copy(MAGMA)
      s.Open.Sparks.Born = { 0, 0.2 }
      theme(s)
      local run = magma:Begin(panelOn(), "Open")
      local seen = 0
      for at = 0.01, 0.3, 0.01 do
        run:Unfold(at)
        local front = T - 600 * smoothstep(0, 0.3, at)
        for _, m in ipairs(run.sparks) do
          if m.texture:IsShown() then
            seen = seen + 1
            local _, _, b = box(m.texture)
            assert.is_true(b >= front - 1e-6, string.format("%.2f %g %g", at, b, front))
          end
        end
      end
      assert.is_true(seen > 0)
      run:Release()
    end)

    it("draws a close's motes and rim at the panel's strength (review 5)", function()
      local run = magma:Begin(panelOn("RIGHT", 1, 0.5), "Close")
      local m, e = run.smoke[1], run.embers[1]
      run:Raise(m.born + 0.2)
      assert.is_true(near(alpha(m.texture), 0.5 * math.sin(math.pi * 0.5)))
      run:Raise(e.born + 0.15)
      assert.is_true(near(alpha(e.texture), 0.5 * math.sin(math.pi * 0.5)))
      run:Raise(0.5)
      for _, col in ipairs(run.columns) do
        if col.rim:IsShown() then assert.is_true(near(alpha(col.rim), 0.5)) end
      end
      run:Release()
    end)

    it("loads art that tiles the body repeating, and light clamped (review 5)", function()
      local open = magma:Begin(panelOn(), "Open")
      local c = open.cells[1]
      for _, t in ipairs({ c.lava, c.crust, c.cracks }) do
        assert.are.equal("REPEAT", t._wrapH)
        assert.are.equal("REPEAT", t._wrapV)
      end
      assert.are.equal("CLAMP", open.lip._wrapH)
      open:Release()
      local close = magma:Begin(panelOn(), "Close")
      local col = close.columns[1]
      assert.are.equal("REPEAT", col.texture._wrapV)
      assert.are.equal("CLAMP", col.heat._wrapV)
      assert.are.equal("CLAMP", col.rim._wrapV)
      assert.are.equal("CLAMP", close.pool._wrapH)
      close:Release()
    end)

    it("counts the drips' Life in the close's clear time (review 5)", function()
      local s = copy(MAGMA)
      s.Close.Pool, s.Close.Smoke, s.Close.Embers = nil, nil, nil
      theme(s)
      assert.is_true(near(magma:ClearTime("Close"), 1.1), magma:ClearTime("Close"))
    end)

    it("lays the rim's art down from its top on both its sides (review 5)", function()
      local run = magma:Begin(panelOn(), "Close")
      run:Raise(0.5)
      for _, col in ipairs(run.columns) do
        if col.rim:IsShown() then
          local c = corners(col.rim)
          local uv = { col.rim:GetTexCoord() }
          assert.is_true(near(uv[2], 0) and near(uv[6], 0))
          assert.is_true(near(uv[4], (c[1][2] - c[2][2]) / 30) and near(uv[8], (c[3][2] - c[4][2]) / 30))
        end
      end
      run:Release()
    end)
  end)

  describe("runs", function()
    it("gives every texture back to the pool on Release, once", function()
      local run = magma:Begin(panelOn(), "Close")
      local n = #run.taken
      local before = #magma.pool
      run:Raise(0.6)
      run:Release()
      assert.are.equal(before + n, #magma.pool)
      run:Release()
      assert.are.equal(before + n, #magma.pool)
    end)

    it("gives back what it took when its Begin fails part way", function()
      local s = copy(MAGMA)
      s.Close.Embers.Colors = { "NoSuchColor" }
      theme(s)
      local function out()
        local pooled, n = {}, 0
        for _, t in ipairs(magma.pool) do pooled[t] = true end
        for _, r in ipairs({ magma:Layer():GetRegions() }) do
          if not pooled[r] then n = n + 1 end
        end
        return n
      end
      local before = out()
      assert.is_false(pcall(magma.Begin, magma, panelOn(), "Close"))
      assert.are.equal(before, out())
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = magma:Begin(panel, "Close")
      run:Linger(0.3)
      local other = magma:Begin(panelOn(), "Close")
      other:Linger(0.3)
      magma:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(magma.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      magma.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = magma:Begin(panelOn(), "Close")
      local good = magma:Begin(panelOn(), "Close")
      bad:Linger(0.3)
      good:Linger(0.3)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(magma.living[good] == true)
      magma.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = magma:Begin(panelOn(), "Close")
      run:Linger(0.3)
      magma:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)

  -- The bank: a full bag docked at the screen's left edge has its fill (panel.fill, which BetterBags tiles with
  -- Panel.Fill) reaching past the body's edge (BetterBags next/panel.lua panelProto:FillRect), and the client tiles the
  -- fill's art from the fill's own top left: what carries the body's art tiles from there too, or it jumps at the
  -- handover. Without a FillRect (or one that says nil) it tiles from the body's corner.
  describe("on the bank", function()
    it("tiles the columns from where the panel's own fill starts (its FillRect: past a docked body's edge), "
      .. "else from the body's corner", function()
      for _, side in ipairs({ "LEFT", "RIGHT" }) do
        for _, phase in ipairs({ "Close" }) do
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
            local run = magma:Begin(panel, phase)
            local function body()
              local out = {}
              run:Raise(0.12)
              for _, col in ipairs(run.columns) do table.insert(out, col.texture) end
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
