-- rift_spec.lua -- ns.Rift (themes/next/Rift.lua): a Next theme's panel torn out of a void rift as it opens and swallowed
-- by a black hole as it closes (Panel.Rift; the Races - Void Elf theme; asked: "maybe open is the window tearing out of a
-- void rift with whispering tendrils, and close is it collapsing into a singularity and being swallowed by a black
-- hole?"). Opening, a rift tears open down the body's middle; tendrils reach out of it, whispers (runes) drift out, and
-- the window is pulled out of it in strips, unrolling from the slit to its place, the nearest the middle first, as the
-- panel shows. Closing, the body turns to pieces of its own art as it fades; a black hole opens at its middle with a disk
-- spinning round it, and the pieces spiral into it, stretched as they fall, the nearest first; the hole collapses with a
-- flash.
-- Run from a BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = {}
assert(loadfile(THEMES .. "themes/next/Rift.lua"))("BetterBags-Themes", ns)
local rift = ns.Rift

local function copy(t)
  local out = {}
  for k, v in pairs(t) do
    out[k] = type(v) == "table" and copy(v) or v
  end
  return out
end

local RIFT = {
  Open = {
    Reveal = { 0.5, 0.85 },
    Rift = { Texture = "Rift", Color = "Violet", BlendMode = "ADD", Width = 60, Height = 0.8, Tear = { 0, 0.2 },
      Light = { 0, 0.1, 0.6, 0.9 } },
    Strips = { Texture = "Body", Color = "White", Count = 10, Tile = 200, Unfurl = { 0.2, 0.6 }, Stagger = 0.15,
      Away = { 0.6, 0.9 } },
    Tendrils = { Texture = "Tendril", Color = "Violet", Count = 6, Length = { 80, 140 }, Width = 16, Segments = 6,
      Born = { 0.05, 0.25 }, Grow = 0.3, Curl = 60, Wave = 20, Speed = 1.5, Away = { 0.55, 0.88 } },
    Whispers = { Texture = "Runes", Frames = 4, Colors = { "Violet", "Teal" }, Count = 8, Size = { 14, 22 },
      Born = { 0.05, 0.5 }, Life = 0.4, Drift = 60 },
  },
  Close = {
    Hide = 0.3,
    Vanish = { 0.12, 0.28 },
    Pieces = { Texture = "Body", Color = "White", Cells = 100, Jitter = 0.3, Tile = 200, In = { 0.05, 0.12 },
      Pull = { 0.15, 1.2 }, Stagger = 0.4, Swirl = 540, Stretch = 2 },
    Hole = { Texture = "Hole", Color = "Black", Size = 100, Light = { 0, 0.2, 1.0, 1.25 } },
    Disk = { Texture = "Disk", Color = "Violet", BlendMode = "ADD", Size = 260, Spin = -200,
      Light = { 0.05, 0.3, 1.0, 1.25 } },
    Flash = { Texture = "Glow", Color = "White", BlendMode = "ADD", At = 1.2, Size = 240, Time = 0.3 },
  },
}

local OPEN_CLEAR, CLOSE_CLEAR = 0.9, 1.5
-- The body: left 1000, top 900, 400 x 600 (to 300), its middle 1200, 600.
local L, T, B, CX, CY = 1000, 900, 300, 1200, 600

local function near(a, b, eps)
  return math.abs(a - b) <= (eps or 1e-6)
end

local function smoothstep(e0, e1, x)
  local t = math.max(0, math.min(1, (x - e0) / (e1 - e0)))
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
  local c = corners(t)
  return (c[1][1] + c[2][1] + c[3][1] + c[4][1]) / 4, (c[1][2] + c[2][2] + c[3][2] + c[4][2]) / 4
end

-- A triangle's middle: its three corners' (the fourth is on the third).
local function centroid(t)
  local c = corners(t)
  return (c[1][1] + c[2][1] + c[3][1]) / 3, (c[1][2] + c[2][2] + c[3][2]) / 3
end

local function triArea(t)
  local c = corners(t)
  return ((c[2][1] - c[1][1]) * (c[3][2] - c[1][2]) - (c[2][2] - c[1][2]) * (c[3][1] - c[1][1])) / 2
end

local function alpha(t)
  return (select(4, t:GetVertexColor()))
end

local function rightWayRound(t)
  local c = corners(t)
  local ax, ay = c[2][1] - c[1][1], c[2][2] - c[1][2]
  local bx, by = c[3][1] - c[1][1], c[3][2] - c[1][2]
  return ax * by - ay * bx >= -1e-6
end

describe("ns.Rift", function()
  local savedRandom

  local function theme(spec)
    UseNextTheme({
      Palette = { Violet = { 0.6, 0.3, 1, 1 }, Teal = { 0.3, 0.9, 1, 1 } },
      Textures = { Rift = "rift.png", Body = "body.png", Tendril = "tendril.png", Runes = "runes.png", Hole = "hole.png",
        Disk = "disk.png", Glow = "glow.png" },
      Panel = { Rift = spec },
    })
  end

  local function panelOn(side, scale)
    local s = scale or 1
    return { side = side or "RIGHT", BodyRect = function() return 1000, 900, 600 * s, 400 * s, s end }
  end

  local function driver()
    return rift:Layer().driver
  end

  local function step(dt)
    local update = driver():GetScript("OnUpdate")
    if update ~= nil then
      update(driver(), dt)
    end
  end

  local function seeded()
    local seed = 11
    rift.Random = function()
      seed = (seed * 16807) % 2147483647
      return seed / 2147483647
    end
  end

  -- Every shown texture's corners, each once, sorted, for comparing a run with its mirror.
  local function shapes(run, mirror)
    local out = {}
    for _, t in ipairs(run.taken) do
      if t:IsShown() then
        local pts, seen = {}, {}
        for _, p in ipairs(corners(t)) do
          local x = mirror and 2 * CX - p[1] or p[1]
          local key = string.format("%.3f,%.3f", x, p[2])
          if not seen[key] then
            seen[key] = true
            table.insert(pts, key)
          end
        end
        table.sort(pts)
        table.insert(out, table.concat(pts, " "))
      end
    end
    table.sort(out)
    return out
  end

  before_each(function()
    savedRandom = rift.Random
    seeded()
    rift:Init()
    theme(copy(RIFT))
  end)

  after_each(function()
    rift:Init()
    rift.Random = savedRandom
    UseNextTheme()
  end)

  describe("loading", function()
    it("defines nothing, and raises nothing, on a BetterBags without NextStyle", function()
      local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")
      local saved = addon.modules.NextStyle
      addon.modules.NextStyle = nil
      local other = {}
      local ok, err = pcall(assert(loadfile(THEMES .. "themes/next/Rift.lua")), "BetterBags-Themes", other)
      addon.modules.NextStyle = saved
      assert.is_true(ok, tostring(err))
      assert.is_nil(other.Rift)
      assert.is_nil(other.PanelEngines)
    end)

    it("joins the engines the hooks drive", function()
      local with = { PanelEngines = { "another" } }
      assert(loadfile(THEMES .. "themes/next/Rift.lua"))("BetterBags-Themes", with)
      assert.are.same({ "another", with.Rift }, with.PanelEngines)
    end)
  end)

  describe("Check", function()
    local function has(problems, text)
      for _, p in ipairs(problems) do
        if p:find(text, 1, true) then return true end
      end
      return false, table.concat(problems, "; ")
    end

    it("finds nothing wrong with a whole rift", function()
      assert.are.same({}, rift:Check(copy(RIFT)))
    end)

    it("names a key no part has, and a part that is no table", function()
      local s = copy(RIFT)
      s.Open.Tendrils.Colour = "Violet"
      s.Close.Disk.Tilt = 0.4
      s.Close.Hole = 4
      local problems = rift:Check(s)
      assert.is_true(has(problems, "Panel.Rift.Open.Tendrils.Colour: no such part"))
      assert.is_true(has(problems, "Panel.Rift.Close.Disk.Tilt: no such part"))
      assert.is_true(has(problems, "Panel.Rift.Close.Hole: a table"))
    end)

    it("needs a Reveal inside the bank's second, a Hide, and the panel faded out by it", function()
      local s = copy(RIFT)
      s.Open.Reveal = { 0.5, 1.2 }
      s.Close.Hide = nil
      local problems = rift:Check(s)
      assert.is_true(has(problems, "Panel.Rift.Open.Reveal: ends by 0.95"))
      assert.is_true(has(problems, "Panel.Rift.Close.Hide: more than nothing"))
      s = copy(RIFT)
      s.Close.Vanish = { 0.1, 0.5 }
      assert.is_true(has(rift:Check(s), "Panel.Rift.Close.Vanish: ends by Hide"))
    end)

    it("needs every window, range, envelope, count, share and size a run reads", function()
      local s = copy(RIFT)
      s.Open.Rift.Height = 1.5
      s.Open.Rift.Width = 0
      s.Open.Rift.Light = { 0, 0.5, 0.4, 1 }
      s.Open.Strips.Count = 2.5
      s.Open.Strips.Unfurl = nil
      s.Open.Tendrils.Length = { 140, 80 }
      s.Open.Tendrils.Segments = 0
      s.Open.Tendrils.Grow = 0
      s.Open.Whispers.Frames = 1.5
      s.Open.Whispers.Life = 0
      s.Open.Whispers.Colors = { 3 }
      s.Close.Pieces.Cells = 0
      s.Close.Pieces.Jitter = 0.5
      s.Close.Hole.Size = 0
      s.Close.Disk.Light = nil
      s.Close.Flash.Time = 0
      local problems = rift:Check(s)
      assert.is_true(has(problems, "Panel.Rift.Open.Rift.Height: a share of the body, more than nothing, up to 1"))
      assert.is_true(has(problems, "Panel.Rift.Open.Rift.Width: more than nothing"))
      assert.is_true(has(problems, "Panel.Rift.Open.Rift.Light: four times in order"))
      assert.is_true(has(problems, "Panel.Rift.Open.Strips.Count: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Rift.Open.Strips.Unfurl: two numbers, the first earlier"))
      assert.is_true(has(problems, "Panel.Rift.Open.Tendrils.Length: two numbers more than nothing, the first no larger"))
      assert.is_true(has(problems, "Panel.Rift.Open.Tendrils.Segments: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Rift.Open.Tendrils.Grow: more than nothing"))
      assert.is_true(has(problems, "Panel.Rift.Open.Whispers.Frames: a whole number more than nothing"))
      assert.is_true(has(problems, "Panel.Rift.Open.Whispers.Life: more than nothing"))
      assert.is_true(has(problems, "Panel.Rift.Open.Whispers.Colors: palette names"))
      assert.is_true(has(problems, "Panel.Rift.Close.Pieces.Cells: at least 8"))
      assert.is_true(has(problems, "Panel.Rift.Close.Pieces.Jitter: from 0 to under 0.45"))
      assert.is_true(has(problems, "Panel.Rift.Close.Hole.Size: more than nothing"))
      assert.is_true(has(problems, "Panel.Rift.Close.Disk.Light: four times in order"))
      assert.is_true(has(problems, "Panel.Rift.Close.Flash.Time: more than nothing"))
    end)

    it("needs each stagger nothing or more and shorter than the time it is spread over", function()
      local s = copy(RIFT)
      s.Open.Strips.Stagger = 0.4
      s.Close.Pieces.Stagger = 1.1
      local problems = rift:Check(s)
      assert.is_true(has(problems, "Panel.Rift.Open.Strips.Stagger: shorter than Unfurl"))
      assert.is_true(has(problems, "Panel.Rift.Close.Pieces.Stagger: shorter than Pull"))
      s = copy(RIFT)
      s.Open.Strips.Stagger = -0.1
      s.Close.Pieces.Stagger = -0.1
      problems = rift:Check(s)
      assert.is_true(has(problems, "Panel.Rift.Open.Strips.Stagger: no less than nothing"))
      assert.is_true(has(problems, "Panel.Rift.Close.Pieces.Stagger: no less than nothing"))
    end)

    it("needs the rift for what comes out of it", function()
      local s = copy(RIFT)
      s.Open.Rift = nil
      local problems = rift:Check(s)
      assert.is_true(has(problems, "Panel.Rift.Open.Strips: needs Rift"))
      assert.is_true(has(problems, "Panel.Rift.Open.Tendrils: needs Rift"))
      assert.is_true(has(problems, "Panel.Rift.Open.Whispers: needs Rift"))
    end)

    it("needs the pieces to cover the panel before it fades and to wait for it", function()
      local s = copy(RIFT)
      s.Close.Pieces.In = { 0.2, 0.35 }
      s.Close.Pieces.Pull = { 0.3, 1.2 }
      local problems = rift:Check(s)
      assert.is_true(has(problems, "Panel.Rift.Close.Pieces.In: from no later than Vanish's start to no later than Hide"))
      assert.is_true(has(problems, "Panel.Rift.Close.Pieces.Pull: from no earlier than In's end"))
      -- Each half alone (review: one test breaking both let either be removed).
      s = copy(RIFT)
      s.Close.Pieces.In = { 0.13, 0.2 }
      s.Close.Pieces.Pull = { 0.2, 1.2 }
      assert.is_true(has(rift:Check(s), "Panel.Rift.Close.Pieces.In: from no later than Vanish's start"))
      s = copy(RIFT)
      s.Close.Pieces.In = { 0.05, 0.31 }
      s.Close.Pieces.Pull = { 0.32, 1.2 }
      assert.is_true(has(rift:Check(s), "Panel.Rift.Close.Pieces.In: from no later than Vanish's start"))
    end)

    it("needs art for every part it draws", function()
      local s = copy(RIFT)
      for _, part in ipairs({ s.Open.Rift, s.Open.Strips, s.Open.Tendrils, s.Open.Whispers, s.Close.Pieces, s.Close.Hole,
        s.Close.Disk, s.Close.Flash }) do
        part.Texture = nil
      end
      local problems = rift:Check(s)
      for _, path in ipairs({ "Open.Rift", "Open.Strips", "Open.Tendrils", "Open.Whispers", "Close.Pieces", "Close.Hole",
        "Close.Disk", "Close.Flash" }) do
        assert.is_true(has(problems, "Panel.Rift." .. path .. ".Texture: a texture"), path)
      end
    end)

    it("takes a rift with only the parts it has", function()
      assert.are.same({}, rift:Check({ Open = { Reveal = { 0.2, 0.5 } }, Close = { Hide = 0.3, Vanish = { 0, 0.3 } } }))
    end)

    it("finds nothing wrong with the rift of any theme the addon ships, its palette names all there", function()
      local sonataNext = FreshNextThemes()
      local loader = dofile("tools/next_theme_check/themes.lua")
      local keys = loader.Load()
      local checked = {}
      for _, key in ipairs(keys) do
        local resolved = sonataNext:Resolve(key)
        local P = resolved.Panel and resolved.Panel.Rift
        if P ~= nil then
          table.insert(checked, key)
          assert.are.same({}, rift:Check(P), key)
          for _, n in ipairs(P.Open and P.Open.Whispers and P.Open.Whispers.Colors or {}) do
            assert.is_not_nil(resolved.Palette[n], key .. " names no color " .. n)
          end
        end
      end
      print("themes with a rift: " .. (#checked > 0 and table.concat(checked, ", ") or "none yet"))
      FreshNextThemes()
    end)
  end)

  describe("the theme's say", function()
    it("has none under a theme without one", function()
      UseNextTheme()
      assert.is_nil(rift:Spec())
      assert.is_false(rift:Opens())
      assert.is_false(rift:Closes())
    end)

    it("shows the panel at the end of its Reveal; hides it at Hide", function()
      assert.are.equal(0.85, rift:OpenTime())
      assert.are.equal(0.85, rift:OpenLock())
      assert.are.equal(0.3, rift:CloseTime())
    end)

    it("knows when each phase's last part has gone out", function()
      assert.is_true(near(rift:ClearTime("Open"), OPEN_CLEAR), rift:ClearTime("Open"))
      assert.is_true(near(rift:ClearTime("Close"), CLOSE_CLEAR), rift:ClearTime("Close"))
      local s = copy(RIFT)
      s.Open.Rift, s.Open.Strips, s.Open.Tendrils, s.Open.Whispers = nil, nil, nil, nil
      s.Close.Flash = nil
      theme(s)
      assert.is_true(near(rift:ClearTime("Open"), 0.85), "only the reveal")
      assert.is_true(near(rift:ClearTime("Close"), 1.25), "the hole and disk gone")
    end)

    it("lists in its key tables every key the test rift gives", function()
      local function each(spec, keys, name)
        assert.are.equal("table", type(keys), name)
        for k in pairs(spec) do
          assert.is_true(keys[k] == true, name .. "." .. k)
        end
      end
      local O, C = RIFT.Open, RIFT.Close
      each(RIFT, rift.KEYS, "Rift")
      each(O, rift.OPEN_KEYS, "Open")
      each(O.Rift, rift.TEAR_KEYS, "Open.Rift")
      each(O.Strips, rift.STRIPS_KEYS, "Strips")
      each(O.Tendrils, rift.TENDRILS_KEYS, "Tendrils")
      each(O.Whispers, rift.WHISPERS_KEYS, "Whispers")
      each(C, rift.CLOSE_KEYS, "Close")
      each(C.Pieces, rift.PIECES_KEYS, "Pieces")
      each(C.Hole, rift.HOLE_KEYS, "Hole")
      each(C.Disk, rift.DISK_KEYS, "Disk")
      each(C.Flash, rift.FLASH_KEYS, "Flash")
    end)
  end)

  describe("the layer", function()
    it("is over the screen, above the panels, taking no mouse", function()
      local layer = rift:Layer()
      assert.are.equal("DIALOG", layer:GetFrameStrata())
      assert.are.equal(25, layer:GetFrameLevel())
      assert.is_false(layer:IsMouseEnabled())
    end)

    it("draws every part of a run on it, unseen until drawn", function()
      for _, phase in ipairs({ "Open", "Close" }) do
        local run = rift:Begin(panelOn(), phase)
        assert.is_true(#run.taken > 0)
        for _, t in ipairs(run.taken) do
          assert.are.equal(rift:Layer(), t:GetParent())
          assert.is_false(t:IsShown(), phase)
        end
        run:Release()
      end
    end)
  end)

  describe("torn out of a rift", function()
    it("shows the panel over its Reveal, none before", function()
      local run = rift:Begin(panelOn(), "Open")
      assert.are.equal(0, run:Unfold(0.3))
      assert.is_true(near(run:Unfold(0.7), smoothstep(0.5, 0.85, 0.7)))
      assert.are.equal(1, run:Unfold(0.85))
      run:Release()
    end)

    it("tears a rift open down the body's middle over Tear, Height of the body tall and Width across", function()
      local run = rift:Begin(panelOn(), "Open")
      run:Unfold(0.1)
      local l, r, b, t = box(run.rift)
      local x, y = middle(run.rift)
      assert.is_true(near(x, CX) and near(y, CY))
      assert.is_true(t - b > 0 and t - b < 480 and r - l < 60, "opening")
      run:Unfold(0.2)
      l, r, b, t = box(run.rift)
      assert.is_true(near(t - b, 480) and near(r - l, 60))
      assert.is_true(near(alpha(run.rift), 1))
      run:Unfold(0.75)
      assert.is_true(near(alpha(run.rift), 1 - smoothstep(0.6, 0.9, 0.75)))
      run:Unfold(0.9)
      assert.is_false(run.rift:IsShown())
      run:Release()
    end)

    it("pulls the window out of the slit in Count strips, the nearest the middle first, to their places", function()
      local run = rift:Begin(panelOn(), "Open")
      assert.are.equal(10, #run.strips)
      for _, a in ipairs(run.strips) do
        for _, b in ipairs(run.strips) do
          if math.abs(a.x - CX) < math.abs(b.x - CX) - 1e-9 then
            assert.is_true(a.start < b.start, "the nearer the middle the sooner")
          end
        end
      end
      -- The outermost strips' middles are 180 from the body's, of 200: Stagger times 0.9 after the first.
      assert.is_true(near(run.strips[1].start, 0.2 + 0.15 * 0.9) and near(run.strips[10].start, 0.2 + 0.15 * 0.9))
      local st = run.strips[1]
      run:Unfold(st.start + 0.01)
      assert.is_true(st.texture:IsShown())
      local l, r, b, t = box(st.texture)
      assert.is_true(r - l < 5 and l >= CX - 30, "still by the slit")
      assert.is_true(t - b < 600 * 0.83, "hardly taller than the rift")
      run:Unfold(0.6)
      local total = 0
      for i, s in ipairs(run.strips) do
        l, r, b, t = box(s.texture)
        assert.is_true(near(l, L + (i - 1) * 40) and near(r, L + i * 40) and near(b, B) and near(t, T), "at its place")
        total = total + (r - l) * (t - b)
      end
      assert.is_true(near(total, 400 * 600, 1e-3))
      run:Unfold(0.7)
      assert.is_true(near(alpha(st.texture), 1 - smoothstep(0.6, 0.9, 0.7)))
      run:Unfold(0.9)
      assert.is_false(st.texture:IsShown())
      run:Release()
    end)

    it("carries the body's art at its own scale, unflipped on either side", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = rift:Begin(panelOn(side), "Open")
        run:Unfold(0.6)
        for _, s in ipairs(run.strips) do
          local c = corners(s.texture)
          local uv = { s.texture:GetTexCoord() }
          for i = 1, 4 do
            assert.is_true(near(uv[2 * i - 1], (c[i][1] - L) / 200, 1e-6) and near(uv[2 * i], (T - c[i][2]) / 200, 1e-6),
              side)
          end
          local _, h, v = s.texture:GetTexture()
          if h ~= nil then
            assert.are.equal("REPEAT", h)
            assert.are.equal("REPEAT", v)
          end
        end
        run:Release()
      end
    end)

    it("reaches tendrils out of the rift, growing to their length, curling and waving", function()
      local run = rift:Begin(panelOn(), "Open")
      assert.are.equal(6, #run.tendrils)
      local td = run.tendrils[1]
      assert.are.equal(6, #td.segments)
      assert.is_true(near(td.x, CX) and math.abs(td.y - CY) <= 240 and td.born >= 0.05 and td.born <= 0.25)
      assert.is_true(td.length >= 80 and td.length <= 140)
      run:Unfold(td.born - 0.001)
      for _, seg in ipairs(td.segments) do assert.is_false(seg:IsShown()) end
      run:Unfold(td.born + 0.3)
      -- Its spine from its root to its tip, the middles of each segment's two ends.
      local function spine()
        local pts = {}
        for j, seg in ipairs(td.segments) do
          local c = corners(seg)
          if j == 1 then table.insert(pts, { (c[2][1] + c[4][1]) / 2, (c[2][2] + c[4][2]) / 2 }) end
          table.insert(pts, { (c[1][1] + c[3][1]) / 2, (c[1][2] + c[3][2]) / 2 })
        end
        return pts
      end
      local pts = spine()
      local len = 0
      for j = 2, #pts do len = len + math.sqrt((pts[j][1] - pts[j - 1][1]) ^ 2 + (pts[j][2] - pts[j - 1][2]) ^ 2) end
      assert.is_true(near(pts[1][1], CX) and near(pts[1][2], td.y), "rooted on the rift")
      assert.is_true(near(len, td.length, 1e-3), "grown to its length")
      assert.is_true((pts[#pts][1] - CX) * td.way > 0, "reaching out to its side")
      local tip = pts[#pts]
      run:Unfold(td.born + 0.45)
      local tip2 = spine()[#pts]
      assert.is_true(math.abs(tip2[1] - tip[1]) + math.abs(tip2[2] - tip[2]) > 0.5, "waving")
      for _, seg in ipairs(td.segments) do assert.is_true(rightWayRound(seg)) end
      run:Unfold(0.7)
      assert.is_true(near(alpha(td.segments[1]), 1 - smoothstep(0.55, 0.88, 0.7)))
      run:Unfold(0.88)
      assert.is_false(td.segments[1]:IsShown())
      run:Release()
    end)

    it("lets whispers drift out of the rift, each a rune of its own, in and out over its Life", function()
      local run = rift:Begin(panelOn(), "Open")
      assert.are.equal(8, #run.whispers)
      local w = run.whispers[1]
      assert.is_true(w.born >= 0.05 and w.born <= 0.5)
      run:Unfold(w.born - 0.001)
      assert.is_false(w.texture:IsShown())
      run:Unfold(w.born + 0.2)
      local x, y = middle(w.texture)
      local d = math.sqrt((x - CX) ^ 2 + (y - w.y) ^ 2)
      assert.is_true(near(d, 60 * 0.2, 1e-6), "Drift a second out of the rift")
      assert.is_true((x - CX) * w.way > 0)
      assert.is_true(near(alpha(w.texture), 1, 1e-6), "at its strongest half way")
      local uv = { w.texture:GetTexCoord() }
      local u0, u1 = math.min(uv[1], uv[5]), math.max(uv[1], uv[5])
      assert.is_true(near(u1 - u0, 0.25) and near(u0, (w.frame - 1) / 4), "one rune of four")
      run:Unfold(w.born + 0.4)
      assert.is_false(w.texture:IsShown())
      run:Release()
    end)

    it("mirrors everything about the body's middle on a panel on the left of the screen", function()
      for _, at in ipairs({ 0.15, 0.35, 0.6 }) do
        seeded()
        local a = rift:Begin(panelOn("RIGHT"), "Open")
        seeded()
        local b = rift:Begin(panelOn("LEFT"), "Open")
        a:Unfold(at)
        b:Unfold(at)
        assert.are.same(shapes(a), shapes(b, true))
        a:Release()
        b:Release()
      end
    end)

    it("turns every quad the right way round", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = rift:Begin(panelOn(side), "Open")
        for _, at in ipairs({ 0.15, 0.4, 0.6 }) do
          run:Unfold(at)
          for _, t in ipairs(run.taken) do
            if t:IsShown() then assert.is_true(rightWayRound(t), side .. " " .. at) end
          end
        end
        run:Release()
      end
    end)

    it("is drawn at the panel's scale", function()
      local run = rift:Begin(panelOn("RIGHT", 0.5), "Open")
      run:Unfold(0.2)
      local l, r, b, t = box(run.rift)
      assert.is_true(near(r - l, 30) and near(t - b, 240))
      local w = run.whispers[1]
      run:Unfold(w.born + 0.2)
      local x = middle(w.texture)
      assert.is_true(math.abs(x - 1100) <= 6 + 1e-6)
      run:Release()
    end)

    it("lingers until its last whisper is gone, then gives everything back", function()
      local run = rift:Begin(panelOn(), "Open")
      run:Unfold(0.85)
      run:Linger()
      step(0.04)
      assert.is_true(rift.living[run] == true)
      step(0.02)
      assert.is_nil(rift.living[run])
    end)

    it("keeps its theme: a theme going under it is no error", function()
      local run = rift:Begin(panelOn(), "Open")
      UseNextTheme()
      run:Unfold(0.3)
      run:Linger(0.85)
      for _ = 1, 20 do step(0.01) end
      run:Release()
    end)
  end)

  describe("swallowed by a black hole", function()
    it("fades the panel over Vanish, gone at Hide", function()
      local run = rift:Begin(panelOn(), "Close")
      assert.are.equal(1, run:Raise(0.1))
      assert.is_true(near(run:Raise(0.2), 1 - smoothstep(0.12, 0.28, 0.2)))
      assert.are.equal(0, run:Raise(0.3))
      run:Release()
    end)

    it("turns the body to pieces of its art over In, tiling it exactly", function()
      local run = rift:Begin(panelOn(), "Close")
      run:Raise(0.1)
      local total = 0
      for _, p in ipairs(run.pieces) do
        total = total + math.abs(triArea(p.texture))
        assert.is_true(near(alpha(p.texture), smoothstep(0.05, 0.12, 0.1)))
        local c = corners(p.texture)
        local uv = { p.texture:GetTexCoord() }
        for i = 1, 3 do
          assert.is_true(near(uv[2 * i - 1], (c[i][1] - L) / 200, 1e-6) and near(uv[2 * i], (T - c[i][2]) / 200, 1e-6))
        end
      end
      assert.is_true(near(total, 400 * 600, 1e-3))
      run:Release()
    end)

    it("spirals each piece into the hole, the nearest first, Swirl round as it falls, gone as it arrives", function()
      local run = rift:Begin(panelOn(), "Close")
      for _, a in ipairs(run.pieces) do
        for _, b in ipairs(run.pieces) do
          if a.r < b.r - 1e-9 then assert.is_true(a.start < b.start) end
        end
        assert.is_true(a.start >= 0.15 and a.start <= 0.55 + 1e-9)
      end
      local last = 0
      for _, a in ipairs(run.pieces) do last = math.max(last, a.start) end
      assert.is_true(near(last, 0.55), "the farthest a whole Stagger after the first")
      local p = run.pieces[1]
      local dur = (1.2 - 0.15) - 0.4
      run:Raise(p.start + dur / 2)
      local x, y = centroid(p.texture)
      local e = 0.25
      local th = p.th + math.rad(540) * e
      assert.is_true(near(x, CX + p.r * (1 - e) * math.cos(th), 1e-6) and near(y, CY + p.r * (1 - e) * math.sin(th), 1e-6))
      run:Raise(p.start + dur)
      assert.is_false(p.texture:IsShown())
      run:Raise(1.2)
      for _, q in ipairs(run.pieces) do assert.is_false(q.texture:IsShown()) end
      run:Release()
    end)

    it("stretches each piece toward the hole as it falls, shrinking it across", function()
      local run = rift:Begin(panelOn(), "Close")
      local p = run.pieces[1]
      local dur = (1.2 - 0.15) - 0.4
      run:Raise(p.start + dur * 0.6)
      local e = 0.36
      local x, y = centroid(p.texture)
      local th = p.th + math.rad(540) * e
      local c = corners(p.texture)
      for i = 1, 3 do
        local q = p.tri[i]
        local dx, dy = q.x - p.x, q.y - p.y
        local a = dx * math.cos(p.th) + dy * math.sin(p.th)
        local b = -dx * math.sin(p.th) + dy * math.cos(p.th)
        local found = false
        for k = 1, 3 do
          local ex, ey = c[k][1] - x, c[k][2] - y
          local a2 = ex * math.cos(th) + ey * math.sin(th)
          local b2 = -ex * math.sin(th) + ey * math.cos(th)
          if near(a2, a * (1 - e) * (1 + 2 * e), 1e-6) and near(b2, b * (1 - e), 1e-6) then found = true end
        end
        assert.is_true(found, "corner " .. i)
      end
      run:Release()
    end)

    it("opens a black hole at the body's middle, growing and collapsing with its light", function()
      local run = rift:Begin(panelOn(), "Close")
      run:Raise(0.1)
      local x, y = middle(run.hole)
      local l, r = box(run.hole)
      assert.is_true(near(x, CX) and near(y, CY))
      assert.is_true(near(r - l, 100 * smoothstep(0, 0.2, 0.1)))
      run:Raise(0.5)
      l, r = box(run.hole)
      assert.is_true(near(r - l, 100) and near(alpha(run.hole), 1))
      run:Raise(1.1)
      l, r = box(run.hole)
      local light = 1 - smoothstep(1.0, 1.25, 1.1)
      assert.is_true(near(r - l, 100 * light) and near(alpha(run.hole), light), "collapsing")
      run:Raise(1.25)
      assert.is_false(run.hole:IsShown())
      run:Release()
    end)

    it("spins a disk round the hole at Spin, in and out with its light", function()
      local run = rift:Begin(panelOn(), "Close")
      run:Raise(0.5)
      local c1 = corners(run.disk)
      local a1 = math.atan2(c1[1][2] - CY, c1[1][1] - CX)
      run:Raise(0.6)
      local c2 = corners(run.disk)
      local a2 = math.atan2(c2[1][2] - CY, c2[1][1] - CX)
      local d = (a2 - a1 + math.pi) % (2 * math.pi) - math.pi
      assert.is_true(near(d, math.rad(-200) * 0.1, 1e-6), "turned Spin a second")
      local l, r = box(run.disk)
      assert.is_true(r - l >= 260 - 1e-6)
      assert.is_true(near(alpha(run.disk), 1))
      run:Raise(1.25)
      assert.is_false(run.disk:IsShown())
      run:Release()
    end)

    it("flashes as the hole collapses, Size across, over Time", function()
      local run = rift:Begin(panelOn(), "Close")
      run:Raise(1.19)
      assert.is_false(run.flash:IsShown())
      run:Raise(1.2 + 0.3 * 0.15)
      local l, r = box(run.flash)
      local x, y = middle(run.flash)
      assert.is_true(near(r - l, 240) and near(x, CX) and near(y, CY))
      assert.is_true(near(alpha(run.flash), 1))
      run:Raise(1.5)
      assert.is_false(run.flash:IsShown())
      run:Release()
    end)

    it("swallows a panel closed part shown at the strength it had", function()
      local panel = panelOn()
      panel.frame = { GetAlpha = function() return 0.3 end }
      local run = rift:Begin(panel, "Close")
      run:Raise(0.13)
      assert.is_true(near(alpha(run.pieces[1].texture), 0.3))
      run:Release()
    end)

    it("mirrors on a panel on the left of the screen", function()
      for _, at in ipairs({ 0.1, 0.4, 0.9, 1.3 }) do
        seeded()
        local a = rift:Begin(panelOn("RIGHT"), "Close")
        seeded()
        local b = rift:Begin(panelOn("LEFT"), "Close")
        a:Raise(at)
        b:Raise(at)
        assert.are.same(shapes(a), shapes(b, true))
        a:Release()
        b:Release()
      end
    end)

    it("keeps the pieces' art unflipped on a panel on the left of the screen", function()
      local run = rift:Begin(panelOn("LEFT"), "Close")
      run:Raise(0.1)
      for _, p in ipairs(run.pieces) do
        local c = corners(p.texture)
        local uv = { p.texture:GetTexCoord() }
        for i = 1, 3 do
          assert.is_true(near(uv[2 * i - 1], (c[i][1] - L) / 200, 1e-6))
        end
      end
      run:Release()
    end)

    -- A full bag docked at either screen edge (the bank on the left): the panel's fill reaches past the body's edge
    -- (BetterBags next/panel.lua panelProto:FillRect), and the client tiles its art from its own corner.
    it("tiles the strips' and pieces' art from where the panel's own fill starts (its FillRect: past a docked body's "
      .. "edge)", function()
      local SW, SH = 1920, 1200
      for _, side in ipairs({ "LEFT", "RIGHT" }) do
        for _, phase in ipairs({ "Open", "Close" }) do
          local left = side == "LEFT" and 0 or SW - 458
          local panel = { side = side, BodyRect = function() return left, SH, SH, 458, 1 end }
          local fl, ft = side == "LEFT" and -37 or SW - 461, SH - 5
          panel.FillRect = function() return fl, ft, 458 + 40, SH end
          local run = rift:Begin(panel, phase)
          local pieces = {}
          if phase == "Open" then
            run:Unfold(0.6)
            for _, s in ipairs(run.strips) do table.insert(pieces, s.texture) end
          else
            run:Raise(0.1)
            for _, p in ipairs(run.pieces) do table.insert(pieces, p.texture) end
          end
          assert.is_true(#pieces > 0)
          for _, t in ipairs(pieces) do
            local c, uv = corners(t), { t:GetTexCoord() }
            for i = 1, 4 do
              assert.is_true(near(uv[2 * i - 1], (c[i][1] - fl) / 200, 1e-6), side .. " " .. phase)
              assert.is_true(near(uv[2 * i], (ft - c[i][2]) / 200, 1e-6), side .. " " .. phase)
            end
          end
          run:Release()
        end
      end
    end)

    it("turns every quad the right way round", function()
      for _, side in ipairs({ "RIGHT", "LEFT" }) do
        local run = rift:Begin(panelOn(side), "Close")
        for _, at in ipairs({ 0.1, 0.5, 0.9, 1.25 }) do
          run:Raise(at)
          for _, t in ipairs(run.taken) do
            if t:IsShown() then assert.is_true(rightWayRound(t), side .. " " .. at) end
          end
        end
        run:Release()
      end
    end)

    it("is drawn at the panel's scale", function()
      local run = rift:Begin(panelOn("RIGHT", 0.5), "Close")
      run:Raise(0.5)
      local l, r = box(run.hole)
      local x, y = middle(run.hole)
      assert.is_true(near(r - l, 50) and near(x, 1100) and near(y, 750))
      local total = 0
      run:Raise(0.1)
      for _, p in ipairs(run.pieces) do total = total + math.abs(triArea(p.texture)) end
      assert.is_true(near(total, 200 * 300, 1e-3))
      run:Release()
    end)

    it("lingers until the flash has died, then gives everything back", function()
      local run = rift:Begin(panelOn(), "Close")
      run:Raise(0.3)
      run:Linger()
      for _ = 1, 115 do step(0.01) end
      assert.is_true(rift.living[run] == true)
      for _ = 1, 10 do step(0.01) end
      assert.is_nil(rift.living[run])
    end)
  end)

  describe("the bug review", function()
    local function has(problems, text)
      for _, p in ipairs(problems) do
        if p:find(text, 1, true) then return true end
      end
      return false, table.concat(problems, "; ")
    end

    it("roots tendrils and whispers only where the rift has torn by their birth (review 1)", function()
      local run = rift:Begin(panelOn(), "Open")
      for _, list in ipairs({ run.tendrils, run.whispers }) do
        for _, one in ipairs(list) do
          assert.is_true(math.abs(one.y - CY) <= 240 * smoothstep(0, 0.2, one.born) + 1e-6)
        end
      end
      run:Release()
    end)

    it("keeps tendrils inside a small bag (review 2)", function()
      for seed = 1, 6 do
        local n = seed * 7919
        rift.Random = function()
          n = (n * 16807) % 2147483647
          return n / 2147483647
        end
        local small = { side = "RIGHT", BodyRect = function() return 1000, 900, 218, 300, 1 end }
        local run = rift:Begin(small, "Open")
        for t = 0.1, 0.85, 0.05 do
          run:Unfold(t)
          for _, td in ipairs(run.tendrils) do
            for _, seg in ipairs(td.segments) do
              if seg:IsShown() then
                local l, r, b, tp = box(seg)
                assert.is_true(l >= 1000 - 8 and r <= 1300 + 8 and b >= 900 - 218 - 8 and tp <= 900 + 8,
                  string.format("seed %d at %.2f: %.1f %.1f %.1f %.1f", seed, t, l, r, b, tp))
              end
            end
          end
        end
        run:Release()
      end
    end)

    it("needs the strips there until the panel has shown (review 3)", function()
      local s = copy(RIFT)
      s.Open.Strips.Away = { 0.1, 0.2 }
      assert.is_true(has(rift:Check(s), "Panel.Rift.Open.Strips.Away: ends no earlier than Reveal"))
    end)

    it("grows a tendril's width with its length, never folding (review 4)", function()
      local run = rift:Begin(panelOn(), "Open")
      local td = run.tendrils[1]
      run:Unfold(td.born + 0.03)
      local c = corners(td.segments[1])
      local w = math.sqrt((c[2][1] - c[4][1]) ^ 2 + (c[2][2] - c[4][2]) ^ 2)
      local grown = 1 - (1 - 0.1) ^ 3
      assert.is_true(near(w, 16 * grown, 1e-6), "its root as wide as it has grown")
      run:Release()
    end)

    it("tapers each tendril to a tip 0.15 of its width, curling Curl over its length and leaning", function()
      local s = copy(RIFT)
      s.Open.Tendrils.Wave = 0
      theme(s)
      local run = rift:Begin(panelOn(), "Open")
      local leans = 0
      for _, td in ipairs(run.tendrils) do
        run:Unfold(td.born + 0.3)
        local first, lastSeg = corners(td.segments[1]), corners(td.segments[#td.segments])
        local root = math.sqrt((first[2][1] - first[4][1]) ^ 2 + (first[2][2] - first[4][2]) ^ 2)
        local tip = math.sqrt((lastSeg[1][1] - lastSeg[3][1]) ^ 2 + (lastSeg[1][2] - lastSeg[3][2]) ^ 2)
        assert.is_true(near(tip, 0.15 * root, 1e-6), "tapered")
        local function dir(c)
          local ax, ay = (c[2][1] + c[4][1]) / 2, (c[2][2] + c[4][2]) / 2
          local bx, by = (c[1][1] + c[3][1]) / 2, (c[1][2] + c[3][2]) / 2
          return math.atan2(by - ay, bx - ax)
        end
        local turn = (dir(lastSeg) - dir(first) + math.pi) % (2 * math.pi) - math.pi
        assert.is_true(near(math.abs(turn), math.rad(60) * 5 / 6, 1e-6), "curled")
        local base = dir(first) - turn / 5
        local out = td.way > 0 and 0 or math.pi
        local lean = (base - out + math.pi) % (2 * math.pi) - math.pi
        assert.is_true(math.abs(lean) <= math.rad(25) + 1e-6)
        if math.abs(lean) > 0.01 then leans = leans + 1 end
      end
      assert.is_true(leans > 0, "leaning")
      run:Release()
    end)

    it("needs a Stretch of nothing or more, and cells of at least 8", function()
      local s = copy(RIFT)
      s.Close.Pieces.Stretch = -3
      s.Close.Pieces.Cells = 0.01
      local problems = rift:Check(s)
      assert.is_true(has(problems, "Panel.Rift.Close.Pieces.Stretch: no less than nothing"))
      assert.is_true(has(problems, "Panel.Rift.Close.Pieces.Cells: at least 8"))
    end)

    it("brings a whisper in and out, a flash up, and darkens and fades a piece as it falls in", function()
      local run = rift:Begin(panelOn(), "Open")
      local w = run.whispers[1]
      run:Unfold(w.born + 0.1)
      assert.is_true(near(alpha(w.texture), math.sin(math.pi / 4)))
      run:Release()
      run = rift:Begin(panelOn(), "Close")
      run:Raise(1.2 + 0.3 * 0.075)
      assert.is_true(near(alpha(run.flash), 0.5))
      local p = run.pieces[1]
      local dur = (1.2 - 0.15) - 0.4
      run:Raise(p.start + dur * 0.5)
      local r = p.texture:GetVertexColor()
      assert.is_true(near(r, 1 - 0.6 * 0.25), "darkening")
      run:Raise(p.start + dur * 0.95)
      assert.is_true(near(alpha(p.texture), 1 - smoothstep(0.85, 1, 0.95)), "fading at the last")
      run:Release()
    end)

    it("jitters the pieces' inner corners off the grid", function()
      local run = rift:Begin(panelOn(), "Close")
      local off = 0
      for _, p in ipairs(run.pieces) do
        for _, q in ipairs(p.tri) do
          local k = (q.x - L) / 100
          if q.x > L + 1 and q.x < 1399 and math.abs(k - math.floor(k + 0.5)) > 0.01 then
            off = off + 1
          end
        end
      end
      assert.is_true(off > 0)
      run:Release()
    end)

    it("draws the hole, disk and flash at the strength the panel had too", function()
      local panel = panelOn()
      panel.frame = { GetAlpha = function() return 0.3 end }
      local run = rift:Begin(panel, "Close")
      run:Raise(0.5)
      assert.is_true(near(alpha(run.hole), 0.3) and near(alpha(run.disk), 0.3))
      run:Raise(1.2 + 0.3 * 0.15)
      assert.is_true(near(alpha(run.flash), 0.3))
      run:Release()
    end)
  end)

  describe("runs", function()
    it("gives every texture back to the pool on Release, once", function()
      local run = rift:Begin(panelOn(), "Close")
      local n = #run.taken
      local before = #rift.pool
      run:Raise(0.6)
      run:Release()
      assert.are.equal(before + n, #rift.pool)
      run:Release()
      assert.are.equal(before + n, #rift.pool)
    end)

    it("gives back what it took when its Begin fails part way", function()
      local s = copy(RIFT)
      s.Close.Flash.Color = "NoSuchColor"
      theme(s)
      local function out()
        local pooled, n = {}, 0
        for _, t in ipairs(rift.pool) do pooled[t] = true end
        for _, r in ipairs({ rift:Layer():GetRegions() }) do
          if not pooled[r] then n = n + 1 end
        end
        return n
      end
      local before = out()
      assert.is_false(pcall(rift.Begin, rift, panelOn(), "Close"))
      assert.are.equal(before, out())
    end)

    it("gives back a panel's lingering runs when it opens or closes again", function()
      local panel = panelOn()
      local run = rift:Begin(panel, "Close")
      run:Linger(0.3)
      local other = rift:Begin(panelOn(), "Close")
      other:Linger(0.3)
      rift:ReleasePanel(panel)
      assert.is_true(run.released)
      assert.is_true(rift.living[other] == true)
      other:Release()
    end)

    it("gives back a lingering run whose draw fails and reports it once, the others going on", function()
      local reports = {}
      rift.OnError = function(err) table.insert(reports, tostring(err)) end
      local bad = rift:Begin(panelOn(), "Close")
      local good = rift:Begin(panelOn(), "Close")
      bad:Linger(0.3)
      good:Linger(0.3)
      bad.Draw = function() error("boom") end
      step(0.01)
      step(0.01)
      assert.are.equal(1, #reports)
      assert.is_true(bad.released)
      assert.is_true(rift.living[good] == true)
      rift.OnError = nil
      good:Release()
    end)

    it("gives back everything lingering and stops the driver on Init", function()
      local run = rift:Begin(panelOn(), "Close")
      run:Linger(0.3)
      rift:Init()
      assert.is_true(run.released)
      assert.is_nil(driver():GetScript("OnUpdate"))
    end)
  end)
end)
