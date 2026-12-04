-- tangle_dump.lua -- not a test: dumps every quad ns.Tangle (themes/next/Tangle.lua) draws for the Races - Haranir
-- theme's Panel.Tangle at chosen times, over a full body (458 x 1000), a small one (151.2 x 210 at 0.7) and a full one
-- against the screen's edge (458 x the screen's height), to the file DUMP_OUT, for a storyboard. Each frame is a line
-- "F <case> <phase> <t> <panel alpha>", then a line per shown texture: "Q <layer> <sublevel> <blend> <file> <r g b a>
-- <corners UL LL UR LR, x y each, layer units, y up> <its 8 texture coordinates>", and " G <a first> <a second>
-- <orientation>" after it for a gradient (the soil's soft edges). Run as the specs are (tools/spec/README.md), with
-- DUMP_OUT set (and DUMP_STEP, seconds between frames, to dump every frame of a stretch instead of the chosen times;
-- DUMP_FROM and DUMP_TO bound it; DUMP_SIDE LEFT for a panel on the left):
--   DUMP_OUT=/path/quads.txt busted <this addon's folder>/tools/spec/tangle_dump.lua
-- It reads Panel.Tangle, Palette and Textures from themes/next/Haranir.lua once that has them; until then from
-- design.md's provisional numbers below (the same as tangle_spec.lua's SHIPPED).
local THEMES = os.getenv("BETTERBAGS_THEMES")
if THEMES:sub(-1) ~= "/" then THEMES = THEMES .. "/" end
local OUT = os.getenv("DUMP_OUT")
local STEP = tonumber(os.getenv("DUMP_STEP") or "")

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\" }
assert(loadfile(THEMES .. "themes/next/Tangle.lua"))("BetterBags-Themes", ns)
local engine = ns.Tangle

local ART = "ART\\"
local PROVISIONAL = {
  Palette = { Loam = { 0.07, 0.06, 0.09, 1 }, Bark = { 0.36, 0.26, 0.22, 1 }, Moss = { 0.30, 0.46, 0.22, 1 },
    Leaf = { 0.44, 0.62, 0.30, 1 }, Spore = { 0.52, 1.0, 0.86, 1 }, Lumen = { 0.68, 0.94, 0.52, 1 },
    Violet = { 0.74, 0.52, 1.0, 1 }, Amber = { 1.0, 0.76, 0.40, 1 }, White = { 1, 1, 1, 1 } },
  Textures = { HaranirRoot = ART .. "root.png", HaranirVine = ART .. "vine.png", HaranirTip = ART .. "tip.png",
    HaranirBloom = ART .. "bloom.png", HaranirCap = ART .. "cap.png", HaranirSpore = ART .. "spore.png",
    HaranirHalo = ART .. "halo.png", HaranirThread = ART .. "thread.png", HaranirSoil = ART .. "soil.png",
    HaranirCrumb = ART .. "crumb.png", HaranirLeaf = ART .. "leaf.png", HaranirRot = ART .. "rot.png",
    HaranirBody = ART .. "body.png", HaranirGlow = ART .. "glow.png", HaranirMote = ART .. "mote.png" },
  Panel = {
    Fill = { Texture = "HaranirBody", HorizTile = true, VertTile = true },
    Tangle = {
      Open = {
        Reveal = { 0.77, 0.92 }, Away = { 0.92, 1.1 }, Margin = 120,
        Roots = { Texture = "HaranirRoot", Tip = "HaranirTip", Color = "White", Width = 26, Time = { 0, 0.4 },
          Sway = 0.3, TipBase = { 0, 0.5 }, Crumb = "HaranirCrumb", CrumbColor = "Bark", Crumbs = 6 },
        Vines = { Texture = "HaranirVine", Tip = "HaranirTip", Halo = "HaranirHalo", Color = "White", Glow = "Spore",
          Width = 12, Count = 6, Time = { 0.18, 0.62 } },
        Weave = { Texture = "HaranirBody", Color = "White", Tile = 256, Time = { 0.2, 0.77 }, Knit = 0.28 },
        Blooms = { Texture = "HaranirBloom", Color = "Violet", Size = 56, Frames = 4, FrameRate = 12, Count = 4,
          Stem = { 0.5, 0.9 } },
        Caps = { Texture = "HaranirCap", Color = "White", Size = 20, Count = 6, Base = { 0.5, 0.95 } },
        Spores = { Texture = "HaranirSpore", Colors = { "Spore", "Lumen", "Violet" }, Count = 16, Size = { 5, 11 },
          Life = { 0.6, 1.1 }, Rise = 70 },
        Glow = { Texture = "HaranirGlow", Color = "Spore", Alpha = 0.14, Pulse = 1.2 },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.12, 0.3 }, Margin = 160,
        Sheet = { Texture = "HaranirBody", Color = "White", Tile = 256, Cell = 80, In = { 0, 0.12 } },
        Rot = { Texture = "HaranirRot", Color = "Bark", Alpha = 0.45, Time = { 0, 0.55 } },
        Threads = { Texture = "HaranirThread", Color = "Spore", Count = 6, Width = 14, Time = { 0, 0.5 } },
        Roots = { Texture = "HaranirRoot", Tip = "HaranirTip", Color = "White", Width = 18, Count = 4,
          Time = { 0.04, 0.42 } },
        Sink = { Time = { 0.42, 1.2 }, Shrink = 1 },
        Soil = { Texture = "HaranirSoil", Color = "White", Height = 100, Time = { 0.05, 1.64 } },
        Litter = { Textures = { "HaranirCrumb", "HaranirLeaf" }, Colors = { "Bark", "Leaf", "Moss" }, Count = 16,
          Size = { 6, 14 }, Life = { 0.24, 0.35 } },
        Spores = { Texture = "HaranirSpore", Colors = { "Spore", "Lumen", "Violet" }, Count = 10, Size = { 4, 9 },
          Life = { 0.35, 1.0 }, Fall = 40 },
      },
    },
  },
}

local THEME = PROVISIONAL
local file = loadfile(THEMES .. "themes/next/Haranir.lua")
if file ~= nil then
  local found
  pcall(file, "BetterBags-Themes", { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\",
    RegisterNextTheme = function(t) found = t end })
  if found and found.Panel and found.Panel.Tangle then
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
