-- glaze_dump.lua -- not a test: dumps every quad ns.Glaze (themes/next/Glaze.lua) draws for the Aero Glass theme's
-- Panel.Glaze at chosen times, over a full body (458 x 1000), a small one (151.2 x 210 at 0.7) and a full one against
-- the screen's edge (458 x the screen's height), to the file DUMP_OUT, for a storyboard. Each frame is a line
-- "F <case> <phase> <t> <panel alpha>", then a line per shown texture: "Q <layer> <sublevel> <blend> <file> <r g b a>
-- <corners UL LL UR LR, x y each, layer units, y up> <its 8 texture coordinates>", and " G <first r g b a> <second
-- r g b a> <orientation>" after it for a gradient (the taskbar's soft ends, the close's depth shade). Run as the specs
-- are (tools/spec/README.md), with DUMP_OUT set (and DUMP_STEP, seconds between frames, to dump every frame of a stretch
-- instead of the chosen times; DUMP_FROM and DUMP_TO bound it; DUMP_SIDE LEFT for a panel on the left; DUMP_LEFT and
-- DUMP_TOP to place the small bag elsewhere, against a screen edge; DUMP_SOFT for the glint's Soft):
--   DUMP_OUT=/path/quads.txt busted <this addon's folder>/tools/spec/glaze_dump.lua
-- It reads Panel.Glaze, Palette and Textures from themes/next/AeroGlass.lua once that has them; until then from
-- design.md's provisional numbers below (the same as glaze_spec.lua's SHIPPED).
local THEMES = os.getenv("BETTERBAGS_THEMES")
if THEMES:sub(-1) ~= "/" then THEMES = THEMES .. "/" end
local OUT = os.getenv("DUMP_OUT")
local STEP = tonumber(os.getenv("DUMP_STEP") or "")

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\" }
assert(loadfile(THEMES .. "themes/next/Glaze.lua"))("BetterBags-Themes", ns)
local engine = ns.Glaze

local ART = "ART\\"
local function frameSpec()
  return { Texture = "AeroGlassWindow", Color = "White", Slice = { 12, 12, 28, 12 }, Canvas = 256,
    Full = { Inner = { Out = 12, Width = 12 }, Top = { Out = 0, Width = 28 } },
    Small = { Inner = { Out = 12, Width = 12 }, Outer = { Out = 12, Width = 12 }, Top = { Out = 0, Width = 28 },
      Bottom = { Out = 12, Width = 12 } } }
end
local PROVISIONAL = {
  Palette = { GlassDeep = { 0.05, 0.12, 0.18, 1 }, Glass = { 0.30, 0.55, 0.72, 1 }, Sky = { 0.58, 0.80, 0.96, 1 },
    Aqua = { 0.45, 0.92, 0.96, 1 }, Sheen = { 0.92, 0.97, 1.0, 1 }, Ink = { 0.03, 0.06, 0.10, 1 },
    Aurora = { 0.42, 0.95, 0.70, 1 }, Hot = { 0.40, 0.78, 1.0, 1 }, White = { 1, 1, 1, 1 } },
  Textures = { AeroGlassWindow = ART .. "window.png", AeroGlassGhost = ART .. "ghost.png",
    AeroGlassTaskbar = ART .. "taskbar.png", AeroGlassTaskButton = ART .. "taskbutton.png",
    AeroGlassHot = ART .. "hot.png", AeroGlassSweep = ART .. "sweep.png", AeroGlassSparkle = ART .. "sparkle.png",
    AeroGlassReflect = ART .. "reflect.png", AeroGlassBody = ART .. "body.png" },
  Panel = {
    Fill = { Texture = "AeroGlassBody", HorizTile = true, VertTile = true },
    Glaze = {
      Open = {
        Reveal = { 0.64, 0.8 }, Away = { 0.8, 1.0 }, Margin = 120,
        Taskbar = { Texture = "AeroGlassTaskbar", Color = "White", Height = 40, Time = { 0, 0.22 } },
        Button = { Texture = "AeroGlassTaskButton", Hot = "AeroGlassHot", Color = "White", Glow = "Hot", Width = 64,
          Time = { 0.04, 0.26 } },
        Thumb = { Width = 120, Time = { 0.16, 0.34 } },
        Zoom = { Time = { 0.34, 0.64 } },
        Window = { Texture = "AeroGlassBody", Color = "White", Tile = 256, Cell = 128 },
        Chrome = frameSpec(),
        Glint = { Texture = "AeroGlassSweep", Color = "Sheen", Alpha = 0.2, Time = { 0.76, 1.36 }, Angle = 50,
          Soft = 0.076 },
        Sparkles = { Texture = "AeroGlassSparkle", Color = "Sheen", Count = 4, Size = 22, Life = { 0.24, 0.3 } },
      },
      Close = {
        Hide = 0.27, Vanish = { 0.12, 0.27 }, Margin = 160,
        Sheet = { Texture = "AeroGlassBody", Color = "White", Tile = 256, Cell = 100, In = { 0, 0.12 } },
        Chrome = frameSpec(),
        Tilt = { Time = { 0.27, 0.6 }, Angle = 38 },
        Stack = { Texture = "AeroGlassGhost", Color = "White", Alpha = 0.75, Count = 3, Time = { 0.3, 0.6 } },
        Flip = { Time = { 0.6, 1.0 } },
        Fade = { Time = { 0.92, 1.2 } },
      },
    },
  },
}

local THEME = PROVISIONAL
local file = loadfile(THEMES .. "themes/next/AeroGlass.lua")
if file ~= nil then
  local found
  pcall(file, "BetterBags-Themes", { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\",
    RegisterNextTheme = function(t) found = t end })
  if found and found.Panel and found.Panel.Glaze then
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
    -- DUMP_SOFT: the glint's Soft for another sweep.png's profile (a storyboard of art not made yet).
    local soft = tonumber(os.getenv("DUMP_SOFT") or "")
    if soft and THEME.Panel.Glaze.Open.Glint then THEME.Panel.Glaze.Open.Glint.Soft = soft end
    UseNextTheme({ Palette = THEME.Palette, Textures = THEME.Textures, Panel = THEME.Panel })
    -- DUMP_HEIGHT: the screen's height for the full bag against its edge (UIParent, 16:9).
    local tall = tonumber(os.getenv("DUMP_HEIGHT") or "")
    if tall then UIParent:SetSize(tall * 16 / 9, tall) end
    local f = assert(io.open(OUT, "w"))
    local most = { Open = 0, Close = 0 }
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
