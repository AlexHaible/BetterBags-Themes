local _, ns = ...

-- Races - Zandalari Troll, for BetterBags Next: Dazar'alor at golden hour. Per the Warcraft wiki (warcraft.wiki.gg, read
-- 2026-11-20): of Zuldazar, "This massive, golden temple city is considered the jewel of all troll civilizations.";
-- "Built atop the highest peaks of Zandalar in a series of giant ziggurats"; "its majestic pyramids tower above the jungle
-- canopy and its indomitable navy controls the South Seas"; "A vast, ancient cityscape of interconnected terraces sprawls
-- out below, dotted with temples devoted to the loa". Of Dazar'alor: "The glorious city of gold was founded by the King
-- Dazar"; "It is named after the royal palace, the pyramid of Dazar'alor." Of the Great Seal: "The Great Seal is the
-- upper part of the pyramid of Dazar'alor"; "Giant concentric wheels used to turn around the outside of the palace, which
-- were connected to a titan disk within." Of the Zandalari: "Their cloth features dinosaur leather and gold."; "From a
-- golden throne, lording over all of the Zandalari, rests the great King Rastakhan."; "tattooing sigils of power onto
-- their skin". Of the loa: "vast manifestations of life and nature from the Emerald Dream that take the form of
-- gargantuan animals"; "A loa's power grows with the number of worshipers, offerings, idols, and sacrifices it
-- receives." Of Pa'ku: "also known as the Master of Winds, is a pterrordax loa worshiped by the Zandalari."; "Pa'ku is
-- the master of the Zandalari's navy"; "She's de mother of de seas, / She's de master of de skies." Of the pterrordax:
-- "The Zandalari paint and adorn some Pterrordaxes with gold; these gilded Pterrordax patrol the skies over the tomb of
-- Atal'Dazar". Of Rezan: "was a devilsaur loa revered by the Zandalari trolls, and the personal loa of the Kings."; "He
-- is de sun, de morning star." The pages read do not mention jade, any palette beyond gold, the carving style of an idol
-- or the city's stone: the jade, the palette, the glyphs, the emblem and both animations are this theme's own. No game
-- crest, statue or art is copied (the emblem is this theme's own drawing: a stepped pyramid under a rayed sun disc with a
-- jade eye, in a gold ring of steps); no real people's sacred designs are copied (the glyphs are this theme's own simple
-- geometric marks: a stepped pyramid, a diamond, a fret, three bars, a rayed disc, chevrons); there are no hanging
-- banners, cloth, skulls or blood.
--   At rest: a body of polished dark jade stone (a jade-black, faint deeper veins, a few very faint gold flecks), dark
--     enough for pale text; down the inner side a gold column of stacked stepped blocks, the ziggurat's edge, a slim jade
--     inlay channel down it and small carved glyphs, a fine gold bead line along the stone; along the top a stepped gold
--     cornice with a row of small jade discs set in gold (the Great Seal's wheels), glinting; along the bottom a terrace
--     step of sun-bleached limestone edged in gold; at the corners stepped gold blocks with jade bosses, each its own. By
--     the title the theme's own emblem, warm loa light pulsing behind it. In the feather the Great Seal's wheel turning
--     slowly as faint light; a gilded pterrordax gliding; at the foot the pyramid of Dazar'alor against the South Seas, the
--     light at its apex pulsing; jungle leaves and gold flecks drifting down the feather (and a few faintly behind the
--     items) on a warm sea breeze that gusts now and then. Tabs of jade stone edged in gold, the chosen one gold with a
--     jade inlay line; buttons of gold, jade stone, and scarlet lacquer for danger.
--   Opening and closing (this addon's ns.Soar, Soar.lua): the window rises from the top of a golden pyramid in a burst of
--     loa light; closing, a gilded pterrordax swoops in and carries it off into the sky.
--   Display text in Aboreto (titles; the Aboreto Project Authors) and Fjalla One (sections, tabs; the Fjalla One
--     Project Authors, Sorkin Type), fonts/zandalari, both SIL Open Font License, Latin alphabets only, so other locales
--     draw the client's font; text ivory, every line with a dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_zandalari.py's; ornaments are drawn for a bag whose inner side is on the left
-- (the backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "Zandalari\\"
local FONTS = ns.FONTS .. "zandalari\\"
-- The locales whose alphabets both fonts cover (Latin; each checked with a character map reader for every accented
-- letter of the eight, French's oe ligature included).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in Aboreto (a regal geometric display face, for large text) or Fjalla One (readable, for smaller text).
local function titled(size, color, shadow)
  return { File = FONTS .. "Aboreto-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

local function cut(size, color, shadow)
  return { File = FONTS .. "FjallaOne-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (gold, jade stone, scarlet lacquer), in three pieces whatever its width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- The polished jade stone, tiled at its own size, for every surface.
local function stone()
  return { Texture = "ZandalariBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

local TOP_FULL = { Point = "TOP", Height = 32, Tile = 128, SubLevel = 4, Sizes = "Full" }
local TOP_SMALL = { Point = "TOP", Height = 32, Tile = 128, Y = -8, Start = 12, End = 12, SubLevel = 4, Sizes = "Small" }

-- The cornice's jade discs glinting with loa light, slowly. Pulse is an Alpha animation from its first value to its
-- second and back (BetterBags next/ornaments.lua, setProto:move, BOUNCE).
local function discs(point)
  local piece = { Texture = "ZandalariDiscs", Color = "Sun", BlendMode = "ADD",
    Motion = { Pulse = { 0.2, 0.75 }, Period = 3.2 } }
  for k, v in pairs(point) do
    piece[k] = v
  end
  return piece
end

ns.RegisterNextTheme({
  Name = "RacesZandalari",
  DisplayName = "Races - Zandalari Troll",
  Description = "Dazar'alor at golden hour, royal gold and polished jade over the South Seas: the bag rises from the top "
    .. "of a golden pyramid in a burst of loa light; closing, a gilded pterrordax swoops in and carries it off.",

  Palette = {
    Body = { 0.06, 0.10, 0.09, 1 },
    StoneLight = { 0.78, 0.68, 0.50, 1 },
    StoneShade = { 0.01, 0.025, 0.02, 1 },
    -- A faint wash of golden-hour light over the top of the body, blended.
    Wash = { 0.98, 0.70, 0.46, 0.05 },
    Feather = { 0.03, 0.05, 0.045, 0.9 },
    -- The theme's own: the jade-black body stone, polished jade and its deep green, royal gold and its bronze, loa light,
    -- the turquoise South Seas, the golden-hour sky, sun-bleached limestone, scarlet lacquer, ivory.
    Obsidian = { 0.06, 0.10, 0.09, 1 },
    Jade = { 0.20, 0.64, 0.50, 1 },
    JadeLight = { 0.42, 0.82, 0.66, 1 },
    JadeDeep = { 0.07, 0.25, 0.19, 1 },
    Sun = { 1, 0.90, 0.58, 1 },
    Sea = { 0.14, 0.62, 0.72, 1 },
    Sky = { 0.98, 0.70, 0.46, 1 },
    Stone = { 0.78, 0.68, 0.50, 1 },
    Scarlet = { 0.76, 0.18, 0.14, 1 },
    Ivory = { 0.98, 0.94, 0.82, 1 },
    Leaf = { 0.36, 0.70, 0.36, 1 },
    White = { 1, 1, 1, 1 },
    -- Royal gold where Default is gold, polished jade where it is lavender.
    Gold = { 0.96, 0.77, 0.32, 1 },
    GoldLight = { 1, 0.90, 0.58, 1 },
    GoldDeep = { 0.60, 0.40, 0.12, 1 },
    Lavender = { 0.42, 0.82, 0.66, 1 },
    Text = { 0.98, 0.94, 0.82, 1 },
    TextSoft = { 0.86, 0.83, 0.74, 1 },
    Muted = { 0.62, 0.64, 0.58, 1 },
    Alarm = { 1, 0.48, 0.40, 1 },
    SearchHint = { 0.66, 0.68, 0.62, 1 },
    Shadow = { 0.01, 0.02, 0.015, 0.9 },
    Tab = { 0.05, 0.10, 0.085, 0.95 },
    TabSelected = { 0.60, 0.40, 0.12, 0.97 },
    Card = { 0.05, 0.085, 0.075, 0.98 },
    Scrim = { 0.01, 0.02, 0.015, 0.5 },
    SearchFill = { 0.03, 0.06, 0.05, 0.95 },
    SearchFillFocus = { 0.05, 0.085, 0.075, 0.97 },
    ButtonIcon = { 0.98, 0.94, 0.82, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 1, 0.90, 0.58, 1 },
    Warbank = { 0.14, 0.62, 0.72, 1 },
    WarbankWash = { 0.08, 0.30, 0.36, 0.18 },
    Guild = { 0.20, 0.64, 0.50, 1 },
    GuildWash = { 0.08, 0.28, 0.20, 0.18 },
    ControlFill = { 0.03, 0.06, 0.05, 1 },
    ControlHover = { 0.06, 0.10, 0.09, 1 },
    ControlPressed = { 0.02, 0.04, 0.035, 1 },
    Track = { 0.20, 0.28, 0.25, 1 },
    Danger = { 0.76, 0.18, 0.14, 1 },
    Emerald = { 0.20, 0.64, 0.50, 1 },
    Sidebar = { 0.98, 0.94, 0.82, 0.05 },
    Gain = { 0.48, 0.86, 0.56, 1 },
    Capped = { 1, 0.48, 0.40, 1 },
    Unaffordable = { 1, 0.48, 0.40, 1 },
  },

  Textures = {
    ZandalariBody = ART .. "body.png",
    ZandalariFrame = ART .. "frame.png",
    ZandalariFrameOuter = ART .. "frame_outer.png",
    ZandalariTop = ART .. "top.png",
    ZandalariDiscs = ART .. "discs.png",
    ZandalariBase = ART .. "base.png",
    ZandalariCrest = ART .. "crest.png",
    ZandalariGlow = ART .. "glow.png",
    ZandalariPyramid = ART .. "pyramid.png",
    ZandalariApexGlow = ART .. "apex_glow.png",
    ZandalariGlider = ART .. "glider.png",
    ZandalariWheel = ART .. "wheel.png",
    ZandalariMote = ART .. "mote.png",
    ZandalariGlint = ART .. "glint.png",
    ZandalariEmber = ART .. "ember.png",
    ZandalariFlake = ART .. "flake.png",
    ZandalariLeaf = ART .. "leaf.png",
    ZandalariStreak = ART .. "streak.png",
    ZandalariCornerTL = ART .. "corner_tl.png",
    ZandalariCornerTR = ART .. "corner_tr.png",
    ZandalariCornerBL = ART .. "corner_bl.png",
    ZandalariCornerBR = ART .. "corner_br.png",
    ZandalariTab = ART .. "tab.png",
    ZandalariTabSelected = ART .. "tab_selected.png",
    ZandalariButton = ART .. "button.png",
    ZandalariButtonPlain = ART .. "button_plain.png",
    ZandalariButtonDanger = ART .. "button_danger.png",
    ZandalariEdge = ART .. "edge.png",
    ZandalariLine = ART .. "line.png",
    -- The soar engine's art (opening and closing).
    ZandalariTier = ART .. "tier.png",
    ZandalariTierTop = ART .. "tier_top.png",
    ZandalariShrine = ART .. "shrine.png",
    ZandalariSeal = ART .. "seal.png",
    ZandalariSealInner = ART .. "seal_inner.png",
    ZandalariRay = ART .. "ray.png",
    ZandalariBurst = ART .. "burst.png",
    ZandalariColumn = ART .. "column.png",
    ZandalariPterrordax = ART .. "pterrordax.png",
    ZandalariShadow = ART .. "shadow.png",
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = titled(24, "Text"),
    Section = cut(14, "Text"),
    SectionRecent = cut(14, "Gold"),
    SectionFree = cut(13, "Muted"),
    Count = { Color = "Muted" },
    Tab = cut(13, "Text"),
    TabSelected = cut(13, "Ivory"),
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
    LinkHover = { Color = "Ivory" },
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
    -- The title starts past the emblem (a full bag) and the corner block (a small one).
    TitleInset = 16,
  },

  Motion = {
    -- The soar engine overlays the panel, so the plain slide under it is quick; sections settle into place softly.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.4, Stagger = 0.035 },
    Ease = { Cascade = "outCubic" },
    Rise = 10,
  },

  Panel = {
    Fill = stone(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "BLEND" },
    Edge = false,
    DropGlow = { Color = "Sun", Alpha = 0.16, BlendMode = "ADD" },
    Ornaments = {
      -- A full bag: the gold column down its inner side over its edge; the cornice inside its top, its jade discs
      -- glinting; the terrace step along its bottom; by the title the emblem, loa light pulsing behind it.
      { Texture = "ZandalariFrame", Point = "INNER", Width = 32, Tile = 128, X = -16, SubLevel = 2, Sizes = "Full" },
      { Texture = "ZandalariTop", Point = "TOP", Height = 32, Tile = 128, SubLevel = 3, Sizes = "Full" },
      discs(TOP_FULL),
      { Texture = "ZandalariBase", Point = "BOTTOM", Height = 16, Tile = 128, SubLevel = 3, Sizes = "Full" },
      { Texture = "ZandalariGlow", Point = "TOPINNER", Width = 96, Height = 96, X = -48, Y = -16, Color = "Sun",
        BlendMode = "ADD", SubLevel = 4, Sizes = "Full", Motion = { Pulse = { 0.2, 0.5 }, Period = 3.6 } },
      { Texture = "ZandalariCrest", Point = "TOPINNER", Width = 62, Height = 62, X = -31, Y = 1, SubLevel = 6,
        Sizes = "Full" },
      -- In the feather: the Great Seal's wheel turning slowly as faint light at its top (Spin: a turn every Period about
      -- its middle; BetterBags next/ornaments.lua, setProto:move); a gilded pterrordax gliding above the pyramid, clear
      -- of the tabs, rising and falling (Bob moves a piece up that far and back every Period, a Translation animation,
      -- BOUNCE; a bottom corner's Y is down too, so up is negative); at the foot the pyramid of Dazar'alor against the
      -- sea, the light at its apex pulsing.
      { Texture = "ZandalariWheel", Point = "TOPINNER", Width = 96, Height = 96, X = -102, Y = 2, Color = "Gold",
        Alpha = 0.2, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full",
        Motion = { Spin = 1, Period = 90 } },
      { Texture = "ZandalariGlider", Point = "BOTTOMINNER", Width = 84, Height = 84, X = -96, Y = -118,
        Layer = "BACKGROUND", SubLevel = 6, Sizes = "Full", Motion = { Bob = 6, Period = 6.5 } },
      -- The pyramid's art spans x 12 to 116 of its 128, so drawn 100 wide at X -118 it stands 109 to 27 out from the
      -- inner edge, clear of the corner block (20 out at most).
      { Texture = "ZandalariPyramid", Point = "BOTTOMINNER", Width = 100, Height = 100, X = -118, Y = 2,
        Layer = "ARTWORK", SubLevel = 1, Sizes = "Full" },
      { Texture = "ZandalariApexGlow", Point = "BOTTOMINNER", Width = 100, Height = 100, X = -118, Y = 2, Color = "Sun",
        BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 2, Sizes = "Full",
        Motion = { Pulse = { 0.35, 0.95 }, Period = 3.0 } },
      -- A stepped gold corner block where the column meets the terrace.
      { Texture = "ZandalariCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -24, Y = 10, SubLevel = 5,
        Sizes = "Full" },
      -- A small bag: the column down both sides (the outer side its own art, lit from the top left); the cornice along
      -- its top, its discs glinting; the terrace along its bottom; a stepped corner block at each corner over the ends.
      { Texture = "ZandalariFrame", Point = "INNER", Width = 32, Tile = 128, X = -16, Start = 12, End = 12,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "ZandalariFrameOuter", Point = "OUTER", Width = 32, Tile = 128, X = -16, Start = 12, End = 12,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "ZandalariTop", Point = "TOP", Height = 32, Tile = 128, Y = -8, Start = 12, End = 12, SubLevel = 3,
        Sizes = "Small" },
      discs(TOP_SMALL),
      { Texture = "ZandalariBase", Point = "BOTTOM", Height = 16, Tile = 128, Y = 4, Start = 12, End = 12,
        SubLevel = 3, Sizes = "Small" },
      { Texture = "ZandalariCornerTL", Point = "TOPINNER", Width = 44, Height = 44, X = -24, Y = -14, SubLevel = 5,
        Sizes = "Small" },
      { Texture = "ZandalariCornerTR", Point = "TOPOUTER", Width = 44, Height = 44, X = -24, Y = -14, SubLevel = 5,
        Sizes = "Small" },
      { Texture = "ZandalariCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -24, Y = 12, SubLevel = 5,
        Sizes = "Small" },
      { Texture = "ZandalariCornerBR", Point = "BOTTOMOUTER", Width = 44, Height = 44, X = -24, Y = 12, SubLevel = 5,
        Sizes = "Small" },
    },
    -- A warm sea breeze over the jungle canopy: leaves and gold flecks drifting down the feather, out into the world, a
    -- few faintly behind the items; gusts now and then, streaks of wind sweeping across ahead of them (BetterBags'
    -- NextSnow: flakes only fall). Appearance > Animation > Snow, Leaves and Stars turns them off.
    Snow = {
      Flakes = {
        { Where = "Feather", Texture = "ZandalariLeaf", Count = 6, Size = { 9, 14 }, Fall = { 9, 18 }, Drift = 16,
          Wobble = { 9, 0.45 }, Spin = 80, Alpha = { 0.7, 0.95 }, Colors = { "White" } },
        { Where = "Feather", Texture = "ZandalariFlake", Count = 9, Size = { 5, 9 }, Fall = { 5, 11 }, Drift = 12,
          Wobble = { 6, 0.4 }, Spin = 120, Alpha = { 0.4, 0.85 }, Colors = { "Gold", "Sun" }, BlendMode = "ADD" },
        { Where = "Feather", Texture = "ZandalariMote", Count = 4, Size = { 6, 10 }, Fall = { 3, 7 }, Drift = 8,
          Wobble = { 5, 0.3 }, Alpha = { 0.3, 0.7 }, Colors = { "Sun" }, BlendMode = "ADD" },
        { Where = "Body", Texture = "ZandalariFlake", Count = 5, Size = { 4, 7 }, Fall = { 4, 9 }, Drift = 8,
          Wobble = { 5, 0.3 }, Spin = 60, Alpha = { 0.06, 0.15 }, Colors = { "Gold" }, BlendMode = "ADD" },
        { Where = "Body", Texture = "ZandalariLeaf", Count = 2, Size = { 8, 11 }, Fall = { 5, 9 }, Drift = 6,
          Wobble = { 5, 0.3 }, Spin = 40, Alpha = { 0.08, 0.16 }, Colors = { "White" } },
      },
      Gusts = { Every = 12, Time = 2.4, Strength = 70,
        Streaks = { Texture = "ZandalariStreak", Count = 5, Length = { 110, 220 }, Thickness = { 2, 4 }, Alpha = 0.16,
          Color = "Sun", BlendMode = "ADD", Tilt = 6 } },
    },
    -- Opening (the window rises from the top of a golden pyramid in a burst of loa light) and closing (a gilded
    -- pterrordax swoops in and carries it off into the sky): this addon's Soar, themes/next/Soar.lua.
    Soar = {
      Open = {
        Reveal = { 0.72, 0.92 }, Away = { 0.92, 1.1 }, Margin = 80,
        Pyramid = { Texture = "ZandalariTier", Top = "ZandalariTierTop", Color = "White", Tiers = 5, Base = 0.9,
          Height = 0.36, Time = { 0, 0.22 }, Stagger = 0.02, Sink = { 0.6, 0.86 } },
        Shrine = { Texture = "ZandalariShrine", Color = "White", Size = 80, Time = { 0.17, 0.32 },
          Base = { 0.5, 1.0 }, Door = { 0.5, 0.7 } },
        Seal = { Textures = { "ZandalariSeal", "ZandalariSealInner" }, Colors = { "White", "White" }, Size = 0.8,
          Spin = 0.25, Time = { 0.25, 0.7 } },
        Burst = { Texture = "ZandalariBurst", Color = "Sun", Size = { 40, 360 }, Time = { 0.32, 0.62 } },
        Rays = { Texture = "ZandalariRay", Color = "Sun", Count = 10, Length = { 160, 340 }, Width = 40, Spin = 0.05,
          Time = { 0.32, 0.8 }, Root = { 0, 0.5 } },
        Column = { Texture = "ZandalariColumn", Color = "Sun", Width = 90, Time = { 0.34, 0.7 } },
        Rise = { Texture = "ZandalariBody", Color = "White", Tile = 256, Cell = 64, Time = { 0.34, 0.72 },
          Stagger = 0.14, Tint = "Sun" },
        Motes = { Textures = { "ZandalariMote", "ZandalariGlint" }, Colors = { "Gold", "Sun" }, Count = 18,
          Size = { 4, 10 }, Life = { 0.4, 0.8 }, Rise = 120 },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.12, 0.3 }, Margin = 300,
        Shadow = { Texture = "ZandalariShadow", Color = "White", Alpha = 0.95, Size = 340, Time = { 0, 0.36 } },
        Flyer = { Texture = "ZandalariPterrordax", Color = "White", Size = 280, Frames = 4, FrameRate = 12,
          Talons = { 0.5, 0.86 }, From = "TOPOUTER", Time = { 0, 0.42, 1.25 } },
        Sheet = { Texture = "ZandalariBody", Color = "White", Tile = 256, Cell = 96, In = { 0, 0.12 }, Sway = 0.3,
          Recede = 0.3, Tilt = 0.25 },
        Gust = { Texture = "ZandalariStreak", Color = "White", Count = 6, Length = 140, Time = { 0.36, 0.8 } },
        Leaves = { Textures = { "ZandalariLeaf", "ZandalariMote" }, Colors = { "White", "Gold" }, Count = 16,
          Size = { 8, 16 }, Life = { 0.4, 0.9 } },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "Sun", Alpha = 0.14, X = 24, Y = 14, BlendMode = "ADD" },
    -- A thin line of gold out of the window, and a fleck of loa light gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Gold", BlendMode = "BLEND",
      Glow = { { 0, 0.9 }, { 2, 0.25 }, { -2, 0.25 } } },
    Spark = { Texture = "ZandalariMote", Size = 22, Growth = 8, Color = "Sun", BlendMode = "ADD" },
    Cloud = false,
    Buttons = { Color = "Text", HoverColor = "Gold", ArtColor = "Art", ArtHoverColor = "White" },
  },

  Search = {
    Edge = { Color = "Gold", Size = 1, Idle = 0.3, Hover = 0.55, Focus = 0.9 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "Gold" },
  },

  Sections = {
    Line = { Color = "Gold", From = 0.45, To = 0, Size = 1 },
    Highlight = { Color = "Jade", From = 0.1, To = 0 },
  },

  Tabs = {
    Fill = { Texture = "ZandalariTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "ZandalariTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Sun", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Gold", Inner = 0.1, Outer = 0.45, Size = 1 },
  },

  -- Loa light sparkling over the stone: sun, gold, jade and the sea.
  Sparkles = {
    Texture = "ZandalariEmber",
    BlendMode = "ADD",
    Colors = { "Sun", "Gold", "JadeLight", "Sea" },
    TwinkleSpeed = 4,
    TwinkleDepth = 0.5,
    Shrink = 0.3,
  },

  Chain = { Color = "Gold", BeadColor = "Ivory", KnotColor = "Jade" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.45 } },

  Dock = {
    Card = stone(),
    Glow = { Color = "Sun" },
  },

  Currency = {
    Bar = { Track = { Color = "Text", Alpha = 0.15 }, Fill = { Color = "Gold", Alpha = 0.8 },
      Capped = { Color = "Danger" } },
    Hover = { Color = "Text", Alpha = 0.06 },
    Drop = { Color = "Sun", Alpha = 0.4 },
    Slot = { Color = "Text" },
    Tracker = {
      Fill = stone(),
      Edge = { Color = "GoldDeep", Alpha = 0.7 },
    },
  },

  Settings = {
    Fill = stone(),
    Wash = false,
    Edge = { Color = "GoldDeep", Alpha = 0.7 },
    Sidebar = { Fill = { Color = "Text", Alpha = 0.05 }, Line = { Color = "GoldDeep", Alpha = 0.6 } },
    Brand = { IconColor = "Gold", Line = { Color = "Gold", Alpha = 0.5 } },
    Search = { IconColor = "Text" },
    Back = { IconColor = "Text" },
    Nav = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "JadeDeep", Alpha = 0.6 },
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
      SelectedFill = { Color = "JadeDeep", Alpha = 0.6 },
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
      ThumbHover = { Color = "Gold", Alpha = 0.9 }, ThumbDrag = { Color = "Sun", Alpha = 0.9 },
    },
    Toggle = {
      On = { Color = "Jade", Alpha = 0.8 }, Edge = { Color = "GoldDeep", Alpha = 0.7 },
      Knob = { Color = "Text" }, KnobOn = { Color = "Ivory" }, Hover = { Color = "Text", Alpha = 0.07 },
    },
    Button = {
      Plain = {
        Fill = plate("ZandalariButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plate("ZandalariButtonPlain", "White"),
        PressedFill = plate("ZandalariButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("ZandalariButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plate("ZandalariButton", "White"),
        PressedFill = plate("ZandalariButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("ZandalariButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plate("ZandalariButtonDanger", "White"),
        PressedFill = plate("ZandalariButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "StoneLight" } },
    Slider = { Fill = { Color = "Jade" }, Thumb = { Color = "Gold" }, ThumbHover = { Color = "White" } },
    Dropdown = { Edge = { Color = "StoneLight" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = stone(),
      Edge = { Color = "GoldDeep", Alpha = 0.7 },
      HoverFill = { Color = "JadeDeep", Alpha = 0.6 },
      Check = { Color = "Gold" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Gold" }, Line = { Color = "GoldDeep", Alpha = 0.6 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "Sun", Alpha = 0.14 },
    },
    Dialog = {
      Card = stone(),
      Edge = { Color = "GoldDeep", Alpha = 0.7 },
    },
  },

  Vendor = {
    Highlight = { 1, 0.90, 0.58, 0.12 },
    CardFill = { 0.98, 0.94, 0.82, 0.04 },
    CardHover = { 0.98, 0.94, 0.82, 0.08 },
  },

  -- Item buttons set into the stone: the icon cropped, a dark edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.02, 0.04, 0.035, 0.92 }, BorderColor = { 0.80, 0.66, 0.36, 0.85 }, EdgeSize = 1 },
    Highlight = { Color = { 1, 0.90, 0.58, 0.18 } },
    Pushed = { Color = { 1, 0.90, 0.58, 0.3 } },
  },
})
