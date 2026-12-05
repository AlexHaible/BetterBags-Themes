-- scrap_spec.lua -- ns.Scrap (themes/next/Scrap.lua): a Next theme's panel booting up under a holographic scan and a
-- HUD, and taken apart by little robot arms and fed into a scrap compactor as it closes (Panel.Scrap; the Races -
-- Mechagnome theme; asked: "maybe open is a holographic scan-line booting the window up with a HUD, and close is it
-- being disassembled by little robot arms and fed into a scrap compactor?"). Opening, a scan line sweeps down the body
-- leaving a wireframe hologram behind it, a second pass renders the body's own art over the wireframe, HUD brackets lock
-- on from the middle out to the corners, a loading bar fills in steps and data bits rise; the panel shows under it all
-- and it fades. Closing, the body turns to plates of its own art, bolted at their corners; arms on rails down both sides
-- unbolt each plate in turn (the bolts popping off), carry it shrunk to the side and drop it into a bin along the bottom;
-- the bin's rams crush the scrap into a cube, sparks flying, the cube drops out through the bottom and the machinery fades.
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Scrap.lua"))("BetterBags-Themes", ns)
local scrap = ns.Scrap

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

local SCRAP = {
  Open = {
    Reveal = { 0.6, 0.85 },
    Away = { 0.85, 0.95 },
    Scan = { Texture = "Scan", Color = "White", Height = 40, Sweep = { 0.05, 0.3 } },
    Holo = { Texture = "Holo", Color = "Cyan", Alpha = 0.5, Tile = 100, Shimmer = { 0.2, 2 } },
    Render = { Texture = "Body", Color = "White", Tile = 200, Sweep = { 0.25, 0.55 }, Line = 0.5 },
    Hud = { Texture = "Bracket", Color = "Cyan", Size = 30, Time = { 0.05, 0.3 } },
    Load = { Texture = "Bar", Color = "Cyan", Track = "Navy", Height = 8, Inset = 40, Y = 20, Time = { 0.1, 0.6 },
      Steps = 10 },
    Bits = { Texture = "Bit", Colors = { "Cyan" }, Count = 6, Size = { 4, 8 }, Born = { 0.1, 0.5 }, Life = 0.3,
      Rise = 100 },
  },
  Close = {
    Hide = 0.3,
    Vanish = { 0.12, 0.28 },
    Away = { 1.6, 1.8 },
    Plates = { Texture = "Body", Color = "White", Tile = 200, Across = 4, Down = 3, In = { 0.04, 0.12 }, Edge = "Seam",
      EdgeColor = "Amber", Pry = 0.05 },
    Bolts = { Texture = "Bolt", Color = "White", Size = 8, Inset = 6, Life = 0.3, Fly = 40, Spin = 360 },
    Arms = { Texture = "Strut", Claw = "Claw", Rail = "Rail", Color = "White", RailWidth = 20, Width = 8, ClawSize = 24,
      Count = 2, Tile = 80, In = { 0.1, 0.3 }, Take = { 0.3, 0.9 }, Each = 0.1, Reach = 0.4, Grab = 0.2, Carry = 0.3,
      Tilt = 20, Fall = 0.2 },
    Compactor = { Texture = "Bin", Color = "White", Height = 60, Tile = 120, Jaw = "Jaw", JawWidth = 16,
      Crush = { 1.1, 1.4 }, Strokes = 3, Cube = "Cube", CubeSize = 40, Eject = { 1.4, 1.7 } },
    Sparks = { Texture = "Spark", Colors = { "Amber" }, BlendMode = "ADD", Count = 6, Size = { 4, 8 },
      Born = { 1.1, 1.4 }, Life = 0.2, Rise = 150 },
  },
}

local OPEN_CLEAR, CLOSE_CLEAR = 0.95, 1.8
-- The body: left 1000, top 900, 400 x 600 (to 300), its middle 1200, 600.
local L, T, B, R, CX, CY = 1000, 900, 300, 1400, 1200, 600
local WHITE, CYAN, NAVY, AMBER = { 1, 1, 1, 1 }, { 0.3, 0.8, 1, 1 }, { 0.1, 0.2, 0.4, 1 }, { 1, 0.6, 0.2, 1 }
-- The plates: 100 x 200, their middles at 1050 + 100 (i - 1) across and 800, 600, 400 down; carried at 0.3 (30 x 60),
-- half their diagonal 33.541; the bin 60 tall (to 360).
local HD = 0.5 * math.sqrt(30 * 30 + 60 * 60)
local BIN_TOP = B + 60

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
  local x, y = 0, 0
  for _, p in ipairs(corners(t)) do
    x, y = x + p[1] / 4, y + p[2] / 4
  end
  return x, y
end

local function alpha(t)
  return (select(4, t:GetVertexColor()))
end

local function color(t)
  return { t:GetVertexColor() }
end

local function dist(p, q)
  return math.sqrt((p[1] - q[1]) ^ 2 + (p[2] - q[2]) ^ 2)
end

-- Both triangles the client draws, UL LL UR and LR UR LL, each wound the same way.
local function bothRound(t)
  local c = corners(t)
  local function cross(o, p, q)
    return (p[1] - o[1]) * (q[2] - o[2]) - (p[2] - o[2]) * (q[1] - o[1])
  end
  return cross(c[1], c[2], c[3]) >= -1e-6 and cross(c[4], c[3], c[2]) >= -1e-6
end

describe("ns.Scrap", function()
  local savedRandom

  local function theme(spec)
    UseNextTheme({
      Palette = { White = WHITE, Cyan = CYAN, Navy = NAVY, Amber = AMBER },
      Textures = { Scan = "scan.png", Holo = "holo.png", Body = "body.png", Bracket = "bracket.png", Bar = "bar.png",
        Bit = "bit.png", Seam = "seam.png", Bolt = "bolt.png", Strut = "strut.png", Claw = "claw.png", Rail = "rail.png",
        Bin = "bin.png", Jaw = "jaw.png", Cube = "cube.png", Spark = "spark.png" },
      Panel = { Scrap = spec },
    })
  end

  local function panelOn(side, scale, strength)
    local s = scale or 1
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, 600 * s, 400 * s, s end,
      frame = strength and { GetAlpha = function() return strength end } or nil }
  end

  local function driver()
    return scrap:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded()
    local seed = 11
    scrap.Random = function()
      seed = (seed * 16807) % 2147483647
      return seed / 2147483647
    end
  end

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

  -- Every corner of every shown quad inside the body (h x w from 1000, 900), every quad wound both ways alike.
  local function inside(run, h, w, what)
    for _, t in ipairs(run.taken) do
      if t:IsShown() then
        for _, p in ipairs(corners(t)) do
          assert.is_true(p[1] >= L - 1e-6 and p[1] <= L + w + 1e-6 and p[2] >= T - h - 1e-6 and p[2] <= T + 1e-6,
            string.format("%s %s at %.3f, %.3f", what, tostring(t:GetTexture()), p[1], p[2]))
        end
        assert.is_true(bothRound(t), what .. " " .. tostring(t:GetTexture()))
      end
    end
  end

  -- The plate in row j, column i (from the body's left as given).
  local function plate(run, i, j)
    return run.plates[(j - 1) * 4 + i]
  end

  before_each(function()
    savedRandom = scrap.Random
    seeded()
    scrap:Init()
    theme(copy(SCRAP))
  end)

  after_each(function()
    scrap:Init()
    scrap.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Scrap.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Scrap)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Scrap.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Scrap }, with.PanelEngines)
    end)
  end)

  describe("Check", function()
    it("finds nothing wrong with a whole scrap", function()
      assert.are.same({}, scrap:Check(copy(SCRAP)))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(SCRAP)
      s.Open.Scan.Colour = "White"
      s.Close.Arms.Elbow = 1
      s.Close.Compactor = 4
      local problems = scrap:Check(s)
      assert.is_true(has(problems, "Panel.Scrap.Open.Scan.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Scrap.Close.Arms.Elbow: no such part"))
      assert.is_true(has(problems, "Panel.Scrap.Close.Compactor: a table"))
    end)

    it("needs a Reveal inside the bank's second, a Hide, and the panel faded out by it", function()
      local s = copy(SCRAP)
      s.Open.Reveal = { 0.6, 1.2 }
      s.Close.Hide = nil
      local problems = scrap:Check(s)
      assert.is_true(has(problems, "Panel.Scrap.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Scrap.Close.Hide: more than nothing"))
      s = copy(SCRAP)
      s.Close.Vanish = { 0.1, 0.5 }
      assert.is_true(has(scrap:Check(s), "Panel.Scrap.Close.Vanish: ends by Hide"))
    end)

    it("needs every window, range, count, share and size a run reads", function()
      local s = copy(SCRAP)
      s.Open.Scan.Height = 0
      s.Open.Holo.Shimmer = { 1.5, 2 }
      s.Open.Render.Line = 2
      s.Open.Hud.Size = 0
      s.Open.Load.Steps = 2.5
      s.Open.Load.Track = 3
      s.Open.Load.Height = 0
      s.Open.Bits.Rise = -1
      s.Close.Plates.Across = 0
      s.Close.Plates.Down = 1.5
      s.Close.Plates.Pry = 1.5
      s.Close.Bolts.Life = 0
      s.Close.Arms.Count = 3
      s.Close.Arms.Reach = 0
      s.Close.Arms.Carry = 0
      s.Close.Arms.Fall = 0
      s.Close.Arms.Take = { 0.9, 0.3 }
      s.Close.Compactor.Strokes = 0
      s.Close.Compactor.CubeSize = 0
      s.Close.Sparks.Colors = { 3 }
      local problems = scrap:Check(s)
      assert.is_true(has(problems, "Panel.Scrap.Open.Scan.Height: more than nothing"))
      assert.is_true(has(problems, "Panel.Scrap.Open.Holo.Shimmer: how deep (0 to 1) and how many a second (0 to 3)"))
      assert.is_true(has(problems, "Panel.Scrap.Open.Render.Line: from 0 to 1"))
      assert.is_true(has(problems, "Panel.Scrap.Open.Hud.Size: more than nothing"))
      assert.is_true(has(problems, "Panel.Scrap.Open.Load.Steps: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Scrap.Open.Load.Track: a palette name"))
      assert.is_true(has(problems, "Panel.Scrap.Open.Load.Height: more than nothing"))
      assert.is_true(has(problems, "Panel.Scrap.Open.Bits.Rise: no less than nothing"))
      assert.is_true(has(problems, "Panel.Scrap.Close.Plates.Across: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Scrap.Close.Plates.Down: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Scrap.Close.Plates.Pry: from 0 to 1"))
      assert.is_true(has(problems, "Panel.Scrap.Close.Bolts.Life: more than nothing"))
      assert.is_true(has(problems, "Panel.Scrap.Close.Arms.Count: 1 or 2"))
      assert.is_true(has(problems, "Panel.Scrap.Close.Arms.Reach: more than nothing"))
      assert.is_true(has(problems, "Panel.Scrap.Close.Arms.Carry: more than nothing, 1 at most"))
      assert.is_true(has(problems, "Panel.Scrap.Close.Arms.Fall: more than nothing"))
      assert.is_true(has(problems, "Panel.Scrap.Close.Arms.Take: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Scrap.Close.Compactor.Strokes: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Scrap.Close.Compactor.CubeSize: more than nothing"))
      assert.is_true(has(problems, "Panel.Scrap.Close.Sparks.Colors: palette names"))
    end)

    it("refuses a shimmer faster than three a second: a shimmer, never a strobe", function()
      local s = copy(SCRAP)
      s.Open.Holo.Shimmer = { 0.2, 3.5 }
      assert.is_true(has(scrap:Check(s), "Panel.Scrap.Open.Holo.Shimmer"))
      s.Open.Holo.Shimmer = { 0.2, 3 }
      assert.are.same({}, scrap:Check(s))
    end)

    it("needs the part each part belongs to", function()
      local s = copy(SCRAP)
      s.Open.Scan = nil
      assert.is_true(has(scrap:Check(s), "Panel.Scrap.Open.Holo: needs Scan"))
      s = copy(SCRAP)
      s.Close.Plates = nil
      local problems = scrap:Check(s)
      assert.is_true(has(problems, "Panel.Scrap.Close.Arms: needs Plates"))
      assert.is_true(has(problems, "Panel.Scrap.Close.Bolts: needs Plates"))
      s = copy(SCRAP)
      s.Close.Arms = nil
      problems = scrap:Check(s)
      assert.is_true(has(problems, "Panel.Scrap.Close.Plates: needs Arms"))
      assert.is_true(has(problems, "Panel.Scrap.Close.Compactor: needs Arms"))
      s = copy(SCRAP)
      s.Close.Compactor = nil
      problems = scrap:Check(s)
      assert.is_true(has(problems, "Panel.Scrap.Close.Arms: needs Compactor"))
      assert.is_true(has(problems, "Panel.Scrap.Close.Sparks: needs Compactor"))
    end)

    it("needs the hologram drawn whole before the panel shows, and there until it has", function()
      local s = copy(SCRAP)
      s.Open.Scan.Sweep = { 0.05, 0.7 }
      assert.is_true(has(scrap:Check(s), "Panel.Scrap.Open.Scan.Sweep: ends by Reveal's start"))
      s = copy(SCRAP)
      s.Open.Render.Sweep = { 0.25, 0.7 }
      assert.is_true(has(scrap:Check(s), "Panel.Scrap.Open.Render.Sweep: ends by Reveal's start"))
      s = copy(SCRAP)
      s.Open.Load.Time = { 0.1, 0.9 }
      assert.is_true(has(scrap:Check(s), "Panel.Scrap.Open.Load.Time: ends by Reveal's end"))
      s = copy(SCRAP)
      s.Open.Hud.Time = { 0.1, 0.9 }
      assert.is_true(has(scrap:Check(s), "Panel.Scrap.Open.Hud.Time: ends by Reveal's end"))
      s = copy(SCRAP)
      s.Open.Away = { 0.7, 0.9 }
      assert.is_true(has(scrap:Check(s), "Panel.Scrap.Open.Away: from no earlier than Reveal's end"))
      s = copy(SCRAP)
      s.Open.Away = nil
      assert.is_true(has(scrap:Check(s), "Panel.Scrap.Open.Away: two numbers, the first earlier"))
    end)

    it("needs the plates over the panel before it fades, each arm's picks fitting its Take, the bin after the last",
      function()
        local s = copy(SCRAP)
        s.Close.Plates.In = { 0.1, 0.2 }
        assert.is_true(has(scrap:Check(s), "Panel.Scrap.Close.Plates.In: up by Vanish's start"))
        s = copy(SCRAP)
        s.Close.Arms.Take = { 0.1, 0.9 }
        assert.is_true(has(scrap:Check(s), "Panel.Scrap.Close.Arms.Take: from no earlier than the plates' In end and "
          .. "the arms' In end"))
        s = copy(SCRAP)
        s.Close.Arms.Each = 0.11
        assert.is_true(has(scrap:Check(s), "Panel.Scrap.Close.Arms.Each: 0.1 at most"))
        s = copy(SCRAP)
        s.Close.Arms.Count = 1
        s.Close.Arms.Each = 0.06
        assert.is_true(has(scrap:Check(s), "Panel.Scrap.Close.Arms.Each: 0.05 at most"))
        s = copy(SCRAP)
        s.Close.Arms.Reach, s.Close.Arms.Grab = 0.6, 0.4
        assert.is_true(has(scrap:Check(s), "Panel.Scrap.Close.Arms.Grab: Reach and Grab together less than 1"))
        s = copy(SCRAP)
        s.Close.Compactor.Crush = { 1.0, 1.4 }
        assert.is_true(has(scrap:Check(s), "Panel.Scrap.Close.Compactor.Crush: from no earlier than the last plate "
          .. "has fallen (1.1)"))
        s = copy(SCRAP)
        s.Close.Compactor.Eject = { 1.3, 1.7 }
        assert.is_true(has(scrap:Check(s), "Panel.Scrap.Close.Compactor.Eject: from no earlier than Crush's end"))
        s = copy(SCRAP)
        s.Close.Away = { 1.3, 1.8 }
        assert.is_true(has(scrap:Check(s), "Panel.Scrap.Close.Away: from no earlier than Crush's end"))
        s = copy(SCRAP)
        s.Close.Away = nil
        assert.is_true(has(scrap:Check(s), "Panel.Scrap.Close.Away: two numbers, the first earlier"))
      end)

    it("needs art for every part it draws", function()
      local s = copy(SCRAP)
      local paths = { "Open.Scan", "Open.Holo", "Open.Render", "Open.Hud", "Open.Load", "Open.Bits", "Close.Plates",
        "Close.Bolts", "Close.Arms", "Close.Compactor", "Close.Sparks" }
      for _, path in ipairs(paths) do
        local phase, part = path:match("(%a+)%.(%a+)")
        s[phase][part].Texture = nil
      end
      s.Close.Arms.Claw, s.Close.Arms.Rail = nil, nil
      s.Close.Compactor.Jaw, s.Close.Compactor.Cube = nil, nil
      local problems = scrap:Check(s)
      for _, path in ipairs(paths) do
        assert.is_true(has(problems, "Panel.Scrap." .. path .. ".Texture: a texture"), path)
      end
      for _, path in ipairs({ "Close.Arms.Claw", "Close.Arms.Rail", "Close.Compactor.Jaw", "Close.Compactor.Cube" }) do
        assert.is_true(has(problems, "Panel.Scrap." .. path .. ": a texture"), path)
      end
    end)

    it("takes a scrap with only the parts it has", function()
      assert.are.same({}, scrap:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3, Vanish = { 0, 0.3 } } }))
    end)

    it("finds nothing wrong with the scrap of any theme the addon ships, its palette names all there", function()
      local sonataNext = FreshNextThemes()
      local loader = dofile("tools/next_theme_check/themes.lua")
      local keys = loader.Load()
      local checked = {}
      for _, key in ipairs(keys) do
        local resolved = sonataNext:Resolve(key)
        local P = resolved.Panel and resolved.Panel.Scrap
        if P ~= nil then
          table.insert(checked, key)
          assert.are.same({}, scrap:Check(P), key)
          local names = {}
          local O, C = P.Open or {}, P.Close or {}
          for _, M in ipairs({ O.Bits, C.Sparks }) do
            for _, n in ipairs(M and M.Colors or {}) do table.insert(names, n) end
          end
          if O.Load and O.Load.Track then table.insert(names, O.Load.Track) end
          if C.Plates and C.Plates.EdgeColor then table.insert(names, C.Plates.EdgeColor) end
          for _, n in ipairs(names) do
            assert.is_not_nil(resolved.Palette[n], key .. " names no color " .. n)
          end
        end
      end
      print("themes with a scrap: " .. (#checked > 0 and table.concat(checked, ", ") or "none yet"))
      FreshNextThemes()
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(scrap:Spec())
      assert.is_false(scrap:Opens())
      assert.is_false(scrap:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.are.equal(0.85, scrap:OpenTime())
      assert.are.equal(0.85, scrap:OpenLock())
      assert.are.equal(0.3, scrap:CloseTime())
    end)

    it("knows when each phase's last part has gone", function()
      assert.is_true(near(scrap:ClearTime("Open"), OPEN_CLEAR), scrap:ClearTime("Open"))
      assert.is_true(near(scrap:ClearTime("Close"), CLOSE_CLEAR), scrap:ClearTime("Close"))
      local s = copy(SCRAP)
      s.Open.Holo, s.Open.Render, s.Open.Hud, s.Open.Load, s.Open.Away = nil, nil, nil, nil, nil
      theme(s)
      assert.is_true(near(scrap:ClearTime("Open"), 0.85), scrap:ClearTime("Open"))
      s.Open.Reveal = { 0.1, 0.2 }
      theme(s)
      -- The bits' last born at 0.5, living 0.3.
      assert.is_true(near(scrap:ClearTime("Open"), 0.8), scrap:ClearTime("Open"))
      s = copy(SCRAP)
      s.Close.Away, s.Close.Compactor.Eject = { 1.4, 1.5 }, { 1.4, 1.45 }
      s.Close.Sparks.Born = { 1.1, 1.2 }
      s.Close.Bolts.Life = 0.7
      theme(s)
      -- The last plate grabbed at 0.84, its bolts flying 0.7.
      assert.is_true(near(scrap:ClearTime("Close"), 1.54), scrap:ClearTime("Close"))
      s.Close = { Hide = 0.3, Vanish = { 0, 0.3 } }
      theme(s)
      assert.is_true(near(scrap:ClearTime("Close"), 0.3), scrap:ClearTime("Close"))
    end)

    it("lists in its key tables every key the test scrap gives", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      local O, C = SCRAP.Open, SCRAP.Close
      each(SCRAP, scrap.KEYS, "Scrap")
      each(O, scrap.OPEN_KEYS, "Open")
      each(O.Scan, scrap.SCAN_KEYS, "Scan")
      each(O.Holo, scrap.HOLO_KEYS, "Holo")
      each(O.Render, scrap.RENDER_KEYS, "Render")
      each(O.Hud, scrap.HUD_KEYS, "Hud")
      each(O.Load, scrap.LOAD_KEYS, "Load")
      each(O.Bits, scrap.MOTES_KEYS, "Bits")
      each(C, scrap.CLOSE_KEYS, "Close")
      each(C.Plates, scrap.PLATES_KEYS, "Plates")
      each(C.Bolts, scrap.BOLTS_KEYS, "Bolts")
      each(C.Arms, scrap.ARMS_KEYS, "Arms")
      each(C.Compactor, scrap.COMPACTOR_KEYS, "Compactor")
      each(C.Sparks, scrap.MOTES_KEYS, "Sparks")
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels, taking no mouse", function()
      local layer = scrap:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(31, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = scrap:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(scrap:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("booting up under a scan", function()
    local function front(t)
      return T - 600 * smoothstep(0.05, 0.3, t)
    end

    local function renderFront(t)
      return math.max(T - 600 * smoothstep(0.25, 0.55, t), front(t))
    end

    it("shows the panel over its Reveal, none before", function()
      local run = scrap:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.3))
      assert.is_true(near(run:Unfold(0.7), smoothstep(0.6, 0.85, 0.7)))
      assert.are.equal(1, run:Unfold(0.85))
      run:Release()
    end)

    it("sweeps its scan line down the body, Height tall about its front, cut at the body, only while it sweeps",
      function()
        local run = scrap:Begin(panelOn(), "Open")
        run:Unfold(0.05)
        assert.is_false(run.scan:IsShown())
        run:Unfold(0.15)
        local l, r, b, tp = box(run.scan)
        assert.is_true(near(l, L) and near(r, R))
        assert.is_true(near(b, front(0.15) - 20) and near(tp, front(0.15) + 20), b .. " " .. tp)
        local uv = { run.scan:GetTexCoord() }
        assert.is_true(near(uv[2], 0) and near(uv[4], 1))
        -- Just begun: only its lower half shows under the body's top, its art cut to match.
        run:Unfold(0.0501)
        l, r, b, tp = box(run.scan)
        assert.is_true(near(l, L) and near(r, R) and b < tp and near(tp, T, 0.01))
        uv = { run.scan:GetTexCoord() }
        assert.is_true(near(uv[2], (front(0.0501) + 20 - T) / 40, 1e-6))
        run:Unfold(0.3)
        assert.is_false(run.scan:IsShown())
        run:Release()
      end)

    it("leaves the wireframe behind the scan, from the render's front down to the scan's, tiled from the top left",
      function()
        local run = scrap:Begin(panelOn(), "Open")
        run:Unfold(0.15)
        local l, r, b, tp = box(run.holo)
        assert.is_true(near(l, L) and near(r, R) and near(tp, T) and near(b, front(0.15)), b .. " " .. tp)
        local uv = { run.holo:GetTexCoord() }
        assert.is_true(near(uv[1], 0) and near(uv[2], 0))
        assert.is_true(near(uv[5], 4) and near(uv[4], (T - front(0.15)) / 100))
        run:Unfold(0.4)
        l, r, b, tp = box(run.holo)
        assert.is_true(near(l, L) and near(r, R) and near(tp, renderFront(0.4)) and near(b, B), b .. " " .. tp)
        run:Unfold(0.56)
        assert.is_false(run.holo:IsShown())
        run:Release()
      end)

    it("shimmers the wireframe smoothly, never below 1 - depth of its strength", function()
      local run = scrap:Begin(panelOn(), "Open")
      local least, most = math.huge, -math.huge
      for at = 0.06, 0.3, 0.01 do
        run:Unfold(at)
        local a = alpha(run.holo)
        local expect = 0.5 * (1 - 0.2 * (0.5 + 0.5 * math.sin(2 * math.pi * 2 * at)))
        assert.is_true(near(a, expect), at .. " " .. a)
        least, most = math.min(least, a), math.max(most, a)
      end
      assert.is_true(least >= 0.4 - 1e-6 and most <= 0.5 + 1e-6 and most - least > 0.05)
      run:Release()
    end)

    it("renders the body's own art from the top down behind its second pass, never past the scan", function()
      local run = scrap:Begin(panelOn(), "Open")
      run:Unfold(0.25)
      assert.is_false(run.render:IsShown())
      run:Unfold(0.4)
      local l, r, b, tp = box(run.render)
      assert.is_true(near(tp, T) and near(b, renderFront(0.4)) and near(l, L) and near(r, R))
      local uv = { run.render:GetTexCoord() }
      assert.is_true(near(uv[5], 2) and near(uv[4], (T - renderFront(0.4)) / 200))
      -- Its line: the scan's art at half its strength, while it sweeps.
      assert.is_true(run.renderLine:IsShown())
      local _, _, lb, lt = box(run.renderLine)
      assert.is_true(near((lb + lt) / 2, renderFront(0.4)))
      assert.is_true(near(alpha(run.renderLine), 0.5))
      run:Unfold(0.6)
      _, _, b = box(run.render)
      assert.is_true(near(b, B))
      assert.is_false(run.renderLine:IsShown())
      -- A render sweeping faster than the scan stays behind it.
      local s = copy(SCRAP)
      s.Open.Render.Sweep = { 0.06, 0.1 }
      theme(s)
      local fast = scrap:Begin(panelOn(), "Open")
      fast:Unfold(0.12)
      _, _, b = box(fast.render)
      assert.is_true(near(b, front(0.12)))
      fast:Release()
      run:Release()
    end)

    it("locks its HUD brackets on from the middle out to the corners, each its corner's art", function()
      local run = scrap:Begin(panelOn(), "Open")
      run:Unfold(0.05)
      for _, t in ipairs(run.hud) do assert.is_false(t:IsShown()) end
      run:Unfold(0.06)
      local l, r, b, tp = box(run.hud[1])
      local e = smoothstep(0.05, 0.3, 0.06)
      local ex, ey = 30 + 170 * e, 30 + 270 * e
      assert.is_true(near(l, CX - ex) and near(r, CX - ex + 30) and near(tp, CY + ey) and near(b, CY + ey - 30))
      run:Unfold(0.3)
      local want = { { L, T, 0, 0 }, { R - 30, T, 1, 0 }, { L, B + 30, 0, 1 }, { R - 30, B + 30, 1, 1 } }
      for k, t in ipairs(run.hud) do
        l, r, b, tp = box(t)
        assert.is_true(near(l, want[k][1]) and near(tp, want[k][2]) and near(r - l, 30) and near(tp - b, 30), k)
        local uv = { t:GetTexCoord() }
        assert.is_true(near(uv[1], want[k][3]) and near(uv[2], want[k][4]), k)
        assert.is_true(near(alpha(t), 1), k)
      end
      run:Release()
    end)

    it("fills its loading bar in steps from the inner side, its track behind it", function()
      local run = scrap:Begin(panelOn(), "Open")
      run:Unfold(0.1)
      assert.is_false(run.fill:IsShown())
      local function fillWidth(at)
        run:Unfold(at)
        if not run.fill:IsShown() then return 0 end
        local l, r = box(run.fill)
        assert.is_true(near(l, L + 40))
        return r - l
      end
      for _, at in ipairs({ 0.2, 0.3, 0.45, 0.55 }) do
        local p = math.floor(smoothstep(0.1, 0.6, at) * 10 + 1e-9) / 10
        assert.is_true(near(fillWidth(at), 320 * p), at)
      end
      run:Unfold(0.6)
      local l, r, b, tp = box(run.track)
      assert.is_true(near(l, L + 40) and near(r, R - 40) and near(b, B + 20) and near(tp, B + 28))
      assert.is_true(near(fillWidth(0.6), 320))
      local c = color(run.track)
      assert.is_true(near(c[1], NAVY[1]) and near(c[3], NAVY[3]))
      run:Release()
      local left = scrap:Begin(panelOn("LEFT"), "Open")
      left:Unfold(0.3)
      local _, rr = box(left.fill)
      assert.is_true(near(rr, R - 40))
      left:Release()
    end)

    it("lets data bits rise only where the scan has passed", function()
      local run = scrap:Begin(panelOn(), "Open")
      local seen = 0
      for at = 0.1, 0.6, 0.02 do
        run:Unfold(at)
        for _, m in ipairs(run.bits) do
          if m.texture:IsShown() then
            seen = seen + 1
            local _, _, b = box(m.texture)
            assert.is_true(b >= front(at) - 1e-6, at)
          end
        end
      end
      assert.is_true(seen > 0)
      run:Release()
    end)

    it("fades the hologram, the HUD and the bar over Away, the panel shown under them", function()
      local run = scrap:Begin(panelOn(), "Open")
      run:Unfold(0.9)
      local away = 1 - smoothstep(0.85, 0.95, 0.9)
      assert.is_true(near(alpha(run.render), away))
      assert.is_true(near(alpha(run.hud[1]), away))
      assert.is_true(near(alpha(run.fill), away))
      run:Unfold(0.95)
      for _, t in ipairs(run.taken) do assert.is_false(t:IsShown()) end
      run:Release()
    end)

    it("stays inside the body, every quad the right way round, on either side and at a scale", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, s in ipairs({ 1, 0.5 }) do
          local run = scrap:Begin(panelOn(side, s), "Open")
          for at = 0, 0.95, 0.01 do
            run:Unfold(at)
            inside(run, 600 * s, 400 * s, side .. " " .. s .. " " .. at)
          end
          run:Release()
        end
      end
    end)

    it("draws the mirror image on a panel on the left of the screen", function()
      for _, at in ipairs({ 0.15, 0.4, 0.7 }) do
        seeded()
        local right = scrap:Begin(panelOn("RIGHT"), "Open")
        right:Unfold(at)
        seeded()
        local left = scrap:Begin(panelOn("LEFT"), "Open")
        left:Unfold(at)
        assert.are.same(shapes(right), shapes(left, true))
        right:Release()
        left:Release()
      end
    end)
  end)

  describe("taken apart and fed into the compactor", function()
    it("fades the panel over Vanish and hides it at Hide", function()
      local run = scrap:Begin(panelOn(), "Close")
      assert.are.equal(1, run:Raise(0.1))
      assert.is_true(near(run:Raise(0.2), 1 - smoothstep(0.12, 0.28, 0.2)))
      assert.are.equal(0, run:Raise(0.3))
      run:Release()
    end)

    it("turns the body to plates of its own art over In, tiling it exactly, bolted at their corners", function()
      local run = scrap:Begin(panelOn(), "Close")
      run:Raise(0.04)
      assert.is_false(plate(run, 1, 1).texture:IsShown())
      run:Raise(0.12)
      for j = 1, 3 do
        for i = 1, 4 do
          local p = plate(run, i, j)
          local l, r, b, tp = box(p.texture)
          assert.is_true(near(l, L + 100 * (i - 1)) and near(r, L + 100 * i), i .. j)
          assert.is_true(near(tp, T - 200 * (j - 1)) and near(b, T - 200 * j), i .. j)
          local uv = { p.texture:GetTexCoord() }
          assert.is_true(near(uv[1], (i - 1) / 2) and near(uv[2], (j - 1)), i .. j)
          assert.is_true(near(alpha(p.texture), 1))
          assert.is_true(p.edge:IsShown())
          assert.is_true(near(color(p.edge)[3], AMBER[3]))
          for k, bolt in ipairs(p.bolts) do
            local bx, by = middle(bolt.texture)
            local wantX = (k == 1 or k == 3) and L + 100 * (i - 1) + 6 or L + 100 * i - 6
            local wantY = (k <= 2) and T - 200 * (j - 1) - 6 or T - 200 * j + 6
            assert.is_true(near(bx, wantX) and near(by, wantY), i .. j .. k)
          end
        end
      end
      run:Release()
    end)

    it("gives each arm its half of the plates, top row first, nearest its rail first, Take over their count apart",
      function()
        local run = scrap:Begin(panelOn(), "Close")
        local function at(i, j)
          return plate(run, i, j).start
        end
        local want = { { 1, 1, 0.3 }, { 2, 1, 0.4 }, { 1, 2, 0.5 }, { 2, 2, 0.6 }, { 1, 3, 0.7 }, { 2, 3, 0.8 },
          { 4, 1, 0.3 }, { 3, 1, 0.4 }, { 4, 2, 0.5 }, { 3, 2, 0.6 }, { 4, 3, 0.7 }, { 3, 3, 0.8 } }
        for _, w in ipairs(want) do
          assert.is_true(near(at(w[1], w[2]), w[3]), w[1] .. w[2] .. " " .. at(w[1], w[2]))
          assert.are.equal(w[1] <= 2 and 1 or 2, plate(run, w[1], w[2]).arm)
        end
        run:Release()
      end)

    it("reaches the claw to a plate, pries it loose as its bolts pop, carries it shrunk and tilted to its lane",
      function()
        local run = scrap:Begin(panelOn(), "Close")
        local p = plate(run, 1, 1)
        local arm = run.arms[1]
        run:Raise(0.34)
        assert.is_true(near(arm.claw.x, 1050) and near(arm.claw.y, 800))
        -- Its bolts at their place up to now, flying off from here.
        local bx = middle(p.bolts[1].texture)
        assert.is_true(near(bx, L + 6))
        run:Raise(0.36)
        local l, r, b, tp = box(p.texture)
        assert.is_true(near(r - l, 95) and near(tp - b, 190), r - l)
        assert.is_true(near((l + r) / 2, 1050) and near((b + tp) / 2, 800))
        run:Raise(0.4)
        local mx, my = middle(p.texture)
        assert.is_true(near(mx, 1020 + HD) and near(my, 800), mx .. " " .. my)
        local c = corners(p.texture)
        assert.is_true(near(dist(c[1], c[3]), 30) and near(dist(c[1], c[2]), 60))
        -- Tilted by Tilt, one way or the other.
        local angle = math.deg(math.atan2(c[3][2] - c[1][2], c[3][1] - c[1][1]))
        assert.is_true(near(math.abs(angle), 20, 1e-4), angle)
        assert.is_true(near(arm.claw.x, 1020 + HD) and near(arm.claw.y, 800))
        run:Release()
      end)

    it("pops its bolts off as it is grabbed, flying out from its middle, spinning and fading over their Life",
      function()
        local run = scrap:Begin(panelOn(), "Close")
        local bolt = plate(run, 2, 2).bolts[4]
        run:Raise(0.64)
        local bx, by = middle(bolt.texture)
        assert.is_true(near(bx, 1194) and near(by, 506))
        run:Raise(0.74)
        local d = 40 * (1 - (2 / 3) ^ 2)
        local n = math.sqrt(44 * 44 + 94 * 94)
        bx, by = middle(bolt.texture)
        assert.is_true(near(bx, 1194 + 44 / n * d) and near(by, 506 - 94 / n * d), bx .. " " .. by)
        assert.is_true(near(alpha(bolt.texture), 2 / 3))
        local c = corners(bolt.texture)
        assert.is_false(near(c[1][2], c[3][2], 1e-3), "turned")
        run:Raise(0.94)
        assert.is_false(bolt.texture:IsShown())
        run:Release()
      end)

    it("pries it loose over Grab and tilts it as it carries it, part way part way", function()
      local run = scrap:Begin(panelOn(), "Close")
      local p = plate(run, 1, 1)
      run:Raise(0.35)
      local l, r, b, tp = box(p.texture)
      assert.is_true(near(r - l, 97.5) and near(tp - b, 195), r - l)
      run:Raise(0.38)
      local c = corners(p.texture)
      local angle = math.deg(math.atan2(c[3][2] - c[1][2], c[3][1] - c[1][1]))
      assert.is_true(near(math.abs(angle), 10, 1e-4), angle)
      run:Release()
    end)

    it("drops it from its lane into the bin, faster and faster, gone once it has fallen", function()
      local run = scrap:Begin(panelOn(), "Close")
      local p = plate(run, 1, 1)
      -- Behind the bin's front, else no lower than its half diagonal over the body's bottom (the bin is 60, the plate's
      -- diagonal 67).
      local yEnd = math.max(BIN_TOP - HD, B + HD)
      run:Raise(0.5)
      local mx, my = middle(p.texture)
      assert.is_true(near(mx, 1020 + HD) and near(my, 800 - (800 - yEnd) * 0.25), my)
      run:Raise(0.601)
      assert.is_false(p.texture:IsShown())
      assert.is_false(p.edge:IsShown())
      run:Release()
    end)

    it("hangs its arm from a carriage on its rail at the claw's height, two struts of one length joined", function()
      local run = scrap:Begin(panelOn(), "Close")
      for at = 0.3, 0.9, 0.01 do
        run:Raise(at)
        for k, arm in ipairs(run.arms) do
          local railX = k == 1 and 1010 or 1390
          local S, E, C = arm.shoulder, arm.elbow, arm.claw
          assert.is_true(near(S.x, railX) and near(S.y, C.y), at)
          -- Each strut 0.55 of the farthest the arm reaches across (140 from its rail: 77).
          assert.is_true(near(dist({ S.x, S.y }, { E.x, E.y }), 77, 1e-6), at)
          assert.is_true(near(dist({ E.x, E.y }, { C.x, C.y }), 77, 1e-6), at)
          local mx, my = middle(arm.upper)
          assert.is_true(near(mx, (S.x + E.x) / 2) and near(my, (S.y + E.y) / 2), at)
          mx, my = middle(arm.lower)
          assert.is_true(near(mx, (E.x + C.x) / 2) and near(my, (E.y + C.y) / 2), at)
        end
      end
      run:Release()
    end)

    it("draws the claw open as it reaches and closed as it holds", function()
      local run = scrap:Begin(panelOn(), "Close")
      local arm = run.arms[1]
      run:Raise(0.32)
      local uv = { arm.hand:GetTexCoord() }
      local open = math.min(uv[1], uv[5])
      run:Raise(0.38)
      uv = { arm.hand:GetTexCoord() }
      local held = math.min(uv[1], uv[5])
      assert.is_true(near(open, 0) and near(held, 0.25), open .. " " .. held)
      run:Release()
    end)

    it("crushes the scrap in the bin in strokes, the mass squeezed between the rams into a cube", function()
      local run = scrap:Begin(panelOn(), "Close")
      run:Raise(1.0)
      local l, r, b, tp = box(run.bin)
      assert.is_true(near(l, L) and near(r, R) and near(b, B) and near(tp, BIN_TOP))
      assert.is_false(run.cube:IsShown())
      local deepest = 0
      for at = 1.1, 1.4, 0.005 do
        run:Raise(at)
        local _, inner = box(run.jaws[1])
        deepest = math.max(deepest, inner)
        local cl, cr = box(run.cube)
        local _, jr = box(run.jaws[1])
        local jl = box(run.jaws[2])
        assert.is_true(near(cl, jr) and near(cr, jl), at)
      end
      run:Raise(1.4)
      local cl, cr, cb, ct = box(run.cube)
      assert.is_true(near(cr - cl, 40) and near(ct - cb, 40), cr - cl)
      assert.is_true(near(cl, CX - 20))
      assert.is_true(near(deepest, CX - 20))
      run:Release()
    end)

    it("slams the rams in and part way back each stroke but the last, the mass between them growing to the cube",
      function()
        local run = scrap:Begin(panelOn(), "Close")
        -- 164 of travel each side; three strokes over 0.3.
        run:Raise(1.15)
        local _, inner = box(run.jaws[1])
        assert.is_true(near(inner, L + 16 + 164 / 3), inner)
        local _, _, cb, ct = box(run.cube)
        assert.is_true(near(ct - cb, 40 * (0.4 + 0.6 / 3)), ct - cb)
        run:Raise(1.175)
        _, inner = box(run.jaws[1])
        assert.is_true(near(inner, L + 16 + 164 * 0.25), inner)
        run:Raise(1.375)
        _, inner = box(run.jaws[1])
        assert.is_true(near(inner, L + 16 + 164), inner)
        run:Release()
      end)

    it("holds the elbow up inside the body's top where there is no room above it", function()
      local run = scrap:Begin({ side = "RIGHT", BodyRect = function() return 1000, 900, 150, 500, 1 end }, "Close")
      run:Raise(0.34)
      local arm = run.arms[1]
      local S, E, C = arm.shoulder, arm.elbow, arm.claw
      assert.is_true(near(C.x, 1062.5) and near(C.y, 875))
      -- The joint 14 across (8 x 1.75), so 7 in from the top; half way across.
      assert.is_true(near(E.y, 893) and near(E.x, (S.x + C.x) / 2), E.y)
      run:Release()
    end)

    it("drops the cube out through the bottom, cut at it, the rams pulling back", function()
      local run = scrap:Begin(panelOn(), "Close")
      run:Raise(1.55)
      -- Half way through its drop it has gone 50 x 0.25 down: its bottom 2.5 under the body's, cut there.
      local _, _, b, tp = box(run.cube)
      assert.is_true(near(b, B) and near(tp, 337.5), b .. " " .. tp)
      local uv = { run.cube:GetTexCoord() }
      assert.is_true(near(math.min(uv[2], uv[6]), 0) and near(math.max(uv[4], uv[8]), 37.5 / 40))
      run:Raise(1.7)
      assert.is_false(run.cube:IsShown())
      local _, inner = box(run.jaws[1])
      assert.is_true(near(inner, L + 16))
      run:Release()
    end)

    it("throws sparks up from the bin as it crushes", function()
      local run = scrap:Begin(panelOn(), "Close")
      for _, m in ipairs(run.sparks) do
        assert.is_true(m.y >= B and m.y <= BIN_TOP, m.y)
      end
      local seen = 0
      for at = 1.1, 1.6, 0.02 do
        run:Raise(at)
        for _, m in ipairs(run.sparks) do
          if m.texture:IsShown() then seen = seen + 1 end
        end
      end
      assert.is_true(seen > 0)
      run:Release()
    end)

    it("fades the rails, arms and bin over Away", function()
      local run = scrap:Begin(panelOn(), "Close")
      run:Raise(1.7)
      local away = 1 - smoothstep(1.6, 1.8, 1.7)
      assert.is_true(near(alpha(run.bin), away))
      assert.is_true(near(alpha(run.rails[1]), away))
      assert.is_true(near(alpha(run.arms[1].upper), away))
      run:Raise(1.8)
      for _, t in ipairs(run.taken) do assert.is_false(t:IsShown()) end
      run:Release()
    end)

    it("takes every part apart at the panel's strength as it began", function()
      local run = scrap:Begin(panelOn(nil, nil, 0.5), "Close")
      run:Raise(0.2)
      assert.is_true(near(alpha(plate(run, 2, 2).texture), 0.5))
      assert.is_true(near(alpha(run.rails[1]), 0.5 * smoothstep(0.1, 0.3, 0.2)))
      run:Raise(1.2)
      assert.is_true(near(alpha(run.bin), 0.5))
      run:Release()
    end)

    it("with one arm takes every plate from the inner rail", function()
      local s = copy(SCRAP)
      s.Close.Arms.Count = 1
      s.Close.Arms.Each = 0.05
      theme(s)
      local run = scrap:Begin(panelOn(), "Close")
      assert.are.equal(1, #run.arms)
      assert.are.equal(1, #run.rails)
      for _, p in ipairs(run.plates) do assert.are.equal(1, p.arm) end
      assert.is_true(near(plate(run, 4, 1).start, 0.45))
      assert.is_true(near(plate(run, 1, 2).start, 0.5))
      run:Release()
    end)

    it("stays inside the body, every quad the right way round, on either side and at a scale", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, s in ipairs({ 1, 0.5 }) do
          local run = scrap:Begin(panelOn(side, s), "Close")
          for at = 0, 1.8, 0.01 do
            run:Raise(at)
            inside(run, 600 * s, 400 * s, side .. " " .. s .. " " .. at)
          end
          run:Release()
        end
      end
    end)

    it("stays inside a short, wide body with the elbows folding down", function()
      local run = scrap:Begin({ side = "RIGHT", BodyRect = function() return 1000, 900, 150, 500, 1 end }, "Close")
      for at = 0, 1.8, 0.01 do
        run:Raise(at)
        inside(run, 150, 500, "short " .. at)
      end
      run:Release()
    end)

    it("draws the mirror image on a panel on the left of the screen", function()
      for _, at in ipairs({ 0.2, 0.35, 0.38, 0.5, 1.25, 1.55 }) do
        seeded()
        local right = scrap:Begin(panelOn("RIGHT"), "Close")
        right:Raise(at)
        seeded()
        local left = scrap:Begin(panelOn("LEFT"), "Close")
        left:Raise(at)
        assert.are.same(shapes(right), shapes(left, true), tostring(at))
        right:Release()
        left:Release()
      end
    end)
  end)

  describe("the bug review", function()
    -- The u of a texture's corner drawn furthest left.
    local function uLeft(t)
      local c, uv = corners(t), { t:GetTexCoord() }
      local best, u = math.huge, nil
      for k = 1, 4 do
        if c[k][1] < best - 1e-9 then best, u = c[k][1], uv[2 * k - 1] end
      end
      return u
    end

    local function shipped()
      local found
      local tns = { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\", RegisterNextTheme = function(t) found = t end }
      assert(loadfile(THEMES .. "themes/next/Mechagnome.lua"))("BetterBags-Themes", tns)
      UseNextTheme({ Palette = found.Palette, Textures = found.Textures, Panel = { Scrap = found.Panel.Scrap } })
      return found.Panel.Scrap
    end

    local function body(l, t, h, w, s)
      return { side = "RIGHT", BodyRect = function() return l, t, h, w, s end }
    end

    it("moves the rams smoothly from stroke to stroke (review 1)", function()
      local run = scrap:Begin(panelOn(), "Close")
      local was
      for at = 1.1, 1.7, 0.001 do
        run:Raise(at)
        local _, inner = box(run.jaws[1])
        if was then assert.is_true(math.abs(inner - was) <= 3, at .. " " .. (inner - was)) end
        was = inner
      end
      run:Release()
    end)

    it("keeps each elbow on one side for the run, never jumping (review 2)", function()
      for _, case in ipairs({ { 400, 300, 1 }, { 500, 150, 1 }, { 216, 300, 0.7 } }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          local run = scrap:Begin({ side = side, BodyRect = function() return 1000, 900, case[2] * case[3],
            case[1] * case[3], case[3] end }, "Close")
          local was = {}
          for at = 0.3, 1.0, 0.0005 do
            run:Raise(at)
            for k, arm in ipairs(run.arms) do
              local E = arm.elbow
              if was[k] then
                local d = dist({ E.x, E.y }, was[k])
                assert.is_true(d <= 10, case[1] .. "x" .. case[2] .. " " .. side .. " " .. at .. " " .. d)
              end
              was[k] = { E.x, E.y }
            end
          end
          run:Release()
        end
      end
    end)

    it("keeps each elbow on one side with the shipped numbers on a short bag (review 2)", function()
      shipped()
      local run = scrap:Begin(body(1000, 900, 300, 458, 1), "Close")
      local was = {}
      for at = 0.3, 1.6, 0.0005 do
        run:Raise(at)
        for k, arm in ipairs(run.arms) do
          if was[k] then
            assert.is_true(dist({ arm.elbow.x, arm.elbow.y }, was[k]) <= 10, at)
          end
          was[k] = { arm.elbow.x, arm.elbow.y }
        end
      end
      run:Release()
    end)

    it("draws tiled art the right way round on a panel on the left of the screen (review 3)", function()
      local run = scrap:Begin(panelOn("LEFT"), "Open")
      run:Unfold(0.4)
      assert.is_true(near(uLeft(run.render), 0), uLeft(run.render))
      assert.is_true(near(uLeft(run.holo), 0), uLeft(run.holo))
      run:Release()
      run = scrap:Begin(panelOn("LEFT"), "Close")
      run:Raise(0.5)
      assert.is_true(near(uLeft(run.bin), 0), uLeft(run.bin))
      -- The plate drawn leftmost on a mirrored panel is the outer column, its art from 0 as the bin's.
      assert.is_true(near(uLeft(plate(run, 4, 3).texture), 0))
      run:Release()
    end)

    it("refuses two arms for one column (review 4)", function()
      local s = copy(SCRAP)
      s.Close.Plates.Across = 1
      assert.is_true(has(scrap:Check(s), "Panel.Scrap.Close.Arms.Count: 1 for a single column"))
    end)

    it("keeps every part inside the body with odd numbers Check takes (reviews 5 and 6)", function()
      local cases = {
        function(s) s.Close.Bolts.Inset = nil end,
        function(s) s.Close.Plates.Down, s.Close.Arms.Each = 20, 0.015 end,
        function(s) s.Close.Plates.Across, s.Close.Plates.Down, s.Close.Arms.Count = 1, 1, 1
          s.Close.Arms.Carry, s.Close.Arms.Each = 0.8, 0.6 end,
        function(s) s.Close.Plates.Pry, s.Close.Arms.Tilt = nil, 90 end,
      }
      for n, change in ipairs(cases) do
        local s = copy(SCRAP)
        change(s)
        assert.are.same({}, scrap:Check(s), n)
        theme(s)
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          local run = scrap:Begin({ side = side, BodyRect = function() return 1000, 900, 210, 151.2, 0.7 end }, "Close")
          for at = 0, 1.8, 0.01 do
            run:Raise(at)
            inside(run, 210, 151.2, n .. " " .. side .. " " .. at)
          end
          run:Release()
        end
      end
    end)

    it("needs the cube dropped before the machinery has faded (review 7)", function()
      local s = copy(SCRAP)
      s.Close.Compactor.Eject = { 1.4, 1.85 }
      assert.is_true(has(scrap:Check(s), "Panel.Scrap.Close.Away: ends no earlier than the cube's Eject"))
    end)

    it("keeps the shipped numbers inside a small bag, both sides, both phases", function()
      shipped()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = scrap:Begin({ side = side, BodyRect = function() return 1000, 900, 210, 151.2, 0.7 end }, phase)
          for at = 0, 2.4, 0.01 do
            run:Draw(at)
            inside(run, 210, 151.2, side .. " " .. phase .. " " .. at)
          end
          run:Release()
        end
      end
    end)
  end)

  describe("runs", function()
    it("lingers on the layer's driver until its last part has gone, then stops it", function()
      local run = scrap:Begin(panelOn(), "Close")
      run:Linger(0.3)
      assert.is_true(scrap.living[run] == true)
      assert.is_not_nil(driver():GetScript("OnUpdate"))
      for _ = 1, 160 do step(0.01) end
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)

    it("gives every texture back to the pool on Release, once", function()
      local run = scrap:Begin(panelOn(), "Close")
      local n = #run.taken
      local before = #scrap.pool
      run:Raise(0.6)
      run:Release()
      assert.are.equal(before + n, #scrap.pool)
      run:Release()
      assert.are.equal(before + n, #scrap.pool)
    end)

    it("gives back what it took when its Begin fails part way", function()
      local s = copy(SCRAP)
      s.Close.Sparks.Colors = { "NoSuchColor" }
      theme(s)
      local function out()
        local pooled, n = {}, 0
        for _, t in ipairs(scrap.pool) do pooled[t] = true end
        for _, r in ipairs({ scrap:Layer():GetRegions() }) do
          if not pooled[r] then n = n + 1 end
        end
        return n
      end
      local before = out()
      assert.is_false(pcall(scrap.Begin, scrap, panelOn(), "Close"))
      assert.are.equal(before, out())
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = scrap:Begin(panel, "Close")
      run:Linger(0.3)
      local other = scrap:Begin(panelOn(), "Close")
      other:Linger(0.3)
      scrap:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(scrap.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      scrap.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = scrap:Begin(panelOn(), "Close")
      local good = scrap:Begin(panelOn(), "Close")
      bad:Linger(0.3)
      good:Linger(0.3)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(scrap.living[good] == true)
      scrap.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = scrap:Begin(panelOn(), "Close")
      run:Linger(0.3)
      scrap:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)

  -- The bank: a full bag docked at the screen's left edge has its fill (panel.fill, which BetterBags tiles with
  -- Panel.Fill) reaching past the body's edge (BetterBags next/panel.lua panelProto:FillRect), and the client tiles the
  -- fill's art from the fill's own top left: what carries the body's art tiles from there too, or it jumps at the
  -- handover. Without a FillRect (or one that says nil) it tiles from the body's corner.
  describe("on the bank", function()
    it("tiles the render and the plates from where the panel's own fill starts (its FillRect: past a docked body's edge), "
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
            local run = scrap:Begin(panel, phase)
            local function body()
              local out = {}
              if phase == "Open" then
                run:Unfold(0.5)
                table.insert(out, run.render)
              else
                run:Raise(0.12)
                for _, p in ipairs(run.plates) do table.insert(out, p.texture) end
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
