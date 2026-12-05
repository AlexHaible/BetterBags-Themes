local _, ns = ...

---@class BetterBags: AceAddon
local addon = LibStub('AceAddon-3.0'):GetAddon('BetterBags', true)

-- A BetterBags without Next has no NextStyle: no hunt then, and HeraldHooks, finding no engine, leaves every panel alone.
---@class NextStyle: AceModule
local style = addon and addon:GetModule('NextStyle', true)
if style == nil then
  return
end

-- ns.Hunt opens a Next panel as spirit wolves howl while the window is stretched on a hide frame: four bleached bone
-- poles drop into place round the body in one sweep and are lashed at the corners with sinew knots; sinew laces shoot
-- from the frame to the hide's hem; the hide (the body's own art) is pulled out from a small, slack, wrinkled sheet near
-- the middle to the body's rect, springing taut with a little overshoot, its tint going from deep rawhide to white; two
-- spirit wolves rise out of the grass at the bottom corners and lift their heads to howl, arcs of sound rising from their
-- muzzles, spirit wisps drifting up. It closes the panel as it is torn down and carried away by a pack of charging spirit
-- wolves: the laces snap and whip loose and the hide shudders; the pack charges across the body in lanes, each wolf
-- seizing the torn pieces of hide in its lane in its jaws and dragging them away flapping; the pieces no wolf takes tear
-- free once the last wolf has passed and flutter down; the bone frame is knocked down and topples; dust and torn grass
-- are kicked up (Panel.Hunt; the Races - Mag'har Orc theme).
-- The sibling of Herald.lua ... Avalanche.lua: the same contract, driven by HeraldHooks, the same means (pooled 1 x 1
-- quads on its own layer, DIALOG level 55, over every panel, their corners moved with SetVertexOffset; the calls
-- Avalanche makes: style:TexturePath and style:RGBA (BetterBags next/style.lua: RGBA at line 172, TexturePath at 202),
-- SetTexture with both wrap modes (CLAMP and REPEAT, the client's WRAPMODE values, Blizzard_SharedXML/UI.xsd),
-- SetBlendMode, SetVertexColor, SetVertexOffset, SetTexCoord's eight numbers, SetDrawLayer, SetSnapToPixelGrid and
-- SetTexelSnappingBias; the body's rect only through panel:BodyRect(), its side through panel.side). Its one gradient
-- is each torn piece's rim (SetGradient VERTICAL with style:CreateColor, BetterBags next/style.lua line 188, as
-- Stampede's drawKodo): the client colours a gradient by vertex slot (VERTICAL: its first colour on the LL and LR slots,
-- its second on UL and UR, as BetterBags' wash, next/panel.lua paintWash), and quad moves corners between slots (a
-- mirrored panel's, a concave piece's), so quad says where each corner landed and the rim's colours are set from that:
-- the slots higher on the screen the brighter. take hands a pooled texture out with SetVertexColor, which clears a
-- gradient (warcraft.wiki.gg Region:SetVertexColor), so no rim's gradient reaches the next part that texture draws.
-- Nothing is cut: every moving thing's path ends inside the body grown by Margin.
--
-- Art is drawn for a panel on the right of the screen, whose inner side (away from its screen edge) is the body's left.
-- On a panel on the left everything is mirrored about the middle of the body, the art of what tiles the body (from
-- where the panel's own fill starts, FillRect) kept the right way round. Every canvas position is data: the bone's Band
-- and EndAt, the wolves' Paws and Muzzle, the pack's Jaws, and the flipbooks' Frames.
--
-- Every fade is by time (at least FADE_TIME, over several frames at 30 a second: the Tauren reviews), never from nothing
-- to full in a frame; where two fades meet the gentler is taken (their least), never their product. Every eased growth
-- (a bone, a knot, the laces' sag, the hide, a wolf's rise) is at least PANEL_FADE long (Check), so no part grows by
-- more than 0.35 of its size a frame at 30 a second. Everything travelling (a bone's tip, every vertex of the hide, a
-- lace's end, a wolf, a ring, a carried or fluttering piece, a toppling bone's far corner, a whipping cord, a mote) is
-- bounded in its whole speed, across and down together, by TRAVEL_SPEED (scaled): the bones and the hide are drawn out
-- where they would be faster (the hide's delay shifting Away), the rest thrown slower. Nothing is cut at the body grown
-- by Margin: what moves ends its path inside it and fades evenly by time over FADE_TIME before its path ends (the Troll
-- frog's rule). A body of nothing draws nothing out of it and divides by nothing.
--
-- Opening (Stretch):
--   The bones (Bones): Texture (bone.png, 256 x 32: a pole seamless left to right, its bone on Band of the canvas's
--     height) and End (bone_end.png, 64 x 32: its knobbly end, the bone from the left, its joint ending EndAt across),
--     Width wide (the canvas Width / Band tall, held to a quarter of the room). Four poles round the body Over outside
--     it (less where the room has no space: inside it at Margin 0, and on a full panel's top, bottom and outer side,
--     the screen's edges: the room is the body grown by Margin on the screen), each reaching e past the crossings
--     (as far again, held in): the inner side up, the top from inner to outer, the outer side down, the bottom from
--     outer to inner, each Stagger after the last (one sweep round). Each grows from its tail along its side over Time
--     (drawn out to 2 (L + overshoot + drop) / TRAVEL_SPEED where faster): BONE_REACH of it by smoothstep to
--     BONE_OVERSHOOT (scaled, held in) past its length, then back onto it (a landing), dropping in from BONE_DROP of its
--     canvas's height outside (held in) as it grows: weight. Its art's u is a fixed function of the distance from its
--     tail (a repeat every BONE_ASPECT of the canvas's height), so no seam moves; its knobbly End at the growing tip
--     (its joint on the tip; the tip never behind EndAt of the knob, which grows by smoothstep over PANEL_FADE), a
--     mirrored End at its tail. In over FADE_TIME.
--   The knots (Knots): Texture, Size across, at each crossing once both its bones have reached it, growing from
--     KNOT_FROM of its size and turning a quarter turn into place by smoothstep over Time; in over FADE_TIME.
--   The hide (Hide): the body's own art (Texture, Tile: the body art's file size, as the panel's fill tiles it) on a
--     mesh of cells about square (at most Cells, at most HIDE_CELLS), drawn on quads from shared vertices. It starts
--     Start of the body's size about its middle, slack: its four corners off their places by up to CORNER_SLACK x Slack
--     of the sheet's least side, every vertex off its even place in the sheet by up to Slack / 2 of a cell along each way
--     (those on an edge only along it, so its edges stay straight between the corners and never fold: Check holds Slack
--     under a half). Over Time (drawn out where a vertex would pass TRAVEL_SPEED: the run's delay) it is pulled out to
--     the body's rect, HIDE_REACH of it by smoothstep to Overshoot past it (held in by Margin, and inside its frame: no
--     lace's hole passes its bone), then springing back onto it, the slack gone by HIDE_REACH. Its tint goes by smoothstep over the same from Tint to its Color, each cell
--     shaded by FOLD of its own fold while it is slack. In over FADE_TIME from Time's start.
--   The hem (Hide.Hem): hem.png (256 x 32: the hide's edge across its middle, the hide below) along each side of the
--     hide, HemWidth wide, from corner to corner (its edges are straight), its art's u along the side at rest; as the
--     hide.
--   The laces (Laces): Texture (lace.png, 64 x 16: a cord on its middle LACE_BAND, a repeat every LACE_ASPECT of its
--     height), Count a side, Width thick, each from its hole on a bone (Count evenly along the body's side) to its point
--     on the hide's hem (as far along the hide's side, LACE_HOLE of the hem's width in): following both. Each shoots out
--     from the frame, by smoothstep (at least PANEL_FADE, longer where its end would pass TRAVEL_SPEED), once its bone has
--     reached its hole and from Time's start, sagging LACE_SAG of its length (two quads, the middle sagging down, or
--     sideways for a cord across the top or bottom) and pulled taut by smoothstep by Time's end (at least PANEL_FADE
--     after it began). In over FADE_TIME.
--   The wolves (Wolves): Texture (wolf_howl.png: Frames square drawings side by side of a wolf sitting, facing right,
--     head level to howling), Size across (at most the room), Count of them at Places in turn (BOTTOMINNER, BOTTOMOUTER,
--     TOPINNER, TOPOUTER: inner is the side away from the panel's screen edge), their Paws WOLF_OUT of their size outside
--     the body's side (held in by Margin) and WOLF_DOWN below its bottom (above its top), facing out from the middle.
--     Each rises Rise (scaled, held in) by smoothstep over WOLF_RISE (longer where faster than half TRAVEL_SPEED) from
--     Time's start, coming in over the longer of FADE_TIME and most of its rise; then lifts its head through its frames
--     at FrameRate, reaching the last (the howl) as the hide springs taut (HIDE_REACH of its time), and fades out over
--     FADE_TIME by Time's end.
--   The rings (Rings): Count arcs of sound (Texture, a ring's top half) from each wolf's muzzle (Muzzle on its last
--     frame) as it howls, Every apart, each living Life: rising up and out (RING_RISE a second, RING_OUT out for one
--     up), turned RING_TILT toward where it looks, widening from Size's least to its most, in over FADE_TIME, whole to
--     RING_HOLD of its life and out over the rest; held in the body grown by Margin at both ends of its way (by its size there).
--   The wisps (Wisps): Count spirit motes (ADD), half spun off the knots as they are tied and half off the howls' rings
--     (all from whichever there is), rising Rise and slowing, turning, in and out over FADE_TIME (its way ending inside
--     the body grown by Margin).
--   The panel shows under it over Reveal; the frame, the laces and the hide fade over Away (shifted by the run's delay),
--     the theme's own rest art in their place.
--
-- Closing (Hunt; the panel fades over Vanish and hides at Hide):
--   The body (Body): its own art (Tile) over In (linear, at least FADE_TIME: it covers the panel's items), where it lies,
--     as a lattice of torn pieces about Cell across (at most MAX_CELLS, larger when needed; one for a body of nothing),
--     their inner corners moved up to Jitter of a piece (those on an edge only along it), so they tile the body exactly.
--     Each has a rim under it (Rim: art, its whole art round the piece; RimColor, lighter rawhide; RimWidth, scaled), its
--     corners RimWidth out from the piece's middle (ragged as the piece), a VERTICAL gradient from RIM_SHADE of its
--     colour at its bottom to its colour at its top (lit from the top), as strong as its piece: torn rawhide that shows
--     against the dark. (The body's own art is dark and a vertex colour only darkens, so the light comes from the rim.)
--     The rims come in over FADE_TIME from In's end, once the pieces over them are whole (sooner, they showed through
--     them as a lattice).
--   The bones (Bones): the frame (as the open's, at rest) in over In; each knocked down as the pack hits it over Time
--     (the From side's first, the top, the bottom, the far side's last): it topples about the end the pack runs toward
--     (a side's bottom), its far end swinging in over the body (Spin radians a second a second, held to TRAVEL_SPEED at
--     its far corner) and drops (Fall, scaled, likewise), its way ending where it would leave the body grown by Margin
--     or BONE_LIFE later (drawn out to 2 FADE_TIME, slower, where sooner), fading over the FADE_TIME before. With
--     Sides (by the panel's size, Full or Small: panel:IsSmall()) the frame starts where the theme's own rest frame is:
--     a bone along each side it names from corner to corner, its middle line At outside the body (negative inside),
--     Width thick (held as Over is: no further out than the body grown by Margin holds, no further in than its middle);
--     none on a side it leaves out (a full bag's outer side). Without, Over outside all round. With Knot
--     (art, KnotSize across), a knot at each crossing, in over In, dropping (Fall) and fading over 2 FADE_TIME once the
--     first of its two bones is knocked; with Corners (by size), only at the corners it names (where the rest art has a
--     corner piece).
--   The snap (Snap): Laces cords (Texture, Width thick) round the sides from the frame to their holes in the hide, in
--     over In (each at least CORD_MIN long: its hole moved into the hide past a bone that sits inside the body; only on
--     the sides the frame has a bone on); each snaps at its own time over Time (Check: from In's middle, so each is at
--     least half seen): its hole end whips round its frame end (Whip radians, by smoothstep over WHIP_TIME, longer where faster than TRAVEL_SPEED)
--     recoiling CORD_RECOIL of its length, fading over CORD_OUT; a puff of hide dust at the first of them. The hide
--     shudders where it lies (Tremble, scaled, at most half the Margin), every piece still in place by one offset (so
--     shared corners stay shared), building from Time's start to the pack's.
--   The pack (Pack): Count spirit wolves (Texture, wolf_run.png: Frames square drawings of a wolf galloping, facing
--     right, its Jaws where it carries a piece), each between Size across, in Lanes down the body (at most MAX_PACK),
--     setting off over Time (spread so the last can cross by its end), each charging from its From side (OUTER: from the
--     panel's screen edge, out past its inner side; INNER the other way) from just inside the body grown by Margin to
--     just inside it on the far side: from a standstill up to Speed (scaled, at most PACK_SPEED of TRAVEL_SPEED) over
--     PACK_ACC, galloping through its frames at FrameRate, bounding PACK_BOB of its size once a stride, facing its way;
--     in over FADE_TIME from its start and out over the FADE_TIME before its way ends (so a pack wolf is seen at half its
--     strength or more over the body when the Margin is wide enough: the shipped numbers are).
--   The scraps (Scraps): each piece belongs to the lane its middle lies in; the wolves of a lane, in the order they set
--     off, take up to CARRY_MOST pieces each in the order they reach them. A piece is seized once its wolf's jaws reach
--     its middle (and its wolf is seen: SEEN of its strength), never before Vanish's end (Check: the pack from it): its
--     corner nearest the jaws is pinned to them over CATCH (longer where faster than TRAVEL_SPEED), the piece turning to
--     hang from the jaws, trailing behind and below them (TRAIL_DROOP), drawn over the hide still lying and under its
--     wolf (in its jaws), flapping (Flap radians either way, held to TRAVEL_SPEED at its far corner, FLAP_RATE a
--     second, squashed FLAP_SQUASH across), fading with its wolf. A piece its wolf would reach only as it fades, or catch with less than CARRY_SEEN left to show it, is left.
--     The rest tear free once the last wolf has passed over their middles and flutter down: tossed up (SCRAP_KICK, held
--     in) and blown along the run (SCRAP_DRIFT), falling (Fall, scaled), spinning (Spin), flapping, their way
--     ending where they would leave the body grown by Margin or SCRAP_LIFE later (drawn out to 2 FADE_TIME, slower,
--     where sooner; a piece with no room to turn stays where it is), fading over the FADE_TIME before.
--   The dust (Dust): Count motes (Textures in turn, else Texture; Colors in turn): half (at most one a cord) puffed out
--     at the snapping cords, the rest kicked up behind the wolves' paws as they run, drifting back and up, slowing,
--     turning, in and out over FADE_TIME (its way ending inside the body grown by Margin).
--
-- A run keeps the theme's spec, its art and its colors as it began; the close draws at the panel's strength as it began.
-- ClearTime(phase, panel) is an upper bound on when the phase's last part has gone for that panel's body (closed form);
-- a run lingers until its own clear time (run.clear), which also covers whatever a speed bound drew out.
local hunt = {}
ns.Hunt = hunt
-- The engines HeraldHooks drives, in the order the TOC loads them (the first whose theme part is in use takes a phase).
ns.PanelEngines = ns.PanelEngines or {}
table.insert(ns.PanelEngines, hunt)

hunt.Random = math.random
hunt.BUDGET = 0.95
-- A window a part lights or moves over is at least this long (shorter, it went from nothing to full in one frame).
hunt.MIN_SPAN = 0.03
-- Every fade by time takes at least this long: linear, under 0.3 of a part's strength a frame at 30 frames a second.
hunt.FADE_TIME = 0.12
-- The panel's own alpha (Draw's return) comes and goes by smoothstep over Reveal and Vanish, at least this long:
-- smoothstep's steepest is 1.5 a span, 0.333 of it a frame at 30 a second. Every eased growth is held to it too.
hunt.PANEL_FADE = 0.15
-- Anything travelling, across and down together, at most this many units a second (scaled).
hunt.TRAVEL_SPEED = 5000
-- The least Bag Scale BetterBags allows (its slider, config/catalog.lua: min = 50): ClearTime with no body assumes it.
hunt.LEAST_SCALE = 0.5
-- What a run takes, worst case, for any data Check takes: the open, OPEN_PARTS (three quads a bone, a knot a corner, a
-- hem a side), at most HIDE_CELLS cells and the laces (two quads each, Count a side), wolves, rings and wisps together
-- at most OPEN_EXTRA (Check), 20 + 36 + 43 = 99, under 100; the close, at most MAX_CELLS pieces, CLOSE_PARTS (three
-- quads a bone and a knot a crossing), MAX_PACK wolves, MAX_CORDS cords and MAX_MOTES motes, each piece two quads (its
-- rim under it): 2 x 40 + 16 + 8 + 16 + 40 = 160, under 164.
hunt.MAX_MOTES = 40
hunt.MAX_LACES = 4
hunt.MAX_WOLVES = 4
hunt.MAX_RINGS = 4
hunt.MAX_PACK = 8
hunt.MAX_CORDS = 16
hunt.HIDE_CELLS = 36
hunt.MAX_CELLS = 40
hunt.OPEN_PARTS = 20
hunt.OPEN_EXTRA = 43
hunt.CLOSE_PARTS = 16
-- The bones: bone.png is 256 x 32 (a repeat every 8 of its height), bone_end.png 64 x 32.
hunt.BONE_ASPECT = 8
hunt.END_ASPECT = 2
hunt.BONE_REACH = 0.75
hunt.BONE_DROP = 0.8
hunt.BONE_OVERSHOOT = 8
-- The shaft runs on under each knob by this share of its joint.
hunt.SHAFT_IN = 0.8
-- The knots.
hunt.KNOT_FROM = 0.3
-- The laces: lace.png is 64 x 16, its cord on y 0.3 to 0.7.
hunt.LACE_ASPECT = 4
hunt.LACE_BAND = 0.4
hunt.LACE_SAG = 0.18
hunt.LACE_HOLE = 1
-- The hide: hem.png is 256 x 32.
hunt.HIDE_REACH = 0.7
hunt.CORNER_SLACK = 0.5
hunt.FOLD = 0.35
hunt.HEM_ASPECT = 8
hunt.HEM_WIDTH = 12
-- The wolves.
hunt.WOLF_OUT = 0.15
hunt.WOLF_DOWN = 0.1
hunt.WOLF_RISE = 0.2
-- The rings.
hunt.RING_RISE = 110
hunt.RING_OUT = 0.6
hunt.RING_TILT = 0.35
-- A ring is at its full strength until this share of its life, then fades out over the rest (at least FADE_TIME).
hunt.RING_HOLD = 0.4
-- The snap and the shudder.
hunt.TREMBLE_RATE = 17
hunt.WHIP_TIME = 0.15
hunt.CORD_OUT = 0.2
hunt.CORD_RECOIL = 0.4
hunt.CORD_HOLE = 6
hunt.CORD_OUT_OF = 8
-- Every snap cord at least this long (scaled): its hole moved into the hide past its bone where that sits inside.
hunt.CORD_MIN = 6
-- The pack.
hunt.PACK_SPEED = 0.3
hunt.PACK_ACC = 0.15
hunt.PACK_BOB = 0.05
hunt.PACK_JITTER = 0.03
hunt.SEEN = 0.5
-- A torn piece's rim: its colour at its bottom, of its top's (lit from the top).
hunt.RIM_SHADE = 0.55
-- The scraps.
hunt.CARRY_MOST = 5
hunt.CARRY_SEEN = 0.03
hunt.CATCH = 0.15
hunt.TRAIL_DROOP = 1
hunt.FLAP_RATE = 3
hunt.FLAP_SQUASH = 0.35
hunt.SCRAP_DRIFT = 100
hunt.SCRAP_KICK = 260
hunt.SCRAP_LIFE = 0.7
-- The falling bones.
hunt.BONE_LIFE = 0.6
-- The dust.
hunt.DUST_KICK = 90
hunt.DUST_UP = 60

hunt.KEYS = { Open = true, Close = true }
hunt.OPEN_KEYS = { Reveal = true, Away = true, Margin = true, Bones = true, Knots = true, Laces = true, Hide = true,
  Wolves = true, Rings = true, Wisps = true }
hunt.BONES_KEYS = { Texture = true, End = true, Color = true, Alpha = true, BlendMode = true, Width = true, Time = true,
  Stagger = true, Over = true, Band = true, EndAt = true }
hunt.KNOTS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Size = true, Time = true }
hunt.LACES_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Width = true,
  Time = true }
hunt.HIDE_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, Cells = true, Start = true,
  Slack = true, Time = true, Overshoot = true, Tint = true, Hem = true, HemWidth = true }
hunt.WOLVES_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Places = true, Time = true, Rise = true, FrameRate = true, Frames = true, Paws = true, Muzzle = true }
hunt.RINGS_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Every = true,
  Size = true, Life = true }
hunt.WISPS_KEYS = { Texture = true, Colors = true, Alpha = true, BlendMode = true, Count = true, Size = true,
  Life = true, Rise = true }
hunt.CLOSE_KEYS = { Hide = true, Vanish = true, Margin = true, Snap = true, Body = true, Pack = true, Scraps = true,
  Bones = true, Dust = true }
hunt.SNAP_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Width = true, Time = true,
  Tremble = true, Laces = true, Whip = true }
hunt.BODY_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Tile = true, In = true, Cell = true,
  Jitter = true, Rim = true, RimColor = true, RimWidth = true }
hunt.PACK_KEYS = { Texture = true, Color = true, Alpha = true, BlendMode = true, Count = true, Size = true, Time = true,
  Lanes = true, Speed = true, FrameRate = true, Frames = true, Jaws = true, From = true }
hunt.SCRAPS_KEYS = { Flap = true, Spin = true, Fall = true }
hunt.FALL_KEYS = { Texture = true, End = true, Color = true, Alpha = true, BlendMode = true, Width = true, Over = true,
  Band = true, EndAt = true, Time = true, Fall = true, Spin = true, Knot = true, KnotSize = true, Sides = true, Corners = true }
hunt.DUST_KEYS = { Texture = true, Textures = true, Colors = true, Alpha = true, BlendMode = true, Count = true,
  Size = true, Life = true }
hunt.CORNERS = { BOTTOMINNER = true, BOTTOMOUTER = true, TOPINNER = true, TOPOUTER = true }
hunt.SIDE_NAMES = { INNER = true, TOP = true, OUTER = true, BOTTOM = true }

local N, SIZE, WINDOW, NAMES = "number", "size", "window", "names"
local PARTS = {
  [""] = { keys = "KEYS", parts = { Open = "Open", Close = "Close" } },
  Open = { keys = "OPEN_KEYS", parts = { Bones = "Open.Bones", Knots = "Open.Knots", Laces = "Open.Laces",
    Hide = "Open.Hide", Wolves = "Open.Wolves", Rings = "Open.Rings", Wisps = "Open.Wisps" },
    kinds = { Reveal = WINDOW, Away = WINDOW, Margin = "nonnegative?" } },
  ["Open.Bones"] = { keys = "BONES_KEYS", kinds = { Texture = "texture", End = "texture", Alpha = N, Width = "positive",
    Time = WINDOW, Stagger = "nonnegative?", Over = "nonnegative?", Band = "band?", EndAt = "most?" } },
  ["Open.Knots"] = { keys = "KNOTS_KEYS", kinds = { Texture = "texture", Alpha = N, Size = "positive",
    Time = "positive" } },
  ["Open.Laces"] = { keys = "LACES_KEYS", kinds = { Texture = "texture", Alpha = N, Count = "count",
    Width = "positive", Time = WINDOW } },
  ["Open.Hide"] = { keys = "HIDE_KEYS", kinds = { Texture = "texture", Alpha = N, Tile = "positive?", Cells = "count1",
    Start = "most", Slack = "jitter?", Time = WINDOW, Overshoot = "share?", Hem = "texture?",
    HemWidth = "positive?" } },
  ["Open.Wolves"] = { keys = "WOLVES_KEYS", kinds = { Texture = "texture", Alpha = N, Count = "count",
    Size = "positive", Places = "places?", Time = WINDOW, Rise = "nonnegative?", FrameRate = "positive",
    Frames = "count1?", Paws = "point?", Muzzle = "point?" } },
  ["Open.Rings"] = { keys = "RINGS_KEYS", kinds = { Texture = "texture", Alpha = N, Count = "count",
    Every = "nonnegative?", Size = SIZE, Life = "life" } },
  ["Open.Wisps"] = { keys = "WISPS_KEYS", kinds = { Texture = "texture", Colors = NAMES, Alpha = N, Count = "count",
    Size = SIZE, Life = "life", Rise = "number?" } },
  Close = { keys = "CLOSE_KEYS", parts = { Snap = "Close.Snap", Body = "Close.Body", Pack = "Close.Pack",
    Scraps = "Close.Scraps", Bones = "Close.Bones", Dust = "Close.Dust" },
    kinds = { Hide = N, Vanish = WINDOW, Margin = "nonnegative?" } },
  ["Close.Snap"] = { keys = "SNAP_KEYS", kinds = { Texture = "texture?", Alpha = N, Width = "positive?", Time = WINDOW,
    Tremble = "nonnegative?", Laces = "count?", Whip = "nonnegative?" } },
  ["Close.Body"] = { keys = "BODY_KEYS", kinds = { Texture = "texture", Alpha = N, Tile = "positive?", In = WINDOW,
    Cell = "positive", Jitter = "jitter?", Rim = "texture?", RimWidth = "positive?" } },
  ["Close.Pack"] = { keys = "PACK_KEYS", kinds = { Texture = "texture", Alpha = N, Count = "count", Size = SIZE,
    Time = WINDOW, Lanes = "count1?", Speed = "positive", FrameRate = "positive", Frames = "count1?", Jaws = "point?",
    From = "from?" } },
  ["Close.Scraps"] = { keys = "SCRAPS_KEYS", kinds = { Flap = "nonnegative?", Spin = "nonnegative?",
    Fall = "nonnegative?" } },
  ["Close.Bones"] = { keys = "FALL_KEYS", kinds = { Texture = "texture", End = "texture", Alpha = N,
    Width = "positive", Over = "nonnegative?", Band = "band?", EndAt = "most?", Time = WINDOW, Fall = "nonnegative?",
    Spin = "nonnegative?", Knot = "texture?", KnotSize = "positive?", Sides = "sides?", Corners = "corners?" } },
  ["Close.Dust"] = { keys = "DUST_KEYS", kinds = { Texture = "texture?", Textures = "textures?", Colors = NAMES,
    Alpha = N, Count = "count", Size = SIZE, Life = "life" } },
}

local function add(list, path, needs)
  for _, need in ipairs(needs) do
    table.insert(list, { path .. "." .. need[1], need[2] })
  end
end

local NEEDS = { { "Open.Reveal", WINDOW }, { "Close.Hide", "positive" }, { "Close.Vanish", WINDOW } }
add(NEEDS, "Open.Bones", { { "Texture", "texture" }, { "End", "texture" }, { "Width", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Open.Knots", { { "Texture", "texture" }, { "Size", "positive" }, { "Time", "positive" } })
add(NEEDS, "Open.Laces", { { "Texture", "texture" }, { "Count", "count" }, { "Width", "positive" }, { "Time", WINDOW } })
add(NEEDS, "Open.Hide", { { "Texture", "texture" }, { "Cells", "count1" }, { "Start", "most" }, { "Time", WINDOW } })
add(NEEDS, "Open.Wolves", { { "Texture", "texture" }, { "Count", "count" }, { "Size", "positive" }, { "Time", WINDOW },
  { "FrameRate", "positive" } })
add(NEEDS, "Open.Rings", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE }, { "Life", "life" } })
add(NEEDS, "Open.Wisps", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE }, { "Life", "life" } })
add(NEEDS, "Close.Snap", { { "Time", WINDOW } })
add(NEEDS, "Close.Body", { { "Texture", "texture" }, { "In", WINDOW }, { "Cell", "positive" } })
add(NEEDS, "Close.Pack", { { "Texture", "texture" }, { "Count", "count" }, { "Size", SIZE }, { "Time", WINDOW },
  { "Speed", "positive" }, { "FrameRate", "positive" } })
add(NEEDS, "Close.Bones", { { "Texture", "texture" }, { "End", "texture" }, { "Width", "positive" },
  { "Time", WINDOW } })
add(NEEDS, "Close.Dust", { { "Count", "count" }, { "Size", SIZE }, { "Life", "life" } })

local MESSAGES = {
  [N] = "a number",
  [SIZE] = "two numbers more than nothing, the first no larger",
  [WINDOW] = "two numbers from 0, the first earlier",
  [NAMES] = "palette names",
  ["band?"] = "two shares (top and bottom of its canvas), each from 0 to 1, the first smaller",
  ["share?"] = "a share from 0, below 1",
  ["jitter?"] = "a share from 0, below a half",
  most = "a share more than nothing, at most 1",
  ["most?"] = "a share more than nothing, at most 1",
  count = "a whole number from 0",
  ["count?"] = "a whole number from 0",
  count1 = "a whole number from 1",
  ["count1?"] = "a whole number from 1",
  positive = "more than nothing",
  ["positive?"] = "more than nothing",
  ["nonnegative?"] = "no less than nothing",
  ["number?"] = "a number",
  life = "more than nothing, or two numbers more than nothing, the first no larger",
  texture = "a texture",
  ["texture?"] = "a texture",
  ["textures?"] = "a list of textures",
  ["point?"] = "a point on its canvas (two shares from 0 to 1)",
  ["places?"] = "corners by side (BOTTOMINNER, BOTTOMOUTER, TOPINNER, TOPOUTER)",
  ["from?"] = "OUTER or INNER",
  ["corners?"] = "by size (Full, Small), each a list of corners (TOPINNER, TOPOUTER, BOTTOMINNER, BOTTOMOUTER)",
  ["sides?"] = "by size (Full, Small), each by side (INNER, TOP, OUTER, BOTTOM) { At = a number, Width = more than nothing }",
}

local EPS = 1e-6

-- Infinities and NaN pass as numbers but leave corners and texture coordinates NaN (Sunfire's second review).
local function finite(x)
  return type(x) ~= "number" or (x == x and x > -math.huge and x < math.huge)
end

local function count(v)
  return type(v) == "number" and finite(v) and v >= 0 and v == math.floor(v)
end

local function unit(v)
  return type(v) == "number" and finite(v) and v >= 0 and v <= 1
end

local function isTexture(v)
  -- A Textures name or a file by path or ID: a part with none would draw nothing, silently.
  return type(v) == "string" or type(v) == "number"
end

local function fits(kind, v)
  if not finite(v) then
    return false
  end
  if type(v) == "table" then
    for _, x in ipairs(v) do
      if not finite(x) then return false end
    end
  end
  local two = type(v) == "table" and type(v[1]) == "number" and type(v[2]) == "number"
  if kind == N then
    return type(v) == "number"
  elseif kind == SIZE then
    return two and v[1] > 0 and v[1] <= v[2]
  elseif kind == WINDOW then
    return two and v[1] >= 0 and v[1] < v[2]
  elseif kind == "band?" then
    return v == nil or (type(v) == "table" and unit(v[1]) and unit(v[2]) and v[1] < v[2])
  elseif kind == "point?" then
    return v == nil or (type(v) == "table" and unit(v[1]) and unit(v[2]))
  elseif kind == "life" then
    return (type(v) == "number" and v > 0) or (two and v[1] > 0 and v[1] <= v[2])
  elseif kind == "share?" then
    return v == nil or (type(v) == "number" and v >= 0 and v < 1)
  elseif kind == "jitter?" then
    return v == nil or (type(v) == "number" and v >= 0 and v < 0.5)
  elseif kind == "most" then
    return type(v) == "number" and v > 0 and v <= 1
  elseif kind == "most?" then
    return v == nil or (type(v) == "number" and v > 0 and v <= 1)
  elseif kind == "count" then
    return count(v)
  elseif kind == "count?" then
    return v == nil or count(v)
  elseif kind == "count1" then
    return count(v) and v >= 1
  elseif kind == "count1?" then
    return v == nil or (count(v) and v >= 1)
  elseif kind == "positive" then
    return type(v) == "number" and v > 0
  elseif kind == "positive?" then
    return v == nil or (type(v) == "number" and v > 0)
  elseif kind == "nonnegative?" then
    return v == nil or (type(v) == "number" and v >= 0)
  elseif kind == "number?" then
    return v == nil or type(v) == "number"
  elseif kind == "texture" then
    return isTexture(v)
  elseif kind == "texture?" then
    return v == nil or isTexture(v)
  elseif kind == "textures?" then
    if v == nil then return true end
    if type(v) ~= "table" or #v == 0 then return false end
    for _, item in ipairs(v) do
      if not isTexture(item) then return false end
    end
    return true
  elseif kind == "places?" then
    if v == nil then return true end
    if type(v) ~= "table" or #v == 0 then return false end
    for _, item in ipairs(v) do
      if not hunt.CORNERS[item] then return false end
    end
    return true
  elseif kind == "from?" then
    return v == nil or v == "OUTER" or v == "INNER"
  elseif kind == "corners?" then
    if v == nil then return true end
    if type(v) ~= "table" then return false end
    for size, list in pairs(v) do
      if (size ~= "Full" and size ~= "Small") or type(list) ~= "table" then return false end
      for _, corner in ipairs(list) do
        if not hunt.CORNERS[corner] then return false end
      end
    end
    return true
  elseif kind == "sides?" then
    if v == nil then return true end
    if type(v) ~= "table" then return false end
    for size, set in pairs(v) do
      if (size ~= "Full" and size ~= "Small") or type(set) ~= "table" then return false end
      for side, at in pairs(set) do
        if not hunt.SIDE_NAMES[side] or type(at) ~= "table" or type(at.At) ~= "number" or not finite(at.At)
          or type(at.Width) ~= "number" or not finite(at.Width) or at.Width <= 0 then
          return false
        end
        for k in pairs(at) do
          if k ~= "At" and k ~= "Width" then return false end
        end
      end
    end
    return true
  end
  if type(v) ~= "table" or #v == 0 then
    return false
  end
  for _, item in ipairs(v) do
    if type(item) ~= "string" then
      return false
    end
  end
  return true
end

local function span(w)
  return w[2] - w[1]
end

-- The longest and shortest a Life (a range, or one number: 0.8 to 1 of it, lifeOf) gives.
local function lifeMost(L)
  return type(L) == "table" and L[2] or L
end

local function lifeLeast(L)
  return type(L) == "table" and L[1] or 0.8 * L
end

-- The keys naming art and colours in each part (BetterBags' own Check walks Texture, Color and Colors; this one names
-- every one its theme lacks, in the lists of art too).
local ART_KEYS = { "Texture", "End", "Hem", "Rim", "Knot" }
local ART_LISTS = { "Textures" }
local COLOR_KEYS = { "Color", "Tint", "RimColor" }

-- Check returns what a Panel.Hunt gets wrong, each as "Panel.Hunt.<path>: problem" (unknown keys, non-tables, kinds,
-- what a run needs, parts without what they belong to, art and colours its theme lacks; the open's Reveal by BUDGET and
-- at least PANEL_FADE, Away from Reveal's end and at least FADE_TIME; every bone down by Reveal's start, the knots tied
-- by its end, the laces from the bones' start and taut by Reveal's start, the hide from the laces' start and done by
-- Reveal's start, the wolves gone by Reveal's end; the close's Vanish by Hide and at least PANEL_FADE, the body up by
-- Vanish's start over at least FADE_TIME, the snap from the body half in, the pack from Vanish's end and the snap's
-- start, the bones knocked from the pack's start; every eased growth at least PANEL_FADE; the caps, each part's and
-- together; MIN_SPAN for every window a part lights or moves over; lives of 2 FADE_TIME); empty for one with nothing
-- wrong. Bad data is refused here rather than drawn some way: the hooks turn themselves off for the session on any
-- failure in a run. Names are read against theme's Palette and Textures (the theme in use, NextStyle's, when none is
-- given); a file by path or ID, or a colour given outright, is what it is.
---@param spec table
---@param theme? table
---@return string[]
function hunt:Check(spec, theme)
  local problems = {}
  local named = {}
  local function problem(path, text)
    table.insert(problems, "Panel.Hunt." .. path .. ": " .. text)
    named[path] = true
  end
  -- Names are read as the runtime reads them. style.Theme is already resolved; a theme given as written inherits what
  -- it does not set from its Parent, else Default (BetterBags: sonata/resolve.lua resolve:Chain, "a theme without a
  -- Parent inherits from base"; sonata/next.lua BASE = "Default", sonataNext:Resolve), so a name it lacks is looked up
  -- there too.
  local names = theme or style.Theme or {}
  local palette, textures = names.Palette or {}, names.Textures or {}
  if theme ~= nil then
    local registry = addon:GetModule('SonataNext', true)
    local found, base = pcall(function() return registry and registry:Resolve(theme.Parent or "Default") end)
    if found and type(base) == "table" then
      local function over(own, inherited)
        return setmetatable({}, { __index = function(_, k)
          local v = own[k]
          if v == nil then v = inherited[k] end
          return v
        end })
      end
      palette, textures = over(palette, base.Palette or {}), over(textures, base.Textures or {})
    end
  end
  local function art(path, v)
    if type(v) == "string" and textures[v] == nil and not v:find("[\\/]") then
      problem(path, "no texture named " .. v)
    end
  end
  local function walk(node, path)
    local P = PARTS[path]
    local keys = self[P.keys]
    for k, v in pairs(node) do
      local here = path == "" and tostring(k) or path .. "." .. tostring(k)
      local kind = P.kinds and P.kinds[k]
      if not keys[k] then
        problem(here, "no such part")
      elseif P.parts and P.parts[k] then
        if type(v) == "table" then
          walk(v, P.parts[k])
        else
          problem(here, "a table")
        end
      elseif kind ~= nil and not fits(kind, v) then
        problem(here, MESSAGES[kind])
      end
    end
    if P.parts == nil then
      for _, k in ipairs(ART_KEYS) do
        if keys[k] then art(path .. "." .. k, node[k]) end
      end
      for _, k in ipairs(ART_LISTS) do
        if keys[k] and type(node[k]) == "table" then
          for _, v in ipairs(node[k]) do art(path .. "." .. k, v) end
        end
      end
      for _, k in ipairs(COLOR_KEYS) do
        local v = node[k]
        if keys[k] and type(v) == "string" and palette[v] == nil then
          problem(path .. "." .. k, "no color named " .. v)
        end
      end
      if keys.Colors and type(node.Colors) == "table" then
        for _, v in ipairs(node.Colors) do
          if type(v) == "string" and palette[v] == nil then
            problem(path .. ".Colors", "no color named " .. v)
          end
        end
      end
    end
  end
  if type(spec) ~= "table" then
    return { "Panel.Hunt: a table" }
  end
  walk(spec, "")
  local function at(path)
    local node = spec
    for name in path:gmatch("[^.]+") do
      if type(node) ~= "table" then
        return nil
      end
      node = node[name]
    end
    return node
  end
  for _, need in ipairs(NEEDS) do
    local path, kind = need[1], need[2]
    local parent = at(path:match("^(.*)%.[^.]+$"))
    if type(parent) == "table" and not named[path] and not fits(kind, parent[path:match("([^.]+)$")]) then
      problem(path, MESSAGES[kind])
    end
  end
  local function part(node, name)
    return type(node) == "table" and type(node[name]) == "table" and node[name] or nil
  end
  local function needs(node, name, base, path, why)
    if node and node[name] ~= nil and part(node, base) == nil then
      problem(path, "needs " .. base .. ": " .. why)
    end
  end
  local function ok(node, name, kind)
    return node ~= nil and fits(kind, node[name])
  end
  local function win(node, name)
    return ok(node, name, WINDOW) and node[name] or nil
  end
  local function long(node, name, path, least)
    least = least or self.MIN_SPAN
    if ok(node, name, WINDOW) and span(node[name]) < least - EPS then
      problem(path, "at least " .. math.floor(least * 1000 + 0.5) / 1000 .. " long")
    end
  end
  local function short(node, name, path, least)
    if ok(node, name, "life") and lifeLeast(node[name]) < least - EPS then
      problem(path, "at least " .. least .. " long")
    end
  end
  local function most(node, name, path, top)
    if ok(node, name, "count") and node[name] > top then
      problem(path, "at most " .. top)
    end
  end
  local function before(a, b)
    return a ~= nil and b ~= nil and a < b - EPS
  end
  local function number(node, name)
    return node ~= nil and type(node[name]) == "number" and finite(node[name]) and node[name] or 0
  end
  local FT, PF = self.FADE_TIME, self.PANEL_FADE

  local O = part(spec, "Open")
  local reveal = O and win(O, "Reveal")
  if reveal and reveal[2] > self.BUDGET then
    problem("Open.Reveal", "ends by " .. self.BUDGET .. ", the second a bank waits for its panel")
  end
  local Bo, Kn, La, Hi, Wo, Ri, Wi = part(O, "Bones"), part(O, "Knots"), part(O, "Laces"), part(O, "Hide"),
    part(O, "Wolves"), part(O, "Rings"), part(O, "Wisps")
  if (Bo or Hi) and not named["Open.Away"] and not fits(WINDOW, O.Away) then
    problem("Open.Away", MESSAGES[WINDOW])
  end
  needs(O, "Knots", "Bones", "Open.Knots", "they lash the bones")
  needs(O, "Laces", "Bones", "Open.Laces", "they run from the bones")
  needs(O, "Laces", "Hide", "Open.Laces", "they pull the hide")
  needs(O, "Rings", "Wolves", "Open.Rings", "the wolves howl them")
  if Wi and Kn == nil and Ri == nil then
    problem("Open.Wisps", "needs Knots or Rings: they spin off them")
  end
  local bones, laces, hide, wolves = win(Bo, "Time"), win(La, "Time"), win(Hi, "Time"), win(Wo, "Time")
  long(Bo, "Time", "Open.Bones.Time", PF)
  long(La, "Time", "Open.Laces.Time", PF)
  long(Hi, "Time", "Open.Hide.Time", PF)
  long(Wo, "Time", "Open.Wolves.Time", PF + FT)
  if ok(Kn, "Time", "positive") and Kn.Time < PF - EPS then
    problem("Open.Knots.Time", "at least " .. PF .. " long")
  end
  if bones and reveal then
    local last = bones[2] + 3 * number(Bo, "Stagger")
    if last > reveal[1] + EPS then
      problem("Open.Bones.Time", "every bone down by Reveal's start")
    end
    if ok(Kn, "Time", "positive") and last + Kn.Time > reveal[2] + EPS then
      problem("Open.Knots.Time", "tied by Reveal's end")
    end
  end
  if laces then
    if bones and before(laces[1], bones[1]) then
      problem("Open.Laces.Time", "from the bones' start")
    end
    if reveal and laces[2] > reveal[1] + EPS then
      problem("Open.Laces.Time", "taut by Reveal's start")
    end
  end
  if hide then
    if laces and before(hide[1], laces[1]) then
      problem("Open.Hide.Time", "from the laces' start")
    end
    if reveal and hide[2] > reveal[1] + EPS then
      problem("Open.Hide.Time", "done by Reveal's start")
    end
  end
  if wolves and reveal and wolves[2] > reveal[2] + EPS then
    problem("Open.Wolves.Time", "gone by Reveal's end")
  end
  most(La, "Count", "Open.Laces.Count", self.MAX_LACES)
  most(Wo, "Count", "Open.Wolves.Count", self.MAX_WOLVES)
  most(Ri, "Count", "Open.Rings.Count", self.MAX_RINGS)
  most(Wi, "Count", "Open.Wisps.Count", self.MAX_MOTES)
  most(Hi, "Cells", "Open.Hide.Cells", self.HIDE_CELLS)
  -- Together, whichever of them the open has (left out, a part counts nothing): named on the last of them it has.
  local extra, lastExtra = 0, nil
  local wolfCount = ok(Wo, "Count", "count") and Wo.Count or 0
  for _, n in ipairs({ { La, "Count", "Open.Laces.Count", 8 }, { Wo, "Count", "Open.Wolves.Count", 1 },
    { Ri, "Count", "Open.Rings.Count", wolfCount }, { Wi, "Count", "Open.Wisps.Count", 1 } }) do
    if ok(n[1], n[2], "count") then
      extra, lastExtra = extra + n[1][n[2]] * n[4], n[3]
    end
  end
  if lastExtra ~= nil and not named[lastExtra] and extra > self.OPEN_EXTRA then
    problem(lastExtra, "at most " .. self.OPEN_EXTRA .. " with the laces, wolves and rings")
  end
  short(Ri, "Life", "Open.Rings.Life", 2 * FT)
  short(Wi, "Life", "Open.Wisps.Life", 2 * FT)
  if reveal and fits(WINDOW, O.Away) and O.Away[1] < reveal[2] - EPS then
    problem("Open.Away", "from no earlier than Reveal's end")
  end
  -- The panel's title, buttons and items come out from under the hide over Away (Troll review 2).
  long(O, "Away", "Open.Away", FT)
  long(O, "Reveal", "Open.Reveal", PF)

  local C = part(spec, "Close")
  if C and fits(WINDOW, C.Vanish) and type(C.Hide) == "number" and C.Vanish[2] > C.Hide + EPS then
    problem("Close.Vanish", "ends by Hide")
  end
  long(C, "Vanish", "Close.Vanish", PF)
  local Sn, Bd, Pk, Fb, Du = part(C, "Snap"), part(C, "Body"), part(C, "Pack"), part(C, "Bones"), part(C, "Dust")
  needs(C, "Body", "Pack", "Close.Body", "the pack carries it away")
  needs(C, "Pack", "Body", "Close.Pack", "it carries the body away")
  needs(C, "Snap", "Body", "Close.Snap", "its laces hold the body")
  needs(C, "Scraps", "Pack", "Close.Scraps", "the pack tears them")
  needs(C, "Bones", "Pack", "Close.Bones", "the pack knocks them down")
  needs(C, "Dust", "Pack", "Close.Dust", "the pack kicks it up")
  if Du and Du.Texture == nil and Du.Textures == nil then
    problem("Close.Dust.Textures", "a texture or a list of them")
  end
  if Sn and number(Sn, "Laces") > 0 and Sn.Texture == nil then
    problem("Close.Snap.Texture", "a texture")
  end
  local vanish = C and win(C, "Vanish")
  local snap, pack, fall, inW = win(Sn, "Time"), win(Pk, "Time"), win(Fb, "Time"), win(Bd, "In")
  long(Bd, "In", "Close.Body.In", FT)
  if inW and vanish and inW[2] > vanish[1] + EPS then
    problem("Close.Body.In", "up by Vanish's start")
  end
  long(Sn, "Time", "Close.Snap.Time")
  long(Pk, "Time", "Close.Pack.Time", PF)
  long(Fb, "Time", "Close.Bones.Time")
  if snap and inW and before(snap[1], inW[1] + span(inW) / 2) then
    -- A cord snapping as it comes in would whip at next to nothing (the advisor's finding).
    problem("Close.Snap.Time", "from the body half in")
  end
  if pack then
    if vanish and before(pack[1], vanish[2]) then
      -- A piece seized would uncover the panel under it while it still shows (Avalanche's rule).
      problem("Close.Pack.Time", "from Vanish's end")
    end
    if snap and before(pack[1], snap[1]) then
      problem("Close.Pack.Time", "from the snap's start")
    end
    if fall and before(fall[1], pack[1]) then
      problem("Close.Bones.Time", "from the pack's start")
    end
  end
  most(Pk, "Count", "Close.Pack.Count", self.MAX_PACK)
  if ok(Pk, "Lanes", "count") and Pk.Lanes > self.MAX_PACK then
    problem("Close.Pack.Lanes", "at most " .. self.MAX_PACK)
  end
  most(Sn, "Laces", "Close.Snap.Laces", self.MAX_CORDS)
  most(Du, "Count", "Close.Dust.Count", self.MAX_MOTES)
  short(Du, "Life", "Close.Dust.Life", 2 * FT)
  table.sort(problems)
  return problems
end

local UL, LL, UR, LR = 1, 2, 3, 4

---@class NextHuntRun
local runProto = {}
local perf = addon:GetModule('Perf', true)
if perf ~= nil and perf.RegisterPrototype ~= nil then
  perf:RegisterPrototype(runProto, 'BetterBagsThemesHuntRun')
end

function hunt:Init()
  for run in pairs(self.living or {}) do
    run:Release()
  end
  self.living = {}
  self.pool = self.pool or {}
  if self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

function hunt:Spec()
  return style.Theme.Panel.Hunt or nil
end

function hunt:Opens()
  local S = self:Spec()
  return S ~= nil and S.Open ~= nil
end

function hunt:Closes()
  local S = self:Spec()
  return S ~= nil and S.Close ~= nil
end

function hunt:OpenLock()
  return self:Spec().Open.Reveal[2]
end

function hunt:OpenTime()
  return self:OpenLock()
end

function hunt:CloseTime()
  return self:Spec().Close.Hide
end

local newRun

-- ClearTime(phase, panel) is when the phase's last part has gone, for the panel's body: no run lingers past it. With no
-- panel, for a body as tall and as wide as UIParent (the most a panel's body can be), at full scale and at LEAST_SCALE.
function hunt:ClearTime(phase, panel)
  local S = self:Spec()
  if panel ~= nil then
    return newRun(S, phase, panel):bound()
  end
  local clear = 0
  for _, scale in ipairs({ 1, hunt.LEAST_SCALE }) do
    local body = { BodyRect = function()
      return 0, UIParent:GetHeight(), UIParent:GetHeight(), UIParent:GetWidth(), scale
    end }
    clear = math.max(clear, newRun(S, phase, body):bound())
  end
  return clear
end

function hunt:Layer()
  if self.layer == nil then
    local layer = CreateFrame("Frame", nil, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("DIALOG")
    layer:SetFrameLevel(55)
    layer:EnableMouse(false)
    layer.driver = CreateFrame("Frame", nil, layer)
    self.layer = layer
  end
  return self.layer
end

local function clamp(x, a, b)
  return math.max(a, math.min(b, x))
end

local function between(range)
  return range[1] + (range[2] - range[1]) * hunt.Random()
end

local function smooth(x)
  x = clamp(x, 0, 1)
  return x * x * (3 - 2 * x)
end

local function smoothstep(e0, e1, x)
  if e1 - e0 <= 0 then
    return x >= e0 and 1 or 0
  end
  return smooth((x - e0) / (e1 - e0))
end

-- ramp is a linear fade from a to b (a window of nothing steps at a).
local function ramp(a, b, x)
  if b - a <= 0 then
    return x >= a and 1 or 0
  end
  return clamp((x - a) / (b - a), 0, 1)
end

local function lerp(a, b, k)
  return a + (b - a) * k
end

local function lifeOf(L)
  if type(L) == "table" then
    return between(L)
  end
  return L * (0.8 + 0.2 * hunt.Random())
end

local function hyp(x, y)
  return math.sqrt(x * x + y * y)
end

-- take hands out a pooled texture with nothing left of its last run: no gradient (SetVertexColor replaces one, as the
-- client does: warcraft.wiki.gg Region:SetVertexColor; BetterBags' mock likewise), the whole of its art, its corners
-- where its rect puts them, hidden.
local function take(drawLayer, sublevel)
  local t = table.remove(hunt.pool)
  if t == nil then
    local layer = hunt:Layer()
    t = layer:CreateTexture(nil, "ARTWORK")
    t:SetPoint("BOTTOMLEFT", layer, "BOTTOMLEFT", 0, 0)
    t:SetSize(1, 1)
    t:SetSnapToPixelGrid(false)
    t:SetTexelSnappingBias(0)
  end
  t:SetVertexColor(1, 1, 1, 1)
  t:SetTexCoord(0, 0, 0, 1, 1, 0, 1, 1)
  for k = 1, 4 do
    t:SetVertexOffset(k, 0, 0)
  end
  t:SetDrawLayer(drawLayer, sublevel)
  t:Hide()
  return t
end

function runProto:take(sublevel)
  local t = take("ARTWORK", sublevel)
  table.insert(self.taken, t)
  return t
end

-- paint gives a texture its art (the part's Texture, or art in its place), its wrap modes (CLAMP unless told: both are
-- set every time, a pooled texture keeps nothing) and blend mode (the part's, else blend) and returns its color, read
-- now (colorName names one in place of the part's Color), remembering its own alpha.
function runProto:paint(t, spec, blend, colorName, art, wrapH, wrapV)
  t:SetTexture(style:TexturePath(art or spec.Texture), wrapH or "CLAMP", wrapV or "CLAMP")
  t:SetBlendMode(spec.BlendMode or blend)
  local c = { style:RGBA(colorName or spec.Color or "White", spec.Alpha) }
  self.own[t] = c[4]
  return c
end

-- owns returns each texture the run took and the alpha it is drawn at full strength.
function runProto:owns()
  return self.own
end

local function tint(t, c, strength)
  t:SetVertexColor(c[1], c[2], c[3], c[4] * strength)
end

-- Draw layers (ARTWORK sublevels), back to front.
local LAYERS = { hide = 0, hem = 1, lace = 2, bone = 3, knob = 4, knot = 5, wolf = 6, ring = 7, wisp = 7,
  pieceRim = 0, piece = 1, cord = 2, fall = 3, fallKnob = 4, tie = 4, carriedRim = 3, carried = 4, pack = 5, dust = 7 }

-- newRun makes a run of a phase over a panel's body, nothing taken or drawn yet.
newRun = function(S, phase, panel)
  local left, top, height, width, scale = panel:BodyRect()
  scale = scale or 1
  local run = setmetatable({
    spec = S, timing = S[phase], phase = phase, panel = panel, mirrored = panel.side == "LEFT", axis = left + width / 2,
    bodyLeft = left, bodyTop = top, w = width, h = height, s = scale, cx = left + width / 2, cy = top - height / 2,
    bottom = top - height, right = left + width, margin = (S[phase].Margin or 0) * scale,
    part = phase == "Open" and S.Open.Reveal[2] or S.Close.Hide, elapsed = 0, delay = 0,
    bones = {}, knots = {}, laces = {}, hide = {}, hem = {}, wolves = {}, rings = {}, motes = {},
    cells = {}, pack = {}, cords = {}, falls = {}, ties = {}, taken = {}, own = {},
    -- The panel's strength as it begins: a panel closed part shown is drawn away at that strength.
    strength = phase == "Close" and panel.frame and panel.frame:GetAlpha() or 1,
  }, { __index = runProto })
  run.clear = run.part
  local m = run.margin
  -- The body grown by Margin (the pack sets off from its edge, off the screen or not), and the room everything else
  -- moves in: that box on the screen (UIParent's rect, in BodyRect's units), never less than the body itself. A full
  -- panel's body is the screen's height, against its outer edge (BetterBags next/panel.lua BodyRect): the margin above,
  -- below and beyond it is off the screen. Drawn mirrored on a panel on the left, so clipped as drawn.
  run.rxl, run.rxr = left - m, left + width + m
  local cl, cr, cb, ct = left - m, left + width + m, top - height - m, top + m
  if UIParent ~= nil and UIParent.GetWidth ~= nil then
    local sw, sh = UIParent:GetWidth(), UIParent:GetHeight()
    cl, cr = math.max(cl, math.min(left, 0)), math.min(cr, math.max(left + width, sw))
    cb, ct = math.max(cb, math.min(top - height, 0)), math.min(ct, math.max(top, sh))
  end
  if run.mirrored then
    cl, cr = 2 * run.axis - cr, 2 * run.axis - cl
  end
  run.xl, run.xr, run.yb, run.yt = cl, cr, cb, ct
  -- How much room each side has (unmirrored: inner, top, outer, bottom).
  run.mL, run.mT, run.mR, run.mB = left - cl, ct - top, cr - (left + width), (top - height) - cb
  run.most = hunt.TRAVEL_SPEED * scale
  run.room = math.max(0, math.min(run.xr - run.xl, run.yt - run.yb))
  -- Where the panel's own fill starts, the origin of its art's tiling (BetterBags next/panel.lua FillRect).
  if type(panel.FillRect) == "function" then
    local fl, ft = panel:FillRect()
    if type(fl) == "number" and type(ft) == "number" then
      run.fillLeft, run.fillTop = fl, ft
    end
  end
  return run
end

function hunt:Begin(panel, phase)
  local run = newRun(self:Spec(), phase, panel)
  local ok, err = pcall(phase == "Open" and run.beginOpen or run.beginClose, run)
  if not ok then
    run:Release()
    error(err, 0)
  end
  return run
end

-- art returns a point's place on art tiling the body: tile units to a repeat (else the body's share) from where the
-- panel's own fill starts on the screen, its top left (BetterBags next/panel.lua panelProto:FillRect: it reaches
-- OVERREACH past a docked body's screen-edge side, and the client tiles the fill's art from its own corner), else the
-- body's, measured on the screen so a mirrored panel's art is the right way round and hands over to the fill
-- seamlessly on both sides, as Tempest's. A body of nothing takes a share of 0.
function runProto:art(x, y, tile)
  local fl, ft = self.fillLeft or self.bodyLeft, self.fillTop or self.bodyTop
  local fromLeft = (self.mirrored and 2 * self.axis - x or x) - fl
  local across, down = tile or self.w, tile or self.h
  return across > 0 and fromLeft / across or 0, down > 0 and (ft - y) / down or 0
end

-- fit holds points (x, y) whole inside the body grown by Margin, in place: drawn smaller about their middle where they
-- are larger than it, then moved in (a backstop; continuous in the points, so it never jumps).
function runProto:fit(pts)
  local l, r, b, tp = math.huge, -math.huge, math.huge, -math.huge
  for _, p in ipairs(pts) do
    l, r, b, tp = math.min(l, p.x), math.max(r, p.x), math.min(b, p.y), math.max(tp, p.y)
  end
  local k = 1
  if r - l > self.xr - self.xl then k = math.min(k, (self.xr - self.xl) / (r - l)) end
  if tp - b > self.yt - self.yb then k = math.min(k, (self.yt - self.yb) / (tp - b)) end
  local mx, my = (l + r) / 2, (b + tp) / 2
  l, r, b, tp = mx + (l - mx) * k, mx + (r - mx) * k, my + (b - my) * k, my + (tp - my) * k
  local ox = (l < self.xl and self.xl - l or 0) + (r > self.xr and self.xr - r or 0)
  local oy = (b < self.yb and self.yb - b or 0) + (tp > self.yt and self.yt - tp or 0)
  for _, p in ipairs(pts) do
    p.x, p.y = mx + (p.x - mx) * k + ox, my + (p.y - my) * k + oy
  end
  return pts
end

-- hold keeps a part at x, y, ex and ey its half extents, inside the body grown by Margin (by its size: never faded
-- against a side, Chisel's lesson).
function runProto:hold(x, y, ex, ey)
  return clamp(x, self.xl + ex, math.max(self.xl + ex, self.xr - ex)),
    clamp(y, self.yb + ey, math.max(self.yb + ey, self.yt - ey))
end

-- ===== Motes (the wisps and the dust) =====

-- drift returns how far along its way a mote is x of its life through: it slows to a stop (x - x^2 / 2, at most a half).
local function drift(x)
  x = clamp(x, 0, 1)
  return x - x * x / 2
end

-- driftExit returns how long a mote from x, y at vx, vy living life stays reach inside the body grown by Margin
-- (math.huge for ever).
function runProto:driftExit(x, y, vx, vy, life, reach)
  local best = math.huge
  local function axis(p, v, lo, hi)
    if math.abs(v) < 1e-9 then return end
    local room = v > 0 and hi - p or p - lo
    local frac = math.max(0, room) / (math.abs(v) * life)
    if frac < 0.5 then
      best = math.min(best, life * (1 - math.sqrt(1 - 2 * frac)))
    end
  end
  axis(x, vx, self.xl + reach, self.xr - reach)
  axis(y, vy, self.yb + reach, self.yt - reach)
  return best
end

-- makeMote makes a mote of a kind (its colour cycled by i, its art art or M's) born at born from x0, y0, setting off at
-- vx, vy.
function runProto:makeMote(M, kind, i, born, x0, y0, vx, vy, blend, layer, art)
  local FT = hunt.FADE_TIME
  local names = M.Colors or { M.Color or "White" }
  local t = self:take(layer)
  local m = { kind = kind, texture = t, color = self:paint(t, M, blend, names[(i - 1) % #names + 1], art), born = born,
    life = lifeOf(M.Life), turn = 2 * math.pi * hunt.Random(), spin = (hunt.Random() - 0.5) * 4 }
  m.half = math.min(between(M.Size) * self.s / 2, self.room / (2 * math.sqrt(2)))
  local reach = m.half * math.sqrt(2)
  m.x0, m.y0 = self:hold(x0, y0, reach, reach)
  -- Thrown no faster than TRAVEL_SPEED keeps it (it only slows from there).
  local v = hyp(vx, vy)
  if v > 0.5 * self.most then
    vx, vy = vx * 0.5 * self.most / v, vy * 0.5 * self.most / v
  end
  local least = math.min(m.life, 2 * FT)
  local te = m.life > 0 and self:driftExit(m.x0, m.y0, vx, vy, m.life, reach) or math.huge
  local tries = 0
  while te < least and tries < 12 do
    vx, vy = vx * 0.6, vy * 0.6
    te = self:driftExit(m.x0, m.y0, vx, vy, m.life, reach)
    tries = tries + 1
  end
  if te < least then
    vx, vy, te = 0, 0, m.life
  end
  m.vx, m.vy = vx, vy
  m.stop = born + math.min(m.life, te)
  table.insert(self.motes, m)
  self.clear = math.max(self.clear, m.stop)
  return m
end

-- moteAt returns a mote's middle at t (unmirrored), its half size and its strength (of its own).
function runProto:moteAt(m, t)
  local FT = hunt.FADE_TIME
  local tau = clamp(t, m.born, m.stop) - m.born
  local k = m.life > 0 and drift(tau / m.life) * m.life or 0
  local a = 0
  if t >= m.born and t < m.stop then
    a = math.min(ramp(m.born, m.born + FT, t), 1 - ramp(m.stop - FT, m.stop, t))
  end
  local f = clamp((t - m.born) / math.max(m.stop - m.born, EPS), 0, 1)
  return m.x0 + m.vx * k, m.y0 + m.vy * k, m.half * (0.75 + 0.25 * math.sin(math.pi * f)), a
end

function runProto:drawMotes(t, strength)
  for _, m in ipairs(self.motes) do
    local x, y, half, a = self:moteAt(m, t)
    if a <= 0 or half <= 0 then
      m.texture:Hide()
    else
      local reach = half * math.sqrt(2)
      x, y = self:hold(x, y, reach, reach)
      self:turned(m.texture, x, y, half, m.turn + m.spin * (t - m.born))
      tint(m.texture, m.color, a * strength)
    end
  end
end

-- ===== Drawing =====

-- windings returns the signed doubled areas of the two triangles the client draws of a quad (UL LL UR, LR UR LL).
local function windings(a, b, c, d)
  return (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x), (c.x - d.x) * (b.y - d.y) - (c.y - d.y) * (b.x - d.x)
end

-- quad draws a texture with its corners UL a, LL b, UR c, LR d (mirrored). A quad with a corner across the diagonal the
-- client splits it along is named round by one, split along its other diagonal (Chisel's review); then it is turned
-- over when both triangles come out the wrong way round, keeping the diagonal it is split along (b to c): a and d stay,
-- b and c trade places. (Turned over by c, d, a, b, as its siblings do, a concave quad renamed for its other diagonal
-- went back to the first and drew one triangle inside out: found on the torn hide's pieces, jittered 0.35.)
function runProto:quad(t, a, b, c, d)
  if self.mirrored then
    local m = 2 * self.axis
    a = { x = m - a.x, y = a.y, u = a.u, v = a.v }
    b = { x = m - b.x, y = b.y, u = b.u, v = b.v }
    c = { x = m - c.x, y = c.y, u = c.u, v = c.v }
    d = { x = m - d.x, y = d.y, u = d.u, v = d.v }
  end
  local first, second = windings(a, b, c, d)
  if first * second < 0 then
    a, b, c, d = b, d, a, c
    first, second = windings(a, b, c, d)
  end
  if first + second < 0 then
    b, c = c, b
  end
  t:SetVertexOffset(UL, a.x, a.y - 1)
  t:SetVertexOffset(LL, b.x, b.y)
  t:SetVertexOffset(UR, c.x - 1, c.y - 1)
  t:SetVertexOffset(LR, d.x - 1, d.y)
  t:SetTexCoord(a.u, a.v, b.u, b.v, c.u, c.v, d.u, d.v)
  t:Show()
  -- Where each corner landed, by the client's slots (UL, LL, UR, LR), as drawn on the screen (mirrored).
  return a, b, c, d
end

-- turned draws a square half across about x, y, turned by ang, its art from u0 to u1 across.
function runProto:turned(t, x, y, half, ang, u0, u1)
  u0, u1 = u0 or 0, u1 or 1
  local c, s = math.cos(ang), math.sin(ang)
  local function at(dx, dy, u, v)
    return { x = x + dx * c - dy * s, y = y + dx * s + dy * c, u = u, v = v }
  end
  self:quad(t, at(-half, half, u0, 0), at(-half, -half, u0, 1), at(half, half, u1, 0), at(half, -half, u1, 1))
end

-- strip draws a texture along the segment a to b (unmirrored), wide across it, from u0 to u1 along it: its v 0 edge on
-- the side up (a unit vector) by upOut of wide, its v 1 edge the other side by the rest; held in by fit.
function runProto:strip(t, ax, ay, bx, by, nx, ny, up, down, u0, u1)
  local q = self:fit({ { x = ax + nx * up, y = ay + ny * up, u = u0, v = 0 },
    { x = ax - nx * down, y = ay - ny * down, u = u0, v = 1 }, { x = bx + nx * up, y = by + ny * up, u = u1, v = 0 },
    { x = bx - nx * down, y = by - ny * down, u = u1, v = 1 } })
  self:quad(t, q[1], q[2], q[3], q[4])
end

-- lattice returns cells about size across (at most most of them, larger when needed; one for a body of nothing), their
-- inner corners moved up to jitter of a cell (those on an edge only along it), so they tile the body exactly; each with
-- its corners (UL, LL, UR, LR) carrying the art where it lies (tile units, else the body's share).
function runProto:lattice(size, most, jitter, tile)
  local cols, rows = 1, 1
  if self.w > 0 and self.h > 0 then
    cols, rows = math.max(1, math.floor(self.w / size + 0.5)), math.max(1, math.floor(self.h / size + 0.5))
    if cols * rows > most then
      size = math.sqrt(self.w * self.h / most)
      -- A body so small its area is nothing would grow a size of nothing forever: start from the whole body.
      if size ~= size or size <= 0 then
        size = math.max(self.w, self.h)
      end
      repeat
        cols, rows = math.max(1, math.floor(self.w / size)), math.max(1, math.floor(self.h / size))
        size = size * 1.02
      until cols * rows <= most
    end
  end
  local cw, ch = self.w / cols, self.h / rows
  local verts = {}
  for j = 0, rows do
    verts[j] = {}
    for i = 0, cols do
      local x, y = self.bodyLeft + i * cw, self.bodyTop - j * ch
      if jitter > 0 and i > 0 and i < cols then x = x + (2 * hunt.Random() - 1) * jitter * cw end
      if jitter > 0 and j > 0 and j < rows then y = y + (2 * hunt.Random() - 1) * jitter * ch end
      local u, v = self:art(x, y, tile)
      verts[j][i] = { x = x, y = y, u = u, v = v }
    end
  end
  local cells = {}
  for j = 1, rows do
    for i = 1, cols do
      local c = { c = { verts[j - 1][i - 1], verts[j][i - 1], verts[j - 1][i], verts[j][i] } }
      c.mx = (c.c[1].x + c.c[2].x + c.c[3].x + c.c[4].x) / 4
      c.my = (c.c[1].y + c.c[2].y + c.c[3].y + c.c[4].y) / 4
      table.insert(cells, c)
    end
  end
  return cells
end

-- ===== The frame (the bones, open and close) =====

-- planFrame lays the four bones of a Bones part out round the body (unmirrored): each its tail's place at rest (sx,
-- sy), its way (tx, ty), its outward side (nx, ny), which side its art's top faces (vs: 1 outward, -1 inward: lit from
-- the top left either way), its length (len), and the canvas's height (H), its bone's middle (mid), how far it reaches
-- across (hr), its End's length (Lend) and joint (endAt), how far past its joint the End's art runs (er), how far
-- outside the body it lies (o) and how far past each crossing it runs (e).
function runProto:planFrame(B)
  local s = self.s
  local band = B.Band or { 0.2, 0.8 }
  local tall = band[2] - band[1]
  local mid = (band[1] + band[2]) / 2
  local mm = math.max(mid, 1 - mid)
  local H = B.Width * s / tall
  H = self.room > 0 and math.min(H, self.room / (4 * mm)) or 0
  local endAt = B.EndAt or 0.85
  local F = { H = H, mid = mid, hr = H * mm, Lend = H * hunt.END_ASPECT, endAt = endAt }
  F.er = (1 - endAt) * F.Lend
  -- Each side Over outside the body, less where that side has no room (inside it at none: a full panel's top, bottom
  -- and outer side are the screen's edges); past each crossing by e, held in by the least room of any.
  local over = (B.Over or 0) * s
  local oI, oT, oO, oB = math.min(over, self.mL - F.hr), math.min(over, self.mT - F.hr), math.min(over, self.mR - F.hr),
    math.min(over, self.mB - F.hr)
  F.o = math.min(oI, oT, oO, oB)
  F.e = clamp(over, 0, math.max(0, math.min(self.mL - oI, self.mT - oT, self.mR - oO, self.mB - oB) - F.er))
  local e = F.e
  local L, R, T, Bt = self.bodyLeft, self.right, self.bodyTop, self.bottom
  local list = {
    { side = "INNER", sx = L - oI, sy = Bt - oB - e, tx = 0, ty = 1, nx = -1, ny = 0, vs = 1, run = self.h, o = oI,
      lead = oB, far = oT, m = self.mL, mTip = self.mT },
    { side = "TOP", sx = L - oI - e, sy = T + oT, tx = 1, ty = 0, nx = 0, ny = 1, vs = 1, run = self.w, o = oT,
      lead = oI, far = oO, m = self.mT, mTip = self.mR },
    { side = "OUTER", sx = R + oO, sy = T + oT + e, tx = 0, ty = -1, nx = 1, ny = 0, vs = -1, run = self.h, o = oO,
      lead = oT, far = oB, m = self.mR, mTip = self.mB },
    { side = "BOTTOM", sx = R + oO + e, sy = Bt - oB, tx = -1, ty = 0, nx = 0, ny = -1, vs = -1, run = self.w, o = oB,
      lead = oO, far = oI, m = self.mB, mTip = self.mL },
  }
  for _, b in ipairs(list) do
    b.len = math.max(0, b.run + b.lead + b.far + 2 * e)
    b.H, b.mid, b.hr, b.Lend, b.endAt, b.er, b.e = F.H, F.mid, F.hr, F.Lend, F.endAt, F.er, e
  end
  return list, F
end

-- boneCorners returns a bone's quad from a0 to a1 along it (u0 to u1), its tail at x, y: its v 0 edge on the side its
-- art's top faces.
local function boneCorners(b, x, y, a0, a1, u0, u1)
  local qx, qy = b.nx * b.vs, b.ny * b.vs
  local up, dn = b.H * b.mid, b.H * (1 - b.mid)
  local function p(a, side, u, v)
    return { x = x + b.tx * a + qx * side, y = y + b.ty * a + qy * side, u = u, v = v }
  end
  return { p(a0, up, u0, 0), p(a0, -dn, u0, 1), p(a1, up, u1, 0), p(a1, -dn, u1, 1) }
end

-- bonePieces returns the quads of a bone whose joint is J along it and whose knobs are Lk long, its tail at x, y: the
-- shaft (nil when there is none to show), the tail's End (mirrored) and the tip's.
local function bonePieces(b, x, y, J, Lk)
  local tail = boneCorners(b, x, y, -(1 - b.endAt) * Lk, b.endAt * Lk, 1, 0)
  local tip = boneCorners(b, x, y, J - b.endAt * Lk, J + (1 - b.endAt) * Lk, 0, 1)
  local a0, a1 = hunt.SHAFT_IN * b.endAt * Lk, J - hunt.SHAFT_IN * b.endAt * Lk
  local shaft
  if a1 - a0 > EPS and b.H > EPS then
    local k = b.H * hunt.BONE_ASPECT
    shaft = boneCorners(b, x, y, a0, a1, a0 / k, a1 / k)
  end
  return shaft, tail, tip
end

-- ===== The open =====

-- grow returns how far along its way a bone's joint is u of the way through its time: BONE_REACH of it by smoothstep to
-- ov past its length, then back onto it.
local function grow(len, ov, u)
  local R = hunt.BONE_REACH
  if u <= 0 then
    return 0
  elseif u <= R then
    return (len + ov) * smooth(u / R)
  elseif u < 1 then
    return len + ov * (1 - smooth((u - R) / (1 - R)))
  end
  return len
end

-- boneAt returns a bone's tail at t (unmirrored, as it drops in), its way, its joint's distance along it, its knobs'
-- length, its strength (of its own) and how far outside its rest it still is.
function runProto:boneAt(b, t)
  local u = b.dur > 0 and (t - b.b0) / b.dur or (t >= b.b0 and 1 or 0)
  local d = b.drop * (1 - smooth(u / hunt.BONE_REACH))
  local Lk = b.Lend * smoothstep(b.b0, b.b0 + hunt.PANEL_FADE, t)
  local J = math.max(grow(b.len, b.ov, u), b.endAt * Lk)
  local a = math.min(ramp(b.b0, b.b0 + hunt.FADE_TIME, t), self:awayAt(t))
  return b.sx + b.nx * d, b.sy + b.ny * d, b.tx, b.ty, J, Lk, a, d
end

-- reach returns when a bone's joint first reached A along it (it only grows over its first BONE_REACH: bisected).
function runProto:reach(b, A)
  local lo, hi = b.b0, b.b0 + hunt.BONE_REACH * b.dur
  local function J(t)
    local _, _, _, _, j = self:boneAt(b, t)
    return j
  end
  if J(hi) < A then
    return b.b0 + b.dur
  end
  for _ = 1, 30 do
    local m = (lo + hi) / 2
    if J(m) >= A then hi = m else lo = m end
  end
  return hi
end

-- awayAt returns how much of the frame, laces and hide is left at t (the fade over Away).
function runProto:awayAt(t)
  if self.away == nil then
    return 1
  end
  return 1 - ramp(self.away[1], self.away[2], t)
end

-- planBones lays the open's bones out, each with its time (drawn out where its tip would pass TRAVEL_SPEED).
function runProto:planBones()
  local Bo = self.timing.Bones
  local list = self:planFrame(Bo)
  for i, b in ipairs(list) do
    -- Past its far crossing no further than the room beyond it; dropping in from no further out than its side's room.
    b.ov = clamp(hunt.BONE_OVERSHOOT * self.s, 0, math.max(0, b.mTip - b.far - b.e - b.er))
    b.drop = clamp(hunt.BONE_DROP * b.H, 0, math.max(0, b.m - b.hr - b.o))
    b.b0 = Bo.Time[1] + (i - 1) * (Bo.Stagger or 0)
    -- Its tip at most 1.5 / BONE_REACH of (len + ov + drop) / dur, along and across together.
    b.dur = math.max(span(Bo.Time), self.most > 0 and 2 * (b.len + b.ov + b.drop) / self.most or 0)
    -- The shaft shows once the joint is past both knobs' share of it (at their full length: sooner, it is in by then).
    b.shaftFrom = self:reach(b, 2 * hunt.SHAFT_IN * b.endAt * b.Lend)
  end
  self.bones = list
  return list
end

-- planHide works out the hide's time (drawn out where a vertex would pass TRAVEL_SPEED: the run's delay) and its
-- overshoot (held in by Margin).
function runProto:planHide()
  local Hi = self.timing.Hide
  local Start, Slack = Hi.Start, Hi.Slack or 0
  local half = math.max(self.w, self.h) / 2
  local ov = Hi.Overshoot or 0
  -- Never past the body grown by Margin, nor past its frame: a lace's hole stays inside its bone.
  local cap = math.min(self.mL, self.mT, self.mR, self.mB)
  if self.timing.Bones ~= nil then
    local _, F = self:planFrame(self.timing.Bones)
    cap = math.min(cap, math.max(0, F.o - hunt.LACE_HOLE * (Hi.HemWidth or hunt.HEM_WIDTH) * self.s))
  end
  cap = math.max(0, cap)
  if (1 - Start) * half > 0 then
    ov = math.min(ov, cap / ((1 - Start) * half))
  else
    ov = 0
  end
  self.ovk = ov
  local D = hyp(self.w, self.h) / 2
  local Q = 2 * (1 - Start) * (1 + ov) * D + 1.5 * Slack * math.max(self.w, self.h) * (1 + ov)
  local dur = math.max(span(Hi.Time), self.most > 0 and 1.5 / hunt.HIDE_REACH * Q * 1.05 / self.most or 0)
  self.hideFrom, self.hideDur = Hi.Time[1], dur
  self.hideTo = Hi.Time[1] + dur
  self.delay = dur - span(Hi.Time)
end

-- hideEase returns how far out the hide is u of the way through its time (1 its rest) and how much of its slack is
-- gone.
local function hideEase(u, ov)
  local R = hunt.HIDE_REACH
  local e
  if u <= R then
    e = (1 + ov) * smooth(u / R)
  elseif u < 1 then
    e = 1 + ov * (1 - smooth((u - R) / (1 - R)))
  else
    e = 1
  end
  return e, smooth(u / R)
end

-- hideAt returns how far the hide's tint has gone from its Tint to its colour at t and its strength (of its own).
function runProto:hideAt(t)
  return smoothstep(self.hideFrom, self.hideTo, t), math.min(ramp(self.hideFrom, self.hideFrom + hunt.FADE_TIME, t),
    self:awayAt(t))
end

-- hideCorners returns the hide's four corners at t (unmirrored): TL, TR, BL, BR, and its sheet's scale.
function runProto:hideCorners(t)
  local Hi = self.timing.Hide
  local u = self.hideDur > 0 and clamp((t - self.hideFrom) / self.hideDur, 0, 1) or (t >= self.hideFrom and 1 or 0)
  local e, gone = hideEase(u, self.ovk)
  local scale = Hi.Start + (1 - Hi.Start) * e
  local amp = (Hi.Slack or 0) * (1 - gone)
  local ca = hunt.CORNER_SLACK * amp * math.min(self.w, self.h) * scale
  local limx = math.max(0, (1 - scale) * self.w / 2 + self.margin)
  local limy = math.max(0, (1 - scale) * self.h / 2 + self.margin)
  local out = {}
  for k, c in ipairs(self.mesh.corners) do
    out[k] = { x = self.cx + (c.px - self.cx) * scale + clamp(c.jx * ca, -limx, limx),
      y = self.cy + (c.py - self.cy) * scale + clamp(c.jy * ca, -limy, limy) }
  end
  return out, scale, amp
end

-- meshAt returns every vertex of the hide at t (unmirrored), [row][column] = { x, y }: the four corners' bilinear
-- blend at each vertex's place in the sheet, moved by its slack (an edge's only along it).
function runProto:meshAt(t)
  local M = self.mesh
  local cs, _, amp = self:hideCorners(t)
  local TL, TR, BL, BR = cs[1], cs[2], cs[3], cs[4]
  local pj = 0.5 * amp
  local out = {}
  for j = 0, M.rows do
    local row = {}
    out[j] = row
    for i = 0, M.cols do
      local v = M.verts[j][i]
      local s = (i + v.js * pj) / M.cols
      local r = (j + v.jr * pj) / M.rows
      local tx, ty = lerp(TL.x, TR.x, s), lerp(TL.y, TR.y, s)
      local bx, by = lerp(BL.x, BR.x, s), lerp(BL.y, BR.y, s)
      row[i] = { x = lerp(tx, bx, r), y = lerp(ty, by, r) }
    end
  end
  return out
end

-- The hide's sides, as the bones run: from corner to corner (indexes into hideCorners: TL 1, TR 2, BL 3, BR 4).
local HEM_SIDES = { { 3, 1 }, { 1, 2 }, { 2, 4 }, { 4, 3 } }

-- hemPoint returns the point on side k of the hide f of the way along it at t (as its bone runs), LACE_HOLE of the
-- hem's width in from its edge.
function runProto:hemPoint(k, f, t)
  local cs = self:hideCorners(t)
  local a, b = cs[HEM_SIDES[k][1]], cs[HEM_SIDES[k][2]]
  local dx, dy = b.x - a.x, b.y - a.y
  local l = hyp(dx, dy)
  local nx, ny = 0, 0
  if l > EPS then nx, ny = -dy / l, dx / l end
  local hole = hunt.LACE_HOLE * self.hemW
  return lerp(a.x, b.x, f) - nx * hole, lerp(a.y, b.y, f) - ny * hole
end

-- planMesh lays the hide's mesh out: about square cells, at most Cells of them; each vertex where it lies at rest, its
-- art there, its slack along each way (an edge's only along it), each cell's fold.
function runProto:planMesh()
  local Hi = self.timing.Hide
  local n = math.min(Hi.Cells, hunt.HIDE_CELLS)
  local cols, rows = 1, 1
  if self.w > 0 and self.h > 0 then
    cols = clamp(math.floor(math.sqrt(n * self.w / self.h) + 0.5), 1, n)
    rows = math.max(1, math.floor(n / cols))
  end
  local tile = Hi.Tile and Hi.Tile * self.s
  local M = { cols = cols, rows = rows, verts = {} }
  for j = 0, rows do
    M.verts[j] = {}
    for i = 0, cols do
      local px, py = self.bodyLeft + self.w * i / cols, self.bodyTop - self.h * j / rows
      local u, v = self:art(px, py, tile)
      M.verts[j][i] = { px = px, py = py, u = u, v = v,
        js = (i > 0 and i < cols) and 2 * hunt.Random() - 1 or 0,
        jr = (j > 0 and j < rows) and 2 * hunt.Random() - 1 or 0 }
    end
  end
  M.corners = {}
  for k, c in ipairs({ { 0, 0 }, { 0, cols }, { rows, 0 }, { rows, cols } }) do
    local v = M.verts[c[1]][c[2]]
    M.corners[k] = { px = v.px, py = v.py, jx = 2 * hunt.Random() - 1, jy = 2 * hunt.Random() - 1 }
  end
  self.mesh = M
  for j = 1, rows do
    for i = 1, cols do
      local c = { i = i, j = j, v = { M.verts[j - 1][i - 1], M.verts[j][i - 1], M.verts[j - 1][i], M.verts[j][i] },
        fold = hunt.Random() }
      c.texture = self:take(LAYERS.hide)
      c.color = self:paint(c.texture, Hi, "BLEND", nil, nil, "REPEAT", "REPEAT")
      table.insert(self.hide, c)
    end
  end
  self.hideTint = { style:RGBA(Hi.Tint or Hi.Color or "White") }
end

-- wolfAt returns a wolf's paws at t (unmirrored), its size, its frame and its strength (of its own).
function runProto:wolfAt(w, t)
  local py = w.py0 + w.rise * smoothstep(w.w0, w.w0 + w.riseT, t)
  local frame = 1
  if t >= w.lift then
    frame = math.min(w.frames, 1 + math.floor((t - w.lift) * w.rate + 1e-9))
  end
  local a = math.min(ramp(w.w0, w.w0 + w.fadeIn, t), 1 - ramp(w.w1 - hunt.FADE_TIME, w.w1, t))
  return w.px, py, w.S, frame, a
end

-- wolfBox returns a wolf's quad's left, right, bottom and top with its paws at px, py.
local function wolfBox(w, px, py)
  local left = px - (w.flip and (1 - w.paws[1]) or w.paws[1]) * w.S
  return left, left + w.S, py - (1 - w.paws[2]) * w.S, py + w.paws[2] * w.S
end

-- muzzle returns a wolf's muzzle on its last frame at t (unmirrored).
function runProto:muzzle(w, t)
  local px, py = self:wolfAt(w, t)
  local left, _, _, top = wolfBox(w, px, py)
  local mx = w.flip and 1 - w.muzzle[1] or w.muzzle[1]
  return left + mx * w.S, top - w.muzzle[2] * w.S
end

-- ringAt returns a ring's middle at t (unmirrored), its half size and its strength (of its own).
function runProto:ringAt(r, t)
  local f = clamp((t - r.born) / r.life, 0, 1)
  local a = 0
  if t >= r.born and t < r.born + r.life then
    a = math.min(ramp(r.born, r.born + hunt.FADE_TIME, t), 1 - ramp(r.born + hunt.RING_HOLD * r.life, r.born + r.life, t))
  end
  return lerp(r.x0, r.x1, f), lerp(r.y0, r.y1, f), lerp(r.h0, r.h1, f), a
end

-- knotAt returns a knot's middle at t (unmirrored), its half size, its turn and its strength (of its own).
function runProto:knotAt(k, t)
  local g = smoothstep(k.born, k.born + k.grow, t)
  local half = k.half * (hunt.KNOT_FROM + (1 - hunt.KNOT_FROM) * g)
  local a = math.min(ramp(k.born, k.born + hunt.FADE_TIME, t), self:awayAt(t))
  local reach = half * math.sqrt(2)
  local x, y = self:hold(k.x, k.y, reach, reach)
  return x, y, half, k.turn * (1 - g) * math.pi / 2, a
end

-- laceAt returns a lace's frame end at t (unmirrored), its hide end, its drawn end (shooting out from the frame), its
-- sag and its strength (of its own).
function runProto:laceAt(l, t)
  local x, y, tx, ty = self:boneAt(l.bone, t)
  local fx, fy = x + tx * l.at, y + ty * l.at
  local hx, hy = self:hemPoint(l.hem, l.f, t)
  local g = smoothstep(l.born, l.born + l.shoot, t)
  local ex, ey = lerp(fx, hx, g), lerp(fy, hy, g)
  local sag = hunt.LACE_SAG * hyp(ex - fx, ey - fy) * (1 - smoothstep(l.born, l.taut, t))
  local a = math.min(ramp(l.born, l.born + hunt.FADE_TIME, t), self:awayAt(t))
  return fx, fy, hx, hy, ex, ey, sag, a
end

function runProto:beginOpen()
  local O = self.timing
  local Bo, Kn, La, Hi, Wo, Ri, Wi = O.Bones, O.Knots, O.Laces, O.Hide, O.Wolves, O.Rings, O.Wisps
  local s, FT, PF = self.s, hunt.FADE_TIME, hunt.PANEL_FADE
  if Hi ~= nil then
    self:planHide()
  end
  self.away = { O.Away and O.Away[1] + self.delay or math.huge, O.Away and O.Away[2] + self.delay or math.huge }
  if Bo ~= nil or Hi ~= nil then
    self.clear = math.max(self.clear, self.away[2])
  end
  -- The bones.
  if Bo ~= nil then
    for _, b in ipairs(self:planBones()) do
      b.shaft = self:take(LAYERS.bone)
      b.color = self:paint(b.shaft, Bo, "BLEND", nil, nil, "REPEAT", "CLAMP")
      b.tail = self:take(LAYERS.knob)
      self:paint(b.tail, Bo, "BLEND", nil, Bo.End)
      b.tip = self:take(LAYERS.knob)
      self:paint(b.tip, Bo, "BLEND", nil, Bo.End)
    end
  end
  -- The knots, at each crossing once both its bones are there.
  if Kn ~= nil and Bo ~= nil then
    local B = self.bones
    local oI, oT, oO, oB = B[1].o, B[2].o, B[3].o, B[4].o
    local L, R, T, Bt = self.bodyLeft, self.right, self.bodyTop, self.bottom
    local list = {
      { corner = "TOPINNER", x = L - oI, y = T + oT, a = B[1], b = B[2] },
      { corner = "TOPOUTER", x = R + oO, y = T + oT, a = B[2], b = B[3] },
      { corner = "BOTTOMOUTER", x = R + oO, y = Bt - oB, a = B[3], b = B[4] },
      { corner = "BOTTOMINNER", x = L - oI, y = Bt - oB, a = B[4], b = B[1] },
    }
    for i, k in ipairs(list) do
      k.bones = { k.a, k.b }
      k.born = math.max(self:reach(k.a, k.a.len - k.a.e), self:reach(k.b, k.b.e))
      k.grow = Kn.Time
      k.half = math.min(Kn.Size * s / 2, self.room / 4)
      k.turn = i % 2 == 0 and -1 or 1
      k.texture = self:take(LAYERS.knot)
      k.color = self:paint(k.texture, Kn, "BLEND")
      table.insert(self.knots, k)
    end
  end
  -- The hide and its hem.
  if Hi ~= nil then
    self.hemW = (Hi.HemWidth or hunt.HEM_WIDTH) * s
    self:planMesh()
    if Hi.Hem ~= nil then
      for _ = 1, 4 do
        local hm = { texture = self:take(LAYERS.hem) }
        hm.color = self:paint(hm.texture, Hi, "BLEND", nil, Hi.Hem, "REPEAT", "CLAMP")
        table.insert(self.hem, hm)
      end
    end
  end
  -- The laces: Count a side, from the bone to the hide's hem.
  if La ~= nil and Bo ~= nil and Hi ~= nil then
    -- A vertex of the hide goes at most this fast (planHide's bound), a bone's tail as it drops in at most this.
    -- (A point on the hem is a blend of two corners: no faster than the fastest corner, its scale's and its slack's.)
    local hideMost = self.hideDur > 0 and 1.5 * (1 + self.ovk) / (hunt.HIDE_REACH * self.hideDur)
      * ((1 - Hi.Start) * hyp(self.w, self.h) / 2 + 3 * hunt.CORNER_SLACK * (Hi.Slack or 0) * math.min(self.w, self.h))
      or 0
    for k, b in ipairs(self.bones) do
      local dropMost = b.dur > 0 and 1.5 / hunt.BONE_REACH * b.drop / b.dur or 0
      for j = 1, La.Count do
        local f = (j - 0.5) / La.Count
        local l = { bone = b, hem = k, f = f, at = clamp(b.lead + b.e + f * b.run, 0, b.len),
          sway = (j % 2 == 0) and 1 or -1 }
        l.born = math.max(La.Time[1], self:reach(b, l.at))
        local fx, fy, hx, hy = self:laceAt({ bone = b, at = l.at, hem = k, f = f, born = l.born, shoot = 1,
          taut = l.born + 1 }, l.born)
        -- Its end shoots out no faster than 0.7 of what the hide and the bone leave of TRAVEL_SPEED, its middle sags
        -- up no faster than 0.3 of it.
        local free = math.max(self.most - hideMost - dropMost, 0.2 * self.most)
        local dist = 1.3 * hyp(hx - fx, hy - fy)
        l.shoot = math.max(PF, self.most > 0 and 1.5 * dist / (0.8 * free) or 0)
        l.taut = math.max(La.Time[2], l.born + PF, l.born + (self.most > 0 and 1.5 * hunt.LACE_SAG * dist
          / (0.2 * free) or 0))
        -- It sags down; one across the top or the bottom sags to one side or the other.
        if b.side == "INNER" or b.side == "OUTER" then
          l.sx, l.sy = 0, -1
        else
          l.sx, l.sy = l.sway, 0
        end
        l.quads = { self:take(LAYERS.lace), self:take(LAYERS.lace) }
        l.color = self:paint(l.quads[1], La, "BLEND", nil, nil, "REPEAT", "CLAMP")
        self:paint(l.quads[2], La, "BLEND", nil, nil, "REPEAT", "CLAMP")
        table.insert(self.laces, l)
      end
    end
  end
  -- The wolves.
  if Wo ~= nil then
    local places = Wo.Places or { "BOTTOMINNER", "BOTTOMOUTER" }
    local frames = Wo.Frames or 4
    local tight = Hi and self.hideFrom + hunt.HIDE_REACH * self.hideDur or nil
    for k = 1, Wo.Count do
      local w = { place = places[(k - 1) % #places + 1], paws = Wo.Paws or { 0.5, 0.95 },
        muzzle = Wo.Muzzle or { 0.78, 0.12 }, frames = frames, rate = Wo.FrameRate, w0 = Wo.Time[1], w1 = Wo.Time[2] }
      local inner, low = w.place:find("INNER") ~= nil, w.place:find("BOTTOM") ~= nil
      w.flip = inner
      w.S = math.min(Wo.Size * s, self.room)
      local lo = (w.flip and (1 - w.paws[1]) or w.paws[1]) * w.S
      local hi = w.S - lo
      local want = inner and self.bodyLeft - hunt.WOLF_OUT * w.S or self.right + hunt.WOLF_OUT * w.S
      w.px = clamp(want, self.xl + lo, math.max(self.xl + lo, self.xr - hi))
      local below, above = (1 - w.paws[2]) * w.S, w.paws[2] * w.S
      local wantY = low and self.bottom - hunt.WOLF_DOWN * w.S or self.bodyTop + hunt.WOLF_DOWN * w.S
      local py = clamp(wantY, self.yb + below, math.max(self.yb + below, self.yt - above))
      w.rise = clamp((Wo.Rise or 0) * s, 0, math.max(0, py - (self.yb + below)))
      w.py0 = py - w.rise
      w.riseT = math.max(hunt.WOLF_RISE, self.most > 0 and 1.5 * w.rise / (0.5 * self.most) or 0)
      w.fadeIn = math.max(FT, 0.8 * w.riseT)
      local lifting = (frames - 1) / w.rate
      local lift = math.max(w.w0 + w.riseT, (tight or 0) - lifting)
      lift = math.min(lift, w.w1 - FT - lifting)
      w.lift = math.max(lift, w.w0)
      w.howl = w.lift + lifting
      w.texture = self:take(LAYERS.wolf)
      w.color = self:paint(w.texture, Wo, "BLEND")
      table.insert(self.wolves, w)
      self.clear = math.max(self.clear, w.w1)
    end
  end
  -- The rings from each howling wolf's muzzle.
  if Ri ~= nil then
    for _, w in ipairs(self.wolves) do
      for j = 1, Ri.Count do
        local r = { wolf = w, born = w.howl + (j - 1) * (Ri.Every or 0), life = lifeOf(Ri.Life) }
        r.ang = (w.flip and 1 or -1) * hunt.RING_TILT
        -- Turned, it reaches k of its half size from its middle: held to what the body grown by Margin holds.
        local k = math.abs(math.cos(r.ang)) + math.abs(math.sin(r.ang))
        r.h1 = math.min(Ri.Size[2] * s / 2, self.room / (2 * k))
        r.h0 = math.min(Ri.Size[1] * s / 2, r.h1)
        local dx, dy = (w.flip and -1 or 1) * hunt.RING_OUT, 1
        local l = hyp(dx, dy)
        local v = math.min(hunt.RING_RISE * s, 0.25 * self.most)
        local mx, my = self:muzzle(w, r.born)
        r.x0, r.y0 = self:hold(mx, my, r.h0 * k, r.h0 * k)
        r.x1, r.y1 = self:hold(mx + dx / l * v * r.life, my + dy / l * v * r.life, r.h1 * k, r.h1 * k)
        r.texture = self:take(LAYERS.ring)
        r.color = self:paint(r.texture, Ri, "ADD")
        table.insert(self.rings, r)
        self.clear = math.max(self.clear, r.born + r.life)
      end
    end
  end
  -- The wisps: half off the knots as they are tied, half off the rings (all off whichever there is).
  if Wi ~= nil then
    local fromKnots = #self.knots > 0 and (#self.rings > 0 and math.floor(Wi.Count / 2 + 0.5) or Wi.Count) or 0
    local rise = (Wi.Rise or 0) * s
    for i = 1, Wi.Count do
      local born, x, y
      if i <= fromKnots then
        local k = self.knots[(i - 1) % #self.knots + 1]
        born = k.born + 0.5 * k.grow * hunt.Random()
        x, y = k.x, k.y
      elseif #self.rings > 0 then
        local r = self.rings[(i - fromKnots - 1) % #self.rings + 1]
        born = r.born + 0.1 * hunt.Random()
        x, y = r.x0, r.y0
      end
      if born ~= nil then
        local v = rise * (0.6 + 0.6 * hunt.Random())
        self:makeMote(Wi, "wisp", i, born, x, y, (hunt.Random() - 0.5) * 0.6 * math.abs(v), v, "ADD", LAYERS.wisp)
      end
    end
  end
end

-- sizes returns, for the frame tests, every part that grows: its size now and its full size.
function runProto:sizes(t)
  local out = {}
  if self.phase == "Open" then
    for i, b in ipairs(self.bones) do
      local _, _, _, _, _, Lk = self:boneAt(b, t)
      out["bone" .. i] = { Lk, b.Lend }
    end
    for i, k in ipairs(self.knots) do
      local _, _, half = self:knotAt(k, t)
      out["knot" .. i] = { half, k.half }
    end
    if self.mesh ~= nil then
      local _, scale = self:hideCorners(t)
      out.hide = { scale, 1 }
    end
    for i, r in ipairs(self.rings) do
      local _, _, half = self:ringAt(r, t)
      out["ring" .. i] = { half, r.h1 }
    end
  end
  return out
end

function runProto:drawOpen(t)
  local O = self.timing
  -- The bones: the shaft and the two knobs, the tail's mirrored.
  for _, b in ipairs(self.bones) do
    local x, y, _, _, J, Lk, a = self:boneAt(b, t)
    if a <= 0 or b.H <= EPS then
      b.shaft:Hide()
      b.tail:Hide()
      b.tip:Hide()
    else
      local shaft, tail, tip = bonePieces(b, x, y, J, Lk)
      -- The shaft comes out from between the knobs: in by time from when it first shows (a strip of nothing).
      local sa = math.min(a, ramp(b.shaftFrom, b.shaftFrom + hunt.FADE_TIME, t))
      if shaft and sa > 0 then
        local q = self:fit(shaft)
        self:quad(b.shaft, q[1], q[2], q[3], q[4])
        tint(b.shaft, b.color, sa)
      else
        b.shaft:Hide()
      end
      if Lk > EPS then
        local q = self:fit(tail)
        self:quad(b.tail, q[1], q[2], q[3], q[4])
        tint(b.tail, b.color, a)
        q = self:fit(tip)
        self:quad(b.tip, q[1], q[2], q[3], q[4])
        tint(b.tip, b.color, a)
      else
        b.tail:Hide()
        b.tip:Hide()
      end
    end
  end
  for _, k in ipairs(self.knots) do
    local x, y, half, ang, a = self:knotAt(k, t)
    if a <= 0 or half <= EPS then
      k.texture:Hide()
    else
      self:turned(k.texture, x, y, half, ang)
      tint(k.texture, k.color, a)
    end
  end
  -- The hide.
  if self.mesh ~= nil then
    local k, a = self:hideAt(t)
    local m = self:meshAt(t)
    local tc = self.hideTint
    local _, _, amp = self:hideCorners(t)
    local slack = (O.Hide.Slack or 0) > 0 and amp / O.Hide.Slack or 0
    for _, c in ipairs(self.hide) do
      if a <= 0 then
        c.texture:Hide()
      else
        local q = {}
        for n, v in ipairs({ { c.j - 1, c.i - 1 }, { c.j, c.i - 1 }, { c.j - 1, c.i }, { c.j, c.i } }) do
          local p, rest = m[v[1]][v[2]], c.v[n]
          q[n] = { x = p.x, y = p.y, u = rest.u, v = rest.v }
        end
        self:quad(c.texture, q[1], q[2], q[3], q[4])
        local cc = c.color
        local shade = 1 - hunt.FOLD * slack * c.fold
        c.texture:SetVertexColor(lerp(tc[1], cc[1], k) * shade, lerp(tc[2], cc[2], k) * shade,
          lerp(tc[3], cc[3], k) * shade, cc[4] * a)
      end
    end
    -- The hem, from corner to corner of each side.
    local cs = self:hideCorners(t)
    for n, hm in ipairs(self.hem) do
      local A, B = cs[HEM_SIDES[n][1]], cs[HEM_SIDES[n][2]]
      local dx, dy = B.x - A.x, B.y - A.y
      local l = hyp(dx, dy)
      if a <= 0 or l <= EPS or self.hemW <= EPS then
        hm.texture:Hide()
      else
        local rest = (n == 1 or n == 3) and self.h or self.w
        self:strip(hm.texture, A.x, A.y, B.x, B.y, -dy / l, dx / l, self.hemW / 2, self.hemW / 2, 0,
          rest / (self.hemW * hunt.HEM_ASPECT))
        tint(hm.texture, hm.color, a)
      end
    end
  end
  -- The laces: from the frame to the hem, sagging at their middle.
  if #self.laces > 0 then
    local wide = O.Laces.Width * self.s / hunt.LACE_BAND
    local per = wide * hunt.LACE_ASPECT
    for _, l in ipairs(self.laces) do
      local fx, fy, _, _, ex, ey, sag, a = self:laceAt(l, t)
      -- Its width along its bone, the way across a cord from the frame to the hide at rest (steady: a short segment's
      -- own way swings round, and a hide passing its frame on a body too small for it would turn it over). A cord or
      -- a segment of nothing draws as nothing, never hidden while it is in (it popped).
      local nx, ny = l.bone.tx, l.bone.ty
      if a <= 0 or wide <= EPS then
        l.quads[1]:Hide()
        l.quads[2]:Hide()
      else
        local mx, my = (fx + ex) / 2 + l.sx * sag, (fy + ey) / 2 + l.sy * sag
        local u = 0
        for n, seg in ipairs({ { fx, fy, mx, my }, { mx, my, ex, ey } }) do
          local sl = hyp(seg[3] - seg[1], seg[4] - seg[2])
          self:strip(l.quads[n], seg[1], seg[2], seg[3], seg[4], nx, ny, wide / 2, wide / 2, u, u + sl / per)
          tint(l.quads[n], l.color, a)
          u = u + sl / per
        end
      end
    end
  end
  -- The wolves: rising, lifting their heads.
  for _, w in ipairs(self.wolves) do
    local px, py, S, frame, a = self:wolfAt(w, t)
    if a <= 0 or S <= EPS then
      w.texture:Hide()
    else
      local l, r, b, tp = wolfBox(w, px, py)
      local u0, u1 = (frame - 1) / w.frames, frame / w.frames
      if w.flip then u0, u1 = u1, u0 end
      local q = self:fit({ { x = l, y = tp, u = u0, v = 0 }, { x = l, y = b, u = u0, v = 1 },
        { x = r, y = tp, u = u1, v = 0 }, { x = r, y = b, u = u1, v = 1 } })
      self:quad(w.texture, q[1], q[2], q[3], q[4])
      tint(w.texture, w.color, a)
    end
  end
  for _, r in ipairs(self.rings) do
    local x, y, half, a = self:ringAt(r, t)
    if a <= 0 or half <= EPS then
      r.texture:Hide()
    else
      self:turned(r.texture, x, y, half, r.ang)
      tint(r.texture, r.color, a)
    end
  end
  self:drawMotes(t, 1)
end

-- ===== The close =====

-- shudder returns how far every piece still in place has shaken from where it lies at t (one offset for them all, so
-- the corners neighbours share stay shared: Avalanche's review), building.
function runProto:shudder(t)
  if self.tremble <= 0 then
    return 0, 0
  end
  local amp = self.tremble * ramp(self.shakeFrom, self.shakeTo, t)
  local w = 2 * math.pi * hunt.TREMBLE_RATE
  return amp * math.sin(w * t + self.shake1), 0.6 * amp * math.sin(w * 1.13 * t + self.shake2)
end

-- packAt returns a pack wolf's middle at t (unmirrored), its half size, its frame and its strength (of its own).
function runProto:packAt(w, t)
  local tau = clamp(t - w.born, 0, w.stop - w.born)
  local D
  if tau < hunt.PACK_ACC then
    D = w.v * tau * tau / (2 * hunt.PACK_ACC)
  else
    D = w.v * (tau - hunt.PACK_ACC / 2)
  end
  D = math.min(D, w.way)
  local bob = w.bob * math.abs(math.sin(math.pi * w.rate * tau / w.frames))
  local frame = 1 + math.floor(tau * w.rate + 1e-9) % w.frames
  local a = 0
  if t >= w.born and t < w.stop then
    a = math.min(ramp(w.born, w.born + hunt.FADE_TIME, t), 1 - ramp(w.stop - hunt.FADE_TIME, w.stop, t))
  end
  return w.xs + w.dir * D, w.y + bob, w.S / 2, frame, a
end

-- jawsAt returns where a pack wolf's jaws are at t (unmirrored).
function runProto:jawsAt(w, t)
  local x, y = self:packAt(w, t)
  return x + w.dir * (w.jaws[1] - 0.5) * w.S, y + (0.5 - w.jaws[2]) * w.S
end

-- jawsTime returns when a pack wolf's jaws reach X along its run (its start when they are past it already, its end when
-- they never do).
function runProto:jawsTime(w, X)
  local D = (X - w.xs - w.dir * (w.jaws[1] - 0.5) * w.S) * w.dir
  if D <= 0 then
    return w.born
  end
  if D >= w.way or w.v <= 0 then
    return w.stop
  end
  local A = hunt.PACK_ACC
  local tau
  if D < w.v * A / 2 then
    tau = math.sqrt(2 * A * D / w.v)
  else
    tau = D / w.v + A / 2
  end
  return math.min(w.born + tau, w.stop)
end

-- runTime returns how long a pack wolf takes to run D from a standstill up to v.
local function runTime(D, v)
  local A = hunt.PACK_ACC
  if v <= 0 then
    return 0
  end
  if D < v * A / 2 then
    return math.sqrt(2 * A * D / v)
  end
  return D / v + A / 2
end

-- planPack lays the pack out: each wolf's lane, size, way and time.
function runProto:planPack()
  local Pk = self.timing.Pack
  local s, FT = self.s, hunt.FADE_TIME
  local n = Pk.Lanes or 3
  local dir = (Pk.From or "OUTER") == "OUTER" and -1 or 1
  local v = math.min(Pk.Speed * s, hunt.PACK_SPEED * self.most)
  local frames = Pk.Frames or 4
  local function way(S)
    local hw = S / 2
    -- From the body grown by Margin on its From side (off the screen there on a full panel: it comes in out of the
    -- world), to the room's far side.
    local xs = dir < 0 and self.rxr - hw or self.rxl + hw
    local xe = dir < 0 and self.xl + hw or self.xr - hw
    return xs, math.max(0, (xe - xs) * dir)
  end
  local function crossing(S)
    local _, D = way(S)
    return math.max(runTime(D, v), 2 * FT)
  end
  local least = math.min(Pk.Size[1] * s, self.room)
  self.packSpread = math.max(0, span(Pk.Time) - crossing(least))
  self.packLongest = crossing(least)
  self.packDir = dir
  for k = 1, Pk.Count do
    local w = { lane = (k - 1) % n + 1, dir = dir, v = v, frames = frames, rate = Pk.FrameRate,
      jaws = Pk.Jaws or { 0.86, 0.42 } }
    w.S = math.min(between(Pk.Size) * s, self.room)
    w.bob = hunt.PACK_BOB * w.S
    local hw = w.S / 2
    local ly = self.bodyTop - self.h * (w.lane - 0.5) / n
    w.y = clamp(ly, self.yb + hw, math.max(self.yb + hw, self.yt - hw - w.bob))
    w.xs, w.way = way(w.S)
    w.born = Pk.Time[1] + self.packSpread * (Pk.Count > 1 and (k - 1) / (Pk.Count - 1) or 0)
      + hunt.PACK_JITTER * hunt.Random()
    w.stop = w.born + crossing(w.S)
    w.texture = self:take(LAYERS.pack)
    w.color = self:paint(w.texture, Pk, "BLEND")
    table.insert(self.pack, w)
    self.clear = math.max(self.clear, w.stop)
  end
end

-- planScraps gives each piece to a wolf of its lane, in order, up to CARRY_MOST each, and works out how each is carried;
-- the rest tear free once the last wolf has passed over them.
function runProto:planScraps()
  local C = self.timing
  local Pk, Sc = C.Pack, C.Scraps or {}
  local FT = hunt.FADE_TIME
  local n = Pk.Lanes or 3
  local s = self.s
  local lanes = {}
  for l = 1, n do lanes[l] = { pieces = {}, wolves = {} } end
  for k, w in ipairs(self.pack) do
    w.index = k
    table.insert(lanes[w.lane].wolves, w)
  end
  for _, c in ipairs(self.cells) do
    local l = self.h > 0 and clamp(math.floor((self.bodyTop - c.my) / self.h * n) + 1, 1, n) or 1
    table.insert(lanes[l].pieces, c)
  end
  local dir = self.packDir
  for _, lane in ipairs(lanes) do
    table.sort(lane.pieces, function(a, b) return a.mx * dir < b.mx * dir end)
    table.sort(lane.wolves, function(a, b) return a.born < b.born end)
    local nw = #lane.wolves
    if nw > 0 then
      local q = math.min(hunt.CARRY_MOST, math.ceil(#lane.pieces / nw))
      for i, c in ipairs(lane.pieces) do
        local j = math.floor((i - 1) / math.max(q, 1)) + 1
        if j <= nw then
          c.wolf = lane.wolves[j].index
        end
      end
    end
  end
  for _, c in ipairs(self.cells) do
    if c.wolf then
      self:planCarry(c, self.pack[c.wolf], Sc)
      -- Reached only as its wolf goes (a narrow Margin): it would leap from its place to its wolf's fading strength; or
      -- caught up with no time left to be seen in its jaws (CARRY_SEEN): it flutters down instead.
      local w = self.pack[c.wolf]
      if c.seize > w.stop - FT - EPS or c.seize + c.catch > w.stop - FT - hunt.CARRY_SEEN then
        c.wolf = nil
      end
    end
    if not c.wolf then
      self:planFlutter(c, Sc)
    end
    c.leave = c.wolf and c.seize or c.free
    self.clear = math.max(self.clear, c.stop)
  end
  self.flapRate = hunt.FLAP_RATE
  self.squash = hunt.FLAP_SQUASH
  local _ = FT + s
end

-- planCarry works out how a seized piece is carried: when its wolf's jaws reach its middle (the wolf seen), which
-- corner is pinned to them, how it turns to trail them and flaps, and how long it takes to be caught up (no corner past
-- TRAVEL_SPEED).
function runProto:planCarry(c, w, Sc)
  local FT = hunt.FADE_TIME
  c.seize = math.max(self:jawsTime(w, c.mx), w.born + hunt.SEEN * FT + 0.01 * FT)
  local jx, jy = self:jawsAt(w, c.seize)
  local sx, sy = self:shudder(c.seize)
  -- Trailing behind the jaws and a little below.
  local tx, ty = -w.dir, -hunt.TRAIL_DROOP
  local tl = hyp(tx, ty)
  c.tx, c.ty = tx / tl, ty / tl
  -- The corner it is seized by: the one least far to be caught up, its way to the jaws and its turn to trail them
  -- together (the nearest alone could turn it right round: a slow catch, the piece seen late in its jaws).
  local best = math.huge
  for i = 1, 4 do
    local q = c.c[i]
    local reach = 0
    for k = 1, 4 do
      reach = math.max(reach, hyp(c.c[k].x - q.x, c.c[k].y - q.y))
    end
    local turn = math.atan2(c.ty, c.tx) - math.atan2(c.my - q.y, c.mx - q.x)
    turn = (turn + math.pi) % (2 * math.pi) - math.pi
    local cost = hyp(q.x + sx - jx, q.y + sy - jy) + math.abs(turn) * reach
    if cost < best then best, c.pin, c.turn = cost, i, turn end
  end
  local p = c.c[c.pin]
  c.dx, c.dy = p.x + sx - jx, p.y + sy - jy
  c.offs = {}
  local R = 0
  for i = 1, 4 do
    c.offs[i] = { x = c.c[i].x - p.x, y = c.c[i].y - p.y }
    R = math.max(R, hyp(c.offs[i].x, c.offs[i].y))
  end
  c.R = R
  local turn = c.turn
  local rate = 2 * math.pi * hunt.FLAP_RATE
  c.flap = R > EPS and math.min(Sc.Flap or 0, 0.25 * self.most / (R * rate)) or 0
  c.squash = R > EPS and math.min(hunt.FLAP_SQUASH, 0.1 * self.most / (R * rate)) or 0
  c.phase = 2 * math.pi * hunt.Random()
  local wv = w.v + w.bob * math.pi * w.rate / w.frames
  local free = math.max(0.9 * self.most - wv - R * (c.flap * rate + c.squash * rate), 0.1 * self.most)
  c.catch = math.max(hunt.CATCH, self.most > 0 and 1.5 * (hyp(c.dx, c.dy) + (math.abs(turn) + c.flap) * R) / free
    or 0)
  c.stop = w.stop
end

-- planFlutter works out how a piece no wolf took flutters down once the last wolf has passed over its middle: tossed up
-- and blown along the run, falling, spinning, its way ending where it would leave the body grown by Margin or SCRAP_LIFE later.
function runProto:planFlutter(c, Sc)
  local FT = hunt.FADE_TIME
  local free = self.timing.Pack.Time[1]
  for _, w in ipairs(self.pack) do
    free = math.max(free, self:jawsTime(w, c.mx))
  end
  c.free = free
  local sx, sy = self:shudder(free)
  c.x0, c.y0 = c.mx + sx, c.my + sy
  local R = 0
  for i = 1, 4 do
    R = math.max(R, hyp(c.c[i].x - c.mx, c.c[i].y - c.my))
  end
  c.R = R
  c.vx = self.packDir * math.min(hunt.SCRAP_DRIFT * self.s, 0.2 * self.most)
  c.g = math.min((Sc.Fall or 0) * self.s, 0.4 * self.most / hunt.SCRAP_LIFE)
  -- Tossed up by the passing pack (no higher than keeps it inside, landing lower than it set off by its life's end).
  c.vy = math.min(hunt.SCRAP_KICK * self.s * (0.6 + 0.4 * hunt.Random()), 0.2 * self.most, 0.4 * c.g * hunt.SCRAP_LIFE)
  if c.g > 0 then
    c.vy = math.min(c.vy, math.sqrt(2 * c.g * math.max(0, self.yt - R - c.y0)))
  else
    c.vy = 0
  end
  c.spin = (hunt.Random() < 0.5 and -1 or 1) * (0.6 + 0.4 * hunt.Random()) * (Sc.Spin or 0)
  if R > EPS then
    c.spin = clamp(c.spin, -0.25 * self.most / R, 0.25 * self.most / R)
  end
  c.phase = 2 * math.pi * hunt.Random()
  local rate = 2 * math.pi * hunt.FLAP_RATE
  c.squash = R > EPS and math.min(hunt.FLAP_SQUASH, 0.1 * self.most / (R * rate)) or 0
  -- Its way: from where it lies until its corners (within R of its middle) would leave the body grown by Margin.
  local lo, hi = self.xl + R, self.xr - R
  local exit = hunt.SCRAP_LIFE
  if c.x0 < lo - EPS or c.x0 > hi + EPS or c.y0 < self.yb + R - EPS or c.y0 > self.yt - R + EPS then
    -- No room to turn: it stays where it is.
    exit = 0
  else
    if c.g > 0 then
      exit = math.min(exit, (c.vy + math.sqrt(c.vy * c.vy + 2 * c.g * math.max(0, c.y0 - (self.yb + R)))) / c.g)
    end
    if c.vx > 0 then
      exit = math.min(exit, math.max(0, hi - c.x0) / c.vx)
    elseif c.vx < 0 then
      exit = math.min(exit, math.max(0, c.x0 - lo) / -c.vx)
    end
  end
  local life = exit
  c.pace = 1
  if life < 2 * FT then
    c.pace = life / (2 * FT)
    life = 2 * FT
  end
  c.stop = free + life
end

-- cellAt returns a piece's corners at t (unmirrored; UL, LL, UR, LR of its art), its strength (of its own) and its
-- middle.
function runProto:cellAt(c, t)
  local In = self.timing.Body.In
  local out = c.out or {}
  c.out = out
  if t < c.leave then
    local sx, sy = self:shudder(t)
    for i = 1, 4 do
      local p = c.c[i]
      local o = out[i] or {}
      o.x, o.y, o.u, o.v = p.x + sx, p.y + sy, p.u, p.v
      out[i] = o
    end
    return out, ramp(In[1], In[2], t), c.mx + sx, c.my + sy
  end
  local rate = 2 * math.pi * hunt.FLAP_RATE
  if c.wolf then
    local w = self.pack[c.wolf]
    local tt = math.min(t, c.stop)
    local cc = smoothstep(c.seize, c.seize + c.catch, tt)
    local jx, jy = self:jawsAt(w, tt)
    local px, py = jx + c.dx * (1 - cc), jy + c.dy * (1 - cc)
    local wave = rate * (tt - c.seize) + c.phase
    local phi = (c.turn + c.flap * math.sin(wave)) * cc
    local k = 1 - c.squash * (0.5 - 0.5 * math.cos(wave)) * cc
    local cr, sr = math.cos(phi), math.sin(phi)
    local nx, ny = -c.ty, c.tx
    local sumx, sumy = 0, 0
    for i = 1, 4 do
      local d = c.offs[i]
      local rx, ry = d.x * cr - d.y * sr, d.x * sr + d.y * cr
      local along, side = rx * c.tx + ry * c.ty, (rx * nx + ry * ny) * k
      local o = out[i] or {}
      o.x, o.y, o.u, o.v = px + c.tx * along + nx * side, py + c.ty * along + ny * side, c.c[i].u, c.c[i].v
      out[i] = o
      sumx, sumy = sumx + o.x / 4, sumy + o.y / 4
    end
    -- Fading with its wolf as it goes (taken, it is already seen: the wolf's own coming in is not its).
    local a = t < w.stop and 1 - ramp(w.stop - hunt.FADE_TIME, w.stop, t) or 0
    return out, math.min(ramp(In[1], In[2], t), a), sumx, sumy
  end
  local tau = (math.min(t, c.stop) - c.free) * c.pace
  local x, y = c.x0 + c.vx * tau, c.y0 + c.vy * tau - c.g * tau * tau / 2
  local ang = c.spin * tau
  local k = 1 - c.squash * (0.5 - 0.5 * math.cos(rate * tau + c.phase)) * math.min(1, tau / hunt.FADE_TIME)
  local cr, sr = math.cos(ang), math.sin(ang)
  for i = 1, 4 do
    local dx, dy = c.c[i].x - c.mx, (c.c[i].y - c.my) * k
    local o = out[i] or {}
    o.x, o.y, o.u, o.v = x + dx * cr - dy * sr, y + dx * sr + dy * cr, c.c[i].u, c.c[i].v
    out[i] = o
  end
  return out, math.min(ramp(In[1], In[2], t), clamp((c.stop - t) / hunt.FADE_TIME, 0, 1)), x, y
end

-- cordAt returns a snapping cord's frame end at t (unmirrored), its free end and its strength (of its own).
function runProto:cordAt(c, t)
  local In = self.timing.Body.In
  local ain = ramp(In[1], In[2], t)
  if t < c.ts then
    return c.ax, c.ay, c.bx, c.by, ain
  end
  local g = smoothstep(c.ts, c.ts + c.whipT, t)
  local ang = c.whip * g
  local k = 1 - hunt.CORD_RECOIL * g
  local dx, dy = (c.bx - c.ax) * k, (c.by - c.ay) * k
  local cr, sr = math.cos(ang), math.sin(ang)
  return c.ax, c.ay, c.ax + dx * cr - dy * sr, c.ay + dx * sr + dy * cr,
    math.min(ain, 1 - ramp(c.ts, c.ts + hunt.CORD_OUT, t))
end

-- planFalls lays the frame out at rest and works out how each bone is knocked down: when, about which end, which way it
-- turns, and where its way ends.
-- placeSides lays the close's bones on the theme's own rest frame (Sides, by the panel's size: Full, else Small when
-- panel:IsSmall(), BetterBags next/panel.lua): each side it names a bone along the body's side from corner to corner,
-- its middle line At outside it (negative inside), Width thick (its band's), scaled; a side it leaves out, none.
function runProto:placeSides(list, sides)
  local small = type(self.panel.IsSmall) == "function" and self.panel:IsSmall() or false
  local set = sides[small and "Small" or "Full"]
  if set == nil then
    return list
  end
  local B = self.timing.Bones
  local band = B.Band or { 0.2, 0.8 }
  local tall = band[2] - band[1]
  local L, R, T, Bt = self.bodyLeft, self.right, self.bodyTop, self.bottom
  local out = {}
  for _, b in ipairs(list) do
    local at = set[b.side]
    if at ~= nil then
      local mm = math.max(b.mid, 1 - b.mid)
      local H = at.Width * self.s / tall
      b.H = self.room > 0 and math.min(H, self.room / (4 * mm)) or 0
      b.hr, b.Lend = b.H * mm, b.H * hunt.END_ASPECT
      b.er = (1 - b.endAt) * b.Lend
      -- Held as Over is: no further out than the body grown by Margin holds it, no further in than its middle.
      b.o = clamp(at.At * self.s, -math.min(self.w, self.h) / 2, math.max(-math.min(self.w, self.h) / 2,
        b.m - b.hr))
      b.e = 0
      local o = b.o
      if b.side == "INNER" then
        b.sx, b.sy, b.len = L - o, Bt, self.h
      elseif b.side == "TOP" then
        b.sx, b.sy, b.len = L, T + o, self.w
      elseif b.side == "OUTER" then
        b.sx, b.sy, b.len = R + o, T, self.h
      else
        b.sx, b.sy, b.len = R, Bt - o, self.w
      end
      table.insert(out, b)
    end
  end
  return out
end

function runProto:planFalls()
  local Fb = self.timing.Bones
  local FT = hunt.FADE_TIME
  local list = self:planFrame(Fb)
  if Fb.Sides ~= nil then
    list = self:placeSides(list, Fb.Sides)
  end
  local dir = self.packDir
  -- The From side's bone first, the top, the bottom, the far side's last.
  local first = dir < 0 and "OUTER" or "INNER"
  local order = { [first] = 0, TOP = 0.35, BOTTOM = 0.55, [first == "OUTER" and "INNER" or "OUTER"] = 1 }
  for _, b in ipairs(list) do
    b.knock = Fb.Time[1] + span(Fb.Time) * order[b.side]
    -- The pivot: a side's bottom end; the top's and bottom's end the pack runs toward.
    local tipX, tipY = b.sx + b.tx * b.len, b.sy + b.ty * b.len
    local atTail
    if b.side == "INNER" or b.side == "OUTER" then
      atTail = b.ty > 0
    else
      atTail = b.tx * dir < 0
    end
    b.pa = atTail and 0 or b.len
    b.px, b.py = atTail and b.sx or tipX, atTail and b.sy or tipY
    local fx, fy = (atTail and tipX or b.sx) - b.px, (atTail and tipY or b.sy) - b.py
    local cross = fx * (self.cy - b.py) - fy * (self.cx - b.px)
    b.sgn = cross >= 0 and 1 or -1
    local reach = b.len + b.er + b.hr
    b.spin = reach > EPS and math.min(Fb.Spin or 0, 0.35 * self.most / (2 * hunt.BONE_LIFE * reach)) or 0
    b.g = math.min((Fb.Fall or 0) * self.s, 0.35 * self.most / hunt.BONE_LIFE)
    -- Where its way ends: sampled, then halved down (its corners within er along and hr across of its ends).
    local function outside(tau)
      local ang, drop = b.sgn * b.spin * tau * tau, b.g * tau * tau / 2
      local cr, sr = math.cos(ang), math.sin(ang)
      for _, a in ipairs({ -b.er, b.len + b.er }) do
        for _, side in ipairs({ -b.hr, b.hr }) do
          local lx = b.sx + b.tx * a + b.nx * side - b.px
          local ly = b.sy + b.ty * a + b.ny * side - b.py
          local x, y = b.px + lx * cr - ly * sr, b.py + lx * sr + ly * cr - drop
          if x < self.xl - EPS or x > self.xr + EPS or y < self.yb - EPS or y > self.yt + EPS then
            return true
          end
        end
      end
      return false
    end
    local exit = hunt.BONE_LIFE
    if outside(0) then
      exit = 0
    else
      local lo = 0
      for n = 1, 16 do
        local tau = hunt.BONE_LIFE * n / 16
        if outside(tau) then
          local hi = tau
          for _ = 1, 12 do
            local m = (lo + hi) / 2
            if outside(m) then hi = m else lo = m end
          end
          exit = lo
          break
        end
        lo = tau
      end
    end
    local life = exit
    b.pace = 1
    if life < 2 * FT then
      b.pace = life / (2 * FT)
      life = 2 * FT
    end
    b.stop = b.knock + life
  end
  self.falls = list
  return list
end

-- tieAt returns a knot of the frame at t (unmirrored), its half size and its strength (of its own): in over In, then
-- dropping and fading over 2 FADE_TIME once the first of its bones is knocked.
function runProto:tieAt(k, t)
  local In = self.timing.Body.In
  local tau = math.max(0, math.min(t, k.stop) - k.knock)
  local reach = k.half * math.sqrt(2)
  local x, y = self:hold(k.x, k.y - k.g * tau * tau / 2, reach, reach)
  local a = math.min(ramp(In[1], In[2], t), 1 - ramp(k.knock, k.stop, t))
  return x, y, k.half, a
end

-- fallAt returns a bone's pivot at t (unmirrored), its turn and its strength (of its own).
function runProto:fallAt(b, t)
  local In = self.timing.Body.In
  local tau = math.max(0, math.min(t, b.stop) - b.knock) * b.pace
  local a = math.min(ramp(In[1], In[2], t), clamp((b.stop - t) / hunt.FADE_TIME, 0, 1))
  return b.px, b.py - b.g * tau * tau / 2, b.sgn * b.spin * tau * tau, a
end

function runProto:beginClose()
  local C = self.timing
  local Sn, Bd, Pk, Fb, Du = C.Snap, C.Body, C.Pack, C.Bones, C.Dust
  if Bd == nil or Pk == nil then
    return
  end
  local s, FT = self.s, hunt.FADE_TIME
  self.shake1, self.shake2 = 2 * math.pi * hunt.Random(), 2 * math.pi * hunt.Random()
  self.tremble = 0
  if Sn ~= nil then
    self.tremble = math.min((Sn.Tremble or 0) * s, self.margin / 2,
      0.3 * self.most / (2 * math.pi * hunt.TREMBLE_RATE * 1.2))
    self.shakeFrom, self.shakeTo = Sn.Time[1], math.max(Pk.Time[1], Sn.Time[2])
  end
  local tile = Bd.Tile and Bd.Tile * s
  self.cells = self:lattice(Bd.Cell * s, hunt.MAX_CELLS, Bd.Jitter or 0, tile)
  for _, c in ipairs(self.cells) do
    -- Its rim under it: lighter rawhide, its whole art (Rim) round the piece.
    if Bd.Rim ~= nil then
      c.rim = self:take(LAYERS.pieceRim)
      c.rimColor = self:paint(c.rim, Bd, "BLEND", Bd.RimColor or "White", Bd.Rim)
    end
    c.texture = self:take(LAYERS.piece)
    c.color = self:paint(c.texture, Bd, "BLEND", nil, nil, "REPEAT", "REPEAT")
  end
  self.rimW = (Bd.RimWidth or 4) * s
  self:planPack()
  self:planScraps()
  -- The frame, knocked down.
  if Fb ~= nil then
    for _, b in ipairs(self:planFalls()) do
      b.shaft = self:take(LAYERS.fall)
      b.color = self:paint(b.shaft, Fb, "BLEND", nil, nil, "REPEAT", "CLAMP")
      b.tail = self:take(LAYERS.fallKnob)
      self:paint(b.tail, Fb, "BLEND", nil, Fb.End)
      b.tip = self:take(LAYERS.fallKnob)
      self:paint(b.tip, Fb, "BLEND", nil, Fb.End)
      self.clear = math.max(self.clear, b.stop)
    end
    -- A knot at each crossing, dropping and fading once the first of its bones is knocked.
    if Fb.Knot ~= nil then
      -- Where two of its bones cross (none where a side has no bone).
      local by = {}
      for _, b in ipairs(self.falls) do by[b.side] = b end
      local L, R, T, Bt = self.bodyLeft, self.right, self.bodyTop, self.bottom
      local crossings = {}
      -- And only at the corners the theme names (Corners, by size: where its rest art has a corner piece; every
      -- crossing without).
      local small = type(self.panel.IsSmall) == "function" and self.panel:IsSmall() or false
      local named = Fb.Corners and Fb.Corners[small and "Small" or "Full"]
      local allowed
      if named ~= nil then
        allowed = {}
        for _, corner in ipairs(named) do allowed[corner] = true end
      end
      for _, pair in ipairs({ { "INNER", "TOP", "TOPINNER" }, { "TOP", "OUTER", "TOPOUTER" },
        { "OUTER", "BOTTOM", "BOTTOMOUTER" }, { "BOTTOM", "INNER", "BOTTOMINNER" } }) do
        local a, b = by[pair[1]], by[pair[2]]
        if a and b and (allowed == nil or allowed[pair[3]]) then
          local side = by.INNER == a or by.INNER == b
          local top = by.TOP == a or by.TOP == b
          local x = side and L - by.INNER.o or R + by.OUTER.o
          local y = top and T + by.TOP.o or Bt - by.BOTTOM.o
          table.insert(crossings, { corner = pair[3], x = x, y = y, bones = { a, b } })
        end
      end
      for _, k in ipairs(crossings) do
        k.knock = math.min(k.bones[1].knock, k.bones[2].knock)
        k.stop = k.knock + 2 * FT
        k.half = math.min((Fb.KnotSize or 28) * s / 2, self.room / 4)
        k.g = math.min((Fb.Fall or 0) * s, 0.35 * self.most / (2 * FT))
        k.texture = self:take(LAYERS.tie)
        k.color = self:paint(k.texture, Fb, "BLEND", nil, Fb.Knot)
        table.insert(self.ties, k)
        self.clear = math.max(self.clear, k.stop)
      end
    end
  end
  -- The cords round the sides, from the frame to their holes in the hide.
  if Sn ~= nil and (Sn.Laces or 0) > 0 then
    -- Round the sides the frame has a bone on (every side without a frame), from that bone's middle line.
    local sides, at = {}, {}
    for _, b in ipairs(self.falls) do
      at[b.side] = b.o
    end
    for i, name in ipairs({ "INNER", "TOP", "OUTER", "BOTTOM" }) do
      if #self.falls == 0 or at[name] ~= nil then
        table.insert(sides, i)
      end
    end
    local n = Sn.Laces
    local L, R, T, Bt = self.bodyLeft, self.right, self.bodyTop, self.bottom
    local whip = Sn.Whip or 1
    local names = { "INNER", "TOP", "OUTER", "BOTTOM" }
    for k = 1, n do
      local which = (k - 1) % #sides + 1
      local side = sides[which]
      local o = at[names[side]] or math.min(hunt.CORD_OUT_OF * s, self.margin)
      -- Its hole at least CORD_MIN past its frame end (a bone inside the body, the lintel's, would leave none).
      local hole = math.min(math.max(hunt.CORD_HOLE * s, hunt.CORD_MIN * s - o), math.min(self.w, self.h) / 2)
      local onSide = math.floor((n - which) / #sides) + 1
      local f = (math.floor((k - 1) / #sides) + 0.5) / onSide
      local c = {}
      if side == 1 then
        c.ax, c.ay, c.bx, c.by = L - o, Bt + f * self.h, L + hole, Bt + f * self.h
      elseif side == 2 then
        c.ax, c.ay, c.bx, c.by = L + f * self.w, T + o, L + f * self.w, T - hole
      elseif side == 3 then
        c.ax, c.ay, c.bx, c.by = R + o, T - f * self.h, R - hole, T - f * self.h
      else
        c.ax, c.ay, c.bx, c.by = R - f * self.w, Bt - o, R - f * self.w, Bt + hole
      end
      c.ts = Sn.Time[1] + span(Sn.Time) * hunt.Random()
      c.whip = (k % 2 == 0 and 1 or -1) * whip
      local length = hyp(c.bx - c.ax, c.by - c.ay)
      c.whipT = math.max(hunt.WHIP_TIME, self.most > 0 and 1.5 * (whip + 1) * length / (0.4 * self.most) or 0)
      c.texture = self:take(LAYERS.cord)
      c.color = self:paint(c.texture, Sn, "BLEND")
      table.insert(self.cords, c)
      self.clear = math.max(self.clear, c.ts + hunt.CORD_OUT)
    end
  end
  -- The dust: half (at most one a cord) puffed out at the snapping cords, the rest kicked up behind the paws.
  if Du ~= nil then
    local arts = Du.Textures or { Du.Texture }
    local atCords = math.min(#self.cords, math.floor(Du.Count / 2))
    if #self.pack == 0 then
      atCords = math.min(#self.cords, Du.Count)
    end
    for i = 1, Du.Count do
      local art = arts[(i - 1) % #arts + 1]
      if i <= atCords then
        local c = self.cords[i]
        local dx, dy = c.bx - c.ax, c.by - c.ay
        local l = math.max(hyp(dx, dy), EPS)
        local v = hunt.DUST_UP * s
        c.dust = self:makeMote(Du, "dust", i, c.ts, c.bx, c.by, -dx / l * v * 0.5, -dy / l * v * 0.5 + 0.3 * v,
          "BLEND", LAYERS.dust, art)
      elseif #self.pack > 0 then
        local w = self.pack[(i - atCords - 1) % #self.pack + 1]
        local born = w.born + (w.stop - w.born) * (0.15 + 0.7 * hunt.Random())
        local x, y = self:packAt(w, born)
        local kick = hunt.DUST_KICK * s * (0.5 + 0.5 * hunt.Random())
        self:makeMote(Du, "dust", i, born, x - w.dir * 0.2 * w.S, y - 0.4 * w.S, -w.dir * kick,
          hunt.DUST_UP * s * (0.5 + 0.5 * hunt.Random()), "BLEND", LAYERS.dust, art)
      end
    end
  end
  local _ = FT
end

function runProto:drawClose(t)
  if self.timing.Body == nil or self.timing.Pack == nil then
    return
  end
  local strength = self.strength
  -- The pieces: shaking where they lie, then carried or fluttering.
  for _, c in ipairs(self.cells) do
    local pts, a = self:cellAt(c, t)
    if a <= 0 then
      c.texture:Hide()
    else
      local q = {}
      for i, p in ipairs(pts) do
        q[i] = { x = p.x, y = p.y, u = p.u, v = p.v }
      end
      self:fit(q)
      -- Taken, over its wolf: in its jaws.
      local carried = c.wolf ~= nil and t >= c.leave
      if carried ~= c.lifted then
        c.texture:SetDrawLayer("ARTWORK", carried and LAYERS.carried or LAYERS.piece)
        if c.rim then c.rim:SetDrawLayer("ARTWORK", carried and LAYERS.carriedRim or LAYERS.pieceRim) end
        c.lifted = carried
      end
      -- Its rim stays unseen until the pieces are whole (In's end), then comes in over FADE_TIME: under a piece still
      -- coming in, every rim showed through as a light lattice over the bag. (In ends by Vanish's start and Vanish is at
      -- least PANEL_FADE, so every rim is in before the first piece can be taken.)
      local rimA = c.rim and math.min(a, ramp(self.timing.Body.In[2], self.timing.Body.In[2] + hunt.FADE_TIME, t)) or 0
      if c.rim ~= nil and rimA <= 0 then
        c.rim:Hide()
      elseif c.rim ~= nil then
        -- Its rim: each corner out from its middle by RimWidth (so a ragged piece has a ragged rim), lighter at its top
        -- (SetGradient VERTICAL: its first colour at the bottom, its second at the top, as BetterBags' wash,
        -- next/panel.lua paintWash), with style:CreateColor as Stampede's drawKodo.
        local mx, my = (q[1].x + q[2].x + q[3].x + q[4].x) / 4, (q[1].y + q[2].y + q[3].y + q[4].y) / 4
        local r = {}
        for i, p in ipairs(q) do
          local dx, dy = p.x - mx, p.y - my
          local l = hyp(dx, dy)
          local k = l > EPS and self.rimW / l or 0
          r[i] = { x = p.x + dx * k, y = p.y + dy * k, u = (i == 3 or i == 4) and 1 or 0, v = (i == 2 or i == 4) and 1 or 0 }
        end
        self:fit(r)
        -- quad mirrors a quad on a panel on the left by trading its UR and LL slots, which runs its upper slots down a
        -- side (lit evenly: the second review); handed its corners mirrored about its upright, it keeps its top pair in
        -- the top slots there too. (Where they land is read back all the same: a concave piece is renamed.)
        local sa, sb, sc, sd
        if self.mirrored then
          sa, sb, sc, sd = self:quad(c.rim, r[3], r[4], r[1], r[2])
        else
          sa, sb, sc, sd = self:quad(c.rim, r[1], r[2], r[3], r[4])
        end
        -- Lit from the top on the screen, wherever its corners landed: the upper slots (UL, UR) as bright as they are
        -- high over the lower (LL, LR), up to its colour, down to RIM_SHADE of it; even across when they are side by
        -- side (a piece turned a quarter), so a turning piece's light never jumps.
        local ux, uy = (sa.x + sc.x) / 2, (sa.y + sc.y) / 2
        local lx, ly = (sb.x + sd.x) / 2, (sb.y + sd.y) / 2
        local len = hyp(ux - lx, uy - ly)
        local up = len > EPS and 0.5 + 0.5 * (uy - ly) / len or 0.5
        local rc, ra = c.rimColor, c.rimColor[4] * rimA * strength
        local d = hunt.RIM_SHADE
        local function at(k)
          local m = d + (1 - d) * k
          return { rc[1] * m, rc[2] * m, rc[3] * m }
        end
        c.rim:SetGradient("VERTICAL", style:CreateColor(at(1 - up), ra), style:CreateColor(at(up), ra))
      end
      self:quad(c.texture, q[1], q[2], q[3], q[4])
      tint(c.texture, c.color, a * strength)
    end
    if a <= 0 and c.rim then c.rim:Hide() end
  end
  -- The knots: at rest, then dropping away.
  for _, k in ipairs(self.ties) do
    local x, y, half, a = self:tieAt(k, t)
    if a <= 0 or half <= EPS then
      k.texture:Hide()
    else
      self:turned(k.texture, x, y, half, 0)
      tint(k.texture, k.color, a * strength)
    end
  end
  -- The cords: snapping.
  if #self.cords > 0 then
    local wide = (self.timing.Snap.Width or 4) * self.s / hunt.LACE_BAND
    for _, c in ipairs(self.cords) do
      local ax, ay, bx, by, a = self:cordAt(c, t)
      local l = hyp(bx - ax, by - ay)
      if a <= 0 or l <= EPS or wide <= EPS then
        c.texture:Hide()
      else
        self:strip(c.texture, ax, ay, bx, by, -(by - ay) / l, (bx - ax) / l, wide / 2, wide / 2, 0,
          l / (wide * hunt.LACE_ASPECT))
        tint(c.texture, c.color, a * strength)
      end
    end
  end
  -- The bones: at rest, then toppling.
  for _, b in ipairs(self.falls) do
    local px, py, ang, a = self:fallAt(b, t)
    if a <= 0 or b.H <= EPS then
      b.shaft:Hide()
      b.tail:Hide()
      b.tip:Hide()
    else
      local cr, sr = math.cos(ang), math.sin(ang)
      local function moved(q)
        for _, p in ipairs(q) do
          local lx, ly = p.x - b.px, p.y - b.py
          p.x, p.y = px + lx * cr - ly * sr, py + lx * sr + ly * cr
        end
        return self:fit(q)
      end
      local shaft, tail, tip = bonePieces(b, b.sx, b.sy, b.len, b.Lend)
      for _, piece in ipairs({ { b.shaft, shaft }, { b.tail, tail }, { b.tip, tip } }) do
        if piece[2] then
          local q = moved(piece[2])
          self:quad(piece[1], q[1], q[2], q[3], q[4])
          tint(piece[1], b.color, a * strength)
        else
          piece[1]:Hide()
        end
      end
    end
  end
  -- The pack: galloping, facing its way.
  for _, w in ipairs(self.pack) do
    local x, y, half, frame, a = self:packAt(w, t)
    if a <= 0 or half <= EPS then
      w.texture:Hide()
    else
      local u0, u1 = (frame - 1) / w.frames, frame / w.frames
      if w.dir < 0 then u0, u1 = u1, u0 end
      local q = self:fit({ { x = x - half, y = y + half, u = u0, v = 0 }, { x = x - half, y = y - half, u = u0, v = 1 },
        { x = x + half, y = y + half, u = u1, v = 0 }, { x = x + half, y = y - half, u = u1, v = 1 } })
      self:quad(w.texture, q[1], q[2], q[3], q[4])
      tint(w.texture, w.color, a * strength)
    end
  end
  self:drawMotes(t, strength)
end

-- bound returns when the run's last part will have gone at the latest, from its body and numbers alone (nothing taken;
-- closed form): the bones and the hide drawn out as they would be, every wolf, ring, piece, bone and mote its longest.
function runProto:bound()
  local O, FT = self.timing, hunt.FADE_TIME
  local last = self.part
  local function at(t)
    last = math.max(last, t)
  end
  if self.phase == "Open" then
    local Bo, Kn, Hi, Wo, Ri, Wi = O.Bones, O.Knots, O.Hide, O.Wolves, O.Rings, O.Wisps
    if Hi ~= nil then
      self:planHide()
    end
    if (Bo ~= nil or Hi ~= nil) and O.Away ~= nil then
      at(O.Away[2] + self.delay)
    end
    local bonesEnd = 0
    if Bo ~= nil then
      for _, b in ipairs(self:planBones()) do
        bonesEnd = math.max(bonesEnd, b.b0 + b.dur)
      end
    end
    local ringsBorn = 0
    if Wo ~= nil then
      at(Wo.Time[2])
      if Ri ~= nil then
        ringsBorn = Wo.Time[2] + math.max(0, Ri.Count - 1) * (Ri.Every or 0)
        at(ringsBorn + lifeMost(Ri.Life))
      end
    end
    if Wi ~= nil then
      local born = 0
      if Kn ~= nil then born = math.max(born, bonesEnd + 0.5 * Kn.Time) end
      if Ri ~= nil then born = math.max(born, ringsBorn + 0.1) end
      at(born + lifeMost(Wi.Life))
    end
    return last
  end
  local Sn, Bd, Pk, Fb, Du = O.Snap, O.Body, O.Pack, O.Bones, O.Dust
  if Bd == nil or Pk == nil then
    return last
  end
  local s = self.s
  local v = math.min(Pk.Speed * s, hunt.PACK_SPEED * self.most)
  local least = math.min(Pk.Size[1] * s, self.room)
  local D = math.max(0, (self.rxr - self.rxl) - least)
  local crossing = math.max(runTime(D, v), 2 * FT)
  local spread = math.max(0, span(Pk.Time) - crossing)
  local packEnd = Pk.Time[1] + spread + hunt.PACK_JITTER + crossing
  at(packEnd)
  at(packEnd + math.max(hunt.SCRAP_LIFE, 2 * FT))
  if Fb ~= nil then
    at(Fb.Time[2] + math.max(hunt.BONE_LIFE, 2 * FT))
  end
  if Sn ~= nil then
    at(Sn.Time[2] + hunt.CORD_OUT)
  end
  if Du ~= nil then
    at(math.max(packEnd, Sn and Sn.Time[2] or 0) + lifeMost(Du.Life))
  end
  return last
end

function runProto:Draw(t)
  local O = self.timing
  if self.phase == "Open" then
    if not self.released then
      self:drawOpen(t)
    end
    return smoothstep(O.Reveal[1], O.Reveal[2], t)
  end
  if not self.released then
    self:drawClose(t)
  end
  if t >= O.Hide - EPS then
    return 0
  end
  return 1 - smoothstep(O.Vanish[1], O.Vanish[2], t)
end

function runProto:Unfold(t)
  return self:Draw(t)
end

function runProto:Raise(t)
  return self:Draw(t)
end

function runProto:Linger(t)
  self.elapsed = t or self.part
  if self.released then
    return
  end
  if self.elapsed >= self.clear then
    self:Release()
    return
  end
  self:Draw(self.elapsed)
  hunt.living[self] = true
  local driver = hunt:Layer().driver
  if driver:GetScript("OnUpdate") == nil then
    driver:SetScript("OnUpdate", function(_, elapsed)
      hunt:Step(elapsed)
    end)
  end
end

function hunt:ReleasePanel(panel)
  for run in pairs(self.living) do
    if run.panel == panel then
      run:Release()
    end
  end
  if next(self.living) == nil and self.layer ~= nil then
    self.layer.driver:SetScript("OnUpdate", nil)
  end
end

hunt.OnError = nil

local function fail(run, err)
  pcall(run.Release, run)
  local report = hunt.OnError
  if report == nil and type(geterrorhandler) == "function" then
    report = geterrorhandler()
  end
  if report ~= nil then
    pcall(report, err)
  end
end

function hunt:Step(elapsed)
  local due = {}
  for run in pairs(self.living) do
    table.insert(due, run)
  end
  for _, run in ipairs(due) do
    if self.living[run] then
      run.elapsed = run.elapsed + elapsed
      if run.elapsed >= run.clear then
        run:Release()
      else
        local ok, err = pcall(run.Draw, run, run.elapsed)
        if not ok then
          fail(run, err)
        end
      end
    end
  end
  if next(self.living) == nil then
    self:Layer().driver:SetScript("OnUpdate", nil)
  end
end

function runProto:Release()
  hunt.living[self] = nil
  if self.released then
    return
  end
  self.released = true
  for _, t in ipairs(self.taken) do
    t:Hide()
    table.insert(hunt.pool, t)
  end
  self.bones, self.knots, self.laces, self.hide, self.hem, self.wolves, self.rings, self.motes = {}, {}, {}, {}, {}, {},
    {}, {}
  self.cells, self.pack, self.cords, self.falls, self.ties, self.taken = {}, {}, {}, {}, {}, {}
  self.mesh = nil
  self.own = {}
end

hunt:Init()
