-- caravan_spec.lua -- ns.Caravan (themes/next/Caravan.lua): a Next theme's panel opening as a caravan wagon rolls in and
-- the window unfurls like a tent canopy (the wagon rolling in along the body's bottom from the outer side, its alpacas
-- walking ahead in harness, its wheels turning as far as it rolls, easing to a stop at the body's middle with a bounce on
-- its springs, dust kicked up; two tent poles springing up at the body's sides, cords snapping taut from their caps to
-- the wagon's roof; the rolled canopy rising from the roof up the body and widening, the body's art unrolling below it
-- row by row, billowing then pulling taut, warm at the roll; the lantern glowing; the wagon rolling on and fading); and
-- closing as a sandstorm sweeps it away while a fox tail flicks out of frame (a wall of blowing sand sweeping across
-- from the outer side, the window fluttering as it passes, then tearing loose cell by cell from the outer column inward,
-- each tumbling down-wind and up; sand streaks and grains; a fennec tail flicking up and out at the bottom inner corner)
-- (Panel.Caravan; the Races - Vulpera theme).
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Caravan.lua"))("BetterBags-Themes", ns)
local caravan = ns.Caravan

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

-- The shipped numbers: the Races - Vulpera theme's own Panel.Caravan (themes/next/Vulpera.lua), with its palette,
-- art and fill.
local VULPERA
assert(loadfile(THEMES .. "themes/next/Vulpera.lua"))("BetterBags-Themes",
  { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\", RegisterNextTheme = function(t) VULPERA = t end })
local SHIPPED = VULPERA.Panel.Caravan
local PALETTE, TEXTURES, FILL = VULPERA.Palette, VULPERA.Textures, VULPERA.Panel.Fill

-- The test caravan: the shipped numbers with the body's art tiled every 200 (not 256), so a test of where the art lies
-- sees the tile.
local TEST = copy(SHIPPED)
TEST.Open.Canopy.Tile, TEST.Close.Sheet.Tile = 200, 200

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

local function seen(t)
  return t:IsShown() and alpha(t) or 0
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

local function area(t)
  local c = corners(t)
  local p = { c[1], c[2], c[4], c[3] }
  local a = 0
  for i = 1, 4 do
    local q, r = p[i], p[i % 4 + 1]
    a = a + q[1] * r[2] - r[1] * q[2]
  end
  return math.abs(a) / 2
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

-- Whether a texture's art runs right to left as drawn (its smallest x corner carries the larger u).
local function facesLeft(t)
  local c, uv = corners(t), { t:GetTexCoord() }
  local lo, hi = 1, 1
  for k = 2, 4 do
    if c[k][1] < c[lo][1] then lo = k end
    if c[k][1] > c[hi][1] then hi = k end
  end
  return uv[2 * lo - 1] > uv[2 * hi - 1]
end

local function bounds(t)
  local l, r, b, tp = math.huge, -math.huge, math.huge, -math.huge
  for _, p in ipairs(corners(t)) do
    l, r, b, tp = math.min(l, p[1]), math.max(r, p[1]), math.min(b, p[2]), math.max(tp, p[2])
  end
  return l, r, b, tp
end

describe("ns.Caravan", function()
  local savedRandom

  local function theme(spec, palette)
    UseNextTheme({ Palette = palette or PALETTE, Textures = TEXTURES, Panel = { Fill = FILL, Caravan = spec } })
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
    return caravan:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded(start)
    local seed = start or 11
    caravan.Random = function()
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

  -- No shown quad's middle moving more than most between two draws dt apart, no quad's strength changing by more than
  -- 0.06.
  local function smooth(run, t0, t1, dt, most, what)
    local was = {}
    for when = t0, t1, dt do
      run:Draw(when)
      for _, t in ipairs(run.taken) do
        local w = was[t]
        local a = t:IsShown() and alpha(t) / math.max(run:owns()[t] or 1, 1e-9) or 0
        local tex = tostring(t:GetTexture())
        if t:IsShown() then
          assert.is_true(finiteQuad(t), what .. " " .. tex .. " not finite at " .. when)
          local x, y = middle(t)
          if w and w[3] > 0 then
            local d = math.sqrt((x - w[1]) ^ 2 + (y - w[2]) ^ 2)
            assert.is_true(d <= most, string.format("%s %s at %.4f moved %.2f", what, tex, when, d))
          end
          was[t] = { x, y, a }
        else
          was[t] = { 0, 0, 0 }
        end
        if w then
          assert.is_true(math.abs(a - w[3]) <= 0.06, string.format("%s %s at %.4f strength %.3f to %.3f", what, tex,
            when, w[3], a))
        end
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
  -- of the art (its texture coordinates): a quad turned over (a tumbling cell passing edge on) trades the slots two of
  -- its corners are drawn in (quad), and each is followed to its new slot.
  local function corneredSpeed(run, from, to, dt, scale, what)
    local most = caravan.TRAVEL_SPEED * scale * dt + 1e-6
    local was = {}
    for when = from, to, dt do
      run:Draw(when)
      for _, t in ipairs(run.taken) do
        if t:IsShown() then
          local c, uv = corners(t), { t:GetTexCoord() }
          for k = 1, 4 do c[k].u, c[k].v = uv[2 * k - 1], uv[2 * k] end
          local w = was[t]
          if w then
            -- The same four points of the art in other slots, else (a flipbook's frame changed) slot by slot.
            local map, whole, used = {}, true, {}
            for k = 1, 4 do
              for m = 1, 4 do
                if near(w[m].u, c[k].u, 1e-9) and near(w[m].v, c[k].v, 1e-9) then map[k] = m end
              end
              whole = whole and map[k] ~= nil and not used[map[k]]
              if map[k] then used[map[k]] = true end
            end
            for k = 1, 4 do
              local j = whole and map[k] or k
              local d = math.sqrt((c[k][1] - w[j][1]) ^ 2 + (c[k][2] - w[j][2]) ^ 2)
              assert.is_true(d <= most, string.format("%s %s at %.4f: a corner went %.0f a second", what,
                tostring(t:GetTexture()), when, d / dt))
            end
          end
          -- A quad of no area draws nothing: its slots say nothing of where its corners go next.
          was[t] = area(t) > 1e-6 and c or nil
        else
          was[t] = nil
        end
      end
    end
  end

  before_each(function()
    savedRandom = caravan.Random
    seeded()
    caravan:Init()
    theme(copy(TEST))
  end)

  after_each(function()
    caravan:Init()
    caravan.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Caravan.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Caravan)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive, after those loaded before it", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Caravan.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Caravan }, with.PanelEngines)
    end)

    it("keeps the family's contract", function()
      assert.are.equal(0.95, caravan.BUDGET)
      assert.are.equal(0.03, caravan.MIN_SPAN)
      assert.are.equal(0.12, caravan.FADE_TIME)
      assert.are.equal(0.15, caravan.PANEL_FADE)
      assert.are.equal(5000, caravan.TRAVEL_SPEED)
      for _, name in ipairs({ "Init", "Random", "Spec", "Opens", "Closes", "OpenLock", "OpenTime", "CloseTime",
        "ClearTime", "Layer", "Begin", "ReleasePanel", "Step", "Check" }) do
        assert.are.equal("function", type(caravan[name]), name)
      end
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = caravan:Begin(panelOn(), phase)
        for _, name in ipairs({ "Draw", "Unfold", "Raise", "Linger", "Release" }) do
          assert.are.equal("function", type(run[name]), name)
        end
        assert.are.equal("table", type(run.taken))
        run:Release()
      end
    end)
  end)

  describe("Check", function()
    it("finds nothing wrong with the test caravan, or the shipped numbers", function()
      assert.are.same({}, caravan:Check(copy(TEST), VULPERA))
      assert.are.same({}, caravan:Check(copy(SHIPPED), VULPERA))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(TEST)
      s.Open.Wagon.Colour = "White"
      s.Close.Tail.Ears = 3
      s.Close.Grains = 4
      s.Open.Lamp = "yes"
      local problems = caravan:Check(s, VULPERA)
      assert.is_true(has(problems, "Panel.Caravan.Open.Wagon.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Caravan.Close.Tail.Ears: no such part"))
      assert.is_true(has(problems, "Panel.Caravan.Close.Grains: a table"))
      assert.is_true(has(problems, "Panel.Caravan.Open.Lamp: a table"))
      assert.are.same({ "Panel.Caravan: a table" }, caravan:Check(4))
    end)

    it("needs a Reveal inside the bank's second, a Hide, the panel faded out by it, Away long and after Reveal, the "
      .. "panel's own fades at least PANEL_FADE (Goblin review 2, Troll review 2)", function()
      local s = copy(TEST)
      s.Open.Reveal = { 0.8, 1.0 }
      s.Close.Vanish = { 0.1, 0.4 }
      s.Open.Away = { 0.9, 0.95 }
      local problems = caravan:Check(s, VULPERA)
      assert.is_true(has(problems, "Panel.Caravan.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Caravan.Close.Vanish: ends by Hide"))
      assert.is_true(has(problems, "Panel.Caravan.Open.Away: from no earlier than Reveal's end"))
      assert.is_true(has(problems, "Panel.Caravan.Open.Away: at least 0.12 long"))
      s = copy(TEST)
      s.Open.Reveal, s.Close.Vanish = { 0.72, 0.8 }, { 0.2, 0.3 }
      problems = caravan:Check(s, VULPERA)
      assert.is_true(has(problems, "Panel.Caravan.Open.Reveal: at least 0.15 long"))
      assert.is_true(has(problems, "Panel.Caravan.Close.Vanish: at least 0.15 long"))
      s = copy(TEST)
      s.Close.Hide = nil
      s.Open.Away = nil
      problems = caravan:Check(s, VULPERA)
      assert.is_true(has(problems, "Panel.Caravan.Close.Hide: more than nothing"))
      assert.is_true(has(problems, "Panel.Caravan.Open.Away: two numbers from 0, the first earlier"))
    end)

    it("orders the open: the wagon's times in order, the stop before the canopy, the canopy done by Reveal's start, "
      .. "the poles up by the canopy's end, the wagon waiting for the canopy", function()
      local s = copy(TEST)
      s.Open.Canopy.Time = { 0.2, 0.8 }
      s.Open.Poles.Time = { 0.3, 0.85 }
      s.Open.Wagon.Time = { 0, 0.26, 0.6, 0.92 }
      local problems = caravan:Check(s, VULPERA)
      assert.is_true(has(problems, "Panel.Caravan.Open.Canopy.Time: from the wagon's stop"))
      assert.is_true(has(problems, "Panel.Caravan.Open.Canopy.Time: done by Reveal's start"))
      assert.is_true(has(problems, "Panel.Caravan.Open.Poles.Time: up by the canopy's end"))
      assert.is_true(has(problems, "Panel.Caravan.Open.Wagon.Time: leaving no earlier than the canopy's end"))
      for _, bad in ipairs({ { 0, 0.3, 0.2, 1 }, { 0, 0.3, 0.7 }, { -0.1, 0.3, 0.7, 0.9 }, { 0, 0.3, 0.7, 0.7 } }) do
        s = copy(TEST)
        s.Open.Wagon.Time = bad
        assert.is_true(has(caravan:Check(s, VULPERA), "Panel.Caravan.Open.Wagon.Time: four numbers from 0, each later"))
      end
    end)

    it("holds every eased growth to PANEL_FADE or more and every fade-out to 2 FADE_TIME", function()
      local s = copy(TEST)
      s.Open.Wagon.Time = { 0.2, 0.26, 0.72, 0.8 }
      s.Open.Poles.Time = { 0.3, 0.4 }
      s.Open.Canopy.Stagger = 0.4
      s.Close.Haze.Time = { 0, 0.1, 0.2 }
      s.Close.Tail.Time = { 0.7, 0.9 }
      local problems = caravan:Check(s, VULPERA)
      assert.is_true(has(problems, "Panel.Caravan.Open.Wagon.Time: the roll in at least 0.15 long"))
      assert.is_true(has(problems, "Panel.Caravan.Open.Wagon.Time: the roll out at least 0.24 long"))
      assert.is_true(has(problems, "Panel.Caravan.Open.Poles.Time: at least 0.15 long"))
      assert.is_true(has(problems, "Panel.Caravan.Open.Canopy.Stagger: leaves the rise at least 0.15"))
      assert.is_true(has(problems, "Panel.Caravan.Close.Haze.Time: each part at least 0.15 long"))
      assert.is_true(has(problems, "Panel.Caravan.Close.Tail.Time: at least 0.24 long"))
    end)

    it("orders the close: the sheet up by Vanish's start over FADE_TIME, no cell torn before Vanish's end, the tail "
      .. "after the haze's peak", function()
      local s = copy(TEST)
      s.Close.Sheet.In = { 0, 0.2 }
      s.Close.Sheet.Strip = { 0.2, 0.7 }
      s.Close.Tail.Time = { 0.3, 1.0 }
      local problems = caravan:Check(s, VULPERA)
      assert.is_true(has(problems, "Panel.Caravan.Close.Sheet.In: up by Vanish's start"))
      assert.is_true(has(problems, "Panel.Caravan.Close.Sheet.Strip: from Vanish's end"))
      assert.is_true(has(problems, "Panel.Caravan.Close.Tail.Time: after the haze's peak"))
      s = copy(TEST)
      s.Close.Sheet.In = { 0, 0.05 }
      problems = caravan:Check(s, VULPERA)
      assert.is_true(has(problems, "Panel.Caravan.Close.Sheet.In: at least 0.12 long"))
      for _, bad in ipairs({ { 0.3, 0.2, 1 }, { 0.05, 0.32 }, { -0.1, 0.32, 1 } }) do
        s = copy(TEST)
        s.Close.Haze.Time = bad
        assert.is_true(has(caravan:Check(s, VULPERA), "Panel.Caravan.Close.Haze.Time: three numbers from 0, each later"))
      end
    end)

    it("needs what a run needs of each part, and art for every part it draws", function()
      local s = copy(TEST)
      s.Open.Wagon.Texture, s.Open.Wagon.Wheel = nil, nil
      s.Open.Team.FrameRate = nil
      s.Open.Poles.Cap = nil
      s.Open.Canopy.Cell = nil
      s.Open.Dust.Life = nil
      s.Open.Lamp.Size = nil
      s.Close.Haze.Time = nil
      s.Close.Sheet.Strip = nil
      s.Close.Streaks.Speed = nil
      s.Close.Grains.Size = nil
      s.Close.Tail.FrameRate = nil
      local problems = caravan:Check(s, VULPERA)
      for _, path in ipairs({ "Open.Wagon.Texture", "Open.Wagon.Wheel", "Open.Team.FrameRate", "Open.Poles.Cap",
        "Open.Canopy.Cell", "Open.Dust.Life", "Open.Lamp.Size", "Close.Haze.Time", "Close.Sheet.Strip",
        "Close.Streaks.Speed", "Close.Grains.Size", "Close.Tail.FrameRate" }) do
        assert.is_true(has(problems, "Panel.Caravan." .. path .. ": "), path)
      end
      s = copy(TEST)
      s.Close.Grains.Textures = nil
      problems = caravan:Check(s, VULPERA)
      assert.is_true(has(problems, "Panel.Caravan.Close.Grains.Textures: a texture or a list of them"))
      s.Close.Grains.Texture = "VulperaGrain"
      assert.are.same({}, caravan:Check(s, VULPERA))
    end)

    it("refuses what the runtime cannot run: counts, shares, points, sizes and speeds out of range", function()
      local s = copy(TEST)
      s.Open.Wagon.Hubs = { { 0.3, 1.2 } }
      s.Open.Wagon.WheelRadius = 0.7
      s.Open.Wagon.Roof = { 2, 0 }
      s.Open.Wagon.Ground = 1.5
      s.Open.Team.Count = 3
      s.Open.Team.Frames = 0
      s.Open.Team.Harness = { 0.5 }
      s.Open.Poles.Width = 0
      s.Open.Canopy.Billow = 0.6
      s.Open.Canopy.Cell = 0
      s.Open.Dust.Size = { 48, 20 }
      s.Close.Haze.Alpha = 1.5
      s.Close.Haze.Speed = -1
      s.Close.Sheet.Tumble = 3
      s.Close.Sheet.Flutter = 0.5
      s.Close.Streaks.Speed = 9000
      s.Close.Streaks.Count = 1.5
      s.Close.Tail.Root = { 0.1 }
      local problems = caravan:Check(s, VULPERA)
      for _, path in ipairs({ "Open.Wagon.Hubs", "Open.Wagon.WheelRadius", "Open.Wagon.Roof", "Open.Wagon.Ground",
        "Open.Team.Count", "Open.Team.Frames", "Open.Team.Harness", "Open.Poles.Width", "Open.Canopy.Billow",
        "Open.Canopy.Cell", "Open.Dust.Size", "Close.Haze.Alpha", "Close.Haze.Speed", "Close.Sheet.Tumble",
        "Close.Sheet.Flutter", "Close.Streaks.Speed", "Close.Streaks.Count", "Close.Tail.Root" }) do
        assert.is_true(has(problems, "Panel.Caravan." .. path .. ": "), path)
      end
      s = copy(TEST)
      s.Open.Wagon.Hubs = { { 0.3, 0.8 } }
      s.Open.Team.Count = 0
      assert.are.same({}, caravan:Check(s, VULPERA))
    end)

    it("names a colour or texture its theme does not have, every one a part names, in lists too (Troll review 3)",
      function()
      local s = copy(TEST)
      s.Open.Wagon.Wheel, s.Open.Canopy.Tint, s.Open.Lamp.Color = "NoWheel", "Nope", "Nope2"
      s.Open.Poles.Cord = "NoCord"
      s.Open.Canopy.Roll = "NoRoll"
      s.Open.Dust.Grain = "NoGrain"
      s.Open.Dust.Colors = { "Sand", "Nope3" }
      s.Close.Grains.Textures = { "VulperaGrain", "NoMote" }
      s.Close.Tail.Color = "Nope5"
      s.Close.Haze.Texture = "NoStorm"
      local problems = caravan:Check(s, VULPERA)
      for _, want in ipairs({ "Open.Wagon.Wheel: no texture named NoWheel", "Open.Canopy.Tint: no color named Nope",
        "Open.Lamp.Color: no color named Nope2", "Open.Poles.Cord: no texture named NoCord",
        "Open.Canopy.Roll: no texture named NoRoll", "Open.Dust.Grain: no texture named NoGrain",
        "Open.Dust.Colors: no color named Nope3", "Close.Grains.Textures: no texture named NoMote",
        "Close.Tail.Color: no color named Nope5", "Close.Haze.Texture: no texture named NoStorm" }) do
        assert.is_true(has(problems, "Panel.Caravan." .. want), want)
      end
      s = copy(TEST)
      s.Open.Lamp.Color, s.Open.Poles.Cap, s.Close.Tail.Texture = { 1, 0, 0, 1 }, "Interface\\t.png", 12345
      assert.are.same({}, caravan:Check(s, VULPERA))
      assert.is_true(has(caravan:Check(copy(SHIPPED), { Palette = {}, Textures = {} }),
        "Panel.Caravan.Open.Wagon.Texture: no texture named VulperaWagon"))
      -- What Check refuses, Begin cannot draw.
      s = copy(TEST)
      s.Close.Grains.Colors = { "Nope" }
      theme(s)
      assert.is_false(pcall(caravan.Begin, caravan, panelOn(), "Close"))
    end)

    it("names a colour or texture as BetterBags resolves it: the theme's own, else what it inherits from Default",
      function()
      local raw = { Palette = {}, Textures = {} }
      local only = { Open = { Reveal = { 0.72, 0.92 }, Away = { 0.92, 1.1 },
        Wagon = { Texture = "Glow", Wheel = "Glow", Color = "White", Size = 100, Time = { 0, 0.3, 0.7, 0.9 } } } }
      local problems = caravan:Check(only, raw)
      assert.is_false(has(problems, "Open.Wagon.Color"))
      assert.is_false(has(problems, "Open.Wagon.Texture"))
      only.Open.Wagon.Color = "NoSuchColour"
      assert.is_true(has(caravan:Check(only, raw), "Panel.Caravan.Open.Wagon.Color: no color named NoSuchColour"))
    end)

    it("caps what a run makes, each part", function()
      local s = copy(TEST)
      s.Open.Dust.Count = caravan.MAX_DUST + 1
      s.Close.Streaks.Count = caravan.MAX_STREAKS + 1
      s.Close.Grains.Count = caravan.MAX_GRAINS + 1
      s.Open.Wagon.Hubs = { { 0.1, 0.8 }, { 0.3, 0.8 }, { 0.5, 0.8 }, { 0.7, 0.8 }, { 0.9, 0.8 } }
      local problems = caravan:Check(s, VULPERA)
      for _, want in ipairs({ "Open.Dust.Count: at most " .. caravan.MAX_DUST,
        "Close.Streaks.Count: at most " .. caravan.MAX_STREAKS, "Close.Grains.Count: at most " .. caravan.MAX_GRAINS,
        "Open.Wagon.Hubs: " }) do
        assert.is_true(has(problems, "Panel.Caravan." .. want), want)
      end
      assert.are.equal(48, caravan.MAX_CANOPY)
      assert.are.equal(40, caravan.MAX_SHEET)
    end)

    it("takes fewer textures than the cost ceiling for any data Check takes, by construction: the open under 100, the "
      .. "close under 164", function()
      assert.is_true(caravan.OPEN_PARTS + caravan.MAX_CANOPY + caravan.MAX_DUST < 100)
      assert.is_true(caravan.CLOSE_PARTS + caravan.MAX_SHEET + caravan.MAX_STREAKS + caravan.MAX_GRAINS < 164)
      local s = copy(SHIPPED)
      s.Open.Dust.Count, s.Close.Streaks.Count, s.Close.Grains.Count = caravan.MAX_DUST, caravan.MAX_STREAKS,
        caravan.MAX_GRAINS
      s.Open.Wagon.Hubs = { { 0.2, 0.8 }, { 0.4, 0.8 }, { 0.6, 0.8 }, { 0.8, 0.8 } }
      s.Open.Canopy.Cell, s.Close.Sheet.Cell = 5, 5
      assert.are.same({}, caravan:Check(s, VULPERA))
      theme(s)
      for _, size in ipairs({ { 800, 900, 0.75 }, { 1000, 458, 1 }, { 210, 151.2, 0.7 }, { 1400, 2000, 1 },
        { 1000, 30, 1 } }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = caravan:Begin(bodyOn("RIGHT", size[1] * size[3], size[2] * size[3], size[3]), phase)
          local cap = phase == "Open" and 100 or 164
          assert.is_true(#run.taken < cap, string.format("%s %s x %s takes %d", phase, size[2], size[1], #run.taken))
          run:Release()
        end
      end
    end)

    it("needs the part each part belongs to", function()
      local s = copy(TEST)
      s.Open.Wagon, s.Close.Haze = nil, nil
      local problems = caravan:Check(s, VULPERA)
      for _, want in ipairs({ "Open.Team: needs Wagon", "Open.Canopy: needs Wagon", "Open.Dust: needs Wagon",
        "Open.Lamp: needs Wagon", "Open.Poles: needs Wagon", "Close.Sheet: needs Haze", "Close.Streaks: needs Haze",
        "Close.Grains: needs Haze", "Close.Tail: needs Haze" }) do
        assert.is_true(has(problems, "Panel.Caravan." .. want), want)
      end
      assert.are.same({}, caravan:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3,
        Vanish = { 0, 0.3 } } }, VULPERA))
      s = copy(TEST)
      s.Open.Team, s.Open.Poles, s.Open.Canopy, s.Open.Dust, s.Open.Lamp = nil, nil, nil, nil, nil
      s.Close.Sheet, s.Close.Streaks, s.Close.Grains, s.Close.Tail = nil, nil, nil, nil
      assert.are.same({}, caravan:Check(s, VULPERA))
    end)

    it("needs every window and life long enough, and numbers that are finite", function()
      local s = copy(TEST)
      s.Close.Streaks.Time = { 0.3, 0.31 }
      s.Close.Sheet.Strip = { 0.3, 0.31 }
      local problems = caravan:Check(s, VULPERA)
      assert.is_true(has(problems, "Panel.Caravan.Close.Streaks.Time: at least 0.03 long"))
      assert.is_true(has(problems, "Panel.Caravan.Close.Sheet.Strip: at least 0.03 long"))
      s = copy(TEST)
      s.Open.Dust.Life = 0.05
      s.Close.Grains.Life = { 0.2, 0.3 }
      problems = caravan:Check(s, VULPERA)
      assert.is_true(has(problems, "Panel.Caravan.Open.Dust.Life: at least 0.24 long"))
      assert.is_true(has(problems, "Panel.Caravan.Close.Grains.Life: at least 0.24 long"))
      s = copy(TEST)
      s.Open.Wagon.Size = math.huge
      s.Close.Sheet.Tumble = 0 / 0
      s.Close.Streaks.Time = { 0.3, math.huge }
      s.Open.Poles.Width = -math.huge
      problems = caravan:Check(s, VULPERA)
      for _, path in ipairs({ "Open.Wagon.Size", "Close.Sheet.Tumble", "Close.Streaks.Time", "Open.Poles.Width" }) do
        assert.is_true(has(problems, "Panel.Caravan." .. path), path)
      end
    end)

    it("lists in its key tables every key the shipped numbers give, and every key design.md names", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      local O, C = SHIPPED.Open, SHIPPED.Close
      each(SHIPPED, caravan.KEYS, "Caravan")
      each(O, caravan.OPEN_KEYS, "Open")
      for _, n in ipairs({ "Wagon", "Team", "Poles", "Canopy", "Dust", "Lamp" }) do
        each(O[n], caravan[n:upper() .. "_KEYS"], n)
      end
      each(C, caravan.CLOSE_KEYS, "Close")
      for _, n in ipairs({ "Haze", "Sheet", "Streaks", "Grains", "Tail" }) do
        each(C[n], caravan[n:upper() .. "_KEYS"], n)
      end
      local named = {
        { caravan.OPEN_KEYS, { "Reveal", "Away", "Margin", "Wagon", "Team", "Poles", "Canopy", "Dust", "Lamp" } },
        { caravan.WAGON_KEYS, { "Texture", "Wheel", "Color", "Size", "Hubs", "WheelRadius", "Roof", "Lamp", "Hitch",
          "Time" } },
        { caravan.TEAM_KEYS, { "Texture", "Color", "Size", "Frames", "FrameRate", "Harness", "Count", "Gap" } },
        { caravan.POLES_KEYS, { "Texture", "Cap", "Cord", "Color", "Width", "Time" } },
        { caravan.CANOPY_KEYS, { "Texture", "Roll", "Tile", "Cell", "Time", "Stagger", "Billow", "Tint" } },
        { caravan.DUST_KEYS, { "Texture", "Grain", "Colors", "Count", "Size", "Life" } },
        { caravan.LAMP_KEYS, { "Texture", "Color", "Size", "Pulse" } },
        { caravan.CLOSE_KEYS, { "Hide", "Vanish", "Margin", "Haze", "Sheet", "Streaks", "Grains", "Tail" } },
        { caravan.HAZE_KEYS, { "Texture", "Color", "Alpha", "Speed", "Time" } },
        { caravan.SHEET_KEYS, { "Texture", "Tile", "Cell", "In", "Strip", "Tumble", "Flutter" } },
        { caravan.STREAKS_KEYS, { "Texture", "Color", "Count", "Length", "Speed", "Time" } },
        { caravan.GRAINS_KEYS, { "Texture", "Textures", "Colors", "Count", "Size", "Life" } },
        { caravan.TAIL_KEYS, { "Texture", "Color", "Size", "Frames", "FrameRate", "Root", "Time" } },
      }
      for _, n in ipairs(named) do
        for _, k in ipairs(n[2]) do assert.is_true(n[1][k] == true, k) end
      end
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(caravan:Spec())
      assert.is_false(caravan:Opens())
      assert.is_false(caravan:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.is_true(caravan:Opens() and caravan:Closes())
      assert.are.equal(0.92, caravan:OpenTime())
      assert.are.equal(0.92, caravan:OpenLock())
      assert.are.equal(0.3, caravan:CloseTime())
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
              local run = caravan:Begin(panel, phase)
              local bound = caravan:ClearTime(phase, panel)
              assert.is_true(run.clear <= bound + 1e-9, string.format("%s %s %s %s x %s: lingers %.3f past %.3f",
                which, phase, seed, size[2], size[1], run.clear, bound))
              assert.is_true(bound <= run.clear + 1.5, string.format("%s %s %s: %.3f for %.3f", which, phase, size[2],
                bound, run.clear))
              if size[1] <= UIParent:GetHeight() and size[2] <= UIParent:GetWidth() then
                assert.is_true(run.clear <= caravan:ClearTime(phase) + 1e-9, which .. " " .. phase .. " no body "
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
      assert.is_true(near(caravan:ClearTime("Open"), 0.5))
      assert.is_true(near(caravan:ClearTime("Close"), 0.3))
      -- The torn cells flying last of all: the bound waits for them.
      s = copy(TEST)
      s.Close.Sheet.Strip = { 0.3, 2 }
      theme(s)
      local run = caravan:Begin(panelOn(), "Close")
      assert.is_true(run.clear > 2, run.clear)
      assert.is_true(run.clear <= caravan:ClearTime("Close", panelOn()) + 1e-9)
      run:Release()
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels and Soar's, taking no mouse", function()
      local layer = caravan:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(59, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = caravan:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(caravan:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("a caravan wagon rolling in and the window unfurling like a tent canopy", function()
    it("shows the panel over its Reveal, none before", function()
      local run = caravan:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.5))
      assert.are.equal(0, run:Unfold(0.72))
      assert.is_true(near(run:Unfold(0.82), smoothstep(0.72, 0.92, 0.82)))
      assert.are.equal(1, run:Unfold(0.92))
      run:Release()
    end)

    it("rolls the wagon in from the outer side, inside the body grown by Margin, fading in by time", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = caravan:Begin(panelOn(side), "Open")
        local W = run.wagon
        local x0 = run:wagonAt(W.arrive)
        -- From the outer side (the body's right, worked out unmirrored), inside the room.
        assert.is_true(x0 > run.cx, side)
        assert.is_true(x0 + W.W / 2 <= run.xr + 1e-6, side)
        local _, _, _, a0 = run:wagonAt(W.arrive)
        assert.are.equal(0, a0)
        local _, _, _, a1 = run:wagonAt(W.arrive + caravan.FADE_TIME / 2)
        assert.is_true(a1 > 0.2 and a1 < 0.8, a1)
        run:Draw(W.arrive + 0.05)
        local q = corners(W.texture)
        for _, p in ipairs(q) do
          assert.is_true(p[1] >= 1000 - 120 - 1e-6 and p[1] <= 1400 + 120 + 1e-6, side)
        end
        -- Where it is drawn on screen: on the right of the body on a panel on the right, the left on one on the left.
        local mx = middle(W.texture)
        if side == "RIGHT" then assert.is_true(mx > 1200) else assert.is_true(mx < 1200) end
        run:Release()
      end
    end)

    it("eases the wagon to a stop at the body's middle, its speed bounded, its wheels on the ground", function()
      local run = caravan:Begin(panelOn(), "Open")
      local W = run.wagon
      assert.is_true(near(run:wagonAt(W.stop), run.cx, 1e-6))
      -- Slowing to a stop: hardly moving just before it.
      local a = run:wagonAt(W.stop - 0.002)
      assert.is_true(math.abs(a - run.cx) < 0.5, a - run.cx)
      for when = W.stop, W.leave, 0.01 do
        assert.is_true(near(run:wagonAt(when), run.cx, 1e-9), "still at " .. when)
      end
      local most = fastest(function(t) return run:wagonAt(t), 0 end, W.arrive, W.gone, 1 / 960)
      assert.is_true(most <= caravan.TRAVEL_SPEED, most)
      -- The wheels' bottoms on the body's bottom.
      run:Draw(W.stop + 0.1)
      for _, wheel in ipairs(W.wheels) do
        local _, _, b = bounds(wheel.texture)
        local hx, hy = middle(wheel.texture)
        assert.is_true(hy - W.r >= 300 - 1e-6 and hy - W.r <= 300 + 0.05 * W.H + 1e-6, hy - W.r)
        assert.is_true(b < hy)
        assert.is_true(hx > 0)
      end
      run:Release()
    end)

    it("bounces on its springs as it stops, smoothly, the body rocking and the wheels still, settled before it leaves",
      function()
      local run = caravan:Begin(panelOn(), "Open")
      local W = run.wagon
      local moved = 0
      local py
      for when = W.stop, W.leave, 1 / 240 do
        local _, dy, ang = run:wagonAt(when)
        moved = math.max(moved, math.abs(dy) + math.abs(ang) * 100)
        if py then assert.is_true(math.abs(dy - py) <= 0.02 * W.H, "jumped at " .. when) end
        py = dy
      end
      assert.is_true(moved > 0.5, "it bounces")
      local _, dy, ang = run:wagonAt(W.stop)
      assert.is_true(near(dy, 0) and near(ang, 0))
      _, dy, ang = run:wagonAt(W.leave)
      assert.is_true(near(dy, 0, 1e-9) and near(ang, 0, 1e-9), "settled by the leave")
      for when = W.leave - 0.03, W.leave, 0.001 do
        _, dy, ang = run:wagonAt(when)
        assert.is_true(math.abs(dy) <= 0.01 and math.abs(ang) <= 1e-4, "settling into the leave at " .. when)
      end
      -- The wheels do not bounce.
      run:Draw(W.stop + 0.06)
      local _, wy = middle(W.wheels[1].texture)
      run:Draw(W.stop + 0.12)
      local _, wy2 = middle(W.wheels[1].texture)
      assert.is_true(near(wy, wy2, 1e-6))
      run:Release()
    end)

    it("turns its wheels exactly as far as it rolls: the distance over the radius", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = caravan:Begin(panelOn(side), "Open")
        local W = run.wagon
        local x0 = run:wagonAt(W.arrive)
        for _, when in ipairs({ W.arrive + 0.1, W.stop, W.leave, W.leave + 0.1, W.gone - 0.01 }) do
          local x = run:wagonAt(when)
          local _, _, _, _, dist = run:wagonAt(when)
          assert.is_true(near(dist, x0 - x, 1e-6), side .. " distance at " .. when)
          assert.is_true(near(run:wheelAngle(when), dist / W.r, 1e-9), side)
          -- Drawn turned that far: a wheel's top edge (u 0 to 1 at v 0) turned by the angle, the way it rolls (to the
          -- left on screen on the right: anticlockwise).
          run:Draw(when)
          local t = W.wheels[1].texture
          local c, uv = corners(t), { t:GetTexCoord() }
          local tl, tr
          for k = 1, 4 do
            if near(uv[2 * k - 1], 0) and near(uv[2 * k], 0) then tl = c[k] end
            if near(uv[2 * k - 1], 1) and near(uv[2 * k], 0) then tr = c[k] end
          end
          local ang = math.atan2(tr[2] - tl[2], tr[1] - tl[1])
          -- Mirrored, the art's top edge runs right to left: the same turn read from the other side.
          local want = side == "RIGHT" and dist / W.r or math.pi - dist / W.r
          local d = (ang - want) % (2 * math.pi)
          assert.is_true(d < 1e-6 or d > 2 * math.pi - 1e-6, side .. " turned " .. ang .. " for " .. want)
        end
        run:Release()
      end
    end)

    it("faces its way of travel on both sides, its alpacas too", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = caravan:Begin(panelOn(side), "Open")
        for _, when in ipairs({ 0.1, 0.5, 0.8 }) do
          run:Draw(when)
          -- Travelling toward the inner side: left on screen on the right, right on the left; the art faces right.
          assert.are.equal(side == "RIGHT", facesLeft(run.wagon.texture), side .. " wagon " .. when)
          for _, a in ipairs(run.team) do
            assert.are.equal(side == "RIGHT", facesLeft(a.texture), side .. " alpaca " .. when)
          end
        end
        run:Release()
      end
    end)

    it("rolls on toward the inner side and fades evenly by time before its path's end, inside the room", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = caravan:Begin(panelOn(side), "Open")
        local W = run.wagon
        local xe = run:wagonAt(W.gone)
        assert.is_true(xe < run.cx, side)
        local front = run:convoyFront(W.gone)
        assert.is_true(front >= run.xl - 1e-6, side)
        local _, _, _, a = run:wagonAt(W.gone)
        assert.are.equal(0, a)
        local f0, f1 = W.fadeOut[1], W.fadeOut[2]
        assert.is_true(f1 - f0 >= caravan.FADE_TIME - 1e-9)
        assert.is_true(near(f1, W.gone))
        for k = 0, 10 do
          local _, _, _, ak = run:wagonAt(f0 + (f1 - f0) * k / 10)
          assert.is_true(near(ak, 1 - k / 10, 1e-6), side .. " even " .. k)
        end
        -- Whole while it acts: before the fade it is at full strength.
        local _, _, _, full = run:wagonAt(f0)
        assert.is_true(near(full, 1))
        run:Release()
      end
    end)

    it("ties its alpacas to the hitch, stepping their frames at most FrameRate a second and only while moving",
      function()
      local run = caravan:Begin(panelOn(), "Open")
      local W, Tm = run.wagon, SHIPPED.Open.Team
      assert.are.equal(2, #run.team)
      for _, when in ipairs({ 0.05, 0.2, 0.5, 0.8 }) do
        local hx, hy = run:hitchAt(when)
        local ax, ay = run:teamAt(1, when)
        -- Its harness at the hitch across, standing on the ground (its harness near the hitch's height).
        assert.is_true(near(hx, ax, 1e-6), "the first on the hitch at " .. when)
        assert.is_true(math.abs(hy - ay) <= 0.15 * W.H, "at the hitch's height at " .. when)
        local bx = run:teamAt(2, when)
        assert.is_true(bx < ax, "the second ahead")
      end
      local was, changes, last = nil, {}, nil
      for when = 0, W.gone, 1 / 240 do
        local _, _, frame = run:teamAt(1, when)
        assert.is_true(frame >= 1 and frame <= Tm.Frames and frame == math.floor(frame))
        if was and frame ~= was then
          table.insert(changes, when)
          assert.is_false(when > W.stop + 1e-9 and when <= W.leave + 1e-9, "stepped while standing at " .. when)
        end
        was = frame
        last = when
      end
      assert.is_true(#changes >= 2, "it walks")
      for i = 2, #changes do
        assert.is_true(changes[i] - changes[i - 1] >= 1 / Tm.FrameRate - 1 / 240 - 1e-9, "too fast at " .. changes[i])
      end
      assert.is_true(last > 0)
      run:Release()
    end)

    it("springs the poles up at the body's sides, smoothly, reaching its top corners, brass caps on top", function()
      local run = caravan:Begin(panelOn(), "Open")
      local P = SHIPPED.Open.Poles
      assert.are.equal(2, #run.poles)
      local py
      for when = P.Time[1], P.Time[2] + 0.05, 1 / 240 do
        local top = run:poleAt(when)
        if py then assert.is_true(math.abs(top - py) <= caravan.TRAVEL_SPEED / 240 + 1e-6) end
        py = top
      end
      assert.is_true(near(run:poleAt(P.Time[2]), run.poleTop, 1e-6))
      assert.is_true(near(run.poleTop, 900, 1e-6), "at the body's top")
      run:Draw(P.Time[2] + 0.05)
      for i, p in ipairs(run.poles) do
        local l, r, b, tp = bounds(p.texture)
        assert.is_true(near(b, 300, 1e-6), "from the bottom")
        assert.is_true(near(tp, 900, 1e-6), "to the top")
        if i == 1 then assert.is_true(l >= 1000 - 1e-6 and l < 1020) else assert.is_true(r <= 1400 + 1e-6 and r > 1380) end
        local cx, cy = middle(p.cap)
        assert.is_true(near(cy, 900, 1e-6) and near(cx, (l + r) / 2, 1e-6), "the cap on top")
      end
      -- Growing upward from the bottom: early on, shorter.
      run:Draw(P.Time[1] + 0.1)
      local _, _, b, tp = bounds(run.poles[1].texture)
      assert.is_true(near(b, 300, 1e-6) and tp < 900 and tp > 300)
      run:Release()
    end)

    it("snaps cords taut from the poles' caps down to the wagon's roof", function()
      local run = caravan:Begin(panelOn(), "Open")
      local when = run.cordSnap[2] + 0.01
      run:Draw(when)
      local rx, ry = run:roofAt(when)
      for i, p in ipairs(run.poles) do
        local cx, cy = middle(p.cap)
        local c = run.cords[i]
        assert.is_true(seen(c.texture) > 0, "shown")
        local from, to = run:cordAt(i, when)
        assert.is_true(near(from.x, cx, 1e-6) and near(from.y, cy, 1e-6), "from the cap")
        assert.is_true(near(to.x, rx, 1e-6) and near(to.y, ry, 1e-6), "to the roof")
      end
      -- Fading in as it snaps and out by the leave: the gentler of the two where they meet, never their product.
      local FT, s0, leave = caravan.FADE_TIME, run.cordSnap[1], run.wagon.leave
      for k = 0, 20 do
        local at = s0 + (leave - s0) * k / 20
        local _, _, a = run:cordAt(1, at)
        local want = math.min(clamp((at - s0) / FT, 0, 1), 1 - clamp((at - (leave - FT)) / FT, 0, 1))
        assert.is_true(near(a, want, 1e-9), "cord strength at " .. at)
      end
      run:Release()
    end)

    it("unfurls the canopy as the body's art in at most 48 cells tiling it at Tile as the fill does, on both sides",
      function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = caravan:Begin(panelOn(side), "Open")
        assert.is_true(#run.cells > 0 and #run.cells <= 48)
        run:Draw(0.8)
        for _, c in ipairs(run.cells) do
          local t = c.texture
          local cs, uv = corners(t), { t:GetTexCoord() }
          for k = 1, 4 do
            local x, y = cs[k][1], cs[k][2]
            local fromLeft = x - 1000
            assert.is_true(near(uv[2 * k - 1], fromLeft / 200, 1e-6), side .. " u")
            assert.is_true(near(uv[2 * k], (900 - y) / 200, 1e-6), side .. " v")
          end
        end
        run:Release()
      end
      shipped()
      local run = caravan:Begin(panelOn(), "Open")
      run:Draw(0.8)
      local t = run.cells[1].texture
      local cs, uv = corners(t), { t:GetTexCoord() }
      assert.is_true(near(uv[1], (cs[1][1] - 1000) / 256, 1e-6))
      run:Release()
    end)

    it("unrolls the canopy row by row from the roof upward behind a rising roll that widens to the body's width",
      function()
      local run = caravan:Begin(panelOn(), "Open")
      local C = SHIPPED.Open.Canopy
      local roofY = run.rise.roofY
      local ry0, hw0 = run:rollAt(C.Time[1])
      assert.is_true(near(ry0, run.rise.y0, 1e-6))
      assert.is_true(ry0 >= roofY - 1e-6)
      local ry1, hw1 = run:rollAt(run.rise.done)
      assert.is_true(near(ry1, 900, 1e-6) and near(hw1, 200, 1e-6), "the body's top, its width")
      assert.is_true(hw0 < hw1)
      local speed = fastest(function(t)
        local y, hw = run:rollAt(t)
        return run.cx + hw, y
      end, C.Time[1], C.Time[2], 1 / 960)
      assert.is_true(speed <= caravan.TRAVEL_SPEED, speed)
      -- Rows above the roof are shown in the order the roll reaches them (down the middle, where the roll is wide
      -- enough from its start).
      local order = {}
      for _, c in ipairs(run.cells) do
        if c.bottom >= roofY and c.left <= run.cx + 1e-9 and c.right >= run.cx - 1e-9 then table.insert(order, c) end
      end
      table.sort(order, function(a, b) return a.bottom < b.bottom end)
      for i = 2, #order do
        assert.is_true(order[i].reveal >= order[i - 1].reveal - 1e-9)
      end
      assert.is_true(order[#order].reveal > order[1].reveal)
      -- A cell is unseen before the roll reaches it, then fades in by time.
      local c = order[#order]
      local _, a = run:canopyAt(c, c.reveal)
      assert.are.equal(0, a)
      local _, ah = run:canopyAt(c, c.reveal + caravan.FADE_TIME / 2)
      assert.is_true(ah > 0.2 and ah < 0.8)
      run:Release()
    end)

    it("billows the rows as they catch the air, smoothly and damped, every cell in place and still by Reveal's start",
      function()
      local run = caravan:Begin(panelOn(), "Open")
      local C = SHIPPED.Open.Canopy
      local most, was = 0, {}
      for when = C.Time[1], C.Time[2], 1 / 240 do
        for _, c in ipairs(run.cells) do
          for n = 1, 4 do
            local _, dy = run:billowAt(c.v[n].x, c.v[n].y, when)
            most = math.max(most, math.abs(dy))
            local key = c.v[n]
            if was[key] then assert.is_true(math.abs(dy - was[key]) <= 0.02 * c.ch + 1e-9, "jumped at " .. when) end
            was[key] = dy
          end
        end
      end
      assert.is_true(most > 0.5, "it billows " .. most)
      -- Damped: smaller in its last stretch than at its most.
      local late = 0
      for _, c in ipairs(run.cells) do
        local _, dy = run:billowAt(c.v[1].x, c.v[1].y, C.Time[2] - 0.01)
        late = math.max(late, math.abs(dy))
      end
      assert.is_true(late < 0.2 * most, "pulled taut " .. late)
      for _, when in ipairs({ C.Time[2], SHIPPED.Open.Reveal[1], 0.9 }) do
        for _, c in ipairs(run.cells) do
          local q, a, tint = run:canopyAt(c, when)
          for n = 1, 4 do
            assert.is_true(near(q[n].x, c.v[n].x, 1e-6) and near(q[n].y, c.v[n].y, 1e-6), "in place at " .. when)
          end
          assert.is_true(a > 0)
          assert.is_true(near(tint, 0, 1e-9), "its own colour")
        end
      end
      run:Release()
    end)

    it("kicks up dust from the wheels as it rolls, faded in and out by time inside the room; lights the lantern while "
      .. "it waits", function()
      local run = caravan:Begin(panelOn(), "Open")
      local W = run.wagon
      local n = 0
      for _, m in ipairs(run.motes) do
        n = n + 1
        assert.is_true(m.born >= W.arrive - 1e-9 and m.born <= W.gone)
        local _, _, _, a = run:moteAt(m, m.born)
        assert.are.equal(0, a)
      end
      assert.are.equal(SHIPPED.Open.Dust.Count, n)
      local lx, ly = run:lampAt(W.stop + 0.1)
      run:Draw(W.stop + 0.1)
      local mx, my = middle(run.lamp.texture)
      assert.is_true(near(mx, lx, 1e-6) and near(my, ly, 1e-6))
      local wx, wy = run:wagonPoint(W.stop + 0.1, SHIPPED.Open.Wagon.Lamp[1], SHIPPED.Open.Wagon.Lamp[2])
      assert.is_true(near(wx, lx, 1e-6) and near(wy, ly, 1e-6), "at the lantern")
      assert.is_true(seen(run.lamp.texture) > 0)
      run:Draw(W.arrive)
      assert.are.equal(0, seen(run.lamp.texture))
      run:Draw(W.gone)
      assert.are.equal(0, seen(run.lamp.texture))
      run:Release()
    end)

    it("fades the canopy and the poles over Away, the panel's own art in their place", function()
      local run = caravan:Begin(panelOn(), "Open")
      local A = SHIPPED.Open.Away
      run:Draw(A[1])
      local c = run.cells[1].texture
      local a0 = seen(c) / run:owns()[c]
      run:Draw((A[1] + A[2]) / 2)
      local a1 = seen(c) / run:owns()[c]
      local p1 = seen(run.poles[1].texture) / run:owns()[run.poles[1].texture]
      run:Draw(A[2])
      assert.is_true(near(a0, 1) and near(a1, 0.5, 1e-6) and near(p1, 0.5, 1e-6))
      for _, t in ipairs(run.taken) do
        assert.are.equal(0, seen(t))
      end
      run:Release()
    end)

    it("draws the mirror image on a panel on the left of the screen", function()
      for _, when in ipairs({ 0.1, 0.3, 0.5, 0.7, 0.85 }) do
        seeded(5)
        local right = caravan:Begin(panelOn("RIGHT"), "Open")
        right:Draw(when)
        local a = shapes(right)
        right:Release()
        seeded(5)
        local left = caravan:Begin(panelOn("LEFT"), "Open")
        left:Draw(when)
        local b = shapes(left, true, 1200)
        left:Release()
        assert.are.same(a, b)
      end
    end)
  end)

  describe("a sandstorm sweeping it away while a fox tail flicks out of frame", function()
    it("fades the panel over Vanish and hides it at Hide", function()
      local run = caravan:Begin(panelOn(), "Close")
      assert.are.equal(1, run:Raise(0.1))
      assert.is_true(near(run:Raise(0.2), 1 - smoothstep(0.12, 0.3, 0.2)))
      assert.are.equal(0, run:Raise(0.3))
      run:Release()
    end)

    it("sweeps a wall of sand in from the outer side, its leading edge soft, thickening to Alpha, thinning by time",
      function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = caravan:Begin(panelOn(side), "Close")
        local H = SHIPPED.Close.Haze
        assert.is_true(near(run:frontAt(H.Time[1]), run.haze.x0))
        assert.is_true(run.haze.x0 >= run.cx)
        assert.is_true(near(run:frontAt(H.Time[2]), run.xl, 1e-6))
        local px
        for when = H.Time[1], H.Time[2], 0.01 do
          local f = run:frontAt(when)
          if px then assert.is_true(f <= px + 1e-9) end
          px = f
        end
        assert.is_true(near(run:hazeAt(H.Time[2]), 1))
        assert.are.equal(0, run:hazeAt(H.Time[3]))
        -- The leading band lights from nothing at the front to the haze behind it, as drawn on the screen (once the
        -- front is in far enough that its two soft bands no longer meet).
        run:Draw(0.33)
        local band = run.haze.band
        local c, sa = corners(band), slotAlphas(band)
        local lead, trail = {}, {}
        for k = 1, 4 do
          local x = c[k][1]
          local inner = side == "RIGHT" and x < middle(band) or side == "LEFT" and x > middle(band)
          table.insert(inner and lead or trail, sa[k])
        end
        assert.are.equal(2, #lead)
        for _, a in ipairs(lead) do assert.is_true(near(a, 0, 1e-9), side .. " soft at the front") end
        for _, a in ipairs(trail) do assert.is_true(a > 0.15, side .. " the haze behind") end
        -- Its top and foot rows soft toward the room's top and bottom, as drawn on the screen.
        for _, row in ipairs({ { run.haze.top, run.yt }, { run.haze.foot, run.yb } }) do
          local rc, ra = corners(row[1]), slotAlphas(row[1])
          for k = 1, 4 do
            if near(rc[k][2], row[2], 1e-6) then
              assert.is_true(near(ra[k], 0, 1e-9), side .. " soft at the edge")
            else
              assert.is_true(ra[k] > 0.15, side .. " the haze inside")
            end
          end
        end
        run:Release()
      end
    end)

    it("scrolls the haze's art with the wind, tiled from the world, no seam jumping", function()
      local run = caravan:Begin(panelOn(), "Close")
      local rep = run.haze.rep
      local was
      for when = 0.33, 0.9, 1 / 60 do
        run:Draw(when)
        local t = run.haze.body
        local c, uv = corners(t), { t:GetTexCoord() }
        -- The art's u at the haze's middle's right edge (it stays put once the front has passed).
        local u, far = nil, -math.huge
        for k = 1, 4 do
          if c[k][1] > far + 1e-6 then far, u = c[k][1], uv[2 * k - 1] end
        end
        assert.is_not_nil(u)
        if was then
          local d = u - was
          assert.is_true(d > 0 and d <= SHIPPED.Close.Haze.Speed / 60 / rep + 1e-6, "scrolls " .. d)
        end
        was = u
        -- The band continues the body's art across its join.
        local b, buv = corners(run.haze.band), { run.haze.band:GetTexCoord() }
        local cb, cuv = corners(t), uv
        for k = 1, 4 do
          for j = 1, 4 do
            if near(b[k][1], cb[j][1], 1e-6) and near(b[k][2], cb[j][2], 1e-6) then
              assert.is_true(near(buv[2 * k - 1], cuv[2 * j - 1], 1e-6) and near(buv[2 * k], cuv[2 * j], 1e-6))
            end
          end
        end
      end
      run:Release()
    end)

    it("lays the body's art over the panel over In as a sheet of at most 40 cells tiling it exactly at Tile, both sides",
      function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = caravan:Begin(panelOn(side), "Close")
        assert.is_true(#run.sheet.cells > 0 and #run.sheet.cells <= 40)
        run:Draw(0)
        for _, c in ipairs(run.sheet.cells) do assert.are.equal(0, seen(c.texture)) end
        run:Draw(0.06)
        local sum = 0
        for _, c in ipairs(run.sheet.cells) do
          local a = seen(c.texture) / run:owns()[c.texture]
          assert.is_true(near(a, 0.5, 1e-6), side .. " " .. a)
          sum = sum + area(c.texture)
          local cs, uv = corners(c.texture), { c.texture:GetTexCoord() }
          for k = 1, 4 do
            assert.is_true(near(uv[2 * k - 1], (cs[k][1] - 1000) / 200, 1e-6), side)
            assert.is_true(near(uv[2 * k], (900 - cs[k][2]) / 200, 1e-6), side)
          end
        end
        assert.is_true(near(sum, 400 * 600, 1e-3))
        run:Release()
      end
    end)

    it("tears no cell before Vanish's end and holds the sheet's outline still until then, so the panel never shows "
      .. "through", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = caravan:Begin(panelOn(side), "Close")
        for _, c in ipairs(run.sheet.cells) do
          assert.is_true(c.tear >= SHIPPED.Close.Vanish[2] - 1e-9)
        end
        for when = 0.005, SHIPPED.Close.Vanish[2], 0.005 do
          run:Draw(when)
          local l, r, b, tp = math.huge, -math.huge, math.huge, -math.huge
          local sum = 0
          for _, c in ipairs(run.sheet.cells) do
            local cl, cr, cb, ct = bounds(c.texture)
            l, r, b, tp = math.min(l, cl), math.max(r, cr), math.min(b, cb), math.max(tp, ct)
            sum = sum + area(c.texture)
          end
          assert.is_true(near(l, 1000, 1e-6) and near(r, 1400, 1e-6) and near(b, 300, 1e-6) and near(tp, 900, 1e-6),
            side .. " outline at " .. when)
          assert.is_true(math.abs(sum - 240000) < 1e-3, side .. " covered at " .. when)
        end
        run:Release()
      end
    end)

    it("flutters the sheet as the front passes, then tears the cells loose from the outer column inward", function()
      local run = caravan:Begin(panelOn(), "Close")
      local S = run.sheet
      local byCol = {}
      for _, c in ipairs(S.cells) do
        byCol[c.i] = math.min(byCol[c.i] or math.huge, c.tear)
        assert.is_true(c.tear <= SHIPPED.Close.Sheet.Strip[2] + 1e-9)
      end
      for i = 1, S.cols - 1 do
        assert.is_true(byCol[i] > byCol[i + 1], "outer column first")
      end
      -- Fluttering: inner vertices move after the front has passed, before the tear.
      local moved = 0
      for when = SHIPPED.Close.Vanish[2], 0.5, 0.01 do
        for _, c in ipairs(S.cells) do
          if when < c.tear then
            local q = run:sheetAt(c, when)
            for n = 1, 4 do moved = math.max(moved, math.abs(q[n].y - c.v[n].y)) end
          end
        end
      end
      assert.is_true(moved > 0.5, "it flutters " .. moved)
      run:Release()
    end)

    it("tumbles each torn cell down-wind and up, spinning about its middle and foreshortened, smoothly, no jump at the "
      .. "tear", function()
      local run = caravan:Begin(panelOn(), "Close")
      for _, c in ipairs(run.sheet.cells) do
        local before = run:sheetAt(c, c.tear - 1e-6)
        local at = run:sheetAt(c, c.tear)
        for n = 1, 4 do
          assert.is_true(near(before[n].x, at[n].x, 1e-3) and near(before[n].y, at[n].y, 1e-3), "no jump")
        end
        local q0 = run:sheetAt(c, c.tear)
        local q1 = run:sheetAt(c, c.tear + 0.5 * c.fly)
        local mx0, my0 = (q0[1].x + q0[4].x) / 2, (q0[1].y + q0[4].y) / 2
        local mx1, my1 = (q1[1].x + q1[4].x) / 2, (q1[1].y + q1[4].y) / 2
        assert.is_true(mx1 < mx0, "down-wind")
        assert.is_true(my1 >= my0 - 1e-6, "up")
        -- Its turn and foreshortening change smoothly.
        local pk
        for when = c.tear, c.tear + c.fly, 1 / 120 do
          local _, _, k = run:sheetAt(c, when)
          assert.is_true(k >= -1 - 1e-9 and k <= 1 + 1e-9)
          if pk then assert.is_true(math.abs(k - pk) <= 0.35 / 4 + 1e-9, "foreshortening jumped " .. when) end
          pk = k
        end
      end
      local turned = false
      for _, c in ipairs(run.sheet.cells) do
        local _, _, k = run:sheetAt(c, c.tear + c.fly * 0.9)
        if k < 0.9 then turned = true end
      end
      assert.is_true(turned, "it foreshortens")
      run:Release()
    end)

    it("fades each torn cell evenly by time before its path's end, whole while it acts", function()
      local run = caravan:Begin(panelOn(), "Close")
      for _, c in ipairs(run.sheet.cells) do
        local f0, f1 = c.fadeOut[1], c.fadeOut[2]
        assert.is_true(f1 <= c.tear + c.fly + 1e-9)
        assert.is_true(f1 - f0 >= caravan.FADE_TIME - 1e-9)
        for k = 0, 10 do
          local _, a = run:sheetAt(c, f0 + (f1 - f0) * k / 10)
          assert.is_true(near(a, 1 - k / 10, 1e-6))
        end
        local _, whole = run:sheetAt(c, c.tear)
        assert.is_true(near(whole, 1))
      end
      run:Release()
    end)

    it("carries the torn cells off into the distance: receding toward Recede, gone well before their ways end, their "
      .. "strength on the screen falling steadily once the strip is done", function()
      local run = caravan:Begin(panelOn(), "Close")
      local strip = SHIPPED.Close.Sheet.Strip
      for _, c in ipairs(run.sheet.cells) do
        assert.is_true(c.fadeOut[2] <= c.tear + 0.85 * c.fly + 1e-9, "gone well before its way's end")
        local _, _, _, sc0 = run:sheetAt(c, c.tear)
        local _, _, _, sc1 = run:sheetAt(c, c.tear + c.fly)
        assert.is_true(near(sc0, 1) and near(sc1, caravan.RECEDE, 1e-9) and sc1 <= 0.4, "receding " .. sc1)
        local was
        for when = c.tear, c.tear + c.fly, 1 / 120 do
          local _, _, _, sc = run:sheetAt(c, when)
          if was then assert.is_true(sc <= was + 1e-12 and was - sc <= 0.35 / 4, "smoothly at " .. when) end
          was = sc
        end
      end
      local was
      for when = strip[2], run.clear, 1 / 30 do
        local sum = 0
        for _, c in ipairs(run.sheet.cells) do
          local _, a, _, sc = run:sheetAt(c, when)
          sum = sum + a * sc * sc * c.cw * c.ch
        end
        if was then assert.is_true(sum <= was + 1e-9, "rising at " .. when) end
        was = sum
      end
      run:Release()
    end)

    it("scatters the torn cells over the room, never piling them up in one place", function()
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          shipped()
          local run = caravan:Begin(bodyOn(side, size[1], size[2], size[3]), "Close")
          local cw, ch = run.sheet.cells[1].cw, run.sheet.cells[1].ch
          for when = SHIPPED.Close.Sheet.Strip[2], run.clear, 0.05 do
            local mids = {}
            for _, c in ipairs(run.sheet.cells) do
              local q, a = run:sheetAt(c, when)
              -- Those carried off half their way (a column just torn still lies much as the sheet did).
              if a > 0.05 and when > c.tear + 0.5 * c.fly then
                local box = { math.huge, -math.huge, math.huge, -math.huge }
                for n = 1, 4 do
                  box = { math.min(box[1], q[n].x), math.max(box[2], q[n].x), math.min(box[3], q[n].y),
                    math.max(box[4], q[n].y) }
                end
                table.insert(mids, { (q[1].x + q[2].x + q[3].x + q[4].x) / 4, (q[1].y + q[2].y + q[3].y + q[4].y) / 4,
                  box = box })
              end
            end
            if #mids >= 10 then
              -- No point of the room under more than a quarter of them (each by the box round it as drawn), and no
              -- column half a cell wide or row half a cell tall holding more than three fifths of them (the last torn,
              -- the inner columns, have only the inner margin to cross).
              for _, p in ipairs(mids) do
                local n, col, row = 0, 0, 0
                for _, o in ipairs(mids) do
                  if p[1] >= o.box[1] and p[1] <= o.box[2] and p[2] >= o.box[3] and p[2] <= o.box[4] then n = n + 1 end
                  if math.abs(o[1] - p[1]) < cw / 4 then col = col + 1 end
                  if math.abs(o[2] - p[2]) < ch / 4 then row = row + 1 end
                end
                assert.is_true(col <= math.max(3, 0.6 * #mids) and row <= math.max(3, 0.6 * #mids),
                  string.format("%s %s at %.2f: %d and %d of %d in a column or row", size[2], side, when, col, row,
                  #mids))
                assert.is_true(n <= math.max(3, 0.25 * #mids), string.format("%s %s at %.2f: %d of %d piled up",
                  size[2], side, when, n, #mids))
              end
            end
          end
          run:Release()
        end
      end
    end)

    it("keeps every torn cell inside the room on a full bag at 1080 and 2160 on either side, never pressed against "
      .. "its edge", function()
      shipped()
      local ok, err = pcall(function()
        for _, height in ipairs({ 1080, 2160 }) do
          UIParent:SetSize(height * 16 / 9, height)
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            local left = side == "LEFT" and 0 or height * 16 / 9 - 458
            local run = caravan:Begin({ side = side, BodyRect = function() return left, height, height, 458, 1 end },
              "Close")
            for when = 0, run.clear, 0.005 do
              for _, c in ipairs(run.sheet.cells) do
                local q, a = run:sheetAt(c, when)
                if a > 0 and when > c.tear then
                  for n = 1, 4 do
                    assert.is_true(q[n].x >= run.xl - 1e-6 and q[n].x <= run.xr + 1e-6 and q[n].y >= run.yb - 1e-6
                      and q[n].y <= run.yt + 1e-6, string.format("%d %s at %.3f: %.1f, %.1f", height, side, when,
                      q[n].x, q[n].y))
                  end
                end
              end
            end
            run:Release()
          end
        end
      end)
      UIParent:SetSize(1920, 1200)
      assert.is_true(ok, tostring(err))
    end)

    it("softens the haze's leading edge over its whole height: no notch or step where the front meets its top and foot",
      function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = caravan:Begin(panelOn(side), "Close")
        local Z = run.haze
        run:Draw(0.2)
        local F = run:frontAt(0.2)
        -- The haze's strength at a point of the screen, read from the triangles the client draws of each of its
        -- quads and the slots' strengths.
        local function at(x, y)
          if side == "LEFT" then x = 2400 - x end
          local best = 0
          for _, t in ipairs(run.taken) do
            if t:IsShown() and tostring(t:GetTexture()):find("storm") then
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
            end
          end
          return best
        end
        -- Down the band, and across the top and foot: no step between points 2 apart, nothing missing inside.
        local x = F + Z.bandW / 2
        local was
        for y = run.yb + 1, run.yt - 1, 2 do
          local a = at(x, y)
          assert.is_true(a > 0, side .. " covered at " .. y)
          if was then assert.is_true(math.abs(a - was) <= 0.02, side .. " a step down the band at " .. y) end
          was = a
        end
        for _, y in ipairs({ run.yt - Z.fade / 2, run.yb + Z.fade / 2 }) do
          was = nil
          for xx = F + 1, run.xr - 1, 2 do
            local a = at(xx, y)
            assert.is_true(a > 0, side .. " covered at " .. xx)
            if was then assert.is_true(math.abs(a - was) <= 0.02, side .. " a step across at " .. xx) end
            was = a
          end
        end
        run:Release()
      end
    end)

    it("races sand streaks down-wind, head first, faded in and out by time inside the room", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = caravan:Begin(panelOn(side), "Close")
        assert.are.equal(SHIPPED.Close.Streaks.Count, #run.streaks)
        for _, g in ipairs(run.streaks) do
          local x0 = run:streakAt(g, g.born)
          local x1 = run:streakAt(g, g.stop)
          assert.is_true(x1 < x0, "down-wind")
          local _, _, a = run:streakAt(g, g.born)
          assert.are.equal(0, a)
          local _, _, ae = run:streakAt(g, g.stop)
          assert.are.equal(0, ae)
          run:Draw((g.born + g.stop) / 2)
          -- Head first: the art's right end leads, toward the inner side.
          assert.are.equal(side == "RIGHT", facesLeft(g.texture), side)
        end
        run:Release()
      end
    end)

    it("whirls grains along, faded in and out by time", function()
      local run = caravan:Begin(panelOn(), "Close")
      assert.are.equal(SHIPPED.Close.Grains.Count, #run.motes)
      for _, m in ipairs(run.motes) do
        local _, _, _, a = run:moteAt(m, m.born)
        assert.are.equal(0, a)
        assert.is_true(m.vx <= 0, "down-wind")
      end
      run:Release()
    end)

    it("flicks a fennec tail into view at the bottom inner corner, whisking it up and out toward the inner side, its "
      .. "frames at most FrameRate, fading evenly before its path's end", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = caravan:Begin(panelOn(side), "Close")
        local Tl = SHIPPED.Close.Tail
        local x0, y0, _, f0, a0 = run:tailAt(Tl.Time[1])
        assert.are.equal(0, a0)
        assert.are.equal(1, f0)
        assert.is_true(x0 <= 1000 + 0.25 * 400 and y0 <= 300 + 0.25 * 600, "at the bottom inner corner")
        local x1, y1, _, f1, a1 = run:tailAt(Tl.Time[2])
        assert.are.equal(0, a1)
        assert.are.equal(Tl.Frames, f1)
        assert.is_true(x1 < x0 and y1 > y0, "up and toward the inner side")
        local was, last
        for when = Tl.Time[1], Tl.Time[2], 1 / 240 do
          local _, _, _, f = run:tailAt(when)
          if was and f ~= was then
            assert.is_true(f == was + 1)
            if last then assert.is_true(when - last >= 1 / Tl.FrameRate - 1 / 240 - 1e-9) end
            last = when
          end
          was = f
        end
        local f0e, f1e = run.tail.fadeOut[1], run.tail.fadeOut[2]
        assert.is_true(near(f1e, Tl.Time[2]) and f1e - f0e >= caravan.FADE_TIME - 1e-9)
        for k = 0, 10 do
          local _, _, _, _, a = run:tailAt(f0e + (f1e - f0e) * k / 10)
          assert.is_true(near(a, 1 - k / 10, 1e-6))
        end
        local speed = fastest(function(t)
          local x, y = run:tailAt(t)
          return x, y
        end, Tl.Time[1], Tl.Time[2], 1 / 960)
        assert.is_true(speed <= caravan.TRAVEL_SPEED)
        run:Draw((Tl.Time[1] + Tl.Time[2]) / 2)
        local mx = middle(run.tail.texture)
        if side == "RIGHT" then assert.is_true(mx < 1300) else assert.is_true(mx > 1100) end
        run:Release()
      end
    end)

    it("draws every part at the panel's strength as it began", function()
      seeded(3)
      local full = caravan:Begin(panelOn("RIGHT", 1, 1), "Close")
      seeded(3)
      local half = caravan:Begin(panelOn("RIGHT", 1, 0.5), "Close")
      for _, when in ipairs({ 0.1, 0.4, 0.8 }) do
        full:Draw(when)
        half:Draw(when)
        for i, t in ipairs(full.taken) do
          local u = half.taken[i]
          assert.is_true(near(seen(u), 0.5 * seen(t), 1e-6), tostring(t:GetTexture()) .. " " .. when)
        end
      end
      full:Release()
      half:Release()
    end)

    it("draws the mirror image on a panel on the left of the screen", function()
      for _, when in ipairs({ 0.05, 0.2, 0.45, 0.6, 0.9 }) do
        seeded(5)
        local right = caravan:Begin(panelOn("RIGHT"), "Close")
        right:Draw(when)
        local a = shapes(right)
        right:Release()
        seeded(5)
        local left = caravan:Begin(panelOn("LEFT"), "Close")
        left:Draw(when)
        local b = shapes(left, true, 1200)
        left:Release()
        assert.are.same(a, b)
      end
    end)
  end)

  describe("on the screen", function()
    local SW, SH = 1920, 1200
    local function full(side)
      local left = side == "LEFT" and 0 or SW - 458
      return { side = side, BodyRect = function() return left, SH, SH, 458, 1 end }
    end

    it("draws nothing off the screen: a full bag on either side, both phases, and a small bag in a corner", function()
      shipped()
      local panels = { full("RIGHT"), full("LEFT"),
        { side = "RIGHT", BodyRect = function() return SW - 151.2 - 10, SH - 10, 210, 151.2, 0.7 end },
        { side = "LEFT", BodyRect = function() return 10, 220, 210, 151.2, 0.7 end },
        { side = "RIGHT", BodyRect = function() return SW - 151.2 - 10, 220, 210, 151.2, 0.7 end } }
      for n, panel in ipairs(panels) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = caravan:Begin(panel, phase)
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

    it("pitches the canopy and the poles by Reveal's start for every body, scale and screen, never shifting Reveal or "
      .. "Away, every corner within TRAVEL_SPEED: what cannot travel its whole way in time starts nearer, fading in "
      .. "there (Soar review A1)", function()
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
          local run = caravan:Begin({ side = side, BodyRect = function() return left, height, h, w, scale end }, "Open")
          assert.are.equal(R[2], caravan:OpenTime(), what)
          assert.are.same({ A[1], A[2] }, run.away, what)
          for _, when in ipairs({ R[1], (R[1] + R[2]) / 2, R[2] }) do
            assert.is_true(near(run:Draw(when), smoothstep(R[1], R[2], when), 1e-9), what .. " Reveal as given")
          end
          for _, cell in ipairs(run.cells) do
            local q = run:canopyAt(cell, R[1])
            for n = 1, 4 do
              assert.is_true(near(q[n].x, cell.v[n].x, 1e-6) and near(q[n].y, cell.v[n].y, 1e-6), what)
            end
          end
          assert.is_true(near(run:poleAt(R[1]), run.poleTop, 1e-6), what .. " poles up")
          corneredSpeed(run, 0, R[1], 0.001, scale, what)
          run:Release()
        end
      end)
      UIParent:SetSize(1920, 1200)
      assert.is_true(ok, tostring(err))
    end)

    it("draws the wagon and the tail big, clearly seen on a small bag too", function()
      shipped()
      for _, size in ipairs({ { 1000, 458, 1, 150, 120 }, { 210, 151.2, 0.7, 95, 80 } }) do
        local run = caravan:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Open")
        assert.is_true(run.wagon.W >= size[4], size[2] .. " wagon " .. run.wagon.W)
        run:Release()
        run = caravan:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Close")
        assert.is_true(run.tail.S >= size[5], size[2] .. " tail " .. run.tail.S)
        run:Release()
      end
    end)
  end)

  describe("the shipped numbers", function()
    it("Check clean, drawing the canopy and the sheet at the body art's file size, as the fill tiles it (Tauren "
      .. "review 1)", function()
      local s = shipped()
      assert.are.same({}, caravan:Check(s, VULPERA))
      assert.are.equal(256, s.Open.Canopy.Tile)
      assert.are.equal(256, s.Close.Sheet.Tile)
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
                local run = caravan:Begin(bodyOn(side, size[1], size[2], size[3]), phase)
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

    it("stay inside a small bag and a full one grown by Margin, smoothly, every quad the right way round, both sides, "
      .. "both phases; Margin 0 too", function()
      for _, margin in ipairs({ false, 0 }) do
        local s = copy(SHIPPED)
        if margin then s.Open.Margin, s.Close.Margin = margin, margin end
        theme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 } }) do
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            for _, phase in ipairs({ "Open", "Close" }) do
              local run = caravan:Begin(bodyOn(side, size[1], size[2], size[3]), phase)
              local m = s[phase].Margin * size[3]
              local what = string.format("%s %s %s m %s", size[2], side, phase, tostring(margin))
              for when = 0, run.clear, 0.01 do
                run:Draw(when)
                inside(run, size[1], size[2], m, what .. " " .. when)
              end
              if not margin then
                smooth(run, 0, run.clear, 0.002, caravan.TRAVEL_SPEED * size[3] * 0.002 + 1e-6, what)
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
          local run = caravan:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), phase)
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
          local run = caravan:Begin(bodyOn("RIGHT", 1000, 458), phase)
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
        caravan:Init()
        local clock = os.clock()
        for _ = 1, 20 do
          local run = caravan:Begin(bodyOn("RIGHT", 1000, 458), phase)
          run:Release()
        end
        times[phase] = (os.clock() - clock) / 20 * 1000
      end
      print(string.format("Begin on 458 x 1000: open %.2f ms, close %.2f ms", times.Open, times.Close))
      assert.is_true(times.Open < 3 and times.Close < 3)
    end)

    it("take odd numbers Check takes without error, smoothly, inside the body grown by Margin, a body of nothing too "
      .. "(Undead review)", function()
      local cases = {
        function(s)
          s.Open.Team, s.Open.Poles, s.Open.Dust, s.Open.Lamp = nil, nil, nil, nil
          s.Close.Streaks, s.Close.Grains, s.Close.Tail = nil, nil, nil
        end,
        function(s)
          s.Open.Team.Count, s.Open.Dust.Count, s.Close.Streaks.Count, s.Close.Grains.Count = 0, 0, 0, 0
          s.Open.Canopy.Stagger, s.Open.Canopy.Billow, s.Close.Sheet.Tumble, s.Close.Sheet.Flutter = 0, 0, 0, 0
        end,
        function(s)
          s.Open.Margin, s.Close.Margin = 0, 0
        end,
        function(s)
          s.Open.Wagon.Size, s.Open.Team.Size, s.Open.Poles.Width, s.Open.Lamp.Size = 900, 600, 200, 900
          s.Open.Canopy.Billow, s.Close.Sheet.Flutter, s.Close.Sheet.Tumble = 0.5, 0.3, caravan.MAX_TUMBLE
          s.Close.Tail.Size, s.Close.Streaks.Length, s.Close.Streaks.Speed = 900, 900, 5000
          s.Close.Haze.Speed = 40000
          s.Open.Team.FrameRate, s.Close.Tail.FrameRate = 60, 60
        end,
        function(s)
          s.Open.Canopy.Cell, s.Close.Sheet.Cell = 4, 4
          s.Open.Wagon.Hubs = { { 0, 1 }, { 1, 0 } }
          s.Open.Wagon.WheelRadius = 0.5
          s.Open.Team.Count = 1
        end,
      }
      for n, change in ipairs(cases) do
        local s = copy(SHIPPED)
        change(s)
        assert.are.same({}, caravan:Check(s, VULPERA), n)
        theme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 30, 20, 1 }, { 0, 400, 1 }, { 600, 0, 1 }, { 0, 0, 1 } }) do
          local h, w, sc = size[1], size[2], size[3]
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            for _, phase in ipairs({ "Open", "Close" }) do
              local run = caravan:Begin(bodyOn(side, h, w, sc), phase)
              if run.wagon then
                local turn = run:wheelAngle(0.5)
                assert.is_true(turn == turn and math.abs(turn) < math.huge, "the wheels' turn finite")
              end
              local margin = (s[phase].Margin or 0) * sc
              for when = 0, run.clear, 0.02 do
                run:Draw(when)
                inside(run, h, w, margin, n .. " " .. w .. "x" .. h .. " " .. side .. " " .. phase .. " " .. when)
              end
              if w > 100 and h > 100 and side == "RIGHT" then
                smooth(run, 0, run.clear, 0.002, caravan.TRAVEL_SPEED * sc * 0.002 + 1e-6, n .. " " .. phase)
              end
              run:Release()
            end
          end
        end
      end
    end)

    it("finishes a lattice on a body so small its area is nothing, with a Cell smaller still, all finite", function()
      local s = copy(SHIPPED)
      s.Open.Canopy.Cell, s.Close.Sheet.Cell = 1e-300, 1e-300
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
          local run = caravan:Begin(bodyOn("RIGHT", 1e-162, 1e-162, 1), phase)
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

  describe("the bug review", function()
    -- The haze's strength at a point of the screen, read from the triangles the client draws of each of its quads and
    -- the slots' strengths.
    local function hazeAt(run, x, y)
      local best = 0
      for _, t in ipairs(run.taken) do
        if t:IsShown() and tostring(t:GetTexture()):find("storm") then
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
        end
      end
      return best
    end

    it("keeps the wheels on their hubs on a full bag at 768, 1080 and 2160, both sides (review 1)", function()
      shipped()
      local ok, err = pcall(function()
        for _, height in ipairs({ 768, 1080, 2160 }) do
          UIParent:SetSize(height * 16 / 9, height)
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            local left = side == "LEFT" and 0 or height * 16 / 9 - 458
            local run = caravan:Begin({ side = side, BodyRect = function() return left, height, height, 458, 1 end },
              "Open")
            local P = run.wagon
            for when = P.arrive + 0.02, P.gone - 0.01, 0.05 do
              run:Draw(when)
              local x = run:wagonAt(when)
              for _, wheel in ipairs(P.wheels) do
                local hx = x + (0.5 - wheel.hub[1]) * P.W
                local hy = P.groundY + (P.ground - wheel.hub[2]) * P.H
                if run.mirrored then hx = 2 * run.axis - hx end
                local mx, my = middle(wheel.texture)
                assert.is_true(near(mx, hx, 1e-6) and near(my, hy, 1e-6), string.format("%d %s at %.2f: wheel at %.2f, "
                  .. "%.2f, hub at %.2f, %.2f", height, side, when, mx, my, hx, hy))
                within(wheel.texture, 0, height * 16 / 9, 0, height, height .. " " .. side)
              end
            end
            run:Release()
          end
        end
      end)
      UIParent:SetSize(1920, 1200)
      assert.is_true(ok, tostring(err))
    end)

    it("rolls a small bag's convoy on, in harness, with its inner side against the screen's edge (review 2)",
      function()
      shipped()
      local ok, err = pcall(function()
        UIParent:SetSize(1920, 1080)
        for _, case in ipairs({ { "RIGHT", 0 }, { "LEFT", 1920 - 300 }, { "RIGHT", 1920 - 300 }, { "LEFT", 0 } }) do
          local side, left = case[1], case[2]
          for _, sc in ipairs({ 1, 0.7 }) do
            local run = caravan:Begin({ side = side, BodyRect = function() return left, 600, 400 * sc, 300 * sc, sc end },
              "Open")
            local P = run.wagon
            local what = side .. " " .. left .. " " .. sc
            assert.is_true(P.Dout >= 0.25 * P.W, what .. " rolls on " .. P.Dout)
            local x0 = run:wagonAt(P.leave)
            local x1 = run:wagonAt(P.fadeOut[1])
            assert.is_true(x0 - x1 >= 0.1 * P.W, what .. " still rolling before it fades")
            for when = P.arrive, P.gone, 0.01 do
              run:Draw(when)
              for i, al in ipairs(run.team) do
                -- Drawn as laid out (nothing shoved), each one Gap ahead of the one behind.
                local q = al.texture:IsShown() and run:teamQuad(i, when) or { { x = 0, y = 0 }, {}, {}, { x = 0, y = 0 } }
                local qx, qy = (q[1].x + q[4].x) / 2, (q[1].y + q[4].y) / 2
                if run.mirrored then qx = 2 * run.axis - qx end
                local mx, my = middle(al.texture)
                assert.is_true(not al.texture:IsShown() or near(mx, qx, 1e-6) and near(my, qy, 1e-6),
                  what .. " alpaca " .. i .. " shoved at " .. when)
                if i > 1 then
                  local ax = run:teamAt(i - 1, when)
                  local bx = run:teamAt(i, when)
                  assert.is_true(near(ax - bx, P.pitch, 1e-6), what .. " out of harness")
                end
              end
              local wq = run:wagonQuad(when)
              local wx = (wq[1].x + wq[4].x) / 2
              if run.mirrored then wx = 2 * run.axis - wx end
              assert.is_true(not P.texture:IsShown() or near(middle(P.texture), wx, 1e-6), what .. " wagon shoved at "
                .. when)
            end
            -- Its alpacas step only while it moves: with no way in at all (a room with no space beyond its stop), none
            -- as it stands there either.
            local saved = P.Din
            P.Din = 0
            local f0 = select(3, run:teamAt(1, P.arrive))
            for when = P.arrive, P.stop, 0.01 do
              assert.is_true(select(3, run:teamAt(1, when)) == f0, what .. " stepped with no way in at " .. when)
            end
            P.Din = saved
            local was
            for when = P.arrive, P.gone, 1 / 240 do
              local x = run:wagonAt(when)
              local _, _, f = run:teamAt(1, when)
              if was and f ~= was[2] then
                assert.is_true(math.abs(x - was[1]) > 1e-9, what .. " stepped standing still at " .. when)
              end
              was = { x, f }
            end
            run:Release()
          end
        end
      end)
      UIParent:SetSize(1920, 1200)
      assert.is_true(ok, tostring(err))
    end)

    it("softens the haze's trailing outer edge, fading evenly to nothing before the room's edge (review 3)", function()
      shipped()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = caravan:Begin(bodyOn(side, 210, 151.2, 0.7), "Close")
        for _, when in ipairs({ 0.3, 0.45, 0.7 }) do
          run:Draw(when)
          local outer = side == "RIGHT" and run.xr or 2 * run.axis - run.xr
          local inward = side == "RIGHT" and -1 or 1
          local y = (run.yb + run.yt) / 2
          assert.is_true(hazeAt(run, outer + inward * 0.5, y) <= 0.01, side .. " hard at the outer edge at " .. when)
          local was
          for d = 0.5, 80, 1 do
            local a = hazeAt(run, outer + inward * d, y)
            if was then assert.is_true(math.abs(a - was) <= 0.01, side .. " a step at " .. d .. " in, at " .. when) end
            was = a
          end
          assert.is_true(was > 0.1, side .. " the haze inside at " .. when)
        end
        run:Release()
      end
    end)

    it("sizes the lamp at the convoy's scale on a small bag", function()
      shipped()
      local run = caravan:Begin(bodyOn("RIGHT", 210, 151.2, 0.7), "Open")
      local P = run.wagon
      assert.is_true(P.k < 1, "the convoy shrunk")
      local _, _, half = run:lampAt(0.5)
      assert.is_true(near(half, 0.94 * math.min(SHIPPED.Open.Lamp.Size * 0.7 * P.k / 2, P.W / 2), 1e-6), half)
      run:Release()
    end)

    it("never folds a canopy row over the next, Billow at its most (0.5)", function()
      local s = copy(SHIPPED)
      s.Open.Canopy.Billow = 0.5
      assert.are.same({}, caravan:Check(s, VULPERA))
      theme(s)
      for _, size in ipairs({ { 600, 400, 1 }, { 1000, 458, 1 }, { 30, 20, 1 }, { 210, 151.2, 1, 20 }, { 90, 151.2, 1, 8 } }) do
        s.Open.Canopy.Cell = size[4] or SHIPPED.Open.Canopy.Cell
        theme(s)
        local run = caravan:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Open")
        for when = s.Open.Canopy.Time[1], s.Open.Canopy.Time[2], 1 / 120 do
          -- Its slope down the cloth held under BILLOW_FOLD (0.5): a row can never pass the next.
          local ch = run.cells[1].ch
          for y = 900 - size[1], 900 - 0.5, ch / 7 do
            local _, d0 = run:billowAt(1000 + size[2] / 3, y, when)
            local _, d1 = run:billowAt(1000 + size[2] / 3, y + 0.5, when)
            assert.is_true(math.abs(d1 - d0) <= 0.5 * 0.5 * 1.05 + 1e-9, size[2] .. " steep at " .. when)
          end
          for _, c in ipairs(run.cells) do
            local q = run:canopyAt(c, when)
            if q then
              assert.is_true(q[1].y >= q[2].y - 1e-9 and q[3].y >= q[4].y - 1e-9, size[2] .. " folded at " .. when)
            end
          end
        end
        run:Release()
      end
    end)

    it("passes over a point of the screen gently: the haze's front lights no point more than 0.35 a frame at 60 and "
      .. "30 a second, full and small, both sides (narrow review 2)", function()
      shipped()
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, fps in ipairs({ 60, 30 }) do
            local run = caravan:Begin(bodyOn(side, size[1], size[2], size[3]), "Close")
            local own = run.haze.color[4]
            local y = (run.yb + run.yt) / 2
            local xs = {}
            for k = 0, 40 do
              local x = run.xl + (run.xr - run.xl) * k / 40
              table.insert(xs, run.mirrored and 2 * run.axis - x or x)
            end
            local was = {}
            for when = 0, SHIPPED.Close.Haze.Time[3], 1 / fps do
              run:Draw(when)
              for k, x in ipairs(xs) do
                local a = hazeAt(run, x, y) / own
                if was[k] then
                  assert.is_true(math.abs(a - was[k]) <= 0.35 + 1e-9, string.format("%s %s %d fps at %.3f, %.0f: %.3f to "
                    .. "%.3f", size[2], side, fps, when, x, was[k], a))
                end
                was[k] = a
              end
            end
            run:Release()
          end
        end
      end
    end)

    it("waits for the dust when it is the last to go", function()
      local s = copy(SHIPPED)
      s.Open.Dust.Life = { 3, 3 }
      theme(s)
      local panel = bodyOn("RIGHT", 1000, 458, 1)
      local run = caravan:Begin(panel, "Open")
      assert.is_true(run.clear > s.Open.Wagon.Time[2] + 3, "the dust lasts " .. run.clear)
      assert.is_true(run.clear <= caravan:ClearTime("Open", panel) + 1e-9, run.clear)
      run:Release()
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
          local run = caravan:Begin(panel, phase)
          run:Draw(phase == "Open" and 0.8 or TEST.Close.Sheet.In[2])
          fromFill(run, phase == "Open" and texturesOf(run.cells) or texturesOf(run.sheet.cells), fl, ft, 200, side .. " " .. phase)
          run:Release()
        end
      end
    end)

    it("keeps the body's own corner without a FillRect, or with one that has no rect yet", function()
      for _, side in ipairs({ "LEFT", "RIGHT" }) do
        local panel = panelOn(side)
        panel.FillRect = function() return nil end
        local run = caravan:Begin(panel, "Open")
        run:Draw(0.8)
        fromFill(run, texturesOf(run.cells), L, T, 200, side .. " nil")
        run:Release()
      end
    end)
  end)

  describe("runs", function()
    it("lingers on the layer's driver until its last part has gone, then stops it", function()
      local run = caravan:Begin(panelOn(), "Close")
      run:Linger(0.3)
      assert.is_true(caravan.living[run] == true)
      for _ = 1, math.ceil((run.clear - 0.3) / 0.01) + 2 do step(0.01) end
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)

    it("gives every texture back to the pool on Release, once", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = caravan:Begin(panelOn(), phase)
        local n = #run.taken
        local before = #caravan.pool
        run:Draw(0.7)
        run:Release()
        assert.are.equal(before + n, #caravan.pool)
        run:Release()
        assert.are.equal(before + n, #caravan.pool)
      end
    end)

    it("hands a pooled texture out with no gradient, texture coordinates or corners left from its last run", function()
      for _, first in ipairs({ "Open", "Close" }) do
        local run = caravan:Begin(panelOn(), first)
        run:Draw(0.2)
        run:Release()
        for _, phase in ipairs({ "Open", "Close" }) do
          local nxt = caravan:Begin(panelOn(), phase)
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
      s.Close.Grains.Colors = { "NoSuchColor" }
      theme(s)
      local function out()
        local pooled, n = {}, 0
        for _, t in ipairs(caravan.pool) do pooled[t] = true end
        for _, r in ipairs({ caravan:Layer():GetRegions() }) do
          if not pooled[r] then n = n + 1 end
        end
        return n
      end
      local before = out()
      assert.is_false(pcall(caravan.Begin, caravan, panelOn(), "Close"))
      assert.are.equal(before, out())
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = caravan:Begin(panel, "Close")
      run:Linger(0.3)
      local other = caravan:Begin(panelOn(), "Close")
      other:Linger(0.3)
      caravan:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(caravan.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      caravan.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = caravan:Begin(panelOn(), "Close")
      local good = caravan:Begin(panelOn(), "Close")
      bad:Linger(0.3)
      good:Linger(0.3)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(caravan.living[good] == true)
      caravan.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = caravan:Begin(panelOn(), "Close")
      run:Linger(0.3)
      caravan:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)
end)
