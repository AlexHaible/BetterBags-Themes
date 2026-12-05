-- grave_spec.lua -- ns.Grave (themes/next/Grave.lua): a Next theme's panel opening as it rises out of a grave in green
-- plague mist, and closing as it rots away into a pile of bones and dust that sinks into the ground (Panel.Grave; the
-- Races - Undead theme).
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Grave.lua"))("BetterBags-Themes", ns)
local grave = ns.Grave

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

-- The test grave: a Margin of 100, roomy enough that the slab's tilt and wobble are never held in.
local GRAVE = {
  Open = {
    Reveal = { 0.7, 0.86 },
    Away = { 0.86, 0.95 },
    Margin = 100,
    Ground = { Texture = "Ground", Color = "White", Height = 20, In = { 0, 0.06 }, Tile = 160 },
    Rise = { Time = { 0.04, 0.64 }, Lurch = 2, Tilt = 4, Wobble = 8 },
    Body = { Texture = "Body", Color = "White", Tile = 200 },
    Soil = { Texture = "Soil", Colors = { "White", "Brown" }, Count = 10, Size = { 8, 12 }, Life = 0.5,
      Speed = { 120, 240 }, Gravity = 900, Spin = 360 },
    Mist = { Texture = "Mist", Colors = { "Green" }, Alpha = 0.6, BlendMode = "ADD", Count = 12, Size = { 60, 100 },
      Life = { 0.5, 0.9 }, Rise = 60, Drift = 40, Growth = 1.5 },
    Wisps = { Texture = "Wisp", Color = "Green", BlendMode = "ADD", Count = 5, Size = { 20, 40 }, Life = 0.6, Rise = 100,
      Sway = 12 },
  },
  Close = {
    Hide = 0.32,
    Vanish = { 0.1, 0.3 },
    Margin = 100,
    Rot = { Texture = "Body", Color = "White", Tile = 200, In = { 0.02, 0.08 }, Cols = 4, Rows = 6,
      Spread = { 0.06, 0.56 }, Tint = "Rot", Sag = 30,
      Stain = { Texture = "Stain", Color = "Green", Alpha = 0.8, Count = 8, Size = { 40, 80 } } },
    Crumble = { Fall = 30, Gravity = 900, Spin = 180, Life = 0.4 },
    Bones = { Texture = "Bones", Frames = 4, Colors = { "White" }, Count = 8, Size = { 20, 30 }, Gravity = 1400,
      Bounce = 0.3, Spin = 240 },
    Dust = { Texture = "Dust", Colors = { "Brown" }, Count = 10, Size = { 20, 30 }, Life = 0.5, Rise = 30, Drift = 20 },
    Sink = { Time = { 0.8, 1.2 }, Ground = { Texture = "Ground", Color = "Green", Height = 20, Tile = 160 } },
    Mist = { Texture = "Mist", Colors = { "Green" }, Alpha = 0.5, Count = 6, Size = { 40, 60 }, Life = { 0.4, 0.6 },
      Rise = 40, Drift = 20, Growth = 1.4 },
  },
}

-- The shipped numbers: the Races - Undead theme's own Panel.Grave (themes/next/Undead.lua), with its palette and art.
local UNDEAD
assert(loadfile(THEMES .. "themes/next/Undead.lua"))("BetterBags-Themes",
  { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\", RegisterNextTheme = function(t) UNDEAD = t end })
local SHIPPED = UNDEAD.Panel.Grave

-- The open's last part: the last mist puff, born by the rise's end (0.64), lives 0.9. The close's: the last mist puff,
-- born by the sink's end (1.2), lives 0.6.
local OPEN_CLEAR, CLOSE_CLEAR = 1.54, 1.8
-- The body: left 1000, top 900, 400 x 600 (to 300), its middle 1200, 600. The open's ground line 20 up from its bottom.
local L, T, B, R, CX, CY = 1000, 900, 300, 1400, 1200, 600
-- The ground band's top 20 up; its soil's visible top (the line everything is cut at) below its art's clear edge.
local BAND = B + 20
local LINE = B + 20 * (1 - grave.GROUND_CLEAR)
local WHITE, BROWN, GREEN, ROT = { 1, 1, 1, 1 }, { 0.5, 0.35, 0.2, 1 }, { 0.4, 0.9, 0.3, 1 }, { 0.3, 0.35, 0.15, 1 }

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

local function alpha(t)
  return (select(4, t:GetVertexColor()))
end

local function rgb(t)
  local r, g, b = t:GetVertexColor()
  return { r, g, b }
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
-- their texture coordinates on the art (tile units a repeat across and down), the art's u running with x, or against it
-- mirrored.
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

describe("ns.Grave", function()
  local savedRandom

  local function theme(spec, palette)
    UseNextTheme({
      Palette = palette or { White = WHITE, Brown = BROWN, Green = GREEN, Rot = ROT },
      Textures = { Body = "body.png", Ground = "ground.png", Soil = "soil.png", Mist = "mist.png", Wisp = "wisp.png",
        Bones = "bones.png", Dust = "dust.png", Stain = "stain.png" },
      Panel = { Grave = spec },
    })
  end

  local function panelOn(side, scale, strength, h, w)
    local s = scale or 1
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, h or 600 * s, w or 400 * s, s end,
      frame = strength and { GetAlpha = function() return strength end } or nil }
  end

  local function driver()
    return grave:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded(start)
    local seed = start or 11
    grave.Random = function()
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

  -- Every corner of a texture inside the rect, with a message.
  local function within(t, l, r, b, tp, what)
    for _, p in ipairs(corners(t)) do
      assert.is_true(p[1] >= l - 1e-6 and p[1] <= r + 1e-6 and p[2] >= b - 1e-6 and p[2] <= tp + 1e-6,
        string.format("%s %s at %.3f, %.3f", what, tostring(t:GetTexture()), p[1], p[2]))
    end
  end

  -- Every corner of every shown quad inside the body (h x w from 1000, 900) grown by margin on every side; every quad
  -- wound both ways alike.
  local function inside(run, h, w, margin, what)
    for _, t in ipairs(run.taken) do
      if t:IsShown() then
        within(t, L - margin, L + w + margin, T - h - margin, T + margin, what)
        assert.is_true(bothRound(t), what .. " " .. tostring(t:GetTexture()))
      end
    end
  end

  -- Nothing shown of a list of parts below the line (a number, or a function of the time).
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
          local x, y = middle(t)
          local a = alpha(t)
          local tex = tostring(t:GetTexture())
          local u = { t:GetTexCoord() }
          for _, n in ipairs(u) do
            assert.is_true(n == n and n > -math.huge and n < math.huge, what .. " " .. tex .. " coordinates at " .. at)
          end
          assert.is_true(x == x and y == y and a == a and math.abs(x) < 1e7 and math.abs(y) < 1e7,
            what .. " " .. tex .. " NaN at " .. at)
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
    UseNextTheme({ Palette = UNDEAD.Palette, Textures = UNDEAD.Textures, Panel = { Grave = spec } })
  end

  local function shipped()
    shippedTheme(copy(SHIPPED))
    return copy(SHIPPED)
  end

  before_each(function()
    savedRandom = grave.Random
    seeded()
    grave:Init()
    theme(copy(GRAVE))
  end)

  after_each(function()
    grave:Init()
    grave.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Grave.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Grave)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive, after those loaded before it", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Grave.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Grave }, with.PanelEngines)
    end)

    it("keeps the family's contract", function()
      assert.are.equal(0.95, grave.BUDGET)
      assert.are.equal(0.03, grave.MIN_SPAN)
      for _, name in ipairs({ "Init", "Random", "Spec", "Opens", "Closes", "OpenLock", "OpenTime", "CloseTime",
        "ClearTime", "Layer", "Begin", "ReleasePanel", "Step", "Check" }) do
        assert.are.equal("function", type(grave[name]), name)
      end
      local run = grave:Begin(panelOn(), "Open")
      for _, name in ipairs({ "Draw", "Unfold", "Raise", "Linger", "Release" }) do
        assert.are.equal("function", type(run[name]), name)
      end
      assert.are.equal("table", type(run.taken))
      run:Release()
    end)
  end)

  describe("Check", function()
    it("finds nothing wrong with a whole grave, or the shipped numbers", function()
      assert.are.same({}, grave:Check(copy(GRAVE)))
      assert.are.same({}, grave:Check(copy(SHIPPED)))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(GRAVE)
      s.Open.Body.Colour = "White"
      s.Close.Sink.Ground.Depth = 2
      s.Close.Dust = 4
      s.Open.Mist = "yes"
      s.Close.Crumble.Speed = 3
      local problems = grave:Check(s)
      assert.is_true(has(problems, "Panel.Grave.Open.Body.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Grave.Close.Sink.Ground.Depth: no such part"))
      assert.is_true(has(problems, "Panel.Grave.Close.Dust: a table"))
      assert.is_true(has(problems, "Panel.Grave.Open.Mist: a table"))
      assert.is_true(has(problems, "Panel.Grave.Close.Crumble.Speed: no such part"))
      assert.are.same({ "Panel.Grave: a table" }, grave:Check(4))
    end)

    it("needs a Reveal inside the bank's second, a Hide, and the panel faded out by it", function()
      local s = copy(GRAVE)
      s.Open.Reveal = { 0.7, 1.2 }
      s.Close.Hide = nil
      local problems = grave:Check(s)
      assert.is_true(has(problems, "Panel.Grave.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Grave.Close.Hide: more than nothing"))
      s = copy(GRAVE)
      s.Close.Vanish = { 0.1, 0.5 }
      assert.is_true(has(grave:Check(s), "Panel.Grave.Close.Vanish: ends by Hide"))
      s = copy(GRAVE)
      s.Open.Reveal = nil
      assert.is_true(has(grave:Check(s), "Panel.Grave.Open.Reveal: two numbers from 0, the first earlier"))
    end)

    it("needs the rise from 0, at least MIN_SPAN, risen by Reveal's start; the ground in by the rise", function()
      local s = copy(GRAVE)
      s.Open.Rise.Time = { 0.04, 0.75 }
      assert.is_true(has(grave:Check(s), "Panel.Grave.Open.Rise.Time: risen by Reveal's start"))
      s = copy(GRAVE)
      s.Open.Rise.Time = { 0.04, 0.05 }
      assert.is_true(has(grave:Check(s), "Panel.Grave.Open.Rise.Time: at least " .. grave.MIN_SPAN))
      s = copy(GRAVE)
      s.Open.Rise.Time = { -0.1, 0.5 }
      assert.is_true(has(grave:Check(s), "Panel.Grave.Open.Rise.Time: two numbers from 0"))
      s = copy(GRAVE)
      s.Open.Ground.In = { 0.1, 0.2 }
      assert.is_true(has(grave:Check(s), "Panel.Grave.Open.Ground.In: from no later than the rise"))
      s = copy(GRAVE)
      s.Open.Ground.In = { 0, 0.01 }
      assert.is_true(has(grave:Check(s), "Panel.Grave.Open.Ground.In: at least " .. grave.MIN_SPAN))
    end)

    it("needs Away from Reveal's end, at least MIN_SPAN, for any part of the open", function()
      local s = copy(GRAVE)
      s.Open.Away = { 0.8, 0.95 }
      assert.is_true(has(grave:Check(s), "Panel.Grave.Open.Away: from no earlier than Reveal's end"))
      s = copy(GRAVE)
      s.Open.Away = { 0.86, 0.87 }
      assert.is_true(has(grave:Check(s), "Panel.Grave.Open.Away: at least " .. grave.MIN_SPAN))
      s = copy(GRAVE)
      s.Open.Away = nil
      assert.is_true(has(grave:Check(s), "Panel.Grave.Open.Away: two numbers from 0"))
    end)

    it("keeps the wobble inside Margin and the tilt from 0 to 45 degrees", function()
      local s = copy(GRAVE)
      s.Open.Rise.Wobble = 120
      s.Open.Rise.Tilt = 50
      local problems = grave:Check(s)
      assert.is_true(has(problems, "Panel.Grave.Open.Rise.Wobble: within Margin"))
      assert.is_true(has(problems, "Panel.Grave.Open.Rise.Tilt: degrees from 0 to 45"))
      s = copy(GRAVE)
      s.Open.Margin = nil
      assert.is_true(has(grave:Check(s), "Panel.Grave.Open.Rise.Wobble: within Margin"))
    end)

    it("needs every window, range, count and size a run reads", function()
      local s = copy(GRAVE)
      s.Open.Ground.Height = 0
      s.Open.Rise.Lurch = 1.5
      s.Open.Soil.Count = -1
      s.Open.Soil.Size = { 0, 2 }
      s.Open.Soil.Speed = { 3, 1 }
      s.Open.Soil.Colors = { 3 }
      s.Open.Mist.Life = { 0.9, 0.5 }
      s.Open.Mist.Growth = 0
      s.Open.Wisps.Count = 2.5
      s.Open.Wisps.Sway = -1
      s.Open.Margin = -1
      s.Close.Rot.Cols = 0
      s.Close.Rot.Rows = 1.5
      s.Close.Rot.Tint = 3
      s.Close.Bones.Frames = 0
      s.Close.Bones.Bounce = 1
      s.Close.Bones.Gravity = 0
      s.Close.Dust.Life = 0
      s.Close.Sink.Ground.Height = -2
      s.Close.Crumble.Fall = -1
      local problems = grave:Check(s)
      for _, want in ipairs({
        "Open.Ground.Height: more than nothing", "Open.Rise.Lurch: a whole number from 0",
        "Open.Soil.Count: a whole number from 0", "Open.Soil.Size: two numbers more than nothing",
        "Open.Soil.Speed: two numbers from 0", "Open.Soil.Colors: palette names",
        "Open.Mist.Life: two numbers more than nothing", "Open.Mist.Growth: more than nothing",
        "Open.Wisps.Count: a whole number from 0", "Open.Wisps.Sway: no less than nothing",
        "Open.Margin: no less than nothing", "Close.Rot.Cols: a whole number more than nothing",
        "Close.Rot.Rows: a whole number more than nothing", "Close.Rot.Tint: a palette name",
        "Close.Bones.Frames: a whole number more than nothing", "Close.Bones.Bounce: a share from 0, below 1",
        "Close.Bones.Gravity: more than nothing", "Close.Dust.Life: more than nothing",
        "Close.Sink.Ground.Height: more than nothing", "Close.Crumble.Fall: no less than nothing",
      }) do
        assert.is_true(has(problems, "Panel.Grave." .. want))
      end
    end)

    it("takes counts of nothing, and no lurch", function()
      local s = copy(GRAVE)
      s.Open.Soil.Count, s.Open.Mist.Count, s.Open.Wisps.Count = 0, 0, 0
      s.Close.Bones.Count, s.Close.Dust.Count, s.Close.Mist.Count = 0, 0, 0
      s.Open.Rise.Lurch = 0
      assert.are.same({}, grave:Check(s))
    end)

    it("needs what a run needs of each part", function()
      local s = copy(GRAVE)
      s.Open.Ground.In = nil
      s.Open.Rise.Time = nil
      s.Open.Soil.Life = nil
      s.Open.Mist.Size = nil
      s.Close.Rot.Spread = nil
      s.Close.Bones.Count = nil
      s.Close.Sink.Time = nil
      s.Close.Sink.Ground.Texture = nil
      s.Close.Mist.Life = nil
      local problems = grave:Check(s)
      assert.is_true(has(problems, "Panel.Grave.Open.Ground.In: two numbers from 0"))
      assert.is_true(has(problems, "Panel.Grave.Open.Rise.Time: two numbers from 0"))
      assert.is_true(has(problems, "Panel.Grave.Open.Soil.Life: more than nothing"))
      assert.is_true(has(problems, "Panel.Grave.Open.Mist.Size: two numbers more than nothing"))
      assert.is_true(has(problems, "Panel.Grave.Close.Rot.Spread: two numbers from 0"))
      assert.is_true(has(problems, "Panel.Grave.Close.Bones.Count: a whole number from 0"))
      assert.is_true(has(problems, "Panel.Grave.Close.Sink.Time: two numbers from 0"))
      assert.is_true(has(problems, "Panel.Grave.Close.Sink.Ground.Texture: a texture"))
      assert.is_true(has(problems, "Panel.Grave.Close.Mist.Life: two numbers more than nothing"))
    end)

    it("needs art for every part it draws", function()
      local s = copy(GRAVE)
      s.Open.Body.Texture = nil
      s.Open.Ground.Texture = {}
      s.Open.Wisps.Texture = nil
      s.Close.Rot.Texture = nil
      s.Close.Bones.Texture = nil
      s.Close.Dust.Texture = nil
      local problems = grave:Check(s)
      for _, path in ipairs({ "Open.Body", "Open.Ground", "Open.Wisps", "Close.Rot", "Close.Bones", "Close.Dust" }) do
        assert.is_true(has(problems, "Panel.Grave." .. path .. ".Texture: a texture"), path)
      end
    end)

    it("needs the part each part belongs to", function()
      local s = copy(GRAVE)
      s.Open.Rise = nil
      local problems = grave:Check(s)
      for _, name in ipairs({ "Body", "Soil", "Mist", "Wisps" }) do
        assert.is_true(has(problems, "Panel.Grave.Open." .. name .. ": needs Rise"), name)
      end
      s = copy(GRAVE)
      s.Open.Body = nil
      assert.is_true(has(grave:Check(s), "Panel.Grave.Open.Rise: needs Body"))
      s = copy(GRAVE)
      s.Close.Rot = nil
      problems = grave:Check(s)
      for _, name in ipairs({ "Crumble", "Bones", "Dust" }) do
        assert.is_true(has(problems, "Panel.Grave.Close." .. name .. ": needs Rot"), name)
      end
      s = copy(GRAVE)
      s.Close.Sink = nil
      problems = grave:Check(s)
      assert.is_true(has(problems, "Panel.Grave.Close.Bones: needs Sink"))
      assert.is_true(has(problems, "Panel.Grave.Close.Mist: needs Sink"))
      s = copy(GRAVE)
      s.Close.Bones = nil
      assert.is_true(has(grave:Check(s), "Panel.Grave.Close.Sink: needs Bones"))
    end)

    it("needs the rot over the panel before it fades, spreading long enough, the sink after the bones land", function()
      local s = copy(GRAVE)
      s.Close.Rot.In = { 0.02, 0.2 }
      assert.is_true(has(grave:Check(s), "Panel.Grave.Close.Rot.In: up by Vanish's start"))
      s = copy(GRAVE)
      s.Close.Rot.Spread = { 0.06, 0.16 }
      assert.is_true(has(grave:Check(s), "Panel.Grave.Close.Rot.Spread: at least " .. grave.SPREAD_MIN))
      s = copy(GRAVE)
      s.Close.Rot.Spread = { 0.01, 0.56 }
      assert.is_true(has(grave:Check(s), "Panel.Grave.Close.Rot.Spread: from no earlier than In's start"))
      s = copy(GRAVE)
      s.Close.Sink.Time = { 0.6, 1.2 }
      assert.is_true(has(grave:Check(s), "Panel.Grave.Close.Sink.Time: from " .. grave.LAND
        .. " after Rot.Spread's end"))
      s = copy(GRAVE)
      s.Close.Sink.Time = { 0.8, 0.81 }
      assert.is_true(has(grave:Check(s), "Panel.Grave.Close.Sink.Time: at least " .. grave.MIN_SPAN))
    end)

    it("needs every life a part lives at least MIN_SPAN long", function()
      local s = copy(GRAVE)
      s.Open.Soil.Life = 0.01
      s.Open.Mist.Life = { 0.01, 0.5 }
      s.Open.Wisps.Life = 0.02
      s.Close.Crumble.Life = 0.01
      s.Close.Dust.Life = 0.01
      s.Close.Mist.Life = { 0.02, 0.5 }
      local problems = grave:Check(s)
      for _, path in ipairs({ "Open.Soil.Life", "Open.Mist.Life", "Open.Wisps.Life", "Close.Crumble.Life",
        "Close.Dust.Life", "Close.Mist.Life" }) do
        assert.is_true(has(problems, "Panel.Grave." .. path .. ": at least " .. grave.MIN_SPAN), path)
      end
    end)

    it("takes a rot's grid by its cells' size in place of Cols and Rows, its sag and its stains", function()
      local s = copy(GRAVE)
      s.Close.Rot.Cols, s.Close.Rot.Rows, s.Close.Rot.Cell = nil, nil, 50
      assert.are.same({}, grave:Check(s))
      s.Close.Rot.Cell = nil
      assert.is_true(has(grave:Check(s), "Panel.Grave.Close.Rot.Cell: Cell, or Cols and Rows"))
      s = copy(GRAVE)
      s.Close.Rot.Rows = nil
      assert.is_true(has(grave:Check(s), "Panel.Grave.Close.Rot.Cell: Cell, or Cols and Rows"))
      s = copy(GRAVE)
      s.Close.Rot.Cell, s.Close.Rot.Sag = 0, -1
      s.Close.Rot.Stain.Count, s.Close.Rot.Stain.Size, s.Close.Rot.Stain.Spots = -1, { 0, 3 }, 2
      local problems = grave:Check(s)
      assert.is_true(has(problems, "Panel.Grave.Close.Rot.Cell: more than nothing"))
      assert.is_true(has(problems, "Panel.Grave.Close.Rot.Sag: no less than nothing"))
      assert.is_true(has(problems, "Panel.Grave.Close.Rot.Stain.Count: a whole number from 0"))
      assert.is_true(has(problems, "Panel.Grave.Close.Rot.Stain.Size: two numbers more than nothing"))
      assert.is_true(has(problems, "Panel.Grave.Close.Rot.Stain.Spots: no such part"))
      s = copy(GRAVE)
      s.Close.Rot.Stain.Texture = nil
      assert.is_true(has(grave:Check(s), "Panel.Grave.Close.Rot.Stain.Texture: a texture"))
      s = copy(GRAVE)
      s.Close.Rot.Stain = 3
      assert.is_true(has(grave:Check(s), "Panel.Grave.Close.Rot.Stain: a table"))
      for _, k in ipairs({ "Texture", "Color", "Alpha", "BlendMode", "Count", "Size" }) do
        assert.is_true(grave.STAIN_KEYS[k], k)
      end
      for _, k in ipairs({ "Cell", "Sag", "Stain" }) do assert.is_true(grave.ROT_KEYS[k], k) end
    end)

    it("needs numbers that are finite", function()
      local s = copy(GRAVE)
      s.Open.Rise.Wobble = math.huge
      s.Open.Mist.Rise = 0 / 0
      s.Close.Rot.Spread = { 0.06, math.huge }
      s.Close.Bones.Spin = -math.huge
      s.Close.Sink.Ground.Tile = math.huge
      local problems = grave:Check(s)
      assert.is_true(has(problems, "Panel.Grave.Open.Rise.Wobble"))
      assert.is_true(has(problems, "Panel.Grave.Open.Mist.Rise"))
      assert.is_true(has(problems, "Panel.Grave.Close.Rot.Spread"))
      assert.is_true(has(problems, "Panel.Grave.Close.Bones.Spin"))
      assert.is_true(has(problems, "Panel.Grave.Close.Sink.Ground.Tile"))
    end)

    it("takes a grave with only the parts it has", function()
      assert.are.same({}, grave:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3, Vanish = { 0, 0.3 } } }))
      local s = copy(GRAVE)
      s.Open.Soil, s.Open.Mist, s.Open.Wisps, s.Open.Ground = nil, nil, nil, nil
      s.Close.Bones, s.Close.Sink, s.Close.Mist, s.Close.Crumble, s.Close.Dust = nil, nil, nil, nil, nil
      assert.are.same({}, grave:Check(s))
      s = copy(GRAVE)
      s.Close.Sink.Ground = nil
      assert.are.same({}, grave:Check(s))
    end)

    it("finds nothing wrong with the grave of any theme the addon ships, its palette names all there", function()
      local sonataNext = FreshNextThemes()
      local loader = dofile("tools/next_theme_check/themes.lua")
      local keys = loader.Load()
      local checked = {}
      for _, key in ipairs(keys) do
        local resolved = sonataNext:Resolve(key)
        local P = resolved.Panel and resolved.Panel.Grave
        if P ~= nil then
          table.insert(checked, key)
          assert.are.same({}, grave:Check(P), key)
          local names = {}
          local O, C = P.Open or {}, P.Close or {}
          for _, M in ipairs({ O.Soil, O.Mist, C.Bones, C.Dust, C.Mist }) do
            for _, n in ipairs(M and M.Colors or {}) do table.insert(names, n) end
          end
          table.insert(names, C.Rot and C.Rot.Tint)
          for _, n in ipairs(names) do
            assert.is_not_nil(resolved.Palette[n], key .. " names no color " .. n)
          end
        end
      end
      print("themes with a grave: " .. (#checked > 0 and table.concat(checked, ", ") or "none yet"))
      FreshNextThemes()
    end)

    it("names in its shipped numbers only palette colors and textures there are", function()
      -- The theme's own names, and Default's, which it inherits (White).
      local default = FreshNextThemes():Resolve("Default")
      FreshNextThemes()
      local SHIPPED_PALETTE = setmetatable(copy(UNDEAD.Palette), { __index = default.Palette })
      local SHIPPED_TEXTURES = setmetatable(copy(UNDEAD.Textures), { __index = default.Textures })
      for _, M in ipairs({ SHIPPED.Open.Soil, SHIPPED.Open.Mist, SHIPPED.Close.Bones, SHIPPED.Close.Dust,
        SHIPPED.Close.Mist }) do
        for _, n in ipairs(M.Colors) do assert.is_not_nil(SHIPPED_PALETTE[n], n) end
      end
      assert.is_not_nil(SHIPPED_PALETTE[SHIPPED.Close.Rot.Tint])
      for _, M in ipairs({ SHIPPED.Open.Ground, SHIPPED.Open.Body, SHIPPED.Open.Soil, SHIPPED.Open.Mist,
        SHIPPED.Open.Wisps, SHIPPED.Close.Rot, SHIPPED.Close.Bones, SHIPPED.Close.Dust, SHIPPED.Close.Sink.Ground,
        SHIPPED.Close.Mist }) do
        assert.is_not_nil(SHIPPED_TEXTURES[M.Texture], M.Texture)
        if M.Color then assert.is_not_nil(SHIPPED_PALETTE[M.Color], M.Color) end
      end
      -- The art the brief names: the body, ground, mist, wisp, soil, bones and dust.
      for _, file in ipairs({ "ground.png", "mist.png", "wisp.png", "soil.png", "bones.png", "dust.png", "body.png" }) do
        local found = false
        for _, f in pairs(UNDEAD.Textures) do found = found or f:sub(-#file) == file end
        assert.is_true(found, file)
      end
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(grave:Spec())
      assert.is_false(grave:Opens())
      assert.is_false(grave:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.is_true(grave:Opens() and grave:Closes())
      assert.are.equal(0.86, grave:OpenTime())
      assert.are.equal(0.86, grave:OpenLock())
      assert.are.equal(0.32, grave:CloseTime())
    end)

    it("knows when each phase's last part has gone", function()
      assert.is_true(near(grave:ClearTime("Open"), OPEN_CLEAR), grave:ClearTime("Open"))
      assert.is_true(near(grave:ClearTime("Close"), CLOSE_CLEAR), grave:ClearTime("Close"))
      local s = copy(GRAVE)
      s.Open.Mist = nil
      s.Close.Mist = nil
      theme(s)
      -- The last wisp, born by 0.64, lives 0.6; the last dust, born by the sink's start (0.8), lives 0.5.
      assert.is_true(near(grave:ClearTime("Open"), 1.24), grave:ClearTime("Open"))
      assert.is_true(near(grave:ClearTime("Close"), 1.3), grave:ClearTime("Close"))
      s.Open.Wisps = nil
      s.Close.Dust = nil
      theme(s)
      -- Away's end; the sink's end.
      assert.is_true(near(grave:ClearTime("Open"), 0.95), grave:ClearTime("Open"))
      assert.is_true(near(grave:ClearTime("Close"), 1.2), grave:ClearTime("Close"))
      s.Close.Bones, s.Close.Sink = nil, nil
      theme(s)
      -- The last cell eaten by the spread's end (0.56), falling 0.4.
      assert.is_true(near(grave:ClearTime("Close"), 0.96), grave:ClearTime("Close"))
      s.Close.Crumble = nil
      theme(s)
      assert.is_true(near(grave:ClearTime("Close"), 0.56), grave:ClearTime("Close"))
      s.Open = { Reveal = { 0.2, 0.5 } }
      s.Close = { Hide = 0.3, Vanish = { 0, 0.3 } }
      theme(s)
      assert.is_true(near(grave:ClearTime("Open"), 0.5), grave:ClearTime("Open"))
      assert.is_true(near(grave:ClearTime("Close"), 0.3), grave:ClearTime("Close"))
    end)

    it("lists in its key tables every key the test grave gives, and every key design.md names", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      local O, C = GRAVE.Open, GRAVE.Close
      each(GRAVE, grave.KEYS, "Grave")
      each(O, grave.OPEN_KEYS, "Open")
      each(O.Ground, grave.GROUND_KEYS, "Ground")
      each(O.Rise, grave.RISE_KEYS, "Rise")
      each(O.Body, grave.BODY_KEYS, "Body")
      each(O.Soil, grave.SOIL_KEYS, "Soil")
      each(O.Mist, grave.MIST_KEYS, "Mist")
      each(O.Wisps, grave.WISPS_KEYS, "Wisps")
      each(C, grave.CLOSE_KEYS, "Close")
      each(C.Rot, grave.ROT_KEYS, "Rot")
      each(C.Crumble, grave.CRUMBLE_KEYS, "Crumble")
      each(C.Bones, grave.BONES_KEYS, "Bones")
      each(C.Dust, grave.DUST_KEYS, "Dust")
      each(C.Sink, grave.SINK_KEYS, "Sink")
      each(C.Sink.Ground, grave.EARTH_KEYS, "Sink.Ground")
      each(C.Mist, grave.MIST_KEYS, "Close.Mist")
      each(SHIPPED.Open.Wisps, grave.WISPS_KEYS, "shipped Wisps")
      each(SHIPPED.Close.Dust, grave.DUST_KEYS, "shipped Dust")
      for _, k in ipairs({ "Texture", "Color", "Alpha", "Height", "In" }) do assert.is_true(grave.GROUND_KEYS[k], k) end
      for _, k in ipairs({ "Time", "Lurch", "Tilt", "Wobble" }) do assert.is_true(grave.RISE_KEYS[k], k) end
      for _, k in ipairs({ "Texture", "Color", "Tile" }) do assert.is_true(grave.BODY_KEYS[k], k) end
      for _, k in ipairs({ "Texture", "Colors", "Count", "Size", "Life", "Speed", "Gravity", "Spin" }) do
        assert.is_true(grave.SOIL_KEYS[k], k)
      end
      for _, k in ipairs({ "Texture", "Colors", "Alpha", "BlendMode", "Count", "Size", "Life", "Rise", "Drift",
        "Growth" }) do
        assert.is_true(grave.MIST_KEYS[k], k)
      end
      for _, k in ipairs({ "Texture", "Color", "Alpha", "BlendMode", "Count", "Size", "Life", "Rise", "Sway" }) do
        assert.is_true(grave.WISPS_KEYS[k], k)
      end
      for _, k in ipairs({ "Texture", "Color", "Alpha", "Tile", "In", "Cols", "Rows", "Spread", "Tint" }) do
        assert.is_true(grave.ROT_KEYS[k], k)
      end
      for _, k in ipairs({ "Fall", "Gravity", "Spin", "Life" }) do assert.is_true(grave.CRUMBLE_KEYS[k], k) end
      for _, k in ipairs({ "Texture", "Frames", "Colors", "Count", "Size", "Gravity", "Bounce" }) do
        assert.is_true(grave.BONES_KEYS[k], k)
      end
      for _, k in ipairs({ "Texture", "Colors", "Count", "Size", "Life", "Rise", "Drift" }) do
        assert.is_true(grave.DUST_KEYS[k], k)
      end
      for _, k in ipairs({ "Time", "Ground" }) do assert.is_true(grave.SINK_KEYS[k], k) end
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels and Wardrum's, taking no mouse", function()
      local layer = grave:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(43, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = grave:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(grave:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("held in by the body's sides", function()
    it("fades a small part as its leading edge nears a side, and holds it in", function()
      local run = grave:Begin(panelOn(), "Open")
      local band = math.max(8 * 0.5, grave.FADE)
      local function at(x, y, wantX, wantY, wantShows)
        local hx, hy, shows = run:held(x, y, 8, 8)
        assert.is_true(near(hx, wantX) and near(hy, wantY) and near(shows, wantShows),
          string.format("%.2f, %.2f: %.2f, %.2f, %.3f", x, y, hx, hy, shows))
      end
      at(R - 10, CY, R - 10, CY, 2 / band)
      at(CX, T - 9, CX, T - 9, 1 / band)
      at(CX, B + 11, CX, B + 11, 3 / band)
      at(R + 5, T + 5, R - 8, T - 8, 0)
      at(CX, CY, CX, CY, 1)
      at(L - 5, CY, L + 8, CY, 0)
      run:Release()
    end)
  end)

  describe("risen out of a grave", function()

    it("shows the panel over its Reveal, none before", function()
      local run = grave:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.5))
      assert.is_true(near(run:Unfold(0.78), smoothstep(0.7, 0.86, 0.78)))
      assert.are.equal(1, run:Unfold(0.86))
      run:Release()
    end)

    it("lays the grave's mouth along the bottom, Height tall, in over In, out over Away, its art along it", function()
      local run = grave:Begin(panelOn(), "Open")
      run:Unfold(0)
      assert.is_false(run.ground:IsShown() and alpha(run.ground) > 0)
      run:Unfold(0.03)
      local l, r, b, tp = box(run.ground)
      assert.is_true(near(l, L) and near(r, R) and near(b, B) and near(tp, BAND), string.format("%.2f %.2f", b, tp))
      assert.is_true(near(alpha(run.ground), smoothstep(0, 0.06, 0.03)))
      local _, u0, v0 = cornerAt(run.ground, L, BAND)
      local _, u1, v1 = cornerAt(run.ground, R, B)
      assert.is_true(near(u0, 0) and near(v0, 0) and near(u1, 400 / 160) and near(v1, 1), u1 .. " " .. v1)
      run:Unfold(0.9)
      assert.is_true(near(alpha(run.ground), 1 - smoothstep(0.86, 0.95, 0.9)))
      run:Unfold(0.95)
      assert.is_false(run.ground:IsShown() and alpha(run.ground) > 0)
      run:Release()
    end)

    it("shows nothing of the slab before the rise, and nothing below the ground line ever", function()
      local run = grave:Begin(panelOn(), "Open")
      run:Unfold(0.03)
      assert.is_false(run.slab:IsShown())
      for at = 0.04, 0.95, 0.002 do
        run:Unfold(at)
        above({ run.slab }, LINE, tostring(at))
      end
      run:Release()
    end)

    it("comes up out of the ground: at its start no more than a sliver, rising from wholly below the line", function()
      local run = grave:Begin(panelOn(), "Open")
      run:Unfold(0.0405)
      if run.slab:IsShown() then
        local l, r, b, tp = box(run.slab)
        assert.is_true(math.min(r - l, tp - b) < 1, string.format("%.2f x %.2f", r - l, tp - b))
      end
      local last = -math.huge
      for at = 0.05, 0.64, 0.01 do
        run:Unfold(at)
        local _, _, _, tp = box(run.slab)
        assert.is_true(tp >= last - 1e-6, at)
        last = tp
      end
      run:Release()
    end)

    it("cuts at the soil's visible top, under the ground art's clear edge, the band over the cut (review 3)", function()
      -- textures/next/Undead/ground.png: rows 0 to 4 of 32 clear, half seen at about row 7 (read with a stdlib PNG
      -- reader): cut at its band's top, a see-through strip showed between the slab and the soil.
      assert.is_true(grave.GROUND_CLEAR >= 5 / 32 and grave.GROUND_CLEAR <= 8 / 32, grave.GROUND_CLEAR)
      local run = grave:Begin(panelOn(), "Open")
      run:Unfold(0.7)
      local _, _, b = box(run.slab)
      local _, _, gb, gt = box(run.ground)
      assert.is_true(near(b, gb + 20 * (1 - grave.GROUND_CLEAR)) and b < gt - 3, b .. " " .. gt)
      run:Release()
      run = grave:Begin(panelOn(), "Close")
      run:Raise(1.0)
      local _, _, eb, et = box(run.earth)
      assert.is_true(near(run:lineAt(1.0), et - 20 * grave.GROUND_CLEAR) and run:lineAt(1.0) > eb)
      -- Before the earth has grown past its clear edge, the line stays on the floor.
      assert.is_true(near(run:lineAt(0.81), B))
      run:Release()
    end)

    it("rests where the body lies at the rise's end, cut at the ground, its art where it lies", function()
      local run = grave:Begin(panelOn(), "Open")
      run:Unfold(0.7)
      local l, r, b, tp = box(run.slab)
      assert.is_true(near(l, L) and near(r, R) and near(b, LINE) and near(tp, T), string.format("%.3f %.3f %.3f %.3f",
        l, r, b, tp))
      local _, u, v = cornerAt(run.slab, L, T)
      assert.is_true(near(u, 0) and near(v, 0))
      local _, u2, v2 = cornerAt(run.slab, R, LINE)
      assert.is_true(near(u2, 400 / 200) and near(v2, (T - LINE) / 200), u2 .. " " .. v2)
      run:Release()
    end)

    it("is cut from its art, never squeezed, at every moment of the rise, tilted or not", function()
      local run = grave:Begin(panelOn(), "Open")
      for at = 0.045, 0.7, 0.005 do
        run:Unfold(at)
        if run.slab:IsShown() then
          assert.is_true(rigid(run.slab, 200, 200), tostring(at))
        end
      end
      run:Release()
    end)

    it("rises eased, its speed dipping Lurch times, never sinking back", function()
      local function dips(lurch)
        local s = copy(GRAVE)
        s.Open.Rise.Lurch = lurch
        theme(s)
        local run = grave:Begin(panelOn(), "Open")
        local n, prev, speeds = 0, nil, {}
        for i = 0, 600 do
          local at = 0.04 + 0.6 * i / 600
          local p = run:riseAt(at)
          if prev then
            assert.is_true(p >= prev - 1e-12, "sank back at " .. at)
            table.insert(speeds, p - prev)
          end
          prev = p
        end
        for i = 2, #speeds - 1 do
          if speeds[i] < speeds[i - 1] and speeds[i] < speeds[i + 1] then n = n + 1 end
        end
        assert.is_true(near(run:riseAt(0.04), 0) and near(run:riseAt(0.64), 1))
        run:Release()
        return n
      end
      assert.are.equal(2, dips(2))
      assert.are.equal(3, dips(3))
      assert.are.equal(0, dips(0))
    end)

    it("comes out level, leans to Tilt at first and rights itself, wobbling across and dying out, upright and still at "
      .. "its end", function()
      local run = grave:Begin(panelOn(), "Open")
      local _, th0 = run:riseAt(0.04)
      assert.is_true(near(th0, 0), th0)
      -- Its most lean in the rise's first tenth, nearly Tilt; never more after it.
      local most, last = 0, nil
      local swung = false
      for at = 0.04, 0.64, 0.0005 do
        local _, th, dx = run:riseAt(at)
        assert.is_true(th >= 0 and th <= math.rad(4) + 1e-12)
        if at <= 0.1 then
          most = math.max(most, th)
        else
          assert.is_true(th <= (last or math.huge) + 1e-12, at)
          last = th
        end
        assert.is_true(math.abs(dx) <= 8 + 1e-9)
        swung = swung or dx < -1
      end
      assert.is_true(most > 0.9 * math.rad(4), most)
      assert.is_true(swung)
      local _, th1, dx1 = run:riseAt(0.64)
      assert.is_true(near(th1, 0) and near(dx1, 0))
      -- The drawn top edge leans by the tilt.
      run:Unfold(0.3)
      local _, th = run:riseAt(0.3)
      local c = corners(run.slab)
      local lean = math.atan2(c[3][2] - c[1][2], c[3][1] - c[1][1])
      assert.is_true(near(lean, th, 1e-6), lean .. " " .. th)
      run:Release()
    end)

    it("caps the tilt so the slab's bottom corners stay under the line and its top under the body's", function()
      local s = copy(GRAVE)
      s.Open.Rise.Tilt = 45
      s.Open.Rise.Wobble = 0
      theme(s)
      local run = grave:Begin(panelOn(nil, nil, nil, 120, 400), "Open")
      local th = 0
      for at = 0.04, 0.64, 0.001 do th = math.max(th, select(2, run:riseAt(at))) end
      assert.is_true(th < math.rad(45) * 0.9 and th > 0, th)
      for at = 0.04, 0.95, 0.002 do
        run:Unfold(at)
        above({ run.slab }, 900 - 120 + 20 * (1 - grave.GROUND_CLEAR), tostring(at))
        if run.slab:IsShown() then
          local _, _, _, tp = box(run.slab)
          assert.is_true(tp <= 900 + 1e-6, at)
        end
      end
      run:Release()
    end)

    it("bursts clods of soil up from the ground line over the rise's first third, each seen, inside the body", function()
      local run = grave:Begin(panelOn(), "Open")
      assert.are.equal(10, #run.soil)
      for _, c in ipairs(run.soil) do
        assert.is_true(c.born >= 0.04 - 1e-9 and c.born <= 0.24 + 1e-9, c.born)
        assert.is_true(near(c.y0, LINE))
        assert.is_true(c.vy > 0)
      end
      for at = 0, OPEN_CLEAR, 0.005 do
        run:Unfold(at)
        for _, c in ipairs(run.soil) do
          if c.texture:IsShown() then within(c.texture, L, R, B, T, "soil " .. at) end
        end
      end
      for i, a in ipairs(strongest(run, run.soil, 0, 1, 0.002)) do
        assert.is_true(a > 0.3, "clod " .. i .. " at most " .. a)
      end
      run:Release()
    end)

    it("rolls green mist out along the ground over the rise, swelling, rising, drifting out, each puff seen", function()
      local run = grave:Begin(panelOn(), "Open")
      assert.are.equal(12, #run.mist)
      for _, m in ipairs(run.mist) do
        assert.is_true(m.born >= 0.04 - 1e-9 and m.born <= 0.64 + 1e-9)
        assert.is_true(near(m.y0, LINE))
      end
      local m = run.mist[1]
      run:Unfold(m.born + m.life * 0.1)
      local x1, y1 = middle(m.texture)
      local l1, r1 = box(m.texture)
      run:Unfold(m.born + m.life * 0.6)
      local x2, y2 = middle(m.texture)
      local l2, r2 = box(m.texture)
      assert.is_true(y2 > y1 and (r2 - l2) > (r1 - l1))
      assert.is_true((x2 - x1) * (m.x0 - CX) >= 0)
      for at = 0, OPEN_CLEAR, 0.005 do
        run:Unfold(at)
        for _, p in ipairs(run.mist) do
          if p.texture:IsShown() then within(p.texture, L - 100, R + 100, B - 100, T + 100, "mist " .. at) end
        end
      end
      for i, a in ipairs(strongest(run, run.mist, 0, OPEN_CLEAR, 0.004)) do
        assert.is_true(a > 0.3, "puff " .. i .. " at most " .. a)
      end
      run:Release()
    end)

    it("lingers its mist after the panel shows, all gone by ClearTime", function()
      local run = grave:Begin(panelOn(), "Open")
      run:Unfold(1.0)
      local any = false
      for _, p in ipairs(run.mist) do any = any or (p.texture:IsShown() and alpha(p.texture) > 0) end
      assert.is_true(any)
      run:Unfold(OPEN_CLEAR)
      for _, t in ipairs(run.taken) do
        assert.is_false(t:IsShown() and alpha(t) > 0, tostring(t:GetTexture()))
      end
      run:Release()
    end)

    it("curls wisps up off the slab's top edge as it rises, swaying, each seen, inside the body grown by Margin", function()
      local run = grave:Begin(panelOn(), "Open")
      assert.are.equal(5, #run.wisps)
      for _, w in ipairs(run.wisps) do
        run:Unfold(w.born + 0.02)
        local sl, sr, _, stp = box(run.slab)
        if w.texture:IsShown() then
          -- Its middle on the edge, a little risen.
          local wx, wy = middle(w.texture)
          assert.is_true(wy <= stp + 10 and wy >= LINE - 1e-6, string.format("%.2f against %.2f", wy, stp))
          assert.is_true(wx >= sl - 20 and wx <= sr + 20)
        end
      end
      for at = 0, OPEN_CLEAR, 0.005 do
        run:Unfold(at)
        for _, w in ipairs(run.wisps) do
          if w.texture:IsShown() then within(w.texture, L - 100, R + 100, B - 100, T + 100, "wisp " .. at) end
        end
      end
      for i, a in ipairs(strongest(run, run.wisps, 0, OPEN_CLEAR, 0.004)) do
        assert.is_true(a > 0.3, "wisp " .. i .. " at most " .. a)
      end
      run:Release()
    end)

    it("stays inside the body grown by Margin, moving smoothly, every quad the right way round, on either side and at a "
      .. "scale", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, s in ipairs({ 1, 0.5 }) do
          local run = grave:Begin(panelOn(side, s), "Open")
          for at = 0, OPEN_CLEAR, 0.005 do
            run:Unfold(at)
            inside(run, 600 * s, 400 * s, 100 * s, side .. " " .. s .. " " .. at)
            above({ run.slab }, 900 - 600 * s + 20 * s * (1 - grave.GROUND_CLEAR), side .. " " .. s .. " " .. at)
          end
          smooth(run, 0, OPEN_CLEAR, 0.0005, 3, side .. " " .. s)
          run:Release()
        end
      end
    end)

    it("draws the mirror image on a panel on the left of the screen, the body's art the right way round", function()
      for _, at in ipairs({ 0.05, 0.1, 0.2, 0.3, 0.5, 0.65, 0.8, 0.9, 1.2 }) do
        seeded()
        local right = grave:Begin(panelOn("RIGHT"), "Open")
        right:Unfold(at)
        seeded()
        local left = grave:Begin(panelOn("LEFT"), "Open")
        left:Unfold(at)
        assert.are.same(shapes(right), shapes(left, true, CX), tostring(at))
        right:Release()
        left:Release()
      end
      local left = grave:Begin(panelOn("LEFT"), "Open")
      left:Unfold(0.8)
      local _, u = cornerAt(left.slab, L, T)
      assert.is_true(near(u, 0), u)
      local _, u2 = cornerAt(left.slab, R, T)
      assert.is_true(near(u2, 2), u2)
      left:Release()
    end)
  end)

  describe("rotted into a pile of bones", function()
    local CELL = grave.CELL_SHARE * 0.5

    it("fades the panel over Vanish and hides it at Hide", function()
      local run = grave:Begin(panelOn(), "Close")
      assert.are.equal(1, run:Raise(0.05))
      assert.is_true(near(run:Raise(0.2), 1 - smoothstep(0.1, 0.3, 0.2)))
      assert.are.equal(0, run:Raise(0.32))
      run:Release()
    end)

    it("lays the body's art over the panel as Cols x Rows cells where they lie, in over In", function()
      local run = grave:Begin(panelOn(), "Close")
      assert.are.equal(24, #run.cells)
      run:Raise(0.05)
      local covered = 0
      for _, c in ipairs(run.cells) do
        local l, r, b, tp = box(c.texture)
        within(c.texture, L, R, B, T, "cell")
        covered = covered + (r - l) * (tp - b)
        assert.is_true(near(alpha(c.texture), smoothstep(0.02, 0.08, 0.05)))
        assert.is_true(near(r - l, 100) and near(tp - b, 100))
        local _, u, v = cornerAt(c.texture, l, tp)
        assert.is_true(near(u, (l - L) / 200) and near(v, (T - tp) / 200))
      end
      assert.is_true(near(covered, 400 * 600))
      run:Release()
    end)

    it("rots each cell from the top down and the edges in, each darkening toward Tint, falling still mostly whole, eaten "
      .. "as it falls", function()
      local run = grave:Begin(panelOn(), "Close")
      local top, bottom, edge, mid = 0, 0, 0, 0
      for _, c in ipairs(run.cells) do
        assert.is_true(c.t0 >= 0.06 - 1e-9 and c.t0 + CELL <= 0.56 + 1e-9, c.t0)
        assert.is_true(c.tf >= c.t0 + 0.6 * CELL - 1e-9 and c.tf <= c.t0 + CELL + 1e-9, c.tf)
        if c.row == 1 then top = top + c.t0 end
        if c.row == 6 then bottom = bottom + c.t0 end
        if c.col == 1 or c.col == 4 then edge = edge + c.t0 else mid = mid + c.t0 end
      end
      assert.is_true(top < bottom and edge < mid)
      for _, c in ipairs(run.cells) do
        run:Raise(c.t0 - 1e-4)
        local l0, r0 = box(c.texture)
        local a0 = area(c.texture)
        assert.is_true(near(rgb(c.texture)[1], 1, 1e-3))
        run:Raise(c.t0 + CELL / 2)
        local col = rgb(c.texture)
        assert.is_true(near(col[1], ROT[1]) and near(col[2], ROT[2]) and near(col[3], ROT[3]))
        local l1, r1 = box(c.texture)
        assert.is_true(near(r1 - l1, r0 - l0), "not yet eaten")
        run:Raise(c.tf - 1e-4)
        assert.is_true(area(c.texture) > 0.8 * a0, "mostly whole as it starts to fall")
        -- Eaten, not squeezed: its art cut where it lies.
        assert.is_true(rigid(c.texture, 200, 200))
        run:Raise(c.tf + 0.2)
        if c.texture:IsShown() then
          assert.is_true(area(c.texture) < 0.75 * 0.75 * a0, "eaten as it falls")
          assert.is_true(rigid(c.texture, 200, 200))
        end
      end
      run:Release()
    end)

    it("drops each cell once eaten through, turning, shrinking, fading, held in, coming to rest on the ground", function()
      local run = grave:Begin(panelOn(), "Close")
      for _, c in ipairs(run.cells) do
        local tf = c.tf
        run:Raise(tf - 1e-4)
        local _, y0 = middle(c.texture)
        local tex = c.texture
        run:Raise(tf + 0.3)
        assert.are.equal(tex, c.texture)
        if c.texture:IsShown() then
          local _, y1 = middle(c.texture)
          assert.is_true(y1 <= y0 + 1e-6)
          assert.is_true(alpha(c.texture) < 1)
          above({ c.texture }, B, "piece")
        end
        run:Raise(tf + 0.4 + 1e-4)
        assert.is_false(c.texture:IsShown() and alpha(c.texture) > 0)
      end
      -- A piece high up falls far.
      local high = run.cells[1]
      run:Raise(high.tf)
      local _, y0 = middle(high.texture)
      run:Raise(high.tf + 0.2)
      local _, y1 = middle(high.texture)
      assert.is_true(y0 - y1 > 0.5 * 900 * 0.2 * 0.2 - 1)
      run:Release()
    end)

    it("drops bones from where cells crumbled into a heap on the ground, bouncing, at rest flat before the sink", function()
      local run = grave:Begin(panelOn(), "Close")
      assert.are.equal(8, #run.bones)
      local spread = 0
      for _, b in ipairs(run.bones) do
        local c = run.cells[b.cell]
        assert.is_true(near(b.born, c.tf))
        run:Raise(b.born + 0.001)
        local bx, by = middle(b.texture)
        local cx, cy = c.mx, c.my - c.sag
        assert.is_true(math.abs(bx - cx) < b.size and by >= cy - b.size, string.format("%.1f,%.1f vs %.1f,%.1f", bx, by,
          cx, cy))
        assert.is_true(b.rest <= 0.8 + 1e-9, b.rest)
        run:Raise(0.8)
        local l, r, bt, tp = box(b.texture)
        assert.is_true(near(r - l, b.size) and near(tp - bt, b.size), "flat")
        assert.is_true(bt >= B - 1e-6)
        spread = spread + math.abs((l + r) / 2 - CX)
        -- A small bounce: up again after it first lands.
        if b.land < b.rest - 1e-6 then
          run:Raise(b.land)
          local _, ya = middle(b.texture)
          run:Raise((b.land + b.rest) / 2)
          local _, yb = middle(b.texture)
          assert.is_true(yb > ya + 1e-6)
        end
      end
      -- Heaped toward the middle: over many seeds nearer it than spread evenly across (about 60 against 90 here).
      local far, n = 0, 0
      for seed = 1, 30 do
        seeded(seed * 31)
        local other = grave:Begin(panelOn(), "Close")
        for _, b in ipairs(other.bones) do far, n = far + math.abs(b.xr - CX), n + 1 end
        other:Release()
      end
      assert.is_true(far / n < 72, far / n)
      assert.is_true(spread > 0)
      for at = 0, CLOSE_CLEAR, 0.004 do
        run:Raise(at)
        for _, b in ipairs(run.bones) do
          if b.texture:IsShown() then within(b.texture, L, R, B, T, "bone " .. at) end
        end
      end
      for i, a in ipairs(strongest(run, run.bones, 0, 1, 0.004)) do
        assert.is_true(a > 0.9, "bone " .. i .. " at most " .. a)
      end
      run:Release()
    end)

    it("draws each bone from its frame of the sheet", function()
      local run = grave:Begin(panelOn(), "Close")
      run:Raise(0.8)
      for _, b in ipairs(run.bones) do
        local uv = { b.texture:GetTexCoord() }
        local lo, hi = math.huge, -math.huge
        for k = 1, 4 do lo, hi = math.min(lo, uv[2 * k - 1]), math.max(hi, uv[2 * k - 1]) end
        assert.is_true(near(lo, b.frame / 4) and near(hi, (b.frame + 1) / 4), lo .. " " .. hi)
      end
      run:Release()
    end)

    it("puffs dust from crumbling cells and where bones land, each seen, held in the body", function()
      local run = grave:Begin(panelOn(), "Close")
      assert.are.equal(10, #run.dust)
      local fromBones = 0
      for _, d in ipairs(run.dust) do
        if d.bone then fromBones = fromBones + 1 end
      end
      assert.is_true(fromBones > 0 and fromBones < 10)
      for at = 0, CLOSE_CLEAR, 0.004 do
        run:Raise(at)
        for _, d in ipairs(run.dust) do
          if d.texture:IsShown() then within(d.texture, L, R, B, T, "dust " .. at) end
        end
      end
      for i, a in ipairs(strongest(run, run.dust, 0, CLOSE_CLEAR, 0.002)) do
        assert.is_true(a > 0.3, "puff " .. i .. " at most " .. a)
      end
      run:Release()
    end)

    it("sinks the pile into the ground over the sink, cut at the line as the earth closes over it", function()
      local run = grave:Begin(panelOn(), "Close")
      run:Raise(0.79)
      local before = shapes(run)
      assert.is_true(near(run:lineAt(0.79), B))
      assert.is_true(near(run:lineAt(0.95), B + 20 * (1 - grave.GROUND_CLEAR)))
      for at = 0.8, 1.2, 0.002 do
        run:Raise(at)
        local line = run:lineAt(at)
        above(run.bones, line, "bone " .. at)
        above(run.dust, line, "dust " .. at)
        if run.earth:IsShown() then
          local l, r, b, tp = box(run.earth)
          -- The band from the floor, the line its soil's visible top under its clear edge.
          assert.is_true(near(l, L) and near(r, R) and near(b, B) and near(tp, B + run:earthAt(at)), at)
          assert.is_true(near(line, math.max(B, tp - 20 * grave.GROUND_CLEAR)), at)
        end
        for _, bone in ipairs(run.bones) do
          if bone.texture:IsShown() then
            -- Cut, never squeezed: its art's height over its shown height is its frame's.
            assert.is_true(rigid(bone.texture, 4 * bone.size, bone.size), at)
          end
        end
      end
      run:Raise(1.2)
      for _, b in ipairs(run.bones) do assert.is_false(b.texture:IsShown(), "sunk") end
      assert.is_true(#before > 0)
      run:Release()
    end)

    it("raises a little mist where the pile sinks, each puff seen", function()
      local run = grave:Begin(panelOn(), "Close")
      assert.are.equal(6, #run.mist)
      for _, m in ipairs(run.mist) do
        assert.is_true(m.born >= 0.8 - 1e-9 and m.born <= 1.2 + 1e-9)
        assert.is_true(near(m.y0, B + 20 * (1 - grave.GROUND_CLEAR)))
      end
      for i, a in ipairs(strongest(run, run.mist, 0.8, CLOSE_CLEAR, 0.004)) do
        assert.is_true(a > 0.25, "puff " .. i .. " at most " .. a)
      end
      run:Release()
    end)

    it("draws every part at the panel's strength as it began", function()
      local run = grave:Begin(panelOn(nil, nil, 0.5), "Close")
      run:Raise(0.05)
      assert.is_true(near(alpha(run.cells[1].texture), 0.5 * smoothstep(0.02, 0.08, 0.05)))
      run:Raise(0.79)
      for _, b in ipairs(run.bones) do
        if b.texture:IsShown() then assert.is_true(alpha(b.texture) <= 0.5 + 1e-6) end
      end
      run:Release()
    end)

    it("stays inside the body grown by Margin, moving smoothly, every quad the right way round, on either side and at a "
      .. "scale", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, s in ipairs({ 1, 0.5 }) do
          local run = grave:Begin(panelOn(side, s), "Close")
          for at = 0, CLOSE_CLEAR, 0.005 do
            run:Raise(at)
            inside(run, 600 * s, 400 * s, 100 * s, side .. " " .. s .. " " .. at)
            above(run.bones, run:lineAt(at), side .. " bones " .. at)
          end
          smooth(run, 0, CLOSE_CLEAR, 0.0005, 3, side .. " " .. s)
          run:Release()
        end
      end
    end)

    it("draws the mirror image on a panel on the left of the screen, the body's art the right way round", function()
      for _, at in ipairs({ 0.05, 0.15, 0.3, 0.45, 0.6, 0.75, 0.9, 1.05, 1.3 }) do
        seeded()
        local right = grave:Begin(panelOn("RIGHT"), "Close")
        right:Raise(at)
        seeded()
        local left = grave:Begin(panelOn("LEFT"), "Close")
        left:Raise(at)
        assert.are.same(shapes(right), shapes(left, true, CX), tostring(at))
        right:Release()
        left:Release()
      end
      local left = grave:Begin(panelOn("LEFT"), "Close")
      left:Raise(0.05)
      for _, c in ipairs(left.cells) do
        local l, _, _, tp = box(c.texture)
        local _, u = cornerAt(c.texture, l, tp)
        assert.is_true(near(u, (l - L) / 200), u)
      end
      left:Release()
    end)

    it("tiles the slab and the rotting cells from where the panel's own fill starts (its FillRect: past a docked "
      .. "body's edge)", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local panel = panelOn(side)
          local fl, ft = side == "LEFT" and L - 37 or L - 3, T - 5
          panel.FillRect = function() return fl, ft, 400 + 40, 600 end
          local run = grave:Begin(panel, phase)
          local textures = {}
          if phase == "Open" then
            run:Unfold(0.7)
            table.insert(textures, run.slab)
          else
            run:Raise(0.05)
            for _, c in ipairs(run.cells) do table.insert(textures, c.texture) end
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

  describe("rotting, not breaking", function()
    local CELL = grave.CELL_SHARE * 0.5

    local function rot(change)
      local s = copy(GRAVE)
      change(s.Close.Rot)
      theme(s)
    end

    it("lays out a body with no width or height without end (review 4)", function()
      for _, change in ipairs({ function(Rt) Rt.Cols, Rt.Rows = 60, 90 end,
        function(Rt) Rt.Cols, Rt.Rows, Rt.Cell = nil, nil, 5 end }) do
        rot(change)
        for _, wh in ipairs({ { 600, 0 }, { 0, 400 }, { 0, 0 } }) do
          local steps = 0
          debug.sethook(function()
            steps = steps + 1
            if steps > 2000 then error("without end") end
          end, "", 100000)
          local ok, err = pcall(function()
            for _, phase in ipairs({ "Open", "Close" }) do
              local run = grave:Begin(panelOn(nil, nil, nil, wh[1], wh[2]), phase)
              assert.is_true(#run.cells <= grave.MAX_CELLS)
              for at = 0, 1.5, 0.05 do
                run:Draw(at)
                -- And draws nothing at NaN (a body with no height divided its sag by it, second review).
                for _, t in ipairs(run.taken) do
                  if t:IsShown() then
                    local x, y = middle(t)
                    assert.is_true(x == x and y == y, phase .. " NaN at " .. at)
                  end
                end
              end
              run:Release()
            end
          end)
          debug.sethook()
          assert.is_true(ok, tostring(err))
        end
      end
    end)

    it("cuts the body into cells about Cell across, the same on a full bag and a small one", function()
      rot(function(Rt) Rt.Cols, Rt.Rows, Rt.Cell = nil, nil, 100 end)
      for _, sc in ipairs({ 1, 0.5 }) do
        local run = grave:Begin(panelOn(nil, sc), "Close")
        assert.are.equal(24, #run.cells)
        run:Raise(0.05)
        local l, r, b, tp = box(run.cells[1].texture)
        assert.is_true(near(r - l, 100 * sc) and near(tp - b, 100 * sc))
        run:Release()
      end
      rot(function(Rt) Rt.Cols, Rt.Rows, Rt.Cell = nil, nil, 70 end)
      local run = grave:Begin(panelOn(nil, nil, nil, 1000, 458), "Close")
      assert.are.equal(7 * 14, #run.cells)
      run:Release()
    end)

    it("shows at most MAX_CELLS cells, larger ones when the grid would hold more, Cell or Cols and Rows", function()
      for _, change in ipairs({ function(Rt) Rt.Cols, Rt.Rows, Rt.Cell = nil, nil, 5 end,
        function(Rt) Rt.Cols, Rt.Rows = 60, 90 end }) do
        rot(change)
        local run = grave:Begin(panelOn(nil, nil, nil, 1000, 458), "Close")
        assert.is_true(#run.cells <= grave.MAX_CELLS and #run.cells >= grave.MAX_CELLS * 0.8, #run.cells)
        run:Raise(0.05)
        local l, r, b, tp = box(run.cells[1].texture)
        assert.is_true((r - l) / (tp - b) > 0.6 and (r - l) / (tp - b) < 1.6, (r - l) .. " x " .. (tp - b))
        run:Release()
      end
    end)

    it("sags each cell as it darkens, the top most, the bottom row not at all, never across the cell below", function()
      local run = grave:Begin(panelOn(), "Close")
      local topSag, n = 0, 0
      for _, c in ipairs(run.cells) do
        local share = (c.y0 - B) / 600
        assert.is_true(c.sag >= 0.7 * 30 * share - 1e-9 and c.sag <= 1.3 * 30 * share + 1e-9, c.sag)
        assert.is_true(c.sag < (c.y1 - c.y0) / 2)
        if c.row == 1 then topSag, n = topSag + c.sag, n + 1 end
        if c.row == 6 then assert.is_true(near(c.sag, 0)) end
        run:Raise(c.t0 - 1e-4)
        local _, y0 = middle(c.texture)
        run:Raise(c.t0 + CELL / 4)
        local _, y1 = middle(c.texture)
        run:Raise(c.t0 + CELL / 2)
        local _, y2 = middle(c.texture)
        assert.is_true(y1 <= y0 + 1e-9 and y1 >= y2 - 1e-9)
        assert.is_true(near(y0 - y2, c.sag, 1e-6), (y0 - y2) .. " " .. c.sag)
        assert.is_true(rigid(c.texture, 200, 200))
      end
      assert.is_true(topSag / n > 15)
      run:Release()
    end)

    it("breaks the lattice: neighbours rot apart, each falls in its own time, out its own way at its own speed",
      function()
      local run = grave:Begin(panelOn(), "Close")
      local apart, count, delays, left, right = 0, 0, {}, 0, 0
      local at = {}
      for _, c in ipairs(run.cells) do at[c.row * 100 + c.col] = c end
      for _, c in ipairs(run.cells) do
        local nb = at[c.row * 100 + c.col + 1]
        if nb then apart, count = apart + math.abs(nb.t0 - c.t0), count + 1 end
        delays[string.format("%.4f", (c.tf - c.t0) / CELL)] = true
        assert.is_true(math.abs(c.vx) >= 0.5 * 30 - 1e-9 and math.abs(c.vx) <= 1.5 * 30 + 1e-9, c.vx)
        if c.vx < 0 then left = left + 1 else right = right + 1 end
      end
      assert.is_true(apart / count > 0.03, apart / count)
      local n = 0
      for _ in pairs(delays) do n = n + 1 end
      assert.is_true(n > #run.cells / 2)
      assert.is_true(left > 3 and right > 3)
      run:Release()
    end)

    it("blots stains over the rotting cells as the rot reaches them, growing, darkening, sagging, gone as they crumble",
      function()
      local run = grave:Begin(panelOn(), "Close")
      assert.are.equal(8, #run.stains)
      for _, st in ipairs(run.stains) do
        local c = run.cells[st.cell]
        assert.is_true(st.x >= c.x0 - 1e-9 and st.x <= c.x1 + 1e-9 and st.y >= c.y0 - 1e-9 and st.y <= c.y1 + 1e-9)
        run:Raise(c.t0 - 1e-4)
        assert.is_false(st.texture:IsShown() and alpha(st.texture) > 0 and area(st.texture) >= 1)
        run:Raise(c.t0 + CELL / 2)
        assert.is_true(st.texture:IsShown())
        local l, r, b, tp = box(st.texture)
        assert.is_true(r - l <= st.size + 1e-6 and tp - b <= st.size + 1e-6)
        within(st.texture, L, R, B, T, "stain")
        local _, y = middle(st.texture)
        local lit = rgb(st.texture)[1]
        -- Carried down with its cell: unclipped, its middle where it lies less the cell's sag.
        if l > L + 1e-6 and r < R - 1e-6 and b > B + 1e-6 and tp < T - 1e-6 then
          assert.is_true(near(y, st.y - c.sag, 1e-6))
          assert.is_true(near(r - l, st.size))
        end
        run:Raise(c.tf - 1e-3)
        if st.texture:IsShown() then assert.is_true(rgb(st.texture)[1] < lit) end
        run:Raise(c.tf)
        assert.is_false(st.texture:IsShown() and alpha(st.texture) > 0)
      end
      for i, a in ipairs(strongest(run, run.stains, 0, 0.6, 0.002)) do
        assert.is_true(a > 0.4, "stain " .. i .. " at most " .. a)
      end
      run:Release()
    end)

    it("draws the stains over the cells and under the bones", function()
      local run = grave:Begin(panelOn(), "Close")
      local _, sc = run.cells[1].texture:GetDrawLayer()
      local _, ss = run.stains[1].texture:GetDrawLayer()
      local _, sb = run.bones[1].texture:GetDrawLayer()
      assert.is_true(sc < ss and ss < sb)
      run:Release()
    end)
  end)

  describe("the shipped numbers", function()
    it("stay inside a small bag and a full one grown by Margin, smoothly, both sides, both phases", function()
      local H = shipped()
      assert.are.same({}, grave:Check(H))
      local report = {}
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 } }) do
        local h, w, sc = size[1], size[2], size[3]
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, phase in ipairs({ "Open", "Close" }) do
            local run = grave:Begin({ side = side, BodyRect = function() return 1000, 900, h, w, sc end }, phase)
            local clear = grave:ClearTime(phase)
            local margin = H[phase].Margin * sc
            for at = 0, clear, 0.0025 do
              run:Draw(at)
              inside(run, h, w, margin, w .. " " .. side .. " " .. phase .. " " .. at)
              if phase == "Open" then
                above({ run.slab }, 900 - h + math.min(18 * sc, h / 2) * (1 - grave.GROUND_CLEAR), "slab " .. at)
              else
                above(run.bones, run:lineAt(at), "bones " .. at)
              end
            end
            local d, a = smooth(run, 0, clear, 0.0005, 3, w .. " " .. side .. " " .. phase)
            table.insert(report, string.format("%s %s %s: %.2f units, %.3f strength", w, side, phase, d, a))
            run:Release()
          end
        end
      end
      print("largest steps: " .. table.concat(report, "; "))
    end)

    it("show every clod, puff, wisp and bone, on a small bag and a full one, whatever the seed", function()
      shipped()
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 } }) do
        for seed = 1, 6 do
          for _, phase in ipairs({ "Open", "Close" }) do
            seeded(seed * 7919)
            local run = grave:Begin({ side = "RIGHT", BodyRect = function() return 1000, 900, size[1], size[2], size[3] end },
              phase)
            local lists = phase == "Open" and { soil = { run.soil, 1 }, mist = { run.mist, 0.55 }, wisps = { run.wisps, 0.8 } }
              or { dust = { run.dust, 0.7 }, mist = { run.mist, 0.5 }, bones = { run.bones, 1 } }
            for name, list in pairs(lists) do
              for i, a in ipairs(strongest(run, list[1], 0, grave:ClearTime(phase), 0.004)) do
                assert.is_true(a / list[2] > 0.5, string.format("%s %s %d seed %d at most %.3f", size[2], name, i, seed, a))
              end
            end
            run:Release()
          end
        end
      end
    end)

    it("throw no bone faster than BONE_SPEED, sideways included, on a small bag and a full one, whatever the seed "
      .. "(review 1)", function()
      shipped()
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        local worst = 0
        for seed = 1, 200 do
          seeded(seed * 7919)
          local run = grave:Begin({ side = "RIGHT", BodyRect = function() return 1000, 900, size[1], size[2], size[3] end },
            "Close")
          for _, b in ipairs(run.bones) do
            local fall = b.land - b.born
            local across = fall > 0 and math.abs(b.xr - b.x0) / fall or 0
            local speed = math.sqrt((b.g * fall) ^ 2 + across ^ 2)
            -- The picker alone finds a slow enough cell at the shipped numbers (the pull is for odd data).
            assert.is_nil(b.pulled, string.format("%s seed %d: a bone pulled", size[2], seed))
            if across > 0 then
              assert.is_true(speed <= grave.BONE_SPEED * size[3] + 1e-6,
                string.format("%s seed %d: %.0f down, %.0f across", size[2], seed, b.g * fall, across))
            end
            worst = math.max(worst, speed)
          end
          run:Release()
        end
        assert.is_true(worst <= grave.BONE_SPEED * size[3] + 1e-6, worst)
      end
    end)

    it("pulls a bone's spot toward where it falls from when no cell is slow enough (second review)", function()
      shipped()
      local saved = grave.BONE_SPEED
      grave.BONE_SPEED = 300
      local pulled = 0
      local ok, err = pcall(function()
        for seed = 1, 40 do
          seeded(seed * 7919)
          local run = grave:Begin({ side = "RIGHT", BodyRect = function() return 1000, 900, 1000, 458, 1 end }, "Close")
          for _, b in ipairs(run.bones) do
            local fall = b.land - b.born
            local across = fall > 0 and math.abs(b.xr - b.x0) / fall or 0
            assert.is_true(across == 0 or math.sqrt((b.g * fall) ^ 2 + across ^ 2) <= 300 + 1e-6, "seed " .. seed)
            if b.pulled then pulled = pulled + 1 end
          end
          run:Release()
        end
      end)
      grave.BONE_SPEED = saved
      assert.is_true(ok, tostring(err))
      assert.is_true(pulled > 0, "none pulled")
    end)

    it("rests crumbling cells on the rising earth, never under its line, whatever the seed (review 2)", function()
      shipped()
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 } }) do
        for seed = 1, 12 do
          seeded(seed * 31)
          local run = grave:Begin({ side = "RIGHT", BodyRect = function() return 1000, 900, size[1], size[2], size[3] end },
            "Close")
          local S1 = SHIPPED.Close.Sink.Time[1]
          for at = S1 - 0.02, S1 + 0.2, 0.0025 do
            run:Raise(at)
            above(run.cells, run:lineAt(at), size[2] .. " seed " .. seed .. " at " .. at)
          end
          run:Release()
        end
      end
    end)

    it("throw no bone down faster than BONE_SPEED on a full bag, whatever the seed", function()
      shipped()
      local most = 0
      for seed = 1, 100 do
        seeded(seed * 104729)
        local run = grave:Begin({ side = "RIGHT", BodyRect = function() return 1000, 900, 1000, 458, 1 end }, "Close")
        for _, b in ipairs(run.bones) do
          most = math.max(most, b.g * (b.land - b.born))
          assert.is_true(b.rest <= SHIPPED.Close.Sink.Time[1] + 1e-9)
        end
        run:Release()
      end
      assert.is_true(most <= grave.BONE_SPEED + 1e-6, most)
    end)

    it("take odd numbers Check takes without error, smoothly, inside the body grown by Margin", function()
      local cases = {
        function(s) s.Open.Soil, s.Open.Mist, s.Close.Dust, s.Close.Crumble = nil, nil, nil, nil end,
        function(s)
          s.Open.Soil.Count, s.Open.Mist.Count, s.Open.Wisps.Count = 0, 0, 0
          s.Close.Bones.Count, s.Close.Dust.Count, s.Close.Mist.Count = 0, 0, 0
          s.Open.Rise.Lurch, s.Close.Bones.Bounce = 0, 0
        end,
        function(s)
          s.Open.Margin, s.Close.Margin = 0, 0
          s.Open.Rise.Wobble, s.Close.Crumble.Fall = 0, 0
          s.Open.Rise.Tilt = 45
        end,
        function(s)
          s.Open.Ground, s.Close.Sink.Ground = nil, nil
          s.Close.Rot.Tint = nil
          s.Close.Rot.Cols, s.Close.Rot.Rows = 1, 1
        end,
        function(s)
          s.Open.Ground.Height, s.Close.Sink.Ground.Height = 900, 900
          s.Open.Mist.Size, s.Close.Mist.Size, s.Close.Dust.Size = { 600, 900 }, { 600, 900 }, { 600, 900 }
          s.Close.Bones.Size, s.Open.Soil.Size, s.Open.Wisps.Size = { 600, 900 }, { 600, 900 }, { 600, 900 }
          s.Close.Rot.Cols, s.Close.Rot.Rows = 12, 12
        end,
        function(s)
          s.Open.Rise.Lurch, s.Open.Rise.Time = 7, { 0, 0.66 }
          s.Close.Bones.Gravity, s.Close.Bones.Spin = 50, -2000
          s.Close.Crumble.Gravity, s.Close.Crumble.Spin = -300, 2000
          s.Open.Soil.Gravity = -500
        end,
        function(s)
          -- A short sink, the earth's windows floored at MIN_SPAN. (Shorter still, under about 0.05, a bone sinks
          -- more than a unit a frame and a sliver of it is cut away at once: no check on the pile's height can know.)
          s.Close.Sink.Time = { 0.7, 0.8 }
          s.Close.Rot.Spread = { 0.08, 0.6 }
        end,
        function(s)
          -- The rot's grid by its cells' size, sagging and stained (the stain's art a stand-in until UndeadRot is named).
          local Rt = s.Close.Rot
          Rt.Cols, Rt.Rows, Rt.Cell, Rt.Sag = nil, nil, 56, 40
          Rt.Stain = { Texture = Rt.Texture, Color = "White", Alpha = 0.85, Count = 18, Size = { 50, 110 } }
        end,
      }
      for n, change in ipairs(cases) do
        local s = copy(SHIPPED)
        change(s)
        assert.are.same({}, grave:Check(s), n)
        shippedTheme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 30, 20, 1 } }) do
          local h, w, sc = size[1], size[2], size[3]
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            for _, phase in ipairs({ "Open", "Close" }) do
              local run = grave:Begin({ side = side, BodyRect = function() return 1000, 900, h, w, sc end }, phase)
              local margin = (s[phase].Margin or 0) * sc
              for at = 0, grave:ClearTime(phase), 0.01 do
                run:Draw(at)
                inside(run, h, w, margin, n .. " " .. w .. " " .. side .. " " .. phase .. " " .. at)
              end
              -- A tiny body (20 x 30) only for containment (a NaN corner is outside); smoothness on the small bag.
              if w > 100 then
                smooth(run, 0, grave:ClearTime(phase), 0.0005, 3, n .. " " .. side .. " " .. phase)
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
      local run = grave:Begin(panelOn(), "Close")
      run:Linger(0.32)
      assert.is_true(grave.living[run] == true)
      for _ = 1, 160 do step(0.01) end
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)

    it("lingers an open's mist after its Reveal, then lets it go", function()
      local run = grave:Begin(panelOn(), "Open")
      run:Linger()
      assert.is_true(near(run.elapsed, 0.86))
      assert.is_true(grave.living[run] == true)
      for _ = 1, 80 do step(0.01) end
      assert.is_true(run.released)
    end)

    it("gives every texture back to the pool on Release, once", function()
      local run = grave:Begin(panelOn(), "Close")
      local n = #run.taken
      local before = #grave.pool
      run:Raise(0.6)
      run:Release()
      assert.are.equal(before + n, #grave.pool)
      run:Release()
      assert.are.equal(before + n, #grave.pool)
    end)

    it("gives back what it took when its Begin fails part way", function()
      local s = copy(GRAVE)
      s.Close.Dust.Colors = { "NoSuchColor" }
      theme(s)
      local function out()
        local pooled, n = {}, 0
        for _, t in ipairs(grave.pool) do pooled[t] = true end
        for _, r in ipairs({ grave:Layer():GetRegions() }) do
          if not pooled[r] then n = n + 1 end
        end
        return n
      end
      local before = out()
      assert.is_false(pcall(grave.Begin, grave, panelOn(), "Close"))
      assert.are.equal(before, out())
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = grave:Begin(panel, "Close")
      run:Linger(0.32)
      local other = grave:Begin(panelOn(), "Close")
      other:Linger(0.32)
      grave:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(grave.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      grave.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = grave:Begin(panelOn(), "Close")
      local good = grave:Begin(panelOn(), "Close")
      bad:Linger(0.32)
      good:Linger(0.32)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(grave.living[good] == true)
      grave.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = grave:Begin(panelOn(), "Close")
      run:Linger(0.32)
      grave:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)
end)
