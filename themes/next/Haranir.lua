local _, ns = ...

-- Races - Haranir, for BetterBags Next: a root cathedral glowing in the deep. Per the Warcraft wiki (warcraft.wiki.gg, read
-- 2026-11-22): of the Haranir, "a reclusive humanoid race that resides in Harandar, a primordial jungle that lies where
-- the roots of the World Trees converge"; "subterranean guardians of sacred and hidden lands"; "grayish-purple skin
-- partially covered in dark fur and quills"; "clothing made out of leaves and thorns and can shapeshift into bats"; "A
-- deeply spiritual race connected to the earth"; "They can read the history of an ancient by reading the rings of wood
-- in their roots."; "The Zur'ashar are the haranir's historians and artists, both painting records of history on the
-- walls of Harandar." Of the playable race, "Customization options include a bioluminescent face and body paint in a
-- variety of patterns.", and the racial traits Rootwalking, Thorn Bloom, One with Nature and Subterranean Predator. Of
-- Harandar: "A bioluminscent primordial jungle" (sic); "an underground cavern where the roots of all World Trees on
-- Azeroth converge"; fauna "mostly of florafaun and fungal creatures". Of the Great roots: "Wherever the roots stretch,
-- they seem to create an abundance of wild vegetation and a sense of peace." The pages read do not give any colour of
-- the bioluminescence, of Harandar, of their buildings or their crest, how their dwellings or the Den look, or the shapes
-- of their paint patterns: the palette, the glow colours, the painted marks (simple flowing lines, dots and spirals), the
-- emblem (a cut root's rings with a glowing spiral rising from its heart into a sprout, ringed by a thorned root) and both
-- animations are this theme's own. No game crest, model or art is copied; nothing hangs (roots grow up and along, never
-- dangle as curtains); no skulls.
--   At rest: the bag is a window woven of living root-wood in the deep (a body of dark loam pressed with root grain, a
--     few hair-thin mycelium threads glowing barely, dark enough for pale text); down the inner side two roots braided,
--     moss in their creases, small fungus caps glowing on them, and a fine painted glow-line beside them; along the top a
--     great root, leaves and thorns standing up from it, its painted line glowing and breathing; along the bottom roots
--     running into the loam with moss and small glowing caps; at the corners knotted root joints, each its own (a cluster
--     of glowing caps, a thorn bloom, a curled fern, a cut root showing its rings). By the title the theme's own emblem,
--     a soft light pulsing behind it. In the feather a few tiny glowing seeds high up, a small bat flitting, and at the
--     foot a grove of tall glowing mushrooms and ferns, its caps pulsing; luminous spores and dust drifting slowly down
--     the feather and faintly behind the items. Tabs of root-wood, the chosen one with a glowing line; buttons of
--     heartwood with a glow rim, bark, and a deep red for danger.
--   Opening and closing (this addon's ns.Tangle, Tangle.lua): roots and vines weave the window together with
--     bioluminescent spores; closing, it decomposes into the soil and is pulled underground by roots.
--   Display text in Eagle Lake (titles; Astigmatic) and Overlock Bold (sections, tabs; Dario Manuel Muhafara),
--     fonts/haranir, both SIL Open Font License, Latin alphabets only, so other locales draw the client's font; text
--     bone, every line with a dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_haranir.py's; ornaments are drawn for a bag whose inner side is on the left
-- (the backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "Haranir\\"
local FONTS = ns.FONTS .. "haranir\\"
-- The locales whose alphabets both fonts cover (Latin; each checked with a character map reader for every accented
-- letter of the eight, French's oe ligature included).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in Eagle Lake (an old calligraphic hand, for large text) or Overlock Bold (readable, for smaller text).
local function titled(size, color, shadow)
  return { File = FONTS .. "EagleLake-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

local function cut(size, color, shadow)
  return { File = FONTS .. "Overlock-Bold.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (heartwood, bark, deep red), in three pieces whatever its width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- The loam, tiled at its own size, for every surface.
local function loam()
  return { Texture = "HaranirBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

local TOP_FULL = { Point = "TOP", Height = 32, Tile = 128, SubLevel = 4, Sizes = "Full" }
local TOP_SMALL = { Point = "TOP", Height = 32, Tile = 128, Y = -8, Start = 12, End = 12, SubLevel = 4, Sizes = "Small" }

-- The great root's painted line breathing, slowly. Pulse is an Alpha animation from its first value to its second and
-- back (BetterBags next/ornaments.lua, setProto:move, BOUNCE).
local function glowline(point)
  local piece = { Texture = "HaranirGlowLine", Color = "Spore", BlendMode = "ADD",
    Motion = { Pulse = { 0.15, 0.6 }, Period = 3.8 } }
  for k, v in pairs(point) do
    piece[k] = v
  end
  return piece
end

ns.RegisterNextTheme({
  Name = "RacesHaranir",
  DisplayName = "Races - Haranir",
  Description = "A haranir root cathedral in the deep, living root-wood, moss and loam lit by glowing fungi and spores: "
    .. "roots and vines weave the bag together; closing, it rots into the soil and is pulled under by roots.",

  Palette = {
    Body = { 0.07, 0.06, 0.09, 1 },
    -- A faint wash of spore light over the top of the body, blended.
    Wash = { 0.52, 1, 0.86, 0.04 },
    Feather = { 0.03, 0.025, 0.04, 0.9 },
    -- The theme's own: loam, bark and its deep shade, heartwood (a cut root's rings), moss and leaf, thorn, the
    -- haranir's grayish purple and its deep shade, and the lights: spore (the main glow), lumen (greener), violet
    -- (fungal), amber (a rare warm sap); bone (text).
    Loam = { 0.07, 0.06, 0.09, 1 },
    Bark = { 0.36, 0.26, 0.22, 1 },
    BarkDeep = { 0.16, 0.11, 0.11, 1 },
    Heartwood = { 0.62, 0.44, 0.30, 1 },
    Moss = { 0.30, 0.46, 0.22, 1 },
    Leaf = { 0.44, 0.62, 0.30, 1 },
    Thorn = { 0.52, 0.40, 0.46, 1 },
    Haran = { 0.56, 0.48, 0.66, 1 },
    HaranDeep = { 0.16, 0.12, 0.20, 1 },
    Spore = { 0.52, 1, 0.86, 1 },
    Lumen = { 0.68, 0.94, 0.52, 1 },
    Violet = { 0.74, 0.52, 1, 1 },
    Amber = { 1, 0.76, 0.40, 1 },
    Bone = { 0.90, 0.88, 0.80, 1 },
    White = { 1, 1, 1, 1 },
    -- Spore light where Default is gold, the fungal violet where it is lavender.
    Gold = { 0.56, 0.92, 0.80, 1 },
    GoldLight = { 0.76, 1, 0.92, 1 },
    GoldDeep = { 0.22, 0.40, 0.36, 1 },
    Lavender = { 0.74, 0.52, 1, 1 },
    Text = { 0.90, 0.88, 0.80, 1 },
    TextSoft = { 0.80, 0.78, 0.74, 1 },
    Muted = { 0.62, 0.57, 0.62, 1 },
    Alarm = { 1, 0.48, 0.46, 1 },
    SearchHint = { 0.64, 0.60, 0.64, 1 },
    Shadow = { 0.01, 0.01, 0.02, 0.9 },
    Tab = { 0.10, 0.08, 0.11, 0.95 },
    TabSelected = { 0.20, 0.36, 0.32, 0.97 },
    Card = { 0.07, 0.06, 0.09, 0.98 },
    Scrim = { 0.01, 0.01, 0.02, 0.5 },
    SearchFill = { 0.04, 0.035, 0.05, 0.95 },
    SearchFillFocus = { 0.07, 0.06, 0.09, 0.97 },
    ButtonIcon = { 0.90, 0.88, 0.80, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 0.52, 1, 0.86, 1 },
    Warbank = { 0.40, 0.70, 0.62, 1 },
    WarbankWash = { 0.10, 0.26, 0.22, 0.18 },
    Guild = { 1, 0.76, 0.40, 1 },
    GuildWash = { 0.34, 0.22, 0.08, 0.18 },
    ControlFill = { 0.04, 0.035, 0.05, 1 },
    ControlHover = { 0.07, 0.06, 0.09, 1 },
    ControlPressed = { 0.03, 0.025, 0.035, 1 },
    Track = { 0.24, 0.20, 0.24, 1 },
    Danger = { 0.78, 0.22, 0.28, 1 },
    Emerald = { 0.30, 0.62, 0.40, 1 },
    Sidebar = { 0.90, 0.88, 0.80, 0.05 },
    Gain = { 0.60, 0.94, 0.62, 1 },
    Capped = { 1, 0.48, 0.46, 1 },
    Unaffordable = { 1, 0.48, 0.46, 1 },
  },

  Textures = {
    HaranirBody = ART .. "body.png",
    HaranirFrame = ART .. "frame.png",
    HaranirFrameOuter = ART .. "frame_outer.png",
    HaranirTop = ART .. "top.png",
    HaranirGlowLine = ART .. "glowline.png",
    HaranirBase = ART .. "base.png",
    HaranirCrest = ART .. "crest.png",
    HaranirGlow = ART .. "glow.png",
    HaranirGrove = ART .. "grove.png",
    HaranirGroveGlow = ART .. "grove_glow.png",
    HaranirBat = ART .. "bat.png",
    HaranirSeeds = ART .. "seeds.png",
    HaranirMote = ART .. "mote.png",
    HaranirGlint = ART .. "glint.png",
    HaranirEmber = ART .. "ember.png",
    HaranirFlake = ART .. "flake.png",
    HaranirCornerTL = ART .. "corner_tl.png",
    HaranirCornerTR = ART .. "corner_tr.png",
    HaranirCornerBL = ART .. "corner_bl.png",
    HaranirCornerBR = ART .. "corner_br.png",
    HaranirTab = ART .. "tab.png",
    HaranirTabSelected = ART .. "tab_selected.png",
    HaranirButton = ART .. "button.png",
    HaranirButtonPlain = ART .. "button_plain.png",
    HaranirButtonDanger = ART .. "button_danger.png",
    HaranirEdge = ART .. "edge.png",
    HaranirLine = ART .. "line.png",
    -- The tangle engine's art (opening and closing); HaranirBody, HaranirGlow and HaranirMote above are its too.
    HaranirRoot = ART .. "root.png",
    HaranirVine = ART .. "vine.png",
    HaranirTip = ART .. "tip.png",
    HaranirBloom = ART .. "bloom.png",
    HaranirCap = ART .. "cap.png",
    HaranirSpore = ART .. "spore.png",
    HaranirHalo = ART .. "halo.png",
    HaranirThread = ART .. "thread.png",
    HaranirSoil = ART .. "soil.png",
    HaranirCrumb = ART .. "crumb.png",
    HaranirLeaf = ART .. "leaf.png",
    HaranirRot = ART .. "rot.png",
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = titled(24, "Text"),
    Section = cut(14, "Text"),
    SectionRecent = cut(14, "Gold"),
    SectionFree = cut(13, "Muted"),
    Count = { Color = "Muted" },
    Tab = cut(13, "Text"),
    TabSelected = cut(13, "Bone"),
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
    LinkHover = { Color = "Bone" },
    MenuItem = { Color = "Text" },
    MenuItemSelected = { Color = "Gold" },
    DialogTitle = titled(20, "Gold"),
    DialogText = { Color = "TextSoft" },
    TopTab = cut(14, "Muted", false),
    TopTabHover = cut(14, "TextSoft", false),
    TopTabSelected = cut(14, "Gold", false),
    SettingsBrand = titled(24, "Text"),
    SettingsNavGroup = cut(13, "Gold", false),
    SettingsNav = { Color = "TextSoft" },
    SettingsNavHover = { Color = "Text" },
    SettingsNavSelected = { Color = "Text" },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = titled(27, "Text"),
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
    -- The title starts past the emblem (a full bag) and the corner joint (a small one).
    TitleInset = 16,
  },

  Motion = {
    -- The tangle engine overlays the panel, so the plain slide under it is quick; sections settle into place softly.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.4, Stagger = 0.035 },
    Ease = { Cascade = "outCubic" },
    Rise = 10,
  },

  Panel = {
    Fill = loam(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "BLEND" },
    Edge = false,
    DropGlow = { Color = "Spore", Alpha = 0.14, BlendMode = "ADD" },
    Ornaments = {
      -- A full bag: the braided roots down its inner side over its edge; the great root inside its top, its painted
      -- line breathing; roots into the loam along its bottom; by the title the emblem, spore light pulsing behind it.
      { Texture = "HaranirFrame", Point = "INNER", Width = 32, Tile = 128, X = -16, SubLevel = 2, Sizes = "Full" },
      { Texture = "HaranirTop", Point = "TOP", Height = 32, Tile = 128, SubLevel = 3, Sizes = "Full" },
      glowline(TOP_FULL),
      { Texture = "HaranirBase", Point = "BOTTOM", Height = 16, Tile = 128, SubLevel = 3, Sizes = "Full" },
      { Texture = "HaranirGlow", Point = "TOPINNER", Width = 96, Height = 96, X = -48, Y = -16, Color = "Spore",
        BlendMode = "ADD", SubLevel = 4, Sizes = "Full", Motion = { Pulse = { 0.15, 0.4 }, Period = 3.4 } },
      { Texture = "HaranirCrest", Point = "TOPINNER", Width = 62, Height = 62, X = -31, Y = 1, SubLevel = 6,
        Sizes = "Full" },
      -- In the feather: a few tiny glowing seeds high up (the art's seeds 6 to 60 down its 128, so drawn 96 at Y 40
      -- they float 44 to 85 down, between the title's ribbon and the tabs, which start at ContentTop, 110; 90 to 19
      -- out from the inner edge); a small bat flitting, rising and falling (Bob moves a piece up that far and back
      -- every Period, a Translation animation, BOUNCE; a bottom corner's Y is down too, so up is negative); at the foot
      -- the glowing grove, its caps pulsing.
      { Texture = "HaranirSeeds", Point = "TOPINNER", Width = 96, Height = 96, X = -102, Y = 40, Color = "Lumen",
        Alpha = 0.7, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full" },
      -- The bat's art spans x 14 to 114 of its 128, so drawn 56 wide at X -90 it flits 84 to 40 out.
      { Texture = "HaranirBat", Point = "BOTTOMINNER", Width = 56, Height = 56, X = -90, Y = -170,
        Layer = "BACKGROUND", SubLevel = 6, Sizes = "Full", Motion = { Bob = 6, Period = 5.5 } },
      -- The grove's art spans x 8 to 116 of its 128 (the mound fading out past them), so drawn 110 wide at X -120 it
      -- stands 113 to 20 out from the inner edge, its inner end faded under the corner joint (20 out at most).
      { Texture = "HaranirGrove", Point = "BOTTOMINNER", Width = 110, Height = 110, X = -120, Y = 2,
        Layer = "ARTWORK", SubLevel = 1, Sizes = "Full" },
      { Texture = "HaranirGroveGlow", Point = "BOTTOMINNER", Width = 110, Height = 110, X = -120, Y = 2,
        Color = "Spore", BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 2, Sizes = "Full",
        Motion = { Pulse = { 0.35, 0.9 }, Period = 3.0 } },
      -- A knotted root joint where the braid meets the loam.
      { Texture = "HaranirCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -24, Y = 10, SubLevel = 5,
        Sizes = "Full" },
      -- A small bag: the braid down both sides (the outer side its own art, lit from the top left); the great root
      -- along its top, its line breathing; roots into the loam along its bottom; a knotted joint at each corner over
      -- the ends.
      { Texture = "HaranirFrame", Point = "INNER", Width = 32, Tile = 128, X = -16, Start = 12, End = 12,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "HaranirFrameOuter", Point = "OUTER", Width = 32, Tile = 128, X = -16, Start = 12, End = 12,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "HaranirTop", Point = "TOP", Height = 32, Tile = 128, Y = -8, Start = 12, End = 12, SubLevel = 3,
        Sizes = "Small" },
      glowline(TOP_SMALL),
      { Texture = "HaranirBase", Point = "BOTTOM", Height = 16, Tile = 128, Y = 4, Start = 12, End = 12,
        SubLevel = 3, Sizes = "Small" },
      { Texture = "HaranirCornerTL", Point = "TOPINNER", Width = 44, Height = 44, X = -24, Y = -14, SubLevel = 5,
        Sizes = "Small" },
      { Texture = "HaranirCornerTR", Point = "TOPOUTER", Width = 44, Height = 44, X = -24, Y = -14, SubLevel = 5,
        Sizes = "Small" },
      { Texture = "HaranirCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -24, Y = 12, SubLevel = 5,
        Sizes = "Small" },
      { Texture = "HaranirCornerBR", Point = "BOTTOMOUTER", Width = 44, Height = 44, X = -24, Y = 12, SubLevel = 5,
        Sizes = "Small" },
    },
    -- Luminous spores and dust drifting slowly down the feather, out into the world, a few faintly behind the items
    -- (BetterBags' NextSnow: flakes only fall). Appearance > Animation > Snow, Leaves and Stars turns them off.
    Snow = {
      Flakes = {
        { Where = "Feather", Texture = "HaranirSpore", Count = 9, Size = { 4, 9 }, Fall = { 3, 8 }, Drift = 6,
          Wobble = { 6, 0.3 }, Alpha = { 0.35, 0.8 }, Colors = { "Spore", "Lumen", "Violet" }, BlendMode = "ADD" },
        { Where = "Feather", Texture = "HaranirFlake", Count = 7, Size = { 3, 6 }, Fall = { 4, 9 }, Drift = 5,
          Wobble = { 5, 0.4 }, Spin = 40, Alpha = { 0.25, 0.55 }, Colors = { "Thorn", "Bark" } },
        { Where = "Feather", Texture = "HaranirMote", Count = 3, Size = { 6, 10 }, Fall = { 2, 5 }, Drift = 4,
          Wobble = { 4, 0.25 }, Alpha = { 0.25, 0.5 }, Colors = { "Spore" }, BlendMode = "ADD" },
        { Where = "Body", Texture = "HaranirSpore", Count = 5, Size = { 3, 6 }, Fall = { 3, 7 }, Drift = 3,
          Wobble = { 5, 0.3 }, Alpha = { 0.06, 0.14 }, Colors = { "Spore", "Violet" }, BlendMode = "ADD" },
        { Where = "Body", Texture = "HaranirFlake", Count = 2, Size = { 3, 5 }, Fall = { 4, 8 }, Drift = 3,
          Wobble = { 4, 0.3 }, Spin = 30, Alpha = { 0.08, 0.16 }, Colors = { "Thorn" } },
      },
    },
    -- Opening (roots and vines weave the window together with bioluminescent spores) and closing (it decomposes into
    -- the soil and is pulled underground by roots): this addon's Tangle, themes/next/Tangle.lua.
    Tangle = {
      Open = {
        Reveal = { 0.77, 0.92 }, Away = { 0.92, 1.1 }, Margin = 120,
        Roots = { Texture = "HaranirRoot", Tip = "HaranirTip", Color = "White", Width = 26, Time = { 0, 0.4 },
          Sway = 0.3, TipBase = { 0, 0.5 }, Crumb = "HaranirCrumb", CrumbColor = "Bark", Crumbs = 6 },
        Vines = { Texture = "HaranirVine", Tip = "HaranirTip", Halo = "HaranirHalo", Color = "White", Glow = "Spore",
          Width = 12, Count = 6, Time = { 0.18, 0.62 } },
        Weave = { Texture = "HaranirBody", Color = "White", Tile = 256, Time = { 0.2, 0.77 }, Knit = 0.28 },
        Blooms = { Texture = "HaranirBloom", Color = "Violet", Size = 56, Frames = 4, FrameRate = 12, Count = 4,
          Stem = { 0.5, 0.9 } },
        Caps = { Texture = "HaranirCap", Color = "White", Size = 20, Count = 6, Base = { 0.5, 0.95 } },
        Spores = { Texture = "HaranirSpore", Colors = { "Spore", "Lumen", "Violet" }, Count = 16, Size = { 5, 11 },
          Life = { 0.6, 1.1 }, Rise = 70 },
        Glow = { Texture = "HaranirGlow", Color = "Spore", Alpha = 0.14, Pulse = 1.2 },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.12, 0.3 }, Margin = 160,
        Sheet = { Texture = "HaranirBody", Color = "White", Tile = 256, Cell = 80, In = { 0, 0.12 } },
        Rot = { Texture = "HaranirRot", Color = "Bark", Alpha = 0.45, Time = { 0, 0.55 } },
        Threads = { Texture = "HaranirThread", Color = "Spore", Count = 6, Width = 14, Time = { 0, 0.5 } },
        Roots = { Texture = "HaranirRoot", Tip = "HaranirTip", Color = "White", Width = 18, Count = 4,
          Time = { 0.04, 0.42 } },
        Sink = { Time = { 0.42, 1.2 }, Shrink = 1 },
        Soil = { Texture = "HaranirSoil", Color = "White", Height = 100, Time = { 0.05, 1.64 } },
        Litter = { Textures = { "HaranirCrumb", "HaranirLeaf" }, Colors = { "Bark", "Leaf", "Moss" }, Count = 16,
          Size = { 6, 14 }, Life = { 0.24, 0.35 } },
        Spores = { Texture = "HaranirSpore", Colors = { "Spore", "Lumen", "Violet" }, Count = 10, Size = { 4, 9 },
          Life = { 0.35, 1.0 }, Fall = 40 },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "Spore", Alpha = 0.12, X = 24, Y = 14, BlendMode = "ADD" },
    -- A fine glowing line out of the window, and a spore gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Gold", BlendMode = "BLEND",
      Glow = { { 0, 0.8 }, { 2, 0.22 }, { -2, 0.22 } } },
    Spark = { Texture = "HaranirSpore", Size = 22, Growth = 8, Color = "Spore", BlendMode = "ADD" },
    Cloud = false,
    Buttons = { Color = "Text", HoverColor = "Gold", ArtColor = "Art", ArtHoverColor = "White" },
  },

  Search = {
    Edge = { Color = "Gold", Size = 1, Idle = 0.25, Hover = 0.5, Focus = 0.85 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "Gold" },
  },

  Sections = {
    Line = { Color = "Gold", From = 0.4, To = 0, Size = 1 },
    Highlight = { Color = "Violet", From = 0.08, To = 0 },
  },

  Tabs = {
    Fill = { Texture = "HaranirTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "HaranirTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Spore", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Gold", Inner = 0.1, Outer = 0.4, Size = 1 },
  },

  -- Fungal light sparkling over the loam: spore, lumen, violet and a rare warm amber.
  Sparkles = {
    Texture = "HaranirEmber",
    BlendMode = "ADD",
    Colors = { "Spore", "Lumen", "Violet", "Amber" },
    TwinkleSpeed = 3,
    TwinkleDepth = 0.5,
    Shrink = 0.3,
  },

  Chain = { Color = "Gold", BeadColor = "Bone", KnotColor = "Violet" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.45 } },

  Dock = {
    Card = loam(),
    Glow = { Color = "Spore" },
  },

  Currency = {
    Bar = { Track = { Color = "Text", Alpha = 0.15 }, Fill = { Color = "Gold", Alpha = 0.8 },
      Capped = { Color = "Danger" } },
    Hover = { Color = "Text", Alpha = 0.06 },
    Drop = { Color = "Spore", Alpha = 0.4 },
    Slot = { Color = "Text" },
    Tracker = {
      Fill = loam(),
      Edge = { Color = "GoldDeep", Alpha = 0.7 },
    },
  },

  Settings = {
    Fill = loam(),
    Wash = false,
    Edge = { Color = "GoldDeep", Alpha = 0.7 },
    Sidebar = { Fill = { Color = "Text", Alpha = 0.05 }, Line = { Color = "GoldDeep", Alpha = 0.6 } },
    Brand = { IconColor = "Gold", Line = { Color = "Gold", Alpha = 0.5 } },
    Search = { IconColor = "Text" },
    Back = { IconColor = "Text" },
    Nav = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "HaranDeep", Alpha = 0.6 },
      HoverFill = { Color = "Text", Alpha = 0.06 },
    },
    Header = { Close = { Color = "Text", HoverColor = "Gold" } },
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
      SelectedFill = { Color = "HaranDeep", Alpha = 0.6 },
      HoverFill = { Color = "Text", Alpha = 0.06 },
    },
    BagCategories = {
      Fill = { Color = "Text", Alpha = 0.04 },
      HoverFill = { Color = "Text", Alpha = 0.06 },
    },
  },

  Controls = {
    ScrollBar = {
      Track = { Color = "Text", Alpha = 0.08 }, Thumb = { Color = "GoldDeep", Alpha = 0.8 },
      ThumbHover = { Color = "Gold", Alpha = 0.9 }, ThumbDrag = { Color = "Spore", Alpha = 0.9 },
    },
    Toggle = {
      On = { Color = "Moss", Alpha = 0.85 }, Edge = { Color = "GoldDeep", Alpha = 0.7 },
      Knob = { Color = "Text" }, KnobOn = { Color = "Bone" }, Hover = { Color = "Text", Alpha = 0.07 },
    },
    Button = {
      Plain = {
        Fill = plate("HaranirButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plate("HaranirButtonPlain", "White"),
        PressedFill = plate("HaranirButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("HaranirButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plate("HaranirButton", "White"),
        PressedFill = plate("HaranirButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("HaranirButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plate("HaranirButtonDanger", "White"),
        PressedFill = plate("HaranirButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "Thorn" } },
    Slider = { Fill = { Color = "Moss" }, Thumb = { Color = "Gold" }, ThumbHover = { Color = "White" } },
    Dropdown = { Edge = { Color = "Thorn" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = loam(),
      Edge = { Color = "GoldDeep", Alpha = 0.7 },
      HoverFill = { Color = "HaranDeep", Alpha = 0.6 },
      Check = { Color = "Gold" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Gold" }, Line = { Color = "GoldDeep", Alpha = 0.6 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "Spore", Alpha = 0.12 },
    },
    Dialog = {
      Card = loam(),
      Edge = { Color = "GoldDeep", Alpha = 0.7 },
    },
  },

  Vendor = {
    Highlight = { 0.52, 1, 0.86, 0.10 },
    CardFill = { 0.90, 0.88, 0.80, 0.04 },
    CardHover = { 0.90, 0.88, 0.80, 0.08 },
  },

  -- Item buttons set into the loam: the icon cropped, a dark edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.03, 0.025, 0.04, 0.92 }, BorderColor = { 0.52, 0.40, 0.46, 0.85 }, EdgeSize = 1 },
    Highlight = { Color = { 0.52, 1, 0.86, 0.16 } },
    Pushed = { Color = { 0.52, 1, 0.86, 0.28 } },
  },
})
