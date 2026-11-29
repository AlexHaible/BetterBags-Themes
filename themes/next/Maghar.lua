local _, ns = ...

-- Races - Mag'har Orc, for BetterBags Next: Nagrand at dusk, the uncorrupted Draenor. Per the Warcraft wiki
-- (warcraft.wiki.gg, read 2026-11-20): the Mag'har "retained their natural brown or gray skin color"; "We are Mag'har -
-- brown orcs, as I have heard your kind call us."; a "noble shamanistic tradition cultivating a mighty tribal society
-- that was centered around survival"; "The architecture of the Mag'har seems to be inspired from the orcish buildings
-- from Warcraft: Orcs & Humans."; "Those back on Draenor/Outland never changed their building style." Of Nagrand:
-- "Green and yellow grassy plains, reminding one a bit of Mulgore and/or the Barrens. Pink-channeled sky."; "Land of
-- Winds"; "It is the last remaining unscarred region of Outland."; "Nagrand was covered by snow during Draenor's
-- winters". Of Garadar: "main village of the Mag'har orcs, located in northern Nagrand"; "the large circular hospice
-- that serves as the inn". Of the Frostwolf clan: "Named for their close kinship with Frostfire's native frost wolves";
-- "sought to live in harmony with the land"; "each member had to undertake a solo quest to befriend and bond with a
-- wild frostwolf". Of the Warsong clan: they "wear a necklace of bones of their first kill, inscribed with their
-- personal runes"; "the Warsong roamed the prairies of Nagrand as nomads, rarely staying in the same place for more
-- than a few months."; they "earned their name from their fearsome battle cries and thunderous drum marches." Of the
-- wolf: "Native to Draenor, these wolves are preferred by the Mag'har for their ferocity, loyalty"; they "are befriended,
-- not domesticated, and are a major symbol of the Horde"; "The attire of orc shaman often features wolves, especially
-- headgear in the form of wolf heads." The pages read name no shape for their tents or huts, no material for their
-- buildings (bone, hide, leather, wood, stone), no totems, war paint, clan palette or heritage armor: the bone-and-hide
-- frame, the sinew lacing, the palette, the emblem and both animations are this theme's own. No game crest or art is
-- copied (the emblem is this theme's own drawing: a howling wolf's head over a crescent of two tusks, in a ring of
-- lashed bone), no real people's sacred designs or symbols are copied (the runes are this theme's own simple marks), and
-- there are no hanging banners, cloth, fringe, feathers or skulls.
--   At rest: a body of hide smoked at dusk (a deep plum-umber, a fine leather grain, faint smoke mottling and chalk
--     scuffs), dark enough for pale text; down the inner side a bleached bone pole with faint carved runes, lashed with
--     sinew criss-cross wraps, a small curved tusk bound at each lashing pointing out, a fine sinew cord along the hide's
--     edge; along the top a bone lintel lashed with sinew, a faint ochre painted line along it, a slender row of small
--     bone beads and teeth standing on a cord along its top, glinting frost-blue; along the bottom a bone pole lashed
--     above a strip of wind-bent Nagrand grass; at the corners two bone ends crossing, bound with a sinew knot, each
--     with its own token (tusks, teeth, an ochre bead). By the title the theme's own emblem, a frost-blue spirit glow
--     pulsing behind it. In the feather Nagrand's pink-channelled sky, a small floating island drifting, its thin
--     waterfall glinting; at the foot a spirit wolf (a frost wolf) sitting, looking out, its outline and eye glowing;
--     tall gold-green grass swaying beside it; grass seeds, fluff and a few spirit motes blown down the feather (and a
--     few faintly behind the items) on a strong wind, gusts streaking across. Tabs of smoked hide stitched with sinew,
--     the chosen one painted with an ochre band and chalk, a bone bead at its tip; buttons of ochre-painted hide, plain
--     smoked hide rimmed with bone, and clay red for danger.
--   Opening and closing (this addon's ns.Hunt, Hunt.lua): spirit wolves howl as the window is stretched on a hide frame
--     (bones drop into place round it, sinew knots bind their crossings, laces pull the hide taut); closing, the laces
--     snap and a pack of charging spirit wolves tears it down and carries it away.
--   Display text in Macondo (titles; John Vargas Beltran) and Enriqueta SemiBold (sections, tabs; FontFuror),
--     fonts/maghar, both SIL Open Font License, Latin alphabets only, so other locales draw the client's font; text a
--     warm chalk white, every line with a dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_maghar.py's; ornaments are drawn for a bag whose inner side is on the left
-- (the backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "Maghar\\"
local FONTS = ns.FONTS .. "maghar\\"
-- The locales whose alphabets both fonts cover (Latin; each checked with a character map reader for every accented
-- letter of the eight, French's oe ligature included).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in Macondo (a hand-cut display face, for large text) or Enriqueta (readable, for smaller text).
local function titled(size, color, shadow)
  return { File = FONTS .. "Macondo-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

local function cut(size, color, shadow)
  return { File = FONTS .. "Enriqueta-SemiBold.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (ochre-painted hide, smoked hide, clay red), in three pieces whatever its width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- The smoked hide, tiled at its own size, for every surface.
local function hide()
  return { Texture = "MagharBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

local TOP_FULL = { Point = "TOP", Height = 32, Tile = 128, SubLevel = 4, Sizes = "Full" }
local TOP_SMALL = { Point = "TOP", Height = 32, Tile = 128, Y = -8, Start = 12, End = 12, SubLevel = 4, Sizes = "Small" }

-- The lintel's beads and teeth glinting with spirit light, slowly. Pulse is an Alpha animation from its first value to
-- its second and back (BetterBags next/ornaments.lua, setProto:move, BOUNCE).
local function beads(point)
  local piece = { Texture = "MagharBeads", Color = "Spirit", BlendMode = "ADD",
    Motion = { Pulse = { 0.25, 0.85 }, Period = 3.0 } }
  for k, v in pairs(point) do
    piece[k] = v
  end
  return piece
end

-- A tuft of tall grass swaying in the wind about its foot (Sway: degrees either way about Origin, a full swing every
-- Period; Delay where in its swing it starts, so tufts do not move in step: next/ornaments.lua, setProto:move).
local function tuft(x, width, height, delay)
  return { Texture = "MagharGrass", Point = "BOTTOMINNER", Width = width, Height = height, X = x, Y = 0,
    Layer = "ARTWORK", SubLevel = 3, Sizes = "Full", Motion = { Sway = 5, Origin = "BOTTOM", Period = 3.2, Delay = delay } }
end

ns.RegisterNextTheme({
  Name = "RacesMaghar",
  DisplayName = "Races - Mag'har Orc",
  Description = "Nagrand at dusk, bleached bone, sinew and smoked hide under a pink-channelled sky: spirit wolves howl "
    .. "as the bag is stretched on a lashed bone frame; closing, a charging pack tears it down and carries it away.",

  Palette = {
    Body = { 0.14, 0.10, 0.11, 1 },
    StoneLight = { 0.66, 0.60, 0.56, 1 },
    StoneShade = { 0.04, 0.025, 0.03, 1 },
    -- A faint wash of Nagrand's pink sky over the top of the body, blended.
    Wash = { 0.92, 0.58, 0.66, 0.05 },
    Feather = { 0.05, 0.035, 0.045, 0.9 },
    -- The theme's own: the smoked hide at dusk, rawhide and rawhide backlit, bleached bone, sinew, brown orc umber,
    -- Nagrand's grass, the pink sky, frost-blue spirit light, ochre war paint, clay red, chalk.
    Dusk = { 0.14, 0.10, 0.11, 1 },
    Hide = { 0.70, 0.53, 0.37, 1 },
    Rawhide = { 0.86, 0.74, 0.56, 1 },
    Bone = { 0.92, 0.88, 0.78, 1 },
    Sinew = { 0.55, 0.40, 0.28, 1 },
    Umber = { 0.42, 0.27, 0.17, 1 },
    Grass = { 0.62, 0.68, 0.30, 1 },
    Sky = { 0.92, 0.58, 0.66, 1 },
    Spirit = { 0.58, 0.84, 0.98, 1 },
    Ochre = { 0.84, 0.52, 0.22, 1 },
    Clay = { 0.72, 0.28, 0.20, 1 },
    Chalk = { 0.95, 0.93, 0.88, 1 },
    White = { 1, 1, 1, 1 },
    -- Ochre paint where Default is gold, spirit blue where it is lavender.
    Gold = { 0.84, 0.52, 0.22, 1 },
    GoldLight = { 0.97, 0.78, 0.50, 1 },
    GoldDeep = { 0.56, 0.34, 0.16, 1 },
    Lavender = { 0.58, 0.84, 0.98, 1 },
    Text = { 0.95, 0.93, 0.88, 1 },
    TextSoft = { 0.83, 0.80, 0.76, 1 },
    Muted = { 0.62, 0.58, 0.58, 1 },
    Alarm = { 1, 0.5, 0.42, 1 },
    SearchHint = { 0.68, 0.64, 0.64, 1 },
    Shadow = { 0.02, 0.01, 0.015, 0.9 },
    Tab = { 0.10, 0.07, 0.08, 0.95 },
    TabSelected = { 0.45, 0.27, 0.12, 0.97 },
    Card = { 0.09, 0.065, 0.075, 0.98 },
    Scrim = { 0.02, 0.01, 0.015, 0.5 },
    SearchFill = { 0.07, 0.05, 0.06, 0.95 },
    SearchFillFocus = { 0.09, 0.065, 0.075, 0.97 },
    ButtonIcon = { 0.95, 0.93, 0.88, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 0.78, 0.93, 1, 1 },
    Warbank = { 0.58, 0.84, 0.98, 1 },
    WarbankWash = { 0.15, 0.3, 0.45, 0.18 },
    Guild = { 0.62, 0.68, 0.30, 1 },
    GuildWash = { 0.26, 0.3, 0.12, 0.18 },
    ControlFill = { 0.07, 0.05, 0.06, 1 },
    ControlHover = { 0.11, 0.08, 0.09, 1 },
    ControlPressed = { 0.04, 0.03, 0.035, 1 },
    Track = { 0.30, 0.24, 0.24, 1 },
    Danger = { 0.72, 0.28, 0.20, 1 },
    Emerald = { 0.62, 0.68, 0.30, 1 },
    Sidebar = { 0.95, 0.93, 0.88, 0.05 },
    Gain = { 0.62, 0.82, 0.45, 1 },
    Capped = { 1, 0.5, 0.42, 1 },
    Unaffordable = { 1, 0.5, 0.42, 1 },
  },

  Textures = {
    MagharBody = ART .. "body.png",
    MagharFrame = ART .. "frame.png",
    MagharFrameOuter = ART .. "frame_outer.png",
    MagharTop = ART .. "top.png",
    MagharBeads = ART .. "beads.png",
    MagharBase = ART .. "base.png",
    MagharCrest = ART .. "crest.png",
    MagharGlow = ART .. "glow.png",
    MagharSky = ART .. "sky.png",
    MagharIsland = ART .. "island.png",
    MagharFallsGlow = ART .. "falls_glow.png",
    MagharWolf = ART .. "wolf.png",
    MagharWolfGlow = ART .. "wolf_glow.png",
    MagharGrass = ART .. "grass.png",
    MagharMote = ART .. "mote.png",
    MagharGlint = ART .. "glint.png",
    MagharEmber = ART .. "ember.png",
    MagharFlake = ART .. "flake.png",
    MagharSeed = ART .. "seed.png",
    MagharStreak = ART .. "streak.png",
    MagharCornerTL = ART .. "corner_tl.png",
    MagharCornerTR = ART .. "corner_tr.png",
    MagharCornerBL = ART .. "corner_bl.png",
    MagharCornerBR = ART .. "corner_br.png",
    MagharTab = ART .. "tab.png",
    MagharTabSelected = ART .. "tab_selected.png",
    MagharButton = ART .. "button.png",
    MagharButtonPlain = ART .. "button_plain.png",
    MagharButtonDanger = ART .. "button_danger.png",
    MagharEdge = ART .. "edge.png",
    MagharLine = ART .. "line.png",
    -- The hunt engine's art (opening and closing).
    MagharBone = ART .. "bone.png",
    MagharBoneEnd = ART .. "bone_end.png",
    MagharKnot = ART .. "knot.png",
    MagharLace = ART .. "lace.png",
    MagharHem = ART .. "hem.png",
    MagharWolfHowl = ART .. "wolf_howl.png",
    MagharWolfRun = ART .. "wolf_run.png",
    MagharHowlRing = ART .. "howl_ring.png",
    MagharWisp = ART .. "wisp.png",
    MagharScrapRim = ART .. "scrap_rim.png",
    MagharDust = ART .. "dust.png",
    MagharGrassBit = ART .. "grass_bit.png",
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = titled(26, "Text"),
    Section = cut(14, "Text"),
    SectionRecent = cut(14, "Gold"),
    SectionFree = cut(13, "Muted"),
    Count = { Color = "Muted" },
    Tab = cut(13, "Text"),
    TabSelected = cut(13, "Chalk"),
    Footer = { Color = "TextSoft" },
    Empty = titled(22, "Muted"),
    DragHint = { Color = "Text", Shadow = DARK_SHADOW },
    ConfirmTitle = titled(22, "Gold"),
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
    LinkHover = { Color = "Chalk" },
    MenuItem = { Color = "Text" },
    MenuItemSelected = { Color = "Gold" },
    DialogTitle = titled(22, "Gold"),
    DialogText = { Color = "TextSoft" },
    TopTab = cut(14, "Muted", false),
    TopTabHover = cut(14, "TextSoft", false),
    TopTabSelected = cut(14, "Gold", false),
    SettingsBrand = titled(26, "Text"),
    SettingsNavGroup = cut(13, "Gold", false),
    SettingsNav = { Color = "TextSoft" },
    SettingsNavHover = { Color = "Text" },
    SettingsNavSelected = { Color = "Text" },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = titled(29, "Text"),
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
    -- The title starts past the emblem (a full bag) and the corner knot (a small one).
    TitleInset = 16,
  },

  Motion = {
    -- The hunt engine overlays the panel, so the plain slide under it is quick; sections settle into place softly.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.4, Stagger = 0.035 },
    Ease = { Cascade = "outCubic" },
    Rise = 10,
  },

  Panel = {
    Fill = hide(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "BLEND" },
    Edge = false,
    DropGlow = { Color = "Spirit", Alpha = 0.16, BlendMode = "ADD" },
    Ornaments = {
      -- A full bag: the bone pole down its inner side over its edge, lashed, its tusks out; the lintel inside its top,
      -- its beads and teeth glinting; the bone pole over the grass along its bottom; by the title the emblem, a spirit
      -- glow pulsing behind it.
      { Texture = "MagharFrame", Point = "INNER", Width = 32, Tile = 128, X = -16, SubLevel = 2, Sizes = "Full" },
      { Texture = "MagharTop", Point = "TOP", Height = 32, Tile = 128, SubLevel = 3, Sizes = "Full" },
      beads(TOP_FULL),
      { Texture = "MagharBase", Point = "BOTTOM", Height = 16, Tile = 128, SubLevel = 3, Sizes = "Full" },
      { Texture = "MagharGlow", Point = "TOPINNER", Width = 96, Height = 96, X = -48, Y = -16, Color = "Spirit",
        BlendMode = "ADD", SubLevel = 4, Sizes = "Full", Motion = { Pulse = { 0.2, 0.55 }, Period = 3.4 } },
      { Texture = "MagharCrest", Point = "TOPINNER", Width = 62, Height = 62, X = -31, Y = 1, SubLevel = 6,
        Sizes = "Full" },
      -- In the feather: Nagrand's pink-channelled sky faint at its top; a small floating island drifting (Bob moves a
      -- piece up that far and back every Period: BetterBags next/ornaments.lua, setProto:move, a Translation
      -- animation, BOUNCE), its waterfall glinting, moving with it; at the foot the spirit wolf sitting, looking out,
      -- its outline and eye glowing; tall grass swaying beside it.
      { Texture = "MagharSky", Point = "TOPINNER", Width = 96, Height = 192, X = -100, Y = 0, Color = "Sky", Alpha = 0.3,
        BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full" },
      { Texture = "MagharIsland", Point = "TOPINNER", Width = 64, Height = 64, X = -86, Y = 56, Layer = "BACKGROUND",
        SubLevel = 6, Sizes = "Full", Motion = { Bob = 4, Period = 7 } },
      { Texture = "MagharFallsGlow", Point = "TOPINNER", Width = 64, Height = 64, X = -86, Y = 56, Color = "Spirit",
        BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 7, Sizes = "Full",
        Motion = { Bob = 4, Period = 7, Pulse = { 0.35, 0.9 }, } },
      tuft(-102, 24, 48, 0),
      { Texture = "MagharWolf", Point = "BOTTOMINNER", Width = 64, Height = 64, X = -84, Y = 2, Layer = "ARTWORK",
        SubLevel = 1, Sizes = "Full" },
      { Texture = "MagharWolfGlow", Point = "BOTTOMINNER", Width = 64, Height = 64, X = -84, Y = 2, Color = "Spirit",
        BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 2, Sizes = "Full",
        Motion = { Pulse = { 0.35, 0.95 }, Period = 3.6 } },
      tuft(-44, 22, 44, 1.1),
      -- Two bone ends crossing where the pole meets the bottom pole, bound with a knot.
      { Texture = "MagharCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -28, Y = 10, SubLevel = 5,
        Sizes = "Full" },
      -- A small bag: the pole down both sides (the outer side its own art, lit from the top left); the lintel along
      -- its top, its beads glinting; the pole over the grass along its bottom; two bone ends crossing at each corner
      -- over the ends.
      { Texture = "MagharFrame", Point = "INNER", Width = 32, Tile = 128, X = -16, Start = 12, End = 12,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "MagharFrameOuter", Point = "OUTER", Width = 32, Tile = 128, X = -16, Start = 12, End = 12,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "MagharTop", Point = "TOP", Height = 32, Tile = 128, Y = -8, Start = 12, End = 12, SubLevel = 3,
        Sizes = "Small" },
      beads(TOP_SMALL),
      { Texture = "MagharBase", Point = "BOTTOM", Height = 16, Tile = 128, Y = 4, Start = 12, End = 12,
        SubLevel = 3, Sizes = "Small" },
      { Texture = "MagharCornerTL", Point = "TOPINNER", Width = 44, Height = 44, X = -28, Y = -16, SubLevel = 5,
        Sizes = "Small" },
      { Texture = "MagharCornerTR", Point = "TOPOUTER", Width = 44, Height = 44, X = -28, Y = -16, SubLevel = 5,
        Sizes = "Small" },
      { Texture = "MagharCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -28, Y = 14, SubLevel = 5,
        Sizes = "Small" },
      { Texture = "MagharCornerBR", Point = "BOTTOMOUTER", Width = 44, Height = 44, X = -28, Y = 14, SubLevel = 5,
        Sizes = "Small" },
    },
    -- "Land of Winds": grass seeds, fluff and a few spirit motes blown down the feather on a strong wind, out into the
    -- world, a few faintly behind the items; strong gusts now and then, streaks of wind sweeping across ahead of them
    -- (BetterBags' NextSnow: flakes only fall). Appearance > Animation > Snow, Leaves and Stars turns them off.
    Snow = {
      Flakes = {
        { Where = "Feather", Texture = "MagharSeed", Count = 6, Size = { 8, 12 }, Fall = { 8, 16 }, Drift = 22,
          Wobble = { 8, 0.5 }, Spin = 90, Alpha = { 0.6, 0.95 }, Colors = { "White" } },
        { Where = "Feather", Texture = "MagharFlake", Count = 10, Size = { 6, 12 }, Fall = { 5, 12 }, Drift = 18,
          Wobble = { 7, 0.4 }, Spin = 50, Alpha = { 0.35, 0.8 }, Colors = { "Chalk", "Rawhide" }, BlendMode = "ADD" },
        { Where = "Feather", Texture = "MagharMote", Count = 5, Size = { 6, 11 }, Fall = { 4, 9 }, Drift = 12,
          Wobble = { 6, 0.35 }, Alpha = { 0.35, 0.8 }, Colors = { "Spirit", "Chalk" }, BlendMode = "ADD" },
        { Where = "Body", Texture = "MagharFlake", Count = 5, Size = { 5, 9 }, Fall = { 5, 10 }, Drift = 10,
          Wobble = { 5, 0.3 }, Spin = 30, Alpha = { 0.06, 0.15 }, Colors = { "Chalk" }, BlendMode = "ADD" },
        { Where = "Body", Texture = "MagharMote", Count = 3, Size = { 4, 7 }, Fall = { 4, 8 }, Drift = 8,
          Wobble = { 5, 0.3 }, Alpha = { 0.08, 0.18 }, Colors = { "Spirit" }, BlendMode = "ADD" },
      },
      Gusts = { Every = 10, Time = 2.6, Strength = 120,
        Streaks = { Texture = "MagharStreak", Count = 6, Length = { 120, 260 }, Thickness = { 2, 5 }, Alpha = 0.2,
          Color = "Chalk", BlendMode = "ADD", Tilt = 8 } },
    },
    -- Opening (spirit wolves howl as the window is stretched on a hide frame) and closing (a pack of charging wolves
    -- tears it down and carries it away): this addon's Hunt, themes/next/Hunt.lua.
    Hunt = {
      Open = {
        Reveal = { 0.72, 0.92 }, Away = { 0.92, 1.1 }, Margin = 80,
        Bones = { Texture = "MagharBone", End = "MagharBoneEnd", Color = "White", Width = 16, Time = { 0, 0.45 },
          Stagger = 0.05, Over = 20, Band = { 0.2, 0.8 }, EndAt = 0.85 },
        Knots = { Texture = "MagharKnot", Color = "White", Size = 28, Time = 0.15 },
        Laces = { Texture = "MagharLace", Color = "White", Count = 3, Width = 7, Time = { 0.2, 0.55 } },
        Hide = { Texture = "MagharBody", Color = "White", Tile = 256, Cells = 36, Start = 0.35, Slack = 0.12,
          Time = { 0.24, 0.7 }, Overshoot = 0.04, Tint = "Hide", Hem = "MagharHem", HemWidth = 14 },
        Wolves = { Texture = "MagharWolfHowl", Color = "White", Count = 2, Size = 140,
          Places = { "BOTTOMINNER", "BOTTOMOUTER" }, Time = { 0.05, 0.9 }, Rise = 30, FrameRate = 10, Frames = 4,
          Paws = { 0.5, 0.95 }, Muzzle = { 0.78, 0.12 } },
        Rings = { Texture = "MagharHowlRing", Color = "Spirit", Count = 4, Every = 0.1, Size = { 70, 210 }, Life = 0.5 },
        Wisps = { Texture = "MagharWisp", Colors = { "Spirit", "White" }, Count = 6, Size = { 6, 14 },
          Life = { 0.4, 0.8 }, Rise = 50 },
      },
      Close = {
        Hide = 0.3, Vanish = { 0.12, 0.3 }, Margin = 160,
        Snap = { Texture = "MagharLace", Color = "White", Width = 5, Time = { 0.06, 0.2 }, Tremble = 2, Laces = 12,
          Whip = 1.2 },
        Body = { Texture = "MagharBody", Color = "White", Tile = 256, In = { 0, 0.12 }, Cell = 64, Jitter = 0.35,
          Rim = "MagharScrapRim", RimColor = "Rawhide", RimWidth = 5 },
        Pack = { Texture = "MagharWolfRun", Color = "White", Count = 6, Size = { 120, 160 }, Time = { 0.3, 1.2 },
          Lanes = 3, Speed = 1000, FrameRate = 12, Frames = 4, Jaws = { 0.86, 0.42 }, From = "OUTER" },
        Scraps = { Flap = 0.9, Spin = 3, Fall = 2400 },
        Bones = { Texture = "MagharBone", End = "MagharBoneEnd", Color = "White", Width = 16, Over = 10,
          Band = { 0.2, 0.8 }, EndAt = 0.85, Time = { 0.32, 0.8 }, Fall = 700, Spin = 2, Knot = "MagharKnot",
          KnotSize = 28,
          -- Where the rest frame's bones are (the ornaments above, tools/next_maghar.py's coordinates), each its middle
          -- line At outside the body (negative inside) and Width thick: the pole down the inner side (and the outer, on
          -- a small bag), the lintel inside the top, the pole over the grass inside the bottom. A full bag has no outer
          -- pole (it stands against the screen's edge).
          Sides = {
            Full = { INNER = { At = 6.5, Width = 8.5 }, TOP = { At = -14, Width = 6 },
              BOTTOM = { At = -11.5, Width = 4 } },
            Small = { INNER = { At = 6.5, Width = 8.5 }, OUTER = { At = 6.5, Width = 8.5 },
              TOP = { At = -6, Width = 6 }, BOTTOM = { At = -7.5, Width = 4 } },
          },
          -- A knot only where the rest art has a corner piece: a full bag's bottom inner corner (its top inner corner is
          -- the emblem's), every corner of a small bag.
          Corners = { Full = { "BOTTOMINNER" }, Small = { "TOPINNER", "TOPOUTER", "BOTTOMINNER", "BOTTOMOUTER" } } },
        Dust = { Textures = { "MagharDust", "MagharGrassBit" }, Colors = { "Rawhide", "Grass" }, Count = 20,
          Size = { 8, 18 }, Life = { 0.3, 0.6 } },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "Spirit", Alpha = 0.14, X = 24, Y = 14, BlendMode = "ADD" },
    -- A thin line of bleached bone out of the window, and a spirit mote gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Bone", BlendMode = "BLEND",
      Glow = { { 0, 0.9 }, { 2, 0.25 }, { -2, 0.25 } } },
    Spark = { Texture = "MagharMote", Size = 22, Growth = 8, Color = "Spirit", BlendMode = "ADD" },
    Cloud = false,
    Buttons = { Color = "Text", HoverColor = "Spirit", ArtColor = "Art", ArtHoverColor = "White" },
  },

  Search = {
    Edge = { Color = "Bone", Size = 1, Idle = 0.3, Hover = 0.55, Focus = 0.9 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "Spirit" },
  },

  Sections = {
    Line = { Color = "Bone", From = 0.45, To = 0, Size = 1 },
    Highlight = { Color = "Spirit", From = 0.08, To = 0 },
  },

  Tabs = {
    Fill = { Texture = "MagharTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "MagharTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Spirit", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Bone", Inner = 0.1, Outer = 0.45, Size = 1 },
  },

  -- Spirit light sparkling in the dusk, chalk, frost blue, pink sky and ochre.
  Sparkles = {
    Texture = "MagharEmber",
    BlendMode = "ADD",
    Colors = { "Chalk", "Spirit", "Sky", "GoldLight" },
    TwinkleSpeed = 4,
    TwinkleDepth = 0.5,
    Shrink = 0.3,
  },

  Chain = { Color = "Bone", BeadColor = "Chalk", KnotColor = "Spirit" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.45 } },

  Dock = {
    Card = hide(),
    Glow = { Color = "Spirit" },
  },

  Currency = {
    Bar = { Track = { Color = "Text", Alpha = 0.15 }, Fill = { Color = "Gold", Alpha = 0.8 },
      Capped = { Color = "Danger" } },
    Hover = { Color = "Text", Alpha = 0.06 },
    Drop = { Color = "Spirit", Alpha = 0.4 },
    Slot = { Color = "Text" },
    Tracker = {
      Fill = hide(),
      Edge = { Color = "GoldDeep", Alpha = 0.7 },
    },
  },

  Settings = {
    Fill = hide(),
    Wash = false,
    Edge = { Color = "GoldDeep", Alpha = 0.7 },
    Sidebar = { Fill = { Color = "Text", Alpha = 0.05 }, Line = { Color = "GoldDeep", Alpha = 0.6 } },
    Brand = { IconColor = "Gold", Line = { Color = "Bone", Alpha = 0.5 } },
    Search = { IconColor = "Text" },
    Back = { IconColor = "Text" },
    Nav = {
      Indicator = { Color = "Spirit" },
      SelectedFill = { Color = "Umber", Alpha = 0.45 },
      HoverFill = { Color = "Text", Alpha = 0.06 },
    },
    Header = { Close = { Color = "Text", HoverColor = "Spirit" } },
    Content = {
      Card = { Color = "Text", Alpha = 0.04 },
      Divider = { Color = "Text", Alpha = 0.14 },
      Hover = { Color = "Text", Alpha = 0.06 },
    },
    Footer = { Line = { Color = "GoldDeep", Alpha = 0.6 } },
    Cards = {
      Fill = { Color = "Text", Alpha = 0.04 }, HoverFill = { Color = "Text", Alpha = 0.09 },
      Edge = { Color = "Text", Alpha = 0.28 }, SelectedEdge = { Color = "Spirit", Alpha = 0.9 },
    },
    Categories = {
      Indicator = { Color = "Spirit" },
      SelectedFill = { Color = "Umber", Alpha = 0.45 },
      HoverFill = { Color = "Text", Alpha = 0.06 },
    },
    BagCategories = {
      Fill = { Color = "Text", Alpha = 0.04 },
      HoverFill = { Color = "Text", Alpha = 0.06 },
    },
  },

  Controls = {
    ScrollBar = {
      Track = { Color = "Text", Alpha = 0.08 }, Thumb = { Color = "Sinew", Alpha = 0.8 },
      ThumbHover = { Color = "Bone", Alpha = 0.9 }, ThumbDrag = { Color = "Spirit", Alpha = 0.9 },
    },
    Toggle = {
      On = { Color = "Spirit", Alpha = 0.75 }, Edge = { Color = "GoldDeep", Alpha = 0.7 },
      Knob = { Color = "Text" }, KnobOn = { Color = "Chalk" }, Hover = { Color = "Text", Alpha = 0.07 },
    },
    Button = {
      Plain = {
        Fill = plate("MagharButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plate("MagharButtonPlain", "White"),
        PressedFill = plate("MagharButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("MagharButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plate("MagharButton", "White"),
        PressedFill = plate("MagharButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("MagharButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plate("MagharButtonDanger", "White"),
        PressedFill = plate("MagharButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "StoneLight" } },
    Slider = { Fill = { Color = "Spirit" }, Thumb = { Color = "Bone" }, ThumbHover = { Color = "White" } },
    Dropdown = { Edge = { Color = "StoneLight" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = hide(),
      Edge = { Color = "GoldDeep", Alpha = 0.7 },
      HoverFill = { Color = "Umber", Alpha = 0.45 },
      Check = { Color = "Spirit" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Spirit" }, Line = { Color = "GoldDeep", Alpha = 0.6 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "Spirit", Alpha = 0.14 },
    },
    Dialog = {
      Card = hide(),
      Edge = { Color = "GoldDeep", Alpha = 0.7 },
    },
  },

  Vendor = {
    Highlight = { 0.58, 0.84, 0.98, 0.12 },
    CardFill = { 0.95, 0.93, 0.88, 0.04 },
    CardHover = { 0.95, 0.93, 0.88, 0.08 },
  },

  -- Item buttons set into the hide: the icon cropped, a dark edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.04, 0.03, 0.035, 0.92 }, BorderColor = { 0.80, 0.74, 0.62, 0.85 }, EdgeSize = 1 },
    Highlight = { Color = { 0.58, 0.84, 0.98, 0.18 } },
    Pushed = { Color = { 0.58, 0.84, 0.98, 0.3 } },
  },
})
