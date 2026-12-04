local _, ns = ...

-- Races - Undead, for BetterBags Next: the Forsaken's Undercity under Lordaeron, "rivers of poisonous sludge flow through
-- all avenues", "the green liquid", "the ancient crypts and catacombs of Lordaeron's royalty", a throne room whose "floor
-- is littered with dead rose petals"; the Forsaken "prescribed to stick to black, gray, and dark purple colors", raised
-- from "the graveyards and crypts of Tirisfal Glades", where "mists constantly waft through the trees" and the ground is
-- "tinted a blighted green"; "giant cauldrons filled with the vile toxins and poisons of the Scourge" (warcraft.wiki.gg:
-- Undercity, Forsaken, Ruins of Lordaeron, Tirisfal Glades, Plague cauldron). The pages name no emblem shape, no gothic
-- style, no stone colour and no colour for the plague: the palette (black, grey and dark purple from the wiki; the
-- sludge's green), the pointed-arch tracery and the emblem are this theme's own design, and no Forsaken crest or game art
-- is copied.
--   At rest: a body of weathered violet-grey ashlar (damp moss stains, hairline cracks), dark so text reads; a frame of
--     gothic stone: down the inner side a pilaster with a channel of glowing green slime between two bronze ribs and
--     pointed-arch windows toward the feather, along the top a cornice of blind pointed arches under a bronze rail with
--     crocketed pinnacles (a few ruined), along the bottom a cracked sill over a line of slime; solid stone caps on the
--     corners, each with a bronze finial and a small skull. By the title the theme's own emblem: a cracked skull in a
--     bronze lancet frame, its eyes burning green, a plague light pulsing behind it. In the feather an iron plague
--     cauldron, its brew bubbling and fuming; an iron gothic lantern swaying on its chain with a green flame; a leaning
--     gravestone at the foot; green plague motes and dead rose petals drift down the feather and faintly behind the
--     items. Tabs of dark stone with a pointed-arch end, the chosen one rimmed in bronze with a slime line; buttons of
--     stone and bronze (rust for danger).
--   Opening and closing (this addon's ns.Grave, Grave.lua): the bag rises out of a grave in green plague mist, soil
--     bursting up round it and ghostly wisps curling off its top; closing, it rots away, crumbling cell by cell into a pile
--     of bones and dust that sinks into the ground.
--   Display text in UnifrakturCook (titles; Jacques Mach Wust and Peter Wiegel) and Alegreya SC Bold (sections, tabs;
--     Juan Pablo del Peral, Huerta Tipografica), fonts/undead, both SIL Open Font License, Latin alphabets only, so
--     other locales draw the client's font; text a bone ivory, every line with a dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_undead.py's; ornaments are drawn for a bag whose inner side is on the left (the
-- backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "Undead\\"
local FONTS = ns.FONTS .. "undead\\"
-- The locales whose alphabets UnifrakturCook and Alegreya SC Bold cover (Latin).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in UnifrakturCook (blackletter, for large text) or Alegreya SC Bold (readable small capitals, for smaller text).
local function titled(size, color, shadow)
  return { File = FONTS .. "UnifrakturCook-Bold.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

local function cut(size, color, shadow)
  return { File = FONTS .. "AlegreyaSC-Bold.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (stone and bronze, stone, rust), in three pieces whatever its width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- Weathered violet-grey ashlar, tiled at its own size, for every surface.
local function ashlar()
  return { Texture = "UndeadBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

ns.RegisterNextTheme({
  Name = "RacesUndead",
  DisplayName = "Races - Undead",
  Description = "The Undercity's gothic stone, bronze and plague slime: it rises out of a grave in green mist and "
    .. "rots away into a pile of bones.",

  Palette = {
    Body = { 0.16, 0.14, 0.17, 1 },
    Stone = { 0.16, 0.14, 0.17, 1 },
    StoneLight = { 0.36, 0.33, 0.4, 1 },
    StoneShade = { 0.05, 0.04, 0.06, 1 },
    -- A sickly green light over the top of the body, blended.
    Wash = { 0.4, 0.9, 0.3, 0.05 },
    Feather = { 0.05, 0.04, 0.06, 0.9 },
    -- Tarnished bronze where Default is gold, bone where it is lavender; the plague's green, plum, rust, mist and ash.
    Gold = { 0.74, 0.6, 0.33, 1 },
    GoldLight = { 0.92, 0.8, 0.52, 1 },
    Lavender = { 0.86, 0.82, 0.7, 1 },
    Bone = { 0.86, 0.82, 0.7, 1 },
    Tarnish = { 0.62, 0.5, 0.28, 1 },
    Plague = { 0.48, 0.86, 0.3, 1 },
    PlagueLight = { 0.74, 1, 0.55, 1 },
    PlagueDeep = { 0.18, 0.42, 0.12, 1 },
    Plum = { 0.3, 0.16, 0.3, 1 },
    Rust = { 0.45, 0.22, 0.14, 1 },
    Iron = { 0.46, 0.43, 0.5, 1 },
    IronLight = { 0.7, 0.67, 0.74, 1 },
    Ash = { 0.6, 0.58, 0.62, 1 },
    -- What the rot darkens the stone toward as the bag closes (Panel.Grave.Close.Rot.Tint).
    Rot = { 0.62, 0.74, 0.42, 1 },
    Mist = { 0.62, 0.9, 0.5, 1 },
    Dust = { 0.5, 0.44, 0.4, 1 },
    Text = { 0.9, 0.86, 0.74, 1 },
    TextSoft = { 0.8, 0.76, 0.66, 1 },
    Muted = { 0.62, 0.58, 0.58, 1 },
    Alarm = { 1, 0.55, 0.4, 1 },
    SearchHint = { 0.7, 0.66, 0.62, 1 },
    Shadow = { 0.015, 0.01, 0.025, 0.9 },
    Tab = { 0.16, 0.14, 0.17, 0.95 },
    TabSelected = { 0.2, 0.3, 0.18, 0.97 },
    Card = { 0.16, 0.14, 0.17, 0.98 },
    Scrim = { 0.03, 0.02, 0.04, 0.5 },
    SearchFill = { 0.07, 0.06, 0.08, 0.95 },
    SearchFillFocus = { 0.1, 0.09, 0.12, 0.97 },
    ButtonIcon = { 0.9, 0.86, 0.74, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 0.92, 0.8, 0.52, 1 },
    Warbank = { 0.45, 0.72, 1, 1 },
    WarbankWash = { 0.15, 0.3, 0.55, 0.18 },
    Guild = { 0.6, 0.9, 0.4, 1 },
    GuildWash = { 0.18, 0.4, 0.15, 0.18 },
    ControlFill = { 0.07, 0.06, 0.08, 1 },
    ControlHover = { 0.11, 0.1, 0.13, 1 },
    ControlPressed = { 0.04, 0.035, 0.05, 1 },
    Track = { 0.32, 0.29, 0.36, 1 },
    Danger = { 0.78, 0.3, 0.2, 1 },
    Emerald = { 0.6, 0.9, 0.4, 1 },
    Sidebar = { 0.9, 0.86, 0.74, 0.04 },
    Gain = { 0.62, 0.92, 0.5, 1 },
    Capped = { 1, 0.55, 0.4, 1 },
    Unaffordable = { 1, 0.55, 0.4, 1 },
  },

  Textures = {
    UndeadBody = ART .. "body.png",
    UndeadFrame = ART .. "frame.png",
    UndeadFrameOuter = ART .. "frame_outer.png",
    UndeadTop = ART .. "top.png",
    UndeadBase = ART .. "base.png",
    UndeadCrest = ART .. "crest.png",
    UndeadGlow = ART .. "glow.png",
    UndeadCauldron = ART .. "cauldron.png",
    UndeadBrew = ART .. "brew.png",
    UndeadLantern = ART .. "lantern.png",
    UndeadTombstone = ART .. "tombstone.png",
    UndeadPetal = ART .. "petal.png",
    UndeadEmber = ART .. "ember.png",
    UndeadMote = ART .. "mote.png",
    UndeadGlint = ART .. "glint.png",
    UndeadCornerTL = ART .. "corner_tl.png",
    UndeadCornerTR = ART .. "corner_tr.png",
    UndeadCornerBL = ART .. "corner_bl.png",
    UndeadCornerBR = ART .. "corner_br.png",
    UndeadTab = ART .. "tab.png",
    UndeadTabSelected = ART .. "tab_selected.png",
    UndeadButton = ART .. "button.png",
    UndeadButtonPlain = ART .. "button_plain.png",
    UndeadButtonDanger = ART .. "button_danger.png",
    UndeadEdge = ART .. "edge.png",
    UndeadLine = ART .. "line.png",
    -- The grave engine's art (opening and closing).
    UndeadGround = ART .. "ground.png",
    UndeadMist = ART .. "mist.png",
    UndeadWisp = ART .. "wisp.png",
    UndeadSoil = ART .. "soil.png",
    UndeadBones = ART .. "bones.png",
    UndeadDust = ART .. "dust.png",
    UndeadRot = ART .. "rot.png",
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = titled(29, "Text"),
    Section = cut(15, "Text"),
    SectionRecent = cut(15, "Gold"),
    SectionFree = cut(14, "Muted"),
    Count = { Color = "Muted" },
    Tab = cut(13, "Text"),
    TabSelected = cut(13, "PlagueLight"),
    Footer = { Color = "TextSoft" },
    Empty = titled(23, "Muted"),
    DragHint = { Color = "Text", Shadow = DARK_SHADOW },
    ConfirmTitle = titled(23, "Gold"),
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
    LinkHover = { Color = "PlagueLight" },
    MenuItem = { Color = "Text" },
    MenuItemSelected = { Color = "Gold" },
    DialogTitle = titled(23, "Gold"),
    DialogText = { Color = "TextSoft" },
    TopTab = cut(14, "Muted", false),
    TopTabHover = cut(14, "TextSoft", false),
    TopTabSelected = cut(14, "Gold", false),
    SettingsBrand = titled(29, "Text"),
    SettingsNavGroup = cut(13, "Gold", false),
    SettingsNav = { Color = "TextSoft" },
    SettingsNavHover = { Color = "Text" },
    SettingsNavSelected = { Color = "Text" },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = titled(32, "Text"),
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
    -- The grave's mist overlays the panel, so the plain slide under it is quick; sections settle into place hard.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.36, Stagger = 0.035 },
    Ease = { Cascade = "outCubic" },
    Rise = 10,
  },

  Panel = {
    Fill = ashlar(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "BLEND" },
    Edge = false,
    DropGlow = { Color = "Plague", Alpha = 0.16, BlendMode = "ADD" },
    Ornaments = {
      -- A full bag: the stone pilaster down its inner side over its edge, the arcaded cornice inside its top, the cracked
      -- sill along its bottom; by the title the skull emblem, a plague light pulsing behind it.
      { Texture = "UndeadFrame", Point = "INNER", Width = 32, Tile = 128, X = -16, SubLevel = 2, Sizes = "Full" },
      { Texture = "UndeadTop", Point = "TOP", Height = 32, Tile = 128, SubLevel = 3, Sizes = "Full" },
      { Texture = "UndeadBase", Point = "BOTTOM", Height = 16, Tile = 128, SubLevel = 3, Sizes = "Full" },
      { Texture = "UndeadGlow", Point = "TOPINNER", Width = 150, Height = 150, X = -75, Y = -43, Color = "Plague",
        BlendMode = "ADD", SubLevel = 4, Sizes = "Full", Motion = { Pulse = { 0.14, 0.36 }, Period = 3 } },
      { Texture = "UndeadCrest", Point = "TOPINNER", Width = 60, Height = 60, X = -30, Y = 2, SubLevel = 6,
        Sizes = "Full" },
      -- In the feather: a gothic lantern swaying on its chain near the top, a plague cauldron fuming, a leaning gravestone
      -- at the foot.
      { Texture = "UndeadGlow", Point = "TOPINNER", Width = 90, Height = 90, X = -118, Y = 76, Color = "Plague",
        Alpha = 0.4, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full",
        Motion = { Pulse = { 0.25, 0.5 }, Period = 2.2 } },
      { Texture = "UndeadLantern", Point = "TOPINNER", Width = 56, Height = 56, X = -102, Y = 58, Layer = "BACKGROUND",
        SubLevel = 6, Sizes = "Full", Motion = { Sway = 5, Origin = "TOP", Period = 3.4 } },
      { Texture = "UndeadGlow", Point = "TOPINNER", Width = 120, Height = 120, X = -134, Y = 160, Color = "Plague",
        Alpha = 0.4, BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full",
        Motion = { Pulse = { 0.25, 0.55 }, Period = 1.9 } },
      { Texture = "UndeadCauldron", Point = "TOPINNER", Width = 72, Height = 72, X = -110, Y = 178,
        Layer = "BACKGROUND", SubLevel = 6, Sizes = "Full" },
      { Texture = "UndeadBrew", Point = "TOPINNER", Width = 72, Height = 72, X = -110, Y = 178, Layer = "BACKGROUND",
        SubLevel = 7, Sizes = "Full", Motion = { Flicker = { Low = 0.6, Speed = 6 } } },
      { Texture = "UndeadTombstone", Point = "BOTTOMINNER", Width = 64, Height = 64, X = -104, Y = -6,
        Layer = "ARTWORK", SubLevel = 1, Sizes = "Full" },
      -- A stone cap where the pilaster meets the bottom sill.
      { Texture = "UndeadCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Full" },
      -- A small bag: the pilaster down both sides (the outer side its own art, lit from the top left), the cornice along
      -- its top, the sill along its bottom, a solid stone cap at each corner over the joints.
      { Texture = "UndeadFrame", Point = "INNER", Width = 32, Tile = 128, X = -16, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "UndeadFrameOuter", Point = "OUTER", Width = 32, Tile = 128, X = -16, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "UndeadTop", Point = "TOP", Height = 32, Tile = 128, Y = -8, Start = 20, End = 20, SubLevel = 3,
        Sizes = "Small" },
      { Texture = "UndeadBase", Point = "BOTTOM", Height = 16, Tile = 128, Y = 4, Start = 20, End = 20,
        SubLevel = 3, Sizes = "Small" },
      { Texture = "UndeadCornerTL", Point = "TOPINNER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "UndeadCornerTR", Point = "TOPOUTER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "UndeadCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
      { Texture = "UndeadCornerBR", Point = "BOTTOMOUTER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 4,
        Sizes = "Small" },
    },
    -- Plague motes and dead rose petals drifting down the feather, out into the world, and a few behind the items, a
    -- gust now and then (BetterBags' NextSnow). Appearance > Animation > Snow, Leaves and Stars turns them off.
    Snow = {
      Flakes = {
        { Where = "Feather", Texture = "UndeadMote", Count = 12, Size = { 3, 7 }, Fall = { 8, 18 }, Drift = 8,
          Wobble = { 6, 0.4 }, Alpha = { 0.35, 0.75 }, Colors = { "Plague", "PlagueLight", "Mist" }, BlendMode = "ADD" },
        { Where = "Feather", Texture = "UndeadPetal", Count = 6, Size = { 10, 16 }, Fall = { 14, 26 }, Drift = 12,
          Wobble = { 10, 0.5 }, Alpha = { 0.55, 0.9 }, Colors = { "White" }, BlendMode = "BLEND" },
        { Where = "Body", Texture = "UndeadMote", Count = 5, Size = { 3, 5 }, Fall = { 6, 12 }, Drift = 5,
          Wobble = { 5, 0.3 }, Alpha = { 0.1, 0.22 }, Colors = { "Plague", "Mist" }, BlendMode = "ADD" },
        { Where = "Body", Texture = "UndeadPetal", Count = 2, Size = { 9, 13 }, Fall = { 8, 14 }, Drift = 6,
          Wobble = { 6, 0.3 }, Alpha = { 0.12, 0.25 }, Colors = { "White" }, BlendMode = "BLEND" },
      },
      Gusts = { Every = 18, Time = 2.2, Strength = 50 },
    },
    -- Risen out of a grave in green plague mist, rotted away into a pile of bones and dust that sinks into the ground
    -- (this addon's Grave, themes/next/Grave.lua). Opening: a band of grave earth along its bottom (in by 0.06); from 0.04
    -- to 0.62 the bag's stone rises out of it, cut at the ground, lurching twice, leaning 4 and righting itself,
    -- wobbling 6 across; clods of soil burst up where it breaks through, green plague mist rolls out along the ground and
    -- rises round it, ghostly wisps curl off its top. It shows under the stone from 0.66 to 0.86 (a bank waits a second
    -- for its panel to have shown), the stone and earth going by 0.95, the mist lingering. Closing: the bag fades from
    -- 0.08 to 0.2 under its own stone; rot creeps over it (0.05 to 0.62) from the top and the edges in, cell by cell
    -- (about 56 across): each turns a sickly green, slumps (the top up to 40), mould stains spreading over it, then
    -- tumbles away, eaten as it falls; bones fall out of it into a heap on the ground, dust puffing where they land;
    -- from 0.85 to 1.25 the heap sinks into the ground as the earth closes over it, a little mist rising.
    Grave = {
      Open = {
        Reveal = { 0.66, 0.86 },
        Away = { 0.86, 0.95 },
        Margin = 40,
        Ground = { Texture = "UndeadGround", Color = "White", Height = 18, In = { 0, 0.06 } },
        Rise = { Time = { 0.04, 0.62 }, Lurch = 2, Tilt = 4, Wobble = 6 },
        Body = { Texture = "UndeadBody", Color = "White", Tile = 256 },
        Soil = { Texture = "UndeadSoil", Colors = { "White" }, Count = 18, Size = { 6, 14 }, Life = 0.5,
          Speed = { 120, 260 }, Gravity = 900, Spin = 360 },
        Mist = { Texture = "UndeadMist", Colors = { "Plague", "PlagueDeep" }, Alpha = 0.55, BlendMode = "ADD", Count = 26,
          Size = { 80, 160 }, Life = { 0.6, 1.1 }, Rise = 80, Drift = 60, Growth = 1.6 },
        Wisps = { Texture = "UndeadWisp", Color = "Plague", Alpha = 0.8, BlendMode = "ADD", Count = 6, Size = { 30, 60 },
          Life = 0.7, Rise = 120, Sway = 14 },
      },
      Close = {
        Hide = 0.22,
        Vanish = { 0.08, 0.2 },
        Margin = 40,
        Rot = { Texture = "UndeadBody", Color = "White", Tile = 256, In = { 0.02, 0.08 }, Cell = 56,
          Spread = { 0.05, 0.62 }, Tint = "Rot", Sag = 40, Stain = { Texture = "UndeadRot", Color = "White", Alpha = 0.85,
          Count = 18, Size = { 50, 110 } } },
        Crumble = { Fall = 90, Gravity = 1800, Spin = 420, Life = 0.35 },
        Bones = { Texture = "UndeadBones", Frames = 4, Colors = { "White" }, Count = 28, Size = { 26, 50 },
          Gravity = 1400, Bounce = 0.25 },
        Dust = { Texture = "UndeadDust", Colors = { "Ash" }, Alpha = 0.8, Count = 34, Size = { 28, 60 }, Life = 0.6,
          Rise = 30, Drift = 20 },
        Sink = { Time = { 0.85, 1.25 }, Ground = { Texture = "UndeadGround", Color = "White", Height = 18 } },
        Mist = { Texture = "UndeadMist", Colors = { "Plague" }, Alpha = 0.5, BlendMode = "ADD", Count = 14,
          Size = { 60, 110 }, Life = { 0.4, 0.7 }, Rise = 50, Drift = 30, Growth = 1.5 },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "Plague", Alpha = 0.16, X = 24, Y = 14, BlendMode = "ADD" },
    -- A thin bronze line out of the window, and a glint gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Gold", BlendMode = "BLEND",
      Glow = { { 0, 0.9 }, { 2, 0.25 }, { -2, 0.25 } } },
    Spark = { Texture = "UndeadGlint", Size = 22, Growth = 8, Color = "PlagueLight", BlendMode = "ADD" },
    Cloud = false,
    Buttons = { Color = "Text", HoverColor = "PlagueLight", ArtColor = "Art", ArtHoverColor = "White" },
  },

  Search = {
    Edge = { Color = "Gold", Size = 1, Idle = 0.3, Hover = 0.55, Focus = 0.9 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "PlagueLight" },
  },

  Sections = {
    Line = { Color = "Gold", From = 0.5, To = 0, Size = 1 },
    Highlight = { Color = "Plague", From = 0.07, To = 0 },
  },

  Tabs = {
    Fill = { Texture = "UndeadTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "UndeadTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Plague", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Gold", Inner = 0.1, Outer = 0.5, Size = 1 },
  },

  -- Plague light, mist and a little bone white.
  Sparkles = {
    Texture = "UndeadEmber",
    BlendMode = "ADD",
    Colors = { "Plague", "PlagueLight", "Mist", "Bone" },
    TwinkleSpeed = 4,
    TwinkleDepth = 0.5,
    Shrink = 0.3,
  },

  Chain = { Color = "Gold", BeadColor = "GoldLight", KnotColor = "Plague" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.45 } },

  Dock = {
    Card = ashlar(),
    Glow = { Color = "Gold" },
  },

  Currency = {
    Bar = { Track = { Color = "Text", Alpha = 0.15 }, Fill = { Color = "Plague", Alpha = 0.8 },
      Capped = { Color = "Rust" } },
    Hover = { Color = "Text", Alpha = 0.06 },
    Drop = { Color = "Gold", Alpha = 0.4 },
    Slot = { Color = "Text" },
    Tracker = {
      Fill = ashlar(),
      Edge = { Color = "Iron", Alpha = 0.6 },
    },
  },

  Settings = {
    Fill = ashlar(),
    Wash = false,
    Edge = { Color = "Iron", Alpha = 0.6 },
    Sidebar = { Fill = { Color = "Text", Alpha = 0.04 }, Line = { Color = "Iron", Alpha = 0.5 } },
    Brand = { IconColor = "Gold", Line = { Color = "Gold", Alpha = 0.5 } },
    Search = { IconColor = "Text" },
    Back = { IconColor = "Text" },
    Nav = {
      Indicator = { Color = "Plague" },
      SelectedFill = { Color = "PlagueDeep", Alpha = 0.3 },
      HoverFill = { Color = "Text", Alpha = 0.05 },
    },
    Header = { Close = { Color = "Text", HoverColor = "PlagueLight" } },
    Content = {
      Card = { Color = "Text", Alpha = 0.035 },
      Divider = { Color = "Text", Alpha = 0.13 },
      Hover = { Color = "Text", Alpha = 0.05 },
    },
    Footer = { Line = { Color = "Iron", Alpha = 0.5 } },
    Cards = {
      Fill = { Color = "Text", Alpha = 0.035 }, HoverFill = { Color = "Text", Alpha = 0.08 },
      Edge = { Color = "Text", Alpha = 0.26 }, SelectedEdge = { Color = "Plague", Alpha = 0.9 },
    },
    Categories = {
      Indicator = { Color = "Plague" },
      SelectedFill = { Color = "PlagueDeep", Alpha = 0.3 },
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
      ThumbHover = { Color = "IronLight", Alpha = 0.8 }, ThumbDrag = { Color = "Plague", Alpha = 0.9 },
    },
    Toggle = {
      On = { Color = "PlagueDeep", Alpha = 0.95 }, Edge = { Color = "Iron", Alpha = 0.6 },
      Knob = { Color = "Text" }, KnobOn = { Color = "White" }, Hover = { Color = "Text", Alpha = 0.06 },
    },
    Button = {
      Plain = {
        Fill = plate("UndeadButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plate("UndeadButtonPlain", "White"),
        PressedFill = plate("UndeadButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("UndeadButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plate("UndeadButton", "White"),
        PressedFill = plate("UndeadButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("UndeadButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plate("UndeadButtonDanger", "White"),
        PressedFill = plate("UndeadButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "StoneLight" } },
    Slider = { Fill = { Color = "Plague" }, Thumb = { Color = "IronLight" }, ThumbHover = { Color = "White" } },
    Dropdown = { Edge = { Color = "StoneLight" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = ashlar(),
      Edge = { Color = "Iron", Alpha = 0.6 },
      HoverFill = { Color = "PlagueDeep", Alpha = 0.3 },
      Check = { Color = "Plague" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Plague" }, Line = { Color = "Iron", Alpha = 0.5 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "Plague", Alpha = 0.12 },
    },
    Dialog = {
      Card = ashlar(),
      Edge = { Color = "Iron", Alpha = 0.6 },
    },
  },

  Vendor = {
    Highlight = { 0.5, 0.9, 0.3, 0.1 },
    CardFill = { 0.9, 0.86, 0.74, 0.035 },
    CardHover = { 0.9, 0.86, 0.74, 0.07 },
  },

  -- Item buttons set into the stone: the icon cropped, an iron edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.04, 0.03, 0.05, 0.92 }, BorderColor = { 0.5, 0.47, 0.54, 0.85 }, EdgeSize = 1 },
    Highlight = { Color = { 0.5, 0.9, 0.3, 0.18 } },
    Pushed = { Color = { 0.5, 0.9, 0.3, 0.28 } },
  },
})
