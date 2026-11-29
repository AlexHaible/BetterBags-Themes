#!/usr/bin/env python3
# Makes the Races - Vulpera theme's art (a BetterBags Next theme): a vulpera caravan camp at dusk on the dunes: patched
# canvas stretched taut on wooden tent poles and cords, sun-bleached wood, brass fittings, lantern light, scavenged
# turquoise beads; and the caravan engine's art (the wagon in profile and its wheel, an alpaca walking in harness, the
# rolled canopy, a tent pole, its brass cap and a cord, dust, blowing sand, a sand streak and grains, and a fluffy
# fennec tail flicking). See themes/next/Vulpera.lua for the research and what is this theme's own, and the "canvas
# geometry" blocks below for the numbers the engine reads from the theme's data. Lit from the top left, supersampled.
# Every random source is seeded: runs are byte-identical. Standard library only; the shared helpers (PNG, noise,
# height-field shading, checks) are tools/next_zandalari.py's, copied.
# Run from the addon's root:
#   python3 tools/next_vulpera.py                  (everything, then the checks)
#   python3 tools/next_vulpera.py wagon alpaca     (only those)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "Vulpera")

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



def layered(w, h, parts, wrap_x=False, wrap_y=False, ss=2):
    img = Image(w, h)
    for fn, kw, sh in parts:
        part = surf(w, h, fn, ss=ss, **kw)
        if sh:
            cast(img, part, (sh[0], sh[1]), sh[2], sh[3], wrap_x=wrap_x, wrap_y=wrap_y, clip=False)
        else:
            layer(img, part)
    return img



# --- Materials ------------------------------------------------------------------------------------------------------
# Colours at flat ground (shade_surface lights and darkens them): dusk (the body's plum-indigo canvas), sun-faded canvas,
# sand and dune, rust, saffron, indigo, a scavenged turquoise (teal), weathered and sun-bleached wood, brass, lantern
# light, fennec fur, cream.

BODY_MEAN = (0.10, 0.07, 0.11)
DUSK = (0.10, 0.07, 0.11)
CANVAS = (0.86, 0.74, 0.56)
SAND = (0.93, 0.78, 0.52)
DUNE = (0.80, 0.55, 0.30)
RUST = (0.72, 0.30, 0.16)
SAFFRON = (0.96, 0.68, 0.18)
INDIGO = (0.24, 0.26, 0.56)
TEAL = (0.18, 0.56, 0.58)
TEAL_LIGHT = (0.42, 0.80, 0.78)
WOOD = (0.46, 0.30, 0.18)
WOOD_DEEP = (0.22, 0.13, 0.08)
BLEACHED = (0.66, 0.54, 0.40)
BRASS = (0.88, 0.70, 0.36)
BRASS_LIGHT = (1.0, 0.88, 0.58)
BRASS_DEEP = (0.52, 0.36, 0.14)
IRON = (0.24, 0.21, 0.20)
LANTERN = (1.0, 0.80, 0.46)
FUR = (0.90, 0.64, 0.38)
CREAM = (0.98, 0.93, 0.82)
FLEECE = (0.95, 0.89, 0.76)
SHADE = (0.03, 0.02, 0.03)

GRAIN = Noise(61001, 32, 16)
GRAIN2 = Noise(61002, 64, 16)
FUZZ = Noise(61003, 64, 64)
# wood grain: both repeat every 256 pixels along the grain, so tiled poles, rails and boards run on seamlessly
WOOD_A = Noise(61004, 16, 32)
WOOD_B = Noise(61005, 8, 64)


def faded(c, k=0.22):
    """A dye faded by the sun toward the canvas."""
    return mix(c, CANVAS, k)


def wood_col(x, y, base, seed=0, along_x=True):
    """Weathered wood: a grain streaked along its length, a few darker lines."""
    u, v = (x, y) if along_x else (y, x)
    g = WOOD_A.fbm(u / 16.0 + seed * 3.1, v / 1.6 + seed * 1.7, 2)
    streak = smoothstep(0.55, 0.85, abs(WOOD_B.fbm(u / 32.0 + seed, v / 0.9, 2)))
    return scale3(base, 1.0 + 0.10 * g - 0.16 * streak), 0.25 * g


def brass_stud(x, y, cx, cy, r):
    dd = math.hypot(x - cx, y - cy)
    return dd - r, 2.4 + r * 0.9 * math.sqrt(max(0.0, 1 - (dd / r) ** 2)), mix(BRASS, BRASS_LIGHT, 0.15), 1.0


def bead(x, y, cx, cy, r, col=TEAL):
    dd = math.hypot(x - cx, y - cy)
    return dd - r, 2.6 + r * 0.9 * math.sqrt(max(0.0, 1 - (dd / r) ** 2)), mix(col, TEAL_LIGHT, 0.2 * clamp(1 - dd / r)), 1.0


def best_of(*cands):
    b = cands[0]
    for c in cands[1:]:
        if c[0] < b[0]:
            b = c
    return b


NONE = (99.0, 0.0, (0.0, 0.0, 0.0), 0.0)


# --- The wagon (wagon.png) --------------------------------------------------------------------------------------------
# Canvas geometry (the engine's numbers): wagon.png 512 x 256, a vulpera caravan wagon in profile facing right, WITHOUT
# its wheels (wheel.png; the engine turns them). Its ground line at y 0.98 (GROUND). The wheel hubs at (0.28, 0.80) and
# (0.72, 0.80) (HUBS), each wheel's rim at radius 0.18 of the canvas height (WHEEL_RADIUS). The hood's top middle at
# (0.5, 0.14) (ROOF). The lantern's flame at (0.86, 0.40) (LAMP). The front hitch at (0.98, 0.66) (HITCH).
# Drawn: a box body of sun-bleached planks in a frame of darker wood, brass corner plates and studs, a scavenged
# turquoise bead set in brass in each panel; a rounded hood of patched canvas (faded saffron, rust, indigo and teal
# patches among canvas ones, fine running stitches) stretched taut over five hoops, its hem laced down to the rail; the
# chassis, leaf springs over each axle and the shaft out to a brass hitch ring; a lantern on an iron arm on the front
# post; a gourd and a crate on the rear ledge; a short string of turquoise beads stretched taut across the rear bay.

WAGON_W, WAGON_H = 512, 256
GROUND = 0.98
HUBS = ((0.28, 0.80), (0.72, 0.80))
WHEEL_RADIUS = 0.18
ROOF = (0.5, 0.14)
LAMP = (0.86, 0.40)
HITCH = (0.98, 0.66)

HOOD_X0, HOOD_X1, HOOD_TOP, HOOD_BOT = 94.0, 418.0, ROOF[1] * WAGON_H, 126.0
RIBS = [160.0, 208.0, 256.0, 304.0, 352.0]
HOOD_END = 66.0
BOX_X0, BOX_X1, BOX_TOP, BOX_BOT = 78.0, 436.0, 122.0, 184.0
STILES = [78.0, 167.5, 257.0, 346.5, 436.0]


def _bay(x):
    edges = [HOOD_X0] + RIBS + [HOOD_X1]
    for i in range(len(edges) - 1):
        if x < edges[i + 1]:
            return i, edges[i], edges[i + 1]
    return len(edges) - 2, edges[-2], edges[-1]


# Each bay's patches top to bottom: (seam y below it or None, colour); accent patches faded by the sun.
_HOOD_PATCHES = [
    [(74.0, faded(RUST, 0.3)), (104.0, CANVAS), (None, mix(CANVAS, SAND, 0.5))],
    [(64.0, mix(CANVAS, SAND, 0.4)), (98.0, faded(INDIGO, 0.3)), (None, CANVAS)],
    [(58.0, faded(SAFFRON, 0.25)), (90.0, CANVAS), (None, faded(TEAL, 0.3))],
    [(66.0, CANVAS), (102.0, faded(RUST, 0.3)), (None, mix(CANVAS, SAND, 0.4))],
    [(60.0, faded(TEAL, 0.3)), (94.0, mix(CANVAS, SAND, 0.5)), (None, CANVAS)],
    [(76.0, mix(CANVAS, DUNE, 0.25)), (104.0, faded(SAFFRON, 0.28)), (None, CANVAS)],
]
# Small patches sewn on over the rest: (centre, half size, colour).
_SEWN = [((232.0, 106.0), (8.0, 6.0), faded(INDIGO, 0.25)), ((328.0, 52.0), (7.0, 5.5), faded(RUST, 0.25)),
         ((128.0, 92.0), (6.0, 7.5), faded(SAFFRON, 0.25))]


def hood_sample(x, y):
    if x < HOOD_X0 - 4 or x > HOOD_X1 + 4 or y < HOOD_TOP - 4 or y > HOOD_BOT + 3:
        return NONE
    i, e0, e1 = _bay(x)
    u = (x - e0) / (e1 - e0)
    hw = (HOOD_X1 - HOOD_X0) / 2
    cx = (HOOD_X0 + HOOD_X1) / 2
    ry = HOOD_BOT - HOOD_TOP
    flat = hw - HOOD_END
    ax = abs(x - cx)
    if ax > flat:
        # the rounded ends: a quarter ellipse from the top down to the hem
        d = max(sd_ellipse(x, y, cx + math.copysign(flat, x - cx), HOOD_BOT, HOOD_END, ry), y - HOOD_BOT)
    else:
        sag = 1.6 * math.sin(math.pi * u) ** 2
        d = max(HOOD_TOP + sag - y, y - HOOD_BOT)
    # the hood's barrel, rounded at its ends: its top faces up, its lower side faces out
    v = clamp((HOOD_BOT - y) / ry)
    w = clamp((ax - flat) / HOOD_END) if ax > flat else 0.0
    z = 30.0 * math.sqrt(max(0.0, 1 - v * v - w * w))
    ex = min(x - HOOD_X0, HOOD_X1 - x)
    # taut between the hoops: a soft dip, the hoops' ridges
    if ax <= flat:
        z -= 1.2 * math.sin(math.pi * u) ** 2
    col = CANVAS
    seam_d = 99.0
    for k, (sy, c) in enumerate(_HOOD_PATCHES[i]):
        jy = None if sy is None else sy + 3.0 * math.sin(x / 17.0 + i)
        if jy is None or y < jy:
            col = c
            if jy is not None:
                seam_d = min(seam_d, jy - y)
            if k > 0:
                prev = _HOOD_PATCHES[i][k - 1][0] + 3.0 * math.sin(x / 17.0 + i)
                seam_d = min(seam_d, y - prev)
            break
    # the hoops: a raised ridge with a sewn sleeve either side
    rib = min(abs(x - r) for r in RIBS)
    z += 2.2 * math.exp(-(rib / 2.2) ** 2)
    stitch = 99.0
    for r in RIBS:
        for side in (-4.5, 4.5):
            if abs(x - (r + side)) < 1.5:
                along = y % 5.0
                if along < 2.6:
                    stitch = min(stitch, abs(x - (r + side)) - 0.55)
    # running stitches along the horizontal seams, a fold at each
    if seam_d < 6.0:
        z -= 0.8 * math.exp(-(seam_d / 1.2) ** 2)
        if abs(seam_d - 2.8) < 1.4 and (x % 5.0) < 2.6:
            stitch = min(stitch, abs(seam_d - 2.8) - 0.55)
    # sewn-on patches with their own stitched edge
    for (px, py), (hx, hy), pc in _SEWN:
        pd = sd_box(x, y, px, py, hx, hy, 1.0)
        if pd < 0:
            col = pc
            z += 0.6
            ed = abs(pd + 2.2)
            if ed < 1.4 and ((x + y) % 4.4) < 2.4:
                stitch = min(stitch, ed - 0.5)
        elif pd < 1.0:
            z += 0.6 * (1 - pd)
    # the hem: a doubled band along the bottom and the ends
    hem = min(HOOD_BOT - y, -d if ax > flat else 99.0)
    if hem < 4.0:
        col = mix(col, mix(CANVAS, DUNE, 0.35), 0.7)
        z += 0.8 * clamp(hem / 1.5)
    # a fine canvas weave and a little sun-fading across each patch
    z += 0.1 * GRAIN.fbm(x / 2.0, y / 2.0, 2)
    col = scale3(col, 0.97 + 0.05 * GRAIN2.fbm(x / 30.0, y / 10.0, 2))
    # in the shade of the rail, a little darker
    col = scale3(col, 1.0 - 0.12 * smoothstep(HOOD_BOT - 14.0, HOOD_BOT, y))
    if stitch < 0.6:
        col = mix(col, mix(CREAM, (1, 1, 1), 0.2), 0.85 * cover(stitch, 0.6))
        z += 0.5 * cover(stitch, 0.6)
    return d, z, col, 0.15


def lacing_sample(x, y):
    """The hood's hem laced down to the rail: cord crossing between grommets on the hem and pegs on the rail."""
    if y < HOOD_BOT - 6 or y > BOX_TOP + 6 or x < HOOD_X0 or x > HOOD_X1:
        return NONE
    d = 99.0
    best = NONE
    k0 = int((x - HOOD_X0) // 12)
    for k in range(max(0, k0 - 1), k0 + 2):
        gx = HOOD_X0 + 10.0 + 12.0 * k
        if gx > HOOD_X1 - 8:
            continue
        # a grommet on the hem
        gd = abs(math.hypot(x - gx, y - (HOOD_BOT - 2.6)) - 1.5) - 0.6
        if gd < best[0]:
            best = (gd, 3.0, mix(BRASS, BRASS_LIGHT, 0.3), 1.0)
        # cord from the grommet down to the pegs either side
        for px in (gx - 6.0, gx + 6.0):
            cd = sd_segment(x, y, gx, HOOD_BOT - 2.6, px, BOX_TOP + 2.0) - 0.75
            if cd < best[0]:
                best = (cd, 2.6 + 0.6 * clamp(-cd / 0.75), mix(CANVAS, DUNE, 0.5), 0.3)
    return best


def box_sample(x, y):
    if x < BOX_X0 - 3 or x > BOX_X1 + 3 or y < BOX_TOP - 3 or y > BOX_BOT + 3:
        return NONE
    d = sd_box(x, y, (BOX_X0 + BOX_X1) / 2, (BOX_TOP + BOX_BOT) / 2, (BOX_X1 - BOX_X0) / 2, (BOX_BOT - BOX_TOP) / 2, 1.0)
    e = -d
    # the frame: rails along the top and bottom, stiles between the panels
    top_rail = y < BOX_TOP + 7.0
    bot_rail = y > BOX_BOT - 9.0
    st = min(abs(x - s) for s in STILES)
    if top_rail or bot_rail or st < 4.5:
        col, g = wood_col(x, y, WOOD, 1, along_x=(top_rail or bot_rail))
        z = 3.0 + 1.2 * clamp(e / 1.6) ** 0.7 + g
        # the rails' edges and the joints
        re = min(abs(y - (BOX_TOP + 7.0)) if top_rail else 99.0, abs(y - (BOX_BOT - 9.0)) if bot_rail else 99.0,
                 abs(st - 4.5) if st < 4.5 else 99.0)
        z -= 0.9 * math.exp(-(re / 0.9) ** 2)
        return d, z, col, 0.2
    # a panel: sun-bleached planks, recessed
    pk = int((y - BOX_TOP - 7.0) // 9.5)
    py = (y - BOX_TOP - 7.0) % 9.5
    col, g = wood_col(x, y, scale3(BLEACHED, 1.0 + 0.05 * math.sin(pk * 2.3 + x // 90)), pk + 3)
    pe = min(py, 9.5 - py)
    z = 1.0 + 0.6 * clamp(pe / 1.2) + g
    col = mix(col, scale3(BLEACHED, 0.6), 0.5 * (1 - clamp(pe / 0.9)))
    # a painted saffron line round each panel, worn
    j = 0
    while j < len(STILES) - 1 and x > STILES[j + 1]:
        j += 1
    pcx = (STILES[j] + STILES[j + 1]) / 2
    pcy = (BOX_TOP + 7.0 + BOX_BOT - 9.0) / 2
    pw = (STILES[j + 1] - STILES[j]) / 2 - 4.5
    ph = (BOX_BOT - 9.0 - BOX_TOP - 7.0) / 2
    line = abs(sd_box(x, y, pcx, pcy, pw - 5.0, ph - 5.0, 3.0)) - 0.7
    if line < 0.6:
        wear = clamp(0.75 + 0.5 * GRAIN.fbm(x / 3.0, y / 3.0, 2))
        col = mix(col, faded(SAFFRON, 0.1), 0.85 * cover(line, 0.6) * wear)
    return d, z, col, 0.15


def box_brass_sample(x, y):
    if x < BOX_X0 - 4 or x > BOX_X1 + 4 or y < BOX_TOP - 4 or y > BOX_BOT + 4:
        return NONE
    best = NONE
    # corner plates: an L at each corner of the box
    for cx, sx in ((BOX_X0, 1), (BOX_X1, -1)):
        for cy, sy in ((BOX_TOP, 1), (BOX_BOT, -1)):
            a = sd_box(x, y, cx + sx * 9.0, cy + sy * 2.6, 9.0, 2.6, 0.6)
            b = sd_box(x, y, cx + sx * 2.6, cy + sy * 9.0, 2.6, 9.0, 0.6)
            dd = min(a, b)
            if dd < best[0]:
                best = (dd, 3.6 + 0.8 * clamp(-dd / 1.0), mix(BRASS, BRASS_LIGHT, 0.1), 0.9)
    # studs along the rails
    for ry in (BOX_TOP + 3.5, BOX_BOT - 4.5):
        k = round((x - BOX_X0 - 2.0) / 15.0)
        sx = BOX_X0 + 2.0 + 15.0 * k
        if BOX_X0 + 16 < sx < BOX_X1 - 16 and abs(sx - min(STILES, key=lambda s: abs(s - sx))) > 6:
            c = brass_stud(x, y, sx, ry, 1.5)
            if c[0] < best[0]:
                best = c
    # a turquoise bead in a brass bezel in each panel
    for j in range(len(STILES) - 1):
        pcx = (STILES[j] + STILES[j + 1]) / 2
        pcy = (BOX_TOP + 7.0 + BOX_BOT - 9.0) / 2
        dd = math.hypot(x - pcx, y - pcy)
        if dd < 7.0:
            if dd < 4.2:
                best = bead(x, y, pcx, pcy, 4.2)
            else:
                best = (dd - 6.0, 2.8 + 0.8 * clamp((6.0 - dd) / 1.0), mix(BRASS, BRASS_LIGHT, 0.2), 0.9)
    return best


def chassis_sample(x, y):
    if y < 160.0 or y > 214 or x < 88 or x > 508:
        return NONE
    best = NONE
    # the beam under the box
    dd = sd_box(x, y, 266.0, BOX_BOT + 4.0, 172.0, 4.0, 1.0)
    if dd < best[0]:
        col, g = wood_col(x, y, WOOD_DEEP, 7)
        best = (dd, 2.0 + 1.0 * clamp(-dd / 1.4) + g, scale3(col, 1.4), 0.2)
    # the shaft out to the hitch, rising slightly
    hx, hy = HITCH[0] * WAGON_W, HITCH[1] * WAGON_H
    sd = sd_taper(x, y, 430.0, BOX_BOT + 4.0, hx - 4.0, hy, 3.4, 2.6)[0]
    if sd < best[0]:
        col, g = wood_col(x, y, WOOD, 9)
        best = (sd, 2.2 + 1.2 * clamp(-sd / 1.6) ** 0.7 + g, col, 0.25)
    # the hitch ring
    rd = abs(math.hypot(x - hx, y - hy) - 3.4) - 1.3
    if rd < best[0]:
        best = (rd, 3.4, mix(BRASS, BRASS_LIGHT, 0.2), 1.0)
    # a brass band where the shaft meets the ring
    bd = sd_box(x, y, hx - 9.0, hy + 0.4, 2.0, 3.6, 0.5)
    if bd < best[0]:
        best = (bd, 4.4, BRASS, 0.9)
    # leaf springs over each axle, an iron strap down to the hub (the wheel covers the hub)
    for hxr, hyr in HUBS:
        cx, cy = hxr * WAGON_W, hyr * WAGON_H
        for k in range(3):
            # stacked leaves, shorter as they go down
            half = 24.0 - 6.0 * k
            yy = BOX_BOT + 9.0 + 2.6 * k + 0.012 * (x - cx) ** 2
            ld = max(abs(y - yy) - 1.1, abs(x - cx) - half)
            if ld < best[0]:
                best = (ld, 2.6 - 0.2 * k, mix(IRON, (0.5, 0.45, 0.42), 0.3), 0.7)
        strap = sd_box(x, y, cx, (BOX_BOT + 12.0 + cy) / 2, 2.2, (cy - BOX_BOT - 12.0) / 2, 0.8)
        if strap < best[0]:
            best = (strap, 2.4, IRON, 0.7)
    return best


LANT_X, LANT_Y = LAMP[0] * WAGON_W, LAMP[1] * WAGON_H


def front_sample(x, y):
    """The front post (wood), its iron arm and the lantern on it; the rear ledge's crate and gourd."""
    best = NONE
    if x > 420:
        # the post, from the box up past the hood's front
        pd = sd_box(x, y, 432.0, 100.0, 3.4, 24.0, 1.0)
        if pd < best[0]:
            col, g = wood_col(x, y, WOOD, 11, along_x=False)
            best = (pd, 2.6 + 1.2 * clamp(-pd / 1.4) ** 0.7 + g, col, 0.25)
        cap = sd_box(x, y, 432.0, 75.5, 4.6, 1.8, 0.8)
        if cap < best[0]:
            best = (cap, 4.0, mix(BRASS, BRASS_LIGHT, 0.2), 0.9)
        # the iron arm out over the lantern and its hook down
        ad = min(sd_segment(x, y, 433.0, 80.0, LANT_X + 1.0, 80.0) - 1.1,
                 sd_segment(x, y, LANT_X, 80.0, LANT_X, 85.5) - 0.8,
                 sd_segment(x, y, 433.0, 88.0, LANT_X - 4.0, 80.6) - 0.8)
        if ad < best[0]:
            best = (ad, 3.0, IRON, 0.6)
        # the lantern: a brass cap, glass panes lit from within, a brass base
        lx, ly = LANT_X, LANT_Y
        capd = sd_poly(x, y, [(lx - 7.0, ly - 12.0), (lx + 7.0, ly - 12.0), (lx + 2.5, ly - 17.0), (lx - 2.5, ly - 17.0)])
        if capd < best[0]:
            best = (capd, 3.6 + 0.8 * clamp(-capd), mix(BRASS, BRASS_LIGHT, 0.1), 1.0)
        ring = abs(math.hypot(x - lx, y - (ly - 18.5)) - 1.6) - 0.6
        if ring < best[0]:
            best = (ring, 3.4, BRASS, 0.9)
        glass = sd_box(x, y, lx, ly, 6.2, 11.0, 1.2)
        if glass < best[0]:
            # warm light through the panes, hottest at the flame
            r = math.hypot((x - lx) * 1.3, y - ly)
            col = mix(mix(LANTERN, SAFFRON, 0.35), (1.0, 0.98, 0.86), clamp(1 - r / 7.0))
            fr = abs(abs(x - lx) - 5.6) < 0.8
            if fr:
                col = BRASS_DEEP
            best = (glass, 3.0 + (0.4 if fr else 0.0), col, 0.4)
        base = sd_box(x, y, lx, ly + 12.5, 7.4, 1.8, 0.8)
        if base < best[0]:
            best = (base, 3.8, mix(BRASS, BRASS_LIGHT, 0.1), 1.0)
        # a little brass bell fixed under the arm's root, and the driver's footboard
        fb = sd_box(x, y, 446.0, 152.0, 10.0, 2.0, 0.8)
        if fb < best[0]:
            col, g = wood_col(x, y, WOOD, 13)
            best = (fb, 2.6 + g, col, 0.25)
        br = sd_segment(x, y, 438.0, 168.0, 452.0, 154.0) - 1.1
        if br < best[0]:
            best = (br, 2.2, IRON, 0.6)
    if x < 96:
        # the rear ledge with a crate and a gourd
        ld = sd_box(x, y, 70.0, 166.0, 10.0, 2.0, 0.8)
        if ld < best[0]:
            col, g = wood_col(x, y, WOOD, 15)
            best = (ld, 2.6 + g, col, 0.25)
        brd = sd_segment(x, y, 79.0, 178.0, 64.0, 168.0) - 1.1
        if brd < best[0]:
            best = (brd, 2.2, IRON, 0.6)
        crate = sd_box(x, y, 70.0, 156.0, 8.0, 8.0, 0.8)
        if crate < best[0]:
            col, g = wood_col(x, y, BLEACHED, 17)
            band = min(abs(y - 151.0), abs(y - 161.0))
            col = mix(col, WOOD, 0.6 * cover(band - 1.0, 0.6))
            best = (crate, 3.0 + 1.2 * clamp(-crate / 1.4) + g, col, 0.25)
        gd = smin(sd_ellipse(x, y, 66.0, 140.0, 5.6, 6.2), sd_ellipse(x, y, 66.5, 131.0, 3.4, 3.8), 2.0)
        if gd < best[0]:
            col = mix((0.80, 0.62, 0.30), (0.66, 0.48, 0.22), clamp((y - 128.0) / 18.0))
            best = (gd, 3.0 + 3.6 * clamp(-gd / 4.0) ** 0.5, col, 0.6)
        stem = sd_box(x, y, 66.6, 126.0, 0.9, 1.8, 0.4)
        if stem < best[0]:
            best = (stem, 3.0, WOOD_DEEP, 0.2)
        tie = abs(y - 136.0 - 0.15 * (x - 66.0)) - 0.7
        if tie < 0.6 and gd < -0.5:
            best = (gd, best[1] + 0.4, RUST, 0.3)
    return best


def beads_sample(x, y):
    """A short string of turquoise and brass beads stretched taut across the rear bay, from hoop to hoop."""
    ax, ay, bx, by = 112.0, 114.0, 150.0, 96.0
    if x < ax - 6 or x > bx + 6 or y < by - 6 or y > ay + 6:
        return NONE
    cd = sd_segment(x, y, ax, ay, bx, by) - 0.55
    best = (cd, 3.0, mix(CANVAS, DUNE, 0.6), 0.2)
    for k in range(7):
        t = (k + 0.5) / 7
        px, py = lerp(ax, bx, t), lerp(ay, by, t)
        c = bead(x, y, px, py, 2.1 if k % 2 == 0 else 1.5, TEAL if k % 2 == 0 else BRASS)
        if c[0] < best[0]:
            best = (c[0], c[1] + 0.5, c[2], c[3])
    for px, py in ((ax, ay), (bx, by)):
        c = brass_stud(x, y, px, py, 1.6)
        if c[0] < best[0]:
            best = c
    return best


def wagon_img():
    return layered(WAGON_W, WAGON_H, [
        (chassis_sample, dict(gain=1.0, spec=0.4, gloss=20), (1.0, 1.5, 1.0, 0.55)),
        (box_sample, dict(gain=0.9, spec=0.15, gloss=14), (1.0, 1.5, 1.0, 0.5)),
        (box_brass_sample, dict(gain=1.0, spec=0.7, gloss=30), (0.6, 0.9, 0.6, 0.5)),
        (hood_sample, dict(gain=0.85, spec=0.12, gloss=10, depth=0.8), (1.6, 2.6, 2.0, 0.55)),
        (lacing_sample, dict(gain=0.9, spec=0.3, gloss=20), (0.5, 0.8, 0.5, 0.45)),
        (beads_sample, dict(gain=1.0, spec=0.8, gloss=34), (0.6, 0.9, 0.6, 0.5)),
        (front_sample, dict(gain=1.0, spec=0.5, gloss=26), (1.0, 1.4, 0.9, 0.5)),
    ])


def wagon():
    return wagon_img().save("wagon.png")


# --- The wheel (wheel.png) ----------------------------------------------------------------------------------------------
# 128, centred, its rim at radius 0.47 of the canvas (WHEEL_RIM, 60.2), transparent outside and between the spokes: an
# iron tyre, a felloe of sun-bleached wood in six joined pieces, twelve tapered spokes, a brass hub with an iron cap and
# a ring of bolts. Turned by the engine.

WHEEL_RIM = 0.47


def wheel():
    return wheel_img().save("wheel.png")


def wheel_img():
    s = 128
    c = s / 2
    R = WHEEL_RIM * s

    def tyre(x, y):
        r = math.hypot(x - c, y - c)
        d = max(r - R, (R - 5.0) - r)
        e = min(R - r, r - (R - 5.0))
        return d, 2.6 + 1.4 * clamp(e / 1.6) ** 0.7 + 0.2 * GRAIN.fbm(x / 2.0, y / 2.0, 2), \
            mix(IRON, (0.42, 0.36, 0.32), 0.35 + 0.25 * GRAIN2.fbm(x / 8.0, y / 8.0, 2)), 0.7

    def felloe(x, y):
        r = math.hypot(x - c, y - c)
        a = math.atan2(y - c, x - c)
        d = max(r - (R - 4.5), (R - 13.0) - r)
        e = min((R - 4.5) - r, r - (R - 13.0))
        k = (a / TAU * 6) % 1.0
        joint = min(k, 1 - k) * TAU / 6 * r
        col, g = wood_col(a * 40.0, r, BLEACHED, 21)
        z = 2.2 + 1.0 * clamp(e / 1.4) ** 0.7 + g - 0.8 * math.exp(-(joint / 0.8) ** 2)
        return d, z, col, 0.2

    def spokes(x, y):
        r = math.hypot(x - c, y - c)
        if r > R - 10.0:
            return NONE
        a = math.atan2(y - c, x - c)
        k = (a / TAU * 12) % 1.0
        off = min(k, 1 - k) * TAU / 12 * r
        hw = 2.6 - 0.9 * clamp((r - 12.0) / 36.0)
        d = off - hw
        col, g = wood_col(r * 3.0, off * 4.0 + round(a / TAU * 12) * 7, mix(BLEACHED, WOOD, 0.35), 23)
        z = 2.0 + 1.0 * clamp(-d / hw) ** 0.6 + g
        return d, z, col, 0.25

    def hub(x, y):
        r = math.hypot(x - c, y - c)
        if r > 14.0:
            return NONE
        if r < 5.0:
            return r - 5.0, 5.4 + 1.4 * math.sqrt(max(0.0, 1 - (r / 5.0) ** 2)), IRON, 0.8
        a = math.atan2(y - c, x - c)
        k = (a / TAU * 6) % 1.0
        bolt = math.hypot(min(k, 1 - k) * TAU / 6 * r, r - 9.5)
        z = 3.6 + 1.6 * clamp((13.0 - r) / 2.0) ** 0.7
        col = mix(BRASS, BRASS_LIGHT, 0.15)
        if bolt < 1.4:
            z += 0.8 * math.sqrt(max(0.0, 1 - (bolt / 1.4) ** 2))
            col = mix(col, BRASS_DEEP, 0.4)
        return r - 13.0, z, col, 0.95

    img = layered(s, s, [
        (spokes, dict(gain=1.0, spec=0.25, gloss=16), (0.8, 1.2, 0.9, 0.5)),
        (felloe, dict(gain=1.0, spec=0.2, gloss=16), None),
        (tyre, dict(gain=1.0, spec=0.6, gloss=24), None),
        (hub, dict(gain=1.0, spec=0.8, gloss=30), (0.8, 1.2, 0.9, 0.55)),
    ])
    return img


# --- The alpaca (alpaca.png) ------------------------------------------------------------------------------------------
# Canvas geometry (the engine's numbers): alpaca.png 512 x 128, four frames 128 square side by side: an alpaca in
# harness walking, facing right, a walk cycle (each leg in a different place in each frame: a lateral walk, hind left,
# fore left, hind right, fore right a quarter apart). Its hooves at y 0.97 of every frame (HOOVES); its harness's back
# point (the trace's brass ring, tied to the wagon's hitch) at (0.12, 0.56) (HARNESS), the same in every frame. Shaggy
# cream fleece, a saddle blanket in the theme's own stripes (rust, saffron, cream, indigo), a little leather saddlebag
# (the vulpera's Alpaca Saddlebags), a collar with a small brass bell, a leather trace back to the ring.

AL = 128
HOOVES = 0.97
HARNESS = (0.12, 0.56)
# (hip x, phase, near) for each leg: hind left, fore left, hind right, fore right
LEGS = [(30.0, 0.0, True, False), (78.0, 0.25, True, True), (36.0, 0.5, False, False), (84.0, 0.75, False, True)]
FLEECE_N = Noise(61101, 32, 32)
FLEECE_M = Noise(61102, 64, 64)


def leg_pts(f, hip_x, phase, fore, bob):
    s = (f / 4.0 + phase) % 1.0
    ground = HOOVES * AL - 2.4
    if s < 0.6:
        fx = hip_x + 9.0 - 18.0 * (s / 0.6)
        lift = 0.0
    else:
        u = (s - 0.6) / 0.4
        fx = hip_x - 9.0 + 18.0 * (u * u * (3 - 2 * u))
        lift = 9.0 * math.sin(math.pi * u)
    hy = 80.0 + bob
    fy = ground - lift
    # the knee between, bent forward for a hind leg's hock and back for a foreleg's knee as it lifts
    mx, my = (hip_x + fx) / 2, (hy + fy) / 2
    bend = (2.0 + 0.5 * lift) * (-1 if fore else 1)
    return [(hip_x, hy, 7.6), (mx + bend, my, 4.4), (fx, fy - 4.0, 3.2), (fx + 0.8, fy, 2.6)]


def alpaca_parts(f):
    bob = (0.0, -1.4, 0.0, -1.4)[f]
    nod = (0.0, 1.2, 2.0, 0.8)[f]
    return bob, nod


def alpaca_body_d(x, y, f):
    """The fleece's signed distance (torso, neck, head, ears, tail tuft, near legs) and what part is nearest."""
    bob, nod = alpaca_parts(f)
    torso = sd_ellipse(x, y, 52.0, 66.0 + bob, 36.0, 19.0)
    neck = sd_chain(x, y, [(79.0, 60.0 + bob, 11.0), (87.0, 42.0 + bob + nod * 0.5, 8.4), (93.0, 26.0 + bob + nod, 7.2)])[0]
    head = sd_ell_rot(x, y, 99.0, 21.0 + bob + nod, 9.2, 6.8, 12.0)
    muzzle = sd_ellipse(x, y, 108.0, 25.0 + bob + nod, 5.2, 4.4)
    ear1 = sd_chain(x, y, [(95.0, 15.0 + bob + nod, 2.6), (93.5, 8.0 + bob + nod, 2.0), (93.0, 4.0 + bob + nod, 0.6)])[0]
    ear2 = sd_chain(x, y, [(99.5, 15.0 + bob + nod, 2.6), (100.5, 8.0 + bob + nod, 2.0), (101.5, 4.5 + bob + nod, 0.6)])[0]
    tail = sd_ellipse(x, y, 17.5, 58.0 + bob, 5.0, 6.5)
    d = smin(torso, neck, 6.0)
    d = smin(d, head, 3.0)
    d = smin(d, muzzle, 2.0)
    d = min(d, ear1, ear2)
    d = smin(d, tail, 3.0)
    for hx, ph, near, fore in LEGS:
        if near:
            d = smin(d, sd_chain(x, y, leg_pts(f, hx, ph, fore, bob))[0], 3.0)
    return d, torso, neck, head, muzzle


def alpaca_sample(x, y):
    f = int(x // AL)
    x -= f * AL
    if f > 3:
        return NONE
    bob, nod = alpaca_parts(f)
    d, torso, neck, head, muzzle = alpaca_body_d(x, y, f)
    if d > 6.0:
        return NONE
    # shaggy: the fleece's edge broken by tufts, lumpy, lighter at the top
    tuft = 1.3 * FLEECE_N.fbm(x / 3.2 + f * 5, y / 3.2, 2) + 0.5 * abs(FLEECE_M.fbm(x / 1.6, y / 1.6, 1))
    shin = y > 96.0 + bob and torso > 2.0
    dd = d + (0.4 * tuft if shin else tuft)
    # soft locks of fleece: rounded lumps, little fine noise
    lock = FLEECE_N.fbm(x / 4.5, y / 4.5 + f * 3, 2)
    z = 7.0 * clamp(-dd / 7.0) ** 0.6 + 1.1 * lock + 0.2 * FLEECE_M.fbm(x / 1.5, y / 1.5, 1)
    col = mix(FLEECE, (1.0, 0.96, 0.88), clamp((70.0 - y) / 60.0) * 0.4)
    if muzzle < 0.5 and head > -2.0:
        col = mix(col, (0.82, 0.66, 0.50), 0.6)
    if shin:
        col = mix(col, (0.86, 0.76, 0.62), 0.5)
    if y > HOOVES * AL - 5.0 and shin:
        col = mix(col, (0.30, 0.22, 0.18), 0.85)
    # the eye
    ex, ey = 101.0, 19.0 + bob + nod
    ed = math.hypot(x - ex, y - ey) - 1.5
    if ed < 0.6:
        col = mix(col, (0.08, 0.05, 0.05), cover(ed, 0.6))
        z += 0.6
    return dd, z, col, 0.12


def alpaca_far_sample(x, y):
    f = int(x // AL)
    x -= f * AL
    if f > 3:
        return NONE
    bob, _ = alpaca_parts(f)
    best = NONE
    for hx, ph, near, fore in LEGS:
        if not near:
            d = sd_chain(x, y, leg_pts(f, hx, ph, fore, bob))[0]
            d += 0.5 * FLEECE_N.fbm(x / 2.0, y / 2.0, 2)
            if d < best[0]:
                col = mix((0.70, 0.62, 0.52), (0.26, 0.19, 0.16), smoothstep(HOOVES * AL - 6.0, HOOVES * AL - 4.0, y))
                best = (d, 3.0 * clamp(-d / 3.0) ** 0.6, col, 0.1)
    return best


BLANKET_STRIPES = [(0.0, RUST), (5.0, CREAM), (6.6, SAFFRON), (11.0, INDIGO), (14.0, SAFFRON), (16.0, RUST),
                   (27.0, SAFFRON), (29.0, INDIGO), (32.0, SAFFRON), (36.4, CREAM), (38.0, RUST)]


def harness_sample(x, y):
    f = int(x // AL)
    x -= f * AL
    if f > 3:
        return NONE
    bob, nod = alpaca_parts(f)
    best = NONE
    # the saddle blanket over the back: its top follows the back's curve, a straight lower edge
    bx0, bx1 = 33.0, 73.0
    if bx0 - 2 < x < bx1 + 2 and 40 < y < 80:
        torso = sd_ellipse(x, y, 52.0, 66.0 + bob, 36.0, 19.0)
        bd = max(torso + 1.0, bx0 - x, x - bx1, y - (74.0 + bob - 0.02 * (x - 53.0) ** 2 * 0.1))
        if bd < 2.0:
            u = x - bx0
            col = RUST
            for sx, sc in BLANKET_STRIPES:
                if u >= sx:
                    col = sc
            edge = min(x - bx0, bx1 - x)
            z = 9.0 + 1.4 * clamp(-bd / 1.4) ** 0.7 + 0.4 * GRAIN.fbm(x / 1.5, y / 1.5, 2)
            # a border along its lower edge, a fine weave
            if (74.0 + bob) - y < 3.2:
                col = mix(INDIGO, RUST, 0.2)
            col = scale3(col, 0.94 + 0.06 * (1 if (int(x * 1.3) + int(y * 1.3)) % 2 else -1))
            best = (bd, z, faded(col, 0.08), 0.15)
    # the saddlebag
    sb = sd_box(x, y, 52.0, 70.0 + bob, 8.0, 7.0, 2.4)
    if sb < best[0] or (sb < 0 and best[0] < 0):
        col = mix((0.52, 0.28, 0.16), (0.40, 0.20, 0.12), clamp((y - 63.0 - bob) / 14.0))
        flap = 66.5 + bob - y
        z = 11.0 + 1.6 * clamp(-sb / 1.6) ** 0.7
        if flap > -0.8:
            z += 0.8
            col = scale3(col, 1.08)
        bk = sd_box(x, y, 52.0, 67.0 + bob, 1.6, 1.6, 0.4)
        if bk < 0.4:
            col = mix(col, BRASS_LIGHT, cover(bk, 0.6))
            z += 0.6
        best = (sb, z, col, 0.4)
    # the collar round the neck's foot and its little bell
    cd = sd_segment(x, y, 79.0, 50.0 + bob, 88.0, 68.0 + bob) - 2.2
    if cd < best[0]:
        best = (cd, 10.0 + 1.0 * clamp(-cd), mix(RUST, SAFFRON, 0.25), 0.3)
    bell = smin(sd_ellipse(x, y, 88.0, 73.6 + bob, 2.8, 3.2), sd_box(x, y, 88.0, 76.4 + bob, 3.6, 0.8, 0.4), 1.0)
    if bell < best[0]:
        best = (bell, 11.0 + 1.6 * clamp(-bell / 2.0) ** 0.6, mix(BRASS, BRASS_LIGHT, 0.2), 1.0)
    # the trace: leather from the collar back along the side to its brass ring at HARNESS (fixed in every frame)
    hx, hy = HARNESS[0] * AL, HARNESS[1] * AL
    td = sd_segment(x, y, 84.0, 62.0 + bob, hx + 2.6, hy) - 1.0
    if td < best[0]:
        best = (td, 12.0, mix(WOOD_DEEP, RUST, 0.35), 0.3)
    rd = abs(math.hypot(x - hx, y - hy) - 2.3) - 0.9
    if rd < best[0]:
        best = (rd, 12.5, mix(BRASS, BRASS_LIGHT, 0.3), 1.0)
    return best


def alpaca_img():
    return layered(4 * AL, AL, [
        (alpaca_far_sample, dict(gain=0.9, spec=0.05, gloss=10), None),
        (alpaca_sample, dict(gain=0.85, spec=0.08, gloss=10, depth=0.9), (0.8, 1.2, 1.2, 0.45)),
        (harness_sample, dict(gain=1.0, spec=0.4, gloss=24), (0.6, 0.9, 0.7, 0.45)),
    ])


def alpaca():
    return alpaca_img().save("alpaca.png")


# --- The tail (tail.png) ----------------------------------------------------------------------------------------------
# Canvas geometry (the engine's numbers): tail.png 1024 x 256, four frames 256 square side by side: a long, fluffy
# fennec-fox tail, sandy fur with a cream tip and a soft fur edge, lit from the top left, ONE coverage mask with fur
# strokes along it; a flick cycle (frame 1 curled low, 2 swept up, 3 arched over, 4 whisking away); its root at
# (0.12, 0.88) of every frame (ROOT), its tip toward the right and up.

TS = 256
ROOT = (0.12, 0.88)
_R = (ROOT[0] * TS, ROOT[1] * TS)
TAIL_POSES = [
    # curled low: out to the right along the ground, the tip curling up and back
    [(_R[0], _R[1], 10.0), (64.0, 218.0, 20.0), (104.0, 206.0, 28.0), (146.0, 190.0, 32.0), (180.0, 166.0, 31.0),
     (196.0, 138.0, 26.0), (188.0, 112.0, 18.0), (170.0, 100.0, 7.0)],
    # swept up: rising to the right in one long sweep
    [(_R[0], _R[1], 10.0), (54.0, 196.0, 20.0), (80.0, 162.0, 28.0), (112.0, 128.0, 32.0), (148.0, 98.0, 31.0),
     (182.0, 72.0, 26.0), (208.0, 52.0, 18.0), (226.0, 40.0, 7.0)],
    # arched over: up, over and down to the right
    [(_R[0], _R[1], 10.0), (40.0, 186.0, 20.0), (60.0, 142.0, 28.0), (94.0, 106.0, 32.0), (138.0, 86.0, 31.0),
     (178.0, 90.0, 26.0), (204.0, 110.0, 18.0), (214.0, 130.0, 7.0)],
    # whisking away: flung out to the right and up, the tip trailing
    [(_R[0], _R[1], 10.0), (70.0, 206.0, 20.0), (112.0, 182.0, 28.0), (150.0, 152.0, 31.0), (182.0, 120.0, 29.0),
     (204.0, 88.0, 24.0), (218.0, 60.0, 16.0), (224.0, 38.0, 6.0)],
]
_TAIL_CHAINS = [smooth_chain(p, 6) for p in TAIL_POSES]
FUR_A = Noise(61201, 64, 64)
FUR_B = Noise(61202, 64, 16)


def tail_geo(x, y, pts):
    """Distance to the tail's surface, how far along it (0 root .. 1 tip), the signed offset across, the radius there,
    the length along. The nearest point of the centre line decides (not the nearest surface), so along and across run
    on smoothly from one segment to the next and the shading shows no joins."""
    n = len(pts) - 1
    acc = 0.0
    best = 1e9
    bl, bside, br = 0.0, 0.0, 1.0
    for i in range(n):
        ax, ay, ra = pts[i]
        bx, by, rb = pts[i + 1]
        dx, dy = bx - ax, by - ay
        ll = dx * dx + dy * dy
        seg = math.sqrt(ll)
        t = clamp(((x - ax) * dx + (y - ay) * dy) / ll) if ll > 1e-12 else 0.0
        px, py = x - ax - dx * t, y - ay - dy * t
        dist = px * px + py * py
        if dist < best:
            best = dist
            bside = (dx * py - dy * px) / (seg or 1)
            br = ra + (rb - ra) * t
            bl = acc + seg * t
        acc += seg
    dist = math.sqrt(best)
    return dist - br, bl / acc, bside, br, bl


def tail_sample(x, y):
    f = int(x // TS)
    if f > 3:
        return NONE
    x -= f * TS
    pts = _TAIL_CHAINS[f]
    d, t, side, r, along = tail_geo(x, y, pts)
    if d > 14.0:
        return NONE
    rr = max(r, 1.0)
    across = side / rr
    # fur: long fine strands along the tail; at its edge wisps reaching out toward the tip, longer toward the brush
    strands = FUR_A.fbm(along / 16.0, side / 1.1, 2)
    wisp = FUR_B.fbm(along / 3.2 + f * 9.0, side / 5.0, 2)
    edge = smoothstep(0.5, 1.05, abs(across))
    dd = d - (1.8 + 3.6 * t) * (0.55 + 1.0 * wisp) * edge - 1.4 * strands * edge
    cross = clamp(1 - across * across)
    z = 0.42 * rr * math.sqrt(cross) + 0.55 * strands
    col = mix(DUNE, FUR, smoothstep(0.0, 0.3, t))
    col = mix(col, SAND, smoothstep(0.35, 0.65, t) * 0.55)
    col = mix(col, CREAM, smoothstep(0.70, 0.86, t))
    # paler fur toward the edges and the underside, strands a touch lighter and darker
    col = mix(col, CREAM, 0.25 * edge)
    col = scale3(col, 1.0 + 0.07 * strands)
    return dd, z, col, 0.08


def tail():
    img = surf(4 * TS, TS, tail_sample, ss=2, gain=0.85, spec=0.06, gloss=10, depth=0.8, soft=5.0)
    return img.save("tail.png")


# --- Compositing (the feather's caravan is the engine's own drawings, small) ----------------------------------------

def sample_img(img, x, y):
    """Bilinear sample of a straight-alpha image, premultiplied: (r*a, g*a, b*a, a)."""
    x -= 0.5
    y -= 0.5
    x0, y0 = int(math.floor(x)), int(math.floor(y))
    fx, fy = x - x0, y - y0
    acc = [0.0, 0.0, 0.0, 0.0]
    for dy, wy in ((0, 1 - fy), (1, fy)):
        for dx, wx in ((0, 1 - fx), (1, fx)):
            xx, yy = x0 + dx, y0 + dy
            if 0 <= xx < img.w and 0 <= yy < img.h:
                i = yy * img.w + xx
                a = img.a[i] * wx * wy
                acc[0] += img.r[i] * a
                acc[1] += img.g[i] * a
                acc[2] += img.b[i] * a
                acc[3] += a
    return acc


def paste_scaled(dst, src, ox, oy, scale, crop=None, tint=(1.0, 1.0, 1.0), taps=4):
    """src (or its crop (x0, y0, w, h)) drawn over dst at (ox, oy), scale dst pixels per src pixel, area-sampled."""
    cx0, cy0, cw, ch = crop or (0, 0, src.w, src.h)
    w, h = cw * scale, ch * scale
    for y in range(max(0, int(oy)), min(dst.h, int(math.ceil(oy + h)))):
        for x in range(max(0, int(ox)), min(dst.w, int(math.ceil(ox + w)))):
            acc = [0.0, 0.0, 0.0, 0.0]
            for j in range(taps):
                for i in range(taps):
                    sx = cx0 + (x + (i + 0.5) / taps - ox) / scale
                    sy = cy0 + (y + (j + 0.5) / taps - oy) / scale
                    if cx0 <= sx < cx0 + cw and cy0 <= sy < cy0 + ch:
                        s = sample_img(src, sx, sy)
                        for c in range(4):
                            acc[c] += s[c]
            n = taps * taps
            a = acc[3] / n
            if a > 0.002:
                dst.over(y * dst.w + x, (acc[0] / acc[3] * tint[0], acc[1] / acc[3] * tint[1], acc[2] / acc[3] * tint[2]), a)


# --- Body (body.png) ------------------------------------------------------------------------------------------------
# 256 x 256, opaque, tiled both ways: the inside of the canopy at dusk: a quiet patchwork of dark dyed canvas (plum,
# indigo, a dark rust, a dark teal), each patch its own weave, joined by fine running-stitch seams; very low contrast,
# quiet behind items; rescaled to BODY_MEAN (a deep plum-indigo) so pale text reads over it.

# Rows of patches (top of the row, then each patch's left edge and dye), every coordinate repeating over 256.
BODY_ROWS = [
    (0.0, [(0.0, 0), (72.0, 1), (148.0, 2), (196.0, 3)]),
    (70.0, [(36.0, 2), (112.0, 0), (180.0, 1), (236.0, 3)]),
    (134.0, [(10.0, 3), (84.0, 1), (128.0, 0), (204.0, 2)]),
    (190.0, [(50.0, 1), (118.0, 3), (166.0, 2), (230.0, 0)]),
]
BODY_DYES = [(0.115, 0.070, 0.120), (0.085, 0.075, 0.140), (0.135, 0.070, 0.075), (0.065, 0.095, 0.110)]


def _wrap(v):
    return v % 256.0


def _pd(a, b):
    """Distance between two coordinates on a 256 loop."""
    d = abs(a - b) % 256.0
    return min(d, 256.0 - d)


def body_patch(X, Y):
    """The patch a point is in, its dye, and its distance to the nearest seam (horizontal, vertical)."""
    wave = 2.0 * math.sin(TAU * X / 256.0 * 2) + 1.0 * math.sin(TAU * X / 256.0 * 3 + 1.0)
    yy = _wrap(Y - wave)
    r = len(BODY_ROWS) - 1
    for k in range(len(BODY_ROWS)):
        if yy < BODY_ROWS[k][0]:
            r = k - 1
            break
    top = BODY_ROWS[r][0]
    nxt = BODY_ROWS[(r + 1) % len(BODY_ROWS)][0] + (256.0 if r + 1 == len(BODY_ROWS) else 0.0)
    hd = min(yy - top, nxt - yy)
    cols = BODY_ROWS[r][1]
    xx = _wrap(X + 1.5 * math.sin(TAU * Y / 256.0 * 2 + r))
    dye = cols[-1][1]
    for k in range(len(cols)):
        if xx >= cols[k][0]:
            dye = cols[k][1]
    vd = min(_pd(xx, c[0]) for c in cols)
    return dye, hd, vd, r


def body():
    s = 256
    cloud = Noise(62001, 4, 4)
    weave = Noise(62002, 128, 128)
    base = []
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            dye, hd, vd, r = body_patch(X, Y)
            col = BODY_DYES[dye]
            # each patch its own weave: a fine twill, a plain weave, a coarser one
            if dye in (0, 2):
                wv = 0.5 + 0.5 * math.sin(TAU * (X + Y) / 4.0)
            elif dye == 1:
                wv = 0.5 + 0.25 * math.sin(TAU * X / 3.2) + 0.25 * math.sin(TAU * Y / 3.2)
            else:
                wv = 0.5 + 0.5 * math.sin(TAU * (X - Y) / 5.33333333)
            t = 1.0 + 0.12 * cloud.fbm(X / 64, Y / 64, 2) + 0.05 * (wv - 0.5) + 0.03 * weave.fbm(X / 2, Y / 2, 1)
            col = scale3(col, t)
            # seams: a soft fold, and a running stitch of pale thread a little in from each
            sd = min(hd, vd)
            col = scale3(col, 1.0 - 0.22 * math.exp(-(sd / 1.3) ** 2) + 0.07 * math.exp(-((sd - 2.4) / 1.0) ** 2))
            thread = 99.0
            if abs(hd - 3.2) < 1.2 and (X % 6.4) < 3.4:
                thread = abs(hd - 3.2)
            if abs(vd - 3.2) < 1.2 and (Y % 6.4) < 3.4:
                thread = min(thread, abs(vd - 3.2))
            if thread < 1.0:
                col = mix(col, (0.30, 0.24, 0.26), 0.42 * cover(thread - 0.35, 0.5))
            base.append(col)
    img = Image(s, s, (0.0, 0.0, 0.0, 1.0))
    chans = [img.r, img.g, img.b]
    for c in range(3):
        k = BODY_MEAN[c] / (sum(b[c] for b in base) / (s * s))
        chans[c][:] = [b[c] * k for b in base]
    return img.save("body.png")


# --- The frame (frame.png, frame_outer.png) ---------------------------------------------------------------------------
# frame.png 64 x 256, tiled down, straddling the bag's inner edge (the file's middle): a sun-bleached wooden tent pole
# (x 12 to 28) with a brass band every 128 and cord wound round it in a crossing pattern between; on the body's side the
# canvas's hem (x 37 to 45) with a brass grommet every 32 (GROMMET_X), laced to the pole by cords crossing from each
# grommet to the pole. frame_outer.png the outer side's own drawing (shapes mirrored, the light not).

POLE_X0, POLE_X1 = 12.0, 28.0
GROMMET_X = 41.0


def pole_wood(X, y, x0, x1, seed):
    """A round wooden pole across x0..x1 (its axis down): (height, colour)."""
    c = (x0 + x1) / 2
    hw = (x1 - x0) / 2
    u = clamp((X - c) / hw, -1.0, 1.0)
    z = hw * 0.9 * math.sqrt(max(0.0, 1 - u * u))
    col, g = wood_col(X, y, BLEACHED, seed, along_x=False)
    return z + g * 0.6, col


def frame_art(right):
    w, h = 64, 256

    def mx(x):
        return 64.0 - x if right else x

    def pole(x, y):
        X = mx(x)
        y %= 256.0
        d = max(POLE_X0 - X, X - POLE_X1)
        z, col = pole_wood(X, y, POLE_X0, POLE_X1, 31)
        # brass bands
        band = min(_pd(y, 8.0), _pd(y, 136.0))
        if band < 4.5:
            col = mix(BRASS, BRASS_LIGHT, 0.15)
            z += 1.2 * clamp((4.5 - band) / 1.0)
            if band > 3.2:
                col = BRASS_DEEP
            return d - (1.0 if band < 3.2 else 0.0), z, col, 0.9
        return d, z, col, 0.25

    def wraps(x, y):
        """Cord wound round the pole in a crossing pattern between the bands."""
        X = mx(x)
        y %= 256.0
        if X < POLE_X0 - 2 or X > POLE_X1 + 2:
            return NONE
        best = NONE
        for y0 in (72.0, 200.0):
            if _pd(y, y0) > 24:
                continue
            for k in range(-2, 3):
                for sgn in (1, -1):
                    cy = y0 + k * 7.0
                    # a turn of cord across the pole's face, leaning one way, then the other
                    dd = sd_segment(X, y, POLE_X0, cy - sgn * 4.0, POLE_X1, cy + sgn * 4.0) - 1.05
                    for wy in (-256.0, 0.0, 256.0):
                        dd = min(dd, sd_segment(X, y + wy, POLE_X0, cy - sgn * 4.0, POLE_X1, cy + sgn * 4.0) - 1.05)
                    if dd < best[0]:
                        twist = 0.5 + 0.5 * math.sin((X + y * sgn) * 2.4)
                        u = clamp((X - (POLE_X0 + POLE_X1) / 2) / 8.0, -1.0, 1.0)
                        best = (max(dd, abs(X - 20.0) - 8.6), 6.6 * math.sqrt(max(0.0, 1 - u * u)) + 1.6 + 0.3 * twist,
                                mix(mix(CANVAS, DUNE, 0.45), RUST, 0.25 if sgn > 0 else 0.0), 0.3)
        return best

    def hem(x, y):
        X = mx(x)
        y %= 256.0
        d = max(36.5 - X, X - 45.5)
        e = min(X - 36.5, 45.5 - X)
        z = 1.6 + 0.8 * clamp(e / 1.4) ** 0.7
        col = mix(CANVAS, DUNE, 0.3)
        col = scale3(col, 0.95 + 0.05 * GRAIN.fbm(X / 2.0, y / 2.0, 2))
        # running stitch down its body-side edge
        if abs(X - 43.6) < 0.8 and (y % 5.12) < 2.6:
            col = mix(col, CREAM, 0.8)
            z += 0.3
        gy = (y % 32.0)
        gd = math.hypot(X - GROMMET_X, gy - 16.0)
        if gd < 3.6:
            if gd < 1.8:
                return d, z - 1.0, mix(col, SHADE, 0.6), 0.1
            return d, z + 1.4 * math.sqrt(max(0.0, 1 - ((gd - 2.7) / 0.9) ** 2)), mix(BRASS, BRASS_LIGHT, 0.25), 1.0
        return d, z, col, 0.15

    def lacing(x, y):
        """From each grommet a cord to the pole, above and below: a zigzag lacing."""
        X = mx(x)
        y %= 256.0
        if X < POLE_X1 - 3 or X > GROMMET_X + 2:
            return NONE
        best = NONE
        k0 = int(y // 32.0)
        for k in (k0 - 1, k0, k0 + 1):
            gy = k * 32.0 + 16.0
            for ty in (gy - 16.0, gy + 16.0):
                for wy in (-256.0, 0.0, 256.0):
                    dd = sd_segment(X, y + wy, GROMMET_X - 1.0, gy, POLE_X1 - 1.5, ty) - 0.85
                    if dd < best[0]:
                        best = (dd, 3.2 + 0.4 * math.sin((X + y) * 2.6), mix(CANVAS, DUNE, 0.5), 0.3)
        return best

    return layered(w, h, [
        (hem, dict(gain=0.9, spec=0.35, gloss=20), (0.8, 1.2, 0.9, 0.5)),
        (pole, dict(gain=1.0, spec=0.35, gloss=20), (1.6, 2.0, 1.4, 0.6)),
        (lacing, dict(gain=0.9, spec=0.2, gloss=16), (0.6, 0.9, 0.6, 0.5)),
        (wraps, dict(gain=0.9, spec=0.2, gloss=16), (0.5, 0.8, 0.5, 0.45)),
    ], wrap_y=True)


def frame():
    frame_art(False).save("frame.png")
    return frame_art(True).save("frame_outer.png")


# --- Top, grommets and base (top.png, grommets.png, base.png) ----------------------------------------------------------
# top.png 256 x 64, tiled across: the canopy's top edge: a wooden ridge pole (y 6 to 16) with brass bands, under it a taut
# band of patched canvas strips (y 20 to 40: faded saffron, rust and indigo patches, stitched), small brass grommets along
# its top (GROMMET_Y, every 32) laced up round the ridge pole; nothing hangs; clear below y 44. grommets.png the grommets'
# glints alone (white, for ADD). base.png 256 x 32: the wagon's running board: worn planks (y 6 to 26) with brass studs,
# seamless across.

GROMMET_Y = 24.0
GROMMET_XS = [16.0 + 32.0 * k for k in range(8)]
TOP_PATCHES = [(0.0, faded(SAFFRON, 0.38)), (44.0, faded(RUST, 0.32)), (92.0, faded(INDIGO, 0.3)),
               (128.0, faded(SAFFRON, 0.38)), (176.0, faded(TEAL, 0.36)), (212.0, faded(RUST, 0.32))]


def top():
    w, h = 256, 64

    def ridge(x, y):
        x %= 256.0
        d = max(6.0 - y, y - 16.0)
        v = clamp((y - 11.0) / 5.0, -1.0, 1.0)
        col, g = wood_col(x, y, BLEACHED, 41)
        z = 4.5 * math.sqrt(max(0.0, 1 - v * v)) + g * 0.6
        band = min(_pd(x, 0.0), _pd(x, 128.0))
        if band < 4.0:
            col = mix(BRASS, BRASS_LIGHT, 0.15) if band < 3.0 else BRASS_DEEP
            z += 0.8
            return d - (0.8 if band < 3.0 else 0.0), z, col, 0.9
        return d, z, col, 0.25

    def band_(x, y):
        x %= 256.0
        d = max(20.0 - y, y - 40.0)
        e = min(y - 20.0, 40.0 - y)
        col = TOP_PATCHES[-1][1]
        for sx, c in TOP_PATCHES:
            if x >= sx:
                col = c
        seam = min(_pd(x, p[0]) for p in TOP_PATCHES)
        z = 2.0 + 1.0 * clamp(e / 1.6) ** 0.7 - 0.7 * math.exp(-(seam / 1.0) ** 2)
        col = scale3(col, 0.86 + 0.05 * GRAIN.fbm(x / 2.0, y / 2.0, 2) - 0.10 * (y - 20.0) / 20.0)
        # a hem along the bottom, running stitches along both edges and beside each seam
        if 40.0 - y < 3.5:
            col = scale3(col, 0.85)
            z += 0.4
        st = 99.0
        for sy in (23.2, 36.0):
            if abs(y - sy) < 1.2 and (x % 5.12) < 2.6:
                st = min(st, abs(y - sy) - 0.5)
        if abs(seam - 2.8) < 1.2 and (y % 5.0) < 2.6 and 24.0 < y < 37.0:
            st = min(st, abs(seam - 2.8) - 0.5)
        if st < 0.6:
            col = mix(col, CREAM, 0.85 * cover(st, 0.6))
            z += 0.3
        return d, z, col, 0.15

    def grommets(x, y):
        x %= 256.0
        best = NONE
        for gx in GROMMET_XS:
            ddx = ((x - gx + 128) % 256) - 128
            if abs(ddx) > 8:
                continue
            gd = math.hypot(ddx, y - GROMMET_Y)
            if gd < 3.6:
                if gd < 1.6:
                    best = (gd - 1.6, 2.0, SHADE, 0.1)
                else:
                    best = (gd - 3.6, 3.0 + 1.2 * math.sqrt(max(0.0, 1 - ((gd - 2.6) / 1.0) ** 2)),
                            mix(BRASS, BRASS_LIGHT, 0.25), 1.0)
            # its lacing up round the ridge pole
            for sgn in (-1, 1):
                cd = sd_segment(ddx, y, sgn * 1.0, GROMMET_Y - 2.0, sgn * 5.0, 11.0) - 0.8
                if cd < best[0]:
                    best = (cd, 5.6, mix(CANVAS, DUNE, 0.5), 0.3)
        return best

    img = layered(w, h, [
        (band_, dict(gain=0.9, spec=0.2, gloss=16), (1.0, 1.6, 1.2, 0.55)),
        (ridge, dict(gain=1.0, spec=0.3, gloss=20), (1.2, 1.8, 1.2, 0.6)),
        (grommets, dict(gain=1.0, spec=0.7, gloss=30), (0.5, 0.8, 0.5, 0.45)),
    ], wrap_x=True)
    return img.save("top.png")


def grommets():
    img = white(256, 64)

    def fn(x, y):
        a = 0.0
        for gx in GROMMET_XS:
            ddx = ((x - gx + 128) % 256) - 128
            dd = math.hypot(ddx + 1.4, y - GROMMET_Y + 1.4)
            a = max(a, 0.9 * math.exp(-(dd / 1.1) ** 2) + 0.3 * math.exp(-(dd / 2.8) ** 2) + 0.08 * math.exp(-(dd / 6.0) ** 2))
        return clamp(a) * (1 - smoothstep(40.0, 46.0, y)) * smoothstep(0.0, 3.0, y)

    return field(img, fn).save("grommets.png")


def base():
    w, h = 256, 32

    def board(x, y):
        x %= 256.0
        d = max(5.0 - y, y - 27.0)
        k = int(x // 64)
        jx = min(x % 64.0, 64.0 - x % 64.0)
        e = min(jx, y - 5.0, 27.0 - y)
        col, g = wood_col(x, y, scale3(mix(WOOD, BLEACHED, 0.5), 0.95 + 0.05 * math.sin(k * 2.1)), 43 + k)
        z = 2.0 * clamp(e / 1.6) ** 0.7 + g
        # a worn plank line along its middle
        pl = abs(y - 16.0)
        z -= 0.8 * math.exp(-(pl / 0.8) ** 2)
        col = mix(col, scale3(WOOD, 0.6), 0.55 * (1 - clamp(min(jx, pl) / 0.9)))
        col = scale3(col, 1.0 - 0.12 * (y - 5.0) / 22.0)
        return d, z, col, 0.2

    def studs(x, y):
        x %= 256.0
        best = NONE
        for sx in range(8):
            cx = 16.0 + 32.0 * sx
            ddx = ((x - cx + 128) % 256) - 128
            for cy in (10.0, 22.0):
                c = brass_stud(ddx, y, 0.0, cy, 1.7)
                if c[0] < best[0]:
                    best = c
        return best

    img = layered(w, h, [
        (board, dict(gain=0.95, spec=0.2, gloss=18), (1.0, 1.5, 1.0, 0.55)),
        (studs, dict(gain=1.0, spec=0.8, gloss=30), (0.5, 0.8, 0.5, 0.45)),
    ], wrap_x=True)
    return img.save("base.png")


# --- Corners (corner_tl/tr/bl/br.png) ------------------------------------------------------------------------------------
# 64 x 64: where the poles meet: two wooden timbers crossing (arms open toward the body, x and y 16 to 30), lashed with
# cord wound diagonally, a brass cap on the joint (centre (23, 23)), each corner its own: a turquoise bead in the cap (top
# left), a small brass bell fixed on it (top right), a brass ring (bottom left), two turquoise beads (bottom right).
# Drawn for the top left and mirrored for each corner (shapes, not light).

def corners():
    s = 64
    for idx, (name, fx, fy) in enumerate((("corner_tl.png", False, False), ("corner_tr.png", True, False),
                                          ("corner_bl.png", False, True), ("corner_br.png", True, True))):
        def mp(x, y, fx=fx, fy=fy):
            return (s - x if fx else x), (s - y if fy else y)

        def timber(x, y):
            X, Y = mp(x, y)
            # a timber along each side, from the joint on toward the body, its end rounded at the joint
            ax = sd_box(X, Y, 44.0, 23.0, 24.0, 6.5, 2.0)
            ay = sd_box(X, Y, 23.0, 44.0, 6.5, 24.0, 2.0)
            if ax < ay:
                v = clamp((Y - 23.0) / 6.5, -1.0, 1.0)
                col, g = wood_col(X, Y, BLEACHED, 51 + idx)
                return ax, 5.0 * math.sqrt(max(0.0, 1 - v * v)) + g * 0.6, col, 0.25
            u = clamp((X - 23.0) / 6.5, -1.0, 1.0)
            col, g = wood_col(X, Y, BLEACHED, 55 + idx, along_x=False)
            return ay, 5.0 * math.sqrt(max(0.0, 1 - u * u)) + g * 0.6, col, 0.25

        def lashing(x, y):
            X, Y = mp(x, y)
            best = NONE
            if math.hypot(X - 23.0, Y - 23.0) > 17.0:
                return best
            for k in range(-3, 4):
                for sgn in (1, -1):
                    c = 23.0 + k * 3.6
                    dd = sd_segment(X, Y, c - 9.0 * sgn, 23.0 - 9.0, c + 9.0 * sgn, 23.0 + 9.0) - 1.0
                    dd = max(dd, math.hypot(X - 23.0, Y - 23.0) - 12.5)
                    if dd < best[0]:
                        best = (dd, 7.0 + 0.4 * math.sin((X + Y * sgn) * 2.4),
                                mix(mix(CANVAS, DUNE, 0.45), RUST, 0.3 if sgn > 0 else 0.0), 0.3)
            return best

        def cap(x, y, idx=idx):
            X, Y = mp(x, y)
            dd = math.hypot(X - 23.0, Y - 23.0)
            if dd > 11.0:
                return NONE
            if idx == 0 and dd < 3.6:
                return bead(X, Y, 23.0, 23.0, 3.6)
            if idx == 2:
                rd = abs(dd - 4.2) - 1.3
                if rd < 0.0 and dd < 6.0:
                    return rd, 10.5, mix(BRASS, BRASS_LIGHT, 0.4), 1.0
            if idx == 3:
                for bx, by in ((20.2, 20.2), (25.8, 25.8)):
                    if math.hypot(X - bx, Y - by) < 2.6:
                        return bead(X, Y, bx, by, 2.6)
            if idx == 1:
                bell = smin(sd_ellipse(X, Y, 23.0, 22.0, 3.6, 4.2), sd_box(X, Y, 23.0, 26.0, 4.6, 0.9, 0.5), 1.2)
                if bell < 0.0:
                    return bell, 10.0 + 2.0 * clamp(-bell / 2.4) ** 0.6, mix(BRASS, BRASS_LIGHT, 0.35), 1.0
            z = 8.0 + 2.2 * math.sqrt(max(0.0, 1 - (dd / 8.0) ** 2)) if dd < 8.0 else 8.0
            col = mix(BRASS, BRASS_LIGHT, 0.1)
            if 7.0 < dd:
                col = BRASS_DEEP
            return dd - 8.6, z, col, 0.95

        img = layered(s, s, [
            (timber, dict(gain=1.0, spec=0.3, gloss=20), (1.4, 1.8, 1.2, 0.6)),
            (lashing, dict(gain=0.9, spec=0.2, gloss=16), (0.6, 0.9, 0.6, 0.5)),
            (cap, dict(gain=1.0, spec=0.8, gloss=30), (0.8, 1.2, 0.9, 0.55)),
        ])
        img.save(name)


# --- Emblem and glow (crest.png, glow.png) --------------------------------------------------------------------------
# crest.png 128 x 128: the theme's own emblem: a fennec's head with great ears over a wagon wheel, in a brass ring, on a
# disc of dusk sky lit warm toward its foot. Centre (64, 64). glow.png 128: a soft round light (white, for ADD, tinted
# Lantern).

def crest():
    s = 128
    cx, cy = 64.0, 64.0
    hn = Noise(62101, 8, 8)

    def disc(x, y):
        r = math.hypot(x - cx, y - cy)
        d = r - 50.0
        col = mix((0.16, 0.12, 0.28), (0.52, 0.26, 0.20), smoothstep(30.0, 112.0, y))
        return d, 0.3 * hn.fbm(x / 6, y / 6, 2) + 1.0 * clamp(-d / 4.0) ** 0.5, col, 0.1

    def wheel_(x, y):
        wx, wy, R = 64.0, 82.0, 30.0
        r = math.hypot(x - wx, y - wy)
        if r > R + 1.0 or math.hypot(x - cx, y - cy) > 49.0:
            return NONE
        a = math.atan2(y - wy, x - wx)
        k = (a / TAU * 10) % 1.0
        sp = min(k, 1 - k) * TAU / 10 * r - 1.5
        rim = abs(r - (R - 2.5)) - 2.5
        hub = r - 5.0
        d = min(sp if r < R - 4.0 else 99.0, rim, hub)
        d = max(d, math.hypot(x - cx, y - cy) - 49.0)
        col = mix(BLEACHED, WOOD, 0.3)
        z = 2.5 + 1.0 * clamp(-d / 1.2)
        if rim < 0 and r > R - 2.0:
            col = IRON
        if hub < 0:
            col = mix(BRASS, BRASS_LIGHT, 0.2)
            z = 4.0 + 1.5 * math.sqrt(max(0.0, 1 - (r / 5.0) ** 2))
        return d, z, col, 0.5

    def fox(x, y):
        # the head: a soft broad skull and cheeks narrowing to a fine muzzle; two great ears
        skull = sd_ellipse(x, y, 64.0, 60.0, 17.0, 14.0)
        cheeks = sd_ellipse(x, y, 64.0, 68.0, 19.5, 10.5)
        muzzle = sd_ellipse(x, y, 64.0, 75.0, 6.0, 6.5)
        d = smin(smin(skull, cheeks, 4.0), muzzle, 5.0)
        ears = []
        for sgn in (-1, 1):
            e = sd_poly(x, y, [(64.0 + sgn * 6.0, 52.0), (64.0 + sgn * 36.0, 16.0), (64.0 + sgn * 20.0, 60.0)])
            ears.append(e - 2.0)
            d = smin(d, e - 2.0, 2.5)
        # cheek fur breaking the edge a little
        if y > 62.0:
            d += 0.6 * hn.fbm(x / 1.5, y / 1.5, 1) * clamp((y - 62.0) / 6.0)
        d = max(d, math.hypot(x - cx, y - cy) - 48.5)
        z = 6.0 * clamp(-d / 8.0) ** 0.6
        col = FUR
        # cream inner ears, a cream face below the eyes, darker ear rims
        for sgn, e in zip((-1, 1), ears):
            inner = sd_poly(x, y, [(64.0 + sgn * 10.0, 51.0), (64.0 + sgn * 33.0, 21.0), (64.0 + sgn * 21.0, 55.0)])
            if inner < 0.6 and e < 0:
                col = mix(col, (0.98, 0.84, 0.74), cover(inner, 0.8))
                z -= 1.5 * cover(inner, 1.0)
        face = sd_ellipse(x, y, 64.0, 72.0, 10.0, 6.5)
        col = mix(col, CREAM, 0.85 * cover(face, 2.0))
        # eyes, nose
        for sgn in (-1, 1):
            ed = sd_ell_rot(x, y, 64.0 + sgn * 8.0, 63.0, 3.0, 2.0, sgn * -20.0)
            if ed < 0.6:
                col = mix(col, (0.10, 0.06, 0.05), cover(ed, 0.6))
            gl = math.hypot(x - (64.0 + sgn * 8.0 - 1.0), y - 62.3) - 0.7
            if gl < 0.5:
                col = mix(col, CREAM, cover(gl, 0.5))
        nd = sd_ellipse(x, y, 64.0, 79.5, 2.4, 1.7)
        if nd < 0.6:
            col = mix(col, (0.12, 0.07, 0.06), cover(nd, 0.6))
            z += 0.6
        return d, z, col, 0.2

    def ring(x, y):
        r = math.hypot(x - cx, y - cy)
        d = abs(r - 54.0) - 5.0
        e = 5.0 - abs(r - 54.0)
        z = 2.4 * clamp(e / 2.0) ** 0.7
        a = math.atan2(y - cy, x - cx)
        # studs round it and a turquoise bead at the top and bottom
        k = (a / TAU * 16) % 1.0
        sd = math.hypot(min(k, 1 - k) * TAU / 16 * r, r - 54.0) - 1.6
        col = mix(BRASS, BRASS_LIGHT, 0.15)
        if sd < 0:
            z += 1.0 * math.sqrt(max(0.0, 1 - ((sd + 1.6) / 1.6) ** 2))
            col = mix(BRASS, BRASS_LIGHT, 0.4)
        for by in (cy - 54.0, cy + 54.0):
            bd = math.hypot(x - cx, y - by)
            if bd < 4.2:
                return bead(x, y, cx, by, 4.2)
        if abs(r - 54.0) > 3.6:
            col = BRASS_DEEP
        return d, z, col, 0.9

    img = layered(s, s, [
        (disc, dict(gain=0.8, spec=0.1, gloss=12), None),
        (wheel_, dict(gain=1.0, spec=0.4, gloss=20), (0.8, 1.2, 1.0, 0.55)),
        (fox, dict(gain=0.9, spec=0.15, gloss=14), (1.2, 1.8, 1.5, 0.6)),
        (ring, dict(gain=1.0, spec=0.7, gloss=28), (1.0, 1.5, 1.2, 0.6)),
    ])
    return img.save("crest.png")


def glow():
    s = 128
    img = white(s, s)
    return field(img, lambda x, y: math.exp(-(math.hypot(x - 64, y - 64) / 24.0) ** 2)
                 * (1 - smoothstep(46.0, 60.0, math.hypot(x - 64, y - 64)))).save("glow.png")


# --- The feather (caravan.png, lantern_glow.png, buzzard.png, moon.png) -------------------------------------------------
# caravan.png 128: at the foot of the feather a small caravan, the engine's own wagon, wheels and alpaca drawn small
# (CARAVAN_W wide), on a dune line at dusk; its lantern at CARAVAN_LAMP. lantern_glow.png the lantern's light alone on the
# same canvas (white, for ADD). buzzard.png 128: a buzzard gliding high, wings spread, facing left. moon.png 128: a thin
# crescent moon and a few small stars (white, for ADD).

CARAVAN_W = 82.0
CARAVAN_X, CARAVAN_GROUND = 4.0, 110.0
_CK = CARAVAN_W / WAGON_W
CARAVAN_TOP = CARAVAN_GROUND - GROUND * WAGON_H * _CK
CARAVAN_LAMP = (CARAVAN_X + LAMP[0] * CARAVAN_W, CARAVAN_TOP + LAMP[1] * WAGON_H * _CK)


def caravan():
    s = 128
    img = Image(s, s)
    dn = Noise(62201, 8, 4)

    # the dune: a soft crest lit along its top from the left, darker into the dusk below, its ends soft
    def dune(x):
        top = CARAVAN_GROUND - 1.0 - 6.0 * math.exp(-((x - 40.0) / 34.0) ** 2) + 3.0 * math.exp(-((x - 108.0) / 16.0) ** 2) \
            + 0.8 * dn.fbm(x / 10.0, 0.5, 2)
        return top

    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            t = dune(X)
            if Y < t - 1.0:
                continue
            cv = clamp(Y - t + 0.5)
            depth = clamp((Y - t) / 18.0)
            col = mix((0.78, 0.50, 0.30), (0.20, 0.11, 0.12), depth ** 0.6)
            col = mix(col, (0.96, 0.70, 0.42), 0.6 * math.exp(-((Y - t) / 1.4) ** 2) * clamp(1.2 - X / 110.0))
            fade = smoothstep(0.0, 10.0, X) * (1 - smoothstep(116.0, 127.0, X)) * (1 - smoothstep(118.0, 127.5, Y))
            img.over(y * s + x, col, cv * fade)
    k = _CK
    paste_scaled(img, wagon_img(), CARAVAN_X, CARAVAN_TOP, k)
    w = wheel_img()
    wr = WHEEL_RADIUS * WAGON_H * k
    ws = wr / (WHEEL_RIM * 128)
    for hx, hy in HUBS:
        cx, cy = CARAVAN_X + hx * CARAVAN_W, CARAVAN_TOP + hy * WAGON_H * k
        paste_scaled(img, w, cx - 64 * ws, cy - 64 * ws, ws)
    al = alpaca_img()
    asz = CARAVAN_W * 70.0 / 200.0
    hx, hy = CARAVAN_X + HITCH[0] * CARAVAN_W, CARAVAN_TOP + HITCH[1] * WAGON_H * k
    paste_scaled(img, al, hx - HARNESS[0] * asz, hy - HARNESS[1] * asz, asz / AL, crop=(128, 0, 128, 128))
    return img.save("caravan.png")


def lantern_glow():
    img = white(128, 128)
    lx, ly = CARAVAN_LAMP

    def fn(x, y):
        d = math.hypot(x - lx, y - ly)
        return clamp(math.exp(-(d / 2.2) ** 2) + 0.45 * math.exp(-(d / 7.0) ** 2) + 0.12 * math.exp(-(d / 16.0) ** 2)) \
            * (1 - smoothstep(30.0, 40.0, d))

    return field(img, fn).save("lantern_glow.png")


def buzzard():
    """Seen from below as it soars: wings spread in a shallow V, fingered primaries, dark coverts over pale flight
    feathers, a fanned tail, a small bare reddish head."""
    s = 128

    def mid_y(a):
        # the line between the wing's dark coverts and its pale flight feathers, by distance out from the body
        return lerp(62.0, 57.0, clamp((a - 5.0) / 23.0)) if a < 28.0 else lerp(57.0, 51.0, clamp((a - 28.0) / 22.0))

    def sample(x, y):
        body = sd_ellipse(x, y, 64.0, 61.0, 6.4, 12.5)
        head = math.hypot(x - 64.0, y - 46.0) - 4.4
        tail = sd_poly(x, y, [(58.5, 70.0), (69.5, 70.0), (74.0, 84.0), (54.0, 84.0)])
        d = smin(smin(body, head, 2.5), tail, 2.5)
        wing = 99.0
        a = abs(x - 64.0)
        for sgn in (-1, 1):
            w_ = sd_poly(x, y, [(64.0 + sgn * 4.0, 55.0), (64.0 + sgn * 28.0, 49.5), (64.0 + sgn * 47.0, 45.0),
                                (64.0 + sgn * 49.0, 55.0), (64.0 + sgn * 27.0, 65.0), (64.0 + sgn * 4.0, 69.0)])
            # a scalloped trailing edge
            if y > mid_y(a) and a > 6.0:
                w_ += 0.9 * abs(math.sin(a / 1.9))
            for f in range(5):
                bx = 64.0 + sgn * (45.0 + f * 0.9)
                by = 46.0 + f * 2.2
                w_ = min(w_, sd_taper(x, y, bx, by, bx + sgn * (9.0 - abs(f - 2) * 0.8), by - 2.5 + f * 1.4, 1.5, 0.8)[0])
            wing = min(wing, w_)
        d = smin(d, wing, 1.5)
        z = 3.0 * clamp(-d / 4.0) ** 0.6
        col = (0.24, 0.16, 0.11)
        if wing < 0.5 and body > 0.0:
            # pale flight feathers, the fingers dark at their tips
            col = mix(col, (0.56, 0.50, 0.45), smoothstep(-1.0, 2.0, y - mid_y(a)) * smoothstep(6.0, 14.0, a))
            col = mix(col, (0.14, 0.10, 0.08), smoothstep(50.0, 56.0, a))
        if tail < 0.5 and body > 0.0:
            col = mix(col, (0.46, 0.40, 0.36), smoothstep(74.0, 82.0, y))
        if head < 0.5:
            col = mix((0.70, 0.36, 0.30), (0.88, 0.80, 0.62), smoothstep(46.0, 41.5, y))
        return d, z, col, 0.15

    return surf(s, s, sample, ss=2, gain=1.0, spec=0.15).save("buzzard.png")


MOON = (88.0, 34.0, 13.0)
STARS = [(30.0, 22.0, 1.0), (56.0, 12.0, 0.7), (112.0, 62.0, 0.8), (18.0, 58.0, 0.6), (64.0, 44.0, 0.5),
         (104.0, 12.0, 0.55)]


def moon():
    img = white(128, 128)
    mx_, my_, mr = MOON

    def fn(x, y):
        d1 = math.hypot(x - mx_, y - my_) - mr
        d2 = math.hypot(x - (mx_ + 5.5), y - (my_ - 3.5)) - mr * 0.92
        cres = max(d1, -d2)
        a = cover(cres, 1.0) * 0.95
        a += 0.18 * math.exp(-(max(d1, 0.0) / 9.0) ** 2) * (1 - cover(-d1 - 2, 1.0) * 0.5)
        for sx, sy, k in STARS:
            dd = math.hypot(x - sx, y - sy)
            st = math.exp(-(abs(x - sx) * abs(y - sy)) / 1.0) * math.exp(-(dd / (4.5 * k)) ** 2)
            a += k * (0.9 * math.exp(-(dd / 1.1) ** 2) + 0.6 * st)
        return clamp(a) * (1 - smoothstep(58.0, 63.0, math.hypot(x - 64, y - 64)) * 0.0)

    return field(img, fn).save("moon.png")


# --- Small lights and bits (mote.png, glint.png, flake.png, ember.png, grain.png, streak.png) ---------------------------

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
    """32: a fleck of lantern light: a bright point and a soft halo, a faint four-point twinkle."""
    return star(32, 6.0, 1.4, (0.3, 4.0), rays=0.5, diag=0.0, cut=14.0).save("ember.png")


def flake():
    """32: a speck of dust: a small irregular soft blot, brighter at its top left (white, for tinting)."""
    img = white(32, 32)
    n = Noise(62301, 8, 8)

    def fn(x, y):
        X, Y = x - 16.0, y - 16.0
        r = math.hypot(X, Y)
        a = math.atan2(Y, X)
        edge = 5.0 + 1.6 * n.at(a / TAU * 8 % 8, 1.5) + 0.8 * math.sin(3 * a + 0.7)
        return clamp(cover(r - edge, 1.6) * (0.7 + 0.3 * clamp(-(X + Y) / 8.0 + 0.5))
                     + 0.1 * math.exp(-(r / 8.0) ** 2)) * (1 - smoothstep(12.5, 15.5, r))

    return field(img, fn).save("flake.png")


def grain():
    """32, its own colour: a few grains of sand, a larger one and two small, rounded and lit from the top left."""
    def sample(x, y):
        best = NONE
        for cx, cy, rx, ry, ang, c in ((15.0, 16.0, 6.0, 4.6, 25.0, SAND), (23.0, 11.0, 2.6, 2.2, 0.0, DUNE),
                                       (9.5, 22.5, 2.2, 1.8, 40.0, mix(SAND, CREAM, 0.4))):
            d = sd_ell_rot(x, y, cx, cy, rx, ry, ang)
            if d < best[0]:
                best = (d, 2.4 * clamp(-d / 2.0) ** 0.6, c, 0.4)
        return best

    return surf(32, 32, sample, ss=4, gain=1.0, spec=0.4).save("grain.png")


def streak():
    """128 x 16: a streak of blowing sand, its head at the right end, thin and soft, fading toward its tail (white)."""
    w, h = 128, 16
    img = white(w, h)

    def fn(x, y):
        t = x / w
        thick = 0.6 + 1.4 * t
        d = abs(y - 8.0)
        a = (cover(d - thick * 0.5, 0.8) * 0.7 + 0.3 * math.exp(-(d / (thick * 1.6)) ** 2))
        return clamp(a) * smoothstep(0.0, 0.8, t) ** 1.5 * (1 - smoothstep(0.9, 1.0, t))

    return field(img, fn).save("streak.png")


# --- The canopy and the storm (roll.png, pole.png, pole_cap.png, cord.png, dust.png, storm.png) -------------------------
# roll.png 256 x 32: the rolled canopy's leading edge, a bolt of patched canvas seen side on, lit from the top left,
# seamless left to right, fully opaque in its middle (y 6 to 26), its top and bottom soft and round in its alpha, two
# cord ties round it every 256. pole.png 16 x 256: a sun-bleached wooden tent pole (x 2 to 14), cord wound round it every
# 128, seamless top to bottom. pole_cap.png 32: its brass finial, standing on the bottom middle. cord.png 64 x 8: a taut
# twisted rope (y 2 to 6), seamless left to right. dust.png 128: a soft irregular puff of dust (white). storm.png 256:
# seamless blowing-sand haze (white): long wind-combed streaks and drifting density.

ROLL_PATCHES = [(0.0, faded(SAFFRON, 0.3)), (40.0, CANVAS), (78.0, faded(INDIGO, 0.3)), (120.0, mix(CANVAS, SAND, 0.5)),
                (150.0, faded(RUST, 0.3)), (196.0, faded(TEAL, 0.3)), (230.0, CANVAS)]


def roll():
    w, h = 256, 32
    img = Image(w, h)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            v = (Y - 16.0) / 13.0
            cov = clamp((1.0 - abs(v)) * 6.0) if abs(v) < 1.0 else 0.0
            if cov <= 0:
                continue
            col = ROLL_PATCHES[-1][1]
            for sx, c in ROLL_PATCHES:
                if X >= sx:
                    col = c
            seam = min(_pd(X, p[0]) for p in ROLL_PATCHES)
            # the layers of the roll show as soft lines spiralling round it
            spiral = 0.5 + 0.5 * math.sin(TAU * (X / 64.0 + v * 1.5))
            nz = math.sqrt(max(0.0, 1 - v * v))
            lit = 0.55 + 0.55 * (-v * 0.75 + nz * 0.55) - 0.08 * (1 - spiral) - 0.25 * math.exp(-(seam / 1.0) ** 2)
            col = scale3(col, clamp(lit, 0.2, 1.25))
            if abs(seam - 2.8) < 0.7 and (Y % 4.0) < 2.2:
                col = mix(col, CREAM, 0.7)
            # two cord ties
            tie = min(_pd(X, 64.0), _pd(X, 192.0))
            if tie < 2.4:
                tc = mix(mix(CANVAS, DUNE, 0.5), RUST, 0.25)
                col = scale3(tc, clamp(0.6 + 0.6 * (-v * 0.75 + nz * 0.55) + 0.15 * math.sin(Y * 2.4), 0.25, 1.3))
            col = scale3(col, 0.97 + 0.03 * GRAIN.fbm(X / 2.0, Y / 2.0, 2))
            img.over(y * w + x, col, cov)
    return img.save("roll.png")


def pole():
    w, h = 16, 256

    def sample(x, y):
        y %= 256.0
        d = max(2.0 - x, x - 14.0)
        z, col = pole_wood(x, y, 2.0, 14.0, 71)
        wrap = min(_pd(y, 40.0), _pd(y, 168.0))
        if wrap < 9.0:
            sgn = 1 if int((y + 4.0) // 3.0) % 2 else -1
            stripe = abs(((y + (x - 8.0) * 0.5 * sgn) % 3.0) - 1.5)
            col = mix(mix(CANVAS, DUNE, 0.45), RUST, 0.2)
            z += 1.2 - 0.5 * stripe
            d -= 0.8 * clamp((9.0 - wrap) / 1.0)
        return d, z, col, 0.25

    img = layered(w, h, [(sample, dict(gain=1.0, spec=0.3, gloss=20), None)], wrap_y=True)
    return img.save("pole.png")


def pole_cap():
    s = 32

    def sample(x, y):
        collar = sd_box(x, y, 16.0, 28.5, 6.5, 3.5, 1.0)
        neck = sd_box(x, y, 16.0, 23.0, 3.0, 2.5, 0.6)
        ball = math.hypot(x - 16.0, y - 15.0) - 6.2
        tip = sd_poly(x, y, [(13.5, 10.0), (18.5, 10.0), (16.0, 2.0)])
        d = min(collar, smin(neck, ball, 1.5), smin(ball, tip, 1.2))
        z = 3.0 * clamp(-d / 3.0) ** 0.6
        if ball < 0:
            z = 5.0 * math.sqrt(max(0.0, 1 - ((x - 16.0) ** 2 + (y - 15.0) ** 2) / 6.2 ** 2)) + 1.0
        col = mix(BRASS, BRASS_LIGHT, 0.15)
        if collar < 0 and abs(y - 28.5) < 1.0:
            col = BRASS_DEEP
        # a turquoise bead set in the ball
        bd = math.hypot(x - 16.0, y - 15.5) - 2.2
        if bd < 0.5:
            col = mix(col, TEAL, cover(bd, 0.6))
            z += 0.6
        return d, z, col, 1.0

    return surf(s, s, sample, ss=4, gain=1.0, spec=0.7, gloss=28).save("pole_cap.png")


def cord():
    w, h = 64, 8
    img = Image(w, h)
    for y in range(h):
        for x in range(w):
            acc_a, acc_c = 0.0, [0.0, 0.0, 0.0]
            for j in range(4):
                for i in range(4):
                    X, Y = x + (i + 0.5) / 4, y + (j + 0.5) / 4
                    v = (Y - 4.0) / 1.9
                    if abs(v) >= 1.0:
                        continue
                    # twisted strands: diagonal ridges, repeating every 8 across
                    strand = 0.5 + 0.5 * math.cos(TAU * (X / 8.0 + v * 0.45))
                    lit = 0.5 + 0.45 * (-v) + 0.25 * strand
                    c = scale3(mix(mix(CANVAS, DUNE, 0.4), RUST, 0.15), clamp(lit, 0.25, 1.3))
                    acc_a += 1
                    for k in range(3):
                        acc_c[k] += c[k]
            if acc_a:
                img.over(y * w + x, tuple(c / acc_a for c in acc_c), acc_a / 16)
    return img.save("cord.png")


def dust():
    s = 128
    img = white(s, s)
    n1, n2 = Noise(62401, 16, 16), Noise(62402, 32, 32)
    # lobes of an irregular puff, off centre, of different sizes
    lobes = [(58.0, 66.0, 30.0, 0.8), (78.0, 56.0, 22.0, 0.65), (42.0, 50.0, 17.0, 0.5), (86.0, 78.0, 16.0, 0.45),
             (64.0, 86.0, 18.0, 0.4), (36.0, 76.0, 14.0, 0.35)]

    def fn(x, y):
        wx = x + 6.0 * n1.fbm(x / 16.0, y / 16.0, 2)
        wy = y + 6.0 * n1.fbm(x / 16.0 + 5.0, y / 16.0 + 3.0, 2)
        a = 0.0
        for cx, cy, r, k in lobes:
            a += k * math.exp(-((wx - cx) ** 2 + (wy - cy) ** 2) / (r * r))
        a *= 0.88 + 0.16 * n2.fbm(x / 12.0, y / 12.0, 2)
        return clamp(a * 0.9) * (1 - smoothstep(52.0, 62.0, math.hypot(x - 64, y - 64)))

    return field(img, fn).save("dust.png")


def storm():
    s = 256
    img = white(s, s)
    lines = Noise(62501, 4, 32)
    fine = Noise(62504, 4, 64)
    bend = Noise(62505, 4, 4)
    along = Noise(62503, 4, 16)
    drift = Noise(62502, 2, 2)

    def fn(x, y):
        # long soft streaks combed left to right: noise across the wind only, the rows bent a little by a slow, irregular
        # sway, each streak waxing and waning slowly along its length; a broad, gentle drift of density (every noise
        # repeats over 256 both ways, so it tiles)
        yb = y + 5.0 * bend.fbm(x / 64.0, y / 64.0, 2)
        st = 0.5 + 0.5 * lines.fbm(0.5, yb / 8.0, 2)
        fn_ = 0.5 + 0.5 * fine.fbm(0.5, yb / 4.0, 1)
        mod = 0.5 + 0.5 * along.fbm(x / 64.0, yb / 16.0, 1)
        dn = 0.5 + 0.5 * drift.fbm(x / 128.0, y / 128.0, 1)
        v = (0.6 * st + 0.1 * fn_) * (0.65 + 0.35 * mod) + 0.3 * dn
        return 0.25 + 0.45 * smoothstep(0.15, 0.85, v)

    return field(img, fn).save("storm.png")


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


def tab_outer(x, y):
    # rounded at the end that sticks out (the left), square where it meets the bag
    return sd_box(x, y, 66.0, 16.0, 65.0, 15.0, 0.0) if x > 12.0 else sd_box(x, y, 66.0, 16.0, 65.0, 15.0, 9.0)


def stitch_line(x, y, outer, inset, period=5.0):
    """Coverage of a running stitch following a shape inset into it."""
    d = outer(x, y)
    if abs(d + inset) < 0.9 and ((x + y) % period) < period * 0.52:
        return cover(abs(d + inset) - 0.45, 0.5)
    return 0.0


def tabs():
    hn = Noise(62601, 32, 8)

    def canvas_(x, y):
        v = hn.fbm(x / 8, y / 4, 2)
        col = mix((0.17, 0.12, 0.19), (0.22, 0.16, 0.23), clamp(0.5 + 0.4 * v - 0.3 * (y - 16) / 16))
        st = stitch_line(x, y, tab_outer, 3.4)
        col = mix(col, mix(CANVAS, DUNE, 0.3), 0.75 * st)
        return col, 0.15 * v + 0.3 * st

    img = plate_img(128, 32, tab_outer, canvas_, rim=lambda x, y: mix(CANVAS, DUNE, 0.45), rim_w=1.3, spec=0.2)
    img.save("tab.png")

    def saffron_(x, y):
        v = hn.fbm(x / 8, y / 4 + 5, 2)
        col = scale3((0.66, 0.38, 0.12), 1.0 + 0.05 * v - 0.12 * (y - 16) / 16)
        st = stitch_line(x, y, tab_outer, 3.4)
        col = mix(col, CREAM, 0.7 * st)
        line_ = abs(y - 27.0) - 0.8
        if line_ < 0.6 and x > 12.0:
            col = mix(col, mix(BRASS, BRASS_LIGHT, 0.4), cover(line_, 0.6))
        return col, 0.15 * v + 0.3 * st

    sel = plate_img(128, 32, tab_outer, saffron_, bevel=2.6, rim=lambda x, y: mix(BRASS, BRASS_LIGHT, 0.3), rim_w=1.5,
                    spec=0.35)
    # a turquoise bead in brass at its tip
    cast(sel, surf(128, 32, lambda x, y: bead(x, y, 14.0, 16.0, 3.0), ss=2, gain=1.0, spec=0.8, gloss=34),
         (0.6, 0.9), 0.6, 0.5, clip=True)
    return sel.save("tab_selected.png")


def button_outer(x, y):
    return sd_box(x, y, 64.0, 16.0, 63.5, 15.5, 5.0)


def buttons():
    for name, col, rim in (("button.png", (0.60, 0.42, 0.16), mix(BRASS, BRASS_LIGHT, 0.4)),
                           ("button_plain.png", (0.19, 0.14, 0.20), mix(CANVAS, DUNE, 0.4)),
                           ("button_danger.png", (0.56, 0.18, 0.11), mix(BRASS, BRASS_LIGHT, 0.2))):
        def colfn(x, y, col=col):
            c = scale3(col, 1.0 - 0.14 * (y - 16) / 16)
            # a running stitch along the top and bottom (the same in every column of the middle)
            if abs(y - 5.0) < 0.6 or abs(y - 27.0) < 0.6:
                c = mix(c, CREAM, 0.35)
            return c, 0.0

        img = plate_img(128, 32, button_outer, colfn, bevel=2.6, rim=lambda x, y, rim=rim: rim, rim_w=1.4, spec=0.35)
        img.save(name)


def line():
    w, h = 64, 16
    img = white(w, h)

    def fn(x, y):
        d = abs(y - 8.0)
        a = cover(d - 0.6, 0.6) + 0.3 * math.exp(-(d / 2.0) ** 2)
        for c in (16.0, 48.0):
            # a small four-point star on the line
            X, Y = x - c, y - 8.0
            st = math.exp(-(abs(X) * abs(Y)) / 0.8) * math.exp(-(math.hypot(X, Y) / 3.6) ** 2)
            a += 0.9 * st + 0.5 * math.exp(-(math.hypot(X, Y) / 1.2) ** 2)
        return clamp(a)

    return field(img, fn).save("line.png")


def edge():
    w, h = 64, 16
    img = white(w, h)
    n1, n2 = Noise(62701, 16, 4), Noise(62702, 32, 8)

    def fn(x, y):
        depth = 5.0 + 3.0 * n1.fbm(x / 4, 0.5, 2)
        a = clamp(1 - y / depth) ** 1.4 * (0.85 + 0.15 * n2.fbm(x / 2, y / 2, 2))
        a += 0.25 * math.exp(-(y / (depth * 1.4)) ** 2)
        return clamp(a) * (1 - smoothstep(10.0, 15.5, y))

    return field(img, fn).save("edge.png")


# --- Checks ---------------------------------------------------------------------------------------------------------

FILES = {"body.png": (256, 256), "frame.png": (64, 256), "frame_outer.png": (64, 256), "top.png": (256, 64),
         "grommets.png": (256, 64), "base.png": (256, 32), "corner_tl.png": (64, 64), "corner_tr.png": (64, 64),
         "corner_bl.png": (64, 64), "corner_br.png": (64, 64), "crest.png": (128, 128), "glow.png": (128, 128),
         "caravan.png": (128, 128), "lantern_glow.png": (128, 128), "buzzard.png": (128, 128), "moon.png": (128, 128),
         "mote.png": (32, 32), "glint.png": (32, 32), "ember.png": (32, 32), "flake.png": (32, 32), "grain.png": (32, 32),
         "streak.png": (128, 16), "tab.png": (128, 32), "tab_selected.png": (128, 32), "button.png": (128, 32),
         "button_plain.png": (128, 32), "button_danger.png": (128, 32), "edge.png": (64, 16), "line.png": (64, 16),
         "wagon.png": (512, 256), "wheel.png": (128, 128), "alpaca.png": (512, 128), "roll.png": (256, 32),
         "pole.png": (16, 256), "pole_cap.png": (32, 32), "cord.png": (64, 8), "dust.png": (128, 128),
         "storm.png": (256, 256), "tail.png": (1024, 256)}

WHITE = ["grommets.png", "glow.png", "lantern_glow.png", "moon.png", "mote.png", "glint.png", "ember.png", "flake.png",
         "streak.png", "edge.png", "line.png", "dust.png", "storm.png"]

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


def opaque_near(px, w, x0, cx, cy, radius, least=200):
    """The nearest pixel at least `least` opaque to (cx, cy) in a frame starting at column x0, within radius."""
    best = 99.0
    for y in range(max(0, int(cy - radius)), int(cy + radius) + 1):
        for x in range(max(0, int(cx - radius)), int(cx + radius) + 1):
            if 0 <= y < len(px) // w and px[y * w + x0 + x][3] >= least:
                best = min(best, math.hypot(x + 0.5 - cx, y + 0.5 - cy))
    return best


def check_engine():
    """The engine's canvas geometry: the wagon's ground, hubs, roof, lamp and hitch; the wheel's rim; the alpaca's
    hooves and harness in every frame; the tail's root and tip in every frame; the canopy pieces' tiling and opacity."""
    ok = True
    # the wagon: drawn down to its ground line and no further; its roof's top at ROOF; the lantern's flame lit at LAMP;
    # the hitch ring at HITCH; nothing drawn where the wheels' rims turn below the box (the wheels are the engine's)
    w, h, px = read_rgba("wagon.png")
    low = max(y for y in range(h) for x in range(0, w, 2) if px[y * w + x][3] > 128)
    ok &= report("wagon.png lowest drawn row %d, ground line %.1f" % (low, GROUND * h), low <= GROUND * h)
    rx = int(ROOF[0] * w)
    top_ = min(y for y in range(h) if px[y * w + rx][3] > 128)
    ok &= report("wagon.png roof's top middle at row %d (ROOF %.1f)" % (top_, ROOF[1] * h), abs(top_ - ROOF[1] * h) <= 2.5)
    lx, ly = int(LAMP[0] * w), int(LAMP[1] * h)
    p = px[ly * w + lx]
    ok &= report("wagon.png lantern's flame lit at LAMP (%d, %d): colour %s" % (lx, ly, p[:3]),
                 p[3] == 255 and p[0] > 230 and p[1] > 190)
    near = opaque_near(px, w, 0, HITCH[0] * w, HITCH[1] * h, 6)
    ok &= report("wagon.png hitch ring within %.1f of HITCH (%.1f, %.1f)" % (near, HITCH[0] * w, HITCH[1] * h), near <= 4.0)
    for hx, hy in HUBS:
        cx, cy = hx * w, hy * h
        r = WHEEL_RADIUS * h
        # the rim's lower half is clear (the wheel is drawn apart from the wagon)
        drawn = sum(1 for k in range(24) for (x, y) in [(cx + r * math.cos(math.pi * (k + 0.5) / 24),
                                                         cy + r * math.sin(math.pi * (k + 0.5) / 24))]
                    if px[int(y) * w + int(x)][3] > 128)
        ok &= report("wagon.png clear round the wheel's lower rim at (%.0f, %.0f): %d of 24 points drawn" % (cx, cy, drawn),
                     drawn == 0)
    ok &= check_edges("wagon.png", ("bottom",))
    # the wheel: its rim at radius WHEEL_RIM, transparent outside
    w, h, px = read_rgba("wheel.png")
    hi = 0.0
    for y in range(h):
        for x in range(w):
            if px[y * w + x][3] > 128:
                hi = max(hi, math.hypot(x + 0.5 - w / 2, y + 0.5 - h / 2) / w)
    ok &= report("wheel.png rim at radius %.3f of the canvas (WHEEL_RIM %.2f)" % (hi, WHEEL_RIM), abs(hi - WHEEL_RIM) < 0.01)
    ok &= check_edges("wheel.png")
    # the alpaca: in every frame hooves on y HOOVES, the harness ring at HARNESS; its legs differ from frame to frame
    w, h, px = read_rgba("alpaca.png")
    sigs = []
    for f in range(4):
        x0 = f * AL
        low = max(y for y in range(h) for x in range(x0, x0 + AL) if px[y * w + x][3] > 128)
        near = opaque_near(px, w, x0, HARNESS[0] * AL, HARNESS[1] * AL, 6)
        ok &= report("alpaca.png frame %d hooves to row %d (HOOVES %.1f), harness ring within %.1f of (%.1f, %.1f)" % (
            f + 1, low, HOOVES * AL, near, HARNESS[0] * AL, HARNESS[1] * AL),
            abs(low - HOOVES * AL) <= 2.0 and near <= 3.0)
        sigs.append(tuple(px[y * w + x0 + x][3] > 128 for y in range(96, 124, 3) for x in range(10, 110, 3)))
    ok &= report("alpaca.png its four frames' legs all different", len(set(sigs)) == 4)
    ok &= check_edges("alpaca.png", (), 10, 4)
    # the tail: rooted at ROOT in every frame, its tip (its last drawn cream pixels) to the right of and above the root
    w, h, px = read_rgba("tail.png")
    for f in range(4):
        x0 = f * TS
        near = opaque_near(px, w, x0, ROOT[0] * TS, ROOT[1] * TS, 8)
        cream = [(x, y) for y in range(h) for x in range(TS) if px[y * w + x0 + x][3] > 200
                 and px[y * w + x0 + x][2] > 175 and px[y * w + x0 + x][0] > 230]
        mx_ = sum(c[0] for c in cream) / max(1, len(cream))
        my_ = sum(c[1] for c in cream) / max(1, len(cream))
        ok &= report("tail.png frame %d root within %.1f of (%.1f, %.1f), its cream tip at (%.0f, %.0f)" % (
            f + 1, near, ROOT[0] * TS, ROOT[1] * TS, mx_, my_),
            near <= 3.0 and len(cream) > 50 and mx_ > ROOT[0] * TS + 60 and my_ < ROOT[1] * TS - 40)
    ok &= check_edges("tail.png", (), 10, 4)
    # the canopy pieces: seamless where they tile; the roll opaque in its middle and soft at its top and bottom
    for name, across in (("roll.png", True), ("pole.png", False), ("cord.png", True), ("storm.png", True),
                         ("storm.png", False)):
        ok &= check_seam(name, across)
    w, h, px = read_rgba("roll.png")
    mid = min(px[y * w + x][3] for y in range(7, 25) for x in range(w))
    rim = max(max(px[x][3], px[(h - 1) * w + x][3]) for x in range(w))
    ok &= report("roll.png opaque in its middle (least alpha %d), soft at its top and bottom (most %d)" % (mid, rim),
                 mid == 255 and rim < 64)
    w, h, px = read_rgba("pole.png")
    mid = min(px[y * w + 8][3] for y in range(h))
    ok &= report("pole.png opaque down its middle (least alpha %d)" % mid, mid == 255)
    ok &= check_edges("pole.png", ("top", "bottom"))
    ok &= check_edges("cord.png", ("left", "right"))
    w, h, px = read_rgba("pole_cap.png")
    ok &= report("pole_cap.png stands on its bottom middle (alpha %d)" % px[(h - 1) * w + w // 2][3],
                 px[(h - 1) * w + w // 2][3] > 200)
    ok &= check_edges("pole_cap.png", ("bottom",))
    # the dust: a puff, not a round blob: its outline's radius varies round it
    w, h, px = read_rgba("dust.png")
    radii = []
    for k in range(16):
        a = TAU * k / 16
        r = 0
        while r < 63 and px[int(64 + r * math.sin(a)) * w + int(64 + r * math.cos(a))][3] > 60:
            r += 1
        radii.append(r)
    ok &= report("dust.png irregular: radius round it %d to %d" % (min(radii), max(radii)), max(radii) - min(radii) >= 6)
    ok &= check_edges("dust.png")
    ok &= check_edges("streak.png")
    return ok


def check():
    ok = check_files()
    for name, ways in (("body.png", (True, False)), ("frame.png", (False,)), ("frame_outer.png", (False,)),
                       ("top.png", (True,)), ("grommets.png", (True,)), ("base.png", (True,)), ("line.png", (True,)),
                       ("edge.png", (True,))):
        for across in ways:
            ok &= check_seam(name, across)
    for name in ("crest.png", "glow.png", "mote.png", "glint.png", "ember.png", "flake.png", "grain.png", "caravan.png",
                 "lantern_glow.png", "buzzard.png", "moon.png"):
        ok &= check_edges(name)
    for name, sides in (("top.png", ("left", "right")), ("grommets.png", ("left", "right")),
                        ("base.png", ("left", "right")), ("frame.png", ("top", "bottom")),
                        ("frame_outer.png", ("top", "bottom")), ("line.png", ("left", "right")),
                        ("edge.png", ("left", "right", "top")),
                        # the corners' timbers run on past the file's edges toward the body (into the side and top pieces)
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


MAKERS = [wagon, wheel, alpaca, tail, caravan, body, frame, top, grommets, base, corners, crest, glow, lantern_glow,
          buzzard, moon, mote, glint, ember, flake, grain, streak, roll, pole, pole_cap, cord, dust, storm, tabs, buttons,
          line, edge]


def _run(name):
    for make in MAKERS:
        if make.__name__ == name:
            print("--", name)
            make()


def main():
    os.makedirs(OUT, exist_ok=True)
    only = set(sys.argv[1:])
    names = [m.__name__ for m in MAKERS if not only or m.__name__ in only]
    # each maker draws its own files from its own seeded sources, so they run side by side (byte-identical either way)
    import multiprocessing
    with multiprocessing.Pool(min(len(names), os.cpu_count() or 1)) as pool:
        pool.map(_run, names, chunksize=1)
    if not only:
        if not check():
            sys.exit("checks failed")
        print("checks passed")


if __name__ == "__main__":
    main()
