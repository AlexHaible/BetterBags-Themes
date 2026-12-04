local _, ns = ...

-- Races - Tauren, for BetterBags Next: Thunder Bluff at golden hour. The wiki (warcraft.wiki.gg: Thunder Bluff, Tauren,
-- Earth Mother, Mulgore, Kodo) says of it "four towering mesas or rises", "long bridges of wood and rope span the chasms
-- between the mesas", "each mesa is topped with tents, longhouses, colorfully painted totems, and spirit lodges"; "the
-- totem poles of the tauren people represent a link to their past", with "a branch with feathers, beads, and bits of bone
-- tied around it"; the Earth Mother's "eyes are the sun (An'she) and the White Lady (Mu'sha)"; Mulgore's "green,
-- verdant plains" "framed by big tauren totems and windmills"; kodos have "a large horn
-- that sprouts from their nose" and "a special bond with the benevolent tauren race". The pages name no palette, no emblem,
-- no painted pattern, no drums or hide tents and no stampede of spirit kodos: the palette (tanned hide, carved wood, red
-- ochre, turquoise, bone, sun gold), the stepped and chevron paint, the emblem (the Earth Mother's two eyes, the sun and the
-- moon, under a pair of horns) and the spirit stampede are this theme's own design, and no game crest or art is copied.
--   At rest: a body of tanned hide stretched on its frame (a soft leather grain, faint painted bands), dark enough for
--     cream text; down the inner side a carved, painted totem pole lashed with leather thong, its hem of hide eyeleted and
--     laced to it; along the top a painted lintel pole (stepped triangles, lashings, a feather or two tied on and lying
--     along it), along the bottom a lashed lower pole; solid lashed joints of two crossed poles on the corners. By the
--     title the theme's own emblem: the sun and the moon in a ring of painted wood under bone horns, the sun-gold glow
--     behind it pulsing. In the feather a Thunder Bluff windmill, its hide-sailed blades turning slowly, a horned kodo
--     skull leaning at its foot, sun glow behind; golden grass seeds and dust drift down the feather and faintly behind the
--     items on Mulgore's wind, spirit motes among them. Tabs of painted hide on a lashed wooden end, the chosen one with a
--     turquoise paint band and a bead; buttons of painted wood, plain hide, and red ochre for danger.
--   Opening and closing (this addon's ns.Stampede, Stampede.lua): a carved totem pole rises out of the ground, its bird
--     cap opening its wings, and the hide stretches out from it across the bag, laced to its frame; closing, a stampede of
--     spirit kodos thunders across it and tramples it, torn hide, into the dust.
--   Display text in Ribeye (titles; Brian J. Bonislawsky, Astigmatic) and Bree Serif (sections, tabs; TypeTogether),
--     fonts/tauren, both SIL Open Font License, Latin alphabets only, so other locales draw the client's font; text a warm
--     cream, every line with a dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_tauren.py's; ornaments are drawn for a bag whose inner side is on the left (the
-- backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "Tauren\\"
local FONTS = ns.FONTS .. "tauren\\"
-- The locales whose alphabets Ribeye and Bree Serif cover (Latin).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in Ribeye (carved display, for large text) or Bree Serif (sturdy and readable, for smaller text).
local function titled(size, color, shadow)
  return { File = FONTS .. "Ribeye-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

local function cut(size, color, shadow)
  return { File = FONTS .. "BreeSerif-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (painted wood, hide, red ochre), in three pieces whatever its width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- Tanned hide, tiled at its own size, for every surface.
local function hide()
  return { Texture = "TaurenBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

ns.RegisterNextTheme({
  Name = "RacesTauren",
  DisplayName = "Races - Tauren",
  Description = "Thunder Bluff's painted hide and carved totems: a totem pole rises and the hide stretches out from "
    .. "it; a stampede of spirit kodos tramples it into the dust.",

  Palette = {
    Body = { 0.4, 0.285, 0.175, 1 },
    Hide = { 0.4, 0.285, 0.175, 1 },
    Stone = { 0.4, 0.285, 0.175, 1 },
    StoneLight = { 0.62, 0.45, 0.27, 1 },
    StoneShade = { 0.1, 0.06, 0.03, 1 },
    -- A warm golden-hour light over the top of the body, blended.
    Wash = { 1, 0.8, 0.42, 0.06 },
    Feather = { 0.13, 0.08, 0.045, 0.9 },
    -- Sun gold where Default is gold, turquoise where it is lavender; the pole's wood, red ochre, bone, the Earth Mother's
    -- two eyes (the sun, the moon), the sky and the spirit herd's blue.
    Gold = { 0.92, 0.7, 0.32, 1 },
    GoldLight = { 1, 0.86, 0.5, 1 },
    Sun = { 0.98, 0.76, 0.32, 1 },
    SunLight = { 1, 0.9, 0.62, 1 },
    Moon = { 0.7, 0.8, 0.95, 1 },
    Sky = { 0.45, 0.66, 0.85, 1 },
    Spirit = { 0.62, 0.86, 1, 1 },
    Lavender = { 0.55, 0.86, 0.82, 1 },
    Bone = { 0.9, 0.85, 0.72, 1 },
    Cream = { 0.93, 0.86, 0.7, 1 },
    Wood = { 0.36, 0.22, 0.12, 1 },
    WoodDark = { 0.2, 0.12, 0.07, 1 },
    Tarnish = { 0.62, 0.45, 0.25, 1 },
    Ochre = { 0.72, 0.3, 0.16, 1 },
    Turquoise = { 0.25, 0.68, 0.66, 1 },
    TurquoiseLight = { 0.5, 0.9, 0.85, 1 },
    TurquoiseDeep = { 0.1, 0.34, 0.33, 1 },
    Leather = { 0.5, 0.34, 0.2, 1 },
    LeatherLight = { 0.72, 0.52, 0.32, 1 },
    Sand = { 0.82, 0.66, 0.42, 1 },
    Dust = { 0.62, 0.48, 0.32, 1 },
    Seed = { 0.95, 0.78, 0.4, 1 },
    Text = { 0.93, 0.86, 0.7, 1 },
    TextSoft = { 0.84, 0.76, 0.6, 1 },
    Muted = { 0.7, 0.6, 0.48, 1 },
    Alarm = { 1, 0.55, 0.38, 1 },
    SearchHint = { 0.76, 0.66, 0.52, 1 },
    Shadow = { 0.04, 0.02, 0.01, 0.9 },
    Tab = { 0.3, 0.2, 0.12, 0.95 },
    TabSelected = { 0.42, 0.3, 0.18, 0.97 },
    Card = { 0.3, 0.2, 0.12, 0.98 },
    Scrim = { 0.06, 0.03, 0.015, 0.5 },
    SearchFill = { 0.16, 0.1, 0.06, 0.95 },
    SearchFillFocus = { 0.2, 0.13, 0.08, 0.97 },
    ButtonIcon = { 0.93, 0.86, 0.7, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 1, 0.86, 0.5, 1 },
    Warbank = { 0.45, 0.72, 1, 1 },
    WarbankWash = { 0.15, 0.3, 0.55, 0.18 },
    Guild = { 0.6, 0.9, 0.4, 1 },
    GuildWash = { 0.18, 0.4, 0.15, 0.18 },
    ControlFill = { 0.17, 0.105, 0.06, 1 },
    ControlHover = { 0.22, 0.14, 0.08, 1 },
    ControlPressed = { 0.12, 0.07, 0.04, 1 },
    Track = { 0.45, 0.31, 0.19, 1 },
    Danger = { 0.78, 0.28, 0.17, 1 },
    Emerald = { 0.6, 0.9, 0.4, 1 },
    Sidebar = { 0.93, 0.86, 0.7, 0.05 },
    Gain = { 0.62, 0.92, 0.5, 1 },
    Capped = { 1, 0.55, 0.38, 1 },
    Unaffordable = { 1, 0.55, 0.38, 1 },
  },

  Textures = {
    TaurenBody = ART .. "body.png",
    TaurenFrame = ART .. "frame.png",
    TaurenFrameOuter = ART .. "frame_outer.png",
    TaurenTop = ART .. "top.png",
    TaurenBase = ART .. "base.png",
    TaurenCrest = ART .. "crest.png",
    TaurenGlow = ART .. "glow.png",
    TaurenWindmill = ART .. "windmill.png",
    TaurenBlades = ART .. "blades.png",
    TaurenSkull = ART .. "skull.png",
    TaurenSeed = ART .. "seed.png",
    TaurenEmber = ART .. "ember.png",
    TaurenMote = ART .. "mote.png",
    TaurenGlint = ART .. "glint.png",
    TaurenCornerTL = ART .. "corner_tl.png",
    TaurenCornerTR = ART .. "corner_tr.png",
    TaurenCornerBL = ART .. "corner_bl.png",
    TaurenCornerBR = ART .. "corner_br.png",
    TaurenTab = ART .. "tab.png",
    TaurenTabSelected = ART .. "tab_selected.png",
    TaurenButton = ART .. "button.png",
    TaurenButtonPlain = ART .. "button_plain.png",
    TaurenButtonDanger = ART .. "button_danger.png",
    TaurenEdge = ART .. "edge.png",
    TaurenLine = ART .. "line.png",
    -- The stampede engine's art (opening and closing).
    TaurenTotem = ART .. "totem.png",
    TaurenTotemCap = ART .. "totem_cap.png",
    TaurenLace = ART .. "lace.png",
    TaurenDust = ART .. "dust.png",
    TaurenSun = ART .. "sun.png",
    TaurenKodo = ART .. "kodo.png",
    TaurenTrail = ART .. "trail.png",
    TaurenSettle = ART .. "settle.png",
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = titled(25, "Text"),
    Section = cut(15, "Text"),
    SectionRecent = cut(15, "Gold"),
    SectionFree = cut(14, "Muted"),
    Count = { Color = "Muted" },
    Tab = cut(13, "Text"),
    TabSelected = cut(13, "TurquoiseLight"),
    Footer = { Color = "TextSoft" },
    Empty = titled(20, "Muted"),
    DragHint = { Color = "Text", Shadow = DARK_SHADOW },
    ConfirmTitle = titled(20, "Gold"),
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
    LinkHover = { Color = "TurquoiseLight" },
    MenuItem = { Color = "Text" },
    MenuItemSelected = { Color = "Gold" },
    DialogTitle = titled(20, "Gold"),
    DialogText = { Color = "TextSoft" },
    TopTab = cut(14, "Muted", false),
    TopTabHover = cut(14, "TextSoft", false),
    TopTabSelected = cut(14, "Gold", false),
    SettingsBrand = titled(25, "Text"),
    SettingsNavGroup = cut(13, "Gold", false),
    SettingsNav = { Color = "TextSoft" },
    SettingsNavHover = { Color = "Text" },
    SettingsNavSelected = { Color = "Text" },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = titled(28, "Text"),
    SettingsDescription = { Color = "TextSoft" },
    SettingsSection = cut(14, "Gold", false),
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
    -- The title starts past the emblem (a full bag) and the corner cap (a small one).
    TitleInset = 16,
  },

  Motion = {
    -- The stampede overlays the panel, so the plain slide under it is quick; sections settle into place hard.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.36, Stagger = 0.035 },
    Ease = { Cascade = "outCubic" },
    Rise = 10,
  },

  Panel = {
    Fill = hide(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "BLEND" },
    Edge = false,
    DropGlow = { Color = "Sun", Alpha = 0.14, BlendMode = "ADD" },
    Ornaments = {
      -- A full bag: the totem pole down its inner side over its edge, the lintel inside its top, the lashed lower pole
      -- along its bottom; by the title the sun and moon emblem, a sun-gold glow pulsing behind it.
      { Texture = "TaurenFrame", Point = "INNER", Width = 32, Tile = 128, X = -16, SubLevel = 2, Sizes = "Full" },
      { Texture = "TaurenTop", Point = "TOP", Height = 32, Tile = 128, SubLevel = 3, Sizes = "Full" },
      { Texture = "TaurenBase", Point = "BOTTOM", Height = 16, Tile = 128, SubLevel = 3, Sizes = "Full" },
      { Texture = "TaurenGlow", Point = "TOPINNER", Width = 150, Height = 150, X = -75, Y = -43, Color = "Sun",
        BlendMode = "ADD", SubLevel = 4, Sizes = "Full", Motion = { Pulse = { 0.14, 0.36 }, Period = 3 } },
      { Texture = "TaurenCrest", Point = "TOPINNER", Width = 60, Height = 60, X = -30, Y = 2, SubLevel = 6,
        Sizes = "Full" },
      -- In the feather: a windmill, its blades turning slowly, sun glow behind it; a kodo skull leaning at the foot.
      { Texture = "TaurenGlow", Point = "TOPINNER", Width = 150, Height = 150, X = -150, Y = 96, Color = "Sun",
        Alpha = 0.45, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full",
        Motion = { Pulse = { 0.25, 0.5 }, Period = 3.4 } },
      { Texture = "TaurenWindmill", Point = "TOPINNER", Width = 104, Height = 104, X = -127, Y = 120,
        Layer = "BACKGROUND", SubLevel = 6, Sizes = "Full" },
      { Texture = "TaurenBlades", Point = "TOPINNER", Width = 104, Height = 104, X = -127, Y = 120,
        Layer = "BACKGROUND", SubLevel = 7, Sizes = "Full", Motion = { Spin = 1, Period = 16 } },
      { Texture = "TaurenSkull", Point = "BOTTOMINNER", Width = 64, Height = 64, X = -104, Y = -6,
        Layer = "ARTWORK", SubLevel = 1, Sizes = "Full" },
      -- A lashed joint where the pole meets the bottom pole.
      { Texture = "TaurenCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Full" },
      -- A small bag: the pole down both sides (the outer side its own art, lit from the top left), the lintel along its
      -- top, the lower pole along its bottom, a solid lashed joint at each corner over the ends.
      { Texture = "TaurenFrame", Point = "INNER", Width = 32, Tile = 128, X = -16, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "TaurenFrameOuter", Point = "OUTER", Width = 32, Tile = 128, X = -16, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "TaurenTop", Point = "TOP", Height = 32, Tile = 128, Y = -8, Start = 20, End = 20, SubLevel = 3,
        Sizes = "Small" },
      { Texture = "TaurenBase", Point = "BOTTOM", Height = 16, Tile = 128, Y = 4, Start = 20, End = 20,
        SubLevel = 3, Sizes = "Small" },
      { Texture = "TaurenCornerTL", Point = "TOPINNER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "TaurenCornerTR", Point = "TOPOUTER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "TaurenCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "TaurenCornerBR", Point = "BOTTOMOUTER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
    },
    -- Golden grass seeds and dust drifting down the feather on Mulgore's wind, out into the world, a few spirit motes
    -- among them and a few seeds behind the items, a gust now and then (BetterBags' NextSnow). Appearance > Animation >
    -- Snow, Leaves and Stars turns them off.
    Snow = {
      Flakes = {
        { Where = "Feather", Texture = "TaurenSeed", Count = 9, Size = { 10, 17 }, Fall = { 12, 26 }, Drift = 14,
          Wobble = { 9, 0.5 }, Alpha = { 0.65, 1 }, Colors = { "White" }, BlendMode = "BLEND" },
        { Where = "Feather", Texture = "TaurenMote", Count = 12, Size = { 3, 7 }, Fall = { 8, 18 }, Drift = 10,
          Wobble = { 6, 0.4 }, Alpha = { 0.3, 0.7 }, Colors = { "Sun", "SunLight", "Sand" }, BlendMode = "ADD" },
        { Where = "Feather", Texture = "TaurenMote", Count = 4, Size = { 3, 6 }, Fall = { 6, 14 }, Drift = 6,
          Wobble = { 5, 0.35 }, Alpha = { 0.3, 0.65 }, Colors = { "Spirit", "Moon" }, BlendMode = "ADD" },
        { Where = "Body", Texture = "TaurenSeed", Count = 3, Size = { 9, 13 }, Fall = { 8, 14 }, Drift = 8,
          Wobble = { 6, 0.3 }, Alpha = { 0.12, 0.26 }, Colors = { "White" }, BlendMode = "BLEND" },
        { Where = "Body", Texture = "TaurenMote", Count = 5, Size = { 3, 5 }, Fall = { 6, 12 }, Drift = 6,
          Wobble = { 5, 0.3 }, Alpha = { 0.1, 0.2 }, Colors = { "Sun", "Sand" }, BlendMode = "ADD" },
      },
      Gusts = { Every = 16, Time = 2.4, Strength = 56 },
    },
    -- Opening (a carved totem pole rising out of the ground and the hide stretching out from it, laced to its frame) and
    -- closing (a stampede of spirit kodos trampling it, torn hide, into the dust): this addon's Stampede,
    -- themes/next/Stampede.lua.
    Stampede = {
      Open = {
        Reveal = { 0.66, 0.86 },
        -- Over 0.15 s: what the panel draws over its fill shows as the hide goes (0.09 s was two or three frames).
        Away = { 0.86, 1.01 },
        Margin = 50,
        Totem = { Texture = "TaurenTotem", Cap = "TaurenTotemCap", Color = "White", Width = 44, CapWidth = 96,
          CapHeight = 48, Time = { 0, 0.36 }, Overshoot = 10 },
        Pelt = { Texture = "TaurenBody", Color = "White", Tile = 256, Cell = 24, Time = { 0.28, 0.64 }, Stretch = 0.06, Bow = 30,
          Lag = 0.08 },
        Laces = { Texture = "TaurenLace", Color = "White", Count = 7, Width = 3, Time = { 0.28, 0.62 } },
        Dust = { Texture = "TaurenDust", Colors = { "Bone", "Cream" }, Alpha = 0.7, Count = 20, Size = { 30, 70 },
          Life = 0.6, Rise = 60, Drift = 50 },
        Sun = { Texture = "TaurenSun", Color = "Sun", Alpha = 0.6, BlendMode = "ADD", Width = 140, Time = { 0.6, 0.8 } },
      },
      Close = {
        -- The slab up over 0.15 s (the items and title went in a frame over 0.03), the panel gone under it after, and
        -- the herd only then, so no trampled gap shows it.
        Hide = 0.22,
        Vanish = { 0.15, 0.2 },
        Margin = 40,
        Slab = { Texture = "TaurenBody", Color = "White", Tile = 256, In = { 0, 0.15 }, Cell = 56, Jitter = 0.3 },
        Kodos = { Texture = "TaurenKodo", Frames = 4, FrameRate = 14, Color = "Spirit", Alpha = 0.8, BlendMode = "ADD",
          Size = { 90, 130 }, Speed = { 1100, 1500 }, Time = { 0.2, 0.62 }, Bob = 6,
          Trail = { Texture = "TaurenTrail", Color = "Spirit", Alpha = 0.45, Length = 160 } },
        Trample = { Fly = 220, Spin = 540, Gravity = 1600, Squash = 0.6, Life = 0.45 },
        Dust = { Texture = "TaurenDust", Colors = { "Bone", "Cream" }, Alpha = 0.7, Count = 40, Size = { 40, 110 },
          Life = 0.7, Rise = 40, Drift = 120, Growth = 1.8 },
        Settle = { Texture = "TaurenSettle", Color = "Bone", Alpha = 0.8, Height = 60, Time = { 0.82, 1.42 } },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "Sun", Alpha = 0.14, X = 24, Y = 14, BlendMode = "ADD" },
    -- A thin sun-gold line out of the window, and a glint gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Gold", BlendMode = "BLEND",
      Glow = { { 0, 0.9 }, { 2, 0.25 }, { -2, 0.25 } } },
    Spark = { Texture = "TaurenGlint", Size = 22, Growth = 8, Color = "SunLight", BlendMode = "ADD" },
    Cloud = false,
    Buttons = { Color = "Text", HoverColor = "TurquoiseLight", ArtColor = "Art", ArtHoverColor = "White" },
  },

  Search = {
    Edge = { Color = "Gold", Size = 1, Idle = 0.3, Hover = 0.55, Focus = 0.9 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "TurquoiseLight" },
  },

  Sections = {
    Line = { Color = "Gold", From = 0.5, To = 0, Size = 1 },
    Highlight = { Color = "Sun", From = 0.07, To = 0 },
  },

  Tabs = {
    Fill = { Texture = "TaurenTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "TaurenTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Turquoise", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Gold", Inner = 0.1, Outer = 0.5, Size = 1 },
  },

  -- Sun light, dust and a little spirit blue.
  Sparkles = {
    Texture = "TaurenEmber",
    BlendMode = "ADD",
    Colors = { "Sun", "SunLight", "Sand", "Spirit" },
    TwinkleSpeed = 4,
    TwinkleDepth = 0.5,
    Shrink = 0.3,
  },

  Chain = { Color = "Gold", BeadColor = "GoldLight", KnotColor = "Turquoise" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.45 } },

  Dock = {
    Card = hide(),
    Glow = { Color = "Gold" },
  },

  Currency = {
    Bar = { Track = { Color = "Text", Alpha = 0.15 }, Fill = { Color = "Turquoise", Alpha = 0.8 },
      Capped = { Color = "Ochre" } },
    Hover = { Color = "Text", Alpha = 0.06 },
    Drop = { Color = "Gold", Alpha = 0.4 },
    Slot = { Color = "Text" },
    Tracker = {
      Fill = hide(),
      Edge = { Color = "Leather", Alpha = 0.7 },
    },
  },

  Settings = {
    Fill = hide(),
    Wash = false,
    Edge = { Color = "Leather", Alpha = 0.7 },
    Sidebar = { Fill = { Color = "Text", Alpha = 0.05 }, Line = { Color = "Leather", Alpha = 0.6 } },
    Brand = { IconColor = "Gold", Line = { Color = "Gold", Alpha = 0.5 } },
    Search = { IconColor = "Text" },
    Back = { IconColor = "Text" },
    Nav = {
      Indicator = { Color = "Turquoise" },
      SelectedFill = { Color = "TurquoiseDeep", Alpha = 0.4 },
      HoverFill = { Color = "Text", Alpha = 0.06 },
    },
    Header = { Close = { Color = "Text", HoverColor = "TurquoiseLight" } },
    Content = {
      Card = { Color = "Text", Alpha = 0.04 },
      Divider = { Color = "Text", Alpha = 0.14 },
      Hover = { Color = "Text", Alpha = 0.06 },
    },
    Footer = { Line = { Color = "Leather", Alpha = 0.6 } },
    Cards = {
      Fill = { Color = "Text", Alpha = 0.04 }, HoverFill = { Color = "Text", Alpha = 0.09 },
      Edge = { Color = "Text", Alpha = 0.28 }, SelectedEdge = { Color = "Turquoise", Alpha = 0.9 },
    },
    Categories = {
      Indicator = { Color = "Turquoise" },
      SelectedFill = { Color = "TurquoiseDeep", Alpha = 0.4 },
      HoverFill = { Color = "Text", Alpha = 0.06 },
    },
    BagCategories = {
      Fill = { Color = "Text", Alpha = 0.04 },
      HoverFill = { Color = "Text", Alpha = 0.06 },
    },
  },

  Controls = {
    ScrollBar = {
      Track = { Color = "Text", Alpha = 0.08 }, Thumb = { Color = "Leather", Alpha = 0.8 },
      ThumbHover = { Color = "LeatherLight", Alpha = 0.9 }, ThumbDrag = { Color = "Turquoise", Alpha = 0.9 },
    },
    Toggle = {
      On = { Color = "TurquoiseDeep", Alpha = 0.95 }, Edge = { Color = "Leather", Alpha = 0.7 },
      Knob = { Color = "Text" }, KnobOn = { Color = "White" }, Hover = { Color = "Text", Alpha = 0.07 },
    },
    Button = {
      Plain = {
        Fill = plate("TaurenButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plate("TaurenButtonPlain", "White"),
        PressedFill = plate("TaurenButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("TaurenButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plate("TaurenButton", "White"),
        PressedFill = plate("TaurenButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("TaurenButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plate("TaurenButtonDanger", "White"),
        PressedFill = plate("TaurenButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "StoneLight" } },
    Slider = { Fill = { Color = "Turquoise" }, Thumb = { Color = "LeatherLight" }, ThumbHover = { Color = "White" } },
    Dropdown = { Edge = { Color = "StoneLight" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = hide(),
      Edge = { Color = "Leather", Alpha = 0.7 },
      HoverFill = { Color = "TurquoiseDeep", Alpha = 0.4 },
      Check = { Color = "Turquoise" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Turquoise" }, Line = { Color = "Leather", Alpha = 0.6 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "Sun", Alpha = 0.12 },
    },
    Dialog = {
      Card = hide(),
      Edge = { Color = "Leather", Alpha = 0.7 },
    },
  },

  Vendor = {
    Highlight = { 0.98, 0.76, 0.32, 0.1 },
    CardFill = { 0.93, 0.86, 0.7, 0.04 },
    CardHover = { 0.93, 0.86, 0.7, 0.08 },
  },

  -- Item buttons set into the hide: the icon cropped, a dark leather edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.06, 0.035, 0.02, 0.92 }, BorderColor = { 0.68, 0.5, 0.3, 0.85 }, EdgeSize = 1 },
    Highlight = { Color = { 0.98, 0.76, 0.32, 0.18 } },
    Pushed = { Color = { 0.98, 0.76, 0.32, 0.3 } },
  },
})
