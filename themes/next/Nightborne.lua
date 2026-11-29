local _, ns = ...

-- Races - Nightborne, for BetterBags Next: Suramar by night. Per the Warcraft wiki (warcraft.wiki.gg, read 2026-11-19): the
-- Nightborne "preserve much of the culture, architecture, and arcane traditions of the ancient Kaldorei Empire"; "beauty
-- and perfection are often the end goal"; "magic is woven into every aspect and discipline". Suramar City is "renowned
-- for its beauty, arcane culture, and institutions of learning", "strategically positioned on top of a series of ley
-- lines"; "Canals, bridges, and causeways connect the city's districts and different elevations." Of the Nightwell: "The
-- convergence of ley lines is what feeds its great power."; "Arcwine is the method by which the Nightborne imbibe the
-- Nightwell's energies". Arcwine is "wine imbued with the Nightwell's energies"; "One of its physical properties is that
-- it faintly glows."; "Imbibing even a sip causes nightborne eyes to shimmer." Ley lines are "like blood vessels carrying
-- arcane magic" and "tend to crystallize in the form of glowing purple mana crystals". Of the playable Nightborne:
-- "Glowing tattoos seem common among nightborne"; "The modern Nightborne crest features the dusk lily". The pages read
-- name no palette beyond the purple mana crystals, no building materials, no colour for the Nightwell, and no goblet or
-- glass (the arcwine page names bottles, casks, phials and flasks only): the gold, the midnight indigo, the filigree,
-- the goblet, the emblem and both animations are this theme's own; no game crest or art is copied (the emblem is not
-- the Nightborne crest: a crescent moon cradling a lily bud of this theme's own drawing), and no hanging banners or cloth.
--   At rest: a body of midnight-indigo stone, silk-smooth, carved with a very faint ogee lattice of arcane filigree and
--     crossed by a few faint ley veins, dark enough for pale moonlit text; down the inner side a slender gilded rail with
--     a thin channel of violet mana crystal, the ley line in it breathing, small crescent clasps, a gold tendril curling
--     down beside it; along the top an openwork gold arcade of pointed arches under little crescent moons, slender spires
--     between them crowned with violet orbs, a cut gem under each arch, glowing; along the bottom a slender gold rail with
--     a running scroll; gold-framed jewels of midnight enamel at the corners, a filigree knot and a violet crystal on each.
--     By the title the theme's own emblem: a gold crescent cradling a lily bud in violet enamel, in a slender gold ring, a
--     violet glow pulsing behind it. In the feather a Suramar lamppost, its violet orb of mana glowing in a gold
--     crescent; a cluster of mana crystals floating above, bobbing and glowing; a bottle of arcwine at the foot, faintly
--     glowing; arcane motes and pale lily petals drifting down the feather (and a few motes behind the items), a gust now
--     and then. Tabs of indigo stone, the chosen one violet enamel framed in gold with a ley line; buttons of old gold,
--     plain indigo, and crimson for danger.
--   Opening and closing (this addon's ns.Siphon, Siphon.lua): ley lines trace the window's outline in glowing violet,
--     meeting in a flare and the emblem's sigil, veins sweep down and the bag fills in from the lines; closing, it is
--     siphoned away in a swirling vortex into an arcwine goblet, which fills, glows, and fades into motes.
--   Display text in Italiana (titles; Santiago Orozco) and Forum (sections, tabs; Denis Masharov), fonts/nightborne, both
--     SIL Open Font License, Latin alphabets only, so other locales draw the client's font (Italiana has no "oe" ligature,
--     so French titles draw the client's font too); text a pale moonlit lavender, every line with a dark shadow.
-- The palette redefines BetterBags Default's names (Gold, Lavender, Text, Muted...) so everything this theme leaves to
-- Default follows. The art is tools/next_nightborne.py's; ornaments are drawn for a bag whose inner side is on the left
-- (the backpack) and BetterBags mirrors them for the bank.
local ART = ns.NEXT_TEXTURES .. "Nightborne\\"
local FONTS = ns.FONTS .. "nightborne\\"
-- The locales whose alphabets Forum covers (Latin); Italiana covers them but French (it lacks the "oe" ligature).
local LATIN = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }
local LATIN_TITLES = { "enUS", "enGB", "deDE", "esES", "esMX", "itIT", "ptBR" }

local DARK_SHADOW = { Color = "Shadow", X = 1, Y = -1 }

-- A role in Italiana (a high-contrast display face, for large text) or Forum (readable, for smaller text).
local function titled(size, color, shadow)
  return { File = FONTS .. "Italiana-Regular.ttf", Locales = LATIN_TITLES, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

local function cut(size, color, shadow)
  return { File = FONTS .. "Forum-Regular.ttf", Locales = LATIN, Size = size, Color = color,
    Shadow = shadow == nil and DARK_SHADOW or shadow }
end

-- A control in its art (old gold, indigo, crimson), in three pieces whatever its width.
local function plate(file, tint)
  return { Pieces = "Horizontal", Color = tint, Alpha = 1,
    Begin = { Texture = file, TexCoords = { 0, 12 / 128, 0, 1 }, Size = 12 },
    Middle = { Texture = file, TexCoords = { 12 / 128, 116 / 128, 0, 1 } },
    End = { Texture = file, TexCoords = { 116 / 128, 1, 0, 1 }, Size = 12 } }
end

-- The midnight stone, tiled at its own size, for every surface.
local function stone()
  return { Texture = "NightborneBody", Color = "White", Alpha = 1, HorizTile = true, VertTile = true }
end

-- The ley line breathing in its crystal channel. Pulse is an Alpha animation from its first value to its second and
-- back (BetterBags next/ornaments.lua, setProto:move, BOUNCE).
local LEY = { Pulse = { 0.35, 0.95 }, Period = 3.6 }

local TOP_FULL = { Point = "TOP", Height = 32, Tile = 128, SubLevel = 4, Sizes = "Full" }
local TOP_SMALL = { Point = "TOP", Height = 32, Tile = 128, Y = -8, Start = 20, End = 20, SubLevel = 4, Sizes = "Small" }

-- The top's gems and orbs glowing, slowly.
local function gems(point)
  local piece = { Texture = "NightborneGems", Color = "Arcane", BlendMode = "ADD",
    Motion = { Pulse = { 0.3, 0.9 }, Period = 2.8 } }
  for k, v in pairs(point) do
    piece[k] = v
  end
  return piece
end

-- The mana crystals float: Bob moves a piece up that far and back every Period (BetterBags next/ornaments.lua,
-- setProto:move, a Translation animation, BOUNCE); the glow bobs with them on the same period and pulses as it goes.
local CRYSTALS = { Point = "TOPINNER", Width = 56, Height = 56, X = -98, Y = 116, Layer = "BACKGROUND", Sizes = "Full" }

local function crystals(texture, extra)
  local piece = { Texture = texture }
  for k, v in pairs(CRYSTALS) do
    piece[k] = v
  end
  for k, v in pairs(extra) do
    piece[k] = v
  end
  return piece
end

ns.RegisterNextTheme({
  Name = "RacesNightborne",
  DisplayName = "Races - Nightborne",
  Description = "Suramar by night, midnight stone, slender gilded filigree and violet mana crystal: ley lines trace the "
    .. "bag's outline in glowing violet as it opens; closing, it is siphoned away into a goblet of arcwine.",

  Palette = {
    Body = { 0.09, 0.07, 0.15, 1 },
    Stone = { 0.09, 0.07, 0.15, 1 },
    StoneLight = { 0.58, 0.54, 0.72, 1 },
    StoneShade = { 0.02, 0.015, 0.05, 1 },
    -- A faint violet wash of arcane light over the top of the body, blended.
    Wash = { 0.62, 0.36, 0.95, 0.05 },
    Feather = { 0.03, 0.025, 0.06, 0.9 },
    -- The theme's own: midnight indigo, violet mana crystal, its glow, pale ley blue, gold, the moon's pale light, arcwine.
    Midnight = { 0.09, 0.07, 0.15, 1 },
    Indigo = { 0.2, 0.14, 0.36, 1 },
    Violet = { 0.62, 0.36, 0.95, 1 },
    Arcane = { 0.82, 0.58, 1, 1 },
    Ley = { 0.55, 0.78, 1, 1 },
    Moon = { 0.92, 0.9, 1, 1 },
    Wine = { 0.85, 0.35, 0.95, 1 },
    White = { 1, 1, 1, 1 },
    -- Gilded gold where Default is gold, violet where it is lavender.
    Gold = { 0.95, 0.8, 0.45, 1 },
    GoldLight = { 1, 0.92, 0.66, 1 },
    GoldDeep = { 0.66, 0.5, 0.22, 1 },
    Lavender = { 0.82, 0.58, 1, 1 },
    Text = { 0.92, 0.9, 1, 1 },
    TextSoft = { 0.8, 0.77, 0.9, 1 },
    Muted = { 0.6, 0.57, 0.72, 1 },
    Alarm = { 1, 0.45, 0.52, 1 },
    SearchHint = { 0.66, 0.63, 0.78, 1 },
    Shadow = { 0.01, 0.005, 0.03, 0.9 },
    Tab = { 0.07, 0.055, 0.12, 0.95 },
    TabSelected = { 0.3, 0.14, 0.5, 0.97 },
    Card = { 0.06, 0.045, 0.11, 0.98 },
    Scrim = { 0.01, 0.005, 0.03, 0.5 },
    SearchFill = { 0.04, 0.03, 0.08, 0.95 },
    SearchFillFocus = { 0.06, 0.045, 0.11, 0.97 },
    ButtonIcon = { 0.92, 0.9, 1, 1 },
    Art = { 1, 1, 1, 1 },
    Bead = { 1, 0.92, 0.66, 1 },
    Warbank = { 0.55, 0.78, 1, 1 },
    WarbankWash = { 0.15, 0.3, 0.55, 0.18 },
    Guild = { 0.46, 0.78, 0.5, 1 },
    GuildWash = { 0.16, 0.38, 0.2, 0.18 },
    ControlFill = { 0.04, 0.03, 0.08, 1 },
    ControlHover = { 0.08, 0.06, 0.14, 1 },
    ControlPressed = { 0.025, 0.02, 0.05, 1 },
    Track = { 0.28, 0.2, 0.42, 1 },
    Danger = { 0.62, 0.1, 0.18, 1 },
    Emerald = { 0.46, 0.78, 0.5, 1 },
    Sidebar = { 0.92, 0.9, 1, 0.05 },
    Gain = { 0.55, 0.88, 0.6, 1 },
    Capped = { 1, 0.45, 0.52, 1 },
    Unaffordable = { 1, 0.45, 0.52, 1 },
  },

  Textures = {
    NightborneBody = ART .. "body.png",
    NightborneFrame = ART .. "frame.png",
    NightborneFrameOuter = ART .. "frame_outer.png",
    NightborneLeySide = ART .. "ley_side.png",
    NightborneLeySideOuter = ART .. "ley_side_outer.png",
    NightborneTop = ART .. "top.png",
    NightborneGems = ART .. "gems.png",
    NightborneBase = ART .. "base.png",
    NightborneCrest = ART .. "crest.png",
    NightborneGlow = ART .. "glow.png",
    NightborneLamp = ART .. "lamp.png",
    NightborneLampGlow = ART .. "lamp_glow.png",
    NightborneCrystals = ART .. "crystals.png",
    NightborneCrystalsGlow = ART .. "crystals_glow.png",
    NightborneBottle = ART .. "bottle.png",
    NightborneBottleGlow = ART .. "bottle_glow.png",
    NightborneMote = ART .. "mote.png",
    NightborneGlint = ART .. "glint.png",
    NightborneEmber = ART .. "ember.png",
    NightbornePetal = ART .. "petal.png",
    NightborneCornerTL = ART .. "corner_tl.png",
    NightborneCornerTR = ART .. "corner_tr.png",
    NightborneCornerBL = ART .. "corner_bl.png",
    NightborneCornerBR = ART .. "corner_br.png",
    NightborneTab = ART .. "tab.png",
    NightborneTabSelected = ART .. "tab_selected.png",
    NightborneButton = ART .. "button.png",
    NightborneButtonPlain = ART .. "button_plain.png",
    NightborneButtonDanger = ART .. "button_danger.png",
    NightborneEdge = ART .. "edge.png",
    NightborneLine = ART .. "line.png",
    -- The siphon engine's art (opening and closing).
    NightborneGoblet = ART .. "goblet.png",
    NightborneWine = ART .. "wine.png",
    NightborneMeniscus = ART .. "meniscus.png",
    NightborneGobletGlow = ART .. "goblet_glow.png",
    NightborneTrail = ART .. "trail.png",
    NightborneHead = ART .. "head.png",
    NightborneFlare = ART .. "flare.png",
    NightborneSigil = ART .. "sigil.png",
    NightborneStream = ART .. "stream.png",
  },

  FontShadow = DARK_SHADOW,
  Fonts = {
    Title = titled(26, "Text"),
    Section = cut(15, "Text"),
    SectionRecent = cut(15, "Gold"),
    SectionFree = cut(14, "Muted"),
    Count = { Color = "Muted" },
    Tab = cut(14, "Text"),
    TabSelected = cut(14, "GoldLight"),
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
    LinkHover = { Color = "Ley" },
    MenuItem = { Color = "Text" },
    MenuItemSelected = { Color = "Gold" },
    DialogTitle = titled(22, "Gold"),
    DialogText = { Color = "TextSoft" },
    TopTab = cut(15, "Muted", false),
    TopTabHover = cut(15, "TextSoft", false),
    TopTabSelected = cut(15, "Gold", false),
    SettingsBrand = titled(26, "Text"),
    SettingsNavGroup = cut(14, "Gold", false),
    SettingsNav = { Color = "TextSoft" },
    SettingsNavHover = { Color = "Text" },
    SettingsNavSelected = { Color = "Text" },
    SettingsVersion = { Color = "Muted" },
    SettingsTitle = titled(29, "Text"),
    SettingsDescription = { Color = "TextSoft" },
    SettingsSection = cut(15, "Gold", false),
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
    -- The title starts past the emblem (a full bag) and the corner jewel (a small one).
    TitleInset = 16,
  },

  Motion = {
    -- The siphon engine overlays the panel, so the plain slide under it is quick; sections settle into place softly.
    Time = { Open = 0.3, Close = 0.2, Cascade = 0.4, Stagger = 0.035 },
    Ease = { Cascade = "outCubic" },
    Rise = 10,
  },

  Panel = {
    Fill = stone(),
    Feather = { Color = "Feather" },
    Wash = { Height = 160, BlendMode = "BLEND" },
    Edge = false,
    DropGlow = { Color = "Violet", Alpha = 0.16, BlendMode = "ADD" },
    Ornaments = {
      -- A full bag: the gilded rail down its inner side over its edge, the ley line breathing in its crystal channel; the
      -- gold arcade inside its top, its gems glowing; the scrolled rail along its bottom; by the title the emblem, a
      -- violet glow pulsing behind it.
      { Texture = "NightborneFrame", Point = "INNER", Width = 32, Tile = 128, X = -16, SubLevel = 2, Sizes = "Full" },
      { Texture = "NightborneLeySide", Point = "INNER", Width = 32, Tile = 128, X = -16, Color = "Violet",
        BlendMode = "ADD", SubLevel = 3, Sizes = "Full", Motion = LEY },
      { Texture = "NightborneTop", Point = "TOP", Height = 32, Tile = 128, SubLevel = 3, Sizes = "Full" },
      gems(TOP_FULL),
      { Texture = "NightborneBase", Point = "BOTTOM", Height = 16, Tile = 128, SubLevel = 3, Sizes = "Full" },
      { Texture = "NightborneGlow", Point = "TOPINNER", Width = 96, Height = 96, X = -48, Y = -16, Color = "Violet",
        BlendMode = "ADD", SubLevel = 4, Sizes = "Full", Motion = { Pulse = { 0.2, 0.55 }, Period = 3.2 } },
      { Texture = "NightborneCrest", Point = "TOPINNER", Width = 62, Height = 62, X = -31, Y = 1, SubLevel = 6,
        Sizes = "Full" },
      -- In the feather: a cluster of mana crystals floating, bobbing and glowing, a soft violet light round it; a Suramar
      -- lamppost, its orb glowing; a bottle of arcwine at the foot, faintly glowing.
      { Texture = "NightborneGlow", Point = "TOPINNER", Width = 120, Height = 120, X = -130, Y = 84, Color = "Violet",
        BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full",
        Motion = { Pulse = { 0.15, 0.4 }, Period = 5 } },
      crystals("NightborneCrystals", { SubLevel = 6, Motion = { Bob = 4, Period = 5 } }),
      crystals("NightborneCrystalsGlow", { Color = "Arcane", BlendMode = "ADD", SubLevel = 7,
        Motion = { Bob = 4, Pulse = { 0.3, 0.8 }, Period = 5 } }),
      { Texture = "NightborneGlow", Point = "BOTTOMINNER", Width = 96, Height = 96, X = -114, Y = -92, Color = "Violet",
        BlendMode = "ADD", Layer = "BACKGROUND", SubLevel = 5, Sizes = "Full",
        Motion = { Pulse = { 0.3, 0.6 }, Period = 3.4 } },
      { Texture = "NightborneLamp", Point = "BOTTOMINNER", Width = 40, Height = 160, X = -86, Y = -4, Layer = "ARTWORK",
        SubLevel = 1, Sizes = "Full" },
      { Texture = "NightborneLampGlow", Point = "BOTTOMINNER", Width = 40, Height = 160, X = -86, Y = -4,
        Color = "Arcane", BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 2, Sizes = "Full",
        Motion = { Pulse = { 0.55, 1 }, Period = 3.4 } },
      { Texture = "NightborneBottle", Point = "BOTTOMINNER", Width = 28, Height = 56, X = -44, Y = -4, Layer = "ARTWORK",
        SubLevel = 3, Sizes = "Full" },
      { Texture = "NightborneBottleGlow", Point = "BOTTOMINNER", Width = 28, Height = 56, X = -44, Y = -4,
        Color = "Wine", BlendMode = "ADD", Layer = "ARTWORK", SubLevel = 4, Sizes = "Full",
        Motion = { Pulse = { 0.25, 0.6 }, Period = 4.4 } },
      -- A jewel where the rail meets the bottom rail.
      { Texture = "NightborneCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 5,
        Sizes = "Full" },
      -- A small bag: the rail down both sides (the outer side its own art, lit from the top left), their ley lines
      -- breathing; the arcade along its top, its gems glowing; the scrolled rail along its bottom; a jewel at each corner
      -- over the ends.
      { Texture = "NightborneFrame", Point = "INNER", Width = 32, Tile = 128, X = -16, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "NightborneLeySide", Point = "INNER", Width = 32, Tile = 128, X = -16, Start = 20, End = 20,
        Color = "Violet", BlendMode = "ADD", SubLevel = 3, Sizes = "Small", Motion = LEY },
      { Texture = "NightborneFrameOuter", Point = "OUTER", Width = 32, Tile = 128, X = -16, Start = 20, End = 20,
        SubLevel = 2, Sizes = "Small" },
      { Texture = "NightborneLeySideOuter", Point = "OUTER", Width = 32, Tile = 128, X = -16, Start = 20, End = 20,
        Color = "Violet", BlendMode = "ADD", SubLevel = 3, Sizes = "Small", Motion = LEY },
      { Texture = "NightborneTop", Point = "TOP", Height = 32, Tile = 128, Y = -8, Start = 20, End = 20, SubLevel = 3,
        Sizes = "Small" },
      gems(TOP_SMALL),
      { Texture = "NightborneBase", Point = "BOTTOM", Height = 16, Tile = 128, Y = 4, Start = 20, End = 20,
        SubLevel = 3, Sizes = "Small" },
      { Texture = "NightborneCornerTL", Point = "TOPINNER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 5,
        Sizes = "Small" },
      { Texture = "NightborneCornerTR", Point = "TOPOUTER", Width = 44, Height = 44, X = -12, Y = -12, SubLevel = 5,
        Sizes = "Small" },
      { Texture = "NightborneCornerBL", Point = "BOTTOMINNER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 5,
        Sizes = "Small" },
      { Texture = "NightborneCornerBR", Point = "BOTTOMOUTER", Width = 44, Height = 44, X = -12, Y = 12, SubLevel = 5,
        Sizes = "Small" },
    },
    -- Arcane motes and pale lily petals drifting down the feather on a breeze, out into the world, a few motes behind the
    -- items, a gust now and then (BetterBags' NextSnow: flakes only fall). Appearance > Animation > Snow, Leaves and
    -- Stars turns them off.
    Snow = {
      Flakes = {
        { Where = "Feather", Texture = "NightborneMote", Count = 10, Size = { 4, 8 }, Fall = { 5, 12 }, Drift = 8,
          Wobble = { 6, 0.4 }, Alpha = { 0.35, 0.85 }, Colors = { "Arcane", "Ley", "Violet" }, BlendMode = "ADD" },
        { Where = "Feather", Texture = "NightborneGlint", Count = 5, Size = { 7, 12 }, Fall = { 4, 9 }, Drift = 6,
          Wobble = { 5, 0.35 }, Alpha = { 0.35, 0.75 }, Colors = { "Moon", "Arcane" }, BlendMode = "ADD" },
        { Where = "Feather", Texture = "NightbornePetal", Count = 5, Size = { 7, 11 }, Fall = { 8, 16 }, Drift = 12,
          Wobble = { 8, 0.5 }, Spin = 90, Alpha = { 0.55, 0.85 }, Colors = { "White" } },
        { Where = "Body", Texture = "NightborneMote", Count = 4, Size = { 4, 7 }, Fall = { 4, 9 }, Drift = 5,
          Wobble = { 5, 0.3 }, Alpha = { 0.1, 0.22 }, Colors = { "Arcane", "Ley" }, BlendMode = "ADD" },
        { Where = "Body", Texture = "NightborneGlint", Count = 2, Size = { 6, 9 }, Fall = { 4, 8 }, Drift = 5,
          Wobble = { 5, 0.3 }, Alpha = { 0.08, 0.18 }, Colors = { "Moon" }, BlendMode = "ADD" },
      },
      Gusts = { Every = 18, Time = 2.6, Strength = 48 },
    },
    -- Opening (ley lines trace the window's outline in glowing violet) and closing (siphoned away into an arcwine goblet):
    -- this addon's Siphon, themes/next/Siphon.lua.
    Siphon = {
      Open = {
        Reveal = { 0.76, 0.95 },
        Away = { 0.95, 1.1 },
        Margin = 40,
        Spark = { Texture = "NightborneHead", Color = "Arcane", Size = 48, Time = { 0, 0.1 } },
        Lines = { Texture = "NightborneTrail", Head = "NightborneHead", Color = "Arcane", Width = 24, Trail = 1,
          Time = { 0.03, 0.42 }, Glow = 0.9, HeadSize = 40 },
        Flare = { Texture = "NightborneFlare", Sigil = "NightborneSigil", Color = "Arcane", SigilColor = "Gold",
          Size = 120, Time = { 0.42, 0.62 } },
        Veins = { Texture = "NightborneTrail", Color = "Ley", Count = 5, Width = 8, Time = { 0.42, 0.64 } },
        Fill = { Texture = "NightborneBody", Color = "White", Tile = 256, Cell = 64, Time = { 0.3, 0.74 },
          Tint = "Violet" },
        Motes = { Texture = "NightborneMote", Colors = { "Arcane", "Ley", "Gold" }, Count = 22, Size = { 8, 18 },
          Life = { 0.4, 0.8 }, Drift = 60 },
      },
      Close = {
        Hide = 0.3,
        Vanish = { 0.12, 0.3 },
        Margin = 40,
        Body = { Texture = "NightborneBody", Color = "White", Tile = 256, In = { 0, 0.12 }, Cell = 56, Jitter = 0.25 },
        Goblet = { Texture = "NightborneGoblet", Glow = "NightborneGobletGlow", Color = "White", GlowColor = "Arcane",
          Size = 120, MaxShare = 0.5, Mouth = { 0.16, 0.08, 0.84 }, Bowl = { 0.10, 0.46 }, Foot = 0.96, In = { 0, 0.2 },
          Out = { 1.45, 1.65 } },
        Siphon = { Time = { 0.3, 1.2 }, Turns = 2, Stretch = 1.8, Tint = "Wine", Wisp = "NightborneMote" },
        Stream = { Texture = "NightborneStream", Color = "Wine", Width = 10, Time = { 0.32, 1.25 } },
        Wine = { Texture = "NightborneWine", Meniscus = "NightborneMeniscus", Color = "White", MeniscusColor = "Moon" },
        Glow = { Time = { 1.2, 1.45 }, Shimmer = 0.3, Gleam = "NightborneHead", GleamColor = "Moon" },
        Motes = { Texture = "NightborneMote", Colors = { "Arcane", "Wine", "Gold" }, Count = 30, Size = { 5, 12 },
          Life = { 0.4, 0.8 }, Rise = 70 },
      },
    },
  },

  Header = {
    TitleGlow = { Texture = "Glow", Color = "Violet", Alpha = 0.16, X = 24, Y = 14, BlendMode = "ADD" },
    -- A thin gold line out of the window, and a mote of arcane light gliding in along it.
    Ribbon = { Length = 300, Thickness = 2, Color = "Gold", BlendMode = "BLEND",
      Glow = { { 0, 0.9 }, { 2, 0.25 }, { -2, 0.25 } } },
    Spark = { Texture = "NightborneGlint", Size = 22, Growth = 8, Color = "Arcane", BlendMode = "ADD" },
    Cloud = false,
    Buttons = { Color = "Text", HoverColor = "Arcane", ArtColor = "Art", ArtHoverColor = "White" },
  },

  Search = {
    Edge = { Color = "Gold", Size = 1, Idle = 0.3, Hover = 0.55, Focus = 0.9 },
    Icon = { Color = "SearchHint", Idle = 0.85, Active = 1, FocusColor = "Arcane" },
  },

  Sections = {
    Line = { Color = "Gold", From = 0.5, To = 0, Size = 1 },
    Highlight = { Color = "Violet", From = 0.08, To = 0 },
  },

  Tabs = {
    Fill = { Texture = "NightborneTab", Color = "White", Alpha = 1 },
    SelectedFill = { Texture = "NightborneTabSelected", Color = "White", Alpha = 1 },
    Indicator = false,
    Glow = { Color = "Violet", BlendMode = "ADD", Drop = 0.3, Pulse = 0.8 },
  },

  Footer = {
    Line = { Color = "Gold", Inner = 0.1, Outer = 0.5, Size = 1 },
  },

  -- Arcane motes, gold and moonlight.
  Sparkles = {
    Texture = "NightborneEmber",
    BlendMode = "ADD",
    Colors = { "Arcane", "Violet", "GoldLight", "Ley" },
    TwinkleSpeed = 4,
    TwinkleDepth = 0.5,
    Shrink = 0.3,
  },

  Chain = { Color = "Gold", BeadColor = "GoldLight", KnotColor = "Violet" },

  Drag = { Shadow = { Color = "Black", Alpha = 0.45 } },

  Dock = {
    Card = stone(),
    Glow = { Color = "Violet" },
  },

  Currency = {
    Bar = { Track = { Color = "Text", Alpha = 0.15 }, Fill = { Color = "Gold", Alpha = 0.8 },
      Capped = { Color = "Danger" } },
    Hover = { Color = "Text", Alpha = 0.06 },
    Drop = { Color = "Violet", Alpha = 0.4 },
    Slot = { Color = "Text" },
    Tracker = {
      Fill = stone(),
      Edge = { Color = "GoldDeep", Alpha = 0.7 },
    },
  },

  Settings = {
    Fill = stone(),
    Wash = false,
    Edge = { Color = "GoldDeep", Alpha = 0.7 },
    Sidebar = { Fill = { Color = "Text", Alpha = 0.05 }, Line = { Color = "GoldDeep", Alpha = 0.6 } },
    Brand = { IconColor = "Gold", Line = { Color = "Gold", Alpha = 0.5 } },
    Search = { IconColor = "Text" },
    Back = { IconColor = "Text" },
    Nav = {
      Indicator = { Color = "Violet" },
      SelectedFill = { Color = "Indigo", Alpha = 0.6 },
      HoverFill = { Color = "Text", Alpha = 0.06 },
    },
    Header = { Close = { Color = "Text", HoverColor = "Arcane" } },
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
      Indicator = { Color = "Violet" },
      SelectedFill = { Color = "Indigo", Alpha = 0.6 },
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
      ThumbHover = { Color = "Gold", Alpha = 0.9 }, ThumbDrag = { Color = "Violet", Alpha = 0.9 },
    },
    Toggle = {
      On = { Color = "Indigo", Alpha = 0.95 }, Edge = { Color = "GoldDeep", Alpha = 0.7 },
      Knob = { Color = "Text" }, KnobOn = { Color = "Gold" }, Hover = { Color = "Text", Alpha = 0.07 },
    },
    Button = {
      Plain = {
        Fill = plate("NightborneButtonPlain", { 0.92, 0.92, 0.92, 1 }),
        HoverFill = plate("NightborneButtonPlain", "White"),
        PressedFill = plate("NightborneButtonPlain", { 0.78, 0.78, 0.78, 1 }), Edge = false, HoverEdge = false,
      },
      Primary = {
        Fill = plate("NightborneButton", { 0.88, 0.88, 0.88, 1 }), HoverFill = plate("NightborneButton", "White"),
        PressedFill = plate("NightborneButton", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
      Danger = {
        Fill = plate("NightborneButtonDanger", { 0.88, 0.88, 0.88, 1 }),
        HoverFill = plate("NightborneButtonDanger", "White"),
        PressedFill = plate("NightborneButtonDanger", { 0.72, 0.72, 0.72, 1 }), Edge = false, HoverEdge = false,
      },
    },
    Input = { Edge = { Color = "StoneLight" } },
    Slider = { Fill = { Color = "Gold" }, Thumb = { Color = "GoldDeep" }, ThumbHover = { Color = "White" } },
    Dropdown = { Edge = { Color = "StoneLight" }, Chevron = { Color = "Text" } },
    Menu = {
      Fill = stone(),
      Edge = { Color = "GoldDeep", Alpha = 0.7 },
      HoverFill = { Color = "Indigo", Alpha = 0.6 },
      Check = { Color = "Gold" },
    },
    Swatch = { Edge = { Color = "Text", Alpha = 0.5 }, HoverEdge = { Color = "Text", Alpha = 0.9 } },
    TopTabs = { Indicator = { Color = "Violet" }, Line = { Color = "GoldDeep", Alpha = 0.6 } },
    ItemGrid = {
      CommonEdge = { Color = "Text", Alpha = 0.3 },
      Hover = { Color = "Violet", Alpha = 0.14 },
    },
    Dialog = {
      Card = stone(),
      Edge = { Color = "GoldDeep", Alpha = 0.7 },
    },
  },

  Vendor = {
    Highlight = { 0.62, 0.36, 0.95, 0.12 },
    CardFill = { 0.92, 0.9, 1, 0.04 },
    CardHover = { 0.92, 0.9, 1, 0.08 },
  },

  -- Item buttons set into the stone: the icon cropped, a dark edge, an item's quality on its icon's border.
  ItemButton = {
    Icon = { Inset = 1, TexCoords = { 0.08, 0.92, 0.08, 0.92 } },
    Backdrop = { Color = { 0.02, 0.015, 0.045, 0.92 }, BorderColor = { 0.8, 0.66, 0.36, 0.85 }, EdgeSize = 1 },
    Highlight = { Color = { 0.82, 0.58, 1, 0.18 } },
    Pushed = { Color = { 0.82, 0.58, 1, 0.3 } },
  },
})
