local _, ns = ...

-- Races - Night Elf, for BetterBags Next: Darnassus at dusk. First the roots alone; then asked: "make another really,
-- really fancy theme for night elves. do some research on night elf architecture (darnassus, teldrassil, moonwells,
-- kaldorei ruins), and make it really glam like the others, with cool open and close animations (maybe open is the
-- window blooming like a moonlit flower with wisps drifting out, and close is it dissolving into fireflies and owl
-- feathers that drift away under a crescent moon?) be super creative here. go nuts." Built on this theme, so a player
-- who picked it keeps it, and its roots stay.
--   At rest: a deep twilight backdrop, faint moonlight mottling and a scatter of faint stars (the constellation markings
--     of Kaldorei stone), dark so text reads on it. Great gnarled roots are the bag's inner border, top to bottom on a
--     full bag: one hugging the edge and dipping into the bag, one wandering out over the feather and back, a tendril
--     looping far out; painted in dusky violet with lavender moonlight on their rims, carved spirals, moss, two-toned
--     leaves, magenta blossoms and Teldrassil's glowing mushrooms; back roots reach out from beneath the bag; a leafy
--     bough and fronds sway on them; wisps drift among them. Along its top a moonsilver colonnade, slender arches hung
--     from a rail as round a Darnassian pavilion, a moonstone at each keystone; a moonsilver rail with a vine along its
--     bottom; by the title Elune's crescent cradling a moonstone, moonlight breathing round it. A small bag has the
--     roots at two thirds of the size gripping its corners, the colonnade and rail. Tabs and buttons in violet enamel
--     edged in moonsilver; items in dark niches.
--   Opening and closing (this addon's ns.Bloom, Bloom.lua): moonlight swells at the bag's heart, two rings of moonflower
--     petals unfold out of it past the bag's corners, turning into place, wisps drifting out curling, and the bag shows
--     under the open flower as its petals fade. Closing, moonlight shimmers over the bag as it fades away into
--     fireflies rising and blinking and owl feathers falling and rocking, under a crescent moon that rises and sets.
--   Display text in Philosopher (fonts/nightelf, SIL Open Font License; Latin and Cyrillic, so other locales draw the
--     client's font); text in moonlit white, its accents teal-jade, every line of it with a dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The roots are tools/next_ornaments.py's; the rest tools/next_nightelf.py's. Ornaments are drawn for
-- a bag whose inner side is on the left (the backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "NightElf\\"
local FONTS = ns.FONTS .. "nightelf\\"
-- The locales whose alphabets Philosopher covers (Latin-1 and Cyrillic).
local COVERED = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR", "ruRU" }

-- Light text on the twilight carries a dark shadow.
local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in Philosopher: its size, colour and shadow, bold or not.
local function moonlit(size, color, shadow, bold)
  return { File = FONTS .. (bold and "Philosopher-Bold.ttf" or "Philosopher-Regular.ttf"), Locales = COVERED,
    Size = size, Color = color, Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (violet enamel, twilight stone or rose, edged in moonsilver), in three pieces whatever its
-- width; tinted a little darker at rest so it brightens under the pointer. Every art spec sets its Alpha.
local function plaque(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- The twilight, tiled at its own size, for every surface.
local function twilight()
  return { Texture = "NightElfBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

ns.RegisterNextTheme({
  Name = "RacesNightElf",
  DisplayName = "Races - Night Elf",
  Description = "Darnassus at dusk: great violet roots, moonsilver arches and Elune's crescent. It blooms open like a "
    .. "moonlit flower and dissolves into fireflies and owl feathers under a crescent moon.",

  Textures = {
    NightElfRoots = ART .. "roots.png",
    NightElfUnder = ART .. "under.png",
    NightElfBough = ART .. "bough.png",
    NightElfFrond = ART .. "frond.png",
    NightElfCornerTop = ART .. "corner_top.png",
    NightElfCornerBottom = ART .. "corner_bottom.png",
    NightElfBody = ART .. "body.png",
    NightElfArch = ART .. "arch.png",
    NightElfTrim = ART .. "trim.png",
    NightElfCrest = ART .. "crest.png",
    NightElfGlow = ART .. "glow.png",
    NightElfTab = ART .. "tab.png",
    NightElfTabSelected = ART .. "tab_selected.png",
    NightElfButton = ART .. "button.png",
    NightElfButtonPlain = ART .. "button_plain.png",
    NightElfButtonDanger = ART .. "button_danger.png",
    NightElfMote = ART .. "mote.png",
    -- The bloom's art (opening and closing).
    NightElfPetal = ART .. "petal.png",
    NightElfWisp = ART .. "wisp.png",
    NightElfFirefly = ART .. "firefly.png",
    NightElfFeather = ART .. "feather.png",
    NightElfMoon = ART .. "moon.png",
  },

  Palette = {
    -- The twilight (body.png's average), and lighter and darker.
    Body = { 0.085, 0.07, 0.14, 1 },
    Stone = { 0.085, 0.07, 0.14, 1 },
    StoneLight = { 0.14, 0.11, 0.21, 1 },
    StoneShade = { 0.05, 0.04, 0.09, 1 },
    -- Violet light washing the top of the bag.
    Wash = { 0.60, 0.45, 1.0, 0.12 },
    -- The feathered edge: the night past the roots.
    Feather = { 0.04, 0.03, 0.09, 0.9 },
    -- The accent: the leaves' teal-jade.
    Gold = { 0.55, 0.90, 0.78, 1 },
    GoldLight = { 0.75, 1, 0.9, 1 },
    -- Edges and lines: lavender moonlight; moonsilver.
    Lavender = { 0.80, 0.72, 1.0, 1 },
    Moonsilver = { 0.82, 0.84, 0.95, 1 },
    MoonsilverDark = { 0.45, 0.46, 0.62, 1 },
    Moonlight = { 0.82, 0.86, 1, 1 },
    Text = { 0.95, 0.93, 1.0, 1 },
    TextSoft = { 0.84, 0.81, 0.93, 1 },
    Muted = { 0.66, 0.60, 0.80, 1 },
    Brass = { 0.45, 0.46, 0.62, 1 },
    Alarm = { 1, 0.5, 0.6, 1 },
    SearchHint = { 0.66, 0.62, 0.84, 1 },
    Shadow = { 0.01, 0.0, 0.04, 0.88 },
    Tab = { 0.08, 0.05, 0.13, 0.92 },
    TabSelected = { 0.18, 0.12, 0.28, 0.96 },
    Card = { 0.10, 0.08, 0.16, 0.98 },
    Scrim = { 0.03, 0.02, 0.07, 0.5 },
    SearchFill = { 0.07, 0.05, 0.12, 0.95 },
    SearchFillFocus = { 0.11, 0.08, 0.18, 0.97 },
    ButtonIcon = { 0.86, 0.82, 1.0, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 0.85, 0.95, 1.0, 1 },
    -- Wisps: soft cyan-blue lights; fireflies a warm green-gold.
    Wisp = { 0.45, 0.78, 1.0, 1 },
    WispLight = { 0.80, 0.92, 1.0, 1 },
    Firefly = { 0.82, 1.0, 0.55, 1 },
    Warbank = { 0.2, 0.55, 0.7, 1 },
    WarbankWash = { 0.1, 0.35, 0.5, 0.2 },
    Guild = { 0.2, 0.55, 0.32, 1 },
    GuildWash = { 0.1, 0.35, 0.2, 0.2 },
    -- The settings window's controls, in violet.
    ControlFill = { 0.06, 0.045, 0.1, 1 },
    ControlHover = { 0.1, 0.075, 0.16, 1 },
    ControlPressed = { 0.04, 0.03, 0.07, 1 },
    Track = { 0.24, 0.18, 0.34, 1 },
    Danger = { 1.0, 0.45, 0.55, 1 },
    Crimson = { 0.62, 0.16, 0.3, 1 },
    Emerald = { 0.2, 0.55, 0.35, 1 },
    Sidebar = { 0.95, 0.93, 1.0, 0.04 },
    Gain = { 0.55, 0.9, 0.6, 1 },
    Capped = { 1, 0.5, 0.6, 1 },
    Unaffordable = { 1, 0.5, 0.6, 1 },
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = moonlit(24, "Text", nil, true),
    Section = moonlit(15, "Text", nil, true),
    SectionRecent = moonlit(15, "Gold", nil, true),
    SectionFree = moonlit(14, "Muted"),
    Count = { Color = "Muted" },
    Tab = moonlit(12, "Text"),
    TabSelected = moonlit(12, "GoldLight", nil, true),
    Footer = { Color = "TextSoft" },
    Empty = moonlit(20, "Muted"),
    DragHint = { Color = "Text", Shadow = DARK_SHADOW },
    ConfirmTitle = moonlit(20, "Gold", nil, true),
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
    Link = { Color = "Gold" },
    LinkHover = { Color = "GoldLight" },
    MenuItem = { Color = "Text" },
    MenuItemSelected = { Color = "Gold" },
    DialogTitle = moonlit(20, "Gold", nil, true),
    DialogText = { Color = "TextSoft" },
    TopTab = moonlit(13, "Muted", false),
    TopTabHover = moonlit(13, "TextSoft", false),
    TopTabSelected = moonlit(13, "Gold", false, true),
    SettingsBrand = moonlit(24, "Text", nil, true),
    SettingsNavGroup = moonlit(11, "Gold", false),
    SettingsNav = { Color = "TextSoft" },
    SettingsNavHover = { Color = "Text" },
    SettingsNavSelected = { Color = "Text" },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = moonlit(28, "Text", nil, true),
    SettingsDescription = { Color = "TextSoft" },
    SettingsSection = moonlit(12, "Gold", false),
    SettingsSectionNote = { Color = "Muted" },
    SettingsLabel = { Color = "Text" },
    SettingsText = { Color = "TextSoft" },
    SettingsLink = { Color = "Gold" },
    CurrencyCapped = { Color = "Capped" },
    CurrencyNone = { Color = "Muted" },
    CurrencyName = { Color = "Text" },
    CurrencyGain = { Color = "Gain" },
    CurrencyLoss = { Color = "Muted" },
    CurrencyMore = { Color = "TextSoft" },
  },

  Layout = {
    -- The title starts past the crescent by it.
    TitleInset = 16,
  },

  Motion = {
    -- The bloom overlays the panel, so the plain slide under it is quick; sections drift into place softly.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.42, Stagger = 0.045 },
    Ease = { Cascade = "outCubic" },
    Rise = 8,
  },

  Panel = {
    Fill = twilight(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "ADD" },
    -- The roots and the moonsilver are its border: no line round a small bag.
    Edge = false,
    DropGlow = { Color = "Moonlight", Alpha = 0.16, BlendMode = "ADD" },
    Ornaments = {
      -- The back roots, under the bag's body and its feathered edge (the background layer, below them), so they reach
      -- out from beneath the bag, darkening as they near it: from the top of the screen to the bottom on a full bag.
      { Texture = "NightElfUnder", Point = "INNER", Width = 128, Tile = 512, X = -96, Layer = "BACKGROUND",
        SubLevel = -2, Sizes = "Full" },
      -- The bough grows from behind the front roots (a lower sublevel), its base at the middle of its art's right side,
      -- swaying slowly there.
      { Texture = "NightElfBough", Point = "TOPINNER", Anchor = "TOPOUTER", X = -14, Y = 220, Width = 128, Height = 128,
        Sizes = "Full", Motion = { Sway = 1.5, Period = 7, Delay = 0.8, Origin = "OUTER" } },
      -- The front roots, the bag's inner border from the top of the screen to the bottom: 128 wide, 96 of them out from
      -- the body and 32 in, where they sink into its backdrop; 4 pixels of art to a unit.
      { Texture = "NightElfRoots", Point = "INNER", Width = 128, Tile = 512, X = -96, Sizes = "Full", SubLevel = 1 },
      -- Fronds hung on the roots by their twig's base (near the art's bottom right), swaying, each its own way.
      { Texture = "NightElfFrond", Point = "TOPINNER", Anchor = "BOTTOMOUTER", X = -30, Y = 120, Width = 56,
        Height = 56, SubLevel = 2, Sizes = "Full", Motion = { Sway = 5, Period = 4.6, Origin = "BOTTOMOUTER" } },
      { Texture = "NightElfFrond", Point = "BOTTOMINNER", Anchor = "BOTTOMOUTER", X = -40, Y = -140, Width = 50,
        Height = 50, SubLevel = 2, Sizes = "Full", Motion = { Sway = 6, Period = 5.6, Delay = 2.1, Origin = "BOTTOMOUTER" } },
      -- The moonsilver colonnade along the top, from past the roots that sink into the body (32 in) to the far side;
      -- the rail with its vine along the bottom; Elune's crescent at the top of the roots by the title, moonlight
      -- breathing round it (a pulse alone sets its strength).
      { Texture = "NightElfArch", Point = "TOP", Height = 16, Tile = 64, Start = 28, SubLevel = 1, Sizes = "Full" },
      { Texture = "NightElfTrim", Point = "BOTTOM", Height = 8, Tile = 64, Start = 28, SubLevel = 1, Sizes = "Full" },
      { Texture = "NightElfGlow", Point = "TOPINNER", Width = 150, Height = 150, X = -75, Y = -42,
        Color = "Moonlight", BlendMode = "ADD", SubLevel = 3, Sizes = "Full",
        Motion = { Pulse = { 0.15, 0.45 }, Period = 4.5 } },
      { Texture = "NightElfCrest", Point = "TOPINNER", Width = 56, Height = 56, X = -28, Y = 4, SubLevel = 5,
        Sizes = "Full" },
      -- A small bag: the same roots at two thirds of the size. Asked: the corner roots reach the bag's top and bottom
      -- edges, past them rather than short of them: each corner piece is moved out (6 up, 9 down) so its border root
      -- lies along the bag's edge and hangs past it. Both strips start and end 2 in, inside those border roots, which
      -- hide where they are cut. A frond. The colonnade and rail from past the corner roots (21 in) to the far corner.
      { Texture = "NightElfUnder", Point = "INNER", Width = 84, Tile = 336, X = -63, Start = 2, End = 2,
        Layer = "BACKGROUND", SubLevel = -2, Sizes = "Small" },
      { Texture = "NightElfRoots", Point = "INNER", Width = 84, Tile = 336, X = -63, Start = 2, End = 2,
        Sizes = "Small", SubLevel = 1 },
      { Texture = "NightElfArch", Point = "TOP", Height = 16, Tile = 64, Start = 21, SubLevel = 1, Sizes = "Small" },
      { Texture = "NightElfTrim", Point = "BOTTOM", Height = 8, Tile = 64, Start = 21, SubLevel = 1, Sizes = "Small" },
      { Texture = "NightElfCornerTop", Point = "TOPINNER", X = -63, Y = -6, Width = 84, Height = 42, SubLevel = 2,
        Sizes = "Small" },
      { Texture = "NightElfCornerBottom", Point = "BOTTOMINNER", X = -63, Y = 9, Width = 84, Height = 42, SubLevel = 2,
        Sizes = "Small" },
      { Texture = "NightElfFrond", Point = "TOPINNER", Anchor = "BOTTOMOUTER", X = -20, Y = 170, Width = 44,
        Height = 44, SubLevel = 3, Sizes = "Small", Motion = { Sway = 5, Period = 4.8, Origin = "BOTTOMOUTER" } },
    },
    -- Blooming like a moonlit flower as it opens, dissolving into fireflies and owl feathers under a crescent moon as it
    -- closes (this addon's Bloom, themes/next/Bloom.lua). Opening: moonlight swells at the bag's heart; seven petals
    -- unfold out of it to 0.72 of half the bag's diagonal from 0.04 (asked: "somewhere between 50% to 75% the current
    -- size" of the first, 1.15), turning 50 degrees into place, and seven more between them,
    -- shorter and shaded, 0.08 later; wisps drift out curling from 0.12; the bag shows under the open flower from 0.45
    -- to 0.85 (a bank waits a second for its panel to have shown) as the petals fade by 0.92, swelling a little.
    -- Closing: moonlight shimmers over the bag as it fades and hides at 0.4; fireflies rise blinking and owl feathers
    -- fall rocking out of where it was, and a crescent moon rises a little over it and sinks as it sets by 1.8.
    Bloom = {
      Open = {
        Reveal = { 0.45, 0.85 },
        Core = { Texture = "NightElfGlow", Color = "Moonlight", Alpha = 0.7, From = 30, To = 230, Time = { 0, 0.65 } },
        Petals = { Texture = "NightElfPetal", Color = "White", Alpha = 0.92, Count = 7, Rings = 2, Reach = 0.72,
          Aspect = 0.55, Unfold = { 0.04, 0.5 }, Stagger = 0.08, Turn = 50, Shade = 0.18, Away = { 0.5, 0.92 },
          Swell = 0.18 },
        Wisps = { Texture = "NightElfWisp", Colors = { "Wisp", "WispLight", "Lavender" }, Alpha = 0.95, Count = 16,
          Born = { 0.12, 0.6 }, Life = { 0.8, 1.3 }, Speed = { 150, 280 }, Size = { 26, 44 }, Curl = 110 },
      },
      Close = {
        Hide = 0.4,
        Vanish = { 0, 0.38 },
        Shimmer = { Texture = "NightElfGlow", Color = "Moonlight", Alpha = 0.45, Time = { 0, 0.4 } },
        Fireflies = { Texture = "NightElfFirefly", Colors = { "Firefly", "WispLight", "Wisp" }, Count = 40,
          Born = { 0, 0.38 }, Life = { 0.9, 1.5 }, Size = { 20, 34 }, Speed = { 25, 65 }, Wander = 16, Blink = 3.5 },
        Feathers = { Texture = "NightElfFeather", Count = 7, Born = { 0.05, 0.4 }, Life = { 1.1, 1.6 },
          Size = { 42, 62 }, Fall = { 45, 90 }, Sway = 22, Rate = 0.7, Tilt = 28, Drift = 14 },
        Moon = { Texture = "NightElfMoon", Color = "Moonlight", Size = 96, Across = 0.5, Down = 110, Rise = 18,
          Light = { 0, 0.35, 1.3, 1.8 },
          Halo = { Texture = "NightElfGlow", Color = "Moonlight", Alpha = 0.45, Size = 260 } },
      },
    },
  },

  -- The roots are its flourish: no ribbon, cloud or shimmer by the title; a moonlit glow behind it.
  Header = {
    TitleGlow = { Texture = "Glow", Color = "Lavender", Alpha = 0.25, X = 24, Y = 14, BlendMode = "ADD" },
    Ribbon = false,
    Spark = false,
    Cloud = false,
    Buttons = { Color = "Text", HoverColor = "GoldLight", ArtColor = "Art", ArtHoverColor = "White" },
  },

  -- A field of deep violet, edged in moonsilver.
  Search = {
    Edge = { Color = "Moonsilver", Size = 1, Idle = 0.35, Hover = 0.6, Focus = 0.9 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "GoldLight" },
  },

  Sections = {
    Line = { Color = "Lavender", From = 0.45, To = 0, Size = 1 },
    Highlight = { Color = "Moonlight", From = 0.07, To = 0 },
  },

  -- Plaques of violet enamel edged in moonsilver, the chosen one lit by moonlight.
  Tabs = {
    Fill = { Texture = "NightElfTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "NightElfTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Moonlight", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Lavender", Inner = 0.1, Outer = 0.45, Size = 1 },
  },

  -- Wisps: soft cyan-blue lights drifting slowly among the roots, steady, barely shrinking.
  Sparkles = {
    Texture = "NightElfMote",
    Colors = { "Wisp", "WispLight", "Lavender" },
    TwinkleDepth = 0.15,
    Shrink = 0.15,
    Ribbon = false,
    Cloud = false,
    Edge = { Rate = 1.6, Max = 14, Life = { 4, 7 }, Size = { 8, 16 }, Speed = { 2, 7 }, Rise = { -4, 8 },
      Wobble = 10, Spin = 0, Alpha = 0.85, Reach = 110 },
  },

  Chain = { Color = "Lavender", BeadColor = "WispLight", KnotColor = "Gold" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.35 } },

  Dock = {
    Card = twilight(),
    Glow = { Color = "Moonlight" },
  },

  Currency = {
    Bar = { Track = { Color = "Text", Alpha = 0.15 }, Fill = { Color = "Gold", Alpha = 0.85 },
      Capped = { Color = "Crimson" } },
    Hover = { Color = "Text", Alpha = 0.06 },
    Drop = { Color = "Gold", Alpha = 0.4 },
    Slot = { Color = "Text" },
    Tracker = {
      Fill = twilight(),
      Edge = { Color = "Moonsilver", Alpha = 0.45 },
    },
  },

  -- The settings window in the twilight, its lines in moonsilver and lavender, its marks in teal-jade.
  Settings = {
    Fill = twilight(),
    Edge = { Color = "Moonsilver", Alpha = 0.45 },
    Sidebar = { Fill = { Color = "Text", Alpha = 0.05 }, Line = { Color = "Lavender", Alpha = 0.35 } },
    Brand = { IconColor = "Gold", Line = { Color = "Lavender", Alpha = 0.5 } },
    Search = { IconColor = "Text" },
    Back = { IconColor = "Text" },
    Nav = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "Lavender", Alpha = 0.12 },
      HoverFill = { Color = "Text", Alpha = 0.05 },
    },
    Header = { Close = { Color = "Text", HoverColor = "GoldLight" } },
    Content = {
      Card = { Color = "Text", Alpha = 0.04 },
      Divider = { Color = "Text", Alpha = 0.14 },
      Hover = { Color = "Text", Alpha = 0.05 },
    },
    Footer = { Line = { Color = "Lavender", Alpha = 0.35 } },
    Cards = {
      Fill = { Color = "Text", Alpha = 0.04 }, HoverFill = { Color = "Text", Alpha = 0.09 },
      Edge = { Color = "Text", Alpha = 0.28 }, SelectedEdge = { Color = "Gold", Alpha = 0.9 },
    },
    Categories = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "Lavender", Alpha = 0.12 },
      HoverFill = { Color = "Text", Alpha = 0.05 },
    },
    BagCategories = {
      Fill = { Color = "Text", Alpha = 0.04 },
      HoverFill = { Color = "Text", Alpha = 0.05 },
    },
  },

  Controls = {
    ScrollBar = {
      Track = { Color = "Text", Alpha = 0.07 }, Thumb = { Color = "Lavender", Alpha = 0.45 },
      ThumbHover = { Color = "Gold", Alpha = 0.75 }, ThumbDrag = { Color = "GoldLight", Alpha = 0.9 },
    },
    -- Round switches: a teal track when on, a lavender knob.
    Toggle = { Style = "Round", Width = 34, Height = 18, TrackHeight = 10, KnobSize = 16, HoverSpread = 5,
      On = { Color = "Gold", Alpha = 0.85 }, Knob = { Color = "Lavender" }, KnobOn = { Color = "White" } },
    Button = {
      Plain = {
        Fill = plaque("NightElfButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plaque("NightElfButtonPlain", "White"),
        PressedFill = plaque("NightElfButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plaque("NightElfButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plaque("NightElfButton", "White"),
        PressedFill = plaque("NightElfButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plaque("NightElfButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plaque("NightElfButtonDanger", "White"),
        PressedFill = plaque("NightElfButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "MoonsilverDark" } },
    Slider = { Fill = { Color = "Gold" }, Thumb = { Color = "Lavender" }, ThumbHover = { Color = "GoldLight" } },
    Dropdown = { Edge = { Color = "MoonsilverDark" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = twilight(),
      Edge = { Color = "Moonsilver", Alpha = 0.45 },
      HoverFill = { Color = "Lavender", Alpha = 0.12 },
      Check = { Color = "Gold" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Gold" }, Line = { Color = "Lavender", Alpha = 0.3 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "Lavender", Alpha = 0.12 },
    },
    Dialog = {
      Card = twilight(),
      Edge = { Color = "Moonsilver", Alpha = 0.45 },
    },
  },

  Vendor = {
    Highlight = { 0.82, 0.86, 1, 0.1 },
    CardFill = { 0.95, 0.93, 1, 0.04 },
    CardHover = { 0.95, 0.93, 1, 0.07 },
  },

  -- Item buttons in dark niches in the twilight: the icon cropped, a moonsilver edge, an item's quality on its icon's
  -- border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.03, 0.02, 0.06, 0.92 }, BorderColor = { 0.45, 0.46, 0.62, 0.85 }, EdgeSize = 1 },
    Highlight = { Color = { 0.82, 0.86, 1, 0.2 } },
    Pushed = { Color = { 0.82, 0.86, 1, 0.3 } },
  },
})
