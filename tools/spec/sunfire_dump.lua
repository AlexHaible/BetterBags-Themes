-- sunfire_dump.lua -- not a test: dumps every quad ns.Sunfire (themes/next/Sunfire.lua) draws for the Races - Blood Elf
-- theme's own Panel.Sunfire at chosen times, over a full and a small body, to the file DUMP_OUT, for a storyboard. Each frame is a line
-- "F <case> <phase> <t> <panel alpha>", then a line per shown texture: "Q <layer> <sublevel> <blend> <file> <r g b a>
-- <corners UL LL UR LR, x y each, layer units, y up> <its 8 texture coordinates>". Paint each quad's art over a mockup of
-- the bag by the affine map through three corners, cut to the quad, tinted, added or blended
-- (.claude/rules/next-themes-dwarf.md and next-themes-bloodelf.md, Coverage). Run as the specs are (tools/spec/README.md), with DUMP_OUT set:
--   DUMP_OUT=/path/quads.txt busted <this addon's folder>/tools/spec/sunfire_dump.lua
local THEMES = os.getenv("BETTERBAGS_THEMES")
if THEMES:sub(-1) ~= "/" then THEMES = THEMES .. "/" end
local OUT = os.getenv("DUMP_OUT")

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\" }
local theme
ns.RegisterNextTheme = function(t) theme = t end
assert(loadfile(THEMES .. "themes/next/BloodElf.lua"))("BetterBags-Themes", ns)
assert(loadfile(THEMES .. "themes/next/Sunfire.lua"))("BetterBags-Themes", ns)
local engine = ns.Sunfire

describe("dump", function()
  it("dumps", function()
    UseNextTheme({ Palette = theme.Palette, Textures = theme.Textures, Panel = { Sunfire = theme.Panel.Sunfire } })
    local f = assert(io.open(OUT, "w"))
    local cases = {
      { "full", 360, 900, 900, 460, { Open = { 0.05, 0.12, 0.2, 0.28, 0.34, 0.4, 0.46, 0.52, 0.58, 0.66, 0.76, 0.9 },
        Close = { 0.12, 0.22, 0.34, 0.42, 0.5, 0.58, 0.66, 0.74, 0.82, 0.9, 1.0, 1.15, 1.3, 1.5, 1.7, 1.85 } } },
      { "small", 140, 590, 500, 420, { Open = { 0.1, 0.3, 0.42, 0.52, 0.62, 0.78 },
        Close = { 0.2, 0.35, 0.5, 0.65, 0.8, 1.0, 1.3, 1.7 } } },
    }
    for _, case in ipairs(cases) do
      local name, l, t, h, w, times = case[1], case[2], case[3], case[4], case[5], case[6]
      for _, phase in ipairs({ "Open", "Close" }) do
        engine.Random = (function()
          local seed = 7
          return function() seed = (seed * 16807) % 2147483647; return seed / 2147483647 end
        end)()
        engine:Init()
        local run = engine:Begin({ side = "RIGHT", BodyRect = function() return l, t, h, w, 1 end }, phase)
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
              local layer, sub = tex:GetDrawLayer()
              f:write(string.format("Q %s %d %s %s %.4f %.4f %.4f %.4f %s %s\n", layer, sub or 0,
                tostring(tex:GetBlendMode()), tostring(tex:GetTexture()), r, g, b, a, table.concat(c, " "),
                string.format("%.5f %.5f %.5f %.5f %.5f %.5f %.5f %.5f", uv[1], uv[2], uv[3], uv[4], uv[5], uv[6], uv[7], uv[8])))
            end
          end
        end
        run:Release()
      end
    end
    f:close()
  end)
end)
