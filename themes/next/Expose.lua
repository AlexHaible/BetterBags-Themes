local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no Expose then, and HeraldHooks, finding no engine, leaves every panel
-- alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Expose opens a Next panel as Mission Control spreading the windows and zooming back into the desktop: the bag's
-- window comes into focus out of a dark blur (Panel.Expose, open only; the MacOS - Dark theme, whose close is Genie's).
-- The sibling of Genie.lua and Glaze.lua: the same contract, driven by HeraldHooks (an engine takes one phase: Opens()
-- is true when the theme's Panel.Expose has an Open, Closes() is always false, so the hooks hand MacOS - Dark's close to
-- Genie, which comes first in ns.PanelEngines), the same means (pooled 1 x 1 quads on its own layer, DIALOG level 67,
-- over every panel and Genie's, their corners moved with SetVertexOffset; the calls Genie makes: style:TexturePath and
-- style:RGBA (BetterBags next/style.lua: RGBA at line 172, TexturePath at 202), style:CreateColor (line 188) for
-- gradients (TextureBase:SetGradient, as Stampede's drawKodo and Genie's shade), SetTexture with both wrap modes (CLAMP
-- and REPEAT, the client's WRAPMODE values, Blizzard_SharedXML/UI.xsd), SetBlendMode, SetVertexColor, SetVertexOffset,
-- SetTexCoord's eight numbers, SetDrawLayer, SetSnapToPixelGrid and SetTexelSnappingBias; the body's rect only through
-- panel:BodyRect(), its side through panel.side, its size through panel:IsSmall() (BetterBags next/panel.lua)). take
-- hands a pooled texture out with SetVertexColor, which clears any gradient (warcraft.wiki.gg Region:SetVertexColor).
-- quad is Genie's: it says which corner landed in which vertex slot, and every gradient is set by those slots, so it
-- shades the right way on the screen on both sides.
--
-- Geometry is worked out for a panel on the right of the screen, whose inner side (away from its screen edge) is the
-- body's left, and mirrored about the body's middle on a panel on the left. The window's frame (Chrome) flips its art
-- with it as the rest ornaments do (Chrome.Mirror = false keeps it unflipped), and so do the lights' and the ghosts';
-- what is light or shade on the screen keeps its art the right way round on both sides (the veil, the shadow, the
-- glow: light from above, never mirrored). What tiles the body (both of the window's lattices) carries the body's art
-- at Tile units a repeat (REPEAT both ways) from where the panel's own fill starts (its top left on the screen,
-- FillRect: past a docked body's edge), as the panel's fill does.
--
-- (Named Chrome, not Frame: BetterBags' theme check, sonata/next.lua, reads every key named Frame as its own frame
-- spec, §52.)
--
-- Every fade is by time (at least FADE_TIME; the soft ones, by smoothstep, at least PANEL_FADE); where two fades meet the
-- gentler is taken, never their product. No size steps more than SIZE_STEP of its whole a frame at 30 a second.
-- Everything travelling is bounded in its whole speed by TRAVEL_SPEED (scaled): what cannot travel its whole way in its
-- time goes less far (the window's rise, the ghosts' drift; Reveal and Away are the data's and never move). Every part
-- stays in the room: the body grown by Margin clipped to the screen (a full bag's body is the screen's height); nothing
-- is cut hard where Margin ends it (the veil fades to nothing there, the window's drop and the glow fit inside it). A
-- body of nothing draws nothing out of it and divides by nothing.
--
-- Opening (Expose):
--   The veil (Veil): the room dims as Mission Control opens: Texture (veil.png, a dark vignette) stretched over the room
--     as it lies on the screen (Crop of the art left off each side: the art's own soft border, so the room dims
--     evenly and the edge's softness is the engine's), at Alpha, coming up over Time and lifting over Lift (smoothstep each, the gentler), soft
--     at every edge: its strength falls evenly to nothing over Soft units in to the room's edge (four strips, a gradient
--     each by the vertex slots, and at each corner a fan of VEIL_FAN triangles falling to nothing round a quarter circle,
--     so it rounds the corner as it falls: no crease, no notch, no cut). Lifted by Away's start (Check), so the panel never shows
--     under it as the window fades.
--   The ghosts (Ghosts): Count (up to MAX_GHOSTS) other windows (ghost.png, a small dark window, drawn as its nine
--     slices, each band Band units a pixel of its Canvas) Size of the body's width across (each its own shape, from
--     GHOST_ASPECT give or take GHOST_JITTER), in a loose Mission Control grid round the body's place: just beyond the
--     top left, top right, bottom right and bottom left corners of the window as it will lie (Spread of the way out),
--     held in the room; where the room holds one more than half over the window (a small bag against a screen edge),
--     at the corner that leaves the most of it seen, clear of the window and the ghosts before it. Each fades in over GHOST_IN of Time, one after another, drifting
--     outward Drift units over its whole life (eased), and over Out fades and recedes outward, growing GHOST_GROW as
--     Mission Control zooms back to the desktop: gone by Reveal's start (Check), so none is ever over the panel.
--   The window rising out of the blur (Window, Focus, Chrome): the bag's window, its body a lattice of at most
--     MAX_WINDOW cells about Cell across in its frame, starts From of its size and Drop units low about the body's
--     middle, and grows and glides up to its exact place over Time, eased out (1 - (1 - u)^3: no overshoot, landing
--     still, exactly; Check: by Reveal's start); From and Drop together less where SIZE_STEP, TRAVEL_SPEED or the room
--     would not allow them (closed form). It fades in over In. Its body is drawn twice on one lattice: blurred
--     (Window.Texture, blur.png) under, sharp (Focus.Texture, the body's art) over. The sharp comes in over Focus.Time
--     (smoothstep; Check: from the window's fade-in end, so the blurred under it is whole, and sharp by Reveal's start),
--     and the blurred goes over FADE_TIME after it, under a sharp window: its cover is always the window's own strength,
--     never the world through it and never twice it (Check: both layers opaque, Alpha 1 and opaque colours). The frame (window.png's nine slices where the rest chrome lies,
--     Full and Small, each side { Out, Width }) rides it at its strength.
--   The shadow (Shadow; at its Sizes only, as the rest's): shadow.png's art outside its window edge (Edge pixels in from
--     the file's edge) round the window, Spread units out, riding it, blooming over Time (from the window's fade-in end, as
--     the lights and the glow: never a dark ring round a window not yet seen), handed
--     over to the panel's own over Reveal (1 - the panel's alpha). Never mirrored.
--   The lights (Lights): three discs (Textures, one each, Size square), their middles X, X + Step, X + 2 Step in from
--     the body's inner edge and Y down from its top, riding the window, fading in one after another (each over
--     1 - 2 LIGHT_STAGGER of Time, LIGHT_STAGGER of it apart) and growing from LIGHT_FROM; from the window's fade-in end,
--     in by Away's start (Check).
--   The glow (Glow): a soft accent light (glow.png, radial, ADD) breathes once round the window's edge as it lands:
--     its art's quarters at the window's corners and its middle row and column along the edges, from Inside units in
--     (its brightest, the window's rim) to Spread out, never over the window's middle; sin^2 over Time (at least
--     BREATH_LEAST, so it steps evenly), riding the window, its art never flipped.
--   The panel shows under the window over Reveal; the window, its frame and its lights fade over Away.
--
-- A run keeps the theme's spec, its art and its colors as it began. ClearTime("Open") is an upper bound on when the
-- last part has gone (its parts' latest end); a run lingers until its own clear time (run.clear).
local expose = {}
ns.Expose = expose
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, expose)

expose.Style = style
expose.Random = math.random
expose.BUDGET = 0.95
-- A window a part lights or moves over is at least this long.
expose.MIN_SPAN = 0.03
-- Every fade by time takes at least this long.
expose.FADE_TIME = 0.12
-- The panel's own alpha (Draw's return) comes by smoothstep over Reveal, at least this long. Every eased growth and
-- every soft fade (smoothstep) is held to it too.
expose.PANEL_FADE = 0.15
-- Anything travelling, across and down together, at most this many units a second (scaled).
expose.TRAVEL_SPEED = 5000
-- The least Bag Scale BetterBags allows (its slider, config/catalog.lua: min = 50).
expose.LEAST_SCALE = 0.5
-- A growth's size steps at most this share of its whole a frame at 30 a second.
expose.SIZE_STEP = 0.3
-- The share of TRAVEL_SPEED a planned motion aims for.
expose.SHARE = 0.9

expose.MAX_WINDOW = 9
expose.VEIL_FAN = 3
expose.MAX_GHOSTS = 4
expose.LIGHTS = 3
expose.LIGHT_STAGGER = 0.2
expose.LIGHT_FROM = 0.6
expose.DEFAULT_FROM = 0.7
expose.DEFAULT_DROP = 40
expose.DEFAULT_IN = 0.16
expose.DEFAULT_CELL = 256
-- The rise's ease, 1 - (1 - u)^3, at its steepest.
expose.EASE_PEAK = 3
expose.GHOST_IN = 0.7
expose.GHOST_GROW = 0.06
expose.GHOST_ASPECT = { 0.7, 0.62, 0.78, 0.66 }
expose.GHOST_JITTER = 0.1
expose.DEFAULT_GHOST_SIZE = 0.5
expose.DEFAULT_BAND = 0.6
expose.DEFAULT_SOFT = 60
expose.BREATH_LEAST = 0.32
expose.DEFAULT_SLICE = { 12, 12, 28, 12 }
expose.DEFAULT_CANVAS = 256
expose.SHADOW_EDGE = 48
expose.DEFAULT_SPREAD = 24
expose.DEFAULT_GLOW = 22
expose.DEFAULT_INSIDE = 4

-- What a run takes, worst case, for any data Check takes: the veil's middle, four strips and its corners' fans; each
-- ghost's nine slices; the window's cells twice (blurred and sharp); the frame's and the shadow's eight pieces each;
-- the lights; the glow's eight pieces.
expose.OPEN_MOST = 5 + 4 * expose.VEIL_FAN + 9 * expose.MAX_GHOSTS + 2 * expose.MAX_WINDOW + 8 + 8 + expose.LIGHTS + 8

local function keys(list)
  local out = {}
  for _, k in ipairs(list) do out[k] = true end
  return out
end
local LOOK = { "Texture", "Color", "Alpha", "BlendMode" }
local function with(list)
  for _, k in ipairs(LOOK) do table.insert(list, k) end
  return keys(list)
end
expose.KEYS = { Open = true }
expose.OPEN_KEYS = keys({ "Reveal", "Away", "Margin", "Veil", "Ghosts", "Window", "Focus", "Chrome", "Shadow", "Lights",
  "Glow" })
local FRAME_KEYS = with({ "Slice", "Canvas", "Mirror", "Full", "Small" })
expose.PART_KEYS = {
  ["Open.Veil"] = with({ "Soft", "Crop", "Time", "Lift" }),
  ["Open.Ghosts"] = with({ "Count", "Size", "Spread", "Drift", "Slice", "Canvas", "Band", "Time", "Out" }),
  ["Open.Window"] = with({ "Tile", "Cell", "From", "Drop", "Time", "In" }),
  ["Open.Focus"] = with({ "Time" }),
  ["Open.Chrome"] = FRAME_KEYS,
  ["Open.Shadow"] = with({ "Spread", "Edge", "Canvas", "Sizes", "Time" }),
  ["Open.Lights"] = keys({ "Textures", "Color", "Alpha", "BlendMode", "Size", "Step", "X", "Y", "Time" }),
  ["Open.Glow"] = with({ "Spread", "Inside", "Time" }),
}
local SIDES = keys({ "Inner", "Outer", "Top", "Bottom" })
local BAND = keys({ "Out", "Width" })

local N, WINDOW, BLEND = "number", "window", "blend?"
local SCHEMA = {
  [""] = { keys = expose.KEYS, parts = { Open = "Open" } },
  Open = { keys = expose.OPEN_KEYS, parts = { Veil = "Open.Veil", Ghosts = "Open.Ghosts", Window = "Open.Window",
    Focus = "Open.Focus", Chrome = "Open.Chrome", Shadow = "Open.Shadow", Lights = "Open.Lights", Glow = "Open.Glow" },
    kinds = { Reveal = WINDOW, Away = WINDOW, Margin = "nonnegative?" } },
  ["Open.Veil"] = { kinds = { Texture = "texture", Alpha = N, BlendMode = BLEND, Soft = "positive?", Crop = "crop?",
    Time = WINDOW,
    Lift = WINDOW } },
  ["Open.Ghosts"] = { kinds = { Texture = "texture", Alpha = N, BlendMode = BLEND, Count = "ghosts", Size = "positive",
    Spread = "nonnegative?", Drift = "nonnegative?", Slice = "slice?", Canvas = "positive?", Band = "positive?",
    Time = WINDOW, Out = WINDOW } },
  ["Open.Window"] = { kinds = { Texture = "texture", Alpha = N, BlendMode = BLEND, Tile = "positive?",
    Cell = "positive?", From = "from?", Drop = "nonnegative?", Time = WINDOW, In = "positive?" } },
  ["Open.Focus"] = { kinds = { Texture = "texture", Alpha = N, BlendMode = BLEND, Time = WINDOW } },
  ["Open.Chrome"] = { keys = FRAME_KEYS, parts = { Full = "Chrome.Size", Small = "Chrome.Size" },
    kinds = { Texture = "texture", Alpha = N, BlendMode = BLEND, Slice = "slice", Canvas = "positive?",
      Mirror = "boolean?" } },
  ["Open.Shadow"] = { kinds = { Texture = "texture", Alpha = N, BlendMode = BLEND, Spread = "nonnegative?",
    Edge = "positive?", Canvas = "positive?", Sizes = "sizes?", Time = WINDOW } },
  ["Open.Lights"] = { kinds = { Textures = "lights", Alpha = N, BlendMode = BLEND, Size = "positive", Step = "number?",
    X = "number?", Y = "number?", Time = WINDOW } },
  ["Open.Glow"] = { kinds = { Texture = "texture", Alpha = N, BlendMode = BLEND, Spread = "nonnegative?",
    Inside = "nonnegative?", Time = WINDOW } },
  ["Chrome.Size"] = { keys = SIDES, parts = { Inner = "Chrome.Band", Outer = "Chrome.Band", Top = "Chrome.Band",
    Bottom = "Chrome.Band" } },
  ["Chrome.Band"] = { keys = BAND, kinds = { Out = N, Width = "nonnegative" },
    required = { { "Out", N }, { "Width", "nonnegative" } } },
}

local function add(list, path, needs)
  for _, need in ipairs(needs) do
    table.insert(list, { path .. "." .. need[1], need[2] })
  end
end

local NEEDS = { { "Open.Reveal", WINDOW } }
add(NEEDS, "Open.Veil", { { "Texture", "texture" }, { "Time", WINDOW }, { "Lift", WINDOW } })
add(NEEDS, "Open.Ghosts", { { "Texture", "texture" }, { "Count", "ghosts" }, { "Size", "positive" }, { "Time", WINDOW },
  { "Out", WINDOW } })
add(NEEDS, "Open.Window", { { "Texture", "texture" }, { "Time", WINDOW } })
add(NEEDS, "Open.Focus", { { "Texture", "texture" }, { "Time", WINDOW } })
add(NEEDS, "Open.Chrome", { { "Texture", "texture" }, { "Slice", "slice" } })
add(NEEDS, "Open.Shadow", { { "Texture", "texture" }, { "Time", WINDOW } })
add(NEEDS, "Open.Lights", { { "Textures", "lights" }, { "Size", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Open.Glow", { { "Texture", "texture" }, { "Time", WINDOW } })

local MESSAGES = {
  [N] = "a number",
  [WINDOW] = "two numbers from 0, the first earlier",
  ["number?"] = "a number",
  ["from?"] = "a share from 0.5 to below 1",
  ["crop?"] = "a share from 0 to below 0.5",
  ghosts = "a whole number from 0 to " .. expose.MAX_GHOSTS,
  lights = "a list of " .. expose.LIGHTS .. " textures",
  positive = "more than nothing",
  ["positive?"] = "more than nothing",
  nonnegative = "no less than nothing",
  ["nonnegative?"] = "no less than nothing",
  ["boolean?"] = "true or false",
  ["sizes?"] = "Full or Small",
  [BLEND] = "a blend mode (BLEND, ADD, MOD, ALPHAKEY or DISABLE)",
  texture = "a texture",
  slice = "four numbers no less than nothing (Left, Right, Top, Bottom), each two across less than its Canvas",
  ["slice?"] = "four numbers no less than nothing (Left, Right, Top, Bottom), each two across less than its Canvas",
}

-- The client's blend modes (Blizzard_SharedXML/UI.xsd, ALPHAMODE).
local BLENDS = keys({ "BLEND", "ADD", "MOD", "ALPHAKEY", "DISABLE" })

local EPS = 1e-6

-- Infinities and NaN pass as numbers but leave corners and texture coordinates NaN (Sunfire's second review).
local function finite(x)
  return type(x) ~= "number" or (x == x and x > -math.huge and x < math.huge)
end

local function whole(v, least, most)
  return type(v) == "number" and finite(v) and v >= least and v <= most and v == math.floor(v)
end

local function isTexture(v)
  -- A Textures name or a file by path or ID: a part with none would draw nothing, silently.
  return type(v) == "string" or type(v) == "number"
end

local function fits(kind, v)
  if not finite(v) then
    return false
  end
  if type(v) == "table" then
    for _, x in ipairs(v) do
      if not finite(x) then return false end
    end
  end
  local two = type(v) == "table" and type(v[1]) == "number" and type(v[2]) == "number"
  local function num(x) return type(x) == "number" end
  local function slice()
    if type(v) ~= "table" or #v ~= 4 then return false end
    for k = 1, 4 do
      if not num(v[k]) or v[k] < 0 then return false end
    end
    return true
  end
  if kind == N then
    return num(v)
  elseif kind == WINDOW then
    return two and v[1] >= 0 and v[1] < v[2]
  elseif kind == "number?" then
    return v == nil or num(v)
  elseif kind == "from?" then
    return v == nil or (num(v) and v >= 0.5 and v < 1)
  elseif kind == "crop?" then
    return v == nil or (num(v) and v >= 0 and v < 0.5)
  elseif kind == "ghosts" then
    return whole(v, 0, expose.MAX_GHOSTS)
  elseif kind == "lights" then
    if type(v) ~= "table" or #v ~= expose.LIGHTS then return false end
    for k = 1, expose.LIGHTS do
      if not isTexture(v[k]) then return false end
    end
    return true
  elseif kind == "positive" then
    return num(v) and v > 0
  elseif kind == "positive?" then
    return v == nil or (num(v) and v > 0)
  elseif kind == "nonnegative" then
    return num(v) and v >= 0
  elseif kind == "nonnegative?" then
    return v == nil or (num(v) and v >= 0)
  elseif kind == "sizes?" then
    return v == nil or v == "Full" or v == "Small"
  elseif kind == "boolean?" then
    return v == nil or type(v) == "boolean"
  elseif kind == BLEND then
    return v == nil or BLENDS[v] == true
  elseif kind == "texture" then
    return isTexture(v)
  elseif kind == "slice" then
    return slice()
  elseif kind == "slice?" then
    return v == nil or slice()
  end
  return false
end

local function span(w)
  return w[2] - w[1]
end

-- Check returns what a Panel.Expose gets wrong, each as "Panel.Expose.<path>: problem" (unknown keys, a Close (it only
-- opens), non-tables, kinds, what a run needs, parts without what they belong to, art and colours its theme lacks; the
-- order of the open and each part's least length, below); empty for one with nothing wrong. Names are read against
-- theme's Palette and Textures (the theme in use, NextStyle's, when none is given), resolved as the runtime does; a
-- file by path or ID, or a colour given outright, is what it is.
---@param spec table
---@param theme? table
---@return string[]
function expose:Check(spec, theme)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Expose." .. path .. ": " .. text)
    named[path] = true
  end
  -- Names are read as the runtime reads them. style.Theme is already resolved; a theme given as written inherits what
  -- it does not set from its Parent, else Default (BetterBags: sonata/resolve.lua resolve:Chain; sonata/next.lua BASE =
  -- "Default", sonataNext:Resolve), so a name it lacks is looked up there too.
  local names = theme or style.Theme or {}
  local palette, arts = names.Palette or {}, names.Textures or {}
  if theme ~= nil then
    local registry = addon:GetModule('SonataNext', true)
    local found, base = pcall(function() return registry and registry:Resolve(theme.Parent or "Default") end)
    if found and type(base) == "table" then
      local function over(own, inherited)
        return setmetatable({}, { __index = function(_, k)
          local v = own[k]
          if v == nil then v = inherited[k] end
          return v
        end })
      end
      palette, arts = over(palette, base.Palette or {}), over(arts, base.Textures or {})
    end
  end
  local function art(path, v)
    if type(v) == "string" and arts[v] == nil and not v:find("[\\/]") then
      problem(path, "no texture named " .. v)
    end
  end
  local function walk(node, path, id)
    local P = SCHEMA[id]
    local allowed = P.keys or expose.PART_KEYS[id]
    for k, v in pairs(node) do
      local here = path == "" and tostring(k) or path .. "." .. tostring(k)
      local kind = P.kinds and P.kinds[k]
      if not allowed[k] then
        problem(here, "no such part")
      elseif P.parts and P.parts[k] then
        if type(v) == "table" then
          walk(v, here, P.parts[k])
        else
          problem(here, "a table")
        end
      elseif kind ~= nil and not fits(kind, v) then
        problem(here, MESSAGES[kind])
      end
    end
    for _, need in ipairs(P.required or {}) do
      local here = path .. "." .. need[1]
      if not named[here] and not fits(need[2], node[need[1]]) then
        problem(here, MESSAGES[need[2]])
      end
    end
    if allowed.Texture then art(path .. ".Texture", node.Texture) end
    if allowed.Textures and type(node.Textures) == "table" then
      for _, v in ipairs(node.Textures) do art(path .. ".Textures", v) end
    end
    local c = node.Color
    if allowed.Color and type(c) == "string" and palette[c] == nil then
      problem(path .. ".Color", "no color named " .. c)
    end
  end
  if type(spec) ~= "table" then
    return { "Panel.Expose: a table" }
  end
  walk(spec, "", "")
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
    if part(node, name) ~= nil and part(node, base) == nil then
      problem(path, "needs " .. base .. ": " .. why)
    end
  end
  local function ok(node, name, kind)
    return node ~= nil and fits(kind, node[name])
  end
  local function win(node, name)
    return ok(node, name, WINDOW) and node[name] or nil
  end
  local function least(n)
    return math.floor(n * 1000 + 0.5) / 1000
  end
  local function long(node, name, path, most)
    most = most or self.MIN_SPAN
    if ok(node, name, WINDOW) and span(node[name]) < most - EPS then
      problem(path, "at least " .. least(most) .. " long")
    end
  end
  local function order(cond, path, text)
    if cond then problem(path, text) end
  end
  local FT, PF = self.FADE_TIME, self.PANEL_FADE

  local O = part(spec, "Open")
  if O == nil then
    table.sort(problems)
    return problems
  end
  -- Each nine-slice inside its canvas; the shadow's edge less than half its canvas.
  for _, name in ipairs({ "Chrome", "Ghosts" }) do
    local Fr = part(O, name)
    if Fr and type(Fr.Slice) == "table" and fits("slice", Fr.Slice) and not named["Open." .. name .. ".Slice"] then
      local cv = fits("positive", Fr.Canvas) and Fr.Canvas or self.DEFAULT_CANVAS
      if Fr.Slice[1] + Fr.Slice[2] >= cv or Fr.Slice[3] + Fr.Slice[4] >= cv then
        problem("Open." .. name .. ".Slice", MESSAGES.slice)
      end
    end
  end
  local Sd = part(O, "Shadow")
  if Sd and fits("positive?", Sd.Edge) and fits("positive?", Sd.Canvas)
    and 2 * (Sd.Edge or self.SHADOW_EDGE) >= (Sd.Canvas or self.DEFAULT_CANVAS) then
    problem("Open.Shadow.Edge", "less than half its Canvas")
  end

  local reveal = win(O, "Reveal")
  if reveal and reveal[2] > self.BUDGET then
    problem("Open.Reveal", "ends by " .. self.BUDGET .. ", the second a bank waits for its panel")
  end
  local Ve, Gh, Wi, Fo, Li, Gl = part(O, "Veil"), part(O, "Ghosts"), part(O, "Window"), part(O, "Focus"),
    part(O, "Lights"), part(O, "Glow")
  if (Ve or Gh or Wi) and not named["Open.Away"] and not fits(WINDOW, O.Away) then
    problem("Open.Away", MESSAGES[WINDOW])
  end
  needs(O, "Focus", "Window", "Open.Focus", "it brings it into focus")
  needs(O, "Window", "Focus", "Open.Window", "it comes into focus by it")
  needs(O, "Chrome", "Window", "Open.Chrome", "it frames it")
  needs(O, "Shadow", "Window", "Open.Shadow", "it blooms under it")
  needs(O, "Lights", "Window", "Open.Lights", "they ride it")
  needs(O, "Glow", "Window", "Open.Glow", "it breathes round it")
  local away = win(O, "Away")
  long(O, "Reveal", "Open.Reveal", PF)
  long(O, "Away", "Open.Away", FT)
  order(reveal and away and away[1] < reveal[2] - EPS, "Open.Away", "from no earlier than Reveal's end")

  -- The veil: up, then lifted by Away's start (the panel never shows under it as the window goes).
  local vt, vl = win(Ve, "Time"), win(Ve, "Lift")
  long(Ve, "Time", "Open.Veil.Time", PF)
  long(Ve, "Lift", "Open.Veil.Lift", PF)
  order(vt and vl and vl[1] < vt[2] - EPS, "Open.Veil.Lift", "from the veil's rise end")
  order(vl and away and vl[2] > away[1] + EPS, "Open.Veil.Lift", "lifted by Away's start")

  -- The ghosts: each fading in over GHOST_IN of Time, gone by Reveal's start (never over the panel).
  local gt, go = win(Gh, "Time"), win(Gh, "Out")
  long(Gh, "Time", "Open.Ghosts.Time", PF / self.GHOST_IN)
  long(Gh, "Out", "Open.Ghosts.Out", PF)
  order(gt and go and go[1] < gt[2] - EPS, "Open.Ghosts.Out", "from their fade-in's end")
  order(go and reveal and go[2] > reveal[1] + EPS, "Open.Ghosts.Out", "gone by Reveal's start")

  -- The window: landed by Reveal's start, in focus only once opaque, sharp by Reveal's start (no jump at Reveal).
  local wt = win(Wi, "Time")
  long(Wi, "Time", "Open.Window.Time", PF)
  local fadeIn = Wi and (fits("positive", Wi.In) and Wi.In or self.DEFAULT_IN) or 0
  if Wi and fits("positive", Wi.In) and Wi.In < FT - EPS then
    problem("Open.Window.In", "at least " .. FT .. " long")
  end
  order(wt and reveal and wt[2] > reveal[1] + EPS, "Open.Window.Time", "landed by Reveal's start")
  local opaque = wt and wt[1] + fadeIn
  -- The window opaque, both its layers: a translucent one shows the world through it, and its two layers sum
  -- brighter as they cross (the review). Its Alpha 1 (or none), its colour's alpha 1 as the theme names it.
  for _, name in ipairs({ "Window", "Focus" }) do
    local W = part(O, name)
    if W and W.Alpha ~= nil and W.Alpha ~= 1 and not named["Open." .. name .. ".Alpha"] then
      problem("Open." .. name .. ".Alpha", "1 (the window is opaque) or none")
    end
    local c = W and W.Color
    if type(c) == "string" then c = palette[c] end
    if type(c) == "table" and type(c[4]) == "number" and c[4] < 1 and not named["Open." .. name .. ".Color"] then
      problem("Open." .. name .. ".Color", "an opaque colour (the window is opaque)")
    end
  end
  local ft = win(Fo, "Time")
  long(Fo, "Time", "Open.Focus.Time", PF)
  order(ft and opaque and ft[1] < opaque - EPS, "Open.Focus.Time", "from the window's fade-in end")
  order(ft and reveal and ft[2] > reveal[1] + EPS, "Open.Focus.Time", "sharp by Reveal's start")

  -- Nothing lit over the world before the window is there (§52 reviews 3 and 4).
  local st = win(Sd, "Time")
  long(Sd, "Time", "Open.Shadow.Time", PF)
  -- (a shadow blooming ahead of a window still fading in is a dark ring round a window not yet seen: the review)
  order(st and opaque and st[1] < opaque - EPS, "Open.Shadow.Time", "from the window's fade-in end")
  order(st and reveal and st[2] > reveal[1] + EPS, "Open.Shadow.Time", "bloomed by Reveal's start")
  local lt = win(Li, "Time")
  long(Li, "Time", "Open.Lights.Time", FT / (1 - 2 * self.LIGHT_STAGGER))
  order(lt and opaque and lt[1] < opaque - EPS, "Open.Lights.Time", "from the window's fade-in end")
  order(lt and away and lt[2] > away[1] + EPS, "Open.Lights.Time", "in by Away's start")
  local gl = win(Gl, "Time")
  long(Gl, "Time", "Open.Glow.Time", self.BREATH_LEAST)
  order(gl and opaque and gl[1] < opaque - EPS, "Open.Glow.Time", "from the window's fade-in end")
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4

---@class NextExposeRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesExposeRun')
end

function expose:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function expose:Spec()
  return style.Theme.Panel.Expose or nil
end

function expose:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

-- Expose never closes: MacOS - Dark's close is Genie's (HeraldHooks takes each phase from the first engine whose part
-- takes it).
function expose:Closes()
  return false
end

local newRun

function expose:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function expose:OpenTime()
  return self:OpenLock()
end

function expose:CloseTime()
  return 0
end

-- bound returns when an open of these numbers has nothing left drawn, at the latest: the latest end of its parts.
local function bound(O)
  local last = O.Reveal[2]
  local function upto(w)
    if type(w) == "table" then last = math.max(last, w[2]) end
  end
  if O.Veil or O.Ghosts or O.Window then upto(O.Away) end
  if O.Veil then upto(O.Veil.Lift) end
  if O.Ghosts then upto(O.Ghosts.Out) end
  if O.Window and O.Glow then upto(O.Glow.Time) end
  return last
end

-- ClearTime(phase, panel) is when the open's last part has gone (for any body: nothing of it waits on the body's size);
-- a close is not Expose's, and has none.
function expose:ClearTime(phase)
  if phase ~= "Open" then
    return 0
  end
  return bound(self:Spec().Open)
end

function expose:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(67)
    layer:EnableMouse(false)
    layer.driver = CreateFrame("Frame", nil, layer)
    self.layer = layer
  end
  return self.layer
end

local function clamp(x, a, b)
  return math.max(a, math.min(b, x))
end

local function smooth(x)
  x = clamp(x, 0, 1)
  return x * x * (3 - 2 * x)
end

local function smoothstep(e0, e1, x)
  if e1 - e0 <= 0 then
    return x >= e0 and 1 or 0
  end
  return smooth((x - e0) / (e1 - e0))
end

-- ramp is a linear fade from a to b (a window of nothing steps at a).
local function ramp(a, b, x)
  if b - a <= 0 then
    return x >= a and 1 or 0
  end
  return clamp((x - a) / (b - a), 0, 1)
end

local function hyp(x, y)
  return math.sqrt(x * x + y * y)
end

-- take hands out a pooled texture with nothing left of its last run: no gradient (SetVertexColor replaces one, as the
-- client does: warcraft.wiki.gg Region:SetVertexColor; BetterBags' mock likewise), the whole of its art, its corners
-- where its rect puts them, hidden.
local function take(drawLayer, sublevel)
  local t = table.remove(expose.pool)
  if t == nil then
    local layer = expose:Layer()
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

function runProto:take(layer)
  local t = take(layer[1], layer[2])
  table.insert(self.taken, t)
  return t
end

-- paint gives a texture its art (the part's Texture, or art in its place), its wrap modes (CLAMP unless told: both are
-- set every time, a pooled texture keeps nothing) and blend mode (the part's, else blend) and returns its color, read
-- now, remembering its own alpha and light.
function runProto:paint(t, spec, blend, art, wrapH, wrapV)
  t:SetTexture(style:TexturePath(art or spec.Texture), wrapH or "CLAMP", wrapV or "CLAMP")
  t:SetBlendMode(spec.BlendMode or blend)
  local c = { style:RGBA(spec.Color or "White", spec.Alpha) }
  self.own[t] = c[4]
  self.lum[t] = (c[1] + c[2] + c[3]) / 3
  return c
end

-- owns returns each texture the run took and the alpha it is drawn at full strength, and its light (its colour's).
function runProto:owns()
  return self.own, self.lum
end

local function tint(t, c, strength)
  t:SetVertexColor(c[1], c[2], c[3], c[4] * strength)
end

-- shade colours a texture quad drew by its corners' shares of its strength (each corner's w), by the vertex slots quad
-- reports: one colour when all four match, HORIZONTAL when the two left slots match and the two right ones do, else
-- VERTICAL (its first colour at the bottom), so it fades the right way on the screen whichever way the corners landed.
local function shade(t, c, a, b, cc, d, strength)
  local function same(x, y) return math.abs(x - y) <= 1e-9 end
  local function col(w)
    return style:CreateColor({ c[1], c[2], c[3] }, c[4] * strength * w)
  end
  if same(a.w, b.w) and same(cc.w, d.w) then
    if same(a.w, cc.w) then
      tint(t, c, strength * a.w)
    else
      t:SetGradient("HORIZONTAL", col(a.w), col(cc.w))
    end
  else
    t:SetGradient("VERTICAL", col(b.w), col(a.w))
  end
end

-- Draw layers: the veil under all, the ghosts over it, then the shadow, the window's blurred cells and its sharp ones,
-- its frame and lights, the glow over all (added).
local LAYERS = { veil = { "BACKGROUND", 0 }, ghost = { "BACKGROUND", 2 }, shadow = { "BORDER", 0 },
  blur = { "BORDER", 1 }, sharp = { "BORDER", 2 }, frame = { "BORDER", 4 }, light = { "BORDER", 6 },
  glow = { "ARTWORK", 0 } }

-- newRun makes a run of the open over a panel's body, nothing taken or drawn yet.
newRun = function(S, panel)
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local small = false
  if type(panel.IsSmall) == "function" then
    small = panel:IsSmall() == true
  end
  local O = S.Open
  local run = setmetatable({
    spec = S, timing = O, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    bottom = top - height, right = left + width, margin = (O.Margin or 0) * scale, small = small,
    elapsed = 0, lights = {}, ghosts = {}, taken = {}, own = {}, lum = {},
  }, { __index = runProto })
  -- The room every part moves in: the body grown by Margin, on the screen (UIParent's rect, in the units BodyRect
  -- gives: a full panel's body is the screen's height against its edge, BetterBags next/panel.lua BodyRect), worked out
  -- unmirrored (a panel on the left sees the screen mirrored about its body's middle).
  local sw, sh = UIParent:GetWidth(), UIParent:GetHeight()
  local sl, sr = 0, sw
  if run.mirrored then
    sl, sr = 2 * run.axis - sw, 2 * run.axis
  end
  run.xl = math.min(left, math.max(left - run.margin, sl))
  run.xr = math.max(left + width, math.min(left + width + run.margin, sr))
  run.yb = math.min(top - height, math.max(top - height - run.margin, 0))
  run.yt = math.max(top, math.min(top + run.margin, sh))
  -- (where Margin, not the screen, ends the room: nothing may be cut there)
  run.marginL, run.marginR = left - run.margin >= sl, left + width + run.margin <= sr
  run.marginB, run.marginT = top - height - run.margin >= 0, top + run.margin <= sh
  run.most = expose.TRAVEL_SPEED * scale
  run.vmax = run.most * expose.SHARE
  run.clear = bound(O)
  -- Where the panel's own fill starts, the origin of its art's tiling (BetterBags next/panel.lua FillRect).
  if type(panel.FillRect) == "function" then
    local fl, ft = panel:FillRect()
    if type(fl) == "number" and type(ft) == "number" then
      run.fillLeft, run.fillTop = fl, ft
    end
  end
  return run
end

function expose:Begin(panel, phase)
  if phase ~= "Open" then
    error("Expose only opens", 0)
  end
  local run = newRun(self:Spec(), panel)
  local ok, err = pcall(run.beginOpen, run)
  if not ok then
    run:Release()
    error(err, 0)
  end
  return run
end

-- art returns a point's place on art tiling the body: tile units to a repeat (else the body's share) from where the
-- panel's own fill starts on the screen, its top left (BetterBags next/panel.lua panelProto:FillRect: it reaches
-- OVERREACH past a docked body's screen-edge side, and the client tiles the fill's art from its own corner), else the
-- body's, measured on the screen so a mirrored panel's art is the right way round and hands over to the fill
-- seamlessly on both sides, as Tempest's. A body of nothing takes a share of 0.
function runProto:art(x, y, tile)
  local fl, ft = self.fillLeft or self.bodyLeft, self.fillTop or self.bodyTop
  local fromLeft = (self.mirrored and 2 * self.axis - x or x) - fl
  local across, down = tile or self.w, tile or self.h
  return across > 0 and fromLeft / across or 0, down > 0 and (ft - y) / down or 0
end

-- hold keeps a part at x, y, ex and ey its half extents, inside the room.
function runProto:hold(x, y, ex, ey)
  return clamp(x, self.xl + ex, math.max(self.xl + ex, self.xr - ex)),
    clamp(y, self.yb + ey, math.max(self.yb + ey, self.yt - ey))
end

-- screenX turns an unmirrored x into where it is on the screen, and back (the same both ways).
function runProto:screenX(x)
  return self.mirrored and 2 * self.axis - x or x
end

-- windings returns the signed doubled areas of the two triangles the client draws of a quad (UL LL UR, LR UR LL).
local function windings(a, b, c, d)
  return (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x), (c.x - d.x) * (b.y - d.y) - (c.y - d.y) * (b.x - d.x)
end

-- quad draws a texture with its corners UL a, LL b, UR c, LR d (mirrored). A quad with a corner across the diagonal the
-- client splits it along is named round by one, split along its other diagonal (Chisel's review); then it is turned
-- over when both triangles come out the wrong way round, keeping the diagonal it is split along (b to c): a and d stay,
-- b and c trade places (Hunt's fix). A corner's w (its share, for shade) goes with it. Two corners on one place draw one
-- triangle (the veil's corners).
function runProto:quad(t, a, b, c, d)
  if self.mirrored then
    local m = 2 * self.axis
    a = { x = m - a.x, y = a.y, u = a.u, v = a.v, w = a.w }
    b = { x = m - b.x, y = b.y, u = b.u, v = b.v, w = b.w }
    c = { x = m - c.x, y = c.y, u = c.u, v = c.v, w = c.w }
    d = { x = m - d.x, y = d.y, u = d.u, v = d.v, w = d.w }
  end
  local first, second = windings(a, b, c, d)
  if first * second < 0 then
    a, b, c, d = b, d, a, c
    first, second = windings(a, b, c, d)
  end
  -- (a quad of no area at all is turned as one with area would be here, so its slots, and a gradient read by them,
  -- never flip as it opens)
  if first + second < 0 or (self.mirrored and math.abs(first) + math.abs(second) <= 1e-9) then
    b, c = c, b
  end
  t:SetVertexOffset(UL, a.x, a.y - 1)
  t:SetVertexOffset(LL, b.x, b.y)
  t:SetVertexOffset(UR, c.x - 1, c.y - 1)
  t:SetVertexOffset(LR, d.x - 1, d.y)
  t:SetTexCoord(a.u, a.v, b.u, b.v, c.u, c.v, d.u, d.v)
  t:Show()
  return a, b, c, d
end

-- cut draws an upright rectangle from l to r and b to tp (unmirrored), its art u0 at l to u1 at r and v0 at its top to
-- v1, cut to the room with its art cut to match. It returns whether it drew (nothing when the room leaves nothing).
function runProto:cut(t, l, r, b, tp, u0, u1, v0, v1)
  local cl, cr = math.max(l, self.xl), math.min(r, self.xr)
  local cb, ct = math.max(b, self.yb), math.min(tp, self.yt)
  if r - l <= 0 or tp - b <= 0 or cr - cl <= 0 or ct - cb <= 0 then
    t:Hide()
    return false
  end
  local function U(x) return u0 + (u1 - u0) * (x - l) / (r - l) end
  local function V(y) return v0 + (v1 - v0) * (tp - y) / (tp - b) end
  self:quad(t, { x = cl, y = ct, u = U(cl), v = V(ct) }, { x = cl, y = cb, u = U(cl), v = V(cb) },
    { x = cr, y = ct, u = U(cr), v = V(ct) }, { x = cr, y = cb, u = U(cr), v = V(cb) })
  return true
end

-- lattice returns the body cut into cells about size apart (at most most cells, larger when needed; one for a body of
-- nothing), each { v = its corners UL, LL, UR, LR }, carrying the art where it lies (tile units, else the body's share).
function runProto:lattice(size, most, tile)
  local cols, rows = 1, 1
  if self.w > 0 and self.h > 0 then
    cols, rows = math.max(1, math.floor(self.w / size + 0.5)), math.max(1, math.floor(self.h / size + 0.5))
    if cols * rows > most then
      size = math.sqrt(self.w * self.h / most)
      -- A body so small its area is nothing would grow a size of nothing forever: start from the whole body.
      if size ~= size or size <= 0 then
        size = math.max(self.w, self.h)
      end
      repeat
        cols, rows = math.max(1, math.floor(self.w / size)), math.max(1, math.floor(self.h / size))
        size = size * 1.02
      until cols * rows <= most
    end
  end
  local cw, ch = self.w / cols, self.h / rows
  local xs, ys, verts = {}, {}, {}
  for i = 0, cols do xs[i] = i == cols and self.right or self.bodyLeft + i * cw end
  for j = 0, rows do ys[j] = j == rows and self.bottom or self.bodyTop - j * ch end
  for j = 0, rows do
    verts[j] = {}
    for i = 0, cols do
      local u, v = self:art(xs[i], ys[j], tile)
      verts[j][i] = { x = xs[i], y = ys[j], u = u, v = v }
    end
  end
  local cells = {}
  for j = 1, rows do
    for i = 1, cols do
      table.insert(cells, { v = { verts[j - 1][i - 1], verts[j][i - 1], verts[j - 1][i], verts[j][i] } })
    end
  end
  return { cells = cells, cols = cols, rows = rows }
end

-- ===== The frame and the shadow (Genie's) =====

-- frameOf lays the frame out at rest: its rect (unmirrored, uncut: l, r, t, b), its bands (bl, br, bt, bb), the rect
-- the room leaves of it (cl, cr, ct, cb), and its slices. Without a Chrome, the body's rect with no bands.
function runProto:frameOf(F)
  local s = self.s
  local R = { l = self.bodyLeft, r = self.right, t = self.bodyTop, b = self.bottom, bl = 0, br = 0, bt = 0, bb = 0 }
  if F ~= nil then
    local B = (self.small and F.Small or F.Full) or F.Full or F.Small or {}
    local function band(side)
      local b = B[side]
      if type(b) ~= "table" then return 0, 0 end
      return b.Out * s, b.Width * s
    end
    local oi, wi = band("Inner")
    local oo, wo = band("Outer")
    local ot, wt = band("Top")
    local ob, wb = band("Bottom")
    R.l, R.r, R.t, R.b = self.bodyLeft - oi, self.right + oo, self.bodyTop + ot, self.bottom - ob
    -- (a rect turned inside out by odd data is a line; bands wider than it share it)
    if R.r < R.l then R.l, R.r = (R.l + R.r) / 2, (R.l + R.r) / 2 end
    if R.t < R.b then R.t, R.b = (R.t + R.b) / 2, (R.t + R.b) / 2 end
    local kx = (wi + wo > R.r - R.l and wi + wo > 0) and (R.r - R.l) / (wi + wo) or 1
    local ky = (wt + wb > R.t - R.b and wt + wb > 0) and (R.t - R.b) / (wt + wb) or 1
    R.bl, R.br, R.bt, R.bb = wi * kx, wo * kx, wt * ky, wb * ky
    local cv = F.Canvas or expose.DEFAULT_CANVAS
    R.sl, R.sr, R.st, R.sb = F.Slice[1] / cv, F.Slice[2] / cv, F.Slice[3] / cv, F.Slice[4] / cv
    R.flip = self.mirrored and F.Mirror == false
  end
  R.cl, R.cr = clamp(R.l, self.xl, self.xr), clamp(R.r, self.xl, self.xr)
  R.cb, R.ct = clamp(R.b, self.yb, self.yt), clamp(R.t, self.yb, self.yt)
  return R
end

-- sliceU and sliceV map a point of a rect with bands to the nine slices' texture coordinates: a band to its slice, the
-- middle to the middle (piecewise linear: exact on every piece, each lying within one slice).
local function sliceU(R, x)
  local a, b = R.l + R.bl, R.r - R.br
  local u
  if x < a and R.bl > 0 then
    u = (x - R.l) / R.bl * R.sl
  elseif x > b and R.br > 0 then
    u = 1 - R.sr + (x - b) / R.br * R.sr
  elseif b - a > 0 then
    u = R.sl + clamp((x - a) / (b - a), 0, 1) * (1 - R.sl - R.sr)
  else
    u = R.sl
  end
  return R.flip and 1 - u or u
end

local function sliceV(R, y)
  local a, b = R.t - R.bt, R.b + R.bb
  if y > a and R.bt > 0 then
    return (R.t - y) / R.bt * R.st
  elseif y < b and R.bb > 0 then
    return 1 - R.sb + (b - y) / R.bb * R.sb
  elseif a - b > 0 then
    return R.st + clamp((a - y) / (a - b), 0, 1) * (1 - R.st - R.sb)
  end
  return R.st
end

-- ring cuts a ring of bands into its eight pieces (X: outer left, inner left, inner right, outer right; Y: outer top,
-- inner top, inner bottom, outer bottom), each line clamped to the room (unless free: a ring that moves, cut where it
-- is drawn), empty pieces left out (false in their place with keep, so each piece keeps its texture as the ring moves);
-- uv(x, y) gives a point's art.
function runProto:ring(X, Y, uv, keep, free)
  local cx, cy = {}, {}
  for k = 1, 4 do
    cx[k] = free and X[k] or clamp(X[k], self.xl, self.xr)
    cy[k] = free and Y[k] or clamp(Y[k], self.yb, self.yt)
  end
  local out = {}
  local function corner(x, y)
    local u, v = uv(x, y)
    return { x = x, y = y, u = u, v = v }
  end
  for row = 1, 3 do
    for col = 1, 3 do
      local x0, x1, y0, y1 = cx[col], cx[col + 1], cy[row], cy[row + 1]
      if not (row == 2 and col == 2) then
        if x1 - x0 > EPS and y0 - y1 > EPS then
          table.insert(out, { corner(x0, y0), corner(x0, y1), corner(x1, y0), corner(x1, y1) })
        elseif keep then
          table.insert(out, false)
        end
      end
    end
  end
  return out
end

-- shadows says whether the shadow is drawn for this panel: at its Sizes only (Full or Small, as the rest ornaments'
-- Sizes; unset, both), so it hands over to the rest's own shadow where the rest has one.
function runProto:shadows(Sd)
  return Sd ~= nil and (Sd.Sizes == nil or (Sd.Sizes == "Small") == self.small)
end

-- shadowPieces lays the shadow's slices round the extent E: its art's window edge (Edge pixels in from the file's
-- edge) on the extent's edge, its art out from there Spread units, the art never flipped (light from above). Only what
-- lies outside the window is drawn.
function runProto:shadowPieces(Sd, E)
  local sp = (Sd.Spread or expose.DEFAULT_SPREAD) * self.s
  local e = (Sd.Edge or expose.SHADOW_EDGE) / (Sd.Canvas or expose.DEFAULT_CANVAS)
  local X = { E.l - sp, E.l, E.r, E.r + sp }
  local Y = { E.t + sp, E.t, E.b, E.b - sp }
  local function along(z, Z, rev)
    local u
    if z <= Z[2] then
      u = Z[2] - Z[1] > 0 and e * (z - Z[1]) / (Z[2] - Z[1]) or e
    elseif z >= Z[3] then
      u = Z[4] - Z[3] > 0 and 1 - e + e * (z - Z[3]) / (Z[4] - Z[3]) or 1 - e
    else
      u = Z[3] - Z[2] > 0 and e + (1 - 2 * e) * (z - Z[2]) / (Z[3] - Z[2]) or 0.5
    end
    return rev and 1 - u or u
  end
  local Yd = { -Y[1], -Y[2], -Y[3], -Y[4] }
  -- (whole: it rides the window, cut where it is drawn, so what the screen cuts at rest shows as the window is small)
  return self:ring(X, Y, function(x, y)
    return along(x, X, self.mirrored), along(-y, Yd, false)
  end, false, true)
end

-- glowPieces lays the glow's art round the extent E: the art's middle on the line Inside units in from E's edge, its
-- edge each side's spread (sp.l, sp.r, sp.b, sp.t, times k) out from E's, its quarters at the corners, its middle row and column along the edges (the middle,
-- over the window, left out), never flipped.
function runProto:glowPieces(E, sp, k, inside)
  local X = { E.l - sp.l * k, E.l + inside, E.r - inside, E.r + sp.r * k }
  local Y = { E.t + sp.t * k, E.t - inside, E.b + inside, E.b - sp.b * k }
  local function along(z, Z)
    if z <= Z[2] then
      return Z[2] - Z[1] > 0 and 0.5 * (z - Z[1]) / (Z[2] - Z[1]) or 0.5
    elseif z >= Z[3] then
      return Z[4] - Z[3] > 0 and 0.5 + 0.5 * (z - Z[3]) / (Z[4] - Z[3]) or 0.5
    end
    return 0.5
  end
  local Yd = { -Y[1], -Y[2], -Y[3], -Y[4] }
  return self:ring(X, Y, function(x, y)
    local u = along(x, X)
    return self.mirrored and 1 - u or u, along(-y, Yd)
  end, true)
end

-- ===== The veil =====

-- planVeil lays the veil over the room: its middle at full strength, four strips falling to nothing at the room's
-- edges over f units, and at each corner a fan falling to nothing a quarter circle f round the corner of its middle.
-- Its art lies over the room as the screen shows it.
function runProto:planVeil(V)
  local f = (V.Soft or expose.DEFAULT_SOFT) * self.s
  f = math.max(0, math.min(f, (self.xr - self.xl) / 2, (self.yt - self.yb) / 2))
  local X = { self.xl, self.xl + f, self.xr - f, self.xr }
  local Y = { self.yt, self.yt - f, self.yb + f, self.yb }
  local rw, rh = self.xr - self.xl, self.yt - self.yb
  local sl = self.mirrored and 2 * self.axis - self.xr or self.xl
  local crop = V.Crop or 0
  local function pt(x, y, w)
    local u = crop + (1 - 2 * crop) * (rw > 0 and (self:screenX(x) - sl) / rw or 0)
    local v = crop + (1 - 2 * crop) * (rh > 0 and (self.yt - y) / rh or 0)
    return { x = x, y = y, u = u, v = v, w = w }
  end
  local quads = {}
  local function rect(l, r, tp, b, wl, wr, wt, wb)
    if r - l > EPS and tp - b > EPS then
      table.insert(quads, { pt(l, tp, math.min(wl, wt)), pt(l, b, math.min(wl, wb)), pt(r, tp, math.min(wr, wt)),
        pt(r, b, math.min(wr, wb)) })
    end
  end
  rect(X[2], X[3], Y[2], Y[3], 1, 1, 1, 1)
  if f > EPS then
    rect(X[1], X[2], Y[2], Y[3], 0, 1, 1, 1)
    rect(X[3], X[4], Y[2], Y[3], 1, 0, 1, 1)
    rect(X[2], X[3], Y[1], Y[2], 1, 1, 0, 1)
    rect(X[2], X[3], Y[3], Y[4], 1, 1, 1, 0)
    -- Each corner a fan of VEIL_FAN triangles about its inner point P (full: two of a quad's corners on it) out to a
    -- quarter circle f round it (nothing): falling off round the corner as the strips do along the edges, no crease.
    for _, c in ipairs({ { X[2], Y[2], -1, 1 }, { X[3], Y[2], 1, 1 }, { X[2], Y[3], -1, -1 }, { X[3], Y[3], 1, -1 } }) do
      local P = pt(c[1], c[2], 1)
      local function arc(i)
        local a = i / expose.VEIL_FAN * math.pi / 2
        return pt(c[1] + c[3] * f * math.cos(a), c[2] + c[4] * f * math.sin(a), 0)
      end
      for i = 1, expose.VEIL_FAN do
        table.insert(quads, { P, P, arc(i - 1), arc(i) })
      end
    end
  end
  self.veil = { pieces = {} }
  for _, q in ipairs(quads) do
    q.texture = self:take(LAYERS.veil)
    q.color = self:paint(q.texture, V, "BLEND")
    table.insert(self.veil.pieces, q)
  end
end

function runProto:veilAt(t)
  local V = self.timing.Veil
  return math.min(smoothstep(V.Time[1], V.Time[2], t), 1 - smoothstep(V.Lift[1], V.Lift[2], t))
end

function runProto:drawVeil(t)
  local a = self:veilAt(t)
  for _, q in ipairs(self.veil.pieces) do
    if a <= 0 then
      q.texture:Hide()
    else
      local A, B, C, D = self:quad(q.texture, q[1], q[2], q[3], q[4])
      shade(q.texture, q.color, A, B, C, D, a)
    end
  end
end

-- ===== The ghosts =====

local DIRS = { { -1, 1 }, { 1, 1 }, { 1, -1 }, { -1, -1 } }

-- planGhosts lays the ghosts round the window as it starts: each its own shape, beside a corner of it (Spread of the
-- way out), held in the room at its largest, drifting outward Drift units (less where TRAVEL_SPEED would not allow it).
function runProto:planGhosts(G)
  local s = self.s
  local n = G.Count
  -- They sit just beyond the window's corners as it will lie (its extent at rest), overlapping it a little: seen
  -- beside it while it grows, never hidden behind it on a small bag.
  local E = self.extent
  local fx, fy = (E.r - E.l) / 2, (E.t - E.b) / 2
  local spread = G.Spread or 1
  local rw, rh = self.xr - self.xl, self.yt - self.yb
  local slice = G.Slice or expose.DEFAULT_SLICE
  local cv = G.Canvas or expose.DEFAULT_CANVAS
  local band = (G.Band or expose.DEFAULT_BAND) * s
  local life = G.Out[2] - G.Time[1]
  local grow = expose.GHOST_GROW
  local T = G.Time
  local start = { E.l, E.r, E.b, E.t }
  local function overlap(l, r, b, tp, R)
    return math.max(0, math.min(r, R[2]) - math.max(l, R[1])) * math.max(0, math.min(tp, R[4]) - math.max(b, R[3]))
  end
  for k = 1, n do
    local aspect = expose.GHOST_ASPECT[k] * (1 + expose.GHOST_JITTER * (2 * expose.Random() - 1))
    local gw = G.Size * self.w
    local gh = gw * aspect
    local fit = math.min(1, gw > 0 and 0.5 * rw / (gw * (1 + grow)) or 1, gh > 0 and 0.45 * rh / (gh * (1 + grow)) or 1)
    gw, gh = gw * fit, gh * fit
    local jx = 0.08 * gw * (2 * expose.Random() - 1)
    -- Its own corner of the window, else (against a screen edge, where the room holds it over the window) the corner
    -- that leaves the most of it seen, clear of the window and of the ghosts placed before it.
    local function at(d)
      local x, y = self:hold(self.cx + d[1] * spread * (0.9 * fx + 0.3 * gw) + jx,
        self.cy + d[2] * spread * (0.85 * fy + 0.25 * gh), gw * (1 + grow) / 2, gh * (1 + grow) / 2)
      local hidden = overlap(x - gw / 2, x + gw / 2, y - gh / 2, y + gh / 2, start)
      for _, other in ipairs(self.ghosts) do
        -- (a ghost over a ghost is still seen: it counts for less than one behind the window)
        hidden = hidden + 0.3 * overlap(x - gw / 2, x + gw / 2, y - gh / 2, y + gh / 2, other.rect)
      end
      return x, y, gw * gh > 0 and hidden / (gw * gh) or 0
    end
    local d = DIRS[k]
    local x, y, hidden = at(d)
    if hidden > 0.5 then
      for _, other in ipairs(DIRS) do
        local ox, oy, oh = at(other)
        if oh < hidden - 1e-9 then d, x, y, hidden = other, ox, oy, oh end
      end
    end
    -- Its drift and its growth together within TRAVEL_SPEED: smoothstep's steepest is 1.5.
    local growSpeed = 1.5 * grow * hyp(gw, gh) / 2 / span(G.Out)
    local g = math.min(grow, grow * 0.5 * self.vmax / math.max(growSpeed, EPS))
    growSpeed = growSpeed * g / math.max(grow, EPS)
    local drift = math.min((G.Drift or 0) * s, math.max(0, (self.vmax - growSpeed) * life / 1.5))
    -- Its path from where it shows to where it has drifted, both in the room at its largest (the room is convex: the
    -- whole of it inside).
    local ex, ey = gw * (1 + grow) / 2, gh * (1 + grow) / 2
    local tx, ty = self:hold(x + d[1] / math.sqrt(2) * drift, y + d[2] / math.sqrt(2) * drift, ex, ey)
    x, y = self:hold(tx - d[1] / math.sqrt(2) * drift, ty - d[2] / math.sqrt(2) * drift, ex, ey)
    local ghost = { x = x, y = y, w = gw, h = gh, rect = { x - gw / 2, x + gw / 2, y - gh / 2, y + gh / 2 },
      dx = tx - x, dy = ty - y,
      grow = g, pieces = {},
      from = T[1] + (n > 1 and (k - 1) / (n - 1) or 0) * (1 - expose.GHOST_IN) * span(T) }
    ghost.to = ghost.from + expose.GHOST_IN * span(T)
    ghost.bands = { slice[1] * band, slice[2] * band, slice[3] * band, slice[4] * band }
    ghost.uv = { slice[1] / cv, slice[2] / cv, slice[3] / cv, slice[4] / cv }
    for _ = 1, 9 do
      local p = { texture = self:take(LAYERS.ghost) }
      p.color = self:paint(p.texture, G, "BLEND")
      table.insert(ghost.pieces, p)
    end
    self.ghosts[k] = ghost
  end
end

-- ghostAt returns ghost k's scale and strength at t.
function runProto:ghostAt(k, t)
  local G, ghost = self.timing.Ghosts, self.ghosts[k]
  local a = math.min(smoothstep(ghost.from, ghost.to, t), 1 - smoothstep(G.Out[1], G.Out[2], t))
  return 1 + ghost.grow * smoothstep(G.Out[1], G.Out[2], t), a
end

-- ghostRect returns ghost k's rect at t (unmirrored: left, right, bottom, top).
function runProto:ghostRect(k, t)
  local G, ghost = self.timing.Ghosts, self.ghosts[k]
  local m = self:ghostAt(k, t)
  local out = smoothstep(G.Time[1], G.Out[2], t)
  local x, y = ghost.x + ghost.dx * out, ghost.y + ghost.dy * out
  local hw, hh = ghost.w * m / 2, ghost.h * m / 2
  return x - hw, x + hw, y - hh, y + hh
end

function runProto:drawGhosts(t)
  for k, ghost in ipairs(self.ghosts) do
    local m, a = self:ghostAt(k, t)
    if a <= 0 then
      for _, p in ipairs(ghost.pieces) do p.texture:Hide() end
    else
      local l, r, b, tp = self:ghostRect(k, t)
      local B = ghost.bands
      local bl, br, bt, bb = B[1] * m, B[2] * m, B[3] * m, B[4] * m
      local kx = bl + br > r - l and (r - l) / (bl + br) or 1
      local ky = bt + bb > tp - b and (tp - b) / (bt + bb) or 1
      bl, br, bt, bb = bl * kx, br * kx, bt * ky, bb * ky
      local xs = { l, l + bl, r - br, r }
      local ys = { tp, tp - bt, b + bb, b }
      local us = { 0, ghost.uv[1], 1 - ghost.uv[2], 1 }
      local vs = { 0, ghost.uv[3], 1 - ghost.uv[4], 1 }
      for row = 1, 3 do
        for col = 1, 3 do
          local p = ghost.pieces[(row - 1) * 3 + col]
          if self:cut(p.texture, xs[col], xs[col + 1], ys[row + 1], ys[row], us[col], us[col + 1], vs[row],
            vs[row + 1]) then
            tint(p.texture, p.color, a)
          end
        end
      end
    end
  end
end

-- ===== The window =====

function runProto:awayAt(t)
  return 1 - ramp(self.away[1], self.away[2], t)
end

-- poseAt returns the window's scale (about the body's middle) and how far up it is (negative: low) at t: From of its
-- size and Drop low (as far as it may go) before its rise, eased out to exactly 1 and its place, still, at its end.
function runProto:poseAt(t)
  local P = self.posing
  if P == nil then return 1, 0 end
  local u = clamp((t - P.from) / (P.to - P.from), 0, 1)
  local left = (1 - u) ^ 3
  return 1 - P.A * left, -P.D * left
end

-- pose returns where a point of the window at rest is at scale k and dy.
function runProto:pose(x, y, k, dy)
  return self.cx + k * (x - self.cx), self.cy + k * (y - self.cy) + dy
end

-- windowRect returns the window's extent (its body and frame) at t (unmirrored: left, right, bottom, top).
function runProto:windowRect(t)
  local E = self.extent
  local k, dy = self:poseAt(t)
  local l, tp = self:pose(E.l, E.t, k, dy)
  local r, b = self:pose(E.r, E.b, k, dy)
  return l, r, b, tp
end

-- windowAt returns the window's strength at t: faded in over In from its start, out over Away (the gentler).
function runProto:windowAt(t)
  local W = self.timing.Window
  if t < W.Time[1] then return 0 end
  return math.min(ramp(W.Time[1], W.Time[1] + (W.In or expose.DEFAULT_IN), t), self:awayAt(t))
end

function runProto:beginOpen()
  local O, s = self.timing, self.s
  self.away = O.Away and { O.Away[1], O.Away[2] } or { math.huge, math.huge }
  local R = self:frameOf(O.Chrome)
  self.frameRect = R
  local E = { l = math.min(self.bodyLeft, R.cl), r = math.max(self.right, R.cr), t = math.max(self.bodyTop, R.ct),
    b = math.min(self.bottom, R.cb) }
  self.extent = E
  if O.Veil then self:planVeil(O.Veil) end
  if O.Ghosts then self:planGhosts(O.Ghosts) end
  local Wi, Fo = O.Window, O.Focus
  if not (Wi and Fo) then return end
  local L = self:lattice((Wi.Cell or expose.DEFAULT_CELL) * s, expose.MAX_WINDOW, Wi.Tile)
  self.window = L
  for _, c in ipairs(L.cells) do
    c.blur = self:take(LAYERS.blur)
    c.blurColor = self:paint(c.blur, Wi, "BLEND", nil, "REPEAT", "REPEAT")
    c.sharp = self:take(LAYERS.sharp)
    c.sharpColor = self:paint(c.sharp, Fo, "BLEND", nil, "REPEAT", "REPEAT")
  end
  self.frame = { pieces = {} }
  if O.Chrome then
    -- (whole, as the shadow: what the screen cuts at rest shows round the window while it is small and low)
    for _, q in ipairs(self:ring({ R.l, R.l + R.bl, R.r - R.br, R.r }, { R.t, R.t - R.bt, R.b + R.bb, R.b },
      function(x, y) return sliceU(R, x), sliceV(R, y) end, false, true)) do
      q.texture = self:take(LAYERS.frame)
      q.color = self:paint(q.texture, O.Chrome, "BLEND")
      table.insert(self.frame.pieces, q)
    end
  end
  -- The outermost reach drawn round the window: the shadow's and the glow's.
  local reach = 0
  if self:shadows(O.Shadow) then
    self.shadow = { pieces = {} }
    for _, q in ipairs(self:shadowPieces(O.Shadow, E)) do
      q.texture = self:take(LAYERS.shadow)
      q.color = self:paint(q.texture, O.Shadow, "BLEND")
      table.insert(self.shadow.pieces, q)
    end
    reach = (O.Shadow.Spread or expose.DEFAULT_SPREAD) * s
  end
  if O.Glow then
    -- Its spread on each side no further than the room where Margin ends it (it is soft only to its own edge: its art's
    -- edge lies at the room's edge there, never cut part way through its falloff).
    local full = (O.Glow.Spread or expose.DEFAULT_GLOW) * s
    local function side(free, room)
      return math.max(0, free and math.min(full, room) or full)
    end
    local sp = { l = side(self.marginL, E.l - self.xl), r = side(self.marginR, self.xr - E.r),
      b = side(self.marginB, E.b - self.yb), t = side(self.marginT, self.yt - E.t) }
    local inside = math.min((O.Glow.Inside or expose.DEFAULT_INSIDE) * s, (E.r - E.l) / 2, (E.t - E.b) / 2)
    self.glow = { sp = sp, inside = math.max(inside, 0), pieces = {} }
    for _ = 1, 8 do
      local p = { texture = self:take(LAYERS.glow) }
      p.color = self:paint(p.texture, O.Glow, "ADD")
      table.insert(self.glow.pieces, p)
    end
    reach = math.max(reach, sp.l, sp.r, sp.b, sp.t)
  end
  local outer = { l = math.min(E.l, R.l) - reach, r = math.max(E.r, R.r) + reach, t = math.max(E.t, R.t) + reach,
    b = math.min(E.b, R.b) - reach }
  -- The rise's reach: 1 - From and Drop, less together where a size step or a corner's speed would not allow them, and
  -- the drop no lower than the room's floor (closed form: the ease's steepest is EASE_PEAK).
  local dur = span(Wi.Time)
  local A = 1 - (Wi.From or expose.DEFAULT_FROM)
  local D = (Wi.Drop or expose.DEFAULT_DROP) * s
  A = math.min(A, expose.SIZE_STEP * 30 * dur / expose.EASE_PEAK)
  -- (a bottom goes lowest at the start, b + A (cy - b) - D: the window's and its reach's, each no lower than the room's
  -- floor, or where it rests when that is lower)
  for _, low in ipairs({ E.b, outer.b }) do
    D = math.min(D, A * (self.cy - low) + math.max(0, low - self.yb))
  end
  D = math.max(0, D)
  local dist = 0
  for _, x in ipairs({ outer.l, outer.r }) do
    for _, y in ipairs({ outer.t, outer.b }) do dist = math.max(dist, hyp(A * (x - self.cx), A * (y - self.cy) - D)) end
  end
  if dist > EPS then
    local q = math.min(1, self.vmax * dur / (expose.EASE_PEAK * dist))
    A, D = A * q, D * q
  end
  self.posing = { A = math.max(A, 0), D = D, from = Wi.Time[1], to = Wi.Time[2] }
  local Li = O.Lights
  if Li then
    local Dl = span(Li.Time) * (1 - 2 * expose.LIGHT_STAGGER)
    local half = Li.Size * s / 2
    half = math.min(half, (E.r - E.l) / 2, (E.t - E.b) / 2)
    -- Each light's growth within a tenth of TRAVEL_SPEED (smooth's steepest is 1.5).
    local grow = 1 - expose.LIGHT_FROM
    if half > EPS then grow = math.min(grow, 0.1 * self.vmax * Dl / (1.5 * half * math.sqrt(2))) end
    self.lightIn = { grow = math.max(grow, 0), D = Dl, step = span(Li.Time) * expose.LIGHT_STAGGER, from = Li.Time[1] }
    for n = 1, expose.LIGHTS do
      local x = self.bodyLeft + ((Li.X or 20) + (n - 1) * (Li.Step or 20)) * s
      local y = self.bodyTop - (Li.Y or 14) * s
      x = clamp(x, E.l + half, math.max(E.l + half, E.r - half))
      y = clamp(y, E.b + half, math.max(E.b + half, E.t - half))
      local light = { x = x, y = y, half = half, texture = self:take(LAYERS.light) }
      light.color = self:paint(light.texture, Li, "BLEND", Li.Textures[n])
      self.lights[n] = light
    end
  end
end

-- lightAt returns light n's own scale at t and its strength.
function runProto:lightAt(n, t)
  local P = self.lightIn
  local from = P.from + (n - 1) * P.step
  local a = math.min(ramp(from, from + P.D, t), self:awayAt(t))
  return 1 - P.grow * (1 - smoothstep(from, from + P.D, t)), a
end

-- sizes returns, for the frame tests, every part that grows: its size now and its full size.
function runProto:sizes(t)
  local out = {}
  if self.window then out.window = { (self:poseAt(t)), 1 } end
  for n = 1, #self.lights do out["light" .. n] = { (self:lightAt(n, t)), 1 } end
  for k, ghost in ipairs(self.ghosts) do out["ghost" .. k] = { (self:ghostAt(k, t)), 1 + ghost.grow } end
  return out
end

function runProto:drawWindow(t)
  local O = self.timing
  local k, dy = self:poseAt(t)
  local a = self:windowAt(t)
  local F = O.Focus.Time
  -- The sharp over the blurred: the blurred whole under a sharp coming in, gone only under a sharp one.
  local sharp = math.min(a, smoothstep(F[1], F[2], t))
  local blur = math.min(a, 1 - ramp(F[2], F[2] + expose.FADE_TIME, t))
  local function box(tex, q, alpha, color)
    if alpha <= 0 then
      tex:Hide()
      return
    end
    local l, tp = self:pose(q[1].x, q[1].y, k, dy)
    local r, b = self:pose(q[4].x, q[4].y, k, dy)
    if self:cut(tex, l, r, b, tp, q[1].u, q[4].u, q[1].v, q[4].v) then
      tint(tex, color, alpha)
    end
  end
  for _, c in ipairs(self.window.cells) do
    box(c.blur, c.v, blur, c.blurColor)
    box(c.sharp, c.v, sharp, c.sharpColor)
  end
  for _, q in ipairs(self.frame.pieces) do box(q.texture, q, a, q.color) end
  if self.shadow then
    local Sd = O.Shadow.Time
    local sa = math.min(smoothstep(Sd[1], Sd[2], t), 1 - smoothstep(O.Reveal[1], O.Reveal[2], t))
    for _, q in ipairs(self.shadow.pieces) do box(q.texture, q, sa, q.color) end
  end
  for n, light in ipairs(self.lights) do
    local m, la = self:lightAt(n, t)
    if la <= 0 then
      light.texture:Hide()
    else
      local x, y = self:pose(light.x, light.y, k, dy)
      local h = light.half * k * m
      if self:cut(light.texture, x - h, x + h, y - h, y + h, 0, 1, 0, 1) then
        tint(light.texture, light.color, la)
      end
    end
  end
  if self.glow then
    local Gt = O.Glow.Time
    local u = ramp(Gt[1], Gt[2], t)
    local ga = math.sin(math.pi * u) ^ 2
    local pieces = self.glow.pieces
    if ga <= 1e-12 then
      for _, p in ipairs(pieces) do p.texture:Hide() end
    else
      local l, r, b, tp = self:windowRect(t)
      local ring = self:glowPieces({ l = l, r = r, b = b, t = tp }, self.glow.sp, k, self.glow.inside * k)
      for n, p in ipairs(pieces) do
        local q = ring[n]
        if not q then
          p.texture:Hide()
        else
          self:quad(p.texture, q[1], q[2], q[3], q[4])
          tint(p.texture, p.color, ga)
        end
      end
    end
  end
end

function runProto:drawOpen(t)
  if self.veil then self:drawVeil(t) end
  if #self.ghosts > 0 then self:drawGhosts(t) end
  if self.window then self:drawWindow(t) end
end

function runProto:Draw(t)
  if not self.released then
    self:drawOpen(t)
  end
  local R = self.timing.Reveal
  return smoothstep(R[1], R[2], t)
end

function runProto:Unfold(t)
  return self:Draw(t)
end

function runProto:Raise(t)
  return self:Draw(t)
end

function runProto:Linger(t)
  self.elapsed = t or self.timing.Reveal[2]
  if self.released then
    return
  end
  if self.elapsed >= self.clear then
    self:Release()
    return
  end
  self:Draw(self.elapsed)
  expose.living[self] = true
  local driver = expose:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      expose:Step(elapsed)
    end)
  end
end

function expose:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

expose.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = expose.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function expose:Step(elapsed)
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
  expose.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(expose.pool, t)
  end
  self.taken, self.lights, self.ghosts = {}, {}, {}
  self.window, self.frame, self.shadow, self.veil, self.glow = nil, nil, nil, nil, nil
  self.own, self.lum = {}, {}
end

expose:Init()
