#!/usr/bin/env python3
# Makes the Races - Highmountain theme's art (a BetterBags Next theme): Thunder Totem at dawn in spring, weathered carved
# cedar, pale inscribed antler bone, drogbar slate, river-turquoise inlay, snow on the peaks; earth, river and sky; and the
# avalanche engine's art (the moose antler that grows into the window's frame: its beam, tip, burr, tines, palm and runes;
# the avalanche that buries it: snow billows, powder, slate boulders, the drift). See themes/next/Highmountain.lua for the
# research and what is this theme's own, and the "canvas geometry" blocks below for the numbers the engine reads from the
# theme's data. Lit from the top left, supersampled. Every random source is seeded: runs are byte-identical. Standard
# library only; the shared helpers (PNG, noise, height-field shading, checks) are tools/next_nightborne.py's, copied.
# Run from the addon's root:
#   python3 tools/next_highmountain.py                (everything, then the checks)
#   python3 tools/next_highmountain.py beam tip       (only those)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "Highmountain")

# The light: from the top left and in front (y down, as the files are).
LIGHT = (-0.55, -0.62, 0.56)
_ln = math.sqrt(sum(c * c for c in LIGHT))
LIGHT = tuple(c / _ln for c in LIGHT)
HALF = (LIGHT[0], LIGHT[1], LIGHT[2] + 1.0)
_hn = math.sqrt(sum(c * c for c in HALF))
HALF = tuple(c / _hn for c in HALF)
TAU = 2 * math.pi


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


def read_rgba(name):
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
    stride = w * 4 + 1
    px = []
    for y in range(h):
        line = raw[y * stride + 1:(y + 1) * stride]
        px += [tuple(line[x * 4:x * 4 + 4]) for x in range(w)]
    return w, h, px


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


def scale3(c, k):
    return (c[0] * k, c[1] * k, c[2] * k)


def cover(d, soft=1.0):
    """Coverage of a pixel by a shape whose signed distance (pixels) at its middle is d."""
    return clamp(0.5 - d / soft)


def sd_box(x, y, cx, cy, hw, hh, r=0.0):
    qx, qy = abs(x - cx) - hw + r, abs(y - cy) - hh + r
    return math.hypot(max(qx, 0), max(qy, 0)) + min(max(qx, qy), 0) - r


def sd_segment(x, y, ax, ay, bx, by):
    px, py, dx, dy = x - ax, y - ay, bx - ax, by - ay
    ll = dx * dx + dy * dy
    t = clamp((px * dx + py * dy) / ll) if ll > 1e-12 else 0.0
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


def sd_ellipse(x, y, cx, cy, rx, ry):
    """An ellipse's distance, near enough for coverage and bevels (exact on its axes)."""
    px, py = (x - cx) / rx, (y - cy) / ry
    k0 = math.hypot(px, py)
    k1 = math.hypot(px / rx, py / ry)
    return k0 * (k0 - 1) / k1 if k1 > 1e-9 else -min(rx, ry)


def sd_ell_rot(x, y, cx, cy, rx, ry, ang=0.0):
    c, s = math.cos(math.radians(ang)), math.sin(math.radians(ang))
    dx, dy = x - cx, y - cy
    return sd_ellipse(dx * c + dy * s + cx, -dx * s + dy * c + cy, cx, cy, rx, ry)


def smin(a, b, k):
    h = clamp(0.5 + 0.5 * (b - a) / k)
    return b + (a - b) * h - k * h * (1 - h)


def smax(a, b, k):
    return -smin(-a, -b, k)


def bezier(p0, p1, p2, p3, n=24):
    out = []
    for i in range(n + 1):
        t = i / n
        u = 1 - t
        out.append((u * u * u * p0[0] + 3 * u * u * t * p1[0] + 3 * u * t * t * p2[0] + t * t * t * p3[0],
                    u * u * u * p0[1] + 3 * u * u * t * p1[1] + 3 * u * t * t * p2[1] + t * t * t * p3[1]))
    return out


def lum(c):
    return 0.3 * c[0] + 0.59 * c[1] + 0.11 * c[2]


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
        """Octaves at double the frequency each; repeats over the base period (offsets are whole cells)."""
        total, amp, norm, f = 0.0, 1.0, 0.0, 1
        for o in range(octaves):
            total += amp * self.at(x * f + o * 7, y * f + o * 13)
            norm += amp
            amp *= 0.5
            f *= 2
        return total / norm


class Lines:
    """Thin strokes (polylines): the distance to the nearest, bucketed on an 8-pixel grid."""
    CELL = 8

    def __init__(self, margin=8.0):
        self.segs = []
        self.margin = margin

    def add(self, pts, shift=(0.0, 0.0)):
        sx, sy = shift
        for i in range(1, len(pts)):
            self.segs.append((pts[i - 1][0] + sx, pts[i - 1][1] + sy, pts[i][0] + sx, pts[i][1] + sy))

    def add_tiled(self, pts, px=None, py=None):
        for sx in ((-px, 0, px) if px else (0,)):
            for sy in ((-py, 0, py) if py else (0,)):
                self.add(pts, (sx, sy))

    def build(self, w, h):
        C, m = self.CELL, self.margin
        self.ox, self.oy = -16, -16
        self.gw, self.gh = (w + 32) // C + 1, (h + 32) // C + 1
        self.grid = [[] for _ in range(self.gw * self.gh)]
        for s in self.segs:
            x0, x1 = min(s[0], s[2]) - m - self.ox, max(s[0], s[2]) + m - self.ox
            y0, y1 = min(s[1], s[3]) - m - self.oy, max(s[1], s[3]) + m - self.oy
            for j in range(max(0, int(y0 // C)), min(self.gh - 1, int(y1 // C)) + 1):
                for i in range(max(0, int(x0 // C)), min(self.gw - 1, int(x1 // C)) + 1):
                    self.grid[j * self.gw + i].append(s)
        return self

    def dist(self, x, y):
        C = self.CELL
        i, j = int((x - self.ox) // C), int((y - self.oy) // C)
        if i < 0 or j < 0 or i >= self.gw or j >= self.gh:
            return 99.0
        d = 99.0
        for ax, ay, bx, by in self.grid[j * self.gw + i]:
            dx, dy = bx - ax, by - ay
            ll = dx * dx + dy * dy
            t = clamp(((x - ax) * dx + (y - ay) * dy) / ll) if ll > 1e-9 else 0.0
            e = math.hypot(x - ax - dx * t, y - ay - dy * t)
            if e < d:
                d = e
        return d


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
        k = 1 - clamp(amount)
        self.r[i] *= k
        self.g[i] *= k
        self.b[i] *= k

    def lighten(self, i, col, amount):
        t = clamp(amount)
        self.r[i] += (col[0] - self.r[i]) * t
        self.g[i] += (col[1] - self.g[i]) * t
        self.b[i] += (col[2] - self.b[i]) * t

    def save(self, name):
        assert self.w & (self.w - 1) == 0 and self.h & (self.h - 1) == 0, name + " is not a power of two"
        write_png(os.path.join(OUT, name), self.w, self.h, (self.r, self.g, self.b, self.a))
        print("  wrote", name, self.w, "x", self.h)
        return self


def white(w, h):
    return Image(w, h, (1.0, 1.0, 1.0, 0.0))


def down(img, k):
    """The image at 1 / k its size, each pixel the alpha-weighted mean of k x k."""
    w, h = img.w // k, img.h // k
    out = Image(w, h)
    kk = k * k
    for y in range(h):
        for x in range(w):
            r = g = b = a = 0.0
            for j in range(k):
                base = (y * k + j) * img.w + x * k
                for i in range(k):
                    n = base + i
                    al = img.a[n]
                    if al > 0:
                        r += img.r[n] * al
                        g += img.g[n] * al
                        b += img.b[n] * al
                        a += al
            if a > 0:
                n = y * w + x
                out.r[n], out.g[n], out.b[n], out.a[n] = r / a, g / a, b / a, a / kk
    return out


def shade_surface(img, w, h, sample, depth=1.0, gain=1.15, spec=0.35, gloss=26, soft=1.0):
    """One coverage mask, lit: sample(x, y) -> (distance, height, colour, shine). The height's slope turns the surface
    toward or away from the light; the colour is the surface's at flat ground."""
    W, H = w + 2, h + 2
    D = [99.0] * (W * H)
    Z = [0.0] * (W * H)
    C = [None] * (W * H)
    SH = [0.0] * (W * H)
    for j in range(H):
        for i in range(W):
            d, z, c, s = sample(i - 1 + 0.5, j - 1 + 0.5)
            n = j * W + i
            D[n], Z[n], C[n], SH[n] = d, z, c, s
    for j in range(1, H - 1):
        for i in range(1, W - 1):
            n = j * W + i
            cv = cover(D[n], soft)
            if cv <= 0:
                continue
            dx = (Z[n + 1] - Z[n - 1]) * 0.5 * depth
            dy = (Z[n + W] - Z[n - W]) * 0.5 * depth
            ln = math.sqrt(dx * dx + dy * dy + 1.0)
            nx, ny, nz = -dx / ln, -dy / ln, 1.0 / ln
            diff = nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]
            lit = 0.55 + (diff - LIGHT[2]) * gain
            base = C[n]
            if lit < 0.55:
                k = 0.22 + 0.78 * clamp(lit / 0.55)
                col = (base[0] * k, base[1] * k, base[2] * k)
            else:
                t = clamp((lit - 0.55) / 0.45)
                col = (base[0] + (min(1.0, base[0] * 1.22 + 0.06) - base[0]) * t,
                       base[1] + (min(1.0, base[1] * 1.2 + 0.05) - base[1]) * t,
                       base[2] + (min(1.0, base[2] * 1.12 + 0.03) - base[2]) * t)
            hv = max(0.0, nx * HALF[0] + ny * HALF[1] + nz * HALF[2])
            sp = spec * SH[n] * hv ** gloss
            col = (min(1, col[0] + sp), min(1, col[1] + sp), min(1, col[2] + sp * 0.9))
            img.over((j - 1) * img.w + (i - 1), col, cv)


def surf(w, h, sample, ss=2, **kw):
    """A lit surface at ss times its size, brought down: sample is in the file's pixels."""
    big = Image(w * ss, h * ss)

    def s2(X, Y):
        d, z, c, s = sample(X / ss, Y / ss)
        return d * ss, z * ss, c, s

    shade_surface(big, w * ss, h * ss, s2, **kw)
    return down(big, ss) if ss > 1 else big


def layer(dst, src):
    """src over dst, the same size."""
    for i in range(dst.w * dst.h):
        if src.a[i] > 0:
            dst.over(i, (src.r[i], src.g[i], src.b[i]), src.a[i])
    return dst


def blur(vals, w, h, sigma, wrap_x=False, wrap_y=False):
    """A gaussian blur of a w x h field, separable; wrap: the field repeats that way."""
    r = int(math.ceil(sigma * 3))
    k = [math.exp(-(i * i) / (2 * sigma * sigma)) for i in range(-r, r + 1)]
    ks = sum(k)
    k = [v / ks for v in k]
    tmp = [0.0] * (w * h)
    for y in range(h):
        row = vals[y * w:(y + 1) * w]
        for x in range(w):
            s = 0.0
            for j in range(-r, r + 1):
                xx = x + j
                if wrap_x:
                    xx %= w
                elif xx < 0 or xx >= w:
                    continue
                s += row[xx] * k[j + r]
            tmp[y * w + x] = s
    out = [0.0] * (w * h)
    for x in range(w):
        for y in range(h):
            s = 0.0
            for j in range(-r, r + 1):
                yy = y + j
                if wrap_y:
                    yy %= h
                elif yy < 0 or yy >= h:
                    continue
                s += tmp[yy * w + x] * k[j + r]
            out[y * w + x] = s
    return out


def cast(dst, src, off=(1.0, 1.5), sigma=1.0, strength=0.5, wrap_x=False, wrap_y=False, clip=True, color=None):
    """src's soft shadow, down and to the right, on dst (clip: only where dst is drawn), then src over it."""
    w, h = dst.w, dst.h
    ox, oy = int(round(off[0])), int(round(off[1]))
    sh = [0.0] * (w * h)
    for y in range(h):
        sy = y - oy
        if not wrap_y and (sy < 0 or sy >= h):
            continue
        sy %= h
        for x in range(w):
            sx = x - ox
            if not wrap_x and (sx < 0 or sx >= w):
                continue
            sh[y * w + x] = src.a[sy * w + sx % w]
    sh = blur(sh, w, h, sigma, wrap_x, wrap_y)
    for i in range(w * h):
        a = sh[i] * strength
        if a > 0.002:
            if clip:
                if dst.a[i] > 0:
                    dst.darken(i, a)
            else:
                dst.over(i, color or SHADE, a)
    return layer(dst, src)


def tint_in(img, inside, col, strength=0.9, ref=0.25, floor=0.3):
    """Paint of col over what is drawn where inside(x, y) is a coverage, keeping the surface's shading."""
    for y in range(img.h):
        for x in range(img.w):
            i = y * img.w + x
            if img.a[i] <= 0:
                continue
            c = inside(x + 0.5, y + 0.5)
            if c <= 0:
                continue
            k = clamp(lum((img.r[i], img.g[i], img.b[i])) / ref, floor, 1.3)
            img.lighten(i, (clamp(col[0] * k), clamp(col[1] * k), clamp(col[2] * k)), strength * c)


def glow_at(img, cx, cy, r, strength, col, cut=None):
    """A soft round light of col over what is there (r its spread), cut to nothing past cut."""
    R = r * 3.2 if cut is None else cut
    for y in range(max(0, int(cy - R)), min(img.h, int(cy + R) + 1)):
        for x in range(max(0, int(cx - R)), min(img.w, int(cx + R) + 1)):
            d = math.hypot(x + 0.5 - cx, y + 0.5 - cy)
            g = strength * math.exp(-(d / r) ** 2)
            if cut is not None:
                g *= 1 - smoothstep(cut * 0.8, cut, d)
            if g > 0.003:
                img.over(y * img.w + x, col, g)


def field(img, fn):
    """White light: fn(x, y) gives an alpha; takes the brighter of what is there."""
    for y in range(img.h):
        for x in range(img.w):
            a = fn(x + 0.5, y + 0.5)
            i = y * img.w + x
            if a > img.a[i]:
                img.a[i] = clamp(a)
    return img


def line_light(d, core=0.8, halo=2.6, halo_a=0.45):
    """A glowing line's alpha at distance d from its middle: a hot core and a soft halo."""
    a = cover(d - core, 0.7)
    return clamp(a + halo_a * math.exp(-(d / halo) ** 2) * (1 - a))


# --- Materials ------------------------------------------------------------------------------------------------------
# Colours at flat ground (shade_surface lights and darkens them): pale antler bone, its darker burr, weathered cedar and
# its deep grain, drogbar slate, river turquoise, ochre paint, snow and its blue shadow, moss, ember red.

BODY_MEAN = (0.11, 0.11, 0.12)
BONE = (0.90, 0.85, 0.72)
BONE_DEEP = (0.74, 0.66, 0.52)
INK = (0.42, 0.31, 0.21)
CEDAR = (0.48, 0.30, 0.17)
CEDAR_DEEP = (0.27, 0.16, 0.09)
SLATE = (0.20, 0.21, 0.23)
STONE = (0.36, 0.37, 0.40)
RIVER = (0.30, 0.78, 0.80)
RIVER_DEEP = (0.10, 0.45, 0.50)
SKY = (0.62, 0.82, 0.96)
SNOW = (0.95, 0.97, 1.0)
SNOW_SHADE = (0.58, 0.68, 0.82)
OCHRE = (0.86, 0.58, 0.26)
MOSS = (0.42, 0.55, 0.32)
EMBER = (0.62, 0.16, 0.10)
LEATHER = (0.40, 0.26, 0.16)
SHADE = (0.02, 0.02, 0.03)


# --- The antler (beam.png, tip.png, runes.png, burr.png, tine.png, palm.png) ------------------------------------------
# Canvas geometry (the engine's numbers; do not move them):
#   beam.png 256 x 64: the beam, base on the left, seamless left to right; the bone exactly on BAND (y 0.2 to 0.8 of the
#     canvas) in every column, its edges straight, so a tip, tine or palm joins it at any phase of the tile.
#   tip.png 64 x 64: the same bone and band at its left edge (column 0 is the beam's column 0), tapering to a rounded
#     point at TIP_END (x 0.9), on the band's middle line.
#   runes.png 256 x 64: the inscriptions carved in the beam (the same strokes), as white light, on the band.
#   burr.png 128 x 128: the coronet at the antler's base, face on, centred.
#   tine.png 64 x 128: one tine, its root across the bottom middle (the bone 0.84 of the canvas's width at y 1, TINE_ROOT,
#     opaque to the edge), broad and strong, curving gently up to a blunt rounded point at y 0.05.
#   palm.png 256 x 128: the palm, its root on the left middle (the beam's band at x 0: y 0.35 to 0.65 of the canvas),
#     widening into a broad, slightly cupped blade, its outer edge cut into seven points of their own lengths, the
#     longest toward the far end.
# The cross-band light is gentle: the engine turns the beam up the side and mirrors it for the bank.

BAND = (0.2, 0.8)
TIP_END = 0.9
BW, BH = 256, 64
BY0, BY1 = BAND[0] * BH, BAND[1] * BH
BMID, BHW = (BY0 + BY1) / 2, (BY1 - BY0) / 2
TINE_TIP = 0.05
PALM_ROOT = 0.15   # the palm root's half height as a share of the canvas height (y 0.35 to 0.65)


def rune_strokes():
    """The beam's inscriptions over one tile (two motifs of 128: the mountains, a chevron row; the river, a wave), each
    between two fine lines, a small diamond at each end. Polylines, in the beam's pixels."""
    out = []
    for x0, kind in ((0.0, "mountain"), (128.0, "river")):
        a, b = x0 + 30.0, x0 + 116.0
        out.append([(a, BMID - 8.2), (b, BMID - 8.2)])
        out.append([(a, BMID + 8.2), (b, BMID + 8.2)])
        if kind == "mountain":
            pts = []
            x, up = a + 4.0, False
            while x <= b - 3.0:
                pts.append((x, BMID + (-4.6 if up else 4.6)))
                x += 7.0
                up = not up
            out.append(pts)
            # snow on each peak: a short tick above it
            for (px, py) in pts:
                if py < BMID:
                    out.append([(px - 1.6, py - 2.2), (px + 1.6, py - 2.2)])
        else:
            out.append([(x, BMID + 3.6 * math.sin(TAU * (x - a) / 21.0)) for x in [a + 3.0 + k * 1.0 for k in range(int(b - a - 5))]])
        for cx in (x0 + 23.0, x0 + 123.0):
            out.append([(cx - 3.2, BMID), (cx, BMID - 3.2), (cx + 3.2, BMID), (cx, BMID + 3.2), (cx - 3.2, BMID)])
    return out


def band_x(x):
    """The carved ring round the beam: two fine grooves once a tile (x 10 and 15)."""
    best = 99.0
    for c in (10.0, 15.0):
        best = min(best, abs(((x - c + 128) % 256) - 128))
    return best


_RUNES = None


def runes_lines():
    global _RUNES
    if _RUNES is None:
        ln = Lines(margin=10.0)
        for pts in rune_strokes():
            ln.add_tiled(pts, 256)
        _RUNES = ln.build(BW, BH)
    return _RUNES


GRAIN = Noise(31001, 32, 16)
GRAIN2 = Noise(31002, 8, 8)
PEARL = Noise(31003, 64, 16)


FURROW = Noise(31004, 4, 32)
BLOTCH = Noise(31005, 8, 8)


IVORY = (0.94, 0.89, 0.77)
HONEY = (0.84, 0.68, 0.45)
GROOVE = (0.50, 0.42, 0.33)


def bone_sample(x, y, hw, runes=True, fade=1.0):
    """The beam's living bone at (x, y), about the band's middle (half height hw): an antler's cross-section (its ridge
    high on the top-left side, a deep shadow along its bottom), lengthwise grooves wandering along it, pearling (small
    knobbly bumps) most toward its sides, ivory to honey with grey-brown in the grooves, the carved ring and (runes) the
    inscriptions incised and inked. Every noise repeats over the beam's 256, so it tiles."""
    v = (y - BMID) / hw if hw > 0 else 9.0
    d = abs(y - BMID) - hw
    av = min(1.0, abs(v))
    rr = math.sqrt(max(0.0, 1 - av * av))
    # the section: a rounded ridge a third of the way down from the top, falling away steeper below
    ridge = -0.35
    s = (v - ridge) / (1.35 if v > ridge else 0.65)
    z = 0.95 * hw * math.sqrt(max(0.0, 1 - min(1.0, s * s))) * (0.55 + 0.45 * rr)
    # lengthwise grooves: four, each wandering a little along the beam
    gsum = 0.0
    for k, (v0, amp, m, ph) in enumerate(((-0.62, 0.06, 1, 0.3), (-0.12, 0.08, 2, 1.7), (0.3, 0.07, 1, 4.0),
                                          (0.66, 0.05, 3, 2.2))):
        vc = v0 + amp * math.sin(TAU * m * x / 256.0 + ph) + 0.04 * FURROW.fbm(x / 64, 3.0 + k * 5, 2)
        wdt = 0.07 + 0.03 * (0.5 + 0.5 * math.sin(TAU * (m + 1) * x / 256.0 + ph * 2))
        gsum = max(gsum, math.exp(-((v - vc) / wdt) ** 2))
    z -= 1.6 * gsum * rr
    # pearling: knobs, most toward the sides and along the grooves' edges
    kn = PEARL.fbm(x / 6.0, y / 3.2, 2)
    knob = smoothstep(0.1, 0.6, kn) * smoothstep(0.45, 0.85, av) * (1.0 if v < 0 else 0.5)
    z += 1.6 * knob
    g = GRAIN.fbm(x / 8, y / 4, 3)
    z += 0.3 * g
    # colour: ivory on the ridge, honey on the flanks, grey-brown down in the grooves and the bottom shadow
    hon = clamp(0.25 + 0.5 * smoothstep(0.0, 0.8, BLOTCH.fbm(x / 32, y / 12 + 3, 3)) + 0.35 * av)
    col = mix(IVORY, HONEY, hon * 0.7)
    col = mix(col, GROOVE, 0.75 * gsum * rr)
    col = mix(col, (0.98, 0.95, 0.86), 0.35 * knob * (1 - gsum))
    col = mix(col, (0.46, 0.38, 0.29), 0.45 * smoothstep(0.45, 1.0, v))
    t = 0.04 * GRAIN2.fbm(x / 32, y / 8, 2) + 0.03 * g
    col = (col[0] * (1 + t), col[1] * (1 + t), col[2] * (1 + t))
    db = band_x(x)
    ring = math.exp(-(db / 0.9) ** 2)
    z -= 0.9 * ring * rr
    col = mix(col, INK, 0.35 * cover(db - 0.6, 0.7) * rr)
    if runes:
        dr = runes_lines().dist(x, y)
        cut = math.exp(-(dr / 0.75) ** 2) * fade
        z -= 0.8 * cut
        col = mix(col, INK, 0.75 * cover(dr - 0.55, 0.6) * fade)
    return d, z, col, 0.45


def beam():
    img = surf(BW, BH, lambda x, y: bone_sample(x, y, BHW), ss=2, depth=1.0, gain=1.0, spec=0.25, gloss=22)
    return img.save("beam.png")


def tip_hw(x):
    L = TIP_END * 64.0
    if x >= L:
        return 0.0
    u = x / L
    return BHW * (1 - u ** 1.7) ** 0.55


def tip():
    """The growing tip: the beam's bone (column 0 its column 0) tapering to a rounded point at TIP_END."""
    L = TIP_END * 64.0

    def sample(x, y):
        hw = tip_hw(max(0.0, min(x, L - 1e-6)))
        _, z, c, s = bone_sample(x, y, max(hw, 0.5), runes=x < 8.0)
        d = max(abs(y - BMID) - hw, x - L)
        return d, z, c, s

    img = surf(64, 64, sample, ss=2, depth=1.0, gain=1.0, spec=0.25, gloss=22)
    return img.save("tip.png")


def runes():
    img = white(BW, BH)
    ln = runes_lines()

    def fn(x, y):
        a = line_light(ln.dist(x, y), 0.75, 2.4, 0.5)
        return a * (1 - smoothstep(BHW - 1.0, BHW + 1.0, abs(y - BMID)))

    field(img, fn)
    return img.save("runes.png")


def burr():
    """The coronet, face on: a ring of knobbly bone pearls round the antler's cut base, its growth rings faint."""
    s = 128
    cx, cy = 64.0, 64.0
    rng = random.Random(31101)
    knobs = []
    n = 17
    for k in range(n):
        a = TAU * (k + rng.uniform(-0.25, 0.25)) / n
        r = 43.0 + rng.uniform(-2.5, 3.0)
        knobs.append((cx + r * math.cos(a), cy + r * math.sin(a), rng.uniform(6.0, 9.0)))
    bn = Noise(31102, 16, 16)

    def ring_sample(x, y):
        d = 99.0
        z = 0.0
        for (kx, ky, kr) in knobs:
            dd = math.hypot(x - kx, y - ky)
            d = smin(d, dd - kr, 4.0)
            if dd < kr:
                z = max(z, kr * 0.8 * math.sqrt(1 - (dd / kr) ** 2))
        rr = math.hypot(x - cx, y - cy)
        band = abs(rr - 43.0) - 5.5
        d = smin(d, band, 3.0)
        z = max(z, 3.5 * clamp(-band / 5.5) ** 0.5)
        d += 1.2 * bn.fbm(x / 6, y / 6, 2)
        z += 0.8 * bn.fbm(x / 3 + 5, y / 3, 2)
        col = mix(BONE_DEEP, (0.58, 0.48, 0.36), 0.35 + 0.3 * bn.fbm(x / 10, y / 10, 2))
        return d, z, col, 0.4

    def core_sample(x, y):
        rr = math.hypot(x - cx, y - cy)
        d = rr - 37.0
        z = 2.5 * clamp(-d / 6.0) ** 0.6 - 0.5 * math.exp(-((rr % 7.0 - 3.5) / 0.7) ** 2) * clamp(-d / 4.0)
        z += 0.3 * bn.fbm(x / 3, y / 3, 2)
        col = mix(BONE, BONE_DEEP, 0.25 + 0.2 * (rr / 37.0))
        return d, z, col, 0.45

    img = surf(s, s, core_sample, ss=2, depth=1.0, gain=1.0, spec=0.3)
    ring = surf(s, s, ring_sample, ss=2, depth=1.0, gain=1.1, spec=0.35)
    cast(img, ring, (1.0, 1.5), 1.2, 0.55, clip=False)
    return img.save("burr.png")


TINE_ROOT = 27.0      # the bone's half width at the root, in the canvas's 64 (0.84 of its width)
TINE_END = 3.6        # the point's round


def tine_path():
    """The tine's middle line from its root (32, 128 and below) up to its point's round: (x, y, t) samples, t 0..1. The
    point is at y TINE_TIP * 128 (its round's top)."""
    top = TINE_TIP * 128.0 + TINE_END
    pts = []
    for k in range(-8, 81):
        t = k / 80.0
        tt = max(0.0, t)
        y = 128.0 - t * (128.0 - top)
        x = 32.0 - 6.0 * math.sin(math.pi * tt * 0.8) + 3.5 * tt * tt
        pts.append((x, y, t))
    return pts


def tine():
    pts = tine_path()
    gn = Noise(31201, 16, 32)

    def hw(t):
        if t <= 0:
            return TINE_ROOT
        return TINE_END + (TINE_ROOT - TINE_END - 5.0) * (1 - t) ** 0.85 + 5.0 * math.exp(-t * 10.0)

    def sample(x, y):
        best, bt, bs = 1e9, 0.0, 0.0
        for i in range(1, len(pts)):
            ax, ay, ta = pts[i - 1]
            bx, by, tb = pts[i]
            dx, dy = bx - ax, by - ay
            ll = dx * dx + dy * dy
            u = clamp(((x - ax) * dx + (y - ay) * dy) / ll)
            ex, ey = x - ax - dx * u, y - ay - dy * u
            e = math.hypot(ex, ey)
            if e < best:
                best, bt = e, ta + (tb - ta) * u
                bs = (dx * ey - dy * ex) / math.sqrt(ll)
        w = hw(bt)
        d = best - w
        v = clamp(bs / w, -1, 1)
        av = abs(v)
        rr = math.sqrt(max(0.0, 1 - av * av))
        z = 0.7 * w * rr
        # grooves along it (two), pearling at its root
        gsum = 0.0
        for (v0, ph) in ((-0.35, 0.6), (0.3, 2.2)):
            vc = v0 + 0.08 * math.sin(bt * 9.0 + ph)
            gsum = max(gsum, math.exp(-((v - vc) / 0.09) ** 2))
        z -= 1.2 * gsum * rr * (1 - 0.6 * bt)
        knob = smoothstep(0.1, 0.6, PEARL.fbm(x / 6.0, y / 3.2, 2)) * (1 - smoothstep(0.0, 0.3, bt)) * smoothstep(0.4, 0.8, av)
        z += 1.4 * knob + 0.3 * gn.fbm(x / 6, y / 10, 3)
        col = mix(IVORY, HONEY, clamp(0.25 + 0.4 * av + 0.25 * gn.fbm(x / 10, y / 24, 2)) * 0.7)
        col = mix(col, GROOVE, 0.7 * gsum * rr * (1 - 0.6 * bt))
        col = mix(col, (0.98, 0.96, 0.9), 0.45 * smoothstep(0.6, 1.0, bt))
        col = mix(col, (0.46, 0.38, 0.29), 0.3 * smoothstep(0.4, 1.0, v) * (1 - bt))
        return d, z, col, 0.35 + 0.45 * bt

    img = surf(64, 128, sample, ss=2, depth=1.0, gain=1.0, spec=0.3, gloss=22)
    return img.save("tine.png")


# The palm: a broad blade (an ellipse joined to the root's rod with a smooth minimum, so the root column stays the
# beam's band), its outer edge cut into seven points (tapered rods from inside the blade out to a blunt round), each its
# own length, the longest toward the far end.
PALM_BLADES = [(118.0, 80.0, 70.0, 34.0), (186.0, 66.0, 60.0, 46.0)]
PALM_POINTS = [((80.0, 52.0), (72.0, 20.0), 11.0), ((110.0, 44.0), (106.0, 13.0), 12.0), ((142.0, 38.0), (142.0, 9.0), 12.5),
               ((172.0, 34.0), (178.0, 6.0), 13.0), ((202.0, 34.0), (216.0, 7.0), 13.5), ((226.0, 46.0), (246.0, 22.0), 13.0),
               ((236.0, 76.0), (251.0, 64.0), 11.0)]


def palm_d(x, y):
    """The palm's signed distance (pixels)."""
    top0 = PALM_ROOT * 128.0
    # the root's rod: the beam's band, widening into the blade
    hwr = top0 + 22.0 * smoothstep(6.0, 80.0, x)
    droot = max(abs(y - 64.0) - hwr, x - 90.0)
    d = droot
    for (cx, cy, rx, ry) in PALM_BLADES:
        d = smin(d, sd_ellipse(x, y, cx, cy, rx, ry), 22.0) if x > 3.0 else d
    for (b, t, r0) in PALM_POINTS:
        bx, by = b
        tx, ty = t
        dx, dy = tx - bx, ty - by
        ll = dx * dx + dy * dy
        u = clamp(((x - bx) * dx + (y - by) * dy) / ll)
        e = math.hypot(x - bx - dx * u, y - by - dy * u)
        r = lerp(r0, 3.2, u ** 0.75)
        d = smin(d, e - r, 7.0)
    return d


def palm():
    s_w, s_h = 256, 128
    gn = Noise(31301, 32, 16)
    veins = Lines(margin=10.0)
    for (b, t, r0) in PALM_POINTS:
        veins.add(bezier((22.0, 64.0), (70.0, 64.0), (b[0] - 10.0, b[1] + 22.0), (t[0] * 0.7 + b[0] * 0.3,
                                                                                     t[1] * 0.7 + b[1] * 0.3), 18))
    veins.build(s_w, s_h)

    def sample(x, y):
        d = palm_d(x, y)
        root = 1 - smoothstep(10.0, 40.0, x)
        # the blade: a raised rim, a shallow cup inside it; the root a round rod like the beam
        rim = clamp(-d / 6.0) ** 0.6
        z = 3.5 * rim - 3.0 * clamp(-d / 30.0) ** 1.3
        v = (y - 64.0) / (PALM_ROOT * 128.0)
        z = lerp(z, 0.8 * PALM_ROOT * 128.0 * math.sqrt(max(0.0, 1 - min(1.0, v * v))), root)
        g = gn.fbm(x / 8, y / 6, 3)
        z += 0.35 * g
        # the beam's grooves running out into the blade, fading
        gr = 0.0
        for (vc, ph) in ((-0.5, 0.4), (0.0, 1.9), (0.5, 3.1)):
            yy = 64.0 + vc * (PALM_ROOT * 128.0 + 30.0 * smoothstep(8.0, 70.0, x)) + 2.0 * math.sin(x / 18.0 + ph)
            gr = max(gr, math.exp(-((y - yy) / 1.6) ** 2) * (1 - smoothstep(30.0, 110.0, x)))
        z -= 1.2 * gr
        knob = smoothstep(0.1, 0.6, PEARL.fbm(x / 6.0, y / 3.2, 2)) * (1 - smoothstep(20.0, 60.0, x)) * smoothstep(0.45, 0.85, abs(v))
        z += 1.4 * knob
        dv = veins.dist(x, y)
        vein = math.exp(-(dv / 0.9) ** 2) * (1 - root) * smoothstep(0.0, -6.0, d)
        z -= 0.35 * vein
        col = mix(IVORY, HONEY, clamp(0.3 + 0.35 * gn.fbm(x / 24, y / 16, 2)) * 0.6)
        col = mix(col, (0.80, 0.68, 0.50), 0.3 * smoothstep(-6.0, -26.0, d))
        col = mix(col, (0.99, 0.96, 0.88), 0.55 * smoothstep(-7.0, -1.0, d))
        col = mix(col, GROOVE, 0.6 * gr + 0.18 * vein)
        col = mix(col, (0.46, 0.38, 0.29), 0.3 * root * smoothstep(0.45, 1.0, v))
        db = band_x(x)
        ring = math.exp(-(db / 0.9) ** 2) * root
        z -= 0.8 * ring
        col = mix(col, INK, 0.3 * ring)
        return d, z, col, 0.45

    img = surf(s_w, s_h, sample, ss=2, depth=1.0, gain=1.0, spec=0.28, gloss=22)
    return img.save("palm.png")


def glow_line():
    w, h = 256, 32
    img = white(w, h)
    field(img, lambda x, y: line_light(abs(y - 16.0), 1.4, 4.2, 0.5) * (1 - smoothstep(12.0, 15.5, abs(y - 16.0))))
    return img.save("glow_line.png")


# --- The avalanche (puff.png, puff2.png, powder.png, rock_1..3.png, drift.png, dust.png, flake.png) -------------------
# puff.png / puff2.png 256: a billow of snow, its lobes each their own size (never a ring of equal lobes), the edge soft
# and broken by noise, white lit from the top left, grey-blue in its shadowed churn toward the bottom right; clear at the
# canvas edges. powder.png 128: thin soft powder. rock_*.png 64: slate boulders, faceted, snow dusted on their tops.
# drift.png 256 x 128: a snowdrift, its crest bumpy along the top (y 24 to 50), solid to the bottom, seamless across.

def billow(lobes, seed, size=256, wind=-0.35):
    """Turbulent snow dust: a dense, bright core (soft lobes, never round outlines) whose density, broken by warped noise
    and streaked along the wind, dissolves into wisps toward its edges; lit from the top left by the density's slope, a
    blue-grey churn toward the bottom right. Clear well inside the canvas."""
    wn = Noise(seed, 16, 16)
    fn = Noise(seed + 1, 32, 32)
    st = Noise(seed + 2, 8, 64)
    ca, sa = math.cos(wind), math.sin(wind)
    c = size / 2
    D = [0.0] * (size * size)
    for y in range(size):
        for x in range(size):
            X, Y = x + 0.5, y + 0.5
            wx = X + 16.0 * wn.fbm(X / 40, Y / 40, 2)
            wy = Y + 16.0 * wn.fbm(X / 40 + 11, Y / 40 + 7, 2)
            core = 0.0
            for (cx, cy, r) in lobes:
                core += math.exp(-(math.hypot(wx - cx, wy - cy) / r) ** 2)
            core = 1 - math.exp(-1.4 * core)
            # streaks along the wind: noise stretched along it
            u, v = (X - c) * ca + (Y - c) * sa, -(X - c) * sa + (Y - c) * ca
            streak = st.fbm(u / 22 + 40, v / 7 + 40, 3)
            turb = fn.fbm(wx / 16, wy / 16, 4)
            edge = 1 - core
            dens = core * (0.8 + 0.3 * turb) + 0.18 * edge * core ** 0.4 * (streak + turb)
            dens -= 0.18 * edge * (1 - 0.5 * turb)
            win = 1 - smoothstep(98.0, 124.0, math.hypot(X - c, Y - c))
            D[y * size + x] = clamp(dens) * win
    H = blur(D, size, size, 5.0)
    out = Image(size, size)
    for y in range(1, size - 1):
        for x in range(1, size - 1):
            i = y * size + x
            dn = D[i]
            a = smoothstep(0.06, 0.55, dn)
            if a <= 0.004:
                continue
            dx = (H[i + 1] - H[i - 1]) * 0.5 * 26.0
            dy = (H[i + size] - H[i - size]) * 0.5 * 26.0
            ln = math.sqrt(dx * dx + dy * dy + 1.0)
            nx, ny, nz = -dx / ln, -dy / ln, 1 / ln
            diff = nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]
            lit = clamp(0.62 + (diff - LIGHT[2]) * 0.9 + 0.25 * (H[i] - 0.5))
            churn = smoothstep(-30.0, 120.0, (x - c) * 0.55 + (y - c) * 0.9)
            lit = clamp(lit - 0.55 * churn * (0.5 + 0.5 * dn))
            col = mix(SNOW_SHADE, SNOW, lit)
            col = mix(col, (1.0, 1.0, 1.0), 0.45 * clamp((lit - 0.75) * 4) * dn)
            out.r[i], out.g[i], out.b[i], out.a[i] = col[0], col[1], col[2], a * (0.75 + 0.25 * dn)
    return out


PUFF_LOBES = [(112.0, 136.0, 44.0), (78.0, 150.0, 26.0), (160.0, 124.0, 32.0), (138.0, 92.0, 26.0), (96.0, 106.0, 22.0),
              (188.0, 150.0, 20.0), (60.0, 176.0, 16.0), (132.0, 168.0, 28.0)]
PUFF2_LOBES = [(98.0, 150.0, 34.0), (146.0, 124.0, 40.0), (112.0, 104.0, 22.0), (170.0, 86.0, 18.0), (190.0, 132.0, 20.0),
               (62.0, 170.0, 18.0), (150.0, 168.0, 22.0), (84.0, 120.0, 16.0)]


def puff():
    return billow(PUFF_LOBES, 32001, wind=-0.3).save("puff.png")


def puff2():
    return billow(PUFF2_LOBES, 32011, wind=0.25).save("puff2.png")


def powder():
    """128: a thin, soft, very irregular wisp of snow dust (white, for tinting); its outer rows and columns clear."""
    s = 128
    img = white(s, s)
    n = Noise(32101, 16, 16)
    w = Noise(32102, 8, 8)
    st = Noise(32103, 8, 32)

    def fn(x, y):
        wx, wy = x + 14.0 * w.fbm(x / 22, y / 22, 2), y + 14.0 * w.fbm(x / 22 + 9, y / 22 + 4, 2)
        blob = (math.exp(-(math.hypot((wx - 58.0) / 1.3, wy - 66.0) / 26.0) ** 2)
                + 0.7 * math.exp(-(math.hypot(wx - 80.0, (wy - 54.0) * 1.4) / 18.0) ** 2)
                + 0.5 * math.exp(-(math.hypot(wx - 40.0, wy - 78.0) / 14.0) ** 2))
        tex = n.fbm(wx / 10, wy / 10, 4)
        streak = st.fbm(x / 24 + 3, y / 4 + 5, 3)
        dens = blob * (0.6 + 0.5 * tex) + 0.2 * blob * streak - 0.1
        r = math.hypot(x - 64.0, y - 64.0)
        return 0.6 * smoothstep(0.0, 0.7, dens) * (1 - smoothstep(44.0, 60.0, r))

    return field(img, fn).save("powder.png")


def rock(name, seed, nverts, squash):
    s = 64
    rng = random.Random(seed)
    cx, cy = 32.0, 35.0
    pts = []
    for k in range(nverts):
        a = TAU * (k + rng.uniform(-0.3, 0.3)) / nverts - math.pi / 2
        r = rng.uniform(17.0, 23.0)
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a) * squash))
    edges = []
    n = len(pts)
    for i in range(n):
        ax, ay = pts[i]
        bx, by = pts[(i + 1) % n]
        dx, dy = bx - ax, by - ay
        ln = math.hypot(dx, dy) or 1.0
        edges.append((ax, ay, dy / ln, -dx / ln))
    sgn = 1.0 if sum(pts[i][0] * pts[(i + 1) % n][1] - pts[(i + 1) % n][0] * pts[i][1] for i in range(n)) > 0 else -1.0
    gn = Noise(seed + 1, 16, 16)
    ang = rng.uniform(-0.5, 0.5)
    ca, sa = math.cos(ang), math.sin(ang)

    def height(x, y):
        d = max(sgn * ((x - ax) * nx + (y - ay) * ny) for ax, ay, nx, ny in edges)
        d += 0.5 * gn.fbm(x / 6, y / 6, 2)
        z = 9.0 * clamp(-d / 10.0) ** 0.9 + 0.25 * gn.fbm(x / 3 + 4, y / 3, 2)
        # strata: fine parallel layers across the stone
        st = (x * sa + y * ca) / 4.2
        z -= 0.4 * math.exp(-((st - math.floor(st) - 0.5) / 0.1) ** 2) * clamp(-d / 3.0)
        return d, z

    def sample(x, y):
        d, z = height(x, y)
        _, zu = height(x, y - 1.5)
        facing_up = clamp((z - zu) * 0.5 + 0.2)
        col = mix(SLATE, STONE, 0.35 + 0.25 * gn.fbm(x / 8, y / 8, 2))
        cap = smoothstep(cy - 1.0, cy - 9.0, y + 5.0 * gn.fbm(x / 7 + 9, 0.5, 2))
        snow = clamp(cap * (0.55 + facing_up))
        col = mix(col, SNOW, snow)
        return d, z + 1.2 * snow, col, 0.3 + 0.5 * snow

    img = surf(s, s, sample, ss=2, depth=1.0, gain=1.2, spec=0.3, gloss=20)
    out = Image(s, s)
    return cast(out, img, (1.0, 2.0), 1.2, 0.45, clip=False).save(name)


def rocks():
    rock("rock_1.png", 32201, 7, 0.85)
    rock("rock_2.png", 32211, 6, 0.72)
    return rock("rock_3.png", 32221, 9, 0.95)


def drift():
    w, h = 256, 128
    cn = Noise(32301, 8, 4)
    sn = Noise(32302, 32, 16)
    rng = random.Random(32303)
    sparks = [(rng.uniform(0, 256), rng.uniform(46, 124)) for _ in range(26)]

    def crest(x):
        return 36.0 + 7.0 * cn.fbm(x / 32, 0.5, 2) + 3.0 * math.sin(TAU * x / 128.0 + 1.0) + 2.0 * math.sin(TAU * 3 * x / 256 + 0.4)

    def sample(x, y):
        c = crest(x)
        d = c - y
        below = y - c
        z = 9.0 * clamp(below / 10.0) ** 0.5 + 1.8 * sn.fbm(x / 32, y / 32, 2) * clamp(below / 6.0) \
            + 0.12 * sn.fbm(x / 4 + 3, y / 4, 2)
        # a second, lower wave of drift a little darker
        z += 3.0 * math.sin(TAU * x / 85.333 + 2.0) * smoothstep(60.0, 90.0, y) * 0.3
        col = mix(SNOW, SNOW_SHADE, 0.25 * smoothstep(50.0, 128.0, y))
        return d, z, col, 0.5

    img = surf(w, h, sample, ss=2, depth=1.0, gain=1.0, spec=0.35, gloss=24)
    for (sx, sy) in sparks:
        for dx in (-256.0, 0.0, 256.0):
            glow_at(img, sx + dx, sy, 0.7, 0.8, (1.0, 1.0, 1.0), cut=2.0)
    for i in range(w * h):
        img.a[i] = 1.0 if img.a[i] > 0.999 else img.a[i]
    return img.save("drift.png")


def dust():
    s = 64
    img = white(s, s)
    n = Noise(32401, 8, 8)

    def fn(x, y):
        wx, wy = x + 4.0 * n.fbm(x / 10, y / 10, 2), y + 4.0 * n.fbm(x / 10 + 5, y / 10 + 3, 2)
        a = 0.0
        for (cx, cy, r, k) in ((30.0, 34.0, 12.0, 0.75), (38.0, 28.0, 9.0, 0.55), (24.0, 26.0, 7.0, 0.4)):
            a += k * math.exp(-(math.hypot(wx - cx, wy - cy) / r) ** 2)
        return clamp(a) * (1 - smoothstep(26.0, 31.0, math.hypot(x - 32, y - 32)))

    return field(img, fn).save("dust.png")


def flake():
    """32: a six-armed snowflake, each arm with two pairs of side branches, a soft glow round it."""
    s = 32
    img = white(s, s)
    ln = Lines(margin=6.0)
    c = 16.0
    for k in range(6):
        a = TAU * k / 6 + math.pi / 2
        ux, uy = math.cos(a), math.sin(a)
        ln.add([(c, c), (c + ux * 11.5, c + uy * 11.5)])
        for (t, l) in ((5.0, 3.6), (8.5, 2.6)):
            bx, by = c + ux * t, c + uy * t
            for sg in (-1, 1):
                b = a + sg * math.radians(55)
                ln.add([(bx, by), (bx + math.cos(b) * l, by + math.sin(b) * l)])
    ln.build(s, s)

    def fn(x, y):
        r = math.hypot(x - c, y - c)
        return (line_light(ln.dist(x, y), 0.55, 1.6, 0.4) + 0.5 * math.exp(-(r / 2.5) ** 2)) * (1 - smoothstep(13.5, 15.5, r))

    return field(img, fn).save("flake.png")


def mote():
    s = 32
    img = white(s, s)

    def fn(x, y):
        d = math.hypot(x - 16, y - 16)
        return (math.exp(-(d / 2.6) ** 2) + 0.45 * math.exp(-(d / 6.5) ** 2)) * (1 - smoothstep(12.0, 15.0, d))

    return field(img, fn).save("mote.png")



# --- Body (body.png) ------------------------------------------------------------------------------------------------
# 256 x 256, opaque, tiled both ways: drogbar slate: layered strata very faintly (gently waving, periodic), a fine grain,
# a few faint quartz flecks; rescaled to BODY_MEAN so pale text and items read over it.

def body():
    s = 256
    broad = Noise(33001, 4, 4)
    soft = Noise(33002, 16, 16)
    grain = Noise(33003, 64, 64)
    rng = random.Random(33004)
    flecks = [(rng.uniform(0, 256), rng.uniform(0, 256), rng.uniform(0.5, 1.1)) for _ in range(22)]
    H = [0.0] * (s * s)
    T = [0.0] * (s * s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            yy = Y + 7.0 * math.sin(TAU * X / 256 + 0.6) + 4.0 * math.sin(TAU * 2 * X / 256 + 2.1) + 5.0 * broad.fbm(X / 64, Y / 64, 2)
            strata = math.sin(TAU * yy / 21.333) * 0.5 + 0.5 * math.sin(TAU * yy / 64.0 + 1.0)
            z = 0.12 * strata + 0.06 * grain.fbm(X / 4, Y / 4, 2) + 0.05 * soft.fbm(X / 16, Y / 16, 3)
            H[y * s + x] = z
            q = 0.0
            for (fx, fy, fr) in flecks:
                dx = ((X - fx + 128) % 256) - 128
                dy = ((Y - fy + 128) % 256) - 128
                if abs(dx) < 4 and abs(dy) < 4:
                    q = max(q, math.exp(-(math.hypot(dx, dy * 1.6) / fr) ** 2))
            T[y * s + x] = (0.05 * broad.fbm(X / 64, Y / 64, 2) + 0.03 * soft.fbm(X / 16, Y / 16, 3)
                            + 0.025 * strata + 0.12 * q)
    base = []
    for y in range(s):
        for x in range(s):
            gx = (H[y * s + (x + 1) % s] - H[y * s + (x - 1) % s]) * 0.5
            gy = (H[((y + 1) % s) * s + x] - H[((y - 1) % s) * s + x]) * 0.5
            ln = math.sqrt(gx * gx * 1.4 + gy * gy * 1.4 + 1.0)
            nx, ny, nz = -gx * 1.2 / ln, -gy * 1.2 / ln, 1.0 / ln
            diff = nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]
            t = 1.0 + (diff - LIGHT[2]) * 0.8 + T[y * s + x] * 3.0
            base.append((0.2 * t, 0.205 * t, 0.225 * t))
    img = Image(s, s, (0.0, 0.0, 0.0, 1.0))
    chans = [img.r, img.g, img.b]
    for c in range(3):
        k = BODY_MEAN[c] / (sum(b[c] for b in base) / (s * s))
        chans[c][:] = [b[c] * k for b in base]
    return img.save("body.png")


# --- Wood ------------------------------------------------------------------------------------------------------------

WOOD = Noise(33101, 16, 64)
WOOD2 = Noise(33102, 4, 16)


def cedar(x, y, along_y=True, deep=0.0):
    """Weathered cedar's colour at (x, y): long grain (running down when along_y), silvered a little where worn."""
    if along_y:
        g = WOOD.fbm(x / 3.0, y / 16.0, 3)
        m = WOOD2.fbm(x / 12.0, y / 32.0, 2)
    else:
        g = WOOD.fbm(y / 3.0 + 5, x / 16.0, 3)
        m = WOOD2.fbm(y / 12.0 + 3, x / 32.0, 2)
    col = mix(CEDAR, CEDAR_DEEP, clamp(0.35 + 0.45 * g + deep))
    col = mix(col, (0.55, 0.48, 0.42), 0.18 * clamp(m + 0.3))
    return col, 0.5 * g


def capsule(x, y, ax, ay, bx, by, r):
    px, py, dx, dy = x - ax, y - ay, bx - ax, by - ay
    ll = dx * dx + dy * dy
    t = clamp((px * dx + py * dy) / ll) if ll > 1e-9 else 0.0
    e = math.hypot(px - dx * t, py - dy * t)
    return e - r, e


# --- The frame (frame.png, frame_outer.png, river_side.png, river_side_outer.png) ----------------------------------
# frame.png 64 x 256, tiled down, straddling the bag's inner edge (the file's middle): a carved cedar post (x 6 to 30)
# with a slim channel of river-turquoise inlay down its middle (RIVER_X 18), fine chevron (mountain) notches carved
# either side of it every 16, bound with leather lacing every 128; on the body's side a slender rod of antler bone
# (x 38) set with small turquoise beads every 64. frame_outer.png the outer side's own drawing (shapes mirrored, the
# light not). river_side.png the inlay's light alone (white, for ADD), rippling along it; river_side_outer.png the
# same for frame_outer.png (the channel at x 46).

RIVER_X = 18.0


def frame_art(right):
    w, h = 64, 256

    def mx(x):
        return 64.0 - x if right else x

    def wrapy(y):
        return y % 256.0

    def post(x, y):
        X = mx(x)
        d = abs(X - 18.0) - 12.0
        across = (X - 18.0) / 12.0
        z = 2.6 * math.sqrt(max(0.0, 1 - min(1.0, across * across) * 0.85))
        col, g = cedar(X, y)
        z += g * 0.6
        # chevrons: carved V notches either side of the channel, every 16
        yy = wrapy(y) % 16.0
        dl = sd_segment(X, yy, 8.0, 10.0, 13.5, 5.0)
        dr = sd_segment(X, yy, 22.5, 5.0, 28.0, 10.0)
        dn = min(dl, dr)
        z -= 0.9 * math.exp(-(dn / 0.7) ** 2)
        col = mix(col, scale3(CEDAR_DEEP, 0.6), 0.6 * cover(dn - 0.5, 0.6))
        # the channel cut for the inlay
        dc = abs(X - RIVER_X) - 3.2
        z -= 1.2 * smoothstep(0.8, -0.8, dc)
        return d, z, col, 0.25

    def inlay(x, y):
        X = mx(x)
        d = abs(X - RIVER_X) - 2.4
        z = 1.2 * math.sqrt(max(0.0, 1 - ((X - RIVER_X) / 2.4) ** 2)) + 0.25 * WOOD.fbm(X, y / 3, 2)
        v = WOOD2.fbm(X / 2, y / 6 + 9, 2)
        col = mix(RIVER, RIVER_DEEP, clamp(0.3 + 0.6 * v))
        col = mix(col, (0.85, 0.95, 0.92), 0.25 * smoothstep(0.4, 0.7, v))
        return d, z, col, 1.0

    def lacing(x, y):
        X = mx(x)
        best, z, e = 99.0, 0.0, 0.0
        for k in range(-1, 3):
            c = 64.0 + 128.0 * k
            if abs(y - c) > 14:
                continue
            for j in range(5):
                yy = c - 9.0 + j * 4.5
                dd, ee = capsule(X, y, 4.5, yy - 1.3, 31.5, yy + 1.3, 1.6)
                if dd < best:
                    best, e = dd, ee
            for sg in (-1, 1):
                dd, ee = capsule(X, y, 31.0 if sg > 0 else 5.0, c - 10.5, 31.0 if sg > 0 else 5.0, c + 10.5, 1.4)
                if dd < best:
                    best, e = dd, ee
        z = 1.6 * math.sqrt(max(0.0, 1 - (e / 1.6) ** 2)) + 3.0
        col = mix(LEATHER, (0.24, 0.14, 0.08), 0.3 + 0.3 * WOOD2.fbm(X / 3, y / 3, 2))
        return best, z, col, 0.3

    def rod(x, y):
        X = mx(x)
        d = abs(X - 38.0) - 1.7
        z = 1.4 * math.sqrt(max(0.0, 1 - ((X - 38.0) / 1.7) ** 2)) + 0.2 * GRAIN.fbm(X, y / 4, 2)
        col = mix(BONE, BONE_DEEP, 0.2 + 0.2 * GRAIN2.fbm(X, y / 16, 2))
        return d, z, col, 0.5

    def beads(x, y):
        X = mx(x)
        best, z = 99.0, 0.0
        for k in range(-1, 5):
            c = 32.0 + 64.0 * k
            dd = math.hypot(X - 38.0, y - c)
            if dd - 2.8 < best:
                best = dd - 2.8
                z = 2.8 * math.sqrt(max(0.0, 1 - (dd / 2.8) ** 2)) + 2.0
        return best, z, mix(RIVER, (0.6, 0.95, 0.92), 0.2), 1.0

    img = Image(w, h)
    for fn, kw, sh in ((post, dict(gain=1.0, spec=0.2), (1.4, 1.8, 1.2, 0.6)), (inlay, dict(gain=1.2, spec=0.9, gloss=40), None),
                       (rod, dict(gain=1.1, spec=0.4), (1.0, 1.4, 0.8, 0.5)), (beads, dict(gain=1.2, spec=1.0, gloss=40), (0.8, 1.0, 0.6, 0.5)),
                       (lacing, dict(gain=1.1, spec=0.25), (1.0, 1.4, 0.8, 0.6))):
        part = surf(w, h, lambda x, y, fn=fn: fn(x, (y % 256.0)), ss=2, **kw)
        if sh:
            cast(img, part, (sh[0], sh[1]), sh[2], sh[3], wrap_y=True, clip=False)
        else:
            layer(img, part)
    return img


def frame():
    frame_art(False).save("frame.png")
    return frame_art(True).save("frame_outer.png")


def river_art(cx):
    w, h = 64, 256
    img = white(w, h)

    def fn(x, y):
        d = abs(x - cx)
        ripple = 0.82 + 0.18 * math.sin(TAU * y / 64.0 + 1.5 * math.sin(TAU * y / 128.0))
        a = 0.85 * cover(d - 2.4, 0.9) + 0.45 * math.exp(-(d / 4.2) ** 2) + 0.14 * math.exp(-(d / 9.0) ** 2)
        return clamp(a * ripple) * (1 - smoothstep(14.0, 17.5, d))

    return field(img, fn)


def river_side():
    river_art(RIVER_X).save("river_side.png")
    return river_art(64.0 - RIVER_X).save("river_side_outer.png")


# --- Top, beads and base (top.png, beads.png, base.png) ------------------------------------------------------------------
# top.png 256 x 64, tiled across: a carved cedar lintel (y 20 to 34) with a fine bone line under it (y 37), a row of
# carved peaks standing on it every 32 (apex y 5 or 10 by turns), snow on their tops; turquoise beads inlaid in the
# lintel between the peaks (x 16 + 32k, y 27); clear below y 44. beads.png the beads' light alone (white, for ADD).
# base.png 256 x 32: a river-stone ledge: smooth pebbles (slate, blue-grey, ochre, one turquoise) on a cedar rail.

TOP_BEADS = [(16.0 + 32.0 * k, 27.0) for k in range(8)]


def top():
    w, h = 256, 64

    def lintel(x, y):
        d = abs(y - 27.0) - 7.0
        v = (y - 27.0) / 7.0
        z = 2.4 * math.sqrt(max(0.0, 1 - min(1.0, v * v) * 0.8))
        col, g = cedar(x, y, along_y=False)
        z += 0.5 * g
        # two carved lines along its face and the bead seats
        for ly in (22.5, 31.5):
            z -= 0.6 * math.exp(-((y - ly) / 0.6) ** 2)
        for (bx, by) in TOP_BEADS:
            dd = math.hypot(((x - bx + 128) % 256) - 128, y - by)
            z -= 1.0 * smoothstep(4.2, 3.0, dd)
        return d, z, col, 0.2

    def peaks(x, y):
        best, z, k = 99.0, 0.0, 0
        for j in range(-1, 9):
            cx = 32.0 * j
            apex = 5.0 if j % 2 == 0 else 10.0
            X = x - cx
            if abs(X) > 18:
                continue
            # a peak: a triangle on the lintel, its sides a little concave
            half = 13.0 * clamp((y - apex) / (21.0 - apex)) ** 0.85
            dd = max(abs(X) - half, apex - y, y - 22.0)
            if dd < best:
                best, k = dd, j
                z = 3.0 - 0.18 * X + 1.6 * clamp(-dd / 3.0)
        cx = 32.0 * k
        apex = 5.0 if k % 2 == 0 else 10.0
        col, g = cedar(x, y, along_y=True, deep=0.1)
        snowline = apex + (21.0 - apex) * 0.42 + 1.5 * math.sin((x - cx) * 0.9)
        sn = smoothstep(snowline + 0.8, snowline - 0.8, y)
        col = mix(col, SNOW, sn)
        return best, z + 0.4 * sn, col, 0.2 + 0.5 * sn

    def boneline(x, y):
        d = abs(y - 37.0) - 1.3
        z = 1.0 * math.sqrt(max(0.0, 1 - ((y - 37.0) / 1.3) ** 2))
        return d, z, mix(BONE, BONE_DEEP, 0.2 + 0.2 * GRAIN2.fbm(x / 16, 1.0, 2)), 0.5

    def beads(x, y):
        best, z = 99.0, 0.0
        for (bx, by) in TOP_BEADS:
            dd = math.hypot(((x - bx + 128) % 256) - 128, y - by)
            if dd - 2.9 < best:
                best = dd - 2.9
                z = 2.9 * math.sqrt(max(0.0, 1 - (dd / 2.9) ** 2)) + 2.0
        return best, z, RIVER, 1.0

    img = Image(w, h)
    for fn, kw, sh in ((boneline, dict(gain=1.0, spec=0.4), (1.0, 1.4, 0.8, 0.5)), (lintel, dict(gain=1.0, spec=0.2), (1.2, 1.8, 1.1, 0.6)),
                       (peaks, dict(gain=1.1, spec=0.3), (1.2, 1.6, 1.0, 0.55)), (beads, dict(gain=1.2, spec=1.0, gloss=40), (0.6, 0.9, 0.6, 0.5))):
        part = surf(w, h, lambda x, y, fn=fn: fn(x % 256.0, y), ss=2, **kw)
        cast(img, part, (sh[0], sh[1]), sh[2], sh[3], wrap_x=True, clip=False)
    return img.save("top.png")


def beads():
    w, h = 256, 64
    img = white(w, h)

    def fn(x, y):
        a = 0.0
        for (bx, by) in TOP_BEADS:
            dd = math.hypot(((x - bx + 128) % 256) - 128, y - by)
            a = max(a, cover(dd - 2.6, 0.9) * 0.9 + 0.42 * math.exp(-(dd / 4.0) ** 2) + 0.14 * math.exp(-(dd / 8.0) ** 2))
        return clamp(a) * (1 - smoothstep(40.0, 46.0, y)) * smoothstep(0.0, 3.0, y)

    return field(img, fn).save("beads.png")


def base():
    w, h = 256, 32
    rng = random.Random(33201)
    stones = []
    x = 4.0
    palette = [SLATE, STONE, (0.42, 0.47, 0.54), (0.55, 0.42, 0.30), STONE, (0.30, 0.33, 0.36), (0.26, 0.55, 0.56)]
    while x < 252.0:
        rx = rng.uniform(5.5, 9.0)
        ry = rng.uniform(3.6, 5.2)
        col = palette[rng.randrange(len(palette))]
        if rng.random() < 0.08:
            col = (0.26, 0.58, 0.58)
        stones.append((x + rx, 21.0 - ry * 0.7, rx, ry, rng.uniform(-12, 12), col))
        x += rx * 2 + rng.uniform(-1.0, 1.5)
    # the last stone's room: squeeze the row to the tile
    k = 256.0 / max(256.0, x)
    stones = [(sx * k, sy, rx * k, ry, a, c) for (sx, sy, rx, ry, a, c) in stones]
    sn = Noise(33202, 16, 4)

    def rail(x, y):
        d = abs(y - 24.0) - 4.0
        v = (y - 24.0) / 4.0
        z = 1.8 * math.sqrt(max(0.0, 1 - min(1.0, v * v) * 0.8))
        col, g = cedar(x, y, along_y=False)
        z -= 0.5 * math.exp(-((y - 24.0) / 0.6) ** 2)
        return d, z + 0.4 * g, col, 0.2

    def pebbles(x, y):
        best, z, col = 99.0, 0.0, SLATE
        for (sx, sy, rx, ry, a, c) in stones:
            for off in (-256.0, 0.0, 256.0):
                dx = x - sx - off
                if abs(dx) > rx + 2:
                    continue
                dd = sd_ell_rot(x, y, sx + off, sy, rx, ry, a)
                if dd < best:
                    best = dd
                    t = clamp(-dd / ry)
                    z = 3.0 * math.sqrt(t) + 1.0
                    col = mix(c, (c[0] * 1.15, c[1] * 1.15, c[2] * 1.15), 0.3 * sn.fbm(x / 4, y / 4, 2))
        return best, z, col, 0.8

    img = Image(w, h)
    for fn, kw, sh in ((rail, dict(gain=1.0, spec=0.2), (1.0, 1.4, 0.9, 0.55)), (pebbles, dict(gain=1.2, spec=0.7, gloss=30), (1.0, 1.4, 0.9, 0.6))):
        part = surf(w, h, lambda x, y, fn=fn: fn(x % 256.0, y), ss=2, **kw)
        cast(img, part, (sh[0], sh[1]), sh[2], sh[3], wrap_x=True, clip=False)
    return img.save("base.png")


# --- Corners (corner_tl/tr/bl/br.png) ------------------------------------------------------------------------------------
# 64 x 64: a SOLID cedar plate (the file's 10 to 54 square fully opaque), bevelled, with a fine bone inlay line round it;
# over it antler tips bound with lacing and a turquoise bead at the binding; each its own knot: two tips crossed (top
# left), three fanned (top right), one curled round the bead (bottom left), two in a V (bottom right). Drawn for the top
# left and mirrored for each corner (shapes, not light).

CORNER_LO, CORNER_HI = 10.0, 54.0


def tip_shape(x, y, ax, ay, bx, by, r0, bend):
    """An antler tip from (ax, ay) (r0 thick) to a point at (bx, by), bowed sideways by bend: (distance, height)."""
    best, bt, be = 99.0, 0.0, 0.0
    n = 16
    px, py = ax, ay
    dx, dy = bx - ax, by - ay
    ln = math.hypot(dx, dy) or 1.0
    nx, ny = -dy / ln, dx / ln
    for i in range(1, n + 1):
        t = i / n
        qx = ax + dx * t + nx * bend * math.sin(math.pi * t)
        qy = ay + dy * t + ny * bend * math.sin(math.pi * t)
        ex, ey = qx - px, qy - py
        ll = ex * ex + ey * ey
        u = clamp(((x - px) * ex + (y - py) * ey) / ll) if ll > 1e-9 else 0.0
        e = math.hypot(x - px - ex * u, y - py - ey * u)
        tt = (i - 1 + u) / n
        r = r0 * (1 - tt) ** 0.7 + 0.4
        if e - r < best:
            best, bt, be = e - r, tt, e / r
        px, py = qx, qy
    z = 2.2 * math.sqrt(max(0.0, 1 - min(1.0, be) ** 2)) * (1 - 0.4 * bt) + 3.0
    return best, z


CORNER_TIPS = [
    [(16.0, 48.0, 46.0, 18.0, 3.6, 3.0), (48.0, 48.0, 18.0, 18.0, 3.6, -3.0)],
    [(20.0, 44.0, 26.0, 17.0, 3.6, 2.5), (20.0, 44.0, 44.0, 22.0, 3.8, -2.5), (20.0, 44.0, 47.0, 40.0, 3.4, -2.0)],
    [(18.0, 46.0, 44.0, 20.0, 4.2, 8.0), (44.0, 20.0, 32.0, 30.0, 2.2, 3.0)],
    [(32.0, 46.0, 18.0, 18.0, 4.0, -3.0), (32.0, 46.0, 46.0, 18.0, 4.0, 3.0)],
]
CORNER_KNOTS = [(32.0, 32.0), (22.0, 41.0), (30.0, 34.0), (32.0, 42.0)]


def corners():
    s, cc, hw = 64, 32.0, (CORNER_HI - CORNER_LO) / 2
    for idx, (name, fx, fy) in enumerate((("corner_tl.png", False, False), ("corner_tr.png", True, False),
                                          ("corner_bl.png", False, True), ("corner_br.png", True, True))):
        def mp(x, y, fx=fx, fy=fy):
            return (s - x if fx else x), (s - y if fy else y)

        def plate(x, y):
            X, Y = mp(x, y)
            d = sd_box(X, Y, cc, cc, hw, hw, 3.0)
            z = 2.4 * clamp(-d / 3.5) ** 0.7
            col, g = cedar(X, Y, along_y=True)
            ib = abs(sd_box(X, Y, cc, cc, hw - 5.0, hw - 5.0, 2.0)) - 0.9
            z -= 0.6 * smoothstep(0.6, -0.6, ib)
            col = mix(col, BONE, cover(ib, 0.8))
            return d, z + 0.4 * g, col, 0.3

        tips = CORNER_TIPS[idx]
        kx, ky = CORNER_KNOTS[idx]

        def antler(x, y, tips=tips):
            X, Y = mp(x, y)
            best, z = 99.0, 0.0
            for (ax, ay, bx, by, r0, bend) in tips:
                dd, zz = tip_shape(X, Y, ax, ay, bx, by, r0, bend)
                if dd < best:
                    best, z = dd, zz
                else:
                    z = max(z, zz) if dd < 0 else z
            col = mix(BONE, BONE_DEEP, 0.15 + 0.2 * GRAIN2.fbm(X / 8, Y / 8, 2))
            return best, z, col, 0.5

        def binding(x, y, kx=kx, ky=ky):
            X, Y = mp(x, y)
            best, e = 99.0, 0.0
            for j in range(3):
                yy = ky - 3.5 + j * 3.5
                dd, ee = capsule(X, Y, kx - 6.0, yy - 1.0, kx + 6.0, yy + 1.0, 1.3)
                if dd < best:
                    best, e = dd, ee
            z = 1.3 * math.sqrt(max(0.0, 1 - (e / 1.3) ** 2)) + 5.5
            return best, z, LEATHER, 0.3

        def bead(x, y, kx=kx, ky=ky):
            X, Y = mp(x, y)
            dd = math.hypot(X - kx, Y - ky)
            return dd - 3.0, 3.0 * math.sqrt(max(0.0, 1 - (dd / 3.0) ** 2)) + 7.0, RIVER, 1.0

        img = Image(s, s)
        for fn, kw, sh in ((plate, dict(gain=1.0, spec=0.25), (1.5, 2.0, 1.2, 0.6)), (antler, dict(gain=1.0, spec=0.35), (1.0, 1.5, 0.9, 0.55)),
                           (binding, dict(gain=1.1, spec=0.3), (0.8, 1.0, 0.6, 0.5)), (bead, dict(gain=1.2, spec=1.0, gloss=40), (0.6, 0.8, 0.5, 0.5))):
            part = surf(s, s, fn, ss=2, **kw)
            cast(img, part, (sh[0], sh[1]), sh[2], sh[3], clip=False)
        img.save(name)


# --- Emblem and glow (crest.png, glow.png) --------------------------------------------------------------------------
# crest.png 128 x 128: the theme's own emblem: a pair of moose antlers in carved bone cradling three snowy peaks of slate
# over a turquoise river line, on a disc of dawn sky, in a carved cedar ring (r 52 to 60) notched all round, a bone ring
# inside it and a turquoise bead at each quarter. Centre (64, 64).

def crest():
    s = 128
    cx, cy = 64.0, 64.0
    sky = Noise(33301, 8, 8)

    def ring(x, y):
        r = math.hypot(x - cx, y - cy)
        d = abs(r - 54.0) - 4.2
        z = 2.6 * clamp(-d / 3.0) ** 0.6
        a = math.atan2(y - cy, x - cx)
        notch = abs(((a / TAU * 36.0) % 1.0) - 0.5)
        z -= 0.8 * smoothstep(0.08, 0.0, notch) * clamp(-d / 2.0)
        col, g = cedar(x * 1.0, a * 40.0, along_y=True)
        return d, z + 0.3 * g, col, 0.3

    def bone_ring(x, y):
        r = math.hypot(x - cx, y - cy)
        d = abs(r - 48.6) - 1.3
        return d, 1.2 * clamp(-d / 1.4) ** 0.5 + 1.0, BONE, 0.5

    def disc(x, y):
        r = math.hypot(x - cx, y - cy)
        d = r - 48.3
        t = clamp((y - 16.0) / 90.0)
        col = mix((0.62, 0.80, 0.94), (0.20, 0.30, 0.42), t ** 0.8)
        col = mix(col, (0.98, 0.86, 0.66), 0.35 * math.exp(-(math.hypot(x - 48.0, y - 44.0) / 18.0) ** 2))
        return d, 0.2 * sky.fbm(x / 8, y / 8, 2), col, 0.1

    PK = [(64.0, 38.0, 22.0), (46.0, 54.0, 17.0), (82.0, 52.0, 18.0)]

    def mountains(x, y):
        best, z = 99.0, 0.0
        for (px, py, hw) in PK:
            half = hw * clamp((y - py) / (86.0 - py)) ** 0.9 * 1.0
            dd = max(abs(x - px) - half, py - y, y - 86.0)
            if dd < best:
                best = dd
                z = 3.0 - 0.25 * (x - px) + 2.0 * clamp(-dd / 4.0)
                pk = (px, py, hw)
        px, py, hw = pk if best < 99 else PK[0]
        col = mix(SLATE, STONE, 0.4)
        line = py + (86.0 - py) * 0.38 + 1.6 * math.sin((x - px) * 0.7)
        snow = smoothstep(line + 1.0, line - 1.0, y)
        col = mix(col, SNOW, snow)
        return best, z + 0.5 * snow, col, 0.2 + 0.5 * snow

    def river(x, y):
        yy = 88.0 + 2.2 * math.sin((x - 40.0) / 7.0)
        d = max(abs(y - yy) - 3.0, math.hypot(x - cx, y - cy) - 48.3)
        return d, 1.4 * clamp(-d / 2.0) + 3.0, RIVER, 1.0

    def antlers(x, y):
        best, z = 99.0, 0.0
        X = x if x < cx else 128.0 - x
        # the beam: from the bottom (40, 100) up and out to (26, 44), its tines curving in over the peaks
        parts = [(42.0, 102.0, 24.0, 42.0, 4.2, -9.0), (31.0, 74.0, 44.0, 62.0, 2.6, 3.0), (27.0, 58.0, 40.0, 40.0, 2.4, 3.0),
                 (24.0, 44.0, 32.0, 24.0, 2.2, 3.5), (34.0, 88.0, 46.0, 80.0, 2.2, 2.0)]
        for (ax, ay, bx, by, r0, bend) in parts:
            dd, zz = tip_shape(X, y, ax, ay, bx, by, r0, bend)
            if dd < best:
                best, z = dd, zz
        col = mix(BONE, BONE_DEEP, 0.15 + 0.15 * GRAIN2.fbm(X / 8, y / 8, 2))
        return best, z, col, 0.5

    def beads(x, y):
        best, z = 99.0, 0.0
        for a in (0.0, 90.0, 180.0, 270.0):
            bx, by = cx + 54.0 * math.cos(math.radians(a)), cy + 54.0 * math.sin(math.radians(a))
            dd = math.hypot(x - bx, y - by)
            if dd - 3.6 < best:
                best = dd - 3.6
                z = 3.6 * math.sqrt(max(0.0, 1 - (dd / 3.6) ** 2)) + 3.0
        return best, z, RIVER, 1.0

    img = Image(s, s)
    for fn, kw, sh in ((disc, dict(gain=0.6, spec=0.0), None), (mountains, dict(gain=1.1, spec=0.3), (1.0, 1.4, 1.0, 0.5)),
                       (river, dict(gain=1.1, spec=0.9, gloss=40), (0.6, 0.8, 0.6, 0.4)),
                       (antlers, dict(gain=1.0, spec=0.35), (1.2, 1.6, 1.0, 0.6)), (bone_ring, dict(gain=1.0, spec=0.4), None),
                       (ring, dict(gain=1.0, spec=0.3), (1.4, 2.0, 1.3, 0.6)), (beads, dict(gain=1.2, spec=1.0, gloss=40), (0.8, 1.0, 0.6, 0.5))):
        part = surf(s, s, fn, ss=2, **kw)
        if sh:
            cast(img, part, (sh[0], sh[1]), sh[2], sh[3], clip=False)
        else:
            layer(img, part)
    return img.save("crest.png")


def glow():
    s = 128
    img = white(s, s)
    return field(img, lambda x, y: math.exp(-(math.hypot(x - 64, y - 64) / 24.0) ** 2)
                 * (1 - smoothstep(50.0, 62.0, math.hypot(x - 64, y - 64)))).save("glow.png")


# --- The totem (totem.png, totem_glow.png) ----------------------------------------------------------------------------
# totem.png 64 x 256: a slender carved cedar totem of this theme's own figures, standing on a slate plinth (its foot at
# y 252): an eagle with spread wings at its crown (its head at (32, 40), the wings out to x 5 and 59), a bear's head
# below (y 112 to 160), the pole between banded with carved chevrons and ochre paint; their eyes inlaid turquoise
# (TOTEM_EYES). totem_glow.png the eyes' light alone (white, for ADD).

TOTEM_EYES = [(28.6, 38.0, 1.7), (35.4, 38.0, 1.7), (26.0, 134.0, 2.2), (38.0, 134.0, 2.2)]


def totem():
    w, h = 64, 256
    wn = Noise(33401, 8, 16)

    def plinth(x, y):
        d = sd_box(x, y, 32.0, 244.0, 15.0, 8.0, 2.0)
        z = 2.0 * clamp(-d / 3.0) ** 0.7 + 0.3 * wn.fbm(x / 3, y / 3, 2)
        st = math.exp(-((y - 241.0) / 0.6) ** 2)
        return d, z - 0.5 * st, mix(SLATE, STONE, 0.5 + 0.2 * wn.fbm(x / 6, y / 6, 2)), 0.3

    def pole(x, y):
        # the pole, the bear's head, the eagle's body and wings: one carved shape
        d = max(abs(x - 32.0) - 8.0, 30.0 - y, y - 237.0)
        # the bear: a broad rounded head with ears and a muzzle
        dh = sd_box(x, y, 32.0, 136.0, 14.0, 20.0, 9.0)
        for ex in (20.0, 44.0):
            dh = smin(dh, math.hypot(x - ex, y - 116.0) - 5.0, 3.0)
        d = smin(d, dh, 4.0)
        # the eagle: a body and head, the wings spread out and a little up, their lower edges notched as feathers
        db = sd_ellipse(x, y, 32.0, 50.0, 8.5, 16.0)
        dhd = math.hypot(x - 32.0, y - 38.0) - 7.0
        wing = 99.0
        for sg in (-1, 1):
            X = (x - 32.0) * sg
            if X < 0:
                continue
            top = 46.0 - X * 0.35
            bot = 62.0 - X * 0.15 - 4.0 * abs(math.sin(X * 0.42)) * smoothstep(6.0, 14.0, X)
            dw = max(top - y, y - bot, X - 27.0 + 0.3 * (y - top))
            wing = min(wing, dw)
        d = smin(d, smin(smin(db, dhd, 3.0), wing, 3.0), 2.0)
        z = 2.6 * clamp(-d / 4.0) ** 0.6
        col, g = cedar(x, y, along_y=True)
        z += 0.4 * g
        # chevron bands on the pole, ochre paint between them
        if 70.0 < y < 236.0 and abs(x - 32.0) < 8.5 and not (108.0 < y < 160.0):
            yy = (y - 70.0) % 18.0
            dn = abs(yy - 9.0 - abs(x - 32.0) * 0.45)
            z -= 0.8 * math.exp(-(dn / 0.7) ** 2)
            col = mix(col, scale3(CEDAR_DEEP, 0.7), 0.5 * cover(dn - 0.5, 0.6))
            col = mix(col, OCHRE, 0.45 * smoothstep(2.5, 1.5, abs(yy - 14.0)))
        # the bear's muzzle, nose and brows
        dm = sd_ellipse(x, y, 32.0, 146.0, 7.5, 6.0)
        z += 1.4 * clamp(-dm / 3.0) ** 0.6
        col = mix(col, scale3(CEDAR_DEEP, 0.6), cover(math.hypot(x - 32.0, y - 143.0) - 2.4, 0.7))
        for ex in (26.0, 38.0):
            z -= 0.7 * math.exp(-((math.hypot(x - ex, y - 131.0) - 4.0) / 0.7) ** 2) * (1 if y < 133.0 else 0)
            col = mix(col, OCHRE, 0.5 * cover(math.hypot(x - ex, y - 116.0) - 2.6, 0.7))
        # the eagle's beak in ochre, the wing feathers' carved lines
        dbk = sd_ellipse(x, y, 32.0, 45.5, 2.4, 3.8)
        col = mix(col, OCHRE, cover(dbk, 0.7))
        z += 0.8 * cover(dbk, 0.7)
        if 40.0 < y < 64.0 and abs(x - 32.0) > 9.0:
            fl = abs(((abs(x - 32.0) - 9.0) % 4.5) - 2.25)
            z -= 0.5 * math.exp(-(fl / 0.5) ** 2) * smoothstep(48.0, 54.0, y)
            col = mix(col, scale3(CEDAR, 1.15), 0.25 * smoothstep(52.0, 44.0, y))
        return d, z, col, 0.3

    def eyes(x, y):
        best, z = 99.0, 0.0
        for (ex, ey, r) in TOTEM_EYES:
            dd = math.hypot(x - ex, y - ey)
            if dd - r < best:
                best = dd - r
                z = r * math.sqrt(max(0.0, 1 - (dd / r) ** 2)) + 3.0
        return best, z, RIVER, 1.0

    img = Image(w, h)
    for fn, kw, sh in ((plinth, dict(gain=1.0, spec=0.3), (1.2, 1.6, 1.0, 0.5)), (pole, dict(gain=1.05, spec=0.25), (1.4, 2.0, 1.2, 0.5)),
                       (eyes, dict(gain=1.2, spec=1.0, gloss=40), None)):
        part = surf(w, h, fn, ss=2, **kw)
        if sh:
            cast(img, part, (sh[0], sh[1]), sh[2], sh[3], clip=True)
        else:
            layer(img, part)
    return img.save("totem.png")


def totem_glow():
    img = white(64, 256)

    def fn(x, y):
        a = 0.0
        for (ex, ey, r) in TOTEM_EYES:
            dd = math.hypot(x - ex, y - ey)
            a = max(a, cover(dd - r, 0.8) + 0.5 * math.exp(-(dd / (r * 1.6)) ** 2) + 0.18 * math.exp(-(dd / (r * 3.2)) ** 2))
        return clamp(a)

    return field(img, fn).save("totem_glow.png")


# --- The eagle (eagle.png) --------------------------------------------------------------------------------------------
# eagle.png 128 x 64: a great eagle gliding, wings spread wide (tip to tip x 6 to 122), primaries fingered at the tips,
# a pale head toward the left (its way), a pale fanned tail; dark brown, lit from the top left; one coverage mask.

def eagle():
    w, h = 128, 64
    wn = Noise(33501, 16, 8)

    def sample(x, y):
        d = sd_ellipse(x, y, 63.0, 33.0, 18.0, 6.0)
        dhd = math.hypot(x - 45.0, y - 31.5) - 5.0
        d = smin(d, dhd, 3.0)
        # the tail: a short fan behind (right), joined to the body
        dt = max(sd_ellipse(x, y, 84.0, 33.5, 9.0, 4.6), 76.0 - x)
        d = smin(d, dt, 3.0)
        # the wings: long and gently raised, broad at the shoulder, tapering to a rounded tip
        for sg in (-1, 1):
            X = (x - 62.0) * sg
            if X < -4:
                continue
            ctr = 30.5 - 0.14 * X - 0.0022 * X * X
            th = 6.5 * (1 - clamp(X / 60.0) ** 1.6) + 1.2
            dw = max(abs(y - ctr - 1.2) - th, X - 58.0)
            dw = smin(dw, math.hypot(X - 57.0, y - ctr - 1.0) - 1.6, 1.5) if X > 50 else dw
            d = smin(d, dw, 2.5)
        z = 2.4 * clamp(-d / 4.0) ** 0.6 + 0.4 * wn.fbm(x / 4, y / 4, 2)
        col = (0.26, 0.17, 0.10)
        col = mix(col, (0.38, 0.27, 0.16), 0.45 * smoothstep(33.0, 25.0, y))
        # the flight feathers' carved lines along the wings' trailing edge
        if abs(x - 62.0) > 14:
            fl = abs((abs(x - 62.0) % 3.4) - 1.7)
            col = mix(col, (0.16, 0.10, 0.06), 0.4 * math.exp(-(fl / 0.5) ** 2) * smoothstep(30.0, 35.0, y))
        head = cover(dhd - 0.8, 1.5)
        tail = cover(dt, 1.2) * smoothstep(76.0, 80.0, x)
        col = mix(col, (0.92, 0.9, 0.84), max(head, tail))
        col = mix(col, OCHRE, cover(sd_ellipse(x, y, 39.5, 32.4, 2.4, 1.2), 0.6))
        return d, z, col, 0.3

    img = surf(w, h, sample, ss=2, gain=1.0, spec=0.25)
    return img.save("eagle.png")


# --- Far peaks and the falls (peaks.png, falls_glow.png) ----------------------------------------------------------------
# peaks.png 128 x 64: far snowy peaks at the feather's foot (standing on the canvas's bottom), hazy blue slate, their
# faces toward the light paler, snow above a ragged line; a thin waterfall falling between the two tallest (x 61, y 30
# to 62). falls_glow.png the waterfall's light alone (white, for ADD), with a little mist at its foot.

FALLS = (61.0, 30.0, 62.0)


def ridge(x):
    pk = [(20.0, 30.0, 16.0), (46.0, 12.0, 22.0), (80.0, 7.0, 26.0), (108.0, 26.0, 18.0)]
    y = 99.0
    which = 0
    for i, (px, py, hw) in enumerate(pk):
        yy = py + abs(x - px) * (64.0 - py) / (hw * 2.6)
        if yy < y:
            y, which = yy, i
    y = max(y, 70.0 - min(x, 128.0 - x) * 1.6)
    return y, pk[which]


def peaks():
    w, h = 128, 64
    rn = Noise(33601, 32, 16)

    def sample(x, y):
        r, (px, py, hw) = ridge(x)
        r += 1.6 * rn.fbm(x / 4, 0.5, 2)
        d = r - y
        lit = 0.18 - 0.30 * smoothstep(-1.5, 1.5, x - px)
        haze = clamp((y - r) / 40.0)
        col = mix((0.48, 0.56, 0.68), (0.26, 0.31, 0.40), haze)
        col = scale3(col, 1 + lit)
        snowline = py + (64.0 - py) * 0.36 + 3.0 * rn.fbm(x / 6, y / 6 + 3, 2) + 3.0 * abs(math.sin((x - px) * 0.5))
        sn = smoothstep(snowline + 1.0, snowline - 1.0, y)
        col = mix(col, mix(SNOW, SKY, 0.25 if x >= px else 0.0), sn)
        # the waterfall
        fx, fy0, fy1 = FALLS
        fall = cover(abs(x - fx - 0.6 * math.sin(y * 0.3)) - 0.8, 0.7) * smoothstep(fy0, fy0 + 3.0, y)
        col = mix(col, (0.86, 0.95, 1.0), 0.8 * fall)
        return d, 0.0, col, 0.0

    img = surf(w, h, sample, ss=2, gain=0.0, spec=0.0)
    # the foot fades a little into the feather
    for y in range(h):
        k = 1 - 0.25 * smoothstep(56.0, 64.0, y + 0.5)
        for x in range(w):
            img.a[y * w + x] *= k
    return img.save("peaks.png")


def falls_glow():
    w, h = 128, 64
    img = white(w, h)
    fx, fy0, fy1 = FALLS

    def fn(x, y):
        if y < fy0 - 2:
            return 0.0
        d = abs(x - fx - 0.6 * math.sin(y * 0.3))
        a = line_light(d, 0.7, 2.2, 0.4) * smoothstep(fy0 - 1.0, fy0 + 3.0, y)
        a += 0.5 * math.exp(-(math.hypot((x - fx) / 2.2, y - 60.0) / 3.0) ** 2)
        return clamp(a) * (1 - smoothstep(61.0, 63.5, y))

    return field(img, fn).save("falls_glow.png")


# --- Small lights and bits (glint.png, ember.png, petal.png, needle.png) --------------------------------------------------

def star(s, arm, core, halo, rays=0.85, diag=0.3, cut=None):
    img = white(s, s)
    c = s / 2
    cut = cut or c - 1

    def fn(x, y):
        X, Y = x - c, y - c
        d = math.hypot(X, Y)
        st_ = math.exp(-(abs(X) * abs(Y)) / (arm * 0.22)) * math.exp(-(d / arm) ** 2)
        dg = diag * math.exp(-(abs(X + Y) * abs(X - Y)) / (arm * 0.33)) * math.exp(-(d / (arm * 0.5)) ** 2)
        a = rays * st_ + dg + math.exp(-(d / core) ** 2) + halo[0] * math.exp(-(d / halo[1]) ** 2)
        return clamp(a) * (1 - smoothstep(cut - 2.5, cut, d))

    return field(img, fn)


def glint():
    return star(32, 9.0, 1.6, (0.12, 5.0)).save("glint.png")


def ember():
    img = white(32, 32)

    def fn(x, y):
        d = math.hypot(x - 16, y - 16)
        return clamp(cover(d - 1.5, 0.9) + 0.5 * math.exp(-(d / 3.2) ** 2) + 0.2 * math.exp(-(d / 7.0) ** 2)) \
            * (1 - smoothstep(12.5, 15.0, d))

    return field(img, fn).save("ember.png")


def petal():
    """32, its own colour: a spring petal, rounded with a notch at its tip, pale blush pink, lit from the top left."""
    def sample(x, y):
        lx, ly = x - 16.0, y - 16.0
        c, s_ = math.cos(math.radians(30)), math.sin(math.radians(30))
        u, v = lx * c + ly * s_, -lx * s_ + ly * c
        d = sd_ellipse(u, v, 0.0, 1.0, 6.5, 10.0)
        d = max(d, -(math.hypot(u, v + 11.5) - 2.6))
        z = 2.0 * clamp(-d / 4.0) ** 0.6 - 0.5 * math.exp(-(u / 1.0) ** 2) * smoothstep(-6.0, 8.0, v)
        col = mix((1.0, 0.95, 0.96), (0.93, 0.66, 0.74), clamp((v + 4.0) / 14.0))
        return d, z, col, 0.5

    return surf(32, 32, sample, ss=2, gain=0.9, spec=0.3).save("petal.png")


def needle():
    """32, its own colour: a pair of pine needles from one sheath, dark green, a fine light along them."""
    def sample(x, y):
        best = 99.0
        for (bx, by) in ((25.0, 5.0), (29.0, 10.0)):
            dd = sd_segment(x, y, 7.0, 25.0, bx, by) - 0.9 * (1 - 0.6 * clamp((25.0 - y) / 20.0))
            best = min(best, dd)
        ds = sd_segment(x, y, 5.5, 26.5, 8.0, 23.5) - 1.3
        d = min(best, ds)
        col = mix((0.22, 0.40, 0.20), (0.40, 0.58, 0.30), 0.3)
        col = mix(col, (0.40, 0.26, 0.15), cover(ds, 0.7))
        return d, 1.2 * clamp(-d / 1.0), col, 0.5

    return surf(32, 32, sample, ss=2, gain=1.0, spec=0.4).save("needle.png")


# --- Controls (tab.png, tab_selected.png, button*.png, edge.png, line.png) ------------------------------------------------

def plate_img(w, h, outer, colfn, bevel=2.4, rim=None, rim_w=1.6, spec=0.25):
    """A bevelled plate (outer its signed distance), coloured by colfn(x, y) -> (colour, height), and a rim round it."""
    def body(x, y):
        d = outer(x, y)
        col, zz = colfn(x, y)
        z = 1.8 * clamp(-d / bevel) ** 0.7 + zz
        return d, z, col, 0.4

    img = surf(w, h, body, ss=2, gain=1.0, spec=spec)
    if rim:
        def rimf(x, y):
            d = outer(x, y)
            dd = max(d, -(d + rim_w))
            e = (d + rim_w / 2) / (rim_w / 2)
            return dd, 1.4 * math.sqrt(max(0.0, 1 - e * e)) + 2.0, rim(x, y), 0.6

        layer(img, surf(w, h, rimf, ss=2, gain=1.1, spec=0.45))
    return img


TAB_PTS = (bezier((1.0, 16.0), (3.5, 8.0), (9.0, 2.5), (17.0, 1.0), 12) + [(127.0, 1.0), (127.0, 31.0), (17.0, 31.0)]
           + bezier((17.0, 31.0), (9.0, 29.5), (3.5, 24.0), (1.0, 16.0), 12)[1:-1])


def tab_outer(x, y):
    return sd_poly(x, y, TAB_PTS)


def tabs():
    def wood(x, y):
        col, g = cedar(x, y, along_y=False, deep=0.15)
        return col, 0.4 * g

    img = plate_img(128, 32, tab_outer, wood, rim=lambda x, y: mix(CEDAR_DEEP, CEDAR, 0.4), rim_w=1.2)
    # a carved peak near its tip
    tint_in(img, lambda x, y: cover(max(abs(x - 9.0) - (y - 11.0) * 0.55, 11.0 - y, y - 20.0), 0.7), SNOW, 0.5, 0.25, 0.6)
    img.save("tab.png")
    sn = Noise(33701, 32, 8)

    def stone(x, y):
        v = sn.fbm(x / 6, y / 4, 2)
        return mix((0.05, 0.27, 0.30), (0.16, 0.48, 0.50), clamp(0.35 + 0.3 * v - 0.25 * (y - 16) / 16)), 0.3 * v

    sel = plate_img(128, 32, tab_outer, stone, bevel=2.6, rim=lambda x, y: mix(BONE, BONE_DEEP, 0.2), rim_w=2.2, spec=0.5)
    tint_in(sel, lambda x, y: cover(max(abs(x - 10.0) - (y - 10.0) * 0.6, 10.0 - y, y - 21.0), 0.7), SNOW, 0.8, 0.2, 0.8)
    return sel.save("tab_selected.png")


BUTTON_PTS = [(0.5, 7.0), (7.0, 0.5), (121.0, 0.5), (127.5, 7.0), (127.5, 25.0), (121.0, 31.5), (7.0, 31.5), (0.5, 25.0)]


def button_outer(x, y):
    return sd_poly(x, y, BUTTON_PTS)


def buttons():
    for name, col, rim in (("button.png", (0.70, 0.45, 0.20), BONE), ("button_plain.png", (0.24, 0.25, 0.27), STONE),
                           ("button_danger.png", EMBER, (0.78, 0.55, 0.30))):
        def colfn(x, y, col=col):
            return scale3(col, 1.0 - 0.12 * (y - 16) / 16), 0.0

        img = plate_img(128, 32, button_outer, colfn, bevel=2.6, rim=lambda x, y, rim=rim: rim, rim_w=1.5, spec=0.3)
        # a small carved peak at each end (outside the stretched middle)
        for cx in (6.0, 122.0):
            tint_in(img, lambda x, y, cx=cx: cover(max(abs(x - cx) - (y - 11.5) * 0.5, 11.5 - y, y - 20.0), 0.6), SNOW, 0.7,
                    0.2, 0.7)
        img.save(name)


def line():
    w, h = 64, 16
    img = white(w, h)

    def fn(x, y):
        d = abs(y - 8.0)
        a = cover(d - 0.7, 0.6) + 0.35 * math.exp(-(d / 2.0) ** 2)
        for c in (16.0, 48.0):
            # a small peak standing on the line
            dd = max(abs(x - c) - (y - 5.0) * 0.9, 5.0 - y, y - 8.0)
            a += cover(dd, 0.7) + 0.3 * math.exp(-(max(dd, 0.0) / 2.5) ** 2)
        return clamp(a)

    return field(img, fn).save("line.png")


def edge():
    w, h = 64, 16
    img = white(w, h)
    n1, n2 = Noise(33801, 16, 4), Noise(33802, 32, 8)

    def fn(x, y):
        depth = 5.0 + 3.0 * n1.fbm(x / 4, 0.5, 2)
        a = clamp(1 - y / depth) ** 1.4 * (0.85 + 0.15 * n2.fbm(x / 2, y / 2, 2))
        a += 0.25 * math.exp(-(y / (depth * 1.4)) ** 2)
        return clamp(a) * (1 - smoothstep(10.0, 15.5, y))

    return field(img, fn).save("edge.png")


# --- Checks ---------------------------------------------------------------------------------------------------------

FILES = {"body.png": (256, 256), "frame.png": (64, 256), "frame_outer.png": (64, 256), "river_side.png": (64, 256),
         "river_side_outer.png": (64, 256), "top.png": (256, 64), "beads.png": (256, 64), "base.png": (256, 32),
         "corner_tl.png": (64, 64), "corner_tr.png": (64, 64), "corner_bl.png": (64, 64), "corner_br.png": (64, 64),
         "crest.png": (128, 128), "glow.png": (128, 128), "totem.png": (64, 256), "totem_glow.png": (64, 256),
         "eagle.png": (128, 64), "peaks.png": (128, 64), "falls_glow.png": (128, 64),
         "mote.png": (32, 32), "glint.png": (32, 32), "ember.png": (32, 32), "flake.png": (32, 32), "petal.png": (32, 32),
         "needle.png": (32, 32), "tab.png": (128, 32), "tab_selected.png": (128, 32), "button.png": (128, 32),
         "button_plain.png": (128, 32), "button_danger.png": (128, 32), "edge.png": (64, 16), "line.png": (64, 16),
         "beam.png": (256, 64), "tip.png": (64, 64), "burr.png": (128, 128), "tine.png": (64, 128), "palm.png": (256, 128),
         "runes.png": (256, 64), "glow_line.png": (256, 32), "puff.png": (256, 256), "puff2.png": (256, 256),
         "powder.png": (128, 128), "rock_1.png": (64, 64), "rock_2.png": (64, 64), "rock_3.png": (64, 64),
         "drift.png": (256, 128), "dust.png": (64, 64)}

WHITE = ["river_side.png", "river_side_outer.png", "beads.png", "glow.png", "totem_glow.png", "falls_glow.png", "mote.png",
         "glint.png", "ember.png", "flake.png", "edge.png", "line.png", "runes.png", "glow_line.png", "powder.png", "dust.png"]


def report(label, good):
    print("  %s%s" % (label, "" if good else "  <-- FAILS"))
    return good


def check_files():
    """Every file named in FILES and nothing else, each its size, 8-bit RGBA (colour type 6), sides powers of two."""
    ok = True
    have = sorted(os.listdir(OUT))
    if have != sorted(FILES):
        print("  files: expected %s, found %s  <-- FAILS" % (sorted(FILES), have))
        ok = False
    for name, (w, h) in sorted(FILES.items()):
        if name not in have:
            continue
        with open(os.path.join(OUT, name), "rb") as f:
            head = f.read(29)
        fw, fh, depth, ctype = struct.unpack(">IIBB", head[16:26])
        good = (fw, fh) == (w, h) and depth == 8 and ctype == 6 and fw & (fw - 1) == 0 and fh & (fh - 1) == 0
        if not good:
            print("  file %-16s %d x %d, depth %d, colour type %d  <-- FAILS" % (name, fw, fh, depth, ctype))
            ok = False
    print("  files: %d, each its size, power of two, 8-bit RGBA%s" % (len(have), "" if ok else "  <-- FAILS"))
    return ok


def check_seam(name, across):
    """A tiled file's last column (across) or row (down) runs on into its first no more sharply than its neighbours
    inside do."""
    w, h, px = read_rgba(name)
    if across:
        lines = [[px[y * w + x] for y in range(h)] for x in range(w)]
    else:
        lines = [px[y * w:(y + 1) * w] for y in range(h)]

    def step(a, b):
        ds = [max(abs(p[c] - q[c]) for c in range(4)) for p, q in zip(a, b)]
        return max(ds), sum(ds) / len(ds)

    inside = [step(lines[i], lines[i + 1]) for i in range(len(lines) - 1)]
    in_max = max(s[0] for s in inside)
    in_worst = max(s[1] for s in inside)
    wrap_max, wrap_mean = step(lines[-1], lines[0])
    ok = wrap_max <= in_max and wrap_mean <= in_worst
    return report("seam %-20s %-6s wrap max %3d mean %6.2f | inside max %3d, worst pair mean %6.2f" % (
        name, "across" if across else "down", wrap_max, wrap_mean, in_max, in_worst), ok)


def check_edges(name, open_sides=(), limit=10):
    """Nothing reaches an edge it should not: its outermost rows and columns all but clear."""
    w, h, px = read_rgba(name)
    sides = {"top": [px[x][3] for x in range(w)], "bottom": [px[(h - 1) * w + x][3] for x in range(w)],
             "left": [px[y * w][3] for y in range(h)], "right": [px[y * w + w - 1][3] for y in range(h)]}
    ok = True
    for side, vals in sides.items():
        if side in open_sides:
            continue
        if max(vals) > limit:
            print("  edge %-16s reaches its %s edge (alpha %d)  <-- FAILS" % (name, side, max(vals)))
            ok = False
    return ok


def check_middle(name, x0=12, x1=116):
    """A three-piece button's middle (x0 to x1) is the same in every column, so it can stretch."""
    w, h, px = read_rgba(name)
    worst = 0
    for y in range(h):
        row = px[y * w + x0:y * w + x1 + 1]
        worst = max(worst, max(max(abs(p[c] - row[0][c]) for c in range(4)) for p in row))
    return report("middle %-16s columns %d..%d, max difference along a row %d" % (name, x0, x1, worst), worst <= 2)


def check_white(name):
    w, h, px = read_rgba(name)
    worst = max(255 - min(p[0], p[1], p[2]) for p in px)
    return report("white %-20s darkest channel %d below white" % (name, worst), worst == 0)


def stats(name):
    w, h, px = read_rgba(name)
    ta = sum(p[3] for p in px) or 1
    r = sum(p[0] * p[3] for p in px) / ta / 255
    g = sum(p[1] * p[3] for p in px) / ta / 255
    b = sum(p[2] * p[3] for p in px) / ta / 255
    return (r, g, b), 0.3 * r + 0.59 * g + 0.11 * b, ta / 255 / (w * h)


def check_engine():
    """The antler's canvas geometry (the engine's numbers) and the drift's."""
    ok = True
    w, h, px = read_rgba("beam.png")
    y0, y1 = int(round(BY0)), int(round(BY1))
    inner = min(px[y * w + x][3] for y in range(y0 + 1, y1 - 1) for x in range(w))
    outer = max(px[y * w + x][3] for y in list(range(0, y0 - 1)) + list(range(y1 + 1, h)) for x in range(w))
    rows = [[px[y * w + x][3] for x in range(w)] for y in (y0, y1 - 1)]
    flat = max(max(r) - min(r) for r in rows)
    ok &= report("beam.png bone on the band y %.1f..%.1f: least alpha inside %d, most outside %d, edge rows even "
                 "(spread %d)" % (BY0, BY1, inner, outer, flat), inner == 255 and outer <= 2 and flat <= 3)
    ok &= check_seam("beam.png", True)
    tw, th, tp = read_rgba("tip.png")
    diff = max(max(abs(tp[y * tw][c] - px[y * w][c]) for c in range(4)) for y in range(th))
    ok &= report("tip.png column 0 is beam.png's column 0 (largest channel step %d)" % diff, diff <= 6)
    mid = int(BMID)
    reach = max(x for x in range(tw) if tp[mid * tw + x][3] > 128) + 1
    beyond = max(tp[y * tw + x][3] for y in range(th) for x in range(int(TIP_END * 64) + 2, tw))
    ok &= report("tip.png point at x %d (TipEnd %.1f), clear past it (alpha %d)" % (reach, TIP_END * 64, beyond),
                 abs(reach - TIP_END * 64) <= 1.5 and beyond <= 2)
    ok &= check_edges("tip.png", ("left",))
    rw, rh, rp = read_rgba("runes.png")
    out_r = max(rp[y * rw + x][3] for y in list(range(0, y0 - 1)) + list(range(y1 + 1, rh)) for x in range(rw))
    ok &= report("runes.png only on the band (most alpha outside %d)" % out_r, out_r <= 2)
    ok &= check_seam("runes.png", True)
    nw, nh, np_ = read_rgba("tine.png")
    bottom = [np_[(nh - 1) * nw + x][3] for x in range(nw)]
    span = [x for x in range(nw) if bottom[x] > 128]
    top = min(y for y in range(nh) if any(np_[y * nw + x][3] > 128 for x in range(nw)))
    ok &= report("tine.png root across the bottom x %d..%d (at least 0.25..0.75: 16..48), its point at y %d (%.1f)" % (
        span[0], span[-1] + 1, top, TINE_TIP * nh), span[0] <= 16 and span[-1] + 1 >= 48 and min(bottom[16:48]) == 255
                 and abs(top - TINE_TIP * nh) <= 2.5)
    ok &= check_edges("tine.png", ("bottom",))
    pw, ph, pp = read_rgba("palm.png")
    col0 = [pp[y * pw][3] for y in range(ph)]
    r0, r1 = 64 - PALM_ROOT * 128, 64 + PALM_ROOT * 128
    root = [y for y in range(ph) if col0[y] > 128]
    ok &= report("palm.png root on the left middle y %d..%d (%.1f..%.1f)" % (root[0], root[-1] + 1, r0, r1),
                 abs(root[0] - r0) <= 1.5 and abs(root[-1] + 1 - r1) <= 1.5)
    ok &= check_edges("palm.png", ("left",))
    dw, dh, dp = read_rgba("drift.png")
    least = min(dp[(dh - 1) * dw + x][3] for x in range(dw))
    ok &= report("drift.png solid along its bottom (least alpha %d)" % least, least == 255)
    ok &= check_seam("drift.png", True)
    ok &= check_edges("drift.png", ("left", "right", "bottom"))
    return ok


def check():
    ok = check_files()
    for name, ways in (("body.png", (True, False)), ("frame.png", (False,)), ("frame_outer.png", (False,)),
                       ("river_side.png", (False,)), ("river_side_outer.png", (False,)), ("top.png", (True,)),
                       ("beads.png", (True,)), ("base.png", (True,)), ("line.png", (True,)), ("edge.png", (True,)),
                       ("glow_line.png", (True,))):
        for across in ways:
            ok &= check_seam(name, across)
    for name in ("crest.png", "glow.png", "mote.png", "glint.png", "ember.png", "flake.png", "petal.png", "needle.png",
                 "corner_tl.png", "corner_tr.png", "corner_bl.png", "corner_br.png", "totem.png", "totem_glow.png",
                 "eagle.png", "burr.png", "puff.png", "puff2.png", "powder.png", "rock_1.png", "rock_2.png", "rock_3.png",
                 "dust.png", "falls_glow.png"):
        ok &= check_edges(name)
    ok &= report("powder.png outer rows and columns fully clear", check_edges("powder.png", (), 0))
    for name, sides in (("top.png", ("left", "right")), ("beads.png", ("left", "right")), ("base.png", ("left", "right")),
                        ("frame.png", ("top", "bottom")), ("frame_outer.png", ("top", "bottom")),
                        ("river_side.png", ("top", "bottom")), ("river_side_outer.png", ("top", "bottom")),
                        ("line.png", ("left", "right")), ("edge.png", ("left", "right", "top")),
                        ("glow_line.png", ("left", "right")), ("peaks.png", ("bottom",))):
        ok &= check_edges(name, sides)
    for name in ("corner_tl.png", "corner_tr.png", "corner_bl.png", "corner_br.png"):
        w, h, px = read_rgba(name)
        lo, hi = int(CORNER_LO) + 1, int(CORNER_HI) - 1
        least = min(px[y * w + x][3] for y in range(lo, hi) for x in range(lo, hi))
        ok &= report("solid %-15s least alpha inside %d..%d: %d" % (name, lo, hi, least), least == 255)
    for name in ("button_plain.png", "button.png", "button_danger.png"):
        ok &= check_middle(name)
    for name in WHITE:
        ok &= check_white(name)
    col, lu, cov = stats("body.png")
    ok &= report("body.png  mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f" % (col[0], col[1], col[2], lu, cov),
                 0.06 < lu < 0.2 and cov > 0.99 and all(abs(col[c] - BODY_MEAN[c]) < 0.01 for c in range(3)))
    ok &= check_engine()
    return ok

MAKERS = [beam, tip, runes, burr, tine, palm, glow_line, puff, puff2, powder, rocks, drift, dust, flake, mote, body, frame,
          river_side, top, beads, base, corners, crest, glow, totem, totem_glow, eagle, peaks, falls_glow, glint, ember,
          petal, needle, tabs, buttons, line, edge]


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
