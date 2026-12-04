-- caravan_dump.lua -- not a test: dumps every quad ns.Caravan (themes/next/Caravan.lua) draws for the Races - Vulpera
-- theme's Panel.Caravan at chosen times, over a full body (458 x 1000), a small one (151.2 x 210 at 0.7) and a full one
-- against the screen's edge (458 x the screen's height), to the file DUMP_OUT, for a storyboard. Each frame is a line
-- "F <case> <phase> <t> <panel alpha>", then a line per shown texture: "Q <layer> <sublevel> <blend> <file> <r g b a>
-- <corners UL LL UR LR, x y each, layer units, y up> <its 8 texture coordinates>", and " G <a first> <a second>
-- <orientation>" after it for a gradient (the haze's band). Run as the specs are (tools/spec/README.md), with DUMP_OUT set
-- (and DUMP_STEP, seconds between frames, to dump every frame of a stretch instead of the chosen times; DUMP_FROM and
-- DUMP_TO bound it; DUMP_SIDE LEFT for a panel on the left):
--   DUMP_OUT=/path/quads.txt busted <this addon's folder>/tools/spec/caravan_dump.lua
-- It reads Panel.Caravan, Palette and Textures from themes/next/Vulpera.lua once that has them; until then from
-- design.md's provisional numbers below (the same as caravan_spec.lua's SHIPPED).
local THEMES = os.getenv("BETTERBAGS_THEMES")
if THEMES:sub(-1) ~= "/" then THEMES = THEMES .. "/" end
local OUT = os.getenv("DUMP_OUT")
local STEP = tonumber(os.getenv("DUMP_STEP") or "")

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\" }
assert(loadfile(THEMES .. "themes/next/Caravan.lua"))("BetterBags-Themes", ns)
local engine = ns.Caravan

local PROVISIONAL = {
  Palette = { Dusk = { 0.10, 0.07, 0.11, 1 }, Canvas = { 0.86, 0.74, 0.56, 1 }, Sand = { 0.93, 0.78, 0.52, 1 },
    Dune = { 0.80, 0.55, 0.30, 1 }, Lantern = { 1.0, 0.80, 0.46, 1 }, White = { 1, 1, 1, 1 } },
  Textures = { VulperaWagon = "ART\\wagon.png", VulperaWheel = "ART\\wheel.png", VulperaAlpaca = "ART\\alpaca.png",
    VulperaRoll = "ART\\roll.png", VulperaPole = "ART\\pole.png", VulperaPoleCap = "ART\\pole_cap.png",
    VulperaCord = "ART\\cord.png", VulperaDust = "ART\\dust.png", VulperaStorm = "ART\\storm.png",
    VulperaStreak = "ART\\streak.png", VulperaGrain = "ART\\grain.png", VulperaMote = "ART\\mote.png",
    VulperaTail = "ART\\tail.png", VulperaGlow = "ART\\glow.png", VulperaBody = "ART\\body.png" },
  Panel = {
    Fill = { Texture = "VulperaBody", HorizTile = true, VertTile = true },
    Caravan = {
      Open = {
        Reveal = { 0.72, 0.92 }, Away = { 0.92, 1.1 }, Margin = 120,
        Wagon = { Texture = "VulperaWagon", Wheel = "VulperaWheel", Color = "White", Size = 200,
          Hubs = { { 0.28, 0.80 }, { 0.72, 0.80 } }, WheelRadius = 0.18, Roof = { 0.5, 0.14 }, Lamp = { 0.86, 0.40 },
          Hitch = { 0.98, 0.66 }, Ground = 0.98, Time = { 0, 0.26, 0.72, 0.96 } },
        Team = { Texture = "VulperaAlpaca", Color = "White", Size = 70, Frames = 4, FrameRate = 10,
          Harness = { 0.12, 0.56 }, Count = 2, Gap = 6 },
        Poles = { Texture = "VulperaPole", Cap = "VulperaPoleCap", Cord = "VulperaCord", Color = "White", Width = 10,
          Time = { 0.1, 0.5 } },
        Canopy = { Texture = "VulperaBody", Roll = "VulperaRoll", Color = "White", Tile = 256, Cell = 64,
          Time = { 0.26, 0.72 }, Stagger = 0.1, Billow = 0.12, Tint = "Lantern" },
        Dust = { Texture = "VulperaDust", Grain = "VulperaGrain", Colors = { "Sand", "Dune" }, Count = 14,
          Size = { 20, 48 }, Life = { 0.3, 0.6 } },
        Lamp = { Texture = "VulperaGlow", Color = "Lantern", Size = 48, Pulse = 2 },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.12, 0.3 }, Margin = 160,
        Haze = { Texture = "VulperaStorm", Color = "Sand", Alpha = 0.5, Speed = 900, Time = { 0, 0.45, 1.0 } },
        Sheet = { Texture = "VulperaBody", Color = "White", Tile = 256, Cell = 80, In = { 0, 0.12 },
          Strip = { 0.3, 0.7 }, Tumble = 1.5, Flutter = 0.08 },
        Streaks = { Texture = "VulperaStreak", Color = "Sand", Count = 14, Length = 140, Speed = 1400,
          Time = { 0.05, 0.9 } },
        Grains = { Textures = { "VulperaGrain", "VulperaMote" }, Colors = { "Sand", "Dune" }, Count = 24,
          Size = { 3, 7 }, Life = { 0.3, 0.7 } },
        Tail = { Texture = "VulperaTail", Color = "White", Size = 150, Frames = 4, FrameRate = 10,
          Root = { 0.12, 0.88 }, Time = { 0.7, 1.15 } },
      },
    },
  },
}

local THEME = PROVISIONAL
local file = loadfile(THEMES .. "themes/next/Vulpera.lua")
if file ~= nil then
  local found
  pcall(file, "BetterBags-Themes", { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\",
    RegisterNextTheme = function(t) found = t end })
  if found and found.Panel and found.Panel.Caravan then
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
                grad = string.format(" G %.4f %.4f %s", lo.a, hi.a, tex._gradient.orientation)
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
