-- hatch_spec.lua -- ns.Hatch (themes/next/Hatch.lua): a Next theme's panel opening as it hatches out of a cracking
-- dragon egg, and closing as a blast of evoker flame chars it to embers that scatter like scales (Panel.Hatch; the
-- Races - Dracthyr theme; asked: "maybe open is the window hatching out of a cracking dragon egg, and close is a blast
-- of evoker flame that chars it to embers that scatter like scales?"). Opening, an egg appears in the body's middle,
-- rocks and cracks, light beating through its cracks; it bursts into pieces of its own shell that fly apart and fall,
-- a flash of light swells, and the body's own art grows out of where the egg was to the whole body; the panel shows
-- under it. Closing, the body turns to cells of its own art; a wall of flame crosses it from the outer side, its
-- colours swirling through the flights' to the last; each cell chars, its embers glowing, then flakes away, shedding
-- glowing scales that rise and drift off toward the inner side, sparks rising with them.
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Hatch.lua"))("BetterBags-Themes", ns)
local hatch = ns.Hatch

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

local HATCH = {
  Open = {
    Reveal = { 0.62, 0.84 },
    Away = { 0.84, 0.94 },
    Egg = { Texture = "Egg", Color = "White", Size = 200, Appear = { 0, 0.1 }, Rock = { 8, 2 }, Burst = 0.44 },
    Cracks = { Texture = "Cracks", Color = "Gold", Frames = 4, Time = { 0.12, 0.4 }, Glow = "Glow", GlowColor = "Gold" },
    Shell = { Across = 2, Down = 3, Speed = { 100, 200 }, Spin = 180, Gravity = 400, Life = 0.55, Reach = 60 },
    Flash = { Texture = "Glow", Color = "White", Size = 1.8, Time = { 0.4, 0.7 } },
    Emerge = { Texture = "Body", Color = "White", Tile = 200, Grow = { 0.44, 0.62 } },
    Sparks = { Texture = "Spark", Colors = { "Gold", "Red" }, Count = 6, Size = { 4, 8 }, Born = { 0.44, 0.5 },
      Life = 0.4, Speed = { 100, 200 }, Lift = 50, Reach = 60 },
  },
  Close = {
    Hide = 0.3,
    Vanish = { 0.12, 0.28 },
    Cells = { Texture = "Body", Color = "White", Tile = 200, Across = 4, Down = 6, In = { 0.04, 0.12 },
      Sweep = { 0.28, 0.6 }, Stagger = 0.1, Burn = 0.4, Turn = 30, Char = "Char", Embers = "Embers",
      EmberColor = "Gold", EmberTile = 100 },
    Flame = { Texture = "Flame", Colors = { "Blue", "Red" }, BlendMode = "ADD", Width = 60, Tile = 120, Scroll = 2 },
    Scales = { Texture = "Scale", Colors = { "Red", "Blue" }, Each = 2, Size = { 8, 12 }, Life = 0.6, Drift = 200,
      Lift = 60, Sway = { 10, 1.5 }, Spin = 180, Reach = 80 },
    Sparks = { Texture = "Spark", Colors = { "Gold" }, Count = 6, Size = { 3, 5 }, Born = { 0.3, 0.6 }, Life = 0.4,
      Speed = { 60, 120 }, Lift = 40, Reach = 80 },
  },
}

-- The open's last part: the shell, from its Burst at 0.44, lives 0.55. The close's: the last cell starts by 0.7, sheds
-- its last scale by 0.7 + 0.8 * 0.4 and that lives 0.6.
local OPEN_CLEAR, CLOSE_CLEAR = 0.99, 1.62
-- The body: left 1000, top 900, 400 x 600 (to 300), its middle 1200, 600. The egg 200 across, from 1100 to 1300 and 500
-- to 700, rocking about 1200, 500.
local L, T, B, R, CX, CY = 1000, 900, 300, 1400, 1200, 600
local WHITE, GOLD, RED, BLUE, CHAR = { 1, 1, 1, 1 }, { 1, 0.8, 0.3, 1 }, { 0.9, 0.2, 0.1, 1 }, { 0.2, 0.4, 1, 1 },
  { 0.1, 0.05, 0.05, 1 }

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

-- The u of a texture's corner drawn furthest left.
local function uLeft(t)
  local c, uv = corners(t), { t:GetTexCoord() }
  local best, u = math.huge, nil
  for k = 1, 4 do
    if c[k][1] < best - 1e-9 then best, u = c[k][1], uv[2 * k - 1] end
  end
  return u
end

-- Both triangles the client draws, UL LL UR and LR UR LL, each wound the same way.
local function bothRound(t)
  local c = corners(t)
  local function cross(o, p, q)
    return (p[1] - o[1]) * (q[2] - o[2]) - (p[2] - o[2]) * (q[1] - o[1])
  end
  return cross(c[1], c[2], c[3]) >= -1e-6 and cross(c[4], c[3], c[2]) >= -1e-6
end

describe("ns.Hatch", function()
  local savedRandom

  local function theme(spec)
    UseNextTheme({
      Palette = { White = WHITE, Gold = GOLD, Red = RED, Blue = BLUE, Char = CHAR },
      Textures = { Egg = "egg.png", Cracks = "cracks.png", Glow = "glow.png", Body = "body.png", Spark = "spark.png",
        Embers = "embers.png", Flame = "flame.png", Scale = "scale.png" },
      Panel = { Hatch = spec },
    })
  end

  local function panelOn(side, scale, strength)
    local s = scale or 1
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, 600 * s, 400 * s, s end,
      frame = strength and { GetAlpha = function() return strength end } or nil }
  end

  local function driver()
    return hatch:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded()
    local seed = 11
    hatch.Random = function()
      seed = (seed * 16807) % 2147483647
      return seed / 2147483647
    end
  end

  -- Each shown quad's corners, mirrored back when asked, sorted.
  local function shapes(run, mirror)
    local out = {}
    for _, t in ipairs(run.taken) do
      if t:IsShown() then
        local c = corners(t)
        local pts = {}
        for k = 1, 4 do
          local x = mirror and 2 * CX - c[k][1] or c[k][1]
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

  -- Every corner of every shown quad inside the body (h x w from 1000, 900), or past its inner side by up to reach; every
  -- quad wound both ways alike. side "LEFT" has its inner side on the right.
  local function inside(run, h, w, reach, side, what)
    local lo, hi = L, L + w
    if side == "LEFT" then hi = hi + reach else lo = lo - reach end
    for _, t in ipairs(run.taken) do
      if t:IsShown() then
        for _, p in ipairs(corners(t)) do
          assert.is_true(p[1] >= lo - 1e-6 and p[1] <= hi + 1e-6 and p[2] >= T - h - 1e-6 and p[2] <= T + 1e-6,
            string.format("%s %s at %.3f, %.3f", what, tostring(t:GetTexture()), p[1], p[2]))
        end
        assert.is_true(bothRound(t), what .. " " .. tostring(t:GetTexture()))
      end
    end
  end

  -- No shown quad's middle moving more than most units between two draws dt apart, its strength changing by more than
  -- 0.06, or a quad more than a unit across showing or hiding at more than 0.06 of strength.
  local function smooth(run, t0, t1, dt, most, what)
    local was = {}
    local function size(t)
      local l, r, b, tp = box(t)
      return math.min(r - l, tp - b)
    end
    for at = t0, t1, dt do
      run:Draw(at)
      for _, t in ipairs(run.taken) do
        local w = was[t]
        if t:IsShown() then
          local x, y = middle(t)
          local a = alpha(t)
          local tex = tostring(t:GetTexture())
          if w then
            local d = math.sqrt((x - w[1]) ^ 2 + (y - w[2]) ^ 2)
            assert.is_true(d <= most, string.format("%s %s at %.4f moved %.2f", what, tex, at, d))
            assert.is_true(math.abs(a - w[3]) <= 0.06,
              string.format("%s %s at %.4f strength %.3f to %.3f", what, tex, at, w[3], a))
          else
            assert.is_true(a <= 0.06 or size(t) < 1,
              string.format("%s %s at %.4f showed at %.3f", what, tex, at, a))
          end
          was[t] = { x, y, a, size(t) }
        else
          if w then
            assert.is_true(w[3] <= 0.06 or w[4] < 1,
              string.format("%s %s at %.4f hid at %.3f", what, tostring(t:GetTexture()), at, w[3]))
          end
          was[t] = nil
        end
      end
    end
  end

  local function shipped()
    local found
    local tns = { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\", RegisterNextTheme = function(t) found = t end }
    assert(loadfile(THEMES .. "themes/next/Dracthyr.lua"))("BetterBags-Themes", tns)
    UseNextTheme({ Palette = found.Palette, Textures = found.Textures, Panel = { Hatch = found.Panel.Hatch } })
    return found.Panel.Hatch
  end

  before_each(function()
    savedRandom = hatch.Random
    seeded()
    hatch:Init()
    theme(copy(HATCH))
  end)

  after_each(function()
    hatch:Init()
    hatch.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Hatch.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Hatch)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Hatch.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Hatch }, with.PanelEngines)
    end)
  end)

  describe("Check", function()
    it("finds nothing wrong with a whole hatch", function()
      assert.are.same({}, hatch:Check(copy(HATCH)))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(HATCH)
      s.Open.Egg.Colour = "White"
      s.Close.Scales.Wings = 2
      s.Close.Flame = 4
      local problems = hatch:Check(s)
      assert.is_true(has(problems, "Panel.Hatch.Open.Egg.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Hatch.Close.Scales.Wings: no such part"))
      assert.is_true(has(problems, "Panel.Hatch.Close.Flame: a table"))
    end)

    it("needs a Reveal inside the bank's second, a Hide, and the panel faded out by it", function()
      local s = copy(HATCH)
      s.Open.Reveal = { 0.6, 1.2 }
      s.Close.Hide = nil
      local problems = hatch:Check(s)
      assert.is_true(has(problems, "Panel.Hatch.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Hatch.Close.Hide: more than nothing"))
      s = copy(HATCH)
      s.Close.Vanish = { 0.1, 0.5 }
      assert.is_true(has(hatch:Check(s), "Panel.Hatch.Close.Vanish: ends by Hide"))
    end)

    it("needs every window, range, count and size a run reads", function()
      local s = copy(HATCH)
      s.Open.Egg.Size = 0
      s.Open.Egg.Appear = { 0.2, 0.1 }
      s.Open.Egg.Rock = { -1, 2 }
      s.Open.Cracks.Frames = 1.5
      s.Open.Cracks.GlowColor = 3
      s.Open.Shell.Across = 0
      s.Open.Shell.Speed = { 200, 100 }
      s.Open.Shell.Life = 0
      s.Open.Flash.Size = 0
      s.Open.Sparks.Count = 0
      s.Close.Cells.Burn = 0
      s.Close.Cells.Stagger = -1
      s.Close.Cells.Char = 4
      s.Close.Flame.Width = 0
      s.Close.Flame.Colors = { 3 }
      s.Close.Scales.Sway = { -1, 2 }
      s.Close.Scales.Reach = -5
      s.Close.Sparks.Size = { 0, 2 }
      local problems = hatch:Check(s)
      assert.is_true(has(problems, "Panel.Hatch.Open.Egg.Size: more than nothing"))
      assert.is_true(has(problems, "Panel.Hatch.Open.Egg.Appear: two numbers from 0, the first earlier"))
      assert.is_true(has(problems, "Panel.Hatch.Open.Egg.Rock: how far and how many a second, neither below 0"))
      assert.is_true(has(problems, "Panel.Hatch.Open.Cracks.Frames: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Hatch.Open.Cracks.GlowColor: a palette name"))
      assert.is_true(has(problems, "Panel.Hatch.Open.Shell.Across: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Hatch.Open.Shell.Speed: two numbers no less than nothing, the first no larger"))
      assert.is_true(has(problems, "Panel.Hatch.Open.Shell.Life: more than nothing"))
      assert.is_true(has(problems, "Panel.Hatch.Open.Flash.Size: more than nothing"))
      assert.is_true(has(problems, "Panel.Hatch.Open.Sparks.Count: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Hatch.Close.Cells.Burn: more than nothing"))
      assert.is_true(has(problems, "Panel.Hatch.Close.Cells.Stagger: no less than nothing"))
      assert.is_true(has(problems, "Panel.Hatch.Close.Cells.Char: a palette name"))
      assert.is_true(has(problems, "Panel.Hatch.Close.Flame.Width: more than nothing"))
      assert.is_true(has(problems, "Panel.Hatch.Close.Flame.Colors: palette names"))
      assert.is_true(has(problems, "Panel.Hatch.Close.Scales.Sway: how far and how many a second, neither below 0"))
      assert.is_true(has(problems, "Panel.Hatch.Close.Scales.Reach: no less than nothing"))
      assert.is_true(has(problems, "Panel.Hatch.Close.Sparks.Size: two numbers more than nothing, the first no larger"))
    end)

    it("needs the part each part belongs to", function()
      local s = copy(HATCH)
      s.Open.Egg = nil
      s.Close.Cells = nil
      local problems = hatch:Check(s)
      for _, name in ipairs({ "Cracks", "Shell", "Flash", "Emerge", "Sparks" }) do
        assert.is_true(has(problems, "Panel.Hatch.Open." .. name .. ": needs Egg"), name)
      end
      for _, name in ipairs({ "Flame", "Scales", "Sparks" }) do
        assert.is_true(has(problems, "Panel.Hatch.Close." .. name .. ": needs Cells"), name)
      end
      s = copy(HATCH)
      s.Open.Shell = nil
      assert.is_true(has(hatch:Check(s), "Panel.Hatch.Open.Egg: needs Shell"))
    end)

    it("needs the egg grown before it cracks, cracked before it bursts, burst before the body grows, the body grown "
      .. "before the panel shows", function()
      local s = copy(HATCH)
      s.Open.Egg.Appear = { 0, 0.5 }
      s.Open.Cracks.Time = { 0.2, 0.5 }
      s.Open.Emerge.Grow = { 0.4, 0.7 }
      s.Open.Away = { 0.8, 0.9 }
      s.Open.Sparks.Born = { 0.4, 0.5 }
      local problems = hatch:Check(s)
      assert.is_true(has(problems, "Panel.Hatch.Open.Egg.Appear: ends by Burst"))
      assert.is_true(has(problems, "Panel.Hatch.Open.Cracks.Time: ends by the egg's Burst"))
      assert.is_true(has(problems, "Panel.Hatch.Open.Emerge.Grow: from no earlier than the egg's Burst"))
      assert.is_true(has(problems, "Panel.Hatch.Open.Emerge.Grow: ends by Reveal's start"))
      assert.is_true(has(problems, "Panel.Hatch.Open.Away: from no earlier than Reveal's end"))
      assert.is_true(has(problems, "Panel.Hatch.Open.Sparks.Born: from no earlier than the egg's Burst"))
      s = copy(HATCH)
      s.Open.Egg.Burst = 0.7
      s.Open.Emerge = nil
      assert.is_true(has(hatch:Check(s), "Panel.Hatch.Open.Egg.Burst: by Reveal's start"))
      s = copy(HATCH)
      s.Open.Away = nil
      assert.is_true(has(hatch:Check(s), "Panel.Hatch.Open.Away: two numbers from 0, the first earlier"))
    end)

    it("needs the cells over the panel before it fades, the flame after it has gone, the sparks born in the sweep",
      function()
        local s = copy(HATCH)
        s.Close.Cells.In = { 0.1, 0.2 }
        s.Close.Cells.Sweep = { 0.2, 0.6 }
        s.Close.Sparks.Born = { 0.25, 0.7 }
        local problems = hatch:Check(s)
        assert.is_true(has(problems, "Panel.Hatch.Close.Cells.In: up by Vanish's start"))
        assert.is_true(has(problems, "Panel.Hatch.Close.Cells.Sweep: from no earlier than Vanish's end"))
        assert.is_true(has(problems, "Panel.Hatch.Close.Sparks.Born: inside the cells' Sweep"))
      end)

    it("needs windows from 0, the egg rocked at most MAX_ROCK degrees, the flash once the egg is there (review 1, 2)",
      function()
        local s = copy(HATCH)
        s.Open.Egg.Appear = { -0.1, 0.1 }
        s.Close.Vanish = { -0.05, 0.28 }
        s.Open.Egg.Rock = { hatch.MAX_ROCK + 1, 2 }
        local problems = hatch:Check(s)
        assert.is_true(has(problems, "Panel.Hatch.Open.Egg.Appear: two numbers from 0, the first earlier"))
        assert.is_true(has(problems, "Panel.Hatch.Close.Vanish: two numbers from 0, the first earlier"))
        assert.is_true(has(problems, "Panel.Hatch.Open.Egg.Rock: at most " .. hatch.MAX_ROCK .. " degrees"))
        s = copy(HATCH)
        s.Open.Flash.Time = { 0.05, 0.3 }
        assert.is_true(has(hatch:Check(s), "Panel.Hatch.Open.Flash.Time: from no earlier than the egg's Appear end"))
      end)

    it("needs art for every part it draws", function()
      local s = copy(HATCH)
      s.Open.Egg.Texture = nil
      s.Open.Cracks.Glow = {}
      s.Close.Cells.Embers = {}
      s.Close.Flame.Texture = nil
      local problems = hatch:Check(s)
      assert.is_true(has(problems, "Panel.Hatch.Open.Egg.Texture: a texture"))
      assert.is_true(has(problems, "Panel.Hatch.Open.Cracks.Glow: a texture"))
      assert.is_true(has(problems, "Panel.Hatch.Close.Cells.Embers: a texture"))
      assert.is_true(has(problems, "Panel.Hatch.Close.Flame.Texture: a texture"))
    end)

    it("takes a hatch with only the parts it has", function()
      assert.are.same({}, hatch:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3, Vanish = { 0, 0.3 } } }))
    end)

    it("finds nothing wrong with the hatch of any theme the addon ships, its palette names all there", function()
      local sonataNext = FreshNextThemes()
      local loader = dofile("tools/next_theme_check/themes.lua")
      local keys = loader.Load()
      local checked = {}
      for _, key in ipairs(keys) do
        local resolved = sonataNext:Resolve(key)
        local P = resolved.Panel and resolved.Panel.Hatch
        if P ~= nil then
          table.insert(checked, key)
          assert.are.same({}, hatch:Check(P), key)
          local names = {}
          local O, C = P.Open or {}, P.Close or {}
          for _, M in ipairs({ O.Sparks, C.Flame, C.Scales, C.Sparks }) do
            for _, n in ipairs(M and M.Colors or {}) do table.insert(names, n) end
          end
          for _, n in ipairs({ O.Cracks and O.Cracks.GlowColor, C.Cells and C.Cells.Char,
            C.Cells and C.Cells.EmberColor }) do
            table.insert(names, n)
          end
          for _, n in ipairs(names) do
            assert.is_not_nil(resolved.Palette[n], key .. " names no color " .. n)
          end
        end
      end
      print("themes with a hatch: " .. (#checked > 0 and table.concat(checked, ", ") or "none yet"))
      FreshNextThemes()
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(hatch:Spec())
      assert.is_false(hatch:Opens())
      assert.is_false(hatch:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.are.equal(0.84, hatch:OpenTime())
      assert.are.equal(0.84, hatch:OpenLock())
      assert.are.equal(0.3, hatch:CloseTime())
    end)

    it("knows when each phase's last part has gone", function()
      assert.is_true(near(hatch:ClearTime("Open"), OPEN_CLEAR), hatch:ClearTime("Open"))
      assert.is_true(near(hatch:ClearTime("Close"), CLOSE_CLEAR), hatch:ClearTime("Close"))
      local s = copy(HATCH)
      s.Close.Scales = nil
      theme(s)
      -- The last cell starts by 0.7 and burns 0.4; the last spark born at 0.6 lives 0.4.
      assert.is_true(near(hatch:ClearTime("Close"), 1.1), hatch:ClearTime("Close"))
      s.Close.Cells.Burn = 0.2
      theme(s)
      assert.is_true(near(hatch:ClearTime("Close"), 1.0), hatch:ClearTime("Close"))
      s.Open.Shell.Life = 0.3
      theme(s)
      -- The away's end, 0.94, then the last spark's 0.9.
      assert.is_true(near(hatch:ClearTime("Open"), 0.94), hatch:ClearTime("Open"))
      s.Open = { Reveal = { 0.2, 0.5 } }
      theme(s)
      assert.is_true(near(hatch:ClearTime("Open"), 0.5), hatch:ClearTime("Open"))
    end)

    it("lists in its key tables every key the test hatch gives", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      local O, C = HATCH.Open, HATCH.Close
      each(HATCH, hatch.KEYS, "Hatch")
      each(O, hatch.OPEN_KEYS, "Open")
      each(O.Egg, hatch.EGG_KEYS, "Egg")
      each(O.Cracks, hatch.CRACKS_KEYS, "Cracks")
      each(O.Shell, hatch.SHELL_KEYS, "Shell")
      each(O.Flash, hatch.FLASH_KEYS, "Flash")
      each(O.Emerge, hatch.EMERGE_KEYS, "Emerge")
      each(O.Sparks, hatch.SPARKS_KEYS, "Sparks")
      each(C, hatch.CLOSE_KEYS, "Close")
      each(C.Cells, hatch.CELLS_KEYS, "Cells")
      each(C.Flame, hatch.FLAME_KEYS, "Flame")
      each(C.Scales, hatch.SCALES_KEYS, "Scales")
      each(C.Sparks, hatch.SPARKS_KEYS, "Sparks")
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels, taking no mouse", function()
      local layer = hatch:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(35, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = hatch:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(hatch:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("hatching out of an egg", function()
    -- The crack stages: 4 over 0.12 to 0.4, each 0.07, each kicking the egg 4% larger and back over 0.1 (the largest
    -- kick under way, never their sum).
    local function kick(t)
      local k = 0
      for n = 1, 4 do
        local d = (t - (0.12 + 0.07 * (n - 1))) / hatch.KICK_TIME
        if d > 0 then k = math.max(k, hatch.KICK * math.sin(math.pi * math.min(d, 1))) end
      end
      return k
    end

    -- Where the egg puts a point of its own at rest (x, y) at time t before its burst: grown and kicked about its
    -- middle, rocked about its bottom middle.
    local function pose(x, y, t)
      local g = (0.6 + 0.4 * smoothstep(0, 0.1, t)) * (1 + kick(t))
      x, y = CX + (x - CX) * g, CY + (y - CY) * g
      local u = math.max(0, math.min(1, (t - 0.1) / (0.44 - 0.1)))
      local angle = math.rad(8) * math.sin(math.pi * u) * math.sin(2 * math.pi * 2 * (t - 0.1))
      local c, s = math.cos(angle), math.sin(angle)
      local dx, dy = x - CX, y - 500
      return CX + dx * c - dy * s, 500 + dx * s + dy * c
    end

    it("shows the panel over its Reveal, none before", function()
      local run = hatch:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.5))
      assert.is_true(near(run:Unfold(0.73), smoothstep(0.62, 0.84, 0.73)))
      assert.are.equal(1, run:Unfold(0.84))
      run:Release()
    end)

    it("lays the egg in the body's middle as Across x Down pieces of its art, tiling it exactly", function()
      local run = hatch:Begin(panelOn(), "Open")
      run:Unfold(0.1)
      assert.are.equal(6, #run.pieces)
      local area = 0
      for _, p in ipairs(run.pieces) do
        local l, r, b, tp = box(p.texture)
        assert.is_true(l >= 1100 - 1e-6 and r <= 1300 + 1e-6 and b >= 500 - 1e-6 and tp <= 700 + 1e-6)
        assert.is_true(near(r - l, 100) and near(tp - b, 200 / 3))
        area = area + (r - l) * (tp - b)
        assert.are.equal("egg.png", p.texture:GetTexture())
        -- Its art the egg's where it lies: across from its column, down from its row.
        local uv = { p.texture:GetTexCoord() }
        assert.is_true(near(uv[1], (p.i - 1) / 2) and near(uv[5], p.i / 2), "u")
        assert.is_true(near(uv[2], (p.j - 1) / 3) and near(uv[4], p.j / 3), "v")
        assert.is_true(near(alpha(p.texture), 1))
      end
      assert.is_true(near(area, 200 * 200))
      run:Release()
    end)

    it("holds the egg to 0.7 of a body too small for it", function()
      local run = hatch:Begin({ side = "RIGHT", BodyRect = function() return 1000, 900, 150, 210, 1 end }, "Open")
      run:Unfold(0.1)
      local l, r, b, tp = math.huge, -math.huge, math.huge, -math.huge
      for _, p in ipairs(run.pieces) do
        local a, c, d, e = box(p.texture)
        l, r, b, tp = math.min(l, a), math.max(r, c), math.min(b, d), math.max(tp, e)
      end
      assert.is_true(near(r - l, 105) and near(tp - b, 105), (r - l) .. " " .. (tp - b))
      assert.is_true(near((l + r) / 2, 1105) and near((b + tp) / 2, 825))
      run:Release()
    end)

    it("grows the egg from 0.6 of its size and fades it in over Appear", function()
      local run = hatch:Begin(panelOn(), "Open")
      run:Unfold(0.05)
      local l, r = math.huge, -math.huge
      for _, p in ipairs(run.pieces) do
        local a, c = box(p.texture)
        l, r = math.min(l, a), math.max(r, c)
        assert.is_true(near(alpha(p.texture), 0.5))
      end
      assert.is_true(near(r - l, 160), r - l)
      run:Release()
    end)

    it("rocks the egg about its bottom middle, still as it has grown and as it bursts, kicked at each crack", function()
      local run = hatch:Begin(panelOn(), "Open")
      for _, at in ipairs({ 0.1, 0.2, 0.27, 0.35, 0.44 }) do
        run:Unfold(at)
        for _, p in ipairs(run.pieces) do
          local x, y = middle(p.texture)
          local ex, ey = pose(1100 + (p.i - 0.5) * 100, 700 - (p.j - 0.5) * 200 / 3, at)
          assert.is_true(near(x, ex, 1e-4) and near(y, ey, 1e-4), string.format("%.2f: %.3f, %.3f", at, x - ex, y - ey))
        end
      end
      run:Release()
    end)

    it("kicks the egg no more than KICK however many stages overlap (review 1)", function()
      local s = copy(HATCH)
      s.Open.Cracks.Frames, s.Open.Cracks.Time = 40, { 0.1, 0.2 }
      theme(s)
      local run = hatch:Begin(panelOn(), "Open")
      for at = 0.1, 0.44, 0.005 do
        assert.is_true(run:kick(at) <= hatch.KICK + 1e-9, at .. " " .. run:kick(at))
      end
      run:Release()
    end)

    it("cracks the egg a stage at a time, each over its share of Time, the cracks on every piece where they lie",
      function()
        local run = hatch:Begin(panelOn(), "Open")
        run:Unfold(0.225)
        for _, p in ipairs(run.pieces) do
          assert.are.equal(4, #p.cracks)
          for k, c in ipairs(p.cracks) do
            local want = smoothstep(0.12 + 0.07 * (k - 1), 0.12 + 0.07 * k, 0.225)
            if want > 0 then
              assert.is_true(near(alpha(c), want * GOLD[4]), k .. " " .. alpha(c))
              assert.are.equal("cracks.png", c:GetTexture())
              assert.are.equal("ADD", c:GetBlendMode())
              local uv = { c:GetTexCoord() }
              assert.is_true(near(uv[1], ((k - 1) + (p.i - 1) / 2) / 4) and near(uv[5], ((k - 1) + p.i / 2) / 4))
              -- Over its piece exactly.
              assert.are.same(corners(p.texture), corners(c))
            else
              assert.is_false(c:IsShown())
            end
          end
        end
        run:Release()
      end)

    it("lights the egg from inside as it cracks, beating, and puts the light out as it bursts", function()
      local run = hatch:Begin(panelOn(), "Open")
      run:Unfold(0.11)
      assert.is_false(run.glow:IsShown())
      run:Unfold(0.3)
      local a = alpha(run.glow)
      assert.is_true(a > 0.2, a)
      local l, r, b, tp = box(run.glow)
      assert.is_true(near((l + r) / 2, CX) and near((b + tp) / 2, CY))
      assert.is_true(r - l <= 400 + 1e-6 and tp - b <= 600 + 1e-6)
      -- A halo behind the egg, never over it (over it, it tinted the whole shell).
      assert.is_true(select(2, run.glow:GetDrawLayer()) < select(2, run.pieces[1].texture:GetDrawLayer()))
      run:Unfold(0.44 + 0.16)
      assert.is_false(run.glow:IsShown())
      run:Release()
    end)

    it("fades the cracks over the first half of the shell's Life as the pieces fly (review 5)", function()
      local run = hatch:Begin(panelOn(), "Open")
      local flown = 0.1
      run:Unfold(0.44 + flown)
      local p = run.pieces[1]
      local live = 1 - smoothstep(0.4 * 0.55, 0.55, flown)
      local fade = 1 - smoothstep(0, 0.5 * 0.55, flown)
      assert.is_true(fade < 0.9)
      assert.is_true(near(alpha(p.cracks[4]), GOLD[4] * live * fade, 1e-6), alpha(p.cracks[4]))
      run:Release()
    end)

    it("bursts the pieces out from the egg's middle, turning and falling, fading over the shell's Life", function()
      local run = hatch:Begin(panelOn(), "Open")
      run:Unfold(0.44)
      local at = {}
      for _, p in ipairs(run.pieces) do
        local x, y = middle(p.texture)
        at[p] = { x, y }
      end
      run:Unfold(0.54)
      for _, p in ipairs(run.pieces) do
        local x, y = middle(p.texture)
        local x0, y0 = at[p][1], at[p][2]
        -- Further from the middle, out from it on its own side.
        assert.is_true((x - CX) ^ 2 + (y - CY) ^ 2 > (x0 - CX) ^ 2 + (y0 - CY) ^ 2, p.i .. " " .. p.j)
        assert.is_true((x - CX) * (x0 - CX) > 0, "side")
        assert.is_true(alpha(p.texture) > 0.9)
      end
      -- Falling: a top piece goes up less in the second tenth than in the first.
      local top = run.pieces[1]
      run:Unfold(0.49)
      local _, y1 = middle(top.texture)
      run:Unfold(0.54)
      local _, y2 = middle(top.texture)
      assert.is_true(y2 - y1 < y1 - at[top][2])
      run:Unfold(0.44 + 0.55)
      for _, p in ipairs(run.pieces) do
        assert.is_false(p.texture:IsShown())
        for _, c in ipairs(p.cracks) do assert.is_false(c:IsShown()) end
      end
      run:Release()
    end)

    it("swells one soft flash of light from the egg's middle over Flash's Time, inside the body", function()
      local run = hatch:Begin(panelOn(), "Open")
      run:Unfold(0.39)
      assert.is_false(run.flash:IsShown())
      run:Unfold(0.55)
      local l, r, b, tp = box(run.flash)
      assert.is_true(near((l + r) / 2, CX) and near((b + tp) / 2, CY))
      assert.is_true(near(alpha(run.flash), math.sin(math.pi * 0.5)))
      assert.is_true(r - l > 200 and r - l <= 400 + 1e-6)
      run:Unfold(0.7)
      assert.is_false(run.flash:IsShown())
      run:Release()
    end)

    it("grows the body's own art out of the egg to the whole body over Grow, its art in place", function()
      local run = hatch:Begin(panelOn(), "Open")
      run:Unfold(0.43)
      assert.is_false(run.emerge:IsShown())
      run:Unfold(0.53)
      local p = smoothstep(0.44, 0.62, 0.53)
      local l, r, b, tp = box(run.emerge)
      assert.is_true(near(l, 1100 - 100 * p) and near(r, 1300 + 100 * p))
      assert.is_true(near(b, 500 - 200 * p) and near(tp, 700 + 200 * p))
      -- The art the body's, where it lies on the body: tiled every 200 from its top left.
      assert.is_true(near(uLeft(run.emerge), (l - L) / 200))
      -- Faint while it is small (under the flash), whole by EMERGE_IN of its growth: no hard-edged square.
      assert.is_true(near(alpha(run.emerge), smoothstep(0.44, 0.44 + hatch.EMERGE_IN * 0.18, 0.53)))
      assert.is_true(alpha(run.emerge) < 1)
      run:Unfold(0.62)
      l, r, b, tp = box(run.emerge)
      assert.is_true(near(l, L) and near(r, R) and near(b, B) and near(tp, T))
      run:Unfold(0.89)
      assert.is_true(near(alpha(run.emerge), 1 - smoothstep(0.84, 0.94, 0.89)))
      run:Unfold(0.94)
      assert.is_false(run.emerge:IsShown())
      run:Release()
    end)

    it("throws sparks out of the egg as it bursts", function()
      local run = hatch:Begin(panelOn(), "Open")
      assert.are.equal(6, #run.sparks)
      for _, sp in ipairs(run.sparks) do
        assert.is_true(sp.born >= 0.44 and sp.born <= 0.5)
        assert.is_true(near(sp.x, CX, 50) and near(sp.y, CY, 50))
      end
      run:Release()
    end)

    it("stays inside the body or its inner side's reach, moving smoothly, every quad the right way round, on either "
      .. "side and at a scale", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, s in ipairs({ 1, 0.5 }) do
          local run = hatch:Begin(panelOn(side, s), "Open")
          for at = 0, OPEN_CLEAR, 0.01 do
            run:Unfold(at)
            inside(run, 600 * s, 400 * s, 60 * s, side, side .. " " .. s .. " " .. at)
          end
          smooth(run, 0, OPEN_CLEAR, 0.0005, 6, side .. " " .. s)
          run:Release()
        end
      end
    end)

    it("draws the mirror image on a panel on the left of the screen, its tiled art the right way round", function()
      for _, at in ipairs({ 0.05, 0.27, 0.44, 0.5, 0.7, 0.9 }) do
        seeded()
        local right = hatch:Begin(panelOn("RIGHT"), "Open")
        right:Unfold(at)
        seeded()
        local left = hatch:Begin(panelOn("LEFT"), "Open")
        left:Unfold(at)
        assert.are.same(shapes(right), shapes(left, true), tostring(at))
        if at == 0.7 then
          assert.is_true(near(uLeft(left.emerge), 0))
          assert.is_true(near(uLeft(right.emerge), 0))
        end
        right:Release()
        left:Release()
      end
    end)
  end)

  describe("held in by the body's sides", function()
    it("fades a part as its leading edge nears the outer side, the top or the bottom, and holds it in (review 3)",
      function()
        local run = hatch:Begin(panelOn(), "Open")
        local band = math.max(8 * 0.5, hatch.FADE)
        local function at(x, y, wantX, wantY, wantShows)
          local hx, hy, shows = run:held(x, y, 8, 8, 0)
          assert.is_true(near(hx, wantX) and near(hy, wantY) and near(shows, wantShows),
            string.format("%.2f, %.2f: %.2f, %.2f, %.3f", x, y, hx, hy, shows))
        end
        at(R - 10, CY, R - 10, CY, 2 / band)
        at(CX, T - 9, CX, T - 9, 1 / band)
        at(CX, B + 11, CX, B + 11, 3 / band)
        at(R + 5, T + 5, R - 8, T - 8, 0)
        at(CX, CY, CX, CY, 1)
        run:Release()
      end)
  end)

  describe("charred to embers by evoker flame", function()
    -- The front crosses from the outer side (x 1400) at 0.28 to the inner (1000) at 0.6.
    local function front(t)
      return R - 400 * (t - 0.28) / 0.32
    end

    it("fades the panel over Vanish and hides it at Hide", function()
      local run = hatch:Begin(panelOn(), "Close")
      assert.are.equal(1, run:Raise(0.1))
      assert.is_true(near(run:Raise(0.2), 1 - smoothstep(0.12, 0.28, 0.2)))
      assert.are.equal(0, run:Raise(0.3))
      run:Release()
    end)

    it("turns the body to cells of its own art over In, tiling it exactly", function()
      local run = hatch:Begin(panelOn(), "Close")
      run:Raise(0.08)
      assert.are.equal(24, #run.cells)
      local area = 0
      for _, c in ipairs(run.cells) do
        local l, r, b, tp = box(c.texture)
        area = area + (r - l) * (tp - b)
        assert.is_true(near(alpha(c.texture), smoothstep(0.04, 0.12, 0.08)))
        assert.is_true(near(uLeft(c.texture), (l - L) / 200))
      end
      assert.is_true(near(area, 400 * 600))
      run:Release()
    end)

    it("burns the cells from the outer side in, each Stagger at most behind the front", function()
      local run = hatch:Begin(panelOn(), "Close")
      for _, c in ipairs(run.cells) do
        local due = 0.28 + 0.32 * (R - c.cx) / 400
        assert.is_true(c.start >= due - 1e-6 and c.start <= due + 0.1 + 1e-6, c.start .. " " .. due)
      end
      run:Release()
    end)

    it("chars a cell toward Char, its embers glowing then dying, then flakes it away over Burn", function()
      local run = hatch:Begin(panelOn(), "Close")
      local c = run.cells[1]
      local at = c.start + 0.4 * 0.15
      run:Raise(at)
      local k = smoothstep(0, 0.3, 0.15)
      local col = color(c.texture)
      assert.is_true(near(col[1], 1 + (CHAR[1] - 1) * k) and near(col[3], 1 + (CHAR[3] - 1) * k))
      assert.is_true(near(alpha(c.embers), GOLD[4] * smoothstep(0.05, 0.3, 0.15)))
      assert.are.equal("ADD", c.embers:GetBlendMode())
      assert.are.same(corners(c.texture), corners(c.embers))
      -- Flaking: smaller, turned, fading.
      local l0, r0 = box(c.texture)
      run:Raise(c.start + 0.4 * 0.7)
      local l1, r1 = box(c.texture)
      -- Flaking from FLAKE of its Burn, fading as (1 - g)^3 (dim squares lingered at (1 - g)^2 from 0.4).
      local g = (0.7 - hatch.FLAKE) / (1 - hatch.FLAKE)
      assert.is_true(hatch.FLAKE <= 0.3)
      assert.is_true(near(alpha(c.texture), (1 - g) ^ 3, 1e-6))
      assert.is_true(r1 - l1 < r0 - l0)
      -- And their embers with them, (1 - g)^2: never brighter than a cell nearly gone (the review's side note).
      assert.is_true(near(alpha(c.embers), GOLD[4] * (1 - smoothstep(0.45, 0.9, 0.7)) * (1 - g) ^ 2))
      run:Raise(c.start + 0.4)
      assert.is_false(c.texture:IsShown())
      assert.is_false(c.embers:IsShown())
      run:Release()
    end)

    it("sweeps a wall of flame across at the front, inside the body, its colours turning to the last", function()
      local run = hatch:Begin(panelOn(), "Close")
      run:Raise(0.27)
      assert.is_false(run.flame:IsShown())
      run:Raise(0.44)
      local l, r, b, tp = box(run.flame)
      assert.is_true(near((l + r) / 2, front(0.44)) and near(r - l, 60))
      assert.is_true(near(b, B) and near(tp, T))
      assert.are.equal("ADD", run.flame:GetBlendMode())
      local col = color(run.flame)
      assert.is_true(near(col[1], BLUE[1] + (RED[1] - BLUE[1]) * 0.5))
      -- Cut at the body's outer side as it starts.
      run:Raise(0.29)
      l, r = box(run.flame)
      assert.is_true(near(r, R) and near(l, front(0.29) - 30), l .. " " .. r)
      -- Its art flowing up.
      local v1 = select(2, run.flame:GetTexCoord())
      run:Raise(0.3)
      local v2 = select(2, run.flame:GetTexCoord())
      assert.is_true(near(v2 - v1, 2 * 0.01))
      run:Raise(0.6)
      assert.is_false(run.flame:IsShown())
      run:Release()
    end)

    it("sheds Each glowing scales from each cell as it flakes, rising and drifting toward the inner side", function()
      local run = hatch:Begin(panelOn(), "Close")
      assert.are.equal(48, #run.scales)
      for _, sc in ipairs(run.scales) do
        local c = sc.cell
        assert.is_true(sc.born >= c.start + 0.4 * 0.4 - 1e-6 and sc.born <= c.start + 0.8 * 0.4 + 1e-6)
        assert.is_true(sc.x >= c.x0 and sc.x <= c.x1 and sc.y >= c.y0 and sc.y <= c.y1)
      end
      local sc = run.scales[1]
      run:Raise(sc.born + 0.1)
      local x1, y1 = middle(sc.texture)
      run:Raise(sc.born + 0.2)
      local x2, y2 = middle(sc.texture)
      assert.is_true(x2 < x1, "toward the inner side")
      assert.is_true(y2 > y1 or near(y2, T - sc.size * math.sqrt(2) / 2, 1e-6), "rising")
      run:Raise(sc.born + 0.6)
      assert.is_false(sc.texture:IsShown())
      run:Release()
    end)

    it("throws sparks up from the front", function()
      local run = hatch:Begin(panelOn(), "Close")
      for _, sp in ipairs(run.sparks) do
        assert.is_true(sp.born >= 0.3 and sp.born <= 0.6)
        assert.is_true(near(sp.x, front(sp.born), 1e-6))
        assert.is_true(sp.vy > 0 and sp.vx < 0)
      end
      run:Release()
    end)

    it("chars every part at the panel's strength as it began, cells, embers, flame, scales and sparks (review 4)",
      function()
        seeded()
        local full = hatch:Begin(panelOn(), "Close")
        seeded()
        local half = hatch:Begin(panelOn(nil, nil, 0.5), "Close")
        local seen = {}
        for at = 0.05, CLOSE_CLEAR, 0.01 do
          full:Raise(at)
          half:Raise(at)
          for k, t in ipairs(full.taken) do
            if t:IsShown() then
              seen[tostring(t:GetTexture())] = true
              assert.is_true(near(alpha(half.taken[k]), 0.5 * alpha(t), 1e-9), at .. " " .. tostring(t:GetTexture()))
            end
          end
        end
        for _, file in ipairs({ "body.png", "embers.png", "flame.png", "scale.png", "spark.png" }) do
          assert.is_true(seen[file], file)
        end
        full:Release()
        half:Release()
      end)

    it("stays inside the body or its inner side's reach, moving smoothly, every quad the right way round", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, s in ipairs({ 1, 0.5 }) do
          local run = hatch:Begin(panelOn(side, s), "Close")
          for at = 0, CLOSE_CLEAR, 0.01 do
            run:Raise(at)
            inside(run, 600 * s, 400 * s, 80 * s, side, side .. " " .. s .. " " .. at)
          end
          smooth(run, 0, CLOSE_CLEAR, 0.0005, 6, side .. " " .. s)
          run:Release()
        end
      end
    end)

    it("draws the mirror image on a panel on the left of the screen, its tiled art the right way round", function()
      for _, at in ipairs({ 0.12, 0.3, 0.45, 0.6, 0.9 }) do
        seeded()
        local right = hatch:Begin(panelOn("RIGHT"), "Close")
        right:Raise(at)
        seeded()
        local left = hatch:Begin(panelOn("LEFT"), "Close")
        left:Raise(at)
        assert.are.same(shapes(right), shapes(left, true), tostring(at))
        right:Release()
        left:Release()
      end
      local left = hatch:Begin(panelOn("LEFT"), "Close")
      left:Raise(0.12)
      -- The cell drawn leftmost on a mirrored panel is the outer column, its art from 0.
      assert.is_true(near(uLeft(left.cells[4].texture), 0))
      left:Release()
    end)
  end)

  describe("the shipped numbers", function()
    it("stay inside a small bag and a full one and their reach, smoothly, both sides, both phases (review 6)", function()
      local H = shipped()
      local reach = 0
      for _, M in ipairs({ H.Open.Shell, H.Open.Sparks, H.Close.Scales, H.Close.Sparks }) do
        reach = math.max(reach, M and M.Reach or 0)
      end
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 900, 458, 1 } }) do
        local h, w, sc = size[1], size[2], size[3]
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, phase in ipairs({ "Open", "Close" }) do
            local run = hatch:Begin({ side = side, BodyRect = function() return 1000, 900, h, w, sc end }, phase)
            local clear = hatch:ClearTime(phase)
            for at = 0, clear, 0.01 do
              run:Draw(at)
              inside(run, h, w, sc * reach, side, w .. " " .. side .. " " .. phase .. " " .. at)
            end
            smooth(run, 0, clear, 0.0005, 3, w .. " " .. side .. " " .. phase)
            run:Release()
          end
        end
      end
    end)

    it("take odd numbers Check takes without error or leaving the body", function()
      local cases = {
        function(s) s.Open.Cracks.Glow, s.Open.Egg.Rock, s.Open.Flash, s.Open.Sparks = nil, nil, nil, nil end,
        function(s) s.Open.Shell.Across, s.Open.Shell.Down, s.Open.Cracks.Frames = 1, 1, 1 end,
        function(s) s.Close.Cells.Across, s.Close.Cells.Down, s.Close.Cells.Embers = 1, 1, nil end,
        function(s)
          s.Close.Cells.Stagger, s.Close.Scales.Sway, s.Close.Scales.Reach, s.Close.Sparks.Reach = nil, nil, nil, nil
          s.Open.Shell.Reach, s.Open.Sparks.Reach, s.Close.Scales.Lift, s.Open.Shell.Gravity = nil, nil, nil, nil
          s.reach = 0
        end,
        function(s) s.Open.Cracks, s.Open.Emerge, s.Close.Flame, s.Close.Cells.Char = nil, nil, nil, nil end,
        function(s) s.Open.Shell.Speed, s.Close.Sparks.Speed, s.Close.Scales.Colors = { 0, 0 }, { 0, 0 }, nil end,
      }
      for n, change in ipairs(cases) do
        local s = copy(HATCH)
        change(s)
        local reach = s.reach or 56
        s.reach = nil
        assert.are.same({}, hatch:Check(s), n)
        theme(s)
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, phase in ipairs({ "Open", "Close" }) do
            local run = hatch:Begin({ side = side, BodyRect = function() return 1000, 900, 210, 151.2, 0.7 end }, phase)
            for at = 0, hatch:ClearTime(phase), 0.01 do
              run:Draw(at)
              inside(run, 210, 151.2, reach, side, n .. " " .. side .. " " .. phase .. " " .. at)
            end
            run:Release()
          end
        end
      end
    end)
  end)

  describe("runs", function()
    it("lingers on the layer's driver until its last part has gone, then stops it", function()
      local run = hatch:Begin(panelOn(), "Close")
      run:Linger(0.3)
      assert.is_true(hatch.living[run] == true)
      for _ = 1, 170 do step(0.01) end
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)

    it("gives every texture back to the pool on Release, once", function()
      local run = hatch:Begin(panelOn(), "Close")
      local n = #run.taken
      local before = #hatch.pool
      run:Raise(0.6)
      run:Release()
      assert.are.equal(before + n, #hatch.pool)
      run:Release()
      assert.are.equal(before + n, #hatch.pool)
    end)

    it("gives back what it took when its Begin fails part way", function()
      local s = copy(HATCH)
      s.Close.Sparks.Colors = { "NoSuchColor" }
      theme(s)
      local function out()
        local pooled, n = {}, 0
        for _, t in ipairs(hatch.pool) do pooled[t] = true end
        for _, r in ipairs({ hatch:Layer():GetRegions() }) do
          if not pooled[r] then n = n + 1 end
        end
        return n
      end
      local before = out()
      assert.is_false(pcall(hatch.Begin, hatch, panelOn(), "Close"))
      assert.are.equal(before, out())
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = hatch:Begin(panel, "Close")
      run:Linger(0.3)
      local other = hatch:Begin(panelOn(), "Close")
      other:Linger(0.3)
      hatch:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(hatch.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      hatch.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = hatch:Begin(panelOn(), "Close")
      local good = hatch:Begin(panelOn(), "Close")
      bad:Linger(0.3)
      good:Linger(0.3)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(hatch.living[good] == true)
      hatch.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = hatch:Begin(panelOn(), "Close")
      run:Linger(0.3)
      hatch:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)

  -- The bank: a full bag docked at the screen's left edge has its fill (panel.fill, which BetterBags tiles with
  -- Panel.Fill) reaching past the body's edge (BetterBags next/panel.lua panelProto:FillRect), and the client tiles the
  -- fill's art from the fill's own top left: what carries the body's art tiles from there too, or it jumps at the
  -- handover. Without a FillRect (or one that says nil) it tiles from the body's corner.
  describe("on the bank", function()
    it("tiles the emerging body and the cells from where the panel's own fill starts (its FillRect: past a docked body's edge), "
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
            local run = hatch:Begin(panel, phase)
            local function body()
              local out = {}
              if phase == "Open" then
                run:Unfold(0.6)
                table.insert(out, run.emerge)
              else
                run:Raise(0.12)
                for _, c in ipairs(run.cells) do table.insert(out, c.texture) end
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
