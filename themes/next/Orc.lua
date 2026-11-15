local _, ns = ...

-- Races - Orc, for BetterBags Next: Orgrimmar, where "spiked metal towers line the city's streets", rebuilt in "iron
-- and stone", "guarded by stout walls, massive gates, and tall towers", "the red-and-black banners of the Horde" on every
-- post; a people of war drums, clans and axes, "prizing blood and honor above all things" (warcraft.wiki.gg: Orgrimmar,
-- Orc, Orc (playable)). Asked: "we need to make another really, really fancy theme for orcs. do some research on orc
-- architecture (orgrimmar, spiked iron, hide and timber, war banners), and make it really glam like the others, with
-- cool open and close animations (maybe open is a war drum beat shaking the window into place with spikes slamming out,
-- and close is a giant axe cleaving it in half?) be super creative here. go nuts."
--   At rest: a body of dark tanned hide, dark so text reads; a frame of charred timber and black iron: down the inner side
--     a timber post bound in iron bands with short spikes jutting out, along the top a black iron band of rivets and
--     upward spikes on a timber beam, along the bottom a lashed timber log; solid iron caps on the corners, each with a
--     spike. By the title the theme's own emblem (not the Horde's crest): a war drum's laced hide head with a red
--     three-claw clan mark, two crossed axes behind it, an ember light breathing behind it. In the feather a war drum
--     thumping near the top, a pair of crossed axes, and an iron brazier at the foot, its fire flickering; ash and
--     embers drift down the feather and faintly behind the items. Tabs blood red and black, notched like a war banner's
--     tail (no hanging cloth); buttons of red and iron.
--   Opening and closing (this addon's ns.Wardrum, Wardrum.lua): war drums beat the bag into place, each beat punching
--     its hide up toward full size and shaking it, a shockwave and dust going out, timber beams slammed in along its
--     sides, and on the last beat iron spikes slam out all round it. Closing, a giant war axe swings down and strikes its
--     top, drives down through it, and the bag splits in two along a jagged cut, the halves falling apart, splinters and
--     sparks flying.
--   Display text in Metal Mania (titles; Open Window) and Alegreya Sans SC Bold (sections, tabs; Juan Pablo del
--     Peral, Huerta Tipografica), fonts/orc, both SIL Open Font License, Latin
--     alphabets only, so other locales draw the client's font; text a bone ivory, its accents ember, every line with a
--     dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_orc.py's; ornaments are drawn for a bag whose inner side is on the left (the
-- backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "Orc\\"
local FONTS = ns.FONTS .. "orc\\"
-- The locales whose alphabets Metal Mania and Alegreya Sans SC Bold cover (Latin).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in Metal Mania (heavy and rugged, for large text) or Alegreya Sans SC Bold (sturdy, for smaller text).
local function titled(size, color, shadow)
  return { File = FONTS .. "MetalMania-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

local function cut(size, color, shadow)
  return { File = FONTS .. "AlegreyaSansSC-Bold.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (red and iron, iron, deep red), in three pieces whatever its width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- Dark tanned hide, tiled at its own size, for every surface.
local function hide()
  return { Texture = "OrcBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

ns.RegisterNextTheme({
  Name = "RacesOrc",
  DisplayName = "Races - Orc",
  Description = "Orgrimmar's spiked iron, hide and timber: beaten into place by war drums as spikes slam out, cleaved "
    .. "in two by a giant axe.",

  Palette = {
    Body = { 0.17, 0.11, 0.08, 1 },
    Stone = { 0.17, 0.11, 0.08, 1 },
    StoneLight = { 0.38, 0.26, 0.18, 1 },
    StoneShade = { 0.06, 0.04, 0.03, 1 },
    -- An ember light over the top of the body, blended.
    Wash = { 1, 0.45, 0.2, 0.06 },
    Feather = { 0.06, 0.04, 0.03, 0.9 },
    -- Ember where Default is gold, bone where it is lavender; Horde red, iron, flame, ash and dust.
    Gold = { 0.95, 0.52, 0.22, 1 },
    GoldLight = { 1, 0.74, 0.42, 1 },
    Lavender = { 0.93, 0.86, 0.72, 1 },
    Bone = { 0.93, 0.87, 0.75, 1 },
    Ember = { 1, 0.42, 0.14, 1 },
    Flame = { 1, 0.6, 0.22, 1 },
    HordeRed = { 0.78, 0.12, 0.08, 1 },
    Blood = { 0.55, 0.06, 0.04, 1 },
    Iron = { 0.46, 0.45, 0.46, 1 },
    IronLight = { 0.72, 0.7, 0.67, 1 },
    Ash = { 0.62, 0.58, 0.54, 1 },
    Dust = { 0.66, 0.5, 0.36, 1 },
    -- The drums' shockwave and the axe's swing, softened.
    Shock = { 1, 0.62, 0.32, 0.8 },
    Text = { 0.95, 0.9, 0.8, 1 },
    TextSoft = { 0.85, 0.79, 0.7, 1 },
    Muted = { 0.66, 0.58, 0.5, 1 },
    Alarm = { 1, 0.5, 0.36, 1 },
    SearchHint = { 0.74, 0.66, 0.58, 1 },
    Shadow = { 0.02, 0.012, 0.008, 0.9 },
    Tab = { 0.17, 0.11, 0.08, 0.95 },
    TabSelected = { 0.32, 0.1, 0.07, 0.97 },
    Card = { 0.17, 0.11, 0.08, 0.98 },
    Scrim = { 0.04, 0.02, 0.01, 0.5 },
    SearchFill = { 0.08, 0.05, 0.035, 0.95 },
    SearchFillFocus = { 0.12, 0.08, 0.055, 0.97 },
    ButtonIcon = { 0.95, 0.9, 0.8, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 1, 0.74, 0.42, 1 },
    Warbank = { 0.45, 0.72, 1, 1 },
    WarbankWash = { 0.15, 0.3, 0.55, 0.18 },
    Guild = { 0.6, 0.9, 0.4, 1 },
    GuildWash = { 0.18, 0.4, 0.15, 0.18 },
    ControlFill = { 0.08, 0.05, 0.035, 1 },
    ControlHover = { 0.13, 0.085, 0.06, 1 },
    ControlPressed = { 0.05, 0.03, 0.02, 1 },
    Track = { 0.36, 0.25, 0.18, 1 },
    Danger = { 0.85, 0.22, 0.16, 1 },
    Emerald = { 0.6, 0.9, 0.4, 1 },
    Sidebar = { 0.95, 0.9, 0.8, 0.04 },
    Gain = { 0.62, 0.92, 0.5, 1 },
    Capped = { 1, 0.5, 0.36, 1 },
    Unaffordable = { 1, 0.5, 0.36, 1 },
  },

  Textures = {
    OrcBody = ART .. "body.png",
    OrcFrame = ART .. "frame.png",
    OrcFrameOuter = ART .. "frame_outer.png",
    OrcTop = ART .. "top.png",
    OrcBase = ART .. "base.png",
    OrcCrest = ART .. "crest.png",
    OrcGlow = ART .. "glow.png",
    OrcDrum = ART .. "drum.png",
    OrcAxes = ART .. "axes.png",
    OrcBrazier = ART .. "brazier.png",
    OrcFire = ART .. "fire.png",
    OrcEmber = ART .. "ember.png",
    OrcMote = ART .. "mote.png",
    OrcGlint = ART .. "glint.png",
    OrcCornerTL = ART .. "corner_tl.png",
    OrcCornerTR = ART .. "corner_tr.png",
    OrcCornerBL = ART .. "corner_bl.png",
    OrcCornerBR = ART .. "corner_br.png",
    OrcTab = ART .. "tab.png",
    OrcTabSelected = ART .. "tab_selected.png",
    OrcButton = ART .. "button.png",
    OrcButtonPlain = ART .. "button_plain.png",
    OrcButtonDanger = ART .. "button_danger.png",
    OrcEdge = ART .. "edge.png",
    OrcLine = ART .. "line.png",
    -- The war drum engine's art (opening and closing).
    OrcBeam = ART .. "beam.png",
    OrcSpike = ART .. "spike.png",
    OrcShock = ART .. "shock.png",
    OrcDust = ART .. "dust.png",
    OrcAxe = ART .. "axe.png",
    OrcTrail = ART .. "trail.png",
    OrcGash = ART .. "gash.png",
    OrcSpark = ART .. "spark.png",
    OrcChip = ART .. "chip.png",
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = titled(27, "Text"),
    Section = cut(15, "Text"),
    SectionRecent = cut(15, "Gold"),
    SectionFree = cut(14, "Muted"),
    Count = { Color = "Muted" },
    Tab = cut(13, "Text"),
    TabSelected = cut(13, "GoldLight"),
    Footer = { Color = "TextSoft" },
    Empty = titled(21, "Muted"),
    DragHint = { Color = "Text", Shadow = DARK_SHADOW },
    ConfirmTitle = titled(21, "Gold"),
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
    DialogTitle = titled(21, "Gold"),
    DialogText = { Color = "TextSoft" },
    TopTab = cut(14, "Muted", false),
    TopTabHover = cut(14, "TextSoft", false),
    TopTabSelected = cut(14, "Gold", false),
    SettingsBrand = titled(27, "Text"),
    SettingsNavGroup = cut(13, "Gold", false),
    SettingsNav = { Color = "TextSoft" },
    SettingsNavHover = { Color = "Text" },
    SettingsNavSelected = { Color = "Text" },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = titled(30, "Text"),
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
    -- The war drums overlay the panel, so the plain slide under it is quick; sections settle into place hard.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.36, Stagger = 0.035 },
    Ease = { Cascade = "outCubic" },
    Rise = 10,
  },

  Panel = {
    Fill = hide(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "BLEND" },
    Edge = false,
    DropGlow = { Color = "Ember", Alpha = 0.18, BlendMode = "ADD" },
    Ornaments = {
      -- A full bag: the iron-bound timber post down its inner side over its edge, the spiked iron band inside its top,
      -- the lashed log along its bottom; by the title the war drum emblem, an ember light breathing behind it.
      { Texture = "OrcFrame", Point = "INNER", Width = 24, Tile = 192, X = -12, SubLevel = 2, Sizes = "Full" },
      { Texture = "OrcTop", Point = "TOP", Height = 24, Tile = 96, SubLevel = 3, Sizes = "Full" },
      { Texture = "OrcBase", Point = "BOTTOM", Height = 12, Tile = 96, SubLevel = 3, Sizes = "Full" },
      { Texture = "OrcGlow", Point = "TOPINNER", Width = 150, Height = 150, X = -75, Y = -43, Color = "Ember",
        BlendMode = "ADD", SubLevel = 4, Sizes = "Full", Motion = { Pulse = { 0.16, 0.38 }, Period = 2.4 } },
      { Texture = "OrcCrest", Point = "TOPINNER", Width = 60, Height = 60, X = -30, Y = 2, SubLevel = 6,
        Sizes = "Full" },
      -- In the feather: a war drum near the top, thumping; a pair of crossed axes; an iron brazier at the foot, its fire
      -- flickering in its own glow.
      { Texture = "OrcDrum", Point = "TOPINNER", Width = 52, Height = 52, X = -96, Y = 70, Layer = "BACKGROUND",
        SubLevel = 6, Sizes = "Full", Motion = { Bob = 2, Period = 0.8 } },
      { Texture = "OrcAxes", Point = "TOPINNER", Width = 60, Height = 60, X = -100, Y = 190, Layer = "BACKGROUND",
        SubLevel = 6, Sizes = "Full" },
      { Texture = "OrcGlow", Point = "BOTTOMINNER", Width = 130, Height = 130, X = -133, Y = -10, Color = "Ember",
        Alpha = 0.45, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full",
        Motion = { Pulse = { 0.3, 0.6 }, Period = 1.7 } },
      { Texture = "OrcBrazier", Point = "BOTTOMINNER", Width = 64, Height = 64, X = -100, Y = -6,
        Layer = "ARTWORK", SubLevel = 1, Sizes = "Full" },
      { Texture = "OrcFire", Point = "BOTTOMINNER", Width = 64, Height = 64, X = -100, Y = -6,
        Layer = "ARTWORK", SubLevel = 2, Sizes = "Full", Motion = { Flicker = { Low = 0.65, Speed = 7 } } },
      -- An iron cap where the post meets the bottom log.
      { Texture = "OrcCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Full" },
      -- A small bag: the timber post down both sides (the outer side its own art, lit from the top left), the spiked band
      -- along its top, the log along its bottom, a solid iron cap at each corner over the joints.
      { Texture = "OrcFrame", Point = "INNER", Width = 24, Tile = 192, X = -12, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "OrcFrameOuter", Point = "OUTER", Width = 24, Tile = 192, X = -12, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "OrcTop", Point = "TOP", Height = 24, Tile = 96, Y = -6, Start = 20, End = 20, SubLevel = 3,
        Sizes = "Small" },
      { Texture = "OrcBase", Point = "BOTTOM", Height = 12, Tile = 96, Y = 4, Start = 20, End = 20,
        SubLevel = 3, Sizes = "Small" },
      { Texture = "OrcCornerTL", Point = "TOPINNER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "OrcCornerTR", Point = "TOPOUTER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "OrcCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "OrcCornerBR", Point = "BOTTOMOUTER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
    },
    -- Ash and embers drifting down the feather from the braziers, out into the world, and a few behind the items, a
    -- gust now and then (BetterBags' NextSnow). Appearance > Animation > Snow, Leaves and Stars turns them off.
    Snow = {
      Flakes = {
        { Where = "Feather", Texture = "OrcMote", Count = 12, Size = { 3, 7 }, Fall = { 10, 22 }, Drift = 8,
          Wobble = { 6, 0.4 }, Alpha = { 0.35, 0.75 }, Colors = { "Ember", "Flame", "Ash" }, BlendMode = "ADD" },
        { Where = "Body", Texture = "OrcMote", Count = 5, Size = { 3, 5 }, Fall = { 6, 14 }, Drift = 5,
          Wobble = { 5, 0.3 }, Alpha = { 0.1, 0.22 }, Colors = { "Ember", "Ash" }, BlendMode = "ADD" },
      },
      Gusts = { Every = 18, Time = 2.2, Strength = 60 },
    },
    -- Beaten into place by war drums as spikes slam out, cleaved in two by a giant axe (this addon's Wardrum,
    -- themes/next/Wardrum.lua). Opening: four drum beats at 0.06, 0.24, 0.42 and 0.6, each harder than the last: the
    -- bag's hide is punched up from 0.82 of its size to its size a step a beat and shaken, a shockwave of ember light and
    -- dust going out; the timber beams are slammed in down its sides on the first beat and along its top and bottom on
    -- the second; on the last, iron spikes slam out all round it, 30 long. It shows under them from 0.7 to 0.86 (a bank
    -- waits a second for its panel to have shown), the beams and spikes going by 0.95. Closing: a giant war axe swings
    -- down from above the bag from 0.08 and strikes its top at 0.36 as the bag fades (0.28 to 0.36), drives down through
    -- it over 0.3 s, a glowing gash behind it, sparks and splinters flying; the bag splits in two along a jagged cut and
    -- the halves fall apart from 0.46 to 1.1, 80 apart and 90 down. Close.Margin lets the axe swing in from 280 above
    -- the bag (a full bag stands at the screen's top, so there only its strike and drive show).
    Wardrum = {
      Open = {
        Reveal = { 0.7, 0.86 },
        Away = { 0.86, 0.95 },
        Margin = 40,
        Beats = { 0.06, 0.24, 0.42, 0.6 },
        Strengths = { 0.55, 0.7, 0.85, 1 },
        Snap = 0.08,
        Body = { Texture = "OrcBody", Color = "White", Tile = 256, Scale = 0.82, Shake = 7, Decay = 0.16, Rate = 22 },
        Beams = { Texture = "OrcBeam", Color = "White", Width = 20, Tile = 256, Order = { 1, 1, 2, 2 }, Throw = 40 },
        Spikes = { Texture = "OrcSpike", Color = "White", Spacing = 40, Length = 30, Width = 16, Beat = 4, Overshoot = 8,
          Stagger = 0.08 },
        Shock = { Texture = "OrcShock", Color = "Shock", BlendMode = "ADD", Size = 520, Time = 0.3 },
        Dust = { Texture = "OrcDust", Colors = { "Dust", "Ash" }, Count = 10, Size = { 30, 60 }, Life = 0.35, Rise = 50,
          Drift = 30 },
      },
      Close = {
        Hide = 0.38,
        Vanish = { 0.28, 0.36 },
        Margin = 280,
        Split = { Texture = "OrcBody", Color = "White", Tile = 256, In = { 0.02, 0.1 }, Rows = 16, Jag = 12,
          Fall = { 0.46, 1.1 }, Gap = 80, Drop = 90, Tilt = 10 },
        Axe = { Texture = "OrcAxe", Color = "White", Size = 300, Swing = { 0.08, 0.36 }, Cut = 0.3, Through = 1.0,
          Arc = 70, Trail = { Texture = "OrcTrail", Color = "Ember", Width = 60, Lag = 0.08, Segments = 8 } },
        Gash = { Texture = "OrcGash", Color = "Ember", BlendMode = "ADD", Width = 14 },
        Sparks = { Texture = "OrcSpark", Colors = { "Ember", "Flame", "GoldLight" }, Count = 30,
          Size = { 12, 24 } },
        Chips = { Texture = "OrcChip", Colors = { "White" }, Count = 22, Size = { 14, 26 } },
        Shake = { Amount = 8, Decay = 0.25, Rate = 24 },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "Ember", Alpha = 0.2, X = 24, Y = 14, BlendMode = "ADD" },
    -- A thin ember line out of the window, and a glint gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Gold", BlendMode = "BLEND",
      Glow = { { 0, 0.9 }, { 2, 0.25 }, { -2, 0.25 } } },
    Spark = { Texture = "OrcGlint", Size = 22, Growth = 8, Color = "GoldLight", BlendMode = "ADD" },
    Cloud = false,
    Buttons = { Color = "Text", HoverColor = "GoldLight", ArtColor = "Art", ArtHoverColor = "White" },
  },

  Search = {
    Edge = { Color = "Gold", Size = 1, Idle = 0.3, Hover = 0.55, Focus = 0.9 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "GoldLight" },
  },

  Sections = {
    Line = { Color = "Gold", From = 0.5, To = 0, Size = 1 },
    Highlight = { Color = "Gold", From = 0.08, To = 0 },
  },

  Tabs = {
    Fill = { Texture = "OrcTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "OrcTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Ember", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Gold", Inner = 0.1, Outer = 0.5, Size = 1 },
  },

  -- Embers, flame and a little bone white.
  Sparkles = {
    Texture = "OrcEmber",
    BlendMode = "ADD",
    Colors = { "Ember", "Flame", "GoldLight", "Bone" },
    TwinkleSpeed = 5,
    TwinkleDepth = 0.5,
    Shrink = 0.3,
  },

  Chain = { Color = "Gold", BeadColor = "GoldLight", KnotColor = "HordeRed" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.45 } },

  Dock = {
    Card = hide(),
    Glow = { Color = "Gold" },
  },

  Currency = {
    Bar = { Track = { Color = "Text", Alpha = 0.15 }, Fill = { Color = "Gold", Alpha = 0.85 },
      Capped = { Color = "HordeRed" } },
    Hover = { Color = "Text", Alpha = 0.06 },
    Drop = { Color = "Gold", Alpha = 0.4 },
    Slot = { Color = "Text" },
    Tracker = {
      Fill = hide(),
      Edge = { Color = "Iron", Alpha = 0.6 },
    },
  },

  Settings = {
    Fill = hide(),
    Wash = false,
    Edge = { Color = "Iron", Alpha = 0.6 },
    Sidebar = { Fill = { Color = "Text", Alpha = 0.04 }, Line = { Color = "Iron", Alpha = 0.5 } },
    Brand = { IconColor = "Gold", Line = { Color = "Gold", Alpha = 0.5 } },
    Search = { IconColor = "Text" },
    Back = { IconColor = "Text" },
    Nav = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "HordeRed", Alpha = 0.2 },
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
      SelectedFill = { Color = "HordeRed", Alpha = 0.2 },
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
      ThumbHover = { Color = "IronLight", Alpha = 0.8 }, ThumbDrag = { Color = "Gold", Alpha = 0.9 },
    },
    Toggle = {
      On = { Color = "HordeRed", Alpha = 0.95 }, Edge = { Color = "Iron", Alpha = 0.6 },
      Knob = { Color = "Text" }, KnobOn = { Color = "White" }, Hover = { Color = "Text", Alpha = 0.06 },
    },
    Button = {
      Plain = {
        Fill = plate("OrcButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plate("OrcButtonPlain", "White"),
        PressedFill = plate("OrcButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("OrcButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plate("OrcButton", "White"),
        PressedFill = plate("OrcButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("OrcButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plate("OrcButtonDanger", "White"),
        PressedFill = plate("OrcButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "StoneLight" } },
    Slider = { Fill = { Color = "HordeRed" }, Thumb = { Color = "IronLight" }, ThumbHover = { Color = "White" } },
    Dropdown = { Edge = { Color = "StoneLight" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = hide(),
      Edge = { Color = "Iron", Alpha = 0.6 },
      HoverFill = { Color = "HordeRed", Alpha = 0.2 },
      Check = { Color = "Gold" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Gold" }, Line = { Color = "Iron", Alpha = 0.5 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "Gold", Alpha = 0.12 },
    },
    Dialog = {
      Card = hide(),
      Edge = { Color = "Iron", Alpha = 0.6 },
    },
  },

  Vendor = {
    Highlight = { 1, 0.5, 0.25, 0.1 },
    CardFill = { 0.95, 0.9, 0.8, 0.035 },
    CardHover = { 0.95, 0.9, 0.8, 0.07 },
  },

  -- Item buttons set into the hide: the icon cropped, an iron edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.05, 0.03, 0.02, 0.92 }, BorderColor = { 0.5, 0.48, 0.46, 0.85 }, EdgeSize = 1 },
    Highlight = { Color = { 1, 0.5, 0.25, 0.18 } },
    Pushed = { Color = { 1, 0.5, 0.25, 0.28 } },
  },
})
