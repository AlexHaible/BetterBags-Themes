-- soar_dump.lua -- not a test: dumps every quad ns.Soar (themes/next/Soar.lua) draws for the Races - Zandalari Troll
-- theme's Panel.Soar at chosen times, over a full body (458 x 1000), a small one (151.2 x 210 at 0.7) and a full one against
-- the screen's edge (458 x the screen's height), to the file
-- DUMP_OUT, for a storyboard. Each frame is a line "F <case> <phase> <t> <panel alpha>", then a line per shown texture:
-- "Q <layer> <sublevel> <blend> <file> <r g b a> <corners UL LL UR LR, x y each, layer units, y up> <its 8 texture
-- coordinates>", and " G <a first> <a second>" after it for a gradient (the engine draws none). Run as the specs are
-- (tools/spec/README.md), with DUMP_OUT set (and DUMP_STEP, seconds between frames, to dump every frame of a stretch
-- instead of the chosen times; DUMP_FROM and DUMP_TO bound it):
--   DUMP_OUT=/path/quads.txt busted <this addon's folder>/tools/spec/soar_dump.lua
-- It reads Panel.Soar, Palette and Textures from themes/next/Zandalari.lua once that has them; until then from
-- design.md's provisional numbers below (the same as soar_spec.lua's SHIPPED).
local THEMES = os.getenv("BETTERBAGS_THEMES")
if THEMES:sub(-1) ~= "/" then THEMES = THEMES .. "/" end
local OUT = os.getenv("DUMP_OUT")
local STEP = tonumber(os.getenv("DUMP_STEP") or "")

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\" }
assert(loadfile(THEMES .. "themes/next/Soar.lua"))("BetterBags-Themes", ns)
local engine = ns.Soar

local PROVISIONAL = {
  Palette = { Obsidian = { 0.06, 0.10, 0.09, 1 }, Jade = { 0.20, 0.64, 0.50, 1 }, JadeDeep = { 0.07, 0.25, 0.19, 1 },
    Gold = { 0.96, 0.77, 0.32, 1 }, GoldDeep = { 0.60, 0.40, 0.12, 1 }, Sun = { 1.0, 0.90, 0.58, 1 },
    Sea = { 0.14, 0.62, 0.72, 1 }, Sky = { 0.98, 0.70, 0.46, 1 }, Stone = { 0.78, 0.68, 0.50, 1 },
    Scarlet = { 0.76, 0.18, 0.14, 1 }, Ivory = { 0.98, 0.94, 0.82, 1 }, White = { 1, 1, 1, 1 } },
  Textures = { ZandalariTier = "ART\\tier.png", ZandalariTierTop = "ART\\tier_top.png",
    ZandalariShrine = "ART\\shrine.png", ZandalariSeal = "ART\\seal.png", ZandalariSealInner = "ART\\seal_inner.png",
    ZandalariRay = "ART\\ray.png", ZandalariBurst = "ART\\burst.png", ZandalariColumn = "ART\\column.png",
    ZandalariPterrordax = "ART\\pterrordax.png", ZandalariShadow = "ART\\shadow.png",
    ZandalariStreak = "ART\\streak.png", ZandalariLeaf = "ART\\leaf.png", ZandalariMote = "ART\\mote.png",
    ZandalariGlint = "ART\\glint.png", ZandalariFlake = "ART\\flake.png", ZandalariBody = "ART\\body.png" },
  Panel = {
    Fill = { Texture = "ZandalariBody", HorizTile = true, VertTile = true },
    Soar = {
      Open = {
        Reveal = { 0.72, 0.92 }, Away = { 0.92, 1.1 }, Margin = 80,
        Pyramid = { Texture = "ZandalariTier", Top = "ZandalariTierTop", Color = "White", Tiers = 5, Base = 0.9,
          Height = 0.36, Time = { 0, 0.22 }, Stagger = 0.02, Sink = { 0.6, 0.86 } },
        Shrine = { Texture = "ZandalariShrine", Color = "White", Size = 80, Time = { 0.17, 0.32 },
          Base = { 0.5, 1.0 }, Door = { 0.5, 0.7 } },
        Seal = { Textures = { "ZandalariSeal", "ZandalariSealInner" }, Colors = { "White", "White" }, Size = 0.8,
          Spin = 0.25, Time = { 0.25, 0.7 } },
        Burst = { Texture = "ZandalariBurst", Color = "Sun", Size = { 40, 360 }, Time = { 0.32, 0.62 } },
        Rays = { Texture = "ZandalariRay", Color = "Sun", Count = 10, Length = { 160, 340 }, Width = 40, Spin = 0.05,
          Time = { 0.32, 0.8 }, Root = { 0, 0.5 } },
        Column = { Texture = "ZandalariColumn", Color = "Sun", Width = 90, Time = { 0.34, 0.7 } },
        Rise = { Texture = "ZandalariBody", Color = "White", Tile = 256, Cell = 64, Time = { 0.34, 0.72 },
          Stagger = 0.14, Tint = "Sun" },
        Motes = { Textures = { "ZandalariMote", "ZandalariGlint" }, Colors = { "Gold", "Sun" }, Count = 18,
          Size = { 4, 10 }, Life = { 0.4, 0.8 }, Rise = 120 },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.12, 0.3 }, Margin = 300,
        Shadow = { Texture = "ZandalariShadow", Color = "White", Alpha = 0.95, Size = 340, Time = { 0, 0.36 } },
        Flyer = { Texture = "ZandalariPterrordax", Color = "White", Size = 280, Frames = 4, FrameRate = 12,
          Talons = { 0.5, 0.86 }, From = "TOPOUTER", Time = { 0, 0.42, 1.25 } },
        Sheet = { Texture = "ZandalariBody", Color = "White", Tile = 256, Cell = 96, In = { 0, 0.12 }, Sway = 0.3,
          Recede = 0.3, Tilt = 0.25 },
        Gust = { Texture = "ZandalariStreak", Color = "White", Count = 6, Length = 140, Time = { 0.36, 0.8 } },
        Leaves = { Textures = { "ZandalariLeaf", "ZandalariMote" }, Colors = { "White", "Gold" }, Count = 16,
          Size = { 8, 16 }, Life = { 0.4, 0.9 } },
      },
    },
  },
}

local THEME = PROVISIONAL
local file = loadfile(THEMES .. "themes/next/Zandalari.lua")
if file ~= nil then
  local found
  pcall(file, "BetterBags-Themes", { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\",
    RegisterNextTheme = function(t) found = t end })
  if found and found.Panel and found.Panel.Soar then
    THEME = found
  end
end

local function list(from, to, step)
  local out = {}
  for at = from, to + 1e-9, step do table.insert(out, at) end
  return out
end

describe("dump", function()
  it("dumps", function()
    UseNextTheme({ Palette = THEME.Palette, Textures = THEME.Textures, Panel = THEME.Panel })
    -- DUMP_HEIGHT: the screen's height for the full bag against its edge (UIParent, 16:9).
    local tall = tonumber(os.getenv("DUMP_HEIGHT") or "")
    if tall then UIParent:SetSize(tall * 16 / 9, tall) end
    local f = assert(io.open(OUT, "w"))
    local most = { Open = 0, Close = 0 }
    local cases = {
      { "full", 360, 1040, 1000, 458, 1, { Open = list(0.02, 1.2, 0.06), Close = list(0.02, 1.4, 0.06) } },
      { "small", 140, 590, 210, 151.2, 0.7, { Open = list(0.02, 1.2, 0.06), Close = list(0.02, 1.4, 0.06) } },
      -- A full bag as BetterBags places one: the screen's height (the specs' UIParent, 1920 x 1200) against its edge.
      { "screen", UIParent:GetWidth() - 458, UIParent:GetHeight(), UIParent:GetHeight(), 458, 1,
        { Open = list(0.02, 1.2, 0.06), Close = list(0.02, 1.4, 0.06) } },
    }
    for _, case in ipairs(cases) do
      local name, l, t, h, w, sc, times = case[1], case[2], case[3], case[4], case[5], case[6], case[7]
      for _, phase in ipairs({ "Open", "Close" }) do
        engine.Random = (function()
          local seed = 7
          return function() seed = (seed * 16807) % 2147483647; return seed / 2147483647 end
        end)()
        engine:Init()
        local run = engine:Begin({ side = os.getenv("DUMP_SIDE") or "RIGHT", BodyRect = function()
          return l, t, h, w, sc
        end, IsSmall = function() return name == "small" end }, phase)
        local at_list = times[phase]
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
          most[phase] = math.max(most[phase], n)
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
                grad = string.format(" G %.4f %.4f", lo.a, hi.a)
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
    print(string.format("most textures at once: open %d, close %d", most.Open, most.Close))
  end)
end)
