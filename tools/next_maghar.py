#!/usr/bin/env python3
# Makes the Races - Mag'har Orc theme's art (a BetterBags Next theme): Nagrand at dusk, the uncorrupted Draenor: a hide
# stretched taut on a frame of bleached bone lashed with sinew, the plains' gold-green grass in the wind, a pink-channelled
# sky, frost-blue spirit light (the Frostwolf's frost wolves), ochre war paint; and the hunt engine's art (the bone frame,
# its knots, laces and the hide's hem; the spirit wolves howling and galloping; howls, wisps, dust and torn grass). See
# themes/next/Maghar.lua for the research and what is this theme's own, and the "canvas geometry" blocks below for the
# numbers the engine reads from the theme's data. Lit from the top left, supersampled. Every random source is seeded: runs
# are byte-identical. Standard library only; the shared helpers (PNG, noise, height-field shading, checks) are
# tools/next_highmountain.py's, copied.
# Run from the addon's root:
#   python3 tools/next_maghar.py                      (everything, then the checks)
#   python3 tools/next_maghar.py wolf_howl bone       (only those)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "Maghar")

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
# Colours at flat ground (shade_surface lights and darkens them): bleached bone and its shadowed ivory, sinew and its
# dark twist, the smoked hide at dusk, rawhide, brown orc umber, Nagrand's grass, the pink sky, frost-blue spirit light,
# ochre war paint, clay red, chalk.

BODY_MEAN = (0.14, 0.10, 0.11)
DUSK = (0.14, 0.10, 0.11)
BONE = (0.92, 0.88, 0.78)
BONE_DEEP = (0.74, 0.68, 0.56)
IVORY = (0.97, 0.94, 0.86)
SINEW = (0.55, 0.40, 0.28)
SINEW_DEEP = (0.30, 0.20, 0.13)
HIDE = (0.70, 0.53, 0.37)
RAWHIDE = (0.86, 0.74, 0.56)
UMBER = (0.42, 0.27, 0.17)
GRASS = (0.62, 0.68, 0.30)
GRASS_DEEP = (0.30, 0.38, 0.14)
GRASS_GOLD = (0.84, 0.76, 0.40)
SKY = (0.92, 0.58, 0.66)
SPIRIT = (0.58, 0.84, 0.98)
OCHRE = (0.84, 0.52, 0.22)
CLAY = (0.72, 0.28, 0.20)
CHALK = (0.95, 0.93, 0.88)
EARTH = (0.36, 0.26, 0.22)
SHADE = (0.03, 0.02, 0.03)

GRAIN = Noise(48001, 32, 16)
GRAIN2 = Noise(48002, 16, 16)
FUR = Noise(48003, 32, 32)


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


# --- The spirit wolves (wolf_howl.png, wolf_run.png, wolf.png, wolf_glow.png) -------------------------------------------
# Canvas geometry (the engine's numbers):
#   wolf_howl.png 512 x 128: four square frames side by side (128 each), a frost wolf's spirit sitting in profile facing
#     right: frame 1 its head level, 2 and 3 lifting, 4 its muzzle to the sky. Its forepaws at (0.5, 0.95) of each frame
#     (HOWL_PAWS, where they stand: the paws' bottom, midway between the near and far paw), its muzzle tip in frame 4 at
#     (0.78, 0.12) (HOWL_MUZZLE). Everything below the neck is the same in every frame (only the head and throat move).
#   wolf_run.png 512 x 128: four frames of it galloping facing right, centred, about 0.8 of the frame long (tail root to
#     nose): extended, gathered, extended, gathered, the legs different in each. Its jaws (where it carries a scrap of
#     hide: the mouth's middle, between the upper muzzle and the lower jaw, RUN_JAWS) at (0.86, 0.42) in every frame;
#     the body carries the gallop's bob.
# Each frame is drawn on its own 128 canvas (at least 2 pixels clear at every edge) and pasted in. ONE coverage mask, lit
# from the top left: white to frost blue, the far legs a little deeper blue, a few interior strokes (the eye, the mouth,
# a few fur lines on the ruff, shoulder and haunch). The head is one rigid drawing in its own frame (origin the skull's
# base, x along the muzzle), turned about the skull's base.

HOWL_PAWS = (0.5, 0.95)
HOWL_MUZZLE = (0.78, 0.12)
RUN_JAWS = (0.86, 0.42)
FRAME = 128

SPIRIT_TOP = (0.98, 0.99, 1.0)
SPIRIT_LOW = (0.66, 0.82, 0.96)
SPIRIT_FAR = (0.60, 0.74, 0.90)
SPIRIT_INK = (0.20, 0.34, 0.56)
SPIRIT_STROKE = (0.52, 0.68, 0.86)

HEAD_L = 37.6          # skull base to the muzzle's tip (the howl's frame 4 geometry fixes it: see howl_poses)
HEAD_TIP = (HEAD_L, 2.0)
HEAD_JAWS = (HEAD_L - 9.0, 4.4)


def head_parts(lx, ly, jaw, ang=0.0):
    """The head in its own frame (y down, x along the muzzle; origin the skull's base): (distance, dome height, ears
    distance, interior ink 0..1, stroke 0..1). jaw: the lower jaw's drop in degrees (the mouth open)."""
    L = HEAD_L
    # the cranium, broad, and the cheek ruff behind the jaw
    dc = sd_ellipse(lx, ly, 9.0, 0.0, 12.5, 10.5)
    dk = sd_ell_rot(lx, ly, 4.0, 6.5, 9.0, 7.5, -15.0)
    # the muzzle: long, tapering to the nose, its top line a little below the brow (the stop)
    dm, _ = sd_taper(lx, ly, 15.0, 1.5, L - 3.0, 1.6, 6.2, 3.0)
    # the lower jaw, turned down about its hinge by jaw
    c, s = math.cos(math.radians(jaw)), math.sin(math.radians(jaw))
    jx, jy = lx - 12.0, ly - 6.0
    qx, qy = jx * c + jy * s + 12.0, -jx * s + jy * c + 6.0
    dj, _ = sd_taper(qx, qy, 12.0, 6.0, L - 9.0, 5.0, 4.6, 2.2)
    d = smin(smin(dc, dk, 4.0), smin(dm, dj, 2.0), 3.5)
    # the ears: tall, pointed, set back on the skull, a little apart (near and far)
    de = 99.0
    # the ears turn back toward upright as the head lifts (a howl lays them back only a little)
    ea = math.radians(0.6 * ang)
    ca_, sa_ = math.cos(ea), math.sin(ea)
    ux, uy = lx - 4.0, ly + 8.0
    elx, ely = ux * ca_ + uy * sa_ + 4.0, -ux * sa_ + uy * ca_ - 8.0
    for (bx0, by0, bx1, by1, tx, ty) in ((-2.0, -6.0, 8.5, -9.0, -3.0, -25.0), (3.0, -7.5, 12.0, -9.0, 4.0, -23.5)):
        e = sd_poly(elx, ely, [(bx0, by0), (tx, ty), (bx1, by1)]) - 1.2
        de = min(de, e)
    d = smin(d, de, 2.0)
    dome = 2.2 * smoothstep(0.0, 9.0, -dc)
    # the eye (an almond slanting up toward the ear), the nose, the mouth's line
    ex, ey = lx - 17.0, ly + 2.2
    ca, sa = math.cos(math.radians(-14)), math.sin(math.radians(-14))
    eu, ev = ex * ca + ey * sa, -ex * sa + ey * ca
    eye = cover(sd_ellipse(eu, ev, 0.0, 0.0, 3.0, 1.15), 0.7)
    nose = cover(sd_ellipse(lx, ly, L - 1.8, 0.4, 2.6, 2.1), 0.7)
    mouth_line = sd_segment(lx, ly, 20.0, 5.6, L - 3.5, 4.6)
    if jaw > 1.0:
        # an open mouth: the gap between the muzzle and the jaw, its inside deep blue
        gap = smax(-(dm + 0.4), -(dj + 0.4), 0.8)
        gap = max(gap, sd_segment(lx, ly, 18.0, 6.0, L, 6.0 + 14.0 * s) - 4.0 - 6.0 * s)
        mouth = cover(gap, 0.7)
    else:
        mouth = cover(mouth_line - 0.45, 0.6) * smoothstep(19.0, 23.0, lx)
    ink = max(eye, nose, 0.8 * mouth)
    # a few strokes: the brow over the eye, the fur of the cheek ruff
    st = cover(sd_segment(lx, ly, 10.0, -3.5, 19.0, -1.5) - 0.35, 0.6) * 0.5
    for (ax, ay, bx, by) in ((-2.0, 8.0, 5.0, 12.5), (2.0, 10.5, 8.0, 13.5)):
        st = max(st, cover(sd_segment(lx, ly, ax, ay, bx, by) - 0.35, 0.6) * 0.55)
    ear_in = cover(sd_poly(elx, ely, [(0.5, -8.5), (-2.0, -21.0), (6.0, -9.5)]) + 0.3, 0.8)
    return d, dome, de, ink, max(st, 0.45 * ear_in)


def to_local(x, y, px, py, ang):
    """A point in the head's frame, the head's skull base at (px, py), turned up by ang degrees."""
    c, s = math.cos(math.radians(ang)), math.sin(math.radians(ang))
    dx, dy = x - px, y - py
    return dx * c - dy * s, dx * s + dy * c


def to_world(lx, ly, px, py, ang):
    c, s = math.cos(math.radians(ang)), math.sin(math.radians(ang))
    return px + lx * c + ly * s, py - lx * s + ly * c


def howl_poses():
    """The four howl frames: (skull base, head angle up, jaw drop). Frame 4's angle is solved so the muzzle's tip lands
    exactly on HOWL_MUZZLE."""
    px, py = 78.0, 46.0
    tx, ty = HOWL_MUZZLE[0] * FRAME, HOWL_MUZZLE[1] * FRAME
    want = math.degrees(math.atan2(-(ty - py), tx - px))
    have = math.degrees(math.atan2(-HEAD_TIP[1], HEAD_TIP[0]))
    a4 = want - have
    return [((px, py), 0.0, 0.0), ((px, py), a4 * 0.36, 0.0), ((px, py), a4 * 0.7, 7.0), ((px, py), a4, 15.0)]


def fur(x, y, k=1.0):
    return k * (0.55 * FUR.fbm(x / 2.2, y / 2.2, 2) + 0.35 * FUR.fbm(x / 5.0 + 9, y / 5.0 + 3, 2))


def wolf_sample(parts, head):
    """parts: [(kind, distance fn, near)] for the body; head: (skull base, angle, jaw). Returns a sample function for
    shade_surface: one silhouette, its colour white above to frost blue below, the far limbs deeper, ink and strokes."""
    (hx, hy), ang, jaw = head

    def sample(x, y):
        lx, ly = to_local(x, y, hx, hy, ang)
        dh, dome, de, ink, st = head_parts(lx, ly, jaw, ang)
        near, far, fluffy = 99.0, 99.0, 99.0
        z = 0.0
        strokes = st
        for kind, fn in parts:
            d, extra = fn(x, y)
            if kind == "far":
                far = min(far, d)
            elif kind == "fluff":
                fluffy = smin(fluffy, d, 3.0)
            elif kind == "stroke":
                strokes = max(strokes, extra)
                continue
            else:
                near = smin(near, d, 4.0)
            if kind != "far":
                z = max(z, extra)
        fl = fluffy + fur(x, y, 1.6)
        body = smin(near, fl, 3.5)
        body = smin(body, dh + fur(x, y, 0.35), 2.5)
        d = min(body, far + fur(x, y, 0.4))
        # height: a rounded rim everywhere, the big masses domed
        zz = 4.5 * math.sqrt(clamp(-d / 9.0)) + z + (dome if dh < 0 else 0.0) + 0.12 * fur(x * 1.6, y * 1.6, 1.0)
        tvert = clamp((y - 30.0) / 92.0)
        col = mix(SPIRIT_TOP, SPIRIT_LOW, tvert ** 1.3)
        farness = smoothstep(-0.8, 0.8, body) if far < 0.5 else 0.0
        col = mix(col, SPIRIT_FAR, farness)
        if farness > 0.5:
            zz *= 0.8
        col = mix(col, SPIRIT_STROKE, 0.55 * strokes * (1 - farness))
        col = mix(col, SPIRIT_INK, ink * (1 - farness))
        return d, zz, col, 0.25 * (1 - ink)

    return sample


def limb(pts, kind="near"):
    curve = smooth_chain(pts, 5)

    def fn(x, y):
        d, t = sd_chain(x, y, curve)
        return d, 0.0

    return (kind, fn)


def ellipse_part(cx, cy, rx, ry, ang=0.0, dome=2.0, kind="near"):
    def fn(x, y):
        d = sd_ell_rot(x, y, cx, cy, rx, ry, ang)
        h = dome * smoothstep(0.0, min(rx, ry), -d)
        return d, h

    return (kind, fn)


def paw(cx, cy, rx, ry, ang=0.0, kind="near"):
    def fn(x, y):
        return sd_ell_rot(x, y, cx, cy, rx, ry, ang), 0.0

    return (kind, fn)


def stroke_part(pts, w=0.4, k=0.6):
    curve = [(p[0], p[1], 0.0) for p in smooth_chain([(p[0], p[1], 0.0) for p in pts], 5)]

    def fn(x, y):
        d, _ = sd_chain(x, y, curve)
        return 99.0, k * cover(d - w, 0.6)

    return ("stroke", fn)


def howl_body(head):
    """The sitting wolf below the neck (the same in every frame), and the throat, which follows the head."""
    (hx, hy), ang, jaw = head
    thx, thy = to_world(11.0, 8.5, hx, hy, ang)
    tail = smooth_chain([(29.0, 104.0, 6.0), (20.0, 108.0, 7.6), (13.5, 112.5, 7.2), (10.5, 116.0, 4.8), (12.0, 118.5, 1.8)], 5)
    back = [(42.0, 93.0, 12.5), (53.0, 80.0, 10.5), (63.0, 67.0, 11.5)]
    jx, jy = to_world(4.0, 7.0, hx, hy, ang)
    return [
        # the far foreleg and paw, behind
        limb([(65.0, 88.0, 5.0), (62.0, 103.0, 3.6), (60.5, 117.0, 3.1)], "far"),
        paw(59.8, 119.4, 4.8, 2.6, kind="far"),
        # the haunch, the back rising to the shoulders, the deep chest
        ellipse_part(40.0, 101.0, 18.0, 18.0, -15.0, dome=2.5),
        ("near", lambda x, y: (sd_chain(x, y, back)[0], 0.0)),
        ellipse_part(72.0, 77.0, 11.0, 16.5, 4.0, dome=2.0),
        # the hind foot lying along the ground, from the hock forward
        limb([(30.0, 112.0, 5.2), (31.0, 117.5, 3.6), (40.0, 119.2, 3.0), (47.0, 119.4, 2.8)]),
        paw(49.0, 119.4, 5.4, 2.6),
        # the near foreleg, straight, and its paw
        limb([(73.5, 88.0, 5.6), (70.5, 103.0, 3.9), (68.5, 117.0, 3.3)]),
        paw(68.4, 119.4, 5.4, 2.6),
        # the neck up to the skull's base, the throat to under the jaw (moves with the head)
        ("near", lambda x, y: (sd_taper(x, y, 68.0, 65.0, hx, hy, 11.0, 9.5)[0], 0.0)),
        ("near", lambda x, y: (sd_taper(x, y, 72.0, 66.0, thx, thy, 10.0, 6.5)[0], 0.0)),
        # the ruff, thick round the neck and over the chest, and the bushy tail along the ground behind
        ("fluff", lambda x, y: (smin(smin(sd_ell_rot(x, y, 72.0, 63.0, 13.0, 16.0, 10.0), sd_ell_rot(x, y, 64.0, 58.0, 9.5, 12.0, 25.0), 4.0),
                                     sd_ell_rot(x, y, (jx + 71.0) / 2, (jy + 63.0) / 2, 9.0, 11.0, 0.0), 4.0), 0.0)),
        ("fluff", lambda x, y: (sd_chain(x, y, tail)[0], 0.0)),
        # fur strokes: the ruff's lower edge, the shoulder, the haunch's curve
        stroke_part([(62.0, 70.0), (66.0, 76.0), (64.0, 82.0)], 0.35, 0.6),
        stroke_part([(76.0, 72.0), (80.0, 78.0), (79.0, 84.0)], 0.35, 0.5),
        stroke_part([(36.0, 86.0), (48.0, 88.0), (58.0, 98.0)], 0.4, 0.55),
        stroke_part([(20.0, 108.0), (13.0, 114.0)], 0.35, 0.45),
    ]


def run_poses():
    """The gallop's four frames: (head angle, body bob, back's arch, legs, tail). Legs: near fore, far fore, near hind,
    far hind; each a chain of (x, y, r) from the body down to the paw."""
    return [
        # 1 extended: the forelegs reaching far forward, the hind legs thrust far back, the body long and level
        (-10.0, 1.0, 0.0,
         [[(80.0, 68.0, 6.4), (89.0, 78.0, 4.2), (99.0, 84.0, 3.4), (108.0, 86.0, 3.0)],
          [(77.0, 68.0, 5.6), (85.0, 80.0, 3.8), (93.0, 89.0, 3.2), (101.0, 92.0, 2.8)],
          [(34.0, 66.0, 8.5), (26.0, 74.0, 5.0), (17.0, 79.0, 3.4), (8.5, 82.0, 2.8)],
          [(33.0, 66.0, 7.5), (26.0, 78.0, 4.6), (19.0, 86.0, 3.2), (10.0, 91.0, 2.6)]],
         [(26.0, 58.0, 5.0), (18.5, 55.0, 6.8), (12.5, 54.0, 6.4), (8.5, 56.0, 3.2)]),
        # 2 gathered: every leg under the body, the forelegs swept back, the hind legs reaching under the belly, the back
        # arched high
        (-15.0, -3.0, 7.0,
         [[(80.0, 68.0, 6.4), (78.0, 80.0, 4.2), (70.0, 88.0, 3.4), (62.0, 89.0, 3.0)],
          [(77.0, 68.0, 5.6), (73.0, 81.0, 3.8), (66.0, 91.0, 3.2), (58.0, 95.0, 2.8)],
          [(36.0, 64.0, 8.5), (47.0, 72.0, 5.0), (54.0, 82.0, 3.4), (66.0, 87.0, 2.8)],
          [(34.0, 64.0, 7.5), (42.0, 76.0, 4.6), (46.0, 87.0, 3.2), (55.0, 93.0, 2.6)]],
         [(26.0, 57.0, 5.0), (17.0, 61.0, 7.0), (11.0, 67.0, 6.8), (7.5, 74.0, 3.5)]),
        # 3 extended: the near foreleg striking down under the chest, the far one still reaching; the near hind leg
        # pushing off far back, the far one lifting behind
        (-8.0, 2.0, -1.0,
         [[(80.0, 68.0, 6.4), (86.0, 80.0, 4.2), (89.0, 91.0, 3.4), (95.0, 95.0, 3.0)],
          [(77.0, 68.0, 5.6), (90.0, 74.0, 3.8), (101.0, 76.0, 3.2), (109.0, 80.0, 2.8)],
          [(34.0, 66.0, 8.5), (27.0, 77.0, 5.0), (21.0, 89.0, 3.4), (13.0, 95.0, 2.8)],
          [(33.0, 66.0, 7.5), (23.0, 70.0, 4.6), (14.0, 70.0, 3.2), (8.0, 73.0, 2.6)]],
         [(26.0, 59.0, 5.0), (18.0, 57.0, 6.8), (12.0, 59.0, 6.4), (8.5, 63.0, 3.2)]),
        # 4 gathered: the hind legs landing forward under the body, the near one planted; the near foreleg folded up at
        # the wrist, the far one swept back; the back arched
        (-14.0, -2.0, 5.0,
         [[(80.0, 68.0, 6.4), (88.0, 77.0, 4.2), (90.0, 85.0, 3.4), (84.0, 88.0, 3.0)],
          [(77.0, 68.0, 5.6), (70.0, 79.0, 3.8), (63.0, 85.0, 3.2), (55.0, 86.0, 2.8)],
          [(36.0, 64.0, 8.5), (49.0, 74.0, 5.0), (52.0, 86.0, 3.4), (60.0, 94.0, 2.8)],
          [(34.0, 64.0, 7.5), (39.0, 77.0, 4.6), (38.0, 88.0, 3.2), (44.0, 95.0, 2.6)]],
         [(26.0, 58.0, 5.0), (18.0, 64.0, 7.0), (13.0, 71.0, 6.8), (10.5, 79.0, 3.5)]),
    ]


def run_frame(pose):
    ang, bob, arch, legs, tail = pose
    # the head placed so the jaws land on RUN_JAWS whatever its angle
    jx, jy = RUN_JAWS[0] * FRAME, RUN_JAWS[1] * FRAME
    wx, wy = to_world(HEAD_JAWS[0], HEAD_JAWS[1], 0.0, 0.0, ang)
    hx, hy = jx - wx, jy - wy
    head = ((hx, hy), ang, 0.0)

    def sh(pts):
        return [(p[0], p[1] + bob, p[2]) for p in pts]

    back = smooth_chain([(80.0, 61.0 + bob, 12.0), (57.0, 57.0 + bob - arch, 8.0), (36.0, 60.0 + bob, 10.0)], 5)
    tail_c = smooth_chain(sh(tail), 5)

    parts = [
        limb(sh(legs[1]), "far"), paw(legs[1][-1][0] + 1.5, legs[1][-1][1] + bob, 4.0, 2.2, 0.0, "far"),
        limb(sh(legs[3]), "far"), paw(legs[3][-1][0] + 1.5, legs[3][-1][1] + bob, 4.0, 2.2, 0.0, "far"),
        # the body: the deep chest, the back (arched in the gathered frames), the tucked loin, the haunch
        ellipse_part(80.0, 64.0 + bob, 14.5, 14.0, -12.0, dome=2.0),
        ("near", lambda x, y: (sd_chain(x, y, back)[0], 0.0)),
        ellipse_part(33.0, 61.0 + bob, 12.5, 11.0, 10.0, dome=2.5),
        limb(sh(legs[0])), paw(legs[0][-1][0] + 1.5, legs[0][-1][1] + bob, 4.4, 2.4),
        limb(sh(legs[2])), paw(legs[2][-1][0] + 1.5, legs[2][-1][1] + bob, 4.4, 2.4),
        # the neck stretched to the skull's base, the ruff, the bushy tail streaming behind
        ("near", lambda x, y: (sd_taper(x, y, 84.0, 59.0 + bob, hx, hy, 10.5, 8.5)[0], 0.0)),
        ("fluff", lambda x, y: (sd_ell_rot(x, y, 0.5 * (86.0 + hx), 0.5 * (58.0 + bob + hy) + 2.0, 12.0, 12.5, 30.0), 0.0)),
        ("fluff", lambda x, y: (sd_chain(x, y, tail_c)[0], 0.0)),
        # fur strokes: the ruff's edge, the shoulder, the haunch
        stroke_part([(84.0, 52.0 + bob), (88.0, 60.0 + bob), (86.0, 68.0 + bob)], 0.35, 0.55),
        stroke_part([(39.0, 54.0 + bob), (42.0, 62.0 + bob), (38.0, 70.0 + bob)], 0.35, 0.5),
        stroke_part([(58.0, 66.0 + bob - arch * 0.5), (68.0, 69.0 + bob - arch * 0.3)], 0.35, 0.4),
    ]
    return wolf_sample(parts, head)


def frame_img(sample, flip=False):
    img = surf(FRAME, FRAME, (lambda x, y: sample(FRAME - x, y)) if flip else sample, ss=3, depth=1.0, gain=0.85,
               spec=0.25, gloss=20, soft=1.0)
    return img


def strip(frames):
    out = Image(FRAME * len(frames), FRAME)
    for k, f in enumerate(frames):
        for y in range(FRAME):
            for x in range(FRAME):
                i = y * FRAME + x
                j = y * out.w + k * FRAME + x
                out.r[j], out.g[j], out.b[j], out.a[j] = f.r[i], f.g[i], f.b[i], f.a[i]
    return out


def wolf_howl():
    frames = [frame_img(wolf_sample(howl_body(p), p)) for p in howl_poses()]
    return strip(frames).save("wolf_howl.png")


def wolf_run():
    frames = [frame_img(run_frame(p)) for p in run_poses()]
    return strip(frames).save("wolf_run.png")


# --- The bone frame (bone.png, bone_end.png, knot.png, lace.png, hem.png) ----------------------------------------------
# Canvas geometry (the engine's numbers):
#   bone.png 256 x 32: a long bleached bone pole, seamless left to right, lit from the top left, the bone filling y 0.2 to
#     0.8 (BONE_BAND) and clear above and below. Its silhouette is the same in every column (the end cap may meet it at
#     any u); only its inside varies: a faint grain, weathered blotches, faint carved runes.
#   bone_end.png 64 x 32: the bone's knobbly end (the joint: two rounded knobs, swelling past the band), the bone from the
#     left edge on the same band (its column 0 is bone.png's column 0), its rounded end at x 0.85 (BONE_END_AT).
#   knot.png 64: a sinew lashing (criss-cross wraps binding two crossing bones), face on, centred, clear round it.
#   lace.png 64 x 16: twisted two-ply sinew cord, seamless left to right, the cord on y 0.3 to 0.7 (LACE_BAND).
#   hem.png 256 x 32: the hide's stitched hem, seamless left to right: the hide's rolled edge at y 0.5 (HEM_EDGE), punched
#     holes with sinew whip-stitches over the edge; hide below (opaque to y 26, then fading out by the bottom), nothing
#     above.

BONE_BAND = (0.2, 0.8)
BONE_END_AT = 0.85
LACE_BAND = (0.3, 0.7)
HEM_EDGE = 0.5
BY0, BY1 = BONE_BAND[0] * 32, BONE_BAND[1] * 32
BMID, BHW = (BY0 + BY1) / 2, (BY1 - BY0) / 2

# Runes: this theme's own simple carved marks (no letters, no real script or symbol): claw strokes, a paw's pads, a
# crescent and a dot, a fang's hook, a curl, a brow over a dot; each a list of polylines in a 10 x 12 box about its middle.
RUNE_SHAPES = [
    [[(-4.0, -3.0), (-2.5, 4.0)], [(-1.0, -4.5), (0.5, 4.5)], [(2.0, -3.0), (3.5, 3.5)]],
    [[(-2.6, -2.6), (-2.2, -2.2)], [(0.0, -4.0), (0.4, -3.6)], [(2.6, -2.6), (3.0, -2.2)],
     [(-2.5, 3.0), (-1.2, 1.2), (1.2, 1.2), (2.5, 3.0)]],
    [[(-1.0, -4.5), (-3.2, -2.0), (-3.6, 1.0), (-1.8, 4.2)], [(1.6, -0.2), (2.0, 0.2)]],
    [[(-1.0, -5.0), (1.2, -3.0), (1.8, 0.0), (0.8, 3.0), (-2.0, 4.6)]],
    [[(-3.0, -4.0), (-1.3, -2.0), (-0.7, 0.0), (-1.3, 2.0), (-3.0, 4.0)],
     [(0.2, -4.0), (1.9, -2.0), (2.5, 0.0), (1.9, 2.0), (0.2, 4.0)]],
    [[(-4.0, -0.5), (-1.5, -3.2), (1.5, -3.2), (4.0, -0.5)], [(-0.2, 1.6), (0.2, 2.0)]],
]
BONE_RUNES = [(54.0, 0), (66.0, 2), (78.0, 4), (178.0, 1), (190.0, 5), (202.0, 3)]


def rune_lines(cx, cy, scale=0.9, period=None):
    ln = Lines(margin=4.0)
    for (rx, k) in cx:
        for poly in RUNE_SHAPES[k]:
            ln.add_tiled([(rx + px * scale, cy + py * scale) for (px, py) in poly], period, None)
    return ln


_BONE_RUNES = None


def bone_runes():
    global _BONE_RUNES
    if _BONE_RUNES is None:
        _BONE_RUNES = rune_lines(BONE_RUNES, BMID, 0.8, 256.0).build(256, 32)
    return _BONE_RUNES


BLOTCH = Noise(48101, 8, 4)
PITS = Noise(48102, 64, 16)


def bone_col(x, y, runes=True):
    """The bone's colour and surface at (x, y) (x along it, periodic over 256): (colour, height detail, shine)."""
    g = GRAIN.fbm(x / 8.0, y / 2.0, 2)
    b = BLOTCH.fbm(x / 32.0, y / 8.0, 2)
    col = mix(IVORY, BONE, clamp(0.45 + 0.6 * g))
    col = mix(col, BONE_DEEP, 0.35 * smoothstep(0.1, 0.6, b))
    z = 0.25 * g
    # fine cracks and pits along the grain
    pit = PITS.fbm(x / 4.0, y / 2.0, 2)
    col = mix(col, scale3(BONE_DEEP, 0.9), 0.25 * smoothstep(0.5, 0.75, pit))
    z -= 0.2 * smoothstep(0.5, 0.75, pit)
    if runes:
        d = bone_runes().dist(x, y)
        cut = math.exp(-(d / 0.55) ** 2)
        z -= 0.45 * cut
        col = mix(col, (0.62, 0.52, 0.40), 0.32 * cover(d - 0.4, 0.6))
    return col, z


def bone_shaft(x, y):
    v = (y - BMID) / BHW
    d = abs(y - BMID) - BHW
    z = BHW * 0.55 * math.sqrt(max(0.0, 1 - min(1.0, v * v)))
    col, zz = bone_col(x % 256.0, y)
    return d, z + zz, col, 0.4


def bone():
    img = surf(256, 32, lambda x, y: bone_shaft(x % 256.0, y), ss=2, gain=0.9, spec=0.35, gloss=24)
    # the silhouette exact: rows inside the band solid, outside clear (the shading's soft edge kept only on the edge row)
    for y in range(32):
        for x in range(256):
            i = y * 256 + x
            if BY0 + 0.5 < y + 0.5 < BY1 - 0.5:
                img.a[i] = 1.0
            elif y + 1 <= BY0 - 0.5 or y >= BY1 + 0.5:
                img.a[i] = 0.0
    return img.save("bone.png")


def joint_d(x, y):
    """The bone's end: the shaft up to the knobs, two rounded knobs (the joint) ending at BONE_END_AT."""
    end = BONE_END_AT * 64
    r = 8.4
    cxl = end - r
    shaft = max(abs(y - BMID) - BHW, x - cxl)
    knobs = min(math.hypot(x - cxl, y - (BMID - 5.8)), math.hypot(x - cxl, y - (BMID + 5.8))) - r
    return smin(shaft, knobs, 4.0)


def bone_end():
    end = BONE_END_AT * 64

    def sample(x, y):
        d = joint_d(x, y)
        swell = smoothstep(26.0, 44.0, x)
        v = (y - BMID) / (BHW + 5.0 * swell)
        z = (BHW + 3.0 * swell) * 0.55 * math.sqrt(max(0.0, 1 - min(1.0, v * v)))
        # the knobs rounded toward the end
        for cy in (BMID - 5.8, BMID + 5.8):
            q = math.hypot(x - (end - 8.4), y - cy) / 8.4
            z = max(z, 4.4 * math.sqrt(max(0.0, 1 - min(1.0, q * q))) * swell)
        col, zz = bone_col(x, y, runes=False)
        col = mix(col, IVORY, 0.25 * swell)
        return d, z + zz, col, 0.4

    img = surf(64, 32, sample, ss=2, gain=0.9, spec=0.35, gloss=24)
    # column 0 is bone.png's column 0, exactly (the cap meets the shaft without a step)
    w, h, px = read_rgba("bone.png")
    for y in range(32):
        p = px[y * w]
        i = y * 64
        img.r[i], img.g[i], img.b[i], img.a[i] = p[0] / 255, p[1] / 255, p[2] / 255, p[3] / 255
        if BY0 + 0.5 < y + 0.5 < BY1 - 0.5:
            for x in range(1, 20):
                img.a[y * 64 + x] = 1.0
        elif y + 1 <= BY0 - 0.5 or y >= BY1 + 0.5:
            for x in range(0, 20):
                img.a[y * 64 + x] = 0.0
    return img.save("bone_end.png")


TWIST = Noise(48201, 16, 4)


def cord(x, y, ax, ay, bx, by, r, ply=5.0):
    """A twisted sinew cord from a to b (radius r): (distance, height, colour)."""
    dx, dy = bx - ax, by - ay
    ln = math.hypot(dx, dy) or 1.0
    ux, uy = dx / ln, dy / ln
    px, py = x - ax, y - ay
    t = px * ux + py * uy
    e = -px * uy + py * ux
    tc = clamp(t, 0.0, ln)
    d = math.hypot(px - ux * tc, py - uy * tc) - r
    v = clamp(e / r, -1.0, 1.0)
    z = r * math.sqrt(max(0.0, 1 - v * v))
    ph = (t + e * 1.1) / ply
    ridge = 0.5 + 0.5 * math.cos(TAU * ph)
    z += 0.45 * r * ridge - 0.2 * r
    col = mix(SINEW_DEEP, SINEW, 0.5 + 0.5 * ridge)
    col = mix(col, (0.76, 0.62, 0.46), 0.3 * ridge * clamp(1 - abs(v)))
    return d, z, col


def knot():
    s = 64
    c = 32.0
    cords = []
    # under: the wraps one way (top left to bottom right), over: the other way, three of each, then two turns round
    # the crossing's middle binding them, and the tied-off ends
    for k in (-2, -1, 0, 1, 2):
        o = 4.6 * k
        r = 18.0 - 2.2 * abs(k)
        cords.append(("under", (c - r - o * 0.7, c - r + o * 0.7, c + r - o * 0.7, c + r + o * 0.7, 2.0)))
    for k in (-2, -1, 0, 1, 2):
        o = 4.6 * k
        r = 18.0 - 2.2 * abs(k)
        cords.append(("over", (c + r - o * 0.7, c - r - o * 0.7, c - r - o * 0.7, c + r - o * 0.7, 2.0)))
    # the frapping turns round the middle, binding the wraps tight
    for k in (-1, 0, 1):
        cords.append(("turn", (c - 7.5 + abs(k), c + 3.6 * k - 1.4, c + 7.5 - abs(k), c + 3.6 * k + 1.4, 1.7)))
    cords.append(("tail", (c + 6.0, c + 4.0, c + 19.0, c + 15.0, 1.4)))
    cords.append(("tail", (c + 6.0, c + 4.0, c + 14.0, c + 20.0, 1.3)))
    img = Image(s, s)
    for layer_name, lift in (("under", 0.0), ("over", 2.6), ("turn", 4.6), ("tail", 6.0)):
        group = [cd for (k, cd) in cords if k == layer_name]

        def sample(x, y, group=group, lift=lift):
            best, bz, bc = 99.0, 0.0, SINEW
            for (ax, ay, bx, by, r) in group:
                d, z, col = cord(x, y, ax, ay, bx, by, r, 4.2)
                if d < best:
                    best, bz, bc = d, z, col
            return best, bz + lift, bc, 0.35

        part = surf(s, s, sample, ss=2, gain=1.1, spec=0.3)
        cast(img, part, (0.8, 1.2), 0.8, 0.6, clip=False)
    # frayed tips on the two tied-off ends
    for (fx, fy) in ((c + 19.0, c + 15.0), (c + 14.0, c + 20.0)):
        glow_at(img, fx + 0.6, fy + 0.6, 1.3, 0.5, (0.78, 0.64, 0.46), 3.0)
    return img.save("knot.png")


def lace():
    w, h = 64, 16
    mid = (LACE_BAND[0] + LACE_BAND[1]) / 2 * h
    hw = (LACE_BAND[1] - LACE_BAND[0]) / 2 * h

    def sample(x, y):
        x = x % 64.0
        d = abs(y - mid) - hw
        v = clamp((y - mid) / hw, -1.0, 1.0)
        z = hw * math.sqrt(max(0.0, 1 - v * v))
        ph = (x + (y - mid) * 1.3) / 8.0
        ridge = 0.5 + 0.5 * math.cos(TAU * ph)
        z += 1.2 * ridge
        col = mix(SINEW_DEEP, SINEW, 0.3 + 0.7 * ridge)
        col = mix(col, (0.74, 0.6, 0.44), 0.3 * ridge * (1 - abs(v)))
        col = mix(col, scale3(col, 0.85), 0.3 * (0.5 + 0.5 * TWIST.fbm(x / 4.0, y / 4.0, 2)))
        return d, z, col, 0.35

    img = surf(w, h, sample, ss=2, gain=1.1, spec=0.3)
    y0, y1 = LACE_BAND[0] * h, LACE_BAND[1] * h
    for y in range(h):
        for x in range(w):
            if y0 + 0.5 < y + 0.5 < y1 - 0.5:
                img.a[y * w + x] = 1.0
    return img.save("lace.png")


HEM_HOLES = [8.0 + 16.0 * k for k in range(16)]


def hem():
    w, h = 256, 32
    e = HEM_EDGE * h
    hn = Noise(48301, 32, 4)

    def hide(x, y):
        x = x % 256.0
        d = e - y
        # the rolled edge: a lip of rawhide along the edge, its top lit
        roll = math.exp(-((y - e - 2.2) / 2.0) ** 2)
        z = 2.0 * roll + 0.3 * hn.fbm(x / 4.0, y / 2.0, 2)
        col = mix(scale3(DUSK, 1.15), (0.36, 0.25, 0.22), 0.8 * roll)
        col = mix(col, scale3(col, 1.2), 0.3 * hn.fbm(x / 8.0, y / 4.0, 2))
        # the punched holes
        for hx in HEM_HOLES:
            dx = ((x - hx + 128) % 256) - 128
            hd = math.hypot(dx, y - (e + 7.5)) - 1.6
            if hd < 1.5:
                z -= 1.2 * smoothstep(0.6, -0.6, hd)
                col = mix(col, (0.04, 0.03, 0.03), cover(hd, 0.6))
        return d, z, col, 0.15

    def stitches(x, y):
        x = x % 256.0
        best, bz, bc = 99.0, 0.0, SINEW
        for hx in HEM_HOLES:
            for off in (-256.0, 0.0, 256.0):
                ax, ay = hx + off, e + 7.5
                bx, by = hx + off + 9.0, e + 0.6
                if abs(x - (ax + bx) / 2) > 12:
                    continue
                d, z, col = cord(x, y, ax, ay, bx, by, 1.15, 3.0)
                if d < best:
                    best, bz, bc = d, z, col
        return max(best, e - y), bz + 2.5, bc, 0.3

    img = surf(w, h, hide, ss=2, gain=1.0, spec=0.15)
    part = surf(w, h, stitches, ss=2, gain=1.1, spec=0.3)
    cast(img, part, (0.8, 1.2), 0.8, 0.6, wrap_x=True, clip=True)
    for y in range(h):
        k = 1 - smoothstep(26.0, 31.5, y + 0.5)
        for x in range(w):
            i = y * w + x
            img.a[i] *= k
            if y + 0.5 < e - 0.5:
                img.a[i] = 0.0
    return img.save("hem.png")


# --- Howls and wisps (howl_ring.png, wisp.png) ------------------------------------------------------------------------
# howl_ring.png 128: a soft arc of sound, the upper half of a ring about (64, 64) of radius RING_R, brightest at its top
# and fading out toward its ends at the ring's middle height; white, for ADD. wisp.png 64: a spirit wisp, a soft bright
# head at (40, 24) and a little tail curling down to the left; white, for ADD.

RING_R = 50.0


def howl_ring():
    s = 128
    img = white(s, s)

    def fn(x, y):
        dx, dy = x - 64.0, y - 64.0
        r = math.hypot(dx, dy)
        if dy > 0:
            return 0.0
        up = clamp(-dy / max(r, 1e-6))
        d = abs(r - RING_R)
        a = 0.9 * math.exp(-(d / 1.6) ** 2) + 0.35 * math.exp(-(d / 4.5) ** 2) + 0.12 * math.exp(-(d / 9.0) ** 2)
        return clamp(a) * up ** 1.4 * (1 - smoothstep(58.0, 62.0, r))

    return field(img, fn).save("howl_ring.png")


def wisp():
    s = 64
    img = white(s, s)
    tail = smooth_chain([(40.0, 24.0, 0.0), (32.0, 30.0, 0.0), (24.0, 40.0, 0.0), (18.0, 50.0, 0.0), (20.0, 56.0, 0.0)], 8)

    def fn(x, y):
        dh = math.hypot(x - 40.0, y - 24.0)
        head = math.exp(-(dh / 4.0) ** 2) + 0.35 * math.exp(-(dh / 9.0) ** 2)
        d, t = sd_chain(x, y, [(p[0], p[1], 3.5 * (1 - i / (len(tail) - 1)) + 0.4) for i, p in enumerate(tail)])
        tl = (0.55 * (1 - t) ** 1.5) * math.exp(-(max(d + 2.0, 0.0) / 2.2) ** 2)
        return clamp(head + tl) * (1 - smoothstep(26.0, 31.0, math.hypot(x - 32.0, y - 32.0)))

    return field(img, fn).save("wisp.png")


# scrap_rim.png 64: the torn rawhide edge round a torn scrap of hide (white, for tinting; the engine draws it under each
# scrap): opaque in the middle, a ragged torn edge all round, uneven, with fine fibres pulled out past it.

def scrap_rim():
    s = 64
    img = white(s, s)
    n1, n2 = Noise(48501, 16, 16), Noise(48502, 32, 32)
    rng = random.Random(48503)
    ln = Lines(margin=4.0)
    for _ in range(18):
        a = rng.uniform(0, TAU)
        # a fibre from just inside the edge outward
        r0 = 19.5 + rng.uniform(-1.0, 1.5)
        bx, by = 32.0 + math.cos(a) * r0 * 1.12, 32.0 + math.sin(a) * r0 * 1.12
        bx, by = clamp(bx, 9.0, 55.0), clamp(by, 9.0, 55.0)
        ln_ = rng.uniform(3.0, 5.0)
        t = a + rng.uniform(-0.9, 0.9)
        ox, oy = math.cos(t), math.sin(t)
        ln.add([(bx, by), (bx + ox * ln_ * 0.5 + rng.uniform(-0.6, 0.6), by + oy * ln_ * 0.5),
                (clamp(bx + ox * ln_, 3.0, 61.0), clamp(by + oy * ln_, 3.0, 61.0))])
    ln.build(s, s)

    def fn(x, y):
        # the torn edge: a rounded square whose side wanders in and out
        d = sd_box(x, y, 32.0, 32.0, 22.0, 22.0, 5.0)
        d += 3.2 * n1.fbm(x / 6.0, y / 6.0, 3) + 1.2 * n2.fbm(x / 2.0, y / 2.0, 2)
        body = cover(d, 1.2)
        fibre = 0.5 * cover(ln.dist(x, y) - 0.3, 0.6) * (1 - smoothstep(26.0, 30.0, max(abs(x - 32.0), abs(y - 32.0))))
        return clamp(max(body, fibre))

    return field(img, fn).save("scrap_rim.png")


# --- Body (body.png) ------------------------------------------------------------------------------------------------
# 256 x 256, opaque, tiled both ways: a hide smoked at dusk: a fine pebbled leather grain, soft creases, faint smoke
# mottling (plum and a cooler smoky mauve), very faint pale chalk scuffs; quiet behind items; rescaled to BODY_MEAN (a deep plum-umber,
# clearly not Races - Orc's brown) so pale text and items read over it.

SCUFFS = [((30.0, 40.0), (58.0, 34.0)), ((150.0, 92.0), (171.0, 104.0)), ((200.0, 190.0), (232.0, 186.0)),
          ((70.0, 170.0), (84.0, 152.0)), ((110.0, 230.0), (138.0, 236.0)), ((226.0, 54.0), (240.0, 72.0))]


def body():
    s = 256
    broad = Noise(48401, 4, 4)
    soft = Noise(48402, 16, 16)
    pebble = Noise(48403, 128, 128)
    crease = Noise(48404, 8, 8)
    ln = Lines(margin=4.0)
    rng = random.Random(48405)
    for (a, b) in SCUFFS:
        pts = [a]
        for k in range(1, 5):
            t = k / 4
            pts.append((a[0] + (b[0] - a[0]) * t + rng.uniform(-1.2, 1.2), a[1] + (b[1] - a[1]) * t + rng.uniform(-1.2, 1.2)))
        ln.add_tiled(pts, 256.0, 256.0)
    ln.build(s, s)
    H = [0.0] * (s * s)
    T = [0.0] * (s * s)
    P = [0.0] * (s * s)
    C = [0.0] * (s * s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            pb = pebble.fbm(X / 2.0, Y / 2.0, 1)
            cr = 1 - abs(crease.fbm(X / 32.0, Y / 32.0, 3))
            crz = smoothstep(0.9, 0.99, cr)
            z = 0.09 * pb - 0.025 * crz + 0.04 * soft.fbm(X / 16, Y / 16, 3)
            H[y * s + x] = z
            m = broad.fbm(X / 64, Y / 64, 2)
            T[y * s + x] = 0.05 * m + 0.03 * soft.fbm(X / 16, Y / 16, 3) - 0.012 * crz
            P[y * s + x] = m
            C[y * s + x] = 0.06 * math.exp(-(ln.dist(X, Y) / 0.8) ** 2) * (0.6 + 0.4 * soft.fbm(X / 8, Y / 8, 2))
    plum, umber = (0.22, 0.13, 0.19), (0.215, 0.16, 0.16)
    base = []
    for y in range(s):
        for x in range(s):
            n = y * s + x
            gx = (H[y * s + (x + 1) % s] - H[y * s + (x - 1) % s]) * 0.5
            gy = (H[((y + 1) % s) * s + x] - H[((y - 1) % s) * s + x]) * 0.5
            ln_ = math.sqrt(gx * gx * 1.4 + gy * gy * 1.4 + 1.0)
            nx, ny, nz = -gx * 1.2 / ln_, -gy * 1.2 / ln_, 1.0 / ln_
            diff = nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]
            t = 1.0 + (diff - LIGHT[2]) * 0.9 + T[n] * 3.0
            col = mix(plum, umber, clamp(0.5 + 0.8 * P[n]))
            col = (col[0] * t, col[1] * t, col[2] * t)
            col = mix(col, (0.62, 0.58, 0.56), C[n] * 4.0)
            base.append(col)
    img = Image(s, s, (0.0, 0.0, 0.0, 1.0))
    chans = [img.r, img.g, img.b]
    for c in range(3):
        k = BODY_MEAN[c] / (sum(b[c] for b in base) / (s * s))
        chans[c][:] = [b[c] * k for b in base]
    return img.save("body.png")


# --- Shared pieces of the rest art -------------------------------------------------------------------------------------

def tusk_shape(x, y, ax, ay, bx, by, r0, bend):
    """A tusk from (ax, ay) (r0 thick) curving to a point at (bx, by), bowed sideways by bend: (distance, height, t)."""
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
        r = r0 * (1 - tt) ** 0.75 + 0.35
        if e - r < best:
            best, bt, be = e - r, tt, e / r
        px, py = qx, qy
    z = 2.0 * math.sqrt(max(0.0, 1 - min(1.0, be) ** 2)) * (1 - 0.3 * bt)
    return best, z, bt


def tusk_col(t):
    """Ivory, yellowing toward the root, its point bleached."""
    return mix(mix(BONE_DEEP, BONE, 0.6), IVORY, smoothstep(0.2, 0.9, t))


def bone_v(x, y, cx, hw):
    """A bone pole down the file at cx (half width hw), periodic over 256 down: (distance, height, colour, shine)."""
    v = (x - cx) / hw
    d = abs(x - cx) - hw
    z = hw * 0.55 * math.sqrt(max(0.0, 1 - min(1.0, v * v)))
    col, zz = bone_col(y % 256.0, BMID + v * BHW)
    return d, z + zz, col, 0.4


def bone_h(x, y, cy, hw, runes=True):
    """A bone pole across the file at cy (half height hw), periodic over 256 across."""
    v = (y - cy) / hw
    d = abs(y - cy) - hw
    z = hw * 0.55 * math.sqrt(max(0.0, 1 - min(1.0, v * v)))
    col, zz = bone_col(x % 256.0, BMID + v * BHW, runes)
    return d, z + zz, col, 0.4


def lashing(x, y, cx, cy, hx, hy, r=1.25, across=True):
    """A criss-cross sinew wrap round a pole at (cx, cy): wraps both ways over a hx x hy box, and a turn at each end.
    across: the pole runs across (the turns are upright); else down. (distance, height, colour)."""
    best, bz, bc = 99.0, 0.0, SINEW
    segs = []
    for k in (-1, 0, 1):
        o = k * (hx if across else hy) * 0.55
        if across:
            segs.append((cx - hx * 0.6 + o, cy - hy, cx + hx * 0.6 + o, cy + hy, 0.6))
            segs.append((cx + hx * 0.6 + o, cy - hy, cx - hx * 0.6 + o, cy + hy, 1.2))
        else:
            segs.append((cx - hx, cy - hy * 0.6 + o, cx + hx, cy + hy * 0.6 + o, 0.6))
            segs.append((cx - hx, cy + hy * 0.6 + o, cx + hx, cy - hy * 0.6 + o, 1.2))
    for sg in (-1, 1):
        if across:
            segs.append((cx + sg * hx * 1.25, cy - hy, cx + sg * hx * 1.25, cy + hy, 1.6))
        else:
            segs.append((cx - hx, cy + sg * hy * 1.25, cx + hx, cy + sg * hy * 1.25, 1.6))
    for (ax, ay, bx, by, lift) in segs:
        d, z, col = cord(x, y, ax, ay, bx, by, r, 3.2)
        if d < best:
            best, bz, bc = d, z + lift, col
    return best, bz, bc


def layered(w, h, parts, wrap_x=False, wrap_y=False, ss=2):
    img = Image(w, h)
    for fn, kw, sh in parts:
        part = surf(w, h, fn, ss=ss, **kw)
        if sh:
            cast(img, part, (sh[0], sh[1]), sh[2], sh[3], wrap_x=wrap_x, wrap_y=wrap_y, clip=False)
        else:
            layer(img, part)
    return img


# --- The frame (frame.png, frame_outer.png) ---------------------------------------------------------------------------
# frame.png 64 x 256, tiled down, straddling the bag's inner edge (the file's middle): a bleached bone pole (x 10 to 28)
# with faint carved runes, lashed with sinew criss-cross wraps every 128 (y 64 and 192); at each lashing a small curved
# tusk bound to the pole, pointing out toward the feather and up; on the body's side a fine twisted sinew cord (x 35)
# along the hide's edge. frame_outer.png the outer side's own drawing (shapes mirrored, the light not).

POLE_X, POLE_HW = 19.0, 8.5
LASH_Y = (64.0, 192.0)


def frame_art(right):
    w, h = 64, 256

    def mx(x):
        return 64.0 - x if right else x

    def pole(x, y):
        return bone_v(mx(x), y, POLE_X, POLE_HW)

    def tusks(x, y):
        X = mx(x)
        best, bz, bc = 99.0, 0.0, IVORY
        for ly in LASH_Y:
            for off in (-256.0, 0.0, 256.0):
                yy = y - off
                if abs(yy - ly) > 30:
                    continue
                d, z, t = tusk_shape(X, yy, 12.5, ly + 6.0, 7.0, ly - 18.5, 3.3, -3.6)
                if d < best:
                    best, bz, bc = d, z + 2.0, tusk_col(t)
        return best, bz, bc, 0.5

    def wraps(x, y):
        X = mx(x)
        best, bz, bc = 99.0, 0.0, SINEW
        for ly in LASH_Y:
            for off in (-256.0, 0.0, 256.0):
                yy = y - off
                if abs(yy - ly) > 16:
                    continue
                d, z, col = lashing(X, yy, POLE_X - 1.5, ly, POLE_HW + 2.0, 8.0, 1.2, across=False)
                if d < best:
                    best, bz, bc = d, z + 4.0, col
        return best, bz, bc, 0.3

    def edge_cord(x, y):
        X = mx(x)
        d, z, col = cord(X, y % 256.0, 35.5, -8.0, 35.5, 264.0, 1.3, 4.0)
        return d, z + 1.0, col, 0.3

    return layered(w, h, [
        (lambda x, y: edge_cord(x, y % 256.0), dict(gain=1.0, spec=0.25), (0.8, 1.2, 0.7, 0.5)),
        (lambda x, y: pole(x, y % 256.0), dict(gain=0.9, spec=0.35, gloss=24), (1.4, 1.8, 1.2, 0.55)),
        (lambda x, y: tusks(x, y % 256.0), dict(gain=1.0, spec=0.45, gloss=30), (1.0, 1.4, 0.9, 0.5)),
        (lambda x, y: wraps(x, y % 256.0), dict(gain=1.1, spec=0.3), (0.8, 1.2, 0.7, 0.55)),
    ], wrap_y=True)


def frame():
    frame_art(False).save("frame.png")
    return frame_art(True).save("frame_outer.png")


# --- Top, beads and base (top.png, beads.png, base.png) ------------------------------------------------------------------
# top.png 256 x 64, tiled across: a bone lintel (y 22 to 34) with faint runes, lashed with sinew every 128 (x 64 and
# 192), a faint ochre painted line along its face; along its top a slender row of small bone beads and teeth strung on
# a sinew cord (y 19), standing up (never hanging): a bead, a tooth, a bead... (TOP_BEADS the beads, TOP_TEETH the
# teeth); clear below y 44. beads.png the beads' and teeth's spirit-light glints alone (white, for ADD).
# base.png 256 x 32: a bone pole (y 5 to 13) lashed every 128, above a strip of wind-bent Nagrand grass, gold-green,
# bending toward the inner side (left); seamless across.

LINTEL_Y, LINTEL_HW = 28.0, 6.0
STRING_Y = 19.0
TOP_BEADS = [(5.0 + 10.6667 * k, STRING_Y) for k in range(24) if k % 3 != 1 and k % 12 not in (5, 6, 7)]
TOP_TEETH = [(5.0 + 10.6667 * k, STRING_Y) for k in range(24) if k % 3 == 1 and k % 12 not in (5, 6, 7)]


def top():
    w, h = 256, 64

    def lintel(x, y):
        d, z, col, sh = bone_h(x, y, LINTEL_Y, LINTEL_HW)
        paint = math.exp(-((y - (LINTEL_Y + 2.6)) / 0.8) ** 2) * (0.75 + 0.25 * GRAIN2.fbm(x / 6.0, 1.0, 2))
        col = mix(col, OCHRE, 0.55 * paint)
        return d, z, col, sh

    def string(x, y):
        d, z, col = cord(x % 256.0, y, -8.0, STRING_Y, 264.0, STRING_Y, 0.8, 3.0)
        return d, z + 1.0, col, 0.3

    def beads_teeth(x, y):
        best, bz, bc = 99.0, 0.0, BONE
        for (bx, by) in TOP_BEADS:
            dx = ((x - bx + 128) % 256) - 128
            dd = math.hypot(dx, (y - by) * 1.15)
            if dd - 3.0 < best:
                best = dd - 3.0
                bz = 3.0 * math.sqrt(max(0.0, 1 - (dd / 3.0) ** 2)) + 2.5
                bc = mix(BONE, IVORY, 0.3)
        for (tx, ty) in TOP_TEETH:
            dx = ((x - tx + 128) % 256) - 128
            if abs(dx) > 6:
                continue
            d, z, t = tusk_shape(dx, y, -1.0, ty + 1.5, 2.2, ty - 6.5, 2.3, 2.2)
            if d < best:
                best, bz, bc = d, z + 2.0, tusk_col(t)
        return best, bz, bc, 0.5

    def wraps(x, y):
        best, bz, bc = 99.0, 0.0, SINEW
        for lx in (64.0, 192.0):
            dx = ((x - lx + 128) % 256) - 128
            if abs(dx) > 14:
                continue
            d, z, col = lashing(dx, y, 0.0, LINTEL_Y, 7.0, LINTEL_HW + 1.5, 1.1, across=True)
            if d < best:
                best, bz, bc = d, z + 4.0, col
        return best, bz, bc, 0.3

    img = layered(w, h, [
        (lambda x, y: lintel(x % 256.0, y), dict(gain=0.9, spec=0.35, gloss=24), (1.2, 1.8, 1.1, 0.6)),
        (string, dict(gain=1.0, spec=0.25), (0.6, 0.9, 0.6, 0.45)),
        (lambda x, y: beads_teeth(x % 256.0, y), dict(gain=1.0, spec=0.5, gloss=30), (0.8, 1.2, 0.8, 0.5)),
        (lambda x, y: wraps(x % 256.0, y), dict(gain=1.1, spec=0.3), (0.8, 1.2, 0.7, 0.55)),
    ], wrap_x=True)
    return img.save("top.png")


def beads():
    w, h = 256, 64
    img = white(w, h)

    def fn(x, y):
        a = 0.0
        for (bx, by) in TOP_BEADS:
            dx = ((x - bx + 128) % 256) - 128
            dd = math.hypot(dx + 0.9, y - by + 0.9)
            a = max(a, cover(dd - 1.0, 0.8) * 0.9 + 0.45 * math.exp(-(dd / 2.6) ** 2) + 0.16 * math.exp(-(dd / 6.0) ** 2))
        for (tx, ty) in TOP_TEETH:
            dx = ((x - tx + 128) % 256) - 128
            dd = math.hypot(dx - 1.8, y - (ty - 5.0))
            a = max(a, 0.75 * math.exp(-(dd / 1.6) ** 2) + 0.2 * math.exp(-(dd / 4.5) ** 2))
        return clamp(a) * (1 - smoothstep(36.0, 44.0, y)) * smoothstep(0.0, 3.0, y)

    return field(img, fn).save("beads.png")


BASE_Y, BASE_HW = 9.0, 3.6


def grass_blades(seed, n, x0, x1, y_root, h_lo, h_hi, lean, width=(0.9, 1.6)):
    rng = random.Random(seed)
    blades = []
    for _ in range(n):
        rx = rng.uniform(x0, x1)
        hgt = rng.uniform(h_lo, h_hi)
        bend = lean * rng.uniform(0.6, 1.3) + rng.uniform(-0.12, 0.12)
        wdt = rng.uniform(*width)
        tone = rng.random()
        pts = []
        for k in range(7):
            t = k / 6
            pts.append((rx + bend * t * t * hgt, y_root - hgt * t + abs(bend) * 0.25 * hgt * t * t * t, wdt * (1 - t) + 0.25))
        blades.append((pts, tone))
    return blades


def grass_sample(blades, period=None):
    """Grass blades: (distance, height, colour, shine): gold at the tips, green at the root, a light along each."""
    def fn(x, y):
        best, bz, bc = 99.0, 0.0, GRASS
        for pts, tone in blades:
            for off in ((-period, 0.0, period) if period else (0.0,)):
                if abs(x - off - pts[0][0]) > 40:
                    continue
                d, t = sd_chain(x - off, y, pts)
                if d < best:
                    best = d
                    bz = 1.0 + 1.2 * t
                    root = mix(GRASS_DEEP, GRASS, 0.5 + 0.5 * tone)
                    bc = mix(root, mix(GRASS_GOLD, (0.92, 0.78, 0.46), tone * 0.5), smoothstep(0.1, 0.8, t))
        return best, bz, bc, 0.3
    return fn


def base():
    w, h = 256, 32
    blades = grass_blades(48601, 120, 0.0, 256.0, 33.0, 9.0, 21.0, -0.55)

    def pole(x, y):
        return bone_h(x, y, BASE_Y, BASE_HW, runes=False)

    def wraps(x, y):
        best, bz, bc = 99.0, 0.0, SINEW
        for lx in (32.0, 160.0):
            dx = ((x - lx + 128) % 256) - 128
            if abs(dx) > 12:
                continue
            d, z, col = lashing(dx, y, 0.0, BASE_Y, 5.0, BASE_HW + 1.2, 0.9, across=True)
            if d < best:
                best, bz, bc = d, z + 3.0, col
        return best, bz, bc, 0.3

    gs = grass_sample(blades, 256.0)
    img = layered(w, h, [
        (lambda x, y: pole(x % 256.0, y), dict(gain=0.9, spec=0.35, gloss=24), (1.0, 1.4, 0.9, 0.55)),
        (lambda x, y: wraps(x % 256.0, y), dict(gain=1.1, spec=0.3), (0.6, 1.0, 0.6, 0.5)),
        (lambda x, y: gs(x % 256.0, y), dict(gain=0.9, spec=0.2), (0.8, 1.0, 0.8, 0.45)),
    ], wrap_x=True)
    return img.save("base.png")


# --- Corners (corner_tl/tr/bl/br.png) ------------------------------------------------------------------------------------
# 64 x 64: two bone ends crossing at the file's middle (one across, one down, each ending past the crossing in its
# knobbly joint), bound with a sinew criss-cross knot, and each corner its own token: a tusk sweeping out (top left),
# two small teeth (top right), a curled tusk and a bead (bottom left), a long tusk curving down (bottom right). Drawn
# for the top left (the joints toward the outer corner) and mirrored for each corner (shapes, not light).

CORNER_TOKENS = [
    [(27.0, 25.0, 8.0, 6.0, 3.6, 4.0)],
    [(25.0, 26.0, 13.0, 14.0, 2.6, 2.0), (27.0, 24.0, 21.0, 8.0, 2.4, -1.5)],
    [(26.0, 26.0, 14.0, 9.0, 3.2, 7.0)],
    [(27.0, 26.0, 7.0, 20.0, 3.2, -5.0)],
]


def corners():
    s, cc = 64, 32.0
    hw = 6.0
    for idx, (name, fx, fy) in enumerate((("corner_tl.png", False, False), ("corner_tr.png", True, False),
                                          ("corner_bl.png", False, True), ("corner_br.png", True, True))):
        def mp(x, y, fx=fx, fy=fy):
            return (s - x if fx else x), (s - y if fy else y)

        def joint(X, Y, along_x):
            # a bone from the far edge to a knobbly joint at 14 (along x or y), half width hw
            if along_x:
                a, b = X, Y
            else:
                a, b = Y, X
            shaft = max(abs(b - cc) - hw, 11.0 - a)
            knobs = min(math.hypot(a - 11.0, b - (cc - 3.6)), math.hypot(a - 11.0, b - (cc + 3.6))) - 5.2
            d = smin(shaft, knobs, 2.5)
            v = (b - cc) / (hw + 2.0)
            z = (hw + 1.0) * 0.55 * math.sqrt(max(0.0, 1 - min(1.0, v * v)))
            col, zz = bone_col(a * 3.0 + (0 if along_x else 101.0), BMID + v * BHW, runes=False)
            return d, z + zz, col

        def bone_across(x, y):
            X, Y = mp(x, y)
            d, z, col = joint(X, Y, True)
            return d, z, col, 0.4

        def bone_down(x, y):
            X, Y = mp(x, y)
            d, z, col = joint(X, Y, False)
            return d, z + 2.0, col, 0.4

        def token(x, y, idx=idx):
            X, Y = mp(x, y)
            best, bz, bc = 99.0, 0.0, IVORY
            for (ax, ay, bx, by, r0, bend) in CORNER_TOKENS[idx]:
                d, z, t = tusk_shape(X, Y, ax, ay, bx, by, r0, bend)
                if d < best:
                    best, bz, bc = d, z + 5.0, tusk_col(t)
            if idx == 2:
                dd = math.hypot(X - 18.0, Y - 18.0)
                if dd - 2.6 < best:
                    best, bz, bc = dd - 2.6, 2.6 * math.sqrt(max(0.0, 1 - (dd / 2.6) ** 2)) + 6.0, OCHRE
            return best, bz, bc, 0.5

        def knot_(x, y):
            X, Y = mp(x, y)
            best, bz, bc = 99.0, 0.0, SINEW
            for k in (-1, 0, 1):
                o = 3.6 * k
                for (ax, ay, bx, by, lift) in ((cc - 9 + o, cc - 9 - o, cc + 9 + o, cc + 9 - o, 0.0),
                                               (cc + 9 + o, cc - 9 + o, cc - 9 + o, cc + 9 + o, 1.4)):
                    d, z, col = cord(X, Y, ax, ay, bx, by, 1.35, 3.2)
                    if d < best:
                        best, bz, bc = d, z + 7.0 + lift, col
            return best, bz, bc, 0.3

        img = layered(s, s, [
            (bone_across, dict(gain=0.9, spec=0.35, gloss=24), (1.2, 1.6, 1.0, 0.55)),
            (bone_down, dict(gain=0.9, spec=0.35, gloss=24), (1.2, 1.6, 1.0, 0.55)),
            (token, dict(gain=1.0, spec=0.45, gloss=30), (0.9, 1.3, 0.8, 0.5)),
            (knot_, dict(gain=1.1, spec=0.3), (0.8, 1.2, 0.7, 0.55)),
        ])
        img.save(name)


# --- Emblem and glow (crest.png, glow.png) --------------------------------------------------------------------------
# crest.png 128 x 128: the theme's own emblem: a howling wolf's head in bleached bone (its eye frost-blue) over a crescent
# of two tusks, on a disc of smoked hide glowing dusk pink toward its top, painted with a faint ochre ring, in a ring of four bone pieces lashed with sinew at
# the four diagonals. Centre (64, 64). glow.png 128: a soft round light (white, for ADD, tinted spirit blue).

def crest():
    s = 128
    cx, cy = 64.0, 64.0
    hn = Noise(48701, 8, 8)

    def disc(x, y):
        r = math.hypot(x - cx, y - cy)
        d = r - 48.5
        # smoked hide at dusk, Nagrand's pink sky glowing in it toward the top
        col = mix((0.62, 0.40, 0.48), (0.26, 0.17, 0.23), clamp(0.15 + (y - 20.0) / 80.0 + 0.2 * hn.fbm(x / 12, y / 12, 2)))
        col = mix(col, scale3(col, 0.7), smoothstep(36.0, 50.0, r) * 0.5)
        ring = math.exp(-((r - 42.0) / 1.4) ** 2)
        col = mix(col, OCHRE, 0.7 * ring)
        return d, 0.6 * hn.fbm(x / 6, y / 6, 2) + 1.2 * clamp(-d / 4.0) ** 0.5, col, 0.1

    def ring(x, y):
        r = math.hypot(x - cx, y - cy)
        a = math.atan2(y - cy, x - cx)
        d = abs(r - 53.0) - 4.6
        # four bone pieces, each ending in a rounded joint short of the lashings at the diagonals
        seg = (math.degrees(a) - 45.0) % 90.0
        gapd = (min(seg, 90.0 - seg) - 4.5) * math.radians(1.0) * r
        d = max(d, -gapd)
        v = (r - 53.0) / 4.6
        z = 3.0 * math.sqrt(max(0.0, 1 - min(1.0, v * v)))
        col, zz = bone_col((a + math.pi) * 40.0, BMID + v * BHW, runes=False)
        return d, z + zz, col, 0.4

    def lashes(x, y):
        best, bz, bc = 99.0, 0.0, SINEW
        for k in range(4):
            a = math.radians(45.0 + 90.0 * k)
            px, py = cx + 53.0 * math.cos(a), cy + 53.0 * math.sin(a)
            # in the lashing's own frame (u along the ring, v across)
            ux, uy = -math.sin(a), math.cos(a)
            lu, lv = (x - px) * ux + (y - py) * uy, (x - px) * math.cos(a) + (y - py) * math.sin(a)
            if abs(lu) > 10 or abs(lv) > 10:
                continue
            d, z, col = lashing(lu, lv, 0.0, 0.0, 4.5, 6.5, 1.0, across=True)
            if d < best:
                best, bz, bc = d, z + 4.0, col
        return best, bz, bc, 0.3

    def tusks(x, y):
        best, bz, bc = 99.0, 0.0, IVORY
        for sg in (-1, 1):
            d, z, t = tusk_shape(x, y, cx + sg * 5.0, 101.0, cx + sg * 38.0, 66.0, 6.0, sg * 10.0)
            if d < best:
                best, bz, bc = d, z + 2.0, tusk_col(t)
        return best, bz, bc, 0.5

    # the howling wolf's head (the spirit wolves' own drawing, larger), its muzzle to the sky, a ruff down to the tusks
    ang = 56.0
    k = 1.45
    hx, hy = 54.0, 62.0

    def wolf(x, y):
        lx, ly = to_local(x, y, hx, hy, ang)
        dh, dome, de, ink, st = head_parts(lx / k, ly / k, 12.0, ang)
        dh *= k
        neck = sd_taper(x, y, 58.0, 84.0, hx, hy, 15.0, 12.0)[0]
        ruff = sd_ell_rot(x, y, 56.0, 80.0, 17.0, 11.0, -20.0) + fur(x, y, 1.6)
        d = smin(smin(dh, neck, 4.0), ruff, 4.0)
        d = max(d, y - 92.0 + 1.0 * math.sin(x * 0.6))
        d = max(d, math.hypot(x - cx, y - cy) - 48.0)
        z = 3.0 * math.sqrt(clamp(-d / 6.0)) + (dome if dh < 0 else 0.0)
        col = mix(IVORY, BONE, clamp((y - 20.0) / 80.0))
        col = mix(col, scale3(BONE_DEEP, 0.85), 0.5 * st)
        if ink > 0:
            col = mix(col, (0.30, 0.22, 0.18), ink)
        return d, z, col, 0.35

    def eye(x, y):
        lx, ly = to_local(x, y, hx, hy, ang)
        ex, ey = lx / k - 17.0, ly / k + 2.2
        ca, sa = math.cos(math.radians(-14)), math.sin(math.radians(-14))
        eu, ev = ex * ca + ey * sa, -ex * sa + ey * ca
        d = sd_ellipse(eu, ev, 0.0, 0.0, 3.2, 1.4) * k
        return d, 1.0 + 1.0 * clamp(-d / 1.5), SPIRIT, 1.0

    img = layered(s, s, [
        (disc, dict(gain=0.7, spec=0.05), None),
        (tusks, dict(gain=1.0, spec=0.45, gloss=30), (1.0, 1.4, 1.0, 0.5)),
        (wolf, dict(gain=1.0, spec=0.3), (1.2, 1.6, 1.1, 0.55)),
        (eye, dict(gain=1.0, spec=0.9, gloss=40), None),
        (ring, dict(gain=0.9, spec=0.35, gloss=24), (1.4, 2.0, 1.3, 0.6)),
        (lashes, dict(gain=1.1, spec=0.3), (0.8, 1.2, 0.7, 0.55)),
    ])
    return img.save("crest.png")


def glow():
    s = 128
    img = white(s, s)
    return field(img, lambda x, y: math.exp(-(math.hypot(x - 64, y - 64) / 22.0) ** 2)
                 * (1 - smoothstep(46.0, 60.0, math.hypot(x - 64, y - 64)))).save("glow.png")


# --- The feather: the floating island, the sky, the wolf, the grass (island.png, falls_glow.png, sky.png, wolf.png,
# wolf_glow.png, grass.png) -----------------------------------------------------------------------------------------------
# island.png 128 x 128: a small Nagrand floating island: a grassy top (y 30 to 40), its earth and stone underside
# tapering down to a rocky point (y 92), lit from the top left; a thin waterfall falling from a notch in its right lip
# (FALLS_X) down to y 124, thinning to mist. falls_glow.png the waterfall's light alone (white, for ADD).
# sky.png 128 x 256: Nagrand's pink-channelled sky: soft diagonal channels of light, strongest at the top and gone by
# y 200 (white, for ADD, tinted Sky).
# wolf.png 128: the spirit wolf sitting, looking out (the howl's first frame, facing left: a full bag's feather is on the
# left); wolf_glow.png its outline and eye glowing (white, for ADD).
# grass.png 64 x 128: a tuft of tall Nagrand grass from the bottom middle, its seed heads gold (it sways about BOTTOM).

FALLS_X = 92.0


def island():
    s = 128
    rn = Noise(48801, 16, 16)

    def top_y(x):
        return 33.0 + 0.0022 * (x - 60.0) ** 2 + 1.5 * rn.fbm(x / 8, 0.5, 2)

    def underside(x, y):
        # the island's mass: a domed top, its underside a lumpy, ledged cone down to a rocky point
        t = clamp((y - 34.0) / 60.0)
        half = 47.0 * (1 - t) ** 0.65 * (1 - 0.18 * t) + 4.0 * rn.fbm(x / 7, y / 7, 2) + 2.5 * math.sin(y * 0.4)
        d = max(abs(x - 60.0 + 0.2 * (y - 34.0)) - half, top_y(x) - y, y - 96.0)
        notch = math.hypot(x - FALLS_X, y - top_y(FALLS_X)) - 3.0
        d = max(d, -notch)
        # a smaller rock hanging below it (part of it)
        d = smin(d, sd_ell_rot(x, y, 44.0, 84.0, 7.0, 5.0, -20.0) + 1.5 * rn.fbm(x / 4, y / 4, 2), 3.0)
        strata = math.sin(y * 0.55 + 2.0 * rn.fbm(x / 10, y / 10, 2))
        col = mix(EARTH, UMBER, 0.5 + 0.3 * strata)
        col = mix(col, (0.56, 0.48, 0.44), 0.45 * smoothstep(0.15, 0.6, rn.fbm(x / 5, y / 5 + 3, 2)))
        col = mix(col, scale3(SKY, 0.6), 0.3 * smoothstep(55.0, 92.0, y))
        z = 3.5 * clamp(-d / 6.0) ** 0.6 + 1.0 * rn.fbm(x / 3, y / 3, 2) + 0.5 * strata
        return d, z, col, 0.15

    blades = [(([(p[0], p[1] + top_y(pts[0][0]) - 36.0, p[2]) for p in pts]), tone) for pts, tone in
              grass_blades(48802, 70, 16.0, 104.0, 37.5, 3.0, 9.0, -0.5, (0.7, 1.2))]
    gs = grass_sample(blades)

    def turf(x, y):
        ty = top_y(x)
        d = max(abs(x - 60.0) - 47.0, abs(y - ty - 1.5) - 3.2)
        d = max(d, -(math.hypot(x - FALLS_X, y - top_y(FALLS_X)) - 3.0))
        col = mix(GRASS_DEEP, GRASS, 0.6 + 0.3 * rn.fbm(x / 4, y / 4, 2))
        dg, zg, cg, sg = gs(x, y)
        if dg < d:
            return dg, zg + 2.0, cg, sg
        return d, 1.5 + 0.5 * rn.fbm(x / 3, y / 3, 2), col, 0.2

    def falls(x, y):
        if y < 34.0:
            return 99.0, 0.0, SPIRIT, 0.0
        wob = 0.5 * math.sin(y * 0.35) + 0.2 * math.sin(y * 1.3)
        wdt = 1.6 * (1 - smoothstep(60.0, 120.0, y)) + 0.5
        d = abs(x - FALLS_X - wob) - wdt
        d = max(d, y - 122.0)
        col = mix((0.86, 0.94, 1.0), SPIRIT, 0.3 + 0.2 * math.sin(y * 0.9))
        return d, 0.6, col, 0.5

    img = layered(s, s, [
        (underside, dict(gain=1.0, spec=0.15), (1.2, 1.6, 1.0, 0.5)),
        (turf, dict(gain=0.9, spec=0.2), (0.6, 0.9, 0.6, 0.4)),
        (falls, dict(gain=0.5, spec=0.3), None),
    ])
    # the falls thin to mist toward their foot
    for y in range(s):
        k = 1 - smoothstep(96.0, 124.0, y + 0.5)
        for x in range(s):
            i = y * s + x
            if abs(x + 0.5 - FALLS_X) < 5 and y > 60:
                img.a[i] *= 0.4 + 0.6 * k
    return img.save("island.png")


def falls_glow():
    s = 128
    img = white(s, s)

    def fn(x, y):
        if y < 32.0:
            return 0.0
        wob = 0.5 * math.sin(y * 0.35) + 0.2 * math.sin(y * 1.3)
        d = abs(x - FALLS_X - wob)
        a = line_light(d, 0.8, 2.6, 0.4) * smoothstep(33.0, 40.0, y) * (1 - 0.5 * smoothstep(80.0, 120.0, y))
        a += 0.45 * math.exp(-(math.hypot((x - FALLS_X) / 2.5, y - 120.0) / 3.5) ** 2)
        return clamp(a) * (1 - smoothstep(124.0, 127.5, y))

    return field(img, fn).save("falls_glow.png")


def sky():
    w, h = 128, 256
    img = white(w, h)
    sn = Noise(48901, 8, 16)

    def fn(x, y):
        # long soft channels running down to the left, as Nagrand's sky is streaked
        u = (x + 0.55 * y) / 128.0
        ch = 0.5 + 0.5 * math.sin(TAU * (u * 3.0 + 0.4 * sn.fbm(x / 32, y / 32, 2)))
        ch = ch ** 3
        a = (0.35 + 0.65 * ch) * (0.7 + 0.3 * sn.fbm(x / 16, y / 16, 2))
        a *= (1 - smoothstep(30.0, 200.0, y)) * smoothstep(0.0, 6.0, y)
        a *= smoothstep(0.0, 10.0, x) * (1 - smoothstep(118.0, 127.5, x))
        return clamp(a * 0.9)

    return field(img, fn).save("sky.png")


def wolf_rest_sample():
    p = howl_poses()[0]
    return wolf_sample(howl_body(p), p)


def wolf():
    return frame_img(wolf_rest_sample(), flip=True).save("wolf.png")


def wolf_glow():
    s = 128
    smp = wolf_rest_sample()
    (hx, hy), ang, jaw = howl_poses()[0]
    D = [0.0] * (s * s)
    for y in range(s):
        for x in range(s):
            D[y * s + x] = smp(s - (x + 0.5), y + 0.5)[0]
    rim = [math.exp(-(abs(d) / 1.6) ** 2) * (0.55 if d < 0 else 0.45) + (0.18 * math.exp(-(d / 6.0) ** 2) if d > 0 else 0.0)
           for d in D]
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            i = y * s + x
            lx, ly = to_local(s - (x + 0.5), y + 0.5, hx, hy, ang)
            ex, ey = lx - 17.0, ly + 2.2
            ca, sa = math.cos(math.radians(-14)), math.sin(math.radians(-14))
            eu, ev = ex * ca + ey * sa, -ex * sa + ey * ca
            e = sd_ellipse(eu, ev, 0.0, 0.0, 3.0, 1.15)
            eye = cover(e, 0.7) + 0.6 * math.exp(-(max(e, 0.0) / 2.0) ** 2)
            edge = min(x, y, s - 1 - x, s - 1 - y)
            img.a[i] = clamp(max(rim[i], eye)) * smoothstep(0.0, 3.0, edge)
    return img.save("wolf_glow.png")


def grass():
    w, h = 64, 128
    blades = grass_blades(49001, 11, 24.0, 44.0, 126.0, 50.0, 108.0, -0.13, (1.1, 1.8))
    gs = grass_sample(blades)

    def heads(x, y):
        best, bz, bc = 99.0, 0.0, GRASS_GOLD
        for pts, tone in blades[:5]:
            tx, ty, _ = pts[-1]
            px, py, _ = pts[-3]
            d, t = sd_taper(x, y, px + (tx - px) * 0.3, py + (ty - py) * 0.3, tx, ty, 1.9, 0.6)
            if d < best:
                best, bz, bc = d, 2.0, mix(GRASS_GOLD, (0.95, 0.84, 0.52), 0.5 * tone)
        return best, bz, bc, 0.3

    img = layered(w, h, [(gs, dict(gain=0.9, spec=0.2), (0.6, 0.9, 0.6, 0.4)),
                         (heads, dict(gain=1.0, spec=0.25), (0.6, 0.9, 0.6, 0.4))])
    return img.save("grass.png")


# --- Small lights and bits (mote.png, glint.png, flake.png, ember.png, seed.png, streak.png, dust.png, grass_bit.png) -----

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
    s = 32
    img = white(s, s)

    def fn(x, y):
        d = math.hypot(x - 16, y - 16)
        return (math.exp(-(d / 2.6) ** 2) + 0.45 * math.exp(-(d / 6.5) ** 2)) * (1 - smoothstep(12.0, 15.0, d))

    return field(img, fn).save("mote.png")


def glint():
    return star(32, 9.0, 1.6, (0.12, 5.0)).save("glint.png")


def ember():
    """32: a spirit spark (not fire): a bright point and a soft halo, a faint four-point twinkle."""
    return star(32, 6.0, 1.4, (0.3, 4.0), rays=0.5, diag=0.0, cut=14.0).save("ember.png")


def flake():
    """32: a puff of grass fluff: fine hairs radiating from a point, soft (white, for tinting)."""
    s = 32
    img = white(s, s)
    ln = Lines(margin=4.0)
    rng = random.Random(49101)
    c = 16.0
    for k in range(11):
        a = TAU * k / 11 + rng.uniform(-0.15, 0.15)
        r = rng.uniform(8.0, 11.5)
        bend = rng.uniform(-0.25, 0.25)
        pts = [(c + math.cos(a + bend * t) * r * t, c + math.sin(a + bend * t) * r * t) for t in (0.0, 0.35, 0.7, 1.0)]
        ln.add(pts)
    ln.build(s, s)

    def fn(x, y):
        r = math.hypot(x - c, y - c)
        return (0.55 * line_light(ln.dist(x, y), 0.3, 1.2, 0.35) + 0.6 * math.exp(-(r / 2.0) ** 2)
                + 0.15 * math.exp(-(r / 7.0) ** 2)) * (1 - smoothstep(13.0, 15.5, r))

    return field(img, fn).save("flake.png")


def seed():
    """32, its own colour: a grass seed (a gold husk) trailing a tuft of pale fluff, lit from the top left."""
    s = 32
    ln = Lines(margin=4.0)
    rng = random.Random(49201)
    for k in range(7):
        a = math.radians(-150.0 + 22.0 * k + rng.uniform(-6, 6))
        r = rng.uniform(8.0, 11.0)
        ln.add([(18.0, 18.0), (18.0 + math.cos(a) * r * 0.5, 18.0 + math.sin(a) * r * 0.5 - 0.6),
                (18.0 + math.cos(a) * r, 18.0 + math.sin(a) * r)])
    ln.build(s, s)
    fluff = white(s, s)

    def fl(x, y):
        return 0.8 * line_light(ln.dist(x, y), 0.35, 1.1, 0.35) * (1 - smoothstep(13.0, 15.5, math.hypot(x - 16, y - 16)))

    field(fluff, fl)
    for i in range(s * s):
        fluff.r[i], fluff.g[i], fluff.b[i] = 0.96, 0.94, 0.88

    def husk(x, y):
        d = sd_ell_rot(x, y, 21.5, 21.5, 4.2, 1.9, 45.0)
        z = 1.6 * clamp(-d / 1.5) ** 0.6
        return d, z, mix(GRASS_GOLD, OCHRE, 0.3), 0.4

    img = surf(s, s, husk, ss=2, gain=1.0, spec=0.3)
    return layer(fluff, img).save("seed.png")


def streak():
    """256 x 16: a streak of wind, its head at the right end, thin and soft, fading out toward its tail (white)."""
    w, h = 256, 16
    img = white(w, h)

    def fn(x, y):
        t = x / w
        thick = 0.6 + 1.4 * t
        d = abs(y - 8.0)
        a = (cover(d - thick * 0.5, 0.8) * 0.7 + 0.3 * math.exp(-(d / (thick * 1.6)) ** 2))
        return clamp(a) * smoothstep(0.0, 0.8, t) ** 1.5 * (1 - smoothstep(0.9, 1.0, t))

    return field(img, fn).save("streak.png")


def dust():
    s = 64
    img = white(s, s)
    n = Noise(49301, 8, 8)

    def fn(x, y):
        wx, wy = x + 4.0 * n.fbm(x / 10, y / 10, 2), y + 4.0 * n.fbm(x / 10 + 5, y / 10 + 3, 2)
        a = 0.0
        for (cx, cy, r, k) in ((30.0, 34.0, 12.0, 0.75), (39.0, 28.0, 8.0, 0.5), (23.0, 27.0, 7.0, 0.4)):
            a += k * math.exp(-(math.hypot(wx - cx, wy - cy) / r) ** 2)
        return clamp(a) * (1 - smoothstep(26.0, 31.0, math.hypot(x - 32, y - 32)))

    return field(img, fn).save("dust.png")


def grass_bit():
    """32, its own colour: a torn blade of grass, its torn end ragged, gold-green, lit from the top left."""
    s = 32

    def sample(x, y):
        pts = [(7.0, 25.0, 1.9), (13.0, 19.0, 1.8), (19.0, 12.5, 1.4), (25.0, 6.0, 0.35)]
        d, t = sd_chain(x, y, smooth_chain(pts, 4))
        rag = 0.8 * math.sin(x * 2.3 + y * 1.7)
        d = max(d, -(x + y - 30.0 + rag) * 0.7)
        col = mix(GRASS, GRASS_GOLD, smoothstep(0.3, 1.0, t))
        z = 1.2 * clamp(-d / 1.2) ** 0.6
        return d, z, col, 0.3

    return surf(s, s, sample, ss=2, gain=1.0, spec=0.3).save("grass_bit.png")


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
            return dd, 1.4 * math.sqrt(max(0.0, 1 - e * e)) + 2.0, rim(x, y), 0.6

        layer(img, surf(w, h, rimf, ss=2, gain=1.1, spec=0.45))
    return img


TAB_PTS = (bezier((1.0, 16.0), (3.5, 8.0), (9.0, 2.5), (17.0, 1.0), 12) + [(127.0, 1.0), (127.0, 31.0), (17.0, 31.0)]
           + bezier((17.0, 31.0), (9.0, 29.5), (3.5, 24.0), (1.0, 16.0), 12)[1:-1])


def tab_outer(x, y):
    return sd_poly(x, y, TAB_PTS)


def stitch_row(img, y0, x0, x1, every=8.0, col=None):
    """Sinew stitches along a tab's edge: short slanted cords, every few pixels, over what is drawn."""
    def fn(x, y):
        best, bz, bc = 99.0, 0.0, SINEW
        k = math.floor((x - x0) / every)
        for j in (k - 1, k, k + 1):
            sx = x0 + j * every
            if sx < x0 - 0.1 or sx > x1:
                continue
            d, z, c = cord(x, y, sx, y0 + 1.2, sx + 3.5, y0 - 1.2, 0.75, 2.0)
            if d < best:
                best, bz, bc = d, z + 3.0, col or c
        return best, bz, bc, 0.3

    part = surf(img.w, img.h, fn, ss=2, gain=1.1, spec=0.3)
    for i in range(img.w * img.h):
        if img.a[i] <= 0:
            part.a[i] = 0.0
    cast(img, part, (0.5, 0.8), 0.6, 0.5, clip=True)


def tabs():
    hn = Noise(49401, 32, 8)

    def hide(x, y):
        v = hn.fbm(x / 6, y / 4, 2)
        return mix((0.30, 0.20, 0.20), (0.40, 0.28, 0.24), clamp(0.45 + 0.4 * v - 0.25 * (y - 16) / 16)), 0.25 * v

    img = plate_img(128, 32, tab_outer, hide, rim=lambda x, y: mix(BONE_DEEP, BONE, 0.3), rim_w=1.0)
    stitch_row(img, 5.5, 18.0, 122.0)
    stitch_row(img, 26.5, 18.0, 122.0)
    img.save("tab.png")

    def painted(x, y):
        v = hn.fbm(x / 6, y / 4 + 5, 2)
        col = mix((0.34, 0.22, 0.20), (0.44, 0.30, 0.25), clamp(0.45 + 0.4 * v))
        band = smoothstep(9.5, 11.0, y) * (1 - smoothstep(21.0, 22.5, y))
        col = mix(col, mix(OCHRE, scale3(OCHRE, 0.75), 0.4 + 0.3 * v), 0.85 * band)
        return col, 0.25 * v

    sel = plate_img(128, 32, tab_outer, painted, bevel=2.6, rim=lambda x, y: mix(BONE, IVORY, 0.3), rim_w=1.8, spec=0.35)
    # chalk zigzags painted along its top and bottom edges, a bone bead at its tip
    tint_in(sel, lambda x, y: cover(abs(y - 6.0 - 1.4 * abs(((x / 3.0) % 2.0) - 1.0)) - 0.55, 0.5) * smoothstep(16.0, 20.0, x),
            CHALK, 0.85, 0.25, 0.8)
    tint_in(sel, lambda x, y: cover(abs(y - 26.0 + 1.4 * abs(((x / 3.0) % 2.0) - 1.0)) - 0.55, 0.5) * smoothstep(16.0, 20.0, x),
            CHALK, 0.85, 0.25, 0.8)

    def bead(x, y):
        dd = math.hypot(x - 9.0, y - 16.0)
        return dd - 3.4, 3.4 * math.sqrt(max(0.0, 1 - (dd / 3.4) ** 2)) + 3.0, IVORY, 0.8

    cast(sel, surf(128, 32, bead, ss=2, gain=1.1, spec=0.6, gloss=30), (0.6, 0.9), 0.6, 0.5, clip=True)
    return sel.save("tab_selected.png")


BUTTON_PTS = [(0.5, 7.0), (7.0, 0.5), (121.0, 0.5), (127.5, 7.0), (127.5, 25.0), (121.0, 31.5), (7.0, 31.5), (0.5, 25.0)]


def button_outer(x, y):
    return sd_poly(x, y, BUTTON_PTS)


def buttons():
    for name, col, rim in (("button.png", (0.62, 0.38, 0.17), BONE), ("button_plain.png", (0.24, 0.17, 0.18), BONE),
                           ("button_danger.png", (0.56, 0.21, 0.15), mix(BONE, OCHRE, 0.3))):
        def colfn(x, y, col=col):
            return scale3(col, 1.0 - 0.12 * (y - 16) / 16), 0.0

        img = plate_img(128, 32, button_outer, colfn, bevel=2.6, rim=lambda x, y, rim=rim: rim, rim_w=1.5, spec=0.3)
        # a small bone fang at each end (outside the stretched middle)
        for cx in (6.0, 122.0):
            tint_in(img, lambda x, y, cx=cx: cover(max(abs(x - cx) - (20.5 - y) * 0.3, 11.0 - y, y - 20.5), 0.6), IVORY,
                    0.8, 0.2, 0.8)
        img.save(name)


def line():
    w, h = 64, 16
    img = white(w, h)

    def fn(x, y):
        d = abs(y - 8.0)
        a = cover(d - 0.7, 0.6) + 0.35 * math.exp(-(d / 2.0) ** 2)
        for c in (16.0, 48.0):
            # a small fang standing on the line
            dd = max(abs(x - c) - (8.0 - y) * 0.32, 4.5 - y, y - 8.0)
            a += cover(dd, 0.7) + 0.25 * math.exp(-(max(dd, 0.0) / 2.5) ** 2)
        return clamp(a)

    return field(img, fn).save("line.png")


def edge():
    w, h = 64, 16
    img = white(w, h)
    n1, n2 = Noise(49501, 16, 4), Noise(49502, 32, 8)

    def fn(x, y):
        depth = 5.0 + 3.0 * n1.fbm(x / 4, 0.5, 2)
        a = clamp(1 - y / depth) ** 1.4 * (0.85 + 0.15 * n2.fbm(x / 2, y / 2, 2))
        a += 0.25 * math.exp(-(y / (depth * 1.4)) ** 2)
        return clamp(a) * (1 - smoothstep(10.0, 15.5, y))

    return field(img, fn).save("edge.png")


# --- Checks ---------------------------------------------------------------------------------------------------------

FILES = {"body.png": (256, 256), "frame.png": (64, 256), "frame_outer.png": (64, 256), "top.png": (256, 64),
         "beads.png": (256, 64), "base.png": (256, 32), "corner_tl.png": (64, 64), "corner_tr.png": (64, 64),
         "corner_bl.png": (64, 64), "corner_br.png": (64, 64), "crest.png": (128, 128), "glow.png": (128, 128),
         "island.png": (128, 128), "falls_glow.png": (128, 128), "sky.png": (128, 256), "wolf.png": (128, 128),
         "wolf_glow.png": (128, 128), "grass.png": (64, 128), "mote.png": (32, 32), "glint.png": (32, 32),
         "ember.png": (32, 32), "flake.png": (32, 32), "seed.png": (32, 32), "streak.png": (256, 16),
         "tab.png": (128, 32), "tab_selected.png": (128, 32), "button.png": (128, 32), "button_plain.png": (128, 32),
         "button_danger.png": (128, 32), "edge.png": (64, 16), "line.png": (64, 16),
         "bone.png": (256, 32), "bone_end.png": (64, 32), "knot.png": (64, 64), "lace.png": (64, 16),
         "hem.png": (256, 32), "wolf_howl.png": (512, 128), "wolf_run.png": (512, 128), "howl_ring.png": (128, 128),
         "wisp.png": (64, 64), "dust.png": (64, 64), "grass_bit.png": (32, 32), "scrap_rim.png": (64, 64)}

WHITE = ["beads.png", "glow.png", "falls_glow.png", "sky.png", "wolf_glow.png", "mote.png", "glint.png", "ember.png",
         "flake.png", "streak.png", "edge.png", "line.png", "howl_ring.png", "wisp.png", "dust.png", "scrap_rim.png"]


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


def check_band(name, y0, y1, label):
    """A strip's art solid on rows y0..y1 (inside, all columns) and clear outside; its edge rows even across."""
    w, h, px = read_rgba(name)
    a0, a1 = int(math.floor(y0 + 0.5)), int(math.ceil(y1 - 0.5))
    inner = min(px[y * w + x][3] for y in range(a0 + 1, a1 - 1) for x in range(w))
    outside = [y for y in range(h) if y + 1 <= y0 - 0.5 or y >= y1 + 0.5]
    outer = max(px[y * w + x][3] for y in outside for x in range(w)) if outside else 0
    rows = [[px[y * w + x][3] for x in range(w)] for y in (a0, a1 - 1)]
    flat = max(max(r) - min(r) for r in rows)
    return report("%s on the band y %.1f..%.1f: least alpha inside %d, most outside %d, edge rows even (spread %d)" % (
        label, y0, y1, inner, outer, flat), inner == 255 and outer <= 2 and flat <= 3)


def check_engine():
    """The engine's canvas geometry: the bone, its end, the lace and the hem; the wolves' paws, muzzle and jaws."""
    ok = True
    ok &= check_band("bone.png", BY0, BY1, "bone.png bone")
    ok &= check_seam("bone.png", True)
    w, h, px = read_rgba("bone.png")
    ew, eh, ep = read_rgba("bone_end.png")
    diff = max(max(abs(ep[y * ew][c] - px[y * w][c]) for c in range(4)) for y in range(eh))
    ok &= report("bone_end.png column 0 is bone.png's column 0 (largest channel step %d)" % diff, diff == 0)
    mid = int(BMID)
    reach = max(x for x in range(ew) if ep[mid * ew + x][3] > 128) + 1
    reach_any = max(x for x in range(ew) for y in range(eh) if ep[y * ew + x][3] > 128) + 1
    beyond = max(ep[y * ew + x][3] for y in range(eh) for x in range(int(BONE_END_AT * 64) + 2, ew))
    ok &= report("bone_end.png round end by x %d (EndAt %.1f; at the middle row %d), clear past it (alpha %d)" % (
        reach_any, BONE_END_AT * 64, reach, beyond), abs(reach_any - BONE_END_AT * 64) <= 1.5 and beyond <= 2)
    ok &= check_edges("bone_end.png", ("left",))
    ok &= check_band("lace.png", LACE_BAND[0] * 16, LACE_BAND[1] * 16, "lace.png cord")
    ok &= check_seam("lace.png", True)
    hw_, hh_, hp = read_rgba("hem.png")
    above = max(hp[y * hw_ + x][3] for y in range(int(HEM_EDGE * hh_)) for x in range(hw_))
    below = min(hp[y * hw_ + x][3] for y in range(int(HEM_EDGE * hh_) + 1, 26) for x in range(hw_))
    ok &= report("hem.png nothing above its edge y %.0f (most alpha %d), hide below (least alpha to y 26: %d)" % (
        HEM_EDGE * hh_, above, below), above == 0 and below == 255)
    ok &= check_seam("hem.png", True)
    rw, rh, rp = read_rgba("scrap_rim.png")
    least = min(rp[y * rw + x][3] for y in range(16, 48) for x in range(16, 48))
    ok &= report("scrap_rim.png opaque in the middle (least alpha in 16..48: %d)" % least, least == 255)
    # the howl: the forepaws, the muzzle, the body still below the neck, every frame clear at its edges
    w, h, px = read_rgba("wolf_howl.png")
    for f in range(4):
        cols = range(f * FRAME + 54, f * FRAME + 76)
        bottom = max(y for y in range(h) for x in cols if px[y * w + x][3] > 128) + 1
        xs = [x - f * FRAME + 0.5 for x in cols for y in range(bottom - 3, bottom) if px[y * w + x][3] > 128]
        mx = sum(xs) / len(xs)
        ok &= report("wolf_howl.png frame %d forepaws: bottom %d, middle x %.1f (Paws %.1f, %.1f)" % (
            f + 1, bottom, mx, HOWL_PAWS[0] * FRAME, HOWL_PAWS[1] * FRAME),
            abs(bottom - HOWL_PAWS[1] * FRAME) <= 1.0 and abs(mx - HOWL_PAWS[0] * FRAME) <= 2.0)
    (hx, hy), a4, _ = howl_poses()[3]
    tx, ty = HOWL_MUZZLE[0] * FRAME, HOWL_MUZZLE[1] * FRAME
    ux, uy = (tx - hx), (ty - hy)
    ln = math.hypot(ux, uy)
    ux, uy = ux / ln, uy / ln
    pts = [(x - 3 * FRAME + 0.5, y + 0.5) for y in range(h) for x in range(3 * FRAME, 4 * FRAME) if px[y * w + x][3] > 128]
    tip = max(pts, key=lambda p: p[0] * ux + p[1] * uy)
    ok &= report("wolf_howl.png frame 4 muzzle tip at (%.1f, %.1f) (Muzzle %.1f, %.1f)" % (tip[0], tip[1], tx, ty),
                 math.hypot(tip[0] - tx, tip[1] - ty) <= 1.5)
    worst = 0
    for f in range(1, 4):
        for y in range(96, h):
            for x in range(FRAME):
                a, b = px[y * w + x], px[y * w + f * FRAME + x]
                worst = max(worst, max(abs(a[c] - b[c]) for c in range(4)))
    ok &= report("wolf_howl.png below the neck (rows 96 on) the same in every frame (largest step %d)" % worst, worst <= 2)
    ok &= check_edges("wolf_howl.png", (), 10, 4)
    # the run: the jaws inside the head at RUN_JAWS in every frame, every frame clear at its edges
    w, h, px = read_rgba("wolf_run.png")
    jx, jy = int(RUN_JAWS[0] * FRAME), int(RUN_JAWS[1] * FRAME)
    for f in range(4):
        a = min(px[(jy + dy) * w + f * FRAME + jx + dx][3] for dx in (-1, 0, 1) for dy in (-1, 0, 1))
        span = [x for x in range(FRAME) if any(px[y * w + f * FRAME + x][3] > 128 for y in range(h))]
        ok &= report("wolf_run.png frame %d jaws at (%.1f, %.1f) inside the head (least alpha round it %d), drawn x %d..%d" % (
            f + 1, RUN_JAWS[0] * FRAME, RUN_JAWS[1] * FRAME, a, span[0], span[-1] + 1), a == 255)
    ok &= check_edges("wolf_run.png", (), 10, 4)
    return ok


def check():
    ok = check_files()
    for name, ways in (("body.png", (True, False)), ("frame.png", (False,)), ("frame_outer.png", (False,)),
                       ("top.png", (True,)), ("beads.png", (True,)), ("base.png", (True,)), ("line.png", (True,)),
                       ("edge.png", (True,))):
        for across in ways:
            ok &= check_seam(name, across)
    for name in ("crest.png", "glow.png", "mote.png", "glint.png", "ember.png", "flake.png", "seed.png", "island.png", "falls_glow.png", "wolf.png",
                 "wolf_glow.png", "knot.png", "howl_ring.png", "wisp.png", "dust.png", "grass_bit.png", "streak.png", "scrap_rim.png"):
        ok &= check_edges(name)
    for name, sides in (("top.png", ("left", "right")), ("beads.png", ("left", "right")),
                        ("base.png", ("left", "right", "bottom")), ("frame.png", ("top", "bottom")),
                        ("frame_outer.png", ("top", "bottom")), ("line.png", ("left", "right")),
                        ("edge.png", ("left", "right", "top")), ("grass.png", ("bottom",)), ("sky.png", ()),
                        # the corners' bones run on past the file's edges toward the body (into the side and top pieces)
                        ("corner_tl.png", ("right", "bottom")), ("corner_tr.png", ("left", "bottom")),
                        ("corner_bl.png", ("right", "top")), ("corner_br.png", ("left", "top"))):
        ok &= check_edges(name, sides)
    for name in ("button_plain.png", "button.png", "button_danger.png"):
        ok &= check_middle(name)
    for name in WHITE:
        ok &= check_white(name)
    col, lu, cov = stats("body.png")
    ok &= report("body.png  mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f" % (col[0], col[1], col[2], lu, cov),
                 0.06 < lu < 0.2 and cov > 0.99 and all(abs(col[c] - BODY_MEAN[c]) < 0.01 for c in range(3)))
    ok &= check_engine()
    return ok


MAKERS = [wolf_howl, wolf_run, bone, bone_end, knot, lace, hem, howl_ring, wisp, scrap_rim, dust, grass_bit, flake, mote, body,
          frame, top, beads, base, corners, crest, glow, island, falls_glow, sky, wolf, wolf_glow, grass, glint, ember,
          seed, streak, tabs, buttons, line, edge]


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
