local _, ns = ...

-- Races - Gnome, for BetterBags Next: Gnomeregan and Tinker Town. Asked: "we need to make another really, really fancy
-- theme for gnomes. do some research on gnome architecture (gnomeregan, tinker town, cogs and pipes everywhere), and make
-- it really glam like the others, with cool open and close animations (maybe open is the window assembling itself from
-- springing gears and pistons, and close is a comically overengineered contraption folding it up until it short-circuits
-- and sparks out with a puff of smoke?) be super creative here. go nuts."
--   At rest: dark blued gunmetal plates, riveted, faint so items and text read on them; a copper pipe down the inner side
--     with brass flanges, a teal valve wheel and a little pressure gauge; along the top a riveted rail with brass cogs
--     peeking down from it; a hazard-striped strip along the bottom; by the title the gnomish emblem (a cog ring, a
--     wrench and screwdriver crossed over it, a pink gem), a brass cog turning behind it and a steel one meshing beside
--     it. A small bag is piped down both sides, a cog turning at each corner. Electric sparks for sparkles; tabs of
--     gunmetal edged in brass, the chosen one teal-lit with a pink gem light; buttons in teal, gunmetal and magenta.
--   Opening and closing (this addon's ns.Gizmo, Gizmo.lua): five steel plates shoot in from alternate sides on pistons,
--     springing past their place and back, as gears pop in round the bag spinning; the bag shows under the plates as
--     they fade, the pistons pull back and the gears go. Closing, the plates come up over the bag as it hides, then fold
--     up toward its middle into a bar, wobbling, gears popping in along it whirring, until it short-circuits: it rattles,
--     electric arcs crackle over it, sparks spray, the gears fly off, and a puff of smoke rises as it fades.
--   Display text in Righteous (fonts/gnome, Astigmatic, SIL Open Font License; Latin alphabets only, so other locales
--     draw the client's font); text a cool white, its accents brass, every line with a dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_gnome.py's; ornaments are drawn for a bag whose inner side is on the left (the
-- backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "Gnome\\"
local FONTS = ns.FONTS .. "gnome\\"
-- The locales whose alphabets Righteous covers (Latin: basic, Latin-1, nearly all of Latin Extended-A).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in Righteous: its size, colour and shadow.
local function tinkered(size, color, shadow)
  return { File = FONTS .. "Righteous-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (teal, gunmetal or magenta, edged in brass), in three pieces whatever its width.
local function plaque(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- The gunmetal, tiled at its own size, for every surface.
local function gunmetal()
  return { Texture = "GnomeBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

ns.RegisterNextTheme({
  Name = "RacesGnome",
  DisplayName = "Races - Gnome",
  Description = "Gnomeregan's gunmetal, copper pipes and cogs: it assembles itself from springing gears and pistons, "
    .. "and an overengineered contraption folds it up until it short-circuits in a puff of smoke.",

  Palette = {
    -- The gunmetal (body.png's average), and lighter and darker.
    Body = { 0.11, 0.13, 0.17, 1 },
    Stone = { 0.11, 0.13, 0.17, 1 },
    StoneLight = { 0.17, 0.2, 0.25, 1 },
    StoneShade = { 0.07, 0.08, 0.11, 1 },
    -- Teal light over the top of the body, blended.
    Wash = { 0.1, 0.35, 0.4, 0.22 },
    Feather = { 0.04, 0.06, 0.09, 0.9 },
    -- Brass where Default is gold; teal where it is lavender; the gnomes' pink.
    Gold = { 0.86, 0.66, 0.32, 1 },
    GoldLight = { 1, 0.85, 0.55, 1 },
    Brass = { 0.55, 0.4, 0.17, 1 },
    Copper = { 0.8, 0.45, 0.25, 1 },
    Lavender = { 0.3, 0.85, 0.85, 1 },
    Teal = { 0.3, 0.85, 0.85, 1 },
    Pink = { 1, 0.45, 0.75, 1 },
    Zap = { 0.45, 0.95, 1, 1 },
    Smoke = { 0.55, 0.55, 0.58, 1 },
    Text = { 0.9, 0.95, 0.97, 1 },
    TextSoft = { 0.78, 0.84, 0.88, 1 },
    Muted = { 0.58, 0.65, 0.7, 1 },
    Alarm = { 1, 0.45, 0.55, 1 },
    SearchHint = { 0.55, 0.75, 0.8, 1 },
    Shadow = { 0.01, 0.02, 0.03, 0.88 },
    Tab = { 0.12, 0.14, 0.18, 0.95 },
    TabSelected = { 0.1, 0.3, 0.33, 0.97 },
    Card = { 0.1, 0.12, 0.155, 0.98 },
    Scrim = { 0.02, 0.04, 0.06, 0.5 },
    SearchFill = { 0.06, 0.08, 0.1, 0.95 },
    SearchFillFocus = { 0.08, 0.12, 0.15, 0.97 },
    ButtonIcon = { 0.9, 0.95, 0.97, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 0.45, 0.95, 1, 1 },
    Warbank = { 0.2, 0.55, 0.7, 1 },
    WarbankWash = { 0.1, 0.35, 0.5, 0.2 },
    Guild = { 0.2, 0.55, 0.32, 1 },
    GuildWash = { 0.1, 0.35, 0.2, 0.2 },
    ControlFill = { 0.06, 0.075, 0.1, 1 },
    ControlHover = { 0.09, 0.11, 0.14, 1 },
    ControlPressed = { 0.04, 0.05, 0.07, 1 },
    Track = { 0.22, 0.26, 0.3, 1 },
    Danger = { 0.85, 0.2, 0.45, 1 },
    Crimson = { 0.85, 0.2, 0.45, 1 },
    Emerald = { 0.2, 0.6, 0.4, 1 },
    Sidebar = { 0.9, 0.95, 0.97, 0.04 },
    Gain = { 0.5, 0.9, 0.6, 1 },
    Capped = { 1, 0.45, 0.55, 1 },
    Unaffordable = { 1, 0.45, 0.55, 1 },
  },

  Textures = {
    GnomeBody = ART .. "body.png",
    GnomePipe = ART .. "pipe.png",
    GnomeRail = ART .. "rail.png",
    GnomeTrim = ART .. "trim.png",
    GnomeGear = ART .. "gear.png",
    GnomeGearSteel = ART .. "gear_steel.png",
    GnomeCrest = ART .. "crest.png",
    GnomeGlow = ART .. "glow.png",
    GnomeTab = ART .. "tab.png",
    GnomeTabSelected = ART .. "tab_selected.png",
    GnomeButton = ART .. "button.png",
    GnomeButtonPlain = ART .. "button_plain.png",
    GnomeButtonDanger = ART .. "button_danger.png",
    GnomeMote = ART .. "mote.png",
    -- The gizmo's art (opening and closing).
    GnomePlate = ART .. "plate.png",
    GnomeRod = ART .. "rod.png",
    GnomeArc = ART .. "arc.png",
    GnomeSpark = ART .. "spark.png",
    GnomeSmoke = ART .. "smoke.png",
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = tinkered(24, "Text"),
    Section = tinkered(15, "Text"),
    SectionRecent = tinkered(15, "Gold"),
    SectionFree = tinkered(14, "Muted"),
    Count = { Color = "Muted" },
    Tab = tinkered(12, "Text"),
    TabSelected = tinkered(12, "GoldLight"),
    Footer = { Color = "TextSoft" },
    Empty = tinkered(20, "Muted"),
    DragHint = { Color = "Text", Shadow = DARK_SHADOW },
    ConfirmTitle = tinkered(20, "Gold"),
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
    Link = { Color = "Teal" },
    LinkHover = { Color = "Zap" },
    MenuItem = { Color = "Text" },
    MenuItemSelected = { Color = "Gold" },
    DialogTitle = tinkered(20, "Gold"),
    DialogText = { Color = "TextSoft" },
    TopTab = tinkered(13, "Muted", false),
    TopTabHover = tinkered(13, "TextSoft", false),
    TopTabSelected = tinkered(13, "Gold", false),
    SettingsBrand = tinkered(24, "Text"),
    SettingsNavGroup = tinkered(11, "Gold", false),
    SettingsNav = { Color = "TextSoft" },
    SettingsNavHover = { Color = "Text" },
    SettingsNavSelected = { Color = "Text" },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = tinkered(28, "Text"),
    SettingsDescription = { Color = "TextSoft" },
    SettingsSection = tinkered(12, "Gold", false),
    SettingsSectionNote = { Color = "Muted" },
    SettingsLabel = { Color = "Text" },
    SettingsText = { Color = "TextSoft" },
    SettingsLink = { Color = "Teal" },
    CurrencyCapped = { Color = "Capped" },
    CurrencyNone = { Color = "Muted" },
    CurrencyName = { Color = "Text" },
    CurrencyGain = { Color = "Gain" },
    CurrencyLoss = { Color = "Muted" },
    CurrencyMore = { Color = "TextSoft" },
  },

  Layout = {
    -- The title starts past the emblem and its cogs (a full bag) and the corner cog (a small one).
    TitleInset = 18,
  },

  Motion = {
    -- The gizmo overlays the panel, so the plain slide under it is quick; sections snap into place with a springy
    -- overshoot, as a gnome would want.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.34, Stagger = 0.035 },
    Ease = { Cascade = "outBack" },
    Rise = 10,
  },

  Panel = {
    Fill = gunmetal(),
    Feather = { Color = "Feather" },
    Wash = { Height = 150, BlendMode = "BLEND" },
    Edge = false,
    DropGlow = { Color = "Teal", Alpha = 0.16, BlendMode = "ADD" },
    Ornaments = {
      -- A full bag: the pipe down its inner side over its edge (a flange every 96, a valve and a gauge each tile), the
      -- rail with its cogs inside its top, the hazard strip along its bottom; by the title the emblem, a brass cog
      -- turning slowly behind it and a steel cog the other way below it, a teal glow breathing round them.
      { Texture = "GnomePipe", Point = "INNER", Width = 24, Tile = 192, X = -12, SubLevel = 2, Sizes = "Full" },
      { Texture = "GnomeRail", Point = "TOP", Height = 24, Tile = 96, SubLevel = 1, Sizes = "Full" },
      { Texture = "GnomeTrim", Point = "BOTTOM", Height = 10, Tile = 80, SubLevel = 1, Sizes = "Full" },
      { Texture = "GnomeGlow", Point = "TOPINNER", Width = 150, Height = 150, X = -75, Y = -42,
        Color = "Teal", BlendMode = "ADD", SubLevel = 3, Sizes = "Full",
        Motion = { Pulse = { 0.15, 0.4 }, Period = 3 } },
      { Texture = "GnomeGear", Point = "TOPINNER", Width = 76, Height = 76, X = -38, Y = -8, SubLevel = 4,
        Sizes = "Full", Motion = { Spin = 1, Period = 14 } },
      { Texture = "GnomeGearSteel", Point = "TOPINNER", Width = 40, Height = 40, X = -20, Y = 58, SubLevel = 4,
        Sizes = "Full", Motion = { Spin = -1, Period = 8 } },
      { Texture = "GnomeCrest", Point = "TOPINNER", Width = 52, Height = 52, X = -26, Y = 4, SubLevel = 5,
        Sizes = "Full" },
      -- A small bag: piped down both sides, the rail and strip along its top and bottom, a cog turning at each corner
      -- (alternately brass and steel, each the other way round from its neighbours).
      { Texture = "GnomePipe", Point = "INNER", Width = 24, Tile = 192, X = -12, Start = 18, End = 18, SubLevel = 2,
        Sizes = "Small" },
      { Texture = "GnomePipe", Point = "OUTER", Width = 24, Tile = 192, X = -12, Start = 18, End = 18, SubLevel = 2,
        Sizes = "Small" },
      { Texture = "GnomeRail", Point = "TOP", Height = 24, Tile = 96, Y = -6, Start = 16, End = 16, SubLevel = 1,
        Sizes = "Small" },
      { Texture = "GnomeTrim", Point = "BOTTOM", Height = 10, Tile = 80, Y = 4, Start = 16, End = 16, SubLevel = 1,
        Sizes = "Small" },
      { Texture = "GnomeGear", Point = "TOPINNER", Width = 40, Height = 40, X = -20, Y = -20, SubLevel = 4,
        Sizes = "Small", Motion = { Spin = 1, Period = 10 } },
      { Texture = "GnomeGearSteel", Point = "TOPOUTER", Width = 40, Height = 40, X = -20, Y = -20, SubLevel = 4,
        Sizes = "Small", Motion = { Spin = -1, Period = 8 } },
      { Texture = "GnomeGearSteel", Point = "BOTTOMINNER", Width = 40, Height = 40, X = -20, Y = 20, SubLevel = 4,
        Sizes = "Small", Motion = { Spin = -1, Period = 8 } },
      { Texture = "GnomeGear", Point = "BOTTOMOUTER", Width = 40, Height = 40, X = -20, Y = 20, SubLevel = 4,
        Sizes = "Small", Motion = { Spin = 1, Period = 10 } },
    },
    -- Assembled from springing gears and pistons as it opens, folded up by a contraption that short-circuits as it
    -- closes (this addon's Gizmo, themes/next/Gizmo.lua). Opening: five plates (the plate art's five slats) shoot in
    -- from alternate sides from 0, 0.06 apart, on pistons reaching 46 past the side, springing past their place and
    -- back; ten gears pop in round the bag's edges by 0.35, spinning; the bag shows under the plates from 0.5 to 0.85 (a
    -- bank waits a second for its panel to have shown) as they fade, the pistons pull back and the gears go by 0.95.
    -- Closing: the plates come up over the bag as it fades and hides at 0.2; they fold toward its middle into a bar 36
    -- tall and 0.62 as wide, wobbling, the outer ones first, by 0.62, as six gears pop in along it whirring; at 0.66 it
    -- short-circuits: it rattles, arcs crackle over it (small and local: about three flickers in a third of a second),
    -- sparks spray, the gears fly off, smoke puffs up, and it fades by 1.3; the last smoke is gone by 1.86.
    Gizmo = {
      Open = {
        Reveal = { 0.5, 0.85 },
        Plates = { Texture = "GnomePlate", Count = 5, Start = 0, Slide = 0.24, Stagger = 0.06, Overshoot = 2.2,
          Away = { 0.6, 0.92 } },
        -- The rod art is 256 x 32: 144 long at 18 thick, its cylinder the last 42 of it, at Reach 46 just showing.
        Pistons = { Texture = "GnomeRod", Thickness = 18, Reach = 46, Length = 144 },
        Gears = { Texture = "GnomeGear", Alternate = "GnomeGearSteel", Count = 10, Size = { 36, 72 },
          Born = { 0, 0.35 }, Pop = 0.22, Spin = 220, Away = { 0.62, 0.95 } },
      },
      Close = {
        Hide = 0.2,
        Vanish = { 0.02, 0.18 },
        Fade = { 1.0, 1.3 },
        Plates = { Texture = "GnomePlate", Count = 5, In = { 0, 0.14 }, Fold = { 0.2, 0.62 }, Stagger = 0.06,
          Bar = 36, Squeeze = 0.62, Wobble = 7 },
        Gears = { Texture = "GnomeGear", Alternate = "GnomeGearSteel", Count = 6, Size = { 30, 52 },
          Born = { 0.24, 0.5 }, Pop = 0.15, Spin = 540, Fling = { Speed = { 260, 520 }, Gravity = 1100, Spin = 1080 } },
        Fizzle = { At = 0.66, Shake = 5, Decay = 0.3, Rate = 32,
          Arcs = { Texture = "GnomeArc", Color = "Zap", Count = 5, Length = 120, Width = 30, Flicker = 11, Time = 0.32 },
          Sparks = { Texture = "GnomeSpark", Colors = { "Zap", "Pink", "White" }, Count = 30, Speed = { 180, 420 },
            Life = { 0.35, 0.7 }, Length = 0.05, Width = 6, Gravity = 700, Angle = 90, Spread = 85 },
          Smoke = { Texture = "GnomeSmoke", Color = "Smoke", Alpha = 0.85, Count = 7, Size = { 60, 120 }, Growth = 2.2,
            Rise = { 35, 70 }, Life = { 0.7, 1.1 }, Spread = 70 } },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "Teal", Alpha = 0.25, X = 24, Y = 14, BlendMode = "ADD" },
    -- A fine brass line out of the window, and a spark of electricity gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Gold", BlendMode = "BLEND",
      Glow = { { 0, 0.9 }, { 2, 0.25 }, { -2, 0.25 } } },
    Spark = { Texture = "GnomeMote", Size = 24, Growth = 14, Color = "Zap", BlendMode = "ADD" },
    Cloud = false,
    Buttons = { Color = "Text", HoverColor = "Zap", ArtColor = "Art", ArtHoverColor = "White" },
  },

  Search = {
    Edge = { Color = "Gold", Size = 1, Idle = 0.45, Hover = 0.75, Focus = 1 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "Zap" },
  },

  Sections = {
    Line = { Color = "Gold", From = 0.5, To = 0, Size = 1 },
    Highlight = { Color = "Teal", From = 0.08, To = 0 },
  },

  Tabs = {
    Fill = { Texture = "GnomeTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "GnomeTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Teal", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Gold", Inner = 0.1, Outer = 0.5, Size = 1 },
  },

  -- Electric sparks, teal and pink, crackling.
  Sparkles = {
    Texture = "GnomeMote",
    BlendMode = "ADD",
    Colors = { "Zap", "Pink", "Teal" },
    TwinkleSpeed = 8,
    TwinkleDepth = 0.55,
    Shrink = 0.3,
  },

  Chain = { Color = "Gold", BeadColor = "Zap", KnotColor = "Pink" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.35 } },

  Dock = {
    Card = gunmetal(),
    Glow = { Color = "Teal" },
  },

  Currency = {
    Bar = { Track = { Color = "Text", Alpha = 0.15 }, Fill = { Color = "Teal", Alpha = 0.85 },
      Capped = { Color = "Crimson" } },
    Hover = { Color = "Text", Alpha = 0.06 },
    Drop = { Color = "Teal", Alpha = 0.4 },
    Slot = { Color = "Text" },
    Tracker = {
      Fill = gunmetal(),
      Edge = { Color = "Gold", Alpha = 0.5 },
    },
  },

  Settings = {
    Fill = gunmetal(),
    Wash = false,
    Edge = { Color = "Gold", Alpha = 0.5 },
    Sidebar = { Fill = { Color = "Text", Alpha = 0.05 }, Line = { Color = "Gold", Alpha = 0.35 } },
    Brand = { IconColor = "Teal", Line = { Color = "Gold", Alpha = 0.5 } },
    Search = { IconColor = "Text" },
    Back = { IconColor = "Text" },
    Nav = {
      Indicator = { Color = "Teal" },
      SelectedFill = { Color = "Teal", Alpha = 0.12 },
      HoverFill = { Color = "Text", Alpha = 0.05 },
    },
    Header = { Close = { Color = "Text", HoverColor = "Zap" } },
    Content = {
      Card = { Color = "Text", Alpha = 0.04 },
      Divider = { Color = "Text", Alpha = 0.14 },
      Hover = { Color = "Text", Alpha = 0.05 },
    },
    Footer = { Line = { Color = "Gold", Alpha = 0.35 } },
    Cards = {
      Fill = { Color = "Text", Alpha = 0.04 }, HoverFill = { Color = "Text", Alpha = 0.09 },
      Edge = { Color = "Text", Alpha = 0.28 }, SelectedEdge = { Color = "Teal", Alpha = 0.9 },
    },
    Categories = {
      Indicator = { Color = "Teal" },
      SelectedFill = { Color = "Teal", Alpha = 0.12 },
      HoverFill = { Color = "Text", Alpha = 0.05 },
    },
    BagCategories = {
      Fill = { Color = "Text", Alpha = 0.04 },
      HoverFill = { Color = "Text", Alpha = 0.05 },
    },
  },

  Controls = {
    ScrollBar = {
      Track = { Color = "Text", Alpha = 0.07 }, Thumb = { Color = "Gold", Alpha = 0.5 },
      ThumbHover = { Color = "Teal", Alpha = 0.75 }, ThumbDrag = { Color = "Zap", Alpha = 0.9 },
    },
    Toggle = {
      On = { Color = "Teal", Alpha = 0.9 }, Edge = { Color = "Gold", Alpha = 0.45 },
      Knob = { Color = "Text" }, KnobOn = { Color = "White" }, Hover = { Color = "Text", Alpha = 0.06 },
    },
    Button = {
      Plain = {
        Fill = plaque("GnomeButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plaque("GnomeButtonPlain", "White"),
        PressedFill = plaque("GnomeButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plaque("GnomeButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plaque("GnomeButton", "White"),
        PressedFill = plaque("GnomeButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plaque("GnomeButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plaque("GnomeButtonDanger", "White"),
        PressedFill = plaque("GnomeButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "Brass" } },
    Slider = { Fill = { Color = "Teal" }, Thumb = { Color = "Gold" }, ThumbHover = { Color = "GoldLight" } },
    Dropdown = { Edge = { Color = "Brass" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = gunmetal(),
      Edge = { Color = "Gold", Alpha = 0.5 },
      HoverFill = { Color = "Teal", Alpha = 0.12 },
      Check = { Color = "Teal" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Teal" }, Line = { Color = "Gold", Alpha = 0.3 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "Teal", Alpha = 0.12 },
    },
    Dialog = {
      Card = gunmetal(),
      Edge = { Color = "Gold", Alpha = 0.5 },
    },
  },

  Vendor = {
    Highlight = { 0.3, 0.85, 0.85, 0.1 },
    CardFill = { 0.9, 0.95, 0.97, 0.04 },
    CardHover = { 0.9, 0.95, 0.97, 0.07 },
  },

  -- Item buttons in dark niches in the gunmetal: the icon cropped, a brass edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.03, 0.04, 0.06, 0.92 }, BorderColor = { 0.55, 0.4, 0.17, 0.9 }, EdgeSize = 1 },
    Highlight = { Color = { 0.45, 0.95, 1, 0.2 } },
    Pushed = { Color = { 0.45, 0.95, 1, 0.3 } },
  },
})
