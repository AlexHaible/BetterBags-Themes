local _, ns = ...

-- Art Deco, for BetterBags Next: black lacquer and gold leaf, a 1925 salon in a bag. The research read (2026-11-24,
-- Wikipedia's articles on Art Deco, on a 1930 New York skyscraper and on the sunburst), as quoted: Art Deco
-- "flourished internationally during the 1920s to early 1930s"; "luxury, glamour, exuberance, and faith in social and
-- technological progress"; "geometric designs, chevrons, zigzags, and stylized bouquets of flowers"; "the same
-- principles of symmetry and geometric forms which set it apart from Art Nouveau"; "rare and expensive materials such
-- as ebony and ivory, and exquisite craftsmanship"; "ivory, onyx, alabaster, and gold leaf"; a caption, "Elevator
-- doors, by Brandt (1926), wrought iron, glass, patinated and gilded bronze". Of the skyscraper's crown, "Composed of
-- seven radiating terraced arches"; "ribbed and riveted in a radiating sunburst pattern with many triangular vaulted
-- windows"; "the gradual upward swing until it literally dissolves into the sky"; of its lobby, "The marble and onyx
-- bands are designed as inverted chevrons."; "The doors are designed in a lotus pattern and are clad with steel and
-- wood." Of the sunburst, "rays or "beams" radiating outward from a central disk, in the manner of sunbeams";
-- "Traditional sunburst motifs usually show the rays tapering as they extend further from the centre." The sources
-- give no colour value, no black lacquer as a colour (only "lacquered and painted wood"), no jade and no typeface: the
-- gold-on-black palette, the jade accent, the font, the frame's stepped corners and chevron studs, the fan lattice,
-- the crown and both animations are this theme's own reading. The crown is a generic skyscraper crown (five stepped
-- tiers of fanned arches, broader and lower than any real one, small lit windows of mixed shapes, a slim spire): no
-- likeness of any real building, poster, film, logo or brand is drawn or written anywhere.
--   At rest: the body is deep glossy black lacquer with a faint gold fan lattice, quiet behind items. A double gold
--     frame stands round it (a thick bevelled outer bar with an engraved groove, a black gap, a thin pale inner line,
--     a hairline inside the body), its corners stepping back in three setbacks like a ziggurat, chevron studs set with
--     a jade cabochon on its bands. Atop it stands the crown (centred on a full bag, near the inner corner of a
--     small one), a semicircular sunburst of tapering gold rays
--     breathing behind it. In the feather a column of faint gold chevrons, a gold fan medallion on a stepped plinth at
--     its foot with a warm glow breathing behind it, a few slow glints, faint gold dust drifting down. Tabs are onyx
--     with a gold rim, the chosen one gold leaf with lacquer text; buttons gold leaf, onyx or garnet with a gold rim,
--     their corners stepped.
--   Opening and closing (this addon's Gilt engine, themes/next/Gilt.lua): gold sunburst rays fan out from the crown
--     as the window rises like a stepped tower into its crown; gilded elevator doors fold in over it and the car sinks
--     away in a shimmer of champagne bubbles.
--   Text: titles, section names and tabs in Poiret One (fonts/PoiretOne-Regular.ttf, the classic Art Deco theme's
--     geometric display face; it covers the eight Latin locales and Russian), gold or ivory with a soft dark shadow;
--     smaller text in the client's own font, which reads at small sizes where the hairline face does not. Body text
--     keeps at least 7:1 on the lacquer (Text about 16:1, TextSoft about 11:1, Muted about 7.7:1, Gold about 9:1).
-- This is a dark theme: the palette redefines BetterBags Default's names for light text on a black body. The art is
-- tools/next_artdeco.py's; ornaments are drawn for a bag whose inner side is on the left (the backpack) and BetterBags
-- mirrors them for the bank.
--
-- The frame's geometry: window.png is a 9-slice source (Slice 24 on every side, its centre clear) drawn round the body
-- grown 16 on every side, so each band lies 16 out of the body and 8 in. The rest frame is the same file: its four
-- corners 24 x 24 at 16 out (TexCoords crop each corner slice), its edge slices stretched along the sides between them
-- (each is the same along its length). A small bag has all four bands; a full bag (its body the screen's height, its
-- outer side the screen's edge) the inner band and the top and bottom bands, whose outer parts lie off the screen.
-- The crest: crown.png (its base line on its bottom row) drawn 96 x 96. On a full bag (458 across) its middle is over
-- the body's middle (TOPINNER X 181), its base 100 below the body's top (Y -4: the whole crown inside the body, spire
-- included); on a small bag, whose width the player sets, its middle is 64 from the inner edge (X 16), its base 6
-- above the top (Y -102).
local ART = ns.NEXT_TEXTURES .. "ArtDeco\\"
local FONT = ns.FONTS .. "PoiretOne-Regular.ttf"
-- The locales whose alphabets Poiret One covers (checked from its character map: Latin and Cyrillic).
local LOCALES = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR", "ruRU" }

-- Gold and ivory on lacquer: no outline, a soft dark shadow under it.
local SOFT_SHADOW = { Color = "TextShadow", X = 1, Y = -1 }

-- A display role in Poiret One.
local function deco(size, color, shadow)
  return { File = FONT, Locales = LOCALES, Size = size, Color = color, Shadow = shadow == nil and SOFT_SHADOW or shadow }
end

-- A control in its art (the gold push button, the onyx plain button, the garnet one), in three pieces whatever its
-- width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- The lacquer body, tiled at its own size, for every surface.
local function lacquer()
  return { Texture = "ArtDecoBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

-- The frame: window.png's slices (24 of its 256 pixels), at 16 out from the body.
local E0, E1 = 24 / 256, 232 / 256
local function frame(spec)
  spec.Texture, spec.Color, spec.Layer, spec.SubLevel = "ArtDecoWindow", "White", "ARTWORK", 3
  return spec
end

-- A chevron stud on the frame's outer bar (its middle 10 out from the body), 12 square.
local function stud(point, x, y, sizes)
  return { Texture = "ArtDecoStud", Point = point, Width = 12, Height = 12, X = x, Y = y, Color = "White",
    Layer = "ARTWORK", SubLevel = 5, Sizes = sizes }
end

-- The crest at a size: the sunburst breathing behind the crown (Pulse: an Alpha animation from its first value to
-- its second and back, BetterBags next/ornaments.lua), a soft glow, the crown. base is the crown's base line below
-- the body's top (negative: above it); mid is the crown's middle from the body's inner edge. Ornaments cannot centre a
-- fixed-size piece (BetterBags next/ornaments.lua: TOP and BOTTOM are stretched bands), so a full bag (always 458
-- across) has it in the middle (229), and a small bag, which the player sizes down to its MinWidth (next/panel.lua),
-- stands it near the inner corner (64), where it stays on the frame at any width.
local function crest(sizes, base, mid)
  return {
    { Texture = "ArtDecoGlow", Point = "TOPINNER", Width = 128, Height = 128, X = mid - 64, Y = base - 104,
      Color = "Gold", BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 4, Sizes = sizes,
      Motion = { Pulse = { 0.12, 0.32 }, Period = 4.5, Delay = 1 } },
    { Texture = "ArtDecoCrestRays", Point = "TOPINNER", Width = 224, Height = 112, X = mid - 112, Y = base - 112,
      Color = "Gold", BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 4, Sizes = sizes,
      Motion = { Pulse = { 0.35, 0.75 }, Period = 4.5 } },
    { Texture = "ArtDecoCrown", Point = "TOPINNER", Width = 96, Height = 96, X = mid - 48, Y = base - 96,
      Color = "White", Layer = "ARTWORK", SubLevel = 6, Sizes = sizes },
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
  -- Chevron studs on the outer bar: down the inner side 64 from each end (both sizes); down the outer side and at
  -- the bottom's middle (a small bag, at the body's default width of 458).
  stud("TOPINNER", -16, 58),
  stud("BOTTOMINNER", -16, -58),
  stud("TOPOUTER", -16, 58, "Small"),
  stud("BOTTOMOUTER", -16, -58, "Small"),
  stud("BOTTOMINNER", 223, 16, "Small"),
  -- In the feather (a full bag): a column of faint gold chevrons from under the tabs' first row down, the fan
  -- medallion on its stepped plinth at its foot (80 square: 96 to 16 out, 40 to 120 up), a warm glow breathing
  -- behind it, two slow glints (a glint is light, not art: its strength from its Pulse alone).
  { Texture = "ArtDecoChevrons", Point = "INNER", Width = 40, Tile = 40, X = -80, Start = 140, End = 150,
    Color = "Gold", Alpha = 0.16, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 4, Sizes = "Full" },
  { Texture = "ArtDecoGlow", Point = "BOTTOMINNER", Width = 120, Height = 120, X = -116, Y = -20, Color = "Gold",
    BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 1, Sizes = "Full",
    Motion = { Pulse = { 0.1, 0.3 }, Period = 6 } },
  { Texture = "ArtDecoMedallion", Point = "BOTTOMINNER", Width = 80, Height = 80, X = -96, Y = -40, Color = "White",
    Layer = "ARTWORK", SubLevel = 2, Sizes = "Full" },
  { Texture = "ArtDecoSparkle", Point = "BOTTOMINNER", Width = 22, Height = 22, X = -67, Y = -100, Color = "GoldPale",
    BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 3, Sizes = "Full",
    Motion = { Pulse = { 0.0, 0.85 }, Period = 5.5 } },
  { Texture = "ArtDecoSparkle", Point = "TOPINNER", Width = 16, Height = 16, X = -60, Y = 100, Color = "Champagne",
    BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 3, Sizes = "Full",
    Motion = { Pulse = { 0.0, 0.7 }, Period = 7, Delay = 3 } },
}
-- The crest: standing on the frame above a small bag, inside the top of a full one.
for _, piece in ipairs(crest("Small", -6, 64)) do
  table.insert(ornaments, piece)
end
for _, piece in ipairs(crest("Full", 100, 229)) do
  table.insert(ornaments, piece)
end

ns.RegisterNextTheme({
  Name = "ArtDeco",
  DisplayName = "Art Deco",
  Description = "Black lacquer and gold leaf: a double gold frame with stepped ziggurat corners, a skyscraper crown "
    .. "with a sunburst behind it, fans and chevrons; the bag rises like a tower into its crown as gold rays fan out, "
    .. "and gilded elevator doors close over it as it sinks away in champagne bubbles.",

  Palette = {
    -- BetterBags Default's names, for a dark theme: a lacquer body, ivory text, gold where Default is gold and
    -- champagne where it is lavender.
    Body = { 0.035, 0.035, 0.045, 1 },
    Wash = { 1, 1, 1, 0 },
    Gold = { 0.83, 0.66, 0.34, 1 },
    GoldLight = { 0.96, 0.87, 0.62, 1 },
    GoldDeep = { 0.52, 0.37, 0.16, 1 },
    Lavender = { 0.97, 0.91, 0.74, 1 },
    Text = { 0.94, 0.91, 0.83, 1 },
    TextSoft = { 0.80, 0.76, 0.66, 1 },
    Muted = { 0.67, 0.63, 0.55, 1 },
    Alarm = { 0.95, 0.45, 0.42, 1 },
    SearchHint = { 0.67, 0.63, 0.55, 1 },
    -- The ornaments' shadow (tinted art: black) and the text's soft shadow.
    Shadow = { 0, 0, 0, 1 },
    TextShadow = { 0, 0, 0, 0.75 },
    Tab = { 0.09, 0.085, 0.08, 1 },
    TabSelected = { 0.83, 0.66, 0.34, 1 },
    Card = { 0.035, 0.035, 0.045, 1 },
    Scrim = { 0.0, 0.0, 0.0, 0.5 },
    SearchFill = { 0.06, 0.057, 0.06, 1 },
    SearchFillFocus = { 0.08, 0.075, 0.07, 1 },
    ButtonIcon = { 0.83, 0.66, 0.34, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 0.96, 0.87, 0.62, 1 },
    Warbank = { 0.18, 0.52, 0.43, 1 },
    WarbankWash = { 0.18, 0.52, 0.43, 0.0 },
    Guild = { 0.83, 0.66, 0.34, 1 },
    GuildWash = { 0.83, 0.66, 0.34, 0.0 },
    ControlFill = { 0.06, 0.057, 0.06, 1 },
    ControlHover = { 0.09, 0.085, 0.08, 1 },
    ControlPressed = { 0.03, 0.03, 0.035, 1 },
    Track = { 0.22, 0.20, 0.17, 1 },
    Danger = { 0.55, 0.12, 0.14, 1 },
    Crimson = { 0.75, 0.20, 0.22, 1 },
    Emerald = { 0.18, 0.52, 0.43, 1 },
    Sidebar = { 0.06, 0.057, 0.06, 1 },
    Gain = { 0.40, 0.78, 0.62, 1 },
    Capped = { 0.95, 0.45, 0.42, 1 },
    Unaffordable = { 0.95, 0.45, 0.42, 1 },
    -- The theme's own: the lacquer, onyx, the gold leaf's three tones, champagne, ivory, stainless steel, a sparing
    -- jade accent, garnet (what deletes), white and black.
    Lacquer = { 0.035, 0.035, 0.045, 1 },
    Onyx = { 0.09, 0.085, 0.08, 1 },
    GoldPale = { 0.96, 0.87, 0.62, 1 },
    Champagne = { 0.97, 0.91, 0.74, 1 },
    Ivory = { 0.94, 0.91, 0.83, 1 },
    Steel = { 0.80, 0.82, 0.84, 1 },
    Jade = { 0.18, 0.52, 0.43, 1 },
    Garnet = { 0.55, 0.12, 0.14, 1 },
    White = { 1, 1, 1, 1 },
    Black = { 0, 0, 0, 1 },
  },

  Textures = {
    ArtDecoBody = ART .. "body.png",
    ArtDecoCrestRays = ART .. "crestrays.png",
    ArtDecoStud = ART .. "stud.png",
    ArtDecoMedallion = ART .. "medallion.png",
    ArtDecoChevrons = ART .. "chevrons.png",
    ArtDecoTab = ART .. "tab.png",
    ArtDecoTabSelected = ART .. "tab_selected.png",
    ArtDecoButton = ART .. "button.png",
    ArtDecoButtonPlain = ART .. "button_plain.png",
    ArtDecoButtonDanger = ART .. "button_danger.png",
    ArtDecoHot = ART .. "hot.png",
    -- The engine's art (opening and closing); ArtDecoWindow, ArtDecoBody, ArtDecoCrown, ArtDecoSparkle and
    -- ArtDecoGlow are drawn at rest too.
    ArtDecoWindow = ART .. "window.png",
    ArtDecoRay = ART .. "ray.png",
    ArtDecoCrown = ART .. "crown.png",
    ArtDecoStep = ART .. "step.png",
    ArtDecoDoorFill = ART .. "doorfill.png",
    ArtDecoStile = ART .. "stile.png",
    ArtDecoFan = ART .. "fan.png",
    ArtDecoSeam = ART .. "seam.png",
    ArtDecoDial = ART .. "dial.png",
    ArtDecoNeedle = ART .. "needle.png",
    ArtDecoBubble = ART .. "bubble.png",
    ArtDecoSparkle = ART .. "sparkle.png",
    ArtDecoGlow = ART .. "glow.png",
    ArtDecoMote = ART .. "mote.png",
  },

  FontShadow = SOFT_SHADOW,
  Fonts = {
    -- Display text in Poiret One, a size up from the client's (its strokes are hairline thin); the rest the client's.
    Title = deco(24, "Gold"),
    Section = deco(17, "Text"),
    SectionRecent = deco(17, "Gold"),
    SectionFree = deco(16, "Muted"),
    Count = { Color = "Muted", Shadow = false },
    Tab = deco(15, "TextSoft"),
    TabSelected = deco(15, "Lacquer", false),
    Footer = { Color = "TextSoft", Shadow = false },
    Empty = deco(18, "Muted"),
    DragHint = { Color = "Text", Shadow = SOFT_SHADOW },
    ConfirmTitle = deco(20, "Gold"),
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
    Button = { Color = "Text", Shadow = false },
    ButtonPrimary = { Color = "Lacquer", Shadow = false },
    ButtonDanger = { Color = "Ivory", Shadow = false },
    Link = { Color = "Gold" },
    LinkHover = { Color = "GoldPale" },
    MenuItem = { Color = "Text" },
    MenuItemSelected = { Color = "Gold" },
    DialogTitle = deco(20, "Gold"),
    DialogText = { Color = "TextSoft" },
    TopTab = deco(15, "Muted", false),
    TopTabHover = deco(15, "TextSoft", false),
    TopTabSelected = deco(15, "Gold", false),
    SettingsBrand = deco(24, "Gold"),
    SettingsNavGroup = { Color = "Gold", Shadow = false },
    SettingsNav = { Color = "TextSoft", Shadow = false },
    SettingsNavHover = { Color = "Text", Shadow = false },
    SettingsNavSelected = { Color = "Lacquer", Shadow = false },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = deco(26, "Gold"),
    SettingsDescription = { Color = "TextSoft" },
    SettingsSection = deco(16, "Gold", false),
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
    -- On a full bag the crown stands in the top of the body (its base 100 down, its spire 4 down): the search field
    -- (108 to 132) and the content (148) start under it. The tabs are onyx bars in the feather, at most 92 wide.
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
    Fill = lacquer(),
    Feather = { Color = "Lacquer" },
    Wash = false,
    Edge = false,
    DropGlow = { Color = "Gold", Alpha = 0.2, BlendMode = "ADD" },
    Ornaments = ornaments,
    -- Faint gold dust drifting down the feather and, fainter, behind the items (BetterBags' NextSnow: flakes only
    -- fall). Appearance > Animation > Snow, Leaves and Stars turns it off.
    Snow = {
      Flakes = {
        { Where = "Feather", Texture = "ArtDecoMote", Count = 7, Size = { 3, 7 }, Fall = { 3, 7 }, Drift = 3,
          Wobble = { 4, 0.25 }, Alpha = { 0.2, 0.5 }, Colors = { "Gold", "GoldPale", "Champagne" }, BlendMode = "ADD" },
        { Where = "Body", Texture = "ArtDecoMote", Count = 5, Size = { 2, 5 }, Fall = { 3, 6 }, Drift = 2,
          Wobble = { 4, 0.25 }, Alpha = { 0.05, 0.12 }, Colors = { "Gold", "GoldPale" }, BlendMode = "ADD" },
      },
    },
    -- Opening and closing (this addon's Gilt engine, themes/next/Gilt.lua): gold sunburst rays fan open from the
    -- crown's base, the window rises as a stepped ziggurat of the body's lattice into its crown and the frame traces
    -- in; closing, gilded elevator doors glide shut and the car sinks away in champagne bubbles. The crown's place is
    -- the rest crest's (its middle 64 from the inner side and its base 6 above the top on a small bag; 229 and 100
    -- below the top on a full one).
    -- Chrome is the rest frame's (window.png, Slice 24, every band 16 out and 8 in; a full bag's top and bottom run 16
    -- past its outer side: an Outer side of no width). Never a key named Frame (BetterBags' check reads it as its own).
    Gilt = {
      Open = {
        Reveal = { 0.72, 0.88 }, Away = { 0.88, 1.06 }, Margin = 120,
        Rays = { Texture = "ArtDecoRay", Color = "Gold", Alpha = 0.7, Count = 13, Spread = 180, Length = 150,
          Width = 30, Time = { 0, 0.4 } },
        Rise = { Texture = "ArtDecoBody", Color = "White", Tile = 256, Columns = 5, Lag = 2, Time = { 0.06, 0.5 } },
        Step = { Texture = "ArtDecoStep", Color = "White", Height = 10 },
        Crown = { Texture = "ArtDecoCrown", Color = "White", Size = 96, Small = { X = 64, Y = 6 },
          Full = { X = 229, Y = -100 }, Halo = "ArtDecoGlow", Spark = "ArtDecoSparkle", Light = "Gold",
          Time = { 0.5, 0.72 } },
        Chrome = { Texture = "ArtDecoWindow", Color = "White", Slice = { 24, 24, 24, 24 }, Canvas = 256,
          -- (the rest ornaments' chevron studs on the outer bar, as themes/next/ArtDeco.lua's stud() places them)
          Studs = { Texture = "ArtDecoStud", Color = "White", Size = 12,
            Full = { { Point = "TOPINNER", X = -16, Y = 58 }, { Point = "BOTTOMINNER", X = -16, Y = -58 } },
            Small = { { Point = "TOPINNER", X = -16, Y = 58 }, { Point = "BOTTOMINNER", X = -16, Y = -58 },
              { Point = "TOPOUTER", X = -16, Y = 58 }, { Point = "BOTTOMOUTER", X = -16, Y = -58 },
              { Point = "BOTTOMINNER", X = 223, Y = 16 } } },
          Full = { Inner = { Out = 16, Width = 24 }, Outer = { Out = 16, Width = 0 }, Top = { Out = 16, Width = 24 },
            Bottom = { Out = 16, Width = 24 } },
          Small = { Inner = { Out = 16, Width = 24 }, Outer = { Out = 16, Width = 24 }, Top = { Out = 16, Width = 24 },
            Bottom = { Out = 16, Width = 24 } },
          Time = { 0.3, 0.5 } },
        Glint = { Texture = "ArtDecoSparkle", Color = "GoldPale", Count = 4, Size = 26, Life = { 0.24, 0.3 },
          Time = { 0.72, 1.02 } },
      },
      Close = {
        Hide = 0.27, Vanish = { 0.12, 0.27 }, Margin = 160,
        Sheet = { Texture = "ArtDecoBody", Color = "White", Tile = 256, In = { 0, 0.12 } },
        Chrome = { Texture = "ArtDecoWindow", Color = "White", Slice = { 24, 24, 24, 24 }, Canvas = 256,
          -- (the rest ornaments' chevron studs on the outer bar, as themes/next/ArtDeco.lua's stud() places them)
          Studs = { Texture = "ArtDecoStud", Color = "White", Size = 12,
            Full = { { Point = "TOPINNER", X = -16, Y = 58 }, { Point = "BOTTOMINNER", X = -16, Y = -58 } },
            Small = { { Point = "TOPINNER", X = -16, Y = 58 }, { Point = "BOTTOMINNER", X = -16, Y = -58 },
              { Point = "TOPOUTER", X = -16, Y = 58 }, { Point = "BOTTOMOUTER", X = -16, Y = -58 },
              { Point = "BOTTOMINNER", X = 223, Y = 16 } } },
          Full = { Inner = { Out = 16, Width = 24 }, Outer = { Out = 16, Width = 0 }, Top = { Out = 16, Width = 24 },
            Bottom = { Out = 16, Width = 24 } },
          Small = { Inner = { Out = 16, Width = 24 }, Outer = { Out = 16, Width = 24 }, Top = { Out = 16, Width = 24 },
            Bottom = { Out = 16, Width = 24 } } },
        Crown = { Texture = "ArtDecoCrown", Color = "White", Size = 96, Small = { X = 64, Y = 6 },
          Full = { X = 229, Y = -100 }, Rays = "ArtDecoCrestRays", Halo = "ArtDecoGlow", Light = "Gold", Time = { 0.42, 0.6 } },
        Doors = { Texture = "ArtDecoDoorFill", Color = "White", Tile = 256, Stile = "ArtDecoStile", Width = 12,
          Fan = "ArtDecoFan", Size = 96, Time = { 0.27, 0.62 } },
        Seam = { Texture = "ArtDecoSeam", Color = "Champagne", Alpha = 0.9, Width = 24, Time = { 0.58, 0.84 } },
        Dial = { Texture = "ArtDecoDial", Needle = "ArtDecoNeedle", Color = "White", Size = 110, Sweep = 150,
          Small = { Y = 16 }, Full = { Y = -60 }, Time = { 0.5, 1.2 } },
        Sink = { Depth = 140, Time = { 0.75, 1.4 } },
        Bubbles = { Texture = "ArtDecoBubble", Spark = "ArtDecoSparkle", Color = "Champagne", Alpha = 0.85, Count = 32,
          Size = 22, Life = { 0.45, 0.7 }, Rise = 220, Wobble = 6, Time = { 0.6, 1.5 } },
      },
    },
  },

  Header = {
    TitleGlow = false,
    Ribbon = false,
    Spark = false,
    Cloud = false,
    -- Gold glyphs, paler under the pointer, a faint gold plate with stepped corners over them.
    Buttons = { Color = "Gold", HoverColor = "GoldPale", ArtColor = "White", ArtHoverColor = "White",
      Icons = {
        closeButton = { Highlight = { Texture = "ArtDecoHot", BlendMode = "BLEND", Alpha = 1 } },
        settingsButton = { Highlight = { Texture = "ArtDecoHot", BlendMode = "BLEND", Alpha = 1 } },
        sortButton = { Highlight = { Texture = "ArtDecoHot", BlendMode = "BLEND", Alpha = 1 } },
        bagsButton = { Highlight = { Texture = "ArtDecoHot", BlendMode = "BLEND", Alpha = 1 } },
        sizeButtonFull = { Highlight = { Texture = "ArtDecoHot", BlendMode = "BLEND", Alpha = 1 } },
        sizeButtonSmall = { Highlight = { Texture = "ArtDecoHot", BlendMode = "BLEND", Alpha = 1 } },
      } },
  },

  -- An onyx field with a gold edge (the search box's fill is drawn stretched, so its corners stay square).
  Search = {
    Fill = { Color = "SearchFill" },
    FocusFill = { Color = "SearchFillFocus" },
    Edge = { Color = "Gold", Size = 1, Idle = 0.45, Hover = 0.7, Focus = 1 },
    Icon = { Color = "Gold", Idle = 0.85, Active = 1, FocusColor = "GoldPale" },
  },

  Sections = {
    Line = { Color = "Gold", From = 0.75, To = 0.05, Size = 1 },
    Highlight = { Color = "Gold", From = 0.12, To = 0 },
  },

  -- Onyx bars with a gold rim and stepped ends; the chosen one gold leaf with lacquer text.
  Tabs = {
    Fill = { Texture = "ArtDecoTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "ArtDecoTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Gold", BlendMode = "ADD", Drop = 0.3, Pulse = 0.5 },
  },

  Footer = {
    Line = { Color = "Gold", Inner = 0.75, Outer = 0.05, Size = 1 },
  },

  -- Gold glints, added as light on the lacquer.
  Sparkles = {
    Texture = "ArtDecoSparkle",
    BlendMode = "ADD",
    Colors = { "Gold", "GoldPale", "Champagne", "White" },
    TwinkleSpeed = 3,
    TwinkleDepth = 0.5,
    Shrink = 0.3,
    Cloud = false,
    Ribbon = false,
  },

  Chain = { Color = "Gold", BeadColor = "GoldPale", KnotColor = "Gold" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.5 } },

  Dock = {
    Card = lacquer(),
    Glow = { Color = "Gold" },
  },

  Currency = {
    Bar = { Track = { Color = "White", Alpha = 0.08 }, Fill = { Color = "Gold", Alpha = 0.9 },
      Capped = { Color = "Crimson" } },
    Hover = { Color = "Gold", Alpha = 0.06 },
    Drop = { Color = "Gold", Alpha = 0.3 },
    Slot = { Color = "TextSoft" },
    Tracker = {
      Fill = lacquer(),
      Edge = { Color = "GoldDeep", Alpha = 1 },
    },
  },

  -- The settings window in lacquer: an onyx sidebar, gold lines, the chosen page gold leaf.
  Settings = {
    Fill = lacquer(),
    Wash = false,
    Edge = { Color = "GoldDeep", Alpha = 1 },
    Sidebar = { Fill = { Color = "Sidebar", Alpha = 1 }, Line = { Color = "GoldDeep", Alpha = 1 } },
    Brand = { IconColor = "Gold", Line = { Color = "Gold", Alpha = 0.6 } },
    Search = { IconColor = "Gold" },
    Back = { IconColor = "Gold" },
    Nav = {
      Indicator = false,
      SelectedFill = { Color = "Gold", Alpha = 1 },
      HoverFill = { Color = "Gold", Alpha = 0.1 },
    },
    Header = { Close = { Color = "Gold", HoverColor = "GoldPale" } },
    Content = {
      Card = { Color = "Gold", Alpha = 0.04 },
      Divider = { Color = "GoldDeep", Alpha = 0.8 },
      Hover = { Color = "Gold", Alpha = 0.05 },
    },
    Footer = { Line = { Color = "GoldDeep", Alpha = 1 } },
    Cards = {
      Fill = { Color = "Gold", Alpha = 0.05 }, HoverFill = { Color = "Gold", Alpha = 0.09 },
      Edge = { Color = "GoldDeep", Alpha = 1 }, SelectedEdge = { Color = "Gold", Alpha = 1 },
    },
    Categories = {
      Indicator = false,
      SelectedFill = { Color = "GoldDeep", Alpha = 0.6 },
      HoverFill = { Color = "Gold", Alpha = 0.06 },
    },
    BagCategories = {
      Fill = { Color = "Gold", Alpha = 0.04 },
      HoverFill = { Color = "Gold", Alpha = 0.07 },
    },
  },

  Controls = {
    ScrollBar = {
      Track = { Color = "Gold", Alpha = 0.05 }, Thumb = { Color = "Gold", Alpha = 0.4 },
      ThumbHover = { Color = "Gold", Alpha = 0.6 }, ThumbDrag = { Color = "GoldPale", Alpha = 0.7 },
    },
    -- A round switch: a gold track when on, an ivory knob with a soft shadow.
    Toggle = {
      Style = "Round", Width = 32, Height = 18, TrackHeight = 18, KnobSize = 14,
      KnobShadow = { Texture = "Glow", Color = "Black", Alpha = 0.5, Spread = 2 },
      Off = { Color = "Track" }, On = { Color = "Gold", Alpha = 1 },
      Knob = { Color = "Ivory" }, KnobOn = { Color = "White" }, Hover = { Color = "Gold", Alpha = 0.1 },
    },
    -- Every art spec sets its Alpha (themes merge with Default key by key; Default's Primary and Danger fills are faint
    -- colours).
    Button = {
      Plain = {
        Fill = plate("ArtDecoButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plate("ArtDecoButtonPlain", "White"),
        PressedFill = plate("ArtDecoButtonPlain", { 0.75, 0.75, 0.75, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("ArtDecoButton", { 0.94, 0.94, 0.94, 1 }), HoverFill = plate("ArtDecoButton", "White"),
        PressedFill = plate("ArtDecoButton", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("ArtDecoButtonDanger", { 0.94, 0.94, 0.94, 1 }),
        HoverFill = plate("ArtDecoButtonDanger", "White"),
        PressedFill = plate("ArtDecoButtonDanger", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "GoldDeep" } },
    Slider = { Fill = { Color = "Gold" }, Thumb = { Color = "Gold" }, ThumbHover = { Color = "GoldPale" } },
    Dropdown = { Edge = { Color = "GoldDeep" }, Chevron = { Color = "Gold" } },
    Menu = {
      Fill = lacquer(),
      Edge = { Color = "GoldDeep", Alpha = 1 },
      HoverFill = { Color = "Gold", Alpha = 0.14 },
      Check = { Color = "Gold" },
    },
    Swatch = { Edge = { Color = "GoldDeep", Alpha = 1 }, HoverEdge = { Color = "Gold", Alpha = 1 } },
    TopTabs = { Indicator = { Color = "Gold" }, Line = { Color = "GoldDeep", Alpha = 1 } },
    ItemGrid = {
      CommonEdge = { Color = "GoldDeep", Alpha = 1 },
      Hover = { Color = "Gold", Alpha = 0.18 },
    },
    Dialog = {
      Card = lacquer(),
      Edge = { Color = "Gold", Alpha = 1 },
    },
  },

  Vendor = {
    Highlight = { 0.83, 0.66, 0.34, 0.18 },
    CardFill = { 0.83, 0.66, 0.34, 0.03 },
    CardHover = { 0.83, 0.66, 0.34, 0.07 },
  },

  -- Item buttons as onyx cells: the icon cropped, a deep gold edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.06, 0.057, 0.06, 1 }, BorderColor = { 0.40, 0.30, 0.14, 1 }, EdgeSize = 1 },
    Highlight = { Color = { 0.83, 0.66, 0.34, 0.22 } },
    Pushed = { Color = { 0, 0, 0, 0.35 } },
  },
})
