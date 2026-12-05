-- expose_spec.lua -- ns.Expose (themes/next/Expose.lua): a Next theme's panel opening as Mission Control spreading
-- the windows and zooming back into the desktop (Panel.Expose, open only; the MacOS - Dark theme): a dark veil fades up
-- over the room, ghost windows fade in spread in a loose grid round the body's place and drift outward, the bag's window
-- rises out of a dark blur (small and low, the blurred body lattice in its chrome) growing and gliding up to its exact
-- place while cross-fading to the sharp body lattice, the ghosts recede, the shadow blooms, the lights fade in, an
-- accent glow breathes once round it as it lands, the veil lifts, the panel shows under it and the window fades.
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Expose.lua"))("BetterBags-Themes", ns)
local expose = ns.Expose

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

-- The shipped numbers: the MacOS - Dark theme's own Panel.Expose (themes/next/MacOSDark.lua), with its palette, art
-- and fill.
local ART = "ART\\"
local DARK
assert(loadfile(THEMES .. "themes/next/MacOSDark.lua"))("BetterBags-Themes",
  { NEXT_TEXTURES = ART, FONTS = "FONTS\\", RegisterNextTheme = function(t) DARK = t end })
local SHIPPED = DARK.Panel.Expose
local PALETTE, TEXTURES = DARK.Palette, DARK.Textures
local FILL = DARK.Panel.Fill

-- The test numbers: the shipped ones with the body's art tiled every 200 (not 256), so a test of where the art lies
-- sees the tile.
local TEST = copy(SHIPPED)
TEST.Open.Window.Tile = 200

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

local function ramp(a, b, x)
  return clamp((x - a) / (b - a), 0, 1)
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

local function bounds(t)
  local l, r, b, tp = math.huge, -math.huge, math.huge, -math.huge
  for _, p in ipairs(corners(t)) do
    l, r, b, tp = math.min(l, p[1]), math.max(r, p[1]), math.min(b, p[2]), math.max(tp, p[2])
  end
  return l, r, b, tp
end

local function alpha(t)
  local g = t._gradient
  if g ~= nil then
    return math.max(g.min.a, g.max.a)
  end
  return (select(4, t:GetVertexColor()))
end

local function luma(r, g, b)
  return (r + g + b) / 3
end

local function across(t)
  local g, a, l = t._gradient, {}, {}
  for i = 0, 10 do
    if g ~= nil then
      a[i + 1] = g.min.a + (g.max.a - g.min.a) * i / 10
      l[i + 1] = luma(g.min.r, g.min.g, g.min.b) + (luma(g.max.r, g.max.g, g.max.b) - luma(g.min.r, g.min.g, g.min.b))
        * i / 10
    else
      local r, gg, b, aa = t:GetVertexColor()
      a[i + 1], l[i + 1] = aa, luma(r, gg, b)
    end
  end
  return a, l
end

local function slots(t)
  local g = t._gradient
  if g == nil then
    local r, gg, b, a = t:GetVertexColor()
    local l = luma(r, gg, b)
    return { a, a, a, a }, { l, l, l, l }
  end
  local la, lb = luma(g.min.r, g.min.g, g.min.b), luma(g.max.r, g.max.g, g.max.b)
  if g.orientation == "HORIZONTAL" then
    return { g.min.a, g.min.a, g.max.a, g.max.a }, { la, la, lb, lb }
  end
  return { g.max.a, g.min.a, g.max.a, g.min.a }, { lb, la, lb, la }
end

local function area(t)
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

local function weights(t, x, y)
  local c = corners(t)
  for _, tri in ipairs({ { 1, 2, 3 }, { 4, 3, 2 } }) do
    local A, B, C = c[tri[1]], c[tri[2]], c[tri[3]]
    local d = (B[2] - C[2]) * (A[1] - C[1]) + (C[1] - B[1]) * (A[2] - C[2])
    if math.abs(d) > 1e-9 then
      local l1 = ((B[2] - C[2]) * (x - C[1]) + (C[1] - B[1]) * (y - C[2])) / d
      local l2 = ((C[2] - A[2]) * (x - C[1]) + (A[1] - C[1]) * (y - C[2])) / d
      local l3 = 1 - l1 - l2
      if l1 >= -1e-9 and l2 >= -1e-9 and l3 >= -1e-9 then
        return tri, { l1, l2, l3 }
      end
    end
  end
  return nil
end

-- A drawn quad's strength, light and texture coordinates at a point of the screen (nil outside or hidden).
local function sample(t, x, y)
  if not t:IsShown() then return nil end
  local tri, w = weights(t, x, y)
  if tri == nil then return nil end
  local sa, sl = slots(t)
  local uv = { t:GetTexCoord() }
  local a, l, u, v = 0, 0, 0, 0
  for k = 1, 3 do
    local s = tri[k]
    a, l = a + w[k] * sa[s], l + w[k] * sl[s]
    u, v = u + w[k] * uv[2 * s - 1], v + w[k] * uv[2 * s]
  end
  return a, l, u, v
end

-- The strength at a point of the first shown texture in a list that covers it (0 where none does).
local function strengthAt(list, x, y)
  for _, t in ipairs(list) do
    local a = sample(t, x, y)
    if a ~= nil then return a end
  end
  return 0
end

-- Each shown corner of a quad with its texture coordinates.
local function points(t)
  local c, uv = corners(t), { t:GetTexCoord() }
  for k = 1, 4 do c[k].u, c[k].v = uv[2 * k - 1], uv[2 * k] end
  return c
end

local function textures(list, field)
  local out = {}
  for _, p in ipairs(list or {}) do table.insert(out, p[field or "texture"]) end
  return out
end

describe("ns.Expose", function()
  local savedRandom

  local function theme(spec, palette)
    UseNextTheme({ Palette = palette or PALETTE, Textures = TEXTURES, Panel = { Fill = FILL, Expose = spec } })
  end

  local function shipped()
    theme(copy(SHIPPED))
    return copy(SHIPPED)
  end

  local function panelOn(side, scale, small)
    local s = scale or 1
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, 600 * s, 400 * s, s end,
      IsSmall = function() return small == true end }
  end

  local function bodyOn(side, h, w, sc, small, left, top)
    return { side = side or "RIGHT", BodyRect = function() return left or 1000, top or 900, h, w, sc or 1 end,
      IsSmall = function() return small == true end }
  end

  local function driver()
    return expose:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded(start)
    local seed = start or 11
    expose.Random = function()
      seed = (seed * 16807) % 2147483647
      return seed / 2147483647
    end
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
        string.format("%s %s at %.3f, %.3f (room %.1f %.1f %.1f %.1f)", what, tostring(t:GetTexture()), p[1], p[2], l, r,
        b, tp))
    end
  end

  -- The room on the screen (mirrored on a panel on the left).
  local function room(run)
    local l, r = run.xl, run.xr
    if run.mirrored then l, r = 2 * run.axis - run.xr, 2 * run.axis - run.xl end
    return l, r, run.yb, run.yt
  end

  -- Every shown quad inside the room (the body grown by margin, on the screen), finite, the right way round.
  local function inside(run, what)
    local l, r, b, tp = room(run)
    for _, t in ipairs(run.taken) do
      if t:IsShown() then
        assert.is_true(finiteQuad(t), what .. " " .. tostring(t:GetTexture()) .. " not finite")
        within(t, l, r, b, tp, what)
        assert.is_true(bothRound(t), what .. " " .. tostring(t:GetTexture()) .. " turned over")
      end
    end
  end

  -- Every corner of every shown quad within TRAVEL_SPEED (scaled) between draws dt apart, followed by its texture
  -- coordinates to whichever slot it is drawn in.
  local function corneredSpeed(run, from, to, dt, scale, what)
    local most = expose.TRAVEL_SPEED * scale * dt + 1e-6
    local was = {}
    for when = from, to, dt do
      run:Draw(when)
      for _, t in ipairs(run.taken) do
        if t:IsShown() then
          local c = points(t)
          local w = was[t]
          if w then
            for k = 1, 4 do
              -- (the corner it was, by its art: the nearest of those with the same art, else the same slot)
              local d
              for m = 1, 4 do
                if near(w[m].u, c[k].u, 1e-9) and near(w[m].v, c[k].v, 1e-9) then
                  local e = math.sqrt((c[k][1] - w[m][1]) ^ 2 + (c[k][2] - w[m][2]) ^ 2)
                  d = d and math.min(d, e) or e
                end
              end
              d = d or math.sqrt((c[k][1] - w[k][1]) ^ 2 + (c[k][2] - w[k][2]) ^ 2)
              assert.is_true(d <= most, string.format("%s %s at %.4f: a corner went %.0f a second", what,
                tostring(t:GetTexture()), when, d / dt))
            end
          end
          was[t] = area(t) > 1e-6 and c or nil
        else
          was[t] = nil
        end
      end
    end
  end

  -- The window's strength as the data gives it: faded in over In from its start, out over Away.
  local function strengthOf(O, t)
    if t < O.Window.Time[1] then return 0 end
    return math.min(ramp(O.Window.Time[1], O.Window.Time[1] + (O.Window.In or 0.16), t),
      1 - ramp(O.Away[1], O.Away[2], t))
  end

  before_each(function()
    savedRandom = expose.Random
    seeded()
    expose:Init()
    theme(copy(TEST))
  end)

  after_each(function()
    expose:Init()
    expose.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Expose.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Expose)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive, after those loaded before it (Genie's close first)", function()
      local with = { PanelEngines = { "genie" } }
      assert(loadfile(THEMES .. "themes/next/Expose.lua"))("BetterBags-Themes", with)
      assert.are.same({ "genie", with.Expose }, with.PanelEngines)
    end)

    it("keeps the family's contract", function()
      assert.are.equal(0.95, expose.BUDGET)
      assert.are.equal(0.03, expose.MIN_SPAN)
      assert.are.equal(0.12, expose.FADE_TIME)
      assert.are.equal(0.15, expose.PANEL_FADE)
      assert.are.equal(5000, expose.TRAVEL_SPEED)
      for _, name in ipairs({ "Init", "Random", "Spec", "Opens", "Closes", "OpenLock", "OpenTime", "CloseTime",
        "ClearTime", "Layer", "Begin", "ReleasePanel", "Step", "Check" }) do
        assert.are.equal("function", type(expose[name]), name)
      end
      local run = expose:Begin(panelOn(), "Open")
      for _, name in ipairs({ "Draw", "Unfold", "Raise", "Linger", "Release" }) do
        assert.are.equal("function", type(run[name]), name)
      end
      assert.are.equal("table", type(run.taken))
      run:Release()
    end)

    it("opens only: Begin refuses a close", function()
      assert.is_false(pcall(expose.Begin, expose, panelOn(), "Close"))
    end)
  end)

  describe("Check", function()
    it("names no part Frame, which BetterBags' theme check reads as its own frame spec", function()
      local function walk(t, path)
        for k, v in pairs(t) do
          assert.are_not.equal("Frame", k, "at " .. path)
          if type(v) == "table" then walk(v, path .. "." .. tostring(k)) end
        end
      end
      walk(SHIPPED, "Panel.Expose")
      assert.is_nil(expose.OPEN_KEYS.Frame)
      for name, keys in pairs(expose.PART_KEYS) do
        assert.is_nil(keys.Frame, name)
      end
      local s = copy(TEST)
      s.Open.Frame = s.Open.Chrome
      assert.is_true(has(expose:Check(s, DARK), "Panel.Expose.Open.Frame: no such part"))
    end)

    it("finds nothing wrong with the test numbers, or the shipped ones", function()
      assert.are.same({}, expose:Check(copy(TEST), DARK))
      assert.are.same({}, expose:Check(copy(SHIPPED), DARK))
    end)

    it("passes BetterBags' own theme check as shipped", function()
      shipped()
      local sonataNext = LibStub("AceAddon-3.0"):GetAddon("BetterBags"):GetModule("SonataNext")
      for _, p in ipairs(sonataNext:Check("Spec")) do
        assert.is_nil(p:find("Expose", 1, true), p)
      end
    end)

    it("names a key no part has, a part that is no table, and a Close (it only opens)", function()
      local s = copy(TEST)
      s.Open.Veil.Colour = "Black"
      s.Open.Window.Spin = 3
      s.Open.Focus = 4
      s.Open.Chrome.Full.Left = { Out = 0, Width = 4 }
      s.Close = { Hide = 0.3 }
      local problems = expose:Check(s, DARK)
      assert.is_true(has(problems, "Panel.Expose.Open.Veil.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Expose.Open.Window.Spin: no such part"))
      assert.is_true(has(problems, "Panel.Expose.Open.Focus: a table"))
      assert.is_true(has(problems, "Panel.Expose.Open.Chrome.Full.Left: no such part"))
      assert.is_true(has(problems, "Panel.Expose.Close: no such part"))
      assert.are.same({ "Panel.Expose: a table" }, expose:Check(4))
    end)

    it("needs a Reveal inside the bank's second, at least PANEL_FADE long, Away long and after Reveal", function()
      local s = copy(TEST)
      s.Open.Reveal = { 0.8, 1.0 }
      s.Open.Away = { 1.0, 1.05 }
      local problems = expose:Check(s, DARK)
      assert.is_true(has(problems, "Panel.Expose.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Expose.Open.Away: at least 0.12 long"))
      s = copy(TEST)
      s.Open.Away = { 0.8, 1.0 }
      assert.is_true(has(expose:Check(s, DARK), "Panel.Expose.Open.Away: from no earlier than Reveal's end"))
      s = copy(TEST)
      s.Open.Reveal = { 0.75, 0.85 }
      assert.is_true(has(expose:Check(s, DARK), "Panel.Expose.Open.Reveal: at least 0.15 long"))
      s = copy(TEST)
      s.Open.Away, s.Open.Reveal = nil, nil
      problems = expose:Check(s, DARK)
      assert.is_true(has(problems, "Panel.Expose.Open.Reveal: two numbers"))
      assert.is_true(has(problems, "Panel.Expose.Open.Away: two numbers"))
    end)

    -- (the review: a shadow blooming ahead of a window still fading in drew a dark ring round a window not yet seen)
    it("blooms the shadow only round a window already whole: from the window's fade-in end, not its start", function()
      local s = copy(TEST)
      s.Open.Window.In = 0.4
      s.Open.Shadow.Time = { 0.14, 0.3 }
      assert.is_true(has(expose:Check(s, DARK), "Panel.Expose.Open.Shadow.Time: from the window's fade-in end"))
      s = copy(TEST)
      s.Open.Shadow.Time = { s.Open.Window.Time[1] + s.Open.Window.In, 0.6 }
      assert.are.same({}, expose:Check(s, DARK))
    end)

    -- (the review: a translucent window showed the world through it, and its two layers summed brighter as they crossed)
    it("needs the window opaque: Window and Focus at full Alpha, their colours opaque", function()
      local s = copy(TEST)
      s.Open.Window.Alpha = 0.5
      s.Open.Focus.Alpha = 0.9
      local problems = expose:Check(s, DARK)
      assert.is_true(has(problems, "Panel.Expose.Open.Window.Alpha: 1"))
      assert.is_true(has(problems, "Panel.Expose.Open.Focus.Alpha: 1"))
      s = copy(TEST)
      s.Open.Window.Color = "Inner"
      s.Open.Focus.Color = { 1, 1, 1, 0.5 }
      problems = expose:Check(s, DARK)
      assert.is_true(has(problems, "Panel.Expose.Open.Window.Color: an opaque colour"))
      assert.is_true(has(problems, "Panel.Expose.Open.Focus.Color: an opaque colour"))
      s = copy(TEST)
      s.Open.Window.Alpha, s.Open.Focus.Alpha, s.Open.Focus.Color = 1, 1, { 0.2, 0.2, 0.2 }
      assert.are.same({}, expose:Check(s, DARK))
    end)

    it("orders the window: landed by Reveal's start, in focus only once it is opaque and sharp by Reveal's start",
      function()
      local s = copy(TEST)
      s.Open.Window.Time = { 0.14, 0.75 }
      s.Open.Focus.Time = { 0.2, 0.74 }
      local problems = expose:Check(s, DARK)
      assert.is_true(has(problems, "Panel.Expose.Open.Window.Time: landed by Reveal's start"))
      assert.is_true(has(problems, "Panel.Expose.Open.Focus.Time: from the window's fade-in end"))
      assert.is_true(has(problems, "Panel.Expose.Open.Focus.Time: sharp by Reveal's start"))
    end)

    it("lights nothing over the world before the window is there: the lights, the glow and the shadow after it",
      function()
      local s = copy(TEST)
      s.Open.Lights.Time = { 0.2, 0.9 }
      s.Open.Glow.Time = { 0.2, 0.6 }
      s.Open.Shadow.Time = { 0.1, 0.75 }
      local problems = expose:Check(s, DARK)
      assert.is_true(has(problems, "Panel.Expose.Open.Lights.Time: from the window's fade-in end"))
      assert.is_true(has(problems, "Panel.Expose.Open.Lights.Time: in by Away's start"))
      assert.is_true(has(problems, "Panel.Expose.Open.Glow.Time: from the window's fade-in end"))
      assert.is_true(has(problems, "Panel.Expose.Open.Shadow.Time: from the window's fade-in end"))
      assert.is_true(has(problems, "Panel.Expose.Open.Shadow.Time: bloomed by Reveal's start"))
    end)

    it("orders the veil and the ghosts: the veil lifted by Away's start, the ghosts gone by Reveal's start", function()
      local s = copy(TEST)
      s.Open.Veil.Lift = { 0.15, 0.95 }
      s.Open.Ghosts.Out = { 0.2, 0.8 }
      local problems = expose:Check(s, DARK)
      assert.is_true(has(problems, "Panel.Expose.Open.Veil.Lift: from the veil's rise end"))
      assert.is_true(has(problems, "Panel.Expose.Open.Veil.Lift: lifted by Away's start"))
      assert.is_true(has(problems, "Panel.Expose.Open.Ghosts.Out: from their fade-in's end"))
      assert.is_true(has(problems, "Panel.Expose.Open.Ghosts.Out: gone by Reveal's start"))
    end)

    it("holds every eased growth and soft fade to PANEL_FADE, every fade to FADE_TIME, the breath to BREATH_LEAST",
      function()
      local s = copy(TEST)
      s.Open.Window.Time = { 0.14, 0.25 }
      s.Open.Window.In = 0.05
      s.Open.Focus.Time = { 0.32, 0.4 }
      s.Open.Veil.Time = { 0, 0.1 }
      s.Open.Veil.Lift = { 0.62, 0.7 }
      s.Open.Ghosts.Time = { 0.02, 0.2 }
      s.Open.Ghosts.Out = { 0.4, 0.5 }
      s.Open.Shadow.Time = { 0.3, 0.4 }
      s.Open.Lights.Time = { 0.46, 0.6 }
      s.Open.Glow.Time = { 0.56, 0.8 }
      local problems = expose:Check(s, DARK)
      for _, want in ipairs({ "Open.Window.Time: at least 0.15", "Open.Window.In: at least 0.12",
        "Open.Focus.Time: at least 0.15", "Open.Veil.Time: at least 0.15", "Open.Veil.Lift: at least 0.15",
        "Open.Ghosts.Time: at least 0.214", "Open.Ghosts.Out: at least 0.15", "Open.Shadow.Time: at least 0.15",
        "Open.Lights.Time: at least 0.2", "Open.Glow.Time: at least 0.32" }) do
        assert.is_true(has(problems, "Panel.Expose." .. want), want)
      end
    end)

    it("needs what a run needs of each part, and the part each part belongs to", function()
      local s = copy(TEST)
      s.Open.Veil.Texture, s.Open.Veil.Lift = nil, nil
      s.Open.Ghosts.Count, s.Open.Ghosts.Size = nil, nil
      s.Open.Window.Time = nil
      s.Open.Focus.Texture = nil
      s.Open.Lights.Textures = nil
      s.Open.Glow.Time = nil
      s.Open.Shadow.Texture = nil
      local problems = expose:Check(s, DARK)
      for _, want in ipairs({ "Open.Veil.Texture: a texture", "Open.Veil.Lift: two numbers",
        "Open.Ghosts.Count: a whole number", "Open.Ghosts.Size: more than nothing", "Open.Window.Time: two numbers",
        "Open.Focus.Texture: a texture", "Open.Lights.Textures: a list", "Open.Glow.Time: two numbers",
        "Open.Shadow.Texture: a texture" }) do
        assert.is_true(has(problems, "Panel.Expose." .. want), want)
      end
      s = copy(TEST)
      s.Open.Window = nil
      problems = expose:Check(s, DARK)
      for _, want in ipairs({ "Open.Focus: needs Window", "Open.Chrome: needs Window", "Open.Shadow: needs Window",
        "Open.Lights: needs Window", "Open.Glow: needs Window" }) do
        assert.is_true(has(problems, "Panel.Expose." .. want), want)
      end
      s = copy(TEST)
      s.Open.Focus = nil
      assert.is_true(has(expose:Check(s, DARK), "Panel.Expose.Open.Window: needs Focus"))
      assert.are.same({}, expose:Check({ Open = { Reveal = { 0.2, 0.5 } } }, DARK))
      assert.are.same({}, expose:Check({}, DARK))
    end)

    it("refuses what the runtime cannot run: counts, shares, slices, blend modes, sizes", function()
      local s = copy(TEST)
      s.Open.Ghosts.Count = 9
      s.Open.Window.From = 0.2
      s.Open.Window.Drop = -5
      s.Open.Ghosts.Slice = { 200, 100, 28, 12 }
      s.Open.Chrome.Slice = { 12, 12, 200, 100 }
      s.Open.Shadow.Edge = 130
      s.Open.Glow.BlendMode = "GLOW"
      s.Open.Veil.Soft = 0
      s.Open.Veil.Crop = 0.5
      s.Open.Chrome.Full.Top = { Out = 1, Width = -3 }
      s.Open.Lights.Textures = { "MacOSDarkClose", "MacOSDarkYellow" }
      s.Open.Shadow.Sizes = "Tiny"
      local problems = expose:Check(s, DARK)
      for _, want in ipairs({ "Open.Ghosts.Count: a whole number from 0 to 4", "Open.Window.From: a share from 0.5",
        "Open.Window.Drop: no less than nothing", "Open.Ghosts.Slice", "Open.Chrome.Slice", "Open.Shadow.Edge: less than half",
        "Open.Glow.BlendMode: a blend mode", "Open.Veil.Soft: more than nothing", "Open.Veil.Crop: a share from 0 to below 0.5", "Open.Chrome.Full.Top.Width",
        "Open.Lights.Textures", "Open.Shadow.Sizes: Full or Small" }) do
        assert.is_true(has(problems, "Panel.Expose." .. want), want)
      end
    end)

    it("names a colour or texture its theme does not have, the lights' art too", function()
      local s = copy(TEST)
      s.Open.Veil.Texture = "NoSuchArt"
      s.Open.Glow.Color = "NoSuchColour"
      s.Open.Lights.Textures = { "MacOSDarkClose", "NoLight", "MacOSDarkGreen" }
      local problems = expose:Check(s, DARK)
      assert.is_true(has(problems, "Panel.Expose.Open.Veil.Texture: no texture named NoSuchArt"))
      assert.is_true(has(problems, "Panel.Expose.Open.Glow.Color: no color named NoSuchColour"))
      assert.is_true(has(problems, "Panel.Expose.Open.Lights.Textures: no texture named NoLight"))
    end)

    it("names a colour or texture as BetterBags resolves it: the theme's own, else what it inherits from Default",
      function()
      local raw = { Palette = {}, Textures = {} }
      local only = { Open = { Reveal = { 0.64, 0.8 }, Away = { 0.8, 1.0 },
        Veil = { Texture = "Glow", Color = "White", Time = { 0, 0.3 }, Lift = { 0.4, 0.6 } } } }
      local problems = expose:Check(only, raw)
      assert.is_false(has(problems, "Open.Veil.Color"))
      assert.is_false(has(problems, "Open.Veil.Texture"))
      only.Open.Veil.Color = "NoSuchColour"
      assert.is_true(has(expose:Check(only, raw), "Panel.Expose.Open.Veil.Color: no color named NoSuchColour"))
    end)

    it("needs numbers that are finite", function()
      local s = copy(TEST)
      s.Open.Window.Drop = math.huge
      s.Open.Glow.Spread = 0 / 0
      s.Open.Veil.Lift = { 0.62, math.huge }
      s.Open.Chrome.Full.Top.Out = -math.huge
      s.Open.Lights.X = 0 / 0
      local problems = expose:Check(s, DARK)
      for _, path in ipairs({ "Open.Window.Drop", "Open.Glow.Spread", "Open.Veil.Lift", "Open.Chrome.Full.Top.Out",
        "Open.Lights.X" }) do
        assert.is_true(has(problems, "Panel.Expose." .. path), path)
      end
    end)

    it("takes fewer textures than the cost ceiling for any data Check takes, by construction: the open under 100",
      function()
      assert.is_true(expose.OPEN_MOST < 100, expose.OPEN_MOST)
      local s = copy(SHIPPED)
      s.Open.Ghosts.Count = expose.MAX_GHOSTS
      s.Open.Window.Cell = 5
      assert.are.same({}, expose:Check(s, DARK))
      theme(s)
      for _, size in ipairs({ { 800, 900, 0.75 }, { 1000, 458, 1 }, { 210, 151.2, 0.7 }, { 1400, 2000, 1 },
        { 1000, 30, 1 }, { 30, 1000, 1 }, { 600, 400, 1 } }) do
        for _, small in ipairs({ false, true }) do
          local run = expose:Begin(bodyOn("RIGHT", size[1] * size[3], size[2] * size[3], size[3], small), "Open")
          assert.is_true(#run.taken <= expose.OPEN_MOST, string.format("%s x %s takes %d", size[2], size[1],
            #run.taken))
          assert.is_true(#run.window.cells <= expose.MAX_WINDOW, #run.window.cells)
          run:Release()
        end
      end
    end)

    it("lists in its key tables every key the shipped numbers give", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      each(SHIPPED, expose.KEYS, "Expose")
      each(SHIPPED.Open, expose.OPEN_KEYS, "Open")
      for name, part in pairs(SHIPPED.Open) do
        if type(part) == "table" and part[1] == nil then
          each(part, expose.PART_KEYS["Open." .. name], "Open." .. name)
        end
      end
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(expose:Spec())
      assert.is_false(expose:Opens())
      assert.is_false(expose:Closes())
    end)

    it("opens and never closes (Genie closes MacOS - Dark): the panel shown at its Reveal's end", function()
      assert.is_true(expose:Opens())
      assert.is_false(expose:Closes())
      local s = copy(TEST)
      s.Close = { Hide = 0.3 }
      theme(s)
      assert.is_false(expose:Closes())
      theme({ Close = { Hide = 0.3 } })
      assert.is_false(expose:Opens())
      theme(copy(TEST))
      assert.are.equal(TEST.Open.Reveal[2], expose:OpenTime())
      assert.are.equal(TEST.Open.Reveal[2], expose:OpenLock())
    end)

    it("knows when its last part has gone, for a body given or the largest the screen holds: no run lingers past it",
      function()
      for seed = 1, 3 do
        for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 }, { 600, 400, 1 }, { 30, 20, 1 }, { 0, 0, 1 },
          { 4000, 3000, 1 } }) do
          shipped()
          seeded(seed * 31)
          local panel = bodyOn("RIGHT", size[1], size[2], size[3])
          local run = expose:Begin(panel, "Open")
          local bound = expose:ClearTime("Open", panel)
          assert.is_true(run.clear <= bound + 1e-9)
          assert.is_true(run.clear <= expose:ClearTime("Open") + 1e-9)
          run:Draw(run.clear)
          for _, t in ipairs(run.taken) do
            assert.is_false(t:IsShown() and alpha(t) > 1e-6, tostring(t:GetTexture()))
          end
          run:Release()
        end
      end
      local s = copy(TEST)
      s.Open = { Reveal = { 0.2, 0.5 } }
      theme(s)
      assert.is_true(near(expose:ClearTime("Open"), 0.5))
      assert.are.equal(0, expose:ClearTime("Close"))
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels and Genie's, taking no mouse", function()
      local layer = expose:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(67, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      local run = expose:Begin(panelOn(), "Open")
      assert.is_true(#run.taken > 0)
      for _, t in ipairs(run.taken) do
        assert.are.equal(expose:Layer(), t:GetParent())
        assert.is_false(t:IsShown())
      end
      run:Release()
    end)

    it("shows the panel over its Reveal, none before", function()
      local run = expose:Begin(panelOn(), "Open")
      local R = TEST.Open.Reveal
      assert.are.equal(0, run:Draw(0))
      assert.are.equal(0, run:Draw(R[1]))
      assert.is_true(near(run:Draw((R[1] + R[2]) / 2), 0.5))
      assert.are.equal(1, run:Draw(R[2]))
      assert.are.equal(1, run:Unfold(R[2]))
      run:Release()
    end)
  end)

  describe("the veil", function()
    it("fades up over the whole room, dimming the desktop, and lifts by Away's start", function()
      for _, small in ipairs({ false, true }) do
        local run = expose:Begin(panelOn("RIGHT", 1, small), "Open")
        local V = TEST.Open.Veil
        local list = textures(run.veil.pieces)
        local cx, cy = (run.xl + run.xr) / 2, (run.yb + run.yt) / 2
        run:Draw(V.Time[1])
        assert.is_true(strengthAt(list, cx, cy) <= 1e-9)
        run:Draw(V.Time[2])
        assert.is_true(near(strengthAt(list, cx, cy), V.Alpha, 1e-6))
        run:Draw((V.Time[2] + V.Lift[1]) / 2)
        assert.is_true(near(strengthAt(list, cx, cy), V.Alpha, 1e-6))
        for _, p in ipairs(run.veil.pieces) do
          assert.are.equal(TEXTURES[V.Texture], p.texture:GetTexture())
          assert.are.equal("BLEND", p.texture:GetBlendMode())
        end
        -- (it covers the room and nothing past it)
        local l, r, b, tp = math.huge, -math.huge, math.huge, -math.huge
        for _, p in ipairs(run.veil.pieces) do
          if p.texture:IsShown() then
            local pl, pr, pb, pt = bounds(p.texture)
            l, r, b, tp = math.min(l, pl), math.max(r, pr), math.min(b, pb), math.max(tp, pt)
          end
        end
        assert.is_true(near(l, run.xl) and near(r, run.xr) and near(b, run.yb) and near(tp, run.yt))
        run:Draw(V.Lift[2])
        for _, t in ipairs(list) do assert.is_false(t:IsShown() and alpha(t) > 0) end
        run:Release()
      end
    end)

    it("is soft at every edge and corner of the room, never cut there: nothing at the edge, full Soft in", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = expose:Begin(panelOn(side, 1, true), "Open")
        local V = TEST.Open.Veil
        run:Draw(V.Time[2])
        local list = textures(run.veil.pieces)
        local l, r, b, tp = room(run)
        local f = V.Soft
        local function at(x, y) return strengthAt(list, x, y) / V.Alpha end
        -- Along every edge, and in at every corner.
        for k = 0, 20 do
          local x, y = l + (r - l) * k / 20, b + (tp - b) * k / 20
          for _, pt in ipairs({ { x, b + 0.01 }, { x, tp - 0.01 }, { l + 0.01, y }, { r - 0.01, y } }) do
            assert.is_true(at(pt[1], pt[2]) <= 0.01 / f + 1e-6, side .. " cut at the room's edge")
          end
        end
        for _, c in ipairs({ { l, b, 1, 1 }, { l, tp, 1, -1 }, { r, b, -1, 1 }, { r, tp, -1, -1 } }) do
          assert.is_true(at(c[1] + c[3] * 1, c[2] + c[4] * 2) <= 1 / f + 1e-6, side .. " a corner")
          -- Never more than the nearer edge allows, rounding the corner (a fan of chords of a quarter circle Soft round
          -- the corner of its middle), whole Soft in from both.
          for _, d in ipairs({ { 30, 10 }, { 10, 30 }, { 20, 20 }, { 35, 39 } }) do
            local a = at(c[1] + c[3] * d[1], c[2] + c[4] * d[2])
            local round = 1 - math.sqrt((f - d[1]) ^ 2 + (f - d[2]) ^ 2) / f
            assert.is_true(a <= math.min(d[1], d[2]) / f + 1e-6, side .. " in from a corner")
            assert.is_true(a <= round + 1e-6 and a >= round - 0.06, side .. " round the corner " .. a .. " " .. round)
          end
          assert.is_true(near(at(c[1] + c[3] * f, c[2] + c[4] * f), 1, 1e-6), side)
        end
        assert.is_true(near(at(l + f / 2, (b + tp) / 2), 0.5, 1e-6))
        run:Release()
      end
    end)

    it("draws the veil's art over the room as it lies on the screen, never flipped (no light on it to mirror)",
      function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = expose:Begin(panelOn(side, 1, true), "Open")
        run:Draw(TEST.Open.Veil.Time[2])
        local l, r, b, tp = room(run)
        for _, p in ipairs(run.veil.pieces) do
          local t = p.texture
          local px, py = middle(t)
          local _, _, u, v = sample(t, px, py)
          if u ~= nil then
            local c = TEST.Open.Veil.Crop or 0
            assert.is_true(near(u, c + (1 - 2 * c) * (px - l) / (r - l), 1e-6)
              and near(v, c + (1 - 2 * c) * (tp - py) / (tp - b), 1e-6), side)
          end
        end
        run:Release()
      end
    end)

    it("steps evenly at every fixed point of the screen at 60 and 30 a second: a large soft surface", function()
      shipped()
      local V = SHIPPED.Open.Veil
      for _, small in ipairs({ false, true }) do
        for _, fps in ipairs({ 60, 30 }) do
          for offset = 0, 0.9, 0.3 do
            local run = expose:Begin(panelOn("RIGHT", small and 0.7 or 1, small), "Open")
            local list = textures(run.veil.pieces)
            local pts = {}
            for i = 0, 8 do
              for j = 0, 8 do
                table.insert(pts, { run.xl + (run.xr - run.xl) * i / 8, run.yb + (run.yt - run.yb) * j / 8 })
              end
            end
            local was = {}
            for when = offset / fps, run.clear, 1 / fps do
              run:Draw(when)
              for n, p in ipairs(pts) do
                local a = strengthAt(list, p[1], p[2]) / V.Alpha
                assert.is_true(a <= 1 + 1e-6)
                if was[n] then
                  assert.is_true(math.abs(a - was[n]) <= 0.35 + 1e-9, string.format("%d fps at %.3f: %.3f to %.3f",
                    fps, when, was[n], a))
                end
                was[n] = a
              end
            end
            run:Release()
          end
        end
      end
    end)
  end)

  describe("the ghosts", function()
    it("fade in one after another spread in a loose grid round the body's place, each a small window of its own",
      function()
      for _, small in ipairs({ false, true }) do
        local run = expose:Begin(panelOn("RIGHT", 1, small), "Open")
        local G = TEST.Open.Ghosts
        assert.are.equal(G.Count, #run.ghosts)
        run:Draw(G.Time[1] + 0.06)
        local a1 = alpha(run.ghosts[1].pieces[5].texture)
        local a4 = run.ghosts[4].pieces[5].texture:IsShown() and alpha(run.ghosts[4].pieces[5].texture) or 0
        assert.is_true(a1 > a4, "one after another")
        run:Draw(G.Time[2])
        local cx, cy = L + 200, T - 300
        local seen = {}
        for k, g in ipairs(run.ghosts) do
          local l, r, b, tp = run:ghostRect(k, G.Time[2])
          local mx, my = (l + r) / 2, (b + tp) / 2
          -- Each in its own quarter round the body's middle: top left, top right, bottom right, bottom left.
          local qx, qy = mx > cx and 1 or -1, my > cy and 1 or -1
          seen[qx .. "," .. qy] = true
          for _, p in ipairs(g.pieces) do
            assert.are.equal(TEXTURES[G.Texture], p.texture:GetTexture())
            assert.is_true(near(alpha(p.texture), G.Alpha, 1e-9))
          end
        end
        local n = 0
        for _ in pairs(seen) do n = n + 1 end
        assert.are.equal(4, n, "a ghost in each quarter")
        run:Release()
      end
    end)

    it("draws each ghost from its art's nine slices, its bands Band units a pixel of the art", function()
      local run = expose:Begin(panelOn("RIGHT", 1, true), "Open")
      local G = TEST.Open.Ghosts
      run:Draw(G.Time[2])
      local l, r, b, tp = run:ghostRect(1, G.Time[2])
      local covered = 0
      for _, p in ipairs(run.ghosts[1].pieces) do
        local t = p.texture
        covered = covered + area(t)
        local px, py = middle(t)
        local _, _, u, v = sample(t, px, py)
        local S, cv = G.Slice, G.Canvas
        if px < l + S[1] * G.Band then assert.is_true(u <= S[1] / cv + 1e-9) end
        if px > r - S[2] * G.Band then assert.is_true(u >= 1 - S[2] / cv - 1e-9) end
        if py > tp - S[3] * G.Band then assert.is_true(v <= S[3] / cv + 1e-9) end
        if py < b + S[4] * G.Band then assert.is_true(v >= 1 - S[4] / cv - 1e-9) end
        if px > l + S[1] * G.Band and px < r - S[2] * G.Band then
          assert.is_true(u > S[1] / cv - 1e-9 and u < 1 - S[2] / cv + 1e-9)
        end
      end
      assert.is_true(near(covered, (r - l) * (tp - b), 1e-3))
      run:Release()
    end)

    it("drift outward as they show and recede outward as they fade, gone by Reveal's start: none over the body then",
      function()
      for _, small in ipairs({ false, true }) do
        local run = expose:Begin(panelOn("RIGHT", 1, small), "Open")
        local G = TEST.Open.Ghosts
        local cx, cy = L + 200, T - 300
        local was = {}
        for when = G.Time[1], G.Out[2], 0.01 do
          run:Draw(when)
          for k = 1, #run.ghosts do
            local l, r, b, tp = run:ghostRect(k, when)
            local d = math.sqrt(((l + r) / 2 - cx) ^ 2 + ((b + tp) / 2 - cy) ^ 2)
            if was[k] then assert.is_true(d >= was[k] - 1e-9, "outward only") end
            was[k] = d
          end
        end
        local l0, r0 = run:ghostRect(1, G.Time[1])
        local l1, r1 = run:ghostRect(1, G.Out[2])
        assert.is_true(math.abs((l1 + r1) / 2 - (l0 + r0) / 2) > 5, "it drifts")
        for when = TEST.Open.Reveal[1], run.clear, 0.01 do
          run:Draw(when)
          for _, g in ipairs(run.ghosts) do
            for _, p in ipairs(g.pieces) do assert.is_false(p.texture:IsShown() and alpha(p.texture) > 0) end
          end
        end
        run:Release()
      end
    end)

    it("are clearly seen on a small bag: most of each outside the window as it rises", function()
      shipped()
      local G = SHIPPED.Open.Ghosts
      for _, at in ipairs({ { 600, 600 }, { 0, 1200 }, { 1920 - 151.2, 210 } }) do
        local run = expose:Begin(bodyOn("RIGHT", 210, 151.2, 0.7, true, at[1], at[2]), "Open")
        local when = G.Time[2]
        run:Draw(when)
        local wl, wr, wb, wt = run:windowRect(when)
        for k = 1, #run.ghosts do
          local l, r, b, tp = run:ghostRect(k, when)
          local ox = math.max(0, math.min(r, wr) - math.max(l, wl))
          local oy = math.max(0, math.min(tp, wt) - math.max(b, wb))
          local whole = (r - l) * (tp - b)
          assert.is_true(whole > 60 * 40, "big enough to see " .. whole)
          -- (against a screen corner the room leaves less: still a quarter of it seen)
          local most = at[1] == 600 and 0.6 or 0.75
          assert.is_true(ox * oy <= most * whole, string.format("ghost %d at %.0f, %.0f hidden %.2f", k, at[1], at[2],
            ox * oy / whole))
        end
        run:Release()
      end
    end)

    it("sit under the window and over the veil", function()
      local run = expose:Begin(panelOn(), "Open")
      local function order(t)
        local layer, sub = t:GetDrawLayer()
        local rank = { BACKGROUND = 0, BORDER = 1, ARTWORK = 2, OVERLAY = 3 }
        return rank[layer] * 100 + sub
      end
      local ghost = order(run.ghosts[1].pieces[1].texture)
      assert.is_true(ghost > order(run.veil.pieces[1].texture))
      assert.is_true(ghost < order(run.window.cells[1].blur))
      assert.is_true(order(run.window.cells[1].blur) < order(run.window.cells[1].sharp))
      assert.is_true(order(run.window.cells[1].sharp) < order(run.frame.pieces[1].texture))
      run:Release()
    end)
  end)

  describe("the window rising out of the blur", function()
    it("starts small and low in the middle of the spread, grows and glides up to its exact place, eased, with no "
      .. "overshoot", function()
      local run = expose:Begin(panelOn(), "Open")
      local W = TEST.Open.Window
      local k0, dy0 = run:poseAt(W.Time[1])
      assert.is_true(near(k0, W.From, 1e-9), "from " .. k0)
      assert.is_true(near(dy0, -W.Drop, 1e-9), "low by Drop " .. dy0)
      local wk, wdy = k0, dy0
      local sk, sdy = 0, 0
      for when = W.Time[1], W.Time[2] + 0.2, 0.002 do
        local k, dy = run:poseAt(when)
        assert.is_true(k <= 1 + 1e-12 and dy <= 1e-12, "no overshoot")
        assert.is_true(k >= wk - 1e-12 and dy >= wdy - 1e-12, "never back")
        -- (eased out: it slows as it lands)
        if when > W.Time[1] + 0.05 then
          assert.is_true(k - wk <= sk + 1e-12 and dy - wdy <= sdy + 1e-9, "slowing")
        end
        sk, sdy = k - wk, dy - wdy
        wk, wdy = k, dy
      end
      local k1, dy1 = run:poseAt(W.Time[2])
      assert.are.equal(1, k1)
      assert.are.equal(0, dy1)
      -- Halfway it has gone more than half its way.
      local km = run:poseAt((W.Time[1] + W.Time[2]) / 2)
      assert.is_true((km - W.From) / (1 - W.From) > 0.6)
      run:Release()
    end)

    it("draws the blurred body lattice in its chrome, faint at first, scaled about the body's middle and low", function()
      local run = expose:Begin(panelOn(), "Open")
      local W = TEST.Open.Window
      local when = W.Time[1] + 0.06
      run:Draw(when)
      local k, dy = run:poseAt(when)
      local l, r, b, tp = math.huge, -math.huge, math.huge, -math.huge
      for _, c in ipairs(run.window.cells) do
        assert.are.equal(TEXTURES[W.Texture], c.blur:GetTexture())
        assert.are.equal(TEXTURES[TEST.Open.Focus.Texture], c.sharp:GetTexture())
        assert.is_true(near(alpha(c.blur), 0.06 / W.In, 1e-6))
        assert.is_false(c.sharp:IsShown() and alpha(c.sharp) > 0)
        local cl, cr, cb, ct = bounds(c.blur)
        l, r, b, tp = math.min(l, cl), math.max(r, cr), math.min(b, cb), math.max(tp, ct)
      end
      local cx, cy = L + 200, T - 300
      assert.is_true(near(l, cx - 200 * k, 1e-6) and near(r, cx + 200 * k, 1e-6))
      assert.is_true(near(tp, cy + 300 * k + dy, 1e-6) and near(b, cy - 300 * k + dy, 1e-6))
      for _, p in ipairs(run.frame.pieces) do
        if p.texture:IsShown() then assert.is_true(near(alpha(p.texture), 0.06 / W.In, 1e-6)) end
      end
      run:Release()
    end)

    it("tiles both lattices as the body's art at Tile from the body's screen left on both sides, as Genie's, one lattice",
      function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = expose:Begin(panelOn(side), "Open")
        run:Draw(TEST.Open.Reveal[1])
        assert.is_true(#run.window.cells <= expose.MAX_WINDOW)
        for _, c in ipairs(run.window.cells) do
          local a, b = points(c.blur), points(c.sharp)
          for k = 1, 4 do
            assert.is_true(near(a[k].u, (a[k][1] - L) / 200, 1e-6) and near(a[k].v, (T - a[k][2]) / 200, 1e-6), side)
            assert.is_true(near(a[k][1], b[k][1], 1e-9) and near(a[k][2], b[k][2], 1e-9), "the same corners")
            assert.is_true(near(a[k].u, b[k].u, 1e-9) and near(a[k].v, b[k].v, 1e-9))
          end
          assert.are.same({ "REPEAT", "REPEAT" }, { c.sharp._wrapH, c.sharp._wrapV })
          assert.are.same({ "REPEAT", "REPEAT" }, { c.blur._wrapH, c.blur._wrapV })
        end
        run:Release()
      end
    end)

    it("cross-fades from blurred to sharp so the world never shows through nor the window doubles: its cover always "
      .. "the window's own strength", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = expose:Begin(panelOn(side), "Open")
        local O = TEST.Open
        local blur, sharp = textures(run.window.cells, "blur"), textures(run.window.cells, "sharp")
        local cx, cy = L + 200, T - 300
        local pts = { { cx, cy }, { cx - 60, cy + 50 }, { cx + 70, cy - 90 } }
        for when = 0, run.clear, 0.005 do
          run:Draw(when)
          local want = strengthOf(O, when)
          for _, p in ipairs(pts) do
            local b, s = strengthAt(blur, p[1], p[2]), strengthAt(sharp, p[1], p[2])
            local cover = s + (1 - s) * b
            assert.is_true(near(cover, want, 1e-6), string.format("%s at %.3f: cover %.4f for %.4f (blur %.3f, sharp "
              .. "%.3f)", side, when, cover, want, b, s))
            -- A sharp layer part way in lies only over a whole blurred one: one layer at a time over the world.
            -- (as it fades over Away, the sharp alone, the blurred long gone)
            assert.is_true(s <= 1e-9 or s >= 1 - 1e-9 or b >= 1 - 1e-9 or (b <= 1e-9 and when >= O.Away[1] - 1e-9),
              "a part-sharp window over the world")
          end
        end
        run:Release()
      end
    end)

    it("is sharp, landed and still by Reveal's start, exactly the panel at rest: no jump at Reveal", function()
      for _, small in ipairs({ false, true }) do
        local run = expose:Begin(panelOn("RIGHT", 1, small), "Open")
        local R = TEST.Open.Reveal
        for _, when in ipairs({ R[1], (R[1] + R[2]) / 2, R[2] }) do
          run:Draw(when)
          for _, c in ipairs(run.window.cells) do
            assert.is_true(near(alpha(c.sharp), 1, 1e-9))
            local v = c.v
            local p = corners(c.sharp)
            local want = { { v[1].x, v[1].y }, { v[2].x, v[2].y }, { v[3].x, v[3].y }, { v[4].x, v[4].y } }
            for k = 1, 4 do
              local found = false
              for m = 1, 4 do
                if near(p[m][1], want[k][1], 1e-9) and near(p[m][2], want[k][2], 1e-9) then found = true end
              end
              assert.is_true(found, "exactly at rest")
            end
          end
        end
        run:Release()
      end
    end)

    it("grows less far where TRAVEL_SPEED, SIZE_STEP or the room would not let it, never later", function()
      local s = copy(TEST)
      s.Open.Window.Time = { 0.14, 0.3 }
      s.Open.Window.From = 0.5
      s.Open.Window.Drop = 400
      theme(s)
      local run = expose:Begin(bodyOn("RIGHT", 2000, 900, 1, false, 500, 2100), "Open")
      local k0, dy0 = run:poseAt(0.14)
      assert.is_true(k0 > 0.5 and dy0 > -400, "less far")
      assert.are.equal(1, (run:poseAt(0.3)))
      corneredSpeed(run, 0.14, 0.3, 0.0005, 1, "capped")
      run:Release()
      -- On a full bag the drop fits in the room the scale frees: nothing cut at the screen's bottom, however far Drop
      -- asks, and all of it taken where it fits.
      for _, drop in ipairs({ SHIPPED.Open.Window.Drop, 400 }) do
        s = copy(SHIPPED)
        s.Open.Window.Drop = drop
        theme(s)
        run = expose:Begin(bodyOn("RIGHT", 1200, 458, 1, false, 1920 - 458, 1200), "Open")
        for when = s.Open.Window.Time[1], s.Open.Window.Time[2], 0.01 do
          local _, _, wb = run:windowRect(when)
          assert.is_true(wb >= -1e-9, "above the screen's bottom " .. wb)
        end
        -- (400 asks more than fits: it starts with its foot on the screen's bottom)
        local _, _, w0 = run:windowRect(s.Open.Window.Time[1])
        if drop == 400 then assert.is_true(near(w0, 0, 1e-6), w0) end
        run:Release()
      end
    end)

    it("draws the frame from window.png's nine slices exactly where the rest chrome lies, full and small", function()
      local F = TEST.Open.Chrome
      for _, small in ipairs({ false, true }) do
        local run = expose:Begin(panelOn("RIGHT", 1, small), "Open")
        run:Draw(TEST.Open.Reveal[1])
        local B = small and F.Small or F.Full
        local fl = L - (B.Inner and B.Inner.Out or 0)
        local fr = L + 400 + (B.Outer and B.Outer.Out or 0)
        local ft = T + (B.Top and B.Top.Out or 0)
        local fb = T - 600 - (B.Bottom and B.Bottom.Out or 0)
        local bl, br = B.Inner and B.Inner.Width or 0, B.Outer and B.Outer.Width or 0
        local bt, bb = B.Top and B.Top.Width or 0, B.Bottom and B.Bottom.Width or 0
        local covered = 0
        for _, p in ipairs(run.frame.pieces) do
          if p.texture:IsShown() then
            covered = covered + area(p.texture)
            within(p.texture, fl, fr, fb, ft, "frame")
            assert.is_true(near(alpha(p.texture), 1, 1e-9))
            local px, py = middle(p.texture)
            local _, _, u, v = sample(p.texture, px, py)
            if px < fl + bl then assert.is_true(u <= 12 / 256 + 1e-9) end
            if px > fr - br then assert.is_true(u >= 1 - 12 / 256 - 1e-9) end
            if py > ft - bt then assert.is_true(v <= 28 / 256 + 1e-9) end
            if py < fb + bb then assert.is_true(v >= 1 - 12 / 256 - 1e-9) end
          end
        end
        local want = (fr - fl) * (ft - fb) - (fr - fl - bl - br) * (ft - fb - bt - bb)
        assert.is_true(near(covered, want, 1e-3), covered .. " for " .. want)
        run:Release()
      end
    end)

    it("draws the whole frame round the rising window where the screen cuts it at rest: a small bag in a screen "
      .. "corner", function()
      shipped()
      local W = SHIPPED.Open.Window
      for _, at in ipairs({ { 0, 210 }, { 1920 - 151.2, 1200 } }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          local run = expose:Begin(bodyOn(side, 210, 151.2, 0.7, true, at[1], at[2]), "Open")
          local when = W.Time[1] + (W.In or 0.16)
          run:Draw(when)
          local R = run.frameRect
          local k, dy = run:poseAt(when)
          local l, tp = run:pose(R.l, R.t, k, dy)
          local r, b = run:pose(R.r, R.b, k, dy)
          if run.mirrored then l, r = 2 * run.axis - r, 2 * run.axis - l end
          local fl, fr, fb, ft = math.huge, -math.huge, math.huge, -math.huge
          for _, p in ipairs(run.frame.pieces) do
            if p.texture:IsShown() then
              local pl, pr, pb, pt = bounds(p.texture)
              fl, fr, fb, ft = math.min(fl, pl), math.max(fr, pr), math.min(fb, pb), math.max(ft, pt)
            end
          end
          local what = side .. " at " .. at[1]
          assert.is_true(near(fl, math.max(l, 0), 1e-6) and near(fr, math.min(r, 1920), 1e-6), what .. " across")
          assert.is_true(near(fb, math.max(b, 0), 1e-6) and near(ft, math.min(tp, 1200), 1e-6), what .. " down")
          run:Release()
        end
      end
    end)

    it("flips the frame's art on a panel on the left as the rest ornaments are, unless the frame says Mirror false",
      function()
      for _, mirror in ipairs({ true, false }) do
        local s = copy(TEST)
        if not mirror then s.Open.Chrome.Mirror = false end
        theme(s)
        local run = expose:Begin(panelOn("LEFT", 1, true), "Open")
        run:Draw(s.Open.Reveal[1])
        local found
        for _, p in ipairs(run.frame.pieces) do
          local px, py = middle(p.texture)
          if px > L + 400 - 12 and py < T - 100 and py > T - 500 then
            found = select(3, sample(p.texture, px, py))
          end
        end
        assert.is_not_nil(found)
        if mirror then
          assert.is_true(found <= 12 / 256 + 1e-9, "flipped " .. found)
        else
          assert.is_true(found >= 1 - 12 / 256 - 1e-9, "unflipped " .. found)
        end
        run:Release()
      end
    end)

    it("fades the window, its frame and its lights over Away, the panel's own in their place", function()
      local run = expose:Begin(panelOn("RIGHT", 1, true), "Open")
      local A = TEST.Open.Away
      run:Draw((A[1] + A[2]) / 2)
      for _, list in ipairs({ textures(run.window.cells, "sharp"), textures(run.frame.pieces),
        textures(run.lights) }) do
        for _, t in ipairs(list) do
          if t:IsShown() then assert.is_true(near(alpha(t), 0.5, 1e-6), tostring(t:GetTexture())) end
        end
      end
      run:Draw(A[2])
      for _, list in ipairs({ textures(run.window.cells, "sharp"), textures(run.window.cells, "blur"),
        textures(run.frame.pieces), textures(run.lights) }) do
        for _, t in ipairs(list) do assert.is_false(t:IsShown() and alpha(t) > 0) end
      end
      run:Release()
    end)
  end)

  describe("the shadow, the lights and the glow", function()
    it("blooms the soft shadow round the window: Spread round it from the art's window edge, riding the window, "
      .. "faded in by time, handed over to the panel's own over Reveal; never mirrored", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = expose:Begin(panelOn(side, 1, true), "Open")
        local Sd = TEST.Open.Shadow
        run:Draw(TEST.Open.Reveal[1])
        local E = run.extent
        local el, er = E.l, E.r
        if side == "LEFT" then el, er = 2 * run.axis - E.r, 2 * run.axis - E.l end
        local l, r, b, tp = math.huge, -math.huge, math.huge, -math.huge
        local covered = 0
        for _, p in ipairs(run.shadow.pieces) do
          assert.is_true(p.texture:IsShown())
          local pl, pr, pb, pt = bounds(p.texture)
          l, r, b, tp = math.min(l, pl), math.max(r, pr), math.min(b, pb), math.max(tp, pt)
          covered = covered + area(p.texture)
          assert.is_true(near(alpha(p.texture), 1, 1e-9))
          local px, py = middle(p.texture)
          local _, _, u, v = sample(p.texture, px, py)
          if px < el then assert.is_true(u <= 48 / 256 + 1e-9, side .. " the left slice on the left " .. u) end
          if px > er then assert.is_true(u >= 1 - 48 / 256 - 1e-9, side .. " the right slice on the right " .. u) end
          if py < E.b then assert.is_true(v >= 1 - 48 / 256 - 1e-9) end
        end
        assert.is_true(near(l, el - 24, 1e-6) and near(r, er + 24, 1e-6) and near(tp, E.t + 24, 1e-6)
          and near(b, E.b - 24, 1e-6), side)
        local W, H = E.r - E.l, E.t - E.b
        assert.is_true(near(covered, (W + 48) * (H + 48) - W * H, 1e-3))
        -- Riding the window as it rises; faded in by time.
        local when = (Sd.Time[1] + Sd.Time[2]) / 2
        run:Draw(when)
        local k, dy = run:poseAt(when)
        local st = -math.huge
        for _, p in ipairs(run.shadow.pieces) do st = math.max(st, select(4, bounds(p.texture))) end
        assert.is_true(near(st, (T - 300) + k * (E.t + 24 - (T - 300)) + dy, 1e-6))
        assert.is_true(near(alpha(run.shadow.pieces[1].texture), 0.5, 1e-6))
        local R = TEST.Open.Reveal
        local panel = run:Draw((R[1] + R[2]) / 2)
        assert.is_true(near(alpha(run.shadow.pieces[1].texture), 1 - panel, 1e-9))
        run:Draw(R[2])
        for _, p in ipairs(run.shadow.pieces) do assert.is_false(p.texture:IsShown() and alpha(p.texture) > 0) end
        run:Release()
      end
    end)

    it("draws its shadow at its Sizes only, as the rest's: none on a full bag with Sizes Small, both without", function()
      local full = expose:Begin(panelOn(), "Open")
      assert.is_nil(full.shadow)
      full:Release()
      local small = expose:Begin(panelOn("RIGHT", 1, true), "Open")
      assert.is_true(#small.shadow.pieces > 0)
      small:Release()
      local s = copy(TEST)
      s.Open.Shadow.Sizes = nil
      theme(s)
      local run = expose:Begin(panelOn(), "Open")
      assert.is_true(#run.shadow.pieces > 0)
      run:Release()
    end)

    it("fades the three traffic lights in one after another from the inner side, landing on their place in the title "
      .. "bar, each its own art, red nearest the inner side on both sides", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = expose:Begin(panelOn(side), "Open")
        local Li = TEST.Open.Lights
        assert.are.equal(3, #run.lights)
        run:Draw((Li.Time[1] + Li.Time[2]) / 2 - 0.05)
        local function seen(t) return t:IsShown() and alpha(t) or 0 end
        local a1, a2, a3 = seen(run.lights[1].texture), seen(run.lights[2].texture), seen(run.lights[3].texture)
        assert.is_true(a1 > a2 and a2 >= a3, side .. " one after another")
        run:Draw(Li.Time[2])
        for n, light in ipairs(run.lights) do
          local cx = L + Li.X + (n - 1) * Li.Step
          if side == "LEFT" then cx = 2 * run.axis - cx end
          local x, y = middle(light.texture)
          assert.is_true(near(x, cx, 1e-6) and near(y, T - Li.Y, 1e-6), side .. " light " .. n)
          local l, r = bounds(light.texture)
          assert.is_true(near(r - l, Li.Size, 1e-6))
          assert.are.equal(TEXTURES[Li.Textures[n]], light.texture:GetTexture())
          assert.is_true(near(alpha(light.texture), 1, 1e-9))
        end
        run:Release()
      end
    end)

    it("breathes a soft accent glow once round the window's edge as it lands, outside the window but its rim, added",
      function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = expose:Begin(panelOn(side, 1, true), "Open")
        local Gl = TEST.Open.Glow
        local list = textures(run.glow.pieces)
        for _, t in ipairs(list) do
          assert.are.equal("ADD", t:GetBlendMode())
          assert.are.equal(TEXTURES[Gl.Texture], t:GetTexture())
        end
        local E = run.extent
        local el = side == "LEFT" and 2 * run.axis - E.r or E.l
        local ex = el - Gl.Spread / 2
        local ey = (E.t + E.b) / 2
        local peak, peakAt = 0, nil
        for when = 0, run.clear, 0.005 do
          run:Draw(when)
          local a = strengthAt(list, ex, ey)
          if when <= Gl.Time[1] + 1e-9 or when >= Gl.Time[2] - 1e-9 then
            assert.is_true(a <= 1e-9, "nothing outside its time " .. when)
          end
          if a > peak then peak, peakAt = a, when end
          -- Never over the window's middle (only its rim).
          local mid = side == "LEFT" and 2 * run.axis - (E.l + E.r) / 2 or (E.l + E.r) / 2
          assert.is_true(strengthAt(list, mid, ey) <= 1e-9)
          assert.is_true(strengthAt(list, el + Gl.Inside + 1, ey) <= 1e-9, "inside only Inside in")
        end
        assert.is_true(near(peakAt, (Gl.Time[1] + Gl.Time[2]) / 2, 0.006), "once, at its middle")
        assert.is_true(peak > 0.5 * Gl.Alpha and peak <= Gl.Alpha + 1e-9)
        run:Release()
      end
    end)

    -- (the review: the glow is soft only to its own edge; where Margin ends the room closer than its Spread, it ends
    -- there with its art's edge, never cut part way through its falloff)
    it("keeps the glow inside the room where Margin ends it, its art's edge at the room's edge", function()
      local s = copy(TEST)
      s.Open.Margin = 10
      theme(s)
      local Gl = s.Open.Glow
      local run = expose:Begin(panelOn(), "Open")
      run:Draw((Gl.Time[1] + Gl.Time[2]) / 2)
      local list = textures(run.glow.pieces)
      local cx, cy = L + 200, T - 300
      local function art(x, y)
        for _, t in ipairs(list) do
          local a, _, u, v = sample(t, x, y)
          if a ~= nil then return u, v end
        end
      end
      -- Each side's outermost line: inside the room, its art's edge there. The bottom, top and outer sides have the
      -- whole Margin (10, under the Spread); the inner side's chrome band (12 out) leaves it none.
      local l, r, b, tp = math.huge, -math.huge, math.huge, -math.huge
      for _, t in ipairs(list) do
        if t:IsShown() then
          local pl, pr, pb, pt = bounds(t)
          l, r, b, tp = math.min(l, pl), math.max(r, pr), math.min(b, pb), math.max(tp, pt)
        end
      end
      assert.is_true(l >= run.xl - 1e-6 and r <= run.xr + 1e-6 and b >= run.yb - 1e-6 and tp <= run.yt + 1e-6)
      assert.is_true(near(b, run.yb, 1e-6) and near(tp, run.yt, 1e-6) and near(r, run.xr, 1e-6), "the whole Margin")
      local _, vb = art(cx, b + 1e-3)
      local _, vt = art(cx, tp - 1e-3)
      local ur = art(r - 1e-3, cy)
      local ul = art(l + 1e-3, cy)
      assert.is_true(vb >= 1 - 1e-3, "bottom " .. vb)
      assert.is_true(vt <= 1e-3, "top " .. vt)
      assert.is_true(ur >= 1 - 1e-3, "outer " .. ur)
      assert.is_true(ul <= 1e-3, "inner " .. ul)
      run:Release()
    end)

    -- (the second review: each side's own: a bag flush with one screen edge keeps its whole glow there, cut by the
    -- screen, and on its other side, where Margin under the Spread ends the room, ends with its art's edge)
    it("clamps the glow side by side: the screen side whole and cut by the screen, the Margin side its art's edge",
      function()
      local s = copy(TEST)
      s.Open.Margin = 30
      theme(s)
      local Gl = s.Open.Glow
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local left = side == "RIGHT" and 1920 - 400 or 0
        local run = expose:Begin(bodyOn(side, 600, 400, 1, true, left, 900), "Open")
        run:Draw((Gl.Time[1] + Gl.Time[2]) / 2)
        local list = textures(run.glow.pieces)
        local function u(x, y)
          for _, t in ipairs(list) do
            local a, _, uu = sample(t, x, y)
            if a ~= nil then return uu end
          end
        end
        local l, r = math.huge, -math.huge
        for _, t in ipairs(list) do
          if t:IsShown() then
            local pl, pr = bounds(t)
            l, r = math.min(l, pl), math.max(r, pr)
          end
        end
        local rl, rr = room(run)
        local cy = 900 - 300
        if side == "RIGHT" then
          -- The screen's right edge: reached, its art part way through its falloff (cut by the screen).
          assert.is_true(near(r, 1920, 1e-6), side .. " to the screen " .. r)
          local ue = u(1920 - 1e-3, cy)
          assert.is_true(ue > 0.52 and ue < 0.9, side .. " cut by the screen " .. ue)
          -- Margin's side: the room's edge, the art's edge.
          assert.is_true(near(l, rl, 1e-6), side .. " to the room " .. l)
          assert.is_true(u(l + 1e-3, cy) <= 1e-3, side .. " its art's edge")
        else
          assert.is_true(near(l, 0, 1e-6), side .. " to the screen " .. l)
          local ue = u(1e-3, cy)
          assert.is_true(ue > 0.1 and ue < 0.48, side .. " cut by the screen " .. ue)
          assert.is_true(near(r, rr, 1e-6), side .. " to the room " .. r)
          assert.is_true(u(r - 1e-3, cy) >= 1 - 1e-3, side .. " its art's edge")
        end
        run:Release()
      end
    end)

    it("lights nothing over the world before the window is there", function()
      for _, small in ipairs({ false, true }) do
        local run = expose:Begin(panelOn("RIGHT", 1, small), "Open")
        local W = TEST.Open.Window
        for when = 0, W.Time[1] + W.In, 0.005 do
          run:Draw(when)
          for _, t in ipairs(run.taken) do
            if t:IsShown() and alpha(t) > 0 then
              assert.are_not.equal("ADD", t:GetBlendMode(), "lit at " .. when)
            end
          end
          for _, l in ipairs(run.lights) do assert.is_false(l.texture:IsShown() and alpha(l.texture) > 0) end
          if run.shadow and when < W.Time[1] then
            for _, p in ipairs(run.shadow.pieces) do assert.is_false(p.texture:IsShown() and alpha(p.texture) > 0) end
          end
        end
        run:Release()
      end
    end)

    it("steps the glow evenly at every fixed point round the window at 60 and 30 a second", function()
      shipped()
      local Gl = SHIPPED.Open.Glow
      for _, small in ipairs({ false, true }) do
        for _, fps in ipairs({ 60, 30 }) do
          for offset = 0, 0.9, 0.3 do
            local run = expose:Begin(panelOn("RIGHT", small and 0.7 or 1, small), "Open")
            local list = textures(run.glow.pieces)
            local E = run.extent
            local pts = {}
            for i = -4, 4 do
              for _, d in ipairs({ -0.8 * Gl.Spread, -Gl.Spread / 2, -1, Gl.Inside / 2 }) do
                local x = (E.l + E.r) / 2 + (E.r - E.l) / 2 * i / 4
                table.insert(pts, { x, E.t - d })
                table.insert(pts, { x, E.b + d })
                table.insert(pts, { E.l + d, (E.t + E.b) / 2 + (E.t - E.b) / 2 * i / 4 })
              end
            end
            local was = {}
            for when = offset / fps, run.clear, 1 / fps do
              run:Draw(when)
              for n, p in ipairs(pts) do
                local a = strengthAt(list, p[1], p[2]) / Gl.Alpha
                if was[n] then
                  assert.is_true(math.abs(a - was[n]) <= 0.35 + 1e-9, string.format("%d fps at %.3f: %.3f to %.3f",
                    fps, when, was[n], a))
                end
                was[n] = a
              end
            end
            run:Release()
          end
        end
      end
    end)
  end)

  describe("mirrored", function()
    it("draws the mirror image on a panel on the left of the screen", function()
      for _, when in ipairs({ 0.1, 0.25, 0.4, 0.6, 0.75, 0.95 }) do
        for _, small in ipairs({ false, true }) do
          seeded(5)
          local right = expose:Begin(panelOn("RIGHT", 1, small), "Open")
          seeded(5)
          local left = expose:Begin(panelOn("LEFT", 1, small), "Open")
          right:Draw(when)
          left:Draw(when)
          for n, t in ipairs(right.taken) do
            local u = left.taken[n]
            assert.are.equal(t:IsShown(), u:IsShown())
            if t:IsShown() then
              assert.is_true(near(alpha(t), alpha(u), 1e-9))
              local a, b = corners(t), corners(u)
              for k = 1, 4 do
                local found = false
                for m = 1, 4 do
                  if near(b[m][1], 2 * right.axis - a[k][1], 1e-6) and near(b[m][2], a[k][2], 1e-6) then found = true end
                end
                assert.is_true(found, tostring(t:GetTexture()) .. " " .. when)
              end
            end
          end
          right:Release()
          left:Release()
        end
      end
    end)

    it("keeps the light the right way round on both sides: the glow's and the shadow's art never flipped", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = expose:Begin(panelOn(side, 1, true), "Open")
        local Gl = TEST.Open.Glow
        run:Draw((Gl.Time[1] + Gl.Time[2]) / 2)
        local E = run.extent
        local el = side == "LEFT" and 2 * run.axis - E.r or E.l
        for _, p in ipairs(run.glow.pieces) do
          local px, py = middle(p.texture)
          local _, _, u = sample(p.texture, px, py)
          if u ~= nil and px < el then assert.is_true(u < 0.5, side .. " the glow's left on the left") end
        end
        run:Release()
      end
    end)
  end)

  describe("on the screen", function()
    local SW, SH = 1920, 1200
    local function full(side)
      local left = side == "LEFT" and 0 or SW - 458
      return { side = side, BodyRect = function() return left, SH, SH, 458, 1 end,
        IsSmall = function() return false end }
    end

    it("keeps every part in the room and on the screen: a full bag on either side, small bags against each screen "
      .. "edge, both sides", function()
      shipped()
      local panels = { full("RIGHT"), full("LEFT") }
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, at in ipairs({ { 0, SH }, { SW - 151.2, SH }, { 0, 210 }, { SW - 151.2, 210 }, { 600, 210 } }) do
          table.insert(panels, { side = side, BodyRect = function() return at[1], at[2], 210, 151.2, 0.7 end,
            IsSmall = function() return true end })
        end
      end
      for n, panel in ipairs(panels) do
        local run = expose:Begin(panel, "Open")
        for when = 0, run.clear, 0.01 do
          run:Draw(when)
          inside(run, n .. " " .. when)
          for _, t in ipairs(run.taken) do
            if t:IsShown() then within(t, 0, SW, 0, SH, n .. " " .. when) end
          end
        end
        run:Release()
      end
    end)

    it("keeps every corner within TRAVEL_SPEED on every body, scale and screen, never shifting Reveal or Away",
      function()
      local s = shipped()
      local R, A = s.Open.Reveal, s.Open.Away
      local cases = {}
      for _, height in ipairs({ 1200, 2160, 4320 }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          local left = side == "LEFT" and 0 or height * 16 / 9 - 458
          table.insert(cases, { height, side, left, height, 458, 1 })
        end
      end
      for _, scale in ipairs({ 0.5, 1 }) do
        local h = 0.9 * 1440
        table.insert(cases, { 1440, "RIGHT", 100, h, 0.4 * h, scale })
      end
      local ok, err = pcall(function()
        for _, c in ipairs(cases) do
          local height, side, left, h, w, scale = c[1], c[2], c[3], c[4], c[5], c[6]
          UIParent:SetSize(height * 16 / 9, height)
          local what = string.format("%d %s %.0f x %.0f at %.1f", height, side, w, h, scale)
          local run = expose:Begin({ side = side, BodyRect = function() return left, height, h, w, scale end }, "Open")
          assert.are.equal(R[2], expose:OpenTime(), what)
          assert.are.same({ A[1], A[2] }, run.away, what)
          for _, when in ipairs({ R[1], (R[1] + R[2]) / 2, R[2] }) do
            assert.is_true(near(run:Draw(when), smoothstep(R[1], R[2], when), 1e-9), what .. " Reveal as given")
          end
          assert.are.equal(1, (run:poseAt(R[1])))
          corneredSpeed(run, 0, run.clear, 0.001, scale, what)
          run:Release()
        end
      end)
      UIParent:SetSize(1920, 1200)
      assert.is_true(ok, tostring(err))
    end)
  end)

  describe("the shipped numbers", function()
    it("Check clean, drawing both lattices at the body art's file size, as the fill tiles it", function()
      local s = shipped()
      assert.are.same({}, expose:Check(s, DARK))
      assert.are.equal(256, s.Open.Window.Tile)
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = expose:Begin(panelOn(side), "Open")
        run:Draw(s.Open.Reveal[1])
        for _, c in ipairs(run.window.cells) do
          for _, t in ipairs({ c.blur, c.sharp }) do
            for _, p in ipairs(points(t)) do
              assert.is_true(near(p.u, (p[1] - L) / 256, 1e-6) and near(p.v, (T - p[2]) / 256, 1e-6))
            end
          end
        end
        run:Release()
      end
    end)

    it("fade and light every part over several frames at 60 and 30 a second, sampled at every tenth, both sizes and "
      .. "sides, nothing exempt, sizes too, the panel's own alpha too", function()
      shipped()
      local report = {}
      for _, size in ipairs({ { 1000, 458, 1, false }, { 210, 151.2, 0.7, true } }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          for _, fps in ipairs({ 60, 30 }) do
            local worst = 0
            for offset = 0, 0.9, 0.1 do
              local run = expose:Begin(bodyOn(side, size[1], size[2], size[3], size[4]), "Open")
              local own, lum = run:owns()
              local was, panelWas = {}, nil
              local sizes = {}
              for when = offset / fps, run.clear + 1 / fps, 1 / fps do
                local panelNow = run:Draw(when)
                if panelWas ~= nil then
                  assert.is_true(math.abs(panelNow - panelWas) <= 0.35 + 1e-9, string.format("%s %s %d fps the panel "
                    .. "at %.4f", size[2], side, fps, when))
                end
                panelWas = panelNow
                for _, t in ipairs(run.taken) do
                  local a, l = across(t)
                  local before = was[t] or {}
                  for i = 1, 11 do
                    a[i] = t:IsShown() and a[i] / math.max(own[t] or 1, 1e-9) or 0
                    l[i] = t:IsShown() and a[i] * l[i] / math.max(lum[t] or 1, 1e-9) or 0
                    local d = math.max(math.abs(a[i] - (before[i] or 0)), math.abs(l[i] - (before[11 + i] or 0)))
                    worst = math.max(worst, d)
                    if d > 0.35 + 1e-9 then
                      error(string.format("%s %s %d fps %s at %.4f, point %d: %.3f to %.3f", size[2], side, fps,
                        tostring(t:GetTexture()), when, i - 1, before[i] or 0, a[i]))
                    end
                  end
                  for i = 1, 11 do a[11 + i] = l[i] end
                  was[t] = a
                end
                for name, v in pairs(run:sizes(when)) do
                  local w = sizes[name]
                  if w then
                    assert.is_true(math.abs(v[1] - w) <= 0.35 * v[2] + 1e-9, string.format("%s %s %d fps %s size "
                      .. "%.3f to %.3f of %.3f at %.4f", size[2], side, fps, name, w, v[1], v[2], when))
                  end
                  sizes[name] = v[1]
                end
              end
              run:Release()
            end
            table.insert(report, string.format("%s %s %d: %.3f", size[2], side, fps, worst))
          end
        end
      end
      print("largest strength steps a frame: " .. table.concat(report, "; "))
    end)

    it("report a size for every part that grows", function()
      shipped()
      local run = expose:Begin(bodyOn("RIGHT", 1000, 458), "Open")
      local names = run:sizes(0.5)
      for _, want in ipairs({ "window", "light1", "light3", "ghost1", "ghost4" }) do
        assert.is_true(names[want] ~= nil, want)
      end
      run:Release()
    end)

    it("keep every corner within TRAVEL_SPEED, across and down together: small, full and huge", function()
      shipped()
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 }, { 3000, 2000, 1 }, { 500, 1400, 1 },
        { 1400, 300, 1 } }) do
        local run = expose:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Open")
        corneredSpeed(run, 0, run.clear, 0.0005, size[3], size[2] .. " x " .. size[1])
        run:Release()
      end
    end)

    it("keep under the cost ceiling: the open under 100 on a full bag; Begin quick", function()
      shipped()
      local most = 0
      local run = expose:Begin(bodyOn("RIGHT", 1000, 458), "Open")
      for when = 0, run.clear, 0.002 do
        run:Draw(when)
        local n = 0
        for _, t in ipairs(run.taken) do
          if t:IsShown() then n = n + 1 end
        end
        most = math.max(most, n)
      end
      run:Release()
      print(string.format("most at once on 458 x 1000: open %d textures (%d taken, ceiling %d)", most, #run.taken,
        expose.OPEN_MOST))
      assert.is_true(most < 100, most)
      expose:Init()
      local clock = os.clock()
      for _ = 1, 20 do
        expose:Begin(bodyOn("RIGHT", 1000, 458), "Open"):Release()
      end
      local ms = (os.clock() - clock) / 20 * 1000
      print(string.format("Begin on 458 x 1000: open %.2f ms", ms))
      assert.is_true(ms < 3)
    end)

    it("take odd numbers Check takes without error, inside the room, a body of nothing too", function()
      local cases = {
        function(s)
          s.Open.Veil, s.Open.Ghosts, s.Open.Lights, s.Open.Chrome, s.Open.Shadow, s.Open.Glow = nil, nil, nil, nil, nil,
            nil
        end,
        function(s)
          s.Open.Window, s.Open.Focus, s.Open.Lights, s.Open.Chrome, s.Open.Shadow, s.Open.Glow = nil, nil, nil, nil,
            nil, nil
        end,
        function(s)
          s.Open.Ghosts.Count = 0
          s.Open.Window.Tile, s.Open.Window.Drop, s.Open.Window.In = nil, nil, nil
          s.Open.Ghosts.Slice, s.Open.Ghosts.Band, s.Open.Ghosts.Drift = nil, nil, nil
          s.Open.Veil.Soft, s.Open.Veil.Crop, s.Open.Glow.Spread = nil, nil, nil
        end,
        function(s)
          s.Open.Margin = 0
        end,
        function(s)
          s.Open.Veil.Soft, s.Open.Ghosts.Size, s.Open.Ghosts.Drift, s.Open.Ghosts.Band = 900, 9, 900, 40
          s.Open.Lights.Size, s.Open.Shadow.Spread, s.Open.Glow.Spread, s.Open.Glow.Inside = 300, 400, 500, 300
          s.Open.Window.Drop, s.Open.Window.From = 2000, 0.5
          s.Open.Chrome.Full.Top = { Out = 300, Width = 200 }
          s.Open.Chrome.Small.Inner = { Out = 400, Width = 600 }
        end,
        function(s)
          s.Open.Margin, s.Open.Window.Cell, s.Open.Ghosts.Count = 0, 4, 3
          s.Open.Lights.X, s.Open.Lights.Y, s.Open.Ghosts.Spread = -50, 900, 0
        end,
      }
      for n, change in ipairs(cases) do
        local s = copy(SHIPPED)
        change(s)
        assert.are.same({}, expose:Check(s, DARK), n)
        theme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 30, 20, 1 }, { 0, 400, 1 }, { 600, 0, 1 }, { 0, 0, 1 } }) do
          local h, w, sc = size[1], size[2], size[3]
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            for _, small in ipairs({ false, true }) do
              local run = expose:Begin(bodyOn(side, h, w, sc, small), "Open")
              for when = 0, run.clear, 0.02 do
                run:Draw(when)
                inside(run, n .. " " .. w .. "x" .. h .. " " .. side .. " " .. when)
              end
              run:Release()
            end
          end
        end
      end
    end)

    it("finishes on a body so small its area is nothing, with a Cell smaller still, all finite", function()
      local s = copy(SHIPPED)
      s.Open.Window.Cell = 1e-300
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
        local run = expose:Begin(bodyOn("RIGHT", 1e-162, 1e-162, 1), "Open")
        for when = 0, run.clear, 0.05 do
          run:Draw(when)
          for _, t in ipairs(run.taken) do
            if t:IsShown() then
              assert.is_true(finiteQuad(t), "not finite")
            end
          end
        end
        run:Release()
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
      .. "sides, its open (it only opens)", function()
      for _, side in ipairs({ "LEFT", "RIGHT" }) do
        for _, phase in ipairs({ "Open" }) do
          local panel = panelOn(side)
          -- The fill's corner off the body's on both sides: past its left on the LEFT, inset on the RIGHT, below its top.
          local fl, ft = side == "LEFT" and L - 37 or L + 3, T - 5
          panel.FillRect = function() return fl, ft, 400 + 40, 600 end
          local run = expose:Begin(panel, phase)
          run:Draw(TEST.Open.Reveal[1])
          fromFill(run, texturesOf(run.window.cells, "sharp", "blur"), fl, ft, 200, side .. " " .. phase)
          run:Release()
        end
      end
    end)

    it("keeps the body's own corner without a FillRect, or with one that has no rect yet", function()
      for _, side in ipairs({ "LEFT", "RIGHT" }) do
        local panel = panelOn(side)
        panel.FillRect = function() return nil end
        local run = expose:Begin(panel, "Open")
        run:Draw(TEST.Open.Reveal[1])
        fromFill(run, texturesOf(run.window.cells, "sharp", "blur"), L, T, 200, side .. " nil")
        run:Release()
      end
    end)
  end)

  describe("runs", function()
    it("lingers on the layer's driver until its last part has gone, then stops it", function()
      local run = expose:Begin(panelOn(), "Open")
      run:Linger(TEST.Open.Reveal[2])
      assert.is_true(expose.living[run] == true)
      for _ = 1, math.ceil((run.clear - TEST.Open.Reveal[2]) / 0.01) + 2 do step(0.01) end
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)

    it("gives every texture back to the pool on Release, once", function()
      local run = expose:Begin(panelOn(), "Open")
      local n = #run.taken
      local before = #expose.pool
      run:Draw(0.7)
      run:Release()
      assert.are.equal(before + n, #expose.pool)
      run:Release()
      assert.are.equal(before + n, #expose.pool)
    end)

    it("hands a pooled texture out with no gradient, texture coordinates, corners or wrap left from its last run",
      function()
      local run = expose:Begin(panelOn("RIGHT", 1, true), "Open")
      run:Draw(0.1)
      run:Release()
      local nxt = expose:Begin(panelOn(), "Open")
      for _, t in ipairs(nxt.taken) do
        assert.is_nil(t._gradient)
        assert.are.same({ 0, 0, 0, 1, 1, 0, 1, 1 }, { t:GetTexCoord() })
        for k = 1, 4 do
          assert.are.same({ 0, 0 }, { t:GetVertexOffset(k) })
        end
      end
      nxt:Release()
    end)

    it("gives back what it took when its Begin fails part way", function()
      local s = copy(TEST)
      s.Open.Glow.Color = "NoSuchColor"
      theme(s)
      local function out()
        local pooled, n = {}, 0
        for _, t in ipairs(expose.pool) do pooled[t] = true end
        for _, r in ipairs({ expose:Layer():GetRegions() }) do
          if not pooled[r] then n = n + 1 end
        end
        return n
      end
      local before = out()
      assert.is_false(pcall(expose.Begin, expose, panelOn("RIGHT", 1, true), "Open"))
      assert.are.equal(before, out())
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = expose:Begin(panel, "Open")
      run:Linger(0.88)
      local other = expose:Begin(panelOn(), "Open")
      other:Linger(0.88)
      expose:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(expose.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      expose.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = expose:Begin(panelOn(), "Open")
      local good = expose:Begin(panelOn(), "Open")
      bad:Linger(0.88)
      good:Linger(0.88)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(expose.living[good] == true)
      expose.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = expose:Begin(panelOn(), "Open")
      run:Linger(0.88)
      expose:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)
end)
