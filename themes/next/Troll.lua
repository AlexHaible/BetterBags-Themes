local _, ns = ...

-- Races - Troll, for BetterBags Next: the Echo Isles at dusk. Per the Warcraft wiki (warcraft.wiki.gg, read 2026-11-17):
-- Darkspear Isle is "Covered in a network of huts and bridges, this jungle island"; the Echo Isles a "small cluster of
-- tropical landmasses", Zalazane's "tainted fetishes, ju-ju heaps"; Sen'jin Village a "fishing village" with "A dock by
-- the sea". Voodoo is "a dark and powerful form of magic"; "Enchanted tiki can be created by placing a soul of the fallen
-- into a mask"; witch doctors "transform their enemies into frogs, raptors, and other animals"; Hex "Transforms the enemy
-- into a frog for 1 min."; Bwonsamdi's "face is covered by a bony, skull-shaped growth" and he keeps "a wall of laughing
-- masks stretching out of sight"; trolls have "long, protruding tusks", skin "pale, ghostly blue to bruised purple to
-- sickly green" and hair "ranging from vibrant purple to deep green". The pages read name no palette, no emblem, no
-- bamboo, no thatch, no tiki carving style and no cackling mask: the palette (jungle teal, bamboo, palm thatch, carved tiki
-- wood, bone, voodoo purple, mojo green, torch fire), the lashed bamboo and thatch, the masks' carving, the emblem and the
-- cackling mask are this theme's own design; no game crest or art is copied, and no hanging banners or cloth.
--   At rest: a body of plaited palm-leaf matting in deep jungle teal, dark enough for bone text; down the inner side a
--     lashed bamboo pole with a thin carved tiki strip beside it; along the top a bamboo rail with palm thatch lying on it,
--     along the bottom a lashed bamboo rail; solid lashed joints with a small tiki face on the corners. By the title the
--     theme's own emblem: a carved voodoo mask with upturned tusks and mojo-green eyes in a ring of bamboo and bone, its glow
--     pulsing. In the feather a tiki totem on a stake with glowing eyes, a bamboo torch with its flame flickering, and the
--     hex's frog waiting at the foot, blinking now and then; mojo motes and jungle leaves drift down the feather (and
--     faintly behind the items) on a breeze, a gust now and then. Tabs of bamboo-lashed dark wood, the chosen one painted
--     voodoo purple with a mojo line; buttons of bamboo, plain wood, and blood red for danger.
--   Opening and closing (this addon's ns.Hex, Hex.lua): a voodoo mask cackles and spits the bag out in green smoke;
--     closing, the bag is hexed into a frog that hops away.
--   Display text in Kavoon (titles; Sorkin Type) and Gudea (sections, tabs; Agustina Mingote), fonts/troll, both SIL Open
--     Font License, Latin alphabets only, so other locales draw the client's font; text a warm bone, every line with a dark
--     shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_troll.py's; ornaments are drawn for a bag whose inner side is on the left (the
-- backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "Troll\\"
local FONTS = ns.FONTS .. "troll\\"
-- The locales whose alphabets Kavoon and Gudea cover (Latin).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in Kavoon (carved display, for large text) or Gudea (sturdy and readable, for smaller text).
local function titled(size, color, shadow)
  return { File = FONTS .. "Kavoon-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

local function cut(size, color, shadow)
  return { File = FONTS .. "Gudea-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (painted wood, hide, red ochre), in three pieces whatever its width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- The plaited jungle mat, tiled at its own size, for every surface.
local function jungle()
  return { Texture = "TrollBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end


ns.RegisterNextTheme({
  Name = "RacesTroll",
  DisplayName = "Races - Troll",
  Description = "The Echo Isles at dusk, lashed bamboo and carved tiki wood: a voodoo mask cackles and spits the bag out "
    .. "in green smoke; closing, it is hexed into a frog that hops away.",

  Palette = {
    Body = { 0.095, 0.17, 0.15, 1 },
    Jungle = { 0.095, 0.17, 0.15, 1 },
    Hide = { 0.095, 0.17, 0.15, 1 },
    Stone = { 0.095, 0.17, 0.15, 1 },
    StoneLight = { 0.45, 0.4, 0.22, 1 },
    StoneShade = { 0.02, 0.05, 0.04, 1 },
    -- A faint mojo-green mist over the top of the body, blended.
    Wash = { 0.45, 0.95, 0.4, 0.05 },
    Feather = { 0.04, 0.08, 0.07, 0.9 },
    -- Bamboo gold where Default is gold, voodoo purple where it is lavender; mojo green, torch fire, the ghost blue.
    Gold = { 0.82, 0.7, 0.4, 1 },
    GoldLight = { 0.95, 0.86, 0.58, 1 },
    Bamboo = { 0.78, 0.66, 0.38, 1 },
    BambooDark = { 0.45, 0.36, 0.18, 1 },
    Thatch = { 0.62, 0.5, 0.28, 1 },
    Tiki = { 0.4, 0.24, 0.14, 1 },
    Mojo = { 0.45, 0.95, 0.4, 1 },
    -- The open's smoke, deeper than Mojo (Panel.Hex.Open.Smoke).
    MojoDeep = { 0.18, 0.55, 0.28, 1 },
    MojoLight = { 0.75, 1, 0.65, 1 },
    Voodoo = { 0.52, 0.28, 0.66, 1 },
    VoodooLight = { 0.72, 0.5, 0.88, 1 },
    VoodooDeep = { 0.24, 0.12, 0.32, 1 },
    Ghost = { 0.45, 0.7, 0.85, 1 },
    Torch = { 0.98, 0.62, 0.22, 1 },
    Lavender = { 0.72, 0.52, 0.88, 1 },
    Bone = { 0.92, 0.88, 0.76, 1 },
    Cream = { 0.92, 0.88, 0.76, 1 },
    Wood = { 0.36, 0.22, 0.12, 1 },
    WoodDark = { 0.2, 0.12, 0.07, 1 },
    Tarnish = { 0.62, 0.52, 0.28, 1 },
    Ochre = { 0.62, 0.12, 0.09, 1 },
    Leather = { 0.5, 0.41, 0.2, 1 },
    LeatherLight = { 0.72, 0.6, 0.32, 1 },
    Sand = { 0.82, 0.72, 0.46, 1 },
    Dust = { 0.4, 0.5, 0.4, 1 },
    Seed = { 0.5, 0.8, 0.4, 1 },
    Text = { 0.92, 0.88, 0.76, 1 },
    TextSoft = { 0.82, 0.78, 0.66, 1 },
    Muted = { 0.62, 0.64, 0.54, 1 },
    Alarm = { 1, 0.5, 0.4, 1 },
    SearchHint = { 0.7, 0.7, 0.58, 1 },
    Shadow = { 0.01, 0.03, 0.02, 0.9 },
    Tab = { 0.12, 0.09, 0.06, 0.95 },
    TabSelected = { 0.3, 0.16, 0.38, 0.97 },
    Card = { 0.07, 0.12, 0.1, 0.98 },
    Scrim = { 0.01, 0.04, 0.03, 0.5 },
    SearchFill = { 0.04, 0.09, 0.08, 0.95 },
    SearchFillFocus = { 0.06, 0.12, 0.1, 0.97 },
    ButtonIcon = { 0.92, 0.88, 0.76, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 0.95, 0.86, 0.58, 1 },
    Warbank = { 0.45, 0.72, 1, 1 },
    WarbankWash = { 0.15, 0.3, 0.55, 0.18 },
    Guild = { 0.6, 0.9, 0.4, 1 },
    GuildWash = { 0.18, 0.4, 0.15, 0.18 },
    ControlFill = { 0.05, 0.09, 0.08, 1 },
    ControlHover = { 0.08, 0.14, 0.12, 1 },
    ControlPressed = { 0.03, 0.06, 0.05, 1 },
    Track = { 0.4, 0.34, 0.18, 1 },
    Danger = { 0.62, 0.1, 0.08, 1 },
    Emerald = { 0.6, 0.9, 0.4, 1 },
    Sidebar = { 0.92, 0.88, 0.76, 0.05 },
    Gain = { 0.62, 0.92, 0.5, 1 },
    Capped = { 1, 0.5, 0.4, 1 },
    Unaffordable = { 1, 0.5, 0.4, 1 },
  },

  Textures = {
    TrollBody = ART .. "body.png",
    TrollFrame = ART .. "frame.png",
    TrollFrameOuter = ART .. "frame_outer.png",
    TrollTop = ART .. "top.png",
    TrollBase = ART .. "base.png",
    TrollCrest = ART .. "crest.png",
    TrollGlow = ART .. "glow.png",
    TrollTiki = ART .. "tiki.png",
    TrollTikiEyes = ART .. "tiki_eyes.png",
    TrollTorch = ART .. "torch.png",
    TrollFlame = ART .. "flame.png",
    TrollFrogSit = ART .. "frog_sit.png",
    TrollFrogEyes = ART .. "frog_eyes.png",
    TrollLeaf = ART .. "leaf.png",
    TrollMote = ART .. "mote.png",
    TrollGlint = ART .. "glint.png",
    TrollEmber = ART .. "ember.png",
    TrollCornerTL = ART .. "corner_tl.png",
    TrollCornerTR = ART .. "corner_tr.png",
    TrollCornerBL = ART .. "corner_bl.png",
    TrollCornerBR = ART .. "corner_br.png",
    TrollTab = ART .. "tab.png",
    TrollTabSelected = ART .. "tab_selected.png",
    TrollButton = ART .. "button.png",
    TrollButtonPlain = ART .. "button_plain.png",
    TrollButtonDanger = ART .. "button_danger.png",
    TrollEdge = ART .. "edge.png",
    TrollLine = ART .. "line.png",
    -- The hex engine's art (opening and closing).
    TrollMask = ART .. "mask.png",
    TrollJaw = ART .. "jaw.png",
    TrollMaskEyes = ART .. "mask_eyes.png",
    TrollSmoke = ART .. "smoke.png",
    TrollSpark = ART .. "spark.png",
    TrollHexGlyph = ART .. "hexglyph.png",
    TrollFrog = ART .. "frog.png",
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = titled(25, "Text"),
    Section = cut(16, "Text"),
    SectionRecent = cut(16, "Gold"),
    SectionFree = cut(15, "Muted"),
    Count = { Color = "Muted" },
    Tab = cut(14, "Text"),
    TabSelected = cut(14, "VoodooLight"),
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
    LinkHover = { Color = "VoodooLight" },
    MenuItem = { Color = "Text" },
    MenuItemSelected = { Color = "Gold" },
    DialogTitle = titled(20, "Gold"),
    DialogText = { Color = "TextSoft" },
    TopTab = cut(15, "Muted", false),
    TopTabHover = cut(15, "TextSoft", false),
    TopTabSelected = cut(15, "Gold", false),
    SettingsBrand = titled(25, "Text"),
    SettingsNavGroup = cut(14, "Gold", false),
    SettingsNav = { Color = "TextSoft" },
    SettingsNavHover = { Color = "Text" },
    SettingsNavSelected = { Color = "Text" },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = titled(28, "Text"),
    SettingsDescription = { Color = "TextSoft" },
    SettingsSection = cut(15, "Gold", false),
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
    -- The hex engine overlays the panel, so the plain slide under it is quick; sections settle into place hard.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.36, Stagger = 0.035 },
    Ease = { Cascade = "outCubic" },
    Rise = 10,
  },

  Panel = {
    Fill = jungle(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "BLEND" },
    Edge = false,
    DropGlow = { Color = "Mojo", Alpha = 0.14, BlendMode = "ADD" },
    Ornaments = {
      -- A full bag: the bamboo pole down its inner side over its edge, the thatched rail inside its top, the lashed rail
      -- along its bottom; by the title the voodoo mask emblem, a mojo glow pulsing behind it.
      { Texture = "TrollFrame", Point = "INNER", Width = 32, Tile = 128, X = -16, SubLevel = 2, Sizes = "Full" },
      { Texture = "TrollTop", Point = "TOP", Height = 32, Tile = 128, SubLevel = 3, Sizes = "Full" },
      { Texture = "TrollBase", Point = "BOTTOM", Height = 16, Tile = 128, SubLevel = 3, Sizes = "Full" },
      { Texture = "TrollGlow", Point = "TOPINNER", Width = 96, Height = 96, X = -48, Y = -16, Color = "Mojo",
        Alpha = 0.6, BlendMode = "ADD", SubLevel = 4, Sizes = "Full", Motion = { Pulse = { 0.1, 0.22 }, Period = 3 } },
      { Texture = "TrollCrest", Point = "TOPINNER", Width = 62, Height = 62, X = -31, Y = 1, SubLevel = 6,
        Sizes = "Full" },
      -- In the feather: a tiki totem on its stake, its eyes glowing; a bamboo torch, its flame flickering; the hex's frog
      -- waiting at the foot, blinking now and then (the open eyes drawn over its shut lids).
      { Texture = "TrollGlow", Point = "TOPINNER", Width = 150, Height = 150, X = -150, Y = 96, Color = "Mojo",
        Alpha = 0.35, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full",
        Motion = { Pulse = { 0.2, 0.45 }, Period = 3.4 } },
      { Texture = "TrollTiki", Point = "TOPINNER", Width = 104, Height = 104, X = -127, Y = 120,
        Layer = "BACKGROUND", SubLevel = 6, Sizes = "Full" },
      { Texture = "TrollTikiEyes", Point = "TOPINNER", Width = 104, Height = 104, X = -127, Y = 120, Color = "Mojo",
        BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 7, Sizes = "Full",
        Motion = { Pulse = { 0.35, 1 }, Period = 2.6 } },
      { Texture = "TrollGlow", Point = "BOTTOMINNER", Width = 130, Height = 130, X = -137, Y = -100, Color = "Torch",
        Alpha = 0.5, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full",
        Motion = { Flicker = { Low = 0.55, Speed = 6 } } },
      { Texture = "TrollTorch", Point = "BOTTOMINNER", Width = 56, Height = 112, X = -100, Y = -84, Layer = "ARTWORK",
        SubLevel = 1, Sizes = "Full" },
      { Texture = "TrollFlame", Point = "BOTTOMINNER", Width = 56, Height = 56, X = -100, Y = -155, Layer = "ARTWORK",
        SubLevel = 2, Sizes = "Full", Motion = { Flicker = { Low = 0.65, Speed = 8 } } },
      { Texture = "TrollFrogSit", Point = "BOTTOMINNER", Width = 80, Height = 80, X = -112, Y = -6, Layer = "ARTWORK",
        SubLevel = 1, Sizes = "Full" },
      { Texture = "TrollFrogEyes", Point = "BOTTOMINNER", Width = 80, Height = 80, X = -112, Y = -6, Layer = "ARTWORK",
        SubLevel = 2, Sizes = "Full", Motion = { Blink = { Every = { 3, 8 }, Time = 0.14, Twice = 0.25 } } },
      -- A lashed joint where the pole meets the bottom rail.
      { Texture = "TrollCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Full" },
      -- A small bag: the pole down both sides (the outer side its own art, lit from the top left), the thatched rail along
      -- its top, the lower rail along its bottom, a solid lashed joint at each corner over the ends.
      { Texture = "TrollFrame", Point = "INNER", Width = 32, Tile = 128, X = -16, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "TrollFrameOuter", Point = "OUTER", Width = 32, Tile = 128, X = -16, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "TrollTop", Point = "TOP", Height = 32, Tile = 128, Y = -8, Start = 20, End = 20, SubLevel = 3,
        Sizes = "Small" },
      { Texture = "TrollBase", Point = "BOTTOM", Height = 16, Tile = 128, Y = 4, Start = 20, End = 20,
        SubLevel = 3, Sizes = "Small" },
      { Texture = "TrollCornerTL", Point = "TOPINNER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "TrollCornerTR", Point = "TOPOUTER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "TrollCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "TrollCornerBR", Point = "BOTTOMOUTER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
    },
    -- Mojo-green motes drifting up and jungle leaves drifting down the feather on a breeze, out into the world, a few
    -- leaves and motes behind the items, a gust now and then (BetterBags' NextSnow). Appearance > Animation > Snow, Leaves
    -- and Stars turns them off.
    Snow = {
      Flakes = {
        { Where = "Feather", Texture = "TrollLeaf", Count = 9, Size = { 10, 17 }, Fall = { 12, 26 }, Drift = 14,
          Wobble = { 9, 0.5 }, Alpha = { 0.65, 1 }, Colors = { "White" }, BlendMode = "BLEND" },
        { Where = "Feather", Texture = "TrollMote", Count = 12, Size = { 3, 7 }, Fall = { 4, 10 }, Drift = 10,
          Wobble = { 6, 0.4 }, Alpha = { 0.3, 0.7 }, Colors = { "Mojo", "MojoLight" }, BlendMode = "ADD" },
        { Where = "Feather", Texture = "TrollMote", Count = 4, Size = { 3, 6 }, Fall = { 6, 14 }, Drift = 6,
          Wobble = { 5, 0.35 }, Alpha = { 0.3, 0.65 }, Colors = { "VoodooLight", "Ghost" }, BlendMode = "ADD" },
        { Where = "Body", Texture = "TrollLeaf", Count = 3, Size = { 9, 13 }, Fall = { 8, 14 }, Drift = 8,
          Wobble = { 6, 0.3 }, Alpha = { 0.12, 0.26 }, Colors = { "White" }, BlendMode = "BLEND" },
        { Where = "Body", Texture = "TrollMote", Count = 5, Size = { 3, 5 }, Fall = { 6, 12 }, Drift = 6,
          Wobble = { 5, 0.3 }, Alpha = { 0.1, 0.2 }, Colors = { "Mojo" }, BlendMode = "ADD" },
      },
      Gusts = { Every = 16, Time = 2.4, Strength = 56 },
    },
    -- Opening (a voodoo mask cackles and spits the bag out in green smoke) and closing (the bag is hexed into a frog that
    -- hops away): this addon's Hex, themes/next/Hex.lua.
    Hex = {
      Open = {
        Reveal = { 0.72, 0.9 }, Away = { 0.9, 1.02 }, Margin = 40,
        Mask = { Texture = "TrollMask", Jaw = "TrollJaw", Eyes = "TrollMaskEyes", Color = "White", EyeColor = "Mojo",
          Size = 230, MaxShare = 0.6, In = { 0, 0.12 }, Out = { 0.66, 0.84 } },
        Cackle = { Time = { 0.1, 0.46 }, Chomps = 4, Open = 0.22, Shake = 5, Tilt = 10 },
        Spit = { Texture = "TrollBody", Color = "White", Tile = 256, Time = { 0.46, 0.72 }, Overshoot = 0.04, Open = 0.3 },
        Smoke = { Texture = "TrollSmoke", Colors = { "MojoDeep", "Mojo", "MojoDeep" }, Alpha = 0.45, Count = 30,
          Size = { 50, 110 }, Life = { 0.4, 0.75 }, Rise = 70, Drift = 130, Growth = 1.8 },
        Sparks = { Texture = "TrollSpark", Colors = { "Mojo", "Bone" }, BlendMode = "ADD", Count = 16, Size = { 8, 16 },
          Life = 0.45, Speed = { 200, 380 } },
      },
      Close = {
        Hide = 0.2, Vanish = { 0.12, 0.2 }, Margin = 40,
        Body = { Texture = "TrollBody", Color = "White", Tile = 256, In = { 0, 0.12 } },
        Hex = { Texture = "TrollHexGlyph", Frames = 4, Colors = { "Mojo", "Voodoo" }, Alpha = 0.9, BlendMode = "ADD",
          Count = 12, Size = { 36, 56 }, Time = { 0.04, 0.46 }, Spin = 300, Radius = 1.2 },
        Morph = { Time = { 0.34, 0.94 }, Squash = 0.45, Wobble = 18, Color = "Mojo", To = 0.5 },
        Frog = { Texture = "TrollFrog", Frames = 4, Color = "White", Size = 80, MaxShare = 0.35, Hops = 3, Height = 0.25,
          Time = { 0.94, 1.84 }, Blink = 0.14 },
        Smoke = { Texture = "TrollSmoke", Colors = { "Mojo", "Voodoo" }, Alpha = 0.6, Count = 24, Size = { 50, 110 },
          Life = { 0.5, 0.75 }, Rise = 50, Drift = 50, Growth = 1.6 },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "Mojo", Alpha = 0.14, X = 24, Y = 14, BlendMode = "ADD" },
    -- A thin bamboo-gold line out of the window, and a glint gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Gold", BlendMode = "BLEND",
      Glow = { { 0, 0.9 }, { 2, 0.25 }, { -2, 0.25 } } },
    Spark = { Texture = "TrollGlint", Size = 22, Growth = 8, Color = "MojoLight", BlendMode = "ADD" },
    Cloud = false,
    Buttons = { Color = "Text", HoverColor = "VoodooLight", ArtColor = "Art", ArtHoverColor = "White" },
  },

  Search = {
    Edge = { Color = "Gold", Size = 1, Idle = 0.3, Hover = 0.55, Focus = 0.9 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "VoodooLight" },
  },

  Sections = {
    Line = { Color = "Gold", From = 0.5, To = 0, Size = 1 },
    Highlight = { Color = "Mojo", From = 0.07, To = 0 },
  },

  Tabs = {
    Fill = { Texture = "TrollTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "TrollTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Voodoo", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Gold", Inner = 0.1, Outer = 0.5, Size = 1 },
  },

  -- Mojo light, voodoo purple and a little ghost blue.
  Sparkles = {
    Texture = "TrollEmber",
    BlendMode = "ADD",
    Colors = { "Mojo", "MojoLight", "VoodooLight", "Ghost" },
    TwinkleSpeed = 4,
    TwinkleDepth = 0.5,
    Shrink = 0.3,
  },

  Chain = { Color = "Gold", BeadColor = "GoldLight", KnotColor = "Voodoo" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.45 } },

  Dock = {
    Card = jungle(),
    Glow = { Color = "Gold" },
  },

  Currency = {
    Bar = { Track = { Color = "Text", Alpha = 0.15 }, Fill = { Color = "Voodoo", Alpha = 0.8 },
      Capped = { Color = "Ochre" } },
    Hover = { Color = "Text", Alpha = 0.06 },
    Drop = { Color = "Gold", Alpha = 0.4 },
    Slot = { Color = "Text" },
    Tracker = {
      Fill = jungle(),
      Edge = { Color = "Leather", Alpha = 0.7 },
    },
  },

  Settings = {
    Fill = jungle(),
    Wash = false,
    Edge = { Color = "Leather", Alpha = 0.7 },
    Sidebar = { Fill = { Color = "Text", Alpha = 0.05 }, Line = { Color = "Leather", Alpha = 0.6 } },
    Brand = { IconColor = "Gold", Line = { Color = "Gold", Alpha = 0.5 } },
    Search = { IconColor = "Text" },
    Back = { IconColor = "Text" },
    Nav = {
      Indicator = { Color = "Voodoo" },
      SelectedFill = { Color = "VoodooDeep", Alpha = 0.4 },
      HoverFill = { Color = "Text", Alpha = 0.06 },
    },
    Header = { Close = { Color = "Text", HoverColor = "VoodooLight" } },
    Content = {
      Card = { Color = "Text", Alpha = 0.04 },
      Divider = { Color = "Text", Alpha = 0.14 },
      Hover = { Color = "Text", Alpha = 0.06 },
    },
    Footer = { Line = { Color = "Leather", Alpha = 0.6 } },
    Cards = {
      Fill = { Color = "Text", Alpha = 0.04 }, HoverFill = { Color = "Text", Alpha = 0.09 },
      Edge = { Color = "Text", Alpha = 0.28 }, SelectedEdge = { Color = "Voodoo", Alpha = 0.9 },
    },
    Categories = {
      Indicator = { Color = "Voodoo" },
      SelectedFill = { Color = "VoodooDeep", Alpha = 0.4 },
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
      ThumbHover = { Color = "LeatherLight", Alpha = 0.9 }, ThumbDrag = { Color = "Voodoo", Alpha = 0.9 },
    },
    Toggle = {
      On = { Color = "VoodooDeep", Alpha = 0.95 }, Edge = { Color = "Leather", Alpha = 0.7 },
      Knob = { Color = "Text" }, KnobOn = { Color = "White" }, Hover = { Color = "Text", Alpha = 0.07 },
    },
    Button = {
      Plain = {
        Fill = plate("TrollButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plate("TrollButtonPlain", "White"),
        PressedFill = plate("TrollButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("TrollButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plate("TrollButton", "White"),
        PressedFill = plate("TrollButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("TrollButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plate("TrollButtonDanger", "White"),
        PressedFill = plate("TrollButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "StoneLight" } },
    Slider = { Fill = { Color = "Voodoo" }, Thumb = { Color = "LeatherLight" }, ThumbHover = { Color = "White" } },
    Dropdown = { Edge = { Color = "StoneLight" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = jungle(),
      Edge = { Color = "Leather", Alpha = 0.7 },
      HoverFill = { Color = "VoodooDeep", Alpha = 0.4 },
      Check = { Color = "Voodoo" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Voodoo" }, Line = { Color = "Leather", Alpha = 0.6 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "Mojo", Alpha = 0.12 },
    },
    Dialog = {
      Card = jungle(),
      Edge = { Color = "Leather", Alpha = 0.7 },
    },
  },

  Vendor = {
    Highlight = { 0.45, 0.95, 0.4, 0.1 },
    CardFill = { 0.92, 0.88, 0.76, 0.04 },
    CardHover = { 0.92, 0.88, 0.76, 0.08 },
  },

  -- Item buttons set into the hide: the icon cropped, a dark leather edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.03, 0.06, 0.05, 0.92 }, BorderColor = { 0.78, 0.66, 0.38, 0.85 }, EdgeSize = 1 },
    Highlight = { Color = { 0.45, 0.95, 0.4, 0.18 } },
    Pushed = { Color = { 0.45, 0.95, 0.4, 0.3 } },
  },
})
