-- glaze_spec.lua -- ns.Glaze (themes/next/Glaze.lua): a Next theme's panel opening as an Aero glass window zooming up
-- from the taskbar (a glass taskbar rising along the room's bottom, a glossy taskbar button lighting with the hot-track
-- glow and pulsing as if clicked, a small live thumbnail of the window popping up above it, then zooming up into the
-- window with the Aero fade-and-scale and landing exactly on the body; a diagonal specular glint sweeping across the glass
-- once landed, sparkles twinkling at the frame's corners as it passes); and closing in a Flip 3D tilt (the window, a
-- sheet of cells in its glass frame, turning in true perspective about a vertical axis into the front slot of a cascading
-- stack of ghost glass windows fading in behind it, then sliding back through the stack to its rear slot while the
-- ghosts step forward, then the whole stack fading away) (Panel.Glaze; the Aero Glass theme).
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Glaze.lua"))("BetterBags-Themes", ns)
local glaze = ns.Glaze

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

-- The shipped numbers: the Aero Glass theme's own Panel.Glaze (themes/next/AeroGlass.lua), with its palette and art.
local AERO
assert(loadfile(THEMES .. "themes/next/AeroGlass.lua"))("BetterBags-Themes",
  { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\", RegisterNextTheme = function(t) AERO = t end })
local SHIPPED = AERO.Panel.Glaze
local PALETTE, TEXTURES = AERO.Palette, AERO.Textures
local FILL = { Texture = "AeroGlassBody", HorizTile = true, VertTile = true }

-- The test glaze: the shipped numbers with the body's art tiled every 200 (not 256), so a test of where the art lies
-- sees the tile.
local TEST = copy(SHIPPED)
TEST.Open.Window.Tile, TEST.Close.Sheet.Tile = 200, 200

-- The body: left 1000, top 900, 400 x 600 (to 300).
local L, T = 1000, 900
local LAYER_ORDER = { BACKGROUND = 1, BORDER = 2, ARTWORK = 3, OVERLAY = 4 }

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

local function luma(r, g, b)
  return (r + g + b) / 3
end

-- A texture's strength (alpha) and light (luma of its colour) at 11 points across its gradient, else flat.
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

-- Each vertex slot's alpha and light as the client draws a gradient (HORIZONTAL the first colour on UL and LL;
-- VERTICAL the first at the bottom, LL and LR), else the vertex colour's.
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

-- Barycentric weights of x, y in a texture's drawn triangles: the slots and weights, or nil outside.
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

describe("ns.Glaze", function()
  local savedRandom

  local function theme(spec, palette)
    UseNextTheme({ Palette = palette or PALETTE, Textures = TEXTURES, Panel = { Fill = FILL, Glaze = spec } })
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
    return glaze:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded(start)
    local seed = start or 11
    glaze.Random = function()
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
        string.format("%s %s at %.3f, %.3f", what, tostring(t:GetTexture()), p[1], p[2]))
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
        assert.is_true(bothRound(t), what .. " " .. tostring(t:GetTexture()))
      end
    end
  end

  -- Every corner of every shown quad of a run within TRAVEL_SPEED (scaled) between draws dt apart, followed by its
  -- texture coordinates to whichever slot it is drawn in.
  local function corneredSpeed(run, from, to, dt, scale, what)
    local most = glaze.TRAVEL_SPEED * scale * dt + 1e-6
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
          was[t] = area(t) > 1e-6 and c or nil
        else
          was[t] = nil
        end
      end
    end
  end

  -- What the screen shows at x, y: the run's shown quads painted in their draw order (layer, sublevel), each its
  -- strength and light there (art taken as flat): the coverage and light on a black screen.
  local function composite(run, x, y, order)
    local list = {}
    for n, t in ipairs(run.taken) do
      if t:IsShown() then
        local layer, sub = t:GetDrawLayer()
        if order and order[t] then layer, sub = order[t][1], order[t][2] end
        table.insert(list, { t = t, k = LAYER_ORDER[layer] * 100 + (sub or 0), n = n })
      end
    end
    table.sort(list, function(a, b) if a.k ~= b.k then return a.k < b.k end return a.n < b.n end)
    local cover, light = 0, 0
    for _, e in ipairs(list) do
      local a, l = sample(e.t, x, y)
      if a then
        cover = a + cover * (1 - a)
        light = a * l + light * (1 - a)
      end
    end
    return cover, light
  end

  before_each(function()
    savedRandom = glaze.Random
    seeded()
    glaze:Init()
    theme(copy(TEST))
  end)

  after_each(function()
    glaze:Init()
    glaze.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Glaze.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Glaze)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive, after those loaded before it", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Glaze.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Glaze }, with.PanelEngines)
    end)

    it("keeps the family's contract", function()
      assert.are.equal(0.95, glaze.BUDGET)
      assert.are.equal(0.03, glaze.MIN_SPAN)
      assert.are.equal(0.12, glaze.FADE_TIME)
      assert.are.equal(0.15, glaze.PANEL_FADE)
      assert.are.equal(5000, glaze.TRAVEL_SPEED)
      for _, name in ipairs({ "Init", "Random", "Spec", "Opens", "Closes", "OpenLock", "OpenTime", "CloseTime",
        "ClearTime", "Layer", "Begin", "ReleasePanel", "Step", "Check" }) do
        assert.are.equal("function", type(glaze[name]), name)
      end
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = glaze:Begin(panelOn(), phase)
        for _, name in ipairs({ "Draw", "Unfold", "Raise", "Linger", "Release" }) do
          assert.are.equal("function", type(run[name]), name)
        end
        assert.are.equal("table", type(run.taken))
        run:Release()
      end
    end)
  end)

  describe("Check", function()
    -- BetterBags' theme check (sonata/next.lua, line 543: "a Layout or Pieces") reads every key named Frame anywhere in
    -- a theme as one of its own frame specs, so a Glaze part named Frame fails it on every client.
    it("names no part Frame, which BetterBags' theme check reads as its own frame spec", function()
      local function walk(t, path)
        for k, v in pairs(t) do
          assert.are_not.equal("Frame", k, "at " .. path)
          if type(v) == "table" then walk(v, path .. "." .. tostring(k)) end
        end
      end
      walk(SHIPPED, "Panel.Glaze")
      for _, phase in ipairs({ "Open", "Close" }) do
        assert.is_nil(glaze[phase:upper() .. "_KEYS"].Frame, phase)
      end
    end)

    it("finds nothing wrong with the test glaze, or the shipped numbers", function()
      assert.are.same({}, glaze:Check(copy(TEST), AERO))
      assert.are.same({}, glaze:Check(copy(SHIPPED), AERO))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(TEST)
      s.Open.Taskbar.Colour = "White"
      s.Close.Tilt.Depth = 3
      s.Close.Stack = 4
      s.Open.Glint = "yes"
      s.Open.Chrome.Full.Left = { Out = 0, Width = 4 }
      s.Open.Chrome.Small.Top.Size = 3
      local problems = glaze:Check(s, AERO)
      assert.is_true(has(problems, "Panel.Glaze.Open.Taskbar.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Glaze.Close.Tilt.Depth: no such part"))
      assert.is_true(has(problems, "Panel.Glaze.Close.Stack: a table"))
      assert.is_true(has(problems, "Panel.Glaze.Open.Glint: a table"))
      assert.is_true(has(problems, "Panel.Glaze.Open.Chrome.Full.Left: no such part"))
      assert.is_true(has(problems, "Panel.Glaze.Open.Chrome.Small.Top.Size: no such part"))
      assert.are.same({ "Panel.Glaze: a table" }, glaze:Check(4))
    end)

    it("needs a Reveal inside the bank's second, a Hide, the panel faded out by it, Away long and after Reveal, the "
      .. "panel's own fades at least PANEL_FADE", function()
      local s = copy(TEST)
      s.Open.Reveal = { 0.8, 1.0 }
      s.Close.Vanish = { 0.12, 0.4 }
      s.Open.Away = { 0.9, 0.95 }
      local problems = glaze:Check(s, AERO)
      assert.is_true(has(problems, "Panel.Glaze.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Glaze.Close.Vanish: ends by Hide"))
      assert.is_true(has(problems, "Panel.Glaze.Open.Away: from no earlier than Reveal's end"))
      assert.is_true(has(problems, "Panel.Glaze.Open.Away: at least 0.12 long"))
      s = copy(TEST)
      s.Open.Reveal, s.Close.Vanish = { 0.7, 0.8 }, { 0.17, 0.27 }
      problems = glaze:Check(s, AERO)
      assert.is_true(has(problems, "Panel.Glaze.Open.Reveal: at least 0.15 long"))
      assert.is_true(has(problems, "Panel.Glaze.Close.Vanish: at least 0.15 long"))
      s = copy(TEST)
      s.Close.Hide = nil
      s.Open.Away = nil
      problems = glaze:Check(s, AERO)
      assert.is_true(has(problems, "Panel.Glaze.Close.Hide: more than nothing"))
      assert.is_true(has(problems, "Panel.Glaze.Open.Away: two numbers from 0, the first earlier"))
    end)

    it("orders the open: the button from the taskbar's start, the thumb from the button's, the zoom from the thumb's "
      .. "end, the window landed by Reveal's start, the glint once it has landed", function()
      local s = copy(TEST)
      s.Open.Button.Time = { 0.01, 0.2 }
      s.Open.Taskbar.Time = { 0.02, 0.22 }
      s.Open.Thumb.Time = { 0.1, 0.34 }
      s.Open.Zoom.Time = { 0.32, 0.66 }
      s.Open.Glint.Time = { 0.6, 1.1 }
      local problems = glaze:Check(s, AERO)
      assert.is_true(has(problems, "Panel.Glaze.Open.Button.Time: from the taskbar's start"))
      assert.is_true(has(problems, "Panel.Glaze.Open.Thumb.Time: from FADE_TIME after the button's start"))
      assert.is_true(has(problems, "Panel.Glaze.Open.Zoom.Time: from the thumb's end"))
      assert.is_true(has(problems, "Panel.Glaze.Open.Zoom.Time: landed by Reveal's start"))
      assert.is_true(has(problems, "Panel.Glaze.Open.Glint.Time: from FADE_TIME after the zoom's end and Reveal's start"))
    end)

    it("never lights the glint over what is not there yet: it comes up over FADE_TIME before its Time, so its Time "
      .. "starts FADE_TIME after the window has landed and the panel begun to show (review 3, 4)", function()
      local s = copy(TEST)
      s.Open.Glint.Time = { s.Open.Zoom.Time[2], s.Open.Zoom.Time[2] + 0.6 }
      assert.is_true(has(glaze:Check(s, AERO), "Panel.Glaze.Open.Glint.Time: from FADE_TIME after the zoom's end and "
        .. "Reveal's start"))
      s.Open.Glint.Time = { s.Open.Zoom.Time[2] + glaze.FADE_TIME, s.Open.Zoom.Time[2] + 0.7 }
      assert.is_false(has(glaze:Check(s, AERO), "Panel.Glaze.Open.Glint.Time"))
      -- Both must have happened: a zoom ending before Reveal starts, the glint after the zoom but before Reveal.
      s = copy(TEST)
      s.Open.Zoom.Time, s.Open.Reveal = { 0.34, 0.5 }, { 0.6, 0.8 }
      s.Open.Glint.Time = { 0.65, 1.2 }
      assert.is_true(has(glaze:Check(s, AERO), "Panel.Glaze.Open.Glint.Time: from FADE_TIME after the zoom's end and "
        .. "Reveal's start"))
      s.Open.Glint.Time = { 0.72, 1.2 }
      assert.is_false(has(glaze:Check(s, AERO), "Panel.Glaze.Open.Glint.Time"))
      assert.is_true(has(glaze:Check({ Open = { Reveal = { 0.3, 0.6 }, Glint = { Texture = "AeroGlassSweep",
        Time = { 0.2, 0.6 } } } }, AERO), "Panel.Glaze.Open.Glint.Time: from FADE_TIME after"))
      -- No zoom: a glint over a panel that has not begun to show.
      local only = { Open = { Reveal = { 0.3, 0.6 }, Glint = { Texture = "AeroGlassSweep", Time = { 0, 0.4 } } } }
      assert.is_true(has(glaze:Check(only, AERO), "Panel.Glaze.Open.Glint.Time: from FADE_TIME after the zoom's end and "
        .. "Reveal's start"))
      -- The shipped glint is dark until then.
      local sh = copy(SHIPPED)
      assert.are.same({}, glaze:Check(sh, AERO))
      theme(sh)
      local run = glaze:Begin(panelOn(), "Open")
      for when = 0, math.max(sh.Open.Zoom.Time[2], sh.Open.Reveal[1]), 0.005 do
        run:Draw(when)
        assert.is_false(run.glint.texture:IsShown() and alpha(run.glint.texture) > 0, string.format("lit at %.3f", when))
      end
      run:Release()
    end)

    it("holds every eased growth to PANEL_FADE or more, every fade to FADE_TIME, the glint long enough to sweep "
      .. "gently", function()
      local s = copy(TEST)
      s.Open.Taskbar.Time = { 0, 0.1 }
      s.Open.Button.Time = { 0.04, 0.16 }
      s.Open.Thumb.Time = { 0.16, 0.24 }
      s.Open.Zoom.Time = { 0.34, 0.44 }
      s.Open.Glint.Time = { 0.64, 0.84 }
      s.Close.Tilt.Time = { 0.27, 0.35 }
      s.Close.Stack.Time = { 0.3, 0.35 }
      s.Close.Flip.Time = { 0.6, 0.8 }
      s.Close.Fade.Time = { 1.0, 1.2 }
      s.Close.Sheet.In = { 0, 0.05 }
      local problems = glaze:Check(s, AERO)
      assert.is_true(has(problems, "Panel.Glaze.Open.Taskbar.Time: at least 0.15 long"))
      assert.is_true(has(problems, "Panel.Glaze.Open.Button.Time: at least 0.15 long"))
      assert.is_true(has(problems, "Panel.Glaze.Open.Thumb.Time: at least 0.15 long"))
      assert.is_true(has(problems, "Panel.Glaze.Open.Zoom.Time: at least 0.15 long"))
      assert.is_true(has(problems, "Panel.Glaze.Open.Glint.Time: at least " .. glaze.GLINT_LEAST .. " long"))
      assert.is_true(has(problems, "Panel.Glaze.Close.Tilt.Time: at least 0.15 long"))
      assert.is_true(has(problems, "Panel.Glaze.Close.Stack.Time: at least 0.12 long"))
      assert.is_true(has(problems, "Panel.Glaze.Close.Flip.Time: at least 0.3 long"))
      assert.is_true(has(problems, "Panel.Glaze.Close.Fade.Time: at least 0.24 long"))
      assert.is_true(has(problems, "Panel.Glaze.Close.Sheet.In: at least 0.12 long"))
    end)

    it("orders the close: the sheet up by Vanish's start, nothing moved before Vanish's end, the flip once the stack "
      .. "is up and the window in front, the fade from the flip's start to its end or later", function()
      local s = copy(TEST)
      s.Close.Sheet.In = { 0, 0.2 }
      s.Close.Tilt.Time = { 0.2, 0.6 }
      s.Close.Flip.Time = { 0.55, 1.0 }
      s.Close.Stack.Time = { 0.3, 0.7 }
      s.Close.Fade.Time = { 0.5, 0.9 }
      local problems = glaze:Check(s, AERO)
      assert.is_true(has(problems, "Panel.Glaze.Close.Sheet.In: up by Vanish's start"))
      assert.is_true(has(problems, "Panel.Glaze.Close.Tilt.Time: from Vanish's end"))
      assert.is_true(has(problems, "Panel.Glaze.Close.Flip.Time: from the tilt's end"))
      assert.is_true(has(problems, "Panel.Glaze.Close.Flip.Time: from the stack's end"))
      assert.is_true(has(problems, "Panel.Glaze.Close.Fade.Time: from the flip's start"))
      assert.is_true(has(problems, "Panel.Glaze.Close.Fade.Time: to the flip's end or later"))
      s = copy(TEST)
      s.Close.Flip, s.Close.Stack = nil, nil
      s.Close.Fade.Time = { 0.4, 0.8 }
      assert.is_true(has(glaze:Check(s, AERO), "Panel.Glaze.Close.Fade.Time: from the tilt's end"))
    end)

    it("needs what a run needs of each part, and art for every part it draws", function()
      local s = copy(TEST)
      s.Open.Taskbar.Height = nil
      s.Open.Button.Hot = nil
      s.Open.Thumb.Width = nil
      s.Open.Zoom.Time = nil
      s.Open.Window.Texture = nil
      s.Open.Chrome.Slice = nil
      s.Open.Glint.Time = nil
      s.Open.Sparkles.Life = nil
      s.Close.Sheet.Cell = nil
      s.Close.Tilt.Angle = nil
      s.Close.Stack.Count = nil
      s.Close.Flip.Time = nil
      s.Close.Fade.Time = nil
      s.Close.Chrome.Texture = nil
      local problems = glaze:Check(s, AERO)
      for _, path in ipairs({ "Open.Taskbar.Height", "Open.Button.Hot", "Open.Thumb.Width", "Open.Zoom.Time",
        "Open.Window.Texture", "Open.Chrome.Slice", "Open.Glint.Time", "Open.Sparkles.Life", "Close.Sheet.Cell",
        "Close.Tilt.Angle", "Close.Stack.Count", "Close.Flip.Time", "Close.Fade.Time", "Close.Chrome.Texture" }) do
        assert.is_true(has(problems, "Panel.Glaze." .. path .. ": "), path)
      end
    end)

    it("refuses what the runtime cannot run: counts, shares, slices, bands, angles out of range", function()
      local s = copy(TEST)
      s.Open.Taskbar.Height = 0
      s.Open.Button.Width = -2
      s.Open.Thumb.Width = 0
      s.Open.Window.Cell = 0
      s.Open.Chrome.Slice = { 12, 12, 28 }
      s.Open.Chrome.Canvas = 0
      s.Open.Chrome.Full.Inner = { Out = 0, Width = -1 }
      s.Open.Chrome.Small.Top = { Width = 4 }
      s.Open.Glint.Angle = 120
      s.Open.Glint.Soft = 0.3
      s.Open.Sparkles.Count = 5
      s.Open.Sparkles.Size = 0
      s.Close.Sheet.Cell = 0
      s.Close.Tilt.Angle = 70
      s.Close.Stack.Count = 4
      s.Close.Stack.Alpha = 1.5
      s.Close.Chrome.Slice = { 200, 100, 28, 12 }
      local problems = glaze:Check(s, AERO)
      for _, path in ipairs({ "Open.Taskbar.Height", "Open.Button.Width", "Open.Thumb.Width", "Open.Window.Cell",
        "Open.Chrome.Slice", "Open.Chrome.Canvas", "Open.Chrome.Full.Inner.Width", "Open.Chrome.Small.Top.Out",
        "Open.Glint.Angle", "Open.Glint.Soft", "Open.Sparkles.Count", "Open.Sparkles.Size", "Close.Sheet.Cell",
        "Close.Tilt.Angle", "Close.Stack.Count", "Close.Stack.Alpha", "Close.Chrome.Slice" }) do
        assert.is_true(has(problems, "Panel.Glaze." .. path .. ": "), path)
      end
      s = copy(TEST)
      s.Open.Sparkles.Count, s.Close.Stack.Count, s.Close.Tilt.Angle = 0, 0, 0
      assert.are.same({}, glaze:Check(s, AERO))
    end)

    it("names a colour or texture its theme does not have, every one a part names", function()
      local s = copy(TEST)
      s.Open.Button.Hot, s.Open.Button.Glow = "NoHot", "Nope"
      s.Open.Chrome.Texture = "NoWindow"
      s.Close.Stack.Texture = "NoGhost"
      s.Open.Sparkles.Color = "Nope2"
      local problems = glaze:Check(s, AERO)
      for _, want in ipairs({ "Open.Button.Hot: no texture named NoHot", "Open.Button.Glow: no color named Nope",
        "Open.Chrome.Texture: no texture named NoWindow", "Close.Stack.Texture: no texture named NoGhost",
        "Open.Sparkles.Color: no color named Nope2" }) do
        assert.is_true(has(problems, "Panel.Glaze." .. want), want)
      end
      s = copy(TEST)
      s.Open.Glint.Color, s.Open.Taskbar.Texture = { 1, 0, 0, 1 }, "Interface\\t.png"
      assert.are.same({}, glaze:Check(s, AERO))
      assert.is_true(has(glaze:Check(copy(SHIPPED), { Palette = {}, Textures = {} }),
        "Panel.Glaze.Open.Taskbar.Texture: no texture named AeroGlassTaskbar"))
      s = copy(TEST)
      s.Open.Sparkles.Color = "Nope"
      theme(s)
      assert.is_false(pcall(glaze.Begin, glaze, panelOn(), "Open"))
    end)

    it("names a colour or texture as BetterBags resolves it: the theme's own, else what it inherits from Default",
      function()
      local raw = { Palette = {}, Textures = {} }
      local only = { Open = { Reveal = { 0.64, 0.8 }, Away = { 0.8, 1.0 },
        Taskbar = { Texture = "Glow", Color = "White", Height = 40, Time = { 0, 0.3 } } } }
      local problems = glaze:Check(only, raw)
      assert.is_false(has(problems, "Open.Taskbar.Color"))
      assert.is_false(has(problems, "Open.Taskbar.Texture"))
      only.Open.Taskbar.Color = "NoSuchColour"
      assert.is_true(has(glaze:Check(only, raw), "Panel.Glaze.Open.Taskbar.Color: no color named NoSuchColour"))
    end)

    it("takes fewer textures than the cost ceiling for any data Check takes, by construction: the open under 100, the "
      .. "close under 164", function()
      assert.is_true(glaze.OPEN_MOST < 100, glaze.OPEN_MOST)
      assert.is_true(glaze.CLOSE_MOST < 164, glaze.CLOSE_MOST)
      local s = copy(SHIPPED)
      s.Open.Sparkles.Count, s.Close.Stack.Count = glaze.MAX_SPARKLES, glaze.MAX_GHOSTS
      s.Open.Window.Cell, s.Close.Sheet.Cell = 5, 5
      assert.are.same({}, glaze:Check(s, AERO))
      theme(s)
      for _, size in ipairs({ { 800, 900, 0.75 }, { 1000, 458, 1 }, { 210, 151.2, 0.7 }, { 1400, 2000, 1 },
        { 1000, 30, 1 }, { 30, 1000, 1 }, { 600, 400, 1 } }) do
        for _, small in ipairs({ false, true }) do
          for _, phase in ipairs({ "Open", "Close" }) do
            local run = glaze:Begin(bodyOn("RIGHT", size[1] * size[3], size[2] * size[3], size[3], small), phase)
            local cap = phase == "Open" and glaze.OPEN_MOST or glaze.CLOSE_MOST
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
    end)

    it("needs the part each part belongs to", function()
      local s = copy(TEST)
      s.Open.Taskbar, s.Close.Sheet = nil, nil
      local problems = glaze:Check(s, AERO)
      for _, want in ipairs({ "Open.Button: needs Taskbar", "Close.Chrome: needs Sheet", "Close.Tilt: needs Sheet",
        "Close.Fade: needs Sheet" }) do
        assert.is_true(has(problems, "Panel.Glaze." .. want), want)
      end
      s = copy(TEST)
      s.Open.Button, s.Open.Glint, s.Close.Stack = nil, nil, nil
      problems = glaze:Check(s, AERO)
      for _, want in ipairs({ "Open.Thumb: needs Button", "Open.Sparkles: needs Glint", "Close.Flip: needs Stack" }) do
        assert.is_true(has(problems, "Panel.Glaze." .. want), want)
      end
      s = copy(TEST)
      s.Close.Tilt = nil
      problems = glaze:Check(s, AERO)
      for _, want in ipairs({ "Close.Stack: needs Tilt" }) do
        assert.is_true(has(problems, "Panel.Glaze." .. want), want)
      end
      s = copy(TEST)
      s.Open.Thumb, s.Open.Window = nil, nil
      problems = glaze:Check(s, AERO)
      for _, want in ipairs({ "Open.Zoom: needs Thumb", "Open.Chrome: needs Window" }) do
        assert.is_true(has(problems, "Panel.Glaze." .. want), want)
      end
      s = copy(TEST)
      s.Close.Fade = nil
      assert.is_true(has(glaze:Check(s, AERO), "Panel.Glaze.Close.Sheet: needs Fade"))
      assert.are.same({}, glaze:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3,
        Vanish = { 0, 0.3 } } }, AERO))
    end)

    it("needs every life long enough, and numbers that are finite", function()
      local s = copy(TEST)
      s.Open.Sparkles.Life = 0.1
      local problems = glaze:Check(s, AERO)
      assert.is_true(has(problems, "Panel.Glaze.Open.Sparkles.Life: at least 0.24 long"))
      s = copy(TEST)
      s.Open.Taskbar.Height = math.huge
      s.Close.Tilt.Angle = 0 / 0
      s.Close.Fade.Time = { 0.9, math.huge }
      s.Open.Chrome.Full.Top.Out = -math.huge
      problems = glaze:Check(s, AERO)
      for _, path in ipairs({ "Open.Taskbar.Height", "Close.Tilt.Angle", "Close.Fade.Time", "Open.Chrome.Full.Top.Out" }) do
        assert.is_true(has(problems, "Panel.Glaze." .. path), path)
      end
    end)

    it("lists in its key tables every key the shipped numbers give", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      each(SHIPPED, glaze.KEYS, "Glaze")
      each(SHIPPED.Open, glaze.OPEN_KEYS, "Open")
      each(SHIPPED.Close, glaze.CLOSE_KEYS, "Close")
      for _, phase in ipairs({ "Open", "Close" }) do
        for name, part in pairs(SHIPPED[phase]) do
          if type(part) == "table" and part[1] == nil then
            each(part, glaze.PART_KEYS[phase .. "." .. name], phase .. "." .. name)
          end
        end
      end
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(glaze:Spec())
      assert.is_false(glaze:Opens())
      assert.is_false(glaze:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.is_true(glaze:Opens() and glaze:Closes())
      assert.are.equal(0.8, glaze:OpenTime())
      assert.are.equal(0.8, glaze:OpenLock())
      assert.are.equal(0.27, glaze:CloseTime())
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
            local run = glaze:Begin(panel, phase)
            local bound = glaze:ClearTime(phase, panel)
            assert.is_true(run.clear <= bound + 1e-9, string.format("%s %s x %s: lingers %.3f past %.3f", phase,
              size[2], size[1], run.clear, bound))
            assert.is_true(bound <= run.clear + 1, string.format("%s %s: %.3f for %.3f", phase, size[2], bound,
              run.clear))
            if size[1] <= UIParent:GetHeight() and size[2] <= UIParent:GetWidth() then
              assert.is_true(run.clear <= glaze:ClearTime(phase) + 1e-9, phase .. " no body " .. size[2])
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
      assert.is_true(near(glaze:ClearTime("Open"), 0.5))
      assert.is_true(near(glaze:ClearTime("Close"), 0.3))
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels and Tangle's, taking no mouse", function()
      local layer = glaze:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(63, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = glaze:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(glaze:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("zooming up from the taskbar", function()
    it("shows the panel over its Reveal, none before", function()
      local run = glaze:Begin(panelOn(), "Open")
      local R = TEST.Open.Reveal
      assert.are.equal(0, run:Draw(R[1] - 0.01))
      assert.is_true(near(run:Draw((R[1] + R[2]) / 2), 0.5))
      assert.are.equal(1, run:Draw(R[2]))
      run:Release()
    end)

    it("raises a glass taskbar along the room's bottom, tiled seamlessly along it, soft at both ends, solid where the "
      .. "screen cuts it", function()
      local run = glaze:Begin(panelOn(), "Open")
      local Tb = TEST.Open.Taskbar
      local H = Tb.Height
      -- Rising: its top line climbs from the room's bottom over Time, its bottom on the room's bottom.
      local was = -1
      for when = Tb.Time[1], Tb.Time[2], 0.01 do
        run:Draw(when)
        local top = -math.huge
        for _, p in ipairs(run.taskbar.pieces) do
          if p.texture:IsShown() then
            for _, c in ipairs(corners(p.texture)) do
              top = math.max(top, c[2])
              assert.is_true(c[2] >= run.yb - 1e-6)
            end
          end
        end
        if top > -math.huge then
          assert.is_true(top >= was - 1e-6)
          was = top
        end
      end
      run:Draw(Tb.Time[2])
      for _, p in ipairs(run.taskbar.pieces) do
        for _, c in ipairs(corners(p.texture)) do was = math.max(was, c[2]) end
      end
      assert.is_true(near(was, run.yb + H, 1e-6))
      run:Draw(Tb.Time[2] + 0.05)
      -- Its pieces span the room's bottom from side to side, meeting, the art tiled along it by length (four of its
      -- heights a repeat: the art is 256 x 64).
      local xs = {}
      for _, p in ipairs(run.taskbar.pieces) do
        local c, uv = corners(p.texture), { p.texture:GetTexCoord() }
        for k = 1, 4 do
          assert.is_true(near(uv[2 * k - 1], (c[k][1] - run.xl) / (4 * H), 1e-6), "tiled by length")
          xs[#xs + 1] = c[k][1]
        end
      end
      table.sort(xs)
      assert.is_true(near(xs[1], run.xl) and near(xs[#xs], run.xr))
      -- Soft at both ends (a gradient from nothing at the room's edge), solid in the middle.
      local left, right = run.taskbar.pieces[1].texture, run.taskbar.pieces[3].texture
      assert.is_true(near(sample(left, run.xl + 0.01, run.yb + 5), 0, 0.02))
      assert.is_true(near(sample(right, run.xr - 0.01, run.yb + 5), 0, 0.02))
      assert.is_true(near(sample(run.taskbar.pieces[2].texture, (run.xl + run.xr) / 2, run.yb + 5), 1, 1e-6))
      run:Release()
      -- A full bag docked at the screen's right edge: solid to that edge, soft at its inner end.
      local SW = UIParent:GetWidth()
      run = glaze:Begin(bodyOn("RIGHT", UIParent:GetHeight(), 458, 1, false, SW - 458, UIParent:GetHeight()), "Open")
      run:Draw(Tb.Time[2] + 0.05)
      assert.is_true(near(run.xr, SW) and near(run.yb, 0))
      local hit = 0
      for _, p in ipairs(run.taskbar.pieces) do
        if p.texture:IsShown() then hit = math.max(hit, sample(p.texture, SW - 0.01, 5) or 0) end
      end
      assert.is_true(hit > 0.99, "solid at the screen's edge: " .. hit)
      run:Release()
      -- A small bag whose inner side is against the screen's left edge: solid to that edge.
      run = glaze:Begin(bodyOn("RIGHT", 210, 151.2, 0.7, true, 0, 600), "Open")
      run:Draw(Tb.Time[2] + 0.05)
      assert.is_true(near(run.xl, 0))
      hit = 0
      for _, p in ipairs(run.taskbar.pieces) do
        if p.texture:IsShown() then hit = math.max(hit, sample(p.texture, 0.01, run.yb + 5) or 0) end
      end
      assert.is_true(hit > 0.99, "solid at the screen's left edge: " .. hit)
      run:Release()
    end)

    it("lights a glossy button on the taskbar under the body's middle: it pops up, presses as if clicked, its hot "
      .. "glow flaring then resting", function()
      local run = glaze:Begin(panelOn(), "Open")
      local B = TEST.Open.Button
      run:Draw(B.Time[2])
      local x, y = middle(run.button.texture)
      assert.is_true(near(x, L + 200, 1e-6))
      assert.is_true(y > run.yb and y < run.yb + TEST.Open.Taskbar.Height)
      -- (its glow about it: centred across, over it up and down, the room's bottom cutting it: review 1's test)
      local hx = middle(run.button.hot)
      local hc = corners(run.button.hot)
      local hb, ht = math.huge, -math.huge
      for _, p in ipairs(hc) do hb, ht = math.min(hb, p[2]), math.max(ht, p[2]) end
      assert.is_true(near(hx, x, 1e-6) and hb <= y and ht >= y)
      -- Pressed at the thumb's start: smaller, the glow brightest; resting after.
      local press = TEST.Open.Thumb.Time[1]
      local _, _, sPress, _, _, hotPress = run:buttonAt(press)
      local _, _, sAfter, _, _, hotAfter = run:buttonAt(B.Time[2] + 0.1)
      -- (dipped PRESS_DIP under where its pop alone would be)
      assert.is_true(sPress < sAfter - 0.1, sPress .. " " .. sAfter)
      assert.is_true(hotPress > hotAfter + 0.2, hotPress .. " " .. hotAfter)
      assert.is_true(hotAfter > 0.3)
      run:Release()
    end)

    it("draws the hot glow its whole size about the button, full and small, the room cutting it with its art "
      .. "(review 1)", function()
      local s = shipped()
      for _, case in ipairs({ { 1000, 458, 1, false }, { 210, 151.2, 0.7, true } }) do
        local run = glaze:Begin(bodyOn("RIGHT", case[1], case[2], case[3], case[4]), "Open")
        for _, when in ipairs({ s.Open.Thumb.Time[1], s.Open.Button.Time[2] + 0.1 }) do
          run:Draw(when)
          local _, _, _, _, hot = run:buttonAt(when)
          local c = corners(run.button.hot)
          local l, r, b, t = math.huge, -math.huge, math.huge, -math.huge
          for _, p in ipairs(c) do l, r, b, t = math.min(l, p[1]), math.max(r, p[1]), math.min(b, p[2]), math.max(t, p[2]) end
          local bx, by = middle(run.button.texture)
          assert.is_true(near(r - l, hot, 1e-6), string.format("%s wide %.1f for %.1f", case[2], r - l, hot))
          assert.is_true(near(t, by + hot / 2, 1e-6), "its top")
          assert.is_true(near(b, math.max(run.yb, by - hot / 2), 1e-6), "cut at the room's bottom")
          -- (its art cut with it: the bottom edge's v where the cut falls)
          local uv = { run.button.hot:GetTexCoord() }
          local vmax = math.max(uv[2], uv[4], uv[6], uv[8])
          assert.is_true(near(vmax, (by + hot / 2 - b) / hot, 1e-6), "its art cut " .. vmax)
          assert.is_true(near((l + r) / 2, bx, 1e-6))
        end
        run:Release()
      end
      -- Cut sideways too (a narrow bag against a screen edge, both sides): wherever it is drawn, its art is the whole
      -- glow's there (u across from its left as drawn, mirrored on the left of the screen; v down from its top): at its
      -- drawn edges and its middle.
      local SW = UIParent:GetWidth()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local left = side == "RIGHT" and 0 or SW - 30
        local run = glaze:Begin(bodyOn(side, 300, 30, 1, true, left, 400), "Open")
        local when = s.Open.Thumb.Time[1]
        run:Draw(when)
        local _, _, _, _, hot = run:buttonAt(when)
        local bx, by = middle(run.button.texture)
        local c = corners(run.button.hot)
        local l, r, b, t = math.huge, -math.huge, math.huge, -math.huge
        for _, p in ipairs(c) do l, r, b, t = math.min(l, p[1]), math.max(r, p[1]), math.min(b, p[2]), math.max(t, p[2]) end
        assert.is_true(r - l < hot - 1, side .. " cut sideways " .. (r - l) .. " of " .. hot)
        local fl, ft = bx - hot / 2, by + hot / 2
        for _, p in ipairs({ { l + 0.01, (b + t) / 2 }, { r - 0.01, (b + t) / 2 }, { bx, by }, { (l + r) / 2, b + 0.01 },
          { (l + r) / 2, t - 0.01 } }) do
          local _, _, u, v = sample(run.button.hot, p[1], p[2])
          local want = (p[1] - fl) / hot
          if side == "LEFT" then want = 1 - want end
          assert.is_true(near(u, want, 1e-6), string.format("%s u at %.2f: %.4f for %.4f", side, p[1], u, want))
          assert.is_true(near(v, (ft - p[2]) / hot, 1e-6), string.format("%s v at %.2f: %.4f", side, p[2], v))
        end
        run:Release()
      end
    end)

    it("pops the thumbnail out above the taskbar's glass: its foot THUMB_GAP over the glass top (yb + Height), over "
      .. "the button (review 2)", function()
      local s = shipped()
      for _, case in ipairs({ { 1000, 458, 1, false }, { 210, 151.2, 0.7, true } }) do
        local run = glaze:Begin(bodyOn("RIGHT", case[1], case[2], case[3], case[4]), "Open")
        run:Draw(s.Open.Thumb.Time[2])
        local foot = math.huge
        for _, list in ipairs({ run.window.cells, run.frame.pieces }) do
          for _, p in ipairs(list) do
            if p.texture:IsShown() and area(p.texture) > 0 then
              for _, c in ipairs(corners(p.texture)) do foot = math.min(foot, c[2]) end
            end
          end
        end
        local glass = run.yb + s.Open.Taskbar.Height * case[3]
        assert.is_true(near(foot, glass + glaze.THUMB_GAP * case[3], 1e-6), string.format("%s foot %.2f, glass %.2f",
          case[2], foot, glass))
        local _, by = middle(run.button.texture)
        assert.is_true(foot > by + run.button.h / 2, "over the button")
        run:Release()
      end
    end)

    it("pops a small live thumbnail up above the button: the window's own lattice and frame at a small scale, in the "
      .. "room", function()
      local run = glaze:Begin(panelOn(), "Open")
      local Th = TEST.Open.Thumb
      run:Draw(Th.Time[2])
      local cx, cy, k = run:poseAt(Th.Time[2])
      local bx, by = middle(run.button.texture)
      assert.is_true(near(cx, bx, 1e-6) and cy > by)
      local fw = run.frameRect.r - run.frameRect.l
      assert.is_true(near(k * fw, Th.Width, 1e-6), k * fw)
      -- Every cell of the window shown, scaled about the pose: the same textures as land on the body.
      local seen = {}
      for _, c in ipairs(run.window.cells) do
        assert.is_true(c.texture:IsShown())
        seen[c.texture] = true
        local cc = corners(c.texture)
        assert.is_true(near(cc[1][1], cx + k * (c.v[1].x - (L + 200)), 1e-6))
      end
      inside(run, "thumb")
      run:Draw(TEST.Open.Zoom.Time[2])
      for _, c in ipairs(run.window.cells) do assert.is_true(seen[c.texture]) end
      run:Release()
    end)

    it("tiles the window as the body's art at Tile from the screen's left on both sides, at most 48 cells meeting "
      .. "exactly, no seam, as the fill tiles it", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = glaze:Begin(panelOn(side), "Open")
        assert.is_true(#run.window.cells <= 48)
        for _, when in ipairs({ 0.2, 0.4, 0.64 }) do
          run:Draw(when)
          local cx, cy, k = run:poseAt(when)
          for _, c in ipairs(run.window.cells) do
            local cc, uv = corners(c.texture), { c.texture:GetTexCoord() }
            for n = 1, 4 do
              -- Where the corner rests on the body, by the pose: the art is the fill's there.
              local sx = (cc[n][1] - (side == "LEFT" and 2 * run.axis - cx or cx)) / k + (L + 200)
              local sy = (cc[n][2] - cy) / k + (T - 300)
              assert.is_true(near(uv[2 * n - 1], (sx - L) / 200, 1e-6) and near(uv[2 * n], (T - sy) / 200, 1e-6),
                side .. " " .. when)
            end
          end
        end
        -- The cells cover the body exactly once at rest.
        run:Draw(TEST.Open.Zoom.Time[2])
        local sum = 0
        for _, c in ipairs(run.window.cells) do sum = sum + area(c.texture) end
        assert.is_true(near(sum, 400 * 600, 1e-3), sum)
        run:Release()
      end
    end)

    it("zooms the thumbnail up into the window in straight paths, fast then easing, landing exactly on the body and "
      .. "still after", function()
      local run = glaze:Begin(panelOn(), "Open")
      local Z = TEST.Open.Zoom.Time
      local function at(when)
        run:Draw(when)
        local out = {}
        for n, c in ipairs(run.window.cells) do out[n] = corners(c.texture) end
        return out
      end
      local a, b, c = at(Z[1]), at((Z[1] + Z[2]) / 2), at(Z[2])
      for n, cell in ipairs(run.window.cells) do
        for k = 1, 4 do
          assert.is_true(near(c[n][k][1], cell.v[k].x, 1e-9) and near(c[n][k][2], cell.v[k].y, 1e-9), "landed")
          local cross = (b[n][k][1] - a[n][k][1]) * (c[n][k][2] - a[n][k][2])
            - (b[n][k][2] - a[n][k][2]) * (c[n][k][1] - a[n][k][1])
          assert.is_true(math.abs(cross) < 1e-3, "straight")
        end
      end
      -- Fast then easing: more than half its way by half its time.
      local _, _, k0 = run:poseAt(Z[1])
      local _, _, k1 = run:poseAt((Z[1] + Z[2]) / 2)
      assert.is_true((k1 - k0) / (1 - k0) > 0.6, (k1 - k0) / (1 - k0))
      local d = at(Z[2] + 0.1)
      for n in ipairs(run.window.cells) do
        for k = 1, 4 do assert.is_true(near(d[n][k][1], c[n][k][1], 1e-12)) end
      end
      run:Release()
    end)

    it("starts the zoom nearer where its whole way would pass TRAVEL_SPEED or step its size too far, never moving "
      .. "Reveal or the zoom's time", function()
      local s = copy(TEST)
      s.Open.Zoom.Time = { 0.34, 0.5 }
      theme(s)
      local run = glaze:Begin(bodyOn("RIGHT", 4000, 2000, 1), "Open")
      local _, _, k = run:poseAt(s.Open.Zoom.Time[1])
      local fw = run.frameRect.r - run.frameRect.l
      assert.is_true(k * fw > s.Open.Thumb.Width + 1, "nearer: " .. k * fw)
      corneredSpeed(run, 0, run.clear, 0.0005, 1, "huge")
      run:Release()
    end)

    it("turns and scrolls the stack less far where TRAVEL_SPEED would not let it go in its time, never later",
      function()
      local s = copy(TEST)
      s.Close.Tilt.Time, s.Close.Tilt.Angle = { 0.27, 0.42 }, 60
      s.Close.Stack.Time = { 0.3, 0.42 }
      s.Close.Flip.Time = { 0.42, 0.72 }
      s.Close.Fade.Time = { 0.6, 0.9 }
      assert.are.same({}, glaze:Check(s, AERO))
      theme(s)
      local run = glaze:Begin(bodyOn("RIGHT", 4000, 3000, 1, false, 0, 4000), "Close")
      assert.is_true(run.angle < math.rad(60) - 1e-6, "the turn travels less far")
      corneredSpeed(run, 0, run.clear, 0.0005, 1, "huge close")
      run:Release()
    end)

    it("draws the glass frame from window.png's nine slices exactly where the rest chrome lies, full and small, cut "
      .. "where the screen cuts the room", function()
      local F = TEST.Open.Chrome
      for _, small in ipairs({ false, true }) do
        local run = glaze:Begin(panelOn("RIGHT", 1, nil, small), "Open")
        run:Draw(TEST.Open.Zoom.Time[2])
        local B = small and F.Small or F.Full
        local fl = L - (B.Inner and B.Inner.Out or 0)
        local fr = L + 400 + (B.Outer and B.Outer.Out or 0)
        local ft = T + (B.Top and B.Top.Out or 0)
        local fb = T - 600 - (B.Bottom and B.Bottom.Out or 0)
        local bl, br = B.Inner and B.Inner.Width or 0, B.Outer and B.Outer.Width or 0
        local bt, bb = B.Top and B.Top.Width or 0, B.Bottom and B.Bottom.Width or 0
        local shown, covered = 0, 0
        for _, p in ipairs(run.frame.pieces) do
          if p.texture:IsShown() then
            shown = shown + 1
            covered = covered + area(p.texture)
            for _, cc in ipairs(corners(p.texture)) do
              assert.is_true(cc[1] >= fl - 1e-6 and cc[1] <= fr + 1e-6 and cc[2] >= fb - 1e-6 and cc[2] <= ft + 1e-6)
            end
            -- Texture coordinates by the nine slices: a point in the inner band is in the slice's left 12 of 256.
            local px, py = middle(p.texture)
            local _, _, u, v = sample(p.texture, px, py)
            if px < fl + bl then assert.is_true(u <= 12 / 256 + 1e-9) end
            if px > fr - br then assert.is_true(u >= 1 - 12 / 256 - 1e-9) end
            if py > ft - bt then assert.is_true(v <= 28 / 256 + 1e-9) end
            if py < fb + bb then assert.is_true(v >= 1 - 12 / 256 - 1e-9) end
            -- (the middle slice stretched across what lies between the bands)
            if px > fl + bl and px < fr - br then
              local a0, a1 = fl + bl, fr - br
              local qx = a0 + 0.25 * (a1 - a0)
              local _, _, qu = sample(p.texture, qx, py)
              if qu then
                local want = 12 / 256 + 0.25 * (1 - 24 / 256)
                assert.is_true(near(qu, want, 1e-6), qu .. " for " .. want)
              end
            end
          end
        end
        -- The whole frame rect but its middle: exactly the bands.
        local want = (fr - fl) * (ft - fb) - (fr - fl - bl - br) * (ft - fb - bt - bb)
        assert.is_true(near(covered, want, 1e-3), covered .. " for " .. want)
        assert.are.equal(small and 8 or 3, shown)
        run:Release()
      end
      -- A band reaching past the screen's top is cut there, its art cut with it (the screen shows nothing past it).
      local s = copy(TEST)
      s.Open.Chrome.Full.Top.Out = 20
      theme(s)
      local H = UIParent:GetHeight()
      local run = glaze:Begin(bodyOn("RIGHT", H, 458, 1, false, UIParent:GetWidth() - 458, H), "Open")
      run:Draw(s.Open.Zoom.Time[2])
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
        local run = glaze:Begin(panelOn("LEFT", 1, nil, true), "Open")
        run:Draw(s.Open.Zoom.Time[2])
        -- The inner band is on the body's right on the screen.
        local _, _, u = sample(run.frame.pieces[1].texture, middle(run.frame.pieces[1].texture))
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
        assert.is_not_nil(u)
        run:Release()
      end
    end)

    it("sweeps one glint over the body once landed, its band crossing from the top left to the bottom right, its "
      .. "texture coordinates sliding, the light the same on both sides", function()
      local G = TEST.Open.Glint
      local uvs = {}
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = glaze:Begin(panelOn(side), "Open")
        -- (shown from FADE_TIME before, fading in by time while its band waits off the body)
        run:Draw(G.Time[1] - 0.01)
        assert.is_true(alpha(run.glint.texture) < G.Alpha)
        local px, py
        for when = G.Time[1], G.Time[2], 0.02 do
          run:Draw(when)
          local t = run.glint.texture
          assert.is_true(t:IsShown())
          within(t, L, L + 400, T - 600, T, "glint")
          assert.is_true(near(area(t), 400 * 600, 1e-3))
          local bx, by = run:glintAt(when)
          if px then assert.is_true(bx > px - 1e-9 and by < py + 1e-9) end
          px, py = bx, by
          for _, uv in ipairs({ { t:GetTexCoord() } }) do
            for _, n in ipairs(uv) do assert.is_true(n == n) end
          end
        end
        run:Draw((G.Time[1] + G.Time[2]) / 2)
        uvs[side] = { select(3, sample(run.glint.texture, L + 100, T - 200)) }
        run:Release()
      end
      assert.is_true(near(uvs.RIGHT[1], uvs.LEFT[1], 1e-9) and near(uvs.RIGHT[2], uvs.LEFT[2], 1e-9))
    end)

    it("passes the glint over a point of the screen gently: at 30 a second on a body 1000 tall no point brightens or "
      .. "dims more than 0.35 of it a frame", function()
      local s = shipped()
      local G = s.Open.Glint
      local th = math.rad(G.Angle)
      local nx, ny = math.sin(th), -math.cos(th)
      for _, size in ipairs({ { 1000, 458 }, { 4320, 900 }, { 300, 2000 } }) do
        for _, fps in ipairs({ 30, 60 }) do
          local run = glaze:Begin(bodyOn("RIGHT", size[1], size[2], 1), "Open")
          local was = {}
          for when = G.Time[1] - 0.05, G.Time[2] + 0.05, 1 / fps do
            run:Draw(when)
            local t = run.glint.texture
            for i = 0, 8 do
              for j = 0, 8 do
                local x, y = 1000 + size[2] * (i + 0.5) / 9, 900 - size[1] * (j + 0.5) / 9
                local a, _, u, v = nil, nil, nil, nil
                if t:IsShown() then a, _, u, v = sample(t, x, y) end
                local b = 0
                if a then
                  -- The band's profile (its soft half-width Soft of the canvas, about its middle line at Angle).
                  local d = math.abs((u - 0.5) * nx + (0.5 - v) * ny)
                  b = a / G.Alpha * math.max(0, 1 - d / G.Soft)
                  if u < 0 or u > 1 or v < 0 or v > 1 then b = 0 end
                end
                local key = i .. ":" .. j
                if was[key] then
                  assert.is_true(math.abs(b - was[key]) <= 0.35 + 1e-9, string.format("%s %d fps at %.3f: %.3f to %.3f",
                    size[1], fps, when, was[key], b))
                end
                was[key] = b
              end
            end
          end
          run:Release()
        end
      end
    end)

    it("draws the glint smoothly: one quad over the body, its art's place on it continuous everywhere (no step at any "
      .. "cell's edge), so its band's strength changes across the body no faster than its soft edge allows", function()
      local s = shipped()
      local G = s.Open.Glint
      local th = math.rad(G.Angle)
      local nx, ny = math.sin(th), -math.cos(th)
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = glaze:Begin(bodyOn(side, 1000, 458), "Open")
        local count = 0
        for _, t in ipairs(run.taken) do if tostring(t:GetTexture()):find("sweep", 1, true) then count = count + 1 end end
        assert.are.equal(1, count)
        for when = G.Time[1], G.Time[2], 0.05 do
          run:Draw(when)
          -- Along a line across the body, 400 samples: the modelled band's strength changes between neighbours by no
          -- more than its slope (1 / Soft of the canvas) times their distance on the canvas.
          local t = run.glint.texture
          local gap = 458 / 400
          local wasB, wasU, wasV
          for k = 0, 400 do
            local x, y = 1000 + k * gap - (k == 400 and 1e-6 or 0) + (k == 0 and 1e-6 or 0), 900 - 500 + 37 * k / 400
            local _, _, u, v = sample(t, x, y)
            local d = math.abs((u - 0.5) * nx + (0.5 - v) * ny)
            local b = math.max(0, 1 - d / G.Soft)
            if wasB then
              local du = math.sqrt((u - wasU) ^ 2 + (v - wasV) ^ 2)
              assert.is_true(math.abs(b - wasB) <= du / G.Soft + 1e-9, side .. " a step in the glint at " .. x)
              -- (its art's place moves evenly across the body: the same step between every pair of neighbours)
              assert.is_true(near(du, gap * math.sqrt(1 + (37 / 458) ^ 2) / run.glint.size, 1e-6), side .. " uneven")
            end
            wasB, wasU, wasV = b, u, v
          end
        end
        run:Release()
      end
    end)

    it("keeps the open short: the shipped glint and its sparkles gone by 1.6 s, full and small", function()
      local s = shipped()
      for _, size in ipairs({ { 1000, 458, 1 }, { 210, 151.2, 0.7 }, { 1200, 458, 1 } }) do
        local panel = bodyOn("RIGHT", size[1], size[2], size[3], size[2] < 200)
        assert.is_true(glaze:ClearTime("Open", panel) <= 1.6, tostring(glaze:ClearTime("Open", panel)))
        local run = glaze:Begin(panel, "Open")
        for _, sp in ipairs(run.sparkles) do assert.is_true(sp.born <= s.Open.Glint.Time[2] + 1e-9) end
        run:Release()
      end
    end)

    it("twinkles sparkles at the frame's corners as the glint passes them, growing and fading by time", function()
      local run = glaze:Begin(panelOn(), "Open")
      local Sp = TEST.Open.Sparkles
      assert.are.equal(Sp.Count, #run.sparkles)
      for _, sp in ipairs(run.sparkles) do
        -- Born as the band's middle line passes its place.
        local bx, by = run:glintAt(sp.born)
        local th = math.rad(TEST.Open.Glint.Angle)
        local d = (sp.x - bx) * math.sin(th) - (sp.y - by) * math.cos(th)
        assert.is_true(math.abs(d) < 1e-6, d)
        run:Draw(sp.born - 0.001)
        assert.is_false(sp.texture:IsShown() and alpha(sp.texture) > 0)
        run:Draw(sp.born + sp.life / 2)
        assert.is_true(sp.texture:IsShown() and alpha(sp.texture) > 0.5)
        local x, y = middle(sp.texture)
        assert.is_true(near(x, sp.x, 1e-6) and near(y, sp.y, 1e-6))
      end
      run:Release()
    end)

    it("fades the window, its frame, the taskbar and the button over Away, the panel's own in their place", function()
      local run = glaze:Begin(panelOn(), "Open")
      local A = TEST.Open.Away
      run:Draw(A[1])
      for _, c in ipairs(run.window.cells) do assert.is_true(alpha(c.texture) > 0.99) end
      run:Draw((A[1] + A[2]) / 2)
      for _, c in ipairs(run.window.cells) do assert.is_true(near(alpha(c.texture), 0.5, 1e-6)) end
      run:Draw(A[2])
      for _, list in ipairs({ run.window.cells, run.frame.pieces, run.taskbar.pieces }) do
        for _, p in ipairs(list) do assert.is_false(p.texture:IsShown() and alpha(p.texture) > 0) end
      end
      assert.is_false(run.button.texture:IsShown() and alpha(run.button.texture) > 0)
      run:Release()
    end)

    it("draws the mirror image on a panel on the left of the screen, the glint and sparkles kept lit from the top "
      .. "left", function()
      for _, when in ipairs({ 0.1, 0.25, 0.45, 0.7 }) do
        local right = glaze:Begin(panelOn("RIGHT"), "Open")
        local left = glaze:Begin(panelOn("LEFT"), "Open")
        right:Draw(when)
        left:Draw(when)
        for n, c in ipairs(right.window.cells) do
          local a, b = corners(c.texture), corners(left.window.cells[n].texture)
          assert.are.equal(c.texture:IsShown(), left.window.cells[n].texture:IsShown())
          for k = 1, c.texture:IsShown() and 4 or 0 do
            local found = false
            for m = 1, 4 do
              if near(b[m][1], 2 * right.axis - a[k][1], 1e-6) and near(b[m][2], a[k][2], 1e-6) then found = true end
            end
            assert.is_true(found)
          end
        end
        right:Release()
        left:Release()
      end
    end)
  end)

  describe("a Flip 3D tilt sliding back into a stack of windows", function()
    it("fades the panel over Vanish and hides it at Hide", function()
      local run = glaze:Begin(panelOn(), "Close")
      local V = TEST.Close.Vanish
      assert.are.equal(1, run:Draw(V[1]))
      assert.is_true(near(run:Draw((V[1] + V[2]) / 2), 0.5))
      assert.are.equal(0, run:Draw(TEST.Close.Hide))
      run:Release()
    end)

    it("lays the body's art over the panel over In as a sheet of at most 40 cells tiling it exactly at Tile, as the "
      .. "fill tiles it, its frame where the rest chrome lies: the close's first frame matches the rest", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = glaze:Begin(panelOn(side), "Close")
        assert.is_true(#run.sheet.cells <= 40)
        run:Draw(0)
        for _, t in ipairs(run.taken) do assert.is_false(t:IsShown() and alpha(t) > 0) end
        run:Draw(TEST.Close.Sheet.In[2])
        local sum = 0
        for _, c in ipairs(run.sheet.cells) do
          local cc, uv = corners(c.texture), { c.texture:GetTexCoord() }
          sum = sum + area(c.texture)
          assert.is_true(near(alpha(c.texture), 1, 1e-9))
          for n = 1, 4 do
            assert.is_true(near(uv[2 * n - 1], (cc[n][1] - L) / 200, 1e-6) and near(uv[2 * n], (T - cc[n][2]) / 200, 1e-6))
          end
          -- Unshaded at rest.
          local _, l = across(c.texture)
          for i = 1, 11 do assert.is_true(near(l[i], 1, 1e-9)) end
        end
        assert.is_true(near(sum, 400 * 600, 1e-3))
        for _, g in ipairs(run.ghosts) do
          for _, p in ipairs(g.pieces) do assert.is_false(p.texture:IsShown() and alpha(p.texture) > 0) end
        end
        run:Release()
      end
    end)

    it("moves nothing before Vanish's end: the panel is gone before its sheet turns", function()
      local run = glaze:Begin(panelOn(), "Close")
      run:Draw(TEST.Close.Sheet.In[2])
      local rest = {}
      for _, t in ipairs(run.taken) do if t:IsShown() then rest[t] = corners(t) end end
      for when = TEST.Close.Sheet.In[2], TEST.Close.Vanish[2], 0.005 do
        run:Draw(when)
        for t, c in pairs(rest) do
          local now = corners(t)
          for k = 1, 4 do assert.is_true(near(now[k][1], c[k][1], 1e-9) and near(now[k][2], c[k][2], 1e-9)) end
        end
      end
      run:Release()
    end)

    it("turns the window in true perspective: one camera, vertical edges kept vertical, every cell's corners its "
      .. "neighbours' (no seam, no overlap), the receding outer side shorter", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = glaze:Begin(panelOn(side), "Close")
        for _, when in ipairs({ 0.4, 0.6, 0.8, 0.95 }) do
          run:Draw(when)
          local S = run.sheet
          local at = {}
          for _, c in ipairs(S.cells) do
            local cc = corners(c.texture)
            -- Vertical edges stay vertical: the corners pair up by x.
            local xs = {}
            for k = 1, 4 do xs[#xs + 1] = cc[k][1] end
            table.sort(xs)
            assert.is_true(near(xs[1], xs[2], 1e-6) and near(xs[3], xs[4], 1e-6), side .. " vertical " .. when)
            at[c.i .. ":" .. c.j] = cc
          end
          -- Shared corners: each cell's bottom right corner is its right neighbour's bottom left, and so on.
          local function corner(cc, wantRight, wantTop)
            local best
            for _, p in ipairs(cc) do
              if best == nil then best = p else
                local better = (wantRight and p[1] > best[1] + 1e-9 or not wantRight and p[1] < best[1] - 1e-9)
                  or (near(p[1], best[1], 1e-9) and (wantTop and p[2] > best[2] or not wantTop and p[2] < best[2]))
                if better then best = p end
              end
            end
            return best
          end
          for _, c in ipairs(S.cells) do
            local me = at[c.i .. ":" .. c.j]
            local right = at[(c.i + 1) .. ":" .. c.j]
            local below = at[c.i .. ":" .. (c.j + 1)]
            local screenRight = side == "RIGHT"
            if right then
              local a, b = corner(me, screenRight, true), corner(right, not screenRight, true)
              assert.is_true(near(a[1], b[1], 1e-9) and near(a[2], b[2], 1e-9), "seam across")
            end
            if below then
              local a, b = corner(me, false, false), corner(below, false, true)
              assert.is_true(near(a[1], b[1], 1e-9) and near(a[2], b[2], 1e-9), "seam down")
            end
          end
          -- The outer side recedes: its column is shorter than the inner one.
          local inner, outer = at["1:1"], at[S.cols .. ":1"]
          local function height(cc)
            local lo, hi = math.huge, -math.huge
            for _, p in ipairs(cc) do lo, hi = math.min(lo, p[2]), math.max(hi, p[2]) end
            return hi - lo
          end
          if when >= 0.4 then assert.is_true(height(outer) < height(inner) - 1e-6, side .. " recedes") end
        end
        -- One camera: every window's top and bottom edges, extended, meet at one vanishing point on the horizon
        -- through the camera's principal point.
        run:Draw(0.58)
        local function vp(list)
          local lo, hi = { math.huge }, { -math.huge }
          local pts = {}
          for _, p in ipairs(list) do
            if p.texture:IsShown() then
              for _, c in ipairs(corners(p.texture)) do
                pts[#pts + 1] = c
                if c[1] < lo[1] then lo = { c[1] } end
                if c[1] > hi[1] then hi = { c[1] } end
              end
            end
          end
          local lt, lb, rt, rb = -math.huge, math.huge, -math.huge, math.huge
          for _, c in ipairs(pts) do
            if near(c[1], lo[1], 1e-6) then lt, lb = math.max(lt, c[2]), math.min(lb, c[2]) end
            if near(c[1], hi[1], 1e-6) then rt, rb = math.max(rt, c[2]), math.min(rb, c[2]) end
          end
          -- top: (lo, lt) to (hi, rt); bottom: (lo, lb) to (hi, rb)
          local st, sb = (rt - lt) / (hi[1] - lo[1]), (rb - lb) / (hi[1] - lo[1])
          local x = lo[1] + (lb - lt) / (st - sb)
          return x, lt + st * (x - lo[1])
        end
        local cam = run.camera
        local vx, vy = vp(run.sheet.cells)
        assert.is_true(near(vy, cam.y, 1e-3), side .. " horizon " .. vy .. " " .. cam.y)
        for _, g in ipairs(run.ghosts) do
          local gx, gy = vp(g.pieces)
          assert.is_true(near(gx, vx, 1e-2) and near(gy, vy, 1e-2), string.format("%s one vanishing point: %.3f, %.3f "
            .. "for %.3f, %.3f", side, gx, gy, vx, vy))
        end
        run:Release()
      end
    end)

    it("shades the far side darker by its depth on both sides of the screen, by the vertex slots", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = glaze:Begin(panelOn(side), "Close")
        run:Draw(TEST.Close.Tilt.Time[2])
        local S = run.sheet
        local inner, outer = S.cells[1], S.cells[S.cols]
        local ix, iy = middle(inner.texture)
        local ox, oy = middle(outer.texture)
        local _, li = sample(inner.texture, ix, iy)
        local _, lo = sample(outer.texture, ox, oy)
        assert.is_true(lo < li - 0.1, side .. " " .. lo .. " " .. li)
        -- Within a cell, darker toward its far edge on the screen (outer: the screen's right for a right panel).
        local cc = corners(outer.texture)
        local lx, rx = math.huge, -math.huge
        for _, p in ipairs(cc) do lx, rx = math.min(lx, p[1]), math.max(rx, p[1]) end
        local _, ll = sample(outer.texture, lx + 0.01 * (rx - lx), oy)
        local _, rl = sample(outer.texture, rx - 0.01 * (rx - lx), oy)
        if side == "RIGHT" then assert.is_true(rl < ll) else assert.is_true(ll < rl) end
        run:Release()
      end
    end)

    it("fades a cascading stack of ghost windows in behind it, each further one smaller and dimmer, toward the inner "
      .. "side and up, tilted the same", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = glaze:Begin(panelOn(side), "Close")
        local St = TEST.Close.Stack
        assert.are.equal(St.Count, #run.ghosts)
        run:Draw(St.Time[2])
        local function box(list)
          local l, r, b, t = math.huge, -math.huge, math.huge, -math.huge
          for _, p in ipairs(list) do
            if p.texture:IsShown() then
              for _, c in ipairs(corners(p.texture)) do
                l, r, b, t = math.min(l, c[1]), math.max(r, c[1]), math.min(b, c[2]), math.max(t, c[2])
              end
            end
          end
          return l, r, b, t
        end
        local function lit(list)
          local most = 0
          for _, p in ipairs(list) do
            if p.texture:IsShown() then
              local _, l = across(p.texture)
              for _, v in ipairs(l) do most = math.max(most, v) end
            end
          end
          return most
        end
        local wl, wr, wb, wt = box(run.sheet.cells)
        local prev = { wl, wr, wb, wt, lit(run.sheet.cells) }
        local moverLayer = select(1, run.sheet.cells[1].texture:GetDrawLayer())
        for _, g in ipairs(run.ghosts) do
          local l, r, b, t = box(g.pieces)
          assert.is_true(r - l < prev[2] - prev[1] - 1e-6 and t - b < prev[4] - prev[3] - 1e-6, side .. " smaller")
          if side == "RIGHT" then assert.is_true((l + r) / 2 < (prev[1] + prev[2]) / 2) else
            assert.is_true((l + r) / 2 > (prev[1] + prev[2]) / 2) end
          assert.is_true((b + t) / 2 > (prev[3] + prev[4]) / 2 - 1e-6, side .. " up")
          assert.is_true(lit(g.pieces) < prev[5] + 1e-9, side .. " dimmer")
          local layer = g.pieces[1].texture:GetDrawLayer()
          assert.is_true(LAYER_ORDER[layer] < LAYER_ORDER[moverLayer], "behind")
          prev = { l, r, b, t, lit(g.pieces) }
        end
        run:Release()
      end
    end)

    it("slides the window back through the stack to its rear slot while the ghosts step forward, each ghost unseen "
      .. "as it is passed so no window jumps in front of another", function()
      local run = glaze:Begin(panelOn(), "Close")
      local Fl = TEST.Close.Flip.Time
      local n = TEST.Close.Stack.Count
      assert.is_true(near(run:slotOf("mover", Fl[1]), 0) and near(run:slotOf("mover", Fl[2]), n))
      for i = 1, n do
        assert.is_true(near(run:slotOf(i, Fl[1]), i) and near(run:slotOf(i, Fl[2]), i - 1))
      end
      -- Wherever the draw order changes between two frames, the ghost passed is all but unseen in both, and the window
      -- is seen all the way back.
      for _, fps in ipairs({ 30, 60 }) do
        local was = {}
        for when = Fl[1] - 0.05, Fl[2] + 0.05, 1 / fps do
          run:Draw(when)
          local m = run.sheet.cells[1].texture
          local Fa = TEST.Close.Fade.Time
          local want = 1 - clamp((when - Fa[1]) / (Fa[2] - Fa[1]), 0, 1)
          assert.is_true(m:IsShown() and alpha(m) >= want - 1e-6, string.format("the window seen at %.3f", when))
          for i, g in ipairs(run.ghosts) do
            local t = g.pieces[1].texture
            local layer = t:GetDrawLayer()
            local a = t:IsShown() and alpha(t) / TEST.Close.Stack.Alpha or 0
            if was[i] and was[i][1] ~= layer then
              assert.is_true(a <= 0.2 and was[i][2] <= 0.2, string.format("%d fps ghost %d at %.3f: %.3f, %.3f", fps, i,
                when, was[i][2], a))
            end
            was[i] = { layer, a }
          end
        end
      end
      run:Release()
    end)

    it("never changes what a point of the screen shows by a jump in draw order: the same frame painted in the last "
      .. "frame's order differs by at most 0.35 anywhere", function()
      shipped()
      for _, size in ipairs({ { 1000, 458, 1 }, { 600, 400, 1 } }) do
        for _, fps in ipairs({ 30, 60 }) do
          local run = glaze:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), "Close")
          local pts = {}
          for i = 0, 12 do
            for j = 0, 12 do
              table.insert(pts, { run.xl + (run.xr - run.xl) * (i + 0.5) / 13, run.yb + (run.yt - run.yb) * (j + 0.5) / 13 })
            end
          end
          local last
          for when = SHIPPED.Close.Tilt.Time[1], run.clear, 1 / fps do
            run:Draw(when)
            local order, changed = {}, false
            for _, t in ipairs(run.taken) do
              order[t] = { t:GetDrawLayer() }
              if last and last[t] and last[t][1] ~= order[t][1] then changed = true end
            end
            if changed then
              for _, p in ipairs(pts) do
                local c1, l1 = composite(run, p[1], p[2])
                local c0, l0 = composite(run, p[1], p[2], last)
                assert.is_true(math.abs(c1 - c0) <= 0.35 and math.abs(l1 - l0) <= 0.35, string.format("%s %d fps at %.3f, "
                  .. "%.0f, %.0f: %.3f against %.3f", size[2], fps, when, p[1], p[2], c0, c1))
              end
            end
            last = order
          end
          run:Release()
        end
      end
    end)

    it("fades the whole stack away evenly by time over Fade, nothing left after", function()
      local run = glaze:Begin(panelOn(), "Close")
      local Fa = TEST.Close.Fade.Time
      run:Draw(Fa[2])
      for _, t in ipairs(run.taken) do assert.is_false(t:IsShown() and alpha(t) > 0) end
      assert.is_true(near(run.clear, Fa[2]))
      run:Release()
    end)

    it("draws every part at the panel's strength as it began", function()
      local full = glaze:Begin(panelOn("RIGHT", 1, 1), "Close")
      local half = glaze:Begin(panelOn("RIGHT", 1, 0.5), "Close")
      full:Draw(0.5)
      half:Draw(0.5)
      for n, t in ipairs(full.taken) do
        if t:IsShown() then
          assert.is_true(near(alpha(half.taken[n]), 0.5 * alpha(t), 1e-9))
        end
      end
      full:Release()
      half:Release()
    end)

    it("draws the mirror image on a panel on the left of the screen", function()
      for _, when in ipairs({ 0.3, 0.5, 0.7, 0.9 }) do
        local right = glaze:Begin(panelOn("RIGHT"), "Close")
        local left = glaze:Begin(panelOn("LEFT"), "Close")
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

    it("keeps every moving part in the room: a full bag on either side (the taskbar at the screen's bottom, the stack "
      .. "with no room above), small bags against each screen edge, both sides, both phases", function()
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
          local run = glaze:Begin(panel, phase)
          if n <= 2 and phase == "Open" then
            assert.is_true(near(run.yb, 0), "the taskbar at the screen's bottom")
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

    it("lands the window by Reveal's start for every body, scale and screen, never shifting Reveal or Away, every "
      .. "corner within TRAVEL_SPEED", function()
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
            local run = glaze:Begin({ side = side, BodyRect = function() return left, height, h, w, scale end }, phase)
            if phase == "Open" then
              assert.are.equal(R[2], glaze:OpenTime(), what)
              assert.are.same({ A[1], A[2] }, run.away, what)
              for _, when in ipairs({ R[1], (R[1] + R[2]) / 2, R[2] }) do
                assert.is_true(near(run:Draw(when), smoothstep(R[1], R[2], when), 1e-9), what .. " Reveal as given")
              end
              local cx, cy, k = run:poseAt(R[1])
              assert.is_true(near(k, 1, 1e-12) and near(cx, run.cx, 1e-9) and near(cy, run.cy, 1e-9), what)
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
      assert.are.same({}, glaze:Check(s, AERO))
      assert.are.equal(256, s.Open.Window.Tile)
      assert.are.equal(256, s.Close.Sheet.Tile)
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = glaze:Begin(panelOn(side), "Close")
        run:Draw(s.Close.Sheet.In[2])
        for _, c in ipairs(run.sheet.cells) do
          local cc, uv = corners(c.texture), { c.texture:GetTexCoord() }
          for k = 1, 4 do
            assert.is_true(near(uv[2 * k - 1], (cc[k][1] - L) / 256, 1e-6) and near(uv[2 * k], (T - cc[k][2]) / 256, 1e-6))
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
                local run = glaze:Begin(bodyOn(side, size[1], size[2], size[3], size[4]), phase)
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
                      -- (its light as a share of its colour's, where it shows: rgb changes count where seen)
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
      local run = glaze:Begin(bodyOn("RIGHT", 1000, 458), "Open")
      local names = run:sizes(0.5)
      for _, want in ipairs({ "window", "taskbar", "button", "hot", "sparkle1" }) do
        assert.is_true(names[want] ~= nil, want)
      end
      run:Release()
      run = glaze:Begin(bodyOn("RIGHT", 1000, 458), "Close")
      names = run:sizes(0.6)
      for _, want in ipairs({ "mover", "ghost1", "ghost3" }) do
        assert.is_true(names[want] ~= nil, want)
      end
      run:Release()
    end)

    it("keep every corner within TRAVEL_SPEED, across and down together: small, full and huge", function()
      shipped()
      for _, size in ipairs({ { 210, 151.2, 0.7 }, { 1000, 458, 1 }, { 3000, 2000, 1 }, { 500, 1400, 1 },
        { 1400, 300, 1 } }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local run = glaze:Begin(bodyOn("RIGHT", size[1], size[2], size[3]), phase)
          corneredSpeed(run, 0, run.clear, 0.0005, size[3], phase .. " " .. size[2] .. " x " .. size[1])
          run:Release()
        end
      end
    end)

    it("keep under the cost ceiling: the open under 100, the close under 164 on a full bag; Begin quick", function()
      shipped()
      local most = { Open = 0, Close = 0 }
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = glaze:Begin(bodyOn("RIGHT", 1000, 458), phase)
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
        glaze:Init()
        local clock = os.clock()
        for _ = 1, 20 do
          local run = glaze:Begin(bodyOn("RIGHT", 1000, 458), phase)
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
          s.Open.Glint, s.Open.Sparkles, s.Open.Chrome = nil, nil, nil
          s.Close.Stack, s.Close.Flip, s.Close.Chrome = nil, nil, nil
          s.Close.Fade.Time = { 0.6, 0.9 }
        end,
        function(s)
          s.Open.Sparkles.Count, s.Close.Stack.Count, s.Close.Tilt.Angle = 0, 0, 0
          s.Open.Window.Tile, s.Close.Sheet.Tile = nil, nil
        end,
        function(s)
          s.Open.Margin, s.Close.Margin = 0, 0
        end,
        function(s)
          s.Open.Taskbar.Height, s.Open.Button.Width, s.Open.Thumb.Width = 900, 700, 3000
          s.Open.Sparkles.Size, s.Close.Tilt.Angle = 400, 60
          s.Open.Chrome.Full.Top = { Out = 300, Width = 200 }
          s.Close.Chrome.Small.Inner = { Out = 400, Width = 600 }
        end,
        function(s)
          s.Open.Margin, s.Close.Margin, s.Open.Thumb.Width = 0, 0, 3000
        end,
        function(s)
          s.Close.Sheet.Cell, s.Open.Window.Cell = 4, 4
          s.Open.Glint.Angle, s.Open.Glint.Soft = -60, 0.25
        end,
      }
      for n, change in ipairs(cases) do
        local s = copy(SHIPPED)
        change(s)
        assert.are.same({}, glaze:Check(s, AERO), n)
        theme(s)
        for _, size in ipairs({ { 210, 151.2, 0.7 }, { 30, 20, 1 }, { 0, 400, 1 }, { 600, 0, 1 }, { 0, 0, 1 } }) do
          local h, w, sc = size[1], size[2], size[3]
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
            for _, small in ipairs({ false, true }) do
              for _, phase in ipairs({ "Open", "Close" }) do
                local run = glaze:Begin(bodyOn(side, h, w, sc, small), phase)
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

    it("finishes a lattice on a body so small its area is nothing, with a Cell smaller still, all finite", function()
      local s = copy(SHIPPED)
      s.Close.Sheet.Cell, s.Open.Window.Cell = 1e-300, 1e-300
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
          local run = glaze:Begin(bodyOn("RIGHT", 1e-162, 1e-162, 1), phase)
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
          local run = glaze:Begin(panel, phase)
          run:Draw(phase == "Open" and TEST.Open.Zoom.Time[2] or TEST.Close.Sheet.In[2])
          fromFill(run, phase == "Open" and texturesOf(run.window.cells) or texturesOf(run.sheet.cells), fl, ft, 200, side .. " " .. phase)
          run:Release()
        end
      end
    end)

    it("keeps the body's own corner without a FillRect, or with one that has no rect yet", function()
      for _, side in ipairs({ "LEFT", "RIGHT" }) do
        local panel = panelOn(side)
        panel.FillRect = function() return nil end
        local run = glaze:Begin(panel, "Open")
        run:Draw(TEST.Open.Zoom.Time[2])
        fromFill(run, texturesOf(run.window.cells), L, T, 200, side .. " nil")
        run:Release()
      end
    end)
  end)

  describe("runs", function()
    it("lingers on the layer's driver until its last part has gone, then stops it", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = glaze:Begin(panelOn(), phase)
        run:Linger(0.3)
        assert.is_true(glaze.living[run] == true)
        for _ = 1, math.ceil((run.clear - 0.3) / 0.01) + 2 do step(0.01) end
        assert.is_true(run.released)
        assert.is_nil(driver():GetScript("OnUpdate"))
      end
    end)

    it("gives every texture back to the pool on Release, once", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = glaze:Begin(panelOn(), phase)
        local n = #run.taken
        local before = #glaze.pool
        run:Draw(0.7)
        run:Release()
        assert.are.equal(before + n, #glaze.pool)
        run:Release()
        assert.are.equal(before + n, #glaze.pool)
      end
    end)

    it("hands a pooled texture out with no gradient, texture coordinates, corners or draw layer left from its last run",
      function()
      for _, first in ipairs({ "Open", "Close" }) do
        local run = glaze:Begin(panelOn(), first)
        run:Draw(0.8)
        run:Release()
        for _, phase in ipairs({ "Open", "Close" }) do
          local nxt = glaze:Begin(panelOn(), phase)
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
      s.Close.Stack.Color = "NoSuchColor"
      theme(s)
      local function out()
        local pooled, n = {}, 0
        for _, t in ipairs(glaze.pool) do pooled[t] = true end
        for _, r in ipairs({ glaze:Layer():GetRegions() }) do
          if not pooled[r] then n = n + 1 end
        end
        return n
      end
      local before = out()
      assert.is_false(pcall(glaze.Begin, glaze, panelOn(), "Close"))
      assert.are.equal(before, out())
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = glaze:Begin(panel, "Close")
      run:Linger(0.3)
      local other = glaze:Begin(panelOn(), "Close")
      other:Linger(0.3)
      glaze:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(glaze.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      glaze.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = glaze:Begin(panelOn(), "Close")
      local good = glaze:Begin(panelOn(), "Close")
      bad:Linger(0.3)
      good:Linger(0.3)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(glaze.living[good] == true)
      glaze.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = glaze:Begin(panelOn(), "Close")
      run:Linger(0.3)
      glaze:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)
end)
