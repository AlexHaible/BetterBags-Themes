local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no war drum then, and HeraldHooks, finding no engine, leaves every panel
-- alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Wardrum opens a Next panel as war drums beat it into place, shaking it, while timber beams slam onto its edges and
-- iron spikes slam out of them; and closes it as a giant axe cleaves it in half (Panel.Wardrum; the Races - Orc theme).
-- The sibling of Herald.lua ... Sunfire.lua: the same contract, driven by HeraldHooks, the same means (pooled 1 x 1 quads
-- on its own layer over every panel, their corners moved with SetVertexOffset).
--
-- Unlike its siblings, its parts may reach Margin (each phase's own, scaled) past the body on every side: the body's
-- overshoot and shake, the beams' throw, the spikes, the axe, the falling halves. Every one is held in by it however the
-- data asks; small parts that travel (dust, sparks, chips) are held inside the body itself (`held`).
--
-- Opening (Unfold): on each of Beats (Strengths, as many) the drum strikes:
--   The body (Body): its own art over it as one quad, laid where it lies at rest and scaled with it, unseen before the
--     first beat and in over Snap after it. Before beat k it holds pose k - 1, at beat k it snaps (outBack over Snap) to
--     pose k, its size 1 - (1 - Scale) * (1 - k / n) of the body's about its middle (pose 0 is Scale). The overshoot is
--     held to Margin. After each beat it shakes Shake * the beat's strength, (1 - u)^2 dying over Decay, Rate swings a
--     second from nothing, across on odd beats and up on even ones, held to Margin. Faded over Away.
--   The beams (Beams): four timber beams Width wide (at most half the posed body), in Order = { INNER, OUTER, TOP,
--     BOTTOM } each on its beat, slammed in over Snap (outBack, so a little past and back) from Throw outside its edge
--     (held to Margin) to lie inside the posed body along it; the top and bottom the body's width, the sides between them.
--     Art along each (v, Tile a repeat) from its start (top, inner end), across it from its edge (u 0 there). In over the
--     snap, faded over Away. They follow the body's pose: they are its frame.
--   The spikes (Spikes): round(edge / Spacing) - 1 per edge (at least one), evenly at i / (n + 1) of the posed edge, none
--     at the corners, pointing out of it, Width wide (at most a gap). On beat Beat each shoots out, the middle of each edge
--     first and its ends Stagger later (by distance from the middle): from nothing to Length + Overshoot over Snap
--     (outCubic), back to Length over the next Snap (smoothstep), in over the first half of the shoot; only its tip shows
--     while it comes out (v from 0, the tip, to its length over Length). Over Away they draw back in and fade. Held to
--     Margin.
--   The shocks (Shock): on each beat a ring from the body's middle, growing (outQuad) to Size * the beat's strength (at
--     most the body grown by Margin) over Time, in over its first tenth, fading as (1 - u).
--   The dust (Dust): on each beat round(Count * strength) puffs born along the bottom at random, each rising Rise and
--     drifting Drift away from the body's middle (outQuad) over Life, growing from half its size, sin-faded.
--   The panel shows under all of it over Reveal (smoothstep), from the last beat.
--
-- Closing (Raise; the panel fades over Vanish and hides at Hide, by the strike):
--   The split (Split): over In the body's own art (where it lies, Tile) as Rows rows of two pieces, left and right of a
--     jagged cut down its middle: each row's ends Jag at most off the middle at random (none at the top, where the axe
--     strikes; at most nine tenths of half the body), shared by both pieces.
--   The axe (Axe): Size across (at most what keeps its swing inside Margin sideways, below), drawn as it strikes (haft to the file's
--     top, the head at its bottom, its edge down). Over Swing it turns about its pivot, the haft's end, Size above the
--     top middle, from Arc degrees toward the outer side to upright (the angle Arc * (1 - u^2): quicker into the
--     strike), its edge's middle striking the top middle at Swing's end; then over Cut it is driven straight down the cut
--     to Through of the height (smoothstep). In over the first fifth of Swing, out over the last third of Cut. The
--     pivot is not held in Margin: with a Margin below Size it could not strike from above. The axe is cut instead: only
--     the length of it, up its own axis from the edge, that keeps every corner inside the body grown by Margin is drawn,
--     its art cut to match (v), never squeezed; it comes in as its edge comes inside, over AXE_IN units or AXE_IN_SHARE of
--     its size, the longer (faded by what showed, cut to a sliver or swung past level, it popped on at full strength).
--     It is never cut down a side: its size is at most (half the body + Margin - the shake) over the
--     most its edge's far corner reaches out from the middle on the swing, |sin| + |cos| / 2 of the angle (the square
--     root of 1.25 from atan(2), 63.4 degrees, on); cut down a side while nearly upright, its middle jumped many units a
--     frame. So only the top of the body grown by Margin cuts it: a Margin of about Size shows its whole swing.
--   Its trail (Axe.Trail): a ribbon of Segments quads along the way the edge went over the last Lag seconds (no further
--     back than Swing's start), Width wide at the head tapering to nothing, added, its art from the head back; its
--     points held in by half its width, its strength the axe's and how much of the axe shows.
--   The cut opens as the axe goes down: a row the edge has passed (smoothstep over the row) parts by OPEN of Gap each
--     way; rows below it stay whole. Over Fall (smoothstep e) each half moves away from the cut to Gap, sinks Drop, and
--     turns outward Tilt degrees about its bottom middle; a row the axe never reached (Through under 1, or no axe) parts
--     with them from nothing (max of the two). Gap and Drop are at most Margin, and Tilt is cut at Begin to what the
--     body grown by Margin leaves at the full gap and drop (none when Drop is Margin: the outer bottom corner sinks as the
--     half turns); each half is then held in by moving it back, frame by frame. Faded over the last half of Fall.
--   The gash (Gash): a glowing line Width wide along the cut from the top to the axe's edge, midway between the pieces,
--     added, its art tiling down it every 8 widths; faded over Fall. A quad a row, every row shown from the strike at no
--     length until the edge reaches it (one shown as the edge came in was already units long, at full strength).
--   Sparks (Sparks): at the strike from just under the top middle (held in: born straddling the top, one was born
--     faded), flying out to either side and down (from level to 65 degrees below; one thrown up was held at the top
--     and never seen) at Speed, falling under Gravity, living 0.6 to 1 of Life, in over a tenth of it, out over its second
--     half, added.
--   Chips (Chips): timber splinters born through Cut at the axe's edge on the cut, flying out sideways and up to 72
--     degrees up, falling, turning Spin degrees a second either way, as the sparks fade.
--   The shake (Shake): from the strike the pieces and the axe shake Amount, (1 - u)^2 dying over Decay, across at Rate
--     swings a second and up half as far at one and a half times it.
--
-- Defaults (design.md gave sparks and chips only a count): Sparks Size { 4, 8 }, Life 0.5, Speed { 80, 220 }, Gravity
-- 500; Chips Size { 8, 16 }, Life 0.6, Speed { 60, 160 }, Gravity 600, Spin 360; Trail Width a quarter of the axe, Lag
-- 0.08, Segments 8; Shake Decay 0.25, Rate 20; Body Scale 1, Decay 0.2; Axe Through 1, Arc 60; Beams Tile 8 widths.
-- A run keeps the theme's spec, its art and its colors as it began; the close draws at the panel's strength as it began.
-- A panel on the left of the screen draws everything mirrored about the middle of its body, the art of what tiles the
-- body kept the right way round.
-- The body's art tiles from where the panel's own fill starts (its top left, panel:FillRect(): past a docked body's
-- screen edge), else the body's, as the fill tiles it, so the pieces hand over to the panel with no jump on the bank.
local wardrum = {}
ns.Wardrum = wardrum
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, wardrum)

wardrum.Random = math.random
wardrum.BUDGET = 0.95
-- A window a part lights or moves over is at least this long (shorter, it went from nothing to full in one frame).
wardrum.MIN_SPAN = 0.03
-- Against a side it may not leave by, a small part fades over at least this many units as its leading edge nears it.
wardrum.FADE = 12
-- The share of Gap a row parts by as the axe's edge passes it, before the halves fall.
wardrum.OPEN = 0.2
-- The axe comes in by how much of it shows over this many units (cut at Margin, it would pop on as a sliver).
wardrum.AXE_IN = 20
wardrum.AXE_IN_SHARE = 0.25

wardrum.KEYS = { Open = true, Close = true }
wardrum.OPEN_KEYS = { Reveal = true, Away = true, Margin = true, Beats = true, Strengths = true, Snap = true, Body = true,
  Beams = true, Spikes = true, Shock = true, Dust = true }
wardrum.BODY_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, Scale = true,
  Shake = true, Decay = true, Rate = true }
wardrum.BEAMS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Width = true, Tile = true,
  Order = true, Throw = true }
wardrum.SPIKES_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Spacing = true, Length = true,
  Width = true, Beat = true, Overshoot = true, Stagger = true }
wardrum.SHOCK_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Time = true }
wardrum.DUST_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Life = true, Rise = true, Drift = true }
wardrum.CLOSE_KEYS = { Hide = true, Vanish = true, Margin = true, Split = true, Axe = true, Gash = true, Sparks = true,
  Chips = true, Shake = true }
wardrum.SPLIT_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, In = true, Rows = true,
  Jag = true, Fall = true, Gap = true, Drop = true, Tilt = true }
wardrum.AXE_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Swing = true, Cut = true,
  Through = true, Arc = true, Trail = true }
wardrum.TRAIL_KEYS = { Texture = true, Color = true, Alpha = true, Width = true, Lag = true, Segments = true }
wardrum.GASH_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Width = true }
wardrum.SPARKS_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Life = true, Speed = true, Gravity = true }
wardrum.CHIPS_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Life = true, Speed = true, Gravity = true, Spin = true }
wardrum.SHAKE_KEYS = { Amount = true, Decay = true, Rate = true }

local SPARKS = { Size = { 4, 8 }, Life = 0.5, Speed = { 80, 220 }, Gravity = 500 }
local CHIPS = { Size = { 8, 16 }, Life = 0.6, Speed = { 60, 160 }, Gravity = 600, Spin = 360 }

local N, SIZE, WINDOW, NAMES = "number", "size", "window", "names"
local MOTE_KINDS = { Colors = NAMES, Alpha = N, Count = "whole", Size = SIZE, Life = "positive?", Speed = "range?",
  Gravity = "number?", Spin = "number?" }
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Body = "Open.Body", Beams = "Open.Beams", Spikes = "Open.Spikes",
    Shock = "Open.Shock", Dust = "Open.Dust" }, kinds = { Reveal = WINDOW, Away = WINDOW, Margin = "nonnegative?",
    Beats = "times", Strengths = "strengths", Snap = "positive" } },
  ["Open.Body"] = { keys = "BODY_KEYS", kinds = { Alpha = N, Tile = "positive?", Scale = "share?", Shake = "nonnegative?",
    Decay = "positive?", Rate = "nonnegative?" } },
  ["Open.Beams"] = { keys = "BEAMS_KEYS", kinds = { Alpha = N, Width = "positive", Tile = "positive?", Order = "order",
    Throw = "nonnegative?" } },
  ["Open.Spikes"] = { keys = "SPIKES_KEYS", kinds = { Alpha = N, Spacing = "positive", Length = "positive",
    Width = "positive", Beat = "whole", Overshoot = "nonnegative?", Stagger = "nonnegative?" } },
  ["Open.Shock"] = { keys = "SHOCK_KEYS", kinds = { Alpha = N, Size = "positive", Time = "positive" } },
  ["Open.Dust"] = { keys = "DUST_KEYS", kinds = { Colors = NAMES, Alpha = N, Count = "whole", Size = SIZE,
    Life = "positive", Rise = "number?", Drift = "number?" } },
  Close = { keys = "CLOSE_KEYS", parts = { Split = "Close.Split", Axe = "Close.Axe", Gash = "Close.Gash",
    Sparks = "Close.Sparks", Chips = "Close.Chips", Shake = "Close.Shake" }, kinds = { Hide = N, Vanish = WINDOW,
    Margin = "nonnegative?" } },
  ["Close.Split"] = { keys = "SPLIT_KEYS", kinds = { Alpha = N, Tile = "positive?", In = WINDOW, Rows = "whole",
    Jag = "nonnegative?", Fall = WINDOW, Gap = "nonnegative?", Drop = "nonnegative?", Tilt = "tilt?" } },
  ["Close.Axe"] = { keys = "AXE_KEYS", parts = { Trail = "Close.Axe.Trail" }, kinds = { Alpha = N, Size = "positive",
    Swing = WINDOW, Cut = "positive", Through = "share?", Arc = "number?" } },
  ["Close.Axe.Trail"] = { keys = "TRAIL_KEYS", kinds = { Color = "name?", Alpha = N, Width = "positive?",
    Lag = "positive?", Segments = "whole?" } },
  ["Close.Gash"] = { keys = "GASH_KEYS", kinds = { Alpha = N, Width = "positive" } },
  ["Close.Sparks"] = { keys = "SPARKS_KEYS", kinds = MOTE_KINDS },
  ["Close.Chips"] = { keys = "CHIPS_KEYS", kinds = MOTE_KINDS },
  ["Close.Shake"] = { keys = "SHAKE_KEYS", kinds = { Amount = "nonnegative?", Decay = "positive?",
    Rate = "nonnegative?" } },
}

local function add(list, path, needs)
  for _, need in ipairs(needs) do
    table.insert(list, { path .. "." .. need[1], need[2] })
  end
end

local NEEDS = { { "Open.Reveal", WINDOW }, { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW } }
add(NEEDS, "Open.Body", { { "Texture", "texture" } })
add(NEEDS, "Open.Beams", { { "Texture", "texture" }, { "Width", "positive" }, { "Order", "order" } })
add(NEEDS, "Open.Spikes", { { "Texture", "texture" }, { "Spacing", "positive" }, { "Length", "positive" },
  { "Width", "positive" }, { "Beat", "whole" } })
add(NEEDS, "Open.Shock", { { "Texture", "texture" }, { "Size", "positive" }, { "Time", "positive" } })
add(NEEDS, "Open.Dust", { { "Texture", "texture" }, { "Count", "whole" }, { "Size", SIZE }, { "Life", "positive" } })
add(NEEDS, "Close.Split", { { "Texture", "texture" }, { "In", WINDOW }, { "Rows", "whole" }, { "Fall", WINDOW } })
add(NEEDS, "Close.Axe", { { "Texture", "texture" }, { "Size", "positive" }, { "Swing", WINDOW }, { "Cut", "positive" } })
add(NEEDS, "Close.Axe.Trail", { { "Texture", "texture" } })
add(NEEDS, "Close.Gash", { { "Texture", "texture" }, { "Width", "positive" } })
add(NEEDS, "Close.Sparks", { { "Texture", "texture" }, { "Count", "whole" } })
add(NEEDS, "Close.Chips", { { "Texture", "texture" }, { "Count", "whole" } })

local MESSAGES = {
  [N] = "a number",
  [SIZE] = "two numbers more than nothing, the first no larger",
  [WINDOW] = "two numbers from 0, the first earlier",
  [NAMES] = "palette names",
  times = "times from 0, each later than the one before",
  strengths = "shares from 0 to 1",
  order = "four beats by number",
  ["range?"] = "two numbers from 0, the first no larger",
  ["share?"] = "a share more than nothing, up to 1",
  ["tilt?"] = "degrees from 0 to 45",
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

-- list returns whether v is a list of at least one number, each finite and passing each(x, i).
local function list(v, each)
  if type(v) ~= "table" or #v == 0 then
    return false
  end
  for i, x in ipairs(v) do
    if type(x) ~= "number" or not finite(x) or not each(x, i) then
      return false
    end
  end
  return true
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
  elseif kind == "times" then
    return list(v, function(x, i) return (i == 1 and x >= 0) or (i > 1 and x > v[i - 1]) end)
  elseif kind == "strengths" then
    return list(v, function(x) return x >= 0 and x <= 1 end)
  elseif kind == "order" then
    return type(v) == "table" and #v == 4 and whole(v[1]) and whole(v[2]) and whole(v[3]) and whole(v[4])
  elseif kind == "range?" then
    return v == nil or (two and v[1] >= 0 and v[1] <= v[2])
  elseif kind == "share?" then
    return v == nil or (type(v) == "number" and v > 0 and v <= 1)
  elseif kind == "tilt?" then
    return v == nil or (type(v) == "number" and v >= 0 and v <= 45)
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

-- Check returns what a Panel.Wardrum gets wrong, each as "Panel.Wardrum.<path>: problem" (unknown keys, non-tables,
-- kinds, what a run needs, parts without what they belong to, the open's Reveal by BUDGET and from the last beat, every
-- beat snapped by Reveal's start, the spikes settled by Away's start and the shocks and dust gone by Away's end, what
-- reaches past the body within Margin, the split over the panel before it fades, the panel gone by the strike and the
-- halves falling after it, MIN_SPAN for the windows a part lights or moves over); empty for one with nothing wrong. Bad
-- data is refused here rather than drawn some way: the hooks turn themselves off for the session on any failure in a
-- run. BetterBags' own Check walks Texture and Color names, not the Colors lists or the trail's Color:
-- tools/spec/wardrum_spec.lua resolves every shipped theme's.
---@param spec table
---@return string[]
function wardrum:Check(spec)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Wardrum." .. path .. ": " .. text)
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
    return { "Panel.Wardrum: a table" }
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
  local function long(node, name, path)
    if ok(node, name, WINDOW) and span(node[name]) < self.MIN_SPAN - EPS then
      problem(path, "at least " .. self.MIN_SPAN .. " long")
    end
  end
  local function short(node, name, path)
    if ok(node, name, "positive") and node[name] < self.MIN_SPAN - EPS then
      problem(path, "at least " .. self.MIN_SPAN .. " long")
    end
  end
  local function within(node, name, margin, path, text)
    if ok(node, name, "positive") and node[name] > margin + EPS then
      problem(path, text or "within Margin")
    end
  end

  local O = part(spec, "Open")
  if O and fits(WINDOW, O.Reveal) and O.Reveal[2] > self.BUDGET then
    problem("Open.Reveal", "ends by " .. self.BUDGET .. ", the second a bank waits for its panel")
  end
  local Bd, Bm, Sp, Sh, Du = part(O, "Body"), part(O, "Beams"), part(O, "Spikes"), part(O, "Shock"), part(O, "Dust")
  local any = Bd or Bm or Sp or Sh or Du
  if any then
    for _, need in ipairs({ { "Beats", "times" }, { "Strengths", "strengths" }, { "Snap", "positive" },
      { "Away", WINDOW } }) do
      if not named["Open." .. need[1]] and not fits(need[2], O[need[1]]) then
        problem("Open." .. need[1], MESSAGES[need[2]])
      end
    end
  end
  local beats = O and fits("times", O.Beats) and O.Beats or nil
  local n = beats and #beats or 0
  local last = beats and beats[n]
  local revealed = O and fits(WINDOW, O.Reveal)
  local away = O and fits(WINDOW, O.Away)
  local snap = O and fits("positive", O.Snap) and O.Snap or nil
  local margin = O and fits("nonnegative?", O.Margin) and O.Margin or 0
  if beats and fits("strengths", O.Strengths) and #O.Strengths ~= n then
    problem("Open.Strengths", "one for each beat")
  end
  if beats and revealed and O.Reveal[1] < last - EPS then
    problem("Open.Reveal", "from no earlier than the last beat")
  end
  short(O, "Snap", "Open.Snap")
  if beats and snap and revealed and last + snap > O.Reveal[1] + EPS then
    problem("Open.Snap", "every beat snapped by Reveal's start")
  end
  if any and revealed and away and O.Away[1] < O.Reveal[2] - EPS then
    problem("Open.Away", "from no earlier than Reveal's end")
  end
  long(O, "Away", "Open.Away")
  within(Bd, "Shake", margin, "Open.Body.Shake")
  short(Bd, "Decay", "Open.Body.Decay")
  within(Bm, "Throw", margin, "Open.Beams.Throw")
  if beats and ok(Bm, "Order", "order") then
    for _, k in ipairs(Bm.Order) do
      if k > n then
        problem("Open.Beams.Order", "beats there are (1 to " .. n .. ")")
        break
      end
    end
  end
  if Sp and ok(Sp, "Length", "positive") and fits("nonnegative?", Sp.Overshoot)
    and Sp.Length + (Sp.Overshoot or 0) > margin + EPS then
    problem("Open.Spikes.Length", "with Overshoot, within Margin")
  end
  if beats and ok(Sp, "Beat", "whole") then
    if Sp.Beat > n then
      problem("Open.Spikes.Beat", "a beat there is (1 to " .. n .. ")")
    elseif snap and away and fits("nonnegative?", Sp.Stagger)
      and beats[Sp.Beat] + (Sp.Stagger or 0) + 2 * snap > O.Away[1] + EPS then
      problem("Open.Spikes.Stagger", "every spike settled by Away's start")
    end
  end
  short(Sh, "Time", "Open.Shock.Time")
  if beats and away and ok(Sh, "Time", "positive") and last + Sh.Time > O.Away[2] + EPS then
    problem("Open.Shock.Time", "ends by Away's end")
  end
  short(Du, "Life", "Open.Dust.Life")
  if beats and away and ok(Du, "Life", "positive") and last + Du.Life > O.Away[2] + EPS then
    problem("Open.Dust.Life", "ends by Away's end")
  end

  local C = part(spec, "Close")
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide + EPS then
    problem("Close.Vanish", "ends by Hide")
  end
  needs(C, "Axe", "Split", "Close.Axe", "it cleaves the body")
  for _, name in ipairs({ "Gash", "Sparks", "Chips", "Shake" }) do
    needs(C, name, "Axe", "Close." .. name, "it comes from the axe")
  end
  local Sl, Ax, Sk = part(C, "Split"), part(C, "Axe"), part(C, "Shake")
  local vanished = C and fits(WINDOW, C.Vanish)
  local cmargin = C and fits("nonnegative?", C.Margin) and C.Margin or 0
  local strike = ok(Ax, "Swing", WINDOW) and Ax.Swing[2] or nil
  if ok(Sl, "In", WINDOW) and vanished and Sl.In[2] > C.Vanish[1] + EPS then
    problem("Close.Split.In", "up by Vanish's start")
  end
  if strike and vanished and C.Vanish[2] > strike + EPS then
    problem("Close.Vanish", "ends by the axe's strike")
  end
  if strike and ok(Sl, "Fall", WINDOW) and Sl.Fall[1] < strike - EPS then
    problem("Close.Split.Fall", "from no earlier than the axe's strike")
  end
  within(Sl, "Gap", cmargin, "Close.Split.Gap")
  within(Sl, "Drop", cmargin, "Close.Split.Drop")
  within(Sk, "Amount", cmargin, "Close.Shake.Amount")
  long(Sl, "In", "Close.Split.In")
  long(Sl, "Fall", "Close.Split.Fall")
  long(Ax, "Swing", "Close.Axe.Swing")
  short(Ax, "Cut", "Close.Axe.Cut")
  short(Sk, "Decay", "Close.Shake.Decay")
  short(part(C, "Sparks"), "Life", "Close.Sparks.Life")
  short(part(C, "Chips"), "Life", "Close.Chips.Life")
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4
local EDGES = { "INNER", "OUTER", "TOP", "BOTTOM" }

---@class NextWardrumRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesWardrumRun')
end

function wardrum:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function wardrum:Spec()
  return style.Theme.Panel.Wardrum or nil
end

function wardrum:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function wardrum:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

function wardrum:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function wardrum:OpenTime()
  return self:OpenLock()
end

function wardrum:CloseTime()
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
    if O.Body or O.Beams or O.Spikes or O.Shock or O.Dust then
      last(O.Away[2])
      local final = O.Beats[#O.Beats]
      if O.Shock ~= nil then last(final + O.Shock.Time) end
      if O.Dust ~= nil then last(final + O.Dust.Life) end
    end
    return clear
  end
  last(O.Hide)
  if O.Split ~= nil then last(O.Split.Fall[2]) end
  local Ax = O.Axe
  if Ax ~= nil then
    local strike = Ax.Swing[2]
    last(strike + Ax.Cut)
    if O.Sparks ~= nil then last(strike + (O.Sparks.Life or SPARKS.Life)) end
    if O.Chips ~= nil then last(strike + Ax.Cut + (O.Chips.Life or CHIPS.Life)) end
    if O.Shake ~= nil then last(strike + (O.Shake.Decay or 0.25)) end
  end
  return clear
end

function wardrum:ClearTime(phase)
  return clearOf(self:Spec(), phase)
end

function wardrum:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(41)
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
  return range[1] + (range[2] - range[1]) * wardrum.Random()
end

local function smoothstep(e0, e1, x)
  local t = clamp((x - e0) / (e1 - e0), 0, 1)
  return t * t * (3 - 2 * t)
end

local function lerp(a, b, f)
  return a + (b - a) * f
end

local C1, C3 = 1.70158, 2.70158

-- outBack eases x (clamped to 0 to 1) out past 1 by about a tenth and back.
local function outBack(x)
  x = clamp(x, 0, 1)
  return 1 + C3 * (x - 1) ^ 3 + C1 * (x - 1) ^ 2
end

-- life returns how strongly a small part shows a share l through its life: in over the first tenth, out over its
-- second half.
local function life(l)
  return smoothstep(0, 0.1, l) * (1 - smoothstep(0.5, 1, l))
end

local function take(drawLayer, sublevel)
  local t = table.remove(wardrum.pool)
  if t == nil then
    local layer = wardrum:Layer()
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

-- paint gives a texture its art (file, the part's Texture unless named) and blend mode (the part's, else blend; forced
-- when force is set) and returns its color, read now (colorName names one in place of the part's Color). Art that tiles
-- repeats both ways; everything else clamps (both set every time: a pooled texture keeps nothing).
local function paint(t, spec, blend, colorName, tiled, file, force)
  local wrap = tiled and "REPEAT" or "CLAMP"
  t:SetTexture(style:TexturePath(file or spec.Texture), wrap, wrap)
  t:SetBlendMode(force or spec.BlendMode or blend)
  return { style:RGBA(colorName or spec.Color or "White", spec.Alpha) }
end

local function tint(t, c, strength)
  t:SetVertexColor(c[1], c[2], c[3], c[4] * strength)
end

-- Draw layers (ARTWORK sublevels), back to front.
local LAYERS = { body = 0, spike = 1, beam = 2, shock = 3, dust = 4,
  piece = 0, gash = 1, trail = 2, axe = 3, chip = 4, spark = 5 }

function wardrum:Begin(panel, phase)
  local S = self:Spec()
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    bottom = top - height, right = left + width, margin = (S[phase].Margin or 0) * scale,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, clear = clearOf(S, phase), elapsed = 0,
    beams = {}, spikes = {}, shocks = {}, dust = {}, rows = {}, cuts = {}, gashes = {}, trail = {}, sparks = {},
    chips = {}, taken = {}, tilt = 0, gap = 0, drop = 0,
    -- The panel's strength as it begins: a panel closed part shown is cleft at that strength.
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

function runProto:beginOpen()
  local O = self.timing
  local Bd, Bm, Sp, Sh, Du = O.Body, O.Beams, O.Spikes, O.Shock, O.Dust
  if Bd ~= nil then
    self.body = self:take(LAYERS.body)
    self.bodyColor = paint(self.body, Bd, "BLEND", nil, true)
  end
  if Bm ~= nil then
    for k, edge in ipairs(EDGES) do
      local t = self:take(LAYERS.beam)
      self.beamColor = paint(t, Bm, "BLEND", nil, true)
      table.insert(self.beams, { edge = edge, beat = Bm.Order[k], texture = t })
    end
  end
  if Sp ~= nil then
    local beat = O.Beats[Sp.Beat]
    for _, edge in ipairs(EDGES) do
      local length = (edge == "TOP" or edge == "BOTTOM") and self.w or self.h
      local n = math.max(1, math.floor(length / (Sp.Spacing * self.s) + 0.5) - 1)
      for i = 1, n do
        local f = i / (n + 1)
        local t = self:take(LAYERS.spike)
        self.spikeColor = paint(t, Sp, "BLEND")
        table.insert(self.spikes, { edge = edge, f = f, n = n, texture = t,
          start = beat + (Sp.Stagger or 0) * math.abs(f - 0.5) * 2 })
      end
    end
  end
  if Sh ~= nil then
    for k = 1, #O.Beats do
      local t = self:take(LAYERS.shock)
      self.shockColor = paint(t, Sh, "ADD")
      self.shocks[k] = t
    end
  end
  if Du ~= nil then
    local names = Du.Colors or { "White" }
    local i = 0
    for k, born in ipairs(O.Beats) do
      for _ = 1, math.floor(Du.Count * O.Strengths[k] + 0.5) do
        i = i + 1
        local t = self:take(LAYERS.dust)
        local d = { beat = k, born = born, texture = t, color = paint(t, Du, "BLEND", names[(i - 1) % #names + 1]) }
        d.x0 = self.bodyLeft + self.w * wardrum.Random()
        d.size = between(Du.Size) * self.s
        d.out = d.x0 < self.cx and -1 or 1
        table.insert(self.dust, d)
      end
    end
  end
end

-- depthAt returns how far down the cut the axe's edge is at time t: nothing before the strike, Through of the height
-- by Cut's end (smoothstep).
function runProto:depthAt(t)
  local Ax = self.timing.Axe
  if Ax == nil or t <= Ax.Swing[2] then
    return 0
  end
  return (Ax.Through or 1) * self.h * smoothstep(Ax.Swing[2], Ax.Swing[2] + Ax.Cut, t)
end

-- edgeAt returns where the middle of the axe's edge is at time t (unmirrored, no shake) and its angle from upright
-- (toward the outer side): swinging about its pivot, Size above the top middle, from Arc to upright by the strike, then
-- straight down the cut.
function runProto:edgeAt(t)
  local Ax = self.timing.Axe
  if t <= Ax.Swing[2] then
    local u = clamp((t - Ax.Swing[1]) / span(Ax.Swing), 0, 1)
    local th = self.arc * (1 - u * u)
    return self.cx + self.axeSize * math.sin(th), self.bodyTop + self.axeSize * (1 - math.cos(th)), th
  end
  return self.cx, self.bodyTop - self:depthAt(t), 0
end

-- cutAt returns the cut's x at a depth down the body, at rest (unmirrored).
function runProto:cutAt(depth)
  local rows = #self.rows
  local rh = self.h / rows
  local r = clamp(math.floor(depth / rh) + 1, 1, rows)
  return self.cx + lerp(self.cuts[r], self.cuts[r + 1], clamp((depth - rh * (r - 1)) / rh, 0, 1))
end

-- moveHalf returns where a point of a half (side -1 the inner, unmirrored left; 1 the outer) goes: turned outward by
-- angle about the half's bottom middle, then moved dx across and down by drop.
function runProto:moveHalf(side, x, y, dx, drop, angle)
  local px = side < 0 and self.bodyLeft + self.w / 4 or self.bodyLeft + 3 * self.w / 4
  local a = -side * angle
  local c, s = math.cos(a), math.sin(a)
  local ddx, ddy = x - px, y - self.bottom
  return px + ddx * c - ddy * s + dx, self.bottom + ddx * s + ddy * c - drop
end

-- fitTilt returns the most of Tilt (radians) each half can turn at the full gap and drop and stay inside the body grown
-- by Margin: Gap and Drop are kept, the turn gives way.
function runProto:fitTilt(want)
  local function within(angle)
    for _, side in ipairs({ -1, 1 }) do
      local outer = side < 0 and self.bodyLeft or self.right
      local pts = { { outer, self.bodyTop }, { outer, self.bottom } }
      for j, off in ipairs(self.cuts) do
        table.insert(pts, { self.cx + off, self.bodyTop - self.h * (j - 1) / #self.rows })
      end
      for _, p in ipairs(pts) do
        local x, y = self:moveHalf(side, p[1], p[2], side * self.gap, self.drop, angle)
        if x < self.xl - EPS or x > self.xr + EPS or y < self.yb - EPS or y > self.yt + EPS then
          return false
        end
      end
    end
    return true
  end
  if within(want) then
    return want
  end
  local lo, hi = 0, want
  for _ = 1, 40 do
    local mid = (lo + hi) / 2
    if within(mid) then lo = mid else hi = mid end
  end
  return lo
end

function runProto:beginClose()
  local C = self.timing
  local Sl, Ax, Ga, Sk, Ch, Sh = C.Split, C.Axe, C.Gash, C.Sparks, C.Chips, C.Shake
  if Sl == nil then
    return
  end
  local rows = Sl.Rows
  local jag = math.min((Sl.Jag or 0) * self.s, self.w / 2 * 0.9)
  self.cuts[1] = 0
  for j = 2, rows + 1 do
    self.cuts[j] = jag * (2 * wardrum.Random() - 1)
  end
  for r = 1, rows do
    local row = { left = self:take(LAYERS.piece), right = self:take(LAYERS.piece) }
    self.splitColor = paint(row.left, Sl, "BLEND", nil, true)
    paint(row.right, Sl, "BLEND", nil, true)
    self.rows[r] = row
  end
  self.gap = math.min((Sl.Gap or 0) * self.s, self.margin)
  self.drop = math.min((Sl.Drop or 0) * self.s, self.margin)
  self.tilt = self:fitTilt(math.rad(clamp(Sl.Tilt or 0, 0, 45)))
  if Ax == nil then
    return
  end
  local shake = Sh and (Sh.Amount or 0) * self.s or 0
  self.shakeAmount = shake
  self.arc = math.rad(Ax.Arc or 60)
  -- Never past Margin sideways on its swing: its edge's far corner is size * (|sin| + |cos| / 2) of the angle out from
  -- the middle, most at atan(2) (63.4 degrees); cut only at the top, along its axis (a cut down a side, the axe nearly
  -- upright, moved its middle many units a frame).
  local most = math.abs(self.arc) >= math.atan(2) and math.sqrt(1.25)
    or math.abs(math.sin(self.arc)) + 0.5 * math.abs(math.cos(self.arc))
  self.axeSize = math.max(0, math.min(Ax.Size * self.s, (self.w / 2 + self.margin - shake) / most))
  self.axe = self:take(LAYERS.axe)
  self.axeColor = paint(self.axe, Ax, "BLEND")
  local Tr = Ax.Trail
  if Tr ~= nil then
    for k = 1, Tr.Segments or 8 do
      self.trail[k] = self:take(LAYERS.trail)
      self.trailColor = paint(self.trail[k], Tr, "ADD", nil, false, nil, "ADD")
    end
  end
  if Ga ~= nil then
    for r = 1, rows do
      self.gashes[r] = self:take(LAYERS.gash)
      self.gashColor = paint(self.gashes[r], Ga, "ADD", nil, true)
    end
  end
  local strike = Ax.Swing[2]
  if Sk ~= nil then
    local names = Sk.Colors or { "White" }
    for i = 1, Sk.Count do
      local t = self:take(LAYERS.spark)
      local sp = { texture = t, color = paint(t, Sk, "ADD", names[(i - 1) % #names + 1]), born = strike }
      local side = wardrum.Random() < 0.5 and -1 or 1
      -- Out and down, from level to 65 degrees below it: one thrown up from the top middle was held at the top,
      -- faded, and never seen (the review: 10 of 30 at the shipped numbers).
      local phi = lerp(-0.36 * math.pi, 0, wardrum.Random())
      local speed = between(Sk.Speed or SPARKS.Speed) * self.s
      sp.vx, sp.vy = side * speed * math.cos(phi), speed * math.sin(phi)
      sp.life = (Sk.Life or SPARKS.Life) * (0.6 + 0.4 * wardrum.Random())
      sp.size = between(Sk.Size or SPARKS.Size) * self.s
      -- Born where the edge strikes, just under the top: held in, a spark straddling it was born faded.
      sp.y0 = self.bodyTop - sp.size / 2 - math.max(sp.size / 4, wardrum.FADE * self.s)
      table.insert(self.sparks, sp)
    end
  end
  if Ch ~= nil then
    local names = Ch.Colors or { "White" }
    for i = 1, Ch.Count do
      local t = self:take(LAYERS.chip)
      local c = { texture = t, color = paint(t, Ch, "BLEND", names[(i - 1) % #names + 1]) }
      c.born = strike + Ax.Cut * wardrum.Random()
      local depth = self:depthAt(c.born)
      c.x0, c.y0 = self:cutAt(depth), self.bodyTop - depth
      local side = wardrum.Random() < 0.5 and -1 or 1
      local phi = 0.4 * math.pi * wardrum.Random()
      local speed = between(Ch.Speed or CHIPS.Speed) * self.s
      c.vx, c.vy = side * speed * math.cos(phi), speed * math.sin(phi)
      c.spin = (wardrum.Random() < 0.5 and -1 or 1) * math.rad(Ch.Spin or CHIPS.Spin)
      c.turn = 2 * math.pi * wardrum.Random()
      c.life = (Ch.Life or CHIPS.Life) * (0.6 + 0.4 * wardrum.Random())
      c.size = between(Ch.Size or CHIPS.Size) * self.s
      table.insert(self.chips, c)
    end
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

-- turned draws a texture w x h about x, y, turned by angle (radians, counterclockwise).
function runProto:turned(t, x, y, w, h, angle)
  local c, s = math.cos(angle), math.sin(angle)
  local function at(dx, dy, u, v)
    return { x = x + dx * c - dy * s, y = y + dx * s + dy * c, u = u, v = v }
  end
  self:quad(t, at(-w / 2, h / 2, 0, 0), at(-w / 2, -h / 2, 0, 1), at(w / 2, h / 2, 1, 0), at(w / 2, -h / 2, 1, 1))
end

-- held keeps a small part at x, y, ex and ey its half extents, inside the body, fading as its leading edge nears a side
-- (over half its larger half extent, at least FADE units). Returns its place and how strongly it shows.
function runProto:held(x, y, ex, ey)
  local band = math.max(math.max(ex, ey) * 0.5, wardrum.FADE * self.s)
  local shows = clamp((self.right - (x + ex)) / band, 0, 1) * clamp((self.bodyTop - (y + ey)) / band, 0, 1)
    * clamp(((y - ey) - self.bottom) / band, 0, 1) * clamp(((x - ex) - self.bodyLeft) / band, 0, 1)
  x = clamp(x, self.bodyLeft + ex, math.max(self.bodyLeft + ex, self.right - ex))
  y = clamp(y, self.bottom + ey, math.max(self.bottom + ey, self.bodyTop - ey))
  return x, y, shows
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

-- poseAt returns the body's middle and half extents at time t (unmirrored): snapped up a step on each beat, shaking
-- after it, its overshoot and shake held to Margin.
function runProto:poseAt(t)
  local O = self.timing
  local Bd = O.Body or {}
  local n = #O.Beats
  local scale = Bd.Scale or 1
  local size = scale
  for k = 1, n do
    local now, was = 1 - (1 - scale) * (1 - k / n), 1 - (1 - scale) * (1 - (k - 1) / n)
    size = size + (now - was) * outBack((t - O.Beats[k]) / O.Snap)
  end
  local m = self.margin
  size = math.min(size, 1 + m / math.max(self.w / 2, self.h / 2))
  local sx, sy = 0, 0
  local shake, decay, rate = (Bd.Shake or 0) * self.s, Bd.Decay or 0.2, Bd.Rate or 0
  if shake > 0 then
    for k = 1, n do
      local tau = t - O.Beats[k]
      if tau > 0 and tau < decay then
        local v = shake * O.Strengths[k] * (1 - tau / decay) ^ 2 * math.sin(2 * math.pi * rate * tau)
        if k % 2 == 1 then sx = sx + v else sy = sy + v end
      end
    end
  end
  local hw, hh = self.w / 2 * size, self.h / 2 * size
  local fx, fy = math.max(0, self.w / 2 + m - hw), math.max(0, self.h / 2 + m - hh)
  return self.cx + clamp(sx, -fx, fx), self.cy + clamp(sy, -fy, fy), hw, hh
end

-- strip draws a band from p0 to p1 along an edge (its outer line), width in from it (n, the way in), its art across it
-- from the edge (u 0) and along it from p0 (v, tile units to a repeat).
function runProto:strip(t, p0, p1, n, width, tile)
  local v1 = math.sqrt((p1[1] - p0[1]) ^ 2 + (p1[2] - p0[2]) ^ 2) / tile
  self:quad(t, { x = p0[1], y = p0[2], u = 0, v = 0 }, { x = p0[1] + n[1] * width, y = p0[2] + n[2] * width, u = 1, v = 0 },
    { x = p1[1], y = p1[2], u = 0, v = v1 }, { x = p1[1] + n[1] * width, y = p1[2] + n[2] * width, u = 1, v = v1 })
end

function runProto:drawBeams(Bm, t, pose, away)
  local O = self.timing
  local pl, pr, pb, pt = pose[1] - pose[3], pose[1] + pose[3], pose[2] - pose[4], pose[2] + pose[4]
  local W = math.min(Bm.Width * self.s, pose[3], pose[4])
  local tile = (Bm.Tile or Bm.Width * 8) * self.s
  local m = self.margin
  for _, beam in ipairs(self.beams) do
    local b = O.Beats[beam.beat]
    local strength = smoothstep(b, b + O.Snap, t) * away
    if t <= b or strength <= 0 then
      beam.texture:Hide()
    else
      local off = (Bm.Throw or 0) * self.s * (1 - outBack((t - b) / O.Snap))
      local e = beam.edge
      if e == "INNER" then
        off = math.min(off, pl - self.bodyLeft + m)
        self:strip(beam.texture, { pl - off, pt - W }, { pl - off, pb + W }, { 1, 0 }, W, tile)
      elseif e == "OUTER" then
        off = math.min(off, self.right + m - pr)
        self:strip(beam.texture, { pr + off, pt - W }, { pr + off, pb + W }, { -1, 0 }, W, tile)
      elseif e == "TOP" then
        off = math.min(off, self.bodyTop + m - pt)
        self:strip(beam.texture, { pl, pt + off }, { pr, pt + off }, { 0, -1 }, W, tile)
      else
        off = math.min(off, pb - self.bottom + m)
        self:strip(beam.texture, { pl, pb - off }, { pr, pb - off }, { 0, 1 }, W, tile)
      end
      tint(beam.texture, self.beamColor, strength)
    end
  end
end

function runProto:drawSpikes(Sp, t, pose, away)
  local O, s, m = self.timing, self.s, self.margin
  local pl, pr, pb, pt = pose[1] - pose[3], pose[1] + pose[3], pose[2] - pose[4], pose[2] + pose[4]
  local length, over = Sp.Length * s, (Sp.Overshoot or 0) * s
  for _, sp in ipairs(self.spikes) do
    local p1 = clamp((t - sp.start) / O.Snap, 0, 1)
    local p2 = clamp((t - sp.start) / O.Snap - 1, 0, 1)
    local strength = smoothstep(0, 0.5, p1) * away
    if t <= sp.start or strength <= 0 then
      sp.texture:Hide()
    else
      local ext = ((length + over) * (1 - (1 - p1) ^ 3) - over * smoothstep(0, 1, p2)) * away
      local q, out, along, room, edge
      local e = sp.edge
      if e == "TOP" or e == "BOTTOM" then
        edge = pr - pl
        along = { 1, 0 }
        if e == "TOP" then
          q, out, room = { pl + edge * sp.f, pt }, { 0, 1 }, self.bodyTop + m - pt
        else
          q, out, room = { pl + edge * sp.f, pb }, { 0, -1 }, pb - (self.bottom - m)
        end
      else
        edge = pt - pb
        along = { 0, -1 }
        if e == "INNER" then
          q, out, room = { pl, pt - edge * sp.f }, { -1, 0 }, pl - (self.bodyLeft - m)
        else
          q, out, room = { pr, pt - edge * sp.f }, { 1, 0 }, self.right + m - pr
        end
      end
      ext = math.max(0, math.min(ext, room))
      local half = math.min(Sp.Width * s / 2, edge / (sp.n + 1) / 2)
      -- Only its tip while it comes out: its art from the tip (v 0) to as much of its length as shows.
      local vb = math.min(1, ext / length)
      local tipX, tipY = q[1] + out[1] * ext, q[2] + out[2] * ext
      self:quad(sp.texture, { x = tipX - along[1] * half, y = tipY - along[2] * half, u = 0, v = 0 },
        { x = q[1] - along[1] * half, y = q[2] - along[2] * half, u = 0, v = vb },
        { x = tipX + along[1] * half, y = tipY + along[2] * half, u = 1, v = 0 },
        { x = q[1] + along[1] * half, y = q[2] + along[2] * half, u = 1, v = vb })
      tint(sp.texture, self.spikeColor, strength)
    end
  end
end

function runProto:drawOpen(t)
  local O, s = self.timing, self.s
  local Bd, Bm, Sp, Sh, Du = O.Body, O.Beams, O.Spikes, O.Shock, O.Dust
  if not (Bd or Bm or Sp or Sh or Du) then
    return
  end
  local away = 1 - smoothstep(O.Away[1], O.Away[2], t)
  local pose = { self:poseAt(t) }
  if Bd ~= nil then
    local b1 = O.Beats[1]
    local strength = smoothstep(b1, b1 + O.Snap, t) * away
    if t <= b1 or strength <= 0 then
      self.body:Hide()
    else
      local tile = Bd.Tile and Bd.Tile * s
      local u0, v0 = self:art(self.bodyLeft, self.bodyTop, tile)
      local u1, v1 = self:art(self.right, self.bottom, tile)
      self:box(self.body, pose[1] - pose[3], pose[1] + pose[3], pose[2] - pose[4], pose[2] + pose[4], u0, u1, v0, v1)
      tint(self.body, self.bodyColor, strength)
    end
  end
  if Bm ~= nil then
    self:drawBeams(Bm, t, pose, away)
  end
  if Sp ~= nil then
    self:drawSpikes(Sp, t, pose, away)
  end
  if Sh ~= nil then
    local most = math.min(self.w, self.h) + 2 * self.margin
    for k, ring in ipairs(self.shocks) do
      local u = (t - O.Beats[k]) / Sh.Time
      if u <= 0 or u >= 1 then
        ring:Hide()
      else
        local size = math.min(Sh.Size * O.Strengths[k] * s, most) * (1 - (1 - u) ^ 2)
        self:box(ring, self.cx - size / 2, self.cx + size / 2, self.cy - size / 2, self.cy + size / 2)
        tint(ring, self.shockColor, smoothstep(0, 0.1, u) * (1 - u))
      end
    end
  end
  if Du ~= nil then
    for _, d in ipairs(self.dust) do
      local l = (t - d.born) / Du.Life
      if l <= 0 or l >= 1 then
        d.texture:Hide()
      else
        local k = 1 - (1 - l) ^ 2
        local half = d.size * (0.5 + 0.5 * k) / 2
        local x = d.x0 + d.out * (Du.Drift or 0) * s * k
        local y = self.bottom + half + (Du.Rise or 0) * s * k
        local shows
        x, y, shows = self:held(x, y, half, half)
        local a = math.sin(math.pi * l) * shows
        if a <= 0 then
          d.texture:Hide()
        else
          self:box(d.texture, x - half, x + half, y - half, y + half)
          tint(d.texture, d.color, a)
        end
      end
    end
  end
end

-- shakeAt returns how far the strike shakes the pieces and the axe at time t: across and up, dying over Decay.
function runProto:shakeAt(t)
  local C = self.timing
  local Sk, Ax = C.Shake, C.Axe
  if Sk == nil or Ax == nil then
    return 0, 0
  end
  local decay, rate = Sk.Decay or 0.25, Sk.Rate or 20
  local tau = t - Ax.Swing[2]
  if tau <= 0 or tau >= decay then
    return 0, 0
  end
  local d = (Sk.Amount or 0) * self.s * (1 - tau / decay) ^ 2
  return d * math.sin(2 * math.pi * rate * tau), 0.5 * d * math.sin(3 * math.pi * rate * tau)
end

-- drawAxe draws as much of the axe as fits in the body grown by Margin, from its edge up its own axis, its art cut to
-- match; returns how strongly it shows.
function runProto:drawAxe(Ax, t, sx, sy)
  local strike = Ax.Swing[2]
  local a = smoothstep(Ax.Swing[1], Ax.Swing[1] + 0.2 * span(Ax.Swing), t)
    * (1 - smoothstep(strike + 2 / 3 * Ax.Cut, strike + Ax.Cut, t)) * self.strength
  local size = self.axeSize
  if t <= Ax.Swing[1] or t >= strike + Ax.Cut or a <= 0 or size <= 0 then
    self.axe:Hide()
    return 0
  end
  local ex, ey, th = self:edgeAt(t)
  ex, ey = ex + sx, ey + sy
  local hw = size / 2
  local ax, ay = -math.sin(th), math.cos(th)
  local cx, cy = math.cos(th), math.sin(th)
  local l0, l1 = 0, size
  for _, sign in ipairs({ -1, 1 }) do
    local bx, by = ex + sign * hw * cx, ey + sign * hw * cy
    for _, c in ipairs({ { bx, ax, self.xl, self.xr }, { by, ay, self.yb, self.yt } }) do
      local base, coef, lo, hi = c[1], c[2], c[3], c[4]
      if math.abs(coef) < 1e-12 then
        if base < lo - 1e-9 or base > hi + 1e-9 then
          l0, l1 = 1, 0
        end
      else
        local p, q = (lo - base) / coef, (hi - base) / coef
        if p > q then p, q = q, p end
        l0, l1 = math.max(l0, p), math.min(l1, q)
      end
    end
  end
  if l1 - l0 <= 1e-9 then
    self.axe:Hide()
    return 0
  end
  local function at(sign, l, u)
    return { x = ex + sign * hw * cx + l * ax, y = ey + sign * hw * cy + l * ay, u = u, v = 1 - l / size }
  end
  -- In by how far its edge has come inside the body grown by Margin, over AXE_IN units or AXE_IN_SHARE of its size,
  -- whichever is longer. Faded by how much of it showed, a sliver came in at full strength, and swung past level (an Arc
  -- over 90) what showed grew without bound as its haft lay along Margin's top: it popped on at 0.15 in a step with a
  -- Margin of 280. Its edge moves at its pivot's distance times its turn, so this fade is as quick at every size.
  -- From the edge's higher corner: nothing of it is drawn until both its corners are inside.
  local depth = self.yt - (ey + hw * math.abs(cy))
  a = a * clamp(depth / math.max(wardrum.AXE_IN * self.s, wardrum.AXE_IN_SHARE * size), 0, 1)
  self:quad(self.axe, at(-1, l1, 0), at(-1, l0, 0), at(1, l1, 1), at(1, l0, 1))
  tint(self.axe, self.axeColor, a)
  return a
end

-- drawTrail draws a ribbon along the way the axe's edge went over the last Lag seconds (no further back than Swing's
-- start), tapering from Width at the head to nothing, its points held in by half its width.
function runProto:drawTrail(Ax, t, strength)
  local n = #self.trail
  if n == 0 then
    return
  end
  local Tr = Ax.Trail
  if strength <= 0 then
    for _, seg in ipairs(self.trail) do seg:Hide() end
    return
  end
  local lag = Tr.Lag or 0.08
  local width = math.min((Tr.Width or Ax.Size / 4) * self.s, self.axeSize, math.min(self.w, self.h) + 2 * self.margin)
  local hw = width / 2
  local pts = {}
  for j = 0, n do
    local x, y = self:edgeAt(math.max(Ax.Swing[1], t - lag * j / n))
    pts[j] = { clamp(x, self.xl + hw, self.xr - hw), clamp(y, self.yb + hw, self.yt - hw) }
  end
  local nx, ny = 0, 1
  for j = 1, n do
    local p0, p1 = pts[j - 1], pts[j]
    local ex, ey = p0[1] - p1[1], p0[2] - p1[2]
    local len = math.sqrt(ex * ex + ey * ey)
    if len > 1e-9 then
      nx, ny = -ey / len, ex / len
    end
    local w0, w1 = hw * (1 - (j - 1) / n), hw * (1 - j / n)
    self:quad(self.trail[j], { x = p0[1] + nx * w0, y = p0[2] + ny * w0, u = (j - 1) / n, v = 0 },
      { x = p0[1] - nx * w0, y = p0[2] - ny * w0, u = (j - 1) / n, v = 1 },
      { x = p1[1] + nx * w1, y = p1[2] + ny * w1, u = j / n, v = 0 },
      { x = p1[1] - nx * w1, y = p1[2] - ny * w1, u = j / n, v = 1 })
    tint(self.trail[j], self.trailColor, strength)
  end
end

-- drawSplit draws each row's two pieces where the cut and the fall have moved them and returns, for the gash, how to
-- move a point of row r of either half (as moved for that half, shake and hold included).
function runProto:drawSplit(Sl, t, sx, sy)
  local rows = #self.rows
  local rh = self.h / rows
  local L, R, T = self.bodyLeft, self.right, self.bodyTop
  local e = smoothstep(Sl.Fall[1], Sl.Fall[2], t)
  local depth = self:depthAt(t)
  local open = wardrum.OPEN
  local strength = smoothstep(Sl.In[1], Sl.In[2], t) * (1 - smoothstep((Sl.Fall[1] + Sl.Fall[2]) / 2, Sl.Fall[2], t))
    * self.strength
  local tile = Sl.Tile and Sl.Tile * self.s
  local moved = {}
  for _, side in ipairs({ -1, 1 }) do
    local pts = {}
    local lo, hi, bot, top = math.huge, -math.huge, math.huge, -math.huge
    for r = 1, rows do
      local cut = clamp((depth - rh * (r - 1)) / rh, 0, 1)
      local c = math.max(smoothstep(0, 1, cut), e)
      local dx = side * self.gap * (open * c + (1 - open) * e)
      local y0, y1 = T - rh * (r - 1), T - rh * r
      local x0, x1 = self.cx + self.cuts[r], self.cx + self.cuts[r + 1]
      -- UL, LL, UR, LR at rest.
      local rest = side < 0 and { { L, y0 }, { L, y1 }, { x0, y0 }, { x1, y1 } }
        or { { x0, y0 }, { x1, y1 }, { R, y0 }, { R, y1 } }
      local out = {}
      for k, p in ipairs(rest) do
        local x, y = self:moveHalf(side, p[1], p[2], dx, self.drop * e, self.tilt * e)
        x, y = x + sx, y + sy
        lo, hi, bot, top = math.min(lo, x), math.max(hi, x), math.min(bot, y), math.max(top, y)
        out[k] = { x = x, y = y, rx = p[1], ry = p[2] }
      end
      pts[r] = { corners = out, dx = dx }
    end
    -- Held in: moved back by what reaches past the body grown by Margin.
    local fx = (lo < self.xl and self.xl - lo or 0) - (hi > self.xr and hi - self.xr or 0)
    local fy = (bot < self.yb and self.yb - bot or 0) - (top > self.yt and top - self.yt or 0)
    moved[side] = function(r, x, y)
      local mx, my = self:moveHalf(side, x, y, pts[r].dx, self.drop * e, self.tilt * e)
      return mx + sx + fx, my + sy + fy
    end
    for r = 1, rows do
      local texture = side < 0 and self.rows[r].left or self.rows[r].right
      if strength <= 0 then
        texture:Hide()
      else
        local q = {}
        for k, p in ipairs(pts[r].corners) do
          local u, v = self:art(p.rx, p.ry, tile)
          q[k] = { x = p.x + fx, y = p.y + fy, u = u, v = v }
        end
        self:quad(texture, q[1], q[2], q[3], q[4])
        tint(texture, self.splitColor, strength)
      end
    end
  end
  return moved, depth, e
end

-- drawGash draws a glowing line along the cut from the top to the axe's edge, midway between the two halves' pieces, a
-- quad a row.
function runProto:drawGash(Ga, moved, depth, e)
  local rows = #self.rows
  local rh = self.h / rows
  -- At most twice what the cut may leave it short of a side, less the shake (the review: 900 wide was drawn far past
  -- Margin).
  local gw = math.min(Ga.Width * self.s, math.max(0, 2 * (self.w / 2 * 0.1 + self.margin - self.shakeAmount)))
  local strength = (1 - e) * self.strength
  for r, g in ipairs(self.gashes) do
    local d0 = rh * (r - 1)
    -- Every row from the strike, at no length until the edge reaches it: a row shown as the edge came in was already a
    -- few units long, at full strength (the smoothness check, at the shipped Cut).
    if depth <= 0 or strength <= 0 then
      g:Hide()
    else
      local d1 = clamp(depth, d0, rh * r)
      local xt, yt = self.cx + self.cuts[r], self.bodyTop - d0
      local xb, yb = self:cutAt(d1), self.bodyTop - d1
      if d1 >= rh * r then xb = self.cx + self.cuts[r + 1] end
      local lx, ly = moved[-1](r, xt, yt)
      local rx, ry = moved[1](r, xt, yt)
      local tx, ty = (lx + rx) / 2, (ly + ry) / 2
      lx, ly = moved[-1](r, xb, yb)
      rx, ry = moved[1](r, xb, yb)
      local bx, by = (lx + rx) / 2, (ly + ry) / 2
      local tile = gw * 8
      self:quad(g, { x = tx - gw / 2, y = ty, u = 0, v = d0 / tile }, { x = bx - gw / 2, y = by, u = 0, v = d1 / tile },
        { x = tx + gw / 2, y = ty, u = 1, v = d0 / tile }, { x = bx + gw / 2, y = by, u = 1, v = d1 / tile })
      tint(g, self.gashColor, strength)
    end
  end
end

function runProto:drawClose(t)
  local C, s = self.timing, self.s
  local Sl, Ax, Ga, Sk, Ch = C.Split, C.Axe, C.Gash, C.Sparks, C.Chips
  if Sl == nil then
    return
  end
  local sx, sy = self:shakeAt(t)
  local moved, depth, e = self:drawSplit(Sl, t, sx, sy)
  if Ax == nil then
    return
  end
  if Ga ~= nil then
    self:drawGash(Ga, moved, depth, e)
  end
  self:drawTrail(Ax, t, self:drawAxe(Ax, t, sx, sy))
  if Sk ~= nil then
    local g = (Sk.Gravity or SPARKS.Gravity) * s
    for _, sp in ipairs(self.sparks) do
      local age = t - sp.born
      if age <= 0 or age >= sp.life then
        sp.texture:Hide()
      else
        local half = sp.size / 2
        local x, y, shows = self:held(self.cx + sp.vx * age, sp.y0 + sp.vy * age - 0.5 * g * age * age, half, half)
        local strength = life(age / sp.life) * shows * self.strength
        if strength <= 0 then
          sp.texture:Hide()
        else
          self:box(sp.texture, x - half, x + half, y - half, y + half)
          tint(sp.texture, sp.color, strength)
        end
      end
    end
  end
  if Ch ~= nil then
    local g = (Ch.Gravity or CHIPS.Gravity) * s
    for _, c in ipairs(self.chips) do
      local age = t - c.born
      if age <= 0 or age >= c.life then
        c.texture:Hide()
      else
        local half = c.size * math.sqrt(2) / 2
        local x, y, shows = self:held(c.x0 + c.vx * age, c.y0 + c.vy * age - 0.5 * g * age * age, half, half)
        local strength = life(age / c.life) * shows * self.strength
        if strength <= 0 then
          c.texture:Hide()
        else
          self:turned(c.texture, x, y, c.size, c.size, c.turn + c.spin * age)
          tint(c.texture, c.color, strength)
        end
      end
    end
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
  wardrum.living[self] = true
  local driver = wardrum:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      wardrum:Step(elapsed)
    end)
  end
end

function wardrum:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

wardrum.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = wardrum.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function wardrum:Step(elapsed)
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
  wardrum.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(wardrum.pool, t)
  end
  self.body, self.axe = nil, nil
  self.beams, self.spikes, self.shocks, self.dust, self.rows, self.gashes = {}, {}, {}, {}, {}, {}
  self.trail, self.sparks, self.chips, self.taken = {}, {}, {}, {}
end

wardrum:Init()
