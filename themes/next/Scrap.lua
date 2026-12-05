local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no scrap then, and HeraldHooks, finding no engine, leaves every panel
-- alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Scrap opens a Next panel booting up under a holographic scan and a HUD, and closes it taken apart by little robot
-- arms and fed into a scrap compactor (Panel.Scrap; the Races - Mechagnome theme; asked: "maybe open is a holographic
-- scan-line booting the window up with a HUD, and close is it being disassembled by little robot arms and fed into a
-- scrap compactor? be super creative here. go nuts."). The sibling of Herald.lua ... Tide.lua: the same contract, driven
-- by HeraldHooks, the same means (pooled 1 x 1 quads on its own layer over every panel, their corners moved with
-- SetVertexOffset).
--
-- Opening (Unfold): a scan line (Scan, a strip Height tall about its front) sweeps down the body over Sweep, slowing at
-- both ends, and leaves a wireframe hologram behind it (Holo, tiled, shimmering smoothly: Shimmer's depth, at most three
-- times a second, never a strobe). A second pass (Render) sweeps down after it, drawing the body's own art over the
-- wireframe behind a fainter line of its own (Line, a share of the scan's strength), never past the scan. HUD brackets
-- (Hud) lock on from the middle out to the body's corners over Time; a loading bar (Load) fills from the inner side in
-- Steps over its Time, its Track behind it; data bits (Bits) rise only where the scan has passed. The panel shows under
-- it all over Reveal, and the hologram, the HUD and the bar fade over Away.
--
-- Closing (Raise): the body turns to Across x Down plates of its own art (Plates) over In as the panel fades (Vanish) and
-- hides (Hide), each bolted at its corners (Bolts), its seams lit (Edge). Rails come up down the body's sides with an
-- arm on each (Arms: Count 1 or 2; one takes everything from the inner side) and the bin along its bottom (Compactor)
-- over Arms.In. Alone on the driver: each arm takes its half of the plates, top row first and nearest its rail first,
-- Take's span over their count apart: it reaches its claw to the plate (Reach of Each), pries it loose (Grab of Each: it
-- shrinks by Pry) as its bolts pop off flying out and spinning, and carries it shrunk to Carry and tilted Tilt to its
-- lane beside the rail (the rest of Each); there it lets go and the plate falls (Fall) into the bin, behind its front.
-- Each arm is a carriage on its rail at the claw's height and two struts of one length, the elbow up where there is room
-- and down where there is not. Then the bin's rams crush the scrap in Strokes (each slams in and part way back, the last
-- all the way) over Crush, the mass between them squeezed into a cube, sparks (Sparks) flying; over Eject the cube drops
-- out through the body's bottom and the rams pull back; the rails, arms and bin fade over Close.Away.
--
-- A run keeps the theme's spec, its art and its colors as it began. A panel on the left of the screen draws everything
-- mirrored about the middle of its body, the art of what tiles the body kept the right way round. Nothing is drawn past
-- the body: what turns (a bolt, a claw, a carried plate) is kept in by its half diagonal.
local scrap = {}
ns.Scrap = scrap
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, scrap)

scrap.Random = math.random
scrap.BUDGET = 0.95
-- The claw's art: four frames side by side, open, closed, a joint's hub, and one left blank.
scrap.CLAW_FRAMES = 4
-- The shimmer's most a second: a shimmer of a large area, never a flash (WCAG 2.3.1 counts three a second).
scrap.SHIMMER_RATE = 3

scrap.KEYS = { Open = true, Close = true }
scrap.OPEN_KEYS = { Reveal = true, Away = true, Scan = true, Holo = true, Render = true, Hud = true, Load = true,
  Bits = true }
scrap.SCAN_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Height = true, Sweep = true }
scrap.HOLO_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, Shimmer = true }
scrap.RENDER_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, Sweep = true,
  Line = true }
scrap.HUD_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Time = true }
scrap.LOAD_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Track = true, Height = true,
  Inset = true, Y = true, Time = true, Steps = true }
scrap.MOTES_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Born = true, Life = true, Rise = true, Drift = true }
scrap.CLOSE_KEYS = { Hide = true, Vanish = true, Away = true, Plates = true, Bolts = true, Arms = true,
  Compactor = true, Sparks = true }
scrap.PLATES_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, Across = true,
  Down = true, In = true, Edge = true, EdgeColor = true, Pry = true }
scrap.BOLTS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Inset = true,
  Life = true, Fly = true, Spin = true }
scrap.ARMS_KEYS = { Texture = true, Claw = true, Rail = true, Color = true, Alpha = true, BlendMode = true,
  RailWidth = true, Width = true, ClawSize = true, Count = true, Tile = true, In = true, Take = true, Each = true,
  Reach = true, Grab = true, Carry = true, Tilt = true, Fall = true }
scrap.COMPACTOR_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Height = true, Tile = true,
  Jaw = true, JawWidth = true, Crush = true, Strokes = true, Cube = true, CubeSize = true, Eject = true }

local N, SIZE, WINDOW, NAMES = "number", "size", "window", "names"
local MOTES = { keys = "MOTES_KEYS", kinds = { Colors = NAMES, Alpha = N, Count = N, Size = SIZE, Born = WINDOW,
  Life = N, Rise = N, Drift = N } }
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Scan = "Open.Scan", Holo = "Open.Holo", Render = "Open.Render",
    Hud = "Open.Hud", Load = "Open.Load", Bits = "Open.Bits" }, kinds = { Reveal = WINDOW, Away = WINDOW } },
  ["Open.Scan"] = { keys = "SCAN_KEYS", kinds = { Alpha = N, Height = N, Sweep = WINDOW } },
  ["Open.Holo"] = { keys = "HOLO_KEYS", kinds = { Alpha = N, Tile = N, Shimmer = "shimmer" } },
  ["Open.Render"] = { keys = "RENDER_KEYS", kinds = { Alpha = N, Tile = N, Sweep = WINDOW, Line = N } },
  ["Open.Hud"] = { keys = "HUD_KEYS", kinds = { Alpha = N, Size = N, Time = WINDOW } },
  ["Open.Load"] = { keys = "LOAD_KEYS", kinds = { Alpha = N, Height = N, Inset = N, Y = N, Time = WINDOW,
    Steps = N } },
  ["Open.Bits"] = MOTES,
  Close = { keys = "CLOSE_KEYS", parts = { Plates = "Close.Plates", Bolts = "Close.Bolts", Arms = "Close.Arms",
    Compactor = "Close.Compactor", Sparks = "Close.Sparks" }, kinds = { Hide = N, Vanish = WINDOW, Away = WINDOW } },
  ["Close.Plates"] = { keys = "PLATES_KEYS", kinds = { Alpha = N, Tile = N, Across = N, Down = N, In = WINDOW,
    Pry = N } },
  ["Close.Bolts"] = { keys = "BOLTS_KEYS", kinds = { Alpha = N, Size = N, Inset = N, Life = N, Fly = N, Spin = N } },
  ["Close.Arms"] = { keys = "ARMS_KEYS", kinds = { Alpha = N, RailWidth = N, Width = N, ClawSize = N, Count = N,
    Tile = N, In = WINDOW, Take = WINDOW, Each = N, Reach = N, Grab = N, Carry = N, Tilt = N, Fall = N } },
  ["Close.Compactor"] = { keys = "COMPACTOR_KEYS", kinds = { Alpha = N, Height = N, Tile = N, JawWidth = N,
    Crush = WINDOW, Strokes = N, CubeSize = N, Eject = WINDOW } },
  ["Close.Sparks"] = MOTES,
}

local NEEDS = {
  { "Open.Reveal", WINDOW },
  { "Open.Scan.Texture", "texture" }, { "Open.Scan.Height", "positive" }, { "Open.Scan.Sweep", WINDOW },
  { "Open.Holo.Texture", "texture" }, { "Open.Holo.Tile", "positive?" }, { "Open.Holo.Shimmer", "shimmer?" },
  { "Open.Render.Texture", "texture" }, { "Open.Render.Tile", "positive?" }, { "Open.Render.Sweep", WINDOW },
  { "Open.Render.Line", "share0?" },
  { "Open.Hud.Texture", "texture" }, { "Open.Hud.Size", "positive" }, { "Open.Hud.Time", WINDOW },
  { "Open.Load.Texture", "texture" }, { "Open.Load.Height", "positive" }, { "Open.Load.Inset", "nonnegative?" },
  { "Open.Load.Y", "nonnegative?" }, { "Open.Load.Time", WINDOW }, { "Open.Load.Steps", "whole?" },
  { "Open.Load.Track", "name?" },
  { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW },
  { "Close.Plates.Texture", "texture" }, { "Close.Plates.Tile", "positive?" }, { "Close.Plates.Across", "whole" },
  { "Close.Plates.Down", "whole" }, { "Close.Plates.In", WINDOW }, { "Close.Plates.Edge", "texture?" },
  { "Close.Plates.EdgeColor", "name?" }, { "Close.Plates.Pry", "share0?" },
  { "Close.Bolts.Texture", "texture" }, { "Close.Bolts.Size", "positive" }, { "Close.Bolts.Inset", "nonnegative?" },
  { "Close.Bolts.Life", "positive" }, { "Close.Bolts.Fly", "nonnegative?" }, { "Close.Bolts.Spin", "number?" },
  { "Close.Arms.Texture", "texture" }, { "Close.Arms.Claw", "texture" }, { "Close.Arms.Rail", "texture" },
  { "Close.Arms.RailWidth", "positive" }, { "Close.Arms.Width", "positive" }, { "Close.Arms.ClawSize", "positive" },
  { "Close.Arms.Count", "arms" }, { "Close.Arms.Tile", "positive?" }, { "Close.Arms.In", WINDOW },
  { "Close.Arms.Take", WINDOW }, { "Close.Arms.Each", "positive" }, { "Close.Arms.Reach", "positive" },
  { "Close.Arms.Grab", "positive" }, { "Close.Arms.Carry", "carry" }, { "Close.Arms.Tilt", "number?" },
  { "Close.Arms.Fall", "positive" },
  { "Close.Compactor.Texture", "texture" }, { "Close.Compactor.Height", "positive" },
  { "Close.Compactor.Tile", "positive?" }, { "Close.Compactor.Jaw", "texture" },
  { "Close.Compactor.JawWidth", "positive" }, { "Close.Compactor.Crush", WINDOW },
  { "Close.Compactor.Strokes", "whole" }, { "Close.Compactor.Cube", "texture" },
  { "Close.Compactor.CubeSize", "positive" }, { "Close.Compactor.Eject", WINDOW },
}
for _, path in ipairs({ "Open.Bits", "Close.Sparks" }) do
  for _, need in ipairs({ { ".Texture", "texture" }, { ".Count", "whole" }, { ".Size", SIZE }, { ".Born", WINDOW },
    { ".Life", "positive" }, { ".Rise", "nonnegative?" }, { ".Drift", "nonnegative?" } }) do
    table.insert(NEEDS, { path .. need[1], need[2] })
  end
end

local MESSAGES = {
  [N] = "a number",
  [SIZE] = "two numbers more than nothing, the first no larger",
  [WINDOW] = "two numbers, the first earlier",
  [NAMES] = "palette names",
  shimmer = "how deep (0 to 1) and how many a second (0 to 3)",
  ["shimmer?"] = "how deep (0 to 1) and how many a second (0 to 3)",
  whole = "a whole number more than nothing",
  ["whole?"] = "a whole number more than nothing",
  positive = "more than nothing",
  ["positive?"] = "more than nothing",
  ["nonnegative?"] = "no less than nothing",
  ["number?"] = "a number",
  ["share0?"] = "from 0 to 1",
  ["name?"] = "a palette name",
  arms = "1 or 2",
  carry = "more than nothing, 1 at most",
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
  elseif kind == WINDOW then
    return two and v[1] < v[2]
  elseif kind == "shimmer" or kind == "shimmer?" then
    if v == nil then
      return kind == "shimmer?"
    end
    return two and v[1] >= 0 and v[1] <= 1 and v[2] >= 0 and v[2] <= scrap.SHIMMER_RATE
  elseif kind == "whole" or kind == "whole?" then
    if v == nil then
      return kind == "whole?"
    end
    return type(v) == "number" and v >= 1 and v == math.floor(v)
  elseif kind == "positive" then
    return type(v) == "number" and v > 0
  elseif kind == "positive?" then
    return v == nil or (type(v) == "number" and v > 0)
  elseif kind == "nonnegative?" then
    return v == nil or (type(v) == "number" and v >= 0)
  elseif kind == "number?" then
    return v == nil or type(v) == "number"
  elseif kind == "share0?" then
    return v == nil or (type(v) == "number" and v >= 0 and v <= 1)
  elseif kind == "name?" then
    return v == nil or type(v) == "string"
  elseif kind == "arms" then
    return v == 1 or v == 2
  elseif kind == "carry" then
    return type(v) == "number" and v > 0 and v <= 1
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

-- perArm is how many plates the busiest arm takes: one arm takes them all; two split the columns, the outer one
-- taking the middle column of an odd count.
local function perArm(Pl, Ar)
  return Pl.Down * math.ceil(Pl.Across / Ar.Count)
end

-- lastGrab is when the last plate is grabbed (its bolts pop).
local function lastGrab(Ar, many)
  return Ar.Take[1] + (many - 1) * span(Ar.Take) / many + Ar.Reach * Ar.Each
end

-- Check returns what a Panel.Scrap gets wrong, each as "Panel.Scrap.<path>: problem" (unknown keys, non-tables, kinds,
-- what a run needs, parts without what they belong to, the open's Reveal by BUDGET, the hologram drawn whole before the
-- panel shows and there until it has, the plates over the panel before it fades, each arm's picks fitting its Take,
-- the bin crushing only once the last plate has fallen); empty for one with nothing wrong. Bad data is refused here
-- rather than drawn some way: the hooks turn themselves off for the session on any failure in a run. BetterBags' own
-- Check walks Texture and Color names, not the Colors lists, Track or EdgeColor: tools/spec/scrap_spec.lua resolves
-- every shipped theme's.
---@param spec table
---@return string[]
function scrap:Check(spec)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Scrap." .. path .. ": " .. text)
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
    return { "Panel.Scrap: a table" }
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
  needs(O, "Holo", "Scan", "Open.Holo", "the scan leaves it behind")
  local Sc, Re, Hu, Lo = part(O, "Scan"), part(O, "Render"), part(O, "Hud"), part(O, "Load")
  local lasts = O and (part(O, "Holo") or Re or Hu or Lo)
  if lasts and not named["Open.Away"] and not fits(WINDOW, O.Away) then
    problem("Open.Away", MESSAGES[WINDOW])
  end
  local revealed = O and fits(WINDOW, O.Reveal)
  if revealed and ok(Sc, "Sweep", WINDOW) and Sc.Sweep[2] > O.Reveal[1] + EPS then
    problem("Open.Scan.Sweep", "ends by Reveal's start")
  end
  if revealed and ok(Re, "Sweep", WINDOW) and Re.Sweep[2] > O.Reveal[1] + EPS then
    problem("Open.Render.Sweep", "ends by Reveal's start")
  end
  if revealed and ok(Lo, "Time", WINDOW) and Lo.Time[2] > O.Reveal[2] + EPS then
    problem("Open.Load.Time", "ends by Reveal's end")
  end
  if revealed and ok(Hu, "Time", WINDOW) and Hu.Time[2] > O.Reveal[2] + EPS then
    problem("Open.Hud.Time", "ends by Reveal's end")
  end
  if lasts and revealed and fits(WINDOW, O.Away) and O.Away[1] < O.Reveal[2] - EPS then
    problem("Open.Away", "from no earlier than Reveal's end")
  end
  local C = part(spec, "Close")
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide + EPS then
    problem("Close.Vanish", "ends by Hide")
  end
  needs(C, "Arms", "Plates", "Close.Arms", "they take them apart")
  needs(C, "Bolts", "Plates", "Close.Bolts", "they hold them")
  needs(C, "Plates", "Arms", "Close.Plates", "they take them away")
  needs(C, "Compactor", "Arms", "Close.Compactor", "they feed it")
  needs(C, "Arms", "Compactor", "Close.Arms", "they feed it")
  needs(C, "Sparks", "Compactor", "Close.Sparks", "it throws them")
  local Pl, Ar, Co = part(C, "Plates"), part(C, "Arms"), part(C, "Compactor")
  if Ar and not named["Close.Away"] and not fits(WINDOW, C.Away) then
    problem("Close.Away", MESSAGES[WINDOW])
  end
  if ok(Pl, "In", WINDOW) and fits(WINDOW, C.Vanish) and Pl.In[2] > C.Vanish[1] + EPS then
    problem("Close.Plates.In", "up by Vanish's start")
  end
  local took = ok(Ar, "Take", WINDOW)
  if took and ok(Pl, "In", WINDOW) and ok(Ar, "In", WINDOW)
    and Ar.Take[1] < math.max(Pl.In[2], Ar.In[2]) - EPS then
    problem("Close.Arms.Take", "from no earlier than the plates' In end and the arms' In end")
  end
  local counted = Pl and Ar and ok(Pl, "Across", "whole") and ok(Pl, "Down", "whole") and ok(Ar, "Count", "arms")
  if took and counted and ok(Ar, "Each", "positive") then
    local most = span(Ar.Take) / perArm(Pl, Ar)
    if Ar.Each > most + EPS then
      problem("Close.Arms.Each", ("%g at most: Take's span over the %d plates the busiest arm takes"):format(most,
        perArm(Pl, Ar)))
    end
  end
  if counted and Ar.Count == 2 and Pl.Across == 1 then
    problem("Close.Arms.Count", "1 for a single column: the inner arm would have no plate")
  end
  if ok(Ar, "Reach", "positive") and ok(Ar, "Grab", "positive") and Ar.Reach + Ar.Grab >= 1 - EPS then
    problem("Close.Arms.Grab", "Reach and Grab together less than 1: the rest of Each carries the plate")
  end
  local fell = took and ok(Ar, "Fall", "positive") and Ar.Take[2] + Ar.Fall
  if fell and ok(Co, "Crush", WINDOW) and Co.Crush[1] < fell - EPS then
    problem("Close.Compactor.Crush", ("from no earlier than the last plate has fallen (%g)"):format(fell))
  end
  if ok(Co, "Crush", WINDOW) and ok(Co, "Eject", WINDOW) and Co.Eject[1] < Co.Crush[2] - EPS then
    problem("Close.Compactor.Eject", "from no earlier than Crush's end")
  end
  if Ar and ok(Co, "Crush", WINDOW) and fits(WINDOW, C.Away) and C.Away[1] < Co.Crush[2] - EPS then
    problem("Close.Away", "from no earlier than Crush's end")
  end
  if Ar and ok(Co, "Eject", WINDOW) and fits(WINDOW, C.Away) and C.Away[2] < Co.Eject[2] - EPS then
    problem("Close.Away", "ends no earlier than the cube's Eject: the bin hides it")
  end
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4

---@class NextScrapRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesScrapRun')
end

function scrap:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function scrap:Spec()
  return style.Theme.Panel.Scrap or nil
end

function scrap:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function scrap:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

function scrap:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function scrap:OpenTime()
  return self:OpenLock()
end

function scrap:CloseTime()
  return self:Spec().Close.Hide
end

local function clearOf(S, phase)
  local O = S[phase]
  local clear = 0
  local function last(at)
    clear = math.max(clear, at)
  end
  local function motes(M)
    if M ~= nil then last(M.Born[2] + M.Life) end
  end
  if phase == "Open" then
    last(O.Reveal[2])
    if O.Holo or O.Render or O.Hud or O.Load then last(O.Away[2]) end
    if O.Scan ~= nil then last(O.Scan.Sweep[2]) end
    motes(O.Bits)
    return clear
  end
  last(O.Hide)
  local Pl, Ar, Co = O.Plates, O.Arms, O.Compactor
  if Ar ~= nil then
    last(O.Away[2])
    last(Ar.Take[2] + Ar.Fall)
    if O.Bolts ~= nil then last(lastGrab(Ar, perArm(Pl, Ar)) + O.Bolts.Life) end
  end
  if Co ~= nil then
    last(Co.Crush[2])
    last(Co.Eject[2])
  end
  motes(O.Sparks)
  return clear
end

function scrap:ClearTime(phase)
  return clearOf(self:Spec(), phase)
end

function scrap:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(31)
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
  return range[1] + (range[2] - range[1]) * scrap.Random()
end

local function smoothstep(e0, e1, x)
  local t = clamp((x - e0) / (e1 - e0), 0, 1)
  return t * t * (3 - 2 * t)
end

local function lerp(a, b, f)
  return a + (b - a) * f
end

local function take(drawLayer, sublevel)
  local t = table.remove(scrap.pool)
  if t == nil then
    local layer = scrap:Layer()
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

-- paint gives a texture its art (file, the part's Texture unless named) and blend mode and returns its color, read now
-- (colorName names one in place of the part's Color). Art that tiles repeats both ways; everything else clamps (both
-- set every time: a pooled texture keeps nothing).
local function paint(t, spec, blend, colorName, tiled, file)
  local wrap = tiled and "REPEAT" or "CLAMP"
  t:SetTexture(style:TexturePath(file or spec.Texture), wrap, wrap)
  t:SetBlendMode(spec.BlendMode or blend)
  return { style:RGBA(colorName or spec.Color or "White", spec.Alpha) }
end

local function tint(t, c, strength)
  t:SetVertexColor(c[1], c[2], c[3], c[4] * strength)
end

-- Draw layers (ARTWORK sublevels): the open's, then the close's, back to front.
local OPEN_LAYERS = { render = 0, holo = 1, track = 2, fill = 3, hud = 4, line = 5 }
local CLOSE_LAYERS = { plate = -8, edge = -7, bolt = -6, rail = -5, moving = -4, movingEdge = -3, bin = -2, jaw = -1,
  cube = 0, strut = 1, joint = 2, claw = 3 }

function scrap:Begin(panel, phase)
  local S = self:Spec()
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    bottom = top - height, right = left + width,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, clear = clearOf(S, phase), elapsed = 0,
    hud = {}, bits = {}, plates = {}, arms = {}, rails = {}, jaws = {}, rods = {}, sparks = {}, taken = {},
    -- The panel's strength as it begins: a panel closed part shown is taken apart at that strength.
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

-- addMotes lays out Count motes into list, born in the rect x0..x1, y0..y1 of the body: each no larger than the body,
-- born where it can rise its Life (at Rise) and drift its Life toward the inner side (at Drift) without leaving the
-- body, both slowed to the room there is.
function runProto:addMotes(M, list, blend, x0, x1, y0, y1)
  local names = M.Colors or { "White" }
  for i = 1, M.Count do
    local t = self:take("OVERLAY", 0)
    local size = math.min(between(M.Size) * self.s, self.w, self.h)
    local half = size / 2
    local bx0, bx1 = math.max(x0, self.bodyLeft + half), math.min(x1, self.right - half)
    local by0, by1 = math.max(y0, self.bottom + half), math.min(y1, self.bodyTop - half)
    local x = bx0 + scrap.Random() * math.max(0, bx1 - bx0)
    local y = by0 + scrap.Random() * math.max(0, by1 - by0)
    local rise = math.min((M.Rise or 0) * self.s, math.max(0, self.bodyTop - half - y) / M.Life)
    local drift = math.min((M.Drift or 0) * self.s, math.max(0, x - half - self.bodyLeft) / M.Life)
    table.insert(list, {
      texture = t, color = paint(t, M, blend, names[(i - 1) % #names + 1]),
      x = x, y = y, size = size, rise = rise, drift = drift, born = between(M.Born),
    })
  end
end

function runProto:beginOpen()
  local O = self.timing
  if O.Render ~= nil then
    self.render = self:take("ARTWORK", OPEN_LAYERS.render)
    self.renderColor = paint(self.render, O.Render, "BLEND", nil, true)
  end
  if O.Holo ~= nil then
    self.holo = self:take("ARTWORK", OPEN_LAYERS.holo)
    self.holoColor = paint(self.holo, O.Holo, "ADD", nil, true)
  end
  if O.Scan ~= nil then
    self.scan = self:take("ARTWORK", OPEN_LAYERS.line)
    self.scanColor = paint(self.scan, O.Scan, "ADD")
    if O.Render ~= nil and (O.Render.Line or 0) > 0 then
      self.renderLine = self:take("ARTWORK", OPEN_LAYERS.line)
      paint(self.renderLine, O.Scan, "ADD")
    end
  end
  local Hu = O.Hud
  if Hu ~= nil then
    for _ = 1, 4 do
      local t = self:take("ARTWORK", OPEN_LAYERS.hud)
      self.hudColor = paint(t, Hu, "ADD")
      table.insert(self.hud, t)
    end
  end
  local Lo = O.Load
  if Lo ~= nil then
    if Lo.Track ~= nil then
      self.track = self:take("ARTWORK", OPEN_LAYERS.track)
      self.trackColor = paint(self.track, Lo, "BLEND", Lo.Track)
    end
    self.fill = self:take("ARTWORK", OPEN_LAYERS.fill)
    self.fillColor = paint(self.fill, Lo, "ADD")
  end
  if O.Bits ~= nil then
    self:addMotes(O.Bits, self.bits, "ADD", self.bodyLeft, self.right, self.bottom, self.bodyTop)
  end
end

function runProto:beginClose()
  local C, s = self.timing, self.s
  local Pl, Ar, Co = C.Plates, C.Arms, C.Compactor
  -- Check keeps the machine whole: plates, arms and bin come together, and bolts and sparks only with them.
  if Pl == nil then
    return
  end
  local A, D = Pl.Across, Pl.Down
  local pw, ph = self.w / A, self.h / D
  local tile = Pl.Tile and Pl.Tile * s
  local edgeColor = Pl.Edge and { style:RGBA(Pl.EdgeColor or Pl.Color or "White") }
  for j = 1, D do
    for i = 1, A do
      local x0, y1 = self.bodyLeft + (i - 1) * pw, self.bodyTop - (j - 1) * ph
      local p = {
        i = i, j = j, x0 = x0, x1 = x0 + pw, y0 = y1 - ph, y1 = y1, cx = x0 + pw / 2, cy = y1 - ph / 2,
        sign = ((j - 1) * A + i) % 2 == 0 and 1 or -1, bolts = {},
        texture = self:take("ARTWORK", CLOSE_LAYERS.plate),
      }
      p.uv = {}
      for k, pt in ipairs({ { x0, y1 }, { x0, y1 - ph }, { x0 + pw, y1 }, { x0 + pw, y1 - ph } }) do
        local u, v = self:art(pt[1], pt[2], tile)
        p.uv[k] = { u = u, v = v }
      end
      self.plateColor = paint(p.texture, Pl, "BLEND", nil, true)
      if Pl.Edge ~= nil then
        p.edge = self:take("ARTWORK", CLOSE_LAYERS.edge)
        paint(p.edge, Pl, "ADD", nil, false, Pl.Edge)
        p.edgeColor = edgeColor
      end
      table.insert(self.plates, p)
    end
  end
  local Bo = C.Bolts
  if Bo ~= nil then
    local inset = (Bo.Inset or 0) * s
    for _, p in ipairs(self.plates) do
      for _, at in ipairs({ { p.x0 + inset, p.y1 - inset }, { p.x1 - inset, p.y1 - inset },
        { p.x0 + inset, p.y0 + inset }, { p.x1 - inset, p.y0 + inset } }) do
        local b = { x = at[1], y = at[2], texture = self:take("ARTWORK", CLOSE_LAYERS.bolt) }
        self.boltColor = paint(b.texture, Bo, "BLEND")
        table.insert(p.bolts, b)
      end
    end
  end
  -- The arms: each its rail, its share of the plates in order, its strut length, its lane.
  local railW = math.min(Ar.RailWidth * s, self.w / 4)
  -- The carried plate no larger than its lane and the body allow (found by the bug review: a large Carry took it outside).
  local fullHalf = 0.5 * math.sqrt(pw * pw + ph * ph)
  self.carry = math.min(Ar.Carry, (self.w / 2 - railW) / fullHalf, (self.h / 2) / fullHalf)
  local carriedHalf = self.carry * fullHalf
  self.railW = railW
  self.strut = math.min(Ar.Width * s, railW)
  self.joint = math.min(Ar.Width * 1.75 * s, railW)
  self.clawSize = math.min(Ar.ClawSize * s, self.w / 4, self.h / 4)
  local clawHalf = self.clawSize * math.sqrt(2) / 2
  local many = perArm(Pl, Ar)
  local step = span(Ar.Take) / many
  for k = 1, Ar.Count do
    local inner = k == 1
    local railX = inner and self.bodyLeft + railW / 2 or self.right - railW / 2
    local edge = inner and self.bodyLeft + railW or self.right - railW
    local lane = math.max(carriedHalf, clawHalf)
    local arm = { railX = railX, laneX = inner and edge + lane or edge - lane, inner = inner, picks = {} }
    for j = 1, D do
      local cols = {}
      for i = 1, A do
        local mine = Ar.Count == 1 or (inner and i <= A / 2) or (not inner and i > A / 2)
        if mine then table.insert(cols, i) end
      end
      if not inner then
        table.sort(cols, function(a, b) return a > b end)
      end
      for _, i in ipairs(cols) do
        local p = self.plates[(j - 1) * A + i]
        p.arm, p.start = k, Ar.Take[1] + #arm.picks * step
        p.laneY = clamp(p.cy, self.bottom + carriedHalf, self.bodyTop - carriedHalf)
        table.insert(arm.picks, p)
      end
    end
    -- One strut length for the run: half again a tenth of the farthest it reaches across.
    local far = math.abs(arm.laneX - railX)
    for _, p in ipairs(arm.picks) do
      far = math.max(far, math.abs(p.cx - railX))
    end
    arm.length = 0.55 * far
    arm.upper = self:take("ARTWORK", CLOSE_LAYERS.strut)
    arm.lower = self:take("ARTWORK", CLOSE_LAYERS.strut)
    arm.hand = self:take("ARTWORK", CLOSE_LAYERS.claw)
    arm.hub = self:take("ARTWORK", CLOSE_LAYERS.joint)
    arm.knee = self:take("ARTWORK", CLOSE_LAYERS.joint)
    self.strutColor = paint(arm.upper, Ar, "BLEND")
    paint(arm.lower, Ar, "BLEND")
    paint(arm.hand, Ar, "BLEND", nil, false, Ar.Claw)
    paint(arm.hub, Ar, "BLEND", nil, false, Ar.Claw)
    paint(arm.knee, Ar, "BLEND", nil, false, Ar.Claw)
    local rail = self:take("ARTWORK", CLOSE_LAYERS.rail)
    paint(rail, Ar, "BLEND", nil, Ar.Tile ~= nil, Ar.Rail)
    table.insert(self.rails, rail)
    table.insert(self.arms, arm)
  end
  self.carriedHalf = carriedHalf
  self.clawHalf = clawHalf
  self.binH = math.min(Co.Height * s, self.h / 3)
  self.binTop = self.bottom + self.binH
  self.bin = self:take("ARTWORK", CLOSE_LAYERS.bin)
  self.binColor = paint(self.bin, Co, "BLEND", nil, Co.Tile ~= nil)
  self.jawW = math.min(Co.JawWidth * s, self.w / 4)
  self.cubeSize = math.min(Co.CubeSize * s, self.binH * 0.8, self.w / 2 - self.jawW)
  for _ = 1, 2 do
    local jaw = self:take("ARTWORK", CLOSE_LAYERS.jaw)
    paint(jaw, Co, "BLEND", nil, false, Co.Jaw)
    table.insert(self.jaws, jaw)
    local rod = self:take("ARTWORK", CLOSE_LAYERS.jaw)
    paint(rod, Ar, "BLEND")
    table.insert(self.rods, rod)
  end
  self.cube = self:take("ARTWORK", CLOSE_LAYERS.cube)
  paint(self.cube, Co, "BLEND", nil, false, Co.Cube)
  if C.Sparks ~= nil then
    self:addMotes(C.Sparks, self.sparks, "ADD", self.bodyLeft, self.right, self.bottom, self.binTop)
  end
end

-- quad draws a texture with its corners UL a, LL b, UR c, LR d (mirrored), turned over when both triangles the client
-- draws (UL LL UR, LR UR LL) together come out the wrong way round (one alone has no area when two corners meet).
function runProto:quad(t, a, b, c, d)
  if self.mirrored then
    local m = 2 * self.axis
    a = { x = m - a.x, y = a.y, u = a.u, v = a.v }
    b = { x = m - b.x, y = b.y, u = b.u, v = b.v }
    c = { x = m - c.x, y = c.y, u = c.u, v = c.v }
    d = { x = m - d.x, y = d.y, u = d.u, v = d.v }
  end
  local first = (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x)
  local second = (c.x - d.x) * (b.y - d.y) - (c.y - d.y) * (b.x - d.x)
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
  local c, s = math.cos(angle), math.sin(angle)
  local function at(dx, dy, u, v)
    return { x = x + dx * c - dy * s, y = y + dx * s + dy * c, u = u, v = v }
  end
  self:quad(t, at(-w / 2, h / 2, u0 or 0, 0), at(-w / 2, -h / 2, u0 or 0, 1), at(w / 2, h / 2, u1 or 1, 0),
    at(w / 2, -h / 2, u1 or 1, 1))
end

-- strip draws a texture from p to q, thick across, its art along it.
function runProto:strip(t, p, q, thick)
  local dx, dy = q.x - p.x, q.y - p.y
  local len = math.sqrt(dx * dx + dy * dy)
  if len < 0.5 then
    t:Hide()
    return
  end
  local nx, ny = -dy / len * thick / 2, dx / len * thick / 2
  self:quad(t, { x = p.x + nx, y = p.y + ny, u = 0, v = 0 }, { x = p.x - nx, y = p.y - ny, u = 0, v = 1 },
    { x = q.x + nx, y = q.y + ny, u = 1, v = 0 }, { x = q.x - nx, y = q.y - ny, u = 1, v = 1 })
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

-- drawMotes draws a list of motes at time t, none with any of it below floor.
function runProto:drawMotes(M, list, t, floor, strength)
  for _, m in ipairs(list) do
    local age = t - m.born
    local x, y = m.x - m.drift * age, m.y + m.rise * age
    local half = m.size / 2
    if age < 0 or age >= M.Life - EPS or (floor and y - half < floor - EPS) then
      m.texture:Hide()
    else
      self:box(m.texture, x - half, x + half, y - half, y + half)
      tint(m.texture, m.color, math.sin(math.pi * age / M.Life) * strength)
    end
  end
end

-- line draws a scan line's strip, Height tall about front, cut at the body.
function runProto:line(t, front, height, color, strength)
  local y0, y1 = math.max(self.bottom, front - height / 2), math.min(self.bodyTop, front + height / 2)
  if y1 - y0 < 0.5 or strength <= 0 then
    t:Hide()
    return
  end
  local top = front + height / 2
  self:box(t, self.bodyLeft, self.right, y0, y1, 0, 1, (top - y1) / height, (top - y0) / height)
  tint(t, color, strength)
end

-- tiled draws a texture over the body's width from y0 to y1, its art tiling the body from the panel's fill's corner.
function runProto:tiled(t, y0, y1, tile, color, strength)
  if y1 - y0 < 0.5 or strength <= 0 then
    t:Hide()
    return
  end
  -- u straight from art (found by the bug review: ordering it undid the mirroring, the art reading backwards).
  local u0, v0 = self:art(self.bodyLeft, y1, tile)
  local u1, v1 = self:art(self.right, y0, tile)
  self:box(t, self.bodyLeft, self.right, y0, y1, u0, u1, v0, v1)
  tint(t, color, strength)
end

function runProto:drawOpen(t)
  local O, s = self.timing, self.s
  local away = O.Away and 1 - smoothstep(O.Away[1], O.Away[2], t) or 1
  local Sc, Ho, Re = O.Scan, O.Holo, O.Render
  -- The scan's front, and the render's, never past it.
  local front = Sc and self.bodyTop - self.h * smoothstep(Sc.Sweep[1], Sc.Sweep[2], t) or self.bottom
  local rendered = Re and math.max(self.bodyTop - self.h * smoothstep(Re.Sweep[1], Re.Sweep[2], t), front)
    or self.bodyTop
  if Sc ~= nil then
    local sweeping = t > Sc.Sweep[1] and t < Sc.Sweep[2]
    self:line(self.scan, front, Sc.Height * s, self.scanColor, sweeping and 1 or 0)
    if self.renderLine then
      local on = t > Re.Sweep[1] and t < Re.Sweep[2]
      self:line(self.renderLine, rendered, Sc.Height * s, self.scanColor, on and Re.Line * away or 0)
    end
  end
  if Ho ~= nil then
    local sh = Ho.Shimmer
    local shimmer = sh and 1 - sh[1] * (0.5 + 0.5 * math.sin(2 * math.pi * sh[2] * t)) or 1
    self:tiled(self.holo, front, rendered, Ho.Tile and Ho.Tile * s, self.holoColor,
      t > Sc.Sweep[1] and shimmer * away or 0)
  end
  if Re ~= nil then
    self:tiled(self.render, rendered, self.bodyTop, Re.Tile and Re.Tile * s, self.renderColor,
      t > Re.Sweep[1] and away or 0)
  end
  local Hu = O.Hud
  if Hu ~= nil then
    local size = math.min(Hu.Size * s, self.w / 2, self.h / 2)
    local e = smoothstep(Hu.Time[1], Hu.Time[2], t)
    local ex, ey = lerp(size, self.w / 2, e), lerp(size, self.h / 2, e)
    local strength = t > Hu.Time[1] and smoothstep(Hu.Time[1], Hu.Time[1] + span(Hu.Time) / 4, t) * away or 0
    for k, bracket in ipairs(self.hud) do
      local right, low = k == 2 or k == 4, k >= 3
      if strength <= 0 then
        bracket:Hide()
      else
        local x0 = right and self.cx + ex - size or self.cx - ex
        local y1 = low and self.cy - ey + size or self.cy + ey
        self:box(bracket, x0, x0 + size, y1 - size, y1, right and 1 or 0, right and 0 or 1, low and 1 or 0,
          low and 0 or 1)
        tint(bracket, self.hudColor, strength)
      end
    end
  end
  local Lo = O.Load
  if Lo ~= nil then
    local x0, x1 = self.bodyLeft + (Lo.Inset or 0) * s, self.right - (Lo.Inset or 0) * s
    local y0 = math.min(self.bottom + (Lo.Y or 0) * s, self.bodyTop)
    local y1 = math.min(y0 + Lo.Height * s, self.bodyTop)
    local on = t > Lo.Time[1] and away > 0 and x1 - x0 >= 0.5 and y1 - y0 >= 0.5
    local p = smoothstep(Lo.Time[1], Lo.Time[2], t)
    if Lo.Steps then
      p = math.floor(p * Lo.Steps + 1e-9) / Lo.Steps
    end
    if self.track then
      if on then
        self:box(self.track, x0, x1, y0, y1)
        tint(self.track, self.trackColor, away)
      else
        self.track:Hide()
      end
    end
    local fx = x0 + (x1 - x0) * p
    if on and fx - x0 >= 0.5 then
      self:box(self.fill, x0, fx, y0, y1, 0, p)
      tint(self.fill, self.fillColor, away)
    else
      self.fill:Hide()
    end
  end
  if O.Bits ~= nil then
    self:drawMotes(O.Bits, self.bits, t, Sc and front, 1)
  end
end

-- pickAt says where a plate is at time t: "rest" (in place, scale 1), "grab" (in place, pried), "carry" (on its way
-- to its lane), "fall" (into the bin), or "gone"; with its middle, its scale and its angle.
function runProto:pickAt(p, t)
  local Ar = self.timing.Arms
  local E = Ar.Each
  local grab, carry, done = p.start + Ar.Reach * E, p.start + (Ar.Reach + Ar.Grab) * E, p.start + E
  local pry = 1 - (self.timing.Plates.Pry or 0)
  local arm = self.arms[p.arm]
  local tilt = p.sign * math.rad(Ar.Tilt or 0)
  if t < grab then
    return "rest", p.cx, p.cy, 1, 0
  elseif t < carry then
    return "grab", p.cx, p.cy, lerp(1, pry, smoothstep(grab, carry, t)), 0
  elseif t < done then
    local q = smoothstep(carry, done, t)
    return "carry", lerp(p.cx, arm.laneX, q), lerp(p.cy, p.laneY, q), lerp(pry, self.carry, q), tilt * q
  elseif t < done + Ar.Fall then
    local u = (t - done) / Ar.Fall
    local yEnd = math.max(self.binTop - self.carriedHalf, self.bottom + self.carriedHalf)
    return "fall", arm.laneX, p.laneY - (p.laneY - math.min(yEnd, p.laneY)) * u * u, self.carry, tilt
  end
  return "gone"
end

-- clawAt is where an arm's claw is at time t and whether it holds a plate: at its first pick's lane before its first,
-- reaching from the last lane to each plate, holding it there and carrying it to its lane, at the last lane after.
function runProto:clawAt(arm, t)
  local Ar = self.timing.Arms
  local E = Ar.Each
  local prev = arm.picks[1]
  local x, y = arm.laneX, prev.laneY
  for _, p in ipairs(arm.picks) do
    if t < p.start then
      break
    end
    local grab, carry, done = p.start + Ar.Reach * E, p.start + (Ar.Reach + Ar.Grab) * E, p.start + E
    if t < grab then
      local f = smoothstep(p.start, grab, t)
      return lerp(arm.laneX, p.cx, f), lerp(prev.laneY, p.cy, f), false
    elseif t < carry then
      return p.cx, p.cy, true
    elseif t < done then
      local q = smoothstep(carry, done, t)
      return lerp(p.cx, arm.laneX, q), lerp(p.cy, p.laneY, q), true
    end
    x, y, prev = arm.laneX, p.laneY, p
  end
  return x, y, false
end

function runProto:drawPlate(p, t, come, strength)
  local state, x, y, k, angle = self:pickAt(p, t)
  if state == "gone" or come <= 0 then
    p.texture:Hide()
    if p.edge then p.edge:Hide() end
    return state
  end
  local moving = state ~= "rest"
  local hw, hh = (p.x1 - p.x0) * k / 2, (p.y1 - p.y0) * k / 2
  local c, s = math.cos(angle), math.sin(angle)
  if moving then
    -- Kept in by its turned extent (found by the bug review: a large Tilt early in the carry poked a corner out); at
    -- rest and unturned this moves nothing.
    local ex, ey = hw * math.abs(c) + hh * math.abs(s), hw * math.abs(s) + hh * math.abs(c)
    x = clamp(x, self.bodyLeft + ex, math.max(self.bodyLeft + ex, self.right - ex))
    y = clamp(y, self.bottom + ey, math.max(self.bottom + ey, self.bodyTop - ey))
  end
  local function at(dx, dy, uv)
    return { x = x + dx * c - dy * s, y = y + dx * s + dy * c, u = uv.u, v = uv.v }
  end
  local a, b, cc, d = at(-hw, hh, p.uv[1]), at(-hw, -hh, p.uv[2]), at(hw, hh, p.uv[3]), at(hw, -hh, p.uv[4])
  p.texture:SetDrawLayer("ARTWORK", moving and CLOSE_LAYERS.moving or CLOSE_LAYERS.plate)
  self:quad(p.texture, a, b, cc, d)
  tint(p.texture, self.plateColor, come * strength)
  if p.edge then
    p.edge:SetDrawLayer("ARTWORK", moving and CLOSE_LAYERS.movingEdge or CLOSE_LAYERS.edge)
    a.u, a.v, b.u, b.v, cc.u, cc.v, d.u, d.v = 0, 0, 0, 1, 1, 0, 1, 1
    self:quad(p.edge, a, b, cc, d)
    tint(p.edge, p.edgeColor, come * strength)
  end
  return state
end

function runProto:drawBolts(p, t, come, strength)
  local Bo = self.timing.Bolts
  local size = math.min(Bo.Size * self.s, self.w / 4, self.h / 4)
  local half = size * math.sqrt(2) / 2
  local pop = p.start + self.timing.Arms.Reach * self.timing.Arms.Each
  for _, b in ipairs(p.bolts) do
    local age = t - pop
    if come <= 0 or age >= Bo.Life - EPS then
      b.texture:Hide()
    elseif age < 0 then
      -- Held in by half its size (found by the bug review: with no Inset it sat over the body's edge).
      local x = clamp(b.x, self.bodyLeft + size / 2, self.right - size / 2)
      local y = clamp(b.y, self.bottom + size / 2, self.bodyTop - size / 2)
      self:box(b.texture, x - size / 2, x + size / 2, y - size / 2, y + size / 2)
      tint(b.texture, self.boltColor, come * strength)
    else
      local u = age / Bo.Life
      local dx, dy = b.x - p.cx, b.y - p.cy
      local len = math.sqrt(dx * dx + dy * dy)
      local d = (Bo.Fly or 0) * self.s * (1 - (1 - u) * (1 - u))
      local x = clamp(b.x + (len > 0 and dx / len * d or 0), self.bodyLeft + half, self.right - half)
      local y = clamp(b.y + (len > 0 and dy / len * d or 0), self.bottom + half, self.bodyTop - half)
      self:turned(b.texture, x, y, size, size, math.rad((Bo.Spin or 0) * age))
      tint(b.texture, self.boltColor, (1 - u) * come * strength)
    end
  end
end

-- elbowOf returns an arm's elbow between its shoulder and claw (at the same height), its struts each the arm's length,
-- always up, held inside the body where there is no room (the struts then differ a little). Found by the bug review:
-- choosing up or down by the room there was flipped the elbow from one side to the other in a frame; the plates' grid is
-- centred, so down never has more room than up for the whole run.
function runProto:elbowOf(arm, sx, cx, y)
  local d = math.abs(cx - sx)
  local rise = math.sqrt(math.max(0, arm.length * arm.length - d * d / 4))
  local margin = self.joint / 2
  return (sx + cx) / 2, clamp(y + rise, self.bottom + margin, self.bodyTop - margin)
end

function runProto:drawArm(arm, t, strength)
  local frame = 1 / scrap.CLAW_FRAMES
  local x, y, holding = self:clawAt(arm, t)
  local ex, ey = self:elbowOf(arm, arm.railX, x, y)
  arm.shoulder, arm.elbow, arm.claw = { x = arm.railX, y = y }, { x = ex, y = ey }, { x = x, y = y }
  if strength <= 0 then
    for _, part in ipairs({ arm.upper, arm.lower, arm.hand, arm.hub, arm.knee }) do part:Hide() end
    return
  end
  self:strip(arm.upper, arm.shoulder, arm.elbow, self.strut)
  self:strip(arm.lower, arm.elbow, arm.claw, self.strut)
  -- The claw turned along the forearm, kept in by its half diagonal.
  local hx = clamp(x, self.bodyLeft + self.clawHalf, self.right - self.clawHalf)
  local hy = clamp(y, self.bottom + self.clawHalf, self.bodyTop - self.clawHalf)
  local f = holding and 1 or 0
  self:turned(arm.hand, hx, hy, self.clawSize, self.clawSize, math.atan2(y - ey, x - ex), f * frame, (f + 1) * frame)
  local hubY = clamp(y, self.bottom + self.joint / 2, self.bodyTop - self.joint / 2)
  self:turned(arm.hub, arm.railX, hubY, self.joint, self.joint, 0, 2 * frame, 3 * frame)
  self:turned(arm.knee, ex, ey, self.joint, self.joint, 0, 2 * frame, 3 * frame)
  for _, part in ipairs({ arm.upper, arm.lower, arm.hand, arm.hub, arm.knee }) do
    if part:IsShown() then
      tint(part, self.strutColor, strength)
    end
  end
end

-- depthAt is how far the rams have pushed in (0 at the bin's ends, 1 against the cube): in Strokes over Crush, each
-- slamming in and part way back, the last all the way; back out over Eject.
function runProto:depthAt(t)
  local Co = self.timing.Compactor
  if t >= Co.Eject[1] then
    return 1 - smoothstep(Co.Eject[1], Co.Eject[2], t)
  end
  if t <= Co.Crush[1] then
    return 0
  end
  local S = Co.Strokes
  local u = clamp((t - Co.Crush[1]) / span(Co.Crush), 0, 1)
  local k = math.min(math.floor(u * S), S - 1)
  local f = u * S - k
  if f < 0.5 then
    -- From where the last stroke pulled back to (found by the bug review: each began again from its own top, the rams
    -- jumping in between strokes).
    return lerp(k > 0 and k - 0.5 or 0, k + 1, smoothstep(0, 0.5, f)) / S
  end
  return (k + 1 - (k < S - 1 and 0.5 * smoothstep(0.5, 1, f) or 0)) / S
end

function runProto:drawBin(t, strength)
  local C, s = self.timing, self.s
  local Co = C.Compactor
  if strength <= 0 then
    self.bin:Hide()
    for k = 1, 2 do self.jaws[k]:Hide(); self.rods[k]:Hide() end
    self.cube:Hide()
    return
  end
  local tile = Co.Tile and Co.Tile * s
  local u0 = self:art(self.bodyLeft, self.bottom, tile)
  local u1 = self:art(self.right, self.bottom, tile)
  if tile == nil then u0, u1 = 0, 1 end
  self:box(self.bin, self.bodyLeft, self.right, self.bottom, self.binTop, u0, u1)
  tint(self.bin, self.binColor, strength)
  -- The rams: each a head JawWidth wide pushed in from its end on a rod, the mass between them.
  local depth = self:depthAt(t)
  local travel = self.w / 2 - self.cubeSize / 2 - self.jawW
  local mid = self.bottom + self.binH / 2
  local headH = self.binH * 0.8
  for k = 1, 2 do
    local fromLeft = k == 1
    local edge = fromLeft and self.bodyLeft or self.right
    local face = fromLeft and self.bodyLeft + self.jawW + travel * depth or self.right - self.jawW - travel * depth
    local back = fromLeft and face - self.jawW or face + self.jawW
    self:box(self.jaws[k], math.min(face, back), math.max(face, back), mid - headH / 2, mid + headH / 2,
      fromLeft and 0 or 1, fromLeft and 1 or 0)
    tint(self.jaws[k], self.binColor, strength)
    self:strip(self.rods[k], { x = edge, y = mid }, { x = back, y = mid }, self.binH * 0.25)
    if self.rods[k]:IsShown() then
      tint(self.rods[k], self.strutColor, strength)
    end
  end
  -- The mass from the crush on, squeezed between the faces into the cube; over Eject it drops out through the bottom.
  local gap = self.w - 2 * (self.jawW + travel * (t >= Co.Eject[1] and 1 or depth))
  if t < Co.Crush[1] or t >= Co.Eject[2] then
    self.cube:Hide()
    return
  end
  local tall = self.cubeSize * (0.4 + 0.6 * (t >= Co.Eject[1] and 1 or depth))
  local bottom = mid - tall / 2
  if t > Co.Eject[1] then
    local u = clamp((t - Co.Eject[1]) / span(Co.Eject), 0, 1)
    bottom = bottom - (bottom - self.bottom + tall) * u * u
  end
  local top = bottom + tall
  local y0 = math.max(bottom, self.bottom)
  if top - y0 < 0.5 then
    self.cube:Hide()
    return
  end
  self:box(self.cube, self.cx - gap / 2, self.cx + gap / 2, y0, top, 0, 1, 0, (top - y0) / tall)
  tint(self.cube, self.binColor, strength)
end

function runProto:drawClose(t)
  local C = self.timing
  local strength = self.strength
  local Pl, Ar = C.Plates, C.Arms
  if Pl ~= nil then
    local come = smoothstep(Pl.In[1], Pl.In[2], t)
    for _, p in ipairs(self.plates) do
      self:drawPlate(p, t, come, strength)
      if C.Bolts ~= nil then
        self:drawBolts(p, t, come, strength)
      end
    end
    local machine = smoothstep(Ar.In[1], Ar.In[2], t) * (1 - smoothstep(C.Away[1], C.Away[2], t)) * strength
    local tile = Ar.Tile and Ar.Tile * self.s
    for k, rail in ipairs(self.rails) do
      if machine <= 0 then
        rail:Hide()
      else
        local x0 = k == 1 and self.bodyLeft or self.right - self.railW
        -- The outer rail turned, so both racks face in.
        self:box(rail, x0, x0 + self.railW, self.bottom, self.bodyTop, k == 1 and 0 or 1, k == 1 and 1 or 0, 0,
          tile and self.h / tile or 1)
        tint(rail, self.strutColor, machine)
      end
    end
    for _, arm in ipairs(self.arms) do
      self:drawArm(arm, t, machine)
    end
    self:drawBin(t, machine)
  end
  if C.Sparks ~= nil then
    self:drawMotes(C.Sparks, self.sparks, t, nil, strength)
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
  scrap.living[self] = true
  local driver = scrap:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      scrap:Step(elapsed)
    end)
  end
end

function scrap:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

scrap.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = scrap.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function scrap:Step(elapsed)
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
  scrap.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(scrap.pool, t)
  end
  self.scan, self.renderLine, self.holo, self.render, self.track, self.fill = nil, nil, nil, nil, nil, nil
  self.bin, self.cube = nil, nil
  self.hud, self.bits, self.plates, self.arms, self.rails, self.jaws, self.rods, self.sparks, self.taken =
    {}, {}, {}, {}, {}, {}, {}, {}, {}
end

scrap:Init()
