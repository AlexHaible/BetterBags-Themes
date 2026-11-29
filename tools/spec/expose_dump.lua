-- expose_dump.lua -- not a test: dumps every quad ns.Expose (themes/next/Expose.lua) draws for the MacOS - Dark theme's
-- Panel.Expose at chosen times, over a full body (458 x 1000), a small one (151.2 x 210 at 0.7) and a full one against
-- the screen's edge (458 x the screen's height), to the file DUMP_OUT, for a storyboard. Each frame is a line
-- "F <case> <phase> <t> <panel alpha>", then a line per shown texture: "Q <layer> <sublevel> <blend> <file> <r g b a>
-- <corners UL LL UR LR, x y each, layer units, y up> <its 8 texture coordinates>", and " G <first r g b a> <second
-- r g b a> <orientation>" after it for a gradient (the veil's soft edges). Run as the specs are (tools/spec/README.md),
-- with DUMP_OUT set (and DUMP_STEP, seconds between frames, to dump every frame of a stretch instead of the chosen
-- times; DUMP_FROM and DUMP_TO bound it; DUMP_SIDE LEFT for a panel on the left; DUMP_LEFT and DUMP_TOP to place the
-- small bag elsewhere, against a screen edge; DUMP_HEIGHT for the screen's height):
--   DUMP_OUT=/path/quads.txt busted <this addon's folder>/tools/spec/expose_dump.lua
-- It reads Panel.Expose, Palette and Textures from themes/next/MacOSDark.lua once that has them; until then from
-- design.md's provisional numbers below (the same as expose_spec.lua's).
local THEMES = os.getenv("BETTERBAGS_THEMES")
if THEMES:sub(-1) ~= "/" then THEMES = THEMES .. "/" end
local OUT = os.getenv("DUMP_OUT")
local STEP = tonumber(os.getenv("DUMP_STEP") or "")

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\" }
assert(loadfile(THEMES .. "themes/next/Expose.lua"))("BetterBags-Themes", ns)
local engine = ns.Expose

local ART = "ART\\"
local PROVISIONAL = {
  Palette = { White = { 1, 1, 1, 1 }, Hairline = { 0, 0, 0, 1 }, Accent = { 0.04, 0.52, 1, 1 } },
  Textures = { MacOSDarkBody = ART .. "body.png", MacOSDarkBlur = ART .. "blur.png",
    MacOSDarkWindow = ART .. "window.png", MacOSDarkShadow = ART .. "shadow.png", MacOSDarkVeil = ART .. "veil.png",
    MacOSDarkGhost = ART .. "ghost.png", MacOSDarkGlow = ART .. "glow.png", MacOSDarkClose = ART .. "close.png",
    MacOSDarkYellow = ART .. "light_yellow.png", MacOSDarkGreen = ART .. "light_green.png" },
  Panel = {
    Fill = { Texture = "MacOSDarkBody", HorizTile = true, VertTile = true },
    Expose = {
      Open = {
        Reveal = { 0.72, 0.88 }, Away = { 0.88, 1.06 }, Margin = 120,
        Veil = { Texture = "MacOSDarkVeil", Color = "Hairline", Alpha = 0.6, Soft = 40, Crop = 0.28,
          Time = { 0, 0.22 },
          Lift = { 0.62, 0.86 } },
        Ghosts = { Texture = "MacOSDarkGhost", Color = "White", Alpha = 0.92, Count = 4, Size = 0.5, Spread = 1,
          Drift = 24, Slice = { 64, 12, 28, 12 }, Canvas = 256, Band = 0.6, Time = { 0.02, 0.3 },
          Out = { 0.4, 0.68 } },
        Window = { Texture = "MacOSDarkBlur", Color = "White", Tile = 256, Cell = 256, From = 0.7, Drop = 40,
          Time = { 0.14, 0.62 }, In = 0.16 },
        Focus = { Texture = "MacOSDarkBody", Color = "White", Time = { 0.32, 0.66 } },
        Chrome = { Texture = "MacOSDarkWindow", Color = "White", Slice = { 12, 12, 28, 12 }, Canvas = 256,
          Full = { Inner = { Out = 12, Width = 12 }, Top = { Out = 0, Width = 28 } },
          Small = { Inner = { Out = 12, Width = 12 }, Outer = { Out = 12, Width = 12 }, Top = { Out = 0, Width = 28 },
            Bottom = { Out = 12, Width = 12 } } },
        Shadow = { Texture = "MacOSDarkShadow", Color = "White", Spread = 24, Edge = 48, Sizes = "Small",
          Time = { 0.3, 0.6 } },
        Lights = { Textures = { "MacOSDarkClose", "MacOSDarkYellow", "MacOSDarkGreen" }, Color = "White",
          Size = 16, Step = 20, X = 20, Y = 14, Time = { 0.46, 0.84 } },
        Glow = { Texture = "MacOSDarkGlow", Color = "Accent", Alpha = 0.35, BlendMode = "ADD", Spread = 22,
          Inside = 4, Time = { 0.56, 0.92 } },
      },
    },
  },
}

local THEME = PROVISIONAL
local file = loadfile(THEMES .. "themes/next/MacOSDark.lua")
if file ~= nil then
  local found
  pcall(file, "BetterBags-Themes", { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\",
    RegisterNextTheme = function(t) found = t end })
  if found and found.Panel and found.Panel.Expose then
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
    local most = 0
    local sl, st = tonumber(os.getenv("DUMP_LEFT") or "140"), tonumber(os.getenv("DUMP_TOP") or "590")
    local cases = {
      { "full", 360, 1040, 1000, 458, 1, false },
      { "small", sl, st, 210, 151.2, 0.7, true },
      -- A full bag as BetterBags places one: the screen's height (the specs' UIParent, 1920 x 1200) against its edge.
      { "screen", UIParent:GetWidth() - 458, UIParent:GetHeight(), UIParent:GetHeight(), 458, 1, false },
    }
    local side = os.getenv("DUMP_SIDE") or "RIGHT"
    for _, case in ipairs(cases) do
      local name, l, t, h, w, sc, small = case[1], case[2], case[3], case[4], case[5], case[6], case[7]
      if name == "screen" and side == "LEFT" then l = 0 end
      engine.Random = (function()
        local seed = 7
        return function() seed = (seed * 16807) % 2147483647; return seed / 2147483647 end
      end)()
      engine:Init()
      local run = engine:Begin({ side = side, BodyRect = function()
        return l, t, h, w, sc
      end, IsSmall = function() return small end }, "Open")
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
        if name == "full" then most = math.max(most, n) end
      end
      for _, at in ipairs(at_list) do
        local alpha = run:Draw(at)
        f:write(string.format("F %s %s %.3f %.4f\n", name, "Open", at, alpha))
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
      print(string.format("%s Open: clear %.3f, reach %.3f, drop %.1f", name, run.clear,
        run.posing and run.posing.A or 0, run.posing and run.posing.D or 0))
      run:Release()
    end
    f:close()
    UIParent:SetSize(1920, 1200)
    print(string.format("most textures at once (458 x 1000): open %d (ceiling %d)", most, engine.OPEN_MOST))
  end)
end)
