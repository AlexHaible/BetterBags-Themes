local _, ns = ...

-- Races - High Order Skyborne, for BetterBags Next: a magister's sky-hall, formal and luminous. The research read
-- (2026-11-27: Blizzard's "WoW: Forever Meet the New Skyborne"; the Warcraft wiki's "Skyborne", "Zephras Isle" and "High
-- Order Apprentice"), as quoted: "The High Order is made up of the descendants of the ancient Highborne scholars of
-- Eldre'Thalas."; "Alliance-aligned Skyborne pursue the arcane legacy of their ancestors and gain access to the Mage
-- class."; "The Windshapers are the descendants of the first shen'dorei high elves to receive the wind spirits' gift of
-- elemental skysight."; "Thousands of years ago, a group of Highborne exiles forged a pact with elemental wind spirits
-- and built a civilization within Skywall"; "blending classic Warcraft aesthetics with elemental architecture"; "two
-- different jewelry colors (silver or gold)". Of the High Order, "the High Order descend from the Highborne magisters
-- and seek to preserve and reclaim their ancient arcane traditions"; of ley lines, "which the High Order regarded as
-- valuable sources of arcane energy and the Windshapers considered scars upon the land"; "the anchor pylons both
-- suspended Zephras in Skywall and shielded it from outside notice"; "Tortheldrin proposed a network of crystalline
-- foci". Of Zephras Isle: "It is a flying island located in Skywall, the Elemental Plane of air." And "We are the
-- descendants of the Highborne and we will not be denied!" The sources give no faction colour, sigil, banner,
-- heraldry or architecture: the palette (ivory marble, gold, arcane violet, the banner's cerulean as a sparing accent)
-- and the wind sigil come from this addon's classic High Order theme; the formal geometry, the ley-line lattice, the
-- crest, the pylon and both animations are this theme's own reading of "Highborne magisters", "ley lines" and "anchor
-- pylons". Every drawing is this addon's own; no game file is copied. Nothing hangs (no banners or cloth).
--   The Skyborne family (this theme defines it; a Next Windshaper would follow it with cerulean and silver, loose and
--     asymmetric): soft layered clouds lit from above, long tapering feathers with a central quill and fine barbs, the
--     wind sigil (a curl sweeping into an S-shaped gust), a 9-slice frame of Slice 24 drawn 16 out and 8 in with round
--     sigil medallions in its corners. High Order is the formal side: strict symmetry, true arcs, feathers in even ranks.
--   At rest: a deep twilight-indigo body with a faint violet ley-line lattice, quiet behind items. Round it a band of
--     polished ivory marble between two gold rails, a fine violet enamel line at the body's edge, a gold hairline inside;
--     at each corner a gold medallion of cerulean enamel bearing the wind sigil, a small gold wing sweeping from it
--     along each band; a winged violet crystal at the middle of a full bag's top and bottom bands. The crest (a cerulean
--     shield with the gold sigil in a marble-and-gold border, ranks of gold and ivory feathers as wings, a violet pylon
--     crystal in a gold cradle, its light pulsing) stands on the frame near a small bag's inner corner and inside the
--     top of a full one. In the feather a slender marble anchor pylon, its crystal glowing and glinting, faint violet ley
--     lines fanning from its foot, soft clouds drifting slowly up, gold motes and pale down falling. Tabs of marble with
--     a gold rim, the chosen one gold leaf; buttons gold, marble or crimson enamel with a gold rim.
--   Opening and closing (this addon's Zephyr engine, themes/next/Zephyr.lua): the window descends through parting
--     clouds as four sigils lock into its corners; closing, it folds like ceremonial wings and ascends in a column of
--     light and wind.
--   Text: titles in Cinzel Decorative Bold (fonts/lightforged), sections and tabs in Marcellus (fonts/draenei), both
--     SIL Open Font License, Latin alphabets only (a character map reader found every accented letter of the eight Latin
--     locales, no Cyrillic), so other locales draw the client's font; the rest in the client's font. Body text keeps at
--     least 7:1 on the dusk (Text about 16:1, TextSoft about 10:1, Muted about 7.4:1, Gold about 7.9:1).
-- This is a dark theme: the palette redefines BetterBags Default's names for light text on a dusk body. The art is
-- tools/next_highorderskyborne.py's; ornaments are drawn for a bag whose inner side is on the left (the backpack) and
-- BetterBags mirrors them for the bank, except the corner sigils (Mirror = false: the sigil keeps its way round).
--
-- The frame's geometry: window.png is a 9-slice source (Slice 24 on every side, its centre clear) drawn round the body
-- grown 16 on every side, so each band lies 16 out of the body and 8 in. The rest frame is the same file: its four
-- corners 24 x 24 at 16 out (TexCoords crop each corner slice), its edge slices stretched along the sides between them
-- (each is the same along its length). A small bag has all four bands; a full bag (its body the screen's height, its
-- outer side the screen's edge) the inner band and the top and bottom bands, whose outer parts lie off the screen.
-- Each corner slice holds a medallion, its disc 21 across centred 4 out of the body's corner on both axes; sigil.png
-- drawn 28 x 28 with its top left 18 out on both axes coincides with it.
-- The crest: crest.png (its shield's point on its bottom row) drawn 96 x 96, its crystal's middle 16 below its top. On a
-- full bag (458 across) its middle is over the body's middle (TOPINNER X 181), its base 100 below the body's top (Y 4);
-- on a small bag, whose width the player sets, its middle is 64 from the inner edge (X 16), its base 6 above the top
-- (Y -102).
local ART = ns.NEXT_TEXTURES .. "HighOrderSkyborne\\"
local TITLE_FONT = ns.FONTS .. "lightforged\\CinzelDecorative-Bold.ttf"
local TEXT_FONT = ns.FONTS .. "draenei\\Marcellus-Regular.ttf"
-- The locales whose alphabets both fonts cover (Latin; checked from their character maps).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

-- Ivory and gold on dusk: a soft dark shadow under it.
local SOFT_SHADOW = { Color = "TextShadow", X = 1, Y = -1 }

-- A title role in Cinzel Decorative, or a smaller one in Marcellus.
local function titled(size, color, shadow)
  return { File = TITLE_FONT, Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and SOFT_SHADOW or shadow }
end

local function lettered(size, color, shadow)
  return { File = TEXT_FONT, Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and SOFT_SHADOW or shadow }
end

-- A control in its art (the gold push button, the marble one, the crimson one), in three pieces whatever its width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- The dusk body, tiled at its own size, for every surface.
local function dusk()
  return { Texture = "HighOrderSkyborneBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

-- The frame: window.png's slices (24 of its 256 pixels), at 16 out from the body.
local E0, E1 = 24 / 256, 232 / 256
local function frame(spec)
  spec.Texture, spec.Color, spec.Layer, spec.SubLevel = "HighOrderSkyborneWindow", "White", "ARTWORK", 3
  return spec
end

-- A corner sigil over the frame's medallion (28 square, its top left 18 out on both axes), never flipped.
local function sigil(point, y, sizes)
  return { Texture = "HighOrderSkyborneSigil", Point = point, Width = 28, Height = 28, X = -18, Y = y,
    Color = "White", Mirror = false, Layer = "ARTWORK", SubLevel = 5, Sizes = sizes }
end

-- A small gold wing along a band from a corner medallion: 48 x 12 along the top or bottom band (14 to 2 out), 12 x 48
-- down a side band.
local function winglet(file, point, x, y, across, sizes)
  return { Texture = file, Point = point, Width = across and 12 or 48, Height = across and 48 or 12, X = x, Y = y,
    Color = "White", Layer = "ARTWORK", SubLevel = 4, Sizes = sizes }
end

-- The crest at a size: a violet light breathing behind its crystal (Pulse: an Alpha animation from its first value to
-- its second and back, BetterBags next/ornaments.lua), the crest, a glint over its crystal. base is the crest's base
-- line below the body's top (negative: above it); mid is its middle from the body's inner edge. Ornaments cannot centre a
-- fixed-size piece (BetterBags next/ornaments.lua: TOP and BOTTOM are stretched bands), so a full bag (always 458
-- across) has it in the middle (229), and a small bag, which the player sizes, near the inner corner (64), where it
-- stays on the frame at any width. The crystal's middle is 16 below the crest's top: base - 80.
local function crest(sizes, base, mid)
  return {
    { Texture = "HighOrderSkyborneGlow", Point = "TOPINNER", Width = 72, Height = 72, X = mid - 36, Y = base - 116,
      Color = "Violet", BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 4, Sizes = sizes,
      Motion = { Pulse = { 0.25, 0.6 }, Period = 4 } },
    { Texture = "HighOrderSkyborneCrest", Point = "TOPINNER", Width = 96, Height = 96, X = mid - 48, Y = base - 96,
      Color = "White", Layer = "ARTWORK", SubLevel = 6, Sizes = sizes },
    { Texture = "HighOrderSkyborneCrystal", Point = "TOPINNER", Width = 32, Height = 32, X = mid - 16, Y = base - 96,
      Color = "VioletPale", BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 7, Sizes = sizes,
      Motion = { Pulse = { 0.05, 0.7 }, Period = 4 } },
  }
end

local ornaments = {
  -- Both sizes: the frame's inner band down the inner side, and its top inner and bottom inner corners.
  frame({ Point = "INNER", Width = 24, X = -16, Start = 8, End = 8, TexCoords = { 0, E0, 0.4, 0.6 } }),
  frame({ Point = "TOPINNER", Width = 24, Height = 24, X = -16, Y = -16, TexCoords = { 0, E0, 0, E0 } }),
  frame({ Point = "BOTTOMINNER", Width = 24, Height = 24, X = -16, Y = 16, TexCoords = { 0, E0, E1, 1 } }),
  -- A full bag: the top and bottom bands from the inner corner on past the outer side (the screen's edge).
  frame({ Point = "TOP", Height = 24, Y = -16, Start = 8, End = -16, TexCoords = { 0.4, 0.6, 0, E0 },
    Sizes = "Full" }),
  frame({ Point = "BOTTOM", Height = 24, Y = 16, Start = 8, End = -16, TexCoords = { 0.4, 0.6, E1, 1 },
    Sizes = "Full" }),
  -- A small bag: the top, bottom and outer bands between the corners, and the outer corners.
  frame({ Point = "TOP", Height = 24, Y = -16, Start = 8, End = 8, TexCoords = { 0.4, 0.6, 0, E0 }, Sizes = "Small" }),
  frame({ Point = "BOTTOM", Height = 24, Y = 16, Start = 8, End = 8, TexCoords = { 0.4, 0.6, E1, 1 }, Sizes = "Small" }),
  frame({ Point = "OUTER", Width = 24, X = -16, Start = 8, End = 8, TexCoords = { E1, 1, 0.4, 0.6 }, Sizes = "Small" }),
  frame({ Point = "TOPOUTER", Width = 24, Height = 24, X = -16, Y = -16, TexCoords = { E1, 1, 0, E0 },
    Sizes = "Small" }),
  frame({ Point = "BOTTOMOUTER", Width = 24, Height = 24, X = -16, Y = 16, TexCoords = { E1, 1, E1, 1 },
    Sizes = "Small" }),
  -- The corner sigils over the medallions, upright on either side.
  sigil("TOPINNER", -18),
  sigil("BOTTOMINNER", 18),
  sigil("TOPOUTER", -18, "Small"),
  sigil("BOTTOMOUTER", 18, "Small"),
  -- A small gold wing from each medallion along each band (its root under the medallion's rim).
  winglet("HighOrderSkyborneWingletR", "TOPINNER", 4, -14),
  winglet("HighOrderSkyborneWingletD", "TOPINNER", -14, 4, true),
  winglet("HighOrderSkyborneWingletR", "BOTTOMINNER", 4, 14),
  winglet("HighOrderSkyborneWingletU", "BOTTOMINNER", -14, -4, true),
  winglet("HighOrderSkyborneWingletL", "TOPOUTER", 4, -14, false, "Small"),
  winglet("HighOrderSkyborneWingletD", "TOPOUTER", -14, 4, true, "Small"),
  winglet("HighOrderSkyborneWingletL", "BOTTOMOUTER", 4, 14, false, "Small"),
  winglet("HighOrderSkyborneWingletU", "BOTTOMOUTER", -14, -4, true, "Small"),
  -- A full bag (always 458 across): a winged violet crystal at the middle of its top and bottom bands (64 x 16, 16
  -- out to the body's edge).
  { Texture = "HighOrderSkyborneSideCrystal", Point = "TOPINNER", Width = 64, Height = 16, X = 197, Y = -16,
    Color = "White", Layer = "ARTWORK", SubLevel = 4, Sizes = "Full" },
  { Texture = "HighOrderSkyborneSideCrystal", Point = "BOTTOMINNER", Width = 64, Height = 16, X = 197, Y = 16,
    Color = "White", Layer = "ARTWORK", SubLevel = 4, Sizes = "Full" },
  -- In the feather (a full bag): soft clouds drifting slowly up its whole height (a tiled span, Scroll moving its art
  -- within its tile, 108 to 4 out); at its foot the anchor pylon (40 x 160: 76 to 36 out, 24 to 184 up), its crystal's
  -- middle 56 out and 168 up, a violet light breathing behind it and a glint over it; faint ley lines fanning from its
  -- foot (96 x 192: 104 to 8 out, 8 to 200 up), breathing slowly.
  { Texture = "HighOrderSkyborneCloudStrip", Point = "INNER", Width = 104, Tile = 512, X = -108, Color = "Cloud",
    Alpha = 0.3, Layer = "BACKGROUND", SubLevel = 3, Sizes = "Full", Motion = { Scroll = { Y = -4 } } },
  { Texture = "HighOrderSkyborneLey", Point = "BOTTOMINNER", Width = 96, Height = 192, X = -104, Y = -8,
    Color = "Violet", BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 4, Sizes = "Full",
    Motion = { Pulse = { 0.12, 0.38 }, Period = 6 } },
  { Texture = "HighOrderSkyborneGlow", Point = "BOTTOMINNER", Width = 96, Height = 96, X = -104, Y = -120,
    Color = "Violet", BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 1, Sizes = "Full",
    Motion = { Pulse = { 0.2, 0.55 }, Period = 4.5 } },
  { Texture = "HighOrderSkyborneFeatherPylon", Point = "BOTTOMINNER", Width = 40, Height = 160, X = -76, Y = -24,
    Color = "White", Layer = "ARTWORK", SubLevel = 2, Sizes = "Full" },
  { Texture = "HighOrderSkyborneCrystal", Point = "BOTTOMINNER", Width = 32, Height = 32, X = -72, Y = -152,
    Color = "VioletPale", BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 3, Sizes = "Full",
    Motion = { Pulse = { 0.0, 0.8 }, Period = 4.5, Delay = 1.5 } },
}
-- The crest: standing on the frame above a small bag, inside the top of a full one.
for _, piece in ipairs(crest("Small", -6, 64)) do
  table.insert(ornaments, piece)
end
for _, piece in ipairs(crest("Full", 100, 229)) do
  table.insert(ornaments, piece)
end

ns.RegisterNextTheme({
  Name = "RacesHighOrderSkyborne",
  DisplayName = "Races - High Order Skyborne",
  Description = "A High Order magister's sky-hall: ivory marble, gold and arcane violet on twilight, wind-sigil "
    .. "medallions and a winged crest; the bag descends through parting clouds as sigils lock into its corners, and "
    .. "folds like ceremonial wings to ascend in a column of light and wind.",

  Palette = {
    -- BetterBags Default's names, for a dark theme: a dusk body, ivory text, gold where Default is gold and pale violet
    -- where it is lavender.
    Body = { 0.065, 0.06, 0.095, 1 },
    Wash = { 1, 1, 1, 0 },
    Gold = { 0.81, 0.63, 0.28, 1 },
    GoldLight = { 1, 0.90, 0.59, 1 },
    GoldDeep = { 0.50, 0.36, 0.14, 1 },
    Lavender = { 0.92, 0.80, 1, 1 },
    Text = { 0.93, 0.91, 0.86, 1 },
    TextSoft = { 0.80, 0.78, 0.80, 1 },
    Muted = { 0.66, 0.63, 0.68, 1 },
    Alarm = { 0.96, 0.46, 0.46, 1 },
    SearchHint = { 0.66, 0.63, 0.68, 1 },
    -- The ornaments' shadow and the text's soft shadow.
    Shadow = { 0, 0, 0, 1 },
    TextShadow = { 0, 0, 0, 0.75 },
    Tab = { 0.92, 0.90, 0.85, 1 },
    TabSelected = { 0.81, 0.63, 0.28, 1 },
    Card = { 0.065, 0.06, 0.095, 1 },
    Scrim = { 0.0, 0.0, 0.02, 0.5 },
    SearchFill = { 0.04, 0.035, 0.065, 1 },
    SearchFillFocus = { 0.08, 0.07, 0.12, 1 },
    ButtonIcon = { 0.81, 0.63, 0.28, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 1, 0.90, 0.59, 1 },
    Warbank = { 0.17, 0.44, 0.67, 1 },
    WarbankWash = { 0.17, 0.44, 0.67, 0.0 },
    Guild = { 0.81, 0.63, 0.28, 1 },
    GuildWash = { 0.81, 0.63, 0.28, 0.0 },
    ControlFill = { 0.04, 0.035, 0.065, 1 },
    ControlHover = { 0.08, 0.07, 0.12, 1 },
    ControlPressed = { 0.03, 0.025, 0.05, 1 },
    Track = { 0.22, 0.19, 0.28, 1 },
    Danger = { 0.55, 0.12, 0.16, 1 },
    Crimson = { 0.75, 0.20, 0.24, 1 },
    Emerald = { 0.30, 0.62, 0.48, 1 },
    Sidebar = { 0.04, 0.035, 0.065, 1 },
    Gain = { 0.52, 0.84, 0.66, 1 },
    Capped = { 0.96, 0.46, 0.46, 1 },
    Unaffordable = { 0.96, 0.46, 0.46, 1 },
    -- The theme's own: the dusk, ivory marble, its shade and veins, the gold's three tones, arcane violet (pale, deep),
    -- the banner's cerulean, cloud white, a violet ink for text on marble and gold, white and black.
    Dusk = { 0.065, 0.06, 0.095, 1 },
    Marble = { 0.92, 0.90, 0.85, 1 },
    MarbleShade = { 0.77, 0.75, 0.71, 1 },
    Vein = { 0.59, 0.57, 0.59, 1 },
    GoldPale = { 1, 0.90, 0.59, 1 },
    Violet = { 0.59, 0.27, 0.92, 1 },
    VioletPale = { 0.92, 0.80, 1, 1 },
    VioletDeep = { 0.13, 0.03, 0.28, 1 },
    Cerulean = { 0.17, 0.44, 0.67, 1 },
    Cloud = { 0.93, 0.94, 0.98, 1 },
    Ink = { 0.16, 0.08, 0.28, 1 },
    White = { 1, 1, 1, 1 },
    Black = { 0, 0, 0, 1 },
  },

  Textures = {
    HighOrderSkyborneFeatherPylon = ART .. "pylon.png",
    HighOrderSkyborneLey = ART .. "ley.png",
    HighOrderSkyborneCloudStrip = ART .. "cloudstrip.png",
    HighOrderSkyborneSideCrystal = ART .. "sidecrystal.png",
    HighOrderSkyborneWingletR = ART .. "winglet_r.png",
    HighOrderSkyborneWingletL = ART .. "winglet_l.png",
    HighOrderSkyborneWingletD = ART .. "winglet_d.png",
    HighOrderSkyborneWingletU = ART .. "winglet_u.png",
    HighOrderSkyborneTab = ART .. "tab.png",
    HighOrderSkyborneTabSelected = ART .. "tab_selected.png",
    HighOrderSkyborneButton = ART .. "button.png",
    HighOrderSkyborneButtonPlain = ART .. "button_plain.png",
    HighOrderSkyborneButtonDanger = ART .. "button_danger.png",
    HighOrderSkyborneHot = ART .. "hot.png",
    -- The engine's art (opening and closing); HighOrderSkyborneWindow, HighOrderSkyborneBody, HighOrderSkyborneSigil,
    -- HighOrderSkyborneCrest, HighOrderSkyborneCrystal, HighOrderSkyborneGlow, HighOrderSkyborneMote and
    -- HighOrderSkyborneFeather are drawn at rest too.
    HighOrderSkyborneWindow = ART .. "window.png",
    HighOrderSkyborneBody = ART .. "body.png",
    HighOrderSkyborneCloud = ART .. "cloud.png",
    HighOrderSkyborneSigil = ART .. "sigil.png",
    HighOrderSkyborneRing = ART .. "ring.png",
    HighOrderSkyborneWing = ART .. "wing.png",
    HighOrderSkyborneBeam = ART .. "beam.png",
    HighOrderSkyborneStreak = ART .. "streak.png",
    HighOrderSkyborneCrest = ART .. "crest.png",
    HighOrderSkyborneCrystal = ART .. "crystal.png",
    HighOrderSkyborneGlow = ART .. "glow.png",
    HighOrderSkyborneMote = ART .. "mote.png",
    HighOrderSkyborneFeather = ART .. "feather.png",
  },

  FontShadow = SOFT_SHADOW,
  Fonts = {
    -- Titles in Cinzel Decorative, sections and tabs in Marcellus; the rest the client's.
    Title = titled(22, "Gold"),
    Section = lettered(15, "Text"),
    SectionRecent = lettered(15, "Gold"),
    SectionFree = lettered(14, "Muted"),
    Count = { Color = "Muted", Shadow = false },
    Tab = lettered(14, "Ink", false),
    TabSelected = lettered(14, "Ink", false),
    Footer = { Color = "TextSoft", Shadow = false },
    Empty = titled(18, "Muted"),
    DragHint = { Color = "Text", Shadow = SOFT_SHADOW },
    ConfirmTitle = titled(19, "Gold"),
    ConfirmWarning = { Color = "Alarm" },
    ConfirmHint = { Color = "TextSoft" },
    Search = { Color = "SearchHint", Shadow = false },
    SearchText = { Color = "Text", Shadow = false },
    Price = { Color = "Text", Shadow = SOFT_SHADOW },
    PriceUnaffordable = { Color = "Alarm", Shadow = SOFT_SHADOW },
    VendorName = { Color = "Text", Shadow = false },
    -- The numbers over item icons, on their icons: white with a dark shadow, as the client's own.
    Stack = { Shadow = { Color = "Black", X = 1, Y = -1 } },
    ControlText = { Color = "Text" },
    ControlMuted = { Color = "Muted" },
    ControlHelp = { Color = "Muted" },
    Button = { Color = "Ink", Shadow = false },
    ButtonPrimary = { Color = "Ink", Shadow = false },
    ButtonDanger = { Color = "Marble", Shadow = false },
    Link = { Color = "Gold" },
    LinkHover = { Color = "GoldPale" },
    MenuItem = { Color = "Text" },
    MenuItemSelected = { Color = "Gold" },
    DialogTitle = titled(19, "Gold"),
    DialogText = { Color = "TextSoft" },
    TopTab = lettered(15, "Muted", false),
    TopTabHover = lettered(15, "TextSoft", false),
    TopTabSelected = lettered(15, "Gold", false),
    SettingsBrand = titled(22, "Gold"),
    SettingsNavGroup = lettered(13, "Gold", false),
    SettingsNav = { Color = "TextSoft", Shadow = false },
    SettingsNavHover = { Color = "Text", Shadow = false },
    SettingsNavSelected = { Color = "Ink", Shadow = false },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = titled(24, "Gold"),
    SettingsDescription = { Color = "TextSoft" },
    SettingsSection = lettered(15, "Gold", false),
    SettingsSectionNote = { Color = "Muted" },
    SettingsLabel = { Color = "Text" },
    SettingsText = { Color = "TextSoft" },
    SettingsLink = { Color = "Gold" },
    CurrencyCapped = { Color = "Capped", Shadow = false },
    CurrencyNone = { Color = "Muted" },
    CurrencyName = { Color = "Text" },
    CurrencyGain = { Color = "Gain", Shadow = false },
    CurrencyLoss = { Color = "Muted", Shadow = false },
    CurrencyMore = { Color = "TextSoft" },
  },

  Layout = {
    -- On a full bag the crest stands in the top of the body (its base 100 down, its crystal's tip 6 down): the search
    -- field (108 to 132) and the content (148) start under it. The tabs are marble bars in the feather, at most 92
    -- wide.
    SearchTop = 108,
    ContentTop = 148,
    TabHeight = 28,
    TabSpacing = 6,
    TabMinWidth = 76,
    TabMaxWidth = 92,
    TabHover = 3,
  },

  Motion = {
    -- The engine overlays the panel, so the plain slide under it is quick; sections settle into place softly.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.4, Stagger = 0.035 },
    Ease = { Cascade = "outCubic" },
    Rise = 10,
  },

  Panel = {
    Fill = dusk(),
    Feather = { Color = "Dusk" },
    Wash = false,
    Edge = false,
    DropGlow = { Color = "Violet", Alpha = 0.2, BlendMode = "ADD" },
    Ornaments = ornaments,
    -- Gold motes and pale down falling slowly down the feather and, fainter, behind the items (BetterBags' NextSnow:
    -- flakes only fall). Appearance > Animation > Snow, Leaves and Stars turns it off.
    Snow = {
      Flakes = {
        { Where = "Feather", Texture = "HighOrderSkyborneMote", Count = 7, Size = { 3, 7 }, Fall = { 3, 7 },
          Drift = 3, Wobble = { 4, 0.25 }, Alpha = { 0.25, 0.6 }, Colors = { "Gold", "GoldPale", "VioletPale" },
          BlendMode = "ADD" },
        { Where = "Feather", Texture = "HighOrderSkyborneFeather", Count = 3, Size = { 7, 11 }, Fall = { 4, 8 },
          Drift = 4, Wobble = { 6, 0.3 }, Spin = 30, Alpha = { 0.45, 0.75 }, Colors = { "White" } },
        { Where = "Body", Texture = "HighOrderSkyborneMote", Count = 5, Size = { 2, 5 }, Fall = { 3, 6 }, Drift = 2,
          Wobble = { 4, 0.25 }, Alpha = { 0.05, 0.12 }, Colors = { "Gold", "VioletPale" }, BlendMode = "ADD" },
      },
    },
    -- Opening and closing (this addon's Zephyr engine, themes/next/Zephyr.lua): the window descends through parting
    -- clouds in formation as four sigils lock into its corners; closing, it folds like ceremonial wings and ascends in
    -- a column of light and wind. Never a key named Frame (BetterBags' check reads it as its own).
    Zephyr = {
      Open = {
        Reveal = { 0.72, 0.88 }, Away = { 0.88, 1.06 }, Margin = 120,
        -- Two banks of cloud parting like curtains (rows at cloud.png's own aspect, up to Rows of them).
        Clouds = { Texture = "HighOrderSkyborneCloud", Color = "Cloud", Alpha = 0.95, Rows = 14, Thin = 0.35,
          Time = { 0, 0.5 } },
        -- The window coming down out of them (a full bag, with no room above it, a Short way).
        Descent = { Texture = "HighOrderSkyborneBody", Color = "White", Tile = 256, Columns = 3, Drop = 100, Short = 40,
          Time = { 0.04, 0.4 } },
        -- The rest frame (window.png) and its rest pieces the slices do not hold; the corner sigils are not here: the
        -- sigils fly in to take their place.
        Chrome = { Texture = "HighOrderSkyborneWindow", Color = "White", Slice = { 24, 24, 24, 24 }, Canvas = 256,
          Full = { Inner = { Out = 16, Width = 24 }, Outer = { Out = 16, Width = 0 }, Top = { Out = 16, Width = 24 },
            Bottom = { Out = 16, Width = 24 } },
          Small = { Inner = { Out = 16, Width = 24 }, Outer = { Out = 16, Width = 24 }, Top = { Out = 16, Width = 24 },
            Bottom = { Out = 16, Width = 24 } },
          Studs = {
            Full = {
              { Texture = "HighOrderSkyborneWingletR", Color = "White",
                Point = "TOPINNER", Width = 48, Height = 12, X = 4, Y = -14 },
              { Texture = "HighOrderSkyborneWingletD", Color = "White",
                Point = "TOPINNER", Width = 12, Height = 48, X = -14, Y = 4 },
              { Texture = "HighOrderSkyborneWingletR", Color = "White",
                Point = "BOTTOMINNER", Width = 48, Height = 12, X = 4, Y = 14 },
              { Texture = "HighOrderSkyborneWingletU", Color = "White",
                Point = "BOTTOMINNER", Width = 12, Height = 48, X = -14, Y = -4 },
              { Texture = "HighOrderSkyborneSideCrystal", Color = "White",
                Point = "TOPINNER", Width = 64, Height = 16, X = 197, Y = -16 },
              { Texture = "HighOrderSkyborneSideCrystal", Color = "White",
                Point = "BOTTOMINNER", Width = 64, Height = 16, X = 197, Y = 16 },
            },
            Small = {
              { Texture = "HighOrderSkyborneWingletR", Color = "White",
                Point = "TOPINNER", Width = 48, Height = 12, X = 4, Y = -14 },
              { Texture = "HighOrderSkyborneWingletD", Color = "White",
                Point = "TOPINNER", Width = 12, Height = 48, X = -14, Y = 4 },
              { Texture = "HighOrderSkyborneWingletR", Color = "White",
                Point = "BOTTOMINNER", Width = 48, Height = 12, X = 4, Y = 14 },
              { Texture = "HighOrderSkyborneWingletU", Color = "White",
                Point = "BOTTOMINNER", Width = 12, Height = 48, X = -14, Y = -4 },
              { Texture = "HighOrderSkyborneWingletL", Color = "White",
                Point = "TOPOUTER", Width = 48, Height = 12, X = 4, Y = -14 },
              { Texture = "HighOrderSkyborneWingletD", Color = "White",
                Point = "TOPOUTER", Width = 12, Height = 48, X = -14, Y = 4 },
              { Texture = "HighOrderSkyborneWingletL", Color = "White",
                Point = "BOTTOMOUTER", Width = 48, Height = 12, X = 4, Y = 14 },
              { Texture = "HighOrderSkyborneWingletU", Color = "White",
                Point = "BOTTOMOUTER", Width = 12, Height = 48, X = -14, Y = -4 },
            },
          },
        },
        -- Four sigils (two on a full bag) in formation onto the corner medallions (12 in from window.png's corner
        -- slice's outer edges), drawn 28 across and never turned over, as the rest corner sigils.
        Sigils = { Texture = "HighOrderSkyborneSigil", Color = "White", Size = 28, Center = { X = 12, Y = 12 },
          Mirror = false, Reach = 90, Sweep = 70, Stagger = 0.08, Ring = "HighOrderSkyborneRing",
          Glint = "HighOrderSkyborneCrystal", Light = "GoldPale", Life = 0.3, Time = { 0.4, 0.7 } },
        -- A violet ley line traced round the frame (beam.png's even middle band).
        Ley = { Texture = "HighOrderSkyborneBeam", Color = "Violet", Alpha = 1, Width = 10, Time = { 0.4, 0.88 } },
        -- The crest settling into its rest place (crest(...) above), its glow on its crystal, 80 above its base.
        Crest = { Texture = "HighOrderSkyborneCrest", Color = "White", Size = 96, Small = { X = 64, Y = 6 },
          Full = { X = 229, Y = -100 }, Rise = 24, Halo = "HighOrderSkyborneGlow",
          Glow = { Size = 72 / 96, Rise = 80 / 96, Alpha = 0.425, Color = "Violet" },
          Spark = "HighOrderSkyborneCrystal",
          Crystal = { X = 0.5, Y = 80 / 96 }, Light = "VioletPale", Time = { 0.4, 0.58 } },
      },
      Close = {
        Hide = 0.27, Vanish = { 0.12, 0.27 }, Margin = 160,
        Sheet = { Texture = "HighOrderSkyborneBody", Color = "White", Tile = 256, In = { 0, 0.12 } },
        -- The rest frame with every rest piece on it, the corner sigils too (never turned over).
        Chrome = { Texture = "HighOrderSkyborneWindow", Color = "White", Slice = { 24, 24, 24, 24 }, Canvas = 256,
          Full = { Inner = { Out = 16, Width = 24 }, Outer = { Out = 16, Width = 0 }, Top = { Out = 16, Width = 24 },
            Bottom = { Out = 16, Width = 24 } },
          Small = { Inner = { Out = 16, Width = 24 }, Outer = { Out = 16, Width = 24 }, Top = { Out = 16, Width = 24 },
            Bottom = { Out = 16, Width = 24 } },
          Studs = {
            Full = {
              { Texture = "HighOrderSkyborneWingletR", Color = "White",
                Point = "TOPINNER", Width = 48, Height = 12, X = 4, Y = -14 },
              { Texture = "HighOrderSkyborneWingletD", Color = "White",
                Point = "TOPINNER", Width = 12, Height = 48, X = -14, Y = 4 },
              { Texture = "HighOrderSkyborneWingletR", Color = "White",
                Point = "BOTTOMINNER", Width = 48, Height = 12, X = 4, Y = 14 },
              { Texture = "HighOrderSkyborneWingletU", Color = "White",
                Point = "BOTTOMINNER", Width = 12, Height = 48, X = -14, Y = -4 },
              { Texture = "HighOrderSkyborneSideCrystal", Color = "White",
                Point = "TOPINNER", Width = 64, Height = 16, X = 197, Y = -16 },
              { Texture = "HighOrderSkyborneSideCrystal", Color = "White",
                Point = "BOTTOMINNER", Width = 64, Height = 16, X = 197, Y = 16 },
              { Texture = "HighOrderSkyborneSigil", Color = "White",
                Point = "TOPINNER", Width = 28, Height = 28, X = -18, Y = -18, Mirror = false },
              { Texture = "HighOrderSkyborneSigil", Color = "White",
                Point = "BOTTOMINNER", Width = 28, Height = 28, X = -18, Y = 18, Mirror = false },
            },
            Small = {
              { Texture = "HighOrderSkyborneWingletR", Color = "White",
                Point = "TOPINNER", Width = 48, Height = 12, X = 4, Y = -14 },
              { Texture = "HighOrderSkyborneWingletD", Color = "White",
                Point = "TOPINNER", Width = 12, Height = 48, X = -14, Y = 4 },
              { Texture = "HighOrderSkyborneWingletR", Color = "White",
                Point = "BOTTOMINNER", Width = 48, Height = 12, X = 4, Y = 14 },
              { Texture = "HighOrderSkyborneWingletU", Color = "White",
                Point = "BOTTOMINNER", Width = 12, Height = 48, X = -14, Y = -4 },
              { Texture = "HighOrderSkyborneWingletL", Color = "White",
                Point = "TOPOUTER", Width = 48, Height = 12, X = 4, Y = -14 },
              { Texture = "HighOrderSkyborneWingletD", Color = "White",
                Point = "TOPOUTER", Width = 12, Height = 48, X = -14, Y = 4 },
              { Texture = "HighOrderSkyborneWingletL", Color = "White",
                Point = "BOTTOMOUTER", Width = 48, Height = 12, X = 4, Y = 14 },
              { Texture = "HighOrderSkyborneWingletU", Color = "White",
                Point = "BOTTOMOUTER", Width = 12, Height = 48, X = -14, Y = -4 },
              { Texture = "HighOrderSkyborneSigil", Color = "White",
                Point = "TOPINNER", Width = 28, Height = 28, X = -18, Y = -18, Mirror = false },
              { Texture = "HighOrderSkyborneSigil", Color = "White",
                Point = "BOTTOMINNER", Width = 28, Height = 28, X = -18, Y = 18, Mirror = false },
              { Texture = "HighOrderSkyborneSigil", Color = "White",
                Point = "TOPOUTER", Width = 28, Height = 28, X = -18, Y = -18, Mirror = false },
              { Texture = "HighOrderSkyborneSigil", Color = "White",
                Point = "BOTTOMOUTER", Width = 28, Height = 28, X = -18, Y = 18, Mirror = false },
            },
          },
        },
        -- The crest where it rests, its glow (72 across) and its crystal's glint (32) at their pulses' middles.
        Crest = { Texture = "HighOrderSkyborneCrest", Color = "White", Size = 96, Small = { X = 64, Y = 6 },
          Full = { X = 229, Y = -100 }, Halo = "HighOrderSkyborneGlow",
          Glow = { Size = 72 / 96, Rise = 80 / 96, Alpha = 0.425, Color = "Violet" },
          Spark = "HighOrderSkyborneCrystal",
          Shine = { Size = 32 / 96, Rise = 80 / 96, Alpha = 0.375 }, Light = "VioletPale", Time = { 0.27, 0.45 } },
        -- The halves folding toward the middle, the wings unfolding over them.
        Fold = { Columns = 4, Angle = 66, Time = { 0.27, 0.66 } },
        Wings = { Texture = "HighOrderSkyborneWing", Color = "White", Height = 1 },
        -- The folded column rising (a full bag a Short way off the screen's top).
        Ascend = { Rise = 600, Short = 60, Time = { 0.66, 1.3 } },
        Beam = { Texture = "HighOrderSkyborneBeam", Color = "VioletPale", Alpha = 0.8, Width = 90,
          Time = { 0.55, 1.45 } },
        Streaks = { Texture = "HighOrderSkyborneStreak", Color = "Cloud", Alpha = 0.7, Count = 6, Width = 12,
          Length = 220, Rise = 520, Spread = 70, Life = { 0.35, 0.5 }, Time = { 0.6, 1.4 } },
        Feathers = { Texture = "HighOrderSkyborneFeather", Color = "White", Count = 3, Size = 44, Fall = 120,
          Drift = 40, Sway = 25, Life = { 0.6, 0.85 }, Time = { 0.6, 1.5 } },
        Motes = { Texture = "HighOrderSkyborneMote", Color = "GoldPale", Count = 6, Size = 12, Rise = 180, Spread = 40,
          Life = { 0.4, 0.6 }, Time = { 0.6, 1.5 } },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "Violet", Alpha = 0.16, X = 24, Y = 14, BlendMode = "ADD" },
    -- A fine gold line out of the window, and a mote of violet light gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Gold", BlendMode = "BLEND",
      Glow = { { 0, 0.85 }, { 2, 0.22 }, { -2, 0.22 } } },
    Spark = { Texture = "HighOrderSkyborneMote", Size = 22, Growth = 10, Color = "VioletPale", BlendMode = "ADD" },
    Cloud = false,
    -- Gold glyphs, paler under the pointer, a faint violet plate with a gold rim over them.
    Buttons = { Color = "Gold", HoverColor = "GoldPale", ArtColor = "White", ArtHoverColor = "White",
      Icons = {
        closeButton = { Highlight = { Texture = "HighOrderSkyborneHot", BlendMode = "BLEND", Alpha = 1 } },
        settingsButton = { Highlight = { Texture = "HighOrderSkyborneHot", BlendMode = "BLEND", Alpha = 1 } },
        sortButton = { Highlight = { Texture = "HighOrderSkyborneHot", BlendMode = "BLEND", Alpha = 1 } },
        bagsButton = { Highlight = { Texture = "HighOrderSkyborneHot", BlendMode = "BLEND", Alpha = 1 } },
        sizeButtonFull = { Highlight = { Texture = "HighOrderSkyborneHot", BlendMode = "BLEND", Alpha = 1 } },
        sizeButtonSmall = { Highlight = { Texture = "HighOrderSkyborneHot", BlendMode = "BLEND", Alpha = 1 } },
      } },
  },

  -- A dusk field with a gold edge.
  Search = {
    Fill = { Color = "SearchFill" },
    FocusFill = { Color = "SearchFillFocus" },
    Edge = { Color = "Gold", Size = 1, Idle = 0.45, Hover = 0.7, Focus = 1 },
    Icon = { Color = "Gold", Idle = 0.85, Active = 1, FocusColor = "GoldPale" },
  },

  Sections = {
    Line = { Color = "Gold", From = 0.7, To = 0.05, Size = 1 },
    Highlight = { Color = "Violet", From = 0.12, To = 0 },
  },

  -- Marble bars with a gold rim, rounded where they stick out; the chosen one gold leaf; their names in violet ink.
  Tabs = {
    Fill = { Texture = "HighOrderSkyborneTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "HighOrderSkyborneTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Violet", BlendMode = "ADD", Drop = 0.3, Pulse = 0.6 },
  },

  Footer = {
    Line = { Color = "Gold", Inner = 0.7, Outer = 0.05, Size = 1 },
  },

  -- Crystal glints, gold and violet light on the dusk.
  Sparkles = {
    Texture = "HighOrderSkyborneCrystal",
    BlendMode = "ADD",
    Colors = { "Gold", "GoldPale", "VioletPale", "White" },
    TwinkleSpeed = 3,
    TwinkleDepth = 0.5,
    Shrink = 0.3,
    Cloud = false,
    Ribbon = false,
  },

  Chain = { Color = "Gold", BeadColor = "VioletPale", KnotColor = "Gold" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.5 } },

  Dock = {
    Card = dusk(),
    Glow = { Color = "Violet" },
  },

  Currency = {
    Bar = { Track = { Color = "White", Alpha = 0.08 }, Fill = { Color = "Gold", Alpha = 0.9 },
      Capped = { Color = "Crimson" } },
    Hover = { Color = "Gold", Alpha = 0.06 },
    Drop = { Color = "Violet", Alpha = 0.3 },
    Slot = { Color = "TextSoft" },
    Tracker = {
      Fill = dusk(),
      Edge = { Color = "GoldDeep", Alpha = 1 },
    },
  },

  -- The settings window on the dusk: a darker sidebar, gold lines, the chosen page gold leaf.
  Settings = {
    Fill = dusk(),
    Wash = false,
    Edge = { Color = "GoldDeep", Alpha = 1 },
    Sidebar = { Fill = { Color = "Sidebar", Alpha = 1 }, Line = { Color = "GoldDeep", Alpha = 1 } },
    Brand = { IconColor = "Gold", Line = { Color = "Gold", Alpha = 0.6 } },
    Search = { IconColor = "Gold" },
    Back = { IconColor = "Gold" },
    Nav = {
      Indicator = false,
      SelectedFill = { Color = "Gold", Alpha = 1 },
      HoverFill = { Color = "Violet", Alpha = 0.12 },
    },
    Header = { Close = { Color = "Gold", HoverColor = "GoldPale" } },
    Content = {
      Card = { Color = "VioletPale", Alpha = 0.04 },
      Divider = { Color = "GoldDeep", Alpha = 0.8 },
      Hover = { Color = "Violet", Alpha = 0.07 },
    },
    Footer = { Line = { Color = "GoldDeep", Alpha = 1 } },
    Cards = {
      Fill = { Color = "VioletPale", Alpha = 0.05 }, HoverFill = { Color = "VioletPale", Alpha = 0.09 },
      Edge = { Color = "GoldDeep", Alpha = 1 }, SelectedEdge = { Color = "Gold", Alpha = 1 },
    },
    Categories = {
      Indicator = false,
      SelectedFill = { Color = "VioletDeep", Alpha = 0.8 },
      HoverFill = { Color = "Violet", Alpha = 0.08 },
    },
    BagCategories = {
      Fill = { Color = "VioletPale", Alpha = 0.04 },
      HoverFill = { Color = "VioletPale", Alpha = 0.07 },
    },
  },

  Controls = {
    ScrollBar = {
      Track = { Color = "Gold", Alpha = 0.05 }, Thumb = { Color = "Gold", Alpha = 0.4 },
      ThumbHover = { Color = "Gold", Alpha = 0.6 }, ThumbDrag = { Color = "GoldPale", Alpha = 0.7 },
    },
    -- A round switch: a violet track when on, an ivory knob with a soft shadow.
    Toggle = {
      Style = "Round", Width = 32, Height = 18, TrackHeight = 18, KnobSize = 14,
      KnobShadow = { Texture = "Glow", Color = "Black", Alpha = 0.5, Spread = 2 },
      Off = { Color = "Track" }, On = { Color = "Violet", Alpha = 1 },
      Knob = { Color = "Marble" }, KnobOn = { Color = "White" }, Hover = { Color = "Gold", Alpha = 0.1 },
    },
    -- Every art spec sets its Alpha (themes merge with Default key by key; Default's Primary and Danger fills are faint
    -- colours).
    Button = {
      Plain = {
        Fill = plate("HighOrderSkyborneButtonPlain", { 0.94, 0.94, 0.94, 1 }),
        HoverFill = plate("HighOrderSkyborneButtonPlain", "White"),
        PressedFill = plate("HighOrderSkyborneButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("HighOrderSkyborneButton", { 0.94, 0.94, 0.94, 1 }),
        HoverFill = plate("HighOrderSkyborneButton", "White"),
        PressedFill = plate("HighOrderSkyborneButton", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("HighOrderSkyborneButtonDanger", { 0.94, 0.94, 0.94, 1 }),
        HoverFill = plate("HighOrderSkyborneButtonDanger", "White"),
        PressedFill = plate("HighOrderSkyborneButtonDanger", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "GoldDeep" } },
    Slider = { Fill = { Color = "Violet" }, Thumb = { Color = "Gold" }, ThumbHover = { Color = "GoldPale" } },
    Dropdown = { Edge = { Color = "GoldDeep" }, Chevron = { Color = "Gold" } },
    Menu = {
      Fill = dusk(),
      Edge = { Color = "GoldDeep", Alpha = 1 },
      HoverFill = { Color = "Violet", Alpha = 0.18 },
      Check = { Color = "Gold" },
    },
    Swatch = { Edge = { Color = "GoldDeep", Alpha = 1 }, HoverEdge = { Color = "Gold", Alpha = 1 } },
    TopTabs = { Indicator = { Color = "Gold" }, Line = { Color = "GoldDeep", Alpha = 1 } },
    ItemGrid = {
      CommonEdge = { Color = "GoldDeep", Alpha = 1 },
      Hover = { Color = "Violet", Alpha = 0.18 },
    },
    Dialog = {
      Card = dusk(),
      Edge = { Color = "Gold", Alpha = 1 },
    },
  },

  Vendor = {
    Highlight = { 0.59, 0.27, 0.92, 0.18 },
    CardFill = { 0.92, 0.80, 1, 0.03 },
    CardHover = { 0.92, 0.80, 1, 0.07 },
  },

  -- Item buttons as dusk cells: the icon cropped, a deep gold edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.045, 0.04, 0.07, 1 }, BorderColor = { 0.40, 0.30, 0.14, 1 }, EdgeSize = 1 },
    Highlight = { Color = { 0.59, 0.27, 0.92, 0.22 } },
    Pushed = { Color = { 0, 0, 0, 0.35 } },
  },
})
