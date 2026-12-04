#!/usr/bin/env python3
# Makes the Races - Pandaren theme's art (a BetterBags Next theme): the Wandering Isle on Shen-zin Su, the Jade Forest and
# its temples, "emerald bamboo" and jade (warcraft.wiki.gg), with the brief's lacquered wood, pagodas and cherry blossoms.
# Dark red lacquered wood for the body (panels with a hair-fine gold line in their joins, a faint grain under the gloss);
# green bamboo down the inner side; a pagoda eave of green glazed tiles along the top; a gold key-fret along the bottom;
# the theme's own emblem (a jade disc carved with cloud scrolls in a gold rim); a red paper lantern and a cherry branch
# in blossom for the feather; gold corner fittings; lacquer tabs (the chosen one gold-rimmed, jade-lit) and buttons
# (lacquer, jade, vermilion). The scroll: rice paper, a rolled-paper roller and its jade knob, a brush tip, a seal with a
# paw print (no script), a stroke's dry bristle edge. The wind: a petal, a streak, a gold glint. Light (glow, petal, glint, tip, seal, streak) is
# white, its shape in the alpha, so the theme tints it; everything else is in its own colours. Lit from the top left:
# metal, jade and lacquer are one height field, coverage supersampled 4 x 4 at the edges, and shaded. Every random source
# is seeded: runs are byte-identical. Standard library only; the shared drawing helpers (PNG, height fields, checks) are
# tools/next_kultiran.py's, copied. Run from the addon's root:
#   python3 tools/next_pandaren.py              (everything, then the checks)
#   python3 tools/next_pandaren.py body crest   (only those)
#   python3 tools/next_pandaren.py preview      (ASCII previews of the shapes, from the files written)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "Pandaren")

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
# Ramps from shadow to highlight (t 0..1), flat ground at about 0.55. Lacquer, gold, jade and vermilion are the brief's
# and inferred, not the wiki's (it names jade, bamboo and stone); the emblem, seal and patterns are this theme's own.

BODY_MEAN = (0.15, 0.055, 0.045)
GOLD = [(0.0, (0.1, 0.06, 0.015)), (0.3, (0.42, 0.28, 0.08)), (0.55, (0.8, 0.6, 0.24)),
        (0.8, (0.96, 0.82, 0.46)), (1.0, (1.0, 0.96, 0.78))]
LACQUER = [(0.0, (0.03, 0.008, 0.006)), (0.3, (0.1, 0.03, 0.022)), (0.55, (0.22, 0.07, 0.05)),
           (0.8, (0.42, 0.16, 0.11)), (1.0, (0.7, 0.4, 0.32))]
VERMILION = [(0.0, (0.06, 0.01, 0.006)), (0.3, (0.24, 0.04, 0.02)), (0.55, (0.52, 0.1, 0.05)),
             (0.8, (0.78, 0.26, 0.14)), (1.0, (0.96, 0.6, 0.45))]
JADE = [(0.0, (0.01, 0.05, 0.035)), (0.3, (0.05, 0.2, 0.14)), (0.55, (0.16, 0.48, 0.34)),
        (0.8, (0.4, 0.72, 0.56)), (1.0, (0.78, 0.94, 0.84))]
BAMBOO = [(0.0, (0.03, 0.06, 0.015)), (0.3, (0.12, 0.24, 0.06)), (0.55, (0.3, 0.5, 0.16)),
          (0.8, (0.56, 0.72, 0.3)), (1.0, (0.86, 0.94, 0.6))]
WOOD = [(0.0, (0.03, 0.015, 0.008)), (0.3, (0.1, 0.05, 0.025)), (0.55, (0.24, 0.13, 0.065)),
        (0.8, (0.42, 0.26, 0.14)), (1.0, (0.66, 0.48, 0.3))]
PAPER = (0.93, 0.89, 0.8)
BRASS = GOLD
SHADE = (0.012, 0.004, 0.003)
GLOW = (1.0, 0.78, 0.45)


# --- Resting art ----------------------------------------------------------------------------------------------------

# The body, 256 x 256, opaque, tiled both ways: dark red lacquered wood. Panels 128 wide (joins at 64 + 128k, off the
# wrap), a faint wood grain under the lacquer running down them, a soft sheen across the top left of each panel (the
# light), a hair-fine gold line in each join. Every noise repeats over 256; rescaled to average BODY_MEAN.

def body():
    s = 256
    n = s * s
    grain = Noise(6101, 128, 8)
    grain2 = Noise(6102, 128, 32)
    tone = Noise(6103, 4, 4)
    base = [None] * n
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            u = wrap_d(X - 64, 128)
            panel = int(math.floor((X - 64) / 128)) % 2
            g = grain.fbm(X / 2 + panel * 9, Y / 32, 3)
            g2 = grain2.fbm(X / 2, Y / 8, 2)
            sheen = 0.08 * math.exp(-((u + 30 + (Y % 256) * 0.0) / 60) ** 2) * (0.5 + 0.5 * math.cos(TAU * Y / 256))
            t = 0.12 * g + 0.05 * g2 + 0.07 * tone.fbm(X / 64, Y / 64, 3) + sheen
            col = tuple(c * (1 + t) for c in BODY_MEAN)
            col = mix(col, (0.02, 0.006, 0.004), 0.85 * cover(abs(u) - 0.9, 0.7))
            col = mix(col, (0.62, 0.45, 0.18), 0.55 * cover(abs(u) - 0.35, 0.6))
            base[y * s + x] = col
    img = Image(s, s, (0.0, 0.0, 0.0, 1.0))
    chans = [img.r, img.g, img.b]
    for c in range(3):
        k = BODY_MEAN[c] / (sum(b[c] for b in base) / n)
        chans[c][:] = [b[c] * k for b in base]
    return img.save("body.png")


# Bamboo, 32 x 256, down the bag's inner side (drawn 22 wide): a green culm, shaded as a cylinder, a node every 128 (at
# 64 + 128k) with its ridge and a leaf scar, faint streaks along it. Transparent at the sides.

def bamboo():
    w, h = 32, 256
    img = Image(w, h)
    m = Metal()
    m.bar([(16, -40), (16, 296)], 9.5, 9.5, 0.0)
    for k in range(-1, 3):
        c = 64 + 128 * k
        m.shape(lambda x, y, c=c: sd_box(x, y, 16, c, 11.2, 2.0, 2.0), (2, c - 4, 30, c + 4), bevel=1.6, top=1.4, z=7.5)
    m.tile(None, 256)
    m.build(w, h)
    streak = Noise(6201, 16, 4)
    m.draw(img, BAMBOO, shade=0.45, offset=(1.0, 1.0), blur=0.9, spec=0.5, gloss=26,
           tone=lambda x, y: 0.05 * streak.fbm(x / 2, y / 64, 2))
    return img.save("bamboo.png")


# The eave, 128 x 32, along the top (drawn 24 tall): a pagoda roof's edge in green glazed tiles, ridged rows of tiles
# ending in round tile-ends every 16, a gold line along its foot.

def crown():
    w, h = 128, 32
    img = Image(w, h)
    m = Metal()
    for k in range(-1, 10):
        c = 8 + 16 * k
        m.bar([(c, -6), (c, 16)], 6.5, 6.5, 0.0)
        m.dome(c, 18, 7.0, 0.8)
    m.tile(128)
    m.build(w, h)
    m.draw(img, JADE, shade=0.55, offset=(0.8, 1.6), blur=1.0, spec=0.55, gloss=26)
    g = Metal()
    g.bar([(-10, 27.5), (138, 27.5)], 2.0, 2.0, 0.4)
    g.tile(128)
    g.build(w, h)
    g.draw(img, GOLD, shade=0.4, offset=(0.4, 0.8), blur=0.6, spec=0.6, gloss=24)
    # A gold boss in each tile-end.
    for y in range(h):
        for x in range(w):
            i = y * w + x
            if img.a[i] > 0.5:
                d = math.hypot(wrap_d(x + 0.5 - 8, 16), y + 0.5 - 18)
                img.lighten(i, (0.95, 0.78, 0.4), 0.75 * cover(d - 2.2, 0.7))
    return img.save("crown.png")


# The fret, 64 x 16, along the bottom (drawn 10 tall): a gold key-fret (a meander of square hooks) on red lacquer.

def trim():
    w, h = 64, 16
    img = Image(w, h)
    lines = Lines(margin=3)
    for k in range(-1, 5):
        o = 16 * k
        lines.add([(o + 2, 13), (o + 2, 3), (o + 13, 3), (o + 13, 10), (o + 6, 10), (o + 6, 7), (o + 9, 7)])
        lines.add([(o + 2, 13), (o + 18, 13)])
    lines.build(w, h)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            col = ramp(LACQUER, 0.5 - 0.04 * (Y - 8) / 8)
            img.over(y * w + x, col, 1.0)
            d = lines.dist(X, Y)
            lit = lines.dist(X + 0.5, Y + 0.5)
            gold = mix((0.62, 0.45, 0.16), (1.0, 0.9, 0.6), clamp(0.5 + (d - lit) * 1.5))
            img.over(y * w + x, gold, cover(d - 0.9, 0.7))
    return img.save("trim.png")


# The crest, 128 x 128: the theme's own emblem: a pale jade disc (a bi, a disc with a hole) carved with a cloud scroll,
# set in a gold rim, a smaller gold ring round its hole.

def crest():
    s = 128
    c = 64.0
    img = Image(s, s)
    rim = Metal()
    rim.shape(lambda x, y: abs(math.hypot(x - c, y - c) - 55) - 4.5, (4, 4, 124, 124), bevel=1.8, top=1.6)
    rim.shape(lambda x, y: abs(math.hypot(x - c, y - c) - 14) - 2.5, (44, 44, 84, 84), bevel=1.2, top=1.4)
    rim.build(s, s)
    jade = Metal()
    jade.shape(lambda x, y: max(math.hypot(x - c, y - c) - 52, -(math.hypot(x - c, y - c) - 15)), (8, 8, 120, 120),
               bevel=4.0, top=2.4)
    jade.build(s, s)
    jade.draw(img, JADE, shade=0.6, offset=(1.4, 2.0), blur=1.4, spec=0.55, gloss=28)
    # The cloud scroll carved round it: three spirals, their grooves dark, their far walls lit.
    lines = Lines(margin=3)
    for k in range(3):
        a0 = TAU * k / 3
        pts = []
        for i in range(60):
            t = i / 59
            r = 33 - 9 * t
            a = a0 + 2.6 * t
            pts.append((c + r * math.cos(a), c + r * math.sin(a)))
        cx, cy = pts[-1]
        for i in range(24):
            a = a0 + 2.6 + TAU * i / 24 * 0.9
            pts.append((cx + 4.5 * math.cos(a) - 4.5 * math.cos(a0 + 2.6), cy + 4.5 * math.sin(a) - 4.5 * math.sin(a0 + 2.6)))
        lines.add(pts)
    lines.build(s, s)
    for y in range(s):
        for x in range(s):
            i = y * s + x
            if img.a[i] <= 0.5:
                continue
            X, Y = x + 0.5, y + 0.5
            core = cover(lines.dist(X, Y) - 0.8, 0.7)
            dark = cover(lines.dist(X + 0.8, Y + 0.8) - 0.8, 0.7)
            lit = cover(lines.dist(X - 0.8, Y - 0.8) - 0.8, 0.7)
            img.darken(i, 0.45 * core + 0.2 * dark * (1 - core))
            img.lighten(i, (0.85, 0.98, 0.9), 0.3 * lit * (1 - core))
    rim.draw(img, GOLD, shade=0.5, offset=(0.9, 1.3), blur=0.9, spec=0.6, gloss=24)
    return img.save("crest.png")


def glow():
    s = 128
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - 64, y + 0.5 - 64)
            img.a[y * s + x] = math.exp(-(d / 26.0) ** 2) * (1 - smoothstep(52.0, 62.0, d))
    return img.save("glow.png")


# A paper lantern, 64 x 128 (drawn 34 x 68), standing at the feather's foot: a round red paper lantern ribbed every few
# rows, gold caps top and bottom, lit from within (warmer at its middle).

def lantern():
    w, h = 64, 128
    img = Image(w, h)
    cx, cy, rx, ry = 32.0, 66.0, 25.0, 42.0
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            q = ((X - cx) / rx) ** 2 + ((Y - cy) / ry) ** 2
            if q > 1.08:
                continue
            d = (math.sqrt(q) - 1) * min(rx, ry)
            u = clamp((X - cx) / rx, -1, 1)
            inner = math.sqrt(max(0.0, 1 - q))
            warm = 0.35 + 0.65 * inner
            col = mix((0.45, 0.06, 0.03), (1.0, 0.55, 0.25), warm * (1 - 0.35 * max(0.0, u)))
            rib = math.cos(TAU * (Y - cy) / 9.0)
            col = tuple(cc * (1 - 0.18 * max(0.0, rib) * (1 - 0.5 * inner)) for cc in col)
            img.over(y * w + x, col, cover(d, 0.8))
    m = Metal()
    for yy in (24.0, 108.0):
        m.shape(lambda x, y, yy=yy: sd_box(x, y, 32, yy, 14, 4.5, 2.0), (16, yy - 6, 48, yy + 6), bevel=1.5, top=1.4)
    m.dome(32, 18, 3.0, 1.0)
    m.build(w, h)
    m.draw(img, GOLD, shade=0.4, offset=(0.8, 1.2), blur=0.8, spec=0.55, gloss=22)
    return img.save("lantern.png")


# A cherry branch, 128 x 128 (drawn in the feather's top corner): a dark branch reaching from the top right down and
# across, twigs off it, five-petalled blossoms in pink and white along it, a few buds. Drawn in its own colours.

def branch():
    s = 128
    img = Image(s, s)
    m = Metal()
    main = bezier((128, 6), (96, 22), (62, 30), (14, 60), 30)
    m.bar(main, 4.2, 1.6, 0.0)
    m.bar(bezier((80, 26), (74, 40), (70, 54), (60, 70), 14), 2.2, 1.0, 0.0)
    m.bar(bezier((50, 40), (44, 30), (36, 24), (24, 20), 14), 1.8, 0.8, 0.0)
    m.build(s, s)
    m.draw(img, WOOD, shade=0.5, offset=(1.0, 1.4), blur=1.0, spec=0.25, gloss=16)
    rng = random.Random(6301)
    spots = [(100, 16), (86, 28), (60, 70), (66, 50), (40, 44), (24, 20), (34, 52), (18, 58), (112, 10), (50, 34)]
    for bx, by in spots:
        r = rng.uniform(6.5, 9.0)
        rot = rng.uniform(0, TAU)
        tone = rng.random()
        for y in range(max(0, int(by - r - 2)), min(s, int(by + r + 3))):
            for x in range(max(0, int(bx - r - 2)), min(s, int(bx + r + 3))):
                X, Y = x + 0.5 - bx, y + 0.5 - by
                d = math.hypot(X, Y)
                a = math.atan2(Y, X) - rot
                petal = r * (0.72 + 0.28 * abs(math.cos(2.5 * a)))
                notch = 0.6 * max(0.0, math.cos(5 * a)) ** 30
                edge = d - petal * (1 - notch)
                if edge > 1.0:
                    continue
                pink = mix((1.0, 0.86, 0.9), (0.95, 0.55, 0.68), clamp(0.3 + 0.5 * tone + 0.4 * (1 - d / r)))
                lit = clamp(0.55 - 0.35 * (X + Y) / (2 * r))
                col = tuple(cc * (0.8 + 0.3 * lit) for cc in pink)
                if d < 2.2:
                    col = mix(col, (0.95, 0.75, 0.3), cover(d - 1.6, 0.7))
                img.over(y * s + x, tuple(min(1.0, cc) for cc in col), cover(edge, 0.8))
    return img.save("branch.png")


# A petal, 32 x 32, light (white, tinted pink): one cherry petal, notched at its tip, a faint vein, softly shaded.

def petal():
    s = 32
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            X, Y = (x + 0.5 - 16) / 12, (y + 0.5 - 17) / 12
            d = math.hypot(X * 1.25, Y) - (0.9 - 0.25 * max(0.0, -Y))
            notch = 0.35 * math.exp(-((X) / 0.12) ** 2) * smoothstep(0.3, 0.9, -Y)
            a = cover((d + notch) * 12, 0.9)
            img.a[y * s + x] = a * (0.85 + 0.15 * (1 - abs(X)))
    return img.save("petal.png")


# A gold glint, 32 x 32, light: a small four-pointed star (sparkles).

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


# A small bag's corners, 64 x 64: a gold lacquer-box corner fitting, a cloud-curl cut at its end, two pins, drawn for
# each corner (its height read where it lands, so each is lit from the top left).

def corners():
    s = 64
    m = Metal()
    m.shape(lambda x, y: min(sd_box(x, y, 24, 7.5, 22, 6, 2.0), sd_box(x, y, 7.5, 24, 6, 22, 2.0),
                             math.hypot(x - 46, y - 7.5) - 7, math.hypot(x - 7.5, y - 46) - 7), (0, 0, 54, 54),
            bevel=1.6, top=1.3)
    for at in ((7.5, 7.5), (46.0, 7.5), (7.5, 46.0)):
        m.dome(at[0], at[1], 2.2, 1.2)
    m.build(s, s)
    for name, fx, fy in (("corner_tl.png", False, False), ("corner_tr.png", True, False),
                         ("corner_bl.png", False, True), ("corner_br.png", True, True)):
        img = Image(s, s)

        def mapping(x, y, fx=fx, fy=fy):
            return (s - x if fx else x), (s - y if fy else y)

        m.draw(img, GOLD, shade=0.55, offset=(1.0, 1.4), blur=0.9, spec=0.55, gloss=22, mapping=mapping)
        img.save(name)


# --- Controls -------------------------------------------------------------------------------------------------------

def plate(material, outer, w=128, h=32, bevel=2.4, tone=None, band=None, band_w=2.2, glow=0.0, dark_bevel=0.3):
    """A lacquered plate: outer(x, y) its signed distance, bevelled over bevel to a glossy face lit from the top left;
    tone(x, y) its grain; band: a gold rim band_w wide inside its edge; glow: jade light along its bottom."""
    img = Image(w, h)
    m = Metal()
    m.shape(outer, (0, 0, w, h), bevel=bevel, top=1.4, z=0.0)
    m.build(w, h)
    m.draw(img, material, shade=0, spec=0.45, gloss=30, tone=tone)
    for y in range(h):
        for x in range(w):
            i = y * w + x
            if img.a[i] <= 0:
                continue
            d = -outer(x + 0.5, y + 0.5)
            img.darken(i, dark_bevel * math.exp(-((d - bevel) / 0.6) ** 2))
            if glow:
                img.lighten(i, (0.5, 0.95, 0.75), glow * math.exp(-((y + 0.5 - (h - 6.5)) / 1.4) ** 2)
                            * smoothstep(8, 16, x + 0.5) * smoothstep(8, 16, w - x - 0.5))
    if band:
        b = Metal()
        b.shape(lambda x, y: max(outer(x, y), -(outer(x, y) + band_w)), (0, 0, w, h), bevel=0.9, top=0.9, z=0.3)
        b.build(w, h)
        b.draw(img, GOLD, shade=0.35, offset=(0.5, 0.8), blur=0.6, spec=0.5, gloss=22)
    return img


def tab_outer(x, y):
    return sd_box(x, y, 75.0, 16.0, 74.5, 15.5, 6.0)


def tabs():
    grain = Noise(6501, 64, 8)
    plate(LACQUER, tab_outer, tone=lambda x, y: 0.05 * grain.fbm(x / 4, y / 4, 2) - 0.08 * (y - 16) / 16).save("tab.png")
    plate(LACQUER, tab_outer, tone=lambda x, y: 0.05 * grain.fbm(x / 4, y / 4, 2) + 0.04 - 0.06 * (y - 16) / 16,
          band=True, glow=0.85).save("tab_selected.png")


def button_outer(x, y):
    return sd_box(x, y, 64.0, 16.0, 63.5, 15.5, 7.0)


def buttons():
    def rows(y):
        return -0.09 * (y - 16) / 16

    plate(LACQUER, button_outer, tone=lambda x, y: rows(y), dark_bevel=0.45).save("button_plain.png")
    plate(JADE, button_outer, tone=lambda x, y: rows(y) - 0.12, band=True).save("button.png")
    plate(VERMILION, button_outer, tone=lambda x, y: rows(y), band=True).save("button_danger.png")


# --- The scroll (opening) -------------------------------------------------------------------------------------------

# Rice paper, 128 x 128, tiled both ways: warm cream, long fibres scattered through it, a faint mottling.

def paper():
    s = 128
    img = Image(s, s)
    mottle = Noise(6601, 8, 8)
    fib = Lines(margin=2)
    rng = random.Random(6602)
    for _ in range(70):
        x, y, a, ln = rng.uniform(0, s), rng.uniform(0, s), rng.uniform(0, TAU), rng.uniform(6, 18)
        pts = [(x + ln * t * math.cos(a) + 2 * math.sin(t * 5), y + ln * t * math.sin(a)) for t in
               [i / 6 for i in range(7)]]
        fib.add_tiled(pts, s, s)
    fib.build(s, s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            t = 0.035 * mottle.fbm(X / 16, Y / 16, 3)
            col = tuple(c * (1 + t) for c in PAPER)
            col = mix(col, (0.82, 0.76, 0.64), 0.35 * cover(fib.dist(X, Y) - 0.35, 0.6))
            img.over(y * s + x, col, 1.0)
    return img.save("paper.png")


# A roller, 32 x 128, tiled down (drawn 20 wide): the scroll's rolled paper, a cylinder of cream with the rolled
# layers' edges showing as fine lines down it, a dark wooden core at its edges, shaded from the top left.

def roller():
    w, h = 32, 128
    img = Image(w, h)
    for y in range(h):
        for x in range(w):
            X = x + 0.5
            u = (X - 16) / 13
            if abs(u) > 1.08:
                continue
            nz = math.sqrt(max(0.0, 1 - u * u))
            lit = clamp(0.55 + 0.42 * (-0.55 * u + 0.56 * nz - 0.56))
            col = tuple(c * (0.55 + 0.6 * lit) for c in PAPER)
            layer = 0.06 * math.cos(TAU * (u * 6.5))
            col = tuple(min(1.0, c * (1 - layer)) for c in col)
            img.over(y * w + x, col, cover((abs(u) - 1) * 13, 0.8))
    return img.save("roller.png")


# A roller's ends, 32 x 32 each (drawn the roller's width square): a jade knob on a gold collar, one drawn for the top
# and one for the foot (the knob below the collar), each read where it lands so both are lit from the top left.

def cap():
    s = 32
    m = Metal()
    m.shape(lambda x, y: sd_box(x, y, 16, 24, 14, 5, 2), (1, 18, 31, 30), bevel=1.4, top=1.2)
    m.build(s, s)
    j = Metal()
    j.shape(lambda x, y: sd_box(x, y, 16, 11, 11, 9, 7), (4, 1, 28, 21), bevel=3.0, top=2.0, z=0.6)
    j.build(s, s)
    for name, flip in (("cap.png", False), ("cap_foot.png", True)):
        img = Image(s, s)

        def mapping(x, y, flip=flip):
            return x, (s - y if flip else y)

        m.draw(img, GOLD, shade=0.4, offset=(0.6, 1.0), blur=0.7, spec=0.55, gloss=22, mapping=mapping)
        j.draw(img, JADE, shade=0.5, offset=(0.8, 1.2), blur=0.8, spec=0.6, gloss=28, mapping=mapping)
        img.save(name)


# The brush's tip, 64 x 64, light (tinted ink): a loaded brush's wet head, a teardrop pointing the way it goes (to the
# right), soft-edged, its bristles' dry streaks trailing back to the left.

def tip():
    s = 64
    img = white(s, s)
    streaks = Noise(6701, 4, 64)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            u = (X - 8) / 48
            half = 13 * math.sqrt(max(0.0, u)) * (1 - u) ** 0.6 * 1.6 if 0 < u < 1 else 0.0
            d = abs(Y - 32) - half
            core = cover(d, 1.6)
            dry = clamp(0.4 + 0.9 * streaks.fbm(X / 16, Y / 1.2, 2)) * smoothstep(0.0, 0.6, u)
            img.a[y * s + x] = clamp(core * (0.55 + 0.45 * dry))
    return img.save("tip.png")


# A stroke's edge, 256 x 64, light (tinted the body's colour), tiled along the stroke: the dry bristle fringe of a wide
# brush, clear through its middle, its streaks thickest just inside the row's edges (a fifth of the way in from each
# side) and frayed out past them to nothing, broken here and there.

def stroke():
    w, h = 256, 64
    img = white(w, h)
    streak = Noise(6901, 8, 64)
    breaks = Noise(6902, 16, 4)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            v = Y / h
            edge = min(v, 1 - v)
            band = smoothstep(0.0, 0.14, edge) * (1 - smoothstep(0.2, 0.3, edge))
            bristle = clamp(0.8 + 1.3 * streak.fbm(X / 32, Y / 1.1, 2))
            gap = smoothstep(-0.2, 0.3, breaks.fbm(X / 16, Y / 16, 2))
            img.a[y * w + x] = clamp(band * bristle * (0.75 + 0.25 * gap))
    return img.save("stroke.png")


# The seal, 64 x 64, light (tinted vermilion): a square seal with softened corners, a paw print cut out of it (the
# theme's own mark, no script), its edge a little rough as a stamp's.

def seal():
    s = 64
    img = white(s, s)
    rough = Noise(6801, 16, 16)
    pads = [(32.0, 38.0, 9.0, 7.5), (20.0, 25.0, 4.0, 5.0), (28.0, 19.0, 4.0, 5.0), (36.0, 19.0, 4.0, 5.0),
            (44.0, 25.0, 4.0, 5.0)]
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            d = sd_box(X, Y, 32, 32, 27, 27, 5) + 1.2 * rough.fbm(X / 4, Y / 4, 2)
            a = cover(d, 0.9)
            paw = min(math.hypot((X - px) / rx, (Y - py) / ry) - 1 for px, py, rx, ry in pads)
            a *= 1 - cover(paw * 5, 0.9)
            a *= 0.85 + 0.15 * clamp(0.5 + rough.fbm(X / 2, Y / 2, 2))
            img.a[y * s + x] = clamp(a)
    return img.save("seal.png")


# A streak of wind, 128 x 16, light: thin, brightest a little behind its head, tapering both ways.

def streak():
    w, h = 128, 16
    img = white(w, h)
    for y in range(h):
        for x in range(w):
            u = (x + 0.5) / w
            env = math.sin(math.pi * u) ** 1.6
            hw = 0.5 + 1.5 * env
            img.a[y * w + x] = env * math.exp(-((y + 0.5 - 8.0) / hw) ** 2) * (1 - smoothstep(6.0, 7.5, abs(y + 0.5 - 8.0)))
    return img.save("streak.png")


# --- Checks ---------------------------------------------------------------------------------------------------------

FILES = {"body.png": (256, 256), "bamboo.png": (32, 256), "crown.png": (128, 32), "trim.png": (64, 16),
         "crest.png": (128, 128), "glow.png": (128, 128), "lantern.png": (64, 128), "branch.png": (128, 128),
         "petal.png": (32, 32), "glint.png": (32, 32), "corner_tl.png": (64, 64), "corner_tr.png": (64, 64),
         "corner_bl.png": (64, 64), "corner_br.png": (64, 64), "tab.png": (128, 32), "tab_selected.png": (128, 32),
         "button_plain.png": (128, 32), "button.png": (128, 32), "button_danger.png": (128, 32),
         "paper.png": (128, 128), "roller.png": (32, 128), "cap.png": (32, 32), "cap_foot.png": (32, 32), "tip.png": (64, 64),
         "seal.png": (64, 64), "streak.png": (128, 16), "stroke.png": (256, 64)}


def check():
    ok = check_files()
    for name, ways in (("body.png", (True, False)), ("bamboo.png", (False,)), ("crown.png", (True,)),
                       ("trim.png", (True,)), ("paper.png", (True, False)), ("roller.png", (False,)),
                       ("stroke.png", (True,))):
        for across in ways:
            ok &= check_seam(name, across)
    for name in ("crest.png", "glow.png", "lantern.png", "petal.png", "glint.png", "seal.png", "streak.png"):
        ok &= check_edges(name)
    ok &= check_edges("crown.png", ("left", "right", "top"))
    ok &= check_edges("bamboo.png", ("top", "bottom"))
    ok &= check_edges("roller.png", ("top", "bottom"))
    ok &= check_edges("branch.png", ("top", "right"))
    ok &= check_edges("corner_tl.png", ("top", "left"))
    ok &= check_edges("corner_tr.png", ("top", "right"))
    ok &= check_edges("corner_bl.png", ("bottom", "left"))
    ok &= check_edges("corner_br.png", ("bottom", "right"))
    for name in ("button_plain.png", "button.png", "button_danger.png"):
        ok &= check_middle(name)
    col, lum, cov = stats("body.png")
    good = lum < 0.12 and cov > 0.99
    print("  body mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f%s" % (col[0], col[1], col[2], lum, cov,
                                                                              "" if good else "  <-- FAILS"))
    ok &= good
    for name in ("tab.png", "tab_selected.png", "button_plain.png", "button.png", "button_danger.png"):
        col, lum, cov = stats(name)
        good = lum < 0.32 and cov > 0.9
        print("  plate %-17s mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f%s" % (
            name, col[0], col[1], col[2], lum, cov, "" if good else "  <-- FAILS"))
        ok &= good
    for name in ("crest.png", "lantern.png", "branch.png", "seal.png", "tip.png"):
        col, lum, cov = stats(name)
        print("  cover %-17s %.3f, mean (%.2f, %.2f, %.2f)" % (name, cov, col[0], col[1], col[2]))
    return ok


PREVIEWS = ["crest.png", "lantern.png", "branch.png", "petal.png", "seal.png", "tip.png", "cap.png", "corner_tl.png"]

MAKERS = [body, bamboo, crown, trim, crest, glow, lantern, branch, petal, glint, corners, tabs, buttons, paper, roller,
          cap, tip, stroke, seal, streak]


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
