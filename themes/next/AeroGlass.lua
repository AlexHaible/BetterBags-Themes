local _, ns = ...

-- Aero Glass, for BetterBags Next: a translucent glass desktop window from 2007. The research read (2026-11-22), as
-- quoted: of the Aero design language (en.wikipedia.org/wiki/Windows_Aero), "an emphasis on animation, glass, and
-- translucency"; users can "change the color it is tinted"; "Segoe UI typeface is the default font for Aero"; "larger
-- window buttons by default (minimize, maximize, close and query)"; the taskbar "button glows the dominant RGB color of
-- its icon"; Flip 3D "cascades windows with a 3D effect"; the name as "Authentic, Energetic, Reflective, and Open".
-- Of its first release (en.wikipedia.org/wiki/Features_new_to_Windows_Vista): "introduces blurred, translucent glass
-- window frames; dynamic light effects"; "window animations facilitated by the new Desktop Window Manager". Of Flip 3D
-- (en.wikipedia.org/wiki/Windows_Flip_3D): "flip through a cascading stack of open windows". Of the compositor
-- (learn.microsoft.com, DWM blur overview): "One of the signature Desktop Window Manager (DWM) effects is a translucent
-- and blurred non-client area."; (DWM overview) it enables "glass window frames, 3-D window transition animations,
-- Windows Flip and Windows Flip3D". The sources read give no colour value, frame thickness, corner radius, glossy
-- streaks, close-button glow, Flip 3D angles or spacing, or animation durations: the palette, the frame's geometry
-- (bands 12 wide, a caption 28 tall, corners rounded 8), the streaks, the glows, the glass orb (a sphere of teal glass
-- with an aurora swirl), the clock gadget and both animations are this theme's own reading of the style. No logo,
-- flag, four-pane mark, orb with a flag, wallpaper or product name is drawn or written anywhere.
--   At rest: the bag is a glass window. Its body is frosted glass over a blurred dark desktop (deep teal-navy, soft
--     out-of-focus aurora light, faint diagonal streaks, quiet behind items), a big soft reflection over its top. Its
--     caption is the body's own top 28: glossy glass, a bright upper half with a soft lower edge, a fine aqua light
--     along its top breathing; the title in it, beside a glossy red close button and a glass menu button. The glass frame
--     (12 wide, a crisp dark outer line and a light line inside it, rounded corners) stands outside the body's sides
--     and below it. By the title a glass orb, a soft light pulsing behind it. In the feather a glass analogue clock
--     gadget, its hands turning (decorative: they start from load and tell no time), an aurora ribbon below it and a
--     few soft bokeh lights above; bokeh and specks of light drifting slowly down. Glass tabs (the chosen one lit with
--     hot-track blue at its foot), glossy glass buttons, glossy red for danger.
--   Opening and closing (this addon's ns.Glaze, Glaze.lua): the window zooms up from a glass taskbar's button with a
--     fade-and-scale and a glint sweeps across it; closing, it tilts into a cascading stack of glass windows and slides
--     back through it.
--   Text in Segoe UI (fonts/SegoeUI.ttf, which the classic Aero Glass theme ships), its Latin alphabets checked with
--     a character map reader for every accented letter of the eight Latin locales; other locales draw the client's font.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_aeroglass.py's; ornaments are drawn for a bag whose inner side is on the left
-- (the backpack) and BetterBags mirrors them for the bank.
--
-- The frame's geometry, shared with the glaze engine (window.png is the same bands as a 9-slice source, Left 12,
-- Right 12, Top 28, Bottom 12): the window is the body grown 12 on its inner and outer sides and 12 below it; its
-- caption is the body's top 28 rows. A full bag shows the caption, the top inner corner and the inner band (its outer
-- side, top and bottom are the screen's edges).
local ART = ns.NEXT_TEXTURES .. "AeroGlass\\"
local FONT = ns.FONTS .. "SegoeUI.ttf"
-- The locales whose alphabets Segoe UI covers here (Latin; each checked with a character map reader for every accented
-- letter of the eight, French's oe ligature included).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in Segoe UI.
local function segoe(size, color, shadow)
  return { File = FONT, Locales = LATIN, Size = size, Color = color, Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (glossy glass, dark glass, glossy red), in three pieces whatever its width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- The frosted glass, tiled at its own size, for every surface.
local function glass()
  return { Texture = "AeroGlassBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

-- The caption's fine light along its top, breathing slowly. Pulse is an Alpha animation from its first value to its
-- second and back (BetterBags next/ornaments.lua, setProto:move, BOUNCE).
local function glowline(sizes)
  return { Texture = "AeroGlassGlowLine", Point = "TOP", Height = 28, Tile = 128, Color = "Aqua", BlendMode = "ADD",
    SubLevel = 4, Sizes = sizes, Motion = { Pulse = { 0.25, 0.6 }, Period = 4.2 } }
end

-- A soft bokeh light high in the feather, its glow breathing.
local function bokeh(size, x, y, color, period, delay)
  return { Texture = "AeroGlassBokeh", Point = "TOPINNER", Width = size, Height = size, X = x, Y = y, Color = color,
    BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full",
    Motion = { Pulse = { 0.18, 0.5 }, Period = period, Delay = delay } }
end

-- A hand of the clock gadget: square, the clock's size and place, drawn up from its middle, so Spin ("a turn every
-- Period about its middle", BetterBags next/ornaments.lua setProto:move) turns it about the clock's centre. Delay is
-- where in its motion it starts, in seconds (ornaments.lua: piece.phase = M.Delay, played with Play(false, piece.phase)):
-- the hands start at ten past ten. On a mirrored panel (bank, vendor, guild bank) ornaments.lua turns Spin the other
-- way (its degrees times mirror), so there the hands run backwards; a theme cannot change that.
local function clockHand(texture, sub, period, delay)
  return { Texture = texture, Point = "BOTTOMINNER", Width = 76, Height = 76, X = -92, Y = -150, Layer = "ARTWORK",
    SubLevel = sub, Sizes = "Full", Motion = { Spin = 1, Period = period, Delay = delay } }
end

ns.RegisterNextTheme({
  Name = "AeroGlass",
  DisplayName = "Aero Glass",
  Description = "Glossy translucent glass from 2007: teal-to-blue frames with crisp edges, a shining caption, a glass "
    .. "orb and a clock gadget; the bag zooms up from a glass taskbar and a glint sweeps across it; closing, it tilts "
    .. "into a cascading stack of glass panes.",

  Palette = {
    Body = { 0.058, 0.127, 0.186, 1 },
    -- A faint wash of aqua light over the top of the body, blended.
    Wash = { 0.45, 0.92, 0.96, 0.04 },
    Feather = { 0.02, 0.05, 0.08, 0.88 },
    -- The theme's own: the body's deep glass, the frame's glass, sky, the bright teal sheen, the white of a specular
    -- highlight, the 1-pixel dark edge, a soft green-teal light, the hot-track glow, the close button's red and its
    -- glow; Pane (a lit glass fill for menus and the settings window's selection).
    GlassDeep = { 0.05, 0.12, 0.18, 1 },
    Glass = { 0.30, 0.55, 0.72, 1 },
    Sky = { 0.58, 0.80, 0.96, 1 },
    Aqua = { 0.45, 0.92, 0.96, 1 },
    Sheen = { 0.92, 0.97, 1, 1 },
    Ink = { 0.03, 0.06, 0.10, 1 },
    Aurora = { 0.42, 0.95, 0.70, 1 },
    Hot = { 0.40, 0.78, 1, 1 },
    Close = { 0.80, 0.20, 0.13, 1 },
    CloseGlow = { 1, 0.50, 0.30, 1 },
    Pane = { 0.10, 0.24, 0.34, 1 },
    White = { 1, 1, 1, 1 },
    -- Aqua light where Default is gold, sky where it is lavender.
    Gold = { 0.55, 0.88, 0.98, 1 },
    GoldLight = { 0.80, 0.96, 1, 1 },
    GoldDeep = { 0.16, 0.36, 0.48, 1 },
    Lavender = { 0.58, 0.80, 0.96, 1 },
    Text = { 0.96, 0.98, 1, 1 },
    TextSoft = { 0.84, 0.90, 0.95, 1 },
    Muted = { 0.62, 0.72, 0.80, 1 },
    Alarm = { 1, 0.52, 0.44, 1 },
    SearchHint = { 0.62, 0.72, 0.80, 1 },
    Shadow = { 0.01, 0.02, 0.04, 0.9 },
    Tab = { 0.08, 0.17, 0.24, 0.95 },
    TabSelected = { 0.20, 0.44, 0.62, 0.97 },
    Card = { 0.058, 0.127, 0.186, 0.98 },
    Scrim = { 0.01, 0.02, 0.04, 0.5 },
    SearchFill = { 0.02, 0.06, 0.10, 0.92 },
    SearchFillFocus = { 0.04, 0.10, 0.15, 0.95 },
    ButtonIcon = { 0.96, 0.98, 1, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 0.45, 0.92, 0.96, 1 },
    Warbank = { 0.42, 0.95, 0.70, 1 },
    WarbankWash = { 0.10, 0.30, 0.24, 0.18 },
    Guild = { 0.40, 0.78, 1, 1 },
    GuildWash = { 0.08, 0.20, 0.34, 0.18 },
    ControlFill = { 0.02, 0.06, 0.10, 1 },
    ControlHover = { 0.05, 0.12, 0.18, 1 },
    ControlPressed = { 0.01, 0.04, 0.07, 1 },
    Track = { 0.16, 0.26, 0.34, 1 },
    Danger = { 0.80, 0.20, 0.13, 1 },
    Emerald = { 0.30, 0.70, 0.50, 1 },
    Sidebar = { 0.96, 0.98, 1, 0.05 },
    Gain = { 0.55, 0.95, 0.66, 1 },
    Capped = { 1, 0.52, 0.44, 1 },
    Unaffordable = { 1, 0.52, 0.44, 1 },
  },

  Textures = {
    AeroGlassBody = ART .. "body.png",
    AeroGlassSheen = ART .. "sheen.png",
    AeroGlassFrame = ART .. "frame.png",
    AeroGlassFrameOuter = ART .. "frame_outer.png",
    AeroGlassTop = ART .. "top.png",
    AeroGlassGlowLine = ART .. "glowline.png",
    AeroGlassBase = ART .. "base.png",
    AeroGlassCornerTL = ART .. "corner_tl.png",
    AeroGlassCornerTR = ART .. "corner_tr.png",
    AeroGlassCornerBL = ART .. "corner_bl.png",
    AeroGlassCornerBR = ART .. "corner_br.png",
    AeroGlassCrest = ART .. "crest.png",
    AeroGlassGlow = ART .. "glow.png",
    AeroGlassClock = ART .. "clock.png",
    AeroGlassHandHour = ART .. "hand_hour.png",
    AeroGlassHandMinute = ART .. "hand_minute.png",
    AeroGlassHandSecond = ART .. "hand_second.png",
    AeroGlassAurora = ART .. "aurora.png",
    AeroGlassBokeh = ART .. "bokeh.png",
    AeroGlassMote = ART .. "mote.png",
    AeroGlassGlint = ART .. "glint.png",
    AeroGlassEmber = ART .. "ember.png",
    AeroGlassFlake = ART .. "flake.png",
    AeroGlassTab = ART .. "tab.png",
    AeroGlassTabSelected = ART .. "tab_selected.png",
    AeroGlassButton = ART .. "button.png",
    AeroGlassButtonPlain = ART .. "button_plain.png",
    AeroGlassButtonDanger = ART .. "button_danger.png",
    AeroGlassClose = ART .. "close.png",
    AeroGlassCloseHot = ART .. "close_hot.png",
    AeroGlassMenu = ART .. "menu.png",
    AeroGlassCaptionHot = ART .. "caption_hot.png",
    AeroGlassEdge = ART .. "edge.png",
    AeroGlassLine = ART .. "line.png",
    -- The glaze engine's art (opening and closing); AeroGlassBody, AeroGlassGlow and AeroGlassMote above are its too.
    AeroGlassWindow = ART .. "window.png",
    AeroGlassGhost = ART .. "ghost.png",
    AeroGlassTaskbar = ART .. "taskbar.png",
    AeroGlassTaskButton = ART .. "taskbutton.png",
    AeroGlassHot = ART .. "hot.png",
    AeroGlassSweep = ART .. "sweep.png",
    AeroGlassSparkle = ART .. "sparkle.png",
    AeroGlassReflect = ART .. "reflect.png",
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = segoe(16, "Text"),
    Section = segoe(14, "Text"),
    SectionRecent = segoe(14, "Gold"),
    SectionFree = segoe(13, "Muted"),
    Count = { Color = "Muted" },
    Tab = segoe(13, "Text"),
    TabSelected = segoe(13, "White"),
    Footer = { Color = "TextSoft" },
    Empty = segoe(18, "Muted"),
    DragHint = { Color = "Text", Shadow = DARK_SHADOW },
    ConfirmTitle = segoe(18, "Gold"),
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
    LinkHover = { Color = "Sheen" },
    MenuItem = { Color = "Text" },
    MenuItemSelected = { Color = "Gold" },
    DialogTitle = segoe(18, "Gold"),
    DialogText = { Color = "TextSoft" },
    TopTab = segoe(14, "Muted", false),
    TopTabHover = segoe(14, "TextSoft", false),
    TopTabSelected = segoe(14, "Gold", false),
    SettingsBrand = segoe(22, "Text"),
    SettingsNavGroup = segoe(13, "Gold", false),
    SettingsNav = { Color = "TextSoft" },
    SettingsNavHover = { Color = "Text" },
    SettingsNavSelected = { Color = "Text" },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = segoe(24, "Text"),
    SettingsDescription = { Color = "TextSoft" },
    SettingsSection = segoe(14, "Gold", false),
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
    -- The title and the header's buttons sit in the caption (the body's top 28): the title 6 down, the buttons 3
    -- down (22 tall); the search box and the content follow close under it. The title starts past the orb (a full bag).
    TitleTop = 6,
    TitleInset = 6,
    HeaderButtonTop = 3,
    SearchTop = 40,
    ContentTop = 80,
  },

  Motion = {
    -- The glaze engine overlays the panel, so the plain slide under it is quick; sections settle into place softly.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.4, Stagger = 0.035 },
    Ease = { Cascade = "outCubic" },
    Rise = 10,
  },

  Panel = {
    Fill = glass(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "BLEND" },
    Edge = false,
    DropGlow = { Color = "Hot", Alpha = 0.16, BlendMode = "ADD" },
    Ornaments = {
      -- A full bag: the glossy caption over the body's top 28, its fine light breathing; the glass's reflection over
      -- the body below it; the inner band outside the body's inner side from the caption down, the caption's rounded
      -- corner beside it; by the title the glass orb, a hot-track light pulsing behind it.
      { Texture = "AeroGlassTop", Point = "TOP", Height = 28, Tile = 128, SubLevel = 3, Sizes = "Full" },
      glowline("Full"),
      { Texture = "AeroGlassSheen", Point = "TOP", Height = 200, Y = 28, Color = "Sheen", Alpha = 0.14,
        BlendMode = "ADD", SubLevel = 2, Sizes = "Full" },
      { Texture = "AeroGlassFrame", Point = "INNER", Width = 12, Tile = 128, X = -12, Start = 28, SubLevel = 3,
        Sizes = "Full" },
      { Texture = "AeroGlassCornerTL", Point = "TOPINNER", Width = 12, Height = 28, X = -12, SubLevel = 3,
        Sizes = "Full" },
      { Texture = "AeroGlassGlow", Point = "TOPINNER", Width = 80, Height = 80, X = -40, Y = -20, Color = "Hot",
        BlendMode = "ADD", SubLevel = 4, Sizes = "Full", Motion = { Pulse = { 0.15, 0.45 }, Period = 3.6 } },
      { Texture = "AeroGlassCrest", Point = "TOPINNER", Width = 36, Height = 36, X = -18, Y = 2, SubLevel = 6,
        Sizes = "Full" },
      -- In the feather: a few soft bokeh lights high up (above the tabs, which start at ContentTop, 80; 96 to 24 out
      -- from the inner edge); the clock gadget (its art 128 square, the glass 57 of its 64 radius: drawn 76 at X -92 it
      -- stands 92 to 16 out, 150 to 226 up from the bottom), its three hands turning about its centre (Periods of a
      -- minute, an hour, twelve hours; decorative, started from load); below it an aurora ribbon breathing (its light
      -- spans 22 to 106 of its 128 across, so drawn 90 wide at X -104 it glows about 88 to 30 out, 6 to 146 up).
      bokeh(30, -96, 12, "Aqua", 6.0, 0),
      bokeh(18, -58, 44, "Sky", 5.0, 2),
      bokeh(12, -36, 16, "Aurora", 7.0, 4),
      { Texture = "AeroGlassAurora", Point = "BOTTOMINNER", Width = 90, Height = 140, X = -104, Y = -6,
        Color = "White", BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full",
        Motion = { Pulse = { 0.3, 0.65 }, Period = 6.5 } },
      { Texture = "AeroGlassClock", Point = "BOTTOMINNER", Width = 76, Height = 76, X = -92, Y = -150,
        Layer = "ARTWORK", SubLevel = 1, Sizes = "Full" },
      clockHand("AeroGlassHandHour", 2, 43200, 36000),
      clockHand("AeroGlassHandMinute", 3, 3600, 600),
      clockHand("AeroGlassHandSecond", 4, 60, 40),
      -- A small bag: the caption over its top, its light breathing; the reflection below it; the bands outside both
      -- sides from the caption down and under its bottom; the four rounded corners outside it (the top two beside the
      -- caption, 12 x 28; the bottom two 12 x 12).
      { Texture = "AeroGlassTop", Point = "TOP", Height = 28, Tile = 128, SubLevel = 3, Sizes = "Small" },
      glowline("Small"),
      { Texture = "AeroGlassSheen", Point = "TOP", Height = 120, Y = 28, Color = "Sheen", Alpha = 0.14,
        BlendMode = "ADD", SubLevel = 2, Sizes = "Small" },
      { Texture = "AeroGlassFrame", Point = "INNER", Width = 12, Tile = 128, X = -12, Start = 28, SubLevel = 3,
        Sizes = "Small" },
      { Texture = "AeroGlassFrameOuter", Point = "OUTER", Width = 12, Tile = 128, X = -12, Start = 28, SubLevel = 3,
        Sizes = "Small" },
      { Texture = "AeroGlassBase", Point = "BOTTOM", Height = 12, Tile = 128, Y = 12, SubLevel = 3, Sizes = "Small" },
      { Texture = "AeroGlassCornerTL", Point = "TOPINNER", Width = 12, Height = 28, X = -12, SubLevel = 3,
        Sizes = "Small" },
      { Texture = "AeroGlassCornerTR", Point = "TOPOUTER", Width = 12, Height = 28, X = -12, SubLevel = 3,
        Sizes = "Small" },
      { Texture = "AeroGlassCornerBL", Point = "BOTTOMINNER", Width = 12, Height = 12, X = -12, Y = 12, SubLevel = 3,
        Sizes = "Small" },
      { Texture = "AeroGlassCornerBR", Point = "BOTTOMOUTER", Width = 12, Height = 12, X = -12, Y = 12, SubLevel = 3,
        Sizes = "Small" },
    },
    -- Soft bokeh lights and specks drifting slowly down the feather, out into the world, a few faintly behind the
    -- items (BetterBags' NextSnow: flakes only fall). Appearance > Animation > Snow, Leaves and Stars turns them off.
    Snow = {
      Flakes = {
        { Where = "Feather", Texture = "AeroGlassBokeh", Count = 6, Size = { 6, 14 }, Fall = { 3, 7 }, Drift = 4,
          Wobble = { 5, 0.25 }, Alpha = { 0.2, 0.5 }, Colors = { "Aqua", "Sky", "Aurora" }, BlendMode = "ADD" },
        { Where = "Feather", Texture = "AeroGlassMote", Count = 8, Size = { 3, 7 }, Fall = { 4, 9 }, Drift = 5,
          Wobble = { 4, 0.35 }, Alpha = { 0.25, 0.6 }, Colors = { "Sheen", "Aqua" }, BlendMode = "ADD" },
        { Where = "Feather", Texture = "AeroGlassFlake", Count = 3, Size = { 6, 10 }, Fall = { 2, 5 }, Drift = 3,
          Wobble = { 4, 0.25 }, Alpha = { 0.2, 0.4 }, Colors = { "Sky" }, BlendMode = "ADD" },
        { Where = "Body", Texture = "AeroGlassBokeh", Count = 4, Size = { 6, 12 }, Fall = { 2, 5 }, Drift = 3,
          Wobble = { 4, 0.25 }, Alpha = { 0.05, 0.12 }, Colors = { "Aqua", "Sky" }, BlendMode = "ADD" },
        { Where = "Body", Texture = "AeroGlassMote", Count = 4, Size = { 3, 6 }, Fall = { 3, 7 }, Drift = 3,
          Wobble = { 5, 0.3 }, Alpha = { 0.06, 0.14 }, Colors = { "Sheen", "Aqua" }, BlendMode = "ADD" },
      },
    },
    -- Opening (the window zooms up from a glass taskbar's button, a glint sweeping across) and closing (a tilt into a
    -- cascading stack of glass windows, sliding back through it): this addon's Glaze, themes/next/Glaze.lua.
    Glaze = {
      Open = {
        Reveal = { 0.64, 0.8 }, Away = { 0.8, 1.0 }, Margin = 120,
        Taskbar = { Texture = "AeroGlassTaskbar", Color = "White", Height = 40, Time = { 0, 0.22 } },
        Button = { Texture = "AeroGlassTaskButton", Hot = "AeroGlassHot", Color = "White", Glow = "Hot", Width = 64,
          Time = { 0.04, 0.26 } },
        Thumb = { Width = 120, Time = { 0.16, 0.34 } },
        Zoom = { Time = { 0.34, 0.64 } },
        Window = { Texture = "AeroGlassBody", Color = "White", Tile = 256, Cell = 128 },
        Chrome = {
          Texture = "AeroGlassWindow", Color = "White", Slice = { 12, 12, 28, 12 }, Canvas = 256,
          Full = { Inner = { Out = 12, Width = 12 }, Top = { Out = 0, Width = 28 } },
          Small = { Inner = { Out = 12, Width = 12 }, Outer = { Out = 12, Width = 12 }, Top = { Out = 0, Width = 28 },
            Bottom = { Out = 12, Width = 12 } },
        },
        Glint = { Texture = "AeroGlassSweep", Color = "Sheen", Alpha = 0.2, Time = { 0.76, 1.36 }, Angle = 50,
          Soft = 0.076 },
        Sparkles = { Texture = "AeroGlassSparkle", Color = "Sheen", Count = 4, Size = 22, Life = { 0.24, 0.3 } },
      },
      Close = {
        Hide = 0.27, Vanish = { 0.12, 0.27 }, Margin = 160,
        Sheet = { Texture = "AeroGlassBody", Color = "White", Tile = 256, Cell = 100, In = { 0, 0.12 } },
        Chrome = {
          Texture = "AeroGlassWindow", Color = "White", Slice = { 12, 12, 28, 12 }, Canvas = 256,
          Full = { Inner = { Out = 12, Width = 12 }, Top = { Out = 0, Width = 28 } },
          Small = { Inner = { Out = 12, Width = 12 }, Outer = { Out = 12, Width = 12 }, Top = { Out = 0, Width = 28 },
            Bottom = { Out = 12, Width = 12 } },
        },
        Tilt = { Time = { 0.27, 0.6 }, Angle = 38 },
        Stack = { Texture = "AeroGlassGhost", Color = "White", Alpha = 0.75, Count = 3, Time = { 0.3, 0.6 } },
        Flip = { Time = { 0.6, 1.0 } },
        Fade = { Time = { 0.92, 1.2 } },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "Aqua", Alpha = 0.10, X = 24, Y = 14, BlendMode = "ADD" },
    -- A fine aqua line out of the window, and a glint gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Gold", BlendMode = "BLEND",
      Glow = { { 0, 0.8 }, { 2, 0.22 }, { -2, 0.22 } } },
    Spark = { Texture = "AeroGlassGlint", Size = 22, Growth = 8, Color = "Aqua", BlendMode = "ADD" },
    Cloud = false,
    -- The caption buttons: the close a glossy red button with a white X glowing warm under the pointer, the settings
    -- a glass button with a white gear glowing hot-track blue (their art 56 x 36 in a 64 square, drawn at 1.3 of the
    -- 22 button: about 25 x 16); every other button the theme's white glyph. Read in BetterBags next/panel.lua
    -- (SetHeaderIcon: an icon is HeaderButton x Buttons.Scale x its own Scale, centred, its Highlight drawn over it in
    -- its BlendMode; PaintHeaderIcon: Glyph = false draws art in ArtColor / ArtHoverColor, the Highlight shown while
    -- hovered and enabled at its Alpha).
    Buttons = { Color = "Text", HoverColor = "Aqua", ArtColor = "White", ArtHoverColor = "White",
      Icons = {
        closeButton = { Texture = "AeroGlassClose", Glyph = false, Scale = 1.3,
          Highlight = { Texture = "AeroGlassCloseHot", BlendMode = "ADD", Alpha = 1 } },
        settingsButton = { Texture = "AeroGlassMenu", Glyph = false, Scale = 1.3,
          Highlight = { Texture = "AeroGlassCaptionHot", BlendMode = "ADD", Alpha = 0.9 } },
      } },
  },

  Search = {
    Edge = { Color = "Sky", Size = 1, Idle = 0.3, Hover = 0.55, Focus = 0.9 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "Aqua" },
  },

  Sections = {
    Line = { Color = "Gold", From = 0.4, To = 0, Size = 1 },
    Highlight = { Color = "Hot", From = 0.08, To = 0 },
  },

  Tabs = {
    Fill = { Texture = "AeroGlassTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "AeroGlassTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Hot", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Gold", Inner = 0.1, Outer = 0.4, Size = 1 },
  },

  -- Specular glints over the glass: aqua, sky, white and a little aurora.
  Sparkles = {
    Texture = "AeroGlassGlint",
    BlendMode = "ADD",
    Colors = { "Aqua", "Sky", "Sheen", "Aurora" },
    TwinkleSpeed = 3,
    TwinkleDepth = 0.5,
    Shrink = 0.3,
  },

  Chain = { Color = "Gold", BeadColor = "Sheen", KnotColor = "Hot" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.45 } },

  Dock = {
    Card = glass(),
    Glow = { Color = "Aqua" },
  },

  Currency = {
    Bar = { Track = { Color = "Text", Alpha = 0.15 }, Fill = { Color = "Gold", Alpha = 0.8 },
      Capped = { Color = "Danger" } },
    Hover = { Color = "Text", Alpha = 0.06 },
    Drop = { Color = "Aqua", Alpha = 0.4 },
    Slot = { Color = "Text" },
    Tracker = {
      Fill = glass(),
      Edge = { Color = "Glass", Alpha = 0.7 },
    },
  },

  Settings = {
    Fill = glass(),
    Wash = false,
    Edge = { Color = "Glass", Alpha = 0.7 },
    Sidebar = { Fill = { Color = "Text", Alpha = 0.05 }, Line = { Color = "GoldDeep", Alpha = 0.6 } },
    Brand = { IconColor = "Gold", Line = { Color = "Gold", Alpha = 0.5 } },
    Search = { IconColor = "Text" },
    Back = { IconColor = "Text" },
    Nav = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "Pane", Alpha = 0.7 },
      HoverFill = { Color = "Text", Alpha = 0.06 },
    },
    Header = { Close = { Color = "Text", HoverColor = "CloseGlow" } },
    Content = {
      Card = { Color = "Text", Alpha = 0.04 },
      Divider = { Color = "Text", Alpha = 0.14 },
      Hover = { Color = "Text", Alpha = 0.06 },
    },
    Footer = { Line = { Color = "GoldDeep", Alpha = 0.6 } },
    Cards = {
      Fill = { Color = "Text", Alpha = 0.04 }, HoverFill = { Color = "Text", Alpha = 0.09 },
      Edge = { Color = "Text", Alpha = 0.28 }, SelectedEdge = { Color = "Gold", Alpha = 0.9 },
    },
    Categories = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "Pane", Alpha = 0.7 },
      HoverFill = { Color = "Text", Alpha = 0.06 },
    },
    BagCategories = {
      Fill = { Color = "Text", Alpha = 0.04 },
      HoverFill = { Color = "Text", Alpha = 0.06 },
    },
  },

  Controls = {
    ScrollBar = {
      Track = { Color = "Text", Alpha = 0.08 }, Thumb = { Color = "Glass", Alpha = 0.8 },
      ThumbHover = { Color = "Sky", Alpha = 0.9 }, ThumbDrag = { Color = "Aqua", Alpha = 0.9 },
    },
    Toggle = {
      On = { Color = "Hot", Alpha = 0.8 }, Edge = { Color = "Glass", Alpha = 0.7 },
      Knob = { Color = "Text" }, KnobOn = { Color = "White" }, Hover = { Color = "Text", Alpha = 0.07 },
    },
    Button = {
      Plain = {
        Fill = plate("AeroGlassButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plate("AeroGlassButtonPlain", "White"),
        PressedFill = plate("AeroGlassButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("AeroGlassButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plate("AeroGlassButton", "White"),
        PressedFill = plate("AeroGlassButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("AeroGlassButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plate("AeroGlassButtonDanger", "White"),
        PressedFill = plate("AeroGlassButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "Glass" } },
    Slider = { Fill = { Color = "Hot" }, Thumb = { Color = "Sky" }, ThumbHover = { Color = "White" } },
    Dropdown = { Edge = { Color = "Glass" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = glass(),
      Edge = { Color = "Glass", Alpha = 0.7 },
      HoverFill = { Color = "Pane", Alpha = 0.8 },
      Check = { Color = "Gold" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Gold" }, Line = { Color = "GoldDeep", Alpha = 0.6 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "Hot", Alpha = 0.14 },
    },
    Dialog = {
      Card = glass(),
      Edge = { Color = "Glass", Alpha = 0.7 },
    },
  },

  Vendor = {
    Highlight = { 0.40, 0.78, 1, 0.12 },
    CardFill = { 0.96, 0.98, 1, 0.04 },
    CardHover = { 0.96, 0.98, 1, 0.08 },
  },

  -- Item buttons set into the glass: the icon cropped, a glass edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.02, 0.05, 0.08, 0.92 }, BorderColor = { 0.30, 0.55, 0.72, 0.85 }, EdgeSize = 1 },
    Highlight = { Color = { 0.40, 0.78, 1, 0.16 } },
    Pushed = { Color = { 0.40, 0.78, 1, 0.28 } },
  },
})
