-- chisel_spec.lua -- ns.Chisel (themes/next/Chisel.lua): a Next theme's panel opening as it is carved out of a block of
-- stone, titan runes lighting up round it, and closing as it crumbles into a rockslide of gems and rubble (Panel.Chisel;
-- the Races - Earthen theme; asked: "maybe open is the window being carved out of a stone block with glowing titan runes
-- lighting up, and close is it crumbling into a rockslide of gemstones and rubble?"). Opening, a block of raw stone
-- covers the body as chunks of a jittered mesh; runes light in turn round a ring; the chunks are chipped off top row
-- first, knocked toward the inner side and dropped, dust puffing, the body's own art under them; the panel shows under
-- it. Closing, the body turns to cells of its own art on a jittered mesh; they tremble as cracks of light run over the
-- body; then from the bottom row up they give way, sliding toward the inner side and dropping, each throwing up a gem
-- and a stone, dust puffing.
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Chisel.lua"))("BetterBags-Themes", ns)
local chisel = ns.Chisel

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

local DUST = { Texture = "Dust", Colors = { "Grey" }, Each = 1, Size = { 20, 30 }, Life = 0.5, Rise = 30, Spread = 40 }
local CHISEL = {
  Open = {
    Reveal = { 0.64, 0.84 },
    Away = { 0.84, 0.94 },
    Block = { Texture = "Stone", Color = "White", Tile = 100, Across = 2, Down = 3, Jitter = 0.3, Appear = { 0, 0.08 },
      Carve = { 0.3, 0.6 }, Stagger = 0.06, Life = 0.4, Gravity = 900, Push = 120, Spin = 160, Reach = 60 },
    Face = { Texture = "Body", Color = "White", Tile = 200 },
    Runes = { Texture = "Runes", Color = "Blue", Frames = 4, Count = 6, Size = 40, Radius = 120, Light = { 0.08, 0.32 },
      Ring = "Ring" },
    Dust = DUST,
  },
  Close = {
    Hide = 0.3,
    Vanish = { 0.12, 0.28 },
    Cells = { Texture = "Body", Color = "White", Tile = 200, Across = 4, Down = 6, Jitter = 0.3, In = { 0.04, 0.12 },
      Shake = { 0.28, 0.45 }, Tremble = 3, Cracks = "Cracks", CrackColor = "Blue", CrackTile = 100, Fall = { 0.45, 0.75 },
      Stagger = 0.08, Life = 0.6, Gravity = 900, Slide = 200, Spin = 120, Reach = 80 },
    Gems = { Texture = "Gem", Colors = { "Red", "Blue" }, Each = 1, Size = { 8, 12 }, Life = 0.7, Burst = { 80, 160 },
      Gravity = 600, Slide = 150, Spin = 300, Reach = 80 },
    Rubble = { Texture = "Rubble", Colors = { "Grey" }, Each = 1, Size = { 5, 8 }, Life = 0.5, Burst = { 60, 120 },
      Gravity = 800, Slide = 150, Spin = 200, Reach = 80 },
    Dust = DUST,
  },
}

-- The open's last part: the last chunk knocked out by 0.6, its dust living 0.5. The close's: the last cell gives way by
-- 0.75, its gem living 0.7.
local OPEN_CLEAR, CLOSE_CLEAR = 1.1, 1.45
-- The body: left 1000, top 900, 400 x 600 (to 300), its middle 1200, 600.
local L, T, B, R, CX, CY = 1000, 900, 300, 1400, 1200, 600
local WHITE, BLUE, RED, GREY = { 1, 1, 1, 1 }, { 0.3, 0.7, 1, 1 }, { 0.9, 0.2, 0.2, 1 }, { 0.6, 0.6, 0.6, 1 }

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

describe("ns.Chisel", function()
  local savedRandom

  local function theme(spec)
    UseNextTheme({
      Palette = { White = WHITE, Blue = BLUE, Red = RED, Grey = GREY },
      Textures = { Stone = "stone.png", Body = "body.png", Runes = "runes.png", Ring = "ring.png", Dust = "dust.png",
        Cracks = "cracks.png", Gem = "gem.png", Rubble = "rubble.png" },
      Panel = { Chisel = spec },
    })
  end

  local function panelOn(side, scale, strength)
    local s = scale or 1
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, 600 * s, 400 * s, s end,
      frame = strength and { GetAlpha = function() return strength end } or nil }
  end

  local function driver()
    return chisel:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded()
    local seed = 11
    chisel.Random = function()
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
    assert(loadfile(THEMES .. "themes/next/Earthen.lua"))("BetterBags-Themes", tns)
    UseNextTheme({ Palette = found.Palette, Textures = found.Textures, Panel = { Chisel = found.Panel.Chisel } })
    return found.Panel.Chisel
  end

  before_each(function()
    savedRandom = chisel.Random
    seeded()
    chisel:Init()
    theme(copy(CHISEL))
  end)

  after_each(function()
    chisel:Init()
    chisel.Random = savedRandom
    UseNextTheme()
  end)

  -- Twice a polygon's signed area (shoelace) over its corners UL, LL, LR, UR.
  local function area(t)
    local c = corners(t)
    local p = { c[1], c[2], c[4], c[3] }
    local a = 0
    for k = 1, 4 do
      local q, r = p[k], p[k % 4 + 1]
      a = a + q[1] * r[2] - r[1] * q[2]
    end
    return math.abs(a) / 2
  end

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Chisel.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Chisel)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Chisel.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Chisel }, with.PanelEngines)
    end)
  end)

  describe("Check", function()
    it("finds nothing wrong with a whole chisel", function()
      assert.are.same({}, chisel:Check(copy(CHISEL)))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(CHISEL)
      s.Open.Block.Colour = "White"
      s.Close.Gems.Wings = 2
      s.Close.Rubble = 4
      local problems = chisel:Check(s)
      assert.is_true(has(problems, "Panel.Chisel.Open.Block.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Chisel.Close.Gems.Wings: no such part"))
      assert.is_true(has(problems, "Panel.Chisel.Close.Rubble: a table"))
    end)

    it("needs a Reveal inside the bank's second, a Hide, and the panel faded out by it", function()
      local s = copy(CHISEL)
      s.Open.Reveal = { 0.6, 1.2 }
      s.Close.Hide = nil
      local problems = chisel:Check(s)
      assert.is_true(has(problems, "Panel.Chisel.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Chisel.Close.Hide: more than nothing"))
      s = copy(CHISEL)
      s.Close.Vanish = { 0.1, 0.5 }
      assert.is_true(has(chisel:Check(s), "Panel.Chisel.Close.Vanish: ends by Hide"))
    end)

    it("needs every window, range, count and size a run reads", function()
      local s = copy(CHISEL)
      s.Open.Block.Across = 0
      s.Open.Block.Appear = { 0.2, 0.1 }
      s.Open.Block.Life = 0
      s.Open.Block.Jitter = 0.5
      s.Open.Runes.Count = 1.5
      s.Open.Runes.Size = 0
      s.Open.Dust.Size = { 0, 2 }
      s.Close.Cells.Down = 0
      s.Close.Cells.Stagger = -1
      s.Close.Cells.Tremble = -2
      s.Close.Cells.CrackColor = 4
      s.Close.Gems.Burst = { 200, 100 }
      s.Close.Gems.Colors = { 3 }
      s.Close.Rubble.Reach = -5
      s.Close.Cells.In = { -0.1, 0.1 }
      local problems = chisel:Check(s)
      assert.is_true(has(problems, "Panel.Chisel.Open.Block.Across: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Chisel.Open.Block.Appear: two numbers from 0, the first earlier"))
      assert.is_true(has(problems, "Panel.Chisel.Open.Block.Life: more than nothing"))
      assert.is_true(has(problems, "Panel.Chisel.Open.Block.Jitter: from 0 to below " .. chisel.MAX_JITTER))
      assert.is_true(has(problems, "Panel.Chisel.Open.Runes.Count: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Chisel.Open.Runes.Size: more than nothing"))
      assert.is_true(has(problems, "Panel.Chisel.Open.Dust.Size: two numbers more than nothing, the first no larger"))
      assert.is_true(has(problems, "Panel.Chisel.Close.Cells.Down: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Chisel.Close.Cells.Stagger: no less than nothing"))
      assert.is_true(has(problems, "Panel.Chisel.Close.Cells.Tremble: no less than nothing"))
      assert.is_true(has(problems, "Panel.Chisel.Close.Cells.CrackColor: a palette name"))
      assert.is_true(has(problems, "Panel.Chisel.Close.Gems.Burst: two numbers no less than nothing, the first no larger"))
      assert.is_true(has(problems, "Panel.Chisel.Close.Gems.Colors: palette names"))
      assert.is_true(has(problems, "Panel.Chisel.Close.Rubble.Reach: no less than nothing"))
      assert.is_true(has(problems, "Panel.Chisel.Close.Cells.In: two numbers from 0, the first earlier"))
    end)

    it("needs the part each part belongs to", function()
      local s = copy(CHISEL)
      s.Open.Block = nil
      s.Close.Cells = nil
      local problems = chisel:Check(s)
      for _, name in ipairs({ "Face", "Runes", "Dust" }) do
        assert.is_true(has(problems, "Panel.Chisel.Open." .. name .. ": needs Block"), name)
      end
      for _, name in ipairs({ "Gems", "Rubble", "Dust" }) do
        assert.is_true(has(problems, "Panel.Chisel.Close." .. name .. ": needs Cells"), name)
      end
    end)

    it("needs the block up before carving starts, carved before the panel shows, the runes lit on it meanwhile",
      function()
        local s = copy(CHISEL)
        s.Open.Block.Appear = { 0, 0.3 }
        s.Open.Block.Carve = { 0.3, 0.7 }
        s.Open.Block.Stagger = 0.5
        s.Open.Runes.Light = { 0.05, 0.7 }
        s.Open.Away = { 0.8, 0.9 }
        local problems = chisel:Check(s)
        assert.is_true(has(problems, "Panel.Chisel.Open.Block.Appear: ends before Carve starts"))
        assert.is_true(has(problems, "Panel.Chisel.Open.Block.Carve: ends by Reveal's start"))
        assert.is_true(has(problems, "Panel.Chisel.Open.Block.Stagger: no longer than Carve"))
        assert.is_true(has(problems, "Panel.Chisel.Open.Runes.Light: from no earlier than the block's Appear end"))
        assert.is_true(has(problems, "Panel.Chisel.Open.Runes.Light: ends by Reveal's start"))
        assert.is_true(has(problems, "Panel.Chisel.Open.Away: from no earlier than Reveal's end"))
        s = copy(CHISEL)
        s.Open.Away = nil
        assert.is_true(has(chisel:Check(s), "Panel.Chisel.Open.Away: two numbers from 0, the first earlier"))
      end)

    it("needs room for the face to come in and for each rune to light (review 3)", function()
      local s = copy(CHISEL)
      s.Open.Block.Appear = { 0, 0.29 }
      s.Open.Runes.Light = { 0.29, 0.3 }
      local problems = chisel:Check(s)
      assert.is_true(has(problems, "Panel.Chisel.Open.Block.Carve: from at least " .. chisel.MIN_SPAN
        .. " after Appear's end"))
      assert.is_true(has(problems, "Panel.Chisel.Open.Runes.Light: at least " .. chisel.MIN_SPAN .. " a rune"))
    end)

    it("needs the cells over the panel before it fades, shaking after it has gone, falling once the cracks are out",
      function()
        local s = copy(CHISEL)
        s.Close.Cells.In = { 0.1, 0.2 }
        s.Close.Cells.Shake = { 0.2, 0.5 }
        s.Close.Cells.Fall = { 0.4, 0.7 }
        s.Close.Cells.Stagger = 0.5
        local problems = chisel:Check(s)
        assert.is_true(has(problems, "Panel.Chisel.Close.Cells.In: up by Vanish's start"))
        assert.is_true(has(problems, "Panel.Chisel.Close.Cells.Shake: from no earlier than Vanish's end"))
        assert.is_true(has(problems, "Panel.Chisel.Close.Cells.Fall: from no earlier than Shake's end"))
        assert.is_true(has(problems, "Panel.Chisel.Close.Cells.Stagger: no longer than Fall"))
      end)

    it("needs art for every part it draws", function()
      local s = copy(CHISEL)
      s.Open.Block.Texture = nil
      s.Open.Runes.Ring = {}
      s.Close.Cells.Cracks = {}
      s.Close.Gems.Texture = nil
      local problems = chisel:Check(s)
      assert.is_true(has(problems, "Panel.Chisel.Open.Block.Texture: a texture"))
      assert.is_true(has(problems, "Panel.Chisel.Open.Runes.Ring: a texture"))
      assert.is_true(has(problems, "Panel.Chisel.Close.Cells.Cracks: a texture"))
      assert.is_true(has(problems, "Panel.Chisel.Close.Gems.Texture: a texture"))
    end)

    it("takes a chisel with only the parts it has", function()
      assert.are.same({}, chisel:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3, Vanish = { 0, 0.3 } } }))
    end)

    it("finds nothing wrong with the chisel of any theme the addon ships, its palette names all there", function()
      local sonataNext = FreshNextThemes()
      local loader = dofile("tools/next_theme_check/themes.lua")
      local keys = loader.Load()
      local checked = {}
      for _, key in ipairs(keys) do
        local resolved = sonataNext:Resolve(key)
        local P = resolved.Panel and resolved.Panel.Chisel
        if P ~= nil then
          table.insert(checked, key)
          assert.are.same({}, chisel:Check(P), key)
          local names = {}
          local O, C = P.Open or {}, P.Close or {}
          for _, M in ipairs({ O.Dust, C.Gems, C.Rubble, C.Dust }) do
            for _, n in ipairs(M and M.Colors or {}) do table.insert(names, n) end
          end
          table.insert(names, C.Cells and C.Cells.CrackColor)
          for _, n in ipairs(names) do
            assert.is_not_nil(resolved.Palette[n], key .. " names no color " .. n)
          end
        end
      end
      print("themes with a chisel: " .. (#checked > 0 and table.concat(checked, ", ") or "none yet"))
      FreshNextThemes()
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(chisel:Spec())
      assert.is_false(chisel:Opens())
      assert.is_false(chisel:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.are.equal(0.84, chisel:OpenTime())
      assert.are.equal(0.84, chisel:OpenLock())
      assert.are.equal(0.3, chisel:CloseTime())
    end)

    it("knows when each phase's last part has gone", function()
      assert.is_true(near(chisel:ClearTime("Open"), OPEN_CLEAR), chisel:ClearTime("Open"))
      assert.is_true(near(chisel:ClearTime("Close"), CLOSE_CLEAR), chisel:ClearTime("Close"))
      local s = copy(CHISEL)
      s.Close.Gems = nil
      theme(s)
      -- The last cell starts by 0.75 and lives 0.6.
      assert.is_true(near(chisel:ClearTime("Close"), 1.35), chisel:ClearTime("Close"))
      s.Open.Dust = nil
      theme(s)
      -- The last chunk starts by 0.6 and lives 0.4.
      assert.is_true(near(chisel:ClearTime("Open"), 1.0), chisel:ClearTime("Open"))
      s.Open = { Reveal = { 0.2, 0.5 } }
      theme(s)
      assert.is_true(near(chisel:ClearTime("Open"), 0.5), chisel:ClearTime("Open"))
    end)

    it("lists in its key tables every key the test chisel gives", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      local O, C = CHISEL.Open, CHISEL.Close
      each(CHISEL, chisel.KEYS, "Chisel")
      each(O, chisel.OPEN_KEYS, "Open")
      each(O.Block, chisel.BLOCK_KEYS, "Block")
      each(O.Face, chisel.FACE_KEYS, "Face")
      each(O.Runes, chisel.RUNES_KEYS, "Runes")
      each(O.Dust, chisel.DUST_KEYS, "Dust")
      each(C, chisel.CLOSE_KEYS, "Close")
      each(C.Cells, chisel.CELLS_KEYS, "Cells")
      each(C.Gems, chisel.DEBRIS_KEYS, "Gems")
      each(C.Rubble, chisel.DEBRIS_KEYS, "Rubble")
      each(C.Dust, chisel.DUST_KEYS, "Dust")
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels, taking no mouse", function()
      local layer = chisel:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(37, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = chisel:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(chisel:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("the mesh", function()
    it("jitters the inner corners up to Jitter of a cell, the edge ones only along their edge, the body's corners still",
      function()
        local run = chisel:Begin(panelOn(), "Close")
        local m = run.mesh
        local moved = false
        for j = 0, 6 do
          for i = 0, 4 do
            local p = m[j][i]
            local gx, gy = L + 100 * i, T - 100 * j
            assert.is_true(math.abs(p.x - gx) <= 0.3 * 100 + 1e-9 and math.abs(p.y - gy) <= 0.3 * 100 + 1e-9)
            if i == 0 or i == 4 then assert.is_true(near(p.x, gx)) end
            if j == 0 or j == 6 then assert.is_true(near(p.y, gy)) end
            if i > 0 and i < 4 and j > 0 and j < 6 and (not near(p.x, gx) or not near(p.y, gy)) then moved = true end
          end
        end
        assert.is_true(moved)
        run:Release()
      end)

    it("tiles the body exactly with the cells, each corner's art where it lies on the body", function()
      local run = chisel:Begin(panelOn(), "Close")
      run:Raise(0.12)
      local sum = 0
      for _, c in ipairs(run.cells) do
        sum = sum + area(c.texture)
        local uv = { c.texture:GetTexCoord() }
        for k, p in ipairs(corners(c.texture)) do
          assert.is_true(p[1] >= L - 1e-6 and p[1] <= R + 1e-6 and p[2] >= B - 1e-6 and p[2] <= T + 1e-6)
          assert.is_true(near(uv[2 * k - 1], (p[1] - L) / 200, 1e-6) and near(uv[2 * k], (T - p[2]) / 200, 1e-6))
        end
        assert.is_true(bothRound(c.texture))
      end
      assert.is_true(near(sum, 400 * 600, 1e-3), sum)
      run:Release()
    end)

    it("never folds a tile: both triangles the client draws wound alike, at rest and moving, many meshes near the cap "
      .. "(review 1)", function()
      local s = copy(CHISEL)
      s.Close.Cells.Jitter = chisel.MAX_JITTER - 0.01
      theme(s)
      for seed = 1, 300 do
        local n = seed
        chisel.Random = function()
          n = (n * 16807) % 2147483647
          return n / 2147483647
        end
        local run = chisel:Begin(panelOn(), "Close")
        for _, at in ipairs({ 0.2, 0.7 }) do
          run:Raise(at)
          local sum = 0
          for _, c in ipairs(run.cells) do
            if c.texture:IsShown() then
              assert.is_true(bothRound(c.texture), seed .. " " .. at .. " " .. c.i .. " " .. c.j)
              sum = sum + area(c.texture)
            end
          end
          if at == 0.2 then assert.is_true(near(sum, 400 * 600, 1e-3), seed .. " " .. sum) end
        end
        run:Release()
      end
    end)

    it("draws every chunk and cell at rest on a body where each touches a side, 1 x 1 and 2 x 2 (whole, at full "
      .. "strength)", function()
      for _, n in ipairs({ 1, 2 }) do
        local s = copy(CHISEL)
        s.Open.Block.Across, s.Open.Block.Down = n, n
        s.Close.Cells.Across, s.Close.Cells.Down = n, n
        theme(s)
        local small = { side = "RIGHT", BodyRect = function() return 1000, 900, 151, 210, 1 end }
        local run = chisel:Begin(small, "Open")
        run:Unfold(0.2)
        local sum = 0
        for _, c in ipairs(run.chunks) do
          assert.is_true(c.texture:IsShown() and near(alpha(c.texture), 1), n)
          sum = sum + area(c.texture)
        end
        assert.is_true(near(sum, 151 * 210, 1e-3), n .. " " .. sum)
        run:Release()
        run = chisel:Begin(small, "Close")
        run:Raise(0.2)
        sum = 0
        for _, c in ipairs(run.cells) do
          assert.is_true(c.texture:IsShown() and near(alpha(c.texture), 1), n)
          sum = sum + area(c.texture)
        end
        assert.is_true(near(sum, 151 * 210, 1e-3), n .. " " .. sum)
        run:Release()
      end
    end)
  end)

  describe("held in by the body's sides", function()
    it("fades a small part as its leading edge nears the outer side, the top or the bottom, and holds it in", function()
      local run = chisel:Begin(panelOn(), "Open")
      local band = math.max(8 * 0.5, chisel.FADE)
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
      -- With no Reach the inner side holds it in as the others do, fading it (dust blinked out there at 0.96).
      at(L + 10, CY, L + 10, CY, 2 / band)
      at(L - 5, CY, L + 8, CY, 0)
      run:Release()
    end)
  end)

  describe("carved out of a block of stone", function()
    it("shows the panel over its Reveal, none before", function()
      local run = chisel:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.5))
      assert.is_true(near(run:Unfold(0.74), smoothstep(0.64, 0.84, 0.74)))
      assert.are.equal(1, run:Unfold(0.84))
      run:Release()
    end)

    it("covers the body with the block's chunks, faded in over Appear, its art the stone's where it lies", function()
      local run = chisel:Begin(panelOn(), "Open")
      run:Unfold(0.04)
      assert.are.equal(6, #run.chunks)
      local sum = 0
      for _, c in ipairs(run.chunks) do
        assert.is_true(near(alpha(c.texture), smoothstep(0, 0.08, 0.04)))
        assert.are.equal("stone.png", c.texture:GetTexture())
        sum = sum + area(c.texture)
        local uv = { c.texture:GetTexCoord() }
        local p = corners(c.texture)[1]
        assert.is_true(near(uv[1], (p[1] - L) / 100, 1e-6) and near(uv[2], (T - p[2]) / 100, 1e-6))
      end
      assert.is_true(near(sum, 400 * 600, 1e-3))
      run:Release()
    end)

    it("brings the body's own art in under the block before any chunk leaves, whole by Carve's start", function()
      local run = chisel:Begin(panelOn(), "Open")
      run:Unfold(0.08)
      assert.is_false(run.face:IsShown())
      run:Unfold(0.2)
      assert.is_true(near(alpha(run.face), smoothstep(0.08, 0.3, 0.2)))
      run:Unfold(0.3)
      assert.is_true(near(alpha(run.face), 1))
      local l, r, b, tp = box(run.face)
      assert.is_true(near(l, L) and near(r, R) and near(b, B) and near(tp, T))
      assert.is_true(near(uLeft(run.face), 0))
      assert.is_true(select(2, run.face:GetDrawLayer()) < select(2, run.chunks[1].texture:GetDrawLayer()))
      run:Unfold(0.89)
      assert.is_true(near(alpha(run.face), 1 - smoothstep(0.84, 0.94, 0.89)))
      run:Release()
    end)

    it("lights the runes in turn round a ring in the body's middle, each flaring to full and settling", function()
      local run = chisel:Begin(panelOn(), "Open")
      assert.are.equal(6, #run.runes)
      run:Unfold(0.14)
      -- Rune 2 is half through its turn (0.12 to 0.16): at its flare's peak.
      local r2 = run.runes[2]
      assert.is_true(near(alpha(r2.texture), 1), alpha(r2.texture))
      local x, y = middle(r2.texture)
      local angle = math.pi / 2 - 2 * math.pi / 6
      assert.is_true(near(x, CX + 120 * math.cos(angle), 1e-6) and near(y, CY + 120 * math.sin(angle), 1e-6))
      local l, r = box(r2.texture)
      assert.is_true(near(r - l, 40 * (1 + chisel.FLARE)))
      assert.is_true(near(alpha(run.runes[1].texture), chisel.REST))
      assert.is_false(run.runes[4].texture:IsShown())
      local uv = { run.runes[2].texture:GetTexCoord() }
      assert.is_true(near(uv[1], 1 / 4) and near(uv[5], 2 / 4))
      assert.are.equal("ADD", r2.texture:GetBlendMode())
      -- The ring as lit as its runes are.
      local lit = (chisel.REST + 1 + 0) / 6
      assert.is_true(near(alpha(run.ring), lit, 1e-6), alpha(run.ring))
      run:Unfold(0.89)
      assert.is_true(near(alpha(run.runes[1].texture), chisel.REST * (1 - smoothstep(0.84, 0.94, 0.89))))
      run:Release()
    end)

    it("chips the chunks off top row first over Carve, each Stagger at most behind its row's turn", function()
      local run = chisel:Begin(panelOn(), "Open")
      for _, c in ipairs(run.chunks) do
        local due = 0.3 + (0.3 - 0.06) * (c.j - 1) / 2
        assert.is_true(c.start >= due - 1e-9 and c.start <= due + 0.06 + 1e-9, c.start .. " " .. due)
      end
      run:Release()
    end)

    it("knocks a chunk toward the inner side, drops it, turns and fades it over Life, drawn over those at rest",
      function()
        local run = chisel:Begin(panelOn(), "Open")
        local c = run.chunks[2]
        run:Unfold(c.start - 0.001)
        local x0, y0 = middle(c.texture)
        local rest = select(2, c.texture:GetDrawLayer())
        run:Unfold(c.start + 0.1)
        local x1, y1 = middle(c.texture)
        assert.is_true(x1 < x0 and y1 < y0, "in and down")
        assert.is_true(select(2, c.texture:GetDrawLayer()) > rest)
        assert.is_true(near(alpha(c.texture), 1))
        run:Unfold(c.start + 0.3)
        assert.is_true(near(alpha(c.texture), 1 - smoothstep(0.16, 0.4, 0.3)))
        run:Unfold(c.start + 0.4)
        assert.is_false(c.texture:IsShown())
        run:Release()
      end)

    it("holds a rune larger than a tiny body inside it (review 4)", function()
      local run = chisel:Begin({ side = "RIGHT", BodyRect = function() return 1000, 900, 20, 30, 0.7 end }, "Open")
      for at = 0.08, 0.6, 0.002 do
        run:Unfold(at)
        inside(run, 20, 30, 60 * 0.7, "RIGHT", tostring(at))
      end
      run:Release()
    end)

    it("pushes and drops a chunk by the panel's scale (review 4)", function()
      local function moved(scale)
        seeded()
        local run = chisel:Begin(panelOn(nil, scale), "Open")
        local c = run.chunks[5]
        run:Unfold(c.start)
        local x0, y0 = middle(c.texture)
        run:Unfold(c.start + 0.05)
        local x1, y1 = middle(c.texture)
        run:Release()
        return x1 - x0, y1 - y0
      end
      local dx1, dy1 = moved(1)
      local dx2, dy2 = moved(0.5)
      assert.is_true(dx1 < 0 and near(dx2, dx1 / 2, 1e-6) and near(dy2, dy1 / 2, 1e-6), dx1 .. " " .. dx2)
    end)

    it("puffs dust from each chunk as it is knocked out", function()
      local run = chisel:Begin(panelOn(), "Open")
      assert.are.equal(6, #run.dust)
      for _, d in ipairs(run.dust) do
        assert.is_true(near(d.born, d.tile.start))
      end
      run:Release()
    end)

    it("stays inside the body or its inner side's reach, moving smoothly, every quad the right way round, on either "
      .. "side and at a scale", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, s in ipairs({ 1, 0.5 }) do
          local run = chisel:Begin(panelOn(side, s), "Open")
          for at = 0, OPEN_CLEAR, 0.01 do
            run:Unfold(at)
            inside(run, 600 * s, 400 * s, 60 * s, side, side .. " " .. s .. " " .. at)
          end
          smooth(run, 0, OPEN_CLEAR, 0.0005, 3, side .. " " .. s)
          run:Release()
        end
      end
    end)

    it("draws the mirror image on a panel on the left of the screen, its tiled art the right way round", function()
      for _, at in ipairs({ 0.04, 0.14, 0.35, 0.5, 0.7, 0.9 }) do
        seeded()
        local right = chisel:Begin(panelOn("RIGHT"), "Open")
        right:Unfold(at)
        seeded()
        local left = chisel:Begin(panelOn("LEFT"), "Open")
        left:Unfold(at)
        assert.are.same(shapes(right), shapes(left, true), tostring(at))
        right:Release()
        left:Release()
      end
      local left = chisel:Begin(panelOn("LEFT"), "Open")
      left:Unfold(0.3)
      assert.is_true(near(uLeft(left.face), 0))
      left:Release()
    end)
  end)

  describe("crumbled into a rockslide of gems and rubble", function()
    it("fades the panel over Vanish and hides it at Hide", function()
      local run = chisel:Begin(panelOn(), "Close")
      assert.are.equal(1, run:Raise(0.1))
      assert.is_true(near(run:Raise(0.2), 1 - smoothstep(0.12, 0.28, 0.2)))
      assert.are.equal(0, run:Raise(0.3))
      run:Release()
    end)

    it("shows the cells over In", function()
      local run = chisel:Begin(panelOn(), "Close")
      run:Raise(0.08)
      assert.are.equal(24, #run.cells)
      for _, c in ipairs(run.cells) do
        assert.is_true(near(alpha(c.texture), smoothstep(0.04, 0.12, 0.08)))
      end
      run:Release()
    end)

    it("trembles the cells over Shake by no more than Tremble, still at rest before and after", function()
      local run = chisel:Begin(panelOn(), "Close")
      local rest = {}
      run:Raise(0.27)
      for _, c in ipairs(run.cells) do
        local x, y = middle(c.texture)
        rest[c] = { x, y }
      end
      local most = 0
      for at = 0.28, 0.45, 0.005 do
        run:Raise(at)
        for _, c in ipairs(run.cells) do
          local x, y = middle(c.texture)
          most = math.max(most, math.abs(x - rest[c][1]), math.abs(y - rest[c][2]))
        end
      end
      assert.is_true(most > 0.5 and most <= 3 + 1e-9, most)
      run:Raise(0.45)
      for _, c in ipairs(run.cells) do
        if c.start > 0.45 then
          local x, y = middle(c.texture)
          assert.is_true(near(x, rest[c][1], 1e-6) and near(y, rest[c][2], 1e-6))
        end
      end
      run:Release()
    end)

    it("fades a trembling cell by its reach as it shakes past the inner side (review 2)", function()
      local s = copy(CHISEL)
      s.Close.Cells.Reach = 4
      theme(s)
      local run = chisel:Begin(panelOn(), "Close")
      local seen = 0
      for at = 0.28, 0.45, 0.002 do
        run:Raise(at)
        for _, c in ipairs(run.cells) do
          local l = box(c.texture)
          if c.i == 1 and c.start > at and l < L - 0.5 then
            seen = seen + 1
            assert.is_true(near(alpha(c.texture), (l - (L - 4)) / 4, 1e-6), at .. " " .. alpha(c.texture))
          end
        end
      end
      assert.is_true(seen > 0)
      run:Release()
    end)

    it("runs cracks of light over the whole body as it shakes, out before the first cell falls", function()
      local run = chisel:Begin(panelOn(), "Close")
      run:Raise(0.27)
      assert.is_false(run.cracks:IsShown())
      run:Raise(0.38)
      local l, r, b, tp = box(run.cracks)
      assert.is_true(near(l, L) and near(r, R) and near(b, B) and near(tp, T))
      assert.is_true(alpha(run.cracks) > 0.5)
      assert.are.equal("ADD", run.cracks:GetBlendMode())
      run:Raise(0.45)
      assert.is_false(run.cracks:IsShown())
      run:Release()
    end)

    it("gives way from the bottom row up over Fall, each Stagger at most behind its row's turn", function()
      local run = chisel:Begin(panelOn(), "Close")
      for _, c in ipairs(run.cells) do
        local due = 0.45 + (0.3 - 0.08) * (6 - c.j) / 5
        assert.is_true(c.start >= due - 1e-9 and c.start <= due + 0.08 + 1e-9, c.start .. " " .. due)
      end
      run:Release()
    end)

    it("slides a cell toward the inner side and drops it, turning and fading over Life, over those at rest",
      function()
        local run = chisel:Begin(panelOn(), "Close")
        local c = run.cells[10]
        run:Raise(c.start - 0.001)
        local x0, y0 = middle(c.texture)
        local rest = select(2, c.texture:GetDrawLayer())
        run:Raise(c.start + 0.1)
        local x1, y1 = middle(c.texture)
        assert.is_true(x1 < x0 and y1 < y0)
        assert.is_true(select(2, c.texture:GetDrawLayer()) > rest)
        run:Raise(c.start + 0.6)
        assert.is_false(c.texture:IsShown())
        run:Release()
      end)

    it("throws a gem and a stone up out of each cell as it gives way, falling and sliding toward the inner side",
      function()
        local run = chisel:Begin(panelOn(), "Close")
        assert.are.equal(24, #run.gems)
        assert.are.equal(24, #run.rubble)
        for _, g in ipairs(run.gems) do
          assert.is_true(near(g.born, g.tile.start))
          assert.is_true(g.vy >= 0)
        end
        local g = run.gems[12]
        run:Raise(g.born + 0.05)
        local _, y1 = middle(g.texture)
        run:Raise(g.born + 0.4)
        local _, y2 = middle(g.texture)
        local _, y3
        run:Raise(g.born + 0.6)
        _, y3 = middle(g.texture)
        assert.is_true(y3 - y2 < y2 - y1 + 1e-6, "falling faster")
        run:Raise(g.born + 0.7)
        assert.is_false(g.texture:IsShown())
        run:Release()
      end)

    it("slides a gem toward the inner side, by the panel's scale, however it was thrown (review 4)", function()
      local s = copy(CHISEL)
      s.Close.Gems.Burst = { 0, 0 }
      s.Close.Gems.Gravity = 0
      theme(s)
      for _, scale in ipairs({ 1, 0.5 }) do
        local run = chisel:Begin(panelOn(nil, scale), "Close")
        local g = run.gems[12]
        run:Raise(g.born + 0.1)
        local x1 = middle(g.texture)
        run:Raise(g.born + 0.2)
        local x2 = middle(g.texture)
        assert.is_true(near(x2 - x1, -150 * scale * 0.1, 1e-6), scale .. " " .. (x2 - x1))
        run:Release()
      end
    end)

    it("crumbles every part at the panel's strength as it began, cells, cracks, gems, rubble and dust", function()
      seeded()
      local full = chisel:Begin(panelOn(), "Close")
      seeded()
      local half = chisel:Begin(panelOn(nil, nil, 0.5), "Close")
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
      for _, file in ipairs({ "body.png", "cracks.png", "gem.png", "rubble.png", "dust.png" }) do
        assert.is_true(seen[file], file)
      end
      full:Release()
      half:Release()
    end)

    it("stays inside the body or its inner side's reach, moving smoothly, every quad the right way round", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, s in ipairs({ 1, 0.5 }) do
          local run = chisel:Begin(panelOn(side, s), "Close")
          for at = 0, CLOSE_CLEAR, 0.01 do
            run:Raise(at)
            inside(run, 600 * s, 400 * s, 80 * s, side, side .. " " .. s .. " " .. at)
          end
          smooth(run, 0, CLOSE_CLEAR, 0.0005, 3, side .. " " .. s)
          run:Release()
        end
      end
    end)

    it("draws the mirror image on a panel on the left of the screen, its tiled art the right way round", function()
      for _, at in ipairs({ 0.12, 0.35, 0.5, 0.65, 0.9, 1.2 }) do
        seeded()
        local right = chisel:Begin(panelOn("RIGHT"), "Close")
        right:Raise(at)
        seeded()
        local left = chisel:Begin(panelOn("LEFT"), "Close")
        left:Raise(at)
        assert.are.same(shapes(right), shapes(left, true), tostring(at))
        right:Release()
        left:Release()
      end
    end)
  end)

  describe("with no Reach", function()
    it("holds tiles in at the inner side too, smoothly, trembling or moving (review 2)", function()
      local s = copy(CHISEL)
      s.Open.Block.Reach, s.Close.Cells.Reach, s.Close.Gems.Reach, s.Close.Rubble.Reach = nil, nil, nil, nil
      theme(s)
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = chisel:Begin({ side = side, BodyRect = function() return 1000, 900, 210, 151.2, 0.7 end }, phase)
          local clear = chisel:ClearTime(phase)
          for at = 0, clear, 0.01 do
            run:Draw(at)
            inside(run, 210, 151.2, 0, side, side .. " " .. phase .. " " .. at)
          end
          smooth(run, 0, clear, 0.0005, 3, side .. " " .. phase)
          run:Release()
        end
      end
    end)
  end)

  describe("the shipped numbers", function()
    it("stay inside a small bag and two full ones and their reach, smoothly, both sides, both phases", function()
      local H = shipped()
      local reach = 0
      for _, M in ipairs({ H.Open.Block, H.Close.Cells, H.Close.Gems, H.Close.Rubble }) do
        reach = math.max(reach, M and M.Reach or 0)
      end
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 900, 458, 1 }, { 1000, 458, 1 } }) do
        local h, w, sc = size[1], size[2], size[3]
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, phase in ipairs({ "Open", "Close" }) do
            local run = chisel:Begin({ side = side, BodyRect = function() return 1000, 900, h, w, sc end }, phase)
            local clear = chisel:ClearTime(phase)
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
        function(s) s.Open.Runes, s.Open.Face, s.Open.Dust, s.Close.Dust = nil, nil, nil, nil end,
        function(s)
          s.Open.Block.Across, s.Open.Block.Down, s.Close.Cells.Across, s.Close.Cells.Down = 1, 1, 1, 1
          s.Open.Runes.Frames, s.Open.Runes.Count = 1, 1
        end,
        function(s) s.Open.Block.Jitter, s.Close.Cells.Jitter, s.Open.Runes.Ring = nil, nil, nil end,
        function(s)
          s.Close.Cells.Stagger, s.Open.Block.Stagger, s.Close.Cells.Tremble, s.Close.Cells.Cracks = nil, nil, nil, nil
          s.Open.Block.Reach, s.Close.Cells.Reach, s.Close.Gems.Reach, s.Close.Rubble.Reach = nil, nil, nil, nil
          s.reach = 0
        end,
        function(s) s.Close.Gems, s.Close.Rubble = nil, nil end,
        function(s)
          s.Open.Block.Push, s.Close.Cells.Slide, s.Close.Gems.Burst, s.Close.Gems.Slide = 0, 0, { 0, 0 }, 0
          s.Open.Block.Gravity, s.Close.Cells.Spin, s.Close.Gems.Colors = 0, nil, nil
        end,
      }
      for n, change in ipairs(cases) do
        local s = copy(CHISEL)
        change(s)
        local reach = s.reach or 56
        s.reach = nil
        assert.are.same({}, chisel:Check(s), n)
        theme(s)
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, phase in ipairs({ "Open", "Close" }) do
            local run = chisel:Begin({ side = side, BodyRect = function() return 1000, 900, 210, 151.2, 0.7 end }, phase)
            for at = 0, chisel:ClearTime(phase), 0.01 do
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
      local run = chisel:Begin(panelOn(), "Close")
      run:Linger(0.3)
      assert.is_true(chisel.living[run] == true)
      for _ = 1, 170 do step(0.01) end
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)

    it("gives every texture back to the pool on Release, once", function()
      local run = chisel:Begin(panelOn(), "Close")
      local n = #run.taken
      local before = #chisel.pool
      run:Raise(0.6)
      run:Release()
      assert.are.equal(before + n, #chisel.pool)
      run:Release()
      assert.are.equal(before + n, #chisel.pool)
    end)

    it("gives back what it took when its Begin fails part way", function()
      local s = copy(CHISEL)
      s.Close.Gems.Colors = { "NoSuchColor" }
      theme(s)
      local function out()
        local pooled, n = {}, 0
        for _, t in ipairs(chisel.pool) do pooled[t] = true end
        for _, r in ipairs({ chisel:Layer():GetRegions() }) do
          if not pooled[r] then n = n + 1 end
        end
        return n
      end
      local before = out()
      assert.is_false(pcall(chisel.Begin, chisel, panelOn(), "Close"))
      assert.are.equal(before, out())
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = chisel:Begin(panel, "Close")
      run:Linger(0.3)
      local other = chisel:Begin(panelOn(), "Close")
      other:Linger(0.3)
      chisel:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(chisel.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      chisel.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = chisel:Begin(panelOn(), "Close")
      local good = chisel:Begin(panelOn(), "Close")
      bad:Linger(0.3)
      good:Linger(0.3)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(chisel.living[good] == true)
      chisel.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = chisel:Begin(panelOn(), "Close")
      run:Linger(0.3)
      chisel:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)

  -- The bank: a full bag docked at the screen's left edge has its fill (panel.fill, which BetterBags tiles with
  -- Panel.Fill) reaching past the body's edge (BetterBags next/panel.lua panelProto:FillRect), and the client tiles the
  -- fill's art from the fill's own top left: what carries the body's art tiles from there too, or it jumps at the
  -- handover. Without a FillRect (or one that says nil) it tiles from the body's corner.
  describe("on the bank", function()
    it("tiles the face and the cells from where the panel's own fill starts (its FillRect: past a docked body's edge), "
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
            local run = chisel:Begin(panel, phase)
            local function body()
              local out = {}
              if phase == "Open" then
                run:Unfold(0.5)
                table.insert(out, run.face)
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
