local _, ns = ...

-- Races - Draenei, for BetterBags Next: the Exodar, Shattrath and the naaru's crystal. Asked: "we need to make another
-- really, really fancy theme for draenei. do some research on draenei architecture (the exodar, shattrath, naaru crystal
-- tech), and make it really glam like the others, with cool open and close animations (maybe open is crystals growing
-- and refracting into the window shape with a holy chime, and close is it shattering into prismatic shards that get
-- pulled up into a naaru-like light?) be super creative here. go nuts."
--   At rest: deep indigo-violet hull plating in sweeping faint curves, dark so text reads; down the inner side a slim
--     silver spire rail with clusters of blue-violet crystals growing from it; along the top a sweeping silver band
--     scalloped every 64 with a glowing crystal at each low point; a silver band with a violet inlay along the bottom;
--     by the title the naaru's heart, a golden-white crystal star in a silver setting, its light breathing. A small bag
--     has the spire down both sides and crystal clusters at its corners. Star motes for sparkles; tabs of violet enamel
--     edged in silver; buttons of crystal violet, indigo and crimson.
--   Opening and closing (this addon's ns.Prism, Prism.lua): crystals grow in from the bag's edges as a wave of
--     prismatic facets lights up the window's shape from the bottom to the top, a holy chime rings out from its heart,
--     and the bag shows as the light settles. Closing, the bag turns to crystal shards as it fades, they crack apart and
--     are pulled up into a naaru's light, the nearest first, shrinking and turning, its rays wheeling.
--   Display text in Marcellus (fonts/draenei, Astigmatic, SIL Open Font License; Latin alphabets only, so other locales
--     draw the client's font); text a pale lavender-white, its accents naaru gold, every line with a dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_draenei.py's; ornaments are drawn for a bag whose inner side is on the left (the
-- backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "Draenei\\"
local FONTS = ns.FONTS .. "draenei\\"
-- The locales whose alphabets Marcellus covers (Latin: basic, Latin-1, nearly all of Latin Extended-A).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in Marcellus: its size, colour and shadow.
local function exalted(size, color, shadow)
  return { File = FONTS .. "Marcellus-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (crystal violet, indigo or crimson, edged in silver), in three pieces whatever its width.
local function plaque(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- The hull, tiled at its own size, for every surface.
local function hull()
  return { Texture = "DraeneiBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

ns.RegisterNextTheme({
  Name = "RacesDraenei",
  DisplayName = "Races - Draenei",
  Description = "The Exodar's silver and crystal and the naaru's light: crystals grow it into being with a holy chime, "
    .. "and it shatters into prismatic shards pulled up into a naaru.",

  Palette = {
    Body = { 0.09, 0.08, 0.16, 1 },
    Stone = { 0.09, 0.08, 0.16, 1 },
    StoneLight = { 0.15, 0.13, 0.24, 1 },
    StoneShade = { 0.05, 0.045, 0.1, 1 },
    -- A violet light over the top of the body, blended.
    Wash = { 0.3, 0.2, 0.55, 0.2 },
    Feather = { 0.05, 0.04, 0.1, 0.9 },
    -- Naaru gold where Default is gold; crystal blue where it is lavender; violet; silver.
    Gold = { 0.98, 0.82, 0.45, 1 },
    GoldLight = { 1, 0.92, 0.7, 1 },
    NaaruGold = { 1, 0.9, 0.6, 1 },
    Lavender = { 0.5, 0.72, 1, 1 },
    CrystalBlue = { 0.45, 0.7, 1, 1 },
    Violet = { 0.72, 0.5, 1, 1 },
    Silver = { 0.82, 0.82, 0.92, 1 },
    SilverDark = { 0.45, 0.44, 0.58, 1 },
    Brass = { 0.45, 0.44, 0.58, 1 },
    Text = { 0.93, 0.92, 1, 1 },
    TextSoft = { 0.82, 0.8, 0.92, 1 },
    Muted = { 0.62, 0.6, 0.76, 1 },
    Alarm = { 1, 0.5, 0.6, 1 },
    SearchHint = { 0.66, 0.66, 0.86, 1 },
    Shadow = { 0.01, 0.0, 0.04, 0.88 },
    Tab = { 0.1, 0.08, 0.18, 0.95 },
    TabSelected = { 0.22, 0.16, 0.36, 0.97 },
    Card = { 0.1, 0.09, 0.17, 0.98 },
    Scrim = { 0.03, 0.02, 0.07, 0.5 },
    SearchFill = { 0.06, 0.05, 0.11, 0.95 },
    SearchFillFocus = { 0.1, 0.08, 0.17, 0.97 },
    ButtonIcon = { 0.93, 0.92, 1, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 1, 0.92, 0.7, 1 },
    Warbank = { 0.2, 0.55, 0.7, 1 },
    WarbankWash = { 0.1, 0.35, 0.5, 0.2 },
    Guild = { 0.2, 0.55, 0.32, 1 },
    GuildWash = { 0.1, 0.35, 0.2, 0.2 },
    ControlFill = { 0.055, 0.05, 0.1, 1 },
    ControlHover = { 0.09, 0.08, 0.15, 1 },
    ControlPressed = { 0.04, 0.035, 0.07, 1 },
    Track = { 0.24, 0.22, 0.34, 1 },
    Danger = { 0.8, 0.25, 0.4, 1 },
    Crimson = { 0.8, 0.25, 0.4, 1 },
    Emerald = { 0.2, 0.55, 0.35, 1 },
    Sidebar = { 0.93, 0.92, 1, 0.04 },
    Gain = { 0.55, 0.9, 0.6, 1 },
    Capped = { 1, 0.5, 0.6, 1 },
    Unaffordable = { 1, 0.5, 0.6, 1 },
  },

  Textures = {
    DraeneiBody = ART .. "body.png",
    DraeneiSpire = ART .. "spire.png",
    DraeneiArch = ART .. "arch.png",
    DraeneiTrim = ART .. "trim.png",
    DraeneiCrest = ART .. "crest.png",
    DraeneiGlow = ART .. "glow.png",
    DraeneiCluster = ART .. "cluster.png",
    DraeneiTab = ART .. "tab.png",
    DraeneiTabSelected = ART .. "tab_selected.png",
    DraeneiButton = ART .. "button.png",
    DraeneiButtonPlain = ART .. "button_plain.png",
    DraeneiButtonDanger = ART .. "button_danger.png",
    DraeneiMote = ART .. "mote.png",
    -- The prism's art (opening and closing).
    DraeneiFacet = ART .. "facet.png",
    DraeneiCrystal = ART .. "crystal.png",
    DraeneiRing = ART .. "ring.png",
    DraeneiRay = ART .. "ray.png",
    DraeneiNaaru = ART .. "naaru.png",
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = exalted(24, "Text"),
    Section = exalted(15, "Text"),
    SectionRecent = exalted(15, "Gold"),
    SectionFree = exalted(14, "Muted"),
    Count = { Color = "Muted" },
    Tab = exalted(12, "Text"),
    TabSelected = exalted(12, "GoldLight"),
    Footer = { Color = "TextSoft" },
    Empty = exalted(20, "Muted"),
    DragHint = { Color = "Text", Shadow = DARK_SHADOW },
    ConfirmTitle = exalted(20, "Gold"),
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
    ButtonPrimary = { Color = "GoldLight", Shadow = DARK_SHADOW },
    ButtonDanger = { Color = "Text", Shadow = DARK_SHADOW },
    Link = { Color = "Lavender" },
    LinkHover = { Color = "GoldLight" },
    MenuItem = { Color = "Text" },
    MenuItemSelected = { Color = "Gold" },
    DialogTitle = exalted(20, "Gold"),
    DialogText = { Color = "TextSoft" },
    TopTab = exalted(13, "Muted", false),
    TopTabHover = exalted(13, "TextSoft", false),
    TopTabSelected = exalted(13, "Gold", false),
    SettingsBrand = exalted(24, "Text"),
    SettingsNavGroup = exalted(11, "Gold", false),
    SettingsNav = { Color = "TextSoft" },
    SettingsNavHover = { Color = "Text" },
    SettingsNavSelected = { Color = "Text" },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = exalted(28, "Text"),
    SettingsDescription = { Color = "TextSoft" },
    SettingsSection = exalted(12, "Gold", false),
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
    -- The title starts past the naaru's heart (a full bag) and the crystal cluster (a small one).
    TitleInset = 16,
  },

  Motion = {
    -- The prism overlays the panel, so the plain slide under it is quick; sections drift into place softly.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.4, Stagger = 0.04 },
    Ease = { Cascade = "outCubic" },
    Rise = 8,
  },

  Panel = {
    Fill = hull(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "BLEND" },
    Edge = false,
    DropGlow = { Color = "NaaruGold", Alpha = 0.16, BlendMode = "ADD" },
    Ornaments = {
      -- A full bag: the spire down its inner side over its edge (a crystal cluster every 96), the scalloped band
      -- inside its top, the inlaid band along its bottom; by the title the naaru's heart, its light breathing.
      { Texture = "DraeneiSpire", Point = "INNER", Width = 24, Tile = 192, X = -12, SubLevel = 2, Sizes = "Full" },
      { Texture = "DraeneiArch", Point = "TOP", Height = 24, Tile = 96, SubLevel = 1, Sizes = "Full" },
      { Texture = "DraeneiTrim", Point = "BOTTOM", Height = 10, Tile = 80, SubLevel = 1, Sizes = "Full" },
      { Texture = "DraeneiGlow", Point = "TOPINNER", Width = 160, Height = 160, X = -80, Y = -46,
        Color = "NaaruGold", BlendMode = "ADD", SubLevel = 3, Sizes = "Full",
        Motion = { Pulse = { 0.18, 0.5 }, Period = 4 } },
      { Texture = "DraeneiCrest", Point = "TOPINNER", Width = 56, Height = 56, X = -28, Y = 4, SubLevel = 5,
        Sizes = "Full" },
      -- A small bag: the spire down both sides, the bands along its top and bottom, a crystal cluster at each corner
      -- (the art grows up and right from its bottom left; turned with its coordinates for the other corners, a top
      -- corner's hanging down).
      { Texture = "DraeneiSpire", Point = "INNER", Width = 24, Tile = 192, X = -12, Start = 20, End = 20, SubLevel = 2,
        Sizes = "Small" },
      { Texture = "DraeneiSpire", Point = "OUTER", Width = 24, Tile = 192, X = -12, Start = 20, End = 20, SubLevel = 2,
        Sizes = "Small" },
      { Texture = "DraeneiArch", Point = "TOP", Height = 24, Tile = 96, Y = -6, Start = 20, End = 20, SubLevel = 1,
        Sizes = "Small" },
      { Texture = "DraeneiTrim", Point = "BOTTOM", Height = 10, Tile = 80, Y = 4, Start = 20, End = 20, SubLevel = 1,
        Sizes = "Small" },
      { Texture = "DraeneiCluster", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -14, Y = 14, SubLevel = 4,
        Sizes = "Small", TexCoords = { 0, 1, 0, 1 } },
      { Texture = "DraeneiCluster", Point = "BOTTOMOUTER", Width = 44, Height = 44, X = -14, Y = 14, SubLevel = 4,
        Sizes = "Small", TexCoords = { 1, 0, 0, 1 } },
      { Texture = "DraeneiCluster", Point = "TOPINNER", Width = 44, Height = 44, X = -14, Y = -14, SubLevel = 4,
        Sizes = "Small", TexCoords = { 0, 1, 1, 0 } },
      { Texture = "DraeneiCluster", Point = "TOPOUTER", Width = 44, Height = 44, X = -14, Y = -14, SubLevel = 4,
        Sizes = "Small", TexCoords = { 1, 0, 1, 0 } },
    },
    -- Grown out of crystal with a holy chime as it opens, shattered into prismatic shards pulled up into a naaru's
    -- light as it closes (this addon's Prism, themes/next/Prism.lua). Opening: fourteen crystals grow in from the bag's
    -- edges by 0.3, springing to their length, as a wave lights its facets (cells about 70 across, each blue, violet or
    -- naaru gold) from the bottom to the top by 0.42, each flashing and settling; at 0.48 the chime (a ring thrown out,
    -- a gleam of light at the heart); the bag shows from 0.5 to 0.85 (a bank waits a second for its panel to have shown)
    -- as the facets and crystals fade by 0.92. Closing: the bag turns to shards as it fades and hides at 0.25; they crack
    -- apart and from 0.42 are pulled up into the naaru (130 below the bag's top), the nearest first, the last by 1.35,
    -- shrinking and turning; the naaru's light is gone by 1.7.
    Prism = {
      Open = {
        Reveal = { 0.5, 0.85 },
        Facets = { Texture = "DraeneiFacet", Colors = { "CrystalBlue", "Violet", "NaaruGold" }, Alpha = 0.75,
          BlendMode = "ADD", Cells = 70, Jitter = 0.32, Tile = 256, Wave = { 0, 0.42 }, Flash = 0.28, Hold = 0.35,
          Away = { 0.55, 0.9 } },
        Crystals = { Texture = "DraeneiCrystal", Colors = { "White" }, Count = 14, Length = { 70, 150 },
          Width = { 22, 36 }, Born = { 0, 0.3 }, Grow = 0.26, Lean = 28, Away = { 0.6, 0.92 } },
        Chime = { Texture = "DraeneiRing", Color = "NaaruGold", At = 0.48, From = 40, To = 420, Time = 0.45 },
        Gleam = { Texture = "DraeneiGlow", Color = "NaaruGold", At = 0.48, Size = 260, Time = 0.5 },
      },
      Close = {
        Hide = 0.25,
        Vanish = { 0.04, 0.22 },
        Shards = { Texture = "DraeneiFacet", Colors = { "CrystalBlue", "Violet", "NaaruGold" }, Alpha = 0.78,
          BlendMode = "BLEND", Cells = 70, Jitter = 0.32, Tile = 256, In = { 0, 0.2 }, Crack = { 0.25, 0.42 }, Drift = 18,
          Pull = { 0.42, 1.35 }, Stagger = 0.45, Spin = 240 },
        Naaru = { Texture = "DraeneiNaaru", Color = "White", Size = 160, Down = 130, Light = { 0.18, 0.45, 1.3, 1.7 },
          Pulse = 1.4,
          Rays = { Texture = "DraeneiRay", Color = "NaaruGold", Alpha = 0.55, Count = 8, Length = 220, Width = 40,
            Spin = 25 } },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "Violet", Alpha = 0.25, X = 24, Y = 14, BlendMode = "ADD" },
    -- A fine silver line out of the window, and a mote of naaru light gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Silver", BlendMode = "BLEND",
      Glow = { { 0, 0.9 }, { 2, 0.25 }, { -2, 0.25 } } },
    Spark = { Texture = "DraeneiMote", Size = 24, Growth = 14, Color = "NaaruGold", BlendMode = "ADD" },
    Cloud = false,
    Buttons = { Color = "Text", HoverColor = "GoldLight", ArtColor = "Art", ArtHoverColor = "White" },
  },

  Search = {
    Edge = { Color = "Silver", Size = 1, Idle = 0.35, Hover = 0.6, Focus = 0.9 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "GoldLight" },
  },

  Sections = {
    Line = { Color = "Lavender", From = 0.45, To = 0, Size = 1 },
    Highlight = { Color = "Violet", From = 0.08, To = 0 },
  },

  Tabs = {
    Fill = { Texture = "DraeneiTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "DraeneiTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "NaaruGold", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Lavender", Inner = 0.1, Outer = 0.45, Size = 1 },
  },

  -- Motes of crystal and naaru light.
  Sparkles = {
    Texture = "DraeneiMote",
    BlendMode = "ADD",
    Colors = { "CrystalBlue", "Violet", "NaaruGold" },
    TwinkleSpeed = 5,
    TwinkleDepth = 0.45,
    Shrink = 0.25,
  },

  Chain = { Color = "Silver", BeadColor = "NaaruGold", KnotColor = "Violet" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.35 } },

  Dock = {
    Card = hull(),
    Glow = { Color = "Violet" },
  },

  Currency = {
    Bar = { Track = { Color = "Text", Alpha = 0.15 }, Fill = { Color = "Lavender", Alpha = 0.85 },
      Capped = { Color = "Crimson" } },
    Hover = { Color = "Text", Alpha = 0.06 },
    Drop = { Color = "Gold", Alpha = 0.4 },
    Slot = { Color = "Text" },
    Tracker = {
      Fill = hull(),
      Edge = { Color = "Silver", Alpha = 0.45 },
    },
  },

  Settings = {
    Fill = hull(),
    Wash = false,
    Edge = { Color = "Silver", Alpha = 0.45 },
    Sidebar = { Fill = { Color = "Text", Alpha = 0.05 }, Line = { Color = "Lavender", Alpha = 0.35 } },
    Brand = { IconColor = "Gold", Line = { Color = "Lavender", Alpha = 0.5 } },
    Search = { IconColor = "Text" },
    Back = { IconColor = "Text" },
    Nav = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "Violet", Alpha = 0.14 },
      HoverFill = { Color = "Text", Alpha = 0.05 },
    },
    Header = { Close = { Color = "Text", HoverColor = "GoldLight" } },
    Content = {
      Card = { Color = "Text", Alpha = 0.04 },
      Divider = { Color = "Text", Alpha = 0.14 },
      Hover = { Color = "Text", Alpha = 0.05 },
    },
    Footer = { Line = { Color = "Lavender", Alpha = 0.35 } },
    Cards = {
      Fill = { Color = "Text", Alpha = 0.04 }, HoverFill = { Color = "Text", Alpha = 0.09 },
      Edge = { Color = "Text", Alpha = 0.28 }, SelectedEdge = { Color = "Gold", Alpha = 0.9 },
    },
    Categories = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "Violet", Alpha = 0.14 },
      HoverFill = { Color = "Text", Alpha = 0.05 },
    },
    BagCategories = {
      Fill = { Color = "Text", Alpha = 0.04 },
      HoverFill = { Color = "Text", Alpha = 0.05 },
    },
  },

  Controls = {
    ScrollBar = {
      Track = { Color = "Text", Alpha = 0.07 }, Thumb = { Color = "Lavender", Alpha = 0.45 },
      ThumbHover = { Color = "Gold", Alpha = 0.75 }, ThumbDrag = { Color = "GoldLight", Alpha = 0.9 },
    },
    Toggle = {
      On = { Color = "Violet", Alpha = 0.9 }, Edge = { Color = "Silver", Alpha = 0.4 },
      Knob = { Color = "Text" }, KnobOn = { Color = "GoldLight" }, Hover = { Color = "Text", Alpha = 0.06 },
    },
    Button = {
      Plain = {
        Fill = plaque("DraeneiButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plaque("DraeneiButtonPlain", "White"),
        PressedFill = plaque("DraeneiButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plaque("DraeneiButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plaque("DraeneiButton", "White"),
        PressedFill = plaque("DraeneiButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plaque("DraeneiButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plaque("DraeneiButtonDanger", "White"),
        PressedFill = plaque("DraeneiButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "SilverDark" } },
    Slider = { Fill = { Color = "Violet" }, Thumb = { Color = "Gold" }, ThumbHover = { Color = "GoldLight" } },
    Dropdown = { Edge = { Color = "SilverDark" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = hull(),
      Edge = { Color = "Silver", Alpha = 0.45 },
      HoverFill = { Color = "Violet", Alpha = 0.14 },
      Check = { Color = "Gold" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Gold" }, Line = { Color = "Lavender", Alpha = 0.3 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "Violet", Alpha = 0.14 },
    },
    Dialog = {
      Card = hull(),
      Edge = { Color = "Silver", Alpha = 0.45 },
    },
  },

  Vendor = {
    Highlight = { 0.72, 0.5, 1, 0.1 },
    CardFill = { 0.93, 0.92, 1, 0.04 },
    CardHover = { 0.93, 0.92, 1, 0.07 },
  },

  -- Item buttons in dark niches in the hull: the icon cropped, a silver edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.03, 0.025, 0.07, 0.92 }, BorderColor = { 0.45, 0.44, 0.58, 0.85 }, EdgeSize = 1 },
    Highlight = { Color = { 1, 0.9, 0.6, 0.2 } },
    Pushed = { Color = { 1, 0.9, 0.6, 0.3 } },
  },
})
