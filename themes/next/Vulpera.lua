local _, ns = ...

-- Races - Vulpera, for BetterBags Next: a caravan camp at dusk on the dunes. Per the Warcraft wiki (warcraft.wiki.gg, read
-- 2026-11-21): of the Vulpera, "a race of nomadic fox people that inhabit the deserts of Vol'dun on Zandalar"; "they
-- travel across the dunes in caravans and survive by scavenging and trading"; "Home is where the wagon is"; "One broken
-- wheel stops the caravan"; "alpacas as draft animals that pull their caravans through the desert"; "Their appearance
-- seems to mainly be based on the fennec fox"; "Their long, fluffy tails were added in a later build of the Battle for
-- Azeroth alpha"; "they have learned to take anything that looks even remotely useful and be creative using what they
-- have"; "Their scavenging often takes the form of looting artifacts and treasure from ancient ruins"; "Vulpera use
-- hyenas as mounts"; "buzzards as flight master mounts"; "Vol'dunshine is a type of vulpera-made desert hooch brewed
-- during desert travel and stored in dried gourds." Of the playable race, the racial traits "Make Camp" ("Set your camp
-- location outdoors.") and "Alpaca Saddlebags". Of Vol'dun: "Previously a vibrant and lush jungle, Vol'dun is now a
-- virtually uninhabitable, vast sea of dunes"; "Dunes of sand, salt flats, and bone breaking rocky terrain stretch from
-- coast to coast"; "The sand-bleached bones of giant beasts litter the land"; "caverns and oasis tucked away from the
-- unrelenting sun". Of the Vulpera Hideaway: "nestled in the cliffs of eastern Vol'dun". The pages read do not mention
-- tents, sandstorms, patched or stitched cloth, how wagons look, or any cloth or wagon colour: the tent canopy, the
-- patched canvas, its stitching and simple marks (stripes, dots, small stars), the palette, the emblem (a fennec's head
-- with great ears over a wagon wheel, in a brass ring) and both animations are this theme's own. No game crest, model or
-- art is copied; no real people's textile patterns, motifs or sacred symbols are copied; the canvas is always stretched
-- taut on poles and cords (nothing hangs, no tassels); no skulls.
--   At rest: the bag is the inside of a patched tent canopy at dusk (a quiet patchwork of dark dyed canvas, plum, indigo,
--     a dark rust and a dark teal, joined by fine running stitches, dark enough for pale text); down the inner side a
--     sun-bleached wooden tent pole with brass bands and cord wound round it, the canvas's hem laced to it through brass
--     grommets; along the top a wooden ridge pole and a taut band of patched canvas laced up to it, its grommets
--     glinting; along the bottom the wagon's running board, worn planks with brass studs; at the corners lashed timber
--     joints with brass caps, a turquoise bead, a small bell, a ring, each its own. By the title the theme's own emblem,
--     warm lantern light pulsing behind it. In the feather a thin crescent moon and a few stars, a buzzard gliding, and
--     at the foot a small caravan (a wagon and an alpaca) on a dune at dusk, its lantern glowing; grains of sand and
--     specks of dust drifting down the feather (and a few faintly behind the items) on a dry desert wind that gusts now
--     and then. Tabs of patched canvas with a stitched edge, the chosen one saffron-dyed with a brass line and a
--     turquoise bead; buttons of brass, canvas, and rust for danger.
--   Opening and closing (this addon's ns.Caravan, Caravan.lua): a caravan wagon rolls in and the window unfurls like a
--     tent canopy; closing, a sandstorm sweeps it away while a fox tail flicks out of frame.
--   Display text in Berkshire Swash (titles; Astigmatic) and Cabin Condensed (sections, tabs; the Cabin Project
--     Authors), fonts/vulpera, both SIL Open Font License, Latin alphabets only, so other locales draw the client's
--     font; text cream, every line with a dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_vulpera.py's; ornaments are drawn for a bag whose inner side is on the left
-- (the backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "Vulpera\\"
local FONTS = ns.FONTS .. "vulpera\\"
-- The locales whose alphabets both fonts cover (Latin; each checked with a character map reader for every accented
-- letter of the eight, French's oe ligature included).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in Berkshire Swash (a caravan's painted sign, for large text) or Cabin Condensed (readable, for smaller text).
local function titled(size, color, shadow)
  return { File = FONTS .. "BerkshireSwash-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

local function cut(size, color, shadow)
  return { File = FONTS .. "CabinCondensed-SemiBold.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (brass, canvas, rust), in three pieces whatever its width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- The patched canopy, tiled at its own size, for every surface.
local function canvas()
  return { Texture = "VulperaBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

local TOP_FULL = { Point = "TOP", Height = 32, Tile = 128, SubLevel = 4, Sizes = "Full" }
local TOP_SMALL = { Point = "TOP", Height = 32, Tile = 128, Y = -8, Start = 12, End = 12, SubLevel = 4, Sizes = "Small" }

-- The top band's brass grommets glinting in the lantern light, slowly. Pulse is an Alpha animation from its first value to
-- its second and back (BetterBags next/ornaments.lua, setProto:move, BOUNCE).
local function grommets(point)
  local piece = { Texture = "VulperaGrommets", Color = "Lantern", BlendMode = "ADD",
    Motion = { Pulse = { 0.2, 0.7 }, Period = 3.4 } }
  for k, v in pairs(point) do
    piece[k] = v
  end
  return piece
end

ns.RegisterNextTheme({
  Name = "RacesVulpera",
  DisplayName = "Races - Vulpera",
  Description = "A vulpera caravan camp at dusk, patched canvas, sun-bleached wood, brass and lantern light: a wagon rolls "
    .. "in and the bag unfurls like a tent canopy; closing, a sandstorm sweeps it away as a fox tail flicks out of frame.",

  Palette = {
    Body = { 0.10, 0.07, 0.11, 1 },
    CanvasLight = { 0.86, 0.74, 0.56, 1 },
    CanvasShade = { 0.03, 0.02, 0.035, 1 },
    -- A faint wash of lantern light over the top of the body, blended.
    Wash = { 1, 0.80, 0.46, 0.05 },
    Feather = { 0.05, 0.035, 0.06, 0.9 },
    -- The theme's own: the dusk canvas, sun-faded canvas, sand and dune, rust, saffron, indigo and its deep shade, a
    -- scavenged turquoise, weathered wood and its deep brown, brass, lantern light, fennec fur, cream.
    Dusk = { 0.10, 0.07, 0.11, 1 },
    Canvas = { 0.86, 0.74, 0.56, 1 },
    Sand = { 0.93, 0.78, 0.52, 1 },
    Dune = { 0.80, 0.55, 0.30, 1 },
    Rust = { 0.72, 0.30, 0.16, 1 },
    Saffron = { 0.96, 0.68, 0.18, 1 },
    Indigo = { 0.24, 0.26, 0.56, 1 },
    IndigoDeep = { 0.14, 0.12, 0.30, 1 },
    Teal = { 0.18, 0.56, 0.58, 1 },
    TealLight = { 0.46, 0.80, 0.78, 1 },
    Wood = { 0.46, 0.30, 0.18, 1 },
    WoodDeep = { 0.22, 0.13, 0.08, 1 },
    Brass = { 0.88, 0.70, 0.36, 1 },
    Lantern = { 1, 0.80, 0.46, 1 },
    Fur = { 0.90, 0.64, 0.38, 1 },
    Cream = { 0.98, 0.93, 0.82, 1 },
    White = { 1, 1, 1, 1 },
    -- Brass where Default is gold, a turquoise bead where it is lavender.
    Gold = { 0.95, 0.74, 0.36, 1 },
    GoldLight = { 1, 0.88, 0.58, 1 },
    GoldDeep = { 0.55, 0.36, 0.14, 1 },
    Lavender = { 0.46, 0.80, 0.78, 1 },
    Text = { 0.98, 0.93, 0.82, 1 },
    TextSoft = { 0.88, 0.82, 0.72, 1 },
    Muted = { 0.66, 0.60, 0.58, 1 },
    Alarm = { 1, 0.50, 0.38, 1 },
    SearchHint = { 0.70, 0.64, 0.62, 1 },
    Shadow = { 0.02, 0.01, 0.02, 0.9 },
    Tab = { 0.12, 0.08, 0.13, 0.95 },
    TabSelected = { 0.62, 0.36, 0.12, 0.97 },
    Card = { 0.09, 0.065, 0.10, 0.98 },
    Scrim = { 0.02, 0.01, 0.02, 0.5 },
    SearchFill = { 0.06, 0.04, 0.07, 0.95 },
    SearchFillFocus = { 0.09, 0.065, 0.10, 0.97 },
    ButtonIcon = { 0.98, 0.93, 0.82, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 1, 0.80, 0.46, 1 },
    Warbank = { 0.18, 0.56, 0.58, 1 },
    WarbankWash = { 0.08, 0.26, 0.28, 0.18 },
    Guild = { 0.96, 0.68, 0.18, 1 },
    GuildWash = { 0.36, 0.22, 0.06, 0.18 },
    ControlFill = { 0.06, 0.04, 0.07, 1 },
    ControlHover = { 0.10, 0.07, 0.11, 1 },
    ControlPressed = { 0.04, 0.03, 0.05, 1 },
    Track = { 0.28, 0.22, 0.27, 1 },
    Danger = { 0.70, 0.20, 0.14, 1 },
    Emerald = { 0.18, 0.56, 0.58, 1 },
    Sidebar = { 0.98, 0.93, 0.82, 0.05 },
    Gain = { 0.48, 0.86, 0.66, 1 },
    Capped = { 1, 0.50, 0.38, 1 },
    Unaffordable = { 1, 0.50, 0.38, 1 },
  },

  Textures = {
    VulperaBody = ART .. "body.png",
    VulperaFrame = ART .. "frame.png",
    VulperaFrameOuter = ART .. "frame_outer.png",
    VulperaTop = ART .. "top.png",
    VulperaGrommets = ART .. "grommets.png",
    VulperaBase = ART .. "base.png",
    VulperaCrest = ART .. "crest.png",
    VulperaGlow = ART .. "glow.png",
    VulperaCaravan = ART .. "caravan.png",
    VulperaLanternGlow = ART .. "lantern_glow.png",
    VulperaBuzzard = ART .. "buzzard.png",
    VulperaMoon = ART .. "moon.png",
    VulperaMote = ART .. "mote.png",
    VulperaGlint = ART .. "glint.png",
    VulperaEmber = ART .. "ember.png",
    VulperaFlake = ART .. "flake.png",
    VulperaGrain = ART .. "grain.png",
    VulperaStreak = ART .. "streak.png",
    VulperaCornerTL = ART .. "corner_tl.png",
    VulperaCornerTR = ART .. "corner_tr.png",
    VulperaCornerBL = ART .. "corner_bl.png",
    VulperaCornerBR = ART .. "corner_br.png",
    VulperaTab = ART .. "tab.png",
    VulperaTabSelected = ART .. "tab_selected.png",
    VulperaButton = ART .. "button.png",
    VulperaButtonPlain = ART .. "button_plain.png",
    VulperaButtonDanger = ART .. "button_danger.png",
    VulperaEdge = ART .. "edge.png",
    VulperaLine = ART .. "line.png",
    -- The caravan engine's art (opening and closing).
    VulperaWagon = ART .. "wagon.png",
    VulperaWheel = ART .. "wheel.png",
    VulperaAlpaca = ART .. "alpaca.png",
    VulperaRoll = ART .. "roll.png",
    VulperaPole = ART .. "pole.png",
    VulperaPoleCap = ART .. "pole_cap.png",
    VulperaCord = ART .. "cord.png",
    VulperaDust = ART .. "dust.png",
    VulperaStorm = ART .. "storm.png",
    VulperaTail = ART .. "tail.png",
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = titled(24, "Text"),
    Section = cut(14, "Text"),
    SectionRecent = cut(14, "Gold"),
    SectionFree = cut(13, "Muted"),
    Count = { Color = "Muted" },
    Tab = cut(13, "Text"),
    TabSelected = cut(13, "Cream"),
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
    LinkHover = { Color = "Cream" },
    MenuItem = { Color = "Text" },
    MenuItemSelected = { Color = "Gold" },
    DialogTitle = titled(20, "Gold"),
    DialogText = { Color = "TextSoft" },
    TopTab = cut(14, "Muted", false),
    TopTabHover = cut(14, "TextSoft", false),
    TopTabSelected = cut(14, "Gold", false),
    SettingsBrand = titled(24, "Text"),
    SettingsNavGroup = cut(13, "Gold", false),
    SettingsNav = { Color = "TextSoft" },
    SettingsNavHover = { Color = "Text" },
    SettingsNavSelected = { Color = "Text" },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = titled(27, "Text"),
    SettingsDescription = { Color = "TextSoft" },
    SettingsSection = cut(14, "Gold", false),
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
    -- The title starts past the emblem (a full bag) and the corner joint (a small one).
    TitleInset = 16,
  },

  Motion = {
    -- The caravan engine overlays the panel, so the plain slide under it is quick; sections settle into place softly.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.4, Stagger = 0.035 },
    Ease = { Cascade = "outCubic" },
    Rise = 10,
  },

  Panel = {
    Fill = canvas(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "BLEND" },
    Edge = false,
    DropGlow = { Color = "Lantern", Alpha = 0.16, BlendMode = "ADD" },
    Ornaments = {
      -- A full bag: the tent pole down its inner side over its edge, the canvas laced to it; the ridge pole and the
      -- canopy's top band inside its top, its grommets glinting; the running board along its bottom; by the title the
      -- emblem, lantern light pulsing behind it.
      { Texture = "VulperaFrame", Point = "INNER", Width = 32, Tile = 128, X = -16, SubLevel = 2, Sizes = "Full" },
      { Texture = "VulperaTop", Point = "TOP", Height = 32, Tile = 128, SubLevel = 3, Sizes = "Full" },
      grommets(TOP_FULL),
      { Texture = "VulperaBase", Point = "BOTTOM", Height = 16, Tile = 128, SubLevel = 3, Sizes = "Full" },
      { Texture = "VulperaGlow", Point = "TOPINNER", Width = 96, Height = 96, X = -48, Y = -16, Color = "Lantern",
        BlendMode = "ADD", SubLevel = 4, Sizes = "Full", Motion = { Pulse = { 0.2, 0.5 }, Period = 3.2 } },
      { Texture = "VulperaCrest", Point = "TOPINNER", Width = 62, Height = 62, X = -31, Y = 1, SubLevel = 6,
        Sizes = "Full" },
      -- In the feather: a thin crescent moon and a few stars, faint (its crescent 36 out from the inner edge and 56 to 75
      -- down, between the title's ribbon and the tabs, which start at ContentTop, 110); a buzzard gliding high above the caravan, rising and falling (Bob moves a piece up that far
      -- and back every Period, a Translation animation, BOUNCE; a bottom corner's Y is down too, so up is negative); at
      -- the foot the caravan on its dune, its lantern pulsing.
      { Texture = "VulperaMoon", Point = "TOPINNER", Width = 96, Height = 96, X = -102, Y = 40, Color = "Cream",
        Alpha = 0.55, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full" },
      -- The buzzard's art spans x 8 to 120 of its 128, so drawn 72 wide at X -100 it soars 96 to 32 out.
      { Texture = "VulperaBuzzard", Point = "BOTTOMINNER", Width = 72, Height = 72, X = -100, Y = -150,
        Layer = "BACKGROUND", SubLevel = 6, Sizes = "Full", Motion = { Bob = 6, Period = 6.5 } },
      -- The caravan's art spans x 10 to 112 of its 128 (the dune fades out past them), so drawn 110 wide at X -118 it
      -- stands 109 to 22 out from the inner edge, clear of the corner joint (20 out at most).
      { Texture = "VulperaCaravan", Point = "BOTTOMINNER", Width = 110, Height = 110, X = -118, Y = 2,
        Layer = "ARTWORK", SubLevel = 1, Sizes = "Full" },
      { Texture = "VulperaLanternGlow", Point = "BOTTOMINNER", Width = 110, Height = 110, X = -118, Y = 2,
        Color = "Lantern", BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 2, Sizes = "Full",
        Motion = { Pulse = { 0.4, 1 }, Period = 2.6 } },
      -- A lashed joint where the pole meets the running board.
      { Texture = "VulperaCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -24, Y = 10, SubLevel = 5,
        Sizes = "Full" },
      -- A small bag: the pole down both sides (the outer side its own art, lit from the top left); the canopy's top band
      -- along its top, its grommets glinting; the running board along its bottom; a lashed joint at each corner over
      -- the ends.
      { Texture = "VulperaFrame", Point = "INNER", Width = 32, Tile = 128, X = -16, Start = 12, End = 12,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "VulperaFrameOuter", Point = "OUTER", Width = 32, Tile = 128, X = -16, Start = 12, End = 12,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "VulperaTop", Point = "TOP", Height = 32, Tile = 128, Y = -8, Start = 12, End = 12, SubLevel = 3,
        Sizes = "Small" },
      grommets(TOP_SMALL),
      { Texture = "VulperaBase", Point = "BOTTOM", Height = 16, Tile = 128, Y = 4, Start = 12, End = 12,
        SubLevel = 3, Sizes = "Small" },
      { Texture = "VulperaCornerTL", Point = "TOPINNER", Width = 44, Height = 44, X = -24, Y = -14, SubLevel = 5,
        Sizes = "Small" },
      { Texture = "VulperaCornerTR", Point = "TOPOUTER", Width = 44, Height = 44, X = -24, Y = -14, SubLevel = 5,
        Sizes = "Small" },
      { Texture = "VulperaCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -24, Y = 12, SubLevel = 5,
        Sizes = "Small" },
      { Texture = "VulperaCornerBR", Point = "BOTTOMOUTER", Width = 44, Height = 44, X = -24, Y = 12, SubLevel = 5,
        Sizes = "Small" },
    },
    -- A dry desert wind over the dunes: grains of sand and specks of dust drifting down the feather, out into the world,
    -- a few faintly behind the items; gusts now and then, streaks of blowing sand sweeping across ahead of them
    -- (BetterBags' NextSnow: flakes only fall). Appearance > Animation > Snow, Leaves and Stars turns them off.
    Snow = {
      Flakes = {
        { Where = "Feather", Texture = "VulperaGrain", Count = 7, Size = { 5, 8 }, Fall = { 10, 20 }, Drift = 26,
          Wobble = { 5, 0.5 }, Spin = 90, Alpha = { 0.6, 0.9 }, Colors = { "White" } },
        { Where = "Feather", Texture = "VulperaFlake", Count = 10, Size = { 4, 8 }, Fall = { 5, 12 }, Drift = 20,
          Wobble = { 6, 0.4 }, Spin = 60, Alpha = { 0.3, 0.7 }, Colors = { "Sand", "Canvas" } },
        { Where = "Feather", Texture = "VulperaMote", Count = 4, Size = { 6, 10 }, Fall = { 3, 7 }, Drift = 10,
          Wobble = { 5, 0.3 }, Alpha = { 0.3, 0.6 }, Colors = { "Lantern" }, BlendMode = "ADD" },
        { Where = "Body", Texture = "VulperaFlake", Count = 5, Size = { 3, 6 }, Fall = { 4, 9 }, Drift = 12,
          Wobble = { 5, 0.3 }, Spin = 40, Alpha = { 0.06, 0.14 }, Colors = { "Sand" }, BlendMode = "ADD" },
        { Where = "Body", Texture = "VulperaGrain", Count = 2, Size = { 4, 6 }, Fall = { 5, 9 }, Drift = 10,
          Wobble = { 4, 0.3 }, Spin = 40, Alpha = { 0.08, 0.16 }, Colors = { "White" } },
      },
      Gusts = { Every = 11, Time = 2.2, Strength = 80,
        Streaks = { Texture = "VulperaStreak", Count = 6, Length = { 120, 240 }, Thickness = { 2, 4 }, Alpha = 0.16,
          Color = "Sand", BlendMode = "ADD", Tilt = 3 } },
    },
    -- Opening (a caravan wagon rolls in and the window unfurls like a tent canopy) and closing (a sandstorm sweeps it
    -- away while a fox tail flicks out of frame): this addon's Caravan, themes/next/Caravan.lua.
    Caravan = {
      Open = {
        Reveal = { 0.72, 0.92 }, Away = { 0.92, 1.1 }, Margin = 120,
        Wagon = { Texture = "VulperaWagon", Wheel = "VulperaWheel", Color = "White", Size = 200,
          Hubs = { { 0.28, 0.80 }, { 0.72, 0.80 } }, WheelRadius = 0.18, Roof = { 0.5, 0.14 }, Lamp = { 0.86, 0.40 },
          Hitch = { 0.98, 0.66 }, Ground = 0.98, Time = { 0, 0.26, 0.72, 0.96 } },
        Team = { Texture = "VulperaAlpaca", Color = "White", Size = 70, Frames = 4, FrameRate = 10,
          Harness = { 0.12, 0.56 }, Count = 2, Gap = 6 },
        Poles = { Texture = "VulperaPole", Cap = "VulperaPoleCap", Cord = "VulperaCord", Color = "White", Width = 10,
          Time = { 0.1, 0.5 } },
        Canopy = { Texture = "VulperaBody", Roll = "VulperaRoll", Color = "White", Tile = 256, Cell = 64,
          Time = { 0.26, 0.72 }, Stagger = 0.1, Billow = 0.12, Tint = "Lantern" },
        Dust = { Texture = "VulperaDust", Grain = "VulperaGrain", Colors = { "Sand", "Dune" }, Count = 14,
          Size = { 20, 48 }, Life = { 0.3, 0.6 } },
        Lamp = { Texture = "VulperaGlow", Color = "Lantern", Size = 48, Pulse = 2 },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.12, 0.3 }, Margin = 160,
        Haze = { Texture = "VulperaStorm", Color = "Sand", Alpha = 0.5, Speed = 900, Time = { 0, 0.45, 1.0 } },
        Sheet = { Texture = "VulperaBody", Color = "White", Tile = 256, Cell = 80, In = { 0, 0.12 }, Strip = { 0.3, 0.7 },
          Tumble = 1.5, Flutter = 0.08 },
        Streaks = { Texture = "VulperaStreak", Color = "Sand", Count = 14, Length = 140, Speed = 1400,
          Time = { 0.05, 0.9 } },
        Grains = { Textures = { "VulperaGrain", "VulperaMote" }, Colors = { "Sand", "Dune" }, Count = 24, Size = { 3, 7 },
          Life = { 0.3, 0.7 } },
        Tail = { Texture = "VulperaTail", Color = "White", Size = 150, Frames = 4, FrameRate = 10, Root = { 0.12, 0.88 },
          Time = { 0.7, 1.15 } },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "Lantern", Alpha = 0.14, X = 24, Y = 14, BlendMode = "ADD" },
    -- A thin line of brass out of the window, and a fleck of lantern light gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Gold", BlendMode = "BLEND",
      Glow = { { 0, 0.9 }, { 2, 0.25 }, { -2, 0.25 } } },
    Spark = { Texture = "VulperaMote", Size = 22, Growth = 8, Color = "Lantern", BlendMode = "ADD" },
    Cloud = false,
    Buttons = { Color = "Text", HoverColor = "Gold", ArtColor = "Art", ArtHoverColor = "White" },
  },

  Search = {
    Edge = { Color = "Gold", Size = 1, Idle = 0.3, Hover = 0.55, Focus = 0.9 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "Gold" },
  },

  Sections = {
    Line = { Color = "Gold", From = 0.45, To = 0, Size = 1 },
    Highlight = { Color = "Teal", From = 0.1, To = 0 },
  },

  Tabs = {
    Fill = { Texture = "VulperaTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "VulperaTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Lantern", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Gold", Inner = 0.1, Outer = 0.45, Size = 1 },
  },

  -- Lantern light sparkling over the canvas: lantern, saffron, sand and a turquoise glint.
  Sparkles = {
    Texture = "VulperaEmber",
    BlendMode = "ADD",
    Colors = { "Lantern", "Saffron", "Sand", "TealLight" },
    TwinkleSpeed = 4,
    TwinkleDepth = 0.5,
    Shrink = 0.3,
  },

  Chain = { Color = "Gold", BeadColor = "Cream", KnotColor = "Teal" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.45 } },

  Dock = {
    Card = canvas(),
    Glow = { Color = "Lantern" },
  },

  Currency = {
    Bar = { Track = { Color = "Text", Alpha = 0.15 }, Fill = { Color = "Gold", Alpha = 0.8 },
      Capped = { Color = "Danger" } },
    Hover = { Color = "Text", Alpha = 0.06 },
    Drop = { Color = "Lantern", Alpha = 0.4 },
    Slot = { Color = "Text" },
    Tracker = {
      Fill = canvas(),
      Edge = { Color = "GoldDeep", Alpha = 0.7 },
    },
  },

  Settings = {
    Fill = canvas(),
    Wash = false,
    Edge = { Color = "GoldDeep", Alpha = 0.7 },
    Sidebar = { Fill = { Color = "Text", Alpha = 0.05 }, Line = { Color = "GoldDeep", Alpha = 0.6 } },
    Brand = { IconColor = "Gold", Line = { Color = "Gold", Alpha = 0.5 } },
    Search = { IconColor = "Text" },
    Back = { IconColor = "Text" },
    Nav = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "IndigoDeep", Alpha = 0.6 },
      HoverFill = { Color = "Text", Alpha = 0.06 },
    },
    Header = { Close = { Color = "Text", HoverColor = "Gold" } },
    Content = {
      Card = { Color = "Text", Alpha = 0.04 },
      Divider = { Color = "Text", Alpha = 0.14 },
      Hover = { Color = "Text", Alpha = 0.06 },
    },
    Footer = { Line = { Color = "GoldDeep", Alpha = 0.6 } },
    Cards = {
      Fill = { Color = "Text", Alpha = 0.04 }, HoverFill = { Color = "Text", Alpha = 0.09 },
      Edge = { Color = "Text", Alpha = 0.28 }, SelectedEdge = { Color = "Gold", Alpha = 0.9 },
    },
    Categories = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "IndigoDeep", Alpha = 0.6 },
      HoverFill = { Color = "Text", Alpha = 0.06 },
    },
    BagCategories = {
      Fill = { Color = "Text", Alpha = 0.04 },
      HoverFill = { Color = "Text", Alpha = 0.06 },
    },
  },

  Controls = {
    ScrollBar = {
      Track = { Color = "Text", Alpha = 0.08 }, Thumb = { Color = "GoldDeep", Alpha = 0.8 },
      ThumbHover = { Color = "Gold", Alpha = 0.9 }, ThumbDrag = { Color = "Lantern", Alpha = 0.9 },
    },
    Toggle = {
      On = { Color = "Teal", Alpha = 0.8 }, Edge = { Color = "GoldDeep", Alpha = 0.7 },
      Knob = { Color = "Text" }, KnobOn = { Color = "Cream" }, Hover = { Color = "Text", Alpha = 0.07 },
    },
    Button = {
      Plain = {
        Fill = plate("VulperaButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plate("VulperaButtonPlain", "White"),
        PressedFill = plate("VulperaButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("VulperaButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plate("VulperaButton", "White"),
        PressedFill = plate("VulperaButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("VulperaButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plate("VulperaButtonDanger", "White"),
        PressedFill = plate("VulperaButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "CanvasLight" } },
    Slider = { Fill = { Color = "Teal" }, Thumb = { Color = "Gold" }, ThumbHover = { Color = "White" } },
    Dropdown = { Edge = { Color = "CanvasLight" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = canvas(),
      Edge = { Color = "GoldDeep", Alpha = 0.7 },
      HoverFill = { Color = "IndigoDeep", Alpha = 0.6 },
      Check = { Color = "Gold" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Gold" }, Line = { Color = "GoldDeep", Alpha = 0.6 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "Lantern", Alpha = 0.14 },
    },
    Dialog = {
      Card = canvas(),
      Edge = { Color = "GoldDeep", Alpha = 0.7 },
    },
  },

  Vendor = {
    Highlight = { 1, 0.80, 0.46, 0.12 },
    CardFill = { 0.98, 0.93, 0.82, 0.04 },
    CardHover = { 0.98, 0.93, 0.82, 0.08 },
  },

  -- Item buttons set into the canvas: the icon cropped, a dark edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.04, 0.03, 0.05, 0.92 }, BorderColor = { 0.80, 0.62, 0.34, 0.85 }, EdgeSize = 1 },
    Highlight = { Color = { 1, 0.80, 0.46, 0.18 } },
    Pushed = { Color = { 1, 0.80, 0.46, 0.3 } },
  },
})
