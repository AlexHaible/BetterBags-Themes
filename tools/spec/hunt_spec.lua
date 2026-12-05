-- hunt_spec.lua -- ns.Hunt (themes/next/Hunt.lua): a Next theme's panel opening as spirit wolves howl while the window
-- is stretched on a hide frame (four bleached bone poles dropping into place round the body and lashed at the corners
-- with sinew knots, sinew laces shooting from the frame to the hide's hem, the hide pulled out from a small slack sheet
-- to the body's rect and springing taut, two spirit wolves rising at the bottom corners and lifting their heads to howl,
-- arcs of sound rising from their muzzles, spirit wisps drifting up); and closing as it is torn down and carried away by
-- a pack of charging spirit wolves (the laces snapping and the hide shuddering, the pack charging across in lanes and
-- seizing the torn pieces in its jaws, the rest fluttering down, the bone frame knocked down, dust and torn grass kicked
-- up) (Panel.Hunt; the Races - Mag'har Orc theme).
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Hunt.lua"))("BetterBags-Themes", ns)
local hunt = ns.Hunt

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

-- The shipped numbers: the Races - Mag'har Orc theme's own Panel.Hunt (themes/next/Maghar.lua), with its palette,
-- art and fill.
local MAGHAR
assert(loadfile(THEMES .. "themes/next/Maghar.lua"))("BetterBags-Themes",
  { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\", RegisterNextTheme = function(t) MAGHAR = t end })
local SHIPPED = MAGHAR.Panel.Hunt
local PALETTE, TEXTURES = MAGHAR.Palette, MAGHAR.Textures

-- The test hunt: the shipped numbers with the body's art tiled every 200 (not 256), so a test of where the art lies sees
-- the tile.
local TEST = copy(SHIPPED)
TEST.Open.Hide.Tile, TEST.Close.Body.Tile = 200, 200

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

local function cornerAt(t, x, y)
  local c, uv = corners(t), { t:GetTexCoord() }
  local best, k0 = math.huge, 1
  for k = 1, 4 do
    local d = (c[k][1] - x) ^ 2 + (c[k][2] - y) ^ 2
    if d < best then best, k0 = d, k end
  end
  return c[k0], uv[2 * k0 - 1], uv[2 * k0], math.sqrt(best)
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

-- The u of a texture's left edge as drawn (the smaller x side), and whether its art runs right to left.
local function facesLeft(t)
  local c, uv = corners(t), { t:GetTexCoord() }
  -- The corner with the least x and the one with the most x: art u at each.
  local lo, hi = 1, 1
  for k = 2, 4 do
    if c[k][1] < c[lo][1] then lo = k end
    if c[k][1] > c[hi][1] then hi = k end
  end
  return uv[2 * lo - 1] > uv[2 * hi - 1]
end

describe("ns.Hunt", function()
  local savedRandom

  local function theme(spec, palette)
    UseNextTheme({ Palette = palette or PALETTE, Textures = TEXTURES, Panel = { Fill = MAGHAR.Panel.Fill,
      Hunt = spec } })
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
    return hunt:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded(start)
    local seed = start or 11
    hunt.Random = function()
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
    for at = t0, t1, dt do
      run:Draw(at)
      for _, t in ipairs(run.taken) do
        local w = was[t]
        local a = t:IsShown() and alpha(t) / math.max(run:owns()[t] or 1, 1e-9) or 0
        local tex = tostring(t:GetTexture())
        if t:IsShown() then
          assert.is_true(finiteQuad(t), what .. " " .. tex .. " not finite at " .. at)
          local x, y = middle(t)
          if w and w[3] > 0 then
            local d = math.sqrt((x - w[1]) ^ 2 + (y - w[2]) ^ 2)
            assert.is_true(d <= most, string.format("%s %s at %.4f moved %.2f", what, tex, at, d))
          end
          was[t] = { x, y, a }
        else
          was[t] = { 0, 0, 0 }
        end
        if w then
          assert.is_true(math.abs(a - w[3]) <= 0.06, string.format("%s %s at %.4f strength %.3f to %.3f", what, tex,
            at, w[3], a))
        end
      end
    end
  end

  -- How fast a point moves (units a second) at most over [from, to], fn(at) giving it.
  local function fastest(fn, from, to, dt)
    local px, py, most = nil, nil, 0
    for at = from, to, dt do
      local x, y = fn(at)
      if px then
        most = math.max(most, math.sqrt((x - px) ^ 2 + (y - py) ^ 2) / dt)
      end
      px, py = x, y
    end
    return most
  end

  before_each(function()
    savedRandom = hunt.Random
    seeded()
    hunt:Init()
    theme(copy(TEST))
  end)

  after_each(function()
    hunt:Init()
    hunt.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Hunt.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Hunt)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive, after those loaded before it", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Hunt.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Hunt }, with.PanelEngines)
    end)

    it("keeps the family's contract", function()
      assert.are.equal(0.95, hunt.BUDGET)
      assert.are.equal(0.03, hunt.MIN_SPAN)
      assert.are.equal(0.12, hunt.FADE_TIME)
      assert.are.equal(0.15, hunt.PANEL_FADE)
      assert.are.equal(5000, hunt.TRAVEL_SPEED)
      for _, name in ipairs({ "Init", "Random", "Spec", "Opens", "Closes", "OpenLock", "OpenTime", "CloseTime",
        "ClearTime", "Layer", "Begin", "ReleasePanel", "Step", "Check" }) do
        assert.are.equal("function", type(hunt[name]), name)
      end
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = hunt:Begin(panelOn(), phase)
        for _, name in ipairs({ "Draw", "Unfold", "Raise", "Linger", "Release" }) do
          assert.are.equal("function", type(run[name]), name)
        end
        assert.are.equal("table", type(run.taken))
        run:Release()
      end
    end)
  end)

  describe("Check", function()
    it("finds nothing wrong with the test hunt, or the shipped numbers", function()
      assert.are.same({}, hunt:Check(copy(TEST), MAGHAR))
      assert.are.same({}, hunt:Check(copy(SHIPPED), MAGHAR))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(TEST)
      s.Open.Bones.Colour = "White"
      s.Close.Pack.Howl = 3
      s.Close.Dust = 4
      s.Open.Wolves = "yes"
      local problems = hunt:Check(s, MAGHAR)
      assert.is_true(has(problems, "Panel.Hunt.Open.Bones.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Hunt.Close.Pack.Howl: no such part"))
      assert.is_true(has(problems, "Panel.Hunt.Close.Dust: a table"))
      assert.is_true(has(problems, "Panel.Hunt.Open.Wolves: a table"))
      assert.are.same({ "Panel.Hunt: a table" }, hunt:Check(4))
    end)

    it("needs a Reveal inside the bank's second, a Hide, the panel faded out by it, Away long and after Reveal, and "
      .. "Reveal and Vanish at least PANEL_FADE", function()
      local s = copy(TEST)
      s.Open.Reveal = { 0.7, 1.2 }
      s.Close.Hide = nil
      local problems = hunt:Check(s, MAGHAR)
      assert.is_true(has(problems, "Panel.Hunt.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Hunt.Close.Hide: more than nothing"))
      s = copy(TEST)
      s.Close.Vanish = { 0.1, 0.5 }
      assert.is_true(has(hunt:Check(s, MAGHAR), "Panel.Hunt.Close.Vanish: ends by Hide"))
      s = copy(TEST)
      s.Open.Away = { 0.85, 1.0 }
      assert.is_true(has(hunt:Check(s, MAGHAR), "Panel.Hunt.Open.Away: from no earlier than Reveal's end"))
      s.Open.Away = { 0.92, 1.0 }
      assert.is_true(has(hunt:Check(s, MAGHAR), "Panel.Hunt.Open.Away: at least 0.12 long"))
      s = copy(TEST)
      s.Open.Reveal, s.Close.Vanish = { 0.8, 0.92 }, { 0.2, 0.3 }
      problems = hunt:Check(s, MAGHAR)
      assert.is_true(has(problems, "Panel.Hunt.Open.Reveal: at least 0.15 long"))
      assert.is_true(has(problems, "Panel.Hunt.Close.Vanish: at least 0.15 long"))
    end)

    it("orders the open: knots and laces after the bones' start, the hide after the laces' start and done by Reveal's "
      .. "start, the wolves done by Reveal's end, the frame grown by Reveal", function()
      local s = copy(TEST)
      s.Open.Bones.Time = { 0.1, 0.5 }
      s.Open.Laces.Time = { 0.05, 0.55 }
      local problems = hunt:Check(s, MAGHAR)
      assert.is_true(has(problems, "Panel.Hunt.Open.Laces.Time: from the bones' start"))
      s = copy(TEST)
      s.Open.Hide.Time = { 0.1, 0.7 }
      assert.is_true(has(hunt:Check(s, MAGHAR), "Panel.Hunt.Open.Hide.Time: from the laces' start"))
      s.Open.Hide.Time = { 0.3, 0.8 }
      assert.is_true(has(hunt:Check(s, MAGHAR), "Panel.Hunt.Open.Hide.Time: done by Reveal's start"))
      s = copy(TEST)
      s.Open.Laces.Time = { 0.2, 0.8 }
      assert.is_true(has(hunt:Check(s, MAGHAR), "Panel.Hunt.Open.Laces.Time: taut by Reveal's start"))
      s = copy(TEST)
      s.Open.Wolves.Time = { 0.05, 1.0 }
      assert.is_true(has(hunt:Check(s, MAGHAR), "Panel.Hunt.Open.Wolves.Time: gone by Reveal's end"))
      s = copy(TEST)
      s.Open.Bones.Time, s.Open.Bones.Stagger = { 0, 0.6 }, 0.1
      problems = hunt:Check(s, MAGHAR)
      assert.is_true(has(problems, "Panel.Hunt.Open.Bones.Time: every bone down by Reveal's start"))
      s = copy(TEST)
      s.Open.Knots.Time = 0.4
      assert.is_true(has(hunt:Check(s, MAGHAR), "Panel.Hunt.Open.Knots.Time: tied by Reveal's end"))
    end)

    it("holds every eased growth to PANEL_FADE or more (a size change under 0.35 a frame at 30 a second)", function()
      local s = copy(TEST)
      s.Open.Bones.Time = { 0, 0.12 }
      s.Open.Knots.Time = 0.12
      s.Open.Laces.Time = { 0.2, 0.3 }
      s.Open.Hide.Time = { 0.24, 0.36 }
      s.Open.Wolves.Time = { 0.05, 0.3 }
      s.Close.Pack.Time = { 0.3, 0.4 }
      local problems = hunt:Check(s, MAGHAR)
      for _, want in ipairs({ "Open.Bones.Time: at least 0.15 long", "Open.Knots.Time: at least 0.15 long",
        "Open.Laces.Time: at least 0.15 long", "Open.Hide.Time: at least 0.15 long",
        "Open.Wolves.Time: at least 0.27 long", "Close.Pack.Time: at least 0.15 long" }) do
        assert.is_true(has(problems, "Panel.Hunt." .. want), want)
      end
      assert.is_true(1.5 / hunt.PANEL_FADE / 30 <= 0.35)
    end)

    it("orders the close: the body up by Vanish over FADE_TIME, the snap from the body half in, the pack from Vanish's "
      .. "end and the snap's start, the bones knocked from the pack's start", function()
      local s = copy(TEST)
      s.Close.Body.In = { 0, 0.15 }
      s.Close.Pack.Time = { 0.25, 1.0 }
      local problems = hunt:Check(s, MAGHAR)
      assert.is_true(has(problems, "Panel.Hunt.Close.Body.In: up by Vanish's start"))
      assert.is_true(has(problems, "Panel.Hunt.Close.Pack.Time: from Vanish's end"))
      s = copy(TEST)
      s.Close.Body.In = { 0, 0.08 }
      assert.is_true(has(hunt:Check(s, MAGHAR), "Panel.Hunt.Close.Body.In: at least 0.12 long"))
      s = copy(TEST)
      s.Close.Snap.Time = { 0.02, 0.2 }
      assert.is_true(has(hunt:Check(s, MAGHAR), "Panel.Hunt.Close.Snap.Time: from the body half in"))
      s = copy(TEST)
      s.Close.Snap.Time = { 0.35, 0.5 }
      assert.is_true(has(hunt:Check(s, MAGHAR), "Panel.Hunt.Close.Pack.Time: from the snap's start"))
      s = copy(TEST)
      s.Close.Bones.Time = { 0.2, 0.8 }
      assert.is_true(has(hunt:Check(s, MAGHAR), "Panel.Hunt.Close.Bones.Time: from the pack's start"))
    end)

    it("needs what a run needs of each part, and art for every part it draws", function()
      local s = copy(TEST)
      s.Open.Bones.Width = nil
      s.Open.Knots.Size = nil
      s.Open.Laces.Time = nil
      s.Open.Hide.Start = nil
      s.Open.Wolves.FrameRate = nil
      s.Open.Rings.Life = nil
      s.Open.Wisps.Size = nil
      s.Close.Body.Cell = nil
      s.Close.Pack.Speed = nil
      s.Close.Bones.Time = nil
      s.Close.Dust.Life = nil
      s.Close.Snap.Time = nil
      local problems = hunt:Check(s, MAGHAR)
      for _, want in ipairs({ "Open.Bones.Width: more than nothing", "Open.Knots.Size: more than nothing",
        "Open.Laces.Time: two numbers from 0", "Open.Hide.Start: a share more than nothing, at most 1",
        "Open.Wolves.FrameRate: more than nothing", "Open.Rings.Life: more than nothing",
        "Open.Wisps.Size: two numbers more than nothing", "Close.Body.Cell: more than nothing",
        "Close.Pack.Speed: more than nothing", "Close.Bones.Time: two numbers from 0",
        "Close.Dust.Life: more than nothing", "Close.Snap.Time: two numbers from 0" }) do
        assert.is_true(has(problems, "Panel.Hunt." .. want), want)
      end
      s = copy(TEST)
      for _, P in ipairs({ s.Open.Bones, s.Open.Knots, s.Open.Laces, s.Open.Hide, s.Open.Wolves, s.Open.Rings,
        s.Open.Wisps, s.Close.Body, s.Close.Pack, s.Close.Bones }) do
        P.Texture = nil
      end
      s.Open.Bones.End, s.Close.Bones.End, s.Close.Dust.Textures = nil, nil, nil
      problems = hunt:Check(s, MAGHAR)
      for _, path in ipairs({ "Open.Bones.Texture", "Open.Knots.Texture", "Open.Laces.Texture", "Open.Hide.Texture",
        "Open.Wolves.Texture", "Open.Rings.Texture", "Open.Wisps.Texture", "Close.Body.Texture", "Close.Pack.Texture",
        "Close.Bones.Texture", "Open.Bones.End", "Close.Bones.End" }) do
        assert.is_true(has(problems, "Panel.Hunt." .. path .. ": a texture"), path)
      end
      assert.is_true(has(problems, "Panel.Hunt.Close.Dust.Textures: a texture or a list of them"))
      -- Cords to snap need their art; none to snap need none.
      s = copy(TEST)
      s.Close.Snap.Texture = nil
      assert.is_true(has(hunt:Check(s, MAGHAR), "Panel.Hunt.Close.Snap.Texture: a texture"))
      s.Close.Snap.Laces = 0
      assert.is_false(has(hunt:Check(s, MAGHAR), "Close.Snap.Texture"))
    end)

    it("refuses what the runtime cannot run: counts, shares, places, sides, sizes out of range", function()
      local s = copy(TEST)
      s.Open.Laces.Count = 2.5
      s.Open.Wisps.Count = -1
      s.Open.Bones.Band = { 0.8, 0.2 }
      s.Open.Bones.EndAt = 0
      s.Open.Bones.Stagger = -0.1
      s.Open.Hide.Slack = 0.5
      s.Open.Hide.Start = 1.5
      s.Open.Hide.Overshoot = 1
      s.Open.Hide.Cells = 0
      s.Open.Wolves.Places = { "BOTTOMLEFT" }
      s.Open.Wolves.Paws = { 0.5, 1.5 }
      s.Open.Wolves.Frames = 0
      s.Close.Body.Jitter = 0.5
      s.Close.Pack.From = "LEFT"
      s.Close.Pack.Jaws = { 2, 0.4 }
      s.Close.Pack.Lanes = 0
      s.Close.Scraps.Flap = -1
      s.Close.Snap.Tremble = -2
      s.Close.Bones.Sides = { Full = { LEFT = { At = 1, Width = 2 } } }
      s.Close.Bones.Corners = { Small = { "TOPLEFT" } }
      local problems = hunt:Check(s, MAGHAR)
      for _, want in ipairs({ "Open.Laces.Count: a whole number from 0", "Open.Wisps.Count: a whole number from 0",
        "Open.Bones.Band: two shares", "Open.Bones.EndAt: a share more than nothing, at most 1",
        "Open.Bones.Stagger: no less than nothing", "Open.Hide.Slack: a share from 0, below a half",
        "Open.Hide.Start: a share more than nothing, at most 1", "Open.Hide.Overshoot: a share from 0, below 1",
        "Open.Hide.Cells: a whole number from 1", "Open.Wolves.Places: corners by side",
        "Open.Wolves.Paws: a point on its canvas", "Open.Wolves.Frames: a whole number from 1",
        "Close.Body.Jitter: a share from 0, below a half", "Close.Pack.From: OUTER or INNER",
        "Close.Pack.Jaws: a point on its canvas", "Close.Pack.Lanes: a whole number from 1",
        "Close.Scraps.Flap: no less than nothing", "Close.Snap.Tremble: no less than nothing",
        "Close.Bones.Sides: by size (Full, Small)", "Close.Bones.Corners: by size (Full, Small)" }) do
        assert.is_true(has(problems, "Panel.Hunt." .. want), want)
      end
    end)

    it("names a colour or texture its theme does not have, every one a part names, in lists too (Troll review 3)",
      function()
      local s = copy(TEST)
      s.Open.Bones.End, s.Open.Rings.Color, s.Open.Hide.Tint, s.Open.Hide.Hem = "NoEnd", "Nope", "Nope2", "NoHem"
      s.Open.Wisps.Colors = { "Spirit", "Nope3" }
      s.Close.Dust.Textures = { "MagharDust", "NoBit" }
      s.Close.Dust.Colors = { "Nope4" }
      s.Close.Snap.Color = "Nope5"
      s.Close.Pack.Color = "Nope6"
      s.Close.Body.Rim, s.Close.Body.RimColor, s.Close.Bones.Knot = "NoRim", "Nope7", "NoKnot"
      local problems = hunt:Check(s, MAGHAR)
      for _, want in ipairs({ "Open.Bones.End: no texture named NoEnd", "Open.Rings.Color: no color named Nope",
        "Open.Hide.Tint: no color named Nope2", "Open.Hide.Hem: no texture named NoHem",
        "Open.Wisps.Colors: no color named Nope3", "Close.Dust.Textures: no texture named NoBit",
        "Close.Dust.Colors: no color named Nope4", "Close.Snap.Color: no color named Nope5",
        "Close.Pack.Color: no color named Nope6", "Close.Body.Rim: no texture named NoRim",
        "Close.Body.RimColor: no color named Nope7", "Close.Bones.Knot: no texture named NoKnot" }) do
        assert.is_true(has(problems, "Panel.Hunt." .. want), want)
      end
      s = copy(TEST)
      s.Open.Rings.Color, s.Open.Bones.End, s.Close.Pack.Texture = { 1, 0, 0, 1 }, "Interface\\t.png", 12345
      assert.are.same({}, hunt:Check(s, MAGHAR))
      assert.is_true(has(hunt:Check(copy(SHIPPED), { Palette = {}, Textures = {} }),
        "Panel.Hunt.Open.Bones.Texture: no texture named MagharBone"))
      -- What Check refuses, Begin cannot draw.
      s = copy(TEST)
      s.Close.Dust.Colors = { "Nope" }
      theme(s)
      assert.is_false(pcall(hunt.Begin, hunt, panelOn(), "Close"))
    end)

    it("names a colour or texture as BetterBags resolves it: the theme's own, else what it inherits from Default",
      function()
      local raw = { Palette = {}, Textures = {} }
      local only = { Open = { Reveal = { 0.72, 0.92 }, Away = { 0.92, 1.1 },
        Knots = { Texture = "Glow", Color = "White", Size = 28, Time = 0.15 },
        Bones = { Texture = "Glow", End = "Glow", Color = "White", Width = 16, Time = { 0, 0.45 } } } }
      local problems = hunt:Check(only, raw)
      assert.is_false(has(problems, "Open.Knots.Color"))
      assert.is_false(has(problems, "Open.Knots.Texture"))
      only.Open.Knots.Color = "NoSuchColour"
      assert.is_true(has(hunt:Check(only, raw), "Panel.Hunt.Open.Knots.Color: no color named NoSuchColour"))
    end)

    it("caps what a run makes, each part and together", function()
      local s = copy(TEST)
      s.Open.Laces.Count = hunt.MAX_LACES + 1
      s.Open.Wolves.Count = hunt.MAX_WOLVES + 1
      s.Open.Rings.Count = hunt.MAX_RINGS + 1
      s.Open.Wisps.Count = hunt.MAX_MOTES + 1
      s.Open.Hide.Cells = hunt.HIDE_CELLS + 1
      s.Close.Pack.Count = hunt.MAX_PACK + 1
      s.Close.Pack.Lanes = hunt.MAX_PACK + 1
      s.Close.Snap.Laces = hunt.MAX_CORDS + 1
      s.Close.Dust.Count = hunt.MAX_MOTES + 1
      local problems = hunt:Check(s, MAGHAR)
      for _, want in ipairs({ "Open.Laces.Count: at most " .. hunt.MAX_LACES,
        "Open.Wolves.Count: at most " .. hunt.MAX_WOLVES, "Open.Rings.Count: at most " .. hunt.MAX_RINGS,
        "Open.Wisps.Count: at most " .. hunt.MAX_MOTES, "Open.Hide.Cells: at most " .. hunt.HIDE_CELLS,
        "Close.Pack.Count: at most " .. hunt.MAX_PACK, "Close.Pack.Lanes: at most " .. hunt.MAX_PACK,
        "Close.Snap.Laces: at most " .. hunt.MAX_CORDS, "Close.Dust.Count: at most " .. hunt.MAX_MOTES }) do
        assert.is_true(has(problems, "Panel.Hunt." .. want), want)
      end
      assert.are.equal(36, hunt.HIDE_CELLS)
      assert.are.equal(40, hunt.MAX_CELLS)
      -- Together: the laces (two quads each, on four sides), wolves, their rings and the wisps.
      s = copy(TEST)
      s.Open.Laces.Count, s.Open.Wolves.Count, s.Open.Rings.Count = hunt.MAX_LACES, 2, 3
      s.Open.Wisps.Count = hunt.OPEN_EXTRA - 8 * hunt.MAX_LACES - 2 - 6 + 1
      assert.is_true(has(hunt:Check(s, MAGHAR), "Panel.Hunt.Open.Wisps.Count: at most " .. hunt.OPEN_EXTRA
        .. " with the laces, wolves and rings"))
      s.Open.Wisps.Count = s.Open.Wisps.Count - 1
      assert.are.same({}, hunt:Check(s, MAGHAR))
      -- Without the wisps, the rings are the last of them.
      s = copy(TEST)
      s.Open.Wisps = nil
      s.Open.Laces.Count, s.Open.Wolves.Count, s.Open.Rings.Count = hunt.MAX_LACES, hunt.MAX_WOLVES, hunt.MAX_RINGS
      local over = 8 * hunt.MAX_LACES + hunt.MAX_WOLVES * (1 + hunt.MAX_RINGS) > hunt.OPEN_EXTRA
      assert.are.equal(over, (has(hunt:Check(s, MAGHAR), "Panel.Hunt.Open.Rings.Count: at most " .. hunt.OPEN_EXTRA)))
    end)

    it("takes fewer textures than the cost ceiling for any data Check takes, by construction: the open under 100, the "
      .. "close under 164", function()
      assert.is_true(hunt.OPEN_PARTS + hunt.HIDE_CELLS + hunt.OPEN_EXTRA < 100)
      -- Each piece is two quads (its rim under it).
      assert.is_true(2 * hunt.MAX_CELLS + hunt.CLOSE_PARTS + hunt.MAX_PACK + hunt.MAX_CORDS + hunt.MAX_MOTES < 164)
      local s = copy(SHIPPED)
      s.Open.Laces.Count, s.Open.Wolves.Count, s.Open.Rings.Count = 2, hunt.MAX_WOLVES, 2
      s.Open.Wisps.Count = hunt.OPEN_EXTRA - 16 - hunt.MAX_WOLVES * 3
      s.Close.Pack.Count, s.Close.Snap.Laces, s.Close.Dust.Count = hunt.MAX_PACK, hunt.MAX_CORDS, hunt.MAX_MOTES
      s.Close.Body.Cell = 10
      assert.are.same({}, hunt:Check(s, MAGHAR))
      theme(s)
      for _, size in ipairs({ { 800, 900, 0.75 }, { 1000, 458, 1 }, { 210, 151.2, 0.7 }, { 1400, 2000, 1 },
        { 1000, 30, 1 } }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = hunt:Begin(bodyOn("RIGHT", size[1] * size[3], size[2] * size[3], size[3]), phase)
          local cap = phase == "Open" and 100 or 164
          assert.is_true(#run.taken < cap, string.format("%s %s x %s takes %d", phase, size[2], size[1], #run.taken))
          run:Release()
        end
      end
    end)

    it("needs the part each part belongs to", function()
      local s = copy(TEST)
      s.Open.Bones, s.Open.Wolves, s.Close.Pack = nil, nil, nil
      local problems = hunt:Check(s, MAGHAR)
      for _, want in ipairs({ "Open.Knots: needs Bones", "Open.Laces: needs Bones", "Open.Rings: needs Wolves",
        "Close.Body: needs Pack", "Close.Scraps: needs Pack", "Close.Bones: needs Pack", "Close.Dust: needs Pack" }) do
        assert.is_true(has(problems, "Panel.Hunt." .. want), want)
      end
      s = copy(TEST)
      s.Open.Hide, s.Close.Body = nil, nil
      problems = hunt:Check(s, MAGHAR)
      for _, want in ipairs({ "Open.Laces: needs Hide", "Close.Snap: needs Body", "Close.Pack: needs Body" }) do
        assert.is_true(has(problems, "Panel.Hunt." .. want), want)
      end
      s = copy(TEST)
      s.Open.Knots, s.Open.Rings = nil, nil
      assert.is_true(has(hunt:Check(s, MAGHAR), "Panel.Hunt.Open.Wisps: needs Knots or Rings"))
      assert.are.same({}, hunt:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3,
        Vanish = { 0, 0.3 } } }, MAGHAR))
      s = copy(TEST)
      s.Open.Laces, s.Open.Wolves, s.Open.Rings, s.Open.Wisps = nil, nil, nil, nil
      s.Close.Snap, s.Close.Scraps, s.Close.Bones, s.Close.Dust = nil, nil, nil, nil
      assert.are.same({}, hunt:Check(s, MAGHAR))
    end)

    it("needs every window and life long enough, and numbers that are finite", function()
      local s = copy(TEST)
      s.Close.Snap.Time = { 0.06, 0.07 }
      s.Close.Bones.Time = { 0.32, 0.33 }
      local problems = hunt:Check(s, MAGHAR)
      assert.is_true(has(problems, "Panel.Hunt.Close.Snap.Time: at least 0.03 long"))
      assert.is_true(has(problems, "Panel.Hunt.Close.Bones.Time: at least 0.03 long"))
      s = copy(TEST)
      s.Open.Wisps.Life = 0.05
      s.Open.Rings.Life = { 0.2, 0.3 }
      s.Close.Dust.Life = 0.2
      problems = hunt:Check(s, MAGHAR)
      assert.is_true(has(problems, "Panel.Hunt.Open.Wisps.Life: at least 0.24 long"))
      assert.is_true(has(problems, "Panel.Hunt.Open.Rings.Life: at least 0.24 long"))
      assert.is_true(has(problems, "Panel.Hunt.Close.Dust.Life: at least 0.24 long"))
      s = copy(TEST)
      s.Open.Knots.Size = math.huge
      s.Close.Scraps.Fall = 0 / 0
      s.Close.Pack.Time = { 0.3, math.huge }
      s.Open.Bones.Width = -math.huge
      problems = hunt:Check(s, MAGHAR)
      for _, path in ipairs({ "Open.Knots.Size", "Close.Scraps.Fall", "Close.Pack.Time", "Open.Bones.Width" }) do
        assert.is_true(has(problems, "Panel.Hunt." .. path), path)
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
      each(SHIPPED, hunt.KEYS, "Hunt")
      each(O, hunt.OPEN_KEYS, "Open")
      for _, n in ipairs({ "Bones", "Knots", "Laces", "Hide", "Wolves", "Rings", "Wisps" }) do
        each(O[n], hunt[n:upper() .. "_KEYS"], n)
      end
      each(C, hunt.CLOSE_KEYS, "Close")
      for _, n in ipairs({ "Snap", "Body", "Pack", "Scraps", "Dust" }) do
        each(C[n], hunt[n:upper() .. "_KEYS"], n)
      end
      each(C.Bones, hunt.FALL_KEYS, "Close.Bones")
      local named = {
        { hunt.OPEN_KEYS, { "Reveal", "Away", "Margin", "Bones", "Knots", "Laces", "Hide", "Wolves", "Rings", "Wisps" } },
        { hunt.BONES_KEYS, { "Texture", "End", "Color", "Width", "Time", "Stagger", "Over", "Band", "EndAt" } },
        { hunt.KNOTS_KEYS, { "Texture", "Color", "Size", "Time" } },
        { hunt.LACES_KEYS, { "Texture", "Color", "Count", "Width", "Time" } },
        { hunt.HIDE_KEYS, { "Texture", "Tile", "Cells", "Start", "Slack", "Time", "Overshoot", "Tint", "Hem" } },
        { hunt.WOLVES_KEYS, { "Texture", "Color", "Count", "Size", "Places", "Time", "Rise", "FrameRate", "Paws",
          "Muzzle" } },
        { hunt.RINGS_KEYS, { "Texture", "Color", "Count", "Every", "Size", "Life" } },
        { hunt.WISPS_KEYS, { "Texture", "Colors", "Count", "Size", "Life", "Rise" } },
        { hunt.CLOSE_KEYS, { "Hide", "Vanish", "Margin", "Snap", "Body", "Pack", "Scraps", "Bones", "Dust" } },
        { hunt.SNAP_KEYS, { "Time", "Tremble", "Laces", "Whip" } },
        { hunt.BODY_KEYS, { "Texture", "Tile", "In", "Cell", "Jitter", "Rim", "RimColor", "RimWidth" } },
        { hunt.PACK_KEYS, { "Texture", "Color", "Count", "Size", "Time", "Lanes", "Speed", "FrameRate", "From",
          "Jaws" } },
        { hunt.SCRAPS_KEYS, { "Flap", "Spin", "Fall" } },
        { hunt.FALL_KEYS, { "Texture", "Time", "Fall", "Spin", "Knot", "KnotSize", "Sides", "Corners" } },
        { hunt.DUST_KEYS, { "Texture", "Textures", "Colors", "Count", "Size", "Life" } },
      }
      for _, n in ipairs(named) do
        for _, k in ipairs(n[2]) do assert.is_true(n[1][k] == true, k) end
      end
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(hunt:Spec())
      assert.is_false(hunt:Opens())
      assert.is_false(hunt:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.is_true(hunt:Opens() and hunt:Closes())
      assert.are.equal(0.92, hunt:OpenTime())
      assert.are.equal(0.92, hunt:OpenLock())
      assert.are.equal(0.3, hunt:CloseTime())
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
              local run = hunt:Begin(panel, phase)
              local bound = hunt:ClearTime(phase, panel)
              assert.is_true(run.clear <= bound + 1e-9, string.format("%s %s %s %s x %s: lingers %.3f past %.3f", which,
                phase, seed, size[2], size[1], run.clear, bound))
              assert.is_true(bound <= run.clear + 1.5, string.format("%s %s %s: %.3f for %.3f", which, phase, size[2],
                bound, run.clear))
              if size[1] <= UIParent:GetHeight() and size[2] <= UIParent:GetWidth() then
                assert.is_true(run.clear <= hunt:ClearTime(phase) + 1e-9, which .. " " .. phase .. " no body "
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
      assert.is_true(near(hunt:ClearTime("Open"), 0.5))
      assert.is_true(near(hunt:ClearTime("Close"), 0.3))
      -- The bones knocked last of all: the bound waits for them too.
      s = copy(TEST)
      s.Close.Bones.Time = { 0.32, 4 }
      theme(s)
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        local panel = bodyOn("RIGHT", size[1], size[2], size[3])
        local run = hunt:Begin(panel, "Close")
        assert.is_true(run.clear >= 4, run.clear)
        assert.is_true(run.clear <= hunt:ClearTime("Close", panel) + 1e-9)
        run:Release()
      end
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels and Avalanche's, taking no mouse", function()
      local layer = hunt:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(55, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = hunt:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(hunt:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("stretching the hide on a bone frame as the wolves howl", function()
    it("shows the panel over its Reveal, none before", function()
      local run = hunt:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.5))
      assert.are.equal(0, run:Unfold(0.72))
      assert.is_true(near(run:Unfold(0.82), smoothstep(0.72, 0.92, 0.82)))
      assert.are.equal(1, run:Unfold(0.92))
      run:Release()
    end)

    it("lays each bone along its side, Over outside the body, crossing the next at the corners, in one sweep round "
      .. "it", function()
      local run = hunt:Begin(panelOn(), "Open")
      assert.are.equal(4, #run.bones)
      local o = 20
      -- At rest: inner side up its left, the top from inner to outer, the outer side down, the bottom back.
      local want = {
        INNER = { L - o, 300 - o, 0, 1 }, TOP = { L - o, 900 + o, 1, 0 },
        OUTER = { 1400 + o, 900 + o, 0, -1 }, BOTTOM = { 1400 + o, 300 - o, -1, 0 } }
      for i, b in ipairs(run.bones) do
        local w = want[b.side]
        assert.is_not_nil(w, b.side)
        local x, y, tx, ty, J = run:boneAt(b, 2)
        -- The tail sticks out past the crossing by e, along the bone's way back.
        assert.is_true(near(x + tx * b.e, w[1], 1e-6) and near(y + ty * b.e, w[2], 1e-6),
          string.format("%s tail %.2f %.2f", b.side, x, y))
        assert.is_true(near(tx, w[3]) and near(ty, w[4]), b.side)
        local side = (b.side == "INNER" or b.side == "OUTER") and 600 or 400
        assert.is_true(near(J, side + 2 * (o + b.e), 1e-6), b.side .. " " .. J)
        -- In sweep order, Stagger apart.
        assert.is_true(near(b.b0, 0 + (i - 1) * 0.05), b.side)
      end
      assert.are.same({ "INNER", "TOP", "OUTER", "BOTTOM" }, { run.bones[1].side, run.bones[2].side, run.bones[3].side,
        run.bones[4].side })
      run:Release()
    end)

    it("grows each bone from its end, its knobbly end at the growing tip, dropping in from outside, settling with no "
      .. "jump, no faster than TRAVEL_SPEED", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = hunt:Begin(panelOn(side), "Open")
        for _, b in ipairs(run.bones) do
          local wasJ, wasD, over = 0, nil, 0
          for at = b.b0, b.b0 + b.dur + 0.1, 1 / 240 do
            local _, _, _, _, J, _, _, d = run:boneAt(b, at)
            assert.is_true(J >= 0)
            over = math.max(over, J - b.len)
            if wasD then
              assert.is_true(d <= wasD + 1e-9, "drops in, never back out")
            end
            wasJ, wasD = J, d
          end
          -- It went past its rest (a little) and came back to it.
          assert.is_true(over > 0 and over <= 8 + 1e-6, b.side .. " " .. over)
          assert.is_true(near(wasJ, b.len, 1e-6) and near(wasD, 0, 1e-9), b.side)
          -- The tip's whole speed (along and across together).
          local most = fastest(function(at)
            local x, y, tx, ty, J = run:boneAt(b, at)
            return x + tx * J, y + ty * J
          end, b.b0, b.b0 + b.dur, 0.0005)
          assert.is_true(most <= hunt.TRAVEL_SPEED + 1e-3, b.side .. " " .. most)
          -- The knob at the tip: run:Draw shows the tip's End art with its joint at the bone's tip.
          run:Draw(b.b0 + 0.5 * b.dur)
          local x, y, tx, ty, J = run:boneAt(b, b.b0 + 0.5 * b.dur)
          local px, py = x + tx * J, y + ty * J
          if side == "LEFT" then px = 2400 - px end
          local mx, my = middle(b.tip)
          assert.is_true(tostring(b.tip:GetTexture()):find("bone_end", 1, true) ~= nil)
          -- The joint (EndAt of the knob's length) is at the tip: the knob's middle is behind it.
          local back = (0.85 - 0.5) * b.Lend
          local wx = px - (side == "LEFT" and -tx or tx) * back
          assert.is_true(near(mx, wx, 1e-3) and near(my, py - ty * back, 1e-3), string.format("%s %s knob %.2f %.2f "
            .. "not %.2f %.2f", side, b.side, mx, my, wx, py - ty * back))
        end
        run:Release()
      end
      -- On a huge body each is drawn out, its tip still no faster than TRAVEL_SPEED.
      local run = hunt:Begin(bodyOn("RIGHT", 4000, 3000), "Open")
      for _, b in ipairs(run.bones) do
        assert.is_true(b.dur > 0.45, b.side .. " drawn out")
        local most = fastest(function(at)
          local x, y, tx, ty, J = run:boneAt(b, at)
          return x + tx * J, y + ty * J
        end, b.b0, b.b0 + b.dur, 0.0005)
        assert.is_true(most <= hunt.TRAVEL_SPEED + 1e-3, b.side .. " " .. most)
      end
      run:Release()
    end)

    it("tiles each bone along its length at the art's aspect, no seam moving as it grows", function()
      local run = hunt:Begin(panelOn(), "Open")
      local b = run.bones[1]
      assert.is_true(near(b.H, 16 / 0.6, 1e-9))
      local was
      for _, at in ipairs({ 0.15, 0.25, 0.35, 0.6 }) do
        run:Draw(at)
        if b.shaft:IsShown() then
          -- u along the shaft: a repeat every 8 of its canvas's height (bone.png is 256 x 32).
          local x, y = run:boneAt(b, at)
          local c, u = cornerAt(b.shaft, x, y)
          local d = math.abs(c[2] - y)
          assert.is_true(near(u, d / (b.H * 8), 1e-6), at .. " " .. u)
          if was then assert.is_true(near(u, was, 1e-6), "the shaft's tail keeps its u") end
          was = u
        end
      end
      assert.is_not_nil(was)
      run:Release()
    end)

    it("ties a knot at each crossing once both its bones have reached it, growing in smoothly, turning into place",
      function()
      local run = hunt:Begin(panelOn(), "Open")
      assert.are.equal(4, #run.knots)
      local o = 20
      local want = { TOPINNER = { L - o, 900 + o }, TOPOUTER = { 1400 + o, 900 + o },
        BOTTOMOUTER = { 1400 + o, 300 - o }, BOTTOMINNER = { L - o, 300 - o } }
      for _, k in ipairs(run.knots) do
        local w = want[k.corner]
        assert.is_true(near(k.x, w[1]) and near(k.y, w[2]), k.corner)
        -- Both bones there by then.
        for _, b in ipairs(k.bones) do
          local x, y, tx, ty, J = run:boneAt(b, k.born)
          local px, py = x + tx * J, y + ty * J
          assert.is_true((px - k.x) * tx + (py - k.y) * ty >= -1e-6, k.corner .. " " .. b.side)
        end
        local _, _, half0, _, a0 = run:knotAt(k, k.born - 0.001)
        assert.are.equal(0, a0)
        local was, wasAng = half0, nil
        for at = k.born, k.born + 0.3, 1 / 30 do
          local _, _, half, ang = run:knotAt(k, at)
          assert.is_true(half >= was - 1e-9 and half - was <= 0.35 * 14 + 1e-9, "grows smoothly")
          if wasAng then assert.is_true(math.abs(ang) <= math.abs(wasAng) + 1e-9, "turns into place") end
          was, wasAng = half, ang
        end
        assert.is_true(near(was, 14, 1e-6) and near(wasAng, 0, 1e-9))
      end
      run:Release()
    end)

    it("shoots the laces from the frame to the hide's hem, following both ends, slack then taut, no jump", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = hunt:Begin(panelOn(side), "Open")
        assert.are.equal(12, #run.laces)
        for i, l in ipairs(run.laces) do
          -- Not before the bone has reached its hole on the frame.
          local _, _, _, _, J = run:boneAt(l.bone, l.born)
          assert.is_true(J >= l.at - 1e-6, "the bone reached " .. i)
          local slack, taut
          local was
          for at = l.born, 0.9, 1 / 60 do
            local fx, fy, hx, hy, ex, ey, sag, a = run:laceAt(l, at)
            -- The frame end on the bone, where it is now.
            local bx, by, btx, bty = run:boneAt(l.bone, at)
            assert.is_true(near(fx, bx + btx * l.at, 1e-6) and near(fy, by + bty * l.at, 1e-6), "on the bone " .. i)
            -- The hide end where the hide's hem is now.
            local mx, my = run:hemPoint(l.hem, l.f, at)
            assert.is_true(near(hx, mx, 1e-6) and near(hy, my, 1e-6), "at the hem " .. i)
            if at > l.born + l.shoot then
              assert.is_true(near(ex, hx, 1e-6) and near(ey, hy, 1e-6), "shot to the hem " .. i)
            end
            if at < l.born + 0.05 and sag > 0 then slack = true end
            if at >= 0.56 then
              assert.is_true(sag <= 1e-9, "taut " .. i)
              taut = true
            end
            if was then
              assert.is_true(math.abs(sag - was[1]) <= 0.35 * math.max(was[2], 1) + 1e-6, "the sag smoothly " .. i)
              assert.is_true(math.abs(a - was[3]) <= 0.35, "fades in by time " .. i)
            end
            was = { sag, math.sqrt((hx - fx) ^ 2 + (hy - fy) ^ 2), a }
          end
          assert.is_true(slack and taut, "slack then taut " .. i)
        end
        run:Release()
      end
    end)

    it("draws the hide as the body's art on a mesh of at most 36 cells that tiles the body at rest, at the art's Tile, "
      .. "both sides", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = hunt:Begin(panelOn(side), "Open")
        assert.is_true(#run.hide <= 36 and #run.hide >= 16, #run.hide)
        run:Draw(0.75)
        local sum = 0
        for _, c in ipairs(run.hide) do
          sum = sum + area(c.texture)
          local v = c.v[1]
          local p, u, vv, d = cornerAt(c.texture, side == "RIGHT" and v.px or 2400 - v.px, v.py)
          assert.is_true(d < 1e-6, side .. " " .. d)
          assert.is_true(near(u, (p[1] - 1000) / 200, 1e-6) and near(vv, (900 - p[2]) / 200, 1e-6), side)
        end
        assert.is_true(near(sum, 400 * 600, 1e-3), sum)
        run:Release()
      end
    end)

    it("starts the hide small and slack near the middle, every vertex at its place on the body's rect by its end, "
      .. "overshooting a little first", function()
      local run = hunt:Begin(panelOn(), "Open")
      local H0, H1 = 0.24, 0.7
      local m0 = run:meshAt(H0)
      local l, r, b, tp = math.huge, -math.huge, math.huge, -math.huge
      for j = 0, run.mesh.rows do
        for i = 0, run.mesh.cols do
          local p = m0[j][i]
          l, r, b, tp = math.min(l, p.x), math.max(r, p.x), math.min(b, p.y), math.max(tp, p.y)
        end
      end
      assert.is_true(r - l <= 0.5 * 400 and tp - b <= 0.5 * 600, (r - l) .. " " .. (tp - b))
      assert.is_true(math.abs((l + r) / 2 - 1200) <= 20 and math.abs((b + tp) / 2 - 600) <= 30)
      -- Slack: inner vertices off their even places.
      local off = 0
      for j = 1, run.mesh.rows - 1 do
        for i = 1, run.mesh.cols - 1 do
          local p = m0[j][i]
          local ex = l + (r - l) * i / run.mesh.cols
          off = math.max(off, math.abs(p.x - ex))
        end
      end
      assert.is_true(off > 1, "wrinkled " .. off)
      local mend = run:meshAt(H1)
      local over = 0
      for at = H0, H1, 0.005 do
        local m = run:meshAt(at)
        local p = m[0][0]
        over = math.max(over, (L - p.x))
      end
      for j = 0, run.mesh.rows do
        for i = 0, run.mesh.cols do
          local p, v = mend[j][i], run.mesh.verts[j][i]
          assert.is_true(near(p.x, v.px, 1e-6) and near(p.y, v.py, 1e-6), j .. "," .. i)
        end
      end
      assert.is_true(over > 2 and over <= 0.04 * 200 + 1e-6, "overshoots past its corner " .. over)
      run:Release()
    end)

    it("never folds the mesh: every cell the right way round on its own vertices, every moment, on any seed, at the "
      .. "most Slack Check takes", function()
      for seed = 1, 8 do
        local s = copy(TEST)
        s.Open.Hide.Slack = seed % 2 == 0 and 0.12 or 0.49
        theme(s)
        seeded(seed * 977)
        for _, size in ipairs({ { 600, 400, 1 }, { 1000, 458, 1 }, { 210, 151.2, 0.7 }, { 40, 900, 1 } }) do
          local run = hunt:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Open")
          for at = 0.24, 0.75, 0.01 do
            local m = run:meshAt(at)
            for j = 1, run.mesh.rows do
              for i = 1, run.mesh.cols do
                local a, bb, c, d = m[j - 1][i - 1], m[j][i - 1], m[j - 1][i], m[j][i]
                local w1 = (bb.x - a.x) * (c.y - a.y) - (bb.y - a.y) * (c.x - a.x)
                local w2 = (c.x - d.x) * (bb.y - d.y) - (c.y - d.y) * (bb.x - d.x)
                assert.is_true(w1 > 0 and w2 > 0, string.format("seed %d %s: cell %d,%d folds at %.2f", seed, size[2],
                  i, j, at))
              end
            end
          end
          run:Release()
        end
      end
    end)

    it("moves no vertex of the hide faster than TRAVEL_SPEED, no jump as it settles", function()
      for _, size in ipairs({ { 600, 400, 1 }, { 1000, 458, 1 }, { 4000, 3000, 1 } }) do
        local run = hunt:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Open")
        local dt = 0.0005
        local was
        local worst = 0
        for at = run.hideFrom - 0.01, run.hideTo + 0.05, dt do
          local m = run:meshAt(at)
          if was then
            for j = 0, run.mesh.rows do
              for i = 0, run.mesh.cols do
                local d = math.sqrt((m[j][i].x - was[j][i].x) ^ 2 + (m[j][i].y - was[j][i].y) ^ 2) / dt
                worst = math.max(worst, d)
              end
            end
          end
          was = m
        end
        assert.is_true(worst <= hunt.TRAVEL_SPEED * (1 + 1e-6), size[2] .. " " .. worst)
        if size[1] == 4000 then assert.is_true(run.delay > 0) end
        run:Release()
      end
    end)

    it("tints the hide by time from its Tint to its colour, fading in by time, all in by Reveal's start", function()
      local run = hunt:Begin(panelOn(), "Open")
      local c = run.hide[1]
      run:Draw(0.24 + hunt.FADE_TIME / 2)
      assert.is_true(near(seen(c.texture) / c.color[4], 0.5, 1e-6))
      local r0 = select(1, c.texture:GetVertexColor())
      run:Draw(0.5)
      local r1 = select(1, c.texture:GetVertexColor())
      assert.is_true(r1 > r0)
      run:Draw(0.72)
      for _, cc in ipairs(run.hide) do
        assert.is_true(near(seen(cc.texture), 1))
        local r, g, b = cc.texture:GetVertexColor()
        assert.is_true(near(r, 1) and near(g, 1) and near(b, 1))
      end
      local k0 = run:hideAt(0.3)
      local k1 = run:hideAt(0.5)
      assert.is_true(k0 < k1 and k1 < 1)
      assert.is_true(near(run:hideAt(0.7), 1))
      run:Release()
    end)

    it("hems the hide along its border, one stitched edge a side on the hide's own edge", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = hunt:Begin(panelOn(side), "Open")
        assert.are.equal(4, #run.hem)
        for _, at in ipairs({ 0.3, 0.5, 0.75 }) do
          run:Draw(at)
          local m = run:meshAt(at)
          local R, C = run.mesh.rows, run.mesh.cols
          local ends = { { m[R][0], m[0][0] }, { m[0][0], m[0][C] }, { m[0][C], m[R][C] }, { m[R][C], m[R][0] } }
          for k, hm in ipairs(run.hem) do
            assert.is_true(hm.texture:IsShown(), side .. " " .. at)
            assert.is_true(tostring(hm.texture:GetTexture()):find("hem", 1, true) ~= nil)
            -- Its middle line (v 0.5) runs from corner to corner of the hide: the middle of its two corners at its
            -- art's start (u 0) to the middle of its two at its end.
            local q, uv = corners(hm.texture), { hm.texture:GetTexCoord() }
            local s0, s1 = {}, {}
            for k2 = 1, 4 do
              table.insert(uv[2 * k2 - 1] == 0 and s0 or s1, q[k2])
            end
            assert.are.equal(2, #s0)
            local ax, ay = (s0[1][1] + s0[2][1]) / 2, (s0[1][2] + s0[2][2]) / 2
            local bx, by = (s1[1][1] + s1[2][1]) / 2, (s1[1][2] + s1[2][2]) / 2
            local a, b = ends[k][1], ends[k][2]
            local function at2(p) return side == "LEFT" and 2400 - p.x or p.x end
            local okA = near(ax, at2(a), 1e-6) and near(ay, a.y, 1e-6) and near(bx, at2(b), 1e-6) and near(by, b.y, 1e-6)
            local okB = near(bx, at2(a), 1e-6) and near(by, a.y, 1e-6) and near(ax, at2(b), 1e-6) and near(ay, b.y, 1e-6)
            assert.is_true(okA or okB, string.format("%s side %d at %.2f", side, k, at))
          end
          -- Every border vertex on its side's straight line (so the hem lies on the hide's edge).
          for k = 1, 4 do
            local a, b = ends[k][1], ends[k][2]
            local function on(p)
              return math.abs((b.x - a.x) * (p.y - a.y) - (b.y - a.y) * (p.x - a.x)) <= 1e-6 * (1 + math.abs(b.x - a.x)
                + math.abs(b.y - a.y)) * 1000
            end
            if k == 1 then for j = 0, R do assert.is_true(on(m[j][0])) end end
            if k == 2 then for i = 0, C do assert.is_true(on(m[0][i])) end end
            if k == 3 then for j = 0, R do assert.is_true(on(m[j][C])) end end
            if k == 4 then for i = 0, C do assert.is_true(on(m[R][i])) end end
          end
        end
        run:Release()
      end
    end)

    it("raises the wolves at their corners outside the body within Margin, facing out, rising and fading in by time, "
      .. "lifting their heads through the frames no faster than FrameRate, gone by Reveal's end", function()
      for _, margin in ipairs({ 80, 0 }) do
        local s = copy(TEST)
        s.Open.Margin = margin
        theme(s)
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          local run = hunt:Begin(panelOn(side), "Open")
          assert.are.equal(2, #run.wolves)
          for _, w in ipairs(run.wolves) do
            local inner = w.place == "BOTTOMINNER"
            local was, frames, changes, lastChange = nil, {}, 0, nil
            local wasY, wasA
            for at = 0, 0.95, 1 / 120 do
              local px, py, _, frame, a = run:wolfAt(w, at)
              if a > 0 then
                frames[frame] = true
                if was and frame ~= was then
                  changes = changes + 1
                  assert.is_true(frame == was + 1, "lifts its head in order")
                  if lastChange then assert.is_true(at - lastChange >= 1 / 10 - 1e-6, "no faster than FrameRate") end
                  lastChange = at
                end
                was = frame
                if margin > 0 then
                  assert.is_true(inner and px <= L + 1e-6 or not inner and px >= 1400 - 1e-6, "paws outside " .. px)
                end
              end
              if wasY then
                assert.is_true(py >= wasY - 1e-9, "rises")
                assert.is_true(math.abs(a - wasA) <= 0.35 / 4 + 1e-9, "by time")
              end
              wasY, wasA = py, a
              run:Draw(at)
              if w.texture:IsShown() then
                within(w.texture, L - margin, 1400 + margin, 300 - margin, 900 + margin, side .. " wolf")
                -- Facing out from the middle: the inner wolf's art (drawn facing right) turned to face the inner side.
                local outLeft = (inner and side == "RIGHT") or (not inner and side == "LEFT")
                assert.are.equal(outLeft, facesLeft(w.texture), side .. " " .. w.place)
              end
            end
            assert.is_true(frames[1] and frames[4], "head level then howling")
            assert.are.equal(3, changes)
            local _, _, _, _, a = run:wolfAt(w, 0.92)
            assert.are.equal(0, a)
          end
          run:Release()
        end
      end
    end)

    it("sends rings of sound up from each howling wolf's muzzle, widening and fading by time, inside body+Margin",
      function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = hunt:Begin(panelOn(side), "Open")
        assert.are.equal(8, #run.rings)
        for _, r in ipairs(run.rings) do
          local mx, my = run:muzzle(r.wolf, r.born)
          local _, _, _, frame = run:wolfAt(r.wolf, r.born)
          assert.are.equal(4, frame)
          local x0, y0, h0, a0 = run:ringAt(r, r.born)
          assert.is_true(math.sqrt((x0 - mx) ^ 2 + (y0 - my) ^ 2) <= 2 + h0, "from the muzzle")
          assert.are.equal(0, a0)
          local wasH, wasY, wasA = h0, y0, a0
          for at = r.born, r.born + r.life, 1 / 30 do
            local _, y, h, a = run:ringAt(r, at)
            assert.is_true(h >= wasH - 1e-9 and y >= wasY - 1e-9, "widening and rising")
            assert.is_true(math.abs(a - wasA) <= 0.35 + 1e-9)
            wasH, wasY, wasA = h, y, a
          end
          local _, _, _, aEnd = run:ringAt(r, r.born + r.life)
          assert.are.equal(0, aEnd)
        end
        for at = 0, run.clear, 0.01 do
          run:Draw(at)
          for _, r in ipairs(run.rings) do
            if r.texture:IsShown() then
              within(r.texture, L - 80, 1480, 220, 980, "ring")
            end
          end
        end
        run:Release()
      end
    end)

    it("spins spirit wisps off the knots and the howls, rising, faded in and out by time", function()
      local run = hunt:Begin(panelOn(), "Open")
      local wisps = 0
      for _, m in ipairs(run.motes) do
        assert.are.equal("wisp", m.kind)
        wisps = wisps + 1
        assert.is_true(m.vy >= 0)
        assert.is_true(m.stop - m.born >= 2 * hunt.FADE_TIME - 1e-9)
        run:Draw(m.born + hunt.FADE_TIME / 2)
        assert.is_true(near(seen(m.texture) / m.color[4], 0.5, 1e-6))
        run:Draw(m.stop - hunt.FADE_TIME / 2)
        assert.is_true(near(seen(m.texture) / m.color[4], 0.5, 1e-6))
      end
      assert.are.equal(6, wisps)
      run:Release()
    end)

    it("fades the frame and the hide over Away, the panel's own art in their place", function()
      local run = hunt:Begin(panelOn(), "Open")
      run:Draw(0.92)
      for _, c in ipairs(run.hide) do assert.is_true(near(seen(c.texture), 1)) end
      run:Draw(1.01)
      local half = (1.01 - 0.92) / 0.18
      for _, c in ipairs(run.hide) do assert.is_true(near(seen(c.texture), 1 - half, 1e-6)) end
      for _, b in ipairs(run.bones) do assert.is_true(near(seen(b.shaft) / run:owns()[b.shaft], 1 - half, 1e-6)) end
      run:Draw(1.1 + 1e-6)
      for _, c in ipairs(run.hide) do assert.is_true(seen(c.texture) <= 1e-9) end
      run:Release()
    end)

    it("draws the mirror image on a panel on the left of the screen", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        seeded(5)
        local right = hunt:Begin(panelOn("RIGHT"), phase)
        seeded(5)
        local left = hunt:Begin(panelOn("LEFT"), phase)
        for _, at in ipairs({ 0.1, 0.3, 0.5, 0.6, 0.8, 1.0 }) do
          right:Draw(at)
          left:Draw(at)
          assert.are.same(shapes(right, false), shapes(left, true, 1200), phase .. " " .. at)
        end
        right:Release()
        left:Release()
      end
    end)
  end)

  describe("torn down and carried away by a pack of wolves", function()
    it("fades the panel over Vanish and hides it at Hide", function()
      local run = hunt:Begin(panelOn(), "Close")
      assert.are.equal(1, run:Raise(0.1))
      assert.is_true(near(run:Raise(0.21), 1 - smoothstep(0.12, 0.3, 0.21)))
      assert.are.equal(0, run:Raise(0.3))
      run:Release()
    end)

    it("lays the body's art over the panel over In, as at most 48 jittered cells that tile it exactly, both sides",
      function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = hunt:Begin(panelOn(side), "Close")
        run:Draw(0.06)
        for _, c in ipairs(run.cells) do
          assert.is_true(near(seen(c.texture) / c.color[4], 0.5, 1e-6))
        end
        local sum, jittered = 0, false
        for _, c in ipairs(run.cells) do
          local p = c.c
          local q = { p[1], p[2], p[4], p[3] }
          local a = 0
          for i = 1, 4 do
            local m, n = q[i], q[i % 4 + 1]
            a = a + m.x * n.y - n.x * m.y
          end
          sum = sum + math.abs(a) / 2
          local fromLeft = side == "RIGHT" and p[1].x - 1000 or 1400 - p[1].x
          assert.is_true(near(p[1].u, fromLeft / 200, 1e-6) and near(p[1].v, (900 - p[1].y) / 200, 1e-6))
          -- Unjittered, a cell's right side would be straight up and down.
          if math.abs(p[3].x - p[4].x) > 1e-3 then jittered = true end
        end
        assert.is_true(near(sum, 400 * 600, 1e-3), sum)
        assert.is_true(#run.cells <= 48)
        assert.is_true(jittered, "torn: its corners jittered")
        run:Release()
      end
      local run = hunt:Begin(bodyOn("RIGHT", 2000, 1400), "Close")
      assert.is_true(#run.cells <= hunt.MAX_CELLS)
      run:Release()
    end)

    it("snaps the laces: each cord in by time, then whipping loose from the hide's edge and fading by time; the hide "
      .. "shuddering as one, more and more", function()
      local run = hunt:Begin(panelOn(), "Close")
      assert.are.equal(12, #run.cords)
      for i, c in ipairs(run.cords) do
        assert.is_true(c.ts >= 0.06 - 1e-9 and c.ts <= 0.2 + 1e-9)
        local _, _, _, _, a = run:cordAt(c, c.ts)
        assert.is_true(a >= 0.5, "seen as it snaps " .. i .. " " .. a)
        local ax0, ay0, bx0, by0 = run:cordAt(c, c.ts)
        local ax1, ay1, bx1, by1 = run:cordAt(c, c.ts + 0.1)
        assert.is_true(near(ax0, ax1) and near(ay0, ay1), "held at the frame")
        assert.is_true(math.sqrt((bx1 - bx0) ^ 2 + (by1 - by0) ^ 2) > 2, "its free end whips")
        local was
        for at = 0, c.ts + 0.5, 1 / 30 do
          local _, _, _, _, ca = run:cordAt(c, at)
          if was then assert.is_true(math.abs(ca - was) <= 0.35 + 1e-9) end
          was = ca
        end
        assert.are.equal(0, was)
      end
      -- Every cord a real length as it lies, on a full bag and a small one (the second review: a small bag's top cords
      -- were none long, its bottom ones 1.5).
      for _, small in ipairs({ false, true }) do
        for _, sd in ipairs({ "RIGHT", "LEFT" }) do
          for _, sc in ipairs({ 1, 0.7 }) do
            local p = bodyOn(sd, 600 * sc, 400 * sc, sc)
            p.IsSmall = function() return small end
            local r2 = hunt:Begin(p, "Close")
            assert.are.equal(12, #r2.cords)
            for _, c in ipairs(r2.cords) do
              local ax, ay, bx, by = r2:cordAt(c, 0)
              assert.is_true(math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2) >= hunt.CORD_MIN * sc - 1e-6,
                string.format("%s %s cord %.2f long", small and "small" or "full", sd,
                  math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2)))
            end
            r2:Release()
          end
        end
      end
      -- A puff of hide dust at the first of them, one a cord, half the dust at most.
      local puffs = 0
      for _, c in ipairs(run.cords) do
        if c.dust then
          puffs = puffs + 1
          assert.is_true(near(c.dust.born, c.ts))
        end
      end
      assert.are.equal(math.min(#run.cords, math.floor(20 / 2)), puffs)
      -- The shudder: one offset for every still cell, building.
      local function shake(t0, t1)
        local most = 0
        for at = t0, t1, 0.004 do
          local dx, dy = run:shudder(at)
          most = math.max(most, math.sqrt(dx * dx + dy * dy))
        end
        return most
      end
      local early, late = shake(0.06, 0.1), shake(0.25, 0.3)
      assert.is_true(early < late, early .. " " .. late)
      assert.is_true(late <= 2 * math.sqrt(2) + 1e-6)
      run:Release()
    end)

    it("shudders the still cells with their shared corners together: no seam opens before they are taken", function()
      shipped()
      for _, b in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        local run = hunt:Begin(bodyOn("RIGHT", b[1], b[2], b[3]), "Close")
        local worst = 0
        for at = 0, 0.6, 0.004 do
          local placed = {}
          for _, c in ipairs(run.cells) do
            if at < c.leave then
              local out = run:cellAt(c, at)
              for i = 1, 4 do
                local v = c.c[i]
                local p = placed[v]
                if p then
                  worst = math.max(worst, math.sqrt((p[1] - out[i].x) ^ 2 + (p[2] - out[i].y) ^ 2))
                else
                  placed[v] = { out[i].x, out[i].y }
                end
              end
            end
          end
        end
        assert.is_true(worst <= 1e-9, string.format("%s: a seam %.3f wide", b[2], worst))
        run:Release()
      end
    end)

    it("charges the pack in from the From side, inside Margin, across the body in lanes, galloping no faster than "
      .. "FrameRate and TRAVEL_SPEED", function()
      for _, from in ipairs({ "OUTER", "INNER" }) do
        local s = copy(TEST)
        s.Close.Pack.From = from
        theme(s)
        local run = hunt:Begin(panelOn(), "Close")
        assert.are.equal(6, #run.pack)
        local lanes = {}
        for k, w in ipairs(run.pack) do
          lanes[w.lane] = true
          local x0 = run:packAt(w, w.born)
          local x1 = run:packAt(w, w.stop)
          if from == "OUTER" then
            assert.is_true(x0 > 1400 and x1 < 1000, k .. " " .. x0 .. " " .. x1)
          else
            assert.is_true(x0 < 1000 and x1 > 1400, k .. " " .. x0 .. " " .. x1)
          end
          assert.is_true(w.born >= 0.3 - 1e-9)
          local was, lastChange, frames = nil, nil, {}
          for at = w.born, w.stop, 1 / 240 do
            local _, _, _, frame = run:packAt(w, at)
            frames[frame] = true
            if was and frame ~= was then
              if lastChange then assert.is_true(at - lastChange >= 1 / 12 - 1e-6, "no faster than FrameRate") end
              lastChange = at
            end
            was = frame
          end
          assert.is_true(frames[1] and frames[2] and frames[3] and frames[4], "gallops through its frames")
          local v = fastest(function(at) local x, y = run:packAt(w, at) return x, y end, w.born, w.stop, 0.0005)
          assert.is_true(v <= hunt.TRAVEL_SPEED + 1e-3, v)
        end
        assert.is_true(lanes[1] and lanes[2] and lanes[3])
        for at = 0.3, run.clear, 0.01 do
          run:Draw(at)
          for _, w in ipairs(run.pack) do
            if w.texture:IsShown() then within(w.texture, L - 160, 1560, 140, 1060, from .. " wolf") end
          end
        end
        run:Release()
      end
    end)

    it("faces each wolf its way of travel, on either side", function()
      for _, from in ipairs({ "OUTER", "INNER" }) do
        local s = copy(TEST)
        s.Close.Pack.From = from
        theme(s)
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          local run = hunt:Begin(panelOn(side), "Close")
          for _, w in ipairs(run.pack) do
            local at = (w.born + w.stop) / 2
            run:Draw(at)
            local x0 = middle(w.texture)
            run:Draw(at + 0.01)
            local x1 = middle(w.texture)
            assert.are.equal(x1 < x0, facesLeft(w.texture), from .. " " .. side)
          end
          run:Release()
        end
      end
    end)

    it("fades each wolf evenly by time before body+Margin on the far side, never faint while it crosses the body",
      function()
      shipped()
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        for seed = 1, 4 do
          seeded(seed * 101)
          local run = hunt:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Close")
          for k, w in ipairs(run.pack) do
            local _, _, _, _, a0 = run:packAt(w, w.born)
            assert.are.equal(0, a0)
            local _, _, _, _, a1 = run:packAt(w, w.stop)
            assert.are.equal(0, a1)
            local _, _, _, _, ah = run:packAt(w, w.stop - hunt.FADE_TIME / 2)
            assert.is_true(near(ah, 0.5, 1e-6), "evenly by time " .. ah)
            for at = w.born, w.stop, 0.002 do
              local x, _, _, _, a = run:packAt(w, at)
              if x >= 1000 and x <= 1000 + size[2] then
                assert.is_true(a >= 0.5 - 1e-9, string.format("%s seed %d wolf %d at %.3f over the body at %.2f",
                  size[2], seed, k, at, a))
              end
            end
          end
          run:Release()
        end
      end
    end)

    it("seizes a piece only once a wolf's jaws reach it, the wolf seen, carrying it at its jaws flapping, fading with "
      .. "its wolf", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 }, { 1000, 458, 1, 0 } }) do
          -- Margin 0 too: the pack sets off over the body, unseen.
          local s = copy(SHIPPED)
          if size[4] then s.Close.Margin = size[4] end
          theme(s)
          local run = hunt:Begin(bodyOn(side, size[1], size[2], size[3]), "Close")
          local carried = 0
          for i, c in ipairs(run.cells) do
            if c.wolf then
              carried = carried + 1
              local w = run.pack[c.wolf]
              local jx = run:jawsAt(w, c.seize)
              -- Reached: the jaws at or past the piece's middle, along the run.
              assert.is_true((jx - c.mx) * w.dir >= -1e-6, "jaws reached " .. i)
              local _, _, _, _, a = run:packAt(w, c.seize)
              assert.is_true(a >= 0.5, "its wolf seen " .. i .. " " .. a)
              assert.is_true(c.seize >= 0.3 - 1e-9, "not before Vanish's end")
              -- Still where it lies before.
              local before = run:cellAt(c, c.seize - 0.001)
              local dx, dy = run:shudder(c.seize - 0.001)
              assert.is_true(near(before[1].x, c.c[1].x + dx, 1e-6) and near(before[1].y, c.c[1].y + dy, 1e-6))
              -- Once caught, its pinned corner at the jaws; turning back and forth (flapping).
              local turns, wasAng, wasD = 0, nil, nil
              for at = c.seize + c.catch + 0.001, w.stop, 0.004 do
                local pts = run:cellAt(c, at)
                local jx2, jy2 = run:jawsAt(w, at)
                local p = pts[c.pin]
                assert.is_true(near(p.x, jx2, 1e-6) and near(p.y, jy2, 1e-6), "at the jaws " .. i)
                local m = { x = (pts[1].x + pts[4].x) / 2, y = (pts[1].y + pts[4].y) / 2 }
                local ang = math.atan2(m.y - p.y, m.x - p.x)
                if wasAng then
                  local d = ang - wasAng
                  if wasD and d * wasD < 0 then turns = turns + 1 end
                  if math.abs(d) > 1e-6 then wasD = d end
                end
                wasAng = ang
              end
              assert.is_true(turns >= 1 or w.stop - c.seize - c.catch < 0.25, "flaps " .. i)
              -- Fading with its wolf.
              for _, at in ipairs({ w.stop - hunt.FADE_TIME / 2, w.stop - 0.01 }) do
                local _, a2 = run:cellAt(c, at)
                local _, _, _, _, wa = run:packAt(w, at)
                assert.is_true(near(a2, wa, 1e-6), "with its wolf " .. i)
              end
            end
          end
          -- (At Margin 0 the pack comes in and goes out over the body: fewer are seen to be carried.)
          assert.is_true(carried >= #run.cells / (size[4] and 8 or 4), carried .. " of " .. #run.cells)
          run:Release()
        end
      end
    end)

    it("tears the rest free after the last wolf passes, fluttering down, fading evenly by time before body+Margin",
      function()
      local FT = hunt.FADE_TIME
      shipped()
      for _, margin in ipairs({ 160, 0 }) do
        local s = copy(SHIPPED)
        s.Close.Margin = margin
        theme(s)
        local run = hunt:Begin(bodyOn("RIGHT", 1000, 458), "Close")
        local free = 0
        for i, c in ipairs(run.cells) do
          if not c.wolf then
            free = free + 1
            -- After every wolf has passed over its middle.
            for _, w in ipairs(run.pack) do
              local jx = run:jawsAt(w, c.free)
              assert.is_true((jx - c.mx) * w.dir >= -1e-6 or c.free >= w.stop - 1e-9, "after the last wolf " .. i)
            end
            assert.is_true(c.stop - c.free >= 2 * FT - 1e-9)
            local _, a = run:cellAt(c, c.stop - FT / 2)
            assert.is_true(near(a, 0.5, 1e-6))
            local _, _, _, y0 = run:cellAt(c, c.free)
            local _, _, _, y1 = run:cellAt(c, c.stop)
            assert.is_true(y1 <= y0 + 1e-6, "falls")
            for at = c.free, c.stop, 0.01 do
              local pts = run:cellAt(c, at)
              for _, p in ipairs(pts) do
                assert.is_true(p.x >= L - margin - 1e-6 and p.x <= 1458 + margin + 1e-6 and p.y >= -100 - margin - 1e-6
                  and p.y <= 900 + margin + 1e-6, string.format("piece %d's way at %.3f: %.1f %.1f", i, at, p.x, p.y))
              end
            end
          end
        end
        assert.is_true(free > 0)
        run:Release()
      end
    end)

    it("knocks the bones down as the pack hits: each toppling and dropping, fading by time inside body+Margin", function()
      local run = hunt:Begin(panelOn(), "Close")
      assert.is_true(#run.falls >= 3)
      for _, b in ipairs(run.falls) do
        assert.is_true(b.knock >= 0.32 - 1e-9 and b.knock <= 0.8 + 1e-9)
        assert.is_true(b.stop - b.knock >= 2 * hunt.FADE_TIME - 1e-9)
        run:Draw(0.2)
        assert.is_true(near(seen(b.shaft) / run:owns()[b.shaft], 1, 1e-6), "at rest, shown")
        local _, _, ang0 = run:fallAt(b, b.knock)
        local _, _, ang1 = run:fallAt(b, b.stop)
        assert.is_true(math.abs(ang1 - ang0) > 1e-3, "topples " .. b.side)
        local _, _, _, a = run:fallAt(b, b.stop - hunt.FADE_TIME / 2)
        assert.is_true(near(a, 0.5, 1e-6))
      end
      for at = 0, run.clear, 0.005 do
        run:Draw(at)
        for _, b in ipairs(run.falls) do
          for _, t in ipairs({ b.shaft, b.tail, b.tip }) do
            if t:IsShown() then within(t, L - 160, 1560, 140, 1060, "bone") end
          end
        end
      end
      run:Release()
    end)

    it("kicks up dust and torn grass from the pack's paws and the snapped laces, drifting and fading by time", function()
      local run = hunt:Begin(panelOn(), "Close")
      local n, tex = 0, {}
      for _, m in ipairs(run.motes) do
        assert.are.equal("dust", m.kind)
        n = n + 1
        tex[tostring(m.texture:GetTexture())] = true
        assert.is_true(m.stop - m.born >= 2 * hunt.FADE_TIME - 1e-9 or m.stop - m.born == m.life)
        run:Draw((m.born + m.stop) / 2)
        assert.is_true(seen(m.texture) > 0)
      end
      assert.are.equal(20, n)
      assert.is_true(tex[TEXTURES.MagharDust] and tex[TEXTURES.MagharGrassBit])
      run:Release()
    end)

    it("rims each torn piece in lighter rawhide under it: a little larger all round, lit at its top on the screen (a "
      .. "gradient, whichever slots its corners land in, on either side, concave or turned), as strong as its piece, its "
      .. "art the whole rim", function()
      local raw = PALETTE.Rawhide
      local dark = { raw[1] * hunt.RIM_SHADE, raw[2] * hunt.RIM_SHADE, raw[3] * hunt.RIM_SHADE }
      local checked, lying, lit = 0, 0, {}
      for _, case in ipairs({ { "RIGHT", panelOn("RIGHT") }, { "LEFT", panelOn("LEFT") },
        { "RIGHT", bodyOn("RIGHT", 1000, 458) }, { "LEFT", bodyOn("LEFT", 1000, 458) } }) do
        local side = case[1]
        local run = hunt:Begin(case[2], "Close")
        for _, at in ipairs({ 0.26, 0.5, 0.7, 0.9 }) do
          run:Draw(at)
          for i, c in ipairs(run.cells) do
            local shown = c.texture:IsShown()
            assert.are.equal(shown, c.rim:IsShown(), "with its piece " .. i)
            if shown then
              assert.is_true(tostring(c.rim:GetTexture()):find("scrap_rim", 1, true) ~= nil)
              assert.is_true(area(c.rim) > area(c.texture), "larger " .. i)
              local g = c.rim._gradient
              assert.is_not_nil(g, "a gradient " .. i)
              assert.are.equal("VERTICAL", g.orientation)
              -- VERTICAL puts its max colour on the UL and UR slots, its min on LL and LR (BetterBags' wash,
              -- next/panel.lua paintWash). The slots higher on the screen are the brighter, by how far up they are.
              local k = corners(c.rim)
              local ux, uy = (k[1][1] + k[3][1]) / 2, (k[1][2] + k[3][2]) / 2
              local lx, ly = (k[2][1] + k[4][1]) / 2, (k[2][2] + k[4][2]) / 2
              local len = math.sqrt((ux - lx) ^ 2 + (uy - ly) ^ 2)
              local up = 0.5 + 0.5 * (uy - ly) / len
              assert.is_true(near(g.max.r, dark[1] + (raw[1] - dark[1]) * up, 1e-6)
                and near(g.min.r, dark[1] + (raw[1] - dark[1]) * (1 - up), 1e-6)
                and near(g.max.g, dark[2] + (raw[2] - dark[2]) * up, 1e-6), string.format("%s at %.2f piece %d: "
                .. "upper slots %.1f, lower %.1f, max %.3f min %.3f", side, at, i, uy, ly, g.max.r, g.min.r))
              if uy > ly + 1 then
                assert.is_true(g.max.r > g.min.r, side .. " lit from the top")
              elseif ly > uy + 1 then
                assert.is_true(g.min.r > g.max.r, side .. " lit from the top, its slots upside down")
              end
              -- As it lies (not yet turned), clearly lit: its top half as bright as its colour, its bottom as dark.
              if at < 0.3 then
                lying = lying + 1
                if math.abs(g.max.r - g.min.r) >= 0.8 * (raw[1] - dark[1]) then lit[side] = (lit[side] or 0) + 1 end
              end
              checked = checked + 1
              assert.is_true(near(g.max.a, g.min.a, 1e-9) and near(g.max.a / run:owns()[c.rim], seen(c.texture)
                / run:owns()[c.texture], 1e-6), "as strong as its piece " .. i)
              local _, ra = c.rim:GetDrawLayer()
              local _, pa = c.texture:GetDrawLayer()
              assert.is_true(ra < pa, "under it " .. i)
            end
          end
        end
        run:Release()
      end
      -- A mirrored quad trades two corners' slots: its upper slots then ran down a side and it was lit evenly (the
      -- second review: on the left 3,065 lying rims lit and 22,743 flat over 8 seeds).
      assert.is_true(checked > 100, checked)
      local per = lying / 2
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        assert.is_true((lit[side] or 0) >= 0.9 * per, string.format("%s: %d of %d lying rims lit from the top", side,
          lit[side] or 0, per))
      end
      -- Its light continuous from frame to frame (as it is carried and turned), at 60 a second.
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = hunt:Begin(bodyOn(side, 1000, 458), "Close")
        local was = {}
        for at = 0.3, 1.4, 1 / 60 do
          run:Draw(at)
          for _, c in ipairs(run.cells) do
            local g = c.rim:IsShown() and c.rim._gradient
            if g and was[c] then
              assert.is_true(math.abs(g.max.r - was[c][1]) <= 0.35 * (raw[1] - dark[1]) + 1e-9
                and math.abs(g.min.r - was[c][2]) <= 0.35 * (raw[1] - dark[1]) + 1e-9, side .. " at " .. at)
            end
            was[c] = g and { g.max.r, g.min.r } or nil
          end
        end
        run:Release()
      end
    end)

    it("shows no rim through its piece as the pieces come in: every rim unseen until the pieces are whole, then in by "
      .. "time over FADE_TIME, well before the first is taken (the lattice the storyboard showed)", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
          local run = hunt:Begin(bodyOn(side, size[1], size[2], size[3]), "Close")
          local In = SHIPPED.Close.Body.In
          for at = 0, In[2] + hunt.FADE_TIME + 0.05, 1 / 120 do
            run:Draw(at)
            for _, c in ipairs(run.cells) do
              local piece = seen(c.texture) / run:owns()[c.texture]
              local rim = seen(c.rim) / run:owns()[c.rim]
              if piece < 1 - 1e-9 then
                assert.is_true(rim <= 1e-9, string.format("%s at %.3f: a rim at %.2f under a piece at %.2f", side, at,
                  rim, piece))
              end
              assert.is_true(near(rim, math.min(piece, clamp((at - In[2]) / hunt.FADE_TIME, 0, 1)), 1e-6))
            end
          end
          assert.is_true(In[2] + hunt.FADE_TIME <= SHIPPED.Close.Vanish[2] + 1e-9)
          run:Release()
        end
      end
    end)

    it("carries each scrap in its wolf's jaws, over the hide still lying and under its wolf, flapping widely enough to "
      .. "see", function()
      shipped()
      local run = hunt:Begin(bodyOn("RIGHT", 1000, 458), "Close")
      local carriers = {}
      for _, c in ipairs(run.cells) do
        if c.wolf then
          carriers[c.wolf] = true
          local w = run.pack[c.wolf]
          local at = c.seize + c.catch + 0.02
          run:Draw(at)
          local _, pl = c.texture:GetDrawLayer()
          local _, wl = w.texture:GetDrawLayer()
          local _, rl = c.rim:GetDrawLayer()
          assert.is_true(at < w.stop - hunt.FADE_TIME, "seen in its jaws")
          assert.is_true(pl < wl and rl < wl and rl <= pl, "under its wolf")
          for _, other in ipairs(run.cells) do
            if not other.wolf or other.leave > at then
              local _, ol = other.texture:GetDrawLayer()
              assert.is_true(rl > ol, "over the hide still lying")
            end
          end
          local lo, hi = math.huge, -math.huge
          for t2 = c.seize + c.catch, w.stop - hunt.FADE_TIME, 0.004 do
            local pts = run:cellAt(c, t2)
            local p = pts[c.pin]
            local m = { x = (pts[1].x + pts[4].x) / 2, y = (pts[1].y + pts[4].y) / 2 }
            local ang = math.atan2(m.y - p.y, m.x - p.x)
            lo, hi = math.min(lo, ang), math.max(hi, ang)
          end
          if w.stop - hunt.FADE_TIME - c.seize - c.catch > 0.25 then
            assert.is_true(hi - lo >= 0.6, "flaps widely " .. (hi - lo))
          end
        end
      end
      for k = 1, #run.pack do assert.is_true(carriers[k], "wolf " .. k .. " carries a scrap") end
      run:Release()
    end)

    it("starts the close's frame on the theme's own rest frame, at both sizes: each bone on its pole, lintel or base, as "
      .. "thick, none where the rest art has none, a knot only where two cross", function()
      -- The rest art (themes/next/Maghar.lua's ornaments; tools/next_maghar.py's coordinates): frame.png 64 wide, its
      -- pole at x 19 (half 8.5; frame_outer.png mirrored), straddling the side (X toward the middle); top.png 64 tall,
      -- its lintel at y 28 (half 6), down from the top (Y down); base.png 32 tall, its pole at y 9 (half 4), up from the
      -- bottom (Y down). Each as how far its middle line lies outside the body, and how thick.
      local function rest(small)
        local want = {}
        for _, o in ipairs(MAGHAR.Panel.Ornaments) do
          if o.Sizes == (small and "Small" or "Full") then
            if o.Texture == "MagharFrame" or o.Texture == "MagharFrameOuter" then
              local k = o.Width / 64
              -- Its outward edge X outside the side, its pole 19 in from it (frame_outer.png's mirrored).
              want[o.Point] = { -(o.X or 0) - 19 * k, 2 * 8.5 * k }
            elseif o.Texture == "MagharTop" then
              local k = o.Height / 64
              want.TOP = { -(o.Y or 0) - 28 * k, 2 * 6 * k }
            elseif o.Texture == "MagharBase" then
              local k = o.Height / 32
              want.BOTTOM = { (o.Y or 0) - (o.Height - 9 * k), 2 * 4 * k }
            end
          end
        end
        return want
      end
      shipped()
      for _, small in ipairs({ false, true }) do
        local want = rest(small)
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, sc in ipairs({ 1, 0.7 }) do
            local panel = bodyOn(side, 600 * sc, 400 * sc, sc)
            panel.IsSmall = function() return small end
            local run = hunt:Begin(panel, "Close")
            run:Draw(0.2)
            local got = {}
            for _, b in ipairs(run.falls) do
              local w = want[b.side]
              assert.is_not_nil(w, (small and "small " or "full ") .. b.side .. ": no rest art there")
              got[b.side] = true
              -- Its bone (the canvas's band) as thick as the rest art's, its middle line on the rest art's.
              assert.is_true(near(b.H * 0.6, w[2] * sc, 1e-6), b.side .. " " .. b.H * 0.6)
              local q = corners(b.shaft)
              local mx, my = 0, 0
              for _, p in ipairs(q) do mx, my = mx + p[1] / 4, my + p[2] / 4 end
              if side == "LEFT" then mx = 2 * run.axis - mx end
              local at = ({ INNER = L - mx, OUTER = mx - (L + 400 * sc), TOP = my - T,
                BOTTOM = (T - 600 * sc) - my })[b.side]
              assert.is_true(near(at, w[1] * sc, 1e-6), string.format("%s %s %s at %.2f, its rest art at %.2f",
                small and "small" or "full", side, b.side, at, w[1] * sc))
            end
            for name in pairs(want) do assert.is_true(got[name], name) end
            -- A knot only at a corner the rest art has a corner piece at (the second review: a full bag's top inner
            -- knot lay over the emblem), and where two bones cross.
            local pieces = {}
            for _, o in ipairs(MAGHAR.Panel.Ornaments) do
              if o.Sizes == (small and "Small" or "Full") and tostring(o.Texture):find("^MagharCorner") then
                pieces[o.Point] = true
              end
            end
            local crossings = 0
            for corner, pair in pairs({ TOPINNER = { "INNER", "TOP" }, TOPOUTER = { "TOP", "OUTER" },
              BOTTOMOUTER = { "OUTER", "BOTTOM" }, BOTTOMINNER = { "BOTTOM", "INNER" } }) do
              if want[pair[1]] and want[pair[2]] and pieces[corner] then crossings = crossings + 1 end
            end
            assert.are.equal(crossings, #run.ties)
            for _, k in ipairs(run.ties) do
              assert.is_true(pieces[k.corner], tostring(k.corner))
            end
            run:Release()
          end
        end
      end
    end)

    it("holds a Sides placement far out of range to what the body grown by Margin holds, as Over is held", function()
      local s = copy(SHIPPED)
      s.Close.Bones.Sides = { Full = { INNER = { At = 500, Width = 400 }, TOP = { At = -1000, Width = 6 },
        BOTTOM = { At = 400, Width = 4 } } }
      assert.are.same({}, hunt:Check(s, MAGHAR))
      theme(s)
      for _, size in ipairs({ { 600, 400, 1 }, { 210, 151.2, 0.7 } }) do
        local run = hunt:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Close")
        local m = 160 * size[3]
        for _, b in ipairs(run.falls) do
          assert.is_true(b.o <= m - b.hr + 1e-6, b.side .. " " .. b.o)
          assert.is_true(b.o >= -math.min(size[1], size[2]) / 2 - 1e-6, b.side .. " " .. b.o)
        end
        run:Release()
      end
    end)

    it("ties a knot at each crossing of the frame at rest, dropping and fading by time once its first bone is "
      .. "knocked", function()
      local run = hunt:Begin(panelOn(), "Close")
      assert.is_true(#run.ties >= 1)
      for _, k in ipairs(run.ties) do
        assert.is_true(tostring(k.texture:GetTexture()):find("knot", 1, true) ~= nil)
        local first = math.min(k.bones[1].knock, k.bones[2].knock)
        assert.is_true(near(k.knock, first))
        run:Draw(0.2)
        assert.is_true(near(seen(k.texture) / run:owns()[k.texture], 1, 1e-6))
        local was
        for at = 0, k.stop + 0.05, 1 / 30 do
          local _, y, _, a = run:tieAt(k, at)
          if was then
            assert.is_true(math.abs(a - was[2]) <= 0.35 + 1e-9)
            assert.is_true(y <= was[1] + 1e-9, "drops")
          end
          was = { y, a }
        end
        assert.are.equal(0, was[2])
      end
      for at = 0, run.clear, 0.01 do
        run:Draw(at)
        for _, k in ipairs(run.ties) do
          if k.texture:IsShown() then within(k.texture, L - 160, 1560, 140, 1060, "knot") end
        end
      end
      run:Release()
    end)

    it("draws every part at the panel's strength as it began", function()
      seeded(3)
      local full = hunt:Begin(panelOn(nil, nil, 1), "Close")
      seeded(3)
      local half = hunt:Begin(panelOn(nil, nil, 0.5), "Close")
      for _, at in ipairs({ 0.1, 0.5, 0.9 }) do
        full:Draw(at)
        half:Draw(at)
        for i, t in ipairs(full.taken) do
          assert.is_true(near(seen(half.taken[i]), seen(t) * 0.5, 1e-6))
        end
      end
      full:Release()
      half:Release()
    end)
  end)

  describe("the shipped numbers", function()
    it("Check clean, drawing the hide and the torn body at the body art's file size, as the fill tiles it, both sides "
      .. "(Tauren review 1)", function()
      local fill = MAGHAR.Panel.Fill
      assert.is_true(fill.HorizTile and fill.VertTile)
      assert.are.equal(fill.Texture, SHIPPED.Open.Hide.Texture)
      assert.are.equal(fill.Texture, SHIPPED.Close.Body.Texture)
      assert.are.equal(256, SHIPPED.Open.Hide.Tile)
      assert.are.equal(256, SHIPPED.Close.Body.Tile)
      shipped()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = hunt:Begin(bodyOn(side, 1000, 458), phase)
          run:Draw(phase == "Open" and 0.8 or 0.05)
          local found = false
          for _, c in ipairs(phase == "Open" and run.hide or run.cells) do
            local _, u, v, d = cornerAt(c.texture, 1458, -100)
            if d < 3 then
              found = true
              assert.is_true(near(u, 458 / 256) and near(v, 1000 / 256), side .. " " .. phase .. " " .. u .. " " .. v)
            end
          end
          assert.is_true(found, side .. " " .. phase)
          run:Release()
        end
      end
    end)

    it("keep on the screen, on a full bag against the screen's edge (its body the screen's height: BetterBags "
      .. "next/panel.lua BodyRect), whatever must be seen: the open's frame, hide, wolves, rings and wisps whole, the "
      .. "close's frame, pieces, cords and dust whole, each pack wolf at least half on screen over the body", function()
      shipped()
      local sw, sh = UIParent:GetWidth(), UIParent:GetHeight()
      local function onScreen(t)
        local l, r, b, tp = math.huge, -math.huge, math.huge, -math.huge
        for _, p in ipairs(corners(t)) do
          l, r, b, tp = math.min(l, p[1]), math.max(r, p[1]), math.min(b, p[2]), math.max(tp, p[2])
        end
        return l, r, b, tp
      end
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local left = side == "RIGHT" and sw - 458 or 0
        local panel = { side = side, BodyRect = function() return left, sh, sh, 458, 1 end,
          IsSmall = function() return false end }
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = hunt:Begin(panel, phase)
          local pack = {}
          for _, w in ipairs(run.pack) do pack[w.texture] = w end
          local carried = {}
          for _, c in ipairs(run.cells) do
            if c.wolf then carried[c.texture], carried[c.rim or c.texture] = c, c end
          end
          local seenWolves = 0
          for at = 0, run.clear, 0.01 do
            run:Draw(at)
            for _, t in ipairs(run.taken) do
              if t:IsShown() then
                local l, r, b, tp = onScreen(t)
                local w = pack[t]
                local c = carried[t]
                if w then
                  -- A pack wolf over the body: at least half of it on the screen.
                  local x = side == "RIGHT" and (l + r) / 2 or (l + r) / 2
                  if x >= left and x <= left + 458 then
                    local onIt = math.max(0, math.min(r, sw) - math.max(l, 0))
                    assert.is_true(onIt >= 0.5 * (r - l) - 1e-6, string.format("%s pack wolf at %.2f: %.0f of %.0f on "
                      .. "screen", side, at, onIt, r - l))
                  end
                elseif not (c and at >= c.leave) then
                  assert.is_true(l >= -1e-6 and r <= sw + 1e-6 and b >= -1e-6 and tp <= sh + 1e-6, string.format(
                    "%s %s %s at %.2f off the screen: %.1f..%.1f x %.1f..%.1f", side, phase, tostring(t:GetTexture()),
                    at, l, r, b, tp))
                end
              end
            end
            if phase == "Open" then
              for _, w in ipairs(run.wolves) do
                if w.texture:IsShown() then seenWolves = seenWolves + 1 end
              end
            end
          end
          if phase == "Open" then
            assert.is_true(#run.wolves == 2 and seenWolves > 0)
            -- Both howling wolves on the screen's bottom edge, the frame's inner side and the top and bottom seen.
            for _, w in ipairs(run.wolves) do
              local _, py = run:wolfAt(w, 0.6)
              assert.is_true(py - (1 - w.paws[2]) * w.S <= 1e-6 + 2, "on the screen's bottom " .. py)
            end
            local sides = {}
            for _, b in ipairs(run.bones) do sides[b.side] = true end
            assert.is_true(sides.INNER and sides.TOP and sides.BOTTOM)
          end
          run:Release()
        end
      end
    end)

    it("raise big howling wolves (about 140 on a full bag, scaled on a small one) and pack wolves 120 to 160, inside "
      .. "Margin", function()
      shipped()
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        local run = hunt:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Open")
        for _, w in ipairs(run.wolves) do
          assert.is_true(near(w.S, 140 * size[3], 1e-6), w.S)
        end
        run:Release()
        run = hunt:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Close")
        for _, w in ipairs(run.pack) do
          assert.is_true(w.S >= 120 * size[3] - 1e-6 and w.S <= 160 * size[3] + 1e-6, w.S)
        end
        run:Release()
      end
    end)

    it("grow a full bag's frame and hide without drawing them out, the hide all in by Reveal's start", function()
      shipped()
      local run = hunt:Begin(bodyOn("RIGHT", 1000, 458), "Open")
      assert.are.equal(0, run.delay)
      for _, b in ipairs(run.bones) do
        assert.is_true(near(b.dur, 0.45, 1e-9), b.side .. " " .. b.dur)
      end
      run:Draw(0.72)
      for _, c in ipairs(run.hide) do assert.is_true(near(seen(c.texture), 1)) end
      run:Release()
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
              for _, offset in ipairs({ 0, 0.53 }) do
                local run = hunt:Begin(bodyOn(side, size[1], size[2], size[3]), phase)
                local own = run:owns()
                local was, panelWas = {}, nil
                local sizes = {}
                for at = offset / fps, run.clear + 1 / fps, 1 / fps do
                  local panelNow = run:Draw(at)
                  if panelWas ~= nil then
                    worst = math.max(worst, math.abs(panelNow - panelWas))
                    assert.is_true(math.abs(panelNow - panelWas) <= 0.35 + 1e-9, string.format("%s %s %s %d fps the "
                      .. "panel at %.4f", size[2], side, phase, fps, at))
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
                          fps, tostring(t:GetTexture()), at, i - 1, before[i] or 0, a[i]))
                      end
                    end
                    was[t] = a
                  end
                  -- Sizes: every part that grows (bones' knobs, knots, the hide's whole sheet, rings, wolves).
                  for name, v in pairs(run:sizes(at)) do
                    local w = sizes[name]
                    if w then
                      assert.is_true(math.abs(v[1] - w) <= 0.35 * v[2] + 1e-9, string.format("%s %s %s %d fps %s "
                        .. "size %.3f to %.3f of %.3f at %.4f", size[2], side, phase, fps, name, w, v[1], v[2], at))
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
              local run = hunt:Begin(bodyOn(side, size[1], size[2], size[3]), phase)
              local m = s[phase].Margin * size[3]
              local what = string.format("%s %s %s m %s", size[2], side, phase, tostring(margin))
              for at = 0, run.clear, 0.01 do
                run:Draw(at)
                inside(run, size[1], size[2], m, what .. " " .. at)
              end
              if not margin then
                smooth(run, 0, run.clear, 0.002, hunt.TRAVEL_SPEED * size[3] * 0.002 + 1e-6, what)
              end
              run:Release()
            end
          end
        end
      end
    end)

    it("keep everything travelling within TRAVEL_SPEED, across and down together: small, full and huge, and large "
      .. "pieces carried flapping as hard as Check lets them", function()
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 }, { 3000, 2000, 1 }, { 1000, 458, 1, true } }) do
        local s = copy(SHIPPED)
        if size[4] then s.Close.Body.Cell, s.Close.Scraps.Flap = 160, 40 end
        theme(s)
        for _, phase in ipairs(size[4] and { "Close" } or { "Open", "Close" }) do
          local run = hunt:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), phase)
          if size[4] then
            local carried = 0
            for _, c in ipairs(run.cells) do
              if c.wolf then carried = carried + 1 end
            end
            assert.is_true(carried >= 2, "large pieces carried: " .. carried)
          end
          local most = hunt.TRAVEL_SPEED * size[3] * 0.0005 + 1e-6
          local was = {}
          for at = 0, run.clear, 0.0005 do
            run:Draw(at)
            for _, t in ipairs(run.taken) do
              if t:IsShown() then
                local c = corners(t)
                local w = was[t]
                if w then
                  for k = 1, 4 do
                    local d = math.sqrt((c[k][1] - w[k][1]) ^ 2 + (c[k][2] - w[k][2]) ^ 2)
                    assert.is_true(d <= most, string.format("%s %s x %s %s at %.4f: a corner went %.0f a second", phase,
                      size[2], size[1], tostring(t:GetTexture()), at, d / 0.0005))
                  end
                end
                was[t] = c
              else
                was[t] = nil
              end
            end
          end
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
          local run = hunt:Begin(bodyOn("RIGHT", 1000, 458), phase)
          for at = 0, run.clear, 0.002 do
            run:Draw(at)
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
        hunt:Init()
        local clock = os.clock()
        for _ = 1, 20 do
          local run = hunt:Begin(bodyOn("RIGHT", 1000, 458), phase)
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
          s.Open.Laces, s.Open.Wolves, s.Open.Rings, s.Open.Wisps = nil, nil, nil, nil
          s.Close.Snap, s.Close.Scraps, s.Close.Bones, s.Close.Dust = nil, nil, nil, nil
        end,
        function(s)
          s.Open.Laces.Count, s.Open.Wolves.Count, s.Open.Rings.Count, s.Open.Wisps.Count = 0, 0, 0, 0
          s.Close.Pack.Count, s.Close.Snap.Laces, s.Close.Dust.Count = 0, 0, 0
          s.Close.Body.Jitter, s.Open.Hide.Slack, s.Open.Hide.Overshoot, s.Open.Bones.Stagger = 0, 0, 0, 0
        end,
        function(s)
          s.Open.Margin, s.Close.Margin = 0, 0
        end,
        function(s)
          s.Open.Bones.Width, s.Open.Bones.Over = 120, 200
          s.Open.Knots.Size, s.Open.Wolves.Size, s.Open.Rings.Size = 400, 600, { 300, 900 }
          s.Close.Pack.Size, s.Close.Bones.Width = { 300, 600 }, 120
          s.Open.Hide.Slack, s.Open.Hide.Overshoot = 0.45, 0.9
          s.Close.Pack.Lanes = 8
        end,
        function(s)
          s.Close.Body.Cell = 4
          s.Open.Hide.Cells = 1
          s.Close.Pack.Speed = 40000
          s.Close.Scraps.Fall, s.Close.Scraps.Spin, s.Close.Scraps.Flap = 40000, 400, 40
          s.Close.Bones.Fall, s.Close.Bones.Spin = 40000, 400
          s.Open.Wisps.Rise, s.Open.Wolves.Rise, s.Close.Snap.Tremble, s.Close.Snap.Whip = 4000, 4000, 40, 40
        end,
      }
      for n, change in ipairs(cases) do
        local s = copy(SHIPPED)
        change(s)
        assert.are.same({}, hunt:Check(s, MAGHAR), n)
        theme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 30, 20, 1 }, { 0, 400, 1 }, { 600, 0, 1 }, { 0, 0, 1 } }) do
          local h, w, sc = size[1], size[2], size[3]
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            for _, phase in ipairs({ "Open", "Close" }) do
              local run = hunt:Begin(bodyOn(side, h, w, sc), phase)
              local margin = (s[phase].Margin or 0) * sc
              for at = 0, run.clear, 0.02 do
                run:Draw(at)
                inside(run, h, w, margin, n .. " " .. w .. "x" .. h .. " " .. side .. " " .. phase .. " " .. at)
              end
              if w > 100 and h > 100 and side == "RIGHT" then
                smooth(run, 0, run.clear, 0.002, hunt.TRAVEL_SPEED * sc * 0.002 + 1e-6, n .. " " .. phase)
              end
              run:Release()
            end
          end
        end
      end
    end)

    it("finishes a lattice and a mesh on a body so small its area is nothing, with a Cell smaller still, all finite",
      function()
      local s = copy(SHIPPED)
      s.Close.Body.Cell = 1e-300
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
          local run = hunt:Begin(bodyOn("RIGHT", 1e-162, 1e-162, 1), phase)
          for at = 0, run.clear, 0.05 do
            run:Draw(at)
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

  describe("a concave quad", function()
    it("draws a concave piece both triangles the right way round on either side (its split kept as it is turned over)",
      function()
      -- The piece the odd-numbers test found (a body 151.2 x 210 at 0.7, Jitter 0.35), as it lies.
      local c = { { x = 1062.6517, y = 803.4312, u = 0, v = 0 }, { x = 1035.3080, y = 784.6103, u = 0, v = 1 },
        { x = 1094.5623, y = 828.2164, u = 1, v = 0 }, { x = 1085.5295, y = 782.6185, u = 1, v = 1 } }
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = hunt:Begin(bodyOn(side, 210, 151.2, 0.7), "Close")
        local t = run.cells[1].texture
        run:quad(t, c[1], c[2], c[3], c[4])
        assert.is_true(bothRound(t), side)
        -- Every corner still carries its own art.
        for _, p in ipairs(c) do
          local x = side == "LEFT" and 2 * run.axis - p.x or p.x
          local _, u, v, d = cornerAt(t, x, p.y)
          assert.is_true(d < 1e-6 and u == p.u and v == p.v, side)
        end
        run:Release()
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
          local run = hunt:Begin(panel, phase)
          run:Draw(phase == "Open" and 0.75 or 0.06)
          fromFill(run, phase == "Open" and texturesOf(run.hide) or texturesOf(run.cells), fl, ft, 200, side .. " " .. phase)
          run:Release()
        end
      end
    end)

    it("keeps the body's own corner without a FillRect, or with one that has no rect yet", function()
      for _, side in ipairs({ "LEFT", "RIGHT" }) do
        local panel = panelOn(side)
        panel.FillRect = function() return nil end
        local run = hunt:Begin(panel, "Open")
        run:Draw(0.75)
        fromFill(run, texturesOf(run.hide), L, T, 200, side .. " nil")
        run:Release()
      end
    end)
  end)

  describe("runs", function()
    it("lingers on the layer's driver until its last part has gone, then stops it", function()
      local run = hunt:Begin(panelOn(), "Close")
      run:Linger(0.3)
      assert.is_true(hunt.living[run] == true)
      for _ = 1, math.ceil((run.clear - 0.3) / 0.01) + 2 do step(0.01) end
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)

    it("gives every texture back to the pool on Release, once", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = hunt:Begin(panelOn(), phase)
        local n = #run.taken
        local before = #hunt.pool
        run:Draw(0.7)
        run:Release()
        assert.are.equal(before + n, #hunt.pool)
        run:Release()
        assert.are.equal(before + n, #hunt.pool)
      end
    end)

    it("hands a pooled texture out with no gradient, texture coordinates or corners left from its last run", function()
      for _, first in ipairs({ "Open", "Close" }) do
        local run = hunt:Begin(panelOn(), first)
        run:Draw(0.7)
        for _, t in ipairs(run.taken) do
          t:SetGradient("HORIZONTAL", { r = 1, g = 1, b = 1, a = 1 }, { r = 1, g = 1, b = 1, a = 0 })
        end
        run:Release()
        for _, phase in ipairs({ "Open", "Close" }) do
          local nxt = hunt:Begin(panelOn(), phase)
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
      s.Close.Dust.Colors = { "NoSuchColor" }
      theme(s)
      local function out()
        local pooled, n = {}, 0
        for _, t in ipairs(hunt.pool) do pooled[t] = true end
        for _, r in ipairs({ hunt:Layer():GetRegions() }) do
          if not pooled[r] then n = n + 1 end
        end
        return n
      end
      local before = out()
      assert.is_false(pcall(hunt.Begin, hunt, panelOn(), "Close"))
      assert.are.equal(before, out())
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = hunt:Begin(panel, "Close")
      run:Linger(0.3)
      local other = hunt:Begin(panelOn(), "Close")
      other:Linger(0.3)
      hunt:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(hunt.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      hunt.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = hunt:Begin(panelOn(), "Close")
      local good = hunt:Begin(panelOn(), "Close")
      bad:Linger(0.3)
      good:Linger(0.3)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(hunt.living[good] == true)
      hunt.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = hunt:Begin(panelOn(), "Close")
      run:Linger(0.3)
      hunt:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)
end)
