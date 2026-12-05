local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no grave then, and HeraldHooks, finding no engine, leaves every panel
-- alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Grave opens a Next panel as it rises out of a grave in green plague mist, and closes it as it rots away into a pile
-- of bones and dust that sinks into the ground (Panel.Grave; the Races - Undead theme). The sibling of Herald.lua ...
-- Wardrum.lua: the same contract, driven by HeraldHooks, the same means (pooled 1 x 1 quads on its own layer, DIALOG
-- level 43, over every panel, their corners moved with SetVertexOffset, the calls Wardrum makes: style:TexturePath,
-- style:RGBA, SetTexture, SetBlendMode, SetVertexColor, SetVertexOffset, SetTexCoord, SetDrawLayer).
--
-- Everything that rises out of or sinks into the ground is cut at its line: the part of it below is not drawn, the quad
-- and its art cropped together (never squeezed). The slab, the mist and the wisps may reach each phase's Margin past
-- the body (the slab's tilt and wobble; the mist and wisps faded as they near it); small parts that travel (soil, dust)
-- are held inside the body itself (`held`); bones and crumbling cells never leave it (the cells may drift out to Margin
-- sideways).
--
-- Opening (Unfold):
--   The ground (Ground): the grave's mouth, a band of the art Height tall along the bottom of the body (at most half
--     its height), inside it, its art along it (Tile a repeat, Height * 8 unset), in over In, faded over Away. Its top is
--     the ground line.
--   The slab (Rise, Body): the body's own art (where it lies, Tile) as one quad, rising over Rise.Time from wholly below
--     the ground line to rest, cut at the line. Its progress is smoothstep(g(u)), u through Time, g(u) = u + LURCH *
--     sin(2 pi Lurch u) / (2 pi Lurch): its speed dips Lurch times, a corpse lurching up, never sinking back. It is
--     tilted (Tilt degrees, counterclockwise) about the point on the ground line under its middle: it comes out level,
--     leans to Tilt over the first sliver of the rise (tiltAt), then rights itself, Tilt * (1 - progress), and wobbles
--     Wobble across, (1 - u)^2 dying, WOBBLE_SWINGS swings over the rise. The tilt is cut at Begin so its bottom corners
--     stay under the line and its top under the body's top (at most atan(0.8 * (height - ground) / width)) and so it
--     is never wider than the body grown by Margin (fitTilt); what reaches past Margin sideways (the wobble) is moved
--     back, frame by frame. Faded over Away.
--   The soil (Soil): Count clods born over the rise's first third on the ground line across the middle 0.7 of the
--     slab's width, thrown
--     up and out (10 to 55 degrees from upright, away from the middle) at Speed, falling under Gravity, turning Spin
--     degrees a second either way, living 0.7 to 1 of Life, in over a tenth of it, out over its second half; held in.
--   The mist (Mist): Count puffs born over the rise along the ground line, each living between Life, growing to Growth
--     of its Size (outQuad), rising Rise and drifting Drift away from the middle, sin-faded; kept in the body grown by
--     Margin by its size and place (no larger than it, never faded against it). It lingers after the panel shows (Linger) until ClearTime.
--   The wisps (Wisps): Count wisps (Size wide, twice as tall) born over the rise on the slab's top edge, their middle
--     on it, riding it up, rising Rise more (outQuad) but no higher than shows them whole under the top of the body
--     grown by Margin, and swaying Sway across (1.5 swings a life, growing in over its first quarter), sin-faded, held
--     in the body grown by Margin.
--   The panel shows under all of it over Reveal (smoothstep), after the rise.
--
-- Closing (Raise; the panel fades over Vanish and hides at Hide):
--   The rot (Rot): over In the body's own art as cells where they lie: Cell units across (scaled: about the same on
--     a full bag and a small one), else Cols x Rows; never more than MAX_CELLS (larger cells, near square, when the
--     grid would hold more). Each cell's time comes from where it is (0.6 of how far down, 0.4 of how far from the sides
--     in, NOISE of seeded noise, so neighbours go apart; spread over Spread): over the first half of its CELL_SHARE of
--     Spread it darkens to Tint (a palette colour; none unset) and sags Sag * its height share above the bottom (scaled,
--     0.7 to 1.3 of it, at most 0.45 of a cell: the top slumps most, the bottom row not at all, none across the cell
--     below), moved whole, its art cut where it lies.
--   The stains (Rot.Stain): Count blotches at seeded spots over the body, each with the cell under it: from that cell's
--     time it grows from nothing to its Size (as the cell darkens) and darkens to STAIN_DARK of its colour by the time
--     the cell falls, carried down by the cell's sag, cut to the body (its art cut with it), faded out over the last
--     STAIN_OUT of the cell's span (at least MIN_SPAN) before the cell falls. Over the cells, under the bones.
--   The crumble (Crumble): each cell falls at its own time, FALL_AT to all of its span (seeded), while still whole: it
--     is eaten as it falls (its corners toward its middle, each its own share, RAGGED either way, down to about EATEN,
--     from just before its fall over EAT_FALL of Life), falling under Gravity, drifting sideways at its own speed (Fall,
--     0.5 to 1.5 of it, either way), turning Spin degrees a second either way, shrinking to CRUMBLE_END and fading over
--     Life; held in the body grown by Margin sideways and above, resting on the ground. Without Crumble a cell is eaten
--     over the second half of its span (where it lies), fading as it is.
--   The bones (Bones): Count bones (one of Frames side by side in the art, each square, Size across, at most half the
--     body) born as a seeded cell crumbles (the first of BONE_TRIES whose fall lands it no faster than BONE_SPEED, else
--     the gentlest cell of all), where it was (held in the body), each falling under Gravity to its own spot
--     in a heap on the ground (seeded, toward the middle: its height a hump over the width, from its share of the
--     bones' area), turning Spin degrees a second until it lands flat, bouncing up Bounce of its speed once, and lying
--     still. A bone that would not land by the sink falls faster (LAND_SHARE of the time left). In over BONE_IN.
--   The dust (Dust): Count puffs, every other one where a bone lands (on the heap), the rest from crumbling cells;
--     rising Rise from where it was born and drifting Drift away from the middle (outQuad), growing from half its size,
--     sin-faded, kept in the body by its place (never faded against it).
--   The sink (Sink): over Time the pile of bones and what dust is left moves down by the pile's height and the
--     ground's (smoothstep), cut at the ground line, which rises from the bottom of the body to Ground.Height over
--     EARTH_IN of Time as the band of earth (Sink.Ground, its art from its top) closes over the pile; the band fades over
--     the last EARTH_OUT of Time, the pile gone under it (each at least MIN_SPAN).
--   The mist (Mist): as the open's, born over the sink along the ground line under the pile.
--
-- Defaults where the data gives none: Soil Speed { 120, 260 }, Gravity 900, Spin 360; Mist Growth 1.5; Crumble Fall 0,
-- Gravity 900, Spin 180, Life 0.5; Bones Frames 1, Gravity 1400, Bounce 0.25, Spin 240; Ground and Sink.Ground Tile
-- Height * 8. A run keeps the theme's spec, its art and its colors as it began; the close draws at the panel's strength
-- as it began. A panel on the left of the screen draws everything mirrored about the middle of its body, the art of what
-- tiles the body kept the right way round.
-- The body's art tiles from where the panel's own fill starts (its top left, panel:FillRect(): past a docked body's
-- screen edge), else the body's, as the fill tiles it, so the pieces hand over to the panel with no jump on the bank.
local grave = {}
ns.Grave = grave
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, grave)

grave.Random = math.random
grave.BUDGET = 0.95
-- A window a part lights or moves over is at least this long (shorter, it went from nothing to full in one frame).
grave.MIN_SPAN = 0.03
-- Against a side it may not leave by, a small part fades over at least this many units as its leading edge nears it.
grave.FADE = 12
-- How deep the slab's speed dips on each lurch (below 1, so it never sinks back), and how often it wobbles.
grave.LURCH = 0.9
grave.WOBBLE_SWINGS = 3
-- The slab leans in over TILT_IN of the least share of its rise that keeps its top edge clear of the line, and tilts
-- no more than leaves that share at most half the rise (TILT_ROOM = 0.5 / TILT_IN).
grave.TILT_IN = 1.25
grave.TILT_ROOM = 0.4
-- The share of Spread each cell takes to darken and be eaten; so Spread is at least SPREAD_MIN (each half MIN_SPAN).
grave.CELL_SHARE = 0.4
grave.SPREAD_MIN = 0.15
-- How much seeded noise a cell's time takes (against 0.6 for how far down and 0.4 for how far in): neighbours apart.
grave.NOISE = 0.5
-- At most this many rot cells: a grid that would hold more takes larger cells.
grave.MAX_CELLS = 160
-- A crumbling cell falls from FALL_AT to all of its span (seeded), and is eaten from a tenth of its span before it
-- falls over EAT_FALL of its Life.
grave.FALL_AT = 0.6
grave.EAT_FALL = 0.5
-- A stain darkens to this share of its colour by its cell's fall, and fades over STAIN_OUT of the cell's span before it.
grave.STAIN_DARK = 0.6
grave.STAIN_OUT = 0.25
-- What is left of a cell eaten through (its corners each RAGGED either way of it), and of a crumbling piece at its end.
grave.EATEN = 0.6
grave.RAGGED = 0.25
grave.CRUMBLE_END = 0.3
-- The sink starts at least LAND after the spread's end, and every bone lies still by LAND_SHARE of its time to it.
grave.LAND = 0.1
grave.LAND_SHARE = 0.9
grave.BONE_IN = 0.06
-- A bone comes from a cell whose fall lands it no faster than BONE_SPEED units a second (scaled), of BONE_TRIES seeded.
grave.BONE_SPEED = 3600
grave.BONE_TRIES = 8
-- The earth closes over the pile over this share of the sink, and fades over its last share.
grave.EARTH_IN = 0.25
grave.EARTH_OUT = 0.2
-- The share of the ground art's height above its soil's visible top (textures/next/Undead/ground.png: rows 0 to 4 of
-- 32 clear, half seen at about row 7): what rises or sinks is cut that far under the band's top, so no see-through
-- strip shows between it and the soil (the review).
grave.GROUND_CLEAR = 0.2

grave.KEYS = { Open = true, Close = true }
grave.OPEN_KEYS = { Reveal = true, Away = true, Margin = true, Ground = true, Rise = true, Body = true, Soil = true,
  Mist = true, Wisps = true }
grave.GROUND_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Height = true, In = true,
  Tile = true }
grave.RISE_KEYS = { Time = true, Lurch = true, Tilt = true, Wobble = true }
grave.BODY_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true }
grave.SOIL_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Life = true, Speed = true, Gravity = true, Spin = true }
grave.MIST_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Life = true, Rise = true, Drift = true, Growth = true }
grave.WISPS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Life = true, Rise = true, Sway = true }
grave.CLOSE_KEYS = { Hide = true, Vanish = true, Margin = true, Rot = true, Crumble = true, Bones = true, Dust = true,
  Sink = true, Mist = true }
grave.ROT_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, In = true, Cols = true,
  Rows = true, Cell = true, Spread = true, Tint = true, Sag = true, Stain = true }
grave.STAIN_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Size = true }
grave.CRUMBLE_KEYS = { Fall = true, Gravity = true, Spin = true, Life = true }
grave.BONES_KEYS = { Texture = true, Frames = true, Colors = true, Alpha = true, BlendMode = true, Count = true,
  Size = true, Gravity = true, Bounce = true, Spin = true }
grave.DUST_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Life = true, Rise = true, Drift = true }
grave.SINK_KEYS = { Time = true, Ground = true }
grave.EARTH_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Height = true, Tile = true }

local SOIL = { Speed = { 120, 260 }, Gravity = 900, Spin = 360 }
local CRUMBLE = { Fall = 0, Gravity = 900, Spin = 180, Life = 0.5 }
local BONES = { Frames = 1, Gravity = 1400, Bounce = 0.25, Spin = 240 }

local N, SIZE, WINDOW, NAMES = "number", "size", "window", "names"
local MIST_KINDS = { Colors = NAMES, Alpha = N, Count = "count", Size = SIZE, Life = SIZE, Rise = "number?",
  Drift = "number?", Growth = "positive?" }
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Ground = "Open.Ground", Rise = "Open.Rise", Body = "Open.Body",
    Soil = "Open.Soil", Mist = "Open.Mist", Wisps = "Open.Wisps" }, kinds = { Reveal = WINDOW, Away = WINDOW,
    Margin = "nonnegative?" } },
  ["Open.Ground"] = { keys = "GROUND_KEYS", kinds = { Alpha = N, Height = "positive", In = WINDOW,
    Tile = "positive?" } },
  ["Open.Rise"] = { keys = "RISE_KEYS", kinds = { Time = WINDOW, Lurch = "count?", Tilt = "tilt?",
    Wobble = "nonnegative?" } },
  ["Open.Body"] = { keys = "BODY_KEYS", kinds = { Alpha = N, Tile = "positive?" } },
  ["Open.Soil"] = { keys = "SOIL_KEYS", kinds = { Colors = NAMES, Alpha = N, Count = "count", Size = SIZE,
    Life = "positive", Speed = "range?", Gravity = "number?", Spin = "number?" } },
  ["Open.Mist"] = { keys = "MIST_KEYS", kinds = MIST_KINDS },
  ["Open.Wisps"] = { keys = "WISPS_KEYS", kinds = { Alpha = N, Count = "count", Size = SIZE, Life = "positive",
    Rise = "number?", Sway = "nonnegative?" } },
  Close = { keys = "CLOSE_KEYS", parts = { Rot = "Close.Rot", Crumble = "Close.Crumble", Bones = "Close.Bones",
    Dust = "Close.Dust", Sink = "Close.Sink", Mist = "Close.Mist" }, kinds = { Hide = N, Vanish = WINDOW,
    Margin = "nonnegative?" } },
  ["Close.Rot"] = { keys = "ROT_KEYS", parts = { Stain = "Close.Rot.Stain" }, kinds = { Alpha = N,
    Tile = "positive?", In = WINDOW, Cols = "whole?", Rows = "whole?", Cell = "positive?", Spread = WINDOW,
    Tint = "name?", Sag = "nonnegative?" } },
  ["Close.Rot.Stain"] = { keys = "STAIN_KEYS", kinds = { Alpha = N, Count = "count", Size = SIZE } },
  ["Close.Crumble"] = { keys = "CRUMBLE_KEYS", kinds = { Fall = "nonnegative?", Gravity = "number?",
    Spin = "number?", Life = "positive?" } },
  ["Close.Bones"] = { keys = "BONES_KEYS", kinds = { Frames = "whole?", Colors = NAMES, Alpha = N, Count = "count",
    Size = SIZE, Gravity = "positive?", Bounce = "bounce?", Spin = "number?" } },
  ["Close.Dust"] = { keys = "DUST_KEYS", kinds = { Colors = NAMES, Alpha = N, Count = "count", Size = SIZE,
    Life = "positive", Rise = "number?", Drift = "number?" } },
  ["Close.Sink"] = { keys = "SINK_KEYS", parts = { Ground = "Close.Sink.Ground" }, kinds = { Time = WINDOW } },
  ["Close.Sink.Ground"] = { keys = "EARTH_KEYS", kinds = { Alpha = N, Height = "positive", Tile = "positive?" } },
  ["Close.Mist"] = { keys = "MIST_KEYS", kinds = MIST_KINDS },
}

local function add(list, path, needs)
  for _, need in ipairs(needs) do
    table.insert(list, { path .. "." .. need[1], need[2] })
  end
end

local NEEDS = { { "Open.Reveal", WINDOW }, { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW } }
add(NEEDS, "Open.Ground", { { "Texture", "texture" }, { "Height", "positive" }, { "In", WINDOW } })
add(NEEDS, "Open.Rise", { { "Time", WINDOW } })
add(NEEDS, "Open.Body", { { "Texture", "texture" } })
add(NEEDS, "Open.Soil", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE }, { "Life", "positive" } })
add(NEEDS, "Open.Mist", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE }, { "Life", SIZE } })
add(NEEDS, "Open.Wisps", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE }, { "Life", "positive" } })
add(NEEDS, "Close.Rot", { { "Texture", "texture" }, { "In", WINDOW }, { "Spread", WINDOW } })
add(NEEDS, "Close.Rot.Stain", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE } })
add(NEEDS, "Close.Bones", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE } })
add(NEEDS, "Close.Dust", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE }, { "Life", "positive" } })
add(NEEDS, "Close.Sink", { { "Time", WINDOW } })
add(NEEDS, "Close.Sink.Ground", { { "Texture", "texture" }, { "Height", "positive" } })
add(NEEDS, "Close.Mist", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE }, { "Life", SIZE } })

local MESSAGES = {
  [N] = "a number",
  [SIZE] = "two numbers more than nothing, the first no larger",
  [WINDOW] = "two numbers from 0, the first earlier",
  [NAMES] = "palette names",
  ["range?"] = "two numbers from 0, the first no larger",
  ["tilt?"] = "degrees from 0 to 45",
  ["bounce?"] = "a share from 0, below 1",
  count = "a whole number from 0",
  ["count?"] = "a whole number from 0",
  whole = "a whole number more than nothing",
  ["whole?"] = "a whole number more than nothing",
  positive = "more than nothing",
  ["positive?"] = "more than nothing",
  ["nonnegative?"] = "no less than nothing",
  ["number?"] = "a number",
  ["name?"] = "a palette name",
  texture = "a texture",
}

local EPS = 1e-6

-- Infinities and NaN pass as numbers but leave corners and texture coordinates NaN (Sunfire's second review).
local function finite(x)
  return type(x) ~= "number" or (x == x and x > -math.huge and x < math.huge)
end

local function whole(v)
  return type(v) == "number" and finite(v) and v >= 1 and v == math.floor(v)
end

local function count(v)
  return type(v) == "number" and finite(v) and v >= 0 and v == math.floor(v)
end

local function fits(kind, v)
  if not finite(v) or (type(v) == "table" and not (finite(v[1]) and finite(v[2]))) then
    return false
  end
  local two = type(v) == "table" and type(v[1]) == "number" and type(v[2]) == "number"
  if kind == N then
    return type(v) == "number"
  elseif kind == SIZE then
    return two and v[1] > 0 and v[1] <= v[2]
  elseif kind == WINDOW then
    return two and v[1] >= 0 and v[1] < v[2]
  elseif kind == "range?" then
    return v == nil or (two and v[1] >= 0 and v[1] <= v[2])
  elseif kind == "tilt?" then
    return v == nil or (type(v) == "number" and v >= 0 and v <= 45)
  elseif kind == "bounce?" then
    return v == nil or (type(v) == "number" and v >= 0 and v < 1)
  elseif kind == "count" then
    return count(v)
  elseif kind == "count?" then
    return v == nil or count(v)
  elseif kind == "whole?" then
    return v == nil or whole(v)
  elseif kind == "whole" then
    return whole(v)
  elseif kind == "positive" then
    return type(v) == "number" and v > 0
  elseif kind == "positive?" then
    return v == nil or (type(v) == "number" and v > 0)
  elseif kind == "nonnegative?" then
    return v == nil or (type(v) == "number" and v >= 0)
  elseif kind == "number?" then
    return v == nil or type(v) == "number"
  elseif kind == "name?" then
    return v == nil or type(v) == "string"
  elseif kind == "texture" then
    -- A Textures name or a file by path or ID: a part with none would draw nothing, silently.
    return type(v) == "string" or type(v) == "number"
  end
  if type(v) ~= "table" or #v == 0 then
    return false
  end
  for _, item in ipairs(v) do
    if type(item) ~= "string" then
      return false
    end
  end
  return true
end

local function span(w)
  return w[2] - w[1]
end

-- Check returns what a Panel.Grave gets wrong, each as "Panel.Grave.<path>: problem" (unknown keys, non-tables, kinds,
-- what a run needs, parts without what they belong to, the open's Reveal by BUDGET, the rise from 0 and done by Reveal's
-- start, the ground in by it, Away from Reveal's end, the wobble within Margin; the rot over the panel before it fades,
-- its spread long enough for each cell, the panel gone by Hide, the sink LAND after the spread, MIN_SPAN for the windows
-- and lives a part lights or moves over); empty for one with nothing wrong. Bad data is refused here rather than drawn
-- some way: the hooks turn themselves off for the session on any failure in a run. BetterBags' own Check walks Texture
-- and Color names, not the Colors lists or Tint: tools/spec/grave_spec.lua resolves every shipped theme's.
---@param spec table
---@return string[]
function grave:Check(spec)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Grave." .. path .. ": " .. text)
    named[path] = true
  end
  local function walk(node, path)
    local P = PARTS[path]
    local keys = self[P.keys]
    for k, v in pairs(node) do
      local here = path == "" and tostring(k) or path .. "." .. tostring(k)
      local kind = P.kinds and P.kinds[k]
      if not keys[k] then
        problem(here, "no such part")
      elseif P.parts and P.parts[k] then
        if type(v) == "table" then
          walk(v, P.parts[k])
        else
          problem(here, "a table")
        end
      elseif kind ~= nil and not fits(kind, v) then
        problem(here, MESSAGES[kind])
      end
    end
  end
  if type(spec) ~= "table" then
    return { "Panel.Grave: a table" }
  end
  walk(spec, "")
  local function at(path)
    local node = spec
    for name in path:gmatch("[^.]+") do
      if type(node) ~= "table" then
        return nil
      end
      node = node[name]
    end
    return node
  end
  for _, need in ipairs(NEEDS) do
    local path, kind = need[1], need[2]
    local parent = at(path:match("^(.*)%.[^.]+$"))
    if type(parent) == "table" and not named[path] and not fits(kind, parent[path:match("([^.]+)$")]) then
      problem(path, MESSAGES[kind])
    end
  end
  local function part(node, name)
    return type(node) == "table" and type(node[name]) == "table" and node[name] or nil
  end
  local function needs(node, name, base, path, why)
    if node and node[name] ~= nil and part(node, base) == nil then
      problem(path, "needs " .. base .. ": " .. why)
    end
  end
  local function ok(node, name, kind)
    return node ~= nil and fits(kind, node[name])
  end
  local function long(node, name, path, least)
    least = least or self.MIN_SPAN
    if ok(node, name, WINDOW) and span(node[name]) < least - EPS then
      problem(path, "at least " .. least .. " long")
    end
  end
  local function short(node, name, path)
    if ok(node, name, "positive") and node[name] < self.MIN_SPAN - EPS then
      problem(path, "at least " .. self.MIN_SPAN .. " long")
    end
  end
  local function shortest(node, name, path)
    if ok(node, name, SIZE) and node[name][1] < self.MIN_SPAN - EPS then
      problem(path, "at least " .. self.MIN_SPAN .. " long")
    end
  end

  local O = part(spec, "Open")
  if O and fits(WINDOW, O.Reveal) and O.Reveal[2] > self.BUDGET then
    problem("Open.Reveal", "ends by " .. self.BUDGET .. ", the second a bank waits for its panel")
  end
  local Gr, Rs, Bd = part(O, "Ground"), part(O, "Rise"), part(O, "Body")
  local So, Mi, Wi = part(O, "Soil"), part(O, "Mist"), part(O, "Wisps")
  if (Gr or Rs or Bd or So or Mi or Wi) and not named["Open.Away"] and not fits(WINDOW, O.Away) then
    problem("Open.Away", MESSAGES[WINDOW])
  end
  needs(O, "Body", "Rise", "Open.Body", "it raises the slab")
  needs(O, "Rise", "Body", "Open.Rise", "it raises the slab")
  for _, name in ipairs({ "Soil", "Mist", "Wisps" }) do
    needs(O, name, "Rise", "Open." .. name, "they come with the rise")
  end
  local revealed = O and fits(WINDOW, O.Reveal)
  local margin = O and fits("nonnegative?", O.Margin) and O.Margin or 0
  local rise = ok(Rs, "Time", WINDOW) and Rs.Time or nil
  long(Rs, "Time", "Open.Rise.Time")
  if rise and revealed and rise[2] > O.Reveal[1] + EPS then
    problem("Open.Rise.Time", "risen by Reveal's start")
  end
  long(Gr, "In", "Open.Ground.In")
  if rise and ok(Gr, "In", WINDOW) and Gr.In[1] > rise[1] + EPS then
    problem("Open.Ground.In", "from no later than the rise")
  end
  if revealed and fits(WINDOW, O.Away) and O.Away[1] < O.Reveal[2] - EPS then
    problem("Open.Away", "from no earlier than Reveal's end")
  end
  long(O, "Away", "Open.Away")
  if ok(Rs, "Wobble", "positive") and Rs.Wobble > margin + EPS then
    problem("Open.Rise.Wobble", "within Margin")
  end
  short(So, "Life", "Open.Soil.Life")
  shortest(Mi, "Life", "Open.Mist.Life")
  short(Wi, "Life", "Open.Wisps.Life")

  local C = part(spec, "Close")
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide + EPS then
    problem("Close.Vanish", "ends by Hide")
  end
  for _, name in ipairs({ "Crumble", "Bones", "Dust" }) do
    needs(C, name, "Rot", "Close." .. name, "it comes from the rot")
  end
  needs(C, "Bones", "Sink", "Close.Bones", "they sink into the ground")
  needs(C, "Sink", "Bones", "Close.Sink", "it sinks the pile")
  needs(C, "Mist", "Sink", "Close.Mist", "it rises where the pile sinks")
  local Rt, Cr, Du, Sk, Cm = part(C, "Rot"), part(C, "Crumble"), part(C, "Dust"), part(C, "Sink"), part(C, "Mist")
  local vanished = C and fits(WINDOW, C.Vanish)
  if Rt and Rt.Cell == nil and (Rt.Cols == nil or Rt.Rows == nil) then
    problem("Close.Rot.Cell", "Cell, or Cols and Rows")
  end
  long(Rt, "In", "Close.Rot.In")
  if ok(Rt, "In", WINDOW) and vanished and Rt.In[2] > C.Vanish[1] + EPS then
    problem("Close.Rot.In", "up by Vanish's start")
  end
  long(Rt, "Spread", "Close.Rot.Spread", self.SPREAD_MIN)
  if ok(Rt, "Spread", WINDOW) and ok(Rt, "In", WINDOW) and Rt.Spread[1] < Rt.In[1] - EPS then
    problem("Close.Rot.Spread", "from no earlier than In's start")
  end
  long(Sk, "Time", "Close.Sink.Time")
  if ok(Sk, "Time", WINDOW) and ok(Rt, "Spread", WINDOW) and Sk.Time[1] < Rt.Spread[2] + self.LAND - EPS then
    problem("Close.Sink.Time", "from " .. self.LAND .. " after Rot.Spread's end, the bones landed")
  end
  short(Cr, "Life", "Close.Crumble.Life")
  short(Du, "Life", "Close.Dust.Life")
  shortest(Cm, "Life", "Close.Mist.Life")
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4

---@class NextGraveRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesGraveRun')
end

function grave:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function grave:Spec()
  return style.Theme.Panel.Grave or nil
end

function grave:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function grave:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

function grave:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function grave:OpenTime()
  return self:OpenLock()
end

function grave:CloseTime()
  return self:Spec().Close.Hide
end

local function clearOf(S, phase)
  local O = S[phase]
  local clear = 0
  local function last(at)
    clear = math.max(clear, at)
  end
  if phase == "Open" then
    last(O.Reveal[2])
    if O.Ground or O.Rise or O.Body or O.Soil or O.Mist or O.Wisps then
      last(O.Away[2])
    end
    local Rs = O.Rise
    if Rs ~= nil then
      local T1, T2 = Rs.Time[1], Rs.Time[2]
      if O.Soil ~= nil then last(T1 + span(Rs.Time) / 3 + O.Soil.Life) end
      if O.Mist ~= nil then last(T2 + O.Mist.Life[2]) end
      if O.Wisps ~= nil then last(T2 + O.Wisps.Life) end
    end
    return clear
  end
  last(O.Hide)
  local Rt, Sk = O.Rot, O.Sink
  if Rt ~= nil then
    last(Rt.Spread[2] + (O.Crumble and (O.Crumble.Life or CRUMBLE.Life) or 0))
    if O.Dust ~= nil then
      -- Born as a cell crumbles (by Spread's end) or where a bone lands (by the sink's start).
      last(((O.Bones and Sk) and Sk.Time[1] or Rt.Spread[2]) + O.Dust.Life)
    end
  end
  if Sk ~= nil then
    last(Sk.Time[2])
    if O.Mist ~= nil then last(Sk.Time[2] + O.Mist.Life[2]) end
  end
  return clear
end

function grave:ClearTime(phase)
  return clearOf(self:Spec(), phase)
end

function grave:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(43)
    layer:EnableMouse(false)
    layer.driver = CreateFrame("Frame", nil, layer)
    self.layer = layer
  end
  return self.layer
end

local function clamp(x, a, b)
  return math.max(a, math.min(b, x))
end

local function between(range)
  return range[1] + (range[2] - range[1]) * grave.Random()
end

local function smoothstep(e0, e1, x)
  local t = clamp((x - e0) / (e1 - e0), 0, 1)
  return t * t * (3 - 2 * t)
end

local function lerp(a, b, f)
  return a + (b - a) * f
end

-- life returns how strongly a small part shows a share l through its life: in over the first tenth, out over its
-- second half.
local function life(l)
  return smoothstep(0, 0.1, l) * (1 - smoothstep(0.5, 1, l))
end

local function take(drawLayer, sublevel)
  local t = table.remove(grave.pool)
  if t == nil then
    local layer = grave:Layer()
    t = layer:CreateTexture(nil, "ARTWORK")
    t:SetPoint("BOTTOMLEFT", layer, "BOTTOMLEFT", 0, 0)
    t:SetSize(1, 1)
    t:SetSnapToPixelGrid(false)
    t:SetTexelSnappingBias(0)
  end
  t:SetDrawLayer(drawLayer, sublevel)
  t:Hide()
  return t
end

function runProto:take(sublevel)
  local t = take("ARTWORK", sublevel)
  table.insert(self.taken, t)
  return t
end

-- paint gives a texture its art (the part's Texture) and blend mode (the part's, else blend) and returns its color,
-- read now (colorName names one in place of the part's Color). Art that tiles repeats both ways; everything else clamps
-- (both set every time: a pooled texture keeps nothing).
local function paint(t, spec, blend, colorName, tiled)
  local wrap = tiled and "REPEAT" or "CLAMP"
  t:SetTexture(style:TexturePath(spec.Texture), wrap, wrap)
  t:SetBlendMode(spec.BlendMode or blend)
  return { style:RGBA(colorName or spec.Color or "White", spec.Alpha) }
end

local function tint(t, c, strength)
  t:SetVertexColor(c[1], c[2], c[3], c[4] * strength)
end

-- Draw layers (ARTWORK sublevels), back to front.
local LAYERS = { slab = 0, wisp = 1, ground = 2, soil = 3, mist = 5,
  cell = 0, stain = 1, bone = 2, dust = 3, earth = 4 }

function grave:Begin(panel, phase)
  local S = self:Spec()
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    bottom = top - height, right = left + width, margin = (S[phase].Margin or 0) * scale,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, clear = clearOf(S, phase), elapsed = 0,
    soil = {}, mist = {}, wisps = {}, cells = {}, stains = {}, bones = {}, dust = {}, taken = {}, tilt = 0, hg = 0, lift = 0,
    hgc = 0,
    -- The panel's strength as it begins: a panel closed part shown rots at that strength.
    strength = phase == "Close" and panel.frame and panel.frame:GetAlpha() or 1,
  }, { __index = runProto })
  -- Where the panel's own fill starts, the origin of its art's tiling (BetterBags next/panel.lua FillRect).
  if type(panel.FillRect) == "function" then
    local fl, ft = panel:FillRect()
    if type(fl) == "number" and type(ft) == "number" then
      run.fillLeft, run.fillTop = fl, ft
    end
  end
  run.xl, run.xr = left - run.margin, left + width + run.margin
  run.yb, run.yt = top - height - run.margin, top + run.margin
  run.line = run.bottom
  local ok, err = pcall(phase == "Open" and run.beginOpen or run.beginClose, run)
  if not ok then
    run:Release()
    error(err, 0)
  end
  return run
end

-- art returns a point's place on art tiling the body: tile units to a repeat (else the body's share) from where the
-- panel's own fill starts on the screen, its top left (BetterBags next/panel.lua panelProto:FillRect: it reaches
-- OVERREACH past a docked body's screen-edge side, and the client tiles the fill's art from its own corner), else the
-- body's, so a mirrored panel's art is the right way round and the pieces hand over to the fill seamlessly.
function runProto:art(x, y, tile)
  local fl, ft = self.fillLeft or self.bodyLeft, self.fillTop or self.bodyTop
  local fromLeft = (self.mirrored and 2 * self.axis - x or x) - fl
  return fromLeft / (tile or self.w), (ft - y) / (tile or self.h)
end

-- tiltAt returns the slab's tilt (radians) risen p of the way, its most tilt T: from level as its top edge comes out,
-- leaning to T over the first share of the rise that keeps both its top corners above the line (TILT_IN of the least
-- that does), then righting itself, T * (1 - p). Coming out level, the line never cuts across its top edge: a cut point
-- sweeping along a tilted edge moved tens of thousands of units a second (the smoothness check).
local function tiltAt(T, travel, w, p)
  if T <= 0 then
    return 0
  end
  local lean = grave.TILT_IN * w * math.tan(T) / (2 * travel)
  return T * (1 - p) * math.min(1, p / lean)
end

-- riseAt returns, at time t, how far the slab has risen (0 to 1), its tilt (radians) and its wobble across (unmirrored).
function runProto:riseAt(t)
  local Rs = self.timing.Rise
  local u = clamp((t - Rs.Time[1]) / span(Rs.Time), 0, 1)
  local n = Rs.Lurch or 0
  local g = u
  if n > 0 then
    g = u + grave.LURCH * math.sin(2 * math.pi * n * u) / (2 * math.pi * n)
  end
  local p = smoothstep(0, 1, g)
  local dx = (Rs.Wobble or 0) * self.s * (1 - u) ^ 2 * math.sin(2 * math.pi * grave.WOBBLE_SWINGS * u)
  return p, tiltAt(self.tilt, self.h - self.lift, self.w, p), dx
end

-- slabAt returns where a point of the slab (lx across from its bottom middle, ly up, at rest) is, turned by theta about
-- the point on the ground line under its middle, the slab drop below its rest and dx across (unmirrored).
function runProto:slabAt(lx, ly, theta, drop, dx)
  local c, s = math.cos(theta), math.sin(theta)
  local ry = ly - (self.lift + drop)
  return { x = self.cx + dx + c * lx - s * ry, y = self.line + s * lx + c * ry, lx = lx, ly = ly }
end

-- slabCorners returns the slab's part above the ground line as UL, LL, UR, LR (a triangle with its first or last two
-- the same), or nothing while none of it is above. Its bottom corners are always under the line (fitTilt).
function runProto:slabCorners(theta, drop, dx)
  local hw, line = self.w / 2, self.line
  local TL, TR = self:slabAt(-hw, self.h, theta, drop, dx), self:slabAt(hw, self.h, theta, drop, dx)
  local BL, BR = self:slabAt(-hw, 0, theta, drop, dx), self:slabAt(hw, 0, theta, drop, dx)
  local function cross(a, b)
    local f = b.y - a.y > 1e-12 and clamp((line - a.y) / (b.y - a.y), 0, 1) or 1
    return self:slabAt(lerp(a.lx, b.lx, f), lerp(a.ly, b.ly, f), theta, drop, dx)
  end
  local la, ra = TL.y > line, TR.y > line
  if la and ra then
    return TL, cross(BL, TL), TR, cross(BR, TR)
  elseif ra then
    local q = cross(TL, TR)
    return q, q, TR, cross(BR, TR)
  elseif la then
    local q = cross(TR, TL)
    return TL, cross(BL, TL), q, q
  end
  return nil
end

-- fitTilt returns the most of want (radians) the slab can tilt by and stay no wider than the body grown by Margin
-- (98% of it, for the sampling) at every point of its rise; want is already no more than keeps its corners in.
function runProto:fitTilt(want)
  local room = self.w + 2 * self.margin * 0.98 + 1e-9
  local travel = self.h - self.lift
  local function within(T)
    for i = 0, 200 do
      local p = i / 200
      local a, b, c, d = self:slabCorners(tiltAt(T, travel, self.w, p), travel * (1 - p), 0)
      if a ~= nil and math.max(a.x, b.x, c.x, d.x) - math.min(a.x, b.x, c.x, d.x) > room then
        return false
      end
    end
    return true
  end
  if within(want) then
    return want
  end
  local lo, hi = 0, want
  for _ = 1, 30 do
    local mid = (lo + hi) / 2
    if within(mid) then lo = mid else hi = mid end
  end
  return lo
end

function runProto:beginOpen()
  local O = self.timing
  local G, Rs, Bd, So, Mi, Wi = O.Ground, O.Rise, O.Body, O.Soil, O.Mist, O.Wisps
  if G ~= nil then
    self.hg = math.min(G.Height * self.s, self.h / 2)
    self.ground = self:take(LAYERS.ground)
    self.groundColor = paint(self.ground, G, "BLEND", nil, true)
  end
  -- The soil's visible top: what rises is cut there, under the band's clear edge.
  self.lift = self.hg * (1 - grave.GROUND_CLEAR)
  self.line = self.bottom + self.lift
  if Rs == nil then
    return
  end
  local travel = self.h - self.lift
  -- At most what keeps its bottom corners under the line and its top under the body's (w/2 tan T <= travel), and
  -- leaning in over at most half the rise (tiltAt).
  self.tilt = self:fitTilt(math.min(math.rad(clamp(Rs.Tilt or 0, 0, 45)),
    math.atan(2 * travel / self.w * grave.TILT_ROOM)))
  self.drop = travel
  if Bd ~= nil then
    self.slab = self:take(LAYERS.slab)
    self.slabColor = paint(self.slab, Bd, "BLEND", nil, true)
  end
  local T1, T2 = Rs.Time[1], Rs.Time[2]
  local least = math.min(self.w, self.h)
  if So ~= nil then
    local names = So.Colors or { "White" }
    for i = 1, So.Count do
      local t = self:take(LAYERS.soil)
      local c = { texture = t, color = paint(t, So, "BLEND", names[(i - 1) % #names + 1]) }
      c.born = T1 + span(Rs.Time) / 3 * grave.Random()
      local _, _, dx = self:riseAt(c.born)
      c.x0 = self.cx + dx + (grave.Random() - 0.5) * self.w * 0.7
      c.y0 = self.line
      local side = c.x0 < self.cx and -1 or 1
      local phi = math.rad(10 + 45 * grave.Random())
      local speed = between(So.Speed or SOIL.Speed) * self.s
      c.vx, c.vy = side * speed * math.sin(phi), speed * math.cos(phi)
      c.spin = (grave.Random() < 0.5 and -1 or 1) * math.rad(So.Spin or SOIL.Spin)
      c.turn = 2 * math.pi * grave.Random()
      c.life = So.Life * (0.7 + 0.3 * grave.Random())
      c.size = math.min(between(So.Size) * self.s, least / 4)
      table.insert(self.soil, c)
    end
  end
  if Mi ~= nil then
    self:makeMist(Mi, T1, T2, self.bodyLeft, self.right, self.line)
  end
  if Wi ~= nil then
    for _ = 1, Wi.Count do
      local t = self:take(LAYERS.wisp)
      local wp = { texture = t, color = paint(t, Wi, "ADD") }
      wp.born = T1 + span(Rs.Time) * grave.Random()
      wp.lx = (grave.Random() - 0.5) * self.w * 0.8
      wp.size = math.min(between(Wi.Size) * self.s, least / 2)
      wp.life = Wi.Life * (0.8 + 0.2 * grave.Random())
      wp.phase = 2 * math.pi * grave.Random()
      table.insert(self.wisps, wp)
    end
  end
end

-- makeMist makes a mist's puffs, born from..to, along y0 from x0 to x1.
function runProto:makeMist(Mi, from, to, x0, x1, y0)
  local names = Mi.Colors or { "White" }
  for i = 1, Mi.Count do
    local t = self:take(LAYERS.mist)
    local m = { texture = t, color = paint(t, Mi, "BLEND", names[(i - 1) % #names + 1]) }
    m.born = from + (to - from) * grave.Random()
    m.x0 = x0 + (x1 - x0) * grave.Random()
    m.y0 = y0
    m.life = between(Mi.Life)
    m.size = between(Mi.Size) * self.s
    m.out = m.x0 < self.cx and -1 or 1
    table.insert(self.mist, m)
  end
end

-- earthIn returns how long the earth takes to close over the pile: EARTH_IN of the sink, at least MIN_SPAN (a sink of
-- 0.03 brought the earth in within a frame or two: the smoothness check on odd numbers).
local function earthIn(Sk)
  return math.max(grave.EARTH_IN * span(Sk.Time), grave.MIN_SPAN)
end

-- earthAt returns how tall the close's band of earth is at time t: nothing, rising to the sink's ground's height over
-- EARTH_IN of the sink.
function runProto:earthAt(t)
  local Sk = self.timing.Sink
  if Sk == nil or self.hgc <= 0 then
    return 0
  end
  return self.hgc * smoothstep(Sk.Time[1], Sk.Time[1] + earthIn(Sk), t)
end

-- lineAt returns where the close's ground line is at time t: the earth's soil's visible top (GROUND_CLEAR under the
-- band's top), the body's bottom until the band has grown past its clear edge.
function runProto:lineAt(t)
  return self.bottom + math.max(0, self:earthAt(t) - self.hgc * grave.GROUND_CLEAR)
end

-- dropAt returns how far the pile has sunk at time t.
function runProto:dropAt(t)
  local Sk = self.timing.Sink
  if Sk == nil then
    return 0
  end
  return (self.sinkBy or 0) * smoothstep(Sk.Time[1], Sk.Time[2], t)
end

function runProto:beginClose()
  local C = self.timing
  local Rt, Cr, Bn, Du, Sk, Mi = C.Rot, C.Crumble, C.Bones, C.Dust, C.Sink, C.Mist
  local least = math.min(self.w, self.h)
  if Sk ~= nil and Sk.Ground ~= nil then
    self.hgc = math.min(Sk.Ground.Height * self.s, self.h / 2)
    self.earth = self:take(LAYERS.earth)
    self.earthColor = paint(self.earth, Sk.Ground, "BLEND", nil, true)
  end
  if Rt == nil then
    return
  end
  local cols, rows
  if Rt.Cell ~= nil then
    local size = Rt.Cell * self.s
    cols, rows = math.max(1, math.floor(self.w / size + 0.5)), math.max(1, math.floor(self.h / size + 0.5))
  else
    cols, rows = Rt.Cols, Rt.Rows
  end
  if cols * rows > grave.MAX_CELLS then
    if self.w <= 0 or self.h <= 0 then
      -- No room to cut: one cell (its size stayed nothing, and the search below never ended: the review).
      cols, rows = 1, 1
    else
      -- Larger cells, near square, until no more than MAX_CELLS.
      local size = math.sqrt(self.w * self.h / grave.MAX_CELLS)
      repeat
        cols, rows = math.max(1, math.floor(self.w / size)), math.max(1, math.floor(self.h / size))
        size = size * 1.02
      until cols * rows <= grave.MAX_CELLS
    end
  end
  self.cols, self.rows = cols, rows
  local cw, ch = self.w / cols, self.h / rows
  local reach = span(Rt.Spread)
  self.cellSpan = grave.CELL_SHARE * reach
  if Rt.Tint ~= nil then
    self.rotTint = { style:RGBA(Rt.Tint) }
  end
  local lo, hi = math.huge, -math.huge
  for r = 1, rows do
    for c = 1, cols do
      local t = self:take(LAYERS.cell)
      local cell = { texture = t, row = r, col = c, color = paint(t, Rt, "BLEND", nil, true),
        x0 = self.bodyLeft + cw * (c - 1), x1 = self.bodyLeft + cw * c,
        y1 = self.bodyTop - ch * (r - 1), y0 = self.bodyTop - ch * r }
      cell.mx, cell.my = (cell.x0 + cell.x1) / 2, (cell.y0 + cell.y1) / 2
      local edge = cols > 1 and math.abs(c - (cols + 1) / 2) / ((cols - 1) / 2) or 1
      cell.key = 0.6 * (r - 0.5) / rows + 0.4 * (1 - edge) + grave.NOISE * grave.Random()
      lo, hi = math.min(lo, cell.key), math.max(hi, cell.key)
      cell.j = {}
      for k = 1, 4 do
        cell.j[k] = 1 + grave.RAGGED * (2 * grave.Random() - 1)
      end
      cell.spin = (grave.Random() < 0.5 and -1 or 1) * math.rad(Cr and (Cr.Spin or CRUMBLE.Spin) or 0)
      -- Its own way and speed sideways, its own moment to fall.
      cell.vx = (grave.Random() < 0.5 and -1 or 1) * (Cr and (Cr.Fall or CRUMBLE.Fall) or 0) * self.s
        * (0.5 + grave.Random())
      cell.fallAt = grave.FALL_AT + (1 - grave.FALL_AT) * grave.Random()
      -- Sagging as it darkens: the top most, the bottom row not at all, never half a cell.
      -- (A body with no height has nothing above its bottom to sag: 0 over 0 was NaN.)
      local share = self.h > 0 and (cell.y0 - self.bottom) / self.h or 0
      cell.sag = math.min((Rt.Sag or 0) * self.s * share * (0.7 + 0.6 * grave.Random()),
        0.45 * ch, cell.y0 - self.bottom)
      table.insert(self.cells, cell)
    end
  end
  for _, cell in ipairs(self.cells) do
    local k = hi > lo and (cell.key - lo) / (hi - lo) or 0
    cell.t0 = Rt.Spread[1] + k * (reach - self.cellSpan)
    cell.tf = cell.t0 + self.cellSpan * (Cr and cell.fallAt or 1)
  end
  local St = Rt.Stain
  if St ~= nil then
    for _ = 1, St.Count do
      local t = self:take(LAYERS.stain)
      local st = { texture = t, color = paint(t, St, "BLEND") }
      st.x = self.bodyLeft + self.w * grave.Random()
      st.y = self.bottom + self.h * grave.Random()
      st.size = math.min(between(St.Size) * self.s, least)
      local c = math.min(cols, math.floor((st.x - self.bodyLeft) / cw) + 1)
      local r = math.min(rows, math.floor((self.bodyTop - st.y) / ch) + 1)
      st.cell = (r - 1) * cols + c
      table.insert(self.stains, st)
    end
  end
  if Bn ~= nil and Sk ~= nil then
    local names = Bn.Colors or { "White" }
    local frames = Bn.Frames or BONES.Frames
    local bounce = Bn.Bounce or BONES.Bounce
    local area = 0
    for i = 1, Bn.Count do
      local t = self:take(LAYERS.bone)
      local b = { texture = t, color = paint(t, Bn, "BLEND", names[(i - 1) % #names + 1]) }
      b.size = math.min(between(Bn.Size) * self.s, least / 2)
      b.ext = b.size * math.sqrt(2) / 2
      b.frame = math.min(frames - 1, math.floor(grave.Random() * frames))
      b.frames = frames
      b.xr = self.cx + (self.w / 2 - b.ext) * (grave.Random() + grave.Random() - 1)
      b.share = grave.Random()
      b.spin = (grave.Random() < 0.5 and -1 or 1) * math.rad(Bn.Spin or BONES.Spin)
      area = area + b.size * b.size
      table.insert(self.bones, b)
    end
    -- The heap: a hump over the body's width holding about half of the bones' squares, at most 0.3 of the height.
    local heap = math.min(self.h * 0.3, 0.75 * 0.5 * area / self.w)
    local pileTop = self.bottom
    local gravity = (Bn.Gravity or BONES.Gravity) * self.s
    -- How a bone falls from a cell: from where it was (held in), under Gravity, or faster when that would not land it
    -- by LAND_SHARE of the time to the sink; with how fast it lands.
    local function fallFrom(b, cell)
      local born = cell.tf
      local y0 = math.min(math.max(cell.my - cell.sag, b.yRest), self.bodyTop - b.ext)
      local dist = math.max(0, y0 - b.yRest)
      local g, fall = gravity, math.sqrt(2 * dist / gravity)
      local room = math.max(0, Sk.Time[1] - born) * grave.LAND_SHARE / (1 + 2 * bounce)
      if fall > room then
        if room > 0 then
          g, fall = 2 * dist / (room * room), room
        else
          y0, fall = b.yRest, 0
        end
      end
      -- Its speed, across to its spot included (a short fall far across shot a bone sideways: the review).
      local x0 = clamp(cell.mx, self.bodyLeft + b.ext, self.right - b.ext)
      local across = fall > 0 and math.abs(b.xr - x0) / fall or 0
      return born, y0, g, fall, math.sqrt((g * fall) ^ 2 + across ^ 2)
    end
    for _, b in ipairs(self.bones) do
      local f = (b.xr - self.cx) / (self.w / 2)
      b.yb = self.bottom + heap * math.max(0, 1 - f * f) * b.share
      b.yRest = b.yb + b.size / 2
      pileTop = math.max(pileTop, b.yb + b.size)
      -- From a seeded cell whose fall lands it no faster than BONE_SPEED (a few tries; else the gentlest of all): a
      -- high cell eaten late, on a tall bag, threw its bone down at 6000 units a second (the smoothness check).
      local best, bestSpeed
      for _ = 1, grave.BONE_TRIES do
        local k = math.min(#self.cells, math.floor(grave.Random() * #self.cells) + 1)
        local speed = select(5, fallFrom(b, self.cells[k]))
        if best == nil or speed < bestSpeed then
          best, bestSpeed = k, speed
        end
        if speed <= grave.BONE_SPEED * self.s then
          break
        end
      end
      if bestSpeed > grave.BONE_SPEED * self.s then
        for k, cell in ipairs(self.cells) do
          local speed = select(5, fallFrom(b, cell))
          if speed < bestSpeed then
            best, bestSpeed = k, speed
          end
        end
      end
      b.cell = best
      local cell = self.cells[best]
      b.x0 = clamp(cell.mx, self.bodyLeft + b.ext, self.right - b.ext)
      local fall
      b.born, b.y0, b.g, fall = fallFrom(b, cell)
      -- Still too fast: its spot moved toward where it falls from, so across and down it is no faster than BONE_SPEED
      -- (straight down when the fall alone is).
      local most = grave.BONE_SPEED * self.s
      if fall > 0 then
        local across = math.sqrt(math.max(0, most * most - (b.g * fall) ^ 2)) * fall
        if math.abs(b.xr - b.x0) > across then
          b.xr = b.x0 + (b.xr > b.x0 and across or -across)
          b.pulled = true
        end
      end
      b.land = b.born + fall
      b.vb = bounce * b.g * fall
      b.rest = b.land + 2 * bounce * fall
    end
    self.sinkBy = pileTop - self.bottom + self.hgc * (1 - grave.GROUND_CLEAR)
    self.pileL, self.pileR = math.huge, -math.huge
    for _, b in ipairs(self.bones) do
      self.pileL, self.pileR = math.min(self.pileL, b.xr - b.size), math.max(self.pileR, b.xr + b.size)
    end
  end
  if Du ~= nil then
    local names = Du.Colors or { "White" }
    for i = 1, Du.Count do
      local t = self:take(LAYERS.dust)
      local d = { texture = t, color = paint(t, Du, "BLEND", names[(i - 1) % #names + 1]) }
      d.size = math.min(between(Du.Size) * self.s, least / 2)
      if #self.bones > 0 and i % 2 == 0 then
        local b = self.bones[math.min(#self.bones, math.floor(grave.Random() * #self.bones) + 1)]
        d.born, d.x0, d.y0, d.bone = b.land, b.xr, b.yb, true
      else
        local cell = self.cells[math.min(#self.cells, math.floor(grave.Random() * #self.cells) + 1)]
        d.born, d.x0, d.y0 = cell.tf, cell.mx, cell.my - cell.sag - d.size / 4
      end
      d.life = Du.Life * (0.7 + 0.3 * grave.Random())
      d.out = d.x0 < self.cx and -1 or 1
      table.insert(self.dust, d)
    end
  end
  if Mi ~= nil and Sk ~= nil then
    local x0, x1 = self.bodyLeft, self.right
    if self.pileL ~= nil and self.pileL < self.pileR then
      x0, x1 = math.max(x0, self.pileL), math.min(x1, self.pileR)
    end
    self:makeMist(Mi, Sk.Time[1], Sk.Time[2], x0, x1, self.bottom + self.hgc * (1 - grave.GROUND_CLEAR))
  end
end

-- windings returns the signed doubled areas of the two triangles the client draws of a quad (UL LL UR, LR UR LL).
local function windings(a, b, c, d)
  return (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x), (c.x - d.x) * (b.y - d.y) - (c.y - d.y) * (b.x - d.x)
end

-- quad draws a texture with its corners UL a, LL b, UR c, LR d (mirrored). A quad with a corner across the diagonal the
-- client splits it along is named round by one, split along its other diagonal (Chisel's review); then it is turned
-- over when both triangles come out the wrong way round (one alone has no area when two corners meet).
function runProto:quad(t, a, b, c, d)
  if self.mirrored then
    local m = 2 * self.axis
    a = { x = m - a.x, y = a.y, u = a.u, v = a.v }
    b = { x = m - b.x, y = b.y, u = b.u, v = b.v }
    c = { x = m - c.x, y = c.y, u = c.u, v = c.v }
    d = { x = m - d.x, y = d.y, u = d.u, v = d.v }
  end
  local first, second = windings(a, b, c, d)
  if first * second < 0 then
    a, b, c, d = b, d, a, c
    first, second = windings(a, b, c, d)
  end
  if first + second < 0 then
    a, b, c, d = c, d, a, b
  end
  t:SetVertexOffset(UL, a.x, a.y - 1)
  t:SetVertexOffset(LL, b.x, b.y)
  t:SetVertexOffset(UR, c.x - 1, c.y - 1)
  t:SetVertexOffset(LR, d.x - 1, d.y)
  t:SetTexCoord(a.u, a.v, b.u, b.v, c.u, c.v, d.u, d.v)
  t:Show()
end

-- box draws a texture over the rectangle from x0 to x1 and y0 to y1, its art from u0 to u1 across and v0 to v1 down.
function runProto:box(t, x0, x1, y0, y1, u0, u1, v0, v1)
  u0, u1, v0, v1 = u0 or 0, u1 or 1, v0 or 0, v1 or 1
  self:quad(t, { x = x0, y = y1, u = u0, v = v0 }, { x = x0, y = y0, u = u0, v = v1 },
    { x = x1, y = y1, u = u1, v = v0 }, { x = x1, y = y0, u = u1, v = v1 })
end

-- turned draws a texture w x h about x, y, turned by angle (radians, counterclockwise), its art from u0 to u1 across.
function runProto:turned(t, x, y, w, h, angle, u0, u1)
  u0, u1 = u0 or 0, u1 or 1
  local c, s = math.cos(angle), math.sin(angle)
  local function at(dx, dy, u, v)
    return { x = x + dx * c - dy * s, y = y + dx * s + dy * c, u = u, v = v }
  end
  self:quad(t, at(-w / 2, h / 2, u0, 0), at(-w / 2, -h / 2, u0, 1), at(w / 2, h / 2, u1, 0), at(w / 2, -h / 2, u1, 1))
end

-- hold keeps a part at x, y, ex and ey its half extents, inside the rect from l to r and b to tp, fading as its leading
-- edge nears a side (over half its larger half extent, at least FADE units). Returns its place and how strongly it shows.
function runProto:hold(x, y, ex, ey, l, r, b, tp)
  local band = math.max(math.max(ex, ey) * 0.5, grave.FADE * self.s)
  local shows = clamp((r - (x + ex)) / band, 0, 1) * clamp((tp - (y + ey)) / band, 0, 1)
    * clamp(((y - ey) - b) / band, 0, 1) * clamp(((x - ex) - l) / band, 0, 1)
  x = clamp(x, l + ex, math.max(l + ex, r - ex))
  y = clamp(y, b + ey, math.max(b + ey, tp - ey))
  return x, y, shows
end

-- held keeps a small part inside the body (hold).
function runProto:held(x, y, ex, ey)
  return self:hold(x, y, ex, ey, self.bodyLeft, self.right, self.bottom, self.bodyTop)
end

function runProto:Draw(t)
  local O = self.timing
  if self.phase == "Open" then
    if not self.released then
      self:drawOpen(t)
    end
    return smoothstep(O.Reveal[1], O.Reveal[2], t)
  end
  if not self.released then
    self:drawClose(t)
  end
  if t >= O.Hide - EPS then
    return 0
  end
  return 1 - smoothstep(O.Vanish[1], O.Vanish[2], t)
end

function runProto:Unfold(t)
  return self:Draw(t)
end

function runProto:Raise(t)
  return self:Draw(t)
end

-- drawMist draws a mist's puffs: swelling, rising and drifting out, sin-faded, held in the body grown by Margin.
function runProto:drawMist(Mi, t, strength)
  local most = math.min(self.xr - self.xl, self.yt - self.yb) / 2
  for _, m in ipairs(self.mist) do
    local l = (t - m.born) / m.life
    if l <= 0 or l >= 1 then
      m.texture:Hide()
    else
      local k = 1 - (1 - l) ^ 2
      local half = math.min(m.size * (1 + ((Mi.Growth or 1.5) - 1) * k) / 2, most)
      -- Kept in by its size, not faded (Blood Elf's lesson): a puff larger than Margin, born on the line, sat in the
      -- fade band its whole life (the shipped numbers: most puffs never above 0.3).
      local x, y = self:hold(m.x0 + m.out * (Mi.Drift or 0) * self.s * k, m.y0 + (Mi.Rise or 0) * self.s * k,
        half, half, self.xl, self.xr, self.yb, self.yt)
      local a = math.sin(math.pi * l) * strength
      if a <= 0 then
        m.texture:Hide()
      else
        self:box(m.texture, x - half, x + half, y - half, y + half)
        tint(m.texture, m.color, a)
      end
    end
  end
end

function runProto:drawSlab(t, away)
  local Rs = self.timing.Rise
  if t <= Rs.Time[1] or away <= 0 then
    self.slab:Hide()
    return
  end
  local p, theta, dx = self:riseAt(t)
  local a, b, c, d = self:slabCorners(theta, self.drop * (1 - p), dx)
  if a == nil then
    self.slab:Hide()
    return
  end
  -- Held in by Margin sideways: moved back by what reaches past it.
  local lo, hi = math.min(a.x, b.x, c.x, d.x), math.max(a.x, b.x, c.x, d.x)
  local fx = (lo < self.xl and self.xl - lo or 0) - (hi > self.xr and hi - self.xr or 0)
  local tile = self.timing.Body.Tile and self.timing.Body.Tile * self.s
  local q = {}
  for k, pt in ipairs({ a, b, c, d }) do
    local u, v = self:art(self.cx + pt.lx, self.bottom + pt.ly, tile)
    q[k] = { x = pt.x + fx, y = pt.y, u = u, v = v }
  end
  self:quad(self.slab, q[1], q[2], q[3], q[4])
  tint(self.slab, self.slabColor, away)
end

function runProto:drawOpen(t)
  local O, s = self.timing, self.s
  local G, Rs, So, Mi, Wi = O.Ground, O.Rise, O.Soil, O.Mist, O.Wisps
  local away = O.Away and 1 - smoothstep(O.Away[1], O.Away[2], t) or 1
  if G ~= nil then
    local a = smoothstep(G.In[1], G.In[2], t) * away
    if a <= 0 or self.hg <= 0 then
      self.ground:Hide()
    else
      local tile = (G.Tile or G.Height * 8) * s
      local u0 = self:art(self.bodyLeft, 0, tile)
      local u1 = self:art(self.right, 0, tile)
      self:box(self.ground, self.bodyLeft, self.right, self.bottom, self.bottom + self.hg, u0, u1, 0, 1)
      tint(self.ground, self.groundColor, a)
    end
  end
  if Rs == nil then
    return
  end
  if self.slab ~= nil then
    self:drawSlab(t, away)
  end
  if So ~= nil then
    local g = (So.Gravity or SOIL.Gravity) * s
    for _, c in ipairs(self.soil) do
      local age = t - c.born
      if age <= 0 or age >= c.life then
        c.texture:Hide()
      else
        local half = c.size * math.sqrt(2) / 2
        local x, y, shows = self:held(c.x0 + c.vx * age, c.y0 + c.vy * age - 0.5 * g * age * age, half, half)
        local a = life(age / c.life) * shows
        if a <= 0 then
          c.texture:Hide()
        else
          self:turned(c.texture, x, y, c.size, c.size, c.turn + c.spin * age)
          tint(c.texture, c.color, a)
        end
      end
    end
  end
  if Mi ~= nil then
    self:drawMist(Mi, t, 1)
  end
  if Wi ~= nil then
    for _, wp in ipairs(self.wisps) do
      local l = (t - wp.born) / wp.life
      if l <= 0 or l >= 1 then
        wp.texture:Hide()
      else
        -- Riding the slab's top edge where it was born on it, never under the ground line.
        local p, theta, dx = self:riseAt(t)
        local base = self:slabAt(wp.lx, self.h, theta, (self.drop or 0) * (1 - p), dx)
        local k = 1 - (1 - l) ^ 2
        local hw, hh = wp.size / 2, wp.size
        local sway = (Wi.Sway or 0) * s * math.sin(2 * math.pi * 1.5 * l + wp.phase) * math.min(1, 4 * l)
        -- Its middle on the edge, rising Rise off it, but no higher than shows it whole under Margin's top.
        local y0 = math.max(base.y, self.line)
        local band = math.max(hh * 0.5, grave.FADE * s)
        local x, y, shows = self:hold(base.x + sway, y0 + math.min((Wi.Rise or 0) * s * k, self.yt - band - hh - y0),
          hw, hh, self.xl, self.xr, self.yb, self.yt)
        local a = math.sin(math.pi * l) * shows
        if a <= 0 then
          wp.texture:Hide()
        else
          self:box(wp.texture, x - hw, x + hw, y - hh, y + hh)
          tint(wp.texture, wp.color, a)
        end
      end
    end
  end
end

-- drawCell draws a rot cell: darkening toward Tint, eaten toward its middle, then falling (Crumble) or fading.
function runProto:drawCell(cell, t, base)
  local C = self.timing
  local Cr = C.Crumble
  local cs = self.cellSpan
  local d = smoothstep(cell.t0, cell.t0 + cs / 2, t)
  local tf = cell.tf
  -- Eaten as it falls (from a tenth of its span before), else where it lies over its span's second half.
  local e = Cr and smoothstep(tf - 0.1 * cs, tf + grave.EAT_FALL * (Cr.Life or CRUMBLE.Life), t)
    or smoothstep(cell.t0 + cs / 2, tf, t)
  local a = base
  local f, th, ox, oy = 1, 0, 0, -cell.sag * d
  if t > tf then
    if Cr == nil then
      cell.texture:Hide()
      return
    end
    local age = t - tf
    local l = age / (Cr.Life or CRUMBLE.Life)
    if l >= 1 then
      cell.texture:Hide()
      return
    end
    f = 1 - (1 - grave.CRUMBLE_END) * l
    th = cell.spin * age
    ox = cell.vx * age
    oy = oy - 0.5 * (Cr.Gravity or CRUMBLE.Gravity) * self.s * age * age
    a = a * (1 - smoothstep(0.3, 1, l))
  elseif Cr == nil then
    a = a * (1 - e)
  end
  if a <= 0 then
    cell.texture:Hide()
    return
  end
  local mx, my = cell.mx, cell.my
  local rest = { { cell.x0, cell.y1 }, { cell.x0, cell.y0 }, { cell.x1, cell.y1 }, { cell.x1, cell.y0 } }
  local c, sn = math.cos(th), math.sin(th)
  local pts = {}
  local lo, hi, bot, top = math.huge, -math.huge, math.huge, -math.huge
  for k = 1, 4 do
    local sc = (1 - (1 - grave.EATEN) * e * cell.j[k]) * f
    local rx, ry = mx + (rest[k][1] - mx) * sc, my + (rest[k][2] - my) * sc
    local dx, dy = rx - mx, ry - my
    local x, y = mx + ox + dx * c - dy * sn, my + oy + dx * sn + dy * c
    lo, hi, bot, top = math.min(lo, x), math.max(hi, x), math.min(bot, y), math.max(top, y)
    pts[k] = { x = x, y = y, rx = rx, ry = ry }
  end
  -- Held in: sideways and above by the body grown by Margin, below by the ground line, rising as the earth closes
  -- (resting on the floor, a piece still falling as the sink began showed through the earth: the review).
  local ground = self:lineAt(t)
  -- A piece wider or taller turned than that room (one cell on a tiny body) is drawn smaller about its middle to fit.
  local fit = math.min(1, (self.xr - self.xl) / math.max(hi - lo, 1e-9), (self.yt - ground) / math.max(top - bot, 1e-9))
  if fit < 1 then
    local px, py = mx + ox, my + oy
    lo, hi, bot, top = math.huge, -math.huge, math.huge, -math.huge
    for _, pt in ipairs(pts) do
      pt.x, pt.y = px + (pt.x - px) * fit, py + (pt.y - py) * fit
      lo, hi, bot, top = math.min(lo, pt.x), math.max(hi, pt.x), math.min(bot, pt.y), math.max(top, pt.y)
    end
  end
  local fx = (lo < self.xl and self.xl - lo or 0) - (hi > self.xr and hi - self.xr or 0)
  local fy = (bot < ground and ground - bot or 0) - (top > self.yt and top - self.yt or 0)
  local tile = C.Rot.Tile and C.Rot.Tile * self.s
  local q = {}
  for k, p in ipairs(pts) do
    local u, v = self:art(p.rx, p.ry, tile)
    q[k] = { x = p.x + fx, y = p.y + fy, u = u, v = v }
  end
  self:quad(cell.texture, q[1], q[2], q[3], q[4])
  local col, to = cell.color, self.rotTint or cell.color
  cell.texture:SetVertexColor(lerp(col[1], to[1], d), lerp(col[2], to[2], d), lerp(col[3], to[3], d), col[4] * a)
end

-- drawStain draws a stain: over its cell from the rot's reaching it, growing and darkening, carried down by the cell's
-- sag, cut to the body, gone as the cell falls.
function runProto:drawStain(st, t, base)
  local cell = self.cells[st.cell]
  local cs = self.cellSpan
  local grow = smoothstep(cell.t0, cell.t0 + cs / 2, t)
  local out = math.max(grave.STAIN_OUT * cs, grave.MIN_SPAN)
  local a = base * (1 - smoothstep(cell.tf - out, cell.tf, t))
  local half = st.size * grow / 2
  if t <= cell.t0 or a <= 0 or half <= 0 then
    st.texture:Hide()
    return
  end
  local x, y = st.x, st.y - cell.sag * grow
  local x0, x1 = math.max(x - half, self.bodyLeft), math.min(x + half, self.right)
  local y0, y1 = math.max(y - half, self.bottom), math.min(y + half, self.bodyTop)
  if x1 - x0 <= 1e-9 or y1 - y0 <= 1e-9 then
    st.texture:Hide()
    return
  end
  local span2 = 2 * half
  self:box(st.texture, x0, x1, y0, y1, (x0 - (x - half)) / span2, (x1 - (x - half)) / span2,
    ((y + half) - y1) / span2, ((y + half) - y0) / span2)
  local dark = lerp(1, grave.STAIN_DARK, smoothstep(cell.t0, cell.tf, t))
  local c = st.color
  st.texture:SetVertexColor(c[1] * dark, c[2] * dark, c[3] * dark, c[4] * a)
end

-- sunk draws a box (its art from u0 to u1, all of it down) moved down by the pile's sink and cut at the ground line.
function runProto:sunk(t, x0, x1, y0, y1, u0, u1, line, drop)
  y0, y1 = y0 - drop, y1 - drop
  local from = math.max(y0, line)
  if y1 - from <= 1e-9 then
    t:Hide()
    return false
  end
  self:box(t, x0, x1, from, y1, u0, u1, 0, (y1 - from) / (y1 - y0))
  return true
end

function runProto:drawClose(t)
  local C, s = self.timing, self.s
  local Rt, Du, Sk, Mi = C.Rot, C.Dust, C.Sink, C.Mist
  local line, drop = self:lineAt(t), self:dropAt(t)
  if Rt ~= nil then
    local base = smoothstep(Rt.In[1], Rt.In[2], t) * self.strength
    for _, cell in ipairs(self.cells) do
      self:drawCell(cell, t, base)
    end
    for _, st in ipairs(self.stains) do
      self:drawStain(st, t, base)
    end
  end
  for _, b in ipairs(self.bones) do
    if t <= b.born then
      b.texture:Hide()
    else
      local a = smoothstep(b.born, b.born + grave.BONE_IN, t) * self.strength
      local x, y, th
      if t < b.land then
        local tau = t - b.born
        local fall = b.land - b.born
        y = b.y0 - 0.5 * b.g * tau * tau
        x = lerp(b.x0, b.xr, tau / fall)
        th = b.spin * (b.land - t)
      elseif t < b.rest then
        local tau = t - b.land
        x, y, th = b.xr, b.yRest + b.vb * tau - 0.5 * b.g * tau * tau, 0
      else
        x, y, th = b.xr, b.yRest, 0
      end
      local half = b.size / 2
      local u0, u1 = b.frame / b.frames, (b.frame + 1) / b.frames
      local shown = true
      if th ~= 0 then
        -- Turning as it falls, never through the ground.
        y = math.max(y, self.bottom + half * (math.abs(math.cos(th)) + math.abs(math.sin(th))))
        self:turned(b.texture, x, y, b.size, b.size, th, u0, u1)
      else
        shown = self:sunk(b.texture, x - half, x + half, y - half, y + half, u0, u1, line, drop)
      end
      if shown then
        tint(b.texture, b.color, a)
      end
    end
  end
  if Du ~= nil then
    for _, d in ipairs(self.dust) do
      local l = (t - d.born) / d.life
      if l <= 0 or l >= 1 then
        d.texture:Hide()
      else
        local k = 1 - (1 - l) ^ 2
        local half = d.size * (0.5 + 0.5 * k) / 2
        -- Kept in by its size, not faded, as the mist is (a puff from a cell at a side of a small bag was barely seen).
        local x, y = self:held(d.x0 + d.out * (Du.Drift or 0) * s * k, d.y0 + half + (Du.Rise or 0) * s * k, half, half)
        local a = math.sin(math.pi * l) * self.strength
        if a <= 0 then
          d.texture:Hide()
        elseif self:sunk(d.texture, x - half, x + half, y - half, y + half, 0, 1, line, drop) then
          tint(d.texture, d.color, a)
        end
      end
    end
  end
  if self.earth ~= nil then
    local G = Sk.Ground
    local reach = span(Sk.Time)
    local tall = self:earthAt(t)
    local a = smoothstep(Sk.Time[1], Sk.Time[1] + earthIn(Sk), t)
      * (1 - smoothstep(Sk.Time[2] - math.max(grave.EARTH_OUT * reach, grave.MIN_SPAN), Sk.Time[2], t)) * self.strength
    if tall <= 0 or a <= 0 then
      self.earth:Hide()
    else
      local tile = (G.Tile or G.Height * 8) * s
      local u0 = self:art(self.bodyLeft, 0, tile)
      local u1 = self:art(self.right, 0, tile)
      self:box(self.earth, self.bodyLeft, self.right, self.bottom, self.bottom + tall, u0, u1, 0, tall / self.hgc)
      tint(self.earth, self.earthColor, a)
    end
  end
  if Mi ~= nil and Sk ~= nil then
    self:drawMist(Mi, t, self.strength)
  end
end

function runProto:Linger(t)
  self.elapsed = t or self.part
  if self.released then
    return
  end
  if self.elapsed >= self.clear then
    self:Release()
    return
  end
  self:Draw(self.elapsed)
  grave.living[self] = true
  local driver = grave:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      grave:Step(elapsed)
    end)
  end
end

function grave:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

grave.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = grave.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function grave:Step(elapsed)
  local due = {}
  for run in pairs(self.living) do
    table.insert(due, run)
  end
  for _, run in ipairs(due) do
    if self.living[run] then
      run.elapsed = run.elapsed + elapsed
      if run.elapsed >= run.clear then
        run:Release()
      else
        local ok, err = pcall(run.Draw, run, run.elapsed)
        if not ok then
          fail(run, err)
        end
      end
    end
  end
  if next(self.living) == nil then
    self:Layer().driver:SetScript("OnUpdate", nil)
  end
end

function runProto:Release()
  grave.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(grave.pool, t)
  end
  self.slab, self.ground, self.earth = nil, nil, nil
  self.soil, self.mist, self.wisps, self.cells, self.bones, self.dust, self.taken = {}, {}, {}, {}, {}, {}, {}
  self.stains = {}
end

grave:Init()
