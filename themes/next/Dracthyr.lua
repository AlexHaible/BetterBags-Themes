local _, ns = ...

-- Races - Dracthyr, for BetterBags Next: the dracthyr, made by Neltharion and woken in the Forbidden Reach, wielding the
-- magic of all five flights; the Dragon Isles' draconic architecture, "defined by gilded edges and sharp points", among
-- titan-forged halls. Asked: "we need to make another really, really fancy theme for dracthyr. do some research on
-- dracthyr architecture (forbidden reach, dragon isles, titan-touched dragonflight motifs, scales), and make it really
-- glam like the others, with cool open and close animations (maybe open is the window hatching out of a cracking dragon
-- egg, and close is a blast of evoker flame that chars it to embers that scatter like scales?) be super creative here.
-- go nuts."
--   At rest: a body of dark violet-black dragon scales, a faint iridescent sheen on their rims, dark so text reads; down
--     the inner side a dorsal ridge of bronze spines with gold tips; along the top a gilded titan band of sharp points
--     set with amethysts; along the bottom a bronze band set with the five flights' gems (red, blue, green, bronze and
--     the black flight's amethyst); by the title the theme's own emblem (not the game's crest): a dragon's eye in a gold
--     claw setting, a light breathing behind it, blinking now and then. In the feather a dragon's horn wearing a gold
--     signet (dracthyr wear their names on their horns), and a dragon egg in an obsidian and gold nest at the foot, light
--     flickering through its cracks; ash and embers drift down the feather and faintly behind the items. A small bag has
--     the ridge down both sides and gold corner fittings. Gold glints and the flights' colours for sparkles; scaled
--     tabs, the chosen one gold-rimmed with amethyst light; buttons of amethyst, scales and ember red.
--   Opening and closing (this addon's ns.Hatch, Hatch.lua): the bag hatches out of a dragon egg that appears in its
--     middle, rocks and cracks, light beating through, and bursts, its shell flying apart in a flash as the bag's own
--     scales grow out of it. Closing, a wall of evoker flame crosses it from the outer side, its colours swirling through
--     the flights' to red (Pyre), charring it cell by cell; the embers flare and it flakes away into glowing scales in
--     the five flights' colours that rise and drift off toward the inner side.
--   Display text in New Rocker (titles; Pablo Impallari, Brenda Gallo, Rodrigo Fuenzalida) and Spectral SC (sections,
--     tabs; Production Type), fonts/dracthyr, both SIL Open Font License, Latin alphabets only, so other locales draw the
--     client's font; text a warm ivory, its accents gold, every line with a dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_dracthyr.py's; ornaments are drawn for a bag whose inner side is on the left
-- (the backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "Dracthyr\\"
local FONTS = ns.FONTS .. "dracthyr\\"
-- The locales whose alphabets New Rocker and Spectral SC cover (Latin).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }
-- The five flights: red, blue, green, bronze and the black flight's amethyst.
local FLIGHTS = { "FlightRed", "FlightBlue", "FlightGreen", "FlightBronze", "FlightBlack" }

-- A role in New Rocker (sharp, for large text) or Spectral SC (small capitals, for smaller text).
local function horned(size, color, shadow)
  return { File = FONTS .. "NewRocker-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

local function carved(size, color, shadow)
  return { File = FONTS .. "SpectralSC-SemiBold.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (amethyst, scales or ember red), in three pieces whatever its width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- Dragon scales, tiled at their own size, for every surface.
local function scales()
  return { Texture = "DracthyrBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

ns.RegisterNextTheme({
  Name = "RacesDracthyr",
  DisplayName = "Races - Dracthyr",
  Description = "The Forbidden Reach and the Dragon Isles: hatched from a dragon egg, charred by evoker flame into "
    .. "scales on the wind.",

  Palette = {
    Body = { 0.07, 0.05, 0.09, 1 },
    Stone = { 0.07, 0.05, 0.09, 1 },
    StoneLight = { 0.24, 0.18, 0.28, 1 },
    StoneShade = { 0.03, 0.02, 0.04, 1 },
    -- An amethyst light over the top of the body, blended.
    Wash = { 0.7, 0.5, 1, 0.06 },
    Feather = { 0.04, 0.03, 0.05, 0.9 },
    -- Gold where Default is gold, amethyst where it is lavender; the five flights; ember and char for the flame.
    Gold = { 0.94, 0.75, 0.4, 1 },
    GoldLight = { 1, 0.9, 0.62, 1 },
    Lavender = { 0.74, 0.6, 1, 1 },
    Amethyst = { 0.66, 0.46, 1, 1 },
    Ember = { 1, 0.56, 0.24, 1 },
    EmberGlow = { 1, 0.7, 0.35, 1 },
    Char = { 0.05, 0.03, 0.03, 1 },
    FlightRed = { 1, 0.36, 0.24, 1 },
    FlightBlue = { 0.4, 0.66, 1, 1 },
    FlightGreen = { 0.44, 0.94, 0.56, 1 },
    FlightBronze = { 1, 0.78, 0.4, 1 },
    FlightBlack = { 0.72, 0.48, 1, 1 },
    Text = { 0.96, 0.92, 0.86, 1 },
    TextSoft = { 0.84, 0.8, 0.74, 1 },
    Muted = { 0.62, 0.57, 0.6, 1 },
    Alarm = { 1, 0.5, 0.4, 1 },
    SearchHint = { 0.7, 0.64, 0.68, 1 },
    Shadow = { 0.01, 0.005, 0.02, 0.9 },
    Tab = { 0.07, 0.05, 0.09, 0.95 },
    TabSelected = { 0.16, 0.11, 0.2, 0.97 },
    Card = { 0.07, 0.05, 0.09, 0.98 },
    Scrim = { 0.02, 0.01, 0.03, 0.5 },
    SearchFill = { 0.03, 0.02, 0.04, 0.95 },
    SearchFillFocus = { 0.06, 0.045, 0.08, 0.97 },
    ButtonIcon = { 0.96, 0.92, 0.86, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 1, 0.9, 0.62, 1 },
    Warbank = { 0.4, 0.66, 1, 1 },
    WarbankWash = { 0.15, 0.3, 0.55, 0.18 },
    Guild = { 0.44, 0.94, 0.56, 1 },
    GuildWash = { 0.15, 0.4, 0.22, 0.18 },
    ControlFill = { 0.03, 0.02, 0.04, 1 },
    ControlHover = { 0.08, 0.06, 0.1, 1 },
    ControlPressed = { 0.02, 0.015, 0.03, 1 },
    Track = { 0.22, 0.17, 0.26, 1 },
    Danger = { 0.85, 0.28, 0.16, 1 },
    Crimson = { 0.85, 0.24, 0.16, 1 },
    Emerald = { 0.44, 0.94, 0.56, 1 },
    Sidebar = { 0.96, 0.92, 0.86, 0.04 },
    Gain = { 0.6, 0.94, 0.7, 1 },
    Capped = { 1, 0.5, 0.4, 1 },
    Unaffordable = { 1, 0.5, 0.4, 1 },
  },

  Textures = {
    DracthyrBody = ART .. "body.png",
    DracthyrSpine = ART .. "spine.png",
    DracthyrSpineOuter = ART .. "spine_outer.png",
    DracthyrCrown = ART .. "crown.png",
    DracthyrTrim = ART .. "trim.png",
    DracthyrCrest = ART .. "crest_lid.png",
    DracthyrEye = ART .. "crest_eye.png",
    DracthyrGlow = ART .. "glow.png",
    DracthyrNest = ART .. "nest.png",
    DracthyrNestCracks = ART .. "nest_cracks.png",
    DracthyrHorn = ART .. "horn.png",
    DracthyrAsh = ART .. "ash.png",
    DracthyrScale = ART .. "scale.png",
    DracthyrGlint = ART .. "glint.png",
    DracthyrCornerTL = ART .. "corner_tl.png",
    DracthyrCornerTR = ART .. "corner_tr.png",
    DracthyrCornerBL = ART .. "corner_bl.png",
    DracthyrCornerBR = ART .. "corner_br.png",
    DracthyrTab = ART .. "tab.png",
    DracthyrTabSelected = ART .. "tab_selected.png",
    DracthyrButton = ART .. "button.png",
    DracthyrButtonPlain = ART .. "button_plain.png",
    DracthyrButtonDanger = ART .. "button_danger.png",
    -- The hatch engine's art (opening and closing).
    DracthyrEgg = ART .. "egg.png",
    DracthyrCracks = ART .. "cracks.png",
    DracthyrFlame = ART .. "flame.png",
    DracthyrEmbers = ART .. "embers.png",
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = horned(27, "Text"),
    Section = carved(15, "Text"),
    SectionRecent = carved(15, "Gold"),
    SectionFree = carved(14, "Muted"),
    Count = { Color = "Muted" },
    Tab = carved(13, "Text"),
    TabSelected = carved(13, "GoldLight"),
    Footer = { Color = "TextSoft" },
    Empty = horned(21, "Muted"),
    DragHint = { Color = "Text", Shadow = DARK_SHADOW },
    ConfirmTitle = horned(21, "Gold"),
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
    LinkHover = { Color = "GoldLight" },
    MenuItem = { Color = "Text" },
    MenuItemSelected = { Color = "Gold" },
    DialogTitle = horned(21, "Gold"),
    DialogText = { Color = "TextSoft" },
    TopTab = carved(14, "Muted", false),
    TopTabHover = carved(14, "TextSoft", false),
    TopTabSelected = carved(14, "Gold", false),
    SettingsBrand = horned(27, "Text"),
    SettingsNavGroup = carved(13, "Gold", false),
    SettingsNav = { Color = "TextSoft" },
    SettingsNavHover = { Color = "Text" },
    SettingsNavSelected = { Color = "Text" },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = horned(30, "Text"),
    SettingsDescription = { Color = "TextSoft" },
    SettingsSection = carved(14, "Gold", false),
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
    -- The title starts past the emblem (a full bag) and the corner fitting (a small one).
    TitleInset = 16,
  },

  Motion = {
    -- The hatch overlays the panel, so the plain slide under it is quick; sections settle into place softly.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.42, Stagger = 0.04 },
    Ease = { Cascade = "outCubic" },
    Rise = 8,
  },

  Panel = {
    Fill = scales(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "BLEND" },
    Edge = false,
    DropGlow = { Color = "Amethyst", Alpha = 0.18, BlendMode = "ADD" },
    Ornaments = {
      -- A full bag: the dorsal ridge down its inner side over its edge, the gilded band inside its top, the flights'
      -- band along its bottom; by the title the dragon's eye, a light breathing behind it, blinking now and then (the
      -- open eye drawn over its closed lid).
      { Texture = "DracthyrSpine", Point = "INNER", Width = 24, Tile = 192, X = -12, SubLevel = 2, Sizes = "Full" },
      { Texture = "DracthyrCrown", Point = "TOP", Height = 24, Tile = 96, SubLevel = 3, Sizes = "Full" },
      { Texture = "DracthyrTrim", Point = "BOTTOM", Height = 12, Tile = 96, SubLevel = 3, Sizes = "Full" },
      { Texture = "DracthyrGlow", Point = "TOPINNER", Width = 150, Height = 150, X = -75, Y = -43, Color = "Amethyst",
        BlendMode = "ADD", SubLevel = 4, Sizes = "Full", Motion = { Pulse = { 0.14, 0.34 }, Period = 4 } },
      { Texture = "DracthyrCrest", Point = "TOPINNER", Width = 56, Height = 56, X = -28, Y = 4, SubLevel = 5,
        Sizes = "Full" },
      { Texture = "DracthyrEye", Point = "TOPINNER", Width = 56, Height = 56, X = -28, Y = 4, SubLevel = 6,
        Sizes = "Full", Motion = { Blink = { Every = { 4, 9 }, Time = 0.14, Twice = 0.25 } } },
      -- In the feather: a horn wearing a gold signet, curling from the top corner; a dragon egg in its nest at the foot,
      -- light flickering through its cracks.
      { Texture = "DracthyrHorn", Point = "TOPINNER", Width = 104, Height = 104, X = -116, Y = 0, Layer = "BACKGROUND",
        SubLevel = 6, Sizes = "Full" },
      { Texture = "DracthyrGlow", Point = "BOTTOMINNER", Width = 130, Height = 130, X = -131, Y = 25, Color = "Amethyst",
        Alpha = 0.55, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full",
        Motion = { Flicker = { Low = 0.6, Speed = 3 } } },
      { Texture = "DracthyrNest", Point = "BOTTOMINNER", Width = 72, Height = 72, X = -100, Y = -6,
        Layer = "ARTWORK", SubLevel = 1, Sizes = "Full" },
      { Texture = "DracthyrNestCracks", Point = "BOTTOMINNER", Width = 72, Height = 72, X = -100, Y = -6,
        Color = "EmberGlow", BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 2, Sizes = "Full",
        Motion = { Flicker = { Low = 0.45, Speed = 4 } } },
      -- A small bag: the ridge down both sides (its spikes pointing out on each: the outer side's own art), the gilded band along its top, the flights' band along its bottom, a
      -- gold fitting at each corner (each drawn for its own corner, lit from the top left).
      { Texture = "DracthyrSpine", Point = "INNER", Width = 24, Tile = 192, X = -12, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "DracthyrSpineOuter", Point = "OUTER", Width = 24, Tile = 192, X = -12, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "DracthyrCrown", Point = "TOP", Height = 24, Tile = 96, Y = -6, Start = 20, End = 20, SubLevel = 3,
        Sizes = "Small" },
      { Texture = "DracthyrTrim", Point = "BOTTOM", Height = 12, Tile = 96, Y = 4, Start = 20, End = 20,
        SubLevel = 3, Sizes = "Small" },
      { Texture = "DracthyrCornerTL", Point = "TOPINNER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "DracthyrCornerTR", Point = "TOPOUTER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "DracthyrCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "DracthyrCornerBR", Point = "BOTTOMOUTER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
    },
    -- Ash and embers drifting down the feather, out into the world, and a few behind the items, a gust now and then
    -- (BetterBags' NextSnow, as the Halloween theme's leaves). Appearance > Animation > Snow, Leaves and Stars turns
    -- them off.
    Snow = {
      Flakes = {
        { Where = "Feather", Texture = "DracthyrAsh", Count = 12, Size = { 4, 8 }, Fall = { 10, 22 }, Drift = 8,
          Wobble = { 8, 0.4 }, Alpha = { 0.5, 0.9 }, Colors = { "Ember", "EmberGlow", "Amethyst" }, BlendMode = "ADD" },
        { Where = "Body", Texture = "DracthyrAsh", Count = 5, Size = { 3, 6 }, Fall = { 6, 14 }, Drift = 5,
          Wobble = { 6, 0.35 }, Alpha = { 0.18, 0.32 }, Colors = { "Ember", "Amethyst" }, BlendMode = "ADD" },
      },
      Gusts = { Every = 18, Time = 2.4, Strength = 60 },
    },
    -- Hatched out of an egg as it opens, charred by flame into scales on the wind as it closes (this addon's Hatch,
    -- themes/next/Hatch.lua). Opening: the egg (190 across, at most 0.7 of the body) grows in over 0 to 0.1, rocks and
    -- cracks in 4 stages from 0.12 to 0.42, light beating through, and bursts at 0.46 into 4 x 5 pieces of its shell
    -- that fly apart and fall, gone by 1.01, a flash swelling from 0.42 to 0.74 and sparks bursting out; the bag's
    -- scales grow out of it from 0.46 to 0.66. The bag shows under them from 0.66 to 0.84 (a bank waits a second for its
    -- panel to have shown), the scales fading by 0.94.
    -- Closing: the bag turns to 5 x 7 cells of its own scales as it fades (0.14 to 0.3) and hides at 0.32; a wall of
    -- flame crosses it from its outer side from 0.3 (once the bag has faded from under it) to 0.72, its colour swirling
    -- through the flights' to red; each cell burns over 0.28, charring, its embers flaring, flaking away into two
    -- glowing scales that rise and drift toward the inner side and up to 160 past it, gone by 1.92.
    Hatch = {
      Open = {
        Reveal = { 0.66, 0.84 },
        Away = { 0.84, 0.94 },
        Egg = { Texture = "DracthyrEgg", Color = "White", Size = 190, Appear = { 0, 0.1 }, Rock = { 7, 3 },
          Burst = 0.46 },
        Cracks = { Texture = "DracthyrCracks", Color = "EmberGlow", Frames = 4, Time = { 0.12, 0.42 },
          Glow = "DracthyrGlow", GlowColor = "Ember" },
        Shell = { Across = 4, Down = 5, Speed = { 120, 320 }, Spin = 300, Gravity = 700, Life = 0.55, Reach = 120 },
        Flash = { Texture = "DracthyrGlow", Color = "GoldLight", Size = 2.4, Time = { 0.42, 0.74 } },
        Emerge = { Texture = "DracthyrBody", Color = "White", Tile = 256, Grow = { 0.46, 0.66 } },
        Sparks = { Texture = "DracthyrAsh", Colors = { "EmberGlow", "GoldLight", "Amethyst" }, Count = 18,
          Size = { 5, 9 }, Born = { 0.46, 0.52 }, Life = 0.5, Speed = { 120, 360 }, Lift = 150, Reach = 120 },
      },
      Close = {
        Hide = 0.32,
        Vanish = { 0.14, 0.3 },
        Cells = { Texture = "DracthyrBody", Color = "White", Tile = 256, Across = 5, Down = 7, In = { 0.04, 0.12 },
          Sweep = { 0.3, 0.72 }, Stagger = 0.08, Burn = 0.28, Turn = 40, Char = "Char", Embers = "DracthyrEmbers",
          EmberColor = "Ember", EmberTile = 128 },
        Flame = { Texture = "DracthyrFlame", Colors = { "FlightBlue", "FlightGreen", "FlightBronze", "FlightBlack",
          "FlightRed" }, BlendMode = "ADD", Width = 130, Tile = 128, Scroll = 1.6 },
        Scales = { Texture = "DracthyrScale", Colors = FLIGHTS, BlendMode = "BLEND", Each = 2, Size = { 22, 32 }, Life = 0.9,
          Drift = 300,
          Lift = 70, Sway = { 10, 1.4 }, Spin = 200, Reach = 160 },
        Sparks = { Texture = "DracthyrAsh", Colors = { "Ember", "GoldLight" }, Count = 16, Size = { 4, 7 },
          Born = { 0.3, 0.72 }, Life = 0.5, Speed = { 40, 120 }, Lift = 120, Reach = 160 },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "Amethyst", Alpha = 0.2, X = 24, Y = 14, BlendMode = "ADD" },
    -- A thin gold line out of the window, and a glint gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Gold", BlendMode = "BLEND",
      Glow = { { 0, 0.9 }, { 2, 0.25 }, { -2, 0.25 } } },
    Spark = { Texture = "DracthyrGlint", Size = 22, Growth = 8, Color = "GoldLight", BlendMode = "ADD" },
    Cloud = false,
    Buttons = { Color = "Text", HoverColor = "GoldLight", ArtColor = "Art", ArtHoverColor = "White" },
  },

  Search = {
    Edge = { Color = "Gold", Size = 1, Idle = 0.3, Hover = 0.55, Focus = 0.9 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "GoldLight" },
  },

  Sections = {
    Line = { Color = "Gold", From = 0.5, To = 0, Size = 1 },
    Highlight = { Color = "Amethyst", From = 0.08, To = 0 },
  },

  Tabs = {
    Fill = { Texture = "DracthyrTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "DracthyrTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Amethyst", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Gold", Inner = 0.1, Outer = 0.5, Size = 1 },
  },

  -- Gold glints and the five flights' colours.
  Sparkles = {
    Texture = "DracthyrGlint",
    BlendMode = "ADD",
    Colors = { "Gold", "GoldLight", "FlightRed", "FlightBlue", "FlightGreen", "FlightBlack" },
    TwinkleSpeed = 5,
    TwinkleDepth = 0.5,
    Shrink = 0.3,
  },

  Chain = { Color = "Gold", BeadColor = "GoldLight", KnotColor = "Amethyst" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.45 } },

  Dock = {
    Card = scales(),
    Glow = { Color = "Amethyst" },
  },

  Currency = {
    Bar = { Track = { Color = "Text", Alpha = 0.15 }, Fill = { Color = "Gold", Alpha = 0.85 },
      Capped = { Color = "Crimson" } },
    Hover = { Color = "Text", Alpha = 0.06 },
    Drop = { Color = "Gold", Alpha = 0.4 },
    Slot = { Color = "Text" },
    Tracker = {
      Fill = scales(),
      Edge = { Color = "Gold", Alpha = 0.45 },
    },
  },

  Settings = {
    Fill = scales(),
    Wash = false,
    Edge = { Color = "Gold", Alpha = 0.45 },
    Sidebar = { Fill = { Color = "Text", Alpha = 0.04 }, Line = { Color = "Gold", Alpha = 0.4 } },
    Brand = { IconColor = "Gold", Line = { Color = "Gold", Alpha = 0.5 } },
    Search = { IconColor = "Text" },
    Back = { IconColor = "Text" },
    Nav = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "Amethyst", Alpha = 0.12 },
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
      SelectedFill = { Color = "Amethyst", Alpha = 0.12 },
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
      On = { Color = "Amethyst", Alpha = 0.9 }, Edge = { Color = "Gold", Alpha = 0.4 },
      Knob = { Color = "Text" }, KnobOn = { Color = "White" }, Hover = { Color = "Text", Alpha = 0.06 },
    },
    Button = {
      Plain = {
        Fill = plate("DracthyrButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plate("DracthyrButtonPlain", "White"),
        PressedFill = plate("DracthyrButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("DracthyrButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plate("DracthyrButton", "White"),
        PressedFill = plate("DracthyrButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("DracthyrButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plate("DracthyrButtonDanger", "White"),
        PressedFill = plate("DracthyrButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "StoneLight" } },
    Slider = { Fill = { Color = "Gold" }, Thumb = { Color = "GoldLight" }, ThumbHover = { Color = "White" } },
    Dropdown = { Edge = { Color = "StoneLight" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = scales(),
      Edge = { Color = "Gold", Alpha = 0.45 },
      HoverFill = { Color = "Amethyst", Alpha = 0.12 },
      Check = { Color = "Gold" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Gold" }, Line = { Color = "Gold", Alpha = 0.35 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "Amethyst", Alpha = 0.12 },
    },
    Dialog = {
      Card = scales(),
      Edge = { Color = "Gold", Alpha = 0.45 },
    },
  },

  Vendor = {
    Highlight = { 0.66, 0.46, 1, 0.1 },
    CardFill = { 0.96, 0.92, 0.86, 0.035 },
    CardHover = { 0.96, 0.92, 0.86, 0.07 },
  },

  -- Item buttons set into the scales: the icon cropped, a gold edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.02, 0.015, 0.03, 0.92 }, BorderColor = { 0.62, 0.48, 0.24, 0.85 }, EdgeSize = 1 },
    Highlight = { Color = { 0.66, 0.46, 1, 0.18 } },
    Pushed = { Color = { 0.66, 0.46, 1, 0.28 } },
  },
})
