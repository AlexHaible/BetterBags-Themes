local _, ns = ...

-- Races - Blood Elf, for BetterBags Next: Silvermoon City in Quel'Thalas, "radiant white stone ... adorned with crimson
-- tapestry", its "majestic spires", the phoenix their blazon, floating mana crystals, magic "brooms that constantly sweep
-- their streets" (warcraft.wiki.gg). Asked: "we need to make another really, really fancy theme for blood elves. do some
-- research on blood elf architecture (silvermoon city, quel'thalas, the sunwell, sweeping red-and-gold spires, ornate
-- filigree, floating arcane brooms and self-sweeping magic, phoenix and sunburst motifs, verdant spheres), and make it
-- really glam like the others, with cool open and close animations (maybe open is golden arcane runes tracing the
-- window's filigree frame while a phoenix sweeps across and leaves it shimmering into place in its wake, and close is
-- the window bursting into phoenix fire and burning down to glowing embers that drift up toward a sunwell-style
-- radiance? floating mana crystals orbiting the frame and gold leaf peeling and reforming would be cool touches too.) be
-- super creative here. go nuts."
--   At rest: a body of deep crimson velvet with a faint gold damask, dark so text reads; a frame of radiant white marble
--     inlaid with gold filigree: down the inner side a slender pilaster with rubies set in it, along the top an arch band
--     of filigree with gold sunburst medallions, along the bottom a thin gold filigree band; by the title the theme's own
--     emblem (not the game's crest): a gold phoenix rising in a sunburst on a crimson roundel rimmed in marble, a warm
--     light breathing behind it, a ring of six mana crystals slowly turning round it. In the feather a floating mana
--     crystal bobbing near the top, an arcane broom sweeping by itself, and a verdant sphere at the foot, its orb
--     pulsing; gold motes drift down the feather and faintly behind the items. A small bag has the marble pilaster down
--     both sides (the outer side its own art) and solid marble blocks capping its corners. Gold glints and sun and mana colours for
--     sparkles; crimson tabs, the chosen one gold-rimmed with a sun-glow line; buttons of gold and crimson.
--   Opening and closing (this addon's ns.Sunfire, Sunfire.lua): a sunburst ignites in the bag's middle and a phoenix of
--     fire bursts out of it, loops once round the bag on a ribbon of fire and leaves past the inner side, while lines of
--     golden light trace the frame and mana crystals orbit, and the bag gilds itself in: cells of gold leaf flip in from
--     its middle outward and turn over to its crimson. Closing, a soft ignition
--     and the bag burns down from the top in a ragged front of flame, its colours from sun white through gold to crimson;
--     embers and gold leaf are drawn up from the front into a sunwell's radiance at its top.
--   Display text in Cormorant SC SemiBold (titles; Christian Thalmann) and Bellefair (sections, tabs; Nick Shinn), fonts/
--     bloodelf, both SIL Open Font License, Latin alphabets only, so other locales draw the client's font; text a warm
--     ivory, its accents gold, every line with a dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_bloodelf.py's; ornaments are drawn for a bag whose inner side is on the left
-- (the backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "BloodElf\\"
local FONTS = ns.FONTS .. "bloodelf\\"
-- The locales whose alphabets Cormorant SC and Bellefair cover (Latin).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in Cormorant SC (regal small capitals, for large text) or Bellefair (elegant, for smaller text).
local function titled(size, color, shadow)
  return { File = FONTS .. "CormorantSC-SemiBold.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

local function cut(size, color, shadow)
  return { File = FONTS .. "Bellefair-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (gold and crimson, crimson, dark red), in three pieces whatever its width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- Crimson velvet, tiled at its own size, for every surface.
local function stone()
  return { Texture = "BloodElfBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

ns.RegisterNextTheme({
  Name = "RacesBloodElf",
  DisplayName = "Races - Blood Elf",
  Description = "Silvermoon and Quel'Thalas: traced in gold as a phoenix sweeps it into place, burned down in phoenix "
    .. "fire into a sunwell's radiance.",

  Palette = {
    Body = { 0.16, 0.035, 0.045, 1 },
    Stone = { 0.16, 0.035, 0.045, 1 },
    StoneLight = { 0.34, 0.12, 0.12, 1 },
    StoneShade = { 0.06, 0.012, 0.016, 1 },
    -- A sun-gold light over the top of the body, blended.
    Wash = { 1, 0.8, 0.45, 0.06 },
    Feather = { 0.06, 0.015, 0.02, 0.9 },
    -- Gold where Default is gold, sun-white where it is lavender; flame, crimson, mana and fel.
    Gold = { 0.96, 0.78, 0.38, 1 },
    GoldLight = { 1, 0.92, 0.62, 1 },
    Lavender = { 1, 0.9, 0.7, 1 },
    SunWhite = { 1, 0.95, 0.82, 1 },
    Flame = { 1, 0.55, 0.2, 1 },
    Crimson = { 0.85, 0.16, 0.18, 1 },
    Mana = { 0.45, 0.75, 1, 1 },
    ManaLight = { 0.72, 0.9, 1, 1 },
    Fel = { 0.55, 0.95, 0.4, 1 },
    -- The sunburst and the sunwell's radiance, softened.
    RadianceGold = { 1, 0.86, 0.55, 0.85 },
    Text = { 0.97, 0.93, 0.86, 1 },
    TextSoft = { 0.86, 0.81, 0.74, 1 },
    Muted = { 0.68, 0.58, 0.55, 1 },
    Alarm = { 1, 0.55, 0.4, 1 },
    SearchHint = { 0.75, 0.66, 0.62, 1 },
    Shadow = { 0.03, 0.005, 0.01, 0.9 },
    Tab = { 0.16, 0.035, 0.045, 0.95 },
    TabSelected = { 0.3, 0.08, 0.08, 0.97 },
    Card = { 0.16, 0.035, 0.045, 0.98 },
    Scrim = { 0.04, 0.01, 0.01, 0.5 },
    SearchFill = { 0.07, 0.015, 0.02, 0.95 },
    SearchFillFocus = { 0.12, 0.03, 0.035, 0.97 },
    ButtonIcon = { 0.97, 0.93, 0.86, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 1, 0.92, 0.62, 1 },
    Warbank = { 0.45, 0.75, 1, 1 },
    WarbankWash = { 0.15, 0.3, 0.55, 0.18 },
    Guild = { 0.55, 0.95, 0.4, 1 },
    GuildWash = { 0.18, 0.4, 0.15, 0.18 },
    ControlFill = { 0.07, 0.015, 0.02, 1 },
    ControlHover = { 0.13, 0.03, 0.035, 1 },
    ControlPressed = { 0.05, 0.01, 0.015, 1 },
    Track = { 0.34, 0.14, 0.13, 1 },
    Danger = { 0.85, 0.25, 0.2, 1 },
    Emerald = { 0.55, 0.95, 0.4, 1 },
    Sidebar = { 0.97, 0.93, 0.86, 0.04 },
    Gain = { 0.62, 0.95, 0.6, 1 },
    Capped = { 1, 0.55, 0.4, 1 },
    Unaffordable = { 1, 0.55, 0.4, 1 },
  },

  Textures = {
    BloodElfBody = ART .. "body.png",
    BloodElfFrame = ART .. "frame.png",
    BloodElfFrameOuter = ART .. "frame_outer.png",
    BloodElfArch = ART .. "arch.png",
    BloodElfBase = ART .. "base.png",
    BloodElfCrest = ART .. "crest.png",
    BloodElfGlow = ART .. "glow.png",
    BloodElfRing = ART .. "ring.png",
    BloodElfBroom = ART .. "broom.png",
    BloodElfSphere = ART .. "sphere.png",
    BloodElfSphereGlow = ART .. "sphere_glow.png",
    BloodElfCrystal = ART .. "crystal.png",
    BloodElfMote = ART .. "mote.png",
    BloodElfGlint = ART .. "glint.png",
    BloodElfCornerTL = ART .. "corner_tl.png",
    BloodElfCornerTR = ART .. "corner_tr.png",
    BloodElfCornerBL = ART .. "corner_bl.png",
    BloodElfCornerBR = ART .. "corner_br.png",
    BloodElfTab = ART .. "tab.png",
    BloodElfTabSelected = ART .. "tab_selected.png",
    BloodElfButton = ART .. "button.png",
    BloodElfButtonPlain = ART .. "button_plain.png",
    BloodElfButtonDanger = ART .. "button_danger.png",
    -- The sunfire engine's art (opening and closing).
    BloodElfPhoenix = ART .. "phoenix.png",
    BloodElfTrail = ART .. "trail.png",
    BloodElfLine = ART .. "line.png",
    BloodElfSpark = ART .. "spark.png",
    BloodElfGoldLeaf = ART .. "goldleaf.png",
    BloodElfFlame = ART .. "flame.png",
    BloodElfEdge = ART .. "edge.png",
    BloodElfEmber = ART .. "ember.png",
    BloodElfLeaf = ART .. "leaf.png",
    BloodElfRadiance = ART .. "radiance.png",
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
    -- The title starts past the emblem (a full bag) and the corner piece (a small one).
    TitleInset = 16,
  },

  Motion = {
    -- The sunfire overlays the panel, so the plain slide under it is quick; sections settle into place softly.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.42, Stagger = 0.04 },
    Ease = { Cascade = "outCubic" },
    Rise = 8,
  },

  Panel = {
    Fill = stone(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "BLEND" },
    Edge = false,
    DropGlow = { Color = "Gold", Alpha = 0.18, BlendMode = "ADD" },
    Ornaments = {
      -- A full bag: the marble pilaster down its inner side over its edge, the filigree arch band inside its top, the
      -- gold band along its bottom; by the title the phoenix emblem, a warm light breathing behind it, a ring of mana
      -- crystals slowly turning round it.
      { Texture = "BloodElfFrame", Point = "INNER", Width = 24, Tile = 192, X = -12, SubLevel = 2, Sizes = "Full" },
      { Texture = "BloodElfArch", Point = "TOP", Height = 24, Tile = 96, SubLevel = 3, Sizes = "Full" },
      { Texture = "BloodElfBase", Point = "BOTTOM", Height = 12, Tile = 96, SubLevel = 3, Sizes = "Full" },
      { Texture = "BloodElfGlow", Point = "TOPINNER", Width = 150, Height = 150, X = -75, Y = -43, Color = "SunWhite",
        BlendMode = "ADD", SubLevel = 4, Sizes = "Full", Motion = { Pulse = { 0.14, 0.34 }, Period = 4 } },
      { Texture = "BloodElfRing", Point = "TOPINNER", Width = 100, Height = 100, X = -50, Y = -18, SubLevel = 5,
        Sizes = "Full", Motion = { Spin = 1, Period = 16 } },
      { Texture = "BloodElfCrest", Point = "TOPINNER", Width = 56, Height = 56, X = -28, Y = 4, SubLevel = 6,
        Sizes = "Full" },
      -- In the feather: a mana crystal floating near the top, bobbing; an arcane broom sweeping by itself; a verdant
      -- sphere at the foot, its orb pulsing.
      { Texture = "BloodElfCrystal", Point = "TOPINNER", Width = 22, Height = 44, X = -86, Y = 76, Layer = "BACKGROUND",
        SubLevel = 6, Sizes = "Full", Motion = { Bob = 5, Period = 3.4 } },
      { Texture = "BloodElfBroom", Point = "TOPINNER", Width = 32, Height = 64, X = -104, Y = 210, Layer = "BACKGROUND",
        SubLevel = 6, Sizes = "Full", Motion = { Sway = 12, Origin = "TOP", Period = 2.6 } },
      { Texture = "BloodElfGlow", Point = "BOTTOMINNER", Width = 130, Height = 130, X = -131, Y = 25, Color = "Fel",
        Alpha = 0.4, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full",
        Motion = { Pulse = { 0.25, 0.55 }, Period = 3 } },
      { Texture = "BloodElfSphere", Point = "BOTTOMINNER", Width = 72, Height = 72, X = -100, Y = -6,
        Layer = "ARTWORK", SubLevel = 1, Sizes = "Full" },
      { Texture = "BloodElfSphereGlow", Point = "BOTTOMINNER", Width = 72, Height = 72, X = -100, Y = -6,
        Color = "Fel", BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 2, Sizes = "Full",
        Motion = { Pulse = { 0.2, 0.5 }, Period = 3 } },
      -- A marble block capping the joint where the pilaster meets the bottom band.
      { Texture = "BloodElfCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Full" },
      -- A small bag: the marble pilaster down both sides (the outer side its own art, lit from the top left), the arch
      -- band along its top, the gold band along its bottom, a solid marble block at each corner capping the joints (the
      -- bands and pilasters end under it).
      { Texture = "BloodElfFrame", Point = "INNER", Width = 24, Tile = 192, X = -12, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "BloodElfFrameOuter", Point = "OUTER", Width = 24, Tile = 192, X = -12, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "BloodElfArch", Point = "TOP", Height = 24, Tile = 96, Y = -6, Start = 20, End = 20, SubLevel = 3,
        Sizes = "Small" },
      { Texture = "BloodElfBase", Point = "BOTTOM", Height = 12, Tile = 96, Y = 4, Start = 20, End = 20,
        SubLevel = 3, Sizes = "Small" },
      { Texture = "BloodElfCornerTL", Point = "TOPINNER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "BloodElfCornerTR", Point = "TOPOUTER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "BloodElfCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "BloodElfCornerBR", Point = "BOTTOMOUTER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
    },
    -- Gold motes drifting down the feather, out into the world, and a few behind the items, a gust now and then
    -- (BetterBags' NextSnow, as the Halloween theme's leaves). Appearance > Animation > Snow, Leaves and Stars turns
    -- them off.
    Snow = {
      Flakes = {
        { Where = "Feather", Texture = "BloodElfMote", Count = 12, Size = { 4, 8 }, Fall = { 8, 18 }, Drift = 6,
          Wobble = { 6, 0.35 }, Alpha = { 0.35, 0.75 }, Colors = { "Gold", "SunWhite", "Flame" }, BlendMode = "ADD" },
        { Where = "Body", Texture = "BloodElfMote", Count = 5, Size = { 3, 6 }, Fall = { 5, 12 }, Drift = 4,
          Wobble = { 5, 0.3 }, Alpha = { 0.12, 0.24 }, Colors = { "Gold", "SunWhite" }, BlendMode = "ADD" },
      },
      Gusts = { Every = 20, Time = 2.4, Strength = 50 },
    },
    -- Gilded in as a phoenix loops round it, burned down in phoenix fire into a sunwell's radiance (this addon's Sunfire,
    -- themes/next/Sunfire.lua). Opening: a sunburst 300 across ignites in the bag's middle from 0 to 0.34, turning; a
    -- phoenix 170 across bursts out of it from 0.06, spirals out and loops once round the bag, a ribbon of fire behind it,
    -- and leaves 160 past the inner side by 0.82; lines of golden light trace the frame both ways from the top inner
    -- corner from 0.1 to 0.5; six mana crystals orbit the bag's middle from 0.02 to 0.95; the bag gilds itself in, 6 x 9
    -- cells of gold leaf flipping in from its middle outward from 0.22 and turning over to its crimson by 0.68. The bag
    -- shows under it from 0.68 to 0.86 (a bank waits a second for its panel to have shown), fading out by 0.95.
    -- Closing: the bag turns to 18 columns of its own crimson as it fades (0.14 to 0.3) and hides at 0.32; a soft
    -- ignition swells over it from 0.3 to 0.52 as it burns down from the top from 0.3 to 0.86 in a ragged front of flame,
    -- gold to flame to crimson; embers and gold leaf are drawn up from the front into a sunwell's radiance
    -- at its top, lit from 0.3 to 1.9 (until the last arrives), gone by 1.9.
    Sunfire = {
      Open = {
        Reveal = { 0.68, 0.86 },
        Away = { 0.86, 0.95 },
        Trace = { Texture = "BloodElfLine", Color = "GoldLight", Width = 10, Tile = 64, Time = { 0.1, 0.5 },
          Spark = "BloodElfSpark", SparkColor = "SunWhite", SparkSize = 30 },
        Burst = { Texture = "BloodElfRadiance", Color = "RadianceGold", Size = 300, Time = { 0, 0.34 }, Spin = 40 },
        Phoenix = { Texture = "BloodElfPhoenix", Color = "White", Frames = 4, Rate = 12, Size = 170,
          Time = { 0.06, 0.82 }, Turns = 1, Trail = "BloodElfTrail", TrailColor = "Flame", TrailWidth = 60,
          TrailLag = 0.14, Segments = 12, Reach = 160 },
        Gild = { Texture = "BloodElfBody", Color = "White", Tile = 256, Leaf = "BloodElfGoldLeaf", LeafColor = "White",
          LeafTile = 128, Across = 6, Down = 9, Sweep = { 0.22, 0.5 }, Stagger = 0.06, Each = 0.18 },
        Crystals = { Texture = "BloodElfCrystal", Colors = { "White" }, Count = 6, Size = 30, Orbit = { 0.72, 0.42 },
          Turns = 0.35, Time = { 0.02, 0.95 } },
      },
      Close = {
        Hide = 0.32,
        Vanish = { 0.14, 0.3 },
        Burn = { Texture = "BloodElfBody", Color = "White", Tile = 256, In = { 0.04, 0.12 }, Time = { 0.3, 0.86 },
          Columns = 18, Ragged = 22, Edge = "BloodElfEdge", EdgeColor = "Flame", EdgeHeight = 10 },
        Ignite = { Texture = "BloodElfGlow", Color = "Flame", Time = { 0.3, 0.52 } },
        Flames = { Texture = "BloodElfFlame", Colors = { "Gold", "Flame", "Crimson" }, Height = 120,
          Tile = 128, Scroll = 0.6 },
        Embers = { Texture = "BloodElfEmber", Colors = { "Flame", "Gold", "SunWhite" }, Count = 44, Size = { 8, 14 },
          Life = 0.8, Sway = { 10, 1.2 } },
        Leaf = { Texture = "BloodElfLeaf", Colors = { "White" }, Count = 14, Size = { 16, 24 }, Life = 1.0,
          Sway = { 14, 0.9 }, Spin = 220 },
        Radiance = { Texture = "BloodElfRadiance", Color = "RadianceGold", Size = 260, Time = { 0.3, 1.9 } },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "SunWhite", Alpha = 0.2, X = 24, Y = 14, BlendMode = "ADD" },
    -- A thin gold line out of the window, and a glint gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Gold", BlendMode = "BLEND",
      Glow = { { 0, 0.9 }, { 2, 0.25 }, { -2, 0.25 } } },
    Spark = { Texture = "BloodElfGlint", Size = 22, Growth = 8, Color = "GoldLight", BlendMode = "ADD" },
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
    Fill = { Texture = "BloodElfTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "BloodElfTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Gold", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Gold", Inner = 0.1, Outer = 0.5, Size = 1 },
  },

  -- Gold glints, sun and flame, a little mana blue.
  Sparkles = {
    Texture = "BloodElfGlint",
    BlendMode = "ADD",
    Colors = { "Gold", "GoldLight", "SunWhite", "Flame", "Mana" },
    TwinkleSpeed = 5,
    TwinkleDepth = 0.5,
    Shrink = 0.3,
  },

  Chain = { Color = "Gold", BeadColor = "GoldLight", KnotColor = "Gold" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.45 } },

  Dock = {
    Card = stone(),
    Glow = { Color = "Gold" },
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
      SelectedFill = { Color = "Gold", Alpha = 0.12 },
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
      SelectedFill = { Color = "Gold", Alpha = 0.12 },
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
      Knob = { Color = "Text" }, KnobOn = { Color = "White" }, Hover = { Color = "Text", Alpha = 0.06 },
    },
    Button = {
      Plain = {
        Fill = plate("BloodElfButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plate("BloodElfButtonPlain", "White"),
        PressedFill = plate("BloodElfButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("BloodElfButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plate("BloodElfButton", "White"),
        PressedFill = plate("BloodElfButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("BloodElfButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plate("BloodElfButtonDanger", "White"),
        PressedFill = plate("BloodElfButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "StoneLight" } },
    Slider = { Fill = { Color = "Gold" }, Thumb = { Color = "GoldLight" }, ThumbHover = { Color = "White" } },
    Dropdown = { Edge = { Color = "StoneLight" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = stone(),
      Edge = { Color = "Gold", Alpha = 0.45 },
      HoverFill = { Color = "Gold", Alpha = 0.12 },
      Check = { Color = "Gold" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Gold" }, Line = { Color = "Gold", Alpha = 0.35 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "Gold", Alpha = 0.12 },
    },
    Dialog = {
      Card = stone(),
      Edge = { Color = "Gold", Alpha = 0.45 },
    },
  },

  Vendor = {
    Highlight = { 1, 0.8, 0.45, 0.1 },
    CardFill = { 0.96, 0.92, 0.86, 0.035 },
    CardHover = { 0.96, 0.92, 0.86, 0.07 },
  },

  -- Item buttons set into the velvet: the icon cropped, a gold edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.06, 0.012, 0.016, 0.92 }, BorderColor = { 0.72, 0.56, 0.28, 0.85 }, EdgeSize = 1 },
    Highlight = { Color = { 1, 0.8, 0.45, 0.18 } },
    Pushed = { Color = { 1, 0.8, 0.45, 0.28 } },
  },
})
