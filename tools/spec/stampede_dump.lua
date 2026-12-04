-- stampede_dump.lua -- not a test: dumps every quad ns.Stampede (themes/next/Stampede.lua) draws for the Races - Tauren
-- theme's Panel.Stampede at chosen times, over a full body (458 x 1000) and a small one (151.2 x 210 at 0.7), to the file
-- DUMP_OUT, for a storyboard. Each frame is a line "F <case> <phase> <t> <panel alpha>", then a line per shown texture:
-- "Q <layer> <sublevel> <blend> <file> <r g b a> <corners UL LL UR LR, x y each, layer units, y up> <its 8 texture
-- coordinates>". Paint each quad's art over a mockup of the bag by the affine map through three corners, cut to the quad,
-- tinted, added or blended. Run as the specs are (tools/spec/README.md), with DUMP_OUT set:
--   DUMP_OUT=/path/quads.txt busted <this addon's folder>/tools/spec/stampede_dump.lua
local THEMES = os.getenv("BETTERBAGS_THEMES")
if THEMES:sub(-1) ~= "/" then THEMES = THEMES .. "/" end
local OUT = os.getenv("DUMP_OUT")

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\" }
assert(loadfile(THEMES .. "themes/next/Stampede.lua"))("BetterBags-Themes", ns)
local engine = ns.Stampede

-- The shipped numbers: the Races - Tauren theme's own (themes/next/Tauren.lua).
local TAUREN
assert(loadfile(THEMES .. "themes/next/Tauren.lua"))("BetterBags-Themes",
  { NEXT_TEXTURES = ns.NEXT_TEXTURES, FONTS = ns.FONTS, RegisterNextTheme = function(t) TAUREN = t end })

describe("dump", function()
  it("dumps", function()
    UseNextTheme({ Palette = TAUREN.Palette, Textures = TAUREN.Textures, Panel = TAUREN.Panel })
    local f = assert(io.open(OUT, "w"))
    local cases = {
      { "full", 360, 1040, 1000, 458, 1, { Open = { 0.05, 0.12, 0.2, 0.28, 0.33, 0.38, 0.44, 0.5, 0.58, 0.66, 0.76, 0.9 },
        Close = { 0.05, 0.12, 0.16, 0.2, 0.28, 0.36, 0.44, 0.52, 0.6, 0.7, 0.8, 0.9, 1.0, 1.1, 1.25 } } },
      { "small", 140, 590, 210, 151.2, 0.7, { Open = { 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.9 },
        Close = { 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.9, 1.1 } } },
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
        for _, at in ipairs(times[phase]) do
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
              -- A gradient (the mock keeps it as _gradient: HORIZONTAL, its first color on UL and LL): " G <a left>
              -- <a right>" after the line, its color the first's.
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
  end)
end)
