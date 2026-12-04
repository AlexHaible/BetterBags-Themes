local _, ns = ...

-- Races - Lightforged Draenei, for BetterBags Next: the Army of the Light aboard the Vindicaar. Asked: "we need to make
-- another really, really fancy theme for lightforged draenei. do some research on lightforged architecture (the
-- vindicaar, light-infused armor, golden runic plating), and make it really glam like the others, with cool open and
-- close animations (maybe open is a beam of holy light slamming down and forging the window in gold, and close is it
-- ascending into a pillar of light like a lightforged teleport?) be super creative here. go nuts."
--   At rest: burnished empyrium for a body (the Army's armor; the Vindicaar's hull is "holy gold"), dark warm bronze
--     with faint engraved runes, dark so text reads; down the inner side a slim gold rail of lightforged plates set with
--     naaru crystals; along the top a gold cornice of pointed arches with faint rays of light hanging from it; a gold
--     band with glowing runes along the bottom; by the title the Army of the Light's sigil, a naaru star with crescent
--     wings and a crystal heart, its light breathing. In the feather shafts of holy light falling, a rune halo turning
--     slowly and a naaru crystal floating. A small bag has the rail down both sides and gold brackets at each corner.
--     Sparkles of holy light; tabs of bronze plate, the chosen one gold; buttons of gold, bronze and crimson.
--   Opening and closing (this addon's ns.Beacon, Beacon.lua): a beam of holy light slams down onto the bag, a sigil
--     flares where it lands, molten gold runs round its edge and the bag is stamped down in plates from the bottom up,
--     each glowing hot and cooling, as motes rise in the beam. Closing, a rune sigil turns under it and a pillar of light
--     comes up; the bag rises into it in slices from the bottom up, squeezed thin and turning gold, and the pillar
--     narrows to a thread and flashes away: a lightforged teleport.
--   Display text in Cinzel Decorative (fonts/lightforged, Natanael Gama, SIL Open Font License; Latin alphabets only,
--     so other locales draw the client's font); text ivory, its accents lightforged gold, every line with a dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_lightforged.py's; ornaments are drawn for a bag whose inner side is on the left
-- (the backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "Lightforged\\"
local FONTS = ns.FONTS .. "lightforged\\"
-- The locales whose alphabets Cinzel Decorative covers (Latin: basic and Latin-1; most of Latin Extended-A).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in Cinzel Decorative: its size, colour and shadow (Bold unless told otherwise).
local function cinzel(size, color, shadow, regular)
  return { File = FONTS .. (regular and "CinzelDecorative-Regular.ttf" or "CinzelDecorative-Bold.ttf"),
    Locales = LATIN, Size = size, Color = color, Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (gold, bronze or crimson, rimmed in gold), in three pieces whatever its width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- Burnished empyrium, tiled at its own size, for every surface.
local function empyrium()
  return { Texture = "LightforgedBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

ns.RegisterNextTheme({
  Name = "RacesLightforgedDraenei",
  DisplayName = "Races - Lightforged Draenei",
  Description = "The Army of the Light: forged in gold under a beam of holy light, and taken up a pillar of light "
    .. "like a lightforged teleport.",

  Palette = {
    Body = { 0.14, 0.1, 0.05, 1 },
    Stone = { 0.14, 0.1, 0.05, 1 },
    StoneLight = { 0.24, 0.18, 0.09, 1 },
    StoneShade = { 0.07, 0.05, 0.02, 1 },
    -- A warm light over the top of the body, blended.
    Wash = { 1, 0.82, 0.4, 0.12 },
    Feather = { 0.08, 0.06, 0.03, 0.9 },
    -- Lightforged gold where Default is gold; naaru light where it is lavender; holy light, ivory, bronze.
    Gold = { 0.98, 0.78, 0.34, 1 },
    GoldLight = { 1, 0.9, 0.6, 1 },
    Radiance = { 1, 0.86, 0.48, 1 },
    Holy = { 1, 0.97, 0.88, 1 },
    Naaru = { 0.6, 0.9, 1, 1 },
    Lavender = { 0.6, 0.88, 0.96, 1 },
    Ivory = { 0.94, 0.9, 0.82, 1 },
    Bronze = { 0.55, 0.4, 0.18, 1 },
    BronzeDark = { 0.36, 0.26, 0.11, 1 },
    Brass = { 0.55, 0.4, 0.18, 1 },
    Silver = { 0.94, 0.9, 0.82, 1 },
    Text = { 0.96, 0.92, 0.84, 1 },
    TextSoft = { 0.86, 0.8, 0.68, 1 },
    Muted = { 0.66, 0.58, 0.44, 1 },
    Alarm = { 1, 0.45, 0.4, 1 },
    SearchHint = { 0.74, 0.66, 0.5, 1 },
    Shadow = { 0.03, 0.02, 0, 0.9 },
    Tab = { 0.12, 0.09, 0.04, 0.95 },
    TabSelected = { 0.42, 0.3, 0.1, 0.97 },
    Card = { 0.12, 0.09, 0.04, 0.98 },
    Scrim = { 0.04, 0.03, 0.01, 0.5 },
    SearchFill = { 0.07, 0.05, 0.02, 0.95 },
    SearchFillFocus = { 0.13, 0.1, 0.04, 0.97 },
    ButtonIcon = { 0.96, 0.92, 0.84, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 1, 0.9, 0.6, 1 },
    Warbank = { 0.2, 0.5, 0.7, 1 },
    WarbankWash = { 0.1, 0.3, 0.5, 0.18 },
    Guild = { 0.22, 0.5, 0.32, 1 },
    GuildWash = { 0.1, 0.32, 0.2, 0.18 },
    ControlFill = { 0.07, 0.05, 0.02, 1 },
    ControlHover = { 0.14, 0.1, 0.04, 1 },
    ControlPressed = { 0.05, 0.035, 0.015, 1 },
    Track = { 0.3, 0.23, 0.11, 1 },
    Danger = { 0.72, 0.2, 0.16, 1 },
    Crimson = { 0.72, 0.2, 0.16, 1 },
    Emerald = { 0.25, 0.6, 0.4, 1 },
    Sidebar = { 0.96, 0.92, 0.84, 0.04 },
    Gain = { 0.6, 0.92, 0.65, 1 },
    Capped = { 1, 0.45, 0.4, 1 },
    Unaffordable = { 1, 0.45, 0.4, 1 },
  },

  Textures = {
    LightforgedBody = ART .. "body.png",
    LightforgedRail = ART .. "rail.png",
    LightforgedCrown = ART .. "crown.png",
    LightforgedTrim = ART .. "trim.png",
    LightforgedCrest = ART .. "crest.png",
    LightforgedGlow = ART .. "glow.png",
    LightforgedHalo = ART .. "halo.png",
    LightforgedShaft = ART .. "shaft.png",
    LightforgedCrystal = ART .. "crystal.png",
    LightforgedCornerTL = ART .. "corner_tl.png",
    LightforgedCornerTR = ART .. "corner_tr.png",
    LightforgedCornerBL = ART .. "corner_bl.png",
    LightforgedCornerBR = ART .. "corner_br.png",
    LightforgedTab = ART .. "tab.png",
    LightforgedTabSelected = ART .. "tab_selected.png",
    LightforgedButton = ART .. "button.png",
    LightforgedButtonPlain = ART .. "button_plain.png",
    LightforgedButtonDanger = ART .. "button_danger.png",
    LightforgedMote = ART .. "mote.png",
    -- The beacon's art (opening and closing).
    LightforgedBeam = ART .. "beam.png",
    LightforgedTrace = ART .. "trace.png",
    LightforgedHeat = ART .. "heat.png",
    LightforgedSigil = ART .. "sigil.png",
    LightforgedPillar = ART .. "pillar.png",
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = cinzel(22, "Text"),
    Section = cinzel(14, "Text"),
    SectionRecent = cinzel(14, "Gold"),
    SectionFree = cinzel(13, "Muted"),
    Count = { Color = "Muted" },
    Tab = cinzel(11, "Text"),
    TabSelected = cinzel(11, "GoldLight"),
    Footer = { Color = "TextSoft" },
    Empty = cinzel(18, "Muted"),
    DragHint = { Color = "Text", Shadow = DARK_SHADOW },
    ConfirmTitle = cinzel(18, "Gold"),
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
    ButtonPrimary = { Color = "GoldLight", Shadow = DARK_SHADOW },
    ButtonDanger = { Color = "Text", Shadow = DARK_SHADOW },
    Link = { Color = "Lavender" },
    LinkHover = { Color = "GoldLight" },
    MenuItem = { Color = "Text" },
    MenuItemSelected = { Color = "Gold" },
    DialogTitle = cinzel(18, "Gold"),
    DialogText = { Color = "TextSoft" },
    TopTab = cinzel(12, "Muted", false),
    TopTabHover = cinzel(12, "TextSoft", false),
    TopTabSelected = cinzel(12, "Gold", false),
    SettingsBrand = cinzel(22, "Text"),
    SettingsNavGroup = cinzel(11, "Gold", false),
    SettingsNav = { Color = "TextSoft" },
    SettingsNavHover = { Color = "Text" },
    SettingsNavSelected = { Color = "Text" },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = cinzel(25, "Text"),
    SettingsDescription = { Color = "TextSoft" },
    SettingsSection = cinzel(12, "Gold", false),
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
    -- The title starts past the sigil (a full bag) and the corner bracket (a small one).
    TitleInset = 16,
  },

  Motion = {
    -- The beacon overlays the panel, so the plain slide under it is quick; sections settle into place softly.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.4, Stagger = 0.04 },
    Ease = { Cascade = "outCubic" },
    Rise = 8,
  },

  Panel = {
    Fill = empyrium(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "BLEND" },
    Edge = false,
    DropGlow = { Color = "Radiance", Alpha = 0.18, BlendMode = "ADD" },
    Ornaments = {
      -- A full bag: the gold rail down its inner side over its edge, the cornice inside its top, the rune band along
      -- its bottom; by the title the Army of the Light's sigil, its light breathing.
      { Texture = "LightforgedRail", Point = "INNER", Width = 24, Tile = 192, X = -12, SubLevel = 2, Sizes = "Full" },
      { Texture = "LightforgedCrown", Point = "TOP", Height = 24, Tile = 96, SubLevel = 1, Sizes = "Full" },
      { Texture = "LightforgedTrim", Point = "BOTTOM", Height = 10, Tile = 80, SubLevel = 1, Sizes = "Full" },
      { Texture = "LightforgedGlow", Point = "TOPINNER", Width = 150, Height = 150, X = -75, Y = -43, Color = "Radiance",
        BlendMode = "ADD", SubLevel = 3, Sizes = "Full", Motion = { Pulse = { 0.14, 0.4 }, Period = 4 } },
      { Texture = "LightforgedCrest", Point = "TOPINNER", Width = 56, Height = 56, X = -28, Y = 4, SubLevel = 5,
        Sizes = "Full" },
      -- In the feather: shafts of holy light falling, a rune halo turning slowly in a glow, a naaru crystal floating.
      { Texture = "LightforgedShaft", Point = "TOPINNER", Width = 96, Height = 360, X = -112, Color = "Radiance",
        BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full",
        Motion = { Pulse = { 0.25, 0.6 }, Period = 7 } },
      { Texture = "LightforgedGlow", Point = "TOPINNER", Width = 120, Height = 120, X = -108, Y = 14,
        Color = "Radiance", Alpha = 0.5, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 6, Sizes = "Full",
        Motion = { Pulse = { 0.3, 0.6 }, Period = 5 } },
      { Texture = "LightforgedHalo", Point = "TOPINNER", Width = 72, Height = 72, X = -84, Y = 38, Color = "Gold",
        BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 7, Sizes = "Full", Motion = { Spin = 1, Period = 24 } },
      { Texture = "LightforgedCrystal", Point = "TOPINNER", Width = 22, Height = 44, X = -59, Y = 152, Layer = "ARTWORK",
        SubLevel = 1, Sizes = "Full", Motion = { Bob = 6, Period = 3.6 } },
      -- A small bag: the rail down both sides, the cornice along its top, the band along its bottom, gold brackets at
      -- each corner (each drawn for its own corner, lit from the top left).
      { Texture = "LightforgedRail", Point = "INNER", Width = 24, Tile = 192, X = -12, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "LightforgedRail", Point = "OUTER", Width = 24, Tile = 192, X = -12, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "LightforgedCrown", Point = "TOP", Height = 24, Tile = 96, Y = -6, Start = 20, End = 20, SubLevel = 1,
        Sizes = "Small" },
      { Texture = "LightforgedTrim", Point = "BOTTOM", Height = 10, Tile = 80, Y = 4, Start = 20, End = 20,
        SubLevel = 1, Sizes = "Small" },
      { Texture = "LightforgedCornerTL", Point = "TOPINNER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "LightforgedCornerTR", Point = "TOPOUTER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "LightforgedCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "LightforgedCornerBR", Point = "BOTTOMOUTER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
    },
    -- Forged under a beam of holy light as it opens, taken up a pillar of light as it closes (this addon's Beacon,
    -- themes/next/Beacon.lua). Opening: a beam slams down from 360 above the bag onto its bottom by 0.14; a sigil
    -- flares at its middle as it lands; molten gold runs round its edge by 0.42; it is stamped down in ten plates from
    -- the bottom up from 0.16, each glowing hot and cooling, the last landed by 0.62; motes rise in the beam, the last
    -- gone by 0.86; the bag shows from 0.5 to 0.85 (a bank waits a second for its panel to have shown) as the beam
    -- goes out by 0.86 and the gold edge by 0.88; the plates, over the bag once it has shown, fade by 0.93.
    -- Closing: the bag turns to sixteen slices of its own plating as it fades and hides at 0.3; a sigil turns at its
    -- middle and a pillar of light comes up from its bottom to 360 above it; from 0.14 the slices rise into it, the
    -- lowest first, squeezed thin and turning gold, the last by 1.0; motes rise in it, the last gone by 1.25; the pillar
    -- narrows to a thread by 1.22 and a flash at the bag's top marks it gone by 1.43. The sigil, the flash and the
    -- light's width are kept to the bag's (a small bag's sigil is its width across).
    Beacon = {
      Open = {
        Reveal = { 0.5, 0.85 },
        Beam = { Texture = "LightforgedBeam", Color = "Holy", BlendMode = "ADD", Width = 150, Above = 360,
          Drop = { 0, 0.14 }, Light = { 0, 0.04, 0.5, 0.86 } },
        Ring = { Texture = "LightforgedSigil", Color = "Radiance", BlendMode = "ADD", At = 0.14, Time = 0.5,
          Size = { 80, 520 }, Spin = 120 },
        Trace = { Texture = "LightforgedTrace", Color = "Radiance", BlendMode = "ADD", Width = 10, Run = { 0.14, 0.42 },
          Away = { 0.62, 0.88 } },
        Plates = { Texture = "LightforgedBody", Color = "White", Count = 10, Tile = 256, Forge = { 0.16, 0.62 },
          Stagger = 0.24, Drop = 28, Away = { 0.85, 0.93 },
          Heat = { Texture = "LightforgedHeat", Color = "Radiance", BlendMode = "ADD", Cool = 0.25, Tile = 128 } },
        Motes = { Texture = "LightforgedMote", Colors = { "Holy", "Radiance", "Naaru" }, BlendMode = "ADD", Count = 18,
          Size = { 10, 22 }, Born = { 0.08, 0.41 }, Life = 0.45, Rise = 140 },
      },
      Close = {
        Hide = 0.3,
        Vanish = { 0.12, 0.28 },
        Slices = { Texture = "LightforgedBody", Color = "White", Count = 16, Tile = 256, In = { 0.04, 0.12 },
          Rise = { 0.14, 1.0 }, Stagger = 0.4, Lift = 240, Squeeze = 0.08, Stretch = 1.6, Glow = "Radiance" },
        Pillar = { Texture = "LightforgedPillar", Color = "Holy", BlendMode = "ADD", Width = 160, Above = 360,
          Light = { 0.02, 0.2, 0.95, 1.25 }, Narrow = { 0.95, 1.22 } },
        Sigil = { Texture = "LightforgedSigil", Color = "Radiance", BlendMode = "ADD", Size = 320, Spin = 70,
          Light = { 0.04, 0.24, 0.9, 1.15 } },
        Motes = { Texture = "LightforgedMote", Colors = { "Holy", "Radiance" }, BlendMode = "ADD", Count = 24,
          Size = { 10, 22 }, Born = { 0.08, 0.75 }, Life = 0.5, Rise = 220 },
        Flash = { Texture = "LightforgedGlow", Color = "Holy", BlendMode = "ADD", At = 1.08, Size = 320, Time = 0.35 },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "Radiance", Alpha = 0.22, X = 24, Y = 14, BlendMode = "ADD" },
    -- A fine gold line out of the window, and a mote of holy light gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Gold", BlendMode = "BLEND",
      Glow = { { 0, 0.9 }, { 2, 0.25 }, { -2, 0.25 } } },
    Spark = { Texture = "LightforgedMote", Size = 24, Growth = 14, Color = "Holy", BlendMode = "ADD" },
    Cloud = false,
    Buttons = { Color = "Text", HoverColor = "GoldLight", ArtColor = "Art", ArtHoverColor = "White" },
  },

  Search = {
    Edge = { Color = "Gold", Size = 1, Idle = 0.35, Hover = 0.6, Focus = 0.9 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "GoldLight" },
  },

  Sections = {
    Line = { Color = "Gold", From = 0.5, To = 0, Size = 1 },
    Highlight = { Color = "Radiance", From = 0.08, To = 0 },
  },

  Tabs = {
    Fill = { Texture = "LightforgedTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "LightforgedTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Radiance", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Gold", Inner = 0.1, Outer = 0.5, Size = 1 },
  },

  -- Sparkles of holy light, gold and a little naaru blue.
  Sparkles = {
    Texture = "LightforgedMote",
    BlendMode = "ADD",
    Colors = { "Holy", "Radiance", "Naaru" },
    TwinkleSpeed = 5,
    TwinkleDepth = 0.5,
    Shrink = 0.25,
  },

  Chain = { Color = "Gold", BeadColor = "Holy", KnotColor = "Radiance" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.4 } },

  Dock = {
    Card = empyrium(),
    Glow = { Color = "Radiance" },
  },

  Currency = {
    Bar = { Track = { Color = "Text", Alpha = 0.15 }, Fill = { Color = "Gold", Alpha = 0.85 },
      Capped = { Color = "Crimson" } },
    Hover = { Color = "Text", Alpha = 0.06 },
    Drop = { Color = "Gold", Alpha = 0.4 },
    Slot = { Color = "Text" },
    Tracker = {
      Fill = empyrium(),
      Edge = { Color = "Gold", Alpha = 0.45 },
    },
  },

  Settings = {
    Fill = empyrium(),
    Wash = false,
    Edge = { Color = "Gold", Alpha = 0.45 },
    Sidebar = { Fill = { Color = "Text", Alpha = 0.04 }, Line = { Color = "Gold", Alpha = 0.4 } },
    Brand = { IconColor = "Gold", Line = { Color = "Gold", Alpha = 0.5 } },
    Search = { IconColor = "Text" },
    Back = { IconColor = "Text" },
    Nav = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "Radiance", Alpha = 0.14 },
      HoverFill = { Color = "Text", Alpha = 0.05 },
    },
    Header = { Close = { Color = "Text", HoverColor = "GoldLight" } },
    Content = {
      Card = { Color = "Text", Alpha = 0.035 },
      Divider = { Color = "Text", Alpha = 0.13 },
      Hover = { Color = "Text", Alpha = 0.05 },
    },
    Footer = { Line = { Color = "Gold", Alpha = 0.4 } },
    Cards = {
      Fill = { Color = "Text", Alpha = 0.035 }, HoverFill = { Color = "Text", Alpha = 0.08 },
      Edge = { Color = "Text", Alpha = 0.26 }, SelectedEdge = { Color = "Gold", Alpha = 0.9 },
    },
    Categories = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "Radiance", Alpha = 0.14 },
      HoverFill = { Color = "Text", Alpha = 0.05 },
    },
    BagCategories = {
      Fill = { Color = "Text", Alpha = 0.035 },
      HoverFill = { Color = "Text", Alpha = 0.05 },
    },
  },

  Controls = {
    ScrollBar = {
      Track = { Color = "Text", Alpha = 0.07 }, Thumb = { Color = "Gold", Alpha = 0.5 },
      ThumbHover = { Color = "Gold", Alpha = 0.75 }, ThumbDrag = { Color = "GoldLight", Alpha = 0.9 },
    },
    Toggle = {
      On = { Color = "Gold", Alpha = 0.9 }, Edge = { Color = "Gold", Alpha = 0.4 },
      Knob = { Color = "Text" }, KnobOn = { Color = "Holy" }, Hover = { Color = "Text", Alpha = 0.06 },
    },
    Button = {
      Plain = {
        Fill = plate("LightforgedButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plate("LightforgedButtonPlain", "White"),
        PressedFill = plate("LightforgedButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("LightforgedButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plate("LightforgedButton", "White"),
        PressedFill = plate("LightforgedButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("LightforgedButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plate("LightforgedButtonDanger", "White"),
        PressedFill = plate("LightforgedButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "BronzeDark" } },
    Slider = { Fill = { Color = "Gold" }, Thumb = { Color = "GoldLight" }, ThumbHover = { Color = "Holy" } },
    Dropdown = { Edge = { Color = "BronzeDark" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = empyrium(),
      Edge = { Color = "Gold", Alpha = 0.45 },
      HoverFill = { Color = "Radiance", Alpha = 0.14 },
      Check = { Color = "Gold" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Gold" }, Line = { Color = "Gold", Alpha = 0.35 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "Radiance", Alpha = 0.14 },
    },
    Dialog = {
      Card = empyrium(),
      Edge = { Color = "Gold", Alpha = 0.45 },
    },
  },

  Vendor = {
    Highlight = { 1, 0.86, 0.48, 0.1 },
    CardFill = { 0.96, 0.92, 0.84, 0.035 },
    CardHover = { 0.96, 0.92, 0.84, 0.07 },
  },

  -- Item buttons in dark niches in the plating: the icon cropped, a bronze edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.04, 0.03, 0.01, 0.92 }, BorderColor = { 0.55, 0.4, 0.18, 0.85 }, EdgeSize = 1 },
    Highlight = { Color = { 1, 0.86, 0.48, 0.2 } },
    Pushed = { Color = { 1, 0.86, 0.48, 0.3 } },
  },
})
