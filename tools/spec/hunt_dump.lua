-- hunt_dump.lua -- not a test: dumps every quad ns.Hunt (themes/next/Hunt.lua) draws for the Races - Mag'har Orc theme's
-- Panel.Hunt at chosen times, over a full body (458 x 1000), a small one (151.2 x 210 at 0.7) and a full panel as placed
-- on the screen (the screen's height, against its right edge; case "screen"), to the file DUMP_OUT,
-- for a storyboard. Each frame is a line "F <case> <phase> <t> <panel alpha>", then a line per shown texture:
-- "Q <layer> <sublevel> <blend> <file> <r g b a> <corners UL LL UR LR, x y each, layer units, y up> <its 8 texture
-- coordinates>", and " G <a left> <a right>" after it for a gradient (HORIZONTAL, its first color on UL and LL; the engine
-- draws none). Run as the specs are (tools/spec/README.md), with DUMP_OUT set (and DUMP_STEP, seconds between frames, to
-- dump every frame of a stretch instead of the chosen times; DUMP_FROM and DUMP_TO bound it):
--   DUMP_OUT=/path/quads.txt busted <this addon's folder>/tools/spec/hunt_dump.lua
-- It reads Panel.Hunt, Palette and Textures from themes/next/Maghar.lua once that has them; until then from design.md's
-- provisional numbers below (the same as hunt_spec.lua's SHIPPED).
local THEMES = os.getenv("BETTERBAGS_THEMES")
if THEMES:sub(-1) ~= "/" then THEMES = THEMES .. "/" end
local OUT = os.getenv("DUMP_OUT")
local STEP = tonumber(os.getenv("DUMP_STEP") or "")

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\" }
assert(loadfile(THEMES .. "themes/next/Hunt.lua"))("BetterBags-Themes", ns)
local engine = ns.Hunt

local PROVISIONAL = {
  Palette = { Dusk = { 0.14, 0.10, 0.11, 1 }, Hide = { 0.70, 0.53, 0.37, 1 }, Rawhide = { 0.86, 0.74, 0.56, 1 },
    Bone = { 0.92, 0.88, 0.78, 1 }, Sinew = { 0.55, 0.40, 0.28, 1 }, Umber = { 0.42, 0.27, 0.17, 1 },
    Grass = { 0.62, 0.68, 0.30, 1 }, Sky = { 0.92, 0.58, 0.66, 1 }, Spirit = { 0.58, 0.84, 0.98, 1 },
    Chalk = { 0.95, 0.93, 0.88, 1 }, White = { 1, 1, 1, 1 } },
  Textures = { MagharBone = "ART\\bone.png", MagharBoneEnd = "ART\\bone_end.png", MagharKnot = "ART\\knot.png",
    MagharLace = "ART\\lace.png", MagharHem = "ART\\hem.png", MagharWolfHowl = "ART\\wolf_howl.png",
    MagharWolfRun = "ART\\wolf_run.png", MagharHowlRing = "ART\\howl_ring.png", MagharWisp = "ART\\wisp.png",
    MagharDust = "ART\\dust.png", MagharGrassBit = "ART\\grass_bit.png", MagharFlake = "ART\\flake.png",
    MagharMote = "ART\\mote.png", MagharBody = "ART\\body.png",
    MagharScrapRim = "ART\\scrap_rim.png" },
  Panel = {
    Fill = { Texture = "MagharBody", HorizTile = true, VertTile = true },
    Hunt = {
      Open = {
        Reveal = { 0.72, 0.92 }, Away = { 0.92, 1.1 }, Margin = 80,
        Bones = { Texture = "MagharBone", End = "MagharBoneEnd", Color = "White", Width = 16, Time = { 0, 0.45 },
          Stagger = 0.05, Over = 20, Band = { 0.2, 0.8 }, EndAt = 0.85 },
        Knots = { Texture = "MagharKnot", Color = "White", Size = 28, Time = 0.15 },
        Laces = { Texture = "MagharLace", Color = "White", Count = 3, Width = 7, Time = { 0.2, 0.55 } },
        Hide = { Texture = "MagharBody", Color = "White", Tile = 256, Cells = 36, Start = 0.35, Slack = 0.12,
          Time = { 0.24, 0.7 }, Overshoot = 0.04, Tint = "Hide", Hem = "MagharHem", HemWidth = 14 },
        Wolves = { Texture = "MagharWolfHowl", Color = "White", Count = 2, Size = 140,
          Places = { "BOTTOMINNER", "BOTTOMOUTER" }, Time = { 0.05, 0.9 }, Rise = 30, FrameRate = 10, Frames = 4,
          Paws = { 0.5, 0.95 }, Muzzle = { 0.78, 0.12 } },
        Rings = { Texture = "MagharHowlRing", Color = "Spirit", Count = 4, Every = 0.1, Size = { 70, 210 }, Life = 0.5 },
        Wisps = { Texture = "MagharWisp", Colors = { "Spirit", "White" }, Count = 6, Size = { 6, 14 },
          Life = { 0.4, 0.8 }, Rise = 50 },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.12, 0.3 }, Margin = 160,
        Snap = { Texture = "MagharLace", Color = "White", Width = 5, Time = { 0.06, 0.2 }, Tremble = 2, Laces = 12,
          Whip = 1.2 },
        Body = { Texture = "MagharBody", Color = "White", Tile = 256, In = { 0, 0.12 }, Cell = 64, Jitter = 0.35,
          Rim = "MagharScrapRim", RimColor = "Rawhide", RimWidth = 5 },
        Pack = { Texture = "MagharWolfRun", Color = "White", Count = 6, Size = { 120, 160 }, Time = { 0.3, 1.2 },
          Lanes = 3, Speed = 1000, FrameRate = 12, Frames = 4, Jaws = { 0.86, 0.42 }, From = "OUTER" },
        Scraps = { Flap = 0.9, Spin = 3, Fall = 2400 },
        Bones = { Texture = "MagharBone", End = "MagharBoneEnd", Color = "White", Width = 16, Over = 10,
          Band = { 0.2, 0.8 }, EndAt = 0.85, Time = { 0.32, 0.8 }, Fall = 700, Spin = 2, Knot = "MagharKnot",
          KnotSize = 28 },
        Dust = { Textures = { "MagharDust", "MagharGrassBit" }, Colors = { "Rawhide", "Grass" }, Count = 20,
          Size = { 8, 18 }, Life = { 0.3, 0.6 } },
      },
    },
  },
}

local THEME = PROVISIONAL
local file = loadfile(THEMES .. "themes/next/Maghar.lua")
if file ~= nil then
  local found
  pcall(file, "BetterBags-Themes", { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\",
    RegisterNextTheme = function(t) found = t end })
  if found and found.Panel and found.Panel.Hunt then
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
    local f = assert(io.open(OUT, "w"))
    local most = { Open = 0, Close = 0 }
    local cases = {
      { "full", 360, 1040, 1000, 458, 1, { Open = list(0.02, 1.2, 0.06), Close = list(0.02, 1.7, 0.06) } },
      { "small", 140, 590, 210, 151.2, 0.7, { Open = list(0.02, 1.2, 0.06), Close = list(0.02, 1.7, 0.06) } },
      -- A full panel as BetterBags places one on the right of the screen: the screen's height, against its edge.
      { "screen", UIParent:GetWidth() - 458, UIParent:GetHeight(), UIParent:GetHeight(), 458, 1,
        { Open = list(0.02, 1.2, 0.06), Close = list(0.02, 1.7, 0.06) } },
    }
    for _, case in ipairs(cases) do
      local name, l, t, h, w, sc, times = case[1], case[2], case[3], case[4], case[5], case[6], case[7]
      for _, phase in ipairs({ "Open", "Close" }) do
        engine.Random = (function()
          local seed = 7
          return function() seed = (seed * 16807) % 2147483647; return seed / 2147483647 end
        end)()
        engine:Init()
        local run = engine:Begin({ side = "RIGHT", BodyRect = function() return l, t, h, w, sc end,
          IsSmall = function() return name == "small" end }, phase)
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
    print(string.format("most textures at once: open %d, close %d", most.Open, most.Close))
  end)
end)
