#!/usr/bin/env python3
# Makes the Aero Glass theme's art (a BetterBags Next theme): clean, glossy, luminous desktop glass in the style of
# 2007's translucent window frames: teal-to-blue glass with a glossy caption, crisp 1-pixel dark outer and light inner
# lines, rounded corners, faint streaks, soft out-of-focus lights; a glass orb, a glass analogue clock gadget, an aurora
# ribbon and bokeh; and the glaze engine's art (a glass window drawn as a 9-slice source and a ghost window with blurred
# content, a glass taskbar band and its glossy button, a hot-track glow, a diagonal specular sweep, a four-point
# sparkle, a floor reflection). No logo, flag, four-pane mark, wallpaper or product name is drawn: every shape is the
# theme's own reading of the style (see themes/next/AeroGlass.lua for the research quoted and what is this theme's own).
# Lit from the top left, supersampled. Every random source is seeded: runs are byte-identical. Standard library only;
# the shared helpers (PNG, noise, shading, checks) are tools/next_haranir.py's, copied.
#
# The chrome geometry (one function, chrome(), draws every band, so the rest pieces and window.png match exactly), in
# theme units, for a body W x H:
#   the window is the body grown 12 on its inner side, 12 on its outer side and 12 below it; its caption is the body's
#   own top 28 rows (the title sits in it); its four outer corners are rounded, radius 8. window.png (256 x 256, one
#   pixel a unit) is that window as a 9-slice source: Left 12, Right 12, Top 28, Bottom 12; its interior (12..244 across,
#   28..244 down) is the body's art's place below the caption. The theme places the same bands as ornaments: top.png over
#   the body's top 28 (Y 0), the corners' top pieces 12 x 28 beside it outside the body, frame.png / frame_outer.png 12
#   wide outside the body's sides from 28 down, base.png 12 tall under the body, the bottom corners 12 x 12.
# Run from the addon's root:
#   python3 tools/next_aeroglass.py                (everything, then the checks)
#   python3 tools/next_aeroglass.py window sweep   (only those)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "AeroGlass")

# The light: from the top left and in front (y down, as the files are).
LIGHT = (-0.55, -0.62, 0.56)
_ln = math.sqrt(sum(c * c for c in LIGHT))
LIGHT = tuple(c / _ln for c in LIGHT)
HALF = (LIGHT[0], LIGHT[1], LIGHT[2] + 1.0)
_hn = math.sqrt(sum(c * c for c in HALF))
HALF = tuple(c / _hn for c in HALF)
TAU = 2 * math.pi
SHADE = (0.01, 0.02, 0.04)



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




# --- Palette (the theme's names: themes/next/AeroGlass.lua) -----------------------------------------------------------

INK = (0.03, 0.06, 0.10)
GLASSDEEP = (0.05, 0.12, 0.18)
GLASS = (0.30, 0.55, 0.72)
SKY = (0.58, 0.80, 0.96)
AQUA = (0.45, 0.92, 0.96)
SHEEN = (0.92, 0.97, 1.0)
AURORA = (0.42, 0.95, 0.70)
HOT = (0.40, 0.78, 1.0)
CLOSE = (0.80, 0.20, 0.13)
CLOSEGLOW = (1.0, 0.50, 0.30)
WHITE3 = (1.0, 1.0, 1.0)
# The frame's glass: the caption's lit top (teal), the bands at their outer face (teal) and inner face (blue).
CAP_HI = (0.46, 0.74, 0.86)
BAND_OUT = (0.30, 0.56, 0.70)
BAND_IN = (0.15, 0.33, 0.52)
# body.png's mean colour, checked.
BODY_MEAN = (0.058, 0.127, 0.186)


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


def light_field(w, h, fn, ss=2):
    """White light: fn(x, y) -> alpha, averaged over ss x ss samples."""
    img = white(w, h)
    offs = [(i + 0.5) / ss for i in range(ss)]
    for y in range(h):
        for x in range(w):
            a = sum(fn(x + ox, y + oy) for oy in offs for ox in offs) / (ss * ss)
            img.a[y * w + x] = clamp(a)
    return img


# --- The chrome: one function for every band -------------------------------------------------------------------------

CAP, SIDE, BOT, RAD = 28, 12, 12, 8


def streaks(u, v):
    """Faint diagonal streaks of lighter glass, rising to the right as the body's and the sweep's do; repeat every 128
    units both ways."""
    s1 = max(0.0, math.sin(TAU * (u + v) / 128.0 + 0.4)) ** 10
    s2 = max(0.0, math.sin(TAU * (2 * u + 3 * v) / 128.0 + 1.9)) ** 14
    s3 = max(0.0, math.sin(TAU * (3 * u + 2 * v) / 128.0 + 4.1)) ** 18
    return 0.55 * s1 + 0.3 * s2 + 0.25 * s3


def chrome(u, v, W, H):
    """The glass frame of a window W x H units at (u, v) (y down): (colour, alpha); None outside it; "in" inside its
    interior (below the caption, inside the bands)."""
    d_out = sd_box(u, v, W * 0.5, H * 0.5, W * 0.5, H * 0.5, RAD)
    if d_out > 0:
        return None
    e = -d_out
    ix0, ix1, iy0, iy1 = SIDE, W - SIDE, CAP, H - BOT
    d_in = sd_box(u, v, (ix0 + ix1) * 0.5, (iy0 + iy1) * 0.5, (ix1 - ix0) * 0.5, (iy1 - iy0) * 0.5)
    if d_in <= 0:
        return "in"
    # how much this part of the frame faces the light (top and left edges 1, right and bottom 0), blended smoothly by
    # how near each edge is
    wl, wt = 1.0 / (u + 0.5) ** 3, 1.0 / (v + 0.5) ** 3
    wr, wb = 1.0 / (W - u + 0.5) ** 3, 1.0 / (H - v + 0.5) ** 3
    lit = (wl + wt) / (wl + wt + wr + wb)
    a_in = clamp(e / SIDE)
    k = lerp(0.86, 1.12, lit) - 0.18 * a_in * lit
    band = scale3(mix(BAND_OUT, BAND_IN, a_in), k)
    st = streaks(u, v)
    if v < CAP:
        base = mix(CAP_HI, band, smoothstep(0.0, CAP, v) ** 0.8)
        # the caption's gloss: a bright upper half with a soft lower edge
        gloss = 0.32 * (1 - smoothstep(10.5, 15.5, v)) * (1.0 - 0.45 * v / 13.0)
        low = 0.10 * smoothstep(17.0, 27.0, v)
        alpha = 0.90
    else:
        base = band
        gloss = 0.12 * (1 - a_in) * lit
        low = 0.0
        alpha = 0.84
    # a tiny specular glint at the top left corner (the light's side)
    glint_ = 0.85 * math.exp(-((u - 5.0) ** 2 + (v - 3.5) ** 2) / 5.0) + 0.3 * math.exp(-((v - 2.5) ** 2) / 1.2
                                                                                       - (u - 8.0) ** 2 / 40.0)
    col = mix(base, SHEEN, clamp(gloss + 0.16 * st + glint_))
    col = mix(col, AQUA, low)
    alpha = clamp(alpha + 0.4 * gloss + 0.06 * st)
    # the crisp lines: the dark outer edge, a light line inside it, and at the inner edge a light then a dark line
    if e < 1.0:
        return INK, 0.95
    if e < 2.0:
        col = mix(col, SHEEN, 0.30 + 0.40 * lit)
        alpha = max(alpha, 0.94)
    if d_in < 1.0:
        col = mix(col, INK, 0.70)
        alpha = max(alpha, 0.92)
    elif d_in < 2.0:
        col = mix(col, SHEEN, 0.12 + 0.18 * lit)
    return col, alpha


def chrome_piece(name, wpx, hpx, u0, u1, v0, v1, W=4096.0, H=4096.0, ss=3):
    """A rest piece: the window's bands from u0..u1, v0..v1 of a large window (so corners and tiles come out as the
    engine's window.png draws them), wpx x hpx pixels."""
    su, sv = (u1 - u0) / wpx, (v1 - v0) / hpx

    def fn(x, y):
        s = chrome(u0 + x * su, v0 + y * sv, W, H)
        return None if s is None or s == "in" else s

    return render(wpx, hpx, fn, ss).save(name)


# --- Body (body.png), its sheen (sheen.png) ---------------------------------------------------------------------------

def body():
    n1, n2, n3 = Noise(5101, 8, 8), Noise(5102, 16, 16), Noise(5103, 64, 64)
    img = Image(256, 256)
    for y in range(256):
        for x in range(256):
            # out-of-focus light behind the glass: two soft clouds of aqua and aurora, barely there
            f1 = n1.fbm(x / 32.0, y / 32.0, 2)
            f2 = n2.fbm(x / 16.0 + 3, y / 16.0 + 5, 2)
            aq = smoothstep(0.0, 0.7, f1) * 0.05
            au = smoothstep(0.1, 0.8, f2) * 0.03
            # faint diagonal streaks of lighter glass (seamless: whole periods across the tile)
            s1 = max(0.0, math.sin(TAU * (x + y) / 256.0 * 2 + 0.7)) ** 18
            s2 = max(0.0, math.sin(TAU * (2 * x + 3 * y) / 256.0 + 2.2)) ** 24
            s3 = max(0.0, math.sin(TAU * (3 * x + 2 * y) / 256.0 * 2 + 4.0)) ** 30
            s = 0.5 * s1 + 0.3 * s2 + 0.3 * s3
            grain = 0.006 * n3.at(x / 2.0, y / 2.0)
            c = GLASSDEEP
            c = mix(c, AQUA, aq)
            c = mix(c, AURORA, au)
            c = mix(c, SKY, 0.028 * s)
            c = (c[0] + grain, c[1] + grain, c[2] + grain)
            i = y * 256 + x
            img.r[i], img.g[i], img.b[i], img.a[i] = c[0], c[1], c[2], 1.0
    # brought to the theme's mean exactly, so its feather and cards match
    n = 256 * 256
    for ch, want in ((img.r, BODY_MEAN[0]), (img.g, BODY_MEAN[1]), (img.b, BODY_MEAN[2])):
        k = want / (sum(ch) / n)
        for i in range(n):
            ch[i] *= k
    return img.save("body.png")


def sheen():
    """The glass's reflection over the body's top: brightest at the top left, fading down; a broad diagonal band."""
    w, h = 256, 128

    def fn(x, y):
        fy = (1 - y / h)
        a = 0.45 * fy ** 1.8 * (0.5 + 0.5 * (1 - x / w))
        d = (x + 1.6 * y - 60.0) / 40.0
        a += 0.30 * math.exp(-d * d) * fy ** 1.3
        d2 = (x + 1.6 * y - 150.0) / 12.0
        a += 0.10 * math.exp(-d2 * d2) * fy ** 1.5
        return a * smoothstep(h, h - 18, y)

    return light_field(w, h, fn).save("sheen.png")


# --- Frame bands (frame.png, frame_outer.png, top.png, base.png, corners), glowline ------------------------------------

# The tiled pieces start where the theme places them in the window (the side bands 28 down its top, the top and bottom
# 12 in from its inner side), so the streaks run on from the corner pieces into them.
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


def glowline():
    """A fine light along the caption's top (drawn at Height 28, Tile 128: 2 pixels a unit along, 64 / 28 down)."""
    def fn(x, y):
        u, v = x / 2.0, y * 28.0 / 64.0
        d = abs(v - 2.6)
        a = cover(d - 0.45, 0.5) * 0.9 + 0.40 * math.exp(-(d / 2.0) ** 2) + 0.12 * math.exp(-(d / 5.0) ** 2)
        a *= 0.85 + 0.15 * math.sin(TAU * u / 64.0)
        return a * (1 - smoothstep(18.0, 26.0, v))

    return light_field(256, 64, fn, 3).save("glowline.png")


# --- The orb (crest.png) and its halo (glow.png) ----------------------------------------------------------------------

def crest():
    c, R = 64.0, 54.0

    def fn(x, y):
        dx, dy = x - c, y - c
        r = math.hypot(dx, dy) / R
        if r > 1.0:
            # a soft shadow down and to the right
            sd = math.hypot(dx - 2.5, dy - 3.5) / R
            a = 0.45 * (1 - smoothstep(0.92, 1.12, sd))
            return (SHADE, a) if a > 0.004 else None
        nx, ny = dx / R, dy / R
        nz = math.sqrt(max(0.0, 1 - r * r))
        # deep teal glass, lighter through the middle, dark at the rim
        col = mix(scale3(GLASSDEEP, 0.7), (0.08, 0.30, 0.44), nz ** 0.7)
        # the aurora swirl inside: two ribbons of light curling about the middle
        ang = math.atan2(dy, dx)
        sw = 0.0
        for k, ph, colr in ((1, 0.0, AQUA), (1, 2.6, AURORA)):
            s = math.sin(2 * ang + 7.5 * r * k + ph)
            band = math.exp(-((s - 0.92) / 0.18) ** 2) * smoothstep(0.92, 0.25, r) * smoothstep(0.05, 0.3, r)
            col = mix(col, colr, 0.55 * band)
            sw += band
        col = mix(col, mix(AQUA, WHITE3, 0.4), 0.35 * math.exp(-(r / 0.22) ** 2))
        # rim light, bottom right (light through the glass), and a dark fresnel edge
        rim = smoothstep(0.70, 0.98, r) * clamp(0.3 + 0.7 * (nx * 0.7 + ny * 0.7))
        col = mix(col, AQUA, 0.75 * rim)
        col = mix(col, INK, 0.65 * smoothstep(0.955, 1.0, r))
        # the big specular gloss over the top half, brightest at the top left, soft lower edge
        gx, gy = (x - (c - 6)) / (R * 0.78), (y - (c - 24)) / (R * 0.55)
        gd = math.hypot(gx, gy)
        gloss = (1 - smoothstep(0.82, 1.0, gd)) * (0.75 - 0.55 * clamp((y - (c - 52)) / 50.0))
        col = mix(col, SHEEN, clamp(gloss))
        # a small sharp highlight at the top left
        hd = math.hypot(x - (c - 22), y - (c - 30))
        col = mix(col, WHITE3, 0.9 * math.exp(-(hd / 4.5) ** 2))
        return col, 1.0

    return render(128, 128, fn, 3).save("crest.png")


def glow():
    nz = Noise(5201, 5, 1)

    def fn(x, y):
        dx, dy = x - 64, y - 64
        d = math.hypot(dx, dy)
        ang = math.atan2(dy, dx)
        rr = 28.0 * (1 + 0.15 * nz.fbm(ang / TAU * 5, 0.5, 1))
        a = 0.85 * math.exp(-(d / rr) ** 2) + 0.25 * math.exp(-(d / (rr * 1.8)) ** 2)
        return a * (1 - smoothstep(52.0, 62.0, d))

    return light_field(128, 128, fn).save("glow.png")


# --- The clock gadget (clock.png, hand_hour.png, hand_minute.png, hand_second.png) -----------------------------------

def clock():
    c, R = 64.0, 57.0

    def fn(x, y):
        dx, dy = x - c, y - c
        d = math.hypot(dx, dy)
        if d > R:
            sd = math.hypot(dx - 2.0, dy - 3.0)
            a = 0.40 * (1 - smoothstep(R - 3, R + 4, sd))
            return (SHADE, a) if a > 0.004 else None
        ang = math.atan2(dy, dx)
        lit = -(dx * 0.7 + dy * 0.7) / max(d, 1e-6)
        if d > R - 6.0:
            # a bright metal-and-glass ring, lit from the top left
            t = (d - (R - 6.0)) / 6.0
            prof = math.sin(math.pi * t)
            col = mix((0.30, 0.42, 0.52), (0.86, 0.93, 0.98), clamp(0.45 + 0.45 * lit * prof + 0.2 * prof))
            if d > R - 1.0:
                col = mix(col, INK, 0.8)
            elif d < R - 5.0:
                col = mix(col, INK, 0.45)
            return col, 1.0
        # the face: deep glass, lighter at the top, a soft aqua light low down
        fy = (y - (c - R)) / (2 * R)
        col = mix((0.13, 0.30, 0.42), (0.03, 0.09, 0.15), fy)
        col = mix(col, AQUA, 0.14 * math.exp(-((d - 34) / 12.0) ** 2) * clamp(0.5 - lit))
        # ticks: twelve, the quarters longer, and fine minute ticks between
        a12 = (ang / TAU * 12.0) % 1.0
        q = min(a12, 1 - a12)
        k = int(round(ang / TAU * 12.0)) % 12
        long_ = k % 3 == 0
        r0 = 37.0 if long_ else 41.0
        w = (1.5 if long_ else 1.0)
        arc = q * TAU / 12.0 * d
        if r0 <= d <= 47.5 and arc < w:
            col = mix(col, SHEEN, 0.95)
        else:
            a60 = (ang / TAU * 60.0) % 1.0
            q60 = min(a60, 1 - a60) * TAU / 60.0 * d
            if 44.5 <= d <= 47.5 and q60 < 0.45:
                col = mix(col, SHEEN, 0.45)
        # the gloss: a crescent over the top left of the glass
        gd = math.hypot((x - (c - 8)) / 44.0, (y - (c - 20)) / 34.0)
        cut = math.hypot((x - (c + 6)) / 50.0, (y - (c + 8)) / 46.0)
        gl = (1 - smoothstep(0.85, 1.0, gd)) * smoothstep(0.92, 1.05, cut) * 0.42
        col = mix(col, SHEEN, gl)
        return col, 1.0

    return render(128, 128, fn, 3).save("clock.png")


def hand(name, length, width, tail, col, pin=False):
    c = 64.0

    def fn(x, y):
        d = sd_taper(x, y, c, c + tail, c, c - length, width * 1.15, width * 0.55)[0]
        out = None
        if d < 1.2:
            # a dark outline, then the hand, lit down its left side
            lit = clamp(0.5 - (x - c) / (width * 2.0))
            fill = mix(col, WHITE3, 0.35 * lit)
            if d < 0:
                out = (fill, 1.0)
            else:
                out = (INK, 0.75 * (1 - d / 1.2))
        if pin:
            pd = math.hypot(x - c, y - c)
            if pd < 4.2:
                pc = mix((0.92, 0.96, 1.0), (0.45, 0.55, 0.62), clamp((x - c + y - c) / 8.0 + 0.5))
                out = (pc if pd < 3.4 else INK, 1.0 if pd < 3.4 else 0.85)
        return out

    return render(128, 128, fn, 4).save(name)


def hands():
    hand("hand_hour.png", 27.0, 2.6, 6.0, (0.90, 0.95, 1.0))
    hand("hand_minute.png", 41.0, 1.9, 7.0, (0.86, 0.93, 1.0))
    hand("hand_second.png", 45.0, 0.75, 11.0, (1.0, 0.46, 0.32), pin=True)


# --- The feather's lights (aurora.png, bokeh.png) ----------------------------------------------------------------------

def aurora():
    n = Noise(5301, 32, 16)

    def fn(x, y):
        cx = 64 + 20 * math.sin(TAU * y / 256.0 * 1.1 + 0.5) + 7 * math.sin(TAU * y / 256.0 * 2.6 + 1.3)
        wd = 13 + 6 * math.sin(TAU * y / 256.0 * 1.7 + 2.0)
        d = (x - cx) / wd
        rays = 0.65 + 0.35 * (0.5 + 0.5 * n.fbm(x / 5.0, y / 40.0, 2))
        a = (0.85 * math.exp(-d * d) + 0.25 * math.exp(-(d / 2.2) ** 2)) * rays
        env = smoothstep(4.0, 70.0, y) * smoothstep(252.0, 170.0, y)
        a *= env * (1 - smoothstep(52.0, 62.0, abs(x - 64)))
        t = y / 256.0
        col = mix(mix(SKY, AQUA, smoothstep(0.0, 0.4, t)), AURORA, smoothstep(0.35, 0.9, t))
        return col, clamp(a)

    return render(128, 256, fn, 2).save("aurora.png")


def bokeh():
    n, n2 = Noise(5401, 12, 1), Noise(5402, 16, 16)

    def fn(x, y):
        dx, dy = x - 32, y - 32
        d = math.hypot(dx, dy)
        ang = math.atan2(dy, dx)
        R = 24.0 + 1.2 * n.fbm(ang / TAU * 12, 0.5, 2)
        inner = 0.42 + 0.30 * smoothstep(R - 9, R - 1.5, d) + 0.06 * n2.fbm(x / 6.0, y / 6.0, 2)
        a = inner * (1 - smoothstep(R - 2.5, R + 1.5, d))
        a += 0.12 * math.exp(-((d - R) / 3.0) ** 2)
        return clamp(a) * (1 - smoothstep(28.0, 31.0, d))

    return light_field(64, 64, fn, 3).save("bokeh.png")


# --- Small lights (mote.png, glint.png, flake.png, ember.png), sparkle.png ---------------------------------------------

def mote():
    return light_field(32, 32, lambda x, y: (0.9 * math.exp(-(math.hypot(x - 16, y - 16) / 5.5) ** 2)
                                             + 0.25 * math.exp(-(math.hypot(x - 16, y - 16) / 10.0) ** 2))
                       * (1 - smoothstep(13.0, 15.5, math.hypot(x - 16, y - 16)))).save("mote.png")


def glint():
    return star(32, 9.0, 1.8, (0.3, 4.0), 0.9, 0.25, 15.0).save("glint.png")


def flake():
    """A small soft bubble of light: a faint disc with a brighter rim."""
    def fn(x, y):
        d = math.hypot(x - 16, y - 16)
        a = 0.35 * (1 - smoothstep(9.0, 11.5, d)) + 0.45 * math.exp(-((d - 10.0) / 1.4) ** 2)
        return a * (1 - smoothstep(13.0, 15.5, d))

    return light_field(32, 32, fn, 3).save("flake.png")


def ember():
    return light_field(32, 32, lambda x, y: (math.exp(-(math.hypot(x - 16, y - 16) / 2.4) ** 2)
                                             + 0.4 * math.exp(-(math.hypot(x - 16, y - 16) / 6.0) ** 2))
                       * (1 - smoothstep(12.0, 15.5, math.hypot(x - 16, y - 16)))).save("ember.png")


def sparkle():
    return star(64, 22.0, 2.6, (0.35, 7.0), 0.95, 0.35, 30.0).save("sparkle.png")


# --- Glass plates: tabs, buttons, caption buttons ------------------------------------------------------------------------

def glass_plate(w, h, outer, top_hi, top_lo, low_lo, low_hi, split, alpha=0.95, glow=None, line_lit=0.55):
    """A glossy glass plate (outer its signed distance): its upper part from top_hi to top_lo down to split, its lower
    from low_lo rising to low_hi at the foot (light caught in the glass); a 1-pixel dark edge, a light line inside it
    (stronger on its top and left), glow(x, y) -> (colour, strength) added."""
    def fn(x, y):
        d = outer(x, y)
        if d > 0:
            return None
        e = -d
        if y < split:
            col = mix(top_hi, top_lo, smoothstep(0.0, split, y))
        else:
            col = mix(low_lo, low_hi, smoothstep(split, h, y) ** 1.6)
        # the gloss edge is soft
        col = mix(col, mix(top_lo, low_lo, 0.5), 0.5 * math.exp(-((y - split) / 1.2) ** 2))
        if glow:
            gc, gs = glow(x, y)
            col = mix(col, gc, clamp(gs))
        if e < 1.0:
            return INK, 0.95
        if e < 2.0:
            lit = clamp(0.5 + 0.5 * ((h - y) / h - 0.5) * 2) * 0.6 + 0.4 * clamp(1 - x / 12.0)
            col = mix(col, SHEEN, line_lit * (0.35 + 0.65 * lit))
            return col, max(alpha, 0.95)
        return col, alpha

    return render(w, h, fn, 3)


def tab_outer(x, y):
    # rounded at the end that sticks out (the left), square where it meets the bag
    return sd_box(x, y, 66.0, 16.0, 65.0, 15.0, 0.0) if x > 12.0 else sd_box(x, y, 66.0, 16.0, 65.0, 15.0, 7.0)


def tabs():
    glass_plate(128, 32, tab_outer, (0.28, 0.48, 0.62), (0.17, 0.33, 0.45), (0.07, 0.15, 0.22), (0.10, 0.22, 0.32),
                15.0, 0.93).save("tab.png")

    def foot(x, y):
        return HOT, 0.65 * math.exp(-((y - 31.0) / 4.5) ** 2) * smoothstep(2.0, 20.0, x)

    glass_plate(128, 32, tab_outer, (0.52, 0.76, 0.90), (0.32, 0.58, 0.76), (0.12, 0.32, 0.50), (0.20, 0.50, 0.74),
                15.0, 0.97, foot, 0.75).save("tab_selected.png")


def button_outer(x, y):
    return sd_box(x, y, 64.0, 16.0, 63.5, 15.5, 4.0)


def buttons():
    def bottom_glow(colr):
        return lambda x, y: (colr, 0.35 * math.exp(-((y - 32.0) / 6.0) ** 2))

    glass_plate(128, 32, button_outer, (0.50, 0.72, 0.88), (0.34, 0.58, 0.80), (0.12, 0.32, 0.56), (0.20, 0.48, 0.76),
                15.0, 1.0, bottom_glow(HOT), 0.7).save("button.png")
    glass_plate(128, 32, button_outer, (0.24, 0.38, 0.48), (0.15, 0.25, 0.34), (0.06, 0.12, 0.18), (0.10, 0.19, 0.27),
                15.0, 1.0, None, 0.5).save("button_plain.png")
    glass_plate(128, 32, button_outer, (0.90, 0.50, 0.42), (0.74, 0.30, 0.22), (0.52, 0.10, 0.06), (0.76, 0.24, 0.14),
                15.0, 1.0, bottom_glow(CLOSEGLOW), 0.6).save("button_danger.png")


def cap_outer(x, y):
    """A caption button in its 64 square: 56 x 36, rounded 5."""
    return sd_box(x, y, 32.0, 32.0, 28.0, 18.0, 5.0)


def caption_buttons():
    # the close: glossy red with a white X
    red = glass_plate(64, 64, cap_outer, (0.95, 0.60, 0.52), (0.80, 0.34, 0.26), (0.58, 0.12, 0.07), (0.86, 0.30, 0.16),
                      31.0, 1.0, lambda x, y: (CLOSEGLOW, 0.45 * math.exp(-((y - 50.0) / 6.0) ** 2)), 0.7)

    def xmark(x, y):
        d = min(sd_segment(x, y, 25.5, 25.0, 38.5, 39.0), sd_segment(x, y, 38.5, 25.0, 25.5, 39.0)) - 2.3
        if d < 1.3:
            return (WHITE3, 1.0) if d < 0 else (mix(INK, CLOSE, 0.3), 0.85 * (1 - d / 1.3))
        return None

    layer(red, render(64, 64, xmark, 4)).save("close.png")
    # its hover glow (drawn over it, added): the red glows warm, most along its foot, a halo past it
    def hot_close(x, y):
        d = cap_outer(x, y)
        inside = clamp(0.5 - d / 1.5)
        a = inside * (0.35 + 0.45 * smoothstep(30.0, 50.0, y)) + 0.55 * math.exp(-(max(0.0, d) / 4.0) ** 2) * (1 - inside)
        return mix(CLOSEGLOW, (1.0, 0.85, 0.7), 0.3 * inside), clamp(a) * (1 - smoothstep(27.0, 31.5, max(abs(x - 32), abs(y - 32))))

    render(64, 64, hot_close, 2).save("close_hot.png")
    # the menu: a glass caption button with a white gear
    glass = glass_plate(64, 64, cap_outer, (0.56, 0.78, 0.90), (0.34, 0.58, 0.74), (0.12, 0.28, 0.42), (0.22, 0.46, 0.64),
                        31.0, 0.97, lambda x, y: (AQUA, 0.30 * math.exp(-((y - 50.0) / 6.0) ** 2)), 0.7)

    def gear(x, y):
        dx, dy = x - 32.0, y - 32.0
        r = math.hypot(dx, dy)
        ang = math.atan2(dy, dx)
        tooth = 0.5 + 0.5 * math.tanh(4.0 * math.cos(8 * ang))
        R = 8.2 + 2.4 * tooth
        d = max(r - R, 3.4 - r)
        if d < 1.3:
            return (WHITE3, 1.0) if d < 0 else (INK, 0.8 * (1 - d / 1.3))
        return None

    layer(glass, render(64, 64, gear, 4)).save("menu.png")

    def hot_cap(x, y):
        d = cap_outer(x, y)
        inside = clamp(0.5 - d / 1.5)
        a = inside * (0.25 + 0.40 * smoothstep(30.0, 50.0, y)) + 0.5 * math.exp(-(max(0.0, d) / 4.0) ** 2) * (1 - inside)
        return mix(HOT, SHEEN, 0.3 * inside), clamp(a) * (1 - smoothstep(27.0, 31.5, max(abs(x - 32), abs(y - 32))))

    render(64, 64, hot_cap, 2).save("caption_hot.png")


def line():
    def fn(x, y):
        d = abs(y - 8.0)
        return cover(d - 0.5, 0.6) + 0.35 * math.exp(-(d / 2.2) ** 2)

    return light_field(64, 16, fn, 3).save("line.png")


def edge():
    def fn(x, y):
        return (clamp(1 - y / 7.0) ** 1.6 + 0.2 * math.exp(-(y / 9.0) ** 2)) * (1 - smoothstep(10.0, 15.5, y))

    return light_field(64, 16, fn, 2).save("edge.png")


# --- The glaze engine's art ---------------------------------------------------------------------------------------------

def interior_glass(u, v, W, H):
    t = v / H
    col = mix((0.08, 0.17, 0.25), (0.04, 0.10, 0.15), t)
    col = mix(col, SHEEN, 0.06 * math.exp(-((u + 1.4 * v - 40) / 60.0) ** 2) * (1 - t))
    return col


def window():
    def fn(x, y):
        s = chrome(x, y, 256.0, 256.0)
        if s == "in":
            return interior_glass(x, y, 256.0, 256.0), 1.0
        return s

    return render(256, 256, fn, 4).save("window.png")


def ghost():
    """window.png with another window's faint content inside: a soft document and a picture, blurred."""
    W = H = 256
    # the content, drawn as fields then blurred
    cr, cg, cb, ca = ([0.0] * (W * H) for _ in range(4))

    def put(x0, y0, x1, y1, col, a):
        for y in range(int(y0), int(y1)):
            for x in range(int(x0), int(x1)):
                i = y * W + x
                cr[i], cg[i], cb[i], ca[i] = col[0] * a, col[1] * a, col[2] * a, a

    put(26, 44, 128, 226, (0.86, 0.92, 0.96), 0.55)          # a page
    for k in range(9):                                       # lines of text on it, soft
        y = 60 + k * 17
        put(36, y, 118 - (k * 13) % 40, y + 5, (0.40, 0.52, 0.62), 0.6)
    put(140, 44, 232, 118, (0.20, 0.36, 0.50), 0.5)           # a panel of soft bars, abstract
    for k, (hgt, colr) in enumerate(((44, (0.30, 0.66, 0.86)), (60, (0.42, 0.86, 0.80)), (30, (0.40, 0.60, 0.90)))):
        put(152 + k * 26, 110 - hgt, 168 + k * 26, 110, colr, 0.6)
    put(140, 132, 232, 152, (0.70, 0.80, 0.88), 0.4)          # a caption bar of a panel
    put(140, 160, 200, 226, (0.50, 0.64, 0.76), 0.35)         # a tile
    bl = [blur(ch, W, H, 2.6) for ch in (cr, cg, cb, ca)]

    def fn(x, y):
        s = chrome(x, y, 256.0, 256.0)
        if s == "in":
            i = min(H - 1, int(y)) * W + min(W - 1, int(x))
            base = interior_glass(x, y, 256.0, 256.0)
            a = bl[3][i]
            col = (bl[0][i] / a, bl[1][i] / a, bl[2][i] / a) if a > 1e-4 else base
            return mix(base, col, 0.55 * clamp(a / 0.6)), 1.0
        return s

    return render(256, 256, fn, 3).save("ghost.png")


def taskbar():
    """Seamless across: dark glass, a 1-pixel dark top edge, a bright line under it, a soft gloss in its top half;
    content in rows 0..47, clear below."""
    def fn(x, y):
        if y >= 48.0:
            return None
        if y < 1.0:
            return INK, 0.9
        if y < 2.0:
            return SHEEN, 0.75
        t = (y - 2.0) / 46.0
        col = mix((0.13, 0.25, 0.34), (0.04, 0.09, 0.14), smoothstep(0.0, 1.0, t))
        gloss = 0.16 * (1 - smoothstep(16.0, 24.0, y)) * (1 - 0.4 * y / 20.0)
        s = (max(0.0, math.sin(TAU * (x - y) / 128.0 + 0.4)) ** 12 * 0.6
             + max(0.0, math.sin(TAU * (3 * x - 2 * y) / 256.0 + 2.0)) ** 16 * 0.4)
        col = mix(col, SHEEN, clamp(gloss + 0.06 * s))
        col = mix(col, AQUA, 0.10 * math.exp(-((y - 47.0) / 3.0) ** 2))
        return col, 0.86 + 0.3 * gloss

    return render(256, 64, fn, 3).save("taskbar.png")


def taskbutton():
    def outer(x, y):
        return sd_box(x, y, 64.0, 32.0, 48.0, 26.0, 6.0)

    def glow(x, y):
        return HOT, 0.30 * math.exp(-(((x - 64) / 40.0) ** 2 + ((y - 58.0) / 9.0) ** 2))

    return glass_plate(128, 64, outer, (0.58, 0.80, 0.94), (0.36, 0.60, 0.78), (0.12, 0.30, 0.46), (0.20, 0.44, 0.64),
                       32.0, 0.88, glow, 0.8).save("taskbutton.png")


def hot():
    n = Noise(5501, 5, 1)

    def fn(x, y):
        dx, dy = x - 64, y - 64
        d = math.hypot(dx, dy)
        ang = math.atan2(dy, dx)
        rr = 30.0 * (1 + 0.16 * n.fbm(ang / TAU * 5, 0.5, 1))
        a = 0.9 * math.exp(-(d / rr) ** 2 * 1.4) + 0.25 * math.exp(-(d / (rr * 1.7)) ** 2)
        return a * (1 - smoothstep(50.0, 62.0, d))

    return light_field(128, 128, fn).save("hot.png")


SWEEP_ANGLE = 50.0


def sweep():
    """A diagonal specular band, "/" at 50 degrees through the middle, white; clear at all four edges. A raised-cosine
    profile across it (full at its middle line, nothing past 0.12 of the canvas), even along it: no sharp core and no
    long tails, so the engine's Soft can be wide enough for the 0.35-a-frame rule while the band stays clean."""
    sa, ca = math.sin(math.radians(SWEEP_ANGLE)), math.cos(math.radians(SWEEP_ANGLE))
    half = 0.12 * 256.0

    def fn(x, y):
        dx, dy = x - 128.0, y - 128.0
        across = abs(dx * sa + dy * ca)
        if across >= half:
            return 0.0
        a = 0.5 + 0.5 * math.cos(math.pi * across / half)
        m = smoothstep(0.0, 25.6, min(x, y, 256.0 - x, 256.0 - y))
        return a * m

    return light_field(256, 256, fn).save("sweep.png")


def reflect():
    def fn(x, y):
        return 0.5 * (1 - y / 63.5) ** 1.6

    return light_field(256, 64, fn, 1).save("reflect.png")


# --- Checks ---------------------------------------------------------------------------------------------------------

FILES = {"body.png": (256, 256), "sheen.png": (256, 128), "frame.png": (64, 256), "frame_outer.png": (64, 256),
         "top.png": (256, 64), "glowline.png": (256, 64), "base.png": (256, 32), "corner_tl.png": (64, 64),
         "corner_tr.png": (64, 64), "corner_bl.png": (64, 64), "corner_br.png": (64, 64), "crest.png": (128, 128),
         "glow.png": (128, 128), "clock.png": (128, 128), "hand_hour.png": (128, 128), "hand_minute.png": (128, 128),
         "hand_second.png": (128, 128), "aurora.png": (128, 256), "bokeh.png": (64, 64), "mote.png": (32, 32),
         "glint.png": (32, 32), "flake.png": (32, 32), "ember.png": (32, 32), "sparkle.png": (64, 64),
         "tab.png": (128, 32), "tab_selected.png": (128, 32), "button.png": (128, 32), "button_plain.png": (128, 32),
         "button_danger.png": (128, 32), "close.png": (64, 64), "close_hot.png": (64, 64), "menu.png": (64, 64),
         "caption_hot.png": (64, 64), "edge.png": (64, 16), "line.png": (64, 16), "window.png": (256, 256),
         "ghost.png": (256, 256), "taskbar.png": (256, 64), "taskbutton.png": (128, 64), "hot.png": (128, 128),
         "sweep.png": (256, 256), "reflect.png": (256, 64)}

WHITE = ["sheen.png", "glowline.png", "glow.png", "bokeh.png", "mote.png", "glint.png", "flake.png", "ember.png",
         "sparkle.png", "line.png", "edge.png", "hot.png", "sweep.png", "reflect.png"]


def check_window(name):
    """The 9-slice source: slice margins Left 12, Right 12, Top 28, Bottom 12; rounded outer corners; a dark outer line
    all round; the bands' inner dark line on the slice lines' outer side; the interior opaque."""
    w, h, px = read_rgba(name)
    ok = True
    at = lambda x, y: px[y * w + x]
    corner_clear = max(at(x, y)[3] for x, y in ((0, 0), (255, 0), (0, 255), (255, 255), (1, 1), (254, 254)))
    ok &= report("%s rounded corners: its four corner pixels' alpha at most %d" % (name, corner_clear), corner_clear <= 20)
    edge = min([at(x, 0)[3] for x in range(10, 246)] + [at(x, 255)[3] for x in range(10, 246)]
               + [at(0, y)[3] for y in range(10, 246)] + [at(255, y)[3] for y in range(10, 246)])
    dark = max(max(at(x, 0)[:3]) for x in range(10, 246))
    ok &= report("%s outer line: least alpha %d, brightest channel %d" % (name, edge, dark), edge >= 230 and dark <= 40)

    def lum_(p):
        return 0.3 * p[0] + 0.59 * p[1] + 0.11 * p[2]

    # the inner dark line hugs each slice line, inside the band: column 11 / 244, row 27 / 243
    pairs = [("left", [at(11, y) for y in range(40, 216)], [at(9, y) for y in range(40, 216)]),
             ("right", [at(244, y) for y in range(40, 216)], [at(246, y) for y in range(40, 216)]),
             ("top", [at(x, 27) for x in range(40, 216)], [at(x, 24) for x in range(40, 216)]),
             ("bottom", [at(x, 243) for x in range(40, 216)], [at(x, 246) for x in range(40, 216)])]
    for side, line_, band in pairs:
        a, b = sum(lum_(p) for p in line_) / len(line_), sum(lum_(p) for p in band) / len(band)
        ok &= report("%s %s slice: its dark line %.0f against the band %.0f" % (name, side, a, b), a < b * 0.75)
    interior = min(at(x, y)[3] for x in range(12, 244, 7) for y in range(28, 244, 7))
    band = [at(6, y)[3] for y in range(40, 216)]
    ok &= report("%s interior opaque (least %d), bands translucent glass (alpha %d..%d)" % (
        name, interior, min(band), max(band)), interior == 255 and 190 <= min(band) and max(band) <= 250)
    return ok


def check_match():
    """The rest pieces are window.png's bands: across each band the same colours (the caption row by row, the side band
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


def check_engine():
    ok = check_window("window.png") & check_window("ghost.png")
    ok &= check_match()
    ok &= check_seam("taskbar.png", True)
    w, h, px = read_rgba("taskbar.png")
    below = max(px[y * w + x][3] for y in range(48, 64) for x in range(w))
    drawn = min(px[y * w + x][3] for y in range(0, 48) for x in range(w))
    ok &= report("taskbar.png rows 0..47 drawn (least alpha %d), 48..63 clear (most %d)" % (drawn, below),
                 drawn >= 180 and below == 0)
    w, h, px = read_rgba("taskbutton.png")
    xs = [x for x in range(w) if any(px[y * w + x][3] > 128 for y in range(h))]
    ys = [y for y in range(h) if any(px[y * w + x][3] > 128 for x in range(w))]
    ok &= report("taskbutton.png about 96 x 52, centred: %d..%d across, %d..%d down" % (xs[0], xs[-1], ys[0], ys[-1]),
                 abs((xs[-1] - xs[0] + 1) - 96) <= 2 and abs((ys[-1] - ys[0] + 1) - 52) <= 2
                 and abs((xs[0] + xs[-1]) / 2 - 63.5) <= 1 and abs((ys[0] + ys[-1]) / 2 - 31.5) <= 1)
    for name in ("taskbutton.png", "hot.png", "sparkle.png"):
        ok &= check_edges(name)
    ok &= check_edges("sweep.png", (), 2)
    w, h, px = read_rgba("hot.png")
    radii = []
    for k in range(16):
        a = TAU * k / 16
        r = 0
        while r < 63 and px[int(64 + r * math.sin(a)) * w + int(64 + r * math.cos(a))][3] > 60:
            r += 1
        radii.append(r)
    ok &= report("hot.png irregular: radius round it %d to %d" % (min(radii), max(radii)), max(radii) - min(radii) >= 4)
    w, h, px = read_rgba("reflect.png")
    col = [px[y * w + 100][3] for y in range(h)]
    ok &= report("reflect.png from %d down to %d, falling" % (col[0], col[-1]),
                 120 <= col[0] <= 130 and col[-1] <= 2 and col == sorted(col, reverse=True))
    return ok


def check():
    ok = check_files()
    for name, ways in (("body.png", (True, False)), ("frame.png", (False,)), ("frame_outer.png", (False,)),
                       ("top.png", (True,)), ("glowline.png", (True,)), ("base.png", (True,)), ("line.png", (True,)),
                       ("edge.png", (True,))):
        for across in ways:
            ok &= check_seam(name, across)
    for name in ("crest.png", "glow.png", "clock.png", "hand_hour.png", "hand_minute.png", "hand_second.png",
                 "aurora.png", "bokeh.png", "mote.png", "glint.png", "flake.png", "ember.png", "close.png",
                 "close_hot.png", "menu.png", "caption_hot.png"):
        ok &= check_edges(name)
    for name, sides in (("top.png", ("left", "right", "top", "bottom")), ("glowline.png", ("left", "right", "top")),
                        ("base.png", ("left", "right", "top", "bottom")), ("line.png", ("left", "right")),
                        ("edge.png", ("left", "right", "top")), ("sheen.png", ("left", "right", "top"))):
        ok &= check_edges(name, sides)
    for name in ("button_plain.png", "button.png", "button_danger.png"):
        ok &= check_middle(name)
    for name in WHITE:
        ok &= check_white(name)
    ok &= check_opaque("body.png")
    col, lu, cov = stats("body.png")
    ok &= report("body.png  mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f" % (col[0], col[1], col[2], lu, cov),
                 0.04 < lu < 0.2 and cov > 0.99 and all(abs(col[c] - BODY_MEAN[c]) < 0.005 for c in range(3)))
    # the clock's hands turn about the file's middle: each drawn up from it, its pin or root at the middle
    for name in ("hand_hour.png", "hand_minute.png", "hand_second.png"):
        w, h, px = read_rgba(name)
        mid = px[64 * w + 64][3]
        up = px[40 * w + 64][3] if name != "hand_hour.png" else px[44 * w + 64][3]
        side = max(px[64 * w + x][3] for x in (40, 88))
        ok &= report("%s drawn up from the middle (middle %d, above %d, beside %d)" % (name, mid, up, side),
                     mid >= 200 and up >= 200 and side == 0)
    ok &= check_engine()
    return ok


MAKERS = [window, ghost, taskbar, taskbutton, hot, sweep, sparkle, reflect, body, sheen, frame, top, base, corners,
          glowline, crest, glow, clock, hands, aurora, bokeh, mote, glint, flake, ember, tabs, buttons,
          caption_buttons, line, edge]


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
