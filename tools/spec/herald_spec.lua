-- herald_spec.lua -- ns.Herald (themes/next/Herald.lua): a Next theme's panel opening under a herald's banner and closing
-- behind a gate (Panel.Herald; the Races - Human theme; asked: "maybe open is a heraldic banner unfurling with a trumpet-flare
-- of gold light, and close is the drawbridge slamming shut and the portcullis dropping?"). A run is one panel's banner or
-- gate on the herald layer, over every panel: pooled quads whose corners are moved where they go (SetVertexOffset).
-- Opening, the banner unrolls down over the body from its rod, rippling and swaying, a flare of gold light bursts from it,
-- and it lifts away as the panel shows. Closing, a drawbridge swings up from the body's bottom edge to stand over it (the
-- panel's part), then, alone on the layer, a portcullis drops and slams, shaking the gate, raising dust and a glint, and
-- the gate fades. Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local style = LibStub("AceAddon-3.0"):GetAddon("BetterBags"):GetModule("NextStyle")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Herald.lua"))("BetterBags-Themes", ns)
local herald = ns.Herald

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

local HERALD = {
  Open = {
    Reveal = { 0.55, 0.75 },
    Banner = {
      Texture = "Banner", Color = "White", Rows = 4, In = 0, Lift = 30,
      Inset = { Inner = 10, Outer = 20, Top = 0, Bottom = 0 },
      Roll = { Texture = "Roll", Height = 20, Shrink = 0.5 },
      Rod = { Texture = "Rod", Color = "Gold", Height = 10, Overhang = 8 },
      Ripple = { Amplitude = 6, Waves = 1.5, Speed = 2, Decay = 3, Shade = 0.2 },
      Sway = { Amount = 2, Rate = 1.5 },
      Unfurl = { 0, 0.5 },
      Away = { 0.6, 0.9 },
    },
    Flare = {
      At = 0.45, Center = { 0.5, 0.4 },
      Core = { Texture = "Glow", Color = "HolyLight", Size = 90, Time = 0.5 },
      Ring = { Texture = "Ring", Color = "Gold", From = 20, To = 260, Time = 0.35 },
      Rays = { Texture = "Ray", Color = "Gold", Count = 12, Length = 220, Width = 26, Spin = 20, Time = 0.6, Vary = 0.3 },
      Motes = { Texture = "Mote", Color = "Gold", Count = 24, Speed = { 40, 160 }, Life = { 0.4, 0.9 }, Size = { 6, 10 },
        Gravity = 0 },
    },
  },
  Close = {
    Hide = 0.28,
    Fade = { 0.6, 0.95 },
    Drawbridge = { Texture = "Bridge", Raise = { 0, 0.28 }, Lean = 0.35, Lit = 0.6, Margin = 0 },
    Portcullis = { Texture = "Gate", Drop = { 0.28, 0.48 }, Bounce = 0.12, Overshoot = 6, Margin = 0 },
    Slam = {
      Shake = 2, Decay = 0.15, Rate = 25,
      Dust = { Texture = "Dust", Color = "White", Alpha = 0.8, Count = 10, Size = { 18, 40 }, Drift = { 10, 40 },
        Life = { 0.3, 0.6 } },
      Glint = { Texture = "Glow", Color = "Gold", Size = 64, Time = 0.2 },
    },
  },
}

-- When a Spec herald's open has gone out (its last mote, 0.45 + 0.9), and its close (its last puff, 0.48 + 0.6).
local OPEN_CLEAR, CLOSE_CLEAR = 1.35, 1.08

local function near(a, b, eps)
  return math.abs(a - b) <= (eps or 1e-6)
end

local function smoothstep(e0, e1, x)
  local t = math.max(0, math.min(1, (x - e0) / (e1 - e0)))
  return t * t * (3 - 2 * t)
end

-- A texture's corners on the layer, from where its offsets moved a unit square at its bottom left: y up. UL, LL, UR, LR.
local function corners(t)
  local ulx, uly = t:GetVertexOffset(1)
  local llx, lly = t:GetVertexOffset(2)
  local urx, ury = t:GetVertexOffset(3)
  local lrx, lry = t:GetVertexOffset(4)
  return { { ulx, uly + 1 }, { llx, lly }, { urx + 1, ury + 1 }, { lrx + 1, lry } }
end

-- Its extent: left, right, bottom, top.
local function box(t)
  local l, r, b, tp = math.huge, -math.huge, math.huge, -math.huge
  for _, p in ipairs(corners(t)) do
    l, r = math.min(l, p[1]), math.max(r, p[1])
    b, tp = math.min(b, p[2]), math.max(tp, p[2])
  end
  return l, r, b, tp
end

local function middle(t)
  local l, r, b, tp = box(t)
  return (l + r) / 2, (b + tp) / 2
end

local function alpha(t)
  return (select(4, t:GetVertexColor()))
end

-- Turned the right way round: the client may cull a reversed quad.
local function rightWayRound(t)
  local c = corners(t)
  local ax, ay = c[2][1] - c[1][1], c[2][2] - c[1][2]
  local bx, by = c[3][1] - c[1][1], c[3][2] - c[1][2]
  return ax * by - ay * bx >= -1e-6
end

describe("ns.Herald", function()
  local savedRandom

  local function theme(spec)
    UseNextTheme({
      Palette = { HolyLight = { 1, 0.95, 0.72, 1 } },
      Textures = { Banner = "banner.png", Roll = "roll.png", Rod = "rod.png", Glow = "glow.png", Ring = "ring.png",
        Ray = "ray.png", Mote = "mote.png", Bridge = "bridge.png", Gate = "gate.png", Dust = "dust.png" },
      Panel = { Herald = spec },
    })
  end

  -- What the herald reads of a panel: its body's rect on the screen (left 1000, top 900, 400 x 600, so down to 300), at a
  -- scale, and the side of the screen it belongs to.
  local function panelOn(side, scale)
    local s = scale or 1
    return {
      side = side or "RIGHT",
      BodyRect = function() return 1000, 900, 600 * s, 400 * s, s end,
      FillRect = function() return 1000, 900, 400 * s, 600 * s end,
    }
  end

  local function driver()
    return herald:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  -- Every texture a run holds.
  local function textures(run)
    local out = {}
    for _, key in ipairs({ "roll", "rod", "core", "ring", "bridge", "gate", "glint" }) do
      if run[key] ~= nil then table.insert(out, run[key]) end
    end
    for _, list in ipairs({ run.rows, run.rays, run.motes, run.dust }) do
      for _, item in ipairs(list) do table.insert(out, item.texture) end
    end
    return out
  end

  before_each(function()
    savedRandom = herald.Random
    local seed = 11
    herald.Random = function()
      seed = (seed * 16807) % 2147483647
      return seed / 2147483647
    end
    herald:Init()
    theme(copy(HERALD))
  end)

  after_each(function()
    herald:Init()
    herald.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    -- A BetterBags without Next (or a harness that loads this addon's themes before BetterBags' Next) has no NextStyle:
    -- the engine stands down, and the hooks, finding no ns.Herald, leave every panel to BetterBags.
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Herald.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Herald)
    end)
  end)

  -- Check: what a Panel.Herald gets wrong, before a panel opens under it. BetterBags' own Check walks only its Texture
  -- and Color names (sonata/next.lua); a key it does not know is ignored, and one the engine needs and lacks would fail
  -- in a run, turning the herald off for the session (HeraldHooks).
  describe("Check", function()
    local function has(problems, text)
      for _, p in ipairs(problems) do
        if p:find(text, 1, true) then return true end
      end
      return false, table.concat(problems, "; ")
    end

    it("finds nothing wrong with a whole herald", function()
      assert.are.same({}, herald:Check(copy(HERALD)))
    end)

    it("names a key no part has", function()
      local s = copy(HERALD)
      s.Open.Time = 0.95
      s.Open.Banner.Inset.Left = 6
      s.Close.Slam.Dust.Colour = "Gold"
      local problems = herald:Check(s)
      assert.is_true(has(problems, "Panel.Herald.Open.Time: no such part"))
      assert.is_true(has(problems, "Panel.Herald.Open.Banner.Inset.Left: no such part"))
      assert.is_true(has(problems, "Panel.Herald.Close.Slam.Dust.Colour: no such part"))
    end)

    it("needs a Reveal inside the bank's second, and a Hide", function()
      local s = copy(HERALD)
      s.Open.Reveal = nil
      s.Close.Hide = nil
      local problems = herald:Check(s)
      assert.is_true(has(problems, "Panel.Herald.Open.Reveal: two numbers"))
      assert.is_true(has(problems, "Panel.Herald.Close.Hide: more than nothing"))
      s = copy(HERALD)
      s.Open.Reveal = { 0.6, 1.2 }
      assert.is_true(has(herald:Check(s), "Panel.Herald.Open.Reveal: ends by 0.95"))
      s.Open.Reveal = { 0.7, 0.5 }
      assert.is_true(has(herald:Check(s), "Panel.Herald.Open.Reveal: two numbers, the first earlier"))
    end)

    it("needs every window and range a run reads, in order", function()
      local s = copy(HERALD)
      s.Open.Banner.Unfurl = nil
      s.Open.Banner.Away = { 0.9, 0.6 }
      s.Close.Portcullis.Drop = nil
      s.Close.Fade = { 1 }
      s.Open.Flare.Motes.Life = nil
      s.Close.Slam.Dust.Drift = { 40, 10 }
      local problems = herald:Check(s)
      for _, where in ipairs({ "Open.Banner.Unfurl", "Open.Banner.Away", "Close.Portcullis.Drop", "Close.Fade",
        "Open.Flare.Motes.Life", "Close.Slam.Dust.Drift" }) do
        assert.is_true(has(problems, "Panel.Herald." .. where .. ": two numbers"), where)
      end
    end)

    it("needs a time more than nothing for each flash, and a flare's At", function()
      local s = copy(HERALD)
      s.Open.Flare.At = nil
      s.Open.Flare.Rays.Time = 0
      s.Close.Slam.Glint.Time = nil
      local problems = herald:Check(s)
      assert.is_true(has(problems, "Panel.Herald.Open.Flare.At: a number"))
      assert.is_true(has(problems, "Panel.Herald.Open.Flare.Rays.Time: more than nothing"))
      assert.is_true(has(problems, "Panel.Herald.Close.Slam.Glint.Time: more than nothing"))
    end)

    it("takes a herald with only the parts it has", function()
      assert.are.same({}, herald:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3 } }))
    end)

    -- Every Next theme this addon's TOC loads, as BetterBags' tools/next_theme_check loads them.
    it("finds nothing wrong with the herald of any theme the addon ships", function()
      local sonataNext = FreshNextThemes()
      local loader = dofile("tools/next_theme_check/themes.lua")
      local keys = loader.Load()
      local checked = {}
      for _, key in ipairs(keys) do
        local resolved = sonataNext:Resolve(key)
        local H = resolved.Panel and resolved.Panel.Herald
        if H ~= nil then
          table.insert(checked, key)
          assert.are.same({}, herald:Check(H), key)
        end
      end
      print("themes with a herald: " .. (#checked > 0 and table.concat(checked, ", ") or "none yet"))
      FreshNextThemes()
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(herald:Spec())
      assert.is_false(herald:Opens())
      assert.is_false(herald:Closes())
    end)

    it("opens with an Open, closes with a Close", function()
      assert.is_true(herald:Opens())
      assert.is_true(herald:Closes())
      local s = copy(HERALD)
      s.Open = nil
      theme(s)
      assert.is_false(herald:Opens())
      assert.is_true(herald:Closes())
      s = copy(HERALD)
      s.Close = nil
      theme(s)
      assert.is_true(herald:Opens())
      assert.is_false(herald:Closes())
    end)

    it("shows the panel at the end of its Reveal, its panel's part of the open; hides it at Hide", function()
      assert.are.equal(0.75, herald:OpenLock())
      assert.are.equal(0.75, herald:OpenTime())
      assert.are.equal(0.28, herald:CloseTime())
    end)

    it("keeps the panel's part of an open inside the second the bank waits for it to have shown", function()
      assert.is_true(herald:OpenTime() <= herald.BUDGET)
      assert.is_true(herald.BUDGET <= 0.95)
    end)

    it("knows when each phase's last part has gone out", function()
      assert.is_true(near(herald:ClearTime("Open"), OPEN_CLEAR))
      assert.is_true(near(herald:ClearTime("Close"), CLOSE_CLEAR))
      local s = copy(HERALD)
      s.Open.Flare = nil
      s.Close.Slam = nil
      theme(s)
      assert.is_true(near(herald:ClearTime("Open"), 0.9), "the banner gone")
      assert.is_true(near(herald:ClearTime("Close"), 0.95), "the gate faded")
    end)

    it("lists in its key tables every key the test herald gives", function()
      for _, list in ipairs({ "KEYS", "OPEN_KEYS", "BANNER_KEYS", "INSET_KEYS", "ROLL_KEYS", "ROD_KEYS", "RIPPLE_KEYS",
        "SWAY_KEYS", "FLARE_KEYS", "CORE_KEYS", "RING_KEYS", "RAYS_KEYS", "MOTES_KEYS", "CLOSE_KEYS", "DRAWBRIDGE_KEYS",
        "PORTCULLIS_KEYS", "SLAM_KEYS", "DUST_KEYS", "GLINT_KEYS" }) do
        assert.are.equal("table", type(herald[list]), list)
      end
      -- Every key the Spec herald gives is one of them.
      local function each(spec, keys, name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      local O, C = HERALD.Open, HERALD.Close
      each(HERALD, herald.KEYS, "Herald")
      each(O, herald.OPEN_KEYS, "Open")
      each(O.Banner, herald.BANNER_KEYS, "Banner")
      each(O.Banner.Inset, herald.INSET_KEYS, "Inset")
      each(O.Banner.Roll, herald.ROLL_KEYS, "Roll")
      each(O.Banner.Rod, herald.ROD_KEYS, "Rod")
      each(O.Banner.Ripple, herald.RIPPLE_KEYS, "Ripple")
      each(O.Banner.Sway, herald.SWAY_KEYS, "Sway")
      each(O.Flare, herald.FLARE_KEYS, "Flare")
      each(O.Flare.Core, herald.CORE_KEYS, "Core")
      each(O.Flare.Ring, herald.RING_KEYS, "Ring")
      each(O.Flare.Rays, herald.RAYS_KEYS, "Rays")
      each(O.Flare.Motes, herald.MOTES_KEYS, "Motes")
      each(C, herald.CLOSE_KEYS, "Close")
      each(C.Drawbridge, herald.DRAWBRIDGE_KEYS, "Drawbridge")
      each(C.Portcullis, herald.PORTCULLIS_KEYS, "Portcullis")
      each(C.Slam, herald.SLAM_KEYS, "Slam")
      each(C.Slam.Dust, herald.DUST_KEYS, "Dust")
      each(C.Slam.Glint, herald.GLINT_KEYS, "Glint")
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels and the other engines' layers, taking no mouse", function()
      local layer = herald:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(25, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
      assert.are.equal(layer, herald:Layer())
      assert.is_not_nil(layer.driver)
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = herald:Begin(panelOn(), phase)
        for _, t in ipairs(textures(run)) do
          assert.are.equal(herald:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("the banner unfurling", function()
    local run

    before_each(function()
      run = herald:Begin(panelOn(), "Open")
    end)

    after_each(function()
      run:Release()
    end)

    -- The banner's rect, its Inset in from the body: the inner side (the left, on the right of the screen) 10, the outer 20.
    local BL, BR, BT, BB = 1010, 1380, 900, 300

    -- How far down it has unrolled t seconds in: easing out over its Unfurl.
    local function unrolled(t)
      local x = math.max(0, math.min(1, (t - 0) / 0.5))
      return 1 - (1 - x) * (1 - x)
    end

    -- Where its cloth is moved across at v (0 at its rod, 1 at its hem) t seconds in: its ripple and its sway.
    local function across(v, t)
      local ripple = 6 * v * math.exp(-3 * t) * math.sin(2 * math.pi * (1.5 * v - 2 * t))
      local sway = 2 * v * math.sin(2 * math.pi * 1.5 * t)
      return ripple + sway
    end

    local function shownRows()
      local out = {}
      for _, row in ipairs(run.rows) do
        if row.texture:IsShown() then table.insert(out, row) end
      end
      return out
    end

    it("cuts its cloth into Rows strips of its art", function()
      assert.are.equal(4, #run.rows)
      for _, row in ipairs(run.rows) do
        assert.are.equal("banner.png", row.texture:GetTexture())
        assert.are.equal("BLEND", row.texture:GetBlendMode())
      end
    end)

    it("starts rolled up on its rod at the top of the body", function()
      run:Unfold(0)
      assert.are.equal(0, #shownRows())
      assert.is_true(run.rod:IsShown())
      assert.is_true(run.roll:IsShown())
      local l, r, b, t = box(run.rod)
      assert.is_true(near(l, BL - 8) and near(r, BR + 8), "its Overhang past the cloth each side")
      assert.is_true(near(b, BT - 5) and near(t, BT + 5), "Height, across the cloth's top")
      local _, ry = middle(run.roll)
      assert.is_true(near(ry, BT), "the roll at the top")
    end)

    it("unrolls down from the top, showing the art from its top to the reveal line, never stretched", function()
      local t = 0.2
      run:Unfold(t)
      local u = unrolled(t)
      local reveal = BT - u * (BT - BB)
      local rows = shownRows()
      assert.are.equal(math.ceil(u * 4 - 1e-9), #rows)
      local bottom = math.huge
      for _, row in ipairs(rows) do
        local c = corners(row.texture)
        local _, v1, _, v2, _, v3, _, v4 = row.texture:GetTexCoord()
        -- Each corner's v is where it lies down the banner.
        for i, v in ipairs({ v1, v2, v3, v4 }) do
          assert.is_true(near(c[i][2], BT - v * (BT - BB)), "on its art where it lies")
          bottom = math.min(bottom, c[i][2])
        end
      end
      assert.is_true(near(bottom, reveal), "down to the reveal line: " .. bottom .. " not " .. reveal)
      local _, ry = middle(run.roll)
      assert.is_true(near(ry, reveal), "the roll rides the reveal line")
    end)

    it("lies over the whole body once unrolled, its roll gone", function()
      run:Unfold(0.5)
      local rows = shownRows()
      assert.are.equal(4, #rows)
      local _, _, b = box(rows[4].texture)
      local _, _, _, t = box(rows[1].texture)
      assert.is_true(near(b, BB, 0.5) and near(t, BT, 0.5))
      assert.is_false(run.roll:IsShown())
    end)

    it("ripples and sways across, still at its rod, decaying as it goes", function()
      for _, t in ipairs({ 0.1, 0.3, 0.5 }) do
        run:Unfold(t)
        for _, row in ipairs(shownRows()) do
          local c = corners(row.texture)
          local _, v1, _, v2 = row.texture:GetTexCoord()
          assert.is_true(near(c[1][1], BL + across(v1, t)), "upper left at " .. t)
          assert.is_true(near(c[2][1], BL + across(v2, t)), "lower left at " .. t)
          assert.is_true(near(c[3][1], BR + across(v1, t)), "upper right at " .. t)
        end
      end
      run:Unfold(0.3)
      assert.is_true(near(corners(run.rows[1].texture)[1][1], BL), "fixed at the rod")
    end)

    it("shades its strips by the ripple, less as it decays", function()
      run:Unfold(0.3)
      local shades = {}
      for _, row in ipairs(shownRows()) do
        local r = row.texture:GetVertexColor()
        assert.is_true(r <= 1 + 1e-9 and r >= 0.8 - 1e-9, "by up to its Shade")
        shades[string.format("%.4f", r)] = true
      end
      local n = 0
      for _ in pairs(shades) do n = n + 1 end
      assert.is_true(n > 1, "strips shaded apart")
    end)

    it("scrolls its roll round as it unrolls, and draws it thinner", function()
      run:Unfold(0.1)
      local _, top1 = run.roll:GetTexCoord()
      local _, _, b1, t1 = box(run.roll)
      run:Unfold(0.3)
      local _, top2 = run.roll:GetTexCoord()
      local _, _, b2, t2 = box(run.roll)
      assert.is_true(top1 ~= top2, "turning")
      assert.are.equal("REPEAT", run.roll._wrapV)
      assert.is_true(t2 - b2 < t1 - b1, "thinner")
      assert.is_true(near(t1 - b1, 20 * (1 - 0.5 * unrolled(0.1))))
    end)

    it("lifts and fades away over its Away as the panel shows", function()
      run:Unfold(0.5)
      local _, _, _, top = box(run.rows[1].texture)
      local full = alpha(run.rows[1].texture)
      run:Unfold(0.75)
      local _, _, _, lifted = box(run.rows[1].texture)
      local a = smoothstep(0.6, 0.9, 0.75)
      assert.is_true(near(lifted - top, 30 * a, 1e-3) or lifted - top > 0, "lifting")
      assert.is_true(near(alpha(run.rows[1].texture), full * (1 - a), 1e-6))
      assert.is_true(near(alpha(run.rod), (1 - a)), "the rod with it")
      run:Unfold(0.9)
      for _, row in ipairs(run.rows) do
        assert.is_false(row.texture:IsShown(), "gone")
      end
      assert.is_false(run.rod:IsShown())
    end)

    it("fades its rod and roll in over In", function()
      local s = copy(HERALD)
      s.Open.Banner.In = 0.1
      theme(s)
      local fading = herald:Begin(panelOn(), "Open")
      fading:Unfold(0.05)
      assert.is_true(near(alpha(fading.rod), 0.5))
      fading:Release()
    end)

    it("says the panel is unseen until its Reveal, then shows it, whole by the lock", function()
      assert.are.equal(0, run:Unfold(0))
      assert.are.equal(0, run:Unfold(0.55))
      assert.is_true(near(run:Unfold(0.65), 0.5))
      assert.are.equal(1, run:Unfold(0.75))
      assert.are.equal(1, run:Unfold(1))
    end)

    it("keeps every quad the right way round", function()
      for t = 0, 0.9, 0.05 do
        run:Unfold(t)
        for _, tex in ipairs(textures(run)) do
          if tex:IsShown() then
            assert.is_true(rightWayRound(tex), "at " .. t)
          end
        end
      end
    end)

    it("draws at the panel's scale", function()
      local small = herald:Begin(panelOn("RIGHT", 0.5), "Open")
      small:Unfold(0)
      local l, r, b, t = box(small.rod)
      assert.is_true(near(t - b, 5), "half its Height")
      assert.is_true(near(l, 1000 + 5 - 4), "half its Inset and Overhang")
      assert.is_true(near(r, 1200 - 10 + 4))
      small:Release()
    end)
  end)

  describe("the trumpet flare", function()
    local run

    before_each(function()
      run = herald:Begin(panelOn(), "Open")
    end)

    after_each(function()
      run:Release()
    end)

    -- From the banner's Center: half across it, 0.4 down it.
    local CX, CY = 1010 + 0.5 * 370, 900 - 0.4 * 600

    it("is nothing before its At", function()
      run:Unfold(0.44)
      for _, key in ipairs({ "core", "ring" }) do
        assert.is_false(run[key]:IsShown(), key)
      end
      for _, list in ipairs({ run.rays, run.motes }) do
        for _, item in ipairs(list) do
          assert.is_false(item.texture:IsShown())
        end
      end
    end)

    it("is light: drawn in its colors, added", function()
      for _, key in ipairs({ "core", "ring" }) do
        assert.are.equal("ADD", run[key]:GetBlendMode(), key)
      end
      assert.are.equal("glow.png", run.core:GetTexture())
      assert.are.equal("ring.png", run.ring:GetTexture())
      assert.are.equal(12, #run.rays)
      assert.are.equal(24, #run.motes)
      assert.are.equal("ADD", run.rays[1].texture:GetBlendMode())
      assert.are.equal("mote.png", run.motes[1].texture:GetTexture())
      run:Unfold(0.5)
      local r, g, b = run.core:GetVertexColor()
      assert.are.same({ 1, 0.95, 0.72 }, { r, g, b })
      local gr, gg, gb = style:RGBA("Gold")
      r, g, b = run.ring:GetVertexColor()
      assert.are.same({ gr, gg, gb }, { r, g, b })
    end)

    it("bursts a core of light at the lion, swiftly in and slowly out", function()
      run:Unfold(0.47)
      local x, y = middle(run.core)
      assert.is_true(near(x, CX) and near(y, CY))
      local l, r = box(run.core)
      assert.is_true(near(r - l, 90))
      local early = alpha(run.core)
      run:Unfold(0.45 + 0.075)
      assert.is_true(near(alpha(run.core), 1), "full at the end of its rise")
      assert.is_true(early < 1)
      run:Unfold(0.8)
      local late = alpha(run.core)
      assert.is_true(late > 0 and late < 1)
      run:Unfold(0.95)
      assert.is_false(run.core:IsShown(), "out at its Time")
    end)

    it("throws a ring out from it, From to To across over its Time, fading", function()
      run:Unfold(0.45)
      local l, r = box(run.ring)
      assert.is_true(near(r - l, 20))
      local x = 0.5
      run:Unfold(0.45 + 0.35 * x)
      l, r = box(run.ring)
      assert.is_true(near(r - l, 20 + 240 * (1 - (1 - x) ^ 2)))
      assert.is_true(near(alpha(run.ring), 1 - x))
      local mx, my = middle(run.ring)
      assert.is_true(near(mx, CX) and near(my, CY))
      run:Unfold(0.8)
      assert.is_false(run.ring:IsShown())
    end)

    it("fans its rays out from it, turning by Spin, each its own length", function()
      local function direction(ray)
        local c = corners(ray.texture)
        -- From the middle of its base (lower corners) to the middle of its tip (upper corners).
        local bx, by = (c[2][1] + c[4][1]) / 2, (c[2][2] + c[4][2]) / 2
        local tx, ty = (c[1][1] + c[3][1]) / 2, (c[1][2] + c[3][2]) / 2
        return bx, by, tx, ty
      end
      local lengths = {}
      -- Grown by then (over the first 0.3 of their Time).
      for _, t in ipairs({ 0.75, 0.9 }) do
        run:Unfold(t)
        for _, ray in ipairs(run.rays) do
          assert.is_true(ray.texture:IsShown())
          local bx, by, tx, ty = direction(ray)
          assert.is_true(near(bx, CX) and near(by, CY), "from the core")
          local angle = math.atan2(ty - by, tx - bx)
          local want = ray.angle + math.rad(20) * (t - 0.45)
          local diff = (angle - want + math.pi) % (2 * math.pi) - math.pi
          assert.is_true(near(diff, 0, 1e-6), "turning by Spin")
          local length = math.sqrt((tx - bx) ^ 2 + (ty - by) ^ 2)
          assert.is_true(length <= 220 + 1e-6 and length >= 220 * 0.7 - 1e-6, "its own length, within Vary")
          lengths[string.format("%.3f", length)] = true
          local c = corners(ray.texture)
          assert.is_true(near(math.sqrt((c[1][1] - c[3][1]) ^ 2 + (c[1][2] - c[3][2]) ^ 2), 26), "Width across")
        end
      end
      local n = 0
      for _ in pairs(lengths) do n = n + 1 end
      assert.is_true(n > 6)
      -- Spread round evenly.
      local a1, a2 = run.rays[1].angle, run.rays[2].angle
      assert.is_true(near((a2 - a1) % (2 * math.pi), 2 * math.pi / 12))
      run:Unfold(0.45 + 0.6)
      assert.is_false(run.rays[1].texture:IsShown(), "out at its Time")
    end)

    it("bursts its motes out from it, each at its own speed, fading over its own life", function()
      local t = 0.45 + 0.2
      run:Unfold(t)
      for _, mote in ipairs(run.motes) do
        assert.is_true(mote.speed >= 40 and mote.speed <= 160)
        assert.is_true(mote.life >= 0.4 and mote.life <= 0.9)
        local x, y = middle(mote.texture)
        assert.is_true(near(math.sqrt((x - CX) ^ 2 + (y - CY) ^ 2), mote.speed * 0.2, 1e-6), "flying out")
        assert.is_true(near(alpha(mote.texture), 1 - 0.2 / mote.life))
      end
      run:Unfold(0.45 + 0.5)
      local gone, left = 0, 0
      for _, mote in ipairs(run.motes) do
        if mote.texture:IsShown() then left = left + 1 else gone = gone + 1 end
      end
      assert.is_true(gone > 0 and left > 0, "each out at its own life")
    end)

    it("pulls its motes down by Gravity", function()
      local s = copy(HERALD)
      s.Open.Flare.Motes.Gravity = 100
      theme(s)
      local falling = herald:Begin(panelOn(), "Open")
      falling:Unfold(0.65)
      local mote = falling.motes[1]
      local _, y = middle(mote.texture)
      assert.is_true(near(y, CY + math.sin(mote.angle) * mote.speed * 0.2 - 0.5 * 100 * 0.04))
      falling:Release()
    end)

    it("flares from the body without a banner", function()
      local s = copy(HERALD)
      s.Open.Banner = nil
      theme(s)
      local bare = herald:Begin(panelOn(), "Open")
      assert.are.equal(0, #bare.rows)
      assert.is_nil(bare.rod)
      bare:Unfold(0.5)
      local x, y = middle(bare.core)
      assert.is_true(near(x, 1200) and near(y, 900 - 0.4 * 600))
      bare:Release()
    end)

    it("bursts only with its parts: none without a Flare", function()
      local s = copy(HERALD)
      s.Open.Flare = nil
      theme(s)
      local plain = herald:Begin(panelOn(), "Open")
      assert.is_nil(plain.core)
      assert.are.equal(0, #plain.rays)
      plain:Unfold(0.5)
      plain:Release()
    end)
  end)

  describe("from the other side of the screen", function()
    -- The panel's inner side is away from its screen's edge: a panel on the left of the screen draws everything mirrored
    -- about the middle of its body, art and all.
    it("mirrors every part about the body's middle", function()
      local function snapshot(run)
        local out = {}
        for _, tex in ipairs(textures(run)) do
          if tex:IsShown() then
            local c = corners(tex)
            local entry = {}
            for _, p in ipairs(c) do table.insert(entry, { p[1], p[2] }) end
            table.insert(out, entry)
          else
            table.insert(out, false)
          end
        end
        return out
      end
      for _, phase in ipairs({ "Open", "Close" }) do
        herald:Init()
        local seed = 3
        herald.Random = function()
          seed = (seed * 16807) % 2147483647
          return seed / 2147483647
        end
        local right = herald:Begin(panelOn("RIGHT"), phase)
        seed = 3
        local left = herald:Begin(panelOn("LEFT"), phase)
        for _, t in ipairs({ 0.1, 0.3, 0.5, 0.7, 0.85 }) do
          right:Draw(t)
          left:Draw(t)
          local a, b = snapshot(right), snapshot(left)
          assert.are.equal(#a, #b)
          for i = 1, #a do
            assert.are.equal(a[i] == false, b[i] == false, phase .. " shown alike at " .. t)
            if a[i] then
              -- Each corner reflected: x about 1200, y the same (the quad's corners may swap to stay the right way round).
              local seen = {}
              for _, p in ipairs(a[i]) do seen[string.format("%.4f,%.4f", 2400 - p[1], p[2])] = true end
              for _, p in ipairs(b[i]) do
                assert.is_true(seen[string.format("%.4f,%.4f", p[1], p[2])] == true, phase .. " mirrored at " .. t)
              end
            end
          end
        end
        right:Release()
        left:Release()
      end
    end)

    it("turns its art over with it, so the lion faces the other way", function()
      local right = herald:Begin(panelOn("RIGHT"), "Open")
      local left = herald:Begin(panelOn("LEFT"), "Open")
      right:Unfold(0.5)
      left:Unfold(0.5)
      -- Where u = 0 lies: on the left of a panel on the right of the screen, on the right of one on its left.
      local function leftmostU(t)
        local c = corners(t)
        local u = { t:GetTexCoord() }
        local best, bu = math.huge, nil
        for i = 1, 4 do
          if c[i][1] < best then best, bu = c[i][1], u[2 * i - 1] end
        end
        return bu
      end
      assert.are.equal(0, leftmostU(right.rows[2].texture))
      assert.are.equal(1, leftmostU(left.rows[2].texture))
      right:Release()
      left:Release()
    end)
  end)

  describe("lingering after the open", function()
    it("lives on by itself from the panel's part, its rays and motes fading, then gives everything back", function()
      local run = herald:Begin(panelOn(), "Open")
      run:Unfold(0.75)
      run:Linger(0.75)
      assert.is_true(herald.living[run])
      assert.is_not_nil(driver():GetScript("OnUpdate"))
      step(0.1)
      assert.is_true(run.rays[1].texture:IsShown(), "its rays still out at 0.85")
      local held = textures(run)
      step(0.3)
      assert.is_true(herald.living[run], "a mote still out at 1.15")
      step(0.25)
      assert.is_nil(herald.living[run], "all out by " .. OPEN_CLEAR)
      assert.is_nil(driver():GetScript("OnUpdate"), "the driver stopped with the last")
      for _, t in ipairs(held) do
        assert.is_false(t:IsShown())
      end
    end)

    it("lingers from the panel's part when not told when", function()
      local run = herald:Begin(panelOn(), "Open")
      run:Linger()
      assert.is_true(near(run.elapsed, 0.75))
      run:Release()
    end)

    it("keeps its own spec, so a theme changing under it is no error", function()
      local run = herald:Begin(panelOn(), "Open")
      run:Unfold(0.5)
      run:Linger(0.75)
      UseNextTheme()
      assert.is_nil(herald:Spec())
      step(0.1)
      step(0.1)
      assert.is_true(herald.living[run])
      step(1)
      assert.is_nil(herald.living[run])
    end)

    it("keeps drawing a run begun before its theme went", function()
      local run = herald:Begin(panelOn(), "Open")
      UseNextTheme()
      for t = 0, 0.75, 0.05 do
        run:Unfold(t)
      end
      run:Release()
    end)
  end)

  describe("the drawbridge rising (the panel's part of the close)", function()
    local run

    before_each(function()
      run = herald:Begin(panelOn(), "Close")
    end)

    after_each(function()
      run:Release()
    end)

    it("lies flat at the body's bottom edge before it rises", function()
      run:Raise(0)
      assert.is_false(run.bridge:IsShown(), "edge on: nothing to see")
      assert.are.equal("bridge.png", run.bridge:GetTexture())
    end)

    it("swings up from its hinge, its far edge wider while it leans toward the viewer", function()
      local t = 0.2
      run:Raise(t)
      assert.is_true(run.bridge:IsShown())
      local c = corners(run.bridge)
      local x = t / 0.28
      local e = x * x
      local phi = (1 - e) * math.pi / 2
      local p = 1 + 0.35 * math.sin(phi)
      -- Its hinge: the body's bottom edge.
      assert.is_true(near(c[2][1], 1000) and near(c[2][2], 300))
      assert.is_true(near(c[4][1], 1400) and near(c[4][2], 300))
      -- Its far edge: up by its height foreshortened, wider by Lean.
      assert.is_true(near(c[1][2], 300 + 600 * math.cos(phi) * p))
      assert.is_true(near(c[3][1] - c[1][1], 400 * p))
      assert.is_true(near((c[1][1] + c[3][1]) / 2, 1200), "about its middle")
      local r = run.bridge:GetVertexColor()
      assert.is_true(near(r, 0.6 + 0.4 * math.cos(phi)), "shaded by Lit as it leans")
      assert.is_true(rightWayRound(run.bridge))
    end)

    it("stands over the body when the panel hides", function()
      run:Raise(0.28)
      local l, r, b, t = box(run.bridge)
      assert.is_true(near(l, 1000) and near(r, 1400) and near(b, 300) and near(t, 900))
      assert.is_true(near(run.bridge:GetVertexColor(), 1))
    end)

    it("covers a Margin past the body", function()
      local s = copy(HERALD)
      s.Close.Drawbridge.Margin = 12
      theme(s)
      local wide = herald:Begin(panelOn(), "Close")
      wide:Raise(0.28)
      local l, r, b, t = box(wide.bridge)
      assert.is_true(near(l, 988) and near(r, 1412) and near(b, 288) and near(t, 912))
      wide:Release()
    end)

    it("fades the panel out under it as it rises: gone when it stands", function()
      assert.are.equal(1, run:Raise(0))
      local x = 0.5
      assert.is_true(near(run:Raise(0.28 * x), 1 - x * x))
      assert.are.equal(0, run:Raise(0.28))
    end)

    it("draws nothing else before the panel hides", function()
      run:Raise(0.27)
      assert.is_false(run.gate:IsShown())
      assert.is_false(run.glint:IsShown())
      for _, d in ipairs(run.dust) do
        assert.is_false(d.texture:IsShown())
      end
    end)
  end)

  describe("the portcullis dropping (alone on the layer)", function()
    local run

    before_each(function()
      run = herald:Begin(panelOn(), "Close")
      run:Raise(0.28)
      run:Linger(0.28)
    end)

    after_each(function()
      run:Release()
    end)

    it("carries on by itself from when the panel hid", function()
      assert.is_true(herald.living[run])
      assert.is_true(near(run.elapsed, 0.28))
      assert.is_not_nil(driver():GetScript("OnUpdate"))
    end)

    it("drops from the top with gravity, out of its slot, its bottom first", function()
      run:Draw(0.28)
      assert.is_false(run.gate:IsShown(), "still in its slot")
      local x = 0.5
      run:Draw(0.28 + 0.2 * x)
      local l, r, b, t = box(run.gate)
      assert.is_true(near(l, 1000) and near(r, 1400))
      assert.is_true(near(b, 900 - 600 * x * x), "falling faster and faster: " .. b)
      assert.is_true(near(t, 900), "hanging from the top")
      local _, v0 = run.gate:GetTexCoord()
      assert.is_true(near(v0, 1 - x * x), "the bottom of its art, the spikes, first")
      assert.are.equal("gate.png", run.gate:GetTexture())
      local _, sub = run.gate:GetDrawLayer()
      local _, bridgeSub = run.bridge:GetDrawLayer()
      assert.is_true(sub > bridgeSub, "in front of the drawbridge")
    end)

    it("slams at the bottom, overshoots once and bounces once, then rests", function()
      run:Draw(0.48)
      local _, _, b = box(run.gate)
      assert.is_true(near(b, 300))
      local lowest, highest = math.huge, -math.huge
      for t = 0.48, 0.6, 0.005 do
        run:Draw(t)
        local _, _, bb = box(run.gate)
        -- Its shake set aside.
        bb = bb - run.shakeY
        lowest, highest = math.min(lowest, bb), math.max(highest, bb)
      end
      assert.is_true(lowest < 300 - 1 and lowest >= 300 - 6 - 1e-6, "past the bottom by up to Overshoot: " .. lowest)
      assert.is_true(highest > 300 + 0.1, "back up: " .. highest)
      run:Draw(0.48 + 0.12)
      _, _, b = box(run.gate)
      assert.is_true(near(b, 300, 1e-6), "at rest")
    end)

    it("shakes the gate a little at the slam, less and less, at most Shake", function()
      local most = 0
      for t = 0.48, 0.63, 0.005 do
        run:Draw(t)
        local d = math.sqrt(run.shakeX ^ 2 + run.shakeY ^ 2)
        most = math.max(most, d)
        assert.is_true(d <= 2 + 1e-9, "within Shake")
      end
      assert.is_true(most > 1, "shaken")
      run:Draw(0.48 + 0.01)
      local early = math.sqrt(run.shakeX ^ 2 + run.shakeY ^ 2)
      run:Draw(0.48 + 0.1)
      local late = math.sqrt(run.shakeX ^ 2 + run.shakeY ^ 2)
      assert.is_true(late < early)
      run:Draw(0.48 + 0.15)
      assert.are.equal(0, run.shakeX)
      assert.are.equal(0, run.shakeY)
      run:Draw(0.48 + 0.05)
      local l = box(run.bridge)
      assert.is_true(near(l, 1000 + run.shakeX), "the drawbridge shaken with it")
      assert.is_true(run.shakeX ~= 0)
    end)

    it("raises Count puffs of dust along the bottom edge at the slam, corners first, drifting out and fading", function()
      assert.are.equal(10, #run.dust)
      run:Draw(0.47)
      for _, d in ipairs(run.dust) do
        assert.is_false(d.texture:IsShown(), "not before the slam")
      end
      run:Draw(0.48)
      for i, d in ipairs(run.dust) do
        local x, y = middle(d.texture)
        assert.is_true(near(y, 300), "on the bottom edge")
        assert.is_true(x >= 1000 - 1e-6 and x <= 1400 + 1e-6)
        if i == 1 then assert.is_true(near(x, 1000), "a corner") end
        if i == 2 then assert.is_true(near(x, 1400), "the other") end
        assert.are.equal("dust.png", d.texture:GetTexture())
      end
      run:Draw(0.48 + 0.2)
      for _, d in ipairs(run.dust) do
        local x, y = middle(d.texture)
        assert.is_true((x - 1200) * (d.x - 1200) >= 0 and math.abs(x - 1200) >= math.abs(d.x - 1200) - 1e-6, "out")
        assert.is_true(y >= 300, "up a little")
        assert.is_true(near(alpha(d.texture), 0.8 * (1 - 0.2 / d.life)))
      end
      run:Draw(0.48 + 0.6)
      for _, d in ipairs(run.dust) do
        assert.is_false(d.texture:IsShown(), "settled by its Life")
      end
    end)

    it("glints gold along the spikes, from the inner side across", function()
      run:Draw(0.48 + 0.05)
      assert.is_true(run.glint:IsShown())
      assert.are.equal("ADD", run.glint:GetBlendMode())
      local x, y = middle(run.glint)
      assert.is_true(near(x, 1000 + 400 * 0.25), "a quarter across")
      assert.is_true(near(y, 300 + run.shakeY))
      assert.is_true(near(alpha(run.glint), math.sin(math.pi * 0.25)))
      run:Draw(0.48 + 0.2)
      assert.is_false(run.glint:IsShown())
    end)

    it("fades the gate over its Fade, then gives everything back", function()
      run:Draw(0.6)
      assert.is_true(near(alpha(run.gate), 1))
      run:Draw(0.775)
      assert.is_true(near(alpha(run.gate), 0.5))
      assert.is_true(near(alpha(run.bridge), 0.5))
      local held = textures(run)
      step(0.5)
      assert.is_true(herald.living[run], "its dust still settling at 0.78")
      step(0.31)
      assert.is_nil(herald.living[run], "all out by " .. CLOSE_CLEAR)
      assert.is_nil(driver():GetScript("OnUpdate"))
      for _, t in ipairs(held) do
        assert.is_false(t:IsShown())
      end
    end)

    it("keeps every quad the right way round", function()
      for t = 0.28, 1.05, 0.01 do
        run:Draw(t)
        for _, tex in ipairs(textures(run)) do
          if tex:IsShown() then
            assert.is_true(rightWayRound(tex), "at " .. t)
          end
        end
      end
    end)

    it("keeps its own spec, so a theme changing under the falling gate is no error", function()
      UseNextTheme()
      step(0.1)
      step(0.1)
      assert.is_true(herald.living[run])
    end)
  end)

  describe("a gate with fewer parts", function()
    it("slams as the drawbridge stands, without a portcullis", function()
      local s = copy(HERALD)
      s.Close.Portcullis = nil
      theme(s)
      local run = herald:Begin(panelOn(), "Close")
      assert.is_nil(run.gate)
      run:Draw(0.28)
      assert.is_true(run.dust[1].texture:IsShown(), "dust as it shuts")
      run:Draw(0.29)
      assert.is_true(run.shakeX ~= 0 or run.shakeY ~= 0)
      run:Release()
    end)

    it("draws no slam without one", function()
      local s = copy(HERALD)
      s.Close.Slam = nil
      theme(s)
      local run = herald:Begin(panelOn(), "Close")
      assert.are.equal(0, #run.dust)
      assert.is_nil(run.glint)
      run:Draw(0.5)
      assert.are.equal(0, run.shakeX)
      run:Release()
    end)
  end)

  describe("its pools", function()
    it("gives its textures back hidden, and takes them again, making none", function()
      -- The pool outlives Init, so it may hold textures from before: the run takes from it first.
      local before = #herald.pool
      local run = herald:Begin(panelOn(), "Open")
      run:Unfold(0.5)
      local held = textures(run)
      run:Release()
      for _, t in ipairs(held) do
        assert.is_false(t:IsShown())
      end
      local pooled = #herald.pool
      assert.are.equal(math.max(before, #held), pooled, "every texture it took, given back")
      local regions = select("#", herald:Layer():GetRegions())
      local again = herald:Begin(panelOn(), "Open")
      assert.are.equal(regions, select("#", herald:Layer():GetRegions()), "the same run makes none")
      again:Release()
      assert.are.equal(pooled, #herald.pool)
    end)

    it("does nothing given back twice", function()
      local run = herald:Begin(panelOn(), "Close")
      run:Release()
      local n = #herald.pool
      run:Release()
      assert.are.equal(n, #herald.pool)
    end)

    it("can be given back at any time, part way through anything", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        for t = 0, 1.4, 0.07 do
          local run = herald:Begin(panelOn(), phase)
          run:Draw(t)
          run:Release()
          for _, tex in ipairs(herald.pool) do
            assert.is_false(tex:IsShown())
          end
          run:Draw(t)
        end
      end
    end)

    it("lets go of what lingers when it starts again", function()
      local run = herald:Begin(panelOn(), "Open")
      run:Unfold(0.75)
      run:Linger(0.75)
      herald:Init()
      assert.is_nil(next(herald.living))
      assert.are.equal(0, #run.rows, "given back")
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)

    it("lets a run go at once when it lingers past its last part", function()
      local run = herald:Begin(panelOn(), "Close")
      run:Linger(5)
      assert.is_nil(herald.living[run])
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)

  -- What the bug review of the hooks found (tools/spec/herald_hooks_spec.lua has the rest; next-themes-human.md).
  describe("after the review", function()
    -- Finding 1: a panel's lingering runs are given back when it opens or closes again.
    it("knows each run's panel, and gives back only that panel's lingering runs", function()
      local a, b = panelOn(), panelOn("LEFT")
      local ra = herald:Begin(a, "Close")
      local rb = herald:Begin(b, "Close")
      assert.are.equal(a, ra.panel)
      ra:Linger(0.28)
      rb:Linger(0.28)
      herald:ReleasePanel(a)
      assert.is_nil(herald.living[ra])
      assert.is_true(ra.released)
      assert.is_true(herald.living[rb], "another panel's run left alone")
      herald:ReleasePanel(b)
      step(0.01)
      assert.is_nil(driver():GetScript("OnUpdate"), "the driver stopped with the last")
    end)

    -- Finding 2: an error in a lingering run's draw gives that run back and is reported once; the others go on.
    it("gives back a lingering run whose draw fails, reports it once, and keeps the others going", function()
      local bad = copy(HERALD)
      bad.Close.Slam.Shake = "2x"
      theme(bad)
      local broken = herald:Begin(panelOn(), "Close")
      theme(copy(HERALD))
      local good = herald:Begin(panelOn("LEFT"), "Close")
      broken:Linger(0.28)
      good:Linger(0.28)
      local reports = {}
      local saved = herald.OnError
      herald.OnError = function(err) table.insert(reports, tostring(err)) end
      for _ = 1, 4 do
        assert.has_no.errors(function() step(0.05) end)
      end
      herald.OnError = saved
      assert.are.equal(1, #reports, "once")
      assert.is_nil(herald.living[broken])
      assert.is_true(broken.released)
      assert.is_true(herald.living[good], "the other still lingers")
      assert.is_not_nil(driver():GetScript("OnUpdate"))
    end)

    it("names a number that is no number, and a pair that is no pair, wherever it is", function()
      local s = copy(HERALD)
      s.Close.Slam.Shake = "2x"
      s.Open.Banner.Rows = "16"
      s.Open.Flare.Center = { 0.5, "x" }
      s.Open.Banner.Inset.Inner = true
      s.Close.Drawbridge.Lean = {}
      local problems = herald:Check(s)
      local joined = table.concat(problems, "; ")
      for _, want in ipairs({ "Panel.Herald.Close.Slam.Shake: a number", "Panel.Herald.Open.Banner.Rows: a number",
        "Panel.Herald.Open.Flare.Center: two numbers", "Panel.Herald.Open.Banner.Inset.Inner: a number",
        "Panel.Herald.Close.Drawbridge.Lean: a number" }) do
        assert.is_true(joined:find(want, 1, true) ~= nil, want .. " in " .. joined)
      end
      s = copy(HERALD)
      s.Open.Flare.Center = { 0.6, 0.383 }
      assert.are.same({}, herald:Check(s), "a place, not a range: in any order")
    end)

    -- Finding 4: a pooled texture's wrap modes are set every time it is painted, never left to a nil.
    it("sets each texture's wrap modes as it paints it: only the roll repeats, down it", function()
      local first = herald:Begin(panelOn(), "Open")
      first:Release()
      for _ = 1, 2 do
        local run = herald:Begin(panelOn(), "Open")
        for _, row in ipairs(run.rows) do
          assert.are.same({ "CLAMP", "CLAMP" }, { row.texture._wrapH, row.texture._wrapV })
        end
        assert.are.same({ "CLAMP", "REPEAT" }, { run.roll._wrapH, run.roll._wrapV })
        for _, key in ipairs({ "rod", "core", "ring" }) do
          assert.are.same({ "CLAMP", "CLAMP" }, { run[key]._wrapH, run[key]._wrapV }, key)
        end
        run:Release()
      end
    end)
  end)

  -- The second review (of the fixes alone; next-themes-human.md, "The bug review").
  describe("after the second review", function()
    it("names a part that is no table", function()
      local s = copy(HERALD)
      s.Open.Banner = true
      s.Close.Slam = 5
      local joined = table.concat(herald:Check(s), "; ")
      assert.is_true(joined:find("Panel.Herald.Open.Banner: a table", 1, true) ~= nil, joined)
      assert.is_true(joined:find("Panel.Herald.Close.Slam: a table", 1, true) ~= nil, joined)
      assert.is_true(table.concat(herald:Check({ Open = "x", Close = { Hide = 0.3 } }), "; ")
        :find("Panel.Herald.Open: a table", 1, true) ~= nil)
    end)

    -- A window the engine divides by its length (smoothstep, or a share through it) must not be empty; a range a value
    -- is picked from may be one number twice.
    it("names a window whose two ends are the same, and takes a range that is one number", function()
      local s = copy(HERALD)
      s.Open.Reveal = { 0.5, 0.5 }
      s.Open.Banner.Unfurl = { 0.2, 0.2 }
      s.Open.Banner.Away = { 0.8, 0.8 }
      s.Close.Fade = { 0.9, 0.9 }
      s.Close.Drawbridge.Raise = { 0.28, 0.28 }
      s.Close.Portcullis.Drop = { 0.4, 0.4 }
      local joined = table.concat(herald:Check(s), "; ")
      for _, where in ipairs({ "Open.Reveal", "Open.Banner.Unfurl", "Open.Banner.Away", "Close.Fade",
        "Close.Drawbridge.Raise", "Close.Portcullis.Drop" }) do
        assert.is_true(joined:find("Panel.Herald." .. where .. ": two numbers, the first earlier", 1, true) ~= nil,
          where .. " in " .. joined)
      end
      s = copy(HERALD)
      s.Open.Flare.Motes.Speed = { 50, 50 }
      s.Close.Slam.Dust.Life = { 0.4, 0.4 }
      assert.are.same({}, herald:Check(s))
    end)

    it("gives back what a Begin took when it fails part way", function()
      local s = copy(HERALD)
      s.Open.Flare.Motes.Speed = nil -- read after the banner's strips and the rays have been taken
      theme(s)
      local regions0, pool0 = select("#", herald:Layer():GetRegions()), #herald.pool
      assert.has.errors(function() herald:Begin(panelOn(), "Open") end)
      local made = select("#", herald:Layer():GetRegions()) - regions0
      assert.are.equal(pool0 + made, #herald.pool, "every texture it took, back in the pool")
      for _, t in ipairs(herald.pool) do
        assert.is_false(t:IsShown())
      end
    end)
  end)
end)
