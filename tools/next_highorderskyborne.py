#!/usr/bin/env python3
# Makes the Races - High Order Skyborne theme's art (a BetterBags Next theme, themes/next/HighOrderSkyborne.lua): a
# magister's sky-hall, formal and luminous. Polished ivory marble between gold rails, round gold medallions of cerulean
# enamel bearing the Skyborne wind sigil (the curl sweeping into an S-shaped gust, traced as the classic theme's
# generator traced it, tools/classic_races/HighOrderSkyborne.py), small gold wings along the bands, winged violet
# pylon crystals; a deep twilight-indigo body with a faint ley-line lattice; the crest (a cerulean shield with the gold
# sigil in a marble-and-gold border, ranks of gold and ivory feathers as wings, a glowing violet pylon crystal in a gold
# cradle); for the feather a slender marble anchor pylon with its crystal, faint ley lines and drifting clouds; marble
# and gold tabs and buttons. And the Zephyr engine's art (themes/next/Zephyr.lua): the frame as a 9-slice source, the
# body, a cloud bank, the sigil medallion alone, a lock ring, a ceremonial wing, a column of light, a wind streak, the
# crest, a crystal glint, a soft glow, a mote and a small shed feather. Every shape is this addon's own drawing in the
# race's spirit; no game file is copied. Strict bilateral symmetry wherever a piece is symmetric; lit from the top left
# (the cloud bank and the wing mostly from above, as the engine turns them over for the right side), supersampled;
# every random source is seeded, so runs are byte-identical. Standard library only; the shared helpers (PNG, noise,
# shading, checks) are tools/next_artdeco.py's, copied.
#
# The Skyborne family's shared drawing (a future Next Windshaper reuses these makers with its own palette): clouds are
# soft layered billows lit from above (cloud_bank), feathers are long tapering vanes with a central quill and fine
# barbs (feather_at), the wind sigil is SIGIL's two tapered strokes, the frame is a 9-slice of Slice 24 drawn 16 out and
# 8 in with a round medallion in each corner slice.
#
# The frame's geometry, in theme units (one pixel of window.png a unit): window.png (256 x 256) is a 9-slice source,
# Slice 24 on every side, its centre (24..232) clear, drawn round the body grown 16 on every side, so each band lies 16
# out of the body and 8 in. From the band's outer edge (o): a soft shadow (0..2), the outer gold rail (2..4.5), ivory
# marble (4.5..11.5), the inner gold rail (11.5..14), a dark groove (14..14.6), a violet enamel line (14.6..16, the
# body's edge at 16); inside the body the frame's cast shadow and a gold hairline (19.6..20.4). Each corner slice is
# rounded (radius 12) and holds a medallion: its disc 21 across (radius 10.5) centred 12 in from both outer edges, so
# 4 out of the body's corner on both axes. sigil.png (128) is the same medallion alone, its disc 96 across, centred:
# drawn 28 x 28 centred on a corner medallion (its top left 18 out on both axes) it coincides with it.
# crest.png (256 x 256) is drawn 96 x 96 units, its shield's point on its bottom row, centred; its crystal's middle 16
# units below its top.
# Run from the addon's root:
#   python tools/next_highorderskyborne.py                 (everything, then the checks)
#   python tools/next_highorderskyborne.py window crest    (only those)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "HighOrderSkyborne")

# The light: from the top, a little from the left, and in front (y down, as the files are).
LIGHT = (-0.30, -0.70, 0.65)
_ln = math.sqrt(sum(c * c for c in LIGHT))
LIGHT = tuple(c / _ln for c in LIGHT)
HALF = (LIGHT[0], LIGHT[1], LIGHT[2] + 1.0)
_hn = math.sqrt(sum(c * c for c in HALF))
HALF = tuple(c / _hn for c in HALF)
TAU = 2 * math.pi
SHADE = (0.0, 0.0, 0.0)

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



def best_of(*cands):
    b = cands[0]
    for c in cands[1:]:
        if c[0] < b[0]:
            b = c
    return b


NONE = (99.0, 0.0, (0.0, 0.0, 0.0), 0.0)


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


def _wrap(v):
    return v % 256.0


def _pd(a, b):
    """Distance between two coordinates on a 256 loop."""
    d = abs(a - b) % 256.0
    return min(d, 256.0 - d)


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


# --- Check helpers ---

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

def render(w, h, fn, ss=3):
    """An image from fn(x, y) -> (colour, alpha) or None (nothing), in the file's pixels, ss x ss samples a pixel."""
    img = Image(w, h)
    inv = 1.0 / (ss * ss)
    offs = [(i + 0.5) / ss for i in range(ss)]
    for y in range(h):
        for x in range(w):
            r = g = b = a = 0.0
            for oy in offs:
                for ox in offs:
                    s = fn(x + ox, y + oy)
                    if s is None:
                        continue
                    c, al = s
                    if al <= 0:
                        continue
                    r += c[0] * al
                    g += c[1] * al
                    b += c[2] * al
                    a += al
            if a > 0:
                i = y * w + x
                img.r[i], img.g[i], img.b[i], img.a[i] = r / a, g / a, b / a, a * inv
    return img


def light_field(w, h, fn, ss=2, col=(1.0, 1.0, 1.0)):
    """Light (white unless col): fn(x, y) -> alpha, averaged over ss x ss samples."""
    img = Image(w, h, (col[0], col[1], col[2], 0.0))
    offs = [(i + 0.5) / ss for i in range(ss)]
    for y in range(h):
        for x in range(w):
            a = sum(fn(x + ox, y + oy) for oy in offs for ox in offs) / (ss * ss)
            img.a[y * w + x] = clamp(a)
    return img


def sd_squircle(x, y, cx, cy, r, n=5.0):
    """A superellipse |x|^n + |y|^n = r^n (an app icon's rounded square): its distance, near enough for coverage."""
    px, py = abs(x - cx) / r, abs(y - cy) / r
    k = (px ** n + py ** n) ** (1.0 / n)
    return (k - 1.0) * r



# --- Palette (the theme's names: themes/next/HighOrderSkyborne.lua) ---------------------------------------------------

DUSK = (0.065, 0.06, 0.095)
MARBLE = (0.92, 0.90, 0.85)
MARBLE_SHADE = (0.77, 0.75, 0.71)
VEIN = (0.59, 0.57, 0.59)
GOLD = (0.81, 0.63, 0.28)
GOLD_PALE = (1.0, 0.90, 0.59)
GOLD_DEEP = (0.50, 0.36, 0.14)
VIOLET = (0.59, 0.27, 0.92)
VIOLET_PALE = (0.92, 0.80, 1.0)
VIOLET_DEEP = (0.13, 0.03, 0.28)
CERULEAN = (0.17, 0.44, 0.67)
CLOUD = (0.93, 0.94, 0.98)
CRIMSON = (0.55, 0.12, 0.16)
BLACK = (0.0, 0.0, 0.0)

GOLD_RAMP = ((0.0, (0.07, 0.04, 0.015)), (0.2, (0.26, 0.16, 0.05)), (0.38, GOLD_DEEP), (0.56, GOLD),
             (0.74, GOLD_PALE), (0.9, (1.0, 0.96, 0.84)), (1.0, (1.0, 1.0, 0.95)))
ENAMEL_RAMP = ((0.0, (0.01, 0.05, 0.11)), (0.35, (0.07, 0.24, 0.40)), (0.56, CERULEAN), (0.78, (0.40, 0.66, 0.86)),
               (1.0, (0.85, 0.94, 1.0)))
VIOLET_RAMP = ((0.0, (0.05, 0.01, 0.12)), (0.3, VIOLET_DEEP), (0.52, (0.36, 0.13, 0.66)), (0.68, VIOLET),
               (0.86, (0.80, 0.62, 1.0)), (1.0, (0.98, 0.94, 1.0)))
CRIMSON_RAMP = ((0.0, (0.08, 0.01, 0.02)), (0.35, (0.30, 0.05, 0.07)), (0.56, CRIMSON), (0.78, (0.80, 0.32, 0.32)),
                (1.0, (1.0, 0.78, 0.74)))

# The light from above, for art the engine turns over for the right side (the cloud bank, the wing).
LIGHT_TOP = (-0.10, -0.78, 0.62)
_lt = math.sqrt(sum(c * c for c in LIGHT_TOP))
LIGHT_TOP = tuple(c / _lt for c in LIGHT_TOP)


def ramp(keys, t):
    if t <= keys[0][0]:
        return keys[0][1]
    for i in range(1, len(keys)):
        if t <= keys[i][0]:
            a, b = keys[i - 1], keys[i]
            return mix(a[1], b[1], (t - a[0]) / (b[0] - a[0]))
    return keys[-1][1]


def bevel(t, w, b=1.4, top=0.0):
    """A bar's height across it: t from one side (0..w), chamfered b at each side, its top pillowed by top."""
    if t <= 0 or t >= w:
        return 0.0
    return b * min(1.0, t / b, (w - t) / b) + top * math.sin(math.pi * t / w)


def dome(t, w, h):
    """A rounded rail's height across it (t 0..w)."""
    u = (t - w / 2.0) / (w / 2.0)
    return h * math.sqrt(max(0.0, 1 - u * u))


# --- Painting: one sample a subpixel (distance, height, material, parameter, alpha), lit per material --------------------

def light_terms(nx, ny, nz, light=None):
    L = light or LIGHT
    H = HALF if light is None else _half(light)
    diff = nx * L[0] + ny * L[1] + nz * L[2]
    hv = max(0.0, nx * H[0] + ny * H[1] + nz * H[2])
    return diff, hv, L[2]


_HALVES = {}


def _half(L):
    if L not in _HALVES:
        h = (L[0], L[1], L[2] + 1.0)
        n = math.sqrt(sum(c * c for c in h))
        _HALVES[L] = tuple(c / n for c in h)
    return _HALVES[L]


def shade(mat, p, nx, ny, nz, light=None):
    diff, hv, lz = light_terms(nx, ny, nz, light)
    if mat == "gold":
        col = ramp(GOLD_RAMP, 0.56 + (diff - lz) * 1.35 + p)
        s = 0.45 * hv ** 34
        return (min(1, col[0] + s), min(1, col[1] + s), min(1, col[2] + s * 0.85))
    if mat == "enamel":
        col = ramp(ENAMEL_RAMP, 0.56 + (diff - lz) * 1.0 + p)
        s = 0.6 * hv ** 60
        return (min(1, col[0] + s), min(1, col[1] + s), min(1, col[2] + s))
    if mat == "crimson":
        col = ramp(CRIMSON_RAMP, 0.56 + (diff - lz) * 1.0 + p)
        s = 0.5 * hv ** 50
        return (min(1, col[0] + s), min(1, col[1] + s), min(1, col[2] + s))
    if mat == "violet":
        col = ramp(VIOLET_RAMP, 0.6 + (diff - lz) * 1.1 + p)
        s = 0.7 * hv ** 40
        return (min(1, col[0] + s), min(1, col[1] + s), min(1, col[2] + s))
    if mat == "marble" or mat == "ivory":
        k = 0.86 + (diff - lz) * 0.9
        base = p
        if k < 0.86:
            col = scale3(base, max(0.25, k / 0.86) * 0.97)
        else:
            t = clamp((k - 0.86) / 0.3)
            col = mix(base, (1.0, 0.995, 0.98), 0.55 * t)
        s = (0.35 if mat == "marble" else 0.12) * hv ** (46 if mat == "marble" else 18)
        return (min(1, col[0] + s), min(1, col[1] + s), min(1, col[2] + s))
    return p           # "flat": the colour as it is


def paint(w, h, sample, ss=3, light=None, wrap=False, shader=None):
    """An image from sample(x, y) -> None or (d, z, mat, p, a) in the file's pixels: d the signed distance to the
    piece's edge (negative inside), z its height (pixels), mat its material and p its parameter, a an alpha. Lit from
    the normals of the height field, ss x ss samples a pixel, brought down. shader(mat, p, nx, ny, nz, light) colours a
    sample (shade when unset; a sibling theme brings its own materials)."""
    shade_ = shader or shade
    W, H = w * ss + 2, h * ss + 2
    S = [None] * (W * H)
    Z = [0.0] * (W * H)
    for j in range(H):
        for i in range(W):
            xi, yj = (i - 1 + 0.5) / ss, (j - 1 + 0.5) / ss
            if wrap:
                xi, yj = xi % w, yj % h
            s = sample(xi, yj)
            n = j * W + i
            S[n] = s
            if s is not None:
                Z[n] = s[1]
    img = Image(w, h)
    acc = [[0.0, 0.0, 0.0, 0.0] for _ in range(w * h)]
    inv = 1.0 / (ss * ss)
    for j in range(1, H - 1):
        for i in range(1, W - 1):
            n = j * W + i
            s = S[n]
            if s is None:
                continue
            d, z, mat, p, a = s
            cv = cover(d * ss) * a
            if cv <= 0:
                continue
            dx = (Z[n + 1] - Z[n - 1]) * 0.5 * ss
            dy = (Z[n + W] - Z[n - W]) * 0.5 * ss
            ln = math.sqrt(dx * dx + dy * dy + 1.0)
            col = shade_(mat, p, -dx / ln, -dy / ln, 1.0 / ln, light)
            k = ((j - 1) // ss) * w + (i - 1) // ss
            q = acc[k]
            q[0] += col[0] * cv
            q[1] += col[1] * cv
            q[2] += col[2] * cv
            q[3] += cv
    for k in range(w * h):
        q = acc[k]
        if q[3] > 0:
            img.r[k], img.g[k], img.b[k], img.a[k] = q[0] / q[3], q[1] / q[3], q[2] / q[3], min(1.0, q[3] * inv)
    return img


def paste_over(dst, src, clip=None):
    for i in range(dst.w * dst.h):
        if src.a[i] > 0 and (clip is None or clip(i % dst.w, i // dst.w)):
            dst.over(i, (src.r[i], src.g[i], src.b[i]), src.a[i])
    return dst


def drop_shadow(dst, src, off, sigma, strength, clip=None, onto=True):
    """src's soft shadow (down and right by off) darkening dst where drawn (onto), or laid as black under it."""
    w, h = dst.w, dst.h
    ox, oy = off
    sh = [0.0] * (w * h)
    for y in range(h):
        for x in range(w):
            sx, sy = x - ox, y - oy
            x0, y0 = int(math.floor(sx)), int(math.floor(sy))
            fx, fy = sx - x0, sy - y0
            v = 0.0
            for dy_, wy in ((0, 1 - fy), (1, fy)):
                for dx_, wx in ((0, 1 - fx), (1, fx)):
                    xx, yy = x0 + dx_, y0 + dy_
                    if 0 <= xx < w and 0 <= yy < h:
                        v += src.a[yy * w + xx] * wx * wy
            sh[y * w + x] = v
    sh = blur(sh, w, h, sigma)
    for i in range(w * h):
        a = sh[i] * strength * (1 - src.a[i])
        if a > 0.002 and (clip is None or clip(i % w, i // w)):
            if onto:
                if dst.a[i] > 0:
                    dst.darken(i, a)
            else:
                dst.over(i, BLACK, a)
    return dst


# --- Marble ------------------------------------------------------------------------------------------------------------

MN1, MN2 = Noise(4101, 64, 64), Noise(4102, 64, 64)


def marble_at(x, y, scale=1.0, seed_off=0.0):
    """Polished ivory marble: soft clouding and fine grey veins (a turbulence's thin ridges), at a scale (pixels per
    unit of the pattern)."""
    u, v = x / scale + seed_off, y / scale
    warp = MN2.fbm(u / 22.0, v / 22.0, 3)
    t = (u * 0.045 + v * 0.07) + 2.2 * warp
    ridge = abs(math.sin(t * math.pi))
    vein = (1 - ridge) ** 16
    fine = (1 - abs(math.sin((t * 2.7 + 1.3 * MN1.fbm(u / 9.0, v / 9.0, 2)) * math.pi))) ** 30
    cloud = 0.5 + 0.5 * MN1.fbm(u / 30.0, v / 30.0, 3)
    c = mix(MARBLE, MARBLE_SHADE, 0.38 * smoothstep(0.35, 0.95, cloud))
    c = mix(c, VEIN, 0.34 * vein + 0.1 * fine)
    return c


# --- The wind sigil (two tapered strokes; the classic generator's trace of the banner, centred, its height 1) -----------

def _sig_pts(pts, w0, w1):
    n = len(pts)
    out = []
    for i, (x, y) in enumerate(pts):
        s = i / (n - 1)
        taper = clamp(min(s, 1 - s) / 0.12 + 0.35)
        out.append(((x - 343.5) / 357.0, (y - 421.5) / 357.0, (w0 + (w1 - w0) * s) / 19.0 * taper))
    return smooth_chain(out, 6)


SIGIL = [
    _sig_pts([(348, 300), (362, 303), (372, 288), (370, 266), (354, 250), (328, 243), (300, 251), (279, 273),
              (272, 302), (282, 336), (310, 370), (358, 404), (398, 440), (423, 490), (431, 545), (428, 600)],
             0.7, 1.15),
    _sig_pts([(256, 430), (298, 466), (342, 515), (370, 565), (382, 600)], 0.95, 0.75),
]


class Strokes:
    """Tapered strokes (chains of (x, y, r) in the file's pixels), bucketed: the distance to the nearest's edge and
    how far across it (0 its middle, 1 its edge)."""
    CELL = 4.0

    def __init__(self, chains, margin=3.0):
        self.segs = []
        for ch in chains:
            for i in range(1, len(ch)):
                self.segs.append(ch[i - 1] + ch[i])
        self.grid = {}
        C = self.CELL
        for s in self.segs:
            ax, ay, ra, bx, by, rb = s
            r = max(ra, rb) + margin
            for gj in range(int(math.floor((min(ay, by) - r) / C)), int(math.floor((max(ay, by) + r) / C)) + 1):
                for gi in range(int(math.floor((min(ax, bx) - r) / C)), int(math.floor((max(ax, bx) + r) / C)) + 1):
                    self.grid.setdefault((gi, gj), []).append(s)

    def at(self, x, y):
        cell = self.grid.get((int(math.floor(x / self.CELL)), int(math.floor(y / self.CELL))))
        if not cell:
            return 99.0, 1.0
        best, across = 99.0, 1.0
        for ax, ay, ra, bx, by, rb in cell:
            dx, dy = bx - ax, by - ay
            ll = dx * dx + dy * dy
            t = clamp(((x - ax) * dx + (y - ay) * dy) / ll) if ll > 1e-12 else 0.0
            dist = math.hypot(x - ax - dx * t, y - ay - dy * t)
            r = ra + (rb - ra) * t
            d = dist - r
            if d < best:
                best, across = d, dist / max(r, 1e-3)
        return best, across


def sigil_strokes(cx, cy, H, sx=1.3):
    """The sigil centred on (cx, cy), H tall, widened sx (the banner's gust reads wider than its trace)."""
    return Strokes([[(cx + u * H * sx, cy + v * H, r * H) for u, v, r in ch] for ch in SIGIL])


# --- The medallion (window.png's corners and sigil.png) -----------------------------------------------------------------

class Medallion:
    """A round gold medallion of cerulean enamel bearing the wind sigil in raised gold: disc radius R at (cx, cy)."""

    def __init__(self, cx, cy, R):
        self.cx, self.cy, self.R = cx, cy, R
        self.sig = sigil_strokes(cx + 0.0 * R, cy + 0.02 * R, 1.18 * R)

    def sample(self, x, y):
        R = self.R
        dx, dy = x - self.cx, y - self.cy
        r = math.hypot(dx, dy)
        d = r - R
        if d > 1.0:
            return None
        r0, r1 = 0.80 * R, 0.85 * R
        if r >= r1:
            # the gold rim: rounded, a fine engraved line along its middle, small beads on a larger medallion
            t = (r - r1) / (R - r1)
            z = 0.09 * R * math.sin(math.pi * clamp(t)) ** 0.6
            z -= 0.012 * R * math.exp(-((t - 0.5) / 0.08) ** 2)
            return d, z + 0.05 * R, "gold", 0.0, 1.0
        if r >= r0:
            return d, 0.03 * R, "gold", -0.2, 1.0
        # the enamel: a shallow dome, a fine guilloche of rings, the sigil raised in gold over it
        sd, across = self.sig.at(x, y)
        dome_z = 0.05 * R * (1 - (r / r0) ** 2)
        if sd < 0:
            z = dome_z + 0.05 * R + 0.07 * R * math.sqrt(max(0.0, 1 - across * across))
            return d, z, "gold", 0.04, 1.0
        g = 0.03 * math.sin(r / r0 * TAU * 6.5) * smoothstep(0.1 * R, 0.3 * R, r)
        halo = -0.12 * math.exp(-max(sd, 0.0) / (0.035 * R))      # the enamel darkens round the raised gold
        return d, dome_z, "enamel", g + halo - 0.04 * (r / r0) ** 3, 1.0


# --- The frame (window.png) ------------------------------------------------------------------------------------------------

BAND = 24.0
BODY_IN = 16.0
CR = 12.0                     # the corner rounding, and the medallion's centre from both outer edges
MR = 10.5                     # the medallion's disc radius
RAIL_OUT = (2.0, 4.5)
MARB = (4.5, 11.5)
RAIL_IN = (11.5, 14.0)
GROOVE = (14.0, 14.6)
ENAMEL_LINE = (14.6, 16.0)
HAIR = (19.6, 20.4)


def frame_o(x, y, W, H):
    X, Y = min(x, W - x), min(y, H - y)
    if X < CR and Y < CR:
        o = CR - math.hypot(CR - X, CR - Y)
    else:
        o = min(X, Y)
    lit = (x < W - x) if X < Y else (y < H - y)
    return o, lit


def frame_sample(x, y, W=256.0, H=256.0):
    o, lit = frame_o(x, y, W, H)
    if o >= BAND - 1:
        return None
    if o < RAIL_OUT[0]:
        k = 0.2 if lit else 0.5
        a = k * smoothstep(-0.5, RAIL_OUT[0], o) ** 1.4
        return (-1.0, 0.0, "flat", BLACK, a) if a > 0.004 else None
    if o < RAIL_OUT[1]:
        return RAIL_OUT[0] - o, dome(o - RAIL_OUT[0], 2.5, 1.2), "gold", 0.0, 1.0
    if o < MARB[1]:
        t = o - MARB[0]
        c = mix(MARBLE, MARBLE_SHADE, 0.25 * smoothstep(0.0, 7.0, t))
        c = mix(c, VEIN, 0.28 * math.exp(-((t - 2.1) / 0.35) ** 2) + 0.18 * math.exp(-((t - 4.9) / 0.5) ** 2))
        z = 0.35 * math.sin(math.pi * t / 7.0) + 0.2
        if t < 0.45 or t > 6.55:
            return -1.0, 0.1, "flat", (0.30, 0.22, 0.10), 1.0
        return -1.0, z, "marble", c, 1.0
    if o < RAIL_IN[1]:
        return -1.0, dome(o - RAIL_IN[0], 2.5, 1.1), "gold", 0.04, 1.0
    if o < GROOVE[1]:
        return -1.0, 0.0, "flat", (0.035, 0.02, 0.05), 1.0
    if o < ENAMEL_LINE[1]:
        t = (o - ENAMEL_LINE[0]) / (ENAMEL_LINE[1] - ENAMEL_LINE[0])
        c = mix((0.40, 0.17, 0.70), (0.22, 0.08, 0.40), t)
        return -1.0, 0.0, "flat", c, 1.0
    if HAIR[0] <= o <= HAIR[1]:
        return -1.0, dome(o - HAIR[0], 0.8, 0.35), "gold", -0.06, 0.85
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
    # the medallions' shadow on the bands, kept inside the corner slices (the edge slices stay the same along)
    drop_shadow(img, meds, (0.45, 0.65), 0.55, 0.6, clip=corner_slice)
    paste_over(img, meds)
    return img.save("window.png")


def sigil():
    """The corner medallion alone (its disc 96 across, centred), its shadow under it."""
    m = Medallion(64.0, 64.0, 48.0)
    disc = paint(128, 128, m.sample, 3)
    img = Image(128, 128)
    drop_shadow(img, disc, (1.8, 2.6), 2.2, 0.55, onto=False)
    paste_over(img, disc)
    return img.save("sigil.png")


# --- The body (body.png) ------------------------------------------------------------------------------------------------

def body():
    """Deep twilight indigo, opaque, seamless: a very faint ley-line lattice (diamonds every 64, a finer square grid
    every 32 fainter, small nodes where the diamonds cross) and a barely-there high haze."""
    haze, haze2 = Noise(4201, 4, 4), Noise(4202, 8, 8)

    def lattice(x, y):
        d1 = min((x + y) % 64.0, 64.0 - (x + y) % 64.0) / math.sqrt(2)
        d2 = min((x - y) % 64.0, 64.0 - (x - y) % 64.0) / math.sqrt(2)
        dm = min(d1, d2)
        g1 = min(x % 32.0, 32.0 - x % 32.0)
        g2 = min(y % 32.0, 32.0 - y % 32.0)
        dg = min(g1, g2)
        # nodes where the diamonds cross (x, y both multiples of 32 with x + y a multiple of 64)
        nx, ny = round(x / 32.0) * 32.0, round(y / 32.0) * 32.0
        node = math.hypot(x - nx, y - ny) if (nx + ny) % 64 == 0 else 99.0
        return dm, dg, node

    def fn(x, y):
        dm, dg, node = lattice(x, y)
        return (0.0, cover(dm - 0.35, 0.8) * 1.0 + cover(dg - 0.25, 0.8) * 0.35 + cover(node - 1.4, 0.8) * 1.3)

    lines = Image(256, 256)
    offs = [(i + 0.5) / 3 for i in range(3)]
    for y in range(256):
        for x in range(256):
            lines.a[y * 256 + x] = sum(fn(x + ox, y + oy)[1] for oy in offs for ox in offs) / 9.0
    img = Image(256, 256)
    for y in range(256):
        for x in range(256):
            i = y * 256 + x
            hz = 0.5 + 0.5 * haze.fbm(x / 64.0, y / 64.0, 2)
            hz2 = 0.5 + 0.5 * haze2.fbm(x / 32.0, y / 32.0, 2)
            c = mix(DUSK, (0.085, 0.080, 0.125), 0.45 * smoothstep(0.45, 1.0, hz) + 0.15 * hz2)
            c = mix(c, (0.40, 0.20, 0.70), 0.075 * clamp(lines.a[i]))
            img.r[i], img.g[i], img.b[i], img.a[i] = c[0], c[1], c[2], 1.0
    n = 256 * 256
    for ch, want in ((img.r, DUSK[0]), (img.g, DUSK[1]), (img.b, DUSK[2])):
        k = want / (sum(ch) / n)
        for i in range(n):
            ch[i] *= k
    return img.save("body.png")


# --- Feathers (the family's drawing: a long tapering vane, a central quill, fine barbs) ----------------------------------

class Feather:
    """A feather from root (x, y) along ang (degrees, y down), L long, W across at its widest, bowed by bow (a share of
    L, toward the vane's left as it points), its material: vane (mat, param), quill gold."""

    def __init__(self, root, ang, L, W, mat="gold", p=0.0, bow=0.06, edge=None, barb=3.2, quill=("gold", 0.08)):
        self.x, self.y = root
        self.quill = quill
        a = math.radians(ang)
        self.ux, self.uy = math.cos(a), math.sin(a)
        self.L, self.W, self.mat, self.p, self.bow, self.edge, self.barb = L, W, mat, p, bow, edge, barb
        pts = [(self.x, self.y)]
        for k in range(1, 9):
            t = k / 8.0
            b = self.bow * self.L * t * t
            pts.append((self.x + self.ux * self.L * t - self.uy * b, self.y + self.uy * self.L * t + self.ux * b))
        xs, ys = [p[0] for p in pts], [p[1] for p in pts]
        m = W * 0.6 + 2
        self.box = (min(xs) - m, min(ys) - m, max(xs) + m, max(ys) + m)

    def width(self, t):
        if t < 0 or t > 1:
            return 0.0
        return 0.5 * self.W * smoothstep(0.0, 0.22, t) ** 0.7 * (1 - t ** 2.4) ** 0.55

    def sample(self, x, y):
        b = self.box
        if x < b[0] or y < b[1] or x > b[2] or y > b[3]:
            return None
        dx, dy = x - self.x, y - self.y
        a = dx * self.ux + dy * self.uy
        c = -dx * self.uy + dy * self.ux
        t = a / self.L
        c -= self.bow * self.L * clamp(t) ** 2
        if t < -0.02 or t > 1.02:
            return None
        w = self.width(t)
        qw = 0.9 * (1 - 0.8 * clamp(t)) + 0.35
        d = abs(c) - max(w, qw if t < 0.98 else 0.0)
        d = max(d, -a, a - self.L)
        if d > 1.5:
            return None
        if abs(c) < qw and t < 0.98:
            # the quill: a gold ridge
            z = 1.0 + 0.9 * math.sqrt(max(0.0, 1 - (c / qw) ** 2))
            return d, z, self.quill[0], self.quill[1], 1.0
        u = abs(c) / max(w, 1e-3)
        # barbs: fine grooves sweeping back from the quill toward the root
        ph = (a + abs(c) * 1.3) / self.barb
        groove = 0.12 * math.sin(ph * TAU)
        z = 1.6 * math.sqrt(max(0.0, 1 - u * u)) ** 0.8 + groove * (1 - u)
        # the vane curls a little away on its trailing side
        z += (0.25 * u if c > 0 else 0.0)
        if self.edge is not None and u > 0.72:
            return d, z, self.edge[0], self.edge[1], 1.0
        p = scale3(self.p, 1 - 0.1 * u) if isinstance(self.p, tuple) else self.p - 0.08 * u
        return d, z, self.mat, p, 1.0


def first(items, x, y):
    """The sample of the first item (front first) that covers (x, y) at all."""
    for it in items:
        s = it.sample(x, y)
        if s is not None and s[0] < 1.0:
            return s
    return None


def ivory(dx=0.0):
    return mix(MARBLE, (1.0, 0.99, 0.95), 0.4)


IVORY = mix(MARBLE, (1.0, 0.99, 0.95), 0.45)


# --- The crest (crest.png) ----------------------------------------------------------------------------------------------

C_MID = 128.0
SH_TOP, SH_HW, SH_STRAIGHT, SH_TIP = 98.0, 48.0, 150.0, 259.0      # the shield: top, half width, where it curves, tip
CRY_C = 256.0 * 16.0 / 96.0                                         # the crystal's middle: 16 units down
CRY_Y0, CRY_Y1, CRY_HW = CRY_C - 37.5, CRY_C + 37.5, 18.5


def shield_d(x, y):
    """The shield's signed distance (straight sides, then curving to a point)."""
    ax = abs(x - C_MID)
    if y <= SH_STRAIGHT:
        side = ax - SH_HW
    else:
        s = (SH_TIP - y) / (SH_TIP - SH_STRAIGHT)
        if s <= 0:
            side = ax + (y - SH_TIP)
        else:
            k = 0.55
            hw = SH_HW * s ** k
            slope = SH_HW * k * s ** (k - 1) / (SH_TIP - SH_STRAIGHT)
            side = (ax - hw) / math.sqrt(1 + slope * slope)
    return max(side, SH_TOP - y)


SHIELD_SIGIL = sigil_strokes(C_MID - 2.0, 175.0, 74.0)
DIAMOND = 9.0


def shield_sample(x, y):
    d = shield_d(x, y)
    if d > 1.2:
        return None
    t = -d
    if t < 4.0:
        return d, dome(t, 4.0, 1.6) + 1.0, "gold", 0.0, 1.0
    if t < 4.6:
        return d, 0.5, "gold", -0.22, 1.0
    if t < 11.0:
        c = marble_at(x, y, 0.8)
        return d, 0.7 + 0.5 * math.sin(math.pi * (t - 4.6) / 6.4), "marble", c, 1.0
    if t < 13.4:
        return d, dome(t - 11.0, 2.4, 1.0) + 0.6, "gold", 0.03, 1.0
    sd, across = SHIELD_SIGIL.at(x, y)
    if sd < 0:
        return d, 1.4 + 1.5 * math.sqrt(max(0.0, 1 - across * across)), "gold", 0.05, 1.0
    # the field: cerulean enamel, a fine engraved diamond lattice, darker toward the rim and round the sigil
    u, v = (x - C_MID) / DIAMOND, (y - 120.0) / DIAMOND
    g = min(abs(((u + v) % 2.0) - 1.0), abs(((u - v) % 2.0) - 1.0))
    eng = -0.10 * (1 - smoothstep(0.0, 0.12, 1 - g))
    halo = -0.15 * math.exp(-max(sd, 0.0) / 2.5)
    return d, 0.2, "enamel", eng + halo - 0.06, 1.0


def crystal_sample(x, y, cx, y0, y1, hw, sh0, sh1, glow=0.0):
    """A faceted violet crystal (an elongated hexagonal bipyramid seen side on): points at y0 and y1, its shoulders
    sh0 below the top and sh1 above the bottom, hw half across. Each facet lit by its own normal."""
    pts = [(cx, y0), (cx + hw, y0 + sh0), (cx + hw, y1 - sh1), (cx, y1), (cx - hw, y1 - sh1), (cx - hw, y0 + sh0)]
    d = sd_poly(x, y, pts)
    if d > 1.2:
        return None
    X = (x - cx) / hw
    band = 0.36
    if y < y0 + sh0 * (1 - abs(X)) + 0.0001 and y < y0 + sh0:
        ny_ = -0.55
    elif y > y1 - sh1 * (1 - abs(X)) and y > y1 - sh1:
        ny_ = 0.5
    else:
        ny_ = 0.0
    nx_ = 0.0 if abs(X) < band else (0.62 if X > 0 else -0.62)
    nz_ = math.sqrt(max(0.05, 1 - nx_ * nx_ - ny_ * ny_))
    # a planar facet: express as a height with that slope (the paint step reads the normal from the heights)
    z = 3.0 - nx_ / nz_ * (x - cx) - ny_ / nz_ * (y - (y0 + y1) / 2)
    core = math.exp(-((x - cx) / (hw * 0.55)) ** 2 - ((y - (y0 + y1) / 2) / ((y1 - y0) * 0.32)) ** 2)
    return d, z, "violet", 0.12 * core + glow, 1.0


def crest_wings():
    """The left wing's ranks (the right mirrored): gold primaries behind, ivory feathers before them, gold coverts."""
    prim = [((96, 104), 232, 114), ((95, 118), 222, 112), ((94, 132), 212, 98), ((93, 146), 202, 86),
            ((92, 160), 193, 74), ((91, 174), 185, 60)]
    ivo = [((99, 111), 227, 80), ((98, 125), 217, 72), ((97, 139), 207, 62), ((96, 153), 197, 52),
           ((95, 167), 189, 42)]
    cov = [((102, 104), 222, 34), ((101, 118), 212, 31), ((100, 132), 202, 28), ((99, 146), 194, 25)]
    ranks = []
    for spec, W, mat, p, edge in ((prim, 26.0, "gold", 0.0, None), (ivo, 22.0, "ivory", IVORY, ("gold", -0.05)),
                                  (cov, 18.0, "gold", 0.06, None)):
        ranks.append([Feather(r, a, L, W, mat, p, bow=0.09, edge=edge, barb=2.6) for r, a, L in reversed(spec)])
    return ranks


def mirrored(fn):
    """A left-hand drawing used for both halves (strict symmetry; the light stays where it is)."""
    def g(x, y):
        return fn(C_MID - abs(x - C_MID), y)
    return g


def cradle_sample(x, y):
    """The gold crescent cradle holding the crystal: an arc under it rising into two horns, a boss on the shield."""
    cx, cy = C_MID, SH_TOP - 1.0 - 27.0
    r = math.hypot(x - cx, y - cy)
    ang = math.degrees(math.atan2(y - cy, abs(x - cx)))      # 90 straight down, 0 sideways, -ve above
    R0, R1 = 21.0, 27.0
    taper = smoothstep(-40.0, 0.0, ang)
    hw = (R1 - R0) / 2.0 * (0.35 + 0.65 * taper)
    mid = (R0 + R1) / 2.0 + 2.0 * (1 - taper)
    d = abs(r - mid) - hw
    if ang < -42:
        d = max(d, (-42 - ang) * 0.5)
    boss = math.hypot(x - cx, y - (SH_TOP - 1.0)) - 6.0
    if boss < d:
        return boss, 2.2 * math.sqrt(max(0.0, 1 - (math.hypot(x - cx, y - SH_TOP + 1.0) / 6.0) ** 2)) + 1.5, "gold", 0.05, 1.0
    if d > 1.0:
        return None
    return d, 1.2 * math.sqrt(max(0.0, 1 - ((r - mid) / max(hw, 0.3)) ** 2)) + 1.0, "gold", 0.02, 1.0


def crest():
    back, mid_, front = crest_wings()
    img = Image(256, 256)
    for rank in (back, mid_, front):
        layer_ = paint(256, 256, mirrored(lambda x, y, rk=rank: first(rk, x, y)), 3)
        drop_shadow(img, layer_, (1.2, 1.8), 1.4, 0.5)
        paste_over(img, layer_)
    sh = paint(256, 256, shield_sample, 3)
    drop_shadow(img, sh, (1.6, 2.4), 2.0, 0.6, onto=False)
    paste_over(img, sh)
    cy_ = paint(256, 256, lambda x, y: crystal_sample(x, y, C_MID, CRY_Y0, CRY_Y1, CRY_HW, 22.0, 18.0), 3)
    paste_over(img, cy_)
    cr = paint(256, 256, cradle_sample, 3)
    drop_shadow(img, cr, (1.0, 1.5), 1.2, 0.55)
    paste_over(img, cr)
    # the crystal's inner light and a crisp glint at its upper left facet
    glow_at(img, C_MID, CRY_C, 9.0, 0.25, (0.95, 0.85, 1.0), cut=16.0)
    for (gx, gy, s) in ((C_MID - 6.0, CRY_C - 18.0, 2.2),):
        for yy in range(int(gy - 8), int(gy + 9)):
            for xx in range(int(gx - 8), int(gx + 9)):
                i = yy * 256 + xx
                if img.a[i] <= 0:
                    continue
                X, Y = xx + 0.5 - gx, yy + 0.5 - gy
                v = math.exp(-(abs(X) * abs(Y)) / 0.6) * math.exp(-(math.hypot(X, Y) / 6.0) ** 2) \
                    + math.exp(-(math.hypot(X, Y) / s) ** 2)
                img.lighten(i, (1.0, 1.0, 1.0), clamp(v * 0.85))
    return img.save("crest.png")


# --- The engine's cloud bank (cloud.png) ---------------------------------------------------------------------------------

def cloud_bank(w, h, seed, puffs, margin, light=None, colors=None, rough=0.08, squash=0.8, soft=1.4):
    """Soft layered billows: each puff a squashed dome, the topmost lit by its own normal from above (white on its lit
    top, pale lavender in its shade, darker in the creases where puffs meet), soft at every edge, its outline broken by
    noise; nothing within margin of the canvas's border. A sibling restyles it: colors (shade, mid, lit), rough (how
    much noise breaks the outline), squash (a puff's height to its width), soft (the final blur)."""
    L = light or LIGHT_TOP
    shade_c, mid_c, lit_c = colors or ((0.72, 0.69, 0.87), (0.90, 0.90, 0.97), (1.0, 1.0, 1.0))
    rng = random.Random(seed)
    nz = Noise(seed + 1, 32, 32)
    P = list(puffs(rng))
    C = 32
    grid = {}
    for k, (cx, cy, r) in enumerate(P):
        for gj in range(int((cy - r) // C), int((cy + r) // C) + 1):
            for gi in range(int((cx - r) // C), int((cx + r) // C) + 1):
                grid.setdefault((gi, gj), []).append(k)
    img = Image(w, h)
    K = 7.0
    Hf = [None] * (w * h)
    Af = [0.0] * (w * h)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            n = nz.fbm(X / 34.0, Y / 34.0, 2)
            tot, keep = 0.0, 1.0
            for k in grid.get((int(X // C), int(Y // C)), ()):
                cx, cy, r = P[k]
                r2 = r * (1 + rough * n)
                dx, dy = (X - cx) / r2, (Y - cy) / (r2 * squash)
                q = 1 - dx * dx - dy * dy
                if q <= 0:
                    continue
                z = math.sqrt(q) * r2 + 0.25 * (h - cy)            # nearer the bottom, nearer the viewer
                tot += math.exp(z / K)
                keep *= 1 - smoothstep(0.0, 0.6, q)
            if tot > 0:
                Hf[y * w + x] = K * math.log(tot)                  # a smooth union: billows without hard creases
                Af[y * w + x] = 1 - keep
    for y in range(h):
        for x in range(w):
            i = y * w + x
            if Hf[i] is None:
                continue
            def H(xx, yy):
                xx, yy = min(w - 1, max(0, xx)), min(h - 1, max(0, yy))
                v = Hf[yy * w + xx]
                return Hf[i] - 6.0 if v is None else v
            dx = (H(x + 1, y) - H(x - 1, y)) * 0.5
            dy = (H(x, y + 1) - H(x, y - 1)) * 0.5
            ln = math.sqrt(dx * dx + dy * dy + 1.0)
            nx, ny, nzz = -dx / ln, -dy / ln, 1.0 / ln
            diff = nx * L[0] + ny * L[1] + nzz * L[2]
            lit = clamp(0.55 + (diff - L[2]) * 1.2)
            col = mix(shade_c, mid_c, smoothstep(0.1, 0.55, lit))
            col = mix(col, lit_c, smoothstep(0.55, 0.95, lit))
            X, Y = x + 0.5, y + 0.5
            a = Af[i] * smoothstep(0.0, margin, min(X, Y, w - X, h - Y))
            img.r[i], img.g[i], img.b[i], img.a[i] = col[0], col[1], col[2], clamp(a * 0.97)
    # soften it all (premultiplied), as a cloud has no hard edge
    pr = [img.r[i] * img.a[i] for i in range(w * h)]
    pg = [img.g[i] * img.a[i] for i in range(w * h)]
    pb = [img.b[i] * img.a[i] for i in range(w * h)]
    pa = blur(img.a, w, h, soft)
    pr, pg, pb = blur(pr, w, h, soft), blur(pg, w, h, soft), blur(pb, w, h, soft)
    for i in range(w * h):
        if pa[i] > 1e-4:
            img.r[i], img.g[i], img.b[i], img.a[i] = pr[i] / pa[i], pg[i] / pa[i], pb[i] / pa[i], pa[i]
        else:
            img.a[i] = 0.0
    return img


def cloud():
    """The left bank (512 x 256): rows of billows filling it, their tops rounded, fuller toward its right (where the
    banks meet); lit from above, so it reads the same turned over."""
    def puffs(rng):
        out = []
        rows = [(78.0, 11, 40.0), (118.0, 12, 46.0), (158.0, 11, 46.0), (192.0, 10, 40.0)]
        for y0, n, r0 in rows:
            for k in range(n):
                x = 50 + (k + rng.uniform(-0.25, 0.25)) * (412.0 / (n - 1))
                out.append((x, y0 + rng.uniform(-10, 10), r0 * rng.uniform(0.8, 1.2) * (0.92 + 0.2 * x / 512.0)))
        for k in range(8):
            out.append((70 + k * 54 + rng.uniform(-12, 12), 52 + rng.uniform(-8, 8), rng.uniform(26, 36)))
        return out
    return cloud_bank(512, 256, 4301, puffs, 18.0).save("cloud.png")


# --- The ceremonial wing (wing.png) ----------------------------------------------------------------------------------------

def wing_feathers():
    """Root at the left middle; the arm rising to the top right; three ranks hanging from it down and right."""
    arm = lambda t: (6.0 + 214.0 * t, 252.0 - 214.0 * t + 30.0 * math.sin(math.pi * t))
    prim, sec, cov = [], [], []
    n = 9
    for k in range(n):
        t = 0.12 + 0.88 * k / (n - 1)
        x, y = arm(t)
        ang = 80.0 + 10.0 * t
        L = (492.0 - y) / math.sin(math.radians(ang))
        prim.append(Feather((x, y), ang, L, 46.0 + 10 * t, "gold", 0.0, bow=-0.05, barb=4.0))
    for k in range(8):
        t = 0.08 + 0.86 * (k + 0.5) / 8
        x, y = arm(t)
        ang = 79.0 + 10.0 * t
        L = (492.0 - y) / math.sin(math.radians(ang)) * 0.6
        sec.append(Feather((x + 2, y + 6), ang, L, 40.0, "ivory", IVORY, bow=-0.05, edge=("gold", -0.04), barb=3.6))
    for k in range(10):
        t = 0.03 + 0.94 * k / 9
        x, y = arm(t)
        L = 54.0 + 30.0 * t
        cov.append(Feather((x, y + 4), 82.0 + 8 * t, L, 30.0, "gold", 0.06, bow=-0.04, barb=3.0))
    return arm, [prim, sec, cov]


def wing():
    arm, ranks = wing_feathers()
    img = Image(256, 512)
    for rank in ranks:
        lay = paint(256, 512, lambda x, y, rk=rank: first(list(reversed(rk)), x, y), 2, light=LIGHT_TOP)
        drop_shadow(img, lay, (0.0, 3.0), 2.5, 0.55)
        paste_over(img, lay)
    # the arm: a gold bar with an engraved line, from the root to the wrist, a round boss at the root
    pts = [(arm(k / 24.0)[0], arm(k / 24.0)[1], 9.0 - 3.0 * k / 24.0) for k in range(25)]

    def arm_sample(x, y):
        if math.hypot(x - 8.0, y - 252.0) < 14.0:
            r = math.hypot(x - 8.0, y - 252.0)
            return r - 13.0, 3.0 * math.sqrt(max(0.0, 1 - (r / 13.0) ** 2)) + 1.0, "gold", 0.03, 1.0
        d, t = sd_chain(x, y, pts)
        if d > 1.0:
            return None
        r = 9.0 - 3.0 * t
        across = clamp((d + r) / r)
        z = 2.4 * math.sqrt(max(0.0, 1 - across * across)) - 0.5 * math.exp(-(across / 0.12) ** 2)
        return d, z, "gold", 0.02, 1.0
    a = paint(256, 512, arm_sample, 2, light=LIGHT_TOP)
    drop_shadow(img, a, (0.0, 2.5), 2.0, 0.5)
    paste_over(img, a)
    return img.save("wing.png")


# --- Light (white, the engine tints them) -----------------------------------------------------------------------------

def beam():
    nz = Noise(4401, 16, 4)

    def fn(x, y):
        dx = abs(x - 32.0)
        across = 0.75 * math.exp(-(dx / 5.5) ** 2) + 0.35 * math.exp(-(dx / 14.0) ** 2)
        streak = 0.85 + 0.15 * nz.fbm(x / 4.0, y / 64.0, 2)
        along = smoothstep(0.0, 60.0, y) * (1 - smoothstep(196.0, 256.0, y))
        return clamp(across * streak * along) * (1 - smoothstep(26.0, 31.5, dx))
    return light_field(64, 256, fn, 2).save("beam.png")


def streak():
    def fn(x, y):
        dx = abs(x - 16.0)
        t = y / 128.0
        along = math.sin(math.pi * clamp(t)) ** 1.2 * (1.0 - 0.4 * t)
        w = 1.3 + 1.2 * math.sin(math.pi * clamp(t))
        return clamp((0.9 * math.exp(-(dx / w) ** 2) + 0.25 * math.exp(-(dx / (w * 3.0)) ** 2)) * along) \
            * (1 - smoothstep(12.0, 15.5, dx))
    return light_field(32, 128, fn, 3).save("streak.png")


def ring():
    def fn(x, y):
        d = math.hypot(x - 64.0, y - 64.0)
        a = 0.95 * math.exp(-((d - 50.0) / 1.6) ** 2) + 0.3 * math.exp(-((d - 50.0) / 5.0) ** 2)
        return clamp(a) * (1 - smoothstep(58.0, 63.0, d))
    return light_field(128, 128, fn, 3).save("ring.png")


def crystal():
    """The crystal's glint: a four-pointed star, its vertical rays longer (a pylon's crystal), a soft core."""
    def fn(x, y):
        X, Y = x - 32.0, y - 32.0
        d = math.hypot(X, Y)
        v = math.exp(-abs(X) / 0.9) * math.exp(-(abs(Y) / 26.0) ** 1.4) + \
            0.8 * math.exp(-abs(Y) / 0.9) * math.exp(-(abs(X) / 16.0) ** 1.4)
        dg = 0.25 * math.exp(-(abs(X + Y) * abs(X - Y)) / 6.0) * math.exp(-(d / 8.0) ** 2)
        core = math.exp(-(d / 2.6) ** 2) + 0.3 * math.exp(-(d / 7.0) ** 2)
        return clamp(v + dg + core) * (1 - smoothstep(28.0, 31.5, d))
    return light_field(64, 64, fn, 3).save("crystal.png")


def glow():
    nz = Noise(4501, 6, 1)

    def fn(x, y):
        dx, dy = x - 64, y - 64
        d = math.hypot(dx, dy)
        ang = math.atan2(dy, dx)
        rr = 24.0 * (1 + 0.18 * nz.fbm(ang / TAU * 6, 0.5, 1))
        a = 0.8 * math.exp(-(d / rr) ** 2) + 0.28 * math.exp(-(d / (rr * 1.9)) ** 2)
        return a * (1 - smoothstep(50.0, 62.0, d))
    return light_field(128, 128, fn).save("glow.png")


def mote():
    return light_field(32, 32, lambda x, y: (0.8 * math.exp(-(math.hypot(x - 16, y - 16) / 3.6) ** 2)
                                             + 0.3 * math.exp(-(math.hypot(x - 16, y - 16) / 8.0) ** 2))
                       * (1 - smoothstep(12.5, 15.5, math.hypot(x - 16, y - 16)))).save("mote.png")


def ley():
    """Faint ley lines (white light) from the pylon's foot (art (64, 235)): straight lines fanning up and out, a ring
    round the foot, fading with distance; nothing at the art's edges (its right edge lies 8 out of the body)."""
    P = (64.0, 235.0)
    angs = [-62.0, -38.0, -16.0, 16.0, 38.0, 62.0]

    def fn(x, y):
        best = 0.0
        for a in angs:
            r = math.radians(a)
            ux, uy = math.sin(r), -math.cos(r)
            dx, dy = x - P[0], y - P[1]
            t = dx * ux + dy * uy
            if t < 8:
                continue
            c = abs(-dx * uy + dy * ux)
            along = smoothstep(8.0, 30.0, t) * (1 - smoothstep(90.0, 220.0, t))
            v = (0.8 * math.exp(-(c / 0.7) ** 2) + 0.25 * math.exp(-(c / 2.6) ** 2)) * along
            # nodes along each line, every 40
            node = math.exp(-((t % 40.0 - 20.0) / 1.6) ** 2) * math.exp(-(c / 1.6) ** 2) * along
            best = max(best, v + 0.8 * node)
        e = math.hypot((x - P[0]) / 1.0, (y - P[1]) / 0.32)
        ring_ = 0.6 * math.exp(-((e - 34.0) / 1.2) ** 2) + 0.25 * math.exp(-((e - 34.0) / 4.0) ** 2)
        a = clamp(best + ring_)
        return a * smoothstep(0.0, 14.0, x) * (1 - smoothstep(112.0, 127.0, x)) * smoothstep(0.0, 20.0, y) \
            * (1 - smoothstep(248.0, 255.5, y))
    return light_field(128, 256, fn, 2).save("ley.png")


# --- Small pieces in colour --------------------------------------------------------------------------------------------

def feather():
    """A single small feather, quill down: ivory vane edged in gold, a gold quill."""
    f = Feather((32.0, 124.0), 270.0, 118.0, 30.0, "ivory", IVORY, bow=0.05, edge=("gold", -0.02), barb=3.0)
    img = paint(64, 128, f.sample, 3)
    out = Image(64, 128)
    drop_shadow(out, img, (1.0, 1.4), 1.2, 0.45, onto=False)
    paste_over(out, img)
    return out.save("feather.png")


def pylon():
    """The anchor pylon (64 x 256, drawn 40 x 160): a stepped gold-and-marble plinth, a slender tapering marble shaft
    banded in gold, a gold collar and a glowing violet crystal (its middle 25.6 down: 16 units)."""
    cx = 32.0

    def sample(x, y):
        X = abs(x - cx)
        # crystal
        c = crystal_sample(x, y, cx, 4.0, 47.2, 10.5, 13.0, 9.0, 0.06)
        if c is not None and c[0] < 0.6:
            return c
        # collar: a gold cup round the crystal's foot
        if 42.0 <= y <= 58.0:
            hw = 9.0 + 4.0 * (y - 42.0) / 16.0
            if X < hw + 0.8:
                return X - hw, dome(X + hw, 2 * hw, 1.6) + 1.0 - 0.6 * math.exp(-((y - 50.0) / 1.2) ** 2), "gold", 0.02, 1.0
        # shaft
        if 58.0 < y <= 226.0:
            t = (y - 58.0) / 168.0
            hw = 9.5 + 4.5 * t
            if X < hw + 0.8:
                for by in (66.0, 140.0, 214.0):
                    if abs(y - by) < 2.6:
                        return X - hw - 0.8, dome(X + hw + 0.8, 2 * hw + 1.6, 2.0) + 0.6, "gold", 0.0, 1.0
                col = marble_at(x * 1.4, y, 0.7, 17.0)
                ch = 0.7 * math.exp(-(X / 1.0) ** 2)
                return X - hw, 1.6 * math.sqrt(max(0.0, 1 - (X / hw) ** 2)) - ch, "marble", col, 1.0
        # plinth: three steps
        for (y0, y1, hw, mat) in ((226.0, 232.0, 18.0, "gold"), (232.0, 242.0, 21.5, "marble"),
                                  (242.0, 254.0, 26.0, "marble")):
            if y0 <= y < y1 and X < hw + 0.8:
                d = max(X - hw, y0 - y, y - y1)
                if mat == "gold":
                    return d, bevel(y - y0, y1 - y0, 1.2, 0.5) + 1.0, "gold", 0.0, 1.0
                col = marble_at(x, y, 0.8, 41.0)
                return d, bevel(y - y0, y1 - y0, 1.4, 0.4) + bevel(X + hw, 2 * hw, 1.5) * 0.4, "marble", col, 1.0
        return None
    img = paint(64, 256, sample, 3)
    out = Image(64, 256)
    drop_shadow(out, img, (1.4, 1.6), 1.6, 0.5, onto=False)
    paste_over(out, img)
    glow_at(out, cx, 25.6, 6.0, 0.2, (0.95, 0.88, 1.0), cut=10.0)
    return out.save("pylon.png")


def cloudstrip():
    """Sparse soft wisps of cloud (128 x 512), repeating down, soft at both sides: the feather's slow clouds."""
    nz = Noise(4601, 8, 16)
    nz2 = Noise(4602, 16, 32)
    img = Image(128, 512)
    for y in range(512):
        for x in range(128):
            v = 0.5 + 0.5 * nz.fbm(x / 28.0, y / 32.0, 3)
            v2 = 0.5 + 0.5 * nz2.fbm(x / 10.0, y / 16.0, 2)
            dens = smoothstep(0.58, 0.86, v * 0.85 + v2 * 0.15)
            side = smoothstep(0.0, 34.0, x) * (1 - smoothstep(94.0, 127.0, x))
            a = dens * side
            gy = (0.5 + 0.5 * nz.fbm(x / 28.0, (y - 3) / 32.0, 3)) - v
            lit = clamp(0.5 + gy * 12.0)
            col = mix((0.78, 0.76, 0.92), CLOUD, 0.4 + 0.6 * lit)
            i = y * 128 + x
            img.r[i], img.g[i], img.b[i], img.a[i] = col[0], col[1], col[2], clamp(a * 0.8)
    return img.save("cloudstrip.png")


# --- Frame ornaments: winglets along the bands, winged side crystals ------------------------------------------------------

def winglet_art(direction):
    """A small gold wing (128 x 32 along a band, or 32 x 128 down one) sweeping from its root at the medallion along
    the band: three feathers in even order. direction: r (from the left end, sweeping right), l, d, u."""
    def base(x, y):
        # drawn sweeping right in a 128 x 32 frame: the root at (4, 16)
        fs = [Feather((9.0, 15.0), -3.0, 110.0, 9.5, "gold", 0.0, bow=-0.02, barb=2.4),
              Feather((9.0, 16.5), 2.0, 90.0, 8.5, "gold", -0.02, bow=0.01, barb=2.4),
              Feather((9.0, 18.0), 6.0, 66.0, 7.5, "gold", -0.04, bow=0.02, barb=2.4)]
        s = first(fs, x, y)
        if s is not None:
            return s
        r = math.hypot(x - 9.0, y - 16.5)
        if r < 5.5:
            return r - 5.0, 2.2 * math.sqrt(max(0.0, 1 - (r / 5.0) ** 2)) + 1.0, "gold", 0.05, 1.0
        return None
    if direction == "r":
        fn, w, h = base, 128, 32
    elif direction == "l":
        fn, w, h = (lambda x, y: base(128.0 - x, y)), 128, 32
    elif direction == "d":
        fn, w, h = (lambda x, y: base(y, 32.0 - x)), 32, 128
    else:
        fn, w, h = (lambda x, y: base(128.0 - y, 32.0 - x)), 32, 128
    img = paint(w, h, fn, 3)
    out = Image(w, h)
    drop_shadow(out, img, (1.0, 1.4), 1.0, 0.5, onto=False)
    paste_over(out, img)
    return out


def winglets():
    for d in "rldu":
        winglet_art(d).save("winglet_%s.png" % d)


def sidecrystal():
    """A winged violet crystal for the top and bottom bands (256 x 64, drawn 64 x 16): an upright crystal in a gold
    setting, a gold wing of three feathers either side along the band."""
    def left(x, y):
        fs = [Feather((112.0, 30.0), 186.0, 100.0, 15.0, "gold", 0.0, bow=0.03, barb=2.6),
              Feather((112.0, 34.0), 176.0, 80.0, 13.0, "gold", -0.02, bow=-0.02, barb=2.6),
              Feather((112.0, 38.0), 168.0, 58.0, 11.0, "gold", -0.04, bow=-0.04, barb=2.6)]
        return first(fs, x, y)

    def sample(x, y):
        c = crystal_sample(x, y, 128.0, 3.0, 58.0, 10.0, 14.0, 11.0, 0.05)
        if c is not None and c[0] < 0.6:
            return c
        r = math.hypot((x - 128.0) / 1.0, (y - 46.0) / 0.8)
        if r < 15.0:
            return r - 14.5, 2.0 * math.sqrt(max(0.0, 1 - (r / 14.5) ** 2)) + 1.5, "gold", 0.02, 1.0
        return left(128.0 - abs(x - 128.0), y)
    img = paint(256, 64, sample, 3)
    out = Image(256, 64)
    drop_shadow(out, img, (1.2, 1.6), 1.2, 0.5, onto=False)
    paste_over(out, img)
    glow_at(out, 128.0, 30.0, 6.0, 0.2, (0.95, 0.88, 1.0), cut=10.0)
    return out.save("sidecrystal.png")


# --- Tabs, buttons, the header highlight --------------------------------------------------------------------------------

def rounded_left(x, y, x0, y0, x1, y1, r):
    """A rect rounded r at its two left corners (its right side square: it meets the bag)."""
    if x < x0 + r:
        cy = min(max(y, y0 + r), y1 - r)
        return max(math.hypot(x - (x0 + r), y - cy) - r, 0.0) if (y < y0 + r or y > y1 - r) else x0 - x \
            if x < x0 else max(x0 - x, y0 - y, y - y1)
    return max(x0 - x, y0 - y, y - y1, x - x1)


def tab_d(x, y):
    X0, Y0, X1, Y1, R = 1.0, 1.0, 140.0, 31.0, 7.0
    if x < X0 + R and (y < Y0 + R or y > Y1 - R):
        cy = Y0 + R if y < Y0 + R else Y1 - R
        return math.hypot(x - (X0 + R), y - cy) - R
    return max(X0 - x, Y0 - y, y - Y1, x - X1)


def tabs():
    def plain(x, y):
        d = tab_d(x, y)
        if d > 1.0:
            return None
        t = -d
        if t < 2.4:
            return d, dome(t, 2.4, 1.1) + 0.8, "gold", 0.0, 0.98
        if t < 3.0:
            return d, 0.4, "gold", -0.25, 0.98
        col = marble_at(x, y, 0.9, 5.0)
        col = mix(col, MARBLE_SHADE, 0.2 * smoothstep(8.0, 30.0, y))
        return d, 0.6, "marble", col, 0.98
    paint(128, 32, plain, 4).save("tab.png")

    def sel(x, y):
        d = tab_d(x, y)
        if d > 1.0:
            return None
        t = -d
        if t < 2.4:
            return d, dome(t, 2.4, 1.1) + 1.2, "gold", -0.08, 1.0
        if 3.6 < t < 4.3:
            return d, 0.5, "gold", -0.3, 1.0
        z = 1.0 + 0.8 * (1 - (y - 1) / 30.0)
        return d, z, "gold", 0.05 - 0.12 * smoothstep(4.0, 30.0, y), 1.0
    paint(128, 32, sel, 4).save("tab_selected.png")


def button_d(x, y):
    """The button: 128 x 32, rounded 7 at its four corners, within its 12-wide end caps."""
    X0, Y0, X1, Y1, R = 1.0, 1.0, 127.0, 31.0, 7.0
    cx = min(max(x, X0 + R), X1 - R)
    cy = min(max(y, Y0 + R), Y1 - R)
    if (x < X0 + R or x > X1 - R) and (y < Y0 + R or y > Y1 - R):
        return math.hypot(x - cx, y - cy) - R
    return max(X0 - x, x - X1, Y0 - y, y - Y1)


def button_art(kind):
    def fn(x, y):
        d = button_d(x, y)
        if d > 1.0:
            return None
        t = -d
        if kind != "gold" and t < 2.4:
            return d, dome(t, 2.4, 1.1) + 1.0, "gold", 0.0, 1.0
        if kind != "gold" and t < 3.0:
            return d, 0.5, "gold", -0.25, 1.0
        if kind == "gold":
            if t < 1.0:
                return d, 0.2, "gold", -0.3, 1.0
            z = bevel(t - 1.0, 40.0, 1.6) + 0.8 * (1 - (y - 1) / 30.0)
            if 3.4 < t < 4.0:
                z -= 0.4
            return d, z, "gold", 0.04 - 0.1 * smoothstep(6.0, 30.0, y), 1.0
        if kind == "marble":
            col = mix(MARBLE, MARBLE_SHADE, 0.35 * smoothstep(6.0, 30.0, y))
            col = mix(col, VEIN, 0.18 * math.exp(-((y - 12.0) / 0.5) ** 2) + 0.12 * math.exp(-((y - 21.0) / 0.7) ** 2))
            return d, 0.8 + 0.6 * (1 - (y - 1) / 30.0), "marble", col, 1.0
        z = 0.9 + 0.7 * (1 - (y - 1) / 30.0)
        return d, z, "crimson", -0.04 - 0.08 * smoothstep(6.0, 30.0, y), 1.0
    return paint(128, 32, fn, 4)


def buttons():
    button_art("gold").save("button.png")
    button_art("marble").save("button_plain.png")
    button_art("crimson").save("button_danger.png")


def hot():
    """The header buttons' highlight under the pointer: a faint violet plate, rounded, a gold rim."""
    def fn(x, y):
        X, Y = abs(x - 32.0), abs(y - 32.0)
        q = max(X, Y)
        d = math.hypot(max(X - 20.0, 0), max(Y - 20.0, 0)) + min(max(X - 20.0, Y - 20.0), 0) - 8.0
        if d > 0.5:
            return None
        if d > -1.3:
            return GOLD, 0.6 * cover(d, 0.7)
        return mix(VIOLET, VIOLET_PALE, 0.3 * (1 - y / 64.0)), 0.2
    return render(64, 64, fn, 4).save("hot.png")


# --- Checks ---------------------------------------------------------------------------------------------------------

FILES = {"window.png": (256, 256), "body.png": (256, 256), "cloud.png": (512, 256), "sigil.png": (128, 128),
         "ring.png": (128, 128), "wing.png": (256, 512), "beam.png": (64, 256), "streak.png": (32, 128),
         "crest.png": (256, 256), "crystal.png": (64, 64), "glow.png": (128, 128), "mote.png": (32, 32),
         "feather.png": (64, 128), "pylon.png": (64, 256), "ley.png": (128, 256), "cloudstrip.png": (128, 512),
         "winglet_r.png": (128, 32), "winglet_l.png": (128, 32), "winglet_d.png": (32, 128),
         "winglet_u.png": (32, 128), "sidecrystal.png": (256, 64), "tab.png": (128, 32),
         "tab_selected.png": (128, 32), "button.png": (128, 32), "button_plain.png": (128, 32),
         "button_danger.png": (128, 32), "hot.png": (64, 64)}

WHITE = ["ring.png", "beam.png", "streak.png", "crystal.png", "glow.png", "mote.png", "ley.png"]


def lum_(p):
    return 0.3 * p[0] + 0.59 * p[1] + 0.11 * p[2]


def check_window():
    """The 9-slice source (Slice 24 every side): its centre clear; each edge slice the same along its length; the
    corner rounded (the very corner clear); the bands opaque from 2.5 to 15 in on every side; the frame clear past the
    hairline; the medallions' discs where sigil.png lands (centre 12 in, radius 10.5)."""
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
    marble = lum_(at(128, 8))
    rail = max(lum_(at(128, k)) for k in (2, 3, 4))
    ok &= report("window.png ivory marble (%.0f) bright, the gold rail lit (%.0f)" % (marble, rail),
                 marble > 175 and rail > 120)
    ok &= report("window.png lit from the top left: top rail %d, bottom rail %d" % (
        lum_(at(128, 2)), lum_(at(128, 253))), lum_(at(128, 2)) > lum_(at(128, 253)) + 15)
    # each medallion: opaque within its disc, symmetric in extent about (12, 12) from its corner
    for (cx, cy) in ((12, 12), (244, 12), (12, 244), (244, 244)):
        xs = [x for x in range(cx - 13, cx + 13) if at(x, cy)[3] > 128 and abs(x - cx) < 13]
        inside = min(at(cx + dx, cy + dy)[3] for dx in range(-9, 10) for dy in range(-9, 10) if dx * dx + dy * dy < 81)
        ok &= report("window.png medallion at (%d, %d): opaque inside radius 9 (least %d)" % (cx, cy, inside),
                     inside == 255)
    return ok


def check_sigil():
    """sigil.png's disc: 96 across, centred on (64, 64), the same drawing as window.png's corners at 128 / 28."""
    w, h, px = read_rgba("sigil.png")
    row = [px[64 * w + x][3] for x in range(w)]
    col = [px[y * w + 64][3] for y in range(h)]
    xs = [x for x in range(w) if row[x] > 127]
    ys = [y for y in range(h) if col[y] > 127]
    across = (xs[-1] - xs[0] + 1, ys[-1] - ys[0] + 1)
    mid = ((xs[0] + xs[-1] + 1) / 2.0, (ys[0] + ys[-1] + 1) / 2.0)
    ok = report("sigil.png disc %d x %d across (96 wanted), middle (%.1f, %.1f)" % (across + mid),
                abs(across[0] - 96) <= 2 and abs(across[1] - 96) <= 3 and abs(mid[0] - 64) <= 1 and abs(mid[1] - 64) <= 1.5)
    # compare with the window's top left medallion: sigil.png brought down to 28 against window.png's 24 x 24 corner
    w2, h2, px2 = read_rgba("window.png")
    diff, n = 0.0, 0
    for y in range(4, 21):
        for x in range(4, 21):
            if (x + 0.5 - 12) ** 2 + (y + 0.5 - 12) ** 2 > 7.5 ** 2:
                continue
            # the window pixel (x, y) is sigil pixels (x + 2 .. x + 3) * 128 / 28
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
    w, h, px = read_rgba("crest.png")
    xs = [x for x in range(w) if any(px[y * w + x][3] > 128 for y in range(h))]
    ys = [y for y in range(h) if any(px[y * w + x][3] > 128 for x in range(w))]
    mid = (xs[0] + xs[-1] + 1) / 2.0
    base = max(px[255 * w + x][3] for x in range(w))
    ok = report("crest.png %d..%d across (middle %.1f), %d..%d down, its point on row 255 (alpha %d)" % (
        xs[0], xs[-1], mid, ys[0], ys[-1], base), abs(mid - 128) <= 1.0 and ys[-1] == 255 and base >= 200
        and ys[0] <= 10)
    # symmetric in shape: alpha mirrored
    odd = sum(1 for y in range(h) for x in range(128) if (px[y * w + x][3] > 160) != (px[y * w + 255 - x][3] > 160))
    ok &= report("crest.png symmetric in outline (%d pixels differ either side of its middle)" % odd, odd <= 60)
    cy = px[int(CRY_C) * w + 128]
    ok &= report("crest.png crystal at its middle (%d, %d, %d) violet" % cy[:3], cy[2] > cy[1] + 40 and cy[3] == 255)
    return ok


def check():
    ok = check_files()
    for name, ways in (("body.png", (True, False)), ("cloudstrip.png", (False,))):
        for across in ways:
            ok &= check_seam(name, across)
    for name, open_ in (("cloud.png", ()), ("sigil.png", ()), ("ring.png", ()), ("wing.png", ("left",)),
                        ("beam.png", ()), ("streak.png", ()), ("crest.png", ("bottom",)), ("crystal.png", ()),
                        ("glow.png", ()), ("mote.png", ()), ("feather.png", ()), ("pylon.png", ("bottom",)),
                        ("ley.png", ()), ("cloudstrip.png", ("top", "bottom")), ("sidecrystal.png", ()),
                        ("winglet_r.png", ()), ("winglet_l.png", ()), ("winglet_d.png", ()), ("winglet_u.png", ()),
                        ("hot.png", ())):
        e = check_edges(name, open_)
        ok &= report("edges %-18s clear (open: %s)" % (name, ", ".join(open_) or "none"), e)
    for name in ("button.png", "button_plain.png", "button_danger.png"):
        ok &= check_middle(name)
    for name in WHITE:
        ok &= check_white(name)
    ok &= check_opaque("body.png")
    col, lu, cov = stats("body.png")
    ok &= report("body.png  mean (%.3f, %.3f, %.3f), luminance %.3f" % (col[0], col[1], col[2], lu),
                 all(abs(col[c] - DUSK[c]) < 0.004 for c in range(3)))
    w, h, px = read_rgba("body.png")
    lums = sorted(lum_(p) for p in px)
    spread = lums[int(len(lums) * 0.995)] - lums[int(len(lums) * 0.005)]
    ok &= report("body.png quiet behind items: luminance spread %.0f of 255 (99%% of pixels)" % spread, spread <= 16)
    ok &= check_window() & check_sigil() & check_crest()
    w, h, px = read_rgba("glow.png")
    radii = []
    for k in range(16):
        a = TAU * k / 16
        r = 0
        while r < 63 and px[int(64 + r * math.sin(a)) * w + int(64 + r * math.cos(a))][3] > 60:
            r += 1
        radii.append(r)
    ok &= report("glow.png irregular: radius round it %d to %d" % (min(radii), max(radii)), max(radii) - min(radii) >= 3)
    w, h, px = read_rgba("wing.png")
    root = max(px[y * w + 0][3] for y in range(240, 270))
    ok &= report("wing.png its root at the left middle (alpha %d at the left edge, rows 240..269)" % root, root >= 200)
    left_rest = max(px[y * w + 0][3] for y in list(range(0, 220)) + list(range(290, 512)))
    ok &= report("wing.png nothing else at its left edge (most alpha %d)" % left_rest, left_rest <= 10)
    return ok


MAKERS = [wing, cloud, crest, window, sigil, body, pylon, cloudstrip, sidecrystal, winglets, tabs, buttons, ley,
          feather, beam, streak, ring, crystal, glow, mote, hot]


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
