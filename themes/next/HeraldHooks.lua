local _, ns = ...

-- HeraldHooks lets a Next theme of this addon open and close its panels through one of this addon's own engines, though
-- this addon adds no code to BetterBags: ns.Herald (Herald.lua, Panel.Herald: a herald's banner and a castle's gate, the
-- Races - Human theme), ns.Forge (Forge.lua, Panel.Forge: hammered out of molten metal, quenched and shut like a vault,
-- the Races - Dwarf theme), ns.Bloom (Bloom.lua, Panel.Bloom: a moonlit bloom, a dissolve into fireflies and owl
-- feathers, the Races - Night Elf theme), ns.Gizmo (Gizmo.lua, Panel.Gizmo: assembled from gears and pistons, folded
-- up until it short-circuits, the Races - Gnome theme), ns.Prism (Prism.lua, Panel.Prism: grown out of crystal,
-- shattered into a naaru's light, the Races - Draenei theme), ns.Howl (Howl.lua, Panel.Howl: out of the fog under a
-- full moon, torn to shreds by a worgen's claws, the Races - Worgen theme), ns.Rift (Rift.lua, Panel.Rift: torn out
-- of a void rift, swallowed by a black hole, the Races - Void Elf theme), ns.Beacon (Beacon.lua, Panel.Beacon:
-- forged in gold under a beam of holy light, taken up a pillar of light, the Races - Lightforged Draenei theme),
-- ns.Magma (Magma.lua, Panel.Magma: cooled out of flowing lava into cracked obsidian, melted back down into magma that
-- drips and pools away, the Races - Dark Iron Dwarf theme), ns.Tide (Tide.lua, Panel.Tide: a sail shaken out to
-- the wind, dragged under by a crashing wave, the Races - Kul Tiran theme), ns.Scrap (Scrap.lua, Panel.Scrap: booted
-- up under a holographic scan, taken apart by robot arms and fed into a scrap compactor, the Races - Mechagnome theme),
-- ns.Brush (Brush.lua, Panel.Brush: a handscroll unrolled and brushed in ink, scattered into cherry petals on the
-- wind, the Races - Pandaren theme), ns.Hatch (Hatch.lua, Panel.Hatch: hatched out of a cracking dragon egg, charred
-- by evoker flame into embers that scatter like scales, the Races - Dracthyr theme), ns.Chisel (Chisel.lua,
-- Panel.Chisel: carved out of a block of stone as titan runes light up, crumbled into a rockslide of gems and rubble,
-- the Races - Earthen theme), ns.Sunfire (Sunfire.lua, Panel.Sunfire: gilded in as a phoenix loops round it,
-- burned down in phoenix fire into a sunwell's radiance, the Races - Blood Elf theme), ns.Wardrum (Wardrum.lua,
-- Panel.Wardrum: beaten into place by war drums as spikes slam out, cleaved in two by a giant axe, the Races - Orc
-- theme), ns.Grave (Grave.lua, Panel.Grave: risen out of a grave in green plague mist, rotted away into a pile of bones
-- and dust that sinks into the ground, the Races - Undead theme), ns.Stampede (Stampede.lua, Panel.Stampede: a totem
-- pole rising and painted hide stretching taut from it, trampled into the dust by a stampede of spirit kodos, the
-- Races - Tauren theme), ns.Hex (Hex.lua, Panel.Hex: spat out in green smoke by a cackling voodoo mask, hexed into a
-- frog that hops away, the Races - Troll theme), ns.Jackpot (Jackpot.lua, Panel.Jackpot: paid out of a slot machine
-- that hits the jackpot in a fountain of coins, blown up by a goblin rocket in a rain of gold, the Races - Goblin
-- theme), ns.Siphon (Siphon.lua, Panel.Siphon: traced into being by glowing ley lines, siphoned away into a goblet of
-- arcwine, the Races - Nightborne theme), ns.Avalanche (Avalanche.lua, Panel.Avalanche: grown into its frame by a giant
-- moose antler, buried by an avalanche rolling down the mountain, the Races - Highmountain theme), ns.Hunt (Hunt.lua,
-- Panel.Hunt: stretched on a bone frame as spirit wolves howl, torn down and carried away by a charging wolf pack, the
-- Races - Mag'har Orc theme), ns.Soar (Soar.lua, Panel.Soar: risen from the top of a golden pyramid in a burst of loa
-- light, carried off into the sky by a gilded pterrordax, the Races - Zandalari Troll theme), ns.Caravan (Caravan.lua,
-- Panel.Caravan: pitched like a tent canopy from a caravan wagon that rolls in, swept away by a sandstorm as a fox tail
-- flicks out of frame, the Races - Vulpera theme), ns.Tangle (Tangle.lua, Panel.Tangle: woven together by roots and
-- vines among bioluminescent spores, rotted back into the soil and hauled underground by roots, the Races - Haranir
-- theme), ns.Glaze (Glaze.lua, Panel.Glaze: zoomed up from a glass taskbar with a glint sweeping across, tilted in 3D
-- and slid back into a cascading stack of glass windows, the Aero Glass theme), ns.Genie (Genie.lua, Panel.Genie:
-- launched from a Dock with a bounce and sprung open, sucked back down into the Dock by the genie effect, the
-- MacOS - Light theme; the MacOS - Dark theme's close, with a glow trail), ns.Expose (Expose.lua, Panel.Expose, an open
-- only: the window rising into focus out of a dark blur as Mission Control spreads the other windows, the MacOS - Dark
-- theme), ns.Gilt (Gilt.lua, Panel.Gilt: gold sunburst rays fanning out as the bag steps up like a ziggurat into a
-- skyscraper crown, gilded elevator doors gliding shut and the car sinking away in champagne bubbles, the Art Deco
-- theme), ns.Zephyr (Zephyr.lua, Panel.Zephyr: descending through parting clouds as sigils lock into place in
-- formation, folded into ceremonial wings and ascending in a column of light and wind, the Races - High Order Skyborne
-- theme) and ns.Tempest (Tempest.lua, Panel.Tempest: a gust whipping scattered pieces, feathers and clouds together
-- into the window, a howling cyclone tearing it apart and flinging the pieces into a storm, the Races - Windshaper
-- Skyborne theme). Each engine joins
-- ns.PanelEngines as the TOC loads it, and has the same contract (Opens, Closes, OpenTime, CloseTime, Begin,
-- ReleasePanel, Init, OnError; a run's Unfold, Raise, Linger, Release); the first engine in that list whose theme
-- part opens (or closes) takes the phase. Below, "the herald" is whichever engine it is.
-- BetterBags' panels all inherit from one prototype (NextPanel.proto, next/panel.lua: `nextPanel.proto =
-- panelProto`), and every open and close goes through two of its methods, which it wraps:
--   moveIn(from, to, duration, ease, delay): every way a panel comes in (Show, Enter for a chained bag) ends here, and
--     its plain slide is one tween of the panel's own (NextTween, keyed by the panel) whose end says it has shown and
--     couples the chain. Under a herald it is asked to hold the panel where it rests for the open's panel part (OpenTime)
--     instead of sliding, and that tween is taken over as it starts: its every frame draws the banner and sets the
--     panel's alpha, its end lets the banner go on alone (Linger), its stop gives it back. BetterBags still says the panel
--     has shown, at the tween's end, as it always does: inside the second a bank waits for it.
--   Hide(ctx): its plain slide out is one tween of the panel's whose end hides it (and puts back its level, the chain,
--     the bank's or vendor's end). Under a herald the tween is taken over as it starts: it holds the panel where it
--     stands for the close's panel part (CloseTime) while the drawbridge rises over it, then it hides as BetterBags
--     hides it, and the gate goes on alone. The bank's, vendor's and guild bank's Hide call the prototype's.
-- A tween's options are read afresh every frame (NextTween:Step), so they can be changed once it has started. Anything
-- that ends the panel's tween (a reopen mid-close, Escape or a design switch hiding it, a flight, a placement) stops it,
-- and its stop gives the run back with the panel at full strength. Every other theme, and a theme whose open or close is
-- one of BetterBags' own (a glitch, a shatter, smoke, bats, a beam, paper), goes straight through to BetterBags.
-- If this addon's own code fails (a BetterBags whose internals changed), the panel opens and closes plainly, the error is
-- reported once, and the hooks stay out of the way from then on.
local hooks = {}
ns.HeraldHooks = hooks

-- Set once its own code has failed: from then on every panel opens and closes as BetterBags has it.
hooks.broken = false

-- BetterBags' own open and close engines (each its module and the method that says the theme in use has one): a theme
-- with one of these and a herald leaves the phase to BetterBags (next/panel.lua's moveIn and Hide try them first).
local ENGINES = {
  Open = { "NextGlitch", "NextShatter", "NextSmoke", "NextBeam", "NextPaper" },
  Close = { "NextGlitch", "NextShatter", "NextBats", "NextBeam", "NextPaper" },
}

local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- engines lists this addon's engines, in the order the TOC loads them: none on a BetterBags without Next.
---@return table[]
local function engines()
  return ns.PanelEngines or {}
end

-- Fail stops the hooks for good: reports the error once (the client's error handler, as any addon error is), and gives
-- back every run and puts every panel it was drawing at full strength.
---@param err any
function hooks:Fail(err)
  if self.broken then
    return
  end
  self.broken = true
  for panel, rest in pairs(self.active or {}) do
    pcall(rest)
    pcall(function() panel.frame:SetAlpha(1) end)
  end
  self.active = {}
  -- What lingers on each engine's layer too, and its driver stopped (its Init).
  for _, engine in ipairs(engines()) do
    pcall(engine.Init, engine)
  end
  if type(geterrorhandler) == "function" then
    pcall(geterrorhandler(), "BetterBags - Themes' herald animation stopped: " .. tostring(err))
  end
end

-- guard runs fn as this addon's own code: nothing once the hooks have failed, and a failure stops them. Returns whether it
-- ran, and fn's first result.
---@param fn fun(): any
---@return boolean ok
---@return any result
local function guard(fn)
  if hooks.broken then
    return false, nil
  end
  local ok, result = pcall(fn)
  if not ok then
    hooks:Fail(result)
    return false, nil
  end
  return true, result
end

-- wants returns this addon's engine that opens ("Open") or closes ("Close") the theme in use's panels (the first in
-- ns.PanelEngines), nil when none does or an engine of BetterBags' own does.
---@param phase string
---@return table?
local function wants(phase)
  local method = phase == "Open" and "Opens" or "Closes"
  local herald
  for _, engine in ipairs(engines()) do
    if engine[method](engine) then
      herald = engine
      break
    end
  end
  if herald == nil then
    return nil
  end
  for _, name in ipairs(ENGINES[phase]) do
    local engine = addon:GetModule(name, true)
    if engine ~= nil and type(engine[method]) == "function" and engine[method](engine) then
      return nil
    end
  end
  return herald
end

-- releaseAll gives back a panel's lingering runs on every engine.
---@param panel table
local function releaseAll(panel)
  for _, engine in ipairs(engines()) do
    engine:ReleasePanel(panel)
  end
end

-- started returns the tween BetterBags has just started for a panel (NextTween's state for it), or nil when it started
-- none (another tween took the panel's place, or none at all).
---@param tween table
---@param panel table
---@param before any The panel's tween before.
---@return table?
local function started(tween, panel, before)
  local state = type(tween.tweens) == "table" and tween.tweens[panel] or nil
  if state == nil or state == before or type(state.options) ~= "table" then
    return nil
  end
  return state
end

-- open takes over the tween moveIn started to hold the panel where it rests: the banner over its body from the end of
-- its delay, the panel's alpha from the run's, the run lingering at its end and given back if it stops.
---@param panel table
---@param state table
---@param total number
---@param delay number
---@param herald table The engine.
local function open(panel, state, total, delay, herald)
  local options = state.options
  local update, done, stop = options.onUpdate, options.onDone, options.onStop
  local run
  local active = true
  local function rest()
    active = false
    hooks.active[panel] = nil
    if run ~= nil then
      run:Release()
      run = nil
    end
  end
  hooks.active[panel] = rest
  panel.frame:SetAlpha(0)
  -- Every frame, not as poses under a theme's stop motion: the run draws itself.
  options.smooth = true
  options.onUpdate = function(x)
    update(x)
    if not active then
      return
    end
    guard(function()
      if not herald:Opens() or not panel.frame:IsShown() then
        -- Its theme went (or the panel did): shown plainly, it finishes as BetterBags has it.
        rest()
        panel.frame:SetAlpha(1)
        return
      end
      local t = math.min(total, state.elapsed - delay)
      if t < 0 then
        return
      end
      -- Over where its body is once its delay is up (a chained bag waiting unseen is in place by then).
      run = run or herald:Begin(panel, "Open")
      panel.frame:SetAlpha(run:Unfold(t))
    end)
  end
  options.onDone = function()
    if active then
      guard(function()
        if run ~= nil then
          run:Linger(total)
          run = nil
        end
        rest()
        panel.frame:SetAlpha(1)
      end)
    end
    if done ~= nil then
      done()
    end
  end
  options.onStop = function()
    if active then
      guard(function()
        rest()
        panel.frame:SetAlpha(1)
      end)
    end
    if stop ~= nil then
      stop()
    end
  end
end

-- close takes over the tween Hide started to slide the panel out: it holds the panel where it stood for the close's
-- panel part while the drawbridge rises over it, fading it under it; at its end the gate goes on alone, the panel is put
-- where the slide would have left it, and BetterBags hides it.
---@param panel table
---@param state table
---@param run table
---@param total number
---@param start number The panel's alpha as it began to close (a half-shown panel closes from there).
---@param herald table The engine.
local function close(panel, state, run, total, start, herald)
  local options = state.options
  local update, done, stop = options.onUpdate, options.onDone, options.onStop
  local hold, to = options.from, options.to
  local active = true
  local function rest()
    active = false
    hooks.active[panel] = nil
    if run ~= nil then
      run:Release()
      run = nil
    end
  end
  hooks.active[panel] = rest
  -- The open it cut short (if any) put the panel at full strength as it stopped: back where it was.
  panel.frame:SetAlpha(start)
  options.duration = total
  options.ease = "linear"
  options.smooth = true
  options.onUpdate = function()
    -- Where it stands, whatever happens to the drawbridge.
    update(hold)
    if not active then
      return
    end
    guard(function()
      if not herald:Closes() or not panel.frame:IsShown() then
        -- Its theme went (or the panel did): as it was when it began to close, it closes plainly at the end.
        rest()
        panel.frame:SetAlpha(start)
        return
      end
      panel.frame:SetAlpha(start * run:Raise(math.min(total, state.elapsed)))
    end)
  end
  options.onDone = function()
    if active then
      guard(function()
        if run ~= nil then
          run:Linger(total)
          run = nil
        end
        rest()
      end)
    end
    update(to)
    if done ~= nil then
      done()
    end
    -- Hidden by now: at full strength for whatever opens it next.
    panel.frame:SetAlpha(1)
  end
  options.onStop = function()
    if active then
      guard(function()
        rest()
        panel.frame:SetAlpha(1)
      end)
    end
    if stop ~= nil then
      stop()
    end
  end
end

-- UNSEEN is the alpha under which a panel counts as never seen: it goes without a gate over it.
local UNSEEN = 0.01

-- unseen takes over the plain slide out of a panel never seen (shown and hidden at once, closed under the banner before
-- it showed, a chained bag in its delay): it stays unseen as it goes (a small panel's place sets its alpha every frame,
-- next/panel.lua's setOffset), and is at full strength again once hidden or stopped. BetterBags' own calls only, so it
-- runs even once the hooks are off: a panel is never left unseen.
---@param panel table
---@param state table
---@param start number
local function unseen(panel, state, start)
  local options = state.options
  local update, done, stop = options.onUpdate, options.onDone, options.onStop
  panel.frame:SetAlpha(start)
  options.onUpdate = function(x)
    update(x)
    panel.frame:SetAlpha(start)
  end
  options.onDone = function()
    if done ~= nil then
      done()
    end
    panel.frame:SetAlpha(1)
  end
  options.onStop = function()
    panel.frame:SetAlpha(1)
    if stop ~= nil then
      stop()
    end
  end
end

-- InstallOn wraps a panel prototype's moveIn and Hide, keeping the originals on it (_betterBagsThemesHerald), once:
-- loaded again, it wraps the originals afresh. A prototype or tween module lacking what it needs is left alone. Returns
-- whether it is installed.
---@param proto table NextPanel.proto.
---@param tween table NextTween.
---@return boolean
function hooks:InstallOn(proto, tween)
  if type(proto) ~= "table" or type(tween) ~= "table" or type(tween.tweens) ~= "table" then
    return false
  end
  local saved = proto._betterBagsThemesHerald
  local moveIn = saved and saved.moveIn or proto.moveIn
  local hide = saved and saved.Hide or proto.Hide
  if type(moveIn) ~= "function" or type(hide) ~= "function" then
    return false
  end
  self.active = self.active or {}
  local onError = function(err)
    hooks:Fail(err)
  end
  proto._betterBagsThemesHerald = { moveIn = moveIn, Hide = hide, onError = onError }
  -- A lingering run whose draw fails (on an engine's driver, out of any hook's guard) turns the hooks off, once.
  for _, engine in ipairs(engines()) do
    engine.OnError = onError
  end

  proto.moveIn = function(panel, from, to, duration, ease, delay)
    local ok, herald = guard(function()
      -- Opening again, herald or not: the last close's gate (or an open's banner) still lingering goes.
      releaseAll(panel)
      return wants("Open")
    end)
    if not ok or not herald then
      return moveIn(panel, from, to, duration, ease, delay)
    end
    local _, total = guard(function()
      return herald:OpenTime()
    end)
    if type(total) ~= "number" then
      return moveIn(panel, from, to, duration, ease, delay)
    end
    local before = tween.tweens[panel]
    -- Held where it rests for the open's panel part: its own end still says it has shown and couples the chain.
    local result = moveIn(panel, to, to, total, "linear", delay)
    guard(function()
      local state = started(tween, panel, before)
      if state ~= nil then
        open(panel, state, total, delay or 0, herald)
      end
    end)
    return result
  end

  proto.Hide = function(panel, ctx)
    local ok, herald = guard(function()
      if not panel.frame:IsShown() or panel.closing then
        -- Hide does nothing then (next/panel.lua's Hide returns): what lingers is left to finish.
        return nil
      end
      -- Closing, herald or not: the open's banner still lingering goes.
      releaseAll(panel)
      return wants("Close")
    end)
    if not ok or not herald then
      return hide(panel, ctx)
    end
    -- Read before Hide replaces the panel's tween: an open it cuts short puts the panel at full strength as it stops.
    local start = panel.frame:GetAlpha()
    if start < UNSEEN then
      -- Never seen: no gate over it; it goes plainly, unseen.
      local before = tween.tweens[panel]
      local result = hide(panel, ctx)
      local state = started(tween, panel, before)
      if state ~= nil and panel.closing then
        unseen(panel, state, start)
      end
      return result
    end
    -- Begun where it stands, before it starts to go.
    local _, run = guard(function()
      return herald:Begin(panel, "Close")
    end)
    local _, total = guard(function()
      return herald:CloseTime()
    end)
    local before = tween.tweens[panel]
    local result = hide(panel, ctx)
    local taken = false
    if run ~= nil and type(total) == "number" then
      guard(function()
        local state = started(tween, panel, before)
        if state ~= nil and panel.closing then
          close(panel, state, run, total, start, herald)
          taken = true
        end
      end)
    end
    if not taken and run ~= nil then
      pcall(run.Release, run)
    end
    return result
  end
  return true
end

-- UninstallFrom puts a prototype's own moveIn and Hide back.
---@param proto table
function hooks:UninstallFrom(proto)
  local saved = type(proto) == "table" and proto._betterBagsThemesHerald or nil
  if saved == nil then
    return
  end
  proto.moveIn = saved.moveIn
  proto.Hide = saved.Hide
  proto._betterBagsThemesHerald = nil
  -- The engines no longer tell hooks that are off (only this install's report: another may have replaced it).
  for _, engine in ipairs(engines()) do
    if engine.OnError == saved.onError then
      engine.OnError = nil
    end
  end
end

-- At load (after BetterBags, a dependency): BetterBags' panels when it has them; a BetterBags without Next, or whose
-- panels have changed, is left alone.
hooks.installed = false
if addon ~= nil then
  local nextPanel = addon:GetModule('NextPanel', true)
  local tween = addon:GetModule('NextTween', true)
  if nextPanel ~= nil and tween ~= nil then
    hooks.installed = hooks:InstallOn(nextPanel.proto, tween)
  end
end
