local _, ns = ...

-- Races - Pandaren, for BetterBags Next: the Wandering Isle on the great turtle Shen-zin Su, the Jade Forest and its
-- temples. Asked: "we need to make another really, really fancy theme for pandaren. do some research on pandaren
-- architecture (the wandering isle, the jade forest, pagodas, lacquered wood, cherry blossoms), and make it really glam
-- like the others, with cool open and close animations (maybe open is a scroll unrolling with ink brushing itself onto
-- the window, and close is it scattering into cherry blossom petals carried off on the wind?) be super creative here. go
-- nuts."
--   At rest: dark red lacquered wood for a body (panels with a hair-fine gold line in their joins, a faint grain under
--     the gloss), dark so text reads; down the inner side a stalk of green bamboo (the Jade Forest's "emerald bamboo");
--     along the top a pagoda eave of green glazed tiles, gold bosses in their ends; a gold key-fret along the bottom; by
--     the title the theme's own emblem (not the game's): a jade disc carved with cloud scrolls in a gold rim, a warm
--     light breathing behind it. In the feather a cherry branch in blossom reaches from the top corner, swaying a
--     little, and a red paper lantern stands at the foot, its glow flickering; cherry petals drift down the feather and
--     faintly behind the items, a gust now and then (BetterBags' NextSnow). A small bag has bamboo down both sides and
--     gold corner fittings. Gold glints and petals for sparkles; lacquer tabs, the chosen one gold-rimmed with jade light
--     under it; buttons of lacquer, jade and vermilion.
--   Opening and closing (this addon's ns.Brush, Brush.lua): a handscroll opened from its middle, two rollers parting over
--     rice paper; a brush paints the bag's lacquer across it in rows, back and forth, its wet tip riding each stroke; a
--     red seal with a paw print is stamped in the corner; the bag shows under it and the scroll fades. Closing, a wind
--     from the outer side crumbles the bag cell by cell into cherry petals that tumble away toward the inner side and out
--     into the world, streaks of wind with them.
--   Display text in Kaushan Script (titles; Pablo Impallari) and Courgette (sections, tabs; Sorkin Type), fonts/pandaren,
--     both SIL Open Font License, Latin alphabets only, so other locales draw the client's font; text a warm cream, its
--     accents gold, every line with a dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_pandaren.py's; ornaments are drawn for a bag whose inner side is on the left
-- (the backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "Pandaren\\"
local FONTS = ns.FONTS .. "pandaren\\"
-- The locales whose alphabets Kaushan Script and Courgette cover (Latin).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in Kaushan Script (brush lettering, for large text) or Courgette (calligraphic, for smaller text).
local function brushed(size, color, shadow)
  return { File = FONTS .. "KaushanScript-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

local function penned(size, color, shadow)
  return { File = FONTS .. "Courgette-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (lacquer, jade or vermilion), in three pieces whatever its width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- Red lacquer, tiled at its own size, for every surface.
local function lacquer()
  return { Texture = "PandarenBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

ns.RegisterNextTheme({
  Name = "RacesPandaren",
  DisplayName = "Races - Pandaren",
  Description = "The Wandering Isle and the Jade Forest: a scroll unrolled and brushed in ink, scattered into cherry "
    .. "blossoms on the wind.",

  Palette = {
    Body = { 0.15, 0.055, 0.045, 1 },
    Stone = { 0.15, 0.055, 0.045, 1 },
    StoneLight = { 0.3, 0.13, 0.1, 1 },
    StoneShade = { 0.06, 0.02, 0.015, 1 },
    -- A lantern's warmth over the top of the body, blended.
    Wash = { 1, 0.75, 0.45, 0.07 },
    Feather = { 0.06, 0.03, 0.03, 0.9 },
    -- Gold where Default is gold, jade where it is lavender; blossom pinks, ink and the seal's vermilion.
    Gold = { 0.92, 0.72, 0.36, 1 },
    GoldLight = { 1, 0.88, 0.6, 1 },
    Lavender = { 0.55, 0.85, 0.7, 1 },
    Jade = { 0.45, 0.82, 0.62, 1 },
    Lantern = { 1, 0.66, 0.36, 1 },
    Blossom = { 1, 0.74, 0.82, 1 },
    BlossomPale = { 1, 0.9, 0.93, 1 },
    BlossomDeep = { 0.93, 0.5, 0.64, 1 },
    -- The brush's wet tip: lacquer darker than the body, still red.
    Ink = { 0.09, 0.025, 0.02, 1 },
    Seal = { 0.82, 0.16, 0.1, 1 },
    Text = { 0.97, 0.92, 0.84, 1 },
    TextSoft = { 0.86, 0.8, 0.7, 1 },
    Muted = { 0.66, 0.57, 0.5, 1 },
    Alarm = { 1, 0.5, 0.4, 1 },
    SearchHint = { 0.74, 0.65, 0.56, 1 },
    Shadow = { 0.03, 0.01, 0.01, 0.9 },
    Tab = { 0.15, 0.055, 0.045, 0.95 },
    TabSelected = { 0.3, 0.12, 0.08, 0.97 },
    Card = { 0.15, 0.055, 0.045, 0.98 },
    Scrim = { 0.04, 0.01, 0.01, 0.5 },
    SearchFill = { 0.07, 0.025, 0.02, 0.95 },
    SearchFillFocus = { 0.12, 0.045, 0.035, 0.97 },
    ButtonIcon = { 0.97, 0.92, 0.84, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 1, 0.88, 0.6, 1 },
    Warbank = { 0.3, 0.55, 0.8, 1 },
    WarbankWash = { 0.12, 0.3, 0.5, 0.18 },
    Guild = { 0.3, 0.7, 0.5, 1 },
    GuildWash = { 0.12, 0.38, 0.25, 0.18 },
    ControlFill = { 0.07, 0.025, 0.02, 1 },
    ControlHover = { 0.13, 0.05, 0.04, 1 },
    ControlPressed = { 0.05, 0.02, 0.015, 1 },
    Track = { 0.32, 0.18, 0.14, 1 },
    Danger = { 0.8, 0.22, 0.12, 1 },
    Crimson = { 0.8, 0.2, 0.14, 1 },
    Emerald = { 0.3, 0.7, 0.5, 1 },
    Sidebar = { 0.97, 0.92, 0.84, 0.04 },
    Gain = { 0.6, 0.92, 0.72, 1 },
    Capped = { 1, 0.5, 0.4, 1 },
    Unaffordable = { 1, 0.5, 0.4, 1 },
  },

  Textures = {
    PandarenBody = ART .. "body.png",
    PandarenBamboo = ART .. "bamboo.png",
    PandarenCrown = ART .. "crown.png",
    PandarenTrim = ART .. "trim.png",
    PandarenCrest = ART .. "crest.png",
    PandarenGlow = ART .. "glow.png",
    PandarenLantern = ART .. "lantern.png",
    PandarenBranch = ART .. "branch.png",
    PandarenPetal = ART .. "petal.png",
    PandarenGlint = ART .. "glint.png",
    PandarenCornerTL = ART .. "corner_tl.png",
    PandarenCornerTR = ART .. "corner_tr.png",
    PandarenCornerBL = ART .. "corner_bl.png",
    PandarenCornerBR = ART .. "corner_br.png",
    PandarenTab = ART .. "tab.png",
    PandarenTabSelected = ART .. "tab_selected.png",
    PandarenButton = ART .. "button.png",
    PandarenButtonPlain = ART .. "button_plain.png",
    PandarenButtonDanger = ART .. "button_danger.png",
    -- The brush engine's art (opening and closing).
    PandarenPaper = ART .. "paper.png",
    PandarenRoller = ART .. "roller.png",
    PandarenCap = ART .. "cap.png",
    PandarenCapFoot = ART .. "cap_foot.png",
    PandarenTip = ART .. "tip.png",
    PandarenSeal = ART .. "seal.png",
    PandarenStreak = ART .. "streak.png",
    PandarenStroke = ART .. "stroke.png",
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = brushed(27, "Text"),
    Section = penned(16, "Text"),
    SectionRecent = penned(16, "Gold"),
    SectionFree = penned(15, "Muted"),
    Count = { Color = "Muted" },
    Tab = penned(13, "Text"),
    TabSelected = penned(13, "GoldLight"),
    Footer = { Color = "TextSoft" },
    Empty = brushed(21, "Muted"),
    DragHint = { Color = "Text", Shadow = DARK_SHADOW },
    ConfirmTitle = brushed(21, "Gold"),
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
    DialogTitle = brushed(21, "Gold"),
    DialogText = { Color = "TextSoft" },
    TopTab = penned(14, "Muted", false),
    TopTabHover = penned(14, "TextSoft", false),
    TopTabSelected = penned(14, "Gold", false),
    SettingsBrand = brushed(27, "Text"),
    SettingsNavGroup = penned(13, "Gold", false),
    SettingsNav = { Color = "TextSoft" },
    SettingsNavHover = { Color = "Text" },
    SettingsNavSelected = { Color = "Text" },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = brushed(30, "Text"),
    SettingsDescription = { Color = "TextSoft" },
    SettingsSection = penned(14, "Gold", false),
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
    -- The brush overlays the panel, so the plain slide under it is quick; sections settle into place softly.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.42, Stagger = 0.04 },
    Ease = { Cascade = "outCubic" },
    Rise = 8,
  },

  Panel = {
    Fill = lacquer(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "BLEND" },
    Edge = false,
    DropGlow = { Color = "Jade", Alpha = 0.18, BlendMode = "ADD" },
    Ornaments = {
      -- A full bag: bamboo down its inner side over its edge, the eave inside its top, the fret along its bottom; by the
      -- title the jade disc, a warm light breathing behind it.
      { Texture = "PandarenBamboo", Point = "INNER", Width = 22, Tile = 176, X = -11, SubLevel = 2, Sizes = "Full" },
      { Texture = "PandarenCrown", Point = "TOP", Height = 24, Tile = 96, SubLevel = 3, Sizes = "Full" },
      { Texture = "PandarenTrim", Point = "BOTTOM", Height = 10, Tile = 40, SubLevel = 3, Sizes = "Full" },
      { Texture = "PandarenGlow", Point = "TOPINNER", Width = 150, Height = 150, X = -75, Y = -43, Color = "Lantern",
        BlendMode = "ADD", SubLevel = 4, Sizes = "Full", Motion = { Pulse = { 0.14, 0.34 }, Period = 4 } },
      { Texture = "PandarenCrest", Point = "TOPINNER", Width = 56, Height = 56, X = -28, Y = 4, SubLevel = 5,
        Sizes = "Full" },
      -- In the feather: a cherry branch in blossom reaching from the top corner, swaying a little; a red paper lantern
      -- standing at the foot, its glow flickering.
      { Texture = "PandarenBranch", Point = "TOPINNER", Width = 112, Height = 112, X = -124, Y = 0, Layer = "BACKGROUND",
        SubLevel = 6, Sizes = "Full", Motion = { Sway = 2.5, Origin = "TOPOUTER", Period = 7 } },
      { Texture = "PandarenGlow", Point = "BOTTOMINNER", Width = 130, Height = 130, X = -131, Y = 25, Color = "Lantern",
        Alpha = 0.6, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full",
        Motion = { Flicker = { Low = 0.6, Speed = 4 } } },
      { Texture = "PandarenLantern", Point = "BOTTOMINNER", Width = 34, Height = 68, X = -82, Y = -10,
        Layer = "ARTWORK", SubLevel = 1, Sizes = "Full" },
      -- A small bag: bamboo down both sides, the eave along its top, the fret along its bottom, a gold fitting at each
      -- corner (each drawn for its own corner, lit from the top left).
      { Texture = "PandarenBamboo", Point = "INNER", Width = 22, Tile = 176, X = -11, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "PandarenBamboo", Point = "OUTER", Width = 22, Tile = 176, X = -11, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "PandarenCrown", Point = "TOP", Height = 24, Tile = 96, Y = -6, Start = 20, End = 20, SubLevel = 3,
        Sizes = "Small" },
      { Texture = "PandarenTrim", Point = "BOTTOM", Height = 10, Tile = 40, Y = 4, Start = 20, End = 20,
        SubLevel = 3, Sizes = "Small" },
      { Texture = "PandarenCornerTL", Point = "TOPINNER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "PandarenCornerTR", Point = "TOPOUTER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "PandarenCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "PandarenCornerBR", Point = "BOTTOMOUTER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
    },
    -- Cherry petals drifting down the feather, out into the world, and a few behind the items, tumbling as they fall, a
    -- gust now and then (BetterBags' NextSnow, as the Halloween theme's leaves). Appearance > Animation > Snow, Leaves
    -- and Stars turns them off.
    Snow = {
      Flakes = {
        { Where = "Feather", Texture = "PandarenPetal", Count = 10, Size = { 8, 13 }, Fall = { 14, 26 }, Drift = 10,
          Wobble = { 12, 0.35 }, Spin = 140, Alpha = { 0.7, 0.95 }, Colors = { "Blossom", "BlossomPale", "BlossomDeep" },
          BlendMode = "BLEND" },
        { Where = "Body", Texture = "PandarenPetal", Count = 4, Size = { 7, 11 }, Fall = { 8, 16 }, Drift = 6,
          Wobble = { 9, 0.3 }, Spin = 100, Alpha = { 0.25, 0.4 }, Colors = { "Blossom", "BlossomPale" },
          BlendMode = "BLEND" },
      },
      Gusts = { Every = 16, Time = 2.4, Strength = 70 },
    },
    -- Unrolled and brushed in ink as it opens, scattered into petals on the wind as it closes (this addon's Brush,
    -- themes/next/Brush.lua). Opening: two rollers part from the middle over rice paper from 0.02 to 0.22; a brush paints
    -- the lacquer across it in 6 rows, back and forth, each over 0.14, from 0.22 to 0.58, dry bristles fraying its
    -- edges, its wet tip riding each stroke; the seal is stamped from 0.56 to 0.66. The bag shows under it from 0.6 to 0.84 (a bank waits a second for
    -- its panel to have shown), the scroll fading by 0.93.
    -- Closing: the bag turns to 4 x 7 cells of its own lacquer as it fades (0.14 to 0.3) and hides at 0.32; the wind
    -- crosses it from its outer side from 0.3 (once the bag has faded from under it) to 0.8, each cell crumbling over 0.32
    -- into three petals that tumble away toward the inner side and up to 160 past it, gone by 2.09.
    Brush = {
      Open = {
        Reveal = { 0.6, 0.84 },
        Away = { 0.84, 0.93 },
        Paper = { Texture = "PandarenPaper", Color = "White", Tile = 128, Unroll = { 0.02, 0.22 } },
        Rollers = { Texture = "PandarenRoller", Color = "White", Width = 20, Tile = 80, Cap = "PandarenCap",
          Foot = "PandarenCapFoot", CapHeight = 20 },
        Ink = { Texture = "PandarenBody", Color = "White", Tile = 256, Rows = 6, Paint = { 0.22, 0.58 }, Each = 0.14,
          Tip = "PandarenTip", TipColor = "Ink", TipSize = 64, Edge = "PandarenStroke", EdgeColor = "Body",
          EdgeTile = 128, Spread = 0.25 },
        Seal = { Texture = "PandarenSeal", Color = "Seal", Size = 38, Inset = 22, Time = { 0.56, 0.66 } },
      },
      Close = {
        Hide = 0.32,
        Vanish = { 0.14, 0.3 },
        Cells = { Texture = "PandarenBody", Color = "White", Tile = 256, Across = 4, Down = 7, In = { 0.04, 0.12 },
          Sweep = { 0.3, 0.8 }, Stagger = 0.1, Crumble = 0.32, Turn = 35 },
        Petals = { Texture = "PandarenPetal", Colors = { "Blossom", "BlossomPale", "BlossomDeep" }, Each = 3,
          Size = { 14, 22 }, Life = 1.0, Drift = 380, Fall = 30, Sway = { 16, 1.6 }, Spin = 260, Reach = 160 },
        Gusts = { Texture = "PandarenStreak", Colors = { "BlossomPale" }, Alpha = 0.6, BlendMode = "ADD", Count = 10,
          Size = { 3, 5 }, Stretch = 18, Born = { 0.18, 0.8 }, Life = 0.45, Drift = 700, Reach = 160 },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "Lantern", Alpha = 0.2, X = 24, Y = 14, BlendMode = "ADD" },
    -- A thin gold line out of the window, and a petal gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Gold", BlendMode = "BLEND",
      Glow = { { 0, 0.9 }, { 2, 0.25 }, { -2, 0.25 } } },
    Spark = { Texture = "PandarenPetal", Size = 20, Growth = 8, Color = "Blossom", BlendMode = "BLEND" },
    Cloud = false,
    Buttons = { Color = "Text", HoverColor = "GoldLight", ArtColor = "Art", ArtHoverColor = "White" },
  },

  Search = {
    Edge = { Color = "Gold", Size = 1, Idle = 0.3, Hover = 0.55, Focus = 0.9 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "GoldLight" },
  },

  Sections = {
    Line = { Color = "Gold", From = 0.5, To = 0, Size = 1 },
    Highlight = { Color = "Jade", From = 0.08, To = 0 },
  },

  Tabs = {
    Fill = { Texture = "PandarenTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "PandarenTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Lantern", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Gold", Inner = 0.1, Outer = 0.5, Size = 1 },
  },

  -- Gold glints and a little blossom pink.
  Sparkles = {
    Texture = "PandarenGlint",
    BlendMode = "ADD",
    Colors = { "Gold", "GoldLight", "Blossom" },
    TwinkleSpeed = 5,
    TwinkleDepth = 0.5,
    Shrink = 0.3,
  },

  Chain = { Color = "Gold", BeadColor = "GoldLight", KnotColor = "Jade" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.45 } },

  Dock = {
    Card = lacquer(),
    Glow = { Color = "Jade" },
  },

  Currency = {
    Bar = { Track = { Color = "Text", Alpha = 0.15 }, Fill = { Color = "Gold", Alpha = 0.85 },
      Capped = { Color = "Crimson" } },
    Hover = { Color = "Text", Alpha = 0.06 },
    Drop = { Color = "Gold", Alpha = 0.4 },
    Slot = { Color = "Text" },
    Tracker = {
      Fill = lacquer(),
      Edge = { Color = "Gold", Alpha = 0.45 },
    },
  },

  Settings = {
    Fill = lacquer(),
    Wash = false,
    Edge = { Color = "Gold", Alpha = 0.45 },
    Sidebar = { Fill = { Color = "Text", Alpha = 0.04 }, Line = { Color = "Gold", Alpha = 0.4 } },
    Brand = { IconColor = "Gold", Line = { Color = "Gold", Alpha = 0.5 } },
    Search = { IconColor = "Text" },
    Back = { IconColor = "Text" },
    Nav = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "Jade", Alpha = 0.12 },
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
      SelectedFill = { Color = "Jade", Alpha = 0.12 },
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
      On = { Color = "Jade", Alpha = 0.9 }, Edge = { Color = "Gold", Alpha = 0.4 },
      Knob = { Color = "Text" }, KnobOn = { Color = "White" }, Hover = { Color = "Text", Alpha = 0.06 },
    },
    Button = {
      Plain = {
        Fill = plate("PandarenButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plate("PandarenButtonPlain", "White"),
        PressedFill = plate("PandarenButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("PandarenButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plate("PandarenButton", "White"),
        PressedFill = plate("PandarenButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("PandarenButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plate("PandarenButtonDanger", "White"),
        PressedFill = plate("PandarenButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "StoneLight" } },
    Slider = { Fill = { Color = "Gold" }, Thumb = { Color = "GoldLight" }, ThumbHover = { Color = "White" } },
    Dropdown = { Edge = { Color = "StoneLight" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = lacquer(),
      Edge = { Color = "Gold", Alpha = 0.45 },
      HoverFill = { Color = "Jade", Alpha = 0.12 },
      Check = { Color = "Gold" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Gold" }, Line = { Color = "Gold", Alpha = 0.35 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "Jade", Alpha = 0.12 },
    },
    Dialog = {
      Card = lacquer(),
      Edge = { Color = "Gold", Alpha = 0.45 },
    },
  },

  Vendor = {
    Highlight = { 0.45, 0.82, 0.62, 0.1 },
    CardFill = { 0.97, 0.92, 0.84, 0.035 },
    CardHover = { 0.97, 0.92, 0.84, 0.07 },
  },

  -- Item buttons set into the lacquer: the icon cropped, a gold edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.05, 0.015, 0.012, 0.92 }, BorderColor = { 0.62, 0.46, 0.22, 0.85 }, EdgeSize = 1 },
    Highlight = { Color = { 0.45, 0.82, 0.62, 0.18 } },
    Pushed = { Color = { 0.45, 0.82, 0.62, 0.28 } },
  },
})
