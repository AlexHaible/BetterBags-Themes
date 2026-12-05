-- tangle_spec.lua -- ns.Tangle (themes/next/Tangle.lua): a Next theme's panel opening as roots and vines weave the window
-- together with bioluminescent spores (two thick roots bursting up from the body's bottom corners, growing up its sides
-- and arching along its top to meet, tapering, their growing tips leading, swaying and settling; vines shooting
-- diagonally across from the roots, crossing over and under in a diamond trellis, a glowing node flaring at each
-- crossing; the window, the body's art, knitting in diamond by diamond behind the vines from their edges inward; glowing
-- flowers opening at some crossings, caps popping up along the roots, spores rising; a soft light breathing from the
-- woven window); and closing as it decomposes into the soil and is pulled underground by roots (the window as a sheet of
-- cells withering as decay creeps up from the bottom behind glowing mycelium threads; a root erupting up each column,
-- curling round its top cell and dragging the column down into a band of loam heaving up along the bottom, each cell
-- shrinking, darkening and fading by time as it goes under; crumbs and dead leaves tumbling into the soil; the last
-- spores drifting down and going out) (Panel.Tangle; the Races - Haranir theme).
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Tangle.lua"))("BetterBags-Themes", ns)
local tangle = ns.Tangle

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

-- The shipped numbers: the Races - Haranir theme's own Panel.Tangle (themes/next/Haranir.lua), with its palette,
-- art and fill.
local HARANIR
assert(loadfile(THEMES .. "themes/next/Haranir.lua"))("BetterBags-Themes",
  { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\", RegisterNextTheme = function(t) HARANIR = t end })
local SHIPPED = HARANIR.Panel.Tangle
local PALETTE, TEXTURES, FILL = HARANIR.Palette, HARANIR.Textures, HARANIR.Panel.Fill

-- The test tangle: the shipped numbers with the body's art tiled every 200 (not 256), so a test of where the art lies
-- sees the tile.
local TEST = copy(SHIPPED)
TEST.Open.Weave.Tile, TEST.Close.Sheet.Tile = 200, 200

-- The body: left 1000, top 900, 400 x 600 (to 300).
local L, T = 1000, 900

local function near(a, b, eps)
  return math.abs(a - b) <= (eps or 1e-6)
end

local function clamp(x, a, b)
  return math.max(a, math.min(b, x))
end

local function smoothstep(e0, e1, x)
  local t = clamp((x - e0) / (e1 - e0), 0, 1)
  return t * t * (3 - 2 * t)
end

local function corners(t)
  local ulx, uly = t:GetVertexOffset(1)
  local llx, lly = t:GetVertexOffset(2)
  local urx, ury = t:GetVertexOffset(3)
  local lrx, lry = t:GetVertexOffset(4)
  return { { ulx, uly + 1 }, { llx, lly }, { urx + 1, ury + 1 }, { lrx + 1, lry } }
end

local function middle(t)
  local x, y = 0, 0
  for _, p in ipairs(corners(t)) do
    x, y = x + p[1] / 4, y + p[2] / 4
  end
  return x, y
end

local function alpha(t)
  local g = t._gradient
  if g ~= nil then
    return math.max(g.min.a, g.max.a)
  end
  return (select(4, t:GetVertexColor()))
end

local function across(t)
  local g, out = t._gradient, {}
  for i = 0, 10 do
    out[i + 1] = g ~= nil and g.min.a + (g.max.a - g.min.a) * i / 10 or (select(4, t:GetVertexColor()))
  end
  return out
end

-- Each vertex slot's alpha as the client draws a gradient (TextureBase:SetGradient: HORIZONTAL the first colour on UL
-- and LL; VERTICAL the first at the bottom, LL and LR), else the vertex colour's.
local function slotAlphas(t)
  local g = t._gradient
  if g == nil then
    local a = select(4, t:GetVertexColor())
    return { a, a, a, a }
  end
  if g.orientation == "HORIZONTAL" then
    return { g.min.a, g.min.a, g.max.a, g.max.a }
  end
  return { g.max.a, g.min.a, g.max.a, g.min.a }
end

-- The area the client fills: its two triangles (UL LL UR, LR UR LL).
local function filled(t)
  local c = corners(t)
  local function tri(a, b, d)
    return math.abs((b[1] - a[1]) * (d[2] - a[2]) - (b[2] - a[2]) * (d[1] - a[1])) / 2
  end
  return tri(c[1], c[2], c[3]) + tri(c[4], c[3], c[2])
end

local function bothRound(t)
  local c = corners(t)
  local function cross(o, p, q)
    return (p[1] - o[1]) * (q[2] - o[2]) - (p[2] - o[2]) * (q[1] - o[1])
  end
  local a, b = cross(c[1], c[2], c[3]), cross(c[4], c[3], c[2])
  return a >= -1e-6 and b >= -1e-6
end

local function finiteQuad(t)
  for _, p in ipairs(corners(t)) do
    if not (p[1] == p[1] and p[2] == p[2] and math.abs(p[1]) < 1e7 and math.abs(p[2]) < 1e7) then return false end
  end
  for _, n in ipairs({ t:GetTexCoord() }) do
    if not (n == n and n > -math.huge and n < math.huge) then return false end
  end
  local a = alpha(t)
  return a == a
end

-- Whether point x, y lies inside a texture's drawn triangles.
local function covers(t, x, y)
  local c = corners(t)
  for _, tri in ipairs({ { 1, 2, 3 }, { 4, 3, 2 } }) do
    local A, B, C = c[tri[1]], c[tri[2]], c[tri[3]]
    local d = (B[2] - C[2]) * (A[1] - C[1]) + (C[1] - B[1]) * (A[2] - C[2])
    if math.abs(d) > 1e-9 then
      local l1 = ((B[2] - C[2]) * (x - C[1]) + (C[1] - B[1]) * (y - C[2])) / d
      local l2 = ((C[2] - A[2]) * (x - C[1]) + (A[1] - C[1]) * (y - C[2])) / d
      if l1 >= -1e-9 and l2 >= -1e-9 and 1 - l1 - l2 >= -1e-9 then return true end
    end
  end
  return false
end

-- A drawn quad's strength at a point of the screen, read from its triangles and the slots' strengths.
local function strengthAt(t, x, y)
  local best = 0
  local c, sa = corners(t), slotAlphas(t)
  for _, tri in ipairs({ { 1, 2, 3 }, { 4, 3, 2 } }) do
    local A, B, C = c[tri[1]], c[tri[2]], c[tri[3]]
    local d = (B[2] - C[2]) * (A[1] - C[1]) + (C[1] - B[1]) * (A[2] - C[2])
    if math.abs(d) > 1e-9 then
      local l1 = ((B[2] - C[2]) * (x - C[1]) + (C[1] - B[1]) * (y - C[2])) / d
      local l2 = ((C[2] - A[2]) * (x - C[1]) + (A[1] - C[1]) * (y - C[2])) / d
      local l3 = 1 - l1 - l2
      if l1 >= -1e-9 and l2 >= -1e-9 and l3 >= -1e-9 then
        best = math.max(best, l1 * sa[tri[1]] + l2 * sa[tri[2]] + l3 * sa[tri[3]])
      end
    end
  end
  return best
end

local function named(t, name)
  return tostring(t:GetTexture()):find(name, 1, true) ~= nil
end

describe("ns.Tangle", function()
  local savedRandom

  local function theme(spec, palette)
    UseNextTheme({ Palette = palette or PALETTE, Textures = TEXTURES, Panel = { Fill = FILL, Tangle = spec } })
  end

  local function shipped()
    theme(copy(SHIPPED))
    return copy(SHIPPED)
  end

  local function panelOn(side, scale, strength)
    local s = scale or 1
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, 600 * s, 400 * s, s end,
      frame = strength and { GetAlpha = function() return strength end } or nil }
  end

  local function bodyOn(side, h, w, sc)
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, h, w, sc or 1 end }
  end

  local function driver()
    return tangle:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded(start)
    local seed = start or 11
    tangle.Random = function()
      seed = (seed * 16807) % 2147483647
      return seed / 2147483647
    end
  end

  local function shapes(run, mirror, axis)
    local out = {}
    for _, t in ipairs(run.taken) do
      if t:IsShown() then
        local c = corners(t)
        local pts = {}
        for k = 1, 4 do
          local x = mirror and 2 * axis - c[k][1] or c[k][1]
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

  local function within(t, l, r, b, tp, what)
    for _, p in ipairs(corners(t)) do
      assert.is_true(p[1] >= l - 1e-6 and p[1] <= r + 1e-6 and p[2] >= b - 1e-6 and p[2] <= tp + 1e-6,
        string.format("%s %s at %.3f, %.3f", what, tostring(t:GetTexture()), p[1], p[2]))
    end
  end

  local function inside(run, h, w, margin, what)
    for _, t in ipairs(run.taken) do
      if t:IsShown() then
        assert.is_true(finiteQuad(t), what .. " " .. tostring(t:GetTexture()) .. " not finite")
        within(t, L - margin, L + w + margin, T - h - margin, T + margin, what)
        assert.is_true(bothRound(t), what .. " " .. tostring(t:GetTexture()))
      end
    end
  end

  -- How fast a point moves (units a second) at most over [from, to], fn(t) giving it.
  local function fastest(fn, from, to, dt)
    local px, py, most = nil, nil, 0
    for when = from, to, dt do
      local x, y = fn(when)
      if px then
        most = math.max(most, math.sqrt((x - px) ^ 2 + (y - py) ^ 2) / dt)
      end
      px, py = x, y
    end
    return most
  end

  -- Every corner of every shown quad of a run within TRAVEL_SPEED (scaled) between draws dt apart. A corner is a point
  -- of the art (its texture coordinates), followed to whichever slot it is drawn in; a flipbook's frame changing is
  -- followed slot by slot.
  local function corneredSpeed(run, from, to, dt, scale, what)
    local most = tangle.TRAVEL_SPEED * scale * dt + 1e-6
    local was = {}
    for when = from, to, dt do
      run:Draw(when)
      for _, t in ipairs(run.taken) do
        if t:IsShown() then
          local c, uv = corners(t), { t:GetTexCoord() }
          for k = 1, 4 do c[k].u, c[k].v = uv[2 * k - 1], uv[2 * k] end
          local w = was[t]
          if w then
            local map, whole, used = {}, true, {}
            for k = 1, 4 do
              for m = 1, 4 do
                if near(w[m].u, c[k].u, 1e-9) and near(w[m].v, c[k].v, 1e-9) and not used[m] then map[k] = m end
              end
              whole = whole and map[k] ~= nil
              if map[k] then used[map[k]] = true end
            end
            for k = 1, 4 do
              local j = whole and map[k] or k
              local d = math.sqrt((c[k][1] - w[j][1]) ^ 2 + (c[k][2] - w[j][2]) ^ 2)
              assert.is_true(d <= most, string.format("%s %s at %.4f: a corner went %.0f a second", what,
                tostring(t:GetTexture()), when, d / dt))
            end
          end
          was[t] = filled(t) > 1e-6 and c or nil
        else
          was[t] = nil
        end
      end
    end
  end

  before_each(function()
    savedRandom = tangle.Random
    seeded()
    tangle:Init()
    theme(copy(TEST))
  end)

  after_each(function()
    tangle:Init()
    tangle.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Tangle.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Tangle)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive, after those loaded before it", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Tangle.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Tangle }, with.PanelEngines)
    end)

    it("keeps the family's contract", function()
      assert.are.equal(0.95, tangle.BUDGET)
      assert.are.equal(0.03, tangle.MIN_SPAN)
      assert.are.equal(0.12, tangle.FADE_TIME)
      assert.are.equal(0.15, tangle.PANEL_FADE)
      assert.are.equal(5000, tangle.TRAVEL_SPEED)
      for _, name in ipairs({ "Init", "Random", "Spec", "Opens", "Closes", "OpenLock", "OpenTime", "CloseTime",
        "ClearTime", "Layer", "Begin", "ReleasePanel", "Step", "Check" }) do
        assert.are.equal("function", type(tangle[name]), name)
      end
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = tangle:Begin(panelOn(), phase)
        for _, name in ipairs({ "Draw", "Unfold", "Raise", "Linger", "Release" }) do
          assert.are.equal("function", type(run[name]), name)
        end
        assert.are.equal("table", type(run.taken))
        run:Release()
      end
    end)
  end)

  describe("Check", function()
    it("finds nothing wrong with the test tangle, or the shipped numbers", function()
      assert.are.same({}, tangle:Check(copy(TEST), HARANIR))
      assert.are.same({}, tangle:Check(copy(SHIPPED), HARANIR))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(TEST)
      s.Open.Roots.Colour = "White"
      s.Close.Soil.Depth = 3
      s.Close.Litter = 4
      s.Open.Glow = "yes"
      local problems = tangle:Check(s, HARANIR)
      assert.is_true(has(problems, "Panel.Tangle.Open.Roots.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Tangle.Close.Soil.Depth: no such part"))
      assert.is_true(has(problems, "Panel.Tangle.Close.Litter: a table"))
      assert.is_true(has(problems, "Panel.Tangle.Open.Glow: a table"))
      assert.are.same({ "Panel.Tangle: a table" }, tangle:Check(4))
    end)

    it("needs a Reveal inside the bank's second, a Hide, the panel faded out by it, Away long and after Reveal, the "
      .. "panel's own fades at least PANEL_FADE (Goblin review 2, Troll review 2)", function()
      local s = copy(TEST)
      s.Open.Reveal = { 0.8, 1.0 }
      s.Close.Vanish = { 0.1, 0.4 }
      s.Open.Away = { 0.9, 0.95 }
      local problems = tangle:Check(s, HARANIR)
      assert.is_true(has(problems, "Panel.Tangle.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Tangle.Close.Vanish: ends by Hide"))
      assert.is_true(has(problems, "Panel.Tangle.Open.Away: from no earlier than Reveal's end"))
      assert.is_true(has(problems, "Panel.Tangle.Open.Away: at least 0.12 long"))
      s = copy(TEST)
      s.Open.Reveal, s.Close.Vanish = { 0.72, 0.8 }, { 0.2, 0.3 }
      problems = tangle:Check(s, HARANIR)
      assert.is_true(has(problems, "Panel.Tangle.Open.Reveal: at least 0.15 long"))
      assert.is_true(has(problems, "Panel.Tangle.Close.Vanish: at least 0.15 long"))
      s = copy(TEST)
      s.Close.Hide = nil
      s.Open.Away = nil
      problems = tangle:Check(s, HARANIR)
      assert.is_true(has(problems, "Panel.Tangle.Close.Hide: more than nothing"))
      assert.is_true(has(problems, "Panel.Tangle.Open.Away: two numbers from 0, the first earlier"))
    end)

    it("orders the open: the roots up before the vines cross the middle, room for every vine after its root, the "
      .. "weave a PANEL_FADE after the vines and done by Reveal's start", function()
      local s = copy(TEST)
      s.Open.Roots.Time = { 0, 0.4 }
      s.Open.Vines.Time = { 0.1, 0.45 }
      s.Open.Weave.Time = { 0.2, 0.8 }
      local problems = tangle:Check(s, HARANIR)
      assert.is_true(has(problems, "Panel.Tangle.Open.Roots.Time: up before the vines cross the middle"))
      assert.is_true(has(problems, "Panel.Tangle.Open.Vines.Time: at least 0.15 after the roots are up"))
      assert.is_true(has(problems, "Panel.Tangle.Open.Weave.Time: done by Reveal's start"))
      s = copy(TEST)
      s.Open.Weave.Time = { 0.2, 0.6 }
      problems = tangle:Check(s, HARANIR)
      assert.is_true(has(problems, "Panel.Tangle.Open.Weave.Time: ending at least 0.15 after the vines"))
      s = copy(TEST)
      s.Open.Vines.Time = { 0.05, 0.5 }
      s.Open.Roots.Time = { 0.1, 0.3 }
      problems = tangle:Check(s, HARANIR)
      assert.is_true(has(problems, "Panel.Tangle.Open.Vines.Time: from the roots' start"))
    end)

    it("holds every eased growth to PANEL_FADE or more and every fade to FADE_TIME", function()
      local s = copy(TEST)
      s.Open.Roots.Time = { 0, 0.1 }
      s.Open.Weave.Knit = 0.1
      s.Close.Roots.Time = { 0.3, 0.4 }
      s.Close.Sink.Time = { 0.42, 0.6 }
      s.Close.Rot.Time = { 0, 0.1 }
      s.Close.Threads.Time = { 0, 0.2 }
      s.Close.Soil.Time = { 0.05, 0.5 }
      local problems = tangle:Check(s, HARANIR)
      assert.is_true(has(problems, "Panel.Tangle.Open.Roots.Time: at least 0.15 long"))
      assert.is_true(has(problems, "Panel.Tangle.Open.Weave.Knit: at least 0.15"))
      assert.is_true(has(problems, "Panel.Tangle.Close.Roots.Time: at least 0.15 long"))
      assert.is_true(has(problems, "Panel.Tangle.Close.Sink.Time: at least 0.3 long"))
      assert.is_true(has(problems, "Panel.Tangle.Close.Rot.Time: at least 0.3 long"))
      assert.is_true(has(problems, "Panel.Tangle.Close.Threads.Time: at least 0.24 long"))
      assert.is_true(has(problems, "Panel.Tangle.Close.Soil.Time: at least 0.6 long"))
    end)

    it("orders the close: the sheet up by Vanish's start over FADE_TIME, the roots at their cells before any is "
      .. "dragged, no cell dragged before Vanish's end", function()
      local s = copy(TEST)
      s.Close.Sheet.In = { 0, 0.2 }
      s.Close.Sink.Time = { 0.25, 1.05 }
      s.Close.Roots.Time = { 0.04, 0.5 }
      local problems = tangle:Check(s, HARANIR)
      assert.is_true(has(problems, "Panel.Tangle.Close.Sheet.In: up by Vanish's start"))
      assert.is_true(has(problems, "Panel.Tangle.Close.Sink.Time: from FADE_TIME after Vanish's end"))
      assert.is_true(has(problems, "Panel.Tangle.Close.Roots.Time: at their cells by the sink's start"))
      s = copy(TEST)
      s.Close.Sheet.In = { 0, 0.05 }
      problems = tangle:Check(s, HARANIR)
      assert.is_true(has(problems, "Panel.Tangle.Close.Sheet.In: at least 0.12 long"))
      -- The soil over everything going under until the last of it has (review 2).
      s = copy(TEST)
      s.Close.Soil.Time = { 0.05, 0.7 }
      problems = tangle:Check(s, HARANIR)
      assert.is_true(has(problems, "Panel.Tangle.Close.Soil.Time: fading out from 2 FADE_TIME after the sink's end"))
      -- (the litter, each going by FADE_TIME after the sink's end or 2 FADE_TIME after it is born, under it: review 2.3)
      s = copy(TEST)
      s.Close.Soil.Time = { 0.05, s.Close.Sink.Time[2] + tangle.FADE_TIME + tangle:SoilOut(1) + 0.01 }
      assert.is_true(has(tangle:Check(s, HARANIR), "Panel.Tangle.Close.Soil.Time: fading out from 2 FADE_TIME"))
      s.Close.Litter = nil
      assert.is_false(has(tangle:Check(s, HARANIR), "Panel.Tangle.Close.Soil.Time"))
    end)

    it("needs what a run needs of each part, and art for every part it draws", function()
      local s = copy(TEST)
      s.Open.Roots.Tip = nil
      s.Open.Vines.Count = nil
      s.Open.Weave.Time = nil
      s.Open.Blooms.FrameRate = nil
      s.Open.Caps.Size = nil
      s.Open.Spores.Life = nil
      s.Open.Glow.Texture = nil
      s.Close.Sheet.Cell = nil
      s.Close.Rot.Time = nil
      s.Close.Threads.Width = nil
      s.Close.Roots.Count = nil
      s.Close.Sink.Time = nil
      s.Close.Soil.Height = nil
      s.Close.Litter.Size = nil
      s.Close.Spores.Colors = nil
      local problems = tangle:Check(s, HARANIR)
      for _, path in ipairs({ "Open.Roots.Tip", "Open.Vines.Count", "Open.Weave.Time", "Open.Blooms.FrameRate",
        "Open.Caps.Size", "Open.Spores.Life", "Open.Glow.Texture", "Close.Sheet.Cell", "Close.Rot.Time",
        "Close.Threads.Width", "Close.Roots.Count", "Close.Sink.Time", "Close.Soil.Height", "Close.Litter.Size",
        "Close.Spores.Colors" }) do
        assert.is_true(has(problems, "Panel.Tangle." .. path .. ": "), path)
      end
      s = copy(TEST)
      s.Close.Litter.Textures = nil
      problems = tangle:Check(s, HARANIR)
      assert.is_true(has(problems, "Panel.Tangle.Close.Litter.Textures: a texture or a list of them"))
      s.Close.Litter.Texture = "HaranirLeaf"
      assert.are.same({}, tangle:Check(s, HARANIR))
    end)

    it("refuses what the runtime cannot run: counts, shares, points, sizes out of range", function()
      local s = copy(TEST)
      s.Open.Roots.Width = 0
      s.Open.Roots.Sway = 0.8
      s.Open.Roots.TipBase = { 0, 1.5 }
      s.Open.Roots.Crumbs = 7
      s.Open.Vines.Count = 1
      s.Open.Vines.Width = -2
      s.Open.Blooms.Frames = 0
      s.Open.Blooms.Count = 6
      s.Open.Blooms.Stem = { 0.5 }
      s.Open.Caps.Count = 9
      s.Open.Spores.Count = 17
      s.Open.Spores.Size = { 11, 5 }
      s.Open.Glow.Alpha = 1.5
      s.Close.Sheet.Cell = 0
      s.Close.Rot.Alpha = -0.1
      s.Close.Threads.Count = 9
      s.Close.Roots.Count = 0
      s.Close.Sink.Shrink = 1.2
      s.Close.Soil.Height = 0
      s.Close.Litter.Count = 21
      s.Close.Spores.Count = 1.5
      local problems = tangle:Check(s, HARANIR)
      for _, path in ipairs({ "Open.Roots.Width", "Open.Roots.Sway", "Open.Roots.TipBase", "Open.Roots.Crumbs",
        "Open.Vines.Count", "Open.Vines.Width", "Open.Blooms.Frames", "Open.Blooms.Count", "Open.Blooms.Stem",
        "Open.Caps.Count", "Open.Spores.Count", "Open.Spores.Size", "Open.Glow.Alpha", "Close.Sheet.Cell",
        "Close.Rot.Alpha", "Close.Threads.Count", "Close.Roots.Count", "Close.Sink.Shrink", "Close.Soil.Height",
        "Close.Litter.Count", "Close.Spores.Count" }) do
        assert.is_true(has(problems, "Panel.Tangle." .. path .. ": "), path)
      end
      s = copy(TEST)
      s.Open.Vines.Count, s.Open.Blooms.Count, s.Open.Spores.Count, s.Close.Litter.Count = 2, 0, 0, 0
      assert.are.same({}, tangle:Check(s, HARANIR))
    end)

    it("names a colour or texture its theme does not have, every one a part names, in lists too (Troll review 3)",
      function()
      local s = copy(TEST)
      s.Open.Roots.Tip, s.Open.Vines.Glow, s.Open.Roots.CrumbColor = "NoTip", "Nope", "Nope2"
      s.Open.Vines.Halo = "NoHalo"
      s.Open.Roots.Crumb = "NoCrumb"
      s.Open.Spores.Colors = { "Spore", "Nope3" }
      s.Close.Litter.Textures = { "HaranirLeaf", "NoLeaf" }
      s.Close.Rot.Color = "Nope4"
      s.Close.Roots.Tip = "NoTip2"
      s.Close.Soil.Texture = "NoSoil"
      local problems = tangle:Check(s, HARANIR)
      for _, want in ipairs({ "Open.Roots.Tip: no texture named NoTip", "Open.Vines.Glow: no color named Nope",
        "Open.Roots.CrumbColor: no color named Nope2", "Open.Vines.Halo: no texture named NoHalo",
        "Open.Roots.Crumb: no texture named NoCrumb", "Open.Spores.Colors: no color named Nope3",
        "Close.Litter.Textures: no texture named NoLeaf", "Close.Rot.Color: no color named Nope4",
        "Close.Roots.Tip: no texture named NoTip2", "Close.Soil.Texture: no texture named NoSoil" }) do
        assert.is_true(has(problems, "Panel.Tangle." .. want), want)
      end
      s = copy(TEST)
      s.Open.Glow.Color, s.Open.Caps.Texture, s.Close.Soil.Texture = { 1, 0, 0, 1 }, "Interface\\t.png", 12345
      assert.are.same({}, tangle:Check(s, HARANIR))
      assert.is_true(has(tangle:Check(copy(SHIPPED), { Palette = {}, Textures = {} }),
        "Panel.Tangle.Open.Roots.Texture: no texture named HaranirRoot"))
      -- What Check refuses, Begin cannot draw.
      s = copy(TEST)
      s.Close.Litter.Colors = { "Nope" }
      theme(s)
      assert.is_false(pcall(tangle.Begin, tangle, panelOn(), "Close"))
    end)

    it("names a colour or texture as BetterBags resolves it: the theme's own, else what it inherits from Default",
      function()
      local raw = { Palette = {}, Textures = {} }
      local only = { Open = { Reveal = { 0.72, 0.92 }, Away = { 0.92, 1.1 },
        Roots = { Texture = "Glow", Tip = "Glow", Color = "White", Width = 20, Time = { 0, 0.3 } } } }
      local problems = tangle:Check(only, raw)
      assert.is_false(has(problems, "Open.Roots.Color"))
      assert.is_false(has(problems, "Open.Roots.Texture"))
      only.Open.Roots.Color = "NoSuchColour"
      assert.is_true(has(tangle:Check(only, raw), "Panel.Tangle.Open.Roots.Color: no color named NoSuchColour"))
    end)

    it("takes fewer textures than the cost ceiling for any data Check takes, by construction: the open under 100, the "
      .. "close under 164", function()
      assert.is_true(tangle.OPEN_MOST < 100, tangle.OPEN_MOST)
      assert.is_true(tangle.CLOSE_MOST < 164, tangle.CLOSE_MOST)
      local s = copy(SHIPPED)
      s.Open.Vines.Count, s.Open.Blooms.Count, s.Open.Caps.Count, s.Open.Spores.Count = tangle.MAX_VINES,
        tangle.MAX_BLOOMS, tangle.MAX_CAPS, tangle.MAX_SPORES
      s.Open.Roots.Crumbs = tangle.MAX_CRUMBS
      s.Close.Threads.Count, s.Close.Roots.Count, s.Close.Litter.Count, s.Close.Spores.Count = tangle.MAX_THREADS,
        tangle.MAX_ROOTS, tangle.MAX_LITTER, tangle.MAX_FALL
      s.Close.Sheet.Cell = 5
      assert.are.same({}, tangle:Check(s, HARANIR))
      theme(s)
      for _, size in ipairs({ { 800, 900, 0.75 }, { 1000, 458, 1 }, { 210, 151.2, 0.7 }, { 1400, 2000, 1 },
        { 1000, 30, 1 }, { 30, 1000, 1 }, { 600, 400, 1 } }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = tangle:Begin(bodyOn("RIGHT", size[1] * size[3], size[2] * size[3], size[3]), phase)
          local cap = phase == "Open" and 100 or 164
          assert.is_true(#run.taken < cap, string.format("%s %s x %s takes %d", phase, size[2], size[1], #run.taken))
          if phase == "Open" then
            assert.is_true(#run.pieces <= 48, #run.pieces)
          else
            assert.is_true(#run.sheet.cells <= 40, #run.sheet.cells)
          end
          run:Release()
        end
      end
    end)

    it("needs the part each part belongs to", function()
      local s = copy(TEST)
      s.Open.Roots, s.Close.Sheet = nil, nil
      local problems = tangle:Check(s, HARANIR)
      for _, want in ipairs({ "Open.Vines: needs Roots", "Open.Caps: needs Roots", "Open.Spores: needs Roots",
        "Close.Rot: needs Sheet", "Close.Threads: needs Sheet", "Close.Sink: needs Sheet",
        "Close.Litter: needs Sheet", "Close.Soil: needs Sheet", "Close.Spores: needs Sheet" }) do
        assert.is_true(has(problems, "Panel.Tangle." .. want), want)
      end
      s = copy(TEST)
      s.Open.Vines, s.Close.Sink = nil, nil
      problems = tangle:Check(s, HARANIR)
      for _, want in ipairs({ "Open.Weave: needs Vines", "Open.Blooms: needs Vines", "Close.Roots: needs Sink" }) do
        assert.is_true(has(problems, "Panel.Tangle." .. want), want)
      end
      s = copy(TEST)
      s.Open.Weave = nil
      assert.is_true(has(tangle:Check(s, HARANIR), "Panel.Tangle.Open.Glow: needs Weave"))
      assert.are.same({}, tangle:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3,
        Vanish = { 0, 0.3 } } }, HARANIR))
      s = copy(TEST)
      s.Open.Vines, s.Open.Weave, s.Open.Blooms, s.Open.Caps, s.Open.Spores, s.Open.Glow = nil, nil, nil, nil, nil, nil
      s.Close.Rot, s.Close.Threads, s.Close.Roots, s.Close.Sink, s.Close.Soil, s.Close.Litter, s.Close.Spores =
        nil, nil, nil, nil, nil, nil, nil
      assert.are.same({}, tangle:Check(s, HARANIR))
      -- A sheet with nothing to sink it fades where it lies, by time, gone by its clear time.
      theme(s)
      local run = tangle:Begin(panelOn(), "Close")
      run:Draw(s.Close.Sheet.In[2])
      for _, c in ipairs(run.sheet.cells) do assert.is_true(c.texture:IsShown() and alpha(c.texture) > 0.99) end
      assert.is_true(run.clear < 1 and run.clear <= tangle:ClearTime("Close", panelOn()) + 1e-9)
      run:Draw(run.clear)
      for _, c in ipairs(run.sheet.cells) do assert.is_false(c.texture:IsShown() and alpha(c.texture) > 0) end
      run:Release()
    end)

    it("needs every window and life long enough, and numbers that are finite", function()
      local s = copy(TEST)
      s.Open.Spores.Life = 0.05
      s.Close.Litter.Life = { 0.2, 0.3 }
      local problems = tangle:Check(s, HARANIR)
      assert.is_true(has(problems, "Panel.Tangle.Open.Spores.Life: at least 0.24 long"))
      assert.is_true(has(problems, "Panel.Tangle.Close.Litter.Life: at least 0.24 long"))
      s = copy(TEST)
      s.Open.Roots.Width = math.huge
      s.Close.Sink.Shrink = 0 / 0
      s.Close.Threads.Time = { 0, math.huge }
      s.Open.Vines.Width = -math.huge
      problems = tangle:Check(s, HARANIR)
      for _, path in ipairs({ "Open.Roots.Width", "Close.Sink.Shrink", "Close.Threads.Time", "Open.Vines.Width" }) do
        assert.is_true(has(problems, "Panel.Tangle." .. path), path)
      end
    end)

    it("lists in its key tables every key the shipped numbers give", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      each(SHIPPED, tangle.KEYS, "Tangle")
      each(SHIPPED.Open, tangle.OPEN_KEYS, "Open")
      each(SHIPPED.Close, tangle.CLOSE_KEYS, "Close")
      for _, phase in ipairs({ "Open", "Close" }) do
        for name, part in pairs(SHIPPED[phase]) do
          if type(part) == "table" and part[1] == nil then
            each(part, tangle.PART_KEYS[phase .. "." .. name], phase .. "." .. name)
          end
        end
      end
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(tangle:Spec())
      assert.is_false(tangle:Opens())
      assert.is_false(tangle:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.is_true(tangle:Opens() and tangle:Closes())
      assert.are.equal(0.92, tangle:OpenTime())
      assert.are.equal(0.92, tangle:OpenLock())
      assert.are.equal(0.3, tangle:CloseTime())
    end)

    it("knows when each phase's last part has gone, for a body given or the largest the screen holds: no run lingers "
      .. "past it", function()
      for _, which in ipairs({ "test", "shipped" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          for seed = 1, 3 do
            for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 }, { 600, 400, 1 }, { 30, 20, 1 }, { 0, 0, 1 },
              { 4000, 3000, 1 } }) do
              if which == "test" then theme(copy(TEST)) else shipped() end
              seeded(seed * 31)
              local panel = bodyOn("RIGHT", size[1], size[2], size[3])
              local run = tangle:Begin(panel, phase)
              local bound = tangle:ClearTime(phase, panel)
              assert.is_true(run.clear <= bound + 1e-9, string.format("%s %s %s %s x %s: lingers %.3f past %.3f",
                which, phase, seed, size[2], size[1], run.clear, bound))
              assert.is_true(bound <= run.clear + 1.5, string.format("%s %s %s: %.3f for %.3f", which, phase, size[2],
                bound, run.clear))
              if size[1] <= UIParent:GetHeight() and size[2] <= UIParent:GetWidth() then
                assert.is_true(run.clear <= tangle:ClearTime(phase) + 1e-9, which .. " " .. phase .. " no body "
                  .. size[2])
              end
              run:Draw(run.clear)
              for _, t in ipairs(run.taken) do
                assert.is_false(t:IsShown() and alpha(t) > 1e-6, phase .. " " .. tostring(t:GetTexture()))
              end
              run:Release()
            end
          end
        end
      end
      local s = copy(TEST)
      s.Open = { Reveal = { 0.2, 0.5 } }
      s.Close = { Hide = 0.3, Vanish = { 0, 0.3 } }
      theme(s)
      assert.is_true(near(tangle:ClearTime("Open"), 0.5))
      assert.is_true(near(tangle:ClearTime("Close"), 0.3))
      -- The spores living longest of all: the bound waits for them.
      s = copy(TEST)
      s.Open.Spores.Life = { 2, 3 }
      s.Close.Spores.Life = { 2, 3 }
      theme(s)
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = tangle:Begin(panelOn(), phase)
        assert.is_true(run.clear > 1.5, phase .. " " .. run.clear)
        assert.is_true(run.clear <= tangle:ClearTime(phase, panelOn()) + 1e-9)
        run:Release()
      end
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels and Caravan's, taking no mouse", function()
      local layer = tangle:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(61, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = tangle:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(tangle:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("roots and vines weaving the window together with bioluminescent spores", function()
    it("shows the panel over its Reveal, none before", function()
      local run = tangle:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.5))
      assert.are.equal(0, run:Unfold(0.72))
      assert.is_true(near(run:Unfold(0.82), smoothstep(0.77, 0.92, 0.82)))
      assert.are.equal(1, run:Unfold(0.92))
      run:Release()
    end)

    it("bursts two roots up from the body's bottom corners, up its sides and arching along its top to meet over its "
      .. "middle, each growing tip leading", function()
      local R = TEST.Open.Roots
      local run = tangle:Begin(panelOn(), "Open")
      for i = 1, 2 do
        local root = run.roots[i]
        local x0, y0 = run:rootPoint(i, 0, 0)
        assert.is_true(near(y0, 300, 1e-6), "from the bottom")
        assert.is_true(near(x0, i == 1 and L or L + 400, 1e-6), "at its corner")
        -- Up the side.
        local xs, ys = run:rootPoint(i, 300, R.Time[2] + 1)
        assert.is_true(near(xs, i == 1 and L or L + 400, 1e-6) and near(ys, 600, 1e-6), "up the side " .. xs .. " " .. ys)
        -- Meeting over the middle.
        local xe, ye = run:rootPoint(i, root.L, R.Time[2] + 1)
        assert.is_true(near(xe, L + 200, 1e-6) and near(ye, T, 1e-6), "meets " .. xe .. " " .. ye)
        assert.is_true(near(run:rootLength(i, R.Time[2]), root.L, 1e-6))
        assert.are.equal(0, select(2, run:rootLength(i, R.Time[1])))
        -- The tip at the head as it grows, pointing along the way.
        for _, when in ipairs({ 0.08, 0.15, 0.25 }) do
          run:Draw(when)
          local s = run:rootLength(i, when)
          local hx, hy = run:rootPoint(i, s, when)
          local c, uv = corners(root.tip), { root.tip:GetTexCoord() }
          local bx, by, n = 0, 0, 0
          for k = 1, 4 do
            if near(uv[2 * k - 1], R.TipBase[1], 1e-9) then bx, by, n = bx + c[k][1], by + c[k][2], n + 1 end
          end
          assert.are.equal(2, n)
          assert.is_true(near(bx / 2, hx, 1e-6) and near(by / 2, hy, 1e-6), "the tip's base on the head at " .. when)
          local mx, my = middle(root.tip)
          local tx, ty = run:rootTangent(i, s)
          assert.is_true((mx - hx) * tx + (my - hy) * ty > 0, "the tip ahead at " .. when)
        end
      end
      run:Release()
    end)

    it("tiles the bark along each root by its length, so it never slides as it grows, its segments meeting, "
      .. "tapering toward the tip", function()
      local run = tangle:Begin(panelOn(), "Open")
      for i = 1, 2 do
        local root = run.roots[i]
        local was = {}
        for _, when in ipairs({ 0.1, 0.2, 0.3 }) do
          run:Draw(when)
          local shown = {}
          local len = run:rootLength(i, when)
          for k, seg in ipairs(root.segs) do
            if seg:IsShown() and root.knots[k] < len then
              local uv = { seg:GetTexCoord() }
              -- Its start's art is where its knot is along the root, the same at every time.
              assert.is_true(near(uv[1], root.knots[k] / root.rep, 1e-9), "knot " .. k)
              if was[k] then assert.is_true(near(was[k], uv[1], 1e-12)) end
              was[k] = uv[1]
              table.insert(shown, k)
            end
          end
          for n = 2, #shown do
            local a, b = corners(root.segs[shown[n - 1]]), corners(root.segs[shown[n]])
            -- (UL, LL: the start; UR, LR: the end)
            assert.is_true(near(a[3][1], b[1][1], 1e-6) and near(a[3][2], b[1][2], 1e-6), "segments meet")
            assert.is_true(near(a[4][1], b[2][1], 1e-6) and near(a[4][2], b[2][2], 1e-6), "segments meet")
          end
        end
        -- Tapering: narrower toward the tip.
        assert.is_true(run:rootWidth(i, 0) > run:rootWidth(i, root.L / 2))
        assert.is_true(run:rootWidth(i, root.L / 2) > run:rootWidth(i, root.L))
        assert.is_true(near(run:rootWidth(i, 0), TEST.Open.Roots.Width, 1e-9))
      end
      run:Release()
    end)

    it("bends each root round its arch without its inner corners crossing, on a narrow body too", function()
      for _, size in ipairs({ { 600, 400 }, { 200, 20 }, { 150, 40 }, { 60, 300 } }) do
        local run = tangle:Begin(bodyOn("RIGHT", size[1], size[2]), "Open")
        for when = 0, TEST.Open.Reveal[1], 0.01 do
          run:Draw(when)
          for i = 1, 2 do
            for _, seg in ipairs(run.roots[i].segs) do
              if seg:IsShown() then
                assert.is_true(bothRound(seg), size[2] .. " x " .. size[1] .. " at " .. when)
                -- Its outer and inner edges run the same way along it (no bow tie).
                local c, uv = corners(seg), { seg:GetTexCoord() }
                local e = {}
                for k = 1, 4 do e[uv[2 * k] .. ":" .. (uv[2 * k - 1] > (uv[1] + uv[3] + uv[5] + uv[7]) / 4 and 1 or 0)] = c[k] end
                local o0, o1, n0, n1 = e["0:0"], e["0:1"], e["1:0"], e["1:1"]
                if o0 and o1 and n0 and n1 then
                  local dot = (o1[1] - o0[1]) * (n1[1] - n0[1]) + (o1[2] - o0[2]) * (n1[2] - n0[2])
                  assert.is_true(dot >= -1e-6, size[2] .. " x " .. size[1] .. " crossed at " .. when)
                end
              end
            end
          end
        end
        run:Release()
      end
    end)

    it("sways the roots a little as they grow, smoothly, settled and still by Reveal's start", function()
      local R = TEST.Open.Roots
      local run = tangle:Begin(panelOn(), "Open")
      local most = 0
      for when = 0, TEST.Open.Reveal[1], 0.005 do
        for _, p in ipairs({ 60, 150, 250, 450 }) do
          local x = run:rootPoint(1, p, when)
          if p < 300 then most = math.max(most, math.abs(x - L)) end
          assert.is_true(math.abs(x - L) <= R.Sway * R.Width + 1e-9 or p > 300)
        end
      end
      assert.is_true(most > 0.3 * R.Sway * R.Width, "it sways " .. most)
      local a = { run:rootPoint(1, 150, TEST.Open.Reveal[1]) }
      local b = { run:rootPoint(1, 150, TEST.Open.Reveal[2]) }
      assert.is_true(near(a[1], b[1], 1e-9) and near(a[1], L, 1e-9), "settled")
      run:Release()
    end)

    it("grows each root's and vine's tip within TRAVEL_SPEED, from nearer where its whole way would pass it, fading "
      .. "in there", function()
      for _, size in ipairs({ { 600, 400, 1 }, { 4320, 458, 1 } }) do
        local run = tangle:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Open")
        local most = 0.9 * tangle.TRAVEL_SPEED
        for i = 1, 2 do
          local v = fastest(function(t) return run:rootPoint(i, run:rootLength(i, t), 99) end, 0, 0.6, 0.0005)
          assert.is_true(v <= most + 1, size[1] .. " root " .. v)
        end
        for _, vine in ipairs(run.vines) do
          local v = fastest(function(t)
            local d = run:vineLength(vine, t)
            return vine.x0 + vine.dx * d, vine.y0 + vine.dy * d
          end, 0, 0.7, 0.0005)
          assert.is_true(v <= most + 1, size[1] .. " vine " .. v)
        end
        if size[1] > 4000 then
          assert.is_true(run.roots[1].L0 > 0, "the root starts part grown")
          assert.are.equal(0, select(2, run:rootLength(1, TEST.Open.Roots.Time[1])))
        end
        run:Release()
      end
    end)

    it("shoots vines diagonally both ways from the roots once the roots reach them, tips leading, done by their "
      .. "Time's end", function()
      local V = TEST.Open.Vines
      local run = tangle:Begin(panelOn(), "Open")
      local families = { A = 0, B = 0 }
      assert.is_true(#run.vines >= 2 and #run.vines <= V.Count)
      for _, vine in ipairs(run.vines) do
        families[vine.family] = families[vine.family] + 1
        assert.is_true(math.abs(vine.dx) > 0.2 and math.abs(vine.dy) > 0.2, "diagonal")
        assert.is_true((vine.dx * vine.dy > 0) == (vine.family == "A"))
        -- From a root, once that root has grown there.
        local onSide = near(vine.x0, L, 1e-6) or near(vine.x0, L + 400, 1e-6) or near(vine.y0, T, 1e-6)
        assert.is_true(onSide, "from a root")
        assert.is_true(run:rootLength(vine.root, vine.start) >= vine.reach - 1e-6, "the root there first")
        assert.is_true(vine.start >= V.Time[1] - 1e-9)
        assert.is_true(near(run:vineLength(vine, V.Time[2]), vine.L, 1e-9))
        assert.are.equal(0, select(2, run:vineLength(vine, vine.start)))
        run:Draw((vine.start + V.Time[2]) / 2)
        local d = run:vineLength(vine, (vine.start + V.Time[2]) / 2)
        local c, uv = corners(vine.tip), { vine.tip:GetTexCoord() }
        local bx, by = 0, 0
        for k = 1, 4 do
          if near(uv[2 * k - 1], 0, 1e-9) then bx, by = bx + c[k][1] / 2, by + c[k][2] / 2 end
        end
        assert.is_true(near(bx, vine.x0 + vine.dx * d, 1e-6) and near(by, vine.y0 + vine.dy * d, 1e-6), "tip leads")
      end
      assert.is_true(families.A > 0 and families.A == families.B)
      run:Release()
      -- Vines free to start at once still wait for their roots.
      local s = copy(TEST)
      s.Open.Vines.Time = { 0, s.Open.Vines.Time[2] }
      theme(s)
      run = tangle:Begin(panelOn(), "Open")
      local waited = false
      for _, vine in ipairs(run.vines) do
        assert.is_true(run:rootLength(vine.root, vine.start) >= vine.reach - 1e-6, "the root there first")
        if vine.start > 0.05 then waited = true end
      end
      assert.is_true(waited)
      run:Release()
    end)

    it("weaves the vines over and under at every crossing, alternating along each vine, the art continuous where "
      .. "one passes over", function()
      local run = tangle:Begin(panelOn(), "Open")
      assert.is_true(#run.crossings > 0)
      local sub = {}
      for _, vine in ipairs(run.vines) do
        sub[vine.family] = select(2, vine.texture:GetDrawLayer())
      end
      assert.is_true(sub.A < sub.B)
      for _, vine in ipairs(run.vines) do
        local list = {}
        for _, c in ipairs(run.crossings) do
          if c.A == vine or c.B == vine then table.insert(list, { d = c.A == vine and c.dA or c.dB, over = c.over }) end
        end
        table.sort(list, function(a, b) return a.d < b.d end)
        for n = 2, #list do
          assert.are_not.equal(list[n - 1].over, list[n].over, "alternating")
        end
      end
      run:Draw(TEST.Open.Reveal[1])
      local patched = 0
      for _, p in ipairs(run.patches) do
        local c = p.crossing
        assert.are.equal("A", c.over)
        assert.is_true(select(2, p.texture:GetDrawLayer()) > sub.B)
        assert.is_true(covers(p.texture, c.x + (run.mirrored and 0 or 0), c.y), "over the crossing")
        local uv = { p.texture:GetTexCoord() }
        local mu = (uv[1] + uv[3] + uv[5] + uv[7]) / 4
        assert.is_true(near(mu, c.dA / c.A.rep, 1e-6), "the over vine's art there")
        patched = patched + 1
      end
      local overA = 0
      for _, c in ipairs(run.crossings) do if c.over == "A" then overA = overA + 1 end end
      assert.are.equal(overA, patched)
      run:Release()
    end)

    it("flares a soft glowing node where vines cross, once both have passed", function()
      local run = tangle:Begin(panelOn(), "Open")
      local lit = 0
      for _, c in ipairs(run.crossings) do
        assert.is_true(c.time >= run:passAt(c.A, c.dA) - 1e-9 and c.time >= run:passAt(c.B, c.dB) - 1e-9)
        if c.halo then
          local _, a = run:haloAt(c, c.time - 0.001)
          assert.are.equal(0, a)
          local half, b = run:haloAt(c, c.time + tangle.FADE_TIME)
          assert.is_true(b > 0.9 and half > 0)
          run:Draw(c.time + tangle.FADE_TIME)
          local mx, my = middle(c.halo)
          assert.is_true(near(mx, c.x, 1e-6) and near(my, c.y, 1e-6))
          lit = lit + 1
        end
      end
      assert.is_true(lit > 0)
      run:Release()
    end)

    it("knits the window as the body's art tiled at Tile, as the fill tiles it, from at most 48 pieces meeting "
      .. "exactly, on both sides", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = tangle:Begin(panelOn(side), "Open")
        assert.is_true(#run.pieces <= 48)
        run:Draw(TEST.Open.Weave.Time[2])
        local total = 0
        for _, piece in ipairs(run.pieces) do
          local t = piece.texture
          assert.is_true(t:IsShown() and near(alpha(t), 1, 1e-9))
          total = total + filled(t)
          local c, uv = corners(t), { t:GetTexCoord() }
          for k = 1, 4 do
            local fromLeft = c[k][1] - L -- (the fill tiles from the left on both sides)
            assert.is_true(near(uv[2 * k - 1], fromLeft / 200, 1e-6) and near(uv[2 * k], (T - c[k][2]) / 200, 1e-6),
              side .. " art where it lies")
          end
        end
        assert.is_true(near(total, 400 * 600, 1e-3), side .. " covers the body " .. total)
        -- No piece over another.
        for _, x in ipairs({ 1013, 1123, 1199.5, 1250, 1388 }) do
          for _, y in ipairs({ 311, 463, 600.5, 777, 890 }) do
            local n = 0
            for _, piece in ipairs(run.pieces) do
              if covers(piece.texture, x, y) then n = n + 1 end
            end
            assert.is_true(n >= 1 and n <= 4, side .. " " .. x .. "," .. y .. ": " .. n)
          end
        end
        run:Release()
      end
    end)

    it("knits each diamond only after the vines bounding it have passed, filling in from its edges toward its middle, "
      .. "its growing inner edge soft", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = tangle:Begin(panelOn(side), "Open")
        for _, cell in ipairs(run.cells) do
          assert.is_true(#cell.edges >= 2)
          -- A whole diamond fills from its four edges; a half diamond at the body's edge from its two vine edges.
          assert.are.equal(#cell.edges, #cell.pieces)
          for _, e in ipairs(cell.edges) do
            assert.is_true(run:passAt(e.vine, e.far) <= cell.start + 1e-9, "its vine passed")
          end
          assert.is_true(cell.start >= TEST.Open.Weave.Time[1] - 1e-9)
          for _, piece in ipairs(cell.pieces) do
            local _, a = run:pieceAt(piece, cell.start - 0.001)
            assert.are.equal(0, a)
            local mid = (cell.start + cell.stop) / 2
            local q, _, prog = run:pieceAt(piece, mid)
            assert.is_true(prog > 0.2 and prog < 0.8, prog)
            -- Its edge whole from the start, a band growing in from it: its inner corners each prog of the way from
            -- its ends toward the cell's middle, so the hole left is the cell's own shape, smaller (no needles).
            local function on(p, x, y) return near(p.x, x, 1e-6) and near(p.y, y, 1e-6) end
            assert.is_true(on(q[1], piece.e1.x, piece.e1.y) and on(q[2], piece.e2.x, piece.e2.y), "on its edge")
            local function inward(e) return e.x + (piece.center.x - e.x) * prog, e.y + (piece.center.y - e.y) * prog end
            local i1x, i1y = inward(piece.e1)
            local i2x, i2y = inward(piece.e2)
            assert.is_true(on(q[3], i1x, i1y) and on(q[4], i2x, i2y), "growing in")
            run:Draw(mid)
            local full = math.abs((piece.e1.x - piece.center.x) * (piece.e2.y - piece.center.y)
              - (piece.e1.y - piece.center.y) * (piece.e2.x - piece.center.x)) / 2
            assert.is_true(near(filled(piece.texture), full * (1 - (1 - prog) ^ 2), 1e-3), "grown in to its share")
            -- Soft where it grows: its inner corners fainter than its edge, by the vertex slots on either side (once it
            -- has faded in).
            local tm = math.max(mid, cell.start + tangle.FADE_TIME)
            run:Draw(tm)
            local _, _, pm = run:pieceAt(piece, tm)
            i1x, i1y = inward(piece.e1)
            i2x, i2y = inward(piece.e2)
            if pm < 1 then
              i1x, i1y = piece.e1.x + (piece.center.x - piece.e1.x) * pm, piece.e1.y + (piece.center.y - piece.e1.y) * pm
              i2x, i2y = piece.e2.x + (piece.center.x - piece.e2.x) * pm, piece.e2.y + (piece.center.y - piece.e2.y) * pm
            end
            local sa, c = slotAlphas(piece.texture), corners(piece.texture)
            local edgeA, innerA = 0, 1
            for k = 1, 4 do
              local x = side == "LEFT" and 2 * (L + 200) - c[k][1] or c[k][1]
              if (near(x, i1x, 1e-6) and near(c[k][2], i1y, 1e-6)) or (near(x, i2x, 1e-6) and near(c[k][2], i2y, 1e-6))
              then innerA = math.min(innerA, sa[k])
              else edgeA = math.max(edgeA, sa[k]) end
            end
            assert.is_true(pm >= 1 or innerA < edgeA - 1e-3, side .. " soft inner edge " .. innerA .. " " .. edgeA)
          end
          -- Whole and even once knit.
          run:Draw(cell.stop)
          for _, piece in ipairs(cell.pieces) do
            for _, v in ipairs(slotAlphas(piece.texture)) do assert.is_true(near(v, 1, 1e-9)) end
          end
        end
        run:Release()
      end
    end)

    it("has every piece of the window in place and still by Reveal's start", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = tangle:Begin(panelOn(side), "Open")
        for _, cell in ipairs(run.cells) do
          assert.is_true(cell.stop <= TEST.Open.Weave.Time[2] + 1e-9)
          assert.is_true(cell.stop - cell.start >= tangle.PANEL_FADE - 1e-9)
        end
        local was
        for _, when in ipairs({ TEST.Open.Weave.Time[2], TEST.Open.Reveal[1], 0.8, TEST.Open.Reveal[2] }) do
          run:Draw(when)
          local now = {}
          for _, piece in ipairs(run.pieces) do
            table.insert(now, string.format("%s %.6f", table.concat({ piece.texture:GetVertexOffset(1) }, ","),
              alpha(piece.texture)))
          end
          if was then assert.are.same(was, now) end
          was = now
        end
        run:Release()
      end
    end)

    it("opens glowing flowers at some crossings, their frames stepping at most FrameRate a second", function()
      local B = TEST.Open.Blooms
      local run = tangle:Begin(panelOn(), "Open")
      assert.is_true(#run.blooms > 0 and #run.blooms <= math.min(B.Count, #run.crossings))
      for _, b in ipairs(run.blooms) do
        local was, changed = nil, nil
        local x, y = run:bloomAt(b, b.open + 0.5)
        assert.is_true(near(x, b.crossing.x, 1e-6) and near(y, b.crossing.y, 1e-6), "its stem on the crossing")
        assert.are.equal(1, select(4, run:bloomAt(b, b.open)))
        assert.are.equal(B.Frames, select(4, run:bloomAt(b, b.open + B.Frames / B.FrameRate + 0.01)))
        for when = b.open, b.open + 1, 1 / 480 do
          local f = select(4, run:bloomAt(b, when))
          if was and f ~= was then
            if changed then assert.is_true(when - changed >= 1 / B.FrameRate - 1 / 480 - 1e-9) end
            changed = when
          end
          was = f
        end
        assert.is_true(b.open >= b.crossing.time - 1e-9)
      end
      run:Release()
    end)

    it("pops glowing caps up along the roots once a root has grown past them, standing out from it", function()
      local run = tangle:Begin(panelOn(), "Open")
      assert.are.equal(TEST.Open.Caps.Count, #run.caps)
      for _, c in ipairs(run.caps) do
        assert.is_true(run:rootLength(c.root, c.born) >= c.p - 1e-6)
        local _, _, half, a = run:capAt(c, c.born - 0.001)
        assert.is_true(a == 0 and half == 0)
        local x, y, h2, a2 = run:capAt(c, TEST.Open.Reveal[1])
        assert.is_true(a2 > 0.99 and near(h2, TEST.Open.Caps.Size / 2, 1e-6))
        local px, py = run:rootPoint(c.root, c.p, TEST.Open.Reveal[1])
        assert.is_true(math.sqrt((x - px) ^ 2 + (y - py) ^ 2) <= TEST.Open.Roots.Width, "on its root")
      end
      run:Release()
    end)

    it("rises bioluminescent spores from the blooms and the roots, in the theme's glows, fading evenly by time",
      function()
      local S = TEST.Open.Spores
      local run = tangle:Begin(panelOn(), "Open")
      assert.are.equal(S.Count, #run.spores)
      local fromBloom, fromRoot = 0, 0
      for n, m in ipairs(run.spores) do
        local x0, y0, _, a0 = run:moteAt(m, m.born)
        assert.are.equal(0, a0)
        local _, y1, _, a1 = run:moteAt(m, m.born + 0.6 * (m.stop - m.born))
        assert.is_true(y1 > y0, "rising")
        assert.is_true(a1 > 0)
        assert.are.equal(0, select(4, run:moteAt(m, m.stop)))
        local want = { tangle.Style:RGBA(S.Colors[(n - 1) % #S.Colors + 1]) }
        assert.is_true(near(m.color[1], want[1]) and near(m.color[2], want[2]))
        if m.source == "bloom" then fromBloom = fromBloom + 1 else fromRoot = fromRoot + 1 end
        assert.is_true(x0 >= L - 1 and x0 <= L + 401)
      end
      assert.is_true(fromBloom > 0 and fromRoot > 0)
      run:Release()
    end)

    it("breathes a soft light over the woven window as it completes, held inside the room", function()
      local run = tangle:Begin(panelOn(), "Open")
      local G = run.glow
      assert.are.equal(0, run:glowAt(TEST.Open.Weave.Time[1]))
      assert.is_true(run:glowAt(TEST.Open.Weave.Time[2]) > 0.5)
      assert.are.equal(0, run:glowAt(TEST.Open.Away[2]))
      run:Draw(TEST.Open.Weave.Time[2])
      within(G.texture, run.xl, run.xr, run.yb, run.yt, "glow")
      local a = shapes(run)
      run:Draw(TEST.Open.Reveal[1])
      local c1 = corners(G.texture)
      run:Draw(TEST.Open.Weave.Time[2])
      local c2 = corners(G.texture)
      assert.are.same(c1, c2)
      assert.is_true(#a > 0)
      run:Release()
    end)

    it("fades the roots, the trellis and the woven window over Away, the panel's own art in their place", function()
      local O = TEST.Open
      local run = tangle:Begin(panelOn(), "Open")
      run:Draw(O.Away[1])
      for _, piece in ipairs(run.pieces) do assert.is_true(near(alpha(piece.texture), 1, 1e-9)) end
      run:Draw((O.Away[1] + O.Away[2]) / 2)
      for _, piece in ipairs(run.pieces) do assert.is_true(near(alpha(piece.texture), 0.5, 1e-6)) end
      run:Draw(O.Away[2])
      local motes = {}
      for _, m in ipairs(run.motes) do motes[m.texture] = true end
      for _, t in ipairs(run.taken) do
        if not motes[t] then assert.is_false(t:IsShown() and alpha(t) > 0, tostring(t:GetTexture())) end
      end
      run:Release()
    end)

    it("draws the mirror image on a panel on the left of the screen", function()
      local a = tangle:Begin(panelOn("RIGHT"), "Open")
      seeded()
      local b = tangle:Begin(panelOn("LEFT"), "Open")
      for _, when in ipairs({ 0.1, 0.3, 0.5, 0.7 }) do
        a:Draw(when)
        b:Draw(when)
        assert.are.same(shapes(a), shapes(b, true, L + 200))
      end
      a:Release()
      b:Release()
    end)
  end)

  describe("decomposing into the soil, pulled underground by roots", function()
    it("fades the panel over Vanish and hides it at Hide", function()
      local run = tangle:Begin(panelOn(), "Close")
      assert.are.equal(1, run:Raise(0.1))
      assert.is_true(near(run:Raise(0.2), 1 - smoothstep(0.12, 0.3, 0.2)))
      assert.are.equal(0, run:Raise(0.3))
      run:Release()
    end)

    it("lays the body's art over the panel over In as a sheet of at most 40 cells tiling it exactly at Tile, as the "
      .. "panel shows at rest, both sides", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = tangle:Begin(panelOn(side), "Close")
        assert.is_true(#run.sheet.cells <= 40)
        run:Draw(0)
        for _, c in ipairs(run.sheet.cells) do assert.is_false(c.texture:IsShown() and alpha(c.texture) > 0) end
        run:Draw(TEST.Close.Sheet.In[2])
        local total = 0
        for _, c in ipairs(run.sheet.cells) do
          local t = c.texture
          assert.is_true(near(alpha(t), 1, 1e-9))
          total = total + filled(t)
          local cs, uv = corners(t), { t:GetTexCoord() }
          for k = 1, 4 do
            local fromLeft = cs[k][1] - L
            assert.is_true(near(uv[2 * k - 1], fromLeft / 200, 1e-6) and near(uv[2 * k], (T - cs[k][2]) / 200, 1e-6))
          end
        end
        assert.is_true(near(total, 400 * 600, 1e-3), total)
        run:Release()
      end
    end)

    it("drags no cell before Vanish's end, holding the sheet's outline still until each cell starts to go under and "
      .. "every cell's middle until its column is grabbed", function()
      local C = TEST.Close
      for _, size in ipairs({ { 600, 400, 1 }, { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        local run = tangle:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Close")
        for _, g in ipairs(run.groups) do
          assert.is_true(g.grab >= C.Vanish[2] - 1e-9)
          for _, c in ipairs(g.cells) do
            assert.is_true(c.fadeOut[1] >= C.Vanish[2] - 1e-9, "no cell going before Vanish's end")
            for when = 0, g.grab, 0.01 do
              local q = run:sheetAt(c, when)
              local mx, my = (q[1].x + q[4].x) / 2, (q[1].y + q[4].y) / 2
              assert.is_true(near(mx, c.mx, 1e-9) and near(my, c.my, 1e-9), "its middle still at " .. when)
              if when <= c.fadeOut[1] then
                for n = 1, 4 do
                  assert.is_true(near(q[n].x, c.v[n].x, 1e-9) and near(q[n].y, c.v[n].y, 1e-9), "still at " .. when)
                end
              end
            end
          end
        end
        run:Release()
      end
    end)

    it("spreads the rot up from the bottom: each cell withering in turn toward the Rot colour, eaten in patches",
      function()
      local C = TEST.Close
      local run = tangle:Begin(panelOn(), "Close")
      local rot = { tangle.Style:RGBA(C.Rot.Color) }
      for _, c in ipairs(run.sheet.cells) do
        for _, d in ipairs(run.sheet.cells) do
          if d.my < c.my - 1e-6 then assert.is_true(d.wither <= c.wither + 1e-9, "lower first") end
        end
        assert.is_true(c.wither >= C.Rot.Time[1] - 1e-9 and c.wither <= C.Rot.Time[2] + 1e-9)
        local _, _, _, w0 = run:sheetAt(c, c.wither)
        assert.are.equal(0, w0)
        local _, _, _, w1 = run:sheetAt(c, c.wither + tangle.ROT_WITHER)
        assert.are.equal(1, w1)
        if c.wither + tangle.ROT_WITHER <= c.fadeOut[1] then
          run:Draw(c.wither + tangle.ROT_WITHER)
          local r, g = c.texture:GetVertexColor()
          assert.is_true(math.abs(r - rot[1]) < 0.8 * (1 - rot[1]) and math.abs(g - rot[2]) < 0.8 * (1 - rot[2]),
            "darkened")
        end
        run:Draw(math.min(c.wither + tangle.ROT_WITHER, c.fadeOut[1]))
        assert.is_true(named(c.rot, "rot.png") and c.rot:IsShown())
        if c.wither + tangle.ROT_WITHER < c.group.grab then
          -- The rot's art lies on the body, turned and large, so its tile never shows a repeat across the sheet.
          local cs, uv = corners(c.rot), { c.rot:GetTexCoord() }
          for k = 1, 4 do
            local u, v = run:rotArt(cs[k][1], cs[k][2])
            assert.is_true(near(uv[2 * k - 1], u, 1e-6) and near(uv[2 * k], v, 1e-6))
          end
          assert.is_true(tangle.ROT_TILE >= 400 and math.abs(math.sin(tangle.ROT_TURN)) > 0.2)
        end
      end
      local f1, f2 = run:frontAt(0.1), run:frontAt(0.3)
      assert.is_true(f1 < f2)
      -- A soft front climbing the sheet: below it the rot, above it none, each cell across it lit by its slots.
      run:Draw(0.25)
      local front, crossing = run:frontAt(0.25), 0
      for _, c in ipairs(run.sheet.cells) do
        if c.rot:IsShown() then
          local cs, sa = corners(c.rot), slotAlphas(c.rot)
          for k = 1, 4 do
            for m = 1, 4 do
              if cs[k][2] < cs[m][2] - 1 then assert.is_true(sa[k] >= sa[m] - 1e-9, "stronger lower") end
            end
          end
          if math.abs(sa[1] - sa[2]) > 1e-6 or math.abs(sa[3] - sa[4]) > 1e-6 then crossing = crossing + 1 end
        end
        if c.v[2].y > front + 1e-6 then assert.is_false(c.rot:IsShown() and alpha(c.rot) > 0, "none above") end
      end
      assert.is_true(crossing > 0, "a front")
      -- Soft: somewhere on it the rot is part strong.
      local part = false
      for _, c in ipairs(run.sheet.cells) do
        if c.rot:IsShown() then
          for _, v in ipairs(slotAlphas(c.rot)) do
            local own = c.rotColor[4]
            if v > 0.05 * own and v < 0.95 * own then part = true end
          end
        end
      end
      assert.is_true(part, "a soft front")
      assert.is_true(SHIPPED.Close.Rot.Alpha <= 0.5)
      run:Release()
    end)

    it("creeps glowing threads up across the sheet from its bottom, faded in and out by time", function()
      local Th = TEST.Close.Threads
      local run = tangle:Begin(panelOn(), "Close")
      assert.are.equal(Th.Count, #run.threads)
      -- Wandering, unevenly spaced, some branching off another once it has crept there.
      local xs, branches = {}, 0
      for _, th in ipairs(run.threads) do
        if th.parent then
          branches = branches + 1
          local px, py = run:threadPoint(th.parent, th.fork)
          local bx, by = run:threadPoint(th, 0)
          assert.is_true(near(px, bx, 1e-6) and near(py, by, 1e-6), "from its parent")
          assert.is_true(th.t0 >= run:threadWhen(th.parent, th.fork) - 1e-9, "once its parent is there")
        else
          table.insert(xs, (run:threadPoint(th, 0)))
        end
        local straight = true
        for n = 3, #th.pts do
          local a, b, c = th.pts[n - 2], th.pts[n - 1], th.pts[n]
          if math.abs((b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x)) > 1 then straight = false end
        end
        assert.is_false(straight, "wandering")
      end
      assert.is_true(branches >= 1, "branching")
      table.sort(xs)
      local gaps = {}
      for n = 2, #xs do table.insert(gaps, xs[n] - xs[n - 1]) end
      table.sort(gaps)
      assert.is_true(#gaps < 2 or gaps[#gaps] > 1.3 * gaps[1], "unevenly spaced")
      local off = false
      for _, th in ipairs(run.threads) do
        if th.parent == nil then
          local x0 = run:threadPoint(th, 0)
          if math.abs(x0 - (L + 400 * (th.index - 0.5) / Th.Count)) > 0.1 * 400 / Th.Count then off = true end
        end
      end
      assert.is_true(off, "not on an even spacing")
      -- Brightest at its creeping tip.
      run:Draw(0.2)
      for _, th in ipairs(run.threads) do
        local d = run:threadAt(th, 0.2)
        local head
        for n, seg in ipairs(th.segs) do
          if th.knots[n] < d then head = seg end
        end
        if head and head:IsShown() and d < th.L - 1e-6 then
          local uv, sa = { head:GetTexCoord() }, slotAlphas(head)
          local hi, lo = -1, 2
          for k = 1, 4 do
            if near(uv[2 * k - 1], d / th.rep, 1e-6) then hi = math.max(hi, sa[k]) else lo = math.min(lo, sa[k]) end
          end
          assert.is_true(hi > lo, "brightest at its tip " .. hi .. " " .. lo)
        end
      end
      for _, th in ipairs(run.threads) do
        local x0, y0 = run:threadPoint(th, 0)
        if th.parent == nil then
          assert.is_true(near(y0, 300, 1e-6) and x0 >= L and x0 <= L + 400, "from the bottom")
        end
        local d1, d2 = run:threadAt(th, 0.1), run:threadAt(th, 0.25)
        assert.is_true(d2 > d1, "creeping up")
        assert.are.equal(0, select(2, run:threadAt(th, Th.Time[1])))
        assert.are.equal(0, select(2, run:threadAt(th, Th.Time[2])))
        local _, yh = run:threadPoint(th, d2)
        assert.is_true(yh > y0)
        assert.are.equal("ADD", th.segs[1]:GetBlendMode())
      end
      run:Release()
    end)

    it("erupts a root up each column from the bottom, reaching its top cell before it is dragged, its tip curling "
      .. "round it, then hauling it under", function()
      local C = TEST.Close
      local run = tangle:Begin(panelOn(), "Close")
      assert.is_true(#run.groups >= 1 and #run.groups <= C.Roots.Count)
      for _, g in ipairs(run.groups) do
        local root0, _, a0 = run:rootHold(g, C.Roots.Time[1])
        assert.are.equal(0, a0)
        assert.is_true(near(root0.y, 300, 1e-6) or root0.y < 300)
        local _, tipAt, a1, ang1 = run:rootHold(g, g.grab)
        local q = run:sheetAt(g.top, g.grab)
        local gx, gy = run:gripOf(g, g.grab)
        assert.is_true(near(tipAt.x, gx, 1e-6) and near(tipAt.y, gy, 1e-6), "at its cell")
        assert.is_true(gy <= q[1].y + g.top.ch and gy >= q[2].y, "on the cell")
        assert.is_true(a1 > 0.99)
        local _, _, _, ang0 = run:rootHold(g, C.Roots.Time[1] + 0.05)
        assert.is_true(math.abs(ang1 - ang0) > 1, "curled")
        -- Up beside its column, then over the top of its top cell, its tip pointing down onto it.
        assert.is_true(math.sin(ang0) > 0.5, "rising")
        assert.is_true(math.sin(ang1) < -0.3, "curled over, pointing down")
        assert.is_true(tipAt.x >= q[1].x - 1e-6 and tipAt.x <= q[3].x + 1e-6, "over its cell")
        assert.is_true(gy >= q[1].y - 0.3 * g.top.ch, "at its top")
        local pts = run:holdPath(g, g.grab)
        local beside = false
        for _, p in ipairs(pts) do
          if p.y < q[2].y and (p.x < q[1].x or p.x > q[3].x) then beside = true end
        end
        assert.is_true(beside, "beside its column")
        -- A root's gentle wave: not one straight pole.
        local wavy = false
        for n = 3, #pts do
          local a, b, c = pts[1], pts[n - 1], pts[n]
          if c.y < q[2].y and math.abs((b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x)) > 1 then wavy = true end
        end
        assert.is_true(wavy, "wavy")
        -- Hauling: the tip goes down with the cell.
        local _, t2 = run:rootHold(g, g.grab + 0.2)
        local gx2, gy2 = run:gripOf(g, g.grab + 0.2)
        assert.is_true(t2.y < tipAt.y and near(t2.y, gy2, 1e-6) and near(t2.x, gx2, 1e-6))
        -- Its tip as wide as the root's end (tip.png's base is drawn as tall as root.png's canvas).
        run:Draw(g.grab + 0.1)
        local last = g.root.segs[#g.root.segs]
        local rc, ruv = corners(last), { last:GetTexCoord() }
        local far, ends = -1, {}
        for k = 1, 4 do far = math.max(far, ruv[2 * k - 1]) end
        for k = 1, 4 do if near(ruv[2 * k - 1], far, 1e-9) then table.insert(ends, rc[k]) end end
        local tc, tuv = corners(g.root.tip), { g.root.tip:GetTexCoord() }
        local base = {}
        for k = 1, 4 do if near(tuv[2 * k - 1], 0, 1e-9) then table.insert(base, tc[k]) end end
        local we = math.sqrt((ends[1][1] - ends[2][1]) ^ 2 + (ends[1][2] - ends[2][2]) ^ 2)
        local wb = math.sqrt((base[1][1] - base[2][1]) ^ 2 + (base[1][2] - base[2][2]) ^ 2)
        assert.is_true(near(wb, tangle.ROOT_TIP * we, 1e-6), "tip " .. wb .. " for its end " .. we)
        assert.are.equal(0, select(3, run:rootHold(g, g.top.fadeOut[2])))
      end
      run:Release()
    end)

    it("drags each column down into the soil, narrowing toward its root as a whole, each cell darkening and fading "
      .. "evenly by time before its path's end", function()
      local s = copy(TEST)
      s.Close.Sink.Shrink = 0.8
      theme(s)
      local C = s.Close
      local run = tangle:Begin(panelOn(), "Close")
      for _, g in ipairs(run.groups) do
        assert.are.equal(1, run:narrowAt(g, g.grab))
        assert.is_true(near(run:narrowAt(g, C.Sink.Time[2]), C.Sink.Shrink, 1e-9), "narrowed")
      end
      for _, c in ipairs(run.sheet.cells) do
        local g = c.group
        local q0 = run:sheetAt(c, g.grab)
        local q1, _, s1 = run:sheetAt(c, (g.grab + c.arrive) / 2)
        assert.is_true(near(s1, run:narrowAt(g, (g.grab + c.arrive) / 2), 1e-12), "the column's narrowing, not its own")
        local y0 = (q0[1].y + q0[2].y) / 2
        local y1 = (q1[1].y + q1[2].y) / 2
        assert.is_true(y1 < y0 or c.d <= 1e-9, "going down")
        -- Fading evenly by time, gone as it reaches its path's end, which lies inside the room.
        assert.is_true(near(c.fadeOut[2], c.arrive, 1e-9))
        assert.is_true(c.fadeOut[2] - c.fadeOut[1] >= tangle.FADE_TIME - 1e-9)
        local _, am = run:sheetAt(c, (c.cellFade[1] + c.cellFade[2]) / 2)
        assert.is_true(near(am, 0.5, 1e-6), "evenly " .. am)
        assert.is_true(c.cellFade[1] == c.fadeOut[1] and c.cellFade[2] - c.cellFade[1] >= tangle.FADE_TIME - 1e-9)
        -- Crumbling into the soil: the cell itself goes first, its rot's patches last, by time.
        run:Draw(c.cellFade[2])
        assert.is_false(c.texture:IsShown() and alpha(c.texture) > 0)
        if c.cellFade[2] < c.arrive - 1e-6 and run:rotShare(c.v[2].y, c.cellFade[2]) > 0 then
          assert.is_true(c.rot:IsShown() and alpha(c.rot) > 0, "crumbs of it left")
        end
        run:Draw(c.arrive)
        assert.is_false(c.rot:IsShown() and alpha(c.rot) > 0)
        local qe = run:sheetAt(c, c.arrive)
        local qa = run:sheetAt(c, c.arrive + 0.2)
        for n = 1, 4 do
          assert.is_true(near(qe[n].y, qa[n].y, 1e-9), "its path ends")
          assert.is_true(qe[n].y >= run.yb - 1e-6)
        end
        assert.is_true(c.arrive <= C.Sink.Time[2] + tangle.FADE_TIME + 1e-9)
      end
      run:Release()
    end)

    it("swallows each column into the soil as one joined piece: its cells edge to edge, each fading from when its lower "
      .. "edge reaches the soil's top line", function()
      local narrowing = copy(TEST)
      narrowing.Close.Sink.Shrink = 0.8
      theme(narrowing)
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 }, { 600, 400, 1 } }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          local run = tangle:Begin(bodyOn(side, size[1], size[2], size[3]), "Close")
          local what = size[2] .. " " .. side
          local byPlace = {}
          for _, c in ipairs(run.sheet.cells) do byPlace[c.i .. ":" .. c.j] = c end
          for _, g in ipairs(run.groups) do
            for when = g.grab, TEST.Close.Sink.Time[2], 0.01 do
              for _, c in ipairs(g.cells) do
                local below, right = byPlace[c.i .. ":" .. (c.j + 1)], byPlace[(c.i + 1) .. ":" .. c.j]
                local function joined(d, a1, a2, b1, b2)
                  if d == nil or d.group ~= g or when >= c.pathEnd or when >= d.pathEnd then return end
                  local q, r = run:sheetAt(c, when), run:sheetAt(d, when)
                  assert.is_true(near(q[a1].x, r[b1].x, 1e-6) and near(q[a1].y, r[b1].y, 1e-6)
                    and near(q[a2].x, r[b2].x, 1e-6) and near(q[a2].y, r[b2].y, 1e-6), what .. " a gap at " .. when)
                end
                joined(below, 2, 4, 1, 3)
                joined(right, 3, 4, 1, 2)
              end
            end
          end
          for _, c in ipairs(run.sheet.cells) do
            local g = c.group
            -- Going under from when its lower edge reaches the soil's top line, at least FADE_TIME by time.
            assert.is_true(near(c.fadeOut[1], math.max(c.swallow, g.grab), 1e-9))
            assert.is_true(c.fadeOut[2] - c.fadeOut[1] >= tangle.FADE_TIME - 1e-9)
            if c.swallow > g.grab then
              local q = run:sheetAt(c, c.swallow)
              assert.is_true(near(q[2].y, run.line, 1e-6), what .. " its lower edge on the line")
            end
          end
          run:Release()
        end
      end
      -- On the shipped numbers, each stays whole above the line until it goes under (within a frame or two).
      shipped()
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        local run = tangle:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Close")
        for _, c in ipairs(run.sheet.cells) do
          assert.is_true(math.max(c.swallow, c.group.grab) - c.fadeOut[1] <= 0.035, size[2] .. " fading above the line "
            .. (math.max(c.swallow, c.group.grab) - c.fadeOut[1]))
        end
        run:Release()
      end
    end)

    it("hauls every corner within TRAVEL_SPEED however short the sink, its way ending nearer", function()
      local s = copy(TEST)
      s.Close.Sink.Time = { 0.42, 0.72 }
      s.Close.Soil.Time = { 0.05, 1.2 }
      assert.are.same({}, tangle:Check(s, HARANIR))
      theme(s)
      local run = tangle:Begin(bodyOn("RIGHT", 2400, 458, 1), "Close")
      for _, g in ipairs(run.groups) do
        assert.is_true(g.v <= 0.85 * tangle.TRAVEL_SPEED + 1e-6, "steady at " .. g.v)
        local x = fastest(function(t) local q = run:sheetAt(g.top, t) return q[1].x, q[1].y end, g.grab,
          g.top.pathEnd, 0.0005)
        assert.is_true(x <= tangle.TRAVEL_SPEED + 1, "a corner at " .. x)
      end
      run:Release()
    end)

    it("hauls each column down as one, so its cells never close up on each other as they go", function()
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 }, { 600, 400, 1 }, { 2000, 458, 1 } }) do
        local run = tangle:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Close")
        for _, g in ipairs(run.groups) do
          for when = g.grab, TEST.Close.Sink.Time[2], 0.005 do
            local sunk
            for _, c in ipairs(g.cells) do
              if when < c.pathEnd then
                local q = run:sheetAt(c, when)
                local d = c.my - (q[1].y + q[2].y) / 2
                if sunk then assert.is_true(near(d, sunk, 1e-6), size[2] .. " closing up at " .. when) end
                sunk = d
              end
            end
          end
        end
        run:Release()
      end
    end)

    it("never piles the sinking cells up: their summed strength times size squared never rises once they sink, no "
      .. "point over the soil under more than two at once", function()
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 }, { 600, 400, 1 } }) do
        local run = tangle:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Close")
        local was
        for when = TEST.Close.Sink.Time[1], run.clear, 0.01 do
          local sum = 0
          for _, c in ipairs(run.sheet.cells) do
            local _, a, sc = run:sheetAt(c, when)
            sum = sum + a * sc * sc
          end
          if was then assert.is_true(sum <= was + 1e-9, "rose at " .. when) end
          was = sum
          run:Draw(when)
          for k = 0, 12 do
            local x = 1000 + size[2] * (k + 0.5) / 13
            for j = 0, 12 do
              local y = 900 - size[1] - 20 + (size[1] + 20) * (j + 0.5) / 13
              -- (above the soil's top line: under it the soil swallows them)
              local n = 0
              for _, c in ipairs(run.sheet.cells) do
                if y > run.line and c.texture:IsShown() and alpha(c.texture) > 0.05 and covers(c.texture, x, y) then
                  n = n + 1
                end
              end
              assert.is_true(n <= 2, string.format("%d at %.0f, %.0f at %.2f", n, x, y, when))
            end
          end
        end
        run:Release()
      end
    end)

    it("keeps the soil whole while anything goes under it: from the sink's start to its last cell's way's end "
      .. "(review 2)", function()
      for _, size in ipairs({ { 600, 400, 1 }, { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        local run = tangle:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Close")
        local last = 0
        for _, c in ipairs(run.sheet.cells) do last = math.max(last, c.fadeOut[2]) end
        for when = SHIPPED.Close.Sink.Time[1], last, 0.01 do
          assert.is_true(near(select(3, run:soilAt(when)), 1, 1e-9), size[2] .. " the soil fading at " .. when)
        end
        run:Release()
      end
    end)

    it("keeps every hauling root's foot under the soil, faded from nothing at its base by the slots, never cut at a "
      .. "line, its outer roots inside the soil's solid part (review 1)", function()
      shipped()
      local SH = UIParent:GetHeight()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, cs in ipairs({ { 600, 500, 210, 151.2, 0.7 }, { 600, 500, 300, 216, 0.7 }, { 1920 - 458, SH, SH, 458, 1 },
          { 600, 800, 600, 400, 1 } }) do
          local run = tangle:Begin({ side = side, BodyRect = function() return cs[1], cs[2], cs[3], cs[4], cs[5] end },
            "Close")
          local what = side .. " " .. cs[4]
          local So = SHIPPED.Close.Soil
          for when = SHIPPED.Close.Roots.Time[1], SHIPPED.Close.Sink.Time[2], 1 / 60 do
            run:Draw(when)
            for _, g in ipairs(run.groups) do
              local seg = g.root.segs[1]
              if seg:IsShown() then
                local c, sa = corners(seg), slotAlphas(seg)
                local own = g.root.color[4]
                local lowest = math.huge
                for k = 1, 4 do lowest = math.min(lowest, c[k][2]) end
                for k = 1, 4 do
                  if c[k][2] <= lowest + 1e-6 then
                    assert.is_true(sa[k] <= 0.02 * own, what .. " its foot cut at " .. when)
                  end
                end
              end
              -- Its foot ROOT_FOOT of its width long (where its way allows), whole above it (review 2.2).
              local S = run:holdShape(g, when)
              assert.is_true(near(S.foot, math.min(tangle.ROOT_FOOT * g.root.Wd, 0.3 * S.Lv), 1e-9), what .. " foot")
              -- The foot as drawn: its first segment that long along the way (its art's span), once grown past it.
              local want = math.min(tangle.ROOT_FOOT * g.root.Wd, 0.3 * S.Lv)
              local seg1 = g.root.segs[1]
              if seg1:IsShown() and select(5, run:rootHold(g, when)) >= want then
                local uv = { seg1:GetTexCoord() }
                local lo, hi = math.huge, -math.huge
                for k = 1, 4 do lo, hi = math.min(lo, uv[2 * k - 1]), math.max(hi, uv[2 * k - 1]) end
                assert.is_true(near((hi - lo) * g.root.rep, want, 1e-6), what .. " the drawn foot "
                  .. (hi - lo) * g.root.rep .. " for " .. want)
              end
              -- Its foot inside the soil's solid part once the soil is in.
              if when >= So.Time[1] + tangle.SOIL_IN and run.soil.rect then
                local x = g.root.x
                assert.is_true(run:soilShare(x, g.root.base.y + 1e-3) > 0.99, what .. " its foot past the soil at " .. when)
              end
            end
          end
          run:Release()
        end
      end
    end)

    it("keeps the soil solid across a full bag's whole body at the screen's edge, its end there unsoftened, the roots "
      .. "beside their columns (review 2.1)", function()
      shipped()
      local SW, SH = UIParent:GetWidth(), UIParent:GetHeight()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, left in ipairs({ SW - 458, 0 }) do
          local run = tangle:Begin({ side = side, BodyRect = function() return left, SH, SH, 458, 1 end }, "Close")
          local So = SHIPPED.Close.Soil
          local when = So.Time[1] + 0.4 * (So.Time[2] - So.Time[1])
          run:Draw(when)
          local y = run.soil.rect.b + 0.5 * (tangle.SOIL_FOOT + tangle.SOIL_HIGH - tangle.SOIL_TOP) * run.soil.H
          for k = 0, 40 do
            local x = left + 458 * k / 40
            local ux = run.mirrored and 2 * run.axis - x or x
            assert.is_true(run:soilShare(ux, y) > 0.99, side .. " " .. left .. " soil thin at " .. x)
          end
          -- Each root beside its column, or against the screen's edge at most half its width and its wave into it: never
          -- pulled further in by a soft end there is not.
          for _, g in ipairs(run.groups) do
            local top, R = g.top, g.root
            local l, r = top.mx - top.cw / 2, top.mx + top.cw / 2
            local into = math.max(0, math.min(R.x - l, r - R.x))
            assert.is_true(into <= R.Wd / 2 + R.A + 1e-6, side .. " " .. left .. " root " .. g.index .. " " .. into
              .. " into its column")
          end
          run:Release()
        end
      end
    end)

    it("stands each hauling root on its own group's side, no two crossing (review 2.4)", function()
      shipped()
      local function crosses(a, b, c, d)
        local function o(p, q, r) return (q.x - p.x) * (r.y - p.y) - (q.y - p.y) * (r.x - p.x) end
        local d1, d2, d3, d4 = o(a, b, c), o(a, b, d), o(c, d, a), o(c, d, b)
        return ((d1 > 1e-9 and d2 < -1e-9) or (d1 < -1e-9 and d2 > 1e-9))
          and ((d3 > 1e-9 and d4 < -1e-9) or (d3 < -1e-9 and d4 > 1e-9))
      end
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 }, { 300, 216, 0.7 }, { 600, 400, 1 }, { 900, 900, 1 } }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          local run = tangle:Begin(bodyOn(side, size[1], size[2], size[3]), "Close")
          -- The left half's roots on their columns' left, the right half's on their right, where the room allows.
          for _, g in ipairs(run.groups) do
            local R, top = g.root, g.top
            local edge = R.Wd + R.A + tangle.SOIL_END * (run.soil and run.soil.H or 0) + 1
            if R.x > run.xl + edge and R.x < run.xr - edge then
              if g.index <= math.ceil(#run.groups / 2) then
                assert.is_true(R.x < top.mx, size[2] .. " " .. side .. " root " .. g.index .. " on the right")
              else
                assert.is_true(R.x > top.mx, size[2] .. " " .. side .. " root " .. g.index .. " on the left")
              end
            end
          end
          for when = SHIPPED.Close.Roots.Time[1] + 0.05, SHIPPED.Close.Sink.Time[2], 0.05 do
            local paths = {}
            for n, g in ipairs(run.groups) do paths[n] = run:holdPath(g, when) end
            for i = 1, #paths do
              for j = i + 1, #paths do
                for a = 2, #paths[i] do
                  for b = 2, #paths[j] do
                    assert.is_false(crosses(paths[i][a - 1], paths[i][a], paths[j][b - 1], paths[j][b]),
                      string.format("%s %s roots %d and %d cross at %.2f", size[2], side, i, j, when))
                  end
                end
              end
            end
          end
          run:Release()
        end
      end
    end)

    it("keeps each hauling root its size on the screen, against its edge as in its middle (review 5)", function()
      shipped()
      local function areas(left)
        local run = tangle:Begin({ side = "RIGHT", BodyRect = function() return left, 500, 300, 216, 0.7 end }, "Close")
        local out = {}
        for n, g in ipairs(run.groups) do
          run:Draw(g.grab)
          local a = 0
          for _, seg in ipairs(g.root.segs) do if seg:IsShown() then a = a + filled(seg) end end
          out[n] = a
        end
        run:Release()
        return out
      end
      local free, edge = areas(600), areas(UIParent:GetWidth() - 216)
      assert.is_true(#free >= 4)
      for n = 1, #free do
        assert.is_true(edge[n] >= 0.8 * free[n], "root " .. n .. " " .. edge[n] .. " of " .. free[n])
      end
    end)

    it("heaves a band of loam up along the bottom over what sinks, soft at every edge, settling and fading by its end",
      function()
      local So = TEST.Close.Soil
      local run = tangle:Begin(panelOn(), "Close")
      local lo, hi, a0 = run:soilAt(So.Time[1])
      assert.are.equal(0, a0)
      local _, hi1, a1 = run:soilAt(So.Time[1] + 0.4 * (So.Time[2] - So.Time[1]))
      assert.is_true(a1 > 0.99 and hi1 > hi and hi1 > 300 and lo < 300)
      assert.are.equal(0, select(3, run:soilAt(So.Time[2])))
      local sub = select(2, run.soil.body:GetDrawLayer())
      for _, c in ipairs(run.sheet.cells) do
        assert.is_true(select(2, c.texture:GetDrawLayer()) < sub and select(2, c.rot:GetDrawLayer()) < sub)
      end
      run:Draw(So.Time[1] + 0.4 * (So.Time[2] - So.Time[1]))
      -- Soft at every edge: nothing at its outline, more inward.
      local function at(x, y)
        local best = 0
        for _, t in ipairs(run.soil.pieces) do
          if t:IsShown() then best = math.max(best, strengthAt(t, x, y)) end
        end
        return best
      end
      local B = run.soil.rect
      local own = run.soil.color[4]
      -- Its own width, near the body's, and a mounded, uneven top.
      -- Its own width: SOIL_PAD of its Height past the body's sides, or past the hauling roots (their wave and width) and
      -- its soft end, inside the room.
      local H = run.soil.H
      local l, r = L - tangle.SOIL_PAD * H, L + 400 + tangle.SOIL_PAD * H
      for _, g in ipairs(run.groups) do
        l = math.min(l, g.root.x - g.root.A - g.root.Wd - tangle.SOIL_END * H)
        r = math.max(r, g.root.x + g.root.A + g.root.Wd + tangle.SOIL_END * H)
      end
      assert.is_true(near(B.l, math.max(run.xl, l), 1e-6) and near(B.r, math.min(run.xr, r), 1e-6), "its width")
      assert.is_true(B.l >= L - 2 * H and B.r <= L + 400 + 2 * H, "a sensible width")
      -- Without roots, just a little past the body's sides.
      local bare = copy(TEST)
      bare.Close.Roots = nil
      theme(bare)
      local other = tangle:Begin(panelOn(), "Close")
      other:Draw(So.Time[1] + 0.4 * (So.Time[2] - So.Time[1]))
      assert.is_true(other.soil.rect.l >= L - 0.5 * other.soil.H and other.soil.rect.r <= L + 400 + 0.5 * other.soil.H,
        "just past the body")
      other:Release()
      theme(copy(TEST))
      local tops = {}
      for k = 0, 20 do table.insert(tops, run:soilTopAt(B.l + (B.r - B.l) * k / 20)) end
      table.sort(tops)
      assert.is_true(tops[#tops] - tops[1] > 0.1 * run.soil.H, "uneven top")
      local mx = (B.l + B.r) / 2
      for _, p in ipairs({ { B.l + 0.01, (B.b + B.t) / 2 }, { B.r - 0.01, (B.b + B.t) / 2 },
        { mx, run:soilTopAt(mx) - 0.01 }, { mx, B.b + 0.01 }, { B.l + 0.5, run:soilTopAt(B.l + 0.5) - 0.5 },
        { B.r - 0.5, B.b + 0.5 } }) do
        assert.is_true(at(p[1], p[2]) / own <= 0.03, "hard at " .. p[1] .. ", " .. p[2])
      end
      assert.is_true(at((B.l + B.r) / 2, (B.b + B.t) / 2) / own > 0.9, "solid inside")
      run:Release()
    end)

    it("tumbles crumbs and dead leaves down from the sinking cells into the soil, fading evenly by time", function()
      local Li = TEST.Close.Litter
      local run = tangle:Begin(panelOn(), "Close")
      assert.are.equal(Li.Count, #run.litter)
      for _, l in ipairs(run.litter) do
        -- Gone by FADE_TIME after the sink's end, or 2 FADE_TIME after it is born, while the soil is whole (review 2.3).
        assert.is_true(l.stop <= math.max(TEST.Close.Sink.Time[2] + tangle.FADE_TIME, l.born + 2 * tangle.FADE_TIME)
          + 1e-9, "outliving the sink " .. l.stop)
        assert.is_true(l.stop - l.born >= 2 * tangle.FADE_TIME - 1e-9)
        assert.is_true(near(l.born, math.max(l.cell.swallow, l.cell.group.grab), 1e-9), "as its cell goes under")
        assert.is_true(math.abs(l.y0 - run.line) <= 0.3 * l.cell.ch + 1e-6 or l.y0 < run.line, "at the line")
        assert.is_true(l.born >= TEST.Close.Sink.Time[1] - 1e-9)
        local x0, y0, _, _, a0 = run:litterAt(l, l.born)
        local _, y1, _, _, a1 = run:litterAt(l, (l.born + l.stop) / 2)
        local _, y2, _, _, a2 = run:litterAt(l, l.stop)
        assert.is_true(a0 == 0 and a1 > 0 and a2 == 0)
        assert.is_true(y1 < y0 and y2 < y1, "falling")
        assert.is_true(y2 >= run.yb - 1e-6 and x0 == x0)
      end
      run:Release()
    end)

    it("dims the last spores and drifts them down, going out one by one", function()
      local Sp = TEST.Close.Spores
      local run = tangle:Begin(panelOn(), "Close")
      assert.are.equal(Sp.Count, #run.spores)
      local stops = {}
      for _, m in ipairs(run.spores) do
        local _, y0 = run:moteAt(m, m.born)
        local _, y1, _, a1 = run:moteAt(m, (m.born + m.stop) / 2)
        assert.is_true(y1 < y0 and a1 > 0)
        assert.is_true(stops[string.format("%.4f", m.stop)] == nil, "one by one")
        stops[string.format("%.4f", m.stop)] = true
      end
      run:Release()
    end)

    it("draws every part at the panel's strength as it began", function()
      local full = tangle:Begin(panelOn(), "Close")
      seeded()
      local half = tangle:Begin(panelOn("RIGHT", 1, 0.5), "Close")
      for _, when in ipairs({ 0.2, 0.5, 0.8 }) do
        full:Draw(when)
        half:Draw(when)
        for n, t in ipairs(full.taken) do
          local u = half.taken[n]
          assert.are.equal(t:IsShown(), u:IsShown())
          if t:IsShown() then assert.is_true(near(alpha(u), alpha(t) * 0.5, 1e-9)) end
        end
      end
      full:Release()
      half:Release()
    end)

    it("draws the mirror image on a panel on the left of the screen", function()
      local a = tangle:Begin(panelOn("RIGHT"), "Close")
      seeded()
      local b = tangle:Begin(panelOn("LEFT"), "Close")
      for _, when in ipairs({ 0.1, 0.4, 0.6, 0.9 }) do
        a:Draw(when)
        b:Draw(when)
        assert.are.same(shapes(a), shapes(b, true, L + 200))
      end
      a:Release()
      b:Release()
    end)
  end)

  describe("on the screen", function()
    local SW, SH = 1920, 1200
    local function full(side)
      local left = side == "LEFT" and 0 or SW - 458
      return { side = side, BodyRect = function() return left, SH, SH, 458, 1 end }
    end

    it("draws nothing off the screen: a full bag on either side, both phases, and small bags against each screen "
      .. "edge, both sides", function()
      shipped()
      local panels = { full("RIGHT"), full("LEFT") }
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, at in ipairs({ { 0, SH }, { SW - 151.2, SH }, { 0, 210 }, { SW - 151.2, 210 }, { 600, 210 } }) do
          table.insert(panels, { side = side, BodyRect = function() return at[1], at[2], 210, 151.2, 0.7 end })
        end
      end
      for n, panel in ipairs(panels) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = tangle:Begin(panel, phase)
          for when = 0, run.clear, 0.01 do
            run:Draw(when)
            for _, t in ipairs(run.taken) do
              if t:IsShown() then within(t, 0, SW, 0, SH, n .. " " .. phase .. " " .. when) end
            end
          end
          run:Release()
        end
      end
    end)

    it("weaves the window by Reveal's start for every body, scale and screen, never shifting Reveal or Away, every "
      .. "corner within TRAVEL_SPEED (Soar review A1)", function()
      local s = shipped()
      local R, A = s.Open.Reveal, s.Open.Away
      local cases = {}
      for _, height in ipairs({ 1200, 1440, 2160, 4320 }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          local left = side == "LEFT" and 0 or height * 16 / 9 - 458
          table.insert(cases, { height, side, left, height, 458, 1 })
        end
      end
      for _, scale in ipairs({ 0.5, 0.7, 1 }) do
        for _, height in ipairs({ 1440, 2160 }) do
          local h = 0.9 * height
          table.insert(cases, { height, "RIGHT", 100, h, 0.4 * h, scale })
        end
      end
      local ok, err = pcall(function()
        for _, c in ipairs(cases) do
          local height, side, left, h, w, scale = c[1], c[2], c[3], c[4], c[5], c[6]
          UIParent:SetSize(height * 16 / 9, height)
          local what = string.format("%d %s %.0f x %.0f at %.1f", height, side, w, h, scale)
          for _, phase in ipairs({ "Open", "Close" }) do
            local run = tangle:Begin({ side = side, BodyRect = function() return left, height, h, w, scale end }, phase)
            if phase == "Open" then
              assert.are.equal(R[2], tangle:OpenTime(), what)
              assert.are.same({ A[1], A[2] }, run.away, what)
              for _, when in ipairs({ R[1], (R[1] + R[2]) / 2, R[2] }) do
                assert.is_true(near(run:Draw(when), smoothstep(R[1], R[2], when), 1e-9), what .. " Reveal as given")
              end
              for _, cell in ipairs(run.cells) do
                assert.is_true(cell.stop <= R[1] + 1e-9, what)
              end
              corneredSpeed(run, 0, run.clear, 0.001, scale, what)
            else
              corneredSpeed(run, 0, run.clear, 0.001, scale, what)
            end
            run:Release()
          end
        end
      end)
      UIParent:SetSize(1920, 1200)
      assert.is_true(ok, tostring(err))
    end)

    it("draws the blooms, caps, roots and cells clearly on a small bag too", function()
      shipped()
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        local run = tangle:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Open")
        assert.is_true(#run.blooms >= 1, size[2] .. " blooms")
        local _, _, half = run:bloomAt(run.blooms[1], run.blooms[1].open + 0.3)
        assert.is_true(2 * half >= 28, size[2] .. " bloom " .. 2 * half)
        assert.is_true(run:rootWidth(1, 0) >= 15, size[2] .. " root")
        assert.is_true(#run.vines >= 2 and #run.crossings >= 1)
        run:Release()
        run = tangle:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Close")
        assert.is_true(#run.sheet.cells >= 6, size[2] .. " cells")
        -- The soil a band along the bottom, never half of a small bag.
        assert.is_true(run.soil.H <= 0.14 * size[1] + 1e-9 and run.line - (900 - size[1]) <= 0.25 * size[1], size[2]
          .. " soil " .. run.soil.H)
        run:Release()
      end
    end)
  end)

  describe("the shipped numbers", function()
    it("Check clean, drawing the weave and the sheet at the body art's file size, as the fill tiles it (Tauren "
      .. "review 1)", function()
      local s = shipped()
      assert.are.same({}, tangle:Check(s, HARANIR))
      assert.are.equal(256, s.Open.Weave.Tile)
      assert.are.equal(256, s.Close.Sheet.Tile)
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = tangle:Begin(panelOn(side), "Open")
        run:Draw(s.Open.Reveal[1])
        for _, piece in ipairs(run.pieces) do
          local c, uv = corners(piece.texture), { piece.texture:GetTexCoord() }
          for k = 1, 4 do
            local fromLeft = c[k][1] - L -- (the fill tiles from the left on both sides)
            assert.is_true(near(uv[2 * k - 1], fromLeft / 256, 1e-6) and near(uv[2 * k], (T - c[k][2]) / 256, 1e-6))
          end
        end
        run:Release()
      end
    end)

    it("fade every part over several frames at 60 and 30 a second, both sizes and sides, each part on its own, "
      .. "nothing exempt, sizes too, the panel's own alpha too (Tauren third and fourth reviews, Troll review 2)",
      function()
      shipped()
      local report = {}
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, phase in ipairs({ "Open", "Close" }) do
            for _, fps in ipairs({ 60, 30 }) do
              local worst = 0
              for offset = 0, 0.9, 0.1 do
                local run = tangle:Begin(bodyOn(side, size[1], size[2], size[3]), phase)
                local own = run:owns()
                local was, panelWas = {}, nil
                local sizes = {}
                for when = offset / fps, run.clear + 1 / fps, 1 / fps do
                  local panelNow = run:Draw(when)
                  if panelWas ~= nil then
                    worst = math.max(worst, math.abs(panelNow - panelWas))
                    assert.is_true(math.abs(panelNow - panelWas) <= 0.35 + 1e-9, string.format("%s %s %s %d fps the "
                      .. "panel at %.4f", size[2], side, phase, fps, when))
                  end
                  panelWas = panelNow
                  for _, t in ipairs(run.taken) do
                    local a = across(t)
                    local before = was[t] or {}
                    for i = 1, 11 do
                      a[i] = t:IsShown() and a[i] / math.max(own[t] or 1, 1e-9) or 0
                      local d = math.abs(a[i] - (before[i] or 0))
                      worst = math.max(worst, d)
                      if d > 0.35 + 1e-9 then
                        error(string.format("%s %s %s %d fps %s at %.4f, point %d: %.3f to %.3f", size[2], side, phase,
                          fps, tostring(t:GetTexture()), when, i - 1, before[i] or 0, a[i]))
                      end
                    end
                    was[t] = a
                  end
                  for name, v in pairs(run:sizes(when)) do
                    local w = sizes[name]
                    if w then
                      assert.is_true(math.abs(v[1] - w) <= 0.35 * v[2] + 1e-9, string.format("%s %s %s %d fps %s "
                        .. "size %.3f to %.3f of %.3f at %.4f", size[2], side, phase, fps, name, w, v[1], v[2], when))
                    end
                    sizes[name] = v[1]
                  end
                end
                run:Release()
              end
              table.insert(report, string.format("%s %s %s %d: %.3f", size[2], side, phase, fps, worst))
            end
          end
        end
      end
      print("largest strength steps a frame: " .. table.concat(report, "; "))
    end)

    it("report a size for every part that grows", function()
      shipped()
      local run = tangle:Begin(bodyOn("RIGHT", 1000, 458), "Open")
      local names = run:sizes(0.5)
      for _, want in ipairs({ "root1", "root2", "vine1", "piece1", "cap1", "halo", "bloom1", "glow" }) do
        local found = names[want] ~= nil
        if want == "halo" then
          for k in pairs(names) do found = found or k:find("^halo") ~= nil end
        end
        assert.is_true(found, want)
      end
      run:Release()
      run = tangle:Begin(bodyOn("RIGHT", 1000, 458), "Close")
      names = run:sizes(0.6)
      for _, want in ipairs({ "cell1", "hold1", "thread1", "soil" }) do
        assert.is_true(names[want] ~= nil, want)
      end
      run:Release()
    end)

    it("stay inside a small bag and a full one grown by Margin, every quad the right way round, both sides, both "
      .. "phases; Margin 0 too", function()
      for _, margin in ipairs({ false, 0 }) do
        local s = copy(SHIPPED)
        if margin then s.Open.Margin, s.Close.Margin = margin, margin end
        theme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 } }) do
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            for _, phase in ipairs({ "Open", "Close" }) do
              local run = tangle:Begin(bodyOn(side, size[1], size[2], size[3]), phase)
              local m = s[phase].Margin * size[3]
              local what = string.format("%s %s %s m %s", size[2], side, phase, tostring(margin))
              for when = 0, run.clear, 0.01 do
                run:Draw(when)
                inside(run, size[1], size[2], m, what .. " " .. when)
              end
              run:Release()
            end
          end
        end
      end
    end)

    it("keep every corner within TRAVEL_SPEED, across and down together: small, full and huge", function()
      shipped()
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 }, { 3000, 2000, 1 }, { 500, 1400, 1 },
        { 1400, 300, 1 } }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = tangle:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), phase)
          corneredSpeed(run, 0, run.clear, 0.0005, size[3], phase .. " " .. size[2] .. " x " .. size[1])
          run:Release()
        end
      end
    end)

    it("keep under the cost ceiling: the open under 100, the close under 164 on a full bag; Begin quick", function()
      shipped()
      local most = { Open = 0, Close = 0 }
      for seed = 1, 4 do
        for _, phase in ipairs({ "Open", "Close" }) do
          seeded(seed * 104729)
          local run = tangle:Begin(bodyOn("RIGHT", 1000, 458), phase)
          for when = 0, run.clear, 0.002 do
            run:Draw(when)
            local n = 0
            for _, t in ipairs(run.taken) do
              if t:IsShown() then n = n + 1 end
            end
            most[phase] = math.max(most[phase], n)
          end
          run:Release()
        end
      end
      print(string.format("most at once on 458 x 1000: open %d textures, close %d", most.Open, most.Close))
      assert.is_true(most.Open < 100 and most.Close < 164, most.Open .. " " .. most.Close)
      local times = {}
      for _, phase in ipairs({ "Open", "Close" }) do
        tangle:Init()
        local clock = os.clock()
        for _ = 1, 20 do
          local run = tangle:Begin(bodyOn("RIGHT", 1000, 458), phase)
          run:Release()
        end
        times[phase] = (os.clock() - clock) / 20 * 1000
      end
      print(string.format("Begin on 458 x 1000: open %.2f ms, close %.2f ms", times.Open, times.Close))
      assert.is_true(times.Open < 3 and times.Close < 3)
    end)

    it("take odd numbers Check takes without error, inside the body grown by Margin, a body of nothing too (Undead "
      .. "review)", function()
      local cases = {
        function(s)
          s.Open.Blooms, s.Open.Caps, s.Open.Spores, s.Open.Glow = nil, nil, nil, nil
          s.Close.Threads, s.Close.Roots, s.Close.Litter, s.Close.Spores, s.Close.Soil = nil, nil, nil, nil, nil
        end,
        function(s)
          s.Open.Blooms.Count, s.Open.Caps.Count, s.Open.Spores.Count, s.Open.Roots.Crumbs = 0, 0, 0, 0
          s.Close.Threads.Count, s.Close.Litter.Count, s.Close.Spores.Count = 0, 0, 0
          s.Open.Roots.Sway, s.Open.Vines.Count = 0, 2
          s.Open.Weave.Tile, s.Close.Sheet.Tile = nil, nil
        end,
        function(s)
          s.Open.Margin, s.Close.Margin = 0, 0
        end,
        function(s)
          s.Open.Roots.Width, s.Open.Vines.Width, s.Open.Blooms.Size, s.Open.Caps.Size = 300, 200, 600, 400
          s.Close.Roots.Width, s.Close.Threads.Width, s.Close.Soil.Height = 300, 200, 900
          s.Open.Blooms.FrameRate, s.Open.Roots.Sway, s.Close.Sink.Shrink = 60, 0.5, 0
          s.Close.Litter.Size = { 200, 400 }
        end,
        function(s)
          s.Close.Sheet.Cell, s.Close.Roots.Count = 4, 1
          s.Open.Vines.Count = tangle.MAX_VINES
        end,
      }
      for n, change in ipairs(cases) do
        local s = copy(SHIPPED)
        change(s)
        assert.are.same({}, tangle:Check(s, HARANIR), n)
        theme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 30, 20, 1 }, { 0, 400, 1 }, { 600, 0, 1 }, { 0, 0, 1 } }) do
          local h, w, sc = size[1], size[2], size[3]
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            for _, phase in ipairs({ "Open", "Close" }) do
              local run = tangle:Begin(bodyOn(side, h, w, sc), phase)
              local margin = (s[phase].Margin or 0) * sc
              for when = 0, run.clear, 0.02 do
                run:Draw(when)
                inside(run, h, w, margin, n .. " " .. w .. "x" .. h .. " " .. side .. " " .. phase .. " " .. when)
              end
              run:Release()
            end
          end
        end
      end
    end)

    it("finishes a lattice on a body so small its area is nothing, with a Cell smaller still, all finite", function()
      local s = copy(SHIPPED)
      s.Close.Sheet.Cell = 1e-300
      theme(s)
      local n = 0
      debug.sethook(function()
        n = n + 1
        if n > 2000 then
          debug.sethook()
          error("hung")
        end
      end, "", 100000)
      local ok, err = pcall(function()
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = tangle:Begin(bodyOn("RIGHT", 1e-162, 1e-162, 1), phase)
          for when = 0, run.clear, 0.05 do
            run:Draw(when)
            for _, t in ipairs(run.taken) do
              if t:IsShown() then
                assert.is_true(finiteQuad(t), phase .. " not finite")
              end
            end
          end
          run:Release()
        end
      end)
      debug.sethook()
      assert.is_true(ok, tostring(err))
    end)
  end)

  describe("the soft surfaces", function()
    -- Each soft piece's strength at its drawn corners, from where the corner lies (rect, soft widths), against the
    -- strength the client draws there from its slots.
    it("lights the soil's soft edges by the vertex slots on both sides, so every gradient fades toward the edge on "
      .. "the screen (Mag'har review 1 and 2)", function()
      shipped()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
          local run = tangle:Begin(bodyOn(side, size[1], size[2], size[3]), "Close")
          local So = SHIPPED.Close.Soil
          run:Draw(So.Time[1] + 0.5 * (So.Time[2] - So.Time[1]))
          local _, _, a = run:soilAt(So.Time[1] + 0.5 * (So.Time[2] - So.Time[1]))
          local own = run.soil.color[4] * a
          for _, t in ipairs(run.soil.pieces) do
            if t:IsShown() then
              local c, sa = corners(t), slotAlphas(t)
              for k = 1, 4 do
                local x = run.mirrored and 2 * run.axis - c[k][1] or c[k][1]
                local want = run:soilShare(x, c[k][2]) * own
                assert.is_true(near(sa[k], want, 1e-6), string.format("%s %s slot %d at %.1f, %.1f: %.3f for %.3f",
                  side, size[2], k, c[k][1], c[k][2], sa[k], want))
              end
            end
          end
          run:Release()
        end
      end
    end)

    it("darkens a point of the sheet gently as the rot's front passes it, however short the rot (review 3 and 4)",
      function()
      local s = copy(SHIPPED)
      s.Close.Rot.Time = { 0, 0.3 }
      assert.are.same({}, tangle:Check(s, HARANIR))
      theme(s)
      for _, fps in ipairs({ 30, 60 }) do
        for _, size in ipairs({ { 600, 400, 1 }, { 210, 151.2, 0.7 } }) do
          local run = tangle:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Close")
          local was = {}
          for when = 0, s.Close.Sink.Time[1], 1 / fps do
            run:Draw(when)
            for _, c in ipairs(run.sheet.cells) do
              for k = 1, 5 do
                local y = c.my - c.ch / 2 + c.ch * (k - 0.5) / 5
                local key = c.i .. ":" .. c.j .. ":" .. k
                local a = c.rot:IsShown() and strengthAt(c.rot, c.mx, y) / c.rotColor[4] or 0
                if was[key] then
                  assert.is_true(math.abs(a - was[key]) <= 0.35 + 1e-9, string.format("%s %d fps at %.3f: %.3f to %.3f",
                    size[2], fps, when, was[key], a))
                end
                was[key] = a
              end
            end
          end
          run:Release()
        end
      end
    end)

    it("passes over a point of the screen gently: the soil and the glow light no point more than 0.35 a frame at 60 "
      .. "and 30 a second, full and small, both sides", function()
      shipped()
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, fps in ipairs({ 60, 30 }) do
            for _, phase in ipairs({ "Open", "Close" }) do
              local run = tangle:Begin(bodyOn(side, size[1], size[2], size[3]), phase)
              local pieces = phase == "Open" and { run.glow.texture } or run.soil.pieces
              local own = phase == "Open" and run.glow.color[4] or run.soil.color[4]
              local pts = {}
              for k = 0, 24 do
                for j = 0, 16 do
                  local x = run.xl + (run.xr - run.xl) * k / 24
                  local y = run.yb + (run.yt - run.yb) * j / 16
                  if phase == "Close" then y = run.yb + math.min(run.yt - run.yb, 160) * j / 16 end
                  table.insert(pts, { run.mirrored and 2 * run.axis - x or x, y })
                end
              end
              local was = {}
              for when = 0, run.clear, 1 / fps do
                run:Draw(when)
                for k, p in ipairs(pts) do
                  local a = 0
                  for _, t in ipairs(pieces) do
                    if t:IsShown() then a = math.max(a, strengthAt(t, p[1], p[2])) end
                  end
                  a = a / own
                  if was[k] then
                    assert.is_true(math.abs(a - was[k]) <= 0.35 + 1e-9, string.format("%s %s %s %d fps at %.3f, "
                      .. "%.0f, %.0f: %.3f to %.3f", phase, size[2], side, fps, when, p[1], p[2], was[k], a))
                  end
                  was[k] = a
                end
              end
              run:Release()
            end
          end
        end
      end
    end)
  end)

  -- The bank: a full bag docked at the screen's left edge, whose fill BetterBags reaches OVERREACH past the body's
  -- left (next/panel.lua SetDocked), and a theme's Fill inset moves it; the client tiles the fill's art from the
  -- fill's own corner (FillRect), so the body's art the run draws must too, or it jumps at the hand-over.
  describe("the bank's fill", function()
    local function texturesOf(list, ...)
      local keys, out = { ... }, {}
      if #keys == 0 then keys = { "texture" } end
      for _, c in ipairs(list) do
        for _, k in ipairs(keys) do table.insert(out, c[k]) end
      end
      return out
    end

    -- fromFill checks every shown piece carrying the known pieces' art (all of them, found by their file in what the
    -- run took) against the fill's tiling: u from the fill's left on the screen, v from its top, every tile.
    local function fromFill(run, known, fl, ft, tile, what)
      assert.is_true(#known > 0, what)
      local arts = {}
      for _, t in ipairs(known) do arts[t:GetTexture()] = true end
      local n = 0
      for _, t in ipairs(run.taken) do
        if t:IsShown() and arts[t:GetTexture()] then
          n = n + 1
          local cc, uv = corners(t), { t:GetTexCoord() }
          for k = 1, 4 do
            assert.is_true(near(uv[2 * k - 1], (cc[k][1] - fl) / tile, 1e-6), what .. " u")
            assert.is_true(near(uv[2 * k], (ft - cc[k][2]) / tile, 1e-6), what .. " v")
          end
        end
      end
      assert.is_true(n >= #known, what)
    end

    it("tiles the body's art from where the panel's own fill starts (its FillRect: past a docked body's edge), both "
      .. "sides, both phases", function()
      for _, side in ipairs({ "LEFT", "RIGHT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local panel = panelOn(side)
          -- The fill's corner off the body's on both sides: past its left on the LEFT, inset on the RIGHT, below its top.
          local fl, ft = side == "LEFT" and L - 37 or L + 3, T - 5
          panel.FillRect = function() return fl, ft, 400 + 40, 600 end
          local run = tangle:Begin(panel, phase)
          run:Draw(phase == "Open" and TEST.Open.Weave.Time[2] or TEST.Close.Sheet.In[2])
          fromFill(run, phase == "Open" and texturesOf(run.pieces) or texturesOf(run.sheet.cells), fl, ft, 200, side .. " " .. phase)
          run:Release()
        end
      end
    end)

    it("keeps the body's own corner without a FillRect, or with one that has no rect yet", function()
      for _, side in ipairs({ "LEFT", "RIGHT" }) do
        local panel = panelOn(side)
        panel.FillRect = function() return nil end
        local run = tangle:Begin(panel, "Open")
        run:Draw(TEST.Open.Weave.Time[2])
        fromFill(run, texturesOf(run.pieces), L, T, 200, side .. " nil")
        run:Release()
      end
    end)
  end)

  describe("runs", function()
    it("lingers on the layer's driver until its last part has gone, then stops it", function()
      local run = tangle:Begin(panelOn(), "Close")
      run:Linger(0.3)
      assert.is_true(tangle.living[run] == true)
      for _ = 1, math.ceil((run.clear - 0.3) / 0.01) + 2 do step(0.01) end
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)

    it("gives every texture back to the pool on Release, once", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = tangle:Begin(panelOn(), phase)
        local n = #run.taken
        local before = #tangle.pool
        run:Draw(0.7)
        run:Release()
        assert.are.equal(before + n, #tangle.pool)
        run:Release()
        assert.are.equal(before + n, #tangle.pool)
      end
    end)

    it("hands a pooled texture out with no gradient, texture coordinates or corners left from its last run", function()
      for _, first in ipairs({ "Open", "Close" }) do
        local run = tangle:Begin(panelOn(), first)
        run:Draw(0.6)
        run:Release()
        for _, phase in ipairs({ "Open", "Close" }) do
          local nxt = tangle:Begin(panelOn(), phase)
          for _, t in ipairs(nxt.taken) do
            assert.is_nil(t._gradient)
            assert.are.same({ 0, 0, 0, 1, 1, 0, 1, 1 }, { t:GetTexCoord() })
            for k = 1, 4 do
              assert.are.same({ 0, 0 }, { t:GetVertexOffset(k) })
            end
          end
          nxt:Release()
        end
      end
    end)

    it("gives back what it took when its Begin fails part way", function()
      local s = copy(TEST)
      s.Close.Litter.Colors = { "NoSuchColor" }
      theme(s)
      local function out()
        local pooled, n = {}, 0
        for _, t in ipairs(tangle.pool) do pooled[t] = true end
        for _, r in ipairs({ tangle:Layer():GetRegions() }) do
          if not pooled[r] then n = n + 1 end
        end
        return n
      end
      local before = out()
      assert.is_false(pcall(tangle.Begin, tangle, panelOn(), "Close"))
      assert.are.equal(before, out())
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = tangle:Begin(panel, "Close")
      run:Linger(0.3)
      local other = tangle:Begin(panelOn(), "Close")
      other:Linger(0.3)
      tangle:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(tangle.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      tangle.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = tangle:Begin(panelOn(), "Close")
      local good = tangle:Begin(panelOn(), "Close")
      bad:Linger(0.3)
      good:Linger(0.3)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(tangle.living[good] == true)
      tangle.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = tangle:Begin(panelOn(), "Close")
      run:Linger(0.3)
      tangle:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)
end)
