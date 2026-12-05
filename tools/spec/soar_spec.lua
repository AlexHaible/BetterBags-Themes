-- soar_spec.lua -- ns.Soar (themes/next/Soar.lua): a Next theme's panel opening as the window rises from the top of a
-- golden pyramid in a burst of loa light (a stepped gold pyramid rising into the lower body tier by tier, its apex
-- shrine settling on top, the Great Seal's two wheels growing in behind it and turning opposite ways, loa light bursting
-- from the shrine's doorway in a sunburst, fanning rays and a column, the window's own art rising out of the doorway cell
-- by cell to its place, the bottom rows first, the pyramid sinking away, gold motes spun up); and closing as a gilded
-- pterrordax swoops in and carries it off into the sky (its shadow sweeping over the bag, its dive and flare, its talons
-- gripping the window's top middle, the window swinging and rippling below it like a heavy tapestry as the two recede into
-- the distance, wind streaks off its wingbeats, leaves and gold flecks whirled in its wake) (Panel.Soar; the Races -
-- Zandalari Troll theme).
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Soar.lua"))("BetterBags-Themes", ns)
local soar = ns.Soar

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

-- The shipped numbers: the Races - Zandalari Troll theme's own Panel.Soar (themes/next/Zandalari.lua), with its
-- palette, art and fill.
local ZANDALARI
assert(loadfile(THEMES .. "themes/next/Zandalari.lua"))("BetterBags-Themes",
  { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\", RegisterNextTheme = function(t) ZANDALARI = t end })
local SHIPPED = ZANDALARI.Panel.Soar
local PALETTE, TEXTURES = ZANDALARI.Palette, ZANDALARI.Textures

-- The test soar: the shipped numbers with the body's art tiled every 200 (not 256), so a test of where the art lies sees
-- the tile.
local TEST = copy(SHIPPED)
TEST.Open.Rise.Tile, TEST.Close.Sheet.Tile = 200, 200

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

-- The point of a quad at its texture coordinates (u, v), found from where its corners carry their art (bilinear in the
-- art's own corners: u0/u1, v0/v1 the art's range on the quad).
local function at(t, fu, fv)
  local c, uv = corners(t), { t:GetTexCoord() }
  local us, vs = {}, {}
  for k = 1, 4 do
    us[k], vs[k] = uv[2 * k - 1], uv[2 * k]
  end
  local umin, umax = math.min(us[1], us[2], us[3], us[4]), math.max(us[1], us[2], us[3], us[4])
  local vmin, vmax = math.min(vs[1], vs[2], vs[3], vs[4]), math.max(vs[1], vs[2], vs[3], vs[4])
  local x, y = 0, 0
  for k = 1, 4 do
    local wu = umax > umin and (near(us[k], umin, 1e-9) and 1 - fu or fu) or 0.5
    local wv = vmax > vmin and (near(vs[k], vmin, 1e-9) and 1 - fv or fv) or 0.5
    x, y = x + c[k][1] * wu * wv, y + c[k][2] * wu * wv
  end
  return x, y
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

-- A tier's corners as drawn: bottom left, bottom right, top left, top right (by where they lie).
local function trap(t)
  local c = corners(t)
  table.sort(c, function(a, b) return a[2] < b[2] - 1e-9 or (math.abs(a[2] - b[2]) <= 1e-9 and a[1] < b[1]) end)
  local bl, br, tl, tr = c[1], c[2], c[3], c[4]
  if bl[1] > br[1] then bl, br = br, bl end
  if tl[1] > tr[1] then tl, tr = tr, tl end
  return bl, br, tl, tr
end

describe("ns.Soar", function()
  local savedRandom

  local function theme(spec, palette)
    UseNextTheme({ Palette = palette or PALETTE, Textures = TEXTURES, Panel = { Fill = ZANDALARI.Panel.Fill,
      Soar = spec } })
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
    return soar:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded(start)
    local seed = start or 11
    soar.Random = function()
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

  -- Every corner of every shown quad of a run within TRAVEL_SPEED (scaled) between draws dt apart.
  local function corneredSpeed(run, from, to, dt, scale, what)
    local most = soar.TRAVEL_SPEED * scale * dt + 1e-6
    local was = {}
    for when = from, to, dt do
      run:Draw(when)
      for _, t in ipairs(run.taken) do
        if t:IsShown() then
          local c = corners(t)
          local w = was[t]
          if w then
            for k = 1, 4 do
              local d = math.sqrt((c[k][1] - w[k][1]) ^ 2 + (c[k][2] - w[k][2]) ^ 2)
              assert.is_true(d <= most, string.format("%s %s at %.4f: a corner went %.0f a second", what,
                tostring(t:GetTexture()), when, d / dt))
            end
          end
          was[t] = c
        else
          was[t] = nil
        end
      end
    end
  end

  -- The sheet's top edge as drawn: its two ends (the corners carrying the art's top, v = 0 of the body, at the least
  -- and most u) and its middle.
  local function sheetTop(run)
    local lo, hi
    for _, c in ipairs(run.sheet.cells) do
      if c.texture:IsShown() and c.j == 1 then
        local cs, uv = corners(c.texture), { c.texture:GetTexCoord() }
        for k = 1, 4 do
          if near(uv[2 * k], 0, 1e-9) then
            local u = uv[2 * k - 1]
            if lo == nil or u < lo[3] then lo = { cs[k][1], cs[k][2], u } end
            if hi == nil or u > hi[3] then hi = { cs[k][1], cs[k][2], u } end
          end
        end
      end
    end
    if lo == nil then return nil end
    return (lo[1] + hi[1]) / 2, (lo[2] + hi[2]) / 2, math.sqrt((hi[1] - lo[1]) ^ 2 + (hi[2] - lo[2]) ^ 2)
  end

  -- The pterrordax's talons as drawn: Talons across and down its frame.
  local function talons(run)
    local f = run.flyer.texture
    local T2 = run.timing.Flyer.Talons or { 0.5, 0.86 }
    local x0, y0 = at(f, T2[1], 0)
    local x1, y1 = at(f, T2[1], 1)
    return x0 + (x1 - x0) * T2[2], y0 + (y1 - y0) * T2[2]
  end

  before_each(function()
    savedRandom = soar.Random
    seeded()
    soar:Init()
    theme(copy(TEST))
  end)

  after_each(function()
    soar:Init()
    soar.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Soar.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Soar)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive, after those loaded before it", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Soar.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Soar }, with.PanelEngines)
    end)

    it("keeps the family's contract", function()
      assert.are.equal(0.95, soar.BUDGET)
      assert.are.equal(0.03, soar.MIN_SPAN)
      assert.are.equal(0.12, soar.FADE_TIME)
      assert.are.equal(0.15, soar.PANEL_FADE)
      assert.are.equal(5000, soar.TRAVEL_SPEED)
      for _, name in ipairs({ "Init", "Random", "Spec", "Opens", "Closes", "OpenLock", "OpenTime", "CloseTime",
        "ClearTime", "Layer", "Begin", "ReleasePanel", "Step", "Check" }) do
        assert.are.equal("function", type(soar[name]), name)
      end
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = soar:Begin(panelOn(), phase)
        for _, name in ipairs({ "Draw", "Unfold", "Raise", "Linger", "Release" }) do
          assert.are.equal("function", type(run[name]), name)
        end
        assert.are.equal("table", type(run.taken))
        run:Release()
      end
    end)
  end)

  describe("Check", function()
    it("finds nothing wrong with the test soar, or the shipped numbers", function()
      assert.are.same({}, soar:Check(copy(TEST), ZANDALARI))
      assert.are.same({}, soar:Check(copy(SHIPPED), ZANDALARI))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(TEST)
      s.Open.Pyramid.Colour = "White"
      s.Close.Flyer.Beak = 3
      s.Close.Leaves = 4
      s.Open.Seal = "yes"
      local problems = soar:Check(s, ZANDALARI)
      assert.is_true(has(problems, "Panel.Soar.Open.Pyramid.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Soar.Close.Flyer.Beak: no such part"))
      assert.is_true(has(problems, "Panel.Soar.Close.Leaves: a table"))
      assert.is_true(has(problems, "Panel.Soar.Open.Seal: a table"))
      assert.are.same({ "Panel.Soar: a table" }, soar:Check(4))
    end)

    it("needs a Reveal inside the bank's second, a Hide, the panel faded out by it, Away long and after Reveal, the "
      .. "panel's own fades at least PANEL_FADE", function()
      local s = copy(TEST)
      s.Open.Reveal = { 0.8, 1.0 }
      s.Close.Vanish = { 0.1, 0.4 }
      s.Open.Away = { 0.9, 0.95 }
      local problems = soar:Check(s, ZANDALARI)
      assert.is_true(has(problems, "Panel.Soar.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Soar.Close.Vanish: ends by Hide"))
      assert.is_true(has(problems, "Panel.Soar.Open.Away: from no earlier than Reveal's end"))
      assert.is_true(has(problems, "Panel.Soar.Open.Away: at least 0.12 long"))
      s = copy(TEST)
      s.Open.Reveal, s.Close.Vanish = { 0.72, 0.8 }, { 0.2, 0.3 }
      s.Open.Rise.Time = { 0.34, 0.7 }
      problems = soar:Check(s, ZANDALARI)
      assert.is_true(has(problems, "Panel.Soar.Open.Reveal: at least 0.15 long"))
      assert.is_true(has(problems, "Panel.Soar.Close.Vanish: at least 0.15 long"))
      s = copy(TEST)
      s.Close.Hide = nil
      s.Open.Away = nil
      problems = soar:Check(s, ZANDALARI)
      assert.is_true(has(problems, "Panel.Soar.Close.Hide: more than nothing"))
      assert.is_true(has(problems, "Panel.Soar.Open.Away: two numbers from 0, the first earlier"))
    end)

    it("orders the open: the shrine from the pyramid's start, the light from the shrine's, the rise from the burst's and "
      .. "done by Reveal's start, the sink after the last tier lands and done by Away's end", function()
      local s = copy(TEST)
      s.Open.Shrine.Time = { -0.1, 0.2 }
      local problems = soar:Check(s, ZANDALARI)
      assert.is_true(has(problems, "Panel.Soar.Open.Shrine.Time: two numbers from 0"))
      s = copy(TEST)
      s.Open.Pyramid.Time = { 0.2, 0.42 }
      s.Open.Shrine.Time = { 0.1, 0.32 }
      s.Open.Seal.Time = { 0.05, 0.7 }
      s.Open.Burst.Time = { 0.05, 0.62 }
      s.Open.Rays.Time = { 0.05, 0.8 }
      s.Open.Column.Time = { 0.05, 0.7 }
      problems = soar:Check(s, ZANDALARI)
      assert.is_true(has(problems, "Panel.Soar.Open.Shrine.Time: from the pyramid's start"))
      for _, p in ipairs({ "Seal", "Burst", "Rays", "Column" }) do
        assert.is_true(has(problems, "Panel.Soar.Open." .. p .. ".Time: from the shrine's start"), p)
      end
      s = copy(TEST)
      s.Open.Rise.Time = { 0.3, 0.8 }
      problems = soar:Check(s, ZANDALARI)
      assert.is_true(has(problems, "Panel.Soar.Open.Rise.Time: from the burst's start"))
      assert.is_true(has(problems, "Panel.Soar.Open.Rise.Time: done by Reveal's start"))
      s = copy(TEST)
      s.Open.Pyramid.Sink = { 0.25, 1.2 }
      problems = soar:Check(s, ZANDALARI)
      assert.is_true(has(problems, "Panel.Soar.Open.Pyramid.Sink: from the last tier's landing"))
      assert.is_true(has(problems, "Panel.Soar.Open.Pyramid.Sink: done by Away's end"))
    end)

    it("holds every eased growth to PANEL_FADE or more, and a row's flight too", function()
      local s = copy(TEST)
      s.Open.Pyramid.Time = { 0, 0.1 }
      s.Open.Shrine.Time = { 0.18, 0.25 }
      s.Open.Seal.Time = { 0.25, 0.3 }
      s.Open.Burst.Time = { 0.32, 0.4 }
      s.Open.Rays.Time = { 0.32, 0.4 }
      s.Open.Column.Time = { 0.34, 0.4 }
      s.Open.Pyramid.Sink = { 0.6, 0.65 }
      s.Open.Rise.Stagger = 0.3
      local problems = soar:Check(s, ZANDALARI)
      for _, path in ipairs({ "Pyramid.Time", "Shrine.Time", "Seal.Time", "Burst.Time", "Rays.Time", "Column.Time",
        "Pyramid.Sink" }) do
        assert.is_true(has(problems, "Panel.Soar.Open." .. path .. ": at least 0.15 long"), path)
      end
      assert.is_true(has(problems, "Panel.Soar.Open.Rise.Stagger: leaves each row at least 0.15"))
    end)

    it("orders the close: the sheet up by Vanish's start over FADE_TIME, the flyer's times in order, the grab after the "
      .. "shadow's start and no earlier than Vanish's end, the swoop and the carry long enough", function()
      local s = copy(TEST)
      s.Close.Sheet.In = { 0, 0.2 }
      s.Close.Flyer.Time = { 0.05, 0.25, 1.1 }
      s.Close.Shadow.Time = { 0.26, 0.6 }
      local problems = soar:Check(s, ZANDALARI)
      assert.is_true(has(problems, "Panel.Soar.Close.Sheet.In: up by Vanish's start"))
      assert.is_true(has(problems, "Panel.Soar.Close.Flyer.Time: the grab no earlier than Vanish's end"))
      assert.is_true(has(problems, "Panel.Soar.Close.Flyer.Time: the grab after the shadow's start"))
      s = copy(TEST)
      s.Close.Sheet.In = { 0, 0.05 }
      s.Close.Flyer.Time = { 0.25, 0.32, 0.6 }
      problems = soar:Check(s, ZANDALARI)
      assert.is_true(has(problems, "Panel.Soar.Close.Sheet.In: at least 0.12 long"))
      assert.is_true(has(problems, "Panel.Soar.Close.Flyer.Time: the swoop at least 0.15 long"))
      assert.is_true(has(problems, "Panel.Soar.Close.Flyer.Time: the carry at least 0.39 long"))
      for _, bad in ipairs({ { 0.3, 0.2, 1 }, { 0.05, 0.32 }, { -0.1, 0.32, 1 }, { 0.05, 0.32, 0.32 } }) do
        s = copy(TEST)
        s.Close.Flyer.Time = bad
        assert.is_true(has(soar:Check(s, ZANDALARI), "Panel.Soar.Close.Flyer.Time: three numbers from 0, each later"))
      end
    end)

    it("needs what a run needs of each part, and art for every part it draws", function()
      local s = copy(TEST)
      s.Open.Pyramid.Texture, s.Open.Pyramid.Tiers = nil, nil
      s.Open.Shrine.Size = nil
      s.Open.Seal.Textures = nil
      s.Open.Burst.Size = nil
      s.Open.Rays.Length = nil
      s.Open.Column.Width = nil
      s.Open.Rise.Cell = nil
      s.Open.Motes.Life = nil
      s.Close.Shadow.Time = nil
      s.Close.Flyer.FrameRate = nil
      s.Close.Sheet.In = nil
      s.Close.Gust.Length = nil
      s.Close.Leaves.Size = nil
      local problems = soar:Check(s, ZANDALARI)
      for _, path in ipairs({ "Open.Pyramid.Texture", "Open.Pyramid.Tiers", "Open.Shrine.Size", "Open.Seal.Textures",
        "Open.Burst.Size", "Open.Rays.Length", "Open.Column.Width", "Open.Rise.Cell", "Open.Motes.Life",
        "Close.Shadow.Time", "Close.Flyer.FrameRate", "Close.Sheet.In", "Close.Gust.Length", "Close.Leaves.Size" }) do
        assert.is_true(has(problems, "Panel.Soar." .. path .. ": "), path)
      end
      s = copy(TEST)
      s.Open.Motes.Textures, s.Close.Leaves.Textures = nil, nil
      problems = soar:Check(s, ZANDALARI)
      assert.is_true(has(problems, "Panel.Soar.Open.Motes.Textures: a texture or a list of them"))
      assert.is_true(has(problems, "Panel.Soar.Close.Leaves.Textures: a texture or a list of them"))
      s.Open.Motes.Texture, s.Close.Leaves.Texture = "ZandalariMote", "ZandalariLeaf"
      assert.are.same({}, soar:Check(s, ZANDALARI))
    end)

    it("refuses what the runtime cannot run: counts, shares, points, corners, sizes out of range", function()
      local s = copy(TEST)
      s.Open.Pyramid.Tiers = 7
      s.Open.Pyramid.Base = 1.2
      s.Open.Pyramid.Height = 0.7
      s.Open.Shrine.Door = { 0.5, 1.4 }
      s.Open.Shrine.Base = { -0.1, 1 }
      s.Open.Seal.Size = 0
      s.Open.Burst.Size = { 360, 40 }
      s.Open.Rays.Root = { 2, 0 }
      s.Open.Rise.Stagger = -0.1
      s.Close.Flyer.From = "BOTTOMOUTER"
      s.Close.Flyer.Talons = { 0.5 }
      s.Close.Flyer.Frames = 0
      s.Close.Sheet.Recede = 0
      s.Close.Sheet.Tilt = 1
      s.Close.Sheet.Sway = 0.9
      s.Close.Sheet.Cell = 0
      s.Close.Gust.Count = 1.5
      local problems = soar:Check(s, ZANDALARI)
      for _, path in ipairs({ "Open.Pyramid.Tiers", "Open.Pyramid.Base", "Open.Pyramid.Height", "Open.Shrine.Door",
        "Open.Shrine.Base", "Open.Seal.Size", "Open.Burst.Size", "Open.Rays.Root", "Open.Rise.Stagger",
        "Close.Flyer.From", "Close.Flyer.Talons", "Close.Flyer.Frames", "Close.Sheet.Recede", "Close.Sheet.Tilt",
        "Close.Sheet.Sway", "Close.Sheet.Cell", "Close.Gust.Count" }) do
        assert.is_true(has(problems, "Panel.Soar." .. path .. ": "), path)
      end
      s = copy(TEST)
      s.Open.Pyramid.Tiers = 2
      assert.is_true(has(soar:Check(s, ZANDALARI), "Panel.Soar.Open.Pyramid.Tiers: from 3 to 6"))
      s.Open.Pyramid.Tiers = 6
      s.Close.Flyer.From = "TOPINNER"
      assert.are.same({}, soar:Check(s, ZANDALARI))
    end)

    it("names a colour or texture its theme does not have, every one a part names, in lists too (Troll review 3)",
      function()
      local s = copy(TEST)
      s.Open.Pyramid.Top, s.Open.Rise.Tint, s.Open.Burst.Color = "NoTop", "Nope", "Nope2"
      s.Open.Seal.Textures = { "ZandalariSeal", "NoInner" }
      s.Open.Seal.Colors = { "White", "Nope3" }
      s.Open.Motes.Textures = { "ZandalariMote", "NoGlint" }
      s.Close.Leaves.Colors = { "Nope4" }
      s.Close.Flyer.Color = "Nope5"
      s.Close.Shadow.Texture = "NoShadow"
      s.Close.Gust.Color = "Nope6"
      local problems = soar:Check(s, ZANDALARI)
      for _, want in ipairs({ "Open.Pyramid.Top: no texture named NoTop", "Open.Rise.Tint: no color named Nope",
        "Open.Burst.Color: no color named Nope2", "Open.Seal.Textures: no texture named NoInner",
        "Open.Seal.Colors: no color named Nope3", "Open.Motes.Textures: no texture named NoGlint",
        "Close.Leaves.Colors: no color named Nope4", "Close.Flyer.Color: no color named Nope5",
        "Close.Shadow.Texture: no texture named NoShadow", "Close.Gust.Color: no color named Nope6" }) do
        assert.is_true(has(problems, "Panel.Soar." .. want), want)
      end
      s = copy(TEST)
      s.Open.Burst.Color, s.Open.Pyramid.Top, s.Close.Flyer.Texture = { 1, 0, 0, 1 }, "Interface\\t.png", 12345
      assert.are.same({}, soar:Check(s, ZANDALARI))
      assert.is_true(has(soar:Check(copy(SHIPPED), { Palette = {}, Textures = {} }),
        "Panel.Soar.Open.Pyramid.Texture: no texture named ZandalariTier"))
      -- What Check refuses, Begin cannot draw.
      s = copy(TEST)
      s.Close.Leaves.Colors = { "Nope" }
      theme(s)
      assert.is_false(pcall(soar.Begin, soar, panelOn(), "Close"))
    end)

    it("names a colour or texture as BetterBags resolves it: the theme's own, else what it inherits from Default",
      function()
      local raw = { Palette = {}, Textures = {} }
      local only = { Open = { Reveal = { 0.72, 0.92 }, Away = { 0.92, 1.1 },
        Pyramid = { Texture = "Glow", Color = "White", Tiers = 4, Base = 0.8, Height = 0.3, Time = { 0, 0.3 } } } }
      local problems = soar:Check(only, raw)
      assert.is_false(has(problems, "Open.Pyramid.Color"))
      assert.is_false(has(problems, "Open.Pyramid.Texture"))
      only.Open.Pyramid.Color = "NoSuchColour"
      assert.is_true(has(soar:Check(only, raw), "Panel.Soar.Open.Pyramid.Color: no color named NoSuchColour"))
    end)

    it("caps what a run makes, each part", function()
      local s = copy(TEST)
      s.Open.Rays.Count = soar.MAX_RAYS + 1
      s.Open.Motes.Count = soar.MAX_MOTES + 1
      s.Close.Gust.Count = soar.MAX_GUSTS + 1
      s.Close.Leaves.Count = soar.MAX_LEAVES + 1
      local problems = soar:Check(s, ZANDALARI)
      for _, want in ipairs({ "Open.Rays.Count: at most " .. soar.MAX_RAYS,
        "Open.Motes.Count: at most " .. soar.MAX_MOTES, "Close.Gust.Count: at most " .. soar.MAX_GUSTS,
        "Close.Leaves.Count: at most " .. soar.MAX_LEAVES }) do
        assert.is_true(has(problems, "Panel.Soar." .. want), want)
      end
      assert.are.equal(48, soar.MAX_RISE)
      assert.are.equal(32, soar.MAX_SHEET)
    end)

    it("takes fewer textures than the cost ceiling for any data Check takes, by construction: the open under 100, the "
      .. "close under 164", function()
      -- Every tier a face and a tread, the shrine, two seal wheels, the burst, the column; the rays, the rising cells and
      -- the motes at their caps.
      assert.is_true(soar.OPEN_PARTS + soar.MAX_RISE + soar.MAX_RAYS + soar.MAX_MOTES < 100)
      assert.is_true(soar.CLOSE_PARTS + soar.MAX_SHEET + soar.MAX_GUSTS + soar.MAX_LEAVES < 164)
      local s = copy(SHIPPED)
      s.Open.Pyramid.Tiers, s.Open.Rays.Count, s.Open.Motes.Count = 6, soar.MAX_RAYS, soar.MAX_MOTES
      s.Open.Rise.Cell, s.Close.Sheet.Cell = 5, 5
      s.Close.Gust.Count, s.Close.Leaves.Count = soar.MAX_GUSTS, soar.MAX_LEAVES
      assert.are.same({}, soar:Check(s, ZANDALARI))
      theme(s)
      for _, size in ipairs({ { 800, 900, 0.75 }, { 1000, 458, 1 }, { 210, 151.2, 0.7 }, { 1400, 2000, 1 },
        { 1000, 30, 1 } }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = soar:Begin(bodyOn("RIGHT", size[1] * size[3], size[2] * size[3], size[3]), phase)
          local cap = phase == "Open" and 100 or 164
          assert.is_true(#run.taken < cap, string.format("%s %s x %s takes %d", phase, size[2], size[1], #run.taken))
          run:Release()
        end
      end
    end)

    it("needs the part each part belongs to", function()
      local s = copy(TEST)
      s.Open.Pyramid, s.Close.Flyer = nil, nil
      local problems = soar:Check(s, ZANDALARI)
      for _, want in ipairs({ "Open.Shrine: needs Pyramid", "Close.Sheet: needs Flyer", "Close.Shadow: needs Flyer",
        "Close.Gust: needs Flyer", "Close.Leaves: needs Flyer" }) do
        assert.is_true(has(problems, "Panel.Soar." .. want), want)
      end
      s = copy(TEST)
      s.Open.Shrine, s.Open.Burst, s.Close.Sheet = nil, nil, nil
      problems = soar:Check(s, ZANDALARI)
      for _, want in ipairs({ "Open.Seal: needs Shrine", "Open.Rays: needs Shrine", "Open.Column: needs Shrine",
        "Open.Rise: needs Shrine", "Open.Motes: needs Burst", "Close.Flyer: needs Sheet" }) do
        assert.is_true(has(problems, "Panel.Soar." .. want), want)
      end
      assert.are.same({}, soar:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3,
        Vanish = { 0, 0.3 } } }, ZANDALARI))
      s = copy(TEST)
      s.Open.Seal, s.Open.Rays, s.Open.Column, s.Open.Motes = nil, nil, nil, nil
      s.Close.Shadow, s.Close.Gust, s.Close.Leaves = nil, nil, nil
      assert.are.same({}, soar:Check(s, ZANDALARI))
    end)

    it("needs every window and life long enough, and numbers that are finite", function()
      local s = copy(TEST)
      s.Close.Gust.Time = { 0.3, 0.31 }
      s.Close.Shadow.Time = { 0, 0.2 }
      local problems = soar:Check(s, ZANDALARI)
      assert.is_true(has(problems, "Panel.Soar.Close.Gust.Time: at least 0.03 long"))
      assert.is_true(has(problems, "Panel.Soar.Close.Shadow.Time: at least 0.24 long"))
      s = copy(TEST)
      s.Open.Motes.Life = 0.05
      s.Close.Leaves.Life = { 0.2, 0.3 }
      problems = soar:Check(s, ZANDALARI)
      assert.is_true(has(problems, "Panel.Soar.Open.Motes.Life: at least 0.24 long"))
      assert.is_true(has(problems, "Panel.Soar.Close.Leaves.Life: at least 0.24 long"))
      s = copy(TEST)
      s.Open.Shrine.Size = math.huge
      s.Close.Sheet.Sway = 0 / 0
      s.Close.Gust.Time = { 0.3, math.huge }
      s.Open.Column.Width = -math.huge
      problems = soar:Check(s, ZANDALARI)
      for _, path in ipairs({ "Open.Shrine.Size", "Close.Sheet.Sway", "Close.Gust.Time", "Open.Column.Width" }) do
        assert.is_true(has(problems, "Panel.Soar." .. path), path)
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
      each(SHIPPED, soar.KEYS, "Soar")
      each(O, soar.OPEN_KEYS, "Open")
      for _, n in ipairs({ "Pyramid", "Shrine", "Seal", "Burst", "Rays", "Column", "Rise", "Motes" }) do
        each(O[n], soar[n:upper() .. "_KEYS"], n)
      end
      each(C, soar.CLOSE_KEYS, "Close")
      for _, n in ipairs({ "Shadow", "Flyer", "Sheet", "Gust", "Leaves" }) do
        each(C[n], soar[n:upper() .. "_KEYS"], n)
      end
      local named = {
        { soar.OPEN_KEYS, { "Reveal", "Away", "Margin", "Pyramid", "Shrine", "Seal", "Burst", "Rays", "Column", "Rise",
          "Motes" } },
        { soar.PYRAMID_KEYS, { "Texture", "Top", "Color", "Tiers", "Base", "Height", "Time", "Stagger" } },
        { soar.SHRINE_KEYS, { "Texture", "Color", "Size", "Time" } },
        { soar.SEAL_KEYS, { "Textures", "Colors", "Size", "Spin", "Time" } },
        { soar.BURST_KEYS, { "Texture", "Color", "Size", "Time" } },
        { soar.RAYS_KEYS, { "Texture", "Color", "Count", "Length", "Width", "Spin", "Time" } },
        { soar.COLUMN_KEYS, { "Texture", "Color", "Width", "Time" } },
        { soar.RISE_KEYS, { "Texture", "Tile", "Cell", "Time", "Stagger", "Tint" } },
        { soar.MOTES_KEYS, { "Texture", "Colors", "Count", "Size", "Life", "Rise" } },
        { soar.CLOSE_KEYS, { "Hide", "Vanish", "Margin", "Shadow", "Flyer", "Sheet", "Gust", "Leaves" } },
        { soar.SHADOW_KEYS, { "Texture", "Color", "Size", "Time" } },
        { soar.FLYER_KEYS, { "Texture", "Color", "Size", "Frames", "FrameRate", "Talons", "From", "Time" } },
        { soar.SHEET_KEYS, { "Texture", "Tile", "Cell", "In", "Sway", "Recede", "Tilt" } },
        { soar.GUST_KEYS, { "Texture", "Color", "Count", "Length", "Time" } },
        { soar.LEAVES_KEYS, { "Texture", "Textures", "Colors", "Count", "Size", "Life" } },
      }
      for _, n in ipairs(named) do
        for _, k in ipairs(n[2]) do assert.is_true(n[1][k] == true, k) end
      end
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(soar:Spec())
      assert.is_false(soar:Opens())
      assert.is_false(soar:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.is_true(soar:Opens() and soar:Closes())
      assert.are.equal(0.92, soar:OpenTime())
      assert.are.equal(0.92, soar:OpenLock())
      assert.are.equal(0.3, soar:CloseTime())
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
              local run = soar:Begin(panel, phase)
              local bound = soar:ClearTime(phase, panel)
              assert.is_true(run.clear <= bound + 1e-9, string.format("%s %s %s %s x %s: lingers %.3f past %.3f", which,
                phase, seed, size[2], size[1], run.clear, bound))
              assert.is_true(bound <= run.clear + 1.5, string.format("%s %s %s: %.3f for %.3f", which, phase, size[2],
                bound, run.clear))
              if size[1] <= UIParent:GetHeight() and size[2] <= UIParent:GetWidth() then
                assert.is_true(run.clear <= soar:ClearTime(phase) + 1e-9, which .. " " .. phase .. " no body "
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
      assert.is_true(near(soar:ClearTime("Open"), 0.5))
      assert.is_true(near(soar:ClearTime("Close"), 0.3))
      -- The carry ending last of all: the bound waits for it.
      s = copy(TEST)
      s.Close.Flyer.Time = { 0.05, 0.32, 4 }
      theme(s)
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        local panel = bodyOn("RIGHT", size[1], size[2], size[3])
        local run = soar:Begin(panel, "Close")
        assert.is_true(run.clear >= 4, run.clear)
        assert.is_true(run.clear <= soar:ClearTime("Close", panel) + 1e-9)
        run:Release()
      end
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels and Hunt's, taking no mouse", function()
      local layer = soar:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(57, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = soar:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(soar:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("rising from the top of a golden pyramid in a burst of loa light", function()
    it("shows the panel over its Reveal, none before", function()
      local run = soar:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.5))
      assert.are.equal(0, run:Unfold(0.72))
      assert.is_true(near(run:Unfold(0.82), smoothstep(0.72, 0.92, 0.82)))
      assert.are.equal(1, run:Unfold(0.92))
      run:Release()
    end)

    it("raises a stepped pyramid of Tiers trapezoids centred on the body, each narrower, into the lower body", function()
      local run = soar:Begin(panelOn(), "Open")
      local P = TEST.Open.Pyramid
      assert.are.equal(P.Tiers, #run.tiers)
      run:Draw(0.5)
      local h, w = 600, 400
      local lastTop
      for i, tier in ipairs(run.tiers) do
        local f = tier.face
        assert.is_true(f:IsShown(), "tier " .. i)
        local bl, br, tl, tr = trap(f)
        local blx, bly, brx, tlx, tly, trx = bl[1], bl[2], br[1], tl[1], tl[2], tr[1]
        -- The tier's face: its art's u runs across it, v down it; centred on the body's middle.
        local lo, hi = math.min(blx, brx), math.max(blx, brx)
        local tlo, thi = math.min(tlx, trx), math.max(tlx, trx)
        assert.is_true(near((lo + hi) / 2, L + w / 2, 1e-6), "centred " .. i)
        assert.is_true(near((tlo + thi) / 2, L + w / 2, 1e-6), "centred top " .. i)
        assert.is_true(thi - tlo < hi - lo - 1e-6, "narrower at its top " .. i)
        -- Resting on the one below; the whole Height share of the body tall, from its bottom.
        assert.is_true(near(bly, T - h + (i - 1) * P.Height * h / P.Tiers, 1e-6), "rests " .. i)
        assert.is_true(near(tly, T - h + i * P.Height * h / P.Tiers, 1e-6), "top " .. i)
        if lastTop then
          assert.is_true(hi - lo < lastTop - 1e-6, "narrower than the tier under it " .. i)
        end
        lastTop = thi - tlo
        if i == 1 then
          assert.is_true(near(hi - lo, P.Base * w, 1e-6), "the base " .. i)
        end
        assert.is_true(tier.tread:IsShown(), "tread " .. i)
      end
      run:Release()
    end)

    it("raises each tier from below the body, the bottom first, within TRAVEL_SPEED, settling with no jump, fading in "
      .. "by time", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = soar:Begin(panelOn(side), "Open")
        local P = TEST.Open.Pyramid
        run:Draw(0)
        for i, tier in ipairs(run.tiers) do
          -- From below where it rests: it rises into place.
          local _, y0 = run:tierAt(i, P.Time[1] + (i - 1) * P.Stagger + 1e-4)
          local _, y1 = run:tierAt(i, 0.5)
          assert.is_true(y0 < y1 - 1, "from below " .. i)
          local born = P.Time[1] + (i - 1) * P.Stagger
          run:Draw(born)
          assert.are.equal(0, seen(tier.face))
          run:Draw(born + soar.FADE_TIME / 2)
          local half = seen(tier.face) / run:owns()[tier.face]
          assert.is_true(half > 0.2 and half < 0.8, "fading in by time " .. i .. " " .. half)
          local v = fastest(function(t)
            run:Draw(t)
            return middle(tier.face)
          end, born + 1 / 240, born + 0.4, 1 / 240)
          assert.is_true(v <= soar.TRAVEL_SPEED, "tier " .. i .. " at " .. v)
        end
        -- The bottom tier is up first.
        assert.is_true(run.tiers[1].landed <= run.tiers[#run.tiers].landed)
        smooth(run, 0, 0.6, 1 / 240, soar.TRAVEL_SPEED / 240 + 1e-6, side .. " pyramid")
        run:Release()
      end
    end)

    it("tiles each tier's art along it at the art's aspect, the art fixed to the body as it rises (no seam moving)",
      function()
      local run = soar:Begin(panelOn(), "Open")
      local P = TEST.Open.Pyramid
      local th = P.Height * 600 / P.Tiers
      for _, when in ipairs({ 0.05, 0.15, 0.4 }) do
        run:Draw(when)
        for i, tier in ipairs(run.tiers) do
          if tier.face:IsShown() then
            local c, uv = corners(tier.face), { tier.face:GetTexCoord() }
            -- Every corner's u is where it lies across the body, a repeat every TIER_ASPECT of the tier's height.
            for k = 1, 4 do
              local want = (c[k][1] - (L + 200)) / (soar.TIER_ASPECT * th)
              assert.is_true(near(uv[2 * k - 1] - 0.5, want, 1e-6), "tier " .. i .. " u at " .. when)
            end
          end
        end
      end
      run:Release()
    end)

    it("sinks the pyramid and its shrine away below where they rest over Sink, fading by time", function()
      local run = soar:Begin(panelOn(), "Open")
      local S = TEST.Open.Pyramid.Sink
      local _, y0 = run:tierAt(1, S[1])
      local _, y1 = run:tierAt(1, S[2] - 0.01)
      assert.is_true(y1 < y0 - 1, "sinking")
      run:Draw(S[2] - soar.FADE_TIME / 2)
      local a = seen(run.tiers[1].face) / run:owns()[run.tiers[1].face]
      assert.is_true(a > 0 and a < 0.8, "fading by time " .. a)
      run:Draw(S[2])
      for _, tier in ipairs(run.tiers) do
        assert.are.equal(0, seen(tier.face))
        assert.are.equal(0, seen(tier.tread))
      end
      assert.are.equal(0, seen(run.shrine.texture))
      run:Release()
    end)

    it("never shows a tier further back stronger than the one in front of it", function()
      local run = soar:Begin(panelOn(), "Open")
      for when = 0, 0.9, 0.01 do
        run:Draw(when)
        for i = 2, #run.tiers do
          local back = seen(run.tiers[i].face) / run:owns()[run.tiers[i].face]
          local front = seen(run.tiers[i - 1].face) / run:owns()[run.tiers[i - 1].face]
          assert.is_true(back <= front + 1e-9, string.format("tier %d at %.2f: %.3f over %.3f", i, when, back, front))
        end
      end
      run:Release()
    end)

    it("settles the shrine on the top tier's middle, its doorway where its Door is", function()
      local run = soar:Begin(panelOn(), "Open")
      local Sh = TEST.Open.Shrine
      run:Draw(0.5)
      local _, _, tl, tr = trap(run.tiers[#run.tiers].face)
      local tlx, tly, trx = tl[1], tl[2], tr[1]
      local bx, by = at(run.shrine.texture, Sh.Base[1], Sh.Base[2])
      assert.is_true(near(bx, (tlx + trx) / 2, 1e-6) and near(by, tly, 1e-6), "on the top tier")
      local dx, dy = at(run.shrine.texture, Sh.Door[1], Sh.Door[2])
      local x, y = run:doorAt(0.5)
      assert.is_true(near(dx, x, 1e-6) and near(dy, y, 1e-6), "its door")
      -- Before its time it is not there; it comes in by time.
      run:Draw(Sh.Time[1])
      assert.are.equal(0, seen(run.shrine.texture))
      run:Draw(Sh.Time[1] + soar.FADE_TIME / 2)
      local a = seen(run.shrine.texture) / run:owns()[run.shrine.texture]
      assert.is_true(a > 0.2 and a < 0.8, a)
      run:Release()
    end)

    it("grows the seal's two wheels in behind the doorway, centred on it, smoothly, turning opposite ways", function()
      local run = soar:Begin(panelOn(), "Open")
      local Se = TEST.Open.Seal
      local was
      for when = Se.Time[1], Se.Time[2], 1 / 120 do
        run:Draw(when)
        local x, y = run:doorAt(when)
        for _, t in ipairs({ run.seal.outer, run.seal.inner }) do
          if t:IsShown() then
            local mx, my = middle(t)
            if when > 0.34 then
              assert.is_true(near(mx, x, 1e-6) and near(my, y, 1e-6), "centred")
            end
          end
        end
        local sz = run:sizes(when).seal
        if was then
          assert.is_true(math.abs(sz[1] - was) <= 0.35 * sz[2] / 4 + 1e-9, "growing smoothly at " .. when)
        end
        was = sz[1]
      end
      -- Turning: the outer one way, the inner the other.
      local x, y = run:doorAt(0.5)
      run:Draw(0.45)
      local a1 = { at(run.seal.outer, 1, 0.5) }
      local b1 = { at(run.seal.inner, 1, 0.5) }
      run:Draw(0.55)
      local a2 = { at(run.seal.outer, 1, 0.5) }
      local b2 = { at(run.seal.inner, 1, 0.5) }
      local function turn(p, q)
        return math.atan2(q[2] - y, q[1] - x) - math.atan2(p[2] - y, p[1] - x)
      end
      assert.is_true(turn(a1, a2) * turn(b1, b2) < 0, "opposite ways")
      -- Gone by its end, and drawn behind the rising window.
      run:Draw(Se.Time[2])
      assert.are.equal(0, seen(run.seal.outer))
      assert.is_true(select(2, run.seal.outer:GetDrawLayer()) < select(2, run.cells[1].texture:GetDrawLayer()))
      run:Release()
    end)

    it("bursts the light from the doorway: a swelling sunburst, added as light, over everything", function()
      local run = soar:Begin(panelOn(), "Open")
      local B = TEST.Open.Burst
      local x, y = run:doorAt(0.5)
      run:Draw(B.Time[1] + 0.05)
      local small = area(run.burst.texture)
      run:Draw(B.Time[1] + 0.2)
      assert.is_true(area(run.burst.texture) > small, "swelling")
      local mx, my = middle(run.burst.texture)
      assert.is_true(near(mx, x, 1e-6) and near(my, y, 1e-6), "at the doorway")
      assert.are.equal("ADD", run.burst.texture:GetBlendMode())
      run:Draw(B.Time[2])
      assert.are.equal(0, seen(run.burst.texture))
      run:Release()
    end)

    it("fans rays of light out of the doorway, each from its Root, turning, their lengths changing smoothly", function()
      local run = soar:Begin(panelOn(), "Open")
      local R = TEST.Open.Rays
      assert.are.equal(R.Count, #run.rays)
      local was = {}
      local angles = {}
      for when = R.Time[1], R.Time[2], 1 / 120 do
        run:Draw(when)
        local x, y = run:doorAt(when)
        local sizes = run:sizes(when)
        for i, r in ipairs(run.rays) do
          if r.texture:IsShown() then
            local rx, ry = at(r.texture, R.Root[1], R.Root[2])
            assert.is_true(near(rx, x, 1e-6) and near(ry, y, 1e-6), "from the doorway")
            local sz = sizes["ray" .. i]
            if was[i] then
              assert.is_true(math.abs(sz[1] - was[i]) <= 0.35 * sz[2] / 4 + 1e-9, "length smooth " .. i)
            end
            was[i] = sz[1]
            if near(when, 0.6, 0.005) then
              local tx, ty = at(r.texture, 1, 0.5)
              angles[i] = math.atan2(ty - y, tx - x)
            end
          end
        end
      end
      -- Fanned out over the upper half and more: not all one way.
      local lo, hi = math.huge, -math.huge
      for _, a in pairs(angles) do
        lo, hi = math.min(lo, a), math.max(hi, a)
      end
      assert.is_true(hi - lo > 2, "fanned " .. hi - lo)
      run:Release()
    end)

    it("shoots a column of light up from the doorway to the body's top, inside the body grown by Margin", function()
      local run = soar:Begin(panelOn(), "Open")
      local C = TEST.Open.Column
      local x, y = run:doorAt(0.5)
      run:Draw(0.6)
      local bx, by = at(run.column.texture, 0.5, 1)
      local tx, ty = at(run.column.texture, 0.5, 0)
      assert.is_true(near(bx, x, 1e-6) and near(by, y, 1e-6), "from the doorway")
      assert.is_true(near(tx, x, 1e-6) and near(ty, T, 1e-6), "to the body's top " .. ty)
      local was
      for when = C.Time[1], C.Time[2], 1 / 120 do
        run:Draw(when)
        local sz = run:sizes(when).column
        if was then
          assert.is_true(math.abs(sz[1] - was) <= 0.35 * sz[2] / 4 + 1e-9, "growing smoothly")
        end
        was = sz[1]
      end
      run:Release()
    end)

    it("lays the rising window as the body's art in at most 48 cells tiling the body at Tile as the fill does, on both "
      .. "sides", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = soar:Begin(panelOn(side), "Open")
        assert.is_true(#run.cells <= soar.MAX_RISE and #run.cells > 1)
        run:Draw(0.8)
        local total = 0
        for _, c in ipairs(run.cells) do
          local t = c.texture
          assert.is_true(t:IsShown())
          total = total + area(t)
          -- Where it lies, its art: the body's u from its inner... from its left as drawn, v from its top, every 200.
          for k, p in ipairs(corners(t)) do
            local uv = { t:GetTexCoord() }
            assert.is_true(near(uv[2 * k - 1], (p[1] - L) / 200, 1e-6), side .. " u")
            assert.is_true(near(uv[2 * k], (T - p[2]) / 200, 1e-6), side .. " v")
          end
        end
        assert.is_true(near(total, 400 * 600, 1e-3), side .. " tiles " .. total)
        run:Release()
      end
      -- The shipped numbers tile it as the theme's fill does: the body art's file size, 256.
      local s = shipped()
      assert.are.equal(256, s.Open.Rise.Tile)
    end)

    it("bears each cell at the doorway, small and tinted toward Tint, flying up and out to its place, the bottom rows "
      .. "first, within TRAVEL_SPEED, all in by Reveal's start with no jump", function()
      local run = soar:Begin(panelOn(), "Open")
      local R = TEST.Open.Rise
      local sun = PALETTE.Sun
      for _, c in ipairs(run.cells) do
        run:Draw(c.born + 1e-4)
        local t = c.texture
        local mx, my = middle(t)
        local dx, dy = run:doorAt(c.born)
        assert.is_true(near(mx, dx, 0.5) and near(my, dy, 0.5), "born at the doorway")
        assert.is_true(area(t) < 0.1 * c.area, "small")
        local r, g = t:GetVertexColor()
        assert.is_true(near(r, sun[1], 0.02) and near(g, sun[2], 0.02), "tinted")
        assert.is_true(seen(t) < 0.05, "fading in")
        run:Draw(c.born + soar.FADE_TIME / 2)
        local a = seen(t) / run:owns()[t]
        assert.is_true(a > 0.2 and a < 0.8, "by time " .. a)
      end
      -- The bottom rows first.
      for _, a in ipairs(run.cells) do
        for _, b in ipairs(run.cells) do
          if a.row < b.row then
            assert.is_true(a.born <= b.born + 1e-9, "bottom rows first")
          end
        end
      end
      -- Every corner within TRAVEL_SPEED; all home by Reveal's start, with no jump.
      corneredSpeed(run, R.Time[1], R.Time[2] + 0.02, 1 / 480, 1, "rise")
      run:Draw(TEST.Open.Reveal[1])
      for _, c in ipairs(run.cells) do
        assert.is_true(near(area(c.texture), c.area, 1e-6), "home")
      end
      assert.are.equal(0, run.delay)
      run:Release()
    end)

    it("bears a cell too far to fly home within TRAVEL_SPEED further along its way from the doorway (a huge body)",
      function()
      local run = soar:Begin(bodyOn("RIGHT", 3000, 2000, 1), "Open")
      local along = 0
      for _, c in ipairs(run.cells) do
        local x, y = run:doorAt(c.born)
        if not near(c.dx, x, 1e-6) or not near(c.dy, y, 1e-6) then
          along = along + 1
          -- On its own line from the doorway to its place.
          local cross = (c.mx - x) * (c.dy - y) - (c.my - y) * (c.dx - x)
          assert.is_true(math.abs(cross) <= 1e-6 * ((c.mx - x) ^ 2 + (c.my - y) ^ 2), "on its line")
        end
      end
      assert.is_true(along > 0)
      corneredSpeed(run, 0.3, run.clear, 1 / 480, 1, "huge rise")
      run:Release()
    end)

    it("spins gold motes up out of the light, faded in and out by time, their way ending inside the body grown by "
      .. "Margin", function()
      local run = soar:Begin(panelOn(), "Open")
      local M = TEST.Open.Motes
      assert.are.equal(M.Count, #run.motes)
      for _, m in ipairs(run.motes) do
        run:Draw(m.born + soar.FADE_TIME / 2)
        local a = seen(m.texture) / run:owns()[m.texture]
        assert.is_true(a > 0.2 and a <= 0.75, "in by time " .. a)
        run:Draw(m.stop)
        assert.are.equal(0, seen(m.texture))
        assert.is_true(m.vy >= 0, "spun up")
      end
      run:Release()
    end)

    it("fades the risen window over Away, the panel's own art in its place", function()
      local run = soar:Begin(panelOn(), "Open")
      local A = TEST.Open.Away
      run:Draw(A[1])
      local t = run.cells[1].texture
      assert.is_true(near(seen(t), run:owns()[t], 1e-6))
      run:Draw((A[1] + A[2]) / 2)
      assert.is_true(near(seen(t), run:owns()[t] * 0.5, 1e-6))
      run:Draw(A[2])
      assert.are.equal(0, seen(t))
      run:Release()
    end)

    it("draws the mirror image on a panel on the left of the screen", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        seeded(5)
        local right = soar:Begin(panelOn("RIGHT"), phase)
        seeded(5)
        local left = soar:Begin(panelOn("LEFT"), phase)
        for _, when in ipairs({ 0.1, 0.3, 0.5, 0.6, 0.8, 1.0 }) do
          right:Draw(when)
          left:Draw(when)
          assert.are.same(shapes(right, false), shapes(left, true, 1200), phase .. " " .. when)
        end
        right:Release()
        left:Release()
      end
    end)
  end)

  describe("carried off into the sky by a pterrordax", function()
    it("fades the panel over Vanish and hides it at Hide", function()
      local run = soar:Begin(panelOn(), "Close")
      assert.are.equal(1, run:Raise(0.1))
      assert.is_true(near(run:Raise(0.2), 1 - smoothstep(0.12, 0.3, 0.2)))
      assert.are.equal(0, run:Raise(0.3))
      run:Release()
    end)

    it("sweeps the pterrordax's shadow over the body first, growing, in and out by time", function()
      local run = soar:Begin(panelOn(), "Close")
      local S = TEST.Close.Shadow
      local t = run.shadow.texture
      run:Draw(S.Time[1])
      assert.are.equal(0, seen(t))
      run:Draw(S.Time[1] + soar.FADE_TIME / 2)
      local a = seen(t) / run:owns()[t]
      assert.is_true(a > 0.1 and a < 0.8, a)
      run:Draw(S.Time[1] + 0.08)
      local a1, x1 = area(t), middle(t)
      run:Draw(S.Time[2] - 0.08)
      local a2, x2 = area(t), middle(t)
      assert.is_true(a2 > a1, "growing")
      assert.is_true(math.abs(x2 - x1) > 20, "sweeping")
      run:Draw(S.Time[2])
      assert.are.equal(0, seen(t))
      -- Over the sheet.
      assert.is_true(select(2, t:GetDrawLayer()) > select(2, run.sheet.cells[1].texture:GetDrawLayer()))
      run:Release()
    end)

    it("lays the body's art over the panel over In as a sheet of at most 32 cells tiling it exactly at Tile, both sides",
      function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = soar:Begin(panelOn(side), "Close")
        local In = TEST.Close.Sheet.In
        assert.is_true(#run.sheet.cells <= soar.MAX_SHEET and #run.sheet.cells > 1)
        run:Draw((In[1] + In[2]) / 2)
        for _, c in ipairs(run.sheet.cells) do
          assert.is_true(near(seen(c.texture), 0.5 * run:owns()[c.texture], 1e-6), "linear over In")
        end
        run:Draw(0.2)
        local total = 0
        for _, c in ipairs(run.sheet.cells) do
          local t = c.texture
          total = total + area(t)
          for k, p in ipairs(corners(t)) do
            local uv = { t:GetTexCoord() }
            assert.is_true(near(uv[2 * k - 1], (p[1] - L) / 200, 1e-6), side .. " u")
            assert.is_true(near(uv[2 * k], (T - p[2]) / 200, 1e-6), side .. " v")
          end
        end
        assert.is_true(near(total, 400 * 600, 1e-3), side .. " tiles " .. total)
        run:Release()
      end
    end)

    it("leaves the sheet where it lies until the grab, no earlier than Vanish's end", function()
      local run = soar:Begin(panelOn(), "Close")
      local grab = TEST.Close.Flyer.Time[2]
      assert.is_true(grab >= TEST.Close.Vanish[2])
      run:Draw(0.2)
      local rest = {}
      for i, c in ipairs(run.sheet.cells) do rest[i] = corners(c.texture) end
      for when = 0.2, grab, 0.005 do
        run:Draw(when)
        for i, c in ipairs(run.sheet.cells) do
          assert.are.same(rest[i], corners(c.texture), "lying at " .. when)
        end
      end
      run:Release()
    end)

    it("brings the pterrordax in from just inside the body grown by Margin at its From corner, fading in by time",
      function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = soar:Begin(panelOn(side), "Close")
        local F = TEST.Close.Flyer
        local f = run.flyer.texture
        run:Draw(F.Time[1])
        assert.are.equal(0, seen(f))
        run:Draw(F.Time[1] + soar.FADE_TIME / 2)
        local a = seen(f) / run:owns()[f]
        assert.is_true(a > 0.2 and a < 0.8, a)
        run:Draw(F.Time[1] + 1e-3)
        local mx, my = middle(f)
        -- The top outer corner: right on a panel on the right, left on one on the left.
        if side == "RIGHT" then
          assert.is_true(mx > L + 400 - 1, side .. " " .. mx)
        else
          assert.is_true(mx < L + 1, side .. " " .. mx)
        end
        assert.is_true(my > T - 100, "high " .. my)
        within(f, L - 300, L + 700, T - 900, T + 300, side)
        run:Release()
      end
    end)

    it("flies a smooth path within TRAVEL_SPEED, with no jump in place or way, facing its way of travel, on either side",
      function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = soar:Begin(panelOn(side), "Close")
        local F = TEST.Close.Flyer
        local dt = 1 / 480
        local px, py, pvx, pvy
        local turnMost = 0
        for when = F.Time[1] + 0.01, F.Time[3] - 0.01, dt do
          run:Draw(when)
          local x, y = talons(run)
          if px then
            local vx, vy = (x - px) / dt, (y - py) / dt
            local v = math.sqrt(vx * vx + vy * vy)
            assert.is_true(v <= soar.TRAVEL_SPEED + 1e-6, side .. " at " .. when .. ": " .. v)
            if pvx and v > 200 and math.sqrt(pvx * pvx + pvy * pvy) > 200 then
              local d = math.abs(math.atan2(vx * pvy - vy * pvx, vx * pvx + vy * pvy))
              turnMost = math.max(turnMost, d)
            end
            if math.abs(vx) > 100 then
              -- Facing its way of travel: art facing right drawn running right to left while it flies left.
              assert.are.equal(vx < 0, facesLeft(run.flyer.texture), side .. " facing at " .. when)
            end
            pvx, pvy = vx, vy
          end
          px, py = x, y
        end
        -- Its way turns no more than a little a step at 480 a second: no corner in its path.
        assert.is_true(turnMost < 0.1, side .. " turned " .. turnMost)
        corneredSpeed(run, F.Time[1], F.Time[3], 1 / 480, 1, side .. " flyer")
        run:Release()
      end
    end)

    it("dives and flares: glides on its level frame down the dive, then beats, its frames changing at most FrameRate a "
      .. "second", function()
      local run = soar:Begin(panelOn(), "Close")
      local F = TEST.Close.Flyer
      local function frame()
        local uv = { run.flyer.texture:GetTexCoord() }
        local u = math.min(uv[1], uv[3], uv[5], uv[7])
        return math.floor(u * F.Frames + 0.5) + 1
      end
      run:Draw(F.Time[1] + 0.05)
      assert.are.equal(2, frame())
      local last, since = nil, nil
      local seenFrames = {}
      for when = F.Time[1] + 0.01, F.Time[3] - 0.01, 1 / 1000 do
        run:Draw(when)
        local f = frame()
        seenFrames[f] = true
        if last and f ~= last then
          if since then
            assert.is_true(when - since >= 1 / F.FrameRate - 2e-3, "a frame held " .. (when - since))
          end
          since = when
        end
        last = f
      end
      for k = 1, F.Frames do assert.is_true(seenFrames[k], "frame " .. k) end
      run:Release()
    end)

    it("grips the sheet's top middle in its talons from the grab on, with no jump", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, size in ipairs({ { 600, 400, 1 }, { 210, 151.2, 0.7 }, { 1000, 458, 1 } }) do
          local run = soar:Begin(bodyOn(side, size[1], size[2], size[3]), "Close")
          local F = TEST.Close.Flyer
          for when = F.Time[2], F.Time[3] - 0.02, 1 / 120 do
            run:Draw(when)
            local tx, ty = talons(run)
            local sx, sy = sheetTop(run)
            assert.is_true(near(tx, sx, 1e-6) and near(ty, sy, 1e-6), string.format("%s %s at %.3f: talons %.2f,%.2f "
              .. "sheet %.2f,%.2f", side, size[2], when, tx, ty, sx, sy))
          end
          -- At the grab its talons are on the body's top middle.
          run:Draw(F.Time[2])
          local tx, ty = talons(run)
          assert.is_true(near(tx, L + size[2] / 2, 1e-6) and near(ty, T, 1e-6), side .. " at the grab")
          run:Release()
        end
      end
      -- With little Margin the whole group is held in together, the talons still on the sheet.
      local s = copy(TEST)
      s.Close.Margin = 2
      theme(s)
      local run = soar:Begin(bodyOn("RIGHT", 210, 151.2, 0.7), "Close")
      local F = s.Close.Flyer
      for when = F.Time[2], F.Time[3] - 0.02, 1 / 120 do
        run:Draw(when)
        -- Its grip lowered down the sheet: the talons that far below the top middle at the group's scale.
        local tx, ty = talons(run)
        local sx, sy, top = sheetTop(run)
        assert.is_true(near(math.sqrt((tx - sx) ^ 2 + (ty - sy) ^ 2), run.flyer.grip * top / 151.2, 1e-6),
          string.format("small Margin at %.3f", when))
      end
      run:Release()
    end)

    it("holds the swing to the room beside the sheet: the shipped group never needs pulling in (its top as wide as "
      .. "its scale)", function()
      shipped()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
          local run = soar:Begin(bodyOn(side, size[1], size[2], size[3]), "Close")
          for when = run.flyer.grab, run.flyer.away - 0.01, 1 / 60 do
            run:Draw(when)
            local _, _, top = sheetTop(run)
            assert.is_true(near(top, size[2] * run:scaleAt(when), 1e-6), string.format("%s %s at %.3f: %.3f of %.3f",
              side, size[2], when, top, size[2] * run:scaleAt(when)))
          end
          run:Release()
        end
      end
      -- A narrow Margin: the swing held to the room, not pulled in.
      local s = copy(TEST)
      s.Close.Margin = 6
      theme(s)
      local run = soar:Begin(panelOn(), "Close")
      for when = run.flyer.grab, run.flyer.away - 0.01, 1 / 60 do
        run:Draw(when)
        local _, _, top = sheetTop(run)
        assert.is_true(near(top, 400 * run:scaleAt(when), 1e-6), string.format("Margin 6 at %.3f", when))
      end
      run:Release()
    end)

    it("swings the sheet below its talons like a heavy tapestry, rippling, every corner within TRAVEL_SPEED", function()
      local run = soar:Begin(panelOn(), "Close")
      local F = TEST.Close.Flyer
      -- Swinging: the sheet's foot moves to either side of below its top.
      local most, least = -math.huge, math.huge
      for when = F.Time[2], F.Time[3] - 0.15, 1 / 120 do
        run:Draw(when)
        local sx = sheetTop(run)
        local fx, n = 0, 0
        for _, c in ipairs(run.sheet.cells) do
          if c.j == run.sheet.rows then
            local x = middle(c.texture)
            fx, n = fx + x, n + 1
          end
        end
        local d = fx / n - sx
        most, least = math.max(most, d), math.min(least, d)
      end
      assert.is_true(most > 3 and least < -3, string.format("swinging %.2f %.2f", least, most))
      -- Rippling: a cell's sides no longer straight down the sheet (rows shift against each other).
      run:Draw(F.Time[2] + 0.3)
      local shifts = {}
      for _, c in ipairs(run.sheet.cells) do
        if c.i == 1 then
          local x = at(c.texture, 0, 0)
          shifts[c.j] = x
        end
      end
      local bends = 0
      for j = 2, run.sheet.rows - 1 do
        local a, b, cc = shifts[j - 1], shifts[j], shifts[j + 1]
        if a and b and cc and math.abs((a + cc) / 2 - b) > 0.05 then bends = bends + 1 end
      end
      assert.is_true(bends > 0, "rippling")
      corneredSpeed(run, F.Time[2] - 0.02, F.Time[3], 1 / 480, 1, "sheet")
      run:Release()
    end)

    it("recedes into the distance as it is carried: the sheet and the pterrordax shrink together toward Recede by "
      .. "time, never a jump, curving up toward the inner side", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = soar:Begin(panelOn(side), "Close")
        local F, Sh = TEST.Close.Flyer, TEST.Close.Sheet
        local was
        run:Draw(F.Time[2])
        local fly0 = area(run.flyer.texture)
        for when = F.Time[2], F.Time[3] - 0.02, 1 / 30 do
          run:Draw(when)
          local _, _, top = sheetTop(run)
          local k = top / 400
          if was then
            assert.is_true(k <= was + 1e-9, "never growing back")
            assert.is_true(was - k <= 0.35 + 1e-9, "no jump")
          end
          was = k
          local fk = math.sqrt(area(run.flyer.texture) / fly0)
          assert.is_true(near(fk, k, 1e-6), "the pterrordax shrinks with it " .. fk .. " " .. k)
        end
        assert.is_true(was < 1 - 0.5 * (1 - Sh.Recede), "receding " .. was)
        -- Up, and toward the inner side (the left on a panel on the right; mirrored on the left).
        run:Draw(F.Time[2])
        local x0, y0 = talons(run)
        run:Draw(F.Time[3] - 0.05)
        local x1, y1 = talons(run)
        assert.is_true(y1 > y0 + 5, side .. " up")
        if side == "RIGHT" then
          assert.is_true(x1 < x0 - 5, side .. " inner " .. x0 .. " " .. x1)
        else
          assert.is_true(x1 > x0 + 5, side .. " inner " .. x0 .. " " .. x1)
        end
        run:Release()
      end
    end)

    it("never folds the sheet or turns a cell inside out, every moment, both sides", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, size in ipairs({ { 600, 400, 1 }, { 210, 151.2, 0.7 }, { 1000, 458, 1 }, { 300, 1400, 1 } }) do
          local run = soar:Begin(bodyOn(side, size[1], size[2], size[3]), "Close")
          for when = 0, run.clear, 1 / 120 do
            run:Draw(when)
            for _, c in ipairs(run.sheet.cells) do
              if c.texture:IsShown() then
                assert.is_true(bothRound(c.texture), side .. " " .. size[2] .. " at " .. when)
                assert.is_true(area(c.texture) > 0, "not flat")
              end
            end
            -- Each cell on its own vertices still the way round it lies (drawn, quad would turn a folded one over).
            local v = run:sheetAt(when)
            for _, c in ipairs(run.sheet.cells) do
              local a, b, cc, d = v[c.j - 1][c.i - 1], v[c.j][c.i - 1], v[c.j - 1][c.i], v[c.j][c.i]
              local first = (b.x - a.x) * (cc.y - a.y) - (b.y - a.y) * (cc.x - a.x)
              local second = (cc.x - d.x) * (b.y - d.y) - (cc.y - d.y) * (b.x - d.x)
              assert.is_true(first > 0 and second > 0, string.format("%s %s folds at %.3f", side, size[2], when))
            end
          end
          run:Release()
        end
      end
    end)

    it("fades the pterrordax and the sheet together evenly by time before their way's end", function()
      local run = soar:Begin(panelOn(), "Close")
      local F = TEST.Close.Flyer
      local f = run.flyer.texture
      local c = run.sheet.cells[1].texture
      local fade = run.carryFade
      assert.is_true(fade[2] - fade[1] >= soar.FADE_TIME - 1e-9)
      assert.is_true(near(fade[2], F.Time[3]))
      run:Draw((fade[1] + fade[2]) / 2)
      assert.is_true(near(seen(f) / run:owns()[f], 0.5, 1e-6))
      assert.is_true(near(seen(c) / run:owns()[c], 0.5, 1e-6))
      run:Draw(fade[1] - 0.01)
      assert.is_true(near(seen(f) / run:owns()[f], 1, 1e-6), "whole while it acts")
      run:Draw(F.Time[3])
      assert.are.equal(0, seen(f))
      assert.are.equal(0, seen(c))
      run:Release()
    end)

    it("blows wind streaks off its wingbeats, head first, faded in and out by time inside the body grown by Margin",
      function()
      local run = soar:Begin(panelOn(), "Close")
      local G = TEST.Close.Gust
      assert.are.equal(G.Count, #run.gusts)
      for _, g in ipairs(run.gusts) do
        assert.is_true(g.born >= G.Time[1] - 1e-9 and g.born <= G.Time[2] + 1e-9)
        run:Draw(g.born)
        assert.are.equal(0, seen(g.texture))
        run:Draw(g.born + soar.FADE_TIME / 2)
        local a = seen(g.texture) / run:owns()[g.texture]
        assert.is_true(a > 0.2 and a < 0.8, a)
        run:Draw(g.stop)
        assert.are.equal(0, seen(g.texture))
        assert.are.equal("ADD", g.texture:GetBlendMode())
      end
      run:Release()
    end)

    it("whirls leaves and gold flecks loose at the grab, in its wake, faded in and out by time", function()
      local run = soar:Begin(panelOn(), "Close")
      local Lv = TEST.Close.Leaves
      local F = TEST.Close.Flyer
      assert.are.equal(Lv.Count, #run.motes)
      local arts = {}
      for _, m in ipairs(run.motes) do
        assert.is_true(m.born >= F.Time[2] - 1e-9, "from the grab")
        arts[tostring(m.texture:GetTexture())] = true
        run:Draw(m.born + soar.FADE_TIME / 2)
        local a = seen(m.texture) / run:owns()[m.texture]
        assert.is_true(a > 0.2 and a <= 0.75, a)
        run:Draw(m.stop)
        assert.are.equal(0, seen(m.texture))
      end
      local n = 0
      for _ in pairs(arts) do n = n + 1 end
      assert.are.equal(2, n)
      run:Release()
    end)

    it("draws every part at the panel's strength as it began", function()
      seeded(3)
      local full = soar:Begin(panelOn(nil, nil, 1), "Close")
      seeded(3)
      local half = soar:Begin(panelOn(nil, nil, 0.5), "Close")
      for _, when in ipairs({ 0.1, 0.5, 0.9 }) do
        full:Draw(when)
        half:Draw(when)
        for i, t in ipairs(full.taken) do
          assert.is_true(near(seen(half.taken[i]), seen(t) * 0.5, 1e-6))
        end
      end
      full:Release()
      half:Release()
    end)

    it("dives from the top inner corner with From TOPINNER, mirrored", function()
      local s = copy(TEST)
      s.Close.Flyer.From = "TOPINNER"
      theme(s)
      local run = soar:Begin(panelOn(), "Close")
      run:Draw(s.Close.Flyer.Time[1] + 1e-3)
      local mx = middle(run.flyer.texture)
      assert.is_true(mx < L + 1, mx)
      run:Draw(0.9)
      assert.is_false(facesLeft(run.flyer.texture))
      run:Release()
    end)
  end)

  describe("on the screen", function()
    -- A full bag: its body the screen's height against its edge (BetterBags next/panel.lua panelProto:BodyRect).
    local SW, SH = 1920, 1200
    local function full(side)
      local left = side == "LEFT" and 0 or SW - 458
      return { side = side, BodyRect = function() return left, SH, SH, 458, 1 end }
    end

    local function onScreen(run, what)
      for _, t in ipairs(run.taken) do
        if t:IsShown() then
          within(t, 0, SW, 0, SH, what)
        end
      end
    end

    it("draws nothing off the screen: a full bag on either side, both phases, and a small bag in a corner", function()
      shipped()
      local panels = { full("RIGHT"), full("LEFT"),
        { side = "RIGHT", BodyRect = function() return SW - 151.2 - 10, SH - 10, 210, 151.2, 0.7 end },
        { side = "LEFT", BodyRect = function() return 10, 220, 210, 151.2, 0.7 end } }
      for n, panel in ipairs(panels) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = soar:Begin(panel, phase)
          for when = 0, run.clear, 0.01 do
            run:Draw(when)
            onScreen(run, n .. " " .. phase .. " " .. when)
          end
          run:Release()
        end
      end
    end)

    it("shows the whole pterrordax on a full bag from the grab until it fades, big, its talons on the sheet", function()
      shipped()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = soar:Begin(full(side), "Close")
        local F = run.flyer
        assert.is_true(F.S >= 200, side .. " " .. F.S)
        assert.is_true(F.grip > 0, "the grab lowered")
        for when = F.grab, run.carryFade[1], 1 / 60 do
          run:Draw(when)
          local f = F.texture
          assert.is_true(f:IsShown() and seen(f) > 0.5 * run:owns()[f], side .. " seen at " .. when)
          within(f, 0, SW, 0, SH, side .. " flyer at " .. when)
          -- Its talons on the sheet's middle line, the grip below its top by the grip at the group's scale.
          local tx, ty = talons(run)
          local sx, sy, top = sheetTop(run)
          local k = top / 458
          assert.is_true(near(math.sqrt((tx - sx) ^ 2 + (ty - sy) ^ 2), F.grip * k, 1e-6), side .. " grip at " .. when)
        end
        -- Climbing and receding toward the inner side.
        run:Draw(F.grab)
        local x0, y0 = talons(run)
        run:Draw(run.carryFade[1])
        local x1, y1 = talons(run)
        assert.is_true(y1 > y0 + 30, side .. " up " .. y1 - y0)
        assert.is_true(side == "RIGHT" and x1 < x0 - 30 or side == "LEFT" and x1 > x0 + 30, side .. " inner")
        run:Release()
      end
    end)

    it("brings every rising cell home by Reveal's start for every body, scale and screen, never shifting Reveal or "
      .. "Away: a cell too far to fly home in time is born further along its way, fading in there (Review A1)", function()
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
          local run = soar:Begin({ side = side, BodyRect = function() return left, height, h, w, scale end }, "Open")
          assert.are.equal(R[2], soar:OpenTime(), what)
          assert.are.same({ A[1], A[2] }, run.away, what)
          for _, when in ipairs({ R[1], (R[1] + R[2]) / 2, R[2] }) do
            assert.is_true(near(run:Draw(when), smoothstep(R[1], R[2], when), 1e-9), what .. " Reveal as given")
          end
          for _, cell in ipairs(run.cells) do
            local q = run:cellAt(cell, R[1])
            for n = 1, 4 do
              assert.is_true(near(q[n].x, cell.v[n].x, 1e-6) and near(q[n].y, cell.v[n].y, 1e-6),
                what .. ": a cell in flight at Reveal's start")
            end
            -- Born where it is, unseen, fading in by time.
            run:Draw(cell.born)
            assert.are.equal(0, seen(cell.texture), what)
            run:Draw(cell.born + soar.FADE_TIME / 2)
            local a = seen(cell.texture) / run:owns()[cell.texture]
            assert.is_true(a > 0.2 and a < 0.8, what .. " in by time " .. a)
          end
          for _, cell in ipairs(run.cells) do
            local speed = fastest(function(t)
              local q = run:cellAt(cell, t)
              return q[1].x, q[1].y
            end, cell.born, cell.born + cell.dur, 1 / 960)
            assert.is_true(speed <= soar.TRAVEL_SPEED * scale + 1e-6, what .. " a corner at " .. speed)
          end
          run:Release()
        end
      end)
      UIParent:SetSize(1920, 1200)
      assert.is_true(ok, tostring(err))
    end)
    it("holds the pterrordax's turn and the sheet's ripple to their shares of TRAVEL_SPEED where they would pass it: a "
      .. "short swoop, a huge body", function()
      local s = copy(SHIPPED)
      s.Close.Flyer.Time = { 0.27, 0.42, 1.25 }
      assert.are.same({}, soar:Check(s, ZANDALARI))
      theme(s)
      local run = soar:Begin(bodyOn("RIGHT", 1000, 458, 1), "Close")
      assert.is_true(run.flyer.pitchScale < 1, "the turn bound binds")
      corneredSpeed(run, s.Close.Flyer.Time[1], s.Close.Flyer.Time[2] + 0.2, 0.0005, 1, "short swoop")
      run:Release()
      shipped()
      run = soar:Begin(bodyOn("RIGHT", 3000, 4000, 1), "Close")
      assert.is_true(run.flyer.ripple < soar.RIPPLE * 3000, "the ripple bound binds")
      corneredSpeed(run, run.flyer.grab, run.flyer.away, 0.0005, 1, "huge sheet")
      run:Release()
    end)

    it("recedes along a perspective curve: the group's size as one over its distance", function()
      local run = soar:Begin(panelOn(), "Close")
      local F = run.flyer
      for when = F.grab, F.away, 0.05 do
        local k = run:scaleAt(when)
        local z = smoothstep(F.grab, F.grab + F.recedeT, when)
        assert.is_true(near(1 / k - 1, (1 / F.recede - 1) * z, 1e-9), "at " .. when)
      end
      run:Release()
    end)

    it("casts a shadow that reads on the dark stone: strong, and at least a third of the body across", function()
      shipped()
      local run = soar:Begin(full("RIGHT"), "Close")
      local Sd = SHIPPED.Close.Shadow
      run:Draw((Sd.Time[1] + Sd.Time[2]) / 2)
      local t = run.shadow.texture
      assert.is_true(seen(t) >= 0.8, seen(t))
      local c = corners(t)
      assert.is_true(math.abs(c[3][1] - c[1][1]) >= 458 / 3)
      run:Release()
    end)
  end)

  describe("the shipped numbers", function()
    it("Check clean, drawing the rising window and the sheet at the body art's file size, as the fill tiles it",
      function()
      local s = shipped()
      assert.are.same({}, soar:Check(s, ZANDALARI))
      assert.are.equal(256, s.Open.Rise.Tile)
      assert.are.equal(256, s.Close.Sheet.Tile)
    end)

    it("raise every cell home without drawing it out on a full bag and a small one: all in by Reveal's start", function()
      shipped()
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          local run = soar:Begin(bodyOn(side, size[1], size[2], size[3]), "Open")
          assert.are.equal(0, run.delay, size[2])
          run:Release()
        end
      end
    end)

    it("draw a big pterrordax, clearly seen on a small bag too", function()
      shipped()
      for _, size in ipairs({ { 1000, 458, 1, 190 }, { 210, 151.2, 0.7, 130 } }) do
        local run = soar:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Close")
        assert.is_true(run.flyer.S >= size[4], size[2] .. " " .. run.flyer.S)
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
                local run = soar:Begin(bodyOn(side, size[1], size[2], size[3]), phase)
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
              local run = soar:Begin(bodyOn(side, size[1], size[2], size[3]), phase)
              local m = s[phase].Margin * size[3]
              local what = string.format("%s %s %s m %s", size[2], side, phase, tostring(margin))
              for when = 0, run.clear, 0.01 do
                run:Draw(when)
                inside(run, size[1], size[2], m, what .. " " .. when)
              end
              if not margin then
                smooth(run, 0, run.clear, 0.002, soar.TRAVEL_SPEED * size[3] * 0.002 + 1e-6, what)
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
          local run = soar:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), phase)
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
          local run = soar:Begin(bodyOn("RIGHT", 1000, 458), phase)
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
        soar:Init()
        local clock = os.clock()
        for _ = 1, 20 do
          local run = soar:Begin(bodyOn("RIGHT", 1000, 458), phase)
          run:Release()
        end
        times[phase] = (os.clock() - clock) / 20 * 1000
      end
      print(string.format("Begin on 458 x 1000: open %.2f ms, close %.2f ms", times.Open, times.Close))
      assert.is_true(times.Open < 3 and times.Close < 3)
    end)

    it("take odd numbers Check takes without error, smoothly, inside the body grown by Margin, a body of nothing too",
      function()
      local cases = {
        function(s)
          s.Open.Seal, s.Open.Rays, s.Open.Column, s.Open.Motes = nil, nil, nil, nil
          s.Close.Shadow, s.Close.Gust, s.Close.Leaves = nil, nil, nil
        end,
        function(s)
          s.Open.Rays.Count, s.Open.Motes.Count, s.Close.Gust.Count, s.Close.Leaves.Count = 0, 0, 0, 0
          s.Open.Pyramid.Stagger, s.Open.Rise.Stagger, s.Close.Sheet.Sway, s.Close.Sheet.Tilt = 0, 0, 0, 0
        end,
        function(s)
          s.Open.Margin, s.Close.Margin = 0, 0
        end,
        function(s)
          s.Open.Pyramid.Tiers, s.Open.Pyramid.Base, s.Open.Pyramid.Height = 6, 1, 0.6
          s.Open.Shrine.Size, s.Open.Seal.Size, s.Open.Burst.Size = 600, 1, { 600, 2000 }
          s.Open.Rays.Length, s.Open.Rays.Width, s.Open.Rays.Spin = { 900, 3000 }, 200, 3
          s.Open.Column.Width = 900
          s.Close.Flyer.Size, s.Close.Shadow.Size, s.Close.Gust.Length = 900, 900, 900
          s.Close.Sheet.Sway, s.Close.Sheet.Recede, s.Close.Sheet.Tilt = 0.6, 1, 0.9
          s.Close.Flyer.FrameRate = 60
        end,
        function(s)
          s.Open.Rise.Cell, s.Close.Sheet.Cell = 4, 4
          s.Open.Seal.Spin = 30
          s.Open.Motes.Rise = 40000
          s.Close.Sheet.Recede = 0.01
          s.Close.Flyer.From = "TOPINNER"
        end,
      }
      for n, change in ipairs(cases) do
        local s = copy(SHIPPED)
        change(s)
        assert.are.same({}, soar:Check(s, ZANDALARI), n)
        theme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 30, 20, 1 }, { 0, 400, 1 }, { 600, 0, 1 }, { 0, 0, 1 } }) do
          local h, w, sc = size[1], size[2], size[3]
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            for _, phase in ipairs({ "Open", "Close" }) do
              local run = soar:Begin(bodyOn(side, h, w, sc), phase)
              local margin = (s[phase].Margin or 0) * sc
              for when = 0, run.clear, 0.02 do
                run:Draw(when)
                inside(run, h, w, margin, n .. " " .. w .. "x" .. h .. " " .. side .. " " .. phase .. " " .. when)
              end
              if w > 100 and h > 100 and side == "RIGHT" then
                smooth(run, 0, run.clear, 0.002, soar.TRAVEL_SPEED * sc * 0.002 + 1e-6, n .. " " .. phase)
              end
              run:Release()
            end
          end
        end
      end
    end)

    it("finishes a lattice on a body so small its area is nothing, with a Cell smaller still, all finite", function()
      local s = copy(SHIPPED)
      s.Open.Rise.Cell, s.Close.Sheet.Cell = 1e-300, 1e-300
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
          local run = soar:Begin(bodyOn("RIGHT", 1e-162, 1e-162, 1), phase)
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
          local run = soar:Begin(panel, phase)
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
        local run = soar:Begin(panel, "Open")
        run:Draw(0.8)
        fromFill(run, texturesOf(run.cells), L, T, 200, side .. " nil")
        run:Release()
      end
    end)
  end)

  describe("runs", function()
    it("lingers on the layer's driver until its last part has gone, then stops it", function()
      local run = soar:Begin(panelOn(), "Close")
      run:Linger(0.3)
      assert.is_true(soar.living[run] == true)
      for _ = 1, math.ceil((run.clear - 0.3) / 0.01) + 2 do step(0.01) end
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)

    it("gives every texture back to the pool on Release, once", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = soar:Begin(panelOn(), phase)
        local n = #run.taken
        local before = #soar.pool
        run:Draw(0.7)
        run:Release()
        assert.are.equal(before + n, #soar.pool)
        run:Release()
        assert.are.equal(before + n, #soar.pool)
      end
    end)

    it("hands a pooled texture out with no gradient, texture coordinates or corners left from its last run", function()
      for _, first in ipairs({ "Open", "Close" }) do
        local run = soar:Begin(panelOn(), first)
        run:Draw(0.7)
        for _, t in ipairs(run.taken) do
          t:SetGradient("HORIZONTAL", { r = 1, g = 1, b = 1, a = 1 }, { r = 1, g = 1, b = 1, a = 0 })
        end
        run:Release()
        for _, phase in ipairs({ "Open", "Close" }) do
          local nxt = soar:Begin(panelOn(), phase)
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
      s.Close.Leaves.Colors = { "NoSuchColor" }
      theme(s)
      local function out()
        local pooled, n = {}, 0
        for _, t in ipairs(soar.pool) do pooled[t] = true end
        for _, r in ipairs({ soar:Layer():GetRegions() }) do
          if not pooled[r] then n = n + 1 end
        end
        return n
      end
      local before = out()
      assert.is_false(pcall(soar.Begin, soar, panelOn(), "Close"))
      assert.are.equal(before, out())
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = soar:Begin(panel, "Close")
      run:Linger(0.3)
      local other = soar:Begin(panelOn(), "Close")
      other:Linger(0.3)
      soar:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(soar.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      soar.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = soar:Begin(panelOn(), "Close")
      local good = soar:Begin(panelOn(), "Close")
      bad:Linger(0.3)
      good:Linger(0.3)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(soar.living[good] == true)
      soar.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = soar:Begin(panelOn(), "Close")
      run:Linger(0.3)
      soar:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)
end)
