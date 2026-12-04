#!/usr/bin/env python3
# Makes the Races - Dracthyr theme's art (a BetterBags Next theme): the Dracthyr, a draconic race made by Neltharion of
# the black dragonflight and awakened in the Forbidden Reach; Valdrakken's titan-forged draconic architecture, "defined by
# gilded edges and sharp points"; the five dragonflights (red, blue, green, bronze and black) and an evoker's Pyre, a
# prismatic swirl of every flight's colour (warcraft.wiki.gg). Everything drawn here is this theme's own design in that
# spirit, no crest or game art copied. Violet-black obsidian scales for the body (rows of down-pointing scales, lit from
# the top left, a faint iridescence on their rims); a dorsal spine of swept spikes down the inner side, their tips gilded;
# a titan-gold band of sharp points along the top, violet gems set in it; a bronze band holding the five flights' gems
# along the bottom; the emblem, a dragon's eye in an angular gold setting, drawn closed (crest_lid) and open (crest_eye,
# only the eye, over the lid); a dragon egg in an obsidian-and-gold brazier with its glowing cracks; a horn with a gold
# signet ring; gold corner fittings; scaled plum tabs and buttons (amethyst, plum, ember). The hatching: a great egg of
# fine scales banded in gold runes (egg.png) and its cracks in four frames; the burning: a wall of flame and a net of
# glowing seams. Light (glow, nest_cracks, ash, scale, glint, cracks, flame, embers) is white, its shape in the alpha,
# so the theme tints it; everything else is in its own colours. Lit from the top left: metal, gems and scales are height
# fields, coverage supersampled 4 x 4 at the edges, and shaded. Every random source is seeded: runs are byte-identical.
# Standard library only; the shared drawing helpers (PNG, height fields, checks) are tools/next_kultiran.py's, copied
# (by way of tools/next_pandaren.py). Run from the addon's root:
#   python3 tools/next_dracthyr.py              (everything, then the checks)
#   python3 tools/next_dracthyr.py body crest   (only those)
#   python3 tools/next_dracthyr.py preview      (ASCII previews of the shapes, from the files written)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "Dracthyr")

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


def cover(d, soft=1.0):
    """Coverage of a pixel by a shape whose signed distance (pixels) at its middle is d."""
    return clamp(0.5 - d / soft)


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


def convex_sdf(pts):
    """A convex polygon's distance as the greatest of its edges' signed line distances: exact inside (so its height,
    the negative, is a roof of flat facets, one per edge), exact enough outside for coverage. Returns (sdf, box)."""
    n = len(pts)
    area = sum(pts[i][0] * pts[(i + 1) % n][1] - pts[(i + 1) % n][0] * pts[i][1] for i in range(n))
    sgn = 1.0 if area > 0 else -1.0
    edges = []
    for i in range(n):
        ax, ay = pts[i]
        bx, by = pts[(i + 1) % n]
        dx, dy = bx - ax, by - ay
        ln = math.hypot(dx, dy) or 1.0
        edges.append((ax, ay, sgn * dy / ln, -sgn * dx / ln))

    def sdf(x, y):
        return max((x - ax) * nx + (y - ay) * ny for ax, ay, nx, ny in edges)

    xs, ys = [p[0] for p in pts], [p[1] for p in pts]
    return sdf, (min(xs), min(ys), max(xs), max(ys))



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
        """Moves the colour toward col where something is already drawn, keeping its alpha."""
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


def relief(img, box, fn, material, depth=1.0, gain=1.25, spec=0.45, gloss=24, ambient=0.0, cavity=0.75, tone=None):
    """Draws a raised shape: fn(x, y) at a pixel's middle gives (coverage, height, cavity); the height's slope, times
    depth, turns the surface toward or away from the light, the material's ramp gives its colour (tone(x, y) adds to its
    place on the ramp), a warm highlight where it faces the half vector, cavities darkened."""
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
            nx, ny = -dx, -dy
            ln = math.sqrt(nx * nx + ny * ny + 1.0)
            nx, ny, nz = nx / ln, ny / ln, 1.0 / ln
            diff = nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]
            t = 0.55 + (diff - LIGHT[2]) * gain + ambient
            if tone is not None:
                t += tone(x0 - 1 + i + 0.5, y0 - 1 + j + 0.5)
            col = ramp(material, t)
            hv = max(0.0, nx * HALF[0] + ny * HALF[1] + nz * HALF[2])
            s = spec * hv ** gloss
            k = 1 - cavity * clamp(cav[n])
            col = (min(1, col[0] * k + s), min(1, col[1] * k + s * 0.95), min(1, col[2] * k + s * 0.8))
            img.over((y0 - 1 + j) * img.w + (x0 - 1 + i), col, c)


def shadow(img, box, fn, offset=(1.2, 1.8), blur=1.2, strength=0.5, color=None, clip=False):
    """A soft shadow of a shape (fn(x, y) its coverage) cast down and to the right, under what is drawn after; clipped,
    only on what is already drawn."""
    color = color or SHADE
    x0, y0, x1, y1 = box
    ox, oy = offset
    r = int(math.ceil(blur * 2))
    taps = [(i, j, math.exp(-(i * i + j * j) / (2 * blur * blur))) for j in range(-r, r + 1) for i in range(-r, r + 1)]
    tw = sum(t[2] for t in taps)
    X0, Y0 = max(0, int(x0 + ox - r)), max(0, int(y0 + oy - r))
    X1, Y1 = min(img.w, int(x1 + ox + r + 1)), min(img.h, int(y1 + oy + r + 1))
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


# --- Metal -----------------------------------------------------------------------------------------------------------
# One height field of round bars (polylines, their half width tapering along them, each a tube) and forged shapes (a
# signed distance, bevelled to a flat top, or with a ridge a roof of facets) and domes, the union taking the highest.
# Prims are bucketed on an 8-pixel grid. A tiled piece adds copies shifted a period either way, so its edges meet.

def bezier(p0, p1, p2, p3, n=24):
    pts = []
    for i in range(n + 1):
        t = i / n
        u = 1 - t
        pts.append((u * u * u * p0[0] + 3 * u * u * t * p1[0] + 3 * u * t * t * p2[0] + t * t * t * p3[0],
                    u * u * u * p0[1] + 3 * u * u * t * p1[1] + 3 * u * t * t * p2[1] + t * t * t * p3[1]))
    return pts


def circle_pts(cx, cy, r, n=None, a0=0.0, a1=360.0):
    n = n or max(24, int(abs(a1 - a0) / 360 * TAU * r / 1.5))
    return [(cx + r * math.cos(math.radians(a0 + (a1 - a0) * i / n)),
             cy + r * math.sin(math.radians(a0 + (a1 - a0) * i / n))) for i in range(n + 1)]


class Metal:
    CELL = 8

    def __init__(self):
        self.prims = []

    def _add(self, box, kind, data):
        self.prims.append((box, kind, data, 0.0, 0.0))

    def bar(self, pts, w0, w1=None, z=0.0, knob=0.0):
        """A round bar along pts, its half width w0 tapering to w1, its top z higher; knob: a ball at its end."""
        w1 = w0 if w1 is None else w1
        L = [0.0]
        for i in range(1, len(pts)):
            L.append(L[-1] + math.hypot(pts[i][0] - pts[i - 1][0], pts[i][1] - pts[i - 1][1]))
        tot = L[-1] or 1.0
        for i in range(1, len(pts)):
            ax, ay = pts[i - 1]
            bx, by = pts[i]
            wa, wb = lerp(w0, w1, L[i - 1] / tot), lerp(w0, w1, L[i] / tot)
            m = max(wa, wb) + 1.5
            self._add((min(ax, bx) - m, min(ay, by) - m, max(ax, bx) + m, max(ay, by) + m), 0,
                      (ax, ay, bx, by, wa, wb, z))
        if knob:
            self.dome(pts[-1][0], pts[-1][1], knob, z + knob * 0.2)

    def shape(self, sdf, box, bevel=1.5, top=1.5, z=0.0, ridge=0.0):
        """A forged shape: sdf(x, y), inside box, bevelled over bevel to a top; ridge raises it toward its middle."""
        x0, y0, x1, y1 = box
        self._add((x0 - 1.5, y0 - 1.5, x1 + 1.5, y1 + 1.5), 1, (sdf, bevel, top, z, ridge))

    def facets(self, pts, bevel=0.7, top=0.5, z=0.0, ridge=0.45):
        """A convex polygon forged as a crystal: a roof of flat facets, one per edge."""
        sdf, box = convex_sdf(pts)
        self.shape(sdf, box, bevel=bevel, top=top, z=z, ridge=ridge)

    def dome(self, cx, cy, r, z=0.0):
        self._add((cx - r - 1.5, cy - r - 1.5, cx + r + 1.5, cy + r + 1.5), 2, (cx, cy, r, z))

    def tile(self, px=None, py=None):
        """Copies of every prim a period either way (px across, py down)."""
        base = list(self.prims)
        shifts = []
        for sx in ((-px, 0.0, px) if px else (0.0,)):
            for sy in ((-py, 0.0, py) if py else (0.0,)):
                if sx or sy:
                    shifts.append((sx, sy))
        for box, kind, data, ox, oy in base:
            for sx, sy in shifts:
                self.prims.append(((box[0] + sx, box[1] + sy, box[2] + sx, box[3] + sy), kind, data, ox + sx, oy + sy))

    def build(self, w, h):
        C = self.CELL
        self.gx0, self.gy0 = -2, -2
        self.gw, self.gh = w // C + 5, h // C + 5
        self.grid = [[] for _ in range(self.gw * self.gh)]
        for p in self.prims:
            x0, y0, x1, y1 = p[0]
            i0, i1 = max(0, int(math.floor(x0 / C)) - self.gx0), min(self.gw - 1, int(math.floor(x1 / C)) - self.gx0)
            j0, j1 = max(0, int(math.floor(y0 / C)) - self.gy0), min(self.gh - 1, int(math.floor(y1 / C)) - self.gy0)
            for j in range(j0, j1 + 1):
                for i in range(i0, i1 + 1):
                    self.grid[j * self.gw + i].append(p)
        return self

    def field(self, x, y):
        """(signed distance to the metal, its height) at (x, y)."""
        C = self.CELL
        i, j = int(math.floor(x / C)) - self.gx0, int(math.floor(y / C)) - self.gy0
        if i < 0 or j < 0 or i >= self.gw or j >= self.gh:
            return 99.0, 0.0
        d, h = 99.0, 0.0
        for box, kind, data, ox, oy in self.grid[j * self.gw + i]:
            if x < box[0] or x > box[2] or y < box[1] or y > box[3]:
                continue
            X, Y = x - ox, y - oy
            if kind == 0:
                ax, ay, bx, by, wa, wb, z = data
                px, py, dx, dy = X - ax, Y - ay, bx - ax, by - ay
                ll = dx * dx + dy * dy
                t = clamp((px * dx + py * dy) / ll) if ll > 1e-9 else 0.0
                dist = math.hypot(px - dx * t, py - dy * t)
                w = wa + (wb - wa) * t
                dd = dist - w
                if dist < w:
                    hh = z + w * math.sqrt(1 - (dist / w) ** 2)
                    if hh > h:
                        h = hh
            elif kind == 1:
                sdf, bevel, top, z, ridge = data
                dd = sdf(X, Y)
                if dd < 0:
                    b = clamp(-dd / bevel)
                    hh = z + top * math.sqrt(1 - (1 - b) ** 2) + ridge * max(0.0, -dd - bevel)
                    if hh > h:
                        h = hh
            else:
                cx, cy, r, z = data
                dist = math.hypot(X - cx, Y - cy)
                dd = dist - r
                if dist < r:
                    hh = z + r * math.sqrt(1 - (dist / r) ** 2)
                    if hh > h:
                        h = hh
            if dd < d:
                d = dd
        return d, h

    def draw(self, img, material=None, shade=0.5, offset=(1.0, 1.5), blur=1.1, depth=1.0, spec=0.55, gloss=22,
             tone=None, gain=1.2, mapping=None):
        """Casts its shadow, then draws it shaded. mapping(x, y) -> (u, v) evaluates it elsewhere (a corner drawn for
        another corner): the height is read where it lands, so its light is still from the top left."""
        material = material or BRASS
        field = self.field
        if mapping is not None:
            def field(x, y, f=self.field):
                u, v = mapping(x, y)
                return f(u, v)

        if shade:
            shadow(img, (0, 0, img.w, img.h), lambda x, y: cover(field(x, y)[0]), offset, blur, shade)

        def fn(x, y):
            d, h = field(x, y)
            if d < -1.25:
                return 1.0, h, 0.0
            if d > 1.25:
                return 0.0, 0.0, 0.0
            n, hs = 0, 0.0
            for j in range(4):
                for i in range(4):
                    sd, sh = field(x + (i + 0.5) / 4 - 0.5, y + (j + 0.5) / 4 - 0.5)
                    if sd < 0:
                        n += 1
                        hs += sh
            return n / 16.0, hs / 16.0, 0.0

        relief(img, (0, 0, img.w, img.h), fn, material, depth=depth, gain=gain, spec=spec, gloss=gloss, tone=tone)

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

# --- Shapes ---------------------------------------------------------------------------------------------------------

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
        self.gw, self.gh = w // C + 1, h // C + 1
        self.grid = [[] for _ in range(self.gw * self.gh)]
        for s in self.segs:
            x0, x1 = min(s[0], s[2]) - m, max(s[0], s[2]) + m
            y0, y1 = min(s[1], s[3]) - m, max(s[1], s[3]) + m
            for j in range(max(0, int(y0 // C)), min(self.gh - 1, int(y1 // C)) + 1):
                for i in range(max(0, int(x0 // C)), min(self.gw - 1, int(x1 // C)) + 1):
                    self.grid[j * self.gw + i].append(s)
        return self

    def dist(self, x, y):
        C = self.CELL
        i, j = int(x // C), int(y // C)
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



def wrap_d(a, period):
    return ((a + period / 2) % period) - period / 2


def lighten_in(img, cx, cy, r, strength, col, cut=None):
    """A soft round light of col on what is already drawn (its alpha kept)."""
    R = r * 3.2 if cut is None else cut
    for y in range(max(0, int(cy - R)), min(img.h, int(cy + R) + 1)):
        for x in range(max(0, int(cx - R)), min(img.w, int(cx + R) + 1)):
            i = y * img.w + x
            if img.a[i] <= 0:
                continue
            d = math.hypot(x + 0.5 - cx, y + 0.5 - cy)
            g = strength * math.exp(-(d / r) ** 2)
            if cut is not None:
                g *= 1 - smoothstep(cut * 0.8, cut, d)
            if g > 0.003:
                img.lighten(i, col, g)


class Cells:
    """Jittered points on an n x n grid over a size x size tile, repeating: near(x, y) gives the distance to the
    nearest cell's edge (to the bisector with the next nearest), that cell's id and its point."""

    def __init__(self, seed, size, n, jitter=0.8):
        rng = random.Random(seed)
        self.size, self.n, self.c = size, n, size / n
        self.pts = [[((i + 0.5 + rng.uniform(-jitter, jitter) / 2) * self.c,
                      (j + 0.5 + rng.uniform(-jitter, jitter) / 2) * self.c) for i in range(n)] for j in range(n)]

    def near(self, x, y):
        n, c, size = self.n, self.c, self.size
        ci, cj = int(math.floor(x / c)), int(math.floor(y / c))
        cand = []
        for dj in (-1, 0, 1):
            for di in (-1, 0, 1):
                i, j = ci + di, cj + dj
                px, py = self.pts[j % n][i % n]
                px += math.floor(i / n) * size
                py += math.floor(j / n) * size
                cand.append(((px - x) ** 2 + (py - y) ** 2, px, py, (j % n) * n + i % n))
        cand.sort()
        d0, ax, ay, cid = cand[0]
        e = 99.0
        for d1, bx, by, _ in cand[1:]:
            ln = math.hypot(bx - ax, by - ay)
            if ln > 1e-9:
                e = min(e, (d1 - d0) / (2 * ln))
        return e, cid, (ax, ay)


# --- Checks ---------------------------------------------------------------------------------------------------------

def check_files():
    """Every file named in FILES and nothing else, each its size, 8-bit RGBA (colour type 6), sides powers of two."""
    ok = True
    have = sorted(os.listdir(OUT))
    if have != sorted(FILES):
        print("  files: expected %s, found %s  <-- FAILS" % (sorted(FILES), have))
        ok = False
    for name, (w, h) in sorted(FILES.items()):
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
    """A tiled file's last column (across) or row (down) must run on into its first no more sharply than its neighbours
    inside do: the largest channel step (0..255, any of RGBA) across the wrap against the largest inside, and the wrap's
    mean step against the worst pair of neighbours' inside (a crack or rib that happens to run along the wrap is not a
    seam: every noise and cell grid here repeats over the tile, so the wrap is a pair of neighbours like any other)."""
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
    in_mean = sum(s[1] for s in inside) / len(inside)
    in_worst = max(s[1] for s in inside)
    wrap_max, wrap_mean = step(lines[-1], lines[0])
    ok = wrap_max <= in_max and wrap_mean <= in_worst
    print("  seam %-14s %-6s wrap max %3d mean %6.2f | inside max %3d mean %5.2f, worst pair mean %6.2f%s" % (
        name, "across" if across else "down", wrap_max, wrap_mean, in_max, in_mean, in_worst,
        "" if ok else "  <-- FAILS"))
    return ok


def check_edges(name, open_sides=(), limit=10):
    """Nothing may reach an edge it should not: its outermost rows and columns all but clear (alpha out of 255)."""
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
    """A three-piece button's middle (x0 to x1) must be the same in every column, so it can stretch."""
    w, h, px = read_rgba(name)
    worst = 0
    for y in range(h):
        row = px[y * w + x0:y * w + x1 + 1]
        worst = max(worst, max(max(abs(p[c] - row[0][c]) for c in range(4)) for p in row))
    ok = worst == 0
    print("  middle %-16s columns %d..%d, max difference along a row %d%s" % (name, x0, x1, worst,
                                                                               "" if ok else "  <-- FAILS"))
    return ok


def stats(name):
    """Average colour over what is drawn (alpha weighted), luminance, and coverage (mean alpha)."""
    w, h, px = read_rgba(name)
    ta = sum(p[3] for p in px) or 1
    r = sum(p[0] * p[3] for p in px) / ta / 255
    g = sum(p[1] * p[3] for p in px) / ta / 255
    b = sum(p[2] * p[3] for p in px) / ta / 255
    return (r, g, b), 0.3 * r + 0.59 * g + 0.11 * b, ta / 255 / (w * h)


def preview(name, step_x=2, step_y=4):
    """The file's shape in the terminal: '*' bright and solid, '#' solid, '+' half, '.' faint, ' ' clear."""
    w, h, px = read_rgba(name)
    print("  --", name)
    for y in range(0, h, step_y):
        row = ""
        for x in range(0, w, step_x):
            p = px[y * w + x]
            a = p[3] / 255
            lum = (0.3 * p[0] + 0.59 * p[1] + 0.11 * p[2]) / 255
            row += "*" if a > 0.5 and lum > 0.45 else "#" if a > 0.5 else "+" if a > 0.25 else "." if a > 0.04 else " "
        print("  |" + row + "|")


# --- Materials ------------------------------------------------------------------------------------------------------
# Ramps from shadow to highlight (t 0..1), flat ground at about 0.55. Titan gold, dark bronze, violet-black obsidian and
# the five flights' gems (black as amethyst); the palette is this theme's, in the spirit of Valdrakken.

BODY_MEAN = (0.07, 0.05, 0.09)
GOLD = [(0.0, (0.1, 0.06, 0.02)), (0.3, (0.45, 0.31, 0.1)), (0.55, (0.84, 0.64, 0.3)), (0.8, (0.95, 0.79, 0.45)),
        (1.0, (1.0, 0.92, 0.66))]
BRONZE = [(0.0, (0.02, 0.014, 0.01)), (0.3, (0.08, 0.055, 0.035)), (0.55, (0.19, 0.13, 0.08)),
          (0.8, (0.38, 0.27, 0.16)), (1.0, (0.66, 0.53, 0.36))]
OBSIDIAN = [(0.0, (0.008, 0.004, 0.012)), (0.3, (0.03, 0.02, 0.045)), (0.55, (0.08, 0.055, 0.1)),
            (0.8, (0.2, 0.14, 0.26)), (1.0, (0.5, 0.42, 0.62))]
PLUM = [(0.0, (0.015, 0.008, 0.02)), (0.3, (0.05, 0.03, 0.065)), (0.55, (0.12, 0.07, 0.15)), (0.8, (0.26, 0.16, 0.31)),
        (1.0, (0.55, 0.42, 0.62))]
AMETHYST = [(0.0, (0.03, 0.01, 0.06)), (0.3, (0.13, 0.055, 0.26)), (0.55, (0.3, 0.15, 0.52)),
            (0.8, (0.58, 0.4, 0.86)), (1.0, (0.92, 0.84, 1.0))]
EMBER = [(0.0, (0.05, 0.008, 0.005)), (0.3, (0.19, 0.03, 0.02)), (0.55, (0.42, 0.07, 0.04)), (0.8, (0.7, 0.2, 0.1)),
         (1.0, (1.0, 0.58, 0.42))]
HORN = [(0.0, (0.02, 0.018, 0.016)), (0.3, (0.07, 0.062, 0.055)), (0.55, (0.17, 0.15, 0.125)),
        (0.8, (0.34, 0.3, 0.25)), (1.0, (0.62, 0.57, 0.5))]
SHELL = [(0.0, (0.01, 0.005, 0.02)), (0.3, (0.04, 0.022, 0.07)), (0.55, (0.1, 0.06, 0.16)), (0.8, (0.27, 0.17, 0.4)),
         (1.0, (0.64, 0.54, 0.82))]
BRASS = GOLD
SHADE = (0.01, 0.004, 0.014)
FLIGHTS = [(0.9, 0.2, 0.15), (0.95, 0.7, 0.3), (0.3, 0.85, 0.45), (0.25, 0.55, 1.0), (0.6, 0.35, 0.9)]


def gem(c):
    """A cut gem's ramp from its colour: deep in its shadow, near white where it catches the light."""
    return [(0.0, tuple(v * 0.06 for v in c)), (0.3, tuple(v * 0.26 for v in c)), (0.55, tuple(v * 0.6 for v in c)),
            (0.8, mix(c, (1, 1, 1), 0.2)), (1.0, mix(c, (1, 1, 1), 0.78))]


def prism(p):
    """The Pyre's swirl: a colour from the flights' cycle (red, bronze, green, blue, amethyst), p wrapping at 1."""
    p = (p % 1.0) * len(FLIGHTS)
    i = int(p)
    return mix(FLIGHTS[i], FLIGHTS[(i + 1) % len(FLIGHTS)], smoothstep(0.0, 1.0, p - i))


def norm3(x, y, z):
    ln = math.sqrt(x * x + y * y + z * z) or 1.0
    return x / ln, y / ln, z / ln


def dot_l(n):
    return n[0] * LIGHT[0] + n[1] * LIGHT[1] + n[2] * LIGHT[2]


def dot_h(n):
    return max(0.0, n[0] * HALF[0] + n[1] * HALF[1] + n[2] * HALF[2])


def lens_sdf(cx, cy, a, b, vertical=False):
    """A pointed almond (two circles' overlap), a across and b down from its middle (swapped when vertical)."""
    R = (a * a + b * b) / (2 * b)
    k = R - b

    def sdf(x, y):
        X, Y = (y - cy, x - cx) if vertical else (x - cx, y - cy)
        return max(math.hypot(X, Y - k) - R, math.hypot(X, Y + k) - R)

    return sdf


def poly(pts):
    xs, ys = [p[0] for p in pts], [p[1] for p in pts]
    return (lambda x, y: sd_poly(x, y, pts)), (min(xs), min(ys), max(xs), max(ys))


def mirror_x(pts, c):
    return [(2 * c - x, y) for x, y in reversed(pts)]


# --- Scales ---------------------------------------------------------------------------------------------------------
# Rows of scales pointing down, each row offset half a scale, each row's tips lying over the row below (so a scale shows
# its lower half between the tips above it). A scale: a rounded dome top `top` above its middle, `hw` wide either side,
# narrowing to a sharp tip `tip` below. visible(x, y) gives the scale on top there and how far it is to the nearest seam.

class Scales:
    def __init__(self, cw, rh, hw, top, tip, seed=0, ncol=64, nrow=64, ox=0.0):
        self.ox = ox
        self.cw, self.rh, self.hw, self.top, self.tip = cw, rh, hw, top, tip
        self.ncol, self.nrow = ncol, nrow
        rng = random.Random(seed)
        self.var = [rng.uniform(-1, 1) for _ in range(ncol * nrow)]
        self.f = min(hw, top) / hw

    def local(self, u, v):
        if v < 0:
            return (math.hypot(u / self.hw, v / self.top) - 1) * min(self.hw, self.top)
        t = v / self.tip
        if t >= 1:
            return math.hypot(u, v - self.tip)
        w = self.hw * math.sqrt(max(0.0, 1 - t * t)) * (1 - t) ** 0.4
        return (abs(u) - w) * self.f

    def variation(self, r, c):
        return self.var[(r % self.nrow) * self.ncol + c % self.ncol]

    def _row(self, x, y, r):
        off = (r & 1) * self.cw * 0.5
        v = y - r * self.rh
        c0 = int(math.floor((x - off - self.hw) / self.cw))
        c1 = int(math.ceil((x - off + self.hw) / self.cw))
        best = None
        for c in range(c0, c1 + 1):
            u = x - (off + c * self.cw)
            d = self.local(u, v)
            if best is None or d < best[0]:
                best = (d, c, u, v)
        return best

    def visible(self, x, y):
        """(row, column, u, v, its distance (negative inside), distance outside the scales lying over it) or None."""
        x += self.ox
        r0 = int(math.ceil((y - self.tip) / self.rh))
        r1 = int(math.floor((y + self.top) / self.rh))
        d_up = 99.0
        for r in range(r0, r1 + 1):
            b = self._row(x, y, r)
            if b is None:
                continue
            if b[0] < 0:
                return r, b[1], b[2], b[3], b[0], d_up
            d_up = min(d_up, b[0])
        return None

    def above(self, x, y, r):
        """Distance outside every scale in the rows over row r (negative: inside one)."""
        x += self.ox
        r0 = int(math.ceil((y - self.tip) / self.rh))
        d = 99.0
        for rr in range(r0, r):
            b = self._row(x, y, rr)
            if b is not None:
                d = min(d, b[0])
        return d

    def height(self, u, v):
        # A smooth dome over the part that shows (its lower two thirds), a narrow lip at its edge, a faint keel.
        s = max(0.0, -self.local(u, v))
        e = (u / self.hw) ** 2 + ((v - 0.3 * self.tip) / (0.85 * self.tip)) ** 2
        dome = math.sqrt(max(0.0, 1 - e)) if v > 0.3 * self.tip - 0.85 * self.tip else 0.0
        lip = 0.3 * (1 - math.exp(-s / (0.12 * self.hw)))
        keel = 0.05 * math.exp(-(u / (0.16 * self.hw)) ** 2) * smoothstep(-self.top, self.tip, v)
        return 0.8 * dome + lip + keel

    def grad(self, u, v):
        e = 0.5
        return ((self.height(u + e, v) - self.height(u - e, v)) / (2 * e),
                (self.height(u, v + e) - self.height(u, v - e)) / (2 * e))

    def seam(self, x, y):
        hit = self.visible(x, y)
        if hit is None:
            return 0.0
        return min(-hit[4], hit[5])


def body_lattice():
    # Shifted 8 across so no column of scale edges runs down the tile's wrap (the embers share it, so line up).
    return Scales(32.0, 256 / 12, 17.0, 20.0, 21.0, seed=7101, ncol=8, nrow=12, ox=8.0)


def scale_colour(L, x, y, material, amp, gain=1.3, sheen=0.05, var=0.06, base_n=None):
    """One sample of a scaled surface: the scale on top shaded from its own dome (amp its height in pixels), shadowed
    under the scales lying over it, a faint teal or violet sheen on its slopes. base_n: the surface's own normal."""
    hit = L.visible(x, y)
    if hit is None:
        return ramp(material, 0.05), None
    r, c, u, v, d, d_up = hit
    gu, gv = L.grad(u, v)
    bn = base_n or (0.0, 0.0, 1.0)
    n = norm3(bn[0] - gu * amp, bn[1] - gv * amp, bn[2])
    dif = dot_l(n)
    t = 0.55 + (dif - LIGHT[2]) * gain + var * L.variation(r, c)
    col = ramp(material, t)
    s = 0.3 * dot_h(n) ** 30
    col = (col[0] + s, col[1] + s * 0.92, col[2] + s)
    slope = clamp((1 - n[2]) * 3.0)
    tint = (0.1, 0.4, 0.42) if n[0] < 0 else (0.45, 0.2, 0.62)
    col = tuple(col[k] + sheen * slope * tint[k] for k in range(3))
    sh = L.above(x - 1.3, y - 1.9, r)
    k = 1 - 0.55 * (1 - smoothstep(-0.5, 2.5, sh)) - 0.25 * math.exp(-d_up / 1.5)
    return tuple(clamp(cc * max(0.0, k)) for cc in col), n


# --- Resting art ----------------------------------------------------------------------------------------------------

# The body, 256 x 256, opaque, tiled both ways: rows of violet-black obsidian scales, 8 across, 16 rows (offset every
# other), each lit from the top left from its own dome and keel, shadowed under the tips over it; rims barely shift teal
# or violet. Rescaled to average BODY_MEAN.

def body():
    s = 256
    L = body_lattice()
    base = [None] * (s * s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            if L.seam(X, Y) > 1.0:
                base[y * s + x] = scale_colour(L, X, Y, OBSIDIAN, 7.0)[0]
                continue
            acc = [0.0, 0.0, 0.0]
            for j in range(4):
                for i in range(4):
                    col = scale_colour(L, X + (i + 0.5) / 4 - 0.5, Y + (j + 0.5) / 4 - 0.5, OBSIDIAN, 7.0)[0]
                    for k in range(3):
                        acc[k] += col[k] / 16
            base[y * s + x] = tuple(acc)
    img = Image(s, s, (0.0, 0.0, 0.0, 1.0))
    chans = [img.r, img.g, img.b]
    n = s * s
    for c in range(3):
        k = BODY_MEAN[c] / (sum(b[c] for b in base) / n)
        # Rescaled to the mean, then its highlights and shades drawn 30% toward it (quieter at 1x, same mean).
        chans[c][:] = [BODY_MEAN[c] + 0.7 * (b[c] * k - BODY_MEAN[c]) for b in base]
    return img.save("body.png")


# The spine, 32 x 256, tiled down (down the bag's inner side): a dark bronze bar with a vertebra every 16, a sharp spike
# every 64 (at 32 + 64k, off the wrap) swept out to the left and down, its tip gilded. Transparent round it.
# spine_outer.png: the same ridge for the outer side, its spikes swept out to the right: its shapes mirrored, its height
# field shaded afresh, so it is still lit from the top left (BetterBags draws the outer side's span art unflipped).

def spine_art(right):
    w, h = 32, 256
    img = Image(w, h)

    def fx(x):
        # Mirrored, and 1.5 further in so the spikes' shadow (cast down and right) stays off the right edge.
        return w - 1.5 - x if right else x

    m = Metal()
    m.shape(lambda x, y: sd_box(x, y, fx(23), 128, 4.5, 200, 2.0), (3, -80, 29, 336), bevel=2.0, top=1.6)
    for k in range(-1, 18):
        c = 8 + 16 * k
        m.shape(lambda x, y, c=c: sd_box(x, y, fx(23), c, 5.8, 2.4, 1.6), (1, c - 4, 31, c + 4), bevel=1.2, top=1.0,
                z=1.0)
    spikes = []
    for k in range(-1, 5):
        y0 = 32 + 64 * k
        pts = bezier((21, y0 - 15), (12, y0 - 13), (5, y0 - 4), (1.6, y0 + 12), 20)
        pts += bezier((1.6, y0 + 12), (6.5, y0 + 4), (12, y0 + 6), (21, y0 + 11), 20)[1:]
        pts = [(fx(x), y) for x, y in pts]
        sdf, box = poly(pts)
        spikes.append((sdf, box))
        m.shape(sdf, box, bevel=1.2, top=0.8, z=0.6, ridge=0.35)
    m.build(w, h)
    m.draw(img, BRONZE, shade=0.5, offset=(1.0, 1.4), blur=1.0, spec=0.45, gloss=22, tone=lambda x, y: -0.1)
    g = Metal()
    for sdf, box in spikes:
        if right:
            g.shape(lambda x, y, sdf=sdf: max(sdf(x, y), w - 9.5 - x), box, bevel=1.0, top=0.8, z=1.0, ridge=0.35)
        else:
            g.shape(lambda x, y, sdf=sdf: max(sdf(x, y), x - 8.0), box, bevel=1.0, top=0.8, z=1.0, ridge=0.35)
    g.build(w, h)
    g.draw(img, GOLD, shade=0.3, offset=(0.5, 0.8), blur=0.6, spec=0.6, gloss=24)
    return img


def spine():
    spine_art(False).save("spine.png")
    return spine_art(True).save("spine_outer.png")


# The crown, 128 x 32, tiled across (along the top): a titan-gold band 10 tall at the top, sharp faceted points hanging
# from it (a long one every 32, a short one between), a violet gem set in the band over each long point.

def crown():
    w, h = 128, 32
    img = Image(w, h)
    m = Metal()
    m.shape(lambda x, y: sd_box(x, y, 64, 3, 90, 7, 1.0), (-30, -6, 158, 11), bevel=1.6, top=1.4)
    for k in range(-1, 5):
        c = 16 + 32 * k
        m.facets([(c - 7.5, 9.0), (c, 5.0), (c + 7.5, 9.0), (c, 29.0)], bevel=0.8, top=0.8, z=0.4, ridge=0.4)
        c2 = c + 16
        m.facets([(c2 - 4.5, 9.0), (c2, 6.5), (c2 + 4.5, 9.0), (c2, 19.0)], bevel=0.7, top=0.7, z=0.4, ridge=0.4)
    m.tile(128)
    m.build(w, h)
    m.draw(img, GOLD, shade=0.55, offset=(0.8, 1.4), blur=0.9, spec=0.6, gloss=24)
    # An engraved line along the band's foot.
    for y in range(h):
        for x in range(w):
            i = y * w + x
            if img.a[i] > 0.5 and y < 10:
                img.darken(i, 0.35 * cover(abs(y + 0.5 - 8.0) - 0.45, 0.6))
    g = Metal()
    for k in range(-1, 5):
        c = 16 + 32 * k
        g.facets([(c - 3.6, 4.6), (c, 1.2), (c + 3.6, 4.6), (c, 8.0)], bevel=0.6, top=0.6, z=1.6, ridge=0.5)
    g.tile(128)
    g.build(w, h)
    g.draw(img, AMETHYST, shade=0.45, offset=(0.5, 0.8), blur=0.6, spec=0.85, gloss=30)
    return img.save("crown.png")


# The trim, 128 x 16, tiled across (along the bottom): a dark bronze band between two gold rails, five angular gold
# settings each holding a flight's gem in order (red, blue, green, bronze, amethyst), gold beads between them.

def trim():
    w, h = 128, 16
    img = Image(w, h)
    m = Metal()
    m.shape(lambda x, y: sd_box(x, y, 64, 8, 80, 6.6, 0.5), (-20, 1, 148, 15), bevel=1.4, top=1.0)
    m.tile(128)
    m.build(w, h)
    m.draw(img, BRONZE, shade=0, spec=0.35, gloss=20)
    g = Metal()
    g.bar([(-20, 2.0), (148, 2.0)], 1.3, 1.3, 0.2)
    g.bar([(-20, 14.0), (148, 14.0)], 1.3, 1.3, 0.2)
    sp = 128 / 5
    for k in range(-1, 6):
        c = sp / 2 + sp * k
        g.facets([(c - 6.6, 8), (c, 1.6), (c + 6.6, 8), (c, 14.4)], bevel=0.8, top=0.9, z=0.6, ridge=0.25)
        g.dome(c + sp / 2, 8, 1.5, 0.3)
    g.tile(128)
    g.build(w, h)
    g.draw(img, GOLD, shade=0.5, offset=(0.6, 0.9), blur=0.6, spec=0.6, gloss=24)
    order = [FLIGHTS[0], FLIGHTS[3], FLIGHTS[2], FLIGHTS[1], FLIGHTS[4]]
    for k, col in enumerate(order):
        jm = Metal()
        for shift in (-128, 0, 128):
            c = sp / 2 + sp * k + shift
            jm.facets([(c - 4.0, 8), (c, 4.0), (c + 4.0, 8), (c, 12.0)], bevel=0.6, top=0.5, z=1.6, ridge=0.55)
        jm.build(w, h)
        jm.draw(img, gem(col), shade=0.4, offset=(0.4, 0.6), blur=0.5, spec=0.9, gloss=30)
    return img.save("trim.png")


# The emblem, 128 x 128: a dragon's eye in an angular gold setting. A faceted obsidian diamond behind; gold blades flaring
# from its sides like wings, a point above and below, two amethysts; the eye an almond (half 32 x 16.5) ringed in gold.
# crest_lid: the eye closed, its lid of fine dark scales, a gold seam where it shuts. crest_eye: the same canvas with
# only the open eye (an amber iris, a slit pupil, a catchlight to the top left), every pixel the lid shows, opaque, as
# it looks with the ring over it, so drawn over crest_lid it shows the open eye and drawn alone covers the lid.

CREST_C = (64.0, 64.0)


def crest_setting():
    cx, cy = CREST_C
    plate = Metal()
    plate.facets([(cx, 15), (cx + 46, cy), (cx, 113), (cx - 46, cy)], bevel=1.2, top=1.0, ridge=0.18)
    plate.build(128, 128)
    blades = Metal()
    left = [[(28, 56), (5, 24), (31, 48)], [(22, 61), (3, 64), (22, 67)], [(28, 72), (7, 102), (31, 80)]]
    for pts in left:
        for p in (pts, mirror_x(pts, cx)):
            sdf, box = poly(p)
            blades.shape(sdf, box, bevel=0.9, top=0.8, ridge=0.35)
    for p in ([(cx - 6, 22), (cx, 3), (cx + 6, 22), (cx, 26)], [(cx - 6, 106), (cx, 125), (cx + 6, 106), (cx, 102)]):
        blades.facets(p, bevel=0.9, top=0.8, ridge=0.4, z=0.6)
    blades.build(128, 128)
    gems = Metal()
    for gy in (34.0, 94.0):
        gems.facets([(cx - 4.2, gy), (cx, gy - 5.2), (cx + 4.2, gy), (cx, gy + 5.2)], bevel=0.6, top=0.6, z=1.6,
                    ridge=0.5)
    gems.build(128, 128)
    ring = Metal()
    outer, inner = lens_sdf(cx, cy, 40, 23), lens_sdf(cx, cy, 32, 16.5)
    ring.shape(lambda x, y: max(outer(x, y), -inner(x, y)), (20, 38, 108, 90), bevel=1.8, top=1.6, z=0.8, ridge=0.12)
    ring.build(128, 128)
    return plate, blades, gems, ring


def crest_lid_fill(img):
    """The closed lid: fine dark scales on a dome filling the almond (and a little under the ring)."""
    cx, cy = CREST_C
    area = lens_sdf(cx, cy, 33.5, 18)
    L = Scales(7.0, 4.4, 3.75, 4.2, 4.8, seed=7301)
    for y in range(40, 88):
        for x in range(26, 102):
            X, Y = x + 0.5, y + 0.5
            d = area(X, Y)
            if d > 1.0:
                continue
            depth = clamp(-d / 16)
            # The lid's dome: its normal leans out from its middle.
            bn = norm3((X - cx) / 60, (Y - cy - 2) / 26, 1.0)
            col, _ = scale_colour(L, X, Y - (1 - depth) * 2, PLUM, 1.4, gain=1.4, sheen=0.06, base_n=bn)
            img.over(y * 128 + x, col, cover(d, 0.8))
    seam = Metal()
    seam.bar(bezier((31.5, 63.0), (52, 71.0), (76, 71.0), (96.5, 63.0), 30), 1.0, 1.0, 1.2)
    seam.build(128, 128)
    seam.draw(img, GOLD, shade=0.6, offset=(0.6, 1.2), blur=0.8, spec=0.6, gloss=24)


def crest_eye_fill(img):
    """The open eye: an amber-gold iris filling the almond, fibres round its pupil, a slit pupil, a dark limbal edge, the
    upper lid's shadow, a cornea's gloss and a catchlight to the top left."""
    cx, cy = CREST_C
    area = lens_sdf(cx, cy, 33.5, 18)
    pupil = lens_sdf(cx + 1, cy, 4.8, 15.5, vertical=True)
    fib = Noise(7401, 32, 4)
    for y in range(40, 88):
        for x in range(26, 102):
            X, Y = x + 0.5, y + 0.5
            d = area(X, Y)
            if d > 1.0:
                continue
            dx, dy = X - cx - 1, Y - cy
            r = math.hypot(dx * 0.9, dy)
            a = math.atan2(dy, dx)
            rn = clamp(r / 30)
            col = ramp([(0.0, (1.0, 0.9, 0.45)), (0.35, (0.98, 0.7, 0.2)), (0.7, (0.85, 0.42, 0.06)),
                        (1.0, (0.45, 0.14, 0.02))], rn)
            f = fib.fbm(a / TAU * 32, r / 6, 2)
            col = tuple(c * (0.9 + 0.22 * f) for c in col)
            # A cornea: lit to the top left, dimmer to the bottom right.
            bn = norm3(dx / 70, dy / 40, 1.0)
            col = tuple(c * (0.78 + 0.5 * (dot_l(bn) - LIGHT[2] + 0.4)) for c in col)
            # The limbal ring and the socket's depth at its edge, the upper lid's shadow.
            col = tuple(c * (1 - 0.6 * math.exp(-max(0.0, -d) / 2.6)) for c in col)
            col = tuple(c * (1 - 0.35 * smoothstep(cy - 4, cy - 17, Y)) for c in col)
            pd = pupil(X, Y)
            col = mix(col, (1.0, 0.82, 0.4), 0.35 * math.exp(-max(0.0, pd) / 2.5))
            col = mix(col, (0.02, 0.008, 0.015), cover(pd, 1.1))
            img.over(y * 128 + x, tuple(clamp(c) for c in col), cover(d, 0.8))
    glow_at(img, 54.0, 57.0, 3.0, 0.95, (1.0, 1.0, 0.95), cut=5.5)
    glow_at(img, 52.0, 56.0, 1.2, 0.8, (1.0, 1.0, 1.0), cut=2.4)
    glow_at(img, 75.5, 71.0, 1.1, 0.45, (1.0, 0.95, 0.85), cut=2.4)


def crest_draw(fill):
    img = Image(128, 128)
    plate, blades, gems, ring = crest_setting()
    plate.draw(img, OBSIDIAN, shade=0.5, offset=(1.2, 1.8), blur=1.2, spec=0.7, gloss=30, gain=1.5)
    blades.draw(img, GOLD, shade=0.5, offset=(1.0, 1.4), blur=1.0, spec=0.6, gloss=24)
    gems.draw(img, AMETHYST, shade=0.45, offset=(0.6, 0.9), blur=0.7, spec=0.9, gloss=30)
    fill(img)
    ring.draw(img, GOLD, shade=0.6, offset=(1.0, 1.5), blur=1.0, spec=0.6, gloss=24)
    return img, ring


def crest():
    lid, _ = crest_draw(crest_lid_fill)
    lid.save("crest_lid.png")
    eye, ring = crest_draw(crest_eye_fill)
    cx, cy = CREST_C
    area = lens_sdf(cx, cy, 33.5, 18)
    out = Image(128, 128)
    for y in range(128):
        for x in range(128):
            X, Y = x + 0.5, y + 0.5
            if area(X, Y) > 1.0 or ring.field(X, Y)[0] < -1.25:
                continue
            i = y * 128 + x
            out.r[i], out.g[i], out.b[i], out.a[i] = eye.r[i], eye.g[i], eye.b[i], eye.a[i]
    return out.save("crest_eye.png")


def glow():
    s = 128
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - 64, y + 0.5 - 64)
            img.a[y * s + x] = math.exp(-(d / 26.0) ** 2) * (1 - smoothstep(52.0, 62.0, d))
    return img.save("glow.png")


# --- Eggs -----------------------------------------------------------------------------------------------------------
# An egg: t = (y - cy) / HH from -1 (top) to 1, its half width a = HW (1 + k t) sqrt(1 - t^2), narrower at the top. Its
# shell is scales laid on its surface (longitude and latitude, so they crowd toward its outline), shaded from the egg's
# own normal tipped by each scale's dome, gold bands of angular runes round it, a faint prismatic sheen where it is lit.

GLYPHS = [
    [[(0, -1), (0.7, 0), (0, 1), (-0.7, 0), (0, -1)]],
    [[(-0.7, -0.8), (0, 0.2), (0.7, -0.8)], [(0, 0.2), (0, 1)]],
    [[(0, -1), (0, 1)], [(0, -0.3), (0.6, -0.85)], [(0, 0.35), (-0.6, 0.85)]],
    [[(-0.7, 0.8), (0, -0.8), (0.7, 0.8), (-0.7, 0.8)]],
    [[(-0.6, -0.9), (0.6, 0.9)], [(0.6, -0.9), (-0.6, 0.9)]],
    [[(-0.6, -1), (0.6, -1)], [(0, -1), (0, 1)], [(-0.6, 0.4), (0, 1), (0.6, 0.4)]],
]


def glyph_dist(kind, gx, gy):
    d = 99.0
    for line in GLYPHS[kind]:
        for i in range(1, len(line)):
            d = min(d, sd_segment(gx, gy, line[i - 1][0], line[i - 1][1], line[i][0], line[i][1]))
    return d


class Egg:
    def __init__(self, cx, cy, width, HH, k, lattice, bands, band_hw, amp, sheen, seed):
        self.cx, self.cy, self.HH, self.k = cx, cy, HH, k
        peak = max(math.sqrt(1 - t * t) * (1 + k * t) for t in [i / 1000 - 1 for i in range(2001)])
        self.HW = width / 2 / peak
        self.L, self.bands, self.hb, self.amp, self.sheen = lattice, bands, band_hw, amp, sheen
        rng = random.Random(seed)
        self.kinds = [rng.randrange(len(GLYPHS)) for _ in range(400)]
        self.tone = Noise(seed + 1, 8, 8)

    def q(self, x, y):
        t = (y - self.cy) / self.HH
        a = self.HW * (1 + self.k * t)
        return ((x - self.cx) / a) ** 2 + t * t

    def inside(self, x, y, inset=0.0):
        """Whether (x, y) is inside the egg, inset pixels in from its outline (roughly)."""
        return math.sqrt(self.q(x, y)) < 1 - inset / self.HH * 1.4

    def coverage(self, x, y):
        sq = math.sqrt(self.q(x, y))
        if sq < 1 - 2.5 / self.HW:
            return 1.0
        if sq > 1 + 2.5 / self.HW:
            return 0.0
        n = 0
        for j in range(4):
            for i in range(4):
                if self.q(x + (i + 0.5) / 4 - 0.5, y + (j + 0.5) / 4 - 0.5) < 1:
                    n += 1
        return n / 16.0

    def colour(self, x, y):
        cx, cy, HH = self.cx, self.cy, self.HH
        t = clamp((y - cy) / HH, -0.999, 0.999)
        a = self.HW * (1 + self.k * t)
        u = (x - cx) / a
        q = u * u + t * t
        if q > 0.998:
            sc = math.sqrt(0.998 / q)
            u, t, q = u * sc, t * sc, 0.998
        nz = math.sqrt(1 - q)
        n = norm3(u, t * a / HH, nz)
        lon = math.asin(clamp(u / math.sqrt(max(1e-6, 1 - t * t)), -1, 1))
        lat = math.asin(t)
        sx, sy = lon * self.HW * 0.95, lat * HH * 0.8
        col, n2 = scale_colour(self.L, sx, sy, SHELL, self.amp, gain=1.45, sheen=0.05, base_n=n)
        n2 = n2 or n
        col = tuple(c * (1 + 0.08 * self.tone.fbm(sx / 24 + 64, sy / 24 + 64, 2)) for c in col)
        # The egg's own gloss, broad, and the Pyre's sheen where the light falls on it.
        s = 0.22 * dot_h(n) ** 10
        lit = clamp((dot_l(n) - 0.55) * 2.4)
        p = prism(0.9 * lon / math.pi + 0.6 * lat / math.pi + 0.08 * self.tone.fbm(sx / 16, sy / 16, 2) + 0.5)
        col = tuple(clamp(col[c] + s * (0.95, 0.9, 1.0)[c] + self.sheen * lit * p[c]) for c in range(3))
        # The gold bands: each a ring of latitude seen a little from above (curving down at its middle).
        for bi, (t0, bow) in enumerate(self.bands):
            tb = t0 + bow * math.sqrt(max(0.0, 1 - u * u / max(1e-6, 1 - t0 * t0)))
            db = (t - tb) * HH
            hb = self.hb
            if abs(db) > hb + 1.2:
                continue
            e = clamp(db / hb, -0.98, 0.98)
            slope = e / math.sqrt(1 - e * e)
            nb = norm3(n[0], n[1] + 0.55 * slope * 0.6, n[2])
            tt = 0.55 + (dot_l(nb) - LIGHT[2]) * 1.35
            gc = ramp(GOLD, tt)
            sp = 0.5 * dot_h(nb) ** 24
            gc = (min(1, gc[0] + sp), min(1, gc[1] + sp * 0.95), min(1, gc[2] + sp * 0.8))
            # Engraved runes along it, and a groove inside each edge.
            cosl = math.cos(lon)
            if cosl > 0.22 and hb >= 2.5:
                cell = 2.3 * hb / (self.HW * 0.95)
                idx = int(math.floor(lon / cell + 0.5))
                gx = (lon - idx * cell) / (cell * 0.5) * 1.25
                gy = db / (hb * 0.6)
                gd = glyph_dist(self.kinds[(idx + 37 * bi) % 400], gx, gy) * hb * 0.6 * min(1.0, cosl * 1.4)
                gc = tuple(c * (1 - 0.6 * cover(gd - 0.42, 0.55)) for c in gc)
            gc = tuple(c * (1 - 0.45 * cover(abs(abs(db) - (hb - 0.8)) - 0.3, 0.5)) for c in gc)
            col = mix(col, gc, cover(abs(db) - hb, 0.7))
        return col

    def draw(self, img, clip=None):
        y0, y1 = int(self.cy - self.HH - 2), int(self.cy + self.HH + 3)
        x0, x1 = int(self.cx - self.HW * 1.3 - 2), int(self.cx + self.HW * 1.3 + 3)
        for y in range(max(0, y0), min(img.h, y1)):
            for x in range(max(0, x0), min(img.w, x1)):
                X, Y = x + 0.5, y + 0.5
                c = self.coverage(X, Y)
                if c <= 0 or (clip and not clip(X, Y)):
                    continue
                img.over(y * img.w + x, self.colour(X, Y), c)


def big_egg():
    return Egg(128.0, 128.0, 186.0, 124.0, 0.16, Scales(14.0, 9.0, 7.5, 8.5, 9.5, seed=7501),
               [(-0.5, 0.035), (0.02, 0.045), (0.5, 0.04)], 3.6, 2.2, 0.16, 7502)


def nest_egg():
    return Egg(64.0, 49.0, 52.0, 34.0, 0.16, Scales(6.0, 3.8, 3.2, 3.6, 4.2, seed=7601), [(-0.12, 0.04)], 2.2, 1.0,
               0.14, 7602)


def egg():
    img = Image(256, 256)
    big_egg().draw(img)
    return img.save("egg.png")


def crack_walk(rng, x, y, heading, length, inside, step=(4.0, 8.0), jitter=0.7, centre=None):
    """A jagged crack: steps of a few pixels, each turned at random about its heading. At the outline it bends back in
    toward centre (if given) and runs along it, else stops."""
    pts = [(x, y)]
    h, run = heading, 0.0
    while run < length:
        s = rng.uniform(*step)
        h = heading + 0.45 * (h - heading) + rng.uniform(-jitter, jitter)
        nx, ny = x + s * math.cos(h), y + s * math.sin(h)
        tries = 0
        while not inside(nx, ny) and centre and tries < 6:
            to = math.atan2(centre[1] - y, centre[0] - x)
            turn = wrap_d(to - heading, TAU)
            heading += 0.35 * (1 if turn > 0 else -1)
            h = heading
            nx, ny = x + s * math.cos(h), y + s * math.sin(h)
            tries += 1
        if not inside(nx, ny):
            break
        x, y = nx, ny
        pts.append((x, y))
        run += s
    return pts


def glow_lines(img, lines, ox, clipf, core=0.8, halo=3.2, halo_a=0.5, x_range=None):
    """White: each line a bright core (alpha 1) in a soft halo, times clipf(x, y) (0..1)."""
    w = x_range or img.w
    for y in range(img.h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            d = lines.dist(X, Y)
            if d > halo * 3:
                continue
            a = cover(d - core, 0.7)
            a = clamp(a + halo_a * math.exp(-(d / halo) ** 2) * (1 - a))
            a *= clipf(X, Y)
            if a > 0:
                i = y * img.w + x + ox
                img.a[i] = max(img.a[i], a)


# The cracks, 1024 x 256: four frames over egg.png's egg. 1: one jagged crack across its upper middle. 2: branches from
# it. 3: cracks spreading round the egg. 4: cracks splitting it into pieces (down its sides and a belt round it).

def cracks():
    E = big_egg()
    rng = random.Random(7701)

    def inside(x, y):
        return E.inside(x, y, 9.0)

    frames = [[], [], [], []]
    C = (128.0, 128.0)

    def walk(p, hd, ln, **kw):
        kw.setdefault("jitter", 0.6)
        return crack_walk(rng, p[0], p[1], hd, ln, inside, centre=C, **kw)

    # 1: one crack across the upper middle.
    fwd = walk((118, 70), 0.1, 46)
    back = walk((118, 70), math.pi + 0.2, 26)
    main = list(reversed(back)) + fwd[1:]
    frames[0].append(main)
    # 2: branches off it, up and down.
    ends2 = []
    n = len(main)
    for idx, hd, ln in ((1, -2.1, 24), (n // 3, 1.75, 30), (n // 2, -1.2, 22), (2 * n // 3, 1.2, 34),
                        (n - 1, -0.6, 22)):
        b = walk(main[idx], hd, ln, step=(3.5, 6.5), jitter=0.55)
        frames[1].append(b)
        ends2.append((b[-1], hd))
    # 3: spreading round the egg: on from the main crack's ends and the lower branches, with twigs.
    ends3 = []
    for p, hd, ln in ((main[0], math.pi + 0.45, 60), (main[-1], 0.4, 60), (ends2[1][0], 1.95, 54),
                      (ends2[3][0], 1.05, 56), (ends2[0][0], -2.6, 30), (ends2[4][0], -0.3, 34)):
        b = walk(p, hd, ln)
        frames[2].append(b)
        ends3.append((b[-1], hd))
        mid = b[len(b) // 2]
        frames[2].append(walk(mid, hd + rng.choice((-1.0, 1.0)), 16, step=(3, 6)))
    # 4: splitting it: cracks down its sides and middle, and a belt round its lower half joining them.
    for p, hd in ends3[:4]:
        frames[3].append(walk(p, 1.57 + (0.25 if p[0] < 128 else -0.25), 120, jitter=0.5))
    frames[3].append(walk((60, 166), 0.02, 150, jitter=0.45))
    frames[3].append(walk((126, 150), 1.5, 70, jitter=0.55))
    frames[3].append(walk(ends3[4][0], -1.4, 40))
    frames[3].append(walk(ends3[5][0], -1.9, 40))
    img = white(1024, 256)
    for k in range(4):
        lines = Lines(margin=11)
        for pts in frames[k]:
            lines.add(pts)
        lines.build(256, 256)
        glow_lines(img, lines, 256 * k, lambda x, y: clamp(E.coverage(x, y) * smoothstep(0.0, 0.03, 1 - math.sqrt(E.q(x, y)))),
                   x_range=256)
    return img.save("cracks.png")


# The nest, 128 x 128: the small egg in an angular brazier: a bowl of obsidian facets with gold lines between them, a
# gold rim, two gold claws rising round the egg, a stem and a gold foot. nest_cracks (white): its egg's glowing cracks.

NEST_RIM = 72.0


def nest():
    img = Image(128, 128)
    E = nest_egg()
    claws = Metal()
    claws.bar(bezier((24, 74), (13, 58), (18, 38), (32, 26), 20), 4.4, 0.4)
    claws.bar(bezier((104, 74), (115, 58), (110, 38), (96, 26), 20), 4.4, 0.4)
    claws.build(128, 128)
    claws.draw(img, GOLD, shade=0.45, offset=(1.0, 1.4), blur=0.9, spec=0.6, gloss=24)
    E.draw(img)
    bowl = Metal()
    top = [(12 + 104 * i / 4, NEST_RIM) for i in range(5)]
    bot = [(32 + 64 * i / 4, 100.0) for i in range(5)]
    for i in range(4):
        bowl.facets([top[i], top[i + 1], bot[i + 1], bot[i]], bevel=1.0, top=0.8, ridge=0.22)
    bowl.facets([(46, 100), (82, 100), (74, 110), (54, 110)], bevel=1.0, top=0.8, ridge=0.2)
    bowl.build(128, 128)
    bowl.draw(img, OBSIDIAN, shade=0.55, offset=(1.2, 1.8), blur=1.2, spec=0.7, gloss=30, gain=1.5)
    g = Metal()
    g.bar([(10, NEST_RIM), (118, NEST_RIM)], 2.4, 2.4, 0.5)
    for i in range(1, 4):
        g.bar([top[i], bot[i]], 1.0, 1.0, 0.3)
    g.bar([(32, 100), (96, 100)], 1.3, 1.3, 0.3)
    g.facets([(40, 110), (88, 110), (93, 118), (35, 118)], bevel=1.0, top=1.0, ridge=0.15)
    for x in (10.0, 118.0):
        g.facets([(x - 3.4, NEST_RIM), (x, NEST_RIM - 4.5), (x + 3.4, NEST_RIM), (x, NEST_RIM + 4.5)], bevel=0.7,
                 top=0.7, z=1.0, ridge=0.4)
    g.build(128, 128)
    g.draw(img, GOLD, shade=0.5, offset=(0.8, 1.2), blur=0.8, spec=0.6, gloss=24)
    gm = Metal()
    gm.facets([(64 - 3.6, 104.5), (64, 101.5), (64 + 3.6, 104.5), (64, 107.5)], bevel=0.6, top=0.6, z=1.2, ridge=0.5)
    gm.build(128, 128)
    gm.draw(img, AMETHYST, shade=0.4, offset=(0.5, 0.8), blur=0.6, spec=0.9, gloss=30)
    img.save("nest.png")

    rng = random.Random(7801)

    def inside(x, y):
        return E.inside(x, y, 4.0) and y < NEST_RIM - 5

    lines = Lines(margin=9)
    main = list(reversed(crack_walk(rng, 62, 44, math.pi + 0.2, 16, inside, step=(2.5, 4.5), jitter=0.7)))
    main += crack_walk(rng, 62, 44, 0.15, 18, inside, step=(2.5, 4.5), jitter=0.7)[1:]
    lines.add(main)
    for idx, hd, ln in ((1, -1.9, 12), (len(main) // 2, 1.4, 16), (len(main) - 2, -0.9, 12), (len(main) - 1, 1.0, 14)):
        p = main[min(idx, len(main) - 1)]
        lines.add(crack_walk(rng, p[0], p[1], hd, ln, inside, step=(2.0, 4.0), jitter=0.6))
    lines.build(128, 128)
    cr = white(128, 128)
    glow_lines(cr, lines, 0, lambda x, y: E.coverage(x, y) * (1 - smoothstep(NEST_RIM - 4, NEST_RIM - 1, y)),
               core=0.55, halo=2.4, halo_a=0.5)
    return cr.save("nest_cracks.png")


# The horn, 128 x 128: a dark ridged horn growing from the top left corner and curving down to the right to a sharp
# tip, ringed with growth ridges closer together toward the tip, a gold signet ring round it set with an amethyst.

class Curve:
    def __init__(self, pts):
        self.pts = pts
        self.cum = [0.0]
        for i in range(1, len(pts)):
            self.cum.append(self.cum[-1] + math.hypot(pts[i][0] - pts[i - 1][0], pts[i][1] - pts[i - 1][1]))
        self.L = self.cum[-1]

    def near(self, x, y):
        best, bs = 1e9, 0.0
        p = self.pts
        for i in range(1, len(p)):
            ax, ay = p[i - 1]
            dx, dy = p[i][0] - ax, p[i][1] - ay
            ll = dx * dx + dy * dy
            t = clamp(((x - ax) * dx + (y - ay) * dy) / ll) if ll > 1e-9 else 0.0
            e = math.hypot(x - ax - dx * t, y - ay - dy * t)
            if e < best:
                best, bs = e, self.cum[i - 1] + (self.cum[i] - self.cum[i - 1]) * t
        return best, bs

    def at(self, s):
        for i in range(1, len(self.pts)):
            if self.cum[i] >= s:
                f = (s - self.cum[i - 1]) / max(1e-9, self.cum[i] - self.cum[i - 1])
                return lerp(self.pts[i - 1][0], self.pts[i][0], f), lerp(self.pts[i - 1][1], self.pts[i][1], f)
        return self.pts[-1]


def horn():
    s = 128
    img = Image(s, s)
    C = Curve(bezier((-6, 15), (48, 13), (104, 46), (88, 119), 70))
    L = C.L

    def width(sv):
        return 0.5 + 17.0 * (1 - clamp(sv / L)) ** 1.1

    steps = 400
    phase = [0.0]
    for i in range(1, steps + 1):
        sv = L * i / steps
        phase.append(phase[-1] + (L / steps) / (2.4 + 0.5 * width(sv)))

    def ph(sv):
        f = clamp(sv / L) * steps
        i = min(steps - 1, int(f))
        return lerp(phase[i], phase[i + 1], f - i)

    streak = Noise(7901, 32, 8)
    cache = {}

    def sample(x, y):
        key = (x, y)
        if key not in cache:
            cache[key] = C.near(x, y)
        return cache[key]

    def fn(x, y):
        d, sv = sample(x, y)
        w = width(sv)
        if d - w > 1.3:
            return 0.0, 0.0, 0.0
        if d - w < -1.3:
            cv = 1.0
        else:
            n = 0
            for j in range(4):
                for i in range(4):
                    dd, ss = C.near(x + (i + 0.5) / 4 - 0.5, y + (j + 0.5) / 4 - 0.5)
                    if dd < width(ss):
                        n += 1
            cv = n / 16.0
        dc = min(d, w * 0.999)
        hh = w * math.sqrt(1 - (dc / w) ** 2)
        groove = (0.5 - 0.5 * math.cos(TAU * ph(sv))) ** 8
        hh -= 0.1 * w * groove
        return cv, hh, 0.45 * groove

    def tone(x, y):
        d, sv = sample(x, y)
        return 0.05 * streak.fbm(sv / 6, d / 2 + 32, 2) + 0.1 * clamp(sv / L) - 0.06

    shadow(img, (0, 0, s, s), lambda x, y: cover(C.near(x, y)[0] - width(C.near(x, y)[1])), (1.4, 2.0), 1.4, 0.45)
    relief(img, (0, 0, s, s), fn, HORN, depth=1.0, gain=1.3, spec=0.35, gloss=18, cavity=0.6, tone=tone)
    # The signet ring: a gold band 11 wide round the thickest part of the horn wholly in view, an inscription groove
    # round its middle (broken into short strokes), its own top-left highlight.
    sr = next(sv for sv in [L * i / 400 for i in range(400)]
              if C.at(sv)[0] - width(sv) > 4.0 and C.at(sv)[1] - width(sv) > 3.0) + 6.0
    R = width(sr) + 2.2
    HB = 5.5

    def ring_fn(x, y):
        def inside(px, py):
            d, sv = C.near(px, py)
            return abs(sv - sr) < HB and d < R
        d, sv = sample(x, y)
        if abs(sv - sr) > HB + 1.5 or d > R + 1.5:
            return 0.0, 0.0, 0.0
        n = 0
        for j in range(4):
            for i in range(4):
                if inside(x + (i + 0.5) / 4 - 0.5, y + (j + 0.5) / 4 - 0.5):
                    n += 1
        e = clamp(abs(sv - sr) / HB, 0, 0.999)
        hh = R * math.sqrt(max(0.0, 1 - (min(d, R) / R) ** 2)) + 1.6 * math.sqrt(1 - e ** 4)
        groove = cover(abs(sv - sr) - 0.55, 0.5) * (0.4 + 0.6 * (math.cos(d * 2.2) > -0.4))
        rims = cover(abs(abs(sv - sr) - (HB - 1.0)) - 0.3, 0.5)
        return n / 16.0, hh - 0.5 * groove, 0.8 * groove + 0.35 * rims

    px, py = C.at(sr)
    box = (px - R - 8, py - R - 8, px + R + 8, py + R + 8)
    shadow(img, box, lambda x, y: ring_fn(x, y)[0], (1.0, 1.4), 1.0, 0.6, clip=True)
    relief(img, box, ring_fn, GOLD, depth=1.0, gain=1.35, spec=0.85, gloss=14, cavity=0.75)
    return img.save("horn.png")


def ash():
    s = 32
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - 16, y + 0.5 - 16)
            a = math.exp(-(d / 3.0) ** 2) + 0.45 * math.exp(-(d / 7.0) ** 2)
            img.a[y * s + x] = clamp(a) * (1 - smoothstep(12.0, 15.0, d))
    return img.save("ash.png")


# A scale, 64 x 64, light: one scale (as the body's), its alpha brightest along its rim, dimmer inside, a ridge line
# down its middle, soft-edged.

def scale():
    s = 64
    img = white(s, s)
    L = Scales(64.0, 32.0, 22.0, 18.0, 34.0)
    for y in range(s):
        for x in range(s):
            u, v = x + 0.5 - 32, y + 0.5 - 26
            d = L.local(u, v)
            inner = max(0.0, -d)
            rim = math.exp(-((inner - 2.2) / 2.4) ** 2)
            ridge = math.exp(-(u / 1.3) ** 2) * smoothstep(-16, -6, v) * (1 - smoothstep(22, 32, v))
            a = cover(d, 1.6) * (0.5 + 0.5 * rim + 0.35 * ridge)
            img.a[y * s + x] = clamp(a)
    return img.save("scale.png")


def glint():
    s = 32
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5 - 16, y + 0.5 - 16
            d = math.hypot(X, Y)
            star = math.exp(-(abs(X) * abs(Y)) / 2.5) * math.exp(-(d / 9.0) ** 2)
            img.a[y * s + x] = clamp(0.85 * star + 0.6 * math.exp(-(d / 2.4) ** 2)) * (1 - smoothstep(13.0, 15.5, d))
    return img.save("glint.png")


# A small bag's corners, 64 x 64: a gold corner fitting, an L with its arms ending in points along the edges, a blade
# pointing in from the corner, an amethyst at the corner; drawn for each corner, its height read where it lands so each
# is lit from the top left.

def corners():
    s = 64
    m = Metal()
    sdf, box = poly([(0, 0), (48, 0), (60, 4.2), (46, 8.5), (8.5, 8.5), (8.5, 46), (4.2, 60), (0, 48)])
    m.shape(sdf, box, bevel=1.2, top=0.9, ridge=0.3)
    m.facets([(7.5, 7.5), (19, 10.5), (36, 36), (10.5, 19)], bevel=0.7, top=0.7, z=0.4, ridge=0.35)
    m.build(s, s)
    g = Metal()
    g.facets([(5, 1.4), (8.6, 5), (5, 8.6), (1.4, 5)], bevel=0.5, top=0.5, z=2.0, ridge=0.5)
    g.build(s, s)
    for name, fx, fy in (("corner_tl.png", False, False), ("corner_tr.png", True, False),
                         ("corner_bl.png", False, True), ("corner_br.png", True, True)):
        img = Image(s, s)

        def mapping(x, y, fx=fx, fy=fy):
            return (s - x if fx else x), (s - y if fy else y)

        m.draw(img, GOLD, shade=0.55, offset=(1.0, 1.4), blur=0.9, spec=0.55, gloss=22, mapping=mapping)
        g.draw(img, AMETHYST, shade=0.4, offset=(0.5, 0.8), blur=0.6, spec=0.9, gloss=30, mapping=mapping)
        img.save(name)


# --- Controls -------------------------------------------------------------------------------------------------------

def plate(material, outer, w=128, h=32, bevel=2.2, tone=None, rim=None, rim_w=1.6, inner_glow=0.0,
          glow_col=(0.72, 0.48, 1.0), dark_bevel=0.35, spec=0.45):
    """A plate: outer(x, y) its signed distance, bevelled to a glossy face lit from the top left; tone(x, y) on its
    ramp; rim: a metal band rim_w wide inside its edge; inner_glow: a soft light just inside the rim."""
    img = Image(w, h)
    m = Metal()
    m.shape(outer, (0, 0, w, h), bevel=bevel, top=1.4, z=0.0)
    m.build(w, h)
    m.draw(img, material, shade=0, spec=spec, gloss=30, tone=tone)
    for y in range(h):
        for x in range(w):
            i = y * w + x
            if img.a[i] <= 0:
                continue
            d = -outer(x + 0.5, y + 0.5)
            img.darken(i, dark_bevel * math.exp(-((d - bevel) / 0.6) ** 2))
            if inner_glow:
                img.lighten(i, glow_col, inner_glow * (math.exp(-((d - rim_w - 1.2) / 2.6) ** 2) * 0.8 + 0.12))
    if rim:
        b = Metal()
        b.shape(lambda x, y: max(outer(x, y), -(outer(x, y) + rim_w)), (0, 0, w, h), bevel=0.8, top=0.8, z=0.3)
        b.build(w, h)
        b.draw(img, rim, shade=0.35, offset=(0.5, 0.8), blur=0.6, spec=0.5, gloss=22)
    return img


TAB_OUTER = convex_sdf([(1.0, 16.0), (14.0, 1.0), (127.5, 1.0), (127.5, 31.0), (14.0, 31.0)])[0]


def tabs():
    L = Scales(12.0, 7.5, 6.4, 7.1, 8.0, seed=8001)

    def tone(x, y, lift=0.0):
        hit = L.visible(x, y)
        t = lift - 0.07 * (y - 16) / 16
        if hit is None:
            return t - 0.15
        r, c, u, v, d, d_up = hit
        seam = min(-d, d_up)
        gu, gv = L.grad(u, v)
        return t - 0.16 * math.exp(-seam / 0.9) + 0.04 * L.variation(r, c) - 0.25 * (gu * LIGHT[0] + gv * LIGHT[1])

    plate(PLUM, TAB_OUTER, tone=tone, rim=BRONZE, rim_w=1.3).save("tab.png")
    plate(PLUM, TAB_OUTER, tone=lambda x, y: tone(x, y, 0.04), rim=GOLD, rim_w=1.7, inner_glow=0.5).save(
        "tab_selected.png")


BUTTON_OUTER = convex_sdf([(0.5, 8.0), (8.0, 0.5), (120.0, 0.5), (127.5, 8.0), (127.5, 24.0), (120.0, 31.5),
                           (8.0, 31.5), (0.5, 24.0)])[0]


def buttons():
    def rows(y):
        # Two facets meeting a little above the middle: the upper one catching the light. Same in every column.
        return -0.1 * (y - 16) / 16 + 0.05 * smoothstep(13.0, 12.0, y)

    for name, material, rim, stud, lift in (("button.png", AMETHYST, GOLD, GOLD, -0.12),
                                            ("button_plain.png", PLUM, BRONZE, BRONZE, 0.0),
                                            ("button_danger.png", EMBER, GOLD, GOLD, -0.04)):
        img = plate(material, BUTTON_OUTER, tone=lambda x, y, lift=lift: rows(y) + lift, rim=rim, rim_w=1.5,
                    dark_bevel=0.4)
        g = Metal()
        for cx in (6.0, 122.0):
            g.facets([(cx - 2.6, 16), (cx, 12.6), (cx + 2.6, 16), (cx, 19.4)], bevel=0.5, top=0.6, z=1.0, ridge=0.5)
        g.build(128, 32)
        g.draw(img, stud, shade=0.4, offset=(0.4, 0.6), blur=0.5, spec=0.7, gloss=26)
        img.save(name)


# --- The burning ----------------------------------------------------------------------------------------------------

# A flame front, 128 x 256, light, tiled down. A narrow white-hot core (alpha 1) wandering a little left and right;
# round it the body at about 0.45 to 0.65 with fire's structure: tongues licking up (each narrow at its tip, widening and
# fading toward its base), fine rising streaks, darker gaps flickering through; its two edges ragged, licking out in
# tongues; past them a soft glow falling to exactly 0 at the left and right columns. Every term repeats over 256 rows
# (tongue and sway periods divide 256; noise repeats over its cells: 16 of 16 rows, 8 of 32).

def flame():
    w, h = 128, 256
    img = white(w, h)
    rng = random.Random(8101)
    sides = []
    for side in range(2):
        licks = [(256 / rng.choice((2, 3, 4, 4, 5)), rng.random(), rng.uniform(4.0, 9.0)) for _ in range(5)]
        sides.append(licks)
    tongues = []
    for _ in range(22):
        tongues.append((rng.uniform(-34, 34), 256 / rng.choice((2, 3, 4, 5, 6)), rng.random(), rng.uniform(3.0, 6.5),
                        rng.uniform(0.2, 0.42), rng.choice((1, 2)), rng.uniform(1.5, 4.0), rng.random()))
    sway = [(1, rng.random(), 3.0), (2, rng.random(), 1.6), (3, rng.random(), 0.8)]
    wob = Noise(8102, 16, 16)
    gaps = Noise(8103, 16, 16)
    streaks = Noise(8104, 64, 8)

    def edge(side, Y):
        e = 36.0 + 2.5 * wob.fbm(side * 7.0, Y / 16, 2)
        for Ly, ph, amp in sides[side]:
            v = (Y / Ly + ph) % 1.0
            e = max(e, 36.0 + amp * math.sin(math.pi * v ** 0.6) ** 5)
        return min(e, 47.0)

    for y in range(h):
        Y = y + 0.5
        edges = (edge(0, Y), edge(1, Y))
        cx = sum(a * math.sin(TAU * (m * Y / 256 + ph)) for m, ph, a in sway)
        for x in range(w):
            X = x + 0.5 - 64
            ax = abs(X)
            e = edges[0 if X < 0 else 1]
            mask = 1 - smoothstep(e - 6.0, e + 1.5, ax)
            T = 0.0
            for xc, Ly, ph, W, amp, m, sa, sph in tongues:
                v = (Y / Ly + ph) % 1.0
                hw = W * (0.15 + 0.85 * v ** 0.8)
                dx = X - xc - sa * math.sin(TAU * (m * Y / 256 + sph)) * (1 - 0.5 * v)
                if abs(dx) < hw * 3:
                    T += amp * math.sin(math.pi * v) ** 0.8 * math.exp(-(dx / hw) ** 2)
            gap = smoothstep(0.05, 0.5, gaps.fbm(X / 6 + 32, Y / 16, 2))
            st = streaks.fbm(X / 2.5 + 64, Y / 32, 2)
            body = clamp(0.47 + 0.55 * T + 0.1 * st - 0.3 * gap, 0.12, 0.85) * mask
            core = 1 - smoothstep(2.5, 8.0, abs(X - cx))
            glow = 0.32 * math.exp(-(max(0.0, ax - e + 2.0) / 9.0) ** 2)
            img.a[y * w + x] = clamp(max(body, core, glow)) * (1 - smoothstep(47.0, 63.5, ax))
    return img.save("flame.png")


# Embers, 256 x 256, light, tiled both ways: broken glowing cracks loosely along the body's scale seams: whole stretches
# missing, the rest varying in brightness, a few hot spots flaring on them.

def embers():
    s = 256
    img = white(s, s)
    L = body_lattice()
    heat = Noise(8201, 8, 8)
    rag = Noise(8202, 64, 64)
    breaks = Noise(8203, 16, 16)
    rng = random.Random(8204)
    # A few hot spots on the seams, kept apart (distances measured round the wrap).
    spots = []
    while len(spots) < 7:
        px, py = rng.uniform(0, s), rng.uniform(0, s)
        if L.seam(px, py) < 0.6 and all(math.hypot(wrap_d(px - qx, s), wrap_d(py - qy, s)) > 60 for qx, qy, _ in spots):
            spots.append((px, py, rng.uniform(2.0, 3.4)))
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            d = max(0.0, L.seam(X, Y) + 0.8 * rag.fbm(X / 4, Y / 4, 2))
            a = 0.0
            if d < 6:
                keep = smoothstep(0.05, 0.3, breaks.fbm(X / 16, Y / 16, 3))
                line = cover(d - 0.4, 0.6)
                line = clamp(line + 0.35 * math.exp(-(d / 1.8) ** 2) * (1 - line))
                a = line * keep * (0.35 + 0.65 * clamp(0.5 + 1.2 * heat.fbm(X / 32, Y / 32, 2)))
            for sx, sy, r in spots:
                dd = math.hypot(wrap_d(X - sx, s), wrap_d(Y - sy, s))
                if dd < r * 4:
                    a = max(a, math.exp(-(dd / r) ** 2) + 0.3 * math.exp(-(dd / (r * 2)) ** 2) * (1 - a))
            img.a[y * s + x] = clamp(a)
    return img.save("embers.png")


# --- Checks ---------------------------------------------------------------------------------------------------------

FILES = {"body.png": (256, 256), "spine.png": (32, 256), "spine_outer.png": (32, 256), "crown.png": (128, 32), "trim.png": (128, 16),
         "crest_lid.png": (128, 128), "crest_eye.png": (128, 128), "glow.png": (128, 128), "nest.png": (128, 128),
         "nest_cracks.png": (128, 128), "horn.png": (128, 128), "ash.png": (32, 32), "scale.png": (64, 64),
         "glint.png": (32, 32), "corner_tl.png": (64, 64), "corner_tr.png": (64, 64), "corner_bl.png": (64, 64),
         "corner_br.png": (64, 64), "tab.png": (128, 32), "tab_selected.png": (128, 32), "button.png": (128, 32),
         "button_plain.png": (128, 32), "button_danger.png": (128, 32), "egg.png": (256, 256),
         "cracks.png": (1024, 256), "flame.png": (128, 256), "embers.png": (256, 256)}


def check_cover(top, under):
    """Every pixel the top file leaves the under file showing through is clear in both or opaque in the top: drawn over
    it, the top covers what of it the top is meant to replace (alpha 255 wherever the top draws at all)."""
    _, _, a = read_rgba(top)
    bad = sum(1 for p in a if 0 < p[3] < 255)
    ok = bad == 0
    print("  cover %-16s over %-14s partial pixels %d%s" % (top, under, bad, "" if ok else "  <-- FAILS"))
    return ok


def check_inside(name, egg_name, frames=1):
    """Every lit pixel of name lies inside egg_name's drawn egg (each frame over it)."""
    w, h, px = read_rgba(name)
    ew, eh, epx = read_rgba(egg_name)
    out = 0
    for y in range(h):
        for x in range(w):
            if px[y * w + x][3] > 0 and epx[y * ew + (x % ew)][3] == 0:
                out += 1
    ok = out == 0
    print("  inside %-14s %-12s pixels outside %d%s" % (name, egg_name, out, "" if ok else "  <-- FAILS"))
    return ok


def bbox(name):
    w, h, px = read_rgba(name)
    xs = [i % w for i, p in enumerate(px) if p[3] > 0]
    ys = [i // w for i, p in enumerate(px) if p[3] > 0]
    return min(xs), min(ys), max(xs), max(ys)


def check():
    ok = check_files()
    for name, ways in (("body.png", (True, False)), ("spine.png", (False,)), ("spine_outer.png", (False,)), ("crown.png", (True,)),
                       ("trim.png", (True,)), ("flame.png", (False,)), ("embers.png", (True, False))):
        for across in ways:
            ok &= check_seam(name, across)
    for name in ("crest_lid.png", "crest_eye.png", "glow.png", "nest.png", "nest_cracks.png", "ash.png", "scale.png",
                 "glint.png", "egg.png", "cracks.png"):
        ok &= check_edges(name)
    ok &= check_edges("crown.png", ("left", "right", "top"))
    ok &= check_edges("spine.png", ("top", "bottom"))
    ok &= check_edges("spine_outer.png", ("top", "bottom"))
    ok &= check_edges("flame.png", ("top", "bottom"), limit=0)
    ok &= check_edges("horn.png", ("top", "left"))
    ok &= check_edges("corner_tl.png", ("top", "left"))
    ok &= check_edges("corner_tr.png", ("top", "right"))
    ok &= check_edges("corner_bl.png", ("bottom", "left"))
    ok &= check_edges("corner_br.png", ("bottom", "right"))
    for name in ("button_plain.png", "button.png", "button_danger.png"):
        ok &= check_middle(name)
    ok &= check_cover("crest_eye.png", "crest_lid.png")
    ok &= check_inside("cracks.png", "egg.png")
    ok &= check_inside("nest_cracks.png", "nest.png")
    col, lum, cov = stats("body.png")
    good = lum < 0.12 and cov > 0.99
    print("  body mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f%s" % (col[0], col[1], col[2], lum, cov,
                                                                              "" if good else "  <-- FAILS"))
    ok &= good
    for name in ("tab.png", "tab_selected.png", "button_plain.png", "button.png", "button_danger.png"):
        col, lum, cov = stats(name)
        good = lum < 0.32 and cov > 0.85
        print("  plate %-17s mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f%s" % (
            name, col[0], col[1], col[2], lum, cov, "" if good else "  <-- FAILS"))
        ok &= good
    print("  egg.png's egg spans x %d..%d, y %d..%d" % (lambda b: (b[0], b[2], b[1], b[3]))(bbox("egg.png")))
    return ok


PREVIEWS = ["crest_lid.png", "crest_eye.png", "nest.png", "horn.png", "scale.png", "egg.png", "corner_tl.png"]

MAKERS = [body, spine, crown, trim, crest, glow, nest, horn, ash, scale, glint, corners, tabs, buttons, egg, cracks,
          flame, embers]


def main():
    os.makedirs(OUT, exist_ok=True)
    only = set(sys.argv[1:])
    if "preview" in only:
        for name in PREVIEWS:
            w, h, _ = read_rgba(name)
            preview(name, 2 if w >= 64 else 1, max(1, h // 32))
        return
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
