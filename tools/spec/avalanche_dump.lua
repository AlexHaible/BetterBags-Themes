-- avalanche_dump.lua -- not a test: dumps every quad ns.Avalanche (themes/next/Avalanche.lua) draws for the Races -
-- Highmountain theme's Panel.Avalanche at chosen times, over a full body (458 x 1000) and a small one (151.2 x 210 at
-- 0.7), to the file DUMP_OUT, for a storyboard. Each frame is a line "F <case> <phase> <t> <panel alpha>", then a line
-- per shown texture: "Q <layer> <sublevel> <blend> <file> <r g b a> <corners UL LL UR LR, x y each, layer units, y up>
-- <its 8 texture coordinates>", and " G <a left> <a right>" after it for a gradient (HORIZONTAL, its first color on UL
-- and LL; the engine draws none). Run as the specs are (tools/spec/README.md), with DUMP_OUT set (and DUMP_STEP, seconds
-- between frames, to dump every frame of a stretch instead of the chosen times; DUMP_FROM and DUMP_TO bound it):
--   DUMP_OUT=/path/quads.txt busted <this addon's folder>/tools/spec/avalanche_dump.lua
-- It reads Panel.Avalanche, Palette and Textures from themes/next/Highmountain.lua once that has them; until then from
-- design.md's provisional numbers below (the same as avalanche_spec.lua's SHIPPED).
local THEMES = os.getenv("BETTERBAGS_THEMES")
if THEMES:sub(-1) ~= "/" then THEMES = THEMES .. "/" end
local OUT = os.getenv("DUMP_OUT")
local STEP = tonumber(os.getenv("DUMP_STEP") or "")

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\" }
assert(loadfile(THEMES .. "themes/next/Avalanche.lua"))("BetterBags-Themes", ns)
local engine = ns.Avalanche

local PROVISIONAL = {
  Palette = { Slate = { 0.11, 0.11, 0.12, 1 }, Stone = { 0.36, 0.37, 0.40, 1 }, Antler = { 0.90, 0.85, 0.72, 1 },
    River = { 0.30, 0.78, 0.80, 1 }, Sky = { 0.62, 0.82, 0.96, 1 }, Snow = { 0.95, 0.97, 1.0, 1 } },
  Textures = { HighmountainBeam = "beam.png", HighmountainTip = "tip.png", HighmountainBurr = "burr.png",
    HighmountainTine = "tine.png", HighmountainPalm = "palm.png", HighmountainRunes = "runes.png",
    HighmountainGlowLine = "glow_line.png", HighmountainPuff = "puff.png", HighmountainPuff2 = "puff2.png",
    HighmountainPowder = "powder.png", HighmountainRock1 = "rock_1.png", HighmountainRock2 = "rock_2.png",
    HighmountainRock3 = "rock_3.png", HighmountainDrift = "drift.png", HighmountainDust = "dust.png",
    HighmountainFlake = "flake.png", HighmountainMote = "mote.png", HighmountainBody = "body.png" },
  Panel = {
    Fill = { Texture = "HighmountainBody", HorizTile = true, VertTile = true },
    Avalanche = {
      Open = {
        Reveal = { 0.76, 0.95 }, Away = { 0.95, 1.12 }, Margin = 60,
        Burr = { Texture = "HighmountainBurr", Color = "White", Size = 56, Time = { 0, 0.16 } },
        Beam = { Texture = "HighmountainBeam", Tip = "HighmountainTip", Color = "White", Width = { 40, 24 },
          Time = { 0.04, 0.52 }, Band = { 0.2, 0.8 }, TipEnd = 0.9 },
        Tines = { Texture = "HighmountainTine", Color = "White", Count = 9, Length = { 32, 80 }, Width = 14,
          Time = 0.16, Lean = 0.55 },
        Palm = { Texture = "HighmountainPalm", Color = "White", Size = 150, Time = { 0.52, 0.7 } },
        Runes = { Texture = "HighmountainRunes", Color = "River", Time = { 0.54, 0.8 } },
        Fill = { Texture = "HighmountainBody", Color = "White", Tile = 256, Cell = 64, Time = { 0.3, 0.74 },
          Tint = "Antler" },
        Dust = { Texture = "HighmountainDust", Colors = { "Antler", "Snow" }, Count = 22, Size = { 6, 14 },
          Life = { 0.4, 0.8 }, Drift = 40 },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.12, 0.3 }, Margin = 48,
        Rumble = { Time = { 0, 0.3 }, Tremble = 3, Sift = 12, Texture = "HighmountainFlake", Color = "Snow",
          Size = { 4, 9 } },
        Body = { Texture = "HighmountainBody", Color = "White", Tile = 256, In = { 0, 0.12 }, Cell = 64, Jitter = 0.2 },
        Front = { Textures = { "HighmountainPuff", "HighmountainPuff2" }, Colors = { "Snow", "Sky" }, Count = 26,
          Size = { 90, 170 }, Time = { 0.3, 0.85 }, Billow = 6 },
        Rocks = { Textures = { "HighmountainRock1", "HighmountainRock2", "HighmountainRock3" }, Color = "White",
          Count = 6, Size = { 26, 46 }, Bounce = 0.35, Spin = 4 },
        Drift = { Texture = "HighmountainDrift", Color = "White", Height = 0.3, Time = { 0.6, 1.0 }, Settle = 0.06,
          Out = { 1.35, 1.6 } },
        Powder = { Texture = "HighmountainPowder", Colors = { "Snow", "Sky" }, Count = 14, Size = { 100, 180 },
          Life = { 0.6, 1.0 }, Rise = 60, Drift = 30 },
        Glints = { Texture = "HighmountainMote", Colors = { "Snow", "River" }, Count = 14, Size = { 8, 16 },
          Life = { 0.3, 0.6 } },
      },
    },
  },
}

local THEME = PROVISIONAL
local file = loadfile(THEMES .. "themes/next/Highmountain.lua")
if file ~= nil then
  local found
  pcall(file, "BetterBags-Themes", { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\",
    RegisterNextTheme = function(t) found = t end })
  if found and found.Panel and found.Panel.Avalanche then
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
    }
    for _, case in ipairs(cases) do
      local name, l, t, h, w, sc, times = case[1], case[2], case[3], case[4], case[5], case[6], case[7]
      for _, phase in ipairs({ "Open", "Close" }) do
        engine.Random = (function()
          local seed = 7
          return function() seed = (seed * 16807) % 2147483647; return seed / 2147483647 end
        end)()
        engine:Init()
        local run = engine:Begin({ side = "RIGHT", BodyRect = function() return l, t, h, w, sc end }, phase)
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
