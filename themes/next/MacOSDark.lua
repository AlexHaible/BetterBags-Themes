local _, ns = ...

-- MacOS - Dark, for BetterBags Next: a modern desktop window in dark mode, the dark sibling of MacOS - Light
-- (themes/next/MacOSLight.lua), on the same window, chrome, traffic-light and Dock geometry. The research read
-- (2026-11-23), as quoted: of dark mode (Apple's Human Interface Guidelines), "Dark Mode is a systemwide appearance
-- setting that uses a dark color palette to provide a comfortable viewing experience tailored for low-light
-- environments."; "The color palette in Dark Mode includes dimmer background colors and brighter foreground colors.";
-- "these colors aren't necessarily inversions of their light counterparts"; "The system uses vibrancy and increased
-- contrast to maintain the legibility of text on darker backgrounds."; of contrast, "no lower than 4.5:1 ... strive for a
-- contrast ratio of 7:1"; the separator is "The color for thin borders or divider lines that allows some underlying
-- content to be visible."; with the graphite accent "macOS causes window backgrounds to pick up color from the current
-- desktop picture ... desktop tinting". Of color, "Liquid Glass appears more opaque in larger elements like sidebars to
-- preserve legibility over complex backgrounds"; of sidebars, "sidebars can float above content in the Liquid Glass
-- layer." Of Mission Control (en.wikipedia.org), it "Shows all open and unhidden windows, and all virtual desktops,
-- shrinking their appearance so they all fit on a single screen."; later "the linen-texture background in Mission
-- Control has been changed into a dark-grey background", then "replaced with a translucent background, lightly showing
-- the desktop's background". The sources give no dark-mode colour value (their dark swatches are images, not read), no
-- window, sidebar, separator or label colour, no border thickness or opacity, corner radius or shadow, and nothing of
-- Mission Control's easing, timing, scales or layout: the graphite palette, the faint white inner border, the open
-- (the window fading up out of a dark blur in a Mission Control spread) and the close's glow trail are this theme's own
-- reading. The traffic lights and the accent start from MacOS - Light's (the guidelines' light-mode Red #FF383C, Yellow
-- #FFCC00, Green #34C759, Blue #0088FF), adjusted by eye for a dark window: no dark-mode value was read. Body text keeps
-- at least 7:1 on the body (Text about 13.8:1, TextSoft about 7.9:1 on Window). No logo, copied app icon, wallpaper,
-- system font or product name is drawn or written anywhere; the Dock's four icons and the widget's night landscape are
-- the theme's own generic shapes.
--   At rest: the bag is a dark window. Its body is deep graphite, a barely-there blur of deep colour (indigo, plum, teal)
--     glowing through it, quiet behind items. Its title bar is the body's own top 28: elevated graphite, a dark separator
--     at its foot, the title centred in it in light text; three round lights at its top inner corner (the close button
--     the red one, a dark x under the pointer; yellow and green beside it, decorative); the other header buttons light
--     grey toolbar glyphs, a faint light plate under the pointer. Thin bands of the body's own colour stand outside its
--     sides and below it, with the dark-mode double edge round them (a near-black 1-pixel outline, a faint white 1-pixel
--     line inside it) and rounded corners; a deeper soft shadow under a small bag. In the feather a translucent dark
--     sidebar column (its tabs rounded rows, the chosen one an accent pill with white text), a dark frosted widget card at
--     its foot holding a night landscape of soft colour waves under a few stars and a pale moon, its crests glowing as
--     they breathe, three dim accent-coloured orbs, a few very faint cool motes drifting down.
--   Opening and closing (this addon's engines, ns.Expose and ns.Genie): the window fades up out of a dark blur as a
--     Mission Control spread sets it in place, and the genie pulls it down into a dark Dock with a faint glow trail.
--   Text in Helvetica Neue (fonts/HelveticaNeueRoman.otf, as MacOS - Light), light on dark with a soft dark shadow;
--     the eight Latin locales; other locales draw the client's font.
-- This is a dark theme: the palette redefines BetterBags Default's names (Body, Text, Muted, Gold, Lavender, the
-- controls' fills...) for light text on a graphite body. The art is tools/next_macosdark.py's; ornaments are drawn for a
-- bag whose inner side is on the left (the backpack) and BetterBags mirrors them for the bank.
--
-- The frame's geometry is MacOS - Light's (window.png is the same bands as a 9-slice source, Left 12, Right 12, Top 28,
-- Bottom 12): the window is the body grown 12 on its inner and outer sides and 12 below it; its title bar is the body's
-- top 28 rows. A full bag shows the title bar, the top inner corner and the inner band. The shadow (shadow.png, a 9-slice
-- source whose slices are 68 pixels, the window's edge 48 in from the file's sides) is drawn at half size: 24 units out
-- from the window, its slices 34.
local ART = ns.NEXT_TEXTURES .. "MacOSDark\\"
local FONT = ns.FONTS .. "HelveticaNeueRoman.otf"
-- The locales whose alphabets Helvetica Neue covers here (Latin; checked for MacOS - Light).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

-- Light text on dark: no outline, a soft dark shadow under it.
local SOFT_SHADOW = { Color = "TextShadow", X = 1, Y = -1 }

-- A role in Helvetica Neue.
local function helvetica(size, color, shadow)
  return { File = FONT, Locales = LATIN, Size = size, Color = color, Shadow = shadow == nil and SOFT_SHADOW or shadow }
end

-- A control in its art (the accent push button, the graphite plain button, the red one), in three pieces whatever its
-- width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- The graphite body, tiled at its own size, for every surface.
local function graphite()
  return { Texture = "MacOSDarkBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

-- A round title-bar light beside the close button (decorative): 16 square, its disc 12 across, as the close button's
-- icon is drawn (the 22 button at 16 / 22).
local function light(texture, x)
  return { Texture = texture, Point = "TOPINNER", Width = 16, Height = 16, X = x, Y = 6, Layer = "ARTWORK",
    SubLevel = 6 }
end

-- A dim accent-coloured light orb in the sidebar, added as light, breathing (Pulse: an Alpha animation from its first
-- value to its second and back, BetterBags next/ornaments.lua).
local function orb(size, x, y, color, period, delay)
  return { Texture = "MacOSDarkOrb", Point = "BOTTOMINNER", Width = size, Height = size, X = x, Y = y, Color = color,
    BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 1, Sizes = "Full",
    Motion = { Pulse = { 0.25, 0.6 }, Period = period, Delay = delay } }
end

-- The shadow under a small bag: shadow.png's slices (68 of its 256 pixels, 0.265625), drawn at half size round the
-- window (the body grown 12 on its sides and below), 24 units out; each slice reaches 10 into the window, where the art
-- is clear.
local S0, S1 = 68 / 256, 188 / 256
local function shade(spec)
  spec.Texture, spec.Color, spec.Layer, spec.SubLevel, spec.Sizes = "MacOSDarkShadow", "Shadow", "BACKGROUND", 1,
    "Small"
  return spec
end

ns.RegisterNextTheme({
  Name = "MacOSDark",
  DisplayName = "MacOS - Dark",
  Description = "A modern desktop window in dark mode: deep graphite, a title bar with three round lights, a faint "
    .. "inner border, a translucent dark sidebar and a deep shadow; the bag fades up out of a dark blur as a spread of "
    .. "windows sets it in place, and a genie pulls it down into a dark Dock with a faint glow trail.",

  Palette = {
    -- BetterBags Default's names, for a dark theme: a graphite body, light text, the accent where Default is gold and
    -- lavender (a lighter accent for text, so it reads on the body).
    Body = { 0.118, 0.118, 0.125, 1 },
    Wash = { 1, 1, 1, 0 },
    Gold = { 0.38, 0.68, 1.0, 1 },
    GoldLight = { 0.62, 0.80, 1.0, 1 },
    GoldDeep = { 0.26, 0.26, 0.28, 1 },
    Lavender = { 0.56, 0.78, 1.0, 1 },
    Text = { 0.92, 0.92, 0.94, 1 },
    TextSoft = { 0.70, 0.70, 0.73, 1 },
    Muted = { 0.55, 0.55, 0.58, 1 },
    Alarm = { 1.0, 0.42, 0.40, 1 },
    SearchHint = { 0.55, 0.55, 0.58, 1 },
    -- The ornaments' shadow (tinted art: black) and the text's soft shadow.
    Shadow = { 0, 0, 0, 1 },
    TextShadow = { 0, 0, 0, 0.6 },
    Tab = { 0.16, 0.16, 0.17, 1 },
    TabSelected = { 0.04, 0.52, 1.0, 1 },
    Card = { 0.118, 0.118, 0.125, 1 },
    Scrim = { 0.0, 0.0, 0.0, 0.45 },
    SearchFill = { 0.07, 0.07, 0.075, 1 },
    SearchFillFocus = { 0.05, 0.05, 0.055, 1 },
    ButtonIcon = { 0.70, 0.70, 0.73, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 0.04, 0.52, 1.0, 1 },
    Warbank = { 0.20, 0.74, 0.86, 1 },
    WarbankWash = { 0.20, 0.74, 0.86, 0.0 },
    Guild = { 0.30, 0.80, 0.45, 1 },
    GuildWash = { 0.30, 0.80, 0.45, 0.0 },
    ControlFill = { 0.07, 0.07, 0.075, 1 },
    ControlHover = { 0.10, 0.10, 0.105, 1 },
    ControlPressed = { 0.04, 0.04, 0.045, 1 },
    Track = { 0.30, 0.30, 0.32, 1 },
    Danger = { 0.96, 0.24, 0.25, 1 },
    Crimson = { 0.96, 0.24, 0.25, 1 },
    Emerald = { 0.19, 0.74, 0.33, 1 },
    Sidebar = { 0.16, 0.16, 0.17, 1 },
    Gain = { 0.30, 0.82, 0.45, 1 },
    Capped = { 1.0, 0.42, 0.40, 1 },
    Unaffordable = { 1.0, 0.42, 0.40, 1 },
    -- The theme's own: the window's body, the sidebar, the title bar, the near-black outer edge, the faint white inner
    -- border, a divider, the accent (MacOS - Light's Blue, adjusted for dark) and its soft tint and the lighter accent
    -- for text, the three lights (Light's Red, Yellow and Green, adjusted for dark), white light, a warning, white; the
    -- orbs' dim accent colours and the motes' cool white.
    Window = { 0.118, 0.118, 0.125, 1 },
    Bar = { 0.17, 0.17, 0.18, 1 },
    Hairline = { 0.0, 0.0, 0.0, 1 },
    Inner = { 1, 1, 1, 0.12 },
    Separator = { 0.26, 0.26, 0.28, 1 },
    Accent = { 0.04, 0.52, 1.0, 1 },
    AccentSoft = { 0.10, 0.26, 0.48, 1 },
    AccentText = { 0.38, 0.68, 1.0, 1 },
    Red = { 0.96, 0.24, 0.25, 1 },
    Yellow = { 0.96, 0.76, 0.05, 1 },
    Green = { 0.19, 0.74, 0.33, 1 },
    Glow = { 1, 1, 1, 1 },
    White = { 1, 1, 1, 1 },
    OrbBlue = { 0.20, 0.45, 0.95, 1 },
    OrbViolet = { 0.45, 0.32, 0.90, 1 },
    OrbPlum = { 0.65, 0.28, 0.62, 1 },
    Snow = { 0.70, 0.80, 1.0, 1 },
  },

  Textures = {
    MacOSDarkBody = ART .. "body.png",
    MacOSDarkTop = ART .. "top.png",
    MacOSDarkFrame = ART .. "frame.png",
    MacOSDarkFrameOuter = ART .. "frame_outer.png",
    MacOSDarkBase = ART .. "base.png",
    MacOSDarkCornerTL = ART .. "corner_tl.png",
    MacOSDarkCornerTR = ART .. "corner_tr.png",
    MacOSDarkCornerBL = ART .. "corner_bl.png",
    MacOSDarkCornerBR = ART .. "corner_br.png",
    MacOSDarkClose = ART .. "close.png",
    MacOSDarkCloseHot = ART .. "close_hot.png",
    MacOSDarkYellow = ART .. "light_yellow.png",
    MacOSDarkGreen = ART .. "light_green.png",
    MacOSDarkToolbarHot = ART .. "toolbar_hot.png",
    MacOSDarkSidebar = ART .. "sidebar.png",
    MacOSDarkTab = ART .. "tab.png",
    MacOSDarkTabSelected = ART .. "tab_selected.png",
    MacOSDarkButton = ART .. "button.png",
    MacOSDarkButtonPlain = ART .. "button_plain.png",
    MacOSDarkButtonDanger = ART .. "button_danger.png",
    MacOSDarkEdge = ART .. "edge.png",
    MacOSDarkLine = ART .. "line.png",
    MacOSDarkCard = ART .. "card.png",
    MacOSDarkCardWaves = ART .. "card_waves.png",
    MacOSDarkOrb = ART .. "orb.png",
    -- The engines' art (opening and closing); MacOSDarkBody, MacOSDarkClose, MacOSDarkYellow and MacOSDarkGreen above
    -- are drawn by them too.
    MacOSDarkWindow = ART .. "window.png",
    MacOSDarkShadow = ART .. "shadow.png",
    MacOSDarkDock = ART .. "dock.png",
    MacOSDarkIcon = ART .. "icon.png",
    MacOSDarkDot = ART .. "dot.png",
    MacOSDarkGlow = ART .. "glow.png",
    MacOSDarkSparkle = ART .. "sparkle.png",
    MacOSDarkMote = ART .. "mote.png",
    MacOSDarkBlur = ART .. "blur.png",
    MacOSDarkVeil = ART .. "veil.png",
    MacOSDarkGhost = ART .. "ghost.png",
    MacOSDarkTrail = ART .. "trail.png",
  },

  FontShadow = SOFT_SHADOW,
  Fonts = {
    Title = helvetica(15, "Text"),
    Section = helvetica(14, "Text"),
    SectionRecent = helvetica(14, "AccentText"),
    SectionFree = helvetica(13, "Muted"),
    Count = { Color = "Muted", Shadow = false },
    Tab = helvetica(13, "TextSoft"),
    TabSelected = helvetica(13, "White", false),
    Footer = { Color = "TextSoft", Shadow = false },
    Empty = helvetica(16, "Muted"),
    DragHint = { Color = "Text", Shadow = SOFT_SHADOW },
    ConfirmTitle = helvetica(17, "Text"),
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
    ButtonPrimary = { Color = "White", Shadow = false },
    ButtonDanger = { Color = "White", Shadow = false },
    Link = { Color = "AccentText" },
    LinkHover = { Color = "Lavender" },
    MenuItem = { Color = "Text" },
    MenuItemSelected = { Color = "AccentText" },
    DialogTitle = helvetica(17, "Text"),
    DialogText = { Color = "TextSoft" },
    TopTab = helvetica(13, "Muted", false),
    TopTabHover = helvetica(13, "TextSoft", false),
    TopTabSelected = helvetica(13, "Text", false),
    SettingsBrand = helvetica(20, "Text"),
    SettingsNavGroup = helvetica(11, "Muted", false),
    SettingsNav = { Color = "TextSoft", Shadow = false },
    SettingsNavHover = { Color = "Text", Shadow = false },
    SettingsNavSelected = { Color = "White", Shadow = false },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = helvetica(22, "Text"),
    SettingsDescription = { Color = "TextSoft" },
    SettingsSection = helvetica(12, "AccentText", false),
    SettingsSectionNote = { Color = "Muted" },
    SettingsLabel = { Color = "Text" },
    SettingsText = { Color = "TextSoft" },
    SettingsLink = { Color = "AccentText" },
    CurrencyCapped = { Color = "Capped", Shadow = false },
    CurrencyNone = { Color = "Muted" },
    CurrencyName = { Color = "Text" },
    CurrencyGain = { Color = "Gain", Shadow = false },
    CurrencyLoss = { Color = "Muted", Shadow = false },
    CurrencyMore = { Color = "TextSoft" },
  },

  Layout = {
    -- As MacOS - Light: the title and the header's buttons sit in the title bar (the body's top 28): the title 7 down,
    -- the buttons 3 down (22 tall); the title's row starts past the three lights (Pad 18 and 58: 76 in), and the title
    -- is centred in what the buttons leave (Header.Title.Justify). The search field and the content follow close under
    -- it. The tabs are sidebar rows, at most 92 wide, so they stay on the sidebar.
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
    -- The engines overlay the panel, so the plain slide under them is quick; sections settle into place softly.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.4, Stagger = 0.035 },
    Ease = { Cascade = "outCubic" },
    Rise = 10,
  },

  Panel = {
    Fill = graphite(),
    Feather = false,
    Wash = false,
    Edge = false,
    DropGlow = { Color = "Accent", Alpha = 0.22, BlendMode = "BLEND" },
    Ornaments = {
      -- A full bag: the translucent dark sidebar beside the window in the feather (96 wide: 16 of soft shadow on the
      -- world, then the sidebar's 80 up to the window's inner band), the whole height.
      { Texture = "MacOSDarkSidebar", Point = "INNER", Width = 96, X = -108, Color = "White", Layer = "BACKGROUND",
        SubLevel = 2, Sizes = "Full" },
      -- Both sizes: the title bar over the body's top 28; the inner band outside the body's inner side from the title
      -- bar down, the window's rounded corner beside the title bar; the yellow and green lights beside the close
      -- button (pinned at the top inner corner, Header.Buttons.Pinned: the lights' middles 20, 40 and 60 in, 14 down).
      { Texture = "MacOSDarkTop", Point = "TOP", Height = 28, Tile = 128, SubLevel = 3 },
      { Texture = "MacOSDarkFrame", Point = "INNER", Width = 12, Tile = 128, X = -12, Start = 28, SubLevel = 3 },
      { Texture = "MacOSDarkCornerTL", Point = "TOPINNER", Width = 12, Height = 28, X = -12, SubLevel = 3 },
      light("MacOSDarkYellow", 32),
      light("MacOSDarkGreen", 52),
      -- In the sidebar (a full bag): a dark frosted widget card at its foot (its art 80 square: the card 72 across, 4
      -- of margin for its shadow; 92 to 12 out, 16 to 96 up), the glow of its night landscape's crests breathing over it
      -- as added light; three dim accent-coloured orbs above it, breathing out of step.
      { Texture = "MacOSDarkCard", Point = "BOTTOMINNER", Width = 80, Height = 80, X = -92, Y = -16, Color = "White",
        Layer = "ARTWORK", SubLevel = 2, Sizes = "Full" },
      { Texture = "MacOSDarkCardWaves", Point = "BOTTOMINNER", Width = 80, Height = 80, X = -92, Y = -16,
        Color = "White", BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 3, Sizes = "Full",
        Motion = { Pulse = { 0.1, 0.55 }, Period = 7 } },
      orb(40, -90, -150, "OrbBlue", 6.5, 0),
      orb(28, -50, -196, "OrbPlum", 5.5, 2),
      orb(20, -78, -232, "OrbViolet", 7.5, 4),
      -- A small bag: the bands outside its outer side and under its bottom, its other three rounded corners (the top
      -- one beside the title bar, 12 x 28; the bottom two 12 x 12).
      { Texture = "MacOSDarkFrameOuter", Point = "OUTER", Width = 12, Tile = 128, X = -12, Start = 28, SubLevel = 3,
        Sizes = "Small" },
      { Texture = "MacOSDarkBase", Point = "BOTTOM", Height = 12, Tile = 128, Y = 12, SubLevel = 3, Sizes = "Small" },
      { Texture = "MacOSDarkCornerTR", Point = "TOPOUTER", Width = 12, Height = 28, X = -12, SubLevel = 3,
        Sizes = "Small" },
      { Texture = "MacOSDarkCornerBL", Point = "BOTTOMINNER", Width = 12, Height = 12, X = -12, Y = 12, SubLevel = 3,
        Sizes = "Small" },
      { Texture = "MacOSDarkCornerBR", Point = "BOTTOMOUTER", Width = 12, Height = 12, X = -12, Y = 12, SubLevel = 3,
        Sizes = "Small" },
      -- A small bag's deep soft shadow under everything: its four corners (34 square, 36 out to the sides, 24 above or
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
    -- A few very faint cool motes drifting slowly down the sidebar (BetterBags' NextSnow: flakes only fall).
    -- Appearance > Animation > Snow, Leaves and Stars turns them off.
    Snow = {
      Flakes = {
        { Where = "Feather", Texture = "MacOSDarkMote", Count = 5, Size = { 3, 7 }, Fall = { 3, 6 }, Drift = 2,
          Wobble = { 4, 0.25 }, Alpha = { 0.12, 0.3 }, Colors = { "Snow", "OrbBlue" }, BlendMode = "ADD" },
      },
    },
    -- Opening: the window rises into focus out of a dark blur as Mission Control spreads the other windows and zooms
    -- back to the desktop (this addon's Expose, themes/next/Expose.lua).
    Expose = {
      Open = {
        Reveal = { 0.72, 0.88 }, Away = { 0.88, 1.06 }, Margin = 120,
        Veil = { Texture = "MacOSDarkVeil", Color = "Hairline", Alpha = 0.6, Soft = 40, Crop = 0.28,
          Time = { 0, 0.22 }, Lift = { 0.62, 0.86 } },
        Ghosts = { Texture = "MacOSDarkGhost", Color = "White", Alpha = 0.92, Count = 4, Size = 0.5, Spread = 1,
          Drift = 24, Slice = { 64, 12, 28, 12 }, Canvas = 256, Band = 0.6, Time = { 0.02, 0.3 },
          Out = { 0.4, 0.68 } },
        Window = { Texture = "MacOSDarkBlur", Color = "White", Tile = 256, Cell = 256, From = 0.7, Drop = 40,
          Time = { 0.14, 0.62 }, In = 0.16 },
        Focus = { Texture = "MacOSDarkBody", Color = "White", Time = { 0.32, 0.66 } },
        Chrome = {
          Texture = "MacOSDarkWindow", Color = "White", Slice = { 12, 12, 28, 12 }, Canvas = 256,
          Full = { Inner = { Out = 12, Width = 12 }, Top = { Out = 0, Width = 28 } },
          Small = { Inner = { Out = 12, Width = 12 }, Outer = { Out = 12, Width = 12 }, Top = { Out = 0, Width = 28 },
            Bottom = { Out = 12, Width = 12 } },
        },
        Shadow = { Texture = "MacOSDarkShadow", Color = "White", Spread = 24, Edge = 48, Sizes = "Small",
          Time = { 0.3, 0.6 } },
        Lights = { Textures = { "MacOSDarkClose", "MacOSDarkYellow", "MacOSDarkGreen" }, Color = "White",
          Size = 16, Step = 20, X = 20, Y = 14, Time = { 0.46, 0.84 } },
        Glow = { Texture = "MacOSDarkGlow", Color = "Accent", Alpha = 0.35, BlendMode = "ADD", Spread = 22,
          Inside = 4, Time = { 0.56, 0.92 } },
      },
    },
    -- Closing: the genie, down into the Dock with a faint glow trail (this addon's Genie, themes/next/Genie.lua: its
    -- close only).
    Genie = {
      Close = {
        Hide = 0.27, Vanish = { 0.12, 0.27 }, Margin = 160,
        Sheet = { Texture = "MacOSDarkBody", Color = "White", Tile = 256, Columns = 3, Rows = 13, In = { 0, 0.12 } },
        Chrome = {
          Texture = "MacOSDarkWindow", Color = "White", Slice = { 12, 12, 28, 12 }, Canvas = 256,
          Full = { Inner = { Out = 12, Width = 12 }, Top = { Out = 0, Width = 28 } },
          Small = { Inner = { Out = 12, Width = 12 }, Outer = { Out = 12, Width = 12 }, Top = { Out = 0, Width = 28 },
            Bottom = { Out = 12, Width = 12 } },
        },
        Shadow = { Texture = "MacOSDarkShadow", Color = "White", Spread = 24, Edge = 48, Sizes = "Small" },
        Lights = { Textures = { "MacOSDarkClose", "MacOSDarkYellow", "MacOSDarkGreen" }, Color = "White",
          Size = 16, Step = 20, X = 20, Y = 14 },
        Dock = { Texture = "MacOSDarkDock", Icons = "MacOSDarkIcon", Dot = "MacOSDarkDot", Color = "White",
          Height = 72, Icon = 44, Count = 4, App = 2, Time = { 0, 0.25 } },
        Genie = { Bend = { 0.27, 0.55 }, Suck = { 0.45, 1.0 }, Shade = 0.25 },
        Slot = { Time = { 1.0, 1.22 }, Hop = 10 },
        Fade = { Time = { 1.22, 1.5 } },
        Trail = { Texture = "MacOSDarkTrail", Glow = "MacOSDarkGlow", Mote = "MacOSDarkMote", Color = "Accent",
          Alpha = 0.75, Time = { 0.4, 1.1 }, Count = 3, Motes = 5, Size = 14 },
      },
    },
  },

  Header = {
    Title = { Justify = "CENTER" },
    TitleGlow = false,
    Ribbon = false,
    Spark = false,
    Cloud = false,
    -- As MacOS - Light: the close button pinned at the title bar's top inner corner (its 22 button 9 in and 3 down: the
    -- red light's middle 20 in, 14 down), the row of the other buttons from the outer side 14 in (RowStart). The close
    -- is the red light (drawn at 16 / 22 of the button: 12 across), a dark x over it under the pointer; every other
    -- button the theme's light grey glyph, a faint light plate over it under the pointer.
    Buttons = { Color = "TextSoft", HoverColor = "Text", ArtColor = "White", ArtHoverColor = "White", RowStart = 14,
      Pinned = { closeButton = { Point = "TOPINNER", X = 9, Y = -3 } },
      Icons = {
        closeButton = { Texture = "MacOSDarkClose", Glyph = false, Scale = 16 / 22,
          Highlight = { Texture = "MacOSDarkCloseHot", BlendMode = "BLEND", Alpha = 1 } },
        settingsButton = { Highlight = { Texture = "MacOSDarkToolbarHot", BlendMode = "BLEND", Alpha = 1 } },
        sortButton = { Highlight = { Texture = "MacOSDarkToolbarHot", BlendMode = "BLEND", Alpha = 1 } },
        bagsButton = { Highlight = { Texture = "MacOSDarkToolbarHot", BlendMode = "BLEND", Alpha = 1 } },
        sizeButtonFull = { Highlight = { Texture = "MacOSDarkToolbarHot", BlendMode = "BLEND", Alpha = 1 } },
        sizeButtonSmall = { Highlight = { Texture = "MacOSDarkToolbarHot", BlendMode = "BLEND", Alpha = 1 } },
      } },
  },

  -- A dark field with a divider-grey edge (the search box's fill is drawn stretched, so its corners stay square).
  Search = {
    Fill = { Color = "SearchFill" },
    FocusFill = { Color = "SearchFillFocus" },
    Edge = { Color = "Separator", Size = 1, Idle = 1, Hover = 1, Focus = 1 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "AccentText" },
  },

  Sections = {
    Line = { Color = "Separator", From = 1, To = 0.2, Size = 1 },
    Highlight = { Color = "Accent", From = 0.12, To = 0 },
  },

  -- Sidebar rows: translucent graphite, rounded where they stick out; the chosen one an accent pill with white text.
  Tabs = {
    Fill = { Texture = "MacOSDarkTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "MacOSDarkTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Accent", BlendMode = "BLEND", Drop = 0.3, Pulse = 0.55 },
  },

  Footer = {
    Line = { Color = "Separator", Inner = 1, Outer = 0.3, Size = 1 },
  },

  -- Soft twinkles, added as light on the dark: the accent, the orbs' blue and violet, white.
  Sparkles = {
    Texture = "MacOSDarkSparkle",
    BlendMode = "ADD",
    Colors = { "Accent", "OrbBlue", "OrbViolet", "White" },
    TwinkleSpeed = 3,
    TwinkleDepth = 0.5,
    Shrink = 0.3,
    Cloud = false,
    Ribbon = false,
  },

  Chain = { Color = "Accent", BeadColor = "White", KnotColor = "Accent" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.5 } },

  Dock = {
    Card = graphite(),
    Glow = { Color = "Accent" },
  },

  Currency = {
    Bar = { Track = { Color = "White", Alpha = 0.10 }, Fill = { Color = "Accent", Alpha = 0.9 },
      Capped = { Color = "Danger" } },
    Hover = { Color = "White", Alpha = 0.05 },
    Drop = { Color = "Accent", Alpha = 0.3 },
    Slot = { Color = "TextSoft" },
    Tracker = {
      Fill = graphite(),
      Edge = { Color = "Hairline", Alpha = 1 },
    },
  },

  -- The settings window as a dark window: a graphite page, a lighter graphite sidebar, the chosen page an accent pill.
  Settings = {
    Fill = graphite(),
    Wash = false,
    Edge = { Color = "Hairline", Alpha = 1 },
    Sidebar = { Fill = { Color = "Sidebar", Alpha = 1 }, Line = { Color = "Hairline", Alpha = 1 } },
    Brand = { IconColor = "Accent", Line = { Color = "Separator", Alpha = 1 } },
    Search = { IconColor = "TextSoft" },
    Back = { IconColor = "TextSoft" },
    Nav = {
      Indicator = false,
      SelectedFill = { Color = "Accent", Alpha = 1 },
      HoverFill = { Color = "White", Alpha = 0.06 },
    },
    Header = { Close = { Color = "TextSoft", HoverColor = "Red" } },
    Content = {
      Card = { Color = "White", Alpha = 0.04 },
      Divider = { Color = "Separator", Alpha = 1 },
      Hover = { Color = "White", Alpha = 0.04 },
    },
    Footer = { Line = { Color = "Separator", Alpha = 1 } },
    Cards = {
      Fill = { Color = "White", Alpha = 0.05 }, HoverFill = { Color = "White", Alpha = 0.09 },
      Edge = { Color = "Separator", Alpha = 1 }, SelectedEdge = { Color = "Accent", Alpha = 1 },
    },
    Categories = {
      Indicator = false,
      SelectedFill = { Color = "AccentSoft", Alpha = 1 },
      HoverFill = { Color = "White", Alpha = 0.05 },
    },
    BagCategories = {
      Fill = { Color = "White", Alpha = 0.04 },
      HoverFill = { Color = "White", Alpha = 0.06 },
    },
  },

  Controls = {
    ScrollBar = {
      Track = { Color = "White", Alpha = 0.04 }, Thumb = { Color = "TextSoft", Alpha = 0.35 },
      ThumbHover = { Color = "TextSoft", Alpha = 0.55 }, ThumbDrag = { Color = "Text", Alpha = 0.65 },
    },
    -- A round switch: an accent track when on, a white knob with a soft shadow.
    Toggle = {
      Style = "Round", Width = 32, Height = 18, TrackHeight = 18, KnobSize = 14,
      KnobShadow = { Texture = "Glow", Color = "Black", Alpha = 0.5, Spread = 2 },
      Off = { Color = "Track" }, On = { Color = "Accent", Alpha = 1 },
      Knob = { Color = "White" }, KnobOn = { Color = "White" }, Hover = { Color = "White", Alpha = 0.08 },
    },
    -- Every art spec sets its Alpha (themes merge with Default key by key; Default's Primary and Danger fills are faint
    -- colours).
    Button = {
      Plain = {
        Fill = plate("MacOSDarkButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plate("MacOSDarkButtonPlain", "White"),
        PressedFill = plate("MacOSDarkButtonPlain", { 0.75, 0.75, 0.75, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("MacOSDarkButton", { 0.96, 0.96, 0.96, 1 }), HoverFill = plate("MacOSDarkButton", "White"),
        PressedFill = plate("MacOSDarkButton", { 0.80, 0.80, 0.80, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("MacOSDarkButtonDanger", { 0.96, 0.96, 0.96, 1 }),
        HoverFill = plate("MacOSDarkButtonDanger", "White"),
        PressedFill = plate("MacOSDarkButtonDanger", { 0.80, 0.80, 0.80, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "Separator" } },
    Slider = { Fill = { Color = "Accent" }, Thumb = { Color = "Accent" }, ThumbHover = { Color = "Lavender" } },
    Dropdown = { Edge = { Color = "Separator" }, Chevron = { Color = "TextSoft" } },
    Menu = {
      Fill = graphite(),
      Edge = { Color = "Hairline", Alpha = 1 },
      HoverFill = { Color = "AccentSoft", Alpha = 1 },
      Check = { Color = "AccentText" },
    },
    Swatch = { Edge = { Color = "Separator", Alpha = 1 }, HoverEdge = { Color = "TextSoft", Alpha = 1 } },
    TopTabs = { Indicator = { Color = "Accent" }, Line = { Color = "Separator", Alpha = 1 } },
    ItemGrid = {
      CommonEdge = { Color = "Separator", Alpha = 1 },
      Hover = { Color = "Accent", Alpha = 0.18 },
    },
    Dialog = {
      Card = graphite(),
      Edge = { Color = "Hairline", Alpha = 1 },
    },
  },

  Vendor = {
    Highlight = { 0.04, 0.52, 1.0, 0.18 },
    CardFill = { 1, 1, 1, 0.03 },
    CardHover = { 1, 1, 1, 0.06 },
  },

  -- Item buttons as dark cells: the icon cropped, a divider-grey edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.085, 0.085, 0.09, 1 }, BorderColor = { 0.25, 0.25, 0.27, 1 }, EdgeSize = 1 },
    Highlight = { Color = { 0.04, 0.52, 1.0, 0.22 } },
    Pushed = { Color = { 0, 0, 0, 0.35 } },
  },
})
