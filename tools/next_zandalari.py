#!/usr/bin/env python3
# Makes the Races - Zandalari Troll theme's art (a BetterBags Next theme): Dazar'alor at golden hour: gold ziggurats,
# polished jade, sun-bleached limestone, the turquoise South Seas, loa light; and the soar engine's art (the pyramid's
# tiers, treads and apex shrine, the Great Seal's two wheels, rays, a sunburst and a column of loa light; a gilded
# pterrordax beating its wings and its shadow; a wind streak, a leaf, motes, glints, gold flecks). See
# themes/next/Zandalari.lua for the research and what is this theme's own, and the "canvas geometry" blocks below for the
# numbers the engine reads from the theme's data. Lit from the top left, supersampled. Every random source is seeded: runs
# are byte-identical. Standard library only; the shared helpers (PNG, noise, height-field shading, checks) are
# tools/next_maghar.py's, copied.
# Run from the addon's root:
#   python3 tools/next_zandalari.py                    (everything, then the checks)
#   python3 tools/next_zandalari.py pterrordax tier    (only those)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "Zandalari")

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



def sd_taper(x, y, ax, ay, bx, by, ra, rb):
    """A capsule from a (radius ra) to b (radius rb): (distance, t along it)."""
    px, py, dx, dy = x - ax, y - ay, bx - ax, by - ay
    ll = dx * dx + dy * dy
    t = clamp((px * dx + py * dy) / ll) if ll > 1e-12 else 0.0
    return math.hypot(px - dx * t, py - dy * t) - (ra + (rb - ra) * t), t


def sd_chain(x, y, pts):
    """A tapered stroke through pts [(x, y, r), ...]: (distance, t 0..1 along it)."""
    best, bt = 99.0, 0.0
    n = len(pts) - 1
    for i in range(n):
        ax, ay, ra = pts[i]
        bx, by, rb = pts[i + 1]
        d, t = sd_taper(x, y, ax, ay, bx, by, ra, rb)
        if d < best:
            best, bt = d, (i + t) / n
    return best, bt


def smooth_chain(pts, n=6):
    """A Catmull-Rom curve through pts [(x, y, r)], n steps a span: a smooth limb or tail."""
    out = []
    m = len(pts)
    for i in range(m - 1):
        p0 = pts[max(0, i - 1)]
        p1, p2 = pts[i], pts[i + 1]
        p3 = pts[min(m - 1, i + 2)]
        for k in range(n):
            t = k / n
            t2, t3 = t * t, t * t * t
            out.append(tuple(0.5 * (2 * p1[c] + (-p0[c] + p2[c]) * t + (2 * p0[c] - 5 * p1[c] + 4 * p2[c] - p3[c]) * t2
                                    + (-p0[c] + 3 * p1[c] - 3 * p2[c] + p3[c]) * t3) for c in range(3)))
    out.append(pts[-1])
    return out



# --- Materials ------------------------------------------------------------------------------------------------------
# Colours at flat ground (shade_surface lights and darkens them): royal gold and its deep bronze, polished jade and its
# deep green, the obsidian-jade body stone, sun-bleached limestone, the turquoise South Seas, the golden-hour sky, loa
# light, scarlet lacquer, ivory.

BODY_MEAN = (0.06, 0.10, 0.09)
OBSIDIAN = (0.06, 0.10, 0.09)
GOLD = (0.96, 0.77, 0.32)
GOLD_LIGHT = (1.0, 0.90, 0.58)
GOLD_DEEP = (0.60, 0.40, 0.12)
BRONZE = (0.42, 0.27, 0.09)
JADE = (0.20, 0.64, 0.50)
JADE_LIGHT = (0.42, 0.82, 0.66)
JADE_DEEP = (0.07, 0.25, 0.19)
STONE = (0.78, 0.68, 0.50)
STONE_DEEP = (0.56, 0.47, 0.33)
SEA = (0.14, 0.62, 0.72)
SKY = (0.98, 0.70, 0.46)
SUN = (1.0, 0.90, 0.58)
SCARLET = (0.76, 0.18, 0.14)
IVORY = (0.98, 0.94, 0.82)
LEATHER = (0.16, 0.30, 0.24)
CLAW = (0.10, 0.09, 0.08)
SHADE = (0.02, 0.03, 0.03)

GRAIN = Noise(51001, 32, 16)
GRAIN2 = Noise(51002, 16, 16)


def gold_col(t):
    """Gold by a tone 0..1: deep bronze, gold, pale gold."""
    return mix(GOLD_DEEP, GOLD, clamp(t * 2)) if t < 0.5 else mix(GOLD, GOLD_LIGHT, clamp(t * 2 - 1))


def quad_bezier(p0, c, p1, n=12):
    out = []
    for i in range(n + 1):
        t = i / n
        u = 1 - t
        out.append((u * u * p0[0] + 2 * u * t * c[0] + t * t * p1[0], u * u * p0[1] + 2 * u * t * c[1] + t * t * p1[1]))
    return out


def bbox_of(pts, pad):
    xs = [p[0] for p in pts]
    ys = [p[1] for p in pts]
    return (min(xs) - pad, min(ys) - pad, max(xs) + pad, max(ys) + pad)


def inside_box(x, y, b):
    return b[0] <= x <= b[2] and b[1] <= y <= b[3]


# --- The gilded pterrordax (pterrordax.png, shadow.png) -----------------------------------------------------------------
# Canvas geometry (the engine's numbers): pterrordax.png 1024 x 256, four frames 256 square side by side, a gilded
# pterrordax (Pa'ku's kind) in profile facing right: frame 1 wings up, 2 level (a glide), 3 down, 4 half up. Its talons
# (where it grips the window) at (0.5, 0.86) of every frame (TALONS), its body's middle at (0.5, 0.5). One coverage mask:
# the far wing and far leg behind, the tail, body, neck, head (a long gilded beak and a crest swept back), the near leg,
# the near wing over all; jade body with gold bands, leathery wings painted gold along their leading and trailing edges.
# shadow.png 256 x 128: its shadow seen from below, wings spread, head to the right: soft, black, alpha.

PT = 256
TALONS = (0.5, 0.86)
SHOULDER = (136.0, 117.0)
HIP = (113.0, 180.0)
F_SHOULDER = (143.0, 111.0)
F_HIP = (123.0, 172.0)
# (near wrist, near tip, far wrist, far tip) for frames 1..4
WING_POSES = [
    ((120.0, 58.0), (62.0, 8.0), (134.0, 50.0), (100.0, 10.0)),
    ((100.0, 106.0), (12.0, 106.0), (110.0, 96.0), (40.0, 82.0)),
    ((152.0, 168.0), (102.0, 241.0), (148.0, 158.0), (72.0, 210.0)),
    ((112.0, 78.0), (36.0, 40.0), (126.0, 70.0), (74.0, 30.0)),
]


UPPER_BEAK = smooth_chain([(188.0, 96.0, 6.8), (206.0, 98.5, 5.3), (224.0, 102.5, 3.7), (238.0, 107.5, 2.3),
                           (246.0, 113.0, 1.3), (248.5, 118.5, 0.5)], 4)
LOWER_BEAK = smooth_chain([(188.0, 106.0, 5.0), (208.0, 108.0, 3.5), (226.0, 110.0, 2.2), (238.0, 111.0, 0.6)], 4)
# the backswept crest: broad at the skull, sweeping up and back to a point
CREST = smooth_chain([(183.0, 93.0, 8.0), (167.0, 82.0, 7.0), (151.0, 71.0, 5.0), (135.0, 62.0, 2.8),
                      (121.0, 55.5, 0.8)], 4)


class Wing:
    def __init__(self, s, h, w, t):
        self.s, self.h, self.w, self.t = s, h, w, t
        arm = quad_bezier(s, ((s[0] + w[0]) / 2 + (w[1] - s[1]) * 0.12, (s[1] + w[1]) / 2 - (w[0] - s[0]) * 0.12), w, 6)
        finger = quad_bezier(w, ((w[0] + t[0]) / 2 + (t[1] - w[1]) * 0.08, (w[1] + t[1]) / 2 - (t[0] - w[0]) * 0.08), t, 8)
        # the trailing edge: from the tip back to the leg, bowed in a little toward the wrist, scalloped between the
        # finger struts (each scallop a shallow arc in toward the wrist)
        c = ((t[0] + h[0]) * 0.5 * 0.86 + w[0] * 0.14, (t[1] + h[1]) * 0.5 * 0.86 + w[1] * 0.14)
        base = quad_bezier(t, c, h, 24)
        span = math.hypot(t[0] - h[0], t[1] - h[1])
        amp = min(4.5, span * 0.045)
        trail = []
        for i, (px, py) in enumerate(base):
            f = (i / 24.0 * 4.0) % 1.0
            off = amp * math.sin(math.pi * f) if 0 < i < 24 else 0.0
            vx, vy = w[0] - px, w[1] - py
            vl = math.hypot(vx, vy) or 1.0
            trail.append((px + vx / vl * off, py + vy / vl * off))
        self.lead = arm + finger[1:]
        self.poly = self.lead + trail[1:-1] + [h, ((s[0] + h[0]) / 2 + 4, (s[1] + h[1]) / 2 + 2)]
        self.trail = trail
        self.box = bbox_of(self.poly, 6)
        # finger struts (the wing's veins), faint, fanning from the wrist to the trailing edge
        self.veins = [(w, trail[k]) for k in (6, 12, 18)]
        self.finger = finger

    def sample(self, x, y):
        if not inside_box(x, y, self.box):
            return 99.0, 0.0, 0.0, 0.0
        d = sd_poly(x, y, self.poly)
        de = 99.0
        for i in range(1, len(self.lead)):
            a, b = self.lead[i - 1], self.lead[i]
            de = min(de, sd_segment(x, y, a[0], a[1], b[0], b[1]))
        dt = 99.0
        for i in range(1, len(self.trail)):
            a, b = self.trail[i - 1], self.trail[i]
            dt = min(dt, sd_segment(x, y, a[0], a[1], b[0], b[1]))
        dv = 99.0
        for a, b in self.veins:
            dv = min(dv, sd_segment(x, y, a[0], a[1], b[0], b[1]))
        return d, de, dt, dv

    def bone(self, x, y):
        """Distance to the long finger bone along the leading edge, from the wrist to the tip."""
        df = 99.0
        for i in range(1, len(self.finger)):
            a, b = self.finger[i - 1], self.finger[i]
            df = min(df, sd_segment(x, y, a[0], a[1], b[0], b[1]))
        return df


def ptero_parts(pose):
    nw, nt, fw, ft = WING_POSES[pose]
    near = Wing(SHOULDER, HIP, nw, nt)
    far = Wing(F_SHOULDER, F_HIP, fw, ft)
    # a thick thigh, the knee bent back, the shin and foot reaching forward and down
    leg = smooth_chain([(118.0, 130.0, 10.0), (110.0, 148.0, 8.5), (104.0, 164.0, 6.0), (110.0, 181.0, 4.4),
                        (118.0, 195.0, 3.5), (124.0, 203.0, 3.4)], 4)
    fleg = [(x + 9.0, y - 5.0, r * 0.9) for (x, y, r) in leg]
    # spread, hooked talons about the grip (TALONS): three forward, one behind
    toes = [smooth_chain([(124.0, 203.0, 2.8), (136.0, 206.5, 2.1), (144.0, 212.5, 1.6), (146.5, 220.0, 1.1),
                          (143.0, 225.5, 0.45)], 3),
            smooth_chain([(124.0, 203.0, 2.8), (131.0, 210.5, 2.1), (134.5, 218.0, 1.6), (133.0, 224.5, 1.0),
                          (128.5, 227.0, 0.45)], 3),
            smooth_chain([(123.0, 204.0, 2.6), (125.5, 212.0, 1.9), (125.0, 219.5, 1.3), (121.0, 224.0, 0.45)], 3),
            smooth_chain([(121.0, 203.0, 2.3), (114.5, 207.5, 1.7), (110.5, 213.5, 1.1), (112.5, 218.0, 0.45)], 3)]
    ftoes = [[(x + 9.0, y - 5.0, r * 0.9) for (x, y, r) in t] for t in toes]
    return near, far, leg, fleg, toes, ftoes


def ptero_sample(pose):
    near, far, leg, fleg, toes, ftoes = ptero_parts(pose)

    def fn(x, y):
        parts = []
        # far wing (behind everything), darker
        d, de, dt, dv = far.sample(x, y)
        if d < 3:
            col = mix(LEATHER, JADE_DEEP, 0.5)
            col = mix(col, GOLD_DEEP, cover(de - 2.2, 0.8) * 0.85)
            col = mix(col, GOLD_DEEP, cover(abs(dt - 3.2) - 0.7, 0.7) * 0.6)
            col = scale3(col, 0.62)
            parts.append((d, 1.0 + 1.5 * clamp(-d / 8.0) ** 0.5, col, 0.2, 0))
        # the far leg and talons
        if 92 < x < 162 and y > 112:
            d, t = sd_chain(x, y, fleg)
            for tt in ftoes:
                d = min(d, sd_chain(x, y, tt)[0])
            if d < 3:
                parts.append((d, 2.0 + 1.5 * clamp(-d / 2.0) ** 0.5, scale3(mix(JADE_DEEP, CLAW, 0.4), 0.7), 0.2, 0.5))
        # the tail and its gold vane
        if 44 < x < 108 and 120 < y < 146:
            d, t = sd_chain(x, y, [(104.0, 131.0, 5.5), (82.0, 134.0, 2.6), (62.0, 136.0, 1.3)])
            vane = sd_poly(x, y, [(64.0, 136.0), (57.0, 130.5), (49.0, 136.5), (57.0, 141.0)])
            if vane < d:
                d = vane
                col = gold_col(0.6)
                sh = 0.7
            else:
                col = mix(JADE, JADE_DEEP, 0.4 + 0.4 * t)
                sh = 0.35
            if d < 3:
                parts.append((d, 2.5 + 2.0 * clamp(-d / 3.0) ** 0.5, col, sh, 1))
        # body, neck and head: one smooth trunk
        if 90 < x < 252 and 46 < y < 150:
            db = sd_ell_rot(x, y, 126.0, 127.0, 34.0, 16.5, -8.0)
            dn, tn = sd_taper(x, y, 148.0, 120.0, 173.0, 104.0, 12.0, 8.5)
            dk = sd_ell_rot(x, y, 181.0, 99.0, 14.5, 10.5, -10.0)
            du, tu = sd_chain(x, y, UPPER_BEAK)
            dl, tl = sd_chain(x, y, LOWER_BEAK)
            dcr, tcr = sd_chain(x, y, CREST)
            trunk = smin(smin(db, dn, 5.0), dk, 4.0)
            d = min(smin(trunk, dcr, 2.0), min(du, dl))
            if d < 3:
                # what is this pixel: beak, crest, head, neck, body
                if min(du, dl) < trunk and min(du, dl) < dcr:
                    t = tu if du < dl else tl
                    col = gold_col(0.72 - 0.25 * t)
                    if dl < du:
                        col = scale3(col, 0.86)
                    # the mouth line between the two halves
                    mouth = abs(y - (103.2 + (x - 188.0) * 0.14))
                    col = mix(col, GOLD_DEEP, cover(mouth - 0.45, 0.6) * smoothstep(192.0, 198.0, x)
                              * (1 - smoothstep(234.0, 238.0, x)) * 0.9)
                    z = 4.0 + 2.0 * clamp(-min(du, dl) / 3.0) ** 0.5
                    parts.append((d, z, col, 0.8, 2))
                elif dcr < trunk:
                    # the crest: jade, a gold band along its upper edge
                    col = mix(JADE, JADE_DEEP, 0.3 + 0.5 * tcr)
                    up = -dcr
                    col = mix(col, gold_col(0.65), (1 - smoothstep(0.8, 2.0, up)) * 0.9)
                    col = mix(col, gold_col(0.7), smoothstep(0.72, 0.85, tcr))
                    parts.append((d, 4.5 + 1.6 * clamp(-dcr / 3.0) ** 0.5, col, 0.6, 2))
                else:
                    col = mix(JADE, JADE_LIGHT, clamp((118.0 - y) / 14.0) * 0.5)
                    # a paler belly
                    col = mix(col, mix(JADE_LIGHT, STONE, 0.4), smoothstep(128.0, 138.0, y) * 0.55)
                    # gold bands round the body and a gold collar
                    for bx in (114.0, 131.0):
                        col = mix(col, gold_col(0.6), cover(abs(x - bx + (y - 126.0) * 0.18) - 2.0, 0.7) * smoothstep(-1.0, 1.0, -db))
                    col = mix(col, gold_col(0.7), cover(abs(tn - 0.62) * 24.0 - 1.5, 0.7) * cover(dn, 1.0) * (1 - cover(db + 1, 1.0)))
                    # scales: a faint fine grain
                    g = GRAIN.fbm(x / 2.5, y / 2.5, 2)
                    z = 4.0 * clamp(-trunk / 9.0) ** 0.5 + 0.25 * g
                    parts.append((d, z, col, 0.35, 2))
        # the eye
        if 180 < x < 194 and 89 < y < 103:
            de = sd_ellipse(x, y, 187.0, 95.5, 2.8, 2.1)
            if de < 0.5:
                parts.append((de, 6.5, mix(SUN, GOLD, 0.3) if math.hypot(x - 187.4, y - 95.5) > 1.1 else CLAW, 1.0,
                              2.6))
        # the near leg and its talons
        if 92 < x < 156 and y > 112:
            d, t = sd_chain(x, y, leg)
            col = mix(JADE, JADE_DEEP, 0.15 + 0.6 * t)
            # a gold anklet
            col = mix(col, gold_col(0.6), cover(abs(t - 0.82) * 60.0 - 1.6, 0.7))
            z = 3.0 + 3.0 * clamp(-d / 6.0) ** 0.5
            for tt in toes:
                dd, ttt = sd_chain(x, y, tt)
                if dd < d:
                    # a gold sheath at the toe's root, a dark hooked claw
                    d, col = dd, mix(gold_col(0.55), CLAW, smoothstep(0.3, 0.5, ttt))
                    z = 3.5 + 1.2 * clamp(-dd / 1.5) ** 0.5
            if d < 3:
                parts.append((d, z, col, 0.5, 2.5))
        # the near wing over all
        d, de, dt, dv = near.sample(x, y)
        if d < 3:
            g = GRAIN2.fbm(x / 5.0, y / 5.0, 2)
            col = mix(LEATHER, JADE_DEEP, 0.35 + 0.2 * g)
            col = mix(col, scale3(LEATHER, 0.7), cover(dv - 0.8, 0.8) * 0.6)
            col = mix(col, gold_col(0.62), cover(de - 2.6, 0.7))
            col = mix(col, gold_col(0.55), cover(abs(dt - 3.0) - 0.75, 0.7) * 0.9)
            # the long finger bone: a raised ridge along the leading edge
            fb = near.bone(x, y)
            col = mix(col, gold_col(0.75), cover(fb - 1.2, 0.6) * 0.6)
            z = 3.0 + 1.8 * clamp(-d / 10.0) ** 0.6 + 1.6 * math.exp(-(de / 2.2) ** 2) + 0.4 * g
            z += 1.4 * math.exp(-(fb / 1.6) ** 2)
            # the wrist's small gold claw
            wx, wy = near.w
            dc = sd_taper(x, y, wx, wy, wx + 6.0, wy - 5.0, 1.8, 0.4)[0]
            parts.append((d, z, col, 0.5 if de < 3 else 0.25, 3))
            if dc < 2:
                parts.append((dc, z + 1.5, gold_col(0.8), 0.8, 3.2))
        if not parts:
            return 99.0, 0.0, JADE, 0.0
        dmin = min(p[0] for p in parts)
        inside = [p for p in parts if p[0] < 0.0]
        top = max(inside, key=lambda p: p[4]) if inside else min(parts, key=lambda p: p[0])
        return dmin, top[1] + top[4] * 0.6, top[2], top[3]

    return fn


def pterrordax():
    img = Image(PT * 4, PT)
    for f in range(4):
        frame = surf(PT, PT, ptero_sample(f), ss=2, gain=1.05, spec=0.45, gloss=28, depth=0.8)
        for y in range(PT):
            for x in range(PT):
                i = y * PT + x
                if frame.a[i] > 0:
                    img.over(y * img.w + f * PT + x, (frame.r[i], frame.g[i], frame.b[i]), frame.a[i])
    return img.save("pterrordax.png")


def shadow():
    """256 x 128: the pterrordax's shadow from below, wings spread wide, head to the right (black, alpha, soft)."""
    w, h = 256, 128
    mask = [0.0] * (w * h)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            d = sd_ell_rot(X, Y, 130.0, 64.0, 34.0, 8.5, 0.0)
            d = min(d, sd_taper(X, Y, 158.0, 64.0, 214.0, 64.0, 5.5, 1.0)[0])
            d = min(d, sd_taper(X, Y, 98.0, 64.0, 62.0, 64.0, 3.5, 0.8)[0])
            d = min(d, sd_poly(X, Y, [(140.0, 58.0), (124.0, 20.0), (60.0, 8.0), (104.0, 60.0)]))
            d = min(d, sd_poly(X, Y, [(140.0, 70.0), (124.0, 108.0), (60.0, 120.0), (104.0, 68.0)]))
            mask[y * w + x] = cover(d, 1.0)
    mask = blur(mask, w, h, 2.6)
    img = Image(w, h)
    for i in range(w * h):
        img.r[i], img.g[i], img.b[i] = 0.0, 0.0, 0.0
        img.a[i] = clamp(mask[i] * 0.85)
    return img.save("shadow.png")


# --- The theme's own glyphs -------------------------------------------------------------------------------------------
# Simple geometric marks of this theme's own (no copied real-world glyph): a stepped pyramid, a diamond with its eye, a
# square fret with a dot, three bars, a rayed sun disc, two chevrons. glyph_d(k, u, v): the signed distance of glyph k in
# a cell -1..1 each way (y down), in cell units; negative inside (raised).

def glyph_d(k, u, v):
    k %= 6
    if k == 0:
        return min(sd_box(u, v, 0.0, 0.62, 0.86, 0.2), sd_box(u, v, 0.0, 0.14, 0.58, 0.2),
                   sd_box(u, v, 0.0, -0.34, 0.3, 0.2), sd_box(u, v, 0.0, -0.72, 0.08, 0.14))
    if k == 1:
        return min(abs(abs(u) + abs(v) - 0.66) - 0.13, math.hypot(u, v) - 0.17)
    if k == 2:
        return min(abs(max(abs(u), abs(v)) - 0.62) - 0.13, sd_box(u, v, 0.0, 0.0, 0.17, 0.17))
    if k == 3:
        return min(sd_box(u, v, -0.5, 0.0, 0.11, 0.72), sd_box(u, v, 0.0, 0.0, 0.11, 0.72), sd_box(u, v, 0.5, 0.0, 0.11, 0.72))
    if k == 4:
        d = math.hypot(u, v) - 0.34
        for (a, b) in ((0.0, -1.0), (0.0, 1.0), (-1.0, 0.0), (1.0, 0.0)):
            d = min(d, sd_box(u, v, a * 0.7, b * 0.7, 0.08 + 0.06 * abs(b), 0.08 + 0.06 * abs(a)))
        return d
    d = 99.0
    for oy in (-0.32, 0.32):
        d = min(d, sd_segment(u, v, -0.75, oy - 0.3, 0.0, oy + 0.3) - 0.12, sd_segment(u, v, 0.0, oy + 0.3, 0.75, oy - 0.3) - 0.12)
    return d


def block_tone(seed, i):
    return random.Random(seed * 1000 + i).uniform(-1, 1)


# --- The pyramid (tier.png, tier_top.png, shrine.png) ------------------------------------------------------------------
# Canvas geometry (the engine's numbers): tier.png 256 x 64, the front face of one ziggurat tier, seamless across, fully
# opaque, its top a bright gold lip: the lip (y 0 to 5), a shadowed reveal under it, a course of gold-faced blocks (y 8 to
# 29), a carved frieze of the theme's glyphs (y 31 to 43), a fine jade inlay line (y 45 to 47), a lower course of larger
# blocks set half a block over (y 49 to 62). tier_top.png 256 x 16: the tread seen from slightly above: sun-bleached
# limestone slabs, a gold edge along its front (the bottom rows), seamless across. shrine.png 128: the apex shrine, its
# base on the bottom middle (SHRINE_BASE), its doorway's middle at DOOR (where the loa light pours out).

GOLD_FACE = (0.88, 0.67, 0.26)
SHRINE_BASE = (0.5, 1.0)
DOOR = (0.5, 0.7)


def tier_sample(x, y):
    x %= 256.0
    g = GRAIN.fbm(x / 3.0, y / 3.0, 2)
    if y < 5.5:
        # the lip: a rounded moulding catching the light
        v = (y - 2.75) / 2.9
        z = 3.0 + 1.6 * math.sqrt(max(0.0, 1 - v * v))
        return -99.0, z, mix(GOLD_FACE, GOLD_LIGHT, 0.35), 0.9
    if y < 8.0:
        return -99.0, 0.6, scale3(GOLD_DEEP, 0.7), 0.2
    if y < 30.0:
        xx = (x + 16.0) % 256.0
        k = int(xx // 64)
        jx = min(xx % 64.0, 64.0 - xx % 64.0)
        jy = min(y - 8.0, 30.0 - y)
        e = min(jx, jy)
        z = 2.0 * clamp(e / 1.8) ** 0.7 + 0.15 * g
        col = scale3(GOLD_FACE, 1.0 + 0.07 * block_tone(1, k))
        col = mix(col, GOLD_DEEP, 0.7 * (1 - clamp(e / 1.2)))
        return -99.0, z, col, 0.75
    if y < 44.0:
        # the frieze: a recessed bronze band with the glyphs raised in it, a thin gold border above and below
        if y < 31.5 or y > 42.5:
            return -99.0, 1.6, GOLD_FACE, 0.7
        cell = 25.6
        k = int(x // cell)
        u = (x - (k + 0.5) * cell) / 8.0
        v = (y - 37.0) / 5.4
        if k % 2 == 1:
            d = math.hypot(u * 8.0 / 5.4, v) - 0.38
            gd = d
        else:
            gd = glyph_d(k // 2, u * 1.05, v * 1.05)
        z = 0.2 + 1.0 * clamp(-gd * 5.0)
        col = mix(scale3(BRONZE, 1.1), GOLD_FACE, clamp(-gd * 6.0 + 0.5))
        if k % 2 == 1:
            col = mix(col, JADE, clamp(-gd * 6.0 + 0.5))
        return -99.0, z, col, 0.5
    if y < 48.5:
        if 45.0 < y < 47.6:
            v = (y - 46.3) / 1.4
            return -99.0, 0.9 + 0.5 * math.sqrt(max(0.0, 1 - v * v)), mix(JADE, JADE_LIGHT, 0.25), 1.0
        return -99.0, 1.4, GOLD_FACE, 0.6
    xx = (x + 48.0) % 256.0
    k = int(xx // 64)
    jx = min(xx % 64.0, 64.0 - xx % 64.0)
    jy = min(y - 48.5, 63.0 - y)
    e = min(jx, jy)
    z = 2.0 * clamp(e / 1.8) ** 0.7 + 0.15 * g
    col = scale3(GOLD_FACE, 0.93 + 0.07 * block_tone(2, k % 4))
    col = mix(col, GOLD_DEEP, 0.7 * (1 - clamp(e / 1.2)))
    col = mix(col, scale3(GOLD_DEEP, 0.8), smoothstep(56.0, 64.0, y) * 0.35)
    return -99.0, z, col, 0.75


def tier():
    return surf(256, 64, tier_sample, ss=2, gain=1.0, spec=0.55, gloss=24).save("tier.png")


def tier_top():
    def fn(x, y):
        x %= 256.0
        g = GRAIN2.fbm(x / 4.0, y / 2.0, 2)
        if y > 12.5:
            v = (y - 14.25) / 1.9
            return -99.0, 1.6 + 1.0 * math.sqrt(max(0.0, 1 - v * v)), mix(GOLD_FACE, GOLD_LIGHT, 0.3), 0.9
        if y > 11.0:
            return -99.0, 0.6, GOLD_DEEP, 0.3
        k = int(x // 48)
        jx = min(x % 48.0, 48.0 - x % 48.0)
        z = 1.2 * clamp(jx / 1.4) ** 0.7 + 0.2 * g
        col = scale3(STONE, 0.9 + 0.06 * block_tone(3, k) + 0.16 * (y / 11.0))
        col = mix(col, STONE_DEEP, 0.6 * (1 - clamp(jx / 1.0)))
        return -99.0, z, col, 0.25

    return surf(256, 16, fn, ss=2, gain=1.0, spec=0.4, gloss=20).save("tier_top.png")


def shrine():
    s = 128
    door_y = DOOR[1] * s

    def fn(x, y):
        g = GRAIN.fbm(x / 3.0, y / 3.0, 2)
        # stepped base, the body, a stepped roof, the sun-disc finial
        parts = [sd_box(x, y, 64.0, 121.0, 46.0, 7.5), sd_box(x, y, 64.0, 111.0, 38.0, 3.5),
                 sd_box(x, y, 64.0, 88.0, 31.0, 20.5), sd_box(x, y, 64.0, 64.0, 36.0, 4.0),
                 sd_box(x, y, 64.0, 55.0, 27.0, 5.0), sd_box(x, y, 64.0, 45.0, 19.0, 5.0),
                 sd_box(x, y, 64.0, 36.0, 11.0, 4.5)]
        disc = math.hypot(x - 64.0, y - 21.0) - 9.5
        d = min(min(parts), disc, sd_box(x, y, 64.0, 30.5, 3.0, 2.5))
        if d > 3:
            return d, 0.0, GOLD, 0.0
        # which step: each its own top lip lit
        idx = min(range(len(parts)), key=lambda i: parts[i])
        e = -parts[idx]
        col = GOLD_FACE
        z = 2.0 * clamp(e / 2.0) ** 0.6 + 0.12 * g
        sh = 0.75
        if disc < min(parts):
            # the sun disc: a gold boss with a jade eye
            r = math.hypot(x - 64.0, y - 21.0)
            z = 3.0 * math.sqrt(max(0.0, 1 - (r / 9.5) ** 2)) + 3.0
            col = mix(GOLD_FACE, GOLD_LIGHT, 0.3)
            if r < 4.2:
                col = mix(JADE, JADE_LIGHT, 0.3)
                z += 0.6
            elif r < 5.4:
                col = GOLD_DEEP
            return disc, z, col, 0.9
        if idx == 2:
            # the doorway: a jade frame round a glowing opening (loa light within), glyphs either side
            dd = sd_box(x, y, 64.0, door_y + 1.0, 8.5, 15.5)
            df = sd_box(x, y, 64.0, door_y + 1.0, 11.5, 18.5)
            if dd < 0:
                t = clamp((y - (door_y - 14.5)) / 31.0)
                return d, 0.0, mix(SUN, mix(SUN, GOLD, 0.5), t), 0.0
            if df < 0:
                return d, 1.6 + 0.8 * clamp(-df / 1.5), mix(JADE, JADE_LIGHT, 0.2), 0.9
            for gx in (44.0, 84.0):
                gd = glyph_d(0 if gx < 64 else 2, (x - gx) / 5.5, (y - 84.0) / 5.5)
                if gd < 0.15:
                    col = mix(col, GOLD_DEEP, clamp(0.5 - gd * 4.0) * 0.6)
                    z -= 0.5 * clamp(0.5 - gd * 4.0)
            jade_line = abs(y - 104.0) - 0.9
            if jade_line < 0.4 and abs(x - 64.0) > 12.0:
                col = mix(col, JADE, cover(jade_line, 0.6))
        elif idx == 3:
            col = mix(GOLD_FACE, GOLD_LIGHT, 0.25)
            if abs(y - 64.0) < 1.0:
                col = mix(col, JADE, 0.8)
        elif idx in (0, 1):
            col = mix(GOLD_FACE, STONE, 0.15)
        return d, z + (6 - idx) * 0.3, col, sh

    img = surf(s, s, fn, ss=2, gain=1.0, spec=0.55, gloss=24)
    return img.save("shrine.png")


# --- The Great Seal (seal.png, seal_inner.png) -------------------------------------------------------------------------
# 256 each, centred, transparent in the middle and outside the ring: seal.png the outer wheel (radius 0.36 to 0.49 of the
# canvas: 92 to 125), stepped teeth round its rim; seal_inner.png the inner wheel (0.22 to 0.33: 56 to 84). Each a gold
# ring with raised rims, a band of the theme's glyphs in cartouches, jade inlay squares between them.

SEAL_OUTER = (0.36, 0.49)
SEAL_INNER = (0.22, 0.33)


def seal_art(r0, r1, cells, teeth, name, seed):
    s = 256
    c = 128.0

    def fn(x, y):
        dx, dy = x - c, y - c
        r = math.hypot(dx, dy)
        if r < r0 - 3 or r > r1 + 3:
            return 99.0, 0.0, GOLD, 0.0
        a = math.atan2(dy, dx)
        w = r1 - r0
        rr1 = r1
        if teeth:
            # stepped teeth: the rim steps out over the outer quarter
            ph = (a / TAU * teeth) % 1.0
            step = 1.0 if 0.18 < ph < 0.82 else 0.0
            rr1 = r1 - 3.5 * (1 - step)
        d = max(r0 - r, r - rr1)
        rim_in = r - r0
        rim_out = rr1 - r
        e = min(rim_in, rim_out)
        z = 1.8 * clamp(e / 2.0) ** 0.6
        col = GOLD_FACE
        sh = 0.75
        # the two raised rims and the recessed band between them
        band0, band1 = r0 + w * 0.2, r1 - w * 0.24
        if band0 < r < band1:
            z -= 0.8 * smoothstep(band0, band0 + 1.0, r) * (1 - smoothstep(band1 - 1.0, band1, r))
            col = scale3(BRONZE, 1.15)
            mid = (band0 + band1) / 2
            hw = (band1 - band0) / 2
            k = int(math.floor((a + math.pi) / TAU * cells))
            am = (k + 0.5) / cells * TAU - math.pi
            # local cell coords: u along the ring, v across (out = negative v: tops of glyphs face out)
            u = (a - am) * mid / hw
            v = -(r - mid) / hw
            if k % 2 == 0:
                gd = glyph_d(k // 2 + seed, u * 1.15, v * 1.15)
                col = mix(col, GOLD_FACE, clamp(-gd * 6.0 + 0.5))
                z += 1.0 * clamp(-gd * 5.0)
            else:
                jd = max(abs(u), abs(v)) - 0.42
                col = mix(col, mix(JADE, JADE_LIGHT, 0.2), clamp(-jd * 6.0 + 0.5))
                z += 0.7 * clamp(-jd * 5.0)
            # cartouche dividers: fine gold ribs between the cells
            dv = abs(((a + math.pi) / TAU * cells) % 1.0 - 0.0)
            dv = min(dv, 1.0 - dv) * TAU / cells * mid
            if dv < 1.0:
                col = mix(col, GOLD_FACE, 1 - dv)
                z += 0.8 * (1 - dv)
        else:
            # fine jade inlay ring on the outer rim
            jr = r1 - w * 0.12
            if abs(r - jr) < 0.9 and (not teeth or rr1 >= r1 - 0.1):
                col = mix(col, JADE, cover(abs(r - jr) - 0.5, 0.6))
        return d, z, col, sh

    return surf(s, s, fn, ss=2, gain=1.0, spec=0.55, gloss=24).save(name)


def seal():
    return seal_art(SEAL_OUTER[0] * 256, SEAL_OUTER[1] * 256, 32, 48, "seal.png", 0)


def seal_inner():
    return seal_art(SEAL_INNER[0] * 256, SEAL_INNER[1] * 256, 20, 0, "seal_inner.png", 3)


# --- Loa light (ray.png, burst.png, column.png) -------------------------------------------------------------------------
# White, for ADD. ray.png 256 x 64: one soft ray, its root at the left middle, tapering and fading to the right.
# burst.png 256: a soft round sunburst (a hot core, a wide halo, faint rays). column.png 64 x 256: a soft upright column of
# light, seamless top to bottom.

def ray():
    img = white(256, 64)

    def fn(x, y):
        t = x / 256.0
        half = 3.0 + 26.0 * t
        d = abs(y - 32.0) / half
        a = math.exp(-(d * 1.6) ** 2) * (1 - t) ** 1.3 * smoothstep(0.0, 0.04, t)
        a += 0.5 * math.exp(-(abs(y - 32.0) / (1.0 + 4.0 * t)) ** 2) * (1 - t) ** 2
        return clamp(a) * (1 - smoothstep(0.86, 1.0, t)) * (1 - smoothstep(28.0, 31.5, abs(y - 32.0)))

    return field(img, fn).save("ray.png")


def burst():
    img = white(256, 256)

    def fn(x, y):
        dx, dy = x - 128.0, y - 128.0
        r = math.hypot(dx, dy)
        a = math.atan2(dy, dx)
        rays = 0.5 + 0.5 * math.cos(a * 12) ** 8
        v = math.exp(-(r / 14.0) ** 2) + 0.55 * math.exp(-(r / 44.0) ** 2) + 0.22 * rays * math.exp(-(r / 80.0) ** 2)
        return clamp(v) * (1 - smoothstep(110.0, 126.0, r))

    return field(img, fn).save("burst.png")


def column():
    img = white(64, 256)
    n = Noise(52001, 8, 16)

    def fn(x, y):
        d = abs(x - 32.0)
        flow = 0.85 + 0.15 * n.fbm(x / 8.0, y / 16.0, 2)
        a = (0.75 * math.exp(-(d / 7.0) ** 2) + 0.35 * math.exp(-(d / 15.0) ** 2)) * flow
        return clamp(a) * (1 - smoothstep(26.0, 31.5, d))

    return field(img, fn).save("column.png")


# --- Body (body.png) ------------------------------------------------------------------------------------------------
# 256 x 256, opaque, tiled both ways: polished dark jade stone: soft cloudy depths, faint deeper veins, a polished sheen,
# a few very faint gold flecks; quiet behind items; rescaled to BODY_MEAN (a jade-black) so pale text reads over it.

FLECKS = [(23.0, 41.0), (77.0, 198.0), (141.0, 63.0), (206.0, 151.0), (233.0, 17.0), (108.0, 122.0), (179.0, 236.0),
          (52.0, 104.0)]


def body():
    s = 256
    cloud = Noise(53001, 4, 4)
    soft = Noise(53002, 16, 16)
    vein = Noise(53003, 8, 8)
    vein2 = Noise(53004, 16, 16)
    fine = Noise(53005, 64, 64)
    base = []
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            m = cloud.fbm(X / 64, Y / 64, 2)
            sf = soft.fbm(X / 16, Y / 16, 3)
            v1 = 1 - abs(vein.fbm(X / 32 + 0.3 * sf, Y / 32, 3))
            v2 = 1 - abs(vein2.fbm(X / 16, Y / 16 + 0.3 * m, 2))
            vz = smoothstep(0.94, 0.995, v1) * 0.5 + smoothstep(0.96, 0.995, v2) * 0.15
            t = 1.0 + 0.28 * m + 0.1 * sf + 0.03 * fine.fbm(X / 4, Y / 4, 1)
            col = mix((0.05, 0.115, 0.095), (0.075, 0.14, 0.125), clamp(0.5 + 0.9 * m))
            col = scale3(col, t)
            # veins: deeper, a touch greener at their edges
            col = mix(col, (0.025, 0.06, 0.05), 0.5 * vz)
            # a polished sheen: a soft lighter wash where the cloud swells toward the light
            col = mix(col, (0.16, 0.26, 0.22), 0.12 * clamp(sf + 0.2) * clamp(0.5 - 0.5 * m))
            # very faint gold flecks
            for (fx, fy) in FLECKS:
                dx = ((X - fx + 128) % 256) - 128
                dy = ((Y - fy + 128) % 256) - 128
                f = math.exp(-((dx * dx + dy * dy) / 1.1))
                if f > 0.01:
                    col = mix(col, (0.62, 0.48, 0.20), 0.45 * f)
            base.append(col)
    img = Image(s, s, (0.0, 0.0, 0.0, 1.0))
    chans = [img.r, img.g, img.b]
    for c in range(3):
        k = BODY_MEAN[c] / (sum(b[c] for b in base) / (s * s))
        chans[c][:] = [b[c] * k for b in base]
    return img.save("body.png")


def layered(w, h, parts, wrap_x=False, wrap_y=False, ss=2):
    img = Image(w, h)
    for fn, kw, sh in parts:
        part = surf(w, h, fn, ss=ss, **kw)
        if sh:
            cast(img, part, (sh[0], sh[1]), sh[2], sh[3], wrap_x=wrap_x, wrap_y=wrap_y, clip=False)
        else:
            layer(img, part)
    return img


def jade_boss(x, y, cx, cy, r):
    """A polished round jade cabochon: (distance, height, colour, shine)."""
    dd = math.hypot(x - cx, y - cy)
    z = r * 0.8 * math.sqrt(max(0.0, 1 - (dd / r) ** 2))
    col = mix(JADE, JADE_LIGHT, 0.25 * clamp(1 - dd / r))
    return dd - r, z, col, 1.0


# --- The frame (frame.png, frame_outer.png) ---------------------------------------------------------------------------
# frame.png 64 x 256, tiled down, straddling the bag's inner edge (the file's middle): a gold column of stacked stepped
# blocks (x 10 to 32), each block 32 tall stepping out toward the feather over its lower half (the ziggurat's edge seen
# side on), a slim jade inlay channel down its middle (x 22.5), a small carved glyph on every other block; along the body's
# side a fine gold bead line (x 36.5). frame_outer.png the outer side's own drawing (shapes mirrored, the light not).

FRAME_BLOCK = 32.0


def frame_art(right):
    w, h = 64, 256

    def mx(x):
        return 64.0 - x if right else x

    def column(x, y):
        X = mx(x)
        y %= 256.0
        k = int(y // FRAME_BLOCK)
        fy = y - k * FRAME_BLOCK
        left = 10.0 if fy > 15.0 else 13.5
        d = max(left - X, X - 32.0)
        jy = min(fy, FRAME_BLOCK - fy)
        jx = min(X - left, 32.0 - X)
        step = abs(fy - 15.0)
        e = min(jx, jy, step + (0 if X < 13.5 else 99))
        z = 2.2 * clamp(min(jx, jy) / 1.8) ** 0.7 + 0.12 * GRAIN.fbm(X / 3.0, y / 3.0, 2)
        col = scale3(GOLD_FACE, 1.0 + 0.06 * block_tone(4, k % 8))
        col = mix(col, GOLD_DEEP, 0.75 * (1 - clamp(min(jx, jy) / 1.1)))
        # the jade channel
        ch = abs(X - 22.5) - 1.3
        if ch < 0.6:
            a = cover(ch, 0.6)
            col = mix(col, mix(JADE, JADE_LIGHT, 0.2), a)
            z -= 0.4 * a
        # a small glyph carved on every other block, between the channel and the step
        if k % 2 == 0 and 4.0 < fy < 28.0:
            gd = glyph_d(k // 2 + 1, (X - 16.0) / 2.6, (fy - 23.0) / 2.6) * 2.6
            if gd < 0.6:
                a = cover(gd, 0.6)
                col = mix(col, GOLD_DEEP, 0.7 * a)
                z -= 0.6 * a
        return d, z, col, 0.75

    def beads(x, y):
        X = mx(x)
        y %= 256.0
        fy = y % 8.0
        dd = math.hypot(X - 36.5, fy - 4.0)
        line = abs(X - 36.5) - 0.7
        d = min(dd - 1.9, line)
        z = 1.2 * math.sqrt(max(0.0, 1 - (dd / 1.9) ** 2)) + 0.6
        return d, z, mix(GOLD_FACE, GOLD_LIGHT, 0.2), 0.8

    return layered(w, h, [
        (beads, dict(gain=1.0, spec=0.5, gloss=26), (0.6, 0.9, 0.6, 0.5)),
        (column, dict(gain=1.0, spec=0.55, gloss=24), (1.4, 1.8, 1.2, 0.6)),
    ], wrap_y=True)


def frame():
    frame_art(False).save("frame.png")
    return frame_art(True).save("frame_outer.png")


# --- Top, discs and base (top.png, discs.png, base.png) ----------------------------------------------------------------
# top.png 256 x 64, tiled across: a stepped gold cornice: a row of small stepped merlons (y 8 to 18, every 32), the
# cornice band (y 18 to 34) with a row of small jade discs set in gold (the Great Seal's wheels, DISC_Y, every 32, half a
# merlon over), a fine jade line under it; clear below y 42. discs.png the discs' glints alone (white, for ADD).
# base.png 256 x 32: a terrace step of sun-bleached limestone (y 7 to 23) edged in gold above and below; seamless across.

DISC_Y = 26.0
DISC_X = [16.0 + 32.0 * k for k in range(8)]


def top():
    w, h = 256, 64

    def cornice(x, y):
        x %= 256.0
        fx = x % 32.0
        # merlons: a two-step ziggurat every 32, on the band
        m = min(sd_box(fx, y, 16.0, 15.5, 9.0, 2.6), sd_box(fx, y, 16.0, 11.0, 4.5, 2.4))
        band = sd_box(x, y, 128.0, 26.5, 140.0, 8.0)
        d = min(m, band)
        if band <= m:
            e = min(y - 18.5, 34.5 - y)
            z = 2.0 * clamp(e / 1.8) ** 0.7 + 0.1 * GRAIN.fbm(x / 3.0, y / 3.0, 2)
            col = GOLD_FACE
            # a gold moulding at the top of the band and a fine jade line under the discs
            if y < 21.0:
                col = mix(GOLD_FACE, GOLD_LIGHT, 0.3)
                z += 0.5
            jl = abs(y - 32.0) - 0.7
            if jl < 0.6:
                col = mix(col, JADE, cover(jl, 0.6))
            col = mix(col, GOLD_DEEP, 0.7 * (1 - clamp(e / 1.1)))
        else:
            e = -m
            z = 2.5 + 1.6 * clamp(e / 1.6) ** 0.7
            col = mix(GOLD_FACE, GOLD_LIGHT, 0.15)
            col = mix(col, GOLD_DEEP, 0.6 * (1 - clamp(e / 1.0)))
        return d, z, col, 0.75

    def discs(x, y):
        x %= 256.0
        best = (99.0, 0.0, JADE, 1.0)
        for dx in DISC_X:
            ddx = ((x - dx + 128) % 256) - 128
            if abs(ddx) > 8:
                continue
            dd = math.hypot(ddx, y - DISC_Y)
            # a gold setting round a jade disc
            if dd < 5.2:
                if dd < 3.6:
                    best = (dd - 3.6, 3.0 + 1.6 * math.sqrt(max(0.0, 1 - (dd / 3.6) ** 2)),
                            mix(JADE, JADE_LIGHT, 0.3 * clamp(1 - dd / 3.6)), 1.0)
                else:
                    best = (dd - 5.2, 2.8 + 0.8 * clamp((5.2 - dd) / 0.8), mix(GOLD_FACE, GOLD_LIGHT, 0.3), 0.8)
            elif dd - 5.2 < best[0]:
                best = (dd - 5.2, 2.8, GOLD_FACE, 0.8)
        return best

    img = layered(w, h, [
        (cornice, dict(gain=1.0, spec=0.55, gloss=24), (1.2, 1.8, 1.1, 0.6)),
        (discs, dict(gain=1.0, spec=0.7, gloss=34), (0.5, 0.8, 0.5, 0.4)),
    ], wrap_x=True)
    return img.save("top.png")


def discs():
    img = white(256, 64)

    def fn(x, y):
        a = 0.0
        for dx in DISC_X:
            ddx = ((x - dx + 128) % 256) - 128
            dd = math.hypot(ddx + 1.2, y - DISC_Y + 1.2)
            a = max(a, 0.9 * math.exp(-(dd / 1.2) ** 2) + 0.35 * math.exp(-(dd / 3.0) ** 2) + 0.1 * math.exp(-(dd / 6.5) ** 2))
        return clamp(a) * (1 - smoothstep(38.0, 44.0, y)) * smoothstep(0.0, 3.0, y)

    return field(img, fn).save("discs.png")


def base():
    w, h = 256, 32

    def terrace(x, y):
        x %= 256.0
        d = max(4.0 - y, y - 27.0)
        if y < 7.5:
            v = (y - 5.75) / 1.8
            return d, 2.4 + 1.0 * math.sqrt(max(0.0, 1 - v * v)), mix(GOLD_FACE, GOLD_LIGHT, 0.3), 0.85
        if y > 23.5:
            v = (y - 25.25) / 1.8
            return d, 2.0 + 0.8 * math.sqrt(max(0.0, 1 - v * v)), GOLD_FACE, 0.75
        k = int(x // 64)
        jx = min(x % 64.0, 64.0 - x % 64.0)
        e = min(jx, y - 7.5, 23.5 - y)
        z = 1.6 * clamp(e / 1.5) ** 0.7 + 0.25 * GRAIN2.fbm(x / 4.0, y / 4.0, 2)
        col = scale3(STONE, 0.92 + 0.05 * block_tone(5, k) - 0.12 * (y - 7.5) / 16.0)
        col = mix(col, STONE_DEEP, 0.6 * (1 - clamp(jx / 1.0)))
        # a fine jade inlay line along the slab
        jl = abs(y - 15.5) - 0.6
        if jl < 0.6 and jx > 4.0:
            col = mix(col, JADE, 0.9 * cover(jl, 0.6))
        return d, z, col, 0.3

    img = layered(w, h, [(terrace, dict(gain=1.0, spec=0.45, gloss=22), (1.0, 1.5, 1.0, 0.55))], wrap_x=True)
    return img.save("base.png")


# --- Corners (corner_tl/tr/bl/br.png) ------------------------------------------------------------------------------------
# 64 x 64: a stepped gold corner block (two steps down toward the body's corner, x and y 6 to 40), a jade boss at its
# middle in a gold setting, gold arms running on along the two sides (open toward the body), each corner its own: a
# round boss (top left), a diamond (top right), a stepped square (bottom left), a round boss in a ring of rays (bottom
# right). Drawn for the top left and mirrored for each corner (shapes, not light).

def corners():
    s = 64
    for idx, (name, fx, fy) in enumerate((("corner_tl.png", False, False), ("corner_tr.png", True, False),
                                          ("corner_bl.png", False, True), ("corner_br.png", True, True))):
        def mp(x, y, fx=fx, fy=fy):
            return (s - x if fx else x), (s - y if fy else y)

        def block(x, y):
            X, Y = mp(x, y)
            # the stepped block and its two arms running on to the edges toward the body
            b1 = sd_box(X, Y, 23.0, 23.0, 17.0, 17.0)
            b2 = sd_box(X, Y, 23.0, 23.0, 12.0, 12.0)
            arm_x = sd_box(X, Y, 48.0, 23.0, 18.0, 6.5)
            arm_y = sd_box(X, Y, 23.0, 48.0, 6.5, 18.0)
            d = min(b1, arm_x, arm_y)
            e = -d
            z = 2.0 * clamp(e / 1.8) ** 0.7 + (1.6 * clamp(-b2 / 1.4) ** 0.7 if b2 < 0 else 0.0)
            z += 0.1 * GRAIN.fbm(X / 3.0, Y / 3.0, 2)
            col = GOLD_FACE
            if b2 < 0:
                col = mix(GOLD_FACE, GOLD_LIGHT, 0.2)
            col = mix(col, GOLD_DEEP, 0.7 * (1 - clamp(min(e, abs(b2)) / 1.1)))
            # a jade line along each arm
            if b1 > 0:
                jl = min(abs(Y - 23.0) if arm_x < 0 else 99.0, abs(X - 23.0) if arm_y < 0 else 99.0) - 0.8
                if jl < 0.6:
                    col = mix(col, JADE, cover(jl, 0.6))
            return d, z, col, 0.75

        def boss(x, y, idx=idx):
            X, Y = mp(x, y)
            if idx == 0:
                return jade_boss(X, Y, 23.0, 23.0, 6.0)
            if idx == 1:
                dd = abs(X - 23.0) + abs(Y - 23.0)
                return dd - 7.5, 2.8 * clamp(1 - dd / 7.5) ** 0.6 + 0.5, mix(JADE, JADE_LIGHT, 0.2), 1.0
            if idx == 2:
                d = min(sd_box(X, Y, 23.0, 23.0, 6.5, 6.5), sd_box(X, Y, 23.0, 23.0, 4.0, 8.5), sd_box(X, Y, 23.0, 23.0, 8.5, 4.0))
                return d, 1.2 + 1.6 * clamp(-d / 2.5) ** 0.7, mix(JADE, JADE_LIGHT, 0.2), 1.0
            d, z, col, sh = jade_boss(X, Y, 23.0, 23.0, 4.8)
            r = math.hypot(X - 23.0, Y - 23.0)
            a = math.atan2(Y - 23.0, X - 23.0)
            rays = abs(((a / TAU * 8) % 1.0) - 0.5) * 2
            dr = max(abs(r - 8.5) - 2.0, (rays - 0.35) * r * 0.8)
            if dr < d:
                return dr, 1.4 + 0.6 * clamp(-dr), mix(GOLD_FACE, GOLD_LIGHT, 0.4), 0.9
            return d, z, col, sh

        def setting(x, y):
            X, Y = mp(x, y)
            r = 9.0 if idx != 3 else 6.2
            dd = math.hypot(X - 23.0, Y - 23.0) if idx in (0, 3) else (abs(X - 23.0) + abs(Y - 23.0)) * 0.78 if idx == 1 \
                else max(abs(X - 23.0), abs(Y - 23.0))
            d = abs(dd - r + 1.0) - 1.4
            return d, 1.4 + 0.8 * clamp(-d / 1.0), mix(GOLD_FACE, GOLD_LIGHT, 0.35), 0.9

        img = layered(s, s, [
            (block, dict(gain=1.0, spec=0.55, gloss=24), (1.4, 1.8, 1.2, 0.6)),
            (setting, dict(gain=1.0, spec=0.6, gloss=26), (0.5, 0.7, 0.5, 0.45)),
            (boss, dict(gain=1.0, spec=0.8, gloss=36), (0.6, 0.9, 0.6, 0.5)),
        ])
        img.save(name)


# --- Emblem and glow (crest.png, glow.png) --------------------------------------------------------------------------
# crest.png 128 x 128: the theme's own emblem: a stepped gold pyramid under a rayed sun disc with a jade eye, on a disc of
# deep jade lit golden toward its top, in a gold ring of steps (its outer edge stepped). Centre (64, 64).
# glow.png 128: a soft round light (white, for ADD, tinted loa Sun).

def crest():
    s = 128
    cx, cy = 64.0, 64.0
    hn = Noise(53101, 8, 8)

    def disc(x, y):
        r = math.hypot(x - cx, y - cy)
        d = r - 47.0
        col = mix((0.30, 0.42, 0.30), (0.04, 0.16, 0.13), clamp((y - 22.0) / 70.0 + 0.1 * hn.fbm(x / 12, y / 12, 2)))
        col = mix(col, (0.55, 0.42, 0.20), 0.35 * math.exp(-((x - cx) ** 2 + (y - 46.0) ** 2) / 500.0))
        return d, 0.4 * hn.fbm(x / 6, y / 6, 2) + 1.0 * clamp(-d / 4.0) ** 0.5, col, 0.15

    def ring(x, y):
        r = math.hypot(x - cx, y - cy)
        a = math.atan2(y - cy, x - cx)
        ph = (a / TAU * 24) % 1.0
        outer = 58.5 if 0.2 < ph < 0.8 else 55.5
        d = max(46.0 - r, r - outer)
        e = min(r - 46.0, outer - r)
        z = 2.4 * clamp(e / 2.0) ** 0.7
        col = GOLD_FACE
        col = mix(col, GOLD_DEEP, 0.7 * (1 - clamp(e / 1.1)))
        jr = abs(r - 50.5) - 0.8
        if jr < 0.6:
            col = mix(col, JADE, cover(jr, 0.6))
        return d, z, col, 0.75

    def pyramid(x, y):
        steps = [sd_box(x, y, cx, 96.0, 30.0, 5.0), sd_box(x, y, cx, 86.0, 23.0, 5.0), sd_box(x, y, cx, 76.0, 16.0, 5.0),
                 sd_box(x, y, cx, 67.5, 8.0, 3.5)]
        d = min(steps)
        i = min(range(4), key=lambda k: steps[k])
        e = -steps[i]
        z = 2.0 * clamp(e / 1.6) ** 0.7 + (4 - i) * 0.4
        col = mix(GOLD_FACE, GOLD_DEEP, 0.7 * (1 - clamp(e / 1.0)))
        # a jade line along the lowest tier and a doorway
        if i == 0 and abs(y - 96.0) < 1.0:
            col = mix(col, JADE, 0.8)
        dd = sd_box(x, y, cx, 98.0, 3.2, 3.5)
        if dd < 0.5:
            col = mix(col, scale3(GOLD_DEEP, 0.6), cover(dd, 0.6))
        return d, z, col, 0.75

    def sun(x, y):
        r = math.hypot(x - cx, y - 44.0)
        a = math.atan2(y - 44.0, x - cx)
        rays = abs(((a / TAU * 16 + 0.5) % 1.0) - 0.5) * 2
        dr = max(r - 21.0, (rays - 0.32) * r * 0.5, 13.0 - r)
        # the lower rays hide behind the pyramid's top
        d = min(r - 12.0, dr)
        if r < 12.0:
            z = 2.5 + 2.0 * math.sqrt(max(0.0, 1 - (r / 12.0) ** 2))
            col = mix(GOLD_FACE, GOLD_LIGHT, 0.35)
            if abs(r - 10.5) < 0.8:
                col = GOLD_DEEP
            return d, z, col, 0.9
        return d, 1.6 + 0.8 * clamp(-dr), mix(GOLD_FACE, GOLD_LIGHT, 0.2), 0.85

    def eye(x, y):
        # an almond eye of jade with a dark pupil
        d = max(math.hypot(x - cx, y - 44.0 + 5.0) - 8.0, math.hypot(x - cx, y - 44.0 - 5.0) - 8.0)
        p = math.hypot(x - cx, y - 44.0)
        col = mix(JADE, JADE_LIGHT, 0.3)
        if p < 1.9:
            col = (0.05, 0.10, 0.08)
        return d, 5.0 + 1.0 * clamp(-d / 1.5), col, 1.0

    img = layered(s, s, [
        (disc, dict(gain=0.7, spec=0.1), None),
        (sun, dict(gain=1.0, spec=0.6, gloss=26), (0.9, 1.3, 0.9, 0.55)),
        (eye, dict(gain=1.0, spec=0.9, gloss=40), (0.4, 0.6, 0.5, 0.4)),
        (pyramid, dict(gain=1.0, spec=0.55, gloss=24), (1.0, 1.5, 1.0, 0.6)),
        (ring, dict(gain=1.0, spec=0.55, gloss=24), (1.4, 2.0, 1.3, 0.6)),
    ])
    return img.save("crest.png")


def glow():
    s = 128
    img = white(s, s)
    return field(img, lambda x, y: math.exp(-(math.hypot(x - 64, y - 64) / 24.0) ** 2)
                 * (1 - smoothstep(46.0, 60.0, math.hypot(x - 64, y - 64)))).save("glow.png")


# --- The feather (pyramid.png, apex_glow.png, glider.png, wheel.png) -----------------------------------------------------
# pyramid.png 128: the pyramid of Dazar'alor at the foot of the feather, the hero of it: six golden tiers (x 12 to 116,
# y 38 to 122), a stair up its middle and its shrine on top (its glowing door at APEX), a strip of the turquoise South
# Seas behind its foot, soft at its ends. apex_glow.png the light at its apex door alone (white, for ADD), on the same
# canvas. glider.png 128: a gilded pterrordax gliding, facing left (a full bag's feather is on the left), the engine's own
# drawing (frame 2) at half size, its colours lifted so it reads against the dark feather. wheel.png 128: the Great
# Seal's wheel as faint light (white, for ADD; it spins, so it carries no light of its own).

APEX = (64.0, 31.0)
PYR_TIERS = 6


def pyramid():
    s = 128

    def sea(x, y):
        d = max(100.0 - y, y - 125.0, abs(x - 64.0) - 62.0)
        t = clamp((y - 100.0) / 25.0)
        col = mix(mix(SEA, (0.60, 0.80, 0.78), 0.35), scale3(SEA, 0.7), t)
        col = mix(col, (0.95, 0.85, 0.62), 0.5 * math.exp(-((y - 102.0) / 1.6) ** 2))
        return d, 0.0, col, 0.2

    def pyr(x, y):
        tiers = []
        for k in range(PYR_TIERS):
            yb = 122.0 - k * 14.0
            hw = 52.0 - k * 7.4
            tiers.append(sd_box(x, y, 64.0, yb - 7.0, hw, 7.0))
        stair = sd_box(x, y, 64.0, 80.0, 4.5, 42.0)
        shrine_ = min(sd_box(x, y, 64.0, 30.0, 9.0, 8.0), sd_box(x, y, 64.0, 19.5, 6.5, 2.8),
                      sd_box(x, y, 64.0, 14.5, 3.5, 2.4))
        d = min(min(tiers), shrine_)
        i = min(range(PYR_TIERS), key=lambda k: tiers[k])
        e = -tiers[i]
        z = 1.6 * clamp(e / 1.4) ** 0.7 + i * 0.5
        col = GOLD_FACE
        yt = 122.0 - i * 14.0 - 14.0
        # each tier's lip lit, a fine jade line, the stair up its middle
        if y - yt < 1.7:
            col = mix(GOLD_FACE, GOLD_LIGHT, 0.45)
        if abs(y - (yt + 8.0)) < 0.7:
            col = mix(col, JADE, 0.85)
        if stair < 0 and shrine_ > 0:
            col = mix(col, mix(STONE, GOLD_FACE, 0.4), 0.8)
            z += 0.3 * (1 if int(y) % 3 == 0 else 0)
        if shrine_ < tiers[i]:
            e = -shrine_
            z = 1.4 * clamp(e / 1.2) ** 0.7 + 3.5
            col = mix(GOLD_FACE, GOLD_LIGHT, 0.25)
            if abs(y - 23.5) < 0.7:
                col = mix(col, JADE, 0.85)
            if sd_box(x, y, APEX[0], APEX[1] + 1.5, 2.8, 5.0) < 0:
                col = mix(SUN, IVORY, 0.3)
        col = mix(col, GOLD_DEEP, 0.6 * (1 - clamp(e / 0.9)))
        return d, z, col, 0.7

    img = surf(s, s, sea, ss=2, gain=0.5, spec=0.0)
    # the sea fades at its ends
    for y in range(s):
        for x in range(s):
            img.a[y * s + x] *= smoothstep(1.0, 22.0, x + 0.5) * smoothstep(1.0, 22.0, s - x - 0.5)
    cast(img, surf(s, s, pyr, ss=2, gain=1.0, spec=0.55, gloss=22), (1.0, 1.4), 1.0, 0.55, clip=False)
    return img.save("pyramid.png")


def apex_glow():
    img = white(128, 128)

    def fn(x, y):
        d = math.hypot(x - APEX[0], (y - APEX[1]) * 1.2)
        up = math.exp(-((x - 64.0) / 3.0) ** 2) * smoothstep(3.0, 26.0, y) * (1 - smoothstep(26.0, 32.0, y)) * 0.4
        return clamp(math.exp(-(d / 4.0) ** 2) + 0.4 * math.exp(-(d / 12.0) ** 2) + up) * (1 - smoothstep(32.0, 48.0, d))

    return field(img, fn).save("apex_glow.png")


def glider():
    fn = ptero_sample(1)

    def half(x, y):
        d, z, c, sh = fn(256.0 - 2.0 * x, 2.0 * y)
        # lifted: lighter jade, brighter gold, so it reads against the dark feather
        c = mix(c, (min(1.0, c[0] * 1.45 + 0.06), min(1.0, c[1] * 1.4 + 0.07), min(1.0, c[2] * 1.3 + 0.05)), 0.75)
        return d / 2.0, z / 2.0, c, min(1.0, sh * 1.4)

    return surf(128, 128, half, ss=2, gain=1.15, spec=0.7, gloss=24, depth=0.8).save("glider.png")


def wheel():
    img = white(128, 128)

    def fn(x, y):
        dx, dy = x - 64.0, y - 64.0
        r = math.hypot(dx, dy)
        a = math.atan2(dy, dx)
        v = line_light(abs(r - 60.0), 0.5, 1.4, 0.3) + line_light(abs(r - 50.0), 0.4, 1.2, 0.25)
        v += line_light(abs(r - 34.0), 0.4, 1.2, 0.25) + 0.7 * line_light(abs(r - 26.0), 0.35, 1.0, 0.2)
        # spokes of cartouche dividers and glyph dots between the rings
        k = (a / TAU * 24) % 1.0
        if 50.0 < r < 60.0:
            v += line_light(min(k, 1 - k) * TAU / 24 * r, 0.35, 1.0, 0.2)
            v += 0.8 * math.exp(-(((k - 0.5) * TAU / 24 * r) ** 2 + (r - 55.0) ** 2) / 2.0)
        k2 = (a / TAU * 12) % 1.0
        if 26.0 < r < 34.0:
            v += 0.8 * math.exp(-(((k2 - 0.5) * TAU / 12 * r) ** 2 + (r - 30.0) ** 2) / 2.5)
        return clamp(v) * (1 - smoothstep(61.5, 63.5, r))

    return field(img, fn).save("wheel.png")


# --- Small lights and bits (mote.png, glint.png, flake.png, ember.png, leaf.png, streak.png) ----------------------------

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


def mote():
    img = white(32, 32)

    def fn(x, y):
        d = math.hypot(x - 16, y - 16)
        return (math.exp(-(d / 2.6) ** 2) + 0.45 * math.exp(-(d / 6.5) ** 2)) * (1 - smoothstep(12.0, 15.0, d))

    return field(img, fn).save("mote.png")


def glint():
    return star(32, 9.0, 1.6, (0.12, 5.0)).save("glint.png")


def ember():
    """32: a fleck of loa light: a bright point and a soft halo, a faint four-point twinkle."""
    return star(32, 6.0, 1.4, (0.3, 4.0), rays=0.5, diag=0.0, cut=14.0).save("ember.png")


def flake():
    """32: a fleck of gold leaf: a small square turned on its corner, soft edged, a bright point (white, for tinting)."""
    img = white(32, 32)

    def fn(x, y):
        X, Y = x - 16.0, y - 16.0
        dd = (abs(X * 0.9 + Y * 0.3) + abs(-X * 0.3 + Y * 0.9)) - 5.0
        return clamp(cover(dd, 1.2) * (0.6 + 0.4 * clamp(-(X + Y) / 8.0 + 0.5)) + 0.5 * math.exp(-(math.hypot(X + 1, Y + 1) / 1.8) ** 2)
                     + 0.12 * math.exp(-(math.hypot(X, Y) / 7.0) ** 2)) * (1 - smoothstep(12.5, 15.5, math.hypot(X, Y)))

    return field(img, fn).save("flake.png")


def leaf():
    """32, its own colour: a jungle leaf, broad and pointed, a gold-green midrib, lit from the top left."""
    def sample(x, y):
        # along the leaf from its stem (5, 27) to its tip (28, 5)
        ax, ay, bx, by = 6.0, 26.0, 27.5, 5.0
        dx, dy = bx - ax, by - ay
        ln = math.hypot(dx, dy)
        u = ((x - ax) * dx + (y - ay) * dy) / ln / ln
        v = (-(x - ax) * dy + (y - ay) * dx) / ln
        wdt = 9.0 * math.sin(math.pi * clamp(u)) ** 0.8 * (1 - 0.35 * clamp(u))
        d = max(abs(v + 1.2 * math.sin(math.pi * clamp(u))) - wdt, -u * ln, (u - 1) * ln)
        stem = sd_segment(x, y, 3.0, 29.5, ax, ay) - 0.9
        d = min(d, stem)
        mid = abs(v + 1.2 * math.sin(math.pi * clamp(u)))
        col = mix((0.16, 0.46, 0.24), (0.30, 0.62, 0.30), clamp(0.5 - v / 12.0))
        col = mix(col, (0.74, 0.70, 0.30), cover(mid - 0.5, 0.6) * 0.8)
        z = 1.4 * clamp(-d / 3.0) ** 0.6 - 0.4 * math.exp(-(mid / 0.8) ** 2) + 0.3 * math.sin(u * 30.0) * clamp(-d / 3.0)
        return d, z, col, 0.35

    return surf(32, 32, sample, ss=2, gain=1.0, spec=0.35).save("leaf.png")


def streak():
    """128 x 16: a streak of wind, its head at the right end, thin and soft, fading toward its tail (white)."""
    w, h = 128, 16
    img = white(w, h)

    def fn(x, y):
        t = x / w
        thick = 0.6 + 1.4 * t
        d = abs(y - 8.0)
        a = (cover(d - thick * 0.5, 0.8) * 0.7 + 0.3 * math.exp(-(d / (thick * 1.6)) ** 2))
        return clamp(a) * smoothstep(0.0, 0.8, t) ** 1.5 * (1 - smoothstep(0.9, 1.0, t))

    return field(img, fn).save("streak.png")


# --- Controls (tab.png, tab_selected.png, button*.png, edge.png, line.png) ------------------------------------------------

def plate_img(w, h, outer, colfn, bevel=2.4, rim=None, rim_w=1.6, spec=0.25):
    """A bevelled plate (outer its signed distance), coloured by colfn(x, y) -> (colour, height), and a rim round it."""
    def body_(x, y):
        d = outer(x, y)
        col, zz = colfn(x, y)
        z = 1.8 * clamp(-d / bevel) ** 0.7 + zz
        return d, z, col, 0.4

    img = surf(w, h, body_, ss=2, gain=1.0, spec=spec)
    if rim:
        def rimf(x, y):
            d = outer(x, y)
            dd = max(d, -(d + rim_w))
            e = (d + rim_w / 2) / (rim_w / 2)
            return dd, 1.4 * math.sqrt(max(0.0, 1 - e * e)) + 2.0, rim(x, y), 0.7

        layer(img, surf(w, h, rimf, ss=2, gain=1.1, spec=0.55))
    return img


# A tab: stepped at the end that sticks out (the ziggurat's profile), square where it meets the bag.
TAB_PTS = [(1.0, 10.0), (5.0, 10.0), (5.0, 5.0), (10.0, 5.0), (10.0, 1.0), (127.0, 1.0), (127.0, 31.0), (10.0, 31.0),
           (10.0, 27.0), (5.0, 27.0), (5.0, 22.0), (1.0, 22.0)]


def tab_outer(x, y):
    return sd_poly(x, y, TAB_PTS)


def tabs():
    hn = Noise(53401, 32, 8)

    def stone(x, y):
        v = hn.fbm(x / 8, y / 4, 2)
        return mix((0.07, 0.16, 0.13), (0.11, 0.22, 0.18), clamp(0.45 + 0.4 * v - 0.3 * (y - 16) / 16)), 0.2 * v

    img = plate_img(128, 32, tab_outer, stone, rim=lambda x, y: mix(GOLD_FACE, GOLD_LIGHT, 0.15), rim_w=1.3, spec=0.3)
    img.save("tab.png")

    def gold(x, y):
        v = hn.fbm(x / 8, y / 4 + 5, 2)
        col = scale3(mix(GOLD_DEEP, GOLD_FACE, 0.55), 1.0 + 0.05 * v - 0.12 * (y - 16) / 16)
        line_ = abs(y - 16.0) - 0.9
        if line_ < 0.6 and x > 14.0:
            col = mix(col, mix(JADE, JADE_LIGHT, 0.2), cover(line_, 0.6))
        return col, 0.2 * v

    sel = plate_img(128, 32, tab_outer, gold, bevel=2.6, rim=lambda x, y: mix(GOLD_FACE, GOLD_LIGHT, 0.45), rim_w=1.6, spec=0.45)
    # a jade boss at its tip
    cast(sel, surf(128, 32, lambda x, y: jade_boss(x, y, 16.0, 16.0, 3.2), ss=2, gain=1.0, spec=0.8, gloss=34),
         (0.6, 0.9), 0.6, 0.5, clip=True)
    return sel.save("tab_selected.png")


BUTTON_PTS = [(0.5, 6.0), (4.0, 6.0), (4.0, 2.5), (8.0, 2.5), (8.0, 0.5), (120.0, 0.5), (120.0, 2.5), (124.0, 2.5),
              (124.0, 6.0), (127.5, 6.0), (127.5, 26.0), (124.0, 26.0), (124.0, 29.5), (120.0, 29.5), (120.0, 31.5),
              (8.0, 31.5), (8.0, 29.5), (4.0, 29.5), (4.0, 26.0), (0.5, 26.0)]


def button_outer(x, y):
    return sd_poly(x, y, BUTTON_PTS)


def buttons():
    for name, col, rim in (("button.png", (0.66, 0.46, 0.15), mix(GOLD_FACE, GOLD_LIGHT, 0.4)),
                           ("button_plain.png", (0.09, 0.19, 0.16), GOLD_FACE),
                           ("button_danger.png", (0.56, 0.13, 0.10), GOLD_FACE)):
        def colfn(x, y, col=col):
            return scale3(col, 1.0 - 0.14 * (y - 16) / 16), 0.0

        img = plate_img(128, 32, button_outer, colfn, bevel=2.6, rim=lambda x, y, rim=rim: rim, rim_w=1.4, spec=0.35)
        img.save(name)


def line():
    w, h = 64, 16
    img = white(w, h)

    def fn(x, y):
        d = abs(y - 8.0)
        a = cover(d - 0.6, 0.6) + 0.3 * math.exp(-(d / 2.0) ** 2)
        for c in (16.0, 48.0):
            # a small stepped diamond on the line
            dd = abs(x - c) + abs(y - 8.0) - 3.2
            ring = abs(dd + 1.0) - 0.6
            a += cover(ring, 0.7) + 0.2 * math.exp(-(max(dd, 0.0) / 2.5) ** 2)
        return clamp(a)

    return field(img, fn).save("line.png")


def edge():
    w, h = 64, 16
    img = white(w, h)
    n1, n2 = Noise(53501, 16, 4), Noise(53502, 32, 8)

    def fn(x, y):
        depth = 5.0 + 3.0 * n1.fbm(x / 4, 0.5, 2)
        a = clamp(1 - y / depth) ** 1.4 * (0.85 + 0.15 * n2.fbm(x / 2, y / 2, 2))
        a += 0.25 * math.exp(-(y / (depth * 1.4)) ** 2)
        return clamp(a) * (1 - smoothstep(10.0, 15.5, y))

    return field(img, fn).save("edge.png")


# --- Checks ---------------------------------------------------------------------------------------------------------

FILES = {"body.png": (256, 256), "frame.png": (64, 256), "frame_outer.png": (64, 256), "top.png": (256, 64),
         "discs.png": (256, 64), "base.png": (256, 32), "corner_tl.png": (64, 64), "corner_tr.png": (64, 64),
         "corner_bl.png": (64, 64), "corner_br.png": (64, 64), "crest.png": (128, 128), "glow.png": (128, 128),
         "pyramid.png": (128, 128), "apex_glow.png": (128, 128), "glider.png": (128, 128), "wheel.png": (128, 128),
         "mote.png": (32, 32), "glint.png": (32, 32), "ember.png": (32, 32), "flake.png": (32, 32), "leaf.png": (32, 32),
         "streak.png": (128, 16), "tab.png": (128, 32), "tab_selected.png": (128, 32), "button.png": (128, 32),
         "button_plain.png": (128, 32), "button_danger.png": (128, 32), "edge.png": (64, 16), "line.png": (64, 16),
         "tier.png": (256, 64), "tier_top.png": (256, 16), "shrine.png": (128, 128), "seal.png": (256, 256),
         "seal_inner.png": (256, 256), "ray.png": (256, 64), "burst.png": (256, 256), "column.png": (64, 256),
         "pterrordax.png": (1024, 256), "shadow.png": (256, 128)}

WHITE = ["discs.png", "glow.png", "apex_glow.png", "wheel.png", "mote.png", "glint.png", "ember.png", "flake.png",
         "streak.png", "edge.png", "line.png", "ray.png", "burst.png", "column.png"]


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


def check_edges(name, open_sides=(), limit=10, frames=1):
    """Nothing reaches an edge it should not: its outermost rows and columns all but clear (each frame's, for a strip of
    square frames)."""
    w, h, px = read_rgba(name)
    fw = w // frames
    ok = True
    for f in range(frames):
        x0 = f * fw
        sides = {"top": [px[x][3] for x in range(x0, x0 + fw)],
                 "bottom": [px[(h - 1) * w + x][3] for x in range(x0, x0 + fw)],
                 "left": [px[y * w + x0][3] for y in range(h)], "right": [px[y * w + x0 + fw - 1][3] for y in range(h)]}
        for side, vals in sides.items():
            if side in open_sides:
                continue
            if max(vals) > limit:
                print("  edge %-16s frame %d reaches its %s edge (alpha %d)  <-- FAILS" % (name, f + 1, side, max(vals)))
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


def check_opaque(name):
    w, h, px = read_rgba(name)
    least = min(p[3] for p in px)
    return report("opaque %-18s least alpha %d" % (name, least), least == 255)


def check_engine():
    """The engine's canvas geometry: the tiers, the shrine's base and door, the seal's rings, the light's roots, the
    pterrordax's talons and body in every frame."""
    ok = True
    for name in ("tier.png", "tier_top.png"):
        ok &= check_opaque(name)
        ok &= check_seam(name, True)
    w, h, px = read_rgba("tier.png")
    lip = sum(lum(px[2 * w + x][:3]) for x in range(w)) / w / 255
    face = sum(lum(px[y * w + x][:3]) for y in range(10, 60) for x in range(w)) / (50 * w) / 255
    ok &= report("tier.png its top lip bright (luminance %.2f) over its face (%.2f)" % (lip, face), lip > face + 0.08)
    ok &= check_seam("column.png", False)
    # the shrine: standing on its base at the bottom middle, its doorway lit at DOOR
    w, h, px = read_rgba("shrine.png")
    bx, by = int(SHRINE_BASE[0] * w), h - 1
    ok &= report("shrine.png base at the bottom middle (alpha at (%d, %d) %d, the bottom row's span %d..%d)" % (
        bx, by, px[by * w + bx][3], min(x for x in range(w) if px[by * w + x][3] > 128),
        max(x for x in range(w) if px[by * w + x][3] > 128)), px[by * w + bx][3] == 255)
    dx, dy = int(DOOR[0] * w), int(DOOR[1] * h)
    p = px[dy * w + dx]
    ok &= report("shrine.png doorway lit at DOOR (%d, %d): colour %s" % (dx, dy, p[:3]), p[3] == 255 and p[0] > 230 and p[1] > 190)
    ok &= check_edges("shrine.png", ("bottom",))
    for name, (r0, r1) in (("seal.png", SEAL_OUTER), ("seal_inner.png", SEAL_INNER)):
        w, h, px = read_rgba(name)
        lo, hi = 999.0, 0.0
        for y in range(h):
            for x in range(w):
                if px[y * w + x][3] > 128:
                    r = math.hypot(x + 0.5 - 128, y + 0.5 - 128) / 256
                    lo, hi = min(lo, r), max(hi, r)
        ok &= report("%s ring from radius %.3f to %.3f of the canvas (design %.2f to %.2f)" % (name, lo, hi, r0, r1),
                     abs(lo - r0) < 0.008 and abs(hi - r1) < 0.008)
        ok &= check_edges(name)
    w, h, px = read_rgba("ray.png")
    root = px[32 * w + 6][3]
    tip = max(px[y * w + w - 4][3] for y in range(h))
    ok &= report("ray.png its root at the left middle (alpha %d), faded at the right (%d)" % (root, tip), root > 200 and tip <= 10)
    ok &= check_edges("ray.png", ("left",))
    for name in ("burst.png", "column.png"):
        ok &= check_edges(name, ("top", "bottom") if name == "column.png" else ())
    w, h, px = read_rgba("pterrordax.png")
    tx, ty = TALONS[0] * PT, TALONS[1] * PT
    for f in range(4):
        near = min(math.hypot(x + 0.5 - tx, y + 0.5 - ty) for y in range(int(ty) - 10, int(ty) + 11)
                   for x in range(int(tx) - 10, int(tx) + 11) if px[y * w + f * PT + x][3] > 200)
        mid = px[128 * w + f * PT + 128][3]
        ok &= report("pterrordax.png frame %d talons within %.1f of (%.1f, %.1f), body at its middle (alpha %d)" % (
            f + 1, near, tx, ty, mid), near <= 4.0 and mid == 255)
    # the wings really beat: the frames differ in where the wing tip is (the topmost and lowest drawn rows)
    rows = []
    for f in range(4):
        ys = [y for y in range(h) for x in range(f * PT, f * PT + PT, 2) if px[y * w + x][3] > 128]
        rows.append((min(ys), max(ys)))
    ok &= report("pterrordax.png drawn rows per frame %s (wings up, level, down, half up)" % rows,
                 rows[0][0] < rows[3][0] < rows[1][0] and rows[2][1] > rows[0][1])
    ok &= check_edges("pterrordax.png", (), 10, 4)
    ok &= check_edges("shadow.png")
    return ok


def check():
    ok = check_files()
    for name, ways in (("body.png", (True, False)), ("frame.png", (False,)), ("frame_outer.png", (False,)),
                       ("top.png", (True,)), ("discs.png", (True,)), ("base.png", (True,)), ("line.png", (True,)),
                       ("edge.png", (True,))):
        for across in ways:
            ok &= check_seam(name, across)
    for name in ("crest.png", "glow.png", "mote.png", "glint.png", "ember.png", "flake.png", "leaf.png", "pyramid.png",
                 "apex_glow.png", "glider.png", "wheel.png", "streak.png"):
        ok &= check_edges(name)
    for name, sides in (("top.png", ("left", "right")), ("discs.png", ("left", "right")),
                        ("base.png", ("left", "right")), ("frame.png", ("top", "bottom")),
                        ("frame_outer.png", ("top", "bottom")), ("line.png", ("left", "right")),
                        ("edge.png", ("left", "right", "top")),
                        # the corners' arms run on past the file's edges toward the body (into the side and top pieces)
                        ("corner_tl.png", ("right", "bottom")), ("corner_tr.png", ("left", "bottom")),
                        ("corner_bl.png", ("right", "top")), ("corner_br.png", ("left", "top"))):
        ok &= check_edges(name, sides)
    for name in ("button_plain.png", "button.png", "button_danger.png"):
        ok &= check_middle(name)
    for name in WHITE:
        ok &= check_white(name)
    col, lu, cov = stats("body.png")
    ok &= report("body.png  mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f" % (col[0], col[1], col[2], lu, cov),
                 0.04 < lu < 0.2 and cov > 0.99 and all(abs(col[c] - BODY_MEAN[c]) < 0.01 for c in range(3)))
    ok &= check_engine()
    return ok


MAKERS = [pterrordax, shadow, tier, tier_top, shrine, seal, seal_inner, ray, burst, column, body, frame, top, discs, base,
          corners, crest, glow, pyramid, apex_glow, glider, wheel, mote, glint, ember, flake, leaf, streak, tabs, buttons,
          line, edge]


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
