#!/usr/bin/env python3
# Makes the Art Deco theme's art (a BetterBags Next theme, themes/next/ArtDeco.lua): black lacquer and gold leaf, a 1925
# salon in a bag. A deep glossy lacquer body with a faint gold fan lattice; a double gold frame (a thick bevelled outer
# bar with an engraved groove, a black gap, a thin pale inner line, a fine hairline inside the body) whose corners step
# back in three setbacks like a ziggurat; chevron studs with a jade cabochon; a generic skyscraper crown (five stepped
# tiers of fanned arches in steel and gold, small lit windows of mixed shapes, a slim spire: no likeness of any real
# building) and a semicircular sunburst behind it; a gold fan medallion and a column of chevrons for the feather; gold
# leaf tabs and push buttons with stepped corners. And the Gilt engine's art (themes/next/Gilt.lua): the frame as a
# 9-slice source, one sunburst ray, the crown, a gold step trim, gilded elevator-door marquetry (inverted chevrons and
# a lotus fan), a door stile, a fan medallion split by the seam, the seam's glow, a floor dial and its needle, a
# champagne bubble, a glint, a soft glow and a mote. Every shape is the theme's own reading of the style. Lit from the
# top left, supersampled; every random source is seeded, so runs are byte-identical. Standard library only; the
# shared helpers (PNG, noise, shading, checks) are tools/next_macosdark.py's, copied.
#
# The frame's geometry, in theme units (one pixel of window.png a unit): window.png (256 x 256) is a 9-slice source,
# Slice 24 on every side, its art in the outer 24 pixels and its centre (24..232) clear. It is drawn round the body
# grown 16 on every side, so each band lies 16 out of the body and 8 in: from the band's outer edge, a soft shadow
# (0..2.5), the outer gold bar (2.5..9.5, a groove along its middle), lacquer (9.5..12), the pale inner line
# (12..13.6), lacquer to the body's edge (16); inside the body the frame's cast shadow and a hairline (19.6..20.4).
# The corners step back in three setbacks of 4 (the outer bar) and of 3 (the inner line), wholly inside the 24 x 24
# corner slices, so every edge slice is the same along its length. The theme's rest ornaments draw the same file
# (cropped, its edge slices stretched), so the engine's frame and the panel's coincide.
# crown.png (256 x 256) is drawn 96 x 96 units, its base line on its bottom row, centred; the rest crest is the same
# file at the same size.
# Run from the addon's root:
#   python tools/next_artdeco.py                (everything, then the checks)
#   python tools/next_artdeco.py window crown   (only those)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "ArtDeco")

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



# --- Palette (the theme's names: themes/next/ArtDeco.lua) ------------------------------------------------------------

LACQUER = (0.035, 0.035, 0.045)
ONYX = (0.09, 0.085, 0.08)
GOLD = (0.83, 0.66, 0.34)
GOLD_PALE = (0.96, 0.87, 0.62)
GOLD_DEEP = (0.52, 0.37, 0.16)
CHAMPAGNE = (0.97, 0.91, 0.74)
IVORY = (0.94, 0.91, 0.83)
STEEL = (0.80, 0.82, 0.84)
JADE = (0.18, 0.52, 0.43)
GARNET = (0.55, 0.12, 0.14)
WHITE3 = (1.0, 1.0, 1.0)
BLACK = (0.0, 0.0, 0.0)
GAP = (0.045, 0.043, 0.05)          # the lacquer between the frame's gold lines

# Gold leaf: from its deepest shadow through the theme's GoldDeep, Gold and GoldPale to a white-hot glint.
GOLD_RAMP = ((0.0, (0.08, 0.045, 0.015)), (0.2, (0.27, 0.16, 0.05)), (0.38, GOLD_DEEP), (0.56, GOLD),
             (0.74, GOLD_PALE), (0.9, (1.0, 0.96, 0.84)), (1.0, (1.0, 1.0, 0.96)))
# Stainless steel: cool silver, darker in shadow than gold, bright where it faces the light.
STEEL_RAMP = ((0.0, (0.06, 0.07, 0.08)), (0.22, (0.24, 0.26, 0.29)), (0.42, (0.50, 0.52, 0.56)), (0.56, (0.70, 0.72, 0.75)),
              (0.74, (0.88, 0.89, 0.91)), (0.9, (0.97, 0.98, 0.99)), (1.0, (1.0, 1.0, 1.0)))
JADE_RAMP = ((0.0, (0.01, 0.06, 0.05)), (0.35, (0.07, 0.28, 0.22)), (0.56, JADE), (0.78, (0.42, 0.80, 0.66)),
             (1.0, (0.85, 1.0, 0.94)))
GARNET_RAMP = ((0.0, (0.10, 0.01, 0.02)), (0.35, (0.32, 0.05, 0.07)), (0.56, GARNET), (0.78, (0.80, 0.30, 0.30)),
               (1.0, (1.0, 0.75, 0.72)))
ONYX_RAMP = ((0.0, (0.0, 0.0, 0.0)), (0.4, (0.05, 0.048, 0.046)), (0.56, ONYX), (0.75, (0.20, 0.19, 0.18)),
             (1.0, (0.45, 0.43, 0.40)))


def ramp(keys, t):
    if t <= keys[0][0]:
        return keys[0][1]
    for i in range(1, len(keys)):
        if t <= keys[i][0]:
            a, b = keys[i - 1], keys[i]
            return mix(a[1], b[1], (t - a[0]) / (b[0] - a[0]))
    return keys[-1][1]


def metal(z_at, x, y, keys=GOLD_RAMP, e=0.3, gain=1.3, spec=0.45, gloss=34, bias=0.0):
    """A polished metal surface of height z_at(x, y) (pixels), lit from the top left: its colour on keys."""
    z0 = z_at(x, y)
    dx = (z_at(x + e, y) - z0) / e
    dy = (z_at(x, y + e) - z0) / e
    ln = math.sqrt(dx * dx + dy * dy + 1.0)
    nx, ny, nz = -dx / ln, -dy / ln, 1.0 / ln
    diff = nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]
    col = ramp(keys, 0.56 + (diff - LIGHT[2]) * gain + bias)
    hv = max(0.0, nx * HALF[0] + ny * HALF[1] + nz * HALF[2])
    s = spec * hv ** gloss
    return (min(1.0, col[0] + s), min(1.0, col[1] + s), min(1.0, col[2] + s * 0.85))


def bevel(t, w, b=1.4, top=0.0):
    """A bar's height across it: t from one side (0..w), chamfered b at each side, its top pillowed by top."""
    if t <= 0 or t >= w:
        return 0.0
    return b * min(1.0, t / b, (w - t) / b) + top * math.sin(math.pi * t / w)


def linf_union(x, y, rects):
    """A shape made of axis-aligned rects (x0, y0, x1, y1): its signed L-infinity distance (negative inside). Exact for
    a staircase whose rects share a side's span, near enough elsewhere; square-cornered offsets, as Deco is drawn."""
    best_in, best_out = 0.0, 99.0
    inside = False
    for x0, y0, x1, y1 in rects:
        din = min(x - x0, x1 - x, y - y0, y1 - y)
        if din >= 0:
            inside = True
            best_in = max(best_in, din)
        else:
            best_out = min(best_out, max(x0 - x, x - x1, y0 - y, y - y1))
    return -best_in if inside else best_out


# --- The frame (window.png): its fields --------------------------------------------------------------------------------

BAND = 24.0                    # the slice: the frame's art lies in the outer 24 pixels
BODY_IN = 16.0                 # the body's edge, 16 in from the frame's outer edge
BAR = (2.5, 9.5)               # the outer gold bar
LINE = (12.0, 13.6)            # the pale inner line
HAIR = (19.6, 20.4)            # the hairline inside the body
NOTCH_OUT = ((12.0, 4.0), (8.0, 8.0), (4.0, 12.0))   # the corner cut away: three setbacks of 4 (rects [0,p] x [0,q])
NOTCH_IN = ((9.0, 3.0), (6.0, 6.0), (3.0, 9.0))      # the inner line's three setbacks of 3


def notch_dist(X, Y, rects):
    return min(max(X - p, Y - q, 0.0) for p, q in rects)


def frame_at(x, y, W, H):
    """The frame's fields at (x, y) of a window W x H: (plain, outer, inner, shadow side factor) or None in the clear
    middle. plain is the distance in from the nearest edge; outer and inner the same past the stepped corners."""
    X, Y = min(x, W - x), min(y, H - y)
    plain = min(X, Y)
    if plain >= BAND:
        return None
    if X < BAND and Y < BAND:
        outer = min(X, Y, notch_dist(X, Y, NOTCH_OUT))
        inner = min(X, Y, notch_dist(X, Y, NOTCH_IN))
    else:
        outer = inner = plain
    # the side it is on: the top and left face the light (a faint shadow outside, the frame's shadow cast on the body
    # inside), the right and bottom face away (a deeper shadow outside, none on the body)
    lit = (x < W - x) if X < Y else (y < H - y)
    return plain, outer, inner, lit


def frame_px(x, y, W, H):
    f = frame_at(x, y, W, H)
    if f is None:
        return None
    plain, outer, inner, lit = f
    if plain > BODY_IN:
        # inside the body: the frame's soft shadow cast down and right from the top and left bands, the hairline
        if HAIR[0] <= plain <= HAIR[1]:
            return metal(lambda u, v: 0.5 * bevel((frame_at(u, v, W, H) or (99,))[0] - HAIR[0], 0.8, 0.4), x, y,
                         bias=-0.04, gain=1.0), 0.85
        if lit and plain < BODY_IN + 3.5:
            return BLACK, 0.4 * (1 - (plain - BODY_IN) / 3.5) ** 2
        return None
    if outer < BAR[0]:
        k = 0.22 if lit else 0.55
        a = k * smoothstep(0.0, BAR[0], outer) ** 1.3
        return (BLACK, a) if a > 0.004 else None
    if outer <= BAR[1]:
        def z(u, v):
            g = frame_at(u, v, W, H)
            t = (g[1] if g else 0.0) - BAR[0]
            return bevel(t, BAR[1] - BAR[0], 1.5, 0.35) - 0.9 * math.exp(-((t - 3.5) / 0.45) ** 2)
        return metal(z, x, y), 1.0
    if LINE[0] <= inner <= LINE[1]:
        def z(u, v):
            g = frame_at(u, v, W, H)
            return 0.8 * math.sin(math.pi * clamp(((g[2] if g else 0.0) - LINE[0]) / (LINE[1] - LINE[0])))
        return metal(z, x, y, bias=0.1, gain=1.1), 1.0
    return GAP, 1.0


def window():
    return render(256, 256, lambda x, y: frame_px(x, y, 256.0, 256.0), 4).save("window.png")


# --- The body (body.png) ------------------------------------------------------------------------------------------------

def fan_lattice(x, y, cw=64.0, ch=32.0, R=32.0, ring=(32.0, 22.0, 13.0), rays=8):
    """A fan-scale lattice (rows of overlapping semicircular fans, each row half a fan across): the distance to its
    nearest line, repeating every 2 * cw across... and every 2 * ch down (both divide 256)."""
    j0 = int(math.floor(y / ch))
    for j in (j0 + 1, j0 + 2):          # the lowest fan holding the point is drawn over those above it
        cy = j * ch
        off = (cw / 2.0) if (j % 2) else 0.0
        i = round((x - off) / cw)
        for ii in (i - 1, i, i + 1):
            cx = ii * cw + off
            dx, dy = x - cx, y - cy
            r = math.hypot(dx, dy)
            if dy <= 0 and r <= R:
                d = min(abs(r - q) for q in ring)
                ang = math.atan2(-dy, dx)           # 0 .. pi
                if r > ring[-1]:
                    step = math.pi / rays
                    a = (ang % step)
                    d = min(d, min(a, step - a) * r)
                return d
    return 99.0


def body():
    n1, n2, n4 = Noise(9101, 4, 4), Noise(9102, 2, 2), Noise(9104, 64, 64)
    img = render(256, 256, lambda x, y: (GOLD, cover(fan_lattice(x, y) - 0.35, 0.7)), 3)
    for y in range(256):
        for x in range(256):
            i = y * 256 + x
            u, v = x / 64.0, y / 64.0
            sheen = 0.5 + 0.5 * n1.fbm(u, v, 2)
            warm = 0.5 + 0.5 * n2.fbm(x / 128.0, y / 128.0, 1)
            c = mix(LACQUER, (0.060, 0.056, 0.066), 0.55 * smoothstep(0.35, 1.0, sheen))
            c = mix(c, (0.05, 0.04, 0.035), 0.25 * warm)
            g = 0.0025 * n4.at(x / 2.0, y / 2.0)
            line = img.a[i] * 0.075
            c = mix((c[0] + g, c[1] + g, c[2] + g), GOLD, line)
            img.r[i], img.g[i], img.b[i], img.a[i] = c[0], c[1], c[2], 1.0
    n = 256 * 256
    for ch, want in ((img.r, LACQUER[0]), (img.g, LACQUER[1]), (img.b, LACQUER[2])):
        k = want / (sum(ch) / n)
        for i in range(n):
            ch[i] *= k
    return img.save("body.png")


# --- The sunburst: one ray (ray.png), the rest crest's fan (crestrays.png) ------------------------------------------------

def ray():
    """One tapering ray, white light: its root wide and bright at the bottom centre, tapering to a soft point at the
    top, soft across, nothing at the canvas's sides or top."""
    def fn(x, y):
        t = clamp((256.0 - y) / 250.0)          # 0 at the root, 1 at the tip
        w = 13.0 * (1 - t) ** 0.85 + 0.8
        dx = abs(x - 32.0)
        across = 0.8 * math.exp(-(dx / (w * 0.55)) ** 2) + 0.35 * math.exp(-(dx / (w * 1.25)) ** 2)
        along = (1 - t) ** 0.6 * (1 - smoothstep(0.82, 1.0, t))
        core = 0.35 * math.exp(-(dx / 1.4) ** 2) * (1 - t) ** 1.4
        # the root softened over its last rows, so the cut at the canvas's bottom never shows as the ray turns
        root = 1 - 0.9 * smoothstep(246.0, 256.0, y)
        return clamp((across + core) * along) * root * (1 - smoothstep(27.0, 31.5, dx))
    return light_field(64, 256, fn, 3).save("ray.png")


def crestrays():
    """The rest crest's sunburst (white light, added): thirteen tapering rays fanned over a semicircle from the bottom
    centre, alternately long and short, with a soft glow at their root; nothing at the canvas's sides or top."""
    def fn(x, y):
        dx, dy = x - 128.0, 128.0 - y
        r = math.hypot(dx, dy)
        if dy < -1:
            return 0.0
        ang = math.atan2(max(dy, 0.0), dx)       # 0 .. pi
        best = 0.0
        for k in range(13):
            a0 = math.pi * (k + 0.5) / 13.0
            L = 122.0 if k % 2 == 0 else 92.0
            t = r / L
            if t >= 1:
                continue
            da = abs(ang - a0) * r
            w = 6.5 * (1 - t) ** 0.9 + 0.6
            v = (0.85 * math.exp(-(da / w) ** 2) + 0.2 * math.exp(-(da / (w * 2.4)) ** 2)) * (1 - t) ** 0.7
            v *= 1 - smoothstep(0.8, 1.0, t)
            best = max(best, v)
        glow = 0.4 * math.exp(-(r / 26.0) ** 2)
        return clamp(best + glow) * (1 - smoothstep(124.0, 127.0, r)) * smoothstep(-1.0, 1.5, dy)
    return light_field(256, 128, fn, 3).save("crestrays.png")


# --- The crown (crown.png) ------------------------------------------------------------------------------------------------

CX = 128.0
TIERS = [  # half width, arch height (y of the arch's top is top), from the front (widest, lowest) to the back
    dict(w=118.0, ry=50.0, top=200.0, win="rect", n=9),
    dict(w=95.0, ry=42.0, top=170.0, win="tri", n=9),
    dict(w=73.0, ry=34.0, top=141.0, win="round", n=7),
    dict(w=53.0, ry=27.0, top=114.0, win="tri", n=7),
    dict(w=35.0, ry=20.0, top=90.0, win="rect", n=5),
]
for _t in TIERS:
    _t["sy"] = _t["top"] + _t["ry"]               # the arch's springing line (its centre's y)
PLINTH = [(4.0, 246.0, 252.0, 256.0), (10.0, 241.0, 246.0, 256.0), (18.0, 237.0, 238.0, 256.0)]   # stepped base


def tier_sd(t, x, y):
    """A tier: a rectangle from its springing line down to the base, under an elliptical arch: signed distance."""
    dx, dy = x - CX, y - t["sy"]
    if dy >= 0:
        return max(abs(dx) - t["w"], y - 256.0)
    return sd_ellipse(x, y, CX, t["sy"], t["w"], t["ry"])


def tier_polar(t, x, y):
    """(phi 0..pi from the right, rho 0..1 out to the arch) of a point above a tier's springing line."""
    u, v = (x - CX) / t["w"], (t["sy"] - y) / t["ry"]
    return math.atan2(max(v, 0.0), u), math.hypot(u, v)


def spire_sd(x, y):
    """The slim spire: a mast tapering from 4.5 across at its foot (y 100) to a point at y 3, a small orb at y 40."""
    if y < 3.0 or y > 112.0:
        return 99.0
    t = (y - 3.0) / 109.0
    w = 0.5 + 4.0 * t ** 1.2
    d = abs(x - CX) - w
    d = min(d, math.hypot(x - CX, y - 40.0) - 3.6)
    return d


def window_sd(t, idx, x, y):
    """The windows in a tier's visible band: n of them round the arch at mid band, of the tier's shape."""
    phi, rho = tier_polar(t, x, y)
    n = t["n"]
    k = int(round(phi / math.pi * (n + 1)))
    if k < 1 or k > n:
        return 99.0
    a = math.pi * k / (n + 1)
    # the band runs from the front tier's arch out to this one's; the windows sit in its middle
    rho_c = 1.0 - (5.5 + 0.5 * idx) / t["ry"] - 0.18
    ex, ey = CX + t["w"] * rho_c * math.cos(a), t["sy"] - t["ry"] * rho_c * math.sin(a)
    # the radial direction at the window, in pixels
    rx, ry = math.cos(a) / t["w"], -math.sin(a) / t["ry"]
    ln = math.hypot(rx, ry)
    rx, ry = rx / ln, ry / ln
    tx, ty = -ry, rx
    px, py = x - ex, y - ey
    r, s = px * rx + py * ry, px * tx + py * ty
    size = 4.4 + 0.35 * (4 - idx)
    kind = t["win"]
    if kind == "tri":       # a vaulted triangle, its point outward
        return max(-r - size, (abs(s) - (size - r) * 0.55))
    if kind == "round":
        return math.hypot(r, s) - size * 0.8
    return max(abs(r) - size * 1.05, abs(s) - size * 0.45)


def crown_px(x, y):
    # the front-most tier holding the point
    hit = None
    for idx, t in enumerate(TIERS):
        if tier_sd(t, x, y) <= 0:
            hit = idx
            break
    pl = linf_union(x, y, [(CX - 124.0 + 6 * k, y0, CX + 124.0 - 6 * k, y1) for k, (_, y0, _, y1) in
                           enumerate(PLINTH)]) if y > 236 else 99.0
    if pl <= 0:
        # the plinth: three gold steps
        def z(u, v):
            return 1.6 * clamp(-linf_union(u, v, [(CX - 124.0 + 6 * k, y0, CX + 124.0 - 6 * k, y1)
                                                 for k, (_, y0, _, y1) in enumerate(PLINTH)]) / 1.6) - 0.02 * v
        col = metal(z, x, y, bias=0.06, gain=1.6)
        return scale3(col, 1.0 - 0.3 * (y - 237.0) / 19.0), 1.0
    if hit is None:
        if spire_sd(x, y) <= 0:
            def zs(u, v):
                tt = clamp((v - 3.0) / 109.0)
                w = 0.5 + 4.0 * tt ** 1.2
                orb = 3.6 - math.hypot(u - CX, v - 40.0)
                return max(math.sqrt(max(0.0, w * w - (u - CX) ** 2)), math.sqrt(max(0.0, orb * (7.2 - orb))) if orb > 0 else 0)
            band = (y > 40 and int((y - 44.0) // 14.0) % 2 == 0 and (y - 44.0) % 14.0 < 3.0) or math.hypot(x - CX, y - 40.0) < 3.6
            col = metal(zs, x, y, GOLD_RAMP if band else STEEL_RAMP, gain=1.6, spec=0.6)
            return col, 1.0
        return None
    t = TIERS[hit]
    front = TIERS[hit - 1] if hit > 0 else None
    d_edge = -tier_sd(t, x, y)                         # pixels in from this tier's outline
    d_front = tier_sd(front, x, y) if front else 99.0  # pixels out from the tier in front of it
    # a dark rim on the silhouette, and where the tier passes behind the one in front (a soft occlusion)
    occ = 0.45 * math.exp(-max(0.0, d_front) / 3.0) if front else 0.0
    # the gold trim along the arch's outline, a dark line under it
    if d_edge < 5.5 and y < t["sy"] + 1:
        def zg(u, v):
            dd = -tier_sd(t, u, v)
            return bevel(dd, 5.5, 1.3, 0.3) - 0.7 * math.exp(-((dd - 2.75) / 0.4) ** 2)
        col = metal(zg, x, y, gain=1.4)
        return (scale3(col, 1 - occ * 0.3), 1.0)
    if d_edge < 5.5:
        # the vertical sides below the arch: gold edges too
        def zv(u, v):
            dd = -tier_sd(t, u, v)
            return bevel(dd, 5.5, 1.3, 0.3) - 0.7 * math.exp(-((dd - 2.75) / 0.4) ** 2)
        return scale3(metal(zv, x, y, gain=1.4), 1 - occ), 1.0
    if d_edge < 6.4:
        return (0.05, 0.04, 0.03), 1.0
    # the windows, lit warm from inside, a fine gold mullion round each
    wd = window_sd(t, hit, x, y) if y < t["sy"] else 99.0
    if wd < 2.0:
        if wd > 1.0:
            return scale3(metal(lambda u, v: bevel(window_sd(t, hit, u, v) - 1.0, 1.0, 0.5), x, y, gain=1.2), 1 - occ), 1.0
        if wd > 0:
            return (0.06, 0.035, 0.015), 1.0
        glow = clamp(-wd / 2.8)
        return mix((0.95, 0.55, 0.20), (1.0, 0.96, 0.82), glow ** 0.8), 1.0
    # the steel face, ribbed in a sunburst from the arch's centre, domed so it turns from the light
    def zf(u, v):
        if v < t["sy"]:
            phi, rho = tier_polar(t, u, v)
            rib = 0.55 * abs(math.sin(phi * (t["n"] + 1) * 1.5))
            return 3.0 * math.sqrt(max(0.0, 1.0 - rho)) + rib
        return 3.0 * math.sqrt(max(0.0, (t["w"] - abs(u - CX)) / t["w"])) * 0.6
    col = metal(zf, x, y, STEEL_RAMP, gain=1.5, spec=0.3, gloss=20, bias=-0.13)
    # the band darker toward the tier in front of it, as a recess
    return scale3(col, (1 - occ) * (0.78 + 0.22 * clamp(d_front / 14.0) if front else 1.0)), 1.0


def crown():
    return render(256, 256, crown_px, 3).save("crown.png")


# --- The step trim (step.png) ---------------------------------------------------------------------------------------------

def step():
    """A gold step-trim bar, the same in every column: a bright top line, the bar, its dark lower edge, a soft shadow
    below it."""
    def fn(x, y):
        if 2.0 <= y <= 10.5:
            return metal(lambda u, v: bevel(v - 2.0, 8.5, 1.6, 0.4), x, y, gain=1.5), 1.0
        if 10.5 < y < 15.5:
            return BLACK, 0.5 * (1 - (y - 10.5) / 5.0) ** 1.6
        return None
    return render(64, 16, fn, 4).save("step.png")


# --- The elevator doors (doorfill.png, stile.png, fan.png, seam.png) ----------------------------------------------------

def fan_shape(x, y, cx, cy, R):
    """A gold fan medallion (a semicircle above (cx, cy), radius R): (distance to its gold, height, material) where
    the material is "gold", "jade" or "gap"; None outside it."""
    dx, dy = x - cx, cy - y
    r = math.hypot(dx, dy)
    if dy < -0.5 or r > R:
        return None
    ang = math.atan2(max(dy, 0.0), dx)
    hub = 0.2 * R
    if r < hub:
        if r < hub * 0.62:
            return -(hub * 0.62 - r), 1.6 * math.sqrt(max(0.0, 1 - (r / (hub * 0.62)) ** 2)), "jade"
        return -min(r - hub * 0.62, hub - r), bevel(r - hub * 0.62, hub * 0.38, 0.8), "gold"
    rim0 = 0.86 * R
    if r > rim0:
        # the outer rim: a gold band with a stepped scallop along its inside
        return -min(r - rim0, R - r), bevel(r - rim0, R - rim0, 1.0, 0.3), "gold"
    # rays (nine) and palm fronds between them
    n = 9
    step_ = math.pi / n
    k = min(n - 1, int(ang / step_))
    a0 = (k + 0.5) * step_
    da = (ang - a0) * r                  # across the ray, pixels
    t = (r - hub) / (rim0 - hub)
    ray_w = 0.9 + 1.6 * t
    if abs(da) < ray_w:
        return -(ray_w - abs(da)), bevel(da + ray_w, 2 * ray_w, 0.8, 0.2), "gold"
    # the frond: a leaf between two rays, its midrib along the middle angle
    mid = (k + 1.0) * step_ if da > 0 else k * step_
    if 0.05 < mid < math.pi - 0.05:
        dm = (ang - mid) * r
        leaf_w = 0.45 * step_ * r * math.sin(math.pi * clamp(t * 1.05)) ** 0.9
        if abs(dm) < leaf_w and t > 0.12:
            # the leaf's veins: fine chevrons toward its tip
            vein = 0.35 * abs(math.sin((r - abs(dm) * 1.2) * 0.9))
            return -(leaf_w - abs(dm)), bevel(dm + leaf_w, 2 * leaf_w, 0.6, 0.6) - vein, "gold"
    return 1.0, 0.0, "gap"


def vesica(x, y, cx, cy, ang, L, W):
    """A pointed petal (two circles' lens) centred at (cx, cy), its tips L along the angle ang (degrees from up), W
    across: signed distance."""
    a = math.radians(ang)
    dx, dy = x - cx, y - cy
    u = dx * math.sin(a) - dy * math.cos(a)      # along the petal
    v = dx * math.cos(a) + dy * math.sin(a)      # across it
    R = (L * L + W * W) / (2.0 * W)
    c = R - W
    return max(math.hypot(u, v - c), math.hypot(u, v + c)) - R


LOTUS = [(64.0, 36.0, 0.0, 27.0, 9.5), (50.0, 44.0, -32.0, 22.0, 8.0), (78.0, 44.0, 32.0, 22.0, 8.0),
         (38.0, 54.0, -62.0, 18.0, 6.5), (90.0, 54.0, 62.0, 18.0, 6.5)]


def lotus(x, y):
    """The lotus: five pointed petals (each a gold outline round a smaller gold petal), a cup under them and a jade
    bud: (distance to gold, height, material) or None."""
    db = math.hypot(x - 64.0, y - 61.0) - 3.6
    if db < 0:
        return db, 1.4 * math.sqrt(max(0.0, -db / 3.6)), "jade"
    cup = max(abs(math.hypot(x - 64.0, y - 46.0) - 22.0) - 1.6, 46.0 - y + 4.0, y - 67.0)
    if cup < 0:
        return cup, bevel(-cup, 3.2, 0.9), "gold"
    best = None
    for cx, cy, ang, L, W in LOTUS:
        d = vesica(x, y, cx, cy, ang, L, W)
        if d < 0:
            if d > -1.9:
                return d, bevel(-d, 1.9, 0.7), "gold"
            di = vesica(x, y, cx, cy, ang, L * 0.6, W * 0.42)
            if di < 0:
                return di, bevel(-di, W * 0.42, 0.8, 0.6), "gold"
            best = (1.0, 0.0, "gap")
    return best


def door_motif(x, y):
    """One 128 x 128 cell of the door's marquetry at (x, y) in the cell (0..128): (distance to gold, height, material).
    The top half a lotus fan, the bottom half inverted chevrons, framed by a gold line shared with the next cell."""
    # the cell's frame (half on each side of the cell's edge)
    fd = min(x, 128.0 - x, y, 128.0 - y)
    if fd < 2.0:
        return -(2.0 - fd), bevel(fd + 2.0, 4.0, 0.9), "gold"
    if fd < 3.2:
        return 1.0, 0.0, "gap"
    # a fine inner line
    if 5.0 <= fd <= 6.0:
        return -min(fd - 5.0, 6.0 - fd), 0.4, "gold"
    if y < 68.0:
        s = lotus(x, y)
        if s is not None:
            return s
        # a stepped ziggurat in each top corner above the fan's shoulders
        X = x if x < 64.0 else 128.0 - x
        zr = [(6.0, 6.0, 6.0 + a, 6.0 + b) for a, b in ((20.0, 5.0), (15.0, 10.0), (10.0, 15.0), (5.0, 20.0))]
        dz = linf_union(X, y, zr)
        if dz <= 0 and min(X, y) > 6.8:
            return dz, 1.1 * clamp(-dz / 1.1), "gold"
        return 1.0, 0.0, "gap"
    # the inverted chevrons: bands rising to a point at the middle (A shapes), stepping down the half
    f = (y - 72.0) - 0.85 * abs(x - 64.0) + 54.0
    band = f % 13.0
    if y > 72.0 and band < 6.0 and y < 121.0:
        return -min(band, 6.0 - band) * 0.75, bevel(band, 6.0, 1.0, 0.25), "gold"
    return 1.0, 0.0, "gap"


def doorfill():
    """Gilded marquetry for the elevator doors' leaves, seamless both ways, opaque: gold inlay (bevelled, lit from the
    top left) set in black lacquer, 2 x 2 cells of the motif."""
    def z_at(u, v):
        d, h, m = door_motif(u % 128.0, v % 128.0)
        return h if m != "gap" else 0.0

    def fn(x, y):
        d, h, m = door_motif(x % 128.0, y % 128.0)
        if m == "gap":
            # glossy lacquer, a faint top-left sheen across each cell
            k = 0.5 + 0.5 * math.cos(((x % 128.0) + (y % 128.0)) / 256.0 * math.pi)
            return mix(LACQUER, (0.07, 0.065, 0.075), 0.5 * k), 1.0
        keys = JADE_RAMP if m == "jade" else GOLD_RAMP
        return metal(z_at, x, y, keys, gain=1.5), 1.0
    return render(256, 256, fn, 3).save("doorfill.png")


def stile():
    """A door's leading edge: a vertical rounded steel bar with a gold inlay down its middle and gold rivets every 64,
    the same down its length (tiles over 256); clear past its sides."""
    def h(u, v):
        dx = u - 16.0
        if abs(dx) > 13.5:
            return 0.0
        z = 5.0 * math.sqrt(max(0.0, 1 - (dx / 13.5) ** 2))
        if abs(dx) < 3.0:
            z += 0.8
        rv = math.hypot(dx, ((v - 32.0) % 64.0) - 32.0 + 0.0)
        if rv < 3.6:
            z += 2.2 * math.sqrt(1 - (rv / 3.6) ** 2)
        return z

    def fn(x, y):
        dx = x - 16.0
        if abs(dx) > 14.5:
            return None
        if abs(dx) > 13.5:
            return (0.03, 0.03, 0.035), 1.0
        rv = math.hypot(dx, ((y - 32.0) % 64.0) - 32.0)
        gold = abs(dx) < 3.0 or rv < 3.6
        if 3.0 <= abs(dx) < 3.6 and rv >= 3.6:
            return (0.05, 0.045, 0.04), 1.0
        return metal(h, x, y, GOLD_RAMP if gold else STEEL_RAMP, gain=1.4, spec=0.5), 1.0
    return render(32, 256, fn, 4).save("stile.png")


def fan():
    """The door's fan medallion: a semicircle of rays and palm fronds on the canvas's bottom, its middle at the
    canvas's middle, so its two halves meet at the seam into one fan."""
    def z_at(u, v):
        s = fan_shape(u, v, 64.0, 64.0, 61.0)
        return s[1] if s and s[2] != "gap" else 0.0

    def fn(x, y):
        s = fan_shape(x, y, 64.0, 64.0, 61.0)
        if s is None:
            return None
        d, h, m = s
        if m == "gap":
            return mix(LACQUER, ONYX, 0.4), 1.0
        return metal(z_at, x, y, JADE_RAMP if m == "jade" else GOLD_RAMP, gain=1.5), 1.0
    return render(128, 64, fn, 4).save("fan.png")


def seam():
    """The doors' meeting line: a soft warm glow (white, added), the same down its length, clear at its sides."""
    def fn(x, y):
        d = abs(x - 16.0)
        return (0.85 * math.exp(-(d / 1.6) ** 2) + 0.4 * math.exp(-(d / 5.5) ** 2)) * (1 - smoothstep(12.0, 15.5, d))
    return light_field(32, 256, fn, 3).save("seam.png")


# --- The floor dial (dial.png, needle.png) ------------------------------------------------------------------------------

def dial():
    """A semicircular floor indicator above the doors: a gold arc (bevelled), a pale inner line, an onyx face, eleven
    floor ticks (every fifth longer), a stepped crest at its apex and a hub at its pivot; its base line the bottom
    row, its pivot the bottom centre."""
    ox, oy = 128.0, 128.0

    def parts(u, v):
        dx, dy = u - ox, oy - v
        r = math.hypot(dx, dy)
        if dy < 0 or r > 123.0:
            # the stepped crest above the apex
            return None
        ang = math.atan2(dy, dx)
        if r > 110.0:
            return "gold", bevel(r - 110.0, 13.0, 1.6, 0.4)
        if 102.0 < r < 104.0:
            return "pale", 0.6
        if r < 15.0:
            return "gold", bevel(r + 15.0, 30.0, 1.4, 1.0)
        for k in range(11):
            a = math.pi * (1 - k / 10.0)
            length = 22.0 if k % 5 == 0 else 13.0
            if 100.0 - length < r < 100.0:
                if abs((ang - a) * r) < (1.4 if k % 5 == 0 else 0.9):
                    return "gold", 0.6
        return "face", 0.0

    def z_at(u, v):
        p = parts(u, v)
        return p[1] if p else 0.0

    def fn(x, y):
        p = parts(x, y)
        crest = linf_union(x, y, [(118.0, 1.0, 138.0, 6.0), (112.0, 3.5, 144.0, 6.0)])
        if crest <= 0:
            return metal(lambda u, v: 1.2 * clamp(-linf_union(u, v, [(118.0, 1.0, 138.0, 6.0),
                                                                    (112.0, 3.5, 144.0, 6.0)]) / 1.2), x, y), 1.0
        if p is None:
            return None
        m = p[0]
        if m == "face":
            dx, dy = x - ox, oy - y
            k = 0.5 + 0.5 * (-dx - dy) / 140.0
            return mix((0.04, 0.038, 0.042), (0.11, 0.10, 0.095), clamp(k) * 0.6), 0.95
        return metal(z_at, x, y, bias=0.12 if m == "pale" else 0.0, gain=1.4), 1.0
    return render(256, 128, fn, 3).save("dial.png")


def needle():
    """The dial's needle, its pivot at the bottom centre: a slim gold blade tapering to a point near the top, a round
    counterweight at the pivot (cut by the canvas's bottom)."""
    def sd(u, v):
        t = clamp((v - 8.0) / 118.0)
        w = 0.5 + 2.6 * t
        d = max(abs(u - 8.0) - w, 8.0 - v)
        return min(d, math.hypot(u - 8.0, v - 128.0) - 6.0)

    def fn(x, y):
        d = sd(x, y)
        if d > 0:
            return None
        return metal(lambda u, v: 1.6 * clamp(-sd(u, v) / 1.8), x, y, gain=1.5, spec=0.6), 1.0
    return render(16, 128, fn, 4).save("needle.png")


# --- Bubbles, glints, glows, motes ----------------------------------------------------------------------------------------

def bubble():
    """A champagne bubble (white): a thin bright ring, a clear centre, a bright highlight at its top left and a faint
    reflection opposite."""
    def fn(x, y):
        d = math.hypot(x - 16.0, y - 16.0)
        ring = 0.8 * math.exp(-((d - 11.0) / 0.9) ** 2) + 0.06 * (1 - smoothstep(10.0, 11.0, d))
        hi = 0.95 * math.exp(-(math.hypot(x - 11.6, y - 11.4) / 1.6) ** 2)
        lo = 0.3 * math.exp(-(math.hypot(x - 20.0, y - 20.5) / 1.5) ** 2)
        return clamp(ring + hi + lo) * (1 - smoothstep(13.5, 15.5, d))
    return light_field(32, 32, fn, 4).save("bubble.png")


def sparkle():
    return star(64, 20.0, 2.4, (0.35, 6.5), 0.95, 0.0, 30.0).save("sparkle.png")


def glow():
    nz = Noise(9301, 5, 1)

    def fn(x, y):
        dx, dy = x - 64, y - 64
        d = math.hypot(dx, dy)
        ang = math.atan2(dy, dx)
        rr = 26.0 * (1 + 0.16 * nz.fbm(ang / TAU * 5, 0.5, 1))
        a = 0.85 * math.exp(-(d / rr) ** 2) + 0.25 * math.exp(-(d / (rr * 1.8)) ** 2)
        return a * (1 - smoothstep(52.0, 62.0, d))
    return light_field(128, 128, fn).save("glow.png")


def mote():
    return light_field(32, 32, lambda x, y: (0.75 * math.exp(-(math.hypot(x - 16, y - 16) / 5.0) ** 2)
                                             + 0.3 * math.exp(-(math.hypot(x - 16, y - 16) / 9.0) ** 2))
                       * (1 - smoothstep(12.5, 15.5, math.hypot(x - 16, y - 16)))).save("mote.png")


# --- The rest theme's pieces --------------------------------------------------------------------------------------------

def stud():
    """A chevron stud for the frame's outer bar: a gold chevron pointing down round a jade cabochon (drawn 12 square)."""
    def parts(u, v):
        X, Y = u - 16.0, v - 16.0
        rj = math.hypot(X, (Y - 3.0) * 1.15)
        if rj < 4.4:
            return "jade", 1.8 * math.sqrt(max(0.0, 1 - (rj / 4.4) ** 2)) + 0.6
        # the chevron: a V band round it
        f = -Y + 1.0 - 1.0 * abs(X)
        g = -Y - 6.0 + 1.0 * abs(X)
        band = max(abs(f + 6.0) - 6.0, abs(X) - 13.0, -(Y + 12.0), Y - 13.0)
        if band < 0 and not (rj < 6.0):
            return "gold", bevel(-band, 12.0, 1.4, 0.5)
        if rj < 6.0:
            return "gold", bevel(6.0 - rj, 1.6, 0.9)
        return None

    def z_at(u, v):
        p = parts(u, v)
        return p[1] if p else 0.0

    def fn(x, y):
        p = parts(x, y)
        if p is None:
            return None
        return metal(z_at, x, y, JADE_RAMP if p[0] == "jade" else GOLD_RAMP, gain=1.4), 1.0
    return render(32, 32, fn, 4).save("stud.png")


def medallion():
    """The feather's fan medallion: a gold sunburst fan over a stepped ziggurat plinth, a jade hub."""
    plinth = [(34.0, 95.0, 94.0, 103.0), (24.0, 103.0, 104.0, 111.0), (14.0, 111.0, 114.0, 119.0)]

    def parts(u, v):
        s = fan_shape(u, v, 64.0, 94.0, 58.0)
        if s is not None and s[2] != "gap":
            return s[2], s[1]
        if s is not None:
            return "gap", 0.0
        d = linf_union(u, v, plinth)
        if d <= 0:
            return "gold", 1.4 * clamp(-d / 1.4)
        return None

    def z_at(u, v):
        p = parts(u, v)
        return p[1] if p and p[0] != "gap" else 0.0

    def fn(x, y):
        p = parts(x, y)
        if p is None:
            return None
        if p[0] == "gap":
            return mix(LACQUER, ONYX, 0.5), 1.0
        return metal(z_at, x, y, JADE_RAMP if p[0] == "jade" else GOLD_RAMP, gain=1.5), 1.0
    return render(128, 128, fn, 3).save("medallion.png")


def chevrons():
    """Nested chevrons pointing down (white, tinted by the theme), repeating down a 64 tile, fading at its sides."""
    def fn(x, y):
        f = (y - 0.75 * abs(x - 32.0)) % 16.0
        d = min(abs(f - 2.0), abs(f - 9.0) * 1.6)
        a = cover(d - 0.9, 0.7) * (1.0 if abs(f - 2.0) < abs(f - 9.0) * 1.6 else 0.55)
        return a * (1 - smoothstep(24.0, 31.0, abs(x - 32.0)))
    return light_field(64, 64, fn, 4).save("chevrons.png")


def stepped(x0, y0, x1, y1, s, n, left=True, right=True):
    """A rect with stepped corners: n setbacks of s at each corner on the sides asked (rects for linf_union)."""
    rects = []
    for k in range(n + 1):
        a = s * (n - k)
        b = s * k
        rects.append((x0 + (a if left else 0), y0 + b, x1 - (a if right else 0), y1 - b))
    return rects


TAB_SHAPE = stepped(1.0, 1.0, 140.0, 31.0, 2.5, 2, True, False)


def tabs():
    def plain(x, y):
        d = linf_union(x, y, TAB_SHAPE)
        if d > 0:
            return None
        if d > -1.0:
            return (0.01, 0.01, 0.012), 0.96
        if d > -2.0:
            return metal(lambda u, v: 0.0, x, y, bias=-0.06 if y > 16 else 0.06), 0.96
        if d > -3.0:
            return (0.02, 0.02, 0.025), 0.96
        c = mix((0.10, 0.095, 0.09), ONYX, smoothstep(3.0, 28.0, y))
        return c, 0.96
    render(128, 32, plain, 4).save("tab.png")

    def sel(x, y):
        d = linf_union(x, y, TAB_SHAPE)
        if d > 0:
            return None
        if d > -1.0:
            return (0.12, 0.07, 0.02), 1.0
        if -4.6 < d < -3.8:
            return mix(GOLD_DEEP, (0.25, 0.15, 0.05), 0.5), 1.0
        z = lambda u, v: 1.6 * clamp(-linf_union(u, v, TAB_SHAPE) / 2.0) + 0.6 * (1 - (v - 1) / 30.0)
        return metal(z, x, y, gain=1.3, bias=0.04 - 0.1 * smoothstep(4.0, 30.0, y)), 1.0
    render(128, 32, sel, 4).save("tab_selected.png")


BUTTON_SHAPE = stepped(1.0, 1.0, 127.0, 31.0, 2.0, 2)


def plate(keys, rim_gold=True, name=None, bias=0.0):
    def fn(x, y):
        d = linf_union(x, y, BUTTON_SHAPE)
        if d > 0:
            ds = linf_union(x - 0.0, y - 1.0, BUTTON_SHAPE)
            return (BLACK, 0.4 * (1 - clamp(ds / 1.5))) if ds < 1.5 else None
        if d > -0.8:
            return (0.03, 0.02, 0.01), 1.0
        if rim_gold and d > -2.0:
            return metal(lambda u, v: bevel(-linf_union(u, v, BUTTON_SHAPE) - 0.8, 1.2, 0.6), x, y), 1.0
        if -4.0 < d < -3.4 and keys is GOLD_RAMP:
            return mix(GOLD_DEEP, (0.25, 0.15, 0.05), 0.4), 1.0
        z = lambda u, v: 1.2 * clamp(-linf_union(u, v, BUTTON_SHAPE) / 2.5) - 0.012 * v
        return metal(z, x, y, keys, gain=1.1, spec=0.25, bias=bias - 0.08 * smoothstep(2.0, 30.0, y)), 1.0
    return render(128, 32, fn, 4).save(name)


def buttons():
    plate(GOLD_RAMP, False, "button.png", 0.02)
    plate(ONYX_RAMP, True, "button_plain.png", 0.0)
    plate(GARNET_RAMP, True, "button_danger.png", -0.04)


def hot():
    """The header buttons' highlight under the pointer: a faint gold plate with stepped corners and a gold rim."""
    shape = stepped(4.0, 4.0, 60.0, 60.0, 3.0, 2)

    def fn(x, y):
        d = linf_union(x, y, shape)
        if d > 0:
            return None
        if d > -1.2:
            return GOLD, 0.55
        return mix(GOLD, GOLD_PALE, 0.3 * (1 - y / 64.0)), 0.16
    return render(64, 64, fn, 4).save("hot.png")


# --- Checks ---------------------------------------------------------------------------------------------------------

FILES = {"window.png": (256, 256), "body.png": (256, 256), "ray.png": (64, 256), "crown.png": (256, 256),
         "step.png": (64, 16), "doorfill.png": (256, 256), "stile.png": (32, 256), "fan.png": (128, 64),
         "seam.png": (32, 256), "dial.png": (256, 128), "needle.png": (16, 128), "bubble.png": (32, 32),
         "sparkle.png": (64, 64), "glow.png": (128, 128), "mote.png": (32, 32), "crestrays.png": (256, 128),
         "stud.png": (32, 32), "medallion.png": (128, 128), "chevrons.png": (64, 64), "tab.png": (128, 32),
         "tab_selected.png": (128, 32), "button.png": (128, 32), "button_plain.png": (128, 32),
         "button_danger.png": (128, 32), "hot.png": (64, 64)}

WHITE = ["ray.png", "crestrays.png", "seam.png", "bubble.png", "sparkle.png", "glow.png", "mote.png", "chevrons.png"]


def lum_(p):
    return 0.3 * p[0] + 0.59 * p[1] + 0.11 * p[2]


def check_window():
    """The 9-slice source (Slice 24 every side): its centre clear; each edge slice the same along its length; the
    corners cut away in steps (the very corner clear); the outer bar and the lacquer opaque from 3 to 15 in on every
    side; the body's edge (16 in) covered and the frame clear past the hairline."""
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
    corner = max(at(x, y)[3] for x, y in ((0, 0), (255, 0), (0, 255), (255, 255), (2, 2), (253, 253)))
    ok &= report("window.png stepped corners: the corner itself clear (most alpha %d)" % corner, corner == 0)
    least = min(min(at(k, 128)[3], at(255 - k, 128)[3], at(128, k)[3], at(128, 255 - k)[3]) for k in range(3, 16))
    ok &= report("window.png bands opaque 3..15 in (least alpha %d)" % least, least == 255)
    past = max(max(at(k, 128)[3], at(128, k)[3]) for k in (21, 22, 23))
    ok &= report("window.png clear past the hairline, 21..23 in (most alpha %d)" % past, past == 0)
    bar = sum(lum_(at(128, k)) for k in range(4, 9)) / 5
    gap = lum_(at(128, 11))
    ok &= report("window.png gold bar (%.0f) bright on the lacquer gap (%.0f)" % (bar, gap), bar > 120 and gap < 25)
    # lit from the top left: the top band's outer chamfer brighter than the bottom band's
    ok &= report("window.png lit from the top left: top bar edge %d, bottom bar edge %d" % (
        lum_(at(128, 3)), lum_(at(128, 252))), lum_(at(128, 3)) > lum_(at(128, 252)) + 20)
    return ok


def check_crown():
    w, h, px = read_rgba("crown.png")
    xs = [x for x in range(w) if any(px[y * w + x][3] > 128 for y in range(h))]
    ys = [y for y in range(h) if any(px[y * w + x][3] > 128 for x in range(w))]
    mid = (xs[0] + xs[-1]) / 2.0
    base = max(px[255 * w + x][3] for x in range(w))
    ok = report("crown.png %d..%d across (middle %.1f), %d..%d down, its base on row 255 (alpha %d)" % (
        xs[0], xs[-1], mid, ys[0], ys[-1], base), abs(mid - 127.5) <= 1.0 and ys[-1] == 255 and base == 255
        and ys[0] <= 6)
    return ok


def check():
    ok = check_files()
    for name, ways in (("body.png", (True, False)), ("doorfill.png", (True, False)), ("stile.png", (False,)),
                       ("seam.png", (False,)), ("step.png", (True,)), ("chevrons.png", (False,))):
        for across in ways:
            ok &= check_seam(name, across)
    for name, open_ in (("ray.png", ("bottom",)), ("crestrays.png", ("bottom",)), ("bubble.png", ()),
                        ("sparkle.png", ()), ("glow.png", ()), ("mote.png", ()), ("stud.png", ()), ("hot.png", ()),
                        ("medallion.png", ()), ("crown.png", ("bottom",)), ("fan.png", ("bottom",)),
                        ("dial.png", ("bottom",)), ("needle.png", ("bottom",)),
                        ("stile.png", ("top", "bottom")), ("seam.png", ("top", "bottom"))):
        e = check_edges(name, open_)
        ok &= report("edges %-18s clear (open: %s)" % (name, ", ".join(open_) or "none"), e)
    for name in ("button.png", "button_plain.png", "button_danger.png"):
        ok &= check_middle(name)
    for name in WHITE:
        ok &= check_white(name)
    for name in ("body.png", "doorfill.png"):
        ok &= check_opaque(name)
    col, lu, cov = stats("body.png")
    ok &= report("body.png  mean (%.3f, %.3f, %.3f), luminance %.3f" % (col[0], col[1], col[2], lu),
                 all(abs(col[c] - LACQUER[c]) < 0.004 for c in range(3)))
    w, h, px = read_rgba("body.png")
    lums = sorted(lum_(p) for p in px)
    spread = lums[int(len(lums) * 0.995)] - lums[int(len(lums) * 0.005)]
    ok &= report("body.png quiet behind items: luminance spread %.0f of 255 (99%% of pixels)" % spread, spread <= 16)
    col, lu, cov = stats("doorfill.png")
    ok &= report("doorfill.png gilded: mean luminance %.3f" % lu, 0.12 < lu < 0.45)
    ok &= check_window() & check_crown()
    w, h, px = read_rgba("glow.png")
    radii = []
    for k in range(16):
        a = TAU * k / 16
        r = 0
        while r < 63 and px[int(64 + r * math.sin(a)) * w + int(64 + r * math.cos(a))][3] > 60:
            r += 1
        radii.append(r)
    ok &= report("glow.png irregular: radius round it %d to %d" % (min(radii), max(radii)), max(radii) - min(radii) >= 3)
    w, h, px = read_rgba("needle.png")
    piv = px[127 * w + 8][3]
    tip = min(y for y in range(h) if px[y * w + 8][3] > 128)
    ok &= report("needle.png pivot at the bottom centre (alpha %d), tip at row %d" % (piv, tip), piv == 255 and tip <= 16)
    return ok


MAKERS = [window, crown, body, doorfill, dial, fan, medallion, stile, ray, crestrays, step, seam, needle, bubble,
          sparkle, glow, mote, stud, chevrons, tabs, buttons, hot]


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
