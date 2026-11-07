local _, ns = ...

-- Races - Dwarf, for BetterBags Next: Ironforge, the city carved into the mountain round the Great Forge. Asked: "we need
-- to make another really, really fancy theme for dwarves. do some research on dwarf architecture (ironforge, the great
-- forge, runic stonework), and make it really glam like the others, with cool open and close animations (maybe open is
-- the window being hammered out of glowing molten metal on an anvil, and close is it getting quenched in a burst of steam
-- and clanking shut like a vault door?) be super creative here. go nuts."
--   At rest: dark warm granite in great blocks, faint so items and text read on it (the lesson of Races - Human's stone),
--     a forge-lit warmth at its top; down the inner side a bronze band of dwarven key-work over dark iron, riveted, its
--     rune slots glowing with forge light that breathes; a granite lintel trimmed in bronze along the top and a bronze
--     trim along the bottom; by the title the anvil and crossed hammers on a hexagonal bronze shield, the forge's glow
--     breathing behind it. A small bag is banded on both sides, a bronze-framed iron cap over each corner. Embers for
--     sparkles; tabs of dark iron edged in bronze, the chosen one ember-lit; buttons of iron, bronze and ruby; items in
--     dark niches.
--   Opening and closing (this addon's ns.Forge, Forge.lua): a plate of molten metal glows white-hot where the bag will be,
--     a dwarven hammer swings in from the inner side and strikes it three times (a flash, a shockwave and sparks at each
--     blow, the plate spreading to the bag's size), and it cools from white-hot through orange to dark iron as the bag
--     shows under it. Closing, the bag flushes with heat and steam bursts up over it as it fades; the two leaves of a vault
--     door slide in and clank shut, bolts slide across, the wheel spins and its runes flare, and the vault fades.
--   Display text in Metamorphous (fonts/dwarf, Sorkin Type, SIL Open Font License; Latin alphabets only, so other locales
--     draw the client's font); text is parchment ivory, its accents bronze-gold, every line of it with a dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_dwarf.py's; the ornaments are drawn for a bag whose inner side is on the left
-- (the backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "Dwarf\\"
local FONTS = ns.FONTS .. "dwarf\\"
-- The locales whose alphabets Metamorphous covers (Latin: basic, Latin-1).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

-- Light text on the dark granite and iron carries a dark shadow.
local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in Metamorphous: its size, colour and shadow.
local function carved(size, color, shadow)
  return { File = FONTS .. "Metamorphous-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (iron, bronze or ruby, edged in bronze), in three pieces whatever its width; tinted a little
-- darker at rest so it brightens under the pointer. Every art spec sets its Alpha: themes merge with Default key by key,
-- and Default's Primary and Danger fills are faint colors.
local function plaque(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- The granite, tiled at its own size, for every surface.
local function granite()
  return { Texture = "DwarfBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

-- The sparks of a blow and of the vault's clank: streaks of white-hot and molten metal.
local function sparks(count, angle, spread)
  return { Texture = "DwarfSpark", Colors = { "WhiteHot", "Molten", "Forge" }, Count = count, Speed = { 160, 380 },
    Life = { 0.35, 0.75 }, Length = 0.035, Width = 5, Gravity = 650, Angle = angle, Spread = spread }
end

ns.RegisterNextTheme({
  Name = "RacesDwarf",
  DisplayName = "Races - Dwarf",
  Description = "Ironforge's granite, bronze and runes: hammered out of molten metal on the Great Anvil as it opens, "
    .. "quenched in steam and shut like a vault as it closes.",

  Palette = {
    -- The dark granite (body.png's average), and lighter and darker stone.
    Body = { 0.2, 0.18, 0.17, 1 },
    Stone = { 0.2, 0.18, 0.17, 1 },
    StoneLight = { 0.28, 0.25, 0.23, 1 },
    StoneShade = { 0.12, 0.11, 0.1, 1 },
    -- The forge's light over the top of the body, blended (added it would only brighten the stone).
    Wash = { 0.34, 0.12, 0.03, 0.22 },
    -- Bronze, its light and its dark; iron.
    Bronze = { 0.8, 0.52, 0.25, 1 },
    BronzeLight = { 0.98, 0.78, 0.48, 1 },
    BronzeDark = { 0.45, 0.28, 0.12, 1 },
    Iron = { 0.3, 0.3, 0.32, 1 },
    -- The forge: white-hot, molten, the forge's glow, embers and cooled iron (the plate cools through them).
    WhiteHot = { 1, 0.94, 0.78, 1 },
    Molten = { 1, 0.56, 0.14, 1 },
    Forge = { 1, 0.45, 0.1, 1 },
    Ember = { 0.72, 0.2, 0.05, 1 },
    Cooled = { 0.24, 0.13, 0.1, 1 },
    Steam = { 0.86, 0.86, 0.88, 1 },
    -- The feathered edge beside a full bag: the dark of the deep halls, a little warm.
    Feather = { 0.09, 0.05, 0.03, 0.92 },
    -- Bronze-gold where Default is gold; its light; forge light where Default is lavender.
    Gold = { 0.93, 0.64, 0.27, 1 },
    GoldLight = { 1, 0.82, 0.52, 1 },
    Brass = { 0.45, 0.28, 0.12, 1 },
    Lavender = { 0.8, 0.52, 0.25, 1 },
    -- Parchment ivory text on the dark granite, softer and muted.
    Ivory = { 0.95, 0.88, 0.74, 1 },
    IvorySoft = { 0.84, 0.78, 0.67, 1 },
    IvoryMuted = { 0.66, 0.61, 0.54, 1 },
    Text = { 0.95, 0.88, 0.74, 1 },
    Muted = { 0.66, 0.61, 0.54, 1 },
    Ink = { 0.12, 0.07, 0.03, 1 },
    -- Red that reads on the dark stone (ruby stays for fills).
    Alarm = { 1, 0.45, 0.35, 1 },
    SearchHint = { 0.78, 0.66, 0.5, 1 },
    Shadow = { 0.03, 0.02, 0.01, 0.88 },
    Warbank = { 0.2, 0.5, 0.62, 1 },
    WarbankWash = { 0.08, 0.3, 0.4, 0.25 },
    Guild = { 0.2, 0.5, 0.26, 1 },
    GuildWash = { 0.08, 0.3, 0.14, 0.25 },
    -- The iron parts: tabs (art; these are their colors before it loads), the search box.
    Tab = { 0.13, 0.12, 0.12, 0.95 },
    TabSelected = { 0.3, 0.16, 0.07, 0.97 },
    Card = { 0.17, 0.155, 0.145, 0.98 },
    Scrim = { 0.05, 0.03, 0.02, 0.5 },
    SearchFill = { 0.09, 0.08, 0.075, 0.94 },
    SearchFillFocus = { 0.13, 0.11, 0.1, 0.97 },
    ButtonIcon = { 0.95, 0.88, 0.74, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 1, 0.82, 0.52, 1 },
    -- The settings window's controls: fields of a darker granite edged in bronze, darker still pressed, a lighter one for
    -- a switch's empty track; ruby for what deletes.
    ControlFill = { 0.1, 0.09, 0.085, 1 },
    ControlHover = { 0.14, 0.125, 0.115, 1 },
    ControlPressed = { 0.07, 0.065, 0.06, 1 },
    Track = { 0.33, 0.3, 0.27, 1 },
    Danger = { 0.62, 0.12, 0.12, 1 },
    Ruby = { 0.62, 0.12, 0.12, 1 },
    Crimson = { 0.62, 0.12, 0.12, 1 },
    Emerald = { 0.15, 0.5, 0.25, 1 },
    Sidebar = { 0.95, 0.88, 0.74, 0.04 },
    Gain = { 0.5, 0.85, 0.45, 1 },
    Capped = { 1, 0.45, 0.35, 1 },
    Unaffordable = { 1, 0.45, 0.35, 1 },
  },

  Textures = {
    DwarfBody = ART .. "body.png",
    DwarfBand = ART .. "band.png",
    DwarfRunes = ART .. "runes.png",
    DwarfLintel = ART .. "lintel.png",
    DwarfTrim = ART .. "trim.png",
    DwarfCrest = ART .. "crest.png",
    DwarfGlow = ART .. "glow.png",
    DwarfCorner = ART .. "corner.png",
    DwarfTab = ART .. "tab.png",
    DwarfTabSelected = ART .. "tab_selected.png",
    DwarfButton = ART .. "button.png",
    DwarfButtonIron = ART .. "button_iron.png",
    DwarfButtonRuby = ART .. "button_ruby.png",
    DwarfEmber = ART .. "ember.png",
    -- The forge's art (opening and closing).
    DwarfPlate = ART .. "plate.png",
    DwarfHammer = ART .. "hammer.png",
    DwarfSpark = ART .. "spark.png",
    DwarfRing = ART .. "ring.png",
    DwarfSteam = ART .. "steam.png",
    DwarfDoorLeft = ART .. "door_left.png",
    DwarfDoorRight = ART .. "door_right.png",
    DwarfBolt = ART .. "bolt.png",
    DwarfWheel = ART .. "wheel.png",
    DwarfLockRunes = ART .. "lockrunes.png",
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = carved(24, "Ivory"),
    Section = carved(15, "Ivory"),
    SectionRecent = carved(15, "Gold"),
    SectionFree = carved(14, "IvoryMuted"),
    Count = { Color = "IvoryMuted" },
    Tab = carved(12, "Ivory"),
    TabSelected = carved(12, "GoldLight"),
    Footer = { Color = "IvorySoft" },
    Empty = carved(20, "IvoryMuted"),
    DragHint = { Color = "Ivory", Shadow = DARK_SHADOW },
    ConfirmTitle = carved(20, "Gold"),
    ConfirmWarning = { Color = "Alarm" },
    ConfirmHint = { Color = "IvorySoft" },
    Search = { Color = "SearchHint", Shadow = DARK_SHADOW },
    SearchText = { Color = "Ivory", Shadow = DARK_SHADOW },
    Price = { Color = "Ivory" },
    PriceUnaffordable = { Color = "Alarm" },
    VendorName = { Color = "Ivory", Shadow = false },
    -- The numbers over item icons, on their dark niches, keep a dark shadow.
    Stack = { Shadow = DARK_SHADOW },
    ControlText = { Color = "Ivory" },
    ControlMuted = { Color = "IvoryMuted" },
    ControlHelp = { Color = "IvoryMuted" },
    Button = { Color = "Ivory", Shadow = DARK_SHADOW },
    -- Dark ink on the bright bronze plaque.
    ButtonPrimary = { Color = "Ink", Shadow = false },
    ButtonDanger = { Color = "Ivory", Shadow = DARK_SHADOW },
    Link = { Color = "Gold" },
    LinkHover = { Color = "GoldLight" },
    MenuItem = { Color = "Ivory" },
    MenuItemSelected = { Color = "Gold" },
    DialogTitle = carved(20, "Gold"),
    DialogText = { Color = "IvorySoft" },
    TopTab = carved(13, "IvoryMuted", false),
    TopTabHover = carved(13, "IvorySoft", false),
    TopTabSelected = carved(13, "Gold", false),
    SettingsBrand = carved(24, "Ivory"),
    SettingsNavGroup = carved(11, "Gold", false),
    SettingsNav = { Color = "IvorySoft" },
    SettingsNavHover = { Color = "Ivory" },
    SettingsNavSelected = { Color = "Ivory" },
    SettingsVersion = { Color = "IvoryMuted" },
    SettingsTitle = carved(28, "Ivory"),
    SettingsDescription = { Color = "IvorySoft" },
    SettingsSection = carved(12, "Gold", false),
    SettingsSectionNote = { Color = "IvoryMuted" },
    SettingsLabel = { Color = "Ivory" },
    SettingsText = { Color = "IvorySoft" },
    SettingsLink = { Color = "Gold" },
    CurrencyCapped = { Color = "Capped" },
    CurrencyNone = { Color = "IvoryMuted" },
    CurrencyName = { Color = "Ivory" },
    CurrencyGain = { Color = "Gain" },
    CurrencyLoss = { Color = "IvoryMuted" },
    CurrencyMore = { Color = "IvorySoft" },
  },

  Layout = {
    -- The title starts past the crest by it (a full bag) and the corner cap (a small one).
    TitleInset = 16,
  },

  Motion = {
    -- The forge overlays the panel, so the plain slide under it is quick; sections settle into place with a little
    -- weight, a touch past and back, as metal does under the hammer.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.36, Stagger = 0.04 },
    Ease = { Cascade = "outBackSoft" },
    Rise = 10,
  },

  Panel = {
    Fill = granite(),
    Feather = { Color = "Feather" },
    Wash = { Height = 150, BlendMode = "BLEND" },
    -- The bronze is the border: no line round a small bag.
    Edge = false,
    DropGlow = { Color = "Forge", Alpha = 0.16, BlendMode = "ADD" },
    -- Each piece drawn for the backpack (its inner side on the left) and mirrored on the panels across the screen.
    Ornaments = {
      -- A full bag (it stands against the screen's top and bottom): the band down its inner side, over its edge, a rune
      -- slot every 256, its runes breathing with forge light; the lintel inside its top; the trim along its bottom.
      { Texture = "DwarfBand", Point = "INNER", Width = 24, Tile = 256, X = -12, SubLevel = 2, Sizes = "Full" },
      { Texture = "DwarfRunes", Point = "INNER", Width = 24, Tile = 256, X = -12, SubLevel = 3, Sizes = "Full",
        Color = "Forge", BlendMode = "ADD", Motion = { Pulse = { 0.35, 1 }, Period = 3.2 } },
      { Texture = "DwarfLintel", Point = "TOP", Height = 22, Tile = 128, SubLevel = 1, Sizes = "Full" },
      { Texture = "DwarfTrim", Point = "BOTTOM", Height = 10, Tile = 128, SubLevel = 1, Sizes = "Full" },
      -- The crest at the top of the band, by the title, the forge's glow breathing round it (a pulse alone sets its
      -- strength).
      { Texture = "DwarfGlow", Point = "TOPINNER", Width = 150, Height = 150, X = -75, Y = -42,
        Color = "Forge", BlendMode = "ADD", SubLevel = 3, Sizes = "Full",
        Motion = { Pulse = { 0.18, 0.5 }, Period = 3.2 } },
      { Texture = "DwarfCrest", Point = "TOPINNER", Width = 56, Height = 56, X = -28, Y = 4, SubLevel = 5,
        Sizes = "Full" },
      -- A small bag: banded down both sides, the lintel along its top and the trim along its bottom, each ending under
      -- a corner cap (40 square) over each corner, covering where they meet: a band spans 12 either side of its edge, the
      -- lintel from 8 above the top to 14 below it, the trim from 4 below the bottom to 6 above it, and each runs 18 to
      -- 22 short of the corner, under the cap (17 out past the side and 13 past the top or bottom, 40 across).
      { Texture = "DwarfBand", Point = "INNER", Width = 24, Tile = 256, X = -12, Start = 22, End = 22, SubLevel = 2,
        Sizes = "Small" },
      { Texture = "DwarfRunes", Point = "INNER", Width = 24, Tile = 256, X = -12, Start = 22, End = 22, SubLevel = 3,
        Sizes = "Small", Color = "Forge", BlendMode = "ADD", Motion = { Pulse = { 0.35, 1 }, Period = 3.2 } },
      { Texture = "DwarfBand", Point = "OUTER", Width = 24, Tile = 256, X = -12, Start = 22, End = 22, SubLevel = 2,
        Sizes = "Small" },
      { Texture = "DwarfLintel", Point = "TOP", Height = 22, Tile = 128, Y = -8, Start = 18, End = 18, SubLevel = 1,
        Sizes = "Small" },
      { Texture = "DwarfTrim", Point = "BOTTOM", Height = 10, Tile = 128, Y = 4, Start = 18, End = 18, SubLevel = 1,
        Sizes = "Small" },
      { Texture = "DwarfCorner", Point = "TOPINNER", Width = 40, Height = 40, X = -17, Y = -13, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "DwarfCorner", Point = "TOPOUTER", Width = 40, Height = 40, X = -17, Y = -13, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "DwarfCorner", Point = "BOTTOMINNER", Width = 40, Height = 40, X = -17, Y = 13, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "DwarfCorner", Point = "BOTTOMOUTER", Width = 40, Height = 40, X = -17, Y = 13, SubLevel = 4,
        Sizes = "Small" },
    },
    -- Hammered out of molten metal as it opens and quenched and shut like a vault as it closes (this addon's Forge,
    -- themes/next/Forge.lua). Opening: a molten plate glows white-hot in the body's middle, fading in; the hammer, raised
    -- on the inner side, falls on it at 0.12, 0.37 and 0.62 (a flash and a shockwave at each, kept to the blow, never
    -- the whole bag: three blows a quarter second apart; sparks thrown up and falling), the plate spreading a little
    -- past each blow's shape and back, the last the body's size; it cools from 0.5 through orange and embers to dark
    -- iron and fades by 0.98 as the bag shows under it from 0.62 to 0.92 (a bank waits a second for its panel to have
    -- shown). Closing: the bag flushes with heat and steam bursts up over it as it fades; the vault's leaves slide in,
    -- faster and faster, and clank shut at 0.32 as it hides; the vault jolts, sparks fly from the seam and a glint runs
    -- down it; four bolts slide across one after another; the wheel spins three quarters of a turn and its runes flare;
    -- the vault fades by 1.2 and the last steam is gone by 1.3.
    Forge = {
      Open = {
        Reveal = { 0.62, 0.92 },
        Blows = { 0.12, 0.37, 0.62 },
        Plate = { Texture = "DwarfPlate", Start = { 0.32, 0.1 }, Shapes = { { 0.62, 0.38 }, { 0.86, 0.74 }, { 1, 1 } },
          Spread = 0.09, In = 0.07, Away = { 0.7, 0.98 }, Heat = { "WhiteHot", "Molten", "Ember", "Cooled" },
          Cool = { 0.5, 1.05 } },
        Glow = { Texture = "DwarfGlow", Alpha = 0.75, Spread = 70 },
        Hammer = { Texture = "DwarfHammer", Length = 300, Width = 75, Head = 52, Raise = 68, Fall = 0.09, In = 0.08,
          Away = { 0.68, 0.86 } },
        Strike = {
          Shake = 4, Decay = 0.12, Rate = 28,
          Flash = { Texture = "DwarfGlow", Color = "WhiteHot", Size = 130, Time = 0.2 },
          Ring = { Texture = "DwarfRing", Color = "Molten", From = 30, To = 260, Time = 0.3 },
          Sparks = sparks(18, 90, 70),
        },
      },
      Close = {
        Hide = 0.32,
        Vanish = { 0.04, 0.28 },
        Fade = { 0.92, 1.2 },
        Quench = { Texture = "DwarfGlow", Color = "Forge", Alpha = 0.55, Time = { 0, 0.22 } },
        Steam = { Texture = "DwarfSteam", Color = "Steam", Alpha = 0.6, Count = 26, Burst = { 0, 0.3 },
          Size = { 90, 180 }, Growth = 2.2, Rise = { 70, 150 }, Drift = 40, Life = { 0.6, 1.0 } },
        Doors = { Shut = { 0.08, 0.32 }, Margin = 0, Tile = 512, Left = { Texture = "DwarfDoorLeft" },
          Right = { Texture = "DwarfDoorRight" } },
        Clank = { Shake = 3, Decay = 0.16, Rate = 24, Sparks = sparks(12, 90, 80),
          Glint = { Texture = "DwarfGlow", Color = "WhiteHot", Size = 60, Time = 0.24 } },
        Bolts = { Texture = "DwarfBolt", At = { 0.16, 0.3, 0.7, 0.84 }, Length = 90, Thickness = 22, Start = 0.04,
          Slide = 0.07, Stagger = 0.05 },
        Wheel = { Texture = "DwarfWheel", Size = 150, Spin = { 0.5, 0.84 }, Turn = 270 },
        Lock = { Texture = "DwarfLockRunes", Color = "Forge", Size = 170, At = 0.8, Time = 0.36 },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "Forge", Alpha = 0.3, X = 24, Y = 14, BlendMode = "ADD" },
    -- A fine bronze line out of the window, and an ember gliding in along it into the forge-light round the title.
    Ribbon = { Length = 300, Thickness = 2, Color = "Bronze", BlendMode = "BLEND",
      Glow = { { 0, 0.9 }, { 2, 0.25 }, { -2, 0.25 } } },
    Spark = { Texture = "DwarfEmber", Size = 24, Growth = 14, Color = "Molten", BlendMode = "ADD" },
    Cloud = {
      Join = { Size = 32, Color = "Forge", A = 0.3 },
      Puffs = {
        { F = 0.45, Y = 0, W = false, Wide = 1.15, H = 60, Color = "Forge", A = 0.07 },
        { F = 0.10, Y = 5, W = 54, H = 50, Color = "Molten", A = 0.14 },
        { F = 0.21, Y = -8, W = 50, H = 46, Color = "Forge", A = 0.12 },
        { F = 0.34, Y = 9, W = 60, H = 54, Color = "Forge", A = 0.1 },
        { F = 0.48, Y = -7, W = 66, H = 56, Color = "Molten", A = 0.1 },
        { F = 0.62, Y = 8, W = 58, H = 52, Color = "Forge", A = 0.09 },
        { F = 0.77, Y = -6, W = 52, H = 46, Color = "Forge", A = 0.08 },
        { F = 0.91, Y = 3, W = 42, H = 40, Color = "Ember", A = 0.08 },
      },
    },
    -- The glyphs in ivory, bronze-gold under the pointer; colored icons in their own colors.
    Buttons = { Color = "Ivory", HoverColor = "GoldLight", ArtColor = "Art", ArtHoverColor = "White" },
  },

  -- A field of dark iron, edged in bronze.
  Search = {
    Edge = { Color = "Bronze", Size = 1, Idle = 0.5, Hover = 0.8, Focus = 1 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "GoldLight" },
  },

  Sections = {
    Line = { Color = "Bronze", From = 0.55, To = 0, Size = 1 },
    Highlight = { Color = "Forge", From = 0.08, To = 0 },
  },

  -- Plaques of dark iron edged in bronze, the chosen one lit by the forge.
  Tabs = {
    Fill = { Texture = "DwarfTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "DwarfTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Forge", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Bronze", Inner = 0.1, Outer = 0.55, Size = 1 },
  },

  -- Embers from the forge, molten and pale, twinkling.
  Sparkles = {
    Texture = "DwarfEmber",
    BlendMode = "ADD",
    Colors = { "Forge", "Molten", "GoldLight" },
    TwinkleSpeed = 6,
    TwinkleDepth = 0.5,
    Shrink = 0.35,
  },

  Chain = { Color = "Bronze", BeadColor = "Molten", KnotColor = "Gold" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.35 } },

  -- A docked section's card in the granite, its text in ivory.
  Dock = {
    Card = granite(),
    Glow = { Color = "Forge" },
  },

  -- Tracked currencies in ivory on the granite; the tracker a slab of it (currency.md).
  Currency = {
    Bar = { Track = { Color = "Ivory", Alpha = 0.15 }, Fill = { Color = "Gold", Alpha = 0.85 },
      Capped = { Color = "Ruby" } },
    Hover = { Color = "Ivory", Alpha = 0.06 },
    Drop = { Color = "Gold", Alpha = 0.4 },
    Slot = { Color = "Ivory" },
    Tracker = {
      Fill = granite(),
      Edge = { Color = "Bronze", Alpha = 0.55 },
    },
  },

  -- The settings window in the granite, its lines and marks in bronze, its lights in ivory.
  Settings = {
    Fill = granite(),
    Wash = false,
    Edge = { Color = "Bronze", Alpha = 0.55 },
    Sidebar = { Fill = { Color = "Ivory", Alpha = 0.06 }, Line = { Color = "Bronze", Alpha = 0.4 } },
    Brand = { IconColor = "Gold", Line = { Color = "Bronze", Alpha = 0.55 } },
    Search = { IconColor = "Ivory" },
    Back = { IconColor = "Ivory" },
    Nav = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "Forge", Alpha = 0.12 },
      HoverFill = { Color = "Ivory", Alpha = 0.05 },
    },
    Header = { Close = { Color = "Ivory", HoverColor = "GoldLight" } },
    Content = {
      Card = { Color = "Ivory", Alpha = 0.05 },
      Divider = { Color = "Ivory", Alpha = 0.15 },
      Hover = { Color = "Ivory", Alpha = 0.06 },
    },
    Footer = { Line = { Color = "Bronze", Alpha = 0.4 } },
    Cards = {
      Fill = { Color = "Ivory", Alpha = 0.05 }, HoverFill = { Color = "Ivory", Alpha = 0.1 },
      Edge = { Color = "Ivory", Alpha = 0.3 }, SelectedEdge = { Color = "Gold", Alpha = 0.9 },
    },
    Categories = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "Forge", Alpha = 0.12 },
      HoverFill = { Color = "Ivory", Alpha = 0.05 },
    },
    BagCategories = {
      Fill = { Color = "Ivory", Alpha = 0.04 },
      HoverFill = { Color = "Ivory", Alpha = 0.05 },
    },
  },

  -- Its controls: fields of a darker granite edged in bronze; bronze where Default is gold (a switch on, a slider's
  -- fill); buttons as plaques edged in bronze (iron, bronze, ruby); menus and dialogs slabs of the granite.
  Controls = {
    ScrollBar = {
      Track = { Color = "Ivory", Alpha = 0.08 }, Thumb = { Color = "Bronze", Alpha = 0.5 },
      ThumbHover = { Color = "Gold", Alpha = 0.75 }, ThumbDrag = { Color = "GoldLight", Alpha = 0.9 },
    },
    Toggle = {
      On = { Color = "Bronze", Alpha = 0.95 }, Edge = { Color = "Bronze", Alpha = 0.5 },
      Knob = { Color = "Ivory" }, KnobOn = { Color = "GoldLight" }, Hover = { Color = "Ivory", Alpha = 0.06 },
    },
    Button = {
      Plain = {
        Fill = plaque("DwarfButtonIron", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plaque("DwarfButtonIron", "White"),
        PressedFill = plaque("DwarfButtonIron", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plaque("DwarfButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plaque("DwarfButton", "White"),
        PressedFill = plaque("DwarfButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plaque("DwarfButtonRuby", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plaque("DwarfButtonRuby", "White"),
        PressedFill = plaque("DwarfButtonRuby", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "BronzeDark" } },
    Slider = { Fill = { Color = "Bronze" }, Thumb = { Color = "Gold" }, ThumbHover = { Color = "GoldLight" } },
    Dropdown = { Edge = { Color = "BronzeDark" }, Chevron = { Color = "Ivory" } },
    Menu = {
      Fill = granite(),
      Edge = { Color = "Bronze", Alpha = 0.55 },
      HoverFill = { Color = "Forge", Alpha = 0.12 },
      Check = { Color = "Gold" },
    },
    Swatch = { Edge = { Color = "Ivory", Alpha = 0.5 }, HoverEdge = { Color = "Ivory", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Gold" }, Line = { Color = "Bronze", Alpha = 0.35 } },
    ItemGrid = {
      CommonEdge = { Color = "Ivory", Alpha = 0.3 },
      Hover = { Color = "Forge", Alpha = 0.12 },
    },
    Dialog = {
      Card = granite(),
      Edge = { Color = "Bronze", Alpha = 0.55 },
    },
  },

  Vendor = {
    Highlight = { 1, 0.45, 0.1, 0.1 },
    CardFill = { 0.95, 0.88, 0.74, 0.04 },
    CardHover = { 0.95, 0.88, 0.74, 0.07 },
  },

  -- Item buttons in dark niches cut into the granite: the icon cropped, a bronze edge, an item's quality on its icon's
  -- border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.06, 0.05, 0.045, 0.92 }, BorderColor = { 0.45, 0.28, 0.12, 0.9 }, EdgeSize = 1 },
    Highlight = { Color = { 1, 0.6, 0.25, 0.2 } },
    Pushed = { Color = { 1, 0.6, 0.25, 0.3 } },
  },
})
