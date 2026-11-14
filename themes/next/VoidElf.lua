local _, ns = ...

-- Races - Void Elf, for BetterBags Next: the ren'dorei of the Telogrus Rift. Asked: "we need to make another really,
-- really fancy theme for void elves. do some research on void elf architecture (telogrus rift, ren'dorei twisted
-- quel'dorei styling), and make it really glam like the others, with cool open and close animations (maybe open is the
-- window tearing out of a void rift with whispering tendrils, and close is it collapsing into a singularity and being
-- swallowed by a black hole?) be super creative here. go nuts."
--   At rest: deep void space for a body, indigo-black with faint nebulae and pinprick stars (the "galaxy" sheen of their
--     heritage armor), dark so text reads; down the inner side a quel'dorei silver rail of sweeping leaf curls set with
--     void gems, a tendril winding round it; along the top Silvermoon's sweeping elven arches in tarnished silver; a
--     silver band with glowing void runes along the bottom; by the title the ren'dorei crest, a silver leaf-crest
--     cradling a void orb, its violet light breathing. In the feather a small rift turning slowly over two void
--     tentacles swaying at the bottom. A small bag has the rail down both sides and silver filigree at each corner.
--     Stars for sparkles; tabs of indigo plate, the chosen one void violet; buttons of void violet, indigo and crimson.
--   Opening and closing (this addon's ns.Rift, Rift.lua): a rift tears open down the bag's middle, tendrils reaching
--     out of it and runes whispering out, and the bag is pulled out of the tear in strips as it shows. Closing, the bag
--     breaks into pieces as a black hole opens at its middle, its disk spinning, and they spiral in, stretched as they
--     fall; the hole collapses with a flash of starlight.
--   Display text in Uncial Antiqua (fonts/voidelf, Astigmatic, SIL Open Font License; Latin alphabets only, so other
--     locales draw the client's font); text a pale lavender, its accents void violet, every line with a dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_voidelf.py's; ornaments are drawn for a bag whose inner side is on the left
-- (the backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "VoidElf\\"
local FONTS = ns.FONTS .. "voidelf\\"
-- The locales whose alphabets Uncial Antiqua covers (Latin: basic, Latin-1, nearly all of Latin Extended-A).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in Uncial Antiqua: its size, colour and shadow.
local function uncial(size, color, shadow)
  return { File = FONTS .. "UncialAntiqua-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (void violet, indigo or crimson, rimmed in silver), in three pieces whatever its width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- The void, tiled at its own size, for every surface.
local function void()
  return { Texture = "VoidElfBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

ns.RegisterNextTheme({
  Name = "RacesVoidElf",
  DisplayName = "Races - Void Elf",
  Description = "The ren'dorei of the Telogrus Rift: it tears out of a void rift with whispering tendrils, and a "
    .. "black hole swallows it.",

  Palette = {
    Body = { 0.06, 0.05, 0.1, 1 },
    Stone = { 0.06, 0.05, 0.1, 1 },
    StoneLight = { 0.12, 0.1, 0.19, 1 },
    StoneShade = { 0.03, 0.025, 0.06, 1 },
    -- A violet light over the top of the body, blended.
    Wash = { 0.4, 0.2, 0.7, 0.18 },
    Feather = { 0.03, 0.02, 0.07, 0.9 },
    -- Void violet where Default is gold; starlight where it is lavender; silver.
    Gold = { 0.78, 0.6, 1, 1 },
    GoldLight = { 0.9, 0.8, 1, 1 },
    Violet = { 0.62, 0.35, 1, 1 },
    VoidGlow = { 0.7, 0.45, 1, 1 },
    Lavender = { 0.45, 0.85, 0.95, 1 },
    Starlight = { 0.55, 0.9, 1, 1 },
    Silver = { 0.75, 0.74, 0.85, 1 },
    SilverDark = { 0.4, 0.38, 0.5, 1 },
    Brass = { 0.4, 0.38, 0.5, 1 },
    Text = { 0.9, 0.88, 1, 1 },
    TextSoft = { 0.78, 0.75, 0.9, 1 },
    Muted = { 0.58, 0.55, 0.72, 1 },
    Alarm = { 1, 0.45, 0.65, 1 },
    SearchHint = { 0.62, 0.6, 0.82, 1 },
    Shadow = { 0.01, 0, 0.03, 0.9 },
    Tab = { 0.07, 0.06, 0.13, 0.95 },
    TabSelected = { 0.25, 0.12, 0.4, 0.97 },
    Card = { 0.07, 0.06, 0.12, 0.98 },
    Scrim = { 0.02, 0.01, 0.05, 0.5 },
    SearchFill = { 0.04, 0.035, 0.08, 0.95 },
    SearchFillFocus = { 0.08, 0.06, 0.14, 0.97 },
    ButtonIcon = { 0.9, 0.88, 1, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 0.9, 0.8, 1, 1 },
    Warbank = { 0.2, 0.5, 0.7, 1 },
    WarbankWash = { 0.1, 0.3, 0.5, 0.18 },
    Guild = { 0.22, 0.5, 0.32, 1 },
    GuildWash = { 0.1, 0.32, 0.2, 0.18 },
    ControlFill = { 0.04, 0.035, 0.08, 1 },
    ControlHover = { 0.08, 0.065, 0.14, 1 },
    ControlPressed = { 0.03, 0.025, 0.06, 1 },
    Track = { 0.2, 0.18, 0.3, 1 },
    Danger = { 0.75, 0.2, 0.42, 1 },
    Crimson = { 0.75, 0.2, 0.42, 1 },
    Emerald = { 0.2, 0.55, 0.4, 1 },
    Sidebar = { 0.9, 0.88, 1, 0.04 },
    Gain = { 0.55, 0.9, 0.7, 1 },
    Capped = { 1, 0.45, 0.65, 1 },
    Unaffordable = { 1, 0.45, 0.65, 1 },
  },

  Textures = {
    VoidElfBody = ART .. "body.png",
    VoidElfFiligree = ART .. "filigree.png",
    VoidElfArch = ART .. "arch.png",
    VoidElfTrim = ART .. "trim.png",
    VoidElfCrest = ART .. "crest.png",
    VoidElfGlow = ART .. "glow.png",
    VoidElfCurl = ART .. "curl.png",
    VoidElfSwirl = ART .. "swirl.png",
    VoidElfCornerTL = ART .. "corner_tl.png",
    VoidElfCornerTR = ART .. "corner_tr.png",
    VoidElfCornerBL = ART .. "corner_bl.png",
    VoidElfCornerBR = ART .. "corner_br.png",
    VoidElfTab = ART .. "tab.png",
    VoidElfTabSelected = ART .. "tab_selected.png",
    VoidElfButton = ART .. "button.png",
    VoidElfButtonPlain = ART .. "button_plain.png",
    VoidElfButtonDanger = ART .. "button_danger.png",
    VoidElfMote = ART .. "mote.png",
    -- The rift's art (opening and closing).
    VoidElfRift = ART .. "rift.png",
    VoidElfTendril = ART .. "tendril.png",
    VoidElfRunes = ART .. "runes.png",
    VoidElfHole = ART .. "hole.png",
    VoidElfDisk = ART .. "disk.png",
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = uncial(23, "Text"),
    Section = uncial(15, "Text"),
    SectionRecent = uncial(15, "Gold"),
    SectionFree = uncial(14, "Muted"),
    Count = { Color = "Muted" },
    Tab = uncial(12, "Text"),
    TabSelected = uncial(12, "GoldLight"),
    Footer = { Color = "TextSoft" },
    Empty = uncial(19, "Muted"),
    DragHint = { Color = "Text", Shadow = DARK_SHADOW },
    ConfirmTitle = uncial(19, "Gold"),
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
    DialogTitle = uncial(19, "Gold"),
    DialogText = { Color = "TextSoft" },
    TopTab = uncial(13, "Muted", false),
    TopTabHover = uncial(13, "TextSoft", false),
    TopTabSelected = uncial(13, "Gold", false),
    SettingsBrand = uncial(23, "Text"),
    SettingsNavGroup = uncial(11, "Gold", false),
    SettingsNav = { Color = "TextSoft" },
    SettingsNavHover = { Color = "Text" },
    SettingsNavSelected = { Color = "Text" },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = uncial(26, "Text"),
    SettingsDescription = { Color = "TextSoft" },
    SettingsSection = uncial(12, "Gold", false),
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
    -- The title starts past the crest (a full bag) and the corner filigree (a small one).
    TitleInset = 16,
  },

  Motion = {
    -- The rift overlays the panel, so the plain slide under it is quick; sections drift into place softly.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.4, Stagger = 0.04 },
    Ease = { Cascade = "outCubic" },
    Rise = 8,
  },

  Panel = {
    Fill = void(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "BLEND" },
    Edge = false,
    DropGlow = { Color = "Violet", Alpha = 0.18, BlendMode = "ADD" },
    Ornaments = {
      -- A full bag: the silver rail down its inner side over its edge, the elven arches inside its top, the rune band
      -- along its bottom; by the title the ren'dorei crest, its violet light breathing.
      { Texture = "VoidElfFiligree", Point = "INNER", Width = 24, Tile = 192, X = -12, SubLevel = 2, Sizes = "Full" },
      { Texture = "VoidElfArch", Point = "TOP", Height = 24, Tile = 96, SubLevel = 1, Sizes = "Full" },
      { Texture = "VoidElfTrim", Point = "BOTTOM", Height = 10, Tile = 80, SubLevel = 1, Sizes = "Full" },
      { Texture = "VoidElfGlow", Point = "TOPINNER", Width = 150, Height = 150, X = -75, Y = -43, Color = "Violet",
        BlendMode = "ADD", SubLevel = 3, Sizes = "Full", Motion = { Pulse = { 0.16, 0.45 }, Period = 4.5 } },
      { Texture = "VoidElfCrest", Point = "TOPINNER", Width = 56, Height = 56, X = -28, Y = 4, SubLevel = 5,
        Sizes = "Full" },
      -- In the feather: a small rift turning slowly in a violet glow, and two void tentacles swaying at the bottom.
      { Texture = "VoidElfGlow", Point = "TOPINNER", Width = 120, Height = 120, X = -108, Y = 14, Color = "Violet",
        Alpha = 0.5, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 6, Sizes = "Full",
        Motion = { Pulse = { 0.3, 0.6 }, Period = 6 } },
      { Texture = "VoidElfSwirl", Point = "TOPINNER", Width = 72, Height = 72, X = -84, Y = 38, Color = "VoidGlow",
        BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 7, Sizes = "Full", Motion = { Spin = -1, Period = 16 } },
      { Texture = "VoidElfCurl", Point = "BOTTOMINNER", Width = 40, Height = 160, X = -72, Layer = "ARTWORK",
        SubLevel = 1, Sizes = "Full", Motion = { Sway = 5, Period = 5.5, Origin = "BOTTOM" } },
      { Texture = "VoidElfCurl", Point = "BOTTOMINNER", Width = 30, Height = 112, X = -40, Layer = "ARTWORK",
        SubLevel = 2, Sizes = "Full", Motion = { Sway = 7, Period = 4.2, Origin = "BOTTOM", Delay = 1.6 } },
      -- A small bag: the rail down both sides, the arches along its top, the band along its bottom, silver filigree at
      -- each corner (each drawn for its own corner, lit from the top left).
      { Texture = "VoidElfFiligree", Point = "INNER", Width = 24, Tile = 192, X = -12, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "VoidElfFiligree", Point = "OUTER", Width = 24, Tile = 192, X = -12, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "VoidElfArch", Point = "TOP", Height = 24, Tile = 96, Y = -6, Start = 20, End = 20, SubLevel = 1,
        Sizes = "Small" },
      { Texture = "VoidElfTrim", Point = "BOTTOM", Height = 10, Tile = 80, Y = 4, Start = 20, End = 20, SubLevel = 1,
        Sizes = "Small" },
      { Texture = "VoidElfCornerTL", Point = "TOPINNER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "VoidElfCornerTR", Point = "TOPOUTER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "VoidElfCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "VoidElfCornerBR", Point = "BOTTOMOUTER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
    },
    -- Torn out of a void rift as it opens, swallowed by a black hole as it closes (this addon's Rift,
    -- themes/next/Rift.lua). Opening: a rift tears open down the bag's middle by 0.18, 85% of its height; ten tendrils
    -- reach out of it from 0.04, curling and waving; fourteen runes whisper out of it up to 0.55, each for 0.45; the bag
    -- is pulled out of the tear in twelve strips from 0.18, the middle first, the last out by 0.62; the bag shows from
    -- 0.5 to 0.85 (a bank waits a second for its panel to have shown) as the tendrils and rift fade by 0.86 and the
    -- strips by 0.92.
    -- Closing: the bag breaks into pieces of its own void as it fades and hides at 0.3; a black hole opens at its middle,
    -- its disk spinning; from 0.14 the pieces spiral in, the nearest first, stretched as they fall, the last by 1.2; the
    -- hole collapses by 1.28 with a flash of starlight, gone by 1.52.
    Rift = {
      Open = {
        Reveal = { 0.5, 0.85 },
        Rift = { Texture = "VoidElfRift", Color = "White", BlendMode = "BLEND", Width = 70, Height = 0.85,
          Tear = { 0, 0.18 }, Light = { 0, 0.06, 0.6, 0.86 } },
        Strips = { Texture = "VoidElfBody", Color = "White", Count = 12, Tile = 256, Unfurl = { 0.18, 0.62 },
          Stagger = 0.16, Away = { 0.68, 0.92 } },
        Tendrils = { Texture = "VoidElfTendril", Color = "VoidGlow", Count = 10, Length = { 110, 210 }, Width = 22,
          Segments = 8, Born = { 0.04, 0.26 }, Grow = 0.3, Curl = 70, Wave = 18, Speed = 1.4, Away = { 0.55, 0.86 } },
        Whispers = { Texture = "VoidElfRunes", Frames = 4, Colors = { "Violet", "Starlight" }, Alpha = 0.9,
          BlendMode = "ADD", Count = 14, Size = { 18, 28 }, Born = { 0.05, 0.55 }, Life = 0.45, Drift = 80 },
      },
      Close = {
        Hide = 0.3,
        Vanish = { 0.12, 0.28 },
        Pieces = { Texture = "VoidElfBody", Color = "White", BlendMode = "BLEND", Cells = 64, Jitter = 0.3, Tile = 256,
          In = { 0.04, 0.12 }, Pull = { 0.14, 1.2 }, Stagger = 0.42, Swirl = 600, Stretch = 2.5 },
        Hole = { Texture = "VoidElfHole", Color = "White", BlendMode = "BLEND", Size = 110,
          Light = { 0, 0.2, 1.05, 1.28 } },
        Disk = { Texture = "VoidElfDisk", Color = "Violet", BlendMode = "ADD", Size = 320, Spin = -230,
          Light = { 0.04, 0.3, 1.0, 1.26 } },
        Flash = { Texture = "VoidElfGlow", Color = "Starlight", BlendMode = "ADD", At = 1.22, Size = 280, Time = 0.3 },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "Violet", Alpha = 0.25, X = 24, Y = 14, BlendMode = "ADD" },
    -- A fine silver line out of the window, and a star gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Silver", BlendMode = "BLEND",
      Glow = { { 0, 0.9 }, { 2, 0.25 }, { -2, 0.25 } } },
    Spark = { Texture = "VoidElfMote", Size = 24, Growth = 14, Color = "Starlight", BlendMode = "ADD" },
    Cloud = false,
    Buttons = { Color = "Text", HoverColor = "GoldLight", ArtColor = "Art", ArtHoverColor = "White" },
  },

  Search = {
    Edge = { Color = "Silver", Size = 1, Idle = 0.35, Hover = 0.6, Focus = 0.9 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "GoldLight" },
  },

  Sections = {
    Line = { Color = "Violet", From = 0.5, To = 0, Size = 1 },
    Highlight = { Color = "Violet", From = 0.08, To = 0 },
  },

  Tabs = {
    Fill = { Texture = "VoidElfTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "VoidElfTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Violet", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Violet", Inner = 0.1, Outer = 0.5, Size = 1 },
  },

  -- Stars of void light and starlight.
  Sparkles = {
    Texture = "VoidElfMote",
    BlendMode = "ADD",
    Colors = { "Violet", "Starlight", "Silver" },
    TwinkleSpeed = 5,
    TwinkleDepth = 0.5,
    Shrink = 0.25,
  },

  Chain = { Color = "Silver", BeadColor = "Starlight", KnotColor = "Violet" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.4 } },

  Dock = {
    Card = void(),
    Glow = { Color = "Violet" },
  },

  Currency = {
    Bar = { Track = { Color = "Text", Alpha = 0.15 }, Fill = { Color = "Violet", Alpha = 0.85 },
      Capped = { Color = "Crimson" } },
    Hover = { Color = "Text", Alpha = 0.06 },
    Drop = { Color = "Gold", Alpha = 0.4 },
    Slot = { Color = "Text" },
    Tracker = {
      Fill = void(),
      Edge = { Color = "Silver", Alpha = 0.45 },
    },
  },

  Settings = {
    Fill = void(),
    Wash = false,
    Edge = { Color = "Silver", Alpha = 0.45 },
    Sidebar = { Fill = { Color = "Text", Alpha = 0.04 }, Line = { Color = "Violet", Alpha = 0.4 } },
    Brand = { IconColor = "Gold", Line = { Color = "Violet", Alpha = 0.5 } },
    Search = { IconColor = "Text" },
    Back = { IconColor = "Text" },
    Nav = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "Violet", Alpha = 0.16 },
      HoverFill = { Color = "Text", Alpha = 0.05 },
    },
    Header = { Close = { Color = "Text", HoverColor = "GoldLight" } },
    Content = {
      Card = { Color = "Text", Alpha = 0.035 },
      Divider = { Color = "Text", Alpha = 0.13 },
      Hover = { Color = "Text", Alpha = 0.05 },
    },
    Footer = { Line = { Color = "Violet", Alpha = 0.4 } },
    Cards = {
      Fill = { Color = "Text", Alpha = 0.035 }, HoverFill = { Color = "Text", Alpha = 0.08 },
      Edge = { Color = "Text", Alpha = 0.26 }, SelectedEdge = { Color = "Gold", Alpha = 0.9 },
    },
    Categories = {
      Indicator = { Color = "Gold" },
      SelectedFill = { Color = "Violet", Alpha = 0.16 },
      HoverFill = { Color = "Text", Alpha = 0.05 },
    },
    BagCategories = {
      Fill = { Color = "Text", Alpha = 0.035 },
      HoverFill = { Color = "Text", Alpha = 0.05 },
    },
  },

  Controls = {
    ScrollBar = {
      Track = { Color = "Text", Alpha = 0.07 }, Thumb = { Color = "Violet", Alpha = 0.5 },
      ThumbHover = { Color = "Gold", Alpha = 0.75 }, ThumbDrag = { Color = "GoldLight", Alpha = 0.9 },
    },
    Toggle = {
      On = { Color = "Violet", Alpha = 0.9 }, Edge = { Color = "Silver", Alpha = 0.4 },
      Knob = { Color = "Text" }, KnobOn = { Color = "Starlight" }, Hover = { Color = "Text", Alpha = 0.06 },
    },
    Button = {
      Plain = {
        Fill = plate("VoidElfButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plate("VoidElfButtonPlain", "White"),
        PressedFill = plate("VoidElfButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("VoidElfButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plate("VoidElfButton", "White"),
        PressedFill = plate("VoidElfButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("VoidElfButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plate("VoidElfButtonDanger", "White"),
        PressedFill = plate("VoidElfButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "SilverDark" } },
    Slider = { Fill = { Color = "Violet" }, Thumb = { Color = "Gold" }, ThumbHover = { Color = "GoldLight" } },
    Dropdown = { Edge = { Color = "SilverDark" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = void(),
      Edge = { Color = "Silver", Alpha = 0.45 },
      HoverFill = { Color = "Violet", Alpha = 0.16 },
      Check = { Color = "Gold" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Gold" }, Line = { Color = "Violet", Alpha = 0.35 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "Violet", Alpha = 0.14 },
    },
    Dialog = {
      Card = void(),
      Edge = { Color = "Silver", Alpha = 0.45 },
    },
  },

  Vendor = {
    Highlight = { 0.62, 0.35, 1, 0.1 },
    CardFill = { 0.9, 0.88, 1, 0.035 },
    CardHover = { 0.9, 0.88, 1, 0.07 },
  },

  -- Item buttons in dark niches in the void: the icon cropped, a silver edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.02, 0.015, 0.05, 0.92 }, BorderColor = { 0.4, 0.38, 0.5, 0.85 }, EdgeSize = 1 },
    Highlight = { Color = { 0.78, 0.6, 1, 0.2 } },
    Pushed = { Color = { 0.78, 0.6, 1, 0.3 } },
  },
})
