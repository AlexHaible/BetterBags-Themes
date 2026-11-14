local _, ns = ...

-- Races - Worgen, for BetterBags Next: Gilneas City by gaslight under a full moon. Asked: "we need to make another
-- really, really fancy theme for worgen. do some research on worgen/gilnean architecture (gilneas city, victorian gothic,
-- wrought iron, gaslamps), and make it really glam like the others, with cool open and close animations (maybe open is
-- fog rolling in and parting under a full moon, and close is giant claw marks raking across the window and tearing it to
-- shreds?) be super creative here. go nuts."
--   At rest: faded Victorian damask on a near-black charcoal green, dark so text reads; down the inner side a wrought-iron
--     rail of scrolls with a fleur-de-lis bracket; along the top gothic tracery, lancet arches with trefoils; a wrought-iron
--     fence along the bottom with ground mist drifting through it; by the title the Gilnean crest (the old banner's red
--     rune, a circle bisected with three lances, on grey, scored by claws), a cold moonlight breathing round it. In the
--     feather a gas lamp burning, its light flickering, a full moon above it, and rain falling past. A small bag has the
--     rail down both sides and a wrought-iron bracket at each corner. Gaslight embers for sparkles; tabs of iron plate,
--     the chosen one Gilnean wine-red; buttons of bottle green, iron and red.
--   Opening and closing (this addon's ns.Howl, Howl.lua): a full moon rises, fog rolls in from both sides, a pair of eyes
--     glints in it, then it parts from the middle out as a shaft of moonlight falls through it and the bag shows. Closing,
--     the eyes open over the bag, two great rakes of claws tear across it, and it falls apart in shreds along the marks.
--   Display text in IM Fell English (fonts/worgen, Igino Marini, SIL Open Font License; Latin alphabets only, so other
--     locales draw the client's font); text a pale parchment, its accents gaslight amber, every line with a dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_worgen.py's; ornaments are drawn for a bag whose inner side is on the left (the
-- backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "Worgen\\"
local FONTS = ns.FONTS .. "worgen\\"
-- The locales whose alphabets IM Fell English covers (Latin: basic, Latin-1, and the Latin Extended-A letters French
-- uses).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in IM Fell English: its size, colour and shadow.
local function fell(size, color, shadow)
  return { File = FONTS .. "IMFellEnglish-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (bottle green, iron or Gilnean red, rimmed in iron), in three pieces whatever its width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- The damask, tiled at its own size, for every surface.
local function damask()
  return { Texture = "WorgenBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

ns.RegisterNextTheme({
  Name = "RacesWorgen",
  DisplayName = "Races - Worgen",
  Description = "Gilneas City by gaslight: it comes out of the fog under a full moon, and a worgen's claws tear it "
    .. "to shreds.",

  Palette = {
    Body = { 0.075, 0.085, 0.08, 1 },
    Stone = { 0.075, 0.085, 0.08, 1 },
    StoneLight = { 0.13, 0.145, 0.14, 1 },
    StoneShade = { 0.04, 0.045, 0.045, 1 },
    -- A cold moonlight over the top of the body, blended.
    Wash = { 0.35, 0.42, 0.55, 0.16 },
    Feather = { 0.04, 0.05, 0.055, 0.9 },
    -- Gaslight where Default is gold; moonlight where it is lavender; iron; the Gilnean red.
    Gold = { 0.95, 0.74, 0.4, 1 },
    GoldLight = { 1, 0.86, 0.6, 1 },
    Gaslight = { 1, 0.78, 0.42, 1 },
    Lavender = { 0.68, 0.76, 0.88, 1 },
    Moonlight = { 0.72, 0.8, 0.95, 1 },
    Iron = { 0.42, 0.44, 0.46, 1 },
    IronDark = { 0.24, 0.25, 0.27, 1 },
    Brass = { 0.42, 0.44, 0.46, 1 },
    Gilnean = { 0.72, 0.17, 0.15, 1 },
    Text = { 0.91, 0.88, 0.81, 1 },
    TextSoft = { 0.8, 0.78, 0.72, 1 },
    Muted = { 0.6, 0.6, 0.57, 1 },
    Alarm = { 1, 0.45, 0.4, 1 },
    SearchHint = { 0.62, 0.66, 0.7, 1 },
    Shadow = { 0, 0.01, 0.01, 0.9 },
    Tab = { 0.08, 0.09, 0.09, 0.95 },
    TabSelected = { 0.3, 0.08, 0.08, 0.97 },
    Card = { 0.08, 0.09, 0.085, 0.98 },
    Scrim = { 0.02, 0.025, 0.03, 0.5 },
    SearchFill = { 0.045, 0.05, 0.05, 0.95 },
    SearchFillFocus = { 0.08, 0.09, 0.09, 0.97 },
    ButtonIcon = { 0.91, 0.88, 0.81, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 1, 0.86, 0.6, 1 },
    Warbank = { 0.2, 0.5, 0.65, 1 },
    WarbankWash = { 0.1, 0.3, 0.45, 0.18 },
    Guild = { 0.22, 0.5, 0.3, 1 },
    GuildWash = { 0.1, 0.32, 0.18, 0.18 },
    ControlFill = { 0.045, 0.05, 0.05, 1 },
    ControlHover = { 0.08, 0.09, 0.09, 1 },
    ControlPressed = { 0.03, 0.035, 0.035, 1 },
    Track = { 0.22, 0.23, 0.24, 1 },
    Danger = { 0.72, 0.17, 0.15, 1 },
    Crimson = { 0.72, 0.17, 0.15, 1 },
    Emerald = { 0.2, 0.5, 0.32, 1 },
    Sidebar = { 0.91, 0.88, 0.81, 0.04 },
    Gain = { 0.55, 0.85, 0.55, 1 },
    Capped = { 1, 0.45, 0.4, 1 },
    Unaffordable = { 1, 0.45, 0.4, 1 },
    -- The night: fog, rain, a worgen's eyes, the light off its claws.
    Fog = { 0.66, 0.7, 0.74, 1 },
    FogBlue = { 0.52, 0.6, 0.7, 1 },
    FogDark = { 0.34, 0.38, 0.42, 1 },
    Rain = { 0.62, 0.7, 0.82, 1 },
    EyeGlow = { 1, 0.78, 0.25, 1 },
    ClawLight = { 0.92, 0.94, 1, 1 },
  },

  Textures = {
    WorgenBody = ART .. "body.png",
    WorgenRail = ART .. "rail.png",
    WorgenArch = ART .. "arch.png",
    WorgenFence = ART .. "fence.png",
    WorgenMist = ART .. "mist.png",
    WorgenCrest = ART .. "crest.png",
    WorgenLamp = ART .. "lamppost.png",
    WorgenGlow = ART .. "glow.png",
    WorgenCornerTL = ART .. "corner_tl.png",
    WorgenCornerTR = ART .. "corner_tr.png",
    WorgenCornerBL = ART .. "corner_bl.png",
    WorgenCornerBR = ART .. "corner_br.png",
    WorgenTab = ART .. "tab.png",
    WorgenTabSelected = ART .. "tab_selected.png",
    WorgenButton = ART .. "button.png",
    WorgenButtonPlain = ART .. "button_plain.png",
    WorgenButtonDanger = ART .. "button_danger.png",
    WorgenMote = ART .. "mote.png",
    WorgenRain = ART .. "rain.png",
    -- The howl's art (opening and closing).
    WorgenMoon = ART .. "moon.png",
    WorgenBeam = ART .. "beam.png",
    WorgenPuff = ART .. "puff.png",
    WorgenEye = ART .. "eye.png",
    WorgenClaw = ART .. "claw.png",
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = fell(25, "Text"),
    Section = fell(16, "Text"),
    SectionRecent = fell(16, "Gold"),
    SectionFree = fell(15, "Muted"),
    Count = { Color = "Muted" },
    Tab = fell(13, "Text"),
    TabSelected = fell(13, "GoldLight"),
    Footer = { Color = "TextSoft" },
    Empty = fell(21, "Muted"),
    DragHint = { Color = "Text", Shadow = DARK_SHADOW },
    ConfirmTitle = fell(21, "Gold"),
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
    DialogTitle = fell(21, "Gold"),
    DialogText = { Color = "TextSoft" },
    TopTab = fell(14, "Muted", false),
    TopTabHover = fell(14, "TextSoft", false),
    TopTabSelected = fell(14, "Gold", false),
    SettingsBrand = fell(25, "Text"),
    SettingsNavGroup = fell(12, "Gold", false),
    SettingsNav = { Color = "TextSoft" },
    SettingsNavHover = { Color = "Text" },
    SettingsNavSelected = { Color = "Text" },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = fell(29, "Text"),
    SettingsDescription = { Color = "TextSoft" },
    SettingsSection = fell(13, "Gold", false),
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
    -- The title starts past the crest (a full bag) and the corner bracket (a small one).
    TitleInset = 16,
  },

  Motion = {
    -- The howl overlays the panel, so the plain slide under it is quick; sections settle into place softly.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.4, Stagger = 0.04 },
    Ease = { Cascade = "outCubic" },
    Rise = 8,
  },

  Panel = {
    Fill = damask(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "BLEND" },
    Edge = false,
    DropGlow = { Color = "Gaslight", Alpha = 0.16, BlendMode = "ADD" },
    Ornaments = {
      -- Ground mist drifting along the bottom of every bag, behind the fence.
      { Texture = "WorgenMist", Point = "BOTTOM", Height = 90, Tile = 360, Color = "Fog", Alpha = 0.3,
        BlendMode = "BLEND", Layer = "BACKGROUND", SubLevel = 6, Motion = { Scroll = { X = 7 } } },
      -- A full bag: the iron rail down its inner side over its edge, the tracery inside its top, the fence along its
      -- bottom; by the title the Gilnean crest, a cold moonlight breathing round it.
      { Texture = "WorgenRail", Point = "INNER", Width = 24, Tile = 192, X = -12, SubLevel = 2, Sizes = "Full" },
      { Texture = "WorgenArch", Point = "TOP", Height = 24, Tile = 96, SubLevel = 1, Sizes = "Full" },
      { Texture = "WorgenFence", Point = "BOTTOM", Height = 24, Tile = 96, SubLevel = 2, Sizes = "Full" },
      { Texture = "WorgenGlow", Point = "TOPINNER", Width = 150, Height = 150, X = -75, Y = -43,
        Color = "Moonlight", BlendMode = "ADD", SubLevel = 3, Sizes = "Full",
        Motion = { Pulse = { 0.12, 0.34 }, Period = 5 } },
      { Texture = "WorgenCrest", Point = "TOPINNER", Width = 56, Height = 56, X = -28, Y = 4, SubLevel = 5,
        Sizes = "Full" },
      -- In the feather: a full moon above, and a gas lamp burning at the bottom, its light flickering.
      { Texture = "WorgenMoon", Point = "TOPINNER", Width = 76, Height = 76, X = -86, Y = 22, Layer = "BACKGROUND",
        SubLevel = 7, Sizes = "Full", Motion = { Pulse = { 0.8, 1 }, Period = 7 } },
      { Texture = "WorgenGlow", Point = "BOTTOMINNER", Width = 130, Height = 130, X = -113, Y = -102,
        Color = "Gaslight", Alpha = 0.45, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 7, Sizes = "Full",
        Motion = { Flicker = { Low = 0.65, Speed = 4 } } },
      { Texture = "WorgenLamp", Point = "BOTTOMINNER", Width = 48, Height = 192, X = -72, Layer = "ARTWORK",
        SubLevel = 1, Sizes = "Full" },
      -- A small bag: the rail down both sides, the tracery along its top, the fence along its bottom, a wrought-iron
      -- bracket at each corner (each drawn for its own corner, lit from the top left).
      { Texture = "WorgenRail", Point = "INNER", Width = 24, Tile = 192, X = -12, Start = 20, End = 20, SubLevel = 2,
        Sizes = "Small" },
      { Texture = "WorgenRail", Point = "OUTER", Width = 24, Tile = 192, X = -12, Start = 20, End = 20, SubLevel = 2,
        Sizes = "Small" },
      { Texture = "WorgenArch", Point = "TOP", Height = 24, Tile = 96, Y = -6, Start = 20, End = 20, SubLevel = 1,
        Sizes = "Small" },
      { Texture = "WorgenFence", Point = "BOTTOM", Height = 22, Tile = 88, Y = 4, Start = 20, End = 20, SubLevel = 2,
        Sizes = "Small" },
      { Texture = "WorgenCornerTL", Point = "TOPINNER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "WorgenCornerTR", Point = "TOPOUTER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "WorgenCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "WorgenCornerBR", Point = "BOTTOMOUTER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
    },
    -- Rain falling past the gas lamp down the feather, and faintly behind the items.
    Snow = {
      Flakes = {
        { Where = "Feather", Texture = "WorgenRain", Count = 16, Size = { 20, 30 }, Fall = { 300, 380 }, Drift = 12,
          Spin = 0, Alpha = { 0.22, 0.42 }, Colors = { "Rain" }, BlendMode = "ADD" },
        { Where = "Body", Texture = "WorgenRain", Count = 10, Size = { 18, 26 }, Fall = { 260, 320 }, Drift = 8,
          Spin = 0, Alpha = { 0.06, 0.12 }, Colors = { "Rain" }, BlendMode = "ADD" },
      },
    },
    -- Out of the fog under a full moon as it opens, torn to shreds by a worgen's claws as it closes (this addon's Howl,
    -- themes/next/Howl.lua). Opening: the moon rises over the bag's upper part as fog rolls in from both sides by
    -- 0.34; a pair of eyes glints in it; from 0.42 the fog parts from the middle out, the last of it gone by 0.92, as a
    -- shaft of moonlight falls through; the bag shows from 0.45 to 0.85 (a bank waits a second for its panel to have
    -- shown) as the moon sets, gone by 0.82. Closing: the eyes open over the bag; two rakes of four claws tear across
    -- it at 0.07 and 0.18; it turns to shreds of its own damask as it fades, hidden at 0.36; the shreds tear apart along
    -- the first rake's marks, fall and turn, the last gone by 1.45.
    Howl = {
      Open = {
        Reveal = { 0.45, 0.85 },
        Fog = { Texture = "WorgenPuff", Colors = { "Fog", "FogBlue", "FogDark" }, Alpha = 0.92, BlendMode = "BLEND",
          Count = 30, Size = { 260, 420 }, Roll = { 0, 0.34 }, Part = { 0.42, 0.92 }, Reach = 140, Spread = 260,
          Stagger = 0.18, Spin = 24, Grow = 0.45 },
        Moon = { Texture = "WorgenMoon", Color = "White", Size = 220, Down = 150, Lift = 40,
          Light = { 0, 0.2, 0.5, 0.82 } },
        Beam = { Texture = "WorgenBeam", Color = "Moonlight", Alpha = 0.55, Width = 200,
          Light = { 0.3, 0.45, 0.6, 0.88 } },
        Eyes = { Texture = "WorgenEye", Color = "EyeGlow", Size = 34, Gap = 58, Down = 360,
          Light = { 0.14, 0.22, 0.34, 0.46 } },
      },
      Close = {
        Hide = 0.36,
        Vanish = { 0.24, 0.35 },
        Eyes = { Texture = "WorgenEye", Color = "EyeGlow", Size = 38, Gap = 64, Down = 170,
          Light = { 0, 0.06, 0.2, 0.34 } },
        Claws = { Texture = "WorgenClaw", Color = "ClawLight", BlendMode = "BLEND", Count = 4, Gap = 40, Width = 44,
          Reach = 30, Stagger = 0.018, Linger = { 0.4, 0.62 } },
        Rakes = {
          { At = 0.07, Time = 0.09, Angle = -62, Shift = 0 },
          { At = 0.18, Time = 0.09, Angle = -118, Shift = -30 },
        },
        Shreds = { Texture = "WorgenBody", Color = "White", BlendMode = "BLEND", Length = 150, Jitter = 0.3, Tile = 256,
          In = { 0.2, 0.32 }, Fall = { 0.36, 1.45 }, Push = 90, Gravity = 1100, Spin = 110, Stagger = 0.3 },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "Gaslight", Alpha = 0.2, X = 24, Y = 14, BlendMode = "ADD" },
    -- A fine iron line out of the window, and an ember of gaslight gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Iron", BlendMode = "BLEND",
      Glow = { { 0, 0.9 }, { 2, 0.25 }, { -2, 0.25 } } },
    Spark = { Texture = "WorgenMote", Size = 22, Growth = 12, Color = "Gaslight", BlendMode = "ADD" },
    Cloud = false,
    Buttons = { Color = "Text", HoverColor = "GoldLight", ArtColor = "Art", ArtHoverColor = "White" },
  },

  Search = {
    Edge = { Color = "Iron", Size = 1, Idle = 0.4, Hover = 0.65, Focus = 0.9 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "GoldLight" },
  },

  Sections = {
    Line = { Color = "Iron", From = 0.6, To = 0, Size = 1 },
    Highlight = { Color = "Moonlight", From = 0.07, To = 0 },
  },

  Tabs = {
    Fill = { Texture = "WorgenTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "WorgenTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Gaslight", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Iron", Inner = 0.1, Outer = 0.55, Size = 1 },
  },

  -- Embers of gaslight and motes of moonlight.
  Sparkles = {
    Texture = "WorgenMote",
    BlendMode = "ADD",
    Colors = { "Gaslight", "Gaslight", "Moonlight" },
    TwinkleSpeed = 4,
    TwinkleDepth = 0.4,
    Shrink = 0.3,
  },

  Chain = { Color = "Iron", BeadColor = "Gaslight", KnotColor = "Gilnean" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.4 } },

  Dock = {
    Card = damask(),
    Glow = { Color = "Moonlight" },
  },

  Currency = {
    Bar = { Track = { Color = "Text", Alpha = 0.15 }, Fill = { Color = "Lavender", Alpha = 0.85 },
      Capped = { Color = "Crimson" } },
    Hover = { Color = "Text", Alpha = 0.06 },
    Drop = { Color = "Gold", Alpha = 0.4 },
    Slot = { Color = "Text" },
    Tracker = {
      Fill = damask(),
      Edge = { Color = "Iron", Alpha = 0.55 },
    },
  },

  Settings = {
    Fill = damask(),
    Wash = false,
    Edge = { Color = "Iron", Alpha = 0.55 },
    Sidebar = { Fill = { Color = "Text", Alpha = 0.04 }, Line = { Color = "Iron", Alpha = 0.5 } },
    Brand = { IconColor = "Gold", Line = { Color = "Iron", Alpha = 0.6 } },
    Search = { IconColor = "Text" },
    Back = { IconColor = "Text" },
    Nav = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "Gilnean", Alpha = 0.18 },
      HoverFill = { Color = "Text", Alpha = 0.05 },
    },
    Header = { Close = { Color = "Text", HoverColor = "GoldLight" } },
    Content = {
      Card = { Color = "Text", Alpha = 0.035 },
      Divider = { Color = "Text", Alpha = 0.13 },
      Hover = { Color = "Text", Alpha = 0.05 },
    },
    Footer = { Line = { Color = "Iron", Alpha = 0.5 } },
    Cards = {
      Fill = { Color = "Text", Alpha = 0.035 }, HoverFill = { Color = "Text", Alpha = 0.08 },
      Edge = { Color = "Text", Alpha = 0.26 }, SelectedEdge = { Color = "Gold", Alpha = 0.9 },
    },
    Categories = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "Gilnean", Alpha = 0.18 },
      HoverFill = { Color = "Text", Alpha = 0.05 },
    },
    BagCategories = {
      Fill = { Color = "Text", Alpha = 0.035 },
      HoverFill = { Color = "Text", Alpha = 0.05 },
    },
  },

  Controls = {
    ScrollBar = {
      Track = { Color = "Text", Alpha = 0.07 }, Thumb = { Color = "Iron", Alpha = 0.7 },
      ThumbHover = { Color = "Gold", Alpha = 0.75 }, ThumbDrag = { Color = "GoldLight", Alpha = 0.9 },
    },
    Toggle = {
      On = { Color = "Gilnean", Alpha = 0.9 }, Edge = { Color = "Iron", Alpha = 0.5 },
      Knob = { Color = "Text" }, KnobOn = { Color = "GoldLight" }, Hover = { Color = "Text", Alpha = 0.06 },
    },
    Button = {
      Plain = {
        Fill = plate("WorgenButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plate("WorgenButtonPlain", "White"),
        PressedFill = plate("WorgenButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("WorgenButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plate("WorgenButton", "White"),
        PressedFill = plate("WorgenButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("WorgenButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plate("WorgenButtonDanger", "White"),
        PressedFill = plate("WorgenButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "IronDark" } },
    Slider = { Fill = { Color = "Gilnean" }, Thumb = { Color = "Gold" }, ThumbHover = { Color = "GoldLight" } },
    Dropdown = { Edge = { Color = "IronDark" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = damask(),
      Edge = { Color = "Iron", Alpha = 0.55 },
      HoverFill = { Color = "Gilnean", Alpha = 0.18 },
      Check = { Color = "Gold" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Gold" }, Line = { Color = "Iron", Alpha = 0.45 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "Moonlight", Alpha = 0.12 },
    },
    Dialog = {
      Card = damask(),
      Edge = { Color = "Iron", Alpha = 0.55 },
    },
  },

  Vendor = {
    Highlight = { 0.72, 0.8, 0.95, 0.09 },
    CardFill = { 0.91, 0.88, 0.81, 0.035 },
    CardHover = { 0.91, 0.88, 0.81, 0.07 },
  },

  -- Item buttons in dark niches in the damask: the icon cropped, an iron edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.025, 0.03, 0.03, 0.92 }, BorderColor = { 0.36, 0.38, 0.4, 0.85 }, EdgeSize = 1 },
    Highlight = { Color = { 1, 0.86, 0.6, 0.18 } },
    Pushed = { Color = { 1, 0.86, 0.6, 0.28 } },
  },
})
