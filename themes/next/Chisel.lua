local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no chisel then, and HeraldHooks, finding no engine, leaves every panel
-- alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Chisel opens a Next panel as it is carved out of a block of stone, titan runes lighting up round it, and closes it
-- as it crumbles into a rockslide of gemstones and rubble (Panel.Chisel; the Races - Earthen theme; asked: "maybe open
-- is the window being carved out of a stone block with glowing titan runes lighting up, and close is it crumbling into a
-- rockslide of gemstones and rubble? be super creative here. go nuts."). The sibling of Herald.lua ... Hatch.lua: the
-- same contract, driven by HeraldHooks, the same means (pooled 1 x 1 quads on its own layer over every panel, their
-- corners moved with SetVertexOffset).
--
-- The tiles: the block's chunks and the body's cells are a mesh over the body, Across x Down, its inner corners moved up
-- to Jitter of a cell either way (those on an edge only along it, the body's corners still), so they tile the body
-- exactly as irregular rocks rather than squares (two close animations before this one left visible squares). Each tile
-- is a quad of its four corners, its art laid where it lies on the body. A moving tile turns and shrinks about its
-- middle, is held in by its own extent on each side (never larger than the body), may leave only by the inner side (by
-- its Reach, fading by its leading edge), and is drawn over the tiles at rest.
--
-- Opening (Unfold): a block of raw stone (Block) covers the body as its chunks, fading in over Appear. Titan runes (Runes)
-- light in turn round a ring in the body's middle over Light, each flaring up to full over its first half and settling
-- to REST over its second, a ring (Ring) lighting with them. The body's own art (Face) comes in under the block from
-- Appear's end to Carve's start, whole before any chunk leaves. Over Carve the chunks are knocked out top row first (the
-- row's share of Carve less Stagger, plus up to Stagger at random): each is pushed toward the inner side (Push), drops
-- (Gravity) to the floor and slides on, turns (Spin), shrinks and fades over Life, dust (Dust) puffing where it was.
-- The panel shows under the face over Reveal; the face, runes and ring fade over Away.
--
-- Closing (Raise): the body turns to cells of its own art (Cells) over In as the panel fades (Vanish) and hides (Hide).
-- Over Shake the cells tremble (Tremble units at most, dying in and out) and cracks of light (Cracks, one texture over the
-- whole body, added) run over them, out before Fall. Over Fall they give way from the bottom row up: each slides toward
-- the inner side (Slide), drops, turns, shrinks and fades over Life, throwing up a gem (Gems) and a stone (Rubble) at
-- Burst, which fall under their own Gravity, slide toward the inner side and turn, the gems glinting; dust puffs.
--
-- Small parts (runes, dust, gems, rubble) are held in by the body's outer side, top and bottom, fading as their leading
-- edge nears them; past the inner side they fade over their Reach. A run keeps the theme's spec, its art and its colors
-- as it began; the close draws at the panel's strength as it began. A panel on the left of the screen draws everything
-- mirrored about the middle of its body, the art of what tiles the body kept the right way round.
local chisel = {}
ns.Chisel = chisel
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, chisel)

chisel.Random = math.random
chisel.BUDGET = 0.95
-- A mesh's inner corners move less than this share of a cell (more could fold a tile).
chisel.MAX_JITTER = 0.4
-- A moving tile shrinks by this share over its Life.
chisel.SHRINK = 0.55
-- A rune settles at this share of its strength after flaring to full, FLARE larger at its flare's peak.
chisel.REST = 0.7
chisel.FLARE = 0.25
-- A cell trembles this many times a second (across; 1.3 times as often up and down).
chisel.TREMBLE_HZ = 18
-- A gem glints this many times a second.
chisel.TWINKLE = 4
-- Against a side it may not leave by, a small part fades over at least this many units as its leading edge nears it.
chisel.FADE = 12
-- The face comes in under the block over at least this long, and each rune lights over at least this long (found by the
-- bug review: shorter, either went from nothing to full in one frame).
chisel.MIN_SPAN = 0.03

chisel.KEYS = { Open = true, Close = true }
chisel.OPEN_KEYS = { Reveal = true, Away = true, Block = true, Face = true, Runes = true, Dust = true }
chisel.BLOCK_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, Across = true,
  Down = true, Jitter = true, Appear = true, Carve = true, Stagger = true, Life = true, Gravity = true, Push = true,
  Spin = true, Reach = true }
chisel.FACE_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true }
chisel.RUNES_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Frames = true, Count = true,
  Size = true, Radius = true, Light = true, Ring = true }
chisel.DUST_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Each = true, Size = true,
  Life = true, Rise = true, Spread = true }
chisel.CLOSE_KEYS = { Hide = true, Vanish = true, Cells = true, Gems = true, Rubble = true, Dust = true }
chisel.CELLS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, Across = true,
  Down = true, Jitter = true, In = true, Shake = true, Tremble = true, Cracks = true, CrackColor = true,
  CrackTile = true, Fall = true, Stagger = true, Life = true, Gravity = true, Slide = true, Spin = true, Reach = true }
chisel.DEBRIS_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Each = true, Size = true,
  Life = true, Burst = true, Gravity = true, Slide = true, Spin = true, Reach = true }

local N, SIZE, WINDOW, NAMES, RANGE = "number", "size", "window", "names", "range"
local DUST_KINDS = { Colors = NAMES, Alpha = N, Each = N, Size = SIZE, Life = N, Rise = N, Spread = N }
local DEBRIS_KINDS = { Colors = NAMES, Alpha = N, Each = N, Size = SIZE, Life = N, Burst = RANGE, Gravity = N,
  Slide = N, Spin = N, Reach = N }
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Block = "Open.Block", Face = "Open.Face", Runes = "Open.Runes",
    Dust = "Open.Dust" }, kinds = { Reveal = WINDOW, Away = WINDOW } },
  ["Open.Block"] = { keys = "BLOCK_KEYS", kinds = { Alpha = N, Tile = N, Across = N, Down = N, Jitter = "jitter?",
    Appear = WINDOW, Carve = WINDOW, Stagger = N, Life = N, Gravity = N, Push = N, Spin = N, Reach = N } },
  ["Open.Face"] = { keys = "FACE_KEYS", kinds = { Alpha = N, Tile = N } },
  ["Open.Runes"] = { keys = "RUNES_KEYS", kinds = { Alpha = N, Frames = N, Count = N, Size = N, Radius = N,
    Light = WINDOW, Ring = "texture?" } },
  ["Open.Dust"] = { keys = "DUST_KEYS", kinds = DUST_KINDS },
  Close = { keys = "CLOSE_KEYS", parts = { Cells = "Close.Cells", Gems = "Close.Gems", Rubble = "Close.Rubble",
    Dust = "Close.Dust" }, kinds = { Hide = N, Vanish = WINDOW } },
  ["Close.Cells"] = { keys = "CELLS_KEYS", kinds = { Alpha = N, Tile = N, Across = N, Down = N, Jitter = "jitter?",
    In = WINDOW, Shake = WINDOW, Tremble = N, Cracks = "texture?", CrackColor = "name?", CrackTile = N, Fall = WINDOW,
    Stagger = N, Life = N, Gravity = N, Slide = N, Spin = N, Reach = N } },
  ["Close.Gems"] = { keys = "DEBRIS_KEYS", kinds = DEBRIS_KINDS },
  ["Close.Rubble"] = { keys = "DEBRIS_KEYS", kinds = DEBRIS_KINDS },
  ["Close.Dust"] = { keys = "DUST_KEYS", kinds = DUST_KINDS },
}

local function add(list, path, needs)
  for _, need in ipairs(needs) do
    table.insert(list, { path .. "." .. need[1], need[2] })
  end
end

local NEEDS = { { "Open.Reveal", WINDOW }, { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW } }
add(NEEDS, "Open.Block", { { "Texture", "texture" }, { "Tile", "positive?" }, { "Across", "whole" }, { "Down", "whole" },
  { "Appear", WINDOW }, { "Carve", WINDOW }, { "Stagger", "nonnegative?" }, { "Life", "positive" },
  { "Gravity", "nonnegative?" }, { "Push", "nonnegative?" }, { "Spin", "number?" }, { "Reach", "nonnegative?" } })
add(NEEDS, "Open.Face", { { "Texture", "texture" }, { "Tile", "positive?" } })
add(NEEDS, "Open.Runes", { { "Texture", "texture" }, { "Frames", "whole" }, { "Count", "whole" }, { "Size", "positive" },
  { "Radius", "nonnegative?" }, { "Light", WINDOW } })
add(NEEDS, "Close.Cells", { { "Texture", "texture" }, { "Tile", "positive?" }, { "Across", "whole" },
  { "Down", "whole" }, { "In", WINDOW }, { "Shake", WINDOW }, { "Tremble", "nonnegative?" }, { "CrackTile", "positive?" },
  { "Fall", WINDOW }, { "Stagger", "nonnegative?" }, { "Life", "positive" }, { "Gravity", "nonnegative?" },
  { "Slide", "nonnegative?" }, { "Spin", "number?" }, { "Reach", "nonnegative?" } })
for _, path in ipairs({ "Open.Dust", "Close.Dust" }) do
  add(NEEDS, path, { { "Texture", "texture" }, { "Each", "whole" }, { "Size", SIZE }, { "Life", "positive" },
    { "Rise", "number?" }, { "Spread", "nonnegative?" } })
end
for _, path in ipairs({ "Close.Gems", "Close.Rubble" }) do
  add(NEEDS, path, { { "Texture", "texture" }, { "Each", "whole" }, { "Size", SIZE }, { "Life", "positive" },
    { "Gravity", "nonnegative?" }, { "Slide", "nonnegative?" }, { "Spin", "number?" }, { "Reach", "nonnegative?" } })
end

local MESSAGES = {
  [N] = "a number",
  [SIZE] = "two numbers more than nothing, the first no larger",
  [WINDOW] = "two numbers from 0, the first earlier",
  [NAMES] = "palette names",
  [RANGE] = "two numbers no less than nothing, the first no larger",
  ["jitter?"] = "from 0 to below " .. chisel.MAX_JITTER,
  whole = "a whole number more than nothing",
  positive = "more than nothing",
  ["positive?"] = "more than nothing",
  ["nonnegative?"] = "no less than nothing",
  ["number?"] = "a number",
  ["name?"] = "a palette name",
  texture = "a texture",
  ["texture?"] = "a texture",
}

local EPS = 1e-6

local function fits(kind, v)
  local two = type(v) == "table" and type(v[1]) == "number" and type(v[2]) == "number"
  if kind == N then
    return type(v) == "number"
  elseif kind == SIZE then
    return two and v[1] > 0 and v[1] <= v[2]
  elseif kind == RANGE then
    return two and v[1] >= 0 and v[1] <= v[2]
  elseif kind == WINDOW then
    -- From 0 (the Dracthyr review's lesson: a window from below 0 drew at part strength on the first frame).
    return two and v[1] >= 0 and v[1] < v[2]
  elseif kind == "jitter?" then
    return v == nil or (type(v) == "number" and v >= 0 and v < chisel.MAX_JITTER)
  elseif kind == "whole" then
    return type(v) == "number" and v >= 1 and v == math.floor(v)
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
  elseif kind == "texture?" then
    return v == nil or type(v) == "string" or type(v) == "number"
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

-- Check returns what a Panel.Chisel gets wrong, each as "Panel.Chisel.<path>: problem" (unknown keys, non-tables, kinds,
-- what a run needs, parts without what they belong to, the open's Reveal by BUDGET, the block up before carving starts
-- and carved before the panel shows, the runes lit on it meanwhile, the cells over the panel before it fades, shaking
-- after it has gone and falling once the cracks are out); empty for one with nothing wrong. Bad data is refused here
-- rather than drawn some way: the hooks turn themselves off for the session on any failure in a run. BetterBags' own
-- Check walks Texture and Color names, not the Colors lists or CrackColor: tools/spec/chisel_spec.lua resolves every
-- shipped theme's.
---@param spec table
---@return string[]
function chisel:Check(spec)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Chisel." .. path .. ": " .. text)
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
    return { "Panel.Chisel: a table" }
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
  local O = part(spec, "Open")
  if O and fits(WINDOW, O.Reveal) and O.Reveal[2] > self.BUDGET then
    problem("Open.Reveal", "ends by " .. self.BUDGET .. ", the second a bank waits for its panel")
  end
  for _, name in ipairs({ "Face", "Runes", "Dust" }) do
    needs(O, name, "Block", "Open." .. name, "it belongs to the block")
  end
  local Bl, Ru = part(O, "Block"), part(O, "Runes")
  local lasts = Bl or part(O, "Face") or Ru or part(O, "Dust")
  if lasts and not named["Open.Away"] and not fits(WINDOW, O.Away) then
    problem("Open.Away", MESSAGES[WINDOW])
  end
  local revealed = O and fits(WINDOW, O.Reveal)
  local appear = ok(Bl, "Appear", WINDOW) and Bl.Appear or nil
  local carve = ok(Bl, "Carve", WINDOW) and Bl.Carve or nil
  -- Strictly: the face comes in under the block between them, whole before any chunk leaves.
  if appear and carve and appear[2] >= carve[1] - EPS then
    problem("Open.Block.Appear", "ends before Carve starts: the body's art comes in under the block between them")
  elseif appear and carve and carve[1] - appear[2] < self.MIN_SPAN - EPS then
    problem("Open.Block.Carve", "from at least " .. self.MIN_SPAN .. " after Appear's end")
  end
  if ok(Ru, "Light", WINDOW) and ok(Ru, "Count", "whole") and span(Ru.Light) / Ru.Count < self.MIN_SPAN - EPS then
    problem("Open.Runes.Light", "at least " .. self.MIN_SPAN .. " a rune")
  end
  if carve and revealed and carve[2] > O.Reveal[1] + EPS then
    problem("Open.Block.Carve", "ends by Reveal's start: every chunk knocked out before the panel shows")
  end
  if carve and ok(Bl, "Stagger", "positive") and Bl.Stagger > span(carve) + EPS then
    problem("Open.Block.Stagger", "no longer than Carve")
  end
  if appear and ok(Ru, "Light", WINDOW) and Ru.Light[1] < appear[2] - EPS then
    problem("Open.Runes.Light", "from no earlier than the block's Appear end")
  end
  if revealed and ok(Ru, "Light", WINDOW) and Ru.Light[2] > O.Reveal[1] + EPS then
    problem("Open.Runes.Light", "ends by Reveal's start")
  end
  if lasts and revealed and fits(WINDOW, O.Away) and O.Away[1] < O.Reveal[2] - EPS then
    problem("Open.Away", "from no earlier than Reveal's end")
  end
  local C = part(spec, "Close")
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide + EPS then
    problem("Close.Vanish", "ends by Hide")
  end
  for _, name in ipairs({ "Gems", "Rubble", "Dust" }) do
    needs(C, name, "Cells", "Close." .. name, "it comes out of the cells")
  end
  local Ce = part(C, "Cells")
  if ok(Ce, "In", WINDOW) and fits(WINDOW, C.Vanish) and Ce.In[2] > C.Vanish[1] + EPS then
    problem("Close.Cells.In", "up by Vanish's start")
  end
  if ok(Ce, "Shake", WINDOW) and fits(WINDOW, C.Vanish) and Ce.Shake[1] < C.Vanish[2] - EPS then
    problem("Close.Cells.Shake", "from no earlier than Vanish's end: the panel gone from under the cells")
  end
  if ok(Ce, "Shake", WINDOW) and ok(Ce, "Fall", WINDOW) and Ce.Fall[1] < Ce.Shake[2] - EPS then
    problem("Close.Cells.Fall", "from no earlier than Shake's end: the cracks are out before a cell moves")
  end
  if ok(Ce, "Fall", WINDOW) and ok(Ce, "Stagger", "positive") and Ce.Stagger > span(Ce.Fall) + EPS then
    problem("Close.Cells.Stagger", "no longer than Fall")
  end
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4

---@class NextChiselRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesChiselRun')
end

function chisel:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function chisel:Spec()
  return style.Theme.Panel.Chisel or nil
end

function chisel:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function chisel:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

function chisel:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function chisel:OpenTime()
  return self:OpenLock()
end

function chisel:CloseTime()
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
    if O.Block or O.Face or O.Runes or O.Dust then last(O.Away[2]) end
    if O.Block ~= nil then
      last(O.Block.Carve[2] + O.Block.Life)
      if O.Dust ~= nil then last(O.Block.Carve[2] + O.Dust.Life) end
    end
    return clear
  end
  last(O.Hide)
  local Ce = O.Cells
  if Ce ~= nil then
    -- Every cell gives way by Fall's end; what it throws up is born as it does.
    last(Ce.Fall[2] + Ce.Life)
    for _, name in ipairs({ "Gems", "Rubble", "Dust" }) do
      if O[name] ~= nil then last(Ce.Fall[2] + O[name].Life) end
    end
  end
  return clear
end

function chisel:ClearTime(phase)
  return clearOf(self:Spec(), phase)
end

function chisel:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(37)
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
  return range[1] + (range[2] - range[1]) * chisel.Random()
end

local function smoothstep(e0, e1, x)
  local t = clamp((x - e0) / (e1 - e0), 0, 1)
  return t * t * (3 - 2 * t)
end

local function lerp(a, b, f)
  return a + (b - a) * f
end

local function take(drawLayer, sublevel)
  local t = table.remove(chisel.pool)
  if t == nil then
    local layer = chisel:Layer()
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

function runProto:take(drawLayer, sublevel)
  local t = take(drawLayer, sublevel)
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

-- Draw layers (ARTWORK sublevels), back to front: a moving tile over those at rest.
local LAYERS = { face = 0, chunk = 1, moving = 2, dust = 5, ring = 6, rune = 7, cell = 0, cracks = 1, rubble = 3,
  gem = 4 }

function chisel:Begin(panel, phase)
  local S = self:Spec()
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    bottom = top - height, right = left + width,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, clear = clearOf(S, phase), elapsed = 0,
    chunks = {}, cells = {}, runes = {}, dust = {}, gems = {}, rubble = {}, taken = {},
    -- The panel's strength as it begins: a panel closed part shown crumbles at that strength.
    strength = phase == "Close" and panel.frame and panel.frame:GetAlpha() or 1,
  }, { __index = runProto })
  -- Where the panel's own fill starts, the origin of its art's tiling (BetterBags next/panel.lua FillRect), before the
  -- pieces' art is worked out.
  if type(panel.FillRect) == "function" then
    local fl, ft = panel:FillRect()
    if type(fl) == "number" and type(ft) == "number" then
      run.fillLeft, run.fillTop = fl, ft
    end
  end
  local ok, err = pcall(phase == "Open" and run.beginOpen or run.beginClose, run)
  if not ok then
    run:Release()
    error(err, 0)
  end
  return run
end

-- art returns a point's place on art tiling the body: tile units to a repeat from where the panel's own fill starts on
-- the screen, its top left (BetterBags next/panel.lua panelProto:FillRect: it reaches past a docked body's screen-edge
-- side, past the theme's fill inset, and the client tiles the fill's art from its own corner), else from the body's, so
-- what carries the body's art hands over to the fill without a jump on the bank; with no tile, the body's share from
-- its corner. x is measured on the screen, so a mirrored panel's art is the right way round (the fill's never mirrors).
function runProto:art(x, y, tile)
  local sx = self.mirrored and 2 * self.axis - x or x
  if tile then
    return (sx - (self.fillLeft or self.bodyLeft)) / tile, ((self.fillTop or self.bodyTop) - y) / tile
  end
  return (sx - self.bodyLeft) / self.w, (self.bodyTop - y) / self.h
end

-- tiles lays Across x Down tiles over the body on a mesh whose inner corners are moved up to Jitter of a cell (those on
-- an edge only along it), each with its corners (UL, LL, UR, LR), their art where they lie, its middle, and its row (j,
-- 1 at the top) and column (i, 1 at the inner side); the mesh is kept as self.mesh[j][i], from 0.
function runProto:tiles(T, list, drawLayer, tile)
  local A, D, J = T.Across, T.Down, T.Jitter or 0
  local cw, ch = self.w / A, self.h / D
  local m = {}
  for j = 0, D do
    m[j] = {}
    for i = 0, A do
      local jx, jy = 2 * chisel.Random() - 1, 2 * chisel.Random() - 1
      local x, y = self.bodyLeft + cw * i, self.bodyTop - ch * j
      if i > 0 and i < A then x = x + jx * J * cw end
      if j > 0 and j < D then y = y + jy * J * ch end
      m[j][i] = { x = x, y = y }
    end
  end
  self.mesh = m
  local paintColor
  for j = 1, D do
    for i = 1, A do
      local pts = { m[j - 1][i - 1], m[j][i - 1], m[j - 1][i], m[j][i] }
      local c = { i = i, j = j, pts = {}, uv = {}, x = 0, y = 0, cw = cw, ch = ch,
        sign = ((j - 1) * A + i) % 2 == 0 and 1 or -1, texture = self:take("ARTWORK", drawLayer),
        phase = 2 * math.pi * chisel.Random(), phase2 = 2 * math.pi * chisel.Random() }
      for k, p in ipairs(pts) do
        c.x, c.y = c.x + p.x / 4, c.y + p.y / 4
        local u, v = self:art(p.x, p.y, tile)
        c.uv[k] = { u = u, v = v }
      end
      for k, p in ipairs(pts) do
        c.pts[k] = { p.x - c.x, p.y - c.y }
      end
      paintColor = paint(c.texture, T, "BLEND", nil, true)
      table.insert(list, c)
    end
  end
  return paintColor
end

-- starts gives each tile its start: rows in order (from the top, or from the bottom), the row's share of the window less
-- Stagger, plus up to Stagger at random, so every tile starts inside the window.
local function starts(list, D, window, stagger, fromBottom)
  stagger = math.min(stagger or 0, span(window))
  for _, c in ipairs(list) do
    local row = fromBottom and D - c.j or c.j - 1
    local share = D > 1 and row / (D - 1) or 0
    c.start = window[1] + (span(window) - stagger) * share + stagger * chisel.Random()
  end
end

function runProto:beginBits(M, list, drawLayer, blend, born)
  local names = M.Colors or { "White" }
  local n = 0
  for _, c in ipairs(self.tiles_) do
    for _ = 1, M.Each do
      n = n + 1
      local t = self:take("ARTWORK", drawLayer)
      local b = { tile = c, texture = t, color = paint(t, M, blend, names[(n - 1) % #names + 1]), born = c.start,
        x = c.x + (chisel.Random() - 0.5) * 0.6 * c.cw, y = c.y + (chisel.Random() - 0.5) * 0.6 * c.ch,
        size = between(M.Size) * self.s, phase = 2 * math.pi * chisel.Random(),
        turn = chisel.Random() < 0.5 and -1 or 1 }
      born(b)
      table.insert(list, b)
    end
  end
end

function runProto:beginDust(Du)
  self:beginBits(Du, self.dust, LAYERS.dust, "BLEND", function(b)
    b.dir = chisel.Random() < 0.5 and -1 or 1
  end)
end

function runProto:beginOpen()
  local O = self.timing
  local Bl, Fa, Ru, Du = O.Block, O.Face, O.Runes, O.Dust
  if Fa ~= nil then
    self.face = self:take("ARTWORK", LAYERS.face)
    self.faceColor = paint(self.face, Fa, "BLEND", nil, true)
  end
  if Bl == nil then
    return
  end
  self.blockColor = self:tiles(Bl, self.chunks, LAYERS.chunk, Bl.Tile and Bl.Tile * self.s)
  starts(self.chunks, Bl.Down, Bl.Carve, Bl.Stagger, false)
  self.tiles_ = self.chunks
  if Ru ~= nil then
    local frames = Ru.Frames
    for i = 1, Ru.Count do
      local t = self:take("ARTWORK", LAYERS.rune)
      self.runeColor = paint(t, Ru, "ADD")
      table.insert(self.runes, { i = i, texture = t, frame = (i - 1) % frames + 1 })
    end
    if Ru.Ring ~= nil then
      self.ring = self:take("ARTWORK", LAYERS.ring)
      paint(self.ring, Ru, "ADD", nil, false, Ru.Ring)
    end
  end
  if Du ~= nil then
    self:beginDust(Du)
  end
end

function runProto:beginClose()
  local C = self.timing
  local Ce, Ge, Rb, Du = C.Cells, C.Gems, C.Rubble, C.Dust
  if Ce == nil then
    return
  end
  self.cellColor = self:tiles(Ce, self.cells, LAYERS.cell, Ce.Tile and Ce.Tile * self.s)
  starts(self.cells, Ce.Down, Ce.Fall, Ce.Stagger, true)
  self.tiles_ = self.cells
  if Ce.Cracks ~= nil then
    self.cracks = self:take("ARTWORK", LAYERS.cracks)
    self.crackColor = paint(self.cracks, Ce, "ADD", Ce.CrackColor or Ce.Color, true, Ce.Cracks, "ADD")
  end
  for _, pair in ipairs({ { Ge, self.gems, LAYERS.gem }, { Rb, self.rubble, LAYERS.rubble } }) do
    local M = pair[1]
    if M ~= nil then
      self:beginBits(M, pair[2], pair[3], "BLEND", function(b)
        -- Thrown up and out (60 to 120 degrees), sliding toward the inner side.
        local speed = between(M.Burst or { 0, 0 }) * self.s
        local angle = math.rad(60 + 60 * chisel.Random())
        b.vx, b.vy = speed * math.cos(angle) - (M.Slide or 0) * self.s, speed * math.sin(angle)
      end)
    end
  end
  if Du ~= nil then
    self:beginDust(Du)
  end
end

-- quad draws a texture with its corners UL a, LL b, UR c, LR d (mirrored), turned over when both triangles the client
-- draws (UL LL UR, LR UR LL) together come out the wrong way round (one alone has no area when two corners meet). The
-- client splits a quad along LL-UR: a jittered tile with a corner across that diagonal would fold, one triangle drawn
-- inverted over its neighbour (found by the bug review, about one close in 430 at Jitter 0.3), so such a quad has its
-- corners named round by one (UL b, LL d, UR a, LR c), splitting it along its other diagonal, inside it.
local function windings(a, b, c, d)
  return (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x), (c.x - d.x) * (b.y - d.y) - (c.y - d.y) * (b.x - d.x)
end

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

-- tiledBox draws a texture over a rectangle of the body, its art tiling the body from the panel's fill's corner (u and
-- v straight from art, never reordered: a mirrored panel's art then reads the right way round).
function runProto:tiledBox(t, x0, x1, y0, y1, tile)
  local u0, v0 = self:art(x0, y1, tile)
  local u1, v1 = self:art(x1, y0, tile)
  self:box(t, x0, x1, y0, y1, u0, u1, v0, v1)
end

-- turned draws a texture w x h about x, y, turned by angle (radians, counterclockwise).
function runProto:turned(t, x, y, w, h, angle)
  local c, s = math.cos(angle), math.sin(angle)
  local function at(dx, dy, u, v)
    return { x = x + dx * c - dy * s, y = y + dx * s + dy * c, u = u, v = v }
  end
  self:quad(t, at(-w / 2, h / 2, 0, 0), at(-w / 2, -h / 2, 0, 1), at(w / 2, h / 2, 1, 0), at(w / 2, -h / 2, 1, 1))
end

-- reachOf returns how strongly something at x, its leading edge lead in from it, shows past the body's inner side
-- (unmirrored: its left): fully while its leading edge is in the body, fading over the reach, nothing once that edge has
-- passed it.
function runProto:reachOf(reach, x, half)
  local edge = self.bodyLeft - reach
  local lead = x - half
  if lead >= self.bodyLeft or reach <= 0 then
    return lead >= self.bodyLeft - EPS and 1 or 0
  end
  return clamp((lead - edge) / reach, 0, 1)
end

-- held keeps a small part at x, y, ex and ey its half extents, inside the body but by its inner side: against the outer
-- side, the top and the bottom it is held in, fading as its leading edge nears them (over half its larger half extent,
-- at least FADE units); past the inner side it fades over reach (reachOf), or with no reach it is held in there too.
-- Returns its place and how strongly it shows.
function runProto:held(x, y, ex, ey, reach)
  local band = math.max(math.max(ex, ey) * 0.5, chisel.FADE * self.s)
  local shows = clamp((self.right - (x + ex)) / band, 0, 1) * clamp((self.bodyTop - (y + ey)) / band, 0, 1)
    * clamp(((y - ey) - self.bottom) / band, 0, 1)
  if (reach or 0) > 0 then
    shows = shows * self:reachOf(reach, x, ex)
  else
    -- No reach: the inner side holds it in as the others do (dust drifting in blinked out there at 0.96).
    shows = shows * clamp(((x - ex) - self.bodyLeft) / band, 0, 1)
    x = math.max(x, self.bodyLeft + ex)
  end
  x = math.min(x, self.right - ex)
  y = clamp(y, self.bottom + ey, math.max(self.bottom + ey, self.bodyTop - ey))
  return x, y, shows
end

-- drawTile draws a tile moved dx, dy from its place, turned angle about its middle and shrunk to k: held in on each side
-- by its own extent there (never larger than the body), leaving only by the inner side by reach (with none, held in there
-- too). Returns how strongly it shows there (1 inside the body).
function runProto:drawTile(c, dx, dy, angle, k, reach)
  local cs, sn = math.cos(angle), math.sin(angle)
  local pts = {}
  local xl, xr, yb, yt = 0, 0, 0, 0
  for n, p in ipairs(c.pts) do
    local x, y = (p[1] * cs - p[2] * sn) * k, (p[1] * sn + p[2] * cs) * k
    pts[n] = { x, y }
    xl, xr, yb, yt = math.min(xl, x), math.max(xr, x), math.min(yb, y), math.max(yt, y)
  end
  local fit = math.min(1, self.w / (xr - xl), self.h / (yt - yb))
  if fit < 1 then
    for _, p in ipairs(pts) do
      p[1], p[2] = p[1] * fit, p[2] * fit
    end
    xl, xr, yb, yt = xl * fit, xr * fit, yb * fit, yt * fit
  end
  local x = math.min(c.x + dx, self.right - xr)
  local y = clamp(c.y + dy, self.bottom - yb, math.max(self.bottom - yb, self.bodyTop - yt))
  local function at(n)
    return { x = x + pts[n][1], y = y + pts[n][2], u = c.uv[n].u, v = c.uv[n].v }
  end
  if (reach or 0) <= 0 then
    -- No reach: held in at the inner side as at the others (found by the bug review: tiles blinked out there).
    x = math.max(x, self.bodyLeft - xl)
  end
  self:quad(c.texture, at(UL), at(LL), at(UR), at(LR))
  return self:reachOf(reach or 0, x, -xl)
end

-- moveOf returns where a tile has gone a seconds after it started: pushed or sliding toward the inner side at side
-- units a second, dropped under gravity, turned, shrunk; and how strongly it shows for its life.
function runProto:moveOf(c, T, a, side)
  local s = self.s
  local dx = -side * s * a
  local dy = -0.5 * (T.Gravity or 0) * s * a * a
  local angle = c.sign * math.rad(T.Spin or 0) * a
  local k = 1 - chisel.SHRINK * math.min(a / T.Life, 1)
  return dx, dy, angle, k, 1 - smoothstep(0.4 * T.Life, T.Life, a)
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

function runProto:drawDust(Du, t, strength)
  for _, d in ipairs(self.dust) do
    local age = t - d.born
    if age < 0 or age >= Du.Life - EPS then
      d.texture:Hide()
    else
      local size = d.size * lerp(0.6, 1.4, age / Du.Life)
      local x = d.x + d.dir * (Du.Spread or 0) * self.s * age
      local y = d.y + (Du.Rise or 0) * self.s * age
      local shows
      x, y, shows = self:held(x, y, size / 2, size / 2, 0)
      local a = math.sin(math.pi * age / Du.Life) * shows * strength
      if a <= 0 then
        d.texture:Hide()
      else
        self:box(d.texture, x - size / 2, x + size / 2, y - size / 2, y + size / 2)
        tint(d.texture, d.color, a)
      end
    end
  end
end

function runProto:drawOpen(t)
  local O = self.timing
  local away = O.Away and 1 - smoothstep(O.Away[1], O.Away[2], t) or 1
  local Bl, Fa, Ru, Du = O.Block, O.Face, O.Runes, O.Dust
  if Fa ~= nil then
    -- In under the block between its Appear end and Carve's start: whole before any chunk leaves.
    local shown = (Bl and smoothstep(Bl.Appear[2], Bl.Carve[1], t) or 1) * away
    if shown <= 0 then
      self.face:Hide()
    else
      self:tiledBox(self.face, self.bodyLeft, self.right, self.bottom, self.bodyTop, Fa.Tile and Fa.Tile * self.s)
      tint(self.face, self.faceColor, shown)
    end
  end
  if Bl == nil then
    return
  end
  local appear = smoothstep(Bl.Appear[1], Bl.Appear[2], t)
  local reach = (Bl.Reach or 0) * self.s
  for _, c in ipairs(self.chunks) do
    local a = t - c.start
    if appear <= 0 or a >= Bl.Life - EPS then
      c.texture:Hide()
    elseif a <= 0 then
      c.texture:SetDrawLayer("ARTWORK", LAYERS.chunk)
      self:drawTile(c, 0, 0, 0, 1, reach)
      tint(c.texture, self.blockColor, appear)
    else
      c.texture:SetDrawLayer("ARTWORK", LAYERS.moving)
      local dx, dy, angle, k, life = self:moveOf(c, Bl, a, Bl.Push or 0)
      local shows = self:drawTile(c, dx, dy, angle, k, reach)
      if life * shows <= 0 then
        c.texture:Hide()
      else
        tint(c.texture, self.blockColor, life * shows)
      end
    end
  end
  if Ru ~= nil then
    local small = math.min(self.w, self.h)
    local size = math.min(Ru.Size * self.s, small / (1 + chisel.FLARE))
    local radius = math.max(0, math.min((Ru.Radius or 0) * self.s, small / 2 - 0.5 * size * (1 + chisel.FLARE)))
    local slot = span(Ru.Light) / Ru.Count
    local lit = 0
    for _, r in ipairs(self.runes) do
      local u = (t - (Ru.Light[1] + slot * (r.i - 1))) / slot
      local on = u >= 1 and chisel.REST or smoothstep(0, 0.5, u) * (1 - (1 - chisel.REST) * smoothstep(0.5, 1, u))
      lit = lit + (u > 0 and on or 0) / Ru.Count
      local a = on * away
      if u <= 0 or a <= 0 then
        r.texture:Hide()
      else
        local angle = math.pi / 2 - 2 * math.pi * (r.i - 1) / Ru.Count
        local x, y = self.cx + radius * math.cos(angle), self.cy + radius * math.sin(angle)
        local now = size * (1 + chisel.FLARE * math.sin(math.pi * clamp(u, 0, 1)))
        local F = Ru.Frames
        self:box(r.texture, x - now / 2, x + now / 2, y - now / 2, y + now / 2, (r.frame - 1) / F, r.frame / F)
        tint(r.texture, self.runeColor, a)
      end
    end
    if self.ring ~= nil then
      local a = lit * away
      local d = math.min(2 * radius, small)
      if a <= 0 or d < 1 then
        self.ring:Hide()
      else
        self:box(self.ring, self.cx - d / 2, self.cx + d / 2, self.cy - d / 2, self.cy + d / 2)
        tint(self.ring, self.runeColor, a)
      end
    end
  end
  if Du ~= nil then
    self:drawDust(Du, t, 1)
  end
end

function runProto:drawBits(M, list, t, strength, twinkle)
  local reach = (M.Reach or 0) * self.s
  for _, b in ipairs(list) do
    local age = t - b.born
    if age < 0 or age >= M.Life - EPS then
      b.texture:Hide()
    else
      local half = b.size * math.sqrt(2) / 2
      local x = b.x + b.vx * age
      local y = b.y + b.vy * age - 0.5 * (M.Gravity or 0) * self.s * age * age
      local shows
      x, y, shows = self:held(x, y, half, half, reach)
      local life = age / M.Life
      local glint = twinkle and 0.75 + 0.25 * math.sin(2 * math.pi * chisel.TWINKLE * age + b.phase) or 1
      local a = smoothstep(0, 0.1, life) * (1 - smoothstep(0.5, 1, life)) * glint * shows * strength
      if a <= 0 then
        b.texture:Hide()
      else
        self:turned(b.texture, x, y, b.size, b.size, b.turn * math.rad(M.Spin or 0) * age + b.phase)
        tint(b.texture, b.color, a)
      end
    end
  end
end

function runProto:drawClose(t)
  local C = self.timing
  local strength = self.strength
  local Ce, Ge, Rb, Du = C.Cells, C.Gems, C.Rubble, C.Dust
  if Ce == nil then
    return
  end
  local come = smoothstep(Ce.In[1], Ce.In[2], t)
  local reach = (Ce.Reach or 0) * self.s
  local S = Ce.Shake
  local shaking = math.sin(math.pi * clamp((t - S[1]) / span(S), 0, 1))
  local tremble = (Ce.Tremble or 0) * self.s * shaking
  for _, c in ipairs(self.cells) do
    local a = t - c.start
    if come <= 0 or a >= Ce.Life - EPS then
      c.texture:Hide()
    elseif a <= 0 then
      c.texture:SetDrawLayer("ARTWORK", LAYERS.cell)
      local w = 2 * math.pi * chisel.TREMBLE_HZ * t
      local shows = self:drawTile(c, tremble * math.sin(w + c.phase), tremble * math.sin(1.3 * w + c.phase2), 0, 1,
        reach)
      tint(c.texture, self.cellColor, come * shows * strength)
    else
      c.texture:SetDrawLayer("ARTWORK", LAYERS.moving)
      local dx, dy, angle, k, life = self:moveOf(c, Ce, a, Ce.Slide or 0)
      local shows = self:drawTile(c, dx, dy, angle, k, reach)
      if come * life * shows <= 0 then
        c.texture:Hide()
      else
        tint(c.texture, self.cellColor, come * life * shows * strength)
      end
    end
  end
  if self.cracks ~= nil then
    local a = smoothstep(S[1], S[1] + 0.4 * span(S), t) * (1 - smoothstep(S[2] - 0.25 * span(S), S[2], t)) * strength
    if t <= S[1] or t >= S[2] or a <= 0 then
      self.cracks:Hide()
    else
      self:tiledBox(self.cracks, self.bodyLeft, self.right, self.bottom, self.bodyTop,
        (Ce.CrackTile or Ce.Tile) and (Ce.CrackTile or Ce.Tile) * self.s)
      tint(self.cracks, self.crackColor, a)
    end
  end
  if Rb ~= nil then
    self:drawBits(Rb, self.rubble, t, strength, false)
  end
  if Ge ~= nil then
    self:drawBits(Ge, self.gems, t, strength, true)
  end
  if Du ~= nil then
    self:drawDust(Du, t, strength)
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
  chisel.living[self] = true
  local driver = chisel:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      chisel:Step(elapsed)
    end)
  end
end

function chisel:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

chisel.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = chisel.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function chisel:Step(elapsed)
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
  chisel.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(chisel.pool, t)
  end
  self.face, self.ring, self.cracks, self.tiles_ = nil, nil, nil, nil
  self.chunks, self.cells, self.runes, self.dust, self.gems, self.rubble, self.taken = {}, {}, {}, {}, {}, {}, {}
end

chisel:Init()
