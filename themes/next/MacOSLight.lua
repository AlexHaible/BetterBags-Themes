local _, ns = ...

-- MacOS - Light, for BetterBags Next: a modern desktop window in light mode. The research read (2026-11-23), as quoted:
-- of materials (Apple's Human Interface Guidelines), "A material is a visual effect that creates a sense of depth,
-- layering, and hierarchy between foreground and background elements."; "macOS provides several standard materials with
-- designated purposes, and vibrant versions of all system colors."; "Thinner materials, which are more translucent, can
-- help people retain their context". Of windows, "the key window uses color in the title bar options for closing,
-- minimizing, and zooming"; "using specular reflections and shadows to communicate the window's scale and position". Of
-- color, "Beginning in macOS 11, you can specify an accent color to customize the appearance of your app's buttons,
-- selection highlighting, and sidebar icons."; its light-mode system colours Red #FF383C, Orange #FF8D28, Yellow
-- #FFCC00, Green #34C759, Blue #0088FF. Of typography, "SF Pro is the system font in macOS."; Body 13 pt, Headline 13
-- bold, Title 3 15, Title 2 17. Of the release that brought the look (en.wikipedia.org, macOS Big Sur), it "refreshes
-- the design of the user interface, described by Apple as the biggest change since the introduction of Mac OS X"; app
-- icons "now have square shapes like iOS and iPadOS apps, and are distinctly more round". Of minimising
-- (eclecticlight.co), it reverses "the 'genie' effect"; Scale "shrinks the window uniformly as it moves down to the
-- right end of the Dock". The system font may not be shipped ("You may not embed the Apple Font in any software programs
-- or other products."). The sources give no window corner radius, the title-bar lights' own colours, size or spacing, a
-- shadow's size or opacity, any material's blur or alpha, the sidebar's light colour, the Dock's look, or the genie's
-- timing or geometry: those are this theme's own reading of the style (the lights take the system Red, Yellow and Green
-- above; the accent is the system Blue). No logo, copied app icon, wallpaper, system font or product name is drawn or
-- written anywhere; the dock's four icons are the theme's own generic shapes.
--   At rest: the bag is a light window. Its body is near-white frost, a barely-there blur of pastel colour behind it,
--     quiet behind items. Its title bar is the body's own top 28: flat light grey, a hairline at its foot, the title
--     centred in it in dark ink; three round lights at its top inner corner (the close button the red one, a dark x under
--     the pointer; yellow and green beside it, decorative); the other header buttons small grey toolbar glyphs. Thin
--     bands of the body's own colour stand outside its sides and below it, a crisp 1-pixel light-grey outline round
--     them, rounded corners; a big soft shadow under a small bag, stronger below. In the feather a light sidebar column
--     (its tabs rounded rows, the chosen one an accent pill with white text), a frosted widget card at its foot holding
--     a soft landscape of colour waves that breathe, a few pastel light orbs, faint pastel motes drifting down.
--   Opening and closing (this addon's ns.Genie, Genie.lua): a springy pop-in from a Dock launch, and the genie effect
--     sucking the window down into the Dock.
--   Text in Helvetica Neue (fonts/HelveticaNeueRoman.otf, which the classic MacOS themes ship), dark on light, a faint
--     white emboss under it; its Latin alphabets checked with a character map reader for every accented letter of the
--     eight Latin locales; other locales draw the client's font.
-- This is a light theme: the palette redefines BetterBags Default's names (Body, Text, Muted, Gold, Lavender, the
-- controls' fills...) as Papercraft does, so everything this theme leaves to Default reads dark on light. The art is
-- tools/next_macoslight.py's; ornaments are drawn for a bag whose inner side is on the left (the backpack) and
-- BetterBags mirrors them for the bank.
--
-- The frame's geometry, shared with the genie engine (window.png is the same bands as a 9-slice source, Left 12, Right
-- 12, Top 28, Bottom 12): the window is the body grown 12 on its inner and outer sides and 12 below it; its title bar is
-- the body's top 28 rows. A full bag shows the title bar, the top inner corner and the inner band (its outer side, top
-- and bottom are the screen's edges). The shadow (shadow.png, a 9-slice source whose slices are 68 pixels, the window's
-- edge 48 in from the file's sides) is drawn at half size: 24 units out from the window, its slices 34.
local ART = ns.NEXT_TEXTURES .. "MacOSLight\\"
local FONT = ns.FONTS .. "HelveticaNeueRoman.otf"
-- The locales whose alphabets Helvetica Neue covers here (Latin; each checked with a character map reader for every
-- accented letter of the eight).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

-- Dark text on light: no outline, a faint white emboss under it.
local EMBOSS = { Color = "TextShadow", X = 0, Y = -1 }

-- A role in Helvetica Neue.
local function helvetica(size, color, shadow)
  return { File = FONT, Locales = LATIN, Size = size, Color = color, Shadow = shadow == nil and EMBOSS or shadow }
end

-- A control in its art (the accent push button, the white plain button, the red one), in three pieces whatever its
-- width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- The frosted body, tiled at its own size, for every surface.
local function frost()
  return { Texture = "MacOSLightBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

-- A round title-bar light beside the close button (decorative): 16 square, its disc 12 across, as the close button's
-- icon is drawn (the 22 button at 16 / 22).
local function light(texture, x)
  return { Texture = texture, Point = "TOPINNER", Width = 16, Height = 16, X = x, Y = 6, Layer = "ARTWORK",
    SubLevel = 6 }
end

-- A soft pastel light orb in the sidebar, breathing (Pulse: an Alpha animation from its first value to its second and
-- back, BetterBags next/ornaments.lua).
local function orb(size, x, y, color, period, delay)
  return { Texture = "MacOSLightOrb", Point = "BOTTOMINNER", Width = size, Height = size, X = x, Y = y, Color = color,
    Layer = "ARTWORK", SubLevel = 1, Sizes = "Full", Motion = { Pulse = { 0.45, 0.95 }, Period = period, Delay = delay } }
end

-- The shadow under a small bag: shadow.png's slices (68 of its 256 pixels, 0.265625), drawn at half size round the
-- window (the body grown 12 on its sides and below), 24 units out; each slice reaches 10 into the window, where the art
-- is clear.
local S0, S1 = 68 / 256, 188 / 256
local function shade(spec)
  spec.Texture, spec.Color, spec.Layer, spec.SubLevel, spec.Sizes = "MacOSLightShadow", "Shadow", "BACKGROUND", 1,
    "Small"
  return spec
end

ns.RegisterNextTheme({
  Name = "MacOSLight",
  DisplayName = "MacOS - Light",
  Description = "A modern desktop window in light mode: near-white frost, a flat title bar with three round lights, a "
    .. "light sidebar and a soft shadow; the bag springs open from a Dock launch and is sucked back down into the Dock "
    .. "by a genie.",

  Palette = {
    -- BetterBags Default's names, for a light theme (as Papercraft redefines them): a near-white body, dark ink text,
    -- the accent where Default is gold and lavender.
    Body = { 0.965, 0.965, 0.970, 1 },
    Wash = { 1, 1, 1, 0 },
    Gold = { 0.0, 0.533, 1.0, 1 },
    GoldLight = { 0.80, 0.89, 1.0, 1 },
    GoldDeep = { 0.80, 0.80, 0.82, 1 },
    Lavender = { 0.0, 0.45, 0.90, 1 },
    Text = { 0.11, 0.11, 0.12, 1 },
    TextSoft = { 0.35, 0.35, 0.38, 1 },
    Muted = { 0.50, 0.50, 0.53, 1 },
    Alarm = { 0.85, 0.16, 0.18, 1 },
    SearchHint = { 0.50, 0.50, 0.53, 1 },
    -- The ornaments' shadow (tinted art: black) and the text's emboss (white, faint).
    Shadow = { 0, 0, 0, 1 },
    TextShadow = { 1, 1, 1, 0.55 },
    Tab = { 0.90, 0.905, 0.92, 1 },
    TabSelected = { 0.0, 0.533, 1.0, 1 },
    Card = { 0.965, 0.965, 0.970, 1 },
    Scrim = { 0.0, 0.0, 0.0, 0.22 },
    SearchFill = { 1, 1, 1, 1 },
    SearchFillFocus = { 1, 1, 1, 1 },
    ButtonIcon = { 0.35, 0.35, 0.38, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 0.0, 0.533, 1.0, 1 },
    Warbank = { 0.0, 0.62, 0.80, 1 },
    WarbankWash = { 0.0, 0.62, 0.80, 0.0 },
    Guild = { 0.204, 0.70, 0.35, 1 },
    GuildWash = { 0.204, 0.70, 0.35, 0.0 },
    ControlFill = { 1, 1, 1, 1 },
    ControlHover = { 0.985, 0.985, 0.99, 1 },
    ControlPressed = { 0.90, 0.90, 0.92, 1 },
    Track = { 0.84, 0.84, 0.86, 1 },
    Danger = { 1.0, 0.22, 0.235, 1 },
    Crimson = { 1.0, 0.22, 0.235, 1 },
    Emerald = { 0.204, 0.78, 0.35, 1 },
    Sidebar = { 0.90, 0.905, 0.92, 1 },
    Gain = { 0.12, 0.62, 0.28, 1 },
    Capped = { 0.85, 0.16, 0.18, 1 },
    Unaffordable = { 0.85, 0.16, 0.18, 1 },
    -- The theme's own: the window's body, the sidebar, the title bar, a 1-pixel separator, ink and its softer shades,
    -- the accent (the system Blue) and its soft tint, the three lights (the system Red, Yellow and Green), the shadow,
    -- white light, a warning, white; soft pastels behind the frost.
    Window = { 0.965, 0.965, 0.970, 1 },
    Bar = { 0.94, 0.94, 0.945, 1 },
    Hairline = { 0.80, 0.80, 0.82, 1 },
    Ink = { 0.11, 0.11, 0.12, 1 },
    InkSoft = { 0.35, 0.35, 0.38, 1 },
    Accent = { 0.0, 0.533, 1.0, 1 },
    AccentSoft = { 0.80, 0.89, 1.0, 1 },
    Red = { 1.0, 0.22, 0.235, 1 },
    Yellow = { 1.0, 0.80, 0.0, 1 },
    Green = { 0.204, 0.78, 0.35, 1 },
    Glow = { 1, 1, 1, 1 },
    White = { 1, 1, 1, 1 },
    PastelBlue = { 0.62, 0.78, 1.0, 1 },
    PastelViolet = { 0.78, 0.66, 1.0, 1 },
    PastelPeach = { 1.0, 0.76, 0.62, 1 },
    PastelPink = { 1.0, 0.66, 0.80, 1 },
  },

  Textures = {
    MacOSLightBody = ART .. "body.png",
    MacOSLightTop = ART .. "top.png",
    MacOSLightFrame = ART .. "frame.png",
    MacOSLightFrameOuter = ART .. "frame_outer.png",
    MacOSLightBase = ART .. "base.png",
    MacOSLightCornerTL = ART .. "corner_tl.png",
    MacOSLightCornerTR = ART .. "corner_tr.png",
    MacOSLightCornerBL = ART .. "corner_bl.png",
    MacOSLightCornerBR = ART .. "corner_br.png",
    MacOSLightClose = ART .. "close.png",
    MacOSLightCloseHot = ART .. "close_hot.png",
    MacOSLightYellow = ART .. "light_yellow.png",
    MacOSLightGreen = ART .. "light_green.png",
    MacOSLightToolbarHot = ART .. "toolbar_hot.png",
    MacOSLightSidebar = ART .. "sidebar.png",
    MacOSLightTab = ART .. "tab.png",
    MacOSLightTabSelected = ART .. "tab_selected.png",
    MacOSLightButton = ART .. "button.png",
    MacOSLightButtonPlain = ART .. "button_plain.png",
    MacOSLightButtonDanger = ART .. "button_danger.png",
    MacOSLightEdge = ART .. "edge.png",
    MacOSLightLine = ART .. "line.png",
    MacOSLightCard = ART .. "card.png",
    MacOSLightCardWaves = ART .. "card_waves.png",
    MacOSLightOrb = ART .. "orb.png",
    -- The genie engine's art (opening and closing); MacOSLightClose, MacOSLightYellow and MacOSLightGreen above are the
    -- lights it pops in.
    MacOSLightWindow = ART .. "window.png",
    MacOSLightShadow = ART .. "shadow.png",
    MacOSLightDock = ART .. "dock.png",
    MacOSLightIcon = ART .. "icon.png",
    MacOSLightDot = ART .. "dot.png",
    MacOSLightGlow = ART .. "glow.png",
    MacOSLightSparkle = ART .. "sparkle.png",
    MacOSLightMote = ART .. "mote.png",
  },

  FontShadow = EMBOSS,
  Fonts = {
    Title = helvetica(15, "Ink"),
    Section = helvetica(14, "Ink"),
    SectionRecent = helvetica(14, "Accent"),
    SectionFree = helvetica(13, "Muted"),
    Count = { Color = "Muted", Shadow = false },
    Tab = helvetica(13, "InkSoft"),
    TabSelected = helvetica(13, "White", false),
    Footer = { Color = "InkSoft", Shadow = false },
    Empty = helvetica(16, "Muted"),
    DragHint = { Color = "Ink", Shadow = EMBOSS },
    ConfirmTitle = helvetica(17, "Ink"),
    ConfirmWarning = { Color = "Alarm" },
    ConfirmHint = { Color = "InkSoft" },
    Search = { Color = "SearchHint", Shadow = false },
    SearchText = { Color = "Ink", Shadow = false },
    Price = { Color = "Ink", Shadow = EMBOSS },
    PriceUnaffordable = { Color = "Alarm", Shadow = EMBOSS },
    VendorName = { Color = "Ink", Shadow = false },
    -- The numbers over item icons, on their icons: white with a dark shadow, as the client's own.
    Stack = { Shadow = { Color = "Black", X = 1, Y = -1 } },
    ControlText = { Color = "Ink" },
    ControlMuted = { Color = "Muted" },
    ControlHelp = { Color = "Muted" },
    Button = { Color = "Ink", Shadow = false },
    ButtonPrimary = { Color = "White", Shadow = false },
    ButtonDanger = { Color = "White", Shadow = false },
    Link = { Color = "Accent" },
    LinkHover = { Color = "Lavender" },
    MenuItem = { Color = "Ink" },
    MenuItemSelected = { Color = "Accent" },
    DialogTitle = helvetica(17, "Ink"),
    DialogText = { Color = "InkSoft" },
    TopTab = helvetica(13, "Muted", false),
    TopTabHover = helvetica(13, "InkSoft", false),
    TopTabSelected = helvetica(13, "Ink", false),
    SettingsBrand = helvetica(20, "Ink"),
    SettingsNavGroup = helvetica(11, "Muted", false),
    SettingsNav = { Color = "InkSoft", Shadow = false },
    SettingsNavHover = { Color = "Ink", Shadow = false },
    SettingsNavSelected = { Color = "White", Shadow = false },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = helvetica(22, "Ink"),
    SettingsDescription = { Color = "InkSoft" },
    SettingsSection = helvetica(12, "Accent", false),
    SettingsSectionNote = { Color = "Muted" },
    SettingsLabel = { Color = "Ink" },
    SettingsText = { Color = "InkSoft" },
    SettingsLink = { Color = "Accent" },
    CurrencyCapped = { Color = "Capped", Shadow = false },
    CurrencyNone = { Color = "Muted" },
    CurrencyName = { Color = "Ink" },
    CurrencyGain = { Color = "Gain", Shadow = false },
    CurrencyLoss = { Color = "Muted", Shadow = false },
    CurrencyMore = { Color = "InkSoft" },
  },

  Layout = {
    -- The title and the header's buttons sit in the title bar (the body's top 28): the title 7 down, the buttons 3
    -- down (22 tall); the title's row starts past the three lights (Pad 18 and 58: 76 in), and the title is centred in
    -- what the buttons leave (Header.Title.Justify). The search field and the content follow close under it. The tabs
    -- are sidebar rows, at most 92 wide, so they stay on the sidebar.
    TitleTop = 7,
    TitleInset = 58,
    HeaderButtonTop = 3,
    SearchTop = 40,
    SearchHeight = 24,
    ContentTop = 80,
    TabHeight = 28,
    TabSpacing = 6,
    TabMinWidth = 76,
    TabMaxWidth = 92,
    TabHover = 3,
  },

  Motion = {
    -- The genie engine overlays the panel, so the plain slide under it is quick; sections settle into place softly.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.4, Stagger = 0.035 },
    Ease = { Cascade = "outCubic" },
    Rise = 10,
  },

  Panel = {
    Fill = frost(),
    Feather = false,
    Wash = false,
    Edge = false,
    DropGlow = { Color = "Accent", Alpha = 0.18, BlendMode = "BLEND" },
    Ornaments = {
      -- A full bag: the light sidebar beside the window in the feather (96 wide: 16 of soft shadow on the world, then
      -- the sidebar's 80 up to the window's inner band), the whole height.
      { Texture = "MacOSLightSidebar", Point = "INNER", Width = 96, X = -108, Color = "White", Layer = "BACKGROUND",
        SubLevel = 2, Sizes = "Full" },
      -- Both sizes: the title bar over the body's top 28; the inner band outside the body's inner side from the title
      -- bar down, the window's rounded corner beside the title bar; the yellow and green lights beside the close
      -- button (pinned at the top inner corner, Header.Buttons.Pinned: the lights' middles 20, 40 and 60 in, 14 down).
      { Texture = "MacOSLightTop", Point = "TOP", Height = 28, Tile = 128, SubLevel = 3 },
      { Texture = "MacOSLightFrame", Point = "INNER", Width = 12, Tile = 128, X = -12, Start = 28, SubLevel = 3 },
      { Texture = "MacOSLightCornerTL", Point = "TOPINNER", Width = 12, Height = 28, X = -12, SubLevel = 3 },
      light("MacOSLightYellow", 32),
      light("MacOSLightGreen", 52),
      -- In the sidebar (a full bag): a frosted widget card at its foot (its art 80 square: the card 72 across, 4 of
      -- margin for its shadow; 92 to 12 out, 16 to 96 up), its landscape of colour waves breathing over it; three
      -- pastel light orbs above it, breathing out of step.
      { Texture = "MacOSLightCard", Point = "BOTTOMINNER", Width = 80, Height = 80, X = -92, Y = -16, Color = "White",
        Layer = "ARTWORK", SubLevel = 2, Sizes = "Full" },
      { Texture = "MacOSLightCardWaves", Point = "BOTTOMINNER", Width = 80, Height = 80, X = -92, Y = -16,
        Color = "White", Layer = "ARTWORK", SubLevel = 3, Sizes = "Full", Motion = { Pulse = { 0.1, 0.6 }, Period = 7 } },
      orb(40, -90, -150, "PastelBlue", 6.5, 0),
      orb(28, -50, -196, "PastelPink", 5.5, 2),
      orb(20, -78, -232, "PastelViolet", 7.5, 4),
      -- A small bag: the bands outside its outer side and under its bottom, its other three rounded corners (the top
      -- one beside the title bar, 12 x 28; the bottom two 12 x 12).
      { Texture = "MacOSLightFrameOuter", Point = "OUTER", Width = 12, Tile = 128, X = -12, Start = 28, SubLevel = 3,
        Sizes = "Small" },
      { Texture = "MacOSLightBase", Point = "BOTTOM", Height = 12, Tile = 128, Y = 12, SubLevel = 3, Sizes = "Small" },
      { Texture = "MacOSLightCornerTR", Point = "TOPOUTER", Width = 12, Height = 28, X = -12, SubLevel = 3,
        Sizes = "Small" },
      { Texture = "MacOSLightCornerBL", Point = "BOTTOMINNER", Width = 12, Height = 12, X = -12, Y = 12, SubLevel = 3,
        Sizes = "Small" },
      { Texture = "MacOSLightCornerBR", Point = "BOTTOMOUTER", Width = 12, Height = 12, X = -12, Y = 12, SubLevel = 3,
        Sizes = "Small" },
      -- A small bag's big soft shadow under everything: its four corners (34 square, 36 out to the sides, 24 above or
      -- 36 below the body), its sides between them (34 wide), its top and bottom (34 tall).
      shade({ Point = "TOPINNER", Width = 34, Height = 34, X = -36, Y = -24, TexCoords = { 0, S0, 0, S0 } }),
      shade({ Point = "TOPOUTER", Width = 34, Height = 34, X = -36, Y = -24, TexCoords = { S1, 1, 0, S0 } }),
      shade({ Point = "BOTTOMINNER", Width = 34, Height = 34, X = -36, Y = 36, TexCoords = { 0, S0, S1, 1 } }),
      shade({ Point = "BOTTOMOUTER", Width = 34, Height = 34, X = -36, Y = 36, TexCoords = { S1, 1, S1, 1 } }),
      shade({ Point = "INNER", Width = 34, X = -36, Start = 10, End = -2, TexCoords = { 0, S0, S0, S1 } }),
      shade({ Point = "OUTER", Width = 34, X = -36, Start = 10, End = -2, TexCoords = { S1, 1, S0, S1 } }),
      shade({ Point = "TOP", Height = 34, Y = -24, Start = -2, End = -2, TexCoords = { S0, S1, 0, S0 } }),
      shade({ Point = "BOTTOM", Height = 34, Y = 36, Start = -2, End = -2, TexCoords = { S0, S1, S1, 1 } }),
    },
    -- A few very faint pastel motes drifting slowly down the sidebar (BetterBags' NextSnow: flakes only fall).
    -- Appearance > Animation > Snow, Leaves and Stars turns them off.
    Snow = {
      Flakes = {
        { Where = "Feather", Texture = "MacOSLightMote", Count = 5, Size = { 3, 7 }, Fall = { 3, 6 }, Drift = 2,
          Wobble = { 4, 0.25 }, Alpha = { 0.25, 0.5 }, Colors = { "PastelBlue", "PastelViolet", "PastelPeach" },
          BlendMode = "BLEND" },
      },
    },
    -- Opening (a springy pop-in from a Dock launch) and closing (the genie, down into the Dock): this addon's Genie,
    -- themes/next/Genie.lua.
    Genie = {
      Open = {
        Reveal = { 0.72, 0.88 }, Away = { 0.88, 1.06 }, Margin = 120,
        Dock = { Texture = "MacOSLightDock", Icons = "MacOSLightIcon", Dot = "MacOSLightDot", Color = "White",
          Height = 72, Icon = 44, Count = 4, App = 2, Time = { 0, 0.22 } },
        Launch = { Time = { 0.12, 0.5 }, Hops = 2 },
        Pop = { Time = { 0.3, 0.72 }, From = 0.86 },
        Window = { Texture = "MacOSLightBody", Color = "White", Tile = 256, Cell = 128 },
        Chrome = {
          Texture = "MacOSLightWindow", Color = "White", Slice = { 12, 12, 28, 12 }, Canvas = 256,
          Full = { Inner = { Out = 12, Width = 12 }, Top = { Out = 0, Width = 28 } },
          Small = { Inner = { Out = 12, Width = 12 }, Outer = { Out = 12, Width = 12 }, Top = { Out = 0, Width = 28 },
            Bottom = { Out = 12, Width = 12 } },
        },
        Shadow = { Texture = "MacOSLightShadow", Color = "White", Spread = 24, Edge = 48, Sizes = "Small" },
        Lights = { Textures = { "MacOSLightClose", "MacOSLightYellow", "MacOSLightGreen" }, Color = "White",
          Size = 16, Step = 20, X = 20, Y = 14, Time = { 0.42, 0.86 } },
        Sparkles = { Texture = "MacOSLightSparkle", Color = "White", Alpha = 0.9, Count = 2, Size = 22,
          Life = { 0.26, 0.34 }, Time = { 0.72, 0.84 } },
      },
      Close = {
        Hide = 0.27, Vanish = { 0.12, 0.27 }, Margin = 160,
        Sheet = { Texture = "MacOSLightBody", Color = "White", Tile = 256, Columns = 3, Rows = 13, In = { 0, 0.12 } },
        Chrome = {
          Texture = "MacOSLightWindow", Color = "White", Slice = { 12, 12, 28, 12 }, Canvas = 256,
          Full = { Inner = { Out = 12, Width = 12 }, Top = { Out = 0, Width = 28 } },
          Small = { Inner = { Out = 12, Width = 12 }, Outer = { Out = 12, Width = 12 }, Top = { Out = 0, Width = 28 },
            Bottom = { Out = 12, Width = 12 } },
        },
        Shadow = { Texture = "MacOSLightShadow", Color = "White", Spread = 24, Edge = 48, Sizes = "Small" },
        Lights = { Textures = { "MacOSLightClose", "MacOSLightYellow", "MacOSLightGreen" }, Color = "White",
          Size = 16, Step = 20, X = 20, Y = 14 },
        Dock = { Texture = "MacOSLightDock", Icons = "MacOSLightIcon", Dot = "MacOSLightDot", Color = "White",
          Height = 72, Icon = 44, Count = 4, App = 2, Time = { 0, 0.25 } },
        Genie = { Bend = { 0.27, 0.55 }, Suck = { 0.45, 1.0 }, Shade = 0.25 },
        Slot = { Time = { 1.0, 1.22 }, Hop = 10 },
        Fade = { Time = { 1.22, 1.5 } },
      },
    },
  },

  Header = {
    Title = { Justify = "CENTER" },
    TitleGlow = false,
    Ribbon = false,
    Spark = false,
    Cloud = false,
    -- The close button pinned at the title bar's top inner corner (its 22 button 9 in and 3 down: the red light's
    -- middle 20 in, 14 down), the row of the other buttons from the outer side 14 in (RowStart: the pinned close then
    -- takes no room from the title's other side, BetterBags next/panel.lua headerRoom). The close is the red light (its
    -- art 64 square, the disc 48 across, drawn at 16 / 22 of the button: 12 across), a dark x over it under the
    -- pointer; every other button the theme's grey glyph, a soft rounded grey plate over it under the pointer. Read in
    -- BetterBags next/panel.lua (pinnedOf, pinnedRoom, headerRoom; SetHeaderIcon: an icon is HeaderButton x
    -- Buttons.Scale x its own Scale, centred, its Highlight drawn over it in its BlendMode).
    Buttons = { Color = "InkSoft", HoverColor = "Ink", ArtColor = "White", ArtHoverColor = "White", RowStart = 14,
      Pinned = { closeButton = { Point = "TOPINNER", X = 9, Y = -3 } },
      Icons = {
        closeButton = { Texture = "MacOSLightClose", Glyph = false, Scale = 16 / 22,
          Highlight = { Texture = "MacOSLightCloseHot", BlendMode = "BLEND", Alpha = 1 } },
        settingsButton = { Highlight = { Texture = "MacOSLightToolbarHot", BlendMode = "BLEND", Alpha = 1 } },
        sortButton = { Highlight = { Texture = "MacOSLightToolbarHot", BlendMode = "BLEND", Alpha = 1 } },
        bagsButton = { Highlight = { Texture = "MacOSLightToolbarHot", BlendMode = "BLEND", Alpha = 1 } },
        sizeButtonFull = { Highlight = { Texture = "MacOSLightToolbarHot", BlendMode = "BLEND", Alpha = 1 } },
        sizeButtonSmall = { Highlight = { Texture = "MacOSLightToolbarHot", BlendMode = "BLEND", Alpha = 1 } },
      } },
  },

  -- A white field with a hairline (the search box's fill is drawn stretched, so its corners stay square).
  Search = {
    Fill = { Color = "SearchFill" },
    FocusFill = { Color = "SearchFillFocus" },
    Edge = { Color = "Hairline", Size = 1, Idle = 1, Hover = 1, Focus = 1 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "Accent" },
  },

  Sections = {
    Line = { Color = "Hairline", From = 1, To = 0.2, Size = 1 },
    Highlight = { Color = "Accent", From = 0.07, To = 0 },
  },

  -- Sidebar rows: light grey, rounded where they stick out; the chosen one an accent pill with white text.
  Tabs = {
    Fill = { Texture = "MacOSLightTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "MacOSLightTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Accent", BlendMode = "BLEND", Drop = 0.25, Pulse = 0.5 },
  },

  Footer = {
    Line = { Color = "Hairline", Inner = 1, Outer = 0.3, Size = 1 },
  },

  -- Soft twinkles, blended (light on light would vanish if added): the accent and the pastels.
  Sparkles = {
    Texture = "MacOSLightSparkle",
    BlendMode = "BLEND",
    Colors = { "Accent", "PastelBlue", "PastelViolet", "PastelPink" },
    TwinkleSpeed = 3,
    TwinkleDepth = 0.5,
    Shrink = 0.3,
    Cloud = false,
    Ribbon = false,
  },

  Chain = { Color = "Accent", BeadColor = "White", KnotColor = "Accent" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.25 } },

  Dock = {
    Card = frost(),
    Glow = { Color = "Accent" },
  },

  Currency = {
    Bar = { Track = { Color = "Ink", Alpha = 0.10 }, Fill = { Color = "Accent", Alpha = 0.9 },
      Capped = { Color = "Danger" } },
    Hover = { Color = "Ink", Alpha = 0.05 },
    Drop = { Color = "Accent", Alpha = 0.3 },
    Slot = { Color = "InkSoft" },
    Tracker = {
      Fill = frost(),
      Edge = { Color = "Hairline", Alpha = 1 },
    },
  },

  -- The settings window as a light window: a frosted page, a light grey sidebar, the chosen page an accent pill.
  Settings = {
    Fill = frost(),
    Wash = false,
    Edge = { Color = "Hairline", Alpha = 1 },
    Sidebar = { Fill = { Color = "Sidebar", Alpha = 1 }, Line = { Color = "Hairline", Alpha = 1 } },
    Brand = { IconColor = "Accent", Line = { Color = "Hairline", Alpha = 1 } },
    Search = { IconColor = "InkSoft" },
    Back = { IconColor = "InkSoft" },
    Nav = {
      Indicator = false,
      SelectedFill = { Color = "Accent", Alpha = 1 },
      HoverFill = { Color = "Ink", Alpha = 0.06 },
    },
    Header = { Close = { Color = "InkSoft", HoverColor = "Red" } },
    Content = {
      Card = { Color = "White", Alpha = 0.7 },
      Divider = { Color = "Hairline", Alpha = 1 },
      Hover = { Color = "Ink", Alpha = 0.04 },
    },
    Footer = { Line = { Color = "Hairline", Alpha = 1 } },
    Cards = {
      Fill = { Color = "White", Alpha = 0.7 }, HoverFill = { Color = "White", Alpha = 1 },
      Edge = { Color = "Hairline", Alpha = 1 }, SelectedEdge = { Color = "Accent", Alpha = 1 },
    },
    Categories = {
      Indicator = false,
      SelectedFill = { Color = "AccentSoft", Alpha = 1 },
      HoverFill = { Color = "Ink", Alpha = 0.05 },
    },
    BagCategories = {
      Fill = { Color = "White", Alpha = 0.6 },
      HoverFill = { Color = "Ink", Alpha = 0.05 },
    },
  },

  Controls = {
    ScrollBar = {
      Track = { Color = "Ink", Alpha = 0.05 }, Thumb = { Color = "InkSoft", Alpha = 0.4 },
      ThumbHover = { Color = "InkSoft", Alpha = 0.6 }, ThumbDrag = { Color = "Ink", Alpha = 0.7 },
    },
    -- A round switch: an accent track when on, a white knob with a soft shadow.
    Toggle = {
      Style = "Round", Width = 32, Height = 18, TrackHeight = 18, KnobSize = 14,
      KnobShadow = { Texture = "Glow", Color = "Black", Alpha = 0.3, Spread = 2 },
      Off = { Color = "Track" }, On = { Color = "Accent", Alpha = 1 },
      Knob = { Color = "White" }, KnobOn = { Color = "White" }, Hover = { Color = "Ink", Alpha = 0.06 },
    },
    -- Every art spec sets its Alpha (themes merge with Default key by key; Default's Primary and Danger fills are faint
    -- colours).
    Button = {
      Plain = {
        Fill = plate("MacOSLightButtonPlain", { 0.99, 0.99, 0.99, 1 }),
        HoverFill = plate("MacOSLightButtonPlain", "White"),
        PressedFill = plate("MacOSLightButtonPlain", { 0.90, 0.90, 0.92, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("MacOSLightButton", { 0.96, 0.96, 0.96, 1 }), HoverFill = plate("MacOSLightButton", "White"),
        PressedFill = plate("MacOSLightButton", { 0.82, 0.82, 0.82, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("MacOSLightButtonDanger", { 0.96, 0.96, 0.96, 1 }),
        HoverFill = plate("MacOSLightButtonDanger", "White"),
        PressedFill = plate("MacOSLightButtonDanger", { 0.82, 0.82, 0.82, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "Hairline" } },
    Slider = { Fill = { Color = "Accent" }, Thumb = { Color = "Accent" }, ThumbHover = { Color = "Lavender" } },
    Dropdown = { Edge = { Color = "Hairline" }, Chevron = { Color = "InkSoft" } },
    Menu = {
      Fill = frost(),
      Edge = { Color = "Hairline", Alpha = 1 },
      HoverFill = { Color = "AccentSoft", Alpha = 1 },
      Check = { Color = "Accent" },
    },
    Swatch = { Edge = { Color = "Hairline", Alpha = 1 }, HoverEdge = { Color = "InkSoft", Alpha = 1 } },
    TopTabs = { Indicator = { Color = "Accent" }, Line = { Color = "Hairline", Alpha = 1 } },
    ItemGrid = {
      CommonEdge = { Color = "Hairline", Alpha = 1 },
      Hover = { Color = "Accent", Alpha = 0.12 },
    },
    Dialog = {
      Card = frost(),
      Edge = { Color = "Hairline", Alpha = 1 },
    },
  },

  Vendor = {
    Highlight = { 0.0, 0.533, 1.0, 0.12 },
    CardFill = { 0.11, 0.11, 0.12, 0.03 },
    CardHover = { 0.11, 0.11, 0.12, 0.06 },
  },

  -- Item buttons as light cells: the icon cropped, a hairline edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.92, 0.92, 0.935, 1 }, BorderColor = { 0.78, 0.78, 0.80, 1 }, EdgeSize = 1 },
    Highlight = { Color = { 0.0, 0.533, 1.0, 0.16 } },
    Pushed = { Color = { 0.11, 0.11, 0.12, 0.16 } },
  },
})
