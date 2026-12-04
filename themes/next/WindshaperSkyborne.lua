local _, ns = ...

-- Races - Windshaper Skyborne, for BetterBags Next: a shaman's storm-sky, wild, windswept and luminous. The research
-- read (2026-11-28: Blizzard's "WoW: Forever Meet the New Skyborne"; the Warcraft wiki's "Skyborne"), as quoted: "The
-- Windshapers are the descendants of the first shen'dorei high elves to receive the wind spirits' gift of elemental
-- skysight."; "Horde-aligned Skyborne embrace elemental traditions and gain access to the Shaman class"; "blending
-- classic Warcraft aesthetics with elemental architecture"; "two different jewelry colors (silver or gold)". Of the
-- Windshapers, "the Windshapers descend from the kaldorei citizens and maintain a closer relationship with the
-- elemental traditions of their ancestors"; "The shaman of the Windshapers are the spiritual leaders of the Skyborne";
-- "The Windshapers trusted the spirits"; of ley lines, "which the High Order regarded as valuable sources of arcane
-- energy and the Windshapers considered scars upon the land"; of the standing stones in the Shen'dar Highlands, "a
-- sacred site of elemental magic"; and "Elaadrin Evengale and Ayessa Dawnsinger, the leaders of the High Order and
-- Windshapers respectively". The sources give no Windshaper faction colour, heraldry, marking or architecture: the
-- palette (cerulean enamel, silver, cloud white, the windstone's pale cyan) and the wind sigil come from this addon's
-- classic Windshaper theme; the standing stone, the storm, the windstones, the lightning and both animations are this
-- theme's own reading of "elemental traditions", "wind spirits", "a sacred site of elemental magic" and the Shaman
-- class. No ley lines (they are scars to the Windshapers). Every drawing is this addon's own; no game file is copied.
-- Nothing hangs (no banners or cloth).
--   The Skyborne family (§56; High Order defines it, this is its untamed side): the same window.png geometry (a 9-slice
--     of Slice 24 drawn 16 out and 8 in, round medallions in its corners, centres 4 out of the body's corner, radius
--     10.5, sigil.png drawn 28 across coinciding), the same cloud drawing (cloud_bank), the same feather drawing
--     (Feather), the same wind sigil, the same crest placement (TOPINNER, its middle 64 from the inner edge on a small
--     bag and 229 on a full one). The generator imports those helpers from High Order's (tools/next_highorderskyborne.py)
--     and restyles them. Windshaper is the free side: asymmetric, everything blowing one way (from the inner side
--     toward the outer), loose feathers at odd angles, torn storm clouds, cerulean and silver, the windstone's cyan.
--   At rest: a deep storm-slate body with faint swirling wind currents and a few eddies, quiet behind items. Round it a
--     cerulean enamel band between thin silver rails, silver wind curls inlaid along it all blowing one way round the
--     frame (up the inner side, along the top toward the outer side, down the outer side, back along the bottom), a deep
--     cerulean line at the body's edge and a silver hairline inside; at each corner a silver medallion of cerulean enamel,
--     a silver wind curl swirling about a glowing windstone; small silver feathers caught on the bands; a windstone in a
--     silver setting on the bottom band, glinting. The crest (the classic Windshaper crest redrawn: a cerulean shield,
--     the silver wind sigil with a windstone in its curl, a silver finial and scrolls, plumes streaming downwind, its
--     windstone's light pulsing) stands on the frame near a small bag's inner corner and inside the top of a full one. In
--     the feather a weathered standing stone, leaning a little, carved with the wind spiral, its windstone glowing and
--     glinting, wisps of wind spiralling up round it, torn clouds rising past; loose feathers and windblown motes
--     drifting out into the world, a gust sweeping across now and then. Tabs of cerulean enamel with a silver rim, the
--     chosen one polished silver; buttons silver, enamel or storm-crimson with a silver rim.
--   Opening and closing (this addon's Tempest engine, themes/next/Tempest.lua): a gust whips scattered feathers, clouds
--     and the window's own pieces together into place; closing, a howling cyclone tears it apart and flings the pieces
--     off into a storm.
--   Text: titles in Uncial Antiqua (fonts/voidelf), sections and tabs in Tenor Sans (fonts/earthen), both SIL Open Font
--     License, used by path; a character map reader found every accented letter of the eight Latin locales in both, so
--     other locales draw the client's font; the rest in the client's font. No other theme pairs them. Body text keeps at
--     least 7:1 on the storm (Text about 17:1, TextSoft about 12:1, Muted about 8:1, Silver about 10:1).
-- This is a dark theme: the palette redefines BetterBags Default's names for light text on a storm body. The art is
-- tools/next_windshaperskyborne.py's; ornaments are drawn for a bag whose inner side is on the left (the backpack) and
-- BetterBags mirrors them for the bank (the wind then blows the other way round), except the corner sigils
-- (Mirror = false: the curl keeps its turn).
--
-- The frame's geometry: window.png is a 9-slice source (Slice 24 on every side, its centre clear) drawn round the body
-- grown 16 on every side, so each band lies 16 out of the body and 8 in. The rest frame is the same file: its four
-- corners 24 x 24 at 16 out (TexCoords crop each corner slice), its edge slices stretched along the sides between them.
-- The curls are spans 16 wide over the band (16 out to the body's edge), their art repeating every 128 along it. A small
-- bag has all four bands; a full bag the inner band and the top and bottom bands, whose outer parts lie off the screen.
-- The crest: crest.png (its shield's point on its bottom row) drawn 96 x 96, its windstone's middle 44.9 from its left
-- and 48.3 below its top. On a full bag (458 across) its middle is over the body's middle (229), its base 100 below the
-- body's top; on a small bag, whose width the player sets, its middle is 64 from the inner edge, its base 6 above the top.
local ART = ns.NEXT_TEXTURES .. "WindshaperSkyborne\\"
local TITLE_FONT = ns.FONTS .. "voidelf\\UncialAntiqua-Regular.ttf"
local TEXT_FONT = ns.FONTS .. "earthen\\TenorSans-Regular.ttf"
-- The locales whose alphabets both fonts cover (Latin; checked from their character maps).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

-- Silver and cloud white on storm: a soft dark shadow under it.
local SOFT_SHADOW = { Color = "TextShadow", X = 1, Y = -1 }

-- A title role in Uncial Antiqua, or a smaller one in Tenor Sans.
local function titled(size, color, shadow)
  return { File = TITLE_FONT, Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and SOFT_SHADOW or shadow }
end

local function lettered(size, color, shadow)
  return { File = TEXT_FONT, Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and SOFT_SHADOW or shadow }
end

-- A control in its art (the silver push button, the enamel one, the crimson one), in three pieces whatever its width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- The storm body, tiled at its own size, for every surface.
local function storm()
  return { Texture = "WindshaperSkyborneBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

-- The frame: window.png's slices (24 of its 256 pixels), at 16 out from the body.
local E0, E1 = 24 / 256, 232 / 256
local function frame(spec)
  spec.Texture, spec.Color, spec.Layer, spec.SubLevel = "WindshaperSkyborneWindow", "White", "ARTWORK", 3
  return spec
end

-- A corner sigil over the frame's medallion (28 square, its top left 18 out on both axes), never flipped.
local function sigil(point, y, sizes)
  return { Texture = "WindshaperSkyborneSigil", Point = point, Width = 28, Height = 28, X = -18, Y = y,
    Color = "White", Mirror = false, Layer = "ARTWORK", SubLevel = 5, Sizes = sizes }
end

-- The current: silver wind curls over a band (16 out to the body's edge), repeating every 128 along it, between the
-- corner slices (Start 8) and to the far corner slice (End 8) or past the screen's edge (End -16).
local function current(file, point, finish, sizes)
  local across = point == "TOP" or point == "BOTTOM"
  return { Texture = file, Point = point, Width = (not across) and 16 or nil, Height = across and 16 or nil,
    X = (not across) and -16 or nil, Y = point == "TOP" and -16 or (point == "BOTTOM" and 16 or nil), Start = 8,
    End = finish, Tile = 128, Color = "White", Alpha = 1, Layer = "ARTWORK", SubLevel = 4, Sizes = sizes }
end

-- The windstone in its silver setting on the bottom band (64 x 16, 16 out to the body's edge), x from the inner edge,
-- and its glint (24) over its stone (23 from the setting's inner end, 8 out).
local function mount(x, sizes)
  return {
    { Texture = "WindshaperSkyborneMount", Point = "BOTTOMINNER", Width = 64, Height = 16, X = x, Y = 16,
      Color = "White", Alpha = 1, Layer = "ARTWORK", SubLevel = 5, Sizes = sizes },
    { Texture = "WindshaperSkyborneWindstone", Point = "BOTTOMINNER", Width = 24, Height = 24, X = x + 11, Y = 20,
      Color = "Windstone", BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 6, Sizes = sizes,
      Motion = { Pulse = { 0.05, 0.6 }, Period = 5, Delay = 2 } },
  }
end

-- The crest at a size: the windstone's light breathing behind its stone (48 across), the crest, a glint over the stone
-- (24). base is the crest's base line below the body's top (negative: above it); mid is its middle from the body's inner
-- edge. Ornaments cannot centre a fixed-size piece (BetterBags next/ornaments.lua: TOP and BOTTOM are stretched bands),
-- so a full bag (always 458 across) has it in the middle (229), a small bag, which the player sizes, near the inner
-- corner (64). The windstone's middle is 3 left of the crest's middle and 48 below its top: (mid - 3, base - 48).
local function crest(sizes, base, mid)
  return {
    { Texture = "WindshaperSkyborneGlow", Point = "TOPINNER", Width = 48, Height = 48, X = mid - 27, Y = base - 72,
      Color = "Windstone", BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 4, Sizes = sizes,
      Motion = { Pulse = { 0.25, 0.65 }, Period = 4.5 } },
    { Texture = "WindshaperSkyborneCrest", Point = "TOPINNER", Width = 96, Height = 96, X = mid - 48, Y = base - 96,
      Color = "White", Alpha = 1, Layer = "ARTWORK", SubLevel = 6, Sizes = sizes },
    { Texture = "WindshaperSkyborneWindstone", Point = "TOPINNER", Width = 24, Height = 24, X = mid - 15,
      Y = base - 60, Color = "Windstone", BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 7, Sizes = sizes,
      Motion = { Pulse = { 0.05, 0.7 }, Period = 4.5 } },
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
  -- The current round the frame: up the inner band, along the top toward the outer side, down the outer band, back
  -- along the bottom.
  current("WindshaperSkyborneCurrentU", "INNER", 8),
  current("WindshaperSkyborneCurrentR", "TOP", -16, "Full"),
  current("WindshaperSkyborneCurrentL", "BOTTOM", -16, "Full"),
  current("WindshaperSkyborneCurrentR", "TOP", 8, "Small"),
  current("WindshaperSkyborneCurrentL", "BOTTOM", 8, "Small"),
  current("WindshaperSkyborneCurrentD", "OUTER", 8, "Small"),
  -- The corner sigils over the medallions, upright on either side.
  sigil("TOPINNER", -18),
  sigil("BOTTOMINNER", 18),
  sigil("TOPOUTER", -18, "Small"),
  sigil("BOTTOMOUTER", 18, "Small"),
  -- Small silver feathers caught on the bands, blowing downwind: on the top band near the inner corner (40 x 20, 18 out
  -- to 2 in), on the inner band low down (20 x 40, 18 out to 2 in, 96 to 136 up).
  { Texture = "WindshaperSkyborneCaughtH", Point = "TOPINNER", Width = 40, Height = 20, X = 40, Y = -18,
    Color = "White", Alpha = 1, Layer = "ARTWORK", SubLevel = 5 },
  { Texture = "WindshaperSkyborneCaughtV", Point = "BOTTOMINNER", Width = 20, Height = 40, X = -18, Y = -96,
    Color = "White", Alpha = 1, Layer = "ARTWORK", SubLevel = 5 },
  -- In the feather (a full bag): torn clouds rising past (a tiled span, Scroll moving its art within its tile, 108 to 4
  -- out; Scroll only runs along a side span's tiles, so they rise rather than scud across); at its foot the standing stone
  -- (40 x 160: 76 to 36 out, 24 to 184 up), its windstone's middle 53 out and 144 up, its light breathing behind it and a
  -- glint over it; wisps of wind spiralling up round it (96 x 192: 104 to 8 out, 8 to 200 up), breathing slowly.
  { Texture = "WindshaperSkyborneCloudStrip", Point = "INNER", Width = 104, Tile = 512, X = -108, Color = "Cloud",
    Alpha = 0.3, Layer = "BACKGROUND", SubLevel = 3, Sizes = "Full", Motion = { Scroll = { Y = -9 } } },
  { Texture = "WindshaperSkyborneStoneWind", Point = "BOTTOMINNER", Width = 96, Height = 192, X = -104, Y = -8,
    Color = "Windstone", BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 4, Sizes = "Full",
    Motion = { Pulse = { 0.12, 0.42 }, Period = 5.5 } },
  { Texture = "WindshaperSkyborneGlow", Point = "BOTTOMINNER", Width = 72, Height = 72, X = -89, Y = -108,
    Color = "Windstone", BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 1, Sizes = "Full",
    Motion = { Pulse = { 0.15, 0.5 }, Period = 4.5 } },
  { Texture = "WindshaperSkyborneStone", Point = "BOTTOMINNER", Width = 40, Height = 160, X = -76, Y = -24,
    Color = "White", Alpha = 1, Layer = "ARTWORK", SubLevel = 2, Sizes = "Full" },
  { Texture = "WindshaperSkyborneWindstone", Point = "BOTTOMINNER", Width = 24, Height = 24, X = -65, Y = -132,
    Color = "Windstone", BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 3, Sizes = "Full",
    Motion = { Pulse = { 0.0, 0.8 }, Period = 4.5, Delay = 1.5 } },
}
-- The windstone setting: the middle of a full bag's bottom band, under the crest on a small one.
for _, piece in ipairs(mount(197, "Full")) do
  table.insert(ornaments, piece)
end
for _, piece in ipairs(mount(32, "Small")) do
  table.insert(ornaments, piece)
end
-- The crest: standing on the frame above a small bag, inside the top of a full one.
for _, piece in ipairs(crest("Small", -6, 64)) do
  table.insert(ornaments, piece)
end
for _, piece in ipairs(crest("Full", 100, 229)) do
  table.insert(ornaments, piece)
end

ns.RegisterNextTheme({
  Name = "RacesWindshaperSkyborne",
  DisplayName = "Races - Windshaper Skyborne",
  Description = "A Windshaper shaman's storm-sky: cerulean enamel and silver on storm slate, windstone medallions, wind "
    .. "curls blowing round the frame and a sacred standing stone; a gust whips feathers, clouds and the window's pieces "
    .. "together to open it, and a howling cyclone tears it apart into the storm to close it.",

  Palette = {
    -- BetterBags Default's names, for a dark theme: a storm body, cloud-white text, silver where Default is gold and
    -- the windstone's cyan where it is lavender.
    Body = { 0.055, 0.085, 0.13, 1 },
    Wash = { 1, 1, 1, 0 },
    Gold = { 0.74, 0.80, 0.88, 1 },
    GoldLight = { 0.96, 0.98, 1, 1 },
    GoldDeep = { 0.30, 0.33, 0.38, 1 },
    Lavender = { 0.69, 0.93, 1, 1 },
    Text = { 0.92, 0.95, 0.98, 1 },
    TextSoft = { 0.78, 0.84, 0.90, 1 },
    Muted = { 0.62, 0.69, 0.77, 1 },
    Alarm = { 0.98, 0.50, 0.50, 1 },
    SearchHint = { 0.62, 0.69, 0.77, 1 },
    -- The ornaments' shadow and the text's soft shadow.
    Shadow = { 0, 0, 0, 1 },
    TextShadow = { 0, 0, 0, 0.75 },
    Tab = { 0.22, 0.5, 0.7, 1 },
    TabSelected = { 0.74, 0.80, 0.88, 1 },
    Card = { 0.055, 0.085, 0.13, 1 },
    Scrim = { 0.0, 0.01, 0.03, 0.5 },
    SearchFill = { 0.035, 0.055, 0.09, 1 },
    SearchFillFocus = { 0.07, 0.11, 0.16, 1 },
    ButtonIcon = { 0.74, 0.80, 0.88, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 0.69, 0.93, 1, 1 },
    Warbank = { 0.22, 0.5, 0.7, 1 },
    WarbankWash = { 0.22, 0.5, 0.7, 0.0 },
    Guild = { 0.74, 0.80, 0.88, 1 },
    GuildWash = { 0.74, 0.80, 0.88, 0.0 },
    ControlFill = { 0.035, 0.055, 0.09, 1 },
    ControlHover = { 0.07, 0.11, 0.16, 1 },
    ControlPressed = { 0.025, 0.04, 0.065, 1 },
    Track = { 0.16, 0.24, 0.33, 1 },
    Danger = { 0.52, 0.13, 0.17, 1 },
    Crimson = { 0.72, 0.22, 0.26, 1 },
    Emerald = { 0.30, 0.66, 0.58, 1 },
    Sidebar = { 0.035, 0.055, 0.09, 1 },
    Gain = { 0.55, 0.88, 0.80, 1 },
    Capped = { 0.98, 0.50, 0.50, 1 },
    Unaffordable = { 0.98, 0.50, 0.50, 1 },
    -- The theme's own (the engine's data names these too): the storm and its lighter slate, cerulean enamel (and its
    -- deep), silver (pale, deep), cloud white and its shade, the windstone's pale cyan, lightning, ink for text on silver,
    -- white and black.
    Storm = { 0.055, 0.085, 0.13, 1 },
    StormLight = { 0.16, 0.24, 0.33, 1 },
    Cerulean = { 0.22, 0.5, 0.7, 1 },
    CeruleanDeep = { 0.13, 0.35, 0.53, 1 },
    Silver = { 0.59, 0.63, 0.68, 1 },
    SilverPale = { 0.96, 0.98, 1, 1 },
    SilverDeep = { 0.30, 0.33, 0.38, 1 },
    Cloud = { 0.91, 0.93, 0.96, 1 },
    CloudDark = { 0.45, 0.50, 0.58, 1 },
    Windstone = { 0.69, 0.93, 1, 1 },
    Lightning = { 0.86, 0.95, 1, 1 },
    Ink = { 0.05, 0.10, 0.16, 1 },
    White = { 1, 1, 1, 1 },
    Black = { 0, 0, 0, 1 },
  },

  Textures = {
    WindshaperSkyborneCurrentR = ART .. "current_r.png",
    WindshaperSkyborneCurrentL = ART .. "current_l.png",
    WindshaperSkyborneCurrentU = ART .. "current_u.png",
    WindshaperSkyborneCurrentD = ART .. "current_d.png",
    WindshaperSkyborneCaughtH = ART .. "caught_h.png",
    WindshaperSkyborneCaughtV = ART .. "caught_v.png",
    WindshaperSkyborneMount = ART .. "mount.png",
    WindshaperSkyborneStone = ART .. "stone.png",
    WindshaperSkyborneStoneWind = ART .. "stonewind.png",
    WindshaperSkyborneCloudStrip = ART .. "cloudstrip.png",
    WindshaperSkyborneTab = ART .. "tab.png",
    WindshaperSkyborneTabSelected = ART .. "tab_selected.png",
    WindshaperSkyborneButton = ART .. "button.png",
    WindshaperSkyborneButtonPlain = ART .. "button_plain.png",
    WindshaperSkyborneButtonDanger = ART .. "button_danger.png",
    WindshaperSkyborneHot = ART .. "hot.png",
    -- The engine's art (opening and closing); WindshaperSkyborneWindow, WindshaperSkyborneBody,
    -- WindshaperSkyborneSigil, WindshaperSkyborneCrest, WindshaperSkyborneWindstone, WindshaperSkyborneGlow,
    -- WindshaperSkyborneMote and WindshaperSkyborneFeather are drawn at rest too.
    WindshaperSkyborneWindow = ART .. "window.png",
    WindshaperSkyborneBody = ART .. "body.png",
    WindshaperSkyborneSigil = ART .. "sigil.png",
    WindshaperSkyborneCloud = ART .. "cloud.png",
    WindshaperSkyborneWisp = ART .. "wisp.png",
    WindshaperSkyborneGust = ART .. "gust.png",
    WindshaperSkyborneSwirl = ART .. "swirl.png",
    WindshaperSkyborneFeather = ART .. "feather.png",
    WindshaperSkyborneBolt = ART .. "bolt.png",
    WindshaperSkyborneFlash = ART .. "flash.png",
    WindshaperSkyborneRain = ART .. "rain.png",
    WindshaperSkyborneRing = ART .. "ring.png",
    WindshaperSkyborneCrest = ART .. "crest.png",
    WindshaperSkyborneWindstone = ART .. "windstone.png",
    WindshaperSkyborneGlow = ART .. "glow.png",
    WindshaperSkyborneMote = ART .. "mote.png",
  },

  FontShadow = SOFT_SHADOW,
  Fonts = {
    -- Titles in Uncial Antiqua, sections and tabs in Tenor Sans; the rest the client's.
    Title = titled(22, "SilverPale"),
    Section = lettered(15, "Text"),
    SectionRecent = lettered(15, "Windstone"),
    SectionFree = lettered(14, "Muted"),
    Count = { Color = "Muted", Shadow = false },
    Tab = lettered(14, "SilverPale"),
    TabSelected = lettered(14, "Ink", false),
    Footer = { Color = "TextSoft", Shadow = false },
    Empty = titled(18, "Muted"),
    DragHint = { Color = "Text", Shadow = SOFT_SHADOW },
    ConfirmTitle = titled(19, "SilverPale"),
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
    Button = { Color = "SilverPale", Shadow = SOFT_SHADOW },
    ButtonPrimary = { Color = "Ink", Shadow = false },
    ButtonDanger = { Color = "SilverPale", Shadow = SOFT_SHADOW },
    Link = { Color = "Windstone" },
    LinkHover = { Color = "SilverPale" },
    MenuItem = { Color = "Text" },
    MenuItemSelected = { Color = "Windstone" },
    DialogTitle = titled(19, "SilverPale"),
    DialogText = { Color = "TextSoft" },
    TopTab = lettered(15, "Muted", false),
    TopTabHover = lettered(15, "TextSoft", false),
    TopTabSelected = lettered(15, "Windstone", false),
    SettingsBrand = titled(22, "SilverPale"),
    SettingsNavGroup = lettered(13, "Windstone", false),
    SettingsNav = { Color = "TextSoft", Shadow = false },
    SettingsNavHover = { Color = "Text", Shadow = false },
    SettingsNavSelected = { Color = "Ink", Shadow = false },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = titled(24, "SilverPale"),
    SettingsDescription = { Color = "TextSoft" },
    SettingsSection = lettered(15, "Windstone", false),
    SettingsSectionNote = { Color = "Muted" },
    SettingsLabel = { Color = "Text" },
    SettingsText = { Color = "TextSoft" },
    SettingsLink = { Color = "Windstone" },
    CurrencyCapped = { Color = "Capped", Shadow = false },
    CurrencyNone = { Color = "Muted" },
    CurrencyName = { Color = "Text" },
    CurrencyGain = { Color = "Gain", Shadow = false },
    CurrencyLoss = { Color = "Muted", Shadow = false },
    CurrencyMore = { Color = "TextSoft" },
  },

  Layout = {
    -- On a full bag the crest stands in the top of the body (its base 100 down, its finial's tip 6 down): the search
    -- field (108 to 132) and the content (148) start under it. The tabs are enamel bars in the feather, at most 92 wide.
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
    Fill = storm(),
    Feather = { Color = "Storm" },
    Wash = false,
    Edge = false,
    DropGlow = { Color = "Cerulean", Alpha = 0.25, BlendMode = "ADD" },
    Ornaments = ornaments,
    -- Loose feathers and windblown motes drifting out into the world down the feather and, fainter, behind the items,
    -- and now and then a gust of wind sweeping across (BetterBags' NextSnow: flakes only fall, Drift is the breeze toward
    -- the inner side). Appearance > Animation > Snow, Leaves and Stars turns it off.
    Snow = {
      Flakes = {
        { Where = "Feather", Texture = "WindshaperSkyborneFeather", Count = 4, Size = { 8, 13 }, Fall = { 6, 12 },
          Drift = 16, Wobble = { 8, 0.35 }, Spin = 70, Alpha = { 0.5, 0.85 }, Colors = { "White" } },
        { Where = "Feather", Texture = "WindshaperSkyborneMote", Count = 10, Size = { 2, 5 }, Fall = { 10, 22 },
          Drift = 22, Wobble = { 6, 0.4 }, Alpha = { 0.25, 0.6 }, Colors = { "Windstone", "Cloud", "White" },
          BlendMode = "ADD" },
        { Where = "Body", Texture = "WindshaperSkyborneMote", Count = 6, Size = { 2, 4 }, Fall = { 6, 12 }, Drift = 10,
          Wobble = { 4, 0.3 }, Alpha = { 0.05, 0.14 }, Colors = { "Windstone", "Cloud" }, BlendMode = "ADD" },
      },
      Gusts = { Every = 14, Time = 2.4, Strength = 90,
        Streaks = { Texture = "WindshaperSkyborneGust", Count = 4, Length = { 120, 220 }, Thickness = { 6, 10 },
          Alpha = 0.2, Color = "Windstone", BlendMode = "ADD", Tilt = 6 } },
    },
    -- Opening and closing (this addon's Tempest engine, themes/next/Tempest.lua): a gust whips scattered feathers,
    -- clouds and the window's own pieces together into place; closing, a howling cyclone tears it apart and flings the
    -- pieces into a storm. Never a key named Frame (BetterBags' check reads it as its own).
    Tempest = {
      Open = {
        Reveal = { 0.72, 0.88 }, Away = { 0.88, 1.06 }, Margin = 140,
        Gust = {
          Texture = "WindshaperSkyborneGust", Color = "Windstone", Alpha = 1, Width = 40, Count = 3, Length = 0.4,
          Turns = 1.2, Time = { 0, 0.45 },
        },
        Pieces = {
          Texture = "WindshaperSkyborneBody", Color = "White", Tile = 256, Columns = 3, Turns = 0.6, Radius = 0.8,
          Spin = 200, Flip = 60, Stagger = 0.16, Time = { 0.04, 0.6 },
        },
        Feathers = {
          Texture = "WindshaperSkyborneFeather", Color = "White", Size = 34, Count = 4, Turns = 0.9,
          Life = { 0.38, 0.5 }, Time = { 0.02, 0.6 },
        },
        Wisps = {
          Texture = "WindshaperSkyborneWisp", Color = "Cloud", Alpha = 0.85, Size = 120, Count = 4, Turns = 0.7,
          Life = { 0.4, 0.55 }, Time = { 0, 0.62 },
        },
        Chrome = {
          Texture = "WindshaperSkyborneWindow", Color = "White", Light = "Windstone", Width = 16,
          Slice = { 24, 24, 24, 24 }, Canvas = 256, Along = { 0.4, 0.6 },
          Full = {
            Inner = { Width = 24, Out = 16 }, Outer = { Width = 0, Out = 16 }, Top = { Width = 24, Out = 16 },
            Bottom = { Width = 24, Out = 16 },
          },
          Small = {
            Inner = { Width = 24, Out = 16 }, Outer = { Width = 24, Out = 16 }, Top = { Width = 24, Out = 16 },
            Bottom = { Width = 24, Out = 16 },
          },
          Studs = {
            Full = {
              {
                Texture = "WindshaperSkyborneSigil", Color = "White", Point = "TOPINNER", Width = 28, Height = 28,
                X = -18, Y = -18, Mirror = false,
              },
              {
                Texture = "WindshaperSkyborneSigil", Color = "White", Point = "BOTTOMINNER", Width = 28, Height = 28,
                X = -18, Y = 18, Mirror = false,
              },
              {
                Texture = "WindshaperSkyborneCaughtH", Color = "White", Point = "TOPINNER", Width = 40, Height = 20,
                X = 40, Y = -18,
              },
              {
                Texture = "WindshaperSkyborneCaughtV", Color = "White", Point = "BOTTOMINNER", Width = 20,
                Height = 40, X = -18, Y = -96,
              },
              {
                Texture = "WindshaperSkyborneMount", Color = "White", Point = "BOTTOMINNER", Width = 64, Height = 16,
                X = 197, Y = 16,
              },
              {
                Texture = "WindshaperSkyborneWindstone", Color = "Windstone", Alpha = 0.325, BlendMode = "ADD",
                Point = "BOTTOMINNER", Width = 24, Height = 24, X = 208, Y = 20,
              },
            },
            Small = {
              {
                Texture = "WindshaperSkyborneSigil", Color = "White", Point = "TOPINNER", Width = 28, Height = 28,
                X = -18, Y = -18, Mirror = false,
              },
              {
                Texture = "WindshaperSkyborneSigil", Color = "White", Point = "BOTTOMINNER", Width = 28, Height = 28,
                X = -18, Y = 18, Mirror = false,
              },
              {
                Texture = "WindshaperSkyborneCaughtH", Color = "White", Point = "TOPINNER", Width = 40, Height = 20,
                X = 40, Y = -18,
              },
              {
                Texture = "WindshaperSkyborneCaughtV", Color = "White", Point = "BOTTOMINNER", Width = 20,
                Height = 40, X = -18, Y = -96,
              },
              {
                Texture = "WindshaperSkyborneMount", Color = "White", Point = "BOTTOMINNER", Width = 64, Height = 16,
                X = 32, Y = 16,
              },
              {
                Texture = "WindshaperSkyborneWindstone", Color = "Windstone", Alpha = 0.325, BlendMode = "ADD",
                Point = "BOTTOMINNER", Width = 24, Height = 24, X = 43, Y = 20,
              },
              {
                Texture = "WindshaperSkyborneSigil", Color = "White", Point = "TOPOUTER", Width = 28, Height = 28,
                X = -18, Y = -18, Mirror = false,
              },
              {
                Texture = "WindshaperSkyborneSigil", Color = "White", Point = "BOTTOMOUTER", Width = 28, Height = 28,
                X = -18, Y = 18, Mirror = false,
              },
            },
          },
          Spans = {
            Full = {
              {
                Texture = "WindshaperSkyborneCurrentU", Color = "White", Point = "INNER", Width = 16, X = -16,
                Start = 8, End = 8, Tile = 128,
              },
              {
                Texture = "WindshaperSkyborneCurrentR", Color = "White", Point = "TOP", Height = 16, Y = -16,
                Start = 8, End = -16, Tile = 128,
              },
              {
                Texture = "WindshaperSkyborneCurrentL", Color = "White", Point = "BOTTOM", Height = 16, Y = 16,
                Start = 8, End = -16, Tile = 128,
              },
            },
            Small = {
              {
                Texture = "WindshaperSkyborneCurrentU", Color = "White", Point = "INNER", Width = 16, X = -16,
                Start = 8, End = 8, Tile = 128,
              },
              {
                Texture = "WindshaperSkyborneCurrentR", Color = "White", Point = "TOP", Height = 16, Y = -16,
                Start = 8, End = 8, Tile = 128,
              },
              {
                Texture = "WindshaperSkyborneCurrentL", Color = "White", Point = "BOTTOM", Height = 16, Y = 16,
                Start = 8, End = 8, Tile = 128,
              },
              {
                Texture = "WindshaperSkyborneCurrentD", Color = "White", Point = "OUTER", Width = 16, X = -16,
                Start = 8, End = 8, Tile = 128,
              },
            },
          },
          Glow = "WindshaperSkyborneGust", Length = 180, Time = { 0.2, 0.66 },
        },
        Flares = {
          Texture = "WindshaperSkyborneFlash", Glint = "WindshaperSkyborneWindstone", Color = "Windstone", Size = 44,
          Center = { X = 12, Y = 12 }, Life = 0.3,
        },
        Crest = {
          Texture = "WindshaperSkyborneCrest", Halo = "WindshaperSkyborneGlow",
          Spark = "WindshaperSkyborneWindstone", Color = "White", Light = "Windstone", Full = { X = 229, Y = -100 },
          Small = { X = 64, Y = 6 }, Glow = { Color = "Windstone", Alpha = 0.45, Size = 0.5, Rise = 0.5 },
          Crystal = { X = 45 / 96, Y = 0.5 }, Size = 96, Rise = 70, Reach = 140, Sweep = 110, Tilt = 30,
          Time = { 0.38, 0.58 },
        },
      },
      Close = {
        Hide = 0.27, Vanish = { 0.12, 0.27 }, Margin = 320,
        Feathers = {
          Texture = "WindshaperSkyborneFeather", Color = "White", Size = 30, Rise = 140, Count = 4, Orbit = 1.1,
          Life = { 0.5, 0.8 }, Time = { 0.3, 1.5 },
        },
        Chrome = {
          Texture = "WindshaperSkyborneWindow", Color = "White", Slice = { 24, 24, 24, 24 }, Canvas = 256,
          Along = { 0.4, 0.6 },
          Full = {
            Inner = { Width = 24, Out = 16 }, Outer = { Width = 0, Out = 16 }, Top = { Width = 24, Out = 16 },
            Bottom = { Width = 24, Out = 16 },
          },
          Small = {
            Inner = { Width = 24, Out = 16 }, Outer = { Width = 24, Out = 16 }, Top = { Width = 24, Out = 16 },
            Bottom = { Width = 24, Out = 16 },
          },
          Studs = {
            Full = {
              {
                Texture = "WindshaperSkyborneSigil", Color = "White", Point = "TOPINNER", Width = 28, Height = 28,
                X = -18, Y = -18, Mirror = false,
              },
              {
                Texture = "WindshaperSkyborneSigil", Color = "White", Point = "BOTTOMINNER", Width = 28, Height = 28,
                X = -18, Y = 18, Mirror = false,
              },
              {
                Texture = "WindshaperSkyborneCaughtH", Color = "White", Point = "TOPINNER", Width = 40, Height = 20,
                X = 40, Y = -18,
              },
              {
                Texture = "WindshaperSkyborneCaughtV", Color = "White", Point = "BOTTOMINNER", Width = 20,
                Height = 40, X = -18, Y = -96,
              },
              {
                Texture = "WindshaperSkyborneMount", Color = "White", Point = "BOTTOMINNER", Width = 64, Height = 16,
                X = 197, Y = 16,
              },
              {
                Texture = "WindshaperSkyborneWindstone", Color = "Windstone", Alpha = 0.325, BlendMode = "ADD",
                Point = "BOTTOMINNER", Width = 24, Height = 24, X = 208, Y = 20,
              },
            },
            Small = {
              {
                Texture = "WindshaperSkyborneSigil", Color = "White", Point = "TOPINNER", Width = 28, Height = 28,
                X = -18, Y = -18, Mirror = false,
              },
              {
                Texture = "WindshaperSkyborneSigil", Color = "White", Point = "BOTTOMINNER", Width = 28, Height = 28,
                X = -18, Y = 18, Mirror = false,
              },
              {
                Texture = "WindshaperSkyborneCaughtH", Color = "White", Point = "TOPINNER", Width = 40, Height = 20,
                X = 40, Y = -18,
              },
              {
                Texture = "WindshaperSkyborneCaughtV", Color = "White", Point = "BOTTOMINNER", Width = 20,
                Height = 40, X = -18, Y = -96,
              },
              {
                Texture = "WindshaperSkyborneMount", Color = "White", Point = "BOTTOMINNER", Width = 64, Height = 16,
                X = 32, Y = 16,
              },
              {
                Texture = "WindshaperSkyborneWindstone", Color = "Windstone", Alpha = 0.325, BlendMode = "ADD",
                Point = "BOTTOMINNER", Width = 24, Height = 24, X = 43, Y = 20,
              },
              {
                Texture = "WindshaperSkyborneSigil", Color = "White", Point = "TOPOUTER", Width = 28, Height = 28,
                X = -18, Y = -18, Mirror = false,
              },
              {
                Texture = "WindshaperSkyborneSigil", Color = "White", Point = "BOTTOMOUTER", Width = 28, Height = 28,
                X = -18, Y = 18, Mirror = false,
              },
            },
          },
          Spans = {
            Full = {
              {
                Texture = "WindshaperSkyborneCurrentU", Color = "White", Point = "INNER", Width = 16, X = -16,
                Start = 8, End = 8, Tile = 128,
              },
              {
                Texture = "WindshaperSkyborneCurrentR", Color = "White", Point = "TOP", Height = 16, Y = -16,
                Start = 8, End = -16, Tile = 128,
              },
              {
                Texture = "WindshaperSkyborneCurrentL", Color = "White", Point = "BOTTOM", Height = 16, Y = 16,
                Start = 8, End = -16, Tile = 128,
              },
            },
            Small = {
              {
                Texture = "WindshaperSkyborneCurrentU", Color = "White", Point = "INNER", Width = 16, X = -16,
                Start = 8, End = 8, Tile = 128,
              },
              {
                Texture = "WindshaperSkyborneCurrentR", Color = "White", Point = "TOP", Height = 16, Y = -16,
                Start = 8, End = 8, Tile = 128,
              },
              {
                Texture = "WindshaperSkyborneCurrentL", Color = "White", Point = "BOTTOM", Height = 16, Y = 16,
                Start = 8, End = 8, Tile = 128,
              },
              {
                Texture = "WindshaperSkyborneCurrentD", Color = "White", Point = "OUTER", Width = 16, X = -16,
                Start = 8, End = 8, Tile = 128,
              },
            },
          },
        },
        Crest = {
          Texture = "WindshaperSkyborneCrest", Halo = "WindshaperSkyborneGlow",
          Spark = "WindshaperSkyborneWindstone", Color = "White", Light = "Windstone", Full = { X = 229, Y = -100 },
          Small = { X = 64, Y = 6 }, Glow = { Color = "Windstone", Alpha = 0.45, Size = 0.5, Rise = 0.5 },
          Shine = { Alpha = 0.375, Size = 0.25, Rise = 0.5 }, Crystal = { X = 45 / 96, Y = 0.5 }, Size = 96,
        },
        Sheet = { Texture = "WindshaperSkyborneBody", Color = "White", Tile = 256, Columns = 4, In = { 0, 0.12 } },
        Storm = {
          Texture = "WindshaperSkyborneCloud", Color = "Cloud", Dark = "CloudDark", Alpha = 0.92, Size = 340,
          Count = 6, Drift = 50, Time = { 0.27, 1.5 },
        },
        Bolts = {
          Texture = "WindshaperSkyborneBolt", Flash = "WindshaperSkyborneFlash", Color = "Lightning", Width = 44,
          Count = 3, Length = 420, Life = { 0.26, 0.32 }, Time = { 0.36, 1.3 },
        },
        Funnel = {
          Texture = "WindshaperSkyborneSwirl", Ring = "WindshaperSkyborneRing", Color = "Windstone", Alpha = 0.7,
          Height = 72, Top = 0.9, Bottom = 0.22, Count = 10, Spin = 1.6, Sway = 16, Time = { 0.27, 1.42 },
        },
        Tear = {
          Rise = 160, Spin = 280, Tumble = 380, Orbit = 3.5, Fling = 3000, Kick = 400, Stagger = 0.3, Time = { 0.3, 1.45 },
        },
        Rain = {
          Texture = "WindshaperSkyborneRain", Color = "Cloud", Alpha = 0.7, Width = 7, Count = 20, Length = 90,
          Fall = 1100, Slant = 18, Life = { 0.28, 0.42 }, Time = { 0.3, 1.45 },
        },
        Debris = {
          Texture = "WindshaperSkyborneWisp", Mote = "WindshaperSkyborneMote", Color = "Cloud", Light = "Windstone",
          Size = 60, Rise = 160, Count = 8, Orbit = 0.9, Life = { 0.45, 0.75 }, Time = { 0.3, 1.5 },
        },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "Cerulean", Alpha = 0.22, X = 24, Y = 14, BlendMode = "ADD" },
    -- A fine silver line out of the window, and a mote of windstone light gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Silver", BlendMode = "BLEND",
      Glow = { { 0, 0.85 }, { 2, 0.22 }, { -2, 0.22 } } },
    Spark = { Texture = "WindshaperSkyborneMote", Size = 22, Growth = 10, Color = "Windstone", BlendMode = "ADD" },
    Cloud = false,
    -- Silver glyphs, paler under the pointer, a faint cerulean plate with a silver rim over them.
    Buttons = { Color = "Gold", HoverColor = "SilverPale", ArtColor = "White", ArtHoverColor = "White",
      Icons = {
        closeButton = { Highlight = { Texture = "WindshaperSkyborneHot", BlendMode = "BLEND", Alpha = 1 } },
        settingsButton = { Highlight = { Texture = "WindshaperSkyborneHot", BlendMode = "BLEND", Alpha = 1 } },
        sortButton = { Highlight = { Texture = "WindshaperSkyborneHot", BlendMode = "BLEND", Alpha = 1 } },
        bagsButton = { Highlight = { Texture = "WindshaperSkyborneHot", BlendMode = "BLEND", Alpha = 1 } },
        sizeButtonFull = { Highlight = { Texture = "WindshaperSkyborneHot", BlendMode = "BLEND", Alpha = 1 } },
        sizeButtonSmall = { Highlight = { Texture = "WindshaperSkyborneHot", BlendMode = "BLEND", Alpha = 1 } },
      } },
  },

  -- A storm-dark field with a silver edge.
  Search = {
    Fill = { Color = "SearchFill" },
    FocusFill = { Color = "SearchFillFocus" },
    Edge = { Color = "Silver", Size = 1, Idle = 0.5, Hover = 0.75, Focus = 1 },
    Icon = { Color = "Gold", Idle = 0.85, Active = 1, FocusColor = "Windstone" },
  },

  Sections = {
    Line = { Color = "Silver", From = 0.7, To = 0.05, Size = 1 },
    Highlight = { Color = "Cerulean", From = 0.14, To = 0 },
  },

  -- Cerulean enamel bars with a silver rim, rounded where they stick out; the chosen one polished silver, its name in
  -- storm ink.
  Tabs = {
    Fill = { Texture = "WindshaperSkyborneTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "WindshaperSkyborneTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Windstone", BlendMode = "ADD", Drop = 0.3, Pulse = 0.6 },
  },

  Footer = {
    Line = { Color = "Silver", Inner = 0.7, Outer = 0.05, Size = 1 },
  },

  -- Windstone glints, silver and cyan light on the storm.
  Sparkles = {
    Texture = "WindshaperSkyborneWindstone",
    BlendMode = "ADD",
    Colors = { "Windstone", "SilverPale", "Cloud", "White" },
    TwinkleSpeed = 3,
    TwinkleDepth = 0.5,
    Shrink = 0.3,
    Cloud = false,
    Ribbon = false,
  },

  Chain = { Color = "Silver", BeadColor = "Windstone", KnotColor = "Silver" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.5 } },

  Dock = {
    Card = storm(),
    Glow = { Color = "Cerulean" },
  },

  Currency = {
    Bar = { Track = { Color = "White", Alpha = 0.08 }, Fill = { Color = "Silver", Alpha = 0.9 },
      Capped = { Color = "Crimson" } },
    Hover = { Color = "Cerulean", Alpha = 0.08 },
    Drop = { Color = "Cerulean", Alpha = 0.3 },
    Slot = { Color = "TextSoft" },
    Tracker = {
      Fill = storm(),
      Edge = { Color = "SilverDeep", Alpha = 1 },
    },
  },

  -- The settings window on the storm: a darker sidebar, silver lines, the chosen page polished silver.
  Settings = {
    Fill = storm(),
    Wash = false,
    Edge = { Color = "SilverDeep", Alpha = 1 },
    Sidebar = { Fill = { Color = "Sidebar", Alpha = 1 }, Line = { Color = "SilverDeep", Alpha = 1 } },
    Brand = { IconColor = "Gold", Line = { Color = "Silver", Alpha = 0.6 } },
    Search = { IconColor = "Gold" },
    Back = { IconColor = "Gold" },
    Nav = {
      Indicator = false,
      SelectedFill = { Color = "Gold", Alpha = 1 },
      HoverFill = { Color = "Cerulean", Alpha = 0.16 },
    },
    Header = { Close = { Color = "Gold", HoverColor = "SilverPale" } },
    Content = {
      Card = { Color = "Windstone", Alpha = 0.035 },
      Divider = { Color = "SilverDeep", Alpha = 0.8 },
      Hover = { Color = "Cerulean", Alpha = 0.08 },
    },
    Footer = { Line = { Color = "SilverDeep", Alpha = 1 } },
    Cards = {
      Fill = { Color = "Windstone", Alpha = 0.045 }, HoverFill = { Color = "Windstone", Alpha = 0.085 },
      Edge = { Color = "SilverDeep", Alpha = 1 }, SelectedEdge = { Color = "Gold", Alpha = 1 },
    },
    Categories = {
      Indicator = false,
      SelectedFill = { Color = "CeruleanDeep", Alpha = 0.8 },
      HoverFill = { Color = "Cerulean", Alpha = 0.1 },
    },
    BagCategories = {
      Fill = { Color = "Windstone", Alpha = 0.035 },
      HoverFill = { Color = "Windstone", Alpha = 0.065 },
    },
  },

  Controls = {
    ScrollBar = {
      Track = { Color = "Silver", Alpha = 0.06 }, Thumb = { Color = "Silver", Alpha = 0.4 },
      ThumbHover = { Color = "Silver", Alpha = 0.6 }, ThumbDrag = { Color = "SilverPale", Alpha = 0.7 },
    },
    -- A round switch: a cerulean track when on, a silver knob with a soft shadow.
    Toggle = {
      Style = "Round", Width = 32, Height = 18, TrackHeight = 18, KnobSize = 14,
      KnobShadow = { Texture = "Glow", Color = "Black", Alpha = 0.5, Spread = 2 },
      Off = { Color = "Track" }, On = { Color = "Cerulean", Alpha = 1 },
      Knob = { Color = "Gold" }, KnobOn = { Color = "SilverPale" }, Hover = { Color = "Windstone", Alpha = 0.1 },
    },
    -- Every art spec sets its Alpha (themes merge with Default key by key; Default's Primary and Danger fills are faint
    -- colours).
    Button = {
      Plain = {
        Fill = plate("WindshaperSkyborneButtonPlain", { 0.94, 0.94, 0.94, 1 }),
        HoverFill = plate("WindshaperSkyborneButtonPlain", "White"),
        PressedFill = plate("WindshaperSkyborneButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("WindshaperSkyborneButton", { 0.94, 0.94, 0.94, 1 }),
        HoverFill = plate("WindshaperSkyborneButton", "White"),
        PressedFill = plate("WindshaperSkyborneButton", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("WindshaperSkyborneButtonDanger", { 0.94, 0.94, 0.94, 1 }),
        HoverFill = plate("WindshaperSkyborneButtonDanger", "White"),
        PressedFill = plate("WindshaperSkyborneButtonDanger", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "SilverDeep" } },
    Slider = { Fill = { Color = "Cerulean" }, Thumb = { Color = "Gold" }, ThumbHover = { Color = "SilverPale" } },
    Dropdown = { Edge = { Color = "SilverDeep" }, Chevron = { Color = "Gold" } },
    Menu = {
      Fill = storm(),
      Edge = { Color = "SilverDeep", Alpha = 1 },
      HoverFill = { Color = "Cerulean", Alpha = 0.2 },
      Check = { Color = "Windstone" },
    },
    Swatch = { Edge = { Color = "SilverDeep", Alpha = 1 }, HoverEdge = { Color = "Gold", Alpha = 1 } },
    TopTabs = { Indicator = { Color = "Windstone" }, Line = { Color = "SilverDeep", Alpha = 1 } },
    ItemGrid = {
      CommonEdge = { Color = "SilverDeep", Alpha = 1 },
      Hover = { Color = "Cerulean", Alpha = 0.2 },
    },
    Dialog = {
      Card = storm(),
      Edge = { Color = "Silver", Alpha = 1 },
    },
  },

  Vendor = {
    Highlight = { 0.22, 0.5, 0.7, 0.2 },
    CardFill = { 0.69, 0.93, 1, 0.03 },
    CardHover = { 0.69, 0.93, 1, 0.07 },
  },

  -- Item buttons as storm cells: the icon cropped, a deep silver edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.035, 0.055, 0.09, 1 }, BorderColor = { 0.30, 0.34, 0.40, 1 }, EdgeSize = 1 },
    Highlight = { Color = { 0.22, 0.5, 0.7, 0.24 } },
    Pushed = { Color = { 0, 0, 0, 0.35 } },
  },
})
