-- genie_spec.lua -- ns.Genie (themes/next/Genie.lua): a Next theme's panel opening as a macOS window launched from the
-- Dock (a frosted Dock sliding up at the room's bottom, its middle icon doing the launch bounce, its running dot fading
-- in; the window popping in at its place on a soft damped spring, its big soft shadow blooming with it, the traffic
-- lights popping in one after another, twinkles at its top corners as it settles), and closing in the genie effect (the
-- window as a sheet of rows bending into a curved funnel toward a slot on the Dock, then sliding down through it into
-- the slot, a tiny thumbnail settling there with its dot, the Dock sliding away) (Panel.Genie; the MacOS - Light theme).
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Genie.lua"))("BetterBags-Themes", ns)
local genie = ns.Genie

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

-- The shipped numbers: the MacOS - Light theme's own Panel.Genie (themes/next/MacOSLight.lua), with its palette and
-- art.
local MACOS
assert(loadfile(THEMES .. "themes/next/MacOSLight.lua"))("BetterBags-Themes",
  { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\", RegisterNextTheme = function(t) MACOS = t end })
local SHIPPED = MACOS.Panel.Genie
local PALETTE, TEXTURES = MACOS.Palette, MACOS.Textures
local FILL = { Texture = "MacOSLightBody", HorizTile = true, VertTile = true }

-- The test genie: the shipped numbers with the body's art tiled every 200 (not 256), so a test of where the art lies
-- sees the tile.
local TEST = copy(SHIPPED)
TEST.Open.Window.Tile, TEST.Close.Sheet.Tile = 200, 200

-- DARK: the MacOS - Dark theme's own close (themes/next/MacOSDark.lua's Panel.Genie: MacOS - Light's close in its
-- own art, and a glow trail), a Panel.Genie with no Open (its open is Expose's).
local DARK_THEME
assert(loadfile(THEMES .. "themes/next/MacOSDark.lua"))("BetterBags-Themes",
  { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\", RegisterNextTheme = function(t) DARK_THEME = t end })
local DARK = DARK_THEME.Panel.Genie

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

-- A drawn quad's strength, light and texture coordinates at a point of the screen (nil outside).
local function sample(t, x, y)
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

-- Each shown corner of a quad with its texture coordinates.
local function points(t)
  local c, uv = corners(t), { t:GetTexCoord() }
  for k = 1, 4 do c[k].u, c[k].v = uv[2 * k - 1], uv[2 * k] end
  return c
end

describe("ns.Genie", function()
  local savedRandom

  local function theme(spec, palette)
    UseNextTheme({ Palette = palette or PALETTE, Textures = TEXTURES, Panel = { Fill = FILL, Genie = spec } })
  end

  local function shipped()
    theme(copy(SHIPPED))
    return copy(SHIPPED)
  end

  local function panelOn(side, scale, strength, small)
    local s = scale or 1
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, 600 * s, 400 * s, s end,
      frame = strength and { GetAlpha = function() return strength end } or nil,
      IsSmall = function() return small == true end }
  end

  local function bodyOn(side, h, w, sc, small, left, top)
    return { side = side or "RIGHT", BodyRect = function() return left or 1000, top or 900, h, w, sc or 1 end,
      IsSmall = function() return small == true end }
  end

  local function driver()
    return genie:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded(start)
    local seed = start or 11
    genie.Random = function()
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

  -- Every shown quad inside the room (the body grown by margin, on the screen), finite, the right way round.
  local function inside(run, what)
    for _, t in ipairs(run.taken) do
      if t:IsShown() then
        assert.is_true(finiteQuad(t), what .. " " .. tostring(t:GetTexture()) .. " not finite")
        local l, r = run.xl, run.xr
        if run.mirrored then l, r = 2 * run.axis - run.xr, 2 * run.axis - run.xl end
        within(t, l, r, run.yb, run.yt, what)
        assert.is_true(bothRound(t), what .. " " .. tostring(t:GetTexture()) .. " turned over")
      end
    end
  end

  -- Every corner of every shown quad within TRAVEL_SPEED (scaled) between draws dt apart, followed by its texture
  -- coordinates to whichever slot it is drawn in.
  local function corneredSpeed(run, from, to, dt, scale, what)
    local most = genie.TRAVEL_SPEED * scale * dt + 1e-6
    local was = {}
    for when = from, to, dt do
      run:Draw(when)
      for _, t in ipairs(run.taken) do
        if t:IsShown() then
          local c = points(t)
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
          was[t] = area(t) > 1e-6 and c or nil
        else
          was[t] = nil
        end
      end
    end
  end

  before_each(function()
    savedRandom = genie.Random
    seeded()
    genie:Init()
    theme(copy(TEST))
  end)

  after_each(function()
    genie:Init()
    genie.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Genie.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Genie)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive, after those loaded before it", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Genie.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Genie }, with.PanelEngines)
    end)

    it("keeps the family's contract", function()
      assert.are.equal(0.95, genie.BUDGET)
      assert.are.equal(0.03, genie.MIN_SPAN)
      assert.are.equal(0.12, genie.FADE_TIME)
      assert.are.equal(0.15, genie.PANEL_FADE)
      assert.are.equal(5000, genie.TRAVEL_SPEED)
      for _, name in ipairs({ "Init", "Random", "Spec", "Opens", "Closes", "OpenLock", "OpenTime", "CloseTime",
        "ClearTime", "Layer", "Begin", "ReleasePanel", "Step", "Check" }) do
        assert.are.equal("function", type(genie[name]), name)
      end
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = genie:Begin(panelOn(), phase)
        for _, name in ipairs({ "Draw", "Unfold", "Raise", "Linger", "Release" }) do
          assert.are.equal("function", type(run[name]), name)
        end
        assert.are.equal("table", type(run.taken))
        run:Release()
      end
    end)
  end)

  describe("Check", function()
    -- BetterBags' theme check (sonata/next.lua: "a Layout or Pieces") reads every key named Frame anywhere in a theme
    -- as one of its own frame specs, so a Genie part named Frame fails it on every client (§52).
    it("names no part Frame, which BetterBags' theme check reads as its own frame spec", function()
      local function walk(t, path)
        for k, v in pairs(t) do
          assert.are_not.equal("Frame", k, "at " .. path)
          if type(v) == "table" then walk(v, path .. "." .. tostring(k)) end
        end
      end
      walk(SHIPPED, "Panel.Genie")
      for _, phase in ipairs({ "Open", "Close" }) do
        assert.is_nil(genie[phase:upper() .. "_KEYS"].Frame, phase)
      end
      for name, keys in pairs(genie.PART_KEYS) do
        assert.is_nil(keys.Frame, name)
      end
      local s = copy(TEST)
      s.Open.Frame = s.Open.Chrome
      assert.is_true(has(genie:Check(s, MACOS), "Panel.Genie.Open.Frame: no such part"))
    end)

    it("finds nothing wrong with the test genie, or the shipped numbers", function()
      assert.are.same({}, genie:Check(copy(TEST), MACOS))
      assert.are.same({}, genie:Check(copy(SHIPPED), MACOS))
    end)

    -- BetterBags' own theme check walks every key of a theme (sonata/next.lua: Frame, Texture, Color and the rest), so
    -- no key of Panel.Genie may be one it reads as its own and finds wrong.
    it("passes BetterBags' own theme check as shipped", function()
      shipped()
      local sonataNext = LibStub("AceAddon-3.0"):GetAddon("BetterBags"):GetModule("SonataNext")
      for _, p in ipairs(sonataNext:Check("Spec")) do
        assert.is_nil(p:find("Genie", 1, true), p)
      end
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(TEST)
      s.Open.Dock.Colour = "White"
      s.Close.Genie.Twist = 3
      s.Close.Slot = 4
      s.Open.Pop = "yes"
      s.Open.Chrome.Full.Left = { Out = 0, Width = 4 }
      local problems = genie:Check(s, MACOS)
      assert.is_true(has(problems, "Panel.Genie.Open.Dock.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Genie.Close.Genie.Twist: no such part"))
      assert.is_true(has(problems, "Panel.Genie.Close.Slot: a table"))
      assert.is_true(has(problems, "Panel.Genie.Open.Pop: a table"))
      assert.is_true(has(problems, "Panel.Genie.Open.Chrome.Full.Left: no such part"))
      assert.are.same({ "Panel.Genie: a table" }, genie:Check(4))
    end)

    it("needs a Reveal inside the bank's second, a Hide, the panel faded out by it, Away long and after Reveal, the "
      .. "panel's own fades at least PANEL_FADE", function()
      local s = copy(TEST)
      s.Open.Reveal = { 0.8, 1.0 }
      s.Close.Vanish = { 0.12, 0.4 }
      s.Open.Away = { 0.95, 1.0 }
      local problems = genie:Check(s, MACOS)
      assert.is_true(has(problems, "Panel.Genie.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Genie.Close.Vanish: ends by Hide"))
      assert.is_true(has(problems, "Panel.Genie.Open.Away: at least 0.12 long"))
      s = copy(TEST)
      s.Open.Away = { 0.8, 1.0 }
      assert.is_true(has(genie:Check(s, MACOS), "Panel.Genie.Open.Away: from no earlier than Reveal's end"))
      s = copy(TEST)
      s.Open.Reveal, s.Close.Vanish = { 0.75, 0.85 }, { 0.17, 0.27 }
      problems = genie:Check(s, MACOS)
      assert.is_true(has(problems, "Panel.Genie.Open.Reveal: at least 0.15 long"))
      assert.is_true(has(problems, "Panel.Genie.Close.Vanish: at least 0.15 long"))
      s = copy(TEST)
      s.Close.Hide = nil
      s.Open.Away = nil
      problems = genie:Check(s, MACOS)
      assert.is_true(has(problems, "Panel.Genie.Close.Hide: more than nothing"))
      assert.is_true(has(problems, "Panel.Genie.Open.Away: two numbers"))
    end)

    it("orders the open: the bounce on a dock already there, the window settled and still by Reveal's start, the lights "
      .. "on a window already showing and popped by Away, twinkles only once it has landed", function()
      local s = copy(TEST)
      s.Open.Launch.Time = { 0.05, 0.5 }
      s.Open.Pop.Time = { 0.3, 0.8 }
      s.Open.Lights.Time = { 0.35, 0.95 }
      s.Open.Sparkles.Time = { 0.7, 0.8 }
      local problems = genie:Check(s, MACOS)
      assert.is_true(has(problems, "Panel.Genie.Open.Launch.Time: from FADE_TIME after the dock's start"))
      assert.is_true(has(problems, "Panel.Genie.Open.Pop.Time: settled by Reveal's start"))
      assert.is_true(has(problems, "Panel.Genie.Open.Lights.Time: from FADE_TIME after the pop's start"))
      assert.is_true(has(problems, "Panel.Genie.Open.Lights.Time: popped by Away's start"))
      assert.is_true(has(problems, "Panel.Genie.Open.Sparkles.Time: from the pop's end"))
      -- Twinkles over a panel not shown, or a window not there yet, with no pop at all (§52 review 4).
      s = copy(TEST)
      s.Open.Pop, s.Open.Window, s.Open.Chrome, s.Open.Lights, s.Open.Shadow = nil, nil, nil, nil, nil
      s.Open.Sparkles.Time = { 0, 0.3 }
      problems = genie:Check(s, MACOS)
      assert.is_true(has(problems, "Panel.Genie.Open.Sparkles: needs Pop"))
    end)

    it("holds every eased growth to PANEL_FADE or more, every fade to FADE_TIME, three light pops of PANEL_FADE each",
      function()
      local s = copy(TEST)
      s.Open.Dock.Time = { 0, 0.1 }
      s.Open.Pop.Time = { 0.3, 0.4 }
      s.Open.Launch.Time = { 0.12, 0.2 }
      s.Open.Lights.Time = { 0.42, 0.6 }
      s.Open.Sparkles.Life = 0.1
      s.Close.Sheet.In = { 0.02, 0.1 }
      s.Close.Genie.Bend = { 0.27, 0.35 }
      s.Close.Genie.Suck = { 0.45, 0.7 }
      s.Close.Slot.Time = { 1.0, 1.1 }
      s.Close.Fade.Time = { 1.22, 1.4 }
      local problems = genie:Check(s, MACOS)
      for _, want in ipairs({ "Open.Dock.Time: at least 0.15", "Open.Pop.Time: at least 0.15",
        "Open.Launch.Time: at least 0.3", "Open.Lights.Time: at least 0.25", "Open.Sparkles.Life: at least 0.24",
        "Close.Sheet.In: at least 0.12", "Close.Genie.Bend: at least 0.15", "Close.Genie.Suck: at least 0.3",
        "Close.Slot.Time: at least 0.15", "Close.Fade.Time: at least 0.24" }) do
        assert.is_true(has(problems, "Panel.Genie." .. want), want)
      end
    end)

    it("orders the close: the sheet up by Vanish's start, nothing moved before Vanish's end, the dock up before the "
      .. "genie, the suck after the bend begins and ending after it, the slot and the fade once all of it is in", function()
      local s = copy(TEST)
      s.Close.Sheet.In = { 0, 0.2 }
      s.Close.Genie.Bend = { 0.2, 0.55 }
      s.Close.Dock.Time = { 0, 0.3 }
      s.Close.Genie.Suck = { 0.1, 0.5 }
      s.Close.Slot.Time = { 0.4, 0.6 }
      s.Close.Fade.Time = { 0.45, 1.3 }
      local problems = genie:Check(s, MACOS)
      for _, want in ipairs({ "Close.Sheet.In: up by Vanish's start", "Close.Genie.Bend: from Vanish's end",
        "Close.Dock.Time: up by the bend's start", "Close.Genie.Suck: from the bend's start",
        "Close.Genie.Suck: to the bend's end or later", "Close.Slot.Time: from the suck's end",
        "Close.Fade.Time: from the suck's end" }) do
        assert.is_true(has(problems, "Panel.Genie." .. want), want)
      end
    end)

    it("needs what a run needs of each part, and art for every part it draws", function()
      local s = copy(TEST)
      s.Open.Dock.Texture, s.Open.Dock.Height = nil, nil
      s.Open.Window.Texture = nil
      s.Open.Pop.Time = nil
      s.Open.Lights.Size = nil
      s.Open.Lights.Textures = nil
      s.Close.Sheet.Rows = nil
      s.Close.Genie.Suck = nil
      s.Close.Shadow.Texture = nil
      local problems = genie:Check(s, MACOS)
      for _, want in ipairs({ "Open.Dock.Texture: a texture", "Open.Dock.Height: more than nothing",
        "Open.Window.Texture: a texture", "Open.Pop.Time: two numbers", "Open.Lights.Size: more than nothing",
        "Open.Lights.Textures: a list",
        "Close.Sheet.Rows: a whole number", "Close.Genie.Suck: two numbers", "Close.Shadow.Texture: a texture" }) do
        assert.is_true(has(problems, "Panel.Genie." .. want), want)
      end
    end)

    it("refuses what the runtime cannot run: counts, shares, slices, bands, a sheet over its cost", function()
      local s = copy(TEST)
      s.Open.Dock.Count = 9
      s.Open.Launch.Hops = 0
      s.Open.Pop.From = 0.2
      s.Open.Sparkles.Count = 9
      s.Open.Shadow.Edge = 130
      s.Close.Genie.Shade = 2
      s.Close.Sheet.Columns = 9
      s.Close.Sheet.Rows = 30
      s.Open.Chrome.Slice = { 200, 100, 28, 12 }
      s.Close.Chrome.Full.Top = { Out = 1, Width = -3 }
      s.Open.Lights.Textures = { "MacOSLightClose", "MacOSLightYellow", "MacOSLightGreen", "MacOSLightGreen" }
      local problems = genie:Check(s, MACOS)
      for _, want in ipairs({ "Open.Dock.Count: a whole number from 0 to 4", "Open.Launch.Hops: a whole number from 1",
        "Open.Pop.From: a share from 0.5", "Open.Sparkles.Count: a whole number from 0 to 4", "Open.Shadow.Edge: less than half",
        "Close.Genie.Shade: a share from 0 to 1", "Close.Sheet.Columns: a whole number from 1 to 6",
        "Close.Sheet.Rows: a whole number from 1 to 16", "Open.Chrome.Slice", "Close.Chrome.Full.Top.Width",
        "Open.Lights.Textures" }) do
        assert.is_true(has(problems, "Panel.Genie." .. want), want)
      end
      s = copy(TEST)
      s.Close.Sheet.Columns, s.Close.Sheet.Rows = 4, 12
      assert.is_true(has(genie:Check(s, MACOS), "Panel.Genie.Close.Sheet: at most 40 cells"))
    end)

    it("names a colour or texture its theme does not have, every one a part names, the lights' art too", function()
      local s = copy(TEST)
      s.Open.Dock.Icons = "NoSuchArt"
      s.Open.Dock.Dot = "NoDot"
      s.Close.Shadow.Color = "NoSuchColour"
      s.Open.Lights.Textures = { "MacOSLightClose", "NoLight", "MacOSLightGreen" }
      local problems = genie:Check(s, MACOS)
      assert.is_true(has(problems, "Panel.Genie.Open.Dock.Icons: no texture named NoSuchArt"))
      assert.is_true(has(problems, "Panel.Genie.Open.Dock.Dot: no texture named NoDot"))
      assert.is_true(has(problems, "Panel.Genie.Close.Shadow.Color: no color named NoSuchColour"))
      assert.is_true(has(problems, "Panel.Genie.Open.Lights.Textures: no texture named NoLight"))
    end)

    it("names a colour or texture as BetterBags resolves it: the theme's own, else what it inherits from Default",
      function()
      local raw = { Palette = {}, Textures = {} }
      local only = { Open = { Reveal = { 0.64, 0.8 }, Away = { 0.8, 1.0 },
        Dock = { Texture = "Glow", Color = "White", Height = 40, Time = { 0, 0.3 } } } }
      local problems = genie:Check(only, raw)
      assert.is_false(has(problems, "Open.Dock.Color"))
      assert.is_false(has(problems, "Open.Dock.Texture"))
      only.Open.Dock.Color = "NoSuchColour"
      assert.is_true(has(genie:Check(only, raw), "Panel.Genie.Open.Dock.Color: no color named NoSuchColour"))
    end)

    it("needs the part each part belongs to", function()
      local s = copy(TEST)
      s.Open.Dock, s.Close.Sheet = nil, nil
      local problems = genie:Check(s, MACOS)
      for _, want in ipairs({ "Open.Launch: needs Dock", "Close.Chrome: needs Sheet", "Close.Genie: needs Sheet",
        "Close.Shadow: needs Sheet", "Close.Lights: needs Sheet" }) do
        assert.is_true(has(problems, "Panel.Genie." .. want), want)
      end
      s = copy(TEST)
      s.Open.Pop, s.Close.Dock, s.Close.Genie = nil, nil, nil
      problems = genie:Check(s, MACOS)
      for _, want in ipairs({ "Open.Window: needs Pop", "Open.Shadow: needs Pop", "Open.Lights: needs Pop",
        "Open.Sparkles: needs Pop", "Close.Sheet: needs Genie", "Close.Slot: needs Genie" }) do
        assert.is_true(has(problems, "Panel.Genie." .. want), want)
      end
      s = copy(TEST)
      s.Open.Window, s.Close.Fade = nil, nil
      problems = genie:Check(s, MACOS)
      for _, want in ipairs({ "Open.Pop: needs Window", "Open.Chrome: needs Window", "Close.Dock: needs Fade" }) do
        assert.is_true(has(problems, "Panel.Genie." .. want), want)
      end
      s = copy(TEST)
      s.Open.Dock.Icons = nil
      s.Close.Dock = nil
      problems = genie:Check(s, MACOS)
      assert.is_true(has(problems, "Panel.Genie.Open.Launch: needs Dock.Icons"))
      assert.is_true(has(problems, "Panel.Genie.Close.Genie: needs Dock"))
      assert.are.same({}, genie:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3,
        Vanish = { 0, 0.3 } } }, MACOS))
    end)

    it("needs every life long enough, and numbers that are finite", function()
      local s = copy(TEST)
      s.Open.Dock.Height = math.huge
      s.Close.Genie.Shade = 0 / 0
      s.Close.Fade.Time = { 1.3, math.huge }
      s.Open.Chrome.Full.Top.Out = -math.huge
      s.Open.Lights.X = 0 / 0
      local problems = genie:Check(s, MACOS)
      for _, path in ipairs({ "Open.Dock.Height", "Close.Genie.Shade", "Close.Fade.Time", "Open.Chrome.Full.Top.Out",
        "Open.Lights.X" }) do
        assert.is_true(has(problems, "Panel.Genie." .. path), path)
      end
    end)

    it("takes fewer textures than the cost ceiling for any data Check takes, by construction: the open under 100, the "
      .. "close under 164", function()
      assert.is_true(genie.OPEN_MOST < 100, genie.OPEN_MOST)
      assert.is_true(genie.CLOSE_MOST < 164, genie.CLOSE_MOST)
      for _, shape in ipairs({ { 6, 6 }, { 2, 16 }, { 1, 16 }, { 3, 13 }, { 5, 8 } }) do
        local s = copy(SHIPPED)
        s.Open.Sparkles.Count, s.Open.Dock.Count, s.Close.Dock.Count = genie.MAX_SPARKLES, genie.MAX_ICONS,
          genie.MAX_ICONS
        s.Open.Window.Cell = 5
        s.Close.Sheet.Columns, s.Close.Sheet.Rows = shape[1], shape[2]
        -- (bands as wide as they come, so every band is cut at every line)
        s.Close.Chrome.Small = { Inner = { Out = 30, Width = 90 }, Outer = { Out = 30, Width = 90 },
          Top = { Out = 30, Width = 90 }, Bottom = { Out = 30, Width = 90 } }
        assert.are.same({}, genie:Check(s, MACOS))
        theme(s)
        for _, size in ipairs({ { 800, 900, 0.75 }, { 1000, 458, 1 }, { 210, 151.2, 0.7 }, { 1400, 2000, 1 },
          { 1000, 30, 1 }, { 30, 1000, 1 }, { 600, 400, 1 } }) do
          for _, small in ipairs({ false, true }) do
            for _, phase in ipairs({ "Open", "Close" }) do
              local run = genie:Begin(bodyOn("RIGHT", size[1] * size[3], size[2] * size[3], size[3], small), phase)
              local cap = phase == "Open" and genie.OPEN_MOST or genie.CLOSE_MOST
              assert.is_true(#run.taken <= cap, string.format("%s %s x %s takes %d", phase, size[2], size[1], #run.taken))
              if phase == "Open" then
                assert.is_true(#run.window.cells <= 48, #run.window.cells)
              else
                assert.is_true(#run.sheet.cells <= 40, #run.sheet.cells)
              end
              run:Release()
            end
          end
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
      each(SHIPPED, genie.KEYS, "Genie")
      each(SHIPPED.Open, genie.OPEN_KEYS, "Open")
      each(SHIPPED.Close, genie.CLOSE_KEYS, "Close")
      for _, phase in ipairs({ "Open", "Close" }) do
        for name, part in pairs(SHIPPED[phase]) do
          if type(part) == "table" and part[1] == nil then
            each(part, genie.PART_KEYS[phase .. "." .. name], phase .. "." .. name)
          end
        end
      end
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(genie:Spec())
      assert.is_false(genie:Opens())
      assert.is_false(genie:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.is_true(genie:Opens() and genie:Closes())
      assert.are.equal(0.88, genie:OpenTime())
      assert.are.equal(0.88, genie:OpenLock())
      assert.are.equal(0.27, genie:CloseTime())
    end)

    it("knows when each phase's last part has gone, for a body given or the largest the screen holds: no run lingers "
      .. "past it", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        for seed = 1, 3 do
          for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 }, { 600, 400, 1 }, { 30, 20, 1 }, { 0, 0, 1 },
            { 4000, 3000, 1 } }) do
            shipped()
            seeded(seed * 31)
            local panel = bodyOn("RIGHT", size[1], size[2], size[3])
            local run = genie:Begin(panel, phase)
            local bound = genie:ClearTime(phase, panel)
            assert.is_true(run.clear <= bound + 1e-9, string.format("%s %s x %s: lingers %.3f past %.3f", phase,
              size[2], size[1], run.clear, bound))
            assert.is_true(bound <= run.clear + 1, string.format("%s %s: %.3f for %.3f", phase, size[2], bound,
              run.clear))
            if size[1] <= UIParent:GetHeight() and size[2] <= UIParent:GetWidth() then
              assert.is_true(run.clear <= genie:ClearTime(phase) + 1e-9, phase .. " no body " .. size[2])
            end
            run:Draw(run.clear)
            for _, t in ipairs(run.taken) do
              assert.is_false(t:IsShown() and alpha(t) > 1e-6, phase .. " " .. tostring(t:GetTexture()))
            end
            run:Release()
          end
        end
      end
      local s = copy(TEST)
      s.Open = { Reveal = { 0.2, 0.5 } }
      s.Close = { Hide = 0.3, Vanish = { 0, 0.3 } }
      theme(s)
      assert.is_true(near(genie:ClearTime("Open"), 0.5))
      assert.is_true(near(genie:ClearTime("Close"), 0.3))
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels and Glaze's, taking no mouse", function()
      local layer = genie:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(65, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = genie:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(genie:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("popping in from a Dock launch", function()
    it("shows the panel over its Reveal, none before", function()
      local run = genie:Begin(panelOn(), "Open")
      local R = TEST.Open.Reveal
      assert.are.equal(0, run:Draw(0))
      assert.are.equal(0, run:Draw(R[1]))
      assert.is_true(near(run:Draw((R[1] + R[2]) / 2), 0.5))
      assert.are.equal(1, run:Draw(R[2]))
      run:Release()
    end)

    it("slides a frosted Dock up at the room's bottom, centred under the body, its shelf on the art's visible rows, "
      .. "its ends the art's caps, its middle stretched between them", function()
      local run = genie:Begin(panelOn(), "Open")
      local D = run.dock
      -- The room's bottom: the body's (300) less Margin 120.
      assert.is_true(near(run.yb, 180))
      run:Draw(TEST.Open.Dock.Time[2])
      local qh = TEST.Open.Dock.Height
      assert.is_true(near(D.quadH, qh, 1e-9))
      local l, r, b, tp = math.huge, -math.huge, math.huge, -math.huge
      for k, p in ipairs(D.pieces) do
        assert.is_true(p.texture:IsShown())
        local pl, pr, pb, pt = bounds(p.texture)
        l, r, b, tp = math.min(l, pl), math.max(r, pr), math.min(b, pb), math.max(tp, pt)
        local px = (pl + pr) / 2
        local _, _, u, v = sample(p.texture, px, pb + 1e-3)
        local _, _, _, v0 = sample(p.texture, px, pt - 1e-3)
        assert.is_true(near(v, 1, 1e-3) and near(v0, 0, 1e-3), k .. " the art's rows top to bottom")
        if k == 1 then assert.is_true(u < 32 / 256 + 1e-6, "the left cap") end
        if k == 3 then assert.is_true(u > 224 / 256 - 1e-6, "the right cap") end
        if k == 2 then
          local _, _, ul = sample(p.texture, pl + 1e-3, (pb + pt) / 2)
          local _, _, ur = sample(p.texture, pr - 1e-3, (pb + pt) / 2)
          assert.is_true(near(ul, 32 / 256, 1e-4) and near(ur, 224 / 256, 1e-4), "the middle between the caps")
        end
      end
      assert.is_true(near(b, run.yb, 1e-9) and near(tp, run.yb + qh, 1e-9))
      -- The bag's own icon (App) under the body's middle, launching; every icon on the slab once it has landed.
      run:Draw(TEST.Open.Launch.Time[2])
      local middleIcon = math.floor(#D.icons / 2) + 1
      assert.is_true(near(D.icons[middleIcon].x, 1200, 1e-9), "the bag's icon under the body's middle")
      assert.are.equal(TEST.Open.Dock.App, D.icons[middleIcon].frame)
      -- The shelf (the art's frosted slab, rows DOCK_TOP to DOCK_BOTTOM) holds every icon, the dot under the launching
      -- one.
      local shelfTop, shelfBottom = run.yb + qh * (1 - genie.DOCK_TOP), run.yb + qh * (1 - genie.DOCK_BOTTOM)
      assert.is_true(near(D.shelfBottom, shelfBottom, 1e-9))
      for n, icon in ipairs(D.icons) do
        local il, ir, ib, it = bounds(icon.texture)
        assert.is_true(ib >= shelfBottom - 1e-6 and it <= shelfTop + 1e-6, "icon " .. n .. " on the shelf")
        assert.is_true(il >= l and ir <= r)
        assert.are.equal(n == middleIcon, icon.launch == true)
      end
      -- Every frame of the art once, the bag's in its place.
      local frames = {}
      for _, icon in ipairs(D.icons) do frames[icon.frame] = true end
      for f = 1, 4 do assert.is_true(frames[f], "frame " .. f) end
      run:Draw(TEST.Open.Launch.Time[2])
      local _, _, db, dt = bounds(D.dot.texture)
      local ib = select(3, bounds(D.icons[middleIcon].texture))
      assert.is_true(db >= shelfBottom - 1e-6 and dt <= ib + 1e-6, "the dot under its icon, on the shelf")
      -- Rising: its top line climbing from the room's bottom, its art's top rows first, fading in by time.
      run:Draw(TEST.Open.Dock.Time[1] + 0.05)
      local mb, mt = select(3, bounds(D.pieces[2].texture))
      assert.is_true(near(mb, run.yb, 1e-9) and mt < run.yb + qh - 1)
      local _, _, _, vtop = sample(D.pieces[2].texture, 1200, mt - 1e-3)
      assert.is_true(near(vtop, 0, 1e-3))
      assert.is_true(alpha(D.pieces[2].texture) < 1)
      run:Release()
    end)

    it("draws each icon from its own frame of the icon art, cropped to the icon, never flipped on either side",
      function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = genie:Begin(panelOn(side), "Open")
        run:Draw(TEST.Open.Dock.Time[2])
        local onScreen = {}
        for n, icon in ipairs(run.dock.icons) do
          local il, ir, ib, it = bounds(icon.texture)
          local _, _, u0, v0 = sample(icon.texture, il + 1e-3, it - 1e-3)
          local _, _, u1, v1 = sample(icon.texture, ir - 1e-3, ib + 1e-3)
          local f = icon.frame - 1
          local inset = genie.ICON_INSET
          assert.is_true(near(u0, (f + inset) / genie.ICON_FRAMES, 1e-4), side .. " " .. n .. " " .. u0)
          assert.is_true(near(u1, (f + 1 - inset) / genie.ICON_FRAMES, 1e-4), side .. " " .. n .. " " .. u1)
          assert.is_true(near(v0, inset, 1e-4) and near(v1, 1 - inset, 1e-4))
          onScreen[n] = (il + ir) / 2
        end
        -- The row runs from the inner side: on a panel on the left it runs right to left on the screen.
        if side == "RIGHT" then
          assert.is_true(onScreen[1] < onScreen[2])
        else
          assert.is_true(onScreen[1] > onScreen[2])
        end
        run:Release()
      end
    end)

    it("bounces the middle icon in decaying hops, landing on the shelf each time with a slight squash, its running "
      .. "dot fading in by time", function()
      local run = genie:Begin(panelOn(), "Open")
      local La = TEST.Open.Launch.Time
      local D = run.dock
      local m = math.floor(#D.icons / 2) + 1
      local rest = D.iconBottom
      local tops, landed, grounded, squash = {}, 0, true, 0
      local prev = 0
      for when = La[1], La[2] + 0.1, 0.002 do
        local x, y, sx, sy = run:iconAt(m, when)
        assert.is_true(y >= rest - 1e-9, "never under the shelf")
        assert.is_true(near(x, D.icons[m].x, 1e-9))
        local h = y - rest
        if h > prev then
          grounded = false
        elseif not grounded and h < prev and h <= 1e-6 then
          grounded, landed = true, landed + 1
        end
        if h > 1e-6 then tops[landed + 1] = math.max(tops[landed + 1] or 0, h) end
        if sx > 1 + 1e-6 then
          assert.is_true(sy < 1 and h < 1e-6 + 0.2 * (tops[1] or 1), "squashed only near the shelf")
          squash = math.max(squash, sx - 1)
        end
        prev = h
      end
      assert.are.equal(TEST.Open.Launch.Hops, #tops)
      for k = 2, #tops do assert.is_true(tops[k] < tops[k - 1], "each hop lower") end
      assert.is_true(squash > 0.02 and squash <= 0.2, "a slight squash " .. squash)
      local x, y, sx, sy = run:iconAt(m, La[2])
      assert.is_true(near(y, rest, 1e-9) and near(sx, 1, 1e-9) and near(sy, 1, 1e-9) and near(x, D.icons[m].x))
      -- The other icons stay still.
      for n = 1, #D.icons do
        if n ~= m then
          local _, yy = run:iconAt(n, (La[1] + La[2]) / 2)
          assert.is_true(near(yy, rest, 1e-9))
        end
      end
      run:Draw(La[1])
      assert.is_false(D.dot.texture:IsShown() and alpha(D.dot.texture) > 0)
      run:Draw(La[2])
      assert.is_true(near(alpha(D.dot.texture), 1, 1e-9))
      run:Release()
    end)

    it("pops the window in at its place on a damped spring: from From, one gentle overshoot to about 1.03, under to "
      .. "about 0.995, landing exactly at 1, settled and still by Reveal's start", function()
      local run = genie:Begin(panelOn(), "Open")
      local P = TEST.Open.Pop.Time
      assert.is_true(near(run:popAt(P[1]), 0.86, 1e-9))
      local most, least, turns, last, dir = 0, 2, 0, run:popAt(P[1]), 1
      local over = false
      for when = P[1], P[2], 0.0005 do
        local k = run:popAt(when)
        most = math.max(most, k)
        over = over or k > 1
        if over and k < least then least = k end
        local d = k - last
        if d * dir < -1e-12 then turns, dir = turns + 1, -dir end
        last = k
      end
      assert.is_true(most > 1.02 and most < 1.04, "overshoot " .. most)
      assert.is_true(least < 1 and least > 0.99, "under " .. least)
      assert.is_true(turns <= 3, "no rubbery wobble: " .. turns .. " turns")
      assert.are.equal(1, run:popAt(P[2]))
      assert.are.equal(1, run:popAt(P[2] + 0.1))
      -- Still at its end: the last steps before it smaller than a hundredth of a unit on a 600-tall body.
      assert.is_true(math.abs(run:popAt(P[2] - 0.004) - 1) * 600 < 0.01)
      -- Landed exactly on the body at Reveal's start: every cell where its lattice lies at rest.
      run:Draw(TEST.Open.Reveal[1])
      local sum = 0
      for _, c in ipairs(run.window.cells) do
        local cc = corners(c.texture)
        for k = 1, 4 do
          assert.is_true(near(cc[k][1], c.v[k].x, 1e-9) and near(cc[k][2], c.v[k].y, 1e-9))
        end
        sum = sum + area(c.texture)
      end
      assert.is_true(near(sum, 400 * 600, 1e-3))
      run:Release()
    end)

    it("pops about the body's middle, fading the window in by time, its corners speed-bounded", function()
      local run = genie:Begin(panelOn(), "Open")
      local P = TEST.Open.Pop.Time
      run:Draw(P[1] + 0.03)
      local k = run:popAt(P[1] + 0.03)
      local c = run.window.cells[1]
      local cc = corners(c.texture)
      assert.is_true(near(cc[1][1], 1200 + k * (c.v[1].x - 1200), 1e-6) and near(cc[1][2], 600 + k * (c.v[1].y - 600),
        1e-6))
      assert.is_true(near(alpha(c.texture), 0.25, 1e-6))
      run:Draw(P[1] - 0.001)
      assert.is_false(c.texture:IsShown())
      corneredSpeed(run, 0, run.clear, 0.0005, 1, "open")
      run:Release()
    end)

    it("springs less where TRAVEL_SPEED or SIZE_STEP would not let it, never later", function()
      local s = copy(TEST)
      s.Open.Pop.From = 0.5
      s.Open.Pop.Time = { 0.3, 0.46 }
      theme(s)
      for _, body in ipairs({ bodyOn("RIGHT", 1000, 458), bodyOn("RIGHT", 4000, 3000, 1, false, 0, 4000) }) do
        local run = genie:Begin(body, "Open")
        local was = run:popAt(0.3)
        assert.is_true(was > 0.5, "starts nearer")
        for when = 0.3, 0.46, 1 / 30 do
          local k = run:popAt(when)
          assert.is_true(math.abs(k - was) <= genie.SIZE_STEP + 1e-9)
          was = k
        end
        assert.are.equal(1, run:popAt(0.46))
        corneredSpeed(run, 0.29, 0.47, 0.0005, 1, "pop")
        run:Release()
      end
    end)

    it("springs no further than the room where Margin ends it, so nothing is cut there: only the screen cuts",
      function()
      local s = copy(TEST)
      s.Open.Margin = 40
      theme(s)
      local run = genie:Begin(panelOn("RIGHT", 1, nil, true), "Open")
      local E = run.extent
      local P = s.Open.Pop.Time
      local most = 0
      for when = P[1] + 0.01, P[2], 0.002 do
        run:Draw(when)
        local k = run:popAt(when)
        most = math.max(most, k)
        local l = math.huge
        for _, p in ipairs(run.shadow.pieces) do
          if p.texture:IsShown() then l = math.min(l, (bounds(p.texture))) end
        end
        assert.is_true(near(l, 1200 + k * (E.l - 24 - 1200), 1e-6), string.format("cut at %.3f: %.3f", when, l))
      end
      assert.is_true(most > 1, "still springs " .. most)
      run:Release()
    end)

    it("tiles the window as the body's art at Tile from the screen's left on both sides, at most 48 cells meeting "
      .. "exactly", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = genie:Begin(panelOn(side), "Open")
        run:Draw(TEST.Open.Reveal[1])
        assert.is_true(#run.window.cells <= 48)
        for _, c in ipairs(run.window.cells) do
          for _, p in ipairs(points(c.texture)) do
            assert.is_true(near(p.u, (p[1] - L) / 200, 1e-6) and near(p.v, (T - p[2]) / 200, 1e-6), side)
          end
        end
        run:Release()
      end
    end)

    it("draws the frame from window.png's nine slices exactly where the rest chrome lies, full and small, cut where "
      .. "the screen cuts the room", function()
      local F = TEST.Open.Chrome
      for _, small in ipairs({ false, true }) do
        local run = genie:Begin(panelOn("RIGHT", 1, nil, small), "Open")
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
      local s = copy(TEST)
      s.Open.Chrome.Full.Top.Out = 20
      theme(s)
      local H = UIParent:GetHeight()
      local run = genie:Begin(bodyOn("RIGHT", H, 458, 1, false, UIParent:GetWidth() - 458, H), "Open")
      run:Draw(s.Open.Reveal[1])
      for _, p in ipairs(run.frame.pieces) do
        if p.texture:IsShown() then
          for _, cc in ipairs(corners(p.texture)) do assert.is_true(cc[2] <= H + 1e-6) end
          local px, py = middle(p.texture)
          if py > H - 8 then
            local _, _, _, v = sample(p.texture, px, H - 1e-3)
            assert.is_true(near(v, 20 / 256, 1e-3), v)
          end
        end
      end
      run:Release()
    end)

    it("flips the frame's art on a panel on the left as the rest ornaments are, unless the frame says Mirror false",
      function()
      for _, mirror in ipairs({ true, false }) do
        local s = copy(TEST)
        if not mirror then s.Open.Chrome.Mirror = false end
        theme(s)
        local run = genie:Begin(panelOn("LEFT", 1, nil, true), "Open")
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
          assert.is_true(found <= 12 / 256 + 1e-9, "flipped: the left slice on the right " .. found)
        else
          assert.is_true(found >= 1 - 12 / 256 - 1e-9, "unflipped: the right slice " .. found)
        end
        run:Release()
      end
    end)

    it("blooms the big soft shadow round the window as it pops: Spread round it from the art's window edge, scaled "
      .. "with it, fading in by time, handed over to the panel's own over Reveal; never mirrored",
      function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = genie:Begin(panelOn(side, 1, nil, true), "Open")
        local P = TEST.Open.Pop.Time
        run:Draw(TEST.Open.Reveal[1])
        local E = run.extent
        local l, r, b, tp = math.huge, -math.huge, math.huge, -math.huge
        local covered = 0
        for _, p in ipairs(run.shadow.pieces) do
          assert.is_true(p.texture:IsShown())
          local pl, pr, pb, pt = bounds(p.texture)
          l, r, b, tp = math.min(l, pl), math.max(r, pr), math.min(b, pb), math.max(tp, pt)
          covered = covered + area(p.texture)
          assert.is_true(near(alpha(p.texture), 1, 1e-9))
          -- The shadow's slices by the art's 68 of 256 at every band, not flipped on either side; the window's edge 48 in.
          local px, py = middle(p.texture)
          local _, _, u, v = sample(p.texture, px, py)
          local el, er = E.l, E.r
          if side == "LEFT" then el, er = 2 * run.axis - E.r, 2 * run.axis - E.l end
          if px < el then assert.is_true(u <= 48 / 256 + 1e-9, side .. " left slice on the left " .. u) end
          if px > er then assert.is_true(u >= 1 - 48 / 256 - 1e-9, side .. " right slice on the right " .. u) end
          if py < E.b then assert.is_true(v >= 1 - 48 / 256 - 1e-9) end
          local _, _, ue = sample(p.texture, el - 1e-9, py)
          if ue and px < el then assert.is_true(near(ue, 48 / 256, 1e-6), "the window's edge 48 in " .. ue) end
        end
        local el, er = E.l, E.r
        if side == "LEFT" then el, er = 2 * run.axis - E.r, 2 * run.axis - E.l end
        assert.is_true(near(l, el - 24, 1e-6) and near(r, er + 24, 1e-6) and near(tp, E.t + 24, 1e-6)
          and near(b, E.b - 24, 1e-6), side)
        local W, H = E.r - E.l, E.t - E.b
        -- (only what lies outside the window: the window's edge 48 of the art's 256 in)
        assert.is_true(near(covered, (W + 48) * (H + 48) - W * H, 1e-3))
        -- Scaled with the window as it pops; faded in by time.
        run:Draw(P[1] + 0.06)
        local k = run:popAt(P[1] + 0.06)
        local sl = math.huge
        for _, p in ipairs(run.shadow.pieces) do sl = math.min(sl, (bounds(p.texture))) end
        local want = 1200 + k * (E.l - 24 - 1200)
        if side == "LEFT" then want = 1200 + k * (1200 - E.r - 24 - 1200 + 2 * (1200 - 1200)) end
        if side == "RIGHT" then assert.is_true(near(sl, want, 1e-6), sl .. " for " .. want) end
        assert.is_true(near(alpha(run.shadow.pieces[1].texture), 0.25, 1e-6))
        -- Handed over: as the panel shows (its own shadow with it), the engine's fades.
        local R = TEST.Open.Reveal
        local mid = (R[1] + R[2]) / 2
        local panel = run:Draw(mid)
        assert.is_true(near(alpha(run.shadow.pieces[1].texture), 1 - panel, 1e-9))
        run:Draw(R[2])
        for _, p in ipairs(run.shadow.pieces) do assert.is_false(p.texture:IsShown() and alpha(p.texture) > 0) end
        run:Release()
      end
    end)

    it("draws its shadow at its Sizes only, as the rest's: none on a full bag with Sizes Small, both without", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local full = genie:Begin(panelOn(), phase)
        assert.is_nil(full.shadow, phase)
        full:Release()
        local small = genie:Begin(panelOn("RIGHT", 1, nil, true), phase)
        assert.is_true(#small.shadow.pieces > 0, phase)
        small:Release()
      end
      local s = copy(TEST)
      s.Open.Shadow.Sizes, s.Close.Shadow.Sizes = nil, nil
      theme(s)
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = genie:Begin(panelOn(), phase)
        assert.is_true(#run.shadow.pieces > 0, phase)
        run:Release()
      end
      s.Open.Shadow.Sizes = "Tiny"
      assert.is_true(has(genie:Check(s, MACOS), "Panel.Genie.Open.Shadow.Sizes: Full or Small"))
    end)

    it("pops the three traffic lights in one after another from the inner side, each on a tiny spring, landing on "
      .. "their place in the title bar, each its own art, red nearest the inner side on both sides", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = genie:Begin(panelOn(side), "Open")
        local Li = TEST.Open.Lights
        assert.are.equal(3, #run.lights)
        local mid = (Li.Time[1] + Li.Time[2]) / 2
        run:Draw(mid - 0.05)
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
          assert.are.equal(TEXTURES[Li.Textures[n]], light.texture:GetTexture(), side .. " " .. n)
          assert.is_true(near(alpha(light.texture), 1, 1e-9))
        end
        -- Each pops past its size and back.
        local most = 0
        for when = Li.Time[1], Li.Time[2], 0.002 do
          most = math.max(most, run:lightAt(1, when))
        end
        assert.is_true(most > 1.01 and most < 1.15, "a tiny spring " .. most)
        assert.are.equal(1, run:lightAt(3, Li.Time[2]))
        run:Release()
      end
    end)

    it("twinkles at the window's top corners once it has landed, growing and fading by time, lit the same on both "
      .. "sides", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = genie:Begin(panelOn(side, 1, nil, true), "Open")
        local Sp = TEST.Open.Sparkles
        assert.are.equal(2, #run.sparkles)
        for when = 0, Sp.Time[1], 0.01 do
          run:Draw(when)
          for _, sp in ipairs(run.sparkles) do assert.is_false(sp.texture:IsShown()) end
        end
        local seen = {}
        for when = Sp.Time[1], run.clear, 0.005 do
          run:Draw(when)
          for n, sp in ipairs(run.sparkles) do
            if sp.texture:IsShown() then
              local x, y = middle(sp.texture)
              seen[n] = { x, y }
            end
          end
        end
        assert.is_true(seen[1] ~= nil and seen[2] ~= nil)
        -- At the top corners on the screen: the first top left, the second top right.
        assert.is_true(seen[1][1] < seen[2][1])
        assert.is_true(seen[1][2] > T - 30 and seen[2][2] > T - 30)
        run:Release()
      end
    end)

    it("fades the window, its frame, the lights, the Dock and its icons over Away, the panel's own in their place",
      function()
      local run = genie:Begin(panelOn(), "Open")
      local A = TEST.Open.Away
      -- (the twinkles live on over the panel's own corners, by their own lives)
      local twinkle = {}
      for _, sp in ipairs(run.sparkles) do twinkle[sp.texture] = true end
      run:Draw((A[1] + A[2]) / 2)
      for _, t in ipairs(run.taken) do
        if t:IsShown() and not twinkle[t] then assert.is_true(alpha(t) <= 0.5 * 1 + 1e-6) end
      end
      run:Draw(A[2])
      for _, t in ipairs(run.taken) do
        assert.is_false(t:IsShown() and alpha(t) > 0 and not twinkle[t], tostring(t:GetTexture()))
      end
      run:Release()
    end)

    it("draws the mirror image on a panel on the left of the screen", function()
      for _, when in ipairs({ 0.1, 0.25, 0.4, 0.6, 0.75, 0.95 }) do
        seeded(5)
        local right = genie:Begin(panelOn("RIGHT"), "Open")
        seeded(5)
        local left = genie:Begin(panelOn("LEFT"), "Open")
        right:Draw(when)
        left:Draw(when)
        -- (the twinkles are lit from the top left on both sides: not mirrored)
        local twinkle = {}
        for _, sp in ipairs(right.sparkles) do twinkle[sp.texture] = true end
        for n, t in ipairs(right.taken) do
          local u = left.taken[n]
          assert.are.equal(t:IsShown(), u:IsShown())
          if t:IsShown() and not twinkle[t] then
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
    end)
  end)

  describe("the genie, into the Dock", function()
    it("fades the panel over Vanish and hides it at Hide", function()
      local run = genie:Begin(panelOn(), "Close")
      local V = TEST.Close.Vanish
      assert.are.equal(1, run:Draw(0))
      assert.are.equal(1, run:Draw(V[1]))
      assert.is_true(near(run:Draw((V[1] + V[2]) / 2), 0.5))
      assert.are.equal(0, run:Draw(TEST.Close.Hide))
      run:Release()
    end)

    it("lays the body's art over the panel over In as a sheet of at most 40 cells, few columns and many rows, tiling it "
      .. "exactly at Tile, its frame and lights where the rest's lie: the close's first frame matches the rest",
      function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = genie:Begin(panelOn(side), "Close")
        assert.are.equal(3, run.sheet.cols)
        assert.are.equal(13, run.sheet.rows)
        run:Draw(0)
        for _, t in ipairs(run.taken) do assert.is_false(t:IsShown() and alpha(t) > 0) end
        run:Draw(TEST.Close.Sheet.In[2])
        local sum = 0
        for _, c in ipairs(run.sheet.cells) do
          sum = sum + area(c.texture)
          assert.is_true(near(alpha(c.texture), 1, 1e-9))
          for _, p in ipairs(points(c.texture)) do
            local x = side == "LEFT" and 2 * run.axis - p[1] or p[1]
            assert.is_true(near(p.u, (p[1] - L) / 200, 1e-6) and near(p.v, (T - p[2]) / 200, 1e-6), side .. " " .. x)
          end
          local _, l = across(c.texture)
          for i = 1, 11 do assert.is_true(near(l[i], 1, 1e-9), "unshaded at rest") end
        end
        assert.is_true(near(sum, 400 * 600, 1e-3))
        local Li = TEST.Close.Lights
        for n, light in ipairs(run.lights) do
          local cx = L + Li.X + (n - 1) * Li.Step
          if side == "LEFT" then cx = 2 * run.axis - cx end
          local x, y = middle(light.texture)
          assert.is_true(near(x, cx, 1e-6) and near(y, T - Li.Y, 1e-6))
        end
        run:Release()
      end
    end)

    it("moves nothing before Vanish's end: the panel is gone before its sheet bends", function()
      local run = genie:Begin(panelOn(), "Close")
      run:Draw(TEST.Close.Sheet.In[2])
      local rest = {}
      -- (the Dock rises meanwhile: it is not the window)
      local docked = {}
      for _, p in ipairs(run.dock.pieces) do docked[p.texture] = true end
      for _, icon in ipairs(run.dock.icons) do docked[icon.texture] = true end
      for _, t in ipairs(run.taken) do if t:IsShown() and not docked[t] then rest[t] = corners(t) end end
      for when = TEST.Close.Sheet.In[2], TEST.Close.Vanish[2], 0.005 do
        run:Draw(when)
        for t, c in pairs(rest) do
          local now = corners(t)
          for k = 1, 4 do assert.is_true(near(now[k][1], c[k][1], 1e-9) and near(now[k][2], c[k][2], 1e-9)) end
        end
      end
      run:Release()
    end)

    it("raises the Dock, the bag's own icon under the body's middle the target, the window's shape at an icon's size, "
      .. "on the shelf, inside the room", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, small in ipairs({ false, true }) do
          local run = genie:Begin(panelOn(side, small and 0.7 or 1, nil, small), "Close")
          local D, Tg = run.dock, run.target
          run:Draw(TEST.Close.Dock.Time[2])
          assert.are.equal(4, #D.icons)
          local I = D.iconSize
          local m = math.floor(#D.icons / 2) + 1
          assert.are.equal(TEST.Close.Dock.App, D.icons[m].frame)
          assert.is_true(near(D.slotX, D.icons[m].x, 1e-9))
          if not small then assert.is_true(near(D.slotX, 1200, 1e-9), "under the body's middle") end
          assert.is_true(near((Tg.l + Tg.r) / 2, D.slotX, 1e-9))
          assert.is_true(near((Tg.b + Tg.t) / 2, D.iconBottom + I / 2, 1e-9), "on the bag's icon")
          local E = run.extent
          local aspect = (E.r - E.l) / (E.t - E.b)
          assert.is_true(near((Tg.r - Tg.l) / (Tg.t - Tg.b), aspect, 1e-9))
          assert.is_true(near(math.max(Tg.r - Tg.l, Tg.t - Tg.b), I, 1e-9))
          assert.is_true(Tg.b >= D.shelfBottom - 1e-9 and Tg.t <= D.shelfBottom + D.shelfH + 1e-9, "on the shelf")
          assert.is_true(Tg.l >= run.xl and Tg.r <= run.xr and Tg.b >= run.yb and Tg.t <= run.yt, "inside the room")
          run:Release()
        end
      end
    end)

    it("bends the lower part into a smooth curved funnel toward the target, its top still: each row's edges on an "
      .. "S-curve from the window's width to the target's", function()
      local run = genie:Begin(panelOn(), "Close")
      local G = TEST.Close.Genie
      local S, E, Tg = run.sheet, run.extent, run.target
      local function row(j, when)
        local v = S.verts[j]
        local lx, ly = run:warp(v[0].x, v[0].y, when)
        local rx = run:warp(v[S.cols].x, v[S.cols].y, when)
        return lx, rx, ly
      end
      -- The top still all the way through the bend.
      for when = G.Bend[1], G.Suck[1], 0.01 do
        local lx, rx, ly = row(0, when)
        assert.is_true(near(lx, L, 1e-9) and near(rx, L + 400, 1e-9) and near(ly, T, 1e-9))
      end
      -- At the bend's end: the left edge goes monotonically from the window's toward the target's, faster in its middle
      -- than at its ends (an S), the right edge too; no row wider than the window or narrower than the target.
      local when = G.Suck[1]
      local was
      for j = 0, S.rows do
        local lx, rx, ly = row(j, when)
        assert.is_true(lx >= math.min(E.l, Tg.l) - 1e-9 and lx <= math.max(E.l, Tg.l) + 1e-9)
        assert.is_true(rx - lx <= E.r - E.l + 1e-9 and rx - lx >= Tg.r - Tg.l - 1e-9)
        if was then
          assert.is_true(ly < was[3], "rows in order")
          assert.is_true((lx - was[1]) * (Tg.l - E.l) >= -1e-9, "left edge monotone")
          assert.is_true((rx - was[2]) * (Tg.r - E.r) >= -1e-9, "right edge monotone")
        end
        was = { lx, rx, ly }
      end
      local f = run:funnel(E.t)
      assert.is_true(near(f, 0, 1e-12))
      assert.is_true(near(run:funnel(Tg.t), 1, 1e-12))
      local q1 = run:funnel(E.t - 0.25 * (E.t - Tg.t))
      local q3 = run:funnel(E.t - 0.75 * (E.t - Tg.t))
      assert.is_true(q1 < 0.25 and q3 > 0.75, "an S-curve")
      run:Release()
    end)

    it("keeps the sheet whole as it bends and slides: every row's corners shared with its neighbours, its art "
      .. "continuous, every cell the right way round, rows in order and edges apart, on both sides", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = genie:Begin(panelOn(side), "Close")
        local S = run.sheet
        for when = TEST.Close.Genie.Bend[1], TEST.Close.Slot.Time[1], 0.02 do
          run:Draw(when)
          local seen = {}
          for _, c in ipairs(S.cells) do
            assert.is_true(c.texture:IsShown())
            assert.is_true(bothRound(c.texture), side .. " turned over at " .. when)
            assert.is_true(area(c.texture) > 0)
            for _, p in ipairs(points(c.texture)) do
              local key = string.format("%.6f:%.6f", p.u, p.v)
              local other = seen[key]
              if other then
                assert.is_true(near(other[1], p[1], 1e-6) and near(other[2], p[2], 1e-6), side .. " a seam at " .. when)
              end
              seen[key] = { p[1], p[2] }
            end
          end
          for j = 0, S.rows do
            local lx, ly = run:warp(S.verts[j][0].x, S.verts[j][0].y, when)
            local rx, ry = run:warp(S.verts[j][S.cols].x, S.verts[j][S.cols].y, when)
            assert.is_true(near(ly, ry, 1e-9) and rx > lx)
            if j > 0 then
              local _, py = run:warp(S.verts[j - 1][0].x, S.verts[j - 1][0].y, when)
              assert.is_true(ly < py, "rows in order at " .. when)
            end
          end
        end
        run:Release()
      end
    end)

    it("slides the whole sheet down through the funnel into the target, all of it inside the target at the suck's "
      .. "end: the sheet at the target's size, the same art", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, small in ipairs({ false, true }) do
          local run = genie:Begin(panelOn(side, small and 0.7 or 1, nil, small), "Close")
          local Tg = run.target
          local tl, tr = Tg.l, Tg.r
          if side == "LEFT" then tl, tr = 2 * run.axis - Tg.r, 2 * run.axis - Tg.l end
          run:Draw(run:after(TEST.Close.Genie.Suck[2]))
          for _, c in ipairs(run.sheet.cells) do
            within(c.texture, tl, tr, Tg.b, Tg.t, side .. " cell")
          end
          for _, p in ipairs(run.frame.pieces) do
            if p.texture:IsShown() then within(p.texture, tl, tr, Tg.b, Tg.t, side .. " frame") end
          end
          for _, light in ipairs(run.lights) do within(light.texture, tl, tr, Tg.b, Tg.t, side .. " light") end
          -- The sheet at the target's size: its cells tile the target exactly.
          local sum = 0
          for _, c in ipairs(run.sheet.cells) do sum = sum + area(c.texture) end
          local E = run.extent
          local bw, bh = (Tg.r - Tg.l) * (run.w / (E.r - E.l)), (Tg.t - Tg.b) * (run.h / (E.t - E.b))
          assert.is_true(near(sum, bw * bh, 1e-6), sum .. " for " .. bw * bh)
          run:Release()
        end
      end
    end)

    it("leads with the bottom: the lower edge reaches the target before the top leaves its place", function()
      local run = genie:Begin(panelOn("RIGHT", 0.7, nil, true), "Close")
      local Su = TEST.Close.Genie.Suck
      local E, Tg = run.extent, run.target
      local when = Su[1] + 0.25 * (Su[2] - Su[1])
      local _, topY = run:warp(E.l, E.t, when)
      local _, bottomY = run:warp(E.l, E.b, when)
      local topShare = (E.t - topY) / (E.t - Tg.t)
      local bottomShare = (E.b - bottomY) / (E.b - Tg.b)
      assert.is_true(bottomShare > topShare + 0.1, bottomShare .. " against " .. topShare)
      run:Release()
    end)

    it("shades the sheet slightly darker toward the neck, by the vertex slots, back to its light in the slot",
      function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = genie:Begin(panelOn(side), "Close")
        local S = run.sheet
        local when = TEST.Close.Genie.Suck[1]
        run:Draw(when)
        local top, low = S.cells[1], S.cells[#S.cells]
        local _, lt = across(top.texture)
        local _, ll = across(low.texture)
        local function least(l) local m = 1 for _, x in ipairs(l) do m = math.min(m, x) end return m end
        assert.is_true(least(ll) < least(lt) - 0.05, side)
        assert.is_true(least(ll) >= 1 - TEST.Close.Genie.Shade - 1e-9)
        -- By the slot: the vertical gradient lights its lower slots darker.
        local _, sl = slots(low.texture)
        local x, y = middle(low.texture)
        local _, lb = sample(low.texture, x, y - 1e-6)
        assert.is_not_nil(lb)
        assert.is_true(sl[1] >= sl[2] - 1e-9 or sl[3] >= sl[4] - 1e-9)
        local Sl = TEST.Close.Slot.Time
        run:Draw(run:after(Sl[1] + 0.75 * (Sl[2] - Sl[1])))
        local _, back = across(low.texture)
        assert.is_true(least(back) > 1 - 0.3 * TEST.Close.Genie.Shade, "lit again as it sinks in " .. least(back))
        run:Release()
      end
    end)

    it("sinks the thumbnail into the bag's icon over Slot, its running dot appearing and the Dock's icons bouncing "
      .. "softly, the bag's first and highest; then slides the Dock down and fades it, nothing left", function()
      local run = genie:Begin(panelOn(), "Close")
      local Sl, Fa = TEST.Close.Slot.Time, TEST.Close.Fade.Time
      local D = run.dock
      run:Draw(run:after(Sl[1]))
      assert.is_false(D.dot.texture:IsShown() and alpha(D.dot.texture) > 0)
      for _, c in ipairs(run.sheet.cells) do assert.is_true(near(alpha(c.texture), 1, 1e-9)) end
      run:Draw(run:after((Sl[1] + Sl[2]) / 2))
      for _, c in ipairs(run.sheet.cells) do assert.is_true(near(alpha(c.texture), 0.5, 1e-9)) end
      run:Draw(run:after(Sl[2]))
      for _, c in ipairs(run.sheet.cells) do assert.is_false(c.texture:IsShown() and alpha(c.texture) > 0) end
      assert.is_true(near(alpha(D.dot.texture), 1, 1e-9))
      local dl, dr = bounds(D.dot.texture)
      assert.is_true(near((dl + dr) / 2, D.slotX, 1e-9))
      local m = math.floor(#D.icons / 2) + 1
      local most, first = {}, {}
      for when = Sl[1], Sl[2], 0.002 do
        for n = 1, #D.icons do
          local _, y = run:iconAt(n, run:after(when))
          most[n] = math.max(most[n] or 0, y - D.iconBottom)
          if first[n] == nil and y - D.iconBottom > 1e-6 then first[n] = when end
        end
      end
      assert.is_true(most[m] > 1 and most[m] <= TEST.Close.Slot.Hop + 1e-9, "a soft bounce " .. most[m])
      for n = 1, #D.icons do
        if n ~= m then
          assert.is_true(most[n] < most[m] and first[n] > first[m], "the bag's icon first and highest " .. n)
        end
        local _, y = run:iconAt(n, run:after(Sl[2]))
        assert.is_true(near(y, D.iconBottom, 1e-9))
      end
      -- Sliding down: the dock's top lower, fading.
      run:Draw(run:after((Fa[1] + Fa[2]) / 2))
      local _, _, _, top = bounds(D.pieces[2].texture)
      assert.is_true(top < run.yb + D.quadH - 1)
      assert.is_true(alpha(D.pieces[2].texture) < 1 and alpha(D.pieces[2].texture) > 0)
      run:Draw(run:after(Fa[2]))
      for _, t in ipairs(run.taken) do assert.is_false(t:IsShown() and alpha(t) > 0, tostring(t:GetTexture())) end
      assert.is_true(near(run.clear, run:after(Fa[2])))
      run:Release()
    end)

    it("slides a thumbnail still in the Dock down with it, cut where the room ends and fading as it goes", function()
      local s = copy(TEST)
      s.Close.Slot = nil
      theme(s)
      local run = genie:Begin(panelOn(), "Close")
      local Fa = s.Close.Fade.Time
      run:Draw(run:after(Fa[1]))
      local _, _, b0, t0 = bounds(run.sheet.cells[1].texture)
      run:Draw(run:after(Fa[1] + 0.4 * (Fa[2] - Fa[1])))
      local c = run.sheet.cells[1].texture
      assert.is_true(c:IsShown())
      local _, _, b1, t1 = bounds(c)
      assert.is_true(t1 < t0 - 1 and b1 >= run.yb - 1e-9, "down with the Dock, cut at the room's bottom")
      assert.is_true(b1 < b0 and alpha(c) < 1)
      -- (faded with what sits on the Dock, before the room cuts it: never at its own fade's strength alone)
      local now = run:after(Fa[1] + 0.4 * (Fa[2] - Fa[1]))
      assert.is_true(alpha(c) <= run:held(run:te(now)) + 1e-9, "held " .. alpha(c))
      run:Release()
    end)

    it("takes its shadow along, narrowing with the window, handed over from the panel's over Vanish and fading as it "
      .. "enters the Dock", function()
      local run = genie:Begin(panelOn("RIGHT", 1, nil, true), "Close")
      local V, Su = TEST.Close.Vanish, TEST.Close.Genie.Suck
      local mid = (V[1] + V[2]) / 2
      local panel = run:Draw(mid)
      assert.is_true(near(alpha(run.shadow.pieces[1].texture), 1 - panel, 1e-9))
      run:Draw(V[2])
      local l0, r0 = math.huge, -math.huge
      for _, p in ipairs(run.shadow.pieces) do
        local pl, pr = bounds(p.texture)
        l0, r0 = math.min(l0, pl), math.max(r0, pr)
      end
      run:Draw(Su[1])
      -- Its foot: the corners lowest on the screen, now narrower than the whole shadow was.
      local lo = math.huge
      for _, p in ipairs(run.shadow.pieces) do lo = math.min(lo, select(3, bounds(p.texture))) end
      local fl, fr = math.huge, -math.huge
      for _, p in ipairs(run.shadow.pieces) do
        for _, c in ipairs(corners(p.texture)) do
          if near(c[2], lo, 1e-6) then fl, fr = math.min(fl, c[1]), math.max(fr, c[1]) end
        end
      end
      assert.is_true(fr - fl < 0.6 * (r0 - l0), "narrower at its foot")
      run:Draw(run:after(Su[2]))
      for _, p in ipairs(run.shadow.pieces) do assert.is_false(p.texture:IsShown() and alpha(p.texture) > 0) end
      run:Release()
    end)

    it("draws every part at the panel's strength as it began", function()
      local full = genie:Begin(panelOn("RIGHT", 1, 1), "Close")
      local half = genie:Begin(panelOn("RIGHT", 1, 0.5), "Close")
      for _, when in ipairs({ 0.2, 0.5, 0.8 }) do
        full:Draw(when)
        half:Draw(when)
        for n, t in ipairs(full.taken) do
          if t:IsShown() then
            assert.is_true(near(alpha(half.taken[n]), 0.5 * alpha(t), 1e-9))
          end
        end
      end
      full:Release()
      half:Release()
    end)

    it("draws the mirror image on a panel on the left of the screen", function()
      for _, when in ipairs({ 0.1, 0.3, 0.5, 0.7, 0.9, 1.1, 1.3 }) do
        local right = genie:Begin(panelOn("RIGHT"), "Close")
        local left = genie:Begin(panelOn("LEFT"), "Close")
        right:Draw(when)
        left:Draw(when)
        for n, t in ipairs(right.taken) do
          local u = left.taken[n]
          assert.are.equal(t:IsShown(), u:IsShown())
          if t:IsShown() then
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
    end)
  end)

  describe("on the screen", function()
    local SW, SH = 1920, 1200
    local function full(side)
      local left = side == "LEFT" and 0 or SW - 458
      return { side = side, BodyRect = function() return left, SH, SH, 458, 1 end,
        IsSmall = function() return false end }
    end

    it("keeps every part in the room: a full bag on either side (the Dock at the screen's bottom), small bags "
      .. "against each screen edge, both sides, both phases", function()
      shipped()
      local panels = { full("RIGHT"), full("LEFT") }
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, at in ipairs({ { 0, SH }, { SW - 151.2, SH }, { 0, 210 }, { SW - 151.2, 210 }, { 600, 210 } }) do
          table.insert(panels, { side = side, BodyRect = function() return at[1], at[2], 210, 151.2, 0.7 end,
            IsSmall = function() return true end })
        end
      end
      for n, panel in ipairs(panels) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = genie:Begin(panel, phase)
          if n <= 2 then
            assert.is_true(near(run.yb, 0), "the Dock at the screen's bottom")
          end
          if phase == "Close" then
            local Tg = run.target
            assert.is_true(Tg.l >= run.xl - 1e-9 and Tg.r <= run.xr + 1e-9 and Tg.b >= run.yb - 1e-9
              and Tg.t <= run.yt + 1e-9, n .. " the target in the room")
          end
          for when = 0, run.clear, 0.01 do
            run:Draw(when)
            inside(run, n .. " " .. phase .. " " .. when)
            for _, t in ipairs(run.taken) do
              if t:IsShown() then within(t, 0, SW, 0, SH, n .. " " .. phase .. " " .. when) end
            end
          end
          run:Release()
        end
      end
    end)

    it("keeps every corner within TRAVEL_SPEED on every body, scale and screen, never shifting Reveal, Away or Hide: "
      .. "a genie too far for its time slowed, and only then", function()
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
          for _, phase in ipairs({ "Open", "Close" }) do
            local run = genie:Begin({ side = side, BodyRect = function() return left, height, h, w, scale end }, phase)
            if phase == "Open" then
              assert.are.equal(R[2], genie:OpenTime(), what)
              assert.are.same({ A[1], A[2] }, run.away, what)
              for _, when in ipairs({ R[1], (R[1] + R[2]) / 2, R[2] }) do
                assert.is_true(near(run:Draw(when), smoothstep(R[1], R[2], when), 1e-9), what .. " Reveal as given")
              end
              assert.are.equal(1, run:popAt(R[1]))
            else
              assert.are.equal(0, run:Draw(s.Close.Hide))
              if height == 1200 then assert.are.equal(1, run.slow, what .. " not slowed") end
            end
            corneredSpeed(run, 0, run.clear, 0.001, scale, what .. " " .. phase)
            run:Release()
          end
        end
      end)
      UIParent:SetSize(1920, 1200)
      assert.is_true(ok, tostring(err))
    end)
  end)

  describe("the shipped numbers", function()
    it("Check clean, drawing the window and the sheet at the body art's file size, as the fill tiles it", function()
      local s = shipped()
      assert.are.same({}, genie:Check(s, MACOS))
      assert.are.equal(256, s.Open.Window.Tile)
      assert.are.equal(256, s.Close.Sheet.Tile)
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = genie:Begin(panelOn(side), "Close")
        run:Draw(s.Close.Sheet.In[2])
        for _, c in ipairs(run.sheet.cells) do
          for _, p in ipairs(points(c.texture)) do
            assert.is_true(near(p.u, (p[1] - L) / 256, 1e-6) and near(p.v, (T - p[2]) / 256, 1e-6))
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
          for _, phase in ipairs({ "Open", "Close" }) do
            for _, fps in ipairs({ 60, 30 }) do
              local worst = 0
              for offset = 0, 0.9, 0.1 do
                local run = genie:Begin(bodyOn(side, size[1], size[2], size[3], size[4]), phase)
                local own, lum = run:owns()
                local was, panelWas = {}, nil
                local sizes = {}
                for when = offset / fps, run.clear + 1 / fps, 1 / fps do
                  local panelNow = run:Draw(when)
                  if panelWas ~= nil then
                    assert.is_true(math.abs(panelNow - panelWas) <= 0.35 + 1e-9, string.format("%s %s %s %d fps the "
                      .. "panel at %.4f", size[2], side, phase, fps, when))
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
                        error(string.format("%s %s %s %d fps %s at %.4f, point %d: %.3f to %.3f (light %.3f to %.3f)",
                          size[2], side, phase, fps, tostring(t:GetTexture()), when, i - 1, before[i] or 0, a[i],
                          before[11 + i] or 0, l[i]))
                      end
                    end
                    for i = 1, 11 do a[11 + i] = l[i] end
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
      local run = genie:Begin(bodyOn("RIGHT", 1000, 458), "Open")
      local names = run:sizes(0.5)
      for _, want in ipairs({ "window", "dock", "launch", "light1", "light3", "sparkle1" }) do
        assert.is_true(names[want] ~= nil, want)
      end
      run:Release()
      run = genie:Begin(bodyOn("RIGHT", 1000, 458), "Close")
      names = run:sizes(0.6)
      for _, want in ipairs({ "width", "height", "dock" }) do
        assert.is_true(names[want] ~= nil, want)
      end
      run:Release()
    end)

    it("keep every corner within TRAVEL_SPEED, across and down together: small, full and huge", function()
      shipped()
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 }, { 3000, 2000, 1 }, { 500, 1400, 1 },
        { 1400, 300, 1 } }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = genie:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), phase)
          corneredSpeed(run, 0, run.clear, 0.0005, size[3], phase .. " " .. size[2] .. " x " .. size[1])
          run:Release()
        end
      end
    end)

    it("keep under the cost ceiling: the open under 100, the close under 164 on a full bag; Begin quick", function()
      shipped()
      local most = { Open = 0, Close = 0 }
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = genie:Begin(bodyOn("RIGHT", 1000, 458), phase)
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
      print(string.format("most at once on 458 x 1000: open %d textures, close %d", most.Open, most.Close))
      assert.is_true(most.Open < 100 and most.Close < 164, most.Open .. " " .. most.Close)
      local times = {}
      for _, phase in ipairs({ "Open", "Close" }) do
        genie:Init()
        local clock = os.clock()
        for _ = 1, 20 do
          local run = genie:Begin(bodyOn("RIGHT", 1000, 458), phase)
          run:Release()
        end
        times[phase] = (os.clock() - clock) / 20 * 1000
      end
      print(string.format("Begin on 458 x 1000: open %.2f ms, close %.2f ms", times.Open, times.Close))
      assert.is_true(times.Open < 3 and times.Close < 3)
    end)

    it("take odd numbers Check takes without error, inside the room, a body of nothing too", function()
      local cases = {
        function(s)
          s.Open.Sparkles, s.Open.Lights, s.Open.Chrome, s.Open.Shadow, s.Open.Launch = nil, nil, nil, nil, nil
          s.Close.Lights, s.Close.Chrome, s.Close.Shadow, s.Close.Slot = nil, nil, nil, nil
        end,
        function(s)
          s.Open.Sparkles.Count, s.Open.Dock.Count, s.Close.Dock.Count = 0, 0, 0
          s.Open.Dock.Icons, s.Open.Launch = nil, nil
          s.Open.Window.Tile, s.Close.Sheet.Tile = nil, nil
          s.Close.Genie.Shade = nil
        end,
        function(s)
          s.Open.Margin, s.Close.Margin = 0, 0
        end,
        function(s)
          s.Open.Dock.Height, s.Close.Dock.Height, s.Open.Dock.Icon = 900, 900, 700
          s.Open.Sparkles.Size, s.Open.Lights.Size, s.Close.Lights.Size = 400, 300, 300
          s.Open.Shadow.Spread, s.Close.Shadow.Spread = 400, 500
          s.Open.Chrome.Full.Top = { Out = 300, Width = 200 }
          s.Close.Chrome.Small.Inner = { Out = 400, Width = 600 }
          s.Open.Launch.Height = 2000
          s.Close.Slot.Hop = 900
        end,
        function(s)
          s.Open.Margin, s.Close.Margin, s.Open.Pop.From = 0, 0, 0.5
          s.Close.Sheet.Columns, s.Close.Sheet.Rows = 1, 1
        end,
        function(s)
          s.Close.Sheet.Columns, s.Close.Sheet.Rows, s.Open.Window.Cell = 6, 6, 4
          s.Open.Launch.Hops, s.Open.Lights.X, s.Open.Lights.Y = 4, -50, 900
          s.Open.Dock.App, s.Close.Dock.App = 4, 1
        end,
      }
      for n, change in ipairs(cases) do
        local s = copy(SHIPPED)
        change(s)
        assert.are.same({}, genie:Check(s, MACOS), n)
        theme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 30, 20, 1 }, { 0, 400, 1 }, { 600, 0, 1 }, { 0, 0, 1 } }) do
          local h, w, sc = size[1], size[2], size[3]
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            for _, small in ipairs({ false, true }) do
              for _, phase in ipairs({ "Open", "Close" }) do
                local run = genie:Begin(bodyOn(side, h, w, sc, small), phase)
                for when = 0, run.clear, 0.02 do
                  run:Draw(when)
                  inside(run, n .. " " .. w .. "x" .. h .. " " .. side .. " " .. phase .. " " .. when)
                end
                run:Release()
              end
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
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = genie:Begin(bodyOn("RIGHT", 1e-162, 1e-162, 1), phase)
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

  describe("a close-only genie with a glow trail (MacOS - Dark)", function()
    local function darkTheme(spec)
      UseNextTheme({ Palette = DARK_THEME.Palette, Textures = DARK_THEME.Textures,
        Panel = { Fill = FILL, Genie = spec or copy(DARK) } })
    end

    -- Everything a run draws at a time, as text: each texture's shown state, corners, art, colour and gradient.
    local function drawn(run, when, upto)
      run:Draw(when)
      local out = {}
      for n, t in ipairs(run.taken) do
        if n > upto then break end
        if t:IsShown() then
          local c = {}
          for _, p in ipairs(points(t)) do
            c[#c + 1] = string.format("%.6f %.6f %.6f %.6f", p[1], p[2], p.u, p.v)
          end
          local g = t._gradient
          c[#c + 1] = g and string.format("%s %.6f %.6f %.6f %.6f %.6f %.6f", g.orientation, g.min.r, g.min.a, g.max.r,
            g.max.a, g.min.g, g.max.b) or string.format("%.6f %.6f %.6f %.6f", t:GetVertexColor())
          c[#c + 1] = tostring(t:GetTexture()) .. " " .. tostring(t:GetBlendMode()) .. " "
            .. table.concat({ t:GetDrawLayer() }, " ")
          out[n] = table.concat(c, " | ")
        else
          out[n] = "hidden"
        end
      end
      return out
    end

    it("takes a Panel.Genie with no Open: it closes and does not open, and MacOS - Light's opens as before", function()
      assert.are.same({}, genie:Check(copy(DARK), DARK_THEME), table.concat(genie:Check(copy(DARK), DARK_THEME), "; "))
      darkTheme()
      assert.is_false(genie:Opens())
      assert.is_true(genie:Closes())
      assert.are.equal(0.27, genie:CloseTime())
      local run = genie:Begin(panelOn(), "Close")
      run:Draw(0.6)
      run:Release()
      assert.is_true(genie:ClearTime("Close") >= run.clear - 1e-9)
      shipped()
      assert.is_true(genie:Opens() and genie:Closes())
    end)

    it("draws exactly what it drew for a close with no Trail; with one, everything else the same, the trail's own "
      .. "taken after it", function()
      local without = copy(TEST)
      local with = copy(TEST)
      with.Close.Trail = copy(DARK.Close.Trail)
      with.Close.Trail.Texture, with.Close.Trail.Glow, with.Close.Trail.Mote = "MacOSLightSparkle", "MacOSLightSparkle",
        "MacOSLightSparkle"
      with.Close.Trail.Color = "White"
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        for _, small in ipairs({ false, true }) do
          theme(without)
          seeded(3)
          local a = genie:Begin(panelOn(side, 1, nil, small), "Close")
          assert.is_true(a.streaks == nil or #a.streaks == 0)
          theme(with)
          seeded(3)
          local b = genie:Begin(panelOn(side, 1, nil, small), "Close")
          assert.is_true(#b.taken > #a.taken, "the trail takes its own")
          assert.is_true(near(a.clear, a:after(TEST.Close.Fade.Time[2]), 1e-9))
          for when = 0, a.clear, 0.01 do
            assert.are.same(drawn(a, when, #a.taken), drawn(b, when, #a.taken), side .. " " .. when)
          end
          a:Release()
          b:Release()
        end
      end
    end)

    it("checks the trail: its keys, counts, art, colour, the genie it follows, from Vanish's end to the suck's end",
      function()
      local s = copy(DARK)
      s.Close.Trail.Wiggle = 2
      s.Close.Trail.Count = 4
      s.Close.Trail.Motes = 7
      s.Close.Trail.Glow = "NoGlow"
      s.Close.Trail.Color = "Mauve"
      s.Close.Trail.Size = 0
      local problems = genie:Check(s, DARK_THEME)
      for _, want in ipairs({ "Close.Trail.Wiggle: no such part", "Close.Trail.Count: a whole number from 0 to 3",
        "Close.Trail.Motes: a whole number from 0 to 6", "Close.Trail.Glow: no texture named NoGlow",
        "Close.Trail.Color: no color named Mauve", "Close.Trail.Size: more than nothing" }) do
        assert.is_true(has(problems, "Panel.Genie." .. want), want)
      end
      s = copy(DARK)
      s.Close.Trail.Time = { 0.2, 0.9 }
      problems = genie:Check(s, DARK_THEME)
      assert.is_true(has(problems, "Panel.Genie.Close.Trail.Time: from Vanish's end"))
      assert.is_true(has(problems, "Panel.Genie.Close.Trail.Time: to the suck's end or later"))
      s = copy(DARK)
      s.Close.Trail.Texture = nil
      assert.is_true(has(genie:Check(s, DARK_THEME), "Panel.Genie.Close.Trail.Texture: a texture"))
      s = copy(DARK)
      s.Close.Trail.Time = { 0.9, 1.02 }
      assert.is_true(has(genie:Check(s, DARK_THEME), "Panel.Genie.Close.Trail.Time: at least 0.24"))
      s = copy(DARK)
      s.Close.Genie = nil
      assert.is_true(has(genie:Check(s, DARK_THEME), "Panel.Genie.Close.Trail: needs Genie"))
      assert.is_true(genie.PART_KEYS["Close.Trail"] ~= nil and genie.PART_KEYS["Close.Trail"].Frame == nil)
    end)

    it("smears soft streaks down the window's two curved edges and its bottom edge, lagging behind them, on both "
      .. "sides", function()
      darkTheme()
      local Tr = DARK.Close.Trail
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = genie:Begin(panelOn(side), "Close")
        assert.are.equal(3 * Tr.Count, #run.streaks)
        local edges = {}
        for _, st in ipairs(run.streaks) do edges[st.edge] = (edges[st.edge] or 0) + 1 end
        assert.are.same({ left = Tr.Count, right = Tr.Count, bottom = Tr.Count }, edges)
        local when = (DARK.Close.Genie.Suck[1] + DARK.Close.Genie.Suck[2]) / 2
        run:Draw(when)
        for _, st in ipairs(run.streaks) do
          assert.is_true(st.texture:IsShown() and alpha(st.texture) > 0, side .. " " .. st.edge)
          assert.are.equal("ADD", st.texture:GetBlendMode())
          -- Its middle where the edge was lag seconds ago: between the two points it spans, as they were.
          local ax, ay = run:edgeAt(st, st.from, when - st.lag)
          local bx, by = run:edgeAt(st, st.to, when - st.lag)
          local mx, my = middle(st.texture)
          if side == "LEFT" then mx = 2 * run.axis - mx end
          assert.is_true(near(mx, (ax + bx) / 2, 1e-6) and near(my, (ay + by) / 2, 1e-6), side .. " " .. st.edge)
          -- Behind where the edge is now (it pours down: the trail is above it).
          local _, ny = run:edgeAt(st, (st.from + st.to) / 2, when)
          assert.is_true(my >= ny - 1e-6, side .. " lagging " .. st.edge)
          -- Its head (the art's right end, u = 1) leading toward the bag's icon.
          local tx = (run.target.l + run.target.r) / 2
          if side == "LEFT" then tx = 2 * run.axis - tx end
          local ty = (run.target.b + run.target.t) / 2
          local head, tail = { 0, 0, 0 }, { 0, 0, 0 }
          for _, p in ipairs(points(st.texture)) do
            local e = p.u > 0.5 and head or tail
            e[1], e[2], e[3] = e[1] + p[1], e[2] + p[2], e[3] + 1
          end
          local dh = math.sqrt((head[1] / head[3] - tx) ^ 2 + (head[2] / head[3] - ty) ^ 2)
          local dt = math.sqrt((tail[1] / tail[3] - tx) ^ 2 + (tail[2] / tail[3] - ty) ^ 2)
          if not (st.edge == "bottom" and near(st.from + st.to, 1, 1e-9)) then
            assert.is_true(dh < dt, side .. " " .. st.edge .. " " .. st.k .. " head toward the icon")
          end
          -- Its art along it: the streak as long as the stretch of edge it smears.
          local length = math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2)
          local l, r, b, tp = bounds(st.texture)
          assert.is_true(math.max(r - l, tp - b) >= 0.9 * length - 1e-6)
        end
        run:Release()
      end
    end)

    it("never shows the trail before Vanish's end, and its streaks are gone by its Time's end", function()
      darkTheme()
      local Tr, V = DARK.Close.Trail, DARK.Close.Vanish
      local run = genie:Begin(panelOn(), "Close")
      local mine = {}
      for _, st in ipairs(run.streaks) do mine[st.texture] = true end
      for _, m in ipairs(run.motes) do mine[m.texture] = true end
      mine[run.glow.texture] = true
      for when = 0, V[2], 0.005 do
        run:Draw(when)
        for t in pairs(mine) do assert.is_false(t:IsShown() and alpha(t) > 0, "at " .. when) end
      end
      for when = run:after(Tr.Time[2]), run.clear, 0.01 do
        run:Draw(when)
        for _, st in ipairs(run.streaks) do assert.is_false(st.texture:IsShown() and alpha(st.texture) > 0) end
      end
      run:Release()
    end)

    it("rides the streaks down with the Dock as it falls and fades them with what sits on it, a Trail lit into the "
      .. "Fade included", function()
      local s = copy(DARK)
      s.Close.Trail.Time = { 0.4, 1.5 }
      assert.are.same({}, genie:Check(s, DARK_THEME))
      darkTheme(s)
      local run = genie:Begin(panelOn("RIGHT", 0.7, nil, true), "Close")
      local Fa = s.Close.Fade.Time
      for when = run:after(Fa[1]), run.clear, 0.01 do
        run:Draw(when)
        local te = run:te(when)
        local held = run:held(te)
        for _, st in ipairs(run.streaks) do
          if st.texture:IsShown() then
            assert.is_true(alpha(st.texture) <= held + 1e-9, string.format("%.3f: %.3f over %.3f", when,
              alpha(st.texture), held))
          end
        end
      end
      -- (riding the Dock: as it falls, a streak sits as far below where the edge was as the Dock has sunk)
      local when = run:after(Fa[1] + 0.06)
      run:Draw(when)
      local e = run:dockAt(run:te(when))
      local dy = -(1 - e) * run.dock.quadH
      assert.is_true(dy < -0.01)
      for _, st in ipairs(run.streaks) do
        if st.texture:IsShown() then
          local _, ay = run:edgeAt(st, st.from, when - st.lag)
          local _, by = run:edgeAt(st, st.to, when - st.lag)
          local _, my = middle(st.texture)
          assert.is_true(near(my, (ay + by) / 2 + dy, 1e-6) or my <= run.yb + 1e-6, st.edge .. " " .. my)
        end
      end
      run:Release()
    end)

    it("smears each streak a real distance behind its edge, the further ones fainter, thinner at the neck", function()
      darkTheme()
      local run = genie:Begin(panelOn(), "Close")
      local when = (DARK.Close.Genie.Suck[1] + DARK.Close.Genie.Suck[2]) / 2
      run:Draw(when)
      local byEdge = {}
      for _, st in ipairs(run.streaks) do
        byEdge[st.edge] = byEdge[st.edge] or {}
        byEdge[st.edge][st.k] = st
        -- Where it is drawn against where its edge is now: lagging by units, not by nothing.
        local _, my = middle(st.texture)
        local _, ny = run:edgeAt(st, (st.from + st.to) / 2, when)
        assert.is_true(my - ny > 2, st.edge .. " " .. st.k .. " behind by " .. (my - ny))
      end
      for edge, list in pairs(byEdge) do
        for k = 2, #list do
          assert.is_true(alpha(list[k].texture) < alpha(list[k - 1].texture) - 1e-6, edge .. " " .. k .. " fainter")
          -- Up a side, each higher streak further behind than the one under it (light smeared further up the glass).
          if edge ~= "bottom" then
            assert.is_true(list[k].lag > list[k - 1].lag + 1e-9, edge .. " " .. k .. " lags further")
            local _, my = middle(list[k].texture)
            local _, ny = run:edgeAt(list[k], (list[k].from + list[k].to) / 2, when)
            local _, ly = middle(list[k - 1].texture)
            local _, lny = run:edgeAt(list[k - 1], (list[k - 1].from + list[k - 1].to) / 2, when)
            assert.is_true(my - ny > ly - lny + 1e-6, edge .. " " .. k .. " further behind its edge")
          end
        end
      end
      -- Thinner at the neck: the lowest side streak, deep in the funnel, under its full Size across.
      local st = byEdge.left[1]
      local c = corners(st.texture)
      local wide = math.sqrt((c[1][1] - c[2][1]) ^ 2 + (c[1][2] - c[2][2]) ^ 2)
      local size = DARK.Close.Trail.Size
      assert.is_true(wide < 0.8 * size and wide >= genie.TRAIL_THIN * size - 1e-6, "across " .. wide)
      run:Release()
    end)

    it("starts a mote nearer the bag's icon when its whole fall would pass TRAVEL_SPEED", function()
      local s = copy(DARK)
      s.Close.Margin = 4000
      darkTheme(s)
      local ok, err = pcall(function()
        UIParent:SetSize(4320 * 16 / 9, 4320)
        local run = genie:Begin(bodyOn("RIGHT", 210, 151.2, 0.7, true, 2000, 4320), "Close")
        local moved = false
        for _, m in ipairs(run.motes) do
          local st = run:state(m.born)
          local _, ly = run:warpAt(st, run.extent.l, run.extent.b)
          if ly - m.y0 > 1 then moved = true end
          assert.is_true(2 * math.sqrt((m.x1 - m.x0) ^ 2 + (m.y1 - m.y0) ^ 2) / m.life <= run.vmax + 1e-6)
        end
        assert.is_true(moved, "a mote starts nearer")
        corneredSpeed(run, run:after(DARK.Close.Genie.Suck[1]), run.clear, 0.0005, 0.7, "motes")
        run:Release()
      end)
      UIParent:SetSize(1920, 1200)
      assert.is_true(ok, tostring(err))
    end)

    it("sheds tiny motes from the neck that drift down into the bag's icon", function()
      darkTheme()
      local run = genie:Begin(panelOn("RIGHT", 0.7, nil, true), "Close")
      assert.are.equal(DARK.Close.Trail.Motes, #run.motes)
      local Tg = run.target
      for _, m in ipairs(run.motes) do
        assert.is_true(m.born >= DARK.Close.Trail.Time[1] - 1e-9)
        -- Born at the neck: on the sheet's bottom edge as it was then, across its width.
        local st = run:state(m.born)
        local lx, ly = run:warpAt(st, run.extent.l, run.extent.b)
        local rx = run:warpAt(st, run.extent.r, run.extent.b)
        assert.is_true(m.x0 >= lx - 1e-6 and m.x0 <= rx + 1e-6 and near(m.y0, ly, 1e-6))
        -- Ending in the bag's icon.
        assert.is_true(m.x1 >= Tg.l - 1e-6 and m.x1 <= Tg.r + 1e-6 and m.y1 >= Tg.b - 1e-6 and m.y1 <= Tg.t + 1e-6)
        assert.is_true(m.y1 < m.y0, "drifting down")
      end
      run:Release()
    end)

    it("pulses one soft glow on the bag's icon as the last of the window enters, cut by the room with its art",
      function()
      darkTheme()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = genie:Begin(bodyOn(side, 210, 151.2, 0.7, true, side == "RIGHT" and 0 or 1920 - 151.2, 210), "Close")
        local g = run.glow
        local peak, at, rises, last, up = 0, 0, 0, 0, false
        for when = 0, run.clear, 0.002 do
          run:Draw(when)
          local a = g.texture:IsShown() and alpha(g.texture) or 0
          if a > peak then peak, at = a, when end
          if a > last + 1e-9 and not up then rises, up = rises + 1, true end
          if a < last - 1e-9 then up = false end
          last = a
        end
        assert.are.equal(1, rises, side .. " once")
        assert.is_true(peak > 0.3)
        assert.is_true(math.abs(run:te(at) - DARK.Close.Genie.Suck[2]) < 0.06, "as the last enters " .. at)
        run:Draw(at)
        local l, r, b, tp = bounds(g.texture)
        local x = (run.target.l + run.target.r) / 2
        if side == "LEFT" then x = 2 * run.axis - x end
        local y = (run.target.b + run.target.t) / 2
        local _, _, u, v = sample(g.texture, x, y)
        assert.is_true(near(u, 0.5, 1e-6) and near(v, 0.5, 1e-6), side .. " centred on the icon, its art cut to match")
        local rl, rr = run.xl, run.xr
        if side == "LEFT" then rl, rr = 2 * run.axis - run.xr, 2 * run.axis - run.xl end
        assert.is_true(l >= rl - 1e-6 and r <= rr + 1e-6 and b >= run.yb - 1e-6 and tp <= run.yt + 1e-6)
        run:Release()
      end
    end)

    it("keeps the dark close inside its cost, the room and TRAVEL_SPEED, every part fading at most 0.35 a frame at 60 "
      .. "and 30 a second, ClearTime an upper bound", function()
      darkTheme()
      assert.is_true(genie.CLOSE_MOST < 164, genie.CLOSE_MOST)
      local most = 0
      local report = {}
      for _, size in ipairs({ { 1000, 458, 1, false }, { 210, 151.2, 0.7, true }, { 3000, 2000, 1, false } }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          local panel = bodyOn(side, size[1], size[2], size[3], size[4])
          local run = genie:Begin(panel, "Close")
          assert.is_true(#run.taken <= genie.CLOSE_MOST)
          assert.is_true(run.clear <= genie:ClearTime("Close", panel) + 1e-9)
          for when = 0, run.clear, 0.01 do
            run:Draw(when)
            local n = 0
            for _, t in ipairs(run.taken) do if t:IsShown() then n = n + 1 end end
            most = math.max(most, n)
            inside(run, side .. " " .. size[2] .. " " .. when)
          end
          corneredSpeed(run, 0, run.clear, 0.0005, size[3], side .. " " .. size[2])
          run:Release()
          if size[1] < 2000 then
            for _, fps in ipairs({ 60, 30 }) do
              local worst = 0
              for offset = 0, 0.9, 0.1 do
                run = genie:Begin(panel, "Close")
                local own, lum = run:owns()
                local was = {}
                for when = offset / fps, run.clear + 1 / fps, 1 / fps do
                  run:Draw(when)
                  for _, t in ipairs(run.taken) do
                    local a, l = across(t)
                    local before = was[t] or {}
                    for i = 1, 11 do
                      a[i] = t:IsShown() and a[i] / math.max(own[t] or 1, 1e-9) or 0
                      l[i] = t:IsShown() and a[i] * l[i] / math.max(lum[t] or 1, 1e-9) or 0
                      local d = math.max(math.abs(a[i] - (before[i] or 0)), math.abs(l[i] - (before[11 + i] or 0)))
                      worst = math.max(worst, d)
                      assert.is_true(d <= 0.35 + 1e-9, string.format("%s %s %d fps %s at %.4f: %.3f", size[2], side, fps,
                        tostring(t:GetTexture()), when, d))
                    end
                    for i = 1, 11 do a[11 + i] = l[i] end
                    was[t] = a
                  end
                end
                run:Release()
              end
              table.insert(report, string.format("%s %s %d: %.3f", size[2], side, fps, worst))
            end
          end
        end
      end
      print(string.format("dark close: most %d textures at once; largest steps %s", most, table.concat(report, "; ")))
      assert.is_true(most < 164)
    end)

    it("keeps the dark close in the room on the screen: a full bag on either side, small bags at each screen edge",
      function()
      darkTheme()
      local SW, SH = 1920, 1200
      local panels = {}
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        table.insert(panels, bodyOn(side, SH, 458, 1, false, side == "LEFT" and 0 or SW - 458, SH))
        for _, at in ipairs({ { 0, SH }, { SW - 151.2, SH }, { 0, 210 }, { SW - 151.2, 210 } }) do
          table.insert(panels, bodyOn(side, 210, 151.2, 0.7, true, at[1], at[2]))
        end
      end
      for n, panel in ipairs(panels) do
        local run = genie:Begin(panel, "Close")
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
  end)

  describe("the bug review's cases", function()
    local function full()
      return bodyOn("RIGHT", 1200, 458, 1, false, 1920 - 458, 1200)
    end

    it("keeps a hopping icon on a moving Dock within TRAVEL_SPEED, still hopping: the launch over the Dock still "
      .. "rising, the slot's bounce over the Dock falling; the shipped hops as they were", function()
      local function open(height, dock, launch)
        local s = copy(SHIPPED)
        s.Open.Dock.Height, s.Open.Dock.Time = height, dock
        s.Open.Launch = { Time = launch, Hops = 2, Height = 2000 }
        return s
      end
      local function close(height, slot, fade)
        local s = copy(SHIPPED)
        s.Close.Dock.Height = height
        s.Close.Slot = { Time = slot, Hop = 2000 }
        s.Close.Fade = { Time = fade }
        return s
      end
      for n, case in ipairs({
        { "Open", open(300, { 0, 0.15 }, { 0.12, 0.42 }) },
        { "Open", open(500, { 0, 0.15 }, { 0.14, 0.44 }) },
        { "Close", close(300, { 1.0, 1.3 }, { 1.05, 1.3 }) },
        { "Close", close(500, { 1.0, 1.3 }, { 1.0, 1.24 }) },
      }) do
        local phase, s = case[1], case[2]
        assert.are.same({}, genie:Check(s, MACOS), n)
        theme(s)
        local run = genie:Begin(full(), phase)
        local h = phase == "Open" and run.launch.hops[1].h or run.slotHop.h
        assert.is_true(h > 1, n .. " still hops: " .. h)
        if phase == "Open" then
          corneredSpeed(run, 0, 0.5, 0.0005, 1, n .. " open")
        else
          corneredSpeed(run, run:after(0.9), run.clear, 0.0005, 1, n .. " close")
        end
        run:Release()
      end
      shipped()
      local run = genie:Begin(full(), "Open")
      assert.is_true(near(run.launch.hops[1].h, 26.4, 1e-6) and near(run.launch.hops[2].h, 11.88, 1e-6))
      run:Release()
      run = genie:Begin(full(), "Close")
      assert.is_true(near(run.slotHop.h, 10, 1e-6))
      run:Release()
    end)

    it("holds a tall Dock falling over a short Fade within TRAVEL_SPEED", function()
      local s = copy(SHIPPED)
      s.Close.Dock.Height = 700
      s.Close.Fade = { Time = { 1.22, 1.46 } }
      s.Close.Slot = nil
      assert.are.same({}, genie:Check(s, MACOS))
      theme(s)
      local run = genie:Begin(full(), "Close")
      corneredSpeed(run, run:after(1.2), run.clear, 0.0005, 1, "fall")
      run:Release()
    end)

    it("keeps the frame's side bands on the sheet's edges as it bends and pours: no gap where the title bar's band "
      .. "ends, full and small, on both sides", function()
      for _, small in ipairs({ false, true }) do
        for _, side in ipairs({ "RIGHT", "LEFT" }) do
          local run = genie:Begin(panelOn(side, 1, nil, small), "Close")
          local S = run.sheet
          local worst = 0
          for when = TEST.Close.Genie.Bend[1], TEST.Close.Genie.Suck[2], 0.01 do
            run:Draw(when)
            for _, q in ipairs(run.frame.pieces) do
              local drawn = points(q.texture)
              for _, c in ipairs(q) do
                for col, x in pairs({ [0] = L, [S.cols] = L + 400 }) do
                  if near(c.x, x, 1e-9) and c.y < T - 1e-9 and c.y > T - 600 + 1e-9 then
                    local j = 0
                    while S.ys[j + 1] > c.y do j = j + 1 end
                    local ax, ay = run:warp(S.verts[j][col].x, S.verts[j][col].y, when)
                    local bx, by = run:warp(S.verts[j + 1][col].x, S.verts[j + 1][col].y, when)
                    if side == "LEFT" then ax, bx = 2 * run.axis - ax, 2 * run.axis - bx end
                    for _, p in ipairs(drawn) do
                      if near(p.u, c.u, 1e-9) and near(p.v, c.v, 1e-9) then
                        local d = math.abs((bx - ax) * (p[2] - ay) - (by - ay) * (p[1] - ax)) / math.max(math.sqrt((bx
                          - ax) ^ 2 + (by - ay) ^ 2), 1e-12)
                        worst = math.max(worst, d)
                      end
                    end
                  end
                end
              end
            end
          end
          assert.is_true(worst < 1e-6, string.format("%s %s: %.4f off the sheet's edge", side, tostring(small), worst))
          run:Release()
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
          local run = genie:Begin(panel, phase)
          run:Draw(phase == "Open" and TEST.Open.Reveal[1] or TEST.Close.Sheet.In[2])
          fromFill(run, phase == "Open" and texturesOf(run.window.cells) or texturesOf(run.sheet.cells), fl, ft, 200, side .. " " .. phase)
          run:Release()
        end
      end
      -- MacOS - Dark's close: the same sheet, its own art and Tile.
      UseNextTheme({ Palette = DARK_THEME.Palette, Textures = DARK_THEME.Textures,
        Panel = { Fill = FILL, Genie = copy(DARK) } })
      for _, side in ipairs({ "LEFT", "RIGHT" }) do
        local panel = panelOn(side)
        local fl, ft = side == "LEFT" and L - 37 or L + 3, T - 5
        panel.FillRect = function() return fl, ft, 400 + 40, 600 end
        local run = genie:Begin(panel, "Close")
        run:Draw(DARK.Close.Sheet.In[2])
        fromFill(run, texturesOf(run.sheet.cells), fl, ft, DARK.Close.Sheet.Tile, side .. " Dark Close")
        run:Release()
      end
    end)

    it("keeps the body's own corner without a FillRect, or with one that has no rect yet", function()
      for _, side in ipairs({ "LEFT", "RIGHT" }) do
        local panel = panelOn(side)
        panel.FillRect = function() return nil end
        local run = genie:Begin(panel, "Open")
        run:Draw(TEST.Open.Reveal[1])
        fromFill(run, texturesOf(run.window.cells), L, T, 200, side .. " nil")
        run:Release()
      end
    end)
  end)

  describe("runs", function()
    it("lingers on the layer's driver until its last part has gone, then stops it", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = genie:Begin(panelOn(), phase)
        run:Linger(0.3)
        assert.is_true(genie.living[run] == true)
        for _ = 1, math.ceil((run.clear - 0.3) / 0.01) + 2 do step(0.01) end
        assert.is_true(run.released)
        assert.is_nil(driver():GetScript("OnUpdate"))
      end
    end)

    it("gives every texture back to the pool on Release, once", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = genie:Begin(panelOn(), phase)
        local n = #run.taken
        local before = #genie.pool
        run:Draw(0.7)
        run:Release()
        assert.are.equal(before + n, #genie.pool)
        run:Release()
        assert.are.equal(before + n, #genie.pool)
      end
    end)

    it("hands a pooled texture out with no gradient, texture coordinates, corners or draw layer left from its last run",
      function()
      for _, first in ipairs({ "Open", "Close" }) do
        local run = genie:Begin(panelOn(), first)
        run:Draw(0.8)
        run:Release()
        for _, phase in ipairs({ "Open", "Close" }) do
          local nxt = genie:Begin(panelOn(), phase)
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
      s.Close.Dock.Color = "NoSuchColor"
      theme(s)
      local function out()
        local pooled, n = {}, 0
        for _, t in ipairs(genie.pool) do pooled[t] = true end
        for _, r in ipairs({ genie:Layer():GetRegions() }) do
          if not pooled[r] then n = n + 1 end
        end
        return n
      end
      local before = out()
      assert.is_false(pcall(genie.Begin, genie, panelOn(), "Close"))
      assert.are.equal(before, out())
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = genie:Begin(panel, "Close")
      run:Linger(0.3)
      local other = genie:Begin(panelOn(), "Close")
      other:Linger(0.3)
      genie:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(genie.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      genie.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = genie:Begin(panelOn(), "Close")
      local good = genie:Begin(panelOn(), "Close")
      bad:Linger(0.3)
      good:Linger(0.3)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(genie.living[good] == true)
      genie.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = genie:Begin(panelOn(), "Close")
      run:Linger(0.3)
      genie:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)
end)
