#!/usr/bin/env python3
# Makes the Races - Haranir theme's art (a BetterBags Next theme): a root cathedral in the deep: living root-wood with
# its bark grain, moss and loam, thorns and small leaves, lit from within by bioluminescent fungi, spores and fine glowing
# painted lines (the theme's own simple flowing lines, dots and spirals); and the tangle engine's art (a living root seen
# side on and its growing tip, a slender vine, a glowing flower opening in four frames, a glowing cap cluster, a spore, a
# soft halo, a mycelium thread, loam, a crumb, a leaf and a decay mask). See themes/next/Haranir.lua for the research and
# what is this theme's own, and the "canvas geometry" blocks below for the numbers the engine reads. Lit from the top
# left, supersampled. Every random source is seeded: runs are byte-identical. Standard library only; the shared helpers
# (PNG, noise, height-field shading, checks) are tools/next_vulpera.py's, copied.
# Run from the addon's root:
#   python3 tools/next_haranir.py                  (everything, then the checks)
#   python3 tools/next_haranir.py root bloom       (only those)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "Haranir")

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



# --- Materials ------------------------------------------------------------------------------------------------------
# Colours at flat ground (shade_surface lights and darkens them): loam (the body), bark and its deep shade, living
# root-wood (a violet brown), heartwood (a cut root's rings), moss and leaf, thorn (grey-violet), the haranir's own
# grayish purple, and the lights: spore (a cool cyan-green, the main glow), lumen (greener), violet (fungal), amber (a
# rare warm sap), bone (text).

BODY_MEAN = (0.07, 0.06, 0.09)
LOAM = (0.07, 0.06, 0.09)
BARK = (0.36, 0.26, 0.22)
BARK_DEEP = (0.16, 0.11, 0.11)
ROOTWOOD = (0.26, 0.18, 0.18)
HEART = (0.62, 0.44, 0.30)
RIDGE = (0.46, 0.34, 0.28)
MOSS = (0.30, 0.46, 0.22)
LEAF = (0.44, 0.62, 0.30)
THORN = (0.52, 0.40, 0.46)
HARAN = (0.56, 0.48, 0.66)
SPORE = (0.52, 1.0, 0.86)
LUMEN = (0.68, 0.94, 0.52)
VIOLET = (0.74, 0.52, 1.0)
AMBER = (1.0, 0.76, 0.40)
BONE = (0.90, 0.88, 0.80)
DANGER = (0.78, 0.22, 0.28)
STEM = (0.80, 0.76, 0.86)
SHADE = (0.02, 0.015, 0.025)
WHITE3 = (1.0, 1.0, 1.0)

# bark: every noise repeats every 256 pixels along the root (u), so tiled roots run on seamlessly
BARK_A = Noise(71001, 4, 64)
BARK_B = Noise(71002, 8, 64)
BARK_C = Noise(71003, 4, 16)
MOSS_N = Noise(71004, 8, 16)


def bark(u, v, seed=0, moss=1.0, dens=1.0):
    """Living root-wood at u along it (repeating every 256) and v across it (-1 top .. 1 bottom): (height, colour, shine).
    Long wandering grain ridges and broken furrows running along it, lighter heartwood on the ridges, a fine grain
    between, moss in the upper furrows."""
    warp = BARK_A.fbm(u / 64.0 + seed * 1.3, v * 2.6 + seed, 3)
    ph = v * 5.0 * dens + 2.0 * u / 256.0 + 1.6 * warp + 0.25 * BARK_C.fbm(u / 64.0 + seed, v * 1.5, 1)
    ridge = 0.5 + 0.5 * math.cos(TAU * ph)
    brk = BARK_B.fbm(u / 32.0 + seed * 1.7, v * 4.0 + seed, 2)
    furrow = smoothstep(0.3, 0.02, ridge) * smoothstep(-0.3, 0.2, brk)
    fine = math.sin(TAU * (v * 21.0 * dens + 3.0 * warp))
    z = 1.1 * ridge - 1.7 * furrow + 0.22 * fine
    col = mix(ROOTWOOD, RIDGE, 0.5 * smoothstep(0.55, 1.0, ridge) * (0.6 + 0.4 * clamp(0.5 + brk)))
    col = mix(col, BARK_DEEP, 0.8 * furrow)
    col = scale3(col, 1.0 + 0.05 * fine)
    # a faint cool sheen of their grayish purple through the bark
    col = mix(col, HARAN, 0.13 * (0.5 + 0.5 * BARK_C.fbm(u / 32.0 + 3.0, v * 2.0 + 7.0, 1)))
    if moss > 0:
        mz = MOSS_N.fbm(u / 32.0 + seed, v * 2.0 + seed * 2.0, 2)
        mm = moss * furrow * smoothstep(0.2, -0.7, v) * smoothstep(-0.2, 0.3, mz)
        col = mix(col, scale3(MOSS, 0.62), clamp(mm * 1.2))
    return z, col, 0.22 + 0.15 * smoothstep(0.6, 1.0, ridge)


def paint(w, h, sample, ss=3, soft=1.0):
    """Unlit shapes (glowing things): sample(x, y) in the file's pixels -> (distance, colour) or None, supersampled."""
    big = Image(w * ss, h * ss)
    for Y in range(h * ss):
        for X in range(w * ss):
            r = sample((X + 0.5) / ss, (Y + 0.5) / ss)
            if r is None:
                continue
            d, col = r[0], r[1]
            a = cover(d * ss, soft * ss) * (r[2] if len(r) > 2 else 1.0)
            if a > 0:
                big.over(Y * big.w + X, col, a)
    return down(big, ss)


def vesica(s, t, a, wd):
    """A pointed lens along s (from -a to a), wd its half width: signed distance."""
    r = (a * a + wd * wd) / (2.0 * wd)
    d = r - wd
    px, py = abs(t), abs(s)
    b = math.sqrt(max(0.0, r * r - d * d))
    if (py - b) * d > px * b:
        return math.hypot(px, py - b)
    return math.hypot(px + d, py) - r


# --- The root (root.png) --------------------------------------------------------------------------------------------
# Canvas geometry (the engine's numbers): root.png 256 x 64, a living root seen side on, running left to right and
# seamless that way; its body centred on y 32 with a radius of ROOT_R (23): fully opaque from y 11 to 53 (ROOT_BAND),
# its top and bottom soft and round in its alpha (gone by y 6 and 58). The engine tiles it along a path and tapers it by
# its drawn width. Lit from the top left.

ROOT_R = 23.0
ROOT_BAND = (11, 53)
KNOTS = [(46.0, -0.25, 9.0, 0.45), (150.0, 0.35, 7.0, 0.4), (214.0, -0.45, 6.0, 0.35)]


def root_sample(x, y, seed=0):
    u = x % 256.0
    v = (y - 32.0) / ROOT_R
    d = abs(y - 32.0) - ROOT_R
    nz = math.sqrt(max(0.0, 1.0 - min(1.0, v * v)))
    z, col, sh = bark(u, v, seed)
    z += ROOT_R * 0.85 * nz
    for ku, kv, kr, kh in KNOTS:
        du = ((u - ku + 128.0) % 256.0) - 128.0
        kd = math.hypot(du / kr, (v - kv) * ROOT_R / (kr * 0.7))
        if kd < 1.6:
            # a knot: a soft swelling, the grain swirling round a darker eye
            z += kh * kr * math.exp(-kd * kd * 1.6)
            if kd < 0.45:
                col = mix(col, BARK_DEEP, 0.6 * (1 - kd / 0.45))
            elif kd < 1.0:
                col = mix(col, RIDGE, 0.25 * math.sin(kd * 9.0) ** 2)
    # the underside a little darker: the root in its own shade
    col = scale3(col, 1.0 - 0.32 * smoothstep(0.1, 1.0, v))
    return d, z, col, sh


def root_img():
    return surf(256, 64, root_sample, ss=2, gain=1.25, spec=0.3, gloss=20, soft=2.6)


def root():
    return root_img().save("root.png")


# --- The tip (tip.png) ----------------------------------------------------------------------------------------------
# tip.png 64 x 64: a root's growing tip pointing right, its base at the left edge middle (x 0, y 32) as tall as root.png's
# body (radius ROOT_R, 0.72 of the canvas's half height, the same share as root.png's), tapering to a point at TIP_END
# (x 58, curling a little up to y 27), a faint Spore glow at its point. The left edge is open (it joins the root).

TIP_END = (58.0, 27.0)


def tip_axis(x):
    t = clamp(x / TIP_END[0])
    return 32.0 - (32.0 - TIP_END[1]) * t * t, ROOT_R * (1.0 - t) ** 0.85 + 0.9 * t


def tip_sample(x, y):
    t = x / TIP_END[0]
    if t > 1.08 or x < -2:
        return NONE
    cy, r = tip_axis(x)
    if t > 1.0:
        d = math.hypot(x - TIP_END[0], y - TIP_END[1]) - 0.9
        v = 0.0
    else:
        d = abs(y - cy) - r
        v = (y - cy) / max(r, 0.5)
    nz = math.sqrt(max(0.0, 1.0 - min(1.0, v * v)))
    # the root's own bark and shading where it joins, so the tip runs on from root.png
    z, col, sh = bark(x, v, 0)
    z = z * (1.0 - 0.6 * t) + r * 0.85 * nz
    # the young growing end paler and fresher, a cool light toward the point
    col = mix(col, mix(HARAN, BONE, 0.3), 0.45 * smoothstep(0.55, 1.0, t))
    col = scale3(col, 1.0 - 0.32 * smoothstep(0.1, 1.0, v))
    return d, z, col, sh


def tip():
    img = surf(64, 64, tip_sample, ss=3, gain=1.25, spec=0.3, gloss=20, soft=2.2)
    # its point glows: colour in toward Spore and a faint light round it
    tx, ty = TIP_END
    for y in range(64):
        for x in range(64):
            i = y * 64 + x
            dd = math.hypot(x + 0.5 - tx, y + 0.5 - ty)
            k = math.exp(-(dd / 6.0) ** 2)
            if img.a[i] > 0:
                img.lighten(i, mix(SPORE, WHITE3, 0.25), 0.65 * k)
            g = 0.45 * math.exp(-(dd / 3.2) ** 2) * (1 - smoothstep(8.0, 11.0, dd))
            if g > 0.004:
                img.over(i, SPORE, g * (1 - img.a[i]))
    return img.save("tip.png")


# --- The vine (vine.png) --------------------------------------------------------------------------------------------
# vine.png 256 x 32: a slender green vine along y 16 (wavering by 2), seamless left to right, small leaves along it every
# 16 on alternate sides, standing out from it at 55 degrees (never drooping), within y 3 to 29.

def vine_y(x):
    return 16.0 + 1.6 * math.sin(TAU * x / 128.0 + 0.4) + 0.6 * math.sin(TAU * x / 64.0 + 1.3)


VINE_LEAVES = [(8.0 + 16.0 * k, -1 if k % 2 == 0 else 1, 10.5 if k % 4 in (0, 1) else 8.0) for k in range(16)]


def vine_sample(x, y):
    x %= 256.0
    cy = vine_y(x)
    d = abs(y - cy) - 1.5
    best = (d, 1.2 * math.sqrt(max(0.0, 1 - ((y - cy) / 1.5) ** 2)), scale3(MOSS, 0.85), 0.2)
    for lx, side, ln in VINE_LEAVES:
        dx = ((x - lx + 128.0) % 256.0) - 128.0
        if abs(dx) > 14:
            continue
        by = vine_y(lx)
        ang = math.radians(-55.0 if side < 0 else 55.0)
        ca, sa = math.cos(ang), math.sin(ang)
        px, py = dx, y - by
        s = px * ca + py * sa
        t = -px * sa + py * ca
        a = ln / 2.0
        ld = vesica(s - a - 0.5, t, a, ln * 0.21)
        # a short stalk from the stem
        ld = smin(ld, sd_segment(px, py, 0.0, 0.0, ca * 1.5, sa * 1.5) - 0.7, 0.8)
        if ld < best[0]:
            q = clamp((s - 0.5) / ln)
            mid = abs(t)
            col = mix(LEAF, mix(LEAF, LUMEN, 0.35), 0.5 * q)
            col = mix(col, mix(LEAF, BONE, 0.3), 0.45 * cover(mid - 0.35, 0.5))
            z = 1.6 + 1.0 * clamp(-ld / 1.5) ** 0.6 - 0.3 * cover(mid - 0.4, 0.5)
            best = (ld, z, col, 0.35)
    return best


def vine():
    img = surf(256, 32, vine_sample, ss=3, gain=1.0, spec=0.3, gloss=22, soft=1.0)
    return img.save("vine.png")


# --- The bloom (bloom.png) ------------------------------------------------------------------------------------------
# bloom.png 512 x 128: four frames of 128 square, a bioluminescent flower opening: 1 a closed bud, 2 parting, 3 open, 4
# fully open with a glowing heart. In every frame its stem point at (0.5, 0.9) (BLOOM_STEM: x 64, y 115), the flower
# centred above it. Six petals glowing Spore at their heart into Violet at their tips, drawn as ONE coverage mask (their
# union, a stem and a soft aura round them), so nothing inside is outlined.

BLOOM_STEM = (0.5, 0.9)
BLOOM_FRAMES = [  # open, petal length, half width, centre y, heart
    (0.0, 31.0, 7.5, 100.0, 0.0),
    (0.3, 34.0, 8.5, 88.0, 0.2),
    (0.68, 39.0, 10.0, 73.0, 0.6),
    (1.0, 42.0, 11.0, 66.0, 1.0),
]
PETAL_OFF = [-150.0, -90.0, -30.0, 30.0, 90.0, 150.0]


def bloom_sample(x, y, f):
    op, L, W, cy, heart = BLOOM_FRAMES[f]
    cx = 64.0
    sx, sy = BLOOM_STEM[0] * 128, BLOOM_STEM[1] * 128
    best, bt, bq = 99.0, 0.0, 0.0
    spread = 0.07 + 0.93 * op
    for k, off in enumerate(PETAL_OFF):
        ang = math.radians(-90.0 + off * spread + (4.0 * math.sin(k * 2.3) if op > 0.5 else 0.0))
        ca, sa = math.cos(ang), math.sin(ang)
        Lk = L * (1.0 - 0.06 * (k % 2)) * (0.92 if abs(off) > 100 and op < 0.5 else 1.0)
        base = 1.5 + 3.0 * op
        px, py = x - cx, y - cy
        s = px * ca + py * sa - base - Lk / 2.0
        t = -px * sa + py * ca
        d = vesica(s, t, Lk / 2.0, W * (0.9 + 0.1 * op))
        if d < best:
            bt, bq = clamp((s + Lk / 2.0) / Lk), t / W
        best = smin(best, d, 2.4) if best < 98 else d
    # the stem: from its point up into the flower, a little curved; small sepals at the flower's foot
    stem_top = cy + (6.0 if op > 0.4 else 0.0)
    sd = sd_taper(x, y, sx, sy + 1.5, cx + 1.0, stem_top, 2.0, 1.4)[0]
    sd = min(sd, sd_taper(x, y, sx + 0.5, sy - 8.0, sx + 7.0, sy - 14.0, 1.4, 0.4)[0])
    flower = smin(best, math.hypot(x - cx, y - cy) - (4.0 + 6.0 * op), 2.0)
    d = smin(flower, sd, 1.6)
    # colour: the stem green, the petals Spore at their heart into Violet at their tips, a brighter rim and a midrib
    if sd < flower - 0.5:
        col = mix(scale3(MOSS, 0.9), LUMEN, 0.25 * smoothstep(sy - 4.0, cy + 10.0, y))
    else:
        col = mix(SPORE, VIOLET, smoothstep(0.15, 0.95, bt) ** 0.9)
        rim = math.exp(-(max(0.0, -flower) / 2.2) ** 2)
        rib = math.exp(-(bq / 0.12) ** 2) * smoothstep(0.05, 0.4, bt) * (1 - bt)
        col = mix(col, mix(col, WHITE3, 0.6), 0.35 * rim + 0.3 * rib)
        # light from the top left over the cup
        col = scale3(col, 0.86 + 0.2 * clamp(-((x - cx) + (y - cy)) / 60.0 + 0.5))
        if heart > 0:
            hd = math.hypot(x - cx, y - cy)
            hk = heart * math.exp(-(hd / (3.5 + 3.5 * heart)) ** 2)
            col = mix(col, mix(SPORE, WHITE3, 0.75), hk)
            for j in range(6):
                a2 = TAU * j / 6.0 + 0.3
                dd = math.hypot(x - cx - 7.5 * heart * math.cos(a2), y - cy - 7.5 * heart * math.sin(a2))
                col = mix(col, mix(LUMEN, WHITE3, 0.5), heart * cover(dd - 1.3, 0.8))
    # a soft aura round the flower (the same mask), stronger as it opens
    aura = 0.0
    if flower > 0:
        aura = (0.18 + 0.22 * op) * math.exp(-(flower / (3.0 + 2.5 * op)) ** 2) * (1 - smoothstep(12.0, 15.0, flower))
    return d, col, aura


def bloom_img():
    img = Image(512, 128)
    ss = 3
    for f in range(4):
        big = Image(128 * ss, 128 * ss)
        for Y in range(128 * ss):
            for X in range(128 * ss):
                d, col, aura = bloom_sample((X + 0.5) / ss, (Y + 0.5) / ss, f)
                a = cover(d * ss, 1.4 * ss)
                a = a + aura * (1 - a)
                if a > 0.002:
                    big.over(Y * big.w + X, col, a)
        fr = down(big, ss)
        for y in range(128):
            for x in range(128):
                i = y * 128 + x
                if fr.a[i] > 0:
                    img.over(y * 512 + f * 128 + x, (fr.r[i], fr.g[i], fr.b[i]), fr.a[i])
    return img


def bloom():
    return bloom_img().save("bloom.png")


# --- The cap cluster (cap.png) --------------------------------------------------------------------------------------
# cap.png 64 x 64: a small cluster of glowing mushrooms on a tuft of moss, its base at (0.5, 0.95) (CAP_BASE: x 32, y 61):
# three pale stems, their caps glowing Spore (the gills brightest under the rim), a few soft spots on each cap.

CAP_BASE = (0.5, 0.95)
CAPS = [  # stem foot x, cap centre (x, y), cap half width, cap height, colour
    (30.0, (27.0, 27.0), 13.0, 9.0, SPORE),
    (37.0, (42.0, 41.0), 8.0, 5.5, mix(SPORE, LUMEN, 0.5)),
    (25.0, (17.0, 47.0), 6.0, 4.0, mix(SPORE, VIOLET, 0.45)),
]


def cap_cluster_lit(x, y, ox=0.0, oy=0.0, k=1.0):
    """The stems and moss (lit): canvas 64, offset and scaled for reuse."""
    X, Y = (x - ox) / k, (y - oy) / k
    best = NONE
    for fx, (cx, cy), hw, hh, _ in CAPS:
        d = sd_taper(X, Y, fx, 60.0, cx + 0.5, cy + 1.0, 2.6 * hw / 13.0 + 0.9, 1.6 * hw / 13.0 + 0.7)[0]
        if d < best[0]:
            u = clamp((X - (fx + cx) / 2.0) / 3.0, -1.0, 1.0)
            best = (d * k, 1.5 * math.sqrt(max(0.0, 1 - u * u)) * k, mix(STEM, HARAN, 0.25 * smoothstep(40.0, 60.0, Y)), 0.3)
    # a tuft of moss at the foot
    md = sd_ellipse(X, Y, 30.0, 62.0, 14.0, 3.4) + 0.7 * MOSS_N.fbm(X / 3.0, Y / 3.0, 2)
    if md < best[0] / k:
        best = (md * k, (2.0 * clamp(-md / 2.0) ** 0.5 + 0.6 * MOSS_N.fbm(X / 1.5, Y / 1.5, 2)) * k,
                mix(scale3(MOSS, 0.8), LEAF, 0.3 * (0.5 + 0.5 * MOSS_N.fbm(X / 4.0 + 3, Y / 4.0, 1))), 0.15)
    return best


def cap_glow_sample(x, y, ox=0.0, oy=0.0, k=1.0):
    """The caps (glowing, unlit): (distance, colour) or None."""
    X, Y = (x - ox) / k, (y - oy) / k
    for fx, (cx, cy), hw, hh, col in CAPS:
        # a dome: a half ellipse over a gently curved underside
        under = cy + 1.6 - 1.4 * ((X - cx) / hw) ** 2
        d = max(sd_ellipse(X, Y, cx, cy + 1.0, hw, hh), Y - under)
        if d < 1.2:
            v = clamp((under - Y) / (hh + 1.0))
            c = mix(scale3(col, 0.55), col, smoothstep(0.0, 0.9, 1 - v))
            c = mix(c, mix(col, WHITE3, 0.55), 0.6 * math.exp(-((under - Y) / 1.4) ** 2))
            # light from the top left on the dome, spots
            c = scale3(c, 0.9 + 0.22 * clamp(-(X - cx) / hw * 0.5 - (Y - cy) / hh * 0.5))
            for j in range(4):
                sx = cx + hw * (0.55 * math.cos(1.0 + j * 1.7))
                sy = cy - hh * (0.25 + 0.15 * (j % 2))
                c = mix(c, mix(col, WHITE3, 0.7), 0.55 * cover(math.hypot(X - sx, Y - sy) - hw * 0.09, 0.6))
            return d * k, c
    return None


def cap_img():
    img = surf(64, 64, cap_cluster_lit, ss=3, gain=0.95, spec=0.25, gloss=18)
    layer(img, paint(64, 64, cap_glow_sample, ss=3))
    # a soft glow round the caps (the same picture)
    for fx, (cx, cy), hw, hh, col in CAPS:
        for y in range(64):
            for x in range(64):
                dd = math.hypot((x + 0.5 - cx) / hw, (y + 0.5 - cy) / (hh * 1.4))
                g = 0.22 * math.exp(-(dd / 0.9) ** 2) * (1 - smoothstep(1.6, 2.2, dd))
                i = y * 64 + x
                if g > 0.004 and img.a[i] < 0.99:
                    img.over(i, col, g * (1 - img.a[i]))
    return img


def cap():
    return cap_img().save("cap.png")


# --- Lights (spore.png, halo.png, thread.png) -----------------------------------------------------------------------
# spore.png 32: a soft round glowing spore (white, ADD, tinted). halo.png 128: a soft irregular glow (white, ADD): lobes
# of light, no hard edge, gone well inside the canvas. thread.png 128 x 16: a glowing mycelium thread along y 8, seamless
# left to right, fine hairs and small nodes along it (white, ADD).

def spore():
    img = white(32, 32)

    def fn(x, y):
        d = math.hypot(x - 16, y - 16)
        return clamp(0.95 * math.exp(-(d / 2.4) ** 2) + 0.5 * math.exp(-(d / 5.0) ** 2) + 0.12 * math.exp(-(d / 9.0) ** 2)) \
            * (1 - smoothstep(12.5, 15.5, d))

    return field(img, fn).save("spore.png")


def halo():
    img = white(128, 128)
    n1 = Noise(71101, 8, 8)
    lobes = [(60.0, 66.0, 26.0, 0.55), (74.0, 58.0, 20.0, 0.4), (52.0, 54.0, 16.0, 0.3), (70.0, 76.0, 15.0, 0.3),
             (64.0, 64.0, 10.0, 0.5)]

    def fn(x, y):
        wx = x + 5.0 * n1.fbm(x / 20.0, y / 20.0, 2)
        wy = y + 5.0 * n1.fbm(x / 20.0 + 4.0, y / 20.0 + 2.0, 2)
        a = sum(k * math.exp(-((wx - cx) ** 2 + (wy - cy) ** 2) / (r * r)) for cx, cy, r, k in lobes)
        return (1.0 - math.exp(-a * 1.3)) * (1 - smoothstep(44.0, 60.0, math.hypot(x - 64, y - 64)))

    return field(img, fn).save("halo.png")


def thread_y(x):
    return 8.0 + 1.3 * math.sin(TAU * x / 128.0) + 0.7 * math.sin(TAU * 3 * x / 128.0 + 1.0)


def thread():
    img = white(128, 16)
    hairs = Lines(6.0)
    for k in range(8):
        x0 = 6.0 + 16.0 * k
        sgn = 1 if k % 2 else -1
        y0 = thread_y(x0)
        pts = [(x0 + j * 1.2, y0 + sgn * (j * 0.75 - 0.05 * j * j)) for j in range(6)]
        hairs.add_tiled(pts, 128)
    hairs.build(128, 16)

    def fn(x, y):
        best = 99.0
        for sx in (-128.0, 0.0, 128.0):
            for k in range(-2, 3):
                xx = x + sx + k * 0.6
                best = min(best, math.hypot(0.6 * k, y - thread_y(xx)))
        a = line_light(best, 0.5, 1.8, 0.45)
        a = max(a, 0.7 * line_light(hairs.dist(x, y), 0.15, 1.0, 0.3))
        for k in range(4):
            nx = 22.0 + 32.0 * k
            dd = math.hypot(((x - nx + 64) % 128) - 64, y - thread_y(nx))
            a = max(a, 0.9 * math.exp(-(dd / 1.4) ** 2) + 0.2 * math.exp(-(dd / 3.0) ** 2))
        return clamp(a) * (1 - smoothstep(5.0, 7.6, abs(y - 8.0)))

    return field(img, fn).save("thread.png")


# --- The soil, crumb, leaf and rot (soil.png, crumb.png, leaf.png, rot.png) ------------------------------------------
# soil.png 256 x 256: seamless dark loam both ways, opaque: crumbly lumps lit from the top left, small stones and fine
# pale root hairs through it. crumb.png 32: a crumb of soil (its own colour). leaf.png 64: a single small leaf pointing up,
# its base at (0.5, 0.95) (LEAF_BASE: x 32, y 61), olive going brown at its tip and edges (it is the close's dead
# leaf too). rot.png 256: a seamless decay mask (white, alpha): irregular blotchy patches with fibrous edges, varying smoothly
# from 0 between them to 1 in their hearts.

LEAF_BASE = (0.5, 0.95)


def soil_img():
    s = 256
    n1, n2, n3 = Noise(71201, 16, 16), Noise(71202, 64, 64), Noise(71203, 4, 4)
    rng = random.Random(71204)
    stones = [(rng.uniform(0, 256), rng.uniform(0, 256), rng.uniform(1.6, 3.6)) for _ in range(46)]
    fib = Lines(3.0)
    for _ in range(14):
        x, y = rng.uniform(0, 256), rng.uniform(0, 256)
        ang = rng.uniform(-0.6, 0.6) + (math.pi if rng.random() < 0.5 else 0.0)
        pts = [(x, y)]
        for _j in range(10):
            ang += rng.uniform(-0.5, 0.5)
            x += 4.0 * math.cos(ang)
            y += 4.0 * math.sin(ang) * 0.6
            pts.append((x, y))
        fib.add_tiled(pts, 256, 256)
    fib.build(s, s)

    def sample(x, y):
        X, Y = x % 256.0, y % 256.0
        lump = n1.fbm(X / 16.0, Y / 16.0, 3)
        z = 2.2 * lump + 0.5 * n2.fbm(X / 4.0, Y / 4.0, 2)
        col = mix((0.12, 0.085, 0.085), (0.075, 0.06, 0.075), 0.5 + 0.5 * n3.fbm(X / 64.0, Y / 64.0, 2))
        col = scale3(col, 0.85 + 0.3 * clamp(0.5 + lump))
        for sx, sy, r in stones:
            dx = ((X - sx + 128) % 256) - 128
            dy = ((Y - sy + 128) % 256) - 128
            dd = math.hypot(dx, dy * 1.2)
            if dd < r:
                z += 1.6 * math.sqrt(1 - (dd / r) ** 2) * r / 2.5
                col = mix(col, (0.22, 0.18, 0.19), 0.6)
        fd = fib.dist(X, Y)
        if fd < 1.2:
            k = cover(fd - 0.45, 0.6)
            col = mix(col, mix(BARK, BONE, 0.2), 0.55 * k)
            z += 0.8 * k
        return -99.0, z, col, 0.12

    return surf(s, s, sample, ss=1, gain=0.9, spec=0.15, gloss=16)


def soil():
    return soil_img().save("soil.png")


def crumb():
    n = Noise(71301, 8, 8)

    def sample(x, y):
        best = NONE
        for cx, cy, r, sd in ((15.0, 17.0, 8.5, 0.0), (24.5, 24.0, 3.2, 3.0), (8.0, 25.0, 2.4, 5.0)):
            a = math.atan2(y - cy, x - cx)
            rr = r * (1.0 + 0.18 * n.at((a / TAU * 8 + sd) % 8, 2.5 + sd) + 0.08 * math.sin(3 * a + sd))
            d = math.hypot(x - cx, y - cy) - rr
            if d < best[0]:
                z = 2.6 * clamp(-d / 3.0) ** 0.6 + 0.6 * n.fbm(x / 2.0, y / 2.0, 2)
                best = (d, z, scale3((0.20, 0.14, 0.13), 0.9 + 0.2 * n.fbm(x / 3.0 + 9, y / 3.0, 1)), 0.15)
        return best

    return surf(32, 32, sample, ss=4, gain=1.1, spec=0.2).save("crumb.png")


def leaf_img():
    def sample(x, y):
        bx, by = 32.0, 61.0
        top = 14.0
        a = (by - 6.0 - top) / 2.0
        cy = top + a
        s = y - cy
        bend = 2.2 * ((y - top) / (by - top) - 0.5) ** 2 - 0.5
        t = x - bx - bend
        d = vesica(s, t, a, 10.0)
        st = sd_taper(x, y, bx, by + 1.0, bx - 0.3, by - 8.0, 1.2, 1.5)[0]
        dd = smin(d, st, 1.2)
        q = clamp((by - 6.0 - y) / (2 * a))
        col = mix(mix(LEAF, MOSS, 0.4), (0.50, 0.42, 0.22), 0.45)
        # going brown at its tip and edges: a leaf on the turn (the close's dead leaf too)
        edge = clamp(1.0 + d / 3.0)
        col = mix(col, (0.44, 0.30, 0.18), clamp(0.25 + 0.55 * smoothstep(0.35, 1.0, q) + 0.3 * edge))
        mid = abs(t)
        vein = 99.0
        if d < 0:
            for k in range(5):
                vy = cy + a * 0.7 - k * a * 0.32
                for sgn in (-1, 1):
                    vein = min(vein, sd_segment(x - bx - bend, y, 0.0, vy, sgn * 7.0, vy - 6.0))
        z = 1.8 * clamp(-d / 4.0) ** 0.6 - 0.5 * cover(mid - 0.4, 0.5) - 0.3 * cover(vein - 0.3, 0.5)
        col = mix(col, mix(LEAF, BONE, 0.25), 0.35 * cover(mid - 0.45, 0.5) * (1 - q))
        if st < d:
            col = scale3(MOSS, 0.8)
        return dd, z, col, 0.3

    return surf(64, 64, sample, ss=3, gain=1.0, spec=0.3)


def leaf():
    return leaf_img().save("leaf.png")


def rot():
    s = 256
    img = white(s, s)
    big = Noise(71401, 4, 4)
    mid = Noise(71402, 8, 8)
    fibre = Noise(71403, 32, 8)
    fine = Noise(71404, 64, 64)

    def fn(x, y):
        v = 0.65 * big.fbm(x / 64.0, y / 64.0, 2) + 0.35 * mid.fbm(x / 32.0, y / 32.0, 2)
        # fibres: streaky noise, combed two ways, felt only near a patch's edge
        f = 0.5 * fibre.fbm(x / 8.0, y / 32.0, 2) + 0.5 * fibre.fbm(y / 8.0 + 5.0, x / 32.0 + 3.0, 2)
        edge = math.exp(-(v / 0.18) ** 2)
        v += 0.16 * f * edge + 0.04 * fine.fbm(x / 4.0, y / 4.0, 1)
        return smoothstep(-0.12, 0.42, v)

    return field(img, fn).save("rot.png")


# --- Body (body.png) ------------------------------------------------------------------------------------------------
# 256 x 256, opaque, tiled both ways: the floor of the deep: dark loam pressed with the grain of packed root-wood
# (long wandering lines, very low contrast), a few hair-thin mycelium threads glowing barely (Spore); rescaled to
# BODY_MEAN so pale text reads over it, quiet behind items.

def body():
    s = 256
    warp = Noise(72001, 4, 4)
    cloud = Noise(72002, 4, 4)
    fine = Noise(72003, 64, 64)
    brk = Noise(72004, 8, 8)
    base = []
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            w = warp.fbm(X / 64.0, Y / 64.0, 2)
            ph = 16.0 * Y / 256.0 + 1.0 * X / 256.0 + 2.2 * w
            gr = 0.5 + 0.5 * math.cos(TAU * ph)
            seam = smoothstep(0.18, 0.0, gr) * smoothstep(-0.2, 0.3, brk.fbm(X / 32.0, Y / 32.0, 2))
            c = cloud.fbm(X / 64.0, Y / 64.0, 2)
            col = mix((0.075, 0.060, 0.090), (0.090, 0.066, 0.070), 0.5 + 0.5 * c)
            k = 1.0 + 0.06 * (gr - 0.5) - 0.14 * seam + 0.03 * fine.fbm(X / 2.0, Y / 2.0, 1)
            base.append(scale3(col, k))
    img = Image(s, s, (0.0, 0.0, 0.0, 1.0))
    chans = [img.r, img.g, img.b]
    for c in range(3):
        k = BODY_MEAN[c] / (sum(b[c] for b in base) / (s * s))
        chans[c][:] = [b[c] * k for b in base]
    # mycelium: a few hair-thin threads wandering through, glowing barely
    rng = random.Random(72005)
    hy = Lines(4.0)
    for _ in range(7):
        x, y = rng.uniform(0, 256), rng.uniform(0, 256)
        ang = rng.uniform(0, TAU)
        pts = [(x, y)]
        for _j in range(26):
            ang += rng.uniform(-0.45, 0.45)
            x += 3.0 * math.cos(ang)
            y += 3.0 * math.sin(ang)
            pts.append((x, y))
        hy.add_tiled(pts, 256, 256)
    hy.build(s, s)
    for y in range(s):
        for x in range(s):
            d = hy.dist(x + 0.5, y + 0.5)
            if d < 3.0:
                img.lighten(y * s + x, SPORE, 0.055 * cover(d - 0.25, 0.5) + 0.015 * math.exp(-(d / 1.5) ** 2))
    return img.save("body.png")


# --- The frame (frame.png, frame_outer.png) ---------------------------------------------------------------------------
# frame.png 64 x 256, tiled down, straddling the bag's inner edge (the file's middle, drawn 32 wide): two living roots
# braided down it (centred on x 19, each 6 across its radius, crossing every 64, over and under in turn), a thin third
# root wandering beside them, moss in the creases, two small clusters of fungus caps glowing on the body's side; and,
# over the body (x 42 to 52), a fine painted glow-line: a flowing line with a dot by each crest (the theme's own mark).
# frame_outer.png the outer side's own drawing (shapes mirrored, the light not).

BRAID_X, BRAID_A, BRAID_R = 19.0, 7.0, 6.6
FRAME_CAPS = [(40.0, 33.5, 3.6, SPORE), (46.0, 31.5, 2.4, LUMEN), (172.0, 33.5, 3.4, mix(SPORE, VIOLET, 0.5)),
              (178.0, 31.0, 2.2, SPORE)]


def braid_strands(X, y):
    """The three strands at a point: [(distance, height, colour, shine)]."""
    out = []
    for k, sgn in enumerate((1.0, -1.0)):
        ph = TAU * y / 128.0
        xs = BRAID_X + sgn * BRAID_A * math.sin(ph)
        slope = sgn * BRAID_A * TAU / 128.0 * math.cos(ph)
        nrm = math.sqrt(1 + slope * slope)
        v = (X - xs) / nrm / BRAID_R
        d = abs(X - xs) / nrm - BRAID_R
        z, col, sh = bark(y * 1.0, clamp(v, -1.0, 1.0), 5 + k, 0.35, 0.42)
        nz = math.sqrt(max(0.0, 1 - min(1.0, v * v)))
        z += BRAID_R * 0.9 * nz + 3.2 * sgn * math.cos(ph)
        out.append((d, z, col, sh))
    xs = 31.5 + 1.6 * math.sin(TAU * y / 64.0 + 1.0)
    v = (X - xs) / 2.4
    nz = math.sqrt(max(0.0, 1 - min(1.0, v * v)))
    z, col, sh = bark(y * 2.0, clamp(v, -1.0, 1.0), 9, 0.0, 0.25)
    out.append((abs(X - xs) - 2.4, 2.4 * nz + 0.5 * z - 1.0, col, sh))
    return out


def frame_art(right):
    w, h = 64, 256

    def mx(x):
        return 64.0 - x if right else x

    def roots(x, y):
        X = mx(x)
        y %= 256.0
        if X > 40:
            return NONE
        parts = braid_strands(X, y)
        inside = [p for p in parts if p[0] < 0.6]
        if not inside:
            return min(parts, key=lambda p: p[0])
        top_ = max(inside, key=lambda p: p[1])
        d = min(p[0] for p in parts)
        col = top_[2]
        others = [p for p in parts if p is not top_]
        # a crease where this strand's edge lies over another: moss in it; the strand over its neighbour shades it
        crease = math.exp(-(max(0.0, -top_[0]) / 1.4) ** 2) if any(p[0] < 0.4 for p in others) else 0.0
        ao = max([math.exp(-(p[0] / 1.8) ** 2) for p in others if 0.0 <= p[0] < 4.0 and p[1] > top_[1] - 1.0] + [0.0])
        col = scale3(col, 1.0 - 0.35 * max(crease, ao))
        col = mix(col, scale3(MOSS, 0.6), 0.45 * crease)
        return d, top_[1], col, top_[3]

    img = layered(w, h, [(roots, dict(gain=1.1, spec=0.3, gloss=20), (1.4, 1.8, 1.3, 0.6))], wrap_y=True)

    # the fungus caps (glowing) on short pale stems out of the braid, and the painted glow-line
    def glow_parts(x, y):
        X = mx(x)
        y %= 256.0
        best = None
        for cy, cx, r, col in FRAME_CAPS:
            dy = ((y - cy + 128.0) % 256.0) - 128.0
            if abs(dy) > 10:
                continue
            st = sd_segment(X, dy, cx - 4.0, 1.5, cx, 0.0) - 0.9
            if st < 0.6:
                best = (st, mix(STEM, HARAN, 0.3))
            under = 1.0 - 0.8 * ((X - cx - 1.2) / r) ** 2
            cd = max(sd_ellipse(X, dy, cx + 1.2, 1.0, r * 0.7, r), -(X - cx - 0.6 - 0.4 * (dy / r) ** 2))
            if cd < 0.8:
                v = clamp((X - cx) / r)
                c = mix(mix(col, WHITE3, 0.5), scale3(col, 0.8), v)
                return cd, c
        if best:
            return best
        # the mark: a flowing line with a dot beside each crest
        lx = 46.0 + 2.4 * math.sin(TAU * y / 64.0)
        ld = abs(X - lx) / math.sqrt(1 + (2.4 * TAU / 64.0 * math.cos(TAU * y / 64.0)) ** 2)
        dd = 99.0
        for cy, dot_x in ((16.0, 52.5), (48.0, 39.5)):
            dy = ((y - cy + 32.0) % 64.0) - 32.0
            dd = min(dd, math.hypot(X - dot_x, dy) - 1.3)
        a = 0.6 * line_light(ld, 0.55, 2.0, 0.3)
        a = max(a, 0.7 * line_light(max(0.0, dd), 0.3, 1.8, 0.3) if dd < 6 else 0.0)
        if a > 0.01:
            return 0.5 - a, mix(SPORE, WHITE3, 0.2 * a)
        return None

    layer(img, paint(w, h, glow_parts, ss=3))
    # a little light from each cap on what is round it
    for cy, cx, r, col in FRAME_CAPS:
        for y in range(h):
            dy = ((y + 0.5 - cy + 128.0) % 256.0) - 128.0
            if abs(dy) > 12:
                continue
            for x in range(w):
                X = mx(x + 0.5)
                dd = math.hypot(X - cx, dy)
                g = 0.25 * math.exp(-(dd / (r * 1.5)) ** 2)
                i = y * w + x
                if g > 0.01 and img.a[i] > 0:
                    img.lighten(i, col, g)
                elif g > 0.01:
                    img.over(i, col, g * 0.6)
    return img


def frame():
    frame_art(False).save("frame.png")
    return frame_art(True).save("frame_outer.png")


# --- Top, its glow-line and base (top.png, glowline.png, base.png) --------------------------------------------------------
# top.png 256 x 64, tiled across (drawn 32 tall): a great root along the top (y 13 to 31, centred on TOP_ROOT_Y, swelling
# a little), moss on its top, small leaves and thorns sprouting up from it (y 2 to 13: standing up, never hanging), and on
# its face a painted line (a flowing line, a dot after each trough, a small spiral every 128) glowing faintly; clear below
# y 36. glowline.png the painted line's light alone (white, for ADD, Pulse). base.png 256 x 32 (drawn 16 tall): roots
# running into the loam (y 6 to 28), moss on it and small glowing caps; seamless across.

TOP_ROOT_Y = 22.0
TOP_LEAVES = [(18.0, 0), (76.0, 1), (122.0, 0), (168.0, 1), (214.0, 0)]
TOP_THORNS = [(40.0, 8.5), (98.0, 7.0), (146.0, 9.0), (192.0, 7.0), (240.0, 8.0)]


def top_root_r(x):
    return 8.6 + 0.8 * math.sin(TAU * x / 256.0 * 2 + 0.6)


def mark_dist(x, y, cy):
    """The painted mark along a horizontal band at cy, every 128 across: a flowing line, dots, a spiral."""
    x %= 256.0
    ly = cy + 1.4 * math.sin(TAU * x / 64.0)
    ld = abs(y - ly) / math.sqrt(1 + (1.4 * TAU / 64.0 * math.cos(TAU * x / 64.0)) ** 2)
    for k in range(4):
        dx = ((x - (48.0 + 64.0 * k) + 128.0) % 256.0) - 128.0
        ld = min(ld, math.hypot(dx, y - (cy + 4.2)) - 0.9)
    for sx in (0.0, 128.0):
        dx = ((x - sx + 128.0) % 256.0) - 128.0
        if abs(dx) < 6 and abs(y - cy) < 6:
            r = math.hypot(dx, y - cy)
            a = math.atan2(y - cy, dx)
            best = 99.0
            for turn in range(3):
                th = a + TAU * turn
                if 0 <= th <= 2.5 * math.pi:
                    best = min(best, abs(r - 0.55 * th))
            ld = min(ld, best)
    return ld


def top():
    w, h = 256, 64

    def root_(x, y):
        x %= 256.0
        r = top_root_r(x)
        v = (y - TOP_ROOT_Y) / r
        d = abs(y - TOP_ROOT_Y) - r
        z, col, sh = bark(x, clamp(v, -1.0, 1.0), 11, 1.0, 0.65)
        z += r * 0.9 * math.sqrt(max(0.0, 1 - min(1.0, v * v)))
        col = scale3(col, 1.0 - 0.2 * smoothstep(0.2, 1.0, v))
        return d, z, col, sh

    def sprouts(x, y):
        x %= 256.0
        best = NONE
        for lx, kind in TOP_LEAVES:
            dx = ((x - lx + 128.0) % 256.0) - 128.0
            if abs(dx) > 12:
                continue
            by = TOP_ROOT_Y - top_root_r(lx) + 2.0
            for sgn, ln in ((-1, 9.5 if kind else 8.0), (1, 7.0 if kind else 9.0)):
                ang = math.radians(-90.0 + sgn * 32.0)
                ca, sa = math.cos(ang), math.sin(ang)
                px, py = dx - sgn * 0.6, y - by
                s = px * ca + py * sa
                t = -px * sa + py * ca
                ld = vesica(s - ln / 2.0, t, ln / 2.0, ln * 0.24)
                if ld < best[0]:
                    q = clamp(s / ln)
                    best = (ld, 3.0 + 1.0 * clamp(-ld / 1.5) ** 0.6 - 0.3 * cover(abs(t) - 0.3, 0.5),
                            mix(LEAF, mix(LEAF, LUMEN, 0.3), q), 0.3)
        for tx, ln in TOP_THORNS:
            dx = ((x - tx + 128.0) % 256.0) - 128.0
            if abs(dx) > 8:
                continue
            by = TOP_ROOT_Y - top_root_r(tx) + 2.5
            # a thorn curving up and a little toward the light
            pts = [(0.0, by, 2.3), (-1.0, by - ln * 0.5, 1.2), (-2.8, by - ln, 0.15)]
            td, tt = sd_chain(dx, y, pts)
            if td < best[0]:
                best = (td, 3.2 + 0.8 * clamp(-td / 1.0), mix(THORN, BONE, 0.3 * tt), 0.5)
        return best

    img = layered(w, h, [
        (sprouts, dict(gain=1.0, spec=0.3, gloss=20), (0.8, 1.2, 0.9, 0.5)),
        (root_, dict(gain=1.15, spec=0.3, gloss=20), (1.2, 2.0, 1.4, 0.6)),
    ], wrap_x=True)
    # the painted mark on the root's face, glowing faintly
    for y in range(h):
        for x in range(w):
            i = y * w + x
            if img.a[i] <= 0:
                continue
            d = mark_dist(x + 0.5, y + 0.5, TOP_ROOT_Y + 1.0)
            a = 0.45 * line_light(d, 0.45, 1.6, 0.3)
            if a > 0.01:
                img.lighten(i, mix(SPORE, WHITE3, 0.15), a * img.a[i])
    return img.save("top.png")


def glowline():
    img = white(256, 64)

    def fn(x, y):
        d = mark_dist(x, y, TOP_ROOT_Y + 1.0)
        return clamp(line_light(d, 0.5, 2.4, 0.45)) * (1 - smoothstep(9.0, 14.0, abs(y - TOP_ROOT_Y - 1.0)))

    return field(img, fn).save("glowline.png")


BASE_CAPS = [(36.0, SPORE, 3.2), (44.0, LUMEN, 2.2), (150.0, VIOLET, 2.8), (220.0, SPORE, 3.0)]


def base():
    w, h = 256, 32
    ln = Noise(72101, 8, 4)

    def loam(x, y):
        x %= 256.0
        top_ = 18.0 + 1.6 * ln.fbm(x / 32.0, 0.5, 2)
        d = max(top_ - y, y - 28.0)
        z = 1.6 * clamp(min(y - top_, 28.0 - y) / 2.0) ** 0.6 + 0.6 * ln.fbm(x / 4.0, y / 4.0, 2)
        col = scale3((0.12, 0.085, 0.09), 0.9 + 0.2 * ln.fbm(x / 6.0 + 3, y / 6.0, 2))
        return d, z, col, 0.1

    def roots_(x, y):
        x %= 256.0
        best = NONE
        for k, (cy0, amp, per, ph, r) in enumerate(((15.0, 3.0, 128.0, 0.0, 5.2), (19.0, 4.0, 256.0 / 3, 1.7, 3.0))):
            cy = cy0 + amp * math.sin(TAU * x / per + ph)
            slope = amp * TAU / per * math.cos(TAU * x / per + ph)
            nrm = math.sqrt(1 + slope * slope)
            v = (y - cy) / nrm / r
            d = abs(y - cy) / nrm - r
            if d < best[0]:
                z, col, sh = bark(x * 1.5, clamp(v, -1.0, 1.0), 13 + k, 0.6, 0.5)
                # where it dives into the loam it darkens (soil on it)
                dive = smoothstep(16.0, 22.0, cy)
                z += r * 0.9 * math.sqrt(max(0.0, 1 - min(1.0, v * v))) + 2.0 * (1 - k)
                best = (d, z, mix(col, (0.12, 0.085, 0.09), 0.5 * dive), sh)
        # moss tufts on the loam
        for mxp in (12.0, 92.0, 132.0, 196.0, 244.0):
            dx = ((x - mxp + 128.0) % 256.0) - 128.0
            md = sd_ellipse(dx, y, 0.0, 19.0, 6.0, 2.2) + 1.1 * ln.fbm(x / 1.2, y / 1.2, 2)
            if md < best[0]:
                best = (md, 3.0 + 1.2 * clamp(-md / 1.5) ** 0.5 + 0.6 * ln.fbm(x / 0.8, y / 0.8, 1),
                        mix(scale3(MOSS, 0.7), LEAF, 0.35 * clamp(0.5 + ln.fbm(x / 2.0, y, 1))), 0.1)
        return best

    img = layered(w, h, [
        (loam, dict(gain=0.9, spec=0.1, gloss=16), None),
        (roots_, dict(gain=1.1, spec=0.3, gloss=20), (1.0, 1.5, 1.0, 0.55)),
    ], wrap_x=True)

    def caps(x, y):
        x %= 256.0
        for cx, col, r in BASE_CAPS:
            dx = ((x - cx + 128.0) % 256.0) - 128.0
            if abs(dx) > 8:
                continue
            foot = 15.0 + 3.0 * math.sin(TAU * cx / 128.0) - 5.0
            st = sd_segment(dx, y, 0.0, foot + 4.0, 0.3, foot - r * 0.6) - 0.8
            under = foot - r * 0.5
            cd = max(sd_ellipse(dx, y, 0.0, under, r, r * 0.75), y - under)
            if cd < st and cd < 0.8:
                return cd, mix(mix(col, WHITE3, 0.4), col, clamp((under - y) / r))
            if st < 0.8:
                return st, STEM
        return None

    layer(img, paint(w, h, caps, ss=3))
    for cx, col, r in BASE_CAPS:
        foot = 15.0 + 3.0 * math.sin(TAU * cx / 128.0) - 5.0
        for y in range(h):
            for x in range(w):
                dx = ((x + 0.5 - cx + 128.0) % 256.0) - 128.0
                dd = math.hypot(dx, y + 0.5 - foot + r * 0.5)
                g = 0.3 * math.exp(-(dd / (r * 1.6)) ** 2) * smoothstep(1.0, 6.0, y + 0.5)
                if g > 0.01:
                    i = y * w + x
                    if img.a[i] > 0:
                        img.lighten(i, col, g)
                    else:
                        img.over(i, col, g * 0.5)
    return img.save("base.png")


# --- Corners (corner_tl/tr/bl/br.png) ------------------------------------------------------------------------------------
# 64 x 64 (drawn 44): a knotted root joint (the knot centred on (22, 22)), a root running on from it toward the body along
# each side (y 22, x 22: open to the right and bottom), each corner its own: a cluster of glowing caps (top left), a thorn
# bloom (top right), a curled fern (bottom left), a cut root showing its rings (bottom right). Drawn for the top left and
# mirrored for each corner (shapes, not light).

def corners():
    s = 64
    kn = Noise(72201, 8, 8)
    for idx, (name, fx, fy) in enumerate((("corner_tl.png", False, False), ("corner_tr.png", True, False),
                                          ("corner_bl.png", False, True), ("corner_br.png", True, True))):
        def mp(x, y, fx=fx, fy=fy):
            return (s - x if fx else x), (s - y if fy else y)

        def wood(x, y, idx=idx):
            X, Y = mp(x, y)
            # the arms: tapering toward the body, the knot a lumpy swelling where they meet
            ra = 5.6 - 0.8 * clamp((X - 22.0) / 42.0)
            rb = 5.6 - 0.8 * clamp((Y - 22.0) / 42.0)
            ax = abs(Y - 22.0 - 0.6 * math.sin(X / 7.0)) - ra if X > 16 else 99.0
            ay = abs(X - 22.0 - 0.6 * math.sin(Y / 7.0)) - rb if Y > 16 else 99.0
            a = math.atan2(Y - 22.0, X - 22.0)
            kr = 11.5 + 1.5 * kn.at((a / TAU * 8) % 8, 2.0 + idx) + 0.8 * math.sin(3 * a + idx)
            kd = math.hypot(X - 22.0, Y - 22.0) - kr
            d = smin(smin(ax, ay, 4.0), kd, 4.0)
            if kd < min(ax, ay):
                # the knot: grain swirling round it
                rr = math.hypot(X - 22.0, Y - 22.0)
                z, col, sh = bark(a * 256.0 / TAU, clamp(rr / kr * 2 - 1, -1.0, 1.0), 20 + idx, 0.5, 0.6)
                z += 9.0 * math.sqrt(max(0.0, 1 - (rr / (kr + 2.0)) ** 2))
            elif ax < ay:
                v = (Y - 22.0) / ra
                z, col, sh = bark(X * 2.0, clamp(v, -1.0, 1.0), 24 + idx, 0.6, 0.5)
                z += ra * 0.9 * math.sqrt(max(0.0, 1 - min(1.0, v * v)))
            else:
                v = (X - 22.0) / rb
                z, col, sh = bark(Y * 2.0, clamp(v, -1.0, 1.0), 28 + idx, 0.6, 0.5)
                z += rb * 0.9 * math.sqrt(max(0.0, 1 - min(1.0, v * v)))
            if idx == 3:
                # a cut root's face, its rings: the history read in them
                cd = math.hypot(X - 20.0, Y - 20.0)
                if cd < 7.5:
                    ring = 0.5 + 0.5 * math.cos(TAU * (cd + 0.5 * kn.at((a / TAU * 8) % 8, 6.0)) / 1.7)
                    col = mix(scale3(HEART, 0.85), mix(HEART, BONE, 0.25), 0.6 * ring)
                    if cd < 1.2:
                        col = scale3(HEART, 0.55)
                    if cd > 6.4:
                        col = scale3(BARK, 0.8)
                    z = 11.0 + 0.3 * ring
                    sh = 0.15
            return d, z, col, sh

        def deco(x, y, idx=idx):
            X, Y = mp(x, y)
            if idx == 1:
                # a thorn bloom: thorns round a small five-petalled flower
                best = NONE
                for k in range(4):
                    a = math.radians(-200.0 + k * 62.0)
                    bx, by = 21.0 + 8.0 * math.cos(a), 21.0 + 8.0 * math.sin(a)
                    td, tt = sd_chain(X, Y, [(bx, by, 1.7), (bx + 4.0 * math.cos(a), by + 4.0 * math.sin(a), 0.9),
                                             (bx + 7.5 * math.cos(a + 0.35), by + 7.5 * math.sin(a + 0.35), 0.15)])
                    if td < best[0]:
                        best = (td, 10.0 + 0.8 * clamp(-td), mix(THORN, BONE, 0.35 * tt), 0.5)
                for k in range(5):
                    a = TAU * k / 5.0 - math.pi / 2
                    px, py = X - 21.0, Y - 21.0
                    s_ = px * math.cos(a) + py * math.sin(a)
                    t_ = -px * math.sin(a) + py * math.cos(a)
                    pd = vesica(s_ - 3.6, t_, 3.6, 2.4)
                    if pd < best[0]:
                        best = (pd, 12.0 + 1.0 * clamp(-pd), mix(mix(VIOLET, HARAN, 0.4), (0.92, 0.66, 0.86), clamp(s_ / 7)),
                                0.4)
                cd = math.hypot(X - 21.0, Y - 21.0) - 1.6
                if cd < best[0]:
                    best = (cd, 13.5, mix(AMBER, BONE, 0.3), 0.6)
                return best
            if idx == 2:
                # a curled fern rising from the knot up beside the root (drawn as it shows: bottom left, rising)
                best = NONE
                X, Y = x, y
                pts = smooth_chain([(17.0, 40.0, 1.3), (11.0, 33.0, 1.1), (8.5, 24.0, 0.9), (10.5, 17.5, 0.8)], 6)
                d, _t = sd_chain(X, Y, pts)
                cx, cy = 13.0, 15.5
                r = math.hypot(X - cx, Y - cy)
                a = math.atan2(Y - cy, X - cx)
                for turn in range(3):
                    th = (math.pi - a) % TAU + TAU * turn
                    if th < 1.9 * math.pi:
                        d = min(d, abs(r - (2.6 - 0.36 * th)) - 0.8 * (1 - th / (2.2 * math.pi)))
                for j in range(3, len(pts) - 4, 2):
                    px_, py_, _ = pts[j]
                    nx, ny = pts[j + 1][0] - pts[j - 1][0], pts[j + 1][1] - pts[j - 1][1]
                    nl = math.hypot(nx, ny) or 1.0
                    nx, ny = nx / nl, ny / nl
                    ln_ = 4.2 - 0.15 * j
                    for sgn in (-1, 1):
                        lx, ly = -ny * sgn * 0.8 + nx * 0.6, nx * sgn * 0.8 + ny * 0.6
                        qx, qy = X - px_, Y - py_
                        s_ = qx * lx + qy * ly
                        t_ = -qx * ly + qy * lx
                        d = min(d, vesica(s_ - ln_ / 2, t_, ln_ / 2, 1.1))
                if d < best[0]:
                    best = (d, 11.0 + 0.8 * clamp(-d), mix(LEAF, LUMEN, 0.35 * clamp((40.0 - Y) / 24.0)), 0.3)
                return best
            return NONE

        img = layered(s, s, [
            (wood, dict(gain=1.1, spec=0.3, gloss=20), (1.4, 1.8, 1.2, 0.6)),
            (deco, dict(gain=1.0, spec=0.4, gloss=24), (0.8, 1.2, 0.9, 0.55)),
        ])
        if idx == 0:
            # a cluster of glowing caps on the knot
            layer(img, surf(s, s, lambda x, y: cap_cluster_lit(*mp(x, y), 5.0, -1.5, 0.42), ss=3, gain=0.95, spec=0.25))
            layer(img, paint(s, s, lambda x, y: cap_glow_sample(*mp(x, y), 5.0, -1.5, 0.42), ss=3))
            for y in range(s):
                for x in range(s):
                    X, Y = mp(x + 0.5, y + 0.5)
                    dd = math.hypot(X - 16.5, Y - 10.5)
                    g = 0.3 * math.exp(-(dd / 6.0) ** 2)
                    i = y * s + x
                    if g > 0.01:
                        if img.a[i] > 0:
                            img.lighten(i, SPORE, g)
                        else:
                            img.over(i, SPORE, g * 0.6)
        img.save(name)


# --- Emblem and glow (crest.png, glow.png) --------------------------------------------------------------------------
# crest.png 128 x 128: the theme's own emblem: a cut root's cross-section showing its rings (history read in the rings),
# a glowing spiral rising from its heart into a two-leaved sprout, ringed by a thin thorned root. Centre (64, 64), within
# a radius of 58. glow.png 128: a soft, slightly irregular light (white, for ADD, tinted Spore).

def crest():
    s = 128
    cx, cy = 64.0, 64.0
    rn = Noise(72301, 8, 8)

    def disc(x, y):
        r = math.hypot(x - cx, y - cy)
        a = math.atan2(y - cy, x - cx)
        d = r - 42.0 - 0.8 * rn.at((a / TAU * 8) % 8, 1.5)
        rw = r + 1.6 * rn.fbm(x / 10.0, y / 10.0, 2)
        if r < 36.0:
            ring = 0.5 + 0.5 * math.cos(TAU * rw / (3.0 + 0.04 * r))
            col = mix(scale3(HEART, 0.62), mix(HEART, BONE, 0.2), 0.8 * ring ** 2)
            col = scale3(col, 0.92 + 0.1 * smoothstep(36.0, 0.0, r))
            # a few dry cracks out from the pith
            for k, ca in enumerate((0.7, 2.6, 4.4)):
                da = abs(((a - ca + math.pi) % TAU) - math.pi) * r
                if da < 0.9 and 6.0 < r < 26.0 + 4 * k:
                    col = mix(col, BARK_DEEP, 0.7 * (1 - da / 0.9))
            z = 6.0 + 0.25 * ring
            sh = 0.15
        else:
            v = clamp((r - 39.0) / 3.5, -1.0, 1.0)
            z, col, sh = bark(a * 256.0 / TAU * 2, v, 31, 0.5, 0.5)
            z += 6.0 + 3.0 * math.sqrt(max(0.0, 1 - v * v))
        return d, z, col, sh

    def ring_root(x, y):
        r = math.hypot(x - cx, y - cy)
        a = math.atan2(y - cy, x - cx)
        rr = 50.0 + 1.4 * math.sin(5 * a + 0.5)
        best = (abs(r - rr) - 2.4, 0.0, ROOTWOOD, 0.3)
        v = clamp((r - rr) / 2.4, -1.0, 1.0)
        z, col, sh = bark(a * 256.0 / TAU * 3, v, 33, 0.0, 0.3)
        best = (best[0], 2.6 * math.sqrt(max(0.0, 1 - v * v)) + 0.4 * z, col, sh)
        for k in range(12):
            ta = TAU * k / 12.0 + 0.26
            bx, by = cx + (rr - 0.5) * math.cos(ta), cy + (rr - 0.5) * math.sin(ta)
            ex, ey = cx + (rr + 6.5) * math.cos(ta + 0.13), cy + (rr + 6.5) * math.sin(ta + 0.13)
            td, tt = sd_chain(x, y, [(bx, by, 1.6), (ex, ey, 0.15)])
            if td < best[0]:
                best = (td, 2.8 + 0.6 * clamp(-td), mix(THORN, BONE, 0.35 * tt), 0.5)
        return best

    def sprout(x, y):
        best = NONE
        for sgn in (-1, 1):
            a = math.radians(-90.0 + sgn * 48.0)
            px, py = x - cx, y - (cy - 31.0)
            s_ = px * math.cos(a) + py * math.sin(a)
            t_ = -px * math.sin(a) + py * math.cos(a)
            d = vesica(s_ - 6.0, t_, 6.0, 2.6)
            if d < best[0]:
                best = (d, 9.0 + 1.2 * clamp(-d / 1.5) ** 0.6, mix(LEAF, LUMEN, 0.5), 0.4)
        return best

    img = layered(s, s, [
        (ring_root, dict(gain=1.05, spec=0.35, gloss=20), (1.0, 1.5, 1.2, 0.6)),
        (disc, dict(gain=1.0, spec=0.3, gloss=20), (1.2, 1.8, 1.6, 0.6)),
        (sprout, dict(gain=1.0, spec=0.4, gloss=24), (0.6, 1.0, 0.8, 0.5)),
    ])

    # the glowing spiral from the heart, up into the sprout
    def spiral_d(x, y):
        r = math.hypot(x - cx, y - cy)
        a = math.atan2(y - cy, x - cx)
        best = 99.0
        for turn in range(4):
            th = (a + math.pi / 2) % TAU + TAU * turn
            if th <= 3.0 * TAU:
                best = min(best, abs(r - (1.2 + 1.55 * th)))
        best = min(best, sd_segment(x, y, cx, cy - 30.4, cx, cy - 25.0))
        return best

    for y in range(s):
        for x in range(s):
            i = y * s + x
            d = spiral_d(x + 0.5, y + 0.5)
            a = line_light(d, 0.55, 2.0, 0.4)
            if a > 0.01:
                if img.a[i] > 0:
                    img.lighten(i, mix(SPORE, WHITE3, 0.25 * a), 0.9 * a)
                else:
                    img.over(i, SPORE, 0.5 * a)
    glow_at(img, cx, cy, 4.0, 0.45, mix(SPORE, WHITE3, 0.5), cut=9.0)
    return img.save("crest.png")


def glow():
    s = 128
    img = white(s, s)
    n = Noise(72401, 8, 8)

    def fn(x, y):
        wx = x + 4.0 * n.fbm(x / 18.0, y / 18.0, 2)
        wy = y + 4.0 * n.fbm(x / 18.0 + 3.0, y / 18.0 + 5.0, 2)
        d = math.hypot(wx - 64, wy - 64)
        return math.exp(-(d / 22.0) ** 2) * (0.9 + 0.1 * n.fbm(x / 8.0, y / 8.0, 1)) \
            * (1 - smoothstep(44.0, 58.0, math.hypot(x - 64, y - 64)))

    return field(img, fn).save("glow.png")


# --- The feather (grove.png, grove_glow.png, bat.png, seeds.png) --------------------------------------------------------
# grove.png 128: at the foot of the feather a grove of tall glowing mushrooms and ferns on a mossy mound (drawn x 8 to
# 116, its foot at y 120); grove_glow.png the caps' light alone on the same canvas (white, for ADD, Pulse). bat.png 128:
# a small bat flitting, wings spread (x 14 to 114, y 34 to 92), facing left. seeds.png 128: a few tiny glowing seeds high
# in the canvas (y 6 to 60; white, for ADD).

GROVE = [  # foot (x, y), cap centre (x, y), cap half width, cap height, colour
    ((44.0, 118.0), (36.0, 40.0), 15.0, 11.0, SPORE),
    ((68.0, 119.0), (72.0, 62.0), 11.0, 8.0, mix(SPORE, VIOLET, 0.55)),
    ((90.0, 119.0), (95.0, 82.0), 8.5, 6.0, LUMEN),
    ((24.0, 119.0), (19.0, 88.0), 7.0, 5.0, mix(SPORE, LUMEN, 0.5)),
    ((106.0, 119.0), (108.0, 100.0), 4.5, 3.4, VIOLET),
]
FERNS = [((54.0, 117.0), (40.0, 74.0), (22.0, 70.0)), ((80.0, 118.0), (92.0, 92.0), (112.0, 86.0))]


def grove_lit(x, y):
    best = NONE
    # the mound
    mn = Noise(72501, 8, 8)
    md = max(sd_ellipse(x, y, 64.0, 126.0, 58.0, 12.0) + 1.2 * mn.fbm(x / 6.0, y / 6.0, 2), y - 124.0)
    if md < best[0]:
        best = (md, 3.0 * clamp(-md / 3.0) ** 0.5 + 0.8 * mn.fbm(x / 2.0, y / 2.0, 2),
                mix(mix(scale3(MOSS, 0.6), (0.12, 0.09, 0.10), smoothstep(112.0, 124.0, y)), LEAF,
                    0.15 * clamp(0.5 + mn.fbm(x / 3.0, y / 3.0, 1))), 0.1)
    # stems: tall, slender, a little bowed
    for (fx, fy), (cx, cy), hw, hh, _ in GROVE:
        mx_ = (fx + cx) / 2.0 + 3.0 * (1 if cx < fx else -1)
        pts = [(fx, fy, 1.2 + hw * 0.14), (mx_, (fy + cy) / 2.0, 0.9 + hw * 0.1), (cx, cy + hh * 0.3, 0.8 + hw * 0.08)]
        d, t = sd_chain(x, y, smooth_chain(pts, 6))
        if d < best[0]:
            best = (d, 4.0 + 1.4 * clamp(-d / 1.5) ** 0.5, mix(STEM, HARAN, 0.35 * t + 0.2), 0.3)
    # ferns: an arching frond with leaflets, its end curled
    for (bx, by), (mx_, my_), (ex, ey) in FERNS:
        pts = smooth_chain([(bx, by, 1.1), (mx_, my_, 0.8), (ex, ey, 0.45)], 8)
        d, t = sd_chain(x, y, pts)
        for j in range(2, len(pts) - 2, 2):
            px_, py_, _ = pts[j]
            nx, ny = pts[j + 1][0] - pts[j - 1][0], pts[j + 1][1] - pts[j - 1][1]
            nl = math.hypot(nx, ny) or 1.0
            nx, ny = nx / nl, ny / nl
            ln = 6.5 * (1 - j / len(pts)) + 2.0
            for sgn in (-1, 1):
                ax, ay = -ny * sgn, nx * sgn
                lx, ly = ax * 0.8 + nx * 0.6, ay * 0.8 + ny * 0.6
                ll = math.hypot(lx, ly)
                lx, ly = lx / ll, ly / ll
                qx, qy = x - px_, y - py_
                s_ = qx * lx + qy * ly
                t_ = -qx * ly + qy * lx
                d = min(d, vesica(s_ - ln / 2, t_, ln / 2, 1.3))
        if d < best[0]:
            best = (d, 3.0 + 1.0 * clamp(-d), mix(scale3(MOSS, 0.9), LEAF, 0.6), 0.25)
    return best


def grove_cap(x, y):
    for (fx, fy), (cx, cy), hw, hh, col in GROVE:
        under = cy + 2.0 - 1.6 * ((x - cx) / hw) ** 2
        d = max(sd_ellipse(x, y, cx, cy + 1.5, hw, hh), y - under)
        if d < 1.2:
            v = clamp((under - y) / (hh + 1.5))
            c = mix(scale3(col, 0.5), col, smoothstep(0.0, 0.9, 1 - v))
            c = mix(c, mix(col, WHITE3, 0.6), 0.65 * math.exp(-((under - y) / 1.6) ** 2))
            c = scale3(c, 0.88 + 0.24 * clamp(-(x - cx) / hw * 0.5 - (y - cy) / hh * 0.5))
            for j in range(5):
                sx = cx + hw * 0.62 * math.cos(0.8 + j * 1.25)
                sy = cy - hh * (0.15 + 0.12 * (j % 3))
                c = mix(c, mix(col, WHITE3, 0.7), 0.5 * cover(math.hypot(x - sx, y - sy) - hw * 0.08, 0.6))
            return d, c
    return None


def grove():
    img = surf(128, 128, grove_lit, ss=2, gain=1.0, spec=0.25, gloss=18)
    layer(img, paint(128, 128, grove_cap, ss=3))
    # the caps light what is under and round them, a little
    for (fx, fy), (cx, cy), hw, hh, col in GROVE:
        for y in range(128):
            for x in range(128):
                dd = math.hypot((x + 0.5 - cx) / (hw * 1.3), (y + 0.5 - cy - hh) / (hh * 2.4))
                g = 0.3 * math.exp(-dd * dd)
                i = y * 128 + x
                if g > 0.01 and img.a[i] > 0:
                    img.lighten(i, col, g)
    # fade the mound out at its ends
    for y in range(128):
        for x in range(128):
            i = y * 128 + x
            img.a[i] *= smoothstep(4.0, 14.0, x + 0.5) * (1 - smoothstep(114.0, 124.0, x + 0.5))
    return img.save("grove.png")


def grove_glow():
    img = white(128, 128)

    def fn(x, y):
        a = 0.0
        for (fx, fy), (cx, cy), hw, hh, col in GROVE:
            dd = math.hypot((x - cx) / hw, (y - cy - hh * 0.2) / (hh * 1.1))
            a = max(a, 0.75 * math.exp(-(dd / 0.75) ** 2) + 0.25 * math.exp(-(dd / 1.6) ** 2))
        return clamp(a) * (1 - smoothstep(56.0, 63.0, math.hypot(x - 64, y - 64)))

    return field(img, fn).save("grove_glow.png")


def bat():
    """Seen from below as it flits: wings spread, their fingers fanning a scalloped membrane, ears up, dusky fur."""
    s = 128

    def sample(x, y):
        body_ = sd_ellipse(x, y, 64.0, 62.0, 6.0, 11.0)
        head = math.hypot(x - 64.0, y - 48.0) - 5.6
        ears = min(sd_poly(x, y, [(58.5, 46.0), (61.5, 44.0), (57.5, 35.0)]), sd_poly(x, y, [(69.5, 46.0), (66.5, 44.0), (70.5, 35.0)]))
        d = smin(smin(body_, head, 2.4), ears, 1.2)
        wing = 99.0
        for sgn in (-1, 1):
            # the arm to the wrist, then fingers fanning out; the membrane between them, scalloped
            wx, wy = 64.0 + sgn * 26.0, 50.0
            tips = [(64.0 + sgn * 50.0, 44.0), (64.0 + sgn * 47.0, 62.0), (64.0 + sgn * 36.0, 74.0), (64.0 + sgn * 18.0, 76.0)]
            poly = [(64.0 + sgn * 4.0, 54.0), (wx, wy - 2.0)] + tips + [(64.0 + sgn * 6.0, 70.0)]
            w_ = sd_poly(x, y, poly)
            # scallops on the trailing edge, between the fingers
            for k in range(len(tips) - 1):
                ax, ay = tips[k]
                bx, by = tips[k + 1]
                mx_, my_ = (ax + bx) / 2.0 - sgn * 2.0, (ay + by) / 2.0 - 1.0
                rr = math.hypot(bx - ax, by - ay) * 0.36
                w_ = max(w_, -(math.hypot(x - mx_, y - my_) - rr))
            for tx, ty in tips:
                w_ = min(w_, sd_segment(x, y, wx, wy, tx, ty) - 0.8)
            w_ = min(w_, sd_segment(x, y, 64.0 + sgn * 4.0, 54.0, wx, wy) - 1.4)
            wing = min(wing, w_)
        d = smin(d, wing, 1.2)
        z = 2.6 * clamp(-d / 3.0) ** 0.6
        col = (0.20, 0.16, 0.24)
        if wing < body_ and wing < head:
            col = mix((0.25, 0.19, 0.28), (0.34, 0.26, 0.36), smoothstep(64.0, 76.0, y))
            fd = 99.0
            for sgn in (-1, 1):
                wx, wy = 64.0 + sgn * 26.0, 50.0
                for tx, ty in [(64.0 + sgn * 50.0, 44.0), (64.0 + sgn * 47.0, 62.0), (64.0 + sgn * 36.0, 74.0),
                               (64.0 + sgn * 18.0, 76.0)]:
                    fd = min(fd, sd_segment(x, y, wx, wy, tx, ty))
            z += 0.6 * cover(fd - 0.6, 0.6)
        else:
            col = mix(HARAN, (0.30, 0.24, 0.32), 0.6)
        # its eyes, a faint Spore glint
        for ex in (61.5, 66.5):
            col = mix(col, mix(SPORE, WHITE3, 0.3), cover(math.hypot(x - ex, y - 48.5) - 1.0, 0.6))
        return d, z, col, 0.2

    return surf(s, s, sample, ss=3, gain=1.0, spec=0.2).save("bat.png")


SEEDS = [(30.0, 18.0, 1.0), (58.0, 10.0, 0.7), (96.0, 26.0, 0.85), (16.0, 44.0, 0.6), (74.0, 40.0, 0.55),
         (110.0, 52.0, 0.5)]


def seeds():
    img = white(128, 128)

    def fn(x, y):
        a = 0.0
        for sx, sy, k in SEEDS:
            dd = math.hypot(x - sx, y - sy)
            # a seed and its faint tuft of fluff above it
            a += k * (0.95 * math.exp(-(dd / 1.2) ** 2) + 0.25 * math.exp(-(dd / 3.4) ** 2))
            for j in range(5):
                ang = math.radians(-90.0 + (j - 2) * 28.0)
                fd = sd_segment(x, y, sx, sy - 1.0, sx + 4.0 * k * math.cos(ang), sy - 1.0 + 4.0 * k * math.sin(ang))
                a += 0.28 * k * math.exp(-(fd / 0.35) ** 2)
        return clamp(a)

    return field(img, fn).save("seeds.png")


# --- Small lights (mote.png, glint.png, flake.png, ember.png) ---------------------------------------------------------

def mote():
    img = white(32, 32)

    def fn(x, y):
        d = math.hypot(x - 16, y - 16)
        return (math.exp(-(d / 2.6) ** 2) + 0.45 * math.exp(-(d / 6.5) ** 2)) * (1 - smoothstep(12.0, 15.0, d))

    return field(img, fn).save("mote.png")


def glint():
    return star(32, 9.0, 1.6, (0.12, 5.0)).save("glint.png")


def ember():
    """32: a fleck of fungal light: a bright point and a soft halo, a faint four-point twinkle."""
    return star(32, 6.0, 1.4, (0.3, 4.0), rays=0.5, diag=0.0, cut=14.0).save("ember.png")


def flake():
    """32: a speck of dust: a small irregular soft blot, brighter at its top left (white, for tinting)."""
    img = white(32, 32)
    n = Noise(72601, 8, 8)

    def fn(x, y):
        X, Y = x - 16.0, y - 16.0
        r = math.hypot(X, Y)
        a = math.atan2(Y, X)
        edge = 5.0 + 1.6 * n.at(a / TAU * 8 % 8, 1.5) + 0.8 * math.sin(3 * a + 0.7)
        return clamp(cover(r - edge, 1.6) * (0.7 + 0.3 * clamp(-(X + Y) / 8.0 + 0.5))
                     + 0.1 * math.exp(-(r / 8.0) ** 2)) * (1 - smoothstep(12.5, 15.5, r))

    return field(img, fn).save("flake.png")


# --- Controls (tab.png, tab_selected.png, button*.png, edge.png, line.png) ------------------------------------------------

def tab_outer(x, y):
    # rounded at the end that sticks out (the left), square where it meets the bag
    return sd_box(x, y, 66.0, 16.0, 65.0, 15.0, 0.0) if x > 12.0 else sd_box(x, y, 66.0, 16.0, 65.0, 15.0, 9.0)


def tabs():
    def wood_(x, y, lift=1.0):
        z, col, sh = bark(x * 2.0, clamp((y - 16.0) / 13.0, -1.0, 1.0), 41, 0.0)
        col = scale3(mix(col, (0.12, 0.09, 0.11), 0.55), lift * (1.0 - 0.15 * (y - 16) / 16))
        return col, 0.35 * z

    img = plate_img(128, 32, tab_outer, wood_, rim=lambda x, y: scale3(THORN, 0.7), rim_w=1.3, spec=0.2)
    img.save("tab.png")

    def chosen(x, y):
        col, z = wood_(x, y, 1.35)
        col = mix(col, HARAN, 0.12)
        line_ = abs(y - 26.5) - 0.7
        if x > 12.0:
            a = line_light(max(0.0, line_ + 0.7), 0.6, 1.8, 0.35)
            col = mix(col, mix(SPORE, WHITE3, 0.2), a)
        return col, z

    sel = plate_img(128, 32, tab_outer, chosen, bevel=2.6, rim=lambda x, y: mix(THORN, SPORE, 0.35), rim_w=1.4, spec=0.3)
    # a glowing dot at its tip
    for y in range(32):
        for x in range(32):
            i = y * 128 + x
            dd = math.hypot(x + 0.5 - 14.0, y + 0.5 - 16.0)
            g = 0.95 * math.exp(-(dd / 1.8) ** 2) + 0.3 * math.exp(-(dd / 4.0) ** 2)
            if g > 0.01 and sel.a[i] > 0:
                sel.lighten(i, mix(SPORE, WHITE3, 0.3), g)
    return sel.save("tab_selected.png")


def button_outer(x, y):
    return sd_box(x, y, 64.0, 16.0, 63.5, 15.5, 5.0)


def buttons():
    for name, col, rim in (("button.png", (0.50, 0.34, 0.24), mix(SPORE, HEART, 0.45)),
                           ("button_plain.png", (0.20, 0.14, 0.15), scale3(THORN, 0.75)),
                           ("button_danger.png", (0.56, 0.16, 0.20), mix(DANGER, BONE, 0.3))):
        def colfn(x, y, col=col):
            # grain along it: the same in every column of the middle (it stretches)
            g = math.sin(TAU * y / 5.3) * 0.5 + math.sin(TAU * y / 2.1 + 1.0) * 0.25
            c = scale3(col, (1.0 - 0.16 * (y - 16) / 16) * (1.0 + 0.05 * g))
            return c, 0.15 * g

        img = plate_img(128, 32, button_outer, colfn, bevel=2.6, rim=lambda x, y, rim=rim: rim, rim_w=1.4, spec=0.3)
        img.save(name)


def line():
    w, h = 64, 16
    img = white(w, h)

    def fn(x, y):
        d = abs(y - 8.0)
        a = cover(d - 0.6, 0.6) + 0.3 * math.exp(-(d / 2.0) ** 2)
        for c in (16.0, 48.0):
            # a small dot above and below the line, as the painted mark has
            for sy in (-3.4, 3.4):
                dd = math.hypot(x - c - (sy * 0.5), y - 8.0 - sy)
                a += 0.9 * math.exp(-(dd / 0.9) ** 2)
        return clamp(a)

    return field(img, fn).save("line.png")


def edge():
    w, h = 64, 16
    img = white(w, h)
    n1, n2 = Noise(72701, 16, 4), Noise(72702, 32, 8)

    def fn(x, y):
        depth = 5.0 + 3.0 * n1.fbm(x / 4, 0.5, 2)
        a = clamp(1 - y / depth) ** 1.4 * (0.85 + 0.15 * n2.fbm(x / 2, y / 2, 2))
        a += 0.25 * math.exp(-(y / (depth * 1.4)) ** 2)
        return clamp(a) * (1 - smoothstep(10.0, 15.5, y))

    return field(img, fn).save("edge.png")


# --- Checks ---------------------------------------------------------------------------------------------------------

FILES = {"body.png": (256, 256), "frame.png": (64, 256), "frame_outer.png": (64, 256), "top.png": (256, 64),
         "glowline.png": (256, 64), "base.png": (256, 32), "corner_tl.png": (64, 64), "corner_tr.png": (64, 64),
         "corner_bl.png": (64, 64), "corner_br.png": (64, 64), "crest.png": (128, 128), "glow.png": (128, 128),
         "grove.png": (128, 128), "grove_glow.png": (128, 128), "bat.png": (128, 128), "seeds.png": (128, 128),
         "mote.png": (32, 32), "glint.png": (32, 32), "ember.png": (32, 32), "flake.png": (32, 32),
         "spore.png": (32, 32), "tab.png": (128, 32), "tab_selected.png": (128, 32), "button.png": (128, 32),
         "button_plain.png": (128, 32), "button_danger.png": (128, 32), "edge.png": (64, 16), "line.png": (64, 16),
         "root.png": (256, 64), "tip.png": (64, 64), "vine.png": (256, 32), "bloom.png": (512, 128),
         "cap.png": (64, 64), "halo.png": (128, 128), "thread.png": (128, 16), "soil.png": (256, 256),
         "crumb.png": (32, 32), "leaf.png": (64, 64), "rot.png": (256, 256)}

WHITE = ["glowline.png", "glow.png", "grove_glow.png", "seeds.png", "mote.png", "glint.png", "ember.png", "flake.png",
         "spore.png", "halo.png", "thread.png", "rot.png", "edge.png", "line.png"]


def check_engine():
    """The engine's canvas geometry: the root's band and seam, the tip's base and point, the vine and thread seams, the
    bloom's four frames and stem point, the cap's and leaf's base, the soil and rot tiling, the halo's irregular edge."""
    ok = True
    # the root: seamless across, opaque in its band, soft and gone at its top and bottom
    ok &= check_seam("root.png", True)
    w, h, px = read_rgba("root.png")
    band = min(px[y * w + x][3] for y in range(ROOT_BAND[0], ROOT_BAND[1] + 1) for x in range(w))
    rim = max(px[y * w + x][3] for y in list(range(0, 6)) + list(range(58, 64)) for x in range(w))
    soft = [px[y * w + 100][3] for y in range(4, 12)]
    ok &= report("root.png opaque from row %d to %d (least alpha %d), clear in rows 0-5 and 58-63 (most %d), soft between %s"
                 % (ROOT_BAND[0], ROOT_BAND[1], band, rim, soft), band == 255 and rim <= 10 and soft == sorted(soft))
    # the tip: its base at the left edge middle as tall as the root's band, its point at TIP_END, clear elsewhere
    w, h, px = read_rgba("tip.png")
    col0 = [px[y * w][3] for y in range(h)]
    base_band = [y for y in range(h) if col0[y] == 255]
    ok &= report("tip.png base at the left edge: opaque rows %d to %d (the root's band %d to %d)" % (
        min(base_band), max(base_band), ROOT_BAND[0], ROOT_BAND[1]),
        col0[32] == 255 and abs(min(base_band) - ROOT_BAND[0]) <= 1 and abs(max(base_band) - ROOT_BAND[1]) <= 1)
    rw, rh, rpx = read_rgba("root.png")
    diff = []
    for y in range(ROOT_BAND[0], ROOT_BAND[1] + 1):
        mean = [sum(rpx[y * rw + x][c] for x in range(rw)) / rw for c in range(3)]
        diff.append(sum(abs(px[y * w][c] - mean[c]) for c in range(3)) / 3)
    ok &= report("tip.png its base's colour against root.png's mean, row by row: mean difference %.1f, most %.1f" % (
        sum(diff) / len(diff), max(diff)), sum(diff) / len(diff) <= 14 and max(diff) <= 40)
    near = opaque_near(px, w, 0, TIP_END[0], TIP_END[1], 6, 120)
    ok &= report("tip.png its point within %.1f of TIP_END (%.0f, %.0f)" % (near, TIP_END[0], TIP_END[1]), near <= 2.5)
    ok &= check_edges("tip.png", ("left",))
    # the vine and the thread: seamless across, clear at top and bottom
    for name in ("vine.png", "thread.png"):
        ok &= check_seam(name, True)
        ok &= check_edges(name, ("left", "right"))
    # the bloom: four different frames, each with its stem at BLOOM_STEM, nothing touching a frame's edge
    w, h, px = read_rgba("bloom.png")
    sigs = []
    for f in range(4):
        x0 = f * 128
        near = opaque_near(px, w, x0, BLOOM_STEM[0] * 128, BLOOM_STEM[1] * 128, 6)
        drawn = sum(1 for y in range(h) for x in range(128) if px[y * w + x0 + x][3] > 128)
        ok &= report("bloom.png frame %d stem within %.1f of (%.0f, %.0f), %d pixels drawn" % (
            f + 1, near, BLOOM_STEM[0] * 128, BLOOM_STEM[1] * 128, drawn), near <= 2.0)
        sigs.append(drawn)
    ok &= report("bloom.png opens frame by frame (drawn %s)" % sigs, sigs == sorted(sigs) and len(set(sigs)) == 4)
    ok &= check_edges("bloom.png", (), 10, 4)
    # the cap cluster and the leaf: drawn at their base
    for name, (bx, by) in (("cap.png", CAP_BASE), ("leaf.png", LEAF_BASE)):
        w, h, px = read_rgba(name)
        near = opaque_near(px, w, 0, bx * w, by * h, 6)
        ok &= report("%s base within %.1f of (%.0f, %.0f)" % (name, near, bx * w, by * h), near <= 2.0)
        ok &= check_edges(name, ("bottom",))
    # soil: seamless both ways and opaque; rot: seamless both ways, from nothing to whole
    for name in ("soil.png", "rot.png"):
        ok &= check_seam(name, True)
        ok &= check_seam(name, False)
    ok &= check_opaque("soil.png")
    w, h, px = read_rgba("rot.png")
    al = [p[3] for p in px]
    mean = sum(al) / len(al) / 255
    ok &= report("rot.png alpha from %d to %d, mean %.2f" % (min(al), max(al), mean),
                 min(al) <= 5 and max(al) >= 250 and 0.25 < mean < 0.65)
    # the halo: soft and irregular, gone well inside its canvas
    w, h, px = read_rgba("halo.png")
    radii = []
    for k in range(16):
        a = TAU * k / 16
        r = 0
        while r < 63 and px[int(64 + r * math.sin(a)) * w + int(64 + r * math.cos(a))][3] > 60:
            r += 1
        radii.append(r)
    ok &= report("halo.png irregular: radius round it %d to %d" % (min(radii), max(radii)), max(radii) - min(radii) >= 5)
    for name in ("halo.png", "spore.png", "crumb.png"):
        ok &= check_edges(name)
    return ok


def check():
    ok = check_files()
    for name, ways in (("body.png", (True, False)), ("frame.png", (False,)), ("frame_outer.png", (False,)),
                       ("top.png", (True,)), ("glowline.png", (True,)), ("base.png", (True,)), ("line.png", (True,)),
                       ("edge.png", (True,))):
        for across in ways:
            ok &= check_seam(name, across)
    for name in ("crest.png", "glow.png", "mote.png", "glint.png", "ember.png", "flake.png", "grove.png",
                 "grove_glow.png", "bat.png", "seeds.png"):
        ok &= check_edges(name)
    for name, sides in (("top.png", ("left", "right")), ("glowline.png", ("left", "right")),
                        ("base.png", ("left", "right")), ("frame.png", ("top", "bottom")),
                        ("frame_outer.png", ("top", "bottom")), ("line.png", ("left", "right")),
                        ("edge.png", ("left", "right", "top")),
                        # the corners' roots run on past the file's edges toward the body (into the side and top pieces)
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


MAKERS = [root, tip, vine, bloom, cap, spore, halo, thread, soil, crumb, leaf, rot, body, frame, top, glowline, base,
          corners, crest, glow, grove, grove_glow, bat, seeds, mote, glint, ember, flake, tabs, buttons, line, edge]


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
