-- brush_spec.lua -- ns.Brush (themes/next/Brush.lua): a Next theme's panel opening as a handscroll unrolled and painted
-- on with a brush, and closing as it scatters into cherry blossom petals carried off on the wind (Panel.Brush; the
-- Races - Pandaren theme; asked: "maybe open is a scroll unrolling with ink brushing itself onto the window, and close
-- is it scattering into cherry blossom petals carried off on the wind?"). Opening, two rollers part from the body's
-- middle to its sides over rice paper; a brush paints the body's own art across it row by row, back and forth, its tip
-- riding the stroke; a seal is stamped in the outer corner; the panel shows under it and the scroll fades. Closing, the
-- body turns to cells of its own art; a wind front from the outer side crumbles each, shedding petals that tumble away
-- toward the inner side and out past it a little, streaks of wind with them.
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Brush.lua"))("BetterBags-Themes", ns)
local brush = ns.Brush

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

local BRUSH = {
  Open = {
    Reveal = { 0.6, 0.85 },
    Away = { 0.85, 0.95 },
    Paper = { Texture = "Paper", Color = "White", Tile = 100, Unroll = { 0.02, 0.2 } },
    Rollers = { Texture = "Roller", Color = "White", Width = 20, Tile = 80, Cap = "Cap", Foot = "Foot", CapHeight = 16 },
    Ink = { Texture = "Body", Color = "White", Tile = 200, Rows = 6, Paint = { 0.2, 0.55 }, Each = 0.1, Tip = "Tip",
      TipColor = "Ink", TipSize = 60, Edge = "Stroke", EdgeColor = "Ink", EdgeTile = 100, Spread = 0.2 },
    Seal = { Texture = "Seal", Color = "Red", Size = 40, Inset = 20, Time = { 0.55, 0.65 } },
  },
  Close = {
    Hide = 0.3,
    Vanish = { 0.12, 0.28 },
    Cells = { Texture = "Body", Color = "White", Tile = 200, Across = 4, Down = 6, In = { 0.04, 0.12 },
      Sweep = { 0.28, 0.6 }, Stagger = 0.1, Crumble = 0.3, Turn = 30 },
    Petals = { Texture = "Petal", Colors = { "Pink", "White" }, Each = 2, Size = { 8, 12 }, Life = 0.6, Drift = 200,
      Fall = 40, Sway = { 10, 1.5 }, Spin = 180, Reach = 80 },
    Gusts = { Texture = "Streak", Colors = { "White" }, Count = 6, Size = { 3, 5 }, Stretch = 10, Born = { 0.2, 0.7 },
      Life = 0.4, Drift = 400, Reach = 80 },
  },
}

local OPEN_CLEAR, CLOSE_CLEAR = 0.95, 1.48
-- The body: left 1000, top 900, 400 x 600 (to 300), its middle 1200, 600. Rows of ink 100 tall, 0.05 apart from 0.2.
local L, T, B, R, CX = 1000, 900, 300, 1400, 1200
local WHITE, INK, RED, PINK = { 1, 1, 1, 1 }, { 0.05, 0.05, 0.06, 1 }, { 0.8, 0.1, 0.1, 1 }, { 1, 0.7, 0.8, 1 }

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

describe("ns.Brush", function()
  local savedRandom

  local function theme(spec)
    UseNextTheme({
      Palette = { White = WHITE, Ink = INK, Red = RED, Pink = PINK },
      Textures = { Paper = "paper.png", Roller = "roller.png", Cap = "cap.png", Body = "body.png", Tip = "tip.png",
        Seal = "seal.png", Petal = "petal.png", Streak = "streak.png", Stroke = "stroke.png", Foot = "foot.png" },
      Panel = { Brush = spec },
    })
  end

  local function panelOn(side, scale, strength)
    local s = scale or 1
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, 600 * s, 400 * s, s end,
      frame = strength and { GetAlpha = function() return strength end } or nil }
  end

  local function driver()
    return brush:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded()
    local seed = 11
    brush.Random = function()
      seed = (seed * 16807) % 2147483647
      return seed / 2147483647
    end
  end

  -- Each shown quad's corners, mirrored back when asked, sorted. (Not its art: what tiles the body reads from the drawn
-- left on either side, so it is no mirror image; uLeft checks it.)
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
  -- 0.06, or a quad more than a unit across showing or hiding at more than 0.06 of strength (found by the bug review:
  -- the tip, petals and streaks blinked in or out).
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
    assert(loadfile(THEMES .. "themes/next/Pandaren.lua"))("BetterBags-Themes", tns)
    UseNextTheme({ Palette = found.Palette, Textures = found.Textures, Panel = { Brush = found.Panel.Brush } })
    return found.Panel.Brush
  end

  before_each(function()
    savedRandom = brush.Random
    seeded()
    brush:Init()
    theme(copy(BRUSH))
  end)

  after_each(function()
    brush:Init()
    brush.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Brush.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Brush)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Brush.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Brush }, with.PanelEngines)
    end)
  end)

  describe("Check", function()
    it("finds nothing wrong with a whole brush", function()
      assert.are.same({}, brush:Check(copy(BRUSH)))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(BRUSH)
      s.Open.Ink.Colour = "White"
      s.Close.Petals.Wings = 2
      s.Close.Gusts = 4
      local problems = brush:Check(s)
      assert.is_true(has(problems, "Panel.Brush.Open.Ink.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Brush.Close.Petals.Wings: no such part"))
      assert.is_true(has(problems, "Panel.Brush.Close.Gusts: a table"))
    end)

    it("needs a Reveal inside the bank's second, a Hide, and the panel faded out by it", function()
      local s = copy(BRUSH)
      s.Open.Reveal = { 0.6, 1.2 }
      s.Close.Hide = nil
      local problems = brush:Check(s)
      assert.is_true(has(problems, "Panel.Brush.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Brush.Close.Hide: more than nothing"))
      s = copy(BRUSH)
      s.Close.Vanish = { 0.1, 0.5 }
      assert.is_true(has(brush:Check(s), "Panel.Brush.Close.Vanish: ends by Hide"))
    end)

    it("needs every window, range, count and size a run reads", function()
      local s = copy(BRUSH)
      s.Open.Paper.Unroll = { 0.2, 0.1 }
      s.Open.Rollers.Width = 0
      s.Open.Ink.Rows = 1.5
      s.Open.Ink.Each = 0
      s.Open.Ink.TipColor = 3
      s.Open.Ink.Spread = 1.5
      s.Open.Seal.Size = 0
      s.Close.Cells.Across = 0
      s.Close.Cells.Crumble = 0
      s.Close.Cells.Stagger = -1
      s.Close.Petals.Each = 0
      s.Close.Petals.Sway = { -1, 2 }
      s.Close.Petals.Reach = -5
      s.Close.Gusts.Stretch = 0.5
      s.Close.Gusts.Colors = { 3 }
      local problems = brush:Check(s)
      assert.is_true(has(problems, "Panel.Brush.Open.Paper.Unroll: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Brush.Open.Rollers.Width: more than nothing"))
      assert.is_true(has(problems, "Panel.Brush.Open.Ink.Rows: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Brush.Open.Ink.Each: more than nothing"))
      assert.is_true(has(problems, "Panel.Brush.Open.Ink.TipColor: a palette name"))
      assert.is_true(has(problems, "Panel.Brush.Open.Ink.Spread: from 0 to 1"))
      assert.is_true(has(problems, "Panel.Brush.Open.Seal.Size: more than nothing"))
      assert.is_true(has(problems, "Panel.Brush.Close.Cells.Across: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Brush.Close.Cells.Crumble: more than nothing"))
      assert.is_true(has(problems, "Panel.Brush.Close.Cells.Stagger: no less than nothing"))
      assert.is_true(has(problems, "Panel.Brush.Close.Petals.Each: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Brush.Close.Petals.Sway: how far and how many a second, neither below 0"))
      assert.is_true(has(problems, "Panel.Brush.Close.Petals.Reach: no less than nothing"))
      assert.is_true(has(problems, "Panel.Brush.Close.Gusts.Stretch: 1 or more"))
      assert.is_true(has(problems, "Panel.Brush.Close.Gusts.Colors: palette names"))
    end)

    it("needs the part each part belongs to", function()
      local s = copy(BRUSH)
      s.Open.Paper = nil
      assert.is_true(has(brush:Check(s), "Panel.Brush.Open.Rollers: needs Paper"))
      s = copy(BRUSH)
      s.Close.Cells = nil
      assert.is_true(has(brush:Check(s), "Panel.Brush.Close.Petals: needs Cells"))
    end)

    it("needs the scroll open before the ink, the ink and seal done before the panel shows, there until it has",
      function()
        local s = copy(BRUSH)
        s.Open.Ink.Paint = { 0.1, 0.55 }
        assert.is_true(has(brush:Check(s), "Panel.Brush.Open.Ink.Paint: from no earlier than the paper's Unroll end"))
        s = copy(BRUSH)
        s.Open.Ink.Paint = { 0.2, 0.7 }
        assert.is_true(has(brush:Check(s), "Panel.Brush.Open.Ink.Paint: ends by Reveal's start"))
        s = copy(BRUSH)
        s.Open.Ink.Each = 0.4
        assert.is_true(has(brush:Check(s), "Panel.Brush.Open.Ink.Each: no longer than Paint"))
        s = copy(BRUSH)
        s.Open.Seal.Time = { 0.6, 0.9 }
        assert.is_true(has(brush:Check(s), "Panel.Brush.Open.Seal.Time: ends by Reveal's end"))
        s = copy(BRUSH)
        s.Open.Away = { 0.7, 0.9 }
        assert.is_true(has(brush:Check(s), "Panel.Brush.Open.Away: from no earlier than Reveal's end"))
        s = copy(BRUSH)
        s.Open.Away = nil
        assert.is_true(has(brush:Check(s), "Panel.Brush.Open.Away: two numbers, the first earlier"))
      end)

    it("needs the cells over the panel before it fades, the wind after them", function()
      local s = copy(BRUSH)
      s.Close.Cells.In = { 0.1, 0.2 }
      assert.is_true(has(brush:Check(s), "Panel.Brush.Close.Cells.In: up by Vanish's start"))
      s = copy(BRUSH)
      s.Close.Cells.Sweep = { 0.1, 0.6 }
      assert.is_true(has(brush:Check(s), "Panel.Brush.Close.Cells.Sweep: from no earlier than In's end"))
      -- Not before the panel has faded out under the cells (found by the bug review: its items showed through cells
      -- already crumbling).
      s = copy(BRUSH)
      s.Close.Cells.Sweep = { 0.2, 0.6 }
      assert.is_true(has(brush:Check(s), "Panel.Brush.Close.Cells.Sweep: from no earlier than Vanish's end"))
    end)

    it("needs art for every part it draws", function()
      local s = copy(BRUSH)
      local paths = { "Open.Paper", "Open.Rollers", "Open.Ink", "Open.Seal", "Close.Cells", "Close.Petals",
        "Close.Gusts" }
      for _, path in ipairs(paths) do
        local phase, part = path:match("(%a+)%.(%a+)")
        s[phase][part].Texture = nil
      end
      s.Open.Rollers.Cap, s.Open.Ink.Tip, s.Open.Ink.Edge, s.Open.Rollers.Foot = 3, {}, {}, {}
      local problems = brush:Check(s)
      for _, path in ipairs(paths) do
        assert.is_true(has(problems, "Panel.Brush." .. path .. ".Texture: a texture"), path)
      end
      assert.is_false(has(problems, "Panel.Brush.Open.Rollers.Cap"))
      assert.is_true(has(problems, "Panel.Brush.Open.Ink.Tip: a texture"))
      assert.is_true(has(problems, "Panel.Brush.Open.Ink.Edge: a texture"))
      assert.is_true(has(problems, "Panel.Brush.Open.Rollers.Foot: a texture"))
    end)

    it("takes a brush with only the parts it has", function()
      assert.are.same({}, brush:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3, Vanish = { 0, 0.3 } } }))
    end)

    it("finds nothing wrong with the brush of any theme the addon ships, its palette names all there", function()
      local sonataNext = FreshNextThemes()
      local loader = dofile("tools/next_theme_check/themes.lua")
      local keys = loader.Load()
      local checked = {}
      for _, key in ipairs(keys) do
        local resolved = sonataNext:Resolve(key)
        local P = resolved.Panel and resolved.Panel.Brush
        if P ~= nil then
          table.insert(checked, key)
          assert.are.same({}, brush:Check(P), key)
          local names = {}
          local O, C = P.Open or {}, P.Close or {}
          for _, M in ipairs({ C.Petals, C.Gusts }) do
            for _, n in ipairs(M and M.Colors or {}) do table.insert(names, n) end
          end
          if O.Ink and O.Ink.TipColor then table.insert(names, O.Ink.TipColor) end
          if O.Ink and O.Ink.EdgeColor then table.insert(names, O.Ink.EdgeColor) end
          for _, n in ipairs(names) do
            assert.is_not_nil(resolved.Palette[n], key .. " names no color " .. n)
          end
        end
      end
      print("themes with a brush: " .. (#checked > 0 and table.concat(checked, ", ") or "none yet"))
      FreshNextThemes()
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(brush:Spec())
      assert.is_false(brush:Opens())
      assert.is_false(brush:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.are.equal(0.85, brush:OpenTime())
      assert.are.equal(0.85, brush:OpenLock())
      assert.are.equal(0.3, brush:CloseTime())
    end)

    it("knows when each phase's last part has gone", function()
      assert.is_true(near(brush:ClearTime("Open"), OPEN_CLEAR), brush:ClearTime("Open"))
      assert.is_true(near(brush:ClearTime("Close"), CLOSE_CLEAR), brush:ClearTime("Close"))
      local s = copy(BRUSH)
      s.Close.Petals = nil
      theme(s)
      -- The last cell starts by 0.7 and crumbles 0.3; the last gust born at 0.7 lives 0.4.
      assert.is_true(near(brush:ClearTime("Close"), 1.1), brush:ClearTime("Close"))
      s.Close.Gusts = nil
      theme(s)
      assert.is_true(near(brush:ClearTime("Close"), 1.0), brush:ClearTime("Close"))
      s.Open = { Reveal = { 0.2, 0.5 } }
      theme(s)
      assert.is_true(near(brush:ClearTime("Open"), 0.5), brush:ClearTime("Open"))
    end)

    it("lists in its key tables every key the test brush gives", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      local O, C = BRUSH.Open, BRUSH.Close
      each(BRUSH, brush.KEYS, "Brush")
      each(O, brush.OPEN_KEYS, "Open")
      each(O.Paper, brush.PAPER_KEYS, "Paper")
      each(O.Rollers, brush.ROLLERS_KEYS, "Rollers")
      each(O.Ink, brush.INK_KEYS, "Ink")
      each(O.Seal, brush.SEAL_KEYS, "Seal")
      each(C, brush.CLOSE_KEYS, "Close")
      each(C.Cells, brush.CELLS_KEYS, "Cells")
      each(C.Petals, brush.PETALS_KEYS, "Petals")
      each(C.Gusts, brush.GUSTS_KEYS, "Gusts")
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels, taking no mouse", function()
      local layer = brush:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(33, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = brush:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(brush:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("a scroll unrolled and painted", function()
    -- Where the inner roller's middle is at time t: from 10 left of the body's middle to 10 in from its inner side.
    local function innerRoller(t)
      return CX - 10 - (CX - 10 - (L + 10)) * smoothstep(0.02, 0.2, t)
    end

    local function painted(k, t)
      local start = 0.2 + 0.05 * (k - 1)
      return smoothstep(start, start + 0.1, t)
    end

    it("shows the panel over its Reveal, none before", function()
      local run = brush:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.5))
      assert.is_true(near(run:Unfold(0.7), smoothstep(0.6, 0.85, 0.7)))
      assert.are.equal(1, run:Unfold(0.85))
      run:Release()
    end)

    it("parts two rollers from the body's middle to its sides, the paper between them, tiled from the top left",
      function()
        local run = brush:Begin(panelOn(), "Open")
        run:Unfold(0.01)
        assert.is_false(run.paper:IsShown())
        assert.is_false(run.rollers[1]:IsShown())
        -- Just begun: side by side about the middle, faded in over the first fifth of Unroll.
        run:Unfold(0.0201)
        local l, r, b, tp = box(run.rollers[1])
        assert.is_true(near(l, CX - 20, 1e-3) and near(r, CX, 1e-3) and near(b, B) and near(tp, T), l .. " " .. r)
        l, r = box(run.rollers[2])
        assert.is_true(near(l, CX, 1e-3) and near(r, CX + 20, 1e-3))
        assert.is_true(alpha(run.rollers[1]) < 0.01)
        run:Unfold(0.056)
        assert.is_true(near(alpha(run.rollers[1]), 1) and near(alpha(run.paper), 1))
        run:Unfold(0.1)
        local xi = innerRoller(0.1)
        l, r = box(run.rollers[1])
        assert.is_true(near((l + r) / 2, xi))
        l, r = box(run.rollers[2])
        assert.is_true(near((l + r) / 2, 2 * CX - xi))
        l, r, b, tp = box(run.paper)
        assert.is_true(near(l, xi) and near(r, 2 * CX - xi) and near(b, B) and near(tp, T))
        local uv = { run.paper:GetTexCoord() }
        assert.is_true(near(uLeft(run.paper), (xi - L) / 100) and near(uv[2], 0))
        run:Unfold(0.2)
        l, r = box(run.rollers[1])
        assert.is_true(near(l, L) and near(r, L + 20))
        l, r = box(run.rollers[2])
        assert.is_true(near(l, R - 20) and near(r, R))
        run:Release()
      end)

    it("makes a cap with no CapHeight as tall as its roller is wide, at a scale too (review 4)", function()
      local s = copy(BRUSH)
      s.Open.Rollers.CapHeight = nil
      theme(s)
      local run = brush:Begin(panelOn(nil, 0.7), "Open")
      run:Unfold(0.1)
      local l, r, b, tp = box(run.caps[1])
      assert.is_true(near(r - l, 14) and near(tp - b, 14), (r - l) .. " " .. (tp - b))
      run:Release()
    end)

    it("caps each roller at its top and bottom, the foot its own art", function()
      local run = brush:Begin(panelOn(), "Open")
      run:Unfold(0.1)
      local caps = run.caps
      assert.are.equal(4, #caps)
      local l, r, b, tp = box(caps[1])
      local xi = innerRoller(0.1)
      assert.is_true(near(l, xi - 10) and near(r, xi + 10) and near(tp, T) and near(b, T - 16))
      local uv = { caps[1]:GetTexCoord() }
      assert.is_true(near(uv[2], 0))
      local _, _, fb, ft = box(caps[2])
      assert.is_true(near(fb, B) and near(ft, B + 16))
      uv = { caps[2]:GetTexCoord() }
      -- The foot its own art, drawn for the foot so it is lit from the top left too (found by the bug review: the top's
      -- art turned over was lit from below)...
      assert.is_true(near(uv[2], 0))
      assert.are.equal("foot.png", tostring(caps[2]:GetTexture()):match("foot%.png"))
      run:Release()
      -- ... or, with none, the top's turned over.
      local s = copy(BRUSH)
      s.Open.Rollers.Foot = nil
      theme(s)
      run = brush:Begin(panelOn(), "Open")
      run:Unfold(0.1)
      uv = { run.caps[2]:GetTexCoord() }
      assert.is_true(near(uv[2], 1))
      run:Release()
    end)

    it("paints the body's own art row by row, back and forth from the inner side, never stretched", function()
      local run = brush:Begin(panelOn(), "Open")
      run:Unfold(0.2)
      for _, row in ipairs(run.rows) do assert.is_false(row.texture:IsShown()) end
      local at = 0.27
      run:Unfold(at)
      for k = 1, 2 do
        local row = run.rows[k]
        local p = painted(k, at)
        local l, r, b, tp = box(row.texture)
        assert.is_true(near(tp, T - 100 * (k - 1)) and near(b, T - 100 * k), k)
        if k == 1 then
          assert.is_true(near(l, L) and near(r, L + 400 * p), k)
        else
          assert.is_true(near(l, R - 400 * p) and near(r, R), k)
        end
        -- Its art where it lies on the body: u = x / 200 from the left, v = y / 200 from the top.
        assert.is_true(near(uLeft(row.texture), (l - L) / 200), k)
      end
      assert.is_false(run.rows[3].texture:IsShown())
      run:Unfold(0.55)
      for k, row in ipairs(run.rows) do
        local l, r = box(row.texture)
        assert.is_true(near(l, L) and near(r, R), k)
      end
      run:Release()
    end)

    it("edges each stroke with dry bristles past its row, its art laid along it from its start, never stretched", function()
      local run = brush:Begin(panelOn(), "Open")
      run:Unfold(0.27)
      for k = 1, 2 do
        local row = run.rows[k]
        local l, r = box(row.texture)
        local el, er, eb, et = box(row.edge)
        assert.is_true(near(el, l) and near(er, r), k)
        -- 20 past the row each way, cut at the body's top for the first.
        assert.is_true(near(et, math.min(T, T - 100 * (k - 1) + 20)) and near(eb, T - 100 * k - 20), k)
        local uv = { row.edge:GetTexCoord() }
        local us = { uv[1], uv[3], uv[5], uv[7] }
        local lo, hi = math.min(unpack(us)), math.max(unpack(us))
        assert.is_true(near(lo, 0) and near(hi, (r - l) / 100), k)
        assert.is_true(near(color(row.edge)[1], INK[1]))
      end
      -- The first row's edge cut at the top: its art cut there too (20 of 140 cut off).
      local uv = { run.rows[1].edge:GetTexCoord() }
      assert.is_true(near(math.min(uv[2], uv[4], uv[6], uv[8]), 20 / 140))
      -- From its start: u 0 at the inner side for the first row, at the outer for the second.
      assert.is_true(near(uLeft(run.rows[1].edge), 0))
      local _, r2 = box(run.rows[2].edge)
      local l2 = box(run.rows[2].edge)
      assert.is_true(near(uLeft(run.rows[2].edge), (r2 - l2) / 100))
      -- Gone once the next row has been painted over where they reached (the first's at 0.35), the last's kept.
      run:Unfold(0.3)
      assert.is_true(near(alpha(run.rows[1].edge), 1 - smoothstep(0.25, 0.35, 0.3)))
      run:Unfold(0.35)
      assert.is_false(run.rows[1].edge:IsShown())
      run:Unfold(0.6)
      assert.is_true(near(alpha(run.rows[6].edge), 1))
      run:Release()
    end)

    it("rides the brush's tip on each stroke's head, turned to the way it goes, only while it paints", function()
      local run = brush:Begin(panelOn(), "Open")
      run:Unfold(0.25)
      local tip = run.rows[1].tip
      local _, r = box(run.rows[1].texture)
      local tx, ty = middle(tip)
      assert.is_true(near(tx, r) and near(ty, T - 50), tx .. " " .. ty)
      local l, rr, b, tp = box(tip)
      assert.is_true(near(rr - l, 60) and near(tp - b, 60))
      assert.is_true(near(uLeft(tip), 0))
      assert.is_true(near(color(tip)[1], INK[1]))
      run:Unfold(0.3)
      local tip2 = run.rows[2].tip
      assert.is_true(near(uLeft(tip2), 1), "turned for a stroke going toward the inner side")
      run:Unfold(0.31)
      assert.is_false(run.rows[1].tip:IsShown())
      run:Release()
    end)

    it("stamps its seal in the outer bottom corner, pressed down from larger", function()
      local run = brush:Begin(panelOn(), "Open")
      run:Unfold(0.55)
      assert.is_false(run.seal:IsShown())
      run:Unfold(0.57)
      local l, r, b, tp = box(run.seal)
      local f = smoothstep(0.55, 0.65, 0.57)
      local size = 40 * (1.5 - 0.5 * f)
      assert.is_true(near(r - l, size) and near(tp - b, size), r - l)
      assert.is_true(near((l + r) / 2, R - 40) and near((b + tp) / 2, B + 40))
      -- Faded in over the first four tenths of its Time.
      assert.is_true(near(alpha(run.seal), smoothstep(0.55, 0.59, 0.57)), alpha(run.seal))
      run:Unfold(0.65)
      l, r = box(run.seal)
      assert.is_true(near(r - l, 40))
      assert.is_true(near(alpha(run.seal), 1))
      run:Release()
    end)

    it("fades the scroll, the ink and the seal over Away, the panel shown under them", function()
      local run = brush:Begin(panelOn(), "Open")
      run:Unfold(0.9)
      local away = 1 - smoothstep(0.85, 0.95, 0.9)
      assert.is_true(near(alpha(run.rows[1].texture), away))
      assert.is_true(near(alpha(run.rollers[1]), away))
      assert.is_true(near(alpha(run.seal), away))
      run:Unfold(0.95)
      for _, t in ipairs(run.taken) do assert.is_false(t:IsShown()) end
      run:Release()
    end)

    it("stays inside the body, moving smoothly, every quad the right way round, on either side and at a scale",
      function()
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, s in ipairs({ 1, 0.5 }) do
            local run = brush:Begin(panelOn(side, s), "Open")
            for at = 0, 0.95, 0.01 do
              run:Unfold(at)
              inside(run, 600 * s, 400 * s, 0, side, side .. " " .. s .. " " .. at)
            end
            smooth(run, 0, 0.95, 0.0005, 6, side .. " " .. s)
            run:Release()
          end
        end
      end)

    it("draws the mirror image on a panel on the left of the screen, its art the right way round", function()
      for _, at in ipairs({ 0.1, 0.27, 0.4, 0.6, 0.9 }) do
        seeded()
        local right = brush:Begin(panelOn("RIGHT"), "Open")
        right:Unfold(at)
        seeded()
        local left = brush:Begin(panelOn("LEFT"), "Open")
        left:Unfold(at)
        assert.are.same(shapes(right), shapes(left, true), tostring(at))
        if at == 0.6 then
          -- The ink on a mirrored panel starts at its art's left where it is drawn left.
          assert.is_true(near(uLeft(left.rows[1].texture), 0))
          assert.is_true(near(uLeft(right.rows[1].texture), 0))
        end
        right:Release()
        left:Release()
      end
    end)
  end)

  describe("scattered into petals on the wind", function()
    it("fades the panel over Vanish and hides it at Hide", function()
      local run = brush:Begin(panelOn(), "Close")
      assert.are.equal(1, run:Raise(0.1))
      assert.is_true(near(run:Raise(0.2), 1 - smoothstep(0.12, 0.28, 0.2)))
      assert.are.equal(0, run:Raise(0.3))
      run:Release()
    end)

    it("turns the body to cells of its own art over In, tiling it exactly", function()
      local run = brush:Begin(panelOn(), "Close")
      run:Raise(0.04)
      assert.is_false(run.cells[1].texture:IsShown())
      run:Raise(0.12)
      for j = 1, 6 do
        for i = 1, 4 do
          local c = run.cells[(j - 1) * 4 + i]
          if c.start > 0.12 then
            local l, r, b, tp = box(c.texture)
            assert.is_true(near(l, L + 100 * (i - 1)) and near(r, L + 100 * i), i .. j)
            assert.is_true(near(tp, T - 100 * (j - 1)) and near(b, T - 100 * j), i .. j)
            assert.is_true(near(uLeft(c.texture), (i - 1) / 2), i .. j)
            assert.is_true(near(alpha(c.texture), 1))
          end
        end
      end
      run:Release()
    end)

    it("crumbles the cells from the outer side in, each Stagger at most behind the front", function()
      local run = brush:Begin(panelOn(), "Close")
      for _, c in ipairs(run.cells) do
        local front = 0.28 + 0.32 * (1 - (c.cx - L) / 400)
        assert.is_true(c.start >= front - 1e-9 and c.start <= front + 0.1 + 1e-9, c.start)
      end
      local outer, inner = run.cells[4], run.cells[1]
      assert.is_true(outer.start < inner.start)
      run:Release()
    end)

    it("shrinks, turns and fades each cell over Crumble, then it is gone", function()
      local run = brush:Begin(panelOn(), "Close")
      local c = run.cells[4]
      run:Raise(c.start + 0.15)
      local cs = corners(c.texture)
      local wide = math.sqrt((cs[3][1] - cs[1][1]) ^ 2 + (cs[3][2] - cs[1][2]) ^ 2)
      assert.is_true(near(wide, 100 * (1 - 0.7 * 0.5), 1e-6), wide)
      local angle = math.deg(math.atan2(cs[3][2] - cs[1][2], cs[3][1] - cs[1][1]))
      assert.is_true(near(math.abs(angle), 15, 1e-4), angle)
      -- Fading faster than it shrinks, so its petals take over: (1 - f)^2.
      assert.is_true(near(alpha(c.texture), 0.25))
      local mx, my = middle(c.texture)
      assert.is_true(near(mx, c.cx) and near(my, c.cy))
      run:Raise(c.start + 0.3)
      assert.is_false(c.texture:IsShown())
      run:Release()
    end)

    it("sheds Each petals from each cell, born in it as it crumbles, tumbling off toward the inner side", function()
      local run = brush:Begin(panelOn(), "Close")
      assert.are.equal(48, #run.petals)
      for _, p in ipairs(run.petals) do
        local c = p.cell
        assert.is_true(p.x >= c.cx - 50 and p.x <= c.cx + 50 and p.y >= c.cy - 50 and p.y <= c.cy + 50)
        assert.is_true(p.born >= c.start and p.born <= c.start + 0.18 + 1e-9)
      end
      local p = run.petals[1]
      run:Raise(p.born - 0.001)
      assert.is_false(p.texture:IsShown())
      run:Raise(p.born + 0.1)
      local x1 = middle(p.texture)
      run:Raise(p.born + 0.3)
      local x2 = middle(p.texture)
      assert.is_true(x2 < x1, "toward the inner side")
      run:Raise(p.born + 0.6)
      assert.is_false(p.texture:IsShown())
      run:Release()
    end)

    it("fades a petal out as it passes the inner side, never past its Reach", function()
      local s = copy(BRUSH)
      s.Close.Petals.Drift, s.Close.Petals.Life = 2000, 1
      theme(s)
      local run = brush:Begin(panelOn(), "Close")
      local seen = false
      for at = 0.15, 1.8, 0.01 do
        run:Raise(at)
        for _, p in ipairs(run.petals) do
          if p.texture:IsShown() then
            local l = box(p.texture)
            assert.is_true(l >= L - 80 - 1e-6, l)
            local mx = middle(p.texture)
            if mx < L - 40 then
              seen = true
              assert.is_true(alpha(p.texture) < 0.6, alpha(p.texture))
            end
          end
        end
      end
      assert.is_true(seen)
      run:Release()
    end)

    it("blows streaks of wind toward the inner side", function()
      local run = brush:Begin(panelOn(), "Close")
      local g = run.gusts[1]
      run:Raise(g.born + 0.1)
      local x1 = middle(g.texture)
      local l, r, b, tp = box(g.texture)
      assert.is_true(r - l > 5 * (tp - b))
      run:Raise(g.born + 0.2)
      assert.is_true(middle(g.texture) < x1)
      run:Release()
    end)

    it("scatters every part at the panel's strength as it began", function()
      local run = brush:Begin(panelOn(nil, nil, 0.5), "Close")
      run:Raise(0.12)
      assert.is_true(near(alpha(run.cells[1].texture), 0.5))
      run:Release()
    end)

    it("stays inside the body or its inner side's reach, moving smoothly, every quad the right way round", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, s in ipairs({ 1, 0.5 }) do
          local run = brush:Begin(panelOn(side, s), "Close")
          for at = 0, 1.48, 0.01 do
            run:Raise(at)
            inside(run, 600 * s, 400 * s, 80 * s, side, side .. " " .. s .. " " .. at)
          end
          smooth(run, 0, 1.48, 0.0005, 6, side .. " " .. s)
          run:Release()
        end
      end
    end)

    it("draws the mirror image on a panel on the left of the screen, its art the right way round", function()
      for _, at in ipairs({ 0.12, 0.3, 0.5, 0.8 }) do
        seeded()
        local right = brush:Begin(panelOn("RIGHT"), "Close")
        right:Raise(at)
        seeded()
        local left = brush:Begin(panelOn("LEFT"), "Close")
        left:Raise(at)
        assert.are.same(shapes(right), shapes(left, true), tostring(at))
        right:Release()
        left:Release()
      end
      local left = brush:Begin(panelOn("LEFT"), "Close")
      left:Raise(0.12)
      -- The cell drawn leftmost on a mirrored panel is the outer column, its art from 0.
      assert.is_true(near(uLeft(left.cells[4].texture), 0))
      left:Release()
    end)
  end)

  describe("the shipped numbers", function()
    it("stay inside a small bag and its reach, smoothly, both sides, both phases", function()
      local B0 = shipped()
      local reach = 0.7 * math.max(B0.Close.Petals and B0.Close.Petals.Reach or 0, B0.Close.Gusts and B0.Close.Gusts.Reach or 0)
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = brush:Begin({ side = side, BodyRect = function() return 1000, 900, 210, 151.2, 0.7 end }, phase)
          local clear = brush:ClearTime(phase)
          for at = 0, clear, 0.01 do
            run:Draw(at)
            inside(run, 210, 151.2, reach, side, side .. " " .. phase .. " " .. at)
          end
          smooth(run, 0, clear, 0.0005, 6, side .. " " .. phase)
          run:Release()
        end
      end
    end)

    it("take odd numbers Check takes without error or leaving the body", function()
      local cases = {
        function(s) s.Open.Rollers.Cap, s.Open.Ink.Tip, s.Open.Seal, s.Open.Ink.Edge = nil, nil, nil, nil end,
        function(s) s.Open.Ink.Spread, s.Open.Ink.EdgeTile, s.Open.Ink.EdgeColor = 1, nil, nil end,
        function(s) s.Open.Ink.Rows, s.Close.Cells.Across, s.Close.Cells.Down = 1, 1, 1 end,
        function(s) s.Close.Cells.Stagger, s.Close.Petals.Sway, s.Close.Petals.Reach, s.Close.Gusts.Reach = nil, nil, nil, nil
          s.reach = 0 end,
        function(s) s.Open.Paper, s.Open.Rollers = nil, nil end,
      }
      for n, change in ipairs(cases) do
        local s = copy(BRUSH)
        change(s)
        local reach = s.reach or 56
        s.reach = nil
        assert.are.same({}, brush:Check(s), n)
        theme(s)
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, phase in ipairs({ "Open", "Close" }) do
            local run = brush:Begin({ side = side, BodyRect = function() return 1000, 900, 210, 151.2, 0.7 end }, phase)
            for at = 0, brush:ClearTime(phase), 0.01 do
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
      local run = brush:Begin(panelOn(), "Close")
      run:Linger(0.3)
      assert.is_true(brush.living[run] == true)
      for _ = 1, 160 do step(0.01) end
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)

    it("gives every texture back to the pool on Release, once", function()
      local run = brush:Begin(panelOn(), "Close")
      local n = #run.taken
      local before = #brush.pool
      run:Raise(0.6)
      run:Release()
      assert.are.equal(before + n, #brush.pool)
      run:Release()
      assert.are.equal(before + n, #brush.pool)
    end)

    it("gives back what it took when its Begin fails part way", function()
      local s = copy(BRUSH)
      s.Close.Gusts.Colors = { "NoSuchColor" }
      theme(s)
      local function out()
        local pooled, n = {}, 0
        for _, t in ipairs(brush.pool) do pooled[t] = true end
        for _, r in ipairs({ brush:Layer():GetRegions() }) do
          if not pooled[r] then n = n + 1 end
        end
        return n
      end
      local before = out()
      assert.is_false(pcall(brush.Begin, brush, panelOn(), "Close"))
      assert.are.equal(before, out())
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = brush:Begin(panel, "Close")
      run:Linger(0.3)
      local other = brush:Begin(panelOn(), "Close")
      other:Linger(0.3)
      brush:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(brush.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      brush.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = brush:Begin(panelOn(), "Close")
      local good = brush:Begin(panelOn(), "Close")
      bad:Linger(0.3)
      good:Linger(0.3)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(brush.living[good] == true)
      brush.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = brush:Begin(panelOn(), "Close")
      run:Linger(0.3)
      brush:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)

  -- The bank: a full bag docked at the screen's left edge has its fill (panel.fill, which BetterBags tiles with
  -- Panel.Fill) reaching past the body's edge (BetterBags next/panel.lua panelProto:FillRect), and the client tiles the
  -- fill's art from the fill's own top left: what carries the body's art tiles from there too, or it jumps at the
  -- handover. Without a FillRect (or one that says nil) it tiles from the body's corner.
  describe("on the bank", function()
    it("tiles the ink and the cells from where the panel's own fill starts (its FillRect: past a docked body's edge), "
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
            local run = brush:Begin(panel, phase)
            local function body()
              local out = {}
              if phase == "Open" then
                run:Unfold(0.5)
                for _, row in ipairs(run.rows) do table.insert(out, row.texture) end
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
