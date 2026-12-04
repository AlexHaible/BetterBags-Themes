local _, ns = ...

-- Races - Dark Iron Dwarf, for BetterBags Next: Shadowforge City, deep in Blackrock Mountain above the Molten Core, where
-- the black forge smelts Dark Iron. Asked: "we need to make another really, really fancy theme for dark iron dwarves.
-- do some research on dark iron architecture (shadowforge city, blackrock depths, molten forges, black iron), and make
-- it really glam like the others, with cool open and close animations (maybe open is the window cooling from flowing lava
-- into cracked obsidian, and close is it melting back down into magma that drips and pools away?) be super creative
-- here. go nuts."
--   At rest: black iron for a body, faintly hammered, a few hairline cooling cracks with embers deep in them, dark so
--     text reads; down the inner side a slim black iron rail whose channel runs with lava flowing down; along the top a
--     black iron lintel stepped like Shadowforge's halls, its rune slots glowing; a band of crusted slag glowing through
--     its cracks along the bottom; by the title an anvil, a hammer across it and a flame rising behind, the forge's glow
--     flickering. In the feather a lavafall pours down into the coals of a forge under an anvil, its fire flickering and
--     a glow round it. A small bag has the rail down both sides and black iron brackets at each corner. Embers for
--     sparkles; tabs of black iron plate, the chosen one heated; buttons of iron, heated iron and crimson-hot iron.
--   Opening and closing (this addon's ns.Magma, Magma.lua): lava pours down over the bag, flowing, and cools from its
--     edges in, running from white-hot through orange and red to dark as a crust of obsidian forms over it, its cracks
--     glowing on and dying to embers, steam rising and sparks spitting; the bag shows under the obsidian. Closing, heat
--     rises in it and it melts down, its top sagging and turning molten, drops of it falling into a pool of magma at its
--     bottom that drains away toward its middle, cooling, as smoke and embers rise.
--   Display text in Pirata One (fonts/darkiron, Rodrigo Fuenzalida and Nicolas Massi, SIL Open Font License; Latin
--     alphabets only, so other locales draw the client's font); text is warm parchment, its accents molten, every line
--     with a dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_darkiron.py's; ornaments are drawn for a bag whose inner side is on the left
-- (the backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "DarkIron\\"
local FONTS = ns.FONTS .. "darkiron\\"
-- The locales whose alphabets Pirata One covers (Latin).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in Pirata One: its size, colour and shadow.
local function pirata(size, color, shadow)
  return { File = FONTS .. "PirataOne-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (iron, heated iron or crimson-hot iron), in three pieces whatever its width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- Black iron, tiled at its own size, for every surface.
local function blackIron()
  return { Texture = "DarkIronBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

ns.RegisterNextTheme({
  Name = "RacesDarkIronDwarf",
  DisplayName = "Races - Dark Iron Dwarf",
  Description = "Shadowforge City's black iron: cooled out of flowing lava into cracked obsidian, and melted back down "
    .. "into magma that drips and pools away.",

  Palette = {
    Body = { 0.08, 0.065, 0.06, 1 },
    Stone = { 0.08, 0.065, 0.06, 1 },
    StoneLight = { 0.16, 0.13, 0.11, 1 },
    StoneShade = { 0.04, 0.03, 0.03, 1 },
    -- The forge's warmth over the top of the body, blended.
    Wash = { 1, 0.42, 0.12, 0.08 },
    Feather = { 0.05, 0.035, 0.03, 0.9 },
    -- Molten metal where Default is gold, ember where it is lavender; the lava's colours from white-hot to cinder.
    Gold = { 1, 0.62, 0.22, 1 },
    GoldLight = { 1, 0.8, 0.45, 1 },
    Lavender = { 1, 0.6, 0.35, 1 },
    WhiteHot = { 1, 0.96, 0.82, 1 },
    Molten = { 1, 0.78, 0.35, 1 },
    Ember = { 1, 0.45, 0.1, 1 },
    Magma = { 0.92, 0.3, 0.06, 1 },
    Scorch = { 0.5, 0.1, 0.03, 1 },
    Cinder = { 0.1, 0.06, 0.05, 1 },
    Steam = { 0.78, 0.74, 0.7, 1 },
    Smoke = { 0.3, 0.27, 0.25, 1 },
    Iron = { 0.3, 0.28, 0.27, 1 },
    IronDark = { 0.18, 0.16, 0.15, 1 },
    Text = { 0.95, 0.9, 0.82, 1 },
    TextSoft = { 0.84, 0.77, 0.66, 1 },
    Muted = { 0.62, 0.53, 0.44, 1 },
    Alarm = { 1, 0.45, 0.35, 1 },
    SearchHint = { 0.7, 0.6, 0.5, 1 },
    Shadow = { 0.02, 0.01, 0, 0.9 },
    Tab = { 0.08, 0.065, 0.06, 0.95 },
    TabSelected = { 0.3, 0.12, 0.04, 0.97 },
    Card = { 0.08, 0.065, 0.06, 0.98 },
    Scrim = { 0.03, 0.02, 0.01, 0.5 },
    SearchFill = { 0.04, 0.03, 0.03, 0.95 },
    SearchFillFocus = { 0.1, 0.07, 0.05, 0.97 },
    ButtonIcon = { 0.95, 0.9, 0.82, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 1, 0.78, 0.35, 1 },
    Warbank = { 0.2, 0.5, 0.7, 1 },
    WarbankWash = { 0.1, 0.3, 0.5, 0.18 },
    Guild = { 0.22, 0.5, 0.32, 1 },
    GuildWash = { 0.1, 0.32, 0.2, 0.18 },
    ControlFill = { 0.04, 0.03, 0.03, 1 },
    ControlHover = { 0.1, 0.07, 0.05, 1 },
    ControlPressed = { 0.03, 0.02, 0.02, 1 },
    Track = { 0.24, 0.18, 0.14, 1 },
    Danger = { 0.75, 0.18, 0.08, 1 },
    Crimson = { 0.75, 0.18, 0.08, 1 },
    Emerald = { 0.25, 0.6, 0.4, 1 },
    Sidebar = { 0.95, 0.9, 0.82, 0.04 },
    Gain = { 0.6, 0.92, 0.65, 1 },
    Capped = { 1, 0.45, 0.35, 1 },
    Unaffordable = { 1, 0.45, 0.35, 1 },
  },

  Textures = {
    DarkIronBody = ART .. "body.png",
    DarkIronRail = ART .. "rail.png",
    DarkIronChannel = ART .. "channel.png",
    DarkIronCrown = ART .. "crown.png",
    DarkIronTrim = ART .. "trim.png",
    DarkIronCrest = ART .. "crest.png",
    DarkIronGlow = ART .. "glow.png",
    DarkIronAnvil = ART .. "anvil.png",
    DarkIronFire = ART .. "fire.png",
    DarkIronLavafall = ART .. "lavafall.png",
    DarkIronCornerTL = ART .. "corner_tl.png",
    DarkIronCornerTR = ART .. "corner_tr.png",
    DarkIronCornerBL = ART .. "corner_bl.png",
    DarkIronCornerBR = ART .. "corner_br.png",
    DarkIronTab = ART .. "tab.png",
    DarkIronTabSelected = ART .. "tab_selected.png",
    DarkIronButton = ART .. "button.png",
    DarkIronButtonPlain = ART .. "button_plain.png",
    DarkIronButtonDanger = ART .. "button_danger.png",
    DarkIronEmber = ART .. "ember.png",
    -- The magma's art (opening and closing).
    DarkIronLava = ART .. "lava.png",
    DarkIronLip = ART .. "lip.png",
    DarkIronCrust = ART .. "crust.png",
    DarkIronCracks = ART .. "cracks.png",
    DarkIronSteam = ART .. "steam.png",
    DarkIronHeat = ART .. "heat.png",
    DarkIronRim = ART .. "rim.png",
    DarkIronDrip = ART .. "drip.png",
    DarkIronPool = ART .. "pool.png",
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = pirata(26, "Text"),
    Section = pirata(17, "Text"),
    SectionRecent = pirata(17, "Gold"),
    SectionFree = pirata(16, "Muted"),
    Count = { Color = "Muted" },
    Tab = pirata(14, "Text"),
    TabSelected = pirata(14, "GoldLight"),
    Footer = { Color = "TextSoft" },
    Empty = pirata(22, "Muted"),
    DragHint = { Color = "Text", Shadow = DARK_SHADOW },
    ConfirmTitle = pirata(22, "Gold"),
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
    DialogTitle = pirata(22, "Gold"),
    DialogText = { Color = "TextSoft" },
    TopTab = pirata(15, "Muted", false),
    TopTabHover = pirata(15, "TextSoft", false),
    TopTabSelected = pirata(15, "Gold", false),
    SettingsBrand = pirata(26, "Text"),
    SettingsNavGroup = pirata(14, "Gold", false),
    SettingsNav = { Color = "TextSoft" },
    SettingsNavHover = { Color = "Text" },
    SettingsNavSelected = { Color = "Text" },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = pirata(30, "Text"),
    SettingsDescription = { Color = "TextSoft" },
    SettingsSection = pirata(15, "Gold", false),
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
    -- The magma overlays the panel, so the plain slide under it is quick; sections settle into place softly.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.4, Stagger = 0.04 },
    Ease = { Cascade = "outCubic" },
    Rise = 8,
  },

  Panel = {
    Fill = blackIron(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "BLEND" },
    Edge = false,
    DropGlow = { Color = "Ember", Alpha = 0.18, BlendMode = "ADD" },
    Ornaments = {
      -- A full bag: lava running down the channel of the black iron rail down its inner side, the stepped lintel inside
      -- its top, the slag band along its bottom; by the title the anvil emblem, the forge's glow flickering behind it.
      { Texture = "DarkIronChannel", Point = "INNER", Width = 24, Tile = 96, X = -12, SubLevel = 1, Sizes = "Full",
        Motion = { Scroll = { Y = 16 } } },
      { Texture = "DarkIronRail", Point = "INNER", Width = 24, Tile = 192, X = -12, SubLevel = 2, Sizes = "Full" },
      { Texture = "DarkIronCrown", Point = "TOP", Height = 24, Tile = 96, SubLevel = 3, Sizes = "Full" },
      { Texture = "DarkIronTrim", Point = "BOTTOM", Height = 10, Tile = 80, SubLevel = 3, Sizes = "Full" },
      { Texture = "DarkIronGlow", Point = "TOPINNER", Width = 150, Height = 150, X = -75, Y = -43, Color = "Ember",
        Alpha = 0.4, BlendMode = "ADD", SubLevel = 4, Sizes = "Full", Motion = { Flicker = { Low = 0.55, Speed = 5 } } },
      { Texture = "DarkIronCrest", Point = "TOPINNER", Width = 56, Height = 56, X = -28, Y = 4, SubLevel = 5,
        Sizes = "Full" },
      -- In the feather: a lavafall pouring down into the coals of a forge under an anvil, its fire flickering behind
      -- the anvil, a glow round it.
      { Texture = "DarkIronLavafall", Point = "INNER", Width = 36, Tile = 144, X = -84, End = 60, Color = "Molten",
        BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full", Motion = { Scroll = { Y = 70 } } },
      { Texture = "DarkIronGlow", Point = "BOTTOMINNER", Width = 130, Height = 130, X = -131, Y = 20, Color = "Ember",
        Alpha = 0.6, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 6, Sizes = "Full",
        Motion = { Pulse = { 0.35, 0.7 }, Period = 3 } },
      { Texture = "DarkIronFire", Point = "BOTTOMINNER", Width = 40, Height = 64, X = -86, Y = -40, Color = "Molten",
        BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 7, Sizes = "Full",
        Motion = { Flicker = { Low = 0.6, Speed = 8 } } },
      { Texture = "DarkIronAnvil", Point = "BOTTOMINNER", Width = 72, Height = 72, X = -102, Y = -8, Layer = "ARTWORK",
        SubLevel = 1, Sizes = "Full" },
      -- A small bag: the rail and its lava down both sides, the lintel along its top, the slag band along its bottom,
      -- black iron brackets at each corner (each drawn for its own corner, lit from the top left).
      { Texture = "DarkIronChannel", Point = "INNER", Width = 24, Tile = 96, X = -12, Start = 20, End = 20,
        SubLevel = 1, Sizes = "Small", Motion = { Scroll = { Y = 16 } } },
      { Texture = "DarkIronRail", Point = "INNER", Width = 24, Tile = 192, X = -12, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "DarkIronChannel", Point = "OUTER", Width = 24, Tile = 96, X = -12, Start = 20, End = 20,
        SubLevel = 1, Sizes = "Small", Motion = { Scroll = { Y = 16 } } },
      { Texture = "DarkIronRail", Point = "OUTER", Width = 24, Tile = 192, X = -12, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "DarkIronCrown", Point = "TOP", Height = 24, Tile = 96, Y = -6, Start = 20, End = 20, SubLevel = 3,
        Sizes = "Small" },
      { Texture = "DarkIronTrim", Point = "BOTTOM", Height = 10, Tile = 80, Y = 4, Start = 20, End = 20,
        SubLevel = 3, Sizes = "Small" },
      { Texture = "DarkIronCornerTL", Point = "TOPINNER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "DarkIronCornerTR", Point = "TOPOUTER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "DarkIronCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "DarkIronCornerBR", Point = "BOTTOMOUTER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
    },
    -- Cooled out of lava as it opens, melted into magma as it closes (this addon's Magma, themes/next/Magma.lua).
    -- Opening: lava pours down over the bag by 0.22, a white-hot lip at its front, flowing; from 0.2 the bag cools in
    -- 6 x 11 cells, its edges first, each over 0.42 from molten yellow through orange and red to cinder as a crust of
    -- obsidian forms over it, its cracks glowing on and dying over 0.25, every cell cooled by 0.8; steam rises off it
    -- and sparks spit; the bag shows under the obsidian from 0.55 to 0.85 (a bank waits a second for its panel to have
    -- shown), and the obsidian fades by 0.93.
    -- Closing: the bag turns to 20 columns of its own black iron as it fades and hides at 0.3, heat rising in them from
    -- its bottom; from 0.14 it melts down, its middle first, its top sagging in a soft line with a molten rim and turning
    -- to magma, all gone by 1.0; glowing drops fall from the melting top into a pool of magma rising at its bottom, which
    -- drains toward its
    -- middle from 1.0, cooling to cinder, gone by 1.45; smoke and embers rise.
    Magma = {
      Open = {
        Reveal = { 0.55, 0.85 },
        Away = { 0.85, 0.93 },
        Lava = { Texture = "DarkIronLava", Ramp = { "Molten", "Ember", "Magma", "Scorch", "Cinder" },
          Tile = 256, Flow = 70, Pour = { 0, 0.22 } },
        Lip = { Texture = "DarkIronLip", Color = "WhiteHot", BlendMode = "ADD", Height = 26 },
        Crust = { Texture = "DarkIronCrust", Color = "White", Tile = 256, Across = 6, Down = 11, Cool = { 0.2, 0.8 },
          Each = 0.42, Spread = 0.08 },
        Cracks = { Texture = "DarkIronCracks", Color = "Ember", BlendMode = "ADD", Embers = 0.25 },
        Steam = { Texture = "DarkIronSteam", Colors = { "Steam", "Smoke" }, Alpha = 0.55, Count = 14,
          Size = { 40, 90 }, Born = { 0.25, 0.6 }, Life = 0.3, Rise = 90, Growth = 0.8 },
        Sparks = { Texture = "DarkIronEmber", Colors = { "WhiteHot", "Molten", "Ember" }, BlendMode = "ADD", Count = 16,
          Size = { 6, 14 }, Born = { 0.04, 0.5 }, Life = 0.35, Rise = 160 },
      },
      Close = {
        Hide = 0.3,
        Vanish = { 0.12, 0.28 },
        Heat = { Texture = "DarkIronHeat", Color = "Ember", BlendMode = "ADD", Light = { 0, 0.2, 0.7, 1.0 } },
        Columns = { Texture = "DarkIronBody", Color = "White", Count = 20, Tile = 256, In = { 0.03, 0.11 },
          Melt = { 0.14, 1.0 }, Stagger = 0.3, Sag = 0.3, Glow = "Magma" },
        Rim = { Texture = "DarkIronRim", Color = "Molten", BlendMode = "ADD", Height = 34 },
        Drips = { Texture = "DarkIronDrip", Color = "Molten", BlendMode = "ADD", Count = 22, Size = { 9, 16 },
          Born = { 0.2, 0.9 }, Life = 0.5, Fall = 900, Stretch = 1.2 },
        Pool = { Texture = "DarkIronPool", Color = "Magma", Height = 46, Fill = { 0.2, 1.0 }, Drain = { 1.0, 1.45 },
          Cold = "Cinder" },
        Smoke = { Texture = "DarkIronSteam", Colors = { "Smoke" }, Alpha = 0.5, Count = 14, Size = { 40, 90 },
          Born = { 0.2, 1.0 }, Life = 0.45, Rise = 110, Growth = 0.9 },
        Embers = { Texture = "DarkIronEmber", Colors = { "Molten", "Ember" }, BlendMode = "ADD", Count = 18,
          Size = { 6, 12 }, Born = { 0.1, 1.0 }, Life = 0.4, Rise = 180 },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "Ember", Alpha = 0.2, X = 24, Y = 14, BlendMode = "ADD" },
    -- A thin molten line out of the window, and an ember gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Ember", BlendMode = "BLEND",
      Glow = { { 0, 0.9 }, { 2, 0.25 }, { -2, 0.25 } } },
    Spark = { Texture = "DarkIronEmber", Size = 24, Growth = 14, Color = "Molten", BlendMode = "ADD" },
    Cloud = false,
    Buttons = { Color = "Text", HoverColor = "GoldLight", ArtColor = "Art", ArtHoverColor = "White" },
  },

  Search = {
    Edge = { Color = "Ember", Size = 1, Idle = 0.3, Hover = 0.55, Focus = 0.9 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "GoldLight" },
  },

  Sections = {
    Line = { Color = "Ember", From = 0.5, To = 0, Size = 1 },
    Highlight = { Color = "Ember", From = 0.08, To = 0 },
  },

  Tabs = {
    Fill = { Texture = "DarkIronTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "DarkIronTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Ember", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Ember", Inner = 0.1, Outer = 0.5, Size = 1 },
  },

  -- Embers rising off the forge.
  Sparkles = {
    Texture = "DarkIronEmber",
    BlendMode = "ADD",
    Colors = { "Molten", "Ember", "Magma" },
    TwinkleSpeed = 6,
    TwinkleDepth = 0.5,
    Shrink = 0.35,
  },

  Chain = { Color = "Ember", BeadColor = "Molten", KnotColor = "WhiteHot" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.45 } },

  Dock = {
    Card = blackIron(),
    Glow = { Color = "Ember" },
  },

  Currency = {
    Bar = { Track = { Color = "Text", Alpha = 0.15 }, Fill = { Color = "Gold", Alpha = 0.85 },
      Capped = { Color = "Crimson" } },
    Hover = { Color = "Text", Alpha = 0.06 },
    Drop = { Color = "Gold", Alpha = 0.4 },
    Slot = { Color = "Text" },
    Tracker = {
      Fill = blackIron(),
      Edge = { Color = "Ember", Alpha = 0.45 },
    },
  },

  Settings = {
    Fill = blackIron(),
    Wash = false,
    Edge = { Color = "Ember", Alpha = 0.45 },
    Sidebar = { Fill = { Color = "Text", Alpha = 0.04 }, Line = { Color = "Ember", Alpha = 0.4 } },
    Brand = { IconColor = "Gold", Line = { Color = "Ember", Alpha = 0.5 } },
    Search = { IconColor = "Text" },
    Back = { IconColor = "Text" },
    Nav = {
      Indicator = { Color = "Ember" },
      SelectedFill = { Color = "Ember", Alpha = 0.14 },
      HoverFill = { Color = "Text", Alpha = 0.05 },
    },
    Header = { Close = { Color = "Text", HoverColor = "GoldLight" } },
    Content = {
      Card = { Color = "Text", Alpha = 0.035 },
      Divider = { Color = "Text", Alpha = 0.13 },
      Hover = { Color = "Text", Alpha = 0.05 },
    },
    Footer = { Line = { Color = "Ember", Alpha = 0.4 } },
    Cards = {
      Fill = { Color = "Text", Alpha = 0.035 }, HoverFill = { Color = "Text", Alpha = 0.08 },
      Edge = { Color = "Text", Alpha = 0.26 }, SelectedEdge = { Color = "Ember", Alpha = 0.9 },
    },
    Categories = {
      Indicator = { Color = "Ember" },
      SelectedFill = { Color = "Ember", Alpha = 0.14 },
      HoverFill = { Color = "Text", Alpha = 0.05 },
    },
    BagCategories = {
      Fill = { Color = "Text", Alpha = 0.035 },
      HoverFill = { Color = "Text", Alpha = 0.05 },
    },
  },

  Controls = {
    ScrollBar = {
      Track = { Color = "Text", Alpha = 0.07 }, Thumb = { Color = "Ember", Alpha = 0.5 },
      ThumbHover = { Color = "Ember", Alpha = 0.75 }, ThumbDrag = { Color = "Molten", Alpha = 0.9 },
    },
    Toggle = {
      On = { Color = "Ember", Alpha = 0.9 }, Edge = { Color = "Ember", Alpha = 0.4 },
      Knob = { Color = "Text" }, KnobOn = { Color = "WhiteHot" }, Hover = { Color = "Text", Alpha = 0.06 },
    },
    Button = {
      Plain = {
        Fill = plate("DarkIronButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plate("DarkIronButtonPlain", "White"),
        PressedFill = plate("DarkIronButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("DarkIronButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plate("DarkIronButton", "White"),
        PressedFill = plate("DarkIronButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("DarkIronButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plate("DarkIronButtonDanger", "White"),
        PressedFill = plate("DarkIronButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "IronDark" } },
    Slider = { Fill = { Color = "Ember" }, Thumb = { Color = "Molten" }, ThumbHover = { Color = "WhiteHot" } },
    Dropdown = { Edge = { Color = "IronDark" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = blackIron(),
      Edge = { Color = "Ember", Alpha = 0.45 },
      HoverFill = { Color = "Ember", Alpha = 0.14 },
      Check = { Color = "Molten" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Ember" }, Line = { Color = "Ember", Alpha = 0.35 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "Ember", Alpha = 0.14 },
    },
    Dialog = {
      Card = blackIron(),
      Edge = { Color = "Ember", Alpha = 0.45 },
    },
  },

  Vendor = {
    Highlight = { 1, 0.45, 0.1, 0.1 },
    CardFill = { 0.95, 0.9, 0.82, 0.035 },
    CardHover = { 0.95, 0.9, 0.82, 0.07 },
  },

  -- Item buttons in dark niches in the iron: the icon cropped, an iron edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.02, 0.015, 0.01, 0.92 }, BorderColor = { 0.32, 0.28, 0.26, 0.85 }, EdgeSize = 1 },
    Highlight = { Color = { 1, 0.45, 0.1, 0.2 } },
    Pushed = { Color = { 1, 0.45, 0.1, 0.3 } },
  },
})
