local _, ns = ...

-- Races - Mechagnome, for BetterBags Next: Mechagon Island, Mechagon City and the Rustbolt Resistance. Asked: "we need to
-- make another really, really fancy theme for mechagnomes. do some research on mechagnome architecture (mechagon
-- island, rustbolt, scrap-metal, mechanical augmentations), and make it really glam like the others, with cool open and
-- close animations (maybe open is a holographic scan-line booting the window up with a HUD, and close is it being
-- disassembled by little robot arms and fed into a scrap compactor?) be super creative here. go nuts."
--   At rest: patchwork scrap plating for a body (graphite steel panels each its own tone, brushed, welded and riveted, a
--     few warm with old rust, copper patches riveted over it, faint etched tracks), dark so text reads; down the inner
--     side a ribbed cable conduit with a channel of blue light (the "runic tracks of light" of the wiki's mechagnomes);
--     along the top a riveted girder, vents and amber indicator lights in it; a track of steel links along the bottom; by
--     the title the theme's own emblem (not the game's): a bronze hex nut round an augmented eye, the crosshair of Combat
--     Analysis cut into the nut, a blue light breathing behind it. In the feather a radar scanner sweeps near the top, and
--     a power cell stands at the foot, its blue charge pulsing. A small bag has the conduit down both sides and steel
--     corner brackets. Sparks for sparkles; steel tabs, the chosen one copper-rimmed with a strip of blue light under it;
--     buttons of steel, blue anodizing and warning orange.
--   Opening and closing (this addon's ns.Scrap, Scrap.lua): a blue scan line sweeps down the bag leaving a wireframe
--     hologram of it, a second pass renders the plating over the wireframe, HUD brackets lock on from the middle out to
--     the corners, a loading bar fills in blocks and data bits rise; the bag shows under it all and it fades. Closing, the
--     bag turns to plates of its own scrap, their seams cut in amber; little arms on rails down both sides unbolt each
--     plate (the bolts popping off), carry it to the side and drop it into a compactor along the bottom; the rams crush it
--     into a cube in three strokes, sparks flying, the cube drops out through the bottom and the machinery fades.
--   Display text in Chakra Petch SemiBold (fonts/mechagnome, Cadson Demak, SIL Open Font License; Latin alphabets only,
--     so other locales draw the client's font); text a cool white, its accents copper, every line with a dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_mechagnome.py's; ornaments are drawn for a bag whose inner side is on the left
-- (the backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "Mechagnome\\"
local FONTS = ns.FONTS .. "mechagnome\\"
local FONT_FILE = "ChakraPetch-SemiBold.ttf"
-- The locales whose alphabets Chakra Petch covers (Latin).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in Chakra Petch: its size, colour and shadow.
local function petch(size, color, shadow)
  return { File = FONTS .. FONT_FILE, Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (steel, blue anodizing or warning orange), in three pieces whatever its width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- Scrap plating, tiled at its own size, for every surface.
local function plating()
  return { Texture = "MechagnomeBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

ns.RegisterNextTheme({
  Name = "RacesMechagnome",
  DisplayName = "Races - Mechagnome",
  Description = "Mechagon and the Rustbolt Resistance: booted up under a holographic scan, and taken apart by robot arms "
    .. "and fed into a scrap compactor.",

  Palette = {
    Body = { 0.085, 0.09, 0.1, 1 },
    Stone = { 0.085, 0.09, 0.1, 1 },
    StoneLight = { 0.2, 0.21, 0.24, 1 },
    StoneShade = { 0.03, 0.033, 0.04, 1 },
    -- A cold blue light over the top of the body, blended.
    Wash = { 0.35, 0.72, 1, 0.06 },
    Feather = { 0.03, 0.045, 0.07, 0.9 },
    -- Copper where Default is gold, the hologram's blue where it is lavender; warning amber.
    Gold = { 0.88, 0.56, 0.3, 1 },
    GoldLight = { 1, 0.78, 0.55, 1 },
    Lavender = { 0.45, 0.78, 1, 1 },
    Holo = { 0.35, 0.72, 1, 1 },
    HoloDim = { 0.35, 0.72, 1, 0.22 },
    Amber = { 1, 0.7, 0.22, 1 },
    -- The plates' seams as they are cut: amber, softened.
    SeamGlow = { 1, 0.7, 0.22, 0.7 },
    Text = { 0.88, 0.92, 0.96, 1 },
    TextSoft = { 0.74, 0.79, 0.84, 1 },
    Muted = { 0.52, 0.57, 0.63, 1 },
    Alarm = { 1, 0.48, 0.3, 1 },
    SearchHint = { 0.6, 0.66, 0.72, 1 },
    Shadow = { 0.01, 0.015, 0.02, 0.9 },
    Tab = { 0.085, 0.09, 0.1, 0.95 },
    TabSelected = { 0.16, 0.2, 0.26, 0.97 },
    Card = { 0.085, 0.09, 0.1, 0.98 },
    Scrim = { 0.01, 0.02, 0.04, 0.5 },
    SearchFill = { 0.03, 0.035, 0.045, 0.95 },
    SearchFillFocus = { 0.06, 0.08, 0.11, 0.97 },
    ButtonIcon = { 0.88, 0.92, 0.96, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 1, 0.78, 0.55, 1 },
    Warbank = { 0.25, 0.55, 0.85, 1 },
    WarbankWash = { 0.12, 0.3, 0.55, 0.18 },
    Guild = { 0.3, 0.65, 0.4, 1 },
    GuildWash = { 0.12, 0.35, 0.2, 0.18 },
    ControlFill = { 0.03, 0.035, 0.045, 1 },
    ControlHover = { 0.07, 0.09, 0.12, 1 },
    ControlPressed = { 0.02, 0.025, 0.035, 1 },
    Track = { 0.2, 0.23, 0.28, 1 },
    Danger = { 0.75, 0.28, 0.12, 1 },
    Crimson = { 0.75, 0.22, 0.14, 1 },
    Emerald = { 0.3, 0.7, 0.45, 1 },
    Sidebar = { 0.88, 0.92, 0.96, 0.04 },
    Gain = { 0.55, 0.9, 0.7, 1 },
    Capped = { 1, 0.48, 0.3, 1 },
    Unaffordable = { 1, 0.48, 0.3, 1 },
  },

  Textures = {
    MechagnomeBody = ART .. "body.png",
    MechagnomeConduit = ART .. "conduit.png",
    MechagnomeCrown = ART .. "crown.png",
    MechagnomeTrim = ART .. "trim.png",
    MechagnomeCrest = ART .. "crest.png",
    MechagnomeGlow = ART .. "glow.png",
    MechagnomeScanner = ART .. "scanner.png",
    MechagnomeCell = ART .. "cell.png",
    MechagnomeCornerTL = ART .. "corner_tl.png",
    MechagnomeCornerTR = ART .. "corner_tr.png",
    MechagnomeCornerBL = ART .. "corner_bl.png",
    MechagnomeCornerBR = ART .. "corner_br.png",
    MechagnomeTab = ART .. "tab.png",
    MechagnomeTabSelected = ART .. "tab_selected.png",
    MechagnomeButton = ART .. "button.png",
    MechagnomeButtonPlain = ART .. "button_plain.png",
    MechagnomeButtonDanger = ART .. "button_danger.png",
    MechagnomeSpark = ART .. "spark.png",
    -- The scrap engine's art (opening and closing).
    MechagnomeScan = ART .. "scan.png",
    MechagnomeHolo = ART .. "holo.png",
    MechagnomeBracket = ART .. "bracket.png",
    MechagnomeBar = ART .. "bar.png",
    MechagnomeBit = ART .. "bit.png",
    MechagnomeSeam = ART .. "seam.png",
    MechagnomeBolt = ART .. "bolt.png",
    MechagnomeStrut = ART .. "strut.png",
    MechagnomeClaw = ART .. "claw.png",
    MechagnomeRail = ART .. "rail.png",
    MechagnomeBin = ART .. "bin.png",
    MechagnomeJaw = ART .. "jaw.png",
    MechagnomeCube = ART .. "cube.png",
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = petch(25, "Text"),
    Section = petch(15, "Text"),
    SectionRecent = petch(15, "Gold"),
    SectionFree = petch(14, "Muted"),
    Count = { Color = "Muted" },
    Tab = petch(13, "Text"),
    TabSelected = petch(13, "GoldLight"),
    Footer = { Color = "TextSoft" },
    Empty = petch(20, "Muted"),
    DragHint = { Color = "Text", Shadow = DARK_SHADOW },
    ConfirmTitle = petch(20, "Gold"),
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
    DialogTitle = petch(20, "Gold"),
    DialogText = { Color = "TextSoft" },
    TopTab = petch(14, "Muted", false),
    TopTabHover = petch(14, "TextSoft", false),
    TopTabSelected = petch(14, "Gold", false),
    SettingsBrand = petch(25, "Text"),
    SettingsNavGroup = petch(13, "Gold", false),
    SettingsNav = { Color = "TextSoft" },
    SettingsNavHover = { Color = "Text" },
    SettingsNavSelected = { Color = "Text" },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = petch(28, "Text"),
    SettingsDescription = { Color = "TextSoft" },
    SettingsSection = petch(14, "Gold", false),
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
    -- The scrap engine overlays the panel, so the plain slide under it is quick; sections settle into place crisply.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.35, Stagger = 0.035 },
    Ease = { Cascade = "outCubic" },
    Rise = 6,
  },

  Panel = {
    Fill = plating(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "BLEND" },
    Edge = false,
    DropGlow = { Color = "Holo", Alpha = 0.18, BlendMode = "ADD" },
    Ornaments = {
      -- A full bag: the conduit down its inner side over its edge, the girder inside its top, the track along its
      -- bottom; by the title the hex-nut eye, a blue light breathing behind it.
      { Texture = "MechagnomeConduit", Point = "INNER", Width = 22, Tile = 176, X = -11, SubLevel = 2, Sizes = "Full" },
      { Texture = "MechagnomeCrown", Point = "TOP", Height = 24, Tile = 96, SubLevel = 3, Sizes = "Full" },
      { Texture = "MechagnomeTrim", Point = "BOTTOM", Height = 10, Tile = 40, SubLevel = 3, Sizes = "Full" },
      { Texture = "MechagnomeGlow", Point = "TOPINNER", Width = 150, Height = 150, X = -75, Y = -43, Color = "Holo",
        BlendMode = "ADD", SubLevel = 4, Sizes = "Full", Motion = { Pulse = { 0.12, 0.32 }, Period = 3.5 } },
      { Texture = "MechagnomeCrest", Point = "TOPINNER", Width = 56, Height = 56, X = -28, Y = 4, SubLevel = 5,
        Sizes = "Full" },
      -- In the feather: a radar scanner sweeping near the top; a power cell at the foot, its charge pulsing blue.
      { Texture = "MechagnomeGlow", Point = "TOPINNER", Width = 120, Height = 120, X = -108, Y = 14, Color = "Holo",
        Alpha = 0.35, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full",
        Motion = { Pulse = { 0.18, 0.4 }, Period = 5 } },
      { Texture = "MechagnomeScanner", Point = "TOPINNER", Width = 76, Height = 76, X = -86, Y = 36, Color = "Holo",
        BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 6, Sizes = "Full", Motion = { Spin = 1, Period = 4 } },
      { Texture = "MechagnomeGlow", Point = "BOTTOMINNER", Width = 130, Height = 130, X = -131, Y = 25, Color = "Holo",
        Alpha = 0.5, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 6, Sizes = "Full",
        Motion = { Pulse = { 0.25, 0.6 }, Period = 2.4 } },
      { Texture = "MechagnomeCell", Point = "BOTTOMINNER", Width = 30, Height = 60, X = -81, Y = -10, Layer = "ARTWORK",
        SubLevel = 1, Sizes = "Full" },
      -- A small bag: the conduit down both sides, the girder along its top, the track along its bottom, a steel bracket
      -- at each corner (each drawn for its own corner, lit from the top left).
      { Texture = "MechagnomeConduit", Point = "INNER", Width = 22, Tile = 176, X = -11, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "MechagnomeConduit", Point = "OUTER", Width = 22, Tile = 176, X = -11, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "MechagnomeCrown", Point = "TOP", Height = 24, Tile = 96, Y = -6, Start = 20, End = 20, SubLevel = 3,
        Sizes = "Small" },
      { Texture = "MechagnomeTrim", Point = "BOTTOM", Height = 10, Tile = 40, Y = 4, Start = 20, End = 20,
        SubLevel = 3, Sizes = "Small" },
      { Texture = "MechagnomeCornerTL", Point = "TOPINNER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "MechagnomeCornerTR", Point = "TOPOUTER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "MechagnomeCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "MechagnomeCornerBR", Point = "BOTTOMOUTER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
    },
    -- Booted up under a holographic scan as it opens, taken apart and fed into a scrap compactor as it closes (this
    -- addon's Scrap, themes/next/Scrap.lua). Opening: a scan line 70 tall sweeps down the bag from 0.02 to 0.34 leaving
    -- a blue wireframe shimmering behind it (2.5 times a second, a quarter deep: no strobe); a second pass renders the
    -- plating over it from 0.3 to 0.6; HUD brackets lock on from the middle to the corners from 0.06 to 0.36; a loading
    -- bar fills in 16 blocks from 0.1 to 0.6; data bits rise. The bag shows under it from 0.62 to 0.86 (a bank waits a
    -- second for its panel to have shown), and the hologram, the HUD and the bar fade by 0.94.
    -- Closing: the bag turns to 4 x 5 plates of its own plating as it fades (0.14 to 0.3) and hides at 0.32, each bolted
    -- at its corners, its seams cut in amber; rails and arms come up down both sides and the bin along the bottom by
    -- 0.32; from 0.34 each arm takes its 10 plates 0.12 apart, top row first, the last dropped by 1.54 and in the bin by
    -- 1.76; the rams crush it into a cube in three strokes from 1.78 to 2.06, sparks flying; the cube drops out through
    -- the bottom by 2.3 and the machinery fades from 2.08 to 2.32.
    Scrap = {
      Open = {
        Reveal = { 0.62, 0.86 },
        Away = { 0.86, 0.94 },
        Scan = { Texture = "MechagnomeScan", Color = "Holo", Height = 70, Sweep = { 0.02, 0.34 } },
        Holo = { Texture = "MechagnomeHolo", Color = "Holo", Alpha = 0.55, Tile = 128, Shimmer = { 0.25, 2.5 } },
        Render = { Texture = "MechagnomeBody", Color = "White", Tile = 256, Sweep = { 0.3, 0.6 }, Line = 0.6 },
        Hud = { Texture = "MechagnomeBracket", Color = "Holo", Size = 34, Time = { 0.06, 0.36 } },
        Load = { Texture = "MechagnomeBar", Color = "Holo", Track = "HoloDim", Height = 8, Inset = 60, Y = 34,
          Time = { 0.1, 0.6 }, Steps = 16 },
        Bits = { Texture = "MechagnomeBit", Colors = { "Holo", "White" }, Alpha = 0.9, BlendMode = "ADD", Count = 18,
          Size = { 5, 9 }, Born = { 0.08, 0.5 }, Life = 0.35, Rise = 120 },
      },
      Close = {
        Hide = 0.32,
        Vanish = { 0.14, 0.3 },
        Away = { 2.08, 2.32 },
        Plates = { Texture = "MechagnomeBody", Color = "White", Tile = 256, Across = 4, Down = 5, In = { 0.04, 0.12 },
          Edge = "MechagnomeSeam", EdgeColor = "SeamGlow", Pry = 0.06 },
        Bolts = { Texture = "MechagnomeBolt", Color = "White", Size = 9, Inset = 8, Life = 0.35, Fly = 50, Spin = 540 },
        Arms = { Texture = "MechagnomeStrut", Claw = "MechagnomeClaw", Rail = "MechagnomeRail", Color = "White",
          RailWidth = 24, Width = 16, ClawSize = 36, Count = 2, Tile = 88, In = { 0.12, 0.32 }, Take = { 0.34, 1.54 },
          Each = 0.12, Reach = 0.38, Grab = 0.22, Carry = 0.32, Tilt = 18, Fall = 0.22 },
        Compactor = { Texture = "MechagnomeBin", Color = "White", Height = 100, Tile = 200, Jaw = "MechagnomeJaw",
          JawWidth = 30, Crush = { 1.78, 2.06 }, Strokes = 3, Cube = "MechagnomeCube", CubeSize = 72,
          Eject = { 2.06, 2.3 } },
        Sparks = { Texture = "MechagnomeSpark", Colors = { "Amber", "White" }, BlendMode = "ADD", Count = 22,
          Size = { 8, 16 }, Born = { 1.78, 2.1 }, Life = 0.3, Rise = 200 },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "Holo", Alpha = 0.16, X = 24, Y = 14, BlendMode = "ADD" },
    -- A thin copper line out of the window, and a spark gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Gold", BlendMode = "BLEND",
      Glow = { { 0, 0.9 }, { 2, 0.25 }, { -2, 0.25 } } },
    Spark = { Texture = "MechagnomeSpark", Size = 22, Growth = 12, Color = "Holo", BlendMode = "ADD" },
    Cloud = false,
    Buttons = { Color = "Text", HoverColor = "Lavender", ArtColor = "Art", ArtHoverColor = "White" },
  },

  Search = {
    Edge = { Color = "Holo", Size = 1, Idle = 0.3, Hover = 0.55, Focus = 0.9 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "Lavender" },
  },

  Sections = {
    Line = { Color = "Gold", From = 0.5, To = 0, Size = 1 },
    Highlight = { Color = "Holo", From = 0.08, To = 0 },
  },

  Tabs = {
    Fill = { Texture = "MechagnomeTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "MechagnomeTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Holo", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Gold", Inner = 0.1, Outer = 0.5, Size = 1 },
  },

  -- Sparks: blue-white, a little amber.
  Sparkles = {
    Texture = "MechagnomeSpark",
    BlendMode = "ADD",
    Colors = { "Holo", "Lavender", "Amber" },
    TwinkleSpeed = 6,
    TwinkleDepth = 0.5,
    Shrink = 0.3,
  },

  Chain = { Color = "Gold", BeadColor = "GoldLight", KnotColor = "Holo" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.45 } },

  Dock = {
    Card = plating(),
    Glow = { Color = "Holo" },
  },

  Currency = {
    Bar = { Track = { Color = "Text", Alpha = 0.15 }, Fill = { Color = "Gold", Alpha = 0.85 },
      Capped = { Color = "Crimson" } },
    Hover = { Color = "Text", Alpha = 0.06 },
    Drop = { Color = "Gold", Alpha = 0.4 },
    Slot = { Color = "Text" },
    Tracker = {
      Fill = plating(),
      Edge = { Color = "Gold", Alpha = 0.45 },
    },
  },

  Settings = {
    Fill = plating(),
    Wash = false,
    Edge = { Color = "Gold", Alpha = 0.45 },
    Sidebar = { Fill = { Color = "Text", Alpha = 0.04 }, Line = { Color = "Gold", Alpha = 0.4 } },
    Brand = { IconColor = "Gold", Line = { Color = "Gold", Alpha = 0.5 } },
    Search = { IconColor = "Text" },
    Back = { IconColor = "Text" },
    Nav = {
      Indicator = { Color = "Holo" },
      SelectedFill = { Color = "Holo", Alpha = 0.12 },
      HoverFill = { Color = "Text", Alpha = 0.05 },
    },
    Header = { Close = { Color = "Text", HoverColor = "Lavender" } },
    Content = {
      Card = { Color = "Text", Alpha = 0.035 },
      Divider = { Color = "Text", Alpha = 0.13 },
      Hover = { Color = "Text", Alpha = 0.05 },
    },
    Footer = { Line = { Color = "Gold", Alpha = 0.4 } },
    Cards = {
      Fill = { Color = "Text", Alpha = 0.035 }, HoverFill = { Color = "Text", Alpha = 0.08 },
      Edge = { Color = "Text", Alpha = 0.26 }, SelectedEdge = { Color = "Holo", Alpha = 0.9 },
    },
    Categories = {
      Indicator = { Color = "Holo" },
      SelectedFill = { Color = "Holo", Alpha = 0.12 },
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
      On = { Color = "Holo", Alpha = 0.9 }, Edge = { Color = "Holo", Alpha = 0.4 },
      Knob = { Color = "Text" }, KnobOn = { Color = "White" }, Hover = { Color = "Text", Alpha = 0.06 },
    },
    Button = {
      Plain = {
        Fill = plate("MechagnomeButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plate("MechagnomeButtonPlain", "White"),
        PressedFill = plate("MechagnomeButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("MechagnomeButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plate("MechagnomeButton", "White"),
        PressedFill = plate("MechagnomeButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("MechagnomeButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plate("MechagnomeButtonDanger", "White"),
        PressedFill = plate("MechagnomeButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "StoneLight" } },
    Slider = { Fill = { Color = "Holo" }, Thumb = { Color = "Text" }, ThumbHover = { Color = "White" } },
    Dropdown = { Edge = { Color = "StoneLight" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = plating(),
      Edge = { Color = "Gold", Alpha = 0.45 },
      HoverFill = { Color = "Holo", Alpha = 0.12 },
      Check = { Color = "Holo" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Holo" }, Line = { Color = "Gold", Alpha = 0.35 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "Holo", Alpha = 0.12 },
    },
    Dialog = {
      Card = plating(),
      Edge = { Color = "Gold", Alpha = 0.45 },
    },
  },

  Vendor = {
    Highlight = { 0.35, 0.72, 1, 0.1 },
    CardFill = { 0.88, 0.92, 0.96, 0.035 },
    CardHover = { 0.88, 0.92, 0.96, 0.07 },
  },

  -- Item buttons in dark sockets in the plating: the icon cropped, a steel edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.02, 0.025, 0.03, 0.92 }, BorderColor = { 0.42, 0.46, 0.52, 0.85 }, EdgeSize = 1 },
    Highlight = { Color = { 0.35, 0.72, 1, 0.18 } },
    Pushed = { Color = { 0.35, 0.72, 1, 0.28 } },
  },
})
