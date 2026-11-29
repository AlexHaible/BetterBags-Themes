local _, ns = ...

-- Races - Goblin, for BetterBags Next: Undermine's casino boomtown at night. Per the Warcraft wiki (warcraft.wiki.gg, read
-- 2026-11-18): goblins are "small green humanoids from the Isle of Kezan", "Their love of money, explosives, and technology
-- makes them a very dangerous race"; on Kezan they "view every inch of land as an opportunity waiting to be converted into
-- gold and silver", "Kezan's tropical palms are bisected with miles of roadway"; Undermine is "a dizzying network of
-- tunnels, vaults, and lava tubes", "its air is stale and oily"; of the Bilgewater Cartel, "In the Undermine, their color
-- scheme is red." and "building things, and blowing them up"; Gadgetzan: "All roads lead to Gadgetzan.", "a blanket of
-- black fumes hanging over the city"; among Jastor Gallywix's titles "Chrome King"; the Gallagio is "the largest building
-- in the Undermine", "The bottom floor is a casino, featuring slot machines and card games."; and (Liberation of
-- Undermine) "The One-Armed Bandit is the premiere slot machine in Gallywix's casino." The pages read name no palette but Bilgewater's red, no neon, no
-- signage or lettering, no materials but paved road and lava tubes, and no emblem: the palette (blackened scrap iron,
-- polished gold and brass, chrome, Bilgewater red, hot-pink neon, hazard yellow, goblin green), the riveted plate, the
-- neon, the marquee bulbs, the emblem, the slot machine and the rocket are this theme's own; no game crest or art is
-- copied, and no hanging banners or cloth (the sign is held out on a pipe).
--   At rest: a body of blackened scrap-iron plates, riveted at their corners only, a faint oily sheen, dark enough for cream
--     text; down the inner side a riveted iron girder with a thin neon tube buzzing in its channel and a polished brass
--     pipe beside it; along the top a casino marquee rail of gold-trimmed iron and red enamel set with bulbs that chase;
--     along the bottom an iron rail with a band of hazard stripes; solid riveted iron brackets with gold caps, a bolt or a
--     cog on each, at the corners. By the title the theme's own emblem: a big polished gold coin, its rim milled, a ring of
--     gold rivets on red enamel, struck with a crossed wrench and rocket, a gold glow pulsing behind it. In the feather a
--     neon rocket sign held out from the girder on a scrap pipe, flickering; a teetering stack of gold coins glinting; a
--     crate of dynamite at the foot, its fuse sparking; gold glints and welding sparks drifting down the feather (and
--     faintly behind the items), a gust now and then. Tabs of riveted iron, the chosen one red lacquer in a gold frame with
--     a neon line; buttons of brass, plain iron, and Bilgewater red for danger.
--   Opening and closing (this addon's ns.Jackpot, Jackpot.lua): a one-armed bandit drops in, its lever is yanked, the reels
--     spin and stop on the gold coin: JACKPOT, coins fly and the bag pays out of the tray; closing, a goblin rocket blows it
--     up and gold coins rain down.
--   Display text in Limelight (titles; Sorkin Type) and Bai Jamjuree SemiBold (sections, tabs; Cadson Demak), fonts/goblin,
--     both SIL Open Font License, Latin alphabets only, so other locales draw the client's font; text a warm cream, every
--     line with a dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_goblin.py's; ornaments are drawn for a bag whose inner side is on the left (the
-- backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "Goblin\\"
local FONTS = ns.FONTS .. "goblin\\"
-- The locales whose alphabets Limelight and Bai Jamjuree cover (Latin).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in Limelight (a casino marquee's display face, for large text) or Bai Jamjuree (readable, for smaller text).
local function titled(size, color, shadow)
  return { File = FONTS .. "Limelight-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

local function cut(size, color, shadow)
  return { File = FONTS .. "BaiJamjuree-SemiBold.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (brass, iron, Bilgewater red), in three pieces whatever its width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- The riveted iron plate, tiled at its own size, for every surface.
local function iron()
  return { Texture = "GoblinBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

-- The marquee's bulbs: two layers of the same rail's bulbs, the even ones and the odd ones, pulsing opposite ways over
-- the same period (one from dim to lit as the other goes from lit to dim), so the light runs along the rail. Pulse is an
-- Alpha animation from its first value to its second and back (next/ornaments.lua, setProto:move, BOUNCE).
local CHASE = 1.4
local function bulbs(texture, point, from, to)
  local piece = { Texture = texture, Color = "Bulb", BlendMode = "ADD", Motion = { Pulse = { from, to }, Period = CHASE } }
  for k, v in pairs(point) do
    piece[k] = v
  end
  return piece
end

local TOP_FULL = { Point = "TOP", Height = 32, Tile = 128, SubLevel = 4, Sizes = "Full" }
local TOP_SMALL = { Point = "TOP", Height = 32, Tile = 128, Y = -8, Start = 20, End = 20, SubLevel = 4, Sizes = "Small" }

ns.RegisterNextTheme({
  Name = "RacesGoblin",
  DisplayName = "Races - Goblin",
  Description = "Undermine's casino at night, riveted scrap iron, gold and buzzing neon: a one-armed bandit hits the "
    .. "jackpot and pays the bag out in a shower of coins; closing, a goblin rocket blows it up and gold rains down.",

  Palette = {
    Body = { 0.11, 0.12, 0.12, 1 },
    Iron = { 0.11, 0.12, 0.12, 1 },
    Hide = { 0.11, 0.12, 0.12, 1 },
    Stone = { 0.11, 0.12, 0.12, 1 },
    StoneLight = { 0.62, 0.62, 0.58, 1 },
    StoneShade = { 0.02, 0.025, 0.025, 1 },
    -- A faint warm wash of marquee light over the top of the body, blended.
    Wash = { 1, 0.78, 0.4, 0.05 },
    Feather = { 0.03, 0.035, 0.035, 0.9 },
    -- Polished gold where Default is gold, hot-pink neon where it is lavender; chrome, brass, Bilgewater red, goblin green.
    Gold = { 0.98, 0.78, 0.28, 1 },
    GoldLight = { 1, 0.9, 0.58, 1 },
    GoldDeep = { 0.7, 0.48, 0.12, 1 },
    Brass = { 0.8, 0.62, 0.3, 1 },
    Chrome = { 0.82, 0.86, 0.9, 1 },
    Plate = { 0.3, 0.31, 0.3, 1 },
    Rivet = { 0.62, 0.62, 0.58, 1 },
    Rust = { 0.55, 0.28, 0.14, 1 },
    Bilge = { 0.86, 0.14, 0.12, 1 },
    BilgeDeep = { 0.42, 0.05, 0.04, 1 },
    Neon = { 1, 0.28, 0.66, 1 },
    NeonLight = { 1, 0.62, 0.84, 1 },
    NeonRed = { 1, 0.22, 0.2, 1 },
    Goblin = { 0.46, 0.78, 0.26, 1 },
    Hazard = { 0.98, 0.8, 0.1, 1 },
    -- The marquee bulbs' warm light, and a welding spark's.
    Bulb = { 1, 0.84, 0.5, 1 },
    Spark = { 1, 0.72, 0.32, 1 },
    -- The blast's black fumes (Gadgetzan's).
    Fumes = { 0.12, 0.11, 0.1, 1 },
    Lavender = { 1, 0.62, 0.84, 1 },
    Cream = { 0.98, 0.93, 0.78, 1 },
    Text = { 0.98, 0.93, 0.78, 1 },
    TextSoft = { 0.86, 0.82, 0.7, 1 },
    Muted = { 0.64, 0.64, 0.6, 1 },
    Alarm = { 1, 0.45, 0.38, 1 },
    SearchHint = { 0.7, 0.69, 0.62, 1 },
    Shadow = { 0.01, 0.012, 0.012, 0.9 },
    Tab = { 0.08, 0.085, 0.085, 0.95 },
    TabSelected = { 0.42, 0.05, 0.04, 0.97 },
    Card = { 0.07, 0.075, 0.075, 0.98 },
    Scrim = { 0.01, 0.012, 0.012, 0.5 },
    SearchFill = { 0.04, 0.045, 0.045, 0.95 },
    SearchFillFocus = { 0.06, 0.065, 0.065, 0.97 },
    ButtonIcon = { 0.98, 0.93, 0.78, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 1, 0.9, 0.58, 1 },
    Warbank = { 0.45, 0.72, 1, 1 },
    WarbankWash = { 0.15, 0.3, 0.55, 0.18 },
    Guild = { 0.46, 0.78, 0.26, 1 },
    GuildWash = { 0.18, 0.4, 0.12, 0.18 },
    ControlFill = { 0.05, 0.055, 0.055, 1 },
    ControlHover = { 0.09, 0.095, 0.095, 1 },
    ControlPressed = { 0.03, 0.035, 0.035, 1 },
    Track = { 0.4, 0.32, 0.16, 1 },
    Danger = { 0.86, 0.14, 0.12, 1 },
    Emerald = { 0.46, 0.78, 0.26, 1 },
    Sidebar = { 0.98, 0.93, 0.78, 0.05 },
    Gain = { 0.55, 0.88, 0.4, 1 },
    Capped = { 1, 0.45, 0.38, 1 },
    Unaffordable = { 1, 0.45, 0.38, 1 },
  },

  Textures = {
    GoblinBody = ART .. "body.png",
    GoblinFrame = ART .. "frame.png",
    GoblinFrameOuter = ART .. "frame_outer.png",
    GoblinNeonSide = ART .. "neon_side.png",
    GoblinNeonSideOuter = ART .. "neon_side_outer.png",
    GoblinTop = ART .. "top.png",
    GoblinBulbsTop = ART .. "bulbs.png",
    GoblinBulbsTopB = ART .. "bulbs_b.png",
    GoblinBase = ART .. "base.png",
    GoblinCrest = ART .. "crest.png",
    GoblinGlow = ART .. "glow.png",
    GoblinSign = ART .. "sign.png",
    GoblinSignGlow = ART .. "sign_glow.png",
    GoblinCoins = ART .. "coins.png",
    GoblinCoinsGlint = ART .. "coins_glint.png",
    GoblinCrate = ART .. "crate.png",
    GoblinFuse = ART .. "fuse.png",
    GoblinMote = ART .. "mote.png",
    GoblinGlint = ART .. "glint.png",
    GoblinEmber = ART .. "ember.png",
    GoblinCornerTL = ART .. "corner_tl.png",
    GoblinCornerTR = ART .. "corner_tr.png",
    GoblinCornerBL = ART .. "corner_bl.png",
    GoblinCornerBR = ART .. "corner_br.png",
    GoblinTab = ART .. "tab.png",
    GoblinTabSelected = ART .. "tab_selected.png",
    GoblinButton = ART .. "button.png",
    GoblinButtonPlain = ART .. "button_plain.png",
    GoblinButtonDanger = ART .. "button_danger.png",
    GoblinEdge = ART .. "edge.png",
    GoblinLine = ART .. "line.png",
    -- The jackpot engine's art (opening and closing).
    GoblinSlot = ART .. "slot.png",
    GoblinSlotBulbs = ART .. "slot_bulbs.png",
    GoblinSlotBulbsB = ART .. "slot_bulbs_b.png",
    GoblinLever = ART .. "lever.png",
    GoblinReel = ART .. "reel.png",
    GoblinReelBlur = ART .. "reel_blur.png",
    GoblinCoin = ART .. "coin.png",
    GoblinRocket = ART .. "rocket.png",
    GoblinFlame = ART .. "flame.png",
    GoblinFlash = ART .. "flash.png",
    GoblinRing = ART .. "ring.png",
    GoblinSmoke = ART .. "smoke.png",
    GoblinSpark = ART .. "spark.png",
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = titled(24, "Text"),
    Section = cut(15, "Text"),
    SectionRecent = cut(15, "Gold"),
    SectionFree = cut(14, "Muted"),
    Count = { Color = "Muted" },
    Tab = cut(14, "Text"),
    TabSelected = cut(14, "GoldLight"),
    Footer = { Color = "TextSoft" },
    Empty = titled(20, "Muted"),
    DragHint = { Color = "Text", Shadow = DARK_SHADOW },
    ConfirmTitle = titled(20, "Gold"),
    ConfirmWarning = { Color = "Alarm" },
    ConfirmHint = { Color = "TextSoft" },
    Search = { Color = "SearchHint", Shadow = DARK_SHADOW },
    SearchText = { Color = "Text", Shadow = DARK_SHADOW },
    Price = { Color = "Text" },
    PriceUnaffordable = { Color = "Alarm" },
    VendorName = { Color = "Text", Shadow = false },
    Stack = { Shadow = DARK_SHADOW },
    ControlText = { Color = "Text" },
    ControlMuted = { Color = "Muted" },
    ControlHelp = { Color = "Muted" },
    Button = { Color = "Text", Shadow = DARK_SHADOW },
    ButtonPrimary = { Color = "Text", Shadow = DARK_SHADOW },
    ButtonDanger = { Color = "Text", Shadow = DARK_SHADOW },
    Link = { Color = "Lavender" },
    LinkHover = { Color = "NeonLight" },
    MenuItem = { Color = "Text" },
    MenuItemSelected = { Color = "Gold" },
    DialogTitle = titled(20, "Gold"),
    DialogText = { Color = "TextSoft" },
    TopTab = cut(15, "Muted", false),
    TopTabHover = cut(15, "TextSoft", false),
    TopTabSelected = cut(15, "Gold", false),
    SettingsBrand = titled(24, "Text"),
    SettingsNavGroup = cut(14, "Gold", false),
    SettingsNav = { Color = "TextSoft" },
    SettingsNavHover = { Color = "Text" },
    SettingsNavSelected = { Color = "Text" },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = titled(27, "Text"),
    SettingsDescription = { Color = "TextSoft" },
    SettingsSection = cut(15, "Gold", false),
    SettingsSectionNote = { Color = "Muted" },
    SettingsLabel = { Color = "Text" },
    SettingsText = { Color = "TextSoft" },
    SettingsLink = { Color = "Lavender" },
    CurrencyCapped = { Color = "Capped" },
    CurrencyNone = { Color = "Muted" },
    CurrencyName = { Color = "Text" },
    CurrencyGain = { Color = "Gain" },
    CurrencyLoss = { Color = "Muted" },
    CurrencyMore = { Color = "TextSoft" },
  },

  Layout = {
    -- The title starts past the emblem (a full bag) and the corner bracket (a small one).
    TitleInset = 16,
  },

  Motion = {
    -- The jackpot engine overlays the panel, so the plain slide under it is quick; sections settle into place hard.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.36, Stagger = 0.035 },
    Ease = { Cascade = "outCubic" },
    Rise = 10,
  },

  Panel = {
    Fill = iron(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "BLEND" },
    Edge = false,
    DropGlow = { Color = "Gold", Alpha = 0.14, BlendMode = "ADD" },
    Ornaments = {
      -- A full bag: the girder down its inner side over its edge, its neon tube buzzing; the marquee rail inside its top,
      -- its bulbs chasing; the hazard rail along its bottom; by the title the gold coin emblem, a gold glow pulsing behind.
      { Texture = "GoblinFrame", Point = "INNER", Width = 32, Tile = 128, X = -16, SubLevel = 2, Sizes = "Full" },
      { Texture = "GoblinNeonSide", Point = "INNER", Width = 32, Tile = 128, X = -16, Color = "Neon", Alpha = 0.9,
        BlendMode = "ADD", SubLevel = 3, Sizes = "Full", Motion = { Flicker = { Low = 0.55, Speed = 11 } } },
      { Texture = "GoblinTop", Point = "TOP", Height = 32, Tile = 128, SubLevel = 3, Sizes = "Full" },
      bulbs("GoblinBulbsTop", TOP_FULL, 0.12, 0.95),
      bulbs("GoblinBulbsTopB", TOP_FULL, 0.95, 0.12),
      { Texture = "GoblinBase", Point = "BOTTOM", Height = 16, Tile = 128, SubLevel = 3, Sizes = "Full" },
      { Texture = "GoblinGlow", Point = "TOPINNER", Width = 96, Height = 96, X = -48, Y = -16, Color = "Gold",
        Alpha = 0.6, BlendMode = "ADD", SubLevel = 4, Sizes = "Full", Motion = { Pulse = { 0.15, 0.4 }, Period = 3 } },
      { Texture = "GoblinCrest", Point = "TOPINNER", Width = 62, Height = 62, X = -31, Y = 1, SubLevel = 6,
        Sizes = "Full" },
      -- In the feather: the neon rocket sign held out from the girder, flickering; a teetering stack of gold coins
      -- glinting; a crate of dynamite at the foot, its fuse sparking.
      { Texture = "GoblinGlow", Point = "TOPINNER", Width = 150, Height = 150, X = -140, Y = 70, Color = "Neon",
        Alpha = 0.35, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full",
        Motion = { Flicker = { Low = 0.4, Speed = 9 } } },
      { Texture = "GoblinSign", Point = "TOPINNER", Width = 96, Height = 96, X = -108, Y = 104, Layer = "BACKGROUND",
        SubLevel = 6, Sizes = "Full" },
      { Texture = "GoblinSignGlow", Point = "TOPINNER", Width = 96, Height = 96, X = -108, Y = 104, Color = "Neon",
        BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 7, Sizes = "Full",
        Motion = { Flicker = { Low = 0.3, Speed = 9 } } },
      { Texture = "GoblinGlow", Point = "BOTTOMINNER", Width = 110, Height = 110, X = -110, Y = 0, Color = "Gold",
        Alpha = 0.6, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full",
        Motion = { Pulse = { 0.1, 0.24 }, Period = 3.6 } },
      { Texture = "GoblinCoins", Point = "BOTTOMINNER", Width = 40, Height = 80, X = -50, Y = -6, Layer = "ARTWORK",
        SubLevel = 1, Sizes = "Full" },
      { Texture = "GoblinCoinsGlint", Point = "BOTTOMINNER", Width = 40, Height = 80, X = -50, Y = -6, Color = "GoldLight",
        BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 2, Sizes = "Full",
        Motion = { Pulse = { 0, 1 }, Period = 2.2, Delay = 0.4 } },
      { Texture = "GoblinCrate", Point = "BOTTOMINNER", Width = 64, Height = 64, X = -112, Y = -4, Layer = "ARTWORK",
        SubLevel = 1, Sizes = "Full" },
      { Texture = "GoblinFuse", Point = "BOTTOMINNER", Width = 64, Height = 64, X = -112, Y = -4, Color = "Spark",
        BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 2, Sizes = "Full",
        Motion = { Flicker = { Low = 0.35, Speed = 14 } } },
      -- A bracket where the girder meets the bottom rail.
      { Texture = "GoblinCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 5,
        Sizes = "Full" },
      -- A small bag: the girder down both sides (the outer side its own art, lit from the top left), their tubes
      -- buzzing; the marquee rail along its top, chasing; the hazard rail along its bottom; a solid bracket at each
      -- corner over the ends.
      { Texture = "GoblinFrame", Point = "INNER", Width = 32, Tile = 128, X = -16, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "GoblinNeonSide", Point = "INNER", Width = 32, Tile = 128, X = -16, Start = 20, End = 20,
        Color = "Neon", Alpha = 0.9, BlendMode = "ADD", SubLevel = 3, Sizes = "Small",
        Motion = { Flicker = { Low = 0.55, Speed = 11 } } },
      { Texture = "GoblinFrameOuter", Point = "OUTER", Width = 32, Tile = 128, X = -16, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "GoblinNeonSideOuter", Point = "OUTER", Width = 32, Tile = 128, X = -16, Start = 20, End = 20,
        Color = "Neon", Alpha = 0.9, BlendMode = "ADD", SubLevel = 3, Sizes = "Small",
        Motion = { Flicker = { Low = 0.55, Speed = 11 } } },
      { Texture = "GoblinTop", Point = "TOP", Height = 32, Tile = 128, Y = -8, Start = 20, End = 20, SubLevel = 3,
        Sizes = "Small" },
      bulbs("GoblinBulbsTop", TOP_SMALL, 0.12, 0.95),
      bulbs("GoblinBulbsTopB", TOP_SMALL, 0.95, 0.12),
      { Texture = "GoblinBase", Point = "BOTTOM", Height = 16, Tile = 128, Y = 4, Start = 20, End = 20,
        SubLevel = 3, Sizes = "Small" },
      { Texture = "GoblinCornerTL", Point = "TOPINNER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 5,
        Sizes = "Small" },
      { Texture = "GoblinCornerTR", Point = "TOPOUTER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 5,
        Sizes = "Small" },
      { Texture = "GoblinCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 5,
        Sizes = "Small" },
      { Texture = "GoblinCornerBR", Point = "BOTTOMOUTER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 5,
        Sizes = "Small" },
    },
    -- Gold glints and welding sparks drifting down the feather on a breeze, out into the world, a few behind the items, a
    -- gust now and then (BetterBags' NextSnow: flakes only fall, so the sparks drift down, slowly). Appearance >
    -- Animation > Snow, Leaves and Stars turns them off.
    Snow = {
      Flakes = {
        { Where = "Feather", Texture = "GoblinGlint", Count = 8, Size = { 7, 13 }, Fall = { 6, 14 }, Drift = 10,
          Wobble = { 6, 0.4 }, Alpha = { 0.4, 0.85 }, Colors = { "Gold", "GoldLight" }, BlendMode = "ADD" },
        { Where = "Feather", Texture = "GoblinEmber", Count = 10, Size = { 3, 6 }, Fall = { 10, 24 }, Drift = 16,
          Wobble = { 5, 0.6 }, Alpha = { 0.35, 0.8 }, Colors = { "Spark", "Bulb" }, BlendMode = "ADD" },
        { Where = "Feather", Texture = "GoblinMote", Count = 4, Size = { 3, 6 }, Fall = { 4, 9 }, Drift = 6,
          Wobble = { 5, 0.35 }, Alpha = { 0.25, 0.55 }, Colors = { "Neon", "NeonLight" }, BlendMode = "ADD" },
        { Where = "Body", Texture = "GoblinGlint", Count = 3, Size = { 6, 10 }, Fall = { 5, 10 }, Drift = 6,
          Wobble = { 5, 0.3 }, Alpha = { 0.1, 0.22 }, Colors = { "Gold" }, BlendMode = "ADD" },
        { Where = "Body", Texture = "GoblinEmber", Count = 4, Size = { 3, 5 }, Fall = { 6, 12 }, Drift = 6,
          Wobble = { 5, 0.3 }, Alpha = { 0.08, 0.18 }, Colors = { "Spark" }, BlendMode = "ADD" },
      },
      Gusts = { Every = 16, Time = 2.4, Strength = 56 },
    },
    -- Opening (a one-armed bandit hits the jackpot and pays the bag out of its tray in a shower of coins) and closing (a
    -- goblin rocket blows it up and gold coins rain down): this addon's Jackpot, themes/next/Jackpot.lua.
    Jackpot = {
      Open = {
        Reveal = { 0.8, 0.95 },
        Away = { 0.95, 1.08 },
        Margin = 40,
        Cabinet = { Texture = "GoblinSlot", Bulbs = "GoblinSlotBulbs", BulbsB = "GoblinSlotBulbsB", Color = "White",
          BulbColor = "Cream", Size = 200, MaxShare = 0.6, Window = { 0.14, 0.34, 0.72, 0.58 },
          Tray = { 0.26, 0.80, 0.62, 0.88 }, In = { 0, 0.14 }, Out = { 0.62, 0.8 } },
        Lever = { Texture = "GoblinLever", Color = "White", Pivot = { 0.92, 0.52 }, Hub = { 0.5, 0.9 }, Tall = 0.55,
          Time = { 0.03, 0.24 }, Swing = 60 },
        Reels = { Texture = "GoblinReel", Blur = "GoblinReelBlur", Color = "White", Gap = 0.02, Symbols = 8,
          Jackpot = 1, Time = { 0, 0.44 }, Stops = { 0.24, 0.34, 0.44 }, Speed = 24, Bounce = 0.3 },
        Jackpot = { Time = { 0.44, 0.62 }, Flash = "GoblinFlash", Color = "Gold", Alpha = 0.9, Shake = 5, Hop = 0.06,
          Glint = "GoblinSpark", GlintColor = "Cream", Glints = 14, GlintSize = { 14, 26 } },
        Coins = { Texture = "GoblinCoin", Frames = 4, Color = "White", Count = 28, Size = { 16, 26 },
          Life = { 1.0, 1.4 }, Speed = { 700, 1100 }, Gravity = 2600, Spin = 12 },
        Payout = { Texture = "GoblinBody", Color = "White", Tile = 256, Time = { 0.47, 0.8 }, Overshoot = 0.04 },
      },
      Close = {
        Hide = 0.3,
        Vanish = { 0.12, 0.3 },
        Margin = 40,
        Body = { Texture = "GoblinBody", Color = "White", Tile = 256, In = { 0, 0.12 }, Cell = 56, Jitter = 0.3 },
        Rocket = { Texture = "GoblinRocket", Flame = "GoblinFlame", Color = "White", FlameColor = "Hazard", Size = 110,
          MaxShare = 0.5, Nose = 0.04, Tail = 0.84, Time = { 0.04, 0.36 }, Wobble = 10 },
        Blast = { Flash = "GoblinFlash", Ring = "GoblinRing", Color = "Cream", RingColor = "Gold", Time = { 0.36, 0.6 },
          Size = 1.0, Shake = 6 },
        Debris = { Fly = { 200, 420 }, Spin = 540, Gravity = 1500, Life = { 0.35, 0.55 } },
        Rain = { Texture = "GoblinCoin", Frames = 4, Color = "White", Glint = "GoblinSpark", GlintColor = "Cream",
          Count = 30, Size = { 16, 26 }, Time = { 0.5, 1.2 }, Gravity = 2400, Bounce = 0.15, Settle = 0.3 },
        Smoke = { Texture = "GoblinSmoke", Colors = { "Iron", "Plate" }, Alpha = 0.7, Count = 24, Size = { 50, 110 },
          Life = 0.7, Rise = 60, Drift = 70, Growth = 1.8 },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "Gold", Alpha = 0.14, X = 24, Y = 14, BlendMode = "ADD" },
    -- A thin gold line out of the window, and a glint gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Gold", BlendMode = "BLEND",
      Glow = { { 0, 0.9 }, { 2, 0.25 }, { -2, 0.25 } } },
    Spark = { Texture = "GoblinGlint", Size = 22, Growth = 8, Color = "GoldLight", BlendMode = "ADD" },
    Cloud = false,
    Buttons = { Color = "Text", HoverColor = "NeonLight", ArtColor = "Art", ArtHoverColor = "White" },
  },

  Search = {
    Edge = { Color = "Gold", Size = 1, Idle = 0.3, Hover = 0.55, Focus = 0.9 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "NeonLight" },
  },

  Sections = {
    Line = { Color = "Gold", From = 0.5, To = 0, Size = 1 },
    Highlight = { Color = "Bulb", From = 0.07, To = 0 },
  },

  Tabs = {
    Fill = { Texture = "GoblinTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "GoblinTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Neon", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Gold", Inner = 0.1, Outer = 0.5, Size = 1 },
  },

  -- Gold glints, marquee light and a little neon.
  Sparkles = {
    Texture = "GoblinEmber",
    BlendMode = "ADD",
    Colors = { "Gold", "GoldLight", "Bulb", "NeonLight" },
    TwinkleSpeed = 4,
    TwinkleDepth = 0.5,
    Shrink = 0.3,
  },

  Chain = { Color = "Gold", BeadColor = "GoldLight", KnotColor = "Neon" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.45 } },

  Dock = {
    Card = iron(),
    Glow = { Color = "Gold" },
  },

  Currency = {
    Bar = { Track = { Color = "Text", Alpha = 0.15 }, Fill = { Color = "Gold", Alpha = 0.8 },
      Capped = { Color = "Bilge" } },
    Hover = { Color = "Text", Alpha = 0.06 },
    Drop = { Color = "Gold", Alpha = 0.4 },
    Slot = { Color = "Text" },
    Tracker = {
      Fill = iron(),
      Edge = { Color = "Brass", Alpha = 0.7 },
    },
  },

  Settings = {
    Fill = iron(),
    Wash = false,
    Edge = { Color = "Brass", Alpha = 0.7 },
    Sidebar = { Fill = { Color = "Text", Alpha = 0.05 }, Line = { Color = "Brass", Alpha = 0.6 } },
    Brand = { IconColor = "Gold", Line = { Color = "Gold", Alpha = 0.5 } },
    Search = { IconColor = "Text" },
    Back = { IconColor = "Text" },
    Nav = {
      Indicator = { Color = "Neon" },
      SelectedFill = { Color = "BilgeDeep", Alpha = 0.45 },
      HoverFill = { Color = "Text", Alpha = 0.06 },
    },
    Header = { Close = { Color = "Text", HoverColor = "NeonLight" } },
    Content = {
      Card = { Color = "Text", Alpha = 0.04 },
      Divider = { Color = "Text", Alpha = 0.14 },
      Hover = { Color = "Text", Alpha = 0.06 },
    },
    Footer = { Line = { Color = "Brass", Alpha = 0.6 } },
    Cards = {
      Fill = { Color = "Text", Alpha = 0.04 }, HoverFill = { Color = "Text", Alpha = 0.09 },
      Edge = { Color = "Text", Alpha = 0.28 }, SelectedEdge = { Color = "Gold", Alpha = 0.9 },
    },
    Categories = {
      Indicator = { Color = "Neon" },
      SelectedFill = { Color = "BilgeDeep", Alpha = 0.45 },
      HoverFill = { Color = "Text", Alpha = 0.06 },
    },
    BagCategories = {
      Fill = { Color = "Text", Alpha = 0.04 },
      HoverFill = { Color = "Text", Alpha = 0.06 },
    },
  },

  Controls = {
    ScrollBar = {
      Track = { Color = "Text", Alpha = 0.08 }, Thumb = { Color = "Brass", Alpha = 0.8 },
      ThumbHover = { Color = "Gold", Alpha = 0.9 }, ThumbDrag = { Color = "Neon", Alpha = 0.9 },
    },
    Toggle = {
      On = { Color = "BilgeDeep", Alpha = 0.95 }, Edge = { Color = "Brass", Alpha = 0.7 },
      Knob = { Color = "Text" }, KnobOn = { Color = "Gold" }, Hover = { Color = "Text", Alpha = 0.07 },
    },
    Button = {
      Plain = {
        Fill = plate("GoblinButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plate("GoblinButtonPlain", "White"),
        PressedFill = plate("GoblinButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("GoblinButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plate("GoblinButton", "White"),
        PressedFill = plate("GoblinButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("GoblinButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plate("GoblinButtonDanger", "White"),
        PressedFill = plate("GoblinButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "StoneLight" } },
    Slider = { Fill = { Color = "Gold" }, Thumb = { Color = "Brass" }, ThumbHover = { Color = "White" } },
    Dropdown = { Edge = { Color = "StoneLight" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = iron(),
      Edge = { Color = "Brass", Alpha = 0.7 },
      HoverFill = { Color = "BilgeDeep", Alpha = 0.45 },
      Check = { Color = "Gold" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Neon" }, Line = { Color = "Brass", Alpha = 0.6 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "Bulb", Alpha = 0.12 },
    },
    Dialog = {
      Card = iron(),
      Edge = { Color = "Brass", Alpha = 0.7 },
    },
  },

  Vendor = {
    Highlight = { 1, 0.84, 0.5, 0.1 },
    CardFill = { 0.98, 0.93, 0.78, 0.04 },
    CardHover = { 0.98, 0.93, 0.78, 0.08 },
  },

  -- Item buttons set into the iron: the icon cropped, a dark edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.025, 0.028, 0.028, 0.92 }, BorderColor = { 0.86, 0.66, 0.3, 0.85 }, EdgeSize = 1 },
    Highlight = { Color = { 1, 0.84, 0.5, 0.18 } },
    Pushed = { Color = { 1, 0.84, 0.5, 0.3 } },
  },
})
