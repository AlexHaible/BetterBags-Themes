local _, ns = ...

-- Races - Earthen, for BetterBags Next: the earthen, titan-forged beings of "living stone" (warcraft.wiki.gg), and their
-- city Dornogal on the Isle of Dorn in Khaz Algar, "carved from the land". Asked: "we need to make another really,
-- really fancy theme for earthen. do some research on earthen architecture (dornogal, khaz algar, titan-forged stone and
-- gem inlay), and make it really glam like the others, with cool open and close animations (maybe open is the window
-- being carved out of a stone block with glowing titan runes lighting up, and close is it crumbling into a rockslide of
-- gemstones and rubble?) be super creative here. go nuts."
--   At rest: a body of cool slate titan stone cut in great ashlar blocks, a hair-thin vein of titan-blue light in a few
--     joints, dark so text reads; gem inlay is the frame's own: down the inner side a titan-gold strip set with a column
--     of cut gems (sapphire, emerald, amber, amethyst, ruby), along the top a carved stone lintel edged in gold with
--     sapphires set in it, along the bottom a gold band of small gems; by the title the theme's own emblem (not the game's
--     crest): a brilliant-cut sapphire in an octagonal titan-gold mount, a titan-blue light breathing behind it. In the
--     feather a titan rune-stone shard floating near the top, bobbing, and a split geode at the foot, light flickering
--     from its crystals; stone dust drifts down the feather and faintly behind the items. A small bag has gem inlay down
--     both sides (the outer side its own art) and slim gold corner fittings, each holding a gem. Gold glints and the gems'
--     colours for sparkles; slate tabs, the chosen one gold-rimmed with a titan-blue line; buttons of titan-blue stone,
--     slate and ruby stone.
--   Opening and closing (this addon's ns.Chisel, Chisel.lua): a block of raw stone covers the bag, titan runes light in
--     turn round a ring in its middle, and the block is chipped away top row first in irregular chunks that drop and
--     slide off, dust puffing, the bag's carved face under them. Closing, the bag trembles as cracks of titan light run
--     over it, then gives way from the bottom up, a rockslide of irregular stones sliding off toward the inner side,
--     throwing up cut gems, dust puffing.
--   Display text in Federo (titles; Cyreal) and Tenor Sans (sections, tabs; Denis Masharov), fonts/earthen, both SIL Open
--     Font License, Latin alphabets only, so other locales draw the client's font; text a warm ivory, its accents titan
--     gold, every line with a dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_earthen.py's; ornaments are drawn for a bag whose inner side is on the left
-- (the backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "Earthen\\"
local FONTS = ns.FONTS .. "earthen\\"
-- The locales whose alphabets Federo and Tenor Sans cover (Latin).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }
-- The gems set in the stone.
local GEMS = { "Sapphire", "Emerald", "Amber", "Amethyst", "Ruby" }
local DUST = { Texture = "EarthenDust", Colors = { "StoneDust", "StoneDustLight" }, Each = 1, Size = { 50, 80 },
  Life = 0.55, Rise = 26, Spread = 30 }

-- A role in Federo (carved, for large text) or Tenor Sans (clear when small, for smaller text).
local function titled(size, color, shadow)
  return { File = FONTS .. "Federo-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

local function cut(size, color, shadow)
  return { File = FONTS .. "TenorSans-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (titan-blue stone, slate or ruby stone), in three pieces whatever its width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- Titan stone, tiled at its own size, for every surface.
local function stone()
  return { Texture = "EarthenBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

ns.RegisterNextTheme({
  Name = "RacesEarthen",
  DisplayName = "Races - Earthen",
  Description = "Dornogal and Khaz Algar: carved out of titan stone as its runes light up, crumbled into a rockslide of "
    .. "gems and rubble.",

  Palette = {
    Body = { 0.1, 0.11, 0.13, 1 },
    Stone = { 0.1, 0.11, 0.13, 1 },
    StoneLight = { 0.26, 0.28, 0.32, 1 },
    StoneShade = { 0.04, 0.045, 0.055, 1 },
    -- A titan-blue light over the top of the body, blended.
    Wash = { 0.45, 0.78, 1, 0.05 },
    Feather = { 0.04, 0.045, 0.055, 0.9 },
    -- Titan gold where Default is gold, titan blue where it is lavender; the gems; the stone's dust.
    Gold = { 0.92, 0.8, 0.52, 1 },
    GoldLight = { 1, 0.93, 0.72, 1 },
    Lavender = { 0.62, 0.84, 1, 1 },
    TitanBlue = { 0.45, 0.78, 1, 1 },
    Sapphire = { 0.4, 0.62, 1, 1 },
    Emerald = { 0.36, 0.88, 0.56, 1 },
    Amber = { 1, 0.74, 0.32, 1 },
    Amethyst = { 0.76, 0.54, 1, 1 },
    Ruby = { 1, 0.36, 0.4, 1 },
    StoneDust = { 0.6, 0.62, 0.66, 0.75 },
    StoneDustLight = { 0.78, 0.79, 0.82, 0.55 },
    Text = { 0.95, 0.93, 0.88, 1 },
    TextSoft = { 0.83, 0.81, 0.77, 1 },
    Muted = { 0.6, 0.6, 0.62, 1 },
    Alarm = { 1, 0.5, 0.42, 1 },
    SearchHint = { 0.66, 0.67, 0.7, 1 },
    Shadow = { 0.01, 0.012, 0.018, 0.9 },
    Tab = { 0.1, 0.11, 0.13, 0.95 },
    TabSelected = { 0.18, 0.2, 0.24, 0.97 },
    Card = { 0.1, 0.11, 0.13, 0.98 },
    Scrim = { 0.02, 0.025, 0.03, 0.5 },
    SearchFill = { 0.04, 0.045, 0.055, 0.95 },
    SearchFillFocus = { 0.07, 0.08, 0.095, 0.97 },
    ButtonIcon = { 0.95, 0.93, 0.88, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 1, 0.93, 0.72, 1 },
    Warbank = { 0.4, 0.62, 1, 1 },
    WarbankWash = { 0.15, 0.3, 0.55, 0.18 },
    Guild = { 0.36, 0.88, 0.56, 1 },
    GuildWash = { 0.15, 0.4, 0.22, 0.18 },
    ControlFill = { 0.04, 0.045, 0.055, 1 },
    ControlHover = { 0.09, 0.1, 0.12, 1 },
    ControlPressed = { 0.03, 0.035, 0.045, 1 },
    Track = { 0.24, 0.26, 0.3, 1 },
    Danger = { 0.85, 0.3, 0.3, 1 },
    Crimson = { 0.85, 0.28, 0.3, 1 },
    Sidebar = { 0.95, 0.93, 0.88, 0.04 },
    Gain = { 0.6, 0.92, 0.72, 1 },
    Capped = { 1, 0.5, 0.42, 1 },
    Unaffordable = { 1, 0.5, 0.42, 1 },
  },

  Textures = {
    EarthenBody = ART .. "body.png",
    EarthenStone = ART .. "stone.png",
    EarthenInlay = ART .. "inlay.png",
    EarthenInlayOuter = ART .. "inlay_outer.png",
    EarthenLintel = ART .. "lintel.png",
    EarthenSill = ART .. "sill.png",
    EarthenCrest = ART .. "crest.png",
    EarthenGlow = ART .. "glow.png",
    EarthenGeode = ART .. "geode.png",
    EarthenGeodeGlow = ART .. "geode_glow.png",
    EarthenShard = ART .. "shard.png",
    EarthenMote = ART .. "mote.png",
    EarthenGlint = ART .. "glint.png",
    EarthenCornerTL = ART .. "corner_tl.png",
    EarthenCornerTR = ART .. "corner_tr.png",
    EarthenCornerBL = ART .. "corner_bl.png",
    EarthenCornerBR = ART .. "corner_br.png",
    EarthenTab = ART .. "tab.png",
    EarthenTabSelected = ART .. "tab_selected.png",
    EarthenButton = ART .. "button.png",
    EarthenButtonPlain = ART .. "button_plain.png",
    EarthenButtonDanger = ART .. "button_danger.png",
    -- The chisel engine's art (opening and closing).
    EarthenRunes = ART .. "runes.png",
    EarthenRing = ART .. "ring.png",
    EarthenCracks = ART .. "cracks.png",
    EarthenDust = ART .. "dust.png",
    EarthenGem = ART .. "gem.png",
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
    -- The title starts past the emblem (a full bag) and the corner fitting (a small one).
    TitleInset = 16,
  },

  Motion = {
    -- The chisel overlays the panel, so the plain slide under it is quick; sections settle into place softly.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.42, Stagger = 0.04 },
    Ease = { Cascade = "outCubic" },
    Rise = 8,
  },

  Panel = {
    Fill = stone(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "BLEND" },
    Edge = false,
    DropGlow = { Color = "TitanBlue", Alpha = 0.18, BlendMode = "ADD" },
    Ornaments = {
      -- A full bag: gem inlay down its inner side over its edge, the carved lintel inside its top, the gem band along
      -- its bottom; by the title the sapphire seal, a titan-blue light breathing behind it.
      { Texture = "EarthenInlay", Point = "INNER", Width = 24, Tile = 192, X = -12, SubLevel = 2, Sizes = "Full" },
      { Texture = "EarthenLintel", Point = "TOP", Height = 24, Tile = 96, SubLevel = 3, Sizes = "Full" },
      { Texture = "EarthenSill", Point = "BOTTOM", Height = 12, Tile = 96, SubLevel = 3, Sizes = "Full" },
      { Texture = "EarthenGlow", Point = "TOPINNER", Width = 150, Height = 150, X = -75, Y = -43, Color = "TitanBlue",
        BlendMode = "ADD", SubLevel = 4, Sizes = "Full", Motion = { Pulse = { 0.14, 0.34 }, Period = 4 } },
      { Texture = "EarthenCrest", Point = "TOPINNER", Width = 56, Height = 56, X = -28, Y = 4, SubLevel = 5,
        Sizes = "Full" },
      -- In the feather: a titan rune-stone floating near the top, bobbing, a light round it; a split geode at the foot,
      -- light flickering from its crystals.
      { Texture = "EarthenGlow", Point = "TOPINNER", Width = 110, Height = 110, X = -125, Y = 40, Color = "TitanBlue",
        Alpha = 0.5, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full",
        Motion = { Pulse = { 0.3, 0.6 }, Period = 3.2 } },
      { Texture = "EarthenShard", Point = "TOPINNER", Width = 28, Height = 56, X = -84, Y = 66, Layer = "BACKGROUND",
        SubLevel = 6, Sizes = "Full", Motion = { Bob = 5, Period = 3.2 } },
      { Texture = "EarthenGlow", Point = "BOTTOMINNER", Width = 130, Height = 130, X = -131, Y = 25, Color = "Amethyst",
        Alpha = 0.5, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full",
        Motion = { Flicker = { Low = 0.6, Speed = 3 } } },
      { Texture = "EarthenGeode", Point = "BOTTOMINNER", Width = 72, Height = 72, X = -100, Y = -6,
        Layer = "ARTWORK", SubLevel = 1, Sizes = "Full" },
      { Texture = "EarthenGeodeGlow", Point = "BOTTOMINNER", Width = 72, Height = 72, X = -100, Y = -6,
        Color = "Lavender", BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 2, Sizes = "Full",
        Motion = { Flicker = { Low = 0.45, Speed = 4 } } },
      -- A small bag: gem inlay down both sides (the outer side its own art, lit from the top left), the lintel along its
      -- top, the gem band along its bottom, a slim gold fitting at each corner holding a gem.
      { Texture = "EarthenInlay", Point = "INNER", Width = 24, Tile = 192, X = -12, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "EarthenInlayOuter", Point = "OUTER", Width = 24, Tile = 192, X = -12, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "EarthenLintel", Point = "TOP", Height = 24, Tile = 96, Y = -6, Start = 20, End = 20, SubLevel = 3,
        Sizes = "Small" },
      { Texture = "EarthenSill", Point = "BOTTOM", Height = 12, Tile = 96, Y = 4, Start = 20, End = 20,
        SubLevel = 3, Sizes = "Small" },
      { Texture = "EarthenCornerTL", Point = "TOPINNER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "EarthenCornerTR", Point = "TOPOUTER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "EarthenCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "EarthenCornerBR", Point = "BOTTOMOUTER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
    },
    -- Stone dust drifting down the feather, out into the world, and a few motes behind the items, a gust now and then
    -- (BetterBags' NextSnow, as the Halloween theme's leaves). Appearance > Animation > Snow, Leaves and Stars turns
    -- them off.
    Snow = {
      Flakes = {
        { Where = "Feather", Texture = "EarthenMote", Count = 12, Size = { 4, 8 }, Fall = { 8, 18 }, Drift = 6,
          Wobble = { 6, 0.35 }, Alpha = { 0.35, 0.7 }, Colors = { "StoneDustLight", "GoldLight", "TitanBlue" },
          BlendMode = "ADD" },
        { Where = "Body", Texture = "EarthenMote", Count = 5, Size = { 3, 6 }, Fall = { 5, 12 }, Drift = 4,
          Wobble = { 5, 0.3 }, Alpha = { 0.12, 0.24 }, Colors = { "StoneDustLight", "TitanBlue" }, BlendMode = "ADD" },
      },
      Gusts = { Every = 20, Time = 2.4, Strength = 50 },
    },
    -- Carved out of a block of stone as it opens, crumbled into a rockslide of gems and rubble as it closes (this addon's
    -- Chisel, themes/next/Chisel.lua). Opening: a block of raw stone fades in over the bag (0 to 0.08) as 5 x 7
    -- irregular chunks; 8 titan runes light in turn round a ring in its middle from 0.08 to 0.34, each flaring to full;
    -- the bag's face comes in under the block by 0.32; from 0.32 to 0.64 the chunks are knocked out top row first, each
    -- pushed toward the inner side, dropping and sliding off, dust puffing, gone by 1.19. The bag shows under its face
    -- from 0.66 to 0.84 (a bank waits a second for its panel to have shown), the face and runes fading by 0.94.
    -- Closing: the bag turns to 6 x 8 irregular cells of its own stone as it fades (0.14 to 0.3) and hides at 0.32; from
    -- 0.3 to 0.48 they tremble as cracks of titan light run over them; from 0.48 to 0.86 they give way from the bottom row
    -- up, a rockslide sliding off toward the inner side and up to 160 past it, each cell throwing up a cut gem, dust
    -- puffing, gone by 1.76.
    Chisel = {
      Open = {
        Reveal = { 0.66, 0.84 },
        Away = { 0.84, 0.94 },
        Block = { Texture = "EarthenStone", Color = "White", Tile = 256, Across = 5, Down = 7, Jitter = 0.3,
          Appear = { 0, 0.08 }, Carve = { 0.32, 0.64 }, Stagger = 0.08, Life = 0.42, Gravity = 1100, Push = 140,
          Spin = 60, Reach = 140 },
        Face = { Texture = "EarthenBody", Color = "White", Tile = 256 },
        Runes = { Texture = "EarthenRunes", Color = "TitanBlue", Frames = 4, Count = 8, Size = 56, Radius = 150,
          Light = { 0.08, 0.34 }, Ring = "EarthenRing" },
        Dust = DUST,
      },
      Close = {
        Hide = 0.32,
        Vanish = { 0.14, 0.3 },
        Cells = { Texture = "EarthenBody", Color = "White", Tile = 256, Across = 6, Down = 8, Jitter = 0.3,
          In = { 0.04, 0.12 }, Shake = { 0.3, 0.48 }, Tremble = 2.5, Cracks = "EarthenCracks", CrackColor = "TitanBlue",
          CrackTile = 320, Fall = { 0.48, 0.86 }, Stagger = 0.08, Life = 0.5, Gravity = 1100, Slide = 340, Spin = 110,
          Reach = 160 },
        Gems = { Texture = "EarthenGem", Colors = GEMS, Each = 1, Size = { 18, 26 }, Life = 0.9, Burst = { 120, 260 },
          Gravity = 800, Slide = 200, Spin = 320, Reach = 160 },
        Dust = DUST,
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "TitanBlue", Alpha = 0.2, X = 24, Y = 14, BlendMode = "ADD" },
    -- A thin titan-gold line out of the window, and a glint gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Gold", BlendMode = "BLEND",
      Glow = { { 0, 0.9 }, { 2, 0.25 }, { -2, 0.25 } } },
    Spark = { Texture = "EarthenGlint", Size = 22, Growth = 8, Color = "GoldLight", BlendMode = "ADD" },
    Cloud = false,
    Buttons = { Color = "Text", HoverColor = "GoldLight", ArtColor = "Art", ArtHoverColor = "White" },
  },

  Search = {
    Edge = { Color = "Gold", Size = 1, Idle = 0.3, Hover = 0.55, Focus = 0.9 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "GoldLight" },
  },

  Sections = {
    Line = { Color = "Gold", From = 0.5, To = 0, Size = 1 },
    Highlight = { Color = "TitanBlue", From = 0.08, To = 0 },
  },

  Tabs = {
    Fill = { Texture = "EarthenTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "EarthenTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "TitanBlue", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Gold", Inner = 0.1, Outer = 0.5, Size = 1 },
  },

  -- Gold glints and the gems' colours.
  Sparkles = {
    Texture = "EarthenGlint",
    BlendMode = "ADD",
    Colors = { "GoldLight", "Sapphire", "Emerald", "Amber", "Amethyst", "Ruby" },
    TwinkleSpeed = 5,
    TwinkleDepth = 0.5,
    Shrink = 0.3,
  },

  Chain = { Color = "Gold", BeadColor = "GoldLight", KnotColor = "TitanBlue" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.45 } },

  Dock = {
    Card = stone(),
    Glow = { Color = "TitanBlue" },
  },

  Currency = {
    Bar = { Track = { Color = "Text", Alpha = 0.15 }, Fill = { Color = "Gold", Alpha = 0.85 },
      Capped = { Color = "Crimson" } },
    Hover = { Color = "Text", Alpha = 0.06 },
    Drop = { Color = "Gold", Alpha = 0.4 },
    Slot = { Color = "Text" },
    Tracker = {
      Fill = stone(),
      Edge = { Color = "Gold", Alpha = 0.45 },
    },
  },

  Settings = {
    Fill = stone(),
    Wash = false,
    Edge = { Color = "Gold", Alpha = 0.45 },
    Sidebar = { Fill = { Color = "Text", Alpha = 0.04 }, Line = { Color = "Gold", Alpha = 0.4 } },
    Brand = { IconColor = "Gold", Line = { Color = "Gold", Alpha = 0.5 } },
    Search = { IconColor = "Text" },
    Back = { IconColor = "Text" },
    Nav = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "TitanBlue", Alpha = 0.12 },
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
      SelectedFill = { Color = "TitanBlue", Alpha = 0.12 },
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
      On = { Color = "TitanBlue", Alpha = 0.9 }, Edge = { Color = "Gold", Alpha = 0.4 },
      Knob = { Color = "Text" }, KnobOn = { Color = "White" }, Hover = { Color = "Text", Alpha = 0.06 },
    },
    Button = {
      Plain = {
        Fill = plate("EarthenButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plate("EarthenButtonPlain", "White"),
        PressedFill = plate("EarthenButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("EarthenButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plate("EarthenButton", "White"),
        PressedFill = plate("EarthenButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("EarthenButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plate("EarthenButtonDanger", "White"),
        PressedFill = plate("EarthenButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "StoneLight" } },
    Slider = { Fill = { Color = "Gold" }, Thumb = { Color = "GoldLight" }, ThumbHover = { Color = "White" } },
    Dropdown = { Edge = { Color = "StoneLight" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = stone(),
      Edge = { Color = "Gold", Alpha = 0.45 },
      HoverFill = { Color = "TitanBlue", Alpha = 0.12 },
      Check = { Color = "Gold" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Gold" }, Line = { Color = "Gold", Alpha = 0.35 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "TitanBlue", Alpha = 0.12 },
    },
    Dialog = {
      Card = stone(),
      Edge = { Color = "Gold", Alpha = 0.45 },
    },
  },

  Vendor = {
    Highlight = { 0.45, 0.78, 1, 0.1 },
    CardFill = { 0.96, 0.92, 0.86, 0.035 },
    CardHover = { 0.96, 0.92, 0.86, 0.07 },
  },

  -- Item buttons set into the stone: the icon cropped, a titan-gold edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.03, 0.035, 0.045, 0.92 }, BorderColor = { 0.66, 0.56, 0.34, 0.85 }, EdgeSize = 1 },
    Highlight = { Color = { 0.45, 0.78, 1, 0.18 } },
    Pushed = { Color = { 0.45, 0.78, 1, 0.28 } },
  },
})
