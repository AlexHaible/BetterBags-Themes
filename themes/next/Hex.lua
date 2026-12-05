local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no hex then, and HeraldHooks, finding no engine, leaves every panel alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Hex opens a Next panel as a carved voodoo mask swells in out of smoke over the body's middle, cackles (its jaw
-- chomping, the mask shaking and leaning into each laugh, its eyes flaring) and spits the bag out of its mouth in green
-- smoke and sparks; and closes it as hex glyphs whirl in round the bag, the bag wobbles like jelly and squashes down into
-- a burst of green smoke, and a frog sits where it was, blinks, and hops away out into the world (Panel.Hex; the Races -
-- Troll theme). The sibling of Herald.lua ... Stampede.lua: the same contract, driven by HeraldHooks, the same means
-- (pooled 1 x 1 quads on its own layer, DIALOG level 47, over every panel, their corners moved with SetVertexOffset;
-- the calls Stampede makes: style:TexturePath, style:RGBA and style:CreateColor (BetterBags next/style.lua), SetTexture
-- with both wrap modes, SetBlendMode, SetVertexColor, SetGradient, SetVertexOffset, SetTexCoord's eight numbers,
-- SetDrawLayer, SetSnapToPixelGrid and SetTexelSnappingBias; the body's rect only through panel:BodyRect(), its side
-- through panel.side).
--
-- Art is drawn for a panel on the right of the screen (the backpack: its inner side on the left); on a panel on the left
-- of the screen everything is mirrored about the middle of the body, the art of what tiles the body kept the right way
-- round. The frog hops toward the inner side, out into the world (its sheet faces left).
-- The body's art tiles from where the panel's own fill starts (its top left, panel:FillRect(): past a docked body's
-- screen edge), else the body's, as the fill tiles it, so the pieces hand over to the panel with no jump on the bank.
--
-- Every fade is by time (at least FADE_TIME, over several frames at 30 a second: the Tauren reviews), never from nothing
-- to full in a frame; where two fades meet the gentler is taken. Everything travelling to a target (the spat bag's
-- corners, the morphing body's corners, a glyph, the frog) is bounded in its whole speed, across and down together, by
-- TRAVEL_SPEED (scaled): its window is drawn out when it would be faster. A body of nothing draws nothing out of it and
-- divides by nothing.
--
-- Opening (Unfold):
--   The mask (Mask): Texture (its face, the mouth an open gap), Jaw (its lower jaw: art half as tall as wide, its top
--     at JawAt of the face's height (138/256 unset), its lip on the face's mouth line, Mouth (150/256 unset), when shut),
--     Eyes (their glow on the face's canvas, ADD, in EyeColor). Size wide, at most MaxShare (0.6 unset) of the body's
--     least side, and no larger than keeps it, its jaw at its widest, turned and shaken, inside the body grown by
--     Margin. Centered on the body's middle. Over In it fades in (linear) and swells from 0.2 of its size, outBack (to
--     at most MAX_SWELL), its eyes lighting after its face (from half way through In, over FADE_TIME); smoke puffs round it.
--   The cackle (Cackle): over Time, Chomps laughs, each its own seeded share of Time (CHOMP_LEAST to 1 of an even one)
--     and strength (0.8 to 1): the jaw drops Open of the mask's size, sin(pi x^1.4)^2 (quick to drop, snapping shut),
--     the mask leaning Tilt degrees into each, one way then the other, rising LIFT of its size, shaking Shake units
--     across SHAKE_RATE times a second; lean and shake die away over Time. The eyes dim between laughs and flare with
--     each (by EYE_FLARE). A puff of laughing smoke pops from the mouth with each.
--   The spit (Spit): the jaw drops wide (Open, SPIT_OPEN unset) over SPIT_WIDE of Time; the bag's own art (Texture,
--     where it lies at rest, Tile: the body art's file size, as the panel's fill tiles it) as one quad grows from a rect
--     SPIT_FROM of the mask's size at the mouth (the body's shape) to the body's rect: its width over SPIT_RISE of Time
--     to Overshoot past (a share of its growth, held to Margin), smoothstep, then settling back, smoothstep; its height
--     SPIT_LAG behind (jelly). Drawn over the mask; in over FADE_TIME, out over Away (linear, at least
--     FADE_TIME: the panel's title and buttons come out from under it; it may run past BUDGET, lingering).
--   The smoke (Smoke): a fifth of Count born round the mask over In, one a chomp at the mouth, the rest from the mouth
--     over SPIT_SMOKE of the spit's Time: each living Life (a range, or 0.8 to 1 of one number), swelling to Growth,
--     rising Rise, drifting Drift out its own way (outQuad), turning, sin-faded, kept in the body grown by Margin by its
--     size, no more than SMOKE_MOST of the body's least side across. Sparks (Sparks): Count spat from the mouth over SPARK_SPREAD of the spit's Time, flying out at Speed and
--     slowing to rest over Life, shrinking, sin-faded, held in by their size.
--   The mask shrinks (to OUT_SHRINK) and fades over Out behind the bag; the panel shows under the bag over Reveal.
--
-- Closing (Raise; the panel fades over Vanish and hides at Hide):
--   The body (Body): its own art (Tile) over In (linear, at least FADE_TIME: it covers the panel's items), where it lies, as a grid of cells about JELLY_CELL across (at most
--     JELLY_MOST each way, one for a body of nothing), so it can wobble.
--   The hex (Hex): Count glyphs (a sheet of Frames, white, ADD, in Colors) set off from an ellipse Radius of the body's
--     half-diagonal out (held in the body grown by Margin by their size), one after another over GLYPH_STAGGER of Time,
--     spiralling ORBIT turns in to the body's middle by Time's end (smoothstep), shrinking, spinning Spin degrees a second,
--     fading in over FADE_TIME and out over the FADE_TIME before they meet. The body flashes toward the first of Colors as they meet.
--   The morph (Morph): from Time's start the body wobbles like jelly (its grid's corners pushed up to Wobble units each
--     its own way, out of phase, WOBBLE_RATE times a second), squashes over SQUASH_AT of Time to 1 - Squash of its height
--     on its bottom line, WIDEN wider about the frog's spot (To across from its inner side, on the bottom line), then
--     shrinks over SHRINK to the frog's rect there, darkening toward Color. As it ends the body fades out over FADE_TIME
--     (the swap) in a burst of green smoke (Smoke) and the frog fades in and pops up in its place.
--   The frog (Frog): a sheet of Frames poses facing left (sit, crouch, leap, land), Size tall, at most MaxShare of the
--     body's least side. It sits until SIT of Time, blinking once for Blink (its eyes shut: a gulp), then hops Hops times
--     toward the inner side, each hop HOP_GROW longer and a little higher (Height of the body's height at most, held
--     under the top): a crouch (squashed), a leap (stretched, in an arc), a landing on the bottom line (squashed), a puff
--     of smoke where it lands inside the body. Its hops share the way from the spot to where it has gone (its leading
--     edge, at its widest, on the body grown by Margin), the spot moved out (but kept in the body) to give the first
--     MIN_HOP of the frog; every hop but the last lands it whole inside the body, the last at least Margin long. On the
--     last it is whole to the top of its arc, then fades out by time, linear, all of it alike, by the time it lands
--     where it has gone (that half of its air at least FADE_TIME): it is never cut.
--   The smoke (Smoke): BURST of Count in the burst, the rest at the landings (LAND_PUFFS each), as the open's smoke.
--
-- A run keeps the theme's spec, its art and its colors as it began; the close draws at the panel's strength as it began.
-- ClearTime(phase) is when the phase's last part has gone by its numbers alone; a run lingers until its own clear time
-- (run.clear), which also covers whatever a speed bound drew out.
local hex = {}
ns.Hex = hex
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, hex)

hex.Random = math.random
hex.BUDGET = 0.95
-- A window a part lights or moves over is at least this long (shorter, it went from nothing to full in one frame).
hex.MIN_SPAN = 0.03
-- Every fade by time takes at least this long: linear, under 0.3 of a part's strength a frame at 30 frames a second.
hex.FADE_TIME = 0.12
-- Anything travelling to a target, across and down together, at most this many units a second (scaled).
hex.TRAVEL_SPEED = 5000
hex.MAX_SMOKE = 40
hex.MAX_SPARKS = 40
hex.MAX_GLYPHS = 24
hex.MAX_HOPS = 8
-- The mask's art: its face square, its jaw half as tall as wide, the jaw's top at JAW_AT of the face's height when shut
-- (its lip then on the mouth line, MOUTH).
hex.MOUTH = 150 / 256
hex.JAW_AT = 138 / 256
hex.JAW_TALL = 0.5
hex.MASK_SHARE = 0.6
hex.MAX_SWELL = 1.08
hex.SWELL_FROM = 0.2
-- A chomp is at least this share of an even one.
hex.CHOMP_LEAST = 0.75
hex.LIFT = 0.04
hex.SHAKE_RATE = 23
hex.EYE_FLARE = 0.25
hex.SPIT_OPEN = 0.3
hex.SPIT_WIDE = 0.25
hex.SPIT_FROM = 0.3
hex.SPIT_RISE = 0.7
hex.SPIT_LAG = 0.08
hex.SPIT_SMOKE = 0.6
hex.SPARK_SPREAD = 0.4
hex.SMOKE_MOST = 0.4
hex.OUT_SHRINK = 0.5
-- The close.
hex.JELLY_CELL = 80
hex.JELLY_MOST = 8
hex.WOBBLE_RATE = 6
hex.WOBBLE_IN = 0.12
hex.WOBBLE_CELL = 0.2
hex.SQUASH_AT = 0.25
hex.SHRINK = { 0.25, 0.5 }
hex.WIDEN = 0.25
hex.BULGE = 0.12
hex.PINCH = 0.3
hex.ORBIT = 0.35
hex.GLYPH_STAGGER = 0.15
hex.GLYPH_SHRINK = 0.5
hex.FLASH = 0.15
hex.FLASH_MIX = 0.6
hex.DARKEN = 0.6
hex.BURST = 2 / 3
hex.BURST_LEAD = 0.15
hex.LAND_PUFFS = 2
hex.FROG_SHARE = 0.35
hex.SIT = 0.25
hex.BLINK_AT = 0.3
hex.BLINK_DIP = 0.12
hex.CROUCH = 0.25
hex.AIR = 0.5
hex.HOP_GROW = 1.25
hex.CROUCH_DIP = 0.18
hex.STRETCH = 0.1
hex.LAND_DIP = 0.25
hex.LAND_BACK = 0.7
-- The frog at its widest and tallest, a share of its size (squashed on landing; stretched into a leap).
hex.FROG_WIDE = 1.2
hex.FROG_TALL = 1.1
hex.MIN_HOP = 0.5

hex.KEYS = { Open = true, Close = true }
hex.OPEN_KEYS = { Reveal = true, Away = true, Margin = true, Mask = true, Cackle = true, Spit = true, Smoke = true,
  Sparks = true }
hex.MASK_KEYS = { Texture = true, Jaw = true, Eyes = true, Color = true, EyeColor = true, Alpha = true,
  BlendMode = true, Size = true, MaxShare = true, Mouth = true, JawAt = true, In = true, Out = true }
hex.CACKLE_KEYS = { Time = true, Chomps = true, Open = true, Shake = true, Tilt = true }
hex.SPIT_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, Time = true,
  Overshoot = true, Open = true }
hex.SMOKE_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Life = true, Rise = true, Drift = true, Growth = true }
hex.SPARKS_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Life = true, Speed = true }
hex.CLOSE_KEYS = { Hide = true, Vanish = true, Margin = true, Body = true, Hex = true, Morph = true, Frog = true,
  Smoke = true }
hex.BODY_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, In = true }
hex.GLYPH_KEYS = { Texture = true, Frames = true, Colors = true, Alpha = true, BlendMode = true, Count = true,
  Size = true, Time = true, Spin = true, Radius = true }
hex.MORPH_KEYS = { Time = true, Squash = true, Wobble = true, Color = true, To = true }
hex.FROG_KEYS = { Texture = true, Frames = true, Color = true, Alpha = true, BlendMode = true, Size = true,
  MaxShare = true, Hops = true, Height = true, Time = true, Blink = true }

local GROWTH = 1.5
local RADIUS = 1.2

local N, SIZE, WINDOW, NAMES = "number", "size", "window", "names"
local SMOKE_KINDS = { Colors = NAMES, Alpha = N, Count = "count", Size = SIZE, Life = "life", Rise = "number?",
  Drift = "number?", Growth = "positive?" }
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Mask = "Open.Mask", Cackle = "Open.Cackle", Spit = "Open.Spit",
    Smoke = "Open.Smoke", Sparks = "Open.Sparks" }, kinds = { Reveal = WINDOW, Away = WINDOW, Margin = "nonnegative?" } },
  ["Open.Mask"] = { keys = "MASK_KEYS", kinds = { Jaw = "texture", Eyes = "texture", Alpha = N, Size = "positive",
    MaxShare = "most?", Mouth = "place?", JawAt = "place?", In = WINDOW, Out = WINDOW } },
  ["Open.Cackle"] = { keys = "CACKLE_KEYS", kinds = { Time = WINDOW, Chomps = "whole", Open = "share",
    Shake = "nonnegative?", Tilt = "nonnegative?" } },
  ["Open.Spit"] = { keys = "SPIT_KEYS", kinds = { Alpha = N, Tile = "positive?", Time = WINDOW, Overshoot = "share?",
    Open = "share?" } },
  ["Open.Smoke"] = { keys = "SMOKE_KEYS", kinds = SMOKE_KINDS },
  ["Open.Sparks"] = { keys = "SPARKS_KEYS", kinds = { Colors = NAMES, Alpha = N, Count = "count", Size = SIZE,
    Life = "life", Speed = SIZE } },
  Close = { keys = "CLOSE_KEYS", parts = { Body = "Close.Body", Hex = "Close.Hex", Morph = "Close.Morph",
    Frog = "Close.Frog", Smoke = "Close.Smoke" }, kinds = { Hide = N, Vanish = WINDOW, Margin = "nonnegative?" } },
  ["Close.Body"] = { keys = "BODY_KEYS", kinds = { Alpha = N, Tile = "positive?", In = WINDOW } },
  ["Close.Hex"] = { keys = "GLYPH_KEYS", kinds = { Frames = "whole?", Colors = NAMES, Alpha = N, Count = "count",
    Size = SIZE, Time = WINDOW, Spin = "number?", Radius = "positive?" } },
  ["Close.Morph"] = { keys = "MORPH_KEYS", kinds = { Time = WINDOW, Squash = "share?", Wobble = "nonnegative?",
    To = "place?" } },
  ["Close.Frog"] = { keys = "FROG_KEYS", kinds = { Frames = "whole?", Alpha = N, Size = "positive", MaxShare = "most?",
    Hops = "whole", Height = "most?", Time = WINDOW, Blink = "nonnegative?" } },
  ["Close.Smoke"] = { keys = "SMOKE_KEYS", kinds = SMOKE_KINDS },
}

local function add(list, path, needs)
  for _, need in ipairs(needs) do
    table.insert(list, { path .. "." .. need[1], need[2] })
  end
end

local NEEDS = { { "Open.Reveal", WINDOW }, { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW } }
add(NEEDS, "Open.Mask", { { "Texture", "texture" }, { "Jaw", "texture" }, { "Eyes", "texture" }, { "Size", "positive" },
  { "In", WINDOW }, { "Out", WINDOW } })
add(NEEDS, "Open.Cackle", { { "Time", WINDOW }, { "Chomps", "whole" }, { "Open", "share" } })
add(NEEDS, "Open.Spit", { { "Texture", "texture" }, { "Time", WINDOW } })
add(NEEDS, "Open.Smoke", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE }, { "Life", "life" } })
add(NEEDS, "Open.Sparks", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE }, { "Life", "life" },
  { "Speed", SIZE } })
add(NEEDS, "Close.Body", { { "Texture", "texture" }, { "In", WINDOW } })
add(NEEDS, "Close.Hex", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE }, { "Time", WINDOW } })
add(NEEDS, "Close.Morph", { { "Time", WINDOW } })
add(NEEDS, "Close.Frog", { { "Texture", "texture" }, { "Size", "positive" }, { "Hops", "whole" }, { "Time", WINDOW } })
add(NEEDS, "Close.Smoke", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE }, { "Life", "life" } })

local MESSAGES = {
  [N] = "a number",
  [SIZE] = "two numbers more than nothing, the first no larger",
  [WINDOW] = "two numbers from 0, the first earlier",
  [NAMES] = "palette names",
  share = "a share from 0, below 1",
  ["share?"] = "a share from 0, below 1",
  ["place?"] = "a share from 0 to 1",
  ["most?"] = "a share more than nothing, at most 1",
  count = "a whole number from 0",
  whole = "a whole number more than nothing",
  ["whole?"] = "a whole number more than nothing",
  positive = "more than nothing",
  ["positive?"] = "more than nothing",
  ["nonnegative?"] = "no less than nothing",
  ["number?"] = "a number",
  life = "more than nothing, or two numbers more than nothing, the first no larger",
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

local function share(v)
  return type(v) == "number" and v >= 0 and v < 1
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
  elseif kind == "life" then
    return (type(v) == "number" and v > 0) or (two and v[1] > 0 and v[1] <= v[2])
  elseif kind == "share" then
    return share(v)
  elseif kind == "share?" then
    return v == nil or share(v)
  elseif kind == "place?" then
    return v == nil or (type(v) == "number" and v >= 0 and v <= 1)
  elseif kind == "most?" then
    return v == nil or (type(v) == "number" and v > 0 and v <= 1)
  elseif kind == "count" then
    return count(v)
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

-- The longest and shortest a Life (a range, or one number) gives.
local function lifeMost(L)
  return type(L) == "table" and L[2] or L
end

local function lifeLeast(L)
  return type(L) == "table" and L[1] or L
end

-- The sum of the hops' shares (each HOP_GROW the one before's).
local function hopWeights(n)
  local sum, w = 0, 1
  for _ = 1, n do
    sum, w = sum + w, w * hex.HOP_GROW
  end
  return sum
end

-- Check returns what a Panel.Hex gets wrong, each as "Panel.Hex.<path>: problem" (unknown keys, non-tables, kinds, what
-- a run needs, parts without what they belong to; the open's Reveal by BUDGET, the cackle from the mask's In start and
-- done by the spit's start and long enough for its chomps, the spit from the mask's In end and the bag at rest by
-- Reveal's start, the mask's Out from the spit's start, Away from Reveal's end; the body up by Vanish's start, the hex
-- from before the morph and into it, the morph from Vanish's end, the frog from the morph's middle and long enough for
-- its hops, the panel gone by Hide; at most MAX_SMOKE, MAX_SPARKS, MAX_GLYPHS and MAX_HOPS; MIN_SPAN for every window
-- and life a part lights or moves over); empty for one with nothing wrong. Bad data is refused here rather than drawn
-- some way: the hooks turn themselves off for the session on any failure in a run. BetterBags' own Check
-- (SonataNext:Check, sonata/next.lua) walks every Texture, Color and Colors in the theme, Morph's Color included, but not
-- a mask's EyeColor, Jaw or Eyes: this one names those its theme lacks, as that one does ("no color named", "no texture
-- named"; a file by path or ID, or a color given outright, is what it is), against theme's Palette and Textures (the
-- theme in use, NextStyle's, when none is given).
---@param spec table
---@param theme? table
---@return string[]
function hex:Check(spec, theme)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Hex." .. path .. ": " .. text)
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
    return { "Panel.Hex: a table" }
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
    if ok(node, name, "life") and lifeLeast(node[name]) < self.MIN_SPAN - EPS then
      problem(path, "at least " .. self.MIN_SPAN .. " long")
    end
  end
  local function most(node, name, path, top)
    if ok(node, name, "count") and node[name] > top then
      problem(path, "at most " .. top)
    end
  end
  local function before(a, b)
    return a ~= nil and b ~= nil and a < b - EPS
  end

  local O = part(spec, "Open")
  local names = theme or style.Theme or {}
  local palette, textures = names.Palette or {}, names.Textures or {}
  local Mask = part(O, "Mask")
  if Mask ~= nil then
    if type(Mask.EyeColor) == "string" and palette[Mask.EyeColor] == nil then
      problem("Open.Mask.EyeColor", "no color named " .. Mask.EyeColor)
    end
    for _, key in ipairs({ "Jaw", "Eyes" }) do
      local v = Mask[key]
      if type(v) == "string" and textures[v] == nil and not v:find("[\\/]") then
        problem("Open.Mask." .. key, "no texture named " .. v)
      end
    end
  end
  if O and fits(WINDOW, O.Reveal) and O.Reveal[2] > self.BUDGET then
    problem("Open.Reveal", "ends by " .. self.BUDGET .. ", the second a bank waits for its panel")
  end
  local Mk, Ck, Sp, Sm, Sk = part(O, "Mask"), part(O, "Cackle"), part(O, "Spit"), part(O, "Smoke"), part(O, "Sparks")
  if (Mk or Ck or Sp or Sm or Sk) and not named["Open.Away"] and not fits(WINDOW, O.Away) then
    problem("Open.Away", MESSAGES[WINDOW])
  end
  needs(O, "Cackle", "Mask", "Open.Cackle", "it is the mask's laugh")
  needs(O, "Spit", "Mask", "Open.Spit", "the mask spits the bag")
  needs(O, "Smoke", "Mask", "Open.Smoke", "it billows from the mask")
  needs(O, "Sparks", "Spit", "Open.Sparks", "they are spat with the bag")
  local reveal = O and fits(WINDOW, O.Reveal) and O.Reveal or nil
  local In = ok(Mk, "In", WINDOW) and Mk.In or nil
  local Out = ok(Mk, "Out", WINDOW) and Mk.Out or nil
  local cackle = ok(Ck, "Time", WINDOW) and Ck.Time or nil
  local spit = ok(Sp, "Time", WINDOW) and Sp.Time or nil
  long(Mk, "In", "Open.Mask.In")
  long(Mk, "Out", "Open.Mask.Out")
  long(Ck, "Time", "Open.Cackle.Time")
  if cackle and ok(Ck, "Chomps", "whole") then
    local least = Ck.Chomps * 2 * self.MIN_SPAN / self.CHOMP_LEAST
    if span(cackle) < least - EPS then
      problem("Open.Cackle.Time", string.format("at least %.3f long for its Chomps", least))
    end
  end
  if cackle and In and before(cackle[1], In[1]) then
    problem("Open.Cackle.Time", "from the mask's In start")
  end
  if cackle and spit and before(spit[1], cackle[2]) then
    problem("Open.Cackle.Time", "done by the spit's start")
  end
  long(Sp, "Time", "Open.Spit.Time")
  if spit and In and before(spit[1], In[2]) then
    problem("Open.Spit.Time", "from the mask's In end")
  end
  if spit and reveal and before(reveal[1], spit[2]) then
    problem("Open.Spit.Time", "at rest by Reveal's start")
  end
  if Out and spit and before(Out[1], spit[1]) then
    problem("Open.Mask.Out", "from the spit's start")
  elseif Out and In and before(Out[1], In[2]) then
    problem("Open.Mask.Out", "from its In end")
  end
  short(Sm, "Life", "Open.Smoke.Life")
  short(Sk, "Life", "Open.Sparks.Life")
  most(Sm, "Count", "Open.Smoke.Count", self.MAX_SMOKE)
  most(Sk, "Count", "Open.Sparks.Count", self.MAX_SPARKS)
  if reveal and fits(WINDOW, O.Away) and O.Away[1] < reveal[2] - EPS then
    problem("Open.Away", "from no earlier than Reveal's end")
  end
  -- The panel's title, buttons and items come out from under the bag over Away: over FADE_TIME (it may run past
  -- BUDGET: the bag lingers), as the body covers them over In.
  long(O, "Away", "Open.Away", self.FADE_TIME)

  local C = part(spec, "Close")
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide + EPS then
    problem("Close.Vanish", "ends by Hide")
  end
  needs(C, "Body", "Morph", "Close.Body", "it is hexed")
  needs(C, "Hex", "Body", "Close.Hex", "it hexes the body")
  needs(C, "Morph", "Body", "Close.Morph", "the body morphs")
  needs(C, "Frog", "Morph", "Close.Frog", "the body morphs into it")
  needs(C, "Smoke", "Morph", "Close.Smoke", "it hides the morph's swap")
  local Bd, Hx, Mp, Fg, Cs = part(C, "Body"), part(C, "Hex"), part(C, "Morph"), part(C, "Frog"), part(C, "Smoke")
  local vanish = C and fits(WINDOW, C.Vanish) and C.Vanish or nil
  local morph = ok(Mp, "Time", WINDOW) and Mp.Time or nil
  long(Bd, "In", "Close.Body.In", self.FADE_TIME)
  if ok(Bd, "In", WINDOW) and vanish and Bd.In[2] > vanish[1] + EPS then
    problem("Close.Body.In", "up by Vanish's start")
  end
  long(Hx, "Time", "Close.Hex.Time")
  if ok(Hx, "Time", WINDOW) and morph then
    if Hx.Time[1] > morph[1] - EPS then
      problem("Close.Hex.Time", "from before the morph")
    elseif Hx.Time[2] < morph[1] + EPS then
      problem("Close.Hex.Time", "into the morph")
    end
  end
  -- The squash and the shrink each at least MIN_SPAN.
  long(Mp, "Time", "Close.Morph.Time", self.MIN_SPAN / math.min(self.SQUASH_AT, self.SHRINK[2] - self.SHRINK[1]))
  if morph and vanish and before(morph[1], vanish[2]) then
    problem("Close.Morph.Time", "from Vanish's end")
  end
  long(Fg, "Time", "Close.Frog.Time")
  if ok(Fg, "Time", WINDOW) then
    if morph and before(Fg.Time[1], (morph[1] + morph[2]) / 2) then
      problem("Close.Frog.Time", "from the morph's middle")
    end
    if ok(Fg, "Hops", "whole") and Fg.Hops <= self.MAX_HOPS then
      -- The first hop's crouch at least MIN_SPAN.
      local least = self.MIN_SPAN / self.CROUCH * hopWeights(Fg.Hops) / (1 - self.SIT)
      if span(Fg.Time) < least - EPS then
        problem("Close.Frog.Time", string.format("at least %.3f long for its Hops", least))
      end
    end
  end
  if ok(Fg, "Blink", "positive") and Fg.Blink < self.MIN_SPAN - EPS then
    problem("Close.Frog.Blink", "at least " .. self.MIN_SPAN .. " long")
  end
  most(Fg, "Hops", "Close.Frog.Hops", self.MAX_HOPS)
  most(Hx, "Count", "Close.Hex.Count", self.MAX_GLYPHS)
  most(Cs, "Count", "Close.Smoke.Count", self.MAX_SMOKE)
  short(Cs, "Life", "Close.Smoke.Life")
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4

---@class NextHexRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesHexRun')
end

function hex:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function hex:Spec()
  return style.Theme.Panel.Hex or nil
end

function hex:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function hex:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

function hex:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function hex:OpenTime()
  return self:OpenLock()
end

function hex:CloseTime()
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
    local Mk, Ck, Sp, Sm, Sk = O.Mask, O.Cackle, O.Spit, O.Smoke, O.Sparks
    if Mk ~= nil then
      last(O.Away[2])
      last(Mk.Out[2])
      local born = Mk.In[2]
      if Ck ~= nil then born = math.max(born, Ck.Time[2]) end
      if Sp ~= nil then
        last(Sp.Time[2])
        born = math.max(born, Sp.Time[2])
        if Sk ~= nil then last(Sp.Time[2] + lifeMost(Sk.Life)) end
      end
      if Sm ~= nil then last(born + lifeMost(Sm.Life)) end
    end
    return clear
  end
  last(O.Hide)
  local Hx, Mp, Fg, Sm = O.Hex, O.Morph, O.Frog, O.Smoke
  if O.Body ~= nil and Mp ~= nil then
    last(Mp.Time[2])
    if Hx ~= nil then last(Hx.Time[2]) end
    if Fg ~= nil then last(Fg.Time[2]) end
    if Sm ~= nil then last(math.max(Mp.Time[2], Fg and Fg.Time[2] or 0) + lifeMost(Sm.Life)) end
  end
  return clear
end

function hex:ClearTime(phase)
  return clearOf(self:Spec(), phase)
end

function hex:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(47)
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
  return range[1] + (range[2] - range[1]) * hex.Random()
end

local function smoothstep(e0, e1, x)
  local t = clamp((x - e0) / (e1 - e0), 0, 1)
  return t * t * (3 - 2 * t)
end

-- ramp is a linear fade from a to b (a window of nothing steps at a).
local function ramp(a, b, x)
  if b - a <= 0 then
    return x >= a and 1 or 0
  end
  return clamp((x - a) / (b - a), 0, 1)
end

local function outBack(x)
  local c1 = 1.70158
  return 1 + (c1 + 1) * (x - 1) ^ 3 + c1 * (x - 1) ^ 2
end

local function lifeOf(L)
  if type(L) == "table" then
    return between(L)
  end
  return L * (0.8 + 0.2 * hex.Random())
end

local function mix(a, b, k)
  return { a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k, a[3] + (b[3] - a[3]) * k, a[4] }
end

-- take hands out a pooled texture with nothing left of its last run: no gradient (SetVertexColor replaces one, as the
-- client does: warcraft.wiki.gg Region:SetVertexColor; BetterBags' mock likewise), the whole of its art, its corners
-- where its rect puts them, hidden.
local function take(drawLayer, sublevel)
  local t = table.remove(hex.pool)
  if t == nil then
    local layer = hex:Layer()
    t = layer:CreateTexture(nil, "ARTWORK")
    t:SetPoint("BOTTOMLEFT", layer, "BOTTOMLEFT", 0, 0)
    t:SetSize(1, 1)
    t:SetSnapToPixelGrid(false)
    t:SetTexelSnappingBias(0)
  end
  t:SetVertexColor(1, 1, 1, 1)
  t:SetTexCoord(0, 0, 0, 1, 1, 0, 1, 1)
  for k = 1, 4 do
    t:SetVertexOffset(k, 0, 0)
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

-- paint gives a texture its art (the part's Texture, or art in its place) and blend mode (the part's, else blend) and
-- returns its color, read now (colorName names one in place of the part's Color). Art that tiles repeats both ways;
-- everything else clamps (both set every time: a pooled texture keeps nothing).
local function paint(t, spec, blend, colorName, tiled, art)
  local wrap = tiled and "REPEAT" or "CLAMP"
  t:SetTexture(style:TexturePath(art or spec.Texture), wrap, wrap)
  t:SetBlendMode(spec.BlendMode or blend)
  return { style:RGBA(colorName or spec.Color or "White", spec.Alpha) }
end

local function tint(t, c, strength)
  t:SetVertexColor(c[1], c[2], c[3], c[4] * strength)
end

-- Draw layers (ARTWORK sublevels), back to front.
local LAYERS = { face = 1, jaw = 2, eyes = 3, bag = 4, smoke = 5, spark = 6,
  cell = 0, frog = 2, puff = 4, glyph = 5 }

function hex:Begin(panel, phase)
  local S = self:Spec()
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    bottom = top - height, right = left + width, margin = (S[phase].Margin or 0) * scale,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, clear = clearOf(S, phase), elapsed = 0,
    puffs = {}, sparks = {}, chomps = {}, cells = {}, glyphs = {}, hops = {}, taken = {},
    -- The panel's strength as it begins: a panel closed part shown is hexed at that strength.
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
  run.ground = run.bottom
  run.least = math.max(0, math.min(width, height))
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
-- body's, so a mirrored panel's art is the right way round and the pieces hand over to the fill seamlessly. A body
-- of nothing takes a share of 0.
function runProto:art(x, y, tile)
  local fl, ft = self.fillLeft or self.bodyLeft, self.fillTop or self.bodyTop
  local fromLeft = (self.mirrored and 2 * self.axis - x or x) - fl
  local across, down = tile or self.w, tile or self.h
  return across > 0 and fromLeft / across or 0, down > 0 and (ft - y) / down or 0
end

-- makePuff makes a smoke puff (its colors cycled by i), born at born from x0, y0, heading dx, dy (a unit), size times
-- its own size.
function runProto:makePuff(Sm, i, born, x0, y0, dx, dy, size)
  local names = Sm.Colors or { "White" }
  local t = self:take(self.phase == "Open" and LAYERS.smoke or LAYERS.puff)
  local p = { texture = t, color = paint(t, Sm, "BLEND", names[(i - 1) % #names + 1]), born = born, x0 = x0, y0 = y0,
    dx = dx, dy = dy, size = between(Sm.Size) * self.s * (size or 1), life = lifeOf(Sm.Life),
    turn = 2 * math.pi * hex.Random(), spin = (hex.Random() - 0.5) * 2 }
  table.insert(self.puffs, p)
  self.clear = math.max(self.clear, p.born + p.life)
  return p
end

local function heading(a)
  return math.cos(a), math.sin(a)
end

-- The mask's state at time t: where its pivot (the middle of its box, its jaw at its widest) is, its scale, how far
-- its jaw has dropped (units, unscaled), its lean (radians), its strength and its eyes'.
function runProto:jawAt(t)
  local O = self.timing
  local j = 0
  for _, c in ipairs(self.chomps) do
    if t > c.a and t < c.b then
      local x = (t - c.a) / (c.b - c.a)
      j = O.Cackle.Open * c.amp * math.sin(math.pi * x ^ 1.4) ^ 2
    end
  end
  if O.Spit ~= nil then
    local S0 = O.Spit.Time[1]
    j = j + self.spitOpen * smoothstep(S0, S0 + hex.SPIT_WIDE * span(O.Spit.Time), t)
  end
  return j
end

-- laughAt returns which chomp is under way at t and how far into its laugh (0 to 1), and how the cackle has died away.
function runProto:laughAt(t)
  local Ck = self.timing.Cackle
  if Ck == nil or t <= Ck.Time[1] or t >= Ck.Time[2] then
    return nil, 0, 0
  end
  local decay = 1 - smoothstep(Ck.Time[1], Ck.Time[2], t)
  for i, c in ipairs(self.chomps) do
    if t > c.a and t < c.b then
      return i, c.amp * math.sin(math.pi * ((t - c.a) / (c.b - c.a)) ^ 1.4) ^ 2, decay
    end
  end
  return nil, 0, decay
end

function runProto:maskAt(t)
  local Mk, Ck = self.timing.Mask, self.timing.Cackle
  local s = self.s
  local x = ramp(Mk.In[1], Mk.In[2], t)
  local scale = hex.SWELL_FROM + (1 - hex.SWELL_FROM) * outBack(x)
  local out = ramp(Mk.Out[1], Mk.Out[2], t)
  scale = scale * (1 - hex.OUT_SHRINK * out)
  local alpha = x * (1 - out)
  local i, laugh, decay = self:laughAt(t)
  local tilt, shake, lift = 0, 0, 0
  local eyes = self:eyesAt(t)
  if Ck ~= nil then
    local dir = i and (i % 2 == 1 and 1 or -1) or 0
    tilt = math.rad(Ck.Tilt or 0) * decay * laugh * dir
    shake = (Ck.Shake or 0) * s * decay * (0.5 + 0.5 * laugh) * math.sin(2 * math.pi * hex.SHAKE_RATE * t)
    lift = hex.LIFT * self.ms * laugh * decay
    -- Dimmer between laughs, flaring with each (over the cackle's own swell, so it fades in and out with it).
    local env = math.sin(math.pi * clamp((t - Ck.Time[1]) / span(Ck.Time), 0, 1))
    eyes = eyes * (1 - hex.EYE_FLARE * env * (1 - laugh))
  end
  return { x = self.cx + shake, y = self.cy + lift, scale = scale, drop = self:jawAt(t) * self.ms, tilt = tilt,
    alpha = alpha, eyes = eyes, shake = math.abs(shake) }
end

-- eyesAt returns how far the eyes have lit at t: from half way through In, over FADE_TIME.
function runProto:eyesAt(t)
  local In = self.timing.Mask.In
  local from = (In[1] + In[2]) / 2
  return ramp(from, from + hex.FADE_TIME, t)
end

-- faceTop returns where the face's top is at t (unturned), from the mask's state.
local function faceTop(run, m)
  return m.y + run.tall * run.ms * m.scale / 2
end

-- mouthY returns where the gap of the mouth opened for the spit is at t: half way down it (unturned).
function runProto:mouthY(t)
  local m = self:maskAt(t)
  return faceTop(self, m) - self.ms * m.scale * (self.mouth + self.spitOpen / 2)
end

-- spitAt returns the spit's growth across and down at t (0 at the mouth, 1 at rest, past 1 overshooting).
function runProto:spitAt(t)
  local sp = self.spit
  local function g(u)
    local A, o = hex.SPIT_RISE, sp.over
    if u <= 0 then
      return 0
    elseif u < A then
      return (1 + o) * smoothstep(0, 1, u / A)
    end
    return 1 + o * (1 - smoothstep(A, 1, u))
  end
  local u = (t - sp.t0) / sp.time
  return g(u), g((u - hex.SPIT_LAG) / (1 - hex.SPIT_LAG))
end

-- bagRect returns the spat bag's rect at t (unmirrored).
function runProto:bagRect(t)
  local sp = self.spit
  local gx, gy = self:spitAt(t)
  local hx = sp.sw / 2 + (self.w / 2 - sp.sw / 2) * gx
  local hy = sp.sh / 2 + (self.h / 2 - sp.sh / 2) * gy
  local my = sp.my + (self.cy - sp.my) * math.min(gy, 1)
  return self.cx - hx, self.cx + hx, my - hy, my + hy
end

function runProto:beginOpen()
  local O = self.timing
  local Mk, Ck, Sp, Sm, Sk = O.Mask, O.Cackle, O.Spit, O.Smoke, O.Sparks
  if Mk == nil then
    return
  end
  local s = self.s
  self.mouth = Mk.Mouth or hex.MOUTH
  self.jawTop = Mk.JawAt or hex.JAW_AT
  self.spitOpen = Sp ~= nil and (Sp.Open or hex.SPIT_OPEN) or 0
  local widest = math.max(self.spitOpen, Ck and Ck.Open or 0)
  -- Its height (a share of its width), the jaw at its widest; held, turned, swelled, lifted and shaken, in the body grown
  -- by Margin: the half diagonal of its box, round its pivot.
  self.tall = math.max(1, self.jawTop + hex.JAW_TALL + widest)
  local reach = math.sqrt(0.25 + (self.tall / 2) ^ 2) * hex.MAX_SWELL + hex.LIFT
  local room = math.max(0, self.least / 2 + self.margin - (Ck and Ck.Shake or 0) * s)
  self.ms = math.max(0, math.min(Mk.Size * s, (Mk.MaxShare or hex.MASK_SHARE) * self.least, room / reach))
  self.mask = { face = self:take(LAYERS.face), jaw = self:take(LAYERS.jaw), eyes = self:take(LAYERS.eyes) }
  self.faceColor = paint(self.mask.face, Mk, "BLEND")
  paint(self.mask.jaw, Mk, "BLEND", nil, false, Mk.Jaw)
  self.eyeColor = paint(self.mask.eyes, { BlendMode = "ADD", Color = Mk.EyeColor, Alpha = Mk.Alpha }, "ADD", nil, false,
    Mk.Eyes)
  -- The chomps: each its own seeded share of the cackle, CHOMP_LEAST to 1 of an even one, and strength.
  if Ck ~= nil then
    local weights, sum = {}, 0
    for i = 1, Ck.Chomps do
      weights[i] = hex.CHOMP_LEAST + (1 - hex.CHOMP_LEAST) * hex.Random()
      sum = sum + weights[i]
    end
    local a = Ck.Time[1]
    for i = 1, Ck.Chomps do
      local b = i == Ck.Chomps and Ck.Time[2] or a + span(Ck.Time) * weights[i] / sum
      table.insert(self.chomps, { a = a, b = b, amp = 0.8 + 0.2 * hex.Random() })
      a = b
    end
  end
  if Sp ~= nil then
    local S0 = Sp.Time[1]
    -- The rect it grows from: the body's shape, SPIT_FROM of the mask's size at most.
    local k = (self.w > 0 and self.h > 0) and math.min(hex.SPIT_FROM * self.ms / self.w, hex.SPIT_FROM * self.ms / self.h,
      1) or 0
    local sp = { t0 = S0, sw = self.w * k, sh = self.h * k }
    self.spit = sp
    sp.my = self:mouthY(S0)
    -- The overshoot past the body at most Margin either way.
    local ex, ey = (self.w - sp.sw) / 2, (self.h - sp.sh) / 2
    local o = Sp.Overshoot or 0
    if ex > EPS then o = math.min(o, self.margin / ex) end
    if ey > EPS then o = math.min(o, self.margin / ey) end
    sp.over = o
    -- Drawn out when its corners would go faster than TRAVEL_SPEED (the steepest smoothstep is 1.5): a corner goes
    -- across by its growth across and down by its growth down and its middle's way, at most as fast as the lagging
    -- height grows.
    local far = math.sqrt(ex * ex + (math.abs(self.cy - sp.my) + ey) ^ 2)
    sp.time = math.max(span(Sp.Time), far * (1 + o) * 1.5 / (hex.SPIT_RISE * (1 - hex.SPIT_LAG) * hex.TRAVEL_SPEED * s))
    self.spitEnd = S0 + sp.time
    self.clear = math.max(self.clear, self.spitEnd)
    self.bag = self:take(LAYERS.bag)
    self.bagColor = paint(self.bag, Sp, "BLEND", nil, true)
  end
  if Sm ~= nil then
    local n = Sm.Count
    local around = math.floor(n / 5)
    local laughs = math.min(#self.chomps, n - around)
    for i = 1, n do
      local p
      if i <= around then
        local a = 2 * math.pi * hex.Random()
        local dx, dy = heading(a)
        self:makePuff(Sm, i, Mk.In[1] + span(Mk.In) * hex.Random(), self.cx + dx * self.ms * 0.4,
          self.cy + dy * self.ms * 0.4, dx, dy)
      elseif i <= around + laughs then
        local c = self.chomps[i - around]
        local born = c.a + (c.b - c.a) * 0.6
        local side = (i - around) % 2 == 1 and -1 or 1
        local dx, dy = heading(math.pi / 2 + side * (0.5 + 0.6 * hex.Random()))
        p = self:makePuff(Sm, i, born, self.cx, self:mouthY(born), dx, dy, 0.55)
        p.laugh = true
      elseif Sp ~= nil and i % 2 == 0 then
        -- Billowing off the bag's edges as it bursts out, heading out from it.
        local born = Sp.Time[1] + span(Sp.Time) * hex.SPIT_RISE * (0.15 + 0.85 * hex.Random())
        local l, r, b, tp = self:bagRect(born)
        local side, along = math.floor(hex.Random() * 4), hex.Random()
        local x, y, dx, dy
        if side < 2 then
          x, y, dx, dy = side == 0 and l or r, b + (tp - b) * along, side == 0 and -1 or 1, 0.3
        else
          x, y, dx, dy = l + (r - l) * along, side == 2 and b or tp, 0.3 * (along - 0.5), side == 2 and -0.6 or 1
        end
        local n2 = math.sqrt(dx * dx + dy * dy)
        self:makePuff(Sm, i, born, x, y, dx / n2, dy / n2, 0.8)
      else
        -- A gust out of the mouth as it spits.
        local born = (Sp and Sp.Time[1] or Mk.In[2]) + (Sp and span(Sp.Time) * hex.SPIT_SMOKE or 0) * hex.Random()
        local dx, dy = heading(math.pi / 2 + (hex.Random() - 0.5) * 2 * math.pi * 0.85)
        self:makePuff(Sm, i, born, self.cx + (hex.Random() - 0.5) * self.ms * 0.3, self:mouthY(born), dx, dy)
      end
    end
  end
  if Sk ~= nil and Sp ~= nil then
    local names = Sk.Colors or { "White" }
    for i = 1, Sk.Count do
      local t = self:take(LAYERS.spark)
      local born = Sp.Time[1] + span(Sp.Time) * hex.SPARK_SPREAD * hex.Random()
      local dx, dy = heading(math.pi / 2 + (hex.Random() - 0.5) * 2 * math.pi * 0.8)
      local p = { texture = t, color = paint(t, Sk, "ADD", names[(i - 1) % #names + 1]), born = born, x0 = self.cx,
        y0 = self:mouthY(born), dx = dx, dy = dy, v = between(Sk.Speed) * s, size = between(Sk.Size) * s,
        life = lifeOf(Sk.Life), turn = 2 * math.pi * hex.Random() }
      table.insert(self.sparks, p)
      self.clear = math.max(self.clear, p.born + p.life)
    end
  end
end

-- squashed returns the body's rect squashed by v (0 to 1) toward the frog's spot: its height to 1 - Squash on its bottom
-- line, WIDEN wider about the spot, kept in the body grown by Margin.
function runProto:squashed(v)
  local Mp = self.timing.Morph
  local k = (Mp.Squash or 0) * v
  local wide = 1 + hex.WIDEN * k
  local l = math.max(self.xl, self.spot.x - (self.spot.x - self.bodyLeft) * wide)
  local r = math.min(self.xr, self.spot.x + (self.right - self.spot.x) * wide)
  return l, r, self.ground, self.ground + self.h * (1 - k)
end

-- morphRect returns the body's rect at t (unmirrored, without its wobble): squashed, then shrunk to the frog's rect.
function runProto:morphRect(t)
  local m = self.morph
  local l, r, b, tp = self:squashed(smoothstep(m.t0, m.squashEnd, t))
  local q = smoothstep(m.shrinkFrom, m.shrinkEnd, t)
  local f = self.fs / 2
  return l + (self.spot.x - f - l) * q, r + (self.spot.x + f - r) * q, b, tp + (self.ground + self.fs - tp) * q
end

-- wobbleAt returns how far the jelly pushes the vertex share nx across and ny down at t; with no share, the body's four
-- corners' pushes (UL, LL, UR, LR).
function runProto:wobbleAt(t, nx, ny, cell)
  if nx == nil then
    return { { self:wobbleAt(t, 0, 0) }, { self:wobbleAt(t, 0, 1) }, { self:wobbleAt(t, 1, 0) },
      { self:wobbleAt(t, 1, 1) } }
  end
  local m = self.morph
  -- Never more than WOBBLE_CELL of a cell, so no cell folds over.
  local most = (self.timing.Morph.Wobble or 0) * self.s
  if cell ~= nil then
    most = math.min(most, hex.WOBBLE_CELL * cell)
  end
  local amp = most * smoothstep(m.t0, m.t0 + m.wobbleIn, t) * (1 - smoothstep(m.shrinkFrom, m.shrinkEnd, t))
  if amp <= 0 then
    return 0, 0
  end
  local w = 2 * math.pi * hex.WOBBLE_RATE * (t - m.t0)
  return amp * math.sin(w + 2 * math.pi * (0.7 * ny + 0.35 * nx)),
    amp * math.sin(1.3 * w + 2 * math.pi * (0.6 * nx - 0.4 * ny) + 1)
end

-- shapeAt returns how far the jelly's shape moves the vertex share nx across and ny down of a rect w x h at t: its
-- sides bulging out at half height as it squashes (BULGE of its half width), its corners pinched in toward its middle as
-- it squashes and shrinks (PINCH), so it rounds into a blob rather than a box closing.
function runProto:shapeAt(t, nx, ny, w, h)
  local m = self.morph
  local v = smoothstep(m.t0, m.squashEnd, t) * (1 - smoothstep(m.shrinkFrom, m.shrinkEnd, t))
  local rho = smoothstep(m.t0, m.shrinkEnd, t)
  local sx, sy = 2 * nx - 1, 1 - 2 * ny
  local k = hex.PINCH * rho * math.abs(sx) * math.abs(sy)
  return sx * w / 2 * (hex.BULGE * v * math.sin(math.pi * ny) - k), -sy * h / 2 * k
end

-- glyphAt returns where a glyph is at t (unmirrored), its half size, its strength (of its own alpha) and its turn.
function runProto:glyphAt(g, t)
  local p = smoothstep(g.t0, g.t1, t)
  local r = 1 - p
  local th = g.theta + 2 * math.pi * hex.ORBIT * p
  local half = g.half * (hex.GLYPH_SHRINK + (1 - hex.GLYPH_SHRINK) * r)
  -- In over FADE_TIME, out over the FADE_TIME it takes to meet (by time: by its way, it went out in a frame).
  local a = math.min(ramp(g.t0, g.t0 + hex.FADE_TIME, t), 1 - ramp(g.t1 - hex.FADE_TIME, g.t1, t))
  return self.cx + self.ex * r * math.cos(th), self.cy + self.ey * r * math.sin(th), half, a,
    g.turn + math.rad(self.timing.Hex.Spin or 0) * (t - g.t0)
end

-- frogAt returns the frog at t (unmirrored): its middle across and its feet, its pose (1 sit, 2 crouch, 3 leap, 4
-- land), its squash across and down, how far it has appeared and its pop.
function runProto:frogAt(t)
  local f = { x = self.spot.x, y = self.ground, frame = 1, sx = 1, sy = 1, appear = 0, scale = 1 }
  if self.frogIn == nil then
    return f
  end
  f.appear = ramp(self.frogIn, self.frogIn + hex.FADE_TIME, t)
  f.scale = 0.6 + 0.4 * outBack(ramp(self.frogIn, self.frogIn + 1.5 * hex.FADE_TIME, t))
  if self.blink ~= nil and t > self.blink and t < self.blink + self.blinkTime then
    f.sy = 1 - hex.BLINK_DIP * math.sin(math.pi * (t - self.blink) / self.blinkTime) ^ 2
  end
  for _, h in ipairs(self.hops) do
    if t >= h.t0 then
      f.x = h.x0
      if t < h.up then
        local c = (t - h.t0) / (h.up - h.t0)
        f.frame = 2
        f.sy = 1 - hex.CROUCH_DIP * smoothstep(0, 0.8, c) + (hex.CROUCH_DIP + hex.STRETCH) * smoothstep(0.8, 1, c)
      elseif t < h.land then
        local a = (t - h.up) / (h.land - h.up)
        f.frame = 3
        f.x = h.x0 + (h.x1 - h.x0) * a
        f.y = self.ground + 4 * h.height * a * (1 - a)
        f.sy = 1 + hex.STRETCH * (1 - smoothstep(0, 0.4, a))
      else
        local l = (t - h.land) / (h.t1 - h.land)
        f.x = h.x1
        f.frame = l < hex.LAND_BACK and 4 or 1
        f.sy = 1 - hex.LAND_DIP * math.sin(math.pi * math.min(1, l / hex.LAND_BACK))
      end
    end
  end
  f.sx = f.sy < 1 and 1 + (1 - f.sy) * 0.8 or 1 - (f.sy - 1) * 0.5
  return f
end

function runProto:beginClose()
  local C = self.timing
  local Bd, Hx, Mp, Fg, Sm = C.Body, C.Hex, C.Morph, C.Frog, C.Smoke
  local s = self.s
  if Bd == nil or Mp == nil then
    return
  end
  -- The frog: Size, at most MaxShare of the least side, its widest and tallest inside the body grown by Margin.
  self.fs = 0
  if Fg ~= nil then
    self.fs = math.max(0, math.min(Fg.Size * s, (Fg.MaxShare or hex.FROG_SHARE) * self.least,
      (self.h + self.margin) / hex.FROG_TALL, (self.w + 2 * self.margin) / hex.FROG_WIDE))
  end
  local half = self.fs * hex.FROG_WIDE / 2
  -- Where it has gone: its middle as its leading edge, at its widest, reaches the body grown by Margin.
  self.gone = self.xl + half
  local sx = self.bodyLeft + (Mp.To or 0.5) * self.w
  if Fg ~= nil then
    -- Room for its hops, the first MIN_HOP of the frog (To near the inner side left none: it hopped straight up, the
    -- second review); but kept in the body, MIN_HOP giving way on a narrow one (a 12-wide body's frog sat past it).
    sx = math.max(sx, self.gone + hopWeights(Fg.Hops) * hex.MIN_HOP * self.fs)
  end
  local lo, hi = self.bodyLeft + half, self.right - half
  self.spot = { x = hi >= lo and clamp(sx, lo, hi) or self.cx, y = self.ground }
  -- The jelly: cells about JELLY_CELL across, at most JELLY_MOST each way, one for a body of nothing.
  local cols, rows = 1, 1
  if self.w > 0 and self.h > 0 then
    local size = hex.JELLY_CELL * s
    cols = clamp(math.floor(self.w / size + 0.5), 1, hex.JELLY_MOST)
    rows = clamp(math.floor(self.h / size + 0.5), 1, hex.JELLY_MOST)
  end
  self.cols, self.rows = cols, rows
  for j = 1, rows do
    for i = 1, cols do
      local t = self:take(LAYERS.cell)
      table.insert(self.cells, { texture = t, color = paint(t, Bd, "BLEND", nil, true), i = i, j = j })
    end
  end
  -- The morph's times: the squash, then the shrink, each drawn out when its corners would go faster than TRAVEL_SPEED.
  local M0, Ms = Mp.Time[1], span(Mp.Time)
  local m = { t0 = M0, wobbleIn = hex.WOBBLE_IN * Ms }
  self.morph = m
  local most = hex.TRAVEL_SPEED * s
  -- The shape's bulge and pinch move its corners a little more, at most BULGE and PINCH of the rect's half sides.
  local function far(a, b)
    local d = 0
    for _, k in ipairs({ { 1, 3 }, { 1, 4 }, { 2, 3 }, { 2, 4 } }) do
      d = math.max(d, math.sqrt((a[k[1]] - b[k[1]]) ^ 2 + (a[k[2]] - b[k[2]]) ^ 2))
    end
    return d * (1 + hex.BULGE + hex.PINCH)
  end
  local rest = { self.bodyLeft, self.right, self.ground, self.bodyTop }
  local squashed = { self:squashed(1) }
  local frog = { self.spot.x - self.fs / 2, self.spot.x + self.fs / 2, self.ground, self.ground + self.fs }
  m.squashEnd = M0 + math.max(hex.SQUASH_AT * Ms, far(rest, squashed) * 1.5 / most)
  m.shrinkFrom = math.max(M0 + hex.SHRINK[1] * Ms, m.squashEnd)
  m.shrinkEnd = m.shrinkFrom + math.max((hex.SHRINK[2] - hex.SHRINK[1]) * Ms, far(squashed, frog) * 1.5 / most)
  -- The swap: the body out over FADE_TIME as it reaches the frog's rect, the frog in from half way through it.
  self.swap = { m.shrinkEnd - hex.FADE_TIME, m.shrinkEnd }
  self.clear = math.max(self.clear, m.shrinkEnd)
  local flash = Hx and Hx.Colors and Hx.Colors[1]
  self.flashColor = flash and { style:RGBA(flash) } or nil
  self.darkColor = Mp.Color and { style:RGBA(Mp.Color) } or self.flashColor
  if Hx ~= nil then
    -- Their ellipse: Radius of the half-diagonal, held in the body grown by Margin by their size.
    local gh = math.min(Hx.Size[2] * s / 2, (self.least / 2 + self.margin) / math.sqrt(2))
    local diag = math.sqrt(self.w * self.w + self.h * self.h) / 2 * (Hx.Radius or RADIUS)
    self.ex = clamp(diag, 0, math.max(0, self.w / 2 + self.margin - gh * math.sqrt(2)))
    self.ey = clamp(diag, 0, math.max(0, self.h / 2 + self.margin - gh * math.sqrt(2)))
    local names = Hx.Colors or { "White" }
    local frames = Hx.Frames or 1
    local H0, H1 = Hx.Time[1], Hx.Time[2]
    -- Their path at most this long a share of the way (dr and r dtheta together), steepest at 1.5 of its average.
    local path = math.max(self.ex, self.ey) * math.sqrt(1 + (2 * math.pi * hex.ORBIT) ^ 2) * 1.5 / most
    for i = 1, Hx.Count do
      local t = self:take(LAYERS.glyph)
      local t0 = H0 + hex.GLYPH_STAGGER * span(Hx.Time) * (Hx.Count > 1 and (i - 1) / (Hx.Count - 1) or 0)
      local g = { texture = t, color = paint(t, Hx, "ADD", names[(i - 1) % #names + 1]), t0 = t0,
        t1 = t0 + math.max(H1 - t0, path), theta = 2 * math.pi * ((i - 1) / Hx.Count + 0.1 * hex.Random()),
        half = math.min(between(Hx.Size) * s / 2, gh), turn = 2 * math.pi * hex.Random(), frame = (i - 1) % frames,
        frames = frames }
      table.insert(self.glyphs, g)
      self.clear = math.max(self.clear, g.t1)
    end
  end
  if Fg ~= nil then
    self.frog = { parts = { self:take(LAYERS.frog) } }
    self.frog.color = paint(self.frog.parts[1], Fg, "BLEND")
    self.frogIn = self.swap[1] + hex.FADE_TIME / 2
    local F0, Fs = Fg.Time[1], span(Fg.Time)
    -- It sits, blinks, then hops.
    local sitFrom = math.max(F0, self.frogIn + 1.5 * hex.FADE_TIME)
    self.blinkTime = math.min(Fg.Blink or 0, hex.SIT * Fs * (1 - hex.BLINK_AT))
    local hopFrom = math.max(F0 + hex.SIT * Fs, sitFrom + self.blinkTime / (1 - hex.BLINK_AT))
    if self.blinkTime > 0 then
      self.blink = sitFrom + (hopFrom - sitFrom - self.blinkTime) * hex.BLINK_AT
    end
    local x = self.spot.x
    local sum = hopWeights(Fg.Hops)
    local w, at = 1, hopFrom
    local room = math.max(0, self.yt - self.ground - self.fs * hex.FROG_TALL)
    -- The hops share the way from the spot to where it has gone (GONE), each HOP_GROW the one before; every hop but the
    -- last lands it whole inside the body: the last is at least Margin long, the others drawn in together where it
    -- must be longer (so it stays the longest). Its last hop ends where it has gone, faded out by time from the top of
    -- its arc (below): it is never cut, and whole until it leaves. (Faded by a cut at the edge of the body grown by
    -- Margin, narrow for its speed, a point of it dropped half its strength in a frame: the third review.)
    local way = math.max(0, self.spot.x - self.gone)
    local lens, ww = {}, 1
    for k = 1, Fg.Hops do
      lens[k] = way * ww / sum
      ww = ww * hex.HOP_GROW
    end
    local least = math.min(way, self.margin)
    if lens[Fg.Hops] < least then
      local others = way - lens[Fg.Hops]
      for k = 1, Fg.Hops - 1 do lens[k] = others > 0 and lens[k] * (way - least) / others or 0 end
      lens[Fg.Hops] = least
    end
    for k = 1, Fg.Hops do
      local len = lens[k]
      local tall = math.min((Fg.Height or 0.25) * self.h * (0.8 + 0.2 * k / Fg.Hops), room)
      -- Its air time no shorter than keeps it under TRAVEL_SPEED, across and up together, at take off.
      local d = math.max(Fs * (1 - hex.SIT) * w / sum, math.sqrt(len * len + 16 * tall * tall) / (hex.AIR * most))
      if k == Fg.Hops then
        -- The last: from the top of its arc to where it has gone at least FADE_TIME.
        d = math.max(d, 2 * hex.FADE_TIME / hex.AIR)
      end
      local h = { t0 = at, up = at + hex.CROUCH * d, land = at + (hex.CROUCH + hex.AIR) * d, t1 = at + d, x0 = x,
        x1 = x - len, height = tall }
      table.insert(self.hops, h)
      x, at, w = h.x1, h.t1, w * hex.HOP_GROW
    end
    -- It leaves on its last hop: whole to the top of its arc, then faded out by time, linear, the whole frog alike, by
    -- the time it lands where it has gone (at least FADE_TIME). (Faded from take off it dissolved rising, and keyed to
    -- the body's edge a small bag's frog dissolved before its last hop: the reviews.)
    local last = self.hops[#self.hops]
    self.leaveAt = (last.up + last.land) / 2
    self.leaveEnd = last.land
    self.frogEnd = last.land
    self.clear = math.max(self.clear, at)
  end
  if Sm ~= nil then
    local landings = {}
    for i, h in ipairs(self.hops) do
      if i < #self.hops and h.x1 - self.fs / 2 >= self.bodyLeft then
        table.insert(landings, h)
      end
    end
    local atLand = math.min(math.floor(Sm.Count / 3), hex.LAND_PUFFS * #landings)
    for i = 1, Sm.Count do
      local p
      if i <= Sm.Count - atLand then
        -- The burst round the spot as the body shrinks into it, hiding the swap.
        local born = self.swap[1] - hex.BURST_LEAD + (hex.BURST_LEAD + hex.FADE_TIME / 2) * hex.Random()
        local dx, dy = heading(math.pi / 2 + (hex.Random() - 0.5) * 2 * math.pi * 0.75)
        -- Over the shrinking blob, round the frog's rect and half again.
        local spread = 1.5 * self.fs
        self:makePuff(Sm, i, born, self.spot.x + dx * spread * 0.5 * hex.Random(),
          self.ground + self.fs / 2 + math.abs(dy) * spread * 0.5 * hex.Random(), dx, dy, 1.4)
      else
        local k = i - (Sm.Count - atLand)
        local h = landings[(k - 1) % #landings + 1]
        local side = k % 2 == 1 and -1 or 1
        p = self:makePuff(Sm, i, h.land, h.x1 + side * self.fs * 0.3, self.ground + self.fs * 0.2, side, 0.25, 0.55)
        p.landing = true
      end
    end
  end
end

-- windings returns the signed doubled areas of the two triangles the client draws of a quad (UL LL UR, LR UR LL).
local function windings(a, b, c, d)
  return (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x), (c.x - d.x) * (b.y - d.y) - (c.y - d.y) * (b.x - d.x)
end

-- quad draws a texture with its corners UL a, LL b, UR c, LR d (mirrored). A quad with a corner across the diagonal the
-- client splits it along is named round by one, split along its other diagonal (Chisel's review); then it is turned
-- over when both triangles come out the wrong way round.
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

-- turned draws a box from x0 to x1 and y0 to y1 turned by ang about px, py, its art from u0 to u1 across and v0 to v1
-- down.
function runProto:turned(t, x0, x1, y0, y1, px, py, ang, u0, u1, v0, v1)
  local c, s = math.cos(ang), math.sin(ang)
  local function at(x, y, u, v)
    local dx, dy = x - px, y - py
    return { x = px + dx * c - dy * s, y = py + dx * s + dy * c, u = u, v = v }
  end
  self:quad(t, at(x0, y1, u0, v0), at(x0, y0, u0, v1), at(x1, y1, u1, v0), at(x1, y0, u1, v1))
end

-- cropped draws a box cut to the rect from l to r and b to tp, its art cut with it (never squeezed); false, hidden, when
-- nothing of it is inside.
function runProto:cropped(t, x0, x1, y0, y1, u0, u1, v0, v1, l, r, b, tp)
  local cx0, cx1, cy0, cy1 = math.max(x0, l), math.min(x1, r), math.max(y0, b), math.min(y1, tp)
  if cx1 - cx0 <= 1e-9 or cy1 - cy0 <= 1e-9 then
    t:Hide()
    return false
  end
  local function u(x) return u0 + (u1 - u0) * (x - x0) / (x1 - x0) end
  local function v(y) return v0 + (v1 - v0) * (y1 - y) / (y1 - y0) end
  self:turned(t, cx0, cx1, cy0, cy1, 0, 0, 0, u(cx0), u(cx1), v(cy1), v(cy0))
  return true
end

-- hold keeps a part at x, y, ex and ey its half extents, inside the rect from l to r and b to tp (by its size: never
-- faded against a side, Chisel's lesson).
local function hold(x, y, ex, ey, l, r, b, tp)
  return clamp(x, l + ex, math.max(l + ex, r - ex)), clamp(y, b + ey, math.max(b + ey, tp - ey))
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

-- drawPuffs draws smoke: swelling to Growth, rising and drifting out its own way (outQuad), turning, sin-faded, kept in
-- the body grown by Margin by its size, no more than largest across.
function runProto:drawPuffs(Sm, t, strength, largest)
  local s = self.s
  local growth = Sm.Growth or GROWTH
  local most = math.max(0, largest / 2)
  for _, p in ipairs(self.puffs) do
    local f = (t - p.born) / p.life
    if f <= 0 or f >= 1 then
      p.texture:Hide()
    else
      local k = 1 - (1 - f) ^ 2
      local half = math.min(p.size * (1 + (growth - 1) * k) / 2, most)
      local reach = half * math.sqrt(2)
      local x, y = hold(p.x0 + p.dx * (Sm.Drift or 0) * s * k, p.y0 + p.dy * (Sm.Drift or 0) * s * k
        + (Sm.Rise or 0) * s * k, reach, reach, self.xl, self.xr, self.yb, self.yt)
      local a = math.sin(math.pi * f) * strength
      if a <= 0 or half <= 0 then
        p.texture:Hide()
      else
        self:turned(p.texture, x - half, x + half, y - half, y + half, x, y, p.turn + p.spin * f, 0, 1, 0, 1)
        tint(p.texture, p.color, a)
      end
    end
  end
end

function runProto:drawMask(t)
  local m = self:maskAt(t)
  local parts = self.mask
  if self.ms <= 0 or m.alpha <= 0 then
    for _, part in pairs(parts) do part:Hide() end
    return
  end
  local size = self.ms * m.scale
  local top = faceTop(self, m)
  local x0, x1 = m.x - size / 2, m.x + size / 2
  self:turned(parts.face, x0, x1, top - size, top, m.x, m.y, m.tilt, 0, 1, 0, 1)
  tint(parts.face, self.faceColor, m.alpha)
  self:turned(parts.eyes, x0, x1, top - size, top, m.x, m.y, m.tilt, 0, 1, 0, 1)
  tint(parts.eyes, self.eyeColor, m.alpha * m.eyes)
  local jt = top - (self.jawTop + m.drop / self.ms) * size
  self:turned(parts.jaw, x0, x1, jt - hex.JAW_TALL * size, jt, m.x, m.y, m.tilt, 0, 1, 0, 1)
  tint(parts.jaw, self.faceColor, m.alpha)
end

function runProto:drawBag(t)
  local O = self.timing
  local Sp = O.Spit
  local a = ramp(Sp.Time[1], Sp.Time[1] + hex.FADE_TIME, t) * (1 - ramp(O.Away[1], O.Away[2], t))
  local l, r, b, tp = self:bagRect(t)
  if a <= 0 or r - l <= 1e-9 or tp - b <= 1e-9 then
    self.bag:Hide()
    return
  end
  -- Its art where it lies at rest, carried as it grows (so at rest it is what the panel shows).
  local tile = Sp.Tile and Sp.Tile * self.s
  local u0, v0 = self:art(self.bodyLeft, self.bodyTop, tile)
  local u1, v1 = self:art(self.right, self.bottom, tile)
  self:quad(self.bag, { x = l, y = tp, u = u0, v = v0 }, { x = l, y = b, u = u0, v = v1 },
    { x = r, y = tp, u = u1, v = v0 }, { x = r, y = b, u = u1, v = v1 })
  tint(self.bag, self.bagColor, a)
end

function runProto:drawSparks(t)
  -- No larger than fits the body grown by Margin, turned.
  local most = math.min(self.xr - self.xl, self.yt - self.yb) / (2 * math.sqrt(2))
  for _, p in ipairs(self.sparks) do
    local f = (t - p.born) / p.life
    if f <= 0 or f >= 1 then
      p.texture:Hide()
    else
      -- Flying out at its speed, slowing to rest over its life.
      local d = p.v * p.life * (f - f * f / 2)
      local half = math.min(p.size / 2 * (1 - 0.4 * f), most)
      local reach = half * math.sqrt(2)
      local x, y = hold(p.x0 + p.dx * d, p.y0 + p.dy * d, reach, reach, self.xl, self.xr, self.yb, self.yt)
      local a = math.sin(math.pi * f)
      if a <= 0 or half <= 0 then
        p.texture:Hide()
      else
        self:turned(p.texture, x - half, x + half, y - half, y + half, x, y, p.turn + 3 * f, 0, 1, 0, 1)
        tint(p.texture, p.color, a)
      end
    end
  end
end

function runProto:drawOpen(t)
  local O = self.timing
  if O.Mask == nil then
    return
  end
  self:drawMask(t)
  if O.Spit ~= nil then
    self:drawBag(t)
    self:drawSparks(t)
  end
  if O.Smoke ~= nil then
    -- No more than SMOKE_MOST of the body's least side across (a small bag's smoke hid it whole as it showed).
    self:drawPuffs(O.Smoke, t, 1, math.min((self.xr - self.xl) / math.sqrt(2), (self.yt - self.yb) / math.sqrt(2),
      hex.SMOKE_MOST * self.least))
  end
end

-- bodyColor returns the hexed body's color at t: flashing toward the glyphs' first color as they meet, darkening toward
-- Morph's Color as it shrinks.
function runProto:bodyColor(c, t)
  local C = self.timing
  if self.flashColor ~= nil then
    local H1 = C.Hex.Time[2]
    local F = math.max(2 * hex.MIN_SPAN, hex.FLASH * span(C.Hex.Time))
    local k = smoothstep(H1 - F, H1, t) * (1 - smoothstep(H1, H1 + F, t))
    c = mix(c, self.flashColor, hex.FLASH_MIX * k)
  end
  if self.darkColor ~= nil then
    c = mix(c, self.darkColor, hex.DARKEN * smoothstep(self.morph.t0, self.morph.shrinkEnd, t))
  end
  return c
end

function runProto:drawCells(t)
  local Bd = self.timing.Body
  local a = ramp(Bd.In[1], Bd.In[2], t) * (1 - ramp(self.swap[1], self.swap[2], t)) * self.strength
  if a <= 0 then
    for _, c in ipairs(self.cells) do c.texture:Hide() end
    return
  end
  local l, r, b, tp = self:morphRect(t)
  local tile = Bd.Tile and Bd.Tile * self.s
  local cols, rows = self.cols, self.rows
  local cell = math.min((r - l) / cols, (tp - b) / rows)
  local verts = {}
  for j = 0, rows do
    verts[j] = {}
    for i = 0, cols do
      local nx, ny = i / cols, j / rows
      local ox, oy = self:wobbleAt(t, nx, ny, cell)
      local sx, sy = self:shapeAt(t, nx, ny, r - l, tp - b)
      local x = clamp(l + (r - l) * nx + ox + sx, self.xl, self.xr)
      local y = clamp(tp - (tp - b) * ny + oy + sy, self.yb, self.yt)
      local u, v = self:art(self.bodyLeft + self.w * nx, self.bodyTop - self.h * ny, tile)
      verts[j][i] = { x = x, y = y, u = u, v = v }
    end
  end
  for _, c in ipairs(self.cells) do
    local i, j = c.i, c.j
    self:quad(c.texture, verts[j - 1][i - 1], verts[j][i - 1], verts[j - 1][i], verts[j][i])
    tint(c.texture, self:bodyColor(c.color, t), a)
  end
end

function runProto:drawGlyphs(t)
  for _, g in ipairs(self.glyphs) do
    local x, y, half, a, turn = self:glyphAt(g, t)
    a = a * self.strength
    if a <= 0 or half <= 0 then
      g.texture:Hide()
    else
      local reach = half * math.sqrt(2)
      x, y = hold(x, y, reach, reach, self.xl, self.xr, self.yb, self.yt)
      self:turned(g.texture, x - half, x + half, y - half, y + half, x, y, turn, g.frame / g.frames,
        (g.frame + 1) / g.frames, 0, 1)
      tint(g.texture, g.color, a)
    end
  end
end

-- drawFrog draws the frog, one quad, the whole of it at one strength: it fades in as it appears and out by time on
-- its last hop, never cut (its hops end where it has gone, inside the body grown by Margin); cropped to that all the
-- same, its art with it.
function runProto:drawFrog(t)
  local Fg = self.timing.Frog
  local part = self.frog.parts[1]
  local f = self:frogAt(t)
  local a = f.appear * self.strength * (1 - ramp(self.leaveAt, self.leaveEnd, t))
  if a <= 0 or self.fs <= 0 or t >= self.frogEnd then
    part:Hide()
    return
  end
  local hw, tall = self.fs * f.sx * f.scale / 2, self.fs * f.sy * f.scale
  local frames = Fg.Frames or 4
  local fr = math.min(f.frame, frames)
  if self:cropped(part, f.x - hw, f.x + hw, f.y, f.y + tall, (fr - 1) / frames, fr / frames, 0, 1, self.xl, self.xr,
    self.yb, self.yt) then
    tint(part, self.frog.color, a)
  end
end

function runProto:drawClose(t)
  local C = self.timing
  if C.Body == nil or C.Morph == nil then
    return
  end
  self:drawCells(t)
  if C.Hex ~= nil then
    self:drawGlyphs(t)
  end
  if C.Frog ~= nil then
    self:drawFrog(t)
  end
  if C.Smoke ~= nil then
    self:drawPuffs(C.Smoke, t, self.strength, math.min(self.xr - self.xl, self.yt - self.yb) / 2)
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
  hex.living[self] = true
  local driver = hex:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      hex:Step(elapsed)
    end)
  end
end

function hex:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

hex.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = hex.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function hex:Step(elapsed)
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
  hex.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(hex.pool, t)
  end
  self.mask, self.bag, self.frog = nil, nil, nil
  self.puffs, self.sparks, self.cells, self.glyphs, self.taken = {}, {}, {}, {}, {}
end

hex:Init()
