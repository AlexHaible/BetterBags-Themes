#!/usr/bin/env python3
# Makes the Races - Human theme's art (themes/next/Human.lua, a BetterBags Next theme; asked: "make another really, really fancy theme for
# humans ... human architecture (stormwind-, lordaeron-adjacent stonework) ... really glam ... open is a heraldic banner
# unfurling with a trumpet-flare of gold light, and close is the drawbridge slamming shut and the portcullis dropping").
# Dark slate stone for the body, laid in ashlar courses, framed in pale Stormwind limestone; a gold-inlaid royal-blue
# band down the inner side with small gold
# lion-head bosses; a crenellated parapet along the top; a string course along the bottom; round corner turrets
# (bartizans) with blue slate caps and gold finials for a small bag; a gold lion's-head crest medallion; blue enamel
# tabs and buttons edged in gold; a mote of Holy Light. For the open and close: the herald's banner (royal blue, a gold
# lion, gilded roses, a swallowtail hem with a gold fringe), its roll and its rod, a ring and a ray of light, a drawbridge
# of planks and iron bands, a portcullis of iron with gold-capped spikes, and a puff of dust.
# Everything is lit from the top left; metal and carving are drawn as height fields and shaded, so they read as relief,
# not flat shapes. Art in its own colours is drawn untinted (Color White); light (the mote, the ring, the ray) is white,
# its shape in the alpha, so the theme tints it. Standard library only. Run from the addon's root:
#   python3 tools/next_human.py
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "Human")

# The light: from the top left and in front (y down, as the files are).
LIGHT = (-0.55, -0.62, 0.56)
_ln = math.sqrt(sum(c * c for c in LIGHT))
LIGHT = tuple(c / _ln for c in LIGHT)
HALF = (LIGHT[0], LIGHT[1], LIGHT[2] + 1.0)
_hn = math.sqrt(sum(c * c for c in HALF))
HALF = tuple(c / _hn for c in HALF)

# Materials: ramps from shadow to highlight (t 0..1), flat ground at about 0.55.
GOLD = [(0.0, (0.20, 0.12, 0.03)), (0.28, (0.50, 0.36, 0.08)), (0.5, (0.78, 0.58, 0.16)), (0.62, (0.91, 0.72, 0.23)),
        (0.8, (0.99, 0.86, 0.47)), (0.93, (1.0, 0.95, 0.72)), (1.0, (1.0, 1.0, 0.92))]
STONE = [(0.0, (0.36, 0.35, 0.34)), (0.3, (0.60, 0.59, 0.56)), (0.55, (0.84, 0.83, 0.79)), (0.75, (0.91, 0.90, 0.86)),
         (1.0, (0.98, 0.97, 0.94))]
# The body's stone, darkened (asked: "make the backdrop darker ... it's kinda hard to read some of these things because
# of the brick texture"; picked from samples): the limestone's ramp pulled toward its average to 0.45 of its contrast,
# then brought down to 0.3 of its brightness with a cool slate cast, so the joints are faint and ivory text reads on it.
_STONE_MEAN = (0.818, 0.808, 0.769)
_DARK_CAST = (0.92, 0.97, 1.12)
DARK_STONE = [(t, tuple((m + (v - m) * 0.45) * 0.30 * k for v, m, k in zip(c, _STONE_MEAN, _DARK_CAST)))
              for t, c in STONE]
ENAMEL = [(0.0, (0.03, 0.06, 0.17)), (0.35, (0.07, 0.14, 0.36)), (0.55, (0.12, 0.24, 0.55)), (0.8, (0.22, 0.37, 0.70)),
          (1.0, (0.55, 0.68, 0.92))]
SLATE = [(0.0, (0.06, 0.09, 0.17)), (0.3, (0.12, 0.19, 0.33)), (0.55, (0.20, 0.32, 0.53)), (0.8, (0.32, 0.47, 0.70)),
         (1.0, (0.62, 0.74, 0.90))]
IRON = [(0.0, (0.05, 0.05, 0.06)), (0.3, (0.13, 0.13, 0.15)), (0.55, (0.24, 0.25, 0.28)), (0.78, (0.42, 0.44, 0.48)),
        (1.0, (0.78, 0.80, 0.84))]
TIMBER = [(0.0, (0.13, 0.07, 0.03)), (0.3, (0.27, 0.16, 0.08)), (0.55, (0.42, 0.26, 0.13)), (0.8, (0.56, 0.37, 0.20)),
          (1.0, (0.72, 0.53, 0.32))]
CRIMSON = [(0.0, (0.15, 0.02, 0.03)), (0.35, (0.38, 0.06, 0.07)), (0.55, (0.60, 0.13, 0.15)), (0.8, (0.76, 0.24, 0.24)),
           (1.0, (0.95, 0.55, 0.50))]


# --- PNG ------------------------------------------------------------------------------------------------------------

def write_png(path, width, height, rgba):
    """rgba: four lists (r, g, b, a), each width * height values 0..1, row by row."""
    r, g, b, a = rgba
    raw = bytearray()
    for y in range(height):
        raw.append(0)
        base = y * width
        for x in range(width):
            i = base + x
            raw += bytes((int(round(clamp(r[i]) * 255)), int(round(clamp(g[i]) * 255)), int(round(clamp(b[i]) * 255)),
                          int(round(clamp(a[i]) * 255))))

    def chunk(kind, data):
        body = kind + data
        return struct.pack(">I", len(data)) + body + struct.pack(">I", zlib.crc32(body) & 0xFFFFFFFF)

    header = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(b"IDAT", zlib.compress(bytes(raw), 9))
                + chunk(b"IEND", b""))


# --- Maths ----------------------------------------------------------------------------------------------------------

def clamp(v, lo=0.0, hi=1.0):
    return lo if v < lo else hi if v > hi else v


def lerp(a, b, t):
    return a + (b - a) * t


def smoothstep(e0, e1, x):
    t = clamp((x - e0) / (e1 - e0))
    return t * t * (3 - 2 * t)


def mix(c0, c1, t):
    return (c0[0] + (c1[0] - c0[0]) * t, c0[1] + (c1[1] - c0[1]) * t, c0[2] + (c1[2] - c0[2]) * t)


def ramp(stops, t):
    t = clamp(t)
    for i in range(1, len(stops)):
        if t <= stops[i][0]:
            t0, c0 = stops[i - 1]
            t1, c1 = stops[i]
            return mix(c0, c1, (t - t0) / (t1 - t0) if t1 > t0 else 0)
    return stops[-1][1]


def smin(a, b, k):
    h = clamp(0.5 + 0.5 * (b - a) / k)
    return lerp(b, a, h) - k * h * (1 - h)


def cover(d, soft=1.0):
    """Coverage of a pixel by a shape whose signed distance (pixels) at its middle is d."""
    return clamp(0.5 - d / soft)


def sd_circle(x, y, cx, cy, r):
    return math.hypot(x - cx, y - cy) - r


def sd_ellipse(x, y, cx, cy, rx, ry):
    # Not exact, but close enough for shapes this round.
    px, py = (x - cx) / rx, (y - cy) / ry
    k = math.hypot(px, py)
    return (k - 1) * min(rx, ry)


def sd_box(x, y, cx, cy, hw, hh, r=0.0):
    qx, qy = abs(x - cx) - hw + r, abs(y - cy) - hh + r
    return math.hypot(max(qx, 0), max(qy, 0)) + min(max(qx, qy), 0) - r


def sd_segment(x, y, ax, ay, bx, by):
    px, py, dx, dy = x - ax, y - ay, bx - ax, by - ay
    t = clamp((px * dx + py * dy) / (dx * dx + dy * dy))
    return math.hypot(px - dx * t, py - dy * t)


def sd_poly(x, y, pts):
    d = float("inf")
    inside = False
    n = len(pts)
    for i in range(n):
        ax, ay = pts[i]
        bx, by = pts[(i + 1) % n]
        d = min(d, sd_segment(x, y, ax, ay, bx, by))
        if (ay > y) != (by > y) and x < ax + (y - ay) * (bx - ax) / (by - ay):
            inside = not inside
    return -d if inside else d


class Noise:
    """Smooth value noise over a plane, -1..1, repeating every px cells across and py down."""

    def __init__(self, seed, px=64, py=64):
        rng = random.Random(seed)
        self.px, self.py = px, py
        self.v = [rng.uniform(-1, 1) for _ in range(px * py)]

    def at(self, x, y):
        ix, iy = int(math.floor(x)), int(math.floor(y))
        fx, fy = x - ix, y - iy
        fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
        px, py, v = self.px, self.py, self.v
        x0, x1, y0, y1 = ix % px, (ix + 1) % px, (iy % py) * px, ((iy + 1) % py) * px
        a, b, c, d = v[y0 + x0], v[y0 + x1], v[y1 + x0], v[y1 + x1]
        return a + (b - a) * fx + (c - a) * fy + (a - b - c + d) * fx * fy

    def fbm(self, x, y, octaves=3):
        """Octaves at double the frequency each; repeats over the base period, since every octave's period divides
        into it (offsets are whole cells)."""
        total, amp, norm, f = 0.0, 1.0, 0.0, 1
        for o in range(octaves):
            total += amp * self.at(x * f + o * 7, y * f + o * 13)
            norm += amp
            amp *= 0.5
            f *= 2
        return total / norm


# --- Images ---------------------------------------------------------------------------------------------------------

class Image:
    """Straight-alpha RGBA, painted over."""

    def __init__(self, w, h, fill=None):
        self.w, self.h = w, h
        n = w * h
        c = fill or (0.0, 0.0, 0.0, 0.0)
        self.r, self.g, self.b, self.a = [c[0]] * n, [c[1]] * n, [c[2]] * n, [c[3]] * n

    def over(self, i, col, a):
        if a <= 0:
            return
        if a >= 1:
            self.r[i], self.g[i], self.b[i], self.a[i] = col[0], col[1], col[2], 1.0
            return
        da = self.a[i]
        oa = a + da * (1 - a)
        k = da * (1 - a)
        self.r[i] = (col[0] * a + self.r[i] * k) / oa
        self.g[i] = (col[1] * a + self.g[i] * k) / oa
        self.b[i] = (col[2] * a + self.b[i] * k) / oa
        self.a[i] = oa

    def darken(self, i, amount):
        """Multiplies the colour where something is already drawn (a shadow cast on it), keeping its alpha."""
        k = 1 - clamp(amount)
        self.r[i] *= k
        self.g[i] *= k
        self.b[i] *= k

    def save(self, name):
        assert self.w & (self.w - 1) == 0 and self.h & (self.h - 1) == 0, name + " is not a power of two"
        write_png(os.path.join(OUT, name), self.w, self.h, (self.r, self.g, self.b, self.a))
        print("  wrote", name, self.w, "x", self.h)
        return self


def relief(img, box, fn, material, depth=1.0, gain=1.25, spec=0.45, gloss=24, ambient=0.0, cavity=0.75, tone=None):
    """Draws a carved or cast shape: fn(x, y) at a pixel's middle gives (coverage, height, cavity); the height's slope,
    times depth, turns the surface toward or away from the light, the material's ramp gives its colour (tone(x, y) adds
    to its place on the ramp), a highlight where it faces the half vector, cavities darkened (recesses, holes)."""
    x0, y0, x1, y1 = box
    x0, y0 = max(0, int(x0)), max(0, int(y0))
    x1, y1 = min(img.w, int(math.ceil(x1))), min(img.h, int(math.ceil(y1)))
    if x1 <= x0 or y1 <= y0:
        return
    W, H = x1 - x0 + 2, y1 - y0 + 2
    cov = [0.0] * (W * H)
    hgt = [0.0] * (W * H)
    cav = [0.0] * (W * H)
    for j in range(H):
        y = y0 - 1 + j + 0.5
        for i in range(W):
            c, h, k = fn(x0 - 1 + i + 0.5, y)
            n = j * W + i
            cov[n], hgt[n], cav[n] = c, h, k
    for j in range(1, H - 1):
        for i in range(1, W - 1):
            n = j * W + i
            c = cov[n]
            if c <= 0:
                continue
            dx = (hgt[n + 1] - hgt[n - 1]) * 0.5 * depth
            dy = (hgt[n + W] - hgt[n - W]) * 0.5 * depth
            nx, ny, nz = -dx, -dy, 1.0
            ln = math.sqrt(nx * nx + ny * ny + 1.0)
            nx, ny, nz = nx / ln, ny / ln, nz / ln
            diff = nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]
            t = 0.55 + (diff - LIGHT[2]) * gain + ambient
            if tone is not None:
                t += tone(x0 - 1 + i + 0.5, y0 - 1 + j + 0.5)
            col = ramp(material, t)
            hv = max(0.0, nx * HALF[0] + ny * HALF[1] + nz * HALF[2])
            s = spec * hv ** gloss
            k = 1 - cavity * clamp(cav[n])
            col = (min(1, col[0] * k + s), min(1, col[1] * k + s), min(1, col[2] * k + s))
            img.over((y0 - 2 + j + 1) * img.w + (x0 - 1 + i), col, c)


def shadow(img, box, fn, offset=(2.0, 3.0), blur=3.0, strength=0.45, color=(0.02, 0.03, 0.08), clip=False):
    """A soft shadow of a shape (fn(x, y) its coverage) cast down and to the right, under what is drawn after; clipped,
    only on what is already drawn (a shadow cast on a strip, which must not spill past its edges)."""
    x0, y0, x1, y1 = box
    ox, oy = offset
    r = int(math.ceil(blur * 2))
    taps = [(i, j, math.exp(-(i * i + j * j) / (2 * blur * blur))) for j in range(-r, r + 1) for i in range(-r, r + 1)]
    tw = sum(t[2] for t in taps)
    X0, Y0 = max(0, int(x0 + ox - r)), max(0, int(y0 + oy - r))
    X1, Y1 = min(img.w, int(x1 + ox + r + 1)), min(img.h, int(y1 + oy + r + 1))
    # Sample the shape once on a grid, then blur.
    W, H = X1 - X0 + 2 * r, Y1 - Y0 + 2 * r
    grid = [0.0] * (W * H)
    for j in range(H):
        for i in range(W):
            grid[j * W + i] = fn(X0 - r + i + 0.5 - ox, Y0 - r + j + 0.5 - oy)
    for y in range(Y0, Y1):
        for x in range(X0, X1):
            s = 0.0
            gi, gj = x - X0 + r, y - Y0 + r
            for i, j, w in taps:
                s += grid[(gj + j) * W + gi + i] * w
            a = s / tw * strength
            if a > 0.002:
                if clip:
                    img.darken(y * img.w + x, a)
                else:
                    img.over(y * img.w + x, color, a)


# --- The lion -------------------------------------------------------------------------------------------------------

def lion(u, v):
    """A lion's face, heraldic, facing out: its mane in flame-like tufts round it, ears, brows, deep-set eyes, a broad
    nose and muzzle. u, v from its middle, about 1 to the tips of its mane (v down). Returns its signed distance (in
    those units), its height and its cavities (eyes, nostrils, the mouth's line, between tufts)."""
    r = math.hypot(u, v)
    th = abs(math.atan2(u, -v))  # 0 at the top, pi at the bottom; the same on both sides
    s = (th / math.pi * 8.0 + 1.1 * r * r + 0.15) % 1.0
    tri = 1 - abs(2 * s - 1)
    R = 0.75 + 0.21 * tri ** 1.35
    d_mane = (r - R) * 0.7
    # The mane: a dome, each tuft ridged along itself, a second row of shorter tufts lying over the first.
    hm = 0.42 * math.sqrt(max(0.0, 1 - (r / R) ** 2)) + 0.07 * math.cos(2 * math.pi * s) * smoothstep(0.35, 0.6, r)
    s2 = (th / math.pi * 8.0 + 0.5 + 1.0 * r * r) % 1.0
    tri2 = 1 - abs(2 * s2 - 1)
    R2 = 0.56 + 0.13 * tri2 ** 1.4
    hm -= 0.09 * smoothstep(R2 - 0.015, R2 + 0.03, r)
    cav = 0.35 * (1 - smoothstep(0.0, 0.18, tri)) * smoothstep(0.5, 0.8, r)
    # The face: the skull, the cheeks and the muzzle as one smooth shape.
    e1 = sd_ellipse(u, v, 0, -0.13, 0.40, 0.36)
    e2 = sd_ellipse(u, v, 0, 0.09, 0.44, 0.27)
    e3 = sd_ellipse(u, v, 0, 0.30, 0.26, 0.19)
    d_face = smin(smin(e1, e2, 0.08), e3, 0.08)
    ear = min(sd_circle(u, v, -0.33, -0.40, 0.095), sd_circle(u, v, 0.33, -0.40, 0.095))
    d = min(d_mane, d_face, ear)
    if d_face < 0.02 or ear < 0.02:
        if ear < d_face:
            h = 0.5 + 0.18 * smoothstep(0, 0.1, -ear)
            inner = min(sd_circle(u, v, -0.32, -0.39, 0.045), sd_circle(u, v, 0.32, -0.39, 0.045))
            cav = 0.75 * cover(inner * 60)
            h -= 0.1 * cover(inner * 60)
            return d, h, cav
        h = 0.55 + 0.32 * smoothstep(0.0, 0.3, -d_face)
        cav = 0.0
        ax = abs(u)
        # Brows over the eyes.
        brow = sd_segment(ax, v, 0.05, -0.23, 0.30, -0.20)
        h += 0.09 * clamp(1 - brow / 0.06)
        # The eyes, deep under the brows.
        eye = sd_ellipse(ax, v, 0.17, -0.115, 0.085, 0.038)
        h -= 0.1 * cover(eye * 60)
        cav = max(cav, 0.95 * cover(eye * 60))
        # A furrow between the brows, the nose's bridge and its broad end.
        h += 0.06 * clamp(1 - sd_segment(u, v, 0, -0.22, 0, 0.05) / 0.07)
        h += 0.10 * clamp(1 - max(0.0, sd_ellipse(u, v, 0, 0.1, 0.13, 0.075)) / 0.04)
        nostril = sd_ellipse(ax, v, 0.055, 0.145, 0.032, 0.02)
        cav = max(cav, 0.9 * cover(nostril * 60))
        # The muzzle's pads, whisker spots, the mouth's line, the chin.
        pad = sd_circle(ax, v, 0.095, 0.27, 0.11)
        h += 0.08 * math.sqrt(clamp(-pad / 0.11))
        for k in range(3):
            spot = sd_circle(ax, v, 0.075 + 0.04 * k, 0.245 + 0.025 * (k % 2), 0.011)
            cav = max(cav, 0.7 * cover(spot * 80))
        mouth = min(sd_segment(u, v, 0, 0.175, 0, 0.3), sd_segment(ax, v, 0, 0.3, 0.11, 0.365))
        cav = max(cav, 0.85 * cover((mouth - 0.012) * 70))
        h -= 0.05 * cover((mouth - 0.012) * 70)
        h += 0.05 * clamp(1 - max(0.0, sd_ellipse(u, v, 0, 0.43, 0.09, 0.05)) / 0.03)
        return d, h, cav
    return d, hm, cav


def lion_relief(img, cx, cy, scale, material=GOLD, depth=None, spec=0.55, gloss=20, gain=1.3):
    """The lion drawn at (cx, cy), its mane's tips scale pixels out."""
    k = 1.0 / scale

    def fn(x, y):
        d, h, c = lion((x - cx) * k, (y - cy) * k)
        return cover(d * scale), h, c

    relief(img, (cx - scale - 2, cy - scale - 2, cx + scale + 2, cy + scale + 2), fn, material,
           depth=depth if depth is not None else scale * 0.9 / 30, gain=gain, spec=spec, gloss=gloss)


def lion_shadow(img, cx, cy, scale, offset, blur, strength):
    k = 1.0 / scale
    shadow(img, (cx - scale, cy - scale, cx + scale, cy + scale),
           lambda x, y: cover(lion((x - cx) * k, (y - cy) * k)[0] * scale), offset, blur, strength)


def rose(img, cx, cy, rad, material=GOLD):
    """A gilded heraldic rose: five petals round a seeded middle, little barbs between them."""
    k = 1.0 / rad

    def fn(x, y):
        u, v = (x - cx) * k, (y - cy) * k
        r = math.hypot(u, v)
        a = math.atan2(v, u) + math.pi / 2
        s = (a / (2 * math.pi) * 5) % 1.0
        lobe = 0.78 + 0.22 * math.cos((s - 0.5) * 2 * math.pi * 0.5) ** 2
        d = (r - lobe) * 0.8
        barb_a = ((a / (2 * math.pi) * 5 + 0.5) % 1.0 - 0.5) * 2 * math.pi / 5
        barb = math.hypot(r * math.cos(barb_a) - 0.95, r * math.sin(barb_a)) - 0.12 * (1 - clamp((r - 0.7) / 0.4))
        d = min(d, barb * 0.8 if r > 0.6 else d)
        h = 0.3 * math.sqrt(max(0.0, 1 - (r / lobe) ** 2)) + 0.12 * smoothstep(0.42, 0.36, r)
        h += 0.04 * math.cos(s * 2 * math.pi) * smoothstep(0.3, 0.6, r)
        seed = 0.0
        if r < 0.3:
            seed = 0.4 * (0.5 + 0.5 * math.cos(u * 40) * math.cos(v * 40))
        return cover(d * rad), h, seed * 0.4 + 0.3 * (1 - smoothstep(0, 0.12, abs(s - 0.5) * 2 - 0.85)) * smoothstep(0.4, 0.7, r)

    relief(img, (cx - rad * 1.2, cy - rad * 1.2, cx + rad * 1.2, cy + rad * 1.2), fn, material, depth=rad / 14, gain=1.2,
           spec=0.5, gloss=18)


# --- Resting art ----------------------------------------------------------------------------------------------------

# The body, 256 x 256, opaque, tiled at its own size (Panel.Fill, HorizTile and VertTile): dark slate stone laid in eight
# courses of 32, blocks 48 to 96 long, each a shade of its own, the joints faint, each block's top and left arris lit and
# its bottom and right a little shaded, a fine grain over all. Low contrast, so items read on it. Repeats both ways.
COURSE = 32
BODY_TONE = (0.851, 0.839, 0.800)


def body():
    s = 256
    rng = random.Random(1066)
    grain = Noise(11, 64, 64)
    cloud = Noise(12, 8, 8)
    courses = []
    for c in range(s // COURSE):
        widths = []
        while sum(widths) < s:
            left = s - sum(widths)
            if left <= 96:
                if left < 48:
                    widths[-1] += left
                else:
                    widths.append(left)
                break
            widths.append(rng.choice((48, 64, 64, 80, 96)))
        start = rng.randrange(0, s)
        edges = []
        x = start
        for w in widths:
            edges.append((x, w, rng.uniform(-0.035, 0.035)))
            x += w
        courses.append(edges)
    img = Image(s, s)
    for y in range(s):
        c = y // COURSE
        yy = y - c * COURSE + 0.5
        for x in range(s):
            for bx, bw, tone in courses[c]:
                xx = (x - bx) % s + 0.5
                if xx < bw:
                    break
            # Distances to the block's four edges (the joint is half a pixel either side of an edge).
            dl, dr, dt, db = xx, bw - xx, yy, COURSE - yy
            edge = min(dl, dr, dt, db)
            v = 0.55 + tone
            v += 0.045 * smoothstep(3.5, 0.5, min(dt, dl))
            v -= 0.06 * smoothstep(3.5, 0.5, min(db, dr))
            v -= 0.16 * smoothstep(1.4, 0.3, edge)
            v += 0.028 * grain.fbm(x / 4, y / 4, 3) + 0.03 * cloud.fbm(x / 32, y / 32, 2)
            # A few darker flecks in the stone.
            f = grain.at(x * 0.9 + 31, y * 0.9 + 17)
            v -= 0.05 * smoothstep(0.82, 0.95, f)
            col = ramp(DARK_STONE, v)
            img.over(y * s + x, col, 1.0)
    return img.save("body.png")


# The inner band, 64 x 1024, drawn 20 wide and repeating every 320 down the bag (Tile): a moulding of dressed stone each
# side, gold fillets, a royal-blue enamel band between them, and once a tile a small gold lion's-head boss on a gold
# rosette, a lozenge half a tile either side of it. Repeats down; its stone edges are closed.
STRIP_W, STRIP_H = 64, 1024


def strip():
    w, h = STRIP_W, STRIP_H
    img = Image(w, h)
    grain = Noise(21, 8, 128)
    cx = w / 2

    def profile(x):
        """Height across the band, and its material: stone mouldings, gold fillets, the enamel."""
        ax = abs(x - cx)
        if ax > 31:
            return None
        if ax > 24:
            # The stone moulding: a quarter round, high at the band, falling outward.
            t = (ax - 24) / 7
            return STONE, 0.6 * math.cos(t * math.pi / 2) ** 0.7
        if ax > 19.5:
            t = (ax - 19.5) / 4.5
            return GOLD, 0.5 + 0.35 * math.sin(t * math.pi)
        return ENAMEL, 0.32 + 0.02 * math.cos(ax / 19.5 * math.pi)

    def fn_layer(material):
        def fn(x, y):
            p = profile(x)
            if p is None or p[0] is not material:
                return 0.0, 0.0, 0.0
            ax = abs(x - cx)
            c = clamp(31.5 - ax) if material is STONE else 1.0
            return c, p[1], 0.0
        return fn

    def stone_tone(x, y):
        return 0.03 * grain.fbm(x / 4, y / 8, 3)

    def enamel_tone(x, y):
        # A faint diaper of lozenges in the enamel, and its sheen.
        u, v = (x - cx) / 13, (y % 64) / 32 - 1
        diamond = abs(abs(u) + abs(v) - 0.85)
        return -0.06 * smoothstep(0.08, 0.0, diamond) + 0.015 * grain.fbm(x / 3, y / 5, 2)

    for mat, tone in ((STONE, stone_tone), (GOLD, None), (ENAMEL, enamel_tone)):
        relief(img, (0, 0, w, h), fn_layer(mat), mat, depth=4.0, gain=1.0, spec=0.35 if mat is GOLD else 0.12,
               gloss=18, tone=tone)
    # A dark groove either side between the stone and the gold.
    for y in range(h):
        for x in range(w):
            ax = abs(x + 0.5 - cx)
            g = math.exp(-((ax - 24.0) / 0.7) ** 2) * 0.55
            if g > 0.01:
                img.darken(y * w + x, g)
    # The lozenges between bosses: at a quarter and three quarters of the tile.
    for ly in (h * 0.25, h * 0.75):
        def lozenge(x, y, ly=ly):
            d = (abs(x - cx) / 12 + abs(y - ly) / 20 - 1) * 9
            hh = 0.4 * clamp(-d / 6) + 0.2
            return cover(d), hh, 0.0
        shadow(img, (cx - 13, ly - 21, cx + 13, ly + 21), lambda x, y, ly=ly: cover((abs(x - cx) / 12 + abs(y - ly) / 20 - 1) * 9),
               (1.5, 2.0), 1.5, 0.5, clip=True)
        relief(img, (cx - 13, ly - 21, cx + 13, ly + 21), lozenge, GOLD, depth=5, spec=0.6)
    # The boss: a gold rosette, the lion's head on it.
    by = h / 2
    shadow(img, (cx - 30, by - 30, cx + 30, by + 30), lambda x, y: cover(sd_circle(x, y, cx, by, 28)), (2, 3), 2.5, 0.55,
           clip=True)

    def rosette(x, y):
        r = math.hypot(x - cx, y - by)
        a = math.atan2(y - by, x - cx)
        R = 27 + 1.6 * math.cos(a * 16)
        h = 0.25 + 0.2 * smoothstep(R, R - 4, r)
        return cover(r - R), h, 0.0

    relief(img, (cx - 30, by - 30, cx + 30, by + 30), rosette, GOLD, depth=3.5, spec=0.5)
    lion_shadow(img, cx, by, 23, (1.2, 1.6), 1.2, 0.5)
    lion_relief(img, cx, by, 23)
    return img.save("strip.png")


# The parapet, 256 x 64, drawn 20 tall and repeating every 80 along the top (Tile): merlons rising from a coping course,
# two to a tile (40 units apart), each a dressed block lit on its left with an arrow slit, the gaps between them open;
# under the coping a gold fillet and a thin blue band, and a soft shadow on the wall below. Repeats along; its top is the
# merlons' own and its bottom fades.
MERLON_TOP, COPING_TOP, COPING_BOTTOM = 6, 30, 46


def battlement():
    w, h = 256, 64
    img = Image(w, h)
    grain = Noise(31, 32, 8)
    period = 128
    merlon_half = 37

    def merlon_d(x, y):
        best = float("inf")
        for k in (-1, 0, 1, 2):
            cx = period * k + period / 2
            best = min(best, sd_box(x, y, cx, (MERLON_TOP + COPING_TOP) / 2 + 1, merlon_half, (COPING_TOP - MERLON_TOP) / 2 + 1, 1.5))
        return best

    shadow(img, (-10, MERLON_TOP, w + 10, COPING_TOP + 2), lambda x, y: cover(merlon_d(x % w, y)), (2.5, 1.5), 2.0, 0.35)

    def merlons(x, y):
        d = merlon_d(x, y)
        # Each merlon's block: bevelled to its edges, a slit down its middle.
        h = 0.5 * smoothstep(0, 4, -d)
        k = (x % period) - period / 2
        slit = sd_box(k, y, 0, 18, 2.2, 7.5, 2)
        h -= 0.25 * cover(slit)
        return cover(d), h, 0.95 * cover(slit + 0.5)

    def tone(x, y):
        return 0.03 * grain.fbm(x / 8, y / 8, 3)

    relief(img, (0, 0, w, COPING_TOP + 3), merlons, STONE, depth=3.0, gain=1.0, spec=0.08, tone=tone)

    def coping(x, y):
        # The coping: a course that overhangs a little, its top weathered, a drip under it; a joint every 64.
        if y < COPING_TOP or y > COPING_BOTTOM + 0.5:
            return 0.0, 0.0, 0.0
        t = (y - COPING_TOP) / (COPING_BOTTOM - COPING_TOP)
        h = 0.5 + 0.25 * math.sin(min(1, t * 3) * math.pi / 2) - 0.25 * smoothstep(0.75, 1.0, t)
        joint = abs(((x + 32) % 64) - 32)
        h -= 0.15 * smoothstep(1.5, 0.3, joint)
        c = clamp(COPING_BOTTOM + 0.5 - y) * clamp(y - COPING_TOP + 0.5)
        return c, h, 0.5 * smoothstep(1.2, 0.2, joint)

    relief(img, (0, COPING_TOP - 1, w, COPING_BOTTOM + 2), coping, STONE, depth=4.0, gain=1.0, spec=0.08, tone=tone)

    def fillet(x, y):
        t = (y - (COPING_BOTTOM + 0.5)) / 6
        if t < 0 or t > 1:
            return 0.0, 0.0, 0.0
        return 1.0, 0.4 * math.sin(t * math.pi), 0.0

    relief(img, (0, COPING_BOTTOM, w, COPING_BOTTOM + 7), fillet, GOLD, depth=4.0, spec=0.5)
    band_top = COPING_BOTTOM + 6.5
    for y in range(int(band_top), h):
        for x in range(w):
            i = y * w + x
            yc = y + 0.5
            if yc < band_top + 4:
                col = ramp(ENAMEL, 0.5 - 0.1 * (yc - band_top) / 4)
                img.over(i, col, 1.0)
            else:
                # The shadow it casts on the wall under it, fading out.
                img.over(i, (0.03, 0.04, 0.09), 0.35 * (1 - smoothstep(band_top + 4, h, yc)))
    return img.save("battlement.png")


# The string course, 256 x 32, drawn 10 tall and repeating every 80 along the bottom (Tile): a gold fillet over a thin
# blue band, then a chamfered stone course with a joint every 40 units. Repeats along.
def course():
    w, h = 256, 32
    img = Image(w, h)
    grain = Noise(41, 32, 4)

    def fillet(x, y):
        if y > 6.5:
            return 0.0, 0.0, 0.0
        t = clamp(y / 6)
        return clamp(y + 0.5) * clamp(6.5 - y), 0.4 * math.sin(t * math.pi), 0.0

    relief(img, (0, 0, w, 8), fillet, GOLD, depth=4.0, spec=0.5)
    for y in range(6, 10):
        for x in range(w):
            img.over(y * w + x, ramp(ENAMEL, 0.52 - 0.04 * (y - 6)), 1.0)

    def stone(x, y):
        if y < 10 or y > 31:
            return 0.0, 0.0, 0.0
        t = (y - 10) / 21
        h = 0.5 + 0.25 * smoothstep(0, 0.25, t) - 0.35 * smoothstep(0.7, 1.0, t)
        joint = abs(((x + 64) % 128) - 64)
        h -= 0.12 * smoothstep(1.5, 0.3, joint)
        return clamp(y - 9.5) * clamp(31.5 - y), h, 0.5 * smoothstep(1.2, 0.2, joint)

    relief(img, (0, 9, w, h), stone, STONE, depth=4.0, gain=1.0, spec=0.06,
           tone=lambda x, y: 0.03 * grain.fbm(x / 8, y / 8, 3))
    return img.save("course.png")


def drum_tone(cx, half, grain):
    """A round tower's stone: lit from the left across its roundness, courses curving round it."""
    def tone(x, y):
        u = clamp((x - cx) / half, -1, 1)
        # The drum's roundness, lit from the left.
        lit = -0.24 * u - 0.12 * u * u
        return lit + 0.03 * grain.fbm(x / 6, y / 6, 3)
    return tone


def drum(x, y, cx, top, bottom, half, course_h=18):
    """A round drum's coverage, height and joints: courses every course_h, curving down toward its sides."""
    if y < top or y > bottom:
        return 0.0, 0.0, 0.0
    u = (x - cx) / half
    if abs(u) >= 1.02:
        return 0.0, 0.0, 0.0
    c = clamp((half - abs(x - cx)) + 0.5) * clamp(y - top + 0.5) * clamp(bottom - y + 0.5)
    sag = 3.5 * (1 - math.sqrt(max(0.0, 1 - u * u)))
    yy = y - top - sag
    joint = abs(((yy + course_h / 2) % course_h) - course_h / 2)
    # Staggered vertical joints, foreshortened round the drum.
    row = int(math.floor(yy / course_h))
    ang = math.asin(clamp(u, -1, 1))
    vj = abs(((ang / 0.55 + 0.5 * (row % 2)) % 1.0) - 0.5) * 0.55 * half * math.cos(ang)
    h = 0.5 - 0.12 * smoothstep(1.4, 0.2, joint) - 0.1 * smoothstep(1.4, 0.2, vj)
    return c, h, 0.45 * max(smoothstep(1.2, 0.2, joint), smoothstep(1.2, 0.2, vj))


def corbel(x, y, cx, top, bottom, half_top, half_bottom, rings=3):
    """The corbelled base under a turret: stepped rings tapering from half_top to half_bottom."""
    if y < top or y > bottom:
        return 0.0, 0.0, 0.0, 0.0
    t = (y - top) / (bottom - top)
    step = math.floor(t * rings) / rings
    half = lerp(half_top, half_bottom, t ** 1.2) - 2.5 * (t * rings - math.floor(t * rings))
    if abs(x - cx) > half + 1:
        return 0.0, 0.0, 0.0, 0.0
    c = clamp(half - abs(x - cx) + 0.5) * clamp(y - top + 0.5) * clamp(bottom - y + 0.5)
    local = t * rings - math.floor(t * rings)
    h = 0.5 + 0.2 * math.sin(local * math.pi) - 0.15 * step
    return c, h, 0.6 * smoothstep(0.12, 0.0, local), half


def slate_cone(x, y, cx, apex, base, half):
    """A blue slate cone: rows of rounded slates, shaded round, its eaves flaring a little."""
    if y < apex or y > base + 6:
        return 0.0, 0.0, 0.0
    t = clamp((y - apex) / (base - apex))
    w = half * (t ** 0.92) + 1.2
    if y > base:
        w = half + 1.2
    ax = abs(x - cx)
    if ax > w + 1:
        return 0.0, 0.0, 0.0
    c = clamp(w - ax + 0.5) * clamp(base + 6 - y + 0.5)
    u = (x - cx) / max(w, 1.0)
    # Rows of slates, each scalloped at its lower edge, staggered.
    row_h = 9.0
    yy = y - apex
    row = math.floor(yy / row_h)
    local = (yy % row_h) / row_h
    n = max(2, int(w / 6))
    along = (u * n * 0.5 + 0.5 * (row % 2)) % 1.0
    scallop = 0.35 * math.sqrt(max(0.0, 1 - (2 * along - 1) ** 2))
    edge = local - (1 - scallop * 0.6)
    h = 0.45 + 0.25 * local - 0.2 * smoothstep(0.0, 0.08, edge) * (local > 0.5)
    cav = 0.5 * smoothstep(0.1, 0.0, abs(edge)) + 0.25 * smoothstep(0.06, 0.0, abs(along - 0.5) - 0.44)
    # Round the cone: lit from the left.
    h += -0.0 * u
    return c, h, cav


def finial(x, y, cx, top, bottom):
    """A gold finial: a spike over a ball over a collar."""
    ball_y = top + (bottom - top) * 0.55
    d = min(sd_circle(x, y, cx, ball_y, 5.2),
            sd_poly(x, y, [(cx, top), (cx + 2.4, ball_y - 3), (cx - 2.4, ball_y - 3)]),
            sd_box(x, y, cx, bottom - 3, 3.5, 3.0, 1.2))
    h = 0.4 * clamp(-d / 3) + 0.25
    if sd_circle(x, y, cx, ball_y, 5.2) < 0:
        h = 0.3 + 0.4 * math.sqrt(max(0.0, 1 - ((x - cx) ** 2 + (y - ball_y) ** 2) / 27))
    return cover(d), h, 0.0


# A small bag's top corner turret (a bartizan), 128 x 256, drawn 44 x 88 centred on the corner: a gold finial, a blue
# slate cone with a gold band at its eaves, a stone drum with a blue band and an arrow slit, and a corbelled base
# tapering into the wall. Its middle across is the corner; its drum's top (TOWER_DRUM_TOP) lines up with the merlons.
TOWER_W, TOWER_H = 128, 256
TOWER_CX = 64
TOWER_APEX, TOWER_EAVE, TOWER_DRUM_TOP, TOWER_DRUM_BOTTOM, TOWER_BASE = 30, 112, 118, 196, 246
TOWER_HALF = 42


def tower_top():
    img = Image(TOWER_W, TOWER_H)
    grain = Noise(51, 16, 32)
    cx = TOWER_CX

    def silhouette(x, y):
        c1 = drum(x, y, cx, TOWER_DRUM_TOP, TOWER_DRUM_BOTTOM, TOWER_HALF)[0]
        c2 = corbel(x, y, cx, TOWER_DRUM_BOTTOM, TOWER_BASE, TOWER_HALF, 9)[0]
        c3 = slate_cone(x, y, cx, TOWER_APEX, TOWER_EAVE, TOWER_HALF + 10)[0]
        return max(c1, c2, c3)

    shadow(img, (cx - 54, TOWER_APEX, cx + 54, TOWER_BASE), silhouette, (3, 4), 3.5, 0.4)
    tone = drum_tone(cx, TOWER_HALF, grain)
    relief(img, (cx - 46, TOWER_DRUM_TOP - 1, cx + 46, TOWER_DRUM_BOTTOM + 1),
           lambda x, y: drum(x, y, cx, TOWER_DRUM_TOP, TOWER_DRUM_BOTTOM, TOWER_HALF), STONE, depth=3, gain=1.0,
           spec=0.06, tone=tone)
    relief(img, (cx - 46, TOWER_DRUM_BOTTOM - 1, cx + 46, TOWER_BASE + 1),
           lambda x, y: corbel(x, y, cx, TOWER_DRUM_BOTTOM, TOWER_BASE, TOWER_HALF, 9)[:3], STONE, depth=3, gain=1.0,
           spec=0.06, tone=drum_tone(cx, TOWER_HALF, grain))
    # A blue band with gold fillets round the drum's top, under the eaves.
    band_top, band_bottom = TOWER_DRUM_TOP + 4, TOWER_DRUM_TOP + 16

    def band(x, y):
        if y < band_top or y > band_bottom or abs(x - cx) > TOWER_HALF + 0.5:
            return 0.0, 0.0, 0.0
        return clamp(TOWER_HALF + 0.5 - abs(x - cx)), 0.5, 0.0

    relief(img, (cx - 44, band_top, cx + 44, band_bottom + 1), band, ENAMEL, depth=1, gain=1.0, spec=0.2,
           tone=lambda x, y: -0.28 * clamp((x - cx) / TOWER_HALF, -1, 1) - 0.1)
    for fy in (band_top, band_bottom):
        relief(img, (cx - 44, fy - 2, cx + 44, fy + 2),
               lambda x, y, fy=fy: (clamp(TOWER_HALF + 0.5 - abs(x - cx)) * clamp(1.6 - abs(y - fy)),
                                    0.4 * clamp(1 - abs(y - fy) / 1.6), 0.0),
               GOLD, depth=3, spec=0.6, tone=lambda x, y: -0.2 * clamp((x - cx) / TOWER_HALF, -1, 1))
    # An arrow slit, a little left of the middle (where the drum faces the viewer), and its deep shadow.
    slit_x, slit_y = cx - 6, (band_bottom + TOWER_DRUM_BOTTOM) / 2 + 2
    relief(img, (slit_x - 6, slit_y - 22, slit_x + 6, slit_y + 22),
           lambda x, y: (cover(sd_box(x, y, slit_x, slit_y, 3.2, 17, 3)), 0.2, 0.9 + 0.1 * cover(sd_box(x, y, slit_x, slit_y, 1.5, 15, 1.5))),
           STONE, depth=1, spec=0.0, cavity=0.85)
    # The cone, its eaves trimmed in gold, the finial.
    relief(img, (cx - 56, TOWER_APEX - 1, cx + 56, TOWER_EAVE + 8),
           lambda x, y: slate_cone(x, y, cx, TOWER_APEX, TOWER_EAVE, TOWER_HALF + 10), SLATE, depth=2.5, gain=1.0,
           spec=0.35, gloss=14,
           tone=lambda x, y: -0.3 * clamp((x - cx) / (TOWER_HALF + 10), -1, 1) - 0.06 * clamp((y - TOWER_APEX) / 80))
    relief(img, (cx - 56, TOWER_EAVE + 3, cx + 56, TOWER_EAVE + 9),
           lambda x, y: (clamp(TOWER_HALF + 11.5 - abs(x - cx)) * clamp(2.2 - abs(y - (TOWER_EAVE + 6))),
                         0.4 * clamp(1 - abs(y - (TOWER_EAVE + 6)) / 2.2), 0.0),
           GOLD, depth=3, spec=0.6, tone=lambda x, y: -0.2 * clamp((x - cx) / (TOWER_HALF + 10), -1, 1))
    relief(img, (cx - 8, 2, cx + 8, TOWER_APEX + 4), lambda x, y: finial(x, y, cx, 3, TOWER_APEX + 3), GOLD, depth=3,
           spec=0.7, gloss=20)
    return img.save("tower.png")


# A small bag's bottom corner turret, 128 x 256, drawn 44 x 88 centred on the corner: a blue band with gold fillets at its
# top (inside the bag, where the side's band runs into it), a stone drum, a corbelled base tapering to a gold drop. Its
# top 32 rows are empty.
FOOT_BAND, FOOT_DRUM_TOP, FOOT_DRUM_BOTTOM, FOOT_BASE = 40, 56, 160, 222


def tower_foot():
    img = Image(TOWER_W, TOWER_H)
    grain = Noise(61, 16, 32)
    cx = TOWER_CX

    def silhouette(x, y):
        c1 = drum(x, y, cx, FOOT_BAND, FOOT_DRUM_BOTTOM, TOWER_HALF)[0]
        c2 = corbel(x, y, cx, FOOT_DRUM_BOTTOM, FOOT_BASE, TOWER_HALF, 8)[0]
        return max(c1, c2)

    shadow(img, (cx - 46, FOOT_BAND, cx + 46, FOOT_BASE + 20), silhouette, (3, 4), 3.5, 0.4)
    tone = drum_tone(cx, TOWER_HALF, grain)

    def cap(x, y):
        # A coping ring on the drum's top: a slightly wider course.
        if y < FOOT_BAND - 6 or y > FOOT_BAND + 1 or abs(x - cx) > TOWER_HALF + 3:
            return 0.0, 0.0, 0.0
        t = (y - (FOOT_BAND - 6)) / 7
        return clamp(TOWER_HALF + 3.5 - abs(x - cx)) * clamp(y - FOOT_BAND + 6.5), 0.55 + 0.15 * math.sin(t * math.pi), 0.0

    relief(img, (cx - 48, FOOT_BAND - 8, cx + 48, FOOT_BAND + 2), cap, STONE, depth=3, gain=1.0, spec=0.06, tone=tone)

    def band(x, y):
        if y < FOOT_BAND or y > FOOT_DRUM_TOP or abs(x - cx) > TOWER_HALF + 0.5:
            return 0.0, 0.0, 0.0
        return clamp(TOWER_HALF + 0.5 - abs(x - cx)), 0.5, 0.0

    relief(img, (cx - 44, FOOT_BAND, cx + 44, FOOT_DRUM_TOP + 1), band, ENAMEL, depth=1, gain=1.0, spec=0.2,
           tone=lambda x, y: -0.28 * clamp((x - cx) / TOWER_HALF, -1, 1) - 0.1)
    for fy in (FOOT_BAND + 1, FOOT_DRUM_TOP):
        relief(img, (cx - 44, fy - 2, cx + 44, fy + 2),
               lambda x, y, fy=fy: (clamp(TOWER_HALF + 0.5 - abs(x - cx)) * clamp(1.6 - abs(y - fy)),
                                    0.4 * clamp(1 - abs(y - fy) / 1.6), 0.0),
               GOLD, depth=3, spec=0.6, tone=lambda x, y: -0.2 * clamp((x - cx) / TOWER_HALF, -1, 1))
    relief(img, (cx - 46, FOOT_DRUM_TOP, cx + 46, FOOT_DRUM_BOTTOM + 1),
           lambda x, y: drum(x, y, cx, FOOT_DRUM_TOP + 1, FOOT_DRUM_BOTTOM, TOWER_HALF), STONE, depth=3, gain=1.0,
           spec=0.06, tone=tone)
    relief(img, (cx - 46, FOOT_DRUM_BOTTOM - 1, cx + 46, FOOT_BASE + 1),
           lambda x, y: corbel(x, y, cx, FOOT_DRUM_BOTTOM, FOOT_BASE, TOWER_HALF, 8)[:3], STONE, depth=3, gain=1.0,
           spec=0.06, tone=tone)
    # A gold drop under it.
    drop_y = FOOT_BASE + 8

    def drop(x, y):
        d = min(sd_circle(x, y, cx, drop_y, 6), sd_poly(x, y, [(cx - 3, drop_y + 3), (cx + 3, drop_y + 3), (cx, drop_y + 18)]),
                sd_box(x, y, cx, FOOT_BASE + 0.5, 7, 2.5, 1))
        h = 0.3 + 0.4 * clamp(-d / 4)
        return cover(d), h, 0.0

    relief(img, (cx - 9, FOOT_BASE - 3, cx + 9, drop_y + 20), drop, GOLD, depth=3, spec=0.7)
    return img.save("tower_foot.png")


# The crest by the title, 128 x 128, drawn 52 square: a gold roundel, its rim raised and beaded, a royal-blue enamel field,
# a gold lion's face on it; a soft shadow down and to the right. Nothing reaches its edges.
def crest():
    s = 128
    img = Image(s, s)
    c = 62
    shadow(img, (c - 56, c - 56, c + 56, c + 56), lambda x, y: cover(sd_circle(x, y, c, c, 54)), (2.5, 3.5), 3.0, 0.5)

    def rim(x, y):
        r = math.hypot(x - c, y - c)
        if r > 55:
            return 0.0, 0.0, 0.0
        h = 0.55 * math.sin(clamp((54.5 - r) / 9) * math.pi) if r > 45.5 else 0.0
        # Beads round the inside of the rim.
        a = math.atan2(y - c, x - c)
        bead = math.hypot(r - 43.5, ((a / (2 * math.pi) * 36) % 1.0 - 0.5) * 2 * math.pi * 43.5 / 36)
        bh = 0.3 * math.sqrt(max(0.0, 1 - (bead / 2.2) ** 2))
        cv = cover(54.5 - r) if r > 45.5 else 0.0
        cb = cover(bead - 2.2)
        cov = max(cv, cb)
        return cov, max(h, bh), 0.0

    def field(x, y):
        r = math.hypot(x - c, y - c)
        if r > 47:
            return 0.0, 0.0, 0.0
        return cover(r - 46), -0.15 * (1 - (r / 46) ** 2), 0.0

    relief(img, (c - 48, c - 48, c + 48, c + 48), field, ENAMEL, depth=6, gain=1.0, spec=0.25, gloss=10,
           tone=lambda x, y: 0.08 * clamp(1 - math.hypot(x - c + 12, y - c + 14) / 50) - 0.05)
    relief(img, (c - 56, c - 56, c + 56, c + 56), rim, GOLD, depth=6, spec=0.6, gloss=22)
    lion_shadow(img, c, c, 38, (1.5, 2.2), 1.8, 0.55)
    lion_relief(img, c, c, 38)
    return img.save("crest.png")


def enamel_plaque(w, h, name, radius, field, edge_w, edge_mat=GOLD, glow=0.0, double=False, tone_shift=0.0):
    """A plaque: rounded, a raised gold edge round a field of enamel (or stone), lit from the top left; glow lights its
    field from inside (a chosen tab)."""
    img = Image(w, h)
    m = 1.0
    hw, hh = w / 2 - m, h / 2 - m
    cx, cy = w / 2, h / 2
    grain = Noise(71, 32, 8)

    def edge(x, y):
        d = sd_box(x, y, cx, cy, hw, hh, radius)
        if d > 0.5 or d < -edge_w - 0.5:
            return 0.0, 0.0, 0.0
        t = clamp(-d / edge_w)
        hgt = 0.45 * math.sin(t * math.pi)
        c = cover(d) * clamp(edge_w + 0.5 + d)
        return c, hgt, 0.0

    def inner(x, y):
        d = sd_box(x, y, cx, cy, hw - edge_w + 0.5, hh - edge_w + 0.5, max(1.0, radius - edge_w))
        return cover(d), 0.3 - 0.12 * smoothstep(0, 6, -d), 0.0

    def tone(x, y):
        t = tone_shift - 0.12 * (y - cy) / hh + 0.02 * grain.fbm(x / 6, y / 4, 2)
        if glow:
            t += glow * math.exp(-((y - (cy - hh * 0.4)) / (hh * 0.8)) ** 2)
        return t

    relief(img, (0, 0, w, h), inner, field, depth=2, gain=1.0, spec=0.2 if field not in (STONE, DARK_STONE) else 0.05, gloss=8,
           tone=tone)
    if double:
        # A fine gold line inside the edge.
        def line(x, y):
            d = sd_box(x, y, cx, cy, hw - edge_w - 3, hh - edge_w - 3, max(1.0, radius - edge_w - 3))
            return clamp(1.2 - abs(d)), 0.3, 0.0
        relief(img, (0, 0, w, h), line, edge_mat, depth=1, spec=0.4)
    relief(img, (0, 0, w, h), edge, edge_mat, depth=3, spec=0.6, gloss=18)
    return img.save(name)


def tabs():
    enamel_plaque(256, 64, "tab.png", 10, ENAMEL, 4.5, tone_shift=-0.08)
    enamel_plaque(256, 64, "tab_selected.png", 10, ENAMEL, 6, glow=0.22, double=True, tone_shift=0.04)


def buttons():
    enamel_plaque(128, 32, "button.png", 6, ENAMEL, 3, tone_shift=0.0)
    enamel_plaque(128, 32, "button_stone.png", 6, DARK_STONE, 3, tone_shift=0.05)
    enamel_plaque(128, 32, "button_crimson.png", 6, CRIMSON, 3, tone_shift=0.0)


# A mote of Holy Light, 64 x 64, white (its shape in the alpha; the theme tints it): a bright point, four long rays and
# four short ones, a soft halo. Nothing reaches its edges.
def mote():
    s = 64
    img = Image(s, s)
    c = s / 2
    for y in range(s):
        for x in range(s):
            u, v = (x + 0.5 - c) / c, (y + 0.5 - c) / c
            r = math.hypot(u, v)
            a = 0.0
            a += math.exp(-(r / 0.09) ** 2)
            a += 0.35 * math.exp(-(r / 0.3) ** 2)
            a += 0.9 * math.exp(-(v / 0.035) ** 2) * (1 - smoothstep(0.0, 0.92, abs(u))) ** 2
            a += 0.9 * math.exp(-(u / 0.035) ** 2) * (1 - smoothstep(0.0, 0.92, abs(v))) ** 2
            d1, d2 = (u + v) / math.sqrt(2), (u - v) / math.sqrt(2)
            a += 0.4 * math.exp(-(d1 / 0.03) ** 2) * (1 - smoothstep(0.0, 0.5, abs(d2))) ** 2
            a += 0.4 * math.exp(-(d2 / 0.03) ** 2) * (1 - smoothstep(0.0, 0.5, abs(d1))) ** 2
            a *= 1 - smoothstep(0.85, 1.0, r)
            img.over(y * s + x, (1, 1, 1), clamp(a))
    return img.save("mote.png")


# A soft round glow, 128 x 128, white (its shape in the alpha; tinted, added): the Holy Light breathing round the crest.
# Its own, since an addon's ornaments draw its own art. It fades to nothing well before its edges.
def glow():
    s = 128
    img = Image(s, s)
    c = s / 2
    for y in range(s):
        for x in range(s):
            r = math.hypot(x + 0.5 - c, y + 0.5 - c) / c
            a = (math.exp(-(r / 0.42) ** 2) * 0.85 + 0.15 * math.exp(-(r / 0.16) ** 2)) * (1 - smoothstep(0.82, 0.98, r))
            img.over(y * s + x, (1, 1, 1), clamp(a))
    return img.save("glow.png")


# --- The open: the herald's banner ----------------------------------------------------------------------------------

# The banner, 256 x 512, in its own colours: royal-blue cloth with a weave and soft folds, a sleeve at the top for its rod,
# a gold border following its edge, a gold lion's face (its middle at BANNER_LION, where the flare starts), three gilded
# roses, a swallowtail hem with a gold fringe hanging from it. Transparent outside the cloth and fringe.
BANNER_W, BANNER_H = 256, 512
BANNER_LION = (128, 196)
BANNER_TAIL_Y, BANNER_NOTCH_Y = 470, 398


def banner_shape():
    return [(1, 0), (255, 0), (255, BANNER_TAIL_Y), (128, BANNER_NOTCH_Y), (1, BANNER_TAIL_Y)]


def banner():
    w, h = BANNER_W, BANNER_H
    img = Image(w, h)
    weave = Noise(81, 128, 256)
    folds = Noise(82, 8, 8)
    pts = banner_shape()
    lx, ly = BANNER_LION

    def cloth_tone(x, y):
        # Folds hanging down it, a weave, light from the top left.
        f = 0.09 * math.sin(x / 256 * 2 * math.pi * 3 + 0.6 + 0.3 * folds.fbm(x / 64, y / 64, 2)) + 0.05 * folds.fbm(x / 32, y / 96, 2)
        wv = 0.03 * (math.sin(x * 2.1) * math.sin(y * 2.1)) + 0.03 * weave.fbm(x / 2, y / 2, 2)
        light = -0.1 * (x / w) - 0.12 * (y / h)
        return f + wv + light

    def cloth(x, y):
        d = sd_poly(x, y, pts)
        return cover(d), 0.4, 0.0

    relief(img, (0, 0, w, h), cloth, ENAMEL, depth=1, gain=1.0, spec=0.05, tone=cloth_tone)
    # The sleeve at the top: a deeper fold, stitched in gold.
    for y in range(0, 30):
        for x in range(w):
            i = y * w + x
            yc = y + 0.5
            k = 0.35 * (1 - smoothstep(0, 24, yc)) + 0.25 * math.exp(-((yc - 26) / 2.0) ** 2)
            img.darken(i, k)
    for x in range(4, w - 4):
        if (x // 5) % 2 == 0:
            for y in (31,):
                img.over(y * w + x, ramp(GOLD, 0.7), 0.85)

    # The gold border along the edge, a fine line inside it.
    def border(x, y):
        d = sd_poly(x, y, pts)
        if d > -8 or d < -22:
            return 0.0, 0.0, 0.0
        if y < 30:
            return 0.0, 0.0, 0.0
        band = clamp(-d - 11.5) * clamp(18.5 + d)
        line = clamp(1.1 - abs(d + 21.5))
        hh = 0.45 * math.sin(clamp((-d - 11.5) / 7) * math.pi) if band > 0 else 0.25
        return max(band, line), hh, 0.0

    relief(img, (0, 0, w, h), border, GOLD, depth=2.5, spec=0.55, gloss=18,
           tone=lambda x, y: -0.05 * (y / h))
    # Gold stitched lines across the top of the field, under the sleeve.
    # The lion, its shadow on the cloth, and a faint glow of light round it.
    for y in range(int(ly - 110), int(ly + 110)):
        for x in range(w):
            r = math.hypot(x + 0.5 - lx, y + 0.5 - ly)
            g = 0.18 * math.exp(-(r / 70) ** 2)
            if g > 0.01 and img.a[y * w + x] > 0:
                img.over(y * w + x, (0.35, 0.5, 0.85), g)
    lion_shadow(img, lx, ly, 84, (3, 4.5), 3.5, 0.55)
    lion_relief(img, lx, ly, 84, spec=0.55, gloss=22, gain=1.25)
    # Three gilded roses under it.
    for rx, ry, rr in ((76, 322, 15), (180, 322, 15), (128, 350, 17)):
        shadow(img, (rx - rr, ry - rr, rx + rr, ry + rr), lambda x, y, rx=rx, ry=ry, rr=rr: cover(sd_circle(x, y, rx, ry, rr * 0.9)),
               (1.5, 2.2), 1.6, 0.5)
        rose(img, rx, ry, rr)
    # The fringe: gold threads hanging from the swallowtail's edges, knotted in tassels.
    hem = [((1, BANNER_TAIL_Y), (128, BANNER_NOTCH_Y)), ((128, BANNER_NOTCH_Y), (255, BANNER_TAIL_Y))]
    rng = random.Random(83)
    strands = []
    for (ax, ay), (bx, by) in hem:
        n = int(abs(bx - ax) / 3.2)
        for k in range(n + 1):
            t = k / n
            sx = lerp(ax, bx, t)
            sy = lerp(ay, by, t)
            length = 26 + rng.uniform(-2.5, 2.5)
            strands.append((sx, sy - 2, length, rng.uniform(-0.12, 0.12)))

    def fringe(x, y):
        best_c, best_h = 0.0, 0.0
        for sx, sy, length, lean in strands:
            if abs(x - sx) > 6 or y < sy or y > sy + length + 1:
                continue
            t = (y - sy) / length
            px = sx + lean * (y - sy) + 0.6 * math.sin(t * 5 + sx)
            d = abs(x - px) - 0.9
            c = cover(d) * clamp(sy + length + 0.5 - y)
            if c > best_c:
                best_c = c
                best_h = 0.3 + 0.15 * math.cos((x - px) / 1.0) - 0.2 * t
        # A knotted heading along the hem.
        return best_c, best_h, 0.0

    shadow(img, (0, BANNER_NOTCH_Y - 4, w, h), lambda x, y: fringe(x, y)[0], (1.5, 2), 1.2, 0.35)
    relief(img, (0, BANNER_NOTCH_Y - 4, w, h), fringe, GOLD, depth=2, spec=0.5, gloss=12)

    def heading(x, y):
        best = float("inf")
        for (ax, ay), (bx, by) in hem:
            best = min(best, sd_segment(x, y, ax, ay - 1, bx, by - 1))
        bead = 0.5 + 0.5 * math.cos(x * 1.4)
        return cover(best - 2.6), 0.3 + 0.15 * bead, 0.0

    relief(img, (0, BANNER_NOTCH_Y - 6, w, BANNER_TAIL_Y + 6), heading, GOLD, depth=3, spec=0.6)
    return img.save("banner.png")


# The banner still rolled, 256 x 64, drawn across the banner's width at the line it unrolls from, Roll.Height tall. The
# engine scrolls it down its height as the roll turns (its texture coordinates past 0..1, wrapped: NextHerald), so it is the
# roll's surface laid flat and it repeats down: the blue cloth's weave, the edge of a wound layer every 32 rows (a dark lip
# and the light catching the layer over it), the border's gold where it lies at each end, the ends darkened as a roll's
# round ends are. No light across it: that would turn with it.
def banner_roll():
    w, h = 256, 64
    img = Image(w, h)
    weave = Noise(91, 64, 32)
    period = 32

    def roll(x, y):
        if x < 1 or x > w - 1:
            return 0.0, 0.0, 0.0
        c = clamp(x - 0.5) * clamp(w - 0.5 - x)
        local = ((y + period / 2) % period) / period
        # Each wound layer rises from its lip, over the one under it.
        hh = 0.3 + 0.25 * local - 0.25 * smoothstep(0.9, 1.0, local)
        return c, hh, 0.55 * smoothstep(0.88, 1.0, local)

    def tone(x, y):
        end = min(x, w - x)
        return 0.035 * weave.fbm(x / 2, y / 2, 2) + 0.025 * math.sin(x * 2.1) * math.sin(y * 2 * math.pi * 8 / h)             - 0.25 * (1 - smoothstep(0, 10, end)) - 0.03

    relief(img, (0, 0, w, h), roll, ENAMEL, depth=3, gain=1.0, spec=0.15, gloss=8, tone=tone)
    for gx in ((12.5, 19.5), (236.5, 243.5)):
        def stripe(x, y, gx=gx):
            if x < gx[0] - 0.5 or x > gx[1] + 0.5:
                return 0.0, 0.0, 0.0
            local = ((y + period / 2) % period) / period
            return clamp(x - gx[0] + 0.5) * clamp(gx[1] + 0.5 - x), 0.3 + 0.25 * local - 0.25 * smoothstep(0.9, 1.0, local),                 0.5 * smoothstep(0.88, 1.0, local)
        relief(img, (gx[0] - 1, 0, gx[1] + 1, h), stripe, GOLD, depth=3, spec=0.5, gloss=16)
    return img.save("banner_roll.png")


# The rod the banner hangs from, 512 x 32, drawn the banner's width plus its overhang either side: a gold rod (rows 11 to
# 21), a collar near each end, a ball finial at each end.
def banner_rod():
    w, h = 512, 32
    img = Image(w, h)
    cy = 16

    def shape(x, y):
        d = sd_box(x, y, w / 2, cy, w / 2 - 22, 5, 2)
        for ex in (16, w - 16):
            d = min(d, sd_circle(x, y, ex, cy, 9.5))
        for ex in (30, w - 30):
            d = min(d, sd_box(x, y, ex, cy, 4, 7.5, 2))
        return d

    shadow(img, (0, 0, w, h), lambda x, y: cover(shape(x, y)), (1.2, 2.0), 1.4, 0.5)

    def rod(x, y):
        d = shape(x, y)
        hh = 0.0
        for ex in (16, w - 16):
            dd = math.hypot(x - ex, y - cy)
            if dd < 9.5:
                hh = max(hh, 0.8 * math.sqrt(max(0.0, 1 - (dd / 9.5) ** 2)))
        for ex in (30, w - 30):
            if abs(x - ex) < 4.5 and abs(y - cy) < 8:
                hh = max(hh, 0.6 * math.sqrt(max(0.0, 1 - ((y - cy) / 8) ** 2)))
        if hh == 0.0:
            v = clamp((y - cy) / 5, -1, 1)
            hh = 0.5 * math.sqrt(max(0.0, 1 - v * v))
        return cover(d), hh, 0.0

    relief(img, (0, 0, w, h), rod, GOLD, depth=3.5, spec=0.75, gloss=26)
    return img.save("banner_rod.png")


# A ring of light, 256 x 256, white (tinted, added): a bright thin ring at radius 96, a soft glow either side, faint light
# inside. Nothing reaches its edges.
def ring():
    s = 256
    img = Image(s, s)
    c = s / 2
    for y in range(s):
        for x in range(s):
            r = math.hypot(x + 0.5 - c, y + 0.5 - c)
            a = math.exp(-((r - 96) / 3.0) ** 2) + 0.45 * math.exp(-((r - 96) / 10.0) ** 2)
            a += 0.08 * (1 - smoothstep(0, 96, r))
            a *= 1 - smoothstep(118, 127, r)
            img.over(y * s + x, (1, 1, 1), clamp(a))
    return img.save("ring.png")


# A ray of light, 64 x 256, white (tinted, added): its root at the bottom middle, widening and fading toward the top, a
# bright core along it. Turned about its root, rays fan out from the lion.
def ray():
    w, h = 64, 256
    img = Image(w, h)
    for y in range(h):
        t = 1 - (y + 0.5) / h  # 0 at the root, 1 at the tip
        for x in range(w):
            u = x + 0.5 - w / 2
            sigma = 1.8 + 12 * t
            a = math.exp(-(u / sigma) ** 2) * (1 - t) ** 1.3 + 0.8 * math.exp(-(u / (0.8 + 2 * t)) ** 2) * (1 - t) ** 2.2
            a *= smoothstep(0.0, 0.03, t) * (1 - smoothstep(26, 31.5, abs(u)))
            img.over(y * w + x, (1, 1, 1), clamp(a))
    return img.save("ray.png")


# --- The close: the gate falls --------------------------------------------------------------------------------------

# The drawbridge, 256 x 512, opaque, in its own colours: six oak planks with their grain, gaps and worn edges, three iron
# bands riveted across them, iron straps down its sides, a ring at each top corner for its chains, hinge knuckles at its
# foot.
def drawbridge():
    w, h = 256, 512
    img = Image(w, h, (0.2, 0.12, 0.06, 1.0))
    grain = Noise(101, 16, 256)
    knots = Noise(102, 8, 16)
    planks = 6
    pw = (w - 16) / planks
    rng = random.Random(103)
    tones = [rng.uniform(-0.07, 0.07) for _ in range(planks)]

    def wood(x, y):
        if x < 8 or x > w - 8:
            return 0.0, 0.0, 0.0
        k = int((x - 8) // pw)
        k = min(k, planks - 1)
        lx = (x - 8) - k * pw
        edge = min(lx, pw - lx)
        hh = 0.5 * smoothstep(0, 3.5, edge)
        return 1.0, hh, 0.9 * smoothstep(1.4, 0.2, edge)

    def wood_tone(x, y):
        k = min(int(max(0.0, x - 8) // pw), planks - 1)
        g = grain.fbm(x / 1.5 + k * 13, y / 24, 3)
        streak = 0.08 * math.sin(x * 1.3 + 6 * g + k)
        knot = knots.at(x / 18 + k * 3, y / 40)
        return tones[k] + 0.12 * g + streak - 0.08 * smoothstep(0.6, 0.9, knot) + 0.04 * (1 - y / h) - 0.06 * (x / w)

    relief(img, (0, 0, w, h), wood, TIMBER, depth=2, gain=1.0, spec=0.05, tone=wood_tone)
    # Iron straps down each side.
    for sx in (4, w - 4):
        relief(img, (sx - 5, 0, sx + 5, h),
               lambda x, y, sx=sx: (clamp(4.5 - abs(x - sx)), 0.4 * math.cos(clamp((x - sx) / 4.5, -1, 1) * math.pi / 2), 0.0),
               IRON, depth=3, spec=0.3)
    # Bands across, riveted at each plank.
    for by in (64, 256, 448):
        shadow(img, (0, by - 14, w, by + 14), lambda x, y, by=by: clamp(13.5 - abs(y - by)), (1, 3), 2.5, 0.55)
        rust = Noise(by, 32, 4)

        def band(x, y, by=by):
            if abs(y - by) > 13.5:
                return 0.0, 0.0, 0.0
            hh = 0.45 * math.cos((y - by) / 13.5 * math.pi / 2) ** 0.5
            for k in range(planks):
                rx = 8 + pw * (k + 0.5)
                for ry in (by - 6, by + 6):
                    dd = math.hypot(x - rx, y - ry)
                    if dd < 3.2:
                        hh = max(hh, 0.45 + 0.35 * math.sqrt(1 - (dd / 3.2) ** 2))
            return clamp(13.5 - abs(y - by)), hh, 0.0

        relief(img, (0, by - 15, w, by + 15), band, IRON, depth=3, gain=1.1, spec=0.35, gloss=14,
               tone=lambda x, y, rust=rust: 0.06 * rust.fbm(x / 6, y / 3, 2))
    # A ring at each top corner, on a plate.
    for rx in (44, w - 44):
        ry = 30
        relief(img, (rx - 10, ry - 22, rx + 10, ry - 4),
               lambda x, y, rx=rx, ry=ry: (cover(sd_box(x, y, rx, ry - 13, 8, 8, 2)), 0.4, 0.0), IRON, depth=2, spec=0.3)
        shadow(img, (rx - 18, ry - 18, rx + 18, ry + 18),
               lambda x, y, rx=rx, ry=ry: cover(abs(math.hypot(x - rx, y - ry - 6) - 13) - 3.2), (2, 3), 2, 0.6)

        def chain_ring(x, y, rx=rx, ry=ry):
            d = abs(math.hypot(x - rx, y - ry - 6) - 13) - 3.2
            return cover(d), 0.5 * math.sqrt(clamp(-d / 3.2)), 0.0

        relief(img, (rx - 18, ry - 12, rx + 18, ry + 24), chain_ring, IRON, depth=4, spec=0.5, gloss=18)
    # Hinge knuckles along its foot.
    for hx in (56, w - 56):
        relief(img, (hx - 26, h - 16, hx + 26, h),
               lambda x, y, hx=hx: (cover(sd_box(x, y, hx, h - 8, 24, 6.5, 3)),
                                    0.5 * math.cos(clamp((y - (h - 8)) / 6.5, -1, 1) * math.pi / 2), 0.0),
               IRON, depth=3, spec=0.4)
    return img.save("drawbridge.png")


# The portcullis, 256 x 512, in its own colours, transparent between its bars: a heavy top rail, eight iron uprights
# crossed by six rails, riveted where they cross, the uprights running on below the last rail into spikes capped in gold.
PORT_X = [16 + 32 * k for k in range(8)]
PORT_Y = [86, 160, 234, 308, 382, 446]
PORT_SPIKE_TOP, PORT_TIP = 466, 504


def portcullis():
    w, h = 256, 512
    img = Image(w, h)
    bar = 5.0
    rail = 5.0

    def upright(x, y):
        best_c, best_h = 0.0, 0.0
        for px in PORT_X:
            if abs(x - px) > bar + 1:
                continue
            if y <= PORT_SPIKE_TOP:
                c = clamp(bar + 0.5 - abs(x - px))
                u = clamp((x - px) / bar, -1, 1)
                hh = 0.5 * math.sqrt(max(0.0, 1 - u * u))
            else:
                t = (y - PORT_SPIKE_TOP) / (PORT_TIP - PORT_SPIKE_TOP)
                if t > 1:
                    continue
                half = bar * (1 - t) + 0.4
                c = clamp(half + 0.5 - abs(x - px))
                u = clamp((x - px) / half, -1, 1)
                hh = 0.5 * math.sqrt(max(0.0, 1 - u * u)) + 0.1 * (1 - t)
            if c > best_c:
                best_c, best_h = c, hh
        return best_c, best_h, 0.0

    def rails(x, y):
        best_c, best_h, best_k = 0.0, 0.0, 0.0
        if 2 <= x <= w - 2:
            for py in PORT_Y:
                if abs(y - py) > rail + 1:
                    continue
                c = clamp(rail + 0.5 - abs(y - py)) * clamp(x - 1.5) * clamp(w - 1.5 - x)
                v = clamp((y - py) / rail, -1, 1)
                hh = 0.5 * math.sqrt(max(0.0, 1 - v * v))
                for px in PORT_X:
                    dd = math.hypot(x - px, y - py)
                    if dd < 4:
                        hh = max(hh, 0.55 + 0.35 * math.sqrt(1 - (dd / 4) ** 2))
                if c > best_c:
                    best_c, best_h = c, hh
        # The top rail, deep and heavy, bolted.
        if y < 44:
            c = clamp(43.5 - y) * clamp(y - 3.5) * clamp(x - 1.5) * clamp(w - 1.5 - x)
            t = (y - 4) / 40
            hh = 0.5 + 0.2 * math.sin(clamp(t) * math.pi) - 0.2 * smoothstep(0.85, 1.0, t)
            for k in range(9):
                bx = 12 + k * 29
                for byy in (16, 32):
                    dd = math.hypot(x - bx, y - byy)
                    if dd < 3.5:
                        hh = max(hh, 0.7 + 0.25 * math.sqrt(1 - (dd / 3.5) ** 2))
            if c > best_c:
                best_c, best_h = c, hh
        return best_c, best_h, best_k

    # Shadows: the rails' on the uprights behind them (and the uprights' on nothing: the gaps are open).
    relief(img, (0, 40, w, h), upright, IRON, depth=3, gain=1.1, spec=0.4, gloss=16,
           tone=lambda x, y: -0.06 * (y / h))
    for i in range(w * h):
        if img.a[i] <= 0:
            continue
        y = i // w + 0.5
        for py in PORT_Y:
            dy = y - (py + rail)
            if 0 < dy < 7:
                img.darken(i, 0.5 * (1 - dy / 7))
    relief(img, (0, 0, w, h), rails, IRON, depth=3, gain=1.1, spec=0.4, gloss=16)

    # The spikes' gold caps.
    def caps(x, y):
        best_c, best_h = 0.0, 0.0
        cap_top = PORT_SPIKE_TOP + 12
        for px in PORT_X:
            if y < cap_top or y > PORT_TIP + 1 or abs(x - px) > bar + 2:
                continue
            t = (y - PORT_SPIKE_TOP) / (PORT_TIP - PORT_SPIKE_TOP)
            half = bar * (1 - t) + 0.4 + (1.2 if y < cap_top + 3 else 0.0)
            c = clamp(half + 0.5 - abs(x - px)) * clamp(PORT_TIP + 0.5 - y)
            u = clamp((x - px) / half, -1, 1)
            hh = 0.5 * math.sqrt(max(0.0, 1 - u * u)) + (0.2 if y < cap_top + 3 else 0.0)
            if c > best_c:
                best_c, best_h = c, hh
        return best_c, best_h, 0.0

    relief(img, (0, PORT_SPIKE_TOP, w, h), caps, GOLD, depth=3, spec=0.7, gloss=20)
    return img.save("portcullis.png")


# A puff of dust, 64 x 64, in stone dust's own colour: soft, uneven, lighter on top, fading to nothing well before its
# edges.
def dust():
    s = 64
    img = Image(s, s)
    n = Noise(111, 8, 8)
    c = s / 2
    for y in range(s):
        for x in range(s):
            u, v = (x + 0.5 - c) / c, (y + 0.5 - c) / c
            r = math.hypot(u, v)
            cloud = 0.5 + 0.5 * n.fbm(x / 8, y / 8, 3)
            a = (1 - smoothstep(0.25, 0.92, r + 0.25 * (cloud - 0.5))) * (0.55 + 0.45 * cloud)
            col = mix((0.62, 0.58, 0.52), (0.88, 0.85, 0.79), clamp(0.5 - v * 0.5 + 0.2 * (cloud - 0.5)))
            img.over(y * s + x, col, clamp(a) * (1 - smoothstep(0.9, 1.0, r)))
    return img.save("dust.png")


# --- Checks ---------------------------------------------------------------------------------------------------------

def read_back(name):
    """The alpha and luminance of a file this wrote, as rows (straight from its scanlines, filter 0)."""
    with open(os.path.join(OUT, name), "rb") as f:
        data = f.read()
    w, h = struct.unpack(">II", data[16:24])
    pos, idat = 8, b""
    while pos < len(data):
        n = struct.unpack(">I", data[pos:pos + 4])[0]
        kind = data[pos + 4:pos + 8]
        if kind == b"IDAT":
            idat += data[pos + 8:pos + 8 + n]
        pos += 12 + n
    raw = zlib.decompress(idat)
    rows = []
    stride = w * 4 + 1
    for y in range(h):
        line = raw[y * stride + 1:(y + 1) * stride]
        rows.append([(line[x * 4] * 0.3 + line[x * 4 + 1] * 0.59 + line[x * 4 + 2] * 0.11, line[x * 4 + 3]) for x in range(w)])
    return w, h, rows


def check_seam(name, across):
    """A tiled file's last row (or column) must run on into its first no more sharply than its rows do into each other."""
    w, h, rows = read_back(name)
    if across:
        cols = [[rows[y][x] for y in range(h)] for x in range(w)]
        lines = cols
    else:
        lines = rows

    def diff(a, b):
        return sum(abs(p[0] - q[0]) + abs(p[1] - q[1]) for p, q in zip(a, b)) / len(a)

    inner = sum(diff(lines[i], lines[i + 1]) for i in range(len(lines) - 1)) / (len(lines) - 1)
    worst = max(diff(lines[i], lines[i + 1]) for i in range(len(lines) - 1))
    seam = diff(lines[-1], lines[0])
    ok = seam <= max(worst, inner * 3)
    print("  seam %-16s %s: seam %.2f, rows %.2f on average, %.2f at most%s" % (
        name, "across" if across else "down", seam, inner, worst, "" if ok else "  <-- FAILS"))
    return ok


def check_edges(name, open_sides=(), limit=10):
    """Nothing may reach an edge it should not: its outermost rows and columns all but clear (alpha out of 255)."""
    w, h, rows = read_back(name)
    sides = {"top": [p[1] for p in rows[0]], "bottom": [p[1] for p in rows[-1]],
             "left": [rows[y][0][1] for y in range(h)], "right": [rows[y][-1][1] for y in range(h)]}
    ok = True
    for side, vals in sides.items():
        if side in open_sides:
            continue
        if max(vals) > limit:
            print("  edge %-16s reaches its %s edge (alpha %d)  <-- FAILS" % (name, side, max(vals)))
            ok = False
    return ok


def check():
    ok = True
    ok &= check_seam("body.png", across=False)
    ok &= check_seam("body.png", across=True)
    ok &= check_seam("strip.png", across=False)
    ok &= check_seam("battlement.png", across=True)
    ok &= check_seam("course.png", across=True)
    ok &= check_edges("strip.png", ("top", "bottom"))
    ok &= check_edges("battlement.png", ("left", "right", "bottom"))
    ok &= check_edges("course.png", ("left", "right", "top", "bottom"))
    ok &= check_seam("banner_roll.png", across=False)
    ok &= check_edges("banner_roll.png", ("top", "bottom"))
    for name in ("crest.png", "tower.png", "tower_foot.png", "mote.png", "glow.png", "ring.png", "dust.png",
                 "banner_rod.png"):
        ok &= check_edges(name)
    ok &= check_edges("ray.png", ("bottom",))
    ok &= check_edges("banner.png", ("top", "left", "right"))
    for name in ("tab.png", "tab_selected.png", "button.png", "button_stone.png", "button_crimson.png"):
        ok &= check_edges(name, ("top", "bottom", "left", "right"))
    return ok


MAKERS = [body, strip, battlement, course, tower_top, tower_foot, crest, tabs, buttons, mote, glow, banner, banner_roll,
          banner_rod, ring, ray, drawbridge, portcullis, dust]


def main():
    os.makedirs(OUT, exist_ok=True)
    only = set(sys.argv[1:])
    for make in MAKERS:
        if only and make.__name__ not in only:
            continue
        print("--", make.__name__)
        make()
    if not only:
        if not check():
            sys.exit("checks failed")
        print("checks passed")


if __name__ == "__main__":
    main()
