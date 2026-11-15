local _, ns = ...

-- Races - Kul Tiran, for BetterBags Next: Boralus and the Proudmoore Admiralty, masters of the sea. Asked: "we need to
-- make another really, really fancy theme for kul tirans. do some research on kul tiran architecture (boralus,
-- proudmoore admiralty, naval timber, ropework, tidesage motifs), and make it really glam like the others, with cool open
-- and close animations (maybe open is sails unfurling and catching the wind, and close is a huge wave crashing over the
-- window and dragging it under?) be super creative here. go nuts."
--   At rest: dark weathered ship's timber for a body, planks running across with tar in their seams, dark so text reads,
--     a lantern's warmth at its top; down the inner side a twisted hemp rope; along the top a timber beam inlaid with a
--     brass running-wave scroll (the tidesages' waves); a brass rail over a band of sea-blue wave tiles along the bottom;
--     by the title a golden anchor over a ship's wheel, a rope coiled round it, a lantern glow behind. In the feather a
--     tidesage sigil turns slowly in sea-green light near the top, and a brass ship's lantern stands at the foot, its glow
--     flickering. A small bag has the rope down both sides and brass corner plates. Sea spray for sparkles; timber plank
--     tabs, the chosen one edged in brass; buttons of timber, navy and red lacquer. No flags or cloth at rest (Boralus has
--     "hanging colorful nautical flags"; left out on purpose).
--   Opening and closing (this addon's ns.Tide, Tide.lua): a yard across the top, the sail gathered in folds under it shaken
--     out row by row, pleated light and dark, then filling with the wind, ripples running across it and wind streaking
--     past; it settles, the bag shows under it and the canvas fades. Closing, a great wave crashes down over the bag from
--     its top, spray flying, the sea filling in behind; the bag is dragged down into the deep, and the sea drains away,
--     foam along its surface, bubbles rising.
--   Display text in IM Fell English SC (fonts/kultiran, Igino Marini, SIL Open Font License; Latin alphabets only, so
--     other locales draw the client's font); text is parchment, its accents brass, every line with a dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_kultiran.py's; ornaments are drawn for a bag whose inner side is on the left
-- (the backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "KulTiran\\"
local FONTS = ns.FONTS .. "kultiran\\"
local FONT_FILE = "IMFellEnglishSC-Regular.ttf"
-- The locales whose alphabets IM Fell English SC covers (Latin).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in IM Fell English SC: its size, colour and shadow.
local function fell(size, color, shadow)
  return { File = FONTS .. FONT_FILE, Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (timber, navy lacquer or red lacquer), in three pieces whatever its width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- Ship's timber, tiled at its own size, for every surface.
local function timber()
  return { Texture = "KulTiranBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

ns.RegisterNextTheme({
  Name = "RacesKulTiran",
  DisplayName = "Races - Kul Tiran",
  Description = "Boralus and the Proudmoore Admiralty: a sail shaken out to the wind, and a great wave dragging it "
    .. "under.",

  Palette = {
    Body = { 0.11, 0.085, 0.07, 1 },
    Stone = { 0.11, 0.085, 0.07, 1 },
    StoneLight = { 0.2, 0.16, 0.12, 1 },
    StoneShade = { 0.05, 0.04, 0.03, 1 },
    -- A lantern's warmth over the top of the body, blended.
    Wash = { 1, 0.72, 0.35, 0.08 },
    Feather = { 0.05, 0.06, 0.08, 0.9 },
    -- Brass where Default is gold, sea-glass where it is lavender; the sea's colours.
    Gold = { 0.86, 0.68, 0.36, 1 },
    GoldLight = { 0.98, 0.85, 0.55, 1 },
    Lavender = { 0.5, 0.8, 0.82, 1 },
    Amber = { 1, 0.72, 0.35, 1 },
    SeaGlow = { 0.45, 0.85, 0.8, 1 },
    Navy = { 0.1, 0.16, 0.28, 1 },
    NavyDeep = { 0.03, 0.07, 0.14, 1 },
    -- The deep the bag is dragged down into: sea blue, light enough to see it sink through the water.
    DeepSea = { 0.3, 0.48, 0.6, 1 },
    Foam = { 0.92, 0.96, 0.98, 1 },
    Spray = { 0.75, 0.9, 0.95, 1 },
    Rope = { 0.72, 0.6, 0.42, 1 },
    Text = { 0.95, 0.91, 0.83, 1 },
    TextSoft = { 0.84, 0.79, 0.69, 1 },
    Muted = { 0.62, 0.56, 0.47, 1 },
    Alarm = { 1, 0.45, 0.38, 1 },
    SearchHint = { 0.7, 0.64, 0.54, 1 },
    Shadow = { 0.02, 0.02, 0.03, 0.9 },
    Tab = { 0.11, 0.085, 0.07, 0.95 },
    TabSelected = { 0.3, 0.22, 0.12, 0.97 },
    Card = { 0.11, 0.085, 0.07, 0.98 },
    Scrim = { 0.02, 0.03, 0.05, 0.5 },
    SearchFill = { 0.05, 0.04, 0.035, 0.95 },
    SearchFillFocus = { 0.11, 0.09, 0.07, 0.97 },
    ButtonIcon = { 0.95, 0.91, 0.83, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 0.98, 0.85, 0.55, 1 },
    Warbank = { 0.2, 0.5, 0.7, 1 },
    WarbankWash = { 0.1, 0.3, 0.5, 0.18 },
    Guild = { 0.22, 0.5, 0.32, 1 },
    GuildWash = { 0.1, 0.32, 0.2, 0.18 },
    ControlFill = { 0.05, 0.04, 0.035, 1 },
    ControlHover = { 0.11, 0.09, 0.07, 1 },
    ControlPressed = { 0.04, 0.03, 0.025, 1 },
    Track = { 0.26, 0.22, 0.16, 1 },
    Danger = { 0.7, 0.18, 0.14, 1 },
    Crimson = { 0.7, 0.18, 0.14, 1 },
    Emerald = { 0.25, 0.6, 0.4, 1 },
    Sidebar = { 0.95, 0.91, 0.83, 0.04 },
    Gain = { 0.6, 0.92, 0.65, 1 },
    Capped = { 1, 0.45, 0.38, 1 },
    Unaffordable = { 1, 0.45, 0.38, 1 },
  },

  Textures = {
    KulTiranBody = ART .. "body.png",
    KulTiranRope = ART .. "rope.png",
    KulTiranCrown = ART .. "crown.png",
    KulTiranTrim = ART .. "trim.png",
    KulTiranCrest = ART .. "crest.png",
    KulTiranGlow = ART .. "glow.png",
    KulTiranSigil = ART .. "sigil.png",
    KulTiranLantern = ART .. "lantern.png",
    KulTiranCornerTL = ART .. "corner_tl.png",
    KulTiranCornerTR = ART .. "corner_tr.png",
    KulTiranCornerBL = ART .. "corner_bl.png",
    KulTiranCornerBR = ART .. "corner_br.png",
    KulTiranTab = ART .. "tab.png",
    KulTiranTabSelected = ART .. "tab_selected.png",
    KulTiranButton = ART .. "button.png",
    KulTiranButtonPlain = ART .. "button_plain.png",
    KulTiranButtonDanger = ART .. "button_danger.png",
    KulTiranSpray = ART .. "spray.png",
    -- The tide's art (opening and closing).
    KulTiranCanvas = ART .. "canvas.png",
    KulTiranYard = ART .. "yard.png",
    KulTiranWind = ART .. "wind.png",
    KulTiranWave = ART .. "wave.png",
    KulTiranSea = ART .. "sea.png",
    KulTiranFoam = ART .. "foam.png",
    KulTiranBubble = ART .. "bubble.png",
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = fell(26, "Text"),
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
    SettingsBrand = fell(26, "Text"),
    SettingsNavGroup = fell(13, "Gold", false),
    SettingsNav = { Color = "TextSoft" },
    SettingsNavHover = { Color = "Text" },
    SettingsNavSelected = { Color = "Text" },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = fell(29, "Text"),
    SettingsDescription = { Color = "TextSoft" },
    SettingsSection = fell(14, "Gold", false),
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
    -- The title starts past the emblem (a full bag) and the corner plate (a small one).
    TitleInset = 16,
  },

  Motion = {
    -- The tide overlays the panel, so the plain slide under it is quick; sections settle into place softly.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.4, Stagger = 0.04 },
    Ease = { Cascade = "outCubic" },
    Rise = 8,
  },

  Panel = {
    Fill = timber(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "BLEND" },
    Edge = false,
    DropGlow = { Color = "SeaGlow", Alpha = 0.18, BlendMode = "ADD" },
    Ornaments = {
      -- A full bag: a hemp rope down its inner side over its edge, the wave-scroll beam inside its top, the brass rail
      -- along its bottom; by the title the anchor and wheel, a lantern's glow breathing behind it.
      { Texture = "KulTiranRope", Point = "INNER", Width = 24, Tile = 192, X = -12, SubLevel = 2, Sizes = "Full" },
      { Texture = "KulTiranCrown", Point = "TOP", Height = 24, Tile = 96, SubLevel = 3, Sizes = "Full" },
      { Texture = "KulTiranTrim", Point = "BOTTOM", Height = 10, Tile = 80, SubLevel = 3, Sizes = "Full" },
      { Texture = "KulTiranGlow", Point = "TOPINNER", Width = 150, Height = 150, X = -75, Y = -43, Color = "Amber",
        BlendMode = "ADD", SubLevel = 4, Sizes = "Full", Motion = { Pulse = { 0.14, 0.36 }, Period = 4 } },
      { Texture = "KulTiranCrest", Point = "TOPINNER", Width = 56, Height = 56, X = -28, Y = 4, SubLevel = 5,
        Sizes = "Full" },
      -- In the feather: a tidesage sigil turning slowly in sea-green light near the top; a brass ship's lantern standing
      -- at the foot, its glow flickering.
      { Texture = "KulTiranGlow", Point = "TOPINNER", Width = 120, Height = 120, X = -108, Y = 14, Color = "SeaGlow",
        Alpha = 0.4, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full",
        Motion = { Pulse = { 0.25, 0.5 }, Period = 6 } },
      { Texture = "KulTiranSigil", Point = "TOPINNER", Width = 72, Height = 72, X = -84, Y = 38, Color = "SeaGlow",
        BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 6, Sizes = "Full", Motion = { Spin = -1, Period = 30 } },
      { Texture = "KulTiranGlow", Point = "BOTTOMINNER", Width = 130, Height = 130, X = -131, Y = 30, Color = "Amber",
        Alpha = 0.55, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 6, Sizes = "Full",
        Motion = { Flicker = { Low = 0.6, Speed = 4 } } },
      { Texture = "KulTiranLantern", Point = "BOTTOMINNER", Width = 36, Height = 72, X = -84, Y = -10, Layer = "ARTWORK",
        SubLevel = 1, Sizes = "Full" },
      -- A small bag: the rope down both sides, the beam along its top, the rail along its bottom, brass corner plates at
      -- each corner (each drawn for its own corner, lit from the top left).
      { Texture = "KulTiranRope", Point = "INNER", Width = 24, Tile = 192, X = -12, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "KulTiranRope", Point = "OUTER", Width = 24, Tile = 192, X = -12, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "KulTiranCrown", Point = "TOP", Height = 24, Tile = 96, Y = -6, Start = 20, End = 20, SubLevel = 3,
        Sizes = "Small" },
      { Texture = "KulTiranTrim", Point = "BOTTOM", Height = 10, Tile = 80, Y = 4, Start = 20, End = 20,
        SubLevel = 3, Sizes = "Small" },
      { Texture = "KulTiranCornerTL", Point = "TOPINNER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "KulTiranCornerTR", Point = "TOPOUTER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "KulTiranCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "KulTiranCornerBR", Point = "BOTTOMOUTER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
    },
    -- A sail shaken out to the wind as it opens, a wave dragging it under as it closes (this addon's Tide,
    -- themes/next/Tide.lua). Opening: a yard across the bag's top from 0.04, the sail gathered in folds under it shaken
    -- out in 12 rows from the top, each over 0.12, by 0.36, pleated light and dark; the wind fills it from 0.36 (its foot
    -- lifting, its sides drawn in, ripples running across toward the inner side, wind streaking past), settled by 0.62;
    -- the bag shows under it from 0.62 to 0.86 (a bank waits a second for its panel to have shown), and the canvas and
    -- yard fade by 0.94.
    -- Closing: the bag turns to 18 columns of its own timber as it fades (0.14 to 0.3) and hides at 0.32; a breaking wave
    -- 240 tall crashes down over it from its top from 0.06, the sea filling in behind it (see-through, so the bag shows
    -- under it), spray flying, the whole bag under by 0.4; from 0.4 it is dragged down into the deep, turning sea blue,
    -- gone by 1.05; from 0.95 the sea drains away, foam
    -- along its surface, bubbles rising, gone by 1.45.
    Tide = {
      Open = {
        Reveal = { 0.62, 0.86 },
        Away = { 0.86, 0.94 },
        Yard = { Texture = "KulTiranYard", Color = "White", Height = 22, Tile = 176 },
        Sail = { Texture = "KulTiranCanvas", Color = "White", Tile = 256, Across = 8, Down = 12, Unfurl = { 0.04, 0.36 },
          Each = 0.12, Fold = 0.08, Pleat = 0.45 },
        Billow = { Time = { 0.36, 0.44, 0.52, 0.62 }, Lift = 60, Pinch = 30, Shade = 0.35, Ripple = 14, Waves = 1.2,
          Speed = 2.2 },
        Wind = { Texture = "KulTiranWind", Colors = { "Foam" }, Alpha = 0.6, BlendMode = "ADD", Count = 14,
          Size = { 5, 9 }, Born = { 0.32, 0.56 }, Life = 0.3, Drift = 600, Stretch = 14 },
      },
      Close = {
        Hide = 0.32,
        Vanish = { 0.14, 0.3 },
        Drag = { Texture = "KulTiranBody", Color = "White", Count = 18, Tile = 256, In = { 0.04, 0.12 },
          Sink = { 0.4, 1.05 }, Stagger = 0.25, Deep = "DeepSea" },
        Wave = { Texture = "KulTiranWave", Color = "White", Height = 240, Tile = 480, Sweep = { 0.06, 0.4 } },
        Sea = { Texture = "KulTiranSea", Color = "White", Alpha = 0.65, Count = 18, Tile = 256, Flow = 60,
          Recede = { 0.95, 1.45 },
          Amp = 14, Length = 220, Speed = 0.8 },
        Foam = { Texture = "KulTiranFoam", Color = "Foam", BlendMode = "ADD", Height = 26 },
        Spray = { Texture = "KulTiranSpray", Colors = { "Foam", "Spray" }, BlendMode = "ADD", Count = 24,
          Size = { 10, 24 }, Born = { 0.12, 0.5 }, Life = 0.4, Rise = 260 },
        Bubbles = { Texture = "KulTiranBubble", Colors = { "Foam" }, Alpha = 0.7, Count = 18, Size = { 6, 12 },
          Born = { 0.45, 1.0 }, Life = 0.45, Rise = 180 },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "Amber", Alpha = 0.18, X = 24, Y = 14, BlendMode = "ADD" },
    -- A thin brass line out of the window, and a fleck of spray gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Gold", BlendMode = "BLEND",
      Glow = { { 0, 0.9 }, { 2, 0.25 }, { -2, 0.25 } } },
    Spark = { Texture = "KulTiranSpray", Size = 22, Growth = 12, Color = "Foam", BlendMode = "ADD" },
    Cloud = false,
    Buttons = { Color = "Text", HoverColor = "GoldLight", ArtColor = "Art", ArtHoverColor = "White" },
  },

  Search = {
    Edge = { Color = "Gold", Size = 1, Idle = 0.3, Hover = 0.55, Focus = 0.9 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "GoldLight" },
  },

  Sections = {
    Line = { Color = "Gold", From = 0.5, To = 0, Size = 1 },
    Highlight = { Color = "SeaGlow", From = 0.08, To = 0 },
  },

  Tabs = {
    Fill = { Texture = "KulTiranTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "KulTiranTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Amber", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Gold", Inner = 0.1, Outer = 0.5, Size = 1 },
  },

  -- Sea spray, foam white and a little sea-glass.
  Sparkles = {
    Texture = "KulTiranSpray",
    BlendMode = "ADD",
    Colors = { "Foam", "Spray", "SeaGlow" },
    TwinkleSpeed = 5,
    TwinkleDepth = 0.5,
    Shrink = 0.3,
  },

  Chain = { Color = "Gold", BeadColor = "GoldLight", KnotColor = "Foam" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.45 } },

  Dock = {
    Card = timber(),
    Glow = { Color = "SeaGlow" },
  },

  Currency = {
    Bar = { Track = { Color = "Text", Alpha = 0.15 }, Fill = { Color = "Gold", Alpha = 0.85 },
      Capped = { Color = "Crimson" } },
    Hover = { Color = "Text", Alpha = 0.06 },
    Drop = { Color = "Gold", Alpha = 0.4 },
    Slot = { Color = "Text" },
    Tracker = {
      Fill = timber(),
      Edge = { Color = "Gold", Alpha = 0.45 },
    },
  },

  Settings = {
    Fill = timber(),
    Wash = false,
    Edge = { Color = "Gold", Alpha = 0.45 },
    Sidebar = { Fill = { Color = "Text", Alpha = 0.04 }, Line = { Color = "Gold", Alpha = 0.4 } },
    Brand = { IconColor = "Gold", Line = { Color = "Gold", Alpha = 0.5 } },
    Search = { IconColor = "Text" },
    Back = { IconColor = "Text" },
    Nav = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "SeaGlow", Alpha = 0.12 },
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
      SelectedFill = { Color = "SeaGlow", Alpha = 0.12 },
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
      Knob = { Color = "Text" }, KnobOn = { Color = "Foam" }, Hover = { Color = "Text", Alpha = 0.06 },
    },
    Button = {
      Plain = {
        Fill = plate("KulTiranButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plate("KulTiranButtonPlain", "White"),
        PressedFill = plate("KulTiranButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("KulTiranButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plate("KulTiranButton", "White"),
        PressedFill = plate("KulTiranButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("KulTiranButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plate("KulTiranButtonDanger", "White"),
        PressedFill = plate("KulTiranButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "StoneLight" } },
    Slider = { Fill = { Color = "Gold" }, Thumb = { Color = "GoldLight" }, ThumbHover = { Color = "Foam" } },
    Dropdown = { Edge = { Color = "StoneLight" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = timber(),
      Edge = { Color = "Gold", Alpha = 0.45 },
      HoverFill = { Color = "SeaGlow", Alpha = 0.12 },
      Check = { Color = "Gold" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Gold" }, Line = { Color = "Gold", Alpha = 0.35 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "SeaGlow", Alpha = 0.12 },
    },
    Dialog = {
      Card = timber(),
      Edge = { Color = "Gold", Alpha = 0.45 },
    },
  },

  Vendor = {
    Highlight = { 0.45, 0.85, 0.8, 0.1 },
    CardFill = { 0.95, 0.91, 0.83, 0.035 },
    CardHover = { 0.95, 0.91, 0.83, 0.07 },
  },

  -- Item buttons in dark niches in the timber: the icon cropped, a brass edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.03, 0.025, 0.02, 0.92 }, BorderColor = { 0.55, 0.43, 0.24, 0.85 }, EdgeSize = 1 },
    Highlight = { Color = { 0.45, 0.85, 0.8, 0.18 } },
    Pushed = { Color = { 0.45, 0.85, 0.8, 0.28 } },
  },
})
