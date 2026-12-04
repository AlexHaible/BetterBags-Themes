-- zephyr_dump.lua -- not a test: dumps every quad ns.Zephyr (themes/next/Zephyr.lua) draws for the High Order
-- Skyborne theme's Panel.Zephyr at chosen times, over a full body (458 x 1000), a small one (151.2 x 210 at 0.7) and a
-- full one against the screen's edge (458 x the screen's height), to the file DUMP_OUT, for a storyboard. Each frame is
-- a line "F <case> <phase> <t> <panel alpha>", then a line per shown texture: "Q <layer> <sublevel> <blend> <file>
-- <r g b a> <corners UL LL UR LR, x y each, layer units, y up> <its 8 texture coordinates>", and " G <first r g b a>
-- <second r g b a> <orientation>" after it for a gradient (the ley line, the fold's light). Run as the specs are
-- (tools/spec/README.md), with DUMP_OUT set (and DUMP_STEP, seconds between frames, to dump every frame of a stretch
-- instead of the chosen times; DUMP_FROM and DUMP_TO bound it; DUMP_SIDE LEFT for a panel on the left; DUMP_LEFT and
-- DUMP_TOP to place the small bag elsewhere, against a screen edge; DUMP_WIDTH for another full body's width):
--   DUMP_OUT=/path/quads.txt busted <this addon's folder>/tools/spec/zephyr_dump.lua
-- It reads Panel.Zephyr, Palette and Textures from themes/next/HighOrderSkyborne.lua once that has them; until then
-- from design.md's provisional numbers below (the same as zephyr_spec.lua's SHIPPED).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then THEMES = THEMES .. "/" end
local OUT = os.getenv("DUMP_OUT")
local STEP = tonumber(os.getenv("DUMP_STEP") or "")

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\" }
assert(loadfile(THEMES .. "themes/next/Zephyr.lua"))("BetterBags-Themes", ns)
local engine = ns.Zephyr

-- SHIPPED: design.md's provisional numbers (themes/next/HighOrderSkyborne.lua is loaded in their place once it gives a
-- Panel.Zephyr, as gilt_spec.lua loads ArtDeco.lua).
local ART = "ART\\"
-- The rest pieces the frame's slices do not hold ($S/skyborne/crest_place.txt): winglets, a full bag's side crystals,
-- and (the close only: the open's sigils fly in to take their place) the corner sigils, never flipped.
local function stud(file, point, w, h, x, y, mirror)
  return { Texture = file, Color = "White", Point = point, Width = w, Height = h, X = x, Y = y, Mirror = mirror }
end
local function studs(sigils)
  local W = "HighOrderSkyborneWinglet"
  local full = { stud(W .. "R", "TOPINNER", 48, 12, 4, -14), stud(W .. "D", "TOPINNER", 12, 48, -14, 4),
    stud(W .. "R", "BOTTOMINNER", 48, 12, 4, 14), stud(W .. "U", "BOTTOMINNER", 12, 48, -14, -4),
    stud("HighOrderSkyborneSideCrystal", "TOPINNER", 64, 16, 197, -16),
    stud("HighOrderSkyborneSideCrystal", "BOTTOMINNER", 64, 16, 197, 16) }
  local small = { stud(W .. "R", "TOPINNER", 48, 12, 4, -14), stud(W .. "D", "TOPINNER", 12, 48, -14, 4),
    stud(W .. "R", "BOTTOMINNER", 48, 12, 4, 14), stud(W .. "U", "BOTTOMINNER", 12, 48, -14, -4),
    stud(W .. "L", "TOPOUTER", 48, 12, 4, -14), stud(W .. "D", "TOPOUTER", 12, 48, -14, 4),
    stud(W .. "L", "BOTTOMOUTER", 48, 12, 4, 14), stud(W .. "U", "BOTTOMOUTER", 12, 48, -14, -4) }
  if sigils then
    local S = "HighOrderSkyborneSigil"
    for _, list in ipairs({ full, small }) do
      table.insert(list, stud(S, "TOPINNER", 28, 28, -18, -18, false))
      table.insert(list, stud(S, "BOTTOMINNER", 28, 28, -18, 18, false))
    end
    table.insert(small, stud(S, "TOPOUTER", 28, 28, -18, -18, false))
    table.insert(small, stud(S, "BOTTOMOUTER", 28, 28, -18, 18, false))
  end
  return { Full = full, Small = small }
end
local function chrome(sigils)
  -- window.png's bands, each 16 out of the body and 8 in (design.md "Engine art").
  local function band() return { Out = 16, Width = 24 } end
  -- (a full bag's outer side is the screen's edge: an Outer side of no width)
  return { Texture = "HighOrderSkyborneWindow", Color = "White", Slice = { 24, 24, 24, 24 }, Canvas = 256,
    Full = { Inner = band(), Outer = { Out = 16, Width = 0 }, Top = band(), Bottom = band() },
    Small = { Inner = band(), Outer = band(), Top = band(), Bottom = band() }, Studs = studs(sigils) }
end
local function crest(time)
  -- (design.md "Shared crest data"; the art agent's $S/skyborne/crest_place.txt may move them)
  -- (the rest glow 72 across and the crystal's glint 32, both on the crystal, 80 above the base: their pulses' middles)
  return { Texture = "HighOrderSkyborneCrest", Color = "White", Size = 96, Small = { X = 64, Y = 6 },
    Full = { X = 229, Y = -100 }, Halo = "HighOrderSkyborneGlow",
    Glow = { Size = 72 / 96, Rise = 80 / 96, Alpha = 0.425, Color = "Violet" }, Light = "VioletPale", Time = time }
end
local SKY = {
  Palette = { Dusk = { 0.065, 0.06, 0.095, 1 }, Marble = { 0.92, 0.9, 0.85, 1 }, Gold = { 0.81, 0.63, 0.28, 1 },
    GoldPale = { 1.0, 0.9, 0.59, 1 }, Violet = { 0.59, 0.27, 0.92, 1 }, VioletPale = { 0.92, 0.8, 1.0, 1 },
    Cerulean = { 0.17, 0.44, 0.67, 1 }, Cloud = { 0.93, 0.94, 0.98, 1 }, White = { 1, 1, 1, 1 } },
  Textures = { HighOrderSkyborneWindow = ART .. "window.png", HighOrderSkyborneBody = ART .. "body.png",
    HighOrderSkyborneCloud = ART .. "cloud.png", HighOrderSkyborneSigil = ART .. "sigil.png",
    HighOrderSkyborneRing = ART .. "ring.png", HighOrderSkyborneWing = ART .. "wing.png",
    HighOrderSkyborneBeam = ART .. "beam.png", HighOrderSkyborneStreak = ART .. "streak.png",
    HighOrderSkyborneCrest = ART .. "crest.png", HighOrderSkyborneCrystal = ART .. "crystal.png",
    HighOrderSkyborneGlow = ART .. "glow.png", HighOrderSkyborneMote = ART .. "mote.png",
    HighOrderSkyborneFeather = ART .. "feather.png", HighOrderSkyborneWingletR = ART .. "winglet_r.png",
    HighOrderSkyborneWingletL = ART .. "winglet_l.png", HighOrderSkyborneWingletU = ART .. "winglet_u.png",
    HighOrderSkyborneWingletD = ART .. "winglet_d.png", HighOrderSkyborneSideCrystal = ART .. "sidecrystal.png" },
  Panel = {
    Fill = { Texture = "HighOrderSkyborneBody", HorizTile = true, VertTile = true },
    Zephyr = {
      Open = {
        Reveal = { 0.72, 0.88 }, Away = { 0.88, 1.06 }, Margin = 120,
        Clouds = { Texture = "HighOrderSkyborneCloud", Color = "Cloud", Alpha = 0.95, Rows = 14, Thin = 0.35,
          Time = { 0, 0.5 } },
        Descent = { Texture = "HighOrderSkyborneBody", Color = "White", Tile = 256, Columns = 3, Drop = 100, Short = 40,
          Time = { 0.04, 0.4 } },
        Chrome = chrome(false),
        -- (the corner medallion's middle in window.png's corner slice, and sigil.png's drawn size: provisional until
        -- the art agent reports them)
        Sigils = { Texture = "HighOrderSkyborneSigil", Color = "White", Size = 28, Center = { X = 12, Y = 12 }, Mirror = false,
          Reach = 90, Sweep = 70, Stagger = 0.08, Ring = "HighOrderSkyborneRing", Glint = "HighOrderSkyborneCrystal",
          Light = "GoldPale", Life = 0.3, Time = { 0.4, 0.7 } },
        Ley = { Texture = "HighOrderSkyborneBeam", Color = "Violet", Alpha = 1, Width = 10, Time = { 0.4, 0.88 } },
        Crest = (function()
          local c = crest({ 0.46, 0.72 })
          c.Rise, c.Spark, c.Crystal = 24, "HighOrderSkyborneCrystal", { X = 0.5, Y = 80 / 96 }
          return c
        end)(),
      },
      Close = {
        Hide = 0.27, Vanish = { 0.12, 0.27 }, Margin = 160,
        Sheet = { Texture = "HighOrderSkyborneBody", Color = "White", Tile = 256, In = { 0, 0.12 } },
        Chrome = chrome(true),
        Crest = (function()
          local c = crest({ 0.27, 0.45 })
          c.Spark, c.Shine = "HighOrderSkyborneCrystal", { Size = 32 / 96, Rise = 80 / 96, Alpha = 0.375 }
          return c
        end)(),
        Fold = { Columns = 4, Angle = 66, Time = { 0.27, 0.66 } },
        Wings = { Texture = "HighOrderSkyborneWing", Color = "White", Height = 1 },
        Ascend = { Rise = 600, Short = 60, Time = { 0.66, 1.3 } },
        Beam = { Texture = "HighOrderSkyborneBeam", Color = "VioletPale", Alpha = 0.8, Width = 90, Time = { 0.55, 1.45 } },
        Streaks = { Texture = "HighOrderSkyborneStreak", Color = "Cloud", Alpha = 0.7, Count = 6, Width = 12,
          Length = 220, Rise = 520, Spread = 70, Life = { 0.35, 0.5 }, Time = { 0.6, 1.4 } },
        Feathers = { Texture = "HighOrderSkyborneFeather", Color = "White", Count = 3, Size = 44, Fall = 120, Drift = 40,
          Sway = 25, Life = { 0.6, 0.85 }, Time = { 0.6, 1.5 } },
        Motes = { Texture = "HighOrderSkyborneMote", Color = "GoldPale", Count = 6, Size = 12, Rise = 180, Spread = 40,
          Life = { 0.4, 0.6 }, Time = { 0.6, 1.5 } },
      },
    },
  },
}
do
  local file = loadfile(THEMES .. "themes/next/HighOrderSkyborne.lua")
  if file ~= nil then
    local found
    pcall(file, "BetterBags-Themes", { NEXT_TEXTURES = ART, FONTS = "FONTS\\",
      RegisterNextTheme = function(t) found = t end })
    if found and found.Panel and found.Panel.Zephyr then
      SKY = found
      print("zephyr_dump: SHIPPED from themes/next/HighOrderSkyborne.lua")
    end
  end
end

local function list(from, to, step)
  local out = {}
  for at = from, to + 1e-9, step do table.insert(out, at) end
  return out
end

describe("dump", function()
  it("dumps", function()
    UseNextTheme({ Palette = SKY.Palette, Textures = SKY.Textures, Panel = SKY.Panel })
    local tall = tonumber(os.getenv("DUMP_HEIGHT") or "")
    if tall then UIParent:SetSize(tall * 16 / 9, tall) end
    local f = assert(io.open(OUT, "w"))
    local most = { Open = 0, Close = 0 }
    local sl, st = tonumber(os.getenv("DUMP_LEFT") or "140"), tonumber(os.getenv("DUMP_TOP") or "590")
    local fw = tonumber(os.getenv("DUMP_WIDTH") or "458")
    local cases = {
      { "full", 360, 1040, 1000, fw, 1, false },
      { "small", sl, st, 210, 151.2, 0.7, true },
      -- A full bag as BetterBags places one: the screen's height (the specs' UIParent, 1920 x 1200) against its edge.
      { "screen", UIParent:GetWidth() - 458, UIParent:GetHeight(), UIParent:GetHeight(), 458, 1, false },
    }
    local side = os.getenv("DUMP_SIDE") or "RIGHT"
    for _, case in ipairs(cases) do
      local name, l, t, h, w, sc, small = case[1], case[2], case[3], case[4], case[5], case[6], case[7]
      if name == "screen" and side == "LEFT" then l = 0 end
      for _, phase in ipairs({ "Open", "Close" }) do
        engine.Random = (function()
          local seed = 7
          return function() seed = (seed * 16807) % 2147483647; return seed / 2147483647 end
        end)()
        engine:Init()
        local run = engine:Begin({ side = side, BodyRect = function()
          return l, t, h, w, sc
        end, IsSmall = function() return small end }, phase)
        local at_list = list(0.02, run.clear, 0.06)
        if STEP then
          at_list = list(tonumber(os.getenv("DUMP_FROM") or "0"), tonumber(os.getenv("DUMP_TO") or tostring(run.clear)),
            STEP)
        end
        for at = 0, run.clear, 0.002 do
          run:Draw(at)
          local n = 0
          for _, tex in ipairs(run.taken) do
            if tex:IsShown() then n = n + 1 end
          end
          if name == "full" then most[phase] = math.max(most[phase], n) end
        end
        for _, at in ipairs(at_list) do
          local alpha = run:Draw(at)
          f:write(string.format("F %s %s %.3f %.4f\n", name, phase, at, alpha))
          for _, tex in ipairs(run.taken) do
            if tex:IsShown() then
              local c = {}
              for i = 1, 4 do
                local x, y = tex:GetVertexOffset(i)
                if i == 1 then y = y + 1 elseif i == 3 then x, y = x + 1, y + 1 elseif i == 4 then x = x + 1 end
                c[#c + 1] = string.format("%.3f %.3f", x, y)
              end
              local uv = { tex:GetTexCoord() }
              local r, g, b, a = tex:GetVertexColor()
              local grad = ""
              if tex._gradient ~= nil then
                local lo, hi = tex._gradient.min, tex._gradient.max
                r, g, b, a = lo.r, lo.g, lo.b, math.max(lo.a, hi.a)
                grad = string.format(" G %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %s", lo.r, lo.g, lo.b, lo.a, hi.r, hi.g,
                  hi.b, hi.a, tex._gradient.orientation)
              end
              local layer, sub = tex:GetDrawLayer()
              f:write(string.format("Q %s %d %s %s %.4f %.4f %.4f %.4f %s %s%s\n", layer, sub or 0,
                tostring(tex:GetBlendMode()), tostring(tex:GetTexture()), r, g, b, a, table.concat(c, " "),
                string.format("%.5f %.5f %.5f %.5f %.5f %.5f %.5f %.5f", uv[1], uv[2], uv[3], uv[4], uv[5], uv[6], uv[7],
                uv[8]), grad))
            end
          end
        end
        run:Release()
      end
    end
    f:close()
    UIParent:SetSize(1920, 1200)
    print(string.format("most textures at once (458 x 1000): open %d, close %d", most.Open, most.Close))
  end)
end)
