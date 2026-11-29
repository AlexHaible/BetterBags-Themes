-- gilt_dump.lua -- not a test: dumps every quad ns.Gilt (themes/next/Gilt.lua) draws for the Art Deco theme's
-- Panel.Gilt at chosen times, over a full body (458 x 1000), a small one (151.2 x 210 at 0.7) and a full one against
-- the screen's edge (458 x the screen's height), to the file DUMP_OUT, for a storyboard. Each frame is a line
-- "F <case> <phase> <t> <panel alpha>", then a line per shown texture: "Q <layer> <sublevel> <blend> <file> <r g b a>
-- <corners UL LL UR LR, x y each, layer units, y up> <its 8 texture coordinates>", and " G <first r g b a> <second
-- r g b a> <orientation>" after it for a gradient (the frame tracing in, the crown's light). Run as the specs are
-- (tools/spec/README.md), with DUMP_OUT set (and DUMP_STEP, seconds between frames, to dump every frame of a stretch
-- instead of the chosen times; DUMP_FROM and DUMP_TO bound it; DUMP_SIDE LEFT for a panel on the left; DUMP_LEFT and
-- DUMP_TOP to place the small bag elsewhere, against a screen edge; DUMP_WIDTH for another full body's width):
--   DUMP_OUT=/path/quads.txt busted <this addon's folder>/tools/spec/gilt_dump.lua
-- It reads Panel.Gilt, Palette and Textures from themes/next/ArtDeco.lua once that has them; until then from
-- design.md's provisional numbers below (the same as gilt_spec.lua's SHIPPED).
local THEMES = os.getenv("BETTERBAGS_THEMES")
if THEMES:sub(-1) ~= "/" then THEMES = THEMES .. "/" end
local OUT = os.getenv("DUMP_OUT")
local STEP = tonumber(os.getenv("DUMP_STEP") or "")

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\" }
assert(loadfile(THEMES .. "themes/next/Gilt.lua"))("BetterBags-Themes", ns)
local engine = ns.Gilt

local ART = "ART\\"
local function chrome(time)
  local band = { Out = 16, Width = 24 }
  local function b() return { Out = band.Out, Width = band.Width } end
  return { Time = time, Texture = "ArtDecoWindow", Color = "White", Slice = { 24, 24, 24, 24 }, Canvas = 256,
    Full = { Inner = b(), Outer = { Out = 16, Width = 0 }, Top = b(), Bottom = b() },
    Small = { Inner = b(), Outer = b(), Top = b(), Bottom = b() } }
end
local PROVISIONAL = {
  Palette = { Lacquer = { 0.035, 0.035, 0.045, 1 }, Gold = { 0.83, 0.66, 0.34, 1 }, GoldPale = { 0.96, 0.87, 0.62, 1 },
    Champagne = { 0.97, 0.91, 0.74, 1 }, Steel = { 0.80, 0.82, 0.84, 1 }, White = { 1, 1, 1, 1 } },
  Textures = { ArtDecoWindow = ART .. "window.png", ArtDecoBody = ART .. "body.png", ArtDecoRay = ART .. "ray.png",
    ArtDecoCrown = ART .. "crown.png", ArtDecoStep = ART .. "step.png", ArtDecoDoorFill = ART .. "doorfill.png",
    ArtDecoStile = ART .. "stile.png", ArtDecoFan = ART .. "fan.png", ArtDecoSeam = ART .. "seam.png",
    ArtDecoDial = ART .. "dial.png", ArtDecoNeedle = ART .. "needle.png", ArtDecoBubble = ART .. "bubble.png",
    ArtDecoSparkle = ART .. "sparkle.png", ArtDecoGlow = ART .. "glow.png", ArtDecoMote = ART .. "mote.png",
    ArtDecoCrestRays = ART .. "crestrays.png" },
  Panel = {
    Fill = { Texture = "ArtDecoBody", HorizTile = true, VertTile = true },
    Gilt = {
      Open = {
        Reveal = { 0.72, 0.88 }, Away = { 0.88, 1.06 }, Margin = 120,
        Rays = { Texture = "ArtDecoRay", Color = "Gold", Alpha = 0.7, Count = 13, Spread = 180, Length = 150,
          Width = 30, Time = { 0, 0.4 } },
        Rise = { Texture = "ArtDecoBody", Color = "White", Tile = 256, Columns = 5, Lag = 2, Time = { 0.06, 0.5 } },
        Step = { Texture = "ArtDecoStep", Color = "White", Height = 10 },
        Crown = { Texture = "ArtDecoCrown", Color = "White", Size = 96, Small = { X = 64, Y = 6 },
          Full = { X = 229, Y = -100 }, Halo = "ArtDecoGlow", Spark = "ArtDecoSparkle", Light = "Gold",
          Time = { 0.5, 0.72 } },
        Chrome = chrome({ 0.3, 0.5 }),
        Glint = { Texture = "ArtDecoSparkle", Color = "GoldPale", Count = 4, Size = 26, Life = { 0.24, 0.3 },
          Time = { 0.72, 1.02 } },
      },
      Close = {
        Hide = 0.27, Vanish = { 0.12, 0.27 }, Margin = 160,
        Sheet = { Texture = "ArtDecoBody", Color = "White", Tile = 256, In = { 0, 0.12 } },
        Chrome = chrome(),
        Crown = { Texture = "ArtDecoCrown", Color = "White", Size = 96, Small = { X = 64, Y = 6 },
          Full = { X = 229, Y = -100 }, Rays = "ArtDecoCrestRays", Halo = "ArtDecoGlow", Light = "Gold", Time = { 0.42, 0.6 } },
        Doors = { Texture = "ArtDecoDoorFill", Color = "White", Tile = 256, Stile = "ArtDecoStile", Width = 12,
          Fan = "ArtDecoFan", Size = 96, Time = { 0.27, 0.62 } },
        Seam = { Texture = "ArtDecoSeam", Color = "Champagne", Alpha = 0.9, Width = 24, Time = { 0.5, 0.76 } },
        Dial = { Texture = "ArtDecoDial", Needle = "ArtDecoNeedle", Color = "White", Size = 110, Sweep = 150,
          Small = { Y = 16 }, Full = { Y = -60 }, Time = { 0.5, 1.2 } },
        Sink = { Depth = 140, Time = { 0.75, 1.4 } },
        Bubbles = { Texture = "ArtDecoBubble", Spark = "ArtDecoSparkle", Color = "Champagne", Alpha = 0.85, Count = 32,
          Size = 22, Life = { 0.45, 0.7 }, Rise = 220, Wobble = 6, Time = { 0.6, 1.5 } },
      },
    },
  },
}

local THEME = PROVISIONAL
local file = loadfile(THEMES .. "themes/next/ArtDeco.lua")
if file ~= nil then
  local found
  pcall(file, "BetterBags-Themes", { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\",
    RegisterNextTheme = function(t) found = t end })
  if found and found.Panel and found.Panel.Gilt then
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
