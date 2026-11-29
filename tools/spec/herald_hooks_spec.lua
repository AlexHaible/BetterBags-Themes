-- herald_hooks_spec.lua -- HeraldHooks (themes/next/HeraldHooks.lua): this addon's Races - Human theme opening a Next panel
-- under a herald's banner and closing it behind a gate (ns.Herald, Panel.Herald), on BetterBags' real backpack and bank
-- panels, though this addon adds no code to BetterBags: it wraps the panel prototype's moveIn and Hide (NextPanel.proto)
-- and takes over the tween BetterBags plays for each. Every other theme opens and closes exactly as before. Run from a
-- BetterBags checkout with this addon's folder in BETTERBAGS_THEMES (tools/spec/README.md). The panels' harness (the
-- stubs and settings a real panel needs) is BetterBags' own, from its spec/next/theme_panel_spec.lua.
local THEMES = os.getenv("BETTERBAGS_THEMES") or "../BetterBags-Themes"
if THEMES:sub(-1) ~= "/" then
  THEMES = THEMES .. "/"
end
-- the real backpack and bank panels.
local addon = LibStub("AceAddon-3.0"):GetAddon("BetterBags")

LoadBetterBagsModule("core/context.lua")

local createdStubs = {}
local function trackStub(name)
  local mod, created = StubBetterBagsModule(name)
  if created then table.insert(createdStubs, name) end
  return mod
end

local const = trackStub("Constants")
const.BAG_KIND = const.BAG_KIND or { BACKPACK = 0, BANK = 1 }
local BACKPACK, BANK = const.BAG_KIND.BACKPACK, const.BAG_KIND.BANK

local stubs = {
  L = trackStub("Localization"),
  itemFrame = trackStub("ItemFrame"),
  items = trackStub("Items"),
  database = trackStub("Database"),
  groups = trackStub("Groups"),
  events = trackStub("Events"),
  searchBox = trackStub("SearchBox"),
  sonata = trackStub("Sonata"),
  money = trackStub("MoneyFrame"),
  cursorPlacement = trackStub("CursorPlacement"),
  backpackBehavior = trackStub("BackpackBehavior"),
  bankBehavior = trackStub("BankBehavior"),
  bankSlots = trackStub("BankSlots"),
  menuButton = trackStub("BagMenuButton"),
  sectionFrame = trackStub("SectionFrame"),
  categories = trackStub("Categories"),
  bagButton = trackStub("BagButton"),
  bagSystem = trackStub("BagSystem"),
}

local replaced = {}
local function override(tbl, key, value)
  table.insert(replaced, { tbl, key, rawget(tbl, key) })
  tbl[key] = value
end
local function restore()
  for i = #replaced, 1, -1 do
    replaced[i][1][replaced[i][2]] = replaced[i][3]
  end
  replaced = {}
end

LoadBetterBagsModule("render/render.lua")
LoadBetterBagsModule("render/drawable.lua")
LoadBetterBagsModule("render/scrollbox.lua")
local modules = { { "NextStyle", "next/style.lua" }, { "NextTween", "next/tween.lua" },
  { "NextFrameArt", "next/frameart.lua" }, { "NextFill", "next/fill.lua" }, { "NextControls", "next/controls/base.lua" }, { "NextScrollBar", "next/controls/scrollbar.lua" },
  { "NextSparkles", "next/sparkles.lua" }, { "NextLift", "next/lift.lua" }, { "NextTabs", "next/tabs.lua" }, { "NextContent", "next/content.lua" },
  { "NextDockCard", "next/dockcard.lua" }, { "NextDock", "next/dock.lua" }, { "NextDrag", "next/drag.lua" }, { "NextChain", "next/chain.lua" },
  { "NextOrnaments", "next/ornaments.lua" }, { "NextMenuButton", "next/menubutton.lua" }, { "NextGlitch", "next/glitch.lua" }, { "NextRain", "next/rain.lua" }, { "NextShatter", "next/shatter.lua" }, { "NextSnow", "next/snow.lua" }, { "NextThreads", "next/threads.lua" }, { "NextSmoke", "next/smoke.lua" }, { "NextBats", "next/bats.lua" }, { "NextBeam", "next/beam.lua" }, { "NextStopMotion", "next/stopmotion.lua" }, { "NextPaper", "next/paper.lua" }, { "NextPanel", "next/panel.lua" },
  { "Currencies", "data/currencies.lua" }, { "NextCurrencyEntry", "next/currencyentry.lua" },
  { "NextCurrencyDrag", "next/currencydrag.lua" },
  { "NextCurrencyTracker", "next/currencytracker.lua" }, { "NextCurrencyStrip", "next/currencystrip.lua" }, { "NextBag", "next/bag.lua" }, { "NextBank", "next/bank.lua" } }
for _, m in ipairs(modules) do
  ResetModuleStub(m[1], m[2])
  LoadBetterBagsModule(m[2])
end

local nextBag = addon:GetModule("NextBag")
local nextBank = addon:GetModule("NextBank")
local nextDrag = addon:GetModule("NextDrag")
local chain = addon:GetModule("NextChain")
local tween = addon:GetModule("NextTween")
local render = addon:GetModule("Render")
local motion = addon:GetModule("Motion")
local context = addon:GetModule("Context")
local sonataNext = addon:GetModule("SonataNext")

local SECTION_GRID = 2

-- This addon's engine and hooks, loaded as its TOC loads them, once BetterBags' panels are.
local ns = {}
for _, file in ipairs({ "themes/next/Herald.lua", "themes/next/Forge.lua", "themes/next/Bloom.lua",
  "themes/next/Gizmo.lua", "themes/next/Prism.lua", "themes/next/Howl.lua", "themes/next/Rift.lua",
  "themes/next/Beacon.lua", "themes/next/Magma.lua", "themes/next/Tide.lua", "themes/next/Scrap.lua",
  "themes/next/Brush.lua", "themes/next/Hatch.lua", "themes/next/Chisel.lua", "themes/next/Sunfire.lua",
  "themes/next/Wardrum.lua", "themes/next/Grave.lua", "themes/next/Stampede.lua", "themes/next/Hex.lua", "themes/next/Jackpot.lua", "themes/next/Siphon.lua", "themes/next/Avalanche.lua", "themes/next/Hunt.lua", "themes/next/Soar.lua", "themes/next/Caravan.lua", "themes/next/Tangle.lua", "themes/next/Glaze.lua", "themes/next/Genie.lua", "themes/next/Expose.lua", "themes/next/Gilt.lua", "themes/next/Zephyr.lua", "themes/next/Tempest.lua", "themes/next/HeraldHooks.lua" }) do
  assert(loadfile(THEMES .. file))("BetterBags-Themes", ns)
end
local herald, forge, bloom, gizmo, prism, howl, rift, beacon, magma, tide, scrap, brush, hatch, chisel, sunfire, wardrum,
  grave, stampede, hex, jackpot, siphon, avalanche, hunt, soar, caravan, tangle, glaze, genie, expose, gilt, zephyr, tempest, hooks =
  ns.Herald, ns.Forge, ns.Bloom, ns.Gizmo, ns.Prism, ns.Howl, ns.Rift, ns.Beacon, ns.Magma, ns.Tide, ns.Scrap,
  ns.Brush, ns.Hatch, ns.Chisel, ns.Sunfire, ns.Wardrum, ns.Grave, ns.Stampede, ns.Hex, ns.Jackpot, ns.Siphon, ns.Avalanche, ns.Hunt, ns.Soar, ns.Caravan, ns.Tangle, ns.Glaze, ns.Genie, ns.Expose, ns.Gilt, ns.Zephyr, ns.Tempest, ns.HeraldHooks
local nextPanel = addon:GetModule("NextPanel")

describe("HeraldHooks on BetterBags Next's panels", function()
  local db, sent, buttons, slots, placed

  local function ctx() return context:New("spec") end

  local function finishTweens()
    for _ = 1, 400 do
      local update = tween.driver and tween.driver:GetScript("OnUpdate")
      if update == nil then return end
      update(tween.driver, 0.05)
    end
  end

  local function fakeButton(slotkey)
    local b = { slotkey = slotkey, frame = CreateFrame("Frame") }
    b.frame:SetSize(37, 37)
    function b:SetItemFromData(_, data) self.data = data end
    function b:SetFreeSlots(_, data) self.data = data end
    function b:SetSize(_, w, h) self.frame:SetSize(w, h) end
    function b:GetItemData() return self.data end
    function b:UpdateSearch() end
    function b:UpdateCooldown() return "unchanged" end
    function b:Release() end
    return b
  end

  local function item(slotkey, category)
    return { slotkey = slotkey, itemInfo = { category = category } }
  end

  before_each(function()
    UseNextCurrencies(stubs.database, override)
    render:Init()
    tween:Init()
    motion:Init()
    nextDrag:Init()
    chain:Init()
    sent, buttons, placed = {}, {}, {}
    db = { size = "full", theme = "Default", animation = {}, places = {}, smallChain = "apart", view = { [BACKPACK] = SECTION_GRID, [BANK] = SECTION_GRID },
      active = { [BACKPACK] = 1, [BANK] = 10 } }
    slots = {
      [BACKPACK] = { sortedItems = {}, tabs = { [1] = { categories = { { name = "Herbs" } }, items = { item("0_1", "Herbs") } } } },
      [BANK] = { sortedItems = {}, tabs = { [10] = { categories = { { name = "Ore" } }, items = { item("6_1", "Ore") } } } },
    }
    UIParent:_SetRect(0, 0, 1920, 1200)
    override(addon, "isRetail", true)
    override(addon, "isForever", false)
    override(addon, "hasWarbank", true)
    override(addon, "atBank", false)
    override(const, "BANK_TAB", { BANK = -2, ACCOUNT_BANK_1 = 12 })
    override(const, "BAG_VIEW", { SECTION_GRID = SECTION_GRID, SECTION_ALL_BAGS = 4 })
    override(const, "ACCOUNT_BANK_BAGS", { [12] = 12 })
    override(stubs.L, "G", function(_, key) return key end)
    override(stubs.itemFrame, "GetButton", function(_, _, slotkey)
      buttons[slotkey] = buttons[slotkey] or fakeButton(slotkey)
      return buttons[slotkey]
    end)
    override(stubs.items, "GetAllSlotInfo", function() return slots end)
    override(stubs.items, "ExpireRecentItems", function() return false end)
    override(stubs.items, "ClearBankCache", function() end)
    override(stubs.database, "GetNextTheme", function() return db.theme end)
    override(stubs.database, "GetNextAnimation", function(_, name) return db.animation[name] ~= false end)
    override(stubs.database, "GetNextIconScale", function() return 100 end)
    override(stubs.database, "GetNextBagScale", function() return 100 end)
    override(stubs.database, "GetNextFitNamesWhileOpen", function() return false end)
    override(stubs.database, "SetNextTheme", function(_, key) db.theme = key end)
    override(stubs.database, "GetNextSize", function() return db.size end)
    override(stubs.database, "GetNextSectionColumns", function() return 1 end)
    override(stubs.database, "GetNextSectionFill", function() return "across" end)
    override(stubs.database, "GetNextSectionSpan", function() return false end)
    override(stubs.database, "GetNextSectionCompact", function() return false end)
    override(stubs.database, "GetNextSectionWideRows", function() return 2 end)
    override(stubs.database, "SetNextSize", function(_, size) db.size = size end)
    override(stubs.database, "GetNextSmallPlace", function(_, kind)
      local p = db.places[kind]
      if p then return p[1], p[2] end
    end)
    override(stubs.database, "SetNextSmallPlace", function(_, kind, x, y) db.places[kind] = { x, y } end)
    -- Clamp Bags to Screen (window.md §3a): small panels kept on the screen.
    override(stubs.database, "GetClampBagsToScreen", function() return true end)
    override(stubs.database, "GetNextSmallSize", function() return nil end)
    override(stubs.database, "SetNextSmallSize", function() end)
    override(stubs.database, "GetNextSmallChain", function() return db.smallChain end)
    override(stubs.database, "SetNextSmallChain", function(_, layout) db.smallChain = layout end)
    override(stubs.database, "GetNextChain", function() return "apart" end)
    -- No tab order saved (docs/next-batch-2.md §5).
    override(stubs.database, "GetNextTabOrder", function() return {} end)
    override(stubs.database, "GetGroupsEnabled", function() return false end)
    override(stubs.database, "GetActiveGroup", function(_, kind) return db.active[kind] end)
    override(stubs.database, "SetActiveGroup", function(_, kind, id) db.active[kind] = id end)
    override(stubs.database, "GetInBagSearch", function() return true end)
    override(stubs.database, "GetShowBankTabs", function() return false end)
    override(stubs.database, "GetBagView", function(_, kind) return db.view[kind] end)
    override(stubs.database, "SetBagView", function(_, kind, view) db.view[kind] = view end)
    override(stubs.groups, "GetAllGroups", function() return {} end)
    override(stubs.groups, "GetGroup", function(_, kind, id)
      if kind == BANK and id == 10 then return { id = 10, name = "Bank", bankType = 1, isDefault = true } end
    end)
    override(stubs.groups, "GetDefaultBankGroup", function() return { id = 10, name = "Bank", bankType = 1, isDefault = true } end)
    override(stubs.groups, "IsDefaultGroup", function() return true end)
    override(stubs.events, "SendMessage", function(_, _, name, opts) table.insert(sent, { name, opts }) end)
    override(stubs.events, "RegisterMessage", function() end)
    override(stubs.events, "RegisterEvent", function() end)
    override(stubs.events, "BucketEvent", function() end)
    override(stubs.searchBox, "CreateBox", function(_, kind, parent)
      local box = { kind = kind, frame = CreateFrame("Frame", nil, parent) }
      box.textBox = CreateFrame("EditBox", nil, box.frame, "BagSearchBoxTemplate")
      box.helpText = box.textBox.Instructions
      return box
    end)
    override(stubs.sonata, "UnregisterElement", function() end)
    override(stubs.money, "Create", function()
      return { frame = CreateFrame("Frame"), Update = function() end }
    end)
    override(stubs.cursorPlacement, "PlaceCursorItem", function(_, kind) table.insert(placed, kind) return "placed" end)
    override(stubs.backpackBehavior, "Create", function() return {} end)
    override(stubs.bankBehavior, "SuppressBlizzardBankPanel", function() end)
    override(stubs.bankBehavior, "proto", { UpdatePurchaseBankButton = function() end })
    override(stubs.bankSlots, "GetBagSocketIndex", function() return nil end)
    override(C_Bank, "FetchPurchasedBankTabData", function() return {} end)
    override(C_Bank, "FetchNextPurchasableBankTabData", function() return nil end)
    override(C_Bank, "CloseBankFrame", function() end)
    override(addon, "SetBlizzardBankType", function() end)
    override(addon, "TriggerItemContextChanged", function() end)
    override(addon, "ForceHideBlizzardBags", function() end)
    override(_G, "PlaySound", function() end)
    override(_G, "InCombatLockdown", function() return false end)
    _G._cursorHasItem = false
    _G._cursorType = nil
    sonataNext:Init()
  end)

  after_each(function()
    UseNextTheme(nil)
    restore()
    _G._cursorHasItem = false
    _G._cursorType = nil
  end)

  teardown(function()
    hooks:UninstallFrom(nextPanel.proto)
    herald:Init()
    forge:Init()
    bloom:Init()
    gizmo:Init()
    prism:Init()
    howl:Init()
    rift:Init()
    beacon:Init()
    magma:Init()
    tide:Init()
    scrap:Init()
    brush:Init()
    hatch:Init()
    chisel:Init()
    sunfire:Init()
    wardrum:Init()
    grave:Init()
    stampede:Init()
    hex:Init()
    jackpot:Init()
    siphon:Init()
    avalanche:Init()
    hunt:Init()
    soar:Init()
    caravan:Init()
    tangle:Init()
    glaze:Init()
    genie:Init()
    expose:Init()
    gilt:Init()
    zephyr:Init()
    tempest:Init()
    for i = #modules, 1, -1 do ResetModuleStub(modules[i][1]) end
    for i = #createdStubs, 1, -1 do ResetModuleStub(createdStubs[i]) end
    FreshNextThemes()
  end)


  -- apply registers t as the theme "Spec" and applies it, as the theme pane's preview does.
  local function apply(t)
    sonataNext.themes.Spec = nil
    t.Name = "Spec"
    sonataNext:RegisterTheme(t)
    sonataNext:ApplyTheme(ctx(), "Spec", false)
  end

  local function backToDefault()
    sonataNext:ApplyTheme(ctx(), "Default", false)
  end

  local function opened(create)
    local panel = create(ctx())
    panel:Show(ctx())
    finishTweens()
    return panel
  end


  local HERALD = {
    Open = {
      Reveal = { 0.55, 0.75 },
      Banner = {
        Texture = "Glow", Color = "White", Rows = 4, Lift = 30,
        Inset = { Inner = 10, Outer = 20 },
        Roll = { Texture = "Glow", Height = 20, Shrink = 0.5 },
        Rod = { Texture = "Glow", Color = "Gold", Height = 10, Overhang = 8 },
        Ripple = { Amplitude = 6, Waves = 1.5, Speed = 2, Decay = 3, Shade = 0.2 },
        Sway = { Amount = 2, Rate = 1.5 },
        Unfurl = { 0, 0.5 },
        Away = { 0.6, 0.9 },
      },
      Flare = {
        At = 0.45, Center = { 0.5, 0.4 },
        Core = { Texture = "Glow", Color = "Gold", Size = 90, Time = 0.5 },
        Ring = { Texture = "Glow", Color = "Gold", From = 20, To = 260, Time = 0.35 },
        Rays = { Texture = "Glow", Color = "Gold", Count = 6, Length = 220, Width = 26, Spin = 20, Time = 0.6 },
        Motes = { Texture = "Glow", Color = "Gold", Count = 8, Speed = { 40, 160 }, Life = { 0.4, 0.9 } },
      },
    },
    Close = {
      Hide = 0.28,
      Fade = { 0.6, 0.95 },
      Drawbridge = { Texture = "Glow", Raise = { 0, 0.28 }, Lean = 0.35, Lit = 0.6 },
      Portcullis = { Texture = "Glow", Drop = { 0.28, 0.48 }, Bounce = 0.12, Overshoot = 6 },
      Slam = { Shake = 2, Decay = 0.15,
        Dust = { Texture = "Glow", Count = 6, Size = { 18, 40 }, Drift = { 10, 40 }, Life = { 0.3, 0.6 } },
        Glint = { Texture = "Glow", Color = "Gold", Size = 64, Time = 0.2 } },
    },
  }

  local function copy(t)
    local out = {}
    for k, v in pairs(t) do
      out[k] = type(v) == "table" and copy(v) or v
    end
    return out
  end

  describe("a herald's banner and a castle's gate (Panel.Herald)", function()
    local savedRandom, begun

    local function heralding(without)
      apply({ Panel = { Herald = not without and copy(HERALD) or nil } })
    end

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(herald.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = herald:Layer().driver
      for _ = 1, 60 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      savedRandom = herald.Random
      local seed = 3
      herald.Random = function()
        seed = (seed * 16807) % 2147483647
        return seed / 2147483647
      end
      herald:Init()
      hooks.broken = false
      begun = {}
      local begin = herald.Begin
      override(herald, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase, panel = panel })
        return run
      end)
      heralding()
    end)

    after_each(function()
      herald.Random = savedRandom
      herald:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("is installed on the panels' prototype, every kind's panel going through it", function()
      assert.is_true(hooks.installed)
      local saved = nextPanel.proto._betterBagsThemesHerald
      assert.is_not_nil(saved, "its originals kept on the prototype")
      assert.are_not.equal(saved.moveIn, nextPanel.proto.moveIn)
      assert.are_not.equal(saved.Hide, nextPanel.proto.Hide)
    end)

    it("unfurls the banner where the panel rests, the panel unseen under it, then shown by the lock", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset, "in place, not sliding in")
      assert.are.equal(0, bag.frame:GetAlpha())
      step(0.05)
      assert.are.equal("Open", begun[1].phase)
      local run = begun[1].run
      local left, top, height, width = bag:BodyRect()
      assert.are.same({ left, top, height, width }, { run.left, run.top, run.h, run.w }, "over its body")
      step(0.25)
      assert.are.equal(0, bag.frame:GetAlpha(), "unseen while it unfurls")
      assert.is_true(run.rows[1].texture:IsShown(), "the banner coming down")
      step(0.35)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "showing under it: " .. alpha)
      assert.is_nil(shownAt)
      finishTweens()
      assert.is_true(shownAt, "says it has shown")
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering(), "its banner going and its flare dying away on their own")
      clear()
      assert.are.equal(0, lingering())
      assert.are.equal(0, #run.rows, "given back")
    end)

    it("says it has shown at the end of its Reveal, inside the second a bank waits", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.is_true(shownAt)
      assert.is_true(math.abs(t - herald:OpenTime()) < 0.02, "at " .. t)
      assert.is_true(t < 0.95)
    end)

    it("gives its banner back when Escape hides it mid-open, at full strength", function()
      local bag = nextBag:Create(ctx())
      bag:Show(ctx())
      step(0.2)
      local run = begun[1].run
      bag.frame:Hide()
      bag.frame:GetScript("OnHide")(bag.frame)
      assert.are.equal(0, #run.rows)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(0, lingering())
    end)

    it("shows plainly when its theme goes mid-open, and still says it has shown", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      step(0.2)
      local run = begun[1].run
      heralding(true)
      step(0.05)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(0, #run.rows)
      finishTweens()
      assert.is_true(shownAt)
    end)

    it("raises the drawbridge over it where it stands, hides it when it stands, the gate falling on its own after", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.is_true(bag.closing)
      assert.are.equal("Close", begun[#begun].phase)
      local run = begun[#begun].run
      step(0.14)
      assert.are.equal(base, bag.offset, "where it stands")
      assert.is_true(run.bridge:IsShown(), "the drawbridge rising")
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading under it: " .. alpha)
      step(0.12)
      assert.is_true(bag.frame:IsShown(), "not yet")
      step(0.03)
      assert.is_false(bag.frame:IsShown(), "gone once it stands")
      assert.is_false(bag.closing)
      assert.are.equal(1, bag.frame:GetAlpha(), "at full strength for its next open")
      assert.are.equal(1, lingering(), "the portcullis falling on its own")
      clear()
      assert.are.equal(0, lingering())
    end)

    it("leaves the panel where a slide out would have, once hidden", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      bag:Hide(ctx())
      local to = bag.target
      finishTweens()
      assert.are.equal(to, bag.offset)
    end)

    it("opens again from under the drawbridge when shown mid-close", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      bag:Hide(ctx())
      step(0.1)
      local closing = begun[#begun].run
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.is_nil(closing.bridge, "the drawbridge given back")
      assert.is_true(bag.frame:IsShown())
      finishTweens()
      assert.is_true(shownAt)
      assert.is_true(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal("Open", begun[#begun].phase)
    end)

    it("closes plainly when its theme goes mid-close", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      bag:Hide(ctx())
      local run = begun[#begun].run
      step(0.1)
      heralding(true)
      step(0.05)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.is_nil(run.bridge)
      finishTweens()
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(0, lingering())
    end)

    it("mirrors on the bank, on the left of the screen, and closes it the same way", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.05)
      local run = begun[#begun].run
      assert.are.equal("LEFT", bank.side)
      assert.is_true(run.mirrored)
      finishTweens()
      assert.are.equal(1, bank.frame:GetAlpha())
      bank:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      finishTweens()
      assert.is_false(bank.frame:IsShown())
    end)

    it("covers a small panel's own body", function()
      db.size = "small"
      heralding()
      local bag = nextBag:Create(ctx())
      bag:Show(ctx())
      step(0.05)
      local run = begun[#begun].run
      local left, top, height, width, scale = bag:BodyRect()
      assert.are.same({ left, top, height, width, scale }, { run.left, run.top, run.h, run.w, run.s })
      step(0.3)
      assert.are.equal(0, bag.frame:GetAlpha(), "unseen though a small panel fades by its place")
      finishTweens()
      assert.are.equal(1, bag.frame:GetAlpha())
    end)

    it("slides in and out as any theme's without one, never calling it", function()
      heralding(true)
      local bag = nextBag:Create(ctx())
      bag:Show(ctx())
      assert.are_not.equal(0, bag.offset, "sliding in")
      finishTweens()
      bag:Hide(ctx())
      finishTweens()
      assert.are.equal(0, #begun)
      assert.is_false(bag.frame:IsShown())
    end)

    it("leaves a theme with BetterBags' own open and close to them", function()
      local panel = { Herald = copy(HERALD), Beam = {
        Sparkles = { Texture = "Glow", Colors = { "White" }, Density = 1, Size = { 8, 8 }, Twinkle = { 4, 4 } },
        Open = { Reveal = { 0.2, 0.5 }, Sparkles = { 0, 0.1, 0.4, 0.8 } },
        Close = { Fade = { 0.15, 0.4 }, Sparkles = { 0, 0.1, 0.4, 0.7 } } } }
      local beam = addon:GetModule("NextBeam")
      beam:Init()
      local beamed = {}
      local beginBeam = beam.Begin
      override(beam, "Begin", function(self, p, phase)
        table.insert(beamed, phase)
        return beginBeam(self, p, phase)
      end)
      apply({ Panel = panel })
      local bag = nextBag:Create(ctx())
      bag:Show(ctx())
      finishTweens()
      bag:Hide(ctx())
      finishTweens()
      assert.are.equal(0, #begun)
      assert.are.same({ "Open", "Close" }, beamed, "BetterBags' beam ran both ways")
      beam:Init()
    end)

    it("falls back to the plain open and close if its own code fails, and stays out of the way after", function()
      override(herald, "Begin", function() error("a BetterBags that changed under it") end)
      local errors = 0
      override(_G, "geterrorhandler", function() return function() errors = errors + 1 end end)
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      step(0.1)
      assert.is_true(hooks.broken)
      assert.are.equal(1, bag.frame:GetAlpha(), "shown plainly")
      finishTweens()
      assert.is_true(shownAt, "still says it has shown")
      assert.are.equal(1, errors, "reported once")
      local base = bag.offset
      bag:Hide(ctx())
      step(0.05)
      assert.are_not.equal(base, bag.offset, "sliding out: the plain close, not held for a drawbridge")
      finishTweens()
      assert.is_false(bag.frame:IsShown(), "closes plainly")
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, errors, "never again")
    end)

    it("closes plainly if its own code fails as the panel closes", function()
      local begin = herald.Begin
      override(herald, "Begin", function(self, panel, phase)
        if phase == "Close" then error("a BetterBags that changed under it") end
        return begin(self, panel, phase)
      end)
      local errors = 0
      override(_G, "geterrorhandler", function() return function() errors = errors + 1 end end)
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.is_true(hooks.broken)
      step(0.05)
      assert.are_not.equal(base, bag.offset, "sliding out")
      finishTweens()
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, errors)
    end)

    it("still says it has shown if its own code fails as the open ends", function()
      local begin = herald.Begin
      override(herald, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        run.Linger = function() error("a BetterBags that changed under it") end
        return run
      end)
      local errors = 0
      override(_G, "geterrorhandler", function() return function() errors = errors + 1 end end)
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      finishTweens()
      assert.is_true(shownAt)
      assert.is_true(hooks.broken)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, errors)
      assert.are.equal(0, lingering())
    end)

    -- The bug review's findings (next-themes-human.md, "The bug review").
    it("gives back the last close's gate when the panel opens again under it (finding 1)", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      bag:Hide(ctx())
      finishTweens()
      local gate = begun[#begun].run
      assert.is_true(herald.living[gate], "the gate still falling")
      bag:Show(ctx())
      assert.is_true(gate.released, "given back as it opens")
      assert.is_nil(herald.living[gate])
      step(0.05)
      assert.are.equal("Open", begun[#begun].phase)
    end)

    it("gives it back when the panel opens plainly under another theme, too", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      bag:Hide(ctx())
      finishTweens()
      local gate = begun[#begun].run
      heralding(true)
      bag:Show(ctx())
      assert.is_true(gate.released)
      finishTweens()
      assert.are.equal(1, bag.frame:GetAlpha())
    end)

    it("gives back the open's lingering banner when the panel closes again", function()
      local bag = nextBag:Create(ctx())
      bag:Show(ctx())
      finishTweens()
      local banner = begun[1].run
      assert.is_true(herald.living[banner])
      bag:Hide(ctx())
      assert.is_true(banner.released)
      assert.are.equal("Close", begun[#begun].phase)
    end)

    it("turns itself off on an error in a lingering run, the driver stopping with none left (finding 2)", function()
      local bad = copy(HERALD)
      bad.Close.Slam.Shake = "2x"
      apply({ Panel = { Herald = bad } })
      local errors = 0
      override(_G, "geterrorhandler", function() return function() errors = errors + 1 end end)
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      bag:Hide(ctx())
      finishTweens()
      local d = herald:Layer().driver
      for _ = 1, 5 do
        local u = d:GetScript("OnUpdate")
        if u then assert.has_no.errors(function() u(d, 0.05) end) end
      end
      assert.are.equal(1, errors, "reported once")
      assert.is_true(hooks.broken)
      assert.are.equal(0, lingering())
      assert.is_nil(d:GetScript("OnUpdate"))
    end)

    it("closes a half-shown panel from where it was, never full first (finding 3)", function()
      local bag = nextBag:Create(ctx())
      bag:Show(ctx())
      step(0.6)
      local before = bag.frame:GetAlpha()
      assert.is_true(before > 0 and before < 1)
      bag:Hide(ctx())
      assert.is_true(math.abs(bag.frame:GetAlpha() - before) < 1e-6, "as it was: " .. bag.frame:GetAlpha())
      step(0.05)
      local x = 0.05 / 0.28
      assert.is_true(math.abs(bag.frame:GetAlpha() - before * (1 - x * x)) < 1e-6, "fading from there")
      finishTweens()
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
    end)

    it("gives back what lingers and stops its driver when it turns itself off (finding 5)", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      assert.are.equal(1, lingering())
      override(_G, "geterrorhandler", function() return function() end end)
      hooks:Fail("spec")
      assert.are.equal(0, lingering())
      assert.is_nil(herald:Layer().driver:GetScript("OnUpdate"))
      assert.are.equal(1, bag.frame:GetAlpha())
    end)

    it("opens under the banner and slides out under a theme with only an Open", function()
      local only = copy(HERALD)
      only.Close = nil
      apply({ Panel = { Herald = only } })
      local bag = opened(function(c) return nextBag:Create(c) end)
      assert.are.equal("Open", begun[1].phase)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      step(0.05)
      assert.are_not.equal(base, bag.offset, "sliding out")
      finishTweens()
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, #begun)
    end)

    it("slides in and closes behind the gate under a theme with only a Close", function()
      local only = copy(HERALD)
      only.Open = nil
      apply({ Panel = { Herald = only } })
      local bag = nextBag:Create(ctx())
      bag:Show(ctx())
      assert.are_not.equal(0, bag.offset, "sliding in")
      finishTweens()
      assert.are.equal(0, #begun)
      bag:Hide(ctx())
      assert.are.equal("Close", begun[1].phase)
      finishTweens()
      assert.is_false(bag.frame:IsShown())
    end)

    -- The vendor and guild bank are not built here (their modules need much more of the addon): what covers them is
    -- that their Hide calls the prototype's by name, so the wrapper is what runs, and that they keep its moveIn. Read
    -- from BetterBags' own files, so a BetterBags that changes it fails here.
    it("reaches the bank, vendor and guild bank: their Hide calls the prototype's, and they keep its moveIn", function()
      for _, file in ipairs({ "next/vendor.lua", "next/guildbank.lua", "next/bank.lua" }) do
        local f = assert(io.open(file))
        local text = f:read("*a")
        f:close()
        assert.is_truthy(text:find("nextPanel.proto.Hide(self, ctx)", 1, true), file)
        assert.is_falsy(text:find("Proto:moveIn(", 1, true), file)
      end
    end)

    it("wraps nothing on a BetterBags whose panels lack what it wraps", function()
      local proto = { moveIn = function() end }
      assert.is_false(hooks:InstallOn(proto, tween))
      assert.is_nil(proto._betterBagsThemesHerald)
      assert.is_false(hooks:InstallOn({ moveIn = function() end, Hide = function() end }, {}))
    end)

    it("installs once however many times it is loaded, and comes off cleanly", function()
      local proto = { moveIn = function() return "in" end, Hide = function() return "out" end }
      local moveIn, hide = proto.moveIn, proto.Hide
      assert.is_true(hooks:InstallOn(proto, tween))
      assert.is_true(hooks:InstallOn(proto, tween))
      assert.are.equal(moveIn, proto._betterBagsThemesHerald.moveIn, "its originals, not its own wrappers")
      hooks:UninstallFrom(proto)
      assert.are.equal(moveIn, proto.moveIn)
      assert.are.equal(hide, proto.Hide)
      assert.is_nil(proto._betterBagsThemesHerald)
      assert.is_nil(herald.OnError, "the engine no longer tells hooks that are off")
      herald.OnError = function(err) hooks:Fail(err) end
    end)

    -- The second review (of the fixes alone).
    it("hides a bag never seen plainly, with no gate over it (N1)", function()
      local bag = nextBag:Create(ctx())
      bag:Show(ctx())
      bag:Hide(ctx())
      assert.are.equal(0, #begun, "no banner begun yet, and no gate")
      for _ = 1, 4 do
        step(0.05)
        assert.is_true(bag.frame:GetAlpha() < 0.01, "still unseen as it goes: " .. bag.frame:GetAlpha())
      end
      finishTweens()
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha(), "at full strength for its next open")
      assert.are.equal(0, lingering())
    end)

    it("hides a bag closed in the banner's first moments, before it shows, plainly too", function()
      local bag = nextBag:Create(ctx())
      bag:Show(ctx())
      step(0.3)
      assert.are.equal(0, bag.frame:GetAlpha())
      bag:Hide(ctx())
      assert.are.equal("Open", begun[#begun].phase, "no gate")
      finishTweens()
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
    end)

    it("keeps a part-shown bag as it was when its theme goes mid-close (N2)", function()
      local bag = nextBag:Create(ctx())
      bag:Show(ctx())
      step(0.6)
      local start = bag.frame:GetAlpha()
      assert.is_true(start > 0.01 and start < 1)
      bag:Hide(ctx())
      step(0.05)
      heralding(true)
      step(0.05)
      assert.is_true(math.abs(bag.frame:GetAlpha() - start) < 1e-6, "as it was: " .. bag.frame:GetAlpha())
      finishTweens()
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
    end)
  end)
  -- The Races - Dwarf theme's engine (ns.Forge, Forge.lua) through the same hooks: every engine of this addon joins
  -- ns.PanelEngines as the TOC loads it, and the hooks drive the first whose theme part is in use.
  describe("a forge's hammer and a vault (Panel.Forge)", function()
    local FORGE = {
      Open = {
        Reveal = { 0.62, 0.92 },
        Blows = { 0.12, 0.37, 0.62 },
        Plate = { Texture = "Glow", Start = { 0.3, 0.1 }, Shapes = { { 0.6, 0.4 }, { 0.85, 0.75 }, { 1, 1 } },
          Spread = 0.08, In = 0.06, Away = { 0.7, 0.95 }, Heat = { "Gold", "White" }, Cool = { 0.5, 1.0 } },
        Hammer = { Texture = "Glow", Length = 260, Width = 64, Head = 44, Raise = 70, Fall = 0.09,
          Away = { 0.66, 0.86 } },
        Strike = { Shake = 4, Decay = 0.12,
          Sparks = { Texture = "Glow", Colors = { "Gold" }, Count = 4, Speed = { 100, 200 }, Life = { 0.3, 0.5 } } },
      },
      Close = {
        Hide = 0.32, Vanish = { 0.05, 0.3 }, Fade = { 0.85, 1.1 },
        Steam = { Texture = "Glow", Count = 6, Burst = { 0.02, 0.25 }, Size = { 60, 120 }, Rise = { 60, 120 },
          Life = { 0.5, 0.9 } },
        Doors = { Shut = { 0.1, 0.32 }, Left = { Texture = "Glow" }, Right = { Texture = "Glow" } },
        Clank = { Shake = 3, Decay = 0.15 },
        Wheel = { Texture = "Glow", Size = 120, Spin = { 0.5, 0.8 }, Turn = 180 },
      },
    }
    local begun, heraldBegun
    local heraldBegin = herald.Begin

    local function forging(spec)
      apply({ Panel = { Forge = spec or copy(FORGE) } })
    end

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(forge.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = forge:Layer().driver
      for _ = 1, 60 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      forge:Init()
      herald:Init()
      hooks.broken = false
      -- Installed afresh: an earlier test's install on another prototype, taken off, took its report off the engines.
      hooks:InstallOn(nextPanel.proto, tween)
      begun, heraldBegun = {}, 0
      local begin = forge.Begin
      override(forge, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase, panel = panel })
        return run
      end)
      override(herald, "Begin", function(self, panel, phase)
        heraldBegun = heraldBegun + 1
        return heraldBegin(self, panel, phase)
      end)
      forging()
    end)

    after_each(function()
      forge:Init()
      herald:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("joins the engines the hooks drive, after the herald, as the TOC loads them", function()
      assert.are.same({ herald, forge, bloom, gizmo, prism, howl, rift, beacon, magma, tide, scrap, brush, hatch,
        chisel, sunfire, wardrum, grave, stampede, hex, jackpot, siphon, avalanche, hunt, soar, caravan, tangle, glaze, genie, expose, gilt, zephyr, tempest }, ns.PanelEngines)
    end)

    it("forges the panel where it rests, unseen under the plate, and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset, "in place, not sliding in")
      assert.are.equal(0, bag.frame:GetAlpha())
      local t, seen = 0, false
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
        if not seen and t >= 0.3 then
          seen = true
          assert.are.equal(0, bag.frame:GetAlpha(), "unseen while it is hammered")
          assert.is_true(begun[1].run.plate:IsShown(), "the plate glowing")
          assert.is_true(begun[1].run.hammer:IsShown(), "the hammer swinging")
        end
      end
      assert.are.equal("Open", begun[1].phase)
      assert.are.equal(0, heraldBegun, "the herald never begun")
      assert.is_true(shownAt)
      assert.is_true(math.abs(t - forge:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering(), "the plate cooling and its last sparks on their own")
      clear()
      assert.are.equal(0, lingering())
    end)

    it("quenches it where it stands, hides it as the vault shuts, the vault clanking on its own after", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      local run = begun[#begun].run
      step(0.2)
      assert.are.equal(base, bag.offset, "where it stands")
      assert.is_true(run.left:IsShown(), "the leaves sliding in")
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading under the steam: " .. alpha)
      step(0.1)
      assert.is_true(bag.frame:IsShown(), "not yet")
      step(0.03)
      assert.is_false(bag.frame:IsShown(), "gone once it is shut")
      assert.are.equal(1, bag.frame:GetAlpha(), "at full strength for its next open")
      assert.are.equal(1, lingering(), "the vault locking on its own")
      clear()
      assert.are.equal(0, lingering())
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)

    it("gives back the last close's vault when the panel opens again under it", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      bag:Hide(ctx())
      finishTweens()
      local closing = begun[#begun].run
      assert.is_true(forge.living[closing] == true)
      bag:Show(ctx())
      assert.is_true(closing.released)
    end)

    it("turns itself off on an error in a lingering forge run, its driver stopped", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      bag:Hide(ctx())
      finishTweens()
      local run = begun[#begun].run
      local errors = {}
      override(_G, "geterrorhandler", function() return function(err) table.insert(errors, tostring(err)) end end)
      run.Draw = function() error("boom") end
      forge:Layer().driver:GetScript("OnUpdate")(forge:Layer().driver, 0.01)
      assert.is_true(hooks.broken)
      assert.are.equal(1, #errors)
      assert.is_nil(forge:Layer().driver:GetScript("OnUpdate"))
    end)

    it("gives back what the forge has lingering when the hooks turn themselves off", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      bag:Hide(ctx())
      finishTweens()
      assert.are.equal(1, lingering())
      override(_G, "geterrorhandler", function() return function() end end)
      hooks:Fail("boom")
      assert.are.equal(0, lingering())
    end)

    it("lets the herald take a theme that has both, the first engine the TOC loads", function()
      apply({ Panel = { Forge = copy(FORGE), Herald = { Open = { Reveal = { 0.2, 0.4 } }, Close = { Hide = 0.2 } } } })
      local bag = nextBag:Create(ctx())
      bag:Show(ctx())
      step(0.05)
      assert.is_true(heraldBegun > 0)
      assert.are.equal(0, #begun, "the forge never begun")
    end)

    it("puts its OnError on every engine, and takes it off them all", function()
      assert.is_function(forge.OnError)
      assert.are.equal(herald.OnError, forge.OnError)
      assert.are.equal(herald.OnError, bloom.OnError)
      assert.are.equal(herald.OnError, gizmo.OnError)
      assert.are.equal(herald.OnError, prism.OnError)
      assert.are.equal(herald.OnError, howl.OnError)
      assert.are.equal(herald.OnError, rift.OnError)
      assert.are.equal(herald.OnError, beacon.OnError)
      assert.are.equal(herald.OnError, magma.OnError)
      assert.are.equal(herald.OnError, tide.OnError)
      assert.are.equal(herald.OnError, scrap.OnError)
      assert.are.equal(herald.OnError, brush.OnError)
      assert.are.equal(herald.OnError, hatch.OnError)
      assert.are.equal(herald.OnError, chisel.OnError)
      assert.are.equal(herald.OnError, sunfire.OnError)
      assert.are.equal(herald.OnError, wardrum.OnError)
      assert.are.equal(herald.OnError, grave.OnError)
      assert.are.equal(herald.OnError, stampede.OnError)
      assert.are.equal(herald.OnError, hex.OnError)
      assert.are.equal(herald.OnError, jackpot.OnError)
      assert.are.equal(herald.OnError, siphon.OnError)
      assert.are.equal(herald.OnError, avalanche.OnError)
      assert.are.equal(herald.OnError, hunt.OnError)
      assert.are.equal(herald.OnError, soar.OnError)
      assert.are.equal(herald.OnError, caravan.OnError)
      assert.are.equal(herald.OnError, tangle.OnError)
      assert.are.equal(herald.OnError, glaze.OnError)
      assert.are.equal(herald.OnError, genie.OnError)
      assert.are.equal(herald.OnError, expose.OnError)
      assert.are.equal(herald.OnError, gilt.OnError)
      assert.are.equal(herald.OnError, zephyr.OnError)
      assert.are.equal(herald.OnError, tempest.OnError)
      hooks:UninstallFrom(nextPanel.proto)
      assert.is_nil(forge.OnError)
      assert.is_nil(herald.OnError)
      assert.is_nil(bloom.OnError)
      assert.is_nil(gizmo.OnError)
      assert.is_nil(prism.OnError)
      assert.is_nil(howl.OnError)
      assert.is_nil(rift.OnError)
      assert.is_nil(beacon.OnError)
      assert.is_nil(magma.OnError)
      assert.is_nil(tide.OnError)
      assert.is_nil(scrap.OnError)
      assert.is_nil(brush.OnError)
      assert.is_nil(hatch.OnError)
      assert.is_nil(chisel.OnError)
      assert.is_nil(sunfire.OnError)
      assert.is_nil(wardrum.OnError)
      assert.is_nil(grave.OnError)
      assert.is_nil(stampede.OnError)
      assert.is_nil(hex.OnError)
      assert.is_nil(jackpot.OnError)
      assert.is_nil(siphon.OnError)
      assert.is_nil(avalanche.OnError)
      assert.is_nil(hunt.OnError)
      assert.is_nil(soar.OnError)
      assert.is_nil(caravan.OnError)
      assert.is_nil(tangle.OnError)
      assert.is_nil(glaze.OnError)
      assert.is_nil(genie.OnError)
      assert.is_nil(expose.OnError)
      assert.is_nil(gilt.OnError)
      assert.is_nil(zephyr.OnError)
      assert.is_nil(tempest.OnError)
      hooks:InstallOn(nextPanel.proto, tween)
      assert.is_function(forge.OnError)
      assert.is_function(bloom.OnError)
    end)
  end)
  -- The Races - Night Elf theme's engine (ns.Bloom, Bloom.lua) through the same hooks.
  describe("a moonlit bloom and a dissolve into fireflies (Panel.Bloom)", function()
    local BLOOM = {
      Open = {
        Reveal = { 0.45, 0.85 },
        Core = { Texture = "Glow", Color = "White", From = 40, To = 300, Time = { 0, 0.6 } },
        Petals = { Texture = "Glow", Count = 6, Rings = 2, Reach = 1.1, Aspect = 0.5, Unfold = { 0.05, 0.5 },
          Stagger = 0.1, Turn = 40, Away = { 0.5, 0.9 } },
        Wisps = { Texture = "Glow", Colors = { "Gold" }, Count = 4, Born = { 0.15, 0.5 }, Life = { 0.6, 1.0 },
          Speed = { 60, 120 }, Size = { 14, 24 }, Curl = 90 },
      },
      Close = {
        Hide = 0.4, Vanish = { 0, 0.38 },
        Fireflies = { Texture = "Glow", Colors = { "Gold" }, Count = 6, Born = { 0, 0.35 }, Life = { 0.8, 1.2 },
          Size = { 8, 14 }, Speed = { 20, 50 }, Wander = 12, Blink = 3 },
        Moon = { Texture = "Glow", Size = 90, Down = 120, Light = { 0, 0.3, 1.3, 1.7 } },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(bloom.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = bloom:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      bloom:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = bloom.Begin
      override(bloom, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Bloom = copy(BLOOM) } })
    end)

    after_each(function()
      bloom:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("blooms the panel where it rests, unseen at first, and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(shownAt)
      assert.is_true(math.abs(t - bloom:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering(), "the petals fading and the wisps on their own")
      clear()
      assert.are.equal(0, lingering())
    end)

    it("dissolves it where it stands, hides it at Hide, the fireflies and moon lingering", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.2)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.25)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)
  -- The Races - Gnome theme's engine (ns.Gizmo, Gizmo.lua) through the same hooks.
  describe("a gizmo assembling and fizzling out (Panel.Gizmo)", function()
    local GIZMO = {
      Open = {
        Reveal = { 0.5, 0.85 },
        Plates = { Texture = "Glow", Count = 4, Slide = 0.2, Stagger = 0.08, Overshoot = 1.7, Away = { 0.6, 0.9 } },
        Pistons = { Texture = "Glow", Thickness = 16, Reach = 40 },
        Gears = { Texture = "Glow", Count = 4, Size = { 30, 60 }, Born = { 0, 0.3 }, Pop = 0.2, Spin = 180,
          Away = { 0.65, 0.95 } },
      },
      Close = {
        Hide = 0.2, Vanish = { 0.04, 0.18 }, Fade = { 1.0, 1.3 },
        Plates = { Texture = "Glow", Count = 4, In = { 0, 0.15 }, Fold = { 0.2, 0.6 }, Bar = 40, Squeeze = 0.7 },
        Fizzle = { At = 0.65, Shake = 4, Decay = 0.25,
          Smoke = { Texture = "Glow", Count = 4, Size = { 40, 80 }, Rise = { 30, 60 }, Life = { 0.6, 0.9 } } },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(gizmo.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = gizmo:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      gizmo:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = gizmo.Begin
      override(gizmo, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Gizmo = copy(GIZMO) } })
    end)

    after_each(function()
      gizmo:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("assembles the panel where it rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - gizmo:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("covers it where it stands, hides it at Hide, the contraption folding and fizzling on its own", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.1)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)
  -- The Races - Draenei theme's engine (ns.Prism, Prism.lua) through the same hooks.
  describe("crystal growing and shattering into the light (Panel.Prism)", function()
    local PRISM = {
      Open = {
        Reveal = { 0.5, 0.85 },
        Facets = { Texture = "Glow", Colors = { "Gold" }, Cells = 120, Wave = { 0, 0.4 }, Flash = 0.25, Hold = 0.4,
          Away = { 0.55, 0.9 } },
        Crystals = { Texture = "Glow", Count = 4, Length = { 60, 120 }, Width = { 16, 28 }, Born = { 0, 0.3 },
          Grow = 0.25, Away = { 0.6, 0.92 } },
        Chime = { Texture = "Glow", At = 0.5, From = 40, To = 300, Time = 0.4 },
      },
      Close = {
        Hide = 0.25, Vanish = { 0.05, 0.22 },
        Shards = { Texture = "Glow", Cells = 120, In = { 0, 0.2 }, Crack = { 0.25, 0.45 }, Drift = 20,
          Pull = { 0.45, 1.3 }, Stagger = 0.4, Spin = 180 },
        Naaru = { Texture = "Glow", Size = 140, Down = 120, Light = { 0.2, 0.5, 1.25, 1.6 } },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(prism.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = prism:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      prism:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = prism.Begin
      override(prism, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Prism = copy(PRISM) } })
    end)

    after_each(function()
      prism:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("grows the panel where it rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - prism:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("shatters it where it stands, hides it at Hide, the shards pulled into the light on their own", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.12)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.15)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)
  -- The Races - Worgen theme's engine (ns.Howl, Howl.lua) through the same hooks.
  describe("out of the fog and torn to shreds (Panel.Howl)", function()
    local HOWL = {
      Open = {
        Reveal = { 0.45, 0.85 },
        Fog = { Texture = "Glow", Colors = { "Gold" }, Count = 8, Size = { 100, 160 }, Roll = { 0, 0.3 },
          Part = { 0.4, 0.9 }, Reach = 100, Spread = 200, Stagger = 0.15 },
        Moon = { Texture = "Glow", Size = 160, Down = 60, Lift = 30, Light = { 0, 0.25, 0.75, 1.0 } },
      },
      Close = {
        Hide = 0.35, Vanish = { 0.24, 0.34 },
        Claws = { Texture = "Glow", Count = 3, Gap = 40, Width = 16, Linger = { 0.38, 0.6 } },
        Rakes = { { At = 0.08, Time = 0.1, Angle = -60 } },
        Shreds = { Texture = "Glow", Length = 160, In = { 0.22, 0.32 }, Fall = { 0.36, 1.4 }, Push = 60,
          Gravity = 900, Spin = 90, Stagger = 0.25 },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(howl.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = howl:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      howl:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = howl.Begin
      override(howl, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Howl = copy(HOWL) } })
    end)

    after_each(function()
      howl:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("brings the panel out of the fog where it rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - howl:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("tears it where it stands, hides it at Hide, the shreds falling on their own", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.28)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.1)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)
  -- The Races - Void Elf theme's engine (ns.Rift, Rift.lua) through the same hooks.
  describe("torn out of a rift and swallowed by a black hole (Panel.Rift)", function()
    local RIFT = {
      Open = {
        Reveal = { 0.5, 0.85 },
        Rift = { Texture = "Glow", Width = 60, Height = 0.8, Tear = { 0, 0.2 }, Light = { 0, 0.1, 0.6, 0.9 } },
        Strips = { Texture = "Glow", Count = 6, Unfurl = { 0.2, 0.6 }, Stagger = 0.15, Away = { 0.55, 0.8 } },
        Tendrils = { Texture = "Glow", Count = 3, Length = { 80, 140 }, Width = 16, Segments = 4, Born = { 0.05, 0.25 },
          Grow = 0.3, Away = { 0.55, 0.88 } },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.12, 0.28 },
        Pieces = { Texture = "Glow", Cells = 140, In = { 0.05, 0.12 }, Pull = { 0.15, 1.2 }, Stagger = 0.4, Swirl = 540,
          Stretch = 2 },
        Hole = { Texture = "Glow", Size = 100, Light = { 0, 0.2, 1.0, 1.25 } },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(rift.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = rift:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      rift:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = rift.Begin
      override(rift, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Rift = copy(RIFT) } })
    end)

    after_each(function()
      rift:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("tears the panel out of the rift where it rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - rift:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("swallows it where it stands, hides it at Hide, the pieces falling in on their own", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.2)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)
  -- The Races - Lightforged Draenei theme's engine (ns.Beacon, Beacon.lua) through the same hooks.
  describe("forged under a beam of light and taken up a pillar of light (Panel.Beacon)", function()
    local BEACON = {
      Open = {
        Reveal = { 0.5, 0.85 },
        Beam = { Texture = "Glow", Width = 100, Above = 200, Drop = { 0, 0.2 }, Light = { 0, 0.05, 0.6, 0.9 } },
        Plates = { Texture = "Glow", Count = 5, Forge = { 0.2, 0.6 }, Stagger = 0.1, Drop = 20, Away = { 0.6, 0.9 } },
        Motes = { Texture = "Glow", Count = 3, Size = { 10, 20 }, Born = { 0.1, 0.5 }, Life = 0.4, Rise = 100 },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.12, 0.28 },
        Slices = { Texture = "Glow", Count = 6, In = { 0.05, 0.12 }, Rise = { 0.15, 1.0 }, Stagger = 0.3, Lift = 200 },
        Pillar = { Texture = "Glow", Width = 120, Above = 200, Light = { 0.02, 0.2, 1.0, 1.25 }, Narrow = { 1.0, 1.2 } },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(beacon.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = beacon:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      beacon:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = beacon.Begin
      override(beacon, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Beacon = copy(BEACON) } })
    end)

    after_each(function()
      beacon:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("forges the panel where it rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - beacon:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("takes it up where it stands, hides it at Hide, the slices rising on their own", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.2)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)

  -- The Races - Dark Iron Dwarf theme's engine (ns.Magma, Magma.lua) through the same hooks.
  describe("cooled out of lava and melted into magma (Panel.Magma)", function()
    local MAGMA = {
      Open = {
        Reveal = { 0.5, 0.8 }, Away = { 0.8, 0.95 },
        Lava = { Texture = "Glow", Ramp = { "Gold" }, Tile = 200, Flow = 40, Pour = { 0, 0.3 } },
        Crust = { Texture = "Glow", Tile = 200, Across = 3, Down = 4, Cool = { 0.3, 0.8 }, Each = 0.2 },
        Steam = { Texture = "Glow", Count = 3, Size = { 10, 20 }, Born = { 0.3, 0.6 }, Life = 0.3, Rise = 60 },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.12, 0.28 },
        Columns = { Texture = "Glow", Count = 6, In = { 0.04, 0.12 }, Melt = { 0.15, 0.9 }, Stagger = 0.3 },
        Pool = { Texture = "Glow", Height = 40, Fill = { 0.2, 0.8 }, Drain = { 0.9, 1.3 } },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(magma.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = magma:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      magma:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = magma.Begin
      override(magma, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Magma = copy(MAGMA) } })
    end)

    after_each(function()
      magma:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("cools the panel where it rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - magma:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("melts it where it stands, hides it at Hide, the magma draining on its own", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.2)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)

  -- The Races - Kul Tiran theme's engine (ns.Tide, Tide.lua) through the same hooks.
  describe("a sail shaken out and a wave dragging it under (Panel.Tide)", function()
    local TIDE = {
      Open = {
        Reveal = { 0.6, 0.85 }, Away = { 0.85, 0.95 },
        Sail = { Texture = "Glow", Across = 3, Down = 4, Unfurl = { 0.05, 0.35 }, Each = 0.1 },
        Billow = { Time = { 0.35, 0.42, 0.5, 0.6 }, Lift = 20, Ripple = 6, Waves = 1 },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.12, 0.28 },
        Drag = { Texture = "Glow", Count = 6, In = { 0.04, 0.12 }, Sink = { 0.35, 1.0 }, Stagger = 0.3 },
        Wave = { Texture = "Glow", Height = 60, Sweep = { 0.05, 0.35 } },
        Sea = { Texture = "Glow", Count = 6, Flow = 30, Recede = { 0.8, 1.3 }, Amp = 8, Length = 200 },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(tide.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = tide:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      tide:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = tide.Begin
      override(tide, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Tide = copy(TIDE) } })
    end)

    after_each(function()
      tide:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("shakes the sail out where the panel rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - tide:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("drags it under where it stands, hides it at Hide, the sea draining on its own", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.2)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)

  -- The Races - Mechagnome theme's engine (ns.Scrap, Scrap.lua) through the same hooks.
  describe("booted under a scan and fed into a scrap compactor (Panel.Scrap)", function()
    local SCRAP = {
      Open = {
        Reveal = { 0.6, 0.85 }, Away = { 0.85, 0.95 },
        Scan = { Texture = "Glow", Height = 30, Sweep = { 0.05, 0.3 } },
        Holo = { Texture = "Glow", Tile = 100 },
        Hud = { Texture = "Glow", Size = 20, Time = { 0.05, 0.3 } },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.12, 0.28 }, Away = { 1.3, 1.5 },
        Plates = { Texture = "Glow", Across = 2, Down = 2, In = { 0.04, 0.12 } },
        Arms = { Texture = "Glow", Claw = "Glow", Rail = "Glow", RailWidth = 16, Width = 8, ClawSize = 20, Count = 2,
          In = { 0.1, 0.3 }, Take = { 0.3, 0.9 }, Each = 0.2, Reach = 0.4, Grab = 0.2, Carry = 0.3, Fall = 0.2 },
        Compactor = { Texture = "Glow", Height = 40, Jaw = "Glow", JawWidth = 12, Crush = { 1.1, 1.3 }, Strokes = 2,
          Cube = "Glow", CubeSize = 30, Eject = { 1.3, 1.5 } },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(scrap.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = scrap:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      scrap:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = scrap.Begin
      override(scrap, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Scrap = copy(SCRAP) } })
    end)

    after_each(function()
      scrap:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("finds nothing wrong with the test scrap", function()
      assert.are.same({}, scrap:Check(SCRAP))
    end)

    it("boots the panel where it rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - scrap:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("takes it apart where it stands, hides it at Hide, the machinery going on alone", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.2)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)

  -- The Races - Pandaren theme's engine (ns.Brush, Brush.lua) through the same hooks.
  describe("unrolled and brushed, scattered into petals (Panel.Brush)", function()
    local BRUSH = {
      Open = {
        Reveal = { 0.6, 0.85 }, Away = { 0.85, 0.95 },
        Paper = { Texture = "Glow", Unroll = { 0.02, 0.2 } },
        Rollers = { Texture = "Glow", Width = 16 },
        Ink = { Texture = "Glow", Rows = 3, Paint = { 0.2, 0.55 }, Each = 0.15 },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.12, 0.28 },
        Cells = { Texture = "Glow", Across = 2, Down = 3, In = { 0.04, 0.12 }, Sweep = { 0.3, 0.6 }, Crumble = 0.3 },
        Petals = { Texture = "Glow", Each = 2, Size = { 8, 12 }, Life = 0.6, Drift = 200, Reach = 60 },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(brush.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = brush:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      brush:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = brush.Begin
      override(brush, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Brush = copy(BRUSH) } })
    end)

    after_each(function()
      brush:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("finds nothing wrong with the test brush", function()
      assert.are.same({}, brush:Check(BRUSH))
    end)

    it("unrolls the panel where it rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - brush:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("scatters it where it stands, hides it at Hide, the petals going on alone", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.2)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)
  -- The Races - Dracthyr theme's engine (ns.Hatch, Hatch.lua) through the same hooks.
  describe("hatched from an egg, charred into scales (Panel.Hatch)", function()
    local HATCH = {
      Open = {
        Reveal = { 0.62, 0.84 }, Away = { 0.84, 0.94 },
        Egg = { Texture = "Glow", Size = 120, Appear = { 0, 0.1 }, Rock = { 6, 2 }, Burst = 0.44 },
        Cracks = { Texture = "Glow", Frames = 2, Time = { 0.12, 0.4 } },
        Shell = { Across = 2, Down = 2, Speed = { 100, 200 }, Life = 0.4 },
        Emerge = { Texture = "Glow", Grow = { 0.44, 0.6 } },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.12, 0.28 },
        Cells = { Texture = "Glow", Across = 2, Down = 3, In = { 0.04, 0.12 }, Sweep = { 0.3, 0.6 }, Burn = 0.3 },
        Flame = { Texture = "Glow", Width = 40 },
        Scales = { Texture = "Glow", Each = 2, Size = { 8, 12 }, Life = 0.6, Drift = 200, Lift = 40, Reach = 60 },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(hatch.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = hatch:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      hatch:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = hatch.Begin
      override(hatch, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Hatch = copy(HATCH) } })
    end)

    after_each(function()
      hatch:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("finds nothing wrong with the test hatch", function()
      assert.are.same({}, hatch:Check(HATCH))
    end)

    it("hatches the panel where it rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - hatch:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("chars it where it stands, hides it at Hide, the scales going on alone", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.2)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)
  -- The Races - Earthen theme's engine (ns.Chisel, Chisel.lua) through the same hooks.
  describe("carved out of stone, crumbled into a rockslide (Panel.Chisel)", function()
    local CHISEL = {
      Open = {
        Reveal = { 0.62, 0.84 }, Away = { 0.84, 0.94 },
        Block = { Texture = "Glow", Across = 2, Down = 2, Appear = { 0, 0.08 }, Carve = { 0.3, 0.6 }, Life = 0.4,
          Gravity = 600, Push = 100 },
        Face = { Texture = "Glow" },
        Runes = { Texture = "Glow", Frames = 1, Count = 4, Size = 20, Light = { 0.08, 0.3 } },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.12, 0.28 },
        Cells = { Texture = "Glow", Across = 2, Down = 3, In = { 0.04, 0.12 }, Shake = { 0.28, 0.4 }, Tremble = 2,
          Fall = { 0.4, 0.6 }, Life = 0.5, Gravity = 600, Slide = 150, Reach = 60 },
        Gems = { Texture = "Glow", Each = 1, Size = { 8, 12 }, Life = 0.6, Burst = { 80, 160 }, Gravity = 500,
          Reach = 60 },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(chisel.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = chisel:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      chisel:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = chisel.Begin
      override(chisel, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Chisel = copy(CHISEL) } })
    end)

    after_each(function()
      chisel:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("finds nothing wrong with the test chisel", function()
      assert.are.same({}, chisel:Check(CHISEL))
    end)

    it("chiseles the panel where it rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - chisel:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("crumbles it where it stands, hides it at Hide, the rockslide going on alone", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.2)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)
  -- The Races - Blood Elf theme's engine (ns.Sunfire, Sunfire.lua) through the same hooks.
  describe("gilded in as a phoenix loops round it, burned into a radiance (Panel.Sunfire)", function()
    local SUNFIRE = {
      Open = {
        Reveal = { 0.62, 0.84 }, Away = { 0.84, 0.94 },
        Trace = { Texture = "Glow", Width = 6, Time = { 0.02, 0.3 } },
        Phoenix = { Texture = "Glow", Frames = 1, Size = 60, Time = { 0.2, 0.6 }, Reach = 40 },
        Burst = { Texture = "Glow", Size = 80, Time = { 0, 0.3 } },
        Gild = { Texture = "Glow", Leaf = "Glow", Across = 2, Down = 2, Sweep = { 0.1, 0.3 }, Each = 0.2 },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.12, 0.28 },
        Burn = { Texture = "Glow", In = { 0.04, 0.12 }, Time = { 0.28, 0.6 }, Columns = 4, Ragged = 10 },
        Embers = { Texture = "Glow", Count = 6, Size = { 4, 6 }, Life = 0.5 },
        Radiance = { Texture = "Glow", Size = 100, Time = { 0.28, 1.1 } },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(sunfire.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = sunfire:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      sunfire:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = sunfire.Begin
      override(sunfire, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Sunfire = copy(SUNFIRE) } })
    end)

    after_each(function()
      sunfire:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("finds nothing wrong with the test sunfire", function()
      assert.are.same({}, sunfire:Check(SUNFIRE))
    end)

    it("sweeps the panel into place where it rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - sunfire:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("burns it where it stands, hides it at Hide, the embers going on alone", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.2)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)
  -- The Races - Orc theme's engine (ns.Wardrum, Wardrum.lua) through the same hooks.
  describe("beaten into place by war drums, cleaved in two by an axe (Panel.Wardrum)", function()
    local WARDRUM = {
      Open = {
        Reveal = { 0.5, 0.7 }, Away = { 0.7, 0.8 }, Margin = 20,
        Beats = { 0.05, 0.2 }, Strengths = { 0.6, 1 }, Snap = 0.05,
        Body = { Texture = "Glow" },
        Spikes = { Texture = "Glow", Spacing = 40, Length = 10, Width = 6, Beat = 2 },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.1, 0.28 }, Margin = 200,
        Split = { Texture = "Glow", In = { 0.02, 0.08 }, Rows = 4, Fall = { 0.45, 0.7 } },
        Axe = { Texture = "Glow", Size = 100, Swing = { 0.05, 0.3 }, Cut = 0.15 },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(wardrum.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = wardrum:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      wardrum:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = wardrum.Begin
      override(wardrum, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Wardrum = copy(WARDRUM) } })
    end)

    after_each(function()
      wardrum:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("finds nothing wrong with the test war drum", function()
      assert.are.same({}, wardrum:Check(WARDRUM))
    end)

    it("beats the panel into place where it rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - wardrum:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("cleaves it where it stands, hides it at Hide, the halves going on alone", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.2)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)

  -- The Races - Undead theme's engine (ns.Grave, Grave.lua) through the same hooks.
  describe("risen out of a grave, rotted into bones that sink (Panel.Grave)", function()
    local GRAVE = {
      Open = {
        Reveal = { 0.5, 0.7 }, Away = { 0.7, 0.8 }, Margin = 20,
        Ground = { Texture = "Glow", Height = 10, In = { 0, 0.05 } },
        Rise = { Time = { 0.05, 0.45 }, Lurch = 1, Tilt = 2, Wobble = 4 },
        Body = { Texture = "Glow" },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.1, 0.28 }, Margin = 20,
        Rot = { Texture = "Glow", In = { 0.02, 0.08 }, Cols = 2, Rows = 3, Spread = { 0.05, 0.3 } },
        Bones = { Texture = "Glow", Frames = 1, Count = 3, Size = { 10, 20 } },
        Sink = { Time = { 0.45, 0.7 } },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(grave.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = grave:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      grave:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = grave.Begin
      override(grave, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Grave = copy(GRAVE) } })
    end)

    after_each(function()
      grave:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("finds nothing wrong with the test grave", function()
      assert.are.same({}, grave:Check(GRAVE))
    end)

    it("raises the panel where it rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - grave:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("rots it where it stands, hides it at Hide, the bones going on alone", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.2)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)

  -- The Races - Tauren theme's engine (ns.Stampede, Stampede.lua) through the same hooks.
  describe("a totem rising and hide stretched from it, trampled by spirit kodos (Panel.Stampede)", function()
    local STAMPEDE = {
      Open = {
        Reveal = { 0.5, 0.7 }, Away = { 0.7, 0.8 }, Margin = 20,
        Totem = { Texture = "Glow", Cap = "Glow", Width = 10, CapWidth = 20, CapHeight = 10, Time = { 0, 0.2 } },
        Pelt = { Texture = "Glow", Cell = 40, Time = { 0.15, 0.45 }, Stretch = 0.02, Bow = 6 },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.1, 0.28 }, Margin = 20,
        Slab = { Texture = "Glow", In = { 0, 0.08 }, Cell = 60 },
        Kodos = { Texture = "Glow", Frames = 1, Size = { 20, 30 }, Speed = { 800, 900 }, Time = { 0.3, 0.5 } },
        Trample = { Life = 0.3 },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(stampede.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = stampede:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      stampede:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = stampede.Begin
      override(stampede, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Stampede = copy(STAMPEDE) } })
    end)

    after_each(function()
      stampede:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("finds nothing wrong with the test stampede", function()
      assert.are.same({}, stampede:Check(STAMPEDE))
    end)

    it("stretches the panel out where it rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - stampede:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("tramples it where it stands, hides it at Hide, the herd going on alone", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.2)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)

  -- The Races - Troll theme's engine (ns.Hex, Hex.lua) through the same hooks.
  describe("spat out by a cackling mask, hexed into a frog that hops away (Panel.Hex)", function()
    local HEX = {
      Open = {
        Reveal = { 0.5, 0.7 }, Away = { 0.7, 0.85 }, Margin = 20,
        Mask = { Texture = "Glow", Jaw = "Glow", Eyes = "Glow", Size = 40, In = { 0, 0.1 }, Out = { 0.3, 0.5 } },
        Cackle = { Time = { 0.1, 0.3 }, Chomps = 1, Open = 0.2 },
        Spit = { Texture = "Glow", Time = { 0.3, 0.45 } },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.12, 0.28 }, Margin = 20,
        Body = { Texture = "Glow", In = { 0, 0.12 } },
        Morph = { Time = { 0.3, 0.6 } },
        Frog = { Texture = "Glow", Frames = 1, Size = 20, Hops = 1, Time = { 0.45, 0.9 } },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(hex.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = hex:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      hex:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = hex.Begin
      override(hex, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Hex = copy(HEX) } })
    end)

    after_each(function()
      hex:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("finds nothing wrong with the test hex", function()
      assert.are.same({}, hex:Check(HEX))
    end)

    it("spits the panel out where it rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - hex:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("hexes it where it stands, hides it at Hide, the frog going on alone", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.2)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)

  -- The Races - Goblin theme's engine (ns.Jackpot, Jackpot.lua) through the same hooks.
  describe("paid out of a slot machine's jackpot, blown up by a rocket in a rain of gold (Panel.Jackpot)", function()
    local JACKPOT = {
      Open = {
        Reveal = { 0.8, 0.95 },
        Away = { 0.95, 1.08 },
        Margin = 40,
        Cabinet = { Texture = "Glow", Bulbs = "Glow", BulbsB = "Glow", Color = "White",
          BulbColor = "White", Size = 200, MaxShare = 0.6, Window = { 0.14, 0.34, 0.72, 0.58 },
          Tray = { 0.26, 0.80, 0.62, 0.88 }, In = { 0, 0.14 }, Out = { 0.62, 0.8 } },
        Lever = { Texture = "Glow", Color = "White", Pivot = { 0.92, 0.52 }, Hub = { 0.5, 0.9 }, Tall = 0.55,
          Time = { 0.03, 0.24 }, Swing = 60 },
        Reels = { Texture = "Glow", Blur = "Glow", Color = "White", Gap = 0.02, Symbols = 8,
          Jackpot = 1, Time = { 0, 0.44 }, Stops = { 0.24, 0.34, 0.44 }, Speed = 24, Bounce = 0.3 },
        Jackpot = { Time = { 0.44, 0.62 }, Flash = "Glow", Color = "White", Alpha = 0.9, Shake = 5, Hop = 0.06,
          Glint = "Glow", GlintColor = "White", Glints = 2, GlintSize = { 14, 26 } },
        Coins = { Texture = "Glow", Frames = 4, Color = "White", Count = 2, Size = { 16, 26 },
          Life = { 1.0, 1.4 }, Speed = { 700, 1100 }, Gravity = 2600, Spin = 12 },
        Payout = { Texture = "Glow", Color = "White", Tile = 256, Time = { 0.47, 0.8 }, Overshoot = 0.04 },
      },
      Close = {
        Hide = 0.3,
        Vanish = { 0.12, 0.3 },
        Margin = 40,
        Body = { Texture = "Glow", Color = "White", Tile = 256, In = { 0, 0.12 }, Cell = 56, Jitter = 0.3 },
        Rocket = { Texture = "Glow", Flame = "Glow", Color = "White", FlameColor = "White", Size = 110,
          MaxShare = 0.5, Nose = 0.04, Tail = 0.84, Time = { 0.04, 0.36 }, Wobble = 10 },
        Blast = { Flash = "Glow", Ring = "Glow", Color = "White", RingColor = "White", Time = { 0.36, 0.6 },
          Size = 1.0, Shake = 6 },
        Debris = { Fly = { 200, 420 }, Spin = 540, Gravity = 1500, Life = { 0.35, 0.55 } },
        Rain = { Texture = "Glow", Frames = 4, Color = "White", Glint = "Glow", GlintColor = "White",
          Count = 2, Size = { 16, 26 }, Time = { 0.5, 1.2 }, Gravity = 2400, Bounce = 0.15, Settle = 0.3 },
        Smoke = { Texture = "Glow", Colors = { "White" }, Alpha = 0.7, Count = 2, Size = { 50, 110 },
          Life = 0.7, Rise = 60, Drift = 70, Growth = 1.8 },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(jackpot.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = jackpot:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      jackpot:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = jackpot.Begin
      override(jackpot, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Jackpot = copy(JACKPOT) } })
    end)

    after_each(function()
      jackpot:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("finds nothing wrong with the test jackpot", function()
      assert.are.same({}, jackpot:Check(JACKPOT))
    end)

    it("pays the panel out where it rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - jackpot:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("blows it up where it stands, hides it at Hide, the coins raining on alone", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.2)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)

  -- The Races - Nightborne theme's engine (ns.Siphon, Siphon.lua) through the same hooks.
  describe("traced into being by ley lines, siphoned into a goblet of arcwine (Panel.Siphon)", function()
    local SIPHON = {
      Open = {
        Reveal = { 0.76, 0.95 },
        Away = { 0.95, 1.1 },
        Margin = 40,
        Spark = { Texture = "Glow", Color = "White", Size = 48, Time = { 0, 0.1 } },
        Lines = { Texture = "Glow", Head = "Glow", Color = "White", Width = 24, Trail = 1,
          Time = { 0.03, 0.42 }, Glow = 0.9, HeadSize = 40 },
        Flare = { Texture = "Glow", Sigil = "Glow", Color = "White", SigilColor = "White",
          Size = 120, Time = { 0.42, 0.62 } },
        Veins = { Texture = "Glow", Color = "White", Count = 2, Width = 8, Time = { 0.42, 0.64 } },
        Fill = { Texture = "Glow", Color = "White", Tile = 256, Cell = 64, Time = { 0.3, 0.74 },
          Tint = "White" },
        Motes = { Texture = "Glow", Colors = { "White" }, Count = 2, Size = { 8, 18 },
          Life = { 0.4, 0.8 }, Drift = 60 },
      },
      Close = {
        Hide = 0.3,
        Vanish = { 0.12, 0.3 },
        Margin = 40,
        Body = { Texture = "Glow", Color = "White", Tile = 256, In = { 0, 0.12 }, Cell = 56, Jitter = 0.25 },
        Goblet = { Texture = "Glow", Glow = "Glow", Color = "White", GlowColor = "White",
          Size = 120, MaxShare = 0.5, Mouth = { 0.16, 0.08, 0.84 }, Bowl = { 0.10, 0.46 }, Foot = 0.96, In = { 0, 0.2 },
          Out = { 1.45, 1.65 } },
        Siphon = { Time = { 0.3, 1.2 }, Turns = 2, Stretch = 1.8, Tint = "White", Wisp = "Glow" },
        Stream = { Texture = "Glow", Color = "White", Width = 10, Time = { 0.32, 1.25 } },
        Wine = { Texture = "Glow", Meniscus = "Glow", Color = "White", MeniscusColor = "White" },
        Glow = { Time = { 1.2, 1.45 }, Shimmer = 0.3, Gleam = "Glow", GleamColor = "White" },
        Motes = { Texture = "Glow", Colors = { "White" }, Count = 2, Size = { 5, 12 },
          Life = { 0.4, 0.8 }, Rise = 70 },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(siphon.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = siphon:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      siphon:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = siphon.Begin
      override(siphon, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Siphon = copy(SIPHON) } })
    end)

    after_each(function()
      siphon:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("finds nothing wrong with the test siphon", function()
      assert.are.same({}, siphon:Check(SIPHON))
    end)

    it("traces the panel in where it rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - siphon:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("siphons it where it stands, hides it at Hide, the goblet glowing on alone", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.2)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)

  -- The Races - Highmountain theme's engine (ns.Avalanche, Avalanche.lua) through the same hooks.
  describe("grown into its frame by a moose antler, buried by an avalanche (Panel.Avalanche)", function()
    local AVALANCHE = {
      Open = {
        Reveal = { 0.76, 0.95 },
        Away = { 0.95, 1.12 },
        Margin = 60,
        Burr = { Texture = "Glow", Color = "White", Size = 56, Time = { 0, 0.16 } },
        Beam = { Texture = "Glow", Tip = "Glow", Color = "White", Width = { 40, 24 },
          Time = { 0.04, 0.52 }, Band = { 0.2, 0.8 }, TipEnd = 0.9 },
        Tines = { Texture = "Glow", Color = "White", Count = 2, Length = { 32, 80 }, Width = 20, Time = 0.16,
          Lean = 0.55 },
        Palm = { Texture = "Glow", Color = "White", Size = 150, Time = { 0.52, 0.7 } },
        Runes = { Texture = "Glow", Color = "White", Time = { 0.54, 0.8 } },
        Fill = { Texture = "Glow", Color = "White", Tile = 256, Cell = 64, Time = { 0.3, 0.74 },
          Tint = "White" },
        Dust = { Texture = "Glow", Colors = { "White" }, Count = 2, Size = { 6, 14 },
          Life = { 0.4, 0.8 }, Drift = 40 },
      },
      Close = {
        Hide = 0.3,
        Vanish = { 0.12, 0.3 },
        Margin = 48,
        Rumble = { Time = { 0, 0.3 }, Tremble = 3, Sift = 12, Texture = "Glow", Color = "White",
          Size = { 4, 9 } },
        Body = { Texture = "Glow", Color = "White", Tile = 256, In = { 0, 0.12 }, Cell = 64, Jitter = 0.2 },
        Front = { Textures = { "Glow" }, Colors = { "White" }, Count = 2,
          Size = { 90, 170 }, Time = { 0.3, 0.85 }, Billow = 6 },
        Rocks = { Textures = { "Glow" }, Color = "White", Count = 2,
          Size = { 26, 46 }, Bounce = 0.35, Spin = 4 },
        Drift = { Texture = "Glow", Color = "White", Height = 0.3, Time = { 0.6, 1.0 }, Settle = 0.06,
          Out = { 1.35, 1.6 } },
        Powder = { Texture = "Glow", Colors = { "White" }, Count = 2, Size = { 100, 180 },
          Life = { 0.6, 1.0 }, Rise = 60, Drift = 30 },
        Glints = { Texture = "Glow", Colors = { "White" }, Count = 2, Size = { 8, 16 },
          Life = { 0.3, 0.6 } },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(avalanche.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = avalanche:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      avalanche:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = avalanche.Begin
      override(avalanche, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Avalanche = copy(AVALANCHE) } })
    end)

    after_each(function()
      avalanche:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("finds nothing wrong with the test avalanche", function()
      assert.are.same({}, avalanche:Check(AVALANCHE))
    end)

    it("grows the panel in where it rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - avalanche:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("buries it where it stands, hides it at Hide, the avalanche rolling on alone", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.2)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)

  -- The Races - Mag'har Orc theme's engine (ns.Hunt, Hunt.lua) through the same hooks.
  describe("stretched on a bone frame as wolves howl, carried off by a wolf pack (Panel.Hunt)", function()
    local HUNT = {
      Open = {
        Reveal = { 0.72, 0.92 }, Away = { 0.92, 1.1 }, Margin = 80,
        Bones = { Texture = "Glow", End = "Glow", Color = "White", Width = 16, Time = { 0, 0.45 },
          Stagger = 0.05, Over = 20, Band = { 0.2, 0.8 }, EndAt = 0.85 },
        Knots = { Texture = "Glow", Color = "White", Size = 28, Time = 0.15 },
        Laces = { Texture = "Glow", Color = "White", Count = 2, Width = 7, Time = { 0.2, 0.55 } },
        Hide = { Texture = "Glow", Color = "White", Tile = 256, Cells = 36, Start = 0.35, Slack = 0.12,
          Time = { 0.24, 0.7 }, Overshoot = 0.04, Tint = "White", Hem = "Glow", HemWidth = 14 },
        Wolves = { Texture = "Glow", Color = "White", Count = 2, Size = 140,
          Places = { "BOTTOMINNER", "BOTTOMOUTER" }, Time = { 0.05, 0.9 }, Rise = 30, FrameRate = 10, Frames = 4,
          Paws = { 0.5, 0.95 }, Muzzle = { 0.78, 0.12 } },
        Rings = { Texture = "Glow", Color = "White", Count = 2, Every = 0.1, Size = { 70, 210 }, Life = 0.5 },
        Wisps = { Texture = "Glow", Colors = { "White" }, Count = 2, Size = { 6, 14 },
          Life = { 0.4, 0.8 }, Rise = 50 },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.12, 0.3 }, Margin = 160,
        Snap = { Texture = "Glow", Color = "White", Width = 5, Time = { 0.06, 0.2 }, Tremble = 2, Laces = 12,
          Whip = 1.2 },
        Body = { Texture = "Glow", Color = "White", Tile = 256, In = { 0, 0.12 }, Cell = 64, Jitter = 0.35,
          Rim = "Glow", RimColor = "White", RimWidth = 5 },
        Pack = { Texture = "Glow", Color = "White", Count = 2, Size = { 120, 160 }, Time = { 0.3, 1.2 },
          Lanes = 3, Speed = 1000, FrameRate = 12, Frames = 4, Jaws = { 0.86, 0.42 }, From = "OUTER" },
        Scraps = { Flap = 0.9, Spin = 3, Fall = 2400 },
        Bones = { Texture = "Glow", End = "Glow", Color = "White", Width = 16, Over = 10,
          Band = { 0.2, 0.8 }, EndAt = 0.85, Time = { 0.32, 0.8 }, Fall = 700, Spin = 2, Knot = "Glow",
          KnotSize = 28 },
        Dust = { Textures = { "Glow" }, Colors = { "White" }, Count = 2,
          Size = { 8, 18 }, Life = { 0.3, 0.6 } },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(hunt.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = hunt:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      hunt:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = hunt.Begin
      override(hunt, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Hunt = copy(HUNT) } })
    end)

    after_each(function()
      hunt:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("finds nothing wrong with the test hunt", function()
      assert.are.same({}, hunt:Check(HUNT))
    end)

    it("stretches the panel in where it rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - hunt:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("tears it down where it stands, hides it at Hide, the pack running on alone", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.2)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)

  -- The Races - Zandalari Troll theme's engine (ns.Soar, Soar.lua) through the same hooks.
  describe("risen from a golden pyramid in loa light, carried off by a pterrordax (Panel.Soar)", function()
    local SOAR = {
      Open = {
        Reveal = { 0.72, 0.92 }, Away = { 0.92, 1.1 }, Margin = 80,
        Pyramid = { Texture = "Glow", Top = "Glow", Color = "White", Tiers = 5, Base = 0.9,
          Height = 0.36, Time = { 0, 0.22 }, Stagger = 0.02, Sink = { 0.6, 0.86 } },
        Shrine = { Texture = "Glow", Color = "White", Size = 80, Time = { 0.17, 0.32 },
          Base = { 0.5, 1.0 }, Door = { 0.5, 0.7 } },
        Seal = { Textures = { "Glow" }, Colors = { "White" }, Size = 0.8,
          Spin = 0.25, Time = { 0.25, 0.7 } },
        Burst = { Texture = "Glow", Color = "White", Size = { 40, 360 }, Time = { 0.32, 0.62 } },
        Rays = { Texture = "Glow", Color = "White", Count = 2, Length = { 160, 340 }, Width = 40, Spin = 0.05,
          Time = { 0.32, 0.8 }, Root = { 0, 0.5 } },
        Column = { Texture = "Glow", Color = "White", Width = 90, Time = { 0.34, 0.7 } },
        Rise = { Texture = "Glow", Color = "White", Tile = 256, Cell = 64, Time = { 0.34, 0.72 },
          Stagger = 0.14, Tint = "White" },
        Motes = { Textures = { "Glow" }, Colors = { "White" }, Count = 2,
          Size = { 4, 10 }, Life = { 0.4, 0.8 }, Rise = 120 },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.12, 0.3 }, Margin = 300,
        Shadow = { Texture = "Glow", Color = "White", Alpha = 0.95, Size = 340, Time = { 0, 0.36 } },
        Flyer = { Texture = "Glow", Color = "White", Size = 280, Frames = 4, FrameRate = 12,
          Talons = { 0.5, 0.86 }, From = "TOPOUTER", Time = { 0, 0.42, 1.25 } },
        Sheet = { Texture = "Glow", Color = "White", Tile = 256, Cell = 96, In = { 0, 0.12 }, Sway = 0.3,
          Recede = 0.3, Tilt = 0.25 },
        Gust = { Texture = "Glow", Color = "White", Count = 2, Length = 140, Time = { 0.36, 0.8 } },
        Leaves = { Textures = { "Glow" }, Colors = { "White" }, Count = 2,
          Size = { 8, 16 }, Life = { 0.4, 0.9 } },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(soar.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = soar:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      soar:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = soar.Begin
      override(soar, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Soar = copy(SOAR) } })
    end)

    after_each(function()
      soar:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("finds nothing wrong with the test soar", function()
      assert.are.same({}, soar:Check(SOAR))
    end)

    it("raises the panel in where it rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - soar:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("carries it off where it stands, hides it at Hide, the pterrordax flying on alone", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.2)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)

  -- The Races - Vulpera theme's engine (ns.Caravan, Caravan.lua) through the same hooks.
  describe("pitched from a caravan wagon, swept away by a sandstorm (Panel.Caravan)", function()
    local CARAVAN = {
      Open = {
        Reveal = { 0.72, 0.92 }, Away = { 0.92, 1.1 }, Margin = 120,
        Wagon = { Texture = "Glow", Wheel = "Glow", Color = "White", Size = 200,
          Hubs = { { 0.28, 0.80 }, { 0.72, 0.80 } }, WheelRadius = 0.18, Roof = { 0.5, 0.14 }, Lamp = { 0.86, 0.40 },
          Hitch = { 0.98, 0.66 }, Ground = 0.98, Time = { 0, 0.26, 0.72, 0.96 } },
        Team = { Texture = "Glow", Color = "White", Size = 70, Frames = 4, FrameRate = 10,
          Harness = { 0.12, 0.56 }, Count = 2, Gap = 6 },
        Poles = { Texture = "Glow", Cap = "Glow", Cord = "Glow", Color = "White", Width = 10,
          Time = { 0.1, 0.5 } },
        Canopy = { Texture = "Glow", Roll = "Glow", Color = "White", Tile = 256, Cell = 64,
          Time = { 0.26, 0.72 }, Stagger = 0.1, Billow = 0.12, Tint = "White" },
        Dust = { Texture = "Glow", Grain = "Glow", Colors = { "White" }, Count = 2,
          Size = { 20, 48 }, Life = { 0.3, 0.6 } },
        Lamp = { Texture = "Glow", Color = "White", Size = 48, Pulse = 2 },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.12, 0.3 }, Margin = 160,
        Haze = { Texture = "Glow", Color = "White", Alpha = 0.5, Speed = 900, Time = { 0, 0.45, 1.0 } },
        Sheet = { Texture = "Glow", Color = "White", Tile = 256, Cell = 80, In = { 0, 0.12 }, Strip = { 0.3, 0.7 },
          Tumble = 1.5, Flutter = 0.08 },
        Streaks = { Texture = "Glow", Color = "White", Count = 2, Length = 140, Speed = 1400,
          Time = { 0.05, 0.9 } },
        Grains = { Textures = { "Glow" }, Colors = { "White" }, Count = 2, Size = { 3, 7 },
          Life = { 0.3, 0.7 } },
        Tail = { Texture = "Glow", Color = "White", Size = 150, Frames = 4, FrameRate = 10, Root = { 0.12, 0.88 },
          Time = { 0.7, 1.15 } },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(caravan.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = caravan:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      caravan:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = caravan.Begin
      override(caravan, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Caravan = copy(CARAVAN) } })
    end)

    after_each(function()
      caravan:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("finds nothing wrong with the test caravan", function()
      assert.are.same({}, caravan:Check(CARAVAN))
    end)

    it("pitches the panel in where it rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - caravan:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("sweeps it away where it stands, hides it at Hide, the storm blowing on alone", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.2)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)

  -- The Races - Haranir theme's engine (ns.Tangle, Tangle.lua) through the same hooks.
  describe("woven by roots and vines, rotted and hauled underground (Panel.Tangle)", function()
    local TANGLE = {
      Open = {
        Reveal = { 0.77, 0.92 }, Away = { 0.92, 1.1 }, Margin = 120,
        Roots = { Texture = "Glow", Tip = "Glow", Color = "White", Width = 26, Time = { 0, 0.4 },
          Sway = 0.3, TipBase = { 0, 0.5 }, Crumb = "Glow", CrumbColor = "White", Crumbs = 6 },
        Vines = { Texture = "Glow", Tip = "Glow", Halo = "Glow", Color = "White", Glow = "White",
          Width = 12, Count = 6, Time = { 0.18, 0.62 } },
        Weave = { Texture = "Glow", Color = "White", Tile = 256, Time = { 0.2, 0.77 }, Knit = 0.28 },
        Blooms = { Texture = "Glow", Color = "White", Size = 56, Frames = 4, FrameRate = 12, Count = 4,
          Stem = { 0.5, 0.9 } },
        Caps = { Texture = "Glow", Color = "White", Size = 20, Count = 6, Base = { 0.5, 0.95 } },
        Spores = { Texture = "Glow", Colors = { "White" }, Count = 16, Size = { 5, 11 },
          Life = { 0.6, 1.1 }, Rise = 70 },
        Glow = { Texture = "Glow", Color = "White", Alpha = 0.14, Pulse = 1.2 },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.12, 0.3 }, Margin = 160,
        Sheet = { Texture = "Glow", Color = "White", Tile = 256, Cell = 80, In = { 0, 0.12 } },
        Rot = { Texture = "Glow", Color = "White", Alpha = 0.45, Time = { 0, 0.55 } },
        Threads = { Texture = "Glow", Color = "White", Count = 6, Width = 14, Time = { 0, 0.5 } },
        Roots = { Texture = "Glow", Tip = "Glow", Color = "White", Width = 18, Count = 4,
          Time = { 0.04, 0.42 } },
        Sink = { Time = { 0.42, 1.2 }, Shrink = 1 },
        Soil = { Texture = "Glow", Color = "White", Height = 100, Time = { 0.05, 1.64 } },
        Litter = { Textures = { "Glow" }, Colors = { "White" }, Count = 16,
          Size = { 6, 14 }, Life = { 0.24, 0.35 } },
        Spores = { Texture = "Glow", Colors = { "White" }, Count = 10, Size = { 4, 9 },
          Life = { 0.35, 1.0 }, Fall = 40 },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(tangle.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = tangle:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      tangle:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = tangle.Begin
      override(tangle, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Tangle = copy(TANGLE) } })
    end)

    after_each(function()
      tangle:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("finds nothing wrong with the test tangle", function()
      assert.are.same({}, tangle:Check(TANGLE))
    end)

    it("weaves the panel in where it rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - tangle:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("rots it away where it stands, hides it at Hide, the roots hauling on alone", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.2)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)

  -- The Aero Glass theme's engine (ns.Glaze, Glaze.lua) through the same hooks.
  describe("zoomed up from a taskbar, flipped back into a stack of windows (Panel.Glaze)", function()
    local GLAZE = {
      Open = {
        Reveal = { 0.64, 0.8 }, Away = { 0.8, 1.0 }, Margin = 120,
        Taskbar = { Texture = "Glow", Color = "White", Height = 40, Time = { 0, 0.22 } },
        Button = { Texture = "Glow", Hot = "Glow", Color = "White", Glow = "White", Width = 64,
          Time = { 0.04, 0.26 } },
        Thumb = { Width = 120, Time = { 0.16, 0.34 } },
        Zoom = { Time = { 0.34, 0.64 } },
        Window = { Texture = "Glow", Color = "White", Tile = 256, Cell = 128 },
        Chrome = {
          Texture = "Glow", Color = "White", Slice = { 12, 12, 28, 12 }, Canvas = 256,
          Full = { Inner = { Out = 12, Width = 12 }, Top = { Out = 0, Width = 28 } },
          Small = { Inner = { Out = 12, Width = 12 }, Outer = { Out = 12, Width = 12 }, Top = { Out = 0, Width = 28 },
            Bottom = { Out = 12, Width = 12 } },
        },
        Glint = { Texture = "Glow", Color = "White", Alpha = 0.2, Time = { 0.76, 1.36 }, Angle = 50,
          Soft = 0.076 },
        Sparkles = { Texture = "Glow", Color = "White", Count = 4, Size = 22, Life = { 0.24, 0.3 } },
      },
      Close = {
        Hide = 0.27, Vanish = { 0.12, 0.27 }, Margin = 160,
        Sheet = { Texture = "Glow", Color = "White", Tile = 256, Cell = 100, In = { 0, 0.12 } },
        Chrome = {
          Texture = "Glow", Color = "White", Slice = { 12, 12, 28, 12 }, Canvas = 256,
          Full = { Inner = { Out = 12, Width = 12 }, Top = { Out = 0, Width = 28 } },
          Small = { Inner = { Out = 12, Width = 12 }, Outer = { Out = 12, Width = 12 }, Top = { Out = 0, Width = 28 },
            Bottom = { Out = 12, Width = 12 } },
        },
        Tilt = { Time = { 0.27, 0.6 }, Angle = 38 },
        Stack = { Texture = "Glow", Color = "White", Alpha = 0.75, Count = 3, Time = { 0.3, 0.6 } },
        Flip = { Time = { 0.6, 1.0 } },
        Fade = { Time = { 0.92, 1.2 } },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(glaze.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = glaze:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      glaze:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = glaze.Begin
      override(glaze, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Glaze = copy(GLAZE) } })
    end)

    after_each(function()
      glaze:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("finds nothing wrong with the test glaze", function()
      assert.are.same({}, glaze:Check(GLAZE))
    end)

    it("zooms the panel in where it rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - glaze:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("flips it away where it stands, hides it at Hide, the stack sliding on alone", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.2)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)

  -- The MacOS - Light theme's engine (ns.Genie, Genie.lua) through the same hooks.
  describe("sprung open from a Dock, sucked back into it by the genie (Panel.Genie)", function()
    local GENIE = {
      Open = {
        Reveal = { 0.72, 0.88 }, Away = { 0.88, 1.06 }, Margin = 120,
        Dock = { Texture = "Glow", Icons = "Glow", Dot = "Glow", Color = "White",
          Height = 72, Icon = 44, Count = 4, App = 2, Time = { 0, 0.22 } },
        Launch = { Time = { 0.12, 0.5 }, Hops = 2 },
        Pop = { Time = { 0.3, 0.72 }, From = 0.86 },
        Window = { Texture = "Glow", Color = "White", Tile = 256, Cell = 128 },
        Chrome = {
          Texture = "Glow", Color = "White", Slice = { 12, 12, 28, 12 }, Canvas = 256,
          Full = { Inner = { Out = 12, Width = 12 }, Top = { Out = 0, Width = 28 } },
          Small = { Inner = { Out = 12, Width = 12 }, Outer = { Out = 12, Width = 12 }, Top = { Out = 0, Width = 28 },
            Bottom = { Out = 12, Width = 12 } },
        },
        Shadow = { Texture = "Glow", Color = "White", Spread = 24, Edge = 48, Sizes = "Small" },
        Lights = { Textures = { "Glow", "Glow", "Glow" }, Color = "White",
          Size = 16, Step = 20, X = 20, Y = 14, Time = { 0.42, 0.86 } },
        Sparkles = { Texture = "Glow", Color = "White", Alpha = 0.9, Count = 2, Size = 22,
          Life = { 0.26, 0.34 }, Time = { 0.72, 0.84 } },
      },
      Close = {
        Hide = 0.27, Vanish = { 0.12, 0.27 }, Margin = 160,
        Sheet = { Texture = "Glow", Color = "White", Tile = 256, Columns = 3, Rows = 13, In = { 0, 0.12 } },
        Chrome = {
          Texture = "Glow", Color = "White", Slice = { 12, 12, 28, 12 }, Canvas = 256,
          Full = { Inner = { Out = 12, Width = 12 }, Top = { Out = 0, Width = 28 } },
          Small = { Inner = { Out = 12, Width = 12 }, Outer = { Out = 12, Width = 12 }, Top = { Out = 0, Width = 28 },
            Bottom = { Out = 12, Width = 12 } },
        },
        Shadow = { Texture = "Glow", Color = "White", Spread = 24, Edge = 48, Sizes = "Small" },
        Lights = { Textures = { "Glow", "Glow", "Glow" }, Color = "White",
          Size = 16, Step = 20, X = 20, Y = 14 },
        Dock = { Texture = "Glow", Icons = "Glow", Dot = "Glow", Color = "White",
          Height = 72, Icon = 44, Count = 4, App = 2, Time = { 0, 0.25 } },
        Genie = { Bend = { 0.27, 0.55 }, Suck = { 0.45, 1.0 }, Shade = 0.25 },
        Slot = { Time = { 1.0, 1.22 }, Hop = 10 },
        Fade = { Time = { 1.22, 1.5 } },
      },
    }
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering()
      local n = 0
      for _ in pairs(genie.living) do n = n + 1 end
      return n
    end

    local function clear()
      local d = genie:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      genie:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = genie.Begin
      override(genie, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Genie = copy(GENIE) } })
    end)

    after_each(function()
      genie:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("finds nothing wrong with the test genie", function()
      assert.are.same({}, genie:Check(GENIE))
    end)

    it("springs the panel in where it rests and says it has shown at its Reveal's end", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - genie:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      clear()
      assert.are.equal(0, lingering())
    end)

    it("genies it away where it stands, hides it at Hide, the Dock taking it on alone", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear()
      local base = bag.offset
      bag:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      step(0.2)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering())
      bag:Show(ctx())
      assert.are.equal(0, lingering(), "given back as it opens again")
    end)

    it("mirrors on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.is_true(begun[1].run.mirrored)
    end)
  end)
  -- The MacOS - Dark theme's engines (ns.Expose, Expose.lua, opening; ns.Genie, Genie.lua, closing) through the same
  -- hooks: each takes one phase.
  describe("The MacOS - Dark theme's engines: Mission Control's open (Panel.Expose), the genie's close (Panel.Genie)",
    function()
    -- MacOS - Dark's own numbers (themes/next/MacOSDark.lua), every art name drawn from Default's Glow and every colour
    -- White, as the MacOS - Light block's are.
    local DARK
    assert(loadfile(THEMES .. "themes/next/MacOSDark.lua"))("BetterBags-Themes",
      { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\", RegisterNextTheme = function(t) DARK = t end })
    local ART = { Texture = true, Glow = true, Mote = true, Icons = true, Dot = true }
    local function plain(t)
      local out = {}
      for k, v in pairs(t) do
        if k == "Textures" and type(v) == "table" then
          out[k] = { "Glow", "Glow", "Glow" }
        elseif type(v) == "table" then
          out[k] = plain(v)
        elseif ART[k] and type(v) == "string" then
          out[k] = "Glow"
        elseif k == "Color" and type(v) == "string" then
          out[k] = "White"
        else
          out[k] = v
        end
      end
      return out
    end
    local EXPOSE, GENIE = plain(DARK.Panel.Expose), plain(DARK.Panel.Genie)
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering(engine)
      local n = 0
      for _ in pairs(engine.living) do n = n + 1 end
      return n
    end

    local function clear(engine)
      local d = engine:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      expose:Init()
      genie:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      for name, engine in pairs({ Expose = expose, Genie = genie }) do
        local begin = engine.Begin
        override(engine, "Begin", function(self, panel, phase)
          local run = begin(self, panel, phase)
          table.insert(begun, { run = run, phase = phase, engine = name })
          return run
        end)
      end
      apply({ Panel = { Expose = copy(EXPOSE), Genie = copy(GENIE) } })
    end)

    after_each(function()
      expose:Init()
      genie:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("finds nothing wrong with the test numbers: Expose opens only, Genie closes only", function()
      assert.are.same({}, expose:Check(EXPOSE))
      assert.are.same({}, genie:Check(GENIE))
      assert.is_true(expose:Opens())
      assert.is_false(expose:Closes())
      assert.is_false(genie:Opens())
      assert.is_true(genie:Closes())
    end)

    it("opens by Expose where it rests and says it has shown at its Reveal's end, the run lingering then clearing",
      function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal(1, #begun)
      assert.are.same({ "Expose", "Open" }, { begun[1].engine, begun[1].phase })
      assert.is_true(math.abs(t - expose:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering(expose))
      clear(expose)
      assert.are.equal(0, lingering(expose))
    end)

    it("closes by the genie where it stands (Expose never closes), hides it at Hide, the run lingering then clearing",
      function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear(expose)
      local base = bag.offset
      begun = {}
      bag:Hide(ctx())
      assert.are.same({ "Genie", "Close" }, { begun[1].engine, begun[1].phase })
      step(0.2)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering(genie))
      clear(genie)
      assert.are.equal(0, lingering(genie))
    end)

    -- (the review: a close as soon as the open has shown, its Expose run still lingering)
    it("gives Expose's lingering run back when the bag closes at once, the genie taking the close", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      assert.are.equal(1, lingering(expose))
      local open = begun[1].run
      bag:Hide(ctx())
      assert.is_true(open.released)
      assert.are.equal(0, lingering(expose))
      assert.are.same({ "Genie", "Close" }, { begun[#begun].engine, begun[#begun].phase })
      step(0.32)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering(genie))
      clear(genie)
      assert.are.equal(0, lingering(genie))
    end)

    it("mirrors both on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.are.equal("Expose", begun[1].engine)
      assert.is_true(begun[1].run.mirrored)
      step(1)
      bank:Hide(ctx())
      assert.are.equal("Genie", begun[#begun].engine)
      assert.is_true(begun[#begun].run.mirrored)
    end)

    it("gives the genie's run back when the bag opens again mid-close, and Expose opens it", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear(expose)
      bag:Hide(ctx())
      step(0.1)
      local close = begun[#begun]
      assert.are.equal("Genie", close.engine)
      bag:Show(ctx())
      assert.is_true(close.run.released)
      assert.are.equal(0, lingering(genie))
      step(0.3)
      assert.are.same({ "Expose", "Open" }, { begun[#begun].engine, begun[#begun].phase })
    end)
  end)
  -- The Art Deco theme's engine (ns.Gilt, Gilt.lua) through the same hooks: it takes both phases.
  describe("The Art Deco theme's engine: a sunburst and a ziggurat crown, elevator doors and champagne (Panel.Gilt)",
    function()
    -- Art Deco's own numbers (themes/next/ArtDeco.lua), every art name drawn from Default's Glow and every colour
    -- White, as the MacOS - Dark block's are.
    local DECO
    assert(loadfile(THEMES .. "themes/next/ArtDeco.lua"))("BetterBags-Themes",
      { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\", RegisterNextTheme = function(t) DECO = t end })
    local function plain(t)
      local out = {}
      for k, v in pairs(t) do
        if k == "Textures" and type(v) == "table" then
          local names = {}
          for i = 1, #v do names[i] = "Glow" end
          out[k] = names
        elseif type(v) == "table" then
          out[k] = plain(v)
        elseif k == "Color" and type(v) == "string" then
          out[k] = "White"
        elseif type(v) == "string" and v:find("^ArtDeco") then
          out[k] = "Glow"
        else
          out[k] = v
        end
      end
      return out
    end
    local GILT = plain(DECO.Panel.Gilt)
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering(engine)
      local n = 0
      for _ in pairs(engine.living) do n = n + 1 end
      return n
    end

    local function clear(engine)
      local d = engine:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      gilt:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = gilt.Begin
      override(gilt, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Gilt = copy(GILT) } })
    end)

    after_each(function()
      gilt:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("finds nothing wrong with the test numbers: Gilt opens and closes", function()
      assert.are.same({}, gilt:Check(GILT))
      assert.is_true(gilt:Opens())
      assert.is_true(gilt:Closes())
    end)

    it("opens where it rests and says it has shown at its Reveal's end, the run lingering then clearing", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal(1, #begun)
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - gilt:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering(gilt))
      clear(gilt)
      assert.are.equal(0, lingering(gilt))
    end)

    it("closes where it stands, hides it at Hide, the doors and bubbles lingering then clearing", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear(gilt)
      local base = bag.offset
      begun = {}
      bag:Hide(ctx())
      assert.are.equal("Close", begun[1].phase)
      local hide = GILT.Close.Hide
      step(hide - 0.07)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering(gilt))
      clear(gilt)
      assert.are.equal(0, lingering(gilt))
    end)

    it("gives the open's lingering run back when the bag closes at once, and closes", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      assert.are.equal(1, lingering(gilt))
      local open = begun[1].run
      bag:Hide(ctx())
      assert.is_true(open.released)
      assert.are.equal("Close", begun[#begun].phase)
      assert.are.equal(0, lingering(gilt))
      step(GILT.Close.Hide + 0.05)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering(gilt))
      clear(gilt)
      assert.are.equal(0, lingering(gilt))
    end)

    it("mirrors both on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(begun[1].run.mirrored)
      step(1)
      bank:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      assert.is_true(begun[#begun].run.mirrored)
    end)

    it("gives the close's run back when the bag opens again mid-close, and opens it", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear(gilt)
      bag:Hide(ctx())
      step(0.1)
      local close = begun[#begun]
      assert.are.equal("Close", close.phase)
      bag:Show(ctx())
      assert.is_true(close.run.released)
      step(0.3)
      assert.are.equal("Open", begun[#begun].phase)
    end)
  end)

  -- The Races - High Order Skyborne theme's engine (ns.Zephyr, Zephyr.lua) through the same hooks: it takes both phases.
  describe("The Races - High Order Skyborne theme's engine: the Descent and the Ascension (Panel.Zephyr)",
    function()
    -- Races - High Order Skyborne's own numbers (themes/next/HighOrderSkyborne.lua), every art name drawn from Default's Glow and every colour
    -- White, as the MacOS - Dark block's are.
    local SKY
    assert(loadfile(THEMES .. "themes/next/HighOrderSkyborne.lua"))("BetterBags-Themes",
      { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\", RegisterNextTheme = function(t) SKY = t end })
    local function plain(t)
      local out = {}
      for k, v in pairs(t) do
        if k == "Textures" and type(v) == "table" then
          local names = {}
          for i = 1, #v do names[i] = "Glow" end
          out[k] = names
        elseif type(v) == "table" then
          out[k] = plain(v)
        elseif (k == "Color" or k == "Light") and type(v) == "string" then
          out[k] = "White"
        elseif type(v) == "string" and v:find("^HighOrderSkyborne") then
          out[k] = "Glow"
        else
          out[k] = v
        end
      end
      return out
    end
    local ZEPHYR = plain(SKY.Panel.Zephyr)
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering(engine)
      local n = 0
      for _ in pairs(engine.living) do n = n + 1 end
      return n
    end

    local function clear(engine)
      local d = engine:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      zephyr:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = zephyr.Begin
      override(zephyr, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Zephyr = copy(ZEPHYR) } })
    end)

    after_each(function()
      zephyr:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("finds nothing wrong with the test numbers: Zephyr opens and closes", function()
      assert.are.same({}, zephyr:Check(ZEPHYR))
      assert.is_true(zephyr:Opens())
      assert.is_true(zephyr:Closes())
    end)

    it("opens where it rests and says it has shown at its Reveal's end, the run lingering then clearing", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal(1, #begun)
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - zephyr:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering(zephyr))
      clear(zephyr)
      assert.are.equal(0, lingering(zephyr))
    end)

    it("closes where it stands, hides it at Hide, the wings and light lingering then clearing", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear(zephyr)
      local base = bag.offset
      begun = {}
      bag:Hide(ctx())
      assert.are.equal("Close", begun[1].phase)
      local hide = ZEPHYR.Close.Hide
      step(hide - 0.07)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering(zephyr))
      clear(zephyr)
      assert.are.equal(0, lingering(zephyr))
    end)

    it("gives the open's lingering run back when the bag closes at once, and closes", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      assert.are.equal(1, lingering(zephyr))
      local open = begun[1].run
      bag:Hide(ctx())
      assert.is_true(open.released)
      assert.are.equal("Close", begun[#begun].phase)
      assert.are.equal(0, lingering(zephyr))
      step(ZEPHYR.Close.Hide + 0.05)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering(zephyr))
      clear(zephyr)
      assert.are.equal(0, lingering(zephyr))
    end)

    it("mirrors both on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(begun[1].run.mirrored)
      step(1)
      bank:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      assert.is_true(begun[#begun].run.mirrored)
    end)

    it("gives the close's run back when the bag opens again mid-close, and opens it", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear(zephyr)
      bag:Hide(ctx())
      step(0.1)
      local close = begun[#begun]
      assert.are.equal("Close", close.phase)
      bag:Show(ctx())
      assert.is_true(close.run.released)
      step(0.3)
      assert.are.equal("Open", begun[#begun].phase)
    end)
  end)

  -- The Races - Windshaper Skyborne theme's engine (ns.Tempest, Tempest.lua) through the same hooks: it takes both phases.
  describe("The Races - Windshaper Skyborne theme's engine: the Gathering and the Cyclone (Panel.Tempest)",
    function()
    -- Races - Windshaper Skyborne's own numbers (themes/next/WindshaperSkyborne.lua), every art name drawn from Default's Glow and every colour
    -- White, as the MacOS - Dark block's are.
    local WIND
    assert(loadfile(THEMES .. "themes/next/WindshaperSkyborne.lua"))("BetterBags-Themes",
      { NEXT_TEXTURES = "ART\\", FONTS = "FONTS\\", RegisterNextTheme = function(t) WIND = t end })
    local function plain(t)
      local out = {}
      for k, v in pairs(t) do
        if k == "Textures" and type(v) == "table" then
          local names = {}
          for i = 1, #v do names[i] = "Glow" end
          out[k] = names
        elseif type(v) == "table" then
          out[k] = plain(v)
        elseif type(v) == "string" and WIND.Palette[v] ~= nil then
          out[k] = "White"
        elseif type(v) == "string" and v:find("^WindshaperSkyborne") then
          out[k] = "Glow"
        else
          out[k] = v
        end
      end
      return out
    end
    local TEMPEST = plain(WIND.Panel.Tempest)
    local begun

    local function step(dt)
      tween.driver:GetScript("OnUpdate")(tween.driver, dt)
    end

    local function lingering(engine)
      local n = 0
      for _ in pairs(engine.living) do n = n + 1 end
      return n
    end

    local function clear(engine)
      local d = engine:Layer().driver
      for _ = 1, 80 do
        local u = d:GetScript("OnUpdate")
        if u == nil then return end
        u(d, 0.05)
      end
    end

    before_each(function()
      tempest:Init()
      hooks.broken = false
      hooks:InstallOn(nextPanel.proto, tween)
      begun = {}
      local begin = tempest.Begin
      override(tempest, "Begin", function(self, panel, phase)
        local run = begin(self, panel, phase)
        table.insert(begun, { run = run, phase = phase })
        return run
      end)
      apply({ Panel = { Tempest = copy(TEMPEST) } })
    end)

    after_each(function()
      tempest:Init()
      hooks.broken = false
      backToDefault()
    end)

    it("finds nothing wrong with the test numbers: Tempest opens and closes", function()
      assert.are.same({}, tempest:Check(TEMPEST))
      assert.is_true(tempest:Opens())
      assert.is_true(tempest:Closes())
    end)

    it("opens where it rests and says it has shown at its Reveal's end, the run lingering then clearing", function()
      local bag = nextBag:Create(ctx())
      local shownAt
      bag:Show(ctx(), nil, function() shownAt = true end)
      assert.are.equal(0, bag.offset)
      local t = 0
      while not shownAt and t < 2 do
        step(0.01)
        t = t + 0.01
      end
      assert.are.equal(1, #begun)
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(math.abs(t - tempest:OpenTime()) < 0.02, "at " .. t)
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering(tempest))
      clear(tempest)
      assert.are.equal(0, lingering(tempest))
    end)

    it("closes where it stands, hides it at Hide, the wings and light lingering then clearing", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear(tempest)
      local base = bag.offset
      begun = {}
      bag:Hide(ctx())
      assert.are.equal("Close", begun[1].phase)
      local hide = TEMPEST.Close.Hide
      step(hide - 0.07)
      assert.are.equal(base, bag.offset)
      local alpha = bag.frame:GetAlpha()
      assert.is_true(alpha > 0 and alpha < 1, "fading: " .. alpha)
      step(0.12)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering(tempest))
      clear(tempest)
      assert.are.equal(0, lingering(tempest))
    end)

    it("gives the open's lingering run back when the bag closes at once, and closes", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      assert.are.equal(1, lingering(tempest))
      local open = begun[1].run
      bag:Hide(ctx())
      assert.is_true(open.released)
      assert.are.equal("Close", begun[#begun].phase)
      assert.are.equal(0, lingering(tempest))
      step(TEMPEST.Close.Hide + 0.05)
      assert.is_false(bag.frame:IsShown())
      assert.are.equal(1, bag.frame:GetAlpha())
      assert.are.equal(1, lingering(tempest))
      clear(tempest)
      assert.are.equal(0, lingering(tempest))
    end)

    it("mirrors both on the bank", function()
      local bank = nextBank:Create(ctx())
      bank:Show(ctx())
      step(0.3)
      assert.are.equal("Open", begun[1].phase)
      assert.is_true(begun[1].run.mirrored)
      step(1)
      bank:Hide(ctx())
      assert.are.equal("Close", begun[#begun].phase)
      assert.is_true(begun[#begun].run.mirrored)
    end)

    it("gives the close's run back when the bag opens again mid-close, and opens it", function()
      local bag = opened(function(c) return nextBag:Create(c) end)
      clear(tempest)
      bag:Hide(ctx())
      step(0.1)
      local close = begun[#begun]
      assert.are.equal("Close", close.phase)
      bag:Show(ctx())
      assert.is_true(close.run.released)
      step(0.3)
      assert.are.equal("Open", begun[#begun].phase)
    end)
  end)
end)
