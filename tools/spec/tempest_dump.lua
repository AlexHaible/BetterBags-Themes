-- tempest_dump.lua -- not a test: dumps every quad ns.Tempest (themes/next/Tempest.lua) draws for the Windshaper
-- Skyborne theme's Panel.Tempest at chosen times, over a full body (458 x 1000), a small one (151.2 x 210 at 0.7) and a
-- full one against the screen's edge (458 x the screen's height), to the file DUMP_OUT, for a storyboard. Each frame is
-- a line "F <case> <phase> <t> <panel alpha>", then a line per shown texture: "Q <layer> <sublevel> <blend> <file>
-- <r g b a> <corners UL LL UR LR, x y each, layer units, y up> <its 8 texture coordinates>" (and " G ..." for a
-- gradient). Run as the specs are (tools/spec/README.md), with DUMP_OUT set (and DUMP_STEP, seconds between frames, to
-- dump every frame of a stretch; DUMP_FROM and DUMP_TO bound it; DUMP_SIDE LEFT for a panel on the left; DUMP_LEFT and
-- DUMP_TOP to place the small bag elsewhere; DUMP_HEIGHT for a taller screen; DUMP_PROFILE to print each plan step's
-- time instead):
--   DUMP_OUT=/path/quads.txt busted <this addon's folder>/tools/spec/tempest_dump.lua
-- It reads Panel.Tempest, Palette and Textures from themes/next/WindshaperSkyborne.lua once that has them; until then
-- from design.md's provisional numbers below (the same as tempest_spec.lua's SHIPPED).
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then THEMES = THEMES .. "/" end
local OUT = os.getenv("DUMP_OUT")
local STEP = tonumber(os.getenv("DUMP_STEP") or "")

ResetModuleStub("NextStyle", "next/style.lua")
LoadBetterBagsModule("next/style.lua")
local ns = { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\" }
assert(loadfile(THEMES .. "themes/next/Tempest.lua"))("BetterBags-Themes", ns)
local engine = ns.Tempest

-- SHIPPED: design.md's provisional numbers (themes/next/WindshaperSkyborne.lua is loaded in their place once it gives a
-- Panel.Tempest, as zephyr_spec.lua loads HighOrderSkyborne.lua).
local ART = "ART\\"
local W = "WindshaperSkyborne"
local function stud(file, point, w, h, x, y, mirror)
  return { Texture = file, Color = "White", Point = point, Width = w, Height = h, X = x, Y = y, Mirror = mirror }
end
-- The rest pieces the frame's slices do not hold ($S/windshaper/crest_place.txt): the corner sigils (sigil.png drawn 28
-- across on the medallions, never flipped), the feathers caught on the bands, the windstone mount and its glint (at its
-- pulse's middle).
local function studs()
  local S = W .. "Sigil"
  local function common(mount)
    local list = { stud(S, "TOPINNER", 28, 28, -18, -18, false), stud(S, "BOTTOMINNER", 28, 28, -18, 18, false),
      stud(W .. "CaughtH", "TOPINNER", 40, 20, 40, -18), stud(W .. "CaughtV", "BOTTOMINNER", 20, 40, -18, -96),
      stud(W .. "Mount", "BOTTOMINNER", 64, 16, mount, 16) }
    local glint = stud(W .. "Windstone", "BOTTOMINNER", 24, 24, mount + 11, 20)
    glint.Color, glint.BlendMode, glint.Alpha = "Windstone", "ADD", 0.325
    table.insert(list, glint)
    return list
  end
  local full, small = common(197), common(32)
  table.insert(small, stud(S, "TOPOUTER", 28, 28, -18, -18, false))
  table.insert(small, stud(S, "BOTTOMOUTER", 28, 28, -18, 18, false))
  return { Full = full, Small = small }
end
-- The current: silver wind curls over the bands, repeating every 128 along them (the rest ornaments' tiled spans).
local function span(file, point, finish)
  local across = point == "TOP" or point == "BOTTOM"
  return { Texture = W .. file, Color = "White", Point = point, Width = (not across) and 16 or nil,
    Height = across and 16 or nil, X = (not across) and -16 or nil,
    Y = point == "TOP" and -16 or (point == "BOTTOM" and 16 or nil), Start = 8, End = finish, Tile = 128 }
end
local function spans()
  return { Full = { span("CurrentU", "INNER", 8), span("CurrentR", "TOP", -16), span("CurrentL", "BOTTOM", -16) },
    Small = { span("CurrentU", "INNER", 8), span("CurrentR", "TOP", 8), span("CurrentL", "BOTTOM", 8),
      span("CurrentD", "OUTER", 8) } }
end
local function frame()
  -- window.png's bands, each 16 out of the body and 8 in (design.md "Engine art"); a full bag's outer side is the
  -- screen's edge: no band.
  local function band() return { Out = 16, Width = 24 } end
  -- (its bands' middles drawn from 0.4 to 0.6 of their slice, as the rest ornaments crop them)
  return { Texture = W .. "Window", Color = "White", Slice = { 24, 24, 24, 24 }, Canvas = 256, Along = { 0.4, 0.6 },
    Full = { Inner = band(), Outer = { Out = 16, Width = 0 }, Top = band(), Bottom = band() },
    Small = { Inner = band(), Outer = band(), Top = band(), Bottom = band() }, Studs = studs(), Spans = spans() }
end
local function crest()
  -- (the family's crest place, $S/windshaper/crest_place.txt: its windstone 3 left of its middle and 48 above its base;
  -- the rest glow 48 across and glint 24 on it, at their pulses' middles)
  return { Texture = W .. "Crest", Color = "White", Size = 96, Small = { X = 64, Y = 6 }, Full = { X = 229, Y = -100 },
    Halo = W .. "Glow", Glow = { Size = 0.5, Rise = 0.5, Alpha = 0.45, Color = "Windstone" }, Light = "Windstone",
    Crystal = { X = 45 / 96, Y = 0.5 } }
end
local SKY = {
  Palette = { Storm = { 0.055, 0.085, 0.13, 1 }, Cerulean = { 0.22, 0.5, 0.7, 1 }, Silver = { 0.59, 0.63, 0.68, 1 },
    SilverPale = { 0.96, 0.98, 1.0, 1 }, Cloud = { 0.91, 0.93, 0.96, 1 }, CloudDark = { 0.45, 0.5, 0.58, 1 },
    Windstone = { 0.69, 0.93, 1.0, 1 }, Lightning = { 0.86, 0.95, 1.0, 1 }, White = { 1, 1, 1, 1 } },
  Textures = {},
  Panel = {
    Fill = { Texture = W .. "Body", HorizTile = true, VertTile = true },
    Tempest = {
      Open = {
        Reveal = { 0.72, 0.88 }, Away = { 0.88, 1.06 }, Margin = 140,
        Gust = { Texture = W .. "Gust", Color = "Windstone", Alpha = 1, Count = 3, Width = 40, Length = 0.4,
          Turns = 1.2, Time = { 0, 0.45 } },
        Pieces = { Texture = W .. "Body", Color = "White", Tile = 256, Columns = 3, Radius = 0.8, Turns = 0.6,
          Spin = 200, Flip = 60, Stagger = 0.16, Time = { 0.04, 0.6 } },
        Feathers = { Texture = W .. "Feather", Color = "White", Count = 4, Size = 34, Turns = 0.9,
          Life = { 0.38, 0.5 }, Time = { 0.02, 0.6 } },
        Wisps = { Texture = W .. "Wisp", Color = "Cloud", Alpha = 0.85, Count = 4, Size = 120, Turns = 0.7,
          Life = { 0.4, 0.55 }, Time = { 0, 0.62 } },
        Chrome = (function()
          local f = frame()
          f.Glow, f.Light, f.Width, f.Length, f.Time = W .. "Gust", "Windstone", 16, 180, { 0.2, 0.66 }
          return f
        end)(),
        Flares = { Texture = W .. "Flash", Glint = W .. "Windstone", Color = "Windstone", Size = 44,
          Center = { X = 12, Y = 12 }, Life = 0.3 },
        Crest = (function()
          local c = crest()
          c.Spark = W .. "Windstone"
          c.Reach, c.Rise, c.Sweep, c.Tilt, c.Time = 140, 70, 110, 30, { 0.38, 0.58 }
          return c
        end)(),
      },
      Close = {
        Hide = 0.27, Vanish = { 0.12, 0.27 }, Margin = 320,
        Sheet = { Texture = W .. "Body", Color = "White", Tile = 256, Columns = 4, In = { 0, 0.12 } },
        Chrome = frame(),
        Crest = (function()
          local c = crest()
          c.Spark, c.Shine = W .. "Windstone", { Size = 0.25, Rise = 0.5, Alpha = 0.375 }
          return c
        end)(),
        Storm = { Texture = W .. "Cloud", Color = "Cloud", Dark = "CloudDark", Alpha = 0.92, Count = 6, Size = 340,
          Drift = 50, Time = { 0.27, 1.5 } },
        Bolts = { Texture = W .. "Bolt", Flash = W .. "Flash", Color = "Lightning", Count = 3, Width = 44,
          Length = 420, Life = { 0.26, 0.32 }, Time = { 0.36, 1.3 } },
        Funnel = { Texture = W .. "Swirl", Ring = W .. "Ring", Color = "Windstone", Alpha = 0.7, Count = 10,
          Height = 72, Bottom = 0.22, Top = 0.9, Sway = 16, Spin = 1.6, Time = { 0.27, 1.42 } },
        Tear = { Stagger = 0.3, Orbit = 3.5, Spin = 280, Tumble = 380, Rise = 160, Fling = 3000, Kick = 400,
          Time = { 0.3, 1.45 } },
        Rain = { Texture = W .. "Rain", Color = "Cloud", Alpha = 0.7, Count = 20, Width = 7, Length = 90, Fall = 1100,
          Slant = 18, Life = { 0.28, 0.42 }, Time = { 0.3, 1.45 } },
        Feathers = { Texture = W .. "Feather", Color = "White", Count = 4, Size = 30, Orbit = 1.1, Rise = 140,
          Life = { 0.5, 0.8 }, Time = { 0.3, 1.5 } },
        Debris = { Texture = W .. "Wisp", Mote = W .. "Mote", Color = "Cloud", Light = "Windstone", Count = 8,
          Size = 60, Orbit = 0.9, Rise = 160, Life = { 0.45, 0.75 }, Time = { 0.3, 1.5 } },
      },
    },
  },
}
for name, file in pairs({ Window = "window", Body = "body", Sigil = "sigil", Cloud = "cloud", Wisp = "wisp",
  Gust = "gust", Swirl = "swirl", Feather = "feather", Bolt = "bolt", Flash = "flash", Rain = "rain", Ring = "ring",
  Crest = "crest", Windstone = "windstone", Glow = "glow", Mote = "mote", CurrentU = "current_u", CurrentD = "current_d",
  CurrentR = "current_r", CurrentL = "current_l", CaughtH = "caught_h", CaughtV = "caught_v", Mount = "mount" }) do
  SKY.Textures[W .. name] = ART .. file .. ".png"
end
do
  local file = loadfile(THEMES .. "themes/next/WindshaperSkyborne.lua")
  if file ~= nil then
    local found
    pcall(file, "BetterBags-Themes", { NEXT_TEXTURES = ART, FONTS = "FONTS\\",
      RegisterNextTheme = function(t) found = t end })
    if found and found.Panel and found.Panel.Tempest then
      SKY = found
      print("tempest_dump: SHIPPED from themes/next/WindshaperSkyborne.lua")
    end
  end
end
SKY.Palette.White = SKY.Palette.White or { 1, 1, 1, 1 }

local function list(from, to, step)
  local out = {}
  for at = from, to + 1e-9, step do table.insert(out, at) end
  return out
end

describe("dump", function()
  it("dumps", function()
    UseNextTheme({ Palette = SKY.Palette, Textures = SKY.Textures, Panel = SKY.Panel })
    local tall = tonumber(os.getenv("DUMP_HEIGHT") or "")
    if tall then UIParent:SetSize(tall * 16 / 9, tall) end
    if os.getenv("DUMP_PROFILE") then
      -- (each plan step's time, Begin on 458 x 1000, 20 runs)
      local probe = engine:Begin({ side = "RIGHT", BodyRect = function() return 360, 1040, 1000, 458, 1 end }, "Open")
      local proto = getmetatable(probe).__index
      probe:Release()
      local spent = {}
      for name, fn in pairs(proto) do
        if type(fn) == "function" and (name:find("^plan") or name == "tearFits" or name == "outAt" or name == "sweep") then
          proto[name] = function(...)
            local c = os.clock()
            local a, b = fn(...)
            spent[name] = (spent[name] or 0) + os.clock() - c
            return a, b
          end
        end
      end
      for _, phase in ipairs({ "Open", "Close" }) do
        for _ = 1, 20 do
          engine:Begin({ side = "RIGHT", BodyRect = function() return 360, 1040, 1000, 458, 1 end }, phase):Release()
        end
      end
      for name, s in pairs(spent) do print(string.format("%-16s %.2f ms", name, s / 20 * 1000)) end
      local run = engine:Begin({ side = "RIGHT", BodyRect = function() return 360, 1040, 1000, 458, 1 end }, "Close")
      engine.why = {}
      engine:Begin({ side = "RIGHT", BodyRect = function() return 360, 1040, 1000, 458, 1 end }, "Close"):Release()
      for k, v in pairs(engine.why) do print("why " .. k .. " " .. v .. " ms") end
      engine.why = nil
      local hist = {}
      for _, p in ipairs(run.pieces) do
        local k = p.still and "still" or tostring(p.passes)
        print(string.format("piece %s tear %.2f fling %.2f stop %.2f toward %s Ax %.0f om %.2f lift %.0f R %.0f/%.0f vx %.0f",
          p.kind, p.tear, p.fling, p.stop, tostring(p.toward), p.Ax or 0, p.omega or 0, p.lift or 0, p.Rl or 0, p.Rr or 0, p.vx or 0))
        hist[k] = (hist[k] or 0) + 1
      end
      for k, v in pairs(hist) do print("passes " .. k .. ": " .. v .. " ms") end
      run:Release()
      return
    end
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
