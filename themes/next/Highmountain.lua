local _, ns = ...

-- Races - Highmountain, for BetterBags Next: Thunder Totem at dawn in spring. Per the Warcraft wiki (warcraft.wiki.gg, read
-- 2026-11-20): Highmountain "dominates the northern horizon of the Broken Isles with its jagged peaks"; "untamed wilds,
-- deep canyons, fertile valleys, and icy peaks"; "Its rugged slopes teem with wild beasts, roaring waterfalls, and
-- breathtaking views." Of Thunder Totem: "The city resembles a massive totem, towering into the sky."; "camps fabricated
-- on cliff faces and bluffs are all connected by wooden bridges to the city center"; "The weather here is usually crisp
-- and breezy". Of the Highmountain tauren: "the main difference being their prominent antler-like Horns of Eche'ro";
-- they "inscribe and decorate their antlers to show their particular tribe affiliation or even their rank within that
-- tribe"; they "frequently use the large and powerful moose of Highmountain as mounts"; the Skyhorn "represent the
-- element of air, and their totem animal is an eagle."; the Rivermane "represent the element of water, and their totem
-- animal is a bear."; "the Highmountain tauren honor the spirits of earth, river, and sky". Of the drogbar: "Rock is used
-- for furniture; tables are an obvious application"; "The drogbar have a mastery of the earth and creatures that dwell
-- within it." The pages read name no palette or colour (totem, paint, fur, sky, snow), no material for the totem, no
-- carving on the Thunder Totem, no shape of the antlers, no heritage armor, and no avalanche or rockslide: the palette,
-- the carved cedar, the turquoise inlay, the antler's drawing, the emblem and both animations are this theme's own. No
-- game crest or art is copied (the emblem is this theme's own drawing: a pair of moose antlers cradling three snowy
-- peaks over a river line, in a carved ring), no real people's sacred designs or totem-pole figures are copied (the
-- totem's eagle and bear are this theme's own simple carving), and there are no hanging banners, cloth or feathers.
--   At rest: a body of drogbar slate, its strata very faint, a fine grain and a few quartz flecks, dark enough for pale
--     text; down the inner side a carved cedar post notched with fine chevrons (mountains), bound with leather lacing,
--     a slim channel of river-turquoise inlay down it, the river in it flowing (breathing), and on the body's side a
--     slender rod of antler bone set with turquoise beads; along the top a carved cedar lintel under a row of carved
--     snow-capped peaks, turquoise beads inlaid in it, glowing; along the bottom a river-stone ledge, smooth pebbles on a
--     cedar rail; cedar plates at the corners, antler tips bound on each with lacing and a turquoise bead. By the title
--     the theme's own emblem, a sky-teal glow pulsing behind it. In the feather a slender carved totem (an eagle with
--     spread wings at its crown, a bear below, their eyes inlaid turquoise, glowing); a great eagle gliding high; far
--     snowy peaks at the foot, a thin waterfall glinting between them; snowflakes, a few pine needles and spring petals
--     drifting down the feather (and a few flakes behind the items), gusts now and then. Tabs of carved cedar, the chosen
--     one turquoise inlay framed in antler; buttons of carved ochre, plain slate, and ember red for danger.
--   Opening and closing (this addon's ns.Avalanche, Avalanche.lua): a giant moose antler grows into the window's frame,
--     its burr pushing up out of the ground, the beam up the inner side and along the top, tines budding off it, the palm
--     unfolding over the top outer corner, its carved inscriptions lighting river-turquoise; closing, the mountain
--     rumbles and an avalanche rolls down and buries it.
--   Display text in Amarante (titles; Sorkin Type) and Caudex Bold (sections, tabs; Hjort Nidudsson), fonts/highmountain,
--     both SIL Open Font License, Latin alphabets only, so other locales draw the client's font; text a pale snow white
--     with a faint warm tint, every line with a dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_highmountain.py's; ornaments are drawn for a bag whose inner side is on the left
-- (the backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "Highmountain\\"
local FONTS = ns.FONTS .. "highmountain\\"
-- The locales whose alphabets both fonts cover (Latin; each checked with a character map reader for every accented
-- letter of the eight, French's oe ligature included).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }

local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in Amarante (a carved display face, for large text) or Caudex (readable, for smaller text).
local function titled(size, color, shadow)
  return { File = FONTS .. "Amarante-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

local function cut(size, color, shadow)
  return { File = FONTS .. "Caudex-Bold.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (carved ochre, slate, ember red), in three pieces whatever its width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- The drogbar slate, tiled at its own size, for every surface.
local function slate()
  return { Texture = "HighmountainBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

-- The river flowing in its inlay. Pulse is an Alpha animation from its first value to its second and back (BetterBags
-- next/ornaments.lua, setProto:move, BOUNCE).
local RIVER = { Pulse = { 0.25, 0.75 }, Period = 3.2 }

local TOP_FULL = { Point = "TOP", Height = 32, Tile = 128, SubLevel = 4, Sizes = "Full" }
local TOP_SMALL = { Point = "TOP", Height = 32, Tile = 128, Y = -8, Start = 20, End = 20, SubLevel = 4, Sizes = "Small" }

-- The lintel's turquoise beads glowing, slowly.
local function beads(point)
  local piece = { Texture = "HighmountainBeads", Color = "River", BlendMode = "ADD",
    Motion = { Pulse = { 0.3, 0.9 }, Period = 2.8 } }
  for k, v in pairs(point) do
    piece[k] = v
  end
  return piece
end

ns.RegisterNextTheme({
  Name = "RacesHighmountain",
  DisplayName = "Races - Highmountain",
  Description = "Thunder Totem at dawn, carved cedar, inscribed antler bone, drogbar slate and river turquoise: a giant "
    .. "moose antler grows into the bag's frame as it opens; closing, an avalanche rolls down and buries it.",

  Palette = {
    Body = { 0.11, 0.11, 0.12, 1 },
    StoneLight = { 0.62, 0.64, 0.68, 1 },
    StoneShade = { 0.03, 0.03, 0.035, 1 },
    -- A faint wash of sky over the top of the body, blended.
    Wash = { 0.62, 0.82, 0.96, 0.05 },
    Feather = { 0.04, 0.045, 0.05, 0.9 },
    -- The theme's own: drogbar slate and stone, weathered cedar, antler bone, river turquoise, sky, snow, ochre paint,
    -- spring moss, ember red.
    Slate = { 0.11, 0.11, 0.12, 1 },
    Stone = { 0.36, 0.37, 0.40, 1 },
    Cedar = { 0.48, 0.30, 0.17, 1 },
    CedarDeep = { 0.27, 0.16, 0.09, 1 },
    Antler = { 0.90, 0.85, 0.72, 1 },
    River = { 0.30, 0.78, 0.80, 1 },
    Sky = { 0.62, 0.82, 0.96, 1 },
    Snow = { 0.95, 0.97, 1, 1 },
    Ochre = { 0.86, 0.58, 0.26, 1 },
    Moss = { 0.42, 0.55, 0.32, 1 },
    Ember = { 0.62, 0.16, 0.10, 1 },
    White = { 1, 1, 1, 1 },
    -- Ochre paint where Default is gold, river turquoise where it is lavender.
    Gold = { 0.86, 0.58, 0.26, 1 },
    GoldLight = { 0.98, 0.8, 0.52, 1 },
    GoldDeep = { 0.58, 0.38, 0.17, 1 },
    Lavender = { 0.30, 0.78, 0.80, 1 },
    Text = { 0.95, 0.94, 0.9, 1 },
    TextSoft = { 0.82, 0.81, 0.77, 1 },
    Muted = { 0.6, 0.6, 0.6, 1 },
    Alarm = { 1, 0.48, 0.4, 1 },
    SearchHint = { 0.66, 0.67, 0.68, 1 },
    Shadow = { 0.01, 0.01, 0.015, 0.9 },
    Tab = { 0.08, 0.08, 0.09, 0.95 },
    TabSelected = { 0.08, 0.36, 0.38, 0.97 },
    Card = { 0.07, 0.07, 0.08, 0.98 },
    Scrim = { 0.01, 0.01, 0.015, 0.5 },
    SearchFill = { 0.05, 0.05, 0.06, 0.95 },
    SearchFillFocus = { 0.07, 0.07, 0.08, 0.97 },
    ButtonIcon = { 0.95, 0.94, 0.9, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 0.62, 0.92, 0.9, 1 },
    Warbank = { 0.62, 0.82, 0.96, 1 },
    WarbankWash = { 0.15, 0.3, 0.45, 0.18 },
    Guild = { 0.42, 0.72, 0.4, 1 },
    GuildWash = { 0.16, 0.34, 0.18, 0.18 },
    ControlFill = { 0.05, 0.05, 0.06, 1 },
    ControlHover = { 0.09, 0.09, 0.1, 1 },
    ControlPressed = { 0.03, 0.03, 0.035, 1 },
    Track = { 0.24, 0.25, 0.27, 1 },
    Danger = { 0.62, 0.16, 0.10, 1 },
    Emerald = { 0.42, 0.72, 0.4, 1 },
    Sidebar = { 0.95, 0.94, 0.9, 0.05 },
    Gain = { 0.5, 0.85, 0.55, 1 },
    Capped = { 1, 0.48, 0.4, 1 },
    Unaffordable = { 1, 0.48, 0.4, 1 },
  },

  Textures = {
    HighmountainBody = ART .. "body.png",
    HighmountainFrame = ART .. "frame.png",
    HighmountainFrameOuter = ART .. "frame_outer.png",
    HighmountainRiverSide = ART .. "river_side.png",
    HighmountainRiverSideOuter = ART .. "river_side_outer.png",
    HighmountainTop = ART .. "top.png",
    HighmountainBeads = ART .. "beads.png",
    HighmountainBase = ART .. "base.png",
    HighmountainCrest = ART .. "crest.png",
    HighmountainGlow = ART .. "glow.png",
    HighmountainTotem = ART .. "totem.png",
    HighmountainTotemGlow = ART .. "totem_glow.png",
    HighmountainEagle = ART .. "eagle.png",
    HighmountainPeaks = ART .. "peaks.png",
    HighmountainFallsGlow = ART .. "falls_glow.png",
    HighmountainMote = ART .. "mote.png",
    HighmountainGlint = ART .. "glint.png",
    HighmountainEmber = ART .. "ember.png",
    HighmountainFlake = ART .. "flake.png",
    HighmountainPetal = ART .. "petal.png",
    HighmountainNeedle = ART .. "needle.png",
    HighmountainCornerTL = ART .. "corner_tl.png",
    HighmountainCornerTR = ART .. "corner_tr.png",
    HighmountainCornerBL = ART .. "corner_bl.png",
    HighmountainCornerBR = ART .. "corner_br.png",
    HighmountainTab = ART .. "tab.png",
    HighmountainTabSelected = ART .. "tab_selected.png",
    HighmountainButton = ART .. "button.png",
    HighmountainButtonPlain = ART .. "button_plain.png",
    HighmountainButtonDanger = ART .. "button_danger.png",
    HighmountainEdge = ART .. "edge.png",
    HighmountainLine = ART .. "line.png",
    -- The avalanche engine's art (opening and closing).
    HighmountainBeam = ART .. "beam.png",
    HighmountainTip = ART .. "tip.png",
    HighmountainBurr = ART .. "burr.png",
    HighmountainTine = ART .. "tine.png",
    HighmountainPalm = ART .. "palm.png",
    HighmountainRunes = ART .. "runes.png",
    HighmountainGlowLine = ART .. "glow_line.png",
    HighmountainPuff = ART .. "puff.png",
    HighmountainPuff2 = ART .. "puff2.png",
    HighmountainPowder = ART .. "powder.png",
    HighmountainRock1 = ART .. "rock_1.png",
    HighmountainRock2 = ART .. "rock_2.png",
    HighmountainRock3 = ART .. "rock_3.png",
    HighmountainDrift = ART .. "drift.png",
    HighmountainDust = ART .. "dust.png",
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = titled(26, "Text"),
    Section = cut(14, "Text"),
    SectionRecent = cut(14, "Gold"),
    SectionFree = cut(13, "Muted"),
    Count = { Color = "Muted" },
    Tab = cut(13, "Text"),
    TabSelected = cut(13, "Snow"),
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
    LinkHover = { Color = "Sky" },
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
    -- The title starts past the emblem (a full bag) and the corner plate (a small one).
    TitleInset = 16,
  },

  Motion = {
    -- The avalanche engine overlays the panel, so the plain slide under it is quick; sections settle into place softly.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.4, Stagger = 0.035 },
    Ease = { Cascade = "outCubic" },
    Rise = 10,
  },

  Panel = {
    Fill = slate(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "BLEND" },
    Edge = false,
    DropGlow = { Color = "River", Alpha = 0.16, BlendMode = "ADD" },
    Ornaments = {
      -- A full bag: the carved cedar post down its inner side over its edge, the river flowing in its inlay; the lintel
      -- inside its top under its carved peaks, its beads glowing; the river-stone ledge along its bottom; by the title
      -- the emblem, a sky-teal glow pulsing behind it.
      { Texture = "HighmountainFrame", Point = "INNER", Width = 32, Tile = 128, X = -16, SubLevel = 2, Sizes = "Full" },
      { Texture = "HighmountainRiverSide", Point = "INNER", Width = 32, Tile = 128, X = -16, Color = "River",
        BlendMode = "ADD", SubLevel = 3, Sizes = "Full", Motion = RIVER },
      { Texture = "HighmountainTop", Point = "TOP", Height = 32, Tile = 128, SubLevel = 3, Sizes = "Full" },
      beads(TOP_FULL),
      { Texture = "HighmountainBase", Point = "BOTTOM", Height = 16, Tile = 128, SubLevel = 3, Sizes = "Full" },
      { Texture = "HighmountainGlow", Point = "TOPINNER", Width = 96, Height = 96, X = -48, Y = -16, Color = "River",
        BlendMode = "ADD", SubLevel = 4, Sizes = "Full", Motion = { Pulse = { 0.2, 0.55 }, Period = 3.2 } },
      { Texture = "HighmountainCrest", Point = "TOPINNER", Width = 62, Height = 62, X = -31, Y = 1, SubLevel = 6,
        Sizes = "Full" },
      -- In the feather: a great eagle gliding high, bobbing on the air (Bob moves a piece up that far and back every
      -- Period: BetterBags next/ornaments.lua, setProto:move, a Translation animation, BOUNCE); far snowy peaks at the
      -- foot, a waterfall glinting between them; the carved totem standing before them, its inlaid eyes glowing.
      { Texture = "HighmountainEagle", Point = "TOPINNER", Width = 56, Height = 28, X = -100, Y = 96,
        Layer = "BACKGROUND", SubLevel = 6, Sizes = "Full", Motion = { Bob = 5, Period = 6 } },
      { Texture = "HighmountainPeaks", Point = "BOTTOMINNER", Width = 96, Height = 48, X = -104, Y = 0,
        Layer = "BACKGROUND", SubLevel = 6, Sizes = "Full" },
      { Texture = "HighmountainFallsGlow", Point = "BOTTOMINNER", Width = 96, Height = 48, X = -104, Y = 0,
        Color = "Sky", BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 7, Sizes = "Full",
        Motion = { Pulse = { 0.3, 0.85 }, Period = 2.6 } },
      { Texture = "HighmountainTotem", Point = "BOTTOMINNER", Width = 40, Height = 160, X = -84, Y = 0,
        Layer = "ARTWORK", SubLevel = 1, Sizes = "Full" },
      { Texture = "HighmountainTotemGlow", Point = "BOTTOMINNER", Width = 40, Height = 160, X = -84, Y = 0,
        Color = "River", BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 2, Sizes = "Full",
        Motion = { Pulse = { 0.45, 1 }, Period = 3.6 } },
      -- A cedar plate where the post meets the ledge.
      { Texture = "HighmountainCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 5,
        Sizes = "Full" },
      -- A small bag: the post down both sides (the outer side its own art, lit from the top left), their rivers flowing;
      -- the lintel along its top, its beads glowing; the ledge along its bottom; a cedar plate at each corner over the
      -- ends.
      { Texture = "HighmountainFrame", Point = "INNER", Width = 32, Tile = 128, X = -16, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "HighmountainRiverSide", Point = "INNER", Width = 32, Tile = 128, X = -16, Start = 20, End = 20,
        Color = "River", BlendMode = "ADD", SubLevel = 3, Sizes = "Small", Motion = RIVER },
      { Texture = "HighmountainFrameOuter", Point = "OUTER", Width = 32, Tile = 128, X = -16, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "HighmountainRiverSideOuter", Point = "OUTER", Width = 32, Tile = 128, X = -16, Start = 20, End = 20,
        Color = "River", BlendMode = "ADD", SubLevel = 3, Sizes = "Small", Motion = RIVER },
      { Texture = "HighmountainTop", Point = "TOP", Height = 32, Tile = 128, Y = -8, Start = 20, End = 20, SubLevel = 3,
        Sizes = "Small" },
      beads(TOP_SMALL),
      { Texture = "HighmountainBase", Point = "BOTTOM", Height = 16, Tile = 128, Y = 4, Start = 20, End = 20,
        SubLevel = 3, Sizes = "Small" },
      { Texture = "HighmountainCornerTL", Point = "TOPINNER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 5,
        Sizes = "Small" },
      { Texture = "HighmountainCornerTR", Point = "TOPOUTER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 5,
        Sizes = "Small" },
      { Texture = "HighmountainCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 5,
        Sizes = "Small" },
      { Texture = "HighmountainCornerBR", Point = "BOTTOMOUTER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 5,
        Sizes = "Small" },
    },
    -- Snowflakes, a few pine needles and spring petals drifting down the feather on a crisp breeze, out into the world, a
    -- few flakes behind the items, a gust now and then (BetterBags' NextSnow: flakes only fall). Appearance > Animation >
    -- Snow, Leaves and Stars turns them off.
    Snow = {
      Flakes = {
        { Where = "Feather", Texture = "HighmountainFlake", Count = 12, Size = { 5, 10 }, Fall = { 6, 14 }, Drift = 10,
          Wobble = { 6, 0.4 }, Spin = 40, Alpha = { 0.45, 0.9 }, Colors = { "Snow", "Sky" }, BlendMode = "ADD" },
        { Where = "Feather", Texture = "HighmountainGlint", Count = 4, Size = { 7, 12 }, Fall = { 4, 9 }, Drift = 8,
          Wobble = { 5, 0.35 }, Alpha = { 0.35, 0.75 }, Colors = { "Snow", "River" }, BlendMode = "ADD" },
        { Where = "Feather", Texture = "HighmountainNeedle", Count = 3, Size = { 9, 13 }, Fall = { 9, 16 }, Drift = 14,
          Wobble = { 8, 0.5 }, Spin = 80, Alpha = { 0.6, 0.9 }, Colors = { "White" } },
        { Where = "Feather", Texture = "HighmountainPetal", Count = 3, Size = { 7, 10 }, Fall = { 7, 14 }, Drift = 12,
          Wobble = { 8, 0.5 }, Spin = 90, Alpha = { 0.6, 0.9 }, Colors = { "White" } },
        { Where = "Body", Texture = "HighmountainFlake", Count = 5, Size = { 4, 7 }, Fall = { 5, 10 }, Drift = 6,
          Wobble = { 5, 0.3 }, Spin = 30, Alpha = { 0.08, 0.18 }, Colors = { "Snow" }, BlendMode = "ADD" },
      },
      Gusts = { Every = 16, Time = 2.6, Strength = 56 },
    },
    -- Opening (a giant moose antler grows into the window's frame) and closing (an avalanche rolls down and buries it):
    -- this addon's Avalanche, themes/next/Avalanche.lua.
    Avalanche = {
      Open = {
        Reveal = { 0.76, 0.95 },
        Away = { 0.95, 1.12 },
        Margin = 60,
        Burr = { Texture = "HighmountainBurr", Color = "White", Size = 56, Time = { 0, 0.16 } },
        Beam = { Texture = "HighmountainBeam", Tip = "HighmountainTip", Color = "White", Width = { 40, 24 },
          Time = { 0.04, 0.52 }, Band = { 0.2, 0.8 }, TipEnd = 0.9 },
        Tines = { Texture = "HighmountainTine", Color = "White", Count = 9, Length = { 32, 80 }, Width = 20, Time = 0.16,
          Lean = 0.55 },
        Palm = { Texture = "HighmountainPalm", Color = "White", Size = 150, Time = { 0.52, 0.7 } },
        Runes = { Texture = "HighmountainRunes", Color = "River", Time = { 0.54, 0.8 } },
        Fill = { Texture = "HighmountainBody", Color = "White", Tile = 256, Cell = 64, Time = { 0.3, 0.74 },
          Tint = "Antler" },
        Dust = { Texture = "HighmountainDust", Colors = { "Antler", "Snow" }, Count = 22, Size = { 6, 14 },
          Life = { 0.4, 0.8 }, Drift = 40 },
      },
      Close = {
        Hide = 0.3,
        Vanish = { 0.12, 0.3 },
        Margin = 48,
        Rumble = { Time = { 0, 0.3 }, Tremble = 3, Sift = 12, Texture = "HighmountainFlake", Color = "Snow",
          Size = { 4, 9 } },
        Body = { Texture = "HighmountainBody", Color = "White", Tile = 256, In = { 0, 0.12 }, Cell = 64, Jitter = 0.2 },
        Front = { Textures = { "HighmountainPuff", "HighmountainPuff2" }, Colors = { "Snow", "Sky" }, Count = 26,
          Size = { 90, 170 }, Time = { 0.3, 0.85 }, Billow = 6 },
        Rocks = { Textures = { "HighmountainRock1", "HighmountainRock2", "HighmountainRock3" }, Color = "White", Count = 6,
          Size = { 26, 46 }, Bounce = 0.35, Spin = 4 },
        Drift = { Texture = "HighmountainDrift", Color = "White", Height = 0.3, Time = { 0.6, 1.0 }, Settle = 0.06,
          Out = { 1.35, 1.6 } },
        Powder = { Texture = "HighmountainPowder", Colors = { "Snow", "Sky" }, Count = 14, Size = { 100, 180 },
          Life = { 0.6, 1.0 }, Rise = 60, Drift = 30 },
        Glints = { Texture = "HighmountainMote", Colors = { "Snow", "River" }, Count = 14, Size = { 8, 16 },
          Life = { 0.3, 0.6 } },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "River", Alpha = 0.14, X = 24, Y = 14, BlendMode = "ADD" },
    -- A thin line of antler bone out of the window, and a snowflake gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Antler", BlendMode = "BLEND",
      Glow = { { 0, 0.9 }, { 2, 0.25 }, { -2, 0.25 } } },
    Spark = { Texture = "HighmountainFlake", Size = 22, Growth = 8, Color = "Sky", BlendMode = "ADD" },
    Cloud = false,
    Buttons = { Color = "Text", HoverColor = "River", ArtColor = "Art", ArtHoverColor = "White" },
  },

  Search = {
    Edge = { Color = "Antler", Size = 1, Idle = 0.3, Hover = 0.55, Focus = 0.9 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "River" },
  },

  Sections = {
    Line = { Color = "Antler", From = 0.45, To = 0, Size = 1 },
    Highlight = { Color = "River", From = 0.08, To = 0 },
  },

  Tabs = {
    Fill = { Texture = "HighmountainTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "HighmountainTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "River", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Antler", Inner = 0.1, Outer = 0.45, Size = 1 },
  },

  -- Snow sparkling in the sky, turquoise and ochre.
  Sparkles = {
    Texture = "HighmountainEmber",
    BlendMode = "ADD",
    Colors = { "Snow", "Sky", "River", "GoldLight" },
    TwinkleSpeed = 4,
    TwinkleDepth = 0.5,
    Shrink = 0.3,
  },

  Chain = { Color = "Antler", BeadColor = "Snow", KnotColor = "River" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.45 } },

  Dock = {
    Card = slate(),
    Glow = { Color = "River" },
  },

  Currency = {
    Bar = { Track = { Color = "Text", Alpha = 0.15 }, Fill = { Color = "Gold", Alpha = 0.8 },
      Capped = { Color = "Danger" } },
    Hover = { Color = "Text", Alpha = 0.06 },
    Drop = { Color = "River", Alpha = 0.4 },
    Slot = { Color = "Text" },
    Tracker = {
      Fill = slate(),
      Edge = { Color = "GoldDeep", Alpha = 0.7 },
    },
  },

  Settings = {
    Fill = slate(),
    Wash = false,
    Edge = { Color = "GoldDeep", Alpha = 0.7 },
    Sidebar = { Fill = { Color = "Text", Alpha = 0.05 }, Line = { Color = "GoldDeep", Alpha = 0.6 } },
    Brand = { IconColor = "Gold", Line = { Color = "Antler", Alpha = 0.5 } },
    Search = { IconColor = "Text" },
    Back = { IconColor = "Text" },
    Nav = {
      Indicator = { Color = "River" },
      SelectedFill = { Color = "Cedar", Alpha = 0.45 },
      HoverFill = { Color = "Text", Alpha = 0.06 },
    },
    Header = { Close = { Color = "Text", HoverColor = "River" } },
    Content = {
      Card = { Color = "Text", Alpha = 0.04 },
      Divider = { Color = "Text", Alpha = 0.14 },
      Hover = { Color = "Text", Alpha = 0.06 },
    },
    Footer = { Line = { Color = "GoldDeep", Alpha = 0.6 } },
    Cards = {
      Fill = { Color = "Text", Alpha = 0.04 }, HoverFill = { Color = "Text", Alpha = 0.09 },
      Edge = { Color = "Text", Alpha = 0.28 }, SelectedEdge = { Color = "River", Alpha = 0.9 },
    },
    Categories = {
      Indicator = { Color = "River" },
      SelectedFill = { Color = "Cedar", Alpha = 0.45 },
      HoverFill = { Color = "Text", Alpha = 0.06 },
    },
    BagCategories = {
      Fill = { Color = "Text", Alpha = 0.04 },
      HoverFill = { Color = "Text", Alpha = 0.06 },
    },
  },

  Controls = {
    ScrollBar = {
      Track = { Color = "Text", Alpha = 0.08 }, Thumb = { Color = "Stone", Alpha = 0.8 },
      ThumbHover = { Color = "Antler", Alpha = 0.9 }, ThumbDrag = { Color = "River", Alpha = 0.9 },
    },
    Toggle = {
      On = { Color = "River", Alpha = 0.75 }, Edge = { Color = "GoldDeep", Alpha = 0.7 },
      Knob = { Color = "Text" }, KnobOn = { Color = "Snow" }, Hover = { Color = "Text", Alpha = 0.07 },
    },
    Button = {
      Plain = {
        Fill = plate("HighmountainButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plate("HighmountainButtonPlain", "White"),
        PressedFill = plate("HighmountainButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("HighmountainButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plate("HighmountainButton", "White"),
        PressedFill = plate("HighmountainButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("HighmountainButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plate("HighmountainButtonDanger", "White"),
        PressedFill = plate("HighmountainButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "StoneLight" } },
    Slider = { Fill = { Color = "River" }, Thumb = { Color = "Antler" }, ThumbHover = { Color = "White" } },
    Dropdown = { Edge = { Color = "StoneLight" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = slate(),
      Edge = { Color = "GoldDeep", Alpha = 0.7 },
      HoverFill = { Color = "Cedar", Alpha = 0.45 },
      Check = { Color = "River" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "River" }, Line = { Color = "GoldDeep", Alpha = 0.6 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "River", Alpha = 0.14 },
    },
    Dialog = {
      Card = slate(),
      Edge = { Color = "GoldDeep", Alpha = 0.7 },
    },
  },

  Vendor = {
    Highlight = { 0.30, 0.78, 0.80, 0.12 },
    CardFill = { 0.95, 0.94, 0.9, 0.04 },
    CardHover = { 0.95, 0.94, 0.9, 0.08 },
  },

  -- Item buttons set into the slate: the icon cropped, a dark edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.03, 0.03, 0.035, 0.92 }, BorderColor = { 0.78, 0.72, 0.6, 0.85 }, EdgeSize = 1 },
    Highlight = { Color = { 0.30, 0.78, 0.80, 0.18 } },
    Pushed = { Color = { 0.30, 0.78, 0.80, 0.3 } },
  },
})
