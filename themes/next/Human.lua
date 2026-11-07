local _, ns = ...

-- Races - Human, for BetterBags Next: Stormwind and Lordaeron's white stone, royal blue and gold, and the Holy Light.
-- Asked: "just like we had other snazzy themes in betterbags for glitch, frozen, papercraft, etc, we need to make
-- another really, really fancy theme for humans ... human architecture (stormwind-, lordaeron-adjacent stonework) ...
-- really glam ... open is a heraldic banner unfurling with a trumpet-flare of gold light, and close is the drawbridge
-- slamming shut and the portcullis dropping".
--   At rest: dark slate stone laid in ashlar courses, its joints faint so items and text read on it (asked: "make the
--     backdrop darker ... it's kinda hard to read some of these things because of the brick texture"), a royal-blue
--     shade at its top; framed in pale limestone: a band of
--     blue enamel between gold fillets and stone mouldings down the inner side, a small gold lion's-head boss on it now
--     and then; a crenellated parapet along the top and a string course along the bottom; a gold lion's-head medallion
--     by the title, breathing Holy Light. A small bag is framed on all four sides, its corners round turrets with blue
--     slate caps and gold finials (the top ones), corbelled to a gold drop (the bottom ones), its parapet rising past
--     its top. Motes of Holy Light for sparkles; tabs and buttons in blue enamel edged in gold; items in dark niches.
--   Opening and closing (the herald, this addon's ns.Herald): the herald's banner unrolls down over the bag from a gold
--     rod, rippling, and a trumpet flare of gold light bursts from its lion as the bag shows under it; closing, a
--     drawbridge swings up over the bag and the portcullis drops in front of it, slams, and the dust rises.
--   Display text in Cinzel (fonts/human, SIL Open Font License; its Latin alphabets only, so other locales draw the
--     client's font); text is ivory, its accents gold, every line of it with a dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_human.py's; the ornaments are drawn for a bag whose inner side is on the
-- left (the backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "Human\\"
local FONTS = ns.FONTS .. "human\\"
-- The locales whose alphabets Cinzel covers (Latin: basic, Latin-1).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

-- Light text on the dark stone and the blue enamel carries a dark shadow.
local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in Cinzel: its size, colour and shadow, bold or not.
local function cinzel(size, color, shadow, bold)
  return { File = FONTS .. (bold and "Cinzel-Bold.ttf" or "Cinzel-Regular.ttf"), Locales = LATIN, Size = size,
    Color = color, Shadow = shadow or false }
end

-- A control in its art (blue enamel, stone or crimson, edged in gold), in three pieces whatever its width; tinted a
-- little darker at rest so it brightens under the pointer. Every art spec sets its Alpha: themes merge with Default key
-- by key, and Default's Primary and Danger fills are faint colors.
local function plaque(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- The stone, tiled at its own size (its courses 32 units tall), for every surface.
local function stone()
  return { Texture = "HumanBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

ns.RegisterNextTheme({
  Name = "RacesHuman",
  DisplayName = "Races - Human",
  Description = "Stormwind's white stone, royal blue and gold: a herald's banner unfurls in a flare of Holy Light "
    .. "as it opens, and the drawbridge and portcullis slam shut as it closes.",

  Palette = {
    -- The dark slate stone (body.png's average), and lighter and darker stone.
    Body = { 0.226, 0.235, 0.259, 1 },
    Stone = { 0.226, 0.235, 0.259, 1 },
    StoneLight = { 0.3, 0.31, 0.34, 1 },
    StoneShade = { 0.15, 0.16, 0.18, 1 },
    -- A royal-blue shade over the top of the body, blended (not added: added blue would only brighten the stone).
    Wash = { 0.06, 0.12, 0.32, 0.3 },
    -- Royal blue, its deep, the slate of the roofs.
    Royal = { 0.122, 0.247, 0.561, 1 },
    RoyalDeep = { 0.078, 0.157, 0.369, 1 },
    Slate = { 0.231, 0.373, 0.604, 1 },
    -- The feathered edge beside a full bag: a deep royal blue fading out.
    Feather = { 0.05, 0.09, 0.22, 0.9 },
    -- Alliance gold where Default is gold; its light and its dark (gold that reads on the stone); the Holy Light.
    Gold = { 0.91, 0.722, 0.227, 1 },
    GoldLight = { 1, 0.878, 0.541, 1 },
    Brass = { 0.5, 0.37, 0.09, 1 },
    HolyLight = { 1, 0.945, 0.722, 1 },
    -- Slate blue where Default is lavender: edges, lines and lights on the stone.
    Lavender = { 0.231, 0.373, 0.604, 1 },
    -- Ivory text on the dark stone and the blue, softer and muted; gold for its accents.
    Ivory = { 0.96, 0.93, 0.84, 1 },
    IvorySoft = { 0.84, 0.82, 0.76, 1 },
    IvoryMuted = { 0.67, 0.66, 0.63, 1 },
    Text = { 0.96, 0.93, 0.84, 1 },
    Muted = { 0.67, 0.66, 0.63, 1 },
    -- Red that reads on the dark stone (crimson stays for fills).
    Alarm = { 0.95, 0.42, 0.4, 1 },
    SearchHint = { 0.62, 0.68, 0.82, 1 },
    Shadow = { 0.01, 0.02, 0.06, 0.85 },
    Warbank = { 0.15, 0.5, 0.66, 1 },
    WarbankWash = { 0.08, 0.36, 0.5, 0.3 },
    Guild = { 0.15, 0.48, 0.24, 1 },
    GuildWash = { 0.08, 0.36, 0.16, 0.3 },
    -- The blue parts: tabs (art; these are their colors before it loads), the search box.
    Tab = { 0.078, 0.157, 0.369, 0.95 },
    TabSelected = { 0.122, 0.247, 0.561, 0.97 },
    Card = { 0.2, 0.21, 0.235, 0.98 },
    Scrim = { 0.04, 0.06, 0.12, 0.45 },
    SearchFill = { 0.07, 0.13, 0.31, 0.94 },
    SearchFillFocus = { 0.1, 0.18, 0.4, 0.97 },
    ButtonIcon = { 0.96, 0.93, 0.84, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 1, 0.878, 0.541, 1 },
    -- The settings window's controls: fields of a darker stone, edged in slate, darker still pressed, a lighter one for
    -- a switch's empty track; crimson for what deletes.
    ControlFill = { 0.13, 0.14, 0.16, 1 },
    ControlHover = { 0.17, 0.18, 0.21, 1 },
    ControlPressed = { 0.09, 0.1, 0.12, 1 },
    Track = { 0.34, 0.35, 0.38, 1 },
    Danger = { 0.639, 0.149, 0.165, 1 },
    Crimson = { 0.639, 0.149, 0.165, 1 },
    Emerald = { 0.15, 0.5, 0.25, 1 },
    Sidebar = { 0.96, 0.93, 0.84, 0.04 },
    Gain = { 0.45, 0.82, 0.45, 1 },
    Capped = { 0.95, 0.42, 0.4, 1 },
    Unaffordable = { 0.95, 0.42, 0.4, 1 },
  },

  Textures = {
    HumanBody = ART .. "body.png",
    HumanStrip = ART .. "strip.png",
    HumanBattlement = ART .. "battlement.png",
    HumanCourse = ART .. "course.png",
    HumanTower = ART .. "tower.png",
    HumanTowerFoot = ART .. "tower_foot.png",
    HumanCrest = ART .. "crest.png",
    HumanTab = ART .. "tab.png",
    HumanTabSelected = ART .. "tab_selected.png",
    HumanButton = ART .. "button.png",
    HumanButtonStone = ART .. "button_stone.png",
    HumanButtonCrimson = ART .. "button_crimson.png",
    HumanMote = ART .. "mote.png",
    HumanGlow = ART .. "glow.png",
    -- The herald's art (opening and closing).
    HumanBanner = ART .. "banner.png",
    HumanBannerRoll = ART .. "banner_roll.png",
    HumanBannerRod = ART .. "banner_rod.png",
    HumanRing = ART .. "ring.png",
    HumanRay = ART .. "ray.png",
    HumanDrawbridge = ART .. "drawbridge.png",
    HumanPortcullis = ART .. "portcullis.png",
    HumanDust = ART .. "dust.png",
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = cinzel(24, "Ivory", DARK_SHADOW, true),
    Section = cinzel(15, "Ivory", DARK_SHADOW, true),
    SectionRecent = cinzel(15, "Gold", DARK_SHADOW, true),
    SectionFree = cinzel(14, "IvoryMuted", DARK_SHADOW),
    Count = { Color = "IvoryMuted" },
    Tab = cinzel(12, "Ivory", DARK_SHADOW),
    TabSelected = cinzel(12, "GoldLight", DARK_SHADOW, true),
    Footer = { Color = "IvorySoft" },
    Empty = cinzel(20, "IvoryMuted", DARK_SHADOW),
    DragHint = { Color = "Ivory", Shadow = DARK_SHADOW },
    ConfirmTitle = cinzel(20, "Gold", DARK_SHADOW, true),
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
    Button = { Color = "Ivory", Shadow = false },
    ButtonPrimary = { Color = "GoldLight", Shadow = DARK_SHADOW },
    ButtonDanger = { Color = "Ivory", Shadow = DARK_SHADOW },
    Link = { Color = "Gold" },
    LinkHover = { Color = "GoldLight" },
    MenuItem = { Color = "Ivory" },
    MenuItemSelected = { Color = "Gold" },
    DialogTitle = cinzel(20, "Gold", DARK_SHADOW, true),
    DialogText = { Color = "IvorySoft" },
    TopTab = cinzel(13, "IvoryMuted"),
    TopTabHover = cinzel(13, "IvorySoft"),
    TopTabSelected = cinzel(13, "Gold", false, true),
    SettingsBrand = cinzel(24, "Ivory", DARK_SHADOW, true),
    SettingsNavGroup = cinzel(11, "Gold"),
    SettingsNav = { Color = "IvorySoft" },
    SettingsNavHover = { Color = "Ivory" },
    SettingsNavSelected = { Color = "Ivory" },
    SettingsVersion = { Color = "IvoryMuted" },
    SettingsTitle = cinzel(28, "Ivory", DARK_SHADOW, true),
    SettingsDescription = { Color = "IvorySoft" },
    SettingsSection = cinzel(12, "Gold"),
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
    -- The title starts past the crest by it (a full bag) and the turret at the corner (a small one).
    TitleInset = 16,
  },

  Motion = {
    -- The herald overlays the panel, so the plain slide under it is quick; sections settle into place with a little
    -- weight, a touch past and back.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.38, Stagger = 0.045 },
    Ease = { Cascade = "outBackSoft" },
    Rise = 10,
  },

  Panel = {
    Fill = stone(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "BLEND" },
    -- The stone frame is the border: no line round a small bag.
    Edge = false,
    DropGlow = { Color = "HolyLight", Alpha = 0.18, BlendMode = "ADD" },
    -- Each piece drawn for the backpack (its inner side on the left) and mirrored on the panels across the screen.
    Ornaments = {
      -- A full bag (it stands against the screen's top and bottom): the band down its inner side, over its edge, a boss
      -- every 320; the parapet inside its top (the gaps between the merlons show the blue shade); the string course
      -- along its bottom.
      { Texture = "HumanStrip", Point = "INNER", Width = 20, Tile = 320, X = -10, SubLevel = 2, Sizes = "Full" },
      { Texture = "HumanBattlement", Point = "TOP", Height = 20, Tile = 80, SubLevel = 1, Sizes = "Full" },
      { Texture = "HumanCourse", Point = "BOTTOM", Height = 10, Tile = 80, SubLevel = 1, Sizes = "Full" },
      -- The crest at the top of the band, by the title, Holy Light breathing round it (a pulse alone sets its
      -- strength).
      { Texture = "HumanGlow", Point = "TOPINNER", Width = 140, Height = 140, X = -70, Y = -38,
        Color = "HolyLight", BlendMode = "ADD", SubLevel = 3, Sizes = "Full",
        Motion = { Pulse = { 0.2, 0.55 }, Period = 3.5 } },
      { Texture = "HumanCrest", Point = "TOPINNER", Width = 52, Height = 52, X = -26, Y = 6, SubLevel = 5,
        Sizes = "Full" },
      -- A small bag, framed on all four sides across its edges: the bands down both sides, the parapet rising 9 past
      -- its top, the course along its bottom, each ending inside the turrets that hold its corners. The top turrets'
      -- drums start level with the merlons' tops, their slate caps and finials above; the bottom turrets' drums sit
      -- across its bottom edge, corbelled down to a gold drop. Drawn the same way round at both corners, so on the
      -- backpack both are lit from the left (a mirrored panel, the bank, is lit from the right, as every theme is).
      { Texture = "HumanStrip", Point = "INNER", Width = 20, Tile = 320, X = -10, Start = 14, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "HumanStrip", Point = "OUTER", Width = 20, Tile = 320, X = -10, Start = 14, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "HumanBattlement", Point = "TOP", Height = 20, Tile = 80, Y = -9, Start = 8, End = 8,
        SubLevel = 1, Sizes = "Small" },
      { Texture = "HumanCourse", Point = "BOTTOM", Height = 10, Tile = 80, Y = 5, Start = 8, End = 8, SubLevel = 1,
        Sizes = "Small" },
      { Texture = "HumanTower", Point = "TOPINNER", Width = 44, Height = 88, X = -22, Y = -48, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "HumanTower", Point = "TOPOUTER", Width = 44, Height = 88, X = -22, Y = -48, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "HumanTowerFoot", Point = "BOTTOMINNER", Width = 44, Height = 88, X = -22, Y = 51, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "HumanTowerFoot", Point = "BOTTOMOUTER", Width = 44, Height = 88, X = -22, Y = 51, SubLevel = 4,
        Sizes = "Small" },
    },
    -- Opening under the herald's banner and closing behind the gate (this addon's Herald, themes/next/Herald.lua).
    -- Opening: the banner unrolls down over the body from its gold rod, its roll riding the reveal line (its art
    -- repeats down its height as it turns), a ripple running down it and dying away, a little sway; at 0.45 a trumpet
    -- flare of Holy Light bursts from the lion (its middle 0.5 across and 0.383 down the banner art): a core, a ring
    -- thrown out, twelve rays fanning and turning (each ray's root its art's bottom middle), a burst of motes. The bag
    -- shows under it from 0.55 to 0.75 (a bank waits a second for its panel to have shown) while the banner lifts
    -- and fades. Closing: the drawbridge swings up from the bottom edge and the bag hides under it at 0.28; the
    -- portcullis drops in front of it, spikes first, slams at 0.48 and bounces once; the gate shakes, dust puffs
    -- along its foot and a glint runs along the spikes; the gate fades by 0.95.
    Herald = {
      Open = {
        Reveal = { 0.55, 0.75 },
        Banner = { Texture = "HumanBanner", Rows = 16, In = 0.08, Lift = 24,
          Inset = { Inner = 6, Outer = 6, Top = 0, Bottom = 0 }, Unfurl = { 0, 0.5 }, Away = { 0.6, 0.9 },
          Roll = { Texture = "HumanBannerRoll", Height = 18, Shrink = 0.5 },
          Rod = { Texture = "HumanBannerRod", Height = 10, Overhang = 8 },
          Ripple = { Amplitude = 6, Waves = 1.5, Speed = 2, Decay = 3, Shade = 0.2 },
          Sway = { Amount = 2, Rate = 1.2 } },
        Flare = { At = 0.45, Center = { 0.5, 0.383 },
          Core = { Texture = "HumanGlow", Color = "HolyLight", Size = 110, Time = 0.5 },
          Ring = { Texture = "HumanRing", Color = "Gold", From = 20, To = 260, Time = 0.35 },
          Rays = { Texture = "HumanRay", Color = "Gold", Count = 12, Length = 220, Width = 26, Spin = 20, Time = 0.6,
            Vary = 0.3 },
          Motes = { Texture = "HumanMote", Color = "Gold", Count = 24, Speed = { 40, 160 }, Life = { 0.4, 0.9 },
            Size = { 8, 14 }, Gravity = 0 } },
      },
      Close = {
        Hide = 0.28, Fade = { 0.6, 0.95 },
        Drawbridge = { Texture = "HumanDrawbridge", Raise = { 0, 0.28 }, Lean = 0.35, Lit = 0.6, Margin = 0 },
        Portcullis = { Texture = "HumanPortcullis", Drop = { 0.28, 0.48 }, Bounce = 0.12, Overshoot = 6, Margin = 0 },
        -- The dust is stone dust in its own colours, larger than a mote so it reads against the gate.
        Slam = { Shake = 2, Decay = 0.15, Rate = 25,
          Dust = { Texture = "HumanDust", Count = 12, Size = { 28, 60 }, Drift = { 10, 40 }, Life = { 0.3, 0.6 } },
          Glint = { Texture = "HumanGlow", Color = "Gold", Size = 64, Time = 0.2 } },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "HolyLight", Alpha = 0.35, X = 24, Y = 14, BlendMode = "ADD" },
    -- A fine gold line out of the window, and a mote of Holy Light gliding in along it into the light round the title.
    Ribbon = { Length = 300, Thickness = 2, Color = "Gold", BlendMode = "BLEND",
      Glow = { { 0, 0.9 }, { 2, 0.25 }, { -2, 0.25 } } },
    Spark = { Texture = "HumanMote", Size = 26, Growth = 16, Color = "GoldLight", BlendMode = "ADD" },
    Cloud = {
      Join = { Size = 34, Color = "Gold", A = 0.3 },
      Puffs = {
        { F = 0.45, Y = 0, W = false, Wide = 1.15, H = 60, Color = "HolyLight", A = 0.08 },
        { F = 0.10, Y = 5, W = 54, H = 50, Color = "Gold", A = 0.16 },
        { F = 0.21, Y = -8, W = 50, H = 46, Color = "HolyLight", A = 0.14 },
        { F = 0.34, Y = 9, W = 60, H = 54, Color = "HolyLight", A = 0.12 },
        { F = 0.48, Y = -7, W = 66, H = 56, Color = "HolyLight", A = 0.12 },
        { F = 0.62, Y = 8, W = 58, H = 52, Color = "HolyLight", A = 0.1 },
        { F = 0.77, Y = -6, W = 52, H = 46, Color = "HolyLight", A = 0.09 },
        { F = 0.91, Y = 3, W = 42, H = 40, Color = "HolyLight", A = 0.08 },
        { F = 0.16, Y = 17, W = 30, H = 26, Color = "Gold", A = 0.08 },
        { F = 0.28, Y = -19, W = 34, H = 30, Color = "HolyLight", A = 0.08 },
        { F = 0.55, Y = 19, W = 38, H = 32, Color = "HolyLight", A = 0.08 },
        { F = 0.70, Y = -18, W = 32, H = 28, Color = "HolyLight", A = 0.07 },
      },
    },
    -- The glyphs in ivory, gold under the pointer; colored icons in their own colors.
    Buttons = { Color = "Ivory", HoverColor = "GoldLight", ArtColor = "Art", ArtHoverColor = "White" },
  },

  -- A field of blue enamel, edged in gold.
  Search = {
    Edge = { Color = "Gold", Size = 1, Idle = 0.55, Hover = 0.8, Focus = 1 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "GoldLight" },
  },

  Sections = {
    Line = { Color = "Gold", From = 0.5, To = 0, Size = 1 },
    Highlight = { Color = "Gold", From = 0.08, To = 0 },
  },

  -- Plaques of blue enamel edged in gold, the chosen one brighter and edged twice.
  Tabs = {
    Fill = { Texture = "HumanTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "HumanTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "HolyLight", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Gold", Inner = 0.1, Outer = 0.5, Size = 1 },
  },

  -- Motes of Holy Light, gold and pale, twinkling.
  Sparkles = {
    Texture = "HumanMote",
    BlendMode = "ADD",
    Colors = { "Gold", "HolyLight", "GoldLight" },
    TwinkleSpeed = 5,
    TwinkleDepth = 0.45,
    Shrink = 0.25,
  },

  Chain = { Color = "Gold", BeadColor = "HolyLight", KnotColor = "Gold" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.3 } },

  -- A docked section's card in the stone, its text in ivory.
  Dock = {
    Card = stone(),
    Glow = { Color = "Gold" },
  },

  -- Tracked currencies in ivory on the stone; the tracker a slip of it (currency.md).
  Currency = {
    Bar = { Track = { Color = "Ivory", Alpha = 0.15 }, Fill = { Color = "Gold", Alpha = 0.85 },
      Capped = { Color = "Crimson" } },
    Hover = { Color = "Ivory", Alpha = 0.06 },
    Drop = { Color = "Gold", Alpha = 0.4 },
    Slot = { Color = "Ivory" },
    Tracker = {
      Fill = stone(),
      Edge = { Color = "Gold", Alpha = 0.5 },
    },
  },

  -- The settings window in the stone, its lines and marks in gold, its lights in ivory.
  Settings = {
    Fill = stone(),
    Wash = false,
    Edge = { Color = "Gold", Alpha = 0.5 },
    Sidebar = { Fill = { Color = "Ivory", Alpha = 0.07 }, Line = { Color = "Gold", Alpha = 0.35 } },
    Brand = { IconColor = "Gold", Line = { Color = "Gold", Alpha = 0.5 } },
    Search = { IconColor = "Ivory" },
    Back = { IconColor = "Ivory" },
    Nav = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "Gold", Alpha = 0.12 },
      HoverFill = { Color = "Ivory", Alpha = 0.05 },
    },
    Header = { Close = { Color = "Ivory", HoverColor = "GoldLight" } },
    Content = {
      Card = { Color = "Ivory", Alpha = 0.05 },
      Divider = { Color = "Ivory", Alpha = 0.15 },
      Hover = { Color = "Ivory", Alpha = 0.06 },
    },
    Footer = { Line = { Color = "Gold", Alpha = 0.35 } },
    Cards = {
      Fill = { Color = "Ivory", Alpha = 0.05 }, HoverFill = { Color = "Ivory", Alpha = 0.1 },
      Edge = { Color = "Ivory", Alpha = 0.3 }, SelectedEdge = { Color = "Gold", Alpha = 0.9 },
    },
    Categories = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "Gold", Alpha = 0.12 },
      HoverFill = { Color = "Ivory", Alpha = 0.05 },
    },
    BagCategories = {
      Fill = { Color = "Ivory", Alpha = 0.04 },
      HoverFill = { Color = "Ivory", Alpha = 0.05 },
    },
  },

  -- Its controls: fields of a darker stone edged in slate; royal blue where Default is gold (a switch on, a slider's
  -- fill); buttons as enamel plaques edged in gold (stone, blue, crimson); menus and dialogs slips of the stone.
  Controls = {
    ScrollBar = {
      Track = { Color = "Ivory", Alpha = 0.08 }, Thumb = { Color = "Slate", Alpha = 0.5 },
      ThumbHover = { Color = "Gold", Alpha = 0.75 }, ThumbDrag = { Color = "GoldLight", Alpha = 0.9 },
    },
    Toggle = {
      On = { Color = "Royal", Alpha = 0.95 }, Edge = { Color = "Gold", Alpha = 0.45 },
      Knob = { Color = "Ivory" }, KnobOn = { Color = "GoldLight" }, Hover = { Color = "Ivory", Alpha = 0.06 },
    },
    Button = {
      Plain = {
        Fill = plaque("HumanButtonStone", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plaque("HumanButtonStone", "White"),
        PressedFill = plaque("HumanButtonStone", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plaque("HumanButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plaque("HumanButton", "White"),
        PressedFill = plaque("HumanButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plaque("HumanButtonCrimson", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plaque("HumanButtonCrimson", "White"),
        PressedFill = plaque("HumanButtonCrimson", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "Slate" } },
    Slider = { Fill = { Color = "Royal" }, Thumb = { Color = "Gold" }, ThumbHover = { Color = "GoldLight" } },
    Dropdown = { Edge = { Color = "Slate" }, Chevron = { Color = "Ivory" } },
    Menu = {
      Fill = stone(),
      Edge = { Color = "Gold", Alpha = 0.5 },
      HoverFill = { Color = "Gold", Alpha = 0.12 },
      Check = { Color = "Gold" },
    },
    Swatch = { Edge = { Color = "Ivory", Alpha = 0.5 }, HoverEdge = { Color = "Ivory", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Gold" }, Line = { Color = "Gold", Alpha = 0.3 } },
    ItemGrid = {
      CommonEdge = { Color = "Ivory", Alpha = 0.3 },
      Hover = { Color = "Gold", Alpha = 0.12 },
    },
    Dialog = {
      Card = stone(),
      Edge = { Color = "Gold", Alpha = 0.5 },
    },
  },

  Vendor = {
    Highlight = { 0.91, 0.722, 0.227, 0.1 },
    CardFill = { 0.96, 0.93, 0.84, 0.04 },
    CardHover = { 0.96, 0.93, 0.84, 0.07 },
  },

  -- Item buttons in dark niches cut into the stone: the icon cropped, a brass edge, an item's quality on its icon's
  -- border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.07, 0.08, 0.12, 0.92 }, BorderColor = { 0.5, 0.37, 0.09, 0.9 }, EdgeSize = 1 },
    Highlight = { Color = { 1, 0.945, 0.722, 0.2 } },
    Pushed = { Color = { 1, 0.945, 0.722, 0.3 } },
  },
})
