-- tide_spec.lua -- ns.Tide (themes/next/Tide.lua): a Next theme's panel opening as a sail shaken out of its reefs and
-- catching the wind, and closing as a great wave crashes down over it and drags it under (Panel.Tide; the Races - Kul
-- Tiran theme; asked: "maybe open is sails unfurling and catching the wind, and close is a huge wave crashing over the
-- window and dragging it under?"). Opening, a yard across the body's top, the sail gathered in folds under it shaken out
-- row by row from the top, its folds pleated light and dark; then the wind fills it: its foot lifts, its sides draw in,
-- it shades toward its edges and ripples run across it toward the inner side, wind streaking past; it settles flat, the
-- panel shows under it and the canvas fades. Closing, the body turns to columns of its own art; a breaking wave crashes
-- down over it from the top, the sea filling in behind, spray thrown up where it has passed; the columns sink, cut off at
-- the body's bottom, turning to the deep; the sea drains away, its wavy surface edged with foam, bubbles rising in it.
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Tide.lua"))("BetterBags-Themes", ns)
local tide = ns.Tide

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

local TIDE = {
  Open = {
    Reveal = { 0.6, 0.85 },
    Away = { 0.85, 0.95 },
    Yard = { Texture = "Yard", Color = "White", Height = 20, Tile = 200 },
    Sail = { Texture = "Canvas", Color = "White", Tile = 200, Across = 4, Down = 6, Unfurl = { 0.05, 0.35 }, Each = 0.1,
      Fold = 0.1, Pleat = 0.4 },
    Billow = { Time = { 0.35, 0.42, 0.5, 0.6 }, Lift = 30, Pinch = 20, Shade = 0.3, Ripple = 10, Waves = 1.5, Speed = 2 },
    Wind = { Texture = "Streak", Colors = { "White" }, Count = 6, Size = { 6, 10 }, Born = { 0.3, 0.6 }, Life = 0.3,
      Drift = 300, Stretch = 8 },
  },
  Close = {
    Hide = 0.3,
    Vanish = { 0.12, 0.28 },
    Drag = { Texture = "Body", Color = "White", Count = 8, Tile = 200, In = { 0.04, 0.12 }, Sink = { 0.35, 1.0 },
      Stagger = 0.3, Deep = "Navy" },
    Wave = { Texture = "Wave", Color = "White", Height = 100, Tile = 200, Sweep = { 0.05, 0.35 } },
    Sea = { Texture = "Sea", Color = "White", Count = 8, Tile = 200, Flow = 40, Recede = { 0.8, 1.3 }, Amp = 12,
      Length = 200, Speed = 1 },
    Foam = { Texture = "Foam", Color = "White", BlendMode = "ADD", Height = 20 },
    Spray = { Texture = "Spray", Colors = { "White" }, BlendMode = "ADD", Count = 8, Size = { 8, 14 },
      Born = { 0.1, 0.4 }, Life = 0.3, Rise = 200 },
    Bubbles = { Texture = "Bubble", Colors = { "White" }, Count = 8, Size = { 6, 10 }, Born = { 0.4, 0.9 }, Life = 0.4,
      Rise = 150 },
  },
}

local OPEN_CLEAR, CLOSE_CLEAR = 0.95, 1.3
-- The body: left 1000, top 900, 400 x 600 (to 300), its middle 1200, 600.
local L, T, B, R, CX = 1000, 900, 300, 1400, 1200
local WHITE, NAVY = { 1, 1, 1, 1 }, { 0.1, 0.2, 0.4, 1 }

local function near(a, b, eps)
  return math.abs(a - b) <= (eps or 1e-6)
end

local function smoothstep(e0, e1, x)
  local t = math.max(0, math.min(1, (x - e0) / (e1 - e0)))
  return t * t * (3 - 2 * t)
end

local function envelope(e, t)
  return smoothstep(e[1], e[2], t) * (1 - smoothstep(e[3], e[4], t))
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

-- Both triangles the client draws, UL LL UR and LR UR LL, each wound the same way.
local function bothRound(t)
  local c = corners(t)
  local function cross(o, p, q)
    return (p[1] - o[1]) * (q[2] - o[2]) - (p[2] - o[2]) * (q[1] - o[1])
  end
  return cross(c[1], c[2], c[3]) >= -1e-6 and cross(c[4], c[3], c[2]) >= -1e-6
end

-- The area of a quad's two triangles.
local function quadArea(t)
  local c = corners(t)
  local function tri(o, p, q)
    return math.abs((p[1] - o[1]) * (q[2] - o[2]) - (p[2] - o[2]) * (q[1] - o[1])) / 2
  end
  return tri(c[1], c[2], c[3]) + tri(c[4], c[3], c[2])
end

describe("ns.Tide", function()
  local savedRandom

  local function theme(spec)
    UseNextTheme({
      Palette = { White = WHITE, Navy = NAVY },
      Textures = { Yard = "yard.png", Canvas = "canvas.png", Streak = "streak.png", Body = "body.png", Wave = "wave.png",
        Sea = "sea.png", Foam = "foam.png", Spray = "spray.png", Bubble = "bubble.png" },
      Panel = { Tide = spec },
    })
  end

  local function panelOn(side, scale, strength)
    local s = scale or 1
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, 600 * s, 400 * s, s end,
      frame = strength and { GetAlpha = function() return strength end } or nil }
  end

  local function driver()
    return tide:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded()
    local seed = 11
    tide.Random = function()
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

  local function area(list, field)
    local sum = 0
    for _, item in ipairs(list) do
      local t = item[field]
      if t:IsShown() then
        sum = sum + quadArea(t)
      end
    end
    return sum
  end

  before_each(function()
    savedRandom = tide.Random
    seeded()
    tide:Init()
    theme(copy(TIDE))
  end)

  after_each(function()
    tide:Init()
    tide.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Tide.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Tide)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Tide.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Tide }, with.PanelEngines)
    end)
  end)

  describe("Check", function()
    it("finds nothing wrong with a whole tide", function()
      assert.are.same({}, tide:Check(copy(TIDE)))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(TIDE)
      s.Open.Sail.Colour = "White"
      s.Open.Billow.Tilt = 1
      s.Close.Sea = 4
      local problems = tide:Check(s)
      assert.is_true(has(problems, "Panel.Tide.Open.Sail.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Tide.Open.Billow.Tilt: no such part"))
      assert.is_true(has(problems, "Panel.Tide.Close.Sea: a table"))
    end)

    it("needs a Reveal inside the bank's second, a Hide, and the panel faded out by it", function()
      local s = copy(TIDE)
      s.Open.Reveal = { 0.6, 1.2 }
      s.Close.Hide = nil
      local problems = tide:Check(s)
      assert.is_true(has(problems, "Panel.Tide.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Tide.Close.Hide: more than nothing"))
      s = copy(TIDE)
      s.Close.Vanish = { 0.1, 0.5 }
      assert.is_true(has(tide:Check(s), "Panel.Tide.Close.Vanish: ends by Hide"))
    end)

    it("needs every window, range, envelope, count and size a run reads", function()
      local s = copy(TIDE)
      s.Open.Yard.Height = 0
      s.Open.Sail.Across = 0
      s.Open.Sail.Down = 1.5
      s.Open.Sail.Unfurl = { 0.3, 0.1 }
      s.Open.Sail.Each = 0
      s.Open.Sail.Fold = 1.5
      s.Open.Sail.Pleat = -0.1
      s.Open.Billow.Time = { 0, 0.5, 0.4, 1 }
      s.Open.Billow.Lift = -1
      s.Open.Billow.Waves = "two"
      s.Open.Wind.Drift = -10
      s.Open.Wind.Stretch = 0.5
      s.Close.Drag.Count = 0
      s.Close.Drag.Sink = nil
      s.Close.Wave.Height = 0
      s.Close.Sea.Flow = nil
      s.Close.Sea.Amp = -1
      s.Close.Sea.Length = 0
      s.Close.Foam.Height = 0
      s.Close.Spray.Rise = -10
      s.Close.Bubbles.Colors = { 3 }
      local problems = tide:Check(s)
      assert.is_true(has(problems, "Panel.Tide.Open.Yard.Height: more than nothing"))
      assert.is_true(has(problems, "Panel.Tide.Open.Sail.Across: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Tide.Open.Sail.Down: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Tide.Open.Sail.Unfurl: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Tide.Open.Sail.Each: more than nothing"))
      assert.is_true(has(problems, "Panel.Tide.Open.Sail.Fold: from 0 to 1"))
      assert.is_true(has(problems, "Panel.Tide.Open.Sail.Pleat: from 0 to 1"))
      assert.is_true(has(problems, "Panel.Tide.Open.Billow.Time: four times in order"))
      assert.is_true(has(problems, "Panel.Tide.Open.Billow.Lift: no less than nothing"))
      assert.is_true(has(problems, "Panel.Tide.Open.Billow.Waves: a number"))
      assert.is_true(has(problems, "Panel.Tide.Open.Wind.Drift: no less than nothing"))
      assert.is_true(has(problems, "Panel.Tide.Open.Wind.Stretch: 1 or more"))
      assert.is_true(has(problems, "Panel.Tide.Close.Drag.Count: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Tide.Close.Drag.Sink: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Tide.Close.Wave.Height: more than nothing"))
      assert.is_true(has(problems, "Panel.Tide.Close.Sea.Flow: a number"))
      assert.is_true(has(problems, "Panel.Tide.Close.Sea.Amp: no less than nothing"))
      assert.is_true(has(problems, "Panel.Tide.Close.Sea.Length: more than nothing"))
      assert.is_true(has(problems, "Panel.Tide.Close.Foam.Height: more than nothing"))
      assert.is_true(has(problems, "Panel.Tide.Close.Spray.Rise: no less than nothing"))
      assert.is_true(has(problems, "Panel.Tide.Close.Bubbles.Colors: palette names"))
    end)

    it("needs the part each part belongs to", function()
      local s = copy(TIDE)
      s.Open.Sail = nil
      local problems = tide:Check(s)
      assert.is_true(has(problems, "Panel.Tide.Open.Yard: needs Sail"))
      assert.is_true(has(problems, "Panel.Tide.Open.Billow: needs Sail"))
      s = copy(TIDE)
      s.Close.Wave = nil
      problems = tide:Check(s)
      assert.is_true(has(problems, "Panel.Tide.Close.Sea: needs Wave"))
      assert.is_true(has(problems, "Panel.Tide.Close.Spray: needs Wave"))
      s = copy(TIDE)
      s.Close.Sea = nil
      problems = tide:Check(s)
      assert.is_true(has(problems, "Panel.Tide.Close.Foam: needs Sea"))
      assert.is_true(has(problems, "Panel.Tide.Close.Bubbles: needs Sea"))
    end)

    it("needs the sail shaken out before the panel shows, the wind after it and settled by then, there until shown",
      function()
        local s = copy(TIDE)
        s.Open.Sail.Unfurl = { 0.05, 0.7 }
        assert.is_true(has(tide:Check(s), "Panel.Tide.Open.Sail.Unfurl: ends by Reveal's start"))
        s = copy(TIDE)
        s.Open.Billow.Time = { 0.3, 0.42, 0.5, 0.6 }
        assert.is_true(has(tide:Check(s), "Panel.Tide.Open.Billow.Time: from no earlier than Unfurl's end"))
        s = copy(TIDE)
        s.Open.Billow.Time = { 0.35, 0.42, 0.5, 0.7 }
        assert.is_true(has(tide:Check(s), "Panel.Tide.Open.Billow.Time: settled by Reveal's start"))
        s = copy(TIDE)
        s.Open.Away = { 0.7, 0.9 }
        assert.is_true(has(tide:Check(s), "Panel.Tide.Open.Away: from no earlier than Reveal's end"))
        s = copy(TIDE)
        s.Open.Away = nil
        assert.is_true(has(tide:Check(s), "Panel.Tide.Open.Away: two numbers, the first earlier"))
        s = copy(TIDE)
        s.Open.Sail.Each = 0.4
        assert.is_true(has(tide:Check(s), "Panel.Tide.Open.Sail.Each: no longer than Unfurl"))
      end)

    it("needs the columns over the panel before it fades, sinking only once the wave has passed", function()
      local s = copy(TIDE)
      s.Close.Drag.In = { 0.1, 0.2 }
      assert.is_true(has(tide:Check(s), "Panel.Tide.Close.Drag.In: up by Vanish's start"))
      s = copy(TIDE)
      s.Close.Drag.Sink = { 0.3, 1.0 }
      assert.is_true(has(tide:Check(s), "Panel.Tide.Close.Drag.Sink: from no earlier than the wave's Sweep end"))
      s = copy(TIDE)
      s.Close.Drag.In = { 0.04, 0.12 }
      s.Close.Wave = nil
      s.Close.Sea, s.Close.Spray, s.Close.Foam, s.Close.Bubbles = nil, nil, nil, nil
      s.Close.Drag.Sink = { 0.1, 1.0 }
      assert.is_true(has(tide:Check(s), "Panel.Tide.Close.Drag.Sink: from no earlier than In's end"))
      s = copy(TIDE)
      s.Close.Drag.Stagger = 0.65
      assert.is_true(has(tide:Check(s), "Panel.Tide.Close.Drag.Stagger: shorter than Sink"))
      s = copy(TIDE)
      s.Close.Sea.Recede = { 0.2, 1.3 }
      assert.is_true(has(tide:Check(s), "Panel.Tide.Close.Sea.Recede: from no earlier than the wave's Sweep end"))
    end)

    it("needs art for every part it draws, and a Deep that is a name", function()
      local s = copy(TIDE)
      local paths = { "Open.Yard", "Open.Sail", "Open.Wind", "Close.Drag", "Close.Wave", "Close.Sea", "Close.Foam",
        "Close.Spray", "Close.Bubbles" }
      for _, path in ipairs(paths) do
        local phase, part = path:match("(%a+)%.(%a+)")
        s[phase][part].Texture = nil
      end
      s.Close.Drag.Deep = 3
      local problems = tide:Check(s)
      for _, path in ipairs(paths) do
        assert.is_true(has(problems, "Panel.Tide." .. path .. ".Texture: a texture"), path)
      end
      assert.is_true(has(problems, "Panel.Tide.Close.Drag.Deep: a palette name"))
    end)

    it("takes a tide with only the parts it has", function()
      assert.are.same({}, tide:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3, Vanish = { 0, 0.3 } } }))
    end)

    it("finds nothing wrong with the tide of any theme the addon ships, its palette names all there", function()
      local sonataNext = FreshNextThemes()
      local loader = dofile("tools/next_theme_check/themes.lua")
      local keys = loader.Load()
      local checked = {}
      for _, key in ipairs(keys) do
        local resolved = sonataNext:Resolve(key)
        local P = resolved.Panel and resolved.Panel.Tide
        if P ~= nil then
          table.insert(checked, key)
          assert.are.same({}, tide:Check(P), key)
          local names = {}
          local O, C = P.Open or {}, P.Close or {}
          for _, M in ipairs({ O.Wind, C.Spray, C.Bubbles }) do
            for _, n in ipairs(M and M.Colors or {}) do table.insert(names, n) end
          end
          if C.Drag and C.Drag.Deep then table.insert(names, C.Drag.Deep) end
          for _, n in ipairs(names) do
            assert.is_not_nil(resolved.Palette[n], key .. " names no color " .. n)
          end
        end
      end
      print("themes with a tide: " .. (#checked > 0 and table.concat(checked, ", ") or "none yet"))
      FreshNextThemes()
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(tide:Spec())
      assert.is_false(tide:Opens())
      assert.is_false(tide:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.are.equal(0.85, tide:OpenTime())
      assert.are.equal(0.85, tide:OpenLock())
      assert.are.equal(0.3, tide:CloseTime())
    end)

    it("knows when each phase's last part has gone, each part alone", function()
      assert.is_true(near(tide:ClearTime("Open"), OPEN_CLEAR), tide:ClearTime("Open"))
      assert.is_true(near(tide:ClearTime("Close"), CLOSE_CLEAR), tide:ClearTime("Close"))
      local function only(phase, keep, expect)
        local s = copy(TIDE)
        local P = s[phase]
        for k, v in pairs(P) do
          if type(v) == "table" and k ~= keep and k ~= "Reveal" and k ~= "Away" and k ~= "Vanish" then
            P[k] = nil
          end
        end
        theme(s)
        assert.is_true(near(tide:ClearTime(phase), expect), keep .. " " .. tide:ClearTime(phase))
      end
      only("Open", "Wind", 0.9)
      only("Open", "Sail", 0.95)
      only("Close", "Drag", 1.0)
      only("Close", "Bubbles", 1.3)
      only("Close", "Spray", 0.7)
      only("Close", "Wave", 0.35)
      only("Close", "none", 0.3)
    end)

    it("lists in its key tables every key the test tide gives", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      local O, C = TIDE.Open, TIDE.Close
      each(TIDE, tide.KEYS, "Tide")
      each(O, tide.OPEN_KEYS, "Open")
      each(O.Yard, tide.YARD_KEYS, "Yard")
      each(O.Sail, tide.SAIL_KEYS, "Sail")
      each(O.Billow, tide.BILLOW_KEYS, "Billow")
      each(O.Wind, tide.MOTES_KEYS, "Wind")
      each(C, tide.CLOSE_KEYS, "Close")
      each(C.Drag, tide.DRAG_KEYS, "Drag")
      each(C.Wave, tide.WAVE_KEYS, "Wave")
      each(C.Sea, tide.SEA_KEYS, "Sea")
      each(C.Foam, tide.FOAM_KEYS, "Foam")
      each(C.Spray, tide.MOTES_KEYS, "Spray")
      each(C.Bubbles, tide.MOTES_KEYS, "Bubbles")
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels, taking no mouse", function()
      local layer = tide:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(29, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = tide:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(tide:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("a sail shaken out to the wind", function()
    -- Row k's height at time t, while the sail is shaken out (100 each, folded to 10).
    local function rowHeight(k, t)
      local start = 0.05 + 0.04 * (k - 1)
      return 100 * (0.1 + 0.9 * smoothstep(start, start + 0.1, t))
    end

    -- Where vertex (i, k) of the full sail is, the wind at strength b and time t.
    local function vertex(i, k, b, t)
      local u, v = i / 4, k / 6
      local x, y = L + 100 * i, T - 100 * k
      x = x - (2 * u - 1) * 20 * b * math.sin(math.pi * v)
      y = y + 30 * b * math.sin(math.pi * u) * v * v
        + 10 * b * math.sin(math.pi * u) * math.sin(math.pi * v) * math.sin(2 * math.pi * (1.5 * u + 2 * t))
      return x, y
    end

    it("shows the panel over its Reveal, none before", function()
      local run = tide:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.3))
      assert.is_true(near(run:Unfold(0.7), smoothstep(0.6, 0.85, 0.7)))
      assert.are.equal(1, run:Unfold(0.85))
      run:Release()
    end)

    it("hangs a yard across the body's top from Unfurl's start, its art tiling across it", function()
      local run = tide:Begin(panelOn(), "Open")
      run:Unfold(0.04)
      assert.is_false(run.yard:IsShown())
      run:Unfold(0.05)
      local l, r, b, t = box(run.yard)
      assert.is_true(near(l, L) and near(r, R) and near(b, 880) and near(t, T))
      local uv = { run.yard:GetTexCoord() }
      assert.is_true(near(uv[1], 0) and near(uv[5], 2) and near(uv[2], 0) and near(uv[4], 1))
      run:Release()
    end)

    it("gathers the sail in folds under the yard, nothing before Unfurl", function()
      local run = tide:Begin(panelOn(), "Open")
      assert.are.equal(24, #run.cells)
      run:Unfold(0.04)
      for _, c in ipairs(run.cells) do assert.is_false(c.texture:IsShown()) end
      run:Unfold(0.05)
      for k = 1, 6 do
        local c = corners(run.cells[(k - 1) * 4 + 1].texture)
        assert.is_true(near(c[1][2], T - 10 * (k - 1)) and near(c[2][2], T - 10 * k), k)
      end
      -- Its art squashed into each fold: a whole row's art, half a tile.
      local uv = { run.cells[1].texture:GetTexCoord() }
      assert.is_true(near(uv[2], 0) and near(uv[4], 0.5) and near(uv[5], 0.5))
      run:Release()
    end)

    it("shakes it out row by row from the top over Unfurl, each over Each", function()
      local run = tide:Begin(panelOn(), "Open")
      run:Unfold(0.1)
      local y = T
      for k = 1, 6 do
        local c = corners(run.cells[(k - 1) * 4 + 2].texture)
        assert.is_true(near(c[1][2], y) and near(c[2][2], y - rowHeight(k, 0.1)), k)
        y = y - rowHeight(k, 0.1)
      end
      run:Unfold(0.35)
      assert.is_true(near(area(run.cells, "texture"), 400 * 600, 1e-3), "the whole body once shaken out")
      run:Release()
    end)

    it("pleats its folds light and dark, every other one darker, flat once open", function()
      local run = tide:Begin(panelOn(), "Open")
      run:Unfold(0.05)
      assert.is_true(sameColor(color(run.cells[1].texture), { 0.86, 0.86, 0.86, 1 }))
      assert.is_true(sameColor(color(run.cells[5].texture), { 0.6, 0.6, 0.6, 1 }))
      run:Unfold(0.35)
      assert.is_true(sameColor(color(run.cells[5].texture), WHITE))
      run:Release()
    end)

    it("fills with the wind: its foot lifts, its sides draw in, ripples run toward the inner side, its edges shaded",
      function()
        local run = tide:Begin(panelOn(), "Open")
        for _, at in ipairs({ 0.38, 0.46, 0.55 }) do
          run:Unfold(at)
          local b = envelope({ 0.35, 0.42, 0.5, 0.6 }, at)
          for k = 1, 6 do
            for i = 1, 4 do
              local c = corners(run.cells[(k - 1) * 4 + i].texture)
              local x, y = vertex(i - 1, k - 1, b, at)
              assert.is_true(near(c[1][1], x) and near(c[1][2], y), string.format("%g %d %d UL", at, i, k))
              x, y = vertex(i, k, b, at)
              assert.is_true(near(c[4][1], x) and near(c[4][2], y), string.format("%g %d %d LR", at, i, k))
            end
          end
          local shade = 1 - 0.3 * b * (1 - math.sin(math.pi * 0.5 / 4))
          assert.is_true(sameColor(color(run.cells[1].texture), { shade, shade, shade, 1 }), at)
        end
        run:Unfold(0.6)
        assert.is_true(near(area(run.cells, "texture"), 400 * 600, 1e-3), "settled flat")
        run:Release()
      end)

    it("keeps its cells joined: each corner shared with its neighbours", function()
      local run = tide:Begin(panelOn(), "Open")
      run:Unfold(0.46)
      for k = 1, 6 do
        for i = 1, 3 do
          local a, b = corners(run.cells[(k - 1) * 4 + i].texture), corners(run.cells[(k - 1) * 4 + i + 1].texture)
          assert.is_true(near(a[3][1], b[1][1]) and near(a[3][2], b[1][2]) and near(a[4][2], b[2][2]))
        end
      end
      run:Release()
    end)

    it("streaks wind across it toward the inner side, drawn out by Stretch", function()
      local run = tide:Begin(panelOn(), "Open")
      local m = run.wind[1]
      run:Unfold(m.born + 0.15)
      local l, r, b, t = box(m.texture)
      assert.is_true(near((l + r) / 2, m.x - 300 * 0.15) and near((b + t) / 2, m.y))
      assert.is_true(near(r - l, m.size * 8) and near(t - b, m.size))
      run:Release()
    end)

    it("fades the sail and the yard over Away, the panel shown under them", function()
      local run = tide:Begin(panelOn(), "Open")
      run:Unfold(0.9)
      assert.is_true(near(alpha(run.cells[1].texture), 0.5) and near(alpha(run.yard), 0.5))
      run:Unfold(0.95)
      assert.is_false(run.cells[1].texture:IsShown() or run.yard:IsShown())
      run:Release()
    end)

    it("mirrors everything about the body's middle on a panel on the left of the screen", function()
      for _, at in ipairs({ 0.06, 0.15, 0.3, 0.46, 0.55, 0.9 }) do
        seeded()
        local a = tide:Begin(panelOn("RIGHT"), "Open")
        seeded()
        local b = tide:Begin(panelOn("LEFT"), "Open")
        a:Unfold(at)
        b:Unfold(at)
        assert.are.same(shapes(a), shapes(b, true))
        a:Release()
        b:Release()
      end
    end)

    it("lays the canvas from the body's left as drawn on either side", function()
      local b = tide:Begin(panelOn("LEFT"), "Open")
      b:Unfold(0.35)
      local uv = { b.cells[1].texture:GetTexCoord() }
      assert.is_true(near(uv[1], 1.5) and near(uv[5], 2))
      b:Release()
    end)

    it("is drawn at the panel's scale", function()
      local run = tide:Begin(panelOn("RIGHT", 0.5), "Open")
      run:Unfold(0.05)
      local _, _, b, t = box(run.yard)
      assert.is_true(near(t - b, 10))
      run:Unfold(0.35)
      local c = corners(run.cells[1].texture)
      assert.is_true(near(c[1][2] - c[2][2], 50))
      local uv = { run.cells[1].texture:GetTexCoord() }
      assert.is_true(near(uv[4], 0.5), "the canvas at its Tile at the panel's scale")
      run:Release()
    end)

    it("lingers until its last part is gone, then gives everything back", function()
      local run = tide:Begin(panelOn(), "Open")
      run:Unfold(0.85)
      run:Linger()
      step(0.09)
      assert.is_true(tide.living[run] == true)
      step(0.02)
      assert.is_nil(tide.living[run])
    end)

    it("keeps its theme: a theme going under it is no error", function()
      local run = tide:Begin(panelOn(), "Open")
      UseNextTheme()
      run:Unfold(0.3)
      run:Linger(0.85)
      for _ = 1, 20 do step(0.01) end
      run:Release()
    end)
  end)

  describe("a wave dragging it under", function()
    local function top(run, i, t)
      local st = run.bounds[i].start
      return 900 - 600 * smoothstep(st, st + 0.35, t)
    end

    -- Where the wave's strip is at time t: its top edge, leading.
    local function front(t)
      local x = math.max(0, math.min(1, (t - 0.05) / 0.3))
      return 1000 - 700 * x * x
    end

    -- The sea's surface at x (from the inner side) at time t.
    local function surface(x, t)
      local level = 912 - 624 * smoothstep(0.8, 1.3, t)
      return level + 12 * math.sin(2 * math.pi * ((x - L) / 200 + t))
    end

    it("fades the panel over Vanish, gone at Hide", function()
      local run = tide:Begin(panelOn(), "Close")
      assert.are.equal(1, run:Raise(0.1))
      assert.is_true(near(run:Raise(0.2), 1 - smoothstep(0.12, 0.28, 0.2)))
      assert.are.equal(0, run:Raise(0.3))
      run:Release()
    end)

    it("turns the body to Count columns of its art over In, tiling it", function()
      local run = tide:Begin(panelOn(), "Close")
      assert.are.equal(8, #run.columns)
      assert.are.equal(9, #run.bounds)
      run:Raise(0.08)
      assert.is_true(near(alpha(run.columns[1].texture), 0.5))
      run:Raise(0.12)
      assert.is_true(near(area(run.columns, "texture"), 400 * 600, 1e-3))
      run:Release()
    end)

    it("crashes the wave down over the body from its top over Sweep, faster and faster, clipped to it", function()
      local run = tide:Begin(panelOn(), "Close")
      run:Raise(0.05)
      assert.is_false(run.wave:IsShown())
      run:Raise(0.1)
      local l, r, b, t = box(run.wave)
      assert.is_true(near(l, L) and near(r, R) and near(t, T) and near(b, front(0.1) - 100))
      local uv = { run.wave:GetTexCoord() }
      -- Its crest leads: the art's top (spray, the lip) at the strip's bottom, its deep rows at its top.
      assert.is_true(near(uv[2], (T - front(0.1) + 100) / 100) and near(uv[4], 0), "cut at the body's top")
      run:Raise(0.2)
      l, r, b, t = box(run.wave)
      assert.is_true(near(l, L) and near(r, R) and near(t, front(0.2)) and near(b, front(0.2) - 100))
      uv = { run.wave:GetTexCoord() }
      assert.is_true(near(uv[1], 0) and near(uv[5], 2) and near(uv[2], 1) and near(uv[4], 0))
      run:Raise(0.35)
      assert.is_false(run.wave:IsShown())
      run:Release()
    end)

    it("fills the sea in behind the wave, half way into it", function()
      local run = tide:Begin(panelOn(), "Close")
      run:Raise(0.04)
      for _, s in ipairs(run.sea) do assert.is_false(s.texture:IsShown()) end
      run:Raise(0.2)
      for _, s in ipairs(run.sea) do
        local _, _, b, t = box(s.texture)
        assert.is_true(near(t, T) and near(b, front(0.2) - 50))
      end
      run:Raise(0.5)
      assert.is_true(near(area(run.sea, "texture"), 400 * 600, 1e-3), "over the whole body once it has crashed")
      local uv = { run.sea[1].texture:GetTexCoord() }
      assert.is_true(near(uv[1], 40 * 0.5 / 200) and near(uv[2], 0), "its art flowing toward the inner side")
      run:Release()
    end)

    it("flows the sea toward the inner side on either side", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = tide:Begin(panelOn(side), "Close")
        run:Raise(0.5)
        local a = { run.sea[1].texture:GetTexCoord() }
        run:Raise(0.6)
        local b = { run.sea[1].texture:GetTexCoord() }
        -- The inner side is the drawn left on the backpack, the drawn right on a mirrored panel: the art moves that way.
        local moved = b[1] - a[1]
        assert.is_true(near(moved, side == "RIGHT" and 0.02 or -0.02), side .. " " .. moved)
        run:Release()
      end
    end)

    it("keeps a column's own Alpha as it turns to the deep", function()
      local s = copy(TIDE)
      s.Close.Drag.Alpha = 0.8
      theme(s)
      local run = tide:Begin(panelOn(), "Close")
      run:Raise(0.7)
      assert.is_true(near(alpha(run.columns[4].texture), 0.8))
      run:Release()
    end)

    it("sinks each column from its own time once the wave has passed, cut off at the bottom, turning to the deep",
      function()
        local run = tide:Begin(panelOn(), "Close")
        local least, most = math.huge, -math.huge
        for _, bd in ipairs(run.bounds) do
          least, most = math.min(least, bd.start), math.max(most, bd.start)
        end
        assert.is_true(near(least, 0.35) and near(most, 0.65))
        for _, at in ipairs({ 0.5, 0.7, 0.85 }) do
          run:Raise(at)
          for j, col in ipairs(run.columns) do
            if col.texture:IsShown() then
              local c = corners(col.texture)
              local ta, tb = top(run, j, at), top(run, j + 1, at)
              assert.is_true(near(c[1][2], ta) and near(c[3][2], tb) and near(c[2][2], B) and near(c[4][2], B))
              local uv = { col.texture:GetTexCoord() }
              assert.is_true(near(uv[2], 0) and near(uv[4], (ta - B) / 200), "its art cut, not squashed")
              local f = ((900 - ta) + (900 - tb)) / 1200
              assert.is_true(sameColor(color(col.texture), lerp(WHITE, NAVY, f)), at .. " " .. j)
            end
          end
        end
        run:Raise(1.0)
        for _, col in ipairs(run.columns) do assert.is_false(col.texture:IsShown()) end
        run:Release()
      end)

    it("drains the sea from Recede, its surface wavy, edged with foam", function()
      local run = tide:Begin(panelOn(), "Close")
      run:Raise(0.7)
      for _, s in ipairs(run.sea) do assert.is_false(s.foam:IsShown(), "no foam before it drains") end
      local at = 1.05
      run:Raise(at)
      for j, s in ipairs(run.sea) do
        local c = corners(s.texture)
        local xa, xb = L + 50 * (j - 1), L + 50 * j
        assert.is_true(near(c[1][2], surface(xa, at)) and near(c[3][2], surface(xb, at)) and near(c[2][2], B), j)
        local f = corners(s.foam)
        assert.is_true(near(f[1][2], surface(xa, at)) and near(f[2][2], surface(xa, at) - 20))
        local uv = { s.foam:GetTexCoord() }
        assert.is_true(near(uv[2], 0) and near(uv[4], 1) and near(uv[6], 0) and near(uv[8], 1))
      end
      run:Raise(1.3)
      for _, s in ipairs(run.sea) do assert.is_false(s.texture:IsShown() or s.foam:IsShown()) end
      run:Release()
    end)

    it("throws spray up only where the wave has crashed, and raises bubbles only in the sea", function()
      local run = tide:Begin(panelOn(), "Close")
      local sprays, bubbles = 0, 0
      for at = 0.01, 1.3, 0.01 do
        run:Raise(at)
        local x = math.max(0, math.min(1, (at - 0.05) / 0.3))
        local passed = x > 0 and front(at) - 50 or math.huge
        local level = 912 - 624 * smoothstep(0.8, 1.3, at)
        for _, m in ipairs(run.spray) do
          if m.texture:IsShown() then
            sprays = sprays + 1
            local _, _, b = box(m.texture)
            assert.is_true(b >= passed - 1e-6, string.format("spray %.2f %g %g", at, b, passed))
          end
        end
        for _, m in ipairs(run.bubbles) do
          if m.texture:IsShown() then
            bubbles = bubbles + 1
            local _, _, _, t = box(m.texture)
            assert.is_true(t <= math.min(level - 12, T) + 1e-6, string.format("bubble %.2f %g %g", at, t, level))
          end
        end
      end
      assert.is_true(sprays > 0 and bubbles > 0)
      run:Release()
    end)

    it("drags a panel closed part shown under at the strength it had, every part", function()
      local run = tide:Begin(panelOn("RIGHT", 1, 0.5), "Close")
      run:Raise(0.2)
      assert.is_true(near(alpha(run.wave), 0.5))
      assert.is_true(near(alpha(run.sea[1].texture), 0.5))
      assert.is_true(near(alpha(run.columns[1].texture), 0.5))
      run:Raise(1.05)
      assert.is_true(near(alpha(run.sea[1].foam), 0.5))
      local m, bb = run.spray[1], run.bubbles[1]
      run:Raise(m.born + 0.15)
      if m.texture:IsShown() then assert.is_true(near(alpha(m.texture), 0.5)) end
      run:Raise(bb.born + 0.2)
      if bb.texture:IsShown() then assert.is_true(near(alpha(bb.texture), 0.5)) end
      run:Release()
    end)

    it("mirrors on a panel on the left of the screen", function()
      for _, at in ipairs({ 0.1, 0.2, 0.5, 0.8, 1.05 }) do
        seeded()
        local a = tide:Begin(panelOn("RIGHT"), "Close")
        seeded()
        local b = tide:Begin(panelOn("LEFT"), "Close")
        a:Raise(at)
        b:Raise(at)
        assert.are.same(shapes(a), shapes(b, true))
        a:Release()
        b:Release()
      end
    end)

    it("is drawn at the panel's scale", function()
      local run = tide:Begin(panelOn("RIGHT", 0.5), "Close")
      run:Raise(0.2)
      local _, _, b, t = box(run.wave)
      assert.is_true(near(t - b, 50))
      run:Raise(1.05)
      local f = corners(run.sea[1].foam)
      assert.is_true(near(f[1][2] - f[2][2], 10))
      run:Release()
    end)

    it("lingers until the sea has drained, then gives everything back", function()
      local run = tide:Begin(panelOn(), "Close")
      run:Raise(0.3)
      run:Linger(0.3)
      step(0.99)
      assert.is_true(tide.living[run] == true)
      step(0.02)
      assert.is_nil(tide.living[run])
    end)
  end)

  describe("kept whole and inside the body", function()
    local function small(side)
      return { side = side or "RIGHT", BodyRect = function() return 1000, 900, 300, 218, 1 end }
    end

    it("draws nothing past a small bag's sides, top or bottom, whatever the sizes", function()
      local s = copy(TIDE)
      s.Open.Yard.Height = 900
      s.Open.Billow.Lift, s.Open.Billow.Pinch, s.Open.Billow.Ripple = 900, 900, 900
      s.Open.Wind.Size, s.Open.Wind.Drift, s.Open.Wind.Stretch = { 300, 900 }, 9000, 50
      s.Close.Wave.Height = 900
      s.Close.Sea.Amp = 900
      s.Close.Foam.Height = 900
      s.Close.Spray.Rise, s.Close.Spray.Size = 9000, { 300, 900 }
      s.Close.Bubbles.Size = { 300, 900 }
      theme(s)
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = tide:Begin(small(side), phase)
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

    it("winds both triangles of every quad the right way round, on either side, every frame", function()
      local s = copy(TIDE)
      s.Open.Billow.Lift, s.Open.Billow.Pinch, s.Open.Billow.Ripple = 900, 900, 900
      for _, spec in ipairs({ copy(TIDE), s }) do
        theme(spec)
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, phase in ipairs({ "Open", "Close" }) do
            local run = tide:Begin(panelOn(side), phase)
            for at = 0.01, 1.3, 0.01 do
              run:Draw(at)
              for _, t in ipairs(run.taken) do
                if t:IsShown() then assert.is_true(bothRound(t), string.format("%s %s %.2f", side, phase, at)) end
              end
            end
            run:Release()
          end
        end
      end
    end)

    it("loads art that tiles repeating, and light clamped", function()
      local open = tide:Begin(panelOn(), "Open")
      assert.are.equal("REPEAT", open.cells[1].texture._wrapH)
      assert.are.equal("REPEAT", open.yard._wrapH)
      assert.are.equal("CLAMP", open.wind[1].texture._wrapH)
      open:Release()
      local close = tide:Begin(panelOn(), "Close")
      assert.are.equal("REPEAT", close.columns[1].texture._wrapV)
      assert.are.equal("REPEAT", close.sea[1].texture._wrapH)
      assert.are.equal("REPEAT", close.wave._wrapH)
      assert.are.equal("CLAMP", close.sea[1].foam._wrapV)
      close:Release()
    end)
  end)

  describe("the bug review", function()
    it("keeps bubbles out of the dry body before the wave reaches it (review 2)", function()
      local s = copy(TIDE)
      s.Close.Bubbles.Born = { 0, 0.05 }
      theme(s)
      local run = tide:Begin(panelOn(), "Close")
      for at = 0.01, 0.4, 0.01 do
        run:Raise(at)
        local x = math.max(0, math.min(1, (at - 0.05) / 0.3))
        local reach = x <= 0 and math.huge or (x >= 1 and -math.huge or 1000 - 700 * x * x - 50)
        for _, m in ipairs(run.bubbles) do
          if m.texture:IsShown() then
            local _, _, b = box(m.texture)
            assert.is_true(b >= reach - 1e-6, string.format("%.2f %g %g", at, b, reach))
          end
        end
      end
      run:Release()
    end)

    it("loads the sea repeating, its art flowing, with or without a Tile (review 3)", function()
      local s = copy(TIDE)
      s.Close.Sea.Tile = nil
      theme(s)
      local run = tide:Begin(panelOn(), "Close")
      assert.are.equal("REPEAT", run.sea[1].texture._wrapH)
      assert.are.equal("REPEAT", run.sea[1].texture._wrapV)
      run:Release()
    end)

    it("counts the sea's drain in the clear time alone (review 5)", function()
      local s = copy(TIDE)
      s.Close.Drag, s.Close.Spray, s.Close.Bubbles, s.Close.Foam = nil, nil, nil, nil
      theme(s)
      assert.is_true(near(tide:ClearTime("Close"), 1.3), tide:ClearTime("Close"))
    end)

    it("lays the foam's art from the surface down when cut off at the sea's floor (review 5)", function()
      local run = tide:Begin(panelOn(), "Close")
      -- When the level is 10 above the body's bottom, the foam 20 deep is cut by the floor.
      local at = 0.8
      while 912 - 624 * smoothstep(0.8, 1.3, at) > 310 do at = at + 1e-4 end
      run:Raise(at)
      local level = 912 - 624 * smoothstep(0.8, 1.3, at)
      local seen = 0
      for j, sea in ipairs(run.sea) do
        if sea.foam:IsShown() then
          seen = seen + 1
          local c = corners(sea.foam)
          local sa = level + 12 * math.sin(2 * math.pi * ((L + 50 * (j - 1) - L) / 200 + at))
          local uv = { sea.foam:GetTexCoord() }
          assert.is_true(near(c[2][2], math.max(B, sa - 20)), j)
          assert.is_true(near(uv[2], (sa - c[1][2]) / 20) and near(uv[4], (sa - c[2][2]) / 20), j)
        end
      end
      assert.is_true(seen > 0)
      run:Release()
    end)

    it("keeps every cell whole with many, few and backward waves (review 5)", function()
      for _, waves in ipairs({ 20, -3, -0.5 }) do
        local s = copy(TIDE)
        s.Open.Billow.Lift, s.Open.Billow.Pinch, s.Open.Billow.Ripple, s.Open.Billow.Waves = 900, 900, 900, waves
        theme(s)
        local run = tide:Begin(panelOn(), "Open")
        for at = 0.36, 0.6, 0.01 do
          run:Unfold(at)
          for _, t in ipairs(run.taken) do
            if t:IsShown() then assert.is_true(bothRound(t), waves .. " " .. at) end
          end
        end
        run:Release()
      end
    end)
  end)

  describe("runs", function()
    it("gives every texture back to the pool on Release, once", function()
      local run = tide:Begin(panelOn(), "Close")
      local n = #run.taken
      local before = #tide.pool
      run:Raise(0.6)
      run:Release()
      assert.are.equal(before + n, #tide.pool)
      run:Release()
      assert.are.equal(before + n, #tide.pool)
    end)

    it("gives back what it took when its Begin fails part way", function()
      local s = copy(TIDE)
      s.Close.Bubbles.Colors = { "NoSuchColor" }
      theme(s)
      local function out()
        local pooled, n = {}, 0
        for _, t in ipairs(tide.pool) do pooled[t] = true end
        for _, r in ipairs({ tide:Layer():GetRegions() }) do
          if not pooled[r] then n = n + 1 end
        end
        return n
      end
      local before = out()
      assert.is_false(pcall(tide.Begin, tide, panelOn(), "Close"))
      assert.are.equal(before, out())
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = tide:Begin(panel, "Close")
      run:Linger(0.3)
      local other = tide:Begin(panelOn(), "Close")
      other:Linger(0.3)
      tide:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(tide.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      tide.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = tide:Begin(panelOn(), "Close")
      local good = tide:Begin(panelOn(), "Close")
      bad:Linger(0.3)
      good:Linger(0.3)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(tide.living[good] == true)
      tide.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = tide:Begin(panelOn(), "Close")
      run:Linger(0.3)
      tide:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)

  -- The bank: a full bag docked at the screen's left edge has its fill (panel.fill, which BetterBags tiles with
  -- Panel.Fill) reaching past the body's edge (BetterBags next/panel.lua panelProto:FillRect), and the client tiles the
  -- fill's art from the fill's own top left: what carries the body's art tiles from there too, or it jumps at the
  -- handover. Without a FillRect (or one that says nil) it tiles from the body's corner.
  describe("on the bank", function()
    it("tiles the dragged columns from where the panel's own fill starts (its FillRect: past a docked body's edge), "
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
            local run = tide:Begin(panel, phase)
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
