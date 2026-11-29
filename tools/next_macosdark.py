#!/usr/bin/env python3
# Makes the MacOS - Dark theme's art (a BetterBags Next theme): a modern desktop window in dark mode, the dark sibling
# of MacOS - Light (tools/next_macoslight.py), on the same geometry: a deep graphite body with a barely-there blur of
# deep colour (indigo, plum, teal) glowing through it, an elevated graphite title bar with a dark separator at its foot,
# the dark-mode double edge (a near-black 1-pixel outline and a faint white 1-pixel inner border) with rounded corners,
# a deeper soft shadow, three round title-bar lights with a subtle dark rim, a translucent dark sidebar with rounded rows
# (the chosen one an accent pill), a dark frosted desktop widget card holding a night landscape of soft colour waves
# under a few stars, dim orbs; and the engines' art (the window as a 9-slice source, its shadow as a 9-slice source, a
# smoky dark Dock shelf, four generic rounded-square app icons, a running dot, a soft glow, a four-point twinkle, a mote;
# for the Expose open a heavily blurred body, a dark vignette veil and a generic dark ghost window; for the genie's
# close a soft glowing streak). No logo, copied icon, wallpaper, system font or product name is drawn: every shape is
# the theme's own reading of the style (see themes/next/MacOSDark.lua for the research quoted and what is this theme's
# own). Lit from the top (left), supersampled. Every random source is seeded: runs are byte-identical. Standard library
# only; the shared helpers (PNG, noise, shading, checks) are tools/next_aeroglass.py's, copied.
#
# The chrome geometry is MacOS - Light's, unchanged (the checks compare it with textures/next/MacOSLight/), in theme
# units, for a body W x H:
#   the window is the body grown 12 on its inner side, 12 on its outer side and 12 below it; its title bar is the body's
#   own top 28 rows (a 1-unit dark separator at its foot, row 27); its four outer corners are rounded, radius 10; a
#   1-unit near-black outline runs round it and a 1-unit faint white line inside that, all round. The side and bottom
#   bands are the body's own colour (opaque), so the window reads borderless: the body and its bands are one surface.
#   window.png (256 x 256, one pixel a unit) is that window as a 9-slice source: Left 12, Right 12, Top 28, Bottom 12;
#   its interior (12..244 across, 28..244 down) is the body's colour, opaque. The theme places the same bands as
#   ornaments: top.png over the body's top 28 (Y 0), the corners' top pieces 12 x 28 beside it outside the body,
#   frame.png / frame_outer.png 12 wide outside the body's sides from 28 down, base.png 12 tall under the body, the
#   bottom corners 12 x 12.
#   shadow.png (256 x 256) is the window's soft shadow as a 9-slice source, margins 68 (the window's edge 48 in from the
#   file's sides, its corners rounded 20 pixels), clear inside; the shadow falls off outward over the 48 pixels,
#   stronger and wider below than above, deeper than Light's. The theme draws it at half size (24 units out).
#   ghost.png (256 x 256) is a generic dark window as a 9-slice source: Left 64, Right 12, Top 28, Bottom 12 (its three
#   unlit grey title-bar dots and a faint sidebar strip lie in the left slices, so nothing stretches out of shape).
# Run from the addon's root:
#   python3 tools/next_macosdark.py                (everything, then the checks)
#   python3 tools/next_macosdark.py window shadow  (only those)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "MacOSDark")
LIGHT_OUT = os.path.join("textures", "next", "MacOSLight")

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




# --- Palette (the theme's names: themes/next/MacOSDark.lua) ----------------------------------------------------------

WINDOW = (0.118, 0.118, 0.125)
SIDEBAR = (0.16, 0.16, 0.17)
BAR = (0.17, 0.17, 0.18)
BAR_TOP = (0.195, 0.195, 0.205)
HAIRLINE = (0.0, 0.0, 0.0)          # the outer 1-pixel edge
FOOT = (0.045, 0.045, 0.05)         # the title bar's separator at its foot
INNER = 0.13                         # the faint white inner border: white at this strength over what is under it
SEPARATOR = (0.26, 0.26, 0.28)
TEXT = (0.92, 0.92, 0.94)
ACCENT = (0.04, 0.52, 1.0)
ACCENT_HI = (0.24, 0.64, 1.0)
ACCENT_RIM = (0.0, 0.30, 0.66)
RED = (0.96, 0.24, 0.25)
YELLOW = (0.96, 0.76, 0.05)
GREEN = (0.19, 0.74, 0.33)
WHITE3 = (1.0, 1.0, 1.0)
BLACK = (0.0, 0.0, 0.0)
# Deep colours: what glows through the graphite, the night widget's waves.
D_INDIGO = (0.24, 0.22, 0.60)
D_PLUM = (0.44, 0.18, 0.44)
D_TEAL = (0.08, 0.38, 0.44)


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


# --- The chrome: one function for every band -------------------------------------------------------------------------

CAP, SIDE, BOT, RAD = 28, 12, 12, 10


def chrome(u, v, W, H, body=None):
    """The dark window's frame of a window W x H units at (u, v) (y down): (colour, alpha); None outside it; "in"
    inside its interior (below the title bar, inside the bands)."""
    d_out = sd_box(u, v, W * 0.5, H * 0.5, W * 0.5, H * 0.5, RAD)
    if d_out > 0:
        return None
    e = -d_out
    ix0, ix1, iy0, iy1 = SIDE, W - SIDE, CAP, H - BOT
    d_in = sd_box(u, v, (ix0 + ix1) * 0.5, (iy0 + iy1) * 0.5, (ix1 - ix0) * 0.5, (iy1 - iy0) * 0.5)
    if d_in <= 0:
        return "in"
    # the near-black outline all round
    if e < 1.0:
        return HAIRLINE, 0.9
    if v < CAP:
        # the title bar: elevated graphite, a breath lighter at its top (the light from above), a dark separator at its
        # foot, the faint white inner border inside the outline (a touch stronger along the top, facing the light)
        if v >= CAP - 1:
            return FOOT, 1.0
        col = mix(BAR_TOP, BAR, smoothstep(0.0, CAP - 1.0, v))
        if e < 2.0:
            col = mix(col, WHITE3, INNER + (0.07 if v < 2.0 else 0.0))
        return col, 1.0
    # the side and bottom bands: the body's own colour, the faint white inner border inside the outline
    col = body or WINDOW
    if e < 2.0:
        col = mix(col, WHITE3, INNER * 0.8)
    return col, 1.0


def chrome_piece(name, wpx, hpx, u0, u1, v0, v1, W=4096.0, H=4096.0, ss=3):
    """A rest piece: the window's bands from u0..u1, v0..v1 of a large window (so corners and tiles come out as the
    engine's window.png draws them), wpx x hpx pixels."""
    su, sv = (u1 - u0) / wpx, (v1 - v0) / hpx

    def fn(x, y):
        s = chrome(u0 + x * su, v0 + y * sv, W, H)
        return None if s is None or s == "in" else s

    return render(wpx, hpx, fn, ss).save(name)


# --- Body (body.png), its blur (blur.png) ----------------------------------------------------------------------------

def graphite(strength=1.0):
    """The body's field: deep graphite with an extremely soft blur of deep colour behind it (indigo, plum, teal),
    seamless both ways, opaque, brought to the theme's Window colour on average; strength scales the colour."""
    n1, n2, n3, n4 = Noise(7101, 4, 4), Noise(7102, 4, 4), Noise(7103, 4, 4), Noise(7104, 64, 64)
    img = Image(256, 256)
    for y in range(256):
        for x in range(256):
            u, v = x / 64.0, y / 64.0
            b = smoothstep(-0.1, 0.7, n1.fbm(u, v, 2))
            vi = smoothstep(0.0, 0.75, n2.fbm(u + 1.3, v + 2.1, 2))
            pe = smoothstep(0.05, 0.8, n3.fbm(u + 2.7, v + 0.6, 2))
            c = WINDOW
            c = mix(c, D_INDIGO, 0.11 * strength * b)
            c = mix(c, D_PLUM, 0.08 * strength * vi)
            c = mix(c, D_TEAL, 0.08 * strength * pe)
            grain = 0.0035 * n4.at(x / 2.0, y / 2.0) if strength <= 1.0 else 0.0
            i = y * 256 + x
            img.r[i], img.g[i], img.b[i], img.a[i] = c[0] + grain, c[1] + grain, c[2] + grain, 1.0
    return img


def to_window(img):
    n = img.w * img.h
    for ch, want in ((img.r, WINDOW[0]), (img.g, WINDOW[1]), (img.b, WINDOW[2])):
        k = want / (sum(ch) / n)
        for i in range(n):
            ch[i] = clamp(ch[i] * k)
    return img


def body():
    return to_window(graphite()).save("body.png")


def blur_():
    """The body out of focus (Expose's window before it comes into focus): the same field with its colour a little
    much stronger (a transient bloom of colour, so the focus reads as it sharpens), blurred heavily (seamless both ways), opaque, the Window colour on average."""
    img = graphite(7.0)
    for ch in ("r", "g", "b"):
        setattr(img, ch, blur(getattr(img, ch), 256, 256, 9.0, True, True))
    return to_window(img).save("blur.png")


blur_.__name__ = "blur"


# --- Frame bands (frame.png, frame_outer.png, top.png, base.png, corners) ----------------------------------------------

def frame():
    chrome_piece("frame.png", 64, 256, 0.0, 12.0, 1024.0 + CAP, 1152.0 + CAP)
    chrome_piece("frame_outer.png", 64, 256, 4096.0 - 12.0, 4096.0, 1024.0 + CAP, 1152.0 + CAP)


def top():
    chrome_piece("top.png", 256, 64, 1024.0 + SIDE, 1152.0 + SIDE, 0.0, 28.0)


def base():
    chrome_piece("base.png", 256, 32, 1024.0 + SIDE, 1152.0 + SIDE, 4096.0 - 12.0, 4096.0)


def corners():
    chrome_piece("corner_tl.png", 64, 64, 0.0, 12.0, 0.0, 28.0, ss=4)
    chrome_piece("corner_tr.png", 64, 64, 4096.0 - 12.0, 4096.0, 0.0, 28.0, ss=4)
    chrome_piece("corner_bl.png", 64, 64, 0.0, 12.0, 4096.0 - 12.0, 4096.0, ss=4)
    chrome_piece("corner_br.png", 64, 64, 4096.0 - 12.0, 4096.0, 4096.0 - 12.0, 4096.0, ss=4)


# --- The shadow (shadow.png) ------------------------------------------------------------------------------------------

SH_M = 48.0          # how far the shadow reaches out from the window's edge, every side (as Light's)
SH_R = 20.0          # the window's corner radius in the file (10 units at the half size the theme draws it)
SH_SLICE = SH_M + SH_R   # the slice margins: the window's rounded corners lie wholly in the corner slices


def shadow_alpha(x, y):
    """The window's soft shadow at (x, y) of the 256 file: strength and spread by side (light from above: weak and
    tight above, medium on the sides, strong and wide below), deeper and wider than Light's (a dark window casts a
    stronger shadow), blended through the corners so every middle slice is the same along its length."""
    d = sd_box(x, y, 128.0, 128.0, 80.0, 80.0, SH_R)
    dl, dr = max(0.0, SH_SLICE - x), max(0.0, x - (256.0 - SH_SLICE))
    dt, db = max(0.0, SH_SLICE - y), max(0.0, y - (256.0 - SH_SLICE))
    dx, dy = (dl + dr) ** 2, (dt + db) ** 2
    side = (0.52, 15.0)
    vert = (0.36, 10.0) if dt > 0 else (0.68, 21.0)
    if dy <= 0:
        a_, s_ = side
    else:
        w = dy / (dx + dy)
        a_, s_ = lerp(side[0], vert[0], w), lerp(side[1], vert[1], w)
    if d < 0:
        return 0.0
    a = a_ * (0.70 * math.exp(-(d / s_) ** 2) + 0.30 * math.exp(-(d / (s_ * 0.3)) ** 2))
    return a * (1 - smoothstep(SH_M - 10.0, SH_M - 0.5, d))


def shadow():
    def fn(x, y):
        a = shadow_alpha(x, y)
        return (BLACK, a) if a > 0.0005 else None

    return render(256, 256, fn, 2).save("shadow.png")


# --- Traffic lights (close.png, close_hot.png, light_yellow.png, light_green.png), toolbar_hot.png --------------------

LIGHT_R = 24.0       # in a 64 file: 48 across, three quarters of it (drawn 16 units square: the light 12 across)


def light_img(col):
    rim = mix(col, BLACK, 0.34)

    def fn(x, y):
        d = math.hypot(x - 32.0, y - 32.0) - LIGHT_R
        if d > 0:
            return None
        t = (y - (32.0 - LIGHT_R)) / (2 * LIGHT_R)
        c = mix(mix(col, WHITE3, 0.08), mix(col, BLACK, 0.06), smoothstep(0.0, 1.0, t))
        # a soft highlight over its top, the light from above
        hd = math.hypot((x - 32.0) / 15.0, (y - 19.5) / 8.5)
        c = mix(c, WHITE3, 0.16 * (1 - smoothstep(0.45, 1.0, hd)))
        # a subtle dark rim, a little over a pixel at its size
        if d > -2.8:
            c = mix(c, rim, smoothstep(-2.8, -1.2, d))
        return c, 1.0

    return render(64, 64, fn, 4)


def lights():
    light_img(RED).save("close.png")
    light_img(YELLOW).save("light_yellow.png")
    light_img(GREEN).save("light_green.png")

    # the close's hover: a dark x over the red (drawn over it, blended)
    def xmark(x, y):
        d = min(sd_segment(x, y, 25.0, 25.0, 39.0, 39.0), sd_segment(x, y, 39.0, 25.0, 25.0, 39.0)) - 1.9
        return ((0.30, 0.02, 0.03), 0.85) if d < 0 else None

    render(64, 64, xmark, 4).save("close_hot.png")

    # a toolbar button's hover: a soft rounded light plate (white, faint, on the dark bar)
    def plate(x, y):
        d = sd_box(x, y, 32.0, 32.0, 29.0, 29.0, 12.0)
        return (WHITE3, 0.10) if d < 0 else None

    render(64, 64, plate, 3).save("toolbar_hot.png")


# --- The sidebar (sidebar.png), its rows (tab.png, tab_selected.png) --------------------------------------------------

def sidebar():
    """Drawn 96 units wide (128 pixels) beside the window's inner band, the same down its whole length: 16 units of soft
    shadow falling on the world, then the translucent dark sidebar (a near-black outline at its outer edge with a faint
    white line inside it), meeting the window's own near-black outline."""
    k = 128.0 / 96.0
    x_sb = 16.0 * k

    def fn(x, y):
        if x < x_sb:
            dd = x_sb - x
            a = 0.30 * math.exp(-(dd / (6.5 * k)) ** 2) + 0.10 * math.exp(-(dd / (2.0 * k)) ** 2)
            a *= 1 - smoothstep(x_sb - 4.0, x_sb - 0.5, dd)
            return (BLACK, a) if a > 0.002 else None
        if x < x_sb + k:
            return HAIRLINE, 0.85
        if x < x_sb + 2 * k:
            return mix(SIDEBAR, WHITE3, 0.10), 0.94
        return SIDEBAR, 0.94

    return render(128, 16, fn, 3).save("sidebar.png")


def tab_outer(x, y):
    # rounded at the end that sticks out (the left), square where it meets the bag
    return sd_box(x, y, 66.0, 16.0, 65.0, 15.0, 0.0) if x > 14.0 else sd_box(x, y, 66.0, 16.0, 65.0, 15.0, 9.0)


def tab_back(x, y):
    d = tab_outer(x, y)
    if d > 0:
        return None
    if d > -1.0:
        return mix(SIDEBAR, BLACK, 0.55), 0.95
    if d > -2.0 and y < 16.0:
        return mix(SIDEBAR, WHITE3, 0.06), 0.94
    return SIDEBAR, 0.94


def tabs():
    render(128, 32, tab_back, 3).save("tab.png")

    def sel(x, y):
        back = tab_back(x, y)
        if back is None:
            return None
        d = sd_box(x, y, 64.5, 16.0, 58.5, 12.0, 7.0)
        if d > 0:
            return back
        t = (y - 4.0) / 24.0
        c = mix(ACCENT_HI, ACCENT, smoothstep(0.0, 0.7, t))
        return mix(back[0], c, clamp(0.5 - d / 0.8)), 1.0

    render(128, 32, sel, 4).save("tab_selected.png")


# --- Buttons (button.png, button_plain.png, button_danger.png) ---------------------------------------------------------

def button_outer(x, y):
    return sd_box(x, y, 64.0, 15.5, 63.0, 14.5, 6.0)


def push_button(top, bottom, rim, hi, shadow_a):
    def fn(x, y):
        d = button_outer(x, y)
        if d > 0:
            # a soft 1-pixel shadow under its foot
            ds = sd_box(x, y, 64.0, 16.5, 63.0, 14.5, 6.0)
            return (BLACK, shadow_a * (1 - clamp(ds / 1.5))) if ds < 1.5 else None
        c = mix(top, bottom, smoothstep(1.0, 30.0, y))
        if d > -1.0:
            return rim, 1.0
        if y < 2.6:
            c = mix(c, WHITE3, hi)
        return c, 1.0

    return render(128, 32, fn, 3)


def buttons():
    push_button(ACCENT_HI, ACCENT, ACCENT_RIM, 0.22, 0.40).save("button.png")
    # plain: elevated graphite with the faint white inner border along its top, a near-black rim
    push_button((0.33, 0.33, 0.35), (0.27, 0.27, 0.29), (0.05, 0.05, 0.055), 0.16, 0.35).save("button_plain.png")
    push_button((1.0, 0.40, 0.40), RED, (0.50, 0.06, 0.08), 0.20, 0.40).save("button_danger.png")


def line():
    def fn(x, y):
        d = abs(y - 8.0)
        return cover(d - 0.5, 0.6) + 0.25 * math.exp(-(d / 2.0) ** 2)

    return light_field(64, 16, fn, 3).save("line.png")


def edge():
    def fn(x, y):
        return (clamp(1 - y / 7.0) ** 1.6 + 0.2 * math.exp(-(y / 9.0) ** 2)) * (1 - smoothstep(10.0, 15.5, y))

    return light_field(64, 16, fn, 2).save("edge.png")


# --- The desktop widget (card.png, card_waves.png), orbs (orb.png) -----------------------------------------------------

CARD_K = 128.0 / 80.0          # drawn 80 units square: the card 72 across, 4 of margin for its shadow
CARD_HW = 36.0 * CARD_K
CARD_R = 16.0 * CARD_K
CARD_C = (64.0, 61.0)
WIN_IN = 5.0 * CARD_K           # the landscape's window, inset into the card

_srng = random.Random(7401)
STARS = [(_srng.uniform(CARD_C[0] - CARD_HW + 12, CARD_C[0] + CARD_HW - 12),
          _srng.uniform(CARD_C[1] - CARD_HW + 10, CARD_C[1] - 6), _srng.uniform(0.5, 1.0)) for _ in range(16)]


def waves_at(x, y):
    """The widget's night landscape at (x, y): a deep night sky (navy to indigo at the horizon) with a few stars and a
    soft pale moon, layered colour waves rolling across (indigo, plum, teal, a deep blue, navy in front), each with a
    soft moonlit crest and darker toward its foot; (colour, crest)."""
    cx, cy = CARD_C
    top = cy - CARD_HW + WIN_IN
    bottom = cy + CARD_HW - WIN_IN
    t = (y - top) / (bottom - top)
    col = mix(mix((0.03, 0.04, 0.11), (0.10, 0.08, 0.24), smoothstep(0.0, 0.5, t)), (0.24, 0.12, 0.30),
              smoothstep(0.35, 0.6, t))
    for sx, sy, s in STARS:
        ds = math.hypot(x - sx, y - sy)
        col = mix(col, (0.92, 0.94, 1.0), s * 0.9 * math.exp(-(ds / 0.9) ** 2))
    # a soft pale moon low in the sky, a faint halo round it
    md = math.hypot(x - (cx + 20.0), y - (top + 26.0))
    col = mix(col, (0.55, 0.58, 0.80), 0.25 * math.exp(-(md / 14.0) ** 2))
    col = mix(col, (0.94, 0.94, 0.98), 0.92 * (1 - smoothstep(6.0, 8.0, md)))
    crest = 0.0
    u = (x - (cx - CARD_HW)) / (2 * CARD_HW)
    for k, (base_, amp, freq, ph, c) in enumerate(((0.44, 0.05, 1.1, 0.4, (0.26, 0.22, 0.66)),
                                                    (0.56, 0.06, 1.4, 2.3, (0.48, 0.18, 0.50)),
                                                    (0.67, 0.05, 1.0, 4.1, (0.08, 0.40, 0.52)),
                                                    (0.78, 0.06, 1.6, 1.2, (0.04, 0.34, 0.80)),
                                                    (0.89, 0.04, 1.2, 5.0, (0.04, 0.07, 0.22)))):
        h = base_ + amp * math.sin(TAU * freq * u + ph) + 0.02 * math.sin(TAU * 2.7 * u + ph * 1.7)
        if t > h:
            depth = (t - h) / 0.25
            wc = mix(mix(c, WHITE3, 0.12), mix(c, (0.01, 0.01, 0.05), 0.45), smoothstep(0.0, 1.0, depth))
            edge_ = clamp((t - h) * 220.0)
            col = mix(col, wc, edge_)
            crest = max(crest, math.exp(-((t - h) / 0.018) ** 2) * edge_)
            col = mix(col, (0.70, 0.78, 1.0), 0.30 * math.exp(-((t - h) / 0.02) ** 2))
    return col, crest


def card():
    cx, cy = CARD_C

    def fn(x, y):
        d = sd_box(x, y, cx, cy, CARD_HW, CARD_HW, CARD_R)
        if d > 0:
            ds = sd_box(x, y, cx, cy + 2.2 * CARD_K, CARD_HW, CARD_HW, CARD_R)
            a = 0.36 * math.exp(-(max(0.0, ds) / (1.6 * CARD_K)) ** 2) * (1 - smoothstep(1.2, 2.6, ds / CARD_K))
            return (BLACK, a) if a > 0.003 else None
        if d > -1.0:
            return HAIRLINE, 0.75
        di = sd_box(x, y, cx, cy, CARD_HW - WIN_IN, CARD_HW - WIN_IN, CARD_R - WIN_IN)
        frost = mix((0.235, 0.235, 0.25), (0.165, 0.165, 0.175), smoothstep(cy - CARD_HW, cy + CARD_HW, y))
        if d > -2.0:
            frost = mix(frost, WHITE3, 0.13)
        if di > 0:
            if di < 1.0:
                return mix(frost, BLACK, 0.35), 0.97
            return frost, 0.96
        col, _ = waves_at(x, y)
        return col, 1.0

    render(128, 128, fn, 3).save("card.png")

    def glow(x, y):
        di = sd_box(x, y, cx, cy, CARD_HW - WIN_IN, CARD_HW - WIN_IN, CARD_R - WIN_IN)
        if di > 0:
            return None
        col, crest = waves_at(x, y)
        a = clamp(0.70 * crest + 0.18 * smoothstep(0.45, 1.0, (y - (cy - CARD_HW)) / (2 * CARD_HW)))
        sat = mix(mix(col, (lum(col),) * 3, -0.45), WHITE3, 0.25)
        return (tuple(clamp(c) for c in sat), a * clamp(-di / 1.5))

    render(128, 128, glow, 3).save("card_waves.png")


def orb():
    n = Noise(7201, 6, 1)

    def fn(x, y):
        dx, dy = x - 32, y - 32
        d = math.hypot(dx, dy)
        ang = math.atan2(dy, dx)
        r = 17.0 * (1 + 0.08 * n.fbm(ang / TAU * 6, 0.5, 1))
        a = 0.62 * math.exp(-(d / r) ** 2) + 0.30 * (1 - smoothstep(r * 0.45, r * 0.95, d))
        a += 0.25 * math.exp(-((x - 27.0) ** 2 + (y - 25.0) ** 2) / 30.0)
        return a * (1 - smoothstep(27.0, 31.0, d))

    return light_field(64, 64, fn, 3).save("orb.png")


# --- The engines' art -------------------------------------------------------------------------------------------------

def window():
    def fn(x, y):
        s = chrome(x, y, 256.0, 256.0)
        if s == "in":
            return WINDOW, 1.0
        return s

    return render(256, 256, fn, 4).save("window.png")


DOCK_TOP, DOCK_BOT, DOCK_R = 5.0, 51.0, 17.0


def dock():
    """A smoky dark Dock shelf: translucent graphite with rounded ends, a near-black rim, a faint white line inside its
    top, a soft shadow under it; left cap 0..31, middle 32..223 the same in every column (it tiles), right cap
    224..255; content in rows 0..55, clear below (Light's regions and rows)."""
    hh = (DOCK_BOT - DOCK_TOP) / 2.0
    cy = (DOCK_TOP + DOCK_BOT) / 2.0

    def outer(x, y):
        if 32.0 <= x <= 224.0:
            return abs(y - cy) - hh
        return sd_box(x, y, 128.0, cy, 124.0, hh, DOCK_R)

    def fn(x, y):
        if y >= 56.0:
            return None
        d = outer(x, y)
        if d > 0:
            if 32.0 <= x <= 224.0:
                ds = abs(y - (cy + 2.0)) - hh
            else:
                ds = sd_box(x, y, 128.0, cy + 2.0, 124.0, hh, DOCK_R)
            a = 0.36 * math.exp(-(max(0.0, ds) / 2.2) ** 2) * (1 - smoothstep(54.0, 56.0, y))
            return (BLACK, a) if a > 0.003 else None
        if d > -1.0:
            return (0.02, 0.02, 0.025), 0.80
        t = (y - DOCK_TOP) / (DOCK_BOT - DOCK_TOP)
        c = mix((0.24, 0.24, 0.26), (0.15, 0.15, 0.165), smoothstep(0.0, 1.0, t))
        if d > -2.0 and y < cy:
            return (0.46, 0.46, 0.49), 0.85
        return c, 0.80

    return render(256, 64, fn, 3).save("dock.png")


def icon_frame(img, f, sample):
    """One of icon.png's four frames: sample(x, y) in the frame's own 128 pixels, its squircle 104 across centred,
    with a soft shadow under it."""
    def fn(x, y):
        lx = x - f * 128.0
        d = sd_squircle(lx, y, 64.0, 64.0, 52.0)
        if d > 0:
            ds = sd_squircle(lx, y, 64.0, 66.5, 52.0)
            a = 0.40 * math.exp(-(max(0.0, ds) / 2.6) ** 2) * (1 - smoothstep(9.0, 11.0, ds))
            return (BLACK, a) if a > 0.003 else None
        col = sample(lx, y)
        # a light rim inside its top, a darker one at its foot
        if d > -1.6:
            col = mix(col, WHITE3, 0.28) if y < 64 else mix(col, BLACK, 0.22)
        # a soft sheen over its top half
        col = mix(col, WHITE3, 0.08 * (1 - smoothstep(12.0, 64.0, y)))
        return col, 1.0

    part = render(512, 128, fn, 3)
    layer(img, part)


def icon():
    img = Image(512, 128)

    def bag(x, y):
        # a backpack (the bag app being launched): a pale pack with a carry loop, a flap and a front pocket, on deep blue
        col = mix((0.30, 0.62, 1.0), (0.04, 0.26, 0.80), smoothstep(12.0, 116.0, y))
        loop = abs(math.hypot(x - 64.0, y - 40.0) - 9.0) - 2.6
        if loop < 0 and y < 44.0:
            col = (0.90, 0.93, 0.98)
        pack = sd_box(x, y, 64.0, 70.0, 25.0, 25.0, 11.0)
        if pack < 1.5:
            col = mix(col, (0.02, 0.10, 0.36), 0.40)
        if pack < 0:
            col = mix((0.96, 0.97, 1.0), (0.80, 0.85, 0.94), smoothstep(45.0, 95.0, y))
            flap = sd_box(x, y, 64.0, 52.0, 25.0, 9.0, 9.0)
            if flap < 0 and y < 58.0:
                col = (0.93, 0.95, 1.0)
            if abs(y - 59.5) < 1.0 and abs(x - 64.0) < 24.0:
                col = (0.56, 0.66, 0.84)
            pocket = sd_box(x, y, 64.0, 80.0, 15.0, 9.0, 5.0)
            if pocket < 0:
                col = (0.74, 0.80, 0.92) if pocket < -1.0 else (0.52, 0.62, 0.82)
            if math.hypot(x - 64.0, y - 66.0) < 2.4:
                col = (0.10, 0.40, 0.95)
        return col

    def folder(x, y):
        col = mix((0.60, 0.46, 1.0), (0.30, 0.16, 0.78), smoothstep(12.0, 116.0, y))
        tab = sd_box(x, y, 46.0, 40.0, 16.0, 6.0, 4.0)
        back = sd_box(x, y, 64.0, 64.0, 34.0, 24.0, 6.0)
        front = sd_box(x, y, 64.0, 70.0, 34.0, 20.0, 6.0)
        if min(tab, back) < 0:
            col = (0.74, 0.66, 0.98)
        if front < 0:
            col = mix((0.94, 0.92, 1.0), (0.80, 0.76, 0.98), smoothstep(50.0, 90.0, y))
            if front > -1.2:
                col = (0.62, 0.52, 0.94)
        return col

    def note(x, y):
        col = mix((1.0, 0.56, 0.42), (0.84, 0.26, 0.30), smoothstep(12.0, 116.0, y))
        # a pale card turned a little, with a folded corner and three soft lines
        c, s = math.cos(math.radians(-6)), math.sin(math.radians(-6))
        px_, py_ = x - 64, y - 64
        rx, ry = px_ * c + py_ * s, -px_ * s + py_ * c
        d = sd_box(rx, ry, 0.0, 0.0, 28.0, 34.0, 4.0)
        fold = (28.0 - rx) + (ry + 34.0) < 14.0
        shadow_ = sd_box(rx, ry, 1.5, 2.5, 28.0, 34.0, 4.0)
        if d < 0 and not fold:
            col = (0.97, 0.96, 0.95)
            for k in range(3):
                ly = -12.0 + k * 11.0
                if abs(ry - ly) < 1.6 and -18.0 < rx < (16.0 if k < 2 else 2.0):
                    col = (0.66, 0.64, 0.70)
            if ry < -22.0 and -18.0 < rx < 4.0 and ry > -27.0:
                col = (0.92, 0.40, 0.36)
        elif d < 0 and fold:
            col = (0.80, 0.78, 0.82)
        elif shadow_ < 0:
            col = mix(col, (0.40, 0.08, 0.10), 0.35)
        return col

    def spark(x, y):
        # a four-point sparkle and a small one, pale on deep mint
        col = mix((0.36, 0.88, 0.72), (0.04, 0.48, 0.48), smoothstep(12.0, 116.0, y))

        def astroid(cx, cy, r):
            return (abs(x - cx) / r) ** 0.5 + (abs(y - cy) / r) ** 0.5

        big, small = astroid(60.0, 68.0, 34.0), astroid(86.0, 40.0, 13.0)
        if min(big, small) < 1.12:
            col = mix(col, (0.02, 0.30, 0.30), 0.28)
        if big < 1.0 or small < 1.0:
            col = mix((1.0, 1.0, 1.0), (0.80, 0.96, 0.92), smoothstep(30.0, 100.0, y))
        return col

    for f, sample in enumerate((folder, bag, note, spark)):
        icon_frame(img, f, sample)
    return img.save("icon.png")


def dot():
    def fn(x, y):
        d = math.hypot(x - 16.0, y - 16.0)
        a = cover(d - 3.4, 0.9) + 0.25 * math.exp(-(d / 5.5) ** 2)
        return ((0.82, 0.82, 0.86), clamp(a) * (1 - smoothstep(12.0, 15.0, d))) if a > 0.003 else None

    return render(32, 32, fn, 4).save("dot.png")


def glow():
    nz = Noise(7301, 5, 1)

    def fn(x, y):
        dx, dy = x - 64, y - 64
        d = math.hypot(dx, dy)
        ang = math.atan2(dy, dx)
        rr = 26.0 * (1 + 0.16 * nz.fbm(ang / TAU * 5, 0.5, 1))
        a = 0.85 * math.exp(-(d / rr) ** 2) + 0.25 * math.exp(-(d / (rr * 1.8)) ** 2)
        return a * (1 - smoothstep(52.0, 62.0, d))

    return light_field(128, 128, fn).save("glow.png")


def sparkle():
    return star(64, 20.0, 2.4, (0.35, 6.5), 0.95, 0.0, 30.0).save("sparkle.png")


def mote():
    return light_field(32, 32, lambda x, y: (0.75 * math.exp(-(math.hypot(x - 16, y - 16) / 5.0) ** 2)
                                             + 0.3 * math.exp(-(math.hypot(x - 16, y - 16) / 9.0) ** 2))
                       * (1 - smoothstep(12.5, 15.5, math.hypot(x - 16, y - 16)))).save("mote.png")


def veil():
    """A soft dark veil, drawn stretched over the open's room (the body grown by the open's Margin): black, the desktop
    dimming round the spread, dark over the middle (under the window) and fading out slowly and unevenly (noise in how
    far in the fade reaches, round its rim) to nothing at the file's border, over about 80 of its 128 pixels to each
    side, so the room's own edge is never seen as a frame or a cut (a veil strongest at its edges, tried first, read as
    a dark picture frame round the room)."""
    n1, n2 = Noise(7501, 6, 6), Noise(7502, 3, 1)
    img = Image(256, 256)
    for y in range(256):
        for x in range(256):
            u, v = (x + 0.5) / 128.0 - 1.0, (y + 0.5) / 128.0 - 1.0
            ang = math.atan2(v, u)
            r = math.hypot(u, v)
            a = 0.80 + 0.20 * smoothstep(0.0, 0.55, r)
            a *= 1 + 0.06 * n1.fbm(x / 42.0, y / 42.0, 2)
            # the fade to nothing at the file's border: a rounded box, its reach uneven round the rim
            e = -sd_box(x + 0.5, y + 0.5, 128.0, 128.0, 128.0, 128.0, 70.0)
            reach = 80.0 * (1 + 0.30 * n2.fbm(ang / TAU * 3, 0.5, 2))
            a *= smoothstep(0.0, reach, e) ** 1.4
            i = y * 256 + x
            img.a[i] = clamp(a)
    return img.save("veil.png")


GH_L, GH_R, GH_T, GH_B = 64, 12, 28, 12


def ghost():
    """A generic small dark window for the other windows of the open's spread, as a 9-slice source (Left 64, Right 12,
    Top 28, Bottom 12): the same chrome as window.png (rounded 10, the double edge, an elevated title bar), three unlit
    grey title-bar dots and a faint sidebar strip inside the left slices, and in the middle a faint generic content
    blur: soft blocks, no text, no brand. Its middle slice holds only soft, slowly varying shapes, so it stretches."""
    blocks = [(0.22, 0.20, 0.40, 0.12, (0.34, 0.34, 0.37)), (0.22, 0.42, 0.44, 0.30, (0.22, 0.24, 0.40)),
              (0.70, 0.42, 0.25, 0.30, (0.30, 0.20, 0.32)), (0.22, 0.80, 0.70, 0.07, (0.28, 0.28, 0.31))]

    def content(x, y):
        # the interior's own coordinates: 64..244 across, 28..244 down
        u, v = (x - GH_L) / (256.0 - GH_L - GH_R), (y - GH_T) / (256.0 - GH_T - GH_B)
        col = WINDOW
        for bx, by, bw, bh, bc in blocks:
            d = sd_box(u, v, bx + bw / 2, by + bh / 2, bw / 2, bh / 2, 0.03)
            col = mix(col, bc, 0.55 * (1 - smoothstep(-0.02, 0.04, d)))
        return col

    def fn(x, y):
        s = chrome(x, y, 256.0, 256.0)
        if s is None:
            return None
        if s != "in" and not (SIDE <= x < GH_L and y >= CAP and y < 256 - BOT):
            # the frame; in the title bar's left corner slice, three unlit grey dots
            if y < CAP - 1:
                for k in range(3):
                    if math.hypot(x - (20.0 + 12.0 * k), y - 14.0) < 4.0:
                        return (0.36, 0.36, 0.38), 1.0
            return s
        if x < GH_L:
            # the ghost's sidebar strip (12..64, under the title bar), the same down its length
            if x >= GH_L - 1.0:
                return FOOT, 1.0
            return SIDEBAR, 1.0
        return content(x, y), 1.0

    return render(256, 256, fn, 4).save("ghost.png")


def trail():
    """A soft glowing streak for the genie's glow trail (white, added): along its length it rises from nothing and
    falls to nothing (its head a little brighter than its tail), across it a bright thin core in a soft halo."""
    def fn(x, y):
        u = x / 128.0
        along = math.sin(math.pi * u) ** 1.4 * (0.75 + 0.25 * u)
        dv = abs(y - 16.0)
        across = 0.75 * math.exp(-(dv / 2.2) ** 2) + 0.35 * math.exp(-(dv / 6.0) ** 2)
        return along * across * (1 - smoothstep(13.0, 15.5, dv))

    return light_field(128, 32, fn, 3).save("trail.png")


# --- Checks ---------------------------------------------------------------------------------------------------------

FILES = {"body.png": (256, 256), "top.png": (256, 64), "frame.png": (64, 256), "frame_outer.png": (64, 256),
         "base.png": (256, 32), "corner_tl.png": (64, 64), "corner_tr.png": (64, 64), "corner_bl.png": (64, 64),
         "corner_br.png": (64, 64), "shadow.png": (256, 256), "close.png": (64, 64), "close_hot.png": (64, 64),
         "light_yellow.png": (64, 64), "light_green.png": (64, 64), "toolbar_hot.png": (64, 64),
         "sidebar.png": (128, 16), "tab.png": (128, 32), "tab_selected.png": (128, 32), "button.png": (128, 32),
         "button_plain.png": (128, 32), "button_danger.png": (128, 32), "line.png": (64, 16), "edge.png": (64, 16),
         "card.png": (128, 128), "card_waves.png": (128, 128), "orb.png": (64, 64), "window.png": (256, 256),
         "dock.png": (256, 64), "icon.png": (512, 128), "dot.png": (32, 32), "glow.png": (128, 128),
         "sparkle.png": (64, 64), "mote.png": (32, 32), "blur.png": (256, 256), "veil.png": (256, 256),
         "ghost.png": (256, 256), "trail.png": (128, 32)}

WHITE = ["line.png", "edge.png", "orb.png", "glow.png", "sparkle.png", "mote.png", "trail.png"]


def lum_(p):
    return 0.3 * p[0] + 0.59 * p[1] + 0.11 * p[2]


def check_window():
    """The 9-slice source: slice margins Left 12, Right 12, Top 28, Bottom 12; rounded outer corners; a near-black
    outline all round, a faint white line inside it; the title bar's hairline on row 27, across the whole window; the bands and interior opaque."""
    w, h, px = read_rgba("window.png")
    ok = True
    at = lambda x, y: px[y * w + x]
    corner = max(at(x, y)[3] for x, y in ((0, 0), (255, 0), (0, 255), (255, 255), (1, 1), (254, 254)))
    ok &= report("window.png rounded corners: its corner pixels' alpha at most %d" % corner, corner <= 20)
    outline = [at(x, 0) for x in range(12, 244)] + [at(x, 255) for x in range(12, 244)] + \
              [at(0, y) for y in range(12, 244)] + [at(255, y) for y in range(12, 244)]
    least = min(p[3] for p in outline)
    darkest = max(lum_(p) for p in outline)
    ok &= report("window.png outline: least alpha %d, near black (brightest %.0f)" % (least, darkest),
                 least >= 200 and darkest <= 12)
    inner = [at(x, 1) for x in range(12, 244)] + [at(1, y) for y in range(28, 244)] + [at(254, y) for y in range(28, 244)]
    lit = min(lum_(p) for p in inner) - lum_(at(128, 128))
    ok &= report("window.png faint white inner border: at least %.0f lighter than the body" % lit, 6 <= lit <= 40)
    sep = sum(lum_(at(x, 27)) for x in range(2, 254)) / 252
    bar = sum(lum_(at(x, 20)) for x in range(2, 254)) / 252
    ok &= report("window.png title bar separator on row 27 (%.0f) darker than the bar (%.0f), the whole width" % (sep, bar),
                 sep < bar - 20)
    opaque = min([at(x, y)[3] for x in range(12, 244, 5) for y in range(2, 254, 5)]
                 + [at(x, y)[3] for x in range(2, 254, 5) for y in range(12, 244, 5)])
    ok &= report("window.png bands, bar and interior opaque inside the outline (least alpha %d)" % opaque, opaque == 255)
    inner = [at(x, y) for x in range(12, 244, 9) for y in range(28, 244, 9)]
    want = tuple(round(c * 255) for c in WINDOW)
    off = max(abs(p[c] - want[c]) for p in inner for c in range(3))
    ok &= report("window.png interior the body's colour (off by at most %d)" % off, off <= 1)
    return ok


def check_match():
    """The rest pieces are window.png's bands: across each band the same colours (the bar row by row, the side band
    column by column), so the frame the engine draws and the panel's own coincide."""
    ok = True
    ww, wh, wpx = read_rgba("window.png")
    for name, across, n_units, sample_win in (
            ("top.png", False, 28, lambda k: [wpx[k * ww + x] for x in range(40, 216)]),
            ("frame.png", True, 12, lambda k: [wpx[y * ww + k] for y in range(40, 216)]),
            ("frame_outer.png", True, 12, lambda k: [wpx[y * ww + 244 + k] for y in range(40, 216)]),
            ("base.png", False, 12, lambda k: [wpx[(244 + k) * ww + x] for x in range(40, 216)])):
        w, h, px = read_rgba(name)
        worst = 0.0
        for k in range(n_units):
            if across:
                c = int((k + 0.5) * w / n_units)
                mine = [px[y * w + c] for y in range(h)]
            else:
                r = int((k + 0.5) * h / n_units)
                mine = px[r * w:(r + 1) * w]
            theirs = sample_win(k)
            for ch in range(4):
                a = sum(p[ch] for p in mine) / len(mine)
                b = sum(p[ch] for p in theirs) / len(theirs)
                worst = max(worst, abs(a - b))
        ok &= report("match %-16s against window.png's band, unit by unit: worst mean difference %.1f" % (name, worst),
                     worst <= 6)
    return ok


def check_shadow():
    w, h, px = read_rgba("shadow.png")
    ok = True
    a = lambda x, y: px[y * w + x][3]
    hole = max(a(x, y) for x in range(56, 200, 6) for y in range(56, 200, 6))
    ok &= report("shadow.png clear inside the window (most alpha %d)" % hole, hole == 0)
    top_, side_, bot_ = a(128, 47), a(47, 128), a(128, 208)
    ok &= report("shadow.png at the window's edge: above %d < side %d < below %d" % (top_, side_, bot_),
                 top_ < side_ < bot_ and 120 <= bot_ <= 200)
    reach = lambda xs: next((i for i, v in enumerate(xs) if v < 3), 99)
    up = reach([a(128, 47 - i) for i in range(48)])
    down = reach([a(128, 208 + i) for i in range(48)])
    ok &= report("shadow.png reaches %d pixels above, %d below" % (up, down), up < down)
    ok &= check_edges("shadow.png", (), 1)
    # every middle slice the same along its length (the engine and the theme stretch it)
    worst = 0
    m = int(SH_SLICE)
    for x in list(range(0, m)) + list(range(256 - m, 256)):
        col = [a(x, y) for y in range(m, 256 - m)]
        worst = max(worst, max(col) - min(col))
    for y in list(range(0, m)) + list(range(256 - m, 256)):
        row = [a(x, y) for x in range(m, 256 - m)]
        worst = max(worst, max(row) - min(row))
    centre = max(a(x, y) for x in range(m, 256 - m) for y in range(m, 256 - m))
    ok &= report("shadow.png centre slice %d..%d clear (most alpha %d)" % (m, 255 - m, centre), centre == 0)
    ok &= report("shadow.png middle slices even along their length (worst spread %d)" % worst, worst <= 1)
    blackest = max(max(p[:3]) for p in px if p[3] > 0)
    ok &= report("shadow.png black (brightest channel %d)" % blackest, blackest == 0)
    return ok


def check_dock():
    w, h, px = read_rgba("dock.png")
    ok = True
    below = max(px[y * w + x][3] for y in range(56, 64) for x in range(w))
    ok &= report("dock.png rows 56..63 clear (most alpha %d)" % below, below == 0)
    worst = 0
    for y in range(h):
        row = px[y * w + 32:y * w + 224]
        worst = max(worst, max(max(abs(p[c] - row[0][c]) for c in range(4)) for p in row))
    ok &= report("dock.png middle 32..223 the same in every column (worst %d)" % worst, worst <= 1)
    slab = min(px[y * w + 128][3] for y in range(8, 48))
    ok &= report("dock.png slab frosted, translucent (alpha %d in its middle)" % slab, 160 <= slab <= 230)
    ends = max(px[y * w + x][3] for y in range(h) for x in (0, 255))
    ok &= report("dock.png rounded ends clear of the file's ends (most alpha %d)" % ends, ends <= 10)
    ok &= check_seam_crop("dock.png", 32, 224)
    return ok


def check_seam_crop(name, x0, x1):
    """A tiled middle (x0..x1) runs on from its last column into its first as smoothly as inside."""
    w, h, px = read_rgba(name)
    first = [px[y * w + x0] for y in range(h)]
    last = [px[y * w + x1 - 1] for y in range(h)]
    worst = max(max(abs(p[c] - q[c]) for c in range(4)) for p, q in zip(first, last))
    return report("seam %-20s middle %d..%d wraps, worst %d" % (name, x0, x1 - 1, worst), worst <= 1)


def check_icons():
    w, h, px = read_rgba("icon.png")
    ok = check_edges("icon.png", (), 10, 4)
    for f in range(4):
        xs = [x for x in range(128) if any(px[y * w + f * 128 + x][3] > 200 for y in range(h))]
        ys = [y for y in range(h) if any(px[y * w + f * 128 + x][3] > 200 for x in range(128))]
        span = (xs[-1] - xs[0] + 1, ys[-1] - ys[0] + 1)
        mid = ((xs[0] + xs[-1]) / 2, (ys[0] + ys[-1]) / 2)
        ok &= report("icon.png frame %d: %d x %d, centred at %.1f, %.1f" % (f + 1, span[0], span[1], mid[0], mid[1]),
                     abs(span[0] - 104) <= 2 and abs(span[1] - 104) <= 2 and abs(mid[0] - 63.5) <= 1
                     and abs(mid[1] - 63.5) <= 1)
    return ok


def check_lights():
    ok = True
    for name, col in (("close.png", RED), ("light_yellow.png", YELLOW), ("light_green.png", GREEN)):
        w, h, px = read_rgba(name)
        xs = [x for x in range(w) if px[32 * w + x][3] > 128]
        mid = px[40 * w + 32]
        off = max(abs(mid[c] - col[c] * 255) for c in range(3))
        ok &= report("%s a disc %d across (48 wanted), its colour off by %.0f" % (name, len(xs), off),
                     abs(len(xs) - 48) <= 1 and off <= 30)
        ok &= check_edges(name)
    return ok


def check():
    ok = check_files()
    for name, ways in (("body.png", (True, False)), ("frame.png", (False,)), ("frame_outer.png", (False,)),
                       ("top.png", (True,)), ("base.png", (True,)), ("line.png", (True,)), ("edge.png", (True,))):
        for across in ways:
            ok &= check_seam(name, across)
    for name in ("close_hot.png", "toolbar_hot.png", "card.png", "card_waves.png", "orb.png", "dot.png", "glow.png",
                 "sparkle.png", "mote.png"):
        ok &= check_edges(name)
    for name in ("button_plain.png", "button.png", "button_danger.png"):
        ok &= check_middle(name)
    for name in WHITE:
        ok &= check_white(name)
    ok &= check_opaque("body.png")
    col, lu, cov = stats("body.png")
    ok &= report("body.png  mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f" % (col[0], col[1], col[2], lu, cov),
                 lu < 0.15 and cov > 0.99 and all(abs(col[c] - WINDOW[c]) < 0.005 for c in range(3)))
    w, h, px = read_rgba("body.png")
    spread = max(lum_(p) for p in px) - min(lum_(p) for p in px)
    ok &= report("body.png quiet behind items: luminance spread %.0f of 255" % spread, spread <= 14)
    w, h, px = read_rgba("sidebar.png")
    rows = max(max(abs(px[y * w + x][c] - px[x][c]) for c in range(4)) for y in range(h) for x in range(w))
    ok &= report("sidebar.png the same down its length (worst %d)" % rows, rows == 0)
    ok &= check_engine_extras() & check_geometry()
    ok &= check_window() & check_match() & check_shadow() & check_dock() & check_icons() & check_lights()
    w, h, px = read_rgba("glow.png")
    radii = []
    for k in range(16):
        a = TAU * k / 16
        r = 0
        while r < 63 and px[int(64 + r * math.sin(a)) * w + int(64 + r * math.cos(a))][3] > 60:
            r += 1
        radii.append(r)
    ok &= report("glow.png irregular: radius round it %d to %d" % (min(radii), max(radii)), max(radii) - min(radii) >= 3)
    return ok


def read_light(name):
    """A file of MacOS - Light's art (textures/next/MacOSLight/), to compare geometry with."""
    global OUT
    keep, OUT = OUT, LIGHT_OUT
    try:
        return read_rgba(name)
    finally:
        OUT = keep


def frame_box(px, w, h, x0, fw, least=200):
    xs = [x for x in range(fw) if any(px[y * w + x0 + x][3] > least for y in range(h))]
    ys = [y for y in range(h) if any(px[y * w + x0 + x][3] > least for x in range(fw))]
    return (xs[0], xs[-1], ys[0], ys[-1]) if xs else None


def check_geometry():
    """window.png, shadow.png, dock.png, icon.png and the three lights on MacOS - Light's geometry, so the engines read
    the same numbers: the same sizes; window.png's coverage (its rounded corners, outline, opaque bands and interior)
    the same pixel for pixel and its separator on the same row; shadow.png clear in the same window rect and reaching
    no further than 48 out; dock.png's slab, rim and shadow rows the same in every column checked, rows 56..63 clear;
    each icon frame's opaque box and each light's disc the same."""
    ok = True
    for name in ("window.png", "shadow.png", "dock.png", "icon.png", "close.png", "light_yellow.png", "light_green.png"):
        w, h, _ = read_rgba(name)
        lw, lh, _ = read_light(name)
        ok &= report("geometry %-16s %d x %d, Light's %d x %d" % (name, w, h, lw, lh), (w, h) == (lw, lh))
    w, h, d = read_rgba("window.png")
    _, _, l = read_light("window.png")
    worst = max(abs(p[3] - q[3]) for p, q in zip(d, l))
    ok &= report("geometry window.png coverage against Light's: worst alpha difference %d" % worst, worst <= 2)
    seps = []
    for px in (d, l):
        lums = [sum(lum_(px[y * w + x]) for x in range(40, 216)) / 176 for y in range(20, 34)]
        seps.append(20 + min(range(len(lums)), key=lambda i: lums[i]))
    ok &= report("geometry window.png separator row %d, Light's %d" % tuple(seps), seps[0] == seps[1] == 27)
    w, h, d = read_rgba("shadow.png")
    _, _, l = read_light("shadow.png")

    def clear(px):
        return all(px[y * w + x][3] == 0 for y in range(48, 208) for x in range(48, 208)
                   if sd_box(x + 0.5, y + 0.5, 128.0, 128.0, 80.0, 80.0, SH_R) < -1.0)

    def reach(px):
        up = max([i for i in range(48) if px[(47 - i) * w + 128][3] > 0] or [0])
        down = max([i for i in range(48) if px[(208 + i) * w + 128][3] > 0] or [0])
        return max(up, down)

    border = max(px_[3] for px_ in d[:w] + d[-w:])
    ok &= report("geometry shadow.png clear inside the window rect (Light's too: %s), reaching %d of 48 (Light's %d), "
                 "border alpha %d" % (clear(l), reach(d), reach(l), border),
                 clear(d) and clear(l) and reach(d) <= 47 and border == 0)
    w, h, d = read_rgba("dock.png")
    _, _, l = read_light("dock.png")
    worst = 0
    for x in (0, 8, 16, 31, 32, 128, 223, 224, 240, 255):
        for least in (100, 150):
            a = [y for y in range(h) if d[y * w + x][3] > least]
            b = [y for y in range(h) if l[y * w + x][3] > least]
            if bool(a) != bool(b):
                worst = 99
            elif a:
                worst = max(worst, abs(a[0] - b[0]), abs(a[-1] - b[-1]))
    ok &= report("geometry dock.png slab rows against Light's, every column checked: worst %d" % worst, worst <= 1)
    w, h, d = read_rgba("icon.png")
    _, _, l = read_light("icon.png")
    for f in range(4):
        a, b = frame_box(d, w, h, f * 128, 128), frame_box(l, w, h, f * 128, 128)
        ok &= report("geometry icon.png frame %d box %s, Light's %s" % (f + 1, a, b),
                     bool(a and b) and max(abs(p - q) for p, q in zip(a, b)) <= 1)
    for name in ("close.png", "light_yellow.png", "light_green.png"):
        w, h, d = read_rgba(name)
        _, _, l = read_light(name)
        a, b = frame_box(d, w, h, 0, w, 128), frame_box(l, w, h, 0, w, 128)
        ok &= report("geometry %-16s disc %s, Light's %s" % (name, a, b), a == b)
    return ok


def check_engine_extras():
    """The open's and the trail's art: blur.png opaque, seamless both ways, the Window colour on average, softer than
    the body; veil.png black, clear at its border, dark over its middle, fading out slowly and unevenly toward its rim; ghost.png rounded,
    opaque inside, its side slices (Left 64, Right 12, Top 28, Bottom 12) even along their lengths; trail.png clear at
    both ends and across, brightest along its middle."""
    ok = check_opaque("blur.png") & check_seam("blur.png", True) & check_seam("blur.png", False)
    col, lu, cov = stats("blur.png")
    ok &= report("blur.png  mean (%.3f, %.3f, %.3f)" % col, all(abs(col[c] - WINDOW[c]) < 0.005 for c in range(3)))
    steps = {}
    for name in ("body.png", "blur.png"):
        w, h, px = read_rgba(name)
        lums = [lum_(p) for p in px]
        steps[name] = sum(abs(lums[i] - lums[i + 1]) for i in range(0, w * h - 1)) / (w * h) / (max(lums) - min(lums))
    ok &= report("blur.png softer than the body: mean step over its range %.4f against %.4f" % (
        steps["blur.png"], steps["body.png"]),
                 steps["blur.png"] < steps["body.png"] * 0.5)
    w, h, px = read_rgba("veil.png")
    ok &= check_edges("veil.png", (), 3)
    blackest = max(max(p[:3]) for p in px)
    mid = px[128 * w + 128][3]
    band = min(px[128 * w + 48][3], px[48 * w + 128][3], px[208 * w + 128][3], px[128 * w + 208][3])
    rim = [px[int(128 + 104 * math.sin(TAU * k / 32)) * w + int(128 + 104 * math.cos(TAU * k / 32))][3]
           for k in range(32)]
    ok &= report("veil.png black (brightest %d), middle alpha %d, 80 in %d, rim 104 out %d to %d (uneven)" % (
        blackest, mid, band, min(rim), max(rim)),
        blackest == 0 and mid >= 180 and 60 <= band < mid and max(rim) - min(rim) >= 12)
    w, h, px = read_rgba("ghost.png")
    corner = max(px[y * w + x][3] for x, y in ((0, 0), (255, 0), (0, 255), (255, 255)))
    least = min(px[y * w + x][3] for x in range(2, 254, 5) for y in range(12, 244, 5))
    worst = 0
    for y in range(GH_T, 256 - GH_B):
        for x in list(range(0, GH_L)) + list(range(256 - GH_R, 256)):
            worst = max(worst, max(abs(px[y * w + x][c] - px[GH_T * w + x][c]) for c in range(4)))
    for x in range(GH_L, 256 - GH_R):
        for y in list(range(0, GH_T)) + list(range(256 - GH_B, 256)):
            worst = max(worst, max(abs(px[y * w + x][c] - px[y * w + GH_L][c]) for c in range(4)))
    ok &= report("ghost.png corners %d, least alpha inside %d, side slices even along their lengths (worst %d)" % (
        corner, least, worst), corner <= 20 and least == 255 and worst <= 2)
    ok &= check_edges("trail.png", (), 4)
    w, h, px = read_rgba("trail.png")
    peak = max(range(w), key=lambda x: px[16 * w + x][3])
    ok &= report("trail.png brightest at column %d of %d, %d" % (peak, w, px[16 * w + peak][3]),
                 40 <= peak <= 100 and px[16 * w + peak][3] >= 150)
    return ok


MAKERS = [window, shadow, dock, icon, dot, glow, sparkle, mote, body, blur_, veil, ghost, trail, frame, top, base,
          corners, lights, sidebar, tabs, buttons, line, edge, card, orb]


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
