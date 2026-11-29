#!/usr/bin/env python3
# Makes the Races - Windshaper Skyborne theme's art (a BetterBags Next theme, themes/next/WindshaperSkyborne.lua): a
# shaman's storm-sky, wild and luminous. A cerulean enamel band between thin silver rails, round silver medallions in
# its corners (a silver wind curl swirling about a glowing pale-cyan windstone), silver wind curls inlaid along the bands
# all blowing one way round the frame, small silver feathers caught on the bands at odd angles, a windstone in a silver
# setting; a deep storm-slate body with faint swirling currents; the crest (the classic Windshaper crest redrawn: a
# cerulean shield with the silver wind sigil and a windstone in its curl, a silver finial and scrolls, plumes streaming
# downwind); for the feather a weathered standing stone carved with the wind spiral, its windstone glowing, wind wisps
# spiralling up round it and torn clouds rising past; cerulean and silver tabs and buttons. And the Tempest engine's art
# (themes/next/Tempest.lua): the frame as a 9-slice source, the body, a torn storm-cloud bank, a wisp, a gust ribbon, a
# rushing band of wind that tiles sideways, a loose feather, a forked bolt, its flash, a rain streak, a broken wind ring,
# the crest, a windstone glint, a soft glow and a mote. Every shape is this addon's own drawing in the race's spirit; no
# game file is copied. Asymmetric by intent: the wind blows from the left (the inner side) toward the right; lit from the
# top left (the cloud bank and the wisp mostly from above, as an engine may turn them over). Supersampled; every random
# source is seeded, so runs are byte-identical. Standard library only.
#
# The Skyborne family (§56): this imports High Order's drawing (tools/next_highorderskyborne.py) rather than copying it,
# so the family stays one drawing: the PNG writer and checks, noise, the SDF helpers, paint() (with this theme's own
# materials through its shader argument), cloud_bank (restyled by its colors, rough, squash and soft arguments), Feather
# (its quill argument), the wind sigil's strokes (sigil_strokes), and the frame's geometry (BAND, BODY_IN, CR, MR,
# frame_o): window.png is a 9-slice of Slice 24 drawn 16 out of the body and 8 in, a round medallion in each corner
# slice, centred 12 in from both outer edges (4 out of the body's corner), radius 10.5; sigil.png (128) is that
# medallion alone, its disc 96 across, so drawn 28 across centred on a corner medallion it coincides with it.
#
# The frame's bands, from window.png's outer edge (o; the body's edge at 16): a soft shadow (0..2), the outer silver
# rail (2..4.2), a dark groove (4.2..4.7), cerulean enamel (4.7..11.3), a groove (11.3..11.8), the inner silver rail
# (11.8..14), a dark groove (14..14.6), a deep cerulean line (14.6..16); inside the body the frame's cast shadow and a
# silver hairline (19.6..20.4). The curls (current_*.png) are spans tiled along the bands over the enamel.
# crest.png (256) is drawn 96 x 96, its shield's point on its bottom row, centred; its windstone's middle at CREST_GEM.
# Run from the addon's root:
#   python tools/next_windshaperskyborne.py                 (everything, then the checks)
#   python tools/next_windshaperskyborne.py window crest    (only those)
#   python tools/next_windshaperskyborne.py check           (only the checks)
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import next_highorderskyborne as hos  # noqa: E402
from next_highorderskyborne import (  # noqa: E402
    Image, Noise, Lines, Strokes, Feather, clamp, smoothstep, mix, scale3, cover, dome, bevel, ramp, light_terms,
    paste_over, drop_shadow, cast, blur, glow_at, light_field, render, sd_chain, sd_poly, sigil_strokes, cloud_bank,
    first, report, read_rgba, check_seam, check_edges, check_middle, check_white, stats, check_opaque, lum_, frame_o,
    TAU, BLACK, LIGHT_TOP, BAND, BODY_IN, CR, MR)

OUT = os.path.join("textures", "next", "WindshaperSkyborne")
hos.OUT = OUT          # the shared Image.save and read_rgba write and read here (set at import: every worker re-imports)

# --- Palette (the theme's names: themes/next/WindshaperSkyborne.lua) -----------------------------------------------------

STORM = (0.055, 0.085, 0.13)
STORM_LIGHT = (0.16, 0.24, 0.33)
CERULEAN = (0.22, 0.5, 0.7)
CERULEAN_DEEP = (0.13, 0.35, 0.53)
SILVER = (0.59, 0.63, 0.68)
SILVER_PALE = (0.96, 0.98, 1.0)
SILVER_DEEP = (0.3, 0.33, 0.38)
CLOUD = (0.91, 0.93, 0.96)
CLOUD_DARK = (0.45, 0.5, 0.58)
WINDSTONE = (0.69, 0.93, 1.0)
LIGHTNING = (0.86, 0.95, 1.0)
CRIMSON = (0.52, 0.13, 0.17)

SILVER_RAMP = ((0.0, (0.035, 0.045, 0.065)), (0.2, (0.13, 0.15, 0.19)), (0.38, SILVER_DEEP), (0.56, SILVER),
               (0.74, (0.80, 0.84, 0.89)), (0.9, SILVER_PALE), (1.0, (1.0, 1.0, 1.0)))
ENAMEL_RAMP = ((0.0, (0.01, 0.035, 0.07)), (0.3, (0.04, 0.17, 0.30)), (0.45, CERULEAN_DEEP), (0.6, CERULEAN),
               (0.8, (0.45, 0.72, 0.88)), (1.0, (0.86, 0.96, 1.0)))
STONE_RAMP = ((0.0, (0.02, 0.12, 0.18)), (0.3, (0.12, 0.45, 0.58)), (0.55, (0.45, 0.80, 0.92)), (0.7, WINDSTONE),
              (0.88, (0.90, 0.99, 1.0)), (1.0, (1.0, 1.0, 1.0)))
CRIMSON_RAMP = ((0.0, (0.07, 0.01, 0.02)), (0.35, (0.28, 0.05, 0.08)), (0.56, CRIMSON), (0.78, (0.78, 0.32, 0.34)),
                (1.0, (1.0, 0.78, 0.76)))


def ws_shade(mat, p, nx, ny, nz, light=None):
    """This theme's materials: polished silver (cool, a crisp white highlight), cerulean enamel, a glowing windstone,
    storm-crimson enamel, weathered rock and plumes (both coloured by p), flat."""
    diff, hv, lz = light_terms(nx, ny, nz, light)
    if mat == "silver":
        col = ramp(SILVER_RAMP, 0.56 + (diff - lz) * 1.45 + p)
        s = 0.55 * hv ** 44
        return (min(1, col[0] + s * 0.95), min(1, col[1] + s * 0.98), min(1, col[2] + s))
    if mat == "enamel":
        col = ramp(ENAMEL_RAMP, 0.58 + (diff - lz) * 1.0 + p)
        s = 0.6 * hv ** 60
        return (min(1, col[0] + s), min(1, col[1] + s), min(1, col[2] + s))
    if mat == "windstone":
        col = ramp(STONE_RAMP, 0.64 + (diff - lz) * 0.8 + p)
        s = 0.85 * hv ** 50
        return (min(1, col[0] + s), min(1, col[1] + s), min(1, col[2] + s))
    if mat == "crimson":
        col = ramp(CRIMSON_RAMP, 0.56 + (diff - lz) * 1.0 + p)
        s = 0.5 * hv ** 50
        return (min(1, col[0] + s), min(1, col[1] + s), min(1, col[2] + s))
    if mat in ("rock", "plume"):
        k = 0.86 + (diff - lz) * (0.8 if mat == "rock" else 0.9)
        if k < 0.86:
            col = scale3(p, max(0.22, k / 0.86) * 0.97)
        else:
            col = mix(p, (0.97, 0.99, 1.0), 0.5 * clamp((k - 0.86) / 0.3))
        s = (0.05 if mat == "rock" else 0.14) * hv ** (12 if mat == "rock" else 20)
        return (min(1, col[0] + s), min(1, col[1] + s), min(1, col[2] + s))
    return p


def paint(w, h, sample, ss=3, light=None, wrap=False):
    return hos.paint(w, h, sample, ss, light, wrap, shader=ws_shade)


def flipped_h(img):
    out = Image(img.w, img.h)
    for y in range(img.h):
        for x in range(img.w):
            i, j = y * img.w + x, y * img.w + img.w - 1 - x
            out.r[i], out.g[i], out.b[i], out.a[i] = img.r[j], img.g[j], img.b[j], img.a[j]
    return out


# --- The wind curl (the medallion's, the stone's): arms spiralling out from a middle ------------------------------------

def spiral_arm(cx, cy, th0, turns, r0, r1, w0, wmax, w1, n=64):
    """A tapered arm turning clockwise (y down) from radius r0 to r1 over turns, thickest at its middle."""
    pts = []
    for k in range(n + 1):
        s = k / n
        th = th0 + turns * TAU * s
        rr = r0 + (r1 - r0) * s
        w = w0 + (wmax - w0) * smoothstep(0.0, 0.5, s) if s < 0.5 else wmax + (w1 - wmax) * smoothstep(0.5, 1.0, s)
        pts.append((cx + rr * math.cos(th), cy + rr * math.sin(th), w))
    return pts


def whirl(cx, cy, R):
    """The wind curl about a windstone: a main arm of a turn and a tenth, a thinner second arm across from it."""
    return Strokes([spiral_arm(cx, cy, -0.35 * math.pi, 1.1, 0.36 * R, 0.73 * R, 0.035 * R, 0.105 * R, 0.025 * R),
                    spiral_arm(cx, cy, 0.65 * math.pi, 0.62, 0.40 * R, 0.66 * R, 0.025 * R, 0.07 * R, 0.018 * R)])


class Medallion:
    """A round silver medallion of cerulean enamel: a silver wind curl swirling about a pale-cyan windstone. Disc radius
    R at (cx, cy)."""

    def __init__(self, cx, cy, R):
        self.cx, self.cy, self.R = cx, cy, R
        self.gr = 0.25 * R
        self.curl = whirl(cx, cy, R)

    def sample(self, x, y):
        R = self.R
        dx, dy = x - self.cx, y - self.cy
        r = math.hypot(dx, dy)
        d = r - R
        if d > 1.0:
            return None
        r0, r1 = 0.79 * R, 0.84 * R
        if r >= r1:
            # the silver rim: rounded, a fine engraved line along its middle
            t = (r - r1) / (R - r1)
            z = 0.09 * R * math.sin(math.pi * clamp(t)) ** 0.6 - 0.014 * R * math.exp(-((t - 0.5) / 0.07) ** 2)
            return d, z + 0.05 * R, "silver", 0.02, 1.0
        if r >= r0:
            return d, 0.03 * R, "silver", -0.24, 1.0
        gr = self.gr
        if r < gr:
            q = r / gr
            z = 0.06 * R + 0.12 * R * math.sqrt(max(0.0, 1 - q * q))
            return d, z, "windstone", 0.16 * (1 - q), 1.0
        if r < gr + 0.06 * R:
            t = (r - gr) / (0.06 * R)
            return d, 0.05 * R + 0.05 * R * math.sin(math.pi * t), "silver", 0.04, 1.0
        sd, across = self.curl.at(x, y)
        dome_z = 0.05 * R * (1 - (r / r0) ** 2)
        if sd < 0:
            z = dome_z + 0.05 * R + 0.07 * R * math.sqrt(max(0.0, 1 - across * across))
            return d, z, "silver", 0.05, 1.0
        th = math.atan2(dy, dx)
        g = 0.03 * math.sin(TAU * (4.5 * r / r0 - 2.0 * th / TAU)) * smoothstep(0.3 * R, 0.45 * R, r)
        halo = -0.13 * math.exp(-max(sd, 0.0) / (0.035 * R))
        return d, dome_z, "enamel", g + halo - 0.05 * (r / r0) ** 3, 1.0

    def light(self, img, k=1.0):
        """The windstone's own light over the enamel round it."""
        glow_at(img, self.cx, self.cy, 0.42 * self.R, 0.22 * k, WINDSTONE, cut=0.62 * self.R)


# --- The frame (window.png) -------------------------------------------------------------------------------------------

RAIL_OUT = (2.0, 4.2)
GROOVE_OUT = (4.2, 4.7)
ENAMEL = (4.7, 11.3)
GROOVE_MID = (11.3, 11.8)
RAIL_IN = (11.8, 14.0)
GROOVE = (14.0, 14.6)
DEEP_LINE = (14.6, 16.0)
HAIR = (19.6, 20.4)


def frame_sample(x, y, W=256.0, H=256.0):
    o, lit = frame_o(x, y, W, H)
    if o >= BAND - 1:
        return None
    if o < RAIL_OUT[0]:
        k = 0.2 if lit else 0.5
        a = k * smoothstep(-0.5, RAIL_OUT[0], o) ** 1.4
        return (-1.0, 0.0, "flat", BLACK, a) if a > 0.004 else None
    if o < RAIL_OUT[1]:
        return RAIL_OUT[0] - o, dome(o - RAIL_OUT[0], 2.2, 1.1), "silver", 0.02, 1.0
    if o < GROOVE_OUT[1]:
        return -1.0, 0.0, "flat", (0.02, 0.03, 0.05), 1.0
    if o < ENAMEL[1]:
        t = (o - ENAMEL[0]) / (ENAMEL[1] - ENAMEL[0])
        z = 0.32 * math.sin(math.pi * t) + 0.2
        return -1.0, z, "enamel", -0.05 + 0.05 * t, 1.0
    if o < GROOVE_MID[1]:
        return -1.0, 0.0, "flat", (0.02, 0.03, 0.05), 1.0
    if o < RAIL_IN[1]:
        return -1.0, dome(o - RAIL_IN[0], 2.2, 1.0), "silver", 0.0, 1.0
    if o < GROOVE[1]:
        return -1.0, 0.0, "flat", (0.02, 0.03, 0.05), 1.0
    if o < DEEP_LINE[1]:
        t = (o - DEEP_LINE[0]) / (DEEP_LINE[1] - DEEP_LINE[0])
        return -1.0, 0.0, "flat", mix((0.20, 0.52, 0.70), (0.07, 0.20, 0.32), t), 1.0
    if HAIR[0] <= o <= HAIR[1]:
        return -1.0, dome(o - HAIR[0], 0.8, 0.35), "silver", -0.04, 0.8
    if lit and o < BODY_IN + 3.5:
        return -1.0, 0.0, "flat", BLACK, 0.42 * (1 - (o - BODY_IN) / 3.5) ** 2
    return None


def corner_slice(x, y):
    return (x < BAND or x >= 256 - BAND) and (y < BAND or y >= 256 - BAND)


MEDALLIONS = [Medallion(cx, cy, MR) for cx in (CR, 256 - CR) for cy in (CR, 256 - CR)]


def window():
    img = paint(256, 256, frame_sample, 4)

    def med(x, y):
        for m in MEDALLIONS:
            if abs(x - m.cx) < 13 and abs(y - m.cy) < 13:
                return m.sample(x, y)
        return None
    meds = paint(256, 256, med, 4)
    drop_shadow(img, meds, (0.45, 0.65), 0.55, 0.6, clip=corner_slice)
    paste_over(img, meds)
    for m in MEDALLIONS:
        m.light(img)
    return img.save("window.png")


def sigil():
    """The corner medallion alone (its disc 96 across, centred), its shadow under it."""
    m = Medallion(64.0, 64.0, 48.0)
    disc = paint(128, 128, m.sample, 3)
    m.light(disc)
    img = Image(128, 128)
    drop_shadow(img, disc, (1.8, 2.6), 2.2, 0.55, onto=False)
    paste_over(img, disc)
    return img.save("sigil.png")


# --- The current: silver wind curls inlaid along the bands, all blowing one way round the frame ------------------------
# current_r.png (512 x 64, drawn 128 x 16 along the top band, tiled every 128): curls blowing right, their crests to the
# band's outer edge (its row 0 the band's outer edge, 4 pixels a unit). The others are the same curls turned so the
# wind runs round the frame (for a bag whose inner side is on the left): the bottom band's blow left (current_l), the
# inner band's up (current_u, 64 x 512) and the outer band's down (current_d); each crest toward the frame's outside.

CUR_W, CUR_H, CUR_S = 512, 64, 4.0      # 4 pixels a unit


def curl_chain(cx, cy, R):
    """A wave-curl blowing right: a thin tail rising from the lower left, sweeping over the top and curling in clockwise
    (y down), thickest over its crest."""
    tail = [(cx - 7.5 * R, cy + 0.55 * R, 0.04 * R), (cx - 5.6 * R, cy + 0.72 * R, 0.07 * R),
            (cx - 3.6 * R, cy + 0.62 * R, 0.11 * R), (cx - 2.1 * R, cy + 0.25 * R, 0.16 * R),
            (cx - 1.0 * R, cy - 0.62 * R, 0.21 * R), (cx - 0.15 * R, cy - 0.98 * R, 0.25 * R)]
    tail = hos.smooth_chain(tail, 6)
    spiral = []
    for k in range(1, 41):
        s = k / 40.0
        th = -0.5 * math.pi + 1.55 * math.pi * s
        rr = R * (1 - 0.66 * s)
        w = R * (0.25 - 0.19 * s)
        spiral.append((cx + rr * math.cos(th), cy + rr * math.sin(th), w))
    return tail + spiral


def current_base():
    """The right-blowing current in its own frame (x along, y across from the band's outer edge), repeating every
    CUR_W: three curls of different sizes, a gust grouping, never a mirror."""
    cy = (ENAMEL[0] + ENAMEL[1]) / 2 * CUR_S + 1.0
    curls = [(150.0, 11.0), (330.0, 9.0), (474.0, 7.5)]
    chains = []
    for cx, R in curls:
        for shift in (-CUR_W, 0.0, CUR_W):
            chains.append([(px + shift, py, pr * 1.6) for px, py, pr in curl_chain(cx, cy + 0.1 * R, R)])
    st = Strokes(chains, margin=4.0)

    def fn(x, y):
        x %= CUR_W
        d, across = st.at(x, y)
        if d > 1.5:
            return None
        return d, 1.6 + 2.2 * math.sqrt(max(0.0, 1 - across * across)), "silver", 0.06, 1.0
    return fn


def current_art(direction):
    base = current_base()
    if direction == "r":
        fn, w, h = base, CUR_W, CUR_H
    elif direction == "l":
        fn, w, h = (lambda x, y: base(CUR_W - x, CUR_H - y)), CUR_W, CUR_H
    elif direction == "u":
        fn, w, h = (lambda x, y: base(CUR_W - y, x)), CUR_H, CUR_W
    else:
        fn, w, h = (lambda x, y: base(y, CUR_H - x)), CUR_H, CUR_W
    part = paint(w, h, fn, 3, wrap=True)
    img = Image(w, h)
    off = (2, 3)
    cast(img, part, off, 1.6, 0.55, wrap_x=w > h, wrap_y=h > w, clip=False)
    return img


def currents():
    for d in "rlud":
        current_art(d).save("current_%s.png" % d)


# --- Feathers (the family's Feather: a long tapering vane, a central quill, fine barbs) ----------------------------------

PLUME = (0.90, 0.93, 0.97)
PLUME_BLUE = (0.50, 0.64, 0.80)
PLUME_DEEP = (0.24, 0.38, 0.56)


def plume(root, ang, L, W, col=PLUME, edge=PLUME_BLUE, bow=0.06, barb=3.0):
    return Feather(root, ang, L, W, "plume", col, bow=bow, edge=("plume", edge) if edge else None, barb=barb,
                   quill=("silver", 0.06))


def feather():
    """A loose feather, quill down: white vane edged silver-blue, a silver quill, bowed as the wind bends it."""
    f = plume((32.0, 124.0), 270.0, 118.0, 30.0, bow=0.07, barb=3.0)
    img = paint(64, 128, f.sample, 3)
    out = Image(64, 128)
    drop_shadow(out, img, (1.0, 1.4), 1.2, 0.45, onto=False)
    paste_over(out, img)
    return out.save("feather.png")


def caught():
    """Small silver feathers caught on the bands at odd angles, blowing downwind: caught_h (128 x 64, drawn 40 x 20)
    along the top band (pointing right, the wind's way), caught_v (64 x 128, drawn 20 x 40) up the inner band."""
    fs = [plume((10.0, 34.0), -14.0, 104.0, 20.0, bow=0.05, barb=2.4),
          plume((16.0, 40.0), 11.0, 72.0, 15.0, PLUME, PLUME_DEEP, bow=-0.04, barb=2.2)]

    def base(x, y):
        return first(fs, x, y)
    for name, fn, w, h in (("caught_h.png", base, 128, 64), ("caught_v.png", (lambda x, y: base(128.0 - y, x)), 64, 128)):
        img = paint(w, h, fn, 3)
        out = Image(w, h)
        drop_shadow(out, img, (1.2, 1.8), 1.4, 0.5, onto=False)
        paste_over(out, img)
        out.save(name)


# --- The windstone mount (mount.png, 128 x 64, drawn 64 x 16 over a band) -------------------------------------------------

def mount():
    """A pale-cyan windstone in a silver bezel on the band, a silver curl streaming from it downwind (to the right)."""
    cx, cy, gr = 46.0, 32.0, 12.0
    big = [(px, py, pr * 1.15) for px, py, pr in curl_chain(cx + 62.0, cy - 2.0, 12.0) if px > cx + 8]
    small = [p for p in curl_chain(cx + 52.0, cy + 13.0, 5.0) if p[0] > cx + 14]
    tail = Strokes([big, small, hos.smooth_chain([(cx - 12, cy + 7, 1.8), (cx - 24, cy + 12, 1.3),
                                                 (cx - 34, cy + 12, 0.6)], 6)])

    def sample(x, y):
        r = math.hypot(x - cx, y - cy)
        if r < gr:
            q = r / gr
            return r - gr, 1.5 + 5.0 * math.sqrt(max(0.0, 1 - q * q)), "windstone", 0.14 * (1 - q), 1.0
        if r < gr + 4.0:
            t = (r - gr) / 4.0
            return r - gr - 4.0, 1.0 + 2.4 * math.sin(math.pi * t), "silver", 0.04, 1.0
        d, across = tail.at(x, y)
        if d > 1.2:
            return None
        return d, 0.8 + 1.8 * math.sqrt(max(0.0, 1 - across * across)), "silver", 0.05, 1.0
    img = paint(128, 64, sample, 3)
    out = Image(128, 64)
    drop_shadow(out, img, (1.4, 2.0), 1.6, 0.55, onto=False)
    paste_over(out, img)
    glow_at(out, cx, cy, 6.0, 0.3, WINDSTONE, cut=11.0)
    return out.save("mount.png")


MOUNT_GEM = (46.0 / 128.0, 32.0 / 64.0)


# --- The body (body.png) -----------------------------------------------------------------------------------------------

def body():
    """Deep storm slate-blue, opaque, seamless: faint swirling wind currents (long curling strokes, asymmetric, a few
    brighter eddies curling in), a barely-there haze streaked by the wind; quiet behind items, never a grid."""
    haze, streak = Noise(5201, 4, 4), Noise(5202, 2, 8)
    rng = random.Random(5203)
    groups = [Lines(10.0), Lines(10.0), Lines(10.0)]
    for k in range(9):
        x0, y0 = rng.uniform(0, 256), rng.uniform(0, 256)
        ang = rng.uniform(-0.35, 0.25)
        L = rng.uniform(110, 230)
        amp, ph, f = rng.uniform(5, 14), rng.uniform(0, TAU), rng.uniform(1.0, 2.2)
        pts = []
        n = 40
        for i in range(n + 1):
            t = i / n
            s = t * L
            px = x0 + s * math.cos(ang) - amp * math.sin(f * TAU * t + ph) * math.sin(ang)
            py = y0 + s * math.sin(ang) + amp * math.sin(f * TAU * t + ph) * math.cos(ang)
            pts.append((px, py))
        eddy = k % 3 == 0
        if eddy:
            # the stroke curls in at its end, an eddy
            ex, ey = pts[-1]
            r0 = rng.uniform(9, 14)
            th0 = math.atan2(pts[-1][1] - pts[-2][1], pts[-1][0] - pts[-2][0]) - math.pi / 2
            cx, cy = ex - r0 * math.cos(th0), ey - r0 * math.sin(th0)
            for i in range(1, 30):
                s = i / 29
                th = th0 + 1.6 * TAU * s
                rr = r0 * (1 - 0.8 * s)
                pts.append((cx + rr * math.cos(th), cy + rr * math.sin(th)))
        groups[0 if eddy else (1 if k % 3 == 1 else 2)].add_tiled(pts, 256, 256)
    for g in groups:
        g.build(256, 256)
    strengths = (1.0, 0.6, 0.38)
    img = Image(256, 256)
    offs = [(i + 0.5) / 3 for i in range(3)]
    for y in range(256):
        for x in range(256):
            i = y * 256 + x
            a = 0.0
            for g, k in zip(groups, strengths):
                v = 0.0
                for oy in offs:
                    for ox in offs:
                        dd = g.dist(x + ox, y + oy)
                        v += cover(dd - 0.45, 0.8) + 0.35 * math.exp(-(dd / 3.2) ** 2)
                a = max(a, k * v / 9.0)
            hz = 0.5 + 0.5 * haze.fbm(x / 64.0, y / 64.0, 2)
            st = 0.5 + 0.5 * streak.fbm(x / 128.0, y / 32.0, 2)
            c = mix(STORM, (0.085, 0.125, 0.18), 0.5 * smoothstep(0.45, 1.0, hz) + 0.3 * smoothstep(0.5, 0.9, st))
            c = mix(c, (0.30, 0.50, 0.66), 0.065 * clamp(a))
            img.r[i], img.g[i], img.b[i], img.a[i] = c[0], c[1], c[2], 1.0
    n = 256 * 256
    for ch, want in ((img.r, STORM[0]), (img.g, STORM[1]), (img.b, STORM[2])):
        k = want / (sum(ch) / n)
        for i in range(n):
            ch[i] *= k
    return img.save("body.png")


# --- Clouds: a torn storm-cloud bank (cloud.png), a wisp (wisp.png), the feather's torn clouds (cloudstrip.png) --------

STORM_CLOUD = ((0.24, 0.28, 0.36), (0.55, 0.60, 0.69), (0.94, 0.96, 0.99))


def streak_blur(img, sigma):
    """Smeared along the wind (across only), premultiplied, so a cloud's billows stream out sideways."""
    w, h = img.w, img.h
    r = int(math.ceil(sigma * 3))
    k = [math.exp(-(i * i) / (2 * sigma * sigma)) for i in range(-r, r + 1)]
    ks = sum(k)
    k = [v / ks for v in k]
    pr = [img.r[i] * img.a[i] for i in range(w * h)]
    pg = [img.g[i] * img.a[i] for i in range(w * h)]
    pb = [img.b[i] * img.a[i] for i in range(w * h)]
    outs = []
    for ch in (pr, pg, pb, img.a):
        o = [0.0] * (w * h)
        for y in range(h):
            base = y * w
            for x in range(w):
                acc = 0.0
                for j in range(-r, r + 1):
                    xx = x + j
                    if 0 <= xx < w:
                        acc += ch[base + xx] * k[j + r]
                o[base + x] = acc
        outs.append(o)
    for i in range(w * h):
        a = outs[3][i]
        if a > 1e-4:
            img.r[i], img.g[i], img.b[i], img.a[i] = outs[0][i] / a, outs[1][i] / a, outs[2][i] / a, a
        else:
            img.a[i] = 0.0
    return img


def tear(img, seed, sx=56.0, sy=9.0, depth=0.55, fine=0.3):
    """Torn by the wind: long horizontal rents through the cloud (stretched noise), its edges ragged (finer noise)."""
    w, h = img.w, img.h
    nz = Noise(seed, 64, 64)
    nf = Noise(seed + 7, 64, 64)
    for y in range(h):
        for x in range(w):
            i = y * w + x
            a = img.a[i]
            if a <= 0:
                continue
            rent = nz.fbm(x / sx, y / sy, 3)
            rag = nf.fbm(x / 9.0, y / 6.0, 2)
            keep = smoothstep(-0.55, 0.05, rent + 0.6 * (a - 0.5)) * (1 - depth) + depth * smoothstep(-0.2, 0.3, rent)
            keep = max(keep, smoothstep(0.75, 0.95, a))
            a2 = a * keep * (1 - fine * smoothstep(0.0, 0.7, -rag) * (1 - smoothstep(0.6, 0.95, a)))
            img.a[i] = clamp(a2)
    return img


def cloud():
    """The torn storm-cloud bank (512 x 256): rows of dark billows streaming right, lit tops, torn through by the wind;
    lit from above, so it reads the same turned over; soft at every edge."""
    def puffs(rng):
        out = []
        rows = [(84.0, 16, 22.0), (110.0, 18, 28.0), (138.0, 18, 30.0), (166.0, 16, 28.0), (192.0, 12, 22.0)]
        for y0, n, r0 in rows:
            for k in range(n):
                x = 58 + (k + rng.uniform(-0.45, 0.45)) * (396.0 / (n - 1))
                out.append((x, y0 + rng.uniform(-10, 10) - 0.04 * x, r0 * rng.uniform(0.6, 1.3)))
        for k in range(12):
            out.append((70 + k * 34 + rng.uniform(-14, 14), 62 + rng.uniform(-10, 10), rng.uniform(12, 24)))
        return out
    img = cloud_bank(512, 256, 5301, puffs, 34.0, colors=STORM_CLOUD, rough=0.3, squash=0.6, soft=1.2)
    streak_blur(img, 6.0)
    return tear(img, 5310, sx=70.0, sy=7.0, depth=0.65, fine=0.45).save("cloud.png")


def wisp():
    """A small torn wisp (128 x 64): a few billows trailing to the right, thin and soft."""
    def puffs(rng):
        out = []
        for k in range(7):
            t = k / 6.0
            out.append((30 + 66 * t + rng.uniform(-4, 4), 33 - 4 * t + rng.uniform(-3, 3), 16 * (1 - 0.4 * t)
                        * rng.uniform(0.85, 1.15)))
        return out
    img = cloud_bank(128, 64, 5401, puffs, 10.0, colors=STORM_CLOUD, rough=0.3, squash=0.6, soft=1.4)
    streak_blur(img, 3.5)
    tear(img, 5410, sx=24.0, sy=5.0, depth=0.45)
    for i in range(128 * 64):
        img.a[i] *= 0.92
    return img.save("wisp.png")


def cloudstrip():
    """Torn clouds rising past the standing stone (128 x 512), repeating down, soft at both sides, slate to white."""
    nz = Noise(5501, 8, 16)
    nz2 = Noise(5502, 16, 32)
    img = Image(128, 512)
    for y in range(512):
        for x in range(128):
            # slanted by the wind: over the tile's 512 rows the slant moves 0.40625 * 512 / 26 = 8 noise cells, its period
            v = 0.5 + 0.5 * nz.fbm((x + 0.40625 * y) / 26.0, y / 32.0, 3)
            v2 = 0.5 + 0.5 * nz2.fbm(x / 10.0, y / 16.0, 2)
            dens = smoothstep(0.46, 0.78, v * 0.85 + v2 * 0.15)
            side = smoothstep(0.0, 30.0, x) * (1 - smoothstep(92.0, 127.0, x))
            a = dens * side
            gy = (0.5 + 0.5 * nz.fbm((x + 0.40625 * (y - 3)) / 26.0, (y - 3) / 32.0, 3)) - v
            lit = clamp(0.5 + gy * 12.0)
            col = mix(CLOUD_DARK, CLOUD, 0.25 + 0.75 * lit)
            i = y * 128 + x
            img.r[i], img.g[i], img.b[i], img.a[i] = col[0], col[1], col[2], clamp(a * 0.85)
    return img.save("cloudstrip.png")


# --- Light (white; the engine and the theme tint them) ------------------------------------------------------------------

def gust():
    """A curling wind ribbon travelling right (256 x 64): a bright swept stroke tapered at both ends, hooking up into a
    curl at its head, thin filaments trailing behind it."""
    main = []
    for k in range(0, 41):
        t = k / 40.0
        x = 16 + 196 * t
        y = 36 + 7 * math.sin(math.pi * 1.4 * t + 0.4) - 6 * t
        w = 0.5 + 2.6 * math.sin(math.pi * min(1.0, t * 1.05)) ** 0.8
        main.append((x, y, w))
    hx, hy = main[-1][0], main[-1][1]
    # the head curls up and back over itself
    for k in range(1, 25):
        s = k / 24.0
        th = 0.5 * math.pi - 1.5 * math.pi * s
        rr = 13 * (1 - 0.55 * s)
        main.append((hx + rr * math.cos(th) - 0.0, hy - 13 + rr * math.sin(th) + 0.0, 1.1 * (1 - s) + 0.35))
    fil = []
    for off, x0, x1, ph in ((7.0, 22, 170, 0.0), (-6.0, 40, 186, 1.3), (11.5, 60, 140, 2.2)):
        f = []
        for k in range(0, 31):
            t = k / 30.0
            x = x0 + (x1 - x0) * t
            u = (x - 16) / 196.0
            y = 36 + 7 * math.sin(math.pi * 1.4 * u + 0.4) - 6 * u + off * (1 - 0.3 * t) + 1.5 * math.sin(6 * t + ph)
            f.append((x, y, 0.35 + 0.35 * math.sin(math.pi * t)))
        fil.append(f)

    def fn(x, y):
        d, t = sd_chain(x, y, main)
        along = 0.15 + 0.85 * smoothstep(0.05, 0.75, t)
        a = (cover(d, 0.9) + 0.45 * math.exp(-(max(d, 0.0) / 3.6) ** 2)) * along
        for f in fil:
            dd, tt = sd_chain(x, y, f)
            if dd < 6:
                a += (0.4 * cover(dd, 0.8) + 0.1 * math.exp(-(max(dd, 0.0) / 2.5) ** 2)) * math.sin(math.pi * tt)
        return clamp(a) * smoothstep(0.0, 6.0, x) * (1 - smoothstep(250.0, 255.5, x)) \
            * smoothstep(0.0, 5.0, y) * (1 - smoothstep(58.0, 63.5, y))
    return light_field(256, 64, fn, 2).save("gust.png")


def swirl():
    """A band of rushing wind (256 x 64), seamless left to right: streaks along it at different heights and strengths,
    each waving gently and brightening and thinning on its own period (whole periods across, so it tiles), soft at its
    top and bottom."""
    rng = random.Random(5601)
    nz = Noise(5602, 8, 4)
    lanes = []
    for k in range(13):
        y0 = rng.uniform(14, 50)
        lanes.append((y0, rng.uniform(1.0, 4.0), rng.choice((1, 2, 3)), rng.uniform(0, TAU), rng.choice((1, 2, 3, 4)),
                      rng.uniform(0, TAU), rng.uniform(0.35, 1.0), rng.uniform(0.6, 1.6)))

    def fn(x, y):
        a = 0.0
        for y0, amp, m, ph, m2, ph2, k, w in lanes:
            yy = y0 + amp * math.sin(TAU * m * x / 256.0 + ph)
            g = 0.5 + 0.5 * math.sin(TAU * m2 * x / 256.0 + ph2)
            g = g ** 2.2 * (0.6 + 0.4 * (0.5 + 0.5 * nz.fbm(x / 32.0, y0 / 16.0, 2)))
            a += k * g * (math.exp(-((y - yy) / w) ** 2) + 0.25 * math.exp(-((y - yy) / (w * 4)) ** 2))
        env = smoothstep(2.0, 18.0, y) * (1 - smoothstep(46.0, 62.0, y))
        return clamp(a * 0.75) * env
    return light_field(256, 64, fn, 2).save("swirl.png")


def bolt():
    """A forked lightning bolt (64 x 256), top to bottom: a white core in a soft glow, two forks, soft at both ends."""
    rng = random.Random(5701)

    def jag(a, b, depth, rough):
        if depth == 0:
            return [a, b]
        mx, my = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2
        L = math.hypot(b[0] - a[0], b[1] - a[1])
        nx, ny = -(b[1] - a[1]) / L, (b[0] - a[0]) / L
        o = rng.uniform(-rough, rough) * L
        m = (mx + nx * o, my + ny * o)
        return jag(a, m, depth - 1, rough)[:-1] + jag(m, b, depth - 1, rough)
    main = jag((31.0, 4.0), (33.0, 252.0), 6, 0.13)
    main = [(max(14.0, min(50.0, x)), y) for x, y in main]
    i1 = len(main) * 2 // 5
    fork1 = jag(main[i1], (52.0, 186.0), 4, 0.24)
    i2 = len(main) * 3 // 5
    fork2 = jag(main[i2], (13.0, 214.0), 4, 0.26)
    chains = [[(x, y, 1.25 - 0.4 * k / len(main)) for k, (x, y) in enumerate(main)],
              [(x, y, 0.85 * (1 - 0.7 * k / len(fork1))) for k, (x, y) in enumerate(fork1)],
              [(x, y, 0.7 * (1 - 0.7 * k / len(fork2))) for k, (x, y) in enumerate(fork2)]]
    st = Strokes(chains, margin=16.0)

    def fn(x, y):
        d, across = st.at(x, y)
        dd = max(d, 0.0)
        a = cover(d, 0.7) + 0.5 * math.exp(-(dd / 2.2) ** 2) + 0.28 * math.exp(-(dd / 7.0) ** 2)
        return clamp(a) * smoothstep(0.0, 12.0, y) * (1 - smoothstep(242.0, 255.5, y)) \
            * smoothstep(0.0, 4.0, x) * (1 - smoothstep(60.0, 63.5, x))
    return light_field(64, 256, fn, 3).save("bolt.png")


def irregular_glow(name, seed, lobes, r0, wob):
    nz = Noise(seed, lobes, 1)

    def fn(x, y):
        dx, dy = x - 64, y - 64
        d = math.hypot(dx, dy)
        ang = math.atan2(dy, dx)
        rr = r0 * (1 + wob * nz.fbm(ang / TAU * lobes, 0.5, 2))
        a = 0.8 * math.exp(-(d / rr) ** 2) + 0.28 * math.exp(-(d / (rr * 1.9)) ** 2)
        return a * (1 - smoothstep(50.0, 62.0, d))
    return light_field(128, 128, fn).save(name)


def flash():
    return irregular_glow("flash.png", 5801, 7, 22.0, 0.28)


def glow():
    return irregular_glow("glow.png", 5802, 6, 24.0, 0.18)


def rain():
    def fn(x, y):
        dx = abs(x - 16.0)
        t = y / 128.0
        along = math.sin(math.pi * clamp(t)) ** 1.4
        w = 0.7 + 0.5 * math.sin(math.pi * clamp(t))
        return clamp((0.95 * math.exp(-(dx / w) ** 2) + 0.18 * math.exp(-(dx / (w * 3.5)) ** 2)) * along) \
            * (1 - smoothstep(12.0, 15.5, dx))
    return light_field(32, 128, fn, 3).save("rain.png")


def ring():
    """A thin bright wind ring, swept: its radius wavers, it brightens toward two heads and breaks just past each."""
    def fn(x, y):
        dx, dy = x - 64.0, y - 64.0
        th = math.atan2(dy, dx)
        R = 49.0 + 2.2 * math.sin(2 * th + 0.7) + 1.2 * math.sin(3 * th + 2.0)
        d = math.hypot(dx, dy)
        u = ((th + math.pi) / math.pi) % 1.0                 # two sweeps round, each 0..1 toward its head
        sweep = (0.2 + 0.8 * u ** 1.6) * (1 - smoothstep(0.86, 0.97, u))
        gap = smoothstep(0.0, 0.1, u)                        # broken just past each head
        w = 1.2 + 0.9 * u
        a = (0.95 * math.exp(-((d - R) / w) ** 2) + 0.28 * math.exp(-((d - R) / (w * 3.5)) ** 2)) * sweep * gap
        return clamp(a) * (1 - smoothstep(58.0, 63.0, d))
    return light_field(128, 128, fn, 3).save("ring.png")


def windstone():
    """The windstone's glint (64): a four-pointed star, its cross a little tilted with the wind, a soft core."""
    c, s = math.cos(math.radians(12)), math.sin(math.radians(12))

    def fn(x, y):
        X0, Y0 = x - 32.0, y - 32.0
        X, Y = X0 * c + Y0 * s, -X0 * s + Y0 * c
        d = math.hypot(X, Y)
        v = math.exp(-abs(X) / 0.9) * math.exp(-(abs(Y) / 22.0) ** 1.4) + \
            0.9 * math.exp(-abs(Y) / 0.9) * math.exp(-(abs(X) / 20.0) ** 1.4)
        dg = 0.22 * math.exp(-(abs(X + Y) * abs(X - Y)) / 6.0) * math.exp(-(d / 7.0) ** 2)
        core = math.exp(-(d / 2.8) ** 2) + 0.35 * math.exp(-(d / 7.5) ** 2)
        return clamp(v + dg + core) * (1 - smoothstep(27.0, 31.5, d))
    return light_field(64, 64, fn, 3).save("windstone.png")


def mote():
    return light_field(32, 32, lambda x, y: (0.8 * math.exp(-(math.hypot(x - 16, y - 16) / 3.6) ** 2)
                                             + 0.3 * math.exp(-(math.hypot(x - 16, y - 16) / 8.0) ** 2))
                       * (1 - smoothstep(12.5, 15.5, math.hypot(x - 16, y - 16)))).save("mote.png")


def stonewind():
    """Wind wisps spiralling up round the standing stone (128 x 256, drawn 96 x 192 at the feather's foot; the stone's
    axis at x 64): two helices of thin light, brighter where they pass in front, tapering at both ends."""
    chains = []
    for ph, y0, y1, turns, rx in ((0.0, 226.0, 40.0, 2.3, 44.0), (2.6, 214.0, 70.0, 1.7, 36.0)):
        pts = []
        n = 140
        for k in range(n + 1):
            t = k / n
            a = ph + turns * TAU * t
            y = y0 + (y1 - y0) * t
            r = rx * (1 - 0.35 * t)
            front = 0.5 + 0.5 * math.sin(a)
            w = (0.25 + 0.75 * front) * math.sin(math.pi * t) ** 0.7 * 1.1
            pts.append((64 + r * math.cos(a) + 4 * t, y + 7 * math.sin(a) * (1 - 0.3 * t), w))
        chains.append(pts)
    st = Strokes(chains, margin=10.0)

    def fn(x, y):
        d, across = st.at(x, y)
        dd = max(d, 0.0)
        a = 0.85 * cover(d, 0.8) + 0.35 * math.exp(-(dd / 2.6) ** 2)
        return clamp(a) * smoothstep(0.0, 10.0, x) * (1 - smoothstep(118.0, 127.5, x)) * smoothstep(0.0, 10.0, y) \
            * (1 - smoothstep(246.0, 255.5, y))
    return light_field(128, 256, fn, 2).save("stonewind.png")


# --- The crest (crest.png) -----------------------------------------------------------------------------------------------

C_MID = 128.0
SH_TOP, SH_ARCH, SH_HW, SH_STRAIGHT, SH_TIP = 86.0, 11.0, 47.0, 150.0, 259.0
SH_SIG_C, SH_SIG_H, SH_SIG_SX = 170.0, 118.0, 1.12
SHIELD_SIGIL = sigil_strokes(C_MID - 1.0, SH_SIG_C, SH_SIG_H, SH_SIG_SX)
# the sigil's curl's eye (the trace's loop, centred about (323.8, 297) in the classic trace's pixels)
CREST_GEM = (C_MID - 1.0 + (323.8 - 343.5) / 357.0 * SH_SIG_H * SH_SIG_SX, SH_SIG_C + (297.0 - 421.5) / 357.0 * SH_SIG_H)
GEM_R = 9.5


def shield_d(x, y):
    """The shield: an arched top, straight sides, curving to a point on the bottom row."""
    ax = abs(x - C_MID)
    if y <= SH_STRAIGHT:
        side = ax - SH_HW
    else:
        s = (SH_TIP - y) / (SH_TIP - SH_STRAIGHT)
        if s <= 0:
            side = ax + (y - SH_TIP)
        else:
            k = 0.6
            hw = SH_HW * s ** k
            slope = SH_HW * k * s ** (k - 1) / (SH_TIP - SH_STRAIGHT)
            side = (ax - hw) / math.sqrt(1 + slope * slope)
    top = SH_TOP - SH_ARCH * (1 - min(1.0, ax / SH_HW) ** 2)
    return max(side, (top - y) * 0.95)


CN = Noise(5901, 64, 64)


def shield_sample(x, y):
    d = shield_d(x, y)
    if d > 1.2:
        return None
    t = -d
    if t < 4.4:
        return d, dome(t, 4.4, 1.7) + 1.0, "silver", 0.03, 1.0
    if t < 5.1:
        return d, 0.4, "flat", (0.02, 0.03, 0.05), 1.0
    if 7.4 < t < 8.8:
        return d, 0.9 + dome(t - 7.4, 1.4, 0.5), "silver", -0.02, 1.0
    gd = math.hypot(x - CREST_GEM[0], y - CREST_GEM[1])
    if gd < GEM_R:
        q = gd / GEM_R
        return d, 2.0 + 4.2 * math.sqrt(max(0.0, 1 - q * q)), "windstone", 0.15 * (1 - q), 1.0
    if gd < GEM_R + 2.2:
        return d, 2.0 + 1.6 * math.sin(math.pi * (gd - GEM_R) / 2.2), "silver", 0.04, 1.0
    sd, across = SHIELD_SIGIL.at(x, y)
    if sd < 0:
        return d, 1.4 + 1.7 * math.sqrt(max(0.0, 1 - across * across)), "silver", 0.05, 1.0
    # the field: cerulean enamel clouded like a storm sky, darker toward the rim and round the raised silver
    n = CN.fbm(x / 22.0 + 0.4 * y / 22.0, y / 30.0, 3)
    halo = -0.15 * math.exp(-max(sd, 0.0) / 2.6) - 0.12 * math.exp(-max(gd - GEM_R - 2.2, 0.0) / 3.0)
    rim = -0.08 * math.exp(-(t - 8.8) / 6.0)
    deep = -0.07 * smoothstep(120.0, 250.0, y)
    return d, 0.3, "enamel", 0.12 * n + halo + rim + deep - 0.02, 1.0


def crest_spurs():
    """The silver finial: a slender spike from the shield's top, a scroll curling either side of it (the downwind one
    larger and more open), and two scrolls flanking the shield's foot."""
    spike = [(C_MID, SH_TOP - SH_ARCH + 4.0, 5.6), (C_MID, 52.0, 4.2), (C_MID + 0.5, 26.0, 2.4), (C_MID + 1.0, 8.0, 0.4)]
    chains = [hos.smooth_chain(spike, 6)]

    def scroll(cx, cy, R, start, turns, sgn, w):
        pts = []
        for k in range(0, 41):
            s = k / 40.0
            th = start + sgn * turns * TAU * s
            rr = R * (1 - 0.7 * s)
            pts.append((cx + rr * math.cos(th), cy + rr * math.sin(th), w * (1 - 0.55 * s) + 0.6))
        return pts
    # top: from the spike's foot out and up, curling down inward
    left = [(C_MID - 4.0, 72.0, 3.4), (C_MID - 14.0, 60.0, 4.0), (C_MID - 24.0, 44.0, 4.0)]
    chains.append(hos.smooth_chain(left, 6) + scroll(C_MID - 35.0, 42.0, 11.0, 0.0, 0.95, -1, 3.8))
    right = [(C_MID + 4.0, 72.0, 3.4), (C_MID + 16.0, 58.0, 4.2), (C_MID + 28.0, 40.0, 4.2)]
    chains.append(hos.smooth_chain(right, 6) + scroll(C_MID + 41.0, 35.0, 13.5, math.pi, 0.9, 1, 4.2))
    # foot: from the shield's lower sides, curling outward and up
    chains.append(hos.smooth_chain([(C_MID - 30.0, 214.0, 3.2), (C_MID - 44.0, 228.0, 3.0)], 6)
                  + scroll(C_MID - 52.0, 222.0, 8.5, 0.5 * math.pi, 0.85, 1, 3.0))
    chains.append(hos.smooth_chain([(C_MID + 30.0, 212.0, 3.4), (C_MID + 46.0, 226.0, 3.2)], 6)
                  + scroll(C_MID + 56.0, 218.0, 10.0, 0.5 * math.pi, 0.9, -1, 3.2))
    st = Strokes(chains, margin=4.0)

    def sample(x, y):
        d, across = st.at(x, y)
        if d > 1.2:
            return None
        return d, 1.2 + 2.0 * math.sqrt(max(0.0, 1 - across * across)), "silver", 0.04, 1.0
    return sample


def crest_wings():
    """Plumes behind the shield, blown downwind: the left (upwind) wing short and pressed back, the right streaming out
    long, a deep cerulean rank behind a silver-white one."""
    back = [((98, 104), 214, 54), ((96, 124), 202, 56), ((95, 144), 190, 50), ((95, 164), 178, 42),
            ((158, 100), -30, 88), ((160, 118), -16, 92), ((161, 138), -3, 88), ((161, 158), 10, 78),
            ((160, 176), 22, 62)]
    front = [((100, 112), 208, 42), ((98, 132), 195, 42), ((98, 152), 183, 36),
             ((156, 108), -24, 70), ((158, 128), -10, 74), ((159, 148), 3, 68), ((158, 166), 16, 56)]
    ranks = []
    for spec, W, col, edge in ((back, 16.0, PLUME_DEEP, (0.14, 0.24, 0.38)), (front, 13.5, PLUME, PLUME_BLUE)):
        fs = []
        for (r, a, L) in spec:
            bow = 0.08 if a > 90 else -0.07
            fs.append(Feather(r, a, L, W, "plume", col, bow=bow, edge=("plume", edge), barb=2.6,
                              quill=("silver", 0.06)))
        ranks.append(fs)
    return ranks


def crest():
    back, front = crest_wings()
    img = Image(256, 256)
    for rank in (back, front):
        lay = paint(256, 256, lambda x, y, rk=rank: first(rk, x, y), 3)
        drop_shadow(img, lay, (1.2, 1.8), 1.4, 0.5)
        paste_over(img, lay)
    # two loose feathers tearing away downwind
    loose = [plume((214.0, 66.0), -38.0, 30.0, 9.0, bow=0.1, barb=2.0),
             plume((222.0, 196.0), 28.0, 24.0, 8.0, PLUME, PLUME_DEEP, bow=-0.1, barb=2.0)]
    lf = paint(256, 256, lambda x, y: first(loose, x, y), 3)
    drop_shadow(img, lf, (1.2, 1.8), 1.2, 0.5, onto=False)
    paste_over(img, lf)
    sp = paint(256, 256, crest_spurs(), 3)
    drop_shadow(img, sp, (1.4, 2.0), 1.4, 0.55, onto=False)
    paste_over(img, sp)
    sh = paint(256, 256, shield_sample, 3)
    drop_shadow(img, sh, (1.6, 2.4), 2.0, 0.6, onto=False)
    paste_over(img, sh)
    # the windstone's own light and a crisp glint on its upper left
    glow_at(img, CREST_GEM[0], CREST_GEM[1], 9.0, 0.28, WINDSTONE, cut=17.0)
    gx, gy = CREST_GEM[0] - 3.2, CREST_GEM[1] - 3.6
    for yy in range(int(gy - 7), int(gy + 8)):
        for xx in range(int(gx - 7), int(gx + 8)):
            i = yy * 256 + xx
            if img.a[i] <= 0:
                continue
            X, Y = xx + 0.5 - gx, yy + 0.5 - gy
            v = 0.6 * math.exp(-(abs(X) * abs(Y)) / 0.5) * math.exp(-(math.hypot(X, Y) / 5.0) ** 2) \
                + math.exp(-(math.hypot(X, Y) / 1.8) ** 2)
            img.lighten(i, (1.0, 1.0, 1.0), clamp(v * 0.85))
    return img.save("crest.png")


# --- The standing stone (stone.png, 64 x 256, drawn 40 x 160 at the feather's foot) -------------------------------------

STONE_GEM = (37.0, 64.0)


def stone():
    """A sacred standing stone: rough, weathered, leaning a little downwind, carved with the wind spiral, a windstone set
    in it glowing; a few stones at its foot."""
    nz = Noise(6001, 64, 64)
    nb = Noise(6002, 64, 64)

    def axis(y):
        return 26.0 + 10.0 * (250.0 - y) / 236.0

    def half(y):
        return 18.5 - 5.0 * (250.0 - y) / 236.0

    spiral = whirl(axis(124.0) - 1.0, 124.0, 22.0)
    runes = Strokes([hos.smooth_chain([(axis(170.0) - 8, 172.0, 0.9), (axis(176.0) - 1, 168.0, 1.1),
                                       (axis(180.0) + 6, 178.0, 0.9), (axis(186.0) + 9, 190.0, 0.6)], 6),
                     hos.smooth_chain([(axis(196.0) - 9, 202.0, 0.8), (axis(198.0) - 2, 196.0, 1.0),
                                       (axis(204.0) + 5, 204.0, 0.8), (axis(210.0) + 8, 214.0, 0.5)], 6),
                     hos.smooth_chain([(axis(92.0) - 7, 98.0, 0.7), (axis(92.0) + 1, 92.0, 0.9),
                                       (axis(96.0) + 7, 94.0, 0.6)], 6)])
    rocks = [(10.0, 247.0, 7.0, 5.0), (45.0, 249.0, 6.0, 4.0), (52.0, 244.0, 3.5, 3.0)]

    def sample(x, y):
        for (rx, ry, ax_, ay) in rocks:
            q = math.hypot((x - rx) / ax_, (y - ry) / ay)
            if q < 1.15 and y < 254:
                col = mix((0.30, 0.33, 0.39), (0.44, 0.48, 0.54), 0.5 + 0.5 * nb.fbm(x / 4, y / 4, 2))
                return (q - 1) * min(ax_, ay), 2.4 * math.sqrt(max(0.0, 1 - q * q)) + 0.4 * nz.fbm(x / 3, y / 3, 2), \
                    "rock", col, 1.0
        cx, hw = axis(y), half(y)
        e = 2.6 * nz.fbm(x / 7.0, y / 9.0, 3) + 1.5 * math.sin(y / 23.0 + 1.0)
        top = 16.0 + 7.0 * (x - cx) / hw + 2.0 * nz.fbm(x / 5.0, 3.0, 2)      # a broken slanted top, higher upwind
        d = max(abs(x - cx) - hw - e, top - y, y - 251.0)
        if d > 1.2:
            return None
        u = clamp((x - cx) / hw, -1.0, 1.0)
        z = 5.0 * math.sqrt(max(0.0, 1 - u * u)) ** 0.7 + 1.1 * nz.fbm(x / 6.0, y / 6.0, 3) \
            + 0.5 * nb.fbm(x / 2.5, y / 2.5, 2)
        n = 0.5 + 0.5 * nb.fbm(x / 11.0, y / 13.0, 3)
        col = mix((0.29, 0.33, 0.40), (0.47, 0.51, 0.58), n)
        col = mix(col, (0.58, 0.64, 0.66), 0.35 * smoothstep(0.72, 0.9, 0.5 + 0.5 * nz.fbm(x / 4.0, y / 4.0, 2)))
        col = mix(col, (0.20, 0.23, 0.29), 0.35 * smoothstep(200.0, 250.0, y))
        # cracks: thin dark seams
        crack = abs(nz.fbm(x / 14.0 + 3.0, y / 20.0, 2))
        z -= 0.9 * math.exp(-(crack / 0.025) ** 2)
        # the carved spiral, its groove catching the windstone's light
        sd, across = spiral.at(x, y)
        rd, racross = runes.at(x, y)
        if rd < sd:
            sd, across = rd, racross
        if sd < 0.6:
            z -= 1.8 * math.sqrt(max(0.0, 1 - min(1.0, across) ** 2)) + 0.3
            col = mix(col, (0.32, 0.70, 0.80), 0.6)
        # the windstone, set in a socket
        gd = math.hypot(x - STONE_GEM[0], y - STONE_GEM[1])
        if gd < 6.5:
            q = gd / 6.5
            return d, 4.0 + 3.0 * math.sqrt(max(0.0, 1 - q * q)), "windstone", 0.16 * (1 - q), 1.0
        if gd < 8.5:
            z -= 1.4 * math.sin(math.pi * (gd - 6.5) / 2.0)
            col = scale3(col, 0.7)
        return d, z, "rock", col, 1.0
    img = paint(64, 256, sample, 3)
    out = Image(64, 256)
    drop_shadow(out, img, (1.6, 1.8), 1.8, 0.5, onto=False)
    paste_over(out, img)
    glow_at(out, STONE_GEM[0], STONE_GEM[1], 6.0, 0.3, WINDSTONE, cut=11.0)
    return out.save("stone.png")


# --- Tabs, buttons, the header highlight ---------------------------------------------------------------------------------

def tabs():
    def plain(x, y):
        d = hos.tab_d(x, y)
        if d > 1.0:
            return None
        t = -d
        if t < 2.4:
            return d, dome(t, 2.4, 1.1) + 0.8, "silver", -0.02, 0.98
        if t < 3.0:
            return d, 0.4, "flat", (0.02, 0.03, 0.05), 0.98
        n = CN.fbm(x / 18.0 + 0.4 * y / 18.0, y / 14.0, 2)
        return d, 0.6 + 0.4 * (1 - y / 32.0), "enamel", -0.13 + 0.04 * n - 0.06 * smoothstep(8.0, 30.0, y), 0.98
    paint(128, 32, plain, 4).save("tab.png")

    def sel(x, y):
        d = hos.tab_d(x, y)
        if d > 1.0:
            return None
        t = -d
        if t < 2.4:
            return d, dome(t, 2.4, 1.1) + 1.2, "silver", -0.06, 1.0
        if 3.6 < t < 4.3:
            return d, 0.5, "silver", -0.3, 1.0
        z = 1.0 + 0.8 * (1 - (y - 1) / 30.0)
        return d, z, "silver", 0.12 - 0.1 * smoothstep(4.0, 30.0, y), 1.0
    paint(128, 32, sel, 4).save("tab_selected.png")


def button_art(kind):
    def fn(x, y):
        d = hos.button_d(x, y)
        if d > 1.0:
            return None
        t = -d
        if kind != "silver" and t < 2.4:
            return d, dome(t, 2.4, 1.1) + 1.0, "silver", 0.0, 1.0
        if kind != "silver" and t < 3.0:
            return d, 0.5, "flat", (0.02, 0.03, 0.05), 1.0
        if kind == "silver":
            if t < 1.0:
                return d, 0.2, "silver", -0.3, 1.0
            z = bevel(t - 1.0, 40.0, 1.6) + 0.8 * (1 - (y - 1) / 30.0)
            if 3.4 < t < 4.0:
                z -= 0.4
            return d, z, "silver", 0.1 - 0.1 * smoothstep(6.0, 30.0, y), 1.0
        z = 0.9 + 0.7 * (1 - (y - 1) / 30.0)
        if kind == "enamel":
            return d, z, "enamel", -0.1 - 0.08 * smoothstep(6.0, 30.0, y), 1.0
        return d, z, "crimson", -0.04 - 0.08 * smoothstep(6.0, 30.0, y), 1.0
    return paint(128, 32, fn, 4)


def buttons():
    button_art("silver").save("button.png")
    button_art("enamel").save("button_plain.png")
    button_art("crimson").save("button_danger.png")


def hot():
    """The header buttons' highlight under the pointer: a faint cerulean plate, rounded, a silver rim."""
    def fn(x, y):
        X, Y = abs(x - 32.0), abs(y - 32.0)
        d = math.hypot(max(X - 20.0, 0), max(Y - 20.0, 0)) + min(max(X - 20.0, Y - 20.0), 0) - 8.0
        if d > 0.5:
            return None
        if d > -1.3:
            return SILVER_PALE, 0.55 * cover(d, 0.7)
        return mix(CERULEAN, WINDSTONE, 0.3 * (1 - y / 64.0)), 0.22
    return render(64, 64, fn, 4).save("hot.png")


# --- Checks --------------------------------------------------------------------------------------------------------------

FILES = {"window.png": (256, 256), "body.png": (256, 256), "sigil.png": (128, 128), "cloud.png": (512, 256),
         "wisp.png": (128, 64), "gust.png": (256, 64), "swirl.png": (256, 64), "feather.png": (64, 128),
         "bolt.png": (64, 256), "flash.png": (128, 128), "rain.png": (32, 128), "ring.png": (128, 128),
         "crest.png": (256, 256), "windstone.png": (64, 64), "glow.png": (128, 128), "mote.png": (32, 32),
         "current_r.png": (512, 64), "current_l.png": (512, 64), "current_u.png": (64, 512),
         "current_d.png": (64, 512), "caught_h.png": (128, 64), "caught_v.png": (64, 128), "mount.png": (128, 64),
         "stone.png": (64, 256), "stonewind.png": (128, 256), "cloudstrip.png": (128, 512), "tab.png": (128, 32),
         "tab_selected.png": (128, 32), "button.png": (128, 32), "button_plain.png": (128, 32),
         "button_danger.png": (128, 32), "hot.png": (64, 64)}
hos.FILES = FILES

WHITE = ["gust.png", "swirl.png", "bolt.png", "flash.png", "rain.png", "ring.png", "windstone.png", "glow.png",
         "mote.png", "stonewind.png"]


def check_window():
    """The 9-slice source: its centre clear; each edge slice the same along its length; the corners rounded; the bands
    opaque from 3 to 15 in; clear past the hairline; cerulean enamel between silver rails, lit from the top left; each
    medallion opaque within its disc, its windstone pale cyan at its middle."""
    w, h, px = read_rgba("window.png")
    at = lambda x, y: px[y * w + x]
    ok = True
    centre = max(at(x, y)[3] for x in range(24, 232) for y in range(24, 232))
    ok &= report("window.png centre 24..231 clear (most alpha %d)" % centre, centre == 0)
    worst = 0
    for k in range(24):
        for line in ([at(k, y) for y in range(24, 232)], [at(255 - k, y) for y in range(24, 232)],
                     [at(x, k) for x in range(24, 232)], [at(x, 255 - k) for x in range(24, 232)]):
            worst = max(worst, max(max(abs(p[c] - line[0][c]) for c in range(4)) for p in line))
    ok &= report("window.png edge slices the same along their length (worst %d)" % worst, worst <= 1)
    corner = max(at(x, y)[3] for x, y in ((0, 0), (255, 0), (0, 255), (255, 255)))
    ok &= report("window.png rounded corners: the corner itself clear (most alpha %d)" % corner, corner <= 12)
    least = min(min(at(k, 128)[3], at(255 - k, 128)[3], at(128, k)[3], at(128, 255 - k)[3]) for k in range(3, 16))
    ok &= report("window.png bands opaque 3..15 in (least alpha %d)" % least, least == 255)
    past = max(max(at(k, 128)[3], at(128, k)[3]) for k in (21, 22, 23))
    ok &= report("window.png clear past the hairline, 21..23 in (most alpha %d)" % past, past == 0)
    en = at(128, 8)
    ok &= report("window.png cerulean enamel at 8 in (%d, %d, %d)" % en[:3], en[2] > en[0] + 40)
    rail = max(lum_(at(128, k)) for k in (2, 3))
    ok &= report("window.png silver rail lit (%.0f), cool (b >= r)" % rail, rail > 120 and at(128, 2)[2] >= at(128, 2)[0])
    ok &= report("window.png lit from the top left: top rail %d, bottom rail %d" % (
        lum_(at(128, 2)), lum_(at(128, 253))), lum_(at(128, 2)) > lum_(at(128, 253)) + 15)
    for (cx, cy) in ((12, 12), (244, 12), (12, 244), (244, 244)):
        inside = min(at(cx + dx, cy + dy)[3] for dx in range(-9, 10) for dy in range(-9, 10) if dx * dx + dy * dy < 81)
        g = at(cx, cy)
        ok &= report("window.png medallion at (%d, %d): opaque inside radius 9 (least %d), windstone (%d, %d, %d)" % (
            (cx, cy, inside) + g[:3]), inside == 255 and g[2] > 200 and g[1] > 170 and g[0] < g[2] - 30)
    return ok


def check_sigil():
    """sigil.png's disc: 96 across, centred; at 28 it matches window.png's corner medallion."""
    w, h, px = read_rgba("sigil.png")
    row = [px[64 * w + x][3] for x in range(w)]
    col = [px[y * w + 64][3] for y in range(h)]
    xs = [x for x in range(w) if row[x] > 127]
    ys = [y for y in range(h) if col[y] > 127]
    across = (xs[-1] - xs[0] + 1, ys[-1] - ys[0] + 1)
    mid = ((xs[0] + xs[-1] + 1) / 2.0, (ys[0] + ys[-1] + 1) / 2.0)
    ok = report("sigil.png disc %d x %d across (96 wanted), middle (%.1f, %.1f)" % (across + mid),
                abs(across[0] - 96) <= 2 and abs(across[1] - 96) <= 3 and abs(mid[0] - 64) <= 1 and abs(mid[1] - 64) <= 1.5)
    w2, h2, px2 = read_rgba("window.png")
    diff, n = 0.0, 0
    for y in range(4, 21):
        for x in range(4, 21):
            if (x + 0.5 - 12) ** 2 + (y + 0.5 - 12) ** 2 > 7.5 ** 2:
                continue
            sx0, sx1 = (x + 2) * 128 / 28.0, (x + 3) * 128 / 28.0
            sy0, sy1 = (y + 2) * 128 / 28.0, (y + 3) * 128 / 28.0
            acc = [0.0] * 3
            m = 0
            for sy in range(int(sy0), int(math.ceil(sy1))):
                for sx in range(int(sx0), int(math.ceil(sx1))):
                    p = px[sy * w + sx]
                    for c in range(3):
                        acc[c] += p[c]
                    m += 1
            q = px2[y * w2 + x]
            diff += sum(abs(acc[c] / m - q[c]) for c in range(3)) / 3
            n += 1
    ok &= report("sigil.png at 28 matches window.png's corner medallion (mean difference %.1f of 255)" % (diff / n),
                 diff / n < 22)
    return ok


def check_crest():
    """The shield's middle on the canvas's middle, its point on the bottom row; the windstone pale cyan at CREST_GEM;
    the wings streaming further downwind (right) than upwind."""
    w, h, px = read_rgba("crest.png")
    row = [x for x in range(w) if px[200 * w + x][3] > 128 and abs(x - 128) < 60]
    mid = (row[0] + row[-1] + 1) / 2.0
    base = max(px[255 * w + x][3] for x in range(w))
    ys = [y for y in range(h) if any(px[y * w + x][3] > 128 for x in range(w))]
    ok = report("crest.png shield middle %.1f at row 200, its point on row 255 (alpha %d), top row %d" % (
        mid, base, ys[0]), abs(mid - 128) <= 1.0 and base >= 200 and ys[0] <= 12)
    g = px[int(CREST_GEM[1]) * w + int(CREST_GEM[0])]
    ok &= report("crest.png windstone at (%.1f, %.1f): (%d, %d, %d)" % (CREST_GEM + g[:3]),
                 g[2] > 200 and g[1] > 180 and g[0] < g[2] - 25 and g[3] == 255)
    xs = [x for x in range(w) if any(px[y * w + x][3] > 128 for y in range(h))]
    ok &= report("crest.png downwind: reaches %d left of its middle, %d right" % (128 - xs[0], xs[-1] - 127),
                 xs[-1] - 127 > 128 - xs[0] + 20)
    return ok


def check():
    ok = hos.check_files()
    for name, ways in (("body.png", (True, False)), ("swirl.png", (True,)), ("cloudstrip.png", (False,)),
                       ("current_r.png", (True,)), ("current_l.png", (True,)), ("current_u.png", (False,)),
                       ("current_d.png", (False,))):
        for across in ways:
            ok &= check_seam(name, across)
    for name, open_ in (("cloud.png", ()), ("wisp.png", ()), ("gust.png", ()), ("sigil.png", ()), ("ring.png", ()),
                        ("bolt.png", ()), ("flash.png", ()), ("rain.png", ()), ("feather.png", ()),
                        ("windstone.png", ()), ("glow.png", ()), ("mote.png", ()), ("crest.png", ("bottom",)),
                        ("swirl.png", ("left", "right")), ("stone.png", ("bottom",)), ("stonewind.png", ()),
                        ("cloudstrip.png", ("top", "bottom")), ("mount.png", ()), ("caught_h.png", ()),
                        ("caught_v.png", ()), ("hot.png", ())):
        e = check_edges(name, open_)
        ok &= report("edges %-18s clear (open: %s)" % (name, ", ".join(open_) or "none"), e)
    for name in ("button.png", "button_plain.png", "button_danger.png"):
        ok &= check_middle(name)
    for name in WHITE:
        ok &= check_white(name)
    ok &= check_opaque("body.png")
    col, lu, cov = stats("body.png")
    ok &= report("body.png  mean (%.3f, %.3f, %.3f), luminance %.3f" % (col[0], col[1], col[2], lu),
                 all(abs(col[c] - STORM[c]) < 0.004 for c in range(3)))
    w, h, px = read_rgba("body.png")
    lums = sorted(lum_(p) for p in px)
    spread = lums[int(len(lums) * 0.995)] - lums[int(len(lums) * 0.005)]
    ok &= report("body.png quiet behind items: luminance spread %.0f of 255 (99%% of pixels)" % spread, spread <= 18)
    ok &= check_window() & check_sigil() & check_crest()
    for name in ("glow.png", "flash.png"):
        w, h, px = read_rgba(name)
        radii = []
        for k in range(16):
            a = TAU * k / 16
            r = 0
            while r < 63 and px[int(64 + r * math.sin(a)) * w + int(64 + r * math.cos(a))][3] > 60:
                r += 1
            radii.append(r)
        ok &= report("%s irregular: radius round it %d to %d" % (name, min(radii), max(radii)),
                     max(radii) - min(radii) >= 3)
    # the gust travels right: its head (the right half) brighter than its tail
    w, h, px = read_rgba("gust.png")
    left = sum(p[3] for y in range(h) for p in px[y * w:y * w + w // 2])
    right = sum(p[3] for y in range(h) for p in px[y * w + w // 2:(y + 1) * w])
    ok &= report("gust.png heads right: right half %.0f%% of its light" % (100.0 * right / (left + right)),
                 right > left)
    return ok


MAKERS = [cloud, crest, window, sigil, body, stone, cloudstrip, currents, caught, mount, tabs, buttons, stonewind,
          feather, gust, swirl, bolt, flash, rain, ring, windstone, glow, mote, wisp, hot]


def _run(name):
    for make in MAKERS:
        if make.__name__ == name:
            print("--", name)
            make()


def main():
    os.makedirs(OUT, exist_ok=True)
    only = set(sys.argv[1:])
    if only == {"check"}:
        sys.exit(0 if check() else "checks failed")
    names = [m.__name__ for m in MAKERS if not only or m.__name__ in only]
    import multiprocessing
    with multiprocessing.Pool(min(len(names), os.cpu_count() or 1)) as pool:
        pool.map(_run, names, chunksize=1)
    if not only:
        if not check():
            sys.exit("checks failed")
        print("checks passed")


if __name__ == "__main__":
    main()
