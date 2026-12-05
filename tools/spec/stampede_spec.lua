-- stampede_spec.lua -- ns.Stampede (themes/next/Stampede.lua): a Next theme's panel opening as a carved totem pole rises
-- out of the ground and the bag's painted hide stretches out from it, laced taut to its frame, and closing as a stampede
-- of spirit kodos thunders across it and tramples it into the dust (Panel.Stampede; the Races - Tauren theme).
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Stampede.lua"))("BetterBags-Themes", ns)
local herd = ns.Stampede

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

-- The test stampede: a Margin of 100, roomy enough that nothing is held in but where a test says so.
local STAMPEDE = {
  Open = {
    Reveal = { 0.72, 0.88 },
    Away = { 0.88, 0.96 },
    Margin = 100,
    Totem = { Texture = "Totem", Cap = "TotemCap", Color = "White", Width = 40, CapWidth = 80, CapHeight = 40,
      Time = { 0, 0.4 }, Overshoot = 12, Tile = 160 },
    Pelt = { Texture = "Body", Color = "White", Tile = 200, Cell = 40, Time = { 0.3, 0.7 }, Stretch = 0.08, Bow = 30,
      Lag = 0.08 },
    Laces = { Texture = "Lace", Color = "White", Count = 4, Width = 3, Time = { 0.3, 0.68 } },
    Dust = { Texture = "Dust", Colors = { "Brown", "White" }, Alpha = 0.8, Count = 9, Size = { 20, 30 }, Life = 0.5,
      Rise = 40, Drift = 30 },
    Sun = { Texture = "Sun", Color = "Gold", Alpha = 0.7, BlendMode = "ADD", Width = 100, Time = { 0.62, 0.8 } },
  },
  Close = {
    Hide = 0.08,
    Vanish = { 0.04, 0.06 },
    Margin = 100,
    Slab = { Texture = "Body", Color = "White", Tile = 200, In = { 0, 0.04 }, Cell = 50, Jitter = 0.3 },
    Kodos = { Texture = "Kodo", Frames = 4, FrameRate = 14, Color = "Spirit", Alpha = 0.8, BlendMode = "ADD",
      Size = { 90, 120 }, Speed = { 1000, 1400 }, Time = { 0.06, 0.4 }, Bob = 6, MaxShare = 0.45, PerLane = 2,
      Trail = { Texture = "Trail", Color = "Spirit", Alpha = 0.5, Length = 120 } },
    Trample = { Fly = 200, Spin = 400, Gravity = 1600, Squash = 0.6, Life = 0.5 },
    Dust = { Texture = "Dust", Colors = { "Brown" }, Count = 20, Size = { 30, 60 }, Life = 0.6, Rise = 30, Drift = 60,
      Growth = 1.8 },
    Settle = { Texture = "Settle", Color = "Brown", Alpha = 0.8, Height = 50, Time = { 0.7, 1.2 } },
  },
}

-- The shipped numbers: the Races - Tauren theme's own Panel.Stampede (themes/next/Tauren.lua), with its palette and art.
local TAUREN
assert(loadfile(THEMES .. "themes/next/Tauren.lua"))("BetterBags-Themes",
  { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\", RegisterNextTheme = function(t) TAUREN = t end })
local SHIPPED = TAUREN.Panel.Stampede

-- The body: left 1000, top 900, 400 x 600 (to 300), its middle 1200, 600.
local L, T, B, R, CX = 1000, 900, 300, 1400, 1200
local WHITE, BROWN, GOLD, SPIRIT = { 1, 1, 1, 1 }, { 0.5, 0.35, 0.2, 1 }, { 1, 0.8, 0.3, 1 }, { 0.6, 0.85, 1, 1 }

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

-- A texture's strength: its vertex color's alpha, or the larger of its gradient's two (TextureBase:SetGradient sets the
-- corners' colors: HORIZONTAL, its first color on the UL and LL corners, its second on UR and LR).
local function alpha(t)
  local g = t._gradient
  if g ~= nil then
    return math.max(g.min.a, g.max.a)
  end
  return (select(4, t:GetVertexColor()))
end

-- The alpha at a corner (1 UL, 2 LL, 3 UR, 4 LR).
local function cornerAlpha(t, k)
  local g = t._gradient
  if g ~= nil then
    return k <= 2 and g.min.a or g.max.a
  end
  return (select(4, t:GetVertexColor()))
end

-- The alpha a quad is drawn at across it at x (between its left corners' and right corners' places).
local function alphaAtX(t, x)
  local c = corners(t)
  local x0, x1 = (c[1][1] + c[2][1]) / 2, (c[3][1] + c[4][1]) / 2
  local f = math.abs(x1 - x0) > 1e-9 and clamp((x - x0) / (x1 - x0), 0, 1) or 0
  return cornerAlpha(t, 1) + (cornerAlpha(t, 3) - cornerAlpha(t, 1)) * f
end

-- The area a quad covers (UL, LL, LR, UR round it).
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

-- The corner of a quad nearest a point, and its texture coordinates.
local function cornerAt(t, x, y)
  local c, uv = corners(t), { t:GetTexCoord() }
  local best, k0 = math.huge, 1
  for k = 1, 4 do
    local d = (c[k][1] - x) ^ 2 + (c[k][2] - y) ^ 2
    if d < best then best, k0 = d, k end
  end
  return c[k0], uv[2 * k0 - 1], uv[2 * k0], math.sqrt(best)
end

-- The texture coordinates of a quad's top left and top right corners (the corners farthest left and right, the higher
-- of a pair).
local function topUs(t)
  local c, uv = corners(t), { t:GetTexCoord() }
  local function pick(better)
    local k0 = 1
    for k = 2, 4 do
      if better(c[k], c[k0]) then k0 = k end
    end
    return uv[2 * k0 - 1]
  end
  return pick(function(p, q) return p[1] < q[1] - 1e-9 or (math.abs(p[1] - q[1]) <= 1e-9 and p[2] > q[2]) end),
    pick(function(p, q) return p[1] > q[1] + 1e-9 or (math.abs(p[1] - q[1]) <= 1e-9 and p[2] > q[2]) end)
end

-- Both triangles the client draws, UL LL UR and LR UR LL, each wound the same way.
local function bothRound(t)
  local c = corners(t)
  local function cross(o, p, q)
    return (p[1] - o[1]) * (q[2] - o[2]) - (p[2] - o[2]) * (q[1] - o[1])
  end
  local a, b = cross(c[1], c[2], c[3]), cross(c[4], c[3], c[2])
  return a >= -1e-6 and b >= -1e-6
end

-- Whether a quad is drawn cut from its art, not squeezed: every two corners as far apart on the screen as the places of
-- their texture coordinates on the art (tile units a repeat across and down).
local function rigid(t, tileU, tileV)
  local c, uv = corners(t), { t:GetTexCoord() }
  for i = 1, 4 do
    for j = i + 1, 4 do
      local ds = math.sqrt((c[i][1] - c[j][1]) ^ 2 + (c[i][2] - c[j][2]) ^ 2)
      local da = math.sqrt(((uv[2 * i - 1] - uv[2 * j - 1]) * tileU) ^ 2 + ((uv[2 * i] - uv[2 * j]) * tileV) ^ 2)
      if not near(ds, da, 1e-4) then
        return false, string.format("corners %d, %d: %.4f on screen, %.4f on the art", i, j, ds, da)
      end
    end
  end
  return true
end

-- Every coordinate and corner of a texture a finite number.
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

describe("ns.Stampede", function()
  local savedRandom

  local function theme(spec, palette)
    UseNextTheme({
      Palette = palette or { White = WHITE, Brown = BROWN, Gold = GOLD, Spirit = SPIRIT },
      Textures = { Totem = "totem.png", TotemCap = "totem_cap.png", Body = "body.png", Lace = "lace.png",
        Dust = "dust.png", Sun = "sun.png", Kodo = "kodo.png", Trail = "trail.png", Settle = "settle.png" },
      Panel = { Stampede = spec },
    })
  end

  local function panelOn(side, scale, strength, h, w)
    local s = scale or 1
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, h or 600 * s, w or 400 * s, s end,
      frame = strength and { GetAlpha = function() return strength end } or nil }
  end

  local function driver()
    return herd:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded(start)
    local seed = start or 11
    herd.Random = function()
      seed = (seed * 16807) % 2147483647
      return seed / 2147483647
    end
  end

  -- Each shown quad's corners, mirrored back when asked, sorted.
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

  -- Every corner of every shown quad inside the body (h x w from 1000, 900) grown by margin; every quad wound both ways
  -- alike and finite.
  local function inside(run, h, w, margin, what)
    for _, t in ipairs(run.taken) do
      if t:IsShown() then
        assert.is_true(finiteQuad(t), what .. " " .. tostring(t:GetTexture()) .. " not finite")
        within(t, L - margin, L + w + margin, T - h - margin, T + margin, what)
        assert.is_true(bothRound(t), what .. " " .. tostring(t:GetTexture()))
      end
    end
  end

  -- Nothing shown of a list of parts below the line.
  local function above(list, line, what)
    for _, p in ipairs(list) do
      local t = p.texture or p
      if t:IsShown() then
        for _, c in ipairs(corners(t)) do
          assert.is_true(c[2] >= line - 1e-6, string.format("%s %s at %.3f below %.3f", what, tostring(t:GetTexture()),
            c[2], line))
        end
      end
    end
  end

  -- No shown quad's middle moving more than most units between two draws dt apart, its strength changing by more than
  -- 0.06, or a quad more than a unit across showing or hiding at more than 0.06 of strength. Returns the largest step
  -- and strength change seen.
  local function smooth(run, t0, t1, dt, most, what)
    local was = {}
    local worst, worstA = 0, 0
    local function size(t)
      local l, r, b, tp = box(t)
      return math.min(r - l, tp - b)
    end
    for at = t0, t1, dt do
      run:Draw(at)
      for _, t in ipairs(run.taken) do
        local w = was[t]
        if t:IsShown() then
          local tex = tostring(t:GetTexture())
          assert.is_true(finiteQuad(t), what .. " " .. tex .. " not finite at " .. at)
          local x, y = middle(t)
          local a = alpha(t)
          if w then
            local d = math.sqrt((x - w[1]) ^ 2 + (y - w[2]) ^ 2)
            worst, worstA = math.max(worst, d), math.max(worstA, math.abs(a - w[3]))
            assert.is_true(d <= most, string.format("%s %s at %.4f moved %.2f", what, tex, at, d))
            assert.is_true(math.abs(a - w[3]) <= 0.06,
              string.format("%s %s at %.4f strength %.3f to %.3f", what, tex, at, w[3], a))
          else
            assert.is_true(a <= 0.06 or size(t) < 1,
              string.format("%s %s at %.4f showed at %.3f, %.2f across", what, tex, at, a, size(t)))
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
    return worst, worstA
  end

  -- The most each part of a list showed at over a phase.
  local function strongest(run, list, t0, t1, dt)
    local most = {}
    for at = t0, t1, dt do
      run:Draw(at)
      for i, p in ipairs(list) do
        local t = p.texture or p
        most[i] = math.max(most[i] or 0, t:IsShown() and alpha(t) or 0)
      end
    end
    return most
  end

  local function shippedTheme(spec)
    UseNextTheme({ Palette = TAUREN.Palette, Textures = TAUREN.Textures, Panel = { Stampede = spec } })
  end

  local function shipped()
    shippedTheme(copy(SHIPPED))
    return copy(SHIPPED)
  end

  local function shown(list)
    local n = 0
    for _, p in ipairs(list) do
      local t = p.texture or p
      if t:IsShown() and alpha(t) > 0 then n = n + 1 end
    end
    return n
  end

  before_each(function()
    savedRandom = herd.Random
    seeded()
    herd:Init()
    theme(copy(STAMPEDE))
  end)

  after_each(function()
    herd:Init()
    herd.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Stampede.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Stampede)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive, after those loaded before it", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Stampede.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Stampede }, with.PanelEngines)
    end)

    it("keeps the family's contract", function()
      assert.are.equal(0.95, herd.BUDGET)
      assert.are.equal(0.03, herd.MIN_SPAN)
      for _, name in ipairs({ "Init", "Random", "Spec", "Opens", "Closes", "OpenLock", "OpenTime", "CloseTime",
        "ClearTime", "Layer", "Begin", "ReleasePanel", "Step", "Check" }) do
        assert.are.equal("function", type(herd[name]), name)
      end
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = herd:Begin(panelOn(), phase)
        for _, name in ipairs({ "Draw", "Unfold", "Raise", "Linger", "Release" }) do
          assert.are.equal("function", type(run[name]), name)
        end
        assert.are.equal("table", type(run.taken))
        run:Release()
      end
    end)
  end)

  describe("Check", function()
    it("finds nothing wrong with a whole stampede, or the shipped numbers", function()
      assert.are.same({}, herd:Check(copy(STAMPEDE)))
      assert.are.same({}, herd:Check(copy(SHIPPED)))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(STAMPEDE)
      s.Open.Pelt.Colour = "White"
      s.Close.Kodos.Trail.Width = 2
      s.Close.Dust = 4
      s.Open.Sun = "yes"
      s.Close.Trample.Speed = 3
      s.Close.Kodos.Trail = nil
      s.Close.Kodos.Trail = 5
      local problems = herd:Check(s)
      assert.is_true(has(problems, "Panel.Stampede.Open.Pelt.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Stampede.Close.Dust: a table"))
      assert.is_true(has(problems, "Panel.Stampede.Open.Sun: a table"))
      assert.is_true(has(problems, "Panel.Stampede.Close.Trample.Speed: no such part"))
      assert.is_true(has(problems, "Panel.Stampede.Close.Kodos.Trail: a table"))
      s = copy(STAMPEDE)
      s.Close.Kodos.Trail.Width = 2
      assert.is_true(has(herd:Check(s), "Panel.Stampede.Close.Kodos.Trail.Width: no such part"))
      assert.are.same({ "Panel.Stampede: a table" }, herd:Check(4))
    end)

    it("needs a Reveal inside the bank's second, a Hide, and the panel faded out by it", function()
      local s = copy(STAMPEDE)
      s.Open.Reveal = { 0.7, 1.2 }
      s.Close.Hide = nil
      local problems = herd:Check(s)
      assert.is_true(has(problems, "Panel.Stampede.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Stampede.Close.Hide: more than nothing"))
      s = copy(STAMPEDE)
      s.Close.Vanish = { 0.1, 0.5 }
      assert.is_true(has(herd:Check(s), "Panel.Stampede.Close.Vanish: ends by Hide"))
      s = copy(STAMPEDE)
      s.Open.Reveal = nil
      assert.is_true(has(herd:Check(s), "Panel.Stampede.Open.Reveal: two numbers from 0, the first earlier"))
    end)

    it("needs the totem up and the hide taut by Reveal's start, the hide from the totem's start, Away after", function()
      local s = copy(STAMPEDE)
      s.Open.Totem.Time = { 0, 0.8 }
      s.Open.Pelt.Time = { 0.3, 0.75 }
      local problems = herd:Check(s)
      assert.is_true(has(problems, "Panel.Stampede.Open.Totem.Time: up by Reveal's start"))
      assert.is_true(has(problems, "Panel.Stampede.Open.Pelt.Time: taut by Reveal's start"))
      s = copy(STAMPEDE)
      s.Open.Totem.Time = { 0.2, 0.4 }
      s.Open.Pelt.Time = { 0.1, 0.5 }
      assert.is_true(has(herd:Check(s), "Panel.Stampede.Open.Pelt.Time: from no earlier than the totem"))
      s = copy(STAMPEDE)
      s.Open.Laces.Time = { 0.25, 0.6 }
      assert.is_true(has(herd:Check(s), "Panel.Stampede.Open.Laces.Time: from no earlier than the hide"))
      s.Open.Laces.Time = { 0.3, 0.75 }
      assert.is_true(has(herd:Check(s), "Panel.Stampede.Open.Laces.Time: gone by the hide's end"))
      s = copy(STAMPEDE)
      s.Open.Away = { 0.8, 0.96 }
      assert.is_true(has(herd:Check(s), "Panel.Stampede.Open.Away: from no earlier than Reveal's end"))
      s.Open.Away = nil
      assert.is_true(has(herd:Check(s), "Panel.Stampede.Open.Away: two numbers from 0, the first earlier"))
      s = copy(STAMPEDE)
      s.Open.Totem.Time = { 0, 0.02 }
      s.Open.Away = { 0.88, 0.89 }
      problems = herd:Check(s)
      assert.is_true(has(problems, "Panel.Stampede.Open.Totem.Time: at least 0.03 long"))
      assert.is_true(has(problems, "Panel.Stampede.Open.Away: at least 0.03 long"))
    end)

    it("keeps the overshoot within Margin, the stretch a share, the bow no less than nothing, the lag short", function()
      local s = copy(STAMPEDE)
      s.Open.Totem.Overshoot = 120
      s.Open.Pelt.Stretch = 1
      s.Open.Pelt.Bow = -1
      s.Open.Pelt.Lag = 0.2
      local problems = herd:Check(s)
      assert.is_true(has(problems, "Panel.Stampede.Open.Totem.Overshoot: within Margin"))
      assert.is_true(has(problems, "Panel.Stampede.Open.Pelt.Stretch: a share from 0, below 1"))
      assert.is_true(has(problems, "Panel.Stampede.Open.Pelt.Bow: no less than nothing"))
      assert.is_true(has(problems, "Panel.Stampede.Open.Pelt.Lag: at most " .. herd.LAG_MOST .. " of Time"))
    end)

    it("needs what a run needs of each part", function()
      local s = copy(STAMPEDE)
      s.Open.Totem.Cap, s.Open.Totem.Width = nil, nil
      s.Open.Pelt.Cell = nil
      s.Open.Laces.Count = nil
      s.Open.Dust.Life = nil
      s.Open.Sun.Width = nil
      s.Close.Slab.Cell = nil
      s.Close.Kodos.Speed = nil
      s.Close.Kodos.Trail.Length = nil
      s.Close.Trample.Life = nil
      s.Close.Settle.Height = nil
      s.Close.Dust.Size = nil
      local problems = herd:Check(s)
      for _, want in ipairs({ "Open.Totem.Cap: a texture", "Open.Totem.Width: more than nothing",
        "Open.Pelt.Cell: more than nothing", "Open.Laces.Count: a whole number from 0", "Open.Dust.Life: more than nothing",
        "Open.Sun.Width: more than nothing", "Close.Slab.Cell: more than nothing",
        "Close.Kodos.Speed: two numbers more than nothing, the first no larger",
        "Close.Kodos.Trail.Length: more than nothing", "Close.Trample.Life: more than nothing",
        "Close.Settle.Height: more than nothing", "Close.Dust.Size: two numbers more than nothing" }) do
        assert.is_true(has(problems, "Panel.Stampede." .. want))
      end
    end)

    it("needs art for every part it draws", function()
      local s = copy(STAMPEDE)
      for _, P in ipairs({ s.Open.Totem, s.Open.Pelt, s.Open.Laces, s.Open.Dust, s.Open.Sun, s.Close.Slab,
        s.Close.Kodos, s.Close.Kodos.Trail, s.Close.Dust, s.Close.Settle }) do
        P.Texture = nil
      end
      local problems = herd:Check(s)
      for _, path in ipairs({ "Open.Totem", "Open.Pelt", "Open.Laces", "Open.Dust", "Open.Sun", "Close.Slab",
        "Close.Kodos", "Close.Kodos.Trail", "Close.Dust", "Close.Settle" }) do
        assert.is_true(has(problems, "Panel.Stampede." .. path .. ".Texture: a texture"), path)
      end
    end)

    it("refuses what the runtime cannot run: counts, cells, shares, sizes and speeds out of range", function()
      local s = copy(STAMPEDE)
      s.Open.Laces.Count = 2.5
      s.Open.Dust.Count = -1
      s.Open.Pelt.Cell = 0
      s.Close.Slab.Cell = 0
      s.Close.Slab.Jitter = 0.5
      s.Close.Kodos.Frames = 0
      s.Close.Kodos.MaxShare = 0
      s.Close.Kodos.PerLane = 0
      s.Close.Kodos.Size = { 120, 90 }
      s.Close.Kodos.Speed = { 0, 100 }
      s.Close.Kodos.FrameRate = -1
      s.Close.Trample.Squash = 1
      s.Close.Trample.Gravity = 0
      s.Close.Settle.Height = 0
      local problems = herd:Check(s)
      for _, want in ipairs({ "Open.Laces.Count: a whole number from 0", "Open.Dust.Count: a whole number from 0",
        "Open.Pelt.Cell: more than nothing", "Close.Slab.Cell: more than nothing",
        "Close.Slab.Jitter: a share from 0, below 0.5", "Close.Kodos.Frames: a whole number more than nothing",
        "Close.Kodos.MaxShare: a share more than nothing, at most 1",
        "Close.Kodos.PerLane: a whole number more than nothing", "Close.Kodos.Size: two numbers more than nothing",
        "Close.Kodos.Speed: two numbers more than nothing", "Close.Kodos.FrameRate: no less than nothing",
        "Close.Trample.Squash: a share from 0, below 1", "Close.Trample.Gravity: more than nothing",
        "Close.Settle.Height: more than nothing" }) do
        assert.is_true(has(problems, "Panel.Stampede." .. want), want)
      end
    end)

    it("needs the part each part belongs to", function()
      local s = copy(STAMPEDE)
      s.Open.Totem = nil
      s.Close.Slab = nil
      local problems = herd:Check(s)
      assert.is_true(has(problems, "Panel.Stampede.Open.Pelt: needs Totem"))
      assert.is_true(has(problems, "Panel.Stampede.Open.Dust: needs Totem"))
      assert.is_true(has(problems, "Panel.Stampede.Close.Kodos: needs Slab"))
      s = copy(STAMPEDE)
      s.Open.Pelt = nil
      s.Close.Kodos = nil
      problems = herd:Check(s)
      assert.is_true(has(problems, "Panel.Stampede.Open.Laces: needs Pelt"))
      assert.is_true(has(problems, "Panel.Stampede.Open.Sun: needs Pelt"))
      assert.is_true(has(problems, "Panel.Stampede.Close.Slab: needs Kodos"))
      assert.is_true(has(problems, "Panel.Stampede.Close.Trample: needs Kodos"))
      assert.is_true(has(problems, "Panel.Stampede.Close.Dust: needs Kodos"))
      s = copy(STAMPEDE)
      s.Close.Trample = nil
      assert.is_true(has(herd:Check(s), "Panel.Stampede.Close.Kodos: needs Trample"))
    end)

    it("needs the slab over the panel before it fades, the herd after it, and every window and life long enough",
      function()
      local s = copy(STAMPEDE)
      s.Close.Slab.In = { 0, 0.08 }
      s.Close.Kodos.Time = { 0.02, 0.4 }
      local problems = herd:Check(s)
      assert.is_true(has(problems, "Panel.Stampede.Close.Slab.In: up by Vanish's start"))
      assert.is_true(has(problems, "Panel.Stampede.Close.Kodos.Time: from the slab's In end"))
      -- And from Vanish's end, so no piece trampled away shows the panel half faded under it.
      s = copy(STAMPEDE)
      s.Close.Kodos.Time = { 0.05, 0.4 }
      assert.is_true(has(herd:Check(s), "Panel.Stampede.Close.Kodos.Time: from Vanish's end"))
      s = copy(STAMPEDE)
      s.Close.Dust.Count = herd.MAX_DUST + 1
      assert.is_true(has(herd:Check(s), "Panel.Stampede.Close.Dust.Count: at most " .. herd.MAX_DUST))
      s = copy(STAMPEDE)
      s.Close.Slab.In = { 0, 0.01 }
      s.Close.Kodos.Time = { 0.06, 0.07 }
      s.Open.Laces.Time = { 0.3, 0.35 }
      s.Open.Sun.Time = { 0.62, 0.66 }
      s.Close.Settle.Time = { 0.7, 0.75 }
      s.Open.Dust.Life = 0.02
      s.Close.Trample.Life = 0.02
      s.Close.Dust.Life = 0.02
      s.Open.Pelt.Time = { 0.3, 0.32 }
      problems = herd:Check(s)
      for _, want in ipairs({ "Close.Slab.In: at least 0.03 long", "Close.Kodos.Time: at least 0.03 long",
        "Open.Laces.Time: at least 0.06 long", "Open.Sun.Time: at least 0.06 long",
        "Close.Settle.Time: at least 0.06 long", "Open.Dust.Life: at least 0.03 long",
        "Close.Trample.Life: at least 0.03 long", "Close.Dust.Life: at least 0.03 long",
        "Open.Pelt.Time: at least 0.03 long" }) do
        assert.is_true(has(problems, "Panel.Stampede." .. want), want)
      end
    end)

    it("needs numbers that are finite", function()
      local s = copy(STAMPEDE)
      s.Open.Totem.Overshoot = math.huge
      s.Open.Dust.Rise = 0 / 0
      s.Close.Kodos.Time = { 0.06, math.huge }
      s.Close.Trample.Spin = -math.huge
      s.Close.Settle.Height = math.huge
      local problems = herd:Check(s)
      for _, path in ipairs({ "Open.Totem.Overshoot", "Open.Dust.Rise", "Close.Kodos.Time", "Close.Trample.Spin",
        "Close.Settle.Height" }) do
        assert.is_true(has(problems, "Panel.Stampede." .. path), path)
      end
    end)

    it("takes counts of nothing, and a stampede with only the parts it has", function()
      local s = copy(STAMPEDE)
      s.Open.Laces.Count, s.Open.Dust.Count, s.Close.Dust.Count = 0, 0, 0
      s.Open.Pelt.Stretch, s.Open.Pelt.Bow, s.Open.Pelt.Lag, s.Close.Slab.Jitter = 0, 0, 0, 0
      assert.are.same({}, herd:Check(s))
      assert.are.same({}, herd:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3, Vanish = { 0, 0.3 } } }))
      s = copy(STAMPEDE)
      s.Open.Laces, s.Open.Dust, s.Open.Sun, s.Close.Dust, s.Close.Settle = nil, nil, nil, nil, nil
      s.Close.Kodos.Trail = nil
      assert.are.same({}, herd:Check(s))
    end)

    it("finds nothing wrong with the stampede of any theme the addon ships, its palette names all there", function()
      local sonataNext = FreshNextThemes()
      local loader = dofile("tools/next_theme_check/themes.lua")
      local keys = loader.Load()
      local checked = {}
      for _, key in ipairs(keys) do
        local resolved = sonataNext:Resolve(key)
        local P = resolved.Panel and resolved.Panel.Stampede
        if P ~= nil then
          table.insert(checked, key)
          assert.are.same({}, herd:Check(P), key)
          for _, M in ipairs({ P.Open and P.Open.Dust, P.Close and P.Close.Dust }) do
            for _, n in ipairs(M and M.Colors or {}) do
              assert.is_not_nil(resolved.Palette[n], key .. " names no color " .. n)
            end
          end
        end
      end
      print("themes with a stampede: " .. (#checked > 0 and table.concat(checked, ", ") or "none yet"))
      FreshNextThemes()
    end)

    it("names in its shipped numbers only palette colors and textures there are, the art design.md names", function()
      -- The theme's own names, and Default's, which it inherits (White).
      local default = FreshNextThemes():Resolve("Default")
      FreshNextThemes()
      local NAMES = { Palette = setmetatable(copy(TAUREN.Palette), { __index = default.Palette }),
        Textures = setmetatable(copy(TAUREN.Textures), { __index = default.Textures }) }
      local O, C = SHIPPED.Open, SHIPPED.Close
      for _, M in ipairs({ O.Dust, C.Dust }) do
        for _, n in ipairs(M.Colors) do assert.is_not_nil(NAMES.Palette[n], n) end
      end
      for _, M in ipairs({ O.Totem, O.Pelt, O.Laces, O.Dust, O.Sun, C.Slab, C.Kodos, C.Kodos.Trail, C.Dust,
        C.Settle }) do
        assert.is_not_nil(NAMES.Textures[M.Texture], M.Texture)
        if M.Color then assert.is_not_nil(NAMES.Palette[M.Color], M.Color) end
      end
      assert.is_not_nil(NAMES.Textures[O.Totem.Cap])
      for _, name in ipairs({ "TaurenTotem", "TaurenTotemCap", "TaurenBody", "TaurenLace", "TaurenDust", "TaurenSun",
        "TaurenKodo", "TaurenTrail", "TaurenSettle" }) do
        assert.is_not_nil(NAMES.Textures[name], name)
      end
    end)

    it("lists in its key tables every key the test stampede gives, and every key design.md names", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      local O, C = STAMPEDE.Open, STAMPEDE.Close
      each(STAMPEDE, herd.KEYS, "Stampede")
      each(O, herd.OPEN_KEYS, "Open")
      each(O.Totem, herd.TOTEM_KEYS, "Totem")
      each(O.Pelt, herd.PELT_KEYS, "Pelt")
      each(O.Laces, herd.LACES_KEYS, "Laces")
      each(O.Dust, herd.DUST_KEYS, "Open.Dust")
      each(O.Sun, herd.SUN_KEYS, "Sun")
      each(C, herd.CLOSE_KEYS, "Close")
      each(C.Slab, herd.SLAB_KEYS, "Slab")
      each(C.Kodos, herd.KODOS_KEYS, "Kodos")
      each(C.Kodos.Trail, herd.TRAIL_KEYS, "Trail")
      each(C.Trample, herd.TRAMPLE_KEYS, "Trample")
      each(C.Dust, herd.DUST_KEYS, "Close.Dust")
      each(C.Settle, herd.SETTLE_KEYS, "Settle")
      local named = {
        { herd.OPEN_KEYS, { "Reveal", "Away", "Margin", "Totem", "Pelt", "Laces", "Dust", "Sun" } },
        { herd.TOTEM_KEYS, { "Texture", "Cap", "Color", "Width", "CapHeight", "CapWidth", "Time", "Overshoot", "Tile" } },
        { herd.PELT_KEYS, { "Texture", "Color", "Tile", "Cell", "Time", "Stretch", "Bow", "Lag" } },
        { herd.LACES_KEYS, { "Texture", "Color", "Count", "Width", "Time" } },
        { herd.DUST_KEYS, { "Texture", "Colors", "Alpha", "Count", "Size", "Life", "Rise", "Drift", "Growth" } },
        { herd.SUN_KEYS, { "Texture", "Color", "Alpha", "BlendMode", "Width", "Time" } },
        { herd.CLOSE_KEYS, { "Hide", "Vanish", "Margin", "Slab", "Kodos", "Trample", "Dust", "Settle" } },
        { herd.SLAB_KEYS, { "Texture", "Color", "Alpha", "Tile", "In", "Cell", "Jitter" } },
        { herd.KODOS_KEYS, { "Texture", "Frames", "FrameRate", "Color", "Alpha", "BlendMode", "Size", "Speed", "Time",
          "Bob", "Trail", "MaxShare" } },
        { herd.TRAIL_KEYS, { "Texture", "Color", "Alpha", "Length" } },
        { herd.TRAMPLE_KEYS, { "Fly", "Spin", "Gravity", "Squash", "Life" } },
        { herd.SETTLE_KEYS, { "Texture", "Color", "Alpha", "Height", "Time" } },
      }
      for _, n in ipairs(named) do
        for _, k in ipairs(n[2]) do assert.is_true(n[1][k] == true, k) end
      end
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(herd:Spec())
      assert.is_false(herd:Opens())
      assert.is_false(herd:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.is_true(herd:Opens() and herd:Closes())
      assert.are.equal(0.88, herd:OpenTime())
      assert.are.equal(0.88, herd:OpenLock())
      assert.are.equal(0.08, herd:CloseTime())
    end)

    it("knows when the open's last part has gone", function()
      -- The last dust puff kicked up as the hide snaps taut: born by SNAP_SPREAD after the snap, living 0.5.
      local snap = 0.3 + 0.4 * herd.STRETCH_AT
      assert.is_true(near(herd:ClearTime("Open"), snap + herd.SNAP_SPREAD * 0.4 + 0.5), herd:ClearTime("Open"))
      local s = copy(STAMPEDE)
      s.Open.Dust = nil
      theme(s)
      -- Away's end.
      assert.is_true(near(herd:ClearTime("Open"), 0.96), herd:ClearTime("Open"))
      s.Open = { Reveal = { 0.2, 0.5 } }
      theme(s)
      assert.is_true(near(herd:ClearTime("Open"), 0.5), herd:ClearTime("Open"))
    end)

    it("knows the close's least clear time from its numbers; a run's own covers its herd's crossing", function()
      -- The settle's end, past the herd's last start and a trampled piece's life.
      assert.is_true(near(herd:ClearTime("Close"), 1.2), herd:ClearTime("Close"))
      local s = copy(STAMPEDE)
      s.Close.Settle = nil
      theme(s)
      assert.is_true(near(herd:ClearTime("Close"), 0.4 + 0.5), herd:ClearTime("Close"))
      s.Close = { Hide = 0.3, Vanish = { 0, 0.3 } }
      theme(s)
      assert.is_true(near(herd:ClearTime("Close"), 0.3), herd:ClearTime("Close"))
      theme(copy(STAMPEDE))
      for _, size in ipairs({ { 600, 400, 1 }, { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        local run = herd:Begin(panelOn(nil, size[3], nil, size[1], size[2]), "Close")
        assert.is_true(run.clear >= herd:ClearTime("Close") - 1e-9)
        local last = 0
        for _, k in ipairs(run.kodos) do last = math.max(last, k.tEnd) end
        for _, p in ipairs(run.pieces) do last = math.max(last, p.tp + p.life) end
        for _, d in ipairs(run.dust) do last = math.max(last, d.born + d.life) end
        assert.is_true(run.clear >= last - 1e-9)
        run:Draw(run.clear)
        for _, t in ipairs(run.taken) do
          assert.is_false(t:IsShown() and alpha(t) > 1e-6, tostring(t:GetTexture()))
        end
        run:Release()
      end
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels and Grave's, taking no mouse", function()
      local layer = herd:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(45, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = herd:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(herd:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("a totem pole rising and the hide stretched from it", function()
    it("shows the panel over its Reveal, none before", function()
      local run = herd:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.5))
      assert.is_true(near(run:Unfold(0.8), smoothstep(0.72, 0.88, 0.8)))
      assert.are.equal(1, run:Unfold(0.88))
      run:Release()
    end)

    it("raises the totem out of the ground at the inner edge, cut at the line, its cap at its top", function()
      local run = herd:Begin(panelOn(), "Open")
      run:Unfold(0)
      assert.is_false(run.totem:IsShown())
      assert.is_false(run.cap:IsShown())
      -- At first no more than a sliver of the cap.
      run:Unfold(0.002)
      assert.is_false(run.totem:IsShown())
      local _, _, b, tp = box(run.cap)
      assert.is_true(near(b, B) and tp - b < 8, tp - b)
      for at = 0, 0.9, 0.005 do
        run:Unfold(at)
        above({ run.totem, run.cap }, B, "totem at " .. at)
      end
      run:Release()
    end)

    it("rises eased, past its rest by Overshoot, and settles back with a thud, never sinking twice", function()
      local run = herd:Begin(panelOn(), "Open")
      local peak = 0.4 * herd.RISE_SHARE
      local was = -math.huge
      for at = 0.001, peak, 0.002 do
        run:Unfold(at)
        local _, _, _, tp = box(run.cap)
        assert.is_true(tp >= was - 1e-9, at)
        was = tp
      end
      run:Unfold(peak)
      local _, _, _, top = box(run.cap)
      assert.is_true(near(top, T + 12, 1e-6), top)
      was = top
      for at = peak, 0.4, 0.002 do
        run:Unfold(at)
        local _, _, _, tp = box(run.cap)
        assert.is_true(tp <= was + 1e-9 and tp >= T - 1e-9, at)
        was = tp
      end
      run:Release()
    end)

    it("folds the cap's wings to the pole's width while it rises and spreads them to CapWidth as it settles", function()
      local run = herd:Begin(panelOn(), "Open")
      local peak = 0.4 * herd.RISE_SHARE
      for _, at in ipairs({ 0.05, 0.15, peak }) do
        run:Unfold(at)
        local l, r = box(run.cap)
        assert.is_true(near(r - l, 40), at .. ": " .. (r - l))
      end
      run:Unfold((peak + 0.4) / 2)
      local l, r = box(run.cap)
      assert.is_true(r - l > 40 + 1 and r - l < 80 - 1, r - l)
      run:Unfold(0.4)
      l, r = box(run.cap)
      assert.is_true(near(r - l, 80) and near((l + r) / 2, L))
      run:Release()
    end)

    it("rests at its end straddling the inner edge, its shaft cut from its art, never squeezed", function()
      local run = herd:Begin(panelOn(), "Open")
      for _, at in ipairs({ 0.1, 0.2, 0.3, 0.4, 0.6 }) do
        run:Unfold(at)
        assert.is_true(rigid(run.totem, 40, 160))
        -- The cap's art cut at the line, never squeezed up and down.
        local _, _, b, tp = box(run.cap)
        local uv = { run.cap:GetTexCoord() }
        local vs = math.max(uv[2], uv[4], uv[6], uv[8]) - math.min(uv[2], uv[4], uv[6], uv[8])
        assert.is_true(near(vs * 40, tp - b, 1e-6), at)
      end
      for _, at in ipairs({ 0.4, 0.5, 0.88 }) do
        run:Unfold(at)
        local l, r, b, tp = box(run.totem)
        assert.is_true(near(l, L - 20) and near(r, L + 20) and near(b, B) and near(tp, T - 40), at)
        local cl, cr, cb, ct = box(run.cap)
        assert.is_true(near(cl, L - 40) and near(cr, L + 40) and near(cb, T - 40) and near(ct, T), at)
      end
      run:Release()
    end)

    it("stands in from the inner edge by what keeps it in Margin", function()
      local s = copy(STAMPEDE)
      s.Open.Margin = 0
      s.Open.Totem.Overshoot = 0
      theme(s)
      local run = herd:Begin(panelOn(), "Open")
      run:Unfold(0.5)
      local l = box(run.cap)
      assert.is_true(near(l, L), l)
      local tl = box(run.totem)
      assert.is_true(near(tl, L + 20), tl)
      run:Release()
    end)

    it("stretches the hide out from the totem as columns of the body's art, each keeping its art", function()
      local run = herd:Begin(panelOn(), "Open")
      assert.are.equal(10, #run.columns)
      run:Unfold(0.3)
      for _, c in ipairs(run.columns) do assert.is_false(c.texture:IsShown()) end
      run:Unfold(0.301)
      local _, r = box(run.columns[#run.columns].texture)
      assert.is_true(r < L + 5, r)
      for _, at in ipairs({ 0.32, 0.4, 0.5, 0.6, 0.7 }) do
        run:Unfold(at)
        for _, c in ipairs(run.columns) do
          local ul, ur = topUs(c.texture)
          assert.is_true(near(ul, c.q0 * 400 / 200, 1e-6) and near(ur, c.q1 * 400 / 200, 1e-6), at)
        end
      end
      run:Release()
    end)

    it("overshoots the outer edge by Stretch, springs back, and lies where the body is at its end", function()
      local run = herd:Begin(panelOn(), "Open")
      local most = -math.huge
      for at = 0.3, 0.7, 0.002 do
        run:Unfold(at)
        local _, r = box(run.columns[#run.columns].texture)
        most = math.max(most, r)
      end
      assert.is_true(most > R + 0.9 * 0.08 * 400 and most <= R + 0.08 * 400 + 1e-6, most)
      for _, at in ipairs({ 0.7, 0.8 }) do
        run:Unfold(at)
        for _, c in ipairs(run.columns) do
          local l, r, b, tp = box(c.texture)
          assert.is_true(near(l, L + c.q0 * 400) and near(r, L + c.q1 * 400) and near(b, B) and near(tp, T), at)
          assert.is_true(rigid(c.texture, 200, 200))
        end
      end
      run:Release()
    end)

    it("holds the overshoot inside Margin", function()
      local s = copy(STAMPEDE)
      s.Open.Margin = 10
      s.Open.Totem.Overshoot = 0
      theme(s)
      local run = herd:Begin(panelOn(), "Open")
      local most = -math.huge
      for at = 0.3, 0.7, 0.002 do
        run:Unfold(at)
        local _, r = box(run.columns[#run.columns].texture)
        most = math.max(most, r)
      end
      assert.is_true(most > R + 5 and most <= R + 10 + 1e-6, most)
      run:Release()
    end)

    it("bows its top and bottom edges in while slack, pulling them flat as it settles", function()
      local run = herd:Begin(panelOn(), "Open")
      local mid = run.columns[5]
      run:Unfold(0.34)
      local _, _, b, tp = box(mid.texture)
      assert.is_true(tp < T - 15 and b > B + 15, tp .. " " .. b)
      local was = T - tp
      for at = 0.4, 0.7, 0.02 do
        run:Unfold(at)
        local _, _, _, t2 = box(mid.texture)
        assert.is_true(T - t2 <= was + 1e-9, at)
        was = T - t2
      end
      run:Unfold(0.7)
      local _, _, _, t3 = box(mid.texture)
      assert.is_true(near(t3, T))
      run:Release()
    end)

    it("ripples: columns farther from the totem spring back a little later (Lag)", function()
      local run = herd:Begin(panelOn(), "Open")
      local function share(c, at)
        run:Unfold(at)
        local _, r = box(c.texture)
        return (r - L) / (c.q1 * 400)
      end
      local near1, far = run.columns[1], run.columns[#run.columns]
      local at = 0.3 + 0.4 * (herd.STRETCH_AT + 0.08)
      assert.is_true(share(far, at) > share(near1, at) + 0.005, share(far, at) .. " " .. share(near1, at))
      -- Without a lag they go together.
      local s = copy(STAMPEDE)
      s.Open.Pelt.Lag = 0
      theme(s)
      run:Release()
      run = herd:Begin(panelOn(), "Open")
      near1, far = run.columns[1], run.columns[#run.columns]
      assert.is_true(near(share(far, at), share(near1, at), 1e-9))
      run:Release()
    end)

    it("laces the hide to its frame with thongs from the body's edge, shrinking taut and gone by their end", function()
      local run = herd:Begin(panelOn(), "Open")
      assert.are.equal(8, #run.laces)
      local function length(t)
        local c, most = corners(t), 0
        for i = 1, 4 do
          for j = i + 1, 4 do
            most = math.max(most, math.sqrt((c[i][1] - c[j][1]) ^ 2 + (c[i][2] - c[j][2]) ^ 2))
          end
        end
        return most
      end
      for _, lc in ipairs(run.laces) do
        local was = math.huge
        for _, at in ipairs({ 0.4, 0.5, 0.6 }) do
          run:Unfold(at)
          assert.is_true(lc.texture:IsShown())
          local _, _, b, tp = box(lc.texture)
          -- Tied to the frame at the body's edge: its end there no more than its width in.
          if lc.top then assert.is_true(tp <= T + 1e-6 and tp >= T - 3 - 1e-6, tp) else
            assert.is_true(b >= B - 1e-6 and b <= B + 3 + 1e-6, b) end
          local n = length(lc.texture)
          assert.is_true(n <= was + 1e-9, at)
          was = n
        end
        run:Unfold(0.68)
        assert.is_false(lc.texture:IsShown() and alpha(lc.texture) > 0)
      end
      for i, a in ipairs(strongest(run, run.laces, 0.3, 0.7, 0.002)) do
        assert.is_true(a > 0.5, "lace " .. i .. " at most " .. a)
      end
      run:Release()
    end)

    it("bursts dust up where the totem breaks the ground and along the bottom as the hide snaps, each seen", function()
      local run = herd:Begin(panelOn(), "Open")
      assert.are.equal(9, #run.dust)
      local snap = 0.3 + 0.4 * herd.STRETCH_AT
      for _, d in ipairs(run.dust) do
        assert.is_true(near(d.y0, B))
        if d.snap then
          assert.is_true(d.born >= snap - 1e-9 and d.born <= snap + herd.SNAP_SPREAD * 0.4 + 1e-9)
          assert.is_true(d.x0 >= L and d.x0 <= R)
        else
          assert.is_true(d.born >= 0 and d.born <= 0.4)
          assert.is_true(math.abs(d.x0 - L) <= 20 + 1e-9, d.x0)
        end
      end
      for i, a in ipairs(strongest(run, run.dust, 0, 1.2, 0.004)) do
        assert.is_true(a > 0.5 * 0.8, "dust " .. i .. " at most " .. a)
      end
      run:Release()
    end)

    it("sweeps a band of sunlight across the hide from the totem outward, cut to the body, then gone", function()
      local run = herd:Begin(panelOn(), "Open")
      run:Unfold(0.61)
      assert.is_false(run.sun:IsShown() and alpha(run.sun) > 0)
      local was, most = -math.huge, 0
      for at = 0.621, 0.799, 0.004 do
        run:Unfold(at)
        if run.sun:IsShown() then
          within(run.sun, L, R, B, T, "sun")
          local x = middle(run.sun)
          assert.is_true(x >= was - 1e-9, at)
          was = x
          most = math.max(most, alpha(run.sun))
          local l, r = box(run.sun)
          local uv = { run.sun:GetTexCoord() }
          local us = math.max(uv[1], uv[3], uv[5], uv[7]) - math.min(uv[1], uv[3], uv[5], uv[7])
          assert.is_true(near(us * 100, r - l, 1e-6), at)
        end
      end
      assert.is_true(most > 0.5 * 0.7, most)
      run:Unfold(0.8)
      assert.is_false(run.sun:IsShown() and alpha(run.sun) > 0)
      run:Release()
    end)

    it("fades the totem, the hide and the laces over Away", function()
      local run = herd:Begin(panelOn(), "Open")
      run:Unfold(0.88)
      assert.is_true(alpha(run.totem) > 0.99 and alpha(run.columns[1].texture) > 0.99)
      run:Unfold(0.92)
      assert.is_true(alpha(run.totem) < 0.99 and alpha(run.totem) > 0.01)
      run:Unfold(0.96)
      for _, t in ipairs({ run.totem, run.cap, run.columns[1].texture }) do
        assert.is_false(t:IsShown() and alpha(t) > 0)
      end
      run:Release()
    end)

    it("stays inside the body grown by Margin, moving smoothly, every quad the right way round, on either side and at a "
      .. "scale", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, sc in ipairs({ 1, 0.6 }) do
          local run = herd:Begin(panelOn(side, sc), "Open")
          for at = 0, herd:ClearTime("Open"), 0.005 do
            run:Draw(at)
            inside(run, 600 * sc, 400 * sc, 100 * sc, side .. " " .. sc .. " " .. at)
          end
          run:Release()
        end
      end
      local run = herd:Begin(panelOn(), "Open")
      smooth(run, 0, herd:ClearTime("Open"), 0.0005, 3, "open")
      run:Release()
    end)

    it("draws the mirror image on a panel on the left of the screen, the body's art the right way round", function()
      for _, at in ipairs({ 0.2, 0.45, 0.62, 0.7, 0.9 }) do
        seeded(5)
        local right = herd:Begin(panelOn("RIGHT"), "Open")
        right:Draw(at)
        seeded(5)
        local left = herd:Begin(panelOn("LEFT"), "Open")
        left:Draw(at)
        assert.are.same(shapes(right), shapes(left, true, CX))
        for k, c in ipairs(left.columns) do
          if c.texture:IsShown() then
            local ul, ur = topUs(c.texture)
            assert.is_true(ul < ur, k)
          end
        end
        right:Release()
        left:Release()
      end
    end)
  end)

  describe("trampled by a stampede of spirit kodos", function()
    it("fades the panel over Vanish and hides it at Hide", function()
      local run = herd:Begin(panelOn(), "Close")
      assert.are.equal(1, run:Raise(0.03))
      assert.is_true(near(run:Raise(0.05), 1 - smoothstep(0.04, 0.06, 0.05)))
      assert.are.equal(0, run:Raise(0.08))
      run:Release()
    end)

    it("lays the body's art over the panel as a jittered lattice of pieces that tiles it exactly, in over In", function()
      local run = herd:Begin(panelOn(), "Close")
      assert.are.equal(8, run.cols)
      assert.are.equal(12, run.rows)
      assert.are.equal(96, #run.pieces)
      run:Raise(0.02)
      assert.is_true(near(alpha(run.pieces[1].texture), smoothstep(0, 0.04, 0.02)))
      run:Raise(0.05)
      local total, off = 0, 0
      local at = {}
      for _, p in ipairs(run.pieces) do
        total = total + area(p.texture)
        at[p.row * 100 + p.col] = p
        assert.is_true(near(alpha(p.texture), 1))
        -- The art where it lies, at every corner.
        for k = 1, 4 do
          local c, u, v = cornerAt(p.texture, p.c[k].x, p.c[k].y)
          assert.is_true(near(c[1], p.c[k].x) and near(c[2], p.c[k].y))
          assert.is_true(near(u, (p.c[k].x - L) / 200) and near(v, (T - p.c[k].y) / 200))
        end
      end
      assert.is_true(near(total, 400 * 600, 1e-3), total)
      for _, p in ipairs(run.pieces) do
        local right, below = at[p.row * 100 + p.col + 1], at[(p.row + 1) * 100 + p.col]
        if right then
          assert.are.same(p.c[3], right.c[1])
          assert.are.same(p.c[4], right.c[2])
        else
          assert.is_true(near(p.c[3].x, R) and near(p.c[4].x, R))
        end
        if below then
          assert.are.same(p.c[2], below.c[1])
          assert.are.same(p.c[4], below.c[3])
        else
          assert.is_true(near(p.c[2].y, B) and near(p.c[4].y, B))
        end
        if p.col == 1 then assert.is_true(near(p.c[1].x, L) and near(p.c[2].x, L)) end
        if p.row == 1 then assert.is_true(near(p.c[1].y, T) and near(p.c[3].y, T)) end
        -- Jittered: an inner corner off its place on the grid by less than Jitter of a cell.
        if right and below then
          local gx, gy = L + 50 * p.col, T - 50 * p.row
          local dx, dy = math.abs(p.c[4].x - gx), math.abs(p.c[4].y - gy)
          assert.is_true(dx <= 0.3 * 50 + 1e-9 and dy <= 0.3 * 50 + 1e-9)
          if dx > 2 or dy > 2 then off = off + 1 end
        end
      end
      assert.is_true(off > 40, off)
      run:Release()
    end)

    it("cuts about Cell across at the panel's scale, never more than MAX_PIECES, and one piece for a body of nothing",
      function()
      local run = herd:Begin(panelOn(nil, 0.5), "Close")
      assert.are.equal(96, #run.pieces)
      run:Release()
      run = herd:Begin(panelOn(nil, nil, nil, 1000, 458), "Close")
      assert.is_true(#run.pieces <= herd.MAX_PIECES and #run.pieces >= herd.MAX_PIECES * 0.8, #run.pieces)
      run:Release()
      -- With and without Tile: art tiling the body by its share divided by a width or height of nothing (NaN).
      local untiled = copy(STAMPEDE)
      untiled.Open.Pelt.Tile, untiled.Close.Slab.Tile = nil, nil
      -- And pieces of 1: a grid past MAX_PIECES, whose search for larger pieces never ended on a body of nothing.
      local fine = copy(STAMPEDE)
      fine.Open.Pelt.Cell, fine.Close.Slab.Cell = 1, 1
      for _, wh in ipairs({ { 600, 0 }, { 0, 400 }, { 0, 0 }, { 600, 0, untiled }, { 0, 400, untiled },
        { 0, 0, untiled }, { 600, 0, fine }, { 0, 400, fine }, { 0, 0, fine } }) do
        theme(copy(wh[3] or STAMPEDE))
        local steps = 0
        debug.sethook(function()
          steps = steps + 1
          if steps > 2000 then error("without end") end
        end, "", 100000)
        local ok, err = pcall(function()
          for _, phase in ipairs({ "Open", "Close" }) do
            local r = herd:Begin(panelOn(nil, nil, nil, wh[1], wh[2]), phase)
            if phase == "Close" then assert.are.equal(1, #r.pieces) end
            for t = 0, 1.6, 0.01 do
              r:Draw(t)
              for _, tex in ipairs(r.taken) do
                if tex:IsShown() then assert.is_true(finiteQuad(tex), phase .. " NaN at " .. t) end
              end
            end
            r:Release()
          end
        end)
        debug.sethook()
        assert.is_true(ok, tostring(err))
      end
    end)

    it("runs its herd in lanes covering the body's height, each lane's first kodo the one that tramples it", function()
      local run = herd:Begin(panelOn(), "Close")
      -- 600 tall, kodos at most 120: five lanes of 120, two kodos each.
      assert.are.equal(5, #run.lanes)
      assert.are.equal(10, #run.kodos)
      for i, lane in ipairs(run.lanes) do
        assert.is_true(near(lane.y1, T - 120 * (i - 1)) and near(lane.y0, T - 120 * i))
        for _, k in ipairs(run.kodos) do
          if k.lane == i then assert.is_true(k.t0 >= lane.first.t0) end
        end
        assert.is_true(lane.first.t0 >= 0.06 - 1e-9 and lane.first.t0 <= 0.4 + 1e-9)
      end
      for _, k in ipairs(run.kodos) do
        assert.is_true(k.size >= 90 - 1e-9 and k.size <= 120 + 1e-9)
        assert.is_true(k.v >= 1000 - 1e-9 and k.v <= 1400 + 1e-9)
        -- In its lane's middle, unless that would take it (bobbing) past the body's top or bottom.
        local lane = run.lanes[k.lane]
        local mid = (lane.y0 + lane.y1) / 2
        assert.is_true(near(k.cy, clamp(mid, B + k.size / 2, T - k.size / 2 - 6)), k.cy .. " " .. mid)
      end
      run:Release()
    end)

    it("gallops toward the inner side, its frames turning and bobbing, the art's head leading on either side", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = herd:Begin(panelOn(side), "Close")
        local k = run.kodos[1]
        local frames, ys, was = {}, {}, nil
        for at = k.t0 + 0.05, k.t0 + 0.3, 0.005 do
          run:Raise(at)
          if k.texture:IsShown() then
            local x, y = middle(k.texture)
            if was then
              if side == "RIGHT" then assert.is_true(x < was, at) else assert.is_true(x > was, at) end
            end
            was = x
            local uv = { k.texture:GetTexCoord() }
            local u0 = math.min(uv[1], uv[3], uv[5], uv[7])
            frames[math.floor(u0 * 4 + 1e-6)] = true
            ys[string.format("%.2f", y)] = true
            -- The head (the art's left, u small) leads: on the left going right, on the right going left.
            local l, r = box(k.texture)
            local _, ul = cornerAt(k.texture, l, T)
            local _, ur = cornerAt(k.texture, r, T)
            if side == "RIGHT" then assert.is_true(ul < ur) else assert.is_true(ul > ur) end
          end
        end
        local n, m = 0, 0
        for _ in pairs(frames) do n = n + 1 end
        for _ in pairs(ys) do m = m + 1 end
        assert.are.equal(4, n)
        assert.is_true(m > 4, m)
        run:Release()
      end
    end)

    it("bobs no more than Bob and fades in through the outer edge and out past the inner one", function()
      local run = herd:Begin(panelOn(), "Close")
      for _, k in ipairs(run.kodos) do
        for at = k.t0, k.tEnd, 0.004 do
          run:Raise(at)
          if k.texture:IsShown() and alpha(k.texture) > 0 then
            local _, _, b, tp = box(k.texture)
            local mid = (b + tp) / 2
            -- Cropped only by the body grown by Margin (100): well inside it here.
            assert.is_true(mid >= k.cy - 1e-6 and mid <= k.cy + 6 + 1e-6, mid - k.cy)
          end
        end
        run:Raise(k.t0 + 1e-4)
        assert.is_false(k.texture:IsShown() and alpha(k.texture) >= 0.06)
        run:Raise(run:arrival(k, CX - k.size / 2))
        assert.is_true(near(alpha(k.texture), 0.8 * 1, 1e-6))
        run:Raise(k.tEnd)
        assert.is_false(k.texture:IsShown() and alpha(k.texture) > 0)
      end
      run:Release()
    end)

    it("moves no kodo faster than its Speed and its bob together (across and down)", function()
      local run = herd:Begin(panelOn(), "Close")
      local dt = 0.0005
      for _, k in ipairs(run.kodos) do
        -- Its bob at most Bob * pi strides a second (Frames drawings a stride).
        local most = math.sqrt(k.v ^ 2 + (6 * math.pi * 14 / 4) ^ 2)
        local was
        for at = k.t0 + 0.02, k.tEnd - 0.02, dt do
          run:Raise(at)
          if k.texture:IsShown() then
            local l, r, b, tp = box(k.texture)
            -- Uncropped only (a crop moves the middle by the cut).
            if near(r - l, k.size, 1e-6) and near(tp - b, k.size, 1e-6) then
              local x, y = middle(k.texture)
              if was then
                assert.is_true(math.sqrt((x - was[1]) ^ 2 + (y - was[2]) ^ 2) <= most * dt + 1e-6, at)
              end
              was = { x, y }
            else
              was = nil
            end
          end
        end
      end
      run:Release()
    end)

    it("crops every kodo and trail, quad and art together, to the body grown by Margin", function()
      local s = copy(STAMPEDE)
      s.Close.Margin = 10
      theme(s)
      local run = herd:Begin(panelOn(), "Close")
      local cropped = 0
      for at = 0.06, 1, 0.003 do
        run:Raise(at)
        for _, k in ipairs(run.kodos) do
          for _, t in ipairs({ k.inner, k.texture, k.outer, k.trail }) do
            if t:IsShown() then
              within(t, L - 10, R + 10, B - 10, T + 10, "kodo")
              local l, r = box(t)
              if r - l < (t == k.texture and k.size or 120) - 1e-6 then cropped = cropped + 1 end
            end
          end
          for _, part in ipairs(k.parts) do
            if part:IsShown() then assert.is_true(rigid(part, k.size * 4, k.size)) end
          end
        end
      end
      assert.is_true(cropped > 0)
      run:Release()
    end)

    it("sizes a kodo by MaxShare of the body on a small bag, its lanes fewer", function()
      -- At scale 1 on a body 210 tall, Size's largest (120) is past 0.45 of it: the share binds.
      local run = herd:Begin({ side = "RIGHT", BodyRect = function() return 1000, 900, 210, 151.2, 1 end }, "Close")
      local over = 0
      for _, k in ipairs(run.kodos) do
        assert.is_true(k.size <= 0.45 * 210 + 1e-9, k.size)
        if near(k.size, 0.45 * 210) then over = over + 1 end
      end
      assert.is_true(over > 0, "none held to MaxShare")
      run:Release()
      run = herd:Begin({ side = "RIGHT", BodyRect = function() return 1000, 900, 210, 151.2, 0.7 end }, "Close")
      for _, k in ipairs(run.kodos) do
        assert.is_true(k.size <= 0.45 * 210 + 1e-9, k.size)
      end
      assert.is_true(#run.lanes == math.ceil(210 / math.min(120 * 0.7, 0.45 * 210) - 1e-9), #run.lanes)
      run:Release()
    end)

    it("streams a faint trail behind each kodo, its head at the kodo", function()
      local run = herd:Begin(panelOn(), "Close")
      local k = run.kodos[1]
      -- Once it has come on (over twice START_TIME from when the rear is in past the outer cut).
      local at = math.max(run:arrival(k, CX - k.size / 2), run:arrival(k, run.xr - k.size) + 2 * herd.START_TIME + 0.01)
      run:Raise(at)
      assert.is_true(k.trail:IsShown())
      local _, kr = box(k.texture)
      local tl, tr = box(k.trail)
      assert.is_true(near(tl, kr, 1e-6) and near(tr - tl, 120, 1e-6), tl .. " " .. kr)
      local _, ul = cornerAt(k.trail, tl, k.cy)
      local _, ur = cornerAt(k.trail, tr, k.cy)
      assert.is_true(ul > ur)
      -- Its head as strong as the kodo's rear, against its own Alpha.
      assert.is_true(near(alphaAtX(k.trail, tl), 0.5 * run:kodoAt(k, at, kr), 1e-6))
      run:Release()
    end)

    it("never shows more than MAX_KODOS at once, PerLane each lane's first ones first", function()
      local run = herd:Begin(panelOn(nil, nil, nil, 1000, 458), "Close")
      assert.is_true(#run.kodos <= herd.MAX_KODOS, #run.kodos)
      local firsts = {}
      for _, lane in ipairs(run.lanes) do firsts[lane.first] = true end
      for _, lane in ipairs(run.lanes) do assert.is_true(firsts[lane.first]) end
      run:Release()
    end)

    it("tramples every piece exactly once, as the first kodo front in its lane reaches it, never before", function()
      local run = herd:Begin(panelOn(), "Close")
      for _, p in ipairs(run.pieces) do
        local lane = run.lanes[p.lane]
        assert.is_true(p.my <= lane.y1 + 1e-9 and p.my >= lane.y0 - 1e-9)
        -- At a seeded place from its middle out toward its outer edge, as the first of its lane's kodos (a faster later
        -- one can overtake the first) reaches it.
        local outerX = math.max(p.c[1].x, p.c[2].x, p.c[3].x, p.c[4].x)
        assert.is_true(p.hit >= p.mx - 1e-9 and p.hit <= p.mx + herd.TRAMPLE_REACH * (outerX - p.mx) + 1e-9)
        assert.is_true(near(run:frontAt(p.by, p.tp), p.hit))
        for _, kk in ipairs(run.kodos) do
          if kk.lane == p.lane then assert.is_true(run:arrival(kk, p.hit) >= p.tp - 1e-9) end
        end
        run:Raise(p.tp - 1e-4)
        for kk = 1, 4 do
          local _, _, _, d = cornerAt(p.texture, p.c[kk].x, p.c[kk].y)
          assert.is_true(d <= herd.TREMBLE + 1e-6, d)
        end
        run:Raise(p.tp + 0.05)
        local x = middle(p.texture)
        -- (Those by the inner edge are held in the body there.)
        if p.mx > L + 60 then assert.is_true(x < p.mx - 1, "knocked forward along the run") end
      end
      run:Release()
    end)

    it("drops each trampled piece onto the body's bottom, resting on it, squashed and crumpled, fading out", function()
      local s = copy(STAMPEDE)
      s.Close.Trample.Spin = 0
      theme(s)
      local run = herd:Begin(panelOn(), "Close")
      for _, p in ipairs(run.pieces) do
        run:Raise(p.tp)
        local _, _, b0, t0 = box(p.texture)
        assert.is_true(p.land <= p.tp + herd.LAND_SHARE * p.life + 1e-9)
        for at = p.tp, p.tp + p.life, 0.01 do
          run:Raise(at)
          above({ p.texture }, B, "piece")
          -- Never lying in a heap beside the bag: held in the body sideways.
          if p.texture:IsShown() then within(p.texture, L, R, B, T + 100, "piece") end
        end
        run:Raise(math.max(p.land + 0.01, p.tp + 0.4 * p.life))
        if p.texture:IsShown() then
          local _, _, b, tp = box(p.texture)
          assert.is_true(near(b, B, 1e-6), b)
          assert.is_true(tp - b < (t0 - b0) * 0.7, (tp - b) .. " " .. (t0 - b0))
        end
        run:Raise(p.tp + p.life * 0.99)
        local a = p.texture:IsShown() and alpha(p.texture) or 0
        assert.is_true(a < 0.06, a)
        run:Raise(p.tp + p.life)
        assert.is_false(p.texture:IsShown())
      end
      run:Release()
    end)

    it("throws no piece faster than TRAMPLE_SPEED, across and down together, landing it all the same", function()
      local saved = herd.TRAMPLE_SPEED
      local ok, err = pcall(function()
        for _, most in ipairs({ saved, 500 }) do
          herd.TRAMPLE_SPEED = most
          for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
            local run = herd:Begin({ side = "RIGHT", BodyRect = function() return 1000, 900, size[1], size[2], size[3] end },
              "Close")
            for _, p in ipairs(run.pieces) do
              local vland = p.v0 + p.g * (p.land - p.tp)
              assert.is_true(math.sqrt(p.fly ^ 2 + vland ^ 2) <= most * size[3] + 1e-6,
                string.format("%d: %.0f across, %.0f down", most, p.fly, vland))
              local fall = p.v0 * (p.land - p.tp) + 0.5 * p.g * (p.land - p.tp) ^ 2
              assert.is_true(near(fall, p.drop, 1e-6), fall .. " " .. p.drop)
            end
            run:Release()
          end
        end
      end)
      herd.TRAMPLE_SPEED = saved
      assert.is_true(ok, tostring(err))
    end)

    it("rests a slowed piece on the ground before it fades, its life long enough to land (TRAMPLE_SPEED held)", function()
      local saved = herd.TRAMPLE_SPEED
      herd.TRAMPLE_SPEED = 500
      local ok, err = pcall(function()
        local run = herd:Begin({ side = "RIGHT", BodyRect = function() return 1000, 900, 1000, 458, 1 end }, "Close")
        for _, p in ipairs(run.pieces) do
          assert.is_true(p.land <= p.tp + herd.LAND_SHARE * p.life + 1e-9, "lands by LAND_SHARE of its life")
          run:Raise(p.land + 1e-3)
          if p.texture:IsShown() then
            assert.is_true(alpha(p.texture) > 0.3)
            local _, _, b = box(p.texture)
            assert.is_true(near(b, 900 - 1000, 1e-6), b)
          end
        end
        run:Release()
      end)
      herd.TRAMPLE_SPEED = saved
      assert.is_true(ok, tostring(err))
    end)

    it("kicks up dust behind the hooves and where pieces land, each seen, held in the body", function()
      local run = herd:Begin(panelOn(), "Close")
      assert.are.equal(20, #run.dust)
      -- At most MAX_DUST puffs.
      local s = copy(STAMPEDE)
      s.Close.Dust.Count = 90
      theme(s)
      local many = herd:Begin(panelOn(), "Close")
      assert.are.equal(herd.MAX_DUST, #many.dust)
      many:Release()
      local hooves, landed = 0, 0
      for _, d in ipairs(run.dust) do
        if d.piece then landed = landed + 1 else hooves = hooves + 1 end
      end
      assert.is_true(hooves > 0 and landed > 0)
      for at = 0, run.clear, 0.01 do
        run:Raise(at)
        for _, d in ipairs(run.dust) do
          if d.texture:IsShown() then
            within(d.texture, L, R, B, T, "dust")
            local l, r = box(d.texture)
            assert.is_true(r - l <= 400 / 2 + 1e-6, "no more than half the body's least side across")
          end
        end
      end
      for i, a in ipairs(strongest(run, run.dust, 0, run.clear, 0.004)) do
        assert.is_true(a > 0.5, "dust " .. i .. " at most " .. a)
      end
      run:Release()
    end)

    it("rolls a bank of dust in along the bottom after the herd and thins it away", function()
      local run = herd:Begin(panelOn(), "Close")
      run:Raise(0.69)
      assert.is_false(run.settle:IsShown() and alpha(run.settle) > 0)
      local was = 0
      for at = 0.701, 0.85, 0.01 do
        run:Raise(at)
        local _, _, b, tp = box(run.settle)
        assert.is_true(near(b, B) and tp - B >= was - 1e-9 and tp - B <= 50 + 1e-9)
        was = tp - B
      end
      assert.is_true(near(was, 50, 1e-6) or was > 45)
      run:Raise(1.0)
      assert.is_true(alpha(run.settle) > 0.06)
      run:Raise(1.2)
      assert.is_false(run.settle:IsShown() and alpha(run.settle) > 0)
      run:Release()
    end)

    it("draws every part at the panel's strength as it began", function()
      local run = herd:Begin(panelOn(nil, nil, 0.5), "Close")
      run:Raise(0.05)
      assert.is_true(near(alpha(run.pieces[1].texture), 0.5))
      local k = run.kodos[1]
      run:Raise(run:arrival(k, CX - k.size / 2))
      assert.is_true(near(alpha(k.texture), 0.8 * 0.5, 1e-6))
      run:Raise(1.0)
      assert.is_true(alpha(run.settle) <= 0.8 * 0.5 + 1e-9)
      run:Release()
    end)

    it("stays inside the body grown by Margin, moving smoothly, every quad the right way round, on either side and at a "
      .. "scale", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, sc in ipairs({ 1, 0.6 }) do
          local run = herd:Begin(panelOn(side, sc), "Close")
          for at = 0, run.clear, 0.005 do
            run:Draw(at)
            inside(run, 600 * sc, 400 * sc, 100 * sc, side .. " " .. sc .. " " .. at)
          end
          run:Release()
        end
      end
      local run = herd:Begin(panelOn(), "Close")
      smooth(run, 0, run.clear, 0.0005, 3, "close")
      run:Release()
    end)

    it("draws the mirror image on a panel on the left of the screen, the body's art the right way round", function()
      for _, at in ipairs({ 0.05, 0.2, 0.35, 0.6, 0.9 }) do
        seeded(5)
        local right = herd:Begin(panelOn("RIGHT"), "Close")
        right:Draw(at)
        seeded(5)
        local left = herd:Begin(panelOn("LEFT"), "Close")
        left:Draw(at)
        assert.are.same(shapes(right), shapes(left, true, CX))
        if at == 0.05 then
          for _, p in ipairs(left.pieces) do
            local c, u = cornerAt(p.texture, 2 * CX - p.c[1].x, p.c[1].y)
            assert.is_true(near(u, (c[1] - L) / 200, 1e-6))
          end
        end
        right:Release()
        left:Release()
      end
    end)

    it("tiles the hide's columns and the slab's pieces from where the panel's own fill starts (its FillRect: past a "
      .. "docked body's edge)", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local panel = panelOn(side)
          local fl, ft = side == "LEFT" and L - 37 or L - 3, T - 5
          panel.FillRect = function() return fl, ft, 400 + 40, 600 end
          local run = herd:Begin(panel, phase)
          local textures = {}
          if phase == "Open" then
            run:Unfold(0.75)
            for _, c in ipairs(run.columns) do table.insert(textures, c.texture) end
          else
            run:Raise(0.05)
            for _, p in ipairs(run.pieces) do table.insert(textures, p.texture) end
          end
          assert.is_true(#textures > 0)
          for _, t in ipairs(textures) do
            local cc, uv = corners(t), { t:GetTexCoord() }
            for k = 1, 4 do
              assert.is_true(near(uv[2 * k - 1], (cc[k][1] - fl) / 200, 1e-6), side .. " " .. phase)
              assert.is_true(near(uv[2 * k], (ft - cc[k][2]) / 200, 1e-6), side .. " " .. phase)
            end
          end
          run:Release()
        end
      end
    end)
  end)

  describe("the shipped numbers", function()
    it("tile the hide and the slab at the body art's file size, as the theme's own fill does (review 1)", function()
      local fill = TAUREN.Panel.Fill
      assert.is_true(fill.HorizTile and fill.VertTile)
      assert.are.equal(fill.Texture, SHIPPED.Open.Pelt.Texture)
      assert.are.equal(fill.Texture, SHIPPED.Close.Slab.Texture)
      assert.are.equal(256, SHIPPED.Open.Pelt.Tile)
      assert.are.equal(256, SHIPPED.Close.Slab.Tile)
      shipped()
      local run = herd:Begin({ side = "RIGHT", BodyRect = function() return 1000, 900, 1000, 458, 1 end }, "Close")
      run:Raise(0.05)
      local p = run.pieces[#run.pieces]
      local _, u, v = cornerAt(p.texture, 1458, -100)
      assert.is_true(near(u, 458 / 256) and near(v, 1000 / 256), u .. " " .. v)
      run:Release()
      run = herd:Begin({ side = "RIGHT", BodyRect = function() return 1000, 900, 1000, 458, 1 end }, "Open")
      run:Unfold(0.7)
      local c = run.columns[#run.columns]
      _, u, v = cornerAt(c.texture, 1458, -100)
      assert.is_true(near(u, 458 / 256) and near(v, 1000 / 256), u .. " " .. v)
      run:Release()
      -- And on a panel on the left of the screen, the art the right way round: at the body's bottom right as drawn too.
      for _, phase in ipairs({ "Close", "Open" }) do
        run = herd:Begin({ side = "LEFT", BodyRect = function() return 1000, 900, 1000, 458, 1 end }, phase)
        run:Draw(phase == "Close" and 0.05 or 0.7)
        local found = false
        for _, q in ipairs(phase == "Close" and run.pieces or run.columns) do
          local _, uu, vv, d = cornerAt(q.texture, 1458, -100)
          if d < 1e-6 then
            found = true
            assert.is_true(near(uu, 458 / 256) and near(vv, 1000 / 256), phase .. " " .. uu .. " " .. vv)
          end
        end
        assert.is_true(found, phase)
        run:Release()
      end
    end)

    it("fade every kodo and trail to nothing where the body grown by Margin cuts it, both sides, both sizes (review 2)",
      function()
      for _, margin in ipairs({ false, 0 }) do
        local s = copy(SHIPPED)
        if margin then s.Close.Margin = margin end
        shippedTheme(s)
        for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            for seed = 1, 3 do
              seeded(seed * 7919)
              local run = herd:Begin({ side = side, BodyRect = function() return 1000, 900, size[1], size[2], size[3] end },
                "Close")
              local m = s.Close.Margin * size[3]
              local xl, xr, yb, yt = L - m, L + size[2] + m, 900 - size[1] - m, 900 + m
              for at = 0, run.clear, 0.002 do
                run:Raise(at)
                for _, k in ipairs(run.kodos) do
                  for _, t in ipairs({ k.inner, k.texture, k.outer, k.trail }) do
                    if t:IsShown() then
                      -- Every corner on the line: drawn there at no strength (the cut edge soft, review 2 and 4).
                      for kk, c in ipairs(corners(t)) do
                        if c[1] <= xl + 1e-6 or c[1] >= xr - 1e-6 or c[2] <= yb + 1e-6 or c[2] >= yt - 1e-6 then
                          assert.is_true(cornerAlpha(t, kk) <= 0.02, string.format("%s %s %s m %s at %.3f: corner %d %.3f at "
                            .. "%.1f, %.1f", tostring(t:GetTexture()), size[2], side, tostring(margin), at,
                            kk, cornerAlpha(t, kk), c[1], c[2]))
                        end
                      end
                    end
                  end
                end
              end
              run:Release()
            end
          end
        end
      end
    end)

    it("show the kodo that tramples a piece over it as it does, both sizes and sides, Margin 0 too (second review 1)",
      function()
      for _, margin in ipairs({ false, 0 }) do
        local s = copy(SHIPPED)
        if margin then s.Close.Margin = margin end
        shippedTheme(s)
        for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            for seed = 1, 3 do
              seeded(seed * 7919)
              local run = herd:Begin({ side = side, BodyRect = function() return 1000, 900, size[1], size[2], size[3] end },
                "Close")
              for _, p in ipairs(run.pieces) do
                run:Raise(p.tp)
                local k = p.by
                -- Where its front is (over the piece, between its middle and outer edge), across the part drawn there.
                local x = side == "LEFT" and 2 * run.axis - p.hit or p.hit
                local a = 0
                for _, part in ipairs(k.parts) do
                  if part:IsShown() then
                    local l, r = box(part)
                    if x >= l - 1e-6 and x <= r + 1e-6 then a = math.max(a, alphaAtX(part, x)) end
                  end
                end
                assert.is_true(a >= 0.4 * 0.8, string.format("%s %s m %s seed %d: its kodo at %.3f over it", size[2], side,
                  tostring(margin), seed, a))
              end
              run:Release()
            end
          end
        end
      end
    end)

    it("let no kodo seen pass over an untrampled piece, its own lane's or not, both sides, whatever the seed (second "
      .. "review 2)", function()
      shipped()
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for seed = 1, 25 do
            seeded(seed * 7919)
            local run = herd:Begin({ side = side, BodyRect = function() return 1000, 900, size[1], size[2], size[3] end },
              "Close")
            for _, p in ipairs(run.pieces) do
              for _, k in ipairs(run.kodos) do
                -- When its front is a few units past the piece's middle: drawn there (bob included) over the piece's
                -- middle at SEEN of its strength only once the piece is trampled. (Coming in, a kodo takes START_TIME to
                -- show, so the outer column waits for it: a fainter kodo coming in may pass over it first.)
                local at = run:arrival(k, p.mx - 3)
                if at < p.tp - 1e-9 and at > k.t0 and at < k.tEnd then
                  run:drawKodo(k, at)
                  local x = side == "LEFT" and 2 * run.axis - (p.mx - 3) or p.mx - 3
                  for _, part in ipairs(k.parts) do
                    if part:IsShown() then
                      local l, r, b, tp = box(part)
                      if x >= l - 1e-6 and x <= r + 1e-6 and p.my >= b and p.my <= tp then
                        assert.is_true(alphaAtX(part, x) < herd.SEEN * 0.8, string.format("%s %s seed %d: a kodo (lane %d) "
                          .. "at %.3f over a piece (lane %d) trampled at %.3f", size[2], side, seed, k.lane,
                          alphaAtX(part, x), p.lane, p.tp))
                      end
                    end
                  end
                end
              end
            end
            run:Release()
          end
        end
      end
    end)

    it("fades each kodo, each of its parts and its trail over several frames at 60 and 30 a second, both sizes and "
      .. "sides (third and fourth reviews)", function()
      for _, faster in ipairs({ 1, 1.25 }) do
        local s = copy(SHIPPED)
        s.Close.Kodos.Speed = { s.Close.Kodos.Speed[1] * faster, s.Close.Kodos.Speed[2] * faster }
        shippedTheme(s)
        for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            for seed = 1, 3 do
              seeded(seed * 7919)
              local run = herd:Begin({ side = side, BodyRect = function() return 1000, 900, size[1], size[2], size[3] end },
                "Close")
              for _, k in ipairs(run.kodos) do
                for _, fps in ipairs({ 60, 30 }) do
                  -- From before it starts, every frame, at each of a few phases against its start. Each part and the
                  -- trail on its own: shown in both frames, its strength (its gradient's larger end) changes by at most
                  -- 0.35 of its Alpha; coming on or going out, it is no wider than a frame's travel or at most that
                  -- strong.
                  local travel = k.v / fps + 1e-6
                  for _, phase in ipairs({ 0, 0.3, 0.7 }) do
                    local was, wide, peak = {}, {}, 0
                    for at = k.t0 - 1 / fps + phase / fps, k.tEnd + 1 / fps, 1 / fps do
                      run:drawKodo(k, at)
                      -- And the kodo's strongest point (over its parts) likewise.
                      local top = 0
                      for _, part in ipairs(k.parts) do
                        if part:IsShown() then top = math.max(top, alpha(part)) end
                      end
                      assert.is_true(math.abs(top - peak) <= 0.35 * 0.8 + 1e-9, string.format("%s %s x%.2f %d fps: "
                        .. "its strongest %.3f to %.3f at %.4f", size[2], side, faster, fps, peak, top, at - k.t0))
                      peak = top
                      for i, t in ipairs({ k.inner, k.texture, k.outer, k.trail or false }) do
                        if t then
                          local most = (i == 4 and 0.45 or 0.8) * 0.35 + 1e-9
                          if t:IsShown() then
                            local a = alpha(t)
                            local l, r = box(t)
                            if was[i] ~= nil then
                              assert.is_true(math.abs(a - was[i]) <= most, string.format("%s %s x%.2f %d fps part %d: %.3f "
                                .. "to %.3f at %.4f after its start", size[2], side, faster, fps, i, was[i], a, at - k.t0))
                            else
                              assert.is_true(a <= most or r - l <= travel, string.format("%s %s x%.2f %d fps part %d came "
                                .. "on at %.3f, %.1f wide, at %.4f", size[2], side, faster, fps, i, a, r - l, at - k.t0))
                            end
                            was[i], wide[i] = a, r - l
                          else
                            assert.is_true(was[i] == nil or was[i] <= most or wide[i] <= travel, string.format("%s %s "
                              .. "x%.2f %d fps part %d went out at %.3f, %.1f wide, at %.4f", size[2], side, faster, fps, i,
                              was[i] or 0, wide[i] or 0, at - k.t0))
                            was[i] = nil
                          end
                        end
                      end
                    end
                  end
                end
              end
              run:Release()
            end
          end
        end
      end
    end)

    it("uncovers the panel and covers it over several frames at 30 a second (fifth review)", function()
      -- What is drawn on the panel over its fill (title, search box, buttons, items) shows only as the hide goes over
      -- Away, and goes as the slab comes up over In: each must take several frames, at most 0.35 of strength a frame.
      shipped()
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = herd:Begin({ side = "RIGHT", BodyRect = function() return 1000, 900, size[1], size[2], size[3] end },
            phase)
          local list = phase == "Open" and { run.totem, run.cap } or {}
          for _, c in ipairs(phase == "Open" and run.columns or run.pieces) do table.insert(list, c.texture) end
          local from = phase == "Open" and SHIPPED.Open.Reveal[2] or 0
          local to = phase == "Open" and SHIPPED.Open.Away[2] or SHIPPED.Close.Slab.In[2]
          for _, offset in ipairs({ 0, 1 / 90, 2 / 90 }) do
            local was = {}
            for at = from + offset - 1 / 30, to + 1 / 30, 1 / 30 do
              run:Draw(at)
              for i, t in ipairs(list) do
                local a = t:IsShown() and alpha(t) or 0
                assert.is_true(math.abs(a - (was[i] or a)) <= 0.35 + 1e-9, string.format("%s %s at %.3f: %.3f to %.3f",
                  size[2], phase, at, was[i] or 0, a))
                was[i] = a
              end
            end
          end
          run:Release()
        end
      end
    end)

    it("draws a cut kodo as three parts that meet, each corner at its strength there, both sides (third review)",
      function()
      shipped()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        seeded(7919)
        local run = herd:Begin({ side = side, BodyRect = function() return 1000, 900, 1000, 458, 1 end }, "Close")
        local checked = 0
        for _, k in ipairs(run.kodos) do
          for _, at in ipairs({ run:arrival(k, run.right + 10), run:arrival(k, run.right - 30),
            run:arrival(k, run.bodyLeft - 5), run:arrival(k, CX) }) do
            if at > k.t0 and at < k.tEnd then
              run:drawKodo(k, at)
              local front = run:frontAt(k, at)
              local spans = {}
              for _, part in ipairs(k.parts) do
                if part:IsShown() then
                  local l, r = box(part)
                  table.insert(spans, { l, r })
                  for kk, c in ipairs(corners(part)) do
                    local x = side == "LEFT" and 2 * run.axis - c[1] or c[1]
                    assert.is_true(near(cornerAlpha(part, kk), run:kodoAt(k, at, x) * 0.8, 1e-6),
                      string.format("%s corner %d: %.4f, at %.1f %.4f", side, kk, cornerAlpha(part, kk), x,
                        run:kodoAt(k, at, x) * 0.8))
                  end
                end
              end
              table.sort(spans, function(p1, p2) return p1[1] < p2[1] end)
              for i = 2, #spans do
                assert.is_true(near(spans[i][1], spans[i - 1][2], 1e-6), "a gap or overlap")
              end
              local l0, r0 = math.max(front, run.xl), math.min(front + k.size, run.xr)
              if side == "LEFT" then l0, r0 = 2 * run.axis - r0, 2 * run.axis - l0 end
              if #spans > 0 then
                assert.is_true(near(spans[1][1], l0, 1e-6) and near(spans[#spans][2], r0, 1e-6))
                checked = checked + 1
              end
            end
          end
        end
        assert.is_true(checked > 10, checked)
        run:Release()
      end
    end)

    it("make no kodo wider than the body", function()
      local s = copy(SHIPPED)
      s.Close.Margin = 0
      shippedTheme(s)
      local capped = 0
      for seed = 1, 6 do
        seeded(seed * 31)
        local run = herd:Begin({ side = "RIGHT", BodyRect = function() return 1000, 900, 400, 120, 1 end }, "Close")
        for _, k in ipairs(run.kodos) do
          assert.is_true(k.size <= 120 + 1e-9, k.size)
          if near(k.size, 120) then capped = capped + 1 end
        end
        run:Release()
      end
      assert.is_true(capped > 0)
    end)

    it("let no kodo's front pass a piece's middle before the piece is trampled, whatever the seed (review 3)", function()
      shipped()
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        for seed = 1, 50 do
          seeded(seed * 7919)
          local run = herd:Begin({ side = "RIGHT", BodyRect = function() return 1000, 900, size[1], size[2], size[3] end },
            "Close")
          for _, p in ipairs(run.pieces) do
            for _, k in ipairs(run.kodos) do
              if k.lane == p.lane then
                -- (Or the kodo shows there below SEEN as it comes in: second review 2.)
                local over = run:arrival(k, p.mx)
                assert.is_true(over >= p.tp - 1e-9 or run:kodoAt(k, over, p.mx) < herd.SEEN - 1e-9,
                  string.format("%s seed %d: a kodo over a piece at %.3f, trampled at %.3f", size[2], seed, over, p.tp))
              end
            end
          end
          run:Release()
        end
      end
    end)

    it("stay inside a small bag and a full one grown by Margin, smoothly, both sides, both phases", function()
      local H = shipped()
      assert.are.same({}, herd:Check(H))
      local report = {}
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 } }) do
        local h, w, sc = size[1], size[2], size[3]
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, phase in ipairs({ "Open", "Close" }) do
            local run = herd:Begin({ side = side, BodyRect = function() return 1000, 900, h, w, sc end }, phase)
            local margin = H[phase].Margin * sc
            for at = 0, run.clear, 0.0025 do
              run:Draw(at)
              inside(run, h, w, margin, w .. " " .. side .. " " .. phase .. " " .. at)
              if phase == "Open" then
                above({ run.totem, run.cap }, 900 - h, "totem " .. at)
              else
                above(run.pieces, 900 - h, "pieces " .. at)
              end
            end
            local d, a = smooth(run, 0, run.clear, 0.0005, 3, w .. " " .. side .. " " .. phase)
            table.insert(report, string.format("%s %s %s: %.2f units, %.3f strength", w, side, phase, d, a))
            run:Release()
          end
        end
      end
      print("largest steps: " .. table.concat(report, "; "))
    end)

    it("show every dust puff, lace, kodo and piece, on a small bag and a full one, whatever the seed", function()
      shipped()
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 } }) do
        for seed = 1, 4 do
          for _, phase in ipairs({ "Open", "Close" }) do
            seeded(seed * 7919)
            local run = herd:Begin({ side = "RIGHT", BodyRect = function() return 1000, 900, size[1], size[2], size[3] end },
              phase)
            local lists = phase == "Open" and { dust = { run.dust, 0.7 }, laces = { run.laces, 1 } }
              or { dust = { run.dust, 0.7 }, kodos = { run.kodos, 0.8 }, pieces = { run.pieces, 1 } }
            for name, list in pairs(lists) do
              for i, a in ipairs(strongest(run, list[1], 0, run.clear, 0.004)) do
                assert.is_true(a / list[2] > 0.5, string.format("%s %s %d seed %d at most %.3f", size[2], name, i, seed, a))
              end
            end
            run:Release()
          end
        end
      end
    end)

    it("throw no piece faster than TRAMPLE_SPEED and land every one, whatever the seed", function()
      shipped()
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        for seed = 1, 60 do
          seeded(seed * 7919)
          local run = herd:Begin({ side = "RIGHT", BodyRect = function() return 1000, 900, size[1], size[2], size[3] end },
            "Close")
          for _, p in ipairs(run.pieces) do
            local vland = p.v0 + p.g * (p.land - p.tp)
            assert.is_true(math.sqrt(p.fly ^ 2 + vland ^ 2) <= herd.TRAMPLE_SPEED * size[3] + 1e-6)
            assert.is_true(p.land <= p.tp + herd.LAND_SHARE * p.life + 1e-9)
          end
          run:Release()
        end
      end
    end)

    it("keep under the cost ceiling on a full bag: pieces, kodos and trails, dust, under 200 textures", function()
      shipped()
      local most, kodos, dust = 0, 0, 0
      for seed = 1, 6 do
        seeded(seed * 104729)
        local run = herd:Begin({ side = "RIGHT", BodyRect = function() return 1000, 900, 1000, 458, 1 end }, "Close")
        assert.is_true(#run.pieces <= 120, #run.pieces)
        for at = 0, run.clear, 0.002 do
          run:Raise(at)
          local n = 0
          for _, t in ipairs(run.taken) do
            if t:IsShown() then n = n + 1 end
          end
          most = math.max(most, n)
          local kn = 0
          for _, k in ipairs(run.kodos) do
            if k.texture:IsShown() then kn = kn + 1 end
          end
          kodos = math.max(kodos, kn)
          dust = math.max(dust, shown(run.dust))
        end
        run:Release()
      end
      print(string.format("most at once on 458 x 1000: %d textures, %d kodos, %d dust", most, kodos, dust))
      assert.is_true(most < 200 and kodos <= 14 and dust <= 40, most .. " " .. kodos .. " " .. dust)
    end)

    it("take odd numbers Check takes without error, smoothly, inside the body grown by Margin", function()
      local cases = {
        function(s) s.Open.Laces, s.Open.Dust, s.Open.Sun, s.Close.Dust, s.Close.Settle = nil, nil, nil, nil, nil end,
        function(s)
          s.Open.Laces.Count, s.Open.Dust.Count, s.Close.Dust.Count = 0, 0, 0
          s.Open.Pelt.Stretch, s.Open.Pelt.Bow, s.Open.Pelt.Lag, s.Close.Slab.Jitter = 0, 0, 0, 0
          s.Open.Totem.Overshoot, s.Close.Kodos.Bob, s.Close.Trample.Fly, s.Close.Trample.Squash = 0, 0, 0, 0
          s.Close.Kodos.Trail = nil
        end,
        function(s)
          s.Open.Margin, s.Close.Margin = 0, 0
          s.Open.Totem.Overshoot = 0
        end,
        function(s)
          s.Open.Totem.Width, s.Open.Totem.CapWidth, s.Open.Totem.CapHeight = 400, 400, 900
          s.Open.Margin = 400
          s.Open.Pelt.Cell, s.Close.Slab.Cell = 1, 1
          s.Close.Kodos.Size, s.Close.Kodos.MaxShare, s.Close.Kodos.PerLane = { 900, 900 }, 1, 9
          s.Open.Dust.Size, s.Close.Dust.Size = { 600, 900 }, { 600, 900 }
          s.Close.Settle.Height = 900
        end,
        function(s)
          s.Close.Trample.Gravity, s.Close.Trample.Spin, s.Close.Trample.Fly = 50, -2000, 3000
          s.Close.Kodos.Speed, s.Close.Kodos.FrameRate, s.Close.Kodos.Frames = { 100, 100 }, 0, 1
          s.Open.Pelt.Lag = herd.LAG_MOST * 0.36
          s.Close.Slab.Jitter = 0.49
        end,
        function(s)
          s.Open.Totem.Time, s.Open.Pelt.Time = { 0, 0.03 }, { 0, 0.06 }
          s.Open.Laces.Time, s.Open.Sun.Time = { 0, 0.06 }, { 0.2, 0.26 }
          s.Close.Kodos.Time, s.Close.Settle.Time = { 0.2, 0.23 }, { 0.3, 0.36 }
          s.Close.Trample.Life, s.Close.Dust.Life, s.Open.Dust.Life = 0.03, 0.03, 0.03
          s.Open.Pelt.Lag = 0
        end,
      }
      for n, change in ipairs(cases) do
        local s = copy(SHIPPED)
        change(s)
        assert.are.same({}, herd:Check(s), n)
        shippedTheme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 30, 20, 1 } }) do
          local h, w, sc = size[1], size[2], size[3]
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            for _, phase in ipairs({ "Open", "Close" }) do
              local run = herd:Begin({ side = side, BodyRect = function() return 1000, 900, h, w, sc end }, phase)
              local margin = (s[phase].Margin or 0) * sc
              for at = 0, run.clear, 0.01 do
                run:Draw(at)
                inside(run, h, w, margin, n .. " " .. w .. " " .. side .. " " .. phase .. " " .. at)
              end
              -- A tiny body (20 x 30) only for containment; smoothness on the small bag, where the times allow it.
              if w > 100 and n ~= 6 then
                smooth(run, 0, run.clear, 0.0005, 3, n .. " " .. side .. " " .. phase)
              end
              run:Release()
            end
          end
        end
      end
    end)
  end)

  describe("runs", function()
    it("lingers on the layer's driver until its last part has gone, then stops it", function()
      local run = herd:Begin(panelOn(), "Close")
      run:Linger(0.2)
      assert.is_true(herd.living[run] == true)
      for _ = 1, math.ceil((run.clear - 0.2) / 0.01) + 2 do step(0.01) end
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)

    it("lingers an open's dust after its Reveal, then lets it go", function()
      local run = herd:Begin(panelOn(), "Open")
      run:Linger()
      assert.is_true(near(run.elapsed, 0.88))
      assert.is_true(herd.living[run] == true)
      for _ = 1, 30 do step(0.01) end
      assert.is_true(run.released)
    end)

    it("gives every texture back to the pool on Release, once", function()
      local run = herd:Begin(panelOn(), "Close")
      local n = #run.taken
      local before = #herd.pool
      run:Raise(0.6)
      run:Release()
      assert.are.equal(before + n, #herd.pool)
      run:Release()
      assert.are.equal(before + n, #herd.pool)
    end)

    it("gives back what it took when its Begin fails part way", function()
      local s = copy(STAMPEDE)
      s.Close.Dust.Colors = { "NoSuchColor" }
      theme(s)
      local function out()
        local pooled, n = {}, 0
        for _, t in ipairs(herd.pool) do pooled[t] = true end
        for _, r in ipairs({ herd:Layer():GetRegions() }) do
          if not pooled[r] then n = n + 1 end
        end
        return n
      end
      local before = out()
      assert.is_false(pcall(herd.Begin, herd, panelOn(), "Close"))
      assert.are.equal(before, out())
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = herd:Begin(panel, "Close")
      run:Linger(0.2)
      local other = herd:Begin(panelOn(), "Close")
      other:Linger(0.2)
      herd:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(herd.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      herd.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = herd:Begin(panelOn(), "Close")
      local good = herd:Begin(panelOn(), "Close")
      bad:Linger(0.2)
      good:Linger(0.2)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(herd.living[good] == true)
      herd.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = herd:Begin(panelOn(), "Close")
      run:Linger(0.2)
      herd:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)
end)
